import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import json
import math
import sys
import time
from collections import defaultdict
from pathlib import Path

import numpy as np
from scipy.spatial import cKDTree


OUT = Path(".tmp/schiffpruef")

FLICKER = 0.0015
CONTACT = 0.00025
DEPTH = 0.030
COS_NORMAL = math.cos(math.radians(1.0))
EPS = 1.0e-8
BATCH = 32768


def dot(a, b):
    return np.einsum("...i,...i->...", a, b)


def length(a):
    return np.sqrt(np.maximum(0.0, dot(a, a)))


def normalized(a):
    return a / np.maximum(length(a), 1.0e-30)[..., None]


def normals(t):
    return normalized(np.cross(t[:, 2] - t[:, 0], t[:, 1] - t[:, 0]))


def areas(t):
    return 0.5 * length(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]))


def sample_ids(weights, count):
    if len(weights) <= count:
        return np.arange(len(weights), dtype=np.int32)
    c = np.cumsum(weights, dtype=np.float64)
    if c[-1] <= 0.0:
        return np.arange(min(count, len(weights)), dtype=np.int32)
    q = (np.arange(count) + 0.5) * c[-1] / count
    return np.unique(np.searchsorted(c, q)).astype(np.int32)


def overlap_boxes(lo1, hi1, lo2, hi2, pad=0.0):
    return np.all((hi1 + pad >= lo2) & (hi2 + pad >= lo1), axis=-1)


def box_pairs(lo, hi, pad):
    order = np.argsort(lo[:, 0])
    result = []
    x = lo[order, 0]
    for k, i in enumerate(order):
        end = np.searchsorted(x, hi[i, 0] + pad, side="right")
        js = order[k + 1:end]
        if len(js) == 0:
            continue
        js = js[overlap_boxes(lo[i], hi[i], lo[js], hi[js], pad)]
        result.extend((int(min(i, j)), int(max(i, j))) for j in js)
    return sorted(result)


class Tree:
    def __init__(self, tri, sizes):
        self.t = tri
        self.n = len(tri)
        n = self.n
        if n == 0:
            raise ValueError("Keine Dreiecke")
        limit = 2 * n + 4
        self.lo = np.empty((limit, 3), np.float32)
        self.hi = np.empty((limit, 3), np.float32)
        self.left = np.full(limit, -1, np.int32)
        self.right = np.full(limit, -1, np.int32)
        self.lo[:n] = tri.min(axis=1)
        self.hi[:n] = tri.max(axis=1)
        self.norm = normals(tri)
        self.area = areas(tri).astype(np.float64)
        self.used = n
        self.roots = np.empty(len(sizes), np.int32)

        groups = defaultdict(list)
        start = 0
        for i, size in enumerate(sizes):
            if size < 1:
                raise ValueError("Leere Baumgruppe")
            width = 1 << (int(size) - 1).bit_length()
            groups[width].append((i, start, size))
            start += size

        if start != n:
            raise ValueError("Falsche Gruppengroesse")

        for width, group in groups.items():
            step = max(1, 200000 // width)
            for k in range(0, len(group), step):
                block = group[k:k + step]
                idx = np.array([a[0] for a in block], dtype=np.int32)
                starts = np.array([a[1] for a in block], dtype=np.int32)
                counts = np.array([a[2] for a in block], dtype=np.int32)
                ar = np.arange(width, dtype=np.int32)[None, :]
                ids = starts[:, None] + ar % counts[:, None]
                ids = np.where(ar < counts[:, None], ids, ~ids)
                self.roots[idx] = self._build(ids)

        p = 1 << (len(sizes) - 1).bit_length()
        top = np.resize(self.roots, p).copy()
        top[len(sizes):] = ~top[len(sizes):]
        self.root = int(self._build(top.reshape(1, -1))[0])

    def _build(self, ids):
        rows, width = ids.shape
        data = ids.copy()

        block = width
        while block > 1:
            w = data.reshape(-1, block)
            take = np.where(w < 0, ~w, w)
            centers = self.lo[take] + self.hi[take]
            ax = np.argmax(np.ptp(centers, axis=1), axis=1)
            key = np.take_along_axis(
                centers, ax[:, None, None], axis=2
            )[:, :, 0]
            cut = block // 2
            perm = np.argpartition(key, cut, axis=1)
            w[:] = np.take_along_axis(w, perm, axis=1)
            block //= 2

        cur = np.where(data < 0, -1, data).astype(np.int32)
        while cur.shape[1] > 1:
            a = cur[:, 0::2]
            b = cur[:, 1::2]
            both = (a >= 0) & (b >= 0)
            parent = np.maximum(a, b)
            aa = a[both]
            bb = b[both]
            k = len(aa)
            if k:
                ids2 = np.arange(self.used, self.used + k, dtype=np.int32)
                self.used += k
                self.lo[ids2] = np.minimum(self.lo[aa], self.lo[bb])
                self.hi[ids2] = np.maximum(self.hi[aa], self.hi[bb])
                self.left[ids2] = aa
                self.right[ids2] = bb
                parent[both] = ids2
            cur = parent
        return cur[:, 0]

    def pairs(self, first, second, pad):
        first = np.asarray(first, dtype=np.int32)
        second = np.asarray(second, dtype=np.int32)
        stack = [(first, second)]

        while stack:
            a, b = stack.pop()
            if len(a) == 0:
                continue
            if len(a) > BATCH:
                for k in range(0, len(a), BATCH):
                    stack.append((a[k:k + BATCH], b[k:k + BATCH]))
                continue

            ok = overlap_boxes(self.lo[a], self.hi[a],
                               self.lo[b], self.hi[b], pad)
            a, b = a[ok], b[ok]
            if len(a) == 0:
                continue

            leaf = (a < self.n) & (b < self.n)
            distinct = leaf & (a != b)
            if np.any(distinct):
                yield a[distinct], b[distinct]

            same = (a == b) & ~leaf
            if np.any(same):
                p = a[same]
                l, r = self.left[p], self.right[p]
                stack.append((np.concatenate((l, l, r)),
                              np.concatenate((l, r, r))))

            other = ~same & ~leaf
            if not np.any(other):
                continue

            a, b = a[other], b[other]
            sa = np.max(self.hi[a] - self.lo[a], axis=1)
            sb = np.max(self.hi[b] - self.lo[b], axis=1)
            split = (b < self.n) | ((a >= self.n) & (sa >= sb))
            if np.any(split):
                p, q = a[split], b[split]
                stack.append((np.concatenate((self.left[p], self.right[p])),
                              np.tile(q, 2)))
            if np.any(~split):
                p, q = a[~split], b[~split]
                stack.append((np.tile(p, 2),
                              np.concatenate((self.left[q], self.right[q]))))

    def candidates(self, points, dirs, maxdist, roots=None, radius=None):
        n = len(points)
        if roots is None:
            roots = np.full(n, self.root, np.int32)
        elif np.isscalar(roots):
            roots = np.full(n, roots, np.int32)
        else:
            roots = np.asarray(roots, dtype=np.int32)

        if radius is None:
            md = np.broadcast_to(np.asarray(maxdist, dtype=float), (n,))
            inv = np.divide(
                1.0, dirs,
                out=np.full_like(dirs, 1.0e25, dtype=np.float64),
                where=np.abs(dirs) > 1.0e-14
            )

        stack = [(np.arange(n, dtype=np.int32), roots)]

        while stack:
            q, node = stack.pop()
            if not len(q):
                continue
            if len(q) > BATCH:
                for k in range(0, len(q), BATCH):
                    stack.append((q[k:k + BATCH], node[k:k + BATCH]))
                continue

            if radius is None:
                low = (self.lo[node] - points[q]) * inv[q]
                high = (self.hi[node] - points[q]) * inv[q]
                en = np.minimum(low, high).max(axis=1)
                ex = np.maximum(low, high).min(axis=1)
                ok = (ex >= np.maximum(en, 0.0) - 1.0e-8) & (en <= md[q])
            else:
                ds = np.maximum(
                    np.maximum(self.lo[node] - points[q],
                               points[q] - self.hi[node]), 0.0
                )
                ok = dot(ds, ds) <= radius[q] ** 2 + 1.0e-12

            q, node = q[ok], node[ok]
            leaf = node < self.n
            if np.any(leaf):
                yield q[leaf], node[leaf]

            node, q = node[~leaf], q[~leaf]
            if len(node):
                stack.append((np.tile(q, 2),
                              np.concatenate((self.left[node], self.right[node]))))

    def hits(self, points, dirs, maxdist, roots=None):
        points = np.asarray(points, dtype=np.float64)
        dirs = np.asarray(dirs, dtype=np.float64)
        md = np.broadcast_to(np.asarray(maxdist, dtype=float), (len(points),))

        for q, ids in self.candidates(points, dirs, md, roots):
            t = self.t[ids].astype(np.float64)
            a = t[:, 0]
            e1 = t[:, 1] - a
            e2 = t[:, 2] - a
            direction = dirs[q]
            p = np.cross(direction, e2)
            det = dot(e1, p)
            valid = np.abs(det) > 1.0e-13
            inv = np.divide(1.0, det, out=np.zeros_like(det), where=valid)
            s = points[q] - a
            u = dot(s, p) * inv
            r = np.cross(s, e1)
            v = dot(direction, r) * inv
            d = dot(e2, r) * inv

            valid &= (u >= -1.0e-8) & (v >= -1.0e-8)
            valid &= (u + v <= 1.00000001)
            valid &= (d > 1.0e-6) & (d <= md[q] + 1.0e-8)

            if np.any(valid):
                yield q[valid], ids[valid], d[valid]

    def nearest(self, points):
        points = np.asarray(points, dtype=np.float64)
        verts = self.t.reshape(-1, 3)
        kd = cKDTree(verts)
        best = kd.query(points, k=1)[0].astype(np.float64)
        for q, ids in self.candidates(points, None, None, radius=best):
            d = point_triangle_distance(points[q], self.t[ids])
            np.minimum.at(best, q, d)
        return best


def point_triangle_distance(p, t):
    t = t.astype(np.float64)
    a, b, c = t[:, 0], t[:, 1], t[:, 2]
    n = normalized(np.cross(b - a, c - a))
    h = dot(p - a, n)
    proj = p - n * h[:, None]
    inside = np.ones(len(p), dtype=bool)
    result = np.full(len(p), np.inf)

    for x, y in ((a, b), (b, c), (c, a)):
        e = y - x
        inside &= dot(np.cross(e, proj - x), n) >= -1.0e-12
        u = np.clip(dot(p - x, e) / np.maximum(dot(e, e), 1.0e-30), 0.0, 1.0)
        result = np.minimum(result, length(p - x - e * u[:, None]))

    return np.where(inside, np.abs(h), result)


def triangle_contact(a, b):
    a = a.astype(np.float64)
    b = b.astype(np.float64)
    e = np.roll(a, -1, axis=1) - a
    f = np.roll(b, -1, axis=1) - b
    na = np.cross(e[:, 0], e[:, 1])
    nb = np.cross(f[:, 0], f[:, 1])

    ok = np.ones(len(a), dtype=bool)

    def test(axis):
        aa = np.einsum("ijk,ik->ij", a, axis)
        bb = np.einsum("ijk,ik->ij", b, axis)
        slack = CONTACT * length(axis) + 1.0e-13
        return ((aa.max(axis=1) + slack >= bb.min(axis=1)) &
                (bb.max(axis=1) + slack >= aa.min(axis=1)))

    ok &= test(na)
    ok &= test(nb)

    for i in range(3):
        ok &= test(np.cross(na, e[:, i]))
        ok &= test(np.cross(nb, f[:, i]))
        for j in range(3):
            ok &= test(np.cross(e[:, i], f[:, j]))

    return ok


def clip_polygon(poly, origin, axis, offset=0.0):
    if len(poly) < 3:
        return np.empty((0, 3), dtype=np.float64)
    d = (poly - origin) @ axis + offset
    result = []

    for i in range(len(poly)):
        j = i - 1
        x, y = d[j], d[i]
        if (x >= -1.0e-11) != (y >= -1.0e-11):
            den = x - y
            if abs(den) > 1.0e-20:
                result.append(poly[j] + (poly[i] - poly[j]) * (x / den))
        if y >= -1.0e-11:
            result.append(poly[i])

    return np.asarray(result, dtype=np.float64).reshape(-1, 3)


def flicker_polygon(a, b, na, nb):
    a = a.astype(np.float64)
    b = b.astype(np.float64)
    na = na.astype(np.float64)
    nb = nb.astype(np.float64)
    poly = a.copy()

    for i in range(3):
        edge = b[(i + 1) % 3] - b[i]
        inward = np.cross(edge, nb)
        poly = clip_polygon(poly, b[i], inward)
        if len(poly) < 3:
            return None

    poly = clip_polygon(poly, b[0], nb, FLICKER)
    poly = clip_polygon(poly, b[0], -nb, FLICKER)

    if len(poly) < 3:
        return None

    fan = np.cross(poly[1:-1] - poly[0], poly[2:] - poly[0])
    weights = np.abs(fan @ na) * 0.5
    area = float(weights.sum())

    if area < 1.0e-9:
        return None

    centers = (poly[0] + poly[1:-1] + poly[2:]) / 3.0
    center = (centers * weights[:, None]).sum(axis=0) / area
    gap = abs(float((center - b[0]) @ nb))
    normal = normalized(na + nb)

    probes = [center]
    if area > 0.002:
        probes.append(center * 0.55 + poly[0] * 0.45)
        probes.append(center * 0.55 + poly[len(poly) // 2] * 0.45)

    probes = np.asarray(probes)
    da = (probes - a[0]) @ na
    db = (probes - b[0]) @ nb
    lift = np.maximum(-da / max(float(na @ normal), 0.5),
                      -db / max(float(nb @ normal), 0.5))
    probes += normal * (lift[:, None] + 0.00004)

    return area, center, gap, normal, probes


class Visibility:
    def __init__(self, tree, meta, transparent):
        self.tree = tree
        self.transparent = transparent
        self.size = float(length(tree.hi[tree.root] - tree.lo[tree.root])) + 5.0
        anchors = []

        for cell in meta.get("cells", []):
            if cell.get("frei", False):
                continue
            lo = np.asarray(cell["min"], dtype=float)
            hi = np.asarray(cell["max"], dtype=float)
            if np.min(hi - lo) < 0.12:
                continue
            center = (lo + hi) * 0.5
            anchors.append(center)
            for ax in range(3):
                if hi[ax] - lo[ax] > 1.2:
                    v = np.zeros(3)
                    v[ax] = (hi[ax] - lo[ax]) * 0.29
                    anchors.extend((center + v, center - v))

        self.anchors = np.asarray(anchors, dtype=float).reshape(-1, 3)
        self.kd = cKDTree(self.anchors) if len(self.anchors) else None

    def clear(self, p, d, limit):
        blocked = np.zeros(len(p), dtype=bool)
        for q, ids, dist in self.tree.hits(p, d, limit):
            valid = ~self.transparent[ids]
            blocked[q[valid]] = True
        return ~blocked

    def visible(self, points, ns):
        count = len(points)
        result = np.zeros(count, dtype=bool)
        if count == 0:
            return result

        points = np.asarray(points, dtype=np.float64)
        ns = normalized(np.asarray(ns, dtype=np.float64))

        if self.kd is not None:
            k = min(7, len(self.anchors))
            idx = self.kd.query(points, k=k)[1]
            idx = np.asarray(idx).reshape(count, k)
            for j in range(k):
                todo = np.flatnonzero(~result)
                if not len(todo):
                    break
                delta = self.anchors[idx[todo, j]] - points[todo]
                dist = length(delta)
                d = normalized(delta)
                good = (dot(d, ns[todo]) > 0.02) & (dist > 0.04)
                todo = todo[good]
                if not len(todo):
                    continue
                clear = self.clear(points[todo], d[good], dist[good] - 0.0001)
                result[todo[clear]] = True

        tangent = np.cross(ns, np.array([0.327, 0.754, 0.569]))
        weak = length(tangent) < 0.05
        tangent[weak] = np.cross(ns[weak], np.array([1.0, 0.0, 0.0]))
        tangent = normalized(tangent)
        second = np.cross(ns, tangent)

        for u, v in ((0.0, 0.0), (0.65, 0.25), (-0.65, -0.25),
                     (-0.25, 0.65), (0.25, -0.65)):
            todo = np.flatnonzero(~result)
            if not len(todo):
                break
            d = normalized(ns[todo] + u * tangent[todo] + v * second[todo])
            clear = self.clear(points[todo], d, self.size * 2.0)
            result[todo[clear]] = True

        return result


def read_block(raw, block):
    offset = int(block["offset"])
    n = int(block["triangles"])
    if offset % 4 or offset < 0 or n < 0 or offset + 36 * n > raw.nbytes:
        raise ValueError("Ungueltiger Dreiecksblock")
    a = offset // 4
    t = raw[a:a + n * 9].reshape(n, 3, 3)
    if not np.isfinite(t).all():
        raise ValueError("Nicht endliche Koordinaten")
    valid = areas(t) > 1.0e-11
    return t if np.all(valid) else t[valid]


def load_geometry(meta, raw):
    parts = []
    blocks = []
    sizes = []
    alpha = []

    for source in meta["parts"]:
        if source["kind"] != "ship":
            continue
        local = []
        local_alpha = []
        for surf in source["surfaces"]:
            t = read_block(raw, surf["base"])
            if not len(t):
                continue
            local.append(t)
            local_alpha.append(np.full(len(t), surf.get("transparent", False), bool))
        if not local:
            continue

        size = sum(len(t) for t in local)
        parts.append(source)
        sizes.append(size)
        blocks.extend(local)
        alpha.extend(local_alpha)

    if not parts:
        raise ValueError("Kein auswertbares Schiffsnetz")

    t = np.concatenate(blocks).astype(np.float32, copy=False)
    owner = np.repeat(np.arange(len(parts), dtype=np.int32), sizes)
    return parts, t, sizes, owner, np.concatenate(alpha)


def flicker_and_contacts(tree, pairs, owner, vis):
    roots = tree.roots
    same = np.arange(len(roots), dtype=np.int32)
    if pairs:
        cross = np.asarray(pairs, dtype=np.int32)
        first = np.concatenate((roots[same], roots[cross[:, 0]]))
        second = np.concatenate((roots[same], roots[cross[:, 1]]))
    else:
        first = second = roots.copy()

    contacts = set()
    group = {}
    detail = []
    pending = []
    rejected = 0
    tested = 0

    def flush():
        nonlocal rejected
        if not pending:
            return

        points = np.concatenate([r[8] for r in pending])
        ns = np.concatenate([
            np.repeat(r[7][None, :], len(r[8]), axis=0)
            for r in pending
        ])

        seen = vis.visible(points, ns)
        at = 0

        for i, j, a, b, area, center, gap, normal, probes in pending:
            mask = seen[at:at + len(probes)]
            at += len(probes)
            fraction = float(mask.mean())
            if fraction <= 0.0:
                rejected += 1
                continue

            effective = area * fraction
            key = (i, j)
            if key not in group:
                group[key] = [0.0, np.zeros(3), 0.0, 0]
            row = group[key]
            row[0] += effective
            row[1] += center * effective
            row[2] = max(row[2], gap)
            row[3] += 1
            detail.append((i, j, a, b, effective, center, gap, fraction))

        pending.clear()

    for aa, bb in tree.pairs(first, second, FLICKER):
        tested += len(aa)
        ia, ib = owner[aa], owner[bb]
        cross = ia != ib

        if np.any(cross):
            indexes = np.flatnonzero(cross)
            ca = aa[indexes]
            cb = bb[indexes]
            eligible = overlap_boxes(tree.lo[ca], tree.hi[ca],
                                     tree.lo[cb], tree.hi[cb], CONTACT)
            indexes = indexes[eligible]

            if len(indexes):
                keys = np.minimum(ia[indexes], ib[indexes]).astype(np.int64)
                keys = keys * len(roots) + np.maximum(ia[indexes], ib[indexes])
                done = np.array([
                    (int(k // len(roots)), int(k % len(roots))) in contacts
                    for k in np.unique(keys)
                ])
                unique = np.unique(keys)
                if np.any(done):
                    indexes = indexes[~np.isin(keys, unique[done])]

            if len(indexes):
                ok = triangle_contact(tree.t[aa[indexes]], tree.t[bb[indexes]])
                for x, y in zip(ia[indexes[ok]], ib[indexes[ok]]):
                    contacts.add((int(min(x, y)), int(max(x, y))))

        na, nb = tree.norm[aa], tree.norm[bb]
        ok = dot(na, nb) >= COS_NORMAL

        if not np.any(ok):
            continue

        aa, bb = aa[ok], bb[ok]
        na, nb = na[ok], nb[ok]
        a = tree.t[aa].astype(np.float64)
        b = tree.t[bb].astype(np.float64)

        da = np.einsum("nki,ni->nk", a - b[:, :1], nb)
        db = np.einsum("nki,ni->nk", b - a[:, :1], na)
        ok = ((da.min(axis=1) <= FLICKER + 1.0e-7) &
              (da.max(axis=1) >= -FLICKER - 1.0e-7) &
              (db.min(axis=1) <= FLICKER + 1.0e-7) &
              (db.max(axis=1) >= -FLICKER - 1.0e-7))

        for k in range(3):
            edge = b[:, (k + 1) % 3] - b[:, k]
            axis = np.cross(edge, nb)
            side = np.einsum("nki,ni->nk", a - b[:, k:k + 1], axis)
            ok &= side.max(axis=1) > 1.0e-11
            edge = a[:, (k + 1) % 3] - a[:, k]
            axis = np.cross(edge, na)
            side = np.einsum("nki,ni->nk", b - a[:, k:k + 1], axis)
            ok &= side.max(axis=1) > 1.0e-11

        for k in np.flatnonzero(ok):
            poly = flicker_polygon(a[k], b[k], na[k], nb[k])
            if poly is None:
                continue
            area, center, gap, normal, probes = poly
            x, y = int(aa[k]), int(bb[k])
            i, j = int(owner[x]), int(owner[y])
            if i > j:
                i, j, x, y = j, i, y, x
            pending.append((i, j, x, y, area, center, gap, normal, probes))
            if len(pending) >= 512:
                flush()

    flush()

    records = []
    for (i, j), (area, center, gap, count) in group.items():
        records.append({
            "cat": "F", "i": i, "j": j,
            "area": area, "p": center / area,
            "extra": "max_mm=%.3f paare=%d%s" % (
                gap * 1000, count, " intern" if i == j else "")
        })

    return records, detail, contacts, tested, rejected


def material_intervals(tree, origins, dirs, limit, roots):
    q_all, d_all, n_all = [], [], []

    for q, ids, d in tree.hits(origins, dirs, limit, roots):
        cosine = dot(tree.norm[ids], dirs[q])
        keep = np.abs(cosine) > 1.0e-7
        q_all.append(q[keep])
        d_all.append(d[keep])
        n_all.append(cosine[keep])

    if not q_all:
        return {}, 0

    q = np.concatenate(q_all)
    d = np.concatenate(d_all)
    norm = np.concatenate(n_all)

    if not len(q):
        return {}, 0

    order = np.lexsort((d, q))
    q, d, norm = q[order], d[order], norm[order]

    starts = np.flatnonzero(np.r_[True,
        (q[1:] != q[:-1]) | (np.diff(d) > 0.00001)
    ])
    counts = np.diff(np.r_[starts, len(q)])
    sums = np.add.reduceat(-np.sign(norm).astype(np.int32), starts)
    cosines = np.maximum.reduceat(np.abs(norm), starts)
    q, d = q[starts], d[starts]
    delta = np.sign(sums).astype(np.int32)
    keep = delta != 0
    q, d, delta, cosines = q[keep], d[keep], delta[keep], cosines[keep]

    if not len(q):
        return {}, 0

    boundaries = np.flatnonzero(np.r_[True, q[1:] != q[:-1], True])
    result = {}
    bad = 0

    for start, end in zip(boundaries[:-1], boundaries[1:]):
        sub = delta[start:end]
        balance = int(sub.sum())
        if balance != 0:
            bad += 1

        threshold = max(0, balance)
        depth = 0
        opened = None
        intervals = []

        for k in range(start, end):
            old = depth
            depth += int(delta[k])
            if old <= threshold < depth:
                opened = (float(d[k]), float(cosines[k]))
            elif old > threshold >= depth and opened is not None:
                if d[k] > opened[0] + 0.00001:
                    intervals.append((
                        opened[0], float(d[k]),
                        opened[1], float(cosines[k])
                    ))
                opened = None

        if intervals:
            result[int(q[start])] = intervals

    return result, bad


def penetrations(tree, pairs, contacts, grid):
    lo = tree.lo[tree.roots].astype(np.float64)
    hi = tree.hi[tree.roots].astype(np.float64)
    candidates = []
    records = []
    bad_rays = 0
    ray_total = 0

    for i, j in pairs:
        low = np.maximum(lo[i], lo[j])
        high = np.minimum(hi[i], hi[j])
        size = high - low
        if np.min(size) <= 0.00001:
            continue
        if np.min(size) <= DEPTH and (i, j) in contacts:
            continue
        candidates.append((i, j, low, high, size))

    for base in range(0, len(candidates), 96):
        batch = candidates[base:base + 96]
        orig, dirs, lim, ra, rb = [], [], [], [], []
        desc = []
        start = 0

        for i, j, low, high, size in batch:
            axis = int(np.argmin(size))
            u, v = (axis + 1) % 3, (axis + 2) % 3
            nu = min(grid, max(5, int(math.ceil(size[u] / 0.045))))
            nv = min(grid, max(5, int(math.ceil(size[v] / 0.045))))
            count = nu * nv
            ar = np.arange(count)
            p = np.tile(low, (count, 1))
            p[:, u] += ((ar % nu + 0.417) / nu) * size[u]
            p[:, v] += ((ar // nu + 0.563) / nv) * size[v]
            p[:, axis] = min(lo[i, axis], lo[j, axis]) - 0.01
            d = np.zeros((count, 3))
            d[:, axis] = 1.0
            maxdist = max(hi[i, axis], hi[j, axis]) - p[0, axis] + 0.01

            orig.append(p)
            dirs.append(d)
            lim.append(np.full(count, maxdist))
            ra.append(np.full(count, tree.roots[i], np.int32))
            rb.append(np.full(count, tree.roots[j], np.int32))
            cell = size[u] * size[v] / count
            desc.append((i, j, axis, start, start + count, cell, nu, nv))
            start += count

        if not orig:
            continue

        orig = np.concatenate(orig)
        dirs = np.concatenate(dirs)
        lim = np.concatenate(lim)
        ra, rb = np.concatenate(ra), np.concatenate(rb)
        ia, bad1 = material_intervals(tree, orig, dirs, lim, ra)
        ib, bad2 = material_intervals(tree, orig, dirs, lim, rb)
        bad_rays += bad1 + bad2
        ray_total += len(orig) * 2

        for i, j, axis, start, end, cell, nu, nv in desc:
            volume = 0.0
            foot = 0.0
            maxdepth = 0.0
            best = None
            hits = 0

            for k in range(start, end):
                if k not in ia or k not in ib:
                    continue

                occupied = False
                for a0, a1, an0, an1 in ia[k]:
                    for b0, b1, bn0, bn1 in ib[k]:
                        left, right = max(a0, b0), min(a1, b1)
                        if right <= left + 0.00001:
                            continue

                        occupied = True
                        d = right - left
                        volume += d * cell
                        c0 = an0 if a0 >= b0 else bn0
                        c1 = an1 if a1 <= b1 else bn1
                        depth = d * min(c0, c1)

                        if depth > maxdepth:
                            maxdepth = depth
                            best = orig[k] + dirs[k] * ((left + right) * 0.5)

                if occupied:
                    hits += 1
                    foot += cell

            if volume > 0.0:
                contacts.add((i, j))

            if maxdepth > DEPTH and best is not None:
                records.append({
                    "cat": "D", "i": i, "j": j,
                    "area": foot, "p": best,
                    "volume": volume, "depth": maxdepth,
                    "extra": "tiefe_mm=%.2f vol_l=%.4f raster=%dx%d treffer=%d" % (
                        maxdepth * 1000, volume * 1000, nu, nv, hits)
                })

    return records, bad_rays, ray_total


def visible_areas(tree, sizes, vis, requested):
    result = {}
    offsets = np.r_[0, np.cumsum(sizes)]
    ids_all = []
    part_all = []
    weight_all = []

    for i in sorted(requested):
        a, b = offsets[i:i + 2]
        weights = tree.area[a:b]
        total = float(weights.sum())
        if total <= 0.0:
            result[i] = 0.0
            continue

        idx = sample_ids(weights, 24) + a
        if len(weights) <= 24:
            weight = weights.copy()
        else:
            weight = np.full(len(idx), total / len(idx))

        ids_all.append(idx)
        part_all.append(np.full(len(idx), i, np.int32))
        weight_all.append(weight)

    if not ids_all:
        return result

    ids_all = np.concatenate(ids_all)
    part_all = np.concatenate(part_all)
    weight_all = np.concatenate(weight_all)
    sums = np.zeros(len(sizes), dtype=np.float64)

    for k in range(0, len(ids_all), 2048):
        sl = slice(k, k + 2048)
        ids = ids_all[sl]
        ns = tree.norm[ids].astype(np.float64)
        p = tree.t[ids].mean(axis=1).astype(np.float64) + ns * 0.00004
        mask = vis.visible(p, ns)
        np.add.at(sums, part_all[sl], weight_all[sl] * mask)

    for i in requested:
        result[i] = float(sums[i])

    return result


def floating(tree, parts, contacts, visible):
    linked = set()
    for i, j in contacts:
        linked.add(i)
        linked.add(j)

    records = []
    for i, p in enumerate(parts):
        if i in linked:
            continue
        root = tree.roots[i]
        center = (tree.lo[root] + tree.hi[root]) * 0.5
        loose = p.get("loose", False)
        records.append({
            "cat": "S", "i": i, "j": None,
            "area": visible.get(i, 0.0),
            "p": center,
            "extra": "lose" if loose else "ohne_Kontakt"
        })
    return records


def relief_samples(tree, count):
    weights = tree.area
    large = sample_ids(weights, count)
    uniform = np.linspace(
        0, tree.n - 1, min(tree.n, count), dtype=np.int32
    )
    idx = np.unique(np.r_[large, uniform])
    n = tree.norm[idx].astype(np.float64)
    p = tree.t[idx].astype(np.float64).mean(axis=1)
    start = p - n * 0.00005
    h = np.full(len(p), np.inf)

    for q, ids, d in tree.hits(start, -n, 0.16):
        co = dot(n[q], tree.norm[ids])
        valid = (co > 0.985) & (d > 0.00015) & (ids != idx[q])
        np.minimum.at(h, q[valid], d[valid] + 0.00005)

    good = np.isfinite(h) & (h <= 0.15)
    return idx[good], p[good], n[good], h[good]


def lod_checks(meta, raw, part_index, samples, vis):
    records = []
    stats = defaultdict(int)
    audit = []
    next_orbit = 0

    for p in meta["parts"]:
        orbit = p["kind"] == "orbit"
        external_id = int(p["id"])
        i = part_index.get(external_id)
        if i is None and not orbit:
            continue

        for surf in p["surfaces"]:
            lods = surf.get("lods", [])
            status = surf.get("lod_status", "unavailable")
            stats[status] += 1
            audit.append((
                external_id, p["name"], p["kind"], surf["surface"],
                status, len(lods), p.get("lod_bias"),
                p.get("visibility_end"),
                surf.get("source_lod_edges_inactive", [])
            ))

            if not lods:
                continue

            base = read_block(raw, surf["base"])
            if not len(base):
                continue

            fine = Tree(base, [len(base)])
            ids, points, ns, relief = relief_samples(fine, samples)
            stats["relief_probes"] += len(ids)

            if not len(ids):
                stats["without_relief"] += 1
                continue

            if not orbit:
                seen = vis.visible(points + ns * 0.00004, ns)
                ids, points, ns, relief = (
                    ids[seen], points[seen], ns[seen], relief[seen]
                )

            if not len(ids):
                continue

            for level, lod in enumerate(lods, 1):
                coarse = read_block(raw, lod)
                if not len(coarse):
                    stats["empty_lod"] += 1
                    continue

                low = Tree(coarse, [len(coarse)])
                error = low.nearest(points)
                failure = error > relief + 0.00015

                if not np.any(failure):
                    continue

                severity = error - relief
                severity[~failure] = -np.inf
                worst = int(np.argmax(severity))
                bad_area = float(fine.area[ids[failure]].sum())

                records.append({
                    "cat": "L",
                    "i": i if not orbit else None,
                    "j": None,
                    "orbit_name": p["name"] if orbit else None,
                    "external_id": external_id,
                    "area": bad_area,
                    "p": points[worst],
                    "extra": (
                        "%sL%d surf=%d fehler_mm=%.3f aufsatz_mm=%.3f "
                        "edge=%.6g tri=%d/%d proben=%d/%d"
                    ) % (
                        "ORBIT_" if orbit else "",
                        level, int(surf["surface"]),
                        error[worst] * 1000,
                        relief[worst] * 1000,
                        float(lod["edge_length"]),
                        len(coarse), len(base),
                        int(failure.sum()), len(failure)
                    )
                })

    return records, stats, audit


def ident(parts, i):
    if i is None:
        return "-"
    p = parts[i]
    return "%d:%s@%s" % (
        int(p["id"]), p["name"], p.get("raum", "") or "aussen"
    )


def location(p, middle):
    return "x=%+.3f y=%+.3f z=%+.3f s=%.3f" % (
        p[0], p[1], p[2], middle - p[2]
    )


def row(record, parts, middle):
    a = ident(parts, record["i"])
    if record.get("orbit_name"):
        a = "%d:%s" % (record["external_id"], record["orbit_name"])
    b = ident(parts, record.get("j"))
    return "%s %10.3f  %-30s %-30s %s  %s" % (
        record["cat"], record["area"] * 10000,
        a, b, location(record["p"], middle), record["extra"]
    )


def run(name, args):
    t0 = time.perf_counter()
    meta_path = OUT / (name + ".json")
    bin_path = OUT / (name + ".bin")

    with meta_path.open(encoding="utf-8") as f:
        meta = json.load(f)

    if meta["version"] != 1:
        raise ValueError("Unbekannte Exportversion")
    if int(meta["bytes"]) != bin_path.stat().st_size:
        raise ValueError("BIN und JSON passen nicht zusammen")

    raw = np.memmap(bin_path, dtype="<f4", mode="r")
    parts, tri, sizes, owner, transparent = load_geometry(meta, raw)

    print("\n%s Teile=%d Dreiecke=%d" % (name, len(parts), len(tri)),
          flush=True)

    tree = Tree(tri, sizes)
    lo, hi = tree.lo[tree.roots], tree.hi[tree.roots]
    pairs = box_pairs(lo, hi, FLICKER)
    vis = Visibility(tree, meta, transparent)
    marks = [("Baum", time.perf_counter() - t0)]

    f, detail, contacts, tested, hidden = flicker_and_contacts(
        tree, pairs, owner, vis
    )
    marks.append(("F_Kontakt", time.perf_counter() - t0))

    d, bad_rays, total_rays = penetrations(tree, pairs, contacts, args.grid)
    marks.append(("D", time.perf_counter() - t0))

    linked = set()
    for i, j in contacts:
        linked.update((i, j))

    requested = set(range(len(parts))) - linked
    for hit in d:
        requested.update((hit["i"], hit["j"]))

    visible = visible_areas(tree, sizes, vis, requested)

    for hit in d:
        i, j = hit["i"], hit["j"]
        hit["extra"] += " proj_cm2=%.3f" % (hit["area"] * 10000)
        hit["area"] = min(
            hit["area"],
            visible.get(i, 0.0) + visible.get(j, 0.0)
        )

    s = floating(tree, parts, contacts, visible)
    marks.append(("S_Sicht", time.perf_counter() - t0))

    part_index = {int(p["id"]): k for k, p in enumerate(parts)}
    lod, lod_stats, audit = lod_checks(
        meta, raw, part_index, args.samples, vis
    )
    marks.append(("L", time.perf_counter() - t0))

    records = f + d + s + lod
    records.sort(key=lambda r: (-r["area"], r["cat"]))
    middle = float(meta.get("mitte", 0.0))
    total = time.perf_counter() - t0

    sum_f = sum(r["area"] for r in f)
    sum_d = sum(r["volume"] for r in d)
    loose = sum(r["extra"] == "lose" for r in s)
    orbit_l = sum(bool(r.get("orbit_name")) for r in lod)

    summary = (
        "SUMME %s Teile=%d Tri=%d F=%d F_m2=%.6f "
        "D=%d D_l=%.4f S=%d S_lose=%d L=%d L_orbit=%d "
        "Zeit_s=%.2f"
    ) % (
        name, len(parts), len(tri), len(f), sum_f,
        len(d), sum_d * 1000, len(s), loose, len(lod), orbit_l, total
    )

    header = (
        "K     cm2*  Teil_A                         "
        "Teil_B                         Ort und Messwerte"
    )

    output = OUT / (name + ".txt")
    with output.open("w", encoding="utf-8", newline="\n") as out:
        def write(line=""):
            out.write(str(line) + "\n")

        write("SCHIFFPRUEF " + name)
        write("Builder " + str(meta.get("builder")))
        write("Alle Laengen in m, sofern nicht anders angegeben.")
        write("F = sichtbare Ueberlappung, Abstand <= 1.5 mm, Winkel <= 1 Grad.")
        write("D = geschaetzte Materialueberlappung ueber 30 mm.")
        write("S = kein Kontakt innerhalb 0.25 mm.")
        write("L = LOD-Abweichung groesser als gemessene Aufsatzhoehe.")
        write("cm2* = Flaechenprioritaet je nach Befundart.")
        write("F: sichtbare Paarflaeche. D: begrenzte Projektionsflaeche.")
        write("S: sichtbare Stichprobenflaeche. L: betroffene Stichprobendreiecke.")
        write("Sichtbarkeit ueber Raumzeugen und fuenf Aussenrichtungen.")
        write("D und L sind Stichproben. Offene Netze koennen D verfaelschen.")
        write("D-Tiefe = maximale normalenkorrigierte Schnittintervalllaenge.")
        write("F-Summe zaehlt Paarflaechen, keine geometrische Vereinigung.")
        write("Orbit wird nur unter L geprueft.")
        write("LOD-Schwellwert " + str(meta.get("mesh_lod_threshold")))
        write("Projekt-Schwellwert " + str(meta.get("project_lod_threshold")))
        write("Kameras " + json.dumps(meta.get("cameras", []), ensure_ascii=True))
        write("AABB-Teilepaare %d" % len(pairs))
        write("Dreieckskandidaten %d" % tested)
        write("F ohne Sichtzeugnis %d" % hidden)
        write("Unbalancierte D-Strahlen %d von %d" % (bad_rays, total_rays))
        write("LOD-Status " + json.dumps(dict(lod_stats), sort_keys=True))
        write("Kumulative Zeiten " + str(marks))

        for note in meta.get("notes", []):
            write("EXPORT " + str(note))

        write()
        write(header)
        for r in records:
            write(row(r, parts, middle))

        write()
        write("F EINZELNE DREIECKSPAARE")
        write("Globale Dreiecksnummern nach Entfernen entarteter Dreiecke.")
        for i, j, a, b, ar, center, gap, fraction in sorted(
                detail, key=lambda x: -x[4]):
            write(
                "%s %s tri=%d/%d cm2=%.6f mm=%.4f sichtbar=%.3f %s"
                % (ident(parts, i), ident(parts, j), a, b,
                   ar * 10000, gap * 1000, fraction,
                   location(center, middle))
            )

        write()
        write("NETZE UND SICHTWEITEN")
        offsets = np.r_[0, np.cumsum(sizes)]
        for i, p in enumerate(parts):
            write(
                "%s tri=%d..%d buendel=%s bias=%s range=%s..%s "
                "quelle_range=%s pfad=%s node=%s"
                % (
                    ident(parts, i), offsets[i], offsets[i + 1] - 1,
                    p.get("bundled"), p.get("lod_bias"),
                    p.get("visibility_begin"), p.get("visibility_end"),
                    p.get("source_visibility_end"),
                    p.get("resource_path", ""), p.get("node", "")
                )
            )

        write()
        write("LOD INVENTAR")
        for entry in audit:
            write(
                "id=%s name=%s typ=%s surf=%s status=%s stufen=%s "
                "bias=%s ende=%s inaktive_quellstufen=%s" % entry
            )

        write()
        write(summary)

    print(header)

    shown = []
    for cat in ("F", "D", "S", "L"):
        subset = [r for r in records if r["cat"] == cat]
        shown.extend(subset[:args.top])
    shown.sort(key=lambda r: -r["area"])

    for r in shown:
        print(row(r, parts, middle))

    print("Bericht:", output)
    print("LOD-Status:", dict(lod_stats))
    print("D-Strahlen unbalanciert: %d / %d" % (bad_rays, total_rays))
    print("Zeiten:", " ".join("%s=%.1fs" % m for m in marks))
    print(summary, flush=True)
    return summary


def main():
    parser = argparse.ArgumentParser(
        description="Geometriepruefung fuer Cargocrawler"
    )
    parser.add_argument("names", nargs="*")
    parser.add_argument("--top", type=int, default=5)
    parser.add_argument("--grid", type=int, default=13)
    parser.add_argument("--samples", type=int, default=192)
    args = parser.parse_args()

    if args.top < 0 or args.grid < 5 or args.samples < 8:
        parser.error("top >= 0, grid >= 5, samples >= 8")

    names = args.names or sorted(p.stem for p in OUT.glob("*.json"))
    if not names:
        parser.error("Keine Exporte gefunden")

    summaries = []
    failed = False

    for name in names:
        if Path(name).name != name or ".." in name:
            print("Ungueltiger Name:", name, file=sys.stderr)
            failed = True
            continue
        try:
            summaries.append(run(name, args))
        except Exception as exc:
            import traceback
            print("FEHLER %s: %s" % (name, exc), file=sys.stderr)
            traceback.print_exc()
            failed = True

    if len(names) > 1:
        print("\nGESAMTUEBERSICHT")
        for line in summaries:
            print(line)

    return int(failed)


if __name__ == "__main__":
    sys.exit(main())

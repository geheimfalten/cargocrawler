"""Wertet die Schnitte aus tools/modellnaht.gd aus.   python tools/modellnaht.py [Modell ...]
Sucht (1) Teile, die im heilen Modell frei schweben, (2) Schnittstuecke aus mehreren Brocken, zwischen denen Luft ist,
(3) doppelte Waende: zwei Haeute mit Hohlraum, deckungsgleiche Flaechen, ineinander steckende Koerper.   Ausgabe: .tmp/modelle.json"""
import glob, json, os, sys
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

def lies(pfad):
    d = open(pfad, "rb").read(); i = 0
    def netz():
        nonlocal i
        n = int.from_bytes(d[i:i+4], "little"); i += 4
        v = np.frombuffer(d, "<f4", n * 3, i).reshape(-1, 3, 3).astype(float); i += n * 12
        return v
    ganz = netz(); schnitte = []
    for _ in range(5):
        k = int.from_bytes(d[i:i+4], "little"); i += 4
        schnitte.append([netz() for _ in range(k)])
    return ganz, schnitte

def schalen(t, eps):
    """Zusammenhang ueber gemeinsame Ecken -> Schalennummer je Dreieck"""
    p = np.round(t.reshape(-1, 3) / eps).astype(np.int64)
    _, e = np.unique(p, axis=0, return_inverse=True); e = e.reshape(-1, 3); n = e.max() + 1
    g = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 2]])), (n, n))
    return connected_components(g, directed=False)[1][e[:, 0]]

def punkte(t, h):
    """Tastpunkte auf den Dreiecken, Abstand etwa h, schmale Dreiecke bekommen wenige Reihen -> Punkte, Dreieck"""
    l = np.stack([np.linalg.norm(t[:, (k + 1) % 3] - t[:, k], axis=1) for k in range(3)], 1); k = l.argmax(1); r = np.arange(len(t))
    a, b, c = t[r, k], t[r, (k + 1) % 3], t[r, (k + 2) % 3]; g = np.maximum(l.max(1), 1e-12)
    hoehe = np.linalg.norm(np.cross(b - a, c - a), axis=1) / g
    nu = np.maximum(1, np.ceil(g / h)).astype(int); nv = np.maximum(1, np.ceil(hoehe / h)).astype(int); P = []; D = []
    for x, y in np.unique(np.c_[nu, nv], axis=0):
        w = np.where((nu == x) & (nv == y))[0]
        for z in range(y + 1): # Reihen von der Grundseite zur Spitze
            v = z / y; m = max(1, int(np.ceil(x * (1 - v)))) if v < 1 else 0
            u = np.linspace(0, 1, m + 1)[None, :, None] if m else np.zeros((1, 1, 1))
            e0 = (a + (c - a) * v)[w][:, None]; e1 = (b + (c - b) * v)[w][:, None]
            P.append((e0 + (e1 - e0) * u).reshape(-1, 3)); D.append(np.repeat(w, u.shape[1]))
    return np.concatenate(P), np.concatenate(D)

def windung(q, t):
    """Windungszahl der Punkte q im Netz t (0 = draussen)"""
    out = np.zeros(len(q))
    for i, x in enumerate(q):
        a, b, c = t[:, 0] - x, t[:, 1] - x, t[:, 2] - x
        la, lb, lc = (np.linalg.norm(k, axis=1) for k in (a, b, c))
        z = np.einsum("ij,ij->i", a, np.cross(b, c)); nn = la * lb * lc + np.einsum("ij,ij->i", a, b) * lc + np.einsum("ij,ij->i", b, c) * la + np.einsum("ij,ij->i", c, a) * lb
        out[i] = np.arctan2(z, nn).sum() / (2 * np.pi)
    return np.abs(out)

def gruppen(t, L, tol):
    """Brocken, die sich weder beruehren noch durchdringen -> Gruppe je Dreieck, Abstaende"""
    s = schalen(t, max(L * 2e-5, 5e-5)); n = s.max() + 1
    if n == 1: return s, {}
    fl = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1).sum() / 2
    h = max(np.sqrt(fl / 40000), tol * 0.5)
    P, D = punkte(t, h); S = s[D]; baum = cKDTree(P)
    par = np.arange(n)
    def f(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    pa = baum.query_pairs(tol, output_type="ndarray")
    pa = pa[S[pa[:, 0]] != S[pa[:, 1]]]
    for a, b in np.unique(np.sort(np.c_[S[pa[:, 0]], S[pa[:, 1]]], axis=1), axis=0) if len(pa) else []: par[f(a)] = f(b)
    # was sich nur grob nahe kommt, dort feiner abtasten
    G = np.array([f(x) for x in range(n)])
    if len(np.unique(G)) > 1 and h > tol * 0.6:
        pa = baum.query_pairs(h * 1.6, output_type="ndarray"); g = G[S]; pa = pa[g[pa[:, 0]] != g[pa[:, 1]]]
        if len(pa):
            k = np.sort(np.c_[g[pa[:, 0]], g[pa[:, 1]]], axis=1); u, inv = np.unique(k, axis=0, return_inverse=True); inv = inv.ravel()
            for i, (ga, gb) in enumerate(u):
                if f(ga) == f(gb): continue
                w = pa[inv == i]; w = w[np.argsort(np.linalg.norm(P[w[:, 0]] - P[w[:, 1]], axis=1))]
                orte = []
                for x, y in w[:400]:
                    m = (P[x] + P[y]) / 2
                    if all(np.linalg.norm(m - o) > h * 2 for o in orte): orte.append(m)
                    if len(orte) >= 10: break
                for m in orte:
                    lo, hi = t.min(1), t.max(1); r = h * 1.7
                    nah = np.all((lo <= m + r) & (hi >= m - r), axis=1); teile = []
                    for gg in (ga, gb):
                        tt = t[nah & (G[s] == gg)]
                        if not len(tt): break
                        # Dreiecke bis in die Naehe verfeinern
                        for _ in range(14):
                            la = np.max(np.linalg.norm(tt - np.roll(tt, 1, 1), axis=2), axis=1)
                            if la.max() < h * 2 or len(tt) > 6000: break
                            gr = la > h * 2; x = tt[gr]; mm = (x + np.roll(x, -1, 1)) / 2
                            neu = np.concatenate([np.stack([x[:, 0], mm[:, 0], mm[:, 2]], 1), np.stack([mm[:, 0], x[:, 1], mm[:, 1]], 1), np.stack([mm[:, 2], mm[:, 1], x[:, 2]], 1), np.stack([mm[:, 0], mm[:, 1], mm[:, 2]], 1)])
                            tt = np.concatenate([tt[~gr], neu]); tt = tt[np.all((tt.min(1) <= m + r) & (tt.max(1) >= m - r), axis=1)]
                        q = punkte(tt, tol * 0.6)[0]; q = q[np.linalg.norm(q - m, axis=1) < r]; teile.append(q)
                    if len(teile) == 2 and len(teile[0]) and len(teile[1]) and cKDTree(teile[0]).query(teile[1])[0].min() < tol:
                        par[f(ga)] = f(gb); break
    G = np.array([f(x) for x in range(n)])
    # steckt ein Brocken ganz im Material der anderen, haelt er
    for g in np.unique(G):
        mein = G[s] == g; q = t[mein].mean(1); q = q[np.linspace(0, len(q) - 1, min(4, len(q))).astype(int)]
        rest = t[~mein]
        if len(rest) and np.median(windung(q, rest)) > 0.6:
            o = S[cKDTree(P[G[S] != g]).query(q[0])[1]] if False else None
            Q = np.where(G[S] != g)[0]; j = Q[cKDTree(P[Q]).query(q[0])[1]]; par[f(g)] = f(S[j])
    G = np.array([f(x) for x in range(n)]); _, G = np.unique(G, return_inverse=True); return G[s], {"P": P, "g": G[S]}

def brocken(t, L):
    """Freie Brocken ausser dem groessten: [Laenge, Abstand, Flaeche, Mitte]"""
    if len(t) == 0: return []
    tol = max(0.003, L * 0.002); g, x = gruppen(t, L, tol); n = g.max() + 1
    if n == 1: return []
    fl = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1) / 2
    A = np.bincount(g, fl); haupt = A.argmax(); out = []
    for k in range(n):
        if k == haupt: continue
        w = t[g == k].reshape(-1, 3); lang = np.ptp(w, axis=0).max(); ich = x["g"] == k
        ab = cKDTree(x["P"][~ich]).query(x["P"][ich])[0].min()
        if lang >= max(0.02, L * 0.02): out.append([round(float(lang), 3), round(float(ab), 4), round(float(A[k] / A.sum()), 4), [round(float(v), 2) for v in w.mean(0)]])
    return sorted(out, reverse=True)

def waende(t, L):
    """Anteil der Oberflaeche mit: zwei Haeuten, deckungsgleichen Flaechen, doppeltem Material"""
    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]); la = np.linalg.norm(n, axis=1); ok = la > 1e-12; t = t[ok]; n = n[ok] / la[ok][:, None]; la = la[ok]
    rng = np.random.default_rng(3); K = 260
    w = rng.choice(len(t), K, p=la / la.sum()); r = np.sqrt(rng.random(K)); s = rng.random(K)
    P = (1 - r)[:, None] * t[w, 0] + (r * (1 - s))[:, None] * t[w, 1] + (r * s)[:, None] * t[w, 2]; N = n[w]
    e1, e2 = t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]
    def strahl(o, d):
        h = np.cross(d, e2); a = np.einsum("ij,ij->i", e1, h)
        with np.errstate(all="ignore"):
            f = 1 / a; q = o - t[:, 0]; u = f * np.einsum("ij,ij->i", q, h); c = np.cross(q, e1); v = f * (c @ d); x = f * np.einsum("ij,ij->i", e2, c)
            m = (np.abs(a) > 1e-14) & (u >= 0) & (v >= 0) & (u + v <= 1) & (x > -1e-6)
        i = np.where(m)[0]; i = i[np.argsort(x[i])]; return x[i], n[i] @ d
    def muster(o, d):
        """von aussen hinein: [Dicke, Luft, Dicke, dahinter noch etwas], sonst None"""
        x, c = strahl(o - d * 0.0005, d)
        if len(x) < 4 or np.where(c < 0, 1, -1).sum() != 0: return None # Start steckt schon im Material
        st = np.cumsum(np.where(c < 0, 1, -1)); z = [(x[0], st[0], c[0])]
        for i in range(1, len(x)):
            if x[i] - z[-1][0] < 2e-5 and False: continue
            z.append((x[i], st[i], c[i]))
        if st[0] != 1: return None
        k = next((i for i in range(1, len(z)) if z[i][1] == 0), None)
        if k is None or k + 1 >= len(z): return None
        k2 = next((i for i in range(k + 2, len(z)) if z[i][1] == 0), None)
        if k2 is None or min(abs(z[i][2]) for i in (k, k + 1, k2)) < 0.94: return None
        a, g, b = z[k][0] - z[0][0], z[k + 1][0] - z[k][0], z[k2][0] - z[k + 1][0]
        if g < 0.0015 or g > 0.16 or a > 0.12 or b > 0.12 or g < 0.25 * min(a, b): return None
        weiter = z[k2 + 1][0] - z[k2][0] if k2 + 1 < len(z) else 0.0
        return a, g, b, weiter
    haut = []; wo = []; deck = 0; dopp = 0
    for i in range(K):
        x, c = strahl(P[i] + N[i] * 0.0004, -N[i])
        m = (x < 0.0016) & (np.abs(c) > 0.97)
        if m.sum() >= 2 and (c[m] < 0).sum() >= 2: deck += 1
        if len(x) >= 3 and np.where(c < 0, 1, -1).sum() == 0:
            st = np.cumsum(np.where(c < 0, 1, -1)); lg = np.diff(x)
            if st[0] == 1 and lg[(st[:-1] >= 2)].sum() > 0.004: dopp += 1
        q = muster(P[i], -N[i])
        if q:
            u = np.cross(N[i], [0.3, 0.9, 0.1]); u /= np.linalg.norm(u); v = np.cross(N[i], u); r = max(2.0 * sum(q[:3]), 0.03, L * 0.04) # beide Haeute laufen ein Stueck weit nebeneinander her
            treffer = [muster(P[i] + (u * x_ + v * y_) * r + N[i] * 0.002, -N[i]) for x_, y_ in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            if sum(1 for z in treffer if z and abs(z[1] - q[1]) < 0.3 * q[1] and abs(z[0] - q[0]) < 0.5 * q[0] + 0.002) >= 3: haut.append(q); wo.append((P[i], N[i], q))
    o = {"deckungsgleich": round(deck / K, 3), "ineinander": round(dopp / K, 3), "zwei_haeute": round(len(haut) / K, 3)}
    if haut:
        o["ort"] = [[round(float(v), 3) for v in x] for x in wo[0][:2]]
        h = np.median(np.array(haut), axis=0); o["haeute_mm"] = [int(round(v * 1000)) for v in h[:3]]; o["dahinter_mm"] = int(round(h[3] * 1000))
    return o

def eins(pfad):
    name = os.path.basename(pfad)[:-4]
    try:
        ganz, schnitte = lies(pfad); L = float(np.ptp(ganz.reshape(-1, 3), axis=0).max())
        o = {"modell": name, "laenge": round(L, 3), "dreiecke": len(ganz), "schwebt": brocken(ganz, L), "schnitte": []}
        for k, teile in enumerate(schnitte):
            for p in teile:
                x = [q for q in brocken(p, L)]
                if x: o["schnitte"].append({"schnitt": k, "stuecke": len(teile), "brocken": x})
        o.update(waende(ganz[:, ::-1], L)); return o # im Spiel laufen die Ecken andersherum
    except Exception as e: return {"modell": name, "fehler": repr(e)}

if __name__ == "__main__":
    try:
        import ctypes; ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)
    except Exception: pass
    ziel = next((a[5:] for a in sys.argv[1:] if a.startswith("ziel=")), "modelle"); nur = [a for a in sys.argv[1:] if not a.startswith("ziel=")]; alle = [f".tmp/{ziel}/{n}.bin" for n in nur] or sorted(glob.glob(f".tmp/{ziel}/*.bin"))
    with ProcessPoolExecutor(1 if nur else 3) as ex: R = list(ex.map(eins, alle, chunksize=2))
    if nur:
        for r in R: print(json.dumps(r, ensure_ascii=False)[:1500])
    else:
        json.dump(R, open(f".tmp/{ziel}.json", "w", encoding="utf-8"), ensure_ascii=False); print(len(R), "Modelle,", sum("fehler" in r for r in R), "Fehler")

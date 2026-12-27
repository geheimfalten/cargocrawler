"""Rechnet zu den Netzen aus tools/doppelsuche.gd, was worin steckt. Aufruf ueber tools/doppelsuche.sh.
TEIL|ort|a in b|Prozent der Oberflaeche von a in b|Mitte|Groesse      BUENDIG|ort|a + b|gemeinsame Flaeche in cm2|Mitte
MODELL|name|Koerper|groesster steckender Koerper: Groesse, Prozent, in Groesse|doppelte Flaeche in Prozent"""
import glob, json, os, struct, sys
import numpy as np
D = '.tmp/doppel/'
R = [np.array(d) / np.linalg.norm(d) for d in ((.31, .83, .46), (-.71, .29, -.64), (.52, -.41, .75))]

def netze(p):
    b = open(p, 'rb').read(); i = 0; out = []
    while i < len(b):
        n = struct.unpack_from('<I', b, i)[0]; name = b[i+4:i+4+n].decode(); i += 4 + n
        z = struct.unpack_from('<I', b, i)[0]; i += 4
        out.append((name, np.frombuffer(b, '<f4', z * 3, i).reshape(-1, 3, 3).astype(float))); i += z * 12
    return out

def proben(t, n, rng):
    fl = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1)
    if fl.sum() <= 0: return np.zeros((0, 3))
    k = rng.choice(len(t), n, p=fl / fl.sum()); u = np.sqrt(rng.random(n))[:, None]; v = rng.random(n)[:, None]
    return t[k, 0] * (1 - u) + t[k, 1] * u * (1 - v) + t[k, 2] * u * v

def innen(p, t):
    """Mehrheit aus drei Strahlen: liegt p im Netz t?"""
    stimmen = np.zeros(len(p), int)
    e1 = t[:, 1] - t[:, 0]; e2 = t[:, 2] - t[:, 0]
    for d in R:
        h = np.cross(d, e2); a = (e1 * h).sum(1); ok = np.abs(a) > 1e-14
        f = np.where(ok, 1 / np.where(ok, a, 1), 0)
        for i in range(0, len(p), 32):
            s = p[i:i+32, None] - t[None, :, 0]
            u = f * (s * h).sum(2); q = np.cross(s, e1[None]); v = f * (q @ d); w = f * (q * e2).sum(2)
            stimmen[i:i+32] += (((u >= 0) & (v >= 0) & (u + v <= 1) & (w > 1e-6) & ok).sum(1) % 2 == 1)
    return stimmen >= 2

def s(v): return ' '.join('%.2f' % x for x in v)

def ort(p):
    name = os.path.basename(p)[:-5]; rng = np.random.default_rng(5)
    nz = netze(p[:-5] + '.netze'); T = []
    for was, k, x in json.load(open(p)):
        x = np.array(x).reshape(4, 3); t = nz[k][1] @ x[:3] + x[3]
        if len(t): T.append((was, t, t.min((0, 1)), t.max((0, 1))))
    lo = np.array([q[2] for q in T]); hi = np.array([q[3] for q in T]); vol = np.prod(np.maximum(hi - lo, .004), 1)
    pr = {}
    for i in range(len(T)):
        for j in np.nonzero(np.all(lo < hi[i], 1) & np.all(hi > lo[i], 1))[0]:
            if j == i or vol[i] > vol[j] or (vol[i] == vol[j] and i > j): continue
            c = np.prod(np.maximum(np.minimum(hi[i], hi[j]) - np.maximum(lo[i], lo[j]), .004))
            if c < vol[i] * .08: continue
            if i not in pr: pr[i] = proben(T[i][1], 96, rng)
            q = pr[i]; m = np.all((q > lo[j]) & (q < hi[j]), 1)
            if m.sum() < 8: continue
            n = innen(q[m], T[j][1]).sum() * 100 // 96
            if n >= 12: print('TEIL|%s|%s in %s|%d|%s|%s' % (name, T[i][0], T[j][0], n, s((lo[i] + hi[i]) / 2), s(hi[i] - lo[i])))
    print('== TEIL %s: %d' % (name, len(T)))

def modell(name, t):
    if not len(t): return
    key = np.round(t.reshape(-1, 3) / 2e-4).astype(np.int64)
    _, e = np.unique(key, axis=0, return_inverse=True); e = e.reshape(-1, 3)
    fl = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1)
    _, erst = np.unique(np.sort(e, 1), axis=0, return_index=True)
    dopp = 100 * (1 - fl[erst].sum() / max(fl.sum(), 1e-12))
    lab = np.arange(e.max() + 1)
    while True:
        m = lab[e].min(1); neu = lab.copy()
        for k in range(3): np.minimum.at(neu, e[:, k], m)
        neu = neu[neu]
        if (neu == lab).all(): break
        lab = neu
    g = lab[e[:, 0]]; lang = np.linalg.norm(np.ptp(t.reshape(-1, 3), 0)); K = []
    for c in np.unique(g):
        q = t[g == c]; a, b = q.min((0, 1)), q.max((0, 1))
        if (b - a).max() > max(.05, lang * .1): K.append((q, a, b, fl[g == c].sum()))
    K.sort(key=lambda q: -q[3]); viele = len(K) > 250; K = K[:250]
    rng = np.random.default_rng(3); fund = []; anteil = 0
    for i, (q, a, b, f) in enumerate(K):
        P = proben(q, 48, rng); beste = (0, None)
        for j, (r, c, d, _) in enumerate(K):
            if i == j or np.any(a > d) or np.any(b < c): continue
            m = np.all((P > c) & (P < d), 1)
            if m.sum() < 8: continue
            n = innen(P[m], r).sum() * 100 // 48
            if n > beste[0]: beste = (n, d - c)
        if beste[0] >= 25: fund.append((f * beste[0], beste[0], b - a, beste[1])); anteil += f * beste[0]
    if fund or dopp > .3:
        z = max(fund, key=lambda x: x[0]) if fund else None
        print('MODELL|%s|%d Koerper%s, %d stecken|%s|innen %.1f %%|doppelt %.1f %%' % (name, len(K), '+' if viele else '', len(fund), '%s zu %d %% in %s' % (s(z[2]), z[1], s(z[3])) if z else '-', anteil / max(fl.sum(), 1e-12), dopp))

for p in sorted(glob.glob(D + '*.json')): ort(p)
if os.path.exists(D + 'modelle.netze'):
    for n, t in netze(D + 'modelle.netze'): modell(n, t)
    print('== MODELL')

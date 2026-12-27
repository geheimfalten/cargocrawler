"""Textur fuer mattes, stilisiertes Eis: python tools/eistextur.py  -> assets/eis.png (1024 x 1024, nahtlos)
R, G: Neigung der Scholle in U und V (128 = eben). B: Ton, dunkel = Riss, mittel = Eis in Stufen, hell = Reif."""
import numpy as np
from PIL import Image
from texturen import ASSETS, N, glatt, korn, norm, rauschen, riss, verzerren, weich, zellen

rng = np.random.default_rng(2712)


def schollen(abstand, unruhe):
    """Kantige Schollen: je Zelle ein fester Ton und eine feste Neigung"""
    _, kante, a = zellen(rng, abstand)
    # aus dem Zellwert zwei weitere unabhaengige Werte ableiten, damit alles zur selben Scholle gehoert
    b = np.modf(np.abs(a) * 97.31)[0] * 2 - 1
    c = np.modf(np.abs(a) * 53.77)[0] * 2 - 1
    dx, dy = rauschen(rng, 40) * unruhe, rauschen(rng, 40) * unruhe
    f = lambda q: verzerren(q.astype(np.float32), dx, dy)
    return f(kante), f(a), f(b), f(c)


k1, t1, u1, v1 = schollen(150, 5.0)
k2, t2, u2, v2 = schollen(52, 2.5)
ton = 0.5 + 0.085 * np.round(np.clip(t1, -1.6, 1.6)) + 0.04 * np.round(np.clip(t2, -1.5, 1.5))   # Stufen statt Verlauf
nx, ny = 0.62 * u1 + 0.38 * u2, 0.62 * v1 + 0.38 * v2

# helle Bruchkante neben jedem grossen Riss, der Riss selbst nur stellenweise offen
offen = weich(rauschen(rng, 120), -0.5, 0.9)
ton += 0.13 * np.exp(-0.5 * ((k1 - 7.0) / 3.2) ** 2)
ton -= (0.12 + 0.3 * offen) * np.exp(-0.5 * (k1 / 2.6) ** 2)
ton -= 0.07 * np.exp(-0.5 * (k2 / 1.8) ** 2)
fein = np.zeros((N, N), np.float32)
for _ in range(26):
    x, y = rng.uniform(0, N, 2)
    riss(fein, rng, x, y, rng.uniform(0, 6.28), rng.uniform(50, 190), 1.4, 0.22, 0.5)
ton += fein

# Reif: koerniger weisser Belag in Flecken mit hartem Rand
reif = weich(rauschen(rng, 88) + 0.45 * rauschen(rng, 26) + 0.22 * korn(rng, 3), 0.55, 0.95)
ton = ton * (1 - 0.75 * reif) + 0.88 * 0.75 * reif
nx, ny = nx * (1 - 0.8 * reif), ny * (1 - 0.8 * reif)
ton += 0.022 * korn(rng, 2) * (1 + reif)
kx, ky = korn(rng, 3) * 0.10, korn(rng, 3) * 0.10
rgb = [0.5 + 0.45 * np.clip(glatt(nx, 1) + kx, -1, 1), 0.5 + 0.45 * np.clip(glatt(ny, 1) + ky, -1, 1), np.clip(ton, 0, 1)]
bild = np.stack([np.rint(q * 255).astype(np.uint8) for q in rgb], -1)
Image.fromarray(bild).save(ASSETS / "eis.png")
for n, q in zip("RGB", bild.transpose(2, 0, 1).astype(float)):
    d = np.abs(q - np.roll(q, 1, 0)).mean(1), np.abs(q - np.roll(q, 1, 1)).mean(0)
    print(n, "Mittel %.2f Streuung %.2f Naht %.2f %.2f" % (q.mean() / 255, q.std() / 255, d[0][0] / d[0].mean(), d[1][0] / d[1].mean()))

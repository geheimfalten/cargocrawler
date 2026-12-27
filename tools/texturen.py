# tools/texturen.py
# Aufruf: python tools/texturen.py [vorschau]
# Abhaengigkeiten: numpy, Pillow

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont


N = 1024
SEED = 4412026
ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
TMP = ROOT / ".tmp"

F = np.float32
PI = np.pi
TAU = 2.0 * PI

Y, X = np.ogrid[:N, :N]
X = X.astype(F)
Y = Y.astype(F)


# ------------------------------------------------------------
# Periodische Grundfunktionen
# ------------------------------------------------------------

def norm(a):
    a = np.asarray(a, dtype=F)
    return (a - a.mean(dtype=np.float64)) / max(
        float(a.std(dtype=np.float64)), 1e-8
    )


def glatt(a, schritte=1):
    # Separabler Binomialfilter mit periodischen Raendern.
    for _ in range(schritte):
        a = (np.roll(a, 1, 0) + 2.0 * a + np.roll(a, -1, 0)) * 0.25
        a = (np.roll(a, 1, 1) + 2.0 * a + np.roll(a, -1, 1)) * 0.25
    return a


def weich(a, unten, oben):
    t = np.clip((a - unten) / (oben - unten), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def gitterachse(anzahl):
    p = np.arange(N, dtype=F) * (anzahl / N)
    i = p.astype(np.int32)
    t = p - i.astype(F)
    t = t * t * (3.0 - 2.0 * t)
    return i % anzahl, (i + 1) % anzahl, t


def rauschen(rng, breite, hoehe=None):
    # Gitterabstaende in Pixeln, ganzzahlige Periodenzahl.
    if hoehe is None:
        hoehe = breite

    nx = max(2, round(N / breite))
    ny = max(2, round(N / hoehe))

    g = rng.standard_normal((ny, nx)).astype(F)
    x0, x1, tx = gitterachse(nx)
    y0, y1, ty = gitterachse(ny)

    a = g[:, x0] * (1.0 - tx) + g[:, x1] * tx
    a = a[y0] * (1.0 - ty[:, None]) + a[y1] * ty[:, None]
    return norm(a)


def korn(rng, schritte=2):
    a = rng.standard_normal((N, N)).astype(F)
    return norm(glatt(a, schritte))


def abtasten(a, x, y):
    # Bilineare Abtastung auf dem Torus.
    ix = np.floor(x).astype(np.int32)
    iy = np.floor(y).astype(np.int32)
    fx = x - ix.astype(F)
    fy = y - iy.astype(F)

    x0 = ix % N
    y0 = iy % N
    x1 = (ix + 1) % N
    y1 = (iy + 1) % N

    return (
        (a[y0, x0] * (1.0 - fx) + a[y0, x1] * fx) * (1.0 - fy)
        + (a[y1, x0] * (1.0 - fx) + a[y1, x1] * fx) * fy
    )


def verzerren(a, dx, dy):
    return abtasten(a, X + dx, Y + dy)


def lokal(cx, cy, rx, ry):
    # Nur den betroffenen Ausschnitt berechnen.
    rx = int(np.ceil(rx))
    ry = int(np.ceil(ry))
    x = np.arange(-rx, rx + 1, dtype=np.int32) + int(np.floor(cx))
    y = np.arange(-ry, ry + 1, dtype=np.int32) + int(np.floor(cy))
    index = np.ix_(y % N, x % N)
    return index, (x.astype(F) - cx)[None, :], (y.astype(F) - cy)[:, None]


def mulde(a, rng, cx, cy, rx, ry, tiefe, rand=0.0,
          winkel=None, unruhe=0.0, schaerfe=1.0):
    # Elliptische Vertiefung mit optionalem Auswurfrand.
    if winkel is None:
        winkel = rng.uniform(0.0, TAU)

    c = np.cos(winkel)
    s = np.sin(winkel)
    bx = abs(c) * rx + abs(s) * ry
    by = abs(s) * rx + abs(c) * ry
    index, x, y = lokal(cx, cy, 1.65 * bx + 3, 1.65 * by + 3)

    u = (c * x + s * y) / rx
    v = (-s * x + c * y) / ry
    d = np.sqrt(u * u + v * v)

    if unruhe:
        phi = np.arctan2(v, u)
        p, q, r = rng.uniform(0.0, TAU, 3)
        d *= (
            1.0
            + unruhe * np.sin(3.0 * phi + p)
            + 0.55 * unruhe * np.sin(5.0 * phi + q)
            + 0.28 * unruhe * np.sin(8.0 * phi + r)
        )

    innen = np.maximum(1.0 - d * d, 0.0) ** schaerfe
    profil = -tiefe * innen

    if rand:
        sigma = max(0.105, 1.15 / min(rx, ry))
        profil += rand * np.exp(-0.5 * ((d - 1.02) / sigma) ** 2)

    a[index] += profil


def strich(a, x0, y0, x1, y1, breite, staerke, rand=0.0,
           spitz=False):
    # Gedrehte, weich auslaufende Kapsel mit Umlauf.
    dx = x1 - x0
    dy = y1 - y0
    laenge = max(np.hypot(dx, dy), 0.01)
    c = dx / laenge
    s = dy / laenge
    puffer = 4.5 * breite + 2.0

    index, x, y = lokal(
        (x0 + x1) * 0.5,
        (y0 + y1) * 0.5,
        abs(dx) * 0.5 + puffer,
        abs(dy) * 0.5 + puffer,
    )

    u = x * c + y * s
    v = -x * s + y * c
    ende = np.maximum(np.abs(u) - laenge * 0.5, 0.0)
    d2 = (v * v + ende * ende) / (breite * breite)

    profil = staerke * np.exp(-0.5 * d2)
    if rand:
        profil += rand * np.exp(-0.5 * ((np.sqrt(d2) - 2.0) / 0.78) ** 2)

    if spitz:
        profil *= 0.15 + 0.85 * weich(
            laenge * 0.5 - np.abs(u), -breite, laenge * 0.22
        )

    a[index] += profil


def riss(a, rng, x, y, winkel, laenge, breite, staerke,
         knick=0.35, zweige=True):
    # Zusammenhaengende Bruchlinie mit vereinzelten Abzweigen.
    anzahl = max(2, int(np.ceil(laenge / 13.0)))
    schritt = laenge / anzahl
    richtung = winkel

    for i in range(anzahl):
        richtung += rng.normal(0.0, knick)
        richtung += 0.15 * (winkel - richtung)
        l = schritt * rng.uniform(0.72, 1.28)
        xx = x + np.cos(richtung) * l
        yy = y + np.sin(richtung) * l
        t = i / anzahl
        b = max(0.88, breite * (1.0 - 0.38 * t))
        kraft = staerke * (0.95 - 0.4 * t) * rng.uniform(0.8, 1.15)

        strich(a, x, y, xx, yy, b, -kraft, 0.13 * kraft)

        if zweige and i > 0 and rng.random() < 0.19:
            w = richtung + rng.choice((-1, 1)) * rng.uniform(0.48, 1.1)
            riss(
                a, rng, xx, yy, w, rng.uniform(9.0, 29.0),
                max(0.88, b * 0.7), kraft * 0.65, knick, False
            )

        x, y = xx, yy


def zellen(rng, abstand):
    # Periodische Voronoi-Zellen, Abstand zum ersten und zweiten Keim.
    n = max(3, round(N / abstand))
    s = N / n
    jitter = rng.uniform(0.12, 0.88, (n, n, 2)).astype(F)
    werte = rng.standard_normal((n, n)).astype(F)

    ix = np.floor(X / s).astype(np.int32)
    iy = np.floor(Y / s).astype(np.int32)
    d1 = np.full((N, N), np.inf, dtype=F)
    d2 = d1.copy()
    wert = np.zeros_like(d1)

    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            gx = ix + dx
            gy = iy + dy
            j = jitter[gy % n, gx % n]
            px = (gx.astype(F) + j[..., 0]) * s
            py = (gy.astype(F) + j[..., 1]) * s
            d = (X - px) ** 2 + (Y - py) ** 2
            besser = d < d1
            d2 = np.minimum(d2, np.maximum(d1, d))
            d1 = np.minimum(d1, d)
            wert = np.where(besser, werte[gy % n, gx % n], wert)

    d1 = np.sqrt(d1)
    return d1, np.sqrt(d2) - d1, wert


# ------------------------------------------------------------
# A / R: Gebuerstetes Blech
# ------------------------------------------------------------

def blech(rng):
    # Gerade Schliffspuren verschiedener Laengen ohne Maserung.
    fein = rauschen(rng, 35, 3.2)
    mittel = rauschen(rng, 91, 4.5)
    kurz = rauschen(rng, 13, 3.0)
    druck = rauschen(rng, 125, 36)
    staerke = 0.81 + 0.28 * np.tanh(druck)

    a = staerke * (0.49 * fein + 0.33 * mittel + 0.24 * kurz)
    a += 0.16 * korn(rng, 2)
    a += 0.13 * rauschen(rng, 64, 51)
    a += 0.07 * rauschen(rng, 154, 118)

    for _ in range(490):
        x, y = rng.uniform(0, N, 2)
        l = rng.uniform(15, 145)
        b = rng.uniform(0.92, 1.55)
        kraft = rng.uniform(0.22, 0.86) * rng.choice((-1, 1))
        strich(a, x, y, x + l, y + rng.normal(0, 0.65),
               b, kraft, spitz=True)

    for _ in range(48):
        x, y = rng.uniform(0, N, 2)
        w = rng.uniform(0.36, PI - 0.36)
        l = rng.uniform(14, 102)
        kraft = rng.uniform(0.65, 1.75)
        strich(
            a, x, y, x + l * np.cos(w), y + l * np.sin(w),
            rng.uniform(0.92, 1.55), -kraft, kraft * 0.32, True
        )

    for _ in range(23):
        x, y = rng.uniform(0, N, 2)
        r = rng.uniform(6, 21)
        mulde(a, rng, x, y, r, r * rng.uniform(0.48, 0.95),
              rng.uniform(0.48, 1.22), 0.18, unruhe=0.065)

    return a


# ------------------------------------------------------------
# A / G: Walzstahl und Guss
# ------------------------------------------------------------

def stahl(rng):
    haut = rauschen(rng, 19, 13)
    haut = verzerren(
        haut, rauschen(rng, 37) * 3.1, rauschen(rng, 44) * 3.1
    )

    a = 0.34 * haut
    a += 0.27 * rauschen(rng, 7.5, 5.5)
    a += 0.21 * korn(rng, 2)
    a += 0.22 * rauschen(rng, 48, 32)
    a += 0.10 * rauschen(rng, 137, 95)
    a += 0.13 * norm(np.abs(rauschen(rng, 12, 9)))

    # Poren in unterschiedlich dichten Nestern.
    poren = korn(rng, 3) + 0.30 * rauschen(rng, 37)
    a -= 0.89 * weich(poren, 1.34, 2.45)

    # Flache Hammerschlaege.
    for _ in range(235):
        x, y = rng.uniform(0, N, 2)
        r = rng.uniform(7.5, 29)
        mulde(
            a, rng, x, y, r, r * rng.uniform(0.55, 1.0),
            rng.uniform(0.24, 0.82), rng.uniform(0.055, 0.19),
            unruhe=rng.uniform(0.035, 0.105), schaerfe=1.45
        )

    # Eingeschlossene Schlacke und einzelne erhabene Spritzer.
    for _ in range(155):
        x, y = rng.uniform(0, N, 2)
        r = rng.uniform(2.4, 6.7)
        tief = rng.uniform(0.8, 1.7)
        if rng.random() < 0.2:
            tief *= -0.75
        mulde(a, rng, x, y, r, r * rng.uniform(0.65, 1.15),
              tief, 0.17, unruhe=0.16, schaerfe=0.68)

    return a


# ------------------------------------------------------------
# A / B: Gebrauchter Lack auf Stahl
# ------------------------------------------------------------

def lack(rng):
    # Gleichmaessige Orangenhaut mit ruhigen Zwischenflaechen.
    orange = korn(rng, 5)
    a = 0.35 * orange
    a += 0.14 * norm(np.tanh(rauschen(rng, 7.5)))
    a += 0.14 * rauschen(rng, 22)
    a += 0.095 * rauschen(rng, 71)
    a += 0.065 * rauschen(rng, 142, 110)
    a += 0.075 * korn(rng, 2)

    # Schmale Laeufer, unten verdickte Lacknasen.
    for _ in range(13):
        x, y = rng.uniform(0, N, 2)
        l = rng.uniform(23, 106)
        b = rng.uniform(1.9, 4.1)
        drift = rng.uniform(-3.5, 3.5)
        kraft = rng.uniform(0.27, 0.63)
        strich(a, x, y, x + drift, y + l, b, kraft, -0.12, True)
        mulde(a, rng, x + drift, y + l, b * 1.48, b * 2.1,
              -kraft * 1.35, -0.12, winkel=0.0, unruhe=0.045)

    # Abplatzer sitzen oft in kleinen Gruppen.
    for _ in range(37):
        cx, cy = rng.uniform(0, N, 2)
        anzahl = int(rng.integers(1, 5))
        for j in range(anzahl):
            x = cx + rng.normal(0, 8)
            y = cy + rng.normal(0, 8)
            r = rng.uniform(3.0, 9.5) * (1.0 if j == 0 else 0.68)
            mulde(a, rng, x, y, r, max(2.25, r * rng.uniform(0.5, 1.0)),
                  rng.uniform(1.15, 2.15), rng.uniform(0.48, 0.85),
                  unruhe=0.17, schaerfe=0.42)

    for _ in range(14):
        x, y = rng.uniform(0, N, 2)
        w = rng.uniform(0, TAU)
        riss(a, rng, x, y, w, rng.uniform(22, 73),
             rng.uniform(0.9, 1.16), rng.uniform(0.63, 1.12), 0.43)

    return a


# ------------------------------------------------------------
# B / R: Gummi
# ------------------------------------------------------------

def gummi(rng):
    haut = korn(rng, 2)
    a = 0.34 * haut
    a += 0.19 * rauschen(rng, 5.6)
    a += 0.16 * rauschen(rng, 17)
    a += 0.12 * rauschen(rng, 56, 42)
    a += 0.07 * rauschen(rng, 132, 103)

    # Weiche, gekruemmte Falten mit matter Schulter.
    basis = rauschen(rng, 85, 32)
    basis = verzerren(
        basis, 8.0 * rauschen(rng, 84), 6.0 * rauschen(rng, 59)
    )
    maske = weich(rauschen(rng, 93), -0.32, 1.04)
    falten = np.exp(-0.5 * (basis / 0.19) ** 2) * maske
    schulter = np.exp(-0.5 * ((np.abs(basis) - 0.38) / 0.19) ** 2)
    a -= 0.66 * falten
    a += 0.15 * schulter * maske

    # Kleine Altersrisse und eingedrueckte Stellen.
    risse = np.zeros_like(a)
    for _ in range(66):
        x, y = rng.uniform(0, N, 2)
        riss(
            risse, rng, x, y, rng.uniform(0, TAU),
            rng.uniform(11, 58), rng.uniform(0.98, 1.65),
            rng.uniform(0.61, 1.25), 0.31, rng.random() < 0.45
        )

    for _ in range(75):
        x, y = rng.uniform(0, N, 2)
        r = rng.uniform(3.0, 12.0)
        mulde(risse, rng, x, y, r, r * rng.uniform(0.53, 1.0),
              rng.uniform(0.32, 0.84), 0.085, unruhe=0.09)

    a += risse

    # Staub polstert die Tiefen teilweise aus.
    tiefen = np.clip(falten + np.maximum(-risse, 0.0), 0.0, 1.0)
    staub = weich(rauschen(rng, 23) + 0.28 * korn(rng, 3), -0.6, 1.0)
    a += tiefen * staub * (0.29 + 0.095 * haut)

    # Durch Reibung geglaettete Flecken.
    abrieb = weich(rauschen(rng, 69, 43), 0.62, 1.75)
    a = a * (1.0 - 0.29 * abrieb) + 0.17 * abrieb

    return a


# ------------------------------------------------------------
# B / G: Segeltuch in Leinwandbindung
# ------------------------------------------------------------

def gewebe(rng):
    abstand = 8
    anzahl = N // abstand
    assert anzahl % 2 == 0

    # Jeder Faden hat eine eigene Staerke und Dicke.
    def faeden():
        dick = rng.uniform(0.93, 1.07, anzahl).astype(F)
        dick[rng.choice(anzahl, 11, replace=False)] *= 1.24
        hell = rng.normal(1.0, 0.085, anzahl).astype(F)
        return dick, hell

    dick_x, hell_x = faeden()
    dick_y, hell_y = faeden()

    # Kleine periodische Abweichungen halten die Bindung geschlossen.
    u = X + 0.28 * rauschen(rng, 26, 82)
    v = Y + 0.28 * rauschen(rng, 82, 26)

    ix = np.floor(u / abstand).astype(np.int32)
    iy = np.floor(v / abstand).astype(np.int32)
    fx = u - ix.astype(F) * abstand - abstand * 0.5
    fy = v - iy.astype(F) * abstand - abstand * 0.5

    kx = ix % anzahl
    ky = iy % anzahl

    # Runde Querschnitte mit schmalen Zwischenraeumen.
    kette = np.exp(-0.5 * (fx / (2.20 * dick_x[kx])) ** 2)
    schuss = np.exp(-0.5 * (fy / (2.20 * dick_y[ky])) ** 2)

    kette *= hell_x[kx]
    schuss *= hell_y[ky]

    # Ueber und unter wechseln bei jeder Kreuzung.
    wechsel = np.sin(PI * u / abstand) * np.sin(PI * v / abstand)
    oben = 0.5 + 0.5 * np.tanh(3.5 * wechsel)

    # Der oben laufende Faden woelbt sich ueber dem anderen.
    kette_oben = kette * (0.78 + 0.32 * np.exp(-0.5 * (fy / 3.0) ** 2))
    schuss_oben = schuss * (0.78 + 0.32 * np.exp(-0.5 * (fx / 3.0) ** 2))

    bindung = (
        oben * (kette_oben + 0.21 * schuss * (1.0 - kette))
        + (1.0 - oben) * (schuss_oben + 0.21 * kette * (1.0 - schuss))
    )
    bindung -= 0.19 * (1.0 - np.clip(kette, 0.0, 1.0)) * (
        1.0 - np.clip(schuss, 0.0, 1.0)
    )

    fasern = (
        oben * rauschen(rng, 2.9, 19)
        + (1.0 - oben) * rauschen(rng, 19, 2.9)
    )

    verschleiss = weich(
        rauschen(rng, 72, 54) + 0.24 * rauschen(rng, 17), 0.56, 1.69
    )
    a = 0.68 * norm(bindung) * (1.0 - 0.38 * verschleiss)
    a += 0.13 * fasern
    a += 0.12 * korn(rng, 2)
    a += 0.17 * rauschen(rng, 33, 27)
    a += 0.12 * rauschen(rng, 107, 81)
    a += 0.27 * verschleiss

    # Gezogene Faeden verlassen kurz ihre regulaere Bahn.
    for _ in range(22):
        senkrecht = rng.random() < 0.5
        quer = rng.integers(0, anzahl) * abstand + 4.0
        start = rng.uniform(0, N)
        l = rng.uniform(23, 85)
        zug = rng.choice((-1, 1)) * rng.uniform(3.0, 8.0)

        def punkt(t, versatz=0.0):
            q = quer + zug * np.sin(PI * t) + versatz
            p = start + l * t
            return (q, p) if senkrecht else (p, q)

        if senkrecht:
            strich(a, quer, start, quer, start + l, 1.38, -0.70, spitz=True)
        else:
            strich(a, start, quer, start + l, quer, 1.38, -0.70, spitz=True)

        for j in range(6):
            x0, y0 = punkt(j / 6.0)
            x1, y1 = punkt((j + 1) / 6.0)
            strich(a, x0, y0, x1, y1, 1.25, 0.60, -0.12)

        for _ in range(int(rng.integers(2, 5))):
            t = rng.uniform(0.25, 0.78)
            x0, y0 = punkt(t)
            x1, y1 = punkt(t + rng.uniform(0.12, 0.28), rng.uniform(-6, 6))
            strich(a, x0, y0, x1, y1, 0.93, rng.uniform(0.34, 0.70),
                   spitz=True)

    return a


# ------------------------------------------------------------
# B / B: Regolith und Bruchgestein
# ------------------------------------------------------------

def fels(rng):
    # Mehrere Groessenklassen gebrochener Koerner.
    a = 0.21 * korn(rng, 2)
    a += 0.22 * rauschen(rng, 5.0)
    a += 0.27 * rauschen(rng, 12)
    a += 0.20 * rauschen(rng, 29)
    a += 0.17 * rauschen(rng, 74)
    a += 0.08 * rauschen(rng, 158)

    dx = 4.7 * rauschen(rng, 27) + 1.4 * rauschen(rng, 8)
    dy = 4.7 * rauschen(rng, 27) + 1.4 * rauschen(rng, 8)

    # Grobe Schollen mit gebrochenen Kanten.
    d, kante, wert = zellen(rng, 68)
    d = verzerren(d, dx, dy)
    kante = verzerren(kante, dx, dy)
    wert = verzerren(wert, dx, dy)

    a += 0.23 * norm(glatt(wert, 2))
    a -= 0.17 * norm(d)

    offen = weich(rauschen(rng, 96) + 0.22 * rauschen(rng, 18), -0.62, 0.86)
    spalte = np.exp(-0.5 * (kante / 3.7) ** 2)
    a -= (0.29 + 0.94 * offen) * spalte
    a += 0.22 * np.exp(-0.5 * ((kante - 7.8) / 2.9) ** 2)

    # Kleinere kantige Gesteinsfragmente.
    d, kante, wert = zellen(rng, 18)
    stein = norm(glatt(wert, 1)) * 0.25 - 0.16 * norm(d)
    stein -= 0.35 * np.exp(-0.5 * (kante / 2.1) ** 2)
    a += verzerren(stein, 0.31 * dx, 0.31 * dy)

    # Einschlagmulden mit hellem, unregelmaessigem Rand.
    for _ in range(97):
        x, y = rng.uniform(0, N, 2)
        r = rng.uniform(4.0, 10.0)
        if rng.random() < 0.22:
            r = rng.uniform(11.0, 30.0)

        tiefe = rng.uniform(0.72, 1.62)
        mulde(
            a, rng, x, y, r, r * rng.uniform(0.74, 1.04),
            tiefe, tiefe * rng.uniform(0.37, 0.73),
            unruhe=rng.uniform(0.04, 0.14), schaerfe=1.17
        )

    for _ in range(37):
        x, y = rng.uniform(0, N, 2)
        riss(a, rng, x, y, rng.uniform(0, TAU),
             rng.uniform(27, 136), rng.uniform(1.15, 2.75),
             rng.uniform(0.82, 1.67), 0.49)

    return a


# ------------------------------------------------------------
# Ausgabe und Pruefung
# ------------------------------------------------------------

def tonwerte(a, ziel):
    # Sanfte Begrenzung erhaelt Zeichnung in hellen und dunklen Stellen.
    a = norm(glatt(a, 1))
    a = norm(np.tanh(a * 0.42))
    a = 0.5 + ziel * a
    return np.rint(np.clip(a, 0.0, 1.0) * 255.0).astype(np.uint8)


def sprungprofil(a, achse):
    # Mittlerer absoluter Sprung an jeder Zeilen- bzw. Spaltengrenze.
    b = a.astype(np.int16)
    d = np.abs(b - np.roll(b, 1, axis=achse))
    return d.mean(axis=1 - achse, dtype=np.float64)


def ursprung(a):
    # Die Kachel nur verschieben, keine Randpixel nachtraeglich angleichen.
    # Eine durchschnittliche, leicht unterdurchschnittliche Grenze waehlen.
    verschiebung = []
    for achse in (0, 1):
        profil = sprungprofil(a, achse)
        mittel = profil.mean()
        kandidaten = np.flatnonzero(profil <= mittel)
        ziel = mittel * 0.975
        i = kandidaten[np.argmin(np.abs(profil[kandidaten] - ziel))]
        verschiebung.append(-int(i))

    return np.roll(a, tuple(verschiebung), axis=(0, 1))


def pruefen(name, a):
    b = a.astype(np.float64) / 255.0
    mittel = float(b.mean())
    sigma = float(b.std())
    ausreisser = float(np.mean((b < 0.08) | (b > 0.92)))

    naht = []
    for achse in (0, 1):
        profil = sprungprofil(a, achse)
        normal = float(profil[1:].mean())
        naht.append(float(profil[0]) / normal if normal > 0 else np.inf)

    ok = (
        a.shape == (N, N)
        and a.dtype == np.uint8
        and np.isfinite(b).all()
        and 0.48 <= mittel <= 0.52
        and 0.07 <= sigma <= 0.15
        and ausreisser <= 0.01
        and max(naht) <= 1.0 + 1e-12
    )

    print(
        f"{name:<22} "
        f"{mittel:>8.5f} "
        f"{sigma:>8.5f} "
        f"{ausreisser * 100:>9.4f}% "
        f"{naht[1]:>8.4f} "
        f"{naht[0]:>8.4f} "
        f"{'OK' if ok else 'FEHLER'}"
    )
    return ok


def png_speichern(bild, pfad):
    # Keine Zeitstempel oder variablen Metadaten.
    bild.save(pfad, format="PNG", optimize=False, compress_level=6)


def vorschau(namen, kanaele):
    feld = 512
    rand = 14
    kopf = 32
    breite = 3 * feld + 4 * rand
    hoehe = 2 * (feld + kopf) + 3 * rand

    bild = Image.new("RGB", (breite, hoehe), (24, 27, 31))
    zeichner = ImageDraw.Draw(bild)

    try:
        schrift = ImageFont.load_default(size=17)
    except TypeError:
        schrift = ImageFont.load_default()

    resampling = getattr(Image, "Resampling", Image)

    for i, (name, kanal) in enumerate(zip(namen, kanaele)):
        spalte = i % 3
        zeile = i // 3
        x = rand + spalte * (feld + rand)
        y = rand + zeile * (feld + kopf + rand)
        kennung = ("A" if i < 3 else "B") + " / " + "RGB"[spalte]

        zeichner.text(
            (x + 2, y + 5), f"{kennung}   {name}",
            fill=(231, 234, 237), font=schrift
        )

        # Mit periodischer Umgebung verkleinern, damit der Filter
        # auch an den sichtbaren Kachelgrenzen korrekte Nachbarn hat.
        puffer = 16
        erweitert = np.pad(kanal, puffer, mode="wrap")
        klein = Image.fromarray(erweitert).resize(
            (feld // 2 + 8, feld // 2 + 8), resampling.LANCZOS
        )
        klein = klein.crop((4, 4, 4 + feld // 2, 4 + feld // 2))
        gekachelt = Image.fromarray(np.tile(np.asarray(klein), (2, 2)))
        bild.paste(gekachelt.convert("RGB"), (x, y + kopf))

    TMP.mkdir(parents=True, exist_ok=True)
    pfad = TMP / "texturen_vorschau.png"
    png_speichern(bild, pfad)
    print(f"\nVorschau geschrieben: {pfad}")


def main():
    if sys.argv[1:] not in ([], ["vorschau"]):
        print("Aufruf: python tools/texturen.py [vorschau]", file=sys.stderr)
        return 1

    materialien = (
        ("Blech gebürstet", blech, 0.098),
        ("Walzstahl / Guss", stahl, 0.110),
        ("Lack auf Stahl", lack, 0.079),
        ("Gummi", gummi, 0.092),
        ("Gewebe", gewebe, 0.119),
        ("Fels", fels, 0.128),
    )

    # Getrennte Zufallsstroeme fuer alle sechs Materialien.
    seeds = np.random.SeedSequence(SEED).spawn(len(materialien))
    kanaele = []
    namen = []

    for (name, funktion, ziel), seed in zip(materialien, seeds):
        rng = np.random.Generator(np.random.PCG64(seed))
        hoehen = funktion(rng)
        kanal = ursprung(tonwerte(hoehen, ziel))
        kanaele.append(kanal)
        namen.append(name)
        del hoehen

    ASSETS.mkdir(parents=True, exist_ok=True)
    dateien = (ASSETS / "stoff_a.png", ASSETS / "stoff_b.png")

    for i, pfad in enumerate(dateien):
        rgb = np.stack(kanaele[i * 3:i * 3 + 3], axis=-1)
        png_speichern(Image.fromarray(rgb), pfad)

    # Die tatsaechlich gespeicherten 8-Bit-Kanaele pruefen.
    gespeichert = []
    for pfad in dateien:
        with Image.open(pfad) as bild:
            if bild.mode != "RGB" or bild.size != (N, N):
                print(f"Ungueltiges Bildformat: {pfad}", file=sys.stderr)
                return 1
            rgb = np.asarray(bild)
            gespeichert.extend(rgb[:, :, i].copy() for i in range(3))

    print()
    print(
        f"{'Material':<22} "
        f"{'Mittel':>8} "
        f"{'Stdabw':>8} "
        f"{'Ausreisser':>10} "
        f"{'Naht U':>8} "
        f"{'Naht V':>8} "
        f"Status"
    )
    print("-" * 78)

    gueltig = True
    for name, original, kanal in zip(namen, kanaele, gespeichert):
        if not np.array_equal(original, kanal):
            print(f"Abweichung nach PNG-Speicherung: {name}", file=sys.stderr)
            gueltig = False

        if not pruefen(name, kanal):
            gueltig = False

    print("-" * 78)
    print("Naht U/V = mittlerer absoluter Nahtsprung / Nachbarsprung.")

    if sys.argv[1:] == ["vorschau"]:
        vorschau(namen, gespeichert)

    if not gueltig:
        print("\nMindestens eine Bedingung verletzt.", file=sys.stderr)
        return 1

    print("\nAlle sechs Kanaele bestanden.")
    for pfad in dateien:
        print(pfad)

    return 0


if __name__ == "__main__":
    sys.exit(main())

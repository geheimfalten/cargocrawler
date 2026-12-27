"""
CARGOCRAWLER – Panorama-Himmel für szenische Aufnahmen.

Aufruf:
    python tools/himmel_gen.py
    python tools/himmel_gen.py glut
    python tools/himmel_gen.py eis 8192
    python tools/himmel_gen.py alle 2048

Ausgabe:
    assets/himmel/NAME.png

Abhängigkeiten:
    numpy, cv2, PIL

Alle Nebel, Staubstrukturen und Sternpositionen werden auf der
Einheitskugel berechnet. Die Längengradgrenze ist periodisch.
Planeten, Monde und die eigentliche Sonne bleiben Sache des Spiels.
"""

import os
import sys
import time

import cv2
import numpy as np
from PIL import Image


ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "himmel")

PI = np.pi
TAU = np.pi * 2.0
F = np.float32

STANDARD = 4096
BLOCK = 128
LUT_SIZE = 64
LUT_MASK = LUT_SIZE - 1


# ---------------------------------------------------------------------------
# Farbkomposition und räumliche Anordnung
#
# Richtungen als Längengrad und Breitengrad in Grad.
# Die Helligkeitswerte der Nebel beziehen sich auf den späteren
# PNG-Farbraum. Große Flächen bleiben absichtlich dunkel.
# ---------------------------------------------------------------------------

HIMMEL = {
    "glut": {
        "seed": 17031,
        "grund": (3, 3, 10),
        "fern": (46, 22, 89),
        "gas": (163, 42, 31),
        "licht": (252, 111, 44),
        "kern": (255, 180, 112),
        "milch": (105, 78, 132),
        "staub": (11, 5, 15),
        "zentrum": (-34, 13),
        "pol": (67, 55),
        "radius": 0.84,
        "breite": 0.19,
        "warp": 0.42,
        "hell": 0.86,
        "sterne": 37000,
        "haufen": 7,
    },
    "eis": {
        "seed": 28417,
        "grund": (2, 6, 13),
        "fern": (18, 42, 91),
        "gas": (21, 100, 145),
        "licht": (65, 195, 209),
        "kern": (184, 232, 247),
        "milch": (50, 105, 149),
        "staub": (3, 14, 26),
        "zentrum": (42, 21),
        "pol": (-42, 32),
        "radius": 0.99,
        "breite": 0.13,
        "warp": 0.29,
        "hell": 0.72,
        "sterne": 15500,
        "haufen": 4,
    },
    "gold": {
        "seed": 41903,
        "grund": (7, 5, 4),
        "fern": (79, 45, 28),
        "gas": (147, 85, 37),
        "licht": (217, 153, 66),
        "kern": (255, 221, 153),
        "milch": (131, 105, 72),
        "staub": (20, 12, 8),
        "zentrum": (-21, 9),
        "pol": (121, 62),
        "radius": 0.97,
        "breite": 0.16,
        "warp": 0.30,
        "hell": 0.83,
        "sterne": 31000,
        "haufen": 6,
    },
    "tiefe": {
        "seed": 53171,
        "grund": (1, 2, 4),
        "fern": (7, 16, 25),
        "gas": (12, 44, 38),
        "licht": (31, 82, 65),
        "kern": (87, 128, 112),
        "milch": (40, 49, 64),
        "staub": (1, 3, 5),
        "zentrum": (24, -23),
        "pol": (-114, 44),
        "radius": 0.74,
        "breite": 0.11,
        "warp": 0.23,
        "hell": 0.40,
        "sterne": 24000,
        "haufen": 13,
    },
    "rosa": {
        "seed": 67243,
        "grund": (9, 6, 16),
        "fern": (76, 49, 106),
        "gas": (176, 82, 119),
        "licht": (241, 150, 143),
        "kern": (255, 216, 179),
        "milch": (148, 112, 160),
        "staub": (22, 12, 29),
        "zentrum": (-16, 16),
        "pol": (103, 67),
        "radius": 0.73,
        "breite": 0.22,
        "warp": 0.34,
        "hell": 0.82,
        "sterne": 26000,
        "haufen": 6,
    },
    "sturm": {
        "seed": 83177,
        "grund": (2, 6, 8),
        "fern": (9, 43, 42),
        "gas": (20, 104, 71),
        "licht": (53, 200, 125),
        "kern": (181, 244, 208),
        "milch": (57, 87, 86),
        "staub": (5, 13, 14),
        "zentrum": (31, 14),
        "pol": (-59, 38),
        "radius": 0.96,
        "breite": 0.15,
        "warp": 0.31,
        "hell": 0.79,
        "sterne": 28500,
        "haufen": 8,
    },
}


# ---------------------------------------------------------------------------
# Mathematische Hilfen
# ---------------------------------------------------------------------------

def farbe(rgb):
    return np.asarray(rgb, dtype=F) / F(255.0)


def sat(x):
    return np.clip(x, 0.0, 1.0)


def weich(a, b, x):
    t = sat((x - a) / (b - a))
    return t * t * (3.0 - 2.0 * t)


def gauss(x, breite):
    return np.exp(-0.5 * (x / breite) ** 2)


def richtung(lon, lat):
    lon = np.deg2rad(lon)
    lat = np.deg2rad(lat)
    return np.array([
        np.cos(lat) * np.sin(lon),
        np.sin(lat),
        np.cos(lat) * np.cos(lon),
    ], dtype=F)


def basis(n):
    n = np.asarray(n, dtype=F)
    n = n / np.linalg.norm(n)

    hilfe = np.array([0, 1, 0], dtype=F)
    if abs(float(n[1])) > 0.94:
        hilfe = np.array([1, 0, 0], dtype=F)

    u = np.cross(hilfe, n)
    u /= np.linalg.norm(u)
    v = np.cross(n, u)
    return u, v


def skalar(x, y, z, v):
    return x * v[0] + y * v[1] + z * v[2]


def mischen(a, b, t):
    return a + (b - a) * t


def addiere(bild, gewicht, rgb):
    bild += gewicht[..., None] * rgb


def normalisieren(x, y, z):
    inv = 1.0 / np.sqrt(x * x + y * y + z * z + 1e-12)
    return x * inv, y * inv, z * inv


# ---------------------------------------------------------------------------
# Dreidimensionales, stetiges Value Noise
#
# Die Tabelle ist dreidimensional periodisch. Sämtliche Abfragen
# verwenden Raumkoordinaten der Blickrichtung.
# ---------------------------------------------------------------------------

class Rauschen:
    def __init__(self, seed):
        rng = np.random.default_rng(seed)
        self.lut = rng.uniform(
            -1.0, 1.0, (LUT_SIZE, LUT_SIZE, LUT_SIZE)
        ).astype(F)

        self.offset = rng.uniform(
            0.0, 51.0, (20, 3)
        ).astype(F)

    def noise(self, x, y, z, kanal=0):
        off = self.offset[kanal % len(self.offset)]
        x = x + off[0]
        y = y + off[1]
        z = z + off[2]

        ix = np.floor(x).astype(np.int32)
        iy = np.floor(y).astype(np.int32)
        iz = np.floor(z).astype(np.int32)

        fx = x - ix.astype(F)
        fy = y - iy.astype(F)
        fz = z - iz.astype(F)

        # Quintische Interpolation vermeidet sichtbare Gitterkanten.
        fx = fx * fx * fx * (fx * (fx * 6 - 15) + 10)
        fy = fy * fy * fy * (fy * (fy * 6 - 15) + 10)
        fz = fz * fz * fz * (fz * (fz * 6 - 15) + 10)

        ix &= LUT_MASK
        iy &= LUT_MASK
        iz &= LUT_MASK

        jx = (ix + 1) & LUT_MASK
        jy = (iy + 1) & LUT_MASK
        jz = (iz + 1) & LUT_MASK

        t = self.lut

        a = mischen(t[ix, iy, iz], t[jx, iy, iz], fx)
        b = mischen(t[ix, jy, iz], t[jx, jy, iz], fx)
        unten = mischen(a, b, fy)

        a = mischen(t[ix, iy, jz], t[jx, iy, jz], fx)
        b = mischen(t[ix, jy, jz], t[jx, jy, jz], fx)
        oben = mischen(a, b, fy)

        return mischen(unten, oben, fz)

    def fbm(self, x, y, z, freq, oktaven, kanal=0, gain=0.53):
        x = x * F(freq)
        y = y * F(freq)
        z = z * F(freq)

        ergebnis = np.zeros_like(x + y + z, dtype=F)
        amplitude = 1.0
        summe = 0.0

        for i in range(oktaven):
            ergebnis += amplitude * self.noise(x, y, z, kanal + i)
            summe += amplitude
            amplitude *= gain

            # Gedrehte Oktaven brechen die Achsenstruktur auf.
            x, y, z = (
                2.03 * (0.80 * x + 0.60 * z) + 3.13,
                2.03 * (0.36 * x + 0.80 * y - 0.48 * z) + 7.91,
                2.03 * (-0.48 * x + 0.60 * y + 0.64 * z) + 1.37,
            )

        return ergebnis / summe

    def warp(self, x, y, z, staerke):
        a = self.fbm(x, y, z, 2.15, 3, 0)
        b = self.fbm(x, y, z, 2.15, 3, 4)
        c = self.fbm(x, y, z, 2.15, 3, 8)

        return (
            x + staerke * a,
            y + staerke * b,
            z + staerke * c,
        )


# ---------------------------------------------------------------------------
# Nebel, Milchstraße und interstellarer Staub
# ---------------------------------------------------------------------------

def nebelblock(name, cfg, noise, x, y, z):
    mitte = richtung(*cfg["zentrum"])
    pol = richtung(*cfg["pol"])
    u, v = basis(mitte)

    d = skalar(x, y, z, mitte)
    quer = skalar(x, y, z, u)
    hoch = skalar(x, y, z, v)
    ebene = skalar(x, y, z, pol)

    # Sehnenabstand auf der Kugel. Keine instabile Winkelberechnung
    # im Zentrum eines Nebels.
    abstand = np.sqrt(np.maximum(0.0, 2.0 - 2.0 * d))
    region = gauss(abstand, cfg["radius"])
    gegend = 0.16 + 0.84 * region

    wx, wy, wz = noise.warp(x, y, z, cfg["warp"])

    grob = noise.fbm(wx, wy, wz, 3.1, 5, 3, 0.56)
    mittel = noise.fbm(wx, wy, wz, 8.7, 5, 8, 0.54)
    fein = noise.fbm(wx, wy, wz, 26.0, 4, 12, 0.52)
    korn = noise.fbm(wx, wy, wz, 78.0, 3, 16, 0.49)

    # Unterschiedliche Dichteschichten verhindern einen einheitlichen
    # Farbverlauf über der gesamten Himmelskugel.
    wolke = weich(-0.32, 0.54, grob + mittel * 0.46)
    wolke *= 0.53 + 0.47 * weich(-0.36, 0.40, fein + grob * 0.42)

    filament = np.exp(
        -np.abs(mittel + 0.34 * fein + 0.12 * korn) * 11.0
    )
    filament *= weich(-0.24, 0.44, grob + fein * 0.37)

    schleier = weich(-0.42, 0.50, mittel + grob * 0.4)
    schleier *= 0.77 + 0.23 * fein

    # Breit auslaufendes galaktisches Band mit mehreren Teilsträngen.
    bandmitte = ebene + 0.095 * grob + 0.032 * mittel
    milch = gauss(bandmitte, cfg["breite"])
    milch *= 0.29 + 0.71 * weich(-0.39, 0.52, mittel + fein * 0.64)
    milch *= 0.54 + 0.46 * weich(-0.72, 0.68, d)

    milchfein = gauss(bandmitte + 0.025 * fein, 0.044)
    milchfein *= weich(-0.18, 0.52, fein + korn * 0.8)

    # Dunkle, ungleichmäßig breite Staubbahnen.
    staubachse = ebene + 0.17 * grob + 0.052 * mittel + 0.012 * fein
    staub = gauss(staubachse, 0.037 + 0.027 * sat(mittel + 0.4))
    staub *= weich(-0.42, 0.38, grob - fein * 0.3)

    staub2 = gauss(
        ebene - 0.092 + grob * 0.12 + fein * 0.029,
        0.018 + 0.012 * sat(korn + 0.5),
    )
    staub2 *= weich(-0.28, 0.55, mittel + 0.23 * fein)

    hintergrund = farbe(cfg["grund"])
    fernfarbe = farbe(cfg["fern"])
    gasfarbe = farbe(cfg["gas"])
    lichtfarbe = farbe(cfg["licht"])
    kernfarbe = farbe(cfg["kern"])
    milchfarbe = farbe(cfg["milch"])
    staubfarbe = farbe(cfg["staub"])

    bild = np.empty(x.shape + (3,), dtype=F)
    bild[:] = hintergrund

    fern = gegend * (0.20 + 0.48 * wolke + 0.16 * schleier)
    gas = gegend * wolke
    licht = gegend * filament
    kern = gauss(abstand, 0.29) * (0.43 + 0.57 * wolke)

    staubfaktor = 0.75
    milchfaktor = 0.26

    if name == "glut":
        # Lange, schräg aufsteigende Glutfront.
        front = hoch + 0.28 * quer - 0.17 * grob - 0.06 * mittel
        glut = gauss(front - 0.025, 0.205) * region
        saum = gauss(front + 0.055, 0.044) * region

        gas = gas * 0.51 + glut * (0.18 + 0.47 * wolke)
        licht = licht * 0.31 + saum * (0.12 + 0.39 * schleier)
        kern *= 0.39

        dunkel = gauss(front + 0.107 + fein * 0.035, 0.058)
        staub = np.maximum(staub, dunkel * region * 0.94)
        staubfaktor = 0.91

    elif name == "eis":
        # Kalte, aufgerissene Filamente in verschiedenen Größen.
        faden = np.exp(-np.abs(grob + mittel * 0.52) * 17.0)
        faden *= weich(-0.35, 0.52, fein + mittel * 0.31)

        spinn = np.exp(-np.abs(fein + korn * 0.47) * 22.0)
        spinn *= weich(-0.08, 0.48, mittel)

        fern *= 0.67
        gas *= 0.58
        licht = region * (
            filament * 0.34 + faden * 0.42 + spinn * 0.24
        )
        kern *= 0.19
        staubfaktor = 0.52
        milchfaktor = 0.17

    elif name == "gold":
        # Großer Staubring mit beleuchtetem äußeren und ausgefranstem
        # inneren Rand. Der Mittelpunkt liegt außerhalb der Bildmitte.
        ringradius = abstand + 0.068 * grob + 0.024 * mittel
        ring = gauss(ringradius - 0.68, 0.145)
        rand = gauss(ringradius - 0.754, 0.045)
        innen = gauss(ringradius - 0.598, 0.063)

        ringlicht = sat(0.57 + 0.42 * quer + 0.37 * hoch)

        fern *= 0.75
        gas = gas * 0.29 + ring * (0.19 + wolke * 0.59)
        licht = rand * ringlicht * (0.31 + 0.42 * schleier)
        licht += ring * filament * 0.21
        kern = gauss(abstand, 0.40) * 0.09

        staub = np.maximum(staub * 0.67, innen * (0.60 + 0.34 * wolke))
        staubfaktor = 0.84
        milchfaktor = 0.19

    elif name == "tiefe":
        # Viel freie Schwärze für Silhouetten und beleuchtete Fenster.
        gruen = gauss(hoch + quer * 0.39 + grob * 0.21, 0.21)
        gruen *= region * weich(-0.22, 0.57, mittel)

        fern *= 0.22
        gas = gruen * 0.37
        licht = filament * gruen * 0.13
        kern *= 0.04
        staubfaktor = 0.45
        milchfaktor = 0.095

    elif name == "rosa":
        # Zwei überlappende, weich auslaufende Gasschalen.
        zweite = gauss(
            np.sqrt((quer - 0.28) ** 2 + (hoch + 0.17) ** 2),
            0.38,
        )
        zweite *= weich(-0.05, 0.48, d)

        schale = gauss(abstand + grob * 0.12 - 0.44, 0.112)
        fern *= 0.86
        gas = gas * 0.48 + zweite * (0.11 + 0.28 * schleier)
        licht = schale * (0.13 + 0.24 * wolke) + filament * region * 0.12
        kern = gauss(abstand, 0.22) * (0.27 + 0.31 * wolke)
        staubfaktor = 0.53
        milchfaktor = 0.20

    elif name == "sturm":
        # Mehrere gewellte Polarlichtvorhänge. Die roten Kanten
        # liegen versetzt zu den grünen Leuchtbändern.
        strom = hoch + 0.18 * np.sin(
            5.2 * quer + 2.7 * grob + 0.38 * mittel
        )
        strom += 0.11 * quer + 0.065 * mittel

        rippen = noise.fbm(
            wx * 4.7, wy * 0.68, wz * 3.8, 7.0, 4, 5
        )
        vorhang = gauss(strom, 0.125)
        vorhang *= 0.30 + 0.70 * weich(-0.29, 0.44, rippen)

        kante = gauss(strom + 0.055, 0.025)
        rot = gauss(strom - 0.16 - 0.04 * fein, 0.061)
        rot *= region * (0.33 + 0.67 * schleier)

        fern *= 0.58
        gas = gas * 0.32 + vorhang * region * 0.65
        licht = region * (kante * 0.42 + filament * 0.22)
        kern = gauss(abstand, 0.105) * 0.29
        staubfaktor = 0.69
        milchfaktor = 0.14

        addiere(bild, rot * 0.56, farbe((186, 46, 39)))

    hell = cfg["hell"]

    addiere(bild, fern * hell, fernfarbe)
    addiere(bild, gas * hell, gasfarbe)
    addiere(bild, licht * hell, lichtfarbe)
    addiere(bild, kern * hell, kernfarbe)
    addiere(bild, milch * milchfaktor, milchfarbe)
    addiere(bild, milchfein * milchfaktor * 0.48, kernfarbe)

    # Absorption wird nach den leuchtenden Gasschichten angewendet.
    optisch = sat(staub * staubfaktor + staub2 * 0.54)
    optisch *= 0.86 + 0.14 * sat(fein + 0.5)

    bild *= (1.0 - optisch[..., None])
    addiere(bild, optisch * 0.72, staubfarbe)

    # Sanfte Schulter für die hellen Wolken. Der dunkle Bereich
    # bleibt unverändert, damit die Schiffssilhouette lesbar bleibt.
    bild = np.maximum(bild, 0.0)
    bild = bild / (1.0 + bild * 0.62)

    # Sehr feine Struktur gegen zu glatte, großflächige Verläufe.
    bild *= (1.0 + 0.032 * korn[..., None])

    return bild


# ---------------------------------------------------------------------------
# Sterne
# ---------------------------------------------------------------------------

STERNFARBEN = np.array([
    [0.65, 0.76, 1.00],
    [0.76, 0.85, 1.00],
    [0.91, 0.94, 1.00],
    [1.00, 0.99, 0.94],
    [1.00, 0.90, 0.73],
    [1.00, 0.77, 0.57],
    [1.00, 0.62, 0.45],
], dtype=F)

STERNGEWICHTE = np.array([
    0.055, 0.13, 0.25, 0.31, 0.16, 0.075, 0.02
], dtype=np.float64)


def kugelzufall(rng, n):
    """Gleichverteilung nach Raumwinkel, auch nahe den Polen."""
    lon = rng.uniform(-PI, PI, n)
    y = rng.uniform(-1.0, 1.0, n)
    r = np.sqrt(1.0 - y * y)
    return np.column_stack((
        r * np.sin(lon),
        y,
        r * np.cos(lon),
    )).astype(F)


def normiere_zeilen(p):
    return p / np.maximum(
        np.linalg.norm(p, axis=1, keepdims=True), 1e-10
    )


def bandsterne(rng, n, pol, breite):
    u, v = basis(pol)
    a = rng.uniform(-PI, PI, n)
    h = rng.normal(0.0, breite, n)

    p = (
        np.cos(a)[:, None] * u
        + np.sin(a)[:, None] * v
        + h[:, None] * pol
    )
    return normiere_zeilen(p).astype(F)


def sternhaufen(rng, cfg):
    sammlung = []
    pol = richtung(*cfg["pol"])
    tief = cfg["hell"] < 0.5

    for j in range(cfg["haufen"]):
        if j % 3 == 0:
            mitte = kugelzufall(rng, 1)[0]
        else:
            mitte = bandsterne(rng, 1, pol, 0.16)[0]

        u, v = basis(mitte)

        n = int(rng.integers(210, 510))
        if tief:
            n = int(rng.integers(420, 1000))

        breite = rng.uniform(0.018, 0.066)
        streckung = rng.uniform(0.52, 1.0)

        # Dichtes Zentrum und locker auslaufende Außensterne.
        scale = np.where(rng.random(n) < 0.68, 0.46, 1.65)
        a = rng.normal(0.0, breite, n) * scale
        b = rng.normal(0.0, breite * streckung, n) * scale

        p = mitte + a[:, None] * u + b[:, None] * v
        sammlung.append(normiere_zeilen(p).astype(F))

    return np.concatenate(sammlung, axis=0)


def sternkatalog(name, cfg):
    rng = np.random.default_rng(cfg["seed"] + 9917)
    n = cfg["sterne"]

    anteil = 0.30
    if name == "tiefe":
        anteil = 0.14
    elif name == "eis":
        anteil = 0.23

    nb = int(n * anteil)
    frei = kugelzufall(rng, n - nb)
    band = bandsterne(
        rng, nb, richtung(*cfg["pol"]), cfg["breite"] * 0.82
    )
    haufen = sternhaufen(rng, cfg)

    punkte = np.concatenate((frei, band, haufen), axis=0)
    zahl = len(punkte)

    # Viele schwache Sterne, vereinzelte sehr helle Exemplare.
    zufall = rng.random(zahl)
    hell = 0.065 + 0.89 * zufall ** 10.5
    sigma = 0.28 + 0.61 * zufall ** 8.0
    sigma *= rng.uniform(0.82, 1.18, zahl)

    # Die Haufen bleiben überwiegend fein aufgelöst.
    hell[n:] *= rng.uniform(0.57, 0.93, zahl - n)
    sigma[n:] *= 0.81

    farbindex = rng.choice(
        len(STERNFARBEN), zahl, p=STERNGEWICHTE
    )
    farben = STERNFARBEN[farbindex].copy()

    if name == "eis":
        farben[:, 0] *= 0.91
    elif name == "gold":
        farben[:, 2] *= 0.88
    elif name == "rosa":
        farben[:, 1] *= 0.96

    # Einzelne markante Sterne für die räumliche Komposition.
    extras = {
        "glut": [(-68, 28), (57, -12), (142, 41)],
        "eis": [(12, 32), (82, -18)],
        "gold": [(-55, 37), (15, -29), (128, 6)],
        "tiefe": [(-93, 18), (136, -35)],
        "rosa": [(-59, 36), (30, 8), (103, -19)],
        "sturm": [(31, 14), (-70, -26)],
    }

    for j, eintrag in enumerate(extras[name]):
        p = richtung(*eintrag)
        punkte = np.vstack((punkte, p))
        quelle = name == "sturm" and j == 0

        hell = np.append(hell, 1.65 if quelle else 1.10)
        sigma = np.append(sigma, 2.45 if quelle else 1.26)
        farben = np.vstack((
            farben,
            np.array(
                [0.85, 1.0, 0.93] if quelle else [0.91, 0.95, 1.0],
                dtype=F,
            ),
        ))

    return punkte, hell.astype(F), sigma.astype(F), farben


def stern_zeichnen(
    bild, lon, lat, sigma, hell, farbe_rgb,
    bloom=False, quelle=False
):
    """
    Lokaler Sternfleck mit tatsächlichem sphärischem Winkelabstand.
    Die horizontale Ausdehnung wächst zum Pol hin passend zur Projektion.
    """
    h, w = bild.shape[:2]

    px = (lon / TAU + 0.5) * w - 0.5
    py = (0.5 - lat / PI) * h - 0.5

    sigma = max(0.36, float(sigma))
    radius = sigma * 3.2

    if bloom:
        radius = max(radius, sigma * 10.0)
    if quelle:
        radius = sigma * 19.0

    y0 = max(0, int(np.floor(py - radius)))
    y1 = min(h - 1, int(np.ceil(py + radius)))

    if y1 < y0:
        return

    # Sicherer Ausschnitt auch für Flecken, die einen Pol berühren.
    winkelradius = radius * PI / h
    coslat = max(abs(float(np.cos(lat))), 1e-9)

    if abs(lat) + winkelradius >= PI * 0.5:
        halbe = w // 2
    else:
        halbe = int(np.ceil(
            np.arcsin(min(1.0, np.sin(winkelradius) / coslat))
            * w / TAU
        )) + 1

    halbe = min(halbe, w // 2)

    if halbe >= w // 2:
        xs = np.arange(w, dtype=np.int32)
    else:
        mitte = int(np.floor(px))
        xs = np.arange(mitte - halbe, mitte + halbe + 2, dtype=np.int32)

    ys = np.arange(y0, y1 + 1, dtype=np.int32)
    ziel_x = xs % w

    dl = (xs.astype(np.float64) - px) * TAU / w
    b = (0.5 - (ys.astype(np.float64) + 0.5) / h) * PI

    # Haversine bleibt für Subpixelsterne numerisch stabil.
    a = (
        np.sin((b[:, None] - lat) * 0.5) ** 2
        + np.cos(b[:, None]) * np.cos(lat)
        * np.sin(dl[None, :] * 0.5) ** 2
    )

    d2 = 4.0 * np.arcsin(np.sqrt(np.clip(a, 0.0, 1.0))) ** 2
    d2 *= (h / PI) ** 2

    profil = np.exp(-0.5 * d2 / (sigma * sigma))

    if bloom:
        profil += 0.095 * np.exp(-0.5 * d2 / (sigma * 3.0) ** 2)
        profil += 0.023 * np.exp(-0.5 * d2 / (sigma * 5.2) ** 2)

    if quelle:
        profil += 0.056 * np.exp(-0.5 * d2 / (sigma * 9.0) ** 2)

    beitrag = profil.astype(F) * F(hell)
    bild[y0:y1 + 1, ziel_x, :] += beitrag[..., None] * farbe_rgb


def sterne_zeichnen(bild, name, cfg):
    punkte, hell, sigma, farben = sternkatalog(name, cfg)
    h, w = bild.shape[:2]

    lon = np.arctan2(
        punkte[:, 0].astype(np.float64),
        punkte[:, 2].astype(np.float64),
    )
    lat = np.arcsin(np.clip(punkte[:, 1].astype(np.float64), -1, 1))

    skalierung = w / 4096.0

    # Ein Stern behält bei höherer Auflösung seinen Raumwinkel.
    # Bei kleinen Panoramen verhindert eine Mindestbreite das Aussterben
    # schwacher Sterne zwischen zwei Pixelzentren.
    sigma = np.maximum(0.36, sigma * skalierung)

    # Schwache Sterne werden als bilineare Punktquellen geschrieben.
    # Nahe den Polen übernimmt auch bei ihnen der sphärische Renderer.
    klein = (
        (hell < 0.48)
        & (sigma < 0.64)
        & (np.abs(lat) < np.deg2rad(69.0))
    )

    idx = np.nonzero(klein)[0]

    if len(idx):
        px = (lon[idx] / TAU + 0.5) * w - 0.5
        py = (0.5 - lat[idx] / PI) * h - 0.5

        ix = np.floor(px).astype(np.int32)
        iy = np.floor(py).astype(np.int32)
        fx = (px - ix).astype(F)
        fy = (py - iy).astype(F)

        energie = hell[idx] * np.maximum(0.74, sigma[idx] * 2.0)
        energie *= 1.0 / np.sqrt(np.maximum(0.38, np.cos(lat[idx])))
        rgb = farben[idx] * energie[:, None]

        for dx, dy, gewicht in (
            (0, 0, (1.0 - fx) * (1.0 - fy)),
            (1, 0, fx * (1.0 - fy)),
            (0, 1, (1.0 - fx) * fy),
            (1, 1, fx * fy),
        ):
            xx = (ix + dx) % w
            yy = np.clip(iy + dy, 0, h - 1)
            np.add.at(bild, (yy, xx), rgb * gewicht[:, None])

    # Helle Sterne erhalten ein rundes Profil und nur die hellsten
    # einen weichen Hof.
    for i in np.nonzero(~klein)[0]:
        stern_zeichnen(
            bild,
            float(lon[i]),
            float(lat[i]),
            float(sigma[i]),
            float(hell[i]),
            farben[i],
            bloom=bool(hell[i] > 0.85),
            quelle=bool(hell[i] > 1.4),
        )


# ---------------------------------------------------------------------------
# Projektion und Ausgabe
# ---------------------------------------------------------------------------

def blickrichtungen(w, h, start, ende):
    lon = (
        (np.arange(w, dtype=np.float64) + 0.5) / w - 0.5
    ) * TAU

    lat = (
        0.5 - (np.arange(start, ende, dtype=np.float64) + 0.5) / h
    ) * PI

    sinlon = np.sin(lon).astype(F)[None, :]
    coslon = np.cos(lon).astype(F)[None, :]
    sinlat = np.sin(lat).astype(F)[:, None]
    coslat = np.cos(lat).astype(F)[:, None]

    x = coslat * sinlon
    y = np.broadcast_to(sinlat, x.shape)
    z = coslat * coslon

    return x, y, z


def quantisieren(bild, seed):
    """
    Sehr schwaches dithering vor der 8-Bit-Ausgabe.
    Die Sternkerne behalten Weißreserven für den Filmic-Tonemapper.
    """
    rng = np.random.default_rng(seed + 317)
    h, w = bild.shape[:2]
    ausgabe = np.empty((h, w, 3), dtype=np.uint8)

    for y0 in range(0, h, BLOCK):
        y1 = min(y0 + BLOCK, h)
        a = bild[y0:y1]

        # Nur die Spitzlichter rollen weich gegen 1.0 aus.
        ueber = np.maximum(a - 0.80, 0.0)
        a = np.minimum(a, 0.80) + 0.20 * (
            1.0 - np.exp(-ueber / 0.20)
        )

        # Ein gemeinsamer Ditherwert pro Pixel vermeidet Farbrauschen.
        dither = (
            rng.random((y1 - y0, w, 1), dtype=F)
            - rng.random((y1 - y0, w, 1), dtype=F)
        ) * 0.48

        ausgabe[y0:y1] = np.clip(
            np.rint(a * 255.0 + dither), 0, 255
        ).astype(np.uint8)

    return ausgabe


def erzeugen(name, breite):
    cfg = HIMMEL[name]
    hoehe = breite // 2
    startzeit = time.perf_counter()

    print()
    print(f"{name.upper()}  {breite} x {hoehe}  Seed {cfg['seed']}")
    print("  Gas, Staub und Milchstraße")

    noise = Rauschen(cfg["seed"])
    bild = np.empty((hoehe, breite, 3), dtype=F)

    # Die Arbeitsblöcke werden bei großen Panoramen schmaler.
    block = min(BLOCK, max(8, 524288 // breite))
    letzter = -1

    for y0 in range(0, hoehe, block):
        y1 = min(y0 + block, hoehe)
        x, y, z = blickrichtungen(breite, hoehe, y0, y1)

        bild[y0:y1] = nebelblock(name, cfg, noise, x, y, z)

        fortschritt = int(y1 * 100 / hoehe)
        if fortschritt // 10 != letzter:
            print(f"    {fortschritt:3d} %", flush=True)
            letzter = fortschritt // 10

    print("  Sternkatalog und Sternhaufen", flush=True)
    sterne_zeichnen(bild, name, cfg)

    print("  Farbwerte und PNG", flush=True)
    rgb = quantisieren(bild, cfg["seed"])

    # Nur die Ausgabe wird in OpenCVs BGR-Reihenfolge umgewandelt.
    # Der gesamte Generator arbeitet intern mit RGB.
    pfad = os.path.join(OUT, name + ".png")
    bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)

    ok = cv2.imwrite(
        pfad,
        bgr,
        [cv2.IMWRITE_PNG_COMPRESSION, 5],
    )

    if not ok:
        Image.fromarray(rgb).save(
            pfad, format="PNG", compress_level=5
        )

    # Dateiformat und Abmessungen vor dem nächsten Himmel prüfen.
    with Image.open(pfad) as pruefung:
        if pruefung.size != (breite, hoehe):
            raise RuntimeError(f"Falsche Panoramaabmessungen in {pfad}")
        if pruefung.mode != "RGB":
            raise RuntimeError(f"Unerwarteter Farbmodus in {pfad}")
        pruefung.verify()

    grau = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    mittel = float(np.mean(grau))
    maximum = int(np.max(rgb))
    zeit = time.perf_counter() - startzeit
    mb = os.path.getsize(pfad) / (1024.0 * 1024.0)

    print(f"  Mittlere Helligkeit {mittel:.1f}/255")
    print(f"  Hellster Kanal {maximum}/255")
    print(f"  {mb:.1f} MiB in {zeit:.1f} s")
    print(f"  {pfad}")


def main():
    args = sys.argv[1:]

    if len(args) > 2 or (args and args[0] in ("-h", "--help")):
        print(__doc__)
        print("Verfügbare Himmel: " + ", ".join(HIMMEL))
        return 0 if len(args) <= 2 else 1

    name = args[0].lower() if args else "alle"

    if name != "alle" and name not in HIMMEL:
        print(f"Unbekannter Himmel: {name}", file=sys.stderr)
        print("Verfügbar: alle, " + ", ".join(HIMMEL), file=sys.stderr)
        return 1

    try:
        breite = int(args[1]) if len(args) == 2 else STANDARD
    except ValueError:
        print("Die Breite muss eine ganze Zahl sein.", file=sys.stderr)
        return 1

    if breite < 4 or breite % 2:
        print(
            "Für das 2:1-Panorama muss die Breite gerade und mindestens 4 sein.",
            file=sys.stderr,
        )
        return 1

    os.makedirs(OUT, exist_ok=True)

    namen = list(HIMMEL) if name == "alle" else [name]
    start = time.perf_counter()

    print("CARGOCRAWLER – Panorama-Generator")
    print(f"Zielordner: {OUT}")

    for eintrag in namen:
        erzeugen(eintrag, breite)

    print()
    print(f"{len(namen)} Himmel fertig in {time.perf_counter() - start:.1f} s.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

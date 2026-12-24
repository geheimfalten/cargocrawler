"""Macht aus den Durchgaengen von tools/zeichnung.gd die beschrifteten Risszeichnungen.
python tools/zeichnung.py blatt1|blatt2 [ziel.png]   (mit "roh" als Ziel nur die Ansichten ohne Blatt)"""
import json
import sys

import cv2
import numpy as np

Q = ".tmp/zeichnung/"
PAPER = np.array([0.925, 0.937, 0.933], np.float32)
INK = np.array([0.085, 0.125, 0.155], np.float32)
BLATT = sys.argv[1] if len(sys.argv) > 1 else "blatt1"
META = json.load(open(f"{Q}{BLATT}.json"))
R = META["massstab"]


def load(name, k, tx, ty, w, h):
    return np.fromfile(f"{Q}{name}_{k}_{tx}_{ty}.bin", np.float16).reshape(h, w, 4)[:, :, :3].astype(np.float32)


def shift(a, dx, dy):
    return np.roll(a, (dy, dx), (0, 1))


def fat(m, r):
    if r < 0.6:
        return m.astype(np.float32)
    n = int(np.ceil(r)) * 2 + 1
    y, x = np.mgrid[:n, :n] - n // 2
    k = (np.hypot(x, y) <= r).astype(np.uint8)
    return cv2.dilate(m.astype(np.uint8), k).astype(np.float32)


def tile(name, tx, ty, w, h):
    col, nor, deep = (load(name, k, tx, ty, w, h) for k in range(3))
    ident = np.rint(deep[:, :, 2] * 2048).astype(np.int32)
    d = (deep[:, :, 0] + deep[:, :, 1] / 1024) * 400
    leer = ident == 0
    d[leer] = 399
    schnitt = ident == 2047
    fein = (ident >= 1000) & ~schnitt
    # Normalen auspacken
    e = nor[:, :, :2] * 2 - 1
    z = 1 - np.abs(e).sum(2)
    t = np.maximum(-z, 0)
    n = np.dstack([e[:, :, 0] - np.sign(e[:, :, 0]) * t, e[:, :, 1] - np.sign(e[:, :, 1]) * t, z])
    n /= np.linalg.norm(n, axis=2, keepdims=True) + 1e-6
    kontur = np.zeros(ident.shape, bool)
    innen = np.zeros_like(kontur)
    knick = np.zeros_like(kontur)
    fuge = np.zeros_like(kontur)
    for dx, dy in ((1, 0), (0, 1)):
        di = shift(ident, dx, dy)
        dd = shift(d, dx, dy)
        fremd = di != ident
        beide = schnitt & (di == 2047)
        # Sprung gegenueber der Ebene, auf der beide Punkte liegen koennten
        sprung = np.abs(shift(d, dx, dy) + shift(d, -dx, -dy) - 2 * d)
        kontur |= (fremd & (np.abs(dd - d) > 0.55)) | (schnitt != (di == 2047))
        innen |= fremd & ~beide
        knick |= ((np.sum(n * shift(n, dx, dy), 2) < 0.86) | (sprung > 0.12)) & ~beide & ~fremd
        fuge |= (np.abs(nor[:, :, 2] - shift(nor[:, :, 2], dx, dy)) > 0.001) & ~fremd & ~schnitt
    s = 2 * R
    zart = np.where(fein, 0.5, 1.0)
    a = fat(kontur, 1.35 * s)
    a = np.maximum(a, fat(innen, 0.75 * s) * np.where(fein, 0.62, 0.9))
    a = np.maximum(a, fat(knick, 0.55 * s) * 0.62 * zart)
    a = np.maximum(a, fat(fuge, 0.4 * s) * 0.26)
    # Farbe: ruhige Flaechen, helle Lichter
    c = np.clip(col, 0, None)
    c = c / (1 + 0.16 * c)
    c = np.clip(c, 0, 1) ** (1 / 2.2)
    grau = c.mean(2, keepdims=True)
    c = grau + (c - grau) * 1.05
    c = np.clip(0.055 + c * 0.985, 0, 1)
    c[leer] = PAPER
    c[schnitt] = INK * 1.25
    c = c * (1 - a[:, :, None]) + INK * a[:, :, None]
    deckt = np.maximum((~leer).astype(np.float32), a)
    return np.dstack([c, deckt])


def view(name):
    m = {k: int(v) if k != "punkte" else v for k, v in META["bilder"][name].items()}
    r, tw, th = m["rand"], m["tw"], m["th"]
    out = np.zeros((th * m["ny"] // 2, tw * m["nx"] // 2, 4), np.float32)
    for tx in range(m["nx"]):
        for ty in range(m["ny"]):
            t = tile(name, tx, ty, tw + r * 2, th + r * 2)[r:r + th, r:r + tw]
            t = cv2.resize(t, (tw // 2, th // 2), interpolation=cv2.INTER_AREA)
            out[ty * th // 2:ty * th // 2 + th // 2, tx * tw // 2:tx * tw // 2 + tw // 2] = t
    return out


def save(path, img):
    cv2.imwrite(path, (np.clip(img[:, :, 2::-1], 0, 1) * 255 + 0.5).astype(np.uint8))


if __name__ == "__main__" and sys.argv[2:] == ["roh"]:
    for v in META["bilder"]:
        save(f"{Q}{v}.png", view(v))


# --- Blatt, A3 quer bei 300 dpi -----------------------------------------------------------------------

W, H = 4960, 3508
SCHIFF, QUER, DETAIL = (120, 270), (120, 2440), (1880, 2330)
RAEUME = ["Triebwerke", "Reaktor", "Treibstofftanks", "Gang durchs Tankfeld", "Laderaum mit Greifarm", "Kabinen", "Messe",
          "Werkstatt", "Lebenserhaltung", "Brücke", "Rechner und Akkus", "Rettungskapsel", "Kühlflächen", "Mast und Antennen"]
MARKEN = [(170, 975), (857, 1085), (1300, 925), (1371, 1063), (2143, 1086), (2640, 1228), (3028, 1143), (2785, 1557), (3128, 1571),
          (3471, 1262), (3500, 1560), (3350, 800), (1371, 648), (2286, 543)]


def sheet(ziel):
    from PIL import Image, ImageDraw, ImageFont

    def font(size, style="Regular"):
        f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", size)
        f.set_variation_by_name(style)
        return f

    blatt = np.empty((H, W, 3), np.float32)
    blatt[:] = PAPER
    for name, (x, y) in (("schiff", SCHIFF), ("quer", QUER), ("detail", DETAIL)):
        v = view(name)
        h, w = v.shape[:2]
        a = np.clip(v[:, :, 3:], 0, 1)
        ziel_ = blatt[y:y + h, x:x + w]
        v, a = v[:ziel_.shape[0], :ziel_.shape[1]], a[:ziel_.shape[0], :ziel_.shape[1]]  # ragt ueber den Blattrand
        ziel_[:] = v[:, :, :3] * a + ziel_ * (1 - a)
    img = Image.fromarray((np.clip(blatt, 0, 1) * 255 + 0.5).astype(np.uint8))
    d = ImageDraw.Draw(img)
    ink = tuple(int(v * 255) for v in INK)
    paper = tuple(int(v * 255) for v in PAPER)
    leise = (82, 96, 104)
    gross, sub = font(62, "SemiBold"), font(46)

    def text(x, y, kopf, zeile="", anker="la"):
        d.text((x, y), kopf, ink, gross, anchor=anker)
        if zeile:
            d.text((x, y + 72), zeile, leise, sub, anchor=anker)

    def linie(*p):
        d.line(p, paper, 13, joint="curve")
        d.line(p, ink, 5, joint="curve")
        x, y = p[-1]
        d.ellipse((x - 13, y - 13, x + 13, y + 13), ink, paper, 4)

    def marke(x, y, n):
        d.ellipse((x - 40, y - 40, x + 40, y + 40), (250, 251, 250), ink, 5)
        d.text((x, y + 2), str(n), ink, font(50, "SemiBold"), anchor="mm")

    S = lambda x, y: (SCHIFF[0] + x, SCHIFF[1] + y)
    q = lambda x, y: (QUER[0] + x / 0.7, QUER[1] + y / 0.7)
    D = lambda x, y: (DETAIL[0] + x, DETAIL[1] + y)
    d.text((130, 120), "Frachter nach Bauart Anselm", ink, font(132, "SemiBold"), anchor="la")
    d.text((134, 280), "Bruchzeichnung nach dem Schiff im Spiel. Rumpf 68 m lang, 16 m breit, 12 m hoch.", leise, font(58), anchor="la")
    for k, (x, y) in enumerate(MARKEN):
        marke(*S(x, y), k + 1)

    # Prinzip
    text(3560, 640, "Hülle", "Einzelne Felder auf dem Gerippe")
    linie((3580, 790), (3580, 900), S(3527, 1012))
    text(900, 2090, "Gerippe", "Alle 4 m ein Spant, dazu Längsträger")
    linie((1262, 2070), S(1143, 1468))
    text(2080, 2090, "Halterung", "Trägt den Raum im Gerippe")
    linie((2378, 2070), S(2258, 1530))
    text(2960, 2090, "Zwischenraum", "Leitungen, und Platz für den Marder")
    linie((3028, 2070), S(2908, 1336))

    # Querschnitt
    d.text((130, 2330), "Querschnitt", ink, font(78, "SemiBold"), anchor="la")
    marke(*q(235, 200), 6)
    marke(*q(235, 420), 8)
    for y, kopf, zeile, at in ((195, "Halterung", "oben, unten und seitlich", (700, 195)), (300, "Zwischenraum", "seitlich knapp 1,8 m breit", (672, 300)), (445, "Spant", "läuft um die Räume herum", (757, 445))):
        x0 = 1330
        yy = q(0, y)[1]
        text(x0, yy - 38, kopf, zeile)
        linie((x0 - 18, yy), q(*at))
    x0, y0 = 1330, 3330
    for i in range(5):
        d.rectangle((x0 + i * 66, y0, x0 + i * 66 + 66, y0 + 20), ink if i % 2 == 0 else paper, ink, 4)
    d.text((x0 + 350, y0 + 10), "5 m", ink, sub, anchor="lm")

    # Anschluss
    d.text((1990, 2330), "Anschluss", ink, font(78, "SemiBold"), anchor="la")
    p = META["bilder"]["detail"]["punkte"]
    for a, b in (("d_achse0", "d_achse1"), ("d_achse2", "d_achse3"), ("d_achse2b", "d_achse4a")):
        x, y1, y2 = D(p[a][0], 0)[0], D(0, p[a][1])[1], D(0, p[b][1])[1]
        y, k = y1, 0
        while y > y2:
            l = (34, 8)[k % 2]
            d.line((x, y, x, max(y - l, y2)), ink, 5)
            y -= l + 13
            k += 1
    for y, kopf, zeile, at in ((235, "Hüllenfeld", "einzeln verschraubt", (690, 235)), (385, "Spant", "alle 4 m, überall gleich", (500, 385)), (585, "Halterung", "trägt den Raum", (430, 585)), (775, "Leitungen", "laufen im Zwischenraum", (470, 838)), (935, "Raum", "eigener Kasten im 4-m-Raster", (650, 935))):
        x0 = 2700
        yy = D(0, y)[1]
        text(x0, yy - 38, kopf, zeile)
        linie((x0 - 18, yy), D(*at))

    # Verzeichnis und Farben
    x0 = 3560
    d.text((x0, 2330), "Räume und Anlagen", ink, font(78, "SemiBold"), anchor="la")
    for k, n in enumerate(RAEUME):
        x, y = x0 + 40 + (k // 7) * 690, 2500 + (k % 7) * 92
        marke(x, y, k + 1)
        d.text((x + 62, y), n, ink, font(50), anchor="lm")
    d.text((x0, 3170), "Leitungen und Schnitt", ink, font(62, "SemiBold"), anchor="la")
    for k, (c, n) in enumerate((((58, 142, 205), "Wasser und Luft"), ((232, 180, 60), "Strom"), ((214, 72, 58), "Treibstoff"), ((27, 40, 49), "Schnittfläche"))):
        x, y = x0 + (k // 2) * 690, 3290 + (k % 2) * 76
        d.rounded_rectangle((x, y - 15, x + 82, y + 15), 6, c, ink, 4)
        d.text((x + 104, y), n, ink, font(50), anchor="lm")
    img.save(ziel, dpi=(300, 300))
    img.resize((W // 2, H // 2), Image.LANCZOS).save(ziel.rsplit(".", 1)[0] + ".jpg", quality=90)


FLOTTE = [  # Ansicht, Platz auf dem Blatt, Name, Zeile, Platz des Namens
    ("traeger", (60, 390), "Containerträger", "64 m. Die Fracht hängt außen am begehbaren Rückgrat.", (120, 1290)),
    ("tanker", (2620, 430), "Tanker", "56 m. Zum Maschinenraum geht es nur außen über den Steg.", (2700, 1290)),
    ("bergung", (60, 1480), "Bergungsschiff", "40 m. Wrackteile werden in der offenen Bucht zerlegt.", (120, 2270)),
    ("labor", (2400, 1440), "Laborschiff", "Forschung, 30 m. Kühllager, Labor und Gewächshaus.", (2700, 2270)),
    ("vermesser", (60, 2440), "Vermessungsboot", "Forschung, 18 m. Zwei Leute, eine große Messschüssel.", (120, 3270)),
    ("geologe", (1500, 2360), "Geologieschiff", "Forschung, 24 m. Bohrt Asteroiden durch die Bodenluke an.", (1560, 3270)),
]


def flotte(ziel):
    from PIL import Image, ImageDraw, ImageFont

    def font(size, style="Regular"):
        f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", size)
        f.set_variation_by_name(style)
        return f

    blatt = np.empty((H, W, 3), np.float32)
    blatt[:] = PAPER
    for name, (x, y), *_ in FLOTTE:
        v = view(name)
        a = np.clip(v[:, :, 3:], 0, 1)
        z = blatt[y:y + v.shape[0], x:x + v.shape[1]]
        v, a = v[:z.shape[0], :z.shape[1]], a[:z.shape[0], :z.shape[1]]
        z[:] = v[:, :, :3] * a + z * (1 - a)
    img = Image.fromarray((np.clip(blatt, 0, 1) * 255 + 0.5).astype(np.uint8))
    d = ImageDraw.Draw(img)
    ink = tuple(int(v * 255) for v in INK)
    leise = (82, 96, 104)
    d.text((130, 120), "Sechs Schiffe, ein Baukasten", ink, font(132, "SemiBold"), anchor="la")
    d.text((134, 280), "Risszeichnung nach den Schiffen im Spiel. Gerippe, Raumkästen und Leitungen folgen denselben Regeln wie beim Frachter.", leise, font(58), anchor="la")
    klein = ("labor", "vermesser", "geologe")
    for name, (x, y), titel, zeile, (tx, ty) in FLOTTE:
        plan = json.load(open(f"data/schiffe/{name}.json", encoding="utf8"))
        p = META["bilder"][name]["punkte"]
        r = 30
        liste = []
        for k, q in enumerate(plan["raeume"], 1):
            liste.append(f"{k} {q[1]}")
            if name == "traeger" and q[0] in ("maschine", "gang") or name == "tanker" and q[0] == "maschine":
                mx, my = {"traeger maschine": (300, 330), "traeger gang": (940, 545), "tanker maschine": (330, 360)}[name + " " + q[0]]
            else:
                mx, my = p[q[0]][0] / R, p[q[0]][1] / R
            mx, my = x + mx, y + my
            d.ellipse((mx - r, my - r, mx + r, my + r), (250, 251, 250), ink, 4)
            d.text((mx, my + 2), str(k), ink, font(38, "SemiBold"), anchor="mm")
        d.text((tx, ty), titel, ink, font(76, "SemiBold"), anchor="la")
        d.text((tx, ty + 86), zeile, leise, font(46), anchor="la")
        d.text((tx, ty + 142), "   ".join(liste), ink, font(42), anchor="la")
    # Massstaebe und Farben
    x0, y0 = 3760, 2620
    d.text((x0, y0), "Maßstab", ink, font(62, "SemiBold"), anchor="la")
    for k, (m, t) in enumerate(((36, "10 m, Frachtschiffe"), (60, "10 m, Forschungsschiffe"))):
        yy = y0 + 110 + k * 120
        for i in range(10):
            d.rectangle((x0 + i * m, yy, x0 + i * m + m, yy + 18), ink if i % 2 == 0 else (236, 239, 238), ink, 4)
        d.text((x0, yy + 34), t, ink, font(46), anchor="la")
    y0 += 390
    d.text((x0, y0), "Farben", ink, font(62, "SemiBold"), anchor="la")
    for k, (c, t) in enumerate((((58, 142, 205), "Wasser und Luft"), ((232, 180, 60), "Strom"), ((214, 72, 58), "Treibstoff"), ((238, 124, 40), "Halterung"), ((27, 40, 49), "Schnittfläche"))):
        yy = y0 + 118 + k * 66
        d.rounded_rectangle((x0, yy - 15, x0 + 82, yy + 15), 6, c, ink, 4)
        d.text((x0 + 104, yy), t, ink, font(46), anchor="lm")
    img.save(ziel, dpi=(300, 300))
    img.resize((W // 2, H // 2), Image.LANCZOS).save(ziel.rsplit(".", 1)[0] + ".jpg", quality=90)


if __name__ == "__main__" and sys.argv[2:] != ["roh"]:
    aus = {"blatt1": "docs/bilder/bruchzeichnung.png", "blatt2": "docs/bilder/schiffe_riss.png"}[BLATT] if len(sys.argv) < 3 else sys.argv[2]
    (sheet if BLATT == "blatt1" else flotte)(aus)

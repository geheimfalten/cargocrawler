"""Macht aus den Durchgaengen von tools/zeichnung.gd die beschrifteten Risszeichnungen.
python tools/zeichnung.py blatt1|blatt2|blatt3|blatt4|blatt5|blatt6|blatt7|blatt8 [ziel.png]   (mit "roh" als Ziel nur die Ansichten ohne Blatt)"""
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


BORD = [  # Reihenfolge wie MODULE in zeichnung.gd: Modell, Name, was es tut
    ("nm_zerfallsbatterie", "Zerfallsbatterie", "12 kW überall, strahlt"), ("nm_kondensator", "Kondensatorbank", "trägt kurz 60 kW mehr"), ("nm_sicherung", "Sicherungsblock", "trennt bei Überlast"),
    ("nm_umschalter", "Umschalter", "nimmt B, wenn A tot ist"), ("nm_zeitschaltuhr", "Zeitschaltuhr", "schaltet im Takt"), ("nm_waermepumpe", "Wärmepumpe", "kühlt den Reaktor"),
    ("nm_klappradiator", "Klappradiator", "strahlt Wärme ins All ab"), ("nm_kreisel", "Kreiselblock", "bringt Loses zur Ruhe"), ("nm_radar", "Suchradar", "findet Treibendes bis 160 m"),
    ("nm_magnetgreifer", "Magnetgreifer", "zieht Metall an, hält es"), ("nm_sortierer", "Erzsortierer", "trennt Erz von Gestein"), ("nm_teiledrucker", "Teiledrucker", "macht aus Schrott Teile"),
    ("nm_drohnenbucht", "Drohnenbucht", "Drohne flickt Kabel"), ("nm_co2filter", "CO2-Filter", "saugt Kleinteile an"), ("nm_sauerstofferzeuger", "Sauerstofferzeuger", "füllt Flaschen, frisst Eis"),
    ("nm_loeschanlage", "Löschanlage", "drei Stöße, ohne Strom"), ("nm_zuggeraet", "Zuggerät", "misst, wie stark du ziehst"), ("nm_prallschild", "Prallschild", "hält zehn Treffer")]
FELDER = (((58, 142, 205), "Wasser und Luft"), ((232, 180, 60), "Strom"), ((214, 72, 58), "Treibstoff"), ((238, 124, 40), "Halterung"), ((27, 40, 49), "Schnittfläche"))


class Blatt:
    """Leeres Blatt, auf das Ansichten und Schrift kommen."""

    def __init__(s, ansichten):
        from PIL import Image, ImageDraw
        blatt = np.empty((H, W, 3), np.float32)
        blatt[:] = PAPER
        for name, (x, y) in ansichten:
            v = view(name)
            if R < 0.99:
                v = cv2.resize(v, None, fx=1 / R, fy=1 / R, interpolation=cv2.INTER_LINEAR)
            z = blatt[max(y, 0):y + v.shape[0], x:x + v.shape[1]]
            v = v[max(-y, 0):, :][:z.shape[0], :z.shape[1]]
            a = np.clip(v[:, :, 3:], 0, 1)
            z[:] = v[:, :, :3] * a + z * (1 - a)
        s.img = Image.fromarray((np.clip(blatt, 0, 1) * 255 + 0.5).astype(np.uint8))
        s.d = ImageDraw.Draw(s.img)
        s.ink = tuple(int(v * 255) for v in INK)
        s.leise = (82, 96, 104)
        s.fonts = {}

    def font(s, size, style="Regular"):
        from PIL import ImageFont
        if (size, style) not in s.fonts:
            f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", size)
            f.set_variation_by_name(style)
            s.fonts[size, style] = f
        return s.fonts[size, style]

    def text(s, x, y, t, size, style="Regular", leise=False, anchor="la"):
        s.d.text((x, y), t, s.leise if leise else s.ink, s.font(size, style), anchor=anchor)

    def kopf(s, titel, zeile):
        s.text(130, 110, titel, 132, "SemiBold")
        s.text(134, 270, zeile, 58, leise=True)

    def marke(s, x, y, t, r=34, von=None, dunkel=False):
        """von: gezeigter Punkt, dann mit Strich."""
        if von:
            for f, w in (((250, 251, 250), 12), (s.ink, 5)):
                s.d.line((*von, x, y), f, w)
            s.d.ellipse((von[0] - 10, von[1] - 10, von[0] + 10, von[1] + 10), s.ink, (250, 251, 250), 3)
        s.d.ellipse((x - r, y - r, x + r, y + r), s.ink if dunkel else (250, 251, 250), (250, 251, 250) if dunkel else s.ink, 4)
        s.d.text((x, y + 2), str(t), (250, 251, 250) if dunkel else s.ink, s.font(int(r * 1.22), "SemiBold"), anchor="mm")

    def farben(s, x, y):
        for k, (c, t) in enumerate(FELDER):
            s.d.rounded_rectangle((x, y + k * 62 - 14, x + 78, y + k * 62 + 14), 6, c, s.ink, 4)
            s.text(x + 98, y + k * 62, t, 44, anchor="lm")

    def massstab(s, x, y, m, t):
        for i in range(10):
            s.d.rectangle((x + i * m, y, x + i * m + m, y + 18), s.ink if i % 2 == 0 else (236, 239, 238), s.ink, 4)
        s.text(x, y + 32, t, 44)

    def sichern(s, ziel):
        from PIL import Image
        s.img.save(ziel, dpi=(300, 300))
        s.img.resize((W // 2, H // 2), Image.LANCZOS).save(ziel.rsplit(".", 1)[0] + ".jpg", quality=90)


def punkt(name, key, ort):
    p = META["bilder"][name]["punkte"][key]
    return ort[0] + p[0] / R, ort[1] + p[1] / R


VERSATZ = {"nm_zerfallsbatterie": (-70, 95), "nm_kondensator": (-20, 150), "nm_sicherung": (0, 105), "nm_umschalter": (15, 150), "nm_zeitschaltuhr": (45, 100), "nm_waermepumpe": (-60, -95), "nm_kreisel": (80, 75), "nm_magnetgreifer": (95, -45),
           "nm_sortierer": (-60, 110), "nm_teiledrucker": (-30, 120), "nm_drohnenbucht": (25, 125), "nm_co2filter": (15, 125), "nm_sauerstofferzeuger": (-60, 115), "nm_loeschanlage": (95, 95), "nm_zuggeraet": (-75, 60), "nm_klappradiator": (120, -110), "nm_radar": (90, -100), "nm_prallschild": (120, -90)}


def grube(ziel):
    A, B = (70, 150), (92, 2370)
    plan = json.load(open("data/schiffe/bb_grube.json", encoding="utf8"))
    b = Blatt([("grube", A), ("module", B)])
    b.kopf("Grubenschiff", "Entwurf, 61 m lang. Bohrt, bricht, sortiert und schmilzt an Bord. Nummern: die 18 neuen Bordgeräte. Buchstaben: die Räume.")
    for k, q in enumerate(plan["raeume"]):
        b.marke(*punkt("grube", q[0], A), "ABCDEFGHIJ"[k], dunkel=True)
    for k, (id, *_) in enumerate(BORD, 1):
        x, y = punkt("grube", id, A)
        dx, dy = VERSATZ[id]
        b.marke(x + dx, y + dy, k, von=(x, y))
    # Raeume, Farben, Massstab unter dem Bug und dem Heck
    for k, q in enumerate(plan["raeume"] + [["", "Bohrbucht: vier Lafetten, Traktorring, Erzkorb"]]):
        x, y = 150 + (k // 5) * 640, 1790 + (k % 5) * 84
        if q[0]:
            b.marke(x + 30, y, "ABCDEFGHIJ"[k], 30, dunkel=True)
            b.text(x + 82, y, q[1], 46, anchor="lm")
    x, y = punkt("grube", "nm_radar", A)
    bx, by = 2790, 2060
    b.text(bx, by, "Bohrbucht", 62, "SemiBold")
    b.text(bx, by + 74, "offenes Gerippe, vier Lafetten, Traktorring und Erzkorb", 44, leise=True)
    b.d.line((bx + 40, by - 14, bx + 40, by - 150), b.ink, 5)
    b.farben(4330, 330)
    b.massstab(4120, 2170, 72, "10 m")
    b.text(150, 2235, "Die neuen Bordgeräte", 78, "SemiBold")
    for k, (id, name, was) in enumerate(BORD, 1):
        x, y = punkt("module", id, B)
        b.marke(x - 215, y - 128, k)
        b.text(x, y + 186, name, 47, "SemiBold", anchor="ma")
        b.text(x, y + 242, was, 37, leise=True, anchor="ma")
    b.sichern(ziel)


BERGBAU = [  # Ansicht, Platz, Name, Zeile, Platz des Namens
    ("hauer", (60, 260), "Hauer", "32 m, dazu der Bohrer. Fährt mit der Nase an den Fels und schluckt das Erz.", (130, 1270)),
    ("schuett", (2440, 260), "Erzschütter", "57 m. Zwölf Silos im offenen Gerippe, der Kran füllt sie.", (2520, 1330)),
    ("werfter", (60, 1590), "Werfttender", "35 m. Container auf Zurrrahmen, Schweißarm und Drucker reparieren vor Ort.", (130, 2440)),
    ("spaeher", (2100, 1600), "Späher", "19 m. Eine Person sucht mit Radar und Lidar nach Adern.", (2180, 2440)),
    ("sprenger", (3560, 1650), "Sprengboot", "15 m. Schilde vor dem Bug, die Ladungen dahinter.", (3620, 2440)),
]


def bergflotte(ziel):
    b = Blatt([(n, o) for n, o, *_ in BERGBAU])
    b.kopf("Bergbauflotte", "Entwurf, fünf weitere Rümpfe aus demselben Baukasten. Nummern: die neuen Bordgeräte an Bord, wie auf dem Blatt „Grubenschiff“.")
    for name, ort, titel, zeile, (tx, ty) in BERGBAU:
        plan = json.load(open(f"data/schiffe/bb_{name}.json", encoding="utf8"))
        p = META["bilder"][name]["punkte"]
        da = []
        for k, (id, gname, _) in enumerate(BORD, 1):
            if id in p:
                da.append(f"{k} {gname}")
                x, y = punkt(name, id, ort)
                dx, dy = PLATZ.get((name, k), (0, 78))
                b.marke(x + dx, y + dy, k, 26, von=(x, y))
        for k, q in enumerate(plan["raeume"]):
            if (name, q[0]) not in OHNE:
                b.marke(*punkt(name, q[0], ort), "ABCDEFGH"[k], 25, dunkel=True)
        b.text(tx, ty, titel, 76, "SemiBold")
        b.text(tx, ty + 86, zeile, 45, leise=True)
        b.text(tx, ty + 144, "   ".join("ABCDEFGH"[k] + " " + q[1] for k, q in enumerate(plan["raeume"])), 40)
        zeilen, z = [], ""
        for t in da:
            if len(z) + len(t) > (62 if name in ("spaeher", "sprenger") else 96):
                zeilen.append(z)
                z = ""
            z += ("   " if z else "") + t
        for i, z in enumerate(zeilen + [z]):
            b.text(tx, ty + 198 + i * 50, z, 40, leise=True)
    b.text(130, 2830, "Wer was macht", 78, "SemiBold")
    KETTE = [("Späher", "findet die Ader"), ("Sprengboot", "bricht den Fels auf"), ("Hauer", "bohrt und fördert"), ("Grubenschiff", "sortiert und schmilzt"), ("Erzschütter", "fährt das Erz ab")]
    for k, (n, t) in enumerate(KETTE):
        x = 130 + k * 700
        b.d.rounded_rectangle((x, 2960, x + 590, 3130), 22, (250, 251, 250), b.ink, 5)
        b.text(x + 295, 3010, n, 54, "SemiBold", anchor="mm")
        b.text(x + 295, 3080, t, 42, leise=True, anchor="mm")
        if k < 4:
            b.d.line((x + 604, 3045, x + 676, 3045), b.ink, 7)
            b.d.polygon([(x + 692, 3045), (x + 662, 3027), (x + 662, 3063)], b.ink)
    b.text(130, 3180, "Der Werfttender versorgt alle: flickt Leitungen, druckt Ersatzteile, tauscht Container.", 46, leise=True)
    b.massstab(130, 3300, 38, "10 m, Erzschütter")
    b.massstab(720, 3300, 42, "10 m, Hauer und Werfttender")
    b.massstab(1480, 3300, 58, "10 m, Späher und Sprengboot")
    b.farben(4230, 2880)
    b.sichern(ziel)


KLEIN = [  # Ansicht, Platz, Name, Zeile, Platz des Namens
    ("packesel", (60, 230), "Packesel", "22 m. Ein ganzer Container, mit vier Gurten auf den Zurrrahmen gespannt.", (130, 1330)),
    ("schlepper", (1880, 330), "Schlepper", "14 m. Offener Sitz im Käfig, hinten eine leere Containerwiege.", (1960, 1230)),
    ("greifer", (3000, 230), "Greifer", "18 m. Der Arm sitzt auf dem Dach, unterm Rumpf wartet ein leerer Zurrrahmen.", (3080, 1480)),
    ("flicker", (40, 1700), "Flickkahn", "15 m. Schweißarm an der Schiene, Werkzeug außen, Platz für einen Halbcontainer.", (130, 2640)),
    ("karren", (1740, 1720), "Karren", "14 m. Halber Container auf dem Rücken, kleiner Arm.", (1810, 2640)),
    ("geruest", (3340, 1700), "Gerüstkahn", "12 m. Gestänge mit Lampen und Winde um einen Halbcontainer.", (3410, 2640)),
]
TEILE = [("ut_zurrrahmen", "Zurrrahmen", "hält einen Container"), ("ut_zurrrahmen_halb", "Halber Zurrrahmen", "für einen Halbcontainer"), ("ut_schweissarm_schiene", "Schweißarm", "fährt an der Schiene"),
         ("ut_greifarm_klein", "Kleiner Greifarm", "packt Kisten und Brocken"), ("ut_arm_sockel", "Armsockel", "dreht den großen Arm"), ("ut_geruest_feld", "Gerüstfeld", "trägt Lampen und Werkzeug"),
         ("ut_anbau_winde", "Winde", "zieht Lasten an Bord"), ("ut_anbau_werkzeugbrett", "Werkzeugbrett", "Zangen und Schlüssel"), ("ut_anbau_kabeltrommel", "Kabeltrommel", "Strom nach draußen"),
         ("ut_lampe_strahler", "Strahler", "leuchtet die Arbeitsstelle aus"), ("ut_lampe_rundum", "Rundumlicht", "warnt beim Schwenken"), ("ut_schweissgeraet", "Schweißgerät", "Naht und Flickplatte"),
         ("ut_zurrgurt_quer", "Spanngurt", "hält den Container fest"), ("ut_einmannkabine_offen", "Offener Sitz", "Käfig statt Kabine"), ("ut_schlepphaken", "Schlepphaken", "zieht Wracks und Container"),
         ("ut_werkzeugausleger", "Werkzeugausleger", "Schlagschrauber am Federzug"), ("ut_ersatzteilrack", "Ersatzteilrack", "Bleche und Rohre zum Flicken"), ("ut_gasflaschenrack", "Gasflaschen", "Schweißgas"),
         ("ut_werkzeugkiste_gross", "Werkzeugkiste", "Zange, Hammer, Schlüssel"), ("ut_kettenzug", "Kettenzug", "hebt von Hand")]


def kleinboote(ziel):
    b = Blatt([(n, o) for n, o, *_ in KLEIN])
    b.kopf("Kleine Arbeitsboote", "Entwurf. Eine Kabine, viel Werkzeug, ein Container angeschnallt oder Platz für einen. Der Lack ist nie ganz, die Bleche sind aus anderen Schiffen.")
    for name, ort, titel, zeile, (tx, ty) in KLEIN:
        plan = json.load(open(f"data/schiffe/kb_{name}.json", encoding="utf8"))
        p = META["bilder"][name]["punkte"]
        da = []
        for k, (id, gname, _) in enumerate(TEILE, 1):
            if id in p:
                da.append(f"{k} {gname}")
                x, y = punkt(name, id, ort)
                dx, dy = PLATZ.get((name, k), (0, 78))
                b.marke(x + dx, y + dy, k, 26, von=(x, y))
        for k, q in enumerate(plan["raeume"]):
            b.marke(*punkt(name, q[0], ort), "ABCDEFGH"[k], 25, dunkel=True)
        b.text(tx, ty, titel, 76, "SemiBold")
        b.text(tx, ty + 86, zeile, 45, leise=True)
        b.text(tx, ty + 144, "   ".join("ABCDEFGH"[k] + " " + q[1] for k, q in enumerate(plan["raeume"])), 40)
        zeilen, z = [], ""
        for t in da:
            if len(z) + len(t) > 70:
                zeilen.append(z)
                z = ""
            z += ("   " if z else "") + t
        for i, z in enumerate(zeilen + [z]):
            b.text(tx, ty + 198 + i * 50, z, 40, leise=True)
    b.text(130, 3030, "Wie sie arbeiten", 78, "SemiBold")
    for k, (n, t) in enumerate([("Packesel", "fährt Container von Dock zu Dock"), ("Karren", "bringt Halbcontainer ins Gerüst"), ("Gerüstkahn", "baut um den Container auf"), ("Flickkahn", "schweißt und flickt vor Ort"), ("Greifer", "holt Wracks und Brocken"), ("Schlepper", "zieht, was nicht fahren kann")]):
        x = 130 + k * 665
        b.d.rounded_rectangle((x, 3130, x + 590, 3290), 22, (250, 251, 250), b.ink, 5)
        b.text(x + 295, 3175, n, 54, "SemiBold", anchor="mm")
        b.text(x + 295, 3245, t, 38, leise=True, anchor="mm")
    b.massstab(130, 3380, 38, "10 m, Packesel und Greifer")
    b.massstab(900, 3380, 42, "10 m, kleine Boote")
    b.farben(4230, 3000)
    b.sichern(ziel)


ROHR = [
    ("rohrlader", (60, 230), "Rohrlader", "17 m. Ein ganzer Container im Rohrsattel zwischen Seitengerüsten, vorn die Kabine unterm Dachkäfig.", (130, 1580)),
    ("kaefer", (2600, 260), "Rohrkäfer", "11 m. Schmaler Rumpf, von Ringen umspannt, obenauf ein Halbcontainer, der Mast auf dem Dachkäfig.", (2680, 1580)),
    ("mastkahn", (60, 1960), "Mastkahn", "13 m. Offenes Deck mit Mast, Seilen und Winde, ein Halbcontainer im Rohrsattel.", (130, 3140)),
]
ROHRTEILE = [("ut_rohrring_rumpf", "Rohrring", "verstärkt den Rumpf"), ("ut_rohrsattel_container", "Rohrsattel", "trägt einen Container"), ("ut_rohrsattel_halb", "Halber Rohrsattel", "trägt einen Halbcontainer"),
             ("ut_rohrmast_ausleger", "Rohrmast", "Fachwerk mit Seilrolle"), ("ut_rohrkaefig_dach", "Dachkäfig", "schützt die Kabine"), ("ut_rohrstrebe_lang", "Rohrstrebe", "steift den Aufbau"),
             ("ut_abspannseile_satz", "Abspannseile", "halten den Mast"), ("ut_rohrleiter_aussen", "Rohrleiter", "Einstieg von außen"), ("ut_zurrgurt_quer", "Spanngurt", "hält den Container fest"),
             ("ut_anbau_winde", "Winde", "zieht Lasten an Bord"), ("ut_lampe_strahler", "Strahler", "leuchtet die Arbeitsstelle aus"), ("ut_rohrkonsole_werkzeug", "Werkzeugkonsole", "Schlüssel, Zange, Hammer")]


def rohrboote(ziel):
    b = Blatt([(n, o) for n, o, *_ in ROHR])
    b.kopf("Rohrrig-Boote", "Entwurf. Nachträglich verstärkt: Rohrringe, Sättel und Masten sind angeschweißt, die Bleche darunter sind alt.")
    for name, ort, titel, zeile, (tx, ty) in ROHR:
        plan = json.load(open(f"data/schiffe/kb_{name}.json", encoding="utf8"))
        p = META["bilder"][name]["punkte"]
        da = []
        for k, (id, gname, _) in enumerate(ROHRTEILE, 1):
            if id in p:
                da.append(f"{k} {gname}")
                x, y = punkt(name, id, ort)
                dx, dy = PLATZ.get((name, k), (0, 78))
                b.marke(x + dx, y + dy, k, 26, von=(x, y))
        for k, q in enumerate(plan["raeume"]):
            b.marke(*punkt(name, q[0], ort), "ABCDEFGH"[k], 25, dunkel=True)
        b.text(tx, ty, titel, 76, "SemiBold")
        b.text(tx, ty + 86, zeile, 45, leise=True)
        b.text(tx, ty + 144, "   ".join("ABCDEFGH"[k] + " " + q[1] for k, q in enumerate(plan["raeume"])), 40)
        zeilen, z = [], ""
        for t in da:
            if len(z) + len(t) > 80:
                zeilen.append(z)
                z = ""
            z += ("   " if z else "") + t
        for i, z in enumerate(zeilen + [z]):
            b.text(tx, ty + 198 + i * 50, z, 40, leise=True)
    b.massstab(2700, 2400, 130, "10 m, Rohrkäfer")
    b.massstab(2700, 2560, 118, "10 m, Mastkahn")
    b.massstab(2700, 2720, 100, "10 m, Rohrlader")
    b.farben(4230, 3000)
    b.sichern(ziel)


LUXTEILE = [("lx_fluegel_breit", "Breiter Flügel", "trägt Turbinen und Rumpf"), ("lx_heckflosse", "Heckflosse", "mit Seitenruder"), ("lx_turbine_flach", "Flache Turbine", "leise, breit, weiß"),
            ("lx_ftl_ring", "Sprungantrieb", "kompakter Ring am Heck"), ("lx_antenne_gross", "Große Antenne", "Fernverbindung"), ("lx_sensorleiste", "Science-Leiste", "Linse, Spektrometer, Strahlung"),
            ("lx_scheinwerferarray", "Scheinwerferarray", "sieben Lichter am Bug"), ("lx_zusatztank_extern", "Zusatztank", "außen, abwerfbar"), ("lx_luke_rund", "Einstiegsluke", "rund, mit Rampe"),
            ("lx_cockpitfront_glas", "Glasfront", "Blick wie aus einem Fenster"), ("lx_cockpitpult_breit", "Breites Pult", "zwei Sitze nebeneinander"), ("lx_kuechenzeile_lux", "Küche", "Stein, Induktion"),
            ("lx_bett_doppel", "Doppelbett", "eins je Schlafzimmer"), ("lx_gitterglaswand", "Gitterglaswand", "Metallgitter mit Glas"), ("lx_schiebetuer", "Schiebetür", "elektrisch, mit Sensor"), ("lx_sofa_salon", "Sofa", "im Salon"), ("lx_bad_modul", "Bad", "Nasszelle")]


def luxus(ziel):
    b = Blatt([("yacht", (120, 260))])
    b.kopf("Weiße Yacht", "Entwurf. Ziviles Luxusschiff: GFK-Formen aus Stahl, breite Flügel, Heckflossen, flache Turbinen, Glasfront und viel Platz zum Gehen.")
    plan = json.load(open("data/schiffe/lx_yacht.json", encoding="utf8"))
    p = META["bilder"]["yacht"]["punkte"]
    da = []
    for k, (id, gname, was) in enumerate(LUXTEILE, 1):
        if id in p:
            da.append((k, gname, was))
            x, y = punkt("yacht", id, (120, 260))
            dx, dy = PLATZ.get(("yacht", k), (0, 78))
            b.marke(x + dx, y + dy, k, 26, von=(x, y))
    for k, q in enumerate(plan["raeume"]):
        b.marke(*punkt("yacht", q[0], (120, 260)), "ABCDEFGH"[k], 25, dunkel=True)
    b.text(130, 2330, "Räume", 60, "SemiBold")
    for k, q in enumerate(plan["raeume"]):
        b.text(130, 2420 + k * 56, "ABCDEFGH"[k] + "  " + q[1], 44)
    b.text(1100, 2330, "Teile", 60, "SemiBold")
    for i, (k, g, w) in enumerate(da):
        col, row = divmod(i, 7)
        b.text(1100 + col * 1300, 2420 + row * 56, f"{k}  {g}", 44)
        b.text(1100 + col * 1300 + 520, 2420 + row * 56, w, 40, leise=True)
    b.massstab(130, 3300, 108, "10 m")
    b.farben(4230, 3000)
    b.sichern(ziel)


HANDEL = [("alteisen", (60, 230), "Alteisenmann", "34 m. Offene Sortiermulden unter Magnetbügeln, an den Bordwänden lose Fangnetze voller Teile.", (130, 1600)),
          ("kolonial", (2780, 260), "Kolonialwaren", "24 m. Die Seitenwand ist die Ladentheke, drinnen Regale voll Ramsch.", (2860, 1600))]


def haendler(ziel):
    import plan_haendler as H
    b = Blatt([(n, o) for n, o, *_ in HANDEL])
    b.kopf("Händlerschiffe", "Entwurf. Sie kaufen, was man abschneidet, und verkaufen, was sich sonst niemand wünscht.")
    for name, ort, titel, zeile, (tx, ty) in HANDEL:
        plan = json.load(open(f"data/schiffe/hd_{name}.json", encoding="utf8"))
        p = META["bilder"][name]["punkte"]
        da = []
        for k, (id, gname, was) in enumerate(H.HTEILE, 1):
            if id in p:
                da.append(f"{k} {gname}")
                x, y = punkt(name, id, ort)
                dx, dy = PLATZ.get((name, k), (0, 78))
                b.marke(x + dx, y + dy, k, 26, von=(x, y))
        for k, q in enumerate(plan["raeume"]):
            b.marke(*punkt(name, q[0], ort), "ABCDEFGH"[k], 25, dunkel=True)
        b.text(tx, ty, titel, 76, "SemiBold")
        b.text(tx, ty + 86, zeile, 45, leise=True)
        b.text(tx, ty + 144, "   ".join("ABCDEFGH"[k] + " " + q[1] for k, q in enumerate(plan["raeume"])), 40)
        zeilen, z = [], ""
        for t in da:
            if len(z) + len(t) > 70:
                zeilen.append(z)
                z = ""
            z += ("   " if z else "") + t
        for i, z in enumerate(zeilen + [z]):
            b.text(tx, ty + 198 + i * 50, z, 40, leise=True)
    b.massstab(130, 3300, 70, "10 m, Alteisenmann")
    b.massstab(1100, 3300, 84, "10 m, Kolonialwaren")
    b.farben(4230, 3000)
    b.sichern(ziel)


PLATZ = {("hauer", 14): (60, 70), ("hauer", 3): (-14, 84), ("hauer", 2): (-40, 84), ("hauer", 16): (70, -70), ("hauer", 10): (70, -50), ("hauer", 7): (80, -50), ("schuett", 9): (70, -60), ("werfter", 9): (70, -60), ("werfter", 7): (80, -50), ("werfter", 13): (62, 50), ("werfter", 12): (-50, 84), ("werfter", 3): (56, -60),
         ("spaeher", 9): (70, -60), ("spaeher", 4): (-62, 40), ("sprenger", 9): (70, -60), ("sprenger", 18): (84, 40)}
OHNE = {("schuett", "maschine")}

if __name__ == "__main__" and sys.argv[2:] != ["roh"]:
    aus = {"blatt1": "docs/bilder/bruchzeichnung.png", "blatt2": "docs/bilder/schiffe_riss.png", "blatt3": "docs/bilder/grubenschiff_riss.png", "blatt4": "docs/bilder/bergbauflotte_riss.png", "blatt5": "docs/bilder/kleinboote_riss.png", "blatt6": "docs/bilder/rohrboote_riss.png", "blatt7": "docs/bilder/yacht_riss.png", "blatt8": "docs/bilder/haendler_riss.png"}[BLATT] if len(sys.argv) < 3 else sys.argv[2]
    {"blatt1": sheet, "blatt2": flotte, "blatt3": grube, "blatt4": bergflotte, "blatt5": kleinboote, "blatt6": rohrboote, "blatt7": luxus, "blatt8": haendler}[BLATT](aus)

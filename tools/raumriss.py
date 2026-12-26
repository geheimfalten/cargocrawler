"""Risse der Raetselraeume fuer den Storymodus: ein Blatt je Raum, dazu eine Uebersicht.
  python tools/raumriss.py [raum ...]        zeichnet neu und setzt die Blaetter nach docs/story/raeume/
  python tools/raumriss.py setzen [raum ...] setzt nur die Blaetter neu, ohne zu zeichnen
Die Raeume stehen in tools/raeume_story.py. Masse in Metern: u nach rechts durch den Raum, w vom Hintergrund nach vorn, h nach oben."""
import json
import math
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

MASS = json.load(open("data/masse.json", encoding="utf8"))
INK, LEISE, PAPIER = (22, 32, 40), (82, 96, 104), (236, 239, 238)
ROT = (206, 38, 38)
WEG = {"A": (0, 137, 123), "B": (194, 24, 91), "C": (57, 73, 171), "D": (141, 98, 0)}
FARBE = {"strom": "#d9a92e", "sprit": "#c03a30", "wasser": "#2f7fb5", "daten": "#7b8790", "stahl": "#5d7480", "wand": "#9aa5a6", "innen": "#bfc8c4", "innen2": "#a3aeab", "warm": "#dcc494", "warm2": "#c2a673",
         "kalt": "#a5c2cd", "kalt2": "#88a9b6", "lade": "#b7bd9b", "lade2": "#99a07f", "klinik": "#b9d2c4", "klinik2": "#97b5a6", "huelle": "#93a1a6", "huelle2": "#7f8e94"}
G = lambda p: [float(p[1]), float(p[2]), -float(p[0])]


class Raum:
    def __init__(s):
        s.teile, s.wege, s.marken, s.pfeile, s.schilder, s.zonen, s.schnitte = [], [], [], [], [], [], []

    def m(s, id, u, w, h, ry=0, rx=0, rz=0, gross=1.0, f=None):
        s.teile.append({"t": "m", "id": id, "p": G((u, w, h)), "r": [rx, ry, rz], "s": gross, **({"f": f} if f else {})})

    def an(s, id, seite, laengs, h=None, wand=0.0, gross=1.0, luft=0.0):
        """Mit dem Ruecken an die Wand: hinten (laengs = u), links oder rechts (laengs = w). Ohne h auf dem Boden bei h = 0."""
        c, d = MASS[id]
        y = (h if h is not None else d[1] / 2 * gross) - c[1] * gross
        t = d[2] / 2 * gross + luft
        if seite == "hinten":
            s.m(id, laengs, wand + t, y, -90, gross=gross)
        elif seite == "links":
            s.m(id, wand + t, laengs, y, 0, gross=gross)
        else:
            s.m(id, wand - t, laengs, y, 180, gross=gross)

    def steh(s, id, u, w, ry=0, gross=1.0, h0=0.0):
        c, d = MASS[id]
        s.m(id, u, w, h0 + d[1] / 2 * gross - c[1] * gross, ry, gross=gross)

    def b(s, u, w, h, f, schnitt=False, feld=0.0, r=None):
        """Quader von u[0] bis u[1] und so weiter."""
        c = [(q[0] + q[1]) / 2 for q in (u, w, h)]
        g = [abs(w[1] - w[0]), abs(h[1] - h[0]), abs(u[1] - u[0])]
        s.teile.append({"t": "b", "p": G(c), "g": g, "f": FARBE.get(f, f), "schnitt": schnitt, "feld": feld, **({"r": r} if r else {})})

    def rohr(s, pts, d=0.06, f="strom"):
        s.teile.append({"t": "r", "pts": [G(p) for p in pts], "d": d, "f": FARBE.get(f, f)})

    def k(s, u, w, h, d, f):
        s.teile.append({"t": "k", "p": G((u, w, h)), "d": d, "f": FARBE.get(f, f)})

    def figur(s, id, u, w, h, ry=0, rx=0, rz=0):
        s.teile.append({"t": "f", "id": id, "p": G((u, w, h)), "r": [rx, ry, rz]})

    def flaeche(s, achse, fest, a, b, f, loecher=(), dick=0.2, aussen=-1, feld=1.2):
        """Wand mit rechteckigen Loechern. achse: w (hintere Wand), u (Stirnwand), h (Boden). a und b: Spannen der beiden anderen Achsen."""
        xs = sorted({a[0], a[1], *[x for l in loecher for x in l[:2]]})
        ys = sorted({b[0], b[1], *[y for l in loecher for y in l[2:]]})
        q = sorted((fest, fest + aussen * dick))
        for x0, x1 in zip(xs, xs[1:]):
            for y0, y1 in zip(ys, ys[1:]):
                if any(l[0] <= x0 and x1 <= l[1] and l[2] <= y0 and y1 <= l[3] for l in loecher):
                    continue
                if achse == "w":
                    s.b((x0, x1), q, (y0, y1), f, feld=feld)
                elif achse == "u":
                    s.b(q, (x0, x1), (y0, y1), f, feld=feld)
                else:
                    s.b((x0, x1), (y0, y1), q, f, feld=feld)

    def kasten(s, u, w, h, f="innen", loecher=None, boden=True, links=True, hinten=True, vorn=0.0, dick=0.2):
        """Raum, dem Decke, Vorderwand und rechte Wand fehlen. Die Schnittkanten sind schwarz.
        loecher: {"hinten": [(u0, u1, h0, h1)], "links": [(w0, w1, h0, h1)], "boden": [(u0, u1, w0, w1)]}. vorn: so hoch bleibt die vordere Wand stehen."""
        l = loecher or {}
        d = dick
        if vorn:
            s.b((u[0] - d, u[1]), (w[1], w[1] + d), (h[0] - d, h[0] + vorn), f)
            s.b((u[0] - d, u[1]), (w[1], w[1] + d), (h[0] + vorn, h[0] + vorn + 0.02), "stahl", True)
            s.b((u[1], u[1] + 0.02), (w[1], w[1] + d), (h[0] - d, h[0] + vorn + 0.02), "stahl", True)
        if boden:
            s.flaeche("h", h[0], u, w, f + "2" if f + "2" in FARBE else f, l.get("boden", ()), d)
            s.b((u[0] - d, u[1] + 0.012), (w[1], w[1] + 0.02), (h[0] - d, h[0]), "stahl", True)
            s.b((u[1], u[1] + 0.02), (w[0] - d, w[1] + 0.012), (h[0] - d, h[0]), "stahl", True)
        if hinten:
            s.flaeche("w", w[0], u, h, f, l.get("hinten", ()), d)
            s.b((u[0] - d, u[1]), (w[0] - d, w[0]), (h[1], h[1] + 0.02), "stahl", True)
            s.b((u[1], u[1] + 0.02), (w[0] - d, w[0]), (h[0] - d, h[1] + 0.02), "stahl", True)
        if links:
            s.flaeche("u", u[0], (w[0] - d, w[1]), h, f, l.get("links", ()), d)
            s.b((u[0] - d, u[0]), (w[0] - d, w[1]), (h[1], h[1] + 0.02), "stahl", True)
            s.b((u[0] - d, u[0]), (w[1], w[1] + 0.02), (h[0] - d, h[1] + 0.02), "stahl", True)

    def spant(s, u, w, h, d=0.22):
        """Rahmen eines Spants im Hintergrund: hinten hoch, unten nach vorn."""
        for q in (((u - 0.05, u + 0.05), (w[0], w[0] + d), h), ((u - 0.05, u + 0.05), w, (h[0], h[0] + d))):
            s.b(*q, "stahl")
        s.b((u - 0.14, u + 0.14), (w[0], w[0] + 0.04), h, "stahl")
        s.b((u - 0.14, u + 0.14), w, (h[0], h[0] + 0.04), "stahl")

    # --- was darueber gezeichnet wird ---
    def weg(s, n, pts, hinter=()):
        """hinter: Nummern der Abschnitte, die hinter einer Wand liegen, gestrichelt."""
        s.wege.append((n, [tuple(map(float, p)) for p in pts], set(hinter)))

    def hindernis(s, n, u, w, h, dx=0, dy=0):
        s.marken.append((n, (u, w, h), dx, dy))

    def zone(s, pts, f, deckt=0.3):
        """Durchscheinende Flaeche, etwa der Blick eines Fuehlers oder ein Lichtkegel."""
        s.zonen.append((pts, f, deckt))

    def schnitt(s, n, pts):
        """Hier schneidet, wer Weg n nimmt: gestrichelter Umriss."""
        s.schnitte.append((n, pts))

    def pfeil(s, a, b, f=(47, 127, 181), dick=7):
        s.pfeile.append((a, b, f, dick))

    def schild(s, u, w, h, dx, dy, t):
        s.schilder.append(((u, w, h), dx, dy, t))


# --- Blickrichtung ----------------------------------------------------------------------------------------
def achsen(gier=33.0, nick=30.0):
    y, n = math.radians(gier), math.radians(nick)
    z = np.array([math.cos(n) * math.cos(y), math.sin(n), -math.cos(n) * math.sin(y)])   # zur Kamera
    r = np.array([-math.sin(y), 0.0, -math.cos(y)])
    return r, np.cross(z, r), z


SCHRAEG = achsen()
OBEN = (np.array([0.0, 0, -1]), np.array([-1.0, 0, 0]), np.array([0.0, 1, 0]))


class Sicht:
    def __init__(s, name, ax, box, breit, hoch):
        """Passt die Eckpunkte des Raums (u, w, h) in breit x hoch Pixel."""
        s.name, s.ax = name, ax
        e = np.array([G((u, w, h)) for u in box[0] for w in box[1] for h in box[2]])
        x, y = e @ ax[0], e @ ax[1]
        s.ppm = min(breit / np.ptp(x), hoch / np.ptp(y))
        s.b, s.h = int(np.ptp(x) * s.ppm) + 2, int(np.ptp(y) * s.ppm) + 2
        s.mitte = ((x.min() + x.max()) / 2, (y.min() + y.max()) / 2)
        z = e @ ax[2]
        s.ziel = ax[0] * s.mitte[0] + ax[1] * s.mitte[1] + ax[2] * (z.min() + z.max()) / 2

    def __call__(s, p):
        q = np.array(G(p))
        return ((q @ s.ax[0] - s.mitte[0]) * s.ppm + s.b / 2, s.h / 2 - (q @ s.ax[1] - s.mitte[1]) * s.ppm)

    def auftrag(s):
        return {"name": s.name, "rechts": list(s.ax[0]), "oben": list(s.ax[1]), "zurueck": list(s.ax[2]), "ziel": list(s.ziel), "ppm": s.ppm, "b": s.b, "h": s.h}


# --- Setzen ------------------------------------------------------------------------------------------------
def schrift(g, stil="Regular"):
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", g)
    f.set_variation_by_name(stil)
    return f


def umbruch(d, t, f, breit):
    out = []
    for absatz in t.split("\n"):
        z = ""
        for wort in absatz.split(" "):
            if z and d.textlength(z + " " + wort, font=f) > breit:
                out.append(z)
                z = wort
            else:
                z = (z + " " + wort) if z else wort
        out.append(z)
    return out


def absatz(d, x, y, t, f, breit, farbe=INK, zeile=1.32):
    for z in umbruch(d, t, f, breit):
        d.text((x, y), z, farbe, f)
        y += f.size * zeile
    return y


def linie(d, pts, farbe, dick, strich=0.0):
    if not strich:
        d.line(pts, farbe, dick, joint="curve")
        for x, y in (pts[0], pts[-1]):
            d.ellipse((x - dick / 2, y - dick / 2, x + dick / 2, y + dick / 2), farbe)
        return
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        l = math.hypot(x1 - x0, y1 - y0)
        n = max(1, round(l / strich / 2))
        for k in range(n):
            a, b = (k + 0.14) / n, (k + 0.66) / n
            d.line((x0 + (x1 - x0) * a, y0 + (y1 - y0) * a, x0 + (x1 - x0) * b, y0 + (y1 - y0) * b), farbe, dick)


def glatt(p, n=9):
    """Ecken runden, damit die Wege wie geflogen aussehen."""
    if len(p) < 3:
        return p, [0] * (len(p) - 1)
    q, teil = [p[0]], []
    for i in range(1, len(p) - 1):
        a, b, c = (np.array(v) for v in p[i - 1:i + 2])
        r = min(0.42, 0.42)
        u, w = b + (a - b) * r, b + (c - b) * r
        q.append(tuple(u)); teil.append(i - 1)
        for k in range(1, n + 1):
            t = k / n
            q.append(tuple((1 - t) ** 2 * u + 2 * t * (1 - t) * b + t * t * w)); teil.append(i - 1 if t <= 0.5 else i)
    q.append(p[-1]); teil.append(len(p) - 2)
    return q, teil


def spitze(d, a, b, farbe, g):
    w = math.atan2(b[1] - a[1], b[0] - a[0])
    e = [(b[0] + math.cos(w) * g * 0.7, b[1] + math.sin(w) * g * 0.7)] + [(b[0] - math.cos(w + s) * g, b[1] - math.sin(w + s) * g) for s in (0.55, -0.55)]
    d.polygon(e, farbe)


def ueberzeichnen(d, r, sicht, ox, oy, mass=1.0):
    P = lambda p: (lambda q: (q[0] + ox, q[1] + oy))(sicht(p))
    weiss = (255, 255, 255)
    for n, pts in r.schnitte:
        q = [P(p) for p in pts + pts[:1]]
        d.line(q, weiss, int(13 * mass), joint="curve")
        linie(d, q, WEG[n], int(7 * mass), 11 * mass)
    for a, b, f, dick in r.pfeile:
        a, b = P(a), P(b)
        for farbe, w in ((weiss, dick + 5), (f, dick)):
            d.line((*a, *b), farbe, int(w * mass))
        spitze(d, a, b, f, 26 * mass)
    for n, pts, hinter in r.wege:
        q, teil = glatt(pts)
        q = [P(p) for p in q]
        lauf = []
        for k in range(len(q) - 1):
            if lauf and lauf[-1][0] == (teil[k] in hinter):
                lauf[-1][1].append(q[k + 1])
            else:
                lauf.append([teil[k] in hinter, [q[k], q[k + 1]]])
        for _, z in lauf:
            linie(d, z, weiss, int(16 * mass))
        for weg_, z in lauf:
            linie(d, z, WEG[n], int(9 * mass), 15 * mass if weg_ else 0)
        spitze(d, q[-4] if len(q) > 4 else q[-2], q[-1], WEG[n], 31 * mass)
    for n, pts, _ in r.wege:   # Buchstaben am Anfang
        x, y = P(pts[0])
        k = 27 * mass
        d.ellipse((x - k, y - k, x + k, y + k), WEG[n], weiss, int(5 * mass))
        d.text((x, y + 1), n, weiss, schrift(int(34 * mass), "Bold"), anchor="mm")
    for p, dx, dy, t in r.schilder:
        x, y = P(p)
        f = schrift(int(31 * mass))
        X, Y = x + dx * mass, y + dy * mass
        d.line((x, y, X, Y), weiss, int(8 * mass)); d.line((x, y, X, Y), INK, int(3 * mass))
        d.ellipse((x - 6 * mass, y - 6 * mass, x + 6 * mass, y + 6 * mass), INK, weiss, 2)
        a = "ls" if dx >= 0 else "rs"
        d.text((X + (8 if dx >= 0 else -8) * mass, Y + 9 * mass), t, INK, f, anchor=a, stroke_width=int(5 * mass), stroke_fill=weiss)
    for n, p, dx, dy in r.marken:
        x, y = P(p)
        X, Y = x + dx * mass, y + dy * mass
        if dx or dy:
            d.line((x, y, X, Y), weiss, int(9 * mass)); d.line((x, y, X, Y), ROT, int(4 * mass))
            d.ellipse((x - 7 * mass, y - 7 * mass, x + 7 * mass, y + 7 * mass), ROT, weiss, 2)
        k = 36 * mass
        d.polygon([(X, Y - k), (X + k, Y), (X, Y + k), (X - k, Y)], ROT, weiss)
        d.line([(X, Y - k), (X + k, Y), (X, Y + k), (X - k, Y), (X, Y - k)], weiss, int(5 * mass))
        d.text((X, Y), str(n), weiss, schrift(int(37 * mass), "Bold"), anchor="mm")


def lichter(img, r, dunkel, stellen):
    """Zonen einfaerben, dunkle Raeume abdunkeln. dunkel: [(Ort, Reichweite in m)], dort ist es hell."""
    from PIL import ImageChops, ImageFilter
    for s, ox, oy, maske in stellen:
        if dunkel is not None:
            hell = Image.new("L", maske.size, 0)
            h = ImageDraw.Draw(hell)
            for p, weit in dunkel:
                x, y = s(p)
                h.ellipse((x - weit * s.ppm, y - weit * s.ppm * 0.8, x + weit * s.ppm, y + weit * s.ppm * 0.8), 255)
            hell = hell.filter(ImageFilter.GaussianBlur(float(0.38 * s.ppm)))
            schatten = ImageChops.multiply(ImageChops.invert(hell), maske).point(lambda v: int(v * 0.66))
            img.paste((13, 24, 44), (ox, oy), schatten)
        for pts, f, deckt in r.zonen:
            m = Image.new("L", maske.size, 0)
            ImageDraw.Draw(m).polygon([s(p) for p in pts], int(255 * deckt))
            img.paste(f, (ox, oy), m)
    return img


FIG = {"M": "Marder", "P": "Pip", "K": "Mokka"}


def blatt(name, q, Z, sichten):
    B, H = 3508, 2480
    r = q["raum"]
    img = Image.new("RGB", (B, H), PAPIER)
    main, plan = sichten
    bilder = []
    for s in (main, plan):
        v = Z.view(s.name)
        rgb = Image.fromarray((np.clip(v[:, :, :3], 0, 1) * 255 + 0.5).astype(np.uint8))
        bilder.append((rgb, Image.fromarray((np.clip(v[:, :, 3], 0, 1) * 255).astype(np.uint8))))
    ox, oy = 70 + (2300 - main.b) // 2, 330 + (1370 - main.h) // 2
    img.paste(bilder[0][0], (ox, oy), bilder[0][1])
    px, py = 90, 1870 + max(0, (480 - plan.h) // 2)
    img.paste(bilder[1][0], (px, py), bilder[1][1])
    img = lichter(img, r, q.get("dunkel"), ((main, ox, oy, bilder[0][1]), (plan, px, py, bilder[1][1])))
    d = ImageDraw.Draw(img)
    ueberzeichnen(d, r, main, ox, oy)
    ohne = Raum()
    ohne.wege, ohne.pfeile, ohne.schnitte = r.wege, r.pfeile, r.schnitte
    ohne.marken = [(n, p, 0, 0) for n, p, _, _ in r.marken]
    ueberzeichnen(d, ohne, plan, px, py, 0.62)

    # Kopf
    d.text((110, 70), f"{q['nr']}  {q['titel']}", INK, schrift(104, "SemiBold"))
    d.text((114, 200), q["unter"], LEISE, schrift(47))
    t = q["art"].upper()
    f = schrift(42, "SemiBold")
    w = d.textlength(t, font=f)
    d.rounded_rectangle((3400 - w - 60, 86, 3400, 162), 38, ROT)
    d.text((3400 - w - 30, 124), t, (255, 255, 255), f, anchor="lm")
    d.text((3400, 214), q["ort"], LEISE, schrift(38), anchor="rm")

    # Rechte Spalte
    x, y, breit = 2430, 330, 970
    y = absatz(d, x, y, q["ziel"], schrift(39, "SemiBold"), breit) + 34
    d.text((x, y), "Hindernisse", INK, schrift(54, "SemiBold"))
    y += 84
    for n, (kopf, text) in enumerate(q["hindernisse"], 1):
        d.polygon([(x + 26, y - 4), (x + 54, y + 24), (x + 26, y + 52), (x - 2, y + 24)], ROT)
        d.text((x + 26, y + 24), str(n), (255, 255, 255), schrift(32, "Bold"), anchor="mm")
        d.text((x + 76, y), kopf, INK, schrift(40, "SemiBold"))
        y = absatz(d, x + 76, y + 52, text, schrift(35), breit - 76, LEISE) + 24
    y += 6
    d.text((x, y), "Das ändert sich dadurch", INK, schrift(46, "SemiBold"))
    y = absatz(d, x, y + 66, q["folge"], schrift(35), breit, LEISE) + 26
    d.text((x, y), "Dafür noch zu bauen", INK, schrift(46, "SemiBold"))
    y = absatz(d, x, y + 66, q["bauen"], schrift(35), breit, LEISE) + 26
    if q.get("spur"):
        d.text((x, y), "Spur, Platzhalter", INK, schrift(46, "SemiBold"))
        y = absatz(d, x, y + 66, q["spur"], schrift(35), breit, LEISE)
    if y > 1740:
        print("   ", name, "rechte Spalte zu lang um", int(y - 1740))

    # Unten: Grundriss und Wege
    d.line((90, 1770, 3418, 1770), (190, 199, 203), 4)
    d.text((110, 1796), "Grundriss", INK, schrift(46, "SemiBold"))
    n = len(q["wege"])
    x0 = px + plan.b + 70
    bk = (3418 - x0 - 40 * (n - 1)) / n
    for k, (b, kopf, wer, schwer, text, preis) in enumerate(q["wege"]):
        x = x0 + k * (bk + 40)
        d.ellipse((x, 1800, x + 66, 1866), WEG[b])
        d.text((x + 33, 1834), b, (255, 255, 255), schrift(44, "Bold"), anchor="mm")
        zeilen = umbruch(d, kopf, schrift(42, "SemiBold"), bk - 84)
        for i, z in enumerate(zeilen[:2]):
            d.text((x + 84, 1808 + i * 48 - (0 if len(zeilen) > 1 else -8)), z, INK, schrift(42, "SemiBold"))
        y = 1808 + max(1, len(zeilen)) * 48 + 24
        for i in range(5):
            d.ellipse((x + i * 32, y, x + i * 32 + 22, y + 22), WEG[b] if i < schwer else None, WEG[b], 3)
        d.text((x + 176, y + 11), ", ".join(FIG[c] for c in wer), LEISE, schrift(32), anchor="lm")
        y = absatz(d, x, y + 46, text, schrift(34), bk) + 14
        y = absatz(d, x, y, "Preis: " + preis, schrift(34, "SemiBold"), bk)
        if y > 2420:
            print("   ", name, b, "Karte zu lang um", int(y - 2420))
    m = plan.ppm   # Massstab
    X, Y = px, min(2436, py + plan.h + 34)
    for i in range(5):
        d.rectangle((X + i * m, Y, X + (i + 1) * m, Y + 10), INK if i % 2 == 0 else (255, 255, 255), INK, 2)
    d.text((X + 5 * m + 14, Y + 5), "5 m", LEISE, schrift(28), anchor="lm")
    os.makedirs("docs/story/raeume", exist_ok=True)
    img.save(f"docs/story/raeume/{name}.jpg", quality=90, dpi=(212, 212))
    return img


KETTE = [  # von, nach, was sich aendert
    (1, 2, "Weg"), (2, 3, "Verbrennen die Kabel, steht der Kran"), (3, 4, "Weg nach vorn"), (4, 5, "Weg"), (5, 6, "Licht weckt die Automatik"),
    (6, 7, "Weg zum Turm"), (7, 8, "Weg über die Brücke"), (1, 7, "Heiles Kabel bringt Strom"), (4, 8, "Loch zum All: Weg außen herum")]


def uebersicht(RAEUME):
    """Alle Raeume verkleinert, dazu was die Loesung des einen am anderen aendert."""
    B, H = 3508, 2480
    img = Image.new("RGB", (B, H), PAPIER)
    d = ImageDraw.Draw(img)
    d.text((110, 70), "Acht Räume, acht Arten von Hindernis", INK, schrift(104, "SemiBold"))
    d.text((114, 200), "Neue Rätselräume für den Storymodus. Jeder hat drei oder vier Wege, und jede Lösung verändert, was danach kommt.", LEISE, schrift(47))
    nach = {q["nr"]: (n, q) for n, q in RAEUME.items()}
    bw, bh, lx, ly = 900, 536, 320, 372
    reihe = [("Heck", (1, 2, 3)), ("Bug", (4, 5, 6)), ("Turm", (7, 8))]
    ort = {}
    for z, (t, nrs) in enumerate(reihe):
        y = ly + z * 690
        d.text((114, y + 20), t, INK, schrift(56, "SemiBold"))
        for s, nr in enumerate(nrs):
            n, q = nach[nr]
            x = lx + s * (bw + 180)
            ort[nr] = (x, y)
            v = Image.open(f"docs/story/raeume/{n}.jpg").crop((70, 330, 2370, 1700)).resize((bw, bh), Image.LANCZOS)
            img.paste(v, (x, y))
            d.text((x, y + bh + 6), f"{nr}  {q['titel']}", INK, schrift(44, "SemiBold"))
            f = schrift(30, "SemiBold")
            w = d.textlength(q["art"].upper(), font=f)
            d.rounded_rectangle((x + bw - w - 40, y + bh + 8, x + bw, y + bh + 58), 25, ROT)
            d.text((x + bw - w - 20, y + bh + 33), q["art"].upper(), (255, 255, 255), f, anchor="lm")

    def bogen(pts, text, tx, ty, breit, farbe):
        for w, c in ((15, PAPIER), (7, farbe)):
            d.line(pts, c, w, joint="curve")
        spitze(d, pts[-2], pts[-1], farbe, 30)
        if text:
            f = schrift(31, "SemiBold")
            for i, z in enumerate(umbruch(d, text, f, breit)):
                d.text((tx, ty + i * 38), z, farbe, f, anchor="mm", stroke_width=6, stroke_fill=PAPIER)
    M = lambda nr: (ort[nr][0], ort[nr][1] + bh / 2)
    WEGFARBE, FOLGE = (120, 134, 142), (0, 121, 107)
    for a, b, t in KETTE:
        (x0, y0), (x1, y1) = M(a), M(b)
        folge = not t.startswith("Weg")
        c = FOLGE if folge else WEGFARBE
        if y0 == y1:
            bogen([(x0 + bw + 8, y0), (x1 - 16, y0)], t if t != "Weg" else "", x0 + bw + 88, y0 - 34 - 38 * (len(umbruch(d, t, schrift(31, "SemiBold"), 172)) - 1) if folge or t != "Weg" else 0, 172, c)
        elif (a, b) in ((3, 4), (6, 7)):
            my = y0 + bh / 2 + 108
            bogen([(x0 + bw / 2, y0 + bh / 2 + 62), (x0 + bw / 2, my), (x1 + bw / 2, my), (x1 + bw / 2, y1 - bh / 2 - 14)], t, (x0 + x1 + bw) / 2, my, 600, c)
        elif (a, b) == (1, 7):
            bogen([(x0 - 6, y0 + 60), (x0 - 60, y0 + 60), (x0 - 60, y1), (x1 - 16, y1)], "", 0, 0, 0, c)
            for i, z in enumerate(("Heiles", "Kabel", "bringt", "Strom")):
                d.text((x0 - 105, y1 - 640 + i * 38), z, c, schrift(31, "SemiBold"), anchor="rm")
        else:
            gx, hy = x1 - 40, y1 - 170
            bogen([(x0 + bw + 8, y0 + 170), (gx, y0 + 170), (gx, hy), (x1 + 60, hy)], "", 0, 0, 0, c)
            d.text((x1 + 12, y1 - bh / 2 + 22), t, c, schrift(31, "SemiBold"), anchor="lm", stroke_width=6, stroke_fill=PAPIER)
    # Kasten: wer kommt wo durch
    x, y = lx + 2 * (bw + 180), ly + 2 * 690
    d.text((x, y), "Wer hat es leicht?", INK, schrift(50, "SemiBold"))
    y += 78
    for i, c in enumerate("MPK"):
        d.text((x + 470 + i * 160, y + 14), FIG[c], LEISE, schrift(32), anchor="mm")
    y += 44
    for nr in range(1, 9):
        q = nach[nr][1]
        d.text((x, y + 18), f"{nr}  {q['titel']}", INK, schrift(30), anchor="lm")
        for i, c in enumerate("MPK"):
            k = [w for w in q["wege"] if c in w[2]]
            leicht = min(w[3] for w in k)
            cx = x + 470 + i * 160
            for j in range(5):
                d.ellipse((cx - 66 + j * 27, y + 9, cx - 48 + j * 27, y + 27), INK if j < leicht else None, INK, 2)
        y += 47
    absatz(d, x, y + 16, "Punkte: Schwierigkeit des leichtesten Wegs.\nGrün: Eine Lösung verändert einen anderen Raum. Grau: der Weg.", schrift(30), bw, LEISE)
    img.save("docs/story/raeume/0_uebersicht.jpg", quality=90, dpi=(212, 212))


def main():
    sys.path.insert(0, "tools")
    from raeume_story import RAEUME
    a = sys.argv[1:]
    nur = a[:1] == ["setzen"]
    namen = (a[1:] if nur else a) or list(RAEUME)
    sicht = {n: (Sicht(n, SCHRAEG, RAEUME[n]["box"], 2300, 1370), Sicht(n + "_plan", OBEN, RAEUME[n].get("planbox", RAEUME[n]["box"]), 1000, 480)) for n in namen}
    if not nur:
        os.makedirs(".tmp/zeichnung", exist_ok=True)
        json.dump({"raeume": {n: {"teile": RAEUME[n]["raum"].teile, "ansichten": [s.auftrag() for s in sicht[n]]} for n in namen}}, open(".tmp/zeichnung/raeume_in.json", "w", encoding="utf8"))
        godot = os.path.expandvars(r"%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64_console.exe")
        p = subprocess.run([godot, "--path", ".", "--resolution", "320x200", "-s", "tools/raumriss.gd", "--", ".tmp/zeichnung/raeume_in.json"], capture_output=True, text=True, encoding="utf8", errors="replace")
        print("\n".join(z for z in (p.stdout + p.stderr).splitlines() if "ERROR" in z or "error" in z.lower() or " x " in z)[:3000])
    alt, sys.argv = sys.argv, ["zeichnung.py", "raeume"]
    import zeichnung as Z
    sys.argv = alt
    for n in namen:
        blatt(n, RAEUME[n], Z, sicht[n])
        print(n, "gesetzt")
    fertig = [f"docs/story/raeume/{n}.jpg" for n in RAEUME]
    if all(os.path.exists(f) for f in fertig):
        uebersicht(RAEUME)
        b = [Image.open(f) for f in ["docs/story/raeume/0_uebersicht.jpg", *fertig]]
        b[0].save("docs/story/raeume/raetselraeume.pdf", save_all=True, append_images=b[1:], resolution=212, quality=85)


if __name__ == "__main__":
    main()

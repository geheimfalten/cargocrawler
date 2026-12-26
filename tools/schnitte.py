"""Schnittzeichnungen des Raetselschiffs: was zwischen und um die acht Raeume liegt.
  python tools/schnitte.py          zeichnet und setzt docs/story/schnitte/1_laengsschnitt.jpg bis 5_leitungen.jpg und schnitte.pdf
  python tools/schnitte.py setzen   setzt nur die Blaetter neu
Lage und Huelle kommen aus tools/plan_raetsel_huelle.py, die Einrichtung aus tools/raeume_story.py. Alles in Metern, massstaeblich."""
import json
import math
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, "tools")
import plan_raetsel_huelle as H
import schiffbau as S
from raumriss import FARBE, G, INK, LEISE, MASS, PAPIER, ROT, WEG, Raum, absatz, glatt, linie, schrift, spitze
from raeume_story import RAEUME

ZIEL = "docs/story/schnitte/"
B, HOCH = 4960, 3508
HAUT, ZWISCHEN, STAHL = (93, 116, 128), (217, 223, 222), (93, 117, 128)
STROM, SPRIT, WASSER, DATEN = (217, 169, 46), (192, 58, 48), (47, 127, 181), (95, 107, 116)
GEHEN, KRIECHEN, AUSSEN = (0, 137, 123), (194, 24, 91), (57, 73, 171)
RAUMFARBE = {"vorraum": "innen", "schacht": "warm", "maschine": "innen", "pumpen": "innen", "lade": "lade", "hals": "innen", "kranken": "klinik", "kuehl": "kalt",
             "automatik": "warm", "leit": "warm", "steig": "innen", "schleuse": "innen", "bruecke": "innen"}
NUMMER = {"schacht": "1", "maschine": "1", "pumpen": "2", "lade": "3", "kranken": "4", "kuehl": "5", "automatik": "6", "leit": "6", "schleuse": "7", "bruecke": "7"}
WAENDE = {FARBE[f] for f in FARBE if f.rstrip("2") in ("innen", "warm", "kalt", "lade", "klinik", "huelle")}


# --- Szene ------------------------------------------------------------------------------------------------
def dreh_euler(b):
    """Matrix zurueck in Grad fuer Godot (Reihenfolge YXZ)."""
    rx = math.asin(max(-1, min(1, -b[1, 2])))
    return [math.degrees(rx), math.degrees(math.atan2(b[0, 2], b[2, 2])), math.degrees(math.atan2(b[1, 0], b[1, 1]))]


def versetzt(q, r):
    """Teil eines Risses an seinen Platz im Schiff. Raum 7 und 8 werden gespiegelt gestellt, die Modelle selbst bleiben unverspiegelt."""
    s0, x0, y0, z = H.LAGE[r]
    q = json.loads(json.dumps(q))
    um = lambda p: [p[0] + x0, p[1] + y0, (p[2] * z - s0)]
    if "p" in q:
        q["p"] = um(q["p"])
    if "pts" in q:
        q["pts"] = [um(p) for p in q["pts"]]
    if z < 0 and q["t"] in "mf":
        rx, ry, rz = q["r"]
        q["r"] = dreh_euler(np.diag([1, 1, -1]) @ S.dreh(rx, ry, rz) @ np.diag([-1, 1, 1]))
    return q


def szene():
    teile = []
    for n, q in RAEUME.items():
        r = str(q["nr"])
        for t in q["raum"].teile:
            if t["t"] == "b" and (t.get("schnitt") or t["f"] in WAENDE or t["f"] == FARBE["stahl"] and r in "1246"):
                continue   # Waende und Spanten kommen aus dem Bauplan
            teile.append(versetzt(t, r))
    z = zwischen()
    return teile + z.teile


def da(id):
    return id in MASS


def zwischen():
    """Ausstattung zwischen den Raeumen. Ort hier gleich im Schiffsmass: u = s, w = x, h = y."""
    r = Raum()

    def m(id, s, x, y, ry=0, rx=0, rz=0, gross=1.0):
        if da(id):
            r.m(id, s, x, y, ry, rx, rz, gross)
    kx, ky = H.KRIECH
    for sek, von in (("rumpf", 0), ("bug", H.NAHT)):
        for a in S.SEK[sek]["spanten"][1:-1]:
            m("rr_spantrahmen", von + a, kx, ky + 0.1, 0, gross=0.8)
    for s in np.arange(23.5, 50, 2.0):
        m("rr_kriechrost", s, kx, ky - 0.62)
    for s in np.arange(58.0, 92, 2.0):
        m("rr_kriechrost", s, kx, ky - 0.62)
    for s in np.arange(9.0, 92, 2.0):
        m("rr_kabelrinne", s, H.STAMM[0], H.STAMM[1] - 0.12)
    for s in (52.6, 54.8):
        m("rr_handlauf", s, -1.13, -0.1, -90)
        m("rr_handlauf", s, 1.13, -0.1, 90)
    for y in (2.3, 3.1, 3.9, 4.7, 5.4):
        m("rr_haltebuegel", 95.73, 0, y, 0)
        m("rr_haltebuegel", 94.67, 0, y, 180)
    m("rr_huellplatte", 5.4, 0.3, -0.6, 30, 40, 0)
    m("rr_schraubenglas", 54.4, -0.9, 0.2, 0, 0, 20)
    m("rr_schacht_mund", 6.75, 0, 0, 0)
    for s, x, y, k in ((6.42, 0, 0.98, 1), (22.8, 0, 0.55, 2), (35.4, 0, 0.75, 3), (57.1, 0, 0.62, 4), (70.2, 0.4, 0.62, 5), (84.3, 0, 0.75, 6), (95.2, 0, 1.4, 7)):
        m(f"rr_raum_{k}", s, x, y, 0)
    m("rr_ausleger_fuss", 81.8, 0, 7.2, 180)
    # neue Teile in den Raeumen: an(id, Raum, u, w, h, ry)
    for id, k, u, w, h, ry in (("rr_bruchkranz", "4", 6.8, 0.1, 2.1, -90), ("rr_opleuchte", "4", 2.4, 2.4, 2.95, 0), ("rr_infusion", "4", 3.4, 1.0, 0.95, 0), ("rr_medischrank", "4", 10.9, 0.3, 1.0, -90),
                               ("rr_kuehlaggregat", "5", 9.0, 0.4, 2.7, -90), ("rr_regelkarte", "6", 4.0, 0.05, 1.7, -90), ("rr_kernfach", "3", 1.4, 0.3, 1.5, -90),
                               ("rr_feuerschild", "2", 0.9, 0.05, 2.2, -90), ("rr_schwereschild", "3", 11.4, 0.05, 2.9, -90), ("rr_akkuwarnung", "7", 1.9, 0.05, 2.5, -90), ("rr_sparschild", "7", 6.8, 0.05, 2.8, -90)):
        s, x, y = H.ort(k, u, w, h)[2], *H.ort(k, u, w, h)[:2]
        m(id, s, x, y, ry)
    # aussen: Sicherungsseile vom Bruchloch ueber den Ruecken zum Ausleger
    for a, b in zip(AUSSENWEG, AUSSENWEG[1:]):
        r.rohr([(a[2], a[0], a[1]), (b[2], b[0], b[1])], 0.03, "#c9cfd2")
    return r


AUSSENWEG = [(-5.9, 0.6, 64.1), (-6.25, 2.6, 65.0), (-4.6, 4.55, 66.2), (-1.6, 4.6, 68.0), (0.0, 5.9, 70.0)]


def grund(sicht, lo, hi):
    """Raumflaechen hinter der Schnittebene als duenne Platten."""
    r = Raum()
    for n, (a, b) in S.RAUM.items():
        f = RAUMFARBE[n]
        u, w, h = (a[2], b[2]), (a[0], b[0]), (a[1], b[1])
        if sicht == "laengs":
            r.b(u, (w[0] - 0.06, w[0]), h, f, feld=1.2)
            r.b(u, w, (h[0] - 0.05, h[0]), f + "2")
        elif sicht == "oben":
            if lo < a[1] + 0.5 < hi:
                r.b(u, w, (h[0] - 0.06, h[0]), f + "2", feld=1.2)
        elif a[2] < hi and b[2] > lo:
            l = [(q[0], q[3], q[1], q[4]) for q in S.P["tueren"] if q[2] - 0.05 <= b[2] <= q[5] + 0.05]
            r.flaeche("u", b[2], w, h, f, l, 0.06, 1, 1.2)
            r.b((max(lo, u[0]), u[1]), w, (h[0] - 0.05, h[0]), f + "2")
            r.b((max(lo, u[0]), u[1]), (w[0] - 0.05, w[0]), h, f)
            r.b((max(lo, u[0]), u[1]), (w[1], w[1] + 0.05), h, f)
    return r.teile


def mitte(t):
    return np.mean([t["pts"][0], t["pts"][-1]], 0) if "pts" in t else np.array(t["p"], float)


class Schnitt:
    """Ein Bildausschnitt in Schiffsmass. laengs: Blick nach Backbord, oben: von oben, quer: vom Heck nach vorn."""
    ACHSEN = {"laengs": ((0, 0, -1), (0, 1, 0), (1, 0, 0)), "oben": ((0, 0, -1), (-1, 0, 0), (0, 1, 0)), "quer": ((1, 0, 0), (0, 1, 0), (0, 0, 1))}

    def __init__(s, name, sicht, u, v, ppm, ebene, tief=99.0):
        s.name, s.sicht, s.u, s.v, s.ppm, s.ebene, s.tief = name, sicht, u, v, ppm, ebene, tief
        s.b, s.h = int((u[1] - u[0]) * ppm / 2) * 2, int((v[1] - v[0]) * ppm / 2) * 2

    def __call__(s, p):
        """(x, y, s) im Bild."""
        x, y, l = p
        a, b = {"laengs": (l, y), "oben": (l, -x), "quer": (x, y)}[s.sicht]
        return (a - s.u[0]) * s.ppm, (s.v[1] - b) * s.ppm

    def auftrag(s):
        r, o, z = s.ACHSEN[s.sicht]
        a, b = (s.u[0] + s.u[1]) / 2, (s.v[0] + s.v[1]) / 2
        ziel = {"laengs": (0, b, -a), "oben": (-b, 0, -a), "quer": (a, b, -s.ebene)}[s.sicht]
        return {"name": s.name, "rechts": r, "oben": o, "zurueck": z, "ziel": ziel, "ppm": s.ppm, "b": s.b, "h": s.h}

    def teile(s, alle):
        out = []
        for t in alle:
            x, y, z = mitte(t)
            g = MASS[t["id"]][1] if t["t"] == "m" else [0, 0, 0]
            klein = max(g) * t.get("s", 1) < 2.5
            if s.sicht == "laengs":
                gut = x < s.ebene + (0.25 if klein else 0.9)
            elif s.sicht == "oben":
                gut = s.ebene - s.tief < y < s.ebene
            else:
                gut = s.ebene - (0.0 if klein else 0.5) < -z < s.ebene + s.tief
            if gut:
                out.append(t)
        lo, hi = (s.ebene - s.tief, s.ebene) if s.sicht == "oben" else (s.ebene, s.ebene + s.tief)
        return out + grund(s.sicht, lo, hi)


SCHNITTE = {}


def neu(*a, **k):
    q = Schnitt(*a, **k)
    SCHNITTE[q.name] = q
    return q


# --- Zeichnen ----------------------------------------------------------------------------------------------
def rand(sek, s):
    """Umriss des Rumpfteils an dieser Stelle in Schiffsmass: halbe Breite, halbe Hoehe, Fase, Mitte."""
    d = S.SEK[sek]
    o = -d["_o"][2]
    if not d["form"][0][0] <= s - o <= d["form"][-1][0]:
        return None
    w, h, c, y = S.form(d, s - o)
    return w, h, c, y + d["_o"][1]


def innenflaeche(d, q, ox, oy):
    """Rumpf: Haut, heller Zwischenraum, Spanten."""
    P = lambda p: tuple(np.array(q(p)) + (ox, oy))
    for n in ("rumpf", "bug", "turm"):
        sek = S.SEK[n]
        o, y0 = -sek["_o"][2], sek["_o"][1]
        if q.sicht == "quer":
            r = rand(n, q.ebene)
            if not r:
                continue
            w, h, c, y = r
            eck = lambda t: [(sx * a, y + sy * b, 0) for sx, sy, a, b in ((1, 1, w - t, h - c), (1, 1, w - c, h - t), (-1, 1, w - c, h - t), (-1, 1, w - t, h - c), (-1, -1, w - t, h - c), (-1, -1, w - c, h - t), (1, -1, w - c, h - t), (1, -1, w - t, h - c))]
            d.polygon([P(p) for p in eck(0)], INK)
            d.polygon([P(p) for p in eck(0.14)], (188, 198, 199))
            d.polygon([P(p) for p in eck(0.54)], ZWISCHEN)
            continue
        i = 1 if q.sicht == "laengs" else 0
        if q.sicht == "oben" and not y0 - 5 < q.ebene < y0 + 5:
            continue
        pt = lambda f, v: P((0, y0 + f[4] + v, o + f[0])) if i else P((v, 0, o + f[0]))
        for t, farbe in ((0, INK), (0.14, ZWISCHEN)):
            d.polygon([pt(f, f[1 + i] - t) for f in sek["form"]] + [pt(f, -f[1 + i] + t) for f in reversed(sek["form"])], farbe)
        for f, e in ((sek["form"][0], "hinten"), (sek["form"][-1], "vorn")):
            if (n, e) not in (("rumpf", "vorn"), ("bug", "hinten")):
                d.line((*pt(f, f[1 + i]), *pt(f, -f[1 + i])), INK, int(0.14 * q.ppm))
        for a in sek["spanten"]:
            f = [a, *S.form(sek, a)]
            for z in (1, -1):
                l = sorted([P((0, y0 + f[4] + z * (f[2] - t), o + a)) if i else P((z * (f[1] - t), 0, o + a)) for t in (0.14, 0.54)], key=lambda e: e[1])
                k = q.ppm * 0.05
                d.rectangle((l[0][0] - k, l[0][1], l[1][0] + k, l[1][1]), STAHL)
                e = l[1] if z > 0 else l[0]
                d.rectangle((e[0] - 3 * k, min(e[1], e[1] - z * k), e[0] + 3 * k, max(e[1], e[1] - z * k)), INK)


def geschnitten(d, q, ox, oy):
    """Schwarze Schnittkanten der Raumkaesten, Tueren offen."""
    P = lambda p: tuple(np.array(q(p)) + (ox, oy))
    if q.sicht != "oben":
        for e in S.P["balken"]:
            if q.sicht == "laengs" and e["a"][0] < 0 or q.sicht == "quer" and q.ebene - 0.5 < e["a"][2] < q.ebene + q.tief:
                (x0, y0), (x1, y1) = P(e["a"]), P(e["b"])
                d.rectangle((x0 - 0.15 * q.ppm, min(y0, y1), x0 + 0.15 * q.ppm, max(y0, y1)), (214, 124, 46), INK, 4)

    def kiste(a, b, farbe):
        (x0, y0), (x1, y1) = P(a), P(b)
        d.rectangle((min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)), farbe)
    achse = {"laengs": 0, "oben": 1, "quer": 2}[q.sicht]
    for t in (S.P["kaesten"], ):
        pass
    for n, (a, b) in S.RAUM.items():
        if q.sicht == "quer" and not a[2] - 0.2 < q.ebene < b[2] + 0.2 or q.sicht == "oben" and not a[1] - 0.3 < q.ebene < b[1] + 6 or q.sicht == "oben" and q.tief < q.ebene - a[1]:
            continue
        w = 0.12 if n == "steig" else 0.2
        ecken = [[a[i] - (w if i != achse else 0) for i in range(3)], [b[i] + (w if i != achse else 0) for i in range(3)]]
        i, j = [k for k in range(3) if k != achse]
        for k in (i, j):
            for seite in (0, 1):
                lo, hi = list(ecken[0]), list(ecken[1])
                if seite:
                    lo[k] = b[k]
                else:
                    hi[k] = a[k]
                kiste(lo, hi, INK)
    for t in S.P["tueren"]:
        a, b = t[:3], t[3:]
        if q.sicht == "quer" and not a[2] <= q.ebene <= b[2] or q.sicht == "oben" and (q.tief < q.ebene - a[1] or a[1] > q.ebene):
            continue
        if q.sicht == "oben" and b[2] - a[2] > 1.1 and a[1] < 3 and b[1] - a[1] < 0.5:
            continue
        a, b = list(a), list(b)
        lang = 2 if a[1] < 1.4 or a[1] > 5.95 else 1
        a2, b2 = list(a), list(b)
        quer = [k for k in range(3) if k not in (achse, lang)]
        if b[lang] - a[lang] > 0.6 and quer:
            k = quer[0]
            a2[k] -= 0.16; b2[k] += 0.16
            kiste(a2, b2, INK)
        a[lang] -= 0.21; b[lang] += 0.21
        kiste(a, b, (232, 236, 234))
    for e in S.P["oeffnungen"]:
        a, b = e[1:4], e[4:7]
        if q.sicht == "oben" and a[1] < q.ebene < b[1] + 6 and q.tief > q.ebene - a[1] or q.sicht == "quer" and a[2] < q.ebene < b[2]:
            a, b = list(a), list(b)
            a[0], b[0] = (a[0] - 0.3, b[0] + 1.15) if a[0] > 0 else (a[0] - 1.15, b[0] + 0.3)
            if e[0] == "luke_ausleger":
                a, b = [e[1], e[2], 82.2], [e[4], e[5], 83.5]
            kiste(a, b, (232, 236, 234))
        elif q.sicht == "laengs" and e[0] == "luke_ausleger":
            kiste([0, a[1], 82.2], [0, b[1], 83.5], (232, 236, 234))


def bild(Z, blatt, q, bx, by):
    """Ein eigenes Bild je Schnitt, damit nichts ueber den Ausschnitt hinausragt."""
    img, ox, oy = Image.new("RGB", (q.b, q.h), PAPIER), 0, 0
    d = ImageDraw.Draw(img)
    innenflaeche(d, q, ox, oy)
    geschnitten(d, q, ox, oy)
    kachel, fertig = f".tmp/zeichnung/{q.name}_0_0_0.bin", f".tmp/zeichnung/{q.name}_fertig.npy"
    if not os.path.exists(fertig) or os.path.getmtime(fertig) < os.path.getmtime(kachel):
        np.save(fertig, (np.clip(Z.view(q.name), 0, 1) * 255).astype(np.uint8))
    v = np.load(fertig) / 255.0
    rgb = Image.fromarray((np.clip(v[:, :, :3], 0, 1) * 255 + 0.5).astype(np.uint8))
    img.paste(rgb, (ox, oy), Image.fromarray((np.clip(v[:, :, 3], 0, 1) * 255).astype(np.uint8)))
    blatt.paste(img, (bx, by))


class Stift:
    def __init__(s, img, q, ox, oy, mass=1.0):
        s.d, s.q, s.o, s.k = ImageDraw.Draw(img), q, np.array((ox, oy)), mass

    def p(s, p):
        return tuple(np.array(s.q(p)) + s.o)

    def weg(s, pts, f, dick=11, strich=0, pfeil=True):
        q = [s.p(p) for p in glatt([tuple(p) for p in pts])[0]]
        linie(s.d, q, (255, 255, 255), int((dick + 8) * s.k))
        linie(s.d, q, f, int(dick * s.k), strich * s.k)
        if pfeil:
            spitze(s.d, q[-4] if len(q) > 4 else q[-2], q[-1], f, 34 * s.k)

    def rohr(s, pts, f, dick=9):
        q = [s.p(p) for p in pts]
        linie(s.d, q, INK, int((dick + 5) * s.k))
        linie(s.d, q, f, int(dick * s.k))

    def schild(s, p, dx, dy, t, unter="", f=INK, breit=620):
        x, y = s.p(p)
        X, Y = x + dx * s.k, y + dy * s.k
        s.d.line((x, y, X, Y), (255, 255, 255), int(9 * s.k)); s.d.line((x, y, X, Y), f, int(4 * s.k))
        s.d.ellipse((x - 8 * s.k, y - 8 * s.k, x + 8 * s.k, y + 8 * s.k), f, (255, 255, 255), 2)
        a = "l" if dx >= 0 else "r"
        X += 10 * s.k * (1 if dx >= 0 else -1)
        f1, f2 = schrift(int(39 * s.k), "SemiBold"), schrift(int(33 * s.k))
        zeilen = []
        if unter:
            from raumriss import umbruch
            zeilen = umbruch(s.d, unter, f2, breit * s.k)
        hoch = 46 * s.k + 40 * s.k * len(zeilen)
        Y = Y - 24 * s.k if dy > 0 else Y - hoch + 24 * s.k
        s.d.text((X, Y), t, f, f1, anchor=a + "a", stroke_width=int(5 * s.k), stroke_fill=PAPIER)
        for i, z in enumerate(zeilen):
            s.d.text((X, Y + (46 + 40 * i) * s.k), z, LEISE, f2, anchor=a + "a", stroke_width=int(5 * s.k), stroke_fill=PAPIER)

    def nummer(s, p, t, f=ROT, r=40):
        x, y = s.p(p)
        r *= s.k
        s.d.ellipse((x - r, y - r, x + r, y + r), f, (255, 255, 255), int(5 * s.k))
        s.d.text((x, y + 1), t, (255, 255, 255), schrift(int(r * 1.15), "Bold"), anchor="mm")

    def mass(s, a, b, t, ab=(0, 0)):
        """Masslinie von a nach b, um ab Pixel versetzt."""
        A, C = np.array(s.p(a)) + np.array(ab) * s.k, np.array(s.p(b)) + np.array(ab) * s.k
        s.d.line((*A, *C), (255, 255, 255), int(9 * s.k)); s.d.line((*A, *C), INK, int(3 * s.k))
        n = (C - A) / (np.linalg.norm(C - A) + 1e-6)
        n = np.array((-n[1], n[0])) * 15 * s.k
        for e in (A, C):
            s.d.line((*(e - n), *(e + n)), INK, int(4 * s.k))
        m = (A + C) / 2
        s.d.text((m[0], m[1]), t, INK, schrift(int(33 * s.k), "SemiBold"), anchor="mm", stroke_width=int(8 * s.k), stroke_fill=PAPIER)


def kopf(titel, unter):
    img = Image.new("RGB", (B, HOCH), PAPIER)
    d = ImageDraw.Draw(img)
    d.text((120, 78), titel, INK, schrift(118, "SemiBold"))
    d.text((124, 226), unter, LEISE, schrift(54))
    return img, d


def massstab(d, x, y, ppm, m=5):
    for i in range(m):
        d.rectangle((x + i * ppm, y, x + (i + 1) * ppm, y + 14), INK if i % 2 == 0 else (255, 255, 255), INK, 2)
    d.text((x + m * ppm + 18, y + 7), f"{m} m", INK, schrift(36), anchor="lm")


def legende(d, x, y, eintraege, strich=None):
    for f, t in eintraege:
        d.line((x, y, x + 90, y), f, 13)
        d.text((x + 110, y), t, INK, schrift(38), anchor="lm")
        x += 170 + d.textlength(t, font=schrift(38))


# --- Blaetter ----------------------------------------------------------------------------------------------
def ansichten():
    k = 87.0
    neu("l_heck", "laengs", (-0.6, 54.2), (-5.6, 5.6), k, 0.0)
    neu("l_bug", "laengs", (52.6, 101.0), (-5.0, 11.4), k, 0.0)
    neu("o_heck", "oben", (-0.6, 54.2), (-6.5, 6.5), 70.0, 2.4, 5.0)
    neu("o_bug", "oben", (52.6, 101.0), (-6.9, 6.5), 70.0, 2.4, 5.0)
    neu("o_turm", "oben", (64.0, 99.0), (-5.2, 5.2), 70.0, 11.0, 6.0)
    for n, s, t in (("q_luefter", 11.2, 3.2), ("q_pumpen", 27.4, 4.5), ("q_fracht", 42.0, 6.0), ("q_stein", 62.6, 5.0), ("q_ausleger", 72.4, 5.0), ("q_steig", 95.2, 1.5)):
        neu(n, "quer", (-7.0, 7.0), (-5.6, 5.6) if n in ("q_luefter", "q_pumpen", "q_fracht") else (-4.9, 10.9), 100.0, s, t)
    neu("d_mund", "laengs", (3.0, 16.0), (-2.6, 2.6), 118.0, 0.0)
    neu("d_hals", "laengs", (49.6, 59.4), (-2.6, 2.6), 156.0, 0.0)
    neu("d_kriech", "oben", (56.0, 70.4), (-6.3, 0.2), 106.0, 0.4, 3.0)
    neu("d_steig", "laengs", (91.4, 98.0), (-2.2, 10.0), 118.0, 0.0)
    neu("d_wand", "laengs", (81.6, 91.0), (5.2, 9.8), 145.0, 0.0)
    neu("d_aussen", "quer", (-8.4, 2.4), (-2.4, 8.8), 118.0, 63.4, 8.0)


exec(open("tools/schnitte_blaetter.py", encoding="utf8").read())


def main():
    H.huelle()
    ansichten()
    nur = sys.argv[1:2] == ["setzen"]
    os.makedirs(ZIEL, exist_ok=True)
    os.makedirs(".tmp/zeichnung", exist_ok=True)
    if not nur:
        alle = szene()
        namen = [n for n in SCHNITTE if not sys.argv[1:] or n in sys.argv[1:]]
        json.dump({"raeume": {n: {"teile": SCHNITTE[n].teile(alle), "ansichten": [SCHNITTE[n].auftrag()]} for n in namen}}, open(".tmp/zeichnung/schnitte_in.json", "w", encoding="utf8"))
        godot = os.path.expandvars(r"%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64_console.exe")
        p = subprocess.run([godot, "--path", ".", "--resolution", "320x200", "-s", "tools/raumriss.gd", "--", ".tmp/zeichnung/schnitte_in.json"], capture_output=True, text=True, encoding="utf8", errors="replace")
        print("\n".join(z for z in (p.stdout + p.stderr).splitlines() if "ERROR" in z or " x " in z)[:3000])
    alt, sys.argv = sys.argv, ["zeichnung.py", "raeume"]
    import zeichnung as Z
    sys.argv = alt
    namen = []
    for f in (blatt_laengs, blatt_grundriss, blatt_quer, blatt_anschluesse, blatt_leitungen):
        namen.append(f(Z))
        print(namen[-1], "gesetzt")
    b = [Image.open(ZIEL + n) for n in namen]
    b[0].save(ZIEL + "schnitte.pdf", save_all=True, append_images=b[1:], resolution=300, quality=85)


if __name__ == "__main__":
    main()

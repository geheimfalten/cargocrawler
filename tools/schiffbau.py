"""Baukasten fuer Schiffe nach KONZEPT_MODULE.md. Anleitung: SCHIFFBAU.md, Beispiel: tools/plan_kutter.py
Ein Schiff ist ein kurzes Skript: `from schiffbau import *`, `beginne(...)`, Raeume, Rumpf, Module, Leitungen, `fertig()`.
Masse: x Steuerbord, y oben, s Meter vom Heck nach vorn. Ein Modul steht mit Lage und Drehung im Plan, alles Weitere (Anschluesse,
Bedarf, Halterungen) kommt aus seinem Steckbrief in data/module.json. Leitungen gehen immer von Anschluss zu Anschluss."""
import heapq
import json
import math
import os
import numpy as np

ART = json.load(open("data/module.json", encoding="utf8"))
MASS = json.load(open("data/masse.json", encoding="utf8"))
BLECH = 0.14
MAX_KABEL, MAX_PUNKTE = 11.0, 48
fehler = []


def melde(t):
    fehler.append(t)
    print("  FEHLER", t)


# --- Lage ----------------------------------------------------------------------------------------------
# Intern wird wie in Godot gerechnet: (x, y, z) mit z = -s.
g = lambda p: np.array([p[0], p[1], -p[2]], float)
r3 = lambda v: [round(float(c), 4) + 0.0 for c in v]
plan = lambda v: [round(float(v[0]), 4) + 0.0, round(float(v[1]), 4) + 0.0, round(float(-v[2]), 4) + 0.0]


def dreh(rx=0, ry=0, rz=0):
    a, b, c = (math.radians(w) for w in (rx, ry, rz))
    X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    Y = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]])
    Z = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])
    return Y @ X @ Z


P = {"titel": "", "mitte": 20.0, "steg": 0.4, "start": [0, 0, 0], "raeume": [], "tueren": [], "oeffnungen": [], "kaesten": [], "sektionen": [],
     "module": [], "rohre": [], "kabel": [], "licht": [], "stuetzen": [], "paneele": [], "balken": [], "durchfuehrungen": [], "geraete": [], "dinge": [], "boecke": [], "verbinder": []}
NAME = ""
UMBAU = os.environ.get("LINIE", "")   # LINIE=haushalt python tools/plan_X.py: jedes Modul in dieser Ausfuehrung, soweit es sie gibt, nach X_haushalt.json


def beginne(name, titel, start, mitte=20.0):
    """Neues Schiff. start: hier steht der Marder am Anfang (x, y, s). mitte: dieses s liegt in der Welt bei 0."""
    global NAME
    NAME = name + ("_" + UMBAU if UMBAU else "")
    P.update(titel=titel, start=list(start), mitte=mitte)


RAUM, KASTEN, FREI, SEK, MOD = {}, [], [], {}, {}


def raum(n, titel, x, y, s, stil, wand=0.2, sek="rumpf"):
    P["raeume"].append([n, titel, x[0], y[0], s[0], x[1], y[1], s[1], stil])
    kasten([x[0] - wand, y[0] - wand, s[0] - wand, x[1] + wand, y[1] + wand, s[1] + wand], sek)
    RAUM[n] = ([x[0], y[0], s[0]], [x[1], y[1], s[1]])


def kasten(b, sek):
    P["kaesten"].append([*b, sek])
    KASTEN.append((b[:3], b[3:], sek))


def tuer(x, y, s, kragen=None):
    P["tueren"].append([x[0], y[0], s[0], x[1], y[1], s[1]])
    FREI.append(([x[0], y[0], s[0]], [x[1], y[1], s[1]]))
    if kragen:
        kasten(kragen, "rumpf")


def sektion(n, ort, basis, form, spanten, felder, steg=0.4, **k):
    d = {"name": n, "zw": k.pop("zw", "zw_" + n), "sektion": True, "mitte": 0.0, "steg": steg, "feldmass": 4.2, "form": form, "spanten": spanten, "felder": felder, "basis": [r3(z) for z in basis], "ort": plan(g(ort)),
         "farben": ["a3a39a", "8d8f89", "97998f", "a89f90", "80847e"], "kaesten": [], "loecher": [], "laengs": [], "fehlt": [], "riss": [], **k}
    d["loecher"] = d["loecher"] + VORGEMERKT.pop(n, [])
    SEK[n] = d
    d["_o"], d["_b"] = g(ort), basis
    P["sektionen"].append(d)


VORGEMERKT = {}   # Loecher fuer Rumpfteile, die erst noch kommen


def lokal(n, p):
    """Punkt der Sektion (x, y, s) in Schiffsmass."""
    d = SEK[n]
    return plan(d["_o"] + d["_b"] @ g(p))


def in_sektion(n, p):
    d = SEK[n]
    return plan(d["_b"].T @ (g(p) - d["_o"]))


def form(d, s):
    f = d["form"]
    for a, b in zip(f, f[1:]):
        if s <= b[0] or b is f[-1]:
            t = min(1, max(0, (s - a[0]) / (b[0] - a[0])))
            return [a[i] + (b[i] - a[i]) * t for i in range(1, 5)]


def drin(n, p, t=0.0):
    """Liegt der Punkt im Achteck der Sektion, um t nach innen versetzt?"""
    d = SEK[n]
    x, y, s = in_sektion(n, p)
    if not d["form"][0][0] <= s <= d["form"][-1][0]:
        return False
    w, h, c, y0 = form(d, s)
    w, h, c = w - t, h - t, c - t * 0.586
    return abs(x) <= w and abs(y - y0) <= h and abs(x) + abs(y - y0) <= w + h - c


# --- Module und Leitungen ---------------------------------------------------------------------------------
def modul(n, art, p, ry=0, rx=0, rz=0, basis=None, raum="", titel=None, variante="", **k):
    """variante: eigenbau, haushalt, industrie, baureihe1 oder baureihe9, soweit es die Ausfuehrung gibt (tools/steckbriefe.py)."""
    if UMBAU in ART[art].get("varianten", {}):
        variante = variante or UMBAU
    if variante and variante not in ART[art].get("varianten", {}):
        raise SystemExit(f"{n}: {art} gibt es nicht als {variante}, vorhanden: {sorted(ART[art].get('varianten', {})) or 'nur das Standardmodell'}")
    if variante:
        k["variante"] = variante
        titel = titel or ART[art]["varianten"][variante]["titel"]
    b = dreh(rx, ry, rz) if basis is None else basis @ dreh(rx, ry, rz)
    MOD[n] = {"art": art, "o": g(p), "b": b, "raum": raum}
    a = ART[art]
    P["module"].append({"name": n, "art": art, "p": r3(p), "basis": [r3(z) for z in b], "raum": raum, "titel": titel or a["titel"], **k})
    q = {"n": n, "t": titel or a["titel"], "art": art, **({"variante": variante} if variante else {})}
    for f in ("gibt", "braucht"):
        if f in a:
            q[f] = {m: f"{n}.{x}" for m, x in a[f].items()}
    if "leitet" in a:
        q["leitet"] = {m: [f"{n}.{x}" for x in l] for m, l in a["leitet"].items()}
    for f in ("pult", "geduld", "mit", "aus"):
        if a.get(f):
            q[f] = a[f]
    if art == "verteiler":
        q["braucht"] = {"strom": f"{n}.o1"}
    q.update({f: k[f] for f in ("steuert", "mit", "licht", "leer", "voll") if f in k})   # leer: Platz ohne Modul, voll: belegte Steckfaecher
    P["geraete"].append(q)


def anschluss(q):
    n, a = q.split(".")
    m = MOD[n]
    d = ART[m["art"]]["anschluesse"][a]
    return m["o"] + m["b"] @ np.array(d["p"], float), m["b"] @ np.array(d["n"], float), d["art"]


def weg(a, b, tokens, stub):
    """Von Anschluss a nach b. tokens: "x1.5" faehrt entlang x, "yB" bis zur Hoehe des Ziels, eine Liste ist ein Punkt."""
    pa, na, ma = anschluss(a)
    pb, nb, mb = anschluss(b)
    if ma != mb:
        melde(f"{a} ({ma}) passt nicht an {b} ({mb})")
    pts = [pa, pa + na * stub]
    ziel = pb + nb * stub
    for t in tokens:
        q = pts[-1].copy()
        if isinstance(t, (list, tuple)):
            q = g(t)
        else:
            i = "xys".index(t[0])
            q[i] = ziel[i] if t[1:] == "B" else (float(t[1:]) * (-1 if i == 2 else 1))
        pts.append(q)
    if not tokens or not isinstance(tokens[-1], (list, tuple)):
        off = [i for i in (0, 2, 1) if abs(pts[-1][i] - ziel[i]) > 0.004]
        off.sort(key=lambda i: abs(nb[i]))   # zuletzt in Richtung des Anschlusses
        for i in off:
            q = pts[-1].copy()
            q[i] = ziel[i]
            pts.append(q)
    else:
        pts.append(ziel)
    pts.append(pb)
    out = [pts[0]]
    for q in pts[1:]:   # doppelte und gerade durchlaufende Punkte weglassen
        if np.linalg.norm(q - out[-1]) < 0.004:
            continue
        if len(out) > 1:
            u, w = out[-1] - out[-2], q - out[-1]
            if np.linalg.norm(np.cross(u, w)) < 1e-4 * np.linalg.norm(u) * np.linalg.norm(w):
                if u @ w < 0:
                    melde(f"{a} -> {b} laeuft bei {plan(out[-1])} zurueck")
                out[-1] = q
                continue
        out.append(q)
    return out


LEIT = []


def rohr(a, b, *tokens, r=0.05, flick=None, name=""):
    w = weg(a, b, tokens, 0.12)
    m = anschluss(a)[2]
    LEIT.append({"a": a, "b": b, "m": m, "r": r, "w": w, "kabel": False, "nr": name})
    LEIT[-1]["plan"] = {"m": m, "a": a, "b": b, "r": r, "weg": [plan(q) for q in w], **({"flick": flick} if flick is not None else {})}
    P["rohre"].append(LEIT[-1]["plan"])


def kabel(a, b, *tokens, r=0.034, flick=None, name=""):
    """Kabelbaum mit Schellen etwa jeden Meter."""
    w = weg(a, b, tokens, 0.16)
    punkte = [w[0]]
    for u, v in zip(w, w[1:]):
        n = max(1, round(np.linalg.norm(v - u) / 1.15))
        punkte += [u + (v - u) * k / n for k in range(1, n + 1)]
    l = sum(np.linalg.norm(v - u) for u, v in zip(w, w[1:]))
    if l > MAX_KABEL:
        melde(f"Kabel {a} -> {b} ist {l:.1f} m lang, erlaubt sind {MAX_KABEL}")
    LEIT.append({"a": a, "b": b, "m": "kabel", "r": r, "w": w, "kabel": True, "nr": name, "punkte": punkte})
    LEIT[-1]["plan"] = {"a": a, "b": b, "r": r, "weg": [plan(q) for q in punkte], "lang": round(l, 2), **({"flick": flick} if flick is not None else {})}
    P["kabel"].append(LEIT[-1]["plan"])


def licht(a, r, lampen, *tokens):
    """Lampen in Reihe an einem Kabel, das an einem Abgang des Verteilers beginnt."""
    pa, na, _ = anschluss(a)
    decke = RAUM[r][1][1] - 0.07
    pts = [pa, pa + na * 0.16]
    for t in tokens:
        q = pts[-1].copy()
        i = "xys".index(t[0])
        q[i] = decke if t[1:] == "D" else float(t[1:]) * (-1 if i == 2 else 1)
        pts.append(q)
    if abs(pts[-1][1] - decke) > 0.01:
        q = pts[-1].copy()
        q[1] = decke
        pts.append(q)
    erste = len(pts)
    for x, s in lampen:
        pts.append(np.array([x, decke, -s + 0.24]))
        P["dinge"].append({"id": "f_deckenlampe", "r": r, "p": [x, decke - 0.01, s], "w": 0})
    ab = sum(l.get("zahl", 1) for l in P["licht"] if l["raum"] == r)
    P["licht"].append({"a": a, "raum": r, "weg": [plan(q) for q in pts], "erste": erste, "ab": ab, "zahl": len(lampen)})
    LEIT.append({"a": a, "b": "", "m": "kabel", "r": 0.022, "w": pts, "kabel": True, "nr": "licht"})


def arbeitslampe(a, r, punkte, id="grubenlampe"):
    """Einzelne Arbeitslampe am Ende eines frei verlegten Kabels."""
    pa, na, _ = anschluss(a)
    pts = [pa, pa + na * 0.16] + [g(p) for p in punkte]
    x, y, s = punkte[-1]
    P["dinge"].append({"id": id, "r": r, "p": [x, y - 0.17, s], "w": 0, "lampe": True})
    P["licht"].append({"a": a, "raum": r, "weg": [plan(q) for q in pts], "erste": len(pts) - 1})
    LEIT.append({"a": a, "b": "", "m": "kabel", "r": 0.022, "w": pts, "kabel": True, "nr": "licht"})


def balken(a, b, w=0.1, h=0.1, sek="", farbe="", rund=False):
    P["balken"].append({"a": r3(a), "b": r3(b), "w": w, "h": h, "sek": sek, "farbe": farbe, "rund": rund})


def ding(id, r, x, y, s, w=0):
    P["dinge"].append({"id": id, "r": r, "p": [x, y, s], "w": w})


def ausstellen(art, r, x, s, variante="", ry=0, entwurf=None):
    """Modul als Ausstellungsstueck: auf einem Sockel mit Schild, nicht angeschlossen. Laesst sich ansehen, zerlegen und mitnehmen."""
    v = ART[art].get("varianten", {}).get(variante, {})
    modell = entwurf["modell"] if entwurf else v.get("modell", ART[art]["modell"])   # entwurf: Modell ohne Steckbrief, die Art zaehlt dann nicht
    c, d = MASS.get(modell, MASS[ART[art]["modell"]])
    boden = RAUM[r][0][1]
    sockel = max(0.18, min(0.9, 1.25 - d[1]))
    P.setdefault("ausstellung", []).append({"art": art, "variante": variante, "p": r3([x, boden + sockel + d[1] / 2 - c[1] + 0.01, s]), "ry": ry, "sockel": sockel, "boden": boden, "raum": r, "masse": [round(float(w), 3) for w in d], **({"entwurf": entwurf} if entwurf else {})})


def fuge(teil, ende, nachbar, kragen=False, offen=True):
    """Verbindet ein Rumpfteil an seinem Ende ("hinten" oder "vorn", nach eigenem s) mit dem Nachbarn. offen: Zwischenraeume gehen ineinander ueber."""
    P.setdefault("fugen", []).append([teil, 0 if ende == "hinten" else -1, nachbar, kragen, offen])


def flickzeug(x, y, s):
    """Vier Drahtspulen und vier Schlauchkupplungen, nebeneinander ab diesem Punkt."""
    P.setdefault("flickzeug", []).append([x, y, s])


def beute(raum, kategorie, zahl):
    """Loses im Raum. kategorie: persoenlich, elektronik, mechanik, container."""
    P.setdefault("beute", []).append([raum, kategorie, zahl])


def paneel(medium, r, mitte, aussen, laengs, tief, fehlt=False, nr=""):
    """Paneel vor einer Leitung. aussen: Richtung in den Raum, laengs: Richtung der Leitung. tief: Abstand zur Wand."""
    P["paneele"].append({"m": medium, "r": r, "p": r3(mitte), "aussen": aussen, "laengs": laengs, "tief": tief, "fehlt": fehlt, "nr": nr})


# --- Bauweisen: groessere Schritte aus denselben Teilen ------------------------------------------------------
SEITE = {"heck": (0, 2, -1), "bug": (180, 2, 1), "backbord": (-90, 0, -1), "steuerbord": (90, 0, 1)}   # Drehung, Achse, Vorzeichen
GEWENDET = {"brueckenpult"}   # Modelle, deren Bedienseite nach +z zeigt statt nach -z


def koerper(art, basis):
    """Kleinste und groesste Ecke des Modells um seinen Ursprung (x, y, s), so gedreht, wie es steht."""
    c, d = MASS[ART[art]["modell"]]
    c, h = basis @ np.array(c, float), np.abs(basis) @ (np.array(d, float) / 2)
    return [c[0] - h[0], c[1] - h[1], -c[2] - h[2]], [c[0] + h[0], c[1] + h[1], -c[2] + h[2]]


def an_wand(n, art, r, seite, laengs, y=None, luft=0.0, **k):
    """Modul mit dem Ruecken an die Wand. seite: heck, bug, backbord, steuerbord. laengs: s an den Bordwaenden, x an Heck und Bug.
    y: Hoehe des Ursprungs. Ohne y steht es auf dem Boden."""
    ry, achse, z = SEITE[seite]
    ry += 180 if art in GEWENDET else 0
    lo, hi = koerper(art, dreh(0, ry, 0))
    a, b = RAUM[r]
    p = [laengs, y if y is not None else a[1] - lo[1] + 0.01, laengs]
    p[achse] = (b[achse] - hi[achse] - luft) if z > 0 else (a[achse] - lo[achse] + luft)
    modul(n, art, p, ry, raum=r, **k)


def im_raum(n, art, r, x, s, ry=0, an="boden", **k):
    """Modul frei im Raum, auf dem Boden oder unter der Decke. Danach meist `gestell(n)`."""
    lo, hi = koerper(art, dreh(0, ry, 0))
    a, b = RAUM[r]
    modul(n, art, (x, a[1] - lo[1] + 0.01 if an == "boden" else b[1] - hi[1] - 0.01, s), ry, raum=r, **k)


def in_teil(sek, n, art, p, rx=0, ry=0, rz=0, raum="", **k):
    """Modul mit Lage und Drehung im Mass eines Rumpfteils, auch wenn das Teil schraeg sitzt."""
    modul(n, art, lokal(sek, p), basis=SEK[sek]["_b"] @ dreh(rx, ry, rz), raum=raum, **k)


def halter_orte(n):
    m = MOD[n]
    return [plan(m["o"] + m["b"] @ np.array(h, float)) for h in ART[m["art"]]["halter"]]


def an_raumwand(p, weit=0.33):
    return any(drinnen(p, a, b, -0.05) and not drinnen(p, a, b, weit) for a, b in RAUM.values())


def gestell(n, dick=0.1):
    """Baut unter die Halterungen eines frei stehenden Moduls Pfosten bis zur naechsten Raumflaeche und verbindet sie mit Riegeln."""
    m = MOD[n]
    if m["raum"] not in RAUM:
        melde(f"{n}: gestell() geht nur in Raeumen, draussen Balken an ein Rumpfteil setzen")
        return
    a, b = RAUM[m["raum"]]
    lo, hi = koerper(m["art"], m["b"])
    o = plan(m["o"])
    pfosten = {}
    for h in halter_orte(n):
        if an_raumwand(h):
            continue
        # neben das Modul ruecken, damit der Pfosten nicht hindurchgeht
        x = o[0] + (hi[0] + dick * 0.6 if h[0] >= o[0] else lo[0] - dick * 0.6)
        q = [x, h[1], h[2]]
        if abs(x - h[0]) > 0.5:
            s = o[2] + (hi[2] + dick * 0.6 if h[2] >= o[2] else lo[2] - dick * 0.6)
            q = [h[0], h[1], s]
        k = next((k for k in pfosten if abs(k[0] - q[0]) < 0.25 and abs(k[1] - q[2]) < 0.25), (q[0], q[2]))
        pfosten.setdefault(k, []).append(h[1])
    if not pfosten:
        return
    unten = o[1] - a[1] <= b[1] - o[1]
    oben = {k: (max(v) if unten else min(v)) for k, v in pfosten.items()}
    for (x, s), y in oben.items():
        balken((x, a[1] if unten else b[1], s), (x, y + (dick if unten else -dick), s), dick, dick)
    k = sorted(oben)
    for i, u in enumerate(k):   # Riegel zwischen Pfosten auf derselben Seite
        for v in k[i + 1:]:
            quer = o[0] + lo[0] - 0.02 < u[0] < o[0] + hi[0] + 0.02   # Pfosten vor und hinter dem Modul: der Riegel ginge mitten hindurch
            if abs(u[0] - v[0]) < 0.01 and abs(u[1] - v[1]) > 0.3 and not quer:
                y = min(oben[u], oben[v]) if unten else max(oben[u], oben[v])
                balken((u[0], y, u[1]), (v[0], y, v[1]), dick * 0.8, dick * 0.8)


def rumpfteil(n, breite, hoehe, laenge, ort=(0, 0, 0), drehung=None, bug=0.75, heck=0.85, fase=0.32, abstand=3.4, meide=(), **k):
    """Rumpfteil aus Hauptmassen. bug und heck: so weit verjuengt es sich dort. Spanten und Huellenfelder teilen sich von selbst,
    Spanten weichen Tueren, Fenstern und den Bereichen aus `meide` ((s0, s1), ...) aus."""
    w, h, z = breite / 2, hoehe / 2, min(3.6, laenge * 0.18)
    f = min(w, h) * fase * 1.15
    form_ = [[0, w * heck, h * heck, f * heck, 0], [z, w, h, f, 0], [laenge - z, w, h, f, 0], [laenge, w * bug, h * bug, f * bug, 0]]
    if n not in SEK and drehung is None and tuple(ort) == (0, 0, 0):
        meide = list(meide) + [(a[2], b[2]) for a, b in FREI if abs(a[0]) > w * 0.6 or abs(b[0]) > w * 0.6 or b[1] > h * 0.6]
    n_ = max(2, math.ceil((laenge - 0.8) / abstand))
    spanten = []
    for i in range(n_ + 1):
        s = 0.4 + (laenge - 0.8) * i / n_
        s = round(s * 8) / 8 if 0 < i < n_ else round(s, 1)   # Achtel lassen sich ohne Rundung speichern
        for u, v in meide:
            if u - 0.25 < s < v + 0.25 and 0 < i < n_:
                s = math.floor((u - 0.25) * 8) / 8 if s - u < v - s else math.ceil((v + 0.25) * 8) / 8
        if not spanten or s - spanten[-1] > 0.6:
            spanten.append(s)
    k.setdefault("streifen", [[i, 0] for i in (0, 2, 4, 6)])
    sektion(n, ort, dreh() if drehung is None else dreh(*drehung), form_, spanten, [0, *spanten[1:-1], laenge], **k)
    if drehung is None and tuple(ort) == (0, 0, 0):
        SEK[n]["kaesten"] = [q[:6] for q in P["kaesten"] if q[6] == n and min(q[3] - q[0], q[4] - q[1]) > 2.2]


def loch(sek, name, x, y, s, seite):
    """Oeffnung in der Huelle eines Rumpfteils, im Mass des Teils."""
    (SEK[sek]["loecher"] if sek in SEK else VORGEMERKT.setdefault(sek, [])).append([name, x[0], y[0], s[0], x[1], y[1], s[1], seite])


def einstieg(n, r, seite, s, halb, breite=1.4, hoehe=1.9, y=None, sek="rumpf"):
    """Offener Weg vom Raum nach draussen durch die Bordwand. seite: backbord oder steuerbord. halb: halbe Rumpfbreite an dieser Stelle.
    Vor dem Kragen bleibt ein Meter frei, dort geht es auch in den Zwischenraum. Vor `rumpfteil` aufrufen, dann weichen die Spanten aus."""
    z = 1 if seite == "steuerbord" else -1
    a, b = RAUM[r]
    innen, aussen = (b[0] if z > 0 else -a[0]), halb - 1.1
    y = a[1] + 0.3 if y is None else y
    x = sorted((z * innen, z * aussen))
    P["oeffnungen"].append([n, x[0], y, s - breite / 2, x[1], y + hoehe, s + breite / 2, seite])
    FREI.append(([x[0], y, s - breite / 2], [x[1], y + hoehe, s + breite / 2]))
    k = sorted((z * (innen + 0.2), z * (aussen - 0.05)))
    kasten([k[0], y - 0.2, s - breite / 2 - 0.2, k[1], y + hoehe + 0.2, s + breite / 2 + 0.2], sek)
    loch(sek, n, sorted((z * aussen, z * halb)), (y, y + hoehe), (s - breite / 2, s + breite / 2), seite)


def fenster(n, x, y, s, seite, sek="rumpf"):
    """Durchblick vom Raum bis durch die Huelle. Die Masse reichen von der Raumwand bis knapp vor die Huelle."""
    P["oeffnungen"].append([n, x[0], y[0], s[0], x[1], y[1], s[1], seite])
    FREI.append(([x[0], y[0], s[0]], [x[1], y[1], s[1]]))


def durchgang(r1, r2, breite=1.5, hoehe=1.9, x=0.0, y=None):
    """Tuer zwischen zwei Raeumen, die voreinander liegen, mit Kragen durch den Zwischenraum. y: Unterkante, sonst knapp ueber dem hoeheren Boden."""
    a, b = (RAUM[r1], RAUM[r2]) if RAUM[r1][0][2] < RAUM[r2][0][2] else (RAUM[r2], RAUM[r1])
    s0, s1 = a[1][2], b[0][2]
    y = max(a[0][1], b[0][1]) + 0.05 if y is None else y
    kragen = [x - breite / 2 - 0.2, y - 0.2, s0 + 0.2, x + breite / 2 + 0.2, y + hoehe + 0.2, s1 - 0.2] if s1 - s0 > 0.6 else None
    tuer((x - breite / 2, x + breite / 2), (y, y + hoehe), (s0, s1), kragen)


def deckenlicht(a, r, je=4.2, neben=0.0):
    """Lampen in einer Reihe unter der Decke, laengs durch den Raum. a: Verteiler oder Abgang. neben: Abstand der Reihe von der Raummitte,
    breite Raeume bekommen so mehrere Reihen."""
    a = a if "." in a else frei(a, "kabel", [0, 1, 0])
    lo, hi = RAUM[r]
    lang = 2 if hi[2] - lo[2] >= hi[0] - lo[0] else 0
    n = max(1, round((hi[lang] - lo[lang]) / je))
    mitte = [(lo[i] + hi[i]) / 2 for i in range(3)]
    mitte[2 - lang] += neben
    q = []
    for i in range(n):
        p = list(mitte)
        p[lang] = lo[lang] + (hi[lang] - lo[lang]) * (i + 0.5) / n
        q.append((p[0], p[2]))
    pa = plan(anschluss(a)[0])
    if abs(pa[lang] - q[0][lang // 2]) > abs(pa[lang] - q[-1][lang // 2]):
        q.reverse()
    licht(a, r, q, "yD", f"x{q[0][0]}" if lang == 2 else f"s{q[0][1] - 0.24}")   # erst quer zur Reihe, dann an ihr entlang


def antriebsgondel(z, rumpf_, x, y, s, wand, neigung=15, spur=5, dose="d_", triebwerk="triebwerk_"):
    """Baugruppe: Ausleger, Gondel, Haupttriebwerk und Abzweigdose im Rumpf. z: 1 Steuerbord, -1 Backbord. (x, y, s): hier tritt der
    Ausleger aus der Bordwand, x ohne Vorzeichen. wand: Aussenkante des Raumkastens, an dem die Dose sitzt. Kabel von der Dose zum
    Triebwerk ist dabei. Treibstoff danach mit `gondelrohr(z, von)`."""
    n = "sb" if z > 0 else "bb"
    b = dreh(rz=neigung * z) @ dreh(ry=-90 * z)
    sektion("pylon_" + n, ((x - 0.2) * z, y, s), b, [[0, 1.2, 0.95, 0.4, 0], [3.0, 1.2, 0.95, 0.4, 0]], [0.45, 1.6, 2.75], [0, 1.6, 3.0], steg=0.2, kappen=[None, None], halter=[])
    w = math.radians(neigung)
    sektion("gondel_" + n, (z * (x - 0.2 + 4.72 * math.cos(w)), y + 4.72 * math.sin(w), s + 0.4), dreh(rz=neigung * z) @ dreh(ry=spur * z),
            [[-4.2, 1.6, 1.6, 0.65, 0], [-1.4, 1.75, 1.75, 0.75, 0], [1.4, 1.75, 1.75, 0.75, 0], [4.4, 0.8, 0.8, 0.35, 0]], [-4.0, -1.45, 1.45, 3.0, 4.15], [-4.2, -1.4, 1.4, 3.0, 4.4], steg=0.25,
            kappen=[[[-1.05, -1.05, 1.05, 1.05]], []], halter=[], streifen=[[i, 1.4] for i in range(8)],
            loecher=[["p", -1.75 if z > 0 else 1.2, -0.85, -1.4, -1.2 if z > 0 else 1.75, 0.85, 0.6, "backbord" if z > 0 else "steuerbord"]])
    loch(rumpf_, "pylon", sorted((z * x, z * (x - 1.1))), (y - 0.8, y + 0.8), (s - 1.05, s + 1.05), "steuerbord" if z > 0 else "backbord")
    fuge("pylon_" + n, "hinten", rumpf_, kragen=True)
    fuge("pylon_" + n, "vorn", "gondel_" + n, kragen=True)
    d, t = dose + n, triebwerk + n
    in_teil("gondel_" + n, t, "triebwerk", (0, 0, -5.95), titel="Triebwerk " + ("Steuerbord" if z > 0 else "Backbord"))
    zw = SEK[rumpf_]["zw"]
    dx = z * (x - 1.145)
    modul(d, "dose", (dx, y + 0.7, s + 1.2), -90 * z, raum=zw)
    balken((z * (wand - 0.02), y + 0.7, s + 1.2), (dx - z * 0.105, y + 0.7, s + 1.2), 0.42, 0.06)
    g_ = "gondel_" + n
    kabel(f"{d}.{'r' if z > 0 else 'l'}", f"{t}.netz", f"s{s + 0.5}", lokal("pylon_" + n, (-0.5 * z, 0.3, 0.2)), lokal("pylon_" + n, (-0.5 * z, 0.3, 2.9)),
          lokal(g_, (-0.95 * z, 0.4, 0.0)), lokal(g_, (-0.95 * z, 0.4, -3.0)), lokal(g_, (-0.42, -0.42, -3.2)))
    return d, t


def gondelrohr(z, von, *tokens, triebwerk="triebwerk_", **k):
    """Treibstoff bis in die Gondel. tokens fuehren bis neben den Ausleger, ohne sie sucht das Rohr den Weg bis dorthin selbst."""
    n = "sb" if z > 0 else "bb"
    p, g_ = "pylon_" + n, "gondel_" + n
    t = [lokal(p, (0.5 * z, -0.2, 0.2)), lokal(p, (0.5 * z, -0.2, 2.9)), lokal(g_, (-1.0 * z, -0.3, -1.05)), lokal(g_, (-1.0 * z, -0.3, -2.2))]
    t += [lokal(g_, (0.77, -0.3, -2.2))] if z > 0 else []
    t += [lokal(g_, (0.77, 0, -2.2))]
    if not tokens:
        o = plan(SEK[p]["_o"])
        vor = [o[0] - z * 1.0, o[1] - 0.35, o[2] - 0.5]   # im Zwischenraum vor dem Ausleger
        von, tokens = suche(von, vor, 0.05)
    rohr(von, f"{triebwerk}{n}.sprit", *tokens, *t, **k)


# --- Leitungen, die ihren Weg selbst suchen ------------------------------------------------------------------
def belegte():
    return {e for l in LEIT for e in (l["a"], l["b"]) if e}


def frei(n, art, ziel):
    """Freier Anschluss von n, der dem Ziel am naechsten liegt. ziel: Punkt (x, y, s) oder bei drei kleinen Zahlen eine Richtung."""
    da = belegte()
    best = []
    for x, d in ART[MOD[n]["art"]]["anschluesse"].items():
        e = f"{n}.{x}"
        if d["art"] == art and e not in da:
            p, r, _ = anschluss(e)
            weg_ = np.array(g(ziel)) - p
            best.append((float(np.abs(weg_).sum() - 0.8 * (r @ weg_) / (np.linalg.norm(weg_) + 1e-6)), e))
    if not best:
        melde(f"{n} hat keinen freien Anschluss fuer {art}")
        return f"{n}.{next(iter(ART[MOD[n]['art']]['anschluesse']))}"
    return min(best)[1]


def _anschluesse(a, b):
    """Module ohne genannten Anschluss: den passenden freien nehmen, der dem anderen Ende am naechsten liegt."""
    def art_(e):
        return ART[MOD[e.split(".")[0]]["art"]]["anschluesse"][e.split(".")[1]]["art"]
    if "." not in a and "." not in b:
        gemeinsam = {d["art"] for d in ART[MOD[a]["art"]]["anschluesse"].values()} & {d["art"] for d in ART[MOD[b]["art"]]["anschluesse"].values()}
        if len(gemeinsam) != 1:
            raise SystemExit(f"{a} -> {b}: Anschluss nennen, moeglich sind {sorted(gemeinsam) or 'keine gemeinsamen'}")
        b = frei(b, gemeinsam.pop(), plan(MOD[a]["o"]))
    if "." not in a:
        a = frei(a, art_(b), plan(anschluss(b)[0]))
    if "." not in b:
        b = frei(b, art_(a), plan(anschluss(a)[0]))
    return a, b


class Suche:
    """Kuerzester Weg auf einem Raster aus Modulkanten, Waenden und Zwischenschritten. Verboten ist, was pruefen() meldet:
    Module, Balken und Leitungen sind Sperrquader, Waende gehen nur quer, Spanten nur in ihrem freien Inneren.
    tools/schiffbau_handel.py erbt davon und benutzt das Feld `sperren`: beides nicht umbenennen, ohne dort nachzuziehen."""
    KNICK, WAND, HAUT, EILE = 0.4, 0.8, 1.5, 1.5

    def __init__(self, r, draussen, enden):
        self.r, self.draussen, self.enden = r, draussen, enden
        self.sperren, self.neben = [], []
        for n in MOD:
            if MOD[n]["art"] in ("triebwerk", "kran"):
                continue
            a, b = (plan(q) for q in quader(n))
            self.sperren.append(([min(x, y) - r - 0.03 for x, y in zip(a, b)], [max(x, y) + r + 0.03 for x, y in zip(a, b)]))
        for q in P["balken"]:
            l = max(q["w"], q["h"]) / 2 + r + 0.01
            self.sperren.append(([min(x, y) - l for x, y in zip(q["a"], q["b"])], [max(x, y) + l for x, y in zip(q["a"], q["b"])]))
        for l in LEIT:
            for u, v in zip(l["w"], l["w"][1:]):
                n = 1 if np.sum(np.abs(v - u) > 0.05) < 2 else math.ceil(np.linalg.norm(v - u) / 0.25)   # schraege Stuecke in kleine Quader teilen
                for z in range(n):
                    a, b = np.array(plan(u + (v - u) * z / n)), np.array(plan(u + (v - u) * (z + 1) / n))
                    d = l["r"] + r + 0.035
                    self.sperren.append((list(np.minimum(a, b) - d), list(np.maximum(a, b) + d)))
                    self.neben.append((list(np.minimum(a, b) - 0.35), list(np.maximum(a, b) + 0.35)))
        da = belegte()   # vor freien Anschluessen bleibt Platz fuer spaetere Leitungen
        for n in MOD:
            for x in ART[MOD[n]["art"]]["anschluesse"]:
                p, d, art = anschluss(f"{n}.{x}")
                if f"{n}.{x}" not in da and not any(np.linalg.norm(g(e[0]) - p) < 0.2 for e in enden):
                    a, b = np.array(plan(p)), np.array(plan(p + d * 0.24))
                    l = r + (0.045 if art == "kabel" else 0.08)
                    self.sperren.append((list(np.minimum(a, b) - l), list(np.maximum(a, b) + l)))
        self.orte, self.dicken = {}, {}

    def ort(self, p):
        if p not in self.orte:
            self.orte[p] = ort(p)
        return self.orte[p]

    def in_wand(self, p, i):
        """Dicke der Wand an diesem Punkt entlang Achse i."""
        if (p, i) not in self.dicken:
            d = 0.0
            for z in (-1, 1):
                for k in range(1, 9):
                    q = list(p)
                    q[i] += z * k * 0.05
                    if ort(q) != "wand":
                        break
                    d += 0.05
            self.dicken[p, i] = d
        return self.dicken[p, i]

    def raster(self, von, nach):
        self.linien = []
        for i in range(3):
            lo, hi = min(von[i], nach[i]) - 6.0, max(von[i], nach[i]) + 6.0
            w = set()
            for a, b in self.sperren:
                w |= {a[i] - 0.01, b[i] + 0.01}
            for a, b in RAUM.values():
                w |= {a[i] + self.r + 0.08, b[i] - self.r - 0.08, a[i] - 0.2 - self.r - 0.12, b[i] + 0.2 + self.r + 0.12, a[i] - 0.45, b[i] + 0.45}
            fein = [von[i]] + ([nach[i]] if abs(nach[i] - von[i]) > 1e-4 else [])
            for x in sorted(w):
                if lo < x < hi and all(abs(x - y) > 0.07 for y in fein):
                    fein.append(x)
            fein = sorted(fein + [lo, hi])
            voll = []
            for x, y in zip(fein, fein[1:]):
                n = max(1, math.ceil((y - x) / 0.6))
                voll += [x + (y - x) * k / n for k in range(n)]
            self.linien.append([round(float(x), 4) for x in voll + [fein[-1]]])
        achsen = [np.array(l) for l in self.linien]
        # zu[i][k]: Kante von Punkt k zum naechsten Punkt entlang Achse i ist gesperrt
        masse = [len(a) for a in achsen]
        self.zu = [np.zeros(masse, bool) for _ in range(3)]
        self.nah = [np.zeros(masse, bool) for _ in range(3)]
        for feld, kisten in ((self.zu, self.sperren), (self.nah, self.neben)):
            for a, b in kisten:
                punkt = [(np.searchsorted(x, a[i], "right"), np.searchsorted(x, b[i], "left")) for i, x in enumerate(achsen)]
                kante = [(max(0, u - 1), v) for u, v in punkt]
                for i in range(3):
                    s = [slice(*(kante[j] if j == i else punkt[j])) for j in range(3)]
                    feld[i][tuple(s)] = True
        # Von den Anschluessen darf die Leitung gerade hinaus, auch durch den eigenen Sperrquader
        for p, r in self.enden:
            i = max(range(3), key=lambda k: abs(r[k]))
            if any(abs(achsen[j][np.abs(achsen[j] - p[j]).argmin()] - p[j]) > 1e-3 for j in range(3)):
                continue
            q = [int(np.abs(achsen[j] - p[j]).argmin()) for j in range(3)]
            z = 1 if r[i] > 0 else -1
            for _ in range(12):
                e = list(q)
                if z < 0:
                    e[i] -= 1
                if not 0 <= e[i] < masse[i] - 1 or not self.zu[i][tuple(e)]:
                    break
                mitte = list(p)
                mitte[i] = (achsen[i][e[i]] + achsen[i][e[i] + 1]) / 2
                if abs(mitte[i] - p[i]) > 0.45:
                    break
                self.zu[i][tuple(e)] = False
                q[i] += z

    def preis(self, k, q, i):
        """Kosten der Kante zwischen zwei Nachbarn entlang Achse i, None wenn sie nicht geht."""
        u = k if k[i] < q[i] else q
        if self.zu[i][u]:
            return None
        if (u, i) not in self.kanten:
            self.kanten[u, i] = self._preis(u, k if u is q else q, i)
        return self.kanten[u, i]

    def punkt(self, k):
        return tuple(self.linien[i][k[i]] for i in range(3))

    def _preis(self, k, q, i):
        p, q = self.punkt(k), self.punkt(q)
        mitte = tuple((x + y) / 2 for x, y in zip(p, q))
        faktor, extra = 1.0, 0.0
        for x in (p, mitte, q):
            o = self.ort(x)
            if o == "tuer" or o == "" and not self.draussen:
                return None
            if o == "wand":
                if self.in_wand(x, i) > 0.3:
                    return None
                extra = max(extra, self.WAND)
            elif o == "":
                faktor = 2.0
            elif o.startswith("zw:"):
                n = o[3:]
                s = in_sektion(n, x)[2]
                if any(abs(s - z) < 0.16 + self.r for z in SEK[n]["spanten"]) and not drin(n, x, BLECH + 0.15 + self.r + SEK[n]["steg"]):
                    return None
                if not drin(n, x, BLECH + self.r + 0.06):
                    if not self.draussen:
                        return None
                    extra = self.HAUT
        if self.ort(mitte) in RAUM:   # an Wand und Decke entlang, nicht quer durch den Raum
            a, b = RAUM[self.ort(mitte)]
            w = min(min(mitte[j] - a[j], b[j] - mitte[j]) for j in range(3) if j != i)
            faktor += min(1.5, max(0.0, w - 0.15)) * 1.6
        if self.nah[i][k]:   # neben einer vorhandenen Leitung: das gibt Buendel
            faktor *= 0.8
        return (q[i] - p[i]) * faktor + extra

    def weg(self, von, nach, richtung, ende=None):
        self.raster(von, nach)
        self.kanten = {}
        l = self.linien
        a = tuple(l[i].index(round(von[i], 4)) for i in range(3))
        z = tuple(l[i].index(round(nach[i], 4)) for i in range(3))
        ziel = self.punkt(z)
        d0 = max(range(3), key=lambda i: abs(richtung[i]))
        anfang = (a, d0, 1 if richtung[d0] > 0 else -1)
        offen, preis, vor, fertig_ = [(0.0, 0, anfang)], {anfang: 0.0}, {}, set()
        zahl = 0
        while offen:
            _, _, k = heapq.heappop(offen)
            if k in fertig_:
                continue
            fertig_.add(k)
            p, d, v = k
            if p == z and (ende is None or ende[d] * v < 0.5):   # nicht gegen die Richtung des Anschlusses ankommen
                w = [self.punkt(p)]
                while k in vor:
                    k = vor[k]
                    w.append(self.punkt(k[0]))
                return w[::-1]
            if len(fertig_) > 150000:
                return None
            gerade = p != a and self.ort(self.punkt(p)) == "wand"
            for i in range(3):
                for u in (-1, 1):
                    if i == d and u == -v or gerade and (i != d or u != v) or not 0 <= p[i] + u < len(l[i]):
                        continue
                    q = p[:i] + (p[i] + u,) + p[i + 1:]
                    c = self.preis(p, q, i)
                    if c is None:
                        continue
                    c += preis[k] + (0.0 if i == d and u == v else self.KNICK)
                    nk = (q, i, u)
                    if c < preis.get(nk, 1e9) - 1e-9:
                        preis[nk], vor[nk] = c, k
                        zahl += 1
                        h = abs(l[0][q[0]] - ziel[0]) + abs(l[1][q[1]] - ziel[1]) + abs(l[2][q[2]] - ziel[2])
                        heapq.heappush(offen, (c + h * self.EILE, zahl, nk))
        return None


def suche(a, b, r, via=()):
    """Gibt (a, Zwischenpunkte) zurueck. b: Anschluss oder Punkt (x, y, s)."""
    punkt = not isinstance(b, str)
    if not punkt:
        a, b = _anschluesse(a, b)
    elif "." not in a:
        a = frei(a, "sprit", b)
    stub = 0.16 if anschluss(a)[2] == "kabel" else 0.12
    pa, na, art = anschluss(a)
    start = tuple(plan(pa + na * stub))
    ziele = [tuple(r3(v)) for v in via]
    aussen = MOD[a.split(".")[0]]["raum"] == ""
    if punkt:
        ziele.append(tuple(r3(b)))
    else:
        pb, nb, _ = anschluss(b)
        ziele.append(tuple(plan(pb + nb * stub)))
        aussen = aussen or MOD[b.split(".")[0]]["raum"] == ""
    enden = [(start, plan(na))] + ([] if punkt else [(ziele[-1], plan(nb))])
    s = Suche(r, aussen, enden)
    out = [start]
    richtung = plan(na)
    for z in ziele:
        w = s.weg(out[-1], z, richtung, plan(nb) if z is ziele[-1] and not punkt else None)
        if w is None:
            melde(f"{a} -> {b}: kein Weg gefunden zwischen {[round(c, 2) for c in out[-1]]} und {[round(c, 2) for c in z]}")
            return a, [list(q) for q in out[1:]]
        out += w[1:]
        if len(out) > 1:
            richtung = [out[-1][i] - out[-2][i] for i in range(3)]
    return a, [list(q) for q in out[1:]]


def verlege(a, b, *via, r=None, **k):
    """Leitung von a nach b, die ihren Weg selbst sucht. Ein Modulname ohne Anschluss nimmt den passenden freien.
    via: Punkte (x, y, s), durch die sie laufen soll. Erst alle Module und Balken setzen, dann verlegen, dicke Rohre zuerst."""
    zahl = len(fehler)
    a, b = _anschluesse(a, b)
    if len(fehler) > zahl:
        return a, b
    art = anschluss(a)[2]
    dick = r or (0.034 if art == "kabel" else 0.05)
    a, w = suche(a, b, dick, via)
    if len(fehler) > zahl:   # kein Weg: nichts Halbes verlegen
        return a, b
    (kabel if art == "kabel" else rohr)(a, b, *w[:-1] or [w[-1]], r=dick, **k)
    l = LEIT[-1]
    if art == "kabel" and sum(np.linalg.norm(v - u) for u, v in zip(l["w"], l["w"][1:])) > MAX_KABEL:
        rest = MAX_KABEL * 0.6
        for u, v in zip(l["w"], l["w"][1:]):
            if np.linalg.norm(v - u) >= rest:
                print("         Vorschlag: eine Dose bei", [round(c, 2) for c in plan(u + (v - u) * rest / np.linalg.norm(v - u))])
                break
            rest -= np.linalg.norm(v - u)
    return a, b


# --- Pruefung und alles, was sich aus dem Plan ergibt ---------------------------------------------------------
QU = {}


def quader(n):
    if n not in QU:
        QU[n] = _quader(n)
    return QU[n]


def _quader(n):
    m = MOD[n]
    c, d = MASS.get(ART[m["art"]]["modell"], ([0, 0, 0], [0.5, 0.5, 0.24]))
    h = np.abs(m["b"]) @ (np.array(d) / 2)
    c = m["o"] + m["b"] @ np.array(c)
    return c - h, c + h


def abstand(p, q, a, b):
    """kleinster Abstand zweier Strecken"""
    u, v, w = q - p, b - a, p - a
    A, B, C, D, E = u @ u, u @ v, v @ v, u @ w, v @ w
    n = A * C - B * B
    best = 9e9
    s = min(1, max(0, (B * E - C * D) / n)) if n > 1e-9 else 0.0
    for s0 in (s, 0.0, 1.0):
        t = min(1, max(0, (B * s0 + E) / C)) if C > 1e-12 else 0.0
        s1 = min(1, max(0, (B * t - D) / A)) if A > 1e-12 else 0.0
        best = min(best, np.linalg.norm(p + u * s1 - a - v * t))
    return best


def drinnen(p, a, b, t=0.0):
    return all(a[i] + t < p[i] < b[i] - t for i in range(3))


def ort(p):
    """Raum, Tuer, Wand oder Zwischenraum an diesem Punkt (Schiffsmass)."""
    for n, (a, b) in RAUM.items():
        if drinnen(p, a, b):
            return n
    for a, b in FREI:
        if drinnen(p, a, b):
            return "tuer"
    for a, b, _ in KASTEN:
        if drinnen(p, a, b):
            return "wand"
    for n in SEK:
        if drin(n, p):
            return "zw:" + n
    return ""


def pruefen(alle_arten=False, ohne=()):
    # 1. Module stecken nicht ineinander und stehen in ihrem Raum
    namen = list(MOD)
    for i, n in enumerate(namen):
        a, b = quader(n)
        m = MOD[n]
        if m["raum"] in RAUM and ART[m["art"]]["bau"] != "kran":
            q0, q1 = plan(a), plan(b)
            lo, hi = [min(x, y) for x, y in zip(q0, q1)], [max(x, y) for x, y in zip(q0, q1)]
            for k in range(3):
                if lo[k] < RAUM[m["raum"]][0][k] - 0.03 or hi[k] > RAUM[m["raum"]][1][k] + 0.03:
                    melde(f"{n} ragt bei {'xys'[k]} aus {m['raum']}: {lo[k]:.2f}..{hi[k]:.2f}")
        for o in namen[:i]:
            c, d = quader(o)
            if "triebwerk" in (MOD[n]["art"], MOD[o]["art"]) or "kran" in (MOD[n]["art"], MOD[o]["art"]):
                continue
            if all(a[k] + 0.02 < d[k] and c[k] + 0.02 < b[k] for k in range(3)):
                melde(f"{n} steckt in {o}")
    # 2. Leitungen: keine ineinander, keine durch fremde Module, jede Wand mit Durchfuehrung
    for i, l in enumerate(LEIT):
        eigen = {l["a"].split(".")[0], l["b"].split(".")[0]}
        for k, (p, q) in enumerate(zip(l["w"], l["w"][1:])):
            for o in LEIT[:i]:
                gemeinsam = eigen & {o["a"].split(".")[0], o["b"].split(".")[0]}
                for p2, q2 in zip(o["w"], o["w"][1:]):
                    d = abstand(p, q, p2, q2)
                    if d < l["r"] + o["r"] + 0.005:
                        melde(f"{l['a']}->{l['b']} trifft {o['a']}->{o['b']} bei {plan((p + q) / 2)}, Abstand {d:.3f}")
            for n in namen:
                if n in eigen and k in (0, 1, len(l["w"]) - 2, len(l["w"]) - 3) or MOD[n]["art"] in ("triebwerk", "kran"):
                    continue
                a, b = quader(n)
                a, b = a - l["r"] * 0.7, b + l["r"] * 0.7
                t0, t1, d = 0.0, 1.0, q - p
                for ax in range(3):
                    if abs(d[ax]) < 1e-9:
                        if not a[ax] < p[ax] < b[ax]:
                            t0, t1 = 1, 0
                        continue
                    u, v = sorted(((a[ax] - p[ax]) / d[ax], (b[ax] - p[ax]) / d[ax]))
                    t0, t1 = max(t0, u), min(t1, v)
                if t0 < t1:
                    melde(f"{l['a']}->{l['b']} laeuft durch {n} bei {plan(p + d * t0)}")
        # Wanddurchgaenge
        for p, q in zip(l["w"], l["w"][1:]):
            n = max(2, int(np.linalg.norm(q - p) / 0.02))
            vor, start = None, None
            for k in range(n + 1):
                x = p + (q - p) * k / n
                w = ort(plan(x))
                if w == "wand" and vor != "wand":
                    start = x
                if vor == "wand" and w != "wand" and start is not None:
                    dicke = np.linalg.norm(x - start)
                    if dicke > 0.34:
                        melde(f"{l['a']}->{l['b']} laeuft {dicke:.2f} m in einer Wand bei {plan(x)}")
                    r = (q - p) / np.linalg.norm(q - p)
                    P["durchfuehrungen"].append([*plan((x + start) / 2), *r3(r), l["r"], w if w in RAUM else ""])
                    start = None
                haut = {vor or "", w} if vor is not None else set()
                if len(haut) == 2 and ("" in haut) and any(h.startswith("zw:") and SEK[h[3:]]["zw"] for h in haut):   # durch die Aussenhaut
                    if not any(MOD[n0]["art"] == "triebwerk" for n0 in eigen if n0):
                        P["durchfuehrungen"].append([*plan(x), *r3((q - p) / np.linalg.norm(q - p)), l["r"], "haut"])
                vor = w
    # 3. Zwischenraum: Leitungen bleiben innerhalb der Spanten
    for l in LEIT:
        for p, q in zip(l["w"], l["w"][1:]):
            for k in range(int(np.linalg.norm(q - p) / 0.1) + 1):
                x = plan(p + (q - p) * min(1.0, k * 0.1 / max(np.linalg.norm(q - p), 1e-6)))
                w = ort(x)
                if w.startswith("zw:"):
                    n = w[3:]
                    d = SEK[n]
                    s = in_sektion(n, x)[2]
                    if any(abs(s - z) < 0.13 + l["r"] for z in d["spanten"]) and not drin(n, x, BLECH + 0.12 + d["steg"]):
                        melde(f"{l['a']}->{l['b']} laeuft bei {x} durch einen Spant von {n}")
                        break
    # 4. Netz: jeder Verbraucher hat einen Weg zu einer Quelle, jede Leitung einen Zweck
    kanten = {}
    for l in LEIT:
        if l["b"]:
            for m in (("strom", "daten") if l["kabel"] else (l["m"],)):
                kanten.setdefault((m, l["a"]), []).append((l["b"], id(l)))
                kanten.setdefault((m, l["b"]), []).append((l["a"], id(l)))
    ger = {q["n"]: q for q in P["geraete"]}

    def flut(m, ohne=None):
        da, todo = set(), [q["gibt"][m] for q in ger.values() if m in q.get("gibt", {})]
        while todo:
            x = todo.pop()
            if x in da:
                continue
            da.add(x)
            todo += [b for b, i in kanten.get((m, x), []) if i != ohne]
            for q in ger.values():
                if x in q.get("leitet", {}).get(m, []):
                    todo += q["leitet"][m]
        return da
    nass = {m: flut(m) for m in ("strom", "daten", "sprit", "wasser")}
    for q in ger.values():
        for m, x in q.get("braucht", {}).items():
            if x not in nass[m]:
                melde(f"{q['n']} bekommt kein {m} an {x}")
    belegt = {}
    for l in LEIT:
        for e in (l["a"], l["b"]):
            if e:
                belegt.setdefault(e, []).append(l)
    for e, x in belegt.items():
        if len(x) > 1:
            melde(f"{e} ist {len(x)}-mal belegt")
    for n, m in MOD.items():
        a = ART[m["art"]]
        if not any(e.startswith(n + ".") for e in belegt):
            melde(f"{n} ist nirgends angeschlossen")
        for x, d in a["anschluesse"].items():
            if f"{n}.{x}" not in belegt:
                if any(v == x for f in ("gibt", "braucht") for v in a.get(f, {}).values()):
                    melde(f"{n}.{x} bleibt offen")
                p, r, art = anschluss(f"{n}.{x}")
                P.setdefault("kappen", []).append([*plan(p), *r3(r), art, m["raum"], n])
    # Halterungen in Raeumen sitzen an der Wand oder an einem Balken
    for n, m in MOD.items():
        if m["raum"] in RAUM and ART[m["art"]]["bau"] == "modul":
            for h in halter_orte(n):
                nah = any(all(min(u, v) - max(q["w"], q["h"]) / 2 - 0.45 < x < max(u, v) + max(q["w"], q["h"]) / 2 + 0.45 for x, u, v in zip(h, q["a"], q["b"])) for q in P["balken"])
                if not nah and not an_raumwand(h):
                    melde(f"{n} hat eine Halterung ohne Halt bei {h}")
                    break
    # 5. Was faellt aus, wenn eine Leitung fehlt? Damit vergleicht der Probeschnitt im Spiel.
    zweck = 0
    for l in LEIT:
        if "plan" not in l:   # Lampenkabel
            continue
        ziel = l["plan"]
        aus = set()
        for m in (("strom", "daten") if l["kabel"] else (l["m"],)):
            o = flut(m, id(l))
            aus |= {q["n"] for q in ger.values() if q.get("braucht", {}).get(m, "") in nass[m] - o}
        ziel["dahinter"] = sorted(aus)
        zweck += bool(aus)
    print(f"  {zweck} Leitungen versorgen etwas allein, {len(P['rohre']) + len(P['kabel']) - zweck} haben einen zweiten Weg")
    # Weg nach draussen: eine Oeffnung, vor der die Huelle ein Loch hat
    if not any(q[1] != q[4] and any(l[0] == q[0] for l in d["loecher"]) for q in P["oeffnungen"] for d in P["sektionen"]):
        melde("kein Weg nach draussen, einstieg() setzen")
    # 6. Jede Modulart kommt vor
    fehlt = set(ART) - set(ohne) - {m["art"] for m in MOD.values()}
    if fehlt and alle_arten:
        melde(f"nicht verbaut: {sorted(fehlt)}")


def stuetzen():
    """Schellen und Streben: jede Leitung haengt etwa jeden Meter (Kabel) oder alle zwei Meter (Rohr) an Wand oder Gerippe."""
    for l in LEIT:
        for p, q in zip(l["w"], l["w"][1:]):
            lang = np.linalg.norm(q - p)
            if lang < 0.45:
                continue
            n = max(1, round(lang / (1.15 if l["kabel"] else 2.0)))
            for k in range(n):
                t = (k + 0.5) / n if not l["kabel"] or n == 1 else k / n
                if l["kabel"] and n > 1 and k == 0:
                    continue
                x = p + (q - p) * t
                xp = plan(x)
                w = ort(xp)
                r = (q - p) / lang
                best = None
                sek = ""
                kand = []
                if w in RAUM:
                    a, b = RAUM[w]
                    for i in range(3):
                        kand += [(xp[i] - a[i], i, -1, ""), (b[i] - xp[i], i, 1, "")]
                elif w.startswith("zw:"):
                    for a, b, _ in KASTEN:   # Aussenwand eines Raumkastens
                        for i in range(3):
                            u, v = [j for j in range(3) if j != i]
                            if a[u] < xp[u] < b[u] and a[v] < xp[v] < b[v]:
                                kand += [(xp[i] - b[i], i, -1, ""), (a[i] - xp[i], i, 1, "")]
                for d, i, z, an in sorted(kand):
                    ri = np.zeros(3)
                    ri[i] = z * (-1 if i == 2 else 1)
                    if d < l["r"] or d > 1.6 or abs(ri @ r) > 0.7:
                        continue
                    zu = np.array(x) + ri * d
                    # keine Strebe durch eine andere Leitung oder ein Modul
                    if any(o is not l and any(abstand(x, zu, a2, b2) < o["r"] + 0.03 for a2, b2 in zip(o["w"], o["w"][1:])) for o in LEIT):
                        continue
                    if any(all(min(x[j], zu[j]) < quader(m)[1][j] and max(x[j], zu[j]) > quader(m)[0][j] for j in range(3)) for m in MOD if MOD[m]["art"] != "kran"):
                        continue
                    best = zu
                    break
                if best is None and (w.startswith("zw:") or w == ""):   # schraeg oder draussen: zum naechsten Spant
                    for n0, d0 in SEK.items():
                        if not drin(n0, xp, -0.05):
                            continue
                        lx = in_sektion(n0, xp)
                        s = min(d0["spanten"], key=lambda z: abs(z - lx[2]))
                        if abs(s - lx[2]) > 1.3:
                            continue
                        fw, fh, fc, fy = form(d0, s)
                        t0 = BLECH + 0.02 + d0["steg"]
                        seiten = sorted([(fw - t0 - abs(lx[0]), 0), (fh - t0 - abs(lx[1] - fy), 1)])
                        z = [lx[0], lx[1], s]
                        if seiten[0][1] == 0:
                            z[0] = (fw - t0 + 0.04) * (1 if lx[0] >= 0 else -1)
                        else:
                            z[1] = fy + (fh - t0 + 0.04) * (1 if lx[1] >= fy else -1)
                        best = g(lokal(n0, z))
                        sek = n0
                        break
                if best is not None:
                    P["stuetzen"].append({"p": xp, "an": plan(best), "r": l["r"], "dir": r3(r), "kabel": l["kabel"], "sek": sek, "raum": w if w in RAUM else (SEK[w[3:]]["zw"] if w.startswith("zw:") else "")})


def fertig(alle_arten=False, speichern=True, ohne=()):
    """Prueft die Regeln, haengt die Leitungen auf und schreibt den Bauplan. Gibt die Zahl der Verstoesse zurueck."""
    pruefen(alle_arten, ohne)
    stuetzen()
    if not speichern:
        return len(fehler)
    for d in P["sektionen"]:
        d.pop("_o"), d.pop("_b")
    haupt = P["sektionen"][0]
    P["form"], P["spanten"], P["felder"] = haupt["form"], haupt["spanten"], haupt["felder"]
    json.dump(P, open(f"data/schiffe/{NAME}.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)
    print(f"{len(P['raeume'])} Raeume, {len(P['sektionen'])} Rumpfteile, {len(MOD)} Module aus {len({m['art'] for m in MOD.values()})} Arten, {len(P['rohre'])} Rohre, {len(P['kabel'])} Kabelbaeume, {len(P['licht'])} Lampenkabel, "
          f"{len(P['stuetzen'])} Schellen, {len(P['durchfuehrungen'])} Durchfuehrungen, {len(P.get('kappen', []))} Blindkappen")
    os.makedirs(".tmp", exist_ok=True)
    json.dump(fehler, open(f".tmp/bau_{NAME}.json", "w", encoding="utf8"), ensure_ascii=False)   # fuer tools/bauzeichnung.py
    print(f"{len(fehler)} Verstoesse")
    return len(fehler)

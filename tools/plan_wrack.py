"""Schreibt den Bauplan des Wracks der Anselm Frey nach data/schiffe/wrack.json:   python tools/plan_wrack.py
Das Wrack besteht aus Sektionen. Jede hat ein eigenes Gerippe mit Huelle und haelt ihre Raumkaesten. Verbunden sind sie nur
ueber Gaenge und Kupplungsringe. Alle Eingaben hier sind Weltmasse (x, y, z), der Bug zeigt nach -z.
Meldet Ueberschneidungen und alles, was aus dem Rumpf ragt."""
import json
import math

M = json.load(open("data/masse.json", encoding="utf8"))
BLECH = 0.14
S = {}
P = {"titel": "Wrack der Anselm Frey", "mitte": 0.0, "form": [[-26, 9, 5.4, 2, 0], [48, 9, 5.4, 2, 0]], "spanten": [0], "felder": [0], "sektionen": [], "kaesten": [], "luken": [], "durchstiege": [], "kupplungen": [], "technik": [], "anbau": [], "module": [], "leitungen": [], "geraete": [], "fachwerk": [], "treibgut": []}
fehler = 0


def melde(t):
    global fehler
    fehler += 1
    print("  ", t)


class Sektion:
    """art: laengs (Achse -z), quer (Achse +x), hoch (Achse +y). ort: (x, y, z) der Achse."""

    def __init__(s, n, art, ort, form, spanten, felder, steg=0.4, **k):
        s.n, s.art, s.o = n, art, ort
        s.zw = k.pop("zw", "zw_" + n)
        s.p = {"name": n, "zw": s.zw, "sektion": True, "lage": [*ort, *{"laengs": (0, 0, 0), "quer": (0, -90, 0), "hoch": (90, 0, 0)}[art]], "mitte": 0.0, "steg": steg, "feldmass": k.pop("feldmass", 4.6), "form": form, "spanten": spanten, "felder": felder,
               "farben": k.pop("farben", ["a3a39a", "8d8f89", "97998f", "a89f90", "80847e"]), "kaesten": [], "halter": [], "loecher": [], "kappen": [[], []], "laengs": [], "fehlt": [], "riss": []}
        s.p.update(k)
        s.koerper = []  # lokale Quader, denen Halterungen ausweichen
        S[n] = s
        P["sektionen"].append(s.p)

    def lokal(s, q):
        x, y, z = q
        if s.art == "laengs":
            return (x - s.o[0], y - s.o[1], -(z - s.o[2]))
        if s.art == "quer":
            return (z - s.o[2], y - s.o[1], x - s.o[0])
        return (x - s.o[0], z - s.o[2], y - s.o[1])

    def quader(s, b):
        a, c = s.lokal(b[:3]), s.lokal(b[3:])
        return [min(a[k], c[k]) for k in range(3)] + [max(a[k], c[k]) for k in range(3)]

    def form(s, z):
        f = s.p["form"]
        for k in range(len(f) - 1):
            if z <= f[k + 1][0] or k == len(f) - 2:
                t = min(1, max(0, (z - f[k][0]) / (f[k + 1][0] - f[k][0])))
                return [f[k][i] + (f[k + 1][i] - f[k][i]) * t for i in range(1, 5)]

    def innen(s):
        return BLECH + 0.02 + s.p["steg"] + 0.1

    def ring(s, z, t):
        w, h, c, y = s.form(z)
        w, h, c = w - t, h - t, c - t * 0.586
        return [(w, y + h - c), (w - c, y + h), (-w + c, y + h), (-w, y + h - c), (-w, y - h + c), (-w + c, y - h), (w - c, y - h), (w, y - h + c)]

    def drin(s, q, t=None):
        w, h, c, y = s.form(q[2])
        t = s.innen() if t is None else t
        w, h, c = w - t, h - t, c - t * 0.586
        return abs(q[0]) <= w and abs(q[1] - y) <= h and abs(q[0]) + abs(q[1] - y) <= w + h - c and s.p["form"][0][0] <= q[2] <= s.p["form"][-1][0]

    def loch(s, b, seite):
        """Durchlass in der Huelle fuer einen Raumkasten. seite: bug heck oben unten backbord steuerbord im Mass der Sektion"""
        q = s.quader(b)
        if seite in ("bug", "heck"):
            s.p["kappen"][1 if seite == "bug" else 0].append([q[0], q[1], q[3], q[4]])
        else:
            s.p["loecher"].append(["loch", *q, seite])

    def teilung(s, i, z):
        r = s.ring(z, 0)
        a, b = r[i], r[(i + 1) % 8]
        return max(1, math.floor(math.dist(a, b) / s.p["feldmass"] + 0.5))


def kasten(sek, b):
    P["kaesten"].append([*b, sek])
    if sek:
        S[sek].koerper.append((S[sek].quader(b), "kasten"))
        S[sek].p["kaesten"].append(S[sek].quader(b))


def groesse(id, rot):
    w, h, t = M[id][1]
    rx, ry, rz = (round(v / 90) % 2 for v in rot)
    v = [w, h, t]
    if rz:
        v[0], v[1] = v[1], v[0]
    if rx:
        v[1], v[2] = v[2], v[1]
    if ry:
        v[0], v[2] = v[2], v[0]
    return v


def teil(sek, id, x, y, z, rx=0, ry=0, rz=0, pruefen=True, luft=0.03, name=""):
    """Technik im Zwischenraum einer Sektion, "" = draussen."""
    P["technik"].append([id, x, y, z, rx, ry, rz, S[sek].zw if sek else "", sek, name])
    if sek and pruefen:
        g = groesse(id, (rx, ry, rz))
        belegt(sek, id, [x - g[0] / 2 + luft, y - g[1] / 2 + luft, z - g[2] / 2 + luft, x + g[0] / 2 - luft, y + g[1] / 2 - luft, z + g[2] / 2 - luft])


def belegt(sek, name, b):
    s = S[sek]
    q = s.quader(b)
    for o, n in s.koerper:
        if all(q[k] < o[k + 3] and o[k] < q[k + 3] for k in range(3)) and not (name.startswith("leitung") and n.startswith("leitung")):
            melde(f"{sek}: {name} schneidet {n} bei {[round(v, 2) for v in b]}")
    for x in (q[0], q[3]):
        for y in (q[1], q[4]):
            for z in (q[2], q[5]):
                if not s.drin((x, y, z), s.innen() - 0.12):
                    melde(f"{sek}: {name} ragt ins Gerippe bei lokal {x:.2f} {y:.2f} {z:.2f}, Rumpf {[round(v - s.innen(), 2) for v in s.form(z)[:2]]}")
                    return
    s.koerper.append((q, name))


def w(p):
    """Weltpunkt in Planmasse x, y, s"""
    return [round(p[0], 3), round(p[1], 3), round(-p[2], 3)]


def an_kugel(x, y, z):
    """Punkt in der Wand des runden Haupttanks (Mitte 0 0 15.6), von x y z aus geradewegs darauf zu"""
    d = math.dist((x, y, z), (0, 0, 15.6))
    return tuple(round(m + (q - m) * 3.5 / d, 3) for q, m in zip((x, y, z), (0, 0, 15.6)))


def leitung(medium, a, b, r, weg):
    P["leitungen"].append([medium, a, b, r, [w(q) for q in weg]])
    for nr, (p, q) in enumerate(zip(weg, weg[1:])):
        letzte = nr in (0, len(weg) - 2) # geht durch die Wand ans Geraet
        n = max(1, math.ceil(math.dist(p, q) / 0.5))
        for k in range(n + 1):
            at = [p[i] + (q[i] - p[i]) * k / n for i in range(3)]
            for s in S.values():
                l = s.lokal(at)
                if s.drin(l, 0.0):
                    for o, nm in s.koerper:
                        if nm in ("f_ventil", "f_pumpe") or nm.startswith("leitung") or letzte and nm == "kasten":
                            continue
                        if nm in ("tk_kugeltank", "wr_wassertank", "f_rechner", "f_akkubank", "f_wasseraufbereiter") and min(math.dist(at, weg[0]), math.dist(at, weg[-1])) < 0.1:
                            continue # Anschluss
                        if nm == "tk_kugeltank": # rund, nicht eckig
                            if letzte and "kugel" in (a, b) or math.dist(l, [(o[i] + o[i + 3]) / 2 for i in range(3)]) > 3.6 + r:
                                continue
                        if all(o[i] - r * 0.6 < l[i] < o[i + 3] + r * 0.6 for i in range(3)):
                            melde(f"{s.n}: Leitung {medium} {a}-{b} laeuft bei {[round(v, 2) for v in at]} durch {nm}")
                    z = [abs(l[2] - e) for e in (s.p["form"][0][0], s.p["form"][-1][0])]
                    wand = s.n == "knoten" and abs(at[2] + 25.0) < 0.05 and (at[1] > 2.9 or at[0] > 3.3) # geplanter Durchgang neben dem Spant
                    if min(z) > 0.5 and not wand and not letzte and not s.drin(l, s.innen() - 0.06):
                        melde(f"{s.n}: Leitung {medium} {a}-{b} laeuft bei {[round(v, 2) for v in at]} im Gerippe")
        for s in S.values():
            u, v = s.lokal(p), s.lokal(q)
            s.koerper.append(([min(u[i], v[i]) - r for i in range(3)] + [max(u[i], v[i]) + r for i in range(3)], "leitung " + medium))


def halterungen():
    """An jedem Spant zwischen Raumkasten und Gerippe, wo Platz ist."""
    for s in S.values():
        n = 0
        for b in s.p["kaesten"]:
            for z in s.p["spanten"]:
                if not b[2] + 0.35 < z < b[5] - 0.35:
                    continue
                mx, my, hx, hy = (b[0] + b[3]) / 2, (b[1] + b[4]) / 2, (b[3] - b[0]) / 2, (b[4] - b[1]) / 2
                for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                    halb = hx if dy else hy
                    wahl = [[-0.62, -0.5, -0.75, -0.35], [0.45, 0.6, 0.3, 0.75]] if halb > 2.4 else [[0, -0.3, 0.3, -0.5, 0.5]]
                    for versuche in wahl:
                        for v in versuche:
                            x = mx + (v * hx if dy else dx * hx)
                            y = my + (v * hy if dx else dy * hy)
                            l = strahl(s, x, y, dx, dy, z)
                            if l is None or not 0.2 < l < 2.95:
                                continue
                            q = [min(x, x + dx * l) - 0.38 * abs(dy), min(y, y + dy * l) - 0.38 * abs(dx), z - 0.38, max(x, x + dx * l) + 0.38 * abs(dy), max(y, y + dy * l) + 0.38 * abs(dx), z + 0.38]
                            q[0 if dx else 1] += 0.02
                            q[3 if dx else 4] -= 0.02
                            if any(all(q[k] < o[k + 3] and o[k] < q[k + 3] for k in range(3)) for o, _ in s.koerper):
                                continue
                            if any(q[0] < e[4] and e[1] < q[3] and q[1] < e[5] and e[2] < q[4] and q[2] < e[6] and e[3] < q[5] for e in s.p["loecher"]):
                                continue
                            s.p["halter"].append([round(x, 3), round(y, 3), z, dx, dy])
                            s.koerper.append((q, "halterung"))
                            n += 1
                            break
        print(f"{s.n}: {n} Halterungen, {len(s.p['spanten'])} Spanten")


def strahl(s, x, y, dx, dy, z):
    r = s.ring(z, s.innen())
    best = None
    for i in range(8):
        (ax, ay), (bx, by) = r[i], r[(i + 1) % 8]
        ex, ey = bx - ax, by - ay
        det = dx * ey - dy * ex
        if abs(det) < 1e-9:
            continue
        t = ((ax - x) * ey - (ay - y) * ex) / det
        u = ((ax - x) * dy - (ay - y) * dx) / det
        if t > 0 and -1e-6 <= u <= 1 + 1e-6 and (best is None or t < best):
            best = t
    return best


# --- Sektionen --------------------------------------------------------------------------------------

Sektion("hangar", "laengs", (0, 0, 0), [[-9.6, 9.0, 5.4, 2.2, 0], [9.4, 9.0, 5.4, 2.2, 0]], [-9.2, -5.1, -1.7, 1.7, 6.2, 9.0], [-9.6, -5.1, -1.7, 1.7, 6.2, 9.4],
        spant_luecken=[[-1.7, 3, 3.0], [-1.7, 2, 3.0], [1.7, 3, 3.0], [1.7, 2, 3.0]], laengs=[[-1.2, 4.86], [1.2, 4.86], [-1.2, -4.86], [1.2, -4.86]])
Sektion("technik", "laengs", (-2.6, 0, 0), [[9.9, 7.0, 3.6, 1.4, 0], [22.0, 7.0, 3.6, 1.4, 0]], [10.3, 13.9, 17.8, 21.6], [9.9, 13.9, 17.8, 22.0], laengs=[[-2.4, 3.1], [1.0, 3.1], [-2.4, -3.1], [1.0, -3.1]])
Sektion("knoten", "laengs", (0, 0, 0), [[22.5, 4.0, 3.6, 1.3, 0], [30.4, 4.0, 3.6, 1.3, 0]], [22.9, 25.3, 28.8, 30.0], [22.5, 25.3, 28.8, 30.4])
Sektion("crew", "quer", (0, 0, -27), [[4.5, 2.9, 2.9, 1.1, 0], [12.4, 2.9, 2.9, 1.1, 0], [14.8, 8.0, 3.5, 1.5, 0], [25.6, 8.0, 3.5, 1.5, 0], [27.2, 7.0, 2.8, 1.3, 0]], [4.9, 8.6, 12.4, 14.8, 18.0, 20.6, 23.6, 25.6, 26.8],
        [4.5, 8.6, 12.4, 14.8, 18.0, 20.6, 23.6, 25.6, 27.2], feldmass=4.4)
Sektion("turm", "hoch", (0, 0, -27), [[4.1, 2.9, 2.9, 1.1, 0], [5.6, 2.9, 2.9, 1.1, 0], [7.2, 8.0, 8.0, 2.6, 0], [17.8, 8.0, 8.0, 2.6, 0], [19.2, 7.2, 7.2, 2.3, 0]], [4.5, 5.6, 7.2, 9.9, 13.4, 17.8, 18.8], [4.1, 5.6, 7.2, 9.9, 13.4, 17.8, 19.2], steg=0.5, feldmass=5.0)
Sektion("heck", "laengs", (0, 0, 0), [[-26.0, 6.6, 4.5, 1.9, 0], [-22.5, 7.6, 5.2, 2.1, 0], [-10.1, 8.4, 5.2, 2.1, 0]], [-25.6, -22.5, -18.9, -14.7, -10.5], [-26.0, -22.5, -18.9, -14.7, -10.1], steg=0.45, laengs=[[-1.6, 4.4], [1.6, 4.4], [-1.6, -4.4], [1.6, -4.4]])
Sektion("bug", "laengs", (0, 0, 0), [[30.9, 4.2, 3.8, 1.4, 0], [34.5, 5.4, 4.4, 1.7, 0], [48.0, 5.4, 4.4, 1.7, 0]], [31.3, 34.5, 37.9, 41.2, 44.6, 47.6], [30.9, 34.5, 37.9, 41.2, 44.6, 48.0], zw="",
        spant_ohne=[[44.6, [0]], [47.6, [0, 3]]], laengs_ohne=[[0, 41.2], [0, 44.6], [1, 41.2], [1, 44.6], [2, 44.6], [3, 44.6], [7, 44.6]])

# --- Raumkaesten ------------------------------------------------------------------------------------

G = 1.4
kasten("hangar", (-7.2, -3.7, -8.2, 7.2, 3.7, 8.2))
kasten("hangar", (-8.9, -2.7, -4.7, -7.2, 2.9, 4.7))
kasten("hangar", (-G, -G, -9.65, G, G, -8.2))
kasten("hangar", (3.25, 3.7, -5.75, 4.75, 5.3, -4.25))
kasten("technik", (-G, -G, -22.25, G, G, -9.65))
kasten("technik", (-7.8, -1.7, -20.7, -G, 1.7, -13.3))
kasten("knoten", (-G, -G, -24.6, G, G, -22.25))
kasten("knoten", (-2.4, -2.2, -29.4, 2.4, 2.2, -24.6))
kasten("knoten", (2.4, -G, -28.4, 4.25, G, -25.6))
kasten("knoten", (-G, 2.2, -28.4, G, 3.85, -25.6))
kasten("crew", (4.25, -G, -28.4, 15.2, G, -25.6))
kasten("crew", (15.2, -1.8, -33.2, 25.6, 1.8, -20.8))
kasten("crew", (21.25, 1.8, -31.75, 22.75, 3.4, -30.25))
kasten("turm", (-G, 3.85, -28.4, G, 7.8, -25.6))
kasten("turm", (-6.2, 7.8, -33.2, 6.2, 17.2, -20.8))
kasten("turm", (6.2, 10.7, -31.75, 7.9, 12.2, -30.25))
kasten("turm", (-2.75, 10.2, -20.8, -1.25, 11.7, -19.1))
kasten("turm", (1.4, 17.2, -31.7, 4.4, 19.1, -29.1))
# Schaechte im Freien, von einem Fachwerk gehalten
for b, ax in (((3.25, 5.3, -5.75, 4.75, 11.7, -4.25), 1), ((3.25, 10.2, -13.7, 4.75, 11.7, -5.75), 2), ((-2.75, 10.2, -13.7, 3.25, 11.7, -12.2), 0), ((-2.75, 10.2, -19.1, -1.25, 11.7, -13.7), 2),
              ((21.25, 3.4, -31.75, 22.75, 6.2, -30.25), 1), ((14.7, 4.7, -31.75, 21.25, 6.2, -30.25), 0), ((14.7, 6.2, -31.75, 16.2, 12.2, -30.25), 1), ((7.9, 10.7, -31.75, 14.7, 12.2, -30.25), 0)):
    kasten("", b)
    P["fachwerk"].append([*b, ax])

# --- Durchlaesse in der Huelle -------------------------------------------------------------------------

S["hangar"].loch((-9.2, -2.7, -4.7, -7, 2.9, 4.7), "backbord")
S["hangar"].loch((3.25, 5, -5.75, 4.75, 5.4, -4.25), "oben")
S["hangar"].loch((-G, -G, -9.4, G, G, -9), "bug")
S["technik"].loch((-G, -G, -10, G, G, -9.9), "heck")
S["technik"].loch((-G, -G, -22, G, G, -21), "bug")
S["knoten"].loch((-G, -G, -23, G, G, -22.5), "heck")
S["knoten"].loch((3, -G, -28.4, 4, G, -25.6), "steuerbord")
S["knoten"].loch((-G, 3, -28.4, G, 3.6, -25.6), "oben")
S["crew"].loch((4.5, -G, -28.4, 5, G, -25.6), "heck")
S["crew"].loch((21.25, 3, -31.75, 22.75, 3.5, -30.25), "oben")
S["turm"].loch((-G, 4.1, -28.4, G, 5, -25.6), "heck")
S["turm"].loch((7, 10.7, -31.75, 8, 12.2, -30.25), "steuerbord")
S["turm"].loch((-2.75, 10.2, -19.5, -1.25, 11.7, -19), "oben")
S["turm"].loch((1.4, 19, -31.7, 4.4, 19.2, -29.1), "bug")
D = 0.75
S["hangar"].loch((-D, -D, 9, D, D, 9.6), "heck")
S["heck"].loch((-D, -D, 10.1, D, D, 11), "bug")
S["bug"].p["kappen"][1] = None

# Kupplungsringe: Mitte, Achse. Dazu begehbare Durchstiege von Zwischenraum zu Zwischenraum.
P["kupplungen"] = [[0, 0, -9.65, 0], [0, 0, 9.85, 0], [0, 0, -22.25, 0], [4.25, 0, -27, 1], [0, 3.85, -27, 2], [0, 0, -30.65, 0]]
P["durchstiege"] = [["zw_heck1", -D, -D, 9.45, D, D, 10.25, "zw_hangar", "zw_heck"]]

# Wartungsluken: Name, Quader, Richtung in den Zwischenraum
for n, b, d in (("wl_hangar", (-6.4, 1.6, 8.0, -5.4, 2.6, 8.2), "heck"), ("wl_hangar2", (4.6, -3.7, -1.4, 5.6, -3.5, -0.4), "unten"), ("wl_technik", (-1.4, -0.5, -11.5, -1.2, 0.5, -10.5), "backbord"), ("wl_gang", (1.2, -0.5, -15.6, 1.4, 0.5, -14.6), "steuerbord"),
                ("wl_knoten", (-0.5, -2.2, -27.5, 0.5, -2.0, -26.5), "unten"), ("wl_crew", (16.6, -1.8, -24.0, 17.6, -1.6, -23.0), "unten"), ("wl_turm", (3.5, 7.8, -24.0, 4.5, 8.0, -23.0), "unten"), ("wl_lager", (-5.0, 1.5, -19.5, -4.0, 1.7, -18.5), "oben")):
    raum = {"wl_hangar": "hangar", "wl_hangar2": "hangar", "wl_knoten": "knoten", "wl_crew": "crew", "wl_turm": "reaktor", "wl_lager": "lager"}.get(n)
    weit = [*b] # etwas ueber die Aussenwand hinaus, damit auch sie offen ist
    ax = {"heck": 2, "bug": 2, "unten": 1, "oben": 1, "backbord": 0, "steuerbord": 0}[d]
    weit[ax if d in ("unten", "backbord", "bug") else ax + 3] += -0.12 if d in ("unten", "backbord", "bug") else 0.12
    P["luken"].append([n, *[round(v, 3) for v in weit], d] + ([raum] if raum else [])) # mit Raum: ein Deckel verschliesst die Luke
    ax = {"heck": 2, "bug": 2, "unten": 1, "oben": 1, "backbord": 0, "steuerbord": 0}[d]
    m = [(b[k] + b[k + 3]) / 2 for k in range(3)]
    sek = {"wl_hangar2": "hangar", "wl_gang": "technik", "wl_lager": "technik"}.get(n, n[3:])
    P["technik"].append(["f_wartungsluke", *m, 90 if ax == 1 else 0, 90 if ax == 0 else 0, 0, "", ""])
    aus = [*b]
    vor = -1 if d in ("unten", "backbord", "bug") else 1
    aus[ax if vor < 0 else ax + 3] += vor * 0.55
    aus[ax + 3 if vor < 0 else ax] = b[ax] if vor < 0 else b[ax + 3]
    S[sek].koerper.append((S[sek].quader(aus), "Luke " + n))

# --- Technik ------------------------------------------------------------------------------------------

teil("technik", "wr_wassertank", -6.4, -1.75, -12.22, 0, -90, 0, name="tank_u")
teil("technik", "wr_wassertank", -6.4, 1.75, -12.22, 0, -90, 0, name="tank_o")
teil("technik", "wr_schaltschrank", 2.6, 0.2, -10.45)
teil("technik", "f_rechner", 2.65, 0.0, -13.2, 0, 90, name="rechner")
teil("technik", "wr_druckflaschen", 3.35, -0.3, -16.9, 0, 90)
teil("technik", "wr_rohrverteiler", 3.3, -0.4, -19.8, 0, 90)
for z in (-15.5, -18.6):
    teil("technik", "wr_luftkanal", 2.75, 1.95, z)
for z in (-6.0, -2.9, 0.2, 3.3):
    teil("hangar", "wr_luftkanal", 3.5, -4.25, z)
for z in (-2.6, 0.5, 3.6):
    teil("hangar", "wr_luftkanal", 7.8, -1.0, z)
teil("hangar", "wr_druckflaschen", 7.85, 1.7, 0.4, 0, 90)
teil("hangar", "wr_rohrverteiler", 7.8, 1.6, 3.7, 0, 90)
teil("hangar", "wr_schaltschrank", 7.8, 0.6, -7.2, 0, 90)
teil("knoten", "wr_druckflaschen", -2.95, 0.0, -26.95, 0, -90)
teil("knoten", "wr_kabeltrommel", -2.6, 0.2, -23.6)
teil("knoten", "wr_filterkasten", 2.35, -0.4, -23.4)
for x in (6.7, 10.4):
    teil("crew", "wr_luftkanal", x, 1.79, -27.75, 0, 90)
for x in (16.4, 19.5):
    teil("crew", "wr_luftkanal", x, -2.28, -21.0, 0, 90)
teil("crew", "wr_filterkasten", 14.4, -0.6, -23.4, 0, -90)
teil("crew", "wr_schaltschrank", 14.55, 0.4, -31.0, 0, -90)
teil("crew", "wr_rohrverteiler", 26.05, 0.3, -24.0, 0, 90, pruefen=False)
teil("turm", "f_waermetauscher", -4.2, 9.6, -20.3, 0, 0)
teil("turm", "f_waermetauscher", 4.2, 9.6, -20.3, 0, 0)
for y in (9.4, 12.6, 15.8):
    teil("turm", "wr_luftkanal", 6.75, y, -22.3, 90, 0)
teil("turm", "wr_schaltschrank", 6.7, 14.6, -25.0, 0, 90)
teil("turm", "wr_druckflaschen", 6.75, 9.4, -26.5, 0, 90)
teil("heck", "tk_kugeltank", 0, 0, 15.6, name="kugel")
teil("heck", "f_pumpe", 0, -1.2, 21.2, name="pumpe")
teil("heck", "wr_schaltschrank", -3.4, 0.6, 20.5)
teil("heck", "wr_kabeltrommel", 3.2, -2.9, 20.4)
teil("heck", "f_schubgeruest", 0, 0, 24.0, pruefen=False)
for x in (-1, 1):
    for y in (-1, 1):
        P["technik"].append(["f_triebwerk", x * 3.4, y * 2.6, 28.45, 0, 0, 0, "", "heck"]) if (x, y) != (1, -1) else None
        P["module"].append({"name": f"tank_{'bs'[x > 0]}{'uo'[y > 0]}", "id": "f_tank", "titel": "Treibstofftank", "kg": 420, "wert": 260, "p": w((x * 6.0, y * 1.9, 15.6)), "rot": [0, 0, 0 if y > 0 else 180], "ecken": [[0, 1.6, 0.9], [0, 1.6, -0.9]], "halter": "f_halter_96", "info": "Speiste die Haupttriebwerke. Noch halb voll."})
        belegt("heck", "f_tank", [x * 6.0 - 1.05, y * 1.9 - 1.05, 13.5, x * 6.0 + 1.05, y * 1.9 + 1.05, 17.7])
# Bug: aufgerissene Frachtbucht
farben = ["rot", "gelb", "blau", "gelb", "rot", "blau", "rot", "gelb", "blau"]
k = 0
for z, reihe in ((-37.6, ((-2.7, 1.35), (0, 1.35), (2.7, 1.35), (-2.7, -1.35), (2.7, -1.35))), (-44.0, ((-2.7, 1.35), (-2.7, -1.35), (0, -1.35)))):
    for x, y in reihe:
        teil("bug", "ct_container_" + farben[k], x, y, z, 0, 180 * (k % 2))
        k += 1
teil("bug", "wr_kabeltrommel", -1.6, -1.4, -32.4)
teil("bug", "wr_druckflaschen", 1.6, 1.2, -31.7)

# --- Netz -----------------------------------------------------------------------------------------------

for n, r in (("akku", ("f_akkubank", (-3.35, -0.55, -10.5))), ("wasser", ("f_wasseraufbereiter", (-7.7, 0.0, -10.4)))):
    v = groesse(r[0], (0, 0, 0))
    q = r[1]
    belegt("technik", r[0], [q[0] - v[0] / 2, q[1] - v[1] / 2, q[2] - v[2] / 2, q[0] + v[0] / 2, q[1] + v[1] / 2, q[2] + v[2] / 2])

# Hauptstrang im Zwischenraum, von dort geht zu jedem Geraet ein eigener Abzweig durch die Wand. Jede Leitung endet an einem Geraet.
S_, D_, W_ = 1.62, 1.32, 0.98
Y, Z = 2.55, -25.0
r = 0.08
strom = lambda a, b, weg: leitung("strom", "s_" + a, "s_" + b, r, weg)
daten = lambda a, b, weg: leitung("daten", "d_" + a, "d_" + b, 0.05, weg)
wasser = lambda a, b, weg: leitung("wasser", "w_" + a, "w_" + b, r, weg)
strom("turm", "ecke", [(S_, 7.6, Z), (S_, Y, Z)])
strom("ecke", "gang", [(S_, Y, Z), (S_, Y, -24.4)])
strom("gang", "hinten", [(S_, Y, -24.4), (S_, Y, -21.2)])
strom("hinten", "mitte", [(S_, Y, -21.2), (S_, Y, -12.4)])
strom("mitte", "technik", [(S_, Y, -12.4), (S_, Y, -10.9)])
strom("technik", "hangar", [(S_, Y, -10.9), (S_, Y, -8.75)])
strom("hangar", "pumpe", [(S_, Y, -8.75), (S_, 4.2, -8.75), (S_, 4.2, 8.72), (S_, 3.3, 8.72), (S_, 3.3, 10.9), (4.92, 3.95, 12.6), (4.92, 3.95, 19.4), (1.9, 2.5, 20.6), (0.15, 1.0, 21.2), (0.15, -0.8, 21.2)])
strom("turm", "wand", [(S_, 7.6, Z), (-6.7, 7.6, -23.4), (-6.7, 9.2, -23.4)])
strom("wand", "v_reaktor", [(-6.7, 9.2, -23.4), (-6.7, 11.0, -23.4), (-5.98, 11.0, -23.4)])
strom("wand", "p_reaktor", [(-6.7, 9.2, -23.4), (-6.7, 9.2, -26.6), (-5.98, 9.2, -26.6)])
strom("gang", "v_knoten", [(S_, Y, -24.4), (S_, 0.2, -24.4), (S_, 0.2, -24.88)])
strom("ecke", "p_netz", [(S_, Y, Z), (S_, Y, -29.65), (0.4, Y, -29.65), (0.4, -0.9, -29.65), (0.4, -0.9, -29.1)])
strom("hinten", "p_luft", [(S_, Y, -21.2), (S_, 2.82, -21.2), (-2.6, 2.82, -21.2), (-2.6, -0.7, -21.2), (-2.6, -0.7, -20.42)])
strom("mitte", "v_gang_a", [(S_, Y, -12.4), (1.75, 0.05, -12.4), (1.12, 0.05, -12.4)])
strom("mitte", "rechner", [(S_, Y, -12.4), (2.8, 2.2, -13.2), (2.8, 1.12, -13.2)])
strom("technik", "akku", [(S_, Y, -10.9), (S_, 2.82, -10.9), (-3.35, 2.82, -10.9), (-3.35, 0.36, -10.5)])
strom("akku", "wasser", [(-3.35, 2.82, -10.9), (-7.7, 2.75, -10.9), (-7.7, 1.06, -10.5)])
strom("akku", "v_lager", [(-3.35, 2.82, -10.9), (-3.85, 2.4, -12.9), (-3.85, 0.4, -13.1), (-5.9, 0.4, -13.1), (-5.9, 0.4, -13.52)])
strom("hangar", "v_hangar", [(S_, Y, -8.75), (2.4, 1.8, -8.75), (2.4, 0.4, -8.75), (2.4, 0.4, -7.97)])
strom("ecke", "platte", [(S_, Y, Z), (2.72, Y, Z), (3.02, 1.8, Z), (8.55, 1.8, Z)])
strom("platte", "schwere_1", [(8.55, 1.8, Z), (8.55, 1.8, -28.7), (8.4, 0.0, -28.75), (8.4, 0.0, -28.17)])
strom("platte", "gang_b", [(8.55, 1.8, Z), (9.4, 1.8, Z)])
strom("gang_b", "v_gang_b", [(9.4, 1.8, Z), (9.4, 1.8, -25.2), (9.4, 0.05, -25.2), (9.4, 0.05, -25.88)])
strom("gang_b", "crew", [(9.4, 1.8, Z), (14.6, 1.8, Z)])
strom("crew", "v_crew", [(14.6, 1.8, Z), (14.6, 0.4, -24.7), (15.44, 0.4, -24.7)])
strom("crew", "schwere_2", [(14.6, 1.8, Z), (14.6, 2.4, Z), (17.8, 2.4, Z), (17.8, 2.4, -26.6), (17.8, 1.58, -26.6)])
strom("crew", "schwere_3", [(14.6, 1.8, Z), (14.3, 1.7, -24.6), (14.3, -2.35, -24.6), (14.3, -2.35, -28.0), (22.8, -2.35, -28.0), (22.8, -1.58, -28.0)])
daten("rechner", "mitte", [(2.5, 1.12, -13.05), (2.5, 2.25, -13.05), (D_, Y, -13.05)])
daten("mitte", "hinten", [(D_, Y, -13.05), (D_, Y, -21.2)])
daten("hinten", "p_luft", [(D_, Y, -21.2), (D_, 2.3, -21.2), (-2.1, 2.3, -21.2), (-2.1, -0.7, -21.2), (-2.1, -0.7, -20.42)])
daten("hinten", "ecke", [(D_, Y, -21.2), (D_, Y, Z)])
daten("ecke", "p_reaktor", [(D_, Y, Z), (D_, 7.35, Z), (-2.2, 7.35, Z), (-6.7, 7.35, -27.1), (-6.7, 8.9, -27.1), (-5.98, 8.9, -27.1)])
daten("ecke", "p_netz", [(D_, Y, Z), (D_, 2.3, Z), (1.85, 2.3, Z), (1.85, 2.3, -29.65), (-0.3, 2.3, -29.65), (-0.3, -0.9, -29.65), (-0.3, -0.9, -29.1)])
wasser("ab", "reaktor", [(-7.2, 1.06, -10.3), (-7.2, Y, -10.35), (W_, Y, -10.35), (W_, Y, Z), (W_, 7.1, Z), (W_, 7.1, -20.3), (W_, 17.7, -20.3), (W_, 17.7, -26.6), (0.4, 17.7, -26.6), (0.4, 14.1, -26.6)])
wasser("tank_o", "zu", [(-4.5, 1.75, -12.22), (-4.15, 1.75, -12.22), (-4.15, 1.75, -11.05), (-8.1, 1.75, -11.05), (-8.1, 1.06, -10.6)])
wasser("tank_u", "zu_u", [(-4.5, -1.75, -12.22), (-4.15, -1.75, -12.22), (-4.15, -1.75, -11.05), (-7.7, -1.75, -11.05), (-7.7, -1.06, -10.6)])
# Treibstoff: Kugeltank, Seitentanks, Pumpe, Ventil, Triebwerke. Eine Bunkerleitung laeuft unter dem Hangarboden nach vorn.
leitung("sprit", "kugel", "p_ein", 0.12, [an_kugel(-1.2, -1.2, 19.2), (-1.2, -1.2, 19.2), (-1.2, -1.2, 21.2), (-0.62, -1.2, 21.2)])
leitung("sprit", "p_aus", "v_ein", 0.12, [(0.62, -1.2, 21.2), (1.3, -1.2, 21.2), (1.3, 0, 21.2), (1.3, 0, 21.9)])
leitung("sprit", "v_aus", "tw", 0.12, [(1.3, 0, 22.4), (1.3, 0, 23.2)])
for n, x, y in (("tw_bo", -3.4, 2.6), ("tw_so", 3.4, 2.6), ("tw_bu", -3.4, -2.6)):
    leitung("sprit", "tw", n, 0.09, [(1.3, 0, 23.2), (x, y, 23.8), (x, y, 26.0)])
for sx, a in ((-1, "b"), (1, "s")):
    for sy, b in ((-1, "u"), (1, "o")):
        leitung("sprit", f"tank_{a}{b}", "kugel", 0.09, [(sx * 6.0, sy * 1.9, 13.3), (sx * 6.0, sy * 1.9, 12.5), (sx * 2.3, sy * 1.9, 12.5), an_kugel(sx * 2.3, sy * 1.9, 12.5)])
leitung("sprit", "bunker", "kugel", 0.1, [(-9.3, -1.2, -16.4), (-8.35, -1.2, -16.4), (-8.35, -2.35, -16.4), (-3.3, -2.35, -16.4), (-3.3, -2.35, -8.75), (-3.3, -4.2, -8.75), (-3.3, -4.2, 8.72), (-3.3, -3.9, 11.0), (-3.3, -3.9, 13.4), (-2.05, -2.5, 13.4), an_kugel(-2.05, -2.5, 13.4)])

g = P["geraete"]
g += [
    {"n": "reaktor", "t": "Reaktor", "ist": "reaktor", "gibt": {"strom": "s_turm"}, "braucht": {"wasser": "w_reaktor"}, "geduld": 40.0},
    {"n": "akku", "t": "Akkubank", "teil": ["f_akkubank", -3.35, -0.55, 10.5, 0, 0, 0], "raum": "zw_technik", "gibt": {"strom": "s_akku"}, "faecher": {"id": "batteriekern", "p": [[-0.8, 0.15, -0.05], [0, 0.15, -0.05], [0.8, 0.15, -0.05]], "voll": 1}},
    {"n": "wassertank_o", "t": "Wassertank", "steht": "tank_o", "gibt": {"wasser": "w_tank_o"}},
    {"n": "wassertank_u", "t": "Wassertank", "steht": "tank_u", "gibt": {"wasser": "w_tank_u"}},
    {"n": "zulauf", "t": "Zulauf", "leitet": {"wasser": ["w_zu", "w_zu_u"]}},
    {"n": "wasser", "t": "Wasseraufbereiter", "teil": ["f_wasseraufbereiter", -7.7, 0.0, 10.4, 0, 0, 0], "raum": "zw_technik", "gibt": {"wasser": "w_ab"}, "braucht": {"strom": "s_wasser", "wasser": "w_zu"}},
    {"n": "rechner", "t": "Bordrechner", "steht": "rechner", "gibt": {"daten": "d_rechner"}, "braucht": {"strom": "s_rechner"}},
    {"n": "kugel", "t": "Haupttank", "steht": "kugel", "gibt": {"sprit": "kugel"}},
    {"n": "pumpe", "t": "Treibstoffpumpe", "steht": "pumpe", "braucht": {"strom": "s_pumpe"}, "leitet": {"sprit": ["p_ein", "p_aus"]}},
    {"n": "ventil", "t": "Absperrventil", "teil": ["f_ventil", 1.3, 0, -22.15, 0, 0, 0], "raum": "zw_heck", "leitet": {"sprit": ["v_ein", "v_aus"]}, "pult": "ventil"},
]
for n in ("bu", "bo", "su", "so"):
    g.append({"n": "tank_" + n, "t": "Treibstofftank", "gibt": {"sprit": "tank_" + n}, "ist": "tank_" + n})
for n, t, _, licht in (("hangar", "Verteiler Hangar", "", ["hangar", "s2a", "s2b", "s2c", "s2d"]), ("gang_a", "Verteiler Gang A", "", ["gang_a"]), ("lager", "Verteiler Lager", "", ["lager"]), ("knoten", "Verteiler Knoten", "", ["knoten", "steig"]),
                          ("gang_b", "Verteiler Gang B", "", ["gang_b"]), ("crew", "Verteiler Crewdeck", "", ["crew", "s1a", "s1b", "s1c", "s1d"]), ("reaktor", "Verteiler Reaktorraum", "", ["reaktor"])):
    g.append({"n": "v_" + n, "t": t, "ding": ["f_verteiler", n], "braucht": {"strom": "s_v_" + n}, "licht": licht})
g += [{"n": "schwere_%d" % k, "t": "Schwerkraftplatte", "ist": "schwere_%d" % k, "braucht": {"strom": "s_schwere_%d" % k}} for k in (1, 2, 3)]
g += [
    {"n": "p_reaktor", "t": "Reaktorpult", "ding": ["f_reaktorpult", "reaktor"], "pult": "schalter", "steuert": ["reaktor"], "braucht": {"strom": "s_p_reaktor", "daten": "d_p_reaktor"}},
    {"n": "p_luft", "t": "Luftpult", "ding": ["f_luftpult", "lager"], "pult": "schalter", "steuert": ["wasser"], "braucht": {"strom": "s_p_luft", "daten": "d_p_luft"}},
    {"n": "p_netz", "t": "Netzpult", "ding": ["f_netzpult", "knoten"], "pult": "netz", "braucht": {"strom": "s_p_netz", "daten": "d_p_netz"}},
]
def im_kasten(q):
    return any(all(b[k] <= q[k] <= b[k + 3] for k in range(3)) for b in P["kaesten"])


def im_rumpf(q):
    return next((s.n for s in S.values() if s.zw and s.drin(s.lokal(q), 0.0)), "")


P["durchfuehrungen"] = []
for m, a, b, rad, weg in P["leitungen"]:
    for p, q in zip(weg, weg[1:]):
        p, q = (p[0], p[1], -p[2]), (q[0], q[1], -q[2])
        n = max(2, int(math.dist(p, q) / 0.02))
        war = None
        for k in range(n + 1):
            at = [p[i] + (q[i] - p[i]) * k / n for i in range(3)]
            ist = (im_kasten(at), im_rumpf(at))
            if war is not None and ist != war:
                ax = max(range(3), key=lambda i: abs(q[i] - p[i]))
                at[ax] += 0.1 * (1 if (q[ax] > p[ax]) == ist[0] else -1) if ist[0] != war[0] else 0
                P["durchfuehrungen"].append([*[round(v, 3) for v in at], ax, "" if im_kasten(at) and ist[0] == war[0] else ""])
            war = ist
print(len(P["durchfuehrungen"]), "Durchfuehrungen,", len(P["leitungen"]), "Leitungen")
# Regel aus dem Bauplan: jede Leitung hat eine Quelle und einen Verbraucher
nutzt = {}
for q in g:
    for art in ("gibt", "braucht"):
        for m, x in q.get(art, {}).items():
            nutzt.setdefault(x, set()).add(art)
    for m, x in q.get("leitet", {}).items():
        for e in x:
            nutzt.setdefault(e, set()).add("leitet")
grad = {}
for m, a, b, rad, weg in P["leitungen"]:
    for e in (a, b):
        grad[e] = grad.get(e, 0) + 1
for e, n in grad.items():
    if n == 1 and e not in nutzt and e not in ("bunker", "tw_bo", "tw_so", "tw_bu"):
        melde(f"Leitung endet bei {e} ohne Geraet")
for x in nutzt:
    if x not in grad:
        melde(f"Anschluss {x} hat keine Leitung")

halterungen()
# Das Heck hat keinen Raum. Dort haelt der Kugeltank das Gerippe.
S["heck"].p["halter"] = [[0, 3.98, -14.7, 0, 1], [0, -3.98, -14.7, 0, -1], [0, 2.4, -18.9, 0, 1], [0, -2.4, -18.9, 0, -1]]

# --- Schaeden: fehlende und aufgerissene Felder [Seite, s-Anfang, Nummer] ------------------------------------------

S["hangar"].p["fehlt"] = [[1, -9.6, 2], [6, 1.7, 0]]
S["hangar"].p["riss"] = [[7, -5.1, 0], [3, 6.2, 0], [5, -1.7, 1]]
S["technik"].p["fehlt"] = [[7, 17.8, 0]]
S["technik"].p["riss"] = [[1, 13.9, 1], [3, 9.9, 0]]
S["knoten"].p["fehlt"] = [[4, 25.3, 0]]
S["crew"].p["fehlt"] = [[1, 8.6, 0], [5, 18.0, 0]]
S["crew"].p["riss"] = [[7, 20.6, 0], [1, 14.8, 1], [3, 23.6, 0]]
S["turm"].p["fehlt"] = [[3, 13.4, 0], [5, 9.9, 0]]
S["turm"].p["riss"] = [[7, 7.2, 0], [1, 13.4, 1], [2, 9.9, 0]]
S["heck"].p["fehlt"] = [[1, -18.9, 0], [7, -18.9, 0]]
S["heck"].p["riss"] = [[3, -14.7, 0], [5, -22.5, 1], [0, -14.7, 0]]
b = S["bug"]
bleibt = {(3, 30.9), (4, 30.9), (5, 30.9), (6, 30.9), (7, 30.9), (3, 34.5), (4, 34.5), (5, 34.5), (4, 37.9)}
for z in b.p["felder"][:-1]:
    for i in range(8):
        for j in range(4):
            if (i, z) not in bleibt:
                b.p["fehlt"].append([i, z, j])
b.p["riss"] = [[2, 30.9, 0], [3, 37.9, 0], [6, 34.5, 0]]
b.p["fehlt"] = [q for q in b.p["fehlt"] if q not in b.p["riss"]]
for s in S.values():
    for art in ("fehlt", "riss"):
        for i, z, j in s.p[art]:
            if z not in s.p["felder"]:
                melde(f"{s.n}: kein Feld bei {z}")
S["hangar"].p["streifen"] = [[i, -9.6] for i in (0, 2, 3, 4, 6, 7)]
S["heck"].p["streifen"] = [[i, -14.7] for i in (0, 2, 3, 4, 6, 7)]
S["crew"].p["streifen"] = [[i, 23.6] for i in range(8)]

# --- Anbauten: Modell, Sektion, Seite, Ort auf der Achse, quer, Drehung um die Senkrechte ---------------------------------

P["anbau"] = [
    ["namensschild", "hangar", 2, 0.4, 0, 0], ["namensschild", "hangar", 7, -0.6, 0.6, 0], ["dockingkragen", "technik", 3, 15.9, 0, 0], ["lukenfeld", "heck", 3, -16.8, 0, 0],
    ["radiator", "turm", 3, 12.6, 0, "achse"], ["radiator", "turm", 7, 12.6, -2.4, "achse"],
    ["radiator", "crew", 1, 20.4, -3.3, "achse"], ["bruecke", "turm", 5, 13.6, 0, "achse"], ["sensorturm", "turm", "bug", 0, (-3.6, 3.4), 0], ["rohrfeld", "technik", 5, 15.9, -1.5, 0], ["rohrfeld", "heck", 1, -14.4, 3.2, 0],
    ["dockingkragen", "crew", "bug", 0, (0, 0), 0], ["lukenfeld", "crew", 5, 23.0, 3.0, 0], ["f_poslampe_rot", "hangar", 3, -8.4, 0, 0], ["f_poslampe_gruen", "crew", "bug", 0, (4.6, 0.6), 0],
]
P["treibgut"] = [["ct_container_gelb", "Frachtcontainer", 2600, 180, [4.6, -5.5, 57.0], [20, 35, 60]], ["ct_container_kuehl", "Kühlcontainer", 2900, 240, [-8.5, 4.5, 61.5], [65, 10, 25]], ["f_triebwerk", "Haupttriebwerk", 3200, 650, [9.5, -7.5, -37.5], [25, 40, 10]]]

raum = 14 * 7 * 16 + 12 * 9 * 12 + 10 * 3.2 * 12 + 6 * 3 * 7 + 2.4 * 2.4 * (16 + 12.4 + 5.2) + 4.4 * 4 * 4.4 + 1.1 * 1.1 * 47
huelle = 0
for s in S.values():
    if s.n == "bug":
        continue
    f = s.p["form"]
    for a, c in zip(f, f[1:]):
        fl = lambda q: 4 * q[1] * q[2] - 2 * q[3] ** 2
        huelle += (fl(a) + fl(c)) / 2 * (c[0] - a[0])
print(f"Raeume {raum:.0f} m3 in {huelle:.0f} m3 Rumpf: {100 * raum / huelle:.0f} %")
json.dump(P, open("data/schiffe/wrack.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)
print(f"{fehler} Beanstandungen")

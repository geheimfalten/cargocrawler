"""Risszeichnungen zur Geschichte der Anselm Frey, massstaeblich aus den Bauplaenen.   python tools/riss_story.py
Liest world/level.gd (Raeume), data/schiffe/wrack.json und eigner.json, schreibt docs/story/anselm_frey.html."""
import json, re
from html import escape as E

W = json.load(open("data/schiffe/wrack.json", encoding="utf-8"))
EI = json.load(open("data/schiffe/eigner.json", encoding="utf-8"))
ZELLEN = []
for m in re.finditer(r'_cell\("(\w+)", Vector3\(([^)]*)\), Vector3\(([^)]*)\), "(\w+)"', open("world/level.gd", encoding="utf-8").read()):
    ZELLEN.append((m[1], [float(v) for v in m[2].split(",")], [float(v) for v in m[3].split(",")], m[4]))
for q in W["luken"]:
    ZELLEN.append((q[0], [q[1], q[2], q[3]], [q[4], q[5], q[6]], "luke"))
Z = {n: (a, b) for n, a, b, _ in ZELLEN}

INK, STAHL, HUELLE, WEG, NEU = "#15232c", "#6f8796", "#d3dcde", "#00796b", "#a3307f"
FARBE = {"strom": "#d99a10", "wasser": "#2f84cc", "sprit": "#cf3f30", "daten": "#7b8790"}
GRUND = {"hangar": "#dfe3d3", "gang": "#dde4e6", "lager": "#e6e0cd", "crew": "#f0e2c6", "reaktor": "#cfe6ea", "schacht": "#e3e6e6", "tuer": "#f7f8f7", "luke": "#f7f8f7"}


class Blatt:
    def __init__(s, sicht, u0, u1, v0, v1, breit=1500):
        s.k = (breit - 40) / (u1 - u0); s.u0, s.v1 = u0, v1
        s.b, s.h = breit, (v1 - v0) * s.k + 40
        s.sicht = sicht; s.o = []
    def p(s, x, y, z):
        u, v = {"seite": (-z, y), "oben": (-z, x), "quer": (x, -z), "eigen": (z, y), "heck": (-x, y)}[s.sicht]
        return 20 + (u - s.u0) * s.k, 20 + (s.v1 - v) * s.k
    def add(s, t): s.o.append(t)
    def kasten(s, a, b, fill, stroke=INK, w=2.0, dash="", rx=0, op=1):
        x0, y0 = s.p(*a); x1, y1 = s.p(*b)
        s.add(f'<rect x="{min(x0,x1):.1f}" y="{min(y0,y1):.1f}" width="{abs(x1-x0):.1f}" height="{abs(y1-y0):.1f}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{w}"' + (f' stroke-dasharray="{dash}"' if dash else "") + (f' opacity="{op}"' if op != 1 else "") + "/>")
    def viel(s, pts, fill, stroke=INK, w=2.0, dash=""):
        s.add(f'<polygon points="{" ".join("%.1f,%.1f" % s.p(*q) for q in pts)}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linejoin="round"' + (f' stroke-dasharray="{dash}"' if dash else "") + "/>")
    def zug(s, pts, farbe, w, dash="", halo=False, ende=""):
        d = "M" + " L".join("%.1f %.1f" % s.p(*q) for q in pts)
        if halo: s.add(f'<path d="{d}" fill="none" stroke="#fff" stroke-width="{w+6}" stroke-linejoin="round" stroke-linecap="round" opacity=".9"/>')
        s.add(f'<path d="{d}" fill="none" stroke="{farbe}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"' + (f' stroke-dasharray="{dash}"' if dash else "") + (f' marker-end="url(#{ende})"' if ende else "") + "/>")
    def rohr(s, medium, pts, w=7):
        s.zug(pts, INK, w + 2.4); s.zug(pts, FARBE[medium], w)
    def kreis(s, at, r, fill, stroke=INK, w=2.0, dash=""):
        x, y = s.p(*at)
        s.add(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r*s.k:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{w}"' + (f' stroke-dasharray="{dash}"' if dash else "") + "/>")
    def ding(s, at, g, fill="#93a58c", neu=False):
        s.kasten([at[k] - g[k] / 2 for k in range(3)], [at[k] + g[k] / 2 for k in range(3)], "#fff" if neu else fill, NEU if neu else INK, 2.4 if neu else 1.8, "7 5" if neu else "", 3)
    def text(s, x, y, t, unter="", an="start", farbe=INK, z=21):
        s.add(f'<text x="{x:.1f}" y="{y:.1f}" text-anchor="{an}" font-size="{z}" font-weight="600" fill="{farbe}" class="t">{E(t)}</text>')
        if unter: s.add(f'<text x="{x:.1f}" y="{y+21:.1f}" text-anchor="{an}" font-size="17" fill="{farbe if farbe != INK else "#4b5d68"}" class="t">{E(unter)}</text>')
    def raum(s, at, t, farbe="#4b5d68"):
        x, y = s.p(*at); s.text(x, y, t, an="middle", farbe=farbe, z=19)
    def schild(s, at, dx, dy, t, unter="", neu=False):
        x, y = s.p(*at); f = NEU if neu else INK
        s.add(f'<path d="M{x:.1f} {y:.1f} L{x+dx:.1f} {y+dy:.1f}" stroke="#fff" stroke-width="5"/><path d="M{x:.1f} {y:.1f} L{x+dx:.1f} {y+dy:.1f}" stroke="{f}" stroke-width="1.8"/><circle cx="{x:.1f}" cy="{y:.1f}" r="4.5" fill="{f}" stroke="#fff" stroke-width="1.5"/>')
        rechts = dx >= 0
        s.text(x + dx + (7 if rechts else -7), y + dy + (4 if dy > 0 else -8 if unter else 5) + (12 if dy > 0 else 0) - (0 if not unter or dy > 0 else 10), t, unter, "start" if rechts else "end", f)
    def station(s, at, n, dx=0, dy=0, teil=False):
        x, y = s.p(*at); x += dx; y += dy
        s.add(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="19" fill="{WEG if not teil else "#ee7d1a"}" stroke="#fff" stroke-width="3"/><text x="{x:.1f}" y="{y+7.5:.1f}" text-anchor="middle" font-size="21" font-weight="700" fill="{"#fff" if not teil else INK}">{n}</text>')
    def bruch(s, at):
        x, y = s.p(*at)
        s.add(f'<path d="M{x-13} {y-13} L{x+13} {y+13} M{x+13} {y-13} L{x-13} {y+13}" stroke="#fff" stroke-width="9"/><path d="M{x-13} {y-13} L{x+13} {y+13} M{x+13} {y-13} L{x-13} {y+13}" stroke="{NEU}" stroke-width="5"/>')
    def massstab(s, m):
        y = s.h - 16; x = s.b - 30 - m * s.k; t = m * s.k / 5
        for i in range(5): s.add(f'<rect x="{x+i*t:.1f}" y="{y-9}" width="{t:.1f}" height="9" fill="{INK if i%2==0 else "#fff"}" stroke="{INK}" stroke-width="1.5"/>')
        s.text(x - 10, y, f"{m} m", an="end", z=18)
    def svg(s, titel):
        return f'<div class="riss"><svg viewBox="0 0 {s.b} {s.h:.0f}" role="img" aria-label="{E(titel)}" style="min-width:min({s.b}px,900px)"><defs><marker id="pf" viewBox="0 0 10 10" refX="7" refY="5" markerWidth="3.6" markerHeight="3.6" orient="auto"><path d="M0 0L10 5L0 10z" fill="{WEG}"/></marker></defs>{"".join(s.o)}</svg></div>'


def huelle(b, namen):
    """Umriss und Gerippe der Sektionen in der Ansicht des Blatts."""
    for d in W["sektionen"]:
        if d["name"] not in namen: continue
        lx, _, lz, _, ry, _ = d["lage"]; rx = d["lage"][3]
        def ort(q, x, y, f):   # Bauplan -> Welt (z zeigt im Spiel nach hinten)
            if rx: return (x, f, lz + y) 
            if ry: return (f, y, lz + x)
            return (lx + x, y, -f)
        f = d["form"]
        achse = 1 if (b.sicht == "seite" and not rx) or (b.sicht == "heck") else 0
        def rand(q, sg):
            if b.sicht == "seite" and not rx: return ort(q, 0, sg * q[2], q[0])
            if b.sicht == "seite": return ort(q, 0, sg * q[2], q[0])
            return ort(q, sg * q[1], 0, q[0])
        if b.sicht in ("oben", "quer") and rx:   # Turm von oben: Achteck
            r = f[2][1]; c = f[2][3]
            b.viel([(x, 0, lz + y) for x, y in [(-r + c, -r), (r - c, -r), (r, -r + c), (r, r - c), (r - c, r), (-r + c, r), (-r, r - c), (-r, -r + c)]], "none", STAHL, 3, "12 7"); continue
        bug = d["name"] == "bug"
        b.viel([rand(q, 1) for q in f] + [rand(q, -1) for q in reversed(f)], "none" if bug else HUELLE, STAHL if bug else INK, 2.4 if bug else 3.2, "10 7" if bug else "")
        for sp in d["spanten"]:
            q = min(f, key=lambda e: abs(e[0] - sp)); i = [e for e in f if e[0] <= sp]; j = [e for e in f if e[0] >= sp]
            if i and j and i[-1][0] != j[0][0]:
                t = (sp - i[-1][0]) / (j[0][0] - i[-1][0]); q = [i[-1][k] + (j[0][k] - i[-1][k]) * t for k in range(5)]
            q = [sp] + list(q[1:])
            b.zug([rand(q, .97), rand(q, -.97)], STAHL, 6 if not bug else 3)


def raeume(b, namen, wand=5, nurkontur=()):
    for n, a, c, art in ZELLEN:
        if n in namen: b.kasten(a, c, GRUND.get(art, "#e8ebea"), INK, wand if art not in ("tuer", "luke") else 2.2)
        elif n in nurkontur: b.kasten(a, c, "none", STAHL, 2.4, "9 6")


def leitungen(b, wahl, w=6, ab=None, bis=None):
    for m, von, zu, r, pts in W["leitungen"]:
        if (von, zu) in wahl or zu in wahl or von in wahl:
            q = [(x, y, -z) for x, y, z in pts]
            if ab is not None: q = [k for k in q if ab <= -k[2] <= bis]
            if len(q) > 1: b.rohr(m, q, w)


BL = []
SEITE = ["hangar", "tuer1", "gang_a", "tuer2", "knoten", "tuer5", "steig", "tuer6", "reaktor"]

# 1 Uebersicht -----------------------------------------------------------------------------------------------
b = Blatt("seite", -31, 49, -9.5, 21)
huelle(b, ["hangar", "technik", "knoten", "turm", "heck", "bug"])
raeume(b, SEITE + ["s2a", "s2b", "s2c", "s2d", "leck"], 3.6)
b.kasten((-7.6, -1.5, -20.5), (-1.6, 1.5, -13.5), "none", STAHL, 2.4, "9 6")
b.kreis((0, 0, 15.6), 3.4, "#f1efe2"); b.ding((0, -1.2, 21.2), (1.4, 1, 1.4))
for y in (2.6, -2.6): b.viel([(0, y + .7, 26), (0, y + 1.5, 29.6), (0, y - 1.5, 29.6), (0, y - .7, 26)], "#a89f97")
b.kasten((-1, 11.6, -28.1), (1, 14.2, -25.9), "#8fd9e6", INK, 2.4)
for von, zu in (("s_turm", "s_ecke"), ("s_ecke", "s_gang"), ("s_gang", "s_hinten"), ("s_hinten", "s_mitte"), ("s_mitte", "s_technik"), ("s_technik", "s_hangar"), ("s_hangar", "s_pumpe"), ("w_ab", "w_reaktor")): leitungen(b, [(von, zu)], 4)
b.raum((0, 1.9, 0), "Hangar"); b.raum((0, 9.0, -30.0), "Reaktorturm"); b.raum((0, -5.9, 18), "Heck"); b.raum((0, -.2, -40), "Bug, aufgerissen")
b.raum((0, -2.9, -16), "Gang A und Lager"); b.raum((0, 1.0, -27.9), "Knoten")
b.zug([(0, -.4, 3), (0, -.4, -26), (0, 9.8, -26)], WEG, 6, halo=True, ende="pf"); b.zug([(0, -1.4, 3), (0, -1.4, 9.6), (0, -3.9, 13), (0, -3.9, 19.5), (0, -2.2, 21.4), (0, -2.6, 25)], WEG, 6, halo=True, ende="pf")
b.station((0, -.9, 3), "A"); b.station((0, 6.2, -26), "B"); b.station((0, -3.9, 17), "D")
b.zug([(0, -1.5, -27.6), (0, -5.0, -27.6)], WEG, 6, halo=True); b.station((0, -5.6, -27.6), "C"); b.text(*[v + d for v, d in zip(b.p(0, -5.6, -27.6), (30, 32))], "Crewdeck, liegt hinter dem Knoten"); b.massstab(10)
BL.append(b.svg("Längsschnitt durch das Wrack"))

# A Hangar ---------------------------------------------------------------------------------------------------
b = Blatt("seite", -11, 13, -6.9, 7.2)
huelle(b, ["hangar", "technik"]); raeume(b, ["hangar", "tuer1", "gang_a", "luke3", "s2a", "wl_hangar", "wl_hangar2"], 7)
b.kasten((0, -2.5, -4.5), (0, 2.7, 4.5), "#c9d3cd", STAHL, 2.4, "9 6"); b.raum((0, 2.0, 3.0), "Hangartor, dahinter")
b.kasten((2.6, -3.2, 3.6), (6.4, .2, 7.4), "none", "#d0632f", 4); b.raum((0, -2.0, 5.5), "Bergenetz", "#a04417")
for x in range(1, 5): b.zug([(0, -3.2 + x * .68, 3.6), (0, -3.2 + x * .68, 7.4)], "#d0632f", 1.2); b.zug([(0, -3.2, 3.6 + x * .76), (0, .2, 3.6 + x * .76)], "#d0632f", 1.2)
b.ding((0, 1.2, 3.4), (1.6, 1.5, 2.0), "#a8c3cf"); b.ding((0, -.6, -1.8), (.9, 1.0, 1.7), "#f1efe2")
b.kasten((0, -.96, -8.3), (0, .96, -8.1), "#a5552c", INK, 2.5); b.ding((0, .4, -7.8), (.5, .8, .25), "#d99a10")
leitungen(b, [("s_technik", "s_hangar"), ("s_hangar", "s_v_hangar")]); leitungen(b, [("s_hangar", "s_pumpe")], ab=-9, bis=9.4); leitungen(b, [("bunker", "kugel")], ab=-9.4, bis=9)
b.zug([(0, .2, -3.0), (0, 1.0, .6), (0, 1.0, 2.2)], WEG, 7, halo=True); b.zug([(0, .2, -3.0), (0, -.1, -7.4), (0, -.1, -10.8)], WEG, 7, halo=True, ende="pf")
b.zug([(0, 2.6, -4.6), (0, 3.6, -5), (0, 6.7, -5)], WEG, 4.5, "12 9", True, "pf"); b.zug([(0, -2.4, -.6), (0, -4.2, -.9), (0, -4.5, 4.0)], WEG, 4.5, "12 9", True, "pf")
b.station((0, .2, -3.0), 1); b.station((0, -.1, -7.2), 2); b.station((0, 1.2, 3.4), "F", 0, 0, True)
b.schild((0, 1.8, 3.7), 60, -165, "Cockpitkanzel", "vier Halterungen"); b.schild((0, -.6, -8.3), -60, 150, "Zugerostete Tür", "drei Scharniere")
b.schild((0, -4.2, 1.5), -60, 105, "Bunkerleitung", "steht noch unter Druck"); b.schild((0, -.9, -1.8), 50, 95, "Kleiner Tank", "noch leer"); b.schild((0, 5.0, -5), 60, -20, "Schacht zum Turm"); b.massstab(5)
BL.append(b.svg("Schnitt durch den Hangar"))

# B Kaltstart ------------------------------------------------------------------------------------------------
b = Blatt("seite", 3.4, 43, -6.2, 20)
huelle(b, ["technik", "knoten", "turm"]); raeume(b, [n for n in SEITE if n != "hangar"] + ["s2c", "s2d", "luke4", "wl_technik", "wl_turm", "wl_knoten", "leck"], 6)
b.kasten((-7.6, -1.5, -20.5), (-1.6, 1.5, -13.5), "#e6e0cd", INK, 3, "11 6"); b.raum((0, .95, -17), "Lager, hinter Gang A")
b.ding((-3.35, -.55, -10.5), (2.4, 1.6, 1.0), "#6e9a74"); b.ding((-2.35, -.6, -20.0), (.8, 1.1, .5), "#b9c6bd"); b.ding((0, -.95, -28.8), (.9, 1.2, .5), "#b9c6bd")
b.ding((-5.58, 8.75, -27.2), (.6, 1.3, .9), "#b9c6bd"); b.kasten((-1, 11.6, -28.1), (1, 14.2, -25.9), "#8fd9e6", INK, 3); b.kasten((0, 11.1, -29.4), (0, 11.4, -24.6), "#d9b44a", INK, 1.6)
b.ding((-7.7, 0.1, -10.0), (.9, 2.1, .4), "#7fb0cf")
leitungen(b, [("s_turm", "s_ecke"), ("s_ecke", "s_gang"), ("s_gang", "s_hinten"), ("s_hinten", "s_mitte"), ("s_mitte", "s_technik"), ("s_technik", "s_akku"), ("s_ecke", "s_p_netz"), ("s_turm", "s_wand"), ("s_wand", "s_p_reaktor"), ("d_mitte", "d_hinten"), ("d_hinten", "d_ecke"), ("w_ab", "w_reaktor")], 6)
b.zug([(0, -.35, -8.2), (0, -.35, -10.9)], WEG, 7, halo=True)
b.zug([(0, -.35, -10.9), (0, -.35, -18.4), (0, -.35, -26.6), (0, -.35, -27), (0, 9.4, -27), (0, 9.4, -24.4), (0, 7.4, -23.5), (0, 7.4, -21.1), (0, 11.9, -20.9)], WEG, 7, halo=True)
b.zug([(0, 10.3, -21.6), (0, 10.3, -28.2)], WEG, 7, halo=True)
b.bruch((0, 12.4, -20.3))
b.station((0, -.35, -9.4), 1); b.station((0, -.35, -17.4), 2); b.station((0, -.35, -26.2), 3); b.station((0, 5.0, -27), 4); b.station((0, 11.0, -20.85), 5, 6); b.station((0, 10.3, -28.4), 6); b.station((-3.35, -.95, -10.6), "F", 14, 26, True)
b.schild((0, 12.4, -20.3), -110, -60, "Bruch im Kühlwasser", "neu zu setzen", True); b.schild((0, 13.4, -26.6), 245, -110, "Reaktor", "läuft ohne Wasser 40 Sekunden"); b.schild((0, 9.1, -27.5), 235, 40, "Reaktorpult", "B: ein und aus")
b.schild((0, -1.2, -28.9), 190, 60, "Netzpult", "zeigt Bruchstellen als Marken"); b.schild((0, -.9, -20.0), 40, 160, "Luftpult", "schaltet den Aufbereiter"); b.schild((0, -.6, -10.2), -10, 185, "Akkubank", "ein einziger Batteriekern")
b.schild((0, 11.0, -12.9), -40, 75, "Wartungsschacht 2", "Umweg vom Hangardach"); b.schild((0, 2.55, -15.0), -60, -150, "Hauptstrang", "Strom, Daten, Kühlwasser"); b.massstab(5)
BL.append(b.svg("Schnitt durch Technik, Knoten und Reaktorturm"))

# C Crewdeck -------------------------------------------------------------------------------------------------
b = Blatt("quer", -3.5, 32.5, 17.6, 36.4)
huelle(b, ["crew"])
raeume(b, ["knoten", "tuer3", "gang_b", "tuer4", "crew", "wl_crew"], 7, ["s1b", "s1d", "luke1"])
b.kasten((8.4 - .85, 0, -28.2), (8.4 + .85, 0, -27.9), "#8fa3ad"); b.kasten((17.8 - .85, 0, -27.2), (17.8 + .85, 0, -26.0), "#8fa3ad"); b.kasten((22.8 - .85, 0, -28.6), (22.8 + .85, 0, -27.4), "#8fa3ad")
b.ding((24.95, .55, -25.2), (.5, .4, .8), "#a8c3cf"); b.ding((9.4, 0, -25.95), (.8, .8, .25), "#d99a10"); b.ding((15.6, 0, -24.7), (.25, .8, .8), "#d99a10")
b.ding((19.9, 0, -21.5), (1.0, 1.4, .7), neu=True); b.ding((15.75, 0, -28.6), (.4, .4, .4), neu=True); b.zug([(15.95, 0, -28.6), (16.3, 0, -28.6), (16.3, 0, -21.5), (19.4, 0, -21.5)], NEU, 3, "7 5")
leitungen(b, [("s_ecke", "s_platte"), ("s_platte", "s_schwere_1"), ("s_platte", "s_gang_b"), ("s_gang_b", "s_v_gang_b"), ("s_gang_b", "s_crew"), ("s_crew", "s_schwere_2"), ("s_crew", "s_v_crew")], 6)
b.zug([(0, 0, -27), (6, 0, -26.5), (8.4, 0, -26.4), (11, 0, -26.8), (16.6, 0, -27.6), (18.6, 0, -23.4), (20.0, 0, -22.4)], WEG, 7, halo=True); b.zug([(20.0, 0, -22.4), (22.6, 0, -24.4), (24.3, 0, -25.2)], WEG, 7, halo=True, ende="pf")
b.zug([(5.5, 0, -32.0), (14, 0, -31), (21.9, 0, -31), (23.6, 0, -29.6), (24.7, 0, -26.1)], WEG, 4.5, "12 9", True, "pf")
b.station((0, 0, -27), 1); b.station((8.4, 0, -26.4), 2); b.station((16.6, 0, -27.6), 3); b.station((20, 0, -22.4), 4, 0, -4); b.station((24.95, 0, -25.2), "F", 0, 0, True)
b.raum((-.2, 0, -25.6), "Knoten"); b.raum((12.6, 0, -27.6), "Gang B"); b.raum((21.4, 0, -25.9), "Crewdeck")
b.schild((8.0, 0, -28.05), -60, -110, "Platte 1, defekt", "zieht zur Seite"); b.schild((17.8, 0, -27.0), 40, -190, "Platte 2, verpolt", "zieht zur Decke"); b.schild((22.8, 0, -28.3), 200, -60, "Platte 3", "halbe Kraft, zum Boden")
b.schild((10.0, 0, -31), -20, -105, "Wartungsschacht 1", "Umweg aus dem Reaktorraum"); b.schild((8.55, 0, -25.4), -60, 120, "Abzweig von Platte 1", "ein Schnitt schaltet sie ab"); b.schild((19.9, 0, -21.5), 150, 92, "Automatikrechner", "neu im Wrack", True); b.schild((15.75, 0, -28.6), -150, 215, "Bewegungsfühler", "neu im Wrack", True); b.massstab(5)
BL.append(b.svg("Grundriss von Gang B und Crewdeck"))

# D Heck -----------------------------------------------------------------------------------------------------
b = Blatt("seite", -31, -6, -7.6, 7.4)
huelle(b, ["hangar", "heck"]); raeume(b, ["hangar"], 7)
b.kasten((-.75, -.75, 9.45), (.75, .75, 10.25), "#f7f8f7", INK, 2.4)
for y in (1.9, -1.9): b.kasten((0, y - 1.0, 13.3), (0, y + 1.0, 17.9), "#e4e0cf", STAHL, 2, "9 6", 30)
b.kreis((0, 0, 15.6), 3.4, "#f1efe2", INK, 3); b.raum((0, .2, 16.6), "Kugeltank")
b.kasten((0, 2.8, 11), (0, 4.4, 19), "#ffffffb0", NEU, 3, "10 6"); b.kasten((0, 2.8, 16.75), (0, 4.4, 17.25), "#f3d5e8", NEU, 2.6)
b.ding((-3.4, .6, 20.5), (.8, 2, .8), "#93a58c"); b.ding((0, -1.2, 21.2), (1.4, 1.1, 1.3), "#6e9a74"); b.ding((1.3, 0, 22.15), (.5, .7, .5), "#cf3f30")
for y in (4.2, 0, -4.2): b.zug([(0, y, 23.2), (0, y, 25.6)], STAHL, 7)
b.zug([(0, 4.2, 24.2), (0, -4.2, 24.2)], STAHL, 7)
for y, l in ((2.6, False), (-2.6, False)): b.viel([(0, y + .75, 26.2), (0, y + 1.55, 30.2), (0, y - 1.55, 30.2), (0, y - .75, 26.2)], "#a89f97")
leitungen(b, [("s_hangar", "s_pumpe")], ab=-22, bis=-6.5); leitungen(b, [("kugel", "p_ein"), ("p_aus", "v_ein"), ("v_aus", "tw"), ("tw", "tw_bo"), ("tw", "tw_bu")] ); leitungen(b, [("bunker", "kugel")], ab=-14, bis=-6.5)
b.zug([(0, -.1, 7.0), (0, -.1, 11.2), (0, -4.1, 12.6), (0, -4.1, 19), (0, -2.3, 20.2), (0, -2.3, 22.2)], WEG, 7, halo=True); b.zug([(0, -2.3, 22.2), (0, -1.5, 23.4), (0, -1.5, 25.2)], WEG, 7, halo=True, ende="pf")
b.zug([(0, 1.4, 10.6), (0, 3.6, 11.6), (0, 3.6, 19.6), (0, 1.8, 21.4)], WEG, 4.5, "12 9", True, "pf"); b.zug([(0, 7.0, 20.8), (0, 4.8, 20.6), (0, 4.0, 21.2), (0, 2.6, 21.8)], WEG, 4.5, "12 9", True, "pf")
b.station((0, -.1, 9.0), 1); b.station((0, -4.1, 15.6), 2); b.station((0, -2.3, 21.2), 3, 0, 10); b.station((0, .2, 22.6), 4, -30); b.station((0, -1.5, 25.0), "F", 0, 0, True)
b.schild((0, 3.0, 17), 130, -178, "Lüfter im Schacht", "neu, kommt von den Modulen", True); b.schild((0, 4.1, 13.0), 60, -120, "Stromkabel der Pumpe", "läuft neben dem Schacht"); b.schild((0, -1.6, 21.0), 60, 265, "Treibstoffpumpe", "braucht Strom aus B"); b.schild((0, .3, 22.15), -230, -345, "Absperrventil", "B: drehen"); b.schild((0, -2.3, 27.6), 0, 175, "Drei Triebwerke", "vier Plätze"); b.schild((0, 0, 9.8), 60, 215, "Durchstieg"); b.massstab(5)
BL.append(b.svg("Schnitt durch das Heck"))
b = Blatt("heck", -6.4, 6.4, -5.6, 5.6, 620)
f = W["sektionen"][5]["form"][0]; r, h, c = f[1], f[2], f[3]
b.viel([(-r + c, h, 0), (r - c, h, 0), (r, h - c, 0), (r, -h + c, 0), (r - c, -h, 0), (-r + c, -h, 0), (-r, -h + c, 0), (-r, h - c, 0)], HUELLE, INK, 3.4)
for x, y in ((-3.4, -2.6), (-3.4, 2.6), (3.4, 2.6)): b.kreis((x, y, 0), 1.55, "#a89f97"); b.kreis((x, y, 0), .7, "#5d5853")
b.kreis((3.4, -2.6, 0), 1.55, "#fff", NEU, 3, "9 6"); b.kreis((3.4, -2.6, 0), .55, "#ee7d1a"); b.text(*b.p(3.4, -.75, 0), "leerer Platz", an="middle", farbe=NEU, z=32); b.text(*b.p(-3.0, -.2, 0), "Blick von hinten", an="middle", farbe="#4b5d68", z=32)
HECK = b.svg("Triebwerke von hinten, ein Platz ist leer")

# E Eignerschiff ----------------------------------------------------------------------------------------------
b = Blatt("eigen", -2.6, 25.6, -6.4, 6.6)
f = EI["sektionen"][0]["form"]
b.viel([(0, q[2], q[0]) for q in f] + [(0, -q[2], q[0]) for q in reversed(f)], HUELLE, INK, 3.4)
for z in EI["sektionen"][0]["spanten"]: h = 4.55 if 3 < z < 20 else 4.0; b.zug([(0, h, z), (0, -h, z)], STAHL, 6)
for n, t, x0, y0, z0, x1, y1, z1, art in EI["raeume"]: b.kasten((0, y0, z0), (0, y1, z1), GRUND["reaktor" if art == "reaktor" else "crew"], INK, 7); b.raum((0, y1 - .75, (z0 + z1) / 2), t)
t = EI["tueren"][0]; b.kasten((0, t[1], t[2]), (0, t[4], t[5]), "#f7f8f7", INK, 2.4)
L = {m["name"]: m for m in EI["module"]}
for n, g, c in (("reaktor", (1, 2.2, 1.6), "#8fd9e6"), ("tank_1", (1, 1.6, 2.2), "#f1efe2"), ("pumpe", (1, 1, 1.1), "#6e9a74"), ("wasser", (1, 1.7, .6), "#7fb0cf"), ("steuer", (1, 1.5, .9), "#b9c6bd"), ("p_bruecke", (1, 1.1, .5), "#b9c6bd")):
    if n in L: b.ding(L[n]["p"], g, c)
orte = [("akku", "Batteriekern", (.4, .8, .7), 0, 215), ("reserve", "Kleiner Tank", (.8, .9, 1.6), -80, -170), ("duese", "Schubdüse", (.8, 1.1, 1.1), 10, 215), ("cockpit", "Cockpitkanzel", (1, 1.6, 2.0), 40, -230), ("kurs", "Navigationscomputer", (.6, .8, .9), 80, 230)]
for i, (n, t, g, dx, dy) in enumerate(orte):
    at = L[n]["p"]; b.ding(at, g, "#ffd9b3"); b.kasten([at[k] - g[k] / 2 for k in range(3)], [at[k] + g[k] / 2 for k in range(3)], "none", "#ee7d1a", 5, "", 3); b.schild(at, dx, dy, t)
b.massstab(5); BL.append(b.svg("Schnitt durch dein Schiff mit den fünf Plätzen"))

# --- Text ----------------------------------------------------------------------------------------------------

def schritte(l): return "<ol class='weg'>" + "".join(f"<li{' class=f' if len(q) == 3 else ''}><b>{E(q[-2])}</b> {E(q[-1])}</li>" for q in l) + "</ol>"
def liste(l): return "<ul>" + "".join(f"<li><b>{E(a)}</b> {E(t)}</li>" for a, t in l) + "</ul>"
def blatt(id_, titel, unter, bild, warum, weg, anders, neu, zettel, extra=""):
    return f'''<section id="{id_}"><h2>{titel}</h2><p class="unter">{unter}</p>{bild}
<div class="drei"><div><h3>Warum dieser Ort zählt</h3>{warum}{extra}</div><div><h3>Der wahrscheinliche Weg</h3>{weg}</div><div><h3>Andere Lösungen</h3>{anders}<h3>Dafür noch zu bauen</h3>{neu}</div></div>
<blockquote>{zettel}</blockquote></section>'''

T = []
T.append(blatt("a", "A. Hangar: das erste Teil", "Längsschnitt. Hier fängt die Geschichte an, und hierher bringt der Spieler jedes Teil zurück.", BL[1],
 "<p>Der Spieler lernt greifen, schneiden und lesen, ohne dass etwas schiefgehen kann. Am Cockpit hängt der erste Zettel. Er macht aus Schrott ein Geschenk: Jemand hat dieses Teil für ihn zurechtgelegt.</p><p><b>Teil 1:</b> Cockpitkanzel, vorbereitet von Lehrling S. Falk. Der leere kleine Tank hängt auch schon hier. Wofür er gut ist, zeigt sich in D.</p>",
 schritte([("Aufwachen.", "Alles ist dunkel bis auf die Notlampen."), ("F", "Cockpit lösen.", "Vier Halterungen trennen, dann ab ins Bergenetz. Am Teil hängt der erste Zettel."), ("Rosttür.", "Drei Scharniere schneiden, Tür wegdrücken. Dahinter liegt Gang A.")]),
 liste([("Dach:", "durch Schacht 2 direkt zum Reaktorturm."), ("Boden:", "durch die Luke in den Zwischenraum. Dort liegt die Bunkerleitung, wer sie anschneidet, flutet den Raum mit Tropfen.")]),
 liste([("Zettel", "an den Teilen, lesbar wie die Frachtpapiere mit Tab."), ("Startzustand:", "Reaktor aus, nur die Akkubank läuft.")]),
 "„Kanzel ist geputzt. Auch innen, da waren überall deine Pfoten.“ <cite>Falk</cite>"))
T.append(blatt("b", "B. Kaltstart: Technik, Knoten, Reaktorturm", "Längsschnitt vom Hangar bis zum Turm. Das größte Rätsel, und fast alles dafür ist schon im Spiel.", BL[2],
 "<p>Der Batteriekern steckt in der Akkubank, und er ist das Letzte, was das Wrack noch am Leben hält. Wer ihn sofort nimmt, steht im Dunkeln. Wer zuerst den Reaktor startet, bekommt ihn umsonst. Hier versteht der Spieler das Schiff als Kreislauf.</p><p><b>Teil 2:</b> Batteriekern, vorbereitet von Elektriker J. Vesely.</p>",
 schritte([("Akkubank ansehen.", "Der Katalog (Tab) sagt, was sie versorgt. Kern noch stecken lassen."), ("Lager.", "Schlauchkupplung einstecken und am Luftpult den Wasseraufbereiter einschalten."), ("Netzpult.", "B zeigt die Bruchstelle im Kühlwasser als Wegmarke."), ("Aufstieg in den Reaktorraum.", "Durch die Bodenluke in den Zwischenraum des Turms."), ("Rohr flicken.", "Schlauchkupplung an den Bruch halten, B."), ("Reaktor starten.", "Am Reaktorpult. Licht im ganzen Schiff."), ("F", "Kern holen.", "Zurück zur Akkubank. Das Wrack bleibt hell.")]),
 liste([("Kern sofort nehmen:", "Das Wrack wird dunkel. Weiter geht es mit Fackeln und Lampe."), ("Ohne Wasser starten:", "40 Sekunden Strom, dann schaltet er ab. Reicht für einen Sprint."), ("Außen herum:", "Schacht 2 oder der Riss in der Reaktordecke.")]),
 liste([("Bruchstelle", "im Kühlwasser setzen, Reaktor am Anfang aus."), ("Lose Batteriekerne umlegen,", "etwa die im Knoten und im Reaktorraum. Sonst hat man den Kern ohne Rätsel."), ("Prüflampe:", "zeigt an einer Leitung, ob etwas ankommt.")]),
 "„Erst Wasser, dann Reaktor, dann Kern. Nicht andersrum. Ich habe es andersrum gemacht.“ <cite>Vesely</cite>"))
T.append(blatt("c", "C. Crewdeck: die Regel des Lehrlings", "Grundriss. Mit dem Strom aus B wachen auch die Schwerkraftplatten auf.", BL[3],
 "<p>Die eigene Lösung aus B macht diesen Weg schwerer. Vorher war das Deck dunkel, aber schwerelos. Jetzt zieht es zur Seite und zur Decke. Dazu lernt der Spieler, eine fremde Automatik zu lesen. Die Falle war nie böse gemeint: Die Crew wollte den Marder von der Küche fernhalten.</p><p><b>Teil 3:</b> Navigationscomputer, vorbereitet von Sanitäterin I. Moreau. Er kennt ein einziges Ziel.</p>",
 schritte([("Gang B.", "Platte 1 zieht alles an die Wand. An der anderen Seite entlanghangeln."), ("Platte 1 abschalten.", "Der Scanner zeigt den Abzweig, ein Schnitt genügt."), ("Bewegungsfühler.", "Sobald er dich sieht, schaltet Platte 2 ein, und alles Lose fliegt zur Decke."), ("Automatikrechner.", "Regel lesen: „Wenn Bewegung, dann Platte 2 ein.“ Umschreiben oder löschen."), ("F", "Navigationscomputer ausbauen.", "Ohne Sog fällt er auch nicht an die Decke.")]),
 liste([("Kabel des Fühlers kappen:", "Die Regel ruht."), ("Schacht 1:", "vom Reaktorraum direkt ins Crewdeck, am Fühler vorbei."), ("Reaktor drosseln oder abschalten:", "Die Platten schlafen wieder ein, das Licht auch."), ("Mitspielen:", "an der Decke laufen, Platte 2 zieht ja dorthin.")]),
 liste([("Automatikrechner und Fühler", "ins Wrack setzen, beides gibt es schon auf den neuen Schiffen."), ("Steuerbares Bordnetz", "im Wrack, die Module-Sitzung arbeitet daran.")]),
 "„Wenn Bewegung, dann Decke. Seitdem fehlt kein Käse mehr. Dafür klebt er oben.“ <cite>Falk, Regel 1</cite>"))
T.append(blatt("d", "D. Heck: das fünfte Kästchen", "Längsschnitt. Vier Plätze für Triebwerke, aber nur drei sind besetzt.", BL[4],
 "<p>Hier kippt die Geschichte. Der leere Platz ist kein Schaden: Das vierte Triebwerk hat die Crew sauber abgeschraubt, für ihr eigenes Schiff. An seiner Stelle hängt eine kleine Schubdüse, halb angeschweißt. Daneben steckt der rechte Handschuh von M. Brandt, dessen linker Partner seit jeher auf der Werkbank im Unterschlupf liegt. Sie wurde nicht fertig. Das letzte Kästchen auf dem Zettel hakt der Spieler selbst ab.</p><p><b>Teil 4:</b> Kleiner Tank, vorbereitet von Kranführer T. Okoro. <b>Teil 5:</b> Schubdüse, halb fertig von Schweißerin M. Brandt.</p>",
 schritte([("Durchstieg", "vom Zwischenraum des Hangars ins Heck."), ("Unter dem Kugeltank hindurch.", "Seine Leitungen nicht streifen."), ("Pumpe und Ventil.", "Die Pumpe läuft nur, wenn B gelöst ist. Ventil zuerst schließen."), ("Tank füllen.", "Den leeren Tank aus dem Hangar mitbringen. Mit der Kupplungszange einen Schlauch vom Ventil legen, öffnen, warten, schließen."), ("F", "Schubdüse freischneiden.", "Um die alte Naht herum, sonst leidet die Düse.")]),
 liste([("Lüfterschacht:", "Kabel kappen, Platte hineinwerfen oder Strom drosseln. Das Kabel der Pumpe läuft direkt daneben."), ("Von außen:", "durch ein fehlendes Hüllenfeld."), ("Falsche Reihenfolge:", "Ventil offen, Strahl an: Dann brennt es, und die Reste ersticken erst in ruhiger Luft.")]),
 liste([("Kupplungszange", "(siehe Werkzeuge)."), ("Lüfterschacht", "mit Lüfter."), ("Schubdüse", "ins Heck versetzen, heute hängt sie im Hangar."), ("Kleiner Tank", "am Anfang leer."), ("Handschuh", "als Fundstück.")]),
 "„Rest mache ich morgen.“ <cite>Brandt, mit Kreide auf dem Träger</cite>", HECK))

HTML = f'''<!DOCTYPE html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Nummer Neun</title>
<style>
*{{box-sizing:border-box;min-width:0}}html{{scroll-padding-top:20px}}
body{{margin:0;background:#eceeee;color:{INK};font:17px/1.55 Bahnschrift,"DIN Alternate","Barlow",Arial,sans-serif}}
main{{max-width:1500px;margin:auto;padding:clamp(20px,4vw,56px) max(16px,3vw)}}
h1{{font-size:clamp(38px,6vw,64px);line-height:1.05;margin:0 0 10px;font-weight:600}}h2{{font-size:clamp(27px,3.4vw,40px);line-height:1.12;margin:0 0 6px;font-weight:600}}h3{{font-size:20px;margin:0 0 6px;font-weight:600}}
p{{margin:0 0 12px}}.unter{{color:#4b5d68;font-size:18px;max-width:75ch}}section{{margin-top:clamp(48px,7vw,96px)}}
.riss{{overflow-x:auto;margin:20px 0 24px}}svg{{display:block;width:100%;height:auto;font-family:inherit}}.t{{paint-order:stroke;stroke:#eceeee;stroke-width:5px;stroke-linejoin:round}}
.drei{{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,330px),1fr));gap:28px clamp(24px,3vw,48px)}}.drei .riss{{max-width:380px;margin:12px 0}}.drei .riss svg{{min-width:0!important}}
ul{{margin:0 0 20px;padding-left:20px}}li{{margin-bottom:7px}}.weg{{list-style:none;padding:0;margin:0;counter-reset:n}}.weg li{{counter-increment:n;position:relative;padding-left:42px;margin-bottom:12px}}
.weg li::before{{content:counter(n);position:absolute;left:0;top:-1px;width:28px;height:28px;border-radius:50%;background:{WEG};color:#fff;text-align:center;line-height:28px;font-weight:700}}.weg li.f{{counter-increment:none}}.weg li.f::before{{content:"F";background:#ee7d1a;color:{INK}}}
blockquote{{margin:22px 0 0;padding:18px 22px;background:#fff;font-size:21px;line-height:1.4}}cite{{font-style:normal;color:#4b5d68;font-size:17px;white-space:nowrap}}
.leg{{display:flex;flex-wrap:wrap;gap:8px 26px;font-size:16px}}.leg span{{display:inline-flex;align-items:center;gap:9px}}.leg i{{width:34px;height:10px;border:1.5px solid {INK};flex:none}}
.gesch{{columns:2 380px;column-gap:48px;max-width:1200px}}.gesch p{{break-inside:avoid}}
table{{border-collapse:collapse;width:100%}}th,td{{text-align:left;vertical-align:top;padding:10px 16px 10px 0;border-bottom:1.5px solid #b9c4c8}}.tab{{overflow-x:auto}}
nav{{display:flex;flex-wrap:wrap;gap:6px 22px;margin:20px 0 0}}a{{color:{WEG};text-underline-offset:3px}}
</style></head><body><main>
<h1>Nummer Neun</h1><p class="unter">Die Geschichte der „Anselm Frey“ in Risszeichnungen: vier Orte, fünf Teile, ein eigenes Schiff. Maßstäblich nach den Bauplänen im Spiel. Entwurf, alles darf sich ändern.</p>
<nav><a href="#g">Geschichte</a><a href="#a">A Hangar</a><a href="#b">B Kaltstart</a><a href="#c">C Crewdeck</a><a href="#d">D Heck</a><a href="#e">Dein Schiff</a><a href="#w">Werkzeuge</a></nav>
{BL[0]}
<div class="leg"><span><i style="background:{WEG}"></i>wahrscheinlicher Weg, gestrichelt: Umwege</span><span><i style="background:#ee7d1a"></i>F: Fundort eines Teils</span><span><i style="background:{FARBE["strom"]}"></i>Strom</span><span><i style="background:{FARBE["wasser"]}"></i>Wasser</span><span><i style="background:{FARBE["sprit"]}"></i>Treibstoff</span><span><i style="background:{FARBE["daten"]}"></i>Daten</span><span><i style="border:2px dashed {NEU}"></i>noch zu bauen</span></div>
<section id="g"><h2>Sie haben dich nicht vergessen</h2><p class="unter">Worum es geht, samt Auflösung.</p><div class="gesch">
<p>Acht Leute lebten im Asteroiden und zerlegten Wracks. Auf dem Gruppenbild sind neun. Die Nummer neun warst du: der Schiffsmarder, zuständig für alles, wo kein Mensch hineinpasst.</p>
<p>Du wachst im Hangar der „Anselm Frey“ auf. Elf Jahre sind vergangen, und alle sind weg. Es sieht aus, als hätte man dich zurückgelassen.</p>
<p>Dann findest du das erste Teil, sauber hergerichtet, mit einem Zettel daran. An jedem weiteren hängt wieder einer. Fünf Teile, von fünf Leuten, und im Unterschlupf ein Merkzettel mit fünf Kästchen, vier davon abgehakt.</p>
<p>Im Heck verstehst du es. Die Crew hat sich aus dem Wrack ein kleines Schiff gebaut. Dann ging in der Basis die Luft zu Ende, und du warst tief in den Schächten und nicht zu finden. Um 17:40 Uhr mussten sie los. Vorher haben sie einen Keil in die Tür geklemmt und dir ein zweites Schiff vorbereitet, passend für einen Marder. Nur mit dem letzten Teil sind sie nicht fertig geworden.</p>
<p>Sitzen alle fünf Teile, geht das alte Radio an. Die Spieluhr im Versteck spielt sechs Töne, der siebte klemmt. Aus dem Radio kommt der siebte. Im Navigationscomputer steht ein einziges Ziel. Sie warten noch.</p>
<p><b>Offen bleibt:</b> Wer war die achte Person, deren Name am Spind abgekratzt ist und mit „AN“ beginnt? Wer hat die Batterie der Knicklampe gewechselt? Und warum hast du elf Jahre geschlafen? Das trägt in den Orbit.</p></div></section>
{"".join(T)}
<section id="e"><h2>Dein Schiff: alles kommt zusammen</h2><p class="unter">Längsschnitt des Kutters mit den fünf leeren Plätzen. Er ist gebaut, aber noch nicht im Spiel erreichbar.</p>{BL[5]}
<div class="drei"><div><h3>Warum dieser Ort zählt</h3><p>Jedes Teil verändert das Schiff sofort. Der Spieler sieht, wofür er gearbeitet hat, und wendet noch einmal an, was er in B gelernt hat.</p></div><div><h3>Reihenfolge</h3>{schritte([("Batteriekern.", "Das Licht geht an."), ("Navigationscomputer.", "Erst jetzt können die Triebwerke zünden."), ("Kleiner Tank und Schubdüse.", "Zum Steuern."), ("Cockpitkanzel.", "Das Radio spielt den siebten Ton."), ("Abflug.", "Die Sternenkarte öffnet sich, mit einem Ziel.")])}</div><div><h3>Dafür noch zu bauen</h3>{liste([("Das Schiff am Dock", "statt als eigener Ort."), ("Radio und siebter Ton", "beim letzten Teil."), ("Ziel", "in der Sternenkarte freischalten.")])}</div></div></section>
<section id="w"><h2>Neue Werkzeuge</h2><p class="unter">Nur drei. Jedes verlängert etwas, das es schon gibt.</p><div class="tab"><table><tr><th>Werkzeug</th><th>Bedienung</th><th>Was es im Spiel ändert</th><th>Baut auf</th></tr>
<tr><td><b>Kupplungszange</b></td><td>Offenes Rohrende anklicken, Schlauch zum zweiten Ende ziehen, B. Reicht 6 m.</td><td>Leitungen lassen sich umleiten statt nur flicken. Falsch verbunden heißt: Treibstoff im Kühlwasser.</td><td>Kabel, Bordnetz, Schlauchkupplung</td></tr>
<tr><td><b>Dichtpfropfen</b></td><td>Auf ein offenes Ende drücken.</td><td>Stoppt ein Leck ohne Ventil. Alles dahinter bleibt ohne Zulauf.</td><td>Leck, Feuer</td></tr>
<tr><td><b>Prüflampe</b></td><td>An eine Leitung halten.</td><td>Leuchtet in der Farbe dessen, was ankommt. So findet man einen Fehler ohne Netzpult.</td><td>Bordnetz, Scanner</td></tr></table></div></section>
</main></body></html>'''
open("docs/story/anselm_frey.html", "w", encoding="utf-8", newline="\n").write(HTML)
print("docs/story/anselm_frey.html", len(HTML))

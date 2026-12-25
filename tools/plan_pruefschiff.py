"""Bauplan des Pruefschiffs nach KONZEPT_MODULE.md:   python tools/plan_pruefschiff.py
Schreibt data/schiffe/pruefschiff.json. Die Bauweise und die Pruefung stehen in tools/schiffbau.py."""
from schiffbau import *

beginne("pruefschiff", "Prüfschiff", (0, 0.4, 16.5))

# ==========================================================================================================
# Raeume
# ==========================================================================================================
raum("maschine", "Maschinenraum", (-3.4, 3.4), (-2.9, 2.9), (4.5, 12.5), "reaktor")
raum("lade", "Laderaum", (-3.4, 3.4), (-2.9, 2.9), (14.0, 22.0), "laderaum")
raum("rechner", "Rechnerraum", (-3.2, 3.2), (-3.2, -0.5), (23.6, 29.6), "schiff")
raum("wohnen", "Wohnraum", (-3.2, 3.2), (0.5, 3.2), (23.6, 29.6), "crew")
raum("bruecke", "Brücke", (-2.6, 2.6), (-0.9, 2.1), (31.2, 35.6), "schiff")
raum("schacht", "Steigschacht", (-0.55, 0.55), (3.4, 7.0), (27.8, 28.9), "schacht", 0.15, "turm")
raum("ausguck", "Ausguck", (-1.7, 1.7), (7.2, 9.6), (26.6, 30.1), "schiff", 0.2, "turm")
raum("werkstatt", "Werkstatt", (-10.4, -6.0), (0.5, 3.2), (23.7, 27.7), "lager", 0.2, "anbau")
tuer((-0.75, 0.75), (-1.0, 0.95), (12.5, 14.0), [-0.95, -1.2, 12.7, 0.95, 1.15, 13.8])
tuer((-0.75, 0.75), (-2.85, -0.9), (22.0, 23.6), [-0.95, -3.05, 22.2, 0.95, -0.7, 23.4])
tuer((-0.75, 0.75), (0.7, 2.65), (22.0, 23.6), [-0.95, 0.5, 22.2, 0.95, 2.85, 23.4])
tuer((-0.7, 0.7), (0.6, 2.0), (29.6, 31.2), [-0.9, 0.4, 29.8, 0.9, 2.2, 31.0])
tuer((-2.9, -1.9), (-0.5, 0.5), (28.4, 29.4), [-3.1, -0.3, 28.2, -1.7, 0.3, 29.6])
tuer((-6.0, -3.2), (0.6, 2.5), (24.9, 26.1), [-5.8, 0.4, 24.7, -3.4, 2.7, 26.3])
tuer((-0.55, 0.55), (3.2, 3.4), (27.8, 28.9))
tuer((-0.55, 0.55), (7.0, 7.2), (27.8, 28.9))
for n, x, y, s, seite in (("tor", (-4.3, -3.4), (-2.2, 2.2), (15.9, 20.1), "backbord"), ("bugfenster", (-1.9, 1.9), (0.4, 1.8), (35.6, 36.0), "bug"), ("fenster_bb", (-2.5, -1.7), (8.0, 9.2), (27.4, 29.3), "backbord"), ("fenster_sb", (1.7, 2.5), (8.0, 9.2), (27.4, 29.3), "steuerbord")):
    P["oeffnungen"].append([n, x[0], y[0], s[0], x[1], y[1], s[1], seite])
    FREI.append(([x[0], y[0], s[0]], [x[1], y[1], s[1]]))
kasten([-4.25, -2.4, 15.7, -3.6, 2.4, 20.3], "rumpf")

# ==========================================================================================================
# Rumpfteile: acht Sektionen, zwei davon schraeg im Raum
# ==========================================================================================================
SPANT = [0.4, 3.6, 8.5, 11.0, 15.0, 18.0, 21.0, 24.25, 26.625, 29.5, 32.5, 34.4, 36.0, 37.6]
sektion("rumpf", (0, 0, 0), dreh(), [[0, 4.4, 3.8, 1.5, 0], [3.6, 5.4, 4.6, 1.7, 0], [30.4, 5.4, 4.6, 1.7, 0], [36, 3.8, 3.0, 1.3, 0.6], [38, 2.8, 2.0, 0.9, 0.6]], SPANT, [0, 3.6, 8.5, 11, 15, 18, 21, 24.25, 26.625, 30.4, 36, 38],
        deck=[24.25, 26.625, 29.5], spant_luecken=[[18.0, 3, 2.45], [18.0, 2, 2.45], [15.0, 3, 0.0], [21.0, 3, 0.0]], kappen=[[[-1.05, -1.05, 1.05, 1.05]], [[-1.7, 0.1, 1.7, 1.5]]],
        glas=[[0, 30.4], [1, 30.4], [2, 30.4], [0, 36], [1, 36], [2, 36]], streifen=[[i, 0] for i in (0, 2, 3, 4, 6, 7)] + [[i, 26.625] for i in (2, 4)],
        loecher=[["tor", -5.4, -2.2, 15.9, -4.3, 2.2, 20.1, "backbord"], ["anbau", -5.4, 0.4, 24.7, -4.3, 2.7, 26.3, "backbord"], ["pylon", -5.4, 0.55, 4.95, -4.3, 2.15, 7.05, "backbord"], ["pylon", 4.3, 0.55, 4.95, 5.4, 2.15, 7.05, "steuerbord"], ["schacht", -0.75, 4, 27.6, 0.75, 5, 29.1, "oben"]],
        fehlt=[[5, 18, 1], [4, 24.25, 0]], riss=[[7, 15, 1], [0, 21, 0]])
SEK["rumpf"]["kaesten"] = [k[:6] for k in P["kaesten"] if k[6] == "rumpf" and k[3] - k[0] > 5]
sektion("turm", (0, 0, 28.35), dreh(90), [[4.4, 1.75, 1.75, 0.6, 0], [6.4, 2.6, 2.7, 0.8, 0], [10.0, 2.6, 2.7, 0.8, 0], [10.9, 1.7, 1.8, 0.6, 0]], [4.8, 6.6, 8.4, 9.9, 10.6], [4.4, 6.4, 10.0, 10.9], steg=0.3, kappen=[None, []],
        loecher=[["f", -2.6, -0.95, 8.0, -1.8, 0.95, 9.2, "backbord"], ["f", 1.8, -0.95, 8.0, 2.6, 0.95, 9.2, "steuerbord"]],
        halter=[[x * 1.9, y, s, x, 0] for x in (-1, 1) for y in (-1.3, 1.3) for s in (8.4, 9.9)] + [[x, y * 1.95, 8.4, 0, y] for y in (-1, 1) for x in (-0.9, 0.9)], riss=[[1, 6.4, 0]])
sektion("anbau", (-11.7, 1.85, 25.7), dreh(0, -90), [[0, 1.9, 1.4, 0.6, 0], [1.0, 2.85, 2.2, 0.8, 0], [6.3, 2.85, 2.2, 0.8, 0]], [0.4, 1.7, 3.6, 5.6], [0, 1.0, 3.6, 6.3], steg=0.3, kappen=[[], [[-1.0, -1.45, 1.0, 0.85]]],
        halter=[[x * 2.2, 0.55, s, x, 0] for x in (-1, 1) for s in (1.7, 3.6, 5.6)] + [[x, y * 1.55, s, 0, y] for y in (-1, 1) for x in (-1.1, 1.1) for s in (1.7, 3.6, 5.6)], streifen=[[i, 0] for i in range(8)], fehlt=[[5, 3.6, 0]])
NEIG, SPUR = 15, 5
for seite, z in (("sb", 1), ("bb", -1)):
    b = dreh(rz=NEIG * z) @ dreh(ry=-90 * z)
    o = (5.2 * z, 1.35, 6.0)
    sektion("pylon_" + seite, o, b, [[0, 1.2, 0.95, 0.4, 0], [3.0, 1.2, 0.95, 0.4, 0]], [0.45, 1.6, 2.75], [0, 1.6, 3.0], steg=0.2, kappen=[None, None], halter=[], riss=[[1, 0, 0]] if z > 0 else [])
    c = (z * (5.2 + 4.72 * math.cos(math.radians(NEIG))), 1.35 + 4.72 * math.sin(math.radians(NEIG)), 6.4)
    n = dreh(rz=NEIG * z) @ dreh(ry=SPUR * z)
    sektion("gondel_" + seite, c, n, [[-4.2, 1.6, 1.6, 0.65, 0], [-1.4, 1.75, 1.75, 0.75, 0], [1.4, 1.75, 1.75, 0.75, 0], [4.4, 0.8, 0.8, 0.35, 0]], [-4.0, -1.45, 1.45, 3.0, 4.15], [-4.2, -1.4, 1.4, 3.0, 4.4], steg=0.25,
            kappen=[[[-1.05, -1.05, 1.05, 1.05]], []], halter=[], loecher=[["p", -1.75 * z if z > 0 else 1.2, -0.85, -1.4, -1.2 if z > 0 else 1.75, 0.85, 0.6, "backbord" if z > 0 else "steuerbord"]], streifen=[[i, 1.4] for i in range(8)], fehlt=[[5, -1.4, 0]] if z < 0 else [])
sektion("kiel", (0, -6.85, 0), dreh(), [[9.6, 2.4, 1.5, 0.7, 0], [11, 3.2, 1.8, 0.9, 0], [21, 3.2, 1.8, 0.9, 0], [22.6, 2.4, 1.5, 0.7, 0]], [9.8, 11.0, 13.4, 15.0, 17.4, 19.4, 21.0, 22.4], [9.6, 11, 15, 21, 22.6], steg=0.3, zw="", kappen=[None, None], halter=[], offen=[[9.6, 22.6, list(range(8))]])

# ==========================================================================================================
# Module
# ==========================================================================================================
modul("reaktor", "reaktor", (0, 0, 8.2), raum="maschine")
for x in (-1, 1):   # Bett des Reaktors
    for s in (7.32, 9.08):
        balken((x * 0.88, -2.9, s), (x * 0.88, 2.9, s), 0.12, 0.12)
    for y in (-0.98, 0.98):
        balken((x * 0.84, y, 7.32), (x * 0.84, y, 9.08), 0.1, 0.12)
        balken((-0.88, y, 8.2 + x * 0.84), (0.88, y, 8.2 + x * 0.84), 0.12, 0.1)
modul("schrank", "schaltschrank", (-3.1, -1.8, 10.0), -90, raum="maschine")
modul("v1", "verteiler", (-3.24, 1.1, 9.4), -90, raum="maschine", titel="Verteiler K1", licht=["maschine"])
modul("v1b", "verteiler", (3.24, 1.1, 10.4), 90, raum="maschine", titel="Verteiler K2")
modul("p_reaktor", "reaktorpult", (-3.0, -2.2, 7.8), -90, raum="maschine", steuert=["reaktor"])
modul("p_luft", "luftpult", (1.6, -2.2, 12.2), 180, raum="maschine", steuert=["wasser", "luft"])
modul("wasser", "wasseraufbereiter", (-2.3, -1.79, 5.0), raum="maschine")
modul("tauscher", "waermetauscher", (-0.3, -1.79, 4.95), raum="maschine")
modul("vz_wasser", "verzweiger_wasser", (-1.752, -2.4, 6.3), raum="maschine")
modul("luft", "luftaufbereiter", (-2.2, -1.59, 11.93), 180, raum="maschine")
modul("kuehlflaeche", "kuehlflaeche", (0, 4.93, 8.4), raum="")
modul("pumpe", "pumpe", (2.7, -2.25, 10.6), -90, raum="maschine")
modul("regler", "druckregler", (2.7, -2.154, 8.9), -90, raum="maschine")
balken((2.7, -2.9, 8.9), (2.7, -2.5, 8.9), 0.5, 0.4)
modul("vz_druck", "verzweiger_sprit", (2.7, -2.25, 7.2), raum="maschine", titel="Treibstoffverzweiger T2")
balken((2.7, -2.9, 7.02), (2.7, -2.42, 7.02), 0.3, 0.1)
balken((2.7, -2.36, 6.985), (2.7, -2.1, 6.985), 0.34, 0.06)
balken((-1.752, -2.9, 6.1), (-1.752, -2.2, 6.1), 0.34, 0.05)
# Laderaum
modul("v2", "verteiler", (-3.24, 1.1, 14.7), -90, raum="lade", titel="Verteiler K3", licht=["lade"])
modul("tor", "tormotor", (-3.14, 1.2, 20.75), -90, raum="lade")
modul("p_tor", "ladepult", (-3.1, -2.22, 14.95), -90, raum="lade", steuert=["tor"])
modul("p_kran", "kranpult", (-1.9, -2.3, 14.27), 0, raum="lade", steuert=["kran"])
modul("kran", "kran", (0.4, 2.9, 18.4), rz=180, raum="lade", arm=[0.4, 2.9, 18.4], park=[0, 2.4, 2.8])
modul("schwerkraft", "schwerkraftplatte", (0, -2.83, 18.0), 180, raum="lade")
modul("ventil", "ventil", (2.9, -1.2, 14.35), rx=90, raum="lade")
modul("d1", "dose", (4.105, 2.75, 14.2), -90, raum="zw_rumpf", titel="Dose R1")
modul("d1b", "dose", (4.105, 2.75, 21.6), -90, raum="zw_rumpf", titel="Dose R2")
modul("d2", "dose", (-4.355, 2.75, 21.3), 90, raum="zw_rumpf", titel="Dose K4")
modul("kapsel", "rettungskapsel", (0, 5.79, 15.9), raum="")
modul("flutlicht", "flutlicht", (-2.9, 5.56, 19.6), 90, raum="")
# Kiel
modul("tank_1", "tank", (-1.32, -6.7, 12.5), raum="")
modul("tank_2", "tank", (1.32, -6.7, 12.5), raum="")
modul("reserve", "reservetank", (1.32, -6.7, 18.4), 180, raum="", titel="Reservetank")
modul("wassertank", "wassertank", (-1.32, -6.7, 18.4), 180, raum="")
modul("vz_tank", "verzweiger_sprit", (0, -6.7, 15.6), raum="", titel="Treibstoffverzweiger T1")
modul("vz_bremse", "verzweiger_sprit", (0, -7.4, 21.5), raum="", titel="Treibstoffverzweiger T3")
modul("duese_1", "steuerduese", (1.15, -7.4, 23.3), 180, raum="")
modul("duese_2", "steuerduese", (-1.15, -7.4, 23.3), 180, rz=180, raum="")
modul("d_kiel", "dose", (0, -6.7, 22.62), raum="", titel="Dose K9")
for x in (-1.32, 1.32):
    for s in (11.35, 13.55):
        P["boecke"].append([x, -7.64, s])
for s in (17.52, 19.4):
    P["boecke"].append([-1.32, -7.64, s])
for s in (17.8, 19.0):
    balken((1.32, -8.15, s), (1.32, -7.24, s), 0.5, 0.12, "kiel")
    balken((0.75, -7.2, s), (1.89, -7.2, s), 0.12, 0.12, "kiel")
balken((-0.55, -7.06, 15.42), (-0.55, -5.55, 15.42), 0.08, 0.08, "kiel")
balken((0.55, -7.06, 15.42), (0.55, -5.55, 15.42), 0.08, 0.08, "kiel")
balken((-0.6, -6.7, 15.35), (0.6, -6.7, 15.35), 0.05, 0.5, "kiel")
balken((0, -8.15, 21.28), (0, -7.62, 21.28), 0.4, 0.08, "kiel")
balken((0, -8.1, 22.45), (0, -5.6, 22.45), 0.12, 0.12, "kiel")
for x in (-1.15, 1.15):   # Haltegabeln der Steuerduesen
    for e in (-0.44, 0.44):
        balken((x + e, -8.1, 23.13), (x + e, -6.7, 23.13), 0.08, 0.08, "kiel")
        for y in (-6.74, -8.06):
            balken((x + e, y, 22.3), (x + e, y, 23.17), 0.08, 0.08, "kiel")
for x in (-1.6, 1.6):
    for s in (11.0, 15.0, 21.0):
        P["verbinder"].append([x, -5.3, s, x, -4.32, s, "kiel", "rumpf"])
for s in (17.8, 19.0):
    balken((0.6, -6.14, s), (2.05, -6.14, s), 0.1, 0.1, "kiel")
for x, y, s in ((4.0, 2.75, 14.2), (4.0, 2.75, 21.6), (4.15, 2.05, 7.2)):   # Konsolen der Dosen im Zwischenraum
    balken((3.58, y, s), (x, y, s), 0.42, 0.06)
for x, y, s in ((-4.25, 2.75, 21.3), (-4.15, 2.05, 7.2)):
    balken((-3.58, y, s), (x, y, s), 0.42, 0.06)
balken((3.32, 0.1, 2.72), (3.32, 0.1, 3.75), 0.05, 0.3)
balken((3.32, 0.1, 3.72), (4.75, 0.1, 3.72), 0.08, 0.2, "rumpf")
for y in (-0.8, 0.8):
    balken((-1.35, y, 0.2), (1.35, y, 0.2), 0.14, 0.12, "rumpf")
# Rechnerraum
modul("v3", "verteiler", (-2.2, -1.7, 23.75), raum="rechner", titel="Verteiler K5", licht=["rechner"])
modul("akku", "akkubank", (-2.84, -2.25, 26.4), -90, raum="rechner")
modul("p_netz", "netzpult", (2.8, -2.2, 25.2), 90, raum="rechner")
modul("verwaltung", "verwaltung", (2.75, -2.21, 27.9), 90, raum="rechner")
modul("speicher", "speicher", (2.0, -2.05, 29.19), 180, raum="rechner")
modul("d3", "dose", (3.1, -1.0, 26.75), 90, raum="rechner", titel="Dose R3")
# Wohnraum
modul("v4", "verteiler", (-2.2, 1.9, 23.75), raum="wohnen", titel="Verteiler K6", licht=["wohnen"])
modul("garten", "pflanzregal", (2.88, 1.66, 25.4), 90, raum="wohnen")
modul("d4", "dose", (-0.43, 4.1, 28.1), -90, raum="schacht", titel="Dose K7")
# Bruecke
modul("v5", "verteiler", (-2.1, 0.9, 31.35), raum="bruecke", titel="Verteiler K8", licht=["bruecke"])
modul("steuer", "steuercomputer", (-2.24, 0.07, 33.2), -90, raum="bruecke")
modul("p_bruecke", "brueckenpult", (0, -0.37, 34.9), raum="bruecke", steuert=["triebwerk_1", "triebwerk_2", "triebwerk_3", "duese_1", "duese_2"])
modul("kurs", "kursrechner", (2.2, -0.77, 32.0), 90, raum="bruecke")
# Ausguck und Werkstatt
modul("v7", "verteiler", (-1.2, 8.4, 26.75), raum="ausguck", titel="Verteiler K10", licht=["ausguck", "schacht"])
modul("funk", "funkgeraet", (1.0, 8.08, 29.72), 180, raum="ausguck")
modul("antenne", "antenne", (0, 11.77, 28.35), raum="")
modul("v6", "verteiler", (-6.16, 1.9, 26.9), 90, raum="werkstatt", titel="Verteiler K11", licht=["werkstatt"])
modul("cockpit", "cockpit", (-8.6, 1.6, 25.6), 90, raum="werkstatt")
# Triebwerke: zwei in den schraegen Gondeln, eines am Heck
modul("triebwerk_1", "triebwerk", lokal("gondel_sb", (0, 0, -5.95)), basis=SEK["gondel_sb"]["_b"], raum="", titel="Triebwerk Steuerbord")
modul("triebwerk_2", "triebwerk", lokal("gondel_bb", (0, 0, -5.95)), basis=SEK["gondel_bb"]["_b"], raum="", titel="Triebwerk Backbord")
modul("triebwerk_3", "triebwerk", (0, 0, -1.75), raum="", titel="Triebwerk Heck")
modul("d_sb", "dose", (4.255, 2.05, 7.2), -90, raum="zw_rumpf", titel="Dose T1")
modul("d_bb", "dose", (-4.255, 2.05, 7.2), 90, raum="zw_rumpf", titel="Dose T2")
modul("d_heck", "dose", (3.225, 0.1, 2.95), 90, raum="zw_rumpf", titel="Dose T3")

# ==========================================================================================================
# Treibstoff: Tanks - T1 - Ventil - Pumpe - Regler - T2 - Triebwerke, dazu T3 fuer die Steuerduesen
# ==========================================================================================================
rohr("tank_1.sprit", "vz_tank.l", "s15.6", r=0.07)
rohr("tank_2.sprit", "vz_tank.r", "s15.6", r=0.07)
rohr("reserve.sprit", "vz_tank.v", "x0")
rohr("vz_tank.o", "ventil.a", "y-3.5", "x2.9", "s14.35", r=0.08, name="T1")
rohr("ventil.b", "pumpe.ein", "y-0.3", "s11.9", "yB", "xB", r=0.08, name="T1")
rohr("pumpe.aus", "regler.ein", r=0.08)
rohr("regler.aus", "vz_druck.v", r=0.08)
rohr("vz_druck.r", "triebwerk_1.sprit", "x4.15", "y1.0", "s5.5", lokal("pylon_sb", (0.5, -0.2, 0.2)), lokal("pylon_sb", (0.5, -0.2, 2.9)), lokal("gondel_sb", (-1.0, -0.3, -1.05)), lokal("gondel_sb", (-1.0, -0.3, -2.2)), lokal("gondel_sb", (0.77, -0.3, -2.2)), lokal("gondel_sb", (0.77, 0, -2.2)), name="T3")
rohr("vz_druck.o", "triebwerk_2.sprit", "y-1.4", "s6.6", "y2.3", "x-4.15", "s5.5", "y1.0", lokal("pylon_bb", (-0.5, -0.2, 0.2)), lokal("pylon_bb", (-0.5, -0.2, 2.9)), lokal("gondel_bb", (1.0, -0.3, -1.05)), lokal("gondel_bb", (1.0, -0.3, -2.2)), lokal("gondel_bb", (0.77, 0, -2.2)), name="T4")
rohr("vz_druck.h", "triebwerk_3.sprit", "s2.4", "y0", "xB", name="T5")
rohr("vz_tank.u", "vz_bremse.h", "yB")
rohr("vz_bremse.r", "duese_1.sprit", "xB", r=0.04)
rohr("vz_bremse.l", "duese_2.sprit", "xB", r=0.04)

# ==========================================================================================================
# Wasser: Tank - Aufbereiter - Verzweiger - Waermetauscher - Kuehlflaeche auf dem Dach - Reaktor
# ==========================================================================================================
rohr("wassertank.wasser", "wasser.roh", "s16.1", "y-3.5", "xB", "s5.9", "yB", name="W1")
rohr("wasser.rein", "vz_wasser.h", "s5.62", "yB")
rohr("vz_wasser.r", "tauscher.ein", "xB", "yB")
rohr("vz_wasser.v", "luft.wasser", "s10.9", "x-1.05", "s12.3", "y0.1", "xB", "sB", name="W2")
rohr("vz_wasser.u", "garten.wasser", "y-3.5", "x3.7", (4.15, -3.05, 6.3), "y-2.6", "s25.2", "yB", "xB", "sB", name="W3")
rohr("tauscher.aus", "kuehlflaeche.ein", "s5.7", "xB", "y3.5", "s3.95", "yB", name="W4")
rohr("kuehlflaeche.aus", "reaktor.kuehlung", "s3.95", "y3.5", "s5.9", "y-1.6", "xB", "sB", name="W5")

# ==========================================================================================================
# Kabelbaeume
# ==========================================================================================================
kabel("reaktor.netz", "schrank.a", "y2.75", "sB", "xB")
kabel("schrank.b", "v1.u1", "y-0.1", "sB", "xB")
kabel("schrank.c", "v1b.o1", "x-2.8", "y2.45", "xB", "sB")
kabel("v1.u2", "p_reaktor.netz", "y0.08", "s6.6", "yB", "xB")
kabel("v1.u3", "wasser.netz", "y0.28", "sB", "xB")
kabel("v1.o1", "luft.netz", "y2.0", "sB", "yB")
kabel("v1.o3", "v2.o4", "y2.25", "x-4.05", "y2.75", "sB", "xB", name="K3")
kabel("v1.o4", "d_bb.r", "y2.05", "xB", name="T2")
kabel("v1b.u2", "pumpe.netz", "y-0.9", "xB")
kabel("v1b.o2", "d_sb.l", "y2.05", "xB", name="T1")
kabel("v1b.u1", "d_heck.r", "y0.1", "xB", name="T3")
kabel("v1b.u3", "p_luft.netz", "y0.3", "sB", "xB", "yB")
kabel("v1b.o3", "d1.r", "y2.2", "xB", "y2.75", name="R1")
kabel("d_sb.r", "triebwerk_1.netz", "s6.5", lokal("pylon_sb", (-0.5, 0.3, 0.2)), lokal("pylon_sb", (-0.5, 0.3, 2.9)), lokal("gondel_sb", (-0.95, 0.4, 0.0)), lokal("gondel_sb", (-0.95, 0.4, -3.0)), lokal("gondel_sb", (-0.42, -0.42, -3.2)))
kabel("d_bb.l", "triebwerk_2.netz", "s6.5", lokal("pylon_bb", (0.5, 0.3, 0.2)), lokal("pylon_bb", (0.5, 0.3, 2.9)), lokal("gondel_bb", (0.95, 0.4, 0.0)), lokal("gondel_bb", (0.95, 0.4, -3.0)), lokal("gondel_bb", (-0.42, -0.42, -3.2)))
kabel("d_heck.l", "triebwerk_3.netz", "s1.9", "xB", "yB")
# Laderaum
kabel("v2.o1", "tor.netz", "y2.45", "sB")
kabel("v2.o3", "d2.l", "y2.3", "xB", "y2.75", name="K4")
kabel("v2.u4", "p_tor.netz", "y0.3", "s14.2", "yB")
kabel("v2.u3", "p_kran.netz", "y0.35", "x-3.05", "s14.12", "x-1.2", "yB")
kabel("v2.u2", "schwerkraft.netz", "y0.1", "x-2.6", "yB", "sB")
kabel("d1b.o", "kran.netz", "y3.5", "xB", "sB")
kabel("d1.o", "kapsel.netz", "y3.55", "xB", "sB")
kabel("d1.l", "d1b.r", name="R1", flick=3)
kabel("d1b.l", "v4.o3", "s22.7", "y3.0", "xB", name="R2")
kabel("d1b.u", "d3.l", "y-1.0", "s26.2", name="R3")
kabel("d2.o", "flutlicht.netz", "y3.35", "xB", "sB")
kabel("d2.r", "v3.o3", "s22.5", "xB", "y-0.8", name="K5")
# Bug
kabel("v3.o1", "v5.u1", "y-0.72", "x-3.05", "s30.4", "xB", "y0.0", "sB", name="K8")
kabel("v3.o2", "akku.netz", "y-0.85", "sB")
kabel("v3.o4", "v4.u1", "y0.0", "xB", name="K6")
kabel("v3.u3", "d_kiel.o", "y-3.7", "xB", "sB", name="K9")
kabel("d_kiel.r", "duese_1.netz", "x0.5", "yB")
kabel("d_kiel.l", "duese_2.netz", "x-0.5", "yB")
kabel("d3.u", "p_netz.netz", "yB", "xB")
kabel("d3.o", "verwaltung.netz", "sB", "xB")
kabel("d3.r", "speicher.netz", "sB", "y-0.72")
kabel("verwaltung.archiv", "speicher.archiv", "y-0.62", "xB", "sB")
kabel("v4.o2", "v5.o1", "y2.93", "x-3.08", "s30.3", "xB", "y1.8", "sB", name="K8")
kabel("v4.o1", "v6.o1", "y2.75", "x-3.0", "s25.0", "y2.4", "xB", "y2.75", "sB", name="K11")
kabel("v4.o4", "d4.u", "y2.85", "s24.0", "xB", "sB", name="K10")
kabel("v4.u2", "garten.netz", "y0.95", "x-0.95", "y3.05", "xB", "sB")
kabel("d4.o", "v7.u4", "y7.45", "sB", "xB")
kabel("v5.o2", "steuer.netz", "y1.85", "sB", "xB")
kabel("v5.u3", "p_bruecke.netz", "y-0.83", "xB", "sB", "yB")
kabel("v5.u4", "kurs.netz", "xB", "yB", "sB")
kabel("v7.o3", "funk.netz", "y9.3", "xB", "sB")
kabel("funk.antenne", "antenne.netz", "y10.2", "xB", "sB")
kabel("v6.u2", "cockpit.netz", "y0.55", "sB", "x-7.1", "yB")
# Lampen
licht("v1.o2", "maschine", [(-1.9, 6.4), (1.9, 6.4), (1.9, 11.2), (-1.0, 11.2)], "yD", "x-1.9")
licht("v2.o2", "lade", [(-1.9, 15.6), (1.9, 15.6), (1.9, 20.6), (-1.9, 20.6)])
licht("v3.u4", "rechner", [(-0.6, 25.0), (-0.6, 28.2)], "y-2.55", "x-1.55")
licht("v4.u3", "wohnen", [(0.4, 24.9), (0.4, 27.2)], "y1.12", "x-1.2")
licht("v5.o4", "bruecke", [(0.5, 32.2), (0.5, 34.4)])
licht("v6.o2", "werkstatt", [(-7.6, 25.0), (-9.4, 26.6)])
licht("v7.o2", "ausguck", [(0.0, 28.6)])
arbeitslampe("v7.u3", "schacht", [(-1.116, 7.3, 26.71), (0.47, 7.3, 26.71), (0.47, 7.3, 27.95), (0.47, 5.6, 27.95)])

# ==========================================================================================================
# Paneele, Geruest, Einrichtung
# ==========================================================================================================
paneel("kabel", "wohnen", (-2.88, 2.93, 27.0), [1, 0, 0], [0, 0, 1], 0.32, nr="K8")
paneel("kabel", "wohnen", (-2.88, 2.93, 28.52), [1, 0, 0], [0, 0, 1], 0.32, nr="K8")
paneel("kabel", "wohnen", (-2.88, 2.93, 25.48), [1, 0, 0], [0, 0, 1], 0.32, True, "K8")
paneel("kabel", "rechner", (-2.92, -0.76, 25.2), [1, 0, 0], [0, 0, 1], 0.28, nr="K8")
paneel("kabel", "rechner", (-2.92, -0.76, 26.72), [1, 0, 0], [0, 0, 1], 0.28, nr="K8")
paneel("sprit", "lade", (2.9, -2.24, 14.5), [0, 0, 1], [0, 1, 0], 0.5, nr="T1")
paneel("wasser", "maschine", (-1.05, -1.72, 12.15), [0, 0, -1], [0, 1, 0], 0.35, nr="W2")
for x in (-10.0, -7.15):   # Arbeitsgeruest um das Cockpit
    for s in (24.25, 26.98):
        balken((x, 0.5, s), (x, 3.2, s), 0.06, 0.06, rund=True)
    for y in (0.85, 2.7):
        balken((x, y, 23.95), (x, y, 27.25), 0.05, 0.05, rund=True)
for y in (0.8, 2.65):
    for s in (24.25, 26.98):
        balken((-10.25, y, s), (-6.9, y, s), 0.05, 0.05, rund=True)
ding("rt_gitterrost", "werkstatt", -8.6, 2.75, 24.2)
ding("werkbank", "werkstatt", -8.6, 1.0, 27.33, 180)
ding("k_hochbett", "wohnen", 2.65, 1.56, 28.1, 90)
ding("kombuese", "wohnen", 2.2, 1.5, 23.92)
ding("tisch", "wohnen", 0.4, 0.88, 26.6)
ding("f_kommandosessel", "bruecke", 0, -0.17, 33.4)
ding("f_schott", "lade", 0, 0, 14.0)
for x, y, s, w in ((2.2, -2.25, 20.4, 90), (2.2, -1.0, 20.4, 90)):
    P.setdefault("fracht", []).append(["frachtcontainer", x, y, s, w])

fuge("pylon_sb", "hinten", "rumpf", kragen=True)
fuge("pylon_bb", "hinten", "rumpf", kragen=True)
fuge("pylon_sb", "vorn", "gondel_sb", kragen=True)
fuge("pylon_bb", "vorn", "gondel_bb", kragen=True)
fuge("turm", "hinten", "rumpf")
fuge("anbau", "vorn", "rumpf", offen=False)
P["tor"] = [-4.46, 0, 18.0]
flickzeug(-9.2, 1.7, 27.3)
beute("wohnen", "persoenlich", 5)
beute("bruecke", "elektronik", 3)
beute("werkstatt", "mechanik", 5)
beute("lade", "container", 4)
beute("rechner", "elektronik", 3)

# Module fuer Laden und Station gehoeren nicht auf ein Schiff
fertig(alle_arten=True, ohne=["kasse", "waage", "kassentor", "leuchtschild", "presse", "grossanzeige", "laufschrift", "automatik", "fuehler_bewegung", "fuehler_waerme", "fuehler_leck", "warnleuchte"])

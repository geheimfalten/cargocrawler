"""Rätselschiff mit acht Rätselräumen.

Aufruf:
    python tools/plan_raetsel.py

Zusätzliche Einbauten und anfängliche Leitungsbrüche:
    world/raetselbau.gd
"""

import schiffbau as bau
from plan_raetsel_huelle import *


huelle()
P["zusatz"] = "raetselbau"


STAMM_S = (
    20.125, 30.0, 39.875, 49.75, 57.025,
    66.9, 76.65, 86.525, 96.275,
)


def fest(r, modell, u, w, h, ry=0, raum=None):
    """Festes Modell aus dem Raumriss."""
    if raum is None:
        raum = {
            "1": "maschine",
            "2": "pumpen",
            "3": "lade",
            "4": "kranken",
            "5": "kuehl",
            "6": "automatik" if u < 7.4 else "leit",
            "7": "schleuse" if u < 9.4 else "bruecke",
            "8": "",
        }[r]

    if r in ("7", "8"):
        ry = 180 - ry

    ding(modell, raum, *ort(r, u, w, h), ry)


def dose(n, raum, seite, laengs, y, titel):
    an_wand(n, "dose", raum, seite, laengs, y=y, titel=titel)


def stammdosen():
    x, y = STAMM

    for i, s in enumerate(STAMM_S, 1):
        sek = "rumpf" if s < NAHT else "bug"

        modul(
            f"d{i}", "dose", (x, y, s), 90,
            raum=SEK[sek]["zw"],
            titel=f"Stammdose {i}",
        )

        # Kurze Konsole am Spant, ohne Längsanteil.
        balken(
            (x + 0.105, y, s),
            (5.48, y, s),
            0.42, 0.06, sek,
        )


def maschine():
    an_wand(
        "v1", "verteiler", "maschine", "backbord",
        16.1, y=0.0, titel="Verteiler V1",
        licht=["maschine", "schacht"],
    )
    an_wand(
        "schrank", "schaltschrank", "maschine",
        "backbord", 17.6, titel="Schaltschrank",
    )

    # Direkte Wasserversorgung für den Kaltstart.
    modul(
        "reaktor", "reaktor", (-1.84, -0.17, 19.92),
        raum="maschine", titel="Reaktor",
    )
    im_raum(
        "wassertank", "wassertank", "maschine",
        1.77, 17.14, titel="Kühlwassertank",
    )
    gestell("reaktor")
    gestell("wassertank")

    modul(
        "d_luft", "dose", (-1.15, 1.25, 12.35), -90,
        raum="zw_rumpf", titel="Abzweig Lüfter und Licht",
    )
    balken(
        (-1.045, 1.25, 12.35),
        (-0.94, 0.95, 12.35),
        0.42, 0.06,
    )

    dose(
        "d_sb1", "maschine", "steuerbord", 16.1, 1.23,
        "Übergang zum Stamm",
    )


def pumpen():
    modul(
        "tank_2", "tank", ort("2", 3.4, 1.35, 1.65),
        raum="pumpen", titel="Treibstofftank",
    )
    gestell("tank_2")   # trägt den Tank, Tankböcke an derselben Stelle wären doppelt

    im_raum(
        "pumpe", "pumpe", "pumpen",
        -2.57, 31.4, ry=90, titel="Treibstoffpumpe",
    )
    gestell("pumpe")

    an_wand(
        "v2", "verteiler", "pumpen", "backbord",
        30.30, y=0.2, titel="Verteiler V2", licht=["pumpen"],
    )

    modul(
        "ventil", "ventil", (4.25, -0.05, 31.7),
        raum="zw_rumpf", titel="Absperrventil Treibstoff",
    )
    balken(
        (3.43, -0.34, 31.7),
        (4.25, -0.34, 31.7),
        0.12, 0.12,
    )

    modul(
        "abzweig_2", "verzweiger_sprit",
        (-1.9, -0.05, 29.6),
        raum="pumpen", titel="Treibstoffabzweig",
    )
    gestell("abzweig_2")

    dose(
        "d_sb2", "pumpen", "steuerbord", 30.05, 1.22,
        "Übergang Pumpenraum",
    )


def lade():
    an_wand(
        "v3", "verteiler", "lade", "backbord",
        45.8, y=0.9, titel="Verteiler V3", licht=["lade"],
    )
    an_wand(
        "p_kran", "kranpult", "lade", "heck",
        -2.4, steuert=["kran"], titel="Kransteuerung",
    )
    an_wand(
        "akku_3", "akkubank", "lade", "heck",
        2.4, voll=0, titel="Notversorgung Kran",
    )
    an_wand(
        "steuer_3", "steuercomputer", "lade",
        "steuerbord", 39.3, titel="Kransteuerung",
    )

    mitte = [0.4, 3.3, 44.8]
    modul(
        "kran", "kran", mitte, rz=180,
        raum="lade", arm=mitte, park=[0, 2.4, 2.8],
        titel="Frachtkran",
    )

    for i, w in enumerate((2.2, 5.2), 1):
        modul(
            f"platte_{i}", "schwerkraftplatte",
            ort("3", 10.2, w, 0.07),
            180 if i == 1 else 0,
            raum="lade", titel=f"Schwerkraftplatte {i}",
        )

    dose(
        "d_kran", "lade", "backbord", 36.83, 1.12,
        "Einspeisung Frachtraum",
    )
    dose(
        "d_pult3", "lade", "heck", -1.38, 0.76,
        "Krananschluss",
    )
    dose(
        "d_mitte3", "lade", "backbord", 40.55, 0.24,
        "Zwischendose Kranpult",
    )
    dose(
        "d_akku3", "lade", "steuerbord", 42.55, 1.14,
        "Abzweig Notversorgung",
    )

    # Zusätzliche Dose unter der Decke zwischen Akkubank und V3.
    # Der Rücken zeigt nach oben, die Anschlüsse liegen quer
    # zur Längsachse des Schiffs.
    modul(
        "d_akku3b", "dose", (2.55, 3.19, 46.45),
        rx=-90, raum="lade",
        titel="Zwischendose Notversorgung",
    )


def kranken():
    an_wand(
        "v4", "verteiler", "kranken", "heck",
        -1.61, y=0.4, titel="Verteiler Krankenstation",
        licht=["kranken", "hals"],
    )


def kuehl():
    an_wand(
        "v5", "verteiler", "kuehl", "backbord",
        81.6, y=0.45, titel="Verteiler V5",
    )
    an_wand(
        "luft_5", "luftaufbereiter", "kuehl",
        "heck", 2.1, titel="Luftaufbereiter",
    )

    # Der Luftaufbereiter braucht Wasser.
    # Tank längs an Steuerbord, bis in die vordere Ecke gerückt.
    # Die innere Tankkante liegt bei x = 1.48.
    # Die Halter an Steuerbord sitzen unmittelbar an der Wand.
    im_raum(
        "wassertank_5", "wassertank", "kuehl",
        2.48, 80.95, ry=180, titel="Brauchwasser Kühlraum",
    )

    # Eigene kurze Stützen auf der raumseitigen Tankflanke.
    # Außen reichen die Halter bis an die Steuerbordwand.
    for h in halter_orte("wassertank_5"):
        if not an_raumwand(h):
            x = 1.42 if h[0] < 2.48 else 3.44
            balken(
                (x, -1.7, h[2]),
                (x, h[1] + 0.06, h[2]),
                0.09, 0.09,
            )

    dose(
        "d_sb5", "kuehl", "steuerbord", 79.85, 1.25,
        "Übergang Kühlraum",
    )
    dose(
        "d_licht5", "kuehl", "backbord", 77.05, 1.13,
        "Licht und Automatik",
    )
    dose(
        "d_luft5", "kuehl", "heck", -1.7, 1.16,
        "Luftversorgung",
    )
    dose(
        "d_luft5b", "kuehl", "backbord", 76.1, 0.82,
        "Zwischendose Luftversorgung",
    )


def schleuse():
    an_wand(
        "akku_7", "akkubank", "schleuse", "backbord",
        94.5, variante="eigenbau", titel="Akkubank 25 kW",
    )
    an_wand(
        "v7", "verteiler", "schleuse", "backbord",
        92.2, y=7.6, titel="Verteiler V7",
        licht=["schleuse", "bruecke"],
    )
    an_wand(
        "wasser_7a", "wasseraufbereiter", "schleuse",
        "backbord", 90.5, titel="Wasseraufbereiter 1",
    )
    an_wand(
        "wasser_7b", "wasseraufbereiter", "schleuse",
        "backbord", 88.6, variante="eigenbau",
        titel="Wasseraufbereiter 2",
    )

    # Steuerbord von hinten nach vorn:
    # Wärmetauscher, Reaktorpult, Steuercomputer, Wassertank.
    # Der Rechner liegt nahezu gegenüber dem Verteiler.
    an_wand(
        "p_reaktor", "reaktorpult", "schleuse",
        "steuerbord", 89.98,
        steuert=["notreaktor"], titel="Reaktorpult",
    )
    # Notreaktor ohne Kühlwasser, zu Beginn aus. Er steht vor dem
    # Wärmetauscher und lässt Pult, Rechner und Tür frei.
    modul(
        "notreaktor", "reaktor", (1.6, 7.11, 88.42),
        raum="schleuse", titel="Notreaktor",
    )
    P["geraete"][-1]["aus"] = True
    gestell("notreaktor")
    an_wand(
        "steuer_7", "steuercomputer", "schleuse",
        "steuerbord", 91.65, titel="Zentralcomputer",
    )

    # x = 1.22 bis 3.22. Die Luke endet bereits bei x = 0.60.
    im_raum(
        "wassertank_7", "wassertank", "schleuse",
        2.22, 94.36, ry=180, titel="Wasservorrat Turm",
    )
    gestell("wassertank_7")

    an_wand(
        "tauscher_7", "waermetauscher", "schleuse",
        "steuerbord", 88.05, titel="Wärmetauscher",
    )

    dose(
        "d_bruecke", "bruecke", "steuerbord", 85.65, 8.44,
        "Licht Brücke",
    )
    dose(
        "d_mitte7", "schleuse", "heck", 1.55, 6.56,
        "Zwischendose Brücke",
    )
    dose(
        "d_pult7", "schleuse", "bug", -1.42, 6.57,
        "Anschluss Reaktorpult",
    )


maschine()
pumpen()
lade()
kranken()
kuehl()
schleuse()
stammdosen()


# --------------------------------------------------------------------
# Lampen
# --------------------------------------------------------------------

deckenlicht("v1.o2", "maschine")

# Gegenlicht hinter dem Lüfter.
# Der Weg führt über die Schachtdecke und quert sie senkrecht.
# V1 hängt gemeinsam mit dem Lüfter hinter d_luft.
arbeitslampe(
    "v1.o3", "schacht",
    [
        (-2.905, 1.38, 16.016),
        (-2.905, 1.38, 15.35),
        (-0.32, 1.38, 15.35),
        (-0.32, 1.38, 13.10),
        (-0.32, 0.73, 13.10),
    ],
)

deckenlicht("v2.o2", "pumpen")
deckenlicht("v3.o2", "lade", neben=1.6)

licht(
    "v4.o2", "kranken",
    [(-2.5, 59.4), (-2.5, 67.3)],   # in der Mitte steckt der Fels
    "yD", "s58.0", "x-2.5",
)
licht(
    "v4.o4", "kranken",
    [(2.5, 59.4), (2.5, 63.0), (2.5, 66.7)],
    "y1.35", "s57.68", "x2.5", "yD",
)

# Erst oberhalb von V4 durch die Heckwand.
# Im Zwischenraum anschließend zur Decke des Halsgangs.
licht(
    "v4.o1", "hals",
    [(0.0, 54.95), (0.0, 52.75)],
    "y1.48",
    "s56.48",
    "x0",
    "y0.83",
    "s55.15",
)

# Die Kühlraumlampen liegen hinter der Bruchstelle.
licht(
    "d_licht5.o", "kuehl",
    [(-0.85, 76.25), (-0.85, 73.55), (-0.85, 71.8)],
    "yD", "x-0.85",
)

deckenlicht("v7.o2", "schleuse", neben=-0.65)
deckenlicht("d_bruecke.o", "bruecke")


# --------------------------------------------------------------------
# Wasser und Treibstoff
# --------------------------------------------------------------------

verlege("wassertank.wasser", "reaktor.kuehlung")

verlege(
    "tank_2.sprit", "abzweig_2.h",
    r=0.07,
)

# Fest geführter Vorlauf zum Ventil.
# Hinter dem Abzweig aufsteigen, oberhalb der Pumpenleitungen
# nach vorn gehen und bei s = 31.33 quer durch die Seitenwand.
# Am Ventil wieder auf Anschlusshöhe absteigen.
#
# Die letzte Biegung liegt 12 cm vor ventil.a.
rohr(
    "abzweig_2.r", "ventil.a",
    (-1.18, -0.05, 29.60),
    (-1.18, 1.32, 29.60),
    (-1.18, 1.32, 31.33),
    (2.95, 1.32, 31.33),
    (3.65, 1.32, 31.33),
    (4.25, 1.32, 31.33),
    (4.25, -0.05, 31.33),
    r=0.065,
)

verlege("ventil.b", "pumpe.ein", r=0.065)

verlege("wassertank_5.wasser", "luft_5.wasser")

verlege("wassertank_7.wasser", "wasser_7a.roh")
verlege("wasser_7a.rein", "wasser_7b.roh")
verlege("wasser_7b.rein", "tauscher_7.ein")


# --------------------------------------------------------------------
# Stamm
# --------------------------------------------------------------------

for i in range(1, 9):
    if i == 4:
        # Am Hals unter die Fase beider Rumpfteile gehen.
        # Die Naht selbst wird rechtwinklig überquert.
        kabel(
            "d4.r", "d5.l",
            (4.905, 2.75, 50.35),
            (3.53, 1.96, 52.45),
            (3.53, 1.96, 53.4),
            (3.53, 1.96, 54.1),
            (4.905, 2.75, 56.35),
        )
    else:
        verlege(f"d{i}.r", f"d{i + 1}.l")


# --------------------------------------------------------------------
# Maschinenraum
# --------------------------------------------------------------------

verlege("reaktor.netz", "schrank.a")

# Gemeinsame Zuleitung für Lüfter und Licht.
verlege(
    "schrank.c", "d_luft.l",
    (-1.15, 1.25, 14.15),
)
verlege("d_luft.o", "v1.o1")

verlege("v1.o4", "d_sb1.l")
verlege("d_sb1.o", "d1.u")


# --------------------------------------------------------------------
# Pumpenraum
# --------------------------------------------------------------------

verlege("d2.u", "d_sb2.o")
verlege("d_sb2.l", "v2.o1")
verlege("v2.u1", "pumpe.netz")

# Einzige reguläre Einspeisung des Frachtraums.
# Ein Kabelbrand an der Rückwand unterbricht diese Verbindung.
verlege(
    "v2.o4", "d_kran.l",
    (-3.12, 1.32, 32.65),
    (-3.12, 1.32, 33.65),
    (-3.12, 1.32, 34.45),
    (-3.12, 1.32, 35.95),
)


# --------------------------------------------------------------------
# Frachtraum
# --------------------------------------------------------------------

verlege("d_kran.r", "v3.o1")

verlege("v3.u3", "d_mitte3.u")
verlege("d_mitte3.l", "d_pult3.o")
verlege("d_pult3.u", "p_kran.netz")

verlege("v3.u1", "platte_1.netz")
verlege("v3.u2", "platte_2.netz")
verlege("v3.o3", "kran.netz")

# Notversorgung über die zunächst leere Akkubank.
verlege("akku_3.netz", "d_akku3.l")
verlege("steuer_3.netz", "d_akku3.u")

# Zwei kurze Kabel über die zusätzliche Deckendose.
verlege("d_akku3.r", "d_akku3b.r")
# Unter dem Lampenkabel queren, anschließend zu V3 absteigen.
kabel(
    "d_akku3b.l", "v3.o4",
    "x2.05",
    "y2.92",
    "x-3.58",
    "sB",
    "xB",
    "yB",
)


# --------------------------------------------------------------------
# Krankenstation und Kühlraum
# --------------------------------------------------------------------

verlege("d5.u", "v4.o3")

verlege("d7.u", "d_sb5.o")
verlege("d_sb5.r", "v5.o1")

# Separater Abgang für den Luftaufbereiter.
verlege("v5.u1", "d_luft5b.r")
verlege("d_luft5b.l", "d_luft5.o")
verlege("d_luft5.r", "luft_5.netz")


# --------------------------------------------------------------------
# Schleusenraum und Brücke
# --------------------------------------------------------------------

verlege("akku_7.netz", "v7.o1")
verlege("v7.o3", "wasser_7a.netz")
verlege("v7.o4", "wasser_7b.netz")

# Die kürzeste Querleitung zuerst, solange die unteren Abgänge
# des Verteilers noch frei erreichbar sind.
verlege("v7.u2", "steuer_7.netz")

verlege("v7.u4", "d_mitte7.u")
verlege("d_mitte7.r", "d_bruecke.u")
verlege("notreaktor.netz", "d_mitte7.l")

verlege("v7.u3", "d_pult7.u")
# Strom und Daten gemeinsam am Boden entlangführen.
# Backbord am Steigschacht vorbei, dann zwischen Pult und Rechner.
kabel(
    "d_pult7.l", "p_reaktor.netz",
    "x-0.92",
    "y6.08",
    "sB",
    "xB",
    "yB",
)


# --------------------------------------------------------------------
# Einrichtung
# --------------------------------------------------------------------

# Raum 1
fest("1", "werkbank", 13.6, 4.4, 0.50, 180)
fest("1", "wr_kabeltrommel", 12.0, 5.0, 0.50, 20)

for s in (7.8, 9.8, 11.8):
    ding("rr_schacht", "schacht", 0, 0, s)

ding("rr_schacht_mund", "vorraum", 0, 0, 6.36)
ding("rr_schacht_mund", "maschine", 0, 0, 14.83, 180)

# Raum 2
fest("2", "regal", 0.26, 5.3, 1.0)
fest("2", "rr_feuerschild", 10.05, 0.025, 2.85, -90)
fest("2", "rr_brandfleck", 7.1, 0.025, 1.75, -90)

# Raum 3
for w in (1.8, 5.6):
    fest("3", "rr_containerkufe", 12.6, w, 0.225, 90)

fest("3", "l_zurrschiene", 7.6, 0.1, 1.2, -90)
fest("3", "rr_schwereschild", 10.8, 0.025, 1.9, -90)
fest("3", "rr_kernfach", 0.28, 5.0, 1.25)
fest("3", "rr_kranschiene", 9.2, 1.35, 4.81, -90)

# Raum 4
for u, w, ry in (
    (2.0, 0.65, 90),
    (2.0, 2.4, 90),
    (10.2, 0.8, 80),
):
    fest("4", "k_bett", u, w, 0.45, ry)

fest("4", "g_kuehlschrank", 0.36, 6.2, 0.85)
fest("4", "k_nachttisch", 3.6, 0.4, 0.30, -90)
fest("4", "spind", 7.9, 6.7, 0.95, 90)
fest("4", "rr_medischrank", 3.2, 0.26, 1.0, -90)
fest("4", "rr_opleuchte", 2.1, 2.4, 2.94)
fest("4", "rr_infusion", 2.85, 3.1, 0.95)

# Raum 5
for u in (2.0, 4.1, 6.2):
    fest("5", "lb_kryolager", u, 0.46, 1.1, -90)

fest("5", "hl_regal", 9.0, 0.32, 1.1, -90)
fest("5", "rr_eiszapfen", 4.1, 0.85, 3.09, -90)
fest("5", "rr_kuehlaggregat", 11.4, 0.36, 0.66, -90)

# Raum 6
fest("6", "g_leitplatz", 10.2, 0.46, 1.0, -90)
fest("6", "spind", 11.9, 0.26, 0.95, -90)
fest("6", "g_rundtisch", 10.2, 4.6, 0.4)
fest("6", "rr_regelkarte", 3.55, 0.025, 1.38, -90)
fest("6", "rr_sichtzone", 5.42, 3.2, 0.025)

paneel(
    "kabel", "automatik",
    ort("6", 5.4, 0.19, 2.9),
    [1, 0, 0], [0, 0, 1], 0.18,
)

# Raum 7, zum Heck gespiegelt
fest("7", "rr_akkuwarnung", 1.9, 0.025, 2.27, -90)
fest("7", "rr_sparschild", 4.2, 0.025, 2.82, -90)
fest("7", "s_ueberkopf", 11.4, 0.31, 2.4, -90)
fest("7", "g_leitstuhl", 11.3, 3.4, 0.625, 180)
fest("7", "s_steuerpult", 12.3, 3.4, 0.475, 180)
fest("7", "rr_brueckenbogen", 11.8, 3.3, 2.98, 180)
fest("7", "rr_brueckenpult_rand", 12.42, 1.55, 0.5, 180)


# --------------------------------------------------------------------
# Zargen, Schilder und Wege
# --------------------------------------------------------------------

for r, s, x, y, nr, ry in (
    ("maschine", 14.85, 0.0, 0.0, 1, 0),
    ("maschine", 21.35, 0.0, -0.6, 2, 180),
    ("pumpen", 33.94, 0.0, -0.55, 3, 180),
    ("lade", 50.04, 0.0, -0.60, 4, 180),
    ("hals", 55.65, 0.0, -0.60, 4, 180),
    ("kranken", 68.74, 0.4, -0.60, 5, 180),
    ("kuehl", 82.84, 0.0, -0.45, 6, 180),
    ("automatik", 91.74, 0.0, -0.55, 7, 180),
    ("schleuse", 87.16, 0.0, 7.05, 7, 0),
    ("bruecke", 83.46, 0.0, 7.05, 8, 0),
):
    if r == "pumpen":
        ding("rr_klemmzarge", r, x, y, s, ry)
    elif r not in ("automatik", "schleuse"):
        ding("rr_spantrahmen", r, x, y, s, ry)

    sy = min(y + 1.37, RAUM[r][1][1] - 0.20)
    ding(f"rr_raum_{nr}", r, x, sy, s, ry)

for x in (-1.12, 1.12):
    for s in (52.7, 54.7):
        ding("rr_handlauf", "hals", x, -0.45, s, 90)

for y in (2.35, 3.55, 4.75):
    ding("rr_haltebuegel", "steig", -0.51, y, 95.2, 90)

for s in range(8, 96, 2):
    if 50 <= s <= 56:
        continue

    zw = "zw_rumpf" if s < NAHT else "zw_bug"
    ding("rr_kriechrost", zw, *KRIECH, s)
    ding("rr_kabelrinne", zw, STAMM[0], STAMM[1] - 0.33, s)

for s in (52.0, 54.0, 56.0):
    zw = "zw_rumpf" if s < NAHT else "zw_bug"
    ding("rr_kriechrost", zw, 3.55, -1.15, s)
    ding("rr_kabelrinne", zw, 3.53, 1.63, s)


# --------------------------------------------------------------------
# Beute und Reparaturmaterial
# --------------------------------------------------------------------

flickzeug(-0.65, -1.24, 15.58)
beute("maschine", "mechanik", 3)
beute("leit", "persoenlich", 2)
beute("bruecke", "elektronik", 2)


# --------------------------------------------------------------------
# Anschlüsse, die erst durch raetselbau.gd belegt werden
# --------------------------------------------------------------------

ZUSATZ = {
    "d_luft.r",
    "pumpe.aus",
    "v5.o4",
    "d_licht5.r",
    "d_licht5.l",
    "d9.u",
    "v7.u1",
    "v7.o4",
    "d_mitte7.o",
}


def mit_zusatz():
    original = bau.pruefen

    def pruefen_mit_zusatz(alle_arten=False, ohne=()):
        original(alle_arten, ohne)

        # Diese Verbindungen ergänzt das Zusatznetz im Spiel.
        gewollt = {
            "d_licht5 bekommt kein strom an d_licht5.r",
            "d9 ist nirgends angeschlossen",
            "pumpe.aus bleibt offen",
            "notreaktor bekommt kein wasser an notreaktor.kuehlung",
            "notreaktor.kuehlung bleibt offen",
        }

        bau.fehler[:] = [
            t for t in bau.fehler if t not in gewollt
        ]

        anschluesse = [
            (plan(anschluss(e)[0]), e.split(".")[0])
            for e in ZUSATZ
        ]

        def zusatzkappe(q):
            return any(
                q[-1] == n
                and all(abs(q[i] - p[i]) < 0.002 for i in range(3))
                for p, n in anschluesse
            )

        P["kappen"] = [
            q for q in P.get("kappen", [])
            if not zusatzkappe(q)
        ]

    bau.pruefen = pruefen_mit_zusatz
    try:
        return fertig()
    finally:
        bau.pruefen = original


mit_zusatz()

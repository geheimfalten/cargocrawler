"""Werftschiff mit Werkhalle und Außenanlagen.

Aufruf:
    python tools/plan_werftschiff.py

Einrichtung und Außenanlagen:
    world/werftbau.gd
"""

from schiffbau import *


beginne("werftschiff", "Werftschiff", start=(0, 0, 20.0), mitte=17)
P["zusatz"] = "werftbau"


# 1. Räume und Durchgänge

raum(
    "maschine", "Maschinenraum",
    (-3.4, 3.4), (-2.8, 2.8), (3.6, 12.4), "reaktor",
)
raum(
    "werkhalle", "Werkhalle",
    (-3.4, 3.4), (-1.9, 2.1), (13.8, 27.0), "schiff",
)
raum(
    "bruecke", "Brücke",
    (-2.2, 2.2), (-1.2, 1.6), (28.4, 32.0), "schiff",
)

durchgang("maschine", "werkhalle")
durchgang("werkhalle", "bruecke")

einstieg("luke", "werkhalle", "steuerbord", 20.4, halb=5.4)
einstieg("luke_bb", "werkhalle", "backbord", 24.0, halb=5.4)


# 2. Rumpf und Antrieb

rumpfteil(
    "rumpf",
    breite=10.8,
    hoehe=9.2,
    laenge=33.2,
    meide=[
        (4.6, 7.4),
        (19.0, 21.8),
        (22.6, 25.4),
    ],
)

for z in (1, -1):
    antriebsgondel(z, "rumpf", 5.4, 1.35, 6.0, wand=3.6)


# 3. Maschinenraum

im_raum("reaktor", "reaktor", "maschine", 0, 8.4)
an_wand("schrank", "schaltschrank", "maschine", "backbord", 8.4)

an_wand(
    "v1", "verteiler", "maschine", "backbord",
    10.4, y=0.9, titel="Verteiler K1", licht=["maschine"],
)
an_wand(
    "v1b", "verteiler", "maschine", "steuerbord",
    8.2, y=0.9, titel="Verteiler K3",
)
an_wand(
    "d1", "dose", "maschine", "bug",
    0, y=2.2, titel="Dose K3",
)
an_wand(
    "akku", "akkubank", "maschine", "bug",
    -2.0, variante="haushalt",
)

im_raum("tank_1", "tank", "maschine", 2.25, 9.9)
an_wand(
    "ventil", "ventil", "maschine", "steuerbord",
    6.6, y=-1.6,
)
im_raum(
    "pumpe", "pumpe", "maschine",
    2.3, 4.4, variante="eigenbau",
)
im_raum("vz", "verzweiger_sprit", "maschine", 0.6, 4.2)
im_raum("wassertank", "wassertank", "maschine", -2.3, 5.8)
an_wand(
    "wasser", "wasseraufbereiter", "maschine", "heck",
    -0.75, y=1.2,
)

for n in ("reaktor", "tank_1", "pumpe", "vz", "wassertank"):
    gestell(n)


# 4. Werkhalle

an_wand(
    "v3", "verteiler", "werkhalle", "heck",
    -2.05, y=0.72,
    titel="Verteiler V3", licht=["werkhalle"],
)

an_wand(
    "d_innen", "dose", "werkhalle", "bug",
    -2.05, y=1.4, titel="Werkhalle und Instrumente",
)
an_wand(
    "d_aussen", "dose", "werkhalle", "steuerbord",
    18.0, y=1.4, titel="Außenanlagen",
)


an_wand(
    "d_mitte", "dose", "werkhalle", "backbord",
    19.6, y=1.7, titel="Dose Werkhalle",
)


# 5. Brücke
# Die Bugwand bleibt für die Kanzel frei.
# Die beiden Wandrechner sitzen auf den seitlichen Wandstücken.

an_wand(
    "v2", "verteiler", "bruecke", "backbord",
    29.0, y=0.6, titel="Verteiler K2",
    licht=["bruecke"], variante="haushalt",
)
an_wand("steuer", "steuercomputer", "bruecke", "backbord", 30.7)
an_wand("kurs", "kursrechner", "bruecke", "heck", -1.6)
an_wand(
    "p_bruecke", "brueckenpult", "bruecke", "steuerbord",
    30.0, steuert=["triebwerk_sb", "triebwerk_bb"],
)


# 6. Beleuchtung

deckenlicht("v1", "maschine")
deckenlicht("v2", "bruecke")
deckenlicht("v3.o2", "werkhalle")


# 7. Treibstoff und Kühlwasser

verlege("tank_1", "ventil.a", r=0.07)
verlege("ventil.b", "pumpe.ein", r=0.07)
verlege("pumpe.aus", "vz", r=0.07)

gondelrohr(1, "vz")
gondelrohr(-1, "vz")

verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")


# 8. Bordnetz

verlege("reaktor", "schrank")
verlege("schrank", "v1")
verlege("schrank", "d1")
verlege("d1", "v1b")
verlege("v1", "d_bb")
verlege("v1b", "d_sb")
verlege("v1b", "pumpe")
verlege("v1", "wasser")

verlege("v1", "v3.o1")
verlege("v3.o3", "d_mitte")
verlege("d_mitte", "d_innen.u")
verlege("d_innen", "v2")
verlege("v3.u4", "d_aussen.l")
verlege("v3.u1", "akku")

verlege("v2", "steuer")
verlege("v2", "kurs")
verlege("v2", "p_bruecke")


# 9. Beute und Reparaturmaterial

beute("maschine", "mechanik", 4)
beute("bruecke", "persoenlich", 3)
flickzeug(-0.5, -0.4, 29.0)

fertig()

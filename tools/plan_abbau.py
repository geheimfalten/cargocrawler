"""Abbaustation am Asteroiden.

Aufruf:
    python tools/plan_abbau.py

Einrichtung und Außenanlagen:
    world/abbaubau.gd
"""

from schiffbau import *


beginne("abbau", "Abbaustation", start=(0, 0, 17.4), mitte=14)
P["zusatz"] = "abbaubau"


# 1. Räume und Durchgänge

raum(
    "maschine", "Maschinenraum",
    (-3.4, 3.4), (-2.8, 2.8), (3.6, 12.4), "reaktor",
)
raum(
    "stand", "Leitstand",
    (-3.2, 3.2), (-1.6, 1.9), (13.8, 20.6), "schiff",
)
raum(
    "bruecke", "Brücke",
    (-2.6, 2.6), (-1.2, 1.8), (21.9, 26.3), "schiff",
)

durchgang("maschine", "stand")
durchgang("stand", "bruecke")
einstieg("luke", "stand", "steuerbord", 17.2, halb=5.4)


# 2. Rumpf und Antrieb

rumpfteil(
    "rumpf",
    breite=10.8,
    hoehe=9.2,
    laenge=29,
    meide=[(4.6, 7.4), (15.8, 18.6)],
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


# 4. Leitstand

an_wand(
    "v3", "verteiler", "stand", "heck",
    -2.05, y=0.72,
    titel="Verteiler V3", licht=["stand"],
)

an_wand(
    "d_innen", "dose", "stand", "bug",
    -2.05, y=1.5, titel="Leitstand und Erzlager",
)
an_wand(
    "d_aussen", "dose", "stand", "steuerbord",
    14.6, y=1.4, titel="Außenanlagen",
)


# 5. Brücke

an_wand(
    "v2", "verteiler", "bruecke", "backbord",
    22.7, y=0.6, titel="Verteiler K2",
    licht=["bruecke"], variante="haushalt",
)
an_wand("steuer", "steuercomputer", "bruecke", "backbord", 24.5)
an_wand("kurs", "kursrechner", "bruecke", "steuerbord", 23.1)
an_wand(
    "p_bruecke", "brueckenpult", "bruecke", "bug",
    0, steuert=["triebwerk_sb", "triebwerk_bb"],
)


# 6. Beleuchtung

deckenlicht("v1", "maschine")
deckenlicht("v2", "bruecke")
deckenlicht("v3.o2", "stand")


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
verlege("v3.o3", "v2")
verlege("v3.o4", "d_innen.u")
verlege("v3.u4", "d_aussen.l")

# Die Akkubank sitzt weiterhin im Maschinenraum.
# Der Leitstand ist der nächste Verteiler auf dem Weg zur Brücke.
verlege("v3.u1", "akku")

verlege("v2", "steuer")
verlege("v2", "kurs")
verlege("v2", "p_bruecke")


# 9. Beute und Reparaturmaterial

beute("maschine", "mechanik", 4)
beute("bruecke", "persoenlich", 3)
flickzeug(-0.5, -0.4, 22.5)

fertig()

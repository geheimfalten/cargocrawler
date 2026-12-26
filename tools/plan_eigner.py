"""Das eigene Schiff, noch unfertig: fuenf Plaetze sind leer, und genau dafuer sammelt man Teile (Hud.NEEDS).   python tools/plan_eigner.py
Batteriekern: ohne ihn bleibt alles dunkel. Navigationscomputer: ohne ihn zuenden die Triebwerke nicht. Dazu Cockpit, kleiner Tank und Schubduese."""
from schiffbau import *

beginne("eigner", "Dein Schiff", start=(-0.6, 0.2, 13.0), mitte=10)
raum("maschine", "Maschinenraum", (-3.4, 3.4), (-2.8, 2.8), (3.6, 12.4), "reaktor")
raum("bruecke", "Brücke", (-2.6, 2.6), (-1.2, 1.8), (13.8, 20.2), "schiff")
durchgang("maschine", "bruecke")
einstieg("luke", "bruecke", "backbord", 18.8, halb=5.4)
rumpfteil("rumpf", breite=10.8, hoehe=9.2, laenge=23.4, meide=[(4.6, 7.4)], fehlt=[[1, 3.6, 0]])
for z in (1, -1):
    antriebsgondel(z, "rumpf", 5.4, 1.35, 6.0, wand=3.6)

im_raum("reaktor", "reaktor", "maschine", 0, 8.4)
an_wand("schrank", "schaltschrank", "maschine", "backbord", 8.4)
an_wand("v1", "verteiler", "maschine", "backbord", 10.4, y=0.9, titel="Verteiler K1", licht=["maschine"], variante="eigenbau")
an_wand("v1b", "verteiler", "maschine", "steuerbord", 8.2, y=0.9, titel="Verteiler K3")
an_wand("d1", "dose", "maschine", "bug", 0, y=2.2, titel="Dose K3")
an_wand("akku", "akkubank", "maschine", "bug", -2.0, variante="eigenbau", voll=0)
im_raum("tank_1", "tank", "maschine", 2.25, 9.9, variante="eigenbau")
an_wand("ventil", "ventil", "maschine", "steuerbord", 6.6, y=-1.6)
im_raum("pumpe", "pumpe", "maschine", 2.3, 4.4)
im_raum("vz", "verzweiger_sprit", "maschine", 0.6, 4.2)
im_raum("wassertank", "wassertank", "maschine", -2.3, 5.8)
an_wand("wasser", "wasseraufbereiter", "maschine", "heck", -0.75, y=1.2, variante="eigenbau")
im_raum("reserve", "reservetank", "maschine", 2.45, 10.6, an="decke", titel="Kleiner Tank", leer=True)
modul("d_heck", "dose", (-1.5, -1.5, 3.2), 180, raum="zw_rumpf", titel="Dose T3")   # aussen an der Rueckwand des Maschinenraums
balken((-1.75, -1.5, 3.36), (-1.25, -1.5, 3.36), 0.5, 0.1)
modul("duese", "steuerduese", (0, -2.3, -0.45), raum="", leer=True)
for x in (-0.44, 0.44):   # Haltegabel der Schubduese am Heck
    balken((x, -2.85, -0.2), (x, -1.75, -0.2), 0.08, 0.08)
    for y in (-2.85, -1.75):
        balken((x, y, -0.2), (x, y, 0.45), 0.08, 0.08, "rumpf")
an_wand("v2", "verteiler", "bruecke", "backbord", 14.6, y=0.6, titel="Verteiler K2", licht=["bruecke"], variante="haushalt")
an_wand("steuer", "steuercomputer", "bruecke", "backbord", 16.4)
im_raum("cockpit", "cockpit", "bruecke", 1.35, 15.4, leer=True)
an_wand("kurs", "kursrechner", "bruecke", "steuerbord", 18.4, voll=0)
an_wand("fernseher", "fernseher", "bruecke", "steuerbord", 14.75, y=1.2)
an_wand("fueller", "fueller", "maschine", "backbord", 10.3)
an_wand("p_bruecke", "brueckenpult", "bruecke", "bug", 0, steuert=["triebwerk_sb", "triebwerk_bb", "duese"])
for n in ("reaktor", "tank_1", "pumpe", "vz", "wassertank", "reserve", "cockpit"):
    gestell(n)

deckenlicht("v1", "maschine")
deckenlicht("v2", "bruecke")
verlege("tank_1", "ventil.a", r=0.07)
verlege("ventil.b", "pumpe.ein", r=0.07)
verlege("pumpe.aus", "vz", r=0.07)
gondelrohr(1, "vz")
gondelrohr(-1, "vz")
verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")
verlege("reserve", "duese")
for a, b in (("reaktor", "schrank"), ("schrank", "v1"), ("schrank", "d1"), ("d1", "v1b"), ("v1", "d_bb"), ("v1b", "d_sb"), ("v1b", "pumpe"), ("v1", "wasser"), ("v1", "v2"), ("v1", "d_heck"), ("d_heck", "duese"),
             ("v2", "akku"), ("v2", "steuer"), ("v2", "kurs"), ("v2", "p_bruecke"), ("v2", "cockpit"), ("v2", "fernseher"), ("v1", "fueller")):
    verlege(a, b)
flickzeug(-0.5, -0.4, 14.6)
beute("maschine", "mechanik", 3)
fertig()

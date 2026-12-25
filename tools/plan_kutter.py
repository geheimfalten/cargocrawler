"""Beispiel zu SCHIFFBAU.md: ein kleiner Kutter, nur mit den Bauweisen aus tools/schiffbau.py.   python tools/plan_kutter.py
Ansehen: ort=pruefschiff plan=kutter"""
from schiffbau import *

beginne("kutter", "Kutter", start=(0, 0.2, 11.4), mitte=10)

# 1. Raeume und Tueren
raum("maschine", "Maschinenraum", (-3.4, 3.4), (-2.8, 2.8), (3.6, 12.4), "reaktor")
raum("bruecke", "Brücke", (-2.6, 2.6), (-1.2, 1.8), (13.8, 18.2), "schiff")
durchgang("maschine", "bruecke")
einstieg("luke", "bruecke", "steuerbord", 16.6, halb=5.4)

# 2. Rumpf und Antrieb
rumpfteil("rumpf", breite=10.8, hoehe=9.2, laenge=21, meide=[(4.6, 7.4)])
for z in (1, -1):
    antriebsgondel(z, "rumpf", 5.4, 1.35, 6.0, wand=3.6)

# 3. Module
im_raum("reaktor", "reaktor", "maschine", 0, 8.4)
an_wand("schrank", "schaltschrank", "maschine", "backbord", 8.4)
an_wand("v1", "verteiler", "maschine", "backbord", 10.4, y=0.9, titel="Verteiler K1", licht=["maschine"])   # variante="eigenbau" haengt ein anderes Modell an dieselbe Stelle
an_wand("v1b", "verteiler", "maschine", "steuerbord", 8.2, y=0.9, titel="Verteiler K3")
an_wand("d1", "dose", "maschine", "bug", 0, y=2.2, titel="Dose K3")
an_wand("akku", "akkubank", "maschine", "bug", -2.0, variante="haushalt")
im_raum("tank_1", "tank", "maschine", 2.25, 9.9)
an_wand("ventil", "ventil", "maschine", "steuerbord", 6.6, y=-1.6)
im_raum("pumpe", "pumpe", "maschine", 2.3, 4.4, variante="eigenbau")
im_raum("vz", "verzweiger_sprit", "maschine", 0.6, 4.2)
im_raum("wassertank", "wassertank", "maschine", -2.3, 5.8)
an_wand("wasser", "wasseraufbereiter", "maschine", "heck", -0.75, y=1.2)
an_wand("v2", "verteiler", "bruecke", "backbord", 14.6, y=0.6, titel="Verteiler K2", licht=["bruecke"], variante="haushalt")
an_wand("steuer", "steuercomputer", "bruecke", "backbord", 16.4)
an_wand("kurs", "kursrechner", "bruecke", "steuerbord", 15.0)
an_wand("p_bruecke", "brueckenpult", "bruecke", "bug", 0, steuert=["triebwerk_sb", "triebwerk_bb"])
for n in ("reaktor", "tank_1", "pumpe", "vz", "wassertank"):
    gestell(n)

# 4. Leitungen: Lampen, dicke Rohre, Kabel
deckenlicht("v1", "maschine")
deckenlicht("v2", "bruecke")
verlege("tank_1", "ventil.a", r=0.07)
verlege("ventil.b", "pumpe.ein", r=0.07)
verlege("pumpe.aus", "vz", r=0.07)
gondelrohr(1, "vz")
gondelrohr(-1, "vz")
verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")
verlege("reaktor", "schrank")
verlege("schrank", "v1")
verlege("schrank", "d1")
verlege("d1", "v1b")
verlege("v1", "d_bb")
verlege("v1b", "d_sb")
verlege("v1b", "pumpe")
verlege("v1", "wasser")
verlege("v1", "v2")
verlege("v2", "akku")
verlege("v2", "steuer")
verlege("v2", "kurs")
verlege("v2", "p_bruecke")

beute("maschine", "mechanik", 4)
beute("bruecke", "persoenlich", 3)
flickzeug(-0.5, -0.4, 14.4)
fertig()

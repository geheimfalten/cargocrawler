"""Haendlerschiff Tauschhof: Schrott und Container, auf beiden Seiten offen.   python tools/plan_tauschhof.py   Ansehen: ort=tauschhof"""
from schiffbau_handel import *

L = 13
br = huelle("tauschhof", "Tauschhof", "halle", "Ladehof", L)
for n, z in (("tor", "steuerbord"), ("tor2", "backbord")):
    einstieg(n, "halle", z, 20.4, halb=HALB, breite=5.0, hoehe=4.4, y=-2.0)
rumpf_und_antrieb(L)
technik("halle", br, L)
fuehler_technik()

an_wand("vh2", "verteiler", "halle", "bug", -2.2, y=2.3, titel="Verteiler K5")
an_wand("dh", "dose", "halle", "backbord", 18.8, y=2.8, titel="Dose K4")
modul("kran", "kran", (0.4, 3.2, 20.4), rz=180, raum="halle", arm=[0.4, 3.2, 20.4], park=[0, 2.4, 2.8])
an_wand("p_kran", "kranpult", "halle", "heck", 1.5, steuert=["kran"])
an_wand("presse", "presse", "halle", "bug", -2.9)
an_wand("waage", "waage", "halle", "bug", 1.7)
theke = wandmoebel("hl_theke", "halle", "steuerbord", 24.9)
modul("kasse", "kasse", (theke[0][0], theke[0][1] + 0.55 + 0.38, 24.9), 90, raum="halle")
moebel("hl_schuldenbuch", "halle", theke[0][0] - 0.1, 24.0, 90, y=theke[0][1] + 0.585)
an_wand("schirm", "grossanzeige", "halle", "bug", 2.85, y=1.1)
an_wand("schrift", "laufschrift", "halle", "bug", 0.2, y=2.7)
an_wand("auto", "automatik", "halle", "heck", -1.6)
an_wand("f_halle", "fuehler_bewegung", "halle", "steuerbord", 23.4, y=2.5, titel="Bewegungsfühler Hof")

for s in (15.0,):
    o = wandmoebel("hl_containergestell", "halle", "backbord", 16.1)
    ware("frachtcontainer", o, 0, -0.62, 0.0, tag=(0.6, -0.8, -0.92), art="gross")
o = wandmoebel("hl_containergestell", "halle", "steuerbord", 16.1)
ware("frachtcontainer", o, 0, -0.62, 0.0, tag=(0.6, -0.8, -0.92), art="gross")
for x, s in ((-1.7, 16.6), (-0.9, 16.6)):
    pass
o = moebel("hl_palettenboden", "halle", -0.9, 18.2, 0)
for k in range(2):
    ware("hl_schrottwuerfel", o, -0.38 + k * 0.76, 0.1, 0, tag=(-0.38 + k * 0.76, 0.02, -0.63), art="gross")
o = moebel("hl_palettenboden", "halle", -0.9, 22.8, 0)
for k in range(2):
    ware("hl_schrottwuerfel", o, -0.38 + k * 0.76, 0.1, 0, tag=(-0.38 + k * 0.76, 0.02, -0.63), art="gross")
wandmoebel("hl_hakenwand", "halle", "backbord", 24.2, y=-0.6)
moebel("hl_sackkarre", "halle", -3.7, 23.4, -90)
moebel("hl_tauschtisch", "halle", 1.6, 23.2, 0)
for z in (1, -1):
    aussen("hl_grosses_schild", 6.42 * z, 3.2, 20.4, -90 * z)
aussen("hl_reklamefigur", 6.7, -2.9, 24.0, -90)
laden("kasse", "waage", "halle", "TAUSCHHOF", "Schrott rein, Container raus", "WIR NEHMEN AUCH KAPUTTES")

leitungen("halle")
kabel_technik()
verlege("vh", "dh")
verlege("dh", "vh2")
verlege("vh2", "v2")
verlege("dh", "kran")
verlege("vh", "p_kran")
verlege("vh", "auto")
for n in ("schirm", "presse", "waage", "schrift"):
    verlege("vh2", n)
an_wand("dh2", "dose", "halle", "steuerbord", 26.0, y=2.4, titel="Dose K6")
verlege("vh2", "dh2")
for n in ("kasse", "f_halle"):
    verlege("dh2", n)

regel("f_halle", 0, "schirm", "Programm", 4)
regel("f_leck", 0, "warnung", "Licht", 1)
regel("f_waerme", 0, "reaktor", "Leistung", 0)
regel("reserve", 0, "schirm", "Programm", 1)
fertig()

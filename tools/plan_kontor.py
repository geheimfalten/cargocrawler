"""Haendlerschiff Kontor: Module in einer offenen Warenhalle.   python tools/plan_kontor.py   Ansehen: ort=kontor"""
from schiffbau_handel import *

L = 14
br = huelle("kontor", "Kontor", "halle", "Warenhalle", L)
einstieg("tor", "halle", "steuerbord", 20.8, halb=HALB, breite=4.0, hoehe=3.4, y=-1.6)
rumpf_und_antrieb(L)
technik("halle", br, L)
fuehler_technik()

# Laden: Kasse gleich hinter dem Tor, Waage gegenueber
theke = wandmoebel("hl_theke", "halle", "steuerbord", 25.4)
modul("kasse", "kasse", (theke[0][0], theke[0][1] + 0.55 + 0.38, 25.4), 90, raum="halle")
moebel("hl_schuldenbuch", "halle", theke[0][0] - 0.1, 24.5, 90, y=theke[0][1] + 0.585)
an_wand("waage", "waage", "halle", "bug", -2.6)
an_wand("vh2", "verteiler", "halle", "backbord", 23.4, y=2.3, titel="Verteiler K5")
an_wand("vh3", "verteiler", "halle", "bug", -3.6, y=1.5, titel="Verteiler K7")
an_wand("dh", "dose", "halle", "backbord", 17.0, y=2.9, titel="Dose K4")
an_wand("schirm", "grossanzeige", "halle", "backbord", 20.2, y=1.9)
an_wand("schrift", "laufschrift", "halle", "bug", 0, y=1.7)
an_wand("auto", "automatik", "halle", "bug", 2.3)
an_wand("f_halle", "fuehler_bewegung", "halle", "steuerbord", 23.4, y=2.4, titel="Bewegungsfühler Halle")
an_wand("schild", "leuchtschild", "halle", "heck", 0.0, y=0.55)

# Ausstellung
sockel("reaktor", "halle", -2.95, 16.2, 180 + 90, titel="Kompaktreaktor KR-0")
sockel("f_pumpe", "halle", -2.95, 18.6, -90)
sockel("schubduese", "halle", -2.95, 21.0, -90, titel="Schubdüse SD-10")
sockel("tank", "halle", -2.95, 23.4, -90, kipp=90, titel="Treibstofftank T-20")
sockel("cockpit", "halle", 0.5, 16.9, 0, titel="Cockpitkanzel CK-2")
sockel("rt_steuercomputer", "halle", 0.0, 24.2, 0, titel="Zentralcomputer SC-7")
regal("halle", "steuerbord", 15.4, ["batteriekern", "batteriekern"], ["navcomputer", "navcomputer", "j_servomotor", "j_kabelbaum"], ["r_drahtspule", "r_drahtspule", "r_drahtspule", "schlauchkupplung", "schlauchkupplung", "schlauchkupplung", "r_kleinmotor"], ["rt_dose", "rt_dose", "rt_fuehler_bewegung", "rt_fuehler_leck", "rt_warnleuchte"])
regal("halle", "heck", 2.75, ["batteriekern", "batteriekern"], ["j_netzteil", "j_netzteil", "j_kuehlkoerper", "r_kleinmotor", "r_kleinmotor", "j_servomotor"], ["r_drahtspule", "r_drahtspule", "r_drahtspule", "schlauchkupplung", "schlauchkupplung", "schlauchkupplung"], ["rt_fuehler_waerme", "rt_fuehler_waerme", "rt_fuehler_bewegung", "rt_fuehler_bewegung", "rt_fuehler_leck"])
regal("halle", "steuerbord", 15.4, ["rt_dose", "rt_dose", "j_netzteil"], ["batteriekern", "navcomputer"], ["rt_warnleuchte", "rt_warnleuchte", "rt_fuehler_leck", "rt_fuehler_leck"], ["au_duesenpatrone", "au_schneidkopf", "j_kabelbaum", "j_datenkabel"], y=0.56)
wandmoebel("hl_hakenwand", "halle", "heck", -2.7, y=-1.2)
moebel("hl_reklamefigur", "halle", 3.2, 18.2, 60)
moebel("hl_lichterkette", "halle", 0, 17.4, 0, y=2.9, fest=False)
moebel("hl_lichterkette", "halle", 0, 24.4, 0, y=2.9, fest=False)
moebel("hl_sackkarre", "halle", 3.5, 23.3, 90)
aussen("hl_grosses_schild", 6.42, 2.75, 20.8, 90 + 180)
laden("kasse", "waage", "halle", "KONTOR", "Maschinen, geprüft und angeschlossen", "TRITT EIN, ALLES IST ANGESCHLOSSEN")

# Leitungen
leitungen("halle")
kabel_technik()
verlege("vh", "dh")
verlege("dh", "schirm")
verlege("dh", "vh2")
verlege("vh2", "vh3")
verlege("vh3", "v2")
for n in ("waage", "schrift", "auto"):
    verlege("vh3", n)
verlege("vh.u3", "schild")
an = [q for q in ("kasse", "f_halle")]
an_wand("dh2", "dose", "halle", "bug", 3.6, y=2.4, titel="Dose K6")
verlege("vh3", "dh2")
for n in an:
    verlege("dh2", n)

regel("f_halle", 0, "schirm", "Programm", 4)
regel("f_leck", 0, "warnung", "Licht", 1)
regel("f_waerme", 0, "reaktor", "Leistung", 0)
regel("reserve", 0, "schirm", "Programm", 1)
fertig()

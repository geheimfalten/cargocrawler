"""Ausstellungshalle: jede Modulart mit allen Ausfuehrungen nebeneinander.   python tools/plan_messe.py
Ansehen: ort=pruefschiff plan=messe. Neue Ausfuehrungen aus tools/steckbriefe.py erscheinen von selbst."""
from schiffbau import *

REIHEN = ["pumpe", "ventil", "druckregler", "verteiler", "schwerkraftplatte", "akkubank", "flutlicht", "funkgeraet", "steuercomputer", "wasseraufbereiter", "luftaufbereiter", "pflanzregal", "steuerduese", "reaktor", "triebwerk", "tank"]
LINIEN = ["", "eigenbau", "haushalt", "industrie", "baureihe1", "baureihe9"]   # Spalten von Backbord nach Steuerbord
SPALTE, GANG = 3.1, 1.9

tief = [max(MASS[ART[a]["modell"]][1][2], 0.9) + GANG for a in REIHEN]
lang = sum(tief) + 3.0
S0 = 13.0
beginne("messe", "Modulmesse", start=(0, 0.3, S0 + lang - 1.2), mitte=S0 + lang / 2)

raum("maschine", "Technik", (-3.4, 3.4), (-2.8, 2.8), (3.6, 11.4), "reaktor")
raum("halle", "Halle", (-9.6, 9.6), (-2.8, 3.0), (S0, S0 + lang), "schiff")
durchgang("maschine", "halle")
einstieg("tor_bug", "halle", "steuerbord", S0 + lang - 3.0, halb=12.0, breite=2.0, hoehe=2.4)
rumpfteil("rumpf", breite=24, hoehe=11, laenge=S0 + lang + 3.4)

# Ausstellung: vorn am Eingang die kleinen Geraete, hinten Triebwerke und Tanks
s = S0 + lang - 2.6
for a, t in zip(REIHEN, tief):
    s -= t
    for i, l in enumerate(LINIEN):
        if l == "" or l in ART[a].get("varianten", {}):
            ausstellen(a, "halle", (i - 2.5) * SPALTE, s + (t - GANG) / 2, l)

# Strom und Kuehlung fuer das Hallenlicht
im_raum("reaktor", "reaktor", "maschine", 0, 7.4)
im_raum("wassertank", "wassertank", "maschine", -2.3, 5.8)
an_wand("wasser", "wasseraufbereiter", "maschine", "heck", -0.75, y=1.2)
an_wand("akku", "akkubank", "maschine", "steuerbord", 5.4)
an_wand("v1", "verteiler", "maschine", "steuerbord", 8.4, y=0.9, titel="Verteiler K1", licht=["maschine"])
an_wand("v2", "verteiler", "halle", "heck", 2.4, y=1.2, titel="Verteiler K2", licht=["halle"])
gestell("reaktor")
gestell("wassertank")
deckenlicht("v1", "maschine")
deckenlicht("v2", "halle", je=5.5, neben=-5.2)
deckenlicht("v2", "halle", je=5.5, neben=5.2)
verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")
verlege("reaktor", "v1")
verlege("v1", "akku")
verlege("v1", "wasser")
verlege("v1", "v2")
fertig()

"""Ausstellungshalle: jede Modulart mit allen Ausfuehrungen nebeneinander.   python tools/plan_messe.py
Ansehen: ort=pruefschiff plan=messe. Neue Ausfuehrungen aus tools/steckbriefe.py erscheinen von selbst."""
from schiffbau import *

REIHEN = ["pumpe", "ventil", "druckregler", "verteiler", "schwerkraftplatte", "akkubank", "flutlicht", "funkgeraet", "steuercomputer", "wasseraufbereiter", "luftaufbereiter", "pflanzregal", "steuerduese", "reaktor", "triebwerk", "tank"]
LINIEN = ["", "eigenbau", "haushalt", "industrie", "baureihe1", "baureihe9"]   # Spalten von Backbord nach Steuerbord
SPALTE, GANG = 3.1, 1.9
# Modelle aus BAUTEILE.md, die noch nichts bewirken: Modell, Titel, kg, Wert. Wird eins ein echtes Modul, wandert es in tools/steckbriefe.py
ENTWUERFE = [
    ("nm_kondensator", "Kondensatorbank", 160, 320), ("nm_sicherung", "Sicherungsblock", 26, 85), ("nm_umschalter", "Umschalter", 18, 70), ("nm_zerfallsbatterie", "Zerfallsbatterie", 95, 720), ("nm_waermepumpe", "Wärmepumpe", 110, 290), ("nm_kreisel", "Kreiselblock", 60, 260),
    ("nm_teiledrucker", "Teiledrucker", 180, 640), ("nm_sortierer", "Erzsortierer", 150, 310), ("nm_co2filter", "CO2-Filter", 48, 150), ("nm_sauerstofferzeuger", "Sauerstofferzeuger", 105, 380), ("nm_loeschanlage", "Löschanlage", 32, 120), ("nm_zuggeraet", "Zuggerät", 58, 95),
    ("nm_klappradiator", "Klappradiator", 85, 210), ("nm_radar", "Radarsockel", 44, 190), ("nm_prallschild", "Prallschild", 130, 90), ("nm_magnetgreifer", "Magnetgreifer", 140, 240), ("nm_drohnenbucht", "Drohnenbucht", 62, 280), ("nm_flickdrohne", "Flickdrohne", 11, 340),
    ("nm_radiatorlamelle", "Radiatorlamelle", 9, 25), ("nm_radarbalken", "Radarbalken", 21, 110), ("nm_kreiselrad", "Kreiselrad", 75, 130), ("nm_sortierklappe", "Sortierklappe", 6, 12), ("nm_zeitschaltuhr", "Zeitschaltuhr", 4, 45), ("nm_druckkopf", "Druckkopf", 3, 95),
    ("nm_sicherungspatrone", "Sicherungspatrone", 0.6, 8), ("nm_co2patrone", "CO2-Patrone", 3, 22)]

tief = [max(MASS[ART[a]["modell"]][1][2], 0.9) + GANG for a in REIHEN]
eigene = [ENTWUERFE[i:i + 6] for i in range(0, len(ENTWUERFE), 6)]
tief_e = [max(max(MASS[e[0]][1][2] for e in r), 0.9) + GANG for r in eigene]
lang = sum(tief) + sum(tief_e) + 3.0
S0 = 13.0
beginne("messe", "Modulmesse", start=(0, 0.3, S0 + lang - 1.2), mitte=S0 + lang / 2)

raum("maschine", "Technik", (-3.4, 3.4), (-2.8, 2.8), (3.6, 11.4), "reaktor")
raum("halle", "Halle", (-9.6, 9.6), (-2.8, 3.0), (S0, S0 + lang), "schiff")
durchgang("maschine", "halle")
einstieg("tor_bug", "halle", "steuerbord", S0 + lang - 3.0, halb=12.0, breite=2.0, hoehe=2.4)
rumpfteil("rumpf", breite=24, hoehe=11, laenge=S0 + lang + 3.4)

# Ausstellung: vorn am Eingang die kleinen Geraete, hinten Triebwerke und Tanks
s = S0 + lang - 2.6
for r, t in zip(eigene, tief_e):   # ganz vorn die Entwuerfe
    s -= t
    for i, (modell, titel, kg, wert) in enumerate(r):
        ausstellen("pumpe", "halle", (i - 2.5) * SPALTE, s + (t - GANG) / 2, entwurf={"modell": modell, "titel": titel, "kg": kg, "wert": wert, "linie": "Entwurf", "info": "Entwurf: bewirkt noch nichts."})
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

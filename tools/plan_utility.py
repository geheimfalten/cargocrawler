"""Ausstellungshalle fuer die Werft-Bauteile ut_... (KONZEPT_UTILITY.md): alle Modelle nach Zweck gruppiert, mit Schild.
   python tools/plan_utility.py      Ansehen: ort=pruefschiff plan=utility
Neue Modelle erscheinen von selbst, sobald sie in data/masse.json stehen (godot -s tools/masse.gd) und ut_ heissen."""
from schiffbau import *

GRUPPEN = [("Fracht und Verpackung", ("ut_container", "ut_stase", "ut_palette", "ut_fass", "ut_kisten", "ut_verpackung", "ut_frachtgabel", "ut_zurr", "ut_lukendeckel")),
           ("Schweissen", ("ut_schweiss", "ut_flick")),
           ("Greifarme", ("ut_arm", "ut_kopf", "ut_greifarm")),
           ("Feldtechnik", ("ut_traktor", "ut_feld")),
           ("Sprengstoff", ("ut_spreng", "ut_ladung", "ut_haft", "ut_zuend", "ut_bohrloch")),
           ("Geruest und Nachruestung", ("ut_geruest", "ut_strebe", "ut_anbau")),
           ("Lampen", ("ut_lampe",)),
           ("Instrumente und Crew", ("ut_monitor", "ut_skalen", "ut_pult", "ut_kanzel", "ut_ruhe", "ut_funk", "ut_service", "ut_pegel"))]
BREIT, GANG, RAND = 15.0, 1.5, 0.9       # halbe Hallenbreite, Luft zwischen Reihen, Luft zwischen Stuecken

alle = sorted(k for k in MASS if k.startswith("ut_"))
gruppiert = []
for titel, pre in GRUPPEN:
    gruppiert += [k for k in alle if k.startswith(pre) and k not in gruppiert]
gruppiert += [k for k in alle if k not in gruppiert]

reihen, aktuell, breite = [], [], 0.0
for k in gruppiert:
    w = max(MASS[k][1][0], 0.7) + RAND
    if breite + w > 2 * BREIT - 2.0 and aktuell:
        reihen.append(aktuell)
        aktuell, breite = [], 0.0
    aktuell.append(k)
    breite += w
if aktuell:
    reihen.append(aktuell)
tiefen = [max(max(MASS[k][1][2], MASS[k][1][1] * 0.3, 0.9) for k in r) + GANG for r in reihen]

S0 = 13.0
lang = sum(tiefen) + 3.0
beginne("utility", "Werftbauteile", start=(0, 0.3, S0 + lang - 1.2), mitte=S0 + lang / 2)
raum("maschine", "Technik", (-3.4, 3.4), (-2.8, 2.8), (3.6, 11.4), "reaktor")
raum("halle", "Halle", (-BREIT, BREIT), (-2.8, 3.0), (S0, S0 + lang), "schiff")
durchgang("maschine", "halle")
einstieg("tor_bug", "halle", "steuerbord", S0 + lang - 3.0, halb=BREIT + 2.4, breite=2.0, hoehe=2.4)
rumpfteil("rumpf", breite=2 * BREIT + 4.8, hoehe=11, laenge=S0 + lang + 3.4)

s = S0 + lang - 2.6
for r, t in zip(reihen, tiefen):
    s -= t
    x = -sum(max(MASS[k][1][0], 0.7) + RAND for k in r) / 2
    for k in r:
        w = max(MASS[k][1][0], 0.7) + RAND
        titel = k[3:].replace("_", " ").title()
        ausstellen("pumpe", "halle", round(x + w / 2, 3), round(s + (t - GANG) / 2, 3),
                   entwurf={"modell": k, "titel": titel, "kg": 40, "wert": 100, "linie": "Werft", "info": "Entwurf: bewirkt noch nichts."})
        x += w

im_raum("reaktor", "reaktor", "maschine", 0, 7.4)
im_raum("wassertank", "wassertank", "maschine", -2.3, 5.8)
an_wand("wasser", "wasseraufbereiter", "maschine", "heck", -0.75, y=1.2)
an_wand("akku", "akkubank", "maschine", "steuerbord", 5.4)
an_wand("v1", "verteiler", "maschine", "steuerbord", 8.4, y=0.9, titel="Verteiler K1", licht=["maschine"])
an_wand("v2", "verteiler", "halle", "heck", 2.4, y=1.2, titel="Verteiler K2", licht=["halle"])
gestell("reaktor")
gestell("wassertank")
deckenlicht("v1", "maschine")
for n in (-1, 1):
    deckenlicht("v2", "halle", je=5.5, neben=n * 8.0)
verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")
verlege("reaktor", "v1")
verlege("v1", "akku")
verlege("v1", "wasser")
verlege("v1", "v2")
print(len(alle), "Werftbauteile in", len(reihen), "Reihen")
fertig()

"""Huelle des Raetselschiffs: Lage der acht Raeume, Gaenge, Zwischenraeume, Steigschacht, Turm und Rumpf.
Grundlage fuer die Schnittzeichnungen (tools/schnitte.py) und fuer den fertigen Plan (tools/plan_raetsel.py), der hier nur noch einrichtet.
Allein aufgerufen prueft es die leere Huelle:   python tools/plan_raetsel_huelle.py
Raummass der Risse: u nach rechts, w vom Hintergrund nach vorn, h nach oben. ort("4", u, w, h) rechnet ins Schiffsmass (x, y, s) um."""
from schiffbau import *

# Raum: (s bei u=0, x bei w=0, y bei h=0, Richtung). Richtung -1: Raum 7 und 8 laufen zum Heck zurueck, also gespiegelt zum Riss.
LAGE = {"1": (6.8, -3.0, -1.7, 1), "2": (23.0, -3.25, -1.7, 1), "3": (35.6, -4.0, -1.7, 1), "4": (57.3, -3.5, -1.7, 1),
        "5": (70.4, -3.5, -1.7, 1), "6": (84.5, -3.2, -1.7, 1), "7": (96.4, -3.3, 5.9, -1), "8": (82.3, -2.6, 6.2, -1)}
LAENGE_HECK, NAHT, LAENGE_BUG = 53.4, 53.4, 46.6
HALB_B, HALB_H, HALB_H_BUG = 6.0, 5.0, 4.3
STAMM = (4.85, 2.75)          # x, y des Hauptkabels im Zwischenraum, Steuerbord oben
KRIECH = (5.03, -1.15)        # x, y des Kriechwegs im Zwischenraum, Steuerbord unten


def ort(r, u, w, h):
    s, x, y, z = LAGE[r]
    return [round(x + w, 3), round(y + h, 3), round(s + u * z, 3)]


def huelle():
    beginne("raetsel", "Rätselschiff", start=(0, 0.0, 5.0), mitte=50.0)
    # Heck, Deck 0
    raum("vorraum", "Vorraum", (-1.5, 1.5), (-1.2, 1.2), (3.9, 6.4), "gang")
    raum("schacht", "Lüfterschacht", (-0.8, 0.8), (-0.8, 0.8), (6.8, 14.4), "schacht")
    raum("maschine", "Maschinenraum", (-3.0, 3.0), (-1.7, 1.7), (14.8, 21.4), "reaktor")
    raum("pumpen", "Pumpenraum", (-3.25, 3.25), (-1.7, 1.7), (23.0, 34.0), "reaktor")
    raum("lade", "Frachtraum", (-4.0, 4.0), (-1.7, 3.3), (35.6, 50.1), "laderaum")
    raum("hals", "Halsgang", (-1.2, 1.2), (-1.6, 0.9), (51.7, 55.7), "gang")
    # Bug, Deck 0
    raum("kranken", "Krankenstation", (-3.5, 3.5), (-1.7, 1.7), (57.3, 68.8), "crew", sek="bug")
    raum("kuehl", "Kühlraum", (-3.5, 3.5), (-1.7, 1.7), (70.4, 82.9), "schiff", sek="bug")
    raum("automatik", "Automatikraum", (-3.2, 3.2), (-1.7, 1.6), (84.5, 91.8), "crew", sek="bug")
    raum("leit", "Leitstand", (-3.2, 3.2), (-1.7, 1.6), (92.0, 97.0), "schiff", sek="bug")
    # Turm
    raum("steig", "Steigschacht", (-0.6, 0.6), (1.8, 5.7), (94.6, 95.8), "schacht", 0.12, sek="bug")
    raum("schleuse", "Schleusenraum", (-3.3, 3.3), (5.9, 9.3), (87.1, 96.4), "schiff", sek="turm")
    raum("bruecke", "Brücke", (-3.3, 3.3), (5.9, 9.3), (83.4, 86.9), "schiff", sek="turm")
    # Tueren
    durchgang("vorraum", "schacht", 1.5, 1.5, y=-0.75)
    durchgang("schacht", "maschine", 1.6, 1.6, y=-0.8)
    durchgang("maschine", "pumpen", 1.3, 1.6, y=-1.4)
    durchgang("pumpen", "lade", 1.5, 2.0, y=-1.55)
    durchgang("lade", "hals", 1.5, 1.9, y=-1.55)
    durchgang("hals", "kranken", 1.5, 1.9, y=-1.55)
    durchgang("kranken", "kuehl", 1.5, 1.9, x=0.4, y=-1.55)
    durchgang("kuehl", "automatik", 1.5, 1.9, y=-1.4)
    durchgang("automatik", "leit", 1.8, 2.0, y=-1.55)
    durchgang("schleuse", "bruecke", 1.8, 2.0, y=6.05)
    tuer((-0.6, 0.6), (1.6, 1.8), (94.6, 95.8))
    tuer((-0.6, 0.6), (5.7, 5.9), (94.6, 95.8))
    # Wege nach draussen: Einstieg im Heck, Bruchloch in Raum 4, Luke der Bruecke zum Ausleger
    einstieg("luke_heck", "vorraum", "steuerbord", 5.2, halb=HALB_B, y=-0.95)
    einstieg("bruchloch", "kranken", "backbord", 64.1, halb=HALB_B, breite=4.4, hoehe=2.4, y=-0.8, sek="bug")
    for l in VORGEMERKT["bug"]:      # einstieg() rechnet im Schiffsmass, Loecher stehen im Mass des Rumpfteils
        l[3], l[6] = l[3] - NAHT, l[6] - NAHT
    P["oeffnungen"].append(["luke_ausleger", -0.7, 6.15, 82.4, 0.7, 7.95, 83.4, "heck"])
    FREI.append(([-0.7, 6.15, 82.2], [0.7, 7.95, 83.4]))
    # Rumpf
    rumpfteil("rumpf", breite=HALB_B * 2, hoehe=HALB_H * 2, laenge=LAENGE_HECK, meide=[(4.4, 6.0)], kappen=[[], None])   # an der Naht offen, der Zwischenraum laeuft durch
    rumpfteil("bug", breite=HALB_B * 2, hoehe=HALB_H_BUG * 2, laenge=LAENGE_BUG, ort=(0, 0, NAHT), meide=[(61.7 - NAHT, 66.5 - NAHT), (94.4 - NAHT, 96.0 - NAHT)], kappen=[None, []])
    rumpfteil("turm", breite=9.4, hoehe=5.6, laenge=15.4, ort=(0, 7.6, 82.3), meide=[(12.1, 13.7)], kappen=[[[-0.8, -1.5, 0.8, 0.45]], []])   # Loch fuer die Luke zum Ausleger
    for n in ("bug", "turm"):        # Decktraeger weichen den grossen Raeumen aus, wie rumpfteil() es fuer das Heck selbst tut
        o = SEK[n]["_o"]
        SEK[n]["kaesten"] = [[q[0], q[1] - float(o[1]), q[2] + float(o[2]), q[3], q[4] - float(o[1]), q[5] + float(o[2])] for q in P["kaesten"] if q[6] == n and min(q[3] - q[0], q[4] - q[1]) > 2.2]
    fuge("bug", "hinten", "rumpf", kragen=True)
    loch("bug", "steig", (-0.75, 0.75), (HALB_H_BUG - 1.1, HALB_H_BUG), (94.4 - NAHT, 96.0 - NAHT), "oben")
    loch("turm", "steig", (-0.75, 0.75), (-2.8, -1.7), (12.1, 13.7), "unten")
    loch("turm", "luke_ausleger", (-0.8, 0.8), (-1.5, 0.45), (0.0, 1.1), "heck")
    for x in (-2.4, 2.4):          # Turm steht auf vier Stuetzen
        for s in (86.0, 93.2):
            balken((x, HALB_H_BUG - 0.15, s), (x, 4.95, s), 0.3, 0.3, farbe="orange")


if __name__ == "__main__":
    huelle()
    fertig(speichern=False)

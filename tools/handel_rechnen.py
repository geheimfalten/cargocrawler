"""Rechnet die Wirtschaft aus KONZEPT_HANDEL.md durch:   python tools/handel_rechnen.py
Alle Stellschrauben stehen oben. Werte und Gewichte kommen aus data/items.json, Triebwerkszahlen aus world/stellwerk.gd.
Annahmen ueber die Zeit (ZEIT) sind geschaetzt und muessen im Spiel gemessen werden."""
import json
import random
import statistics as st

ITEMS = json.load(open("data/items.json", encoding="utf8"))

# --- Stellschrauben ---------------------------------------------------------------------------------------
NETZ = 0.5            # Bergenetz: sofort, immer, aber nur halber Wert
ANKAUF = 0.75         # Haendler kauft
VERKAUF = 1.15        # Haendler verkauft
SATT = 0.94           # jedes weitere Stueck derselben Warengruppe bringt so viel vom vorigen Preis
ERHOLT = 0.25         # davon kommt je Umlauf (4 min) zurueck
MODUL_ORT = 1.25      # am passenden Ort zahlt ein Händler für Module so viel mehr
MODULE_JE_REISE = 4   # so viele nimmt man auf eine Reise mit
KASSE = 600           # so viel Geld hat ein Haendler dabei, darueber hinaus nur Tausch
SPRIT = 1.0           # Cr je kg Treibstoff
# Fracht: ganze Container. Je Ware Grundwert, Preis je Ort (fehlt sie, handelt dort niemand damit)
FRACHT_AN, FRACHT_AB = .95, 1.05      # Haendler kauft und verkauft
FRACHT_SATT = .88                     # jeder weitere Container derselben Ware
LADERAUM = 3                          # Container je Schiff
KG_JE_CONTAINER = 3                   # Mehrverbrauch je geladenem Container und Reise
FRACHT = {
    "Ersatzteile": (320, {"Gürtel": .75, "Eismond": 1.2, "Vulkanmond": 1.1, "Asteroidengürtel": 1.3}),
    "Vorräte": (240, {"Gürtel": 1.25, "Eismond": .8, "Sonnenspiegel": 1.2, "Relais": 1.4}),
    "Eis": (140, {"Eismond": .6, "Gürtel": 1.1, "Sonnenspiegel": 1.5, "Vulkanmond": 1.4}),
    "Erz": (170, {"Asteroidengürtel": .65, "Vulkanmond": .8, "Gürtel": 1.2, "Sonnenspiegel": 1.2}),
    "Elektronik": (480, {"Sonnenspiegel": .8, "Gürtel": 1.0, "Asteroidengürtel": 1.15, "Relais": 1.25}),
    "Medizin": (420, {"Relais": .85, "Gürtel": 1.05, "Vulkanmond": 1.25, "Asteroidengürtel": 1.15}),
}
# Orte: was dort billig ist und was fehlt. Alles andere 1.0. Schluessel sind die Kategorien aus items.json
ORTE = {
    "Gürtel": {"mechanik": .7, "komponente": .8, "elektronik": .9, "nahrung": 1.3, "medizin": 1.4},
    "Eismond": {"chemie": .7, "nahrung": 1.2, "mechanik": 1.3, "komponente": 1.3},
    "Vulkanmond": {"erz": .7, "chemie": .9, "medizin": 1.5, "nahrung": 1.3, "container": 1.3},
    "Sonnenspiegel": {"elektronik": .7, "versorgung": .8, "chemie": 1.4, "nahrung": 1.3},
    "Asteroidengürtel": {"erz": .7, "komponente": 1.4, "mechanik": 1.3, "versorgung": 1.3},
    "Relais": {"medizin": .8, "elektronik": 1.4, "persoenlich": 1.5, "nahrung": 1.5},
}
RUCKSACK = {"Hände": 0, "Turnbeutel": 12, "Tragegestell": 24}                                        # Felder
ZEIT = {"finden": 9, "weg": 24, "modul": 150, "handel": 60, "reise": 24, "anlegen": 45, "container": 35}               # Sekunden
SCHUB, GEMISCH = [.33, .67, 1.0], {"mager": .7, "normal": 1.0, "fett": 1.6}
KG_TRIEBWERK = .5

HAUFIG = {"sehr_haeufig": 8, "haeufig": 5, "gelegentlich": 2.5, "selten": 1, "sehr_selten": .4, "nur_herstellbar": 0}


def lose(n, rng):
    """So, wie es im Wrack herumtreibt: im Spiel liegen dort nur Ramsch, Komponenten und Vorraete."""
    w = [i for i in ITEMS if i["typ"] != "ausruestung"]
    return rng.choices(w, [HAUFIG[i["haeufigkeit"]] for i in w], k=n)


def fuellen(platz, rng):
    """Beste Funde zuerst: ein Rucksack voll. Gleiches stapelt sich."""
    felder, last, wert, stapel, n = 0, 0.0, 0, {}, 0
    for i in sorted(lose(int(platz * 1.6), rng), key=lambda i: -i["wert"] / (i["groesse"]["b"] * i["groesse"]["h"])):
        g = i["groesse"]["b"] * i["groesse"]["h"]
        neu = stapel.get(i["id"], 0) % i["stapel"] == 0
        if neu and felder + g > platz:
            continue
        felder += g if neu else 0
        stapel[i["id"]] = stapel.get(i["id"], 0) + 1
        last += i["gewicht"]
        wert += i["wert"]
        n += 1
    return wert, last, n


def sammeln():
    print("\nRamsch sammeln, Erlös im Bergenetz (halber Wert)")
    rng = random.Random(7)
    schnitt = st.mean(i["wert"] for i in lose(4000, rng))
    t = ZEIT["finden"] + ZEIT["weg"]
    print("  %-13s %3d Stück  %4.0f Cr Wert je Gang, %5.1f kg, %4.0f Cr je Stunde" % ("Hände", 1, schnitt, 0.5, schnitt * NETZ * 3600 / t))
    for name, platz in RUCKSACK.items():
        if platz:
            q = [fuellen(platz, rng) for _ in range(400)]
            w, l, n = (st.mean(x[k] for x in q) for k in range(3))
            t = n * ZEIT["finden"] + ZEIT["weg"] + 20
            print("  %-13s %3d Stück  %4.0f Cr Wert je Gang, %5.1f kg, %4.0f Cr je Stunde" % (name, n, w, l, w * NETZ * 3600 / t))


def reihe(preis, n, faktor):
    return sum(preis * faktor * SATT ** k for k in range(n))


def modulverkauf():
    print("\nModule ausbauen (Treibstofftank 260 Cr, %d s je Stück)" % ZEIT["modul"])
    print("  eins im Netz %d Cr, eins beim Händler %d Cr" % (260 * NETZ, 260 * ANKAUF))
    print("  sieben hintereinander beim selben Händler: %d Cr, das letzte bringt %d Cr" % (reihe(260, 7, ANKAUF), 260 * ANKAUF * SATT ** 6))
    print("  Kasse von %d Cr ist nach %d Tanks leer, dann nur noch Tausch" % (KASSE, next(n for n in range(1, 99) if reihe(260, n, ANKAUF) > KASSE) - 1))


def sprit(triebwerke, schub, gemisch):
    return triebwerke * KG_TRIEBWERK * SCHUB[schub] * GEMISCH[gemisch] * ZEIT["reise"] / SCHUB[schub] ** .5


def reisen():
    print("\nTreibstoff je Reise (weniger Schub: länger unterwegs)")
    for n, name in ((2, "Kutter"), (3, "Prüfschiff")):
        print("  %-10s " % name + ", ".join("%s %d kg" % (g, sprit(n, 2, g)) for g in GEMISCH))


def fahrten():
    """Beste Ladung zwischen zwei Orten: drei Container, Sättigung und Treibstoff eingerechnet."""
    out = []
    for a in ORTE:
        for b in ORTE:
            if a == b:
                continue
            ladung, gewinn, einsatz, zahl = [], 0.0, 0.0, {}
            for _ in range(LADERAUM):
                best = None
                for w, (wert, wo) in FRACHT.items():
                    if a in wo and b in wo and wo[a] < 1:        # nur wer etwas übrig hat, verkauft es
                        n = zahl.get(w, 0)
                        ein = wert * wo[a] * FRACHT_AB * (2 - FRACHT_SATT) ** n
                        aus = wert * wo[b] * FRACHT_AN * FRACHT_SATT ** n
                        if aus - ein > KG_JE_CONTAINER * SPRIT and (best is None or aus - ein > best[0]):
                            best = (aus - ein, w, ein)
                if best:
                    gewinn += best[0] - KG_JE_CONTAINER * SPRIT
                    einsatz += best[2]
                    zahl[best[1]] = zahl.get(best[1], 0) + 1
                    ladung.append(best[1])
            out.append((gewinn - sprit(2, 2, "normal") * SPRIT, a, b, einsatz, ladung))
    return sorted(out, reverse=True, key=lambda q: q[0])


def runde(route, f):
    """Gewinn und Dauer einer Rundreise über mehrere Orte."""
    q = [next(x for x in f if x[1] == a and x[2] == b) for a, b in zip(route, route[1:] + route[:1])]
    t = sum(ZEIT["reise"] + ZEIT["anlegen"] + ZEIT["handel"] + 2 * ZEIT["container"] * len(x[4]) for x in q)
    return sum(x[0] for x in q), t, max(x[3] for x in q)


def handel():
    f = fahrten()
    print("\nFracht: drei Container, nach Treibstoff (%d kg je Reise leer)" % sprit(2, 2, "normal"))
    for q in f[:6]:
        print("  %-17s nach %-17s %4.0f Cr, Einsatz %4.0f: %s" % (q[1], q[2], q[0], q[3], ", ".join(q[4])))
    print("  %d von %d Strecken bringen Gewinn, Mittel dieser Strecken %.0f Cr" % (sum(q[0] > 0 for q in f), len(f), st.mean(q[0] for q in f if q[0] > 0)))


def funde():
    print("\nSelbst Geborgenes dort verkaufen, wo es fehlt (Ankauf x Ort)")
    for k in ("mechanik", "komponente", "elektronik", "persoenlich", "nahrung", "medizin"):
        b = max(ORTE, key=lambda o: ORTE[o].get(k, 1))
        print("  %-12s Netz %.2f, Händler im Gürtel %.2f, am besten %s %.2f" % (k, NETZ, ANKAUF * ORTE["Gürtel"].get(k, 1), b, ANKAUF * ORTE[b].get(k, 1)))


def stunde():
    """Eine Stunde nach verschiedenen Spielweisen."""
    import itertools
    print("\nEine Stunde Spielzeit, grob")
    rng = random.Random(3)
    f = fahrten()
    leer = sprit(2, 2, "normal") * SPRIT

    def gang(platz):
        q = [fuellen(platz, rng) for _ in range(300)]
        w, _, n = (st.mean(x[k] for x in q) for k in range(3))
        return w, n * ZEIT["finden"] + ZEIT["weg"] + 20
    w1, t1 = gang(RUCKSACK["Turnbeutel"])
    print("  Ramsch mit Turnbeutel ins Netz              %5.0f Cr" % (w1 * NETZ * 3600 / t1))
    w, t = gang(RUCKSACK["Tragegestell"])
    print("  dazu Module, alles ins Netz                 %5.0f Cr" % ((w + MODULE_JE_REISE * 260) * NETZ * 3600 / (t + MODULE_JE_REISE * ZEIT["modul"])))
    r = 2 * (ZEIT["reise"] + ZEIT["anlegen"]) + ZEIT["handel"]
    bergen = w * ANKAUF * 1.25 + reihe(260, MODULE_JE_REISE, ANKAUF * MODUL_ORT) - 2 * leer
    tb = t + MODULE_JE_REISE * ZEIT["modul"] + r
    print("  bergen und dort verkaufen, wo es fehlt      %5.0f Cr" % (bergen * 3600 / tb))
    beste = max((runde(list(p), f) + (p,) for k in (2, 3, 4) for p in itertools.permutations(ORTE, k)), key=lambda q: q[0] / q[1])
    print("  nur Fracht, beste Runde (%s)  %5.0f Cr, Einsatz bis %d" % (", ".join(beste[3]), beste[0] * 3600 / beste[1], beste[2]))
    # Auf derselben Reise bergen und Fracht fahren
    hin = max((q for q in f if q[1] == "Gürtel"), key=lambda q: q[0])
    rueck = next(q for q in f if q[1] == hin[2] and q[2] == "Gürtel")
    lade = 2 * ZEIT["container"] * (len(hin[4]) + len(rueck[4]))
    print("  beides auf einer Reise (Gürtel und %s) %5.0f Cr" % (hin[2], (bergen + 2 * leer + hin[0] + rueck[0]) * 3600 / (tb + lade)))


def startgebiet():
    """Was das alte Wrack insgesamt hergibt (gezählt am 25.12.2026) und was man davon kaufen kann."""
    ramsch, module = 1251, 6118
    print("\nDas Startgebiet")
    print("  Ramsch %d Cr, Module ohne die fünf fürs eigene Schiff %d Cr" % (ramsch, module))
    print("  im Netz höchstens %d Cr, bei Händlern höchstens rund %d Cr" % ((ramsch + module) * NETZ, (ramsch + module) * ANKAUF * .85))


if __name__ == "__main__":
    sammeln()
    modulverkauf()
    reisen()
    funde()
    handel()
    stunde()
    startgebiet()

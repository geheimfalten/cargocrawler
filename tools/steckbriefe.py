"""Steckbriefe aller Modularten nach data/module.json:   python tools/steckbriefe.py
Danach rueckt tools/anschluesse.gd jeden Anschluss genau auf die Oberflaeche seines Modells.
Lage in Metern im Mass des Modells (x rechts, y oben, -z vorn). n ist die Richtung, in die der Anschluss zeigt.
art: kabel (Strom und Daten), sprit, wasser. gibt, braucht, leitet: Medium -> Anschluss.
bau: modul (haengt an Halterungen, laesst sich ausbauen) oder fest (mit dem Raum verschraubt)."""
import json

X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
neg = lambda v: tuple(-c for c in v)
A = {}


def art(name, modell, titel, kg, wert, an, bau="modul", halter=None, **k):
    A[name] = {"modell": modell, "titel": titel, "kg": kg, "wert": wert, "bau": bau, "halter": halter or [],
               "anschluesse": {n: {"art": q[0], "p": list(q[1]), "n": list(q[2]), **({"fest": True} if len(q) > 3 else {})} for n, q in an.items()}, **k}


def ecken(w, h, z):
    return [[x * w, y * h, z] for x in (-1, 1) for y in (-1, 1)]


def fuss(w, y, d):
    return [[x * w, y, z * d] for x in (-1, 1) for z in (-1, 1)]


def stufen(*q, start=1, an=False):
    """Eine Einstellung: ("Stufe", "Folge") je Stufe. start: Stufe im Neuzustand. an: schaltet das Geraet selbst ein und aus."""
    return {"stufen": [z[0] for z in q], "folge": [z[1] for z in q], "start": start, **({"an": True} if an else {})}


GEMISCH = stufen(("mager", "sparsam, wird bei viel Schub heiß"), ("normal", "ausgewogen"), ("fett", "bleibt kühl, verbraucht viel, rußige Flamme"))
strom = lambda n, **k: {"strom": n, **k}
netz = lambda n: {"strom": n, "daten": n}

# --- Energie und Verteilung ---------------------------------------------------------------------------
art("reaktor", "reaktor", "Reaktor", 60, 650, {"netz": ("kabel", (0, 1.3, 0), Y), "kuehlung": ("wasser", (0, -1.3, 0), neg(Y))}, halter=[[x * 0.72, y, z * 0.72] for x, z in ((1, 0), (-1, 0), (0, 1), (0, -1)) for y in (-0.98, 0.98)][:8],
    gibt=strom("netz"), braucht={"wasser": "kuehlung"}, waerme=True,
    einstellungen={"Betrieb": stufen(("aus", "kein Strom vom Reaktor"), ("ein", "liefert Strom"), an=True), "Leistung": stufen(("gedrosselt", "100 kW, wenig Wärme"), ("normal", "150 kW"), ("volle Last", "220 kW, braucht starke Kühlung")), "Kühlung": stufen(("schwach", "reicht nur für gedrosselten Betrieb"), ("normal", "reicht für normale Leistung"), ("stark", "reicht für volle Last, kostet selbst 20 kW und viel Wasser"))}, zerlegen=["Kühlwasser absperren", "Reaktor am Pult ausschalten", "Kabel und Rohr lösen", "Halterungen trennen"])
art("schaltschrank", "wr_schaltschrank", "Schaltschrank", 85, 160, {"a": ("kabel", (-0.36, 1.2, 0.1), Y), "b": ("kabel", (0.0, 1.2, 0.1), Y), "c": ("kabel", (0.36, 1.2, 0.1), Y)}, halter=ecken(0.5, 0.9, 0.3),
    leitet={"strom": ["a", "b", "c"], "daten": ["a", "b", "c"]}, einstellungen={"Hauptschalter": stufen(("aus", "alles dahinter ist stromlos"), ("ein", "Strom und Signal gehen durch"), an=True)}, zerlegen=["Hauptschalter aus", "Kabel lösen", "Halterungen trennen"])
v = {}
for i, x in enumerate((-0.252, -0.084, 0.084, 0.252), 1):
    v["o%d" % i] = ("kabel", (x, 0.7, 0.055), Y)
    v["u%d" % i] = ("kabel", (x, -0.7, 0.04), neg(Y))
art("verteiler", "f_verteiler", "Verteiler", 24, 70, v, halter=ecken(0.34, 0.5, 0.16), leitet={"strom": list(v), "daten": list(v)}, einstellungen={}, abgaenge=True, zerlegen=["Strom davor abschalten", "Kabel lösen", "Halterungen trennen"])
d = {"r": ("kabel", (0.35, 0, 0.055), X), "l": ("kabel", (-0.35, 0, 0.055), neg(X)), "o": ("kabel", (0, 0.35, 0.055), Y), "u": ("kabel", (0, -0.35, 0.055), neg(Y))}
art("dose", "rt_dose", "Abzweigdose", 4, 25, d, halter=[[-0.2, 0, 0.12], [0.2, 0, 0.12]], leitet={"strom": list(d), "daten": list(d)}, einstellungen={}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("akkubank", "f_akkubank", "Akkubank", 140, 260, {"netz": ("kabel", (0.4, 1.1, 0.0), Y)}, bau="fest", gibt=strom("netz"), faecher={"id": "batteriekern", "p": [[-0.8, 0.15, -0.05], [0, 0.15, -0.05], [0.8, 0.15, -0.05]], "voll": 2},
    einstellungen={"Betrieb": stufen(("laden", "nimmt 15 kW auf, liefert im Notfall nichts"), ("Reserve", "springt ein, wenn der Strom ausfällt"), ("liefern", "gibt immer 45 kW ab und wird leer"))}, zerlegen=["Batteriekerne ziehen", "Kabel lösen"])

# --- Rechner und Pulte ----------------------------------------------------------------------------------
art("steuercomputer", "rt_steuercomputer", "Zentralcomputer", 70, 420, {"netz": ("kabel", (-0.36, 1.1, 0.16), Y)}, halter=ecken(0.5, 0.7, 0.34), gibt={"daten": "netz"}, braucht=strom("netz"),
    einstellungen={}, fern=True, zerlegen=["Triebwerke aus", "Kabel lösen", "Halterungen trennen"])
art("verwaltung", "rt_verwaltung", "Verwaltungscomputer", 95, 380, {"netz": ("kabel", (-0.5, 1.1, 0.16), Y), "archiv": ("kabel", (0.5, 1.1, 0.16), Y)}, bau="fest", braucht={"strom": "netz", "daten": "archiv"}, pult="archiv", einstellungen={}, zerlegen=["Speicher zuerst sichern", "Kabel lösen"])
art("speicher", "f_rechner", "Datenspeicher", 60, 300, {"netz": ("kabel", (-0.2, 1.3, 0.1), Y), "archiv": ("kabel", (0.2, 1.3, 0.1), Y)}, halter=ecken(0.36, 0.95, 0.36), gibt={"daten": "archiv"}, braucht=strom("netz"), einstellungen={}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("netzpult", "f_netzpult", "Netzpult", 90, 90, {"netz": ("kabel", (1.4, -0.65, 0.1), X)}, bau="fest", braucht=netz("netz"), pult="netz", einstellungen={}, zerlegen=["Kabel lösen"])
art("reaktorpult", "f_reaktorpult", "Reaktorpult", 80, 80, {"netz": ("kabel", (1.1, -0.35, 0.1), X)}, bau="fest", braucht=netz("netz"), pult="schalter", einstellungen={}, zerlegen=["Kabel lösen"])
art("ladepult", "f_ladepult", "Ladepult", 50, 60, {"netz": ("kabel", (0.7, -0.35, 0.1), X)}, bau="fest", braucht=netz("netz"), pult="schalter", einstellungen={}, zerlegen=["Kabel lösen"])
art("luftpult", "f_luftpult", "Luftpult", 55, 60, {"netz": ("kabel", (0.8, -0.35, 0.1), X)}, bau="fest", braucht=netz("netz"), pult="schalter", einstellungen={}, zerlegen=["Kabel lösen"])
art("kranpult", "s_armsteuerung", "Kransteuerung", 30, 60, {"netz": ("kabel", (0.5, -0.3, 0.05), X)}, bau="fest", braucht=netz("netz"), pult="arm", einstellungen={}, zerlegen=["Kabel lösen"])
art("brueckenpult", "f_bruecke_pult", "Brückenpult", 110, 120, {"netz": ("kabel", (-1.8, 0.2, 0.0), neg(X))}, bau="fest", braucht=netz("netz"), pult="schalter", einstellungen={}, zerlegen=["Kabel lösen"])
art("kursrechner", "f_steckplatz", "Navigationscomputer", 12, 60, {"netz": ("kabel", (0, -0.05, -0.45), neg(Z))}, bau="fest", braucht=strom("netz"), faecher={"id": "navcomputer", "p": [[0, 0.36, 0]], "voll": 1}, einstellungen={}, zerlegen=["Navigationscomputer ziehen", "Kabel lösen"])

# --- Treibstoff -------------------------------------------------------------------------------------------
art("tank", "f_tank", "Treibstofftank", 420, 260, {"sprit": ("sprit", (0, 0, -2.3), neg(Z))}, halter=[[x * 0.72, y * 0.72, z] for x in (-1, 1) for y in (-1, 1) for z in (-1.05, 1.29)], gibt={"sprit": "sprit"}, einstellungen={}, zerlegen=["Ventil dahinter schließen", "Rohr lösen", "Halterungen trennen"])
art("reservetank", "tank", "Treibstofftank", 38, 260, {"sprit": ("sprit", (0.35, 0.0, -0.883), X)}, halter=[[0.05, 0.52, 0.6], [0.05, 0.52, -0.6], [0.05, -0.52, 0.6], [0.05, -0.52, -0.6]], gibt={"sprit": "sprit"}, einstellungen={}, zerlegen=["Handrad zudrehen", "Rohr lösen", "Halterungen trennen"])
art("ventil", "f_ventil", "Treibstoffventil", 18, 40, {"a": ("sprit", (0, 0, 0.4), Z), "b": ("sprit", (0, 0, -0.4), neg(Z))}, bau="fest", leitet={"sprit": ["a", "b"]}, pult="ventil", einstellungen={}, zerlegen=["zudrehen", "beide Rohre lösen"])
art("pumpe", "f_pumpe", "Treibstoffpumpe", 75, 210, {"ein": ("sprit", (-0.7, 0, 0), neg(X)), "aus": ("sprit", (0.7, 0, 0), X), "netz": ("kabel", (0, 0.8, 0.203), Y)}, halter=fuss(0.5, -0.6, 0.42), leitet={"sprit": ["ein", "aus"]}, braucht=strom("netz"),
    einstellungen={"Druck": stufen(("niedrig", "3 bar, Triebwerke stottern"), ("normal", "5 bar"), ("hoch", "8 bar, geflickte und angeschnittene Rohre platzen"))}, zerlegen=["Ventil schließen", "Kabel lösen", "beide Rohre lösen", "Halterungen trennen"])
art("druckregler", "rt_druckregler", "Druckregler", 22, 120, {"ein": ("sprit", (-0.6, -0.096, 0), neg(X)), "aus": ("sprit", (0.6, -0.096, 0), X)}, halter=fuss(0.2, -0.36, 0.2), leitet={"sprit": ["ein", "aus"]}, einstellungen={"Enddruck": stufen(("2 bar", "Triebwerke stottern"), ("4 bar", "richtig für die Triebwerke"), ("6 bar", "lässt hohen Pumpendruck durch, Triebwerke werden heißer"))}, zerlegen=["Ventil schließen", "beide Rohre lösen", "Halterungen trennen"])
w = {n: (0, a) for n, a in (("r", X), ("l", neg(X)), ("o", Y), ("u", neg(Y)), ("h", Z), ("v", neg(Z)))}
for m, t in (("sprit", "Treibstoffverzweiger"), ("wasser", "Wasserverzweiger")):
    art("verzweiger_" + m, "rt_verzweiger_" + m, t, 30, 60, {n: (m, tuple(0.45 * c for c in a), a) for n, (_, a) in w.items()}, halter=[[-0.16, -0.16, 0.16], [0.16, -0.16, 0.16], [-0.16, 0.16, 0.16], [0.16, 0.16, 0.16]], leitet={m: list(w)}, einstellungen={}, zerlegen=["Leitung davor absperren", "Rohre lösen", "Halterungen trennen"])
art("triebwerk", "tk_triebwerk", "Haupttriebwerk", 420, 900, {"sprit": ("sprit", (0.77, 0, -1.95), neg(Z)), "netz": ("kabel", (-0.42, -0.42, -1.95), neg(Z))}, halter=[[x * 0.66, y * 0.66, -1.72] for x in (-1, 1) for y in (-1, 1)], braucht={"sprit": "sprit", **netz("netz")}, mit=["pumpe", "kurs"], aus=True, schub=1.0,
    einstellungen={"Gemisch": GEMISCH, "Schub": stufen(("ein Drittel", "schwacher Strahl, bleibt kühl"), ("zwei Drittel", "mittlerer Strahl"), ("voll", "voller Strahl"), start=2)}, zerlegen=["Ventil schließen", "Triebwerk aus", "Kabel und Rohr lösen", "Halterungen trennen"])
art("steuerduese", "schubduese", "Steuerdüse", 30, 480, {"sprit": ("sprit", (0, 0, -0.8), neg(Z)), "netz": ("kabel", (0.6, 0, -0.348), X)}, halter=[[0.36, 0.34, -0.25], [-0.36, 0.34, -0.25], [0.36, -0.34, -0.25], [-0.36, -0.34, -0.25]], braucht={"sprit": "sprit", **netz("netz")}, aus=True, schub=0.35,
    einstellungen={"Gemisch": stufen(("mager", "sparsam, schwacher Stoß"), ("normal", "ausgewogen"), ("fett", "kräftiger Stoß, verbraucht viel"))}, zerlegen=["Ventil schließen", "Kabel und Rohr lösen", "Halterungen trennen"])

# --- Wasser und Luft ------------------------------------------------------------------------------------
art("wassertank", "wr_wassertank", "Wassertank", 180, 240, {"wasser": ("wasser", (0, 0, -1.9), neg(Z), 1)}, halter=[[x * 0.66, y * 0.66, z] for x in (-1, 1) for y in (-1, 1) for z in (-0.86, 1.08)], gibt={"wasser": "wasser"}, einstellungen={}, zerlegen=["Rohr lösen", "Halterungen trennen"])
art("wasseraufbereiter", "f_wasseraufbereiter", "Wasseraufbereiter", 120, 310, {"roh": ("wasser", (-0.548, -0.926, -0.6), neg(Z)), "rein": ("wasser", (0.548, -0.926, -0.6), neg(Z)), "netz": ("kabel", (0, 1.3, 0.1), Y)}, halter=ecken(0.65, 0.9, 0.46), gibt={"wasser": "rein"}, braucht={"wasser": "roh", **strom("netz")}, einstellungen={"Durchfluss": stufen(("niedrig", "Wasser reicht nur für schwache Kühlung"), ("normal", "Wasser reicht für normale Kühlung"), ("hoch", "Wasser reicht für starke Kühlung, kostet 12 kW"))}, zerlegen=["Kabel lösen", "beide Rohre lösen", "Halterungen trennen"])
art("waermetauscher", "f_waermetauscher", "Wärmetauscher", 90, 220, {"ein": ("wasser", (-0.672, -0.872, -0.6), neg(Z)), "aus": ("wasser", (0.672, 0.872, -0.6), neg(Z))}, halter=ecken(0.8, 0.95, 0.41), leitet={"wasser": ["ein", "aus"]}, einstellungen={}, zerlegen=["Wasser absperren", "beide Rohre lösen", "Halterungen trennen"])
art("kuehlflaeche", "f_kuehlflaeche", "Kühlfläche", 210, 260, {"ein": ("wasser", (2.16, 0.062, 4.5), Z), "aus": ("wasser", (-2.16, 0.062, 4.5), Z)}, halter=[[x * 2.2, -0.25, z] for x in (-1, 1) for z in (-3.9, 0, 3.9)], leitet={"wasser": ["ein", "aus"]}, einstellungen={}, zerlegen=["Wasser absperren", "beide Rohre lösen", "Halterungen trennen"])
art("luftaufbereiter", "f_luftaufbereiter", "Luftaufbereiter", 130, 280, {"wasser": ("wasser", (-0.48, 1.5, 0.125), Y), "netz": ("kabel", (1.1, 0.4, 0.2), X)}, halter=ecken(0.8, 1.0, 0.56), braucht={"wasser": "wasser", **strom("netz")}, einstellungen={"Luftmenge": stufen(("niedrig", "kein Luftzug, 3 kW"), ("normal", "kaum Luftzug, 6 kW"), ("hoch", "der Luftzug bewegt Loses, 12 kW"))}, zerlegen=["Kabel und Rohr lösen", "Halterungen trennen"])
art("pflanzregal", "f_pflanzregal", "Pflanzregal", 60, 110, {"wasser": ("wasser", (-0.9, 1.4, 0.1), Y), "netz": ("kabel", (0.6, 1.4, 0.1), Y)}, halter=ecken(1.0, 0.95, 0.31), braucht={"wasser": "wasser", **strom("netz")}, einstellungen={"Licht": stufen(("Nacht", "dunkel, kein Verbrauch"), ("Tag", "hell, 4 kW"))}, zerlegen=["Kabel und Rohr lösen", "Halterungen trennen"])

# --- Laderaum, Funk und aussen ----------------------------------------------------------------------------
art("tormotor", "rt_tormotor", "Tormotor", 45, 130, {"netz": ("kabel", (-0.1, 0.5, 0.06), Y)}, halter=ecken(0.36, 0.26, 0.25), braucht=netz("netz"), mit=[], aus=True, einstellungen={}, zerlegen=["Tor schließen", "Kabel lösen", "Halterungen trennen"])
art("schwerkraftplatte", "schwerkraftplatte", "Schwerkraftplatte", 26, 340, {"netz": ("kabel", (0.95, 0, 0), X)}, halter=[[0.82, 0, 0.6], [-0.82, 0, 0.6], [0.82, 0, -0.6], [-0.82, 0, -0.6]], braucht=strom("netz"), einstellungen={"Stärke": stufen(("aus", "kein Zug"), ("halb", "halbe Schwerkraft, 6 kW"), ("voll", "volle Schwerkraft, 12 kW"), start=2)}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("funkgeraet", "g_funkgestell", "Funkgerät", 40, 260, {"netz": ("kabel", (0.35, 1.0, 0.1), Y), "antenne": ("kabel", (-0.35, 1.0, 0.1), Y)}, halter=ecken(0.55, 0.75, 0.38), braucht=strom("netz"), gibt={"daten": "antenne"}, einstellungen={}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("antenne", "c_antennenreihe", "Antennenreihe", 35, 180, {"netz": ("kabel", (0, -1.0, 0), neg(Y))}, halter=fuss(1.2, -0.8, 0.1), braucht={"daten": "netz"}, einstellungen={}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("cockpit", "cockpit", "Cockpitkanzel", 55, 620, {"netz": ("kabel", (0, -0.35, 1.4), Z)}, halter=[[1.0, 0.7, 0.6], [-1.0, 0.7, 0.6], [1.0, -0.7, 0.6], [-1.0, -0.7, 0.6]], braucht=netz("netz"), einstellungen={}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("rettungskapsel", "dock_kapsel", "Rettungskapsel", 1500, 420, {"netz": ("kabel", (0, -1.3, 0), neg(Y))}, halter=fuss(0.9, -1.1, 1.2), braucht=netz("netz"), einstellungen={}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("flutlicht", "bs_flutlicht", "Flutlicht", 30, 90, {"netz": ("kabel", (0, -1.0, 0), neg(Y))}, halter=fuss(0.45, -0.85, 0.2), braucht=strom("netz"), einstellungen={"Licht": stufen(("aus", "dunkel"), ("ein", "leuchtet, 4 kW"), an=True)}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("kran", "arm_sockel", "Ladekran", 300, 400, {"netz": ("kabel", (0.45, 0.0, 0.45), neg(Y), 1)}, bau="kran", braucht=netz("netz"), einstellungen={}, zerlegen=["Kabel lösen", "Arm in Stücken abtrennen"])

# --- Handel (KONZEPT_HANDEL.md) und Automatik (KONZEPT_AUTOMATIK.md) ---------------------------------------
oben = lambda h, z=0.0: {"netz": ("kabel", (0, h, z), Y)}
art("kasse", "hl_kasse", "Kasse", 45, 140, oben(0.6), bau="fest", braucht=strom("netz"), pult="kasse", einstellungen={}, zerlegen=["Buch mitnehmen", "Kabel lösen"])
art("waage", "hl_schwingwaage", "Schwingwaage", 95, 230, oben(1.1), bau="fest", braucht=strom("netz"), pult="waage", einstellungen={}, zerlegen=["Korb leeren", "Kabel lösen"])
art("kassentor", "hl_kassentor", "Kassentor", 60, 90, oben(1.4), bau="fest", braucht=strom("netz"), einstellungen={}, zerlegen=["Kabel lösen"])
art("leuchtschild", "hl_leuchtschild", "Leuchtschild", 14, 60, oben(0.5), halter=ecken(0.8, 0.2, 0.06), braucht=strom("netz"), einstellungen={"Licht": stufen(("aus", "geschlossen, sagt das Schild"), ("ein", "leuchtet, 1 kW"), an=True)}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("presse", "hl_schrottpresse", "Schrottpresse", 380, 420, oben(1.4), bau="fest", braucht=strom("netz"), einstellungen={}, zerlegen=["Druck ablassen", "Kabel lösen"])
art("grossanzeige", "rt_grossanzeige", "Großanzeige", 48, 240, oben(0.9), halter=ecken(1.0, 0.6, 0.06), braucht=netz("netz"),
    einstellungen={"Programm": stufen(("Meldungen", "zeigt, was nicht stimmt"), ("Strom", "Angebot und Verbrauch der letzten zwei Minuten"), ("Plan", "Schiffsplan mit allen Fühlern"), ("Fühler", "jeder Fühler mit seinem Verlauf"), ("Angebot", "was der Laden sucht und verkauft"), start=0)}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("laufschrift", "rt_laufschrift", "Laufschrift", 9, 80, oben(0.3), halter=[[-1.0, 0, 0.05], [1.0, 0, 0.05]], braucht=netz("netz"),
    einstellungen={"Text": stufen(("Meldungen", "was nicht stimmt, sonst: alles in Ordnung"), ("Angebot", "was der Laden sucht"), ("eigener", "der Text vom Automatikrechner"), start=1)}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("automatik", "rt_nebenrechner", "Automatikrechner", 55, 310, oben(0.9), bau="fest", braucht=netz("netz"), pult="automatik", einstellungen={}, zerlegen=["Regeln notieren", "Kabel lösen"])
FEIN = lambda a, b, c: {"Empfindlichkeit": stufen(("grob", a), ("normal", b), ("fein", c))}
art("fuehler_bewegung", "rt_fuehler_bewegung", "Bewegungsfühler", 0.8, 45, oben(0.25), halter=[[0, 0, 0.08]], braucht=netz("netz"), fuehler="bewegung", einstellungen=FEIN("meldet nur schnelle Bewegung", "meldet, wer sich im Raum bewegt", "meldet schon treibende Kleinteile"), zerlegen=["Kabel lösen", "Halterung trennen"])
art("fuehler_waerme", "rt_fuehler_waerme", "Wärmefühler", 0.9, 45, oben(0.28), halter=[[0, 0, 0.07]], braucht=netz("netz"), fuehler="waerme", einstellungen=FEIN("meldet ab 70 Prozent Wärme", "meldet ab 40 Prozent", "meldet ab 20 Prozent"), zerlegen=["Kabel lösen", "Halterung trennen"])
art("fuehler_leck", "rt_fuehler_leck", "Leckfühler", 1.1, 55, oben(0.25), halter=[[0, 0, 0.08]], braucht=netz("netz"), fuehler="leck", einstellungen=FEIN("meldet nur Lecks", "meldet Lecks und viel freien Treibstoff", "meldet jeden Tropfen"), zerlegen=["Kabel lösen", "Halterung trennen"])
art("warnleuchte", "rt_warnleuchte", "Warnleuchte", 1.6, 40, oben(0.28), halter=[[0, 0, 0.1]], braucht=strom("netz"), einstellungen={"Licht": stufen(("aus", "dunkel"), ("ein", "dreht sich, 1 kW"), start=0)}, zerlegen=["Kabel lösen", "Halterung trennen"])

# --- Aus der Abbaustation (world/abbau_innen.gd macht ihr Verhalten, auf jedem Schiff) -------------------------
art("fernseher", "tv_roehre", "Fernseher", 21, 95, oben(0.4), halter=ecken(0.4, 0.26, 0.34), braucht=strom("netz"),
    einstellungen={"Programm": stufen(("aus", "schwarzer Schirm"), ("außen", "Blick auf dein Schiff von vorn"), ("Heck", "Blick auf die Triebwerke"), ("Raum", "Blick in den ersten Raum"), ("Testbild", "Farbbalken"), start=1)}, zerlegen=["Kabel lösen", "Halterungen trennen"])
art("fueller", "o2_fueller", "Flaschenfüller", 74, 240, {"netz": ("kabel", (0.35, 1.7, 0.1), Y)}, halter=[[x, y, 0.26] for x in (-0.55, 0.55) for y in (0.2, 1.5)], braucht=strom("netz"),
    einstellungen={"Druck": stufen(("150 bar", "füllt in 12 s"), ("200 bar", "füllt in 12 s"), ("300 bar", "füllt in 8 s, manchmal bläst das Ventil ab"))}, zerlegen=["Flaschen herausnehmen", "Kabel lösen", "Halterungen trennen"])

# --- Verbrauch, Rang und Vorrat -----------------------------------------------------------------------------
# last: kW, eine Zahl oder je Stufe der ersten Einstellung (bei Triebwerken: Schub). Reicht der Strom nicht, faellt der hoechste Rang zuerst aus.
LAST = {"kran": (8, 90), "schwerkraftplatte": ([0, 6, 12], 85), "triebwerk": ([6, 8, 12], 80), "steuerduese": (2, 75), "pumpe": ([4, 8, 16], 70), "flutlicht": (4, 65), "tormotor": (4, 60), "luftaufbereiter": ([3, 6, 12], 55),
        "pflanzregal": ([0, 4], 50), "funkgeraet": (3, 45), "rettungskapsel": (2, 40), "cockpit": (2, 38), "verwaltung": (3, 36), "speicher": (4, 30), "kursrechner": (2, 28), "steuercomputer": (3, 25), "netzpult": (1, 20), "luftpult": (1, 20),
        "ladepult": (1, 20), "kranpult": (1, 20), "brueckenpult": (2, 18), "wasseraufbereiter": ([3, 6, 12], 12), "reaktorpult": (1, 10), "verteiler": (2, 5),
        "presse": (6, 68), "leuchtschild": ([0, 1], 64), "grossanzeige": (3, 48), "laufschrift": (1, 47), "kassentor": (1, 46), "waage": (2, 35), "kasse": (1, 34), "warnleuchte": ([0, 1], 24), "automatik": (2, 22),
        "fernseher": (1, 49), "fueller": (5, 66), "fuehler_bewegung": (0.2, 16), "fuehler_waerme": (0.2, 15), "fuehler_leck": (0.2, 14)}
for n, (l, r) in LAST.items():
    A[n]["last"], A[n]["rang"] = l, r
# vorrat: kg im vollen Tank. Er zaehlt zum Gewicht und zum groessten Teil des Werts.
for n, kg in (("tank", 320), ("reservetank", 24), ("wassertank", 140)):
    A[n]["vorrat"] = kg
# --- Bauformen: dieselbe Modulart in anderer Groesse, fest an ein Schiff gebunden -----------------------------
A["triebwerk"]["bauformen"] = {m: {"titel": t, "kg": kg, "wert": w} for m, t, kg, w in (
    ("f_triebwerk", "Triebwerk HT-34", 900, 1600), ("ct_triebwerk", "Triebwerk HT-30", 620, 1250), ("bs_triebwerk", "Triebwerk HT-24 Z", 340, 820), ("ge_triebwerk", "Triebwerk GT-18", 150, 460),
    ("lb_triebwerk", "Triebwerk ST-16", 110, 620), ("vm_triebwerk", "Triebwerk VT-14", 80, 540))}
A["reaktor"]["bauformen"] = {"f_reaktor": {"titel": "Bordreaktor KR-4", "kg": 5200, "wert": 3800}}
A["tank"]["bauformen"] = {"tk_kugeltank": {"titel": "Kugeltank K-8", "kg": 14000, "wert": 1900}}

# --- Ausfuehrungen ----------------------------------------------------------------------------------------
# Dieselbe Modulart in anderer Bauweise: gleiche Anschluesse und Halterungen, anderes Modell, Gewicht, Preis und andere Kennwerte.
# Modelle: models/var_LINIE.gd, Auftraege: tools/varianten_auftrag.py. Kennwerte liest world/stellwerk.gd:
#   kw, sekunden (Akku) | kw (Reaktor) | bar (Pumpe, Regler) | waerme, verbrauch, kraft (Antrieb) | stufen (Durchfluss) | hell (Licht) | zug (Luft)
#   aussetzer: faellt im Mittel alle so viele Sekunden kurz aus (Wackelkontakt)
LINIEN = {"eigenbau": ("eb", "Eigenbau", "Marke Eigenbau", 0), "haushalt": ("os", "Ostrava", "ostrava", 6), "industrie": ("in", "Schwerlast", "hbs", 5),
          "baureihe1": ("g1", "Baureihe 1", "asterion", 1), "baureihe9": ("g9", "Baureihe 9", "vektra", 9)}


def ausf(name, linie, kg, wert, typ, info, hersteller=None, last=None, folge=None, **kennwerte):
    """Eine Ausfuehrung. folge: {Einstellung: [Texte je Stufe]}, wo die Folgen anders sind als beim Standardmodell."""
    a = A[name]
    kurz, titel, marke, gen = LINIEN[linie]
    e = json.loads(json.dumps(a["einstellungen"]))
    for s, texte in (folge or {}).items():
        if len(texte) != len(e[s]["stufen"]):
            raise SystemExit(f"{name} {linie}: {s} braucht {len(e[s]['stufen'])} Texte")
        e[s]["folge"] = texte
    a.setdefault("varianten", {})[linie] = {"modell": f"{kurz}_{name}", "titel": f"{a['titel']} {titel}", "typ": typ, "linie": titel, "hersteller": hersteller or marke, "generation": gen, "kg": kg, "wert": wert,
                                            "info": info, "einstellungen": e, "kennwerte": kennwerte, **({"last": last} if last is not None else {}), **({"vorrat": kennwerte.pop("vorrat")} if "vorrat" in kennwerte else {})}


# Pumpe: Standard 75 kg, 210 Cr, 3 / 5 / 8 bar
ausf("pumpe", "eigenbau", 48, 45, "ohne", "Läuft meistens. Setzt ab und zu kurz aus.", last=[3, 6, 14], bar=[2.5, 4, 5.5], aussetzer=70, folge={"Druck": ["2,5 bar, Triebwerke stottern", "4 bar, gerade genug", "5,5 bar, mehr gibt der Motor nicht her"]})
ausf("pumpe", "haushalt", 40, 95, "Aqua Mini", "Leise und leicht, für zwei Triebwerke knapp.", last=[3, 5, 9], bar=[2, 3.6, 4.5], folge={"Druck": ["2 bar, Triebwerke stottern", "3,6 bar, reicht knapp", "4,5 bar"]})
ausf("pumpe", "industrie", 190, 420, "P-40 S", "Drückt mehr, als die meisten Rohre vertragen.", last=[6, 11, 22], bar=[4, 6, 12], folge={"Druck": ["4 bar", "6 bar, beschädigte Rohre platzen", "12 bar, nur mit Druckregler"]})
ausf("pumpe", "baureihe9", 34, 780, "P-9", "Halb so schwer, halber Verbrauch.", hersteller="asterion", last=[2, 4, 8], bar=[3.5, 5, 7])
# Akkubank: Standard 140 kg, 260 Cr, 45 kW für 240 s
ausf("akkubank", "eigenbau", 230, 60, "ohne", "Autobatterien im Regal. Schwer, schwach, billig.", kw=25, sekunden=150, aussetzer=90, folge={"Betrieb": ["nimmt 15 kW auf, liefert im Notfall nichts", "springt ein, wenn der Strom ausfällt, 25 kW", "gibt immer 25 kW ab und wird leer"]})
ausf("akkubank", "haushalt", 90, 140, "Hauskraft 3", "Für Licht und Kühlschrank gedacht.", kw=30, sekunden=200, folge={"Betrieb": ["nimmt 15 kW auf, liefert im Notfall nichts", "springt ein, wenn der Strom ausfällt, 30 kW", "gibt immer 30 kW ab und wird leer"]})
ausf("akkubank", "baureihe1", 310, 540, "AB BR 1", "Schwach, aber hält ewig durch.", kw=35, sekunden=600, folge={"Betrieb": ["nimmt 15 kW auf, liefert im Notfall nichts", "springt ein, wenn der Strom ausfällt, 35 kW", "gibt immer 35 kW ab, reicht zehn Minuten"]})
ausf("akkubank", "baureihe9", 70, 980, "AB-9", "Trägt im Notfall auch ein Triebwerk.", kw=90, sekunden=300, hersteller="asterion", folge={"Betrieb": ["nimmt 15 kW auf, liefert im Notfall nichts", "springt ein, wenn der Strom ausfällt, 90 kW", "gibt immer 90 kW ab und wird leer"]})
# Verteiler: Standard 24 kg, 70 Cr, 2 kW
ausf("verteiler", "eigenbau", 17, 20, "ohne", "Das Licht flackert, sonst geht alles.", last=3, aussetzer=40)
ausf("verteiler", "haushalt", 12, 38, "Sicherungsfix", "Leicht und billig.", last=2)
ausf("verteiler", "baureihe1", 62, 190, "VK BR 1", "Messerschalter aus Kupfer. Sammler zahlen gut.", last=4)
ausf("verteiler", "baureihe9", 9, 240, "VK-9", "Braucht selbst fast nichts.", last=1)
# Tank: Standard 420 kg mit 320 kg Treibstoff, 260 Cr
ausf("tank", "eigenbau", 370, 70, "ohne", "Drei Fässer, geschweißt. Fasst weniger.", vorrat=240)
ausf("tank", "industrie", 780, 520, "T-600 P", "Dickwandig, fasst das Anderthalbfache.", vorrat=480)
# Zentralcomputer: Standard 70 kg, 420 Cr, 3 kW
ausf("steuercomputer", "baureihe1", 210, 880, "SC BR 1", "Röhrenrechner. Rechnet langsam, aber richtig.", hersteller="vektra", last=9)
ausf("steuercomputer", "baureihe9", 28, 1250, "SC-9", "Ein Drittel des Gewichts, dreifacher Preis.", last=1)
# Wasseraufbereiter: Standard 120 kg, 310 Cr
ausf("wasseraufbereiter", "eigenbau", 85, 55, "ohne", "Gartenfilter. Starke Kühlung schafft er nicht.", last=[3, 6, 10], stufen=[0, 1, 1], folge={"Durchfluss": ["Wasser reicht nur für schwache Kühlung", "Wasser reicht für normale Kühlung", "mehr Lärm, aber nicht mehr Wasser"]})
ausf("wasseraufbereiter", "haushalt", 60, 150, "Quelle", "Trinkwasser für vier. Kühlt keinen Reaktor unter voller Last.", last=[2, 4, 7], stufen=[0, 0, 1], folge={"Durchfluss": ["Wasser reicht nur für schwache Kühlung", "Wasser reicht nur für schwache Kühlung", "Wasser reicht für normale Kühlung"]})
# Flutlicht: Standard 30 kg, 90 Cr, 4 kW
ausf("flutlicht", "eigenbau", 14, 15, "ohne", "Zwei Scheinwerfer, einer davon wackelt.", last=5, hell=0.55, aussetzer=35, folge={"Licht": ["dunkel", "leuchtet schwach und flackert, 5 kW"]})
ausf("flutlicht", "haushalt", 9, 40, "Glüh 1", "Zum Lesen, nicht zum Suchen.", last=2, hell=0.4, folge={"Licht": ["dunkel", "leuchtet schwach, 2 kW"]})
ausf("flutlicht", "industrie", 95, 210, "BL-4", "Vier Lampen für den Untertagebau.", hersteller="tkm", last=9, hell=2.4, folge={"Licht": ["dunkel", "leuchtet sehr hell, 9 kW"]})
# Funkgeraet: Standard 40 kg, 260 Cr
ausf("funkgeraet", "eigenbau", 22, 60, "ohne", "Aus drei kaputten Geräten eins gemacht.", last=5, aussetzer=60)
ausf("funkgeraet", "haushalt", 18, 80, "Bordklang", "Eher ein Radio.", last=2)
ausf("funkgeraet", "baureihe1", 115, 620, "FG BR 1", "Röhren, Morsetaste, Trichter.", hersteller="vektra", last=8)
# Steuerduese: Standard 30 kg, 480 Cr
ausf("steuerduese", "eigenbau", 26, 70, "ohne", "War mal ein Feuerlöscher.", kraft=0.6, verbrauch=1.4, aussetzer=45)
ausf("steuerduese", "industrie", 88, 760, "SD-24 P", "Gepanzert, stößt fast doppelt so stark.", kraft=1.8, verbrauch=1.7)
# Pflanzregal: Standard 60 kg, 110 Cr
ausf("pflanzregal", "eigenbau", 40, 30, "ohne", "Tomaten im Kanister.", last=[0, 2], hell=0.5, folge={"Licht": ["dunkel, kein Verbrauch", "Lichterkette, 2 kW"]})
ausf("pflanzregal", "haushalt", 35, 75, "Kräutergarten", "Mit Haube, damit nichts davonschwebt.", last=[0, 3], hell=0.8, folge={"Licht": ["dunkel, kein Verbrauch", "hell, 3 kW"]})
# Reaktor: Standard 60 kg, 650 Cr, 100 / 150 / 220 kW
ausf("reaktor", "industrie", 240, 980, "R-8", "Schwer, träge, kaum zu überhitzen.", kw=[110, 170, 260], waerme=0.5, folge={"Leistung": ["110 kW, wenig Wärme", "170 kW", "260 kW, erwärmt sich langsam"]})
ausf("reaktor", "baureihe1", 330, 1400, "KR BR 1", "Schwach und durstig nach Kühlung, aber ein Museumsstück.", kw=[60, 110, 150], waerme=1.6, folge={"Leistung": ["60 kW, wenig Wärme", "110 kW", "150 kW, wird schnell heiß"]})
ausf("reaktor", "baureihe9", 38, 2600, "KR-9", "Mehr Leistung bei zwei Dritteln des Gewichts.", hersteller="asterion", kw=[140, 210, 320], folge={"Leistung": ["140 kW, wenig Wärme", "210 kW", "320 kW, braucht starke Kühlung"]})
# Triebwerk: Standard 420 kg, 900 Cr
ausf("triebwerk", "industrie", 860, 1500, "HT-60 S", "Sehr viel Schub, sehr viel Durst.", kraft=1.5, verbrauch=1.8, waerme=0.6)
ausf("triebwerk", "baureihe1", 610, 1700, "HT BR 1", "Genietetes Kupfer. Mageres Gemisch verzeiht es nicht.", hersteller="asterion", kraft=0.7, verbrauch=1.3, waerme=1.6)
ausf("triebwerk", "baureihe9", 260, 3200, "HT-9", "Sparsam und leicht.", hersteller="asterion", kraft=1.15, verbrauch=0.7)
# Luftaufbereiter: Standard 130 kg, 280 Cr
ausf("luftaufbereiter", "haushalt", 70, 130, "Frischluft 2", "Rasselt. Mit Duftstein.", last=[2, 4, 7], zug=[0, 0.05, 0.35], folge={"Luftmenge": ["kein Luftzug, 2 kW", "kaum Luftzug, 4 kW", "leichter Luftzug, 7 kW"]})
ausf("luftaufbereiter", "baureihe9", 55, 720, "LA-9", "Lautlos, reißt auf hoher Stufe alles mit.", hersteller="kalvari", last=[1, 3, 6], zug=[0, 0.05, 1.1], folge={"Luftmenge": ["kein Luftzug, 1 kW", "kaum Luftzug, 3 kW", "kräftiger Luftzug, 6 kW"]})
# Druckregler: Standard 22 kg, 120 Cr, 2 / 4 / 6 bar
ausf("druckregler", "industrie", 74, 260, "DR-12", "Hält auch zwölf bar zurück.", bar=[2, 4, 8], folge={"Enddruck": ["2 bar, Triebwerke stottern", "4 bar, richtig für die Triebwerke", "8 bar, beschädigte Rohre platzen"]})
ausf("druckregler", "baureihe1", 48, 310, "DR BR 1", "Messing, mit Gewichtshebel. Regelt grob.", hersteller="hbs", bar=[1.5, 3.6, 5], folge={"Enddruck": ["1,5 bar, Triebwerke stottern", "3,6 bar, gerade genug", "5 bar"]})
ausf("ventil", "industrie", 66, 130, "AV-20", "Handrad, Spindel, Kette. Geht nie von selbst zu.")
# Schwerkraftplatte: Standard 26 kg, 340 Cr
ausf("schwerkraftplatte", "baureihe1", 120, 700, "SG BR 1", "Zieht stark und frisst Strom.", last=[0, 14, 28], kraft=1.4, folge={"Stärke": ["kein Zug", "halbe Kraft, 14 kW", "volle Kraft, 28 kW, zieht stärker als üblich"]})
ausf("schwerkraftplatte", "baureihe9", 11, 1150, "SG-9", "Dünn wie ein Tablett.", hersteller="asterion", last=[0, 3, 6], folge={"Stärke": ["kein Zug", "halbe Schwerkraft, 3 kW", "volle Schwerkraft, 6 kW"]})

for n, a in A.items():
    if a.get("braucht", {}).get("strom") and "last" not in a:
        raise SystemExit(f"{n}: Verbrauch fehlt in LAST")
    for e, q in a["einstellungen"].items():
        if len(q["stufen"]) != len(q["folge"]) or not 0 <= q["start"] < len(q["stufen"]):
            raise SystemExit(f"{n}: Einstellung {e} ist unvollstaendig")

json.dump(A, open("data/module.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)
print(sum(len(a.get("varianten", {})) for a in A.values()), "Ausfuehrungen in", len(LINIEN), "Linien")
print(len(A), "Steckbriefe,", sum(len(a["anschluesse"]) for a in A.values()), "Anschluesse")

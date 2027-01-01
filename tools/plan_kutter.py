"""Kutter mit außenliegenden Gussrippen und geschweißten Verstärkungen.

Aufruf:
    python tools/plan_kutter.py

Ansehen:
    ort=pruefschiff plan=kutter

Koordinaten in Metern:
    x = Steuerbord
    y = oben
    s = vom Heck zum Bug
"""

from schiffbau import *


# ---------------------------------------------------------------------------
# Materialfarben
# ---------------------------------------------------------------------------

GUSS = "525957"
GUSS_DUNKEL = "393f40"
GUSS_HELL = "747c78"
STAHL = "858d89"
STAHL_BLANK = "a0a49b"
SCHWEISS = "89877b"
SCHWEISS_DUNKEL = "68665e"
GRUNDIERUNG = "774b38"
OXID = "945b3e"
WARNGELB = "bd903c"

HALBBREITE = 5.40
HALBHOEHE = 4.60


# ---------------------------------------------------------------------------
# Geschlossene Verstärkungsprofile
#
# Die zusätzlichen Bauteile verwenden die reguläre Balkengeometrie
# des Baukastens. Sie besitzen eigene Schnittquerschnitte.
# ---------------------------------------------------------------------------

def profil(a, b, dicke, farbe):
    """Gerades Stahlprofil mit quadratischem Querschnitt."""
    if dicke <= 0.0:
        raise ValueError("Profilstärke muss positiv sein")

    if sum((a[i] - b[i]) ** 2 for i in range(3)) < 0.000001:
        raise ValueError("Profil ohne Länge")

    balken(
        a,
        b,
        w=dicke,
        h=dicke,
        farbe=farbe,
    )


def laengs(x, y, s0, s1, dicke, farbe):
    """Längsrippe in Schiffsrichtung."""
    profil(
        (x, y, s0),
        (x, y, s1),
        dicke,
        farbe,
    )


def senkrecht(x, y0, y1, s, dicke, farbe):
    """Stehende Verstärkungsrippe."""
    profil(
        (x, y0, s),
        (x, y1, s),
        dicke,
        farbe,
    )


def quer(x0, x1, y, s, dicke, farbe):
    """Querprofil über einem Dach- oder Bodenfeld."""
    profil(
        (x0, y, s),
        (x1, y, s),
        dicke,
        farbe,
    )


# ---------------------------------------------------------------------------
# Schweißnähte
#
# Kurze, unterschiedlich lange Auftragstücke liegen direkt neben
# den Gussrippen auf der Außenhaut. Die Nahtstücke sind geschlossen
# und besitzen jeweils eine eigene Auflagefläche.
# ---------------------------------------------------------------------------

def schweissnaht_seite(seite, y, s0, s1, muster=0):
    d = 0.042
    x = seite * (HALBBREITE + d * 0.5)

    laengen = (0.32, 0.24, 0.38, 0.29, 0.35)
    farben = (
        SCHWEISS,
        SCHWEISS_DUNKEL,
        STAHL_BLANK,
        SCHWEISS,
        GUSS_HELL,
    )

    pos = s0
    i = 0

    while pos < s1 - 0.09:
        j = (i + muster) % len(laengen)
        ende = min(pos + laengen[j], s1)

        laengs(
            x, y,
            pos, ende,
            d, farben[j],
        )

        pos = ende + 0.075
        i += 1


def schweissnaht_deck(x, s0, s1, oben, muster=0):
    d = 0.040
    y = oben * (HALBHOEHE + d * 0.5)

    laengen = (0.28, 0.39, 0.31, 0.24)
    farben = (
        SCHWEISS,
        STAHL,
        SCHWEISS_DUNKEL,
        SCHWEISS,
    )

    pos = s0
    i = 0

    while pos < s1 - 0.08:
        j = (i + muster) % len(laengen)
        ende = min(pos + laengen[j], s1)

        laengs(
            x, y,
            pos, ende,
            d, farben[j],
        )

        pos = ende + 0.085
        i += 1


# ---------------------------------------------------------------------------
# Seitliche Gussrahmen
#
# Außenliegende Längsgurte mit zurückgesetzten offenen Feldern.
# Die senkrechten Rippen enden bündig zwischen den Gurten.
# Eine zweite Materialstufe bildet die verstärkten Gussknoten.
# ---------------------------------------------------------------------------

def gussfeld(seite, s0, s1, y0, y1, variante=0):
    gurt = 0.18
    rippe = 0.16

    x_gurt = seite * (HALBBREITE + gurt * 0.5)
    x_rippe = seite * (HALBBREITE + rippe * 0.5)

    unten = y0 + gurt * 0.5
    oben = y1 - gurt * 0.5

    links = s0 + rippe * 0.5
    rechts = s1 - rippe * 0.5
    mitte = (s0 + s1) * 0.5

    if s1 - s0 < 1.10 or y1 - y0 < 0.80:
        raise ValueError("Gussfeld zu klein")

    # Die durchgehenden Gurte bilden die kräftige Außenkontur.
    laengs(
        x_gurt, unten, s0, s1,
        gurt, GUSS_DUNKEL,
    )

    laengs(
        x_gurt, oben, s0, s1,
        gurt, GUSS_HELL,
    )

    # Die beiden Endrippen sitzen unmittelbar auf der Bordwand.
    for station in (links, rechts):
        senkrecht(
            x_rippe,
            y0 + gurt,
            y1 - gurt,
            station,
            rippe,
            GUSS,
        )

    # Unterschiedliche Gussformen für Haupt- und Nebenfelder.
    if variante == 0:
        stationen = (mitte,)
    elif variante == 1:
        stationen = (
            s0 + (s1 - s0) * 0.34,
            s0 + (s1 - s0) * 0.66,
        )
    else:
        stationen = (
            s0 + (s1 - s0) * 0.42,
        )

    for i, station in enumerate(stationen):
        senkrecht(
            x_rippe,
            y0 + gurt,
            y1 - gurt,
            station,
            rippe,
            GRUNDIERUNG if i == 0 and variante == 1 else GUSS_HELL,
        )

    # Flache Gussverdickungen auf den beiden Hauptgurten.
    # Die Rückseite sitzt genau auf deren äußerer Fläche.
    d = 0.10
    x_knoten = seite * (HALBBREITE + gurt + d * 0.5)

    for i, station in enumerate((links, *stationen, rechts)):
        a = max(s0 + 0.025, station - 0.17)
        b = min(s1 - 0.025, station + 0.17)

        laengs(
            x_knoten, oben,
            a, b,
            d,
            WARNGELB if i == 1 and variante == 1 else STAHL,
        )

        laengs(
            x_knoten, unten,
            a, b,
            d,
            GUSS_HELL,
        )

    # Unterbrochene Schweißraupen entlang der Gurtkanten.
    schweissnaht_seite(
        seite,
        y0 - 0.021,
        s0 + 0.09,
        s1 - 0.09,
        variante,
    )

    if variante != 2:
        schweissnaht_seite(
            seite,
            y1 + 0.021,
            s0 + 0.09,
            s1 - 0.09,
            variante + 2,
        )

    # Kleine, flachere Rechteckrippen innerhalb eines Gussfeldes.
    # Jede Rippe besitzt eine selbstständige Auflage auf der Haut.
    grenzen = [links, *stationen, rechts]

    for i, (a, b) in enumerate(zip(grenzen, grenzen[1:])):
        if b - a < 0.65:
            continue

        if (i + variante) % 2:
            continue

        d_innen = 0.075
        x_innen = seite * (HALBBREITE + d_innen * 0.5)
        y_innen = y0 + (y1 - y0) * 0.43

        laengs(
            x_innen,
            y_innen,
            a + rippe * 0.5,
            b - rippe * 0.5,
            d_innen,
            SCHWEISS_DUNKEL,
        )


# ---------------------------------------------------------------------------
# Verstärkung unter den Triebwerksaufnahmen
# ---------------------------------------------------------------------------

def pylonverstaerkung(seite):
    """Zwei gestufte Rippen unterhalb des vorhandenen Auslegers."""
    s0 = 4.12
    s1 = 7.88

    # Der Pylon befindet sich oberhalb dieser Baugruppe.
    # Beide Profile liegen vollständig auf der senkrechten Facette.
    d = 0.22
    x = seite * (HALBBREITE + d * 0.5)

    laengs(x, -1.02, s0, s1, d, GUSS_HELL)
    laengs(x, -2.22, s0, s1, d, GUSS_DUNKEL)

    for i, s in enumerate((4.30, 5.16, 6.00, 6.84, 7.70)):
        dicke = 0.18 if i in (0, 2, 4) else 0.12

        senkrecht(
            seite * (HALBBREITE + dicke * 0.5),
            -2.11,
            -1.13,
            s,
            dicke,
            OXID if i == 2 else GUSS,
        )

    # Aufgedoppelte Verschleißstücke an den Hauptbelastungspunkten.
    d_schuh = 0.12
    x_schuh = seite * (HALBBREITE + d + d_schuh * 0.5)

    for i, s in enumerate((4.42, 6.00, 7.58)):
        laengs(
            x_schuh,
            -2.22,
            s - 0.23,
            s + 0.23,
            d_schuh,
            STAHL_BLANK if i != 1 else WARNGELB,
        )

    schweissnaht_seite(
        seite, -2.351,
        4.22, 7.78,
        2 if seite < 0 else 0,
    )


# ---------------------------------------------------------------------------
# Dach- und Kielpaneele
#
# Die Verstärkungen liegen ausschließlich im geraden Mittelteil
# des Rumpfes. Die vorhandenen Bug- und Heckschrägen bleiben frei.
# ---------------------------------------------------------------------------

def deckfeld(vorzeichen, x0, x1, s0, s1, variante=0):
    """Offener Rahmen aus zwei Längsgurten und Querrippen."""
    d = 0.14
    y = vorzeichen * (HALBHOEHE + d * 0.5)

    links = x0 + d * 0.5
    rechts = x1 - d * 0.5

    if x1 - x0 < 0.65 or s1 - s0 < 1.0:
        raise ValueError("Deckfeld zu klein")

    laengs(links, y, s0, s1, d, GUSS)
    laengs(rechts, y, s0, s1, d, GUSS_HELL)

    stationen = [
        s0 + d * 0.5,
        s1 - d * 0.5,
    ]

    if variante == 1:
        stationen.insert(1, (s0 + s1) * 0.5)

    for i, station in enumerate(stationen):
        quer(
            x0 + d,
            x1 - d,
            y, station,
            d,
            GRUNDIERUNG if variante == 1 and i == 1 else GUSS_DUNKEL,
        )

    # Kurze erhabene Rippen auf dem freien Paneelgrund.
    innen_d = 0.075
    innen_y = vorzeichen * (HALBHOEHE + innen_d * 0.5)

    for i, (a, b) in enumerate(zip(stationen, stationen[1:])):
        frei_s0 = a + d * 0.5 + 0.13
        frei_s1 = b - d * 0.5 - 0.13

        if frei_s1 - frei_s0 < 0.30:
            continue

        for j in range(3):
            x = x0 + (x1 - x0) * (0.30 + j * 0.20)

            laengs(
                x,
                innen_y,
                frei_s0,
                frei_s1,
                innen_d,
                STAHL if j == 1 and i == 0 else GUSS_HELL,
            )

    # Schweißsaum an der äußeren Längsseite.
    naht_x = x0 - 0.020 if x0 < 0 else x1 + 0.020

    schweissnaht_deck(
        naht_x,
        s0 + 0.10,
        s1 - 0.10,
        vorzeichen,
        variante,
    )


def kielrippen():
    """Unterseitige, unterbrochene Verstärkungen des Maschinenbereichs."""
    for seite in (-1, 1):
        xa, xb = sorted((seite * 1.28, seite * 2.96))

        deckfeld(
            -1, xa, xb,
            4.10, 7.42,
            1,
        )

        deckfeld(
            -1, xa, xb,
            10.88, 13.48,
            0,
        )

    # Durchgehender unterer Kielsteg zwischen den seitlichen Feldern.
    d = 0.19
    y = -HALBHOEHE - d * 0.5

    laengs(0.0, y, 4.10, 13.48, d, GUSS_DUNKEL)

    # Seitlich angesetzte kurze Flanschrippen.
    for i, s in enumerate((4.38, 7.14, 11.16, 13.20)):
        for seite in (-1, 1):
            quer(
                seite * d * 0.5,
                seite * 1.05,
                -HALBHOEHE - 0.055,
                s,
                0.11,
                GRUNDIERUNG if i == 2 else GUSS_HELL,
            )


def dachrippen():
    """Zwei getrennte Gruppen auf ausgewählten Dachpaneelen."""
    for seite in (-1, 1):
        xa, xb = sorted((seite * 0.88, seite * 2.85))

        deckfeld(
            1, xa, xb,
            7.98, 10.20,
            0,
        )

        deckfeld(
            1, xa, xb,
            13.98, 15.40,
            1 if seite < 0 else 0,
        )


def aussenverstaerkungen():
    """Verstärkungen mit freien Zwischenfeldern und einzelnen Reparaturnähten."""
    for seite in (-1, 1):
        pylonverstaerkung(seite)

        # Seitliche Lastverteilung am Maschinenraum.
        gussfeld(
            seite,
            8.04, 10.24,
            -2.40, 0.32,
            0,
        )

        # Größeres Feld am Übergang zur Brücke.
        gussfeld(
            seite,
            10.82, 13.52,
            -2.40, 1.96,
            1,
        )

        # Das vordere Feld bleibt deutlich hinter dem Lukenausschnitt.
        gussfeld(
            seite,
            14.05, 15.34,
            -2.20, 1.65,
            2,
        )

    # Ein einzelnes nachgeschweißtes Feld auf Backbord.
    # Steuerbord bleibt für den Einstieg bei s = 16.6 vollständig frei.
    gussfeld(
        -1,
        15.82, 17.18,
        -1.76, 0.76,
        2,
    )

    dachrippen()
    kielrippen()


# ---------------------------------------------------------------------------
# Zusätzliche geometrische Prüfung der Verstärkungen
#
# Die neuen Profile sind achsenparallel. Ihre tatsächlichen quaderförmigen
# Volumen lassen sich deshalb ohne vergrößerte Endkappen vergleichen.
# Flächenkontakt ist erlaubt, Volumenüberschneidung nicht.
# ---------------------------------------------------------------------------

def profilgrenzen(q):
    a = q["a"]
    b = q["b"]

    achsen = [
        i for i in range(3)
        if abs(a[i] - b[i]) > 0.00001
    ]

    if len(achsen) != 1:
        raise ValueError("Verstärkungsprofil ist nicht achsenparallel")

    if abs(q["w"] - q["h"]) > 0.00001:
        raise ValueError("Unerwarteter Profilquerschnitt")

    achse = achsen[0]
    halb = q["w"] * 0.5

    lo = []
    hi = []

    for i in range(3):
        rand = 0.0 if i == achse else halb
        lo.append(min(a[i], b[i]) - rand)
        hi.append(max(a[i], b[i]) + rand)

    return lo, hi


def pruefe_verstaerkungen(erster):
    teile = P["balken"][erster:]
    grenzen = [profilgrenzen(q) for q in teile]
    toleranz = 0.0001

    for i, (a, b) in enumerate(grenzen):
        # Nur ebene Außenfacetten im konstanten Rumpfabschnitt.
        an_seite = (
            abs(a[0] - HALBBREITE) < toleranz
            or abs(b[0] + HALBBREITE) < toleranz
        )

        an_deck = (
            abs(a[1] - HALBHOEHE) < toleranz
            or abs(b[1] + HALBHOEHE) < toleranz
        )

        kontakt = an_seite or an_deck

        for j, (c, d) in enumerate(grenzen):
            if i == j:
                continue

            gemeinsam = [
                min(b[k], d[k]) - max(a[k], c[k])
                for k in range(3)
            ]

            if min(gemeinsam) > toleranz:
                raise ValueError(
                    f"Verstärkungen {i} und {j} überschneiden sich"
                )

            # Zwei positive Kontaktmaße ergeben eine Auflagefläche.
            if (
                min(gemeinsam) >= -toleranz
                and sum(v > toleranz for v in gemeinsam) >= 2
            ):
                kontakt = True

        if not kontakt:
            raise ValueError(
                f"Verstärkung {i} ohne tragenden Flächenkontakt"
            )

        if a[2] < 3.60 - toleranz or b[2] > 17.40 + toleranz:
            raise ValueError(
                f"Verstärkung {i} ragt in die Rumpfverjüngung"
            )

        # Zusätzliche Freihaltung der äußeren Lukenzone.
        if (
            b[0] > HALBBREITE - toleranz
            and a[2] < 17.35
            and b[2] > 15.85
            and a[1] < 1.10
            and b[1] > -1.00
        ):
            raise ValueError(
                f"Verstärkung {i} versperrt den Einstieg"
            )

    print(
        f"  {len(teile)} Verstärkungsprofile "
        "auf gegenseitige Überschneidungen und Kontakt geprüft"
    )


# ---------------------------------------------------------------------------
# 1. Räume und Türen
# ---------------------------------------------------------------------------

beginne(
    "kutter",
    "Kutter",
    start=(0, 0.2, 11.4),
    mitte=10,
)

raum(
    "maschine", "Maschinenraum",
    (-3.4, 3.4),
    (-2.8, 2.8),
    (3.6, 12.4),
    "reaktor",
)

raum(
    "bruecke", "Brücke",
    (-2.6, 2.6),
    (-1.2, 1.8),
    (13.8, 18.2),
    "schiff",
)

durchgang("maschine", "bruecke")

einstieg(
    "luke",
    "bruecke",
    "steuerbord",
    16.6,
    halb=5.4,
)


# ---------------------------------------------------------------------------
# 2. Rumpf und Antrieb
# ---------------------------------------------------------------------------

rumpfteil(
    "rumpf",
    breite=10.8,
    hoehe=9.2,
    laenge=21,
    meide=[(4.6, 7.4)],
)

for z in (1, -1):
    antriebsgondel(
        z,
        "rumpf",
        5.4,
        1.35,
        6.0,
        wand=3.6,
    )


# ---------------------------------------------------------------------------
# 3. Module
# ---------------------------------------------------------------------------

im_raum(
    "reaktor", "reaktor",
    "maschine", 0, 8.4,
)

an_wand(
    "schrank", "schaltschrank",
    "maschine", "backbord", 8.4,
)

an_wand(
    "v1", "verteiler",
    "maschine", "backbord", 10.4,
    y=0.9,
    titel="Verteiler K1",
    licht=["maschine"],
)

an_wand(
    "v1b", "verteiler",
    "maschine", "steuerbord", 8.2,
    y=0.9,
    titel="Verteiler K3",
)

an_wand(
    "d1", "dose",
    "maschine", "bug", 0,
    y=2.2,
    titel="Dose K3",
)

an_wand(
    "akku", "akkubank",
    "maschine", "bug", -2.0,
    variante="haushalt",
)

im_raum(
    "tank_1", "tank",
    "maschine", 2.25, 9.9,
)

an_wand(
    "ventil", "ventil",
    "maschine", "steuerbord", 6.6,
    y=-1.6,
)

im_raum(
    "pumpe", "pumpe",
    "maschine", 2.3, 4.4,
    variante="eigenbau",
)

im_raum(
    "vz", "verzweiger_sprit",
    "maschine", 0.6, 4.2,
)

im_raum(
    "wassertank", "wassertank",
    "maschine", -2.3, 5.8,
)

an_wand(
    "wasser", "wasseraufbereiter",
    "maschine", "heck", -0.75,
    y=1.2,
)

an_wand(
    "v2", "verteiler",
    "bruecke", "backbord", 14.6,
    y=0.6,
    titel="Verteiler K2",
    licht=["bruecke"],
    variante="haushalt",
)

an_wand(
    "steuer", "steuercomputer",
    "bruecke", "backbord", 16.4,
)

an_wand(
    "kurs", "kursrechner",
    "bruecke", "steuerbord", 15.0,
)

an_wand(
    "p_bruecke", "brueckenpult",
    "bruecke", "bug", 0,
    steuert=["triebwerk_sb", "triebwerk_bb"],
)

for n in ("reaktor", "tank_1", "pumpe", "vz", "wassertank"):
    gestell(n)


# ---------------------------------------------------------------------------
# 4. Beleuchtung
# ---------------------------------------------------------------------------

deckenlicht("v1", "maschine")
deckenlicht("v2", "bruecke")


# ---------------------------------------------------------------------------
# 5. Treibstoff und Wasser
# ---------------------------------------------------------------------------

verlege("tank_1", "ventil.a", r=0.07)
verlege("ventil.b", "pumpe.ein", r=0.07)
verlege("pumpe.aus", "vz", r=0.07)

gondelrohr(1, "vz")
gondelrohr(-1, "vz")

verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")


# ---------------------------------------------------------------------------
# 6. Strom und Daten
# ---------------------------------------------------------------------------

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


# ---------------------------------------------------------------------------
# 7. Äußere Verstärkungen
#
# Die zusätzlichen Profile sitzen außerhalb der geschlossenen Rumpfhaut.
# Sie werden nach den originalen Leitungswegen angelegt, damit die
# bestehende Wegsuche und Anschlusswahl unverändert bleiben.
# ---------------------------------------------------------------------------

erster_beschlag = len(P["balken"])

aussenverstaerkungen()
pruefe_verstaerkungen(erster_beschlag)


# ---------------------------------------------------------------------------
# 8. Beute und Reparaturmaterial
# ---------------------------------------------------------------------------

beute("maschine", "mechanik", 4)
beute("bruecke", "persoenlich", 3)
flickzeug(-0.5, -0.4, 14.4)


# ---------------------------------------------------------------------------
# 9. Planprüfung und Ausgabe
# ---------------------------------------------------------------------------

fertig()

"""Werftschiff mit Werkhalle und schweren Stahlverstärkungen.

Aufruf:
    python tools/plan_werftschiff.py

Einrichtung und zusätzliche Außenanlagen:
    world/werftbau.gd

Koordinaten in Metern:
    x = Steuerbord
    y = oben
    s = vom Heck zum Bug
"""

from schiffbau import *


# ---------------------------------------------------------------------------
# Materialpalette
# ---------------------------------------------------------------------------

GUSS = "464c4d"
GUSS_DUNKEL = "323839"
GUSS_HELL = "626969"
STAHL_BLANK = "929b99"
STAHL_ALT = "747b78"
OXID = "754536"
OXID_HELL = "995738"
GRUNDIERUNG = "634337"
WARNGELB = "c59636"
GRAPHIT = "272d30"
PETROL = "405957"

RUMPF_FARBEN = [
    "757b77",
    "666e6b",
    "858780",
    "716e62",
    "565e5d",
    "806653",
    "787d76",
    "626765",
]

GONDEL_FARBEN = [
    "525958",
    "646966",
    "714b39",
    "777b72",
    "454d4e",
]

PYLON_FARBEN = [
    "494f50",
    "5e6462",
    "754937",
    "666b67",
]


# ---------------------------------------------------------------------------
# Geschlossene, achsenparallele Stahlprofile
#
# Die Balken des Baukastens bleiben einzelne Teile der Schnittgeometrie.
# Quadratische Querschnitte vermeiden Abhängigkeiten von der Rollrichtung
# des jeweiligen Balkens.
# ---------------------------------------------------------------------------

def stahl_x(x0, x1, y, s, dick, farbe):
    """Waagerechter Querträger."""
    a, b = sorted((x0, x1))
    if b - a <= 0.001:
        raise ValueError("Querträger ohne Länge")
    balken(
        (a, y, s),
        (b, y, s),
        w=dick,
        h=dick,
        farbe=farbe,
    )


def stahl_y(x, y0, y1, s, dick, farbe):
    """Senkrechter Gusssteg."""
    a, b = sorted((y0, y1))
    if b - a <= 0.001:
        raise ValueError("Gusssteg ohne Länge")
    balken(
        (x, a, s),
        (x, b, s),
        w=dick,
        h=dick,
        farbe=farbe,
    )


def stahl_s(x, y, s0, s1, dick, farbe):
    """Längsträger in Schiffsrichtung."""
    a, b = sorted((s0, s1))
    if b - a <= 0.001:
        raise ValueError("Längsträger ohne Länge")
    balken(
        (x, y, a),
        (x, y, b),
        w=dick,
        h=dick,
        farbe=farbe,
    )


# ---------------------------------------------------------------------------
# Außenbau
# ---------------------------------------------------------------------------

def gusswange(seite, anfang, ende, ausladung, variante):
    """Offener Rammschutz mit zwei Gurten und schweren Querjochen.

    Die Wangen sitzen auf der senkrechten Rumpffacette.
    Zwischen den Gurten bleiben sichtbare, durchgehende Öffnungen.
    """
    grund = 5.4
    aussen = grund + ausladung

    oben = -0.62
    unten = -2.40

    gurt = 0.30
    joch = 0.30
    steg = 0.24

    laenge = ende - anfang
    mitte = (anfang + ende) * 0.5

    stationen = [
        anfang + 0.15,
        mitte,
        ende - 0.15,
    ]

    x_gurt = seite * (aussen - gurt * 0.5)
    x_innen = seite * grund
    x_ansatz = seite * (aussen - gurt)

    # Durchlaufende äußere Lastgurte.
    stahl_s(
        x_gurt, oben, anfang, ende,
        gurt, GUSS_HELL,
    )
    stahl_s(
        x_gurt, unten, anfang, ende,
        gurt, GUSS_DUNKEL,
    )

    # Die Querjoche enden an der Innenseite der Lastgurte.
    for i, station in enumerate(stationen):
        farbe = OXID if i == 1 else GUSS

        stahl_x(
            x_innen, x_ansatz,
            oben, station, joch, farbe,
        )
        stahl_x(
            x_innen, x_ansatz,
            unten, station, joch, farbe,
        )

        # Schwere senkrechte Außenrippen.
        stahl_y(
            x_gurt,
            unten + gurt * 0.5,
            oben - gurt * 0.5,
            station,
            steg,
            GUSS_HELL if i != 1 else OXID_HELL,
        )

    # Längliche, nach innen versetzte Rippe zwischen den Jochen.
    # Ihr Ende stößt jeweils unmittelbar an eine senkrechte Rippe.
    for i in range(len(stationen) - 1):
        a = stationen[i] + steg * 0.5
        b = stationen[i + 1] - steg * 0.5

        if b - a < 0.35:
            continue

        stahl_s(
            x_gurt,
            -1.51,
            a,
            b,
            0.14,
            STAHL_ALT if i != variante else GRUNDIERUNG,
        )

    # Kurze, vorstehende Verschleißstücke an den Enden.
    for station in (anfang + 0.43, ende - 0.43):
        stahl_s(
            seite * (aussen + 0.06),
            oben,
            station - 0.24,
            station + 0.24,
            0.12,
            WARNGELB,
        )

    # Breitere mittlere Rammbosse.
    # Die rückwärtige Fläche liegt auf der Außenrippe.
    stahl_y(
        seite * (aussen + 0.07 - 0.03),
        -1.30,
        -0.94,
        mitte,
        0.14,
        STAHL_BLANK,
    )


def kielrahmen(seite):
    """Unterflurrahmen mit tiefen offenen Gefachen."""
    x = seite * 2.64
    dach = -4.60
    gurt_y = -5.34
    gurt = 0.32

    stationen = (
        8.60,
        11.70,
        14.80,
        17.90,
        21.00,
        24.10,
        27.20,
        29.10,
    )

    stahl_s(
        x,
        gurt_y,
        stationen[0] - 0.16,
        stationen[-1] + 0.16,
        gurt,
        GUSS,
    )

    for i, station in enumerate(stationen):
        stahl_y(
            x,
            gurt_y + gurt * 0.5,
            dach,
            station,
            0.30,
            OXID if i in (0, 3, 6) else GUSS_HELL,
        )

    # Aufgeschweißte Schuhe unter dem tragenden Längsgurt.
    for i in (0, 2, 4, 6):
        station = stationen[i]

        stahl_s(
            x,
            gurt_y - 0.24,
            station - 0.13,
            station + 0.68,
            0.16,
            STAHL_ALT if i != 4 else WARNGELB,
        )


def kielquerjoch(station, farbe):
    """Querverbund zwischen beiden unteren Längsgurten."""
    stahl_x(
        -2.48,
        2.48,
        -5.34,
        station,
        0.26,
        farbe,
    )

    # Mittlere Aufhängung bis zur Unterseite der Rumpfhaut.
    stahl_y(
        0.0,
        -5.21,
        -4.60,
        station,
        0.24,
        GUSS_HELL,
    )


def aussenrahmen():
    """Unterschiedlich weit ausladende Werft- und Rammschutzrahmen.

    Um beide Einstiege bleiben die vollständigen Arbeitsbereiche frei.
    Die Antriebsgondeln und ihre bisherige Aufhängung bleiben erhalten.
    """
    for seite in (-1, 1):
        gusswange(
            seite,
            11.20,
            17.80,
            1.24 if seite < 0 else 1.02,
            0,
        )

        gusswange(
            seite,
            26.00,
            29.30,
            0.88 if seite < 0 else 1.10,
            1,
        )

        kielrahmen(seite)

    # Nur die der jeweiligen Luke gegenüberliegende Bordseite ausbauen.
    gusswange(-1, 18.50, 21.70, 0.94, 1)
    gusswange(1, 22.50, 25.40, 1.14, 0)

    for station, farbe in (
        (11.70, GUSS_DUNKEL),
        (17.90, GRUNDIERUNG),
        (24.10, GUSS_DUNKEL),
        (29.10, GUSS_HELL),
    ):
        kielquerjoch(station, farbe)


# ---------------------------------------------------------------------------
# Innenausbau
# ---------------------------------------------------------------------------

def industrievariante(art, bisher=""):
    """Verwendet vorhandene Industriemodelle mit identischen Anschlüssen.

    Explizit gewählte Baureihen über LINIE haben Vorrang.
    """
    varianten = ART[art].get("varianten", {})

    if UMBAU and UMBAU in varianten:
        return UMBAU

    if "industrie" in varianten:
        return "industrie"

    if bisher in varianten:
        return bisher

    return ""


def balkengrenzen(q):
    """Konservative Begrenzung eines vorhandenen Balkens."""
    radius = max(q["w"], q["h"]) * 0.5
    a = q["a"]
    b = q["b"]

    lo = [min(a[i], b[i]) - radius for i in range(3)]
    hi = [max(a[i], b[i]) + radius for i in range(3)]

    return lo, hi


def trifft_kasten(a, b, c, d, luft=0.0):
    return all(
        a[i] < d[i] + luft and c[i] < b[i] + luft
        for i in range(3)
    )


def innen_frei(lo, hi):
    """Prüft bekannte Geräte, Balken, Lampen und Leitungswege."""

    for n in MOD:
        a, b = quader(n)
        p, q = plan(a), plan(b)

        u = [min(p[i], q[i]) for i in range(3)]
        v = [max(p[i], q[i]) for i in range(3)]

        if trifft_kasten(lo, hi, u, v, 0.10):
            return False

        # Auch die freien Anschlussflächen zugänglich lassen.
        for port in ART[MOD[n]["art"]]["anschluesse"]:
            p0, normal, _ = anschluss(f"{n}.{port}")
            p1 = p0 + normal * 0.30

            a0, a1 = plan(p0), plan(p1)
            u = [min(a0[i], a1[i]) for i in range(3)]
            v = [max(a0[i], a1[i]) for i in range(3)]

            if trifft_kasten(lo, hi, u, v, 0.10):
                return False

    for a, b in FREI:
        if trifft_kasten(lo, hi, a, b, 0.20):
            return False

    for q in P["balken"]:
        a, b = balkengrenzen(q)
        if trifft_kasten(lo, hi, a, b, 0.025):
            return False

    for q in P["dinge"]:
        modell = q["id"]
        if modell not in MASS:
            continue

        _, mass = MASS[modell]
        p = q["p"]
        basis = dreh(ry=q.get("w", 0))
        halb = np.abs(basis) @ (np.array(mass, float) * 0.5)

        a = [p[i] - halb[i] for i in range(3)]
        b = [p[i] + halb[i] for i in range(3)]

        if trifft_kasten(lo, hi, a, b, 0.08):
            return False

    for leitung in LEIT:
        for p, q in zip(leitung["w"], leitung["w"][1:]):
            a, b = plan(p), plan(q)
            u = [min(a[i], b[i]) for i in range(3)]
            v = [max(a[i], b[i]) for i in range(3)]

            if trifft_kasten(
                lo, hi, u, v,
                leitung["r"] + 0.08,
            ):
                return False

    return True


def deckenkonsole(raumname, seite, station, breite, tiefe):
    """Schwere, gestufte Deckenkonsole mit offenem Zwischenfeld.

    Die beiden Köpfe hängen an der Raumdecke.
    Der untere Riegel und der Mittelsteg schließen bündig an.
    """
    a, b = RAUM[raumname]
    decke = b[1]

    x0 = 0.68
    x1 = x0 + breite
    x2 = x1 - 0.20

    xx = sorted((seite * x0, seite * x1))

    lo = [xx[0], decke - tiefe, station - 0.10]
    hi = [xx[1], decke, station + 0.10]

    if not innen_frei(lo, hi):
        return False

    d = 0.20
    y = decke - tiefe + d * 0.5

    # Unterer Gussriegel.
    stahl_x(
        seite * x0,
        seite * x1,
        y,
        station,
        d,
        GUSS,
    )

    # Zwei tragende Köpfe mit einem echten offenen Feld dazwischen.
    for x in (x0 + d * 0.5, x1 - d * 0.5):
        stahl_y(
            seite * x,
            y + d * 0.5,
            decke,
            station,
            d,
            GUSS_HELL,
        )

    # Schmaler Mittelsteg als gegossene Aussteifung.
    if breite >= 1.40:
        stahl_y(
            seite * (x0 + x2) * 0.5,
            y + d * 0.5,
            decke,
            station,
            0.12,
            GRUNDIERUNG,
        )

    return True


def innenausbau():
    """Tragende Deckeneinbauten oberhalb der begehbaren Bereiche."""
    for seite in (-1, 1):
        for station in (15.80, 18.30, 21.80, 24.60, 26.20):
            deckenkonsole(
                "werkhalle",
                seite,
                station,
                breite=2.40,
                tiefe=0.46,
            )

        for station in (5.80, 9.40, 11.40):
            deckenkonsole(
                "maschine",
                seite,
                station,
                breite=1.94,
                tiefe=0.42,
            )

        for station in (29.60, 31.20):
            deckenkonsole(
                "bruecke",
                seite,
                station,
                breite=1.20,
                tiefe=0.32,
            )


# ---------------------------------------------------------------------------
# 1. Räume und Durchgänge
# ---------------------------------------------------------------------------

beginne(
    "werftschiff",
    "Werftschiff",
    start=(0, 0, 20.0),
    mitte=17,
)

# Der Zusatz enthält die projektspezifische Werkstatteinrichtung
# und die Außenanlagen einschließlich ihrer Geräteverbindungen.
P["zusatz"] = "werftbau"

raum(
    "maschine", "Maschinenraum",
    (-3.4, 3.4), (-2.8, 2.8), (3.6, 12.4), "reaktor",
)

raum(
    "werkhalle", "Werkhalle",
    (-3.4, 3.4), (-1.9, 2.1), (13.8, 27.0), "schiff",
)

raum(
    "bruecke", "Brücke",
    (-2.2, 2.2), (-1.2, 1.6), (28.4, 32.0), "schiff",
)

durchgang("maschine", "werkhalle")
durchgang("werkhalle", "bruecke")

einstieg(
    "luke", "werkhalle",
    "steuerbord", 20.4, halb=5.4,
)

einstieg(
    "luke_bb", "werkhalle",
    "backbord", 24.0, halb=5.4,
)


# ---------------------------------------------------------------------------
# 2. Rumpf und Antrieb
# ---------------------------------------------------------------------------

rumpfteil(
    "rumpf",
    breite=10.8,
    hoehe=9.2,
    laenge=33.2,
    meide=[
        (4.6, 7.4),
        (19.0, 21.8),
        (22.6, 25.4),
    ],
    farben=RUMPF_FARBEN.copy(),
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

    seite = "sb" if z > 0 else "bb"

    SEK["gondel_" + seite]["farben"] = GONDEL_FARBEN.copy()
    SEK["pylon_" + seite]["farben"] = PYLON_FARBEN.copy()

aussenrahmen()


# ---------------------------------------------------------------------------
# 3. Maschinenraum
# ---------------------------------------------------------------------------

im_raum(
    "reaktor", "reaktor",
    "maschine", 0, 8.4,
    variante=industrievariante("reaktor"),
)

an_wand(
    "schrank", "schaltschrank",
    "maschine", "backbord", 8.4,
    variante=industrievariante("schaltschrank"),
)

an_wand(
    "v1", "verteiler", "maschine", "backbord",
    10.4,
    y=0.9,
    titel="Verteiler K1",
    licht=["maschine"],
    variante=industrievariante("verteiler"),
)

an_wand(
    "v1b", "verteiler", "maschine", "steuerbord",
    8.2,
    y=0.9,
    titel="Verteiler K3",
    variante=industrievariante("verteiler"),
)

an_wand(
    "d1", "dose", "maschine", "bug",
    0,
    y=2.2,
    titel="Dose K3",
    variante=industrievariante("dose"),
)

an_wand(
    "akku", "akkubank", "maschine", "bug",
    -2.0,
    variante=industrievariante("akkubank", "haushalt"),
)

im_raum(
    "tank_1", "tank", "maschine",
    2.25, 9.9,
    variante=industrievariante("tank"),
)

an_wand(
    "ventil", "ventil", "maschine", "steuerbord",
    6.6,
    y=-1.6,
    variante=industrievariante("ventil"),
)

im_raum(
    "pumpe", "pumpe", "maschine",
    2.3, 4.4,
    variante=industrievariante("pumpe", "eigenbau"),
)

im_raum(
    "vz", "verzweiger_sprit", "maschine",
    0.6, 4.2,
    variante=industrievariante("verzweiger_sprit"),
)

im_raum(
    "wassertank", "wassertank", "maschine",
    -2.3, 5.8,
    variante=industrievariante("wassertank"),
)

an_wand(
    "wasser", "wasseraufbereiter", "maschine", "heck",
    -0.75,
    y=1.2,
    variante=industrievariante("wasseraufbereiter"),
)

for n in ("reaktor", "tank_1", "pumpe", "vz", "wassertank"):
    gestell(n)


# ---------------------------------------------------------------------------
# 4. Werkhalle
# ---------------------------------------------------------------------------

an_wand(
    "v3", "verteiler", "werkhalle", "heck",
    -2.05,
    y=0.72,
    titel="Verteiler V3",
    licht=["werkhalle"],
    variante=industrievariante("verteiler"),
)

an_wand(
    "d_innen", "dose", "werkhalle", "bug",
    -2.05,
    y=1.4,
    titel="Werkhalle und Instrumente",
    variante=industrievariante("dose"),
)

an_wand(
    "d_aussen", "dose", "werkhalle", "steuerbord",
    18.0,
    y=1.4,
    titel="Außenanlagen",
    variante=industrievariante("dose"),
)

an_wand(
    "d_mitte", "dose", "werkhalle", "backbord",
    19.6,
    y=1.7,
    titel="Dose Werkhalle",
    variante=industrievariante("dose"),
)


# ---------------------------------------------------------------------------
# 5. Brücke
# ---------------------------------------------------------------------------

an_wand(
    "v2", "verteiler", "bruecke", "backbord",
    29.0,
    y=0.6,
    titel="Verteiler K2",
    licht=["bruecke"],
    variante=industrievariante("verteiler", "haushalt"),
)

an_wand(
    "steuer", "steuercomputer",
    "bruecke", "backbord", 30.7,
    variante=industrievariante("steuercomputer"),
)

an_wand(
    "kurs", "kursrechner",
    "bruecke", "heck", -1.6,
    variante=industrievariante("kursrechner"),
)

an_wand(
    "p_bruecke", "brueckenpult",
    "bruecke", "steuerbord",
    30.0,
    steuert=["triebwerk_sb", "triebwerk_bb"],
    variante=industrievariante("brueckenpult"),
)


# ---------------------------------------------------------------------------
# 6. Beleuchtung
# ---------------------------------------------------------------------------

deckenlicht("v1", "maschine")
deckenlicht("v2", "bruecke")
deckenlicht("v3.o2", "werkhalle")


# ---------------------------------------------------------------------------
# 7. Treibstoff und Kühlwasser
# ---------------------------------------------------------------------------

verlege("tank_1", "ventil.a", r=0.07)
verlege("ventil.b", "pumpe.ein", r=0.07)
verlege("pumpe.aus", "vz", r=0.07)

gondelrohr(1, "vz")
gondelrohr(-1, "vz")

verlege("wassertank", "wasser.roh")
verlege("wasser.rein", "reaktor")


# ---------------------------------------------------------------------------
# 8. Bordnetz
# ---------------------------------------------------------------------------

verlege("reaktor", "schrank")
verlege("schrank", "v1")
verlege("schrank", "d1")
verlege("d1", "v1b")
verlege("v1", "d_bb")
verlege("v1b", "d_sb")
verlege("v1b", "pumpe")
verlege("v1", "wasser")

verlege("v1", "v3.o1")
verlege("v3.o3", "d_mitte")
verlege("d_mitte", "d_innen.u")
verlege("d_innen", "v2")
verlege("v3.u4", "d_aussen.l")
verlege("v3.u1", "akku")

verlege("v2", "steuer")
verlege("v2", "kurs")
verlege("v2", "p_bruecke")


# ---------------------------------------------------------------------------
# 9. Sekundäre Innenverstärkungen
#
# Erst nach der Leitungsverlegung einsetzen, damit die vorhandenen
# Anschlüsse und Leitungswege Vorrang haben.
# ---------------------------------------------------------------------------

innenausbau()


# ---------------------------------------------------------------------------
# 10. Beute und Reparaturmaterial
# ---------------------------------------------------------------------------

beute("maschine", "mechanik", 4)
beute("bruecke", "persoenlich", 3)
flickzeug(-0.5, -0.4, 29.0)


# ---------------------------------------------------------------------------
# 11. Planprüfung und Ausgabe
# ---------------------------------------------------------------------------

fertig()

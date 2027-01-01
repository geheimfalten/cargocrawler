"""Schreibt die Bauplaene der weiteren Schiffe nach data/schiffe und die Auftraege fuer ihre Einrichtung nach auftraege/.
Drei groessere Schiffe und drei Forschungsschiffe, alle nach denselben Regeln wie der Frachter: Gerippe, Raumkaesten, Netz."""
import json

M = json.load(open("data/masse.json", encoding="utf8"))
hoch = lambda n: M[n][1][1]


class Schiff:
    def __init__(s, id, titel, mitte, steg, form, spanten, felder, **k):
        s.id = id
        s.p = {"titel": titel, "mitte": mitte, "steg": steg, "feldmass": k.pop("feldmass", 4.2), "ebene": k.pop("ebene", 1.6), "form": form, "spanten": spanten, "felder": felder, "deck": k.pop("deck", []),
               "raeume": [], "tueren": [], "luken": [], "oeffnungen": [], "kaesten": [], "leitungen": [], "aussen": [], "technik": [], "module": [], "geraete": [], "nachtrag": [], "laengs": [], "glas": [], "streifen": []}
        s.p.update(k)
        s.namen = {}

    def raum(s, n, titel, x, y, sl, stil, wand=0.2):
        x = x if isinstance(x, tuple) else (-x, x)
        s.p["raeume"].append([n, titel, x[0], y[0], sl[0], x[1], y[1], sl[1], stil])
        s.p["kaesten"].append([x[0] - wand, y[0] - wand, sl[0] - wand, x[1] + wand, y[1] + wand, sl[1] + wand])
        s.namen[n] = (x, y, sl)

    def tuer(s, x, y, sl, kragen=True):
        """Durchgang entlang s von Innenwand zu Innenwand."""
        s.p["tueren"].append([x[0], y[0], sl[0], x[1], y[1], sl[1]])
        if kragen and sl[1] - sl[0] > 0.45:
            s.p["kaesten"].append([x[0] - 0.2, y[0] - 0.2, sl[0] + 0.2, x[1] + 0.2, y[1] + 0.2, sl[1] - 0.2])

    def offen(s, n, x, y, sl, seite, kragen=0.0):
        s.p["oeffnungen"].append([n, x[0], y[0], sl[0], x[1], y[1], sl[1], seite])

    def aussen(s, id, x, y, sl, rx=0, ry=0, rz=0):
        s.p["aussen"].append([id, x, y, sl, rx, ry, rz])

    def technik(s, id, x, y, sl, rx=0, ry=0, rz=0):
        s.p["technik"].append([id, x, y, sl, rx, ry, rz])

    def netz(s, quelle, quelle_id, hinten, pult_raum, pult_id, triebwerke, tw_id, hoehe, bahn, tank):
        """Einfaches Bordnetz: eine Stromquelle, je Raum ein Verteiler, ein Tank mit Ventil, ein Pult fuer die Triebwerke.
        hoehe: Zahl oder Stufen [(bis s, Hoehe), ...], damit der Strang ueber den Raeumen bleibt. Die Rohre zu den Geraeten plant plan_abzweige.py."""
        stufen = hoehe if isinstance(hoehe, list) else [(999.0, hoehe)]

        def strang(x, a, b):
            y = lambda q: next(h for bis, h in stufen if q <= bis)
            weg = [[x, y(a), a]]
            for (bis, h), (_, h2) in zip(stufen, stufen[1:]):
                if a < bis < b:
                    weg += [[x, h, bis], [x, h2, bis]]
            return weg + [[x, y(b), b]]
        g, l = s.p["geraete"], s.p["leitungen"]
        reihe = sorted(s.namen, key=lambda n: sum(s.namen[n][2]))
        ort = {n: sum(s.namen[n][2]) / 2 for n in reihe}
        x = bahn
        for m, dx, r in (("strom", 0.0, 0.06), ("daten", 0.22, 0.035), ("wasser", -0.24, 0.05)):
            for a, b in zip(reihe, reihe[1:]):
                if ort[b] - ort[a] > 0.4:
                    l.append([m, m[0] + "_" + a, m[0] + "_" + b, r, strang(x + dx, ort[a], ort[b])])
                else:
                    l.append([m, m[0] + "_" + a, m[0] + "_" + b, r, strang(x + dx, ort[a], ort[a] + 0.5)])
        g.append({"n": "quelle", "t": "Akkubank" if quelle_id == "f_akkubank" else "Reaktor", "ding": [quelle_id, quelle], "gibt": {"strom": "s_" + quelle}, **({"faecher": {"id": "batteriekern", "p": [[-0.8, 0.15, -0.05], [0, 0.15, -0.05], [0.8, 0.15, -0.05]], "voll": 2}} if quelle_id == "f_akkubank" else {})})
        for n in reihe:
            g.append({"n": "v_" + n, "t": "Verteiler", "ding": ["f_verteiler", n], "braucht": {"strom": "s_" + n}, "licht": [n]})
        tx, ty, ts = tank
        s.p["module"].append({"name": "tank", "id": "tank", "titel": "Treibstofftank", "kg": 38, "wert": 260, "p": [tx, ty, ts], "rot": [0, 0, 0], "ecken": [[0.05, 0.52, 0.6], [0.05, 0.52, -0.6], [0.05, -0.52, 0.6], [0.05, -0.52, -0.6]], "halter": "halterung", "info": "Speist die Triebwerke."})
        g.append({"n": "tank", "t": "Treibstofftank", "gibt": {"sprit": "t"}, "ist": "tank"})
        g.append({"n": "rechner", "t": "Bordrechner", "gibt": {"daten": "d_" + pult_raum}, "braucht": {"strom": "s_" + pult_raum}, "mit": ["v_" + pult_raum]})
        for k, (a, b, c) in enumerate(triebwerke, 1):
            l.append(["sprit", "t", "tw%d" % k, 0.06, [[tx, ty, ts - 0.9], [tx, ty, 0.55], [a, b, 0.55], [a, b, 0.1]]])
            g.append({"n": "triebwerk_%d" % k, "t": "Haupttriebwerk", "teil": [tw_id, a, b, c, 0, 0, 0], "braucht": {"sprit": "tw%d" % k, "daten": "d_" + hinten}, "aus": True})
        g.append({"n": "p_kanzel", "t": "Steuerpult", "ding": [pult_id, pult_raum], "pult": "schalter", "steuert": ["triebwerk_%d" % k for k in range(1, len(triebwerke) + 1)], "braucht": {"strom": "s_" + pult_raum, "daten": "d_" + pult_raum}})

    def fertig(s):
        json.dump(s.p, open(f"data/schiffe/{s.id}.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)


def tanker():
    """Tanker mit offenem Maschinenrahmen und vier Haupttriebwerken."""

    # Das Triebwerkssegment gliedert sich in einen geschlossenen
    # Schubabschluss, drei offene Wartungsfelder und den Anschlussring
    # des Tankgerippes. Die Raumkaesten behalten ihre eigenen Waende.
    s = Schiff(
        "tanker", "Tanker", 28.0, 0.4,
        [
            [0, 4.6, 4.4, 1.6, 0],
            [3, 5.4, 5, 1.8, 0],
            [52, 5.4, 5, 1.8, 0],
            [54.6, 4.4, 4, 1.5, -0.2],
            [56, 3.4, 3, 1.2, -0.4],
        ],
        [
            0.4, 1.65, 3, 4.25, 5.65, 7,
            9.35, 10.35, 11,
            16, 21, 26, 31, 36, 41, 45, 49, 52, 55.6,
        ],
        [
            0, 1.65, 3, 4.25, 5.65, 7, 9.35, 10.35, 11,
            41, 45, 49, 52, 54.6, 56,
        ],
        ebene=1.7,
        offen=[
            # Blick zwischen die Schubspanten.
            [1.65, 3, [0, 2, 4, 6]],

            # Freiliegendes Gerippe um den Maschinenraum.
            [3, 4.25, [0, 1, 2, 3, 4, 5, 6, 7]],
            [4.25, 5.65, [0, 1, 2, 4, 5, 6]],
            [5.65, 7, [0, 1, 2, 3, 4, 5, 6, 7]],

            # Die obere Abdeckung bleibt an der Heckluke stehen.
            [7, 9.35, [0, 2, 3, 4, 5, 6, 7]],
            [9.35, 10.35, [0, 1, 2, 3, 4, 5, 6, 7]],
            [10.35, 11, [0, 2, 4, 6]],

            # Unveraenderte offene Tanksektion.
            [11, 41, [0, 1, 2, 3, 4, 5, 6, 7]],
        ],
        deck=[45, 49, 52],
        bruch=[41.7, 54.2, 44, 51],
        zw=[[0.4, 11], [41, 55.2]],
    )

    s.raum("maschine", "Maschinenraum", 3.9, (-3.0, 3.0), (1.8, 10.0), "reaktor")
    s.raum("wohnen", "Wohnraum", 3.8, (0.7, 3.7), (42.0, 46.0), "crew")
    s.raum("bruecke", "Leitstand", 3.4, (0.7, 3.5), (47.0, 53.0), "schiff")
    s.raum("pumpen", "Pumpenraum", 3.8, (-3.7, -0.7), (42.0, 47.4), "laderaum")
    s.raum("lager", "Lager", 3.4, (-3.7, -0.7), (48.4, 52.6), "lager")

    s.tuer((-1.9, -0.4), (0.75, 2.65), (46.0, 47.0))
    s.tuer((-1.9, -0.4), (-3.65, -1.75), (47.4, 48.4))
    s.p["tueren"].append([2.3, -0.7, 43.2, 3.4, 0.7, 44.3])
    s.p["kaesten"].append([2.1, -0.5, 43.0, 3.6, 0.5, 44.5])

    s.offen("dachluke", (-2.9, -1.7), (3.7, 5.2), (43.4, 44.6), "oben")
    s.offen("heckluke", (-2.9, -1.7), (3.0, 5.2), (7.6, 8.8), "oben")
    s.offen("bugfenster", (-2.8, 2.8), (1.9, 3.2), (53.0, 53.5), "bug")

    s.p["glas"] = [[0, 52], [1, 52], [2, 52], [1, 54.6]]

    # Markierungen nur auf vorhandenen geschlossenen Feldern.
    s.p["streifen"] = (
        [[i, 0] for i in (0, 2, 3, 4, 6, 7)]
        + [[i, 4.25] for i in (3, 7)]
        + [[i, 41] for i in (0, 2, 3, 4, 6, 7)]
    )

    for z in (16, 26, 36):
        s.technik("tk_kugeltank", 0, 0, z)

    for z in range(13, 41, 4):
        s.aussen("tk_steg", 2.4, 5.55, z)

    s.aussen("tk_ladearm", 1.2, 5.8, 47.4)

    for x in (-1, 1):
        s.aussen("tk_kuppler", x * 5.5, 0, 26, 0, -90 * x, 0)

    s.aussen("dock_ring", 0, -0.4, 56.1)

    s.p["laengs"] = [
        [-2.0, 4.55], [2.0, 4.55],
        [-2.0, -4.55], [2.0, -4.55],
    ]

    # ---------------------------------------------------------------
    # Schubgeruest
    #
    # Die Platteneintraege sind geschlossene Koerper im vorhandenen
    # Planformat [x0, y0, s0, x1, y1, s1].
    #
    # Die inneren Auflager schliessen an den Maschinenraumkasten an.
    # Der Kasten reicht seitlich bis x = +/-4.10.
    # Die einzelnen Rahmenfelder bleiben vor den Ringspanten frei.
    # ---------------------------------------------------------------

    platten = s.p.setdefault("platten", [])

    def stahl(x0, y0, a, x1, y1, b):
        teil = [
            round(min(x0, x1), 4),
            round(min(y0, y1), 4),
            round(min(a, b), 4),
            round(max(x0, x1), 4),
            round(max(y0, y1), 4),
            round(max(a, b), 4),
        ]
        if any(teil[i + 3] <= teil[i] for i in range(3)):
            raise ValueError(f"Tanker: ungueltiges Stahlprofil {teil}")
        platten.append(teil)

    for seite in (-1, 1):
        innen = 4.10
        aussen = 4.85

        # Sichtfenster zwischen den Spanten, jeweils mit eigenem
        # Rahmen und zwei offenen Durchblicken.
        for nr, (a, b) in enumerate((
            (3.27, 3.98),
            (4.52, 5.38),
            (5.92, 6.73),
            (7.27, 9.08),
            (9.62, 10.00),
        )):
            mitte = (a + b) / 2
            fuss = 0.13 if nr != 3 else 0.18

            for lage in (-1, 1):
                y = lage * 2.16

                # Tief auskragende, verschweisste Auflager.
                stahl(
                    seite * innen, y - 0.115, a,
                    seite * aussen, y + 0.115, a + fuss,
                )
                stahl(
                    seite * innen, y - 0.115, b - fuss,
                    seite * aussen, y + 0.115, b,
                )

                # Laengsholm mit freiem Raum zur Maschinenwand.
                stahl(
                    seite * (aussen - 0.16), y - 0.085, a + fuss,
                    seite * aussen, y + 0.085, b - fuss,
                )

            # Stehender Zugverband zwischen den beiden Laengsholmen.
            # Die Stirnseiten enden an den Innenflaechen der Holme.
            stahl(
                seite * (aussen - 0.14), -2.075, mitte - 0.045,
                seite * aussen, 2.075, mitte + 0.045,
            )

            # Kurzer mittlerer Druckstempel zur Raumwand.
            stahl(
                seite * innen, -0.105, mitte - 0.045,
                seite * (aussen - 0.14), 0.105, mitte + 0.045,
            )

            if nr == 3:
                # Doppelte horizontale Wartungsriegel im breiten Feld.
                for lage in (-1, 1):
                    y = lage * 0.88

                    stahl(
                        seite * (aussen - 0.14), y - 0.055, a,
                        seite * aussen, y + 0.055, mitte - 0.045,
                    )
                    stahl(
                        seite * (aussen - 0.14), y - 0.055, mitte + 0.045,
                        seite * aussen, y + 0.055, b,
                    )

    # Zwei offene Maschinenbuegel auf der Oberseite.
    # Backbord bleibt die gesamte Umgebung der Heckluke frei.
    for a, b in ((3.28, 3.96), (5.93, 6.72)):
        for seite in (-1, 1):
            x = seite * 2.94

            for z0, z1 in ((a, a + 0.14), (b - 0.14, b)):
                stahl(x - 0.11, 3.20, z0, x + 0.11, 4.16, z1)

            stahl(x - 0.11, 4.16, a, x + 0.11, 4.32, b)

    # Die vier originalen Motoren und alle Netzanschluesse bleiben erhalten.
    s.netz(
        "maschine", "reaktor", "maschine", "bruecke",
        "f_bruecke_pult",
        [(x, y, -1.85) for x in (-1.7, 1.7) for y in (-1.7, 1.7)],
        "tk_triebwerk", 3.95, -1.2, (3.0, -3.75, 5.5),
    )

    for a, b in ((20.0, 22.0), (30.0, 32.0)):
        s.p["leitungen"].append([
            "sprit", "k%d" % a, "k%d" % b, 0.16,
            [[0, -1.6, a], [0, -1.6, b]],
        ])

    s.p["leitungen"].append([
        "sprit", "k40", "pumpe", 0.16,
        [[0, -1.6, 40.0], [0, -1.6, 41.6]],
    ])

    s.p["start"] = [0, 2.0, 44.0]
    s.fertig()
    return s


def traeger():
    """Containertraeger mit offenem Schubgeruest und vorgeschobener Sensorbruecke."""

    # Die hintere Rahmenfolge entspricht der des Tankers.
    # Der Containertraeger behaelt seinen schmaleren Querschnitt,
    # die beiden eigenen Haupttriebwerke und das lange Rueckgrat.
    s = Schiff(
        "traeger", "Containerträger", 32.0, 0.4,
        [
            [0, 4.4, 4.2, 1.6, 0],
            [3, 5.2, 4.8, 1.8, 0],
            [11, 5.2, 4.8, 1.8, 0],
            [11.6, 1.95, 1.95, 0.6, 0],
            [49.4, 1.95, 1.95, 0.6, 0],
            [50, 5.2, 4.8, 1.8, 0],
            [60, 5.2, 4.8, 1.8, 0],
            [62.8, 4, 3.7, 1.5, -0.3],
            [64, 3.1, 2.8, 1.2, -0.4],
        ],
        [
            0.4, 1.65, 3, 4.25, 5.65, 7, 9.35, 10.35, 11,
            11.6, 15.2, 18.5, 21.8, 25.1, 28.4, 31.7,
            35, 38.3, 41.6, 45.5, 49.4, 50, 53.5, 57, 60, 63.6,
        ],
        [
            0, 1.65, 3, 4.25, 5.65, 7, 9.35, 10.35, 11,
            11.6, 18.5, 25.1, 31.7, 38.3, 45.5,
            49.4, 50, 53.5, 57, 60, 62.8, 64,
        ],
        ebene=1.3,
        offen=[
            [1.65, 3, [0, 2, 4, 6]],
            [3, 4.25, [0, 1, 2, 3, 4, 5, 6, 7]],

            # Geschlossene Seitenfelder als Aufnahmen der Steuerduesen.
            [4.25, 5.65, [0, 1, 2, 4, 5, 6]],
            [5.65, 7, [0, 1, 2, 3, 4, 5, 6, 7]],
            [7, 9.35, [0, 1, 2, 3, 4, 5, 6, 7]],
            [9.35, 10.35, [0, 1, 2, 3, 4, 5, 6, 7]],
            [10.35, 11, [0, 2, 4, 6]],
        ],
        bruch=[50.5, 61.4, 52, 58.5],
        zw=[[0.4, 11], [50, 63.2]],
    )

    s.raum("maschine", "Maschinenraum", 3.8, (-2.9, 2.9), (1.8, 10.2), "reaktor")
    s.raum("gang", "Rückgrat", 0.95, (-0.95, 0.95), (11.2, 50.2), "gang", 0.15)
    s.raum("messe", "Messe", 3.8, (-1.1, 1.9), (51.2, 55.4), "crew")
    s.raum("bruecke", "Brücke", 3.6, (-1.1, 1.8), (56.4, 61.6), "schiff")
    s.raum("lager", "Vorräte", 3.4, (-3.7, -1.7), (51.2, 58.6), "lager")

    s.tuer((-0.75, 0.75), (-0.9, 0.9), (10.2, 11.2), False)
    s.tuer((-0.75, 0.75), (-0.9, 0.9), (50.2, 51.2), False)
    s.tuer((-0.75, 0.75), (-1.0, 0.95), (55.4, 56.4))
    s.p["tueren"].append([2.2, -1.7, 53.6, 3.3, -1.1, 54.7])

    s.offen("dachluke", (-2.6, -1.4), (1.9, 5.0), (51.5, 52.7), "oben")
    s.offen("bugfenster", (-2.8, 2.8), (0.2, 1.6), (61.6, 62.1), "bug")

    s.p["glas"] = [[0, 60], [1, 60], [2, 60], [1, 62.8]]
    s.p["streifen"] = (
        [[i, a] for a in (0, 57) for i in (0, 2, 3, 4, 6, 7)]
        + [[i, 4.25] for i in (3, 7)]
    )

    # Unveraenderte Frachtbelegung und Befestigungspunkte.
    farben = [
        "ct_container_rot", "ct_container_gelb",
        "ct_container_blau", "ct_container_kuehl",
    ]

    k = 0
    for r, z in enumerate((15.2, 21.8, 28.4, 35.0, 41.6)):
        for x, y in (
            (0, 1), (-1, 1), (-1, 0), (-1, -1),
            (0, -1), (1, -1), (1, 0), (1, 1),
        ):
            k += 1
            if (
                ((x, y) in ((1, 0), (1, 1)) and r in (1, 2, 3))
                or ((x, y) == (1, -1) and r == 2)
                or ((x, y) == (0, 1) and r == 3)
            ):
                continue

            s.aussen(
                farben[(k * 7 + r * 3) % 4 if (k + r) % 5 else 3],
                x * 3.6, y * 3.6, z,
            )

            if x == 0:
                s.aussen("ct_klammer", 0, y * 2.17, z, 0, 0, 0 if y > 0 else 180)
            elif y == 0:
                s.aussen("ct_klammer", x * 2.17, 0, z, 0, 0, -90 * x)

    s.aussen("ct_rangierkran", 0, 3.15, 47.2)

    for x in (-1, 1):
        s.aussen("ct_scheinwerfer", x * 2.6, 5.2, 58.4)
        s.aussen("ct_steuerduese", x * 5.6, 1.6, 5, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 5.6, 1.6, 58.6, 0, 0, -90 * x)

    s.aussen("j_antenne", -2.4, 5.0, 56)
    s.aussen("dock_ring", 0, -0.4, 64.1)

    platten = s.p.setdefault("platten", [])

    def stahl(x0, y0, a, x1, y1, b):
        teil = [
            round(min(x0, x1), 4),
            round(min(y0, y1), 4),
            round(min(a, b), 4),
            round(max(x0, x1), 4),
            round(max(y0, y1), 4),
            round(max(a, b), 4),
        ]
        if any(teil[i + 3] <= teil[i] for i in range(3)):
            raise ValueError(f"Containertraeger: ungueltiges Stahlprofil {teil}")
        platten.append(teil)

    # ---------------------------------------------------------------
    # Schubgeruest in derselben Bauweise wie beim Tanker.
    # Der Maschinenraumkasten endet hier bei x = +/-4.00.
    # ---------------------------------------------------------------

    for seite in (-1, 1):
        innen = 4.00
        aussen = 4.65

        for nr, (a, b) in enumerate((
            (3.27, 3.98),
            (4.52, 5.38),
            (5.92, 6.73),
            (7.27, 9.08),
            (9.62, 10.08),
        )):
            mitte = (a + b) / 2
            fuss = 0.13 if nr != 3 else 0.18

            for lage in (-1, 1):
                y = lage * 2.16

                stahl(
                    seite * innen, y - 0.115, a,
                    seite * aussen, y + 0.115, a + fuss,
                )
                stahl(
                    seite * innen, y - 0.115, b - fuss,
                    seite * aussen, y + 0.115, b,
                )

                stahl(
                    seite * (aussen - 0.16), y - 0.085, a + fuss,
                    seite * aussen, y + 0.085, b - fuss,
                )

            stahl(
                seite * (aussen - 0.14), -2.075, mitte - 0.045,
                seite * aussen, 2.075, mitte + 0.045,
            )

            stahl(
                seite * innen, -0.105, mitte - 0.045,
                seite * (aussen - 0.14), 0.105, mitte + 0.045,
            )

            if nr == 3:
                for lage in (-1, 1):
                    y = lage * 0.88

                    stahl(
                        seite * (aussen - 0.14), y - 0.055, a,
                        seite * aussen, y + 0.055, mitte - 0.045,
                    )
                    stahl(
                        seite * (aussen - 0.14), y - 0.055, mitte + 0.045,
                        seite * aussen, y + 0.055, b,
                    )

    # Ueber dem Maschinenraum stehen drei offene Wartungsrahmen.
    # Die zentrale Leitungsbahn bei x = 0.3 bleibt frei.
    for a, b in ((3.28, 3.96), (5.93, 6.72), (7.28, 9.07)):
        for seite in (-1, 1):
            x = seite * 2.80

            for z0, z1 in ((a, a + 0.14), (b - 0.14, b)):
                stahl(x - 0.11, 3.10, z0, x + 0.11, 4.02, z1)

            stahl(x - 0.11, 4.02, a, x + 0.11, 4.18, b)

    # ---------------------------------------------------------------
    # Brueckenaufbau
    #
    # Zwei getrennte, nach vorn auskragende Antennentraeger.
    # Das Dach ist bis s = 60 waagerecht bei y = 4.8.
    # Hinter der Bugverglasung bleiben beide Traeger frei sichtbar.
    # Der Andockring und die Frontscheiben liegen unter den Auslegern.
    # ---------------------------------------------------------------

    dach = 4.80

    for seite in (-1, 1):
        x = seite * 1.16

        # Breite Fussplatten auf den geschlossenen Dachfeldern.
        for a, b in ((57.32, 57.96), (59.22, 59.80)):
            stahl(x - 0.34, dach, a, x + 0.34, 4.94, b)
            stahl(x - 0.20, 4.94, a + 0.07, x + 0.20, 5.15, b - 0.07)

        # Hauptausleger mit abgestuftem Querschnitt.
        stahl(x - 0.145, 5.15, 57.40, x + 0.145, 5.37, 61.30)
        stahl(x - 0.115, 5.17, 61.30, x + 0.115, 5.35, 63.05)

        # Die beiden Messlanzen besitzen unterschiedliche Reichweiten.
        ende = 65.85 if seite < 0 else 65.25

        stahl(x - 0.078, 5.19, 63.05, x + 0.078, 5.33, ende - 0.36)
        stahl(x - 0.105, 5.17, ende - 0.36, x + 0.105, 5.35, ende - 0.17)
        stahl(x - 0.045, 5.215, ende - 0.17, x + 0.045, 5.305, ende)

        # Kurze senkrechte Empfangsstaebe mit abgestuften Sockeln.
        for nr, sl in enumerate((60.25, 61.72)):
            h = 0.46 if nr == 0 else 0.28
            basis = 5.37 if nr == 0 else 5.35

            stahl(
                x - 0.087, basis, sl - 0.105,
                x + 0.087, basis + 0.095, sl + 0.105,
            )
            stahl(
                x - 0.028, basis + 0.095, sl - 0.028,
                x + 0.028, basis + 0.095 + h, sl + 0.028,
            )

        # Unterseitige Sensorkassette am freien Ausleger.
        stahl(x - 0.21, 4.97, 60.55, x + 0.21, 5.15, 61.14)
        stahl(x - 0.155, 4.91, 60.62, x + 0.155, 4.97, 61.07)

    # Die Brueckentraeger werden durch zwei schmale Querholme verbunden.
    # Die Enden liegen buendig zwischen den Laengstraegern.
    for sl in (58.16, 59.96):
        stahl(-1.015, 5.19, sl - 0.074, 1.015, 5.33, sl + 0.074)

    # Niedriger Elektronikaufbau zwischen den beiden Fundamentreihen.
    # Zwei getrennte Wartungsdeckel mit erhoehten Rahmen und tief
    # liegenden, einzeln schneidbaren Kuehlrippen.
    stahl(-0.74, dach, 58.37, 0.74, 4.96, 59.58)

    for seite in (-1, 1):
        x = seite * 0.365

        stahl(x - 0.32, 4.96, 58.43, x + 0.32, 5.065, 59.52)

        # Seitliche Rahmenwangen.
        for rand in (-1, 1):
            xx = x + rand * 0.283
            stahl(xx - 0.027, 5.065, 58.47, xx + 0.027, 5.165, 59.48)

        # Stirnriegel zwischen den Wangen.
        for a, b in ((58.47, 58.53), (59.42, 59.48)):
            stahl(x - 0.256, 5.065, a, x + 0.256, 5.165, b)

        # Kuehllamellen innerhalb der Vertiefung.
        for j in range(6):
            sl = 58.61 + j * 0.145
            stahl(x - 0.205, 5.065, sl, x + 0.205, 5.115, sl + 0.045)

    # Zwei seitliche, flache Wartungskaesten am hinteren Brueckendach.
    # Die vorhandene Antenne steht weiterhin auf Backbord bei s = 56.
    for seite in (-1, 1):
        x = seite * 0.76

        stahl(x - 0.52, dach, 54.03, x + 0.52, 4.94, 55.42)
        stahl(x - 0.44, 4.94, 54.12, x + 0.44, 5.18, 55.33)

        for j in range(4):
            sl = 54.23 + j * 0.28
            stahl(x - 0.36, 5.18, sl, x + 0.36, 5.245, sl + 0.095)

    # Kontrolle der explizit hinzugefuegten Stahlteile.
    # Reiner Flaechenkontakt ist erlaubt.
    for i, a in enumerate(platten):
        for b in platten[:i]:
            if all(
                min(a[j + 3], b[j + 3]) - max(a[j], b[j]) > 1e-6
                for j in range(3)
            ):
                raise ValueError(
                    f"Containertraeger: Stahlteile schneiden sich: {a} / {b}"
                )

    s.netz(
        "maschine", "reaktor", "maschine", "bruecke",
        "f_bruecke_pult",
        [(x, 0, -2.05) for x in (-2.0, 2.0)],
        "ct_triebwerk",
        [(10.7, 3.45), (50.7, 1.3), (999.0, 3.45)],
        0.3, (3.0, -3.65, 5.5),
    )

    s.p["start"] = [0, 0.2, 53.0]
    s.fertig()
    return s


def bergung():
    s = Schiff("bergung", "Bergungsschiff", 20.0, 0.4, [[0, 6.2, 3.8, 1.4, 0], [3, 7, 4.4, 1.6, 0], [34, 7, 4.4, 1.6, 0], [38, 5.2, 3.4, 1.5, -0.4], [40, 3.8, 2.5, 1.1, -0.6]],
               [0.4, 3, 7, 11.5, 15.5, 19.5, 23.5, 27.8, 31, 34, 37.8], [0, 3, 7, 11.5, 15.5, 19.5, 23.5, 27.8, 31, 34, 38, 40], ebene=1.8, offen=[[11.5, 27.8, [0, 1, 2]]], spant_ohne=[[15.5, [0, 3]], [19.5, [0, 3]], [23.5, [0, 3]]], deck=[31, 34], bruch=[4.0, 36.8, 5.5, 32], zw=[[0.4, 11.4], [27.9, 39.2]])
    s.raum("maschine", "Maschinenraum", 5.2, (-2.7, 2.7), (1.8, 10.6), "reaktor")
    s.raum("gang", "Gang unter der Bucht", 1.0, (-3.3, -1.4), (11.4, 27.9), "gang", 0.15)
    s.raum("werkstatt", "Schmelze und Werkstatt", 5.2, (-3.3, -0.4), (28.7, 34.4), "laderaum")
    s.raum("bruecke", "Brücke mit Blick in die Bucht", 5.0, (0.5, 3.3), (28.5, 33.8), "schiff")
    s.raum("kojen", "Kojen", 3.4, (-2.7, 2.7), (35.2, 37.6), "kabine")
    s.tuer((-0.75, 0.75), (-2.7, -1.45), (10.6, 11.4), False)
    s.tuer((-0.75, 0.75), (-2.7, -1.45), (27.9, 28.7), False)
    s.tuer((-0.75, 0.75), (-2.95, -1.05), (34.4, 35.2))
    s.p["tueren"].append([3.4, -0.4, 31.8, 4.5, 0.5, 32.9])
    s.offen("buchtfenster", (-3.6, 3.6), (1.2, 2.9), (27.9, 28.5), "heck")
    s.offen("bugfenster", (-3.2, 3.2), (1.6, 3.0), (33.8, 34.3), "bug")
    s.offen("schleuse", (-7.3, -5.2), (-2.8, -0.8), (29.4, 30.6), "backbord")
    s.p["glas"] = [[0, 34], [1, 34], [2, 34], [1, 38]]
    s.p["streifen"] = [[i, a] for a in (0, 31) for i in (0, 2, 3, 4, 6, 7)]
    s.technik("bs_wrackstueck", -0.6, 0.9, 17.6, 0, 20, 8)
    s.technik("bs_greifklaue", -0.8, 4.0, 22.0, 0, 15, 0)
    s.aussen("bs_schneidportal", 0, 1.35, 24.9)
    s.aussen("bs_kranarm", -5.4, 5.0, 14.8)
    s.aussen("bs_kranarm", 5.4, 5.0, 8.2)
    s.aussen("bs_seilwinde", -2.0, 5.2, 8.6)
    for x in (-5.6, 5.6):
        s.aussen("bs_flutlicht", x, 5.3, 28.6, 0, 180, 0)
    s.aussen("dock_ring", 0, -0.6, 40.1)
    s.p["platten"] = [[-6.2, -1.15, 11.7, 6.2, -1.0, 27.6]]
    s.p["laengs"] = [[-2.4, -3.95], [2.4, -3.95]]
    s.netz("maschine", "reaktor", "maschine", "bruecke", "f_bruecke_pult", [(x, 0, -1.65) for x in (-3.6, 0, 3.6)], "bs_triebwerk", -3.6, 1.7, (3.6, -3.3, 5.5))
    s.p["start"] = [0, 1.8, 31.0]
    s.fertig()
    return s


def klein(s, raeume, breite, y, tuer, luke, fenster, tw, twid, hoehe, bahn, tank, quelle="f_akkubank"):
    for q in raeume:
        s.raum(*q)
    for a, b in zip(raeume, raeume[1:]):
        s.tuer(tuer[0], tuer[1], (a[4][1], b[4][0]))
    s.offen(*luke)
    s.offen(*fenster)
    s.netz(raeume[0][0], quelle, raeume[0][0], raeume[-1][0], "s_steuerpult", tw, twid, hoehe, bahn, tank)


def vermesser():
    s = Schiff("vermesser", "Vermessungsboot", 9.0, 0.22, [[0, 2.3, 2.1, 0.8, 0], [2, 2.8, 2.5, 0.9, 0], [13, 2.8, 2.5, 0.9, 0], [16.4, 2.0, 1.8, 0.75, -0.15], [18, 1.2, 1.1, 0.4, -0.25]],
               [0.35, 2, 4.75, 7.2, 10.0, 13, 16.2], [0, 2, 4.75, 7.2, 10.0, 13, 16.4, 18], feldmass=3.2, ebene=0.9, bruch=[1.0, 13.7, 2.5, 12])
    y = (-1.6, 1.4)
    klein(s, [("technik", "Technik", 1.9, y, (1.2, 4.5), "schacht"), ("kabine", "Kabine", 1.9, y, (5.0, 9.7), "kabine"), ("kanzel", "Messkanzel", 1.7, (-1.5, 1.3), (10.3, 14.4), "schiff")], 0, y, ((-0.9, 0.2), (-1.45, 0.4)),
          ("luke", (-3.0, -1.9), (-1.4, 0.5), (5.3, 6.4), "backbord"), ("bugfenster", (-1.4, 1.4), (-0.1, 1.1), (14.4, 14.8), "bug"), [(-1.1, 0, -1.05), (1.1, 0, -1.05)], "vm_triebwerk", 1.85, -0.5, (1.3, -0.95, 2.4))
    s.p["glas"] = [[0, 13], [1, 13], [2, 13], [1, 16.4]]
    s.p["streifen"] = [[i, a] for a in (0, 10.0) for i in (0, 2, 3, 4, 6, 7)]
    s.aussen("vm_parabol", 0, 5.0, 7.0, 35, 0, 0)
    s.technik("c_strebe", 0, 3.0, 7.6)
    s.aussen("vm_ausleger", 0.0, -1.2, 20.6)
    s.aussen("vm_lidar", 0, 3.05, 11.6)
    s.aussen("vm_solarfluegel", 5.3, -2.7, 3.2, 0, 0, -24)
    s.aussen("vm_solarfluegel", -5.3, -2.7, 3.2, 0, 180, -24)
    s.p["start"] = [0, 0, 7.4]
    s.fertig()
    return s


def geologe():
    s = Schiff("geologe", "Geologieschiff", 12.0, 0.25, [[0, 2.9, 2.7, 1.0, 0], [2.5, 3.6, 3.2, 1.1, 0], [18, 3.6, 3.2, 1.1, 0], [22, 2.6, 2.3, 0.95, -0.2], [24, 1.6, 1.4, 0.6, -0.35]],
               [0.35, 2.5, 5.4, 8.4, 11.4, 14.7, 18, 21.8], [0, 2.5, 5.4, 8.4, 11.4, 14.7, 18, 22, 24], feldmass=3.4, ebene=1.5, bruch=[1.4, 19.2, 3, 17])
    y = (-1.9, 1.7)
    klein(s, [("technik", "Technik", 2.6, y, (1.3, 4.7), "schacht"), ("bohrraum", "Bohrraum", 2.6, (-2.2, 2.1), (5.8, 11.0), "laderaum"), ("labor", "Gesteinslabor", 2.6, y, (11.8, 16.4), "gang"), ("kanzel", "Kanzel", 2.3, (-1.7, 1.5), (17.2, 20.6), "schiff")], 0, y, ((-1.3, -0.1), (-1.65, 0.3)),
          ("luke", (-3.8, -2.6), (-1.6, 0.4), (6.4, 7.6), "backbord"), ("bugfenster", (-1.8, 1.8), (-0.1, 1.3), (20.6, 21.0), "bug"), [(-1.5, 0, -1.25), (1.5, 0, -1.25)], "ge_triebwerk", 2.45, -0.6, (1.6, -1.25, 2.6))
    s.offen("bohrloch", (0.3, 2.3), (-3.4, -2.2), (8.2, 10.2), "unten")
    s.p["glas"] = [[0, 18], [1, 18], [2, 18], [1, 22]]
    s.p["streifen"] = [[i, a] for a in (0, 14.7) for i in (0, 2, 3, 4, 6, 7)]
    s.aussen("ge_bohrturm", 1.3, -2.35, 9.2)
    for x in (-3.0, 3.0):
        for z in (4.2, 15.6):
            s.aussen("ge_landekralle", x, -4.2, z)
    s.aussen("ge_rover", -1.35, 3.97, 6.6)
    s.aussen("f_mast", -1.3, 6.65, 13.4)
    for x in (-0.8, 0.8):
        s.aussen("ct_scheinwerfer", x, 1.6, 23.2)
    s.p["start"] = [-0.7, 0, 12.6]
    s.fertig()
    return s


def labor():
    s = Schiff("labor", "Laborschiff", 15.0, 0.25, [[0, 2.9, 2.7, 1.0, 0], [2.5, 3.6, 3.2, 1.2, 0], [24, 3.6, 3.2, 1.2, 0], [28, 2.6, 2.3, 0.95, -0.2], [30, 1.7, 1.5, 0.6, -0.35]],
               [0.35, 2.5, 5.4, 10.0, 13.4, 16.8, 20.6, 24, 27.8], [0, 2.5, 5.4, 10.0, 13.4, 16.8, 20.6, 24, 28, 30], feldmass=3.6, ebene=1.3, bruch=[1.4, 25.2, 3, 23])
    y = (-1.9, 1.7)
    klein(s, [("technik", "Technik", 2.6, y, (1.3, 4.7), "schacht"), ("kryo", "Kühllager", 2.6, y, (5.8, 9.6), "gang"), ("labor", "Labor", 2.6, y, (10.4, 16.4), "gang"), ("garten", "Gewächshaus", 2.6, y, (17.2, 22.0), "crew"), ("kanzel", "Kanzel", 2.3, (-1.7, 1.5), (22.8, 26.6), "schiff")], 0, y, ((-1.3, -0.1), (-1.65, 0.3)),
          ("luke", (-3.8, -2.6), (-1.6, 0.4), (10.8, 12.0), "backbord"), ("bugfenster", (-1.8, 1.8), (-0.1, 1.3), (26.6, 27.0), "bug"), [(-1.4, -0.9, -1.15), (1.4, -0.9, -1.15), (0, 1.2, -1.15)], "lb_triebwerk", 2.45, -0.6, (1.6, -1.25, 2.6))
    s.p["glas"] = [[0, 24], [1, 24], [2, 24], [1, 28]]
    s.p["streifen"] = [[i, a] for a in (0, 20.6) for i in (0, 2, 3, 4, 6, 7)]
    s.aussen("lb_antennenring", 0, 0, 8.2)
    s.aussen("lb_gewaechskuppel", 0, 4.5, 19.6)
    s.aussen("lb_teleskop", -0.9, 4.4, 13.4)
    s.aussen("c_antennenreihe", -1.0, 4.0, 24.6, 0, 90, 0)
    s.p["start"] = [-0.7, 0, 13.0]
    s.fertig()
    return s


KATALOG = {
    "alle": "f_verteiler f_anzeige f_notlampe f_deckenlampe g_feuerloescher spind griffstange lueftung",
    "maschine": "reaktor f_waermetauscher f_pumpe m_pumpe m_rohrwand m_werkzeugwand werkbank regal kistenregal f_reaktorpult f_wasseraufbereiter schaltkasten f_akkubank",
    "wohnen": "g_kuechenzeile g_kuehlschrank g_rundtisch g_drehhocker o_sofa k_bett k_hochbett k_schrank k_schreibtisch o_waschplatz o_toilette o_dusche k_plakat o_vorratsregal ofen k_kugelsessel tisch stuhl kombuese koje",
    "bruecke": "f_bruecke_pult s_steuerpult s_pilotensitz f_kommandosessel f_kartentisch g_funkgestell g_leitplatz g_leitstuhl f_rechner konsole bordcomputer s_seitenpult g_kartenwand",
    "lager": "o_vorratsregal kistenregal regal j_frachtkiste s_staunetz l_winde g_wassertank frachtcontainer",
}


def auftrag(s, was, extra, hinweis):
    k = KATALOG
    ids = " ".join([k["alle"], k["maschine"], k["wohnen"], k["bruecke"], k["lager"], extra]).split()
    zeilen = "\n".join("%-9s x %.2f bis %.2f, y %.2f bis %.2f, s %.2f bis %.2f  (%s)" % (r[0], r[2], r[5], r[3], r[6], r[4], r[7], r[1]) for r in s.p["raeume"])
    frei = "\n".join("x %.2f bis %.2f, y %.2f bis %.2f, s %.2f bis %.2f" % (a, d, b, e, c, f) for a, b, c, d, e, f in [t[:6] for t in s.p["tueren"]] + [o[1:7] for o in s.p["oeffnungen"]])
    modelle = ", ".join("%s %sx%sx%s" % (n, *[round(v, 2) for v in M[n][1]]) for n in dict.fromkeys(ids) if n in M)
    open(f"auftraege/einrichtung_{s.id}.txt", "w", encoding="utf8", newline="\n").write(f'''Du richtest ein gebrauchtes Raumschiff für ein Bergungsspiel in Schwerelosigkeit vollständig ein: {was} Sieh dir zuerst an (nur lesen): docs/bilder/bruchzeichnung.jpg, dazu .tmp/fotos/mood_leitstand.jpg und .tmp/fotos/mood_labor.jpg. Schreibe keine Dateien. Deine Antwort ist genau ein ```json-Block, sonst nichts.

Der JSON-Block ist eine Liste von Objekten {{"id": Modell, "r": Raum, "p": [x, y, s], "w": Drehung}}. x: Steuerbord positiv, y: oben, s: Meter vom Heck nach vorn. p ist die Mitte des Modells. w (Grad): 0 = Rückseite zur Heckwand (kleines s), Vorderseite zum Bug; 180 = Rückseite zur Bugwand; -90 = Rückseite zur Backbordwand (kleines x); 90 = Rückseite zur Steuerbordwand. Bei w 0 und 180 liegt die Breite entlang x und die Tiefe entlang s, bei -90 und 90 umgekehrt.

Räume (Innenmaße):
{zeilen}

Diese Öffnungen stoßen an die Räume. Davor bleibt jeweils 1.0 m frei, und zwischen den Türen eines Raums ein Flugweg von mindestens 1.2 m Breite:
{frei}

Modelle mit Breite x Höhe x Tiefe in m (nur diese verwenden):
{modelle}

Pflicht: in JEDEM Raum genau ein f_verteiler (an einer Wand) und 1 bis 3 f_deckenlampe (Mitte 0.08 unter der Decke; in schmalen Gängen w 90). {hinweis}
Regeln: Möbel stehen mit der Unterseite auf dem Boden (Mitte y = Boden + halbe Höhe) und mit der Rückseite höchstens 0.03 m vor ihrer Wand, außer Tischen, Hockern und Sitzen. Wandteile (f_verteiler, f_anzeige, f_notlampe, g_feuerloescher, lueftung, k_plakat, m_werkzeugwand, schaltkasten, g_kartenwand, griffstange, s_staunetz) hängen 1.1 bis 2.0 m über dem Boden. Nichts ist höher als sein Raum, nichts überlappt sich, nichts ragt hinaus. Die Zeichnung schneidet das Schiff bei x = {s.p["ebene"]} auf, gesehen wird es von Steuerbord vorn: Die interessantesten Stücke gehören deshalb nach Backbord und an die Heckwand. Je großem Raum 8 bis 16 Teile, je kleinem 5 bis 9, Gänge 2 bis 5. Rechne jede Position und jeden Abstand nach, bevor du antwortest.
''')


if __name__ == "__main__":
    a = [tanker(), traeger(), bergung(), vermesser(), geologe(), labor()]
    auftrag(a[0], "einen Tanker mit drei Kugeltanks.", "tk_pumpstand tk_steuerstand tk_schlauchtrommel", "In maschine genau ein reaktor (steht frei bei x 0.6, y 0, s 6) und ein f_reaktorpult. In bruecke genau ein f_bruecke_pult (w 0, Bedienseite zum Heck, etwa 0.6 m vor der Bugwand) mit zwei s_pilotensitz (w 0) dahinter und ein tk_steuerstand. In pumpen zwei tk_pumpstand und eine tk_schlauchtrommel.")
    auftrag(a[1], "einen Containerträger, der seine Fracht außen am Rückgrat trägt.", "ct_ladeplan", "In maschine genau ein reaktor (steht frei bei x 0.6, y 0, s 6) und ein f_reaktorpult. In bruecke genau ein f_bruecke_pult (w 0, etwa 0.6 m vor der Bugwand) mit zwei s_pilotensitz (w 0) dahinter und ein ct_ladeplan an der Heckwand. Der Raum gang ist nur 1.9 m breit: dort nur f_verteiler, Lampen, griffstange, g_feuerloescher.")
    auftrag(a[2], "ein Bergungsschiff, das in einer offenen Bucht Wrackteile zerlegt.", "bs_schmelzofen bs_seilwinde", "In maschine genau ein reaktor (steht frei bei x 0.6, y 0, s 6) und ein f_reaktorpult. In bruecke genau ein f_bruecke_pult (w 0, etwa 0.6 m vor der Bugwand) mit zwei s_pilotensitz (w 0) dahinter und an der Heckwand ein s_armsteuerung (0.65x1.2x0.5) mit Blick in die Bucht. In werkstatt ein bs_schmelzofen und eine bs_seilwinde. Der Raum gang ist nur 2 m breit: dort nur f_verteiler, Lampen, griffstange.")
    auftrag(a[3], "ein kleines Vermessungsboot für zwei Leute, ein Forschungsschiff.", "vm_messtisch vm_schlafnische vm_kartenschrank navcomputer", "In technik genau eine f_akkubank. In kanzel genau ein s_steuerpult (w 0, etwa 0.4 m vor der Bugwand) mit einem s_pilotensitz (w 0) dahinter, dazu vm_messtisch. In kabine die vm_schlafnische. Die Räume sind klein: Wähle wenige, passende Stücke.")
    auftrag(a[4], "ein Geologieschiff, das Asteroiden anbohrt, ein Forschungsschiff.", "ge_probenkarussell ge_zentrifuge ge_mikroskoptisch ge_kernlager", "In technik genau eine f_akkubank. In bohrraum steht schon ein Bohrturm bei x 0.1 bis 2.5, s 8.0 bis 10.4, dieser Bereich bleibt leer; dort dazu ge_kernlager an der Heckwand. In labor ge_mikroskoptisch, ge_zentrifuge, f_rechner. In kanzel genau ein s_steuerpult (w 0, etwa 0.4 m vor der Bugwand) mit einem s_pilotensitz (w 0) dahinter.")
    auftrag(a[5], "ein Laborschiff mit Gewächshaus und Kühllager, ein Forschungsschiff.", "lb_handschuhkasten lb_abzug lb_kryolager lb_labortisch f_pflanzregal f_luftaufbereiter", "In technik genau eine f_akkubank. In kryo zwei lb_kryolager. In labor lb_labortisch, lb_abzug, lb_handschuhkasten, f_rechner. In garten zwei oder drei f_pflanzregal und eine Sitzgelegenheit. In kanzel genau ein s_steuerpult (w 0, etwa 0.4 m vor der Bugwand) mit einem s_pilotensitz (w 0) dahinter.")
    for s in a:
        print(s.id, len(s.p["raeume"]), "Raeume", len(s.p["aussen"]), "Anbauten")

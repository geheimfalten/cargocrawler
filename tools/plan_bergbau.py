"""Bergbauflotte: ein Grubenschiff mit allen neuen Bordgeraeten und fuenf weitere Ruempfe, nach denselben Regeln wie plan_risse.py.
Schreibt data/schiffe/bb_*.json samt Einrichtung. Entwurf fuer die Risszeichnungen (tools/zeichnung.gd blatt3 und blatt4), noch kein Ort im Spiel.
  python tools/plan_bergbau.py"""
import json
import math
import sys

sys.path.insert(0, "tools")
from plan_risse import M, Schiff


class Bau(Schiff):
    """Schiff mit Einrichtung: stellt Modelle an Waende, auf den Boden oder unter die Decke."""

    def __init__(s, *a, **k):
        super().__init__(*a, **k)
        s.dinge = []
        s.p["marken"] = []

    def an(s, r, id, wand, laengs, h=None, luft=0.02):
        """Mit dem Ruecken an die Wand. laengs: x an Heck und Bug, s an den Bordwaenden. h: Hoehe der Mitte, ohne: auf dem Boden."""
        (x0, x1), (y0, _), (s0, s1) = s.box(r)
        c, d = M[id]
        y = y0 + d[1] / 2 - c[1] if h is None else h
        t = d[2] / 2 + luft
        p, w = {"heck": ([laengs, y, s0 + t], 0), "bug": ([laengs, y, s1 - t], 180), "back": ([x0 + t, y, laengs], -90), "steuer": ([x1 - t, y, laengs], 90)}[wand]
        s.dinge.append({"id": id, "r": r, "p": [round(v, 3) for v in p], "w": w})

    def steh(s, r, id, x, sl, w=0, h0=0.0):
        c, d = M[id]
        s.dinge.append({"id": id, "r": r, "p": [x, round(s.box(r)[1][0] + d[1] / 2 - c[1] + h0, 3), sl], "w": w})

    def decke(s, r, id, x, sl, w=0):
        c, d = M[id]
        s.dinge.append({"id": id, "r": r, "p": [x, round(s.box(r)[1][1] - d[1] / 2 - c[1] - 0.01, 3), sl], "w": w})

    def frei(s, r, id, x, y, sl, w=0):
        s.dinge.append({"id": id, "r": r, "p": [x, y, sl], "w": w})

    def box(s, r):
        x, y, sl = s.namen[r]
        return (x if isinstance(x, tuple) else (-x, x)), y, sl

    def grund(s, lampen=None):
        """In jedem Raum ein Verteiler und Deckenlampen."""
        for r in s.namen:
            (x0, x1), (y0, y1), (s0, s1) = s.box(r)
            s.an(r, "f_verteiler", "bug", x1 - 0.7, y0 + 1.5)
            n = max(1, round((s1 - s0) / 5))
            for k in range(n):
                s.decke(r, "f_deckenlampe", min(0.0, (x0 + x1) / 2), round(s0 + (k + 0.5) * (s1 - s0) / n, 2))

    def fluegel(s, x, y, sl, seite=1):
        """Klappradiator auf dem Dach, vier Lamellen im Zickzack ausgeklappt (wie Bordgeraete._lamelle)."""
        s.aussen("nm_klappradiator", x, y, sl)
        for k in range(4):
            w = math.radians(110 if k % 2 else 70)
            h = 0.27 + (k + 0.5) * 1.05
            s.aussen("nm_radiatorlamelle", x, round(y + h - 0.54 * math.sin(w), 3), round(sl - 0.54 * math.cos(w), 3), 110 if k % 2 else 70, 0, 0)

    def radar(s, x, y, sl, w=30):
        s.aussen("nm_radar", x, y, sl)
        s.aussen("nm_radarbalken", x, y + 0.7, sl, 0, w, 0)

    def glas(s, *q):
        s.p["glas"] = [list(e) for e in q]

    def streifen(s, *ab):
        s.p["streifen"] = [[i, a] for a in ab for i in (0, 2, 3, 4, 6, 7)]

    def fertig(s):
        s.p["entwurf"] = True
        for id, p in [(q["id"], q["p"]) for q in s.dinge] + [(q[0], q[1:4]) for q in s.p["aussen"] + s.p["technik"]]:
            if id.startswith("nm_"):   # Nummern fuer das Blatt
                c = M[id][0]
                s.p["marken"].append([id, p[0], round(p[1] + c[1], 3), p[2]])
        super().fertig()
        json.dump(s.dinge, open(f"data/schiffe/{s.id}_dinge.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)


def grubenschiff():
    s = Bau("bb_grube", "Grubenschiff", 31.0, 0.4,
            [[0, 5.6, 4.6, 1.6, 0], [3, 6.6, 5.2, 1.8, 0], [54, 6.6, 5.2, 1.8, 0], [58.6, 5.2, 4.2, 1.7, -0.3], [61, 3.9, 3.2, 1.3, -0.6]],
            [0.4, 3, 7, 11.4, 15.4, 19.4, 23.4, 27.6, 31, 34.4, 38, 42, 46, 50, 54, 58.4], [0, 3, 7, 11.4, 15.4, 19.4, 23.4, 27.6, 38, 42, 46, 50, 54, 58.6, 61],
            ebene=-0.3, offen=[[27.6, 38, [0, 1, 2, 3, 4, 5, 6, 7]]], deck=[7, 42, 46, 50, 54], bruch=[1.4, 58.6, 3.2, 56.6], zw=[[0.4, 27.6], [38, 60.2]])
    s.raum("maschine", "Maschinenraum", 4.8, (-4.0, -0.3), (2.0, 10.6), "reaktor")
    s.raum("strom", "Schaltraum", 4.8, (0.7, 3.8), (2.0, 10.6), "gang")
    s.raum("halle", "Aufbereitung", 5.2, (-4.0, 3.8), (11.8, 27.0), "laderaum")
    s.raum("werkstatt", "Werkstatt", 4.8, (-4.0, -0.3), (38.8, 47.0), "lager")
    s.raum("lager", "Sprenglager", 4.4, (-4.0, -0.3), (48.0, 54.6), "gang")
    s.raum("luft", "Luft und Löschen", 4.8, (0.7, 3.8), (38.8, 45.2), "schiff")
    s.raum("messe", "Messe", 4.8, (0.7, 3.8), (46.0, 50.8), "crew")
    s.raum("bruecke", "Leitstand", 4.4, (0.7, 3.6), (51.6, 57.2), "schiff")
    s.tuer((-0.75, 0.75), (-3.95, -2.0), (10.6, 11.8))
    s.tuer((-0.75, 0.75), (0.75, 2.7), (10.6, 11.8))
    s.tuer((2.2, 3.7), (-3.95, -2.0), (47.0, 48.0))
    s.tuer((2.2, 3.7), (0.75, 2.7), (45.2, 46.0))
    s.tuer((2.2, 3.7), (0.75, 2.7), (50.8, 51.6))
    s.p["tueren"].append([3.0, -0.3, 40.2, 4.2, 0.7, 41.4])
    s.offen("bugfenster", (-3.2, 3.2), (1.4, 3.1), (57.2, 57.7), "bug")
    s.glas([0, 54], [1, 54], [2, 54], [1, 58.6])
    s.streifen(0, 23.4, 50)
    # Schaltraum: alles, was den Strom regelt. Die Bordwand im Hintergrund sieht man im Riss am besten.
    s.steh("strom", "nm_zerfallsbatterie", -1.6, 3.4, -90)
    s.an("strom", "nm_kondensator", "back", 4.0)
    s.an("strom", "nm_sicherung", "back", 5.3, 1.75)
    s.an("strom", "nm_umschalter", "back", 6.2, 1.7)
    s.an("strom", "nm_zeitschaltuhr", "back", 6.95, 1.6)
    s.an("strom", "f_akkubank", "back", 8.8)
    # Maschine
    s.dinge.append({"id": "reaktor", "r": "maschine", "p": [-2.6, -2.79, 4.6], "w": 0})
    s.an("maschine", "f_pumpe", "back", 2.8)
    s.an("maschine", "nm_waermepumpe", "back", 6.8)
    s.an("maschine", "f_reaktorpult", "heck", -1.6)
    s.steh("maschine", "nm_kreisel", -1.4, 8.6)
    s.an("maschine", "f_wasseraufbereiter", "back", 9.2)
    # Aufbereitung: Brecher, Band, Sortierer, Ofen, Magnet
    s.steh("halle", "mt_brecher", -2.9, 24.4, 180)
    s.steh("halle", "mt_foerderband", -3.4, 17.8)
    s.steh("halle", "nm_sortierer", -1.1, 18.6, -90)
    s.steh("halle", "bs_schmelzofen", -1.7, 22.1, -90)
    s.steh("halle", "ut_fassbuendel", -1.3, 12.8)
    s.steh("halle", "ut_fassbuendel", -3.2, 13.4, 30)
    s.steh("halle", "ut_verpackungsstation", -1.3, 15.6, -90)
    s.frei("halle", "nm_magnetgreifer", -1.2, 2.75, 20.4)
    s.frei("halle", "l_zurrschiene", -1.2, 2.9, 20.4)
    for k, (x, y, sl, id) in enumerate(((-1.35, 1.9, 20.3, "ab_erz_eisen"), (-1.0, 1.88, 20.6, "ab_erz_nickel"), (-0.9, -1.5, 18.9, "ab_erz_kristall"), (-1.2, -1.1, 18.3, "ab_erz_eisen"), (-0.9, -0.3, 19.0, "ab_erz_eis"))):
        s.frei("halle", id, x, y, sl, k * 40)
    # Bohrbucht: offenes Gerippe, zwei Lafetten nach unten, Ringe nach vorn
    for sl in (30.0, 35.6):
        for x in (-2.6, 1.0):
            s.technik("ab_lafette", x, 0.6, sl, 180, 0, 0)
            s.technik("ab_bohrgestaenge", x, -1.8, sl, 180, 0, 0)
    s.technik("tt_ring", -0.8, 2.9, 32.8)
    s.technik("tt_korb", -0.8, -2.4, 32.8)
    s.technik("ut_lampe_strahler", 3.9, 3.0, 29.0)
    # Werkstatt
    s.an("werkstatt", "nm_teiledrucker", "back", 40.0)
    s.an("werkstatt", "nm_drohnenbucht", "back", 41.8, -2.9)
    s.frei("werkstatt", "nm_flickdrohne", -1.7, -2.3, 42.2, 60)
    s.an("werkstatt", "werkbank", "back", 43.6)
    s.an("werkstatt", "m_werkzeugwand", "back", 43.6, -2.2)
    s.an("werkstatt", "ut_schweissgeraet", "heck", -1.6)
    s.an("werkstatt", "ut_monitorwand", "back", 45.6)
    s.steh("werkstatt", "ut_kistenstapel", -1.2, 39.8, 90)
    # Sprenglager
    s.an("lager", "ut_ladungsregal", "back", 49.2)
    s.an("lager", "ut_ladungsregal", "back", 50.6)
    s.steh("lager", "ut_stasebox", -1.8, 53.4)
    s.steh("lager", "ut_sprengkiste", -1.0, 49.4, 90)
    s.steh("lager", "ut_sprengkiste", -1.0, 49.4, 90, 0.42)
    s.an("lager", "ut_stase_generator", "back", 52.4)
    # Luft
    s.an("luft", "nm_sauerstofferzeuger", "back", 39.8)
    s.an("luft", "nm_co2filter", "back", 41.0, 1.6)
    s.an("luft", "f_luftaufbereiter", "back", 43.6)
    s.an("luft", "o2_fueller", "back", 42.2)
    s.frei("luft", "nm_loeschanlage", -1.0, 2.85, 42.8, -90)
    # Messe
    s.steh("messe", "nm_zuggeraet", -2.2, 47.0, -90)
    s.an("messe", "g_kuechenzeile", "back", 49.4)
    s.steh("messe", "g_rundtisch", -1.6, 49.2)
    for x, sl in ((-2.7, 49.2), (-0.7, 49.2)):
        s.steh("messe", "g_drehhocker", x, sl)
    # Leitstand
    s.steh("bruecke", "f_bruecke_pult", -2.0, 56.3)
    for x in (-2.9, -1.1):
        s.steh("bruecke", "s_pilotensitz", x, 55.2)
    s.an("bruecke", "ut_skalenwand", "back", 53.2, 1.7)
    s.an("bruecke", "g_kartenwand", "back", 55.0, 2.2)
    s.grund()
    # Aussen
    s.radar(-1.6, 5.35, 47.6, 40)
    s.fluegel(-2.6, 5.45, 6.0)
    s.fluegel(-2.6, 5.45, 16.0)
    s.aussen("f_mast", 1.0, 8.7, 40.2)
    s.aussen("bs_kranarm", -3.4, 6.9, 22.6)
    for y in (0.9, -1.25):
        s.aussen("nm_prallschild", 0.0, y - 0.2, 61.5)
    for x in (-1, 1):
        s.aussen("ct_scheinwerfer", x * 2.4, 2.9, 59.6)
        s.aussen("ct_steuerduese", x * 7.0, 1.6, 5, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 7.0, 1.6, 50, 0, 0, -90 * x)
        for sl in (31.0, 34.4):
            s.aussen("ge_landekralle", (-4.0, -1.2)[x > 0], -5.95, sl)
    s.p["laengs"] = [[-2.6, 4.75], [2.6, 4.75], [-2.6, -4.75], [2.6, -4.75]]
    s.netz("maschine", "reaktor", "maschine", "bruecke", "f_bruecke_pult", [(x, y, -1.65) for x in (-3.4, 0, 3.4) for y in (-1.7, 1.9)], "bs_triebwerk", 4.2, -1.2, (3.4, 0.2, 5.5))
    s.p["start"] = [0, 2.0, 48.0]
    s.fertig()
    return s


def spaeher():
    """Flacher Keil: sucht Adern, ein Mann Besatzung."""
    s = Bau("bb_spaeher", "Späher", 9.5, 0.22, [[0, 3.0, 1.7, 0.7, 0], [2, 3.9, 2.0, 0.9, 0], [11, 3.9, 2.0, 0.9, 0], [15.6, 2.6, 1.5, 0.7, -0.15], [18.6, 1.0, 0.7, 0.3, -0.35]],
            [0.35, 2, 4.8, 7.8, 11, 15.4], [0, 2, 4.8, 7.8, 11, 15.6, 18.6], feldmass=3.0, ebene=0.9, bruch=[1.0, 12.4, 2.4, 10.8])
    y = (-1.35, 1.25)
    s.raum("technik", "Technik", 2.8, y, (1.2, 4.6), "schacht")
    s.raum("kabine", "Kabine", 2.8, y, (5.2, 8.6), "kabine")
    s.raum("kanzel", "Suchkanzel", 2.5, (-1.25, 1.15), (9.2, 13.2), "schiff")
    for a, b in ((4.6, 5.2), (8.6, 9.2)):
        s.tuer((-0.6, 0.6), (-1.2, 0.7), (a, b))
    s.offen("bugfenster", (-1.7, 1.7), (-0.2, 0.9), (13.2, 13.6), "bug")
    s.glas([0, 11], [1, 11], [2, 11], [1, 15.6])
    s.streifen(0, 7.8)
    s.an("technik", "f_akkubank", "back", 3.0)
    s.steh("technik", "nm_zerfallsbatterie", -0.2, 2.2, -90)
    s.an("technik", "nm_umschalter", "back", 1.75, -0.2)
    s.an("kabine", "ut_ruheplatz", "back", 7.2)
    s.an("kabine", "ut_funktisch", "heck", -1.7)
    s.an("kabine", "ab_probenregal", "back", 7.2, 0.45)
    s.steh("kanzel", "s_steuerpult", -0.4, 12.4)
    s.steh("kanzel", "s_pilotensitz", -0.4, 11.3)
    s.an("kanzel", "ut_skalenwand", "back", 10.6, 0.3)
    s.grund()
    s.radar(0, 2.05, 6.4, 35)
    s.aussen("vm_lidar", 0, 2.45, 10.2)
    s.aussen("c_antennenreihe", -1.5, 2.75, 3.0, 0, 90, 0)
    s.aussen("ut_traktor_haengend", 0, -2.8, 9.4)
    for x in (-1, 1):
        s.aussen("vm_solarfluegel", x * 6.3, -0.4, 4.0, 0, 0 if x > 0 else 180, -6)
    s.netz("technik", "f_akkubank", "technik", "kanzel", "s_steuerpult", [(-1.6, 0, -1.05), (1.6, 0, -1.05)], "vm_triebwerk", 1.55, -0.4, (1.8, -0.9, 2.4))
    s.p["start"] = [0, 0, 7.0]
    s.fertig()
    return s


def hauer():
    """Hoch und schmal, der Bohrer sitzt im Bug: faehrt mit der Nase an den Fels."""
    s = Bau("bb_hauer", "Hauer", 17.0, 0.35, [[0, 3.6, 5.0, 1.4, 0], [3, 4.4, 5.8, 1.6, 0], [26, 4.4, 5.8, 1.6, 0], [30, 3.9, 4.4, 1.5, -0.7], [32, 3.3, 3.4, 1.3, -1.2]],
            [0.4, 3, 7, 11, 15, 19, 22.5, 26, 29.6], [0, 3, 7, 11, 15, 19, 22.5, 26, 30, 32], feldmass=4.0, ebene=0.2, deck=[7, 11, 15, 19, 22.5], bruch=[1.4, 27.4, 3.2, 25.0])
    s.raum("maschine", "Maschinenraum", 3.0, (-4.6, -0.6), (2.0, 9.4), "reaktor")
    s.raum("bunker", "Erzbunker", 3.0, (-4.6, -0.6), (10.4, 20.0), "laderaum")
    s.raum("antrieb", "Bohrantrieb", 3.0, (-4.4, -0.6), (21.0, 27.4), "lager")
    s.raum("wohnen", "Wohnraum", 3.0, (0.7, 3.8), (4.0, 10.6), "crew")
    s.raum("schalt", "Schaltraum", 3.0, (0.7, 3.8), (11.4, 16.4), "gang")
    s.raum("bruecke", "Leitstand", 3.0, (0.7, 3.8), (17.2, 24.0), "schiff")
    s.tuer((-0.6, 0.6), (-4.5, -2.6), (9.4, 10.4))
    s.tuer((-0.6, 0.6), (-4.35, -2.6), (20.0, 21.0))
    s.tuer((1.2, 2.5), (0.75, 2.6), (10.6, 11.4))
    s.tuer((1.2, 2.5), (0.75, 2.6), (16.4, 17.2))
    s.p["tueren"].append([1.6, -0.6, 6.2, 2.8, 0.7, 7.4])
    s.offen("bugfenster", (-2.2, 2.2), (1.4, 3.2), (24.0, 24.5), "bug")
    s.glas([1, 26], [0, 26], [2, 26])
    s.streifen(0, 19)
    s.dinge.append({"id": "reaktor", "r": "maschine", "p": [-1.4, -3.39, 6.0], "w": 0})
    s.an("maschine", "nm_waermepumpe", "back", 3.2)
    s.an("maschine", "f_reaktorpult", "back", 7.6)
    s.an("maschine", "f_wasseraufbereiter", "back", 4.6)
    s.steh("bunker", "tt_gestell", -1.1, 13.0)
    s.steh("bunker", "nm_sortierer", -0.9, 18.0, -90)
    s.frei("bunker", "nm_magnetgreifer", -0.7, -1.5, 15.2)
    for k in range(14):
        s.frei("bunker", ("ab_erz_eisen", "ab_erz_nickel", "ab_erz_eisen", "ab_erz_eis")[k % 4], round(-2.2 + (k * 0.71) % 2.2, 2), round(-3.0 + (k % 3) * 0.42, 2), round(11.9 + (k * 0.53) % 2.2, 2), k * 37)
    s.steh("antrieb", "nm_kreisel", -1.6, 22.8)
    s.an("antrieb", "f_pumpe", "back", 24.6)
    s.an("antrieb", "ab_armpult", "back", 26.2)
    s.an("wohnen", "k_hochbett", "back", 5.6)
    s.an("wohnen", "g_kuechenzeile", "back", 8.6)
    s.steh("wohnen", "nm_zuggeraet", -1.0, 7.0, -90)
    s.an("schalt", "nm_kondensator", "back", 12.6)
    s.an("schalt", "nm_sicherung", "back", 13.9, 1.9)
    s.an("schalt", "nm_co2filter", "back", 15.2, 1.6)
    s.an("bruecke", "ut_monitorwand", "back", 18.9)
    s.steh("bruecke", "f_bruecke_pult", -1.3, 23.1)
    s.steh("bruecke", "s_pilotensitz", -1.3, 21.9)
    s.frei("bruecke", "nm_loeschanlage", -0.6, 2.8, 20.8, -90)
    s.grund()
    s.aussen("mt_eisbohrer", 0, -1.4, 35.2, -90, 0, 0)
    for x in (-1, 1):
        s.aussen("ge_landekralle", x * 3.4, -3.4, 31.2, -70, 0, 0)
        s.aussen("ct_scheinwerfer", x * 2.6, 3.2, 30.6)
        s.aussen("ct_steuerduese", x * 4.8, 2.0, 5, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 4.8, 2.0, 24, 0, 0, -90 * x)
    s.fluegel(-1.4, 6.05, 9.0)
    s.radar(-0.4, 5.95, 20.6, 50)
    s.netz("maschine", "reaktor", "maschine", "bruecke", "f_bruecke_pult", [(0, 2.6, -1.65), (0, 0, -1.65), (0, -2.6, -1.65)], "bs_triebwerk", 4.4, -1.0, (2.2, 0.0, 5.5))
    s.p["start"] = [0, 2.0, 8.0]
    s.fertig()
    return s


def schuett():
    """Offenes Gerippe mit sechs Silos, vorn eine kleine Bruecke."""
    s = Bau("bb_schuett", "Erzschütter", 30.0, 0.4, [[0, 5.0, 4.8, 1.6, 0], [3, 5.8, 5.6, 1.8, 0], [51, 5.8, 5.6, 1.8, 0], [55, 4.6, 4.4, 1.6, -0.3], [57, 3.4, 3.2, 1.2, -0.6]],
            [0.4, 3, 7, 11, 15.6, 20.2, 24.8, 29.4, 34, 38.6, 43.2, 47, 51, 54.8], [0, 3, 7, 11, 43.2, 47, 51, 55, 57], ebene=1.7, offen=[[11, 43.2, [0, 1, 2, 3, 4, 5, 6, 7]]], deck=[47, 51], bruch=[43.9, 54.8, 46, 52.6], zw=[[0.4, 11], [43.2, 56.2]])
    s.raum("maschine", "Maschinenraum", 4.0, (-3.4, 3.4), (1.8, 10.0), "reaktor")
    s.raum("bruecke", "Leitstand", 3.8, (0.7, 3.8), (44.4, 53.0), "schiff")
    s.raum("wiegen", "Waage und Prüfung", 3.8, (-4.2, -0.6), (44.4, 49.0), "gang")
    s.raum("kojen", "Kojen", 3.6, (-4.2, -0.6), (49.8, 53.4), "kabine")
    s.tuer((-0.7, 0.7), (-4.15, -2.2), (49.0, 49.8))
    s.p["tueren"].append([2.3, -0.6, 45.6, 3.4, 0.7, 46.8])
    s.offen("bugfenster", (-2.8, 2.8), (1.6, 3.3), (53.0, 53.5), "bug")
    s.glas([0, 51], [1, 51], [2, 51], [1, 55])
    s.streifen(0, 43.2)
    s.dinge.append({"id": "reaktor", "r": "maschine", "p": [0.6, -2.19, 6], "w": 0})
    s.an("maschine", "f_reaktorpult", "back", 6.0)
    s.steh("bruecke", "f_bruecke_pult", -0.4, 52.0)
    s.steh("bruecke", "s_pilotensitz", -1.2, 50.8)
    s.steh("bruecke", "s_pilotensitz", 0.4, 50.8)
    s.an("bruecke", "ut_monitorwand", "back", 47.0)
    s.an("bruecke", "ut_skalenwand", "back", 49.6, 2.4)
    s.steh("wiegen", "ut_pegelturm", -2.8, 45.2)
    s.an("wiegen", "ab_probenregal", "back", 47.0, -2.0)
    s.an("wiegen", "ge_kernlager", "heck", -1.0)
    s.an("kojen", "k_hochbett", "back", 51.6)
    s.an("kojen", "nm_sauerstofferzeuger", "back", 50.4)
    s.grund()
    for k, sl in enumerate((13.3, 17.9, 22.5, 27.1, 31.7, 36.3)):
        for x in (-2.3, 2.3):
            s.technik("mt_silo", x, -0.2, sl)
    s.technik("mt_foerderband", 0, 3.9, 40.0, 0, 180, 0)
    s.aussen("bs_kranarm", 0.0, 7.2, 40.8, 0, 0, 0)
    for sl in range(13, 43, 4):
        s.aussen("tk_steg", 2.4, 6.15, sl)
    s.radar(-1.6, 5.75, 48.0, 25)
    for x in (-1, 1):
        s.aussen("ct_steuerduese", x * 6.2, 1.6, 5, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 6.2, 1.6, 49, 0, 0, -90 * x)
    s.aussen("dock_ring", 0, -0.6, 57.1)
    s.p["laengs"] = [[-2.3, 5.15], [2.3, 5.15], [-2.3, -5.15], [2.3, -5.15]]
    s.netz("maschine", "reaktor", "maschine", "bruecke", "f_bruecke_pult", [(x, y, -2.05) for x in (-2.0, 2.0) for y in (-1.9, 1.9)], "ct_triebwerk", 4.4, -1.2, (3.2, -4.3, 5.5))
    s.p["start"] = [0, 2.0, 48.0]
    s.fertig()
    return s


def werfter():
    """Arbeitsdeck mit Containern auf Zurrrahmen, dahinter die Werkstatt."""
    s = Bau("bb_werfter", "Werfttender", 18.0, 0.35, [[0, 5.0, 3.2, 1.3, 0], [2.6, 5.8, 3.8, 1.5, 0], [29, 5.8, 3.8, 1.5, 0], [33, 4.4, 2.9, 1.3, -0.3], [35, 3.0, 2.0, 0.9, -0.5]],
            [0.4, 2.6, 6.4, 10.4, 14.4, 18.4, 22.4, 25.8, 29, 32.8], [0, 2.6, 6.4, 10.4, 14.4, 18.4, 22.4, 25.8, 29, 33, 35], feldmass=4.0, ebene=0.2,
            offen=[[10.4, 22.4, [0, 1, 2]]], spant_ohne=[[14.4, [0, 3]], [18.4, [0, 3]]], bruch=[1.4, 31.4, 3, 28], zw=[[0.4, 10.3], [22.5, 34.2]])
    s.raum("maschine", "Maschinenraum", 4.4, (-2.4, 2.5), (1.6, 9.4), "reaktor")
    s.raum("gang", "Gang unterm Deck", 0.95, (-2.9, -1.1), (10.2, 22.6), "gang", 0.15)
    s.raum("werkstatt", "Werkstatt", 4.4, (-2.4, 2.5), (23.4, 28.0), "lager")
    s.raum("kanzel", "Kanzel", 3.8, (-2.2, 2.2), (28.8, 32.4), "schiff")
    s.tuer((-0.7, 0.7), (-2.35, -1.15), (9.4, 10.2), False)
    s.tuer((-0.7, 0.7), (-2.35, -1.15), (22.6, 23.4), False)
    s.tuer((-0.7, 0.7), (-2.15, -0.2), (28.0, 28.8))
    s.offen("deckfenster", (-3.2, 3.2), (0.7, 2.1), (22.8, 23.4), "heck")
    s.offen("bugfenster", (-2.4, 2.4), (0.3, 1.8), (32.4, 32.8), "bug")
    s.glas([0, 29], [1, 29], [2, 29], [1, 33])
    s.streifen(0, 25.8)
    s.dinge.append({"id": "reaktor", "r": "maschine", "p": [-1.6, -1.19, 6.9], "w": 0})
    s.an("maschine", "nm_waermepumpe", "back", 3.0)
    s.an("maschine", "nm_sicherung", "back", 4.5, -0.6)
    s.an("maschine", "f_reaktorpult", "back", 8.3)
    s.an("werkstatt", "nm_teiledrucker", "back", 24.6)
    s.an("werkstatt", "nm_drohnenbucht", "back", 26.0, -1.2)
    s.frei("werkstatt", "nm_flickdrohne", -1.6, -0.5, 26.0, 50)
    s.an("werkstatt", "ut_schweissgeraet", "back", 27.2)
    s.steh("kanzel", "s_steuerpult", -0.4, 31.7)
    s.steh("kanzel", "s_pilotensitz", -0.4, 30.6)
    s.an("kanzel", "ut_monitorwand", "back", 30.2)
    s.grund()
    s.p["platten"] = [[-5.0, -0.85, 10.6, 5.0, -0.7, 22.2]]
    for x, id in ((-3.2, "ut_container_werkstatt"), (0.6, "ut_container_offen")):
        s.technik("ut_zurrrahmen", x, -0.68, 13.9, 0, 90, 0)
        s.technik(id, x, -0.3, 13.9, 0, 90, 0)
    s.technik("ut_stasecontainer", -3.2, -0.3, 19.4 + 0.2, 0, 90, 0)
    s.technik("ut_container_instrumente", -3.2, 2.35, 13.9, 0, 90, 0)
    s.technik("ut_schweissarm_schiene", 1.2, 3.0, 18.6)
    s.technik("ut_verpackungsstation", 1.0, 0.33, 20.6, 0, 90, 0)
    s.technik("ut_geruest_feld", 3.9, 0.3, 19.6, 0, 90, 0)
    s.aussen("bs_kranarm", 3.4, 4.6, 7.4, 0, 0, 0)
    s.fluegel(-2.8, 3.95, 4.4)
    s.radar(-1.4, 3.85, 27.0, 20)
    s.aussen("ut_lampe_rundum", 1.2, 3.95, 27.2)
    for x in (-1, 1):
        s.aussen("ut_traktor_schale", x * 2.2, -4.5, 27.4)
        s.aussen("ct_steuerduese", x * 6.2, 1.2, 5, 0, 0, -90 * x)
    s.netz("maschine", "reaktor", "maschine", "kanzel", "s_steuerpult", [(x, 0, -1.65) for x in (-2.8, 0, 2.8)], "bs_triebwerk", -3.05, 1.5, (3.0, -2.75, 5.0))
    s.p["start"] = [0, 0, 25.6]
    s.fertig()
    return s


def sprenger():
    """Klein und gepanzert: Schilde vor dem Bug, Ladungen hinten."""
    s = Bau("bb_sprenger", "Sprengboot", 7.5, 0.22, [[0, 2.3, 2.2, 0.8, 0], [1.8, 2.8, 2.7, 1.0, 0], [11, 2.8, 2.7, 1.0, 0], [13.4, 2.3, 2.2, 0.8, 0], [14.6, 1.9, 1.8, 0.7, 0]],
            [0.35, 1.8, 4.6, 7.8, 11, 13.2], [0, 1.8, 4.6, 7.8, 11, 13.4, 14.6], feldmass=3.0, ebene=0.9, bruch=[0.9, 11.6, 2.2, 10.6])
    y = (-1.7, 1.6)
    s.raum("technik", "Technik", 1.9, y, (1.1, 3.8), "schacht")
    s.raum("ladung", "Ladungsraum", 1.9, y, (4.4, 7.8), "gang")
    s.raum("kanzel", "Zündstand", 1.9, y, (8.4, 11.8), "schiff")
    for a, b in ((3.8, 4.4), (7.8, 8.4)):
        s.tuer((0.0, 1.1), (-1.6, 0.3), (a, b))
    s.streifen(0, 7.8)
    s.an("technik", "f_akkubank", "back", 2.45)
    s.steh("technik", "nm_kondensator", 0.3, 1.8, -90)
    s.an("ladung", "ut_ladungsregal", "back", 5.2)
    s.an("ladung", "ut_ladungsregal", "back", 6.6)
    s.steh("ladung", "ut_sprengkiste", 0.2, 5.2, 90)
    s.frei("ladung", "nm_loeschanlage", 0.2, 0.75, 5.9, -90)
    s.an("kanzel", "ut_stase_generator", "back", 9.4)
    s.steh("kanzel", "s_steuerpult", -0.3, 11.0)
    s.steh("kanzel", "s_pilotensitz", -0.3, 9.9)
    s.grund()
    s.p["technik"] = [q for q in s.p["technik"]]
    for x in (-1.05, 1.05):
        for y0 in (-1.05, 1.05):
            s.aussen("nm_prallschild", x, y0, 15.4)
    for x in (-1, 1):
        s.aussen("ab_schuttschild", x * 3.15, 0, 12.0, 0, 90 * x, 0)
    s.aussen("ut_traktor_ring", 0, 3.6, 6.4)
    s.radar(0, 2.75, 3.4, 30)
    s.netz("technik", "f_akkubank", "technik", "kanzel", "s_steuerpult", [(-1.1, 0, -1.05), (1.1, 0, -1.05)], "vm_triebwerk", 2.05, -0.5, (1.4, -1.0, 2.4))
    s.p["start"] = [0, 0, 6.0]
    s.fertig()
    return s


if __name__ == "__main__":
    for s in (grubenschiff(), spaeher(), hauer(), schuett(), werfter(), sprenger()):
        print(s.id, len(s.p["raeume"]), "Raeume", len(s.dinge), "Dinge", len(s.p["aussen"]), "Anbauten")

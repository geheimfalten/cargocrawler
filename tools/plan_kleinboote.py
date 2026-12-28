"""Kleine Utility-Boote: eine Kabine, viel Werkzeug, ein Container angeschnallt oder Platz fuer einen. Rostiger Lack, abgenutzt.
Schreibt data/schiffe/kb_*.json samt Einrichtung. Entwurf fuer die Risszeichnung (tools/zeichnung.gd blatt5), noch kein Ort im Spiel.
  python tools/plan_kleinboote.py"""
import json
import sys

sys.path.insert(0, "tools")
from plan_bergbau import Bau
from plan_risse import M

ROST = ["a9562b", "b8652f", "8f4a2a", "8c5a38", "c27b3a", "7d4a30"]   # Orange, Braun, Rost: jedes Blech anders, wie oft geflickt
# Teile, die auf dem Blatt eine Nummer bekommen: Modell, Name, was es tut
NUMMERN = [
    ("ut_zurrrahmen", "Zurrrahmen", "hält einen Container"), ("ut_zurrrahmen_halb", "Halber Zurrrahmen", "für einen Halbcontainer"),
    ("ut_kanzel_mini", "Einmannkanzel", "ein Sitz, ein Fenster"), ("ut_schweissarm_schiene", "Schweißarm", "fährt an der Schiene"),
    ("ut_greifarm_klein", "Kleiner Greifarm", "packt Kisten und Brocken"), ("ut_arm_sockel", "Armsockel", "dreht den großen Arm"),
    ("ut_traktor_schale", "Traktorschale", "zieht und stößt"), ("ut_geruest_feld", "Gerüstfeld", "trägt Lampen und Werkzeug"),
    ("ut_anbau_winde", "Winde", "zieht Lasten an Bord"), ("ut_anbau_werkzeugbrett", "Werkzeugbrett", "Zangen und Schlüssel"),
    ("ut_anbau_kabeltrommel", "Kabeltrommel", "Strom nach draußen"), ("ut_lampe_strahler", "Strahler", "leuchtet die Arbeitsstelle aus"),
    ("ut_lampe_rundum", "Rundumlicht", "warnt beim Schwenken"), ("ut_schweissgeraet", "Schweißgerät", "Naht und Flickplatte"),
    ("ut_zurrgurt_quer", "Spanngurt", "hält den Container fest"), ("ut_einmannkabine_offen", "Offener Sitz", "Käfig statt Kabine"), ("ut_schlepphaken", "Schlepphaken", "zieht Wracks und Container"),
    ("ut_werkzeugausleger", "Werkzeugausleger", "Schlagschrauber am Federzug"), ("ut_ersatzteilrack", "Ersatzteilrack", "Bleche und Rohre zum Flicken"), ("ut_gasflaschenrack", "Gasflaschen", "Schweißgas"),
    ("ut_werkzeugkiste_gross", "Werkzeugkiste", "Zange, Hammer, Schlüssel"), ("ut_kettenzug", "Kettenzug", "hebt von Hand")]


class Klein(Bau):
    def fertig(s):
        ids = {n[0] for n in NUMMERN}
        for q in s.p["aussen"] + s.p["technik"]:
            if q[0] in ids:
                s.p["marken"].append([q[0], q[1], round(q[2] + M[q[0]][0][1], 3), q[3]])
        for q in s.dinge:
            if q["id"] in ids:
                s.p["marken"].append([q["id"], q["p"][0], round(q["p"][1] + M[q["id"]][0][1], 3), q["p"][2]])
        super().fertig()


def lack(s):
    s.p["farben"] = ROST


def packesel():
    """Container auf Zurrrahmen im offenen Deck, davor die Kabine, dahinter ein enger Maschinenschacht."""
    s = Klein("kb_packesel", "Packesel", 11.0, 0.3, [[0, 2.4, 1.7, 0.8, 0], [1.6, 3.2, 2.1, 1.0, 0], [17.5, 3.2, 2.1, 1.0, 0], [20, 2.6, 1.7, 0.9, -0.2], [21.6, 1.8, 1.2, 0.6, -0.3]],
              [0.4, 1.6, 4.6, 7.6, 10.6, 13.6, 16.6, 19.6], [0, 1.6, 4.6, 7.6, 10.6, 13.6, 16.5, 20, 21.6], feldmass=3.2, ebene=1.5,
              offen=[[4.8, 13.4, [0, 1, 2]]], spant_ohne=[[7.6, [0, 3]], [10.6, [0, 3]]], bruch=[1.2, 19.0, 2.4, 16.4], zw=[[0.4, 4.7], [13.5, 20.8]])
    lack(s)
    y = (-1.45, 1.35)
    s.raum("technik", "Maschinenschacht", 2.6, y, (1.0, 4.3), "reaktor")
    s.raum("kabine", "Kabine", 2.3, y, (14.2, 18.2), "kabine")
    s.tuer((-0.6, 0.6), (-1.4, 0.4), (13.4, 14.2), False)
    s.offen("bugfenster", (-2.0, 2.0), (-0.2, 1.1), (18.2, 18.6), "bug")
    s.glas([0, 17.5], [1, 17.5], [2, 17.5], [1, 20])
    s.streifen(0, 13.5)
    s.an("technik", "f_akkubank", "back", 2.7)
    s.steh("technik", "nm_kondensator", -0.3, 1.9, -90)
    s.an("technik", "nm_umschalter", "back", 1.6, -0.2)
    s.an("kabine", "s_steuerpult", "bug", -0.4)
    s.steh("kabine", "s_pilotensitz", -0.4, 16.8, 180)
    s.an("kabine", "ut_ruheplatz", "back", 15.2)
    s.an("kabine", "ut_funktisch", "steuer", 16.2)
    s.grund()
    s.p["platten"] = [[-3.0, -1.55, 4.9, 3.0, -1.43, 13.4]]
    s.technik("ut_zurrrahmen", 0, -1.41, 9.1, 0, 90, 0)
    s.technik("ut_container_werkstatt", 0, -1.03, 9.1, 0, 90, 0)
    for sl in (6.9, 8.3, 9.9, 11.3):
        s.technik("ut_zurrgurt_quer", 0, -1.03, sl)
    s.aussen("ut_anbau_winde", 0, 1.92, 14.0)
    s.aussen("ut_ersatzteilrack", -3.28, -0.2, 9.0, 0, -90, 0)
    s.aussen("ut_schlepphaken", 0, -0.2, -0.45, 0, 180, 0)
    s.aussen("ut_anbau_werkzeugbrett", 3.25, 0.1, 15.6, 0, 90, 0)
    s.aussen("ut_lampe_strahler", -1.5, 2.15, 18.8)
    s.aussen("ut_lampe_rundum", 1.5, 2.15, 17.2)
    s.radar(1.9, 2.1, 15.4, 35)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 3.3, 0.7, 2.6, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 3.3, 0.7, 17.0, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.5, 0, -1.05), (1.5, 0, -1.05)], "vm_triebwerk", 1.7, -0.5, (1.6, -0.8, 2.6))
    s.p["start"] = [0, 0, 16.0]
    s.fertig()
    return s


def karren():
    """Kurz und gedrungen: ein halber Container auf dem Rücken, ein kleiner Greifarm an der Seite."""
    s = Klein("kb_karren", "Karren", 7.5, 0.28, [[0, 2.2, 1.6, 0.8, 0], [1.4, 2.9, 1.9, 0.9, 0], [10.5, 2.9, 1.9, 0.9, 0], [12.6, 2.4, 1.6, 0.8, -0.2], [14, 1.7, 1.1, 0.5, -0.3]],
              [0.35, 1.4, 4.0, 6.6, 9.2, 11.8], [0, 1.4, 4.0, 6.6, 9.2, 12.6, 14], feldmass=3.0, ebene=1.4,
              offen=[[3.8, 8.0, [0, 1, 2]]], bruch=[1.0, 12.0, 2.2, 10.2], zw=[[0.35, 3.7], [8.2, 13.2]])
    lack(s)
    y = (-1.35, 1.2)
    s.raum("technik", "Maschinenschacht", 2.3, y, (0.9, 3.6), "reaktor")
    s.raum("kabine", "Kabine", 2.2, y, (8.6, 12.0), "kabine")
    s.tuer((-0.6, 0.6), (-1.3, 0.3), (8.0, 8.6), False)
    s.offen("bugfenster", (-1.9, 1.9), (-0.1, 1.0), (12.0, 12.4), "bug")
    s.glas([0, 10.5], [1, 10.5], [2, 10.5], [1, 12.6])
    s.streifen(0, 8.2)
    s.an("technik", "f_akkubank", "back", 2.2)
    s.an("technik", "nm_sicherung", "back", 1.3, 0.5)
    s.an("kabine", "s_steuerpult", "bug", -0.3)
    s.steh("kabine", "s_pilotensitz", -0.3, 10.6, 180)
    s.an("kabine", "ut_ruheplatz", "back", 9.4)
    s.grund()
    s.p["platten"] = [[-2.6, -1.45, 3.9, 2.6, -1.33, 8.0]]
    s.technik("ut_zurrrahmen_halb", 0, -1.31, 5.9, 0, 90, 0)
    s.technik("ut_container_halb", 0, -0.93, 5.9, 0, 90, 0)
    for sl in (4.9, 6.9):
        s.technik("ut_zurrgurt_quer", 0, -0.93, sl)
    s.aussen("ut_kettenzug", -1.5, 1.92, 9.6)
    s.aussen("ut_greifarm_klein", 3.1, 0.2, 9.4, 0, 0, -90)
    s.aussen("ut_anbau_kabeltrommel", -3.0, 0.4, 7.0, 0, -90, 0)
    s.aussen("ut_lampe_rundum", 0.9, 1.95, 11.2)
    s.aussen("ut_lampe_strahler", -1.0, 1.95, 12.4)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 2.85, 0.5, 2.2, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 2.85, 0.5, 11.2, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.2, 0, -1.05), (1.2, 0, -1.05)], "vm_triebwerk", 1.5, -0.5, (1.5, -0.8, 2.4))
    s.p["start"] = [0, 0, 10.2]
    s.fertig()
    return s


def flicker():
    """Reparaturkahn: Schweißarm an der Schiene unterm Rumpf, Werkzeugwände außen, ein halber Zurrrahmen wartet auf einen Container."""
    s = Klein("kb_flicker", "Flickkahn", 8.0, 0.28, [[0, 2.3, 1.7, 0.8, 0], [1.4, 3.0, 2.0, 0.9, 0], [11.5, 3.0, 2.0, 0.9, 0], [13.6, 2.4, 1.6, 0.8, -0.2], [15, 1.7, 1.1, 0.5, -0.3]],
              [0.35, 1.4, 4.0, 6.6, 9.2, 11.8], [0, 1.4, 4.0, 6.6, 9.2, 13.6, 15], feldmass=3.0, ebene=1.4,
              offen=[[4.0, 8.6, [0, 1, 2]]], bruch=[1.0, 13.0, 2.2, 11.2], zw=[[0.35, 3.9], [8.8, 14.2]])
    lack(s)
    y = (-1.4, 1.3)
    s.raum("technik", "Maschinenschacht", 2.4, y, (0.9, 3.7), "reaktor")
    s.raum("kabine", "Kabine", 2.3, y, (9.2, 12.8), "kabine")
    s.tuer((-0.6, 0.6), (-1.35, 0.35), (8.6, 9.2), False)
    s.offen("bugfenster", (-2.0, 2.0), (-0.1, 1.1), (12.8, 13.2), "bug")
    s.glas([0, 11.5], [1, 11.5], [2, 11.5], [1, 13.6])
    s.streifen(0, 8.8)
    s.an("technik", "f_akkubank", "back", 2.3)
    s.an("technik", "nm_drohnenbucht", "back", 1.3, 0.3)
    s.frei("technik", "nm_flickdrohne", -1.0, -0.3, 2.9, 50)
    s.an("kabine", "s_steuerpult", "bug", -0.3)
    s.steh("kabine", "s_pilotensitz", -0.3, 11.3, 180)
    s.an("kabine", "ut_monitorwand", "back", 10.0, 0.2)
    s.an("kabine", "ut_schweissgeraet", "steuer", 10.4)
    s.grund()
    s.p["platten"] = [[-2.8, -1.55, 4.1, 2.8, -1.43, 8.6]]
    s.technik("ut_zurrrahmen_halb", 0, -1.41, 6.3, 0, 90, 0)       # leer: Platz für einen Halbcontainer
    s.technik("ut_schweissarm_schiene", 0, 1.1, 6.3)
    s.technik("ut_palette_folie", -1.3, -1.35, 4.8)
    s.technik("ut_werkzeugkiste_gross", 1.2, -1.35, 4.9)
    for x in (-1.4, 1.4):
        s.technik("ut_zurrgurt_lose", x, -1.4, 7.9)
    s.aussen("ut_gasflaschenrack", 3.05, -0.4, 10.6, 0, 90, 0)
    s.aussen("ut_werkzeugausleger", 0, 1.9, 3.0, 0, 90, 0)
    s.aussen("ut_anbau_werkzeugbrett", -3.1, 0.3, 6.0, 0, -90, 0)
    s.aussen("ut_anbau_werkzeugbrett", 3.1, 0.3, 6.0, 0, 90, 0)
    s.aussen("ut_anbau_schraubstock", 3.1, 1.0, 9.0)
    s.aussen("ut_anbau_kabeltrommel", -3.0, 0.4, 9.2, 0, -90, 0)
    s.aussen("ut_lampe_strahler", -1.2, 2.0, 12.6)
    s.aussen("ut_lampe_klemm", 2.8, 1.0, 4.2)
    s.aussen("ut_lampe_klemm", -2.8, 1.0, 4.2)
    s.aussen("ut_lampe_rundum", 1.4, 2.0, 11.0)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 3.05, 0.5, 2.2, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 3.05, 0.5, 12.2, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.2, 0, -1.05), (1.2, 0, -1.05)], "vm_triebwerk", 1.6, -0.5, (1.5, -0.8, 2.4))
    s.p["start"] = [0, 0, 11.0]
    s.fertig()
    return s


def greifer():
    """Der große Arm sitzt auf dem Dach, unter dem Rumpf hängt ein leerer Zurrrahmen für einen ganzen Container."""
    s = Klein("kb_greifer", "Greifer", 9.0, 0.3, [[0, 2.5, 1.7, 0.8, 0], [1.6, 3.3, 2.0, 1.0, 0], [14.0, 3.3, 2.0, 1.0, 0], [16.6, 2.6, 1.6, 0.8, -0.2], [18, 1.8, 1.1, 0.6, -0.3]],
              [0.4, 1.6, 4.6, 7.6, 10.6, 13.6, 16.4], [0, 1.6, 4.6, 7.6, 10.6, 13.6, 16.6, 18], feldmass=3.2, ebene=0.3,
              bruch=[1.2, 15.8, 2.4, 13.4], zw=[[0.4, 4.7], [13.6, 17.4]])
    lack(s)
    y = (-1.4, 1.3)
    s.raum("technik", "Maschinenschacht", 2.6, y, (1.0, 4.3), "reaktor")
    s.raum("kabine", "Kabine", 2.4, y, (11.4, 15.6), "kabine")
    s.tuer((-0.6, 0.6), (-1.35, 0.35), (4.3, 5.0), False)
    s.raum("lager", "Werkzeuglager", 2.6, y, (5.0, 11.0), "lager")
    s.tuer((-0.6, 0.6), (-1.35, 0.35), (11.0, 11.4), False)
    s.offen("bugfenster", (-2.0, 2.0), (-0.1, 1.1), (15.6, 16.0), "bug")
    s.glas([0, 14], [1, 14], [2, 14], [1, 16.6])
    s.streifen(0, 10.6)
    s.an("technik", "f_akkubank", "back", 2.7)
    s.steh("technik", "nm_kondensator", -0.3, 1.9, -90)
    s.an("lager", "m_werkzeugwand", "back", 6.8, 0.2)
    s.an("lager", "ut_ladungsregal", "steuer", 8.6)
    s.steh("lager", "ut_kistenstapel", -1.2, 9.8, 90)
    s.an("kabine", "s_steuerpult", "bug", -0.4)
    s.steh("kabine", "s_pilotensitz", -0.4, 14.2, 180)
    s.an("kabine", "ut_pult_utility", "back", 12.6)
    s.an("kabine", "ut_monitorwand", "steuer", 13.6)
    s.grund()
    # Arm auf dem Dach: Sockel, Oberarm nach vorn geklappt, Teleskop, Kralle
    s.aussen("ut_arm_sockel", -1.2, 1.98, 7.4)
    s.aussen("ut_arm_glied_lang", -1.2, 2.88, 7.4)
    s.aussen("ut_arm_teleskop", -1.2, 6.1, 7.4)
    s.aussen("ut_kopf_kralle", -1.2, 8.5, 7.4, 180, 0, 0)
    s.aussen("ut_lampe_strahler", 0, 2.1, 15.4)
    s.aussen("ut_lampe_rundum", -2.0, 2.05, 3.0)
    # unterm Rumpf: leerer Zurrrahmen, daneben die Haken
    s.technik("ut_zurrrahmen", 0, -2.95, 8.0, 0, 90, 0)
    for sl in (5.2, 10.8):
        for x in (-1, 1):
            s.technik("ut_strebe_stuetze", x * 1.5, -2.5, sl)
    s.aussen("ut_anbau_winde", 2.4, 1.98, 12.4)
    s.technik("ut_schlepphaken", 0, -0.4, -0.45, 0, 180, 0)
    s.aussen("ut_ersatzteilrack", 3.28, -0.3, 8.0, 0, 90, 0)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 3.35, 0.7, 2.6, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 3.35, 0.7, 15.0, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.6, 0, -1.05), (1.6, 0, -1.05)], "vm_triebwerk", 1.7, -0.5, (1.6, -0.8, 2.6))
    s.p["start"] = [0, 0, 13.0]
    s.fertig()
    return s


def geruest():
    """Gerüstkahn: ein Gitterturm mit Lampen, Winde und Kabeltrommel um einen halben Container; die Kabine sitzt vorn, wie eine Tür im Gestänge."""
    s = Klein("kb_geruest", "Gerüstkahn", 8.5, 0.3, [[0, 2.4, 1.6, 0.8, 0], [1.6, 3.1, 1.9, 0.9, 0], [8.4, 3.1, 1.9, 0.9, 0], [10.4, 2.5, 1.5, 0.8, -0.2], [12, 1.7, 1.1, 0.5, -0.3]],
              [0.35, 1.6, 4.4, 7.2, 10.0], [0, 1.6, 4.4, 7.2, 10.4, 12], feldmass=3.0, ebene=1.4,
              offen=[[1.8, 8.2, [0, 1, 2]]], spant_ohne=[[4.4, [0, 3]]], bruch=[1.0, 9.8, 2.2, 8.0], zw=[[0.35, 1.8], [8.4, 11.2]])
    lack(s)
    y = (-1.35, 1.2)
    s.raum("technik", "Maschinenschacht", 2.5, y, (0.8, 1.7), "reaktor")
    s.raum("kabine", "Kabine", 2.2, y, (8.6, 11.0), "kabine")
    s.tuer((-0.6, 0.6), (-1.3, 0.3), (8.2, 8.6), False)
    s.offen("bugfenster", (-1.9, 1.9), (-0.1, 1.0), (11.0, 11.4), "bug")
    s.glas([0, 8.4], [1, 8.4], [2, 8.4], [1, 10.4])
    s.streifen(0, 8.2)
    s.an("technik", "f_akkubank", "back", 1.25)
    s.an("kabine", "s_steuerpult", "bug", -0.3)
    s.steh("kabine", "s_pilotensitz", -0.3, 9.6, 180)
    s.an("kabine", "ut_ruheplatz", "back", 9.4)
    s.grund()
    s.p["platten"] = [[-2.7, -1.45, 1.9, 2.7, -1.33, 8.2]]
    s.technik("ut_zurrrahmen_halb", 0, -1.31, 5.0, 0, 90, 0)
    s.technik("ut_container_instrumente", 0, -0.93, 5.0, 0, 90, 0)
    for sl in (2.4, 4.0, 6.0, 7.6):
        s.technik("ut_zurrgurt_quer", 0, -0.93, sl)
    for sl in (2.6, 5.0, 7.4):
        s.technik("ut_geruest_feld", -2.6, -1.3, sl, 0, 90, 0)
        s.technik("ut_geruest_feld", 2.6, -1.3, sl, 0, 90, 0)
    s.technik("ut_geruest_dach", -2.6, 0.72, 5.0, 0, 90, 0)
    s.technik("ut_geruest_dach", 2.6, 0.72, 5.0, 0, 90, 0)
    s.technik("ut_geruest_leiter", 2.2, -1.3, 8.2)
    s.aussen("ut_anbau_winde", 2.6, 1.7, 3.4)
    s.aussen("ut_anbau_kabeltrommel", -2.6, 1.6, 7.6)
    s.aussen("ut_lampe_strahler", -2.6, 2.1, 2.6)
    s.aussen("ut_lampe_strahler", 2.6, 2.1, 7.4)
    s.aussen("ut_lampe_klemm", -2.6, 2.1, 5.0)
    s.aussen("ut_lampe_klemm", 2.6, 2.1, 5.0)
    s.aussen("ut_lampe_rundum", 0, 1.95, 10.0)
    s.aussen("ut_monitor_arm", 3.0, 0.2, 9.0, 0, 90, 0)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 3.0, 0.5, 1.6, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 3.0, 0.5, 10.0, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.2, 0, -1.05), (1.2, 0, -1.05)], "vm_triebwerk", 1.4, -0.5, (1.4, -0.8, 2.4))
    s.p["start"] = [0, 0, 9.6]
    s.fertig()
    return s


def schlepper():
    """Fast nur ein Gerippe: ein offener Sitz im Käfig vorn, eine leere Containerwiege dahinter, hinten der Haken."""
    s = Klein("kb_schlepper", "Schlepper", 6.5, 0.28, [[0, 2.0, 1.5, 0.7, 0], [1.4, 2.6, 1.8, 0.8, 0], [11.0, 2.6, 1.8, 0.8, 0], [12.6, 2.1, 1.5, 0.7, -0.2], [13.6, 1.5, 1.0, 0.5, -0.3]],
              [0.35, 1.4, 4.0, 6.6, 9.2], [0, 1.4, 4.0, 6.6, 9.2, 12.6, 13.6], feldmass=3.0, ebene=1.2,
              offen=[[3.8, 10.8, [0, 1, 2]]], bruch=[1.0, 12.0, 2.2, 10.2], zw=[[0.35, 3.7], [10.9, 13.0]])
    lack(s)
    y = (-1.25, 1.1)
    s.raum("technik", "Maschinenschacht", 2.1, y, (0.9, 3.6), "reaktor")
    s.glas()
    s.streifen(0, 10.8)
    s.an("technik", "f_akkubank", "back", 2.2)
    s.an("technik", "nm_sicherung", "back", 1.3, 0.5)
    s.an("technik", "f_reaktorpult", "heck", -1.0)
    s.p["platten"] = [[-2.4, -1.35, 3.9, 2.4, -1.23, 10.8]]
    s.technik("ut_containerwiege", 0, -1.2, 7.3, 0, 90, 0)       # leer: Platz für einen Container
    s.technik("ut_zurrgurt_lose", -1.35, -0.5, 9.8)
    s.technik("ut_zurrgurt_lose", 1.35, -0.5, 4.8)
    s.aussen("ut_einmannkabine_offen", 0, 1.8, 12.0)
    s.aussen("ut_werkzeugkiste_gross", 1.6, 1.8, 9.6)
    s.aussen("ut_lampe_strahler", -0.8, 1.8, 13.2)
    s.aussen("ut_lampe_rundum", 1.2, 1.8, 2.4)
    s.aussen("ut_schlepphaken", 0, -0.3, -0.45, 0, 180, 0)
    s.aussen("ut_anbau_werkzeugbrett", -2.6, 0.2, 6.5, 0, -90, 0)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 2.65, 0.5, 2.0, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 2.65, 0.5, 11.2, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "technik", "f_reaktorpult", [(-1.0, 0, -1.05), (1.0, 0, -1.05)], "vm_triebwerk", 1.5, -0.5, (1.4, -0.8, 2.4))
    s.p["start"] = [0, 0, 12.0]
    s.fertig()
    return s


if __name__ == "__main__":
    for s in (packesel(), karren(), flicker(), greifer(), geruest(), schlepper()):
        print(s.id, len(s.p["raeume"]), "Raeume", len(s.dinge), "Dinge", len(s.p["aussen"]), "Anbauten", len(s.p["technik"]), "Technik")

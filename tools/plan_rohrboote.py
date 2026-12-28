"""Drei kleine Rohrrig-Boote im Retrofit-Gerüstlook: nachträglich mit Rohr verstärkt, Containersattel und Mast aufgeschweißt.
Schreibt data/schiffe/kb_*.json. Entwurf fuer die Risszeichnung (tools/zeichnung.gd blatt6), noch kein Ort im Spiel.
  python tools/plan_rohrboote.py"""
import sys

sys.path.insert(0, "tools")
import plan_kleinboote as K
from plan_kleinboote import Klein, lack

K.NUMMERN.extend([("ut_rohrring_rumpf", "Rohrring", "verstärkt den Rumpf"), ("ut_rohrsattel_halb", "Rohrsattel", "trägt einen Halbcontainer"), ("ut_rohrsattel_container", "Rohrsattel", "trägt einen Container"),
                  ("ut_rohrmast_ausleger", "Rohrmast", "Fachwerk mit Seilrolle"), ("ut_rohrkaefig_dach", "Dachkäfig", "schützt die Kabine"), ("ut_rohrstrebe_lang", "Rohrstrebe", "steift den Aufbau"),
                  ("ut_abspannseile_satz", "Abspannseile", "halten den Mast"), ("ut_rohrleiter_aussen", "Rohrleiter", "Einstieg von außen")])


def kaefer():
    """Schmaler Rumpf, von Ringen umspannt, ein Halbcontainer im Rohrsattel obenauf, Mast auf dem Dachkäfig."""
    s = Klein("kb_kaefer", "Rohrkäfer", 5.5, 0.25, [[0, 1.5, 1.2, 0.5, 0], [1.2, 1.15, 1.2, 0.5, 0], [8.0, 1.15, 1.2, 0.5, 0], [9.6, 1.0, 1.1, 0.5, -0.1], [10.6, 0.7, 0.8, 0.3, -0.15]],
              [0.3, 1.2, 3.6, 6.0, 8.0], [0, 1.2, 3.6, 6.0, 8.0, 9.6, 10.6], feldmass=2.6, ebene=0.2, bruch=[0.8, 9.6, 1.8, 8.4], zw=[[0.3, 3.5], [6.1, 9.8]])
    lack(s)
    y = (-0.8, 0.75)
    s.raum("technik", "Maschinenschacht", 0.85, y, (0.9, 3.4), "reaktor")
    s.raum("kabine", "Kabine", 0.85, y, (6.4, 9.2), "kabine")
    s.tuer((-0.4, 0.4), (-0.75, 0.25), (3.4, 6.4), False)
    s.offen("bugfenster", (-0.8, 0.8), (-0.1, 0.8), (9.2, 9.5), "bug")
    s.glas([0, 8], [1, 8], [2, 8], [1, 9.6])
    s.streifen(0, 6.0)
    s.an("technik", "nm_umschalter", "back", 1.6, 0.0)
    s.an("technik", "nm_sicherung", "back", 2.5, 0.2)
    s.an("kabine", "s_steuerpult", "bug", -0.2)
    s.steh("kabine", "s_pilotensitz", 0.0, 8.0, 180)
    s.grund()
    for sl in (1.6, 2.7, 6.2, 9.0):
        s.technik("ut_rohrring_rumpf", 0, -1.5, sl)
    for x in (-1, 1):
        s.technik("ut_rohrstrebe_lang", x * 1.62, -0.2, 4.4, 0, 90, 0)
    s.technik("ut_rohrsattel_halb", 0, 1.2, 4.5, 0, 90, 0)
    s.technik("ut_container_halb", 0, 1.96, 4.5, 0, 90, 0)
    s.technik("ut_zurrgurt_quer", 0, 1.96, 3.7)
    s.technik("ut_zurrgurt_quer", 0, 1.96, 5.3)
    s.technik("ut_rohrkaefig_dach", 0, 1.2, 7.8, 0, 90, 0)
    s.aussen("ut_rohrmast_ausleger", 0, 1.8, 7.8)
    s.aussen("ut_abspannseile_satz", 0, 1.2, 7.8, 0, 90, 0)
    s.aussen("ut_lampe_strahler", 0, 1.3, 9.9)
    s.aussen("ut_lampe_rundum", 0.5, 1.25, 1.4)
    s.aussen("ut_rohrleiter_aussen", 1.22, -1.0, 7.4, 0, 90, 0)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 1.3, 0.2, 1.8, 0, 0, -90 * x)
    s.p["start"] = [0, 0, 7.8]
    s.fertig()
    return s


def mastkahn():
    """Offenes Deck mit Mast, Seilen und Winde, ein Halbcontainer im Rohrsattel, die Seitenwände von Rohrstreben gehalten."""
    s = Klein("kb_mastkahn", "Mastkahn", 6.3, 0.28, [[0, 1.6, 1.3, 0.6, 0], [1.4, 2.1, 1.6, 0.7, 0], [9.6, 2.1, 1.6, 0.7, 0], [11.4, 1.7, 1.3, 0.6, -0.1], [12.6, 1.2, 0.9, 0.4, -0.2]],
              [0.35, 1.4, 4.0, 6.6, 9.2], [0, 1.4, 4.0, 6.6, 9.2, 11.4, 12.6], feldmass=2.8, ebene=1.1,
              offen=[[3.6, 8.2, [0, 1, 2]]], bruch=[0.9, 11.8, 2.0, 10.0], zw=[[0.35, 3.5], [8.3, 12.0]])
    lack(s)
    y = (-1.05, 1.0)
    s.raum("technik", "Maschinenschacht", 1.6, y, (0.9, 3.4), "reaktor")
    s.raum("kabine", "Kabine", 1.5, y, (8.6, 11.0), "kabine")
    s.tuer((-0.5, 0.5), (-1.0, 0.1), (8.2, 8.6), False)
    s.offen("bugfenster", (-1.3, 1.3), (-0.1, 0.9), (11.0, 11.3), "bug")
    s.glas([0, 9.6], [1, 9.6], [2, 9.6], [1, 11.4])
    s.streifen(0, 8.2)
    s.an("technik", "f_akkubank", "back", 2.0)
    s.an("kabine", "s_steuerpult", "bug", -0.2)
    s.steh("kabine", "s_pilotensitz", -0.2, 10.0, 180)
    s.grund()
    s.p["platten"] = [[-2.0, -1.1, 3.7, 2.0, -0.98, 8.2]]
    s.technik("ut_rohrsattel_halb", 0, -0.96, 5.2, 0, 90, 0)
    s.technik("ut_container_halb", 0, -0.2, 5.2, 0, 90, 0)
    s.technik("ut_zurrgurt_quer", 0, -0.2, 4.4)
    s.technik("ut_zurrgurt_quer", 0, -0.2, 6.0)
    s.technik("ut_rohrmast_ausleger", 1.45, -0.96, 7.8)
    s.technik("ut_abspannseile_satz", 1.45, -0.96, 7.8, 0, 90, 0)
    for x in (-1, 1):
        s.technik("ut_rohrstrebe_lang", x * 1.9, 1.0, 5.9, 0, 90, 0)
        s.technik("ut_rohrstrebe_kreuz", x * 1.95, -0.96, 5.2, 0, 90, 0)
    s.technik("ut_rohrbogen_knoten", -1.95, 0.95, 3.8, 0, 90, 0)
    s.aussen("ut_anbau_winde", -1.0, 1.55, 8.0)
    s.aussen("ut_anbau_kabeltrommel", 2.15, 0.4, 3.0, 0, 90, 0)
    s.aussen("ut_rohrleiter_aussen", -2.15, -1.2, 9.6, 0, -90, 0)
    s.aussen("ut_rohrkonsole_werkzeug", 2.18, 0.1, 9.8, 0, 90, 0)
    s.aussen("ut_lampe_strahler", 0, 1.6, 11.2)
    s.aussen("ut_lampe_rundum", 1.0, 1.6, 9.2)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 2.2, 0.4, 1.8, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 2.2, 0.4, 10.2, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-0.9, 0, -1.05), (0.9, 0, -1.05)], "vm_triebwerk", 1.3, -0.5, (1.2, -0.7, 2.2))
    s.p["start"] = [0, 0, 10.0]
    s.fertig()
    return s


def rohrlader():
    """Ein ganzer Container im Rohrsattel zwischen Seitengerüsten, Rohrstreben und Kreuzverbänden, hinten Poller, vorn die Kabine unterm Dachkäfig."""
    s = Klein("kb_rohrlader", "Rohrlader", 8.5, 0.3, [[0, 2.0, 1.5, 0.8, 0], [1.6, 2.7, 1.8, 0.9, 0], [13.2, 2.7, 1.8, 0.9, 0], [15.2, 2.2, 1.5, 0.8, -0.2], [16.4, 1.5, 1.0, 0.5, -0.3]],
              [0.4, 1.6, 4.6, 7.6, 10.6, 13.4], [0, 1.6, 4.6, 7.6, 10.6, 13.4, 15.2, 16.4], feldmass=3.0, ebene=1.6,
              offen=[[4.6, 12.2, [0, 1, 2]]], bruch=[1.2, 15.6, 2.4, 13.2], zw=[[0.4, 4.5], [12.3, 15.8]])
    lack(s)
    y = (-1.2, 1.15)
    s.raum("technik", "Maschinenschacht", 2.2, y, (1.0, 4.2), "reaktor")
    s.raum("kabine", "Kabine", 2.0, y, (12.6, 15.0), "kabine")
    s.tuer((-0.5, 0.5), (-1.15, 0.2), (12.2, 12.6), False)
    s.offen("bugfenster", (-1.7, 1.7), (-0.1, 1.0), (15.0, 15.4), "bug")
    s.glas([0, 13.2], [1, 13.2], [2, 13.2], [1, 15.2])
    s.streifen(0, 12.2)
    s.an("technik", "f_akkubank", "back", 2.4)
    s.steh("technik", "nm_kondensator", -0.3, 1.8, -90)
    s.an("kabine", "s_steuerpult", "bug", -0.3)
    s.steh("kabine", "s_pilotensitz", -0.3, 13.8, 180)
    s.an("kabine", "ut_ruheplatz", "back", 13.4)
    s.grund()
    s.p["platten"] = [[-2.6, -1.3, 4.7, 2.6, -1.18, 12.2]]
    s.technik("ut_rohrsattel_container", 0, -1.16, 8.4, 0, 90, 0)
    s.technik("ut_container_werkstatt", 0, -0.4, 8.4, 0, 90, 0)
    for sl in (6.0, 7.4, 9.4, 10.8):
        s.technik("ut_zurrgurt_quer", 0, -0.4, sl)
    for x in (-1, 1):
        for sl in (6.3, 10.5):
            s.technik("ut_rohrstrebe_lang", x * 2.1, 2.0, sl, 0, 90, 0)
        for sl in (5.6, 8.4, 11.2):
            s.technik("ut_rohrstrebe_kreuz", x * 2.1, -1.16, sl, 0, 90, 0)
    s.technik("ut_rohrbogen_knoten", -2.1, 1.9, 4.9, 0, 90, 0)
    s.technik("ut_rohrbogen_knoten", 2.1, 1.9, 12.0, 0, -90, 0)
    s.technik("ut_rohrkaefig_dach", 0, 1.8, 13.8, 0, 90, 0)
    s.technik("ut_rohrpoller_gruppe", 0, -1.16, 5.2)
    s.aussen("ut_rohrleiter_aussen", 2.8, -1.2, 13.6, 0, 90, 0)
    s.aussen("ut_rohrkonsole_werkzeug", -2.8, 0.1, 13.6, 0, -90, 0)
    s.aussen("ut_abspannseile_satz", 2.8, -0.5, 8.4, 0, 90, 0)
    s.aussen("ut_lampe_strahler", 0, 2.3, 14.8)
    s.aussen("ut_lampe_rundum", 1.0, 2.35, 13.0)
    s.radar(-1.2, 2.2, 3.0, 30)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 3.0, 0.5, 2.4, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 3.0, 0.5, 14.0, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.4, 0, -1.05), (1.4, 0, -1.05)], "vm_triebwerk", 1.6, -0.5, (1.4, -0.8, 2.4))
    s.p["start"] = [0, 0, 14.0]
    s.fertig()
    return s


if __name__ == "__main__":
    for s in (kaefer(), mastkahn(), rohrlader()):
        print(s.id, len(s.p["raeume"]), "Raeume", len(s.dinge), "Dinge", len(s.p["aussen"]), "Anbauten", len(s.p["technik"]), "Technik")

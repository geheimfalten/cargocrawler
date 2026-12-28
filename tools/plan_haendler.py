"""Zwei Haendlerschiffe: Alteisenmann (Schrotthaendler) und Kolonialwaren (fliegender Laden mit Ramsch).
Schreibt data/schiffe/hd_*.json. Entwurf fuer die Risszeichnung (tools/zeichnung.gd blatt8), noch kein Ort im Spiel.
  python tools/plan_haendler.py"""
import sys

sys.path.insert(0, "tools")
import plan_kleinboote as K
from plan_kleinboote import Klein, lack

K.NUMMERN.clear()
HTEILE = [("ut_sortiermulde", "Sortiermulde", "hier landet der Schrott"), ("ut_magnetbuegel", "Magnetbügel", "hebt Platten aus der Mulde"), ("ut_schrottballenpresse", "Ballenpresse", "macht Ballen aus Teilen"),
          ("ut_fangnetz_voll", "Fangnetz", "lose Teile, die man sich nimmt"), ("ut_materialscanner", "Materialscanner", "schätzt Wert und Material"), ("ut_traegheitswaage", "Trägheitswaage", "wiegt im Schweben"),
          ("ut_auslage_stase", "Auslage mit Stasefeld", "hält die Ware an ihrem Platz"), ("ut_preistafel_klapp", "Preistafel", "Tagespreise"), ("ut_funkwerbung_lautsprecher", "Funkwerbung", "Sprüche über Funk"),
          ("ut_eichplakette_tafel", "Eichplaketten", "geeicht und gesiegelt"), ("ut_klapptheke", "Klapptheke", "Seitenwand als Ladentheke"), ("ut_markise", "Markise", "verblichene Streifen"),
          ("ut_warenregal", "Warenregal", "Dosen, Flaschen, Pakete"), ("ut_kassenapparat", "Kasse", "klingelt"), ("ut_pfandautomat", "Pfandautomat", "nimmt Flaschen zurück"),
          ("ut_ramschmagazin", "Ramschmagazin", "zwei Seiten"), ("ut_sofortbildkamera", "Sofortbildkamera", "blitzt, druckt ein Bild"), ("ut_ramsch_spielzeug_set", "Spielzeugkiste", "nur Spielzeug"),
          ("ut_laden_schild", "Ladenschild", "KOLONIAL"), ("ut_obststeige", "Obststeige", "Auslage")]
K.NUMMERN.extend(HTEILE)


def alteisenmann():
    """Offenes Deck mit Sortiermulden, Magnetbuegeln und Ballenpresse, an den Bordwaenden lose Fangnetze voller Teile."""
    s = Klein("hd_alteisen", "Alteisenmann", 17.0, 0.35, [[0, 3.0, 2.0, 1.0, 0], [2.4, 3.8, 2.5, 1.2, 0], [28.0, 3.8, 2.5, 1.2, 0], [31.5, 3.0, 2.1, 1.0, -0.2], [34, 1.8, 1.3, 0.7, -0.3]],
              [0.4, 2.4, 6.0, 9.6, 13.2, 16.8, 20.4, 24.0, 27.6, 31.0], [0, 2.4, 6.0, 9.6, 13.2, 16.8, 20.4, 24.0, 27.6, 31.5, 34], feldmass=3.6, ebene=0.8,
              offen=[[7.4, 26.0, [0, 1, 2]]], spant_ohne=[[9.6, [0, 3]], [13.2, [0, 3]], [16.8, [0, 3]], [20.4, [0, 3]], [24.0, [0, 3]]], bruch=[1.4, 31.5, 3.0, 28.0], zw=[[0.4, 7.3], [26.1, 33.0]])
    lack(s)
    y = (-1.7, 1.7)
    s.raum("technik", "Maschinenraum", 3.2, y, (1.2, 6.8), "reaktor")
    s.raum("kontor", "Kontor", 3.2, y, (26.8, 29.4), "lager")
    s.raum("kabine", "Kabine", 2.8, y, (29.8, 32.6), "kabine")
    s.tuer((-0.6, 0.6), (-1.6, 0.4), (6.8, 7.4), False)
    s.tuer((-0.6, 0.6), (-1.6, 0.4), (29.4, 29.8), False)
    s.offen("bugfenster", (-2.4, 2.4), (-0.3, 1.5), (32.6, 33.0), "bug")
    s.glas([0, 27.6], [1, 27.6], [2, 27.6], [1, 31.5])
    s.streifen(0, 26.0)
    s.an("technik", "f_akkubank", "back", 3.2)
    s.steh("technik", "nm_kondensator", 0.5, 2.4, -90)
    s.an("technik", "nm_waermepumpe", "steuer", 5.0)
    s.an("kontor", "ut_monitorwand", "back", 28.0)
    s.steh("kontor", "ut_funktisch", 1.2, 27.6, 90)
    s.an("kabine", "s_steuerpult", "bug", -0.3)
    s.steh("kabine", "s_pilotensitz", -0.3, 31.4, 180)
    s.an("kabine", "ut_ruheplatz", "back", 30.6)
    s.grund()
    s.p["platten"] = [[-3.4, -1.9, 7.5, 3.4, -1.78, 26.0]]
    for sl in (10.5, 15.0):
        s.technik("ut_sortiermulde", 0, -1.76, sl, 0, 90, 0)
    s.technik("ut_schrottballenpresse", 0, -1.76, 21.5, 0, 90, 0)
    for sl in (10.5, 15.0):
        s.technik("ut_magnetbuegel", 0, 0.9, sl, 0, 90, 0)
    s.technik("ut_materialscanner", -2.2, -1.76, 24.8, 0, 90, 0)
    s.technik("ut_traegheitswaage", 2.2, -1.76, 24.8)
    s.technik("ut_auslage_stase", 2.5, -1.76, 8.8, 0, 90, 0)
    for sl in (9.5, 15.5, 21.0):
        s.aussen("ut_fangnetz_voll", 4.1, -0.5, sl, 0, 90, 0)
        s.aussen("ut_fangnetz_klein", -4.1, -0.3, sl + 1.5, 0, -90, 0)
    s.aussen("ut_preistafel_klapp", 4.1, 1.0, 27.4, 0, 90, 0)
    s.aussen("ut_eichplakette_tafel", -4.1, 1.0, 28.4, 0, -90, 0)
    s.aussen("ut_funkwerbung_lautsprecher", 1.8, 2.5, 29.6)
    s.aussen("ut_lampe_strahler", -1.0, 2.5, 33.0)
    s.aussen("ut_lampe_rundum", 1.5, 2.5, 5.0)
    s.radar(-1.8, 2.5, 8.0, 30)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 4.0, 0.7, 3.0, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 4.0, 0.7, 31.0, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.6, 0, -1.05), (1.6, 0, -1.05)], "vm_triebwerk", 1.9, -0.5, (1.8, -1.0, 3.0))
    s.p["start"] = [0, 0, 31.0]
    s.fertig()
    return s


def kolonial():
    """Seitenwand als Ladentheke, Markise, Regale, Kasse, Pfandautomat, Ramsch; unter der Theke ein Fangnetz."""
    s = Klein("hd_kolonial", "Kolonialwaren", 12.0, 0.3, [[0, 2.6, 1.8, 0.9, 0], [2.0, 3.3, 2.2, 1.1, 0], [20.0, 3.3, 2.2, 1.1, 0], [22.8, 2.6, 1.8, 0.9, -0.2], [24.4, 1.8, 1.2, 0.6, -0.3]],
              [0.4, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 20.0], [0, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 20.0, 22.8, 24.4], feldmass=3.2, ebene=0.9, bruch=[1.2, 22.5, 2.4, 20.0], zw=[[0.4, 4.9], [17.1, 17.5], [21.0, 23.6]])
    lack(s)
    y = (-1.5, 1.6)
    s.raum("technik", "Maschinenschacht", 2.9, y, (1.0, 4.4), "reaktor")
    s.raum("laden", "Laden", 3.0, y, (5.0, 16.6), "lager")
    s.raum("kabine", "Kabine", 2.6, y, (17.6, 21.4), "kabine")
    s.tuer((-0.6, 0.6), (-1.45, 0.5), (4.4, 5.0), False)
    s.tuer((-0.6, 0.6), (-1.45, 0.5), (16.6, 17.6), False)
    s.offen("bugfenster", (-2.2, 2.2), (-0.1, 1.3), (21.4, 21.8), "bug")
    s.glas([0, 20], [1, 20], [2, 20], [1, 22.8])
    s.streifen(0, 17.0)
    s.an("technik", "f_akkubank", "back", 2.7)
    s.steh("technik", "nm_kondensator", 0.5, 2.0, -90)
    s.an("laden", "ut_warenregal", "back", 6.2)
    s.an("laden", "ut_warenregal", "back", 8.0)
    s.an("laden", "ut_warenregal", "back", 9.8)
    s.steh("laden", "ut_kassenapparat", 1.0, 11.4, 90)
    s.an("laden", "ut_pfandautomat", "heck", -1.2)
    s.steh("laden", "ut_wasserspender_laden", -0.4, 15.6)
    s.steh("laden", "ut_ramsch_spielzeug_set", 0.0, 13.0)
    s.steh("laden", "ut_ramsch_deko_set", -1.2, 13.0, 30)
    s.frei("laden", "ut_ramschmagazin", 0.4, 0.15, 11.4, 20)
    s.frei("laden", "ut_sofortbildkamera", 0.9, 0.2, 11.4, 70)
    s.an("kabine", "s_steuerpult", "bug", -0.3)
    s.steh("kabine", "s_pilotensitz", -0.3, 19.8, 180)
    s.an("kabine", "ut_ruheplatz", "back", 18.6)
    s.grund()
    s.aussen("ut_klapptheke", 3.4, -0.4, 10.0, 0, 90, 0)
    s.aussen("ut_markise", 3.5, 1.2, 10.0, 0, 90, 0)
    s.aussen("ut_obststeige", 3.4, 0.45, 9.0)
    s.aussen("ut_fangnetz_klein", 3.2, -1.7, 12.5, 0, 90, 0)
    s.aussen("ut_preistafel_klapp", 3.4, 1.9, 6.0, 0, 90, 0)
    s.aussen("ut_laden_schild", 0, 2.5, 10.0, 0, 90, 0)
    s.aussen("ut_lampe_rundum", 1.0, 2.3, 18.0)
    s.aussen("ut_lampe_strahler", 0, 2.3, 22.6)
    s.radar(-1.6, 2.3, 7.0, 25)
    for x in (-1, 1):
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        pass  # Landekralle entfernt auf Wunsch des Users (28.12.2026): Landedinger nur, wo er es sagt, und dann etwas Einfaches
        s.aussen("ct_steuerduese", x * 3.35, 0.6, 2.4, 0, 0, -90 * x)
        s.aussen("ct_steuerduese", x * 3.35, 0.6, 22.0, 0, 0, -90 * x)
    s.netz("technik", "f_akkubank", "technik", "kabine", "s_steuerpult", [(-1.5, 0, -1.05), (1.5, 0, -1.05)], "vm_triebwerk", 1.7, -0.5, (1.6, -0.9, 2.6))
    s.p["start"] = [0, 0, 19.8]
    s.fertig()
    return s


if __name__ == "__main__":
    for s in (alteisenmann(), kolonial()):
        print(s.id, len(s.p["raeume"]), "Raeume", len(s.dinge), "Dinge", len(s.p["aussen"]), "Anbauten", len(s.p["technik"]), "Technik")

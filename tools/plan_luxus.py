"""Weisses ziviles Luxusschiff: breite Fluegel, Heckflossen, flache Turbinen, grosses Cockpit mit Glasfront, Kueche, zwei Schlafzimmer mit
Gitterglaswaenden und elektrischen Schiebetueren, Sprungantrieb, Science-Leiste, Scheinwerferarray, externer Tank.
Schreibt data/schiffe/lx_yacht.json. Entwurf fuer die Risszeichnung (tools/zeichnung.gd blatt7), noch kein Ort im Spiel.
  python tools/plan_luxus.py"""
import sys

sys.path.insert(0, "tools")
import plan_kleinboote as K
from plan_kleinboote import Klein

HELL = ["f4f4f0", "e8e4d8", "c9ced0", "f0f0ec", "dfe3e2"]
K.NUMMERN.clear()
K.NUMMERN.extend([
    ("lx_fluegel_breit", "Breiter Flügel", "trägt Turbinen und Rumpf"), ("lx_heckflosse", "Heckflosse", "Seitenruder"), ("lx_turbine_flach", "Flache Turbine", "leise, breit, weiß"),
    ("lx_ftl_ring", "Sprungantrieb", "kompakter Ring am Heck"), ("lx_antenne_gross", "Große Antenne", "Fernverbindung"), ("lx_sensorleiste", "Science-Leiste", "Linse, Spektrometer, Strahlung"),
    ("lx_scheinwerferarray", "Scheinwerferarray", "sieben Lichter am Bug"), ("lx_zusatztank_extern", "Zusatztank", "abwerfbar"), ("lx_luke_rund", "Einstiegsluke", "rund, mit Rampe"),
    ("lx_cockpitfront_glas", "Glasfront", "Blick wie aus einem Fenster"), ("lx_cockpitpult_breit", "Breites Pult", "zwei nebeneinander"), ("lx_pilotensitz_luxus", "Pilotensitz", "Leder, Armlehnen"),
    ("lx_kuechenzeile_lux", "Küche", "Stein, Induktion"), ("lx_bett_doppel", "Doppelbett", "eins je Schlafzimmer"), ("lx_gitterglaswand", "Gitterglaswand", "Metallgitter mit Glas"),
    ("lx_schiebetuer", "Schiebetür", "elektrisch, mit Sensor"), ("lx_sofa_salon", "Sofa", "Salon"), ("lx_bad_modul", "Bad", "Nasszelle")])


def yacht():
    s = Klein("lx_yacht", "Weiße Yacht", 12.5, 0.3, [[0, 3.0, 1.8, 0.9, 0], [2, 4.2, 2.2, 1.2, 0], [18, 4.2, 2.2, 1.2, 0], [22.5, 3.3, 1.9, 1.1, -0.1], [26, 1.8, 1.1, 0.7, -0.3]],
              [0.4, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 20.0, 23.0], [0, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 20.0, 22.5, 24.2, 26], feldmass=3.4, ebene=0.9, bruch=[1.2, 22.5, 2.4, 20.0], zw=[[0.4, 4.9], [9.6, 10.0], [17.4, 18.0], [22.6, 25.2]])
    s.p["farben"] = HELL
    y = (-1.5, 1.7)
    s.raum("technik", "Technik", 3.4, y, (1.0, 4.4), "reaktor")
    s.raum("schlaf1", "Schlafzimmer links", (-3.8, -0.3), y, (5.0, 9.4), "kabine")
    s.raum("schlaf2", "Schlafzimmer rechts", (0.3, 3.8), y, (5.0, 9.4), "kabine")
    s.raum("salon", "Salon und Küche", 3.8, y, (10.0, 17.4), "crew")
    s.raum("cockpit", "Cockpit", 3.1, y, (18.0, 21.8), "schiff")
    s.tuer((-2.6, -1.4), (-1.45, 0.6), (4.4, 5.0), False)
    for x in (-2.0, 2.0):
        s.tuer((x - 0.6, x + 0.6), (-1.45, 0.7), (9.4, 10.0), False)
    s.tuer((-0.6, 0.6), (-1.45, 0.7), (17.4, 18.0), False)
    s.offen("bugfenster", (-3.0, 3.0), (-0.8, 1.6), (21.8, 22.3), "bug")
    s.glas([0, 20], [1, 20], [2, 20], [1, 22.5], [3, 11], [7, 11], [3, 14], [7, 14], [3, 8], [7, 8])
    # Technik
    s.an("technik", "f_akkubank", "back", 2.8)
    s.steh("technik", "nm_kondensator", 0.5, 2.2, -90)
    s.an("technik", "f_wasseraufbereiter", "steuer", 3.0)
    # Schlafzimmer: Bett quer, Schrank, Gitterglas zur Mitte
    s.steh("schlaf1", "lx_bett_doppel", -2.4, 7.2, 90)
    s.steh("schlaf2", "lx_bett_doppel", 2.4, 7.2, 90)
    s.an("schlaf1", "lx_schrank_einbau", "heck", -1.3)
    s.an("schlaf2", "lx_schrank_einbau", "heck", 1.3)
    s.steh("schlaf1", "lx_gitterglaswand", -0.3, 7.2, 90)
    s.steh("schlaf2", "lx_gitterglaswand", 0.3, 7.2, -90)
    for x in (-2.0, 2.0):
        s.steh("salon", "lx_schiebetuer", x, 9.95, 0)
    # Salon und Küche
    s.an("salon", "lx_kuechenzeile_lux", "back", 15.2)
    s.steh("salon", "lx_sofa_salon", 1.8, 13.0, 90)
    s.steh("salon", "lx_tisch_rund", -0.6, 13.0)
    s.steh("salon", "lx_pflanzkasten", 2.6, 16.6, 0)
    s.steh("salon", "lx_bad_modul", -2.8, 11.2)
    # Cockpit
    s.steh("cockpit", "lx_cockpitpult_breit", 0.0, 20.6, 180)
    for x in (-0.9, 0.9):
        s.steh("cockpit", "lx_pilotensitz_luxus", x, 19.4, 180)
    s.frei("cockpit", "lx_cockpitfront_glas", 0, -1.5, 21.9, 180)
    s.grund()
    # Aussen
    s.aussen("lx_fluegel_breit", 0, -1.85, 15.5)
    for x in (-1, 1):
        s.aussen("lx_heckflosse", x * 3.3, 2.0, 5.2, 0, 0, -14 * x)
        s.aussen("lx_turbine_flach", x * 5.0, -1.2, 8.0)
    s.aussen("lx_ftl_ring", 0, 0, 0.2)
    s.aussen("lx_antenne_gross", -1.8, 2.1, 9.0)
    s.aussen("lx_sensorleiste", 1.6, 2.2, 12.8, 0, 0, 0)
    s.aussen("lx_scheinwerferarray", 0, 1.9, 24.6, 0, 180, 0)
    s.aussen("lx_zusatztank_extern", 2.2, -2.7, 15.0)
    s.aussen("lx_zusatztank_extern", -2.2, -2.7, 15.0)
    s.aussen("lx_luke_rund", 4.28, 0.2, 13.0, 0, 90, 0)
    s.aussen("lx_einstiegsrampe", 4.4, -2.3, 14.2, 0, 90, 0)
    for sl in (7.0, 18.0):
        for x in (-1, 1):
            s.aussen("lx_landebein", x * 2.6, -2.8, sl)
    s.netz("technik", "f_akkubank", "technik", "cockpit", "lx_cockpitpult_breit", [(-5.0, -1.2, 8.0), (5.0, -1.2, 8.0)], "lx_turbine_flach", 1.0, -0.5, (2.4, -1.3, 2.8))
    s.p["start"] = [0, 0, 19.0]
    s.fertig()
    return s


if __name__ == "__main__":
    s = yacht()
    print(s.id, len(s.p["raeume"]), "Raeume", len(s.dinge), "Dinge", len(s.p["aussen"]), "Anbauten")

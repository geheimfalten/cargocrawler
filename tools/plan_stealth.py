"""Nachtschwalbe: ziviles Stealth-Luxusschiff. Flacher Flügelrumpf, breites Cockpit mit Panoramafront, Flur mit zwei Schlafzimmern,
Technik mit Lebenserhaltung, aussen Sprungantrieb, Zusatztank, Klima, Triebwerke im Flügel.
Schreibt data/schiffe/lx_stealth.json. Im Spiel als Ort ueber F5 oder ort=lx_stealth.
  python tools/plan_stealth.py"""
import sys

sys.path.insert(0, "tools")
import plan_kleinboote as K
from plan_kleinboote import Klein

HELL = ["f4f4f0", "ecebe6", "dfe3e2", "f0f0ec", "d6dcdd"]
K.NUMMERN.clear()
K.NUMMERN.extend([
    ("lx_st_fluegel", "Deltaflügel", "trägt Rumpf und Triebwerke"), ("lx_st_triebwerk", "Integriertes Triebwerk", "Schubvektor-Düse"), ("lx_st_leitwerk", "V-Leitwerk", "scharfe Flossen"),
    ("lx_st_ftl", "Sprungantrieb", "kompakte Linse"), ("lx_st_zusatztank", "Zusatztank", "außen, abwerfbar"), ("lx_st_klima_aussen", "Klima", "Wärmetauscher"),
    ("lx_st_cockpitfront", "Panoramafront", "Glas im Metallgitter"), ("lx_st_cockpitpult", "Cockpitpult", "gebogenes Bildschirmband"), ("lx_st_pilotensitz", "Pilotensitz", "zwei nebeneinander"),
    ("lx_st_bett", "Bett", "eins je Schlafzimmer"), ("lx_st_gitterfront", "Gitterfront", "Glas im Metallgitter"), ("lx_st_schiebetuer", "Schiebetür", "elektrisch"),
    ("lx_st_lebenserhaltung_schrank", "Lebenserhaltung", "Luft, Wasser, Filter"), ("lx_st_klima_innen", "Deckenklima", "Luftauslass"), ("lx_st_sofa_lounge", "Lounge", "im Flur")])


def nachtschwalbe():
    s = Klein("lx_stealth", "Nachtschwalbe", 12.0, 0.3, [[0, 3.0, 1.6, 0.9, 0], [2, 4.2, 1.7, 1.0, 0], [16, 4.2, 1.7, 1.0, 0], [21, 2.9, 1.4, 0.9, -0.1], [25, 1.2, 0.8, 0.5, -0.2]],
              [0.4, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 20.0], [0, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 20.0, 22.5, 25], feldmass=3.4, ebene=0.9, bruch=[1.2, 21.5, 2.2, 19.0], zw=[[0.4, 4.9], [13.6, 14.0], [16.9, 17.5], [21.5, 24.0]])
    s.p["farben"] = HELL
    y = (-1.2, 1.15)
    s.raum("technik", "Technik", 3.4, y, (1.0, 4.4), "luxus")
    s.raum("schlaf1", "Schlafzimmer links", (-3.8, -0.3), y, (5.0, 9.0), "luxus")
    s.raum("schlaf2", "Schlafzimmer rechts", (0.3, 3.8), y, (5.0, 9.0), "luxus")
    s.raum("flur", "Flur und Lounge", 3.8, y, (9.6, 16.6), "luxus")
    s.raum("cockpit", "Cockpit", 3.2, y, (17.4, 21.0), "luxus")
    s.tuer((-2.6, -1.4), (-1.15, 0.5), (4.4, 5.0), False)
    for x in (-2.0, 2.0):
        s.tuer((x - 0.55, x + 0.55), (-1.15, 0.7), (9.0, 9.6), False)
    s.tuer((-0.6, 0.6), (-1.15, 0.7), (16.6, 17.4), False)
    s.offen("bugfenster", (-3.0, 3.0), (-0.6, 1.1), (21.0, 21.6), "bug")
    s.glas([0, 20], [1, 20], [2, 20], [1, 22.5], [3, 12], [7, 12], [3, 14], [7, 14], [3, 7], [7, 7])
    s.an("technik", "lx_st_lebenserhaltung_schrank", "back", 2.8)
    s.an("technik", "f_akkubank", "steuer", 3.0)
    s.steh("technik", "nm_kondensator", 0.3, 2.2, -90)
    s.steh("schlaf1", "lx_st_bett", -2.5, 7.0, 90)
    s.steh("schlaf2", "lx_st_bett", 2.5, 7.0, 90)
    s.an("schlaf1", "lx_st_kleiderwand", "heck", -1.4)
    s.an("schlaf2", "lx_st_kleiderwand", "heck", 1.4)
    s.steh("schlaf1", "lx_st_gitterfront", -0.3, 7.0, 90)
    s.steh("schlaf2", "lx_st_gitterfront", 0.3, 7.0, -90)
    for x in (-2.0, 2.0):
        s.steh("flur", "lx_st_schiebetuer", x, 9.55, 0)
    s.an("flur", "lx_st_sofa_lounge", "back", 13.0)
    s.steh("flur", "lx_st_flurwand", -3.7, 11.6, 90)
    s.steh("flur", "lx_st_flurwand", 3.7, 11.6, -90)
    s.steh("cockpit", "lx_st_cockpitpult", 0.0, 20.0, 180)
    for x in (-1.0, 1.0):
        s.steh("cockpit", "lx_st_pilotensitz", x, 18.8, 180)
    s.frei("cockpit", "lx_st_cockpitfront", 0, -1.2, 21.1, 180)
    s.frei("cockpit", "lx_st_hud_scheibe", 0, -0.4, 19.4, 180) if False else None
    s.grund()
    s.aussen("lx_st_fluegel", 0, -1.55, 17.0)
    for x in (-1, 1):
        s.aussen("lx_st_triebwerk", x * 4.0, -1.0, 8.5)
        s.aussen("lx_st_leitwerk", x * 3.0, 1.9, 4.8, 0, 0, -22 * x)
        s.aussen("lx_st_zusatztank", x * 2.2, -2.2, 13.0) if x > 0 else None
    s.aussen("lx_st_ftl", 0, -0.2, 0.4)
    s.aussen("lx_st_klima_aussen", -4.28, 0.0, 12.0, 0, -90, 0)
    s.aussen("lx_st_sensorfenster", 0, 1.8, 19.0)
    s.aussen("lx_st_luke", 4.3, 0.0, 14.0, 0, 90, 0)
    for sl in (6.0, 15.0):
        for x in (-1, 1):
            s.aussen("lx_st_landebein", x * 2.6, -2.2, sl)
    s.netz("technik", "f_akkubank", "technik", "cockpit", "lx_st_cockpitpult", [(-4.0, -1.0, 8.5), (4.0, -1.0, 8.5)], "lx_st_triebwerk", 1.0, -0.5, (2.4, -1.0, 2.8))
    s.p["start"] = [0, 0, 18.5]
    s.fertig()
    return s


if __name__ == "__main__":
    s = nachtschwalbe()
    print(s.id, len(s.p["raeume"]), "Raeume", len(s.dinge), "Dinge", len(s.p["aussen"]), "Anbauten")

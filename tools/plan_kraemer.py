"""Haendlerschiff Kraemer: Kleinteile, zwei Marktfenster zum Vorbeifliegen.   python tools/plan_kraemer.py   Ansehen: ort=kraemer"""
from schiffbau_handel import *

L = 9
br = huelle("kraemer", "Krämer", "halle", "Ladenraum", L, y=(-2.8, 2.6), stil="crew")
einstieg("tor", "halle", "steuerbord", 18.6, halb=HALB, breite=3.0, hoehe=2.6, y=-1.4)
einstieg("fenster", "halle", "backbord", 18.6, halb=HALB, breite=3.0, hoehe=2.6, y=-1.4)
rumpf_und_antrieb(L)
technik("halle", br, L)
fuehler_technik()

theke = moebel("hl_theke", "halle", 0, 21.0, 0)
modul("kasse", "kasse", (0.7, theke[0][1] + 0.55 + 0.38, 21.0), 0, raum="halle")
moebel("hl_schuldenbuch", "halle", -0.5, 21.0, 0, y=theke[0][1] + 0.585)
an_wand("waage", "waage", "halle", "bug", -2.9)
an_wand("dh", "dose", "halle", "backbord", 18.6, y=2.1, titel="Dose K4")
an_wand("vh2", "verteiler", "halle", "bug", -1.6, y=1.5, titel="Verteiler K5")
an_wand("schrift", "laufschrift", "halle", "steuerbord", 18.6, y=1.75)
an_wand("auto", "automatik", "halle", "bug", 1.9)
an_wand("f_halle", "fuehler_bewegung", "halle", "bug", 3.6, y=2.0, titel="Bewegungsfühler Laden")
an_wand("schild", "leuchtschild", "halle", "heck", 0.0, y=0.55)

regal("halle", "steuerbord", 15.4, ["j_munitionskiste", "j_gaskanister_leer", "j_gaskanister_leer", "j_feldflasche", "j_medkithuelle"], ["j_plueschtier", "j_holorahmen", "j_datapad", "j_datapad", "j_kopfhoerer", "j_kopfhoerer"], ["v_proteinbohnen", "v_proteinbohnen", "v_proteinbohnen", "v_proteinbohnen", "j_pfandflasche", "j_pfandflasche", "v_energiezelle", "v_energiezelle"], ["j_kartenspiel", "j_lesebrille", "j_abzeichen", "j_kaffeebecher", "j_tabakdose"])
regal("halle", "backbord", 15.4, ["r_drahtspule", "r_drahtspule", "schlauchkupplung", "schlauchkupplung", "r_klebeband", "r_klebeband"], ["j_platine_defekt", "j_platine_defekt", "j_netzteil", "j_display", "j_lautsprecher"], ["v_leuchtfackel", "v_leuchtfackel", "v_leuchtfackel", "a_tl3", "a_tl3", "a_brecheisen"], ["j_sensor", "j_funkmodul", "j_steuerchip", "j_servomotor", "j_servomotor"])
regal("halle", "heck", 2.75, ["j_huellenplatte", "j_huellenplatte"], ["j_kabelbaum", "j_kuehlrohr", "j_ventil", "j_ventil"], ["j_bohrkopf", "j_lastkette", "a_rohrzange", "a_rohrzange"], ["j_zahnrad_kaputt", "j_kugellager", "j_scharnier"])
# zweite Etage: ohne Schwerkraft ist jede Hoehe gleich gut zu erreichen
regal("halle", "steuerbord", 15.4, ["j_datapad", "j_display", "j_display", "j_funkmodul", "j_sensor", "j_platine_defekt"], ["r_drahtspule", "r_drahtspule", "r_drahtspule", "r_drahtspule", "r_klebeband", "r_klebeband", "r_klebeband"], ["schlauchkupplung", "schlauchkupplung", "schlauchkupplung", "schlauchkupplung", "j_hydraulikdichtung", "j_hydraulikdichtung"], ["j_plueschtier", "j_plueschtier", "j_holorahmen", "j_fotoausdruck"], y=0.56)
regal("halle", "backbord", 15.4, ["v_proteinbohnen", "v_proteinbohnen", "v_proteinbohnen", "v_proteinbohnen", "v_proteinbohnen", "j_feldflasche", "j_feldflasche"], ["v_energiezelle", "v_energiezelle", "v_energiezelle", "j_energiezelle_leer", "j_energiezelle_leer"], ["a_rohrzange", "a_brecheisen", "a_tl3", "a_tl3"], ["v_leuchtfackel", "v_leuchtfackel", "v_leuchtfackel", "v_leuchtfackel", "v_leuchtfackel"], y=0.56)
vitrine("halle", "steuerbord", 21.7, ["a_ps2", "r_kleinmotor", "r_kleinmotor"], ["j_holorahmen", "j_plueschtier"])
for x, s in ((-1.9, 17.6), (-0.8, 17.6), (0.8, 17.0), (1.9, 17.0), (2.6, 19.6), (-1.6, 19.6)):
    o = moebel("hl_korb", "halle", x, s, 0)
    for k, i in enumerate(("j_kaffeebecher", "j_konservendose_leer", "j_visier", "j_antenne")):
        ware(i, o, -0.22 + (k % 2) * 0.4, -0.27 + (k // 2) * 0.16, -0.08 + (k // 2) * 0.12, tag=(0, 0.1, -0.33) if k == 0 else None)
netzwand = wandmoebel("hl_netzwand", "halle", "backbord", 21.4, y=-1.3)
ware("au_tragegestell", netzwand, 0, -0.36, -0.2, tag=(0, -0.44, -0.12), art="gross")
moebel("hl_haengeschiene", "halle", 0, 16.6, 0, an="decke")
moebel("hl_lichterkette", "halle", 0, 18.6, 0, y=2.25, fest=False)
moebel("hl_lichterkette", "halle", 0, 15.0, 0, y=2.25, fest=False)
aussen("hl_grosses_schild", 6.42, 2.75, 18.6, -90)
aussen("hl_grosses_schild", -6.42, 2.75, 18.6, 90)
aussen("hl_markise", 6.8, 1.5, 18.6, -90)
aussen("hl_markise", -6.8, 1.5, 18.6, 90)
aussen("hl_reklamefigur", 6.7, -2.3, 21.6, -90)
laden("kasse", "waage", "halle", "KRÄMER", "Alles, was in einen Beutel passt", "FRISCH EINGETROFFEN: GEBRAUCHTES")

leitungen("halle")
kabel_technik()
verlege("vh", "dh")
verlege("dh", "vh2")
verlege("vh2", "v2")
for n in ("waage", "auto", "f_halle", "kasse"):
    verlege("vh2", n)
verlege("vh", "schild")
an_wand("dh2", "dose", "halle", "steuerbord", 20.6, y=2.1, titel="Dose K6")
verlege("vh2", "dh2")
verlege("dh2", "schrift")

regel("f_halle", 0, "schrift", "Text", 1)
regel("f_leck", 0, "warnung", "Licht", 1)
regel("f_waerme", 0, "reaktor", "Leistung", 0)
regel("sprit", 1, "schrift", "Text", 0)
fertig()

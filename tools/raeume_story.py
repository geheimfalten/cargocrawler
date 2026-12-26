"""Acht Raetselraeume fuer den Storymodus, jeder mit einer anderen Art Hindernis. Gezeichnet von tools/raumriss.py.
Zahlen stammen aus dem Spiel: kleinste Oeffnung Marder 0.60, Mokka 0.44, Pip 0.40 m. Halt an der Wand gegen Zug: 15, 25 und 5 m/s2."""
import random
from raumriss import Raum, MASS

RAEUME = {}


def raum(name, **k):
    RAEUME[name] = k


# ==========================================================================================================
# 1  Stroemung
# ==========================================================================================================
r = Raum()
for u in (0.6, 3.4, 6.2):
    r.spant(u, (-0.6, 5.9), (-1.2, 3.0))
r.b((-0.4, 8.0), (-0.82, -0.62), (-1.4, 3.0), "huelle", feld=1.6)
r.b((-0.4, 8.0), (-0.82, 5.9), (-1.4, -1.22), "huelle2", feld=1.6)
r.b((-0.4, 8.0), (5.9, 5.92), (-1.4, -1.22), "stahl", True)
r.b((-0.4, 8.0), (-0.82, -0.62), (3.0, 3.02), "stahl", True)
# Schacht 1.6 x 1.6, oben und vorn offen gezeichnet
r.kasten((0.0, 8.0), (2.2, 3.8), (0.9, 2.5), "warm", links=False, dick=0.12)
r.m("lu_rahmen", 5.0, 3.0, 1.7, 180, gross=0.658)
r.m("lu_rotor", 4.93, 3.0, 1.7, 180, rz=14, gross=0.658)
r.rohr([(8.0, 1.95, 2.75), (5.0, 1.95, 2.75), (0.5, 1.95, 2.75)], 0.055)
r.rohr([(5.0, 1.95, 2.75), (5.0, 2.5, 2.62)], 0.05)
r.kasten((8.0, 14.6), (0.0, 6.0), (0.0, 3.4), "innen", {"links": [(2.2, 3.8, 0.9, 2.5)]})
r.an("f_verteiler", "hinten", 9.3, 1.7)
r.rohr([(8.0, 1.95, 2.75), (8.25, 0.14, 2.75), (9.2, 0.14, 2.75), (9.2, 0.14, 2.3)], 0.055)
r.an("wr_schaltschrank", "hinten", 10.8)
r.an("f_pumpe", "hinten", 13.3)
r.rohr([(12.7, 0.5, 0.65), (12.3, 0.5, 0.65), (12.3, 0.5, 3.3)], 0.09, "sprit")
r.steh("werkbank", 13.6, 4.4, 180)
r.steh("wr_kabeltrommel", 12.0, 5.0, 20)
r.m("j_huellenplatte", 3.3, 2.75, 1.95, 20, 60, 30, 1.7)
for u, w, h in ((1.7, 2.45, 1.2), (2.3, 3.5, 2.2), (0.3, 2.5, 2.1)):
    r.m("splitter_1", u, w, h, 40 * u, 60 * h, 20, 0.8)
r.figur("anzug", 0.9, 3.1, 1.6, -90)
r.figur("schneckenkatze", 3.7, 3.5, 1.16, -90)
for w, h in ((2.5, 2.2), (2.6, 1.3), (3.55, 2.25)):
    r.pfeil((4.6, w, h), (3.3, w, h))
r.weg("A", [(-0.9, 2.4, 2.4), (1.4, 2.4, 2.3), (1.9, 2.0, 2.6), (2.5, 2.6, 2.1), (4.9, 2.8, 1.95), (9.9, 2.2, 1.5)], (1, 2))
r.weg("B", [(-0.9, 3.1, 1.9), (2.0, 3.0, 1.75), (4.6, 3.05, 1.6), (6.5, 3.1, 1.5), (9.9, 3.5, 1.2)])
r.weg("C", [(-0.9, 5.0, -0.4), (3.0, 5.1, -0.5), (6.2, 5.0, 0.3), (6.7, 3.6, 1.5), (9.9, 4.7, 0.8)])
r.weg("D", [(-0.9, 3.8, 1.25), (2.2, 3.62, 1.02), (4.55, 3.55, 1.05)])
r.schnitt("A", [(1.55, 2.2, 2.05), (2.25, 2.2, 2.05), (2.25, 2.2, 2.48), (1.55, 2.2, 2.48)])
r.schnitt("C", [(6.2, 3.8, 1.0), (7.0, 3.8, 1.0), (7.0, 3.8, 1.8), (6.2, 3.8, 1.8)])
r.hindernis(1, 5.0, 2.9, 2.45, 30, -150)
r.hindernis(2, 1.7, 2.45, 1.2, -130, 190)
r.hindernis(3, 10.4, 5.2, 0.05)
r.schild(3.0, 1.95, 2.8, 40, -350, "ein Kabel für Lüfter und Licht")
raum("1_gegenwind", raum=r, nr=1, titel="Gegenwind", art="Strömung", ort="Heck, Lüfterschacht zum Maschinenraum", box=((-0.9, 14.7), (-0.8, 6.0), (-1.4, 3.4)),
     unter="Ein Lüfter bläst durch den einzigen Schacht. Er hängt am selben Kabel wie das Licht dahinter.",
     ziel="In den Maschinenraum kommen. Von dort lässt sich Strom ins Vorschiff leiten.",
     hindernisse=[("Der Lüfter", "Zieht mit 11 m/s². An der Wand hält der Marder 15 aus, Mokka 25 und Pip nur 5. Frei schwebend fliegt jeder zurück."),
                  ("Splitter im Luftstrom", "Was lose ist, kommt dir entgegen. Der Lüfter macht aus jeder Schraube ein Geschoss."),
                  ("Dunkel dahinter", "Fällt der Lüfter durch das gekappte Kabel aus, ist auch der Maschinenraum finster.")],
     folge="Wer das Kabel kappt, muss es mit der Drahtspule flicken, bevor Raum 7 von hier Strom bekommt. Wer den Rotor nur blockiert, behält das Licht.",
     bauen="Schacht im Heck. Lüfter, Kabelstrecke und Verteiler sind fertig, aber noch nicht im Spiel erprobt.",
     spur="Mit Filzstift am Rahmen: „Nicht reingreifen. Wirklich nicht.“",
     wege=[("A", "Strom kappen", "MPK", 2, "Der Scanner zeigt das Kabel hinter der Schachtwand. Durch die Wand schneiden, warten, bis der Rotor steht, ihn heraustrennen.", "Licht aus, bis das Kabel geflickt ist."),
           ("B", "Festklemmen", "MP", 3, "Eine Hüllenplatte ab 12 kg in den Rotor werfen. Er bleibt stehen, das Licht bleibt an. Rotor zerschneiden, durch.", "ein Wurf gegen den Wind, und die Platte ist hin."),
           ("C", "Außen herum", "MPK", 3, "Durch den Zwischenraum am Schacht vorbei und hinter dem Lüfter wieder hineinschneiden. Pip reicht ein Loch von 40 cm.", "Das neue Loch pfeift, dort zieht es jetzt auch."),
           ("D", "Durchhalten", "K", 4, "Mokka kriecht an der Wand gegen den Wind und schneidet den laufenden Rotor aus der Nähe ab.", "Splitter treffen ihr Haus.")])

# ==========================================================================================================
# 2  Feuer
# ==========================================================================================================
r = Raum()
random.seed(4)
r.b((-0.2, 11.0), (6.7, 8.4), (-0.4, -0.22), "huelle2", feld=1.6)
r.b((-0.2, 11.0), (8.4, 8.42), (-0.4, -0.22), "stahl", True)
r.b((11.0, 11.02), (6.7, 8.4), (-0.4, -0.22), "stahl", True)
for u in (0.8, 4.2, 7.6, 10.4):
    r.b((u - 0.05, u + 0.05), (6.7, 8.4), (-0.22, 0.0), "stahl")
    r.b((u - 0.14, u + 0.14), (6.7, 8.4), (0.0, 0.04), "stahl")
r.kasten((0.0, 11.0), (0.0, 6.5), (0.0, 3.4), "innen", {"links": [(2.6, 3.8, 0.9, 2.1)]}, vorn=0.45)
r.m("f_tank", 3.4, 1.35, 1.65, 180)
for u in (2.4, 4.4):
    r.m("wr_tankbock", u, 1.35, 0.45, 0)
r.an("in_pumpe", "hinten", 8.4)
r.rohr([(5.5, 1.35, 1.65), (6.6, 1.35, 1.65), (6.6, 0.5, 0.65), (7.8, 0.5, 0.65)], 0.1, "sprit")
r.rohr([(6.6, 1.35, 1.65), (6.6, 6.0, 1.65), (6.6, 7.5, 1.65), (9.0, 7.5, 1.65), (10.9, 7.5, 1.65)], 0.09, "sprit")
r.m("f_ventil", 8.7, 7.5, 1.65, 0)
for k in range(70):
    a, b, c = random.gauss(0, 1.0), random.gauss(0, 0.9), random.gauss(0, 0.55)
    r.k(6.6 + a, 3.4 + b, 1.75 + c, random.choice((0.035, 0.05, 0.07, 0.1)), "#d2503f")
r.k(8.9, 2.4, 2.2, 0.24, "#4f8fe8")
r.k(8.9, 2.4, 2.2, 0.27, "#6fb0ff")
r.m("schott_rahmen", 11.0, 3.3, 1.2, 0)
r.m("k_kabinentuer", 11.0, 3.3, 0.98, 0)
r.b((10.9, 11.1), (0.0, 2.3), (0.0, 0.45), "innen"); r.b((10.9, 11.1), (4.3, 6.5), (0.0, 0.45), "innen")
r.b((10.9, 11.1), (0.0, 2.3), (0.45, 0.47), "stahl", True); r.b((10.9, 11.1), (4.3, 6.5), (0.45, 0.47), "stahl", True)
r.an("f_verteiler", "hinten", 10.2, 1.9)
r.rohr([(10.1, 0.12, 2.5), (10.1, 0.12, 3.2), (1.0, 0.12, 3.2)], 0.05)
r.an("regal", "links", 5.3)
r.figur("jung", 1.5, 5.3, 1.9, -70)
r.weg("A", [(-1.0, 4.2, 1.0), (0.4, 3.9, 1.2), (1.6, 6.4, 0.5), (3.6, 7.8, 0.7), (8.3, 7.7, 1.55)])
r.weg("B", [(-1.0, 3.4, 1.9), (0.9, 3.4, 2.0), (3.6, 3.8, 2.7), (6.1, 3.5, 2.0)])
r.weg("C", [(-1.0, 2.5, 1.0), (1.0, 3.2, 1.0), (4.8, 5.6, 0.6), (8.4, 5.2, 0.9), (10.8, 3.6, 1.1)])
r.schnitt("A", [(1.2, 6.5, 0.0), (2.0, 6.5, 0.0), (2.0, 6.5, 0.45), (1.2, 6.5, 0.45)])
r.hindernis(1, 6.6, 1.5, 1.7, 40, -190)
r.hindernis(2, 7.6, 4.3, 1.5, 60, 190)
r.hindernis(3, 11.0, 3.3, 2.2, 90, -60)
r.schild(8.9, 2.4, 2.3, 60, -170, "ruhige Flamme")
r.schild(8.7, 7.5, 1.9, -90, 230, "Ventil")
raum("2_funkenflug", raum=r, nr=2, titel="Funkenflug", art="Feuer", ort="Heck, Pumpenraum", box=((-0.9, 11.6), (0.0, 8.4), (-0.4, 3.4)),
     unter="Der Raum hängt voller Treibstofftropfen. Dein wichtigstes Werkzeug ist eine Zündquelle.",
     ziel="Durch die verklemmte Tür zum Frachtraum, ohne den Raum in Brand zu setzen. Oder mit.",
     hindernisse=[("Das Leck", "Am Abzweig hinter dem Tank tritt Treibstoff aus. Solange die Pumpe drückt, kommt immer mehr."),
                  ("Schwebende Tropfen", "Sie treiben mit jedem Luftzug. Schneidstrahl, Fackel und jede Flamme zünden sie, und Feuer springt von Tropfen zu Tropfen."),
                  ("Verklemmte Tür", "Hält 520 N. Schneiden wäre leicht, aber nicht hier.")],
     folge="Brennen die Kabel an der Rückwand durch, fehlt im Frachtraum (3) der Strom für den Kran. Ist der Tank leer, bringt er nur noch ein Drittel.",
     bauen="Raum und Leck. Tropfen, Flammen, Ventil und Flicken gibt es schon.",
     spur="Zettel am Tank: „Tropft nur, wenn man hinsieht.“",
     wege=[("A", "Ventil zu", "MPK", 2, "Durch die Seitenwand in den Zwischenraum, Ventil mit B schließen, das Rohr mit der Schlauchkupplung flicken. Danach ist Schneiden wieder sicher.", "ein Umweg. Was schon schwebt, bleibt gefährlich."),
           ("B", "Ausbrennen", "MPK", 3, "Fackel hineinwerfen und sofort zurück in den Gang. In stiller Luft erstickt die Flamme nach neun Sekunden, am Leck brennt sie weiter, bis der Tank leer ist.", "der Treibstoff und alle Kabel im Raum."),
           ("C", "Ohne Funken", "M", 4, "Schneider aus. An den Tropfen vorbei zur Tür, Hinterpfoten an die Wand und reißen. Frei schwebend reicht die Kraft nicht.", "keine Hilfe vom Strahl. Pip und Mokka sind zu leicht.")])

# ==========================================================================================================
# 3  Masse
# ==========================================================================================================
r = Raum()
r.kasten((0.0, 14.5), (0.0, 8.0), (0.0, 5.0), "lade", {"links": [(3.0, 4.6, 0.2, 2.2)]})
r.b((14.4, 14.6), (0.0, 2.6), (0.0, 0.5), "lade"); r.b((14.4, 14.6), (0.0, 2.6), (0.5, 0.52), "stahl", True)
r.b((14.4, 14.6), (4.7, 8.0), (0.0, 0.5), "lade"); r.b((14.4, 14.6), (4.7, 8.0), (0.5, 0.52), "stahl", True)
r.m("schott_rahmen", 14.5, 3.65, 1.2, 0)
for w in (1.8, 5.6):
    r.b((11.3, 13.9), (w - 0.12, w + 0.12), (0.0, 0.45), "stahl")
r.m("ct_container_gelb", 12.6, 3.7, 1.76, 90)
r.m("ct_container_blau", 5.0, 1.5, 1.3, 0)
r.m("ct_container_rot", 4.9, 1.6, 3.95, 4)
r.m("frachtcontainer", 7.0, 6.2, 1.6, 25, 14, 9)
r.m("frachtcontainer", 3.4, 7.0, 0.62, 80)
for w in (2.2, 5.2):
    r.m("schwerkraftplatte", 10.2, w, 0.07, 0)
r.rohr([(10.2, 1.3, 0.06), (10.2, 0.12, 0.06), (10.2, 0.12, 2.0)], 0.05)
r.an("f_verteiler", "hinten", 10.2, 2.6)
r.an("f_akkubank", "links", 6.4)
r.an("s_armsteuerung", "links", 1.6)
r.m("batteriekern", 2.3, 5.2, 1.6, 30, 20, 0)
r.b((8.3, 10.1), (0.0, 0.3), (4.3, 4.7), "stahl")
r.m("arm_sockel", 9.2, 0.75, 4.5, -90, 0, 90)
r.rohr([(9.2, 1.1, 4.5), (9.3, 3.0, 4.9), (9.7, 4.4, 4.0)], 0.17, "#e07a2c")
r.m("bs_greifklaue", 9.7, 4.5, 3.3, 0, 0, 0, 0.55)
r.m("l_zurrschiene", 7.6, 0.1, 1.2, -90)
r.figur("anzug", 1.7, 4.0, 1.5, -90)
r.figur("jung", 10.6, 7.3, 0.35, -90)
for w in (1.4, 6.2):
    r.pfeil((12.6, w, 4.4), (12.6, w, 3.35), (90, 90, 110))
r.weg("A", [(-1.0, 3.0, 1.5), (4.4, 3.7, 1.1), (8.6, 3.6, 0.7), (10.0, 3.7, 0.4), (10.9, 3.4, 1.6)])
r.weg("B", [(-1.0, 4.4, 1.7), (2.1, 4.9, 1.7), (0.9, 6.3, 1.5), (1.5, 3.6, 1.8), (0.75, 1.8, 1.2)])
r.weg("C", [(-1.0, 3.6, 2.2), (6.0, 4.4, 2.4), (10.4, 4.1, 2.0), (12.6, 4.0, 1.9), (15.4, 3.8, 1.6)], (2,))
r.weg("D", [(-1.0, 4.9, 0.5), (5.0, 7.5, 0.4), (10.2, 6.6, 0.25), (12.4, 4.4, 0.22), (15.4, 4.2, 0.6)], (3,))
r.schnitt("C", [(11.28, 3.4, 1.2), (11.28, 4.7, 1.2), (11.28, 4.7, 2.6), (11.28, 3.4, 2.6)])
r.hindernis(1, 12.6, 5.0, 3.06, 60, -120)
r.hindernis(2, 10.2, 5.2, 0.14, -60, 160)
r.hindernis(3, 9.25, 2.2, 4.75, -90, -110)
r.schild(12.6, 6.7, 0.25, 60, 190, "Spalt 45 cm")
raum("3_schwerfracht", raum=r, nr=3, titel="Schwerfracht", art="Masse", ort="Heck, Frachtraum", box=((-0.9, 15.4), (0.0, 8.0), (-0.2, 5.0)),
     unter="Ein Container steht vor dem Ausgang, und zwei Schwerkraftplatten halten ihn am Boden.",
     ziel="Am gelben Container vorbei in den Gang nach vorn. Heil bringt er beim Händler am meisten.",
     hindernisse=[("Der Container", "Sechs Meter Stahl quer vor der Tür. Einmal in Fahrt, bremst ihn nichts mehr."),
                  ("Schwerkraftplatten", "Sie ziehen alles nach unten, auch dich. Der Kran trägt dagegen an."),
                  ("Kran ohne Strom", "Die Akkubank an der Wand hat Platz für einen Batteriekern. Einer treibt durch den Raum.")],
     folge="Der Batteriekern im Kran fehlt vielleicht dem eigenen Schiff. Ein aufgeschnittener Container ist nur noch Bruch wert.",
     bauen="Raum mit Tor und Kran. Container, Platten und Greifarm gibt es schon.",
     spur="Aufkleber am Container: „Nicht stapeln.“ Er steht im Stapel.",
     wege=[("A", "Schwerelos", "MK", 2, "Platten am Gerät ausschalten oder ihr Kabel kappen. Dann mit beiden Beinen vom Boden abdrücken und den Container langsam wegschieben.", "Auch alles andere schwebt los."),
           ("B", "Mit dem Kran", "MPK", 3, "Batteriekern fangen und einstecken, am Pult B drücken, Container greifen und zur Seite setzen.", "Zeit. Dafür bleibt die Fracht heil."),
           ("C", "Mittendurch", "MPK", 2, "Zwei Rechtecke in die Längswände schneiden und durch den Container klettern.", "Die Ladung ist angeschnitten und fast wertlos."),
           ("D", "Unten durch", "PK", 3, "Der Container steht auf Kufen. Pip braucht 40 cm, Mokka 44, und 45 sind da.", "Beute muss draußen bleiben.")])

# ==========================================================================================================
# 4  Enge
# ==========================================================================================================
r = Raum()
r.b((-0.2, 11.5), (7.2, 8.8), (-0.4, -0.22), "huelle2", feld=1.6)
r.b((-0.2, 11.5), (8.8, 8.82), (-0.4, -0.22), "stahl", True)
r.b((11.5, 11.52), (7.2, 8.8), (-0.4, -0.22), "stahl", True)
for u in (0.8, 4.2, 7.6, 10.8):
    r.b((u - 0.05, u + 0.05), (7.2, 8.8), (-0.22, 0.0), "stahl")
    r.b((u - 0.14, u + 0.14), (7.2, 8.8), (0.0, 0.04), "stahl")
r.kasten((0.0, 11.5), (0.0, 7.0), (0.0, 3.4), "klinik", {"links": [(3.4, 4.6, 0.1, 2.1)], "hinten": [(4.6, 9.0, 0.9, 3.4)]}, vorn=0.45)
r.m("asteroid_5", 6.8, 2.6, 2.0, 40, 10, 0, 0.62)
r.m("brocken_1", 5.4, 5.35, 0.75, 30, 0, 0, 0.6)
r.m("wr_blechfetzen_a", 4.5, 0.3, 2.4, -80, 0, 20)
r.m("wr_blechfetzen_b", 9.2, 0.35, 2.2, -100, 0, -15)
r.m("l_spant", 7.6, 5.0, 1.5, 78, 0, 14, 0.75)
r.steh("k_bett", 2.0, 0.65, 90)
r.steh("k_bett", 2.0, 2.4, 90)
r.steh("k_bett", 10.2, 0.8, 80)
r.an("g_kuehlschrank", "links", 6.2)
r.m("k_nachttisch", 3.6, 0.4, 0.3, -90)
r.m("h_sanitasche", 9.8, 4.4, 1.5, 20, 20, 0, 1.6)
r.m("k_nachttisch", 9.4, 5.9, 1.2, 40, 30, 20)
r.steh("spind", 7.9, 6.7, 90)
r.m("schott_rahmen", 11.5, 4.0, 1.2, 0)
r.b((11.4, 11.6), (0.0, 3.0), (0.0, 0.45), "klinik"); r.b((11.4, 11.6), (0.0, 3.0), (0.45, 0.47), "stahl", True)
r.b((11.4, 11.6), (5.0, 7.0), (0.0, 0.45), "klinik"); r.b((11.4, 11.6), (5.0, 7.0), (0.45, 0.47), "stahl", True)
r.figur("jung", 4.9, 6.45, 0.75, -90)
r.figur("anzug", 2.7, 4.4, 1.7, -80)
r.weg("A", [(-1.0, 4.5, 0.7), (2.2, 5.6, 0.8), (5.0, 6.5, 0.45), (8.4, 6.0, 0.6), (12.3, 4.4, 1.0)])
r.weg("B", [(-1.0, 4.0, 1.4), (0.9, 5.0, 1.2), (2.2, 6.9, 0.5), (4.6, 8.1, 0.5), (8.2, 8.1, 0.4), (9.3, 6.7, 0.7), (12.3, 5.0, 0.7)])
r.weg("C", [(-1.0, 3.5, 2.0), (3.0, 3.6, 2.3), (6.6, 3.9, 2.4), (9.4, 3.7, 1.8), (12.3, 3.8, 1.5)], (2,))
r.weg("D", [(-1.0, 3.0, 2.7), (2.4, 1.3, 2.9), (4.3, -1.0, 3.2), (7.0, -1.6, 4.0), (9.4, -0.8, 3.1), (10.3, 1.6, 2.4), (12.3, 3.3, 2.0)], (2, 3))
r.schnitt("B", [(1.6, 7.0, 0.0), (2.6, 7.0, 0.0), (2.6, 7.0, 0.45), (1.6, 7.0, 0.45)])
r.schnitt("B", [(8.6, 7.0, 0.0), (9.6, 7.0, 0.0), (9.6, 7.0, 0.45), (8.6, 7.0, 0.45)])
r.schnitt("C", [(4.75, 3.3, 1.6), (4.75, 4.5, 1.6), (4.95, 4.4, 3.0), (4.95, 3.2, 3.0)])
r.hindernis(1, 6.9, 3.0, 4.3, 40, -110)
r.hindernis(2, 6.4, 6.4, 0.3, -40, 210)
r.hindernis(3, 7.6, 5.0, 2.3, 170, -60)
raum("4_der_stein", raum=r, nr=4, titel="Der Stein", art="Enge", ort="Bug, Krankenstation", box=((-1.0, 12.3), (-1.0, 8.8), (-0.4, 4.4)),
     unter="Ein Brocken hat die Wand durchschlagen und steckt fest. Wer klein ist, kommt vorbei. Wer groß ist, muss umdenken.",
     ziel="Zur Tür auf der anderen Seite. Dahinter liegt der Kühlraum (5).",
     hindernisse=[("Der Brocken", "Rund fünf Meter Fels. Er füllt den Raum bis auf einen Spalt und lässt sich zerschneiden wie alles andere."),
                  ("Der Spalt", "42 cm zwischen Fels und Schrank. Pip braucht 40, Mokka 44, der Marder 60."),
                  ("Der letzte Träger", "Ein geknickter Spant klemmt den Fels fest. Fällt er, treibt der Brocken los, mit allem, was an ihm hängt.")],
     folge="Löst sich der Fels, bleibt ein großes Loch zum All. Das ist auch ein Ausgang: Von hier geht es außen herum zum Ausleger (8).",
     bauen="Raum mit eingekeiltem Fels. Der Schneider kann ihn, aber Dauer und Bildrate bei fünf Metern Fels sind offen.",
     spur="Am Schrank eine Strichliste: „Verschluckte Schrauben: 14“",
     wege=[("A", "Hindurch", "P", 1, "Pip quetscht sich zwischen Fels und Schrank vorbei. Wer den Schrank vorher wegschneidet, macht auch Mokka und dem Marder Platz.", "Große Beute passt hier nicht durch."),
           ("B", "Hinter der Wand", "MPK", 2, "Durch die Seitenwand in den Zwischenraum, am Fels vorbei, hinter ihm wieder herein. Zwei Schnitte, 60 cm genügen.", "zwei Löcher in der Wand."),
           ("C", "Tunnel", "MK", 3, "Einen Kreis in den Fels schneiden und den Kern herausziehen. Den Scanner davor halten: Der Spant darf nicht im Weg liegen.", "Schneiden dauert. Der Kern ist schwer und treibt."),
           ("D", "Außen vorbei", "MK", 4, "Durch den Riss hinaus, am Fels entlang und auf der anderen Seite wieder hinein. Mokka haftet, der Marder springt.", "Wer daneben greift, treibt ab.")])

# ==========================================================================================================
# 5  Dunkelheit
# ==========================================================================================================
r = Raum()
random.seed(11)
r.kasten((0.0, 12.5), (0.0, 7.0), (0.0, 3.4), "kalt", {"links": [(2.8, 4.0, 0.9, 2.1)]})
for u in (2.0, 4.1, 6.2):
    r.an("lb_kryolager", "hinten", u)
r.an("hl_regal", "hinten", 9.0)
r.an("os_luftaufbereiter", "links", 5.6)
r.an("f_verteiler", "hinten", 11.2, 1.8)
r.rohr([(11.1, 0.12, 2.4), (11.1, 0.12, 3.15), (7.6, 0.12, 3.15)], 0.055)
r.rohr([(7.0, 0.12, 3.15), (0.2, 0.12, 3.15)], 0.055)
r.rohr([(7.6, 0.12, 3.15), (7.5, 0.3, 2.95), (7.45, 0.45, 2.75)], 0.05); r.rohr([(7.0, 0.12, 3.15), (7.12, 0.32, 3.0), (7.2, 0.4, 2.8)], 0.05)
kisten = ("j_frachtkiste", "j_frachtkiste", "j_munitionskiste", "l_ladung", "mk_eiskern", "j_frachtkiste", "j_gaskanister_leer")
for k in range(46):
    r.m(random.choice([i for i in kisten if i in MASS]), random.uniform(2.2, 10.6), random.uniform(1.4, 6.5), random.uniform(0.4, 3.0), random.uniform(0, 360), random.uniform(0, 360), random.uniform(0, 360), random.uniform(0.8, 1.25))
r.m("navcomputer", 9.6, 4.4, 2.1, 30, 20, 0)
r.b((12.4, 12.6), (0.0, 7.0), (0.0, 0.5), "kalt"); r.b((12.4, 12.6), (0.0, 7.0), (0.5, 0.52), "stahl", True)
for u, w, h in ((1.2, 4.6, 2.2), (6.7, 5.6, 1.1), (10.9, 5.4, 1.6)):
    r.m("v_leuchtfackel", u, w, h, 0, 40, 30, 1.6); r.k(u, w, h + 0.12, 0.09, "#ffd9a0")
r.figur("jung", 1.7, 5.9, 1.5, -80)
r.figur("anzug", 1.4, 2.5, 1.6, -85)
r.pfeil((3.0, 5.7, 1.0), (4.6, 5.8, 1.0)); r.pfeil((8.0, 5.9, 1.1), (9.6, 5.9, 1.3))
r.weg("A", [(-1.0, 2.9, 1.9), (2.4, 1.3, 2.4), (5.4, 1.0, 2.9), (7.1, 0.8, 2.8), (8.6, 2.6, 2.6), (9.4, 4.1, 2.3)])
r.weg("B", [(-1.0, 3.6, 1.4), (1.6, 4.3, 1.7), (4.6, 5.4, 1.2), (7.6, 6.1, 1.1), (10.6, 5.6, 1.4), (9.9, 4.7, 1.9)])
r.weg("C", [(-1.0, 4.3, 0.9), (2.0, 6.5, 0.7), (6.2, 6.8, 0.5), (8.8, 5.6, 1.0), (9.5, 4.8, 1.8)])
r.weg("D", [(-1.0, 3.3, 2.6), (0.5, 4.4, 2.6), (1.2, 5.3, 2.1)])
r.hindernis(1, 7.3, 0.4, 3.0, 40, -120)
r.hindernis(2, 5.2, 3.6, 2.6, -60, -230)
r.hindernis(3, 9.6, 4.4, 2.3, 180, -170)
r.schild(1.0, 5.6, 2.5, -90, 120, "Luftaufbereiter")
raum("5_blind", raum=r, nr=5, titel="Blind", art="Dunkelheit", ort="Bug, Kühlraum", box=((-1.0, 12.7), (0.0, 7.0), (-0.2, 3.4)),
     dunkel=[((1.2, 4.6, 2.2), 1.7), ((6.7, 5.6, 1.1), 1.5), ((10.9, 5.4, 1.6), 1.7), ((9.6, 4.4, 2.1), 0.9), ((7.3, 0.4, 2.9), 0.7)],
     unter="Kein Licht, und ein ganzer Kühlraum voll treibender Kisten. In einer davon steckt der Navigationscomputer.",
     ziel="Den Navigationscomputer finden und heil hinausbringen.",
     hindernisse=[("Kabel gerissen", "Der Verteiler hat Strom, aber die Lampen hängen hinter der Bruchstelle."),
                  ("Treibgut", "Fast fünfzig Kisten. Jeder Stoß schiebt die nächsten an, und nach einer Minute sieht alles anders aus."),
                  ("Verwechselbar", "Von außen sind die Kisten gleich. Der Scanner zeigt, in welcher etwas Dichtes steckt.")],
     folge="Am selben Kabel hängt die Tür in Raum 6. Gibt es hier Licht, wacht dort die Automatik auf. Bleibt es dunkel, steht die Tür still.",
     bauen="Raum mit Treibgut. Fackeln, Scanner, Luftzug und Gehör gibt es schon.",
     spur="Auf jeder dritten Kiste: „Nicht die hier. Okoro“",
     wege=[("A", "Licht machen", "MPK", 2, "An der Wand entlang zur Bruchstelle tasten und die Drahtspule ansetzen. Dann in Ruhe suchen.", "Raum 6 wird wach."),
           ("B", "Fackeln treiben lassen", "MPK", 2, "Magnesiumfackeln schwimmen mit dem Luftzug. Sie zeigen den Weg und die Lücken zwischen den Kisten.", "45 Sekunden je Fackel, höchstens drei."),
           ("C", "Hinhören", "P", 1, "Pip hört wertvolle Teile bis neun Meter weit und fliegt im Dunkeln direkt darauf zu.", "allein mit einem Modul von 9 kg, so schwer wie Pip selbst."),
           ("D", "Durchpusten", "MPK", 3, "Luftaufbereiter auf „hoch“ stellen. Der Luftzug schiebt das Treibgut nach hinten, vorn wird es frei.", "Hinten drängt sich alles. Der Computer auch.")])

# ==========================================================================================================
# 6  Logik
# ==========================================================================================================
r = Raum()
r.kasten((0.0, 12.5), (0.0, 6.4), (0.0, 3.3), "warm", {"links": [(2.6, 3.8, 0.5, 2.3)]}, vorn=0.45)
r.b((-0.2, 12.5), (6.6, 8.2), (-0.4, -0.22), "huelle2", feld=1.6)
r.b((-0.2, 12.5), (8.2, 8.22), (-0.4, -0.22), "stahl", True); r.b((12.5, 12.52), (6.6, 8.2), (-0.4, -0.22), "stahl", True)
for u in (0.8, 4.2, 7.6, 11.0):
    r.b((u - 0.05, u + 0.05), (6.6, 8.2), (-0.22, 0.0), "stahl"); r.b((u - 0.14, u + 0.14), (6.6, 8.2), (0.0, 0.04), "stahl")
for a, b in ((0.0, 2.1), (4.3, 6.4)):   # Zwischenwand, halb weggeschnitten
    r.b((7.3, 7.5), (a, b), (0.0, 1.0), "warm"); r.b((7.3, 7.5), (a, b), (1.0, 1.02), "stahl", True)
    r.b((7.3, 7.5), (b, b + 0.01), (0.0, 1.0), "stahl", True)
r.m("lu_schottrahmen", 7.4, 3.2, 1.15, 0)
r.m("lu_schott", 7.4, 2.55, 1.12, 0)
r.m("lu_schott", 7.4, 3.85, 1.12, 180)
r.an("rt_nebenrechner", "hinten", 2.6)
r.m("rt_fuehler_bewegung", 7.15, 3.2, 2.55, 180)
r.m("rt_warnleuchte", 7.4, 4.5, 2.5, 0)
r.rohr([(7.15, 3.2, 2.7), (7.15, 0.12, 2.9), (2.7, 0.12, 2.9), (2.7, 0.12, 1.7)], 0.05)
r.an("rt_paneel_kabel", "hinten", 5.4, 2.9)
r.rohr([(7.4, 3.8, 2.4), (7.4, 7.3, 0.6), (10.6, 7.3, 0.6), (12.4, 7.3, 0.6)], 0.05)
r.m("k_eimer", 5.9, 3.7, 1.5, 0, 50, 30)
r.m("stuhl", 4.6, 1.4, 0.9, 30, 40, 0)
r.an("g_leitplatz", "hinten", 10.2)
r.an("spind", "hinten", 11.9)
r.steh("g_rundtisch", 10.2, 4.6)
r.figur("schneckenkatze", 3.6, 3.7, 1.25, -90)
r.zone([(7.1, 3.2, 2.55), (2.2, 1.4, 0.0), (2.2, 5.0, 0.0)], (214, 60, 50), 0.22)
r.zone([(7.1, 3.2, 0.0), (2.2, 1.4, 0.0), (2.2, 5.0, 0.0)], (214, 60, 50), 0.22)
r.weg("A", [(-1.0, 2.8, 1.8), (0.9, 2.0, 1.6), (2.0, 1.2, 1.4)])
r.weg("B", [(-1.0, 3.3, 1.3), (3.0, 3.2, 1.2), (7.4, 3.2, 1.1), (9.3, 3.4, 1.1)])
r.weg("C", [(-1.0, 2.6, 2.6), (2.8, 0.7, 2.9), (4.9, 0.5, 2.9)])
r.weg("D", [(-1.0, 4.0, 0.8), (1.2, 5.2, 0.8), (3.0, 6.7, 0.6), (5.0, 7.7, 0.4), (7.1, 7.5, 0.75)])
r.schnitt("D", [(2.5, 6.4, 0.0), (3.5, 6.4, 0.0), (3.5, 6.4, 0.45), (2.5, 6.4, 0.45)])
r.hindernis(1, 7.1, 3.2, 2.65, 30, -140)
r.hindernis(2, 5.9, 3.7, 1.6, -150, -170)
r.hindernis(3, 7.4, 3.9, 0.3, 90, 130)
r.schild(2.6, 0.5, 1.8, 60, -190, "Automatikrechner")
raum("6_wer_zuckt", raum=r, nr=6, titel="Wer zuckt, verliert", art="Logik", ort="Bug, Automatikraum", box=((-1.0, 12.7), (0.0, 8.2), (-0.4, 3.3)),
     unter="Die Tür schließt, sobald sich davor etwas bewegt. Sie gehorcht einer Regel, und Regeln kann man lesen.",
     ziel="Durch die Tür in den Leitstand, von dort geht es zur Brücke.",
     hindernisse=[("Der Fühler", "Er sieht alles vor der Tür, was schneller als 0,3 m/s ist. Auch dich."),
                  ("Der treibende Eimer", "Er dreht vor dem Fühler seine Runden und hält die Tür geschlossen, lange bevor du kommst."),
                  ("Die Tür", "Zwei schwere Flügel. Ohne Strom bleiben sie genau dort stehen, wo sie gerade sind.")],
     folge="Eine umgeschriebene Regel bleibt. Wer sie umdreht, hat später auch auf dem Rückweg mit voller Beute freie Bahn.",
     bauen="Raum mit Tür. Rechner, Fühler, Warnleuchte und Türregel sind fertig, aber noch nicht im Spiel erprobt.",
     spur="Regel 1 heißt am Bildschirm: „Käse schützen“",
     wege=[("A", "Regel umschreiben", "MPK", 2, "Am Automatikrechner lesen: „Wenn Bewegung, dann Tür zu.“ Löschen, ausschalten oder umdrehen.", "nichts, wenn man die Regel versteht."),
           ("B", "Ganz langsam", "MPK", 3, "Erst den Eimer wegfangen, dann ohne Düse unter 0,3 m/s hindurchtreiben. Mokka kriecht sowieso so langsam.", "Geduld. Einmal zucken, und sie geht zu."),
           ("C", "Fühler blind machen", "MPK", 1, "Das Paneel an der Rückwand lösen und das Kabel des Fühlers kappen. Die Regel ruht, die Tür bleibt offen.", "Rechner und Fühler sind danach stumm."),
           ("D", "Im richtigen Moment", "MP", 4, "Im Zwischenraum das Stromkabel der Tür finden. Kappen, solange sie offen steht: Dann bleibt sie so.", "Kappt man zu spät, bleibt sie zu, und man muss schneiden.")])

# ==========================================================================================================
# 7  Haushalten
# ==========================================================================================================
r = Raum()
r.kasten((0.0, 13.0), (0.0, 6.6), (0.0, 3.4), "innen", {"links": [(2.8, 4.0, 0.5, 2.3)]})
r.an("eb_akkubank", "hinten", 1.9)
r.an("f_verteiler", "hinten", 4.2, 1.7)
r.an("f_wasseraufbereiter", "hinten", 5.9)
r.an("eb_wasseraufbereiter", "hinten", 7.8)
r.an("f_reaktorpult", "links", 5.5)
r.steh("g1_steuercomputer", 6.2, 5.9, 90)
for a, b in ((0.0, 2.2), (4.4, 6.6)):
    r.b((9.3, 9.5), (a, b), (0.0, 1.0), "innen"); r.b((9.3, 9.5), (a, b), (1.0, 1.02), "stahl", True); r.b((9.3, 9.5), (b, b + 0.01), (0.0, 1.0), "stahl", True)
r.m("lu_schottrahmen", 9.4, 3.3, 1.15, 0)
r.m("lu_schott", 9.4, 2.87, 1.12, 0)
r.m("lu_schott", 9.4, 3.73, 1.12, 180)
r.rohr([(2.3, 0.35, 1.9), (2.3, 0.12, 2.9), (9.4, 0.12, 2.9), (9.4, 2.9, 2.6)], 0.05)
for u in (4.1, 5.9, 7.8):
    r.rohr([(u, 0.12, 2.9), (u, 0.16, 2.35)], 0.045)
r.rohr([(0.1, 0.12, 0.35), (4.5, 0.12, 0.35)], 0.055); r.rohr([(5.0, 0.12, 0.35), (8.9, 0.12, 0.35), (8.9, 0.12, 2.9)], 0.055)
r.rohr([(4.5, 0.12, 0.35), (4.62, 0.3, 0.5)], 0.05); r.rohr([(5.0, 0.12, 0.35), (4.9, 0.34, 0.45)], 0.05)
r.an("s_ueberkopf", "hinten", 11.4, 2.4)
r.steh("g_leitstuhl", 11.3, 3.4, 180)
r.steh("s_steuerpult", 12.3, 3.4, 180)
r.figur("anzug", 3.4, 4.4, 1.6, -60)
r.weg("A", [(-1.0, 3.0, 1.9), (3.0, 2.6, 1.7), (5.9, 1.7, 1.4), (7.7, 1.9, 1.4), (8.6, 3.1, 1.4), (10.7, 3.3, 1.3)])
r.weg("B", [(-1.0, 3.8, 1.2), (2.4, 3.4, 0.9), (4.7, 1.0, 0.6), (7.4, 3.6, 0.9), (10.7, 3.8, 0.9)])
r.weg("C", [(-1.0, 4.4, 0.6), (4.0, 6.2, 0.7), (8.4, 6.0, 0.7), (10.7, 5.6, 0.8)])
r.weg("D", [(-1.0, 3.4, 2.7), (0.2, 4.6, 2.2), (1.2, 5.5, 1.5)])
r.schnitt("C", [(9.28, 4.9, 0.1), (9.28, 6.2, 0.1), (9.28, 6.2, 0.95), (9.28, 4.9, 0.95)])
r.hindernis(1, 1.9, 0.6, 1.9, -30, -150)
r.hindernis(2, 7.0, 0.7, 2.2, 60, -200)
r.hindernis(3, 9.4, 3.3, 2.3, 130, -90)
r.schild(4.75, 0.3, 0.5, 40, -530, "Bruch im Kabel aus Raum 1")
raum("7_haushalten", raum=r, nr=7, titel="Fünfundzwanzig Kilowatt", art="Energie", ort="Turm, Schleuse zur Brücke", box=((-1.0, 13.1), (0.0, 6.6), (-0.2, 3.4)),
     unter="Die Schleuse braucht nur 3 kW. Doch die selbst gebaute Akkubank liefert 25, und fast alles davon ist vergeben.",
     ziel="Die Schleuse öffnen, bevor die Akkubank leer ist. Dahinter liegt die Brücke, und von dort geht es hinaus zum Ausleger (8).",
     hindernisse=[("Schwache Akkubank", "25 kW, und nach zweieinhalb Minuten Volllast ist sie leer. Eigenbau: Sie setzt ab und zu aus."),
                  ("Zwei Wasseraufbereiter", "Beide laufen auf „hoch“, zusammen 22 kW. Mit dem Verteiler bleibt 1 kW übrig, und Wasser geht vor Türen."),
                  ("Die Schleuse", "Reicht der Strom nicht, fällt sie vor dem Wasser aus. Dann bleibt sie zu.")],
     folge="Kommt der Strom aus Raum 1, laufen Brücke und Ausleger (8) dauerhaft. Mit der Akkubank allein geht nach der Tür das Licht aus.",
     bauen="Raum und Schleuse. Lastabwurf, Akkubank und Einstellungen gibt es, die Schleuse ist noch nicht im Spiel erprobt.",
     spur="Neben dem Schalter: „Erst denken, dann duschen.“",
     wege=[("A", "Sparen", "MPK", 2, "Einen Aufbereiter mit B auf „niedrig“ stellen: 3 statt 12 kW. Jetzt reicht es für die Schleuse, sie fährt auf.", "Das Wasser wird knapp."),
           ("B", "Leitung flicken", "MPK", 3, "Die Bruchstelle am Boden mit der Drahtspule verbinden. Kommt Strom aus Raum 1, ist der Mangel vorbei.", "Raum 1 muss gelöst sein, und zwar mit heilem Kabel."),
           ("C", "Wand auf", "MPK", 1, "Neben der Schleuse durch die Zwischenwand schneiden. Geht immer.", "Darin läuft das Lichtkabel der Brücke. Es wird dunkel."),
           ("D", "Reaktor auf Zeit", "MPK", 4, "Am Pult ohne Kühlwasser starten. Gedrosselt hält er 80 Sekunden, normal 40, unter voller Last 27.", "Danach ist er überhitzt und erst einmal aus.")])

# ==========================================================================================================
# 8  Statik
# ==========================================================================================================
r = Raum()
r.b((0.0, 0.25), (-0.6, 6.4), (-2.4, 3.6), "huelle", feld=1.6)
r.b((0.0, 0.25), (-0.6, 6.4), (3.6, 3.62), "stahl", True); r.b((0.0, 0.25), (6.4, 6.42), (-2.4, 3.62), "stahl", True)
r.m("luke_rahmen", 0.3, 5.0, 0.9, 0)
for w in (1.6, 3.6):   # zwei Gurte oben und unten, Diagonalen
    for h in (0.0, 1.9):
        r.b((1.0, 13.0), (w - 0.09, w + 0.09), (h - 0.09, h + 0.09), "stahl")
    for k in range(6):
        u = 1.2 + k * 1.95
        r.rohr([(u, w, 0.0 if k % 2 else 1.9), (u + 1.95, w, 1.9 if k % 2 else 0.0)], 0.055, "stahl")
for k in range(7):
    u = 1.2 + k * 1.95
    for h in (0.0, 1.9):
        r.rohr([(u, 1.6, h), (u, 3.6, h)], 0.055, "stahl")
r.m("f_halter_96", 0.7, 1.6, 0.0, 0, 90, 0, 0.9); r.m("f_halter_96", 0.7, 3.6, 0.0, 0, 90, 0, 0.9)
r.m("wr_spantbruch", 0.9, 1.6, 1.9, 0, 0, 0, 0.55); r.m("wr_spantbruch", 0.9, 3.6, 1.9, 0, 0, 0, 0.55)
for u in (3.0, 6.9):
    r.m("tk_steg", u, 2.6, 2.45, 0)
r.rohr([(0.2, 4.15, 0.3), (6.0, 4.15, 0.3), (12.4, 4.15, 0.3)], 0.1, "sprit")
r.m("sensorturm", 12.3, 2.6, 2.6, 0, 90, 0, 0.75)
r.m("vm_parabol", 14.3, 2.6, 1.0, 180, 0, 0, 0.8)
r.m("c_antennenreihe", 9.6, 2.6, 2.8, 90)
r.m("bordcomputer", 11.0, 2.6, 0.75, 180)
r.m("s_staunetz", 11.0, 1.7, 0.8, 90)
r.m("truemmer_2", 5.6, 5.6, -1.5, 30, 20, 10, 0.6)
r.figur("schneckenkatze", 7.6, 2.6, -0.35, -90, 0, 180)
r.figur("anzug", 8.6, 3.2, 2.85, -90)
r.weg("A", [(1.0, 5.6, 1.3), (2.8, 4.3, 3.0), (6.8, 2.9, 3.1), (10.0, 2.9, 2.3), (10.9, 2.7, 1.3), (8.2, 4.7, 1.8), (2.6, 5.6, 1.0)])
r.weg("B", [(1.0, 4.6, -1.2), (0.95, 3.5, -0.6), (0.85, 1.9, -0.6)])
r.weg("C", [(2.4, 6.2, -1.5), (4.2, 3.6, -0.8), (8.6, 2.7, -0.7), (10.6, 2.6, -0.4)])
r.schnitt("B", [(1.05, 1.25, -0.35), (1.05, 3.95, -0.35), (1.05, 3.95, 0.35), (1.05, 1.25, 0.35)])
r.schnitt("A", [(10.4, 2.1, 0.0), (10.4, 3.1, 0.0), (10.4, 3.1, 1.4), (10.4, 2.1, 1.4)])
r.hindernis(1, 0.7, 3.6, 0.45, 40, -260)
r.hindernis(2, 6.0, 4.15, 0.35, -40, 170)
r.hindernis(3, 10.6, 2.6, -0.1, 60, 230)
r.schild(11.0, 2.6, 1.3, 120, -330, "Bordcomputer")
raum("8_am_letzten_halter", raum=r, nr=8, titel="Am letzten Halter", art="Statik", ort="Turm, Ausleger vor der Brücke", box=((-0.1, 15.3), (-0.6, 6.4), (-2.4, 5.0)),
     unter="Der Bordcomputer hängt draußen an einem Ausleger. Der wiederum hängt nur noch an zwei Halterungen.",
     ziel="Den Bordcomputer bergen. Mit ihm öffnet sich das Ende der Geschichte.",
     hindernisse=[("Zwei von vier Halterungen", "Oben sind sie abgerissen. Was keinen Weg mehr zum Rumpf hat, löst sich, mit allem, was daran sitzt. Auch mit dir."),
                  ("Die Treibstoffleitung", "Sie läuft am Ausleger entlang und steht unter Druck. Ein falscher Schnitt wird zum Triebwerk."),
                  ("Nichts dahinter", "Wer hier den Halt verliert, treibt ins All. Pip und der Marder haben Düsen, aber keinen zweiten Versuch.")],
     folge="Treibt der Ausleger mitsamt Computer davon, ist er nicht verloren: Dann beginnt die Suche im Orbit.",
     bauen="Ausleger mit eigener Statik. Außerdem braucht der Bordcomputer ein Gewicht: Bis 27 kg trägt ihn auch Mokka.",
     spur="In den Träger geritzt: „Hält. Meistens.“",
     wege=[("A", "Von außen nach innen", "MPK", 3, "Über den Steg bis zum Ende. Computer freischneiden, dann zurück. Die beiden Halterungen fasst man nicht an.", "Es dauert, und man trägt die Beute über den Abgrund."),
           ("B", "Alles auf einmal", "MPK", 2, "Vom Rumpf aus beide Halterungen trennen. Der ganze Ausleger treibt ab, der Greifarm des Frachters fängt ihn.", "Hält nur noch eine Seite, kann er herumschwingen."),
           ("C", "Kopfüber", "K", 2, "Mokka haftet an der Unterseite, weit weg von Leitung und Steg, und schneidet von unten.", "Sie ist langsam und trägt höchstens 27 kg am Gestell.")])

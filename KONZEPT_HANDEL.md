# Händlerschiffe, Erde und Wasser

Stand 27.12.2026. Entscheidungen des Spielleiters und was dazu gebaut wird. Ideen von Codex: `docs/HAENDLERSCHIFFE_IDEEN.md`.

## Welche Händler

- **Alteisenmann** (Schrotthändler, 32 m): ja, zuerst. Offene Sortiermulden zwischen Magnetbügeln, lose **Fangnetze** voller Teile am Rumpf (das gefällt), Auslagen mit kleinen Stasefeldern, Preisschilder, Funkwerbung, Eichplaketten.
- **Kolonialwaren** (fliegender Laden, 24 m): ja, aber echter **Ramsch**, dessen Nutzen im Handel liegt und der für den Spieler höchstens Spielzeug ist. Beispiele: Ramschmagazin mit zwei Seiten, Sofortbildkamera, die blitzt und ein Bild druckt.
- **Wassertränker, Blumenkahn, Wanderbasar, Heizöl-Hanne, Erzschwalbe**: später.
- **Teilebörse, Pfandleiher, Sonntagsfund**: weggelassen, erst einmal. Der Pfandleiher bleibt Inspiration.

## Erde

Erde ist ein eigenes Material. Beim Zerschneiden zerbröselt sie ins Nichts: einfachste Lösung, die Bruchstücke werden nach kurzer Zeit mit Staub gelöscht. Modelle: `ut_erdbrocken`, `ut_erdbrocken_gross`, `ut_erdsack`.

## Wasser

Wasser gehört dazu, im Behälter vereinfacht simuliert. Regeln der Umsetzung: Effizienz zuerst, stimmiges Aussehen, bedienbar für den Spieler.
- Im Behälter: ein **Pegel** (ein Wert), keine Teilchen. Anzeige über Sichtglas und Pegelskala.
- Wird der Behälter aufgeschnitten, treten **wenige Wasserblasen** (Kugeln) aus, schweben in Mikroschwerkraft und verschmelzen bei Berührung.
- Blasen lassen sich **einsaugen** (Saugdüse), durch **Sichtrohre** schicken (man sieht sie wandern) und an Zielorten **aufnehmen** (Tank, Auffangbecken, Pflanzen, Wasseraufbereiter).
- Modelle: `ut_wasserblase_klein/gross`, `ut_wassertank_sichtglas`, `ut_sichtrohr_gerade/bogen`, `ut_saugduese`, `ut_auffangbecken`, `ut_wasserventil_hand`.

## Aufträge bei Codex

`auftraege/klein/10_handel_a.txt` (Alteisenmann-Teile), `11_handel_b.txt` (Kolonialwaren-Teile), `12_stoffe.txt` (Erde und Wasser). Danach: Plan und Risszeichnung der beiden Schiffe, dann das Verhalten (Erde bröselt, Wasserblasen, Saugen, Sichtrohre, Handelswaage, Fangnetze).

## Gebaut (27.12.2026)

- 34 Teile von Codex, gebacken: `models/ut_handel_a.gd` (Alteisenmann, 11), `ut_handel_b.gd` (Kolonialwaren, 12), `ut_stoffe.gd` (Erde und Wasser, 11).
- Die losen Teile im Fangnetz (`ut_fangnetz_voll`) bleiben absichtlich lose: Der Teileprüfer meldet dort ein schwebendes Stück, das ist gewollt.
- Pläne `tools/plan_haendler.py` (Alteisenmann 34 m, Kolonialwaren 24 m), Blatt `docs/bilder/haendler_riss.png`. Im Schnitt sieht man die Klapptheke und die Markise von Kolonialwaren nicht, sie hängen auf der abgeschnittenen Bordseite.
- Spielideen (32 Questitems, 50 weiße Items, 22 Rätsel): `docs/SPIELIDEEN.md`.

## Fangnetz in der Physik (gebaut)

`world/fangnetz.gd` (`Fangnetz.anlegen(level, netzmodell, lokale_mitte, halbe_Kanten)`), Probe `tools/fangnetzprobe.gd`. Kein Seil, keine Teilchen: ein Quader am Netzmodell.
- Lose Teile im Beutel werden gedämpft und von einer weichen Netzhaut gehalten. Hereinfliegendes bis 4 m/s wird gefangen.
- Der Spieler kann ein Teil herausziehen, wenn er es hält und 0,45 m aus dem Netz holt.
- Ist das Netzmodell zerschnitten (Anteil unter 75 %) oder entfernt, ist das Netz offen und gibt alles frei.
- Gemessen: alle drei Teile bleiben im Beutel, ein Teil mit 2,5 m/s aus 3 m Entfernung bleibt hängen, nach dem Schnitt fliegen alle drei weg.
- Noch nicht in einem Schiff angehängt: Die Händlerschiffe sind noch kein Ort im Spiel.

## Erde und Wasser (gebaut)

`world/stoffe.gd`, in jedem Level über `Level.handgeraete()` angehängt. Probe `tools/stoffprobe2.gd`.
- **Erde** (`ut_erd...`): alles Abgeschnittene oder Angeschnittene schrumpft und löst sich nach etwa einer Sekunde in Staub auf. Gemessen: ein Brocken ergibt 2 Stücke, nach 3 s ist nichts mehr da.
- **Wasser:** Tank (`ut_wassertank_sichtglas`) hat nur einen Pegel (Meta `pegel`, Liter, Standard 50 von 100). Zerschnitten läuft er genau einmal aus, auch wenn zwei Stücke entstehen: wenige Blasen (klein 4 l, groß 12 l). Gemessen: 50 Liter Pegel ergeben 50 Liter in Blasen.
- **Verschmelzen:** Blasen, die sich berühren, werden eine, die Größe wächst mit dem Volumen.
- **Aufnehmen:** Tank und Auffangbecken (`ut_auffangbecken`, 60 l) nehmen Blasen in 0,7 m Abstand auf. Gemessen: 48 von 50 Litern landen im Becken.
- **Saugdüse** (`ut_saugduese` in der Hand, B gehalten): zieht Blasen im Kegel an und saugt sie ein. Steht die Spitze an einem Sichtrohr (`ut_sichtrohr_*`), wandert die Blase sichtbar durch die Rohrkette und kommt am Ende ins nächste Ziel. Ohne Rohr bleibt das Wasser in der Düse (bis 30 l) und wird an einem Ziel entleert. Gemessen: 4 Liter durch zwei Sichtrohre ins Becken.
- **Nicht von Hand gespielt.** Die Düse wurde in der Probe über die Funktionen gesteuert, nicht über den Spieler. Der Wasserstand im Tankmodell selbst ändert sich nicht sichtbar (das Modell hat eine feste Füllung).

## Offen

Verhalten für Erde und Wasser, Waage, Preise und Funkwerbung sind noch nicht gebaut, bisher nur Konzept und Aufträge.

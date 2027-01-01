# Cargocrawler: Technik

## Engine: Godot 4.4.1

- **Physik:** Jolt ist eingebaut. Der Marder braucht vor allem saubere Kräfte und schnelle Tastabfragen, beides ist da.
- **Dein Rechner:** Ryzen 3700U, Vega 10 und 8 GB RAM. Godot startet in Sekunden, der Unity-Editor wäre hier zäh.
- **Alles ist Text:** Szenen, Skripte und Modelle entstehen im Code. Deshalb können Claude und Codex parallel daran arbeiten.
- **Nachteil:** GDScript ist langsamer als C#. Die einzige rechenintensive Stelle sind bisher die Kabel. Reicht das nicht mehr, wandert dieser Teil in eine C++-Erweiterung.

## Der Player

Brust (34 kg) und Becken (26 kg) sind echte Starrkörper mit Gelenk. Alles andere arbeitet mit Kräften darauf.

| Baustein | Was er tut |
|---|---|
| Absicht | Tasten ergeben nur eine Wunschgeschwindigkeit. Ohne Taste bleibt der Impuls erhalten. |
| Wahrnehmung | Tastet voraus (Aufprall), quer (Wände, Röhrenmitte) und nach Öffnungen. |
| Gliedmaßen | Jede ist frei, schwingt, hat Halt, trägt oder schiebt etwas weg. Mit Halt erzeugt sie Kraft und Gegenkraft. |
| Düse | 3,2 m/s², die Beine schaffen 13 m/s². Tempo kommt also von den Wänden. |
| Landung | Vor einer Wand bremst er, dreht die Pfoten hin und federt ab. |
| Spannung | Harte Stöße machen ihn kurz schlaff, danach fängt er sich. |
| Schwanz | Elf simulierte Punkte, schwingt gegen Drehungen und hilft beim Wenden. |
| Taille | Weiche Grenzen (`_waist` in `player/player.gd`): ab 35° Beugen, 30° Seite, 25° Verdrehen wächst ein gedämpftes Gegenmoment, bei 90°/80°/65° ist es kräftig. Gleich große Gegenmomente auf Brust und Becken, der Drehimpuls bleibt. Die Grenzen sind unabhängig von der Spannung. |
| Pfoten | Freie Pfoten haben eine weiche Reichweite (ab 80 % Armlänge Feder und Bremse). Die Stützkraft einer Pfote wird nach dem Aufsetzen über 0,07 s eingeblendet und nach dem Loslassen ausgeblendet, damit das Becken nicht anschlägt. |

Stellschrauben stehen oben in `player/player.gd`.

**Alle Figuren bewegen sich wie der Marder in der ersten Version** (`386a12a`, vom User so gewünscht, mit allen Eigenheiten): `Player.v1` schaltet Taillengrenzen, weiche Reichweite, Überblenden der Stützkraft, Körpergefühl, Griff um die Kante, Schwanzglättung und Regung ab. Sie können sich also verknoten, die Schnauze taucht in Wände, die Pfoten schweben etwas über der Fläche und hängen in Fahrt hinter Gehaltenem (`tools/haltprobe.gd` meldet das als Fehler). Nicht reparieren. Ausgenommen sind Rucksack, Schneider und Abreißen. Pip und Mokka behalten ihre Eigenschaften: Gewicht, Tempo, Kraft, Haften, Lauschen, stärkeres Bremsen und Festhalten mit X. `-- neubewegt` zeigt zum Vergleich die Schichten, die hier folgen.

**Gang** (`player/gang.gd`): Auf der Bewegung der ersten Version sitzt ein Säugetiergang. Der Körper hält eine Höhe, aus der die Pfoten wirklich stehen (vorher schwebte der Marder auf Zehenspitzen, Pip und Mokka flogen über dem Boden). Gestreckte Beine schleifen nach (`Limb.schleif`) und werden flach vorgezogen, beim Anlaufen duckt er sich, dann wächst der Schub, das Becken folgt der Brust verzögert, Rücken und Hüfte arbeiten mit den Beinen. Tritte, die er weder sieht noch gerade gesehen hat, machen ihn rückwärts, bei schnellen Wenden und beim Flächenwechsel unsicher (`unsicher`): kürzere Schritte, Antippen und Nachsetzen, Ohren zurück, ein Blick zur Pfote. Vor Gefahr, beim Bremsen und Schneiden (`dringend`) und in oder vor der Enge (`frei`) tritt alles zurück, sonst kommt er schlechter durch Löcher: nach Änderungen `tools/lochprobe.gd` laufen lassen. Werte je Figur in `WERTE`: Marder muskulös und trainiert, Pip jung, sportlich, flink, Mokka aufgeweckt und tänzerisch mit Klebepfoten. Die Beine folgen einem Takt (`TAKT`, Platz jedes Beins, langsam und schnell): Marder Kreuzgang und Mardersprung, Pip Trab und Hüpfer, Mokka Schritt-Schritt-Pause. Er richtet sich an den Schritten selbst aus und verschiebt ein Bein höchstens um 0,08 s. `-- ohnetakt` schaltet nur ihn ab, `-- ohnegang` zeigt die reine erste Version.

**Greiffeld** (nur Pip, `wesen.greiffeld` in `models/figur_jung.gd`, 0,8 m): Findet eine Pfote keine Fläche, setzt sie auf Luft, wenn dahinter in Feldweite eine Fläche liegt (`Limb.luft` = Abstand bis dorthin). Der Halt hängt an dieser Fläche und gibt nur die halbe Kraft (`FELD_KRAFT`), die Gegenkraft geht in sie hinein. Er bleibt auf seiner Höhe (`schwebt`), Stürze federt das Feld ab. Ist der Weg versperrt, zielt er auf eine Öffnung, schneidet er, zerrt Sog quer, hält er sich mit X fest oder hängt er an einem Teil, trägt es nicht (`_feld_frei`), sonst hielte es ihn vor Löchern fest. Mit Last in den Pfoten hält es seine Höhe nicht. Zeichnung: `player/greiffeld.gd`, leuchtende Pfoten in Schichten bis zur Fläche, ein Zeichenaufruf. `-- ohnefeld` schaltet es ab, Prüfung: `tools/feldprobe.gd -- jung`.

**Gemüt** (`player/gemuet.gd`, Versuch): Fünf Zustände (neutral, neugierig, frierend, schockiert, panisch) und vier Schlüsselposen je Schrittfolge (gesammelt, Abdruck, gestreckt, Landung), über Federn je Figur gezeichnet. Wirkt nur auf `PlayerView`: Körper, Pfoten und Kräfte bleiben gleich. Auslöser: harter Stoß oder Funke (Schock), Trudeln ohne Halt, drohender Aufprall, Feststecken und wiederholter Schreck (Panik), ausströmendes Gas (Frieren), Ruhe oder ein loses Teil in der Nähe (Neugier). Eine Temperatur kennt das Spiel nicht. Andere können `view.gemuet.erschrecken(0..1)` rufen. An im Bewegungsparcours (1 bis 5 hält einen Zustand fest, 0 von selbst, G aus), sonst nur mit `-- gemuet`; `-- ohnegemuet` schaltet es ab. Werte in `HALTUNG`, Eigenheiten der Figuren in `ART`.

**Bewegungsparcours** (`parcours/parcours.tscn`, eigene Szene ohne Spielstand): Marder schiebt eine 260-kg-Kiste, Pip schlüpft durch 0,42-m-Rohre, Mokka haftet gegen 22 m/s² Sturm, danach springen alle über drei Inseln ins Ziel. Zeit, Strafsekunden für harte Stöße, Bestzeit je Figur in `user://parcours.cfg`. Start: `godot --path . res://parcours/parcours.tscn -- [jung|schneckenkatze]`, Prüfung: `tools/parcoursprobe.gd -- FIGUR [weg=FIGUR] [renn]`.

**Körpergefühl** (`player/koerpergefuehl.gd`): Der Marder kennt seine Glieder als Kapseln. Ellbogen und Knie drehen sich gefedert zur freien Seite, Pfoten weichen Nachbarn aus, und Halt quer über ein anderes Glied zählt weniger. Vor einer Wand spreizt er die Pfoten (`fang`), klemmt etwas länger als 0,16 s, lässt er los und setzt neu an (`_entwirren`). Die Schnauze bleibt vor der Wand, im Stillstand sieht er sich um, die Lampe folgt weiter dem Ziel. `-- ohnegefuehl` schaltet es zum Vergleichen ab.

**Regung** (`player/regung.gd`): Leben nur in der Zeichnung, die Physik merkt davon nichts. Zehen spreizen sich vor dem Aufsetzen, der Ballen kommt zuerst auf, beim Abstoß hebt sich die Ferse. Der Shader biegt dafür alles vor dem Zehengelenk (`zehen`, `zeh_ort`), auch das Fell darauf. Schultern und Hüften gehen beim Greifen mit und geben unter Last nach, die Taille streckt und staucht sich. Freie Pfoten legen sich dicht über einer Fläche an. Jede Figur hat eigene Werte in `WERTE`: Marder satt, Pip schnell mit Nachschwingen, Mokka weich. Eine neue Figur ohne Eintrag bleibt steif. `-- ohneregung` schaltet es ab.

**Fell** (`player/fell.gd`, `player/fell.gdshader`, Schwanz in `player/tail.gdshader`): Über jeder Fellfläche liegen 4 bis 11 Schichten desselben Netzes in einem Zeichenaufruf, ab 7 m keine. Je Körperteil schwingt eine gedämpfte Feder gegen die Beschleunigung. Schwerkraftplatten ziehen das Fell in ihre Richtung, Sog und Lecks lassen es flattern (`Forces`). Nahe stromführenden Geräten und Leitungen sträubt es sich, auch durch Wände, am stärksten an offenen Enden (`strom_nah` fragt `Netz`). Voll geladen springt beim nächsten Tritt ein harmloser Funke über. `-- ohnefell` schaltet es ab.

**Figuren:** `player/figure.gd` kennt alle Figuren (`ALLE`), F3 öffnet die Auswahl (`player/auswahl.gd`): drei Karten mit lebender Vorschau, Werten und Aufgabe. Gewechselt wird nur, wo der neue Körper Platz hat (`platz_fuer`). `-- jung`, `-- schneckenkatze` oder `-- tier` startet damit. Der Marder besteht aus `models/marder_kopf.gd` und `models/marder_anzug_fein.gd` (baut auf `models/marder_anzug.gd` auf), Pip der Fennek aus `models/figur_jung.gd`, Mokka die Schneckenkatze aus `models/figur_schneckenkatze.gd`. Ellbogen und Knie sind eigene Stoffkugeln (`beuge_arm`, `beuge_knie`), beim Tragen zeigt die Ansicht die zugreifende Pfote (`griff_l`, `griff_r`). Fell erkennt der Shader am Leuchten 0,011, Stoff an der Rauheit um 0,85.

**Körperbau** (`player/koerperbau.gd`): Der Controller hat keine festen Körpermaße. `Koerperbau` nennt Gewicht, Kapseln, Gelenke, Gliedlängen, Kopf, Schwanz, Düse und das Wesen (Tempo, Kraft, Haftung, Wendigkeit). Reichweite, Stand, Bremsweg, Haltwahl, Tragen, Kamera und Fell ergeben sich daraus. Die Vorgaben sind der Marder. Eine neue Figur bringt `ids()`, `build(id)` und `bau()` in einer Modelldatei mit und kommt in `ALLE`. `Player.verwandeln()` wechselt den Körper im laufenden Spiel. Gewicht zählt: Pip wiegt 10 kg und zieht mit höchstens 125 N, der Marder mit rund 970 N. Pip muss also schneiden, was der Marder abreißt.

## Spielstand

`speicher.gd` schreibt `user://spielstand.res`: genau das, was auch einen Ortswechsel überlebt (`FELDER`). `Speicher.tor(self)` steht am Anfang jeder Spielszene, dann ist die alte Szene schon weg und hat alles gemerkt. Schließen ist ein Ortswechsel an denselben Ort. Neuer Zustand: eine Zeile in `FELDER`, Zeitstempel in `_uhren`. Prüfprogramme und Läufe ohne Fenster lesen und schreiben nichts, außer mit `-- speicher=DATEI`. Prüfen: `tools/speicherprobe.gd` (zwei Läufe, Aufruf in der Datei).

## Triebwerksstrahlen

`world/strahl.gd` (`Strahl`) und `world/strahl.gdshader`: eine Hülle um die Strahlachse (-Z), Form und Helligkeit im Shader aus Umgebungsdruck und Schub. Ein Netz für alle Strahlen.

- **Vakuum** (`druck` 0): weitet sich bis aufs Sechsfache, blass und durchscheinend, heller Kern an der Mündung, kein Rauch.
- **Atmosphäre** (`druck` 1): schmal und dicht, fünf Stoßknoten (Mach-Scheiben) auf der Achse, unruhiger Rand. Dazwischen stufenlos. In Luft kommt `world/strahl_flimmern.gdshader` als zweite Hülle dazu (Hitzeflimmern, liest den Bildschirm, wird nur bei `druck` > 0,2 angelegt).
- **Arten** (`Strahl.Art`): `HAUPT` (Schiffstriebwerke, skaliert), `STEUER`, `MARDER` (Hauptdüsen am Rücken), `MARDER_KLEIN` (Steuerdüsen). Neue Art: Eintrag in `ARTEN`.
- **Bedienung:** nur `ziel` setzen (0 bis 1,3). Zünden (Blitz und Zündfront), Aussetzen (`stoerung` 0 bis 1) und Abschalten (kühlt rot ab, `abschalten()` räumt danach auf) ergeben sich daraus. Den Umgebungsdruck setzt `Strahl.umgebung` (Spiel: 0), einzelne Strahlen können `druck` überschreiben.
- **Eingebaut** in `world/baukasten.gd` und `world/pruefschiff.gd` (`_schub_folgt`) und im Marder (`_jets` in `player/player_view.gd`). Die Kraftwirkung (`Forces.Kind.JET`) ist unverändert.
- **Bilder:** `tools/strahlbild.gd` (Vakuum, Luft, Druckreihe, Zünden bis Abschalten) und `tools/strahlschiff.gd -- ort=bauart_a` (brennendes Schiff), beide mit Fenster, Ausgabe in `shots/`.

## Die Welt

- **Räume** sind Hohlräume in `world/level.gd`. Wo sich zwei berühren, entsteht von selbst eine Öffnung (`world/builder.gd`).
- **Kabelbäume** sind simulierte Punktketten mit Schellen. Der Schneider trennt sie in zwei Hälften, die baumeln (`world/cable.gd`).
- **Schwerkraft und Sog** hängen an echten Bauteilen. Wird das Bauteil abgetrennt oder zerschnitten, ist sein Feld weg (`world/forces.gd`).
- **Module** sitzen an orangen Halterungen. Sind alle durchtrennt, schwebt das Teil frei (`world/loot.gd`). Für das eigene Schiff zählt ein Modul nur, wenn mindestens drei Viertel davon heil sind.
- **Sichtbarkeit** (`world/sight.gd`): Räume werden gezeichnet, wenn sie nah genug verbunden sind. Für draußen verfolgt das Spiel die Sichtlinie der Kamera durch Türen, Fenster und Schnittlöcher. Wände verdecken zusätzlich, was dahinter liegt.

- **Rohre zu den Geräten** (`data/schiffe/NAME_rohre.json`, sieben Schiffe): plant `tools/plan_abzweige.py`. Es umgeht Räume, Türen, Spanten und Technik, wählt die Wand mit dem kürzesten Weg und lässt Strangstücke ohne Verbraucher weg. Im Spiel hängt jedes Gerät am Ende seines Rohrs (`_leitungen`, `_netz` in `world/baukasten.gd`).
- **Leitungen mit gemeinsamem Anfang** werden beim Aufbau ein Stamm mit Abzweigen (`staemme` in `world/baukasten.gd`), damit nie zwei Rohre ineinander liegen.
- **Rohrbündel in den Gängen** (`ROHRE` in `world/level.gd`, Modelle in `models/rohrbruecken.gd`): laufen lückenlos von Schott zu Schott. Ist etwas im Weg, tauchen sie mit `rohr_bogen` in die Wand ab, laufen im Hohlraum weiter (`rohr_innen`, `rohr_steig`) und kommen dahinter wieder heraus. Neue Stücke haben an beiden Enden den Flansch des Bündels, ihre Länge steht in `LAENGE`.
- **Eisregen** (`orbit/eisregen.gd`): Am Eismond wirft der Mond alle 45 bis 85 s Splitter herauf, nach 5 s Warnung rund 12 s lang. Welcher Ort das hat und wie dicht, steht in `orbit/system.gd` (`eisregen`: Pause, Dauer, Splitter je s, Tempo). Splitter sind Punkte mit einem Strahl je Tick, keine Körper, gezeichnet als MultiMesh. Beim Treffer zerspringen sie: Schubs für Figur (höchstens 1,25 m/s je Treffer und 1,9 m/s je Sekunde) und Loses, Reste stecken eine Weile im Blech, Schiffe nehmen keinen Schaden. Im Schiff ist man geschützt. Mit Bot nur, wenn `level.eisregen.immer` gesetzt ist. Prüfung: `tools/eisprobe.gd -- [FIGUR] speicher=user://probe.res [bilder=DATEI.jpg]`.
- **Schiffe von jenseits** (`world/jenseits.gd`): Der Ort `NAME_jenseits` baut den Plan `NAME` und richtet danach an, was in `data/schiffe/NAME_jenseits.json` steht. Es gibt tanker, traeger, bergung, geologe und vermesser. Konzept (`data/jenseits.json`), Modelle (`models/jenseits_rechner.gd`, `models/jenseits_bruch.gd`) und Einrichtung sind von Codex. Belag und Risse liegen im Material (`jenseits*` in `kit/surface.gdshader`, Weltwerte, beim Verlassen wieder null). Lampen folgen je Raum einem Muster, durchtrennte Zuleitungen (`kabelschaden`) flickt die Drahtspule. Falsch angepasste Rechner hängen am Verteiler ihres Raums und tun bei B etwas (`wirkung`: licht, schwere, stoss, kurzschluss, aufwirbeln, waage). `weg` und `schief` entfernen oder verrücken vorhandene Einrichtung. Sie kreisen beim Relais am Rand (`orbit/system.gd`), sonst `Von jenseits starten.cmd` oder F2. Nach Änderungen: `python tools/jenseits_pruefen.py NAME` (Wege frei, nichts ineinander, braucht `tools/jenseitsmasse.gd`) und `tools/jenseitsprobe.gd -- ort=NAME_jenseits speicher=user://probe.res [bilder=ORDNER]`.
- **Unterschlupf** (`world/hideout.gd`): Räume wie im Wrack, ringsum ein Fels, dessen Eingang der Schneider selbst ausgeschnitten hat (`tools/bake_fels.gd`). Die Hinterlassenschaften kommen aus `data/hinterlassenschaften.json`.
- **Crewtrakt** (ebenfalls `world/hideout.gd`): Jeder Container ist ein Raum mit eigener Außenhaut aus Wellblech (`_sheet` in `world/builder.gd`). Fensterzellen heißen `b_f_...`; durch sie sieht man hinaus, ohne dass das ganze Wrack mitgezeichnet wird.
- **Schiffe** (`world/ship.gd`): `world/ship_plans.gd` legt Räume und Rumpfteile fest, `tools/bake_schiffe.gd` höhlt damit die Außenmodelle aus, `world/ship_fit.gd` richtet sie ein. In der Ferne fährt nur ein leichtes Fernbild. In der Nähe übernimmt das echte Schiff, hält an und steht dann wie das Wrack fest.
- **Wrack:** `tools/plan_wrack.py` schreibt den Bauplan nach `data/schiffe/wrack.json` und meldet Überschneidungen, Leitungen ohne Gerät und alles, was ins Gerippe ragt. Jede Sektion ist ein eigener `Rumpf` (`world/rumpf.gd`) mit einer Lage im Raum, deshalb kann der Reaktorturm senkrecht und das Crewdeck quer stehen. Die Zwischenräume heißen `zw_...`, einer je Sektion.
- **Gemeinsames** (`world/baukasten.gd`): Teile, Leitungen, Geräte und Lampen für Wrack und Schiffe. Im Wrack zeichnet je Sektion ein gemeinsames Netz alle Felder und eines alle Träger (`buendeln`). Wird ein Teil geschnitten, fällt es aus dem Bündel.
- **Schiffe mit Gerippe** (`world/werft.gd`): Ein Bauplan aus `data/schiffe` wird zu Spanten, Hüllenfeldern, Raumkästen, Leitungen und Einrichtung. Der Raum dazwischen heißt `zw` und zählt für die Sichtbarkeit als eigener Raum. `world/bauplan.gd` rechnet die Formen, `world/tragwerk.gd` weiß, was woran hängt, `world/netz.gd` verteilt Strom, Treibstoff, Wasser und Daten. Die Spielregeln dazu stehen in [REGELN.md](REGELN.md).
- **Greifarm** (`world/ship_arm.gd`): Gesteuert wird die Klauenmitte, die Gelenkwinkel ergeben sich daraus.

## Der Schnitt

Grundregel: **Alles lässt sich in jedem Winkel zerschneiden**, auch Systeme. Es gibt keine unteilbaren Teile.

- **Strahlbahn** (`world/cutter.gd`): Gezählt wird die Fläche, die der gezogene Strahl überstreicht. Er reicht so weit hinter die getroffene Fläche, wie das Mausrad vorgibt (0,1 bis 2 m, Start 0,5 m).
- **Körper** (`world/slicer.gd`): Ein feines Zellgitter merkt sich, was noch zusammenhängt. Was keine Verbindung mehr hat, wird ein eigenes Teil mit anteiliger Masse, Impuls und geschlossener, glühender Schnittfläche. Angefangene Schnitte bleiben erhalten.
- **Massive Kerne:** Ein Kreis, der nicht durchgeht, löst einen Pfropfen so tief wie der Strahl und hinterlässt einen Krater. Geht er durch, gehören Vorder- und Rückseite zum selben Kern (`_schliessen`, `_boeden`).
- **Lupe:** Spürt das grobe Gitter am Ende eines Zugs nichts, schaut der Schneider rund um den Schnitt noch einmal mit feinem Gitter nach (`lupe`). So fallen auch kleine Kreise aus großen Teilen.
- **Nachgezogene Linien** rasten in der alten Schnittebene ein, sonst entstünden doppelte Schnittflächen (`_einrasten`).
- **Ecken auf der Schnittebene:** Läuft ein Schnitt genau durch die Ecken eines Modells, etwa längs durch ein Rohr, rückt die Ebene um höchstens 0,04 % der Teillänge daneben (`ruecken`).
- **Ineinandersteckende Körper** bekommen jeder seine eigene Schnittfläche, sonst geht die Rechnung beim nächsten Schnitt nicht auf (`fill`).
- **Schnittfuge:** Beide Seiten rücken 6 mm auseinander. Wo zwei Schnittflächen im Winkel aufeinandertreffen, rückt die gemeinsame Kante mit (`_ecken`).
- **Mehrere Züge in der Warteschlange** werden einzeln verrechnet, damit jeder auf fertige Flächen trifft.
- **Wände und Hülle** (`world/wall.gd`): Schließt sich die Schnittlinie, fällt die Platte heraus. Läuft sie um eine Raumecke, gehört zu jeder Wand ein Stück. Ein Stück fällt, sobald es an keiner ungeschnittenen Nachbarwand mehr hängt (`_wandraender`). Kollision, Sonnenlicht und Durchblick passen sich an, und was an der Platte hing, kommt mit.
- **Türen und Rahmen:** Eine Wand mit Tür besteht aus mehreren Rechtecken, ein Stück um die Türecke darf auf allen liegen (`beschneiden`). Die Laibung gilt als durch, wenn der Strahl hinten **oder an ihrer Hinterkante** austritt (`hit`), auch wenn er der Länge nach hindurchschwenkt (`quer`). Schräg geschnittene Löcher sind auch für die Kollision schräg (`kerne`).
- **Lösen:** Ein Bruchstück bleibt ein Bruchstück (`loosen`), auch wenn es noch den Namen des ganzen Teils trägt. Angefangene Schnitte gehen mit. Was an einem herausgetrennten Stück Wand hing und noch berechnet wurde, folgt nach (`_nachzuegler`). Der Schacht einer Luke fällt, sobald ihn keine Wand mehr hält (`_schacht_los`).
- **Kurven** bestehen aus ebenen Stücken. Jedes beginnt genau auf der Ebene des vorigen, sonst bleibt dazwischen eine Stufe offen, an der das Teil hängen bleibt (`_commit`).
- **Systeme** fallen beim Zerschneiden aus: Der Reaktor verliert Licht und Sog, der Tank bläst Gas ab, Lampen gehen aus.
- **Sprengzeug** (`player/sprengzeug.gd`, Versuch): Schnittladung, Splittermine und Blaster. `CutTool.step` legt den Knoten an. Geschnitten wird mit `Cutter.schneiden`, der Schnittkörper steht senkrecht auf der Fläche statt im Blick. Er beginnt vor allem, was unter dem Ring vorsteht (`_vorn`, bis 60 cm). Raumwände, die er nicht glatt durchstößt, bekommen Schlitze (`Cutter.waende_schlitzen`), denn einen fahrenden Strahl gibt es hier nicht. Wandplatten zerspringen erst, wenn sie herausgefallen sind.
- **Schnittformen und Schnitthilfe** (`player/cut_tool.gd`): Rechteck und Kreis liegen auf der Fläche unter dem Fadenkreuz (`_flaeche_dort`: die Richtung, die von neun Stellen die meisten teilen, damit Schrauben und Fasen nicht zählen) und schneiden senkrecht zu ihr, egal wo der Marder steht. Das Schwert liegt im Bild, jeder Punkt ist ein Strahl entlang der Sicht. So ist es auch bei Rechteck und Kreis, wenn sie in der Luft beginnen oder die Fläche flacher als etwa 9 Grad gesehen wird. Beim Schwert beginnt er am Marder und endet nach der Strahllänge. Bei Rechteck und Kreis (`_ab_linie`) beginnt er 10 cm vor der nächsten Stelle, die die Linie berührt, und endet um die eingestellte Tiefe hinter der fernsten Stelle auf dem Teil unter dem Ansatzpunkt; die Linie darf bis `REICHT` (2 m) vor der Schulter liegen. Geschnitten wird alles dazwischen. Zusammen ergeben sie den **Schnittkörper** (`_schnittkoerper`), mit dem Vorschau, Fahrt und Schnitt rechnen. Während der Fahrt trennt der Strahl Kabel, Halterungen und Raumwände. Alle anderen Teile bekommen den Körper am Ende in einem Stück (`Cutter.schneiden`), in ihren eigenen Koordinaten: Rechteck und Kreis stanzen aus (`Slicer.stanzen` kappt jede Gitterverbindung von innen nach außen), das Schwert ist eine einzige Schnittfläche. Treibende Teile und fahrende Rümpfe rechnet `Cutter.mitlauf` heraus. Wer mitten in der Fahrt abbricht, behält den gefahrenen Teil als offenen Schnitt.
- **Tiefenanzeige:** Zählt auch die Wände, an denen das Stück am Rand hängt, etwa die Laibung einer Tür (`_umgebung`, `_tief`). „Geht durch“ heißt: Was der Umriss berührt, fällt heraus.
- **Löcher zählen:** Ein durchlöchertes Teil bekommt viele kleine Kollisionsformen statt einer geschlossenen Hülle. Solange es noch hängt, gilt genau das Netz.
- **Enge:** Ist die Wand näher als der gestreckte Arm, zieht der Marder ihn ein (`reach_to` in `player/player.gd`).
- **Grenzen:** Kreise unter 12 cm Durchmesser lösen sich in großen Teilen nicht. Die Rechnung läuft im Hintergrund und braucht je nach Teil etwa 0,1 bis 3 Sekunden. Höchstens 110 lose Stücke, danach verschwinden die kleinsten. Der ferne Asteroidengürtel ist Kulisse.

## Werkzeuge

- **Abreißen:** `_tug()` in `player/player.gd` misst, wie stark Beine und Düse gegen die Arme ziehen. `_rip()` in `main.gd` vergleicht das mit der Festigkeit aus `GRIP`.
- **Eis** (`kit/eis.gdshaderinc`, Textur `assets/eis.png` aus `tools/eistextur.py`): matt und stilisiert, jede Scholle hat ihre eigene Neigung, dazu Risse und Reif. Welche Modelle es bekommen, steht in `Look.EIS`: 1 nur kaltes Blau im Netz, 2 auch Weiß und große Schollen. `kit/bruch.gd` zerteilt kantige Körper mit Ebenen, daraus entstehen der Eisasteroid (`models/eisasteroid.gd`, Dodekaeder, im Orbit um den Eismond) und die Bruchstücke der Splitter (`models/eissplitter.gd`: `frei()` je Startwert ein Splitter, `bruch()` seine Stücke). Bruchstücke bleiben 45 % ihres Lebens heil, danach sublimieren sie (`orbit/eis.gdshader`, `orbit/dunst.gdshader`). Bilder: `tools/eisbild.gd`.
- **Stofftexturen** (`assets/stoff_a.png`: Blech, Walzstahl, Lack; `assets/stoff_b.png`: Gummi, Gewebe, Fels): erzeugt von `tools/texturen.py` (Codex, Auftrag `auftraege/texturen.txt`). `kit/surface.gdshader` wählt den Stoff aus Metall, Rauheit und Helligkeit im Netz: rau und unmetallisch ist Fels (Abrieb 0), Gummi (dunkel) oder Gewebe (hell). Die Figur bleibt ausgenommen (`stoff` = 0). Vergleich: `tools/stoffprobe.gd`.
- **Touch** (`touch.gd`, Autoload): erscheint beim ersten Tippen, ein echter Mausklick schaltet es ab. Knöpfe schicken dieselben Tasten wie eine Tastatur. Ob die Maus eingefangen ist, fragen alle bei `Maus.modus` (`player/maus.gd`), nie bei `Input.mouse_mode`: Mit Touch gibt es nichts einzufangen. Wer den Stick loslässt, bremst von selbst, außer nach einem Absprung aus dem Sprint. Prüfen: `tools/touchprobe.gd`.
- **Webversion** (`tools/web_bauen.sh`, `webstart.gd`): Der Kern hat 13 MB, die Modelle kommen als `welt1.pck` und `welt2.pck` nach (GitHub erlaubt 100 MB je Datei). Einfacher Renderer ohne Schatten, Leuchteffekt, Spiegelproben und Ruß (`Maus.einfach`, `Maus.sparen`), die Sonne scheint nur, solange man draußen ist. Gemessen auf einer Vega 10: Aufbau 80 bis 140 Sekunden, dann rund 15 Bilder je Sekunde. Prüfen: `node tools/webtest.mjs [Adresse]`, dafür muss `web/` lokal ausgeliefert werden. Veröffentlicht wird auf dem Zweig `gh-pages`.
- **F5-Menü** (`debugmenue.gd`): alle Orte und Pläne als Bilderraster, gebaut in `main.gd` (`_debugmenue()`) und auch im Orbit. Die Bilder liegen in `assets/orte` (`NAME_a.jpg` außen, `NAME_i.jpg` innen) und kommen aus `tools/ortbilder.gd`: neue Orte ergänzt es, umgebaute mit `-- neu NAME`, danach `--import`. Prüfen: `tools/debugprobe.gd`.
- **Schleppnetz** (`player/fischernetz.gd`, Taste 9): 129 Knoten, offen als Verlet-Gewebe, das nur auf Zug hält (rund 2 bis 4 ms je Tick). Mit geschlossener Schlaufe rechnet `_beutel()` die Beute als Gruppe um ihren Schwerpunkt mit Gegenzug am Marder, und `_umhuellen()` legt die Maschen auf ihre Hülle (rund 0,6 ms). Nicht verwechseln mit `world/fangnetz.gd`, den festen Netzen an Schiffen. Beim Ortswechsel ist es wieder eingepackt, gespeichert wird es nicht. Prüfen: `tools/netzprobe.gd`.
- **Bordgeräte** (`world/bordgeraete.gd`): meldet jedes festsitzende `nm_`-Teil als `Netz.Geraet` am Stellwerk an und beim Lösen wieder ab, danach immer `Stellwerk.neu_verdrahtet()`. Je Gerät eine Funktion mit seinem Namen. Der **Kabelschießer** (`player/kabelschiesser.gd`) legt über `verlegen()` je Strang zwei `Netz.Strang` (Strom und Daten) und je Stück ein `Cable`. Gemerkt wird beides in `_stand.anbau[ort]`, der Schnittstand lässt es aus (Metas `geschossen`, `verbaut`). Prüfen: `tools/bordprobe.gd -- ort=pruefschiff plan=messe`, über Speichern und Neustart `tools/etappenprobe.gd` mit `kabel`.
- **Feuer** (`world/feuer.gd`, `world/feuer.gdshader`): verwaltet höchstens 28 Tropfen je Ort, ohne eigene Körper, mit einem Wandstrahl je Tropfen. Jede Flamme hat einen Luftvorrat, den Strömung auffüllt (`_brennen`). Drei Lichter wandern zu den nächsten Flammen. Lecks (`world/leck.gd`) geben Tropfen ab. Brennt ein Leck, übernimmt `world/stichflamme.gd`: ein Blatt um die Strahlachse (`flamme.gdshader`), vier Querschnitte für den Blick von vorn (`flammenkopf.gdshader`), an der Wand drei Lagen (`wandfeuer.gdshader`), deren Reichweite alle 10 Ticks in 16 Richtungen gemessen wird, dazu Ruß als Decal (höchstens 8). Alle teilen sich ein einmal gerechnetes Rauschbild. In Shadern nie die Zeit mal eine Richtung vom Mittelpunkt weg rechnen, das wächst und zerfällt zu Strahlen: zwei Phasen überblenden.
- **Fackeln:** `world/flare.gd`, hängen an gewöhnlichen losen Teilen und treiben deshalb mit jeder Strömung.
- **Beschienene Teilchen:** `kit/schwebstoff.gdshader` über `Fx.belichtet()`. Staub, Nebel und Rauch streuen das Licht der Lampen, statt selbst zu leuchten. Schwebstaub um die Fackel nur in Räumen mit Luft.
- **Einbrand:** `player/einbrand.gd`, Rechenshader in `kit/einbrand_code.gd`, an der Spielkamera. Nur Forward+, wirkt vor Tonwertkurve und Anzeige. Abschalten mit dem Startzusatz `ohneeinbrand`. Bilder: `tools/fackelbild.gd`.
- **Scanner:** `world/scanner.gd` streut Punkte auf jedes Netz (einmal berechnet) und zeichnet sie durch alles hindurch.

## Teilekatalog

`katalog.gd` liest `data/katalog.json`: ein Eintrag je Modulart und je Hersteller Papierfarbe, Tinte und Kleingedrucktes. Die Zeichnungen entstehen im Spiel aus den Modellen in `assets/meshes` (`katalog_form.gdshader`, `katalog_strich.gdshader`).

- **Neues Modul:** Eintrag in `data/katalog.json` anlegen. `marken` sind Hinweise am Schrägbild, angegeben als Anteil der halben Maße von -1 bis 1.
- **Bildschirme:** `GLAS` in `katalog.gd` nennt je Modell Mitte, Neigung und Größe des Glases. Alle Bildschirme teilen sich ein Bild, das nur beim Blättern neu gezeichnet wird. `tools/katalogprobe.gd -- ort=NAME schirm` prüft sie.
- **Preise:** Kasse, Waage und Katalog rechnen mit `wert.gd`, die Zahlen stehen in `data/handel.json`.
- **Datenmodule:** Acht lose Kassetten (`dm_…`), Texte, Fundort und Wirkung in `data/datenmodule.json`, alles Platzhalter. `datenleser.gd` legt sie aus und hängt den Modulleser in die Werkstatt des Unterschlupfs. Eingesetzte stehen in `Ausruestung.hat` und werden damit gespeichert. Was weder steckt noch mitgetragen wird, liegt beim nächsten Besuch wieder an seinem Platz. Neues Modul: Eintrag in der Datei, Modell in `models/datenmodul.gd`, Wirkung in `player/ausruestung.gd` (der Leser hat acht Schächte). Prüfen: `tools/datenprobe.gd`, mit `ort=NAME` nur der Fundort.
- **Orte:** `data/orte.json` ist im laufenden Level nachgezählt. Jeder Eintrag trägt einen Fingerabdruck aus Plan und Preisen. `bash tools/ortsregister.sh` zählt deshalb nur Orte nach, bei denen sich etwas geändert hat, `pruefen` sagt in Sekunden, welche das sind, `alle` zählt alles. Haben sich nur die gemeinsamen Bauskripte geändert, kommt ein Hinweis, `skripte` zählt dann auch das nach. Neue Orte aus `ORTE` in `main.gd` kommen von selbst dazu, ihr Text steht in `data/katalog.json` unter `orte`. Ein Ort, den `main.gd` noch nicht kennt, wird gezählt, aber nicht gezeigt. Bei welchem Ziel ein Schiff kreist, liest der Katalog aus `orbit/system.gd`.
- **Frachtpapiere:** `data/papiere.json`: Ort, Raum, Lage im Raum von 0 bis 1, Text und Ziel. Alle Texte sind Platzhalter.
- **Prüfen:** `tools/katalogprobe.gd` (mit Fenster starten) meldet Geräte ohne Blatt, falschen Bedarf und zu lange Texte. Mit `bilder=ORDNER` speichert es jedes Blatt.

## Zentralcomputer

`zentrale.gd` läuft auf dem Glas des Steuercomputers und bekommt jedes Schiff, dessen Netz ein `Stellwerk` ist. Gerechnet wird nur in `world/stellwerk.gd`. Die Vorschau (`probe`) setzt die neue Stufe, lässt das Stellwerk rechnen und stellt alles zurück, ohne dass Signale nach außen gehen. `bildschirm.gd` ist der gemeinsame Baustein für Katalog und Zentralcomputer: Glas aufs Modell, Kamerafahrt, Maus auf Bildpunkte.

Prüfen: `tools/zentralprobe.gd -- ort=pruefschiff [plan=kutter] [bilder=ORDNER]` spielt jede Einstellung durch und vergleicht die Vorschau mit dem, was dann geschieht.

## Händlerschiffe und Automatik

- **Schiffe:** `tools/plan_kontor.py`, `plan_kraemer.py` und `plan_tauschhof.py`, gemeinsame Bauweisen in `tools/schiffbau_handel.py` (`regal`, `vitrine`, `sockel`, `ware`, `regel`). Leitungen umgehen Möbel von selbst.
- **Laden:** `laden.gd`, Preise in `data/handel.json`. `buch` merkt sich je Händler Schulden, Gutschrift, Barschaft und verkaufte Plätze.
- **Rucksack sehen:** `player/tragesack.gd` zeichnet je Figur einen eigenen (`models/rucksack.gd`, fünf Teile mit Drehpunkt am Ursprung) und lässt Sack, Deckel, Riemen und Anhänger nachschwingen. Eine neue Figur braucht einen Eintrag in `SATZ`, `MASSE`, `OFFEN` und `KOPF`.
- **Einstecken und Herausholen:** `player/stopfgeste.gd` (von Codex) rechnet die Bewegung im Brustraum: Pfote, Ellbogen, Schulter, Blick, Teil und Deckel zu jedem Zeitpunkt. `tragesack.gd` startet sie, `player_view.gd` legt sie mit Gewicht `geste_w` über die normale Haltung. Greift die Pfote mittendrin etwas Neues, geht das Halten vor. Beim Herausholen wiegt das Teil sofort vor der Brust, nur sein Bild ist noch unterwegs. Prüfen: `tools/gestenpruef.gd` (Freiraum und Tempo), `tools/gestenfilm.gd` (Bildfolge), `tools/haltprobe.gd` (sitzt die Pfote am Teil, auch in Fahrt). Neue Fassung bei Codex bestellen: `tools/codex_film.sh`.
- **Seesäcke** (`seesaecke.gd`, `player/seesack.gd`, `models/seesack.gd`): Zusätzliche Last neben dem Rucksack, höchstens einer je Seite, drei Ausführungen. `rucksack.gd` legt sie an und nimmt sie im Gepäck mit (`gepaeck.seesaecke`). Jeder ist ein echter Körper am Gurt: Die Feder zu seinem Platz wächst nicht mit dem Gewicht, deshalb hängt ein voller tiefer, schleppt nach und schwingt aus. Das Gewicht zählt über `ruecken_kg` in `Player.beladen()`. 12 Felder, Teile bis 0,8 m, keine Gewichtsgrenze. In der Enge rutscht er hinter die Figur, bleibt er hängen, rutscht er ab. N steckt ein, holt das Oberste heraus oder wirft um, Umschalt+N wirft ab. Netze neu backen: `tools/bake.gd -- seesack` (die `seesack_*_form.res` danach löschen, nur `h_seesack_*` braucht eine). Prüfung: `tools/seesackprobe.gd -- FIGUR speicher=user://probe.res [bilder=DATEI.png]`.
- **Rucksack spüren:** `Player.beladen()` ist das Gewicht gegen das eigene. Tempo, Sprint, Drehen und Bremsweg hängen daran. Prüfen mit Bildern: `tools/rucksackprobe.gd -- [jung|schneckenkatze] bilder=ORDNER`.
- **Reisen:** `rucksack.gd` packt beim Verlassen eines Orts Beutel und getragenes Teil als Daten in `gepaeck` (`als_daten`, `aus_daten`) und baut sie am Ziel wieder auf. Prüfen: `tools/reiseprobe.gd`.
- **Automatik:** `automat.gd` kommt auf jedes Schiff mit Automatikrechner, Anzeige, Laufschrift oder Warnleuchte. Ein neuer Fühler ist ein Steckbrief mit `fuehler="..."` und ein Zweig in `messen()`, ein neues Bildschirmprogramm eine Stufe im Steckbrief und ein Zweig in `_malen()`.
- **Prüfen:** `tools/handelprobe.gd -- ort=kontor`, Bilder mit `tools/handelbild.gd`.

## Modelle

Alle Modelle bestehen aus Code in `models/`, gebaut mit `kit/mesh_kit.gd`. Vorgaben für neue Teile stehen in `MODELL_VORGABEN.md`.
Nach einer Änderung neu backen (in Git Bash, im Projektordner):

    . tools/env.sh
    "$GODOT" --headless --path . -s tools/bake.gd -- items_a

Offene und stark gewölbte Teile (Cockpit, `truemmer_1` bis `5`, `schubduese`, `reaktor`) brauchen danach `tools/bake_open.gd`. Nach `werft_technik` folgt `tools/bake_werft.gd`. Zum Schluss dreht `tools/bake_wenden.gd` umgestülpte Körper um, sonst bleiben sie beim Schnitt hohl.

Codex läuft hier nur lesend. `tools/codex_job.sh NAME` schickt ihm `auftraege/NAME.txt`, speichert seine Antwort als Modelldatei und prüft sie. `tools/codex_ersetzen.sh NAME` wendet Korrekturen an vorhandenen Modellen an.

### Ein neues Schiff

1. Bauplan schreiben, am einfachsten als Funktion in `tools/plan_risse.py` (der Frachter steht in `tools/plan_bauart_a.py`).
2. `bash tools/codex_job.sh NAME` holt neue Modelle von Codex, `bash tools/codex_plan.sh einrichtung_NAME data/schiffe/NAME_dinge.json` die Einrichtung. Danach backen und `tools/masse.gd` aufrufen.
3. `python tools/plan_pruefen.py NAME` meldet Möbel, die sich überschneiden, hinausragen oder Türen zustellen.
4. `tools/werftprobe.gd -- ort=NAME allgemein` prüft, ob alle Räume erreichbar und versorgt sind.
5. `tools/zeichnung.gd -- blatt2` und danach `python tools/zeichnung.py blatt2` zeichnen das Blatt neu.

`python tools/plan_risse.py` überschreibt die Baupläne, die Einrichtung bleibt.

Haben sich Räume, Einrichtung oder Leitungen geändert, die Rohre neu verlegen: `tools/abzweige.gd -- ort=NAME messen`, dann `python tools/plan_abzweige.py NAME`, dann `tools/abzweige.gd -- ort=NAME anlegen`, zuletzt `tools/abzweigprobe.gd` und `tools/rohrprobe.gd`.

## Tests

- `bash tools/tests.sh`: zehn Bewegungstests (Gang, Schacht, Landung, Kisten, Impuls ...), wenige Sekunden.
- `tools/play.gd`: Ein Bot fliegt den Rundkurs und den Weg zum Crewtrakt, birgt eine Batterie, zeichnet Schnittformen, reißt Teile ab und wirft Fackeln (`rundkurs`, `basis`, `bergen`, `formen`, `reissen`, `fackel` ...).
- `tools/schnittprobe.gd`: Härtetest für den Schneider. Jedes Modell auf neun Arten zerschneiden, ein Stück davon noch einmal, und nachmessen, ob die Stücke geschlossen sind und die Schnittflächen stimmen.
- `tools/rohrprobe.gd -- [ort=NAME]`: Endet ein Rohr im Nichts? Prüft jedes Ende der Bordnetz-Leitungen und Rohrbündel.
- `tools/abzweigprobe.gd -- ort=NAME`: Kappt jedes Rohr zu einem Gerät und flickt es wieder. Es darf nur das eine Gerät ausfallen.
- `tools/schnittorte.gd`: schwierige Stellen im Wrack (`waende`, `huelle`, `technik`, `loses`) und Schnitte mit dem echten Marder (`marder`).
- `tools/formschnitt.gd`: Rechteck, Kreis und Schwert mit dem echten Werkzeug quer über Tür und Wand, feste Fälle oder gewürfelt (`zufall 0 30` rund um die rostige Tür, `raum 0 30` irgendwo im Wrack). Prüft, ob die Form zu Ende gefahren wird und die Fläche danach frei ist.
- `tools/freischnitt.gd`: freies Schneiden mit dem echten Marder an allen Luken und Türen (`versatz=0` bis `3` ergibt jede Schnittart an jeder Luke). Sucht zu große Bruchstücke, Reste ohne Halt und unsichtbare Wände.
- `tools/ueberlappung.gd -- paare | kunst | wand | stoss [ort=NAME] [teil=0/3]`: schneidet dort, wo Teile ineinander stecken, und prüft, ob jedes Stück ganz auf einer Seite liegt und das Material gleich bleibt.
- `tools/loesen.gd -- [ort=NAME] doppelt | teile`: Liegt etwas doppelt am selben Platz? Und bleibt das Material gleich, wenn man jede Sorte zerschneidet und löst?
- `tools/kabelprobe.gd`: Kosten der Kabel an drei Orten, und ob sie nach einem Stoß heil bleiben. Ab 7 m rechnen sie halb so oft, unsichtbare gar nicht.
- `tools/vergleich.gd -- alt=ORDNER MODELL ...`: Vorher-nachher-Bild je Modell, heil und durchgeschnitten, jedes Stück in eigener Farbe (mit Fenster).
- `tools/feuerprobe.gd`: Hält sich das Feuer an seine Regeln? Ersticken, Luftzug, Überspringen, Vakuum, Schwerkraftplatte, Kabel, Leck. Mit `bilder` oder `flammen` (braucht eine Grafikkarte) Fotos nach `.tmp`, `flammen` misst auch die Grafikzeit.
- `tools/test_cut.gd` und `tools/cutplay.gd`: Schnitte in Zufallswinkeln durch einzelne Modelle und 42 Fälle im echten Level.
- `tools/schiffe.gd`: Bahn, Anhalten, Einsteigen, Pult, Greifarm, Ladung und Schaden (`flug`, `bord`, `arm`, `schaden`).
- `tools/wrackprobe.gd`: Wrack (`strom`, `wasser`, `sprit`, `probeschnitt`, `halt`, `gang`). Der Probeschnitt nimmt jede Leitung einzeln heraus und nennt, was ausfällt.
- `tools/werftprobe.gd`: Schiffe mit Gerippe (`rundgang`, `strom`, `sprit`, `flicken`, `pulte`, `struktur`, `allgemein`), `tools/werftbild.gd` macht dort Bilder.
- `tools/ragdollmass.gd`: misst die Bewegung des Marders ohne Fenster (`slalom wand schacht kisten aufprall greifen`): Taillenwinkel, Zittern, Drehbeschleunigung, Pfotensprünge. Mit einem zweiten Argument (`trace`) werden Ausreißer einzeln gedruckt.
- `tools/lochprobe.gd -- FIGUR`: kleinstes Loch, kleinster Schacht mit und ohne Knick, größter Sog, größte Last einer Figur.
- `tools/lastprobe.gd -- FIGUR`: Tempo, Bremsweg, Wende und Aufprall mit leerem bis vollem Rucksack.
- `tools/wegprobe.gd -- ort=ORT masse` nennt je Raum, wie dick man sein darf. Mit `flug FIGUR` fliegt die Figur durch alle Räume und meldet, wo sie festsitzt.
- `tools/posenbild.gd`: Bilder der Figur in acht schwierigen Haltungen (mit Fenster), je drei Ansichten.
- `tools/knotenmass.gd`: misst, wie oft sich Glieder durchdringen und die Schnauze in der Wand steckt (`landen schraeg wenden boden drehen schacht kisten tragen`).
- `tools/modulprobe.gd`, `tools/einbau.gd`, `tools/ergonomie.gd`: Schneidbarkeit jedes Modells, was wo verbaut und was es gelöst wert ist, Bedienung des Schneiders. `tools/moduluebersicht.py` macht daraus die Tabellen in [PRUEFUNG_SCHNEIDER.md](PRUEFUNG_SCHNEIDER.md).
- `tools/formprobe.gd`: Liegt die Kollisionsform am sichtbaren Netz? Sonst schneidet der Strahl in die Luft davor.
- `tools/funde.gd`: Fehler aus Playtests als Prüfung, damit sie nicht wiederkommen.
- `tools/cutshots.gd` und `tools/shots.gd`: Bilder und Bildraten an festen Orten.

## Nächste Ausbaustufen

1. **Zusammenheften.** Teile im Bergenetz mit Heftpunkten verbinden. Masse, Schwerpunkt und Schubrichtung ergeben sich aus den Teilen.
2. **Schläuche und Elektrik.** Baut auf den Kabeln auf: zwei Enden mit Kupplung, dazwischen fließt Strom, Treibstoff oder Kühlmittel.
3. **Bordcomputer.** Zeigt, was angeschlossen ist. Falsch eingestellt heißt: Überhitzung, leere Batterie oder ein Schiff, das sich dreht.
4. **Wrackfeld.** Mit dem eigenen Schiff zum nächsten Wrack.

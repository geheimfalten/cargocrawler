# Konzept: Orbit und Sonnensystem

Stand: 25.12.2026. Das Spiel beginnt hier, im Hangar der Anselm Frey. Der Code liegt in `orbit/`. Turnbeutel, Geld und Verkauf sind angeschlossen.

## Worum es geht

Der Orbit ist ein **Uhrwerk mit Spielregeln, keine Physiksimulation**. Physik gilt nur für das, was man anfasst: Marder, Loses, Schnitte, abgerissene Stücke. Schiffe und große Wracks ziehen auf Ringen um die Feldmitte. Von einem zum anderen zu kommen, ist die Aufgabe: Bahn lesen, vorhalten, springen, landen.

**Vom Autor entschieden:**
- Diese Variante gilt bis auf Weiteres für die Spielentwicklung (25.12.2026).
- Grundtakt vier Minuten, manches ist schneller, manches langsamer, nichts extrem schnell.
- Das Feld darf sich nie beruhigen.
- Nichts verbiegt sich. Es gibt nur harte Schnitte und Brüche, weich sind höchstens Kabel.
- An Bord darf es unordentlich werden.
- Der Schatten des Planeten bringt die Nacht.
- Der Marder rettet sich bei einem Zusammenstoß am besten in ein Loch und schaut zu.
- **Fliegen und Springen (28.12.2026):** Der Orbit ist eine bewegte Masse aus Teilen, und man ist mittendrin. Im Orbit fliegen heißt, sich in dieser Masse weiterzubewegen, nie die Karte zu wechseln. Von Karte zu Karte geht es nur mit dem Sprungantrieb (`KONZEPT_SPRUNG.md`).

Zahlen sind Startwerte zum Ausprobieren.

## Das Uhrwerk

**Drei Ringe** um die Feldmitte. In der Mitte steht das alte Wrack oder ein Wahrzeichen und bewegt sich nicht.

| Ring | Umlauf | Tempo ungefähr |
|---|---|---|
| innen | 3 Minuten | 0,9 bis 1,1 m/s |
| Mitte | 4 Minuten | 1,2 bis 1,5 m/s |
| außen | 6 Minuten | 1,2 bis 1,5 m/s |

- **Schwanken:** Taumeln und Treiben sind reine Gestaltung. Jedes Schiff zeigt seine Luke ungefähr zur Mitte.
- **Gelegenheiten:** War fünf Sekunden nichts in Sprungweite, treibt das nächste passende Schiff heran und bremst vor einem ab. Ist alles weit weg, taucht am Rand ein Trittstein auf.
- **Unruhe:** War es fünf bis zwölf Minuten ruhig, treiben zwei Schiffe aufeinander zu. Wann und wie hart sie sich treffen, ergibt sich daraus. Dazu kommen Rempler, die von selbst entstehen. Ohne Kurs weichen Schiffe einander nur ein wenig aus.
- **Neuer Platz nach jedem Stoß:** Was ein Schiff aus der Bahn schiebt, wird sofort sein neuer Platz im Ring.
- **Die Mitte wird nie gerammt.**
- **Strömung:** Staub, Splitter, lose Trümmer und ein Marder, der danebengesprungen ist, ziehen mit dem Ring mit.

## Zusammenstöße

Die Stärke folgt aus dem Tempo beim Treffen, die Folge aus der Regel.

| Stoß | Folge |
|---|---|
| leicht, unter 0,55 m/s | Rums, Funken, Loses fliegt herum |
| mittel | dazu reißen Lampen und stark Angeschnittenes ab |
| hart, ab 1,05 m/s | dazu fliegen ein bis zwei Platten weg, das leichtere Schiff wechselt den Ring |

- Angeschnittenes bricht zuerst.
- Danach gleiten die Schiffe immer auseinander und können nicht aneinander hängen bleiben.
- In der Ferne ändert ein Stoß nur die Bahn, Schaden entsteht nur in der Nähe.
- Vor einem Aufprall kommt eine Warnung.

## Übersetzen

- Eine Marke zeigt den Vorhaltepunkt für einen Sprung mit normalem Tempo.
- Die **Düse** hat draußen einen kleinen Vorrat (6 m/s). Er füllt sich beim Festhalten in zwei Sekunden, beim Treiben sehr langsam. Draußen schiebt sie nur halb so stark: Der Sprung kommt aus den Beinen, die Düse korrigiert. Die Aufrüstung „Größerer Düsenvorrat“ gilt auch hier.
- Wer danebenspringt, verliert Zeit, stirbt aber nicht.

## Große Wracks

Zehn Stück, gebaut aus 63 Teilen von Codex, etwa 9 bis 26 m groß: Triebwerkssektion, Tankgestell, Rumpfsegment, Wohnring, Kommandobrücke, Landekapsel, Treibhausröhre, Reaktorturm, Hangar mit Beiboot, Containerzug. In die neuen sechs kommt man auf mehreren Wegen hinein, durch Luke, Riss oder offenes Ende. Am Containerzug hängt jeder Container an zwei Konsolen des Trägers: Wer beide abtrennt, hat ihn frei. Jedes Teil ist einzeln schneidbar und hat Anker, an denen es am Nachbarn hängt. Was beim Schneiden keinen Anker mehr hat, treibt davon. In jedem Wrack schwebt mindestens ein wertvolles Modul.

**Bergen:** An jedem großen Wrack sitzen ein bis fünf Teile, die ein Schlepper kauft (`bergung.gd`, 45 bis 520 Cr). Die Liste steht links oben, sobald man am Wrack ist.

1. **Frei machen:** den Halt am Nachbarn wegschneiden, das Teil selbst abschneiden oder es bei einem harten Zusammenstoß abreißen lassen.
2. **Boje setzen:** nah am Teil B drücken. Sie zieht in Blickrichtung. Zeigt sie ins Wrack, bleibt das Teil hängen, noch einmal B richtet sie neu aus.
3. **Verkauft** ist es, wenn seine Mitte 8 m Luft zum Wrack hat.

Bezahlt wird der Anteil, der noch dran ist. Unter 40 % nimmt der Schlepper nichts. Verkauftes fehlt beim nächsten Besuch, nur Gelöstes hängt dann wieder am Wrack. Prüfen: `orbit/bergeprobe.gd`. Direkt am Wrack beginnen: `-- ort=4 bei=zug`.

## Himmel

- **Planetenschatten:** Der Hauptplanet steht fest am Himmel, Sonne und Sterne wandern in vier Minuten einmal herum. Verdeckt der Planet die Sonne, wird es im ganzen Feld dunkel, je nach Größe des Planeten für etwa 25 bis 35 Sekunden, im Asteroidengürtel nur kurz. Beim Übergang wird das Licht rötlich. Ein schwacher Widerschein des Planeten hält die Nacht lesbar.
- **Kein doppeltes Mapdesign:** Kein Weg und kein Rätsel setzt Tag oder Nacht voraus.
- **Staubströmung:** Feiner Staub zeigt, wohin der Ring zieht. Gegen die Sonne leuchtet er auf, auf Reisen werden Striche daraus.

## Das Sonnensystem (Versuch)

Das heutige Feld ist ein Ort von neun. Alle Namen sind Arbeitstitel.

| Ort | Am Himmel | Wahrzeichen in der Mitte |
|---|---|---|
| Gürtel am Ringplaneten | Ringplanet, zwei Monde | leer, die Anselm Frey kreist auf einer äußeren Bahn |
| Orbit um den Eismond | Eismond, dahinter der Ringplanet | Eisfänger |
| Orbit um den Vulkanmond | Vulkanmond, gelber Staub | Schwefelturm |
| Sonnenspiegel | Glutplanet, große Sonne | Spiegel |
| Asteroidengürtel | Zwergplanet | Schürfkahn, dazu fliegende Felsen |
| Relais am Rand | Eisriese, sehr schwache Sonne | Funkrelais |
| Grubenmond | Wüstenplanet | kleiner Mond mit Tagebau und Basis |
| Frostmond | Eisriese | kleiner Mond aus Eis mit Forschungsstation |
| Hohlmond | Ozeanplanet, Felsmond | ausgehöhlter Mond, Basis innen |

**Reisen:** mit dem Sprungantrieb im eigenen Schiff, siehe `KONZEPT_SPRUNG.md`. Der frühere Flug von 24 Sekunden mit fremden Schiffen bringt nur noch Gestrandete ohne eigenes Schiff zum Gürtel zurück.

## Kleine Monde mit Basen

Drei Monde von gut 50 m Durchmesser stehen jeweils in der Mitte ihres Ortes. Die Schiffe kreisen um sie, dafür liegen die Ringe 22 bis 24 m weiter draußen.

**Anziehung zum Mittelpunkt:** Am Boden 0,9 m/s², nach oben schwächer, 15 m über dem Boden ist sie weg. Sie wirkt auf den Marder und alles Lose.
- Oben ist immer vom Mond weg, die Kamera richtet sich danach.
- Ein kurzer Sprung führt nach etwa vier Sekunden wieder hinunter, wer nach oben sprintet, kommt in den Orbit.
- Lässt man auf dem Boden die Tasten los, bleibt der Marder stehen, statt weiterzutreiben.
- Loses fällt und bleibt liegen.
- Mitfahrgelegenheiten halten 14 m über dem Boden, damit sie nicht in Türme fahren.

| Mond | Gelände | Basis |
|---|---|---|
| **Grubenmond** | Krater, Tagebau mit Terrassen, 5 m tief | Schleuse, Knoten, Wohnkuppel mit angefangenem Brettspiel, Werkhalle, Landeplatz, Bohrturm, Förderband, Brecher, Silo |
| **Frostmond** | Eisschollen, 7 m tiefe Spalte mit Steg | Schleuse, Knoten, Wohnkuppel, Labor, drüben das Gewächshaus, Eisbohrer, Landeplatz |
| **Hohlmond** | dicke Schale mit einem großen und zwei kleinen Löchern | innen künstliche Sonne an zwei Streben, vier Häuser und ein Gewächshaus an den Wänden, Landeplatz, Reaktor; außen kleine Station |

- **Im Hohlmond ist man schwerelos.** Das stimmt sogar mit der echten Physik überein: Im Inneren einer Kugelschale hebt sich die Anziehung auf.
- Module haben einheitliche Durchgänge (1,5 x 1,7 m) und lassen sich frei zusammenstecken.
- Alles ist schneidbar, auch der Mondboden. Er besteht aus 80 Schollen. Liegt eine Schnittform über einer Grenze, werden die Schollen darunter vorher eine.
- In den Basen liegen Bohrkerne, Erz, Topfpflanzen, ein Radio und Ähnliches. Die kurzen Sätze dazu sind Entwürfe.
- Gelände, Module, Technik und Einrichtung sind 47 Modelle von Codex.

## Was man dort tut

**Stillgelegte Anlagen:** Auf jedem kleinen Mond steht eine Anlage still. Sie hängt am selben Bordnetz wie die Schiffe. Leitungen liegen offen im Gelände, haben Lücken und lassen sich auch wieder durchschneiden.

| Mond | Was fehlt | Was danach geschieht |
|---|---|---|
| Grubenmond | Batteriekern im Reaktor, eine Lücke in der Stromleitung zum Tagebau | Licht in der Basis, der Bohrturm fördert alle 75 Sekunden einen Erzbrocken (60 Cr) |
| Frostmond | eine Lücke in der Stromleitung über den Steg, eine in der Wasserleitung | der Eisbohrer liefert Eiskerne (35 Cr), das Gewächshaus Pflanzen (45 Cr) |
| Hohlmond | Batteriekern im Reaktor | die künstliche Sonne geht an, das Gewächshaus wächst |

- **Woher der Batteriekern kommt:** Manche große Wracks haben einen, der Händler verkauft ihn für 104 Cr, und im alten Wrack gibt es zwei. Drahtspule und Schlauchkupplung liegen auf den Monden bereit, wo man sie braucht.
- **Warum man zurückkehrt:** Die Anlagen fördern weiter, auch wenn man weg ist, bis der Platz voll ist (vier bis sechs Stück).
- **Ohne Strom** brennt nur Notlicht, im Hohlmond ist es fast dunkel.

**Verkaufen:** Im Heck von Kahn, Schlepper und Tender steht ein Bergekorb. Er zahlt wie das Bergenetz den halben Wert und behält Schiffsteile. Er nimmt nur, was man selbst hineinlegt, keine Ladung, die hineintreibt.

**Die Anselm Frey kreist mit:** Das Spiel beginnt im Hangar des echten Wracks, und das Wrack fliegt selbst auf einer Bahn um den Ringplaneten, samt Unterschlupf (Umlauf 10 Minuten). Innen und außen ziehen die anderen Schiffe vorbei. Man springt ohne Taste und ohne Laden vom Wrack auf ein Schiff und zurück, Schnitte bleiben dabei erhalten. „Dein Schiff“ liegt im Dock und bleibt in der Nähe. Wird die Anselm gerammt, fliegt Loses durch die Räume, bei stärkeren Stößen reißen an der Stelle Hüllenplatten ab. Mit einem Schiff mit Bergekorb (Kahn, Schlepper, Tender) und der Sternenkarte (M) geht es zu den anderen Zielen. Auf dem Weg von der Anselm weg und zu ihr hin wird es kurz dunkel, dann wird umgebaut.

**Andere Schiffe:** Alle betretbaren Schiffe ziehen in voller Größe durch ihre Region. Das, bei dem man ist, steht echt da, mit allen Räumen, Kabeln und Teilen (`feld.im`, `feld.kern`). Hinausfliegen ändert nichts: Man ist im Feld, und das Schiff zieht mit den anderen weiter. Von den übrigen sieht man die Hülle (`orbit/huelle.gd`, gebacken mit `tools/huellen.gd`, nach Änderungen am Rumpf neu backen).

Kommt man auf 9 m an ein anderes Schiff heran und hängt gerade an keinem, wird jenes echt und das vorige zur Hülle (`feld.umstellen`). Bahnen, Wracks, loses Gut, Tempo und Blick bleiben. Der Aufbau hält das Bild an, je nach Schiff und Rechner einige Sekunden, bei der Anselm am längsten. An der Hülle eines Schiffs, bei dem man gerade nicht ist, sieht man Schnitte noch nicht.

Die Sternenkarte zeigt zu jedem Ziel, was man dort betreten kann. Die Verteilung ist ein Vorschlag und steht in `orbit/system.gd`. Schiffe ohne festen Platz (F5) stehen in der Region, in der man gerade ist. Das F5-Menü führt auch zu Kähnen, Wracks, Stationen, Monden und der Morgenpost.

**Mitbewegung:** Im Umkreis von 9 m um jeden Rumpf gilt dessen Bewegung samt Kurven und Drehung. Wer dort ankommt, dem gleicht sich das seitliche Tempo an, der Anflug bleibt. Danach zählt nur der eigene Schwung.

**Loses:** Draußen geben freie Stücke ab 0,55 m Länge und einem Fünftel des Körpergewichts den Pfoten Halt und geben dabei nach. Kleineres nimmt man in die Pfoten. In Räumen wird Loses weiter beiseitegeschoben. Der feine Splitterstaub auf den Ringen ist nur ein Bild.

| Ziel | Schiffe |
|---|---|
| Gürtel am Ringplaneten | Wrack der Anselm Frey (echt, ohne Laden), Dein Schiff im Dock, Kontor |
| Eismond | Krämer, Tanker |
| Vulkanmond | Frachter nach Bauart Anselm |
| Sonnenspiegel | Laborschiff |
| Asteroidengürtel | Tauschhof, Bergungsschiff |
| Relais am Rand | Vermessungsboot |
| Grubenmond | Geologieschiff |
| Frostmond | Containerträger |
| Hohlmond | Prüfschiff |

Im eigenen Schiff legt man am Brückenpult ab.

**Das eigene Schiff:** Sind alle fünf Teile eingebaut und beide Triebwerke gelaufen, ist es im Orbit dabei und liegt nicht mehr im Dock. B führt hinein. Vorn die Kanzel, hinten zwei Düsen, oben der Tank. Nimmt man für eine Reise ein anderes Schiff, fliegt es von selbst hinterher, samt Ladung. Vorher beginnt man wie bisher in einem fremden Schiff. Die Ladung in anderen Schiffen bleibt dann nicht erhalten.

**Was gemerkt wird, bis man das Spiel beendet:** Geld, Beutel, Ladung im eigenen Schiff, mitgenommene Beute und der Zustand der Anlagen. Schnitte im Wrack und in den großen Schiffen, an den kleinen Schiffen auf den Ringen noch nicht. Ohne eigenes Schiff gilt dafür das, in dem man zuletzt war, am Anfang das Startschiff.

## Technische Umsetzung

| Datei in `orbit/` | Aufgabe |
|---|---|
| `uhrwerk.gd` | alle Regeln oben, ohne Szene, lässt sich allein durchrechnen |
| `rumpf.gd` | bewegter Rumpf aus schneidbaren Teilen, Fernbild ab 26 m Abstand, Folgen von Stößen |
| `marder.gd` | Tempo gegenüber dem Schiff statt gegenüber der Welt, Düsenvorrat |
| `schnitt.gd`, `werkzeug.gd`, `spur.gd` | Schneiden an fahrenden Schiffen |
| `wracks.gd` | Bauplan der zehn großen Wracks |
| `bergung.gd` | Teile, die ein Schlepper kauft, und die Bojen, die sie wegziehen |
| `system.gd` | Himmelskörper und Orte, hier kommen neue dazu |
| `monde.gd`, `boden.gd` | kleine Monde: Bauplätze, was wo steht, Anziehung, Gelände in Schollen |
| `beutel.gd` | Turnbeutel ohne das Bergenetz vom Wrack, verkauft wird im Bergekorb |
| `anlagen.gd` | stillgelegte Anlagen, Leitungen, Ware |
| `himmel.gd` und Shader | Planeten, Sonne, Schatten, Staub |
| `karte.gd` | Sternenkarte |
| `sprung.gd`, `sprung.gdshader`, `tunnel.gdshader`, `kristall.gdshader` | Sprungantrieb, Kristallnetz, Datenkarten und Lichtbrechung |
| `probe.gd`, `uhrprobe.gd`, `messen.sh` | Messungen, am besten auf dem Testserver: `bash tools/server.sh 'bash orbit/messen.sh'` |

Die Modelle liegen in `models/gross_a.gd`, `gross_b.gd`, `himmel.gd`, `orte.gd`, `monde.gd`, `mond_basis.gd`, `mond_technik.gd` und `mond_innen.gd`, die Aufträge an Codex in `auftraege/`. Nach `tools/bake.gd -- monde` muss `orbit/schattennetz.gd` laufen: Es backt die groben Netze, mit denen die Monde Schatten werfen.

**Warum Fernbilder nötig sind:** Neun Schiffe mit allen Einzelteilen drückten die Bildrate auf unter die Hälfte. Mit Fernbild kostete die Bewegung im Vergleich zum Stand noch rund 3 Prozent.

**Gemessen am 25.12.2026** (Bildrate auf dem Zielrechner, alles andere auf dem Testserver):

| Prüfung | Ergebnis |
|---|---|
| Bildrate am Ringplaneten, Fenster 1280 x 720 | 60 fps, im schlechtesten Prozent 48, bei sonst ruhigem Rechner |
| Bildrate in Wohnkuppel und Labor der Mondbasen | 60 fps, im schlechtesten Prozent 45 bis 53 |
| Bildrate im Inneren des Hohlmonds | 50 bis 54 fps, im schlechtesten Prozent 36 bis 39 |
| Zusammenstöße, sechs Orte, je 2 bis 3 Stunden | 9 bis 39 pro Stunde, davon 0 bis 5 mittlere und 0 bis 3 harte |
| Längste Pause ohne Stoß | 12 Minuten, auch in der letzten Stunde nicht länger |
| Warten auf eine Mitfahrgelegenheit | im schlimmsten Fall 63 Sekunden |
| Schiffe ineinander | höchstens 35 cm, die Eckpuffer stehen 45 cm vor |
| Schnitt in voller Fahrt | Loch sitzt wie im Stand, am Rumpf und am großen Wrack |
| Marder zwischen zwei Rümpfen | 15 von 15 Mal frei |
| 40 lose Kisten, geschlossener Rumpf | alle bleiben nach 8 Stößen drin, in zehn Sekunden ruhiger Fahrt wandern sie höchstens 14 cm |
| Dasselbe mit harten Stößen | Platten reißen ab, danach fliegen die Kisten hinaus |
| Sprung, nur abstoßen und treiben | 17 von 32 kommen an |
| Sprung, unterwegs nachgesteuert | 32 von 32, die Düse wird dabei bis auf null leer |
| Häuser und Gewächshaus im Hohlmond | alle fünf lassen sich betreten |
| Anlagen auf den drei Monden | laufen nach dem Flicken, stehen nach einem Schnitt, fördern in Abwesenheit |
| Rundreise durch alle neun Orte | je 24 Sekunden, alle Kisten bleiben an Bord |
| Landung aus 9 m Höhe auf den drei Monden | nach 6 bis 7 Sekunden, weich, höchstens 0,4 m/s Stoß |
| Auf dem Mond stehen | in zehn Sekunden höchstens 18 cm Bewegung |
| Weg durch Schleuse und Knoten in die Räume | auf Gruben- und Frostmond frei, auf dem Hohlmond bis in den Knoten |
| Schnitt in den Mondboden | 30 von 30 Brocken lösen sich, nach 2 bis 5 Sekunden, auch auf Schollengrenzen |
| Anflug auf einen Mond | längster Ruck auf dem Server zwischen 0,05 und 0,26 s, mitten im Flug |

## Stufen bis ins Spiel

| | Stufe | Fertig, wenn |
|---|---|---|
| 0 | Prototyp | der Autor hat ihn gespielt und das Springen macht Spaß |
| 1 | Uhrwerk im Spiel | Frachter K-47, Schlepper MU-87 und Bergungskreuz KX-4 fahren auf Ringen um das alte Wrack, ohne anzuhalten |
| 2 | Große Wracks | die vier Wracks sind im Feld, mit Beute und Schaden |
| 3 | Himmel | Planetenschatten und Staub ersetzen das feste Himmelsbild |
| 4 | Schiffe mit Gerippe | sie fahren mit, harte Stöße reißen Hüllenfelder ab |
| 5 | Sonnensystem | erst nach dem Featurelock: Orte mit eigenen Aufgaben |

## Verhältnis zu anderen Vorhaben

- **Featurelock:** Stufe 1 ändert Physik, Schnitt und Steuerung und gehört davor.
- **Anselm Frey:** Sie hat eine eigene Bahn (`orbit/anselm.gd`). Gerechnet wird von ihr aus (`anker` in `orbit/uhrwerk.gd`): Ihre Wände, Kabel und Leitungen bleiben in Weltkoordinaten, Himmel, Ringe und Schiffe bewegen sich um sie. `szene`, `szene_v` und `szene_dw` eines Schiffs gelten in der Welt der Szene, `lage`, `v` und `dw` auf der Bahn.
- **Schiffe mit Gerippe:** Leitungen, Kabel und Halt müssen ihre Lage relativ zum Schiff speichern, bevor sie fahren können. Das betrifft auch `KONZEPT_MODULE.md`.
- **Erste Reise** (`MEILENSTEINE.md`, Vorschlag 3): Die Reise im Prototyp erfüllt ihn weitgehend.

## Offene Punkte

1. Fühlt sich das Springen gut an, oder ist es zu leicht? Bisher haben es nur Testläufe geprüft.
2. Was Reisen kostet, steht in `KONZEPT_SPRUNG.md`: Ladung der Kristalle.
3. Welche der neun Orte braucht die Geschichte, und wie heißen sie?
4. Warum ein Umlauf nur vier Minuten dauert, gehört ebenfalls zur Geschichte.
5. Wer hat auf den Monden gelebt, und warum sind sie weg? Das gehört zur Geschichte.

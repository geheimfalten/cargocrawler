# Cargocrawler: Meilensteine

Stand: 25.12.2026. Der Plan ist freigegeben. Was fertig ist, steht jeweils dabei.

## Reihenfolge

| | Meilenstein | Fertig, wenn |
|---|---|---|
| 0 ✅ | Öffentliches Git | Repository mit Bildern, Anleitung und dieser Liste ist online |
| 1 ✅ | Werkzeuge | Schnittformen, Schnitthilfe, Abreißen, Fackeln und Scanner funktionieren |
| 2 ✅ | Begehbare Schiffe | Alle drei Schiffe lassen sich betreten, beladen und zerschneiden, der Greifarm lässt sich steuern |
| 2b ✅ | Schiffe mit Gerippe | Frachter nach Bauart Anselm und sechs weitere Schiffe sind begehbar, eingerichtet und nach festen Regeln schneidbar |
| 2c ✅ | Wrack mit Gerippe | Die „Anselm Frey“ folgt denselben Regeln, ohne leere Zwischenräume |
| als Nächstes | **Featurelock** | **Physik, Schnitt und Steuerung sind fertig, ab hier nur noch Fehlerbehebung** |
| Vorschlag für 3 | Bordcomputer und erste Reise | Ein beladener Frachter bringt den Marder zu einem zweiten Ort und zurück |
| im Spiel, wird ausgebaut | Orbit | Start des Spiels, siehe KONZEPT_ORBIT.md |
| 4 (Unterschlupf und Crewtrakt stehen) | Unterschlupf und Level, Stufe 1 und 2 | Basis im Asteroiden, Heck und Frachtraum mit Umwegen und Rätseln sind spielbar |
| 5 | Level, Stufe 3 und 4 | Bug, Brücke und das Ende der Geschichte sind spielbar |

Abreißen und Schnittformen greifen in Physik und Schnitt ein, deshalb liegen sie vor dem Featurelock.

Die **Webversion** gibt es seit dem 27.12.2026 wieder, zusätzlich zum Spiel am Desktop: <https://geheimfalten.github.io/cargocrawler/>. Sie beginnt auf der Anselm Frey und lässt sich mit Touch steuern. Maßstab für Entscheidungen bleibt der Desktop.

## 0. Öffentliches Git

- README mit Bildern, Steuerung und Startanleitung, dazu `TECHNIK.md` und diese Liste.
- Offen ist nur noch die Lizenz. Bis dahin sind alle Rechte vorbehalten.
- Commits laufen über die anonyme GitHub-Adresse, damit keine private E-Mail öffentlich wird.

## 1. Werkzeuge ✅

### Schnittformen
Alle Formen benutzen denselben Schneider. Es bleibt also dabei: alles, in jedem Winkel.

| Taste | Form | Bedienung |
|---|---|---|
| 1 | Frei | rechte Maustaste halten und ziehen |
| 2 | Schwert | halten, Maus reißen, loslassen: ein gerader Schnitt in einem Zug |
| 3 | Rechteck | aufziehen, mit Q und E drehen, loslassen |
| 4 | Kreis | aufziehen, loslassen |

Rechteck und Kreis fährt der Arm selbst ab. Das dauert je nach Länge, und so lange hält sich der Marder fest. Das Schwert ist schnell, aber ungenau. Die linke Maustaste bricht das Vorzeichnen ab. Die Form hängt am getroffenen Teil, auch wenn es treibt.

### Schnitthilfe
- Die Schnittlinie liegt vor dem Schnitt als Vorschau auf der Oberfläche.
- Durchgezogen heißt: geht ganz durch. Gestrichelt heißt: zu flach eingestellt. Rot heißt: außer Reichweite.
- Am Fadenkreuz steht, welche Tiefe nötig ist und wie viel ein angeschnittenes Teil noch hält.
- Warnung, wenn hinter der Fläche Tank, Batterie, Reaktor oder Stromkabel liegt, aber nur, wenn der Scanner das vorher gezeigt hat.

### Abreißen
Greifen und wegziehen. Ob etwas nachgibt, entscheidet der Halt:

- Frei schwebend kamen im Test 155 bis 270 N zusammen, mit den Hinterpfoten an der Wand 780 bis 970 N.
- Jede Befestigung hat eine Festigkeit, zum Beispiel Lampe 150 N, Schaltkasten 400 N, Batterie 700 N, Tank 2.000 N (Tabelle `GRIP` in `main.gd`).
- Anschneiden schwächt: Hängt ein Teil nur noch zu einem Fünftel, braucht es auch nur noch ein Fünftel der Kraft. Jede durchtrennte Halterung zählt ebenso.
- Abreißen kostet bei Modulen etwas Wert und reißt Kabel in der Nähe aus den Schellen.

### Magnesiumfackeln
- Taste G. Sie brennen 45 Sekunden, auch im Vakuum. Der Wurf stößt zurück wie jeder andere.
- Sie treiben mit Strömung und Sog und machen beides sichtbar.
- Sie entzünden austretenden Treibstoff.
- Höchstens drei gleichzeitig, die älteste erlischt.

### Scanner „Beam Emittance“
Taste V. Ein runder Ausschnitt in der Bildmitte zeigt, was hinter der Wand liegt: als grüne Punktwolke wie auf einem alten Röhrenschirm. Dichtes Material leuchtet heller.

- Emittanz beschreibt bei echten Teilchenstrahlen, wie stark sie auffächern. Daraus wird die Bedienung: **eng** schaut 9 m tief und scharf, **weit** zeigt viel, aber nur 5 m tief und verrauscht.
- Sichtbar werden Leitungen, Tanks, Möbel und Loses. Angefangene Schnitte und Hohlräume fehlen noch.
- Nahe am laufenden Reaktor überstrahlt das Bild. Wer ihn abschaltet, sieht dort mehr.

## 2. Begehbare Schiffe ✅

Die drei Schiffe nach den Skizzen des Autors fliegen weiter frei durch das Trümmerfeld. Ihre Außenform ist geblieben, innen sind sie ausgehöhlt.

| Schiff | Innen | Hinein |
|---|---|---|
| Frachter K-47 | Kabine, Laderaum mit drei Feldern für je einen Container, Maschinenraum | Seitentor, Dachluke |
| Schlepper MU-87 | Kabine mit zwei Fenstern, Laderaum | Hecktor |
| Bergungskreuz KX-4 | kleine Kabine mit Notkoje | Serviceklappe auf dem Deck |

- Kommt der Marder näher als 24 m, hält der Autopilot an. Das Schiff steht dann fest im Raum, deshalb wackelt an Bord nichts.
- Taste B am **Steuerpult** schaltet den Autopiloten und zeigt, was im Laderaum liegt. An der **Armsteuerung** von Frachter und Schlepper übernimmt sie den Greifarm.
- Fracht reist mit. Wände, Rumpf, Möbel, Scheiben und Arm sind schneidbar. Ein beschädigtes Schiff fliegt nicht mehr weiter.

## 2b. Schiffe mit Gerippe ✅

Anlass war die Frage des Autors nach den leeren Zwischenräumen. Jetzt gibt es einen Baukasten mit festen Regeln, siehe [REGELN.md](REGELN.md).

- **Frachter nach Bauart Anselm**, 68 m: gleich viel Raum wie im alten Wrack, aber nur gut ein Viertel des Rumpfs.
- **Größere Schiffe:** Containerträger, Tanker, Bergungsschiff.
- **Forschungsschiffe:** Vermessungsboot, Geologieschiff, Laborschiff.
- Der Zwischenraum ist begehbar und führt Leitungen, über Wartungsluken kommt man hinein.
- Codex hat 89 Modelle gebaut und alle sieben Schiffe eingerichtet.

Offen:
- Ganze Räume lassen sich noch nicht am Stück heraustrennen.
- Die neuen Schiffe stehen einzeln, erreichbar mit F2. Fliegen können sie noch nicht.

## 2c. Wrack mit Gerippe ✅

Der Autor hat den Umbau am 24.12.2026 freigegeben. Räume, Wege und Bergungsgut sind geblieben, neu ist alles dazwischen.

- **Sechs Sektionen** und der aufgerissene Bug. Die Räume füllen jetzt 30 % des geschlossenen Rumpfs, vorher waren es 9 %.
- **Ein Bordnetz:** Reaktor, Akkubank, Wasser, Treibstoff und Daten. Jeder Schnitt hat genau die Folge, die man an der Leitung ablesen kann.
- **Zwischenräume** sind begehbar und voller Technik. 19 Modelle dafür hat Codex gebaut.
- Die Rosttür klemmt nach einem Schnitt nicht mehr in ihrer Öffnung.

Offen:
- Draußen läuft das Wrack etwas langsamer als vorher.
- Noch niemand hat es von Hand durchgespielt.

## 3. Vorschlag: Bordcomputer und erste Reise

- Am Steuerpult ein Ziel wählen, der Frachter bringt Marder und Ladung hin.
- **Tempo ohne Wackeln:** Auf der Reise steht das Schiff in der Physik still, und die Umgebung zieht vorbei. Tempo zeigen Staub, nahe Brocken, wanderndes Licht und eine leicht bebende Kamera. Ladung verrutscht nur bei einem harten Manöver.
- Der Funkraum im Crewtrakt ruft ein Schiff ans Dock. Damit bekommen auch die Computer dort eine Aufgabe.

## Orbit

Seit 25.12.2026 im Spiel, inzwischen der Startort, siehe [KONZEPT_ORBIT.md](KONZEPT_ORBIT.md). Frühere Bedenken:

Tag und Nacht im Vier-Minuten-Takt würden jeden Raum doppelt bestimmen: Wege und Rätsel müssten in Sonne und Schatten funktionieren. Der Gewinn fürs Spiel ist unsicher. Lichtwechsel gibt es stattdessen dort, wo sie etwas bedeuten, zum Beispiel wenn ein durchtrenntes Kabel ein Deck verdunkelt.

## 4 und 5. Das größere Wrack

### Grundproblem
Wenn alles schneidbar ist, hält keine Tür den Spieler auf. **Verboten wird nichts, aber jeder Schnitt hat Folgen.** Rätsel handeln deshalb davon, was passiert, wenn man es falsch macht:

- ✅ Eine **zugerostete Tür** ist das erste Hindernis und zugleich das Tutorial: Scharniere finden, schneiden, Tür wegdrücken.
- **Druckzonen** kommen erst spät, im Forschungsschiff gegen Ende. Dort reißt Druck hinter der Wand den Marder und alles Lose mit.
- Ein laufender Lüfter saugt an und schleudert zerschnittene Flügel durch den Schacht.
- Ein durchtrenntes Stromkabel öffnet eine Tür und schließt eine andere.
- Ein Asteroid im Gang ist schneidbar, aber meterdick. Der Umweg ist schneller.

Jedes Hindernis hat mindestens zwei Lösungen.

### Stufen
Seit dem Umbau besteht das Wrack aus Sektionen. Neue Räume kommen als eigene Sektion dazu, am Bug, am Heck oder am Turm.

| Stufe | Ort | Was im Weg ist | Wege hinein | Was man gewinnt |
|---|---|---|---|---|
| 1 | heutiges Wrack | wenig | offen | Tank, Düse, Übersicht |
| 2 | Heck: Maschinenraum und Frachtraum | Lüfterschacht läuft | Strom kappen oder mit einer Wandplatte blockieren | Strom für das Vorschiff |
| 3 | Bug: Krankenstation und Kühlraum | Asteroid steckt im Gang | außen herum oder durch Schacht und Zwischenwand | Navigationsdaten |
| 4 | Turm: Brücke | Schleuse ohne Strom, Tür klemmt | Strom aus dem Heck holen oder durch die Zwischenwand schneiden | Bordcomputer, Logbuch |

Hin und zurück: Das Heck liefert Strom, erst damit öffnet die Schleuse zur Brücke. Der Bordcomputer dort zeigt einen verborgenen Raum im Frachtraum. Weil geschnittene Löcher bleiben, baut sich jeder beim Zurücklaufen eigene Abkürzungen.

### Beispiel: der Lüfterschacht
1. Strömung zieht zum Lüfter, eine geworfene Fackel zeigt es.
2. Der Scanner zeigt das Stromkabel hinter der Wand.
3. Lösungen: Kabel kappen (dann geht auch das Licht aus) oder eine schwere Wandplatte hineinwerfen.
4. Danach sitzt dahinter eine verzogene Tür: abreißen, wenn beide Pfoten Halt finden, sonst Scharniere schneiden.

## Geschichte

**Vorgabe aus der Datenbank:** Die „Anselm Frey“ trieb vor elf Jahren mit abgeschaltetem Transponder in den Gürtel. Die Crew wurde nie gefunden. Das Labor Kalvari-7 wurde binnen einer Stunde geräumt, und in seinen Kühlräumen summt noch etwas.

Die Hintergrundgeschichte schreibt der Autor. Fest steht die Stimmung: Durch das Alter ist alles etwas obskur. Ein ehemaliger, verlassener Industrieort gibt uns jetzt Unterschlupf.

**Angenommene Idee:** Die Überlebenden haben sich aus dem Wrack selbst ein kleines Schiff gebaut, genau wie du jetzt.

### Der Unterschlupf ✅

Eine verlassene Arbeiterbasis in einem Asteroiden nahe dem Wrack. Im Fels liegen Schleuse und Werkstatt.

- `data/hinterlassenschaften.json` enthält 48 Gegenstände von acht Personen: Aussehen, Fundort und ein Satz beim Untersuchen.
- Die Einträge sind Spuren ohne Auflösung und stehen auf `entwurf`, damit die Hintergrundgeschichte sie noch ändern kann.

### Der Crewtrakt ✅

Container, außen am Asteroiden festgeklammert, nach Grundriss und Moodboard des Autors.

- Ein Stollen führt aus der Werkstatt in den Flur. An der einen Seite liegen vier Kabinen und ein leerer Eckraum, gegenüber eine fünfte Kabine, der Funkraum und die Küche mit rundem Tisch.
- Zwei Kabinen haben ein Einzelbett, drei ein Hochbett. Das ergibt die acht Kojen aus der Datenbank.
- Fenster und Kanzeln sind offen: Man kann auch von außen hineinschlüpfen.
- Am Ende des Flurs hängt eine Versorgungskapsel an vier Halterungen am Dock. Sie lässt sich losschneiden.
- Alles ist schneidbar, auch die Containerwände.
- Die Kabinen sind vom Autor abgenommen (24.12.2026).
- **Zweite Etage:** Eine Luke mit Leiter führt aus dem Flur nach oben zu Waschraum, Vorratslager, Aufenthaltsraum mit großem Fenster und Ausguck über dem Dock.

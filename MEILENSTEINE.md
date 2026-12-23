# Cargocrawler: Meilensteine

Stand: 23.12.2026. Der Plan ist freigegeben. Was fertig ist, steht jeweils dabei.

## Reihenfolge

| | Meilenstein | Fertig, wenn |
|---|---|---|
| 0 ✅ | Öffentliches Git | Repository mit Bildern, Anleitung und dieser Liste ist online |
| 1 | Werkzeuge | Schnittformen, Schnitthilfe, Abreißen, Fackeln und Scanner funktionieren |
| 2 (Probe läuft) | Browserversion | Rundkurs, Schneiden und Bergen laufen im Browser |
| | **Featurelock** | **Physik, Schnitt und Steuerung sind fertig, ab hier nur noch Fehlerbehebung** |
| 3 | Orbit | Tag und Nacht wechseln alle vier Minuten und verändern das Spiel |
| 4 (Unterschlupf steht) | Unterschlupf und Level, Stufe 1 und 2 | Basis im Asteroiden, Heck und Frachtraum mit Umwegen und Rätseln sind spielbar |
| 5 | Level, Stufe 3 und 4 | Bug, Brücke und das Ende der Geschichte sind spielbar |

Abreißen und Schnittformen greifen in Physik und Schnitt ein, und die Browserversion verlangt Änderungen am Schneiden und an der Grafik. Deshalb liegen beide vor dem Featurelock.

## 0. Öffentliches Git

- README mit Bildern, Steuerung und Startanleitung, dazu `TECHNIK.md` und diese Liste.
- Offen ist nur noch die Lizenz. Bis dahin sind alle Rechte vorbehalten.
- Commits laufen über die anonyme GitHub-Adresse, damit keine private E-Mail öffentlich wird.

## 1. Werkzeuge

### Schnittformen
Alle Formen benutzen den vorhandenen Schneider. Es bleibt also dabei: alles, in jedem Winkel.

| Taste | Form | Bedienung |
|---|---|---|
| 1 | Frei | wie jetzt: halten und ziehen |
| 2 | Schwert | halten, Maus reißen, loslassen: ein gerader Schnitt in einem Zug |
| 3 | Rechteck | aufziehen, mit Q und E drehen, bestätigen |
| 4 | Kreis | aufziehen, bestätigen |

Rechteck und Kreis fährt der Arm selbst ab. Das dauert je nach Länge, und so lange braucht der Marder Halt. Das Schwert ist schnell, aber ungenau.

### Schnitthilfe
- Die Schnittlinie liegt vor dem Schnitt als Vorschau auf der Oberfläche.
- Durchgezogen heißt: geht ganz durch. Gestrichelt heißt: zu flach eingestellt.
- Am Teil steht, wie viel noch zusammenhält. Diese Zahl kennt der Schneider schon.
- Warnung, wenn hinter der Fläche Tank, Stromkabel oder Druck liegt, aber nur, wenn der Scanner das vorher gezeigt hat.

### Abreißen
Greifen und ziehen. Ob etwas nachgibt, entscheidet der Halt:

- Frei schwebend schafft die Düse rund 190 N. Meist zieht der Marder dann nur sich selbst heran.
- Mit beiden Hinterpfoten an der Wand sind es rund 780 N.
- Jede Befestigung hat eine Festigkeit, zum Beispiel Lampe 150 N, Schaltkasten 400 N, Batterie 700 N, Tank 2.000 N.
- Anschneiden schwächt: Hängt ein Teil nur noch zu einem Fünftel, braucht es auch nur noch ein Fünftel der Kraft.
- Abreißen geht schneller als Schneiden, beschädigt aber das Teil und lässt Kabel funken.

### Magnesiumfackeln
- Brennen rund 45 Sekunden, auch im Vakuum. Der Wurf stößt zurück wie jeder andere.
- Sie treiben mit Strömung und Sog und machen beides sichtbar.
- Sie entzünden austretenden Treibstoff.
- Höchstens drei gleichzeitig, sonst leidet die Bildrate. Das Modell gibt es schon.

### Scanner „Beam Emittance“
Ein runder Ausschnitt in der Bildmitte zeigt, was hinter der Wand liegt: als grüne Punktwolke wie auf einem alten Röhrenschirm. Je dichter das Material, desto heller und enger die Punkte.

- Emittanz beschreibt bei echten Teilchenstrahlen, wie stark sie auffächern. Daraus wird die Bedienung: **eng** schaut tief und scharf, **weit** zeigt viel, aber flach und verrauscht.
- Sichtbar werden Leitungen, Halterungen, Tanks, Hohlräume und angefangene Schnitte.
- Nahe am laufenden Reaktor überstrahlt das Bild. Wer ihn abschaltet, sieht dort mehr.
- Technik: Zu jedem Modell werden Punkte vorberechnet, abgeschnittene Stücke bekommen ihre Punkte aus dem Zellgitter.

## 2. Browserversion

Die Probe läuft mit dem ganzen Wrack.

- **Grafik:** Im Browser gibt es nur Godots einfacheren Renderer. Sonnenschatten kosteten dort fast die ganze Bildrate, deshalb trifft die Sonne nur, was draußen ist. Gemessen auf einer Vega 10 im Hangar: je nach Auslastung 19 bis 42 Bilder pro Sekunde, in den ersten Sekunden etwa 10 bis 14.
- **Schneiden:** Rechnet auch im Browser im Hintergrund. Die nötigen Server-Einstellungen rüstet ein Service Worker nach. Ohne Threads rechnet der Schneider in kleinen Häppchen (`world/pace.gd`).
- **Offen:** Bildrate auf schwachen Rechnern, Verhalten in Firefox und Safari, Ladezeit (rund 55 MB).

## 3. Orbit

Ein Umlauf dauert vier Minuten: etwa zweieinhalb Minuten Sonne, anderthalb Minuten Schatten.

- Der Planet bleibt vor dem Hangartor stehen, Sonne und Sterne wandern. Sonne und Planet müssen dafür aus dem Himmelsbild gelöst werden.
- Sonnenlicht wandert durch Luken und durch **selbst geschnittene Löcher** über die Wände.
- **Tag:** Solarpaneele liefern Strom, manche Türen und Lüfter laufen nur dann.
- **Nacht:** Es ist dunkel, Lüfter stehen still, Fackeln und Scanner werden wichtig.
- Beim Wechsel knackt der Rumpf, und lose Teile verschieben sich leicht.

So wird der Umlauf zur Uhr des Levels: Manche Wege gehen nur nachts, manche nur bei Tag.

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
Die Räume passen in Rumpfteile, die von außen schon da sind.

| Stufe | Ort | Was im Weg ist | Wege hinein | Was man gewinnt |
|---|---|---|---|---|
| 1 | heutiges Wrack | wenig | offen | Tank, Düse, Übersicht |
| 2 | Heck: Maschinenraum und Frachtraum | Lüfterschacht läuft | nachts, Strom kappen oder mit einer Wandplatte blockieren | Strom für das Vorschiff |
| 3 | Bug: Krankenstation und Kühlraum | Asteroid steckt im Gang | außen herum oder durch Schacht und Zwischenwand | Navigationsdaten |
| 4 | Turm: Brücke | Schleuse ohne Strom, Tür klemmt | Strom aus dem Heck holen oder durch die Zwischenwand schneiden | Bordcomputer, Logbuch |

Hin und zurück: Das Heck liefert Strom, erst damit öffnet die Schleuse zur Brücke. Der Bordcomputer dort zeigt einen verborgenen Raum im Frachtraum. Weil geschnittene Löcher bleiben, baut sich jeder beim Zurücklaufen eigene Abkürzungen.

### Beispiel: der Lüfterschacht
1. Strömung zieht zum Lüfter, eine geworfene Fackel zeigt es.
2. Der Scanner zeigt das Stromkabel hinter der Wand.
3. Lösungen: Kabel kappen (dann geht auch das Licht aus), auf die Nacht warten oder eine schwere Wandplatte hineinwerfen.
4. Danach sitzt dahinter eine verzogene Tür: abreißen, wenn beide Pfoten Halt finden, sonst Scharniere schneiden.

## Geschichte

**Vorgabe aus der Datenbank:** Die „Anselm Frey“ trieb vor elf Jahren mit abgeschaltetem Transponder in den Gürtel. Die Crew wurde nie gefunden. Das Labor Kalvari-7 wurde binnen einer Stunde geräumt, und in seinen Kühlräumen summt noch etwas.

Die Hintergrundgeschichte schreibt der Autor. Fest steht die Stimmung: Durch das Alter ist alles etwas obskur. Ein ehemaliger, verlassener Industrieort gibt uns jetzt Unterschlupf.

**Angenommene Idee:** Die Überlebenden haben sich aus dem Wrack selbst ein kleines Schiff gebaut, genau wie du jetzt.

### Der Unterschlupf ✅

Eine verlassene Arbeiterbasis in einem Asteroiden nahe dem Wrack. Acht Kojen, eine Küche, eine Werkbank und das, was die Arbeiter zurückgelassen haben.

- `data/hinterlassenschaften.json` enthält 48 Gegenstände von acht Personen: Aussehen, Fundort und ein Satz beim Untersuchen.
- Die Einträge sind Spuren ohne Auflösung und stehen auf `entwurf`, damit die Hintergrundgeschichte sie noch ändern kann.
- Die Gestaltung der Crewkabinen richtet sich nach einem Moodboard des Autors, das noch entsteht. Bis dahin sind die Kojen Platzhalter.

### Freifliegende Schiffe ✅

Drei Schiffe nach den Skizzen des Autors fliegen frei durch das Trümmerfeld und sind nirgends festgemacht: der **Frachter** mit Greifarm, der **Schlepper** (Industrial, Multi, Utility, Repair) und das **Kreuz** mit vier Auslegern.

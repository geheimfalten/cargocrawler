# Playtest

**Noch unvollständig.** Die Etappen zu Modulen, Figuren und Handel kommen dazu, sobald sie fertig sind.

Doppelklick auf `Playtest starten.cmd`, dann die Nummer drücken. Der Playtest hat einen eigenen Spielstand, dein richtiger bleibt unberührt. Beim ersten Aufbau eines Orts dauert es etwa 15 bis 25 Sekunden.

Jede Etappe dauert 3 bis 5 Minuten. Notier dir, wo du hängen bleibst und was sich falsch anfühlt.

| Nummer | Ort | Kurz |
|---|---|---|
| 1 | Wrack der Anselm Frey | alle Schnittarten ausprobieren |
| 2 | Krämer | Papier lesen, das richtige Teil verkaufen |
| 3 | Asteroidengürtel, Containerzug | Container freischneiden und verkaufen |
| 4 | Rätselschiff | Aufgabe folgt |
| 5 | Abbaustation | Aufgabe folgt |
| 6 | wo du zuletzt warst | weiterspielen |

Die Nummern 1 bis 5 beginnen den Playtest-Spielstand jedes Mal neu, der vorige bleibt als Sicherung liegen.

### 1 Schneidprüfstand

Dreh dich im Hangar um. An der Rückwand stehen sechs Stationen, die Zahl auf dem Schild ist die Taste. Geh sie von links nach rechts durch:

- **1 Frei:** die vier Halter an den Ecken durchtrennen
- **2 Schwert:** die Stange in einem Hieb teilen
- **3 Rechteck oder 4 Kreis:** die Platte mit Tiefe 0,3 m öffnen (Mausrad). Dahinter steht die Sprengkiste. Greif sie, das füllt deinen Vorrat für den Rest.
- **5 Ladung:** mit Rechtsklick setzen, zurückgehen, J drücken
- **6 Mine:** genauso, aber geh in Deckung
- **7 Blaster:** die Scheibe aus der Ferne treffen

**Geschafft, wenn** über jeder Station eine Lampe leuchtet. Grün heißt wie gedacht, gelb heißt auf deine Art, beides zählt. Am Ende gibt es einmal 150 Cr.

### 2 Krämer

Sieh dir ein schwebendes Papier an und drück Tab. Verkauf dann das Teil, das der Preiszettel als gut bezahlt nennt.

**Geschafft, wenn** das Geld auf deinem Konto ist.

### 3 Container bergen

Du beginnst direkt am Containerzug. Der blaue Container hängt an zwei orangen Konsolen am Träger. Trenn jede Konsole links und rechts durch, am besten von innen aus dem Träger heraus. Geh dann nah an den Container, schau vom Zug weg und drück B: Eine Boje zieht ihn davon. Zeigt sie in die falsche Richtung, drück noch einmal B.

**Geschafft, wenn** „Frachtcontainer verkauft: +240 Cr“ erscheint. Wer in die Ware schneidet, bekommt weniger.

**Wenn du noch Lust hast:** Hol das Beiboot durch die offene Rückseite aus dem Hangar am selben Ort (520 Cr).

## Ohne Startmenü hinkommen

Alles ist von der Anselm Frey aus erreichbar. Steig draußen in ein Schiff mit Bergekorb, etwa einen Kahn. Öffne mit M die Sternenkarte, wähl das Ziel und flieg hin. Dort steigst du in das Schiff mit dem passenden Schild und drückst B.

| Ort | Ziel auf der Karte | Schild |
|---|---|---|
| Containerzug | Asteroidengürtel | keins, er treibt frei |
| Krämer | Orbit um den Eismond | KRAEMER |
| Rätselschiff | Relais am Rand | RAETSELSCHIFF |
| Abbaustation | Grubenmond | ABBAU |

Zurück in den Orbit: 30 Meter vom Schiff wegfliegen.

## Noch nicht geprüft

- Keine Etappe wurde bisher von Hand gespielt.
- Rätselschiff und Abbaustation: Nur das An-Bord-Gehen und der Rückweg sind geprüft (`tools/ortprobe.gd`), nicht die Aufgaben darin.
- Schneidprüfstand: Er steht nach normalem Start da, die Kiste füllt auf, die 150 Cr kommen an und bleiben nach einem Neustart (`tools/etappenprobe.gd`). Offen: Bedienung mit der Maus, Lesbarkeit der Schilder, Ruckeln.
- Container bergen: Start, B-Taste, Bezahlung und Neustart sind geprüft. Die Konsolen selbst mit der Maus durchzuschneiden nicht, das Beiboot auch nicht.

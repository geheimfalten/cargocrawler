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

Stellschrauben stehen oben in `player/player.gd`.

## Die Welt

- **Räume** sind Hohlräume in `world/level.gd`. Wo sich zwei berühren, entsteht von selbst eine Öffnung (`world/builder.gd`).
- **Kabelbäume** sind simulierte Punktketten mit Schellen. Der Schneider trennt sie in zwei Hälften, die baumeln (`world/cable.gd`).
- **Schwerkraft und Sog** hängen an echten Bauteilen. Wird das Bauteil abgetrennt oder zerschnitten, ist sein Feld weg (`world/forces.gd`).
- **Module** sitzen an orangen Halterungen. Sind alle durchtrennt, schwebt das Teil frei (`world/loot.gd`). Für das eigene Schiff zählt ein Modul nur, wenn mindestens drei Viertel davon heil sind.
- **Sichtbarkeit:** Gezeichnet wird nur, was vom aktuellen Raum aus zu sehen sein kann (`world/sight.gd`).

- **Unterschlupf** (`world/hideout.gd`): Räume wie im Wrack, ringsum ein Fels, dessen Eingang der Schneider selbst ausgeschnitten hat (`tools/bake_fels.gd`). Die Hinterlassenschaften kommen aus `data/hinterlassenschaften.json`.
- **Schiffe** sind Körper, die einer weiten Bahn folgen. Zerschneidet man sie, treiben sie nur noch.

## Browser

`bash tools/web.sh` exportiert nach `web/`, `bash tools/seite.sh` veröffentlicht das auf GitHub Pages. Dafür muss `web_release.zip` aus dem offiziellen Vorlagenpaket von Godot 4.4.1 in `.tmp/web/` liegen.

## Der Schnitt

Grundregel: **Alles lässt sich in jedem Winkel zerschneiden**, auch Systeme. Es gibt keine unteilbaren Teile.

- **Strahlbahn** (`world/cutter.gd`): Gezählt wird die Fläche, die der gezogene Strahl überstreicht. Er reicht so weit hinter die getroffene Fläche, wie das Mausrad vorgibt (0,1 bis 2 m, Start 0,5 m).
- **Körper** (`world/slicer.gd`): Ein feines Zellgitter merkt sich, was noch zusammenhängt. Was keine Verbindung mehr hat, wird ein eigenes Teil mit anteiliger Masse, Impuls und geschlossener, glühender Schnittfläche. Angefangene Schnitte bleiben erhalten.
- **Wände und Hülle** (`world/wall.gd`): Schließt sich die Schnittlinie, fällt die Platte heraus. Kollision, Sonnenlicht und Durchblick passen sich an, und was an der Platte hing, kommt mit.
- **Systeme** fallen beim Zerschneiden aus: Der Reaktor verliert Licht und Sog, der Tank bläst Gas ab, Lampen gehen aus.
- **Grenzen:** Die Rechnung läuft im Hintergrund und braucht je nach Teil etwa 0,1 bis 2 Sekunden. Höchstens 110 lose Stücke, danach verschwinden die kleinsten. Der ferne Asteroidengürtel ist Kulisse.

## Modelle

Alle Modelle bestehen aus Code in `models/`, gebaut mit `kit/mesh_kit.gd`. Vorgaben für neue Teile stehen in `MODELL_VORGABEN.md`.
Nach einer Änderung neu backen (in Git Bash, im Projektordner):

    . tools/env.sh
    "$GODOT" --headless --path . -s tools/bake.gd -- items_a

Offene Teile wie das Cockpit brauchen danach `tools/bake_open.gd`, damit man hineinkommt.

Codex läuft hier nur lesend. `tools/codex_job.sh NAME` schickt ihm `auftraege/NAME.txt`, speichert seine Antwort als Modelldatei und prüft sie.

## Tests

- `bash tools/tests.sh`: zehn Bewegungstests (Gang, Schacht, Landung, Kisten, Impuls ...), wenige Sekunden.
- `tools/play.gd`: Ein Bot fliegt den Rundkurs, zerschneidet Kabel und birgt eine Batterie.
- `tools/test_cut.gd` und `tools/cutplay.gd`: Schnitte in Zufallswinkeln durch einzelne Modelle und 42 Fälle im echten Level.
- `tools/cutshots.gd` und `tools/shots.gd`: Bilder und Bildraten an festen Orten.

## Nächste Ausbaustufen

1. **Zusammenheften.** Teile im Bergenetz mit Heftpunkten verbinden. Masse, Schwerpunkt und Schubrichtung ergeben sich aus den Teilen.
2. **Schläuche und Elektrik.** Baut auf den Kabeln auf: zwei Enden mit Kupplung, dazwischen fließt Strom, Treibstoff oder Kühlmittel.
3. **Bordcomputer.** Zeigt, was angeschlossen ist. Falsch eingestellt heißt: Überhitzung, leere Batterie oder ein Schiff, das sich dreht.
4. **Wrackfeld.** Mit dem eigenen Schiff zum nächsten Wrack.

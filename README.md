# Cargocrawler

Ein Bergungsspiel in Mikroschwerkraft. Du bist ein Schiffsmarder, gleitest durch das Wrack der „Anselm Frey“, zerschneidest, was du brauchst, und baust daraus später dein eigenes Schiff.

*A zero-g salvage game made with Godot 4.4.1. You play a ship's marten crawling through a derelict freighter. Everything can be cut, at any angle. The game text is in German.*

![Der Marder trägt einen Batteriekern durch den Gang](docs/bilder/tragen.jpg)

| | |
|---|---|
| ![Anflug auf das Wrack](docs/bilder/aussen.jpg) | ![Blick aus dem Hangar auf den Ringplaneten](docs/bilder/tor.jpg) |
| ![Reaktorturm mit Wartungsschacht im Fachwerk](docs/bilder/wrack_turm.jpg) | ![Technik im Zwischenraum](docs/bilder/zwischenraum.jpg) |
| ![Schräg zerschnittener Reaktor](docs/bilder/schnitt_reaktor.jpg) | ![Loch in der Gangwand](docs/bilder/schnitt_loch.jpg) |
| ![Der Marder](docs/bilder/kopf.jpg) | ![Im Wartungsschacht](docs/bilder/schacht.jpg) |
| ![Der Crewtrakt am Asteroiden](docs/bilder/trakt_sonne.jpg) | ![Kabine](docs/bilder/trakt_kabine.jpg) |
| ![Küche](docs/bilder/trakt_kueche.jpg) | ![Scanner Beam Emittance](docs/bilder/scanner.jpg) |
| ![Der Frachter K-47](docs/bilder/frachter.jpg) | ![Kabine im Schlepper](docs/bilder/schlepper_kabine.jpg) |
| ![Laderaum im Frachter](docs/bilder/frachter_lade.jpg) | ![Das Bergungskreuz mit offener Klappe](docs/bilder/kreuz.jpg) |

![Bruchzeichnung des Frachters nach Bauart Anselm](docs/bilder/bruchzeichnung.jpg)

## Was schon geht

- **Intelligenter Ragdoll:** Der Marder sucht selbst Halt, stößt sich ab, landet mit den Pfoten an der Wand und räumt Kisten aus dem Weg.
- **Alles ist schneidbar:** Wände, Hülle, Möbel, Kabel, Reaktor. Jedes Stück behält Masse und Schwung.
- **Schwerkraft als Bauteil:** Wird eine Schwerkraftplatte abgetrennt, verschwindet ihr Feld.
- **Schnittformen:** Frei, Schwert, Rechteck und Kreis, mit Vorschau, ob der Schnitt durchgeht.
- **Abreißen:** Mit den Pfoten an der Wand abstützen und ziehen, bis die Befestigung nachgibt.
- **Scanner und Fackeln:** sehen, was hinter der Wand liegt, und Strömungen sichtbar machen.
- **Unterschlupf:** In einem Asteroiden wartet eine verlassene Werkstatt, außen daran ein Wohntrakt aus Containern mit dem, was die Leute zurückgelassen haben.
- **Begehbare Schiffe:** Frachter, Schlepper und Bergungskreuz fliegen frei durchs Trümmerfeld und halten an, wenn du kommst. Drinnen warten Kabine, Laderaum und ein steuerbarer Greifarm.
- **Wrack und Schiffe mit Gerippe:** Die „Anselm Frey“ und sieben weitere Schiffe haben Spanten, Raumkästen und echte Leitungen. Wer das falsche Rohr trifft, sitzt im Dunkeln oder im Feuer. Mehr in [REGELN.md](REGELN.md).
- **Bergen:** Fünf Module warten im Wrack auf das eigene Schiff.

## Starten

1. [Godot 4.4.1](https://godotengine.org/download/archive/4.4.1-stable/) herunterladen.
2. Dieses Repository klonen und `project.godot` in Godot öffnen.
3. F5 drücken. Beim ersten Öffnen liest Godot die Bilder ein, das dauert einen Moment.

## Steuerung

| Taste | Wirkung |
|---|---|
| W A S D, Leertaste, Strg | bewegen, hoch, runter |
| Maus, Q und E | umsehen, rollen |
| Umschalt, X | Sprint, bremsen und festhalten |
| Linke Maustaste, F | greifen oder an Festem zerren, werfen |
| 5, 6, 7, J | Versuch: Schnittladung, Splittermine, Blaster (rechte Maustaste setzt oder schießt), J zündet |
| Rechte Maustaste, Mausrad | Plasmaschneider, Strahllänge (Rechteck und Kreis: Tiefe) |
| 1, 2, 3, 4 | Schnittform: Frei, Schwert, Rechteck, Kreis |
| V, G | Scanner (aus, eng, weit), Fackel werfen |
| B | Pult bedienen, Leitung flicken |
| R, L | schlaff werden, Lampe |
| F1, F2, F11 | Hilfe, Schiff wechseln, Vollbild |
| M (im Orbit) | Sternenkarte |

## Mehr

- [REGELN.md](REGELN.md): wie Schiffe tragen, versorgt und bedient werden
- [TECHNIK.md](TECHNIK.md): Aufbau, Schnitt, Tests
- [docs/CODE.md](docs/CODE.md): Codedokumentation mit [Referenz](docs/CODE_REFERENZ.md) aller Klassen
- [LEVELPLAN.md](LEVELPLAN.md): Orte, Ablauf und nächste Schritte
- [MEILENSTEINE.md](MEILENSTEINE.md): was als Nächstes kommt
- [MODELL_VORGABEN.md](MODELL_VORGABEN.md): wie die Modelle entstehen
- `data/`: Schrott aus dem Kessler-Gürtel und die Hinterlassenschaften der Arbeiter

Idee und Gestaltung: geheimfalten. Programmiert mit Claude, modelliert mit Codex. Eine Lizenz ist noch nicht festgelegt, bis dahin sind alle Rechte vorbehalten.

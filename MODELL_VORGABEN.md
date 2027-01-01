# Modelle für Cargo Crawler

Die [Modulregeln](KONZEPT_MODULE.md) beschreiben, was beim Schneiden passiert. Diese Anleitung behandelt die Umsetzung in Godot 4.4.1. Formensprache, Proportionen, Alter, Materialien und Konstruktion bleiben frei. Anregungen stehen in [Hersteller und Bauweisen](HERSTELLER.md).

## Schnittfähige Geometrie

- Baue geschlossene Körper mit korrekten Normalen. Ein Blech hat eine Vorderseite, eine Rückseite und geschlossene Kanten. Bei einem Hohlraum zeigen die inneren Normalen in den Hohlraum.
- Modelliere Rohre und hohle Behälter mit Innen- und Außenhaut. Verbinde die Häute an offenen Rohrenden durch einen Ring. Ein Vollzylinder zeigt beim Schnitt einen massiven Querschnitt.
- Innerhalb eines Modells bestimmt der Kontakt der Körper, welche Stücke zusammenhalten. Tragende Teile brauchen verlässlichen Kontakt. Lass zwischen unabhängig bleibenden Teilen genug Luft, damit die Schnittroutine sie unterscheiden kann. Prüfe das am gebackenen Modell, besonders bei kleinen Spalten.
- Vermeide doppelte Körper und deckungsgleiche Flächen. Eingeschlossene Geometrie kann beim Aufschneiden zum Vorschein kommen. Baue einen Hohlraum, wenn darin etwas liegen soll.
- Lose Fracht darf lose bleiben. Prüfe bei Meldungen über schwebende Teile, ob das beabsichtigt ist. Das Backen kann kleine Lücken schließen.

## Leitungen und Befestigungen

Kabel und Rohre haben ein eigenes Volumen, einen erkennbaren Verlauf und passende Enden. Ein Kabel kann durch eine Wandöffnung laufen oder hinter einer Schale verschwinden. Beim Freilegen muss es als eigenes Teil zum Vorschein kommen. Eine aufgemalte Linie, eine Rille oder die ganze Wand als Stromleiter erfüllt diese Funktion nicht.

Für bewegliche Enden braucht das Spiel einen beweglichen Kabelabschnitt. Ein fest ins Wandmodell gebackener Kabelbogen kann nach dem Schnitt nicht frei baumeln. Lege funktionsfähige Leitungen im [Schiffsplan](SCHIFFBAU.md#leitungen) an und prüfe im Spiel, wo die freien Enden nach dem Trennen noch gehalten werden. Vermeide ein zweites, starres Kabelmodell am selben Ort.

Soll eine Abdeckung unabhängig abfallen, baue sie als eigenes Teil. Registriere lösbare Befestigungen im Spiel als Halterungen. Bei einer verschweißten Haube kann die Verbindung dagegen Teil der Schnittgeometrie sein. Anzahl, Form und Abstand ergeben sich aus dem gewünschten Verhalten.

## Schnittstelle zum Modellwerkzeug

- Beispiele und Hilfsfunktionen stehen in `models/beispiel.gd` und `kit/mesh_kit.gd`. Modelldateien verwenden `extends RefCounted`, `static func ids() -> PackedStringArray` und `static func build(id: String) -> MeshKit`. Ordne jeder ID im `match` eine Baufunktion zu.
- Verwende statische Typen und paarweise `push()` und `pop()`. Die Einheit ist Meter, +Y zeigt nach oben, −Z nach vorn.
- Üblicherweise endet der Aufbau mit `k.recenter()`. Bei `ut_` und `lx_` bleibt der vereinbarte Ursprung erhalten, etwa die Mitte der Standfläche oder die Montagefläche auf der Rückseite.
- Materialien verwenden `Color("rrggbb")` und `mat(farbe, metall, rauheit, leuchten)`. Die drei Materialwerte liegen zwischen 0 und 1. Beachte vorhandene Shader-Effekte. Bei `ut_` kommt Lackverschleiß hinzu, bei `lx_` entfällt er.
- Für bestehende Aufnahmen und Zurrtechnik gelten die tatsächlichen Gegenstücke als Referenz. Maße vorhandener Teile stehen unter anderem in `tools/ut_masse.py`. Bei einem neuen Entwurf ergeben sich die Anschlusspositionen aus dem Modell.

## Prüfen

Im Projektordner mit dem Namen der eigenen Modelldatei ausführen.

    powershell -NoProfile -File tools/check.ps1 models/DATEI.gd

Prüfe die Meldungen und anschließend das Schnittbild quer, längs und schräg. Bleiben die erwarteten Teile verbunden? Ist der Rohrquerschnitt offen? Lässt sich die Verkleidung allein treffen? Können sich durchtrennte Kabelenden bewegen? Die letzten beiden Fragen lassen sich erst am eingebauten Modell zuverlässig beantworten.

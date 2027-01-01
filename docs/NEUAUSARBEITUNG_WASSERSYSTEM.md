# Neuausarbeitung des Wassersystems

Cargo Crawler · Projektvermerk vom 30.12.2026 · Entwurf, noch nicht umgesetzt

## Ziel

Wasser soll sich in Schwerelosigkeit wie eine zusammenhängende, träge Masse verhalten. Wer einen halb gefüllten Tank anschiebt, dreht oder abbremst, soll die Bewegung des Wassers sehen und die Rückwirkung am Tank spüren. Nach einem Schnitt setzt sich diese Bewegung durch die Öffnung fort. Wasser verdampft im Vakuum nicht. Glaubwürdiges Verhalten und eine stabile Bildrate haben Vorrang vor maximaler physikalischer Genauigkeit.

Die Flüssigkeit soll als zusammenhängende, verformbare Masse sichtbar bleiben. Sie soll bei Stößen leicht wabbeln und im Inneren wirbeln. Die Bewegung muss kontrollierbar bleiben. Die vorhandene Saugdüse soll Wasser zuverlässig erfassen und durch die Sichtrohre in einen Tank oder ein Auffangbecken weiterleiten. Eine Flut winziger Tropfen würde die Bergung erschweren und zu viel Rechenzeit kosten.

**Optischer Zwischenschritt.** Der Wassershader verleiht den vorhandenen Blasen Transparenz, helle Randreflexe und bewegte Glanzlichter. Er verändert weder die Form der Körper noch ihre Physik. Die Bewegung der Flüssigkeit, die Rückwirkung auf den Tank und die Rückgewinnung nach Stößen gehören zum Neuentwurf.

## Ausgangslage

In `world/stoffe.gd` speichert der Sichtglastank seinen Inhalt als Literwert in `pegel`. Er fasst 100 Liter und startet ohne vorgegebenen Pegel mit 50 Litern. Eine räumliche Verteilung oder Strömung im Tank wird nicht berechnet.

Erkennt `_tank()` einen beschädigten Tank, setzt `_auslaufen()` den Pegel auf null und erzeugt bis zu acht starre Wasserblasen nahe dem Tankmittelpunkt. Position und Geschwindigkeit werden zufällig gewählt. Nahe Blasen verschmelzen. Dabei werden die Liter addiert und die Geschwindigkeiten nach Wassermenge gewichtet. Saugdüse, Sichtrohre und Auffangbecken können Wasser weitertransportieren oder aufnehmen.

Der Schnittort und die vorherige Bewegung des Inhalts bestimmen den Austritt bisher nicht. Die Blasen ändern ihre Größe, verformen sich aber nicht unter Last. Auch die Mengenbilanz kann abweichen. Bei 100 Litern bilden acht große Blasen zu je 12 Litern nur 96 Liter ab. Die übrigen vier Liter gehen verloren.

## Möglicher Neuentwurf

Die folgende Lösung ist ein Vorschlag. Die bisherige Aufteilung in kleine und große Kugeln entfällt. Eine gemeinsame Simulation führt das Wasser im Tank und außerhalb. Jede Wassermenge behält Volumen, Masse und Impuls.

### 1. Im Tank

Ein grobes, mit dem Tank bewegtes Gitter beschreibt pro Zelle den Wasseranteil und die lokale Strömung. Die tatsächliche Innenkontur begrenzt das Gitter. Es gibt keine feste Richtung nach unten. Beim Beschleunigen und Drehen bleibt das Wasser zunächst zurück. An den Wänden wird es umgelenkt. Den entgegengesetzten Impuls erhält der Tank am jeweiligen Kontaktpunkt, sodass er auch ein Drehmoment erfährt. Eine schwache Dämpfung lässt die Bewegung nachschwingen und allmählich abklingen. Die Wassermasse darf dabei nur einmal in die Dynamik eingehen.

### 2. Beim Schnitt

Der Schneider meldet die tatsächlich geöffnete Fläche und die verbleibenden Tankstücke. Nur an offenen, wasserberührten Zellen kann Wasser austreten. Ein Schnitt in einen trockenen Bereich entleert den Tank nicht. Der ausgetretene Anteil wird genau einmal vom Restinhalt abgezogen. Seine Weltgeschwindigkeit ergibt sich aus der Bewegung des Tankstücks, dessen Drehung am Austrittspunkt und der lokalen Strömung. Geschlossene Restkammern behalten ihr Wasser.

### 3. Frei schwebende Flüssigkeit

Außerhalb des Tanks werden nur Gitterbereiche mit Wasser und einem schmalen Rand aktiv gehalten. Aus dem Füllgrad entsteht eine zusammenhängende Oberfläche. Eine vereinfachte Oberflächenspannung zieht lang gezogene Formen langsam zusammen. Bei einem Stoß kann sich Wasser abflachen, nachschwingen oder in mehrere Mengen teilen. Treffen sie wieder zusammen, bleiben Gesamtmenge und Impuls erhalten. Um Wirbel sichtbar zu halten, kann die Simulation einen Teil der lokalen Drehbewegung beim Weitertransport bewahren. Kleine abgelöste Anteile lassen sich mit einer nahen Wassermasse zusammenführen, wobei Volumen und Impuls erhalten bleiben.

Im Wirkbereich der vorhandenen Saugdüse zieht eine gerichtete Strömung die Masse zum Einlass. Die Düse entnimmt pro Schritt nur so viel, wie sie und der angeschlossene Transportweg aufnehmen können. Bei einem vollen Ziel verbleibt der Überschuss im System. Ein direkter Anschluss an das bestehende Sichtrohr soll die entnommene Menge bis zum Ziel nachverfolgbar machen.

### 4. Rechenbudget

Zuerst mit groben Zellen und wenigen Druckkorrekturen pro Physikschritt beginnen. Nur an Öffnungen, Kontaktflächen und nahe der Kamera bei Bedarf feiner rechnen. Ruhende Bereiche seltener aktualisieren und die sichtbare Oberfläche zwischen Aktualisierungen interpolieren. Bei hoher Last zuerst die Oberflächendetails reduzieren. Wasser darf durch ein erreichtes Rechenlimit weder verschwinden noch durch Wände treten.

**Option zur späteren Prüfung:** Freies Wasser könnte nach einer kurzen Verzögerung von wenigen Millisekunden langsam gefrieren. Erst vollständig gefrorene Bereiche könnten als einfachere feste Körper weiterlaufen. Die Verzögerung bis zum Beginn und die Dauer des Gefrierens sind getrennte, offene Werte. Ob das tatsächlich Rechenzeit spart und zum Spiel passt, muss ein Vergleich zeigen.

## Prüfkriterien für den ersten Prototyp

- **Trägheit und Rückwirkung.** Einen 50-Liter-Tank anschieben, drehen und abrupt bremsen. Der Inhalt bewegt sich weiter, schwingt gedämpft nach und verändert die Bewegung des frei gelassenen Tanks. Mit einem leeren Tank vergleichen.
- **Schnitt und Bewegungsübernahme.** Denselben Tank einmal an einer trockenen und einmal an einer benetzten Stelle öffnen. Nur am benetzten Schnitt tritt unmittelbar Wasser aus. Bei gleichförmiger Fahrt driftet es zunächst mit dem Tank weiter.
- **Mengenbilanz.** Mit 50 und 100 Litern schneiden, trennen, wieder zusammenführen und absaugen. Restinhalt, freies Wasser, Leitungen, Düse und Auffangbehälter müssen zusammen die Ausgangsmenge ergeben. Abweichungen protokollieren.
- **Verformung.** Wasser gegen eine Wand treiben. Es flacht sichtbar ab, löst sich wieder oder bleibt an der Fläche und dringt nicht durch eine geschlossene Wand. Ohne äußere Kraft entsteht kein dauerhafter zusätzlicher Schub.
- **Rückgewinnung nach Stößen.** In einer geschlossenen Prüfkammer 50 Liter freisetzen, gegen zwei Wände lenken und mit der vorhandenen Saugdüse über ein Sichtrohr in das leere 60-Liter-Becken fördern. Den Versuch bei normalem und reduziertem Detailgrad wiederholen. Die Menge im Becken, im Rohr, in der Düse und im Raum getrennt messen. Vorgeschlagenes Ziel sind mindestens 49 von 50 Litern im Becken nach demselben Saugdurchgang bei beiden Detailstufen. Der Rest muss auffindbar und weiter aufsaugbar bleiben. Es darf keine Wolke einzeln zu jagender Kleinsttropfen entstehen.
- **Bildrate.** Dieselbe Szene ohne Wasser, mit einem halb vollen Tank und mit mehreren gleichzeitig geöffneten Tanks vergleichen. Physikzeit und Bildzeit je Frame einschließlich Spitzen messen. Zielhardware und zulässiges Zeitbudget vor der Abnahme festlegen.

Als Ausgangspunkt für reproduzierbare Versuche dient `tools/stoffprobe2.gd`. Die bisherige Zahl der Blasen ist kein Abnahmekriterium für den Neuentwurf.

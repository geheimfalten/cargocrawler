# Plan: Wasser

Stand 30.12.2026. Gebaut; Aufbau des Codes in `docs/CODE.md`, Kapitel 19.

## Ziel

- Wassermasse statt Kugeln: wabert, reißt auseinander, fließt wieder zusammen
- halb voller Tank fühlt sich träge an, in alle Richtungen, ohne festes Unten
- Vorbild: die Gele aus Portal 2, als Schwall, Strang, Klumpen und Spritzer
- absaugen, umfüllen, verkaufen
- keine Einbrüche der Bildrate

Die heutigen Blasen (`ut_wasserblase_*`) entfallen vollständig. Saugdüse, Sichtrohre, Tank und Auffangbecken bleiben.

## Lösung

| Wo | Wie gerechnet | Warum |
|---|---|---|
| im Tank | Füllstand in Litern und eine Schwappmasse an einer Feder, drei Achsen | kostet fast nichts, liefert die Trägheit |
| draußen | höchstens 200 Teilchen auf der CPU, im Hintergrund | zerfällt und verbindet sich von selbst |
| Aussehen | Grafikkarte verschmilzt die Teilchen zu einer glatten Oberfläche | wirkt wie eine Masse, nicht wie Kugeln |
| in Düse und Rohr | nur Liter | keine Teilchen nötig |

Rechnen auf der Grafikkarte ist nicht vorgesehen: Bei dieser Menge reicht die CPU, und Stöße auf Tank und Figur müssten sonst erst zurückgelesen werden.

### Aufspalten

- keine feste Kugel: jedes Teilchen bewegt sich selbst
- Stoß, Strahl oder Hindernis: Masse zieht Fäden, reißt, spritzt
- jedes Stück fliegt eigenständig weiter und kann erneut zerfallen
- Berührung: Stücke fließen wieder zusammen
- in Ruhe zieht die Oberflächenspannung jedes Stück langsam rund
- kleinstes Stück: ein Teilchen, bei 50 Litern 0,25 Liter
- feinere Spritzer nur als Effekt, ohne Wassermenge

### Messwerte

Gemessen auf deinem Rechner mit einem vereinfachten Versuch, ein Thread, ohne Wandkontakt und ohne Bild:

| Umfang | Zeit je Schritt, Mittelwert | schlechter Fall |
|---|---|---|
| 100 Teilchen | 2,1 ms | 4,2 ms |
| 200 Teilchen | 3,2 ms | 5,8 ms |
| 300 Teilchen | 5,6 ms | 8,5 ms |
| 500 Teilchen | 10,0 ms | 13,5 ms |
| 100 schwappende Tanks | 0,03 ms | nicht gemessen |

Ein Bild bei 60 Bildern je Sekunde hat 16,7 ms. Deshalb: höchstens 200 Teilchen, 30 Schritte je Sekunde, eigener Thread. Bei 50 Litern steht ein Teilchen für 0,25 Liter. Die Kosten für Wandkontakt und Oberfläche sind noch offen, Schritt 1 misst sie.

## Schritte

Jeder Schritt endet mit etwas Spielbarem. Danach entscheidest du, ob es weitergeht.

### 1. Ein Klumpen Wasser

- 50 Liter in einer leeren Prüfkammer
- anstoßen, durchgreifen, gegen Wände treiben
- glatte Oberfläche, zwei Verfahren im Vergleich
- gegen eine Kante werfen: zerfällt in mehrere Stücke, die einzeln weiterfliegen und wieder verschmelzen
- **Fertig, wenn:** es sich sichtbar aufspaltet, wie Wasser wirkt, nicht durch Wände dringt und höchstens 2 ms je Bild auf Hauptthread und Grafikkarte zusammen kostet
- **Sonst:** weniger Teilchen, größere Tropfen

### 2. Tank mit Trägheit

- Wasser bleibt beim Anschieben zurück, schwingt nach, zieht am Tank
- spürbar beim Tragen, Schieben, Drehen und Werfen
- sichtbarer Füllstand, der mitschwappt
- **Fertig, wenn:** sich leer, halb voll und voll deutlich verschieden anfühlen

### 3. Aufschneiden

- Austritt an der Schnittstelle, nicht aus der Tankmitte
- Wasser übernimmt die Bewegung des Tanks
- Schnitt an trockener Stelle: zunächst kein Austritt
- **Fertig, wenn:** kein Liter verloren geht oder dazukommt

### 4. Absaugen und umfüllen

- Wasser zieht sich zur Düse hin in die Länge
- Füllstand in Düse und Ziel steigt sichtbar
- volles Ziel: Rest bleibt draußen
- **Fertig, wenn:** mindestens 49 von 50 Litern im Becken landen und die Düse auch verstreute Stücke erfasst

### 5. Verkaufen

- Preis je Liter an der Waage der Händler
- volle Tanks mehr wert als leere
- sauberes und verschmutztes Wasser getrennt

### 6. Folgen, einzeln wählbar

- Feuer löschen
- Geräte kurzschließen
- im Kalten gefrieren, danach fester Körper ohne Teilchen
- undichte Wasserleitungen mit demselben Wasser

## Damit die Bildrate hält

- eine gemeinsame Obergrenze von 200 Teilchen je Ort
- mehr Wasser: Teilchen stehen für mehr Liter, nichts verschwindet
- ruhendes Wasser schläft
- weit weg oder nicht sichtbar: seltener rechnen
- einzelne Teilchen verschmelzen erst bei Berührung mit einer größeren Menge, kein Zusammenziehen aus der Ferne
- Tanks rechnen nur, solange sie sich bewegen

## Grenzen

- **Ganze Schiffe:** Ihre Bahn bestimmt das Uhrwerk (`orbit/uhrwerk.gd`), keine Kräfte. Ein schwappender Tank kann ein Schiff deshalb nicht einfach wegschieben. Lose, getragene und geschleppte Tanks reagieren echt.
- **Webversion:** einfacherer Renderer, dort eventuell schlichtere Oberfläche. Noch nicht geprüft.

## Umsetzung

| Teil | Datei | Wer |
|---|---|---|
| Teilchen | `world/wasser.gd`, neu | Claude |
| Schwappmasse | `world/schwappen.gd`, neu | Claude |
| Oberfläche | Shader, Farben aus `kit/wasser.gdshader` | Claude |
| Düse, Rohre, Ziele | `world/stoffe.gd`, Teil Wasser ersetzen | Claude |
| Tank mit beweglicher Füllung | Modell | Codex |
| Proben | `tools/wasserprobe.gd`, neu | Claude |

## Verhältnis zur Neuausarbeitung

[NEUAUSARBEITUNG_WASSERSYSTEM.md](NEUAUSARBEITUNG_WASSERSYSTEM.md) vom selben Tag verfolgt dasselbe Ziel. Die Prüfkriterien sind hier übernommen. Zwei Unterschiede nach dem Gespräch vom 30.12.2026:

| | Neuausarbeitung | dieser Plan |
|---|---|---|
| im Tank | Gitter mit Strömung | Füllstand und Schwappmasse |
| draußen | Gitter mit Füllgrad | wenige hundert Teilchen |

# Vorschlag: lohnende Ziele auf den sechs kleinen Schiffen

Stand: 25.12.2026. Vorschlag, nichts davon ist gebaut. Maße, Gewichte und Werte stammen aus den Bauplänen und `data/module.json`.

## Zuerst: Eingebautes zahlt fast nichts

Wer ein fest eingebautes Gerät heil herausschneidet, bekommt dafür **4 Cr**, egal ob Lampe oder Reaktor. Der feste Wert steht in `world/cutter.gd`, Funktion `loosen`. Das Gewicht wird dort aus der Größe geschätzt.

Deshalb wirken die sechs Schiffe arm. Nach ihren Datenblättern sind sie es nicht:

| Schiff | Lose Module heute | Eingebaut, laut Datenblatt |
|---|---|---|
| Tanker | 788 Cr | 13.400 Cr, davon 5.700 Cr Kugeltanks |
| Bergungsschiff | 785 Cr | 5.500 Cr |
| Containerträger | 788 Cr | 5.300 Cr |
| Laborschiff | 968 Cr | 5.200 Cr |
| Vermessungsboot | 923 Cr | 3.400 Cr |
| Geologieschiff | 968 Cr | 2.300 Cr |

**Vorschlag:** Heil herausgeschnitten zählen Wert und Gewicht vom Datenblatt, Bruchstücke 60 Prozent ihres Anteils. Das ist die Frage „Bergewert“ im Levelplan und wartet auf den Autor. Ohne diese Entscheidung lohnt keines der Ziele unten.

## Die Ziele

Je Schiff eines. Fast alle sind schon eingebaut und brauchen nur den Wert.

| Schiff | Ziel | Wert | Hindernis | Lösung 1 | Lösung 2 |
|---|---|---|---|---|---|
| **Tanker** | Haupttriebwerk Baureihe 1, außen am Heck | 1.700 Cr, 610 kg | Es hängt an der Treibstoffleitung. Beim Abschneiden läuft sie aus und kann brennen | drinnen das Triebwerk abstellen und die Leitung vorher kappen, dann schneiden | brennen lassen, abwarten und danach schneiden |
| **Containerträger** | Reaktor Schwerlast, Maschinenraum | 980 Cr, 240 kg | 1,56 m breit, die Tür zum Rückgrat hat 1,50 m | Türrahmen weiter schneiden, dann 39 m durchs Rückgrat | Bordwand im Maschinenraum öffnen, kurzer Weg |
| **Bergungsschiff** | Reaktor Baureihe 1, Maschinenraum | 1.400 Cr, 330 kg | Die Tür zum Gang ist 1,25 m hoch, der Reaktor misst mindestens 1,49 m | Wand zur offenen Bucht aufschneiden | Bordwand öffnen und außen herum |
| **Vermessungsboot** | Akkubank Baureihe 9, Technik | 980 Cr, 70 kg | Einzige Stromquelle: Danach ist es dunkel. Und sie ist 4 cm zu hoch für die Tür | Rahmen anschneiden, mit Lampe durch Kabine und Luke | Bordwand in der Technik öffnen |
| **Laborschiff** | Akkubank Baureihe 9, Technik | 980 Cr, 70 kg | Einzige Stromquelle. Sie passt knapp durch alle Türen, aber nur längs | im Dunkeln durch Kühllager und Labor zur Luke fädeln | Bordwand in der Technik öffnen |
| **Geologieschiff** | Funkgerät Baureihe 1, Kanzel (**neu**, heute steht dort eins von Ostrava für 80 Cr) | 620 Cr, 115 kg | drei Räume bis zum nächsten Ausgang, zu schwer fürs Tragegestell | durch Labor und Bohrraum zum Bohrloch hinaus, 2 x 2 m | Bugfenster aufschneiden, kurzer Weg |

**Für das Geologieschiff** reicht eine Zeile in `data/schiffe/ausstattung.json`: `"g_funkgestell|kanzel": "baureihe1"`.

**Damit sich Vermessungsboot und Laborschiff unterscheiden,** könnte auf dem Laborschiff statt der Akkubank die Luftaufbereitung das Ziel werden: ein Luftaufbereiter Baureihe 9 im Gewächshaus, 720 Cr, 55 kg. Der müsste neu aufgestellt werden.

## Was es bringt

Der beste Käufer für Module ist das Kontor mit 82,5 Prozent vom Wert:

| Ziel | Bergenetz | Kontor |
|---|---|---|
| Triebwerk Baureihe 1 | 850 Cr | 1.403 Cr |
| Reaktor Baureihe 1 | 700 Cr | 1.155 Cr |
| Reaktor Schwerlast, Akkubank Baureihe 9 | 490 Cr | 809 Cr |
| Funkgerät Baureihe 1 | 310 Cr | 512 Cr |

Das Kontor hat 900 Cr in der Kasse. Was darüber liegt, wird Gutschrift. Ein großes Ziel bezahlt also ungefähr eine Aufrüstung (450, 600 oder 900 Cr).

## Danach zu tun

1. Wert und Gewicht in `loosen` aus `wert.gd` nehmen: `Wert.tabelle().get(was)` liefert `[Wert, kg, Gruppe, Name]`, jetzt auch für die Bauformen der älteren Schiffe.
2. Das Ortsregister (`tools/ortsregister.gd`) zählt bisher nur lose Module. Es muss dann auch Eingebautes zählen.
3. Wege im Spiel nachmessen: Die Maße oben sind aus den Plänen gerechnet, Möbel können im Weg stehen.

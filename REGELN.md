# Regeln für Wrack und Schiffe

Diese Regeln gelten für das Wrack der „Anselm Frey“, den Frachter nach Bauart Anselm und die sechs weiteren Schiffe. Mit **F2** wechselst du im Spiel von Schiff zu Schiff.

![Frachter nach Bauart Anselm](docs/bilder/bruchzeichnung.jpg)

## Tragen

1. **Raumkasten:** Jeder Raum ist ein eigener Kasten mit Innen- und Außenwand. Wer hinaus will, schneidet durch beide.
2. **Halterung:** Orange Halterungen verbinden den Kasten mit dem Gerippe, an jedem Spant oben, unten und seitlich.
3. **Gerippe:** Spanten, Decksträger und Längsträger sind miteinander verbunden.
4. **Hüllenfeld:** Jedes Feld hängt mit vier Bolzen an zwei Spanten.
5. **Was keinen Weg mehr zu einem Raumkasten hat, löst sich.** Ein Schnitt nimmt nur die Verbindungen mit, die am abgetrennten Stück sitzen. Fällt ein Spant, fallen auch die Felder, die nur an ihm hingen.

Räume selbst lösen sich noch nicht, auch wenn alle Halterungen durch sind.

### Das Wrack

Das Wrack besteht aus sechs Sektionen mit eigenem Gerippe: Hangar, Technik, Knoten, Crewdeck, Reaktorturm und Heck. Dazu kommt der aufgerissene Bug mit der Fracht.

- **Kupplungsringe** und Gänge verbinden die Sektionen. Die beiden Wartungsschächte laufen dazwischen frei durchs All, gehalten von einem Fachwerk.
- **Heck und Bug** haben keinen Raum. Im Heck hält der Kugeltank das Gerippe, im Bug die Kupplung.
- **Hineinkommen:** Acht Wartungsluken führen in die Zwischenräume. Sechs haben einen Deckel, den du abreißen oder herausschneiden kannst. Von außen geht es durch fehlende und aufgerissene Hüllenfelder.

## Versorgen

| Leitung | Farbe | Von | Zu | Durchtrennt |
|---|---|---|---|---|
| Strom | gelb | Reaktor, Akkus | Verteiler in jedem Raum | alles dahinter ist dunkel, außer die Akkus springen ein |
| Treibstoff | rot | Tanks | Triebwerke | tritt aus, schiebt Loses weg und brennt an Strahl oder Fackel |
| Wasser und Luft | blau | Wasseraufbereiter | Reaktor, Luftaufbereiter | der Reaktor schaltet nach 40 Sekunden ab |
| Daten | grau | Rechner | Pulte, Triebwerke | Pult und Gerät finden sich nicht mehr |

- Ein Gerät läuft, wenn es heil und eingeschaltet ist und alles bekommt, was es braucht.
- **Lampen** hängen in Reihe an einem Kabel, das am Verteiler beginnt. Ein Schnitt macht alles dahinter dunkel. Ist der Verteiler zerstört, ist der ganze Raum dunkel.
- **Reaktor und Wasser** brauchen einander. Ist beides aus, startet das Schiff nur mit einem Batteriekern in der Akkubank.

Wasserkühlung, Ventil und Pumpe gibt es nur im Frachter und im Wrack, den Navigationscomputer als Teil des Antriebs nur im Frachter. Die übrigen Schiffe haben ein einfacheres Netz.

### Im Wrack

- Der **Reaktor** versorgt alles. Schaltest du ihn am Reaktorpult ab oder baust ihn aus, hört auch der Sog im Reaktorraum auf.
- Danach übernimmt die **Akkubank** neben Gang A. In ihr steckt ein einziger Batteriekern. Nimmst du ihn mit, ist das Wrack dunkel.
- Die **Schwerkraftplatten** brauchen Strom. Wer eine loswerden will, schneidet die Platte ab oder kappt ihren Abzweig.
- Jedes Gerät hat seinen **eigenen Abzweig** vom Hauptstrang. Der Hauptstrang läuft vom Turm über Gang A und das Hangardach bis ins Heck.
- Unter dem Hangarboden liegt die **Bunkerleitung**. Sie steht noch unter Druck.

## Bedienen und verbinden (Taste B)

| Pult | Steuert |
|---|---|
| Reaktorpult | Reaktor ein und aus |
| Ladepult | Ladetor |
| Kransteuerung | Greifarm im Laderaum |
| Luftpult (im Wrack im Lager) | Wasser- und Luftaufbereiter |
| Netzpult (im Wrack im Knoten) | zeigt Bruchstellen als Wegmarken |
| Brückenpult, Steuerpult | Triebwerke |
| Ventil am Rohr | sperrt den Treibstoff, stoppt damit ein Leck |

- **Module stecken:** Batteriekern oder Navigationscomputer vor dem leeren Fach loslassen, er rastet ein. Ohne Navigationscomputer zünden die Triebwerke nicht.
- **Flicken:** Drahtspule (Strom, Daten) oder Schlauchkupplung (Treibstoff, Wasser) an die Bruchstelle halten und B drücken. Je drei Stück liegen in der Werkstatt des Frachters und im Lager des Wracks.

## Neue Schiffe bauen

![Sechs Schiffe, ein Baukasten](docs/bilder/schiffe_riss.jpg)

Ein Schiff besteht aus zwei Dateien in `data/schiffe`: dem Bauplan (Rumpfform, Spanten, Räume, Leitungen, Geräte) und der Einrichtung (`..._dinge.json`). Spiel und Zeichnung entstehen beide daraus. Wie das geht, steht in [TECHNIK.md](TECHNIK.md).

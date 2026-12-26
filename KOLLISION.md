# Was der Schneidstrahl trifft

Stand: 26.12.2026.

**Regel:** Der Strahl trifft das sichtbare Modell, nicht die einfache Hülle, mit der Teile aneinanderstoßen. Das gilt für alle losen Teile, alle Module an Halterungen, abgeschnittene Stücke, Rohre, Schiffsteile und Wrackteile im Orbit. Die Logik steht in `world/strahlform.gd`: Jedes Teil in Reichweite bekommt einen unsichtbaren Zwilling mit genau seinem Netz, den nur der Strahl sieht. Zielen, Schnitthilfe und Schneiden benutzen dieselbe Funktion.

**Unverändert:** Stöße, Greifen und Pfoten benutzen weiter die einfachen Hüllen. Genaue Netze wären für bewegte Körper zu teuer und instabil.

## Wo es nicht genau geht

| Modell | Warum nicht | Was stattdessen gilt |
|---|---|---|
| Raumwände, Böden, Decken (`world/builder.gd`) | Der Wandschnitt rechnet Löcher und Türen auf einer ebenen Fläche. Ein genaues Netz würde ihn durcheinanderbringen | ebene Fläche. Fugen, Nieten und Paneele liegen bis zu wenigen Zentimetern davor oder dahinter |
| Kabel und Kabelbäume (`world/cable.gd`) | Sie bewegen sich als Punktkette und haben gar keinen festen Körper | Der Strahl trifft, was dahinter liegt. Durchtrennt werden sie trotzdem, das rechnet der Schneider entlang der Kette |
| Marder, Pip und Mokka mit Fell | Das Fell ist ein Shader, der Körper wird jeden Moment neu geformt | Der Strahl geht durch die eigene Figur hindurch |
| Flammen, Tropfen, Dampf, Leuchtanzeigen | reine Lichteffekte ohne Oberfläche | werden nicht getroffen |
| Aufdrucke und Etiketten | hauchdünn auf dem Modell | zählen als Oberfläche, der Versatz ist unter einem Millimeter |
| Glas | sichtbar durchsichtig, aber fest | wird wie Metall getroffen |
| Gestauchte Teile, die erst im Spiel skaliert werden | Der Zwilling kennt nur echte Größe | die einfache Form |
| Fernbilder und Schattennetze (`mo_*_schatten`, Asteroidengürtel) | Kulisse in der Ferne | nicht schneidbar |

**Kein Modell bleibt wegen seiner Größe ungenau.** Von 599 Modellen haben nur drei Monde (`mo_frost`, `mo_grube`, `mo_hohl`) über 60.000 Dreiecke, und die stehen fest mit eigenem genauem Netz. Sollte je ein loses Teil darüberliegen, behält es seine Hülle (`MEISTE` in `world/strahlform.gd`).

**Behoben:** 25 Teile der kleinen Schiffe (`x_frachter_*`, `x_kreuz_*`, `x_schlepper_*`) hatten keine Kollisionsform und verloren sie beim Loslösen. Sie bekommen jetzt eine Hülle aus ihrem Netz.

Neue Modelle prüfen: `tools/strahlformen.gd` listet Dreieckszahl, fehlende Formen und offene Kanten.

**Noch nicht im Spiel geprüft:** Gemessen ist die Funktion einzeln an einem Triebwerk: Dort lag die alte Hülle bis zu 0,68 m vor dem Netz, jetzt liegt der Treffer genau darauf. Bildrate und Spielgefühl beim Schneiden sind offen.

## Trümmer und Wände

Stand: 26.12.2026, gemessen mit `tools/truemmerprobe.gd` (schneiden, lösen, mit 7 m/s anstoßen, 2,5 s verfolgen). Nicht von Hand gespielt.

| | vorher | jetzt |
|---|---|---|
| Wrack: Stücke, die durch eine Wand fliegen | 12 von 149 | 0 von 149 |

- **Dünne, schnelle Stücke:** Ein 3 cm dicker Splitter springt bei 7 m/s je Rechenschritt 12 cm weit und übersprang die Wand. `flink` in `world/loot.gd` sagt je Teil, ab welchem Tempo das droht, dann rechnet Godot seinen Weg durchgehend. Für alle Teile dauerhaft wäre es zu teuer.
- **Teile, die in der Wand stecken** (Rahmen, Pulte, Bilder): Frisch gelöst gleiten sie zuerst in den Raum (`_aus_der_wand`). Sonst drückte die Physik sie auch zur falschen Seite hinaus.
- **Rest:** Wo Teile ineinander gebaut sind, etwa Hüllenfeld an Hüllenfeld, liegen sie nach dem Lösen noch 3 bis 5 cm übereinander. Teile, die um ein anderes herum gebaut sind (Andockkragen um die Kapsel), kommen nur mit ihm frei.

## Doppeltes und Verstecktes

`bash tools/kartenpruefung.sh [ort ...]` prüft jeden Ort und den Orbit: gleiche Teile am gleichen Platz (DOPPELT), Teile, die zu mindestens einem Drittel in anderen stecken (INNEN), und Sichtbares, das der Schneider nicht kennt (FREMD).

- **Behoben:** Schellen in Steckern, Riegel quer durch den Reaktor, doppelte Halter am Containerträger, Kappen im Bugpanzer, Tankböcke im Tankgestell, übereinanderliegende Strom- und Datenleitungen, Lampen im Kran und im Fels, Kleinkram und Orbitbeute im Inneren massiver Teile.
- **Gewollt:** Rohr- und Kabelenden stecken im Gerät, Durchführungen in der Wand, Kragen über den Hüllenfeldern, der Klemmspant im Fels.
- **FREMD** nennt nur noch Bildschirme, Preisschilder, Leuchtbilder und Fernbilder. Bildschirme verschwinden mit ihrem Gerät.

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

# Konzept: Werft- und Utility-Schiffe

Stand: 27.12.2026, Entwurf. Die Modelle stehen (`models/ut_*.gd`, von Codex), die Module darunter haben noch keine Wirkung. Ansehen: `ort=pruefschiff plan=utility`.

## Worum es geht

Ein Utility-Schiff ist eine fliegende Werkstatt: Container außen auf Rahmen, Schweißarme, Traktorstrahlen, ein Stasefeld für heikle Ladung, Sprengstoff für den Fels. Die Besatzung hat eine Kabine für eine Person, den Rest nimmt Technik ein. Gebaut ist es aus dem, was da war: Gerüstrohr, Klemmlampen, angeschraubte Werkzeugbretter, geflickte Bleche.

**Festgelegt (Wunsch des Users, 27.12.2026)**
- Werftlook: Containerorange und Braun, abgeblätterter Lack, Rost, Dellen.
- Wenig Platz für Menschen, viel für Instrumente und Bildschirme im Grunge-Look.
- Besonders zerbrechlich: Jedes Teil besteht aus vielen einzelnen Stücken und zerfällt beim Schneiden in viele Bruchstücke.
- Für denselben Zweck gibt es mehrere Modelle.

## Gebaut

80 Modelle von Codex in fünf Dateien, Aufträge in `auftraege/ut/`. Jede Gruppe hat mehrere Ausführungen für denselben Zweck.

| Datei | Inhalt | Modelle |
|---|---|---|
| `models/ut_fracht.gd` | Container, Stase, Verpackung, Rahmen | 14 |
| `models/ut_schweissen_arme.gd` | Schweißen, Greifarm-Baukasten | 16 |
| `models/ut_feld_sprengstoff.gd` | Traktorstrahl, Stasefeld, Sprengstoff | 17 |
| `models/ut_geruest_lampen.gd` | Gerüst, Streben, Nachrüstung, Lampen | 22 |
| `models/ut_instrumente.gd` | Monitore, Skalen, Pulte, Kanzel | 11 |

Alle Namen beginnen mit `ut_`. Dreiecke je Teil 800 bis 10000.

## Bergbauflotte (Entwurf)

![Grubenschiff mit den 18 Bordgeräten](docs/bilder/grubenschiff_riss.jpg)
![Bergbauflotte](docs/bilder/bergbauflotte_riss.jpg)

Sechs Rümpfe für die Arbeit am Fels, gezeichnet aus echten Bauplänen (`tools/plan_bergbau.py` schreibt `data/schiffe/bb_*.json`). Als Ort im Spiel sind sie noch nicht eingetragen, Leitungen und Wege sind nicht geprüft. Namen sind Arbeitstitel.

| Rumpf | Länge | Aufgabe |
|---|---|---|
| Späher | 19 m | sucht Adern |
| Sprengboot | 15 m | bricht den Fels auf |
| Hauer | 32 m | bohrt mit dem Bug |
| Grubenschiff | 61 m | bricht, sortiert, schmilzt |
| Erzschütter | 57 m | fährt das Erz in zwölf Silos ab |
| Werfttender | 35 m | repariert und versorgt die anderen |

Neu zeichnen: `python tools/plan_bergbau.py`, dann `godot --path . -s tools/zeichnung.gd -- blatt3 1.0` (oder `blatt4`) und `python tools/zeichnung.py blatt3`.

## Der Look

Der Shader (`kit/surface.gdshader`) blättert den Lack ab und lässt ihn verbeult wirken, aber nur bei Teilen, deren Name mit `ut_` beginnt (`Look.stoff`), und nur auf warm gefärbten, nicht metallischen Flächen. Bildschirme, Gummi, Glas und blankes Metall bleiben unberührt. Die Dellen sind nur Licht und Schatten. Die Form selbst ist dort verbeult, wo Codex sie so gebaut hat: schief eingesetzte Bleche, verbogene Streben, aufgeschweißte Flicken.

## Die neuen Module

Jedes Modul ist ein Vorschlag für einen Steckbrief in `tools/steckbriefe.py`. „Braucht“ meint Strom, wo nichts anderes steht. Die kW-Zahlen sind Schätzwerte.

| Modul | Modelle (Varianten) | Wirkung im Spiel | Braucht |
|---|---|---|---|
| **Stasefeld** | Stasebox, Stasecontainer, Stasegenerator, Stasegitter, Stasekapsel, Feldregler | Loses im Feld steht still. **Wer im Feld schneidet, dessen Bruchstücke bleiben an Ort und Stelle**, statt wegzutreiben. Das macht zerbrechliche Ladung bergbar. Das Gitter schließt eine Luke für Loses, Marder passen durch | 12 kW, Wärme |
| **Traktorstrahl** | Schale, Ring, Stab, Deckenemitter (neben dem vorhandenen Tunnel) | zieht oder stößt Loses entlang der Achse. Der Stab ist ein Handgerät mit kleiner Reichweite | 8 kW |
| **Verpackungsstation** | Verpackungsstation, Palette in Folie, Fassbündel, Kistenstapel | Loses auf dem Drehteller wird zu **einem** Paket gewickelt. Bruchstücke eines Teils als Schrottpaket verkaufen, ohne einzeln zu sammeln, mit etwas Abschlag | 5 kW, Folie |
| **Schweißen** | Schweißarm an der Schiene, Schweißkopf A (Lichtbogen) und B (Laser), Schweißgerät, Schweißzange, Flickplatte | die Zange **verbindet zwei lose Teile dauerhaft**. Eine Flickplatte **schließt ein Loch in der Wand**. Der Arm macht beides von der Schiene aus | 6 kW |
| **Greifarm-Baukasten** | Sockel, Glied lang, Glied kurz, Teleskop, Köpfe: Zange, Kralle, Saugnapf, Werkzeugwechsler, dazu der fertige kleine Arm | wie der Kran, aber aus Teilen zusammensteckbar. Der Kopf entscheidet, was er greift: Zange für Container, Kralle für Schrott, Saugnapf für Glatte | 8 kW |
| **Containerrahmen** | Zurrrahmen 20 Fuß, Zurrrahmen halb, Frachtgabel, Lukendeckel | der Rahmen ist ein Platz für einen Container, der Twistlock hält ihn. Wird der Rahmen zerschnitten, fliegt der Container davon | – |
| **Spezialcontainer** | Werkstatt, Instrumente, offen, halb, Stasecontainer | jeder Container ist ein Ort mit eigenem Inhalt: die Werkstatt hat Werkbank und Werkzeug, der Messstand Skalen, der offene Container Schrott | je nach Inhalt |
| **Sprengstoff** | Sprengkiste, Ladungsrohr, Haftladung, Zündkabelrolle, Zünder, Ladungsregal, Ladegerät, Bohrlochkappe | die Bohrlafette bohrt, das Ladegerät setzt Rohre ins Loch, die Kappe schließt, der Zünder sprengt den Fels in Brocken | Zünder: Handkurbel |
| **Gerüst und Nachrüstung** | Feld, Ecke, Leiter, Konsole, Dach, Haken, dazu Streben, Kreuz, Stütze, Werkzeugbrett, Winde, Schraubstock, Kabeltrommel, Schlauchhalter | Gerüst gibt dem Marder Halt und trägt nachgerüstete Werkzeuge. Das Werkzeugbrett ist der Ort, an dem Handwerkzeuge liegen | – |
| **Lampen** | Klemm, Käfig, Gitter, Magnet, Rundum, Kette, Strahler, kaputt | Licht, aber mit dünnem Glas: Sie zerspringen schon beim Anstoßen in viele Splitter. Jede Variante hat anderen Lichtkegel und Verbrauch | 0,1 bis 1 kW |
| **Instrumente** | Monitorwand, Monitor am Arm, Klappschirm, Skalenwand, Utility-Pult, Servicepaneel, Pegelturm | zeigen den Zustand der Module des Schiffs. Nur wer die Wand vor sich hat, sieht Wärme, Druck und Vorrat auf einen Blick | 1 bis 2 kW |
| **Crew-Ecke** | Mini-Kanzel mit Tür, Ruheplatz, Funktisch | eine Person fliegt das Schiff. Die Kanzel ist die Brücke, sie braucht kaum mehr als einen Sitz | 1 kW |

## Was am Schneiden hängt

- **Viele Teile:** Rohre, Gitter und Gläser sind Einzelkörper. Ein Schnitt durchs Gerüst gibt Dutzende Stücke, die sich nach dem Schnitt gegenseitig anstoßen.
- **Stase gegen Splitter:** Das ist der Gegenspieler zur Zerbrechlichkeit. Zuerst Stasefeld einschalten, dann schneiden, dann alles einsammeln.
- **Schweißen als Gegenstück zum Schneiden:** Jeder Schnitt lässt sich teils zurückholen, aber nie ganz: Eine Naht bleibt sichtbar und senkt den Wert.
- **Wert:** Frisch gestrichene Teile sind mehr wert als kahle. Der Shader sieht das nicht, es müsste im Steckbrief als Zustand stehen.

## Was zuerst eine Wirkung bekommen sollte

1. **Stasefeld.** *Erledigt am 27.12.2026, siehe unten.* Es passt am besten zum Kern des Spiels und braucht nichts Neues außer einem Kraftfeld, das Loses festhält (`world/forces.gd` kennt Felder).
2. **Schweißen mit Flickplatte.** *Erledigt, siehe Werftschiff.* Es schließt die Lücke zwischen Schneiden und Reparieren. Wandloch schließen und zwei Teile verbinden sind klar abgegrenzt.
3. **Verpackung.** *Erledigt, siehe Werftschiff.* Ein Drehteller, ein Auslöser, ein Paket mit Wert. Die Bruchstücke bekommen endlich eine Aufgabe.
4. **Sprengstoff mit Bohrlafette.** *Erledigt, siehe Abbaustation.* Setzt die Abbaustation fort.
5. Danach Greifarm-Baukasten, Instrumente, Lampen. *Alle erledigt, siehe Werftschiff.*

## Geprüft

Härtetest des Schneiders (`tools/schnittprobe.gd`, neun Schnittarten je Modell): 770 Schnitte an allen 80 Modellen.
- **Schnittfläche falsch:** 5 von 770, dazu je 21 und 4 Meldungen „offen“, die der Test selbst als unzuverlässig führt. Vorher bei anderen Modellen: etwa jeder zwanzigste.
- **Bruchstücke:** meist 3 bis 6, das Werkzeugbrett gibt 24, der Instrumentencontainer 14.
- **Langsam:** 42 Schnitte brauchen über 1,5 Sekunden, die größten Container bis 4,6. Das sind die vollen Container mit Einbauten.
- Alle 80 stehen in der Halle (`ort=pruefschiff plan=utility`), ohne Fehler.

## Stasefeld im Spiel

Auf der Abbaustation steht im Leitstand der Rahmen `ut_stasebox` mit drei zerbrechlichen Lampen darin (`world/stasefeld.gd`, Probe `tools/stasenprobe.gd`). B am Rahmen stellt das Feld ein: aus, träge, voll. Es braucht 12 kW, fällt also mit dem Strom aus.
- **Träge:** Alles im Würfel (1,1 m) kriecht höchstens 6 cm/s.
- **Voll:** Alles im Würfel steht still, auch Bruchstücke, die beim Schneiden dort entstehen. Greifen geht weiter, wer ein Stück herausnimmt, hat es wieder frei.
- **Gemessen:** Eine Käfiglampe, zerschnitten und angestoßen. Drei Sekunden später sind die Stücke ohne Feld bis 0,93 m weggetrieben, im trägen Feld 0,18 m, im vollen Feld 0,00 m.
- **Bild:** blau leuchtender Würfel mit weichem Ein- und Ausblenden und einem kleinen Licht.
- **Offen:** Stasecontainer, Stasegitter und Kapsel haben noch kein Verhalten. Die Wärme als Gegenstück fehlt.

## Werftschiff (alles in einem Schiff)

`tools/plan_werftschiff.py` und `world/werftbau.gd` (Aufbau nach dem Muster der Abbaustation, `ort=pruefschiff plan=werftschiff`). Maschinenraum, Werkhalle mit zwei Luken, kleine Brücke. Außen: Greifarm auf dem Dach, zwei Containerrahmen, Traktorschale, Traktorring, Rundumlampen. Plan: 0 Verstöße. Die Wirkungen stehen in `world/werft_*.gd`, Probe `tools/werftschiffprobe.gd`.

| Teil | Wirkung | Gemessen |
|---|---|---|
| Verpackungsstation | Programm „Wickeln“: Loses im Kreis wird nach 3,5 s zu einem Frachtpaket (+10 % Wert, +10 Cr, 1,5 kg Folie, höchstens 12 Stücke, 10 Pakete Folie) | Kiste 5 kg/100 Cr plus Zünder 3 kg/50 Cr werden ein Paket mit 9,5 kg und 175 Cr |
| Schweißarm | Programm „Naht“: verbindet zwei sich berührende lose Teile (Joint, 15 % Wertverlust je Teil) | beide Teile nach 7 s verschweißt, Wert 20 auf 17 |
| Schweißzange (Hand) | Taste B gehalten: verbindet zwei Teile oder schweißt eine Flickplatte an die Wand | Zange noch nicht gespielt, Flickplatte schließt kein echtes Wandloch |
| Traktorschale | ziehen oder stoßen, Reichweite 5/10/18 m, türkiser Kegel | Zug aus 4 m bis 0,29 m; Stoß von 2 m auf 12 m |
| Traktorring, Traktorstab | Förderung entlang der Achse, Handstab zieht mit B | Ring und Stab nicht einzeln geprüft |
| Containerrahmen | Container rasten mit vier Halterungen ein, Schnitt der Halterungen gibt sie frei | Container wird nach 2 s eingerastet |
| Greifarm | Baukasten mit Kopfwechsel (Zange, Kralle, Saugnapf), Antrieb am Stellwerk einschalten, Pult mit B | Klaue 2,4 m bewegt, Zünder gegriffen |
| Monitorwand, Skalenwand, Pegelturm | zeigen echte Werte aus dem Stellwerk (Strom, Geräte, Vorräte) | Bild nachgesehen, Zeiger und Schrift sichtbar |
| Lampen (alle Schiffe) | `ut_lampe_*` leuchten, zerbrechen bei Stoß über 1,8 m/s und streuen Splitter | Strahler bricht beim Stoß, 6 bis 9 Splitter |
| Stasefeld | siehe oben | siehe oben |
| Sprengen (Abbaustation) | Ladungsrohre ins Bohrloch, Kappe drauf, Zünder kurbeln (nicht näher als 6 m), Erzbrocken | 3 Rohre und Kappe geben 18 Brocken (`tools/sprengprobe.gd`, das Kurbeln selbst nicht gespielt) |

Der Greifarm und die meisten Geräte laufen erst, wenn man sie am Stellwerk einschaltet. Lampen hängt `Level.handgeraete()` ein, sie wirken damit in jedem Level.

## Kleine Arbeitsboote

Sechs Boote mit je einer Kabine (oder nur einem offenen Sitz), viel Werkzeug und einem Container angeschnallt oder Platz für einen: Packesel, Karren, Flickkahn, Greifer, Gerüstkahn, Schlepper. Rumpf in rostigem Orange und Braun (`farben` im Plan, jedes Blech anders). Plan `tools/plan_kleinboote.py` schreibt `data/schiffe/kb_*.json`, Blatt `docs/bilder/kleinboote_riss.png` (`godot --path . -s tools/zeichnung.gd -- blatt5 1.0`, dann `python tools/zeichnung.py blatt5`). Noch kein Ort im Spiel.

Dafür 19 neue Teile von Codex (Aufträge `auftraege/klein/`): `models/ut_zurren.gd` (Spanngurt quer und lose, Kettenspanner, Containerwiege ganz und halb, Schlepphaken, Kettenzug, Anschlagpunkte, Riffelblech-Ladeboden) und `models/ut_kabinen.gd` (Einmannkabine geschlossen, als Blase und als offener Käfig, Dachluke, Werkzeugkiste, Werkzeugwagen, Werkzeugausleger, Ersatzteilrack, Gasflaschenrack, Kabelkanal). Alle laden, sind maßhaltig und gebacken; Härtetest 190 Schnitte, 3 mit falschem Deckel. Einen Tippfehler und einen schwebenden Griff habe ich selbst behoben.

### Rohrrig-Boote

Drei weitere Boote im Retrofit-Look mit nachträglich angeschweißtem Rohrgerüst: Rohrkäfer (11 m, Rohrringe, Halbcontainer im Sattel), Mastkahn (13 m, Mast, Seile, Winde) und Rohrlader (17 m, ganzer Container zwischen Seitengerüsten). Plan `tools/plan_rohrboote.py`, Blatt `docs/bilder/rohrboote_riss.png` (`blatt6`). Dafür 13 Teile von Codex in `models/ut_rohrrig.gd` (Strebe, Kreuz, Bogen, Knotenplatte, Rohrring, Dachkäfig, Mast, Sättel, Abspannseile, Leiter, Konsole, Poller), alle ohne Fehler geladen und gebacken. Der Rohrkäfer hat noch kein Bordnetz, sein Rumpf ist für die Akkubank zu schmal.

## Noch nicht geprüft

- Wie die Teile aussehen, wenn sie an Bord stehen (Beleuchtung, Maßstab im Schiff).
- Ob die Dellen bei kleinen Teilen noch gut wirken: Sie hängen vom Maßstab des Modells ab.
- Wie viele Bruchstücke beim Schneiden wirklich entstehen und was das mit der Bildrate macht.
- Alle Wirkungen oben sind Vorschläge. Nichts davon wurde von Hand gespielt, nur gerechnet und im Bild geprüft.
- Werftschiff: kreist seit dem 27.12.2026 am Gürtel und ist von dort zu betreten. Wärme und Stasecontainer fehlen weiter.

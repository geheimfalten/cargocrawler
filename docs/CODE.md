# Code von Cargocrawler

Stand: 30.12.2026, Godot 4.4.1. Dieses Dokument beschreibt Aufbau und Abläufe des Codes. Alle Klassen und öffentlichen Funktionen stehen in der [Codereferenz](CODE_REFERENZ.md), die `tools/doku.py` direkt aus den Skripten erzeugt.

Beschrieben ist nur, was sich im Code belegen lässt. Spielregeln stehen in [REGELN.md](../REGELN.md), Hintergründe in [TECHNIK.md](../TECHNIK.md).

## Inhalt

1. [Überblick](#1-überblick)
2. [Start und Ortswechsel](#2-start-und-ortswechsel)
3. [Ablauf eines Physikschritts](#3-ablauf-eines-physikschritts)
4. [Eingabe](#4-eingabe)
5. [Spielfigur](#5-spielfigur)
6. [Welt und Schiffe](#6-welt-und-schiffe)
7. [Schneiden](#7-schneiden)
8. [Tragwerk](#8-tragwerk)
9. [Bordnetz](#9-bordnetz)
10. [Kabel](#10-kabel)
11. [Lose Teile](#11-lose-teile)
12. [Orbit](#12-orbit)
13. [Spielstand](#13-spielstand)
14. [Modelle und Materialien](#14-modelle-und-materialien)
15. [Daten](#15-daten)
16. [Startargumente](#16-startargumente)
17. [Prüfen und Bauen](#17-prüfen-und-bauen)
18. [Anleitungen](#18-anleitungen)
19. [Wasser](#19-wasser)
20. [Kleben](#20-kleben)

## 1. Überblick

| Ordner | Inhalt |
|---|---|
| `/` | Hauptszene, Anzeige, Menüs, Rucksack, Laden, Speicher |
| `world/` | Orte, Schiffe, Schneider, Bordnetz, Tragwerk, Effekte |
| `player/` | Figur, Kamera, Werkzeuge, Darstellung |
| `orbit/` | bewegtes Feld, Uhrwerk, Sternenkarte, Sprungantrieb |
| `kit/` | Modellbaukasten, Materialien, Shader |
| `models/` | Modelle als Code |
| `tools/` | Backen, Proben, Bilder, Schiffspläne |
| `data/` | Gegenstände, Module, Preise, Texte, Schiffspläne |
| `assets/meshes/` | gebackene Netze und Kollisionsformen |

**Klassen der Orte:**

```text
Baukasten                 Teile setzen, Leitungen legen, Geräte anschließen
└─ Level                  Wrack der Anselm Frey
   ├─ Werft               Schiff aus data/schiffe/NAME.json
   │  ├─ Pruefschiff      Schiff aus tools/schiffbau.py
   │  └─ Neubau           Schiff aus world/neu_NAME.gd
   └─ orbit/feld.gd       bewegtes Feld im Orbit
```

**Koordinaten:** Einheit Meter, +Y oben, −Z vorn (Bug), +X Steuerbord. Schiffspläne zählen `s` vom Heck nach vorn. `Bauplan.p(x, y, s)` rechnet in Weltkoordinaten um: `z = mitte − s`.

**Physik:** Jolt, 60 Schritte je Sekunde, keine globale Schwerkraft, keine Dämpfung (`project.godot`).

| Kollisionsebene | Wert | Konstante |
|---|---|---|
| Welt | 1 | `Player.LAYER_WORLD` |
| lose Teile | 2 | `Player.LAYER_ITEM` |
| Figur | 4 | `Player.LAYER_PLAYER` |

## 2. Start und Ortswechsel

| Szene | Skript | Zweck |
|---|---|---|
| `orbit/orbit.tscn` | `orbit/orbit.gd` | Startszene |
| `main.tscn` | `main.gd` | einzelner Ort ohne Orbit |
| `webstart.tscn` | `webstart.gd` | Startbild der Webversion, lädt die Modelle nach |

`orbit.gd` erbt von `main.gd`. `touch.gd` ist als Autoload `Touch` in jeder Szene vorhanden.

**Wahl der Ortsklasse in `main.gd`:**

| Name des Orts | Klasse |
|---|---|
| `wrack` | `Level` |
| beginnt mit `neu_` | `Neubau` |
| steht in `NACH_RICHTLINIE`, oder der Plan hat `paneele` und keine `luken` | `Pruefschiff` |
| alles andere | `Werft` |

**Aufbau in `main.gd`, `_ready()`:**

1. `Speicher.tor()`: laden, speichern oder beenden
2. Tasten, Umgebung, Effekte
3. Ort bauen
4. Figur setzen, dann Beute und Schnitte des letzten Besuchs anwenden
5. Kamera, Darstellung der Figur, Schnittwerkzeug, Scanner
6. Anzeige, F5-Menü, Katalog, Rucksack
7. je nach Schiff: Laden, Zentralcomputer, Automatik

**Ortswechsel:** `wechseln(ziel)` merkt eigenes Schiff, angebrachte Geräte, Beute und Schnitte. Danach lädt es die Zielszene. `_stand` ist statisch und überlebt den Szenenwechsel.

**Beute:** Jedes lose Teil bekommt beim Aufbau einen Schlüssel aus Modell und Startplatz. Was beim Verlassen fehlt, wird beim nächsten Besuch entfernt.

## 3. Ablauf eines Physikschritts

**`main.gd`, `_physics_process()`:**

1. Eingaben in Absichten übersetzen (`p.move`, `p.brake`, `p.cutting` …)
2. übernommenen Greifarm steuern
3. zielen: loses Teil, festes Teil und Pult im Blick
4. Schnittwerkzeug weiterführen
5. freien Strahl an den Schneider geben
6. alle Kabel rechnen
7. Abreißen prüfen
8. alle 15 Schritte: Bergenetz, Sparmodus im Browser
9. Oben-Richtung der Kamera bestimmen

**`player/player.gd`, `_physics_process()`:**

`Aufprall → Kraftfelder → Umgebung tasten → Zieltempo → Gliedmaßen → Körpergefühl → Düsen → Ausrichtung → Taille → Tragen → Zerren → Strahl → Schwanz`

## 4. Eingabe

`main.gd` legt die Aktionen in `_keys()` an. Weitere Tasten werten die einzelnen Skripte selbst aus.

| Taste | Wirkung | Stelle |
|---|---|---|
| W A S D, Leertaste, Strg | bewegen | `main.gd` |
| Q, E | rollen | `main.gd` |
| Umschalt, X | Sprint, bremsen | `main.gd` |
| R, L | schlaff, Lampe | `main.gd` |
| linke Maustaste | greifen, loslassen, Zange schließen | `main.gd` |
| rechte Maustaste, Mausrad | schneiden, Strahllänge | `main.gd` |
| 1 bis 4 | Frei, Schwert, Rechteck, Kreis | `main.gd` |
| 5, 6, 7, J | Ladung, Mine, Blaster, zünden | `player/sprengzeug.gd` |
| 8, H | Kabelschießer, letzter Schuss zurück | `player/kabelschiesser.gd` |
| 9, H | Schleppnetz, öffnen und einpacken | `player/fischernetz.gd` |
| F, G, V | werfen, Fackel, Scanner | `main.gd` |
| B | Pult bedienen, Leitung flicken | `main.gd` |
| T, C | Beutel auf- und absetzen oder einstecken, Beutel öffnen | `rucksack.gd` |
| N | Seesack | `seesaecke.gd` |
| Tab | Teilekatalog | `katalog.gd` |
| M | Sternenkarte | `orbit/karte.gd` |
| F1, F2, F3, F5, F11 | Hilfe, nächster Ort, Figur, Ortsmenü, Vollbild | `main.gd`, `player/auswahl.gd`, `debugmenue.gd` |

Ob die Maus gefangen ist, fragt der Code über `Maus.modus` ab, damit Touch denselben Weg nimmt. `bot = true` schaltet die Tastatureingabe ab. Damit steuern die Proben das Spiel.

## 5. Spielfigur

`Player` besteht aus zwei Starrkörpern, Brust und Becken. Die vier Gliedmaßen (`Limb`) erzeugen Kräfte und Gegenkräfte am Halt.

| Zustand | Bedeutung |
|---|---|
| `FREE` | frei |
| `SWING` | unterwegs zum Halt |
| `PLANT` | hat Halt |
| `WORK` | trägt, zerrt oder führt den Strahl |
| `SHOVE` | schiebt etwas weg |

**Eingänge:** `move`, `view`, `sprint`, `brake`, `relax`, `cutting`, `aim_point`.

**Wichtige Funktionen:**

| Funktion | Aufgabe |
|---|---|
| `teleport()` | Figur versetzen |
| `grab()`, `drop()`, `throw_held()` | loses Teil greifen, loslassen, werfen |
| `take_hold()`, `let_go()` | an festem Teil zerren |
| `verwandeln()` | andere Körpermaße übernehmen |
| `platz_fuer()` | Platz für einen anderen Körper suchen |

**Weitere Skripte:**

| Datei | Aufgabe |
|---|---|
| `player/koerperbau.gd` | Maße des Körpers |
| `player/player_view.gd` | Darstellung |
| `player/gang.gd`, `player/regung.gd`, `player/gemuet.gd` | Gang, Feinbewegung, Haltung |
| `player/fell.gd` | Fell |
| `player/camera_rig.gd` | Kamera |
| `player/traglast.gd` | Modul auf dem Rücken |

## 6. Welt und Schiffe

### Gemeinsamer Aufbau

Wrack und Schiffe besitzen dieselben Bausteine:

| Feld | Klasse | Aufgabe |
|---|---|---|
| `plan` | `Bauplan` | Maße und Listen aus dem Schiffsplan |
| `trag` | `Tragwerk` | hält zusammen, was verbunden ist |
| `netz` | `Stellwerk` | Strom, Treibstoff, Wasser, Daten |
| `cutter` | `Cutter` | Schneiden |
| `sight` | `Sight` | Sichtbarkeit nach Räumen |
| `walls` | `Array[Wall]` | schneidbare Raumwände |
| `rooms` | `Dictionary` | Raumname → Quader |

**Räume:** `Builder` baut Wände als Rand aneinanderliegender Quader. Wo sich zwei Räume berühren, entsteht eine Öffnung.

**Sichtbarkeit:** `Sight` zeichnet nur, was vom aktuellen Raum aus sichtbar sein kann. Die Zuordnung läuft über Metadaten am Knoten:

| Metadatum | Bedeutung |
|---|---|
| `was` | Modell- oder Bauteilname |
| `raum` | Raum für die Sichtbarkeit |
| `draussen` | gehört nach draußen |
| `schale` | Teil der Hülle |
| `anteil` | Anteil am ursprünglichen Teil |

**Handgeräte:** `handgeraete()` hängt an jeden Ort die Logik für tragbare Werkzeuge, Schiebetüren, Erde und Wasser sowie Lampen.

### Schiffe aus Plänen

`tools/plan_*.py` schreibt `data/schiffe/NAME.json`. `Werft` oder `Pruefschiff` baut daraus das Schiff. Die Anleitung steht in [SCHIFFBAU.md](../SCHIFFBAU.md).

### Schiffe aus Einzelteilen

`Neubau` lädt `world/neu_NAME.gd` und ruft `bauen(self)` auf. Der Entwurf setzt jedes Teil selbst.

| Baustein | Baut |
|---|---|
| `block()` | Quader |
| `zylinder()`, `profil_z()`, `prisma_x()` | weitere Grundkörper |
| `netzteil()` | eigenes Netz aus einem `MeshKit` |
| `modell()`, `modell_an()`, `modul_an()` | gebackenes Modell, Modell mit Halterung |
| `rumpfabschnitt()`, `ringplatte()`, `ringdeck()` | Rumpf zwischen Querschnitten |
| `fenster()`, `portal()` | Öffnungen |
| `deckenlicht()`, `lichtband()`, `arbeitslicht()` | Lampen |
| `geraet()` | Gerät im Bordnetz |
| `netzdose()`, `netzanschluss()` | Anschlussstellen |
| `kabel()`, `rohrweg()` | bewegliches Kabel, hohles Rohr |
| `zange()` | steuerbare Zange |
| `freiraum()` | Bereich, der leer bleiben muss |

`Neubau.anschluss(b, n, groesse)` berechnet die Lage eines neuen Teils an der Fläche `n` eines vorhandenen.

**Eigenprüfung:** `pruefen_und_verbinden()` vergleicht alle Teilepaare und verbindet, was sich berührt.

| Meldung | Auslöser |
|---|---|
| `Ueberschneidung` | mehr als 30 mm ineinander |
| `Befestigung zu tief` | mehr als 15 mm ineinander |
| `zu enge Fuge` | parallele Flächen mit weniger als 10 mm Abstand |
| `frei schwebend` | keine Verbindung zu einem Bezugsteil |
| `Freiraum … blockiert` | Teil in einem freigehaltenen Bereich |
| `Geraet ohne verlegten Weg` | Anschluss ohne Leitung |
| `Geraet ohne Betrieb` | Gerät läuft nach dem Aufbau nicht |

**Schiffe mit eigener Logik:**

| Datei | Aufgabe |
|---|---|
| `world/zange.gd` | zweiseitige Zange, baut auf `ShipArm` auf |
| `world/fahrkorb.gd` | fahrender Arbeitskorb |

## 7. Schneiden

### Beteiligte

| Klasse | Aufgabe |
|---|---|
| `CutTool` | Schnittform, Vorschau, Fahrt des Strahls |
| `Cutter` | sammelt Strahlbahnen, startet Aufträge, setzt Ergebnisse ein |
| `Slicer` | trennt Dreiecksnetze, kennt keine Szene |
| `Brocken` | prüft, welche Stücke sich wirklich berühren |
| `Wall` | Schlitze und Löcher in Raumwänden |
| `Strahlform` | trifft das sichtbare Modell statt der einfachen Kollisionshülle |
| `Seam` | Glühspur |

`Cutter.fixed` enthält alle festen schneidbaren Teile als `Solid`. Lose Teile bekommen ein `Solid`, solange an ihnen geschnitten wird (`Cutter.live`).

### Ablauf

1. **Sammeln:** `beam()` legt die Bahn je Teil als ebene Keile ab. `schneiden()` übernimmt fertige Formen.
2. **Auftrag:** `_start()` gibt die Rechnung an den `WorkerThreadPool`. Höchstens zwei Teile und zwei Wände laufen gleichzeitig. Ohne Threads teilt `Pace` die Rechnung in Häppchen.
3. **Gitter:** `Slicer.lattice()` legt Zellen auf die Oberfläche. `sever()` kappt Verbindungen, `flood()` findet getrennte Gruppen.
4. **Teilen:** `cut_solid()` zerlegt das Netz und schließt die Schnittflächen.
5. **Lupe:** `lupe()` sucht mit feinerem Gitter nach kleinen Kernen.
6. **Kontakt:** `Brocken.ordnen()` ordnet Stücke, die sich nicht berühren, getrennt ein.
7. **Einsetzen:** `_collect()` holt das Ergebnis ab. `_split_fixed()` und `_split_loot()` ersetzen das alte Teil.

Gehaltene Stücke bleiben fest, alle anderen werden zu `Loot`. Ein durchtrenntes Teil behält den Ursprung des Ganzen; daran erkennt `Schnittstand` es wieder.

### Wände

`Wall` führt Schlitze als Flächen auf der Wand. Schließt sich ein Schlitz zum Ring, fällt der Kern heraus.

### Schnittstellen für Proben

| Aufruf | Zweck |
|---|---|
| `beam_auf(teile, a, b, joined)` | nur bestimmte Teile schneiden |
| `busy()` | Rechnung noch offen |
| `loosen(solid, tempo)` | festes Teil ganz lösen |
| `stats` | Zahl der Schnitte, längste Rechnung |

## 8. Tragwerk

`Tragwerk` speichert Verbindungen zwischen Teilen: `{at, a, b}`. `b == null` bedeutet Verbindung zu einem Raumkasten.

| Funktion | Aufgabe |
|---|---|
| `tie(a, b, at)` | Verbindung anlegen |
| `halt(solid, n)` | Verbindungen je Schnittstück zählen |
| `umhaengen(alt, neu)` | Verbindungen auf Schnittstücke übertragen |
| `weg(n)` | Teil entfernen |

| Klasse | Was stehen bleibt |
|---|---|
| `Tragwerk` | alles mit Verbindung zu einem Raumkasten |
| `NeubauTragwerk` | der größte zusammenhängende Rest |

`NeubauTragwerk` misst die Größe als Summe der Quaderinhalte. Beide lösen getrennte Teile einzeln über `Cutter.loosen()`.

## 9. Bordnetz

### Aufbau

| Begriff | Bedeutung |
|---|---|
| Medium | `strom`, `sprit`, `wasser`, `daten` |
| Anschluss | Name eines Knotens im Netz |
| `Strang` | Leitung zwischen zwei Anschlüssen, aus einzelnen Stücken |
| `Geraet` | Quelle, Verbraucher, Verteiler oder Pult |

**Felder eines Geräts:**

| Feld | Bedeutung |
|---|---|
| `gibt` | Medium → Anschluss, den es versorgt |
| `braucht` | Medium → Anschluss, der versorgt sein muss |
| `leitet` | Medium → verbundene Anschlüsse |
| `mit` | Geräte, die ebenfalls laufen müssen |
| `steuert` | Geräte, die ein Pult schaltet |
| `geduld` | Sekunden Weiterlauf ohne Versorgung |
| `licht` | Räume, deren Lampen daran hängen |

### Rechnung

1. Alle zehn Physikschritte sucht `_physics_process()` zerstörte Leitungsstücke.
2. `rechnen()` breitet jedes Medium von den laufenden Quellen aus. Ein Strang mit Bruch leitet nicht.
3. Jedes Gerät prüft, ob es heil, eingeschaltet und versorgt ist.
4. Das wiederholt sich, bis sich nichts mehr ändert, höchstens achtmal.
5. Offene Treibstoff- und Wasserleitungen unter Druck bekommen ein `Leck`.

Zwei Einspeisungen halten einen Abschnitt am Laufen, wenn nur eine davon bricht.

`Stellwerk` ergänzt Leistung, Druck, Wärme und Vorrat. Die Kennwerte stehen als Konstanten am Dateianfang.

**Flicken:** Kabelspule für Strom und Daten, Schlauchkupplung für Treibstoff und Wasser (`Netz.FLICKT`).

## 10. Kabel

`Cable` ist eine Punktkette nach Verlet mit höchstens 48 Punkten.

| Feld | Bedeutung |
|---|---|
| `pts`, `prev` | Lage jetzt und im letzten Schritt |
| `rest` | Ruhelängen |
| `pinned` | feste Punkte |
| `fray_a`, `fray_b` | ausgefranste Enden |

`cut(i, wo)` trennt die Kette in zwei eigenständige Hälften und meldet `was_cut`. Gerechnet werden Kabel von `main.gd` über `step()`.

**In neuen Schiffen** setzt `Neubau` zwei Zusatzfelder: `nb_schnitt` übernimmt die Schnittbehandlung, `nb_bewegt` kennzeichnet mitgeführte Kabel. Ein Schnitt unterbricht den zugehörigen `Strang`.

## 11. Lose Teile

`Loot` ist ein `RigidBody3D`. `Loot.all` listet alle Teile der Szene.

| Feld | Bedeutung |
|---|---|
| `mounts` | Halterungen; solange vorhanden, ist das Teil eingefroren |
| `share` | Anteil am ursprünglichen Bauteil |
| `piece` | abgeschnittenes Stück |
| `is_module` | Schiffsmodul |
| `note` | Text eines Erinnerungsstücks |

`Loot.make(id, titel, kg, wert)` erzeugt ein Teil. Das Netz kommt aus `assets/meshes/ID.res`. Mit der letzten Halterung löst sich das Teil und sendet `came_loose`.

**Bergenetz:** Lose Teile im Bereich `Level.NET` werden zur Hälfte ihres Werts verkauft. Erinnerungsstücke nimmt es nicht an. In `Neubau`-Schiffen ist es abgeschaltet. Im Orbit ersetzt `orbit.gd` diese Funktion durch eine eigene.

## 12. Orbit

| Datei | Aufgabe |
|---|---|
| `orbit/orbit.gd` | Szene, Übergang von Schiff zu Schiff |
| `orbit/feld.gd` | ein Ort im Sonnensystem mit allem, was dort fährt |
| `orbit/uhrwerk.gd` | Bahnen, Besuche, Zusammenstöße, ohne Szene |
| `orbit/takt.gd` | ruft das Uhrwerk am Ende des Physikschritts auf |
| `orbit/rumpf.gd` | bewegter Rumpf mit schneidbaren Teilen |
| `orbit/huelle.gd` | Schiff als einzelnes Netz, solange man nicht dort ist |
| `orbit/system.gd` | Himmelskörper und Orte als Daten |
| `orbit/schnitt.gd` | Schneider für bewegte Rümpfe |
| `orbit/marder.gd` | Figur im bewegten Feld |
| `orbit/karte.gd`, `orbit/sprung.gd` | Sternenkarte, Sprungantrieb |

**Bezugssystem:** `Uhrwerk.anker` ist das Schiff, von dem aus gerechnet wird. Es steht in der Szene still, alles andere bewegt sich daran vorbei.

**Zwei Fassungen eines Schiffs:** Das Schiff, bei dem man ist, steht mit allen Räumen im Feld. Die anderen sind Hüllen aus `assets/huellen/`. Kommt man heran, tauscht `_heran()` die Fassung aus.

**Klasse des Innenraums:**

| Schiff | Skript |
|---|---|
| `wrack` | `orbit/kern_wrack.gd` |
| `neu_…` | `orbit/kern_neu.gd` |
| nach Richtlinie | `orbit/kern_pruef.gd` |
| übrige | `orbit/kern_werft.gd` |

## 13. Spielstand

`Speicher` schreibt `user://spielstand.res` bei jedem Ortswechsel und beim Beenden. `FELDER` listet alle gespeicherten statischen Variablen.

**Sicheres Schreiben:** erst `spielstand_neu.res`, danach umbenennen.

**Nicht gespeichert wird** ohne Fenster, mit Prüfskript oder mit `ort=`, `plan=` oder `flug`. Ausnahme: `speicher=DATEI`.

**Neues Feld speichern:** Eintrag `[Schlüssel, Skript, statische Variable]` in `FELDER`. Passen alte Dateien nicht mehr, `FORM` erhöhen.

`Schnittstand` hält fest, was an einem Ort zerschnitten ist: `anfang()` nach dem Aufbau, `laden()` mit altem Stand, `merken()` beim Verlassen.

## 14. Modelle und Materialien

### Vom Code zum Netz

```text
models/DATEI.gd  →  MeshKit  →  tools/bake.gd  →  assets/meshes/ID.res + ID_form.res
```

Eine Modelldatei hat `ids()` und `build(id)`:

```gdscript
extends RefCounted
# Modell mit einer Platte und einem Bolzen


static func ids() -> PackedStringArray:
	return ["beispielplatte"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"beispielplatte":
			k.mat(Color("8f969a"), 0.4, 0.55).box(Vector3(0.6, 0.05, 0.4), 0.01)
			k.mat(Color("8a8580"), 0.8, 0.4).bolt(Vector3(0.2, 0.025, 0.1), Vector3.UP, 0.012)
	return k.recenter()
```

**`MeshKit`:**

| Gruppe | Funktionen |
|---|---|
| Material | `mat(farbe, metall, rauheit, leuchten)` |
| Lage | `push()`, `push_x()`, `push_dir()`, `pop()` |
| Körper | `box()`, `cyl()`, `sphere()`, `ellipsoid()`, `torus()`, `tube()`, `lathe()`, `extrude()`, `frame()` |
| Zubehör | `bolt()`, `label()`, `add_kit()` |
| Ergebnis | `commit()`, `aabb()`, `tri_count()` |

**Daten je Eckpunkt:** `COLOR` Farbe, `UV` Leuchten und Kantenabrieb, `UV2` Metall und Rauheit. Dadurch genügt ein Material je Netz.

**`Look`:** `variant()` Grundmaterial, `lack()` abblätternder Lack, `eis()` mattes Eis, `skin()` Figur, `glow()` leuchtend. `stoff(id, …)` wählt nach dem Modellnamen.

`tools/bake.gd` schiebt Teile mit kleinen Lücken zusammen und meldet größere mit `PRUEFEN`. Regeln für Modelle: [MODELL_VORGABEN.md](../MODELL_VORGABEN.md).

## 15. Daten

| Datei | Inhalt |
|---|---|
| `data/items.json` | kleine Gegenstände |
| `data/module.json` | Steckbriefe der Module, erzeugt von `tools/steckbriefe.py` |
| `data/katalog.json` | Texte des Teilekatalogs |
| `data/masse.json` | Maße der Modelle, erzeugt von `tools/masse.gd` |
| `data/orte.json` | Bestand je Ort, erzeugt von `tools/ortsregister.gd` |
| `data/handel.json`, `data/markt.json` | Preise und Wirtschaft |
| `data/post.json`, `data/papiere.json` | Schriftstücke |
| `data/datenmodule.json` | Inhalt der Datenkassetten |
| `data/schiffe/*.json` | Schiffspläne |

Erzeugte Dateien nicht von Hand ändern, sondern das Werkzeug erneut ausführen.

## 16. Startargumente

Argumente stehen hinter `--`:

```powershell
& "$env:APPDATA\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe" --path . -- ort=neu_sonnenuhr
```

| Argument | Wirkung |
|---|---|
| `ort=NAME` | dort beginnen |
| `ort=ZAHL` | Ort im Sonnensystem |
| `ort=pruefschiff plan=NAME` | anderen Plan ansehen |
| `flug` | eigenes Schiff gilt als flugbereit |
| `bei=NAME` | neben einem Wrackstück beginnen |
| `neu` | neues Spiel, alter Stand bleibt als `spielstand_alt.res` |
| `speicher=DATEI` | andere Speicherdatei |
| `touch` | Touch-Steuerung |
| `haeppchen` | Schneiden ohne Threads |
| `ohneblende` | ohne Verdeckungsprüfung |
| `sparen` | Sparmodus der Webversion |
| `ohnefell`, `ohnegang`, `ohneregung`, `ohnegefuehl` | Teil der Figur abschalten |

## 17. Prüfen und Bauen

Die Befehle dieses Abschnitts laufen in Git Bash. `. tools/env.sh` setzt `$GODOT`.

```bash
. tools/env.sh
"$GODOT" --headless --path . --check-only -s world/netz.gd
```

| Zweck | Befehl |
|---|---|
| Dateien einlesen | `"$GODOT" --headless --path . --import` |
| Modelle backen | `"$GODOT" --headless --path . -s tools/bake.gd -- DATEI:MODELL` |
| Bewegung | `bash tools/tests.sh` |
| neues Schiff vollständig prüfen | `bash tools/schiffpruef.sh neu_NAME` |
| feste Teile zerschneiden | `"$GODOT" --headless --fixed-fps 60 --path . -s tools/loesen.gd -- ort=NAME teile` |
| Zange | `"$GODOT" --headless --fixed-fps 60 --path . -s tools/zangenprobe.gd -- neu_nahtfalter` |
| Ringstrom und Körbe | `"$GODOT" --headless --fixed-fps 60 --path . -s tools/ringprobe.gd` |
| Spielstand | `tools/speicherprobe.gd`, Aufruf im Dateikopf |
| Webversion | `bash tools/web_bauen.sh` |
| diese Referenz | `python tools/doku.py` |

Alle weiteren Werkzeuge stehen am Ende der [Codereferenz](CODE_REFERENZ.md#werkzeuge).

**`--fixed-fps 60`** gibt den Proben einen festen Zeitschritt.

**Nach neuem `class_name`:** einmal `--import` ausführen, damit Godot die Klasse kennt.

## 18. Anleitungen

### Neues Schiff aus Einzelteilen

Datei `world/neu_probe.gd`:

```gdscript
extends RefCounted
# kleinstes Schiff: Deck mit Pfosten


static func namen() -> Dictionary:
	return {"pr_deck": "Deck", "pr_pfosten": "Pfosten"}


func bauen(w: Neubau) -> void:
	w.plan.d.titel = "Probe"
	w.start = Vector3(0, 1.2, 0)

	var deck := Neubau.kasten(Vector3.ZERO, Vector3(4, 0.2, 6))
	w.block("pr_deck", deck, Color("67767a"))
	w.bauteil("pr_deck").set_meta("nb_wurzel", true) # Bezug der Eigenprüfung

	var pfosten := Neubau.anschluss(deck, Vector3.UP, Vector3(0.2, 1.0, 0.2))
	w.block("pr_pfosten", pfosten, Color("e6ad36"))
```

Start mit `ort=neu_probe`. `namen()` liefert die Bezeichnung beim Lösen, der längste passende Namensanfang gilt.

### Neues Gerät im Bordnetz

```gdscript
w.geraet({
	"n": "pumpe",
	"t": "Pumpe",
	"steht": "pumpe_gehaeuse", # Kennung des Bauteils
	"braucht": {"strom": "pumpe_ein"}
})
w.netzanschluss("pumpe_ein", "pumpe_gehaeuse", stecker)
w.kabel("pumpenkabel", "verteiler_aus", "pumpe_ein", weg)
```

`stecker` ist ein Punkt am Gehäuse, `weg` eine `PackedVector3Array` vom ersten bis zum letzten Anschluss. Der Anschluss `verteiler_aus` muss an einer Quelle oder einem leitenden Gerät hängen.

### Neue Probe

1. `extends SceneTree`, Einstieg `_initialize()`
2. `Main.ort` setzen, `Main._befehl = false`
3. `main.tscn` laden, `bot = true`
4. warten, bis `p` und `rucksack` vorhanden sind
5. Ergebnis je Zeile mit `ok` oder `FEHLER` ausgeben, danach `quit()`

Vorlage: `tools/ringprobe.gd`.

### Kommentare

- Stichworte statt Sätze
- Einheit bei Zahlen: `## m/s`, `## kW`
- Aufbau von Wörterbüchern und Listen: `## Name -> Gerät`
- Grund nur bei überraschendem Code
- kein Kommentar, der den Namen wiederholt

## 19. Wasser

| Datei | Aufgabe |
|---|---|
| `world/wasser.gd` | freies Wasser: Teilchen, Stöße, zusammenhängende Stücke |
| `world/wasserbild.gd` | Oberfläche |
| `world/wasserwerk.gd` | Tanks, Saugdüse, Rohre, Strom, Löschen, Kälte |
| `kit/wasser_fleck.gdshader`, `kit/wasser_haut.gdshader` | weiche Flecken im Nebenbild, daraus die Haut |
| `kit/wasser_kugel.gdshader` | Ersatz für den einfachen Renderer |
| `kit/wasser_tank.gdshader` | Füllung im Tank |

**Teilchen:** höchstens 200 je Ort (`Wasser.MOST`), im Web 90. Jedes trägt Liter, Tempo, Verschmutzung und Frost. Ist die Grenze erreicht, verschmelzen nahe Teilchen; Menge und Impuls bleiben erhalten.

**Takt:**

1. Kräfte und Kopien vorbereiten, Auftrag an den `WorkerThreadPool`
2. Thread: Nachbarn, Druck und Zusammenhalt, Figur, Zähigkeit, Stücke
3. Wandkontakt per Strahl, je Physikschritt die Hälfte der Teilchen
4. Übernahme, Stöße auf lose Körper und Figur

Gerechnet wird mit 30 Hz, in Ruhe mit 15 Hz. Liegt alles still, schläft das Wasser.

**Zugang:** `Wasser.bei(level).dazu(ort, tempo, liter)` für ein Teilchen, `schwall()` für viele.

**Tanks:** `BEHAELTER` in `world/wasserwerk.gd` nennt Inhalt und Hohlraum je Modell. Im Tank gibt es nur Füllstand und Schwappmasse. Sie läuft frei bis zur Wand und tauscht dort Impuls mit dem Tank. Der bewegliche Anteil ist `Liter × (1 − Füllgrad)`. Nach einem Schnitt prüft `_undicht()`, ob der Hohlraum offen ist; dann wird der Inhalt an seiner Stelle zu freiem Wasser.

**Strom:** `_strom()` verbindet offene Kabelenden, die dasselbe Stück Wasser berühren, durch einen vorübergehenden `Strang`. `_enden_ziehen()` zieht dabei die beiden Enden einer Schnittstelle bis auf 0,28 m zusammen.

**Treibstoff:** `Wasser.sprit(level)` ist eine zweite, unvermischte Flüssigkeit mit denselben Regeln, höchstens 110 Teilchen. `world/feuer.gd` hängt an jedes Teilchen einen `Tropfen` mit Luft und Glut. Nahe Flammen werden als eine gezeichnet.

**Testort:** `world/neu_wasserkammer.gd`, Start mit `ort=neu_wasserkammer`. Tanks, Becken, Saugdüse, Sichtrohre und Flamme setzt `_kammer()` in `world/wasserwerk.gd`. Die Tanks stammen aus `models/ut_wasser.gd`.

**Wasserhalle:** `world/neu_wasserhalle.gd`, Start mit `ort=neu_wasserhalle`: 12.000 l in 400 Teilchen, zwei Schwallwände. `world/wasserschwung.gd` füllt sie und schaltet am Wandschalter zwischen ruhig, schaukeln und Schwere nach unten. Die Teilchenzahl eines Orts steht in der Meta `wasser_most` des Levels. Probe: `… -s tools/hallenprobe.gd`

**Proben:**

| Befehl | Prüft |
|---|---|
| `"$GODOT" --headless --fixed-fps 60 --path . -s tools/wasserprobe.gd` | Masse, Schnitt, Saugen, Löschen, Frost, Figur |
| `… -s tools/wasserprobe.gd -- strom` | Leiten und Stromschlag |
| `… -s tools/wasserprobe.gd -- strom kammer` | dasselbe am Prüfkabel der Wasserkammer |
| `"$GODOT" --path . --resolution 1280x720 -s tools/wasserkosten.gd` | Zeit je Bild |

## 20. Kleben

`world/kleber.gd`, Taste K. `Kleber.bei(level).taste()` macht das Gehaltene klebrig. Beim nächsten Kontakt ruft es `haften()`:

| Grund | Verbindung |
|---|---|
| Wand, festes Teil | Loot eingefroren, Klebstelle als Halterung in `level.brackets` |
| loses Teil, bewegter Körper | starres `Generic6DOFJoint3D` |

Lösen: K darauf, Klebstelle durchschneiden oder abreißen. Verschwindet der Grund, löst es sich selbst. Der Spielstand merkt sich Klebstellen an festem Grund, Verbindungen zwischen losen Teilen nicht.

**Schleimdose:** `player/schleimdose.gd`, Taste 0, Form `CutTool.SCHLEIM`. Ein Klecks hängt als Kind an dem Körper, den er trifft. `_beruehren()` sucht Loses im Umkreis und ruft `Kleber.haften()` am Klecks. Höchstens 40 Kleckse je Ort. Nach dem Lösen klebt ein Teil 2,5 s nicht neu. Der Spielstand merkt sich Kleckse an festem Grund.

Proben: `… -s tools/klebprobe.gd`, `… -s tools/schleimprobe.gd`

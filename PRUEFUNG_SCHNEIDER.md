# Prüfung des Schneiders

Stand: 25.12.2026, erster Durchgang auf Schneider-Stand `00fdab0`. Geprüft wurden alle 466 Modelle und 96 im Code gebaute Teile (Schellen, Rohre, Spanten) mit je fünf Schnitten, dazu die neun Orte, die man mit F2 erreicht.

## Das Wichtigste

1. **Bergen lohnt sich bei fest verbauten Modulen nicht.** Wer einen Reaktor im Geologieschiff am Stück löst, bekommt 4 statt 650 Cr, und er wiegt 279 statt 60 kg. Das betrifft 26 der 38 Module mit Steckbrief.
2. **Der freie Schnitt beginnt rund 30 cm neben dem Fadenkreuz**, weil die Kamera beim Drücken zur Seite springt.
3. **Langsames Ziehen reißt den Strahl zu Halterungen hin**, bis zu 17 cm neben die Linie.
4. **Etwa jeder zwanzigste Schnitt lässt ein sichtbares Loch**, meist wenn er längs dicht an einer parallelen Fläche verläuft.
5. **Neun Geräte am Bordnetz haben noch keinen Steckbrief**, darunter sechs Triebwerke und der große Bordreaktor.

**Behoben:** die Wartungsluke (in `00fdab0`, hier nachgeprüft) und das Mausrad während einer laufenden Form.

## Zweite Runde, 25.12.2026 abends

Der Text darunter beschreibt den Stand vor dieser Runde.

| | Änderung | Commit | Nachweis |
|---|---|---|---|
| B1 | Der Schnitt beginnt am Fadenkreuz: Kamera hält das Ziel, der Strahl zündet erst, wenn die Pfote darauf zeigt | `9d12310`, `6d6fb02` | erster Schnittpunkt 2 statt 27 bis 35 cm daneben |
| B2 | Einrasten nur beim Ansetzen, nie im Zug | `ffb79b5` | im Zug 0 cm Abweichung statt bis zu 17 |
| B3 | Linksklick bricht eine laufende Form ab, was geschnitten ist, bleibt | `f19c6b0`, `ffb79b5` | Abbruch am Werkzeug geprüft, der Mausklick selbst nicht |
| L3 | Neben einer gleichgerichteten Fläche wird die Fuge schmaler. Die vermutete Ursache stimmte | `fdfaf9a` | 105 betroffene Modelle ohne `hk_ring` nachgemessen: 122 Löcher auf 38, kein neues |
| L4 | Kreis am Tank: Er war größer als der Tank und lief daran vorbei. Jetzt sagt ein Hinweis, dass die Form daneben geht | `f19c6b0` | Hinweis selbst ungeprüft |
| | Die Schneidhilfe rechnet mit der gekauften Schnitttiefe (3 m) | dieser Commit | nur gelesen, ungeprüft |

**Weiter offen:** Tank über Wand und Tür schräg links (schwanken von Lauf zu Lauf), Rohrschott (`rohrbuendel` 23 cm nicht getrennt), Tisch mit Rohr darin (schwankt), Schnittdauer auf dem Zielrechner. Die Überstände an Spanten traten im Wrack nicht mehr auf, Tanker und Containerträger sind ungeprüft.

**Bergewert:** fertig vorbereitet, aber nicht eingebaut. Er wartet auf die Entscheidung des Autors.

## Schneiden im Level

Vorschläge, nichts davon ist gebaut. Jeder nutzt nur, was der Schneider schon kann.

| | Hindernis | Warum es Spaß macht | Ort im Levelplan |
|---|---|---|---|
| 1 | **Reihenfolge:** Ein Gerät hängt an Kabel, Treibstoffrohr und Halterungen. Erst abstellen und absperren, dann Rohr, dann Halter | Wer zuerst das Rohr trifft, bekommt Leck und Feuer | B, Tanker |
| 2 | **Das Reststück als Schild:** eine Wandplatte großflächig ausschneiden und vor sich her durch Dampf oder Funken schieben | Die Größe des Ausschnitts entscheidet, wie gut man geschützt ist | B |
| 3 | **Das Reststück als Trittstein:** im offenen Raum ein Trümmerteil teilen und sich von einer Hälfte abstoßen | Die schwerere Hälfte gibt mehr Schwung | Orbit |
| 4 | **Passt nicht durch die Tür:** Rahmen weiter schneiden, Bordwand öffnen oder das Teil zerlegen und Wert verlieren | drei Wege mit verschiedenem Preis, siehe `VORSCHLAG_ZIELE.md` | C, alle sechs Schiffe |
| 5 | **Dahinter liegt etwas:** Der Scanner zeigt hinter der Wand eine Leitung. Flach schneiden schont sie, tief schneiden trennt beides | gibt Mausrad und Scanner eine Aufgabe | F |
| 6 | **Tragendes Teil:** Wer die Spanten eines Abschnitts trennt, löst den ganzen Abschnitt | ein großer Schnitt statt vieler kleiner | C, Orbit |

## Bedienung

| | Befund | Beleg | Vorschlag |
|---|---|---|---|
| B1 | Beim Drücken springt die Kamera 30 cm nach rechts und näher heran, das Fadenkreuz wandert mit. Der Schnitt beginnt woanders als gezielt. | gemessen: 27 bis 35 cm bei 1,2 bis 2,0 m Abstand | Zielpunkt beim Drücken festhalten: Kamera weich verschieben und den Blick so nachdrehen, dass das Fadenkreuz auf der Stelle bleibt |
| B2 | Die Zielhilfe soll nur bei ruhiger Hand greifen, tut es aber bis 41 Grad pro Sekunde. Die Linie reißt ab, die Halterung wird mit durchtrennt. | gemessen: bei 10 und 30 Grad/s eingerastet, bei 45 nicht | Nur beim Ansetzen einrasten, nie während eines Zugs |
| B3 | Eine laufende Form lässt sich nicht abbrechen. Die linke Taste bricht nur das Zeichnen ab, danach greift sie nach Teilen. | im Code gelesen | Linke Taste bricht auch die laufende Form ab |
| B4 | Ob die Tiefe reicht, steht beim freien Schnitt erst da, wenn der Strahl schon brennt, oder bei eingeschaltetem Scanner. | im Code gelesen | Nötige Tiefe schon beim Zielen klein am Fadenkreuz zeigen |
| B5 | Was herausfällt und was ausfällt, erfährt man erst hinterher. Vorher warnt nur der Scanner („Dahinter: …“). | im Code gelesen | Vorschau nennt das getroffene Modul und die Leitung dahinter, etwa „trennt: Verteiler Lager“ |
| B6 | In 7 bis 10 von 23 Blicken traf die Pfote zuerst etwas anderes als das Fadenkreuz. | gemessen, kleine Stichprobe | Punkt anzeigen, an dem der Strahl wirklich auftrifft |
| B7 | Fahrzeiten: Rechteck 0,6 × 0,5 m 1,8 s, 1,1 × 1,1 m 3,3 s, Kreis mit 1 m Durchmesser 2,5 s, Schwert 0,4 s. | berechnet | nichts ändern, solange es dir nicht zu langsam ist |

## Logik

| | Befund | Stand |
|---|---|---|
| L1 | **Wartungsluke:** Sie war nicht doppelt verbaut. Beim Lösen wurde aus jedem Bruchstück wieder das ganze Modell, zwei Hälften ergaben zwei volle Rahmen. | behoben in `00fdab0`. 52 freie Schnitte an Wartungsluken, Türen und Durchgängen ohne Fehler, an allen neun Orten nichts mehr doppelt |
| L2 | **Mausrad:** Wer während einer laufenden Form drehte, änderte die Tiefe mittendrin (gemessen 0,5 auf 0,1 m). | behoben in `5718a0f`. Das Mausrad gilt jetzt für den nächsten Schnitt |
| L3 | **Löcher in der Schnittfläche:** 122 von 2330 Schnitten zeigen ein deutliches Loch, davon 58 bei Längsschnitten. An 8 von 13 Beispielen verschwindet es, wenn man den Schnitt wenige Millimeter verschiebt. Wahrscheinliche Ursache: Die Schnittfuge ist 6 mm breit und frisst eine Fläche, die dicht daneben parallel liegt. | offen, Ursache noch nicht im Code belegt |
| L4 | **Formen am Tank:** Der Kreis meldet „geht durch“, fährt ganz ab, aber 144 von 163 Schritten gehen ins Leere und nichts fällt. Beim Rechteck über Tank und Wand bleiben 33 von 63 Punkten stehen. | offen, in allen vier Vergleichsläufen gleich |
| L5 | **Rechteck schräg über Tür und linke Wand:** Bei 12 bis 19 von 117 Punkten bleibt etwas stehen. | offen, tritt nicht in jedem Lauf auf |
| L6 | **Klappe am Bergungskreuz:** `x_kreuz_klappe_form.res` fehlt, beim Lösen kommt eine Fehlermeldung. | offen, Folge im Spiel nicht geprüft |

L2 verursacht keine neuen Fehler: `formschnitt` meldet mit und ohne die Änderung dieselben Fälle (L4, L5).

**Die Schellen:** Bei den drei geprüften Schellengrößen ist ein echtes Loch dabei (11 % nach dem zweiten Schnitt). Die übrigen Meldungen liegen bei 1 bis 3 % und fallen kaum auf.

## Module

Von 54 Modulen sind 15 gut, 30 brauchen eine kleine Änderung, 9 sollten umgebaut werden.

**So ist es bewertet**
- **gut:** kein Befund, der das Spiel stört.
- **klein:** eine Zahl, eine Halterung, eine Kollisionsform oder eine Lücke im Schneider.
- **umbauen:** hängt am Bordnetz, hat aber keinen Steckbrief. Ohne den lässt es sich weder richtig ausbauen noch später am eigenen Schiff anschließen.

„Loch“ ist der Anteil der Blicke von außen, die durch eine Lücke ins Innere gehen. Gezählt wird ab 5 % und 20 cm². „Kollision vor dem Netz“ gilt erst, wenn das Teil lose ist, eingebaut stimmt die Form genau.

| Modul | Stufe | Verbaut | Befund | Vorschlag |
|---|---|---|---|---|
| Triebwerk Frachter `f_triebwerk` | umbauen | 8 an 2 Orten | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,67 m vor dem Netz | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Steuerpult `s_steuerpult` | umbauen | 6 an 4 Orten | am Bordnetz ohne Steckbrief, gelöst 4 Cr | Steckbrief mit Halterungen und Anschlüssen anlegen |
| Kugeltank `tk_kugeltank` | umbauen | 4 an 2 Orten | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,33 m vor dem Netz | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Triebwerk Bergungsschiff `bs_triebwerk` | umbauen | 3 an 1 Ort | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,36 m vor dem Netz | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Triebwerk Laborschiff `lb_triebwerk` | umbauen | 3 an 1 Ort | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,27 m vor dem Netz; Schnitt bis 1,9 s (Server) | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Triebwerk Containerträger `ct_triebwerk` | umbauen | 2 an 1 Ort | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,47 m vor dem Netz | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Triebwerk Geologieschiff `ge_triebwerk` | umbauen | 2 an 1 Ort | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,32 m vor dem Netz | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Triebwerk Vermessungsboot `vm_triebwerk` | umbauen | 2 an 1 Ort | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,26 m vor dem Netz; Schnitt bis 1,6 s (Server) | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Bordreaktor `f_reaktor` | umbauen | 1 an 1 Ort | am Bordnetz ohne Steckbrief, gelöst 4 Cr; Kollision im Mittel 0,67 m vor dem Netz; Schnitt bis 2,0 s (Server) | Steckbrief mit Halterungen und Anschlüssen anlegen; Form aus mehreren Blöcken backen |
| Verteiler `f_verteiler` | klein | 49 an 9 Orten | gelöst 13 kg, 4 Cr statt 24 kg, 70 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Treibstofftank `f_tank` | klein | 14 an 3 Orten | Halterungen: Katalog 2, Steckbrief 8 | Halterungen angleichen |
| Datenspeicher `f_rechner` | klein | 12 an 8 Orten | gelöst 75 kg, 4 Cr statt 60 kg, 300 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Wärmetauscher `f_waermetauscher` | klein | 11 an 8 Orten | gelöst 143 kg, 4 Cr statt 90 kg, 220 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Treibstoffpumpe `f_pumpe` | klein | 10 an 6 Orten | gelöst 70 kg, 4 Cr statt 75 kg, 210 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Akkubank `f_akkubank` | klein | 9 an 9 Orten | gelöst 158 kg, 4 Cr statt 140 kg, 260 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Funkgerät `g_funkgestell` | klein | 9 an 8 Orten | gelöst 77 kg, 4 Cr statt 40 kg, 260 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Reaktorpult `f_reaktorpult` | klein | 8 an 8 Orten | gelöst 91 kg, 4 Cr statt 80 kg, 80 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Wasseraufbereiter `f_wasseraufbereiter` | klein | 8 an 8 Orten | gelöst 134 kg, 4 Cr statt 120 kg, 310 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Reaktor `reaktor` | klein | 7 an 7 Orten | Loch 2. Schnitt 45 %; gelöst 279 kg, 4 Cr statt 60 kg, 650 Cr; Halterungen: Katalog 4, Steckbrief 8; Schnitt bis 3,1 s (Server) | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen; Halterungen angleichen |
| Haupttriebwerk `tk_triebwerk` | klein | 7 an 2 Orten | gelöst 900 kg, 4 Cr statt 420 kg, 900 Cr; Kollision im Mittel 0,46 m vor dem Netz; Schnitt bis 1,5 s (Server) | Masse und Wert aus dem Steckbrief nehmen; Form aus mehreren Blöcken backen |
| Pflanzregal `f_pflanzregal` | klein | 6 an 3 Orten | gelöst 137 kg, 4 Cr statt 60 kg, 110 Cr; Schnitt bis 1,7 s (Server) | Masse und Wert aus dem Steckbrief nehmen |
| Schaltschrank `wr_schaltschrank` | klein | 6 an 2 Orten | Loch längs 32 %; gelöst 71 kg, 4 Cr statt 85 kg, 160 Cr | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen |
| Brückenpult `f_bruecke_pult` | klein | 5 an 5 Orten | Loch 2. Schnitt 14 %; gelöst 136 kg, 4 Cr statt 110 kg, 120 Cr; Kollision im Mittel 0,18 m vor dem Netz | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen; Form aus mehreren Blöcken backen |
| Kühlfläche `f_kuehlflaeche` | klein | 5 an 2 Orten | gelöst 900 kg, 4 Cr statt 210 kg, 260 Cr; Schnitt bis 2,2 s (Server) | Masse und Wert aus dem Steckbrief nehmen |
| Kransteuerung `s_armsteuerung` | klein | 5 an 4 Orten | Loch 2. Schnitt 7 %; gelöst 18 kg, 4 Cr statt 30 kg, 60 Cr | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen |
| Ladekran `arm_sockel` | klein | 4 an 3 Orten | gelöst 74 kg, 4 Cr statt 300 kg, 400 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Antennenreihe `c_antennenreihe` | klein | 4 an 4 Orten | Loch längs 58 %; gelöst 69 kg, 4 Cr statt 35 kg, 180 Cr; Kollision im Mittel 0,47 m vor dem Netz | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen; Form aus mehreren Blöcken backen |
| Flutlicht `bs_flutlicht` | klein | 3 an 2 Orten | gelöst 78 kg, 4 Cr statt 30 kg, 90 Cr; Kollision im Mittel 0,19 m vor dem Netz | Masse und Wert aus dem Steckbrief nehmen; Form aus mehreren Blöcken backen |
| Rettungskapsel `dock_kapsel` | klein | 3 an 3 Orten | Kollision im Mittel 0,19 m vor dem Netz; Schnitt bis 2,0 s (Server) | Form aus mehreren Blöcken backen |
| Luftpult `f_luftpult` | klein | 3 an 3 Orten | gelöst 45 kg, 4 Cr statt 55 kg, 60 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Netzpult `f_netzpult` | klein | 3 an 3 Orten | Loch längs 36 %; gelöst 173 kg, 4 Cr statt 90 kg, 90 Cr | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen |
| Treibstoffventil `f_ventil` | klein | 3 an 3 Orten | Loch am Ende 14 %; gelöst 8 kg, 4 Cr statt 18 kg, 40 Cr | Lücke im Schneider schließen; Masse und Wert aus dem Steckbrief nehmen |
| Steuerdüse `schubduese` | klein | 3 an 2 Orten | Halterungen: Katalog 2, Steckbrief 4; Schnitt bis 1,9 s (Server) | Halterungen angleichen |
| Wassertank `wr_wassertank` | klein | 3 an 2 Orten | gelöst 684 kg, 4 Cr statt 180 kg, 240 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Cockpitkanzel `cockpit` | klein | 2 an 2 Orten | Kollision im Mittel 0,24 m vor dem Netz | Form aus mehreren Blöcken backen |
| Ladepult `f_ladepult` | klein | 2 an 2 Orten | gelöst 36 kg, 4 Cr statt 50 kg, 60 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Luftaufbereiter `f_luftaufbereiter` | klein | 2 an 2 Orten | gelöst 232 kg, 4 Cr statt 130 kg, 280 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Navigationscomputer `f_steckplatz` | klein | 2 an 2 Orten | gelöst 6 kg, 4 Cr statt 12 kg, 60 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Verwaltungscomputer `rt_verwaltung` | klein | 1 an 1 Ort | gelöst 128 kg, 4 Cr statt 95 kg, 380 Cr | Masse und Wert aus dem Steckbrief nehmen |
| Deckenleuchte `f_deckenlampe` | gut | 106 an 8 Orten | ohne Befund | keine |
| Wandanzeige `f_anzeige` | gut | 18 an 8 Orten | ohne Befund | keine |
| Batteriekern `batteriekern` | gut | 16 an 6 Orten | ohne Befund | keine |
| Drahtspule `r_drahtspule` | gut | 13 an 3 Orten | ohne Befund | keine |
| Schlauchkupplung `schlauchkupplung` | gut | 10 an 3 Orten | ohne Befund | keine |
| Treibstofftank `tank` | gut | 10 an 8 Orten | ohne Befund | keine |
| Abzweigdose `rt_dose` | gut | 9 an 1 Ort | ohne Befund | keine |
| Ladetorflügel `f_torfluegel` | gut | 4 an 2 Orten | ohne Befund | keine |
| Navigationscomputer `navcomputer` | gut | 4 an 3 Orten | ohne Befund | keine |
| Schwerkraftplatte `schwerkraftplatte` | gut | 4 an 2 Orten | ohne Befund | keine |
| Treibstoffverzweiger `rt_verzweiger_sprit` | gut | 3 an 1 Ort | ohne Befund | keine |
| Druckregler `rt_druckregler` | gut | 1 an 1 Ort | ohne Befund | keine |
| Zentralcomputer `rt_steuercomputer` | gut | 1 an 1 Ort | ohne Befund | keine |
| Tormotor `rt_tormotor` | gut | 1 an 1 Ort | ohne Befund | keine |
| Wasserverzweiger `rt_verzweiger_wasser` | gut | 1 an 1 Ort | ohne Befund | keine |

**Was ausfällt, stimmt.** Probeschnitte an allen Leitungen des Prüfschiffs und des Wracks treffen genau das, was dahinter hängt. Strom, Treibstoff und Statik im Frachter sind fehlerfrei, die übrigen sechs Schiffe bestehen die allgemeine Prüfung.

**Folge der Dreiviertelregel:** Sie gilt nur für Module an Halterungen. Fest verbaute Geräte fallen bei jedem Schnitt aus, der etwas abtrennt, auch wenn nur eine Ecke fehlt.

**Nicht verbaut** sind `bugplatte`, `f_tank_gross`, `gemeinschaftstisch`, `hangartor_segment`, `hocker`, `kantenpanzer`, `kreuz_ausleger`, `teppich`, `triebwerksring`, `vm_kartenschrank` und `wr_luftkanal_bogen`. Die neuen Teile mit `gh_`, `gr_`, `gt_`, `gw_`, `hk_` und `od_` stehen noch an keinem der neun Orte. `hk_ring` brauchte 46 s für einen Schnitt, er sollte Kulisse bleiben.

## Vorschläge in Reihenfolge

| | Änderung | Wirkung im Spiel | Aufwand | Wo |
|---|---|---|---|---|
| 1 | Beim Lösen Masse und Wert aus `data/module.json` nehmen, Bruchstücke anteilig | Sauberes Ausbauen lohnt sich in jedem Schiff | klein | `world/cutter.gd` |
| 2 | B1 und B2: Schnitt beginnt am Fadenkreuz, kein Einrasten im Zug | Freies Schneiden wird genau | klein | `main.gd`, `player/camera_rig.gd` |
| 3 | B3: laufende Form abbrechen | Ein Irrtum lässt sich stoppen | klein | `main.gd`, `player/cut_tool.gd` |
| 4 | L3: Fuge an parallelen Flächen | Keine hohlen Stücke mehr | mittel, riskant | `world/slicer.gd` |
| 5 | L4 und L5: Formen auf runden Teilen und schräg über Türen | „Geht durch“ stimmt immer | mittel | `player/cut_tool.gd` |
| 6 | Steckbriefe für neun Geräte, mit der Modulsitzung | Triebwerke werden zur Beute | mittel | `tools/steckbriefe.py` |
| 7 | B4 bis B6: Anzeige vor dem Schnitt | Folgen sind vorher erkennbar | mittel | `hud.gd`, `player/cut_tool.gd` |
| 8 | Bessere Kollisionsformen für lose Großteile | Strahl und Pfoten treffen, was man sieht | mittel | `tools/bake_open.gd` |

Punkt 1 braucht eine Entscheidung zum Wert: Vorschlag ist voller Wert am Stück, zehn Prozent weniger beim Abreißen (wie heute bei Modulen an Halterungen) und bei Bruchstücken 60 Prozent ihres Anteils (wie heute bei losen Teilen).

## So wiederholt man die Prüfung

    . tools/env.sh
    "$GODOT" --headless --path . -s tools/modulprobe.gd -- 0/3 aus=.tmp/m0.jsonl
    "$GODOT" --headless --fixed-fps 60 --path . -s tools/einbau.gd -- ort=wrack aus=.tmp/e_wrack.jsonl
    "$GODOT" --headless --path . -s tools/formprobe.gd > .tmp/form.log
    "$GODOT" --headless --fixed-fps 60 --path . -s tools/ergonomie.gd
    python tools/moduluebersicht.py ".tmp/m*.jsonl" ".tmp/e_*.jsonl" .tmp/form.log

- `modulprobe.gd` mit 0/3, 1/3 und 2/3 starten, `einbau.gd` einmal je Ort. Mit `netze=ORDNER` sichert `einbau.gd` die im Code gebauten Teile, deren Dateien nimmt `modulprobe.gd` als Namen an.
- **Grenzen:** Je Teil fünf feste Schnitte, keine Zufallswinkel. Die Schnittdauern stammen vom Testserver, auf dem Zielrechner sind sie noch nicht sauber gemessen. Bilder habe ich nicht angesehen.

## Anhang: Bauteile

Von 508 weiteren Teilen sind 357 ohne Befund und 151 brauchen eine kleine Änderung. Teile, die an keinem der neun Orte stehen, haben in der Spalte „Verbaut“ eine 0.

| Teil | Stufe | Verbaut | Befund |
|---|---|---|---|
| `griffstange` | klein | 28 | Loch längs 15 % |
| `brocken_1` | klein | 27 | Loch am Ende 67 % |
| `truemmer_3` | klein | 25 | Kollision im Mittel 0,21 m vor dem Netz |
| `g_feuerloescher` | klein | 24 | Loch 2. Schnitt 6 % |
| `truemmer_5` | klein | 17 | Kollision im Mittel 0,17 m vor dem Netz |
| `s_pilotensitz` | klein | 14 | Kollision im Mittel 0,17 m vor dem Netz |
| `s_staunetz` | klein | 14 | Loch längs 78 % |
| `wr_stecker` | klein | 14 | Loch quer 28 % |
| `s_bordlampe` | klein | 10 | Loch 2. Schnitt 32 %, am Ende 5 % |
| `j_medkithuelle` | klein | 9 | Loch längs 30 % |
| `k_hochbett` | klein | 8 | Kollision im Mittel 0,21 m vor dem Netz; Schnitt bis 1,9 s (Server) |
| `m_rohrwand` | klein | 8 | Kollision im Mittel 0,22 m vor dem Netz |
| `rohrbuendel` | klein | 7 | Kollision im Mittel 0,16 m vor dem Netz; Schnitt bis 1,7 s (Server) |
| `tk_steg` | klein | 7 | Kollision im Mittel 0,18 m vor dem Netz |
| `f_notlampe` | klein | 6 | Loch längs 26 %, am Ende 22 % |
| `j_kuehlkoerper` | klein | 6 | Loch quer 6 % |
| `j_lautsprecher` | klein | 6 | Loch längs 7 % |
| `j_ration_verkohlt` | klein | 6 | Loch längs 29 % |
| `l_winde` | klein | 6 | Loch am Ende 8 %; Schnitt bis 1,7 s (Server) |
| `v_energiezelle` | klein | 6 | Loch am Ende 50 % |
| `wr_lukendeckel` | klein | 6 | Loch längs 20 % |
| `c_felsanker` | klein | 5 | Loch quer 11 %; Kollision im Mittel 0,16 m vor dem Netz |
| `j_energiezelle_leer` | klein | 5 | Loch am Ende 48 % |
| `rt_paneel_kabel_r` | klein | 5 | Loch 2. Schnitt 7 % |
| `arm_ober` | klein | 4 | Loch 2. Schnitt 15 %; Kollision im Mittel 0,25 m vor dem Netz |
| `ct_steuerduese` | klein | 4 | Loch quer 6 % |
| `g_rundtisch` | klein | 4 | Loch schräg 35 % |
| `ge_landekralle` | klein | 4 | Loch längs 60 %; Kollision im Mittel 0,48 m vor dem Netz |
| `j_huellenplatte` | klein | 4 | Loch längs 84 % |
| `wr_traegerende_b` | klein | 4 | Loch am Ende 54 %, längs 14 % |
| `j_datapad` | klein | 3 | Loch längs 40 % |
| `j_kartenspiel` | klein | 3 | Loch längs 40 % |
| `k_eimer` | klein | 3 | Loch am Ende 11 % |
| `wr_rohrverteiler` | klein | 3 | Loch quer 20 %; Schnitt bis 1,6 s (Server) |
| `bs_kranarm` | klein | 2 | Kollision im Mittel 1,19 m vor dem Netz |
| `bs_seilwinde` | klein | 2 | Kollision im Mittel 0,20 m vor dem Netz |
| `dock_haltearm` | klein | 2 | Kollision im Mittel 0,31 m vor dem Netz |
| `dockingkragen` | klein | 2 | Kollision im Mittel 0,20 m vor dem Netz; Schnitt bis 2,0 s (Server) |
| `f_mast` | klein | 2 | Kollision im Mittel 0,88 m vor dem Netz |
| `f_schubgeruest` | klein | 2 | Kollision im Mittel 0,64 m vor dem Netz; Schnitt bis 1,7 s (Server) |
| `hakenleiste` | klein | 2 | Loch längs 58 % |
| `j_abzeichen` | klein | 2 | Loch längs 83 % |
| `k_vorhangfenster` | klein | 2 | Loch längs 9 %; Schnitt bis 1,6 s (Server) |
| `k_wandlamellen` | klein | 2 | Loch längs 43 % |
| `l_lukenklappe` | klein | 2 | Loch längs 40 %; Schnitt bis 1,6 s (Server) |
| `namensschild` | klein | 2 | Loch längs 34 % |
| `rohr_bogen_l` | klein | 2 | Loch am Ende 14 % |
| `rohr_bogen_r` | klein | 2 | Loch am Ende 14 % |
| `rohr_halb` | klein | 2 | Loch längs 22 % |
| `rohr_meter` | klein | 2 | Loch am Ende 12 % |
| `rohr_schott_l` | klein | 2 | Loch längs 63 %, am Ende 13 % |
| `rohr_schott_r` | klein | 2 | Loch längs 32 %, am Ende 22 % |
| `rohrfeld` | klein | 2 | Kollision im Mittel 0,40 m vor dem Netz; Schnitt bis 1,5 s (Server) |
| `s_seitenpult` | klein | 2 | Loch schräg 34 % |
| `stuhl` | klein | 2 | Loch am Ende 7 % |
| `tk_pumpstand` | klein | 2 | Kollision im Mittel 0,26 m vor dem Netz |
| `bruecke` | klein | 1 | Kollision im Mittel 0,29 m vor dem Netz |
| `bs_greifklaue` | klein | 1 | Kollision im Mittel 0,37 m vor dem Netz |
| `bs_schmelzofen` | klein | 1 | Kollision im Mittel 0,26 m vor dem Netz |
| `bs_schneidportal` | klein | 1 | Kollision im Mittel 0,69 m vor dem Netz |
| `bs_wrackstueck` | klein | 1 | Kollision im Mittel 0,75 m vor dem Netz |
| `ct_rangierkran` | klein | 1 | Kollision im Mittel 0,47 m vor dem Netz |
| `dock_greifer` | klein | 1 | Kollision im Mittel 0,17 m vor dem Netz; Schnitt bis 1,8 s (Server) |
| `dock_schlauchbuendel` | klein | 1 | Kollision im Mittel 0,22 m vor dem Netz |
| `dock_tankrahmen` | klein | 1 | Kollision im Mittel 0,20 m vor dem Netz |
| `f_andockkragen` | klein | 1 | Kollision im Mittel 0,20 m vor dem Netz; Schnitt bis 1,9 s (Server) |
| `f_aufbau` | klein | 1 | Kollision im Mittel 0,19 m vor dem Netz |
| `f_bugpanzer` | klein | 1 | Kollision im Mittel 0,21 m vor dem Netz; Schnitt bis 2,0 s (Server) |
| `ge_bohrturm` | klein | 1 | Kollision im Mittel 0,45 m vor dem Netz |
| `ge_mikroskoptisch` | klein | 1 | Kollision im Mittel 0,31 m vor dem Netz |
| `ge_probenkarussell` | klein | 1 | Kollision im Mittel 0,17 m vor dem Netz |
| `ge_rover` | klein | 1 | Kollision im Mittel 0,28 m vor dem Netz |
| `h_brieftasche` | klein | 1 | Loch längs 26 % |
| `h_buch_technik` | klein | 1 | Loch längs 13 % |
| `h_comic` | klein | 1 | Loch längs 45 % |
| `h_fernglas` | klein | 1 | Loch 2. Schnitt 5 % |
| `h_gehoerschutz` | klein | 1 | Loch quer 12 % |
| `h_kochbuch` | klein | 1 | Loch längs 8 % |
| `h_lampion` | klein | 1 | Loch längs 54 %, 2. Schnitt 15 % |
| `h_lehrvertrag` | klein | 1 | Loch längs 10 % |
| `h_marke` | klein | 1 | Loch längs 77 % |
| `h_notizzettel` | klein | 1 | Loch längs 69 % |
| `h_stechkarten` | klein | 1 | Loch längs 29 % |
| `h_stiefel` | klein | 1 | Loch am Ende 94 %, längs 93 % |
| `h_taschenlampe` | klein | 1 | Loch 2. Schnitt 12 % |
| `l_ladung` | klein | 1 | Loch 2. Schnitt 15 %; Schnitt bis 1,9 s (Server) |
| `lb_antennenring` | klein | 1 | Kollision im Mittel 0,39 m vor dem Netz; Schnitt bis 4,7 s (Server) |
| `lb_gewaechskuppel` | klein | 1 | Kollision im Mittel 0,45 m vor dem Netz; Schnitt bis 2,3 s (Server) |
| `lb_labortisch` | klein | 1 | Kollision im Mittel 0,23 m vor dem Netz |
| `lb_teleskop` | klein | 1 | Kollision im Mittel 0,38 m vor dem Netz |
| `o_fernrohr` | klein | 1 | Kollision im Mittel 0,22 m vor dem Netz |
| `o_kicker` | klein | 1 | Kollision im Mittel 0,17 m vor dem Netz |
| `s_scheibe_190_230` | klein | 1 | Loch längs 50 % |
| `s_scheibe_200_120` | klein | 1 | Loch längs 46 % |
| `s_scheibe_360_230` | klein | 1 | Loch längs 48 % |
| `sensorturm` | klein | 1 | Kollision im Mittel 0,59 m vor dem Netz |
| `tk_ladearm` | klein | 1 | Kollision im Mittel 0,78 m vor dem Netz |
| `tk_schlauchtrommel` | klein | 1 | Kollision im Mittel 0,24 m vor dem Netz |
| `vm_ausleger` | klein | 1 | Kollision im Mittel 0,58 m vor dem Netz |
| `vm_messtisch` | klein | 1 | Kollision im Mittel 0,17 m vor dem Netz |
| `vm_parabol` | klein | 1 | Kollision im Mittel 0,21 m vor dem Netz |
| `wr_spantbruch` | klein | 1 | Loch längs 36 % |
| `x_frachter_scheinwerfer` | klein | 1 | Loch am Ende 34 % |
| `asteroid_6` | klein | 0 | Loch 2. Schnitt 73 %, schräg 65 % |
| `bugplatte` | klein | 0 | Kollision im Mittel 0,34 m vor dem Netz |
| `durchfuehrung_pruefschiff_2` | klein | 0 | Loch am Ende 11 % |
| `durchfuehrung_pruefschiff_3` | klein | 0 | Loch am Ende 14 % |
| `f_halter_129` | klein | 0 | Loch schräg 35 %, quer 12 %; Kollision im Mittel 0,18 m vor dem Netz |
| `f_halter_160` | klein | 0 | Loch quer 13 %; Kollision im Mittel 0,22 m vor dem Netz |
| `gh_duese` | klein | 0 | Kollision im Mittel 0,63 m vor dem Netz |
| `gh_huelle_a` | klein | 0 | Kollision im Mittel 0,68 m vor dem Netz |
| `gh_huelle_b` | klein | 0 | Loch längs 51 %; Kollision im Mittel 0,31 m vor dem Netz |
| `gh_kammer` | klein | 0 | Kollision im Mittel 0,29 m vor dem Netz |
| `gh_laengs` | klein | 0 | Kollision im Mittel 1,04 m vor dem Netz |
| `gh_rahmen_h` | klein | 0 | Kollision im Mittel 0,16 m vor dem Netz |
| `gh_rahmen_v` | klein | 0 | Kollision im Mittel 0,33 m vor dem Netz |
| `gr_deck` | klein | 0 | Loch längs 34 %; Kollision im Mittel 0,21 m vor dem Netz; Schnitt bis 2,5 s (Server) |
| `gr_kiel` | klein | 0 | Kollision im Mittel 0,37 m vor dem Netz |
| `gr_schale_oben` | klein | 0 | Kollision im Mittel 0,22 m vor dem Netz |
| `gr_schale_seite` | klein | 0 | Loch längs 40 %; Kollision im Mittel 0,56 m vor dem Netz |
| `gr_spant_bruch` | klein | 0 | Kollision im Mittel 1,52 m vor dem Netz; Schnitt bis 2,0 s (Server) |
| `gr_zelle` | klein | 0 | Kollision im Mittel 0,20 m vor dem Netz |
| `gt_gitter` | klein | 0 | Kollision im Mittel 0,84 m vor dem Netz |
| `gt_kopf` | klein | 0 | Kollision im Mittel 0,70 m vor dem Netz |
| `gt_kugel` | klein | 0 | Kollision im Mittel 0,29 m vor dem Netz; Schnitt bis 1,8 s (Server) |
| `gt_kugel_halb` | klein | 0 | Kollision im Mittel 0,52 m vor dem Netz |
| `gt_kugel_offen` | klein | 0 | Kollision im Mittel 0,44 m vor dem Netz; Schnitt bis 1,6 s (Server) |
| `gw_gelenk` | klein | 0 | Kollision im Mittel 0,44 m vor dem Netz |
| `gw_nabe` | klein | 0 | Kollision im Mittel 0,22 m vor dem Netz; Schnitt bis 1,6 s (Server) |
| `gw_segment_bruch` | klein | 0 | Kollision im Mittel 0,27 m vor dem Netz; Schnitt bis 1,5 s (Server) |
| `gw_solar` | klein | 0 | Kollision im Mittel 0,63 m vor dem Netz; Schnitt bis 1,6 s (Server) |
| `gw_speiche` | klein | 0 | Kollision im Mittel 0,23 m vor dem Netz |
| `hocker` | klein | 0 | Loch quer 23 % |
| `kantenpanzer` | klein | 0 | Kollision im Mittel 0,19 m vor dem Netz |
| `kreuz` | klein | 0 | Loch am Ende 9 %, längs 8 %; Kollision im Mittel 0,65 m vor dem Netz; Schnitt bis 3,7 s (Server) |
| `kreuz_ausleger` | klein | 0 | Kollision im Mittel 0,24 m vor dem Netz |
| `l_klemme` | klein | 0 | Loch 2. Schnitt 14 % |
| `leitung_wasser_pruefschiff_1` | klein | 0 | Loch längs 39 % |
| `od_eisfaenger` | klein | 0 | Kollision im Mittel 1,54 m vor dem Netz; Schnitt bis 2,2 s (Server) |
| `od_relais` | klein | 0 | Kollision im Mittel 1,64 m vor dem Netz; Schnitt bis 1,7 s (Server) |
| `od_ringschuerfer` | klein | 0 | Kollision im Mittel 1,19 m vor dem Netz; Schnitt bis 2,7 s (Server) |
| `od_schwefelturm` | klein | 0 | Kollision im Mittel 1,80 m vor dem Netz; Schnitt bis 2,4 s (Server) |
| `od_spiegel` | klein | 0 | Kollision im Mittel 1,33 m vor dem Netz; Schnitt bis 1,8 s (Server) |
| `raumhalter_bauart_a_2` | klein | 0 | Loch quer 10 % |
| `raumhalter_wrack_3` | klein | 0 | Loch längs 27 % |
| `rosttuer_scharnier` | klein | 0 | Loch quer 12 % |
| `rt_paneel_kabel` | klein | 0 | Loch 2. Schnitt 5 % |
| `rt_paneel_sprit_r` | klein | 0 | Loch 2. Schnitt 5 % |
| `schelle_pruefschiff_3` | klein | 0 | Loch 2. Schnitt 11 % |
| `stecker_pruefschiff_1` | klein | 0 | Loch quer 26 % |
| `teppich` | klein | 0 | Loch längs 95 % |

**Ohne Befund:** `wr_durchfuehrung`, `frachtcontainer`, `splitter_2`, `brocken_4`, `splitter_1`, `splitter_4`, `brocken_2`, `g_deckenleuchte`, `splitter_3`, `truemmer_1`, `brocken_3`, `truemmer_4`, `ct_klammer`, `g_drehhocker`, `truemmer_2`, `wr_luftkanal`, `brocken_5`, `ct_container_kuehl`, `lampe_lang`, `f_wartungsluke`, `ct_container_gelb`, `f_handlauf`, `grubenlampe`, `k_plakat`, `j_holorahmen`, `werkbank`, `c_fenster`, `c_strebe`, `j_lastkette`, `m_werkzeugwand`, `schott_rahmen`, `warnlampe`, `f_schott`, `j_antenne`, `j_platine_defekt`, `j_tabakdose`, `lueftung`, `arm_finger`, `ct_container_blau`, `ct_container_rot`, `g_leitplatz`, `g_leitstuhl`, `g_wassertank`, `j_kaffeebecher`, `j_kameralinse`, `j_kuehlrohr`, `j_scharnier`, `spind`, `g_kartenwand`, `j_feder_ermuedet`, `j_kabelbaum`, `j_sicherung_durch`, `k_schrank`, `c_eckbeschlag`, `j_funkmodul`, `j_konservendose_leer`, `j_kugellager`, `kistenregal`, `l_zurrschiene`, `regal`, `schaltkasten`, `wr_kupplung`, `wr_tankbock`, `j_display`, `j_feldflasche`, `j_lesebrille`, `j_munitionskiste`, `j_pfandflasche`, `j_sensor`, `j_zahnrad_kaputt`, `k_kabinentuer`, `k_nachttisch`, `k_schreibtisch`, `koje`, `o_vorratsregal`, `wr_druckflaschen`, `arm_hand`, `arm_unter`, `c_lamellen`, `ct_scheinwerfer`, `dock_ring`, `g_kuechenzeile`, `g_kuehlschrank`, `j_bohrkopf`, `j_datenkabel`, `j_fotoausdruck`, `j_frachtkiste`, `j_hydraulikdichtung`, `j_injektor_leer`, `j_netzteil`, `j_o2patrone_leer`, `j_servomotor`, `j_visier`, `k_bett`, `k_gelenklampe`, `kombuese`, `konsole`, `luke_rahmen`, `m_pumpe`, `o_waschplatz`, `rohr_innen`, `s_schalttafel`, `v_proteinbohnen`, `wr_traegerende_a`, `a_rohrzange`, `bordcomputer`, `c_strahler`, `dock_schaltpult`, `f_poslampe_gruen`, `f_poslampe_rot`, `j_bolzen_rostig`, `j_kopfhoerer`, `j_plueschtier`, `j_steuerchip`, `j_ventil`, `k_kugelsessel`, `o_sofa`, `o_toilette`, `radiator`, `s_ueberkopf`, `wr_kabeltrommel`, `a_brecheisen`, `c_dachkasten_a`, `c_dachkasten_b`, `c_erker`, `c_schild`, `f_kartentisch`, `f_kommandosessel`, `felsstuetze`, `ge_kernlager`, `j_datenstick`, `l_spant`, `lb_kryolager`, `lukenfeld`, `o_dusche`, `o_kistentisch`, `o_waschmaschine`, `ofen`, `s_schottrahmen`, `tisch`, `tk_kuppler`, `vm_solarfluegel`, `wr_blechfetzen_a`, `wr_blechfetzen_b`, `wr_blechfetzen_c`, `wr_filterkasten`, `a_ps2`, `a_tl3`, `arm_ablage`, `basisfels`, `c_kabelkasten`, `ct_ladeplan`, `dock_balg`, `dock_giesspfanne`, `dock_kranhaken`, `f_torrahmen`, `g_theke`, `ge_zentrifuge`, `h_aschenbecher`, `h_becher_brandt`, `h_feuerzeug`, `h_foto_gruppe`, `h_gewuerzdose`, `h_handschuh`, `h_helm_team`, `h_kalender`, `h_kelle`, `h_kochmuetze`, `h_kranschluessel`, `h_loetkolben`, `h_messgeraet`, `h_modellkran`, `h_pflanze`, `h_puppe`, `h_radio`, `h_sanitasche`, `h_schachbrett`, `h_schluessel_ohne`, `h_schweissbrille`, `h_seil`, `h_sicherungsdose`, `h_spieluhr`, `h_spind_namen`, `h_steinprobe`, `h_stempeluhr`, `h_thermometer`, `h_thermoskanne`, `h_tischventilator`, `h_tuerkeil`, `h_turnbeutel`, `h_walkman`, `h_zahnputz`, `h_zuendkasten`, `j_gaskanister_leer`, `j_zugangskarte`, `l_lukenrahmen`, `lb_abzug`, `lb_handschuhkasten`, `o_leiter`, `r_klebeband`, `r_kleinmotor`, `rohr_steig_l`, `rohr_steig_r`, `rt_gitterrost`, `rt_paneel_sprit`, `rt_paneel_wasser`, `rundfenster`, `s_notkoje`, `tk_steuerstand`, `v_leuchtfackel`, `vm_lidar`, `vm_schlafnische`, `x_frachter_dach`, `x_frachter_fahrwerk`, `x_frachter_kanzel`, `x_frachter_maschine`, `x_frachter_trommel`, `x_kreuz_arm_0`, `x_kreuz_arm_1`, `x_kreuz_arm_2`, `x_kreuz_arm_3`, `x_kreuz_bug`, `x_kreuz_deck`, `x_kreuz_heck`, `x_kreuz_klappe`, `x_kreuz_rumpf`, `x_kreuz_seilzug`, `x_kreuz_unterseite`, `x_schlepper_dach`, `x_schlepper_flanke_l`, `x_schlepper_flanke_r`, `x_schlepper_heck`, `x_schlepper_kabine`, `x_schlepper_rumpf`, `x_schlepper_scheinwerfer`, `x_schlepper_unterseite`, `asteroid_1`, `asteroid_2`, `asteroid_3`, `asteroid_4`, `asteroid_5`, `blindkappe_pruefschiff_1`, `decktraeger_bauart_a_1`, `decktraeger_pruefschiff_1`, `durchfuehrung_pruefschiff_1`, `f_halter_63`, `f_halter_96`, `f_tank_gross`, `gemeinschaftstisch`, `gr_spant`, `gw_segment`, `halterung`, `hangartor_segment`, `hk_eismond`, `hk_eisriese`, `hk_felsmond`, `hk_glutplanet`, `hk_ozeanplanet`, `hk_ring`, `hk_ringplanet`, `hk_vulkanmond`, `hk_wuestenplanet`, `hk_zwerg`, `huellenfeld_bauart_a_1`, `huellenfeld_bauart_a_2`, `huellenfeld_bauart_a_3`, `huellenfeld_pruefschiff_1`, `huellenfeld_pruefschiff_2`, `huellenfeld_pruefschiff_3`, `huellenfeld_wrack_1`, `huellenfeld_wrack_2`, `huellenfeld_wrack_3`, `kabelschelle`, `kabine`, `kappe_bauart_a_1`, `kappe_bauart_a_2`, `kappe_bauart_a_3`, `kappe_pruefschiff_1`, `kappe_pruefschiff_2`, `kappe_pruefschiff_3`, `kappe_wrack_1`, `kappe_wrack_2`, `kappe_wrack_3`, `kragen_pruefschiff_1`, `laengstraeger_bauart_a_1`, `laengstraeger_bauart_a_2`, `laengstraeger_bauart_a_3`, `laengstraeger_pruefschiff_1`, `laengstraeger_pruefschiff_2`, `laengstraeger_pruefschiff_3`, `laengstraeger_wrack_1`, `laengstraeger_wrack_2`, `laengstraeger_wrack_3`, `leitung_daten_bauart_a_1`, `leitung_daten_bauart_a_2`, `leitung_daten_bauart_a_3`, `leitung_daten_wrack_1`, `leitung_daten_wrack_2`, `leitung_daten_wrack_3`, `leitung_sprit_bauart_a_1`, `leitung_sprit_bauart_a_2`, `leitung_sprit_bauart_a_3`, `leitung_sprit_pruefschiff_1`, `leitung_sprit_pruefschiff_2`, `leitung_sprit_pruefschiff_3`, `leitung_sprit_wrack_1`, `leitung_sprit_wrack_2`, `leitung_sprit_wrack_3`, `leitung_strom_bauart_a_1`, `leitung_strom_bauart_a_2`, `leitung_strom_bauart_a_3`, `leitung_strom_pruefschiff_1`, `leitung_strom_wrack_1`, `leitung_strom_wrack_2`, `leitung_strom_wrack_3`, `leitung_wasser_bauart_a_1`, `leitung_wasser_bauart_a_2`, `leitung_wasser_bauart_a_3`, `leitung_wasser_pruefschiff_2`, `leitung_wasser_pruefschiff_3`, `leitung_wasser_wrack_1`, `leitung_wasser_wrack_2`, `leitung_wasser_wrack_3`, `od_boje`, `paneelrahmen_pruefschiff_1`, `paneelrahmen_pruefschiff_2`, `paneelrahmen_pruefschiff_3`, `raumhalter_bauart_a_1`, `raumhalter_bauart_a_3`, `raumhalter_pruefschiff_1`, `raumhalter_pruefschiff_2`, `raumhalter_pruefschiff_3`, `raumhalter_wrack_1`, `raumhalter_wrack_2`, `rosttuer`, `rt_paneel_wasser_r`, `rt_verschluss`, `s_scheibe_bauart_a_1`, `s_scheibe_bauart_a_2`, `s_scheibe_bauart_a_3`, `s_scheibe_pruefschiff_1`, `s_scheibe_pruefschiff_2`, `s_scheibe_pruefschiff_3`, `schelle_pruefschiff_1`, `schelle_pruefschiff_2`, `spant_bauart_a_1`, `spant_bauart_a_2`, `spant_bauart_a_3`, `spant_pruefschiff_1`, `spant_pruefschiff_2`, `spant_pruefschiff_3`, `spant_wrack_1`, `spant_wrack_2`, `spant_wrack_3`, `triebwerksring`, `vm_kartenschrank`, `wr_luftkanal_bogen`

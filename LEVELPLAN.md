# Levelplan

Stand: 25.12.2026. Auftrag des Autors: das Level ausbauen und dabei alles nutzen, was schon da ist. Grundlage sind `MEILENSTEINE.md` und die `KONZEPT`-Dateien. Die Geschichte schreibt der Autor, hier stehen nur Spuren und Platzhalter.

## Wo hört das Spiel heute auf?

| Schritt | Heute | Lücke |
|---|---|---|
| Start | Hangar im Wrack, erstes Hindernis ist die zugerostete Tür | keine |
| Bergen | Schneiden, Abreißen, Turnbeutel, Bergenetz | Außerhalb des alten Wracks bringt ein ausgebautes Gerät nicht überall seinen vollen Wert |
| Verkaufen | Netz zahlt halb, Händler zahlen besser | keine mehr, Geld und Beutel reisen mit |
| Aufrüsten | Händler verkaufen Module, Flickzeug und Vorräte | keine mehr: Tragegestell beim Krämer, Düsenpatrone und Schneidkopf beim Kontor |
| Eigenes Schiff | fünf Teile sammeln | Mit F2 zu erreichen, Einbauen geht. Vom Brückenpult legt man in den Orbit ab. Das Schiff liegt noch nicht am Dock des Unterschlupfs |
| Nächster Ort | F2 springt, wer von einem Schiff wegfliegt, ist im Orbit, dort fliegt man mit der Sternenkarte | Mit dem eigenen Schiff geht es in den Orbit, vom Wrack zum eigenen Schiff nur mit F2 |
| Rückkehr | Ort wird neu gebaut | Geholtes bleibt weg, aber Schnitte in Wänden sind verschwunden |

## Geschichte

Entwurf vom 25.12.2026 mit Risszeichnungen, Rätseln und Spielerwegen: `docs/story/anselm_frey.html`, erzeugt mit `python tools/riss_story.py`. Er legt für das Wrack vier Orte fest (Hangar, Kaltstart, Crewdeck, Heck) und braucht noch das Ja des Autors.

## Der Ablauf, auf den wir hinbauen

1. Im **Wrack** anfangen, Strom und Wege verstehen, fünf Teile bergen.
2. Die Teile in das **eigene Schiff** setzen. Es liegt am Dock des Unterschlupfs.
3. Damit zu einem **Händler** fliegen, verkaufen, aufrüsten.
4. Mit besserer Ausrüstung in die **schwierigeren Teile** des Wracks und zu den **Orten im Orbit**.
5. Mit dem Bordcomputer aus der **Brücke** das Ende öffnen, das der Autor schreibt.

## Orte

Jedes Hindernis hat mindestens zwei Lösungen. Nichts ist verboten, jeder Schnitt hat Folgen.

| | Ort | Was man dort tut | Lösungen | Technik |
|---|---|---|---|---|
| A | Hangar und Gang A (steht) | Schneiden lernen, erste Beute verkaufen | Scharniere schneiden, Tür abreißen | Schnittformen, Netz, Beutel |
| B | **Heck: Maschinenraum** (neu) | den Lüfterschacht überwinden, Strom fürs Vorschiff holen | Stromkabel kappen (auch das Licht geht aus), Wandplatte in den Lüfter werfen, Schacht von außen aufschneiden | Bordnetz, Strömung, Fackel, Scanner |
| C | **Heck: Frachtraum** (neu) | Container öffnen oder am Stück bergen | mit dem Kran, von Hand losschneiden, Bordwand auftrennen | Kran, Schwerkraftplatte, Gerippe |
| D | **Bug: Krankenstation und Kühlraum** (neu) | am eingekeilten Asteroiden vorbei | außen herum, durch den Zwischenraum, enger Schacht für kleine Figuren | drei Figuren, Zwischenräume |
| E | **Automatikraum am Bug** (neu) | eine Tür schließt bei Bewegung | Regel am Rechner umschreiben, Kabel des Fühlers trennen, Tür zerschneiden | Fühler, Regeln, Zentralcomputer |
| F | **Turm: Brücke** (neu) | Schleuse ohne Strom öffnen, Bordcomputer bergen | Strom aus B leiten, durch die Zwischenwand schneiden | Netz über mehrere Sektionen, Feuergefahr |
| G | Unterschlupf und Crewtrakt (stehen) | ablegen, untersuchen, Schiff zusammensetzen | | Dock, Greifarm |
| H | Händlerschiffe (stehen, mit F2) | verkaufen, tauschen, aufrüsten | | Handel |
| I | Orbit und Monde (stehen, das Spiel beginnt dort) | von Schiff zu Schiff springen, drei Mondanlagen in Gang setzen, die dann Ware fördern | Batteriekern einsetzen, Leitungen flicken. Der Kern fehlt dann vielleicht dem eigenen Schiff | Uhrwerk, Anziehung, Bordnetz, Handel |

Crewkabinen bleiben, wie sie abgenommen sind. Druckzonen kommen erst ganz am Ende.

## Schritte

Jeder Schritt ist für sich spielbar und wird einzeln committet. „Eingebaut“ heißt: noch nicht von Hand gespielt.

**Mehr lohnende Ziele:** Auf sechs Schiffen (Tanker, Containerträger, Bergungsschiff, Vermessungsboot, Geologie- und Laborschiff) sind die losen Module nur 785 bis 968 Cr wert. Fest eingebaut sind dort 2.300 bis 13.400 Cr, aber ein heil herausgeschnittenes Gerät bringt bisher nur 4 Cr. Das löst der Bergewert, siehe unten. Vorschläge je Schiff: `VORSCHLAG_ZIELE.md`.

| | Schritt | Fertig, wenn |
|---|---|---|
| 1, eingebaut | Geld, Schiffsteile und Funde reisen mit | man mit Geld aus dem Wrack beim Händler einkaufen kann |
| 2, eingebaut | Beutel und Beute merken | der Inhalt des Beutels mitkommt und Verkauftes nicht neu daliegt |
| 3, eingebaut | Aufrüsten | Tragegestell, Düsenvorrat und Schneidtiefe zu kaufen sind |
| 4 | Heck mit Lüfterschacht (B) | alle drei Lösungen funktionieren |
| 5, begonnen | Eigenes Schiff am Dock | die fünf Teile sichtbar eingebaut sind und die Sternenkarte von dort in den Orbit und zu den Händlern führt |
| 6 | Frachtraum (C) | ein ganzer Container verkauft werden kann |
| 7 | Bug (D, E) | jede der drei Figuren hindurchkommt |
| 8 | Brücke (F) | der Bordcomputer geborgen ist |

## Wer was liefert

`world/level.gd`, `main.gd` und `hud.gd` ändert nur die Levelsitzung. Die anderen liefern eigene Dateien und nennen die Einbaustelle.

| Sitzung | Liefert |
|---|---|
| Module | Lüfter und Verteiler für B, Netz über mehrere Sektionen, Steckbriefe für die neun Geräte ohne Wert |
| Schiffsdatenbank | Schuldenbuch und Gutschrift je Händler merken, Beutel als Daten speichern und laden, Aufrüstungen im Laden, Automatik für E |
| Marder | Düsenvorrat und Tragegestell am Körper, Mindestmaße der Wege für alle drei Figuren |
| Schnittwerkzeug | Schnitt beginnt am Fadenkreuz, laufende Form abbrechen, einstellbare größte Schnitttiefe |
| Orbit | führt `orbit/` weiter. Beutel, Bergekorb und Händler im Orbit und die Ankunft mit dem eigenen Schiff sind eingebaut |

## Entscheidet der Autor

1. **Rückkehr:** Soll ein Ort alle Schnitte behalten? Vorschlag: erst Beute und Beutel merken, Schnitte später.
2. **Bergewert:** entschieden, die bisherigen 4 Cr waren ein Fehler. Heil zählt der volle Wert. Die Abzüge (zehn Prozent beim Abreißen, Bruchstücke 60 Prozent) sind vorläufig.
3. **Reisen:** Kosten sie Treibstoff? Vorschlag: ja, 16 bis 38 Cr wie in `KONZEPT_HANDEL.md`.
4. **Geschichte:** Was findet man auf der Brücke, und wer sind die Händler?

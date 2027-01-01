# Stand am Ende des 29.12.2026

Zum sauberen Weitermachen. Nichts ist committet (Regel: nur auf Ansage des Users, dann mit benanntem Meilenstein als Git-Tag, nichts pushen). Nichts wurde von Hand gespielt. Alle Bilder sind nur Skizzen zur Vermittlung der Idee.

## Arbeitsregeln (aus den Notizen des Assistenten)
- Alle 3D-Sachen macht Codex. Ich gebe nur Aufträge, backe, prüfe und fotografiere. Feedback des Users geht im Wortlaut und ohne Rückfrage an Codex.
- Auftragsrezept: nur Wortlaut des Users, die drei Dateien `KONZEPT_MODULE.md`, `MODELL_VORGABEN.md`, `SCHIFFBAU.md` anhängen (nicht `HERSTELLER.md`), nur harte Randbedingungen (zerschneidbar, nichts überlappt oder schwebt, Dreiecksbudget je Teil 9000), keine eigenen Ideen. Codex entscheidet das Aussehen.
- Schiffe in einer Kategorie (langweilig, schlechter oder falscher Artstyle) bekommen keine Aufträge mehr.
- Bilder zeigen nur, wenn das Ergebnis zum Auftrag passt, und immer mit dem Hinweis "nur zur Vermittlung der Idee".
- Gelöscht wird nur, wenn der User es eindeutig mit Namen sagt, danach einmal zurückfragen.
- Aufnahmen: `tools/szene.gd` (Modelle, Option `hintergrund=weiss` nur für Screenshots, `licht=3` Dreipunktlicht), `tools/ortbilder.gd -- neu NAME` (F5-Menü-Bilder, 512x288).

## Läuft noch bei Codex (Hintergrundskripte `.tmp/kette*.sh`, nacheinander, laufen von allein weiter)
Reihenfolge und Zieldatei. Das Ergebnis überschreibt die Zieldatei im Arbeitsordner; danach muss ich backen oder den Ort aufnehmen und dem User zeigen.

| Nr | Auftrag | Zieldatei | Log |
|---|---|---|---|
| 37 | Tanker (Triebwerkssegment: weniger Paneele, mehr Scaffolding) und Träger (Tanker-Segment mitverwenden, Cockpit mit Antennen und Aufbauten) | `tools/plan_risse.py` | `.tmp/klein37.log` |
| 38 | Werftschiff brutalistisch, Gusseisen, gestanzt, kleinen Kran weg | `tools/plan_werftschiff.py` | `.tmp/klein38.log` |
| 39 | Yacht-Innenraum (Möbel aus, weiße Paneele ohne Grime, blaue Teppichtextur zu niedrig aufgelöst, Lampen bleiben) | `world/neu_yacht.gd` | `.tmp/klein39.log` |
| 36 | Kutter (Verstärkungsstreben, Gussmetall-Schweiß, nicht alle Paneele flach). Erster Versuch scheiterte, weil `tools/schiffbau.py` fehlte; zweiter Lauf als `klein36b` | `tools/plan_kutter.py` | `.tmp/klein36b.log` |
| 40 | Alteisenmann: Innenausstattung herausnehmen | `world/neu_alteisenmann.gd` | `.tmp/klein40.log` |

Ein Lauf ist fertig, wenn im Log die Zeile `== NR 0` steht. `== NR 1` heißt Fehler (Codex-Antwort steht in `auftraege/klein/NR_*.out`).
Nach dem Lauf: Pläne `python tools/plan_NAME.py`, Orte `tools/ortbilder.gd -- neu ORT`, Modelle `tools/bake_frei.gd -- DATEI` (schnell) oder `tools/bake.gd -- DATEI` (mit Verbundprüfung, bei großen Modellen zu langsam).

## Fertig von Codex, noch nicht geprüft (Überlappung, schwebende Teile, Zerschneiden) und nicht im Spiel gesehen
- Sechs Triebwerke `tw_*` in `models/ut_triebwerke.gd` (Düsenbündel, Klappenschub, Tandem, Seitenauspuff; Plasmaschlitz und Schubtunnel gelöscht), Seitenauspuff mit Kühlgerippe `tw_seitenauspuff_b` in `models/ut_triebwerke_b.gd`
- Packkralle `ut_kralle_*` in `models/ut_dockkralle.gd` (Schiene, Traverse, zwei Backen, Gelenk), 15956 Dreiecke, noch nirgends eingebaut. Der User ist zufrieden.
- Dose Pete `ut_dose_pete` (`models/ut_pete.gd`), Stoffende als Skript `world/werft_stoffende.gd` (nicht an die Dose gehängt)
- Sauerstoffflasche abgenutzt `ut_o2_flasche_b` (`models/ut_o2_flasche_b.gd`)
- Spielzeuge `ut_zeug_gaboot`, `ut_zeug_modellschiff` (`models/ut_spielzeug.gd`), 30 cm, und an den Orten eingesetzt: `orbit/wracks.gd`, `orbit/bergung.gd`, `orbit/monde.gd` (Beiboot `ga_boot` und `mk_modellschiff` dort entfernt)
- Schiffe: Sonnenuhr (`world/neu_sonnenuhr.gd`, überarbeitet, aber nun in "falscher Artstyle"), Alteisenmann (`world/neu_alteisenmann.gd`, außen und innen überarbeitet, bleibt ausnahmsweise), Yacht außen (`world/neu_yacht.gd`, Taille nicht eindeutig erkennbar)
- Freies Schaustück Morgenpost `fr_boot`, `fr_salon` (`models/fr_schiff.gd`), nur Anschauen

## Geändert oder entfernt am 29.12.
- Landekrallen aus den Plänen kb_* und hd_* entfernt (Yacht und Nachtschwalbe haben ihre eigenen Landebeine noch)
- Karren und Greifer (Kleinboote) bleiben (zwischendurch gelöscht und wiederhergestellt)
- Plasmaschlitz-Triebwerk, Schubtunnel gelöscht (Konzepte)
- Vermesser aus der Orbit-Karte genommen (`orbit/system.gd`), nur noch über F5/Ortsliste
- `HERSTELLER.md`: die vier Hersteller (Ostrava, HBS, Asterion, Vektra) auskommentiert; Datei liegt nicht in Git
- Umgebungslicht hellblau, temporär (`main.gd`, `orbit/himmel.gd`)
- `tools/codex_raetsel.py`: erlaubte Pfade für Codex um `world/neu_*.gd`, `tools/plan_kutter.py`, `tools/plan_risse.py` erweitert

## Noch nicht committet (Auswahl, `git status` zeigt alles)
Geändert: `orbit/bergung.gd`, `orbit/monde.gd`, `orbit/system.gd`, `orbit/wracks.gd`, `tools/szene.gd`, `tools/codex_raetsel.py`, `world/neu_alteisenmann.gd`, `world/neu_sonnenuhr.gd`, `world/neu_yacht.gd`, F5-Bilder `assets/orte/neu_*`, `docs/ALTEISEN_STEALTH_WUENSCHE.md`.
Neu: `models/ut_dockkralle.gd` und Meshes, `world/werft_stoffende.gd`, `docs/SCHIFFSLISTE.txt`, diese Datei, Aufträge 34 bis 40, `HERSTELLER.md`.
Von anderer Seite geändert (nicht meine): `KONZEPT_MODULE.md`, `MODELL_VORGABEN.md`, `SCHIFFBAU.md`.

## Offene Fragen an den User
1. Committen? Wenn ja, Name des Meilensteins.
2. "Das kleine Wetter" (`vermesser_jenseits`) auch aus dem Hauptspiel nehmen?
3. Sonnenuhr aus der Orbit-Karte nehmen (liegt in "falscher Artstyle")?
4. Karren-Konzeptmodelle `kz_karren_a/b` (`models/kz_boote.gd`) behalten?
5. Dockingkralle an der Anselm Frey: Konzept für Einbau und Bewegung von Codex? (`docs/DOCKINGKRALLE.md`)
6. Gang A der Anselm Frey im Spiel fotografieren? (Aussehen nicht dokumentiert, aus der Story nur: Rosttür, drei Scharniere, dahinter Gang A)
7. Stoffende (`werft_stoffende.gd`) an Pete hängen?
8. Doppelte Schiffsfassungen klären: `kb_packesel`/`neu_packesel`, `lx_yacht`/`neu_yacht`, `hd_alteisen`/`neu_alteisenmann`, `hd_kolonial`/`neu_kolonialwaren`, `lx_stealth`/`neu_nachtschwalbe`
9. Teile, die durch die Wände ragen (Karren, Packesel, Flickkahn): bei der Hauptsitzung in Arbeit, Kritik im Wortlaut an sie weitergeben?
10. Gang A, Hochofen/Schmelzgang (6 x 5 m, Achteck, wird röter und desintegriert; `docs/SPIELIDEEN.md`, `docs/CODEX_SCHMELZGANG.md`): wann bauen?
11. Morgenpost: Bild war zu klein und dunkel; neu aufnehmen?

## Weitere Dokumente
- Wünsche des Users: `docs/YACHT_UEBERARBEITUNG.md`, `docs/ALTEISEN_STEALTH_WUENSCHE.md`, `docs/DOCKINGKRALLE.md`, `docs/SPIELIDEEN.md`
- Schiffsliste mit Kategorien: `docs/SCHIFFSLISTE.txt`
- Aufträge und Codex-Antworten: `auftraege/klein/NR_*.txt` und `.out`

## Morgen als Erstes
1. Logs `.tmp/klein36b.log` bis `klein40.log` prüfen (`== NR 0`).
2. Fertige Aufträge backen und aufnehmen, Bilder zeigen, nur wenn sie zum Auftrag passen.
3. Offene Fragen mit dem User durchgehen, dann ggf. committen mit benanntem Meilenstein.

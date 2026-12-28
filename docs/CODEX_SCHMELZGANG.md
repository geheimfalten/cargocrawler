# Codex-Antwort zum Schmelzwerk (29.12.2026)

Hinweis: Der User hat danach die Form festgelegt (Schmelzgang, Querschnitt 6 x 5 m, Achteck mit abgeschrägten Kanten, wird beim Hineinfliegen immer röter, dann Desintegration; siehe docs/SPIELIDEEN.md). Maße und Gestaltung unten sind überholt, Ablauf, Rohstofftabelle und Speicherung (statisches Dictionary rohstoffe in kg im Ausrüstungssystem) sind Vorschläge.

## 1. Ofenöffnung und Abmessungen

Ich würde den Hochofen als riesigen industriellen **Schrottschlund mit zwei Einlässen** gestalten.

| Bauteil | Breite × Höhe × Tiefe |
|---|---|
| Hauptöffnung | 9,5 × 6,5 × 8 m |
| Schmelzkammer dahinter | 11 × 8 × 36 m |
| Nebenöffnung | 2,5 × 2 × 4 m |
| Außenmaße der Anlage | 15 × 12 × 46 m |

Durch die Hauptöffnung passen Kleinboote, Händler und die angegebenen Yachtrümpfe vollständig. Ausladende Flügel, Antennen und Kräne müssen gegebenenfalls abgeschnitten werden. Das Werftschiff muss der Spieler bewusst zerlegen.

Die Nebenöffnung nimmt einzelne Module, Containerstücke und Kleinschrott auf.

**Gestaltung:** Rechteckiger Schlund mit abgeschrägten Ecken, schweren zweiteiligen Schiebetoren, glühenden Schamottplatten, seitlichen Einzugswalzen und einer ausfahrbaren Förderrampe. In Mikroschwerkraft übernehmen magnetische Rollen und ein schwaches Traktorfeld den Einzug.

## 2. Einschmelzen im Spiel

1. **Einliefern:** Sobald das Wrack im Schlund liegt, zeigt eine große Anzeigetafel Masse, Materialzusammensetzung und erwarteten Erlös.
2. **Einziehen:** Walzen greifen, das Wrack bewegt sich mit 1,5 m/s hinein. Solange das Tor offen ist, kann der Spieler abbrechen.
3. **Aufheizen:** Das Tor schließt. Durch Sichtschlitze sieht man dunkelrote, orange und schließlich gelbweiße Glut. Lack verkohlt, Rauch wird abgesaugt.
4. **Schmelzen:** Das Wrack sackt zusammen und schrumpft abschnittsweise in ein glühendes Bad. Funken, abfallende Teile und flüssige Metallströme begleiten den Vorgang.
5. **Ausgabe:** Barren erscheinen auf dem Ausgabeband oder die vereinbarte Gutschrift wird ausgezahlt.

Dauer nach Torschluss etwa **8–30 Sekunden**. Technisch genügt eine vereinfachte Animation mit Partikeln und anschließendem Löschen der Körper.

## 3. Ressourcen und Speicherung

Ein eigenes statisches Dictionary `rohstoffe` im bestehenden Ausrüstungssystem, gespeichert in Kilogramm als Fließkommazahlen.

| Material | Ausbeute | Verwendung |
|---|---:|---|
| Stahl | 92 % | Träger, Bleche, Stahlbarren |
| Aluminium | 88 % | Leichtbauplatten |
| Kupfer | 95 % | Kabel, Spulen |
| Titan | 80 % | Hochwertige Bauteile |
| Edelmetalle | 75 % | Elektronik, Verkauf |
| Glas | 70 % | Fensterscheiben |
| Kunststoffe | 50 % | Granulat, Verpackung |

Ein Barren entspricht 25 kg. Restmengen bleiben gespeichert. Materialanteile folgen den ursprünglichen Bauteilen und werden beim Schneiden massenanteilig vererbt.

Die Buchung erfolgt einmalig beim unwiderruflichen Einschmelzen gemeinsam mit dem Entfernen des Wracks aus dem Spielstand.

## 4. Zusammenspiel mit der Packkralle

Die Anselm Frey bekommt eine **12 m weit öffnende Packkralle** mit zwei um 2,5 m versetzten Greifbacken. Eine Backe fährt auf einer Quertraverse, die andere dient als Gegenlager.

- Längsfahrt über dem Hangar auf 40 m Schienen.
- Querfahrt um jeweils 6 m.
- Hubweg 10 m, Drehung um 360°.
- Greifgeschwindigkeit 0,6 m/s.
- Tragfähigkeit im Spiel 500 Tonnen.

Der Spieler packt ein Wrack, dreht es längs zum Ofen und schiebt es zwischen die Einzugswalzen. Sobald diese übernehmen, öffnet er die Kralle.

Besonders reizvoll wäre, wenn sich zu breite Wracks tatsächlich verklemmen und der Spieler selbst entscheiden muss, welche Flügel, Triebwerke oder Aufbauten er vorher abschneidet und gewinnbringend weiterverkauft.
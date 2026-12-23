# Modell-Vorgaben fuer Cargocrawler

Ein Spiel in Godot 4.4.1 (GDScript). Der Spieler bergt Teile aus einem Raumschiffwrack in Mikroschwerkraft und
nimmt die Dinge aus naechster Naehe in die Hand. Stil: gebrauchte Industrie-Science-Fiction, glaubwuerdig, abgenutzt,
klare Silhouetten, kraeftige Akzentfarben der Hersteller. Kein Spielzeug-Look, keine blossen Kloetze.

## Technik
- Alle Modelle werden im Code gebaut, mit `kit/mesh_kit.gd` (Klasse `MeshKit`). **Zuerst ganz lesen**, dann `models/beispiel.gd`.
- Die Modelldatei hat genau diese Schnittstelle: `extends RefCounted`, `static func ids() -> PackedStringArray`,
  `static func build(id: String) -> MeshKit`. Ein `match`, pro Modell eine eigene `static func`. Am Ende `k.recenter()`.
- Meter, echte Groessen. +Y oben, -Z vorne. `push()` und `pop()` immer paarweise.
- Farben als `Color("rrggbb")`. `mat(farbe, metall 0..1, rauheit 0..1, leuchten 0..1)`.
  Kantenabrieb, Schmutz und Kratzer macht der Shader von selbst, also NICHT modellieren.
- Statische Typen verwenden. `for x: float in [-1, 1]` braucht den Typ. Keine Lambdas, keine externen Dateien.
- Keine deckungsgleichen Flaechen (Flimmern): Aufgesetztes steht mindestens 0.0005 m vor (bei Teilen ueber 1 m: 0.004 m).

## Qualitaet
- Die Silhouette muss das Ding sofort erkennbar machen. Danach 2 bis 4 passende Details: Schrauben, Fugen, Griffe, Anschluesse,
  Aufdruck mit `label()` (Hersteller oder Typ, kurz), Leuchtpunkte.
- Rundes mit `lathe()`, `tube()` und `torus()` bauen, nicht mit Kaesten.
- "Kaputt" sichtbar machen: verbogen, Riss als dunkle duenne Zackenlinie, Brandfleck, fehlende Ecke, offenes Ende.
- Aehnliche Teile teilen sich Hilfsfunktionen, unterscheiden sich aber in Farbe, Form und Zustand.
- Dreiecke: kleine Gegenstaende 300 bis 2500, grosse Module 2000 bis 12000. Kleine Rundungen brauchen selten ueber 20 Seiten.

## Pruefen
Ohne Fenster, dauert etwa eine Sekunde:

    powershell -NoProfile -File tools/check.ps1 models/DATEI.gd

Zeigt Dreiecke und Masse und muss mit `0 Fehler` enden. Falls Godot in der Sandbox nicht startet, im Abschlussbericht sagen
und den Code besonders sorgfaeltig gegenlesen. Bilder rendert der Auftraggeber.

## Regeln
- Nur die eigene, im Auftrag genannte Datei anlegen oder aendern. Andere arbeiten gleichzeitig an anderen Dateien.
- Nichts installieren, kein Netz, kein Git.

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

## Zusammenhalt: jedes Modell wird zerschnitten
Im Spiel ist alles schneidbar, auch innen. Der Schneider kennt keine Bauteile, nur Koerper. Er rechnet so:
**Was sich beruehrt oder ineinander steckt, haengt zusammen. Was durch Luft getrennt ist, haengt nicht zusammen**, egal wie nah es ist.
Als Beruehrung gelten hoechstens 2 bis 4 mm Abstand (0,2 % der Modelllaenge, mindestens 1,5 mm). Daraus folgt:

- **Nichts schwebt.** Jeder Koerper beruehrt einen anderen. Tragende Verbindungen stecken 5 bis 10 mm ineinander, Aufgesetztes
  (Schilder, Schrauben, Leuchten) liegt auf oder steckt etwas in der Flaeche. Ein schwebendes Teil faellt nach dem Schnitt einzeln ab.
- **Was getrennt sein soll, hat Luft.** Mindestens 10 mm zwischen Teilen, die nicht verbunden sind, etwa Rohr und Nachbarrohr.
- **Nur geschlossene Koerper.** Jedes Blech hat Vorder- und Rueckseite und eine Dicke, mindestens 10 mm, Waende 20 bis 60 mm, Rohre und Gehaeuse ab 5 mm. Keine
  offenen Flaechen, keine Flaechen ohne Rueckseite. Normalen zeigen nach aussen, in einem Hohlraum also in den Hohlraum.
- **Hohles ist wirklich hohl.** Rohre und Behaelter haben eine Aussenhaut, eine Innenhaut und am offenen Ende einen Ring dazwischen.
  Ein voller Zylinder ist voll und zeigt nach dem Schnitt eine volle Schnittflaeche.
- **Doppelwand = zwei Waende plus Abstandhalter.** Zwei eigene geschlossene Platten, dazwischen der Hohlraum, und sichtbare Stege oder
  Bolzen, die in BEIDE Platten 10 mm hineinragen. Abstand der Stege hoechstens 0,8 m, dazu ein Rahmen am Rand. Ohne Stege sind es zwei
  lose Platten. Ein Ausschnitt zwischen zwei Stegen faellt heraus, einer ueber einem Steg haengt noch an der hinteren Wand.
- **Sandwich statt Doppelwand**, wenn im Hohlraum nichts liegt: Platte, fester Kern, Blech, jede Schicht steckt 5 mm in der naechsten.
  So sind die Raumwaende gebaut (`world/builder.gd`). Ein Ausschnitt bleibt ein Stueck und zeigt am Rand den Kern.
- **Buendel = Einzelteile plus Halter.** Rohre und Kabel beruehren einander nicht. Schellen oder Traeger beruehren jedes Teil des
  Buendels, eine an jedem Ende und dazwischen hoechstens alle 1,5 m.
- **Hohlraeume sind Raeume.** Was darin liegt (Leitung, Daemmung, Kasten), ist mit einem Halter an EINER Wand befestigt.
- **Nicht doppelt bauen.** Keine zwei Koerper am selben Platz und keine deckungsgleichen Flaechen. Ein Teil, das ganz in einem anderen
  steckt, ist nach dem Schnitt sichtbar: weglassen oder den aeusseren Koerper hohl bauen.

`tools/check.ps1` prueft das mit. Teile, die weniger als 20 mm (bei Modellen ueber 2 m: 1 % der Laenge) schweben, rueckt das Backen
von selbst heran, das meldet ein `Hinweis`. Was weiter weg schwebt, ist ein `FEHLER`: Halter oder Steg bauen, nicht nur verschieben.

Kurze Probe beim Bauen: In Gedanken quer und laengs durchschneiden. Welche Stuecke bleiben, und was haelt jedes davon?
Im Abschlussbericht steht je Modell ein Satz dazu: was traegt, was ist hohl, was haelt die Teile zusammen.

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

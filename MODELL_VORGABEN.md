# Modell-Vorgaben fuer Cargocrawler

Ein Spiel in Godot 4.4.1 (GDScript). Der Spieler bergt Teile aus einem Raumschiffwrack in Mikroschwerkraft und
nimmt die Dinge aus naechster Naehe in die Hand. Stil: gebrauchte Industrie-Science-Fiction, glaubwuerdig, abgenutzt,
klare Silhouetten, kraeftige Akzentfarben der Hersteller. Kein Spielzeug-Look, keine blossen Kloetze.

## Technik
- Alle Modelle werden im Code gebaut, mit `kit/mesh_kit.gd` (Klasse `MeshKit`). **Zuerst ganz lesen**, dann `models/beispiel.gd`.
- Die Modelldatei hat genau diese Schnittstelle: `extends RefCounted`, `static func ids() -> PackedStringArray`,
  `static func build(id: String) -> MeshKit`. Ein `match`, pro Modell eine eigene `static func`. Am Ende `k.recenter()`, **außer** bei den Werft-, Boots- und Luxusteilen (Präfix `ut_`, `lx_`): dort kein `recenter()`, der Ursprung steht wie im Auftrag angegeben (Mitte Standfläche, Anbauteile mit dem Rücken bei +Z).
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

## Neu seit 27.12.2026

Stand der Arbeit mit Codex (`tools/codex_raetsel.py`, Aufträge unter `auftraege/`). Die Regeln oben gelten weiter, dazu:

### Präfixe und Look
- **`ut_`**: Werft und Arbeitsboote. Der Shader blättert hier zusätzlich Lack ab und lässt ihn verbeult wirken (`Look.stoff` wählt ihn nach dem Präfix). Farben: Containerorange c4672a, Braun 7b4a2d, Rost 8a4a30, Grundierung 7a3a2c, blanker Stahl 9aa3a6, Warnstreifen e0b324 und 1a1d1f.
- **`lx_`**: Luxus und zivil. Perlweiß f4f4f0, Elfenbein e8e4d8, Hellgrau c9ced0, Chrom, Messing c9a45a, Glas a5c8cc. Kein Rost, keine Beulen, keine Warnstreifen, Fugen bündig. Der Shader macht dort keinen Lackabrieb.
- Beide: Dellen und Abrieb macht der Shader, nicht das Modell.

### Mehr Bruchstücke ist gewollt
Utility-Teile sind absichtlich aus vielen einzelnen Teilen gebaut: dünne Bleche (8 bis 14 mm), Gitter aus Einzelstäben, Kabelbündel aus einzelnen Adern (6 bis 14 mm), Schweißnähte als eigene Raupen, Glas als geschlossene Schale (4 mm). Das Schneiden soll viel hergeben.

### Gewollt lose
Ausnahme zur Regel "nichts schwebt": Teile, die der Spieler einzeln herausnehmen soll, bleiben lose, zum Beispiel die Ware im Fangnetz (`ut_fangnetz_voll`). Der Prüfer meldet sie als schwebend, das ist dann gewollt und steht im Abschlussbericht. Bei allen anderen bleibt die Regel.

### Abnehmbare Verkleidungen
Jede Verkleidung ist ein eigenes Teil mit vier bis sechs Clips oder Schnellverschlüssen an den Kanten (`lx_paneel_*`). Die Verschlüsse sind die Halterungen, die der Spieler löst oder durchtrennt. Dahinter liegt der Kabelweg vollständig frei (`lx_kabelbaum_*`), nicht aufgeklebt.

### Stoffe
- **Erde** (`ut_erd*`): wird beim Zerschneiden zu Staub, das Spiel löscht die Stücke nach etwa einer Sekunde. Modelle bleiben klein und krümelig, ohne Hohlräume.
- **Wasser**: Behälter hat nur einen Pegel (Meta `pegel`). Wasser im Freien sind nur wenige Blasen (`ut_wasserblase_klein` 4 l, `_gross` 12 l): Kugel aus 24 Segmenten, möglichst wenige Dreiecke.
- **Sichtrohre** (`ut_sichtrohr_*`) tragen einen durchgehenden Glasstreifen, damit man die Blasen wandern sieht.

### Maße der Zurrtechnik
Container 6,0 x 2,6 x 2,6 m (Halbcontainer 3,0 m), Zurrrahmen 6,2 x 0,5 x 2,7 m, Rohrsattel 6,0 x 0,8 x 2,8 m, Spanngurt quer 2,8 x 2,8 m. Ein Container steht um 0,38 m über dem Rahmenursprung.

### Aufträge an Codex
- Eine gemeinsame Sitzung, ein Auftrag je Datei oder Dateipaar, 5 bis 15 Minuten.
- Nur lesen, nichts ausführen. Codex kennt nur, was angehängt wird (`@@DATEI pfad von bis`). Die Maßliste (`tools/ut_masse.py`) und ein Muster (`models/ut_fracht.gd`) immer mitgeben.
- Typische Fehler: fehlende Konstanten in zweiter Datei, Tippfehler in Zahlen, ein Leerzeichen im Namen. Nach dem Lauf `tools/check.gd`, dann `tools/bake.gd`, `tools/masse.gd`.
- Erlaubte Pfade stehen in `ERLAUBT` in `tools/codex_raetsel.py` (`ut`, `lx`, `abbau`, `neue`, `raetsel`).

# Schiffe bauen

Entwirf das Schiff aus seiner Aufgabe heraus. Eine Bergungswerft braucht vielleicht von außen erreichbare Pumpen. Auf einer Fähre verschwinden dieselben Geräte unter den Sitzen. Beide Entwürfe folgen den [Modulregeln](KONZEPT_MODULE.md). [Hersteller und Bauweisen](HERSTELLER.md) sammelt Ideen, die [Modellvorgaben](MODELL_VORGABEN.md) erklären die Schnittgeometrie.

## Vom Entwurf zum Einbau

- **Funktion** — Was braucht das Gerät, was gibt es ab und was leitet es weiter?
- **Konstruktion** — Wo liegen am konkreten Modell Einlass, Auslass, Stecker und Befestigungen?
- **Einbau** — Wie erreicht die Leitung diesen Anschluss auf diesem Schiff? Was wird beim ersten Schnitt frei und was hält danach noch?

Beispiel für einen Umbau im Bestand: Eine neue Pumpe hat beide Rohrstutzen unten. Führe die Rohre in passenden Bögen an die Stutzen und lass dem Stromkabel vor dem Stecker Bewegungsspielraum. Der alte Wanddurchlass kann bleiben. Für die geänderten Anschlüsse braucht der heutige Baukasten einen eigenen Steckbrief und gegebenenfalls angepasste Spiellogik.

## Der vorhandene Baukasten

Die folgenden Schritte beschreiben den Planer in `tools/schiffbau.py`. Maße in Beispielaufrufen sind Parameter. Prüfgrenzen, verfügbare Linien und automatische Leitungswege beziehen sich auf dieses Werkzeug. Sie legen keine allgemeine Bauweise für die Spielwelt fest.

## In fünf Schritten

1. `tools/plan_kutter.py` kopieren und umbenennen. Es ist das kürzeste vollständige Beispiel, rund 70 Zeilen.
2. Räume, Rumpf, Module und Leitungen eintragen.
3. `python tools/plan_NAME.py` baut den Plan und nennt jeden Verstoß mit Ort.
4. `python tools/bauzeichnung.py NAME` zeichnet ihn nach `shots/bau_NAME.png`. Verstöße sind dort rot nummeriert.
5. Bei null Verstößen im Spiel prüfen und ansehen, siehe [Prüfen](#prüfen).

**Maße:** x nach Steuerbord, y nach oben, s in Metern vom Heck nach vorn. Ein Modul zeigt mit der Vorderseite zum Bug, solange es nicht gedreht ist.

**Reihenfolge im Skript:** Räume, Türen und Einstiege, dann Rumpf, Module, Gestelle, Lampen, zuletzt Leitungen. Unter den Leitungen kommen dicke Rohre zuerst. Was schon steht, umgehen spätere Leitungen, umgekehrt nicht.

## Bauweisen

### Räume und Rumpf

| Aufruf | Baut |
|---|---|
| `raum("bruecke", "Brücke", (x0, x1), (y0, y1), (s0, s1), "schiff")` | Raumkasten mit Innen- und Außenwand |
| `durchgang("maschine", "bruecke")` | Tür mit Kragen zwischen zwei Räumen, die voreinander liegen |
| `einstieg("luke", "bruecke", "steuerbord", s, halb=5.4)` | offener Weg nach draußen und in den Zwischenraum. Der Planer prüft den Weg nach draußen |
| `rumpfteil("rumpf", breite, hoehe, laenge)` | Rumpf mit Spanten und Hüllenfeldern. Spanten weichen Türen und Einstiegen aus, weitere Bereiche nennt `meide=[(s0, s1)]` |
| `sektion(...)` | dasselbe mit jeder Zahl von Hand, für besondere Formen |
| `fuge("pylon_sb", "hinten", "rumpf", kragen=True)` | verbindet zwei Rumpfteile |
| `antriebsgondel(1, "rumpf", x, y, s, wand=3.6)` | ganze Baugruppe: Ausleger, Gondel, Triebwerk, Dose und Kabel. `1` steht für Steuerbord, `-1` für Backbord |

### Module

| Aufruf | Baut |
|---|---|
| `an_wand("v1", "verteiler", "maschine", "backbord", s, y=0.9)` | Modul mit dem Rücken bündig an der Wand. Ohne `y` steht es auf dem Boden. An Heck und Bug steht statt s der Wert x |
| `im_raum("reaktor", "reaktor", "maschine", x, s)` | Modul frei im Raum, auf dem Boden oder mit `an="decke"` darunter |
| `gestell("reaktor")` | Pfosten und Riegel, damit jede Halterung eines frei stehenden Moduls Halt hat |
| `in_teil("gondel_sb", "tw", "triebwerk", (x, y, s))` | Modul im Maß eines Rumpfteils, auch wenn das schräg sitzt |
| `modul(...)` | Lage und Drehung ganz von Hand |

**Ausführung wählen:** Jeder dieser Aufrufe nimmt `variante="eigenbau"`, `"haushalt"`, `"industrie"`, `"baureihe1"` oder `"baureihe9"`. Lage, Halterungen und Anschlüsse bleiben gleich. Gibt es die Ausführung nicht, nennt die Meldung die vorhandenen.

**Leerer Platz:** `leer=True` legt Leitungen und Halterungen an, das Modul fehlt noch. `voll=0` lässt Steckfächer leer. Beides füllt der Spieler, siehe `tools/plan_eigner.py`.

Ein ganzes Schiff in einer Linie, zum Vergleichen oder Prüfen:

    LINIE=haushalt python tools/plan_kutter.py      (Git Bash, schreibt kutter_haushalt.json)

### Leitungen

| Aufruf | Baut |
|---|---|
| `verlege("schrank", "v1")` | Kabel oder Rohr, das seinen Weg selbst sucht. Ohne Anschluss nimmt es den nächsten freien. Wo mehrere Arten passen, den Anschluss nennen: `"wasser.roh"` |
| `verlege("a", "b", (x, y, s), r=0.07)` | dasselbe über einen Zwischenpunkt, mit anderer Dicke |
| `gondelrohr(1, "vz")` | Treibstoff bis zum Triebwerk einer Antriebsgondel |
| `deckenlicht("v1", "maschine")` | Lampen in Reihe unter der Decke, breite Räume mit `neben=` in mehreren Reihen |
| `kabel(...)`, `rohr(...)` | Weg von Hand: `"x1.5"` fährt entlang x, `"yB"` bis zur Höhe des Ziels |
| `paneel(...)` | lösbares Paneel vor einer Leitung |

Die Wegsuche hält sich an Wände, geht nur gerade durch sie hindurch, meidet Türen, Spanten, Module und freie Anschlüsse und legt Leitungen gern nebeneinander. Je Leitung braucht sie bis zu einigen Sekunden.

## Wenn etwas gemeldet wird

| Meldung | Abhilfe |
|---|---|
| ... trifft ..., Abstand ... | `verlege` statt `kabel` nehmen, oder die Leitung früher verlegen |
| läuft durch ein Modul | Modul verschieben oder Zwischenpunkt angeben |
| läuft ... in einer Wand | Die Leitung läuft in der Wand entlang. Zwischenpunkt davor oder dahinter setzen |
| läuft durch einen Spant | weiter nach innen legen oder `meide` am Rumpf nutzen |
| ist 12 m lang, erlaubt sind 11 | Dose oder Verteiler dazwischensetzen, ein passender Ort steht darunter |
| hat keinen freien Anschluss | zweiten Verteiler oder eine Dose setzen |
| kein Weg gefunden | Umgebung ist zu eng. Bauzeichnung ansehen, Modul verschieben |
| Halterung ohne Halt | `gestell(...)`, draußen einen Balken an ein Rumpfteil setzen |
| ragt aus dem Raum, steckt in ... | `an_wand` rechnet die Lage selbst aus |
| bekommt kein strom, bleibt offen | Leitung fehlt |
| kein Weg nach draußen | `einstieg(...)` |

## Neue Modulart

1. Modell bauen und backen, danach `tools/masse.gd` laufen lassen.
2. Steckbrief in `tools/steckbriefe.py` ergänzen: Anschlüsse, Halterungen, Bedarf, Einstellungen. Verbraucher brauchen einen Eintrag in `LAST` mit Verbrauch und Rang.
3. `python tools/steckbriefe.py`, danach `tools/anschluesse.gd`. Das rückt jeden Anschluss auf die Oberfläche des Modells.
4. `python tools/bauzeichnung.py modul NAME` zeigt Anschlüsse und Halterungen von drei Seiten.
5. Ein Blatt in `data/katalog.json` anlegen.
6. Zeigt die Bedienseite des Modells nach +z statt nach -z, gehört die Art in `GEWENDET` in `tools/schiffbau.py`.

**Einstellungen** schreibt man mit `stufen(("niedrig", "Folge"), ("normal", "Folge"), start=1)`. Der Text erscheint am Pult. Die Wirkung kommt in `world/stellwerk.gd`, das Aussehen in `_gestellt` in `world/pruefschiff.gd`. Eine Einstellung ohne Wirkung gibt es nicht.

## Austauschbare Ausführung

Diesen Weg wählen, wenn das Gerät ohne Umbau in vorhandene Plätze passen soll. `ausf(...)` übernimmt Anschlüsse und Halterungen der Modulart. `world/einbau.gd` erkennt passende Plätze an dieser Art. Neue Hersteller sind frei erfindbar. Für zusätzliche Linien muss die Zuordnung in `tools/steckbriefe.py` erweitert werden. Abweichende Anschlüsse als eigene Modulart anlegen und das Verhalten im Spiel prüfen. Ein automatischer Adapter ist im Einbauablauf nicht vorgesehen.

1. In `tools/varianten_auftrag.py` Gerät und Beschreibung bei der Linie eintragen, dann das Skript laufen lassen. Es schreibt den Codex-Auftrag mit allen Maßen, Anschlüssen und Haltepunkten.
2. `bash tools/codex_job.sh var_LINIE` holt das Modell. Anschlüsse und Laschen kommen aus `models/norm.gd`, damit alles passt.
3. `tools/variantenprobe.gd -- models/var_LINIE.gd` prüft, ob es wirklich austauschbar ist: Außenmaß, Anschlüsse frei, Haltepunkte erreichbar, nichts schwebt.
4. Backen, `tools/bake_wenden.gd` und `tools/masse.gd`.
5. Gewicht, Preis und Kennwerte mit `ausf(...)` in `tools/steckbriefe.py` eintragen, danach wie bei einer neuen Modulart.
6. `python tools/plan_messe.py` stellt es in die Modulmesse. Ansehen mit `plan=messe`.

## Neue Bauweise

Wiederkehrende Baugruppen lassen sich in `tools/schiffbau.py` als Funktion zusammenfassen.

- **Aus vorhandenen Teilen:** Sie ruft nur `raum`, `sektion`, `modul`, `balken`, `kabel` und `rohr` auf. Dann gelten Prüfung, Schnitt und Bordnetz von selbst. `antriebsgondel` ist das Muster.
- **Maße statt Zahlen:** Größen kommen aus `koerper(art, drehung)` und `RAUM[...]`, damit sie bei geänderten Modellen stimmen.
- **Beide Seiten:** Ein Vorzeichen `z` (1 oder -1) spiegelt die Baugruppe.
- **Neue technische Prüfung:** Sie kommt in `pruefen()` und bekommt einen Fall in `tools/schiffbau_probe.py`, der sie absichtlich verletzt.

## Prüfen

Am eingebauten Schiff zuerst nur die Abdeckung anschneiden. Bleiben die dahinterliegenden Leitungen intakt? Dann in getrennten Versuchen Kabel und Rohr treffen. Beobachte die freien Kabelenden, die Austrittsstelle am Rohr und die Geräte mit und ohne Ersatzversorgung. Prüfe auch einen tiefen Schnitt durch mehrere Teile. Eine bestandene Planprüfung allein zeigt diese Folgen nicht.


| Befehl | Prüft |
|---|---|
| `python tools/schiffbau_probe.py` | ob die Planprüfung elf eingebaute Fehler erkennt |
| `tools/pruefprobe.gd -- ort=pruefschiff plan=NAME bau wege leitungen module` | im Spiel: Halt, begehbare Räume, Probeschnitt an jeder Leitung, jedes Modul zerteilt |
| `tools/einbauprobe.gd -- ort=pruefschiff plan=kutter tausch` (oder `plan=eigner aufbau`) | Module tauschen, eigenes Schiff in Gang bringen |
| `tools/nachprobe.gd -- ort=NAME` | Einstellungen und Ausführungen auf einem älteren Schiff |
| `tools/ausfuehrungsprobe.gd -- ort=pruefschiff ausfuehrungen` | ob die Kennwerte der Ausführungen wirken |
| `tools/stellprobe.gd -- ort=pruefschiff ruhe_ strom hitze druck platzen vorrat akku abgang pult wirkung tempo` | Einstellungen, nur am Prüfschiff |

Ansehen, in PowerShell im Projektordner:

    & "$env:APPDATA\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe" --path . -- ort=pruefschiff plan=kutter

## Grenzen

- `verlege` kennt nur rechte Winkel. In schrägen Rumpfteilen führt man Leitungen mit `lokal(teil, punkt)` von Hand.
- `gestell` geht nur in Räumen, `einstieg` nur in den Bordwänden.
- Es gibt vier Medien: Strom, Daten, Treibstoff und Wasser. Ein weiteres braucht Einträge in `world/bauplan.gd` und `FARBE` in `world/pruefschiff.gd`.
- Ein Schiff mit Ladetor braucht ein Modul namens `tor` und `P["tor"]` mit der Mitte des Tors, siehe `tools/plan_pruefschiff.py`.


## Beispiele im Projekt

- `tools/plan_pruefschiff.py` zeigt das Zusammenspiel von Leitungen, Geräten und Schnittproben. Bei langen beweglichen Kabeln prüft der Planer die Länge einzelner Abschnitte, damit Schnitte auch nahe den Enden greifen.
- `world/zusatznetz.gd` bindet zusätzliche Geräte in das Bordnetz ein. `world/nachruestung.gd` betrifft ältere Schiffe.
- Die Abbaustation (`ort=pruefschiff plan=abbau`) zeigt Sondergeräte wie den Traktortunnel und die Railgun. Deren Steuerung und Prüfung stehen in `world/abbau_railgun.gd` und `tools/railgunprobe.gd`. Weitere Beispiele sind in [Bauteile](BAUTEILE.md) aufgeführt.

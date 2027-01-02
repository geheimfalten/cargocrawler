# Codereferenz

Erzeugt von `tools/doku.py`, nicht von Hand ändern. Kommentare sind wörtlich aus dem Code übernommen. Funktionen mit führendem `_` gelten als intern und fehlen hier. Erklärungen stehen in [CODE.md](CODE.md).

## Hauptszene und Oberfläche

### `auftrag.gd`

[Quelltext](../auftrag.gd) · 155 Zeilen · Basis `RefCounted`

> Auftraege der Haendler: Fehlt am Ziel der naechsten Fahrt etwas, sucht der Laden eine feste Zahl davon und zahlt einen Zuschlag. Regeln in KONZEPT_HANDEL.md, die Saetze der Haendler stehen in data/markt.json ("auftrag", Platzhalter). - Ein Auftrag je Haendler. Er haengt einfach da, man muss ihn nicht annehmen. Verkauft wird wie immer auf der Waage. - Jedes passende Stueck wird normal bezahlt. Ist die Zahl voll, kommt ZUSCHLAG auf alles, was dafuer abgegeben wurde. - Was im selben Laden gekauft wurde, zaehlt nicht. Sonst liesse sich im Kreis verkaufen. - Jeder erfuellte Auftrag erhoeht, was man anschreiben lassen darf. Alles Veraenderliche liegt in Markt.stand.auftraege und wird damit mitgespeichert.

| Funktion | Kommentar im Code |
|---|---|

### `automat.gd`

[Quelltext](../automat.gd) · 762 Zeilen · Basis `CanvasLayer`

> Automatik: Fuehler melden, der Automatikrechner schaltet nach Regeln, grosse Anzeigen zeigen Programme. Konzept: KONZEPT_AUTOMATIK.md - Ein Fuehler zaehlt nur mit Strom und Signal. Eine Regel wirkt nur, wohin das Kabel des Automatikrechners reicht. - Eine Regel schaltet, wenn ihre Bedingung eintritt, und auf Wunsch zurueck, wenn sie endet. Wer dazwischen von Hand verstellt, behaelt recht. - Zwischen zwei Schaltungen derselben Regel liegen mindestens fuenf Sekunden, damit nichts flattert. - Programme und Texte der Anzeigen sind gewoehnliche Einstellungen: verstellbar am Gehaeuse, am Zentralcomputer und durch Regeln.

| Funktion | Kommentar im Code |
|---|---|

### `automatikraum.gd`

[Quelltext](../automatikraum.gd) · 103 Zeilen · Basis `RefCounted`

> Eine Automatik an beliebigem Ort im Level: Rechner, Fuehler, Warnleuchte und Tueren, die nach Regeln schalten (automat.gd). Braucht ein Zusatznetz (world/zusatznetz.gd) fuer Kabel und Schleuse. Beispiel fuer Ort E, Tuer schliesst bei Bewegung: var z := Zusatznetz.neu(self) var tuer := z.schleuse("e_tuer", "e_strom", mitte, achse, "bug_auto", "Tür Automatikraum") z.kabel("ANSCHLUSS_MIT_STROM", "e_strom", [Punkte]) var a := Automatikraum.neu(self, z, "bug_auto", "e_strom") a.rechner("e_rechner", Transform)                       die Bedienseite zeigt nach -Z a.fuehler("e_fuehler", "fuehler_bewegung", Transform, [Punkte vom Rechner zum Fuehler]) a.tuer(tuer, [Punkte vom Rechner zur Tuer]) a.regel("e_fuehler", 0, "e_tuer", "Tür", 0)             wenn er meldet, dann zu, danach wieder auf ... alles davon vor sight.setup() und cutter.setup() z.anschliessen()                                        nach _netz() a.anschliessen()                                        gleich danach main.gd legt automat.gd dann von selbst an, weil ein Automatikrechner im Bordnetz steht.

| Funktion | Kommentar im Code |
|---|---|

### `bildschirm.gd`

[Quelltext](../bildschirm.gd) · 147 Zeilen · Basis `Node`

> Ein Bildschirm in der Welt, vor den die Kamera faehrt: Glas aufs Modell setzen, davorfahren, Maus und Tasten aufs Glas umrechnen. Benutzt vom Teilekatalog (katalog.gd) und vom Zentralcomputer (zentrale.gd). Die Welt laeuft dabei weiter.

**Signale:** `taste(k: Key, echo: bool)`, `zeichen(t: String)`, `abgerissen`

| Funktion | Kommentar im Code |
|---|---|

### `datenleser.gd`

[Quelltext](../datenleser.gd) · 205 Zeilen · Basis `Node3D`

> Datenmodule: lose Steckkassetten mit Notizen zum Unterschlupf und zum Werkzeug. Inhalt in data/datenmodule.json. Man findet sie an vielen Orten, traegt sie in der Pfote oder im Rucksack zum Modulleser in der Werkstatt des Unterschlupfs und laesst sie davor los (oder drueckt B). Eingesetzt sind sie lesbar (katalog.gd, Gruppe Datenmodule) und wirken dauerhaft. Was steckt, steht in Ausruestung.hat und reist und speichert damit wie jede Aufruestung. Verloren geht keines: Was weder steckt noch mitgetragen wird, liegt beim naechsten Besuch wieder an seinem Platz.

| Funktion | Kommentar im Code |
|---|---|

### `debugmenue.gd`

[Quelltext](../debugmenue.gd) · 291 Zeilen · Basis `CanvasLayer`

> Debug-Menue auf F5: alle Orte und alle Schiffsplaene (auch Entwuerfe) als Bilderraster im Stil der Figurenauswahl (player/auswahl.gd). Karten Kante an Kante, nur Bild und Name. Die gewaehlte zeigt sich von innen. Pfeiltasten oder Maus, Eingabe springt, Tippen filtert, F5 oder Esc schliesst. Bilder macht tools/ortbilder.gd. Gebraucht wird nur haupt.wechseln(ziel) und haupt.ORTE.

| Funktion | Kommentar im Code |
|---|---|

### `einstellpult.gd` · Einstellpult

[Quelltext](../einstellpult.gd) · 175 Zeilen · Basis `CanvasLayer`

> Einstellungen eines Moduls, Taste B am Gehaeuse. Am Zentralcomputer uebernimmt zentrale.gd, die Geraeteauswahl hier ist nur der Ersatz ohne ihn. Die Welt laeuft weiter: Wer waehrenddessen gestossen wird oder wegtreibt, laesst das Pult los.

| Funktion | Kommentar im Code |
|---|---|

### `hud.gd` · Hud

[Quelltext](../hud.gd) · 259 Zeilen · Basis `Control`

> Schlichte Anzeige: Fadenkreuz, Ziel, vier Gliedmassen, Tempo, Bergeliste.

| Funktion | Kommentar im Code |
|---|---|

### `katalog.gd`

[Quelltext](../katalog.gd) · 1435 Zeilen · Basis `CanvasLayer`

> Teilekatalog (Taste Tab): Datenblaetter aller Module mit Funktion, gezeichnet aus den echten Modellen. Inhalt steht in data/katalog.json. Wer beim Aufschlagen ein Modul ansieht, landet gleich auf dessen Blatt. Waehrend man liest, steht das Spiel. Dieselben Seiten laufen auf Bildschirmen in der Welt (Wandanzeigen, Verwaltungscomputer). Dort liest man mit Taste B, und die Welt laeuft weiter.

| Funktion | Kommentar im Code |
|---|---|

### `laden.gd`

[Quelltext](../laden.gd) · 617 Zeilen · Basis `Node3D`

> Offenes Warenhaus auf einem Haendlerschiff. Regeln in KONZEPT_HANDEL.md, Preise in data/handel.json, Ware im Bauplan ("ware"). - Alles Ausgestellte ist echt. Man nimmt es aus dem Regal, traegt es herum oder steckt es ein. Zurueckgelegt ist zurueckgelegt. - Die Kasse zeigt, was man bei sich hat. B bezahlt. - Wer ohne Bezahlen geht, laesst anschreiben. Ab einer Grenze verkauft der Laden nichts mehr, bis das Buch leer ist. - Auf der Schwingwaage verkauft man. Sie misst die Masse, der Bildschirm begruendet den Preis.

| Funktion | Kommentar im Code |
|---|---|

### `main.gd`

[Quelltext](../main.gd) · 914 Zeilen · Basis `Node3D`

> Hauptszene: baut Welt, Spieler, Kamera und Anzeige auf und uebersetzt Eingaben in Absichten.

| Funktion | Kommentar im Code |
|---|---|

### `markt.gd`

[Quelltext](../markt.gd) · 390 Zeilen · Basis `RefCounted`

> Simulierte Wirtschaft: vier Handelsziele stellen her und verbrauchen, drei Haendlertypen fahren mit ihren Booten dazwischen. Daraus entstehen Preise und Schlagzeilen. Zahlen und Texte stehen in data/markt.json, Regeln in KONZEPT_HANDEL.md. - Gerechnet wird in Tagen, ein Tag dauert TAG Sekunden Spielzeit. Der Teilekatalog treibt die Uhr an, im Katalog steht sie. - Lage 1,0 heisst normal, darueber ist etwas knapp und teuer, darunter gibt es zu viel davon. - Ein Haendler kauft fuer das Ziel ein, zu dem sein Boot als Naechstes faehrt. Was es mitbringt, wird bei ihm billiger. - Der Spieler kann nicht zu den Zielen reisen. bei in markt.json legt nur Sektor und Entfernung fest. - Nachrichten brauchen Zeit: Je weiter weg ein Ziel ist, desto aelter ist, was man darueber weiss. Alles Veraenderliche liegt in stand, damit es sich speichern laesst.

| Funktion | Kommentar im Code |
|---|---|

### `marktblatt.gd`

[Quelltext](../marktblatt.gd) · 254 Zeilen · Basis `RefCounted`

> Blaetter der Gruppe Markt im Teilekatalog: die Zeitung, vier Handelsziele und die Boote der drei Haendler. Gerechnet wird in markt.gd, hier wird nur gemalt. k ist der Katalog, von ihm kommen Schriften und Felder.

| Funktion | Kommentar im Code |
|---|---|

### `post.gd`

[Quelltext](../post.gd) · 222 Zeilen · Basis `RefCounted`

> Leute und Schriftstuecke zum Markt: Zettel, Briefe, Aushaenge und Lieferscheine. Texte in data/post.json, Regeln in KONZEPT_WIRTSCHAFT.md. - Gerechnet wird nur in markt.gd. Hier wird gelesen, was dort geschieht, und jemand schreibt etwas dazu. - echo: Antwort auf ein Ereignis des Markts, so viele Tage spaeter, wie die Nachricht unterwegs ist. - alltag: eigene kleine Ereignisse in drei Schritten (vorher, dann, danach). wirkt: aendert einen Ankaufspreis, solange es dauert. - faeden: Geschichten in festen Schritten. Lieferscheine gehoeren zu Fahrten, die es wirklich gab. Jedes Papier ist ein Eintrag wie in data/papiere.json, der Teilekatalog legt es aus und zeigt es. Alles Veraenderliche liegt in Markt.stand.post und wird damit mitgespeichert.

| Funktion | Kommentar im Code |
|---|---|

### `rucksack.gd`

[Quelltext](../rucksack.gd) · 874 Zeilen · Basis `CanvasLayer`

> Der Turnbeutel als Rucksack. Regeln in KONZEPT_HANDEL.md. T  steckt ein, was man traegt oder ansieht. Ohne beides: Beutel ab- und wieder aufsetzen. C  oeffnet ihn: Der Inhalt schwebt vor der Kamera, Mausrad waehlt, Linksklick nimmt heraus. Die Welt laeuft weiter. Er bleibt ein echter Koerper: Eine Feder haelt ihn auf dem Ruecken, sein Gewicht bremst, und er bleibt an engen Stellen haengen.

| Funktion | Kommentar im Code |
|---|---|

### `seesaecke.gd`

[Quelltext](../seesaecke.gd) · 352 Zeilen · Basis `Node`

> Seesaecke: zusaetzliche Last neben dem Rucksack, hoechstens einer je Seite. Angelegt von rucksack.gd, laeuft an jedem Ort mit. N   mit einem Teil in der Pfote oder im Blick: hinein. Seesack im Blick oder in der Pfote: umwerfen. Sonst kommt heraus, was zuletzt hineinkam. Ist er leer, nimmt man ihn ab. Umschalt+N wirft den zuletzt umgeworfenen samt Inhalt ab. Es gibt keine Grenze fuers Gewicht: 12 Felder, Teile bis 0,8 m. Was drin ist, bremst (Player.beladen) und zerrt am Gurt.

| Funktion | Kommentar im Code |
|---|---|

### `speicher.gd` · Speicher

[Quelltext](../speicher.gd) · 117 Zeilen · Basis `RefCounted`

> Der Spielstand auf der Festplatte: user://spielstand.res. Gespeichert wird bei jedem Ortswechsel und beim Beenden, geladen beim Start. Er enthaelt genau das, was auch einen Ortswechsel ueberlebt. Weiter geht es deshalb am Eingang des Orts, nicht an derselben Stelle. Pruefprogramme und Laeufe ohne Fenster lesen und schreiben nichts, ausser mit  -- speicher=DATEI.  Mit  -- neu  beginnt ein neues Spiel, der alte Stand bleibt als spielstand_alt.res liegen.

| Funktion | Kommentar im Code |
|---|---|

### `spielstand.gd`

[Quelltext](../spielstand.gd) · 3 Zeilen · Basis `Resource`

> Inhalt der Speicherdatei. Als Ressource, damit Godot die Netze und Formen der Schnitte selbst mitschreibt.

### `touch.gd`

[Quelltext](../touch.gd) · 475 Zeilen · Basis `CanvasLayer`

> Steuerung mit den Fingern, als Autoload in jeder Szene. Erscheint beim ersten Tippen, verschwindet, sobald jemand klickt. Links: Daumenstick, er entsteht dort, wo man aufsetzt. Ueber den Rand hinaus gezogen: Sprint. Rechts: wischen dreht den Blick, zwei Finger verdreht rollen. Der Schneidknopf dreht beim Halten den Blick mit, so zieht ein Daumen den Schnitt. Wer den Stick loslaesst, bremst und haelt sich von selbst fest: Ohne Schwere triebe er sonst endlos weiter. Aus dem Sprint heraus losgelassen (oder nach Hoch und Runter) springt er ab und fliegt, bis wieder etwas unter den Pfoten ist. Knoepfe schicken dieselben Tasten wie eine Tastatur, das Spiel merkt keinen Unterschied. Menues bedient man durch Antippen.

**Innere Klassen:** `Knopf`

| Funktion | Kommentar im Code |
|---|---|

### `webstart.gd`

[Quelltext](../webstart.gd) · 136 Zeilen · Basis `Control`

> Startbild der Webversion (project.godot: run/main_scene.web): laedt die Modelle und beginnt dann auf der Anselm Frey. Solange kann man die Figur waehlen. Die Modelle liegen in welt1.pck und welt2.pck, gebaut von tools/web_bauen.sh.

### `wert.gd`

[Quelltext](../wert.gd) · 99 Zeilen · Basis `RefCounted`

> Was ist ein Teil wert, wer zahlt wie viel, und braucht man es selbst? Kasse, Waage und Teilekatalog rechnen alle hier, damit ueberall dieselbe Zahl steht. Regeln in KONZEPT_HANDEL.md.

| Funktion | Kommentar im Code |
|---|---|

### `zentrale.gd`

[Quelltext](../zentrale.gd) · 990 Zeilen · Basis `CanvasLayer`

> Zentralcomputer: laeuft auf dem Glas des Steuercomputers. Schiffsplan mit allen Modulen, Einstellungen mit Vorschau, Meldungen, Programme. - Verstellen laesst sich nur, wohin das Signal des Steuercomputers kommt. Alles andere bleibt sichtbar, aber gesperrt. - Die Vorschau rechnet das Bordnetz mit der neuen Einstellung einmal durch und stellt danach alles zurueck. - Bruchstellen zeigt er nicht, das ist Sache des Netzpults. Regeln und Zahlen stehen in world/stellwerk.gd. Fuer Module am Gehaeuse bleibt das kleine Einstellpult zustaendig.

| Funktion | Kommentar im Code |
|---|---|

## Welt

### `world/abbau_arm.gd`

[Quelltext](../world/abbau_arm.gd) · 297 Zeilen · Basis `ShipArm`

> Fräsarm der Abbaustation. Die Walzenmitte ist zugleich das Steuerziel und der Kamerapunkt.

**Signale:** `gefraest(ort: Vector3)`

| Funktion | Kommentar im Code |
|---|---|

### `world/abbau_aussen.gd`

[Quelltext](../world/abbau_aussen.gd) · 1217 Zeilen · Basis `Node`

> Außenanlagen und gemeinsamer Erzbestand. Zustand und Messpunkte werden über teile mit dem Leitstand geteilt.

**Signale:** `verkauft(cr: int)`

| Funktion | Kommentar im Code |
|---|---|

### `world/abbau_hand.gd`

[Quelltext](../world/abbau_hand.gd) · 870 Zeilen · Basis `Node`

> Tragbare Werkzeuge. Funktioniert auch ohne die Abbaustation. Der gemeinsame Erzbestand wird verwendet, falls er vorhanden ist.

### `world/abbau_innen.gd`

[Quelltext](../world/abbau_innen.gd) · 926 Zeilen · Basis `Node`

> Funk, Kameras, Leitstand, Sauerstoff und beide Kartenleser.

### `world/abbau_railgun.gd`

[Quelltext](../world/abbau_railgun.gd) · 1249 Zeilen · Basis `ShipArm`

> Railgun der Abbaustation. Verwendet die Steuerung und Kameraführung des vorhandenen Kranarms. Die Geschosse werden zwischen zwei Physikschritten durchgehend geprüft.

**Innere Klassen:** `Flug`

| Funktion | Kommentar im Code |
|---|---|

### `world/abbau_sprengen.gd`

[Quelltext](../world/abbau_sprengen.gd) · 876 Zeilen · Basis `Node`

> Bergbau-Minispiel am vorhandenen Bohrloch. Spielwerte für Einsatz, Wirkung und Nachschub. Ohne Bohrloch und Fels bleibt der Knoten inaktiv.

### `world/abbaubau.gd`

[Quelltext](../world/abbaubau.gd) · 1449 Zeilen · Basis `RefCounted`

> Abbaustation am Asteroiden. Alle festen Einbauten entstehen vor der Sicht- und Schnittprüfung. Die beweglichen Körper werden nach dem Aufbau einzeln angemeldet. Die Bedienung übernehmen abbau_aussen.gd und abbau_innen.gd.

| Funktion | Kommentar im Code |
|---|---|

### `world/baukasten.gd` · Baukasten

[Quelltext](../world/baukasten.gd) · 571 Zeilen · Basis `Node3D`

> Was Wrack und Schiffe gemeinsam haben: Teile setzen, Leitungen legen, Geraete und Lampen ans Netz haengen.

**Signale:** `cable_cut(where: Vector3)`, `module_loose(l: Loot)`

| Funktion | Kommentar im Code |
|---|---|

### `world/bauplan.gd` · Bauplan

[Quelltext](../world/bauplan.gd) · 196 Zeilen · Basis `RefCounted`

> Bauplan eines Schiffs mit Gerippe, gelesen aus data/schiffe. Daraus entstehen das begehbare Schiff und die Risszeichnung. Masse: x Steuerbord, y oben, s Meter vom Heck nach vorn. In der Welt zeigt der Bug nach -Z.

| Funktion | Kommentar im Code |
|---|---|

### `world/bordgeraete.gd` · Bordgeraete

[Quelltext](../world/bordgeraete.gd) · 1255 Zeilen · Basis `Node3D`

> Was die 18 Geraete aus BAUTEILE.md tun, und die Kabel, die man ihnen mit dem Kabelschiesser legt (player/kabelschiesser.gd). - Jedes dieser Geraete ist ein gewoehnliches Loot. Sobald es irgendwo festsitzt, haengt es als Netz.Geraet am Stellwerk. - Strom bekommt es nur ueber ein Kabel. Kabel tragen Strom und Signal, wie die Kabelbaeume im Schiff. - Loest oder zerschneidet man es, faellt es aus dem Netz, und seine Kabel reissen dort ab. - Selbst Angebrachtes und Verlegtes merkt sich der Ort (stand/laden, main.gd speichert es im Spielstand).

**Innere Klassen:** `Ding`, `Strecke`

| Funktion | Kommentar im Code |
|---|---|

### `world/brocken.gd` · Brocken

[Quelltext](../world/brocken.gd) · 461 Zeilen · Basis `RefCounted`

> Haengt ein Schnittstueck wirklich zusammen? Das Gitter in slicer.gd verbindet alles, was in benachbarten Zellen liegt, auch ueber Luft hinweg. Hier entscheidet die Oberflaeche selbst: Schalen (Dreiecke mit gemeinsamen Ecken) halten nur dann aneinander, wenn sie sich beruehren, durchdringen oder ineinander im Material stecken. Der Rest wird ein eigenes Stueck. Reine Rechenarbeit ohne Knoten, laeuft im Hintergrund.

| Funktion | Kommentar im Code |
|---|---|

### `world/builder.gd` · Builder

[Quelltext](../world/builder.gd) · 308 Zeilen · Basis `RefCounted`

> Raeume als Quader-Hohlraeume. Die Waende sind der Rand ihrer Vereinigung: Wo sich zwei Hohlraeume beruehren, entsteht von selbst eine Oeffnung. Jede Wand besteht aus einzelnen Platten (spaeter einzeln schneidbar).

**Innere Klassen:** `Cell`

| Funktion | Kommentar im Code |
|---|---|

### `world/cable.gd` · Cable

[Quelltext](../world/cable.gd) · 308 Zeilen · Basis `Node3D`

> Kabelbaum als Punktkette (Verlet). In regelmaessigen Abstaenden festgezurrt, dazwischen mit Durchhang. cut() trennt ihn an einem Punkt in zwei eigenstaendige Haelften, die frei baumeln.

**Signale:** `was_cut(where: Vector3)`

| Funktion | Kommentar im Code |
|---|---|

### `world/cutter.gd` · Cutter

[Quelltext](../world/cutter.gd) · 1602 Zeilen · Basis `Node`

> Fuehrt den Plasmastrahl durch die Welt. Alles ist schneidbar: Module, Ramsch, Moebel, Rohre, Waende, Huelle, Asteroiden. Pro Koerper wird die echte Strahlbahn gesammelt; ein Hintergrundauftrag prueft, ob etwas abgetrennt ist.

**Signale:** `split(title: String, broken: bool)`

**Innere Klassen:** `Solid`

| Funktion | Kommentar im Code |
|---|---|

### `world/einbau.gd` · Einbau

[Quelltext](../world/einbau.gd) · 286 Zeilen · Basis `Node`

> Module wieder einsetzen: Ein freier Platz nimmt jedes heile Modul derselben Art, egal in welcher Ausfuehrung. Haelt man eines in der Hand, leuchten die passenden Plaetze. Davor loslassen genuegt: Es rastet ein, Halterungen und Leitungen fassen wieder.

**Signale:** `eingesetzt(name_: String, l: Loot)`

**Innere Klassen:** `Platz`

| Funktion | Kommentar im Code |
|---|---|

### `world/fahrkorb.gd` · Fahrkorb

[Quelltext](../world/fahrkorb.gd) · 453 Zeilen · Basis `Node3D`

> Meridian Instrumentenmanufaktur Eine stationäre Spillwinde zieht den Arbeitskorb an der Außenschiene. Die Winde besitzt einen eigenen Strom- und Datenanschluss. Der Korb selbst ist mechanisch. Er benötigt keine Schleppleitung. Lokales Bezugssystem des Korbes: +X radial nach außen, +Y oben, +Z entlang der Schiene.

| Funktion | Kommentar im Code |
|---|---|

### `world/fangnetz.gd` · Fangnetz

[Quelltext](../world/fangnetz.gd) · 118 Zeilen · Basis `Node3D`

> Lose Fangnetze an Haendlerschiffen: ein Netzbeutel haelt lose Teile fest, faengt Hereinfliegendes ab und gibt alles frei, sobald das Netz zerschnitten ist. Billig gerechnet: kein Seil, keine Teilchen, nur ein Quader. Alle paar Takte werden die losen Teile gesammelt, im Quader gedaempft und weich nach innen gedrueckt. Der Spieler kann ein Teil herausziehen, wenn er es haelt und weit genug herauszieht.

| Funktion | Kommentar im Code |
|---|---|

### `world/feuer.gd` · Feuer

[Quelltext](../world/feuer.gd) · 351 Zeilen · Basis `Node3D`

> Feuer in Mikroschwerkraft. Regeln: - Treibstoff ist eine Fluessigkeit wie das Wasser (Wasser.sprit): Teilchen mit Masse, Zusammenhalt, Wandhaftung. Je Teilchen ein Tropfen mit Luft und Glut. Nahe Flammen zeichnen sich als eine. - Heisse Luft steigt nicht auf. Eine Flamme ist deshalb eine ruhige blaue Kugel und erstickt nach einigen Sekunden an ihrem Abgas. - Luftzug fuehrt frische Luft zu: Im Leckstrahl, im Sog oder in Bewegung brennt sie gross und gelb und so lange, wie Treibstoff da ist. - Im Feld einer Schwerkraftplatte steigt heisse Luft auf, dort brennt es wie auf einem Planeten. - Draussen im Vakuum geht jede Flamme aus, und Treibstoff verdampft. - Feuer springt auf Tropfen, Lecks und undichte Tanks ueber und brennt Kabel durch.

**Innere Klassen:** `Tropfen`

| Funktion | Kommentar im Code |
|---|---|

### `world/flare.gd` · Flare

[Quelltext](../world/flare.gd) · 126 Zeilen · Basis `Node3D`

> Magnesiumfackel: brennt auch im Vakuum rund 45 Sekunden, treibt mit Stroemung und Sog und entzuendet austretenden Treibstoff. Haengt an einem geworfenen Loot-Koerper. Hoechstens drei gleichzeitig, die aelteste erlischt.

| Funktion | Kommentar im Code |
|---|---|

### `world/forces.gd` · Forces

[Quelltext](../world/forces.gd) · 58 Zeilen · Basis `Node3D`

> Kraftfeld im Raum: defekte Schwerkraftplatte, Sog, Leckstroemung oder Turbulenz. Alle Felder tragen sich in eine Liste ein; Spieler, Ramsch und Kabel fragen accel_at() ab.

**Aufzählungen:** `Kind { GRAVITY, RADIAL, JET, TURBULENCE }`

| Funktion | Kommentar im Code |
|---|---|

### `world/frachtbund.gd` · Frachtbund

[Quelltext](../world/frachtbund.gd) · 97 Zeilen · Basis `Node`

> Verzurrte Fracht: Unterlage, Pakete, Netze und Gurte als eigene Teile, Aufbau in BUENDEL der Dateien unter PLAENE Alles starr an der Unterlage. Netz oder Gurt zerschnitten: frei wird, was kein heiles Netz und kein heiler Gurt mehr haelt Nicht im Spielstand: nach dem Laden liegen die Teile lose

**Innere Klassen:** `Teil`

| Funktion | Kommentar im Code |
|---|---|

### `world/fx.gd` · Fx

[Quelltext](../world/fx.gd) · 109 Zeilen · Basis `Node3D`

> Funken und Staubwoelkchen aus einem kleinen Vorrat.

| Funktion | Kommentar im Code |
|---|---|

### `world/gurtband.gd` · Gurtband

[Quelltext](../world/gurtband.gd) · 222 Zeilen · Basis `Cable`

> Freies Gurtstueck zwischen zwei Koerpern: flaches Band, bewegt und durchtrennt wie ein Kabel Enden folgen ihren Koerpern. Straff: zieht beide zueinander (zug)

**Innere Klassen:** `Ende`

| Funktion | Kommentar im Code |
|---|---|

### `world/haendlerbau.gd`

[Quelltext](../world/haendlerbau.gd) · 767 Zeilen · Basis `RefCounted`

> Gemeinsame Montagehilfen der beiden Haendler. Keine Aenderungen am Verhalten der Werft.

| Funktion | Kommentar im Code |
|---|---|

### `world/hideout.gd` · Hideout

[Quelltext](../world/hideout.gd) · 341 Zeilen · Basis `RefCounted`

> Der Unterschlupf: Werkstatt in einem Asteroiden, aussen am Fels der Crewtrakt aus Containern mit Dock. Grundriss des Trakts nach der Skizze des Autors: Flur in der Mitte, Kabinen auf einer Seite, Kueche und Funkraum gegenueber.

| Funktion | Kommentar im Code |
|---|---|

### `world/jenseits.gd` · Jenseits

[Quelltext](../world/jenseits.gd) · 381 Zeilen · Basis `Node`

> Macht aus einem vorhandenen Schiff eines, das von jenseits zurueckkam: Ort NAME_jenseits baut den Plan NAME und richtet danach an, was in data/schiffe/NAME_jenseits.json steht (entworfen von Codex, Modelle in models/jenseits_*.gd). - Belag und Risse liegen im Material aller Teile (kit/surface.gdshader, Weltwerte jenseits_*). Sie gelten nur hier. - Lampen spielen je Raum ein Muster, an Schadstellen springen Funken, manche Zuleitung ist durchtrennt und laesst sich flicken. - Rechner haengen am Verteiler ihres Raums. Sie zeigen Text und tun bei B gewissenhaft das Falsche. Drei Aufrufe aus werft.gd: moebel() vor sight und cutter, nachher() nach dem Bordnetz.

| Funktion | Kommentar im Code |
|---|---|

### `world/klappwerk.gd`

[Quelltext](../world/klappwerk.gd) · 196 Zeilen · Basis `Node`

> Klappen mit Scharnier und Antrieb: Luke, Laderampe. Strom noetig, Schalter ueber Stellwerk werk.klappe(id, titel, koerper, scharnier, achse, grad, start_offen, sekunden) werk.stempel(id, lager, ansatz, rohr, stange)      Ansatz in Schiffskoordinaten, Klappe geschlossen

**Innere Klassen:** `Klappe`

| Funktion | Kommentar im Code |
|---|---|

### `world/kleber.gd` · Kleber

[Quelltext](../world/kleber.gd) · 250 Zeilen · Basis `Node`

> Gehaltenes klebrig machen: K. Haftet am naechsten Ding, das es beruehrt, auch geworfen Fester Grund: eingefroren. Beweglicher Grund: starres Gelenk, Gewicht haengt mit dran Loesen: K darauf, Klebstelle durchschneiden, abreissen

**Innere Klassen:** `Stelle`

| Funktion | Kommentar im Code |
|---|---|

### `world/leck.gd` · Leck

[Quelltext](../world/leck.gd) · 113 Zeilen · Basis `Node3D`

> Offene Leitung: der Strahl schiebt alles Lose weg. Treibstoff entzuendet sich an Schneidstrahl, Fackel und Flammen, und was nicht gleich verbrennt, schwebt als Tropfen davon (Feuer).

| Funktion | Kommentar im Code |
|---|---|

### `world/level.gd` · Level

[Quelltext](../world/level.gd) · 1258 Zeilen · Basis `Baukasten`

> Wrack der "Anselm Frey": Hangar, Gaenge, Lager, Crewdeck, Reaktorraum und zwei Wartungsschaechte in sechs Sektionen mit eigenem Gerippe, dazu der aufgerissene Bug und das Truemmerfeld. Der Bauplan steht in data/schiffe/wrack.json (tools/plan_wrack.py).

| Funktion | Kommentar im Code |
|---|---|

### `world/loot.gd` · Loot

[Quelltext](../world/loot.gd) · 271 Zeilen · Basis `RigidBody3D`

> Alles, was man greifen kann: Ramsch und Schiffsmodule. Module haengen an Halterungen, bis alle durchtrennt sind.

**Signale:** `came_loose(l: Loot)`

| Funktion | Kommentar im Code |
|---|---|

### `world/nachruestung.gd` · Nachruestung

[Quelltext](../world/nachruestung.gd) · 221 Zeilen · Basis `RefCounted`

> Bringt Einstellungen, Vorraete, Waerme und Ausfuehrungen (world/stellwerk.gd) auf Schiffe mit aelterem Bauplan. Welche Ausfuehrung wo steht, sagt data/schiffe/ausstattung.json: Schiff -> Geraet oder "Modell\|Raum" -> Linie. Drei Aufrufe: vorher() nach dem Laden des Plans, moebel() vor cutter.setup(), nachher() nach _netz().

| Funktion | Kommentar im Code |
|---|---|

### `world/netz.gd` · Netz

[Quelltext](../world/netz.gd) · 285 Zeilen · Basis `Node`

> Versorgungsnetz eines Schiffs: Strom, Treibstoff, Wasser und Luft, Daten. Regeln: - Eine Leitung besteht aus einzelnen Rohrstuecken. Fehlt eines oder ist es zerschnitten, fliesst dort nichts mehr. - Ein Geraet laeuft, wenn es heil, eingeschaltet und an alles angeschlossen ist, was es braucht. - Ein Pult steuert nur, was es ueber Strom und Datenleitung erreicht. - Lampen haengen in Reihe hinter dem Verteiler ihres Raums. Ein Schnitt durchs Kabel macht alles dahinter dunkel. - Aus offenen Treibstoff- und Wasserleitungen stroemt es, bis das Ventil zu oder die Quelle weg ist. Treibstoff brennt. - Steckbare Module (Batteriekern, Navigationscomputer) wirken, sobald sie im Fach sitzen.

**Signale:** `gemeldet(text: String)`

**Innere Klassen:** `Strang`, `Geraet`

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_alteisenmann.gd`

[Quelltext](../world/neu_alteisenmann.gd) · 1869 Zeilen · Basis `"res://world/haendlerbau.gd"`

> ALTEISENMANN Offener Schrottsammler mit zwei versetzten Magnetportalen. Zwei tiefe Längskufen tragen ein auswechselbares Arbeitsdeck. Seitlich ausgestellte Stahlwangen schützen die Schrottmulden. Unmöblierte Ausführung mit vollständiger Raumaufteilung, Innenverkleidung, Beleuchtung und betrieblicher Technik. Maße in Metern, Bug -Z, Oberseite +Y.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_basalt.gd`

[Quelltext](../world/neu_basalt.gd) · 394 Zeilen · Basis `RefCounted`

> BASALT 07 · Marszubringer für kurze Strecken zwischen Förderplatz und Umschlaghof. Meter, Y hoch, Bug -Z. Die Rampe steht in Ladeposition.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_containergreifer_a.gd`

[Quelltext](../world/neu_containergreifer_a.gd) · 430 Zeilen · Basis `RefCounted`

> KLEMENS 24 Frontgreifer mit zwei offenen Lastarmen und breitem Maschinenheck. Bug nach -Z. Die Greifbacken stehen in Aufnahmestellung. Maß des vorgesehenen Containers 3,00 x 2,50 x 6,00 m.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_containergreifer_b.gd`

[Quelltext](../world/neu_containergreifer_b.gd) · 419 Zeilen · Basis `RefCounted`

> PORTAL 08 Hochliegender Containerträger mit zwei quer stehenden Hubportalen. Die Ladung wird von oben aufgenommen und unter dem Schiff getragen. Bug nach -Z.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_containergreifer_c.gd`

[Quelltext](../world/neu_containergreifer_c.gd) · 441 Zeilen · Basis `RefCounted`

> KAI 6 Asymmetrischer Seitenlader mit durchgehendem Backbordrumpf. Zwei auskragende Traversen fassen die Stirnseiten der Ladung. Die Steuerbordseite bleibt für die seitliche Aufnahme offen. Bug nach -Z.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_frachtschraege.gd`

[Quelltext](../world/neu_frachtschraege.gd) · 63 Zeilen · Basis `RefCounted`

> Testraum: Frachtraum mit schraeger Wand, daran Seesaecke am durchlaufenden Gurt (Sackkette.feld) Innen 5.6 m lang (z), Boden y = 0, Wand bei x &lt; 0 um NEIGUNG nach aussen gelehnt

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_kolonialwaren.gd`

[Quelltext](../world/neu_kolonialwaren.gd) · 837 Zeilen · Basis `"res://world/haendlerbau.gd"`

> KOLONIALWAREN Ein fliegender Marktwagen mit gewoelbtem Streifendach, breiter Verkaufsseite und separatem Kundeneinstieg. Die Verkaufsklappe wird geoeffnet gebaut. Umschalt+K bewegt sie in unmittelbarer Naehe der Theke.

**Innere Klassen:** `Verkaufsklappe`

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_landser.gd`

[Quelltext](../world/neu_landser.gd) · 760 Zeilen · Basis `RefCounted`

> Landser, Entwurf A: kleiner gepanzerter Transporter. Spanten, Laengstraeger, 72 genietete Platten, Glaskanzel Einstieg: Dachluke. Heck: Laderampe zwischen den Triebwerken (world/klappwerk.gd). Rumpfform: models/ls_landser.gd

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_nachtschwalbe.gd`

[Quelltext](../world/neu_nachtschwalbe.gd) · 1417 Zeilen · Basis `RefCounted`

> Nachtschwalbe Ziviler Flugfluegel mit zwei Suiten und einem durchgehenden Mittelgang. Alle Masse in Metern. Bug -Z, Steuerbord +X, oben +Y.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_nahtfalter.gd`

[Quelltext](../world/neu_nahtfalter.gd) · 1725 Zeilen · Basis `RefCounted`

> SENDA ORBITALTECHNIK NAHTFALTER 03 Kompakter Reparaturfalter mit zwei beweglichen Werkzeugfluegeln. Der Ursprung liegt in der Maschinenebene. Y = 0 ist die fertige Oberflaeche des Arbeitsdecks.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_packesel.gd`

[Quelltext](../world/neu_packesel.gd) · 1916 Zeilen · Basis `RefCounted`

> PACK ESEL II Kuestenschlepper im Asteroidenguertel. Vorverlegte, geneigte Fahrerkabine. Offene Ladeplattform mit drei unabhaengigen Spanngurten. Die vier Landebeine greifen an den seitlichen Laengstraegern an.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_rumpfsegment.gd`

[Quelltext](../world/neu_rumpfsegment.gd) · 236 Zeilen · Basis `RefCounted`

> Herausgerissenes Rumpfsegment auf Boecken: Spanten, Laengstraeger, genietete Schuppenplatten Jede Platte ein Teil, jede Niete eine Halterung. Niete ohne Grund loest sich: world/nietwerk.gd

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_schraegraum.gd`

[Quelltext](../world/neu_schraegraum.gd) · 65 Zeilen · Basis `RefCounted`

> Testraum: Moebel in beliebiger Schraeglage, an Boden, Waenden und Decke verschraubt (Neubau.moebel) Innen 8 x 3.6 x 7 m, Boden y = 0

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_sonnenuhr.gd`

[Quelltext](../world/neu_sonnenuhr.gd) · 2338 Zeilen · Basis `RefCounted`

> MERIDIAN INSTRUMENTENMANUFAKTUR SONNENUHR · Messbühne M 36 Optische Werkstatt für die Vermessung geborgener Maschinen. Die Optiken sitzen auf abgestuften Instrumentensockeln. Radiale Rippen und eingelassene Kassetten gliedern den Messkreis. Die Bogenfüße besitzen eigene, verschraubte Widerlager. Die Maschinen hängen an profilierten Tragjochen. Null Grad ist der Bug. Die Teilung läuft in Zehnerschritten über Steuerbord nach achtern und über Backbord zurück.

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_wasserhalle.gd`

[Quelltext](../world/neu_wasserhalle.gd) · 77 Zeilen · Basis `RefCounted`

> Wasserhalle: schlichter Pruefraum, sehr viel Wasser, zwei Schwallwaende. Wasser und Schwung: world/wasserschwung.gd Innen 14 x 6 x 6 m, Boden y = 0. Start der Figur mittig

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_wasserkammer.gd`

[Quelltext](../world/neu_wasserkammer.gd) · 996 Zeilen · Basis `RefCounted`

> HYDROTECHNISCHE PRÜFKAMMER W 03 Lichte Maße 9 × 5 × 7 m Boden Y = 0 Prüffeld -Z · Ausstieg +Z · Rohrwand -X

| Funktion | Kommentar im Code |
|---|---|

### `world/neu_yacht.gd`

[Quelltext](../world/neu_yacht.gd) · 3593 Zeilen · Basis `RefCounted`

> AURELIA Zivile Langstreckenyacht mit zwei Schlafsuiten. Doppelsteuerstand mit tiefen Instrumententrägern, Seitenkonsolen, Mittelpedestal, mechanischen Steuerorganen und verglastem Bug. Bezugshöhe Y = 0 ist die fertige Fußbodenoberfläche. Bug nach -Z, Steuerbord nach +X.

| Funktion | Kommentar im Code |
|---|---|

### `world/neubau.gd` · Neubau

[Quelltext](../world/neubau.gd) · 4891 Zeilen · Basis `Werft`

> Gemeinsame Werft fuer offene und geschlossene Arbeitsschiffe. Bezugssystem: +Y oben, -Z Bug, +X Steuerbord. Raummasse: immer lichtes Innenmass.

**Innere Klassen:** `Baustil`, `NbTeil`, `NbKontakt`, `NbRing`, `Freiraum`, `NbKabel`, `NbWeg`

| Funktion | Kommentar im Code |
|---|---|

### `world/neubautragwerk.gd` · NeubauTragwerk

[Quelltext](../world/neubautragwerk.gd) · 46 Zeilen · Basis `Tragwerk`

> Freies Schiff ohne Ankerteil: der groesste zusammenhaengende Rest bleibt stehen, alles davon Getrennte loest sich. Kein Teil allein haelt das ganze Schiff.

### `world/nietwerk.gd`

[Quelltext](../world/nietwerk.gd) · 42 Zeilen · Basis `Node`

> Nieten halten nur, solange hinter ihnen Geruest ist. Reihum geprueft, 24 je Takt

### `world/pace.gd` · Pace

[Quelltext](../world/pace.gd) · 25 Zeilen · Basis `RefCounted`

> Teilt lange Rechnungen in Haeppchen: nach ein paar Millisekunden geht es im naechsten Bild weiter. Noetig im Browser ohne Hintergrund-Threads. Auf dem Desktop rechnet der Schneider ohne Pace im Hintergrund.

| Funktion | Kommentar im Code |
|---|---|

### `world/presse.gd`

[Quelltext](../world/presse.gd) · 189 Zeilen · Basis `RefCounted`

> Klappe mit begrenzter Kraft: Loses schieben, Schwaches zusammendruecken, an Hartem stehen bleiben. Taktgeber: world/klappwerk.gd Festigkeit aus Masse und Dichte. Je platter, desto fester, deshalb bleibt immer ein Paket uebrig

| Funktion | Kommentar im Code |
|---|---|

### `world/pruefschiff.gd` · Pruefschiff

[Quelltext](../world/pruefschiff.gd) · 1205 Zeilen · Basis `Werft`

> Baut vorhandene Schiffe anhand der Schiffsdaten. Die Schiffsdaten stehen in data/schiffe, die Modularten in data/module.json. - Kabelbaeume fuehren Strom und Daten zugleich: ein Schnitt trennt beides. - Rohre bestehen aus gebogenen Stuecken mit Muffen und haengen an Schellen. - Module haengen an Halterungen. Fehlt, woran eine Halterung sitzt, haelt sie nicht mehr. - Wird ein Modul ausgebaut, bleibt am offenen Rohr ein Leck. - Einstellungen und ihre Folgen rechnet das Stellwerk (world/stellwerk.gd), hier steht nur, wie sie aussehen.

| Funktion | Kommentar im Code |
|---|---|

### `world/pruefstand.gd`

[Quelltext](../world/pruefstand.gd) · 122 Zeilen · Basis `Node3D`

> Schneidpruefstand an der Rueckwand des Hangars im Wrack: sechs Stationen, jede fuer eine Art zu schneiden, von rechts nach links (Blick zur Rueckwand, +Z: rechts ist -X). Hinter der dritten steht die Sprengkiste, ohne sie fehlen Ladungen, Minen und Blasterzellen fuer den Rest. Nichts ist verboten: Wer eine Station anders loest, bekommt eine gelbe statt einer gruenen Lampe. Der Stand steht bei jedem Besuch wieder heil da, seine Teile sind nichts wert. sprengzeug.gd legt ihn an.

| Funktion | Kommentar im Code |
|---|---|

### `world/raetselbau.gd`

[Quelltext](../world/raetselbau.gd) · 1002 Zeilen · Basis `RefCounted`

> Zusätzliche Einbauten des Rätselschiffs. vorher() baut die Körper und Leitungen. nachher() verbindet sie mit dem fertigen Stellwerk.

| Funktion | Kommentar im Code |
|---|---|

### `world/rumpf.gd` · Rumpf

[Quelltext](../world/rumpf.gd) · 578 Zeilen · Basis `RefCounted`

> Gerippe und Huelle einer Sektion: Spanten, Traeger, Halterungen fuer die Raeume und verschraubte Huellenfelder. Ein Schiff aus der Werft hat einen Rumpf. Das Wrack besteht aus mehreren, die auch quer oder senkrecht stehen koennen (lage).

| Funktion | Kommentar im Code |
|---|---|

### `world/sackkette.gd` · Sackkette

[Quelltext](../world/sackkette.gd) · 297 Zeilen · Basis `Node`

> Feste Seesaecke an der Wand: Klett am Ruecken, ein Gurt laeuft um jeden Sack bis zu Wand- und Bodenanker Aufbau: KETTE und GURTE in models/ut_seesaecke.gd. Wand z = 0, Boden y = 0 Klett gibt nach und reisst ab KLETT_WEG. Gurtstuecke einzeln trennbar. Nicht im Spielstand

**Innere Klassen:** `Teil`

| Funktion | Kommentar im Code |
|---|---|

### `world/scanner.gd` · Scanner

[Quelltext](../world/scanner.gd) · 201 Zeilen · Basis `Node3D`

> "Beam Emittance": gruene Punktwolke dessen, was hinter der Wand liegt. Eng gebuendelt schaut der Strahl tief und scharf, weit aufgefaechert zeigt er viel, aber flach und verrauscht. Dichtes leuchtet heller. Nahe am laufenden Reaktor ueberstrahlt das Bild.

**Aufzählungen:** `{ OFF, TIGHT, WIDE }`

| Funktion | Kommentar im Code |
|---|---|

### `world/schichtzettel.gd` · Schichtzettel

[Quelltext](../world/schichtzettel.gd) · 134 Zeilen · Basis `CanvasLayer`

> Aufgabenzettel fuer einen Ort: zeigt oben rechts den naechsten Schritt, zaehlt mit und zahlt am Ende einmal eine Praemie. Die Reihenfolge ist nur ein Vorschlag, jeder Schritt zaehlt, sobald er erfuellt ist. Was geschafft ist, bleibt es. var z := Schichtzettel.neu(level, "abbau", "Schicht auf der Abbaustation", 120) z.schritt("Bohrlafette einschalten", func() -> bool: return ..., func() -> String: return "12 von 60 kg") z.schritt("...", func() -> bool: ..., Callable(), 150)      Praemie schon nach diesem Schritt Abgeschlossene Zettel stehen in Ausruestung.hat ("et_NAME") und reisen im Spielstand mit.

**Innere Klassen:** `Schritt`

| Funktion | Kommentar im Code |
|---|---|

### `world/schlauchpumpe.gd` · Schlauchpumpe

[Quelltext](../world/schlauchpumpe.gd) · 287 Zeilen · Basis `Node3D`

> Feste Saugpumpe mit Schlauch: nur das Ende laesst sich greifen. Hebel am Griff steuert die Pumpe ueber ein Datenkabel B saugen, Umschalt und B spruehen, H wechselt zwischen Wasser und Treibstoff Datenkabel durchtrennt: Hebel ohne Wirkung. Schlauch durchtrennt: das Ende ist wieder eine gewoehnliche Saugduese (world/wasserwerk.gd)

| Funktion | Kommentar im Code |
|---|---|

### `world/schnittstand.gd` · Schnittstand

[Quelltext](../world/schnittstand.gd) · 388 Zeilen · Basis `RefCounted`

> Was am Ort zerschnitten ist, ueberlebt den Ortswechsel. Jeder Ort baut sich immer gleich auf; hier steht nur, was danach anders ist: Loecher und Schlitze in Waenden, feste Teile, Kabel, Halterungen, geflickte Leitungen und lose Stuecke. Ablauf: anfang() gleich nach dem Aufbau, laden() mit dem Stand vom letzten Besuch, merken() beim Verlassen. Netze und Formen werden nicht kopiert, der Stand haelt sie nur fest. speicher.gd schreibt ihn auf die Festplatte. Angefangene Schnitte an festen Teilen und Beute gehen verloren, solange nichts abgetrennt ist. Schlitze in Waenden bleiben.

| Funktion | Kommentar im Code |
|---|---|

### `world/seam.gd` · Seam

[Quelltext](../world/seam.gd) · 79 Zeilen · Basis `MultiMeshInstance3D`

> Gluehende Schnittspur auf der Oberflaeche: ein Ringpuffer kurzer Streifen, die abkuehlen und verblassen.

| Funktion | Kommentar im Code |
|---|---|

### `world/ship.gd` · Ship

[Quelltext](../world/ship.gd) · 298 Zeilen · Basis `Node3D`

> Begehbares, frei fliegendes Schiff. In Fahrt folgt es seiner Bahn und ist innen verstaut. Kommt der Marder nahe, haelt der Autopilot an: Dann steht das Schiff fest im Raum, alles ist begehbar und schneidbar wie im Wrack, und nichts wackelt. Beschaedigte Schiffe fliegen nicht mehr weiter.

| Funktion | Kommentar im Code |
|---|---|

### `world/ship_arm.gd` · ShipArm

[Quelltext](../world/ship_arm.gd) · 212 Zeilen · Basis `Node3D`

> Greifarm auf dem Schiffsdach: Drehkranz, Ober- und Unterarm, Hand mit zwei Fingern. Gesteuert wird die Klaue, die Gelenke folgen.

| Funktion | Kommentar im Code |
|---|---|

### `world/ship_fit.gd` · ShipFit

[Quelltext](../world/ship_fit.gd) · 151 Zeilen · Basis `RefCounted`

> Einrichtung der Schiffe. Rueckseiten der Moebel liegen bei +Z, alle Orte in Schiffsmassen.

| Funktion | Kommentar im Code |
|---|---|

### `world/ship_plans.gd` · ShipPlans

[Quelltext](../world/ship_plans.gd) · 65 Zeilen · Basis `RefCounted`

> Bauplaene der begehbaren Schiffe. Aussen bleiben die Modelle nach den Skizzen des Autors, innen werden Raeume ausgehoehlt. Alles in Metern, bezogen auf den Schiffsmittelpunkt, Bug nach -Z. teile: [Name, Funktionen des Modells]; raeume: [Name, von, bis, Stil]; frei: nur ausgehoehlt (Scheiben, Luken)

| Funktion | Kommentar im Code |
|---|---|

### `world/sight.gd` · Sight

[Quelltext](../world/sight.gd) · 278 Zeilen · Basis `Node`

> Zeichnet nur, was vom aktuellen Raum aus sichtbar sein kann. Raeume sind ueber ihre Oeffnungen verbunden. Fuer den Blick nach draussen zaehlt nicht der Raum, sondern die Sichtlinie: von der Kamera durch Tueren, Fenster und Schnittloecher.

| Funktion | Kommentar im Code |
|---|---|

### `world/slicer.gd` · Slicer

[Quelltext](../world/slicer.gd) · 2284 Zeilen · Basis `RefCounted`

> Trennt beliebige Dreiecksnetze entlang der Strahlbahn. Reine Rechenarbeit ohne Knoten, laeuft im Hintergrund. Keil (Wedge) = ebenes Stueck der Strahlbahn: {n, d, q: [4 Eckpunkte]}. Kurven bestehen aus mehreren Keilen. Netz = {v, n, c, uv, uv2} als Dreiecksliste (drei Eintraege pro Dreieck). Zusammenhang: ein feines Gitter aus Oberflaechenzellen. Der Strahl kappt Verbindungen; was keine mehr hat, ist ab.

| Funktion | Kommentar im Code |
|---|---|

### `world/spinne.gd` · Spinne

[Quelltext](../world/spinne.gd) · 631 Zeilen · Basis `RigidBody3D`

> Huellenkrabbler, Modell models/ut_spinne.gd Laufen: acht Beine mit eigenem Halt, zwei Vierergruppen im Wechsel Halt ab drei Beinen, sonst freier Flug Krallen: Risse im Stahl, mehrfach an derselben Stelle ein Loch Reiten: E auf- und absteigen, W A S D, Umschalt, Leertaste Sprung, R Spinne schlaff

**Innere Klassen:** `Bein`

| Funktion | Kommentar im Code |
|---|---|

### `world/stasefeld.gd`

[Quelltext](../world/stasefeld.gd) · 106 Zeilen · Basis `Node`

> Stasefeld der Abbaustation (KONZEPT_UTILITY.md): Der Rahmen ut_stasebox hält in seiner Mitte einen Würfel von 1,1 m still. Was darin liegt oder treibt, kommt zur Ruhe, auch Bruchstücke, die dort beim Schneiden entstehen: Sie bleiben, wo sie sind. Greifen geht weiter, wer ein Stück herausnimmt, hat es wieder frei. Stufen: aus, träge (höchstens 6 cm/s), voll (steht). Kommt vom Bauskript wie abbau_innen.gd: level, teile, werk.

### `world/steckfach.gd` · Steckfach

[Quelltext](../world/steckfach.gd) · 84 Zeilen · Basis `Node3D`

> Fach fuer ein steckbares Modul. Ein passendes, heiles Teil rastet ein: davor loslassen, hinhalten oder B. Zwei Klemmen halten es. Durchtrennt oder abgerissen ist es wieder lose, und das Geraet dahinter faellt aus.

| Funktion | Kommentar im Code |
|---|---|

### `world/stellwerk.gd` · Stellwerk

[Quelltext](../world/stellwerk.gd) · 754 Zeilen · Basis `Netz`

> Bordnetz mit Einstellungen, Regeln in KONZEPT_MODULE.md. Welche Stufen es gibt, steht im Steckbrief (tools/steckbriefe.py). - Strom: Jede Quelle liefert so viele kW, wie sie kann. Reicht es nicht, faellt aus, was den hoechsten Rang hat. - Druck: Tanks geben 3 bar, die Pumpe hebt ihn an, der Druckregler begrenzt ihn. Triebwerke brauchen rund 4 bar. - Waerme: Reaktor und Triebwerke werden heiss, wenn Leistung und Kuehlung nicht zusammenpassen, und schalten ab. - Vorrat: Tanks und Akkubank werden leer. Lecks kosten Vorrat, und damit Gewicht und Wert des Tanks. Was wann ausfaellt, steht hier. Wie es aussieht, macht das Schiff ueber `gestellt`.

**Signale:** `gestellt(g: Netz.Geraet)`

**Innere Klassen:** `Stellung`

| Funktion | Kommentar im Code |
|---|---|

### `world/stichflamme.gd` · Stichflamme

[Quelltext](../world/stichflamme.gd) · 345 Zeilen · Basis `Node3D`

> Brennender Strahl aus einer Leitung oder einem Tank. Trifft er auf eine Flaeche, laeuft das Feuer dort flach auseinander: Ohne Schwere folgt es dem Schwung des Strahls, nicht der heissen Luft. Es heizt, was es trifft, und hinterlaesst Russ. Endet die Quelle, faellt die Flamme in sich zusammen.

| Funktion | Kommentar im Code |
|---|---|

### `world/stoffe.gd`

[Quelltext](../world/stoffe.gd) · 48 Zeilen · Basis `Node`

> Erde (ut_erd...): zerbroeselt nach dem Schnitt zu Staub Wasser: world/wasserwerk.gd, hier nur angelegt

### `world/strahl.gd` · Strahl

[Quelltext](../world/strahl.gd) · 164 Zeilen · Basis `MeshInstance3D`

> Triebwerksstrahl. Die Strahlachse ist -Z. Man setzt nur `ziel` (0 aus, 1 voller Schub); Zuenden, Aussetzen und Abschalten ergeben sich daraus. `druck` ist der Umgebungsdruck (0 Vakuum, 1 dichte Luft), solange er nicht an diesem Strahl selbst gesetzt wird.

**Aufzählungen:** `Art { HAUPT, STEUER, MARDER, MARDER_KLEIN }`

| Funktion | Kommentar im Code |
|---|---|

### `world/strahlform.gd` · Strahlform

[Quelltext](../world/strahlform.gd) · 136 Zeilen · Basis `RefCounted`

> Was trifft der Schneidstrahl? Immer das sichtbare Modell. Fuer Stoesse und Pfoten haben lose Teile und Module eine einfache Huelle, die oft weit vor dem Netz liegt. Deshalb bekommt jedes Teil in Reichweite einen unsichtbaren Zwilling mit genau seinem Netz, auf einer eigenen Ebene, die nur dieser Strahl sieht. Er entsteht erst, wenn das Teil gebraucht wird, und faehrt mit ihm mit. Teile, bei denen das nicht genau geht, stehen in KOLLISION.md.

| Funktion | Kommentar im Code |
|---|---|

### `world/tragwerk.gd` · Tragwerk

[Quelltext](../world/tragwerk.gd) · 114 Zeilen · Basis `RefCounted`

> Was woran haengt. Jedes Teil des Gerippes ist an Punkten mit anderen Teilen oder mit einem Raum verbunden. Regel: Was keinen Weg mehr zu einem Raum hat, loest sich. Ein Schnitt nimmt nur die Verbindungen mit, die am abgetrennten Stueck sitzen.

| Funktion | Kommentar im Code |
|---|---|

### `world/tueren.gd`

[Quelltext](../world/tueren.gd) · 73 Zeilen · Basis `Node`

> Elektrische Schiebetueren (lx_schiebetuer, lx_st_schiebetuer, alles mit "schiebetuer" im Namen): gleiten zur Seite, wenn der Spieler naeht, und schliessen wieder. Laeuft in jedem Level (Level.handgeraete). Im Plan sind sie feste Koerper (StaticBody3D, Meta "was"): offen hat die Tuer keine Kollision. Der Strom wird noch nicht geprueft.

### `world/wall.gd` · Wall

[Quelltext](../world/wall.gd) · 633 Zeilen · Basis `RefCounted`

> Eine schneidbare Wand. Schlitze sind 2D-Flaechen auf der Wand; schliesst sich einer zum Ring, faellt der Kern heraus. Damit ist jede Kurve in jedem Winkel moeglich, auch quer ueber Platten, Spanten und Tuerrahmen.

| Funktion | Kommentar im Code |
|---|---|

### `world/wasser.gd` · Wasser

[Quelltext](../world/wasser.gd) · 760 Zeilen · Basis `Node3D`

> Freies Wasser: Teilchen mit Volumen, Masse, Impuls Ablauf: Kraefte -> Thread (Druck, Zusammenhalt, Pfoten) -> Wandkontakt -> Uebernahme Takt 30 Hz, Wandkontakt auf zwei Physikschritte verteilt Mengenregel: Liter nur verschieben, nie loeschen Zwei Fluessigkeiten je Ort, unvermischt: bei() Wasser, sprit() Treibstoff (Flammen: world/feuer.gd)

| Funktion | Kommentar im Code |
|---|---|

### `world/wasserbild.gd`

[Quelltext](../world/wasserbild.gd) · 189 Zeilen · Basis `Node3D`

> Wasseroberflaeche: Teilchen als weiche Flecken in ein kleines Nebenbild, daraus eine glatte Haut Nebenbild: R Dichte, G Tiefe x Dichte, B Frost x Dichte Einfacher Renderer (Web): Kugeln mit gemeinsamer Normale, kit/wasser_kugel.gdshader

| Funktion | Kommentar im Code |
|---|---|

### `world/wasserschwung.gd`

[Quelltext](../world/wasserschwung.gd) · 60 Zeilen · Basis `Node`

> Wasserhalle: Fuellung und Schwung. Schalter an der Wand (B): ruht -> schaukelt laengs -> schwer nach unten

| Funktion | Kommentar im Code |
|---|---|

### `world/wasserwerk.gd`

[Quelltext](../world/wasserwerk.gd) · 1190 Zeilen · Basis `Node`

> Behaelter, Saugduese, Rohre und Wirkungen des Wassers. Freies Wasser: world/wasser.gd Tank: Fuellstand und Schwappmasse, Impuls nur zwischen Wasser und Tank getauscht Angelegt von world/stoffe.gd, je Ort einmal

**Innere Klassen:** `Tank`

| Funktion | Kommentar im Code |
|---|---|

### `world/werft.gd` · Werft

[Quelltext](../world/werft.gd) · 320 Zeilen · Basis `Level`

> Ein Schiff mit Gerippe, gebaut aus einem Bauplan: Huellenfelder auf Spanten, Raeume an Halterungen, dazwischen Leitungen. Der Zwischenraum heisst "zw" und ist ein eigener Raum.

### `world/werft_anzeige.gd`

[Quelltext](../world/werft_anzeige.gd) · 741 Zeilen · Basis `Node`

> Monitorwand, Skalenwand und Pegelturm. Sämtliche Anzeigen lesen den Zustand des vorhandenen Stellwerks. Die Bildschirmflächen tragen keine eigene Kollision.

**Innere Klassen:** `Seite`

### `world/werft_arm.gd`

[Quelltext](../world/werft_arm.gd) · 552 Zeilen · Basis `ShipArm`

> Werftgreifarm mit verstellbarem Ausschub und Wechselköpfen. Die Übernahme am Pult und die Kameraführung übernimmt main.gd. Die Last folgt der Hand über ShipArm._carry().

| Funktion | Kommentar im Code |
|---|---|

### `world/werft_lampen.gd`

[Quelltext](../world/werft_lampen.gd) · 430 Zeilen · Basis `Node`

> Ortsunabhängige Arbeitslampen. Benötigt ausschließlich level. Die Lichtquellen hängen unmittelbar an den beweglichen Loot-Körpern.

### `world/werft_rahmen.gd`

[Quelltext](../world/werft_rahmen.gd) · 378 Zeilen · Basis `Node`

> Mechanische Containerverriegelungen auf dem Dach. Die vier Halterungen sind unabhängig voneinander schneidbar. Nach dem Lösen muss der Container den Fangbereich einmal verlassen.

### `world/werft_schweissen.gd`

[Quelltext](../world/werft_schweissen.gd) · 781 Zeilen · Basis `Node`

> Handschweißzange und Deckenschweißarm. Jede bewegliche Schweißverbindung behält die beiden Loot-Körper. Wandflicken werden anhand der vorhandenen Wandkollision geprüft.

### `world/werft_stoffende.gd` · WerftStoffende

[Quelltext](../world/werft_stoffende.gd) · 544 Zeilen · Basis `Node3D`

> Loses Stoffende der PETE-Dose. Verlet-Simulation in Weltkoordinaten. Die erste Reihe folgt dem Dosenmantel fest. Alle weiteren Reihen reagieren auf Bewegung, Drehung und Schwerkraft. Laengs-, Quer-, Diagonal- und Biegebindungen halten das Gewebe zusammen. Verwendung: var stoff := WerftStoffende.anbringen(dose) var stoff_raum := WerftStoffende.anbringen(dose, Vector3.ZERO) Die Schwerkraft kann jederzeit auch nachtraeglich geaendert werden. Alle Laengen in Metern, Beschleunigungen in m/s².

| Funktion | Kommentar im Code |
|---|---|

### `world/werft_traktor.gd`

[Quelltext](../world/werft_traktor.gd) · 591 Zeilen · Basis `Node`

> Traktorschale, Förderring und Handtraktor. Forces übernimmt das gemeinsame Außenfeld für Spieler und Loot.

### `world/werft_verpackung.gd`

[Quelltext](../world/werft_verpackung.gd) · 361 Zeilen · Basis `Node`

> Verpackungsstation. Der Drehteller nimmt höchstens zwölf Stücke auf. Während des Wickelns bleibt das Packgut greifbar.

### `world/werftbau.gd`

[Quelltext](../world/werftbau.gd) · 1048 Zeilen · Basis `RefCounted`

> Werftschiff mit Werkhalle, Instrumenten und Außenanlagen. Innenausbau vor dem Bündeln, Dachaufbauten nach cutter.setup(). Die Bedienung liegt in eigenen, optional geladenen Nodes. Das Dach bleibt zwischen Traktorschale und Zurrrahmen frei.

| Funktion | Kommentar im Code |
|---|---|

### `world/zange.gd` · Zange

[Quelltext](../world/zange.gd) · 1103 Zeilen · Basis `ShipArm`

> SENDA Doppelzange. Je Seite ein schwenkbarer Lagerbock, vier Kreisbogenabschnitte und ein nach innen gerichteter Werkzeugkopf. Die Glieder sind eigene schneidbare AnimatableBody3D. Alle Winkel werden intern im Bogenmass gefuehrt.

| Funktion | Kommentar im Code |
|---|---|

### `world/zughebel.gd`

[Quelltext](../world/zughebel.gd) · 78 Zeilen · Basis `RefCounted`

> Zughebel mit Quergriff: Linksklick greift, nach unten ziehen schaltet ein, nach oben druecken aus Arm: AnimatableBody3D im Schneider. Kraft kommt aus Player.zug_v. Taktgeber: world/klappwerk.gd Hebel.neu(level, id, lage, raum, stoff)         lage: Y in den Raum, Z nach unten

| Funktion | Kommentar im Code |
|---|---|

### `world/zusatznetz.gd` · Zusatznetz

[Quelltext](../world/zusatznetz.gd) · 258 Zeilen · Basis `Node`

> Technik, die ein Level nachtraeglich ans Bordnetz haengt, an beliebigem Ort: Kabelstrecken ueber mehrere Sektionen, Verteiler, Luefter mit Stroemung, Schleusen, die nur mit Strom aufgehen. Alles laesst sich schneiden, jedes Kabel kappen und flicken. var z := Zusatznetz.neu(self)                    vor sight.setup() und cutter.setup() z.kabel("s_hinten", "heck", [Punkte])            von einem Anschluss des Bordnetzes zu einem neuen z.luefter("luefter_heck", "heck", mitte, achse, 1.6, raum) z.schleuse("schleuse_bruecke", "bruecke", mitte, achse, raum) z.verteiler("v_heck", "heck", Transform, raum, [Raeume mit Lampen]) z.anschliessen()                                 nach _netz(), vor Nachruestung.nachher()

**Innere Klassen:** `Teil`

| Funktion | Kommentar im Code |
|---|---|

## Spielfigur

### `player/ausruestung.gd` · Ausruestung

[Quelltext](../player/ausruestung.gd) · 41 Zeilen · Basis `RefCounted`

> Gekaufte Aufruestungen. Gilt fuer alle Figuren und bis zum Beenden des Spiels, wie Geld und Beutel. Der Laden ruft nimm(id), alle anderen fragen nur nach dem Wert. Preise stehen in KONZEPT_HANDEL.md.

| Funktion | Kommentar im Code |
|---|---|

### `player/auswahl.gd` · Auswahl

[Quelltext](../player/auswahl.gd) · 244 Zeilen · Basis `CanvasLayer`

> Wer geht hinaus? F3 oeffnet die Auswahl, das Spiel haelt so lange an. Jede Karte zeigt die lebende Figur, ihre Werte und wofuer man sie braucht. Gewechselt wird nur, wo der neue Koerper Platz hat.

| Funktion | Kommentar im Code |
|---|---|

### `player/camera_rig.gd` · CameraRig

[Quelltext](../player/camera_rig.gd) · 135 Zeilen · Basis `Camera3D`

> Freie Verfolgerkamera ohne festes Oben. Rollt sanft zur Schiffsachse zurueck, wenn man nichts tut.

| Funktion | Kommentar im Code |
|---|---|

### `player/cut_tool.gd` · CutTool

[Quelltext](../player/cut_tool.gd) · 603 Zeilen · Basis `RefCounted`

> Schnittformen und Schnitthilfe. Frei zieht der Spieler den Strahl selbst; Schwert, Rechteck und Kreis zeichnet er vor, beim Loslassen faehrt der Arm sie ab. Frei und Schwert: Der Strahl ist so lang wie eingestellt, egal was im Weg ist, und schneidet alles, was er beruehrt. Rechteck und Kreis: Der Schnitt beginnt dort, wo die Linie liegt, und geht von da so tief wie eingestellt. Wie weit der Marder weg steht, ist gleich, solange die Linie in Reichweite ist (REICHT). Auch hier wird alles geschnitten, was in der Tiefe liegt. Ein Rechteck oder Kreis liegt auf der Flaeche unter dem Fadenkreuz und schneidet senkrecht zu ihr, egal von wo man schaut. Das Schwert liegt im Bild, jeder Punkt ist ein Strahl entlang der Sicht, ebenso eine Form, die in der Luft beginnt. Zusammen ergeben sie den Schnittkoerper, und den bekommt der Cutter am Ende der Fahrt in einem Stueck.

**Aufzählungen:** `{ FREE, SWORD, RECT, CIRCLE, LADUNG, MINE, BLASTER, KABEL, NETZ, SCHLEIM }`

| Funktion | Kommentar im Code |
|---|---|

### `player/einbrand.gd` · Einbrand

[Quelltext](../player/einbrand.gd) · 153 Zeilen · Basis `CompositorEffect`

> Kamerasensor: sehr helle Lichter brennen sich ein und ziehen Spuren, die erst schnell, dann langsam verblassen. Rechnet vor Tonwertkurve und Anzeige, deshalb brennen HUD und Menues nicht ein. Nur Forward+, abschaltbar mit ohneeinbrand.

| Funktion | Kommentar im Code |
|---|---|

### `player/fell.gd` · Fell

[Quelltext](../player/fell.gd) · 310 Zeilen · Basis `RefCounted`

> Fell des Marders: Schichten ueber allen Fellflaechen (fell.gdshader) und die Physik dazu. - Traegheit: je Koerperteil eine gedaempfte Feder, die gegen die Beschleunigung ausschlaegt und nachschwingt. - Kraftfelder: Schwerkraftplatten legen das Fell in Zugrichtung, Sog und Leckstrahlen lassen es flattern. - Strom: nahe an stromfuehrender Technik straeubt es sich, auch durch Wände. So merkt man eine Leitung, bevor man schneidet. Kosten: ein Zeichenaufruf je Koerperteil, mit dem Abstand weniger Schichten, ab 7 m keine.

**Innere Klassen:** `Teil`

| Funktion | Kommentar im Code |
|---|---|

### `player/figure.gd` · Figure

[Quelltext](../player/figure.gd) · 100 Zeilen · Basis `RefCounted`

> Setzt die Netze des Schiffsmarders zusammen. Glieder zeigen von der Gelenkmitte nach -Y, Rumpfteile nach -Z. Die Modelle stehen in models/marder_*.gd, der Schwanz entsteht hier.

| Funktion | Kommentar im Code |
|---|---|

### `player/fischernetz.gd` · Fischernetz

[Quelltext](../player/fischernetz.gd) · 800 Zeilen · Basis `Node3D`

> Schleppnetz (Taste 9): acht Meter weit, mit Zugseil und Schlaufe am Rand. Rechte Maustaste wirft es aus, gehalten zieht sie die Schlaufe zu und holt den Beutel heran, H macht ihn wieder auf oder packt das leere Netz ein. Gerechnet als Knoten (Verlet), die nur auf Zug halten: ein Netz laesst sich nicht schieben. Lose Teile druecken gegen die Maschen, und was sie dabei an Schwung verlieren, zieht ueber die Leine am Marder. Der Schneider brennt Loecher hinein. Durch die faellt Beute heraus, und mit durchtrenntem Zugseil geht der Beutel nicht mehr zu. Ist die Schlaufe zu, haelt die Beute als Gruppe um ihren Schwerpunkt zusammen und das Netz legt sich darum. Ein zerknuelltes Netz hat keine eindeutige Innenseite mehr, mit den Maschen allein ginge dort alles verloren. CutTool legt den Knoten an und reicht die Taste durch, wie bei player/kabelschiesser.gd.

| Funktion | Kommentar im Code |
|---|---|

### `player/gang.gd` · Gang

[Quelltext](../player/gang.gd) · 262 Zeilen · Basis `RefCounted`

> Laeuft wie ein Saeugetier statt wie eine Spinne, aufgesetzt auf die Bewegung der ersten Version: - der Koerper haelt eine Hoehe, aus der die Pfoten wirklich auf dem Boden stehen, - gestreckte Beine schleifen nach und werden flach vorgezogen, - Schub und Drehung bauen sich auf, statt sofort voll da zu sein, - die Beine folgen einem Takt (kreuzweise, in Spruengen, taenzelnd), der sich an den Schritten selbst ausrichtet, - Tritte, die er nicht sieht, machen ihn in schwierigen Manoevern unsicher. Vor Gefahr, in der Enge und beim Festhalten tritt alles zurueck. `-- ohnegang` schaltet es ab.

| Funktion | Kommentar im Code |
|---|---|

### `player/gemuet.gd` · Gemuet

[Quelltext](../player/gemuet.gd) · 294 Zeilen · Basis `RefCounted`

> Versuch: Gemuetszustaende und Schluesselposen. Wirkt nur auf die Zeichnung (player_view.gd), nie auf Kraefte oder Steuerung. - Fuenf Zustaende: neutral, neugierig, frierend, schockiert, panisch. Sie entstehen aus dem, was der Figur passiert. - Vier Schluesselposen je Schrittfolge (gestreckt, Landung, gesammelt, Abdruck) statt gleichmaessigem Krabbeln. - Alles laeuft ueber Federn, deren Haerte zur Figur gehoert. Nichts springt. Im Bewegungsparcours an, sonst mit `-- gemuet`. `-- ohnegemuet` schaltet es ueberall ab.

**Aufzählungen:** `{NEUTRAL, NEUGIERIG, FRIEREND, SCHOCKIERT, PANIK}`

| Funktion | Kommentar im Code |
|---|---|

### `player/greiffeld.gd` · Greiffeld

[Quelltext](../player/greiffeld.gd) · 99 Zeilen · Basis `MultiMeshInstance3D`

> Zeichnet das Greiffeld (Pip): unter jeder Pfote, die auf Luft steht, haengt eine leuchtende Pfote. Darunter liegen schwaechere und groessere bis zur Flaeche, wie Schichten dichter Luft. Unter Last ruecken sie zusammen, nach dem Abheben verblassen sie. Die Kraefte dazu rechnet player.gd (Limb.luft). Ein Zeichenaufruf fuer alles.

**Innere Klassen:** `Spur`

| Funktion | Kommentar im Code |
|---|---|

### `player/kabelschiesser.gd`

[Quelltext](../player/kabelschiesser.gd) · 379 Zeilen · Basis `Node3D`

> Kabelschiesser (Taste 8): verlegt Kabelbaeume Schuss fuer Schuss. Rechte Maustaste schiesst, H nimmt den letzten Schuss zurueck. - Der erste Schuss sitzt auf einem Anschluss: Verteiler, Akkubank oder eines der Geraete aus world/bordgeraete.gd. - Jeder weitere setzt eine Schelle dorthin, wo er trifft, und spannt das Kabel bis dahin. Zwischen zwei Schellen muss freie Bahn sein. - Der Schuss auf einen zweiten Anschluss schliesst den Strang. Ab dann fliessen Strom und Signal, und man kann ihn kappen und flicken. - Ein loses Geraet schraubt der erste Schuss an die naechste Wand. Ein Schuss auf eine Drahtspule fuellt die Trommel. CutTool legt den Knoten an und reicht die Taste durch, wie bei player/sprengzeug.gd.

| Funktion | Kommentar im Code |
|---|---|

### `player/koerperbau.gd` · Koerperbau

[Quelltext](../player/koerperbau.gd) · 185 Zeilen · Basis `RefCounted`

> Die Masse eines Koerpers. Der Controller kennt keine festen Laengen mehr, er leitet alles hiervon ab: Reichweite, Stand, Haltwahl, Kollision, Kraft, Tragen, Schneiden, Kamera, Schwanz. Die Vorgaben hier sind der erwachsene Marder. Andere Figuren bringen ihre Masse als bau() in ihrer Modelldatei mit. Abgeleitete Massstaebe, 1.0 = Marder: g_arm, g_bein  Laenge der Glieder      stand   Hoehe ueber der Flaeche (Mittel der Glieder) rumpf          Laenge des Rumpfs       dicke   Umfang          kopf_g  Kopf

| Funktion | Kommentar im Code |
|---|---|

### `player/koerpergefuehl.gd` · Koerpergefuehl

[Quelltext](../player/koerpergefuehl.gd) · 311 Zeilen · Basis `RefCounted`

> Der Marder spuert seinen eigenen Koerper, damit er sich nicht ineinander verdreht: - Ellbogen und Knie suchen laufend die freie Seite (Winkel "dreh" um die Achse Schulter-Pfote, gefedert), - freie Pfoten weichen Nachbarn aus, - Halt, fuer den ein Glied quer ueber ein anderes greifen muesste, ist weniger wert, - bleibt trotzdem etwas verknotet, loest er das stoerende Glied und setzt neu an, - die Schnauze bleibt vor der Wand, der Blick geht kurz dorthin, wohin er greift. Alles wirkt auf Pfoten, Gelenke und Blick. Kraefte rechnet weiter player.gd.

| Funktion | Kommentar im Code |
|---|---|

### `player/maus.gd` · Maus

[Quelltext](../player/maus.gd) · 49 Zeilen · Basis `RefCounted`

> Ist die Maus eingefangen? Alle fragen hier statt bei Input: Mit Touch (touch.gd) gibt es keine Maus zum Einfangen, trotzdem muessen Spiel und Menues wissen, wer gerade die Eingaben bekommt.

| Funktion | Kommentar im Code |
|---|---|

### `player/player.gd` · Player

[Quelltext](../player/player.gd) · 1450 Zeilen · Basis `Node3D`

> Schiffsmarder in Mikroschwerkraft: "intelligenter Ragdoll". Brust und Becken sind echte Starrkoerper mit Gelenk. Die vier Gliedmassen suchen selbst Halt und erzeugen dort echte Kraefte (mit Gegenkraft). Die Rueckenduese ist absichtlich schwach. Der Spieler gibt nur Richtung und Absicht vor.

**Signale:** `impact(strength: float, where: Vector3)`, `stepped(where: Vector3, normal: Vector3, force: float)`, `grabbed(item: RigidBody3D)`, `released(item: RigidBody3D)`

**Aufzählungen:** `{ FREE, SWING, PLANT, WORK, SHOVE }`

**Innere Klassen:** `Limb`

| Funktion | Kommentar im Code |
|---|---|

### `player/player_view.gd` · PlayerView

[Quelltext](../player/player_view.gd) · 581 Zeilen · Basis `Node3D`

> Zeichnet den Marder: zwei Koerper, Taille, Kopf, vier IK-Glieder, Schwanz, Duesenflammen.

| Funktion | Kommentar im Code |
|---|---|

### `player/regung.gd` · Regung

[Quelltext](../player/regung.gd) · 203 Zeilen · Basis `RefCounted`

> Leben in der Zeichnung: Zehen, Abrollen der Pfoten, Schultern, die mitgehen, und eine Taille, die sich streckt und staucht. Liest nur aus dem Spieler und schreibt nie zurueck. Die Bewegung selbst bleibt die der Physik. `-- ohneregung` schaltet es ab.

| Funktion | Kommentar im Code |
|---|---|

### `player/rundlicht.gd` · Rundlicht

[Quelltext](../player/rundlicht.gd) · 23 Zeilen · Basis `OmniLight3D`

> Licht um die Figur herum, ohne Richtung. Es hellt auf, was in der Naehe ist, die Stirnlampe bleibt fuer die Ferne. Kein Schatten: Sonst wuerfe die Figur selbst einen auf alles, und es kostet Rechenzeit.

| Funktion | Kommentar im Code |
|---|---|

### `player/schleimdose.gd` · Schleimdose

[Quelltext](../player/schleimdose.gd) · 371 Zeilen · Basis `Node3D`

> Schleimdose (Taste 0): Rechtsklick spritzt einen Klecks, gehalten einen dicken Klecks haftet, wo er trifft. Loses, das ihn beruehrt, klebt genau dort (world/kleber.gd) Klecks auf losem Teil: klebt das Teil an das Naechste, das er beruehrt Weg damit: Plasmastrahl verdampft ihn. CutTool legt den Knoten an

**Innere Klassen:** `Klecks`

| Funktion | Kommentar im Code |
|---|---|

### `player/seesack.gd` · Seesack

[Quelltext](../player/seesack.gd) · 304 Zeilen · Basis `Node3D`

> Ein Seesack, lose ueber die Schulter geworfen. Der Koerper ist ein echtes Fundstueck (Loot), dieser Knoten haengt daran, haelt ihn am Gurt und zeichnet ihn. Bedienung, Speichern und Verkauf stehen in seesaecke.gd. - Der Gurt hat Spiel: Darin zieht nur eine schwache Feder zur Seite des Koerpers, erst am Ende strafft er sich. - Diese Feder wird mit dem Gewicht nicht staerker. Ein leerer Sack folgt sofort, ein voller haengt tiefer, schleppt nach und schwingt weiter, wenn die Figur schon steht. Die Gegenkraft bekommt sie zu spueren, einseitig zieht sie sie schief. - In der Enge rutscht er hinter die Figur und wird nachgezogen.

| Funktion | Kommentar im Code |
|---|---|

### `player/sprengzeug.gd`

[Quelltext](../player/sprengzeug.gd) · 442 Zeilen · Basis `Node3D`

> Schnittladung (5), Splittermine (6) und Blaster (7). Rechte Maustaste setzt oder schiesst, J zuendet alles Gesetzte. Geschnitten wird wie bei Rechteck und Kreis mit Cutter.schneiden, nur haengt der Schnittkoerper an der Flaeche statt am Blick. CutTool legt den Knoten beim ersten Tick an und reicht die Taste durch. Der Vorrat steht in Ausruestung.hat (sz_...) und wird so mitgespeichert, Nachschub gibt es am Pruefstand. Was haftet, ist beim Ortswechsel weg.

| Funktion | Kommentar im Code |
|---|---|

### `player/stopfgeste.gd`

[Quelltext](../player/stopfgeste.gd) · 1315 Zeilen · Basis `RefCounted`

> Einstecken und Herausholen als reine Rechnung im Brustraum (-Z Kopf, +Y Ruecken), geschrieben von Codex, Auftraege stopfgeste.txt und stopfgeste2.txt. tragesack.gd startet sie und legt sie auf Pfote, Teil und Deckel. Nachrechnen: tools/gestenpruef.gd, ansehen: tools/gestenfilm.gd

| Funktion | Kommentar im Code |
|---|---|

### `player/tragesack.gd`

[Quelltext](../player/tragesack.gd) · 368 Zeilen · Basis `Node3D`

> Der sichtbare Rucksack: Netze aus models/rucksack.gd, je Figur ein eigener. Hier bewegt sich nur, was man sieht. Koerper, Gewicht und Inhalt fuehrt rucksack.gd. - Der Sack wippt nach, je voller, desto traeger. Er wird mit jedem Teil dicker. - Der Deckel klappt auf, schlaegt zu und huepft bei Stoessen. - Riemen und Anhaenger sind Pendel: Sie schleppen nach, haengen im Sog und legen sich auf den Ruecken. - stopfen() und herausholen(): Die linke Pfote fuehrt das Teil aussen herum zur Oeffnung oder von dort nach vorn. Die Bewegung selbst rechnet stopfgeste.gd, hier wird sie nur gestartet, abgebrochen und auf Pfote, Teil und Deckel gelegt.

**Innere Klassen:** `Pendel`

| Funktion | Kommentar im Code |
|---|---|

### `player/traglast.gd` · Traglast

[Quelltext](../player/traglast.gd) · 117 Zeilen · Basis `Node`

> Tragegestell: ein Modul haengt aussen auf dem Ruecken, die Pfoten bleiben frei. Es bleibt ein echter Koerper: Eine Feder haelt es, sein Gewicht bremst, es stoesst an und rutscht ab, wenn es irgendwo haengen bleibt. p.traglast.hindernis(l) nennt den Grund, warum es nicht geht ("" heisst: geht), anhaengen(l) und abnehmen() tun es.

**Signale:** `abgerutscht(teil: Loot)`

| Funktion | Kommentar im Code |
|---|---|

## Orbit

### `orbit/anlagen.gd`

[Quelltext](../orbit/anlagen.gd) · 285 Zeilen · Basis `RefCounted`

> Stillgelegte Anlagen auf den kleinen Monden, gebaut mit dem Bordnetz der Schiffe (world/netz.gd). Reaktor braucht einen Batteriekern, Leitungen liegen offen im Gelaende und haben Luecken: Drahtspule oder Schlauchkupplung davorhalten, Taste B. Laeuft eine Anlage, liefert sie Ware, auch waehrend man weg ist. geraete  Name -> {titel, bei: Modell am Mond, gibt, braucht, fach: Batteriekern noetig, licht: schaltet die Lampen der Basis, ware: [Modell, Name, kg, Wert, Satz, alle s, hoechstens], auswurf: Ort am Modell} straenge [Medium, von, bis, Weg, Luecken]. Weg: Punkte ["Bauplatz", x, z] am Boden oder ["frei", Vector3] in Mondkoordinaten

**Signale:** `laeuft_alles`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/anselm.gd`

[Quelltext](../orbit/anselm.gd) · 86 Zeilen · Basis `"res://orbit/rumpf.gd"`

> Das Schiff, bei dem man ist, echt und mit allen Raeumen auf seiner Bahn: die Anselm Frey aus world/level.gd samt Unterschlupf oder ein anderes aus world/werft.gd (feld.im). Es kreist wie alle anderen. Gerechnet wird von ihr aus (uhrwerk.gd, anker): Ihre Waende, Kabel und Teile bleiben an ihrem Platz in der Welt, dafuer ziehen Himmel, Ringe und die anderen Schiffe vorbei. Fuer den Marder ist das dasselbe, und nichts im Wrack zittert.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/ausgang.gd`

[Quelltext](../orbit/ausgang.gd) · 34 Zeilen · Basis `Node`

> Wer von einem Schiff weit genug wegfliegt, ist wieder im Orbit, dort, wo das Schiff steht. Ersetzt F4 als Rueckweg.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/bergeprobe.gd`

[Quelltext](../orbit/bergeprobe.gd) · 106 Zeilen · Basis `SceneTree`

> Bergung pruefen: godot --headless --fixed-fps 60 --path . -s orbit/bergeprobe.gd -- ortN [konsole] Ohne Zusatz: an jedem Wrack des Orts alle Bergeteile loesen, Boje setzen, warten, was gezahlt wird und wie schnell sie treiben. konsole: am Containerzug echte Schnitte durch die Konsolen eines Containers, sonst nichts.

### `orbit/bergung.gd`

[Quelltext](../orbit/bergung.gd) · 143 Zeilen · Basis `RefCounted`

> Bergen im Orbit: An jedem grossen Wrack sitzen Teile, fuer die ein Schlepper zahlt. Abschneiden (oder abreissen lassen), mit B eine Boje daransetzen, sie zieht das Teil in Blickrichtung davon. Weit genug vom Wrack ist es verkauft. Bezahlt wird nach dem Anteil, der noch dran ist: Wer durch die Ware schneidet, verliert Geld. Verkauftes steht in feld.fort und fehlt beim naechsten Besuch am Wrack.

**Signale:** `geborgen(titel: String, cr: int, anteil: float)`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/beutel.gd`

[Quelltext](../orbit/beutel.gd) · 7 Zeilen · Basis `"res://rucksack.gd"`

> Turnbeutel im Orbit: verkauft wird im Bergekorb der Schiffe (orbit.gd), das Bergenetz am Wrack gibt es hier nicht.

### `orbit/boden.gd`

[Quelltext](../orbit/boden.gd) · 137 Zeilen · Basis `RefCounted`

> Mondgelaende in Schollen. Jede ist ein geschlossener Koerper: oben das feine Gelaende, an den Seiten und unten Fels. So muss ein Schnitt nur eine Scholle rechnen, und beim Anflug entsteht der Mond Stueck fuer Stueck.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/eisregen.gd`

[Quelltext](../orbit/eisregen.gd) · 452 Zeilen · Basis `Node3D`

> Eisregen am Eismond: Alle ein bis zwei Minuten schleudert der Mond Splitter herauf. Erst eine Warnung, dann rund zwoelf Sekunden Beschuss. Was trifft, bricht in echte Stuecke des Splitters. Die sublimieren am Ende ihres Lebens. Es schubst Figur und Loses, den Schiffen tut es nichts. In einem Schiff ist man sicher, solange nichts durch die Luke kommt. Welcher Ort Eisregen hat und wie dicht, steht in system.gd ("eisregen"). Splitter und Truemmer sind keine Koerper, sondern Punkte mit einem Strahl je Tick, gezeichnet mit einem Aufruf je Form.

**Innere Klassen:** `Splitter`, `Truemmer`, `Schwade`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/feld.gd`

[Quelltext](../orbit/feld.gd) · 1047 Zeilen · Basis `Level`

> Ein Ort im Sonnensystem: etwas Stehendes in der Mitte, Schiffe, Wracks, Felsen und Trittsteine auf drei Ringen, dazu Splitter, die mit der Stroemung ziehen. Bewegung macht das Uhrwerk. Reisen: Das eigene Schiff bleibt, der Ort wechselt.

**Signale:** `angekommen(ort: int)`, `verlassen`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/feldprobe.gd`

[Quelltext](../orbit/feldprobe.gd) · 120 Zeilen · Basis `SceneTree`

> Fliegen heisst im selben Feld bleiben: Aus einem Schiff hinaus und weit weg, die Karte wechselt nicht. Dann zu einem anderen Schiff, das dabei echt wird, und alle stehen noch, wo sie waren. "$GODOT" --headless --fixed-fps 60 --path . -s orbit/feldprobe.gd -- VON [NACH]      z.B. kontor wrack

| Funktion | Kommentar im Code |
|---|---|

### `orbit/haltprobe.gd`

[Quelltext](../orbit/haltprobe.gd) · 91 Zeilen · Basis `SceneTree`

> Bleibt der Marder neben einem fahrenden Rumpf, und findet er an losen Stuecken Halt? Danach springt F5 zu den Stuecken des Felds. "$GODOT" --headless --fixed-fps 60 --path . -s orbit/haltprobe.gd [-- ZIEL ... \| alle]      ohne ZIEL: nur Mitbewegung und Halt

| Funktion | Kommentar im Code |
|---|---|

### `orbit/himmel.gd`

[Quelltext](../orbit/himmel.gd) · 245 Zeilen · Basis `Node3D`

> Himmel eines Orts: Planeten und Monde als echte Koerper weit draussen, wandernde Sonne, Planetenschatten, Staubstroemung. Der Hauptplanet steht fest am Himmel, Sonne und Sterne ziehen in einem Umlauf einmal herum.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/huelle.gd`

[Quelltext](../orbit/huelle.gd) · 54 Zeilen · Basis `"res://orbit/rumpf.gd"`

> Ein betretbares Schiff in voller Groesse, solange man noch nicht bei ihm ist: ein einziges Netz aus tools/huellen.gd, ohne Raeume und ohne Kollision. Kommt der Marder heran, baut orbit.gd an derselben Stelle das echte Schiff auf.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/karte.gd`

[Quelltext](../orbit/karte.gd) · 295 Zeilen · Basis `CanvasLayer`

> Sternenkarte (Taste M): das ganze System als Modell. Ziel waehlen, mit dem Schiff hinfliegen, in dem man gerade sitzt. Waehrend sie offen ist, steht das Spiel.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/katalog_feld.gd`

[Quelltext](../orbit/katalog_feld.gd) · 6 Zeilen · Basis `"res://katalog.gd"`

> Der Teilekatalog ohne Bildschirme in der Welt: im Feld haengen keine.

### `orbit/kern_neu.gd`

[Quelltext](../orbit/kern_neu.gd) · 4 Zeilen · Basis `Neubau`

> Ein aus Einzelteilen gebautes Schiff (world/neubau.gd, Name neu_...) im Orbit. koerper: die anderen Schiffe, siehe kern_wrack.gd

### `orbit/kern_pruef.gd`

[Quelltext](../orbit/kern_pruef.gd) · 4 Zeilen · Basis `Pruefschiff`

> Ein Schiff aus world/pruefschiff.gd im Orbit. koerper: die anderen Schiffe, siehe kern_wrack.gd

### `orbit/kern_werft.gd`

[Quelltext](../orbit/kern_werft.gd) · 4 Zeilen · Basis `Werft`

> Ein Schiff aus world/werft.gd im Orbit. koerper: die anderen Schiffe, siehe kern_wrack.gd

### `orbit/kern_wrack.gd`

[Quelltext](../orbit/kern_wrack.gd) · 16 Zeilen · Basis `Level`

> Die Anselm Frey im Orbit. koerper und anselm liest world/schnittstand.gd: was in einem anderen Schiff liegt, fehlt hier.

### `orbit/marder.gd`

[Quelltext](../orbit/marder.gd) · 265 Zeilen · Basis `Player`

> Marder im bewegten Feld: vel und goal gelten gegenueber dem Rumpf, an dem er ist, draussen gegenueber der Stroemung (bezug). Kraefte wirken weiter echt. Draussen hat die Duese nur einen kleinen Vorrat.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/monde.gd`

[Quelltext](../orbit/monde.gd) · 221 Zeilen · Basis `RefCounted`

> Kleine Monde mit Basen. Gelaende, Module und Einrichtung sind Modelle von Codex (models/monde.gd, mond_basis.gd, mond_technik.gd, mond_innen.gd). Hier steht, was wo steht. Ein Bauplatz ist eine Ebene am Mond: Richtung, Abstand vom Mittelpunkt, vorn. Module nennen Ort und Drehung auf dieser Ebene und versinken 0.4 m. "frei" steht irgendwo im Gelaende, die Hoehe kommt aus dem Netz.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/orbit.gd`

[Quelltext](../orbit/orbit.gd) · 595 Zeilen · Basis `"res://main.gd"`

> Orbit mit Uhrwerk. Hier beginnt das Spiel, im Hangar der Anselm Frey, und hier bleibt man: Das Schiff, bei dem man ist, steht echt im Feld (feld.im), alle anderen ziehen in voller Groesse vorbei. Hinausfliegen wechselt nichts. Kommt man an ein anderes Schiff heran, wird jenes echt (_heran), und alles steht danach, wo es war. Eine andere Region erreicht nur der Sprungantrieb. K schickt das naechste Schiff auf Rammkurs (nur zum Testen), F2 springt zum naechsten Ort.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/probe.gd`

[Quelltext](../orbit/probe.gd) · 848 Zeilen · Basis `SceneTree`

> Messungen zum Orbit-Prototyp: godot --headless --fixed-fps 60 --path . -s orbit/probe.gd -- NAME halt, lauf, schnitt [still], sprung [starr] [vorhalten], kisten [hart], klemm, schaden; mit Fenster: tempo [still], bilder Gemessen wird am Kahn (a), gerammt vom Schlepper (b). Das Uhrwerk allein prueft uhrprobe.gd.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/rumpf.gd`

[Quelltext](../orbit/rumpf.gd) · 636 Zeilen · Basis `Node3D`

> Bewegter Rumpf. Wohin er faehrt, bestimmt allein das Uhrwerk (uhrwerk.gd). Dieser Knoten traegt die genauen, schneidbaren Teile als bewegte Koerper. Er wird als Letztes im Tick gesetzt: Knoten, Kollision und Marder stimmen dann ueberein.

**Signale:** `stoss(stufe: int, tempo: float, wo: Vector3)`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/schattennetz.gd`

[Quelltext](../orbit/schattennetz.gd) · 35 Zeilen · Basis `SceneTree`

> Backt grobe Schattennetze fuer die Monde. Nach tools/bake.gd -- monde aufrufen: godot --headless --path . -s orbit/schattennetz.gd

### `orbit/schnitt.gd`

[Quelltext](../orbit/schnitt.gd) · 144 Zeilen · Basis `Cutter`

> Schneider fuer bewegte Ruempfe. Schnittbahnen liegen schon in Koerperkoordinaten, hier kommen nur Halt, Tempo und Zugehoerigkeit dazu.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/sicht.gd`

[Quelltext](../orbit/sicht.gd) · 18 Zeilen · Basis `Sight`

> Im Prototyp gibt es keine Raeume: alles gilt als draussen und wird gezeichnet.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/sprung.gd`

[Quelltext](../orbit/sprung.gd) · 482 Zeilen · Basis `Node`

> Sprungantrieb im eigenen Schiff, Regeln in KONZEPT_SPRUNG.md. Kristallnetz: Spulen fangen Sonnenlicht, Glasleiter bringen es zur Kristallbank und zum Kern. Mit dem Strom hat das nichts zu tun. Koordinaten stehen auf Datenkarten. Die Ladung eines losen Kristalls steckt in seinem Wert, so uebersteht sie Beutel und Spielstand.

**Signale:** `gemeldet(text: String)`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/sprungprobe.gd`

[Quelltext](../orbit/sprungprobe.gd) · 173 Zeilen · Basis `SceneTree`

> Sprungantrieb von vorn bis hinten: "$GODOT" --headless --fixed-fps 60 --path . -s orbit/sprungprobe.gd -- flug ort1 [ziel2] [bild] [spule] ziel0 und ort0: der Weg zur Anselm und zurück, dort wechselt die Szene. Kristall und Karte einlegen, laden, springen, ankommen. spule: vorher eine Feldspule entfernen. bild: mit Fenster, Fotos nach .tmp/

| Funktion | Kommentar im Code |
|---|---|

### `orbit/spur.gd`

[Quelltext](../orbit/spur.gd) · 20 Zeilen · Basis `Seam`

> Gluehspur, die auch an bewegten Ruempfen haengen bleibt.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/stueckbilder.gd`

[Quelltext](../orbit/stueckbilder.gd) · 54 Zeilen · Basis `SceneTree`

> Bilder fuers F5-Menue von allem, was im Feld faehrt und keine Raeume hat (system.gd stuecke) -> assets/orte/feld_NAME_a.jpg "$GODOT" --path . --position -4000,0 --resolution 1024x576 -s orbit/stueckbilder.gd -- speicher=user://probe.res [neu] [feld_NAME ...] Danach einmal --import.

### `orbit/system.gd`

[Quelltext](../orbit/system.gd) · 162 Zeilen · Basis `RefCounted`

> Das Sonnensystem zum Ausprobieren. Alle Namen sind Arbeitstitel, die Geschichte gehoert dem Autor. KOERPER fuer die Karte: Modell, Radius und Bahn in Karteneinheiten, Umlauf in Sekunden, um wen er kreist. ORTE zum Hinfliegen: was am Himmel steht, wie Sonne und Staub aussehen, was auf den Ringen faehrt.

| Funktion | Kommentar im Code |
|---|---|

### `orbit/takt.gd`

[Quelltext](../orbit/takt.gd) · 11 Zeilen · Basis `Node`

> Schlaegt den Takt des Uhrwerks, wenn im Tick alles andere fertig ist.

### `orbit/uhrprobe.gd`

[Quelltext](../orbit/uhrprobe.gd) · 67 Zeilen · Basis `SceneTree`

> Rechnet das Uhrwerk allein durch: godot --headless --path . -s orbit/uhrprobe.gd -- [stunden]

### `orbit/uhrwerk.gd`

[Quelltext](../orbit/uhrwerk.gd) · 559 Zeilen · Basis `RefCounted`

> Der Orbit als Uhrwerk: feste Spielregeln statt Bahnphysik. Kennt keine Szene und laesst sich allein durchrechnen. Ringe      Jedes Schiff faehrt auf einem ovalen Ring um die Feldmitte, innen schneller als aussen. Es kann nicht wegfliegen. Schwanken  Taumeln, Heben und seitliches Treiben sind reine Gestaltung. Besuch     War zu lange nichts in Sprungweite, treibt das naechste Schiff heran. Kurs       War es zu lange ruhig, treiben zwei Schiffe aufeinander zu. Wann und wie sie sich treffen, ergibt sich daraus. Stoss      Die Staerke folgt aus dem Tempo beim Treffen, die Folgen stehen in STUFEN. Danach gleiten sie immer auseinander.

**Signale:** `gestossen(a: Schiff, b: Schiff, stufe: int, tempo: float, ort: Vector3, normale: Vector3)`

**Innere Klassen:** `Schiff`

| Funktion | Kommentar im Code |
|---|---|

### `orbit/wechselprobe.gd`

[Quelltext](../orbit/wechselprobe.gd) · 40 Zeilen · Basis `SceneTree`

> Orbit -> Haendler -> Orbit mit echtem Szenenwechsel: Kommen Ladung, Geld und fehlende Beute richtig an? godot --headless --fixed-fps 60 --path . -s orbit/wechselprobe.gd

### `orbit/werkzeug.gd`

[Quelltext](../orbit/werkzeug.gd) · 30 Zeilen · Basis `CutTool`

> Schnittformen haengen auch an bewegten Ruempfen.

### `orbit/wracks.gd`

[Quelltext](../orbit/wracks.gd) · 168 Zeilen · Basis `RefCounted`

> Grosse Wrackstuecke aus Teilen von Codex (models/gross_a.gd bis gross_e.gd). Jedes Teil: Modell, Lage, Anker und ob es bei einem harten Stoss abreisst. Anker sind Punkte in Teilkoordinaten, an denen es am Nachbarn haengt: Was beim Schneiden keinen Anker mehr hat, treibt davon.

| Funktion | Kommentar im Code |
|---|---|

## Modellbaukasten

### `kit/bruch.gd` · Bruch

[Quelltext](../kit/bruch.gd) · 113 Zeilen · Basis `RefCounted`

> Kantige Koerper aus Ebenen: schneiden, in Zellen zerlegen, in ein MeshKit legen. Ein Koerper ist eine Liste ebener Vielecke und (fast) konvex. Benutzt von models/eissplitter.gd und models/eisasteroid.gd.

| Funktion | Kommentar im Code |
|---|---|

### `kit/einbrand_code.gd`

[Quelltext](../kit/einbrand_code.gd) · 85 Zeilen · Basis `RefCounted`

> Rechenshader zu player/einbrand.gd. Als Text, weil Godot .glsl ohne Fenster nicht importieren kann

### `kit/look.gd` · Look

[Quelltext](../kit/look.gd) · 97 Zeilen · Basis `RefCounted`

> Gemeinsame Materialien.

| Funktion | Kommentar im Code |
|---|---|

### `kit/mesh_kit.gd` · MeshKit

[Quelltext](../kit/mesh_kit.gd) · 607 Zeilen · Basis `RefCounted`

> Baukasten fuer prozedurale Modelle. Alles landet in EINEM Mesh mit EINEM Material. Einheiten: Meter. +Y oben, -Z vorne. Die Dreiecksrichtung wird automatisch korrigiert. Vertexdaten: COLOR.rgb = Farbe, UV = (Leuchten, Kantenabrieb), UV2 = (Metall, Rauheit)

| Funktion | Kommentar im Code |
|---|---|

### `kit/verbund.gd`

[Quelltext](../kit/verbund.gd) · 88 Zeilen · Basis `RefCounted`

> Haengt ein Modell zusammen? Im Spiel haelt nur, was sich beruehrt (MODELL_VORGABEN.md, Abschnitt Zusammenhalt). Beim Backen rueckt schliessen() Teile, die knapp in der Luft schweben, an ihren Nachbarn heran. Was weiter weg ist, meldet es: das ist ein Fehler im Modell, oder es sind wirklich zwei getrennte Dinge.

| Funktion | Kommentar im Code |
|---|---|

## Modelle

| Datei | Kopfkommentar im Code |
|---|---|
| [`models/abbau_fahrzeug.gd`](../models/abbau_fahrzeug.gd) | Transporttechnik, Vermessung und Kleberover der Abbaustation. Alle Maße in Metern. Bewegliche Teile behalten ihre Gelenkachsen. +Y oben, -Z vorne. |
| [`models/abbau_kabine.gd`](../models/abbau_kabine.gd) | Bediengeräte und Ausstattung der Abbaustation. Alle Maße in Metern, +Y oben, Bedienseite -Z. Bildflächen, Drehachsen und Flaschenplätze bleiben in Einbaukoordinaten. |
| [`models/abbau_railgun.gd`](../models/abbau_railgun.gd) | Massewerfer der Abbaustation. Alle Maße in Metern. Die Gelenke bleiben in Einbaukoordinaten. Blickrichtung und Ausschussrichtung sind -Z. |
| [`models/abbau_werkzeug.gd`](../models/abbau_werkzeug.gd) | Bergbaugeräte der HBS-Baureihe. Alle Ursprünge liegen auf den mechanischen Bezugspunkten. +Y oben, -Z Arbeitsrichtung der Handgeräte. |
| [`models/asteroiden.gd`](../models/asteroiden.gd) | Wrackfeld: Naturgestein und abgerissene Schiffsbauteile. Alle Abmessungen in Metern. Deterministische Geometrie ohne externe Ressourcen. |
| [`models/aufruestung.gd`](../models/aufruestung.gd) |  |
| [`models/aussen.gd`](../models/aussen.gd) | Anbauten der Anselm Frey. Montage hinten (+Z), Sichtseite vorne (-Z). |
| [`models/ausstattung_a.gd`](../models/ausstattung_a.gd) | Anselm Frey – Wohnbereich, Messe und technische Ausstattung. |
| [`models/ausstattung_b.gd`](../models/ausstattung_b.gd) | Anselm Frey – Bordtechnik, Frachtraum und Schottbeschlaege. |
| [`models/automatik.gd`](../models/automatik.gd) |  |
| [`models/beispiel.gd`](../models/beispiel.gd) | Vorlage fuer Modelldateien: ids() listet, build(id) baut. |
| [`models/crew_aussen.gd`](../models/crew_aussen.gd) |  |
| [`models/crew_dock.gd`](../models/crew_dock.gd) |  |
| [`models/crew_gemeinschaft.gd`](../models/crew_gemeinschaft.gd) |  |
| [`models/crew_kabine.gd`](../models/crew_kabine.gd) |  |
| [`models/datenmodul.gd`](../models/datenmodul.gd) |  |
| [`models/eisasteroid.gd`](../models/eisasteroid.gd) | Grosser Eisasteroid, angelehnt an ein Dodekaeder: zwoelf leicht schiefe Fuenfecke mit gefasten Kanten, abgebrochene Ecken, Wachstumsstufen auf den Flaechen und sechseckige Kristalle, die aus ihm herauswachsen. Etwa 28 m, im Orbit auf drei Viertel verkleinert. |
| [`models/eissplitter.gd`](../models/eissplitter.gd) | Eissplitter fuer orbit/eisregen.gd: drei Formen, etwa 1 m lang entlang Z, Spitze nach -Z. Kantig, damit jede Flaeche einzeln steht. frei() macht aus jedem Startwert einen eigenen Splitter, bruch() zerlegt eine Form in Stuecke, die genau wieder zusammenpassen. |
| [`models/etage_oben.gd`](../models/etage_oben.gd) |  |
| [`models/figur_jung.gd`](../models/figur_jung.gd) | models/figur_jung.gd PIP – ein junger Wuestenfuchs im Bergungsanzug. Alle Modellmasse in Millimetern, alle Spielmasse in Metern. +Y oben, -Z vorne, +X rechts. |
| [`models/figur_schneckenkatze.gd`](../models/figur_schneckenkatze.gd) | models/figur_schneckenkatze.gd MOKKA \| Hafenart Helix felis Die beiden Windungen des Hauses sind zugleich Druckspeicher. Alle Bauteile bleiben in ihren Gelenkkoordinaten. Modelliermasse in Millimetern, Schnittstelle in Metern. |
| [`models/fracht_papier.gd`](../models/fracht_papier.gd) |  |
| [`models/gross_a.gd`](../models/gross_a.gd) |  |
| [`models/gross_b.gd`](../models/gross_b.gd) |  |
| [`models/gross_c.gd`](../models/gross_c.gd) |  |
| [`models/gross_d.gd`](../models/gross_d.gd) |  |
| [`models/gross_e.gd`](../models/gross_e.gd) |  |
| [`models/handel_hof.gd`](../models/handel_hof.gd) | Ladehof der Haendlerschiffe. Meter, +Y oben, -Z Kundenseite. |
| [`models/handel_kasse.gd`](../models/handel_kasse.gd) |  |
| [`models/handel_moebel.gd`](../models/handel_moebel.gd) | Verkaufseinrichtung fuer offene Haendlerschiffe. Vorderseite -Z, Montageflaechen +Z beziehungsweise +Y. |
| [`models/himmel.gd`](../models/himmel.gd) | Himmelskoerper mit gemeinsam unterteiltem Ikosaeder. Alle Oberflaechenfarben liegen direkt an den Stuetzpunkten. Die Urspruenge bleiben im jeweiligen Koerperzentrum. |
| [`models/hinter_a.gd`](../models/hinter_a.gd) |  |
| [`models/hinter_b.gd`](../models/hinter_b.gd) | Persönliche Hinterlassenschaften 13–24. Die Werkmaße der Einzelteile sind in Millimetern angegeben. |
| [`models/hinter_c.gd`](../models/hinter_c.gd) | Persönliche Hinterlassenschaften 25–36. Lokale Konstruktionsmaße in Millimetern, Ausgabe in Metern. |
| [`models/hinter_d.gd`](../models/hinter_d.gd) | Persönliche Hinterlassenschaften 37–48. Lokale Werkstattmasse in mm, Ansicht von +Z. Beim Einsetzen nach -Z drehen und auf die Katalogmasse bringen. |
| [`models/items_a.gd`](../models/items_a.gd) | Persoenliche Fundstuecke, Nr. 1 bis 14. Die lokalen Modellmasse sind in Millimetern angegeben. Die gemeinsame Transformation setzt sie in Meter um und richtet die beschriftete Vorderseite nach -Z aus. |
| [`models/items_b.gd`](../models/items_b.gd) | Elektronikschrott, Nr. 15 bis 27. Lokale Modellmasse in Millimetern, Umrechnung beim Aufbau. |
| [`models/items_c.gd`](../models/items_c.gd) | Mechanikschrott, Nr. 28 bis 40. Alle lokalen Konstruktionsmasse in Millimetern. |
| [`models/items_d.gd`](../models/items_d.gd) | Behälter, Werkzeuge, Rohstoffe und Verbrauchsgüter. Lokale Konstruktionsmaße in Millimetern, Ausgabe in Metern. |
| [`models/jenseits_bruch.gd`](../models/jenseits_bruch.gd) | Bruchstücke und Rückstände der zurückgekehrten Industrieschiffe. Lokale Baumaße in Millimetern, Ausgabe in Metern. Wand +Z bis 10 mm im Blech, Boden +Y, Decke -Y. Außenstücke haben einen 150 mm tiefen Wurzelkörper. |
| [`models/jenseits_rechner.gd`](../models/jenseits_rechner.gd) | Alle Baumaße innerhalb der Modellfunktionen in Millimetern. Die gemeinsame Transformation in build() setzt sie in Meter um. Vorderseite -Z, Wandanschluss Z=0, Standfläche bzw. Decke Y=0. |
| [`models/kz_boote.gd`](../models/kz_boote.gd) | Acht räumliche Entwurfsskizzen für kleine Arbeitsboote. Meter, +Y oben, -Z Bug, -X Backbord. Die offenen Fassungen behalten sämtliche Bezugspunkte. |
| [`models/kz_film.gd`](../models/kz_film.gd) | Zwei Konzeptskizzen, Vorbild Red Faction: Origins (nur Anregung). Kleiner Terraformer, kleines Bergeschiff mit Greifarmen Meter, +Y oben, -Z Bug, -X Backbord. Hilfsformen: kz_landser.gd, kz_boote.gd |
| [`models/kz_landser.gd`](../models/kz_landser.gd) | Zwei Konzeptskizzen: kleine gepanzerte Transporter, realistischer Sci-Fi. Hilfsformen: kz_boote.gd Meter, +Y oben, -Z Bug, -X Backbord |
| [`models/kz_mars.gd`](../models/kz_mars.gd) | Drei Konzeptskizzen: sehr kleine Marsschiffe aus umgebauter Bergbautechnik. Hilfsformen: kz_boote.gd Meter, +Y oben, -Z Bug, -X Backbord |
| [`models/ls_landser.gd`](../models/ls_landser.gd) | Landser: Rumpfform und genietete Aussenplatten. Gerippe und Einbau: world/neu_landser.gd Meter, +Y oben, -Z Bug, -X Backbord. Platte: Achsen wie das Schiff, Ursprung Mitte der Unterseite |
| [`models/luefter.gd`](../models/luefter.gd) | Schachtluefter und Schiebeschleuse im Maschinenheck. +Y oben, -Z Einlaufseite, +Z Motorseite. |
| [`models/lx_aussen.gd`](../models/lx_aussen.gd) | Außenbauteile einer zivilen Reiseyacht. Konstruktionsmaße in Millimetern, Ausgabe in Metern. Ursprung mittig auf der rückwärtigen Montageebene bei Z = 0. Vorderseite -Z, oben +Y. Verkleidungen, Spanten und Beschläge sind getrennte Körper. Statisch ausgearbeitet, ohne ausgeführten Modellcheck. |
| [`models/lx_innen.gd`](../models/lx_innen.gd) | Innenausbau der zivilen Reiseyacht. Ursprung Mitte Standfläche, Bedienseite -Z, oben +Y. Konstruktionsmaße in Millimetern, Ausgabe in Metern. Möbel besitzen einzelne Wände, Böden, Rückwände und Beschläge. Polster sind geschlossene, abgerundete Körper. Statisch ausgearbeitet, ohne ausgeführten Modellcheck. |
| [`models/lx_kabelbaum.gd`](../models/lx_kabelbaum.gd) | DESIGN Hinter der glatten Innenhaut liegt eine zweite, technische Ebene. Weiße Leichtbauprofile tragen die längs geführten Kabelschienen. Quertraversen verbinden die Schienen mit den Befestigungspunkten der Wand und halten die einzelnen Leitungen in getrennten Bahnen. An den Paneelecken sitzen flache Knotenboxen mit Steckverbindern. Vor den Steckern lassen kleine Schlaufen genügend Leitungslänge zum Herausziehen und Prüfen. Wartungsklappen öffnen zur Raumseite. Jedes Paneel ist ein eigenständiges Modell. Die Schnellverschlüsse bestehen aus separaten Körpern und reichen bis zur Montageebene. Hinter der abgenommenen Verkleidung bleibt der Kabelbaum vollständig. Die Kabelrinne besitzt zusätzlich eine offene Modellvariante. Maße intern in Millimetern, Ausgabe in Metern. Wandteile mit Ursprung Mitte Standfläche, Montagefläche bei +Z. Deckenpaneel mit Ursprung im geometrischen Mittelpunkt. Keine automatische Zentrierung. Keine externen Modellabhängigkeiten. Statisch ausgearbeitet, ohne ausgeführten Modellcheck. |
| [`models/lx_linie.gd`](../models/lx_linie.gd) | ASTERION — ZIVILE RAUMFAHRT Gegründet 2174 in den Orbitalwerften von Nereis. Leitidee: Ein Raumschiff soll sich so selbstverständlich bewegen lassen wie ein Segelboot und so angenehm bewohnen wie ein gutes Haus. Werbespruch: „Die Entfernung gehört Ihnen.“ Designsprache in sechs Stichworten: Perlweiß · Facetten · Wabenhaut · Lichtfugen · Glasgitter · Linsenantrieb Modellfamilie der Nachtschwalbe: A11  Mauersegler       — persönlicher Expresskurier A36  Sommerwind        — Familien-Reisegleiter A28  Lastenschwalbe    — ziviler Containertransporter R15  Rotkehlchen       — Rennsegler der offenen Regattaklasse Alle Maße in Metern. +Y oben, Bug nach -Z. Ursprung jeweils mittig an der Rumpfunterkante. Außenmodelle mit getrennten Schalen, Profilen und Beschlägen. Die endgültigen Dreieckszahlen und MeshKit-Aufrufe sind im Projekt zu prüfen. Dieses Skript wurde nicht ausgeführt. |
| [`models/lx_stealth_aussen.gd`](../models/lx_stealth_aussen.gd) | NACHTSCHWALBE – zivile Außenanlagen. Facettierte Stahlhaut, matte Absorberkeramik, eingelassene Lichtbänder. Tragwerk und Verkleidung bestehen aus getrennten geschlossenen Körpern. Maße der Bauhilfen in Millimetern, Ausgabe in Metern. Vorderseite -Z, Montagefläche +Z, oben +Y. |
| [`models/lx_stealth_boot.gd`](../models/lx_stealth_boot.gd) | NACHTSCHWALBE Ziviles Reiseflugschiff mit integriertem Deltaflügel. Spannweite 17 m, Gesamtlänge 24 m, Gesamthöhe 3,2 m. Ursprung an der Rumpfunterkante, Flugrichtung -Z. Die Außenhaut besteht aus einzelnen geschlossenen Blechsegmenten. Dreieckige Zuschnitte folgen den wechselnden Rumpfquerschnitten. Flügel, Gondeln, Verglasung und Tank haben getrennte Innenräume. Die Absorberfliesen sitzen auf einer dunklen Trägerschale. Die vollständige MeshKit-Implementierung lag dem Auftrag nicht bei. Die verwendeten Baukastenaufrufe und das Dreiecksbudget sind deshalb vor dem Import noch im Projekt zu prüfen. |
| [`models/lx_stealth_innen.gd`](../models/lx_stealth_innen.gd) | NACHTSCHWALBE – Innenausbau. Helle, bündige Stahlverkleidungen mit schmalen Schattenfugen. Leder und Holz setzen warme Akzente zwischen Glas und Metall. Instrumente, Lichtleiter und Beschläge sind eigene Körper. Maße der Bauhilfen in Millimetern, Ausgabe in Metern. Ursprung Mitte Standfläche, Bedienseite -Z, Rücken +Z. |
| [`models/marder_anzug.gd`](../models/marder_anzug.gd) | models/marder_anzug.gd Gelenklokale Netze fuer den Schiffsmarder. Alle Schnittmuster und Profile sind in Millimetern angegeben. Die gemeinsame Laengsachse ist +Z, bei Gliedern nach -Y gedreht. |
| [`models/marder_anzug_fein.gd`](../models/marder_anzug_fein.gd) | models/marder_anzug_fein.gd Gelenklokale Schnittteile fuer den Schiffsmarder. Alle Profile und Schnittmuster in Millimetern. Die unveraenderten Grundformen und Ausruestungsteile kommen aus dem gemeinsamen Schnittmuster des urspruenglichen Anzugs. |
| [`models/marder_kopf.gd`](../models/marder_kopf.gd) | Schiffsmarder. Alle Gelenke behalten ihren lokalen Ursprung. Die anatomischen Hilfsfunktionen rechnen in Millimetern. Erst bei der Ausgabe an MeshKit wird in Meter umgerechnet. |
| [`models/marder_kopf_tier.gd`](../models/marder_kopf_tier.gd) | Schiffsmarder. Alle internen Formmasse in Millimetern. Die Gelenkkoordinaten bleiben unveraendert. |
| [`models/marder_tier.gd`](../models/marder_tier.gd) | models/marder_tier.gd Gelenklokale Koerperteile des Schiffsmarders. Die gemeinsame Ringflaeche laeuft lokal entlang +Z. Bei Gliedern bildet eine Drehung um X daraus -Y. |
| [`models/module_a.gd`](../models/module_a.gd) | Bergbare Schiffsmodule. Alle Masse in Metern. HBS: orange lackierter Maschinenbau, dunkler Stahl und Kupfer. Asterion: helle Keramikpanzerung, Petrol und tuerkises Licht. |
| [`models/module_b.gd`](../models/module_b.gd) | Bergbare Schiffsmodule und mechanische Schnittstellen. Flugrichtung -Z, Oberseite +Y. |
| [`models/mond_basis.gd`](../models/mond_basis.gd) |  |
| [`models/mond_innen.gd`](../models/mond_innen.gd) |  |
| [`models/mond_technik.gd`](../models/mond_technik.gd) |  |
| [`models/monde.gd`](../models/monde.gd) |  |
| [`models/neue_bord.gd`](../models/neue_bord.gd) | Bordgeräte, Werkstattausrüstung und bewegliche Einzelteile. Modellierung in Millimetern, Ausgabe in Metern. Alle Ursprünge bleiben in ihren mechanischen Einbaukoordinaten. +Y oben, Bedienseite -Z, Montagefläche normalerweise +Z. |
| [`models/neue_technik.gd`](../models/neue_technik.gd) | Bordtechnik und bewegliche Einzelteile. Meter, Montageflächen und mechanische Achsen in Einbaukoordinaten. Die Typenschilder verwenden den Zeichensatz des MeshKit. |
| [`models/nm_schalter.gd`](../models/nm_schalter.gd) | Gelber Schaltkasten: Bordgeraet nm_schaltkasten (world/bordgeraete.gd), im Landser fest an Luke und Rampe +Y oben, Bedienseite -Z, Wand +Z |
| [`models/norm.gd`](../models/norm.gd) | Normteile fuer Modulvarianten: Anschluesse und Haltelaschen genau dort, wo der Steckbrief (data/module.json) sie nennt. So passt jede Ausfuehrung einer Modulart an dieselben Leitungen und Halterungen. Benutzen: const N := preload("res://models/norm.gd") N.anschluesse(k, "pumpe")          alle Stutzen und Stopfbuchsen, sie reichen von der Dichtflaeche 0.12 m ins Modul hinein N.halter(k, "pumpe", farbe)        Laschen an allen Haltepunkten, 0.12 m gross, der Koerper muss sie beruehren Danach kein recenter(): Der Ursprung ist Teil der Norm. |
| [`models/np_nietplatten.gd`](../models/np_nietplatten.gd) | Rumpfsegment: Aussenplatten und Niete. Gerippe und Einbau: world/neu_rumpfsegment.gd Platte: Ursprung Mitte der Unterseite, +X laengs der Facette, +Y nach aussen, Z laengs des Rumpfs |
| [`models/orte.gd`](../models/orte.gd) |  |
| [`models/pruefstand.gd`](../models/pruefstand.gd) | Teile des Schneidpruefstands im Hangar (world/pruefstand.gd). Vorderseite zeigt nach -Z. |
| [`models/raetsel_bruch.gd`](../models/raetsel_bruch.gd) |  |
| [`models/raetsel_heck.gd`](../models/raetsel_heck.gd) |  |
| [`models/raetsel_turm.gd`](../models/raetsel_turm.gd) |  |
| [`models/riss_bergung.gd`](../models/riss_bergung.gd) |  |
| [`models/riss_geologe.gd`](../models/riss_geologe.gd) |  |
| [`models/riss_labor.gd`](../models/riss_labor.gd) |  |
| [`models/riss_tanker.gd`](../models/riss_tanker.gd) |  |
| [`models/riss_traeger.gd`](../models/riss_traeger.gd) |  |
| [`models/riss_vermesser.gd`](../models/riss_vermesser.gd) |  |
| [`models/rohrbruecken.gd`](../models/rohrbruecken.gd) | Bruecken und Uebergaenge fuer das Rohrbuendel in den Gaengen (models/ausstattung_b.gd, "rohrbuendel"). Alle Stuecke liegen laengs X, Mitte im Ursprung, Wandebene bei z = WAND. Sie passen an beiden Enden ans Buendel und aneinander. Laeuft der Strang gegen ein Hindernis, taucht er mit rohr_bogen in die Wand ab, geht im Hohlraum mit rohr_innen weiter, weicht mit rohr_steig nach oben aus und kommt mit rohr_bogen wieder heraus. _l: das besondere Ende liegt bei -X, _r: bei +X. |
| [`models/rucksack.gd`](../models/rucksack.gd) | Arbeitsrucksaecke. Schnittmasse in Millimetern. Alle Einzelteile behalten ihren lokalen Drehpunkt. -Z Kopf, +Z Schwanz, +Y vom Ruecken weg. |
| [`models/ruine_technik.gd`](../models/ruine_technik.gd) | Module und Leitungsbauteile nach KONZEPT_MODULE.md. Jeder Anschluss steht mit Lage und Richtung in data/module.json. Vorderseite -Z, Rueckwand +Z. Alle Koerper sind geschlossen und mindestens 2 cm dick, damit jeder Schnitt eine Schnittflaeche hat. |
| [`models/schiff_frachter.gd`](../models/schiff_frachter.gd) | Kleiner Bergungsfrachter K-47. +Y oben, Bug nach -Z. Der Arm hat seinen Ursprung im Drehlager. |
| [`models/schiff_greifer.gd`](../models/schiff_greifer.gd) | Beweglicher Bergungsgreifer HBS-9. Alle Koordinaten beziehen sich auf die jeweilige mechanische Achse. |
| [`models/schiff_innen.gd`](../models/schiff_innen.gd) | Frachtschiff-Innenausbau. Alle Konstruktionsmasse in Millimetern. Die fertigen Baugruppen werden auf ihr exaktes Einbaumass gebracht. |
| [`models/schiff_kreuz.gd`](../models/schiff_kreuz.gd) |  |
| [`models/schiff_laderaum.gd`](../models/schiff_laderaum.gd) |  |
| [`models/schiff_scheiben.gd`](../models/schiff_scheiben.gd) | Scheiben der Schiffe, Masse stehen im Namen (cm). |
| [`models/schiff_schlepper.gd`](../models/schiff_schlepper.gd) |  |
| [`models/seesack.gd`](../models/seesack.gd) | Seesaecke in drei Ausfuehrungen. +Y zeigt zum Hals, der Ursprung liegt in der Mitte. h_seesack_FORM: das Fundstueck (halb voll, fuer Kollision und Katalog). seesack_FORM_0 .. _4: schlaff bis prall. seesack_FORM_hals: der zugezogene Hals, Drehpunkt an der Schnur. seesack_FORM_gurt: ein Glied des Gurts, 1 m lang entlang Z. |
| [`models/sprung.gd`](../models/sprung.gd) | ASTERION - Sprunganlage eines schweren Frachters. Einbaukoordinaten in Metern. Vorderseite -Z, Hochachse +Y. Die Urspruenge sind mechanische Bezugspunkte und bleiben unveraendert. |
| [`models/sprung_kristall.gd`](../models/sprung_kristall.gd) | Kristallnetz des Sprungantriebs. Alle Montageachsen und Aussenmasse beziehen sich auf den Modellursprung. Statisch gegen MeshKit gegengelesen, ohne Ausfuehrung des Modellchecks. |
| [`models/unterschlupf.gd`](../models/unterschlupf.gd) |  |
| [`models/ut_batterie.gd`](../models/ut_batterie.gd) |  |
| [`models/ut_boote_a.gd`](../models/ut_boote_a.gd) | Kleine Arbeitsboote der Werft, Außenmodelle. Ursprung Mitte Rumpfunterkante, Bug -Z, Heck +Z. Maße intern in Millimetern. Außenhaut 10 mm, Fensterglas 4 mm. Alle Einbauten werden unmittelbar in diesem Baukasten erzeugt. Die Außenmaße beziehen sich auf das Boot einschließlich Anbauten. Statisch ausgearbeitet, ohne ausgeführten Modellcheck. |
| [`models/ut_boote_b.gd`](../models/ut_boote_b.gd) | Kleine Arbeitsboote der Werft, zweite Baureihe. Außenmodelle ohne Kabineneinrichtung. Der offene Fahrstand des Schleppers gehört zum außen montierten Arbeitsgerät. Maße intern in Millimetern, Ausgabe in Metern. Ursprung Mitte Rumpfunterkante, Bug -Z, Heck +Z, oben +Y. Rumpfhaut 10 mm, Fensterglas 4 mm, Rohrwand 5 mm. Statisch ausgearbeitet, ohne ausgeführten Modellcheck. Die Schleppersektionen sind nach den angegebenen Außenmaßen entworfen. |
| [`models/ut_boote_c.gd`](../models/ut_boote_c.gd) | CARGOCRAWLER – Außenmodelle der Privatyacht und der Händlerschiffe. Jedes Schiff ist ein einziges Modell aus getrennten Einzelkörpern. Ursprung mittig unter der Rumpfhaut, Bug -Z, Heck +Z, oben +Y. Die Baukoordinaten verwenden Meter. Die Spanten folgen den achteckigen Querschnitten der Schiffspläne. Bei den Händlern bleiben Laderaum und Verkaufsöffnung tatsächlich offen. Die großen Anbauten sind für die Gesamtansicht vereinfacht. |
| [`models/ut_dockkralle.gd`](../models/ut_dockkralle.gd) | ANSELM FREY — HANGARKRAN UND DOCKINGKRALLE Eine ausfahrbare Schwerlastklemme über dem Hangartor. Zwei parallele Deckenführungen tragen die querliegende Traverse. Die linke Backe ist fest, die rechte fährt auf der Querführung. Beide Backen besitzen einen eigenen drehbaren Anschluss. Koordinaten in Metern. +Y oben, -Z aus dem Hangar heraus, X quer zur Einflugrichtung. Einbauhierarchie in neutraler Stellung Schiene Traverse                 ( 0.00, -0.60,  0.00) Gelenk links           (-6.80, -1.20, -0.25) Backe fest           ( 0.00, -0.48,  0.00) Gelenk rechts          ( 6.80, -1.20,  0.25) Backe beweglich      ( 0.00, -0.48,  0.00) Die Gelenkverschiebung erfolgt im lokalen System der Traverse. Die Backen werden gemeinsam mit ihrem jeweiligen Gelenk versetzt. Lichte Öffnung bei parallelen Backen vollständig geöffnet     12.00 m rechte Gelenkachse        6.80 m geschlossene Stellung    -5.20 m nutzbarer Querhub        12.00 m Die Kontaktflächen der Beläge liegen jeweils 0.80 m von der lokalen Gelenkachse entfernt. Die Bewegungssteuerung, Halterungen, Kollisionsabfragen und beweglichen Versorgungsleitungen gehören in den Schiffsplan beziehungsweise in die Spiellogik. Alle Modellteile verwenden ausschließlich MeshKit. Keine externen Modelle, beweglichen Nodes oder Lichtknoten. |
| [`models/ut_feld_sprengstoff.gd`](../models/ut_feld_sprengstoff.gd) | Feldtechnik und Bergbauausrüstung der Werft. Werkstattmaße in Millimetern, Schnittstelle in Metern. Die Sprengausrüstung besteht ausschließlich aus äußeren Spielmodellen. |
| [`models/ut_fracht.gd`](../models/ut_fracht.gd) | Frachttechnik der Werft. Modellierung in Metern, Ursprung jeweils Mitte Standfläche. Containerlänge entlang X, Stirnseiten bei +/-X. Bleche, Beschläge und Schweißraupen sind getrennte geschlossene Körper. |
| [`models/ut_geruest_lampen.gd`](../models/ut_geruest_lampen.gd) | Gerüstbau, nachgerüstete Werkzeuge und Werftbeleuchtung. Werkstattmaße in Millimetern, Schnittstelle in Metern. Ursprung jeweils Mitte Standfläche. Bedienseite -Z. |
| [`models/ut_handel_a.gd`](../models/ut_handel_a.gd) | DER ALTEISENMANN Sortieren, prüfen, wiegen, verdichten und verkaufen. Nachgerüstete Handelstechnik eines alten Zweimann-Schrottkahns. Maße der Bauhilfen in Millimetern, Ausgabe in Metern. +Y oben, Bedienseite -Z, Montagefläche +Z. |
| [`models/ut_handel_b.gd`](../models/ut_handel_b.gd) | KOLONIALWAREN Ein kleiner, seit Jahrzehnten umgebauter fliegender Laden. Verblasste Stoffe, lackierte Stahlgestelle, Messingbeschläge, handbeschriftete Angebote und ausgesprochen entbehrliche Waren. Bauhilfen in Millimetern, Ausgabe in Metern. Ursprung Mitte Standfläche, Bedienseite -Z. |
| [`models/ut_instrumente.gd`](../models/ut_instrumente.gd) | Instrumente, Leitstände und kleine Mannschaftseinbauten. Werkstattmaße in Millimetern, Schnittstelle in Metern. Ursprung jeweils Mitte Standfläche. Bedienseite -Z, Montagefläche +Z. |
| [`models/ut_kabinen.gd`](../models/ut_kabinen.gd) | Einmannkabinen und Werkzeug für kleine Arbeitsboote. Baumaße in Millimetern, Ausgabe in Metern. Ursprung Mitte Standfläche, Bedienseite -Z, Montagefläche +Z. Beschläge, Bleche, Glasschalen und Leitungen sind einzelne Körper. |
| [`models/ut_o2_flasche_b.gd`](../models/ut_o2_flasche_b.gd) | SAUERSTOFFFLASCHE B — TKM 47 Eine alte Stationsflasche aus dem täglichen Verleih. Ursprünglich türkisblauer Schutzlack mit elfenbeinfarbener Schulter. Mehrfach nachlackiert, mit freiliegender Grundierung, blankem Stahl, abgeschürften Transportzonen und eingedrücktem Flaschenmantel. Die Lackschäden entstehen direkt auf der Oberfläche des Hohlkörpers. Dellen verformen Außenhaut und Innenhaut gemeinsam. Die Schulter läuft etwas steiler zum Flaschenhals zusammen. Die Modellierung verwendet die lokalen Maße der ursprünglichen o2_flasche aus abbau_kabine.gd mit dem Maßstabsfaktor 2. Außenmaß ungefähr 0,40 x 1,44 x 0,40 m. Ursprung wie beim Original in der Flaschenmitte. Boden Y = -0,720 m, Oberseite Y = +0,720 m. Bedienseite -Z, Ventilausgang +X. Eigenständiges Modell, ausschließlich mit MeshKit aufgebaut. |
| [`models/ut_pakete.gd`](../models/ut_pakete.gd) |  |
| [`models/ut_pakete_stoff.gd`](../models/ut_pakete_stoff.gd) |  |
| [`models/ut_pete.gd`](../models/ut_pete.gd) | PETE — Sonnige Aussichten seit 2178. Hochaufgelöste Konservendose mit gewickeltem Stoffetikett. Das Motiv folgt der Pixelvorlage aus tools/pixel_pete.py. Außenmaß: Ø 85 mm, Höhe einschließlich Falz 110 mm. Ursprung Mitte Boden, Hauptmotiv nach -Z, +Y oben. Die Konstruktion erfolgt intern in Millimetern. Erst das fertige Modell wird in Meter übertragen. Die Stoffbahn besitzt eine eigene Innen- und Außenseite, eingewebte Farbkanten, eine überlappende Abschlusskante, einzelne Stiche und einen leicht unregelmäßigen Gewebeverlauf. Gesicht und Buchstaben werden auf die Zylinderform gebogen. |
| [`models/ut_rohrrig.gd`](../models/ut_rohrrig.gd) | Nachgerüstete Rohrtragwerke für kleine Arbeitsboote. Konstruktionsmaße in Millimetern, Ausgabe in Metern. Rohrwand 5 mm. Flansche, Schellen, Laschen und Nähte sind eigene Körper. Ursprung jeweils Mitte Standfläche, Vorderseite -Z. |
| [`models/ut_schleim.gd`](../models/ut_schleim.gd) |  |
| [`models/ut_schweissen_arme.gd`](../models/ut_schweissen_arme.gd) | Schweißtechnik und Gelenkbaukasten der Werft. Werkstattmaße in Millimetern, Schnittstelle in Metern. Alle Einzelteile behalten ihre Gelenk- und Montageursprünge. |
| [`models/ut_seesaecke.gd`](../models/ut_seesaecke.gd) |  |
| [`models/ut_spielzeug.gd`](../models/ut_spielzeug.gd) | SPIELZEUG-SCHIFFE Zwei eigenständige Miniaturen aus der Spielzeugwerkstatt. Massive, durchgefärbte Spielzeugkörper mit geschlossenen Konturen. 01  GA-Arbeitsboot    Kleiner orangefarbener Hafenarbeiter 02  Modellschiff      Klassischer zweifarbiger Küstendampfer Konstruktionsmaße intern in Millimetern. Ausgabe in Metern, Gesamtlänge jeweils 300 mm. Ursprung Mitte Unterkante, Bug -Z, Oberseite +Y. Die Einzelkörper treffen sich an gemeinsamen Kontaktflächen. Sämtliche Aufbauten gehören zur festen Spielzeuggeometrie. |
| [`models/ut_spinne.gd`](../models/ut_spinne.gd) | DIE SPINNE Achtbeiniger Hüllenkrabbler aus der Bergungswerft. Geschraubte Panzerbleche, freiliegende Kabelbäume, zwei Auspuffrohre und unterschiedlich bestückte Suchaugen. Maße in Metern. +Y oben, -Z vorne. Montagehierarchie: ut_spinne_koerper ut_spinne_huefte       8 Instanzen ut_spinne_schenkel   8 Instanzen ut_spinne_schiene  8 Instanzen ut_spinne_kralle 8 Instanzen Alle beweglichen Modelle haben ihren Ursprung im Drehpunkt. Die Montage erfolgt ohne Spiegelung der Meshes. Die Geometrie des Körpers bleibt ein einziges Bauteil. Der Kontaktpunkt KRALLENKONTAKT liegt an der Schneide. Materialschäden und Haftkräfte gehören in die Spiellogik. |
| [`models/ut_stoffe.gd`](../models/ut_stoffe.gd) | Erde und Wasser für die Arbeits- und Handelsschiffe. Ausschließlich Geometrie. Zerfall, Pegeländerung, Strömung und Verschmelzen der Blasen übernimmt später das Spiel. Erde besteht aus verwachsenen, einzeln schneidbaren Körpern. Wasserblasen haben ihren Ursprung im Kugelmittelpunkt. Sichtrohre bleiben innen frei. Die gerade Strecke verläuft entlang X. Der Bogen verbindet die linke Stirnseite mit der oberen Stirnseite. Maße der Bauhilfen in Millimetern, Ausgabe in Metern. +Y oben, Vorderseite -Z, Montagefläche +Z. |
| [`models/ut_triebwerke.gd`](../models/ut_triebwerke.gd) | TRIEBWERKE DER ARBEITS- UND HANDELSSCHIFFE Sechs eigenständige Konstruktionen aus verschiedenen Werften. Ursprung jeweils Mitte der Anschlussfläche am Schiff, z = 0. Ausströmrichtung +Z, Oberseite +Y. Maße in Metern. 01  HBS       Sechserbank     Schwenkbare Rechteckdüsen 02  OSTRAVA   Dreikessel      Tiefe Klappendüsen 03  TKM       Walzwerk        Gepanzerter Plasmaschlitz 04  VEKTRA    Doppelstock     Tandem mit Stellgittern 05  KALVARI   Ofenwind        Glühender Schubventilator 06  HBS       Fernfahrer      Schräger Doppelauspuff Alle Glutkörper sind getrennte geometrische Teile. Die Engine übernimmt das eigentliche Leuchten. Keine Partikelsysteme, Lichtknoten oder beweglichen Nodes. Die dargestellten Klappen stehen in unterschiedlichen Arbeitslagen. Aufbau ausschließlich mit MeshKit. Keine externen Modelle. Das Dreiecksbudget ist auf 9000 je Modell ausgelegt. Die tatsächlichen Zahlen werden beim Bauen geprüft. |
| [`models/ut_triebwerke_b.gd`](../models/ut_triebwerke_b.gd) | HBS FERNFAHRER B Schräger Doppelauspuff mit freiliegendem Kühlgerippe. Überarbeitung des mittleren Verbindungsstücks. Drei übereinanderliegende Kühlpakete mit insgesamt 36 einzelnen Stahlrippen, zwei Verteilerbrücken, freiliegenden Kupferleitungen, verschraubten Kopfstücken und einem dunklen, kantigen Kern. Vorbild für die Form sind schwere, bodengebundene Kühlaggregate mit eng gestapelten Rippen und massiven Flanschverbindungen. Auspuffarme, Anschlussfläche, Neigung, Hitzeschutzbleche, Glutkörper, Schellen und äußere Verstrebungen entsprechen der ursprünglichen Ausführung des HBS Fernfahrer. Ursprung Mitte Anschlussfläche, Z = 0. Ausströmrichtung +Z, Oberseite +Y. Maße in Metern. Eigenständiges Modell, ausschließlich mit MeshKit aufgebaut. |
| [`models/ut_wasser.gd`](../models/ut_wasser.gd) | Wasserbehälter · Baureihe W Millimeter · Standfläche Y = 0 · Front -Z |
| [`models/ut_zurren.gd`](../models/ut_zurren.gd) | Zurr- und Anschlagtechnik für kleine Arbeitsboote. Baumaße in Millimetern, Ausgabe in Metern. Ursprung Mitte Standfläche. Containerlänge entlang X. Der gespannte Quergurt liegt in seiner lokalen XY-Ebene. Beim Einbau um 90 Grad um Y drehen, damit er quer zum Container läuft. |
| [`models/var_baureihe1.gd`](../models/var_baureihe1.gd) | Baureihe 1 — ASTERION / VEKTRA |
| [`models/var_baureihe9.gd`](../models/var_baureihe9.gd) | Baureihe 9 Die Anschlusskoordinaten bestimmen den Ursprung aller acht Varianten. |
| [`models/var_eigenbau.gd`](../models/var_eigenbau.gd) | Eigenbau – aus ausrangierten Haushaltsgeräten und Werkstattresten. Die Einbaulage wird ausschließlich durch die Modulnorm bestimmt. |
| [`models/var_haushalt.gd`](../models/var_haushalt.gd) | Ostrava Bordbedarf – Haushaltsgeraete fuer die private Kabine. Alle Masse beziehen sich auf den unveraenderten Modulursprung. |
| [`models/var_industrie.gd`](../models/var_industrie.gd) | HBS und TKM Schwerlast Austauschmodule fuer Werften, Erzfrachter und Bergbaustationen. Alle Masse beziehen sich auf das unveraenderliche Modulkoordinatensystem. |
| [`models/werft_aussen.gd`](../models/werft_aussen.gd) | Außenteile des Industriefrachters, Bauart Anselm. Maße in Metern. Lokale Drehkörper haben ihre Achse entlang Y. |
| [`models/werft_pulte.gd`](../models/werft_pulte.gd) |  |
| [`models/werft_technik.gd`](../models/werft_technik.gd) |  |
| [`models/wrack_bruch.gd`](../models/wrack_bruch.gd) |  |
| [`models/wrack_klein.gd`](../models/wrack_klein.gd) |  |
| [`models/wrack_technik.gd`](../models/wrack_technik.gd) | Bergungstechnik aus den Zwischenräumen der Anselm-Baureihe. Alle Maße in Metern. Lokale Vorderseite -Z, oben +Y. |

## Werkzeuge

| Datei | Kopfkommentar im Code |
|---|---|
| [`tools/abzweige.gd`](../tools/abzweige.gd) | Rohre vom Hauptstrang zu den Geraeten, fuer die Schiffe aus plan_risse.py und plan_bauart_a.py. Drei Schritte: godot --headless --path . -s tools/abzweige.gd -- ort=NAME messen     Geraete und Hindernisse nach .tmp/abzweig_NAME.json python tools/plan_abzweige.py NAME                                   Wege suchen, nach data/schiffe/NAME_rohre.json godot --headless --path . -s tools/abzweige.gd -- ort=NAME anlegen    Enden genau auf die Oberflaeche der Geraete ruecken |
| [`tools/abzweigprobe.gd`](../tools/abzweigprobe.gd) | Haengt jedes Geraet wirklich an seinem Rohr? godot --headless --fixed-fps 60 --path . -s tools/abzweigprobe.gd -- ort=NAME Jeden Abzweig kappen und wieder ganz machen: es darf nur das eine Geraet ausfallen (und was von ihm lebt). |
| [`tools/anschluesse.gd`](../tools/anschluesse.gd) | Rueckt die Anschluesse aus data/module.json auf die Oberflaeche ihrer Modelle: Strahl von aussen gegen die Anschlussrichtung. |
| [`tools/armprobe.gd`](../tools/armprobe.gd) | Greifarm mit echten Tasten: Pult ansehen, B, W und Leertaste, Maustaste, B. Bilder nach shots/. |
| [`tools/auftragprobe.gd`](../tools/auftragprobe.gd) | Auftraege der Haendler: godot --headless --path . -s tools/auftragprobe.gd -- ort=kraemer     (ort: ein Haendlerschiff) Erst die Regeln allein, dann ein ganzer Auftrag an der echten Waage. |
| [`tools/ausfuehrungsprobe.gd`](../tools/ausfuehrungsprobe.gd) | Wirken die Kennwerte der Ausfuehrungen? godot --headless --fixed-fps 60 --path . -s tools/ausfuehrungsprobe.gd -- ort=pruefschiff ausfuehrungen Setzt im Pruefschiff nacheinander jede Ausfuehrung in die Rechnung ein und misst nach. |
| [`tools/ausgangprobe.gd`](../tools/ausgangprobe.gd) | Wegfliegen fuehrt in den Orbit, F4 tut nichts mehr. godot --headless --fixed-fps 60 --path . -s tools/ausgangprobe.gd |
| [`tools/bake.gd`](../tools/bake.gd) |  |
| [`tools/bake_fels.gd`](../tools/bake_fels.gd) | Fels um den Unterschlupf: grosser Asteroid mit einem Stollen nach +X, geschnitten mit dem Schneider des Spiels. |
| [`tools/bake_frei.gd`](../tools/bake_frei.gd) | Backt ein Schaustück ohne Verbund-Prüfung (zu langsam für 300000 Dreiecke): -s tools/bake_frei.gd -- fr_schiff |
| [`tools/bake_open.gd`](../tools/bake_open.gd) | Offene Teile bekommen mehrere konvexe Formen (&lt;id>_form_0.res ...), damit man hinein- und hindurchkommt. |
| [`tools/bake_schiffe.gd`](../tools/bake_schiffe.gd) | Hoehlt die Aussenmodelle der Schiffe aus (world/ship_plans.gd) und backt sie als x_&lt;schiff>_&lt;teil>.res. Aufruf: -s tools/bake_schiffe.gd -- [schiff ...] |
| [`tools/bake_verbund.gd`](../tools/bake_verbund.gd) |  |
| [`tools/bake_wenden.gd`](../tools/bake_wenden.gd) | Dreht nach innen gestuelpte Koerper in gebackenen Modellen um. Der Schneider erkennt Material an der Aussenseite, ein umgestuelpter Koerper bliebe beim Schnitt hohl. Aufruf nach dem Backen: -s tools/bake_wenden.gd [-- id ...] |
| [`tools/bauzeichnung.py`](../tools/bauzeichnung.py) | Schnelle Arbeitszeichnung zum Bauplan, ohne Godot. |
| [`tools/beutelprobe.gd`](../tools/beutelprobe.gd) | Rucksack und Bergenetz pruefen: godot --path . -s tools/beutelprobe.gd -- [bilder=ORDNER] |
| [`tools/bilder_jpeg.py`](../tools/bilder_jpeg.py) | Alle Bilder eines Ordners in ein JPEG:  python tools/bilder_jpeg.py [ORDNER] [breite=320] [q=80] [einzeln] [ersetzen] |
| [`tools/bordprobe.gd`](../tools/bordprobe.gd) | Wirken die 18 Bordgeraete, und verlegt der Kabelschiesser wirklich Strom? godot --headless --fixed-fps 60 --path . -s tools/bordprobe.gd -- ort=pruefschiff plan=messe [bilder] bilder braucht eine Grafikkarte, Fotos nach .tmp/bord_*.png |
| [`tools/check.gd`](../tools/check.gd) |  |
| [`tools/codex_ersetzen.sh`](../tools/codex_ersetzen.sh) | codex_ersetzen.sh name: Codex (nur lesend) antwortet mit Ersetzungen fuer vorhandene Dateien unter models/. Alles oder nichts je Datei. |
| [`tools/codex_film.sh`](../tools/codex_film.sh) | Codex mit Bildern beauftragen: bash tools/codex_film.sh AUFTRAG ZIELDATEI bild.png ... |
| [`tools/codex_jenseits.py`](../tools/codex_jenseits.py) | Codex-Sitzung fuer die Schiffe, die von jenseits zurueckkamen: python tools/codex_jenseits.py AUFTRAG [bild ...] |
| [`tools/codex_job.sh`](../tools/codex_job.sh) | codex_job.sh name: Codex (nur lesend) liefert models/name.gd als Antwort, danach folgt die Pruefung. |
| [`tools/codex_plan.sh`](../tools/codex_plan.sh) | codex_plan.sh name ziel: Codex (nur lesend) liefert einen Plan als JSON-Antwort, gespeichert wird er in ziel. |
| [`tools/codex_raetsel.py`](../tools/codex_raetsel.py) | Eine einzige Codex-Sitzung fuer die Raetselraeume: python tools/codex_raetsel.py AUFTRAG [bild ...] |
| [`tools/codex_schiffe.py`](../tools/codex_schiffe.py) | Codex baut und berichtigt die Schiffe: python tools/codex_schiffe.py AUFTRAG [bild ...] \| AUFTRAG nur (vorhandene Antwort anwenden) |
| [`tools/codex_textur.sh`](../tools/codex_textur.sh) | codex_textur.sh [auftrag]: Codex (nur lesend) liefert tools/texturen.py. Ausgefuehrt wird es erst nach Durchsicht. |
| [`tools/cutplay.gd`](../tools/cutplay.gd) | Schnitte im echten Spiel mit festem Strahl: -s tools/cutplay.gd -- systeme\|waende\|rest [bild] Jeder Fall: Ziel, Strahlen aus frei gewaehlter Richtung ziehen, dann Ergebnis pruefen. |
| [`tools/cutshots.gd`](../tools/cutshots.gd) | Bilder von Schnitten: godot --path . -s tools/cutshots.gd Name: [Standort des Marders, Blickziele der Strahlbahn, Kamera, Kameraziel, Aufnahme nach s (ab Schnittende), Tiefe] |
| [`tools/datenprobe.gd`](../tools/datenprobe.gd) | Datenmodule finden, einsetzen, lesen: godot --path . -s tools/datenprobe.gd -- [ort=tanker] [bilder=ORDNER] Mit ort: liegt dort jedes Modul frei im Raum und laesst es sich einstecken? Ohne: der ganze Weg im Unterschlupf. |
| [`tools/debugprobe.gd`](../tools/debugprobe.gd) | F5-Menue: im Orbit oeffnen, durch Tippen filtern, mit Eingabe springen. Fehlende Bilder meldet es. godot [--headless] --path . -s tools/debugprobe.gd -- speicher=user://probe_f5.res [bilder=DATEI.jpg] |
| [`tools/doku.py`](../tools/doku.py) | Codereferenz aus den Skripten: python tools/doku.py  -> docs/CODE_REFERENZ.md |
| [`tools/doppelsuche.gd`](../tools/doppelsuche.gd) | Sucht, was beim Zerschneiden doppelt erscheint. Aendert nichts. godot --headless --path . -s tools/doppelsuche.gd -- ort=NAME [plan=NAME] \| orbit ort=N \| modelle     alles: bash tools/doppelsuche.sh WAND: ein Teil steckt im Material einer Raumwand, dort ist nichts ausgespart.   WANDWAND: zwei Waende im selben Raum. Netze und Lagen gehen nach .tmp/doppel, tools/doppelsuche.py sucht darin TEIL (steckt in einem anderen) und MODELL (doppelt in sich). |
| [`tools/doppelsuche.py`](../tools/doppelsuche.py) | Rechnet zu den Netzen aus tools/doppelsuche.gd, was worin steckt. Aufruf ueber tools/doppelsuche.sh. |
| [`tools/doppelsuche.sh`](../tools/doppelsuche.sh) | Sucht an allen Orten, was beim Schneiden doppelt erscheint, Ergebnis in .tmp/doppelt.txt:   bash tools/doppelsuche.sh [ort ... \| modelle] |
| [`tools/einbau.gd`](../tools/einbau.gd) | Was ist an einem Ort wirklich verbaut, und was ist es wert, wenn man es loest? Schreibt eine JSON-Zeile je Modell. godot --headless --fixed-fps 60 --path . -s tools/einbau.gd -- ort=NAME aus=DATEI.jsonl netze=ORDNER sichert dazu die im Code gebauten Teile (Schellen, Rohre, Spanten ...), je Sorte bis zu drei Groessen, fuer modulprobe.gd. fest/lose: Zahl der Teile. halter: Halterungen je Modul. abreissbar: Festigkeit steht in GRIP. geraet: haengt am Bordnetz. geloest: [Name, kg, Wert], nachdem ein fest verbautes Teil am Stueck geloest wurde. soll: [kg, Wert] aus data/module.json. |
| [`tools/einbauprobe.gd`](../tools/einbauprobe.gd) | Module ausbauen, tauschen und einsetzen: godot --headless --fixed-fps 60 --path . -s tools/einbauprobe.gd -- ort=pruefschiff plan=kutter tausch oder: ort=pruefschiff plan=eigner aufbau    (das eigene Schiff mit den fuenf Teilen in Gang bringen) |
| [`tools/eisbild.gd`](../tools/eisbild.gd) | Bilder vom Eis: Asteroid, Mond, Splitter und ein Splitter beim Zerfallen und Sublimieren:  godot --path . -s tools/eisbild.gd  -> .tmp/eis.png |
| [`tools/eisprobe.gd`](../tools/eisprobe.gd) | Eisregen am Eismond: Trifft er, schubst er nur wenig, schuetzt ein Schiff, reisst nichts ab? godot [--headless] --fixed-fps 60 --path . -s tools/eisprobe.gd -- [jung\|schneckenkatze] speicher=user://probe_e.res [bilder=DATEI.jpg] |
| [`tools/eistextur.py`](../tools/eistextur.py) | Textur fuer mattes, stilisiertes Eis: python tools/eistextur.py  -> assets/eis.png (1024 x 1024, nahtlos) |
| [`tools/env.sh`](../tools/env.sh) | Die Codex-App aktualisiert sich selbst, deshalb steht ihr Ordner nicht fest |
| [`tools/ergonomie.gd`](../tools/ergonomie.gd) | Misst die Bedienung des Schneiders mit dem echten Marder, ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/ergonomie.gd -- [anlauf ansetzen rasten unterwegs abbruch anzeige takt] anlauf: zielen, Maus stillhalten, rechte Taste druecken. Wie weit liegt der Schnitt neben dem Fadenkreuz von vorher? ansetzen: Maus ruht 10 cm neben einer Halterung. Rastet der Strahl ein und trennt sie? rasten: freier Zug quer an einer Halterung vorbei, verschieden schnell. Folgt der Strahl der Maus? unterwegs: Mausrad waehrend einer laufenden Form. Bleibt die Schnitttiefe? abbruch: linke Taste mitten in einer Form. Bleibt der Arm stehen, und geht danach die naechste Form? anzeige: stimmt "geht durch" beim freien Schneiden (Dicke am Blickstrahl) mit dem Weg des echten Strahls (ab Pfote) ueberein? takt: wie lange dauern die Formen? |
| [`tools/fackelbild.gd`](../tools/fackelbild.gd) | Fackel, beschienener Staub und Lichtspuren aus der Spielkamera -> .tmp/bild/fackel_N.jpg, dazu Bildzeiten mit und ohne Einbrand godot --path . --position -4000,0 --resolution 1280x720 -s tools/fackelbild.gd -- speicher=user://probe_fackel.res |
| [`tools/fangnetzprobe.gd`](../tools/fangnetzprobe.gd) | Fangnetz: Teile im Netz bleiben, Hereinfliegendes wird gefangen, zerschnittenes Netz gibt frei. godot --headless --fixed-fps 60 --path . -s tools/fangnetzprobe.gd -- ort=werftschiff |
| [`tools/feldprobe.gd`](../tools/feldprobe.gd) | Greiffeld: laeuft die Figur in der Luft? Start in HOEHE m ueber dem Boden, 1 s stehen, 3 s laufen, 1,5 s loslassen, dann mit 6 m/s zum Boden. godot --headless --fixed-fps 60 --path . -s tools/feldprobe.gd -- jung [ohnefeld] |
| [`tools/feuerprobe.gd`](../tools/feuerprobe.gd) | Feuer in Mikroschwerkraft: haelt es sich an seine Regeln? godot --headless --fixed-fps 60 --path . -s tools/feuerprobe.gd -- [bilder \| flammen] |
| [`tools/flimmerprobe.gd`](../tools/flimmerprobe.gd) | Modelle: Flaechen gleicher Richtung, verschiedener Farbe, naeher als 2.5 mm uebereinander (Z-Flimmern) godot --headless --path . -s tools/flimmerprobe.gd -- MODELL ... |
| [`tools/formprobe.gd`](../tools/formprobe.gd) | Liegt die Kollisionsform am sichtbaren Netz? Sonst schneidet der Strahl in die Luft davor. godot --headless --path . -s tools/formprobe.gd   (listet Teile, bei denen die Form im Mittel ueber 6 cm vor dem Netz liegt) |
| [`tools/formschnitt.gd`](../tools/formschnitt.gd) | Vorgezeichnete Formen quer ueber mehrere Teile: laeuft die Form bis zum Ende, und ist ueberall geschnitten, wo sie lag? godot --headless --fixed-fps 60 --path . -s tools/formschnitt.gd -- [fall] Bedient wird das echte Werkzeug: druecken, Blick ziehen, drehen, loslassen. Jeder Fall beginnt in einer frischen Welt. |
| [`tools/freischnitt.gd`](../tools/freischnitt.gd) | Freies Schneiden mit dem echten Marder rund um Luken und Tueren. godot --headless --fixed-fps 60 --path . -s tools/freischnitt.gd -- [teil=0/3] [versatz=1] [name] Geprueft: kein Bruchstueck groesser als sein Teil, nichts schwebt ohne Halt, keine unsichtbare Wand, nichts rast davon. |
| [`tools/funde.gd`](../tools/funde.gd) | Funde aus den Playtests als Pruefung, damit sie nicht wiederkommen. |
| [`tools/gestenfilm.gd`](../tools/gestenfilm.gd) | Einstecken als Bildfolge aus zwei Blicken: godot --path . -s tools/gestenfilm.gd -- [jung\|schneckenkatze] ziel=DATEI.png [kg=0.4] [teil=j_datapad] [fahrt] [raus] Prueft dabei je Bild, ob die Pfote am Teil bleibt, wie schnell sie sich bewegt und ob der Arm reicht. |
| [`tools/gestenpruef.gd`](../tools/gestenpruef.gd) | Rechnet player/stopfgeste.gd nach, ohne Spiel: godot --headless --path . -s tools/gestenpruef.gd Armlaenge, Freiraum zu Kopf, Brust und Sack, Tempo, Griff und Deckel, fuer alle Figuren, Richtungen, Lasten und Teilgroessen. |
| [`tools/haltprobe.gd`](../tools/haltprobe.gd) | Haelt die Pfote ein kleines Teil wirklich? Abstand Pfote zu Griffstelle im gezeichneten Bild, in Ruhe, in Fahrt, nach dem Rucksack und wenn mitten im Einstecken schon das naechste Teil gegriffen wird. godot --path . -s tools/haltprobe.gd -- [jung\|schneckenkatze] [orbit] |
| [`tools/handel_rechnen.py`](../tools/handel_rechnen.py) | Rechnet die Wirtschaft aus KONZEPT_HANDEL.md durch:   python tools/handel_rechnen.py |
| [`tools/handelbild.gd`](../tools/handelbild.gd) | Bilder von Haendlerschiffen: godot --path . -s tools/handelbild.gd -- ort=kontor bilder=ORDNER |
| [`tools/handelprobe.gd`](../tools/handelprobe.gd) | Laden und Automatik pruefen: godot --path . -s tools/handelprobe.gd -- ort=kontor [bilder=ORDNER] |
| [`tools/hangarprobe.gd`](../tools/hangarprobe.gd) | Spinne und Wasser am Stammplatz der Anselm Frey, im Orbit wie beim normalen Start, zwei Laeufe: godot --headless --fixed-fps 60 --path . -s tools/hangarprobe.gd -- speicher=user://probe_hangar.res neu [bild] godot --headless --fixed-fps 60 --path . -s tools/hangarprobe.gd -- speicher=user://probe_hangar.res lesen |
| [`tools/himmel_gen.py`](../tools/himmel_gen.py) |  |
| [`tools/huellen.gd`](../tools/huellen.gd) | Aussenansicht jedes betretbaren Schiffs als ein Netz, dazu seine Masse. So zieht es im Orbit vorbei, bis man hinkommt (orbit/huelle.gd). godot --headless --path . -s tools/huellen.gd [-- NAME ...]     nach jeder Aenderung an der Huelle eines Schiffs |
| [`tools/innen.gd`](../tools/innen.gd) | Innenaufnahmen: baut ein Schiff mit ort=NAME und stellt die Kamera in Plankoordinaten (x, y, s) auf. godot --path . --resolution 1920x1080 -s tools/innen.gd -- ort=lx_yacht speicher=user://probe.res von=0,-0.3,18.6 nach=0,0,23 bild=x.jpg fov=75 |
| [`tools/jenseits_pruefen.py`](../tools/jenseits_pruefen.py) | Einrichtung der Schiffe von jenseits: python tools/jenseits_pruefen.py [plan\|SCHIFF ...] |
| [`tools/jenseitsmasse.gd`](../tools/jenseitsmasse.gd) | Masse der Modelle fuer Schiffe von jenseits (jr_, jb_): Mitte und Groesse nach .tmp/jenseits/masse.json, dazu die Bildschirme |
| [`tools/jenseitsprobe.gd`](../tools/jenseitsprobe.gd) | Schiffe von jenseits: Rechner bedienen, Zuleitung flicken, Muster, Start. Mit Fenster und bilder=ORDNER ein Bogen der Rechner. godot [--headless] --path . -s tools/jenseitsprobe.gd -- ort=tanker_jenseits speicher=user://probe_j.res [bilder=ORDNER] |
| [`tools/kabelprobe.gd`](../tools/kabelprobe.gd) | Was kosten die Kabel, und bleiben sie heil?   godot --headless --path . -s tools/kabelprobe.gd Misst step() an drei Orten im Wrack, stoesst dann alle Kabel an und prueft, ob sie zur Ruhe kommen und nicht laenger werden. |
| [`tools/kartenpruefung.gd`](../tools/kartenpruefung.gd) | Prueft einen Ort: Was steht doppelt, was kennt der Schneider nicht, was steckt fast ganz in etwas anderem? godot --headless --path . -s tools/kartenpruefung.gd -- ort=NAME [plan=NAME]      alle Orte: bash tools/kartenpruefung.sh DOPPELT: gleiches Netz fast am gleichen Platz, oder zwei Teile mit gleichem Kasten. FREMD: sichtbar und fest, aber weder Wand noch Schneidteil noch Beute: Der Strahl geht hindurch oder prallt ab. INNEN: mindestens ein Drittel seiner Oberflaeche liegt in einem anderen Teil. |
| [`tools/kartenpruefung.sh`](../tools/kartenpruefung.sh) | Kartenpruefung ueber alle Orte oder die genannten, Ergebnis in .tmp/karte.txt:   bash tools/kartenpruefung.sh [ort ...] |
| [`tools/katalogprobe.gd`](../tools/katalogprobe.gd) | Teilekatalog pruefen: godot --path . -s tools/katalogprobe.gd -- [bilder=ORDNER] [ort=bauart_a] Prueft, ob jedes Geraet der Schiffe ein Blatt hat, ob Bedarf und Lieferung stimmen, ob Texte passen und ob Oeffnen und Schliessen das Spiel sauber anhaelt. |
| [`tools/knotenmass.gd`](../tools/knotenmass.gd) | Misst, wie oft sich der sichtbare Marder selbst durchdringt oder in die Wand taucht. Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/knotenmass.gd -- SZENE [ohnegefuehl] Szenen: landen schraeg drehen boden schacht kisten tragen wenden. Glieder zaehlen als Kapseln aus den gezeichneten Teilen. |
| [`tools/konzept_triebwerke.py`](../tools/konzept_triebwerke.py) | Konzeptblatt: sechs Triebwerkstypen (Sci-Fi, keine Raketenglocke, keine blauen Leuchtkreise). Aufruf: python tools/konzept_triebwerke.py [ziel.png] |
| [`tools/konzeptbild.gd`](../tools/konzeptbild.gd) | Bildtafel fuer Konzeptskizzen, ungebacken: je Entwurf von vorn, von hinten und aufgeschnitten -> .tmp/bild/ID.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/konzeptbild.gd -- kz_boote [id ...] |
| [`tools/konzepttafel.py`](../tools/konzepttafel.py) | Zwei Entwuerfe je Aufgabe untereinander mit Namen und Idee: python tools/konzepttafel.py AUSGABE ID "Titel" "Idee" [ID "Titel" "Idee" ...] |
| [`tools/kreisprobe.gd`](../tools/kreisprobe.gd) | Kreisschnitt wie von Hand: Koje, Wand mit offenem Kabelfach, Wassertank godot --headless --fixed-fps 60 --path . -s tools/kreisprobe.gd [-- bild] |
| [`tools/landserprobe.gd`](../tools/landserprobe.gd) | Landser: Luke und Rampe fahren mit Strom, Schalter in Reichweite, Durchgang frei, Zylinder ab, Kabel ab, Platte losnieten, Rampe zerschneiden godot --headless --fixed-fps 60 --path . -s tools/landserprobe.gd |
| [`tools/lastprobe.gd`](../tools/lastprobe.gd) | Rucksack von leer bis voll: Tempo, Bremsweg, Wende, Aufprall und wie weit der Beutel hinterherhinkt. godot --headless --fixed-fps 60 --path . -s tools/lastprobe.gd -- [jung\|schneckenkatze] Gang im Wrack, echter Rucksack mit fester Masse. |
| [`tools/lochprobe.gd`](../tools/lochprobe.gd) | Durch welche Oeffnung kommt welche Figur? Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/lochprobe.gd -- jung Loch: quadratische Oeffnung in einer Wand. Rohr: zwei Meter Schacht. Knick: Schacht mit rechtem Winkel. Sog: so starker Gegenzug, gegen den sie an einer Wand noch vorankommt. Druck: Kiste mit dieser Masse, die sie aus dem Weg schiebt. |
| [`tools/loesen.gd`](../tools/loesen.gd) | Fest verbaute Teile: sitzt etwas doppelt, und bleibt beim Zerschneiden und Loesen das Material gleich? godot --headless --fixed-fps 60 --path . -s tools/loesen.gd -- [ort=NAME] doppelt \| teile [name...] doppelt: zwei gleiche Teile am selben Platz, Teile ohne deutschen Namen. teile: von jeder Sorte eines durchschneiden, alle Bruchstuecke loesen, Rauminhalt und Groesse vergleichen. |
| [`tools/make_sky.py`](../tools/make_sky.py) |  |
| [`tools/marktbild.gd`](../tools/marktbild.gd) | Markt im Spiel: godot --path . -s tools/marktbild.gd -- ort=kraemer bilder=ORDNER [saat=7] Blaetter im Katalog, Preise an Waage und Kasse, Schlagzeile unterwegs. |
| [`tools/marktprobe.gd`](../tools/marktprobe.gd) | Wirtschaft ohne Spiel durchrechnen: godot --headless --path . -s tools/marktprobe.gd -- [tage=600] [saat=7] [zeitung] Bleiben Preise in Grenzen und in Bewegung, fahren die Boote verschieden, lohnt Handel, ohne dass man im Kreis reich wird? |
| [`tools/masse.gd`](../tools/masse.gd) | Schreibt Mitte und Groesse aller Modelle nach data/masse.json (fuer tools/plan_pruefen.py und die Auftraege an Codex). |
| [`tools/modellnaht.gd`](../tools/modellnaht.gd) | Schneidet jedes Modell in fuenf Ebenen mit dem echten Schneider und schreibt Netz und Stuecke fuer tools/modellnaht.py. godot --headless --path . -s tools/modellnaht.gd -- [0/3] [Modell ...]     Ausgabe: .tmp/modelle/NAME.bin |
| [`tools/modellnaht.py`](../tools/modellnaht.py) | Wertet die Schnitte aus tools/modellnaht.gd aus.   python tools/modellnaht.py [Modell ...] |
| [`tools/modulprobe.gd`](../tools/modulprobe.gd) | Schneidbarkeit jedes Modells, eine JSON-Zeile je Modell. Baut auf schnittprobe.gd auf (Schnittbahnen, Schneiden). godot --headless --path . -s tools/modulprobe.gd -- [teil/von] [id ...] aus=DATEI.jsonl Schon gepruefte Modelle in DATEI werden uebersprungen, ein abgebrochener Lauf geht also weiter. Luecken werden so gemessen, wie man sie sieht: Strahlen von aussen auf das Stueck. Trifft einer zuerst eine Rueckseite, blickt man dort durch ein Loch ins Innere. Ineinandersteckende geschlossene Koerper schlagen deshalb nicht an. loch0: am heilen Modell. loch: je Schnitt am schlechtesten Stueck, in Prozent der Strahlen. cm2: ungefaehre Lochflaeche. reihe=SCHNITT (quer, laengs, schraeg, ende): denselben Schnitt um -9 bis +9 mm verschoben. Zeigt, ob das Loch nur an einer genau getroffenen Flaeche entsteht oder ueberall. |
| [`tools/moduluebersicht.py`](../tools/moduluebersicht.py) | Fasst die Ergebnisse von modulprobe.gd, einbau.gd und formprobe.gd zu Tabellen zusammen. |
| [`tools/nachprobe.gd`](../tools/nachprobe.gd) | Nachgeruestete Schiffe: godot --headless --fixed-fps 60 --path . -s tools/nachprobe.gd -- ort=NAME Laeuft alles wie vorher, wirken Einstellungen, stehen die Ausfuehrungen da, leeren sich Tanks und Akkus? |
| [`tools/netzprobe.gd`](../tools/netzprobe.gd) | Schleppnetz: auswerfen, zuziehen, schleppen, zerschneiden, einpacken. godot [--headless] --fixed-fps 60 --path . -s tools/netzprobe.gd -- speicher=user://probe_n.res [bilder=DATEI.jpg] |
| [`tools/nietprobe.gd`](../tools/nietprobe.gd) | Rumpfsegment: Nieten halten, Nietreihe auftrennen loest die Platte, Platte zerschneiden, Geruest weg. Bild: .tmp/bild/segment.jpg godot --headless --fixed-fps 60 --path . -s tools/nietprobe.gd |
| [`tools/ortbau.gd`](../tools/ortbau.gd) | Baut einen Ort und meldet Aufbauzeit, Raeume, Teile und Fehler. godot --headless --fixed-fps 60 --path . -s tools/ortbau.gd -- ort=NAME |
| [`tools/ortbilder.gd`](../tools/ortbilder.gd) | Bilder fuer das F5-Menue: jeder Ort einmal von aussen und einmal von innen am Startpunkt -> assets/orte/NAME_a.jpg, NAME_i.jpg godot --path . --position -4000,0 --resolution 1024x576 -s tools/ortbilder.gd [-- neu NAME ...]   (ohne speicher=, sonst laedt er einen Stand) Vorhandene Bilder bleiben, ausser mit neu. Danach einmal --import. Wer einen Plan umbaut, nimmt ihn mit neu NAME wieder auf. |
| [`tools/ortprobe.gd`](../tools/ortprobe.gd) | Kommt man aus dem Orbit an Bord und wieder zurueck? Mit echtem Szenenwechsel: godot --headless --fixed-fps 60 --path . -s tools/ortprobe.gd [-- raetsel abbau] |
| [`tools/ortsregister.gd`](../tools/ortsregister.gd) | Zaehlt an einem Ort nach, was wirklich da ist, und schreibt es nach data/orte.json. Daraus zeichnet der Teilekatalog seine Ortsblaetter. Aufruf ueber bash tools/ortsregister.sh, das nur zaehlt, was sich geaendert hat. Von Hand: godot --headless --path . -s tools/ortsregister.gd -- liste              was veraltet ist, ohne ein Level zu bauen godot --headless --path . -s tools/ortsregister.gd -- ort=tanker [pruefen] ort=pruefschiff plan=raetsel zaehlt einen Plan, den main.gd noch nicht als Ort kennt |
| [`tools/ortsregister.sh`](../tools/ortsregister.sh) | Ortsregister nachziehen, ein Ort nach dem anderen: |
| [`tools/paketbild.gd`](../tools/paketbild.gd) | Verzurrte Fracht, gebacken, je Buendel von vorn und hinten -> .tmp/bild/paket_NAME.jpg godot --path . --position -4000,0 --resolution 960x720 -s tools/paketbild.gd |
| [`tools/parcoursprobe.gd`](../tools/parcoursprobe.gd) | Laeuft jede Figur ihren Weg im Bewegungsparcours bis ins Ziel? Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/parcoursprobe.gd -- [jung\|schneckenkatze] [weg=anzug\|jung\|schneckenkatze] [renn] [versatz=N] [bild=ORDNER] |
| [`tools/pixel_pete.py`](../tools/pixel_pete.py) | Pixelbild einer Dose 'Pete' (eigenes Etikett, erfundenes Maskottchen). Aufruf: python tools/pixel_pete.py [ziel.png] |
| [`tools/plan_abzweige.py`](../tools/plan_abzweige.py) | Rohre vom Hauptstrang zu jedem Geraet, siehe tools/abzweige.gd. |
| [`tools/plan_bauart_a.py`](../tools/plan_bauart_a.py) | Schreibt data/schiffe/bauart_a.json: den Bauplan des Frachters nach Bauart Anselm. |
| [`tools/plan_bergbau.py`](../tools/plan_bergbau.py) | Bergbauflotte: ein Grubenschiff mit allen neuen Bordgeraeten und fuenf weitere Ruempfe, nach denselben Regeln wie plan_risse.py. |
| [`tools/plan_haendler.py`](../tools/plan_haendler.py) | Zwei Haendlerschiffe: Alteisenmann (Schrotthaendler) und Kolonialwaren (fliegender Laden mit Ramsch). |
| [`tools/plan_kleinboote.py`](../tools/plan_kleinboote.py) | Kleine Utility-Boote: eine Kabine, viel Werkzeug, ein Container angeschnallt oder Platz fuer einen. Rostiger Lack, abgenutzt. |
| [`tools/plan_luxus.py`](../tools/plan_luxus.py) | Weisses ziviles Luxusschiff: breite Fluegel, Heckflossen, flache Turbinen, grosses Cockpit mit Glasfront, Kueche, zwei Schlafzimmer mit |
| [`tools/plan_pruefen.py`](../tools/plan_pruefen.py) | Prueft die Einrichtung eines Schiffs: python tools/plan_pruefen.py bauart_a |
| [`tools/plan_risse.py`](../tools/plan_risse.py) | Schreibt die Bauplaene der weiteren Schiffe nach data/schiffe und die Auftraege fuer ihre Einrichtung nach auftraege/. |
| [`tools/plan_rohrboote.py`](../tools/plan_rohrboote.py) | Drei kleine Rohrrig-Boote im Retrofit-Gerüstlook: nachträglich mit Rohr verstärkt, Containersattel und Mast aufgeschweißt. |
| [`tools/plan_stealth.py`](../tools/plan_stealth.py) | Nachtschwalbe: ziviles Stealth-Luxusschiff. Flacher Flügelrumpf, breites Cockpit mit Panoramafront, Flur mit zwei Schlafzimmern, |
| [`tools/plan_wrack.py`](../tools/plan_wrack.py) | Schreibt den Bauplan des Wracks der Anselm Frey nach data/schiffe/wrack.json:   python tools/plan_wrack.py |
| [`tools/play.gd`](../tools/play.gd) | Spieltest ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/play.gd -- rundkurs\|sprint\|bergen\|kabel |
| [`tools/posenbild.gd`](../tools/posenbild.gd) | Bilder der Figur in schwierigen Haltungen (mit Fenster): godot --fixed-fps 60 --path . -s tools/posenbild.gd -- ORDNER [pose ...] Je Pose drei Ansichten: ganze Figur, Schulter und Arme, Taille und Huefte. Waende sind unsichtbar. |
| [`tools/postprobe.gd`](../tools/postprobe.gd) | Leute und Papiere pruefen: godot --headless --path . -s tools/postprobe.gd [-- lesen=TAGE] [saat=7] |
| [`tools/pressprobe.gd`](../tools/pressprobe.gd) | Laderampe im Landser: leer schliessen, Leichtes im Weg, Schwaches zerquetschen, Hartes klemmt, Figur klemmt, wieder oeffnen godot --headless --fixed-fps 60 --path . -s tools/pressprobe.gd [-- bild] |
| [`tools/pruefprobe.gd`](../tools/pruefprobe.gd) | Prueft das Pruefschiff im Spiel: godot --headless --fixed-fps 60 --path . -s tools/pruefprobe.gd -- ort=pruefschiff [bau\|netz\|leitungen\|module\|wege] ... bau: Laeuft alles, sitzen Leitungen am Modell? leitungen: jede einzeln durchschneiden, das Richtige muss ausfallen, danach flicken. module: jedes Modul und Bauteil durchschneiden, jedes muss in geschlossene Teile zerfallen. wege: Raeume und Zwischenraum begehbar? |
| [`tools/raeume_story.py`](../tools/raeume_story.py) | Acht Raetselraeume fuer den Storymodus, jeder mit einer anderen Art Hindernis. Gezeichnet von tools/raumriss.py. |
| [`tools/ragdollmass.gd`](../tools/ragdollmass.gd) | Misst, wie ruhig sich der Marder bewegt. Ohne Fenster, fester Zeitschritt: godot --headless --fixed-fps 60 --path . -s tools/ragdollmass.gd -- [slalom wand schacht kisten aufprall greifen] Taille: Winkel zwischen Brust und Becken (Beugen, Seite, Verdrehen) und Zittern (Aenderung der Relativdrehung je Tick). Pfoten: Sprung = Pfotentempo gegen die Schulter ueber 12 m/s im freien oder schwingenden Zustand. |
| [`tools/railgunprobe.gd`](../tools/railgunprobe.gd) | Railgun der Abbaustation: uebernehmen, bewegte Ziele halten und treffen, Blech durchschlagen, nachladen, eigenes Schiff schonen. godot --headless --fixed-fps 60 --path . -s tools/railgunprobe.gd -- ort=abbau      mit Fenster und "bild" auch ein Bild |
| [`tools/raumriss.gd`](../tools/raumriss.gd) | Zeichnet einzelne Raeume als aufgeschnittene Kaesten aus den Modellen des Spiels. Gebraucht von tools/raumriss.py, das die Raeume beschreibt und die Blaetter setzt:   godot --path . -s tools/raumriss.gd -- .tmp/zeichnung/raeume_in.json Teile: m Modell, b Quader, r Rohr, k Kugel, f Figur. Farben, Normalen und Tiefe wie bei tools/zeichnung.gd. |
| [`tools/raumriss.py`](../tools/raumriss.py) | Risse der Raetselraeume fuer den Storymodus: ein Blatt je Raum, dazu eine Uebersicht. |
| [`tools/riss_story.py`](../tools/riss_story.py) | Risszeichnungen zur Geschichte der Anselm Frey, massstaeblich aus den Bauplaenen.   python tools/riss_story.py |
| [`tools/rissprobe.gd`](../tools/rissprobe.gd) | Schnitte in Rosttuer und Huellenplatte, danach Netze und Zerlegung in .tmp/riss/NAME.* ablegen. godot --headless --fixed-fps 60 --path . -s tools/rissprobe.gd -- fall=tuer\|rechteck\|schwert\|zwei\|huelle aus=NAME [alt] tuer: Kreis mit dem echten Werkzeug. Die anderen Faelle rufen Cutter.schneiden wie das Sprengzeug. Auswertung: python tools/rissprobe.py NAME |
| [`tools/rissprobe.py`](../tools/rissprobe.py) | Zaehlt Spalte nach einem Schnitt. Eingabe: .tmp/riss/NAME.zerlegung von tools/rissprobe.gd. |
| [`tools/rohrprobe.gd`](../tools/rohrprobe.gd) | Endet ein Rohr im Nichts? Prueft jedes Ende von Bordnetz-Leitungen und Rohrbuendeln: dort muss ein Anschluss sein, also ein Geraet, ein weiteres Rohr oder eine Durchfuehrung. godot --headless --fixed-fps 60 --path . -s tools/rohrprobe.gd -- [ort=NAME] [alles] |
| [`tools/rucksackprobe.gd`](../tools/rucksackprobe.gd) | Rucksack an der Figur: Sitz, Schwingen, Einstecken, Gewicht. godot --path . -s tools/rucksackprobe.gd -- [jung\|schneckenkatze] [bilder=ORDNER] |
| [`tools/schaltprobe.gd`](../tools/schaltprobe.gd) | Schaltkasten im Landser: lose finden, anbringen, zwischen Verteiler und Magnetgreifer verkabeln, mit B kippen, Stand laden godot --headless --fixed-fps 60 --path . -s tools/schaltprobe.gd |
| [`tools/schiffbild.gd`](../tools/schiffbild.gd) | Ein Schiff von allen Seiten und jeder Raum von innen, je Schiff ein Bogen: .tmp/bild/NAME.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/schiffbild.gd -- NAME ...     (ohne speicher=) |
| [`tools/schiffe.gd`](../tools/schiffe.gd) | Schiffe: fliegen, anhalten, an Bord gehen, Pult und Greifarm, Ladung, Weiterflug, Schaden. godot --headless --fixed-fps 60 --path . -s tools/schiffe.gd -- flug\|bord\|arm\|schaden [schiff] |
| [`tools/schiffpruef.gd`](../tools/schiffpruef.gd) |  |
| [`tools/schiffpruef.py`](../tools/schiffpruef.py) |  |
| [`tools/schiffpruef.sh`](../tools/schiffpruef.sh) | schiffpruef.sh NAME ...: ein neu gebautes Schiff laden, vermessen, zerschneiden und aufnehmen. Ergebnis kurz, Bilder in .tmp/bild |
| [`tools/schnittorte.gd`](../tools/schnittorte.gd) | Schneider an schwierigen Stellen im Wrack: Ecken, Kanten, Stoesse, Loecher neben Loechern, Rohrboegen, Drehendes. godot --headless --fixed-fps 60 --path . -s tools/schnittorte.gd -- waende\|huelle\|technik\|loses\|marder [fall] |
| [`tools/schnittprobe.gd`](../tools/schnittprobe.gd) | Haertetest fuer den Schneider ohne Spielwelt: jedes Modell wird auf neun Arten zerschnitten, danach wird nachgemessen. godot --headless --path . -s tools/schnittprobe.gd -- [teil/von] [id ...] [laut] [fall=laengs] "rohr" und "bogen" als id pruefen ein gerades und ein gebogenes Rohr, wie sie im Spiel entstehen. "offen" zaehlt jede Huelle einzeln und schlaegt auch an, wenn Koerper heil ineinander stecken. Verlaesslich ist "Deckel". Gemessen wird je Schnitt: faellt etwas ab, bleibt das Volumen erhalten, sind die Stuecke geschlossen (Summe aller Flaechenvektoren = 0), passt die Kollisionsform zum Netz. |
| [`tools/seesackprobe.gd`](../tools/seesackprobe.gd) | Seesaecke: Umwerfen, Fuellen, Gewicht, Nachschwingen, Mitnehmen. Mit bilder=DATEI.png dazu leer, halb und voll nebeneinander. godot [--headless] --fixed-fps 60 --path . -s tools/seesackprobe.gd -- [jung\|schneckenkatze] speicher=user://probe.res [bilder=DATEI.png] |
| [`tools/server.sh`](../tools/server.sh) | Spieltests auf der Google-VM "rust-build" (8 Kerne) statt auf dem eigenen Rechner. |
| [`tools/sheet.gd`](../tools/sheet.gd) | Rendert einen Kontaktbogen: godot --path . -s tools/sheet.gd -- models/datei.gd ausgabe.png spalten [id ...] |
| [`tools/shots.gd`](../tools/shots.gd) | Bilder und Bildrate an festen Orten: godot --path . -s tools/shots.gd -- [namen...] |
| [`tools/speicherprobe.gd`](../tools/speicherprobe.gd) | Uebersteht der Spielstand das Beenden? Zwei Laeufe hintereinander, dazwischen ist das Spiel wirklich aus: godot --headless --fixed-fps 60 --path . -s tools/speicherprobe.gd -- speicher=user://probe.res neu schreiben [im=kontor] godot --headless --fixed-fps 60 --path . -s tools/speicherprobe.gd -- speicher=user://probe.res lesen |
| [`tools/spinnenprobe.gd`](../tools/spinnenprobe.gd) | Spinne: stehen, laufen, Wand hinauf, aufsitzen, abspringen. Mit Fenster auch Bilder: .tmp/bild/spinne.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/spinnenprobe.gd |
| [`tools/spinnenschnitt.gd`](../tools/spinnenschnitt.gd) | Spinne zerschneiden: Bein fuer Bein am Schenkel, Reiter sitzt godot --headless --fixed-fps 60 --path . -s tools/spinnenschnitt.gd |
| [`tools/splash_bild.py`](../tools/splash_bild.py) | Konzept-Splashscreen: treibende Sauerstoffflasche vor rostigen Paneelen, lose Kabel nah an der Kamera. python tools/splash_bild.py [ziel.png] |
| [`tools/sprengprobe.gd`](../tools/sprengprobe.gd) | Sprengen auf der Abbaustation: Rohre ins Bohrloch, Kappe, Sprengung (Zuender-Kurbeln selbst nicht gespielt). godot --headless --fixed-fps 60 --path . -s tools/sprengprobe.gd -- ort=abbau |
| [`tools/standprobe.gd`](../tools/standprobe.gd) | Ueberleben Schnitte den Ortswechsel? godot --headless --fixed-fps 60 --path . -s tools/standprobe.gd [-- orbit] Wrack: Loch und Schlitz in der Wand, feste Teile zerschnitten und geloest, Kabel, Halterung, geflickte Leitung. Dann zweimal weg und zurueck. |
| [`tools/stasenprobe.gd`](../tools/stasenprobe.gd) | Stasefeld der Abbaustation: Anstoss, Schnitt und Bruchstuecke mit und ohne Feld. godot --headless --fixed-fps 60 --path . -s tools/stasenprobe.gd -- ort=abbau |
| [`tools/steckbriefe.py`](../tools/steckbriefe.py) | Steckbriefe aller Modularten nach data/module.json:   python tools/steckbriefe.py |
| [`tools/stellprobe.gd`](../tools/stellprobe.gd) | Prueft die Einstellungen: godot --headless --fixed-fps 60 --path . -s tools/stellprobe.gd -- ort=pruefschiff [ruhe strom hitze druck platzen vorrat akku abgang pult wirkung tempo] Vorspulen: `lauf(s)` rechnet s Sekunden Waerme und Verbrauch, ohne auf die Welt zu warten. |
| [`tools/stoffprobe.gd`](../tools/stoffprobe.gd) | Stofftexturen im Vergleich, oben ohne, unten mit:  godot --path . -s tools/stoffprobe.gd   -> .tmp/stoffe.png [Modell, Texturgroesse, Bildhoehe in m] |
| [`tools/stoffprobe2.gd`](../tools/stoffprobe2.gd) | Erde zerbroeselt beim Schnitt. Wasser: tools/wasserprobe.gd godot --headless --fixed-fps 60 --path . -s tools/stoffprobe2.gd -- ort=werftschiff |
| [`tools/strahlbild.gd`](../tools/strahlbild.gd) | Bilder der Triebwerksstrahlen (mit Fenster starten): godot --path . -s tools/strahlbild.gd -- [haupt steuer marder druck zuenden] Legt shots/strahl_NAME.png an. |
| [`tools/strahlformen.gd`](../tools/strahlformen.gd) | Welche Modelle trifft der Schneidstrahl nicht genau? Listet Gruende, Ergebnis steht in KOLLISION.md. godot --headless --path . -s tools/strahlformen.gd |
| [`tools/strahlschiff.gd`](../tools/strahlschiff.gd) | Bilder der brennenden Schiffstriebwerke (mit Fenster): godot --path . -s tools/strahlschiff.gd Zuenden ueber das Brueckenpult, dann Bilder von hinten: kurz nach dem Zuenden, voller Schub, nach dem Abschalten. |
| [`tools/szene.gd`](../tools/szene.gd) | Szenische Bilder: baut ein Schiff, tauscht den Himmel, stellt eine Kamera ausserhalb auf und speichert JPG. godot --path . --resolution 1920x1080 -s tools/szene.gd -- ort=pruefschiff plan=kb_packesel speicher=user://probe.res bild=ziel.jpg himmel=glut dist=1.4 yaw=35 nick=12 hoehe=0.3 Ohne himmel= bleibt der Himmel des Spiels. |
| [`tools/test_cut.gd`](../tools/test_cut.gd) | Netz-Schneider ohne Welt: jedes Modell in zufaelligen Winkeln durchtrennen. -s tools/test_cut.gd -- id [id ...] |
| [`tools/test_move.gd`](../tools/test_move.gd) | Bewegungstest ohne Fenster, mit festem Zeitschritt: godot --headless --fixed-fps 60 --path . -s tools/test_move.gd -- NAME |
| [`tools/tests.sh`](../tools/tests.sh) | Alle Bewegungstests, je drei gleichzeitig |
| [`tools/texturen.py`](../tools/texturen.py) |  |
| [`tools/touchprobe.gd`](../tools/touchprobe.gd) | Laesst sich die Figur mit den Fingern steuern? Echte Touch-Ereignisse im Bewegungsparcours und im Werftschiff. godot --headless --fixed-fps 60 --path . -s tools/touchprobe.gd |
| [`tools/truemmerprobe.gd`](../tools/truemmerprobe.gd) | Rutschen Truemmer nach dem Schnitt durch Flaechen? godot --headless --fixed-fps 60 --path . -s tools/truemmerprobe.gd -- [ort=NAME] [zahl=40] [tempo=3] [teil=0/2] [name=...] Von jeder Sorte ein Teil mitten durchschneiden, die Stuecke anstossen und 2,5 s verfolgen. Bei jedem Schritt laeuft ein Strahl vom alten zum neuen Schwerpunkt: Trifft er etwas Festes, ist das Stueck hindurch. TAUCHT: Eine sichtbare Ecke steckt spaeter als eine halbe Sekunde nach dem Schnitt mehr als 3 cm tief in etwas Festem. GEBOREN: steckt schon beim Entstehen in etwas Festem. DURCH: hat eine Flaeche durchquert. WEG: schneller als 12 m/s. |
| [`tools/tuerprobe.gd`](../tools/tuerprobe.gd) | Schiebetueren der Yacht: schliessen, bei Naehe oeffnen, ohne Naehe wieder schliessen.  godot --headless --fixed-fps 60 --path . -s tools/tuerprobe.gd -- ort=lx_yacht |
| [`tools/ueberlappung.gd`](../tools/ueberlappung.gd) | Schneiden, wo Teile ineinanderstecken. godot --headless --fixed-fps 60 --path . -s tools/ueberlappung.gd -- [ort=NAME] [teil=0/3] paare \| kunst \| wand paare: verbaute Teile, die sich durchdringen, je Sortenpaar einmal mit einer Ebene mitten durch die Ueberlappung kunst: zwei lose Teile absichtlich ineinander, auch exakt deckungsgleich und buendig wand:  Kreis durch eine Wand samt allem, was in ihr steckt Geprueft: kein Stueck liegt danach auf beiden Seiten, der Inhalt bleibt gleich, nichts rast davon. |
| [`tools/ut_masse.py`](../tools/ut_masse.py) | Masse der Werftbauteile ut_... und Steckbriefe einiger Arten, kurz als Text fuer Codex. |
| [`tools/varianten_auftrag.py`](../tools/varianten_auftrag.py) | Schreibt die Codex-Auftraege fuer die Modulvarianten: python tools/varianten_auftrag.py |
| [`tools/variantenprobe.gd`](../tools/variantenprobe.gd) | Passt eine Modulvariante wirklich an die Stelle des Standardmodells? godot --headless --path . -s tools/variantenprobe.gd -- models/var_LINIE.gd [weitere ...] Prueft: Aussenmass, jeder Anschluss liegt auf der Oberflaeche und ist frei, jeder Haltepunkt liegt am Koerper, nichts schwebt frei, Faecher der Akkubank leer, Bildschirm des Rechners frei. |
| [`tools/verbund.gd`](../tools/verbund.gd) | Doppelwand am Netz selbst gerechnet, ohne Spielwelt:   godot --headless --path . -s tools/verbund.gd Doppelwand: zwei Platten mit 15 cm Luft, in die vordere wird ein Quadrat gestanzt, der Strahl endet im Hohlraum. Es muss herausfallen, die hintere Platte bleibt heil. Mit Steg dazwischen ebenso, ausser der Steg steht im Quadrat. |
| [`tools/vergleich.gd`](../tools/vergleich.gd) | Vorher-nachher-Bild je Modell (mit Fenster starten). Oben das heile Modell, unten in der Mitte durchgeschnitten und auseinandergezogen, jedes Stueck in eigener Farbe. Links der alte Stand aus dem Ordner alt, rechts assets/meshes. godot --path . -s tools/vergleich.gd -- alt=.tmp/vorher bilder=docs/vergleich MODELL ... |
| [`tools/wasserbild.gd`](../tools/wasserbild.gd) | Bildfolge Wasser: Ruhe, Stoss, Aufspalten -> .tmp/bild/wasser.jpg, dazu Zeiten godot --path . --position -4000,0 --resolution 960x540 -s tools/wasserbild.gd -- [ort] |
| [`tools/wasserkosten.gd`](../tools/wasserkosten.gd) | Was kostet Wasser je Bild? Ohne, ruhig, bewegt. Mit Fenster: godot --path . --position 0,0 --resolution 1280x720 -s tools/wasserkosten.gd -- [ort] |
| [`tools/web_bauen.sh`](../tools/web_bauen.sh) | Webversion nach web/ bauen:   bash tools/web_bauen.sh |
| [`tools/web_pakete.gd`](../tools/web_pakete.gd) | Packt die Schiffsmodelle fuer die Webversion in zwei etwa gleich grosse Pakete (GitHub nimmt hoechstens 100 MB je Datei). godot --headless --path . -s tools/web_pakete.gd -- web |
| [`tools/wegprobe.gd`](../tools/wegprobe.gd) | Kommt jede Figur ueberall hin? Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/wegprobe.gd -- ort=wrack masse         ab welcher Dicke ist welcher Raum erreichbar godot --headless --fixed-fps 60 --path . -s tools/wegprobe.gd -- ort=wrack flug jung      die Figur fliegt wirklich durch alle Raeume |
| [`tools/wrackprobe.gd`](../tools/wrackprobe.gd) | Prueft das Wrack der Anselm Frey: Strom, Wasser, Treibstoff, Halt und Zwischenraeume. godot --headless --fixed-fps 60 --path . -s tools/wrackprobe.gd -- strom\|wasser\|sprit\|probeschnitt\|halt\|gang |
| [`tools/zangenbild.gd`](../tools/zangenbild.gd) | Zange eines neuen Schiffs offen, halb und geschlossen: .tmp/bild/zange_NAME.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/zangenbild.gd -- neu_nahtfalter |
| [`tools/zangenprobe.gd`](../tools/zangenprobe.gd) |  |
| [`tools/zeichnung.gd`](../tools/zeichnung.gd) | Risszeichnungen: baut die Schiffe genau wie im Spiel (Werft), bricht sie auf und gibt Farbe, Normalen und Tiefe fuer tools/zeichnung.py aus.   godot --path . -s tools/zeichnung.gd -- blatt1\|blatt2\|blatt3\|blatt4\|blatt5 [Massstab] [ansicht ...] |
| [`tools/zeichnung.py`](../tools/zeichnung.py) | Macht aus den Durchgaengen von tools/zeichnung.gd die beschrifteten Risszeichnungen. |
| [`tools/zentralprobe.gd`](../tools/zentralprobe.gd) | Zentralcomputer pruefen: godot --path . -s tools/zentralprobe.gd -- ort=pruefschiff [bilder=ORDNER] |
| [`tools/zielprobe.gd`](../tools/zielprobe.gd) | Was kostet das Zielen je Tick? godot --headless --fixed-fps 60 --path . -s tools/zielprobe.gd [-- orbit] Vergleicht ausserdem an vielen Stellen im Wrack, ob die Vorauswahl dasselbe findet wie die Suche ueber alles. |

# Codereferenz

Erzeugt von `tools/doku.py`, nicht von Hand ändern. Kommentare sind wörtlich aus dem Code übernommen. Funktionen mit führendem `_` gelten als intern und fehlen hier. Erklärungen stehen in [CODE.md](CODE.md).

## Hauptszene und Oberfläche

### `auftrag.gd`

[Quelltext](../auftrag.gd) · 155 Zeilen · Basis `RefCounted`

> Auftraege der Haendler: Fehlt am Ziel der naechsten Fahrt etwas, sucht der Laden eine feste Zahl davon und zahlt einen Zuschlag. Regeln in KONZEPT_HANDEL.md, die Saetze der Haendler stehen in data/markt.json ("auftrag", Platzhalter). - Ein Auftrag je Haendler. Er haengt einfach da, man muss ihn nicht annehmen. Verkauft wird wie immer auf der Waage. - Jedes passende Stueck wird normal bezahlt. Ist die Zahl voll, kommt ZUSCHLAG auf alles, was dafuer abgegeben wurde. - Was im selben Laden gekauft wurde, zaehlt nicht. Sonst liesse sich im Kreis verkaufen. - Jeder erfuellte Auftrag erhoeht, was man anschreiben lassen darf. Alles Veraenderliche liegt in Markt.stand.auftraege und wird damit mitgespeichert.

| Funktion | Kommentar im Code |
|---|---|
| [`static laufen() -> String`](../auftrag.gd#L30) | Nach jedem Schritt des Markts aufrufen. Liefert einen Satz, wenn ein neuer Auftrag dazukam, sonst "". |
| [`static offen(h: String) -> Dictionary`](../auftrag.gd#L65) | Der offene Auftrag eines Haendlers, leer: gerade keiner |
| [`static fertig(h: String) -> int`](../auftrag.gd#L69) |  |
| [`static kredit(h: String) -> int`](../auftrag.gd#L73) |  |
| [`static was(h: String) -> String`](../auftrag.gd#L78) | "5 x Elektronik" |
| [`static noch(h: String) -> String`](../auftrag.gd#L83) |  |
| [`static kurz(h: String) -> String`](../auftrag.gd#L88) |  |
| [`static satz(h: String) -> String`](../auftrag.gd#L94) | Was der Haendler selbst dazu schreibt |
| [`static sucht(g: String) -> Array`](../auftrag.gd#L104) | Haendler, die diese Warengruppe gerade suchen |
| [`static gekauft(h: String, id: String) -> void`](../auftrag.gd#L109) | Im Laden gekauft: zaehlt dort nicht mehr |
| [`static vorschau(h: String, teile: Array) -> Dictionary`](../auftrag.gd#L117) | teile: [[Gruppe, Modell, Preis]]. Rechnet nur: {zaehlt, ertrag, voll, plus} |
| [`static liefern(h: String, teile: Array) -> int`](../auftrag.gd#L138) | Verkauft. -> Zuschlag, wenn der Auftrag damit voll ist, sonst 0 |

### `automat.gd`

[Quelltext](../automat.gd) · 762 Zeilen · Basis `CanvasLayer`

> Automatik: Fuehler melden, der Automatikrechner schaltet nach Regeln, grosse Anzeigen zeigen Programme. Konzept: KONZEPT_AUTOMATIK.md - Ein Fuehler zaehlt nur mit Strom und Signal. Eine Regel wirkt nur, wohin das Kabel des Automatikrechners reicht. - Eine Regel schaltet, wenn ihre Bedingung eintritt, und auf Wunsch zurueck, wenn sie endet. Wer dazwischen von Hand verstellt, behaelt recht. - Zwischen zwei Schaltungen derselben Regel liegen mindestens fuenf Sekunden, damit nichts flattert. - Programme und Texte der Anzeigen sind gewoehnliche Einstellungen: verstellbar am Gehaeuse, am Zentralcomputer und durch Regeln.

| Funktion | Kommentar im Code |
|---|---|
| [`regel(wenn: String, ist: int, geraet: String, key: String, wert: int, zurueck := true) -> Dictionary`](../automat.gd#L105) |  |
| [`messen(g: Netz.Geraet) -> Array`](../automat.gd#L116) | Was misst dieser Fuehler gerade? 0 bis 1, dazu ab wann er meldet. |
| [`quellen() -> Array`](../automat.gd#L170) |  |
| [`quelle_name(q: String) -> String`](../automat.gd#L177) |  |
| [`bedingungen(q: String) -> Array`](../automat.gd#L181) |  |
| [`trifft(q: String, ist: int) -> Variant`](../automat.gd#L186) | Tritt die Bedingung zu? null: Die Quelle antwortet nicht. |
| [`ziele() -> Array`](../automat.gd#L224) | Alles, was sich schalten laesst: [Geraet, Schluessel, Titel, Stufen] |
| [`ziel(r: Dictionary) -> Array`](../automat.gd#L238) |  |
| [`erreichbar(g: Netz.Geraet) -> bool`](../automat.gd#L245) |  |
| [`neu() -> void`](../automat.gd#L549) |  |
| [`auf(g: Netz.Geraet) -> void`](../automat.gd#L555) |  |
| [`zu() -> void`](../automat.gd#L567) |  |
| [`drehen(d: int) -> void`](../automat.gd#L582) | Felder einer Regel: Quelle, Bedingung, Geraet, Stufe, danach |
| [`umschalten() -> void`](../automat.gd#L631) |  |
| [`taste(k: Key, echo := false) -> void`](../automat.gd#L642) |  |

### `automatikraum.gd`

[Quelltext](../automatikraum.gd) · 103 Zeilen · Basis `RefCounted`

> Eine Automatik an beliebigem Ort im Level: Rechner, Fuehler, Warnleuchte und Tueren, die nach Regeln schalten (automat.gd). Braucht ein Zusatznetz (world/zusatznetz.gd) fuer Kabel und Schleuse. Beispiel fuer Ort E, Tuer schliesst bei Bewegung: var z := Zusatznetz.neu(self) var tuer := z.schleuse("e_tuer", "e_strom", mitte, achse, "bug_auto", "Tür Automatikraum") z.kabel("ANSCHLUSS_MIT_STROM", "e_strom", [Punkte]) var a := Automatikraum.neu(self, z, "bug_auto", "e_strom") a.rechner("e_rechner", Transform)                       die Bedienseite zeigt nach -Z a.fuehler("e_fuehler", "fuehler_bewegung", Transform, [Punkte vom Rechner zum Fuehler]) a.tuer(tuer, [Punkte vom Rechner zur Tuer]) a.regel("e_fuehler", 0, "e_tuer", "Tür", 0)             wenn er meldet, dann zu, danach wieder auf ... alles davon vor sight.setup() und cutter.setup() z.anschliessen()                                        nach _netz() a.anschliessen()                                        gleich danach main.gd legt automat.gd dann von selbst an, weil ein Automatikrechner im Bordnetz steht.

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(l: Level, z: Zusatznetz, raum_: String, strom_: String) -> RefCounted`](../automatikraum.gd#L28) |  |
| [`rechner(name_: String, xf: Transform3D) -> void`](../automatikraum.gd#L38) |  |
| [`fuehler(name_: String, art: String, xf: Transform3D, weg: Array) -> void`](../automatikraum.gd#L44) | weg: vom Rechner zum Fuehler. Ein Stromkabel und ein Datenkabel liegen nebeneinander, jedes laesst sich einzeln kappen. |
| [`leuchte(name_: String, xf: Transform3D, weg: Array) -> void`](../automatikraum.gd#L50) |  |
| [`tuer(t: Zusatznetz.Teil, weg: Array) -> void`](../automatikraum.gd#L57) | Die Schleuse bekommt ihr Signal vom Rechner. Ohne Signal bleibt sie, wie sie ist. |
| [`regel(wenn: String, ist: int, geraet: String, key: String, wert: int, zurueck := true) -> void`](../automatikraum.gd#L63) | ist: 0 meldet, 1 ist still. key und wert: Einstellung des Geraets und ihre Stufe. |
| [`anschliessen() -> void`](../automatikraum.gd#L78) |  |

### `bildschirm.gd`

[Quelltext](../bildschirm.gd) · 147 Zeilen · Basis `Node`

> Ein Bildschirm in der Welt, vor den die Kamera faehrt: Glas aufs Modell setzen, davorfahren, Maus und Tasten aufs Glas umrechnen. Benutzt vom Teilekatalog (katalog.gd) und vom Zentralcomputer (zentrale.gd). Die Welt laeuft dabei weiter.

**Signale:** `taste(k: Key, echo: bool)`, `zeichen(t: String)`, `abgerissen`

| Funktion | Kommentar im Code |
|---|---|
| [`scheibe(modell: MeshInstance3D, masse: Array) -> MeshInstance3D`](../bildschirm.gd#L35) | Glasscheibe vor den Bildschirm eines Modells setzen. masse: [Mitte des Glases, Neigung in Grad, Groesse], Vorderseite nach -Z. |
| [`einpassen(g: MeshInstance3D) -> void`](../bildschirm.gd#L52) | Bildpunkte so waehlen, dass die Schrift auf jedem Glas gleich hoch ist. |
| [`hin(g: MeshInstance3D) -> void`](../bildschirm.gd#L57) |  |
| [`weg() -> void`](../bildschirm.gd#L71) |  |
| [`punkt(at: Vector2) -> Vector2`](../bildschirm.gd#L133) | Mausort im Fenster -> Bildpunkt auf dem Glas |
| [`fenster(at: Vector2) -> Vector2`](../bildschirm.gd#L144) | Bildpunkt auf dem Glas -> Mausort im Fenster (fuer Proben) |

### `datenleser.gd`

[Quelltext](../datenleser.gd) · 205 Zeilen · Basis `Node3D`

> Datenmodule: lose Steckkassetten mit Notizen zum Unterschlupf und zum Werkzeug. Inhalt in data/datenmodule.json. Man findet sie an vielen Orten, traegt sie in der Pfote oder im Rucksack zum Modulleser in der Werkstatt des Unterschlupfs und laesst sie davor los (oder drueckt B). Eingesetzt sind sie lesbar (katalog.gd, Gruppe Datenmodule) und wirken dauerhaft. Was steckt, steht in Ausruestung.hat und reist und speichert damit wie jede Aufruestung. Verloren geht keines: Was weder steckt noch mitgetragen wird, liegt beim naechsten Besuch wieder an seinem Platz.

| Funktion | Kommentar im Code |
|---|---|
| [`static alle() -> Array`](../datenleser.gd#L28) |  |
| [`static eintrag(id: String) -> Dictionary`](../datenleser.gd#L34) |  |
| [`static steckt(id: String) -> bool`](../datenleser.gd#L41) |  |
| [`bereit() -> bool`](../datenleser.gd#L134) | Haelt die Pfote gerade ein Modul vor den Leser? |
| [`bedienen() -> void`](../datenleser.gd#L149) | Taste B am Leser: erst was im Rucksack steckt, sonst lesen. |
| [`einsetzen(l: Loot) -> void`](../datenleser.gd#L165) |  |

### `debugmenue.gd`

[Quelltext](../debugmenue.gd) · 291 Zeilen · Basis `CanvasLayer`

> Debug-Menue auf F5: alle Orte und alle Schiffsplaene (auch Entwuerfe) als Bilderraster im Stil der Figurenauswahl (player/auswahl.gd). Karten Kante an Kante, nur Bild und Name. Die gewaehlte zeigt sich von innen. Pfeiltasten oder Maus, Eingabe springt, Tippen filtert, F5 oder Esc schliesst. Bilder macht tools/ortbilder.gd. Gebraucht wird nur haupt.wechseln(ziel) und haupt.ORTE.

| Funktion | Kommentar im Code |
|---|---|
| [`static ziele(orte: Array) -> Array[String]`](../debugmenue.gd#L26) | Alle Orte und dahinter alle Plaene, auch fuer tools/ortbilder.gd |
| [`static titel(n: String) -> String`](../debugmenue.gd#L58) |  |

### `einstellpult.gd` · Einstellpult

[Quelltext](../einstellpult.gd) · 175 Zeilen · Basis `CanvasLayer`

> Einstellungen eines Moduls, Taste B am Gehaeuse. Am Zentralcomputer uebernimmt zentrale.gd, die Geraeteauswahl hier ist nur der Ersatz ohne ihn. Die Welt laeuft weiter: Wer waehrenddessen gestossen wird oder wegtreibt, laesst das Pult los.

| Funktion | Kommentar im Code |
|---|---|
| [`auf(g: Netz.Geraet) -> void`](../einstellpult.gd#L32) |  |
| [`zu() -> void`](../einstellpult.gd#L48) |  |
| [`geraet() -> Netz.Geraet`](../einstellpult.gd#L53) |  |
| [`ist_fern() -> bool`](../einstellpult.gd#L57) |  |
| [`taste(k: Key, echo := false) -> bool`](../einstellpult.gd#L103) |  |

### `hud.gd` · Hud

[Quelltext](../hud.gd) · 258 Zeilen · Basis `Control`

> Schlichte Anzeige: Fadenkreuz, Ziel, vier Gliedmassen, Tempo, Bergeliste.

| Funktion | Kommentar im Code |
|---|---|
| [`say(t: String, sec := 3.0) -> void`](../hud.gd#L38) |  |

### `katalog.gd`

[Quelltext](../katalog.gd) · 1435 Zeilen · Basis `CanvasLayer`

> Teilekatalog (Taste Tab): Datenblaetter aller Module mit Funktion, gezeichnet aus den echten Modellen. Inhalt steht in data/katalog.json. Wer beim Aufschlagen ein Modul ansieht, landet gleich auf dessen Blatt. Waehrend man liest, steht das Spiel. Dieselben Seiten laufen auf Bildschirmen in der Welt (Wandanzeigen, Verwaltungscomputer). Dort liest man mit Taste B, und die Welt laeuft weiter.

| Funktion | Kommentar im Code |
|---|---|
| [`datenmodul(id: String) -> void`](../katalog.gd#L247) | Eingesetzt: Blatt anlegen, beim Grundriss auch das des Unterschlupfs |
| [`im_blick() -> int`](../katalog.gd#L263) | Welches Blatt gehoert zu dem, was der Marder gerade ansieht oder traegt? -1: keines. |
| [`modell_im_blick() -> String`](../katalog.gd#L267) |  |
| [`ding_im_blick() -> Node`](../katalog.gd#L274) |  |
| [`nummer(modell: String) -> int`](../katalog.gd#L291) |  |
| [`auf(k := -1, modell := "") -> void`](../katalog.gd#L299) |  |
| [`zu() -> void`](../katalog.gd#L323) |  |
| [`schirm_auf(n: Node3D) -> void`](../katalog.gd#L444) | Am Bildschirm lesen: Die Kamera faehrt davor, der Marder haelt sich fest, die Welt laeuft weiter. |
| [`im_visier(o: Vector3, d: Vector3) -> Dictionary`](../katalog.gd#L467) | Faellt der Blick aufs Glas einer Wandanzeige, gilt sie als Pult, auch wenn ein anderes naeher steht. |
| [`taste(k: Key, echo := false) -> bool`](../katalog.gd#L517) |  |
| [`blaettern(d: int) -> void`](../katalog.gd#L548) |  |
| [`ausfuehrung(d: int) -> void`](../katalog.gd#L559) | Naechste oder vorige Ausfuehrung desselben Moduls. |
| [`springen(d: int) -> void`](../katalog.gd#L586) | Zum Anfang der naechsten oder vorigen Gruppe. |

### `laden.gd`

[Quelltext](../laden.gd) · 617 Zeilen · Basis `Node3D`

> Offenes Warenhaus auf einem Haendlerschiff. Regeln in KONZEPT_HANDEL.md, Preise in data/handel.json, Ware im Bauplan ("ware"). - Alles Ausgestellte ist echt. Man nimmt es aus dem Regal, traegt es herum oder steckt es ein. Zurueckgelegt ist zurueckgelegt. - Die Kasse zeigt, was man bei sich hat. B bezahlt. - Wer ohne Bezahlen geht, laesst anschreiben. Ab einer Grenze verkauft der Laden nichts mehr, bis das Buch leer ist. - Auf der Schwingwaage verkauft man. Sie misst die Masse, der Bildschirm begruendet den Preis.

| Funktion | Kommentar im Code |
|---|---|
| [`preis(id: String) -> int`](../laden.gd#L75) |  |
| [`preis_von(l: Loot) -> int`](../laden.gd#L80) | Gebrauchtes ist billiger, bringt beim Wiederverkauf aber auch nur den kleineren Wert. |
| [`zettel() -> Array[Loot]`](../laden.gd#L153) | Alles Unbezahlte, was nicht mehr an seinem Platz liegt. |
| [`summe(z: Array[Loot]) -> int`](../laden.gd#L161) |  |
| [`gesucht() -> Array`](../laden.gd#L171) |  |
| [`auszug(n: int) -> Array`](../laden.gd#L176) | Verschiedene Waren mit Preis, teure zuerst. |
| [`werbung() -> Array`](../laden.gd#L186) |  |
| [`verlassen() -> void`](../laden.gd#L242) | Der Ort wechselt: Was man unbezahlt bei sich hat, steht im Buch. |
| [`gruppe(l: Loot) -> String`](../laden.gd#L257) |  |
| [`schaetzen(l: Loot, schon := {}) -> Array`](../laden.gd#L262) | Was zahlt der Laden dafuer, und warum? [Betrag, Zeilen] |
| [`bedienen(g: Netz.Geraet) -> void`](../laden.gd#L383) | Taste B an Kasse oder Waage. |

### `main.gd`

[Quelltext](../main.gd) · 879 Zeilen · Basis `Node3D`

> Hauptszene: baut Welt, Spieler, Kamera und Anzeige auf und uebersetzt Eingaben in Absichten.

| Funktion | Kommentar im Code |
|---|---|
| [`wechseln(ziel: String) -> void`](../main.gd#L256) |  |
| [`beenden() -> void`](../main.gd#L274) | Schliessen ist ein Ortswechsel an denselben Ort: Speicher.tor() schreibt danach und macht zu, statt neu aufzubauen. |
| [`operate() -> void`](../main.gd#L417) | Pult bedienen: Autopilot schalten oder den Greifarm uebernehmen. |
| [`use() -> void`](../main.gd#L534) |  |
| [`flare(dir: Vector3) -> void`](../main.gd#L555) | Magnesiumfackel werfen: der Rueckstoss ist klein, aber da. |
| [`strength(n: Node3D) -> float`](../main.gd#L567) |  |
| [`netzpreis(l: Loot) -> int`](../main.gd#L849) |  |

### `markt.gd`

[Quelltext](../markt.gd) · 390 Zeilen · Basis `RefCounted`

> Simulierte Wirtschaft: vier Handelsziele stellen her und verbrauchen, drei Haendlertypen fahren mit ihren Booten dazwischen. Daraus entstehen Preise und Schlagzeilen. Zahlen und Texte stehen in data/markt.json, Regeln in KONZEPT_HANDEL.md. - Gerechnet wird in Tagen, ein Tag dauert TAG Sekunden Spielzeit. Der Teilekatalog treibt die Uhr an, im Katalog steht sie. - Lage 1,0 heisst normal, darueber ist etwas knapp und teuer, darunter gibt es zu viel davon. - Ein Haendler kauft fuer das Ziel ein, zu dem sein Boot als Naechstes faehrt. Was es mitbringt, wird bei ihm billiger. - Der Spieler kann nicht zu den Zielen reisen. bei in markt.json legt nur Sektor und Entfernung fest. - Nachrichten brauchen Zeit: Je weiter weg ein Ziel ist, desto aelter ist, was man darueber weiss. Alles Veraenderliche liegt in stand, damit es sich speichern laesst.

| Funktion | Kommentar im Code |
|---|---|
| [`static daten() -> Dictionary`](../markt.gd#L27) |  |
| [`static ziele() -> Dictionary`](../markt.gd#L33) |  |
| [`static neu(saat: int) -> void`](../markt.gd#L47) | Neue Wirtschaft. Gleiche Saat, gleicher Verlauf. |
| [`static laufen(dt: float) -> String`](../markt.gd#L68) | Liefert die Schlagzeile, die gerade eingetroffen ist, sonst "". |
| [`static heute() -> int`](../markt.gd#L81) |  |
| [`static lage(z: String, g: String) -> float`](../markt.gd#L127) | Wie es wirklich steht: 1 normal, hoeher ist knapp |
| [`static bekannt(z: String, g: String) -> float`](../markt.gd#L132) | Was man hier davon weiss |
| [`static alter(z: String) -> int`](../markt.gd#L138) | So viele Tage ist die letzte Nachricht von dort alt |
| [`static an(h: String, g: String) -> float`](../markt.gd#L143) | Ankauf: Der Haendler zahlt, was er am naechsten Ziel dafuer bekommt. |
| [`static vk(h: String, g: String) -> float`](../markt.gd#L153) | Verkauf: billig, wenn sein Boot gerade viel davon gebracht hat |
| [`static einfrieren(h: String) -> void`](../markt.gd#L162) |  |
| [`static fuer(h: String) -> String`](../markt.gd#L172) | Fuer welches Ziel kauft dieser Haendler gerade ein? |
| [`static geliefert(h: String, g: String, n: int) -> void`](../markt.gd#L181) | Der Spieler hat einem Haendler etwas verkauft: Es faehrt mit dem naechsten Boot mit. |
| [`static ort(z: String) -> String`](../markt.gd#L190) |  |
| [`static sektor(bei: String) -> String`](../markt.gd#L196) |  |
| [`static tage(a: String, b: String) -> float`](../markt.gd#L216) | Reisetage zwischen zwei Koerpern, sie wandern auf ihren Bahnen |
| [`static schlagzeilen(n := 60) -> Array`](../markt.gd#L372) | Was hier schon angekommen ist, das Neueste zuerst |
| [`static fahrplan(h: String) -> String`](../markt.gd#L380) | Eine Zeile dazu, wo das Boot ist |

### `marktblatt.gd`

[Quelltext](../marktblatt.gd) · 254 Zeilen · Basis `RefCounted`

> Blaetter der Gruppe Markt im Teilekatalog: die Zeitung, vier Handelsziele und die Boote der drei Haendler. Gerechnet wird in markt.gd, hier wird nur gemalt. k ist der Katalog, von ihm kommen Schriften und Felder.

| Funktion | Kommentar im Code |
|---|---|
| [`static blaetter() -> Array`](../marktblatt.gd#L11) |  |
| [`static ungelesen() -> int`](../marktblatt.gd#L22) | Schlagzeilen seit dem letzten Lesen |
| [`static malen(k: Node, g: Control, was: String, ink: Color, matt: Color, fein: Color) -> void`](../marktblatt.gd#L38) |  |
| [`static spalte(k: Node, g: Control, was: String, at: Vector2, w: float, ink: Color, matt: Color) -> float`](../marktblatt.gd#L197) |  |

### `post.gd`

[Quelltext](../post.gd) · 222 Zeilen · Basis `RefCounted`

> Leute und Schriftstuecke zum Markt: Zettel, Briefe, Aushaenge und Lieferscheine. Texte in data/post.json, Regeln in KONZEPT_WIRTSCHAFT.md. - Gerechnet wird nur in markt.gd. Hier wird gelesen, was dort geschieht, und jemand schreibt etwas dazu. - echo: Antwort auf ein Ereignis des Markts, so viele Tage spaeter, wie die Nachricht unterwegs ist. - alltag: eigene kleine Ereignisse in drei Schritten (vorher, dann, danach). wirkt: aendert einen Ankaufspreis, solange es dauert. - faeden: Geschichten in festen Schritten. Lieferscheine gehoeren zu Fahrten, die es wirklich gab. Jedes Papier ist ein Eintrag wie in data/papiere.json, der Teilekatalog legt es aus und zeigt es. Alles Veraenderliche liegt in Markt.stand.post und wird damit mitgespeichert.

| Funktion | Kommentar im Code |
|---|---|
| [`static daten() -> Dictionary`](../post.gd#L19) |  |
| [`static laufen() -> void`](../post.gd#L38) | Nach jedem Schritt des Markts aufrufen, holt versaeumte Tage nach. |
| [`static faktor(h: String, g: String) -> float`](../post.gd#L109) | Faktor auf den Ankauf eines Haendlers, von markt.gd gefragt. Legt nichts an, sonst riefen sich beide im Kreis. |
| [`static laufschrift(h: String) -> Array`](../post.gd#L119) | Was die Laufschrift dieses Haendlers gerade ausserdem sagt |
| [`static papiere() -> Array`](../post.gd#L214) |  |
| [`static hier(ort: String, gelesen: Array) -> Array`](../post.gd#L220) | Was davon gerade an einem Ort liegt: die neuesten, die man noch nicht gelesen hat. |

### `rucksack.gd`

[Quelltext](../rucksack.gd) · 874 Zeilen · Basis `CanvasLayer`

> Der Turnbeutel als Rucksack. Regeln in KONZEPT_HANDEL.md. T  steckt ein, was man traegt oder ansieht. Ohne beides: Beutel ab- und wieder aufsetzen. C  oeffnet ihn: Der Inhalt schwebt vor der Kamera, Mausrad waehlt, Linksklick nimmt heraus. Die Welt laeuft weiter. Er bleibt ein echter Koerper: Eine Feder haelt ihn auf dem Ruecken, sein Gewicht bremst, und er bleibt an engen Stellen haengen.

| Funktion | Kommentar im Code |
|---|---|
| [`static nass(l: Loot) -> Dictionary`](../rucksack.gd#L78) | Ein Gegenstand als Daten: genug, um ihn woanders gleich wieder zu bauen. Wasserstand von Tank, Duese und Eis, world/wasserwerk.gd |
| [`static als_daten(l: Loot) -> Dictionary`](../rucksack.gd#L86) |  |
| [`static aus_daten(d: Dictionary) -> Loot`](../rucksack.gd#L91) |  |
| [`static gestell() -> bool`](../rucksack.gd#L113) |  |
| [`gestell_nehmen(l: Loot) -> void`](../rucksack.gd#L118) | An der Kasse bezahlt: Das Gestell kommt auf den Ruecken, der Beutel haengt darin. |
| [`packen() -> void`](../rucksack.gd#L133) | Beim Verlassen eines Orts: Beutel samt Inhalt und das, was der Marder gerade traegt. |
| [`masse(l: Loot) -> Array`](../rucksack.gd#L193) | Groesse in Feldern und wie viele sich stapeln. Abgeschnittenes wird gemessen, nicht nachgeschlagen. |
| [`felder() -> int`](../rucksack.gd#L255) |  |
| [`hindernis(l: Loot) -> String`](../rucksack.gd#L260) | Warum passt es nicht? Leer: es passt. |
| [`einstecken(l: Loot) -> bool`](../rucksack.gd#L282) |  |
| [`herausnehmen(i := wahl) -> Loot`](../rucksack.gd#L349) | Das gewaehlte Teil kommt in die Pfote. |
| [`entnehmen(id: String, at: Vector3) -> Loot`](../rucksack.gd#L373) | Ein bestimmtes Teil herausgeben, ohne es in die Pfote zu nehmen (Datenmodule am Leser). null: nicht dabei |
| [`ausschuetten(at: Vector3, v: Vector3) -> void`](../rucksack.gd#L392) | Alles fliegt heraus, etwa wenn es bei offenem Beutel kracht. |
| [`leeren(fort: Callable) -> void`](../rucksack.gd#L404) | Verkauft: alles entfernen, wofuer weg(l) wahr ist. |
| [`ladung() -> float`](../rucksack.gd#L424) |  |
| [`aufsetzen(l: Loot) -> void`](../rucksack.gd#L434) |  |
| [`absetzen(in_die_pfote := true) -> void`](../rucksack.gd#L463) |  |
| [`katalog_offen() -> bool`](../rucksack.gd#L633) |  |
| [`waehlen(d: int) -> void`](../rucksack.gd#L637) |  |
| [`taste(k: Key) -> bool`](../rucksack.gd#L670) |  |
| [`oeffnen() -> void`](../rucksack.gd#L702) |  |
| [`zu() -> void`](../rucksack.gd#L708) |  |

### `seesaecke.gd`

[Quelltext](../seesaecke.gd) · 352 Zeilen · Basis `Node`

> Seesaecke: zusaetzliche Last neben dem Rucksack, hoechstens einer je Seite. Angelegt von rucksack.gd, laeuft an jedem Ort mit. N   mit einem Teil in der Pfote oder im Blick: hinein. Seesack im Blick oder in der Pfote: umwerfen. Sonst kommt heraus, was zuletzt hineinkam. Ist er leer, nimmt man ihn ab. Umschalt+N wirft den zuletzt umgeworfenen samt Inhalt ab. Es gibt keine Grenze fuers Gewicht: 12 Felder, Teile bis 0,8 m. Was drin ist, bremst (Player.beladen) und zerrt am Gurt.

| Funktion | Kommentar im Code |
|---|---|
| [`hinstellen(form: String, at: Vector3) -> Seesack`](../seesaecke.gd#L23) |  |
| [`getragen() -> Array[Seesack]`](../seesaecke.gd#L40) |  |
| [`packen(gep: Dictionary) -> Dictionary`](../seesaecke.gd#L59) |  |
| [`auspacken(gep: Dictionary) -> void`](../seesaecke.gd#L72) |  |
| [`einstecken(l: Loot) -> bool`](../seesaecke.gd#L183) |  |
| [`herausholen(s: Seesack) -> Loot`](../seesaecke.gd#L258) | Der Oberste zuerst |
| [`von(l: Variant) -> Seesack`](../seesaecke.gd#L288) |  |
| [`umwerfen(s: Seesack) -> bool`](../seesaecke.gd#L295) |  |
| [`abwerfen(in_die_pfote: bool) -> void`](../seesaecke.gd#L312) |  |
| [`taste(umschalt := false) -> void`](../seesaecke.gd#L332) |  |

### `speicher.gd` · Speicher

[Quelltext](../speicher.gd) · 117 Zeilen · Basis `RefCounted`

> Der Spielstand auf der Festplatte: user://spielstand.res. Gespeichert wird bei jedem Ortswechsel und beim Beenden, geladen beim Start. Er enthaelt genau das, was auch einen Ortswechsel ueberlebt. Weiter geht es deshalb am Eingang des Orts, nicht an derselben Stelle. Pruefprogramme und Laeufe ohne Fenster lesen und schreiben nichts, ausser mit  -- speicher=DATEI.  Mit  -- neu  beginnt ein neues Spiel, der alte Stand bleibt als spielstand_alt.res liegen.

| Funktion | Kommentar im Code |
|---|---|
| [`static tor(szene: Node) -> bool`](../speicher.gd#L22) | Gleich am Anfang jeder Spielszene, wenn die vorige schon weg ist. true: diese Szene nicht aufbauen. |
| [`static schreiben(szene: String) -> bool`](../speicher.gd#L76) |  |
| [`static lesen() -> String`](../speicher.gd#L93) | Liefert die Szene, in der es weitergeht, leer wenn die Datei nicht passt. |

### `spielstand.gd`

[Quelltext](../spielstand.gd) · 3 Zeilen · Basis `Resource`

> Inhalt der Speicherdatei. Als Ressource, damit Godot die Netze und Formen der Schnitte selbst mitschreibt.

### `touch.gd`

[Quelltext](../touch.gd) · 475 Zeilen · Basis `CanvasLayer`

> Steuerung mit den Fingern, als Autoload in jeder Szene. Erscheint beim ersten Tippen, verschwindet, sobald jemand klickt. Links: Daumenstick, er entsteht dort, wo man aufsetzt. Ueber den Rand hinaus gezogen: Sprint. Rechts: wischen dreht den Blick, zwei Finger verdreht rollen. Der Schneidknopf dreht beim Halten den Blick mit, so zieht ein Daumen den Schnitt. Wer den Stick loslaesst, bremst und haelt sich von selbst fest: Ohne Schwere triebe er sonst endlos weiter. Aus dem Sprint heraus losgelassen (oder nach Hoch und Runter) springt er ab und fliegt, bis wieder etwas unter den Pfoten ist. Knoepfe schicken dieselben Tasten wie eine Tastatur, das Spiel merkt keinen Unterschied. Menues bedient man durch Antippen.

**Innere Klassen:** `Knopf`

| Funktion | Kommentar im Code |
|---|---|
| [`an() -> void`](../touch.gd#L54) |  |
| [`aus() -> void`](../touch.gd#L67) |  |

### `webstart.gd`

[Quelltext](../webstart.gd) · 136 Zeilen · Basis `Control`

> Startbild der Webversion (project.godot: run/main_scene.web): laedt die Modelle und beginnt dann auf der Anselm Frey. Solange kann man die Figur waehlen. Die Modelle liegen in welt1.pck und welt2.pck, gebaut von tools/web_bauen.sh.

### `wert.gd`

[Quelltext](../wert.gd) · 99 Zeilen · Basis `RefCounted`

> Was ist ein Teil wert, wer zahlt wie viel, und braucht man es selbst? Kasse, Waage und Teilekatalog rechnen alle hier, damit ueberall dieselbe Zahl steht. Regeln in KONZEPT_HANDEL.md.

| Funktion | Kommentar im Code |
|---|---|
| [`static daten() -> Dictionary`](../wert.gd#L15) |  |
| [`static tabelle() -> Dictionary`](../wert.gd#L21) |  |
| [`static kaufpreis(id: String, h := "") -> int`](../wert.gd#L39) | h: bei welchem Haendler. Er verkauft nie billiger, als er dasselbe Teil zuruecknimmt. |
| [`static ankaufpreis(id: String, h: String) -> int`](../wert.gd#L48) |  |
| [`static gruppe(id: String, modul := false) -> String`](../wert.gd#L52) |  |
| [`static faktor(art: Dictionary, g: String, satt := 0.0, h := "") -> float`](../wert.gd#L57) | Zahlt der Haendler: Wert x Ankauf x Ort x Markt x Saettigung. |
| [`static verkaeuflich(l: Loot) -> bool`](../wert.gd#L61) |  |
| [`static gebote(wert: int, g: String, buch := {}) -> Array`](../wert.gd#L66) | [[Name, Betrag]], das Bergenetz zuerst. buch: was sich die Haendler gemerkt haben (laden.gd). |
| [`static bestes(q: Array) -> int`](../wert.gd#L75) | Index des besten Gebots, bei Gleichstand das naehere (das Netz). |
| [`static rat(id: String, anteil: float, q: Array, fertig: Dictionary) -> String`](../wert.gd#L84) | Ein Satz dazu, ob man es besser behaelt. fertig: was schon fuers eigene Schiff eingelagert ist. |

### `zentrale.gd`

[Quelltext](../zentrale.gd) · 990 Zeilen · Basis `CanvasLayer`

> Zentralcomputer: laeuft auf dem Glas des Steuercomputers. Schiffsplan mit allen Modulen, Einstellungen mit Vorschau, Meldungen, Programme. - Verstellen laesst sich nur, wohin das Signal des Steuercomputers kommt. Alles andere bleibt sichtbar, aber gesperrt. - Die Vorschau rechnet das Bordnetz mit der neuen Einstellung einmal durch und stellt danach alles zurueck. - Bruchstellen zeigt er nicht, das ist Sache des Netzpults. Regeln und Zahlen stehen in world/stellwerk.gd. Fuer Module am Gehaeuse bleibt das kleine Einstellpult zustaendig.

| Funktion | Kommentar im Code |
|---|---|
| [`auf(g: Netz.Geraet) -> void`](../zentrale.gd#L133) | Das Stellwerk ruft hier an, sobald jemand vor einem Modul B drueckt. |
| [`zu() -> void`](../zentrale.gd#L147) |  |
| [`neu() -> void`](../zentrale.gd#L176) |  |
| [`erreichbar(g: Netz.Geraet) -> bool`](../zentrale.gd#L193) | Kommt das Signal des Steuercomputers bis zu diesem Geraet? |
| [`stumm(g: Netz.Geraet) -> bool`](../zentrale.gd#L206) | Haengt am Stromkabel, aber das Signal kommt nicht an. Tanks, Ventile und die Antenne haben keins. |
| [`stellbar(g: Netz.Geraet) -> Array`](../zentrale.gd#L211) | [Schluessel, Titel, Stufen, Folgen]. Zu den Einstellungen des Steckbriefs kommt ein Schalter fuer alles, was sonst nur ein Pult schaltet. |
| [`stufe(g: Netz.Geraet, key: String) -> int`](../zentrale.gd#L219) |  |
| [`stellen(g: Netz.Geraet, key: String, wert: int) -> void`](../zentrale.gd#L223) |  |
| [`probe(aenderung: Dictionary) -> Array`](../zentrale.gd#L238) | Rechnet das Netz mit geaenderten Einstellungen durch und stellt alles zurueck. aenderung: {Geraet: {Schluessel: Stufe}} Liefert den Stand vorher und nachher: {laeuft, grund, kw, heiss, druck} |
| [`strombilanz() -> Array`](../zentrale.gd#L315) | [Angebot, Bedarf] in kW, gesehen von der staerksten laufenden Quelle. |
| [`folgen(a: Dictionary, b: Dictionary) -> Array`](../zentrale.gd#L326) | Unterschied zweier Staende in Worten. |
| [`entwerfen(key: String, wert: int) -> void`](../zentrale.gd#L384) | Eine Stufe aussuchen, ohne sie zu uebernehmen. |
| [`uebernehmen() -> void`](../zentrale.gd#L403) |  |
| [`merken(n: String) -> void`](../zentrale.gd#L429) | Alle Einstellungen, so wie sie gerade sind. |
| [`unterschied(n: String) -> Dictionary`](../zentrale.gd#L442) | Was dieses Programm hier und jetzt aendern wuerde. Unerreichbares bleibt, wie es ist. |
| [`aussuchen(n: String) -> void`](../zentrale.gd#L456) |  |
| [`meldungen() -> Array`](../zentrale.gd#L488) | Was gerade nicht stimmt: [Geraet oder null, Text] |
| [`waehlen(g: Netz.Geraet) -> void`](../zentrale.gd#L512) |  |
| [`taste(k: Key, echo := false) -> void`](../zentrale.gd#L521) |  |

## Welt

### `world/abbau_arm.gd`

[Quelltext](../world/abbau_arm.gd) · 297 Zeilen · Basis `ShipArm`

> Fräsarm der Abbaustation. Die Walzenmitte ist zugleich das Steuerziel und der Kamerapunkt.

**Signale:** `gefraest(ort: Vector3)`

| Funktion | Kommentar im Code |
|---|---|
| [`grip() -> void`](../world/abbau_arm.gd#L139) |  |
| [`release() -> void`](../world/abbau_arm.gd#L150) |  |
| [`steer(dir: Vector3, dt: float) -> void`](../world/abbau_arm.gd#L236) |  |

### `world/abbau_aussen.gd`

[Quelltext](../world/abbau_aussen.gd) · 1217 Zeilen · Basis `Node`

> Außenanlagen und gemeinsamer Erzbestand. Zustand und Messpunkte werden über teile mit dem Leitstand geteilt.

**Signale:** `verkauft(cr: int)`

| Funktion | Kommentar im Code |
|---|---|
| [`erz(ort: Vector3, richtung: Vector3, art := "") -> Loot`](../world/abbau_aussen.gd#L256) |  |
| [`preis() -> int`](../world/abbau_aussen.gd#L574) |  |
| [`verkaufen() -> void`](../world/abbau_aussen.gd#L582) |  |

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
| [`whole() -> bool`](../world/abbau_railgun.gd#L134) |  |
| [`release() -> void`](../world/abbau_railgun.gd#L214) |  |
| [`steer(dir: Vector3, dt: float) -> void`](../world/abbau_railgun.gd#L462) |  |
| [`nachfuellen(l: Loot) -> bool`](../world/abbau_railgun.gd#L503) |  |
| [`grip() -> void`](../world/abbau_railgun.gd#L527) |  |

### `world/abbau_sprengen.gd`

[Quelltext](../world/abbau_sprengen.gd) · 876 Zeilen · Basis `Node`

> Bergbau-Minispiel am vorhandenen Bohrloch. Spielwerte für Einsatz, Wirkung und Nachschub. Ohne Bohrloch und Fels bleibt der Knoten inaktiv.

### `world/abbaubau.gd`

[Quelltext](../world/abbaubau.gd) · 1449 Zeilen · Basis `RefCounted`

> Abbaustation am Asteroiden. Alle festen Einbauten entstehen vor der Sicht- und Schnittprüfung. Die beweglichen Körper werden nach dem Aufbau einzeln angemeldet. Die Bedienung übernehmen abbau_aussen.gd und abbau_innen.gd.

| Funktion | Kommentar im Code |
|---|---|
| [`vorher(l: Level) -> void`](../world/abbaubau.gd#L34) |  |
| [`nachher() -> void`](../world/abbaubau.gd#L47) |  |

### `world/baukasten.gd` · Baukasten

[Quelltext](../world/baukasten.gd) · 566 Zeilen · Basis `Node3D`

> Was Wrack und Schiffe gemeinsam haben: Teile setzen, Leitungen legen, Geraete und Lampen ans Netz haengen.

**Signale:** `cable_cut(where: Vector3)`, `module_loose(l: Loot)`

| Funktion | Kommentar im Code |
|---|---|
| [`has_mesh(id: String) -> bool`](../world/baukasten.gd#L26) |  |
| [`handgeraete(ort := "") -> Node`](../world/baukasten.gd#L40) | Strahlungsmesser, Duesen, Bohrer und Flaschen wirken in jedem Schiff (world/abbau_hand.gd). ort: legt dort auch welche hin. |
| [`static steckt_in(mi: MeshInstance3D, at: Vector3) -> bool`](../world/baukasten.gd#L74) | Liegt dieser Weltpunkt im Material des Teils? Zwei Strahlen muessen ungerade oft durch seine Oberflaeche gehen. |
| [`lose_frei() -> void`](../world/baukasten.gd#L91) | Kleinkram wird gewuerfelt und landet manchmal mitten in einem Moebel oder Geraet. Er rueckt zur naechsten freien Seite, solange er dabei im Raum bleibt. Nach cutter.setup() rufen, dann sind alle festen Teile bekannt. |
| [`teil(k: MeshKit, at: Vector3, was: String, raum: String, form: Shape3D = null, mat: Material = null, lage := Transform3D.IDENTITY) -> StaticBody3D`](../world/baukasten.gd#L125) | Teil aus einem Baukasten-Netz, Mitte bei at. raum: "zw" oder "#haut" |
| [`stueck(id: String, xf: Transform3D, scl := Vector3.ONE, raum := "", was := "", solid := true, mat: Material = null) -> Node3D`](../world/baukasten.gd#L157) |  |
| [`buendeln(teile: Array, raum: String, schatten: bool) -> void`](../world/baukasten.gd#L201) |  |
| [`aus_buendel(n: Node3D) -> void`](../world/baukasten.gd#L260) | Dieses Teil wird gerade zerschnitten oder geloest. |
| [`leitung(a: Vector3, b: Vector3, r: float, medium: String, flick := false, raum := "zw") -> Node3D`](../world/baukasten.gd#L292) | Ein Rohrstueck. flick: Schlauch oder Draht ueber einer Bruchstelle. |
| [`static staemme(leitungen: Array) -> Array`](../world/baukasten.gd#L318) | Mehrere Leitungen vom selben Anschluss laufen oft erst ein Stueck gemeinsam, etwa vom Tank zu drei Triebwerken. Das gemeinsame Stueck wird ein Rohr mit Abzweigen. Sonst laegen dort mehrere Rohre ineinander, jedes mit eigenem Leck. |
| [`zwischenraum(at: Vector3) -> String`](../world/baukasten.gd#L382) | In welchem Zwischenraum liegt dieser Punkt? "" = draussen |

### `world/bauplan.gd` · Bauplan

[Quelltext](../world/bauplan.gd) · 196 Zeilen · Basis `RefCounted`

> Bauplan eines Schiffs mit Gerippe, gelesen aus data/schiffe. Daraus entstehen das begehbare Schiff und die Risszeichnung. Masse: x Steuerbord, y oben, s Meter vom Heck nach vorn. In der Welt zeigt der Bug nach -Z.

| Funktion | Kommentar im Code |
|---|---|
| [`static lade(id: String) -> Bauplan`](../world/bauplan.gd#L20) |  |
| [`static aus(plan_: Dictionary) -> Bauplan`](../world/bauplan.gd#L24) |  |
| [`p(x: float, y: float, s: float) -> Vector3`](../world/bauplan.gd#L34) |  |
| [`v(q: Array, at := 0) -> Vector3`](../world/bauplan.gd#L38) |  |
| [`box(q: Array, at := 0) -> AABB`](../world/bauplan.gd#L43) | Quader aus sechs Zahlen: x0 y0 s0 x1 y1 s1 |
| [`form(s: float) -> PackedFloat32Array`](../world/bauplan.gd#L48) |  |
| [`ring(s: float, t: float) -> PackedVector2Array`](../world/bauplan.gd#L62) | Achteck im Rumpfquerschnitt, um t nach innen versetzt. Feld i liegt zwischen Ecke i und i + 1: 0 Fase oben Steuerbord, 1 Dach, 2 Fase Backbord, 3 Bordwand Backbord, 4 Fase unten, 5 Boden, 6 Fase unten Steuerbord, 7 Bordwand Steuerbord |
| [`innen(s: float) -> float`](../world/bauplan.gd#L72) | Innenkante der Spanten. |
| [`static hexa(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array) -> void`](../world/bauplan.gd#L77) | Geschlossener Koerper aus zwei Vierecken (gleiche Reihenfolge). |
| [`spant(s: float, teil: int, c: Vector3, luecke := 0.0) -> MeshKit`](../world/bauplan.gd#L89) | Viertel eines Spants, Mitte bei c. teil 0: oben nach Steuerbord, 1: Steuerbord nach unten, 2: unten nach Backbord, 3: Backbord nach oben |
| [`feld(i: int, s0: float, s1: float, v0: float, v1: float, t := 0.0) -> PackedVector3Array`](../world/bauplan.gd#L112) | Eckpunkte eines Huellenfelds auf der Aussenhaut: [s0 v0, s0 v1, s1 v1, s1 v0] |
| [`teilung(i: int, s: float) -> int`](../world/bauplan.gd#L122) | Wie viele Felder nebeneinander: Dach, Boden und Bordwand werden geteilt. |
| [`platte(ecken: PackedVector3Array, c: Vector3, col: Color, muster: int, streifen: Color = Color.TRANSPARENT) -> MeshKit`](../world/bauplan.gd#L128) | Ein Huellenfeld: Platte mit Rand, aufgesetztem Blech und Bolzen. loch: [v, s, halbe Breite, halbe Laenge] in m um die Feldmitte |
| [`static traeger(a: Vector3, b: Vector3, w: float, h: float, c: Vector3, col := TRAEGER) -> MeshKit`](../world/bauplan.gd#L166) | Kantiger Traeger von a nach b, Mitte bei c. |
| [`static rohr(a: Vector3, b: Vector3, r: float, medium: String, c: Vector3, muffen := true) -> MeshKit`](../world/bauplan.gd#L175) | Rohrstueck mit Muffen an beiden Enden, Mitte bei c. |
| [`stuecke(weg: Array, max_ := 4.0) -> Array`](../world/bauplan.gd#L188) | Leitungsweg in Stuecke von hoechstens max_ Metern teilen: [[von, bis], ...] |

### `world/bordgeraete.gd` · Bordgeraete

[Quelltext](../world/bordgeraete.gd) · 1240 Zeilen · Basis `Node3D`

> Was die 18 Geraete aus BAUTEILE.md tun, und die Kabel, die man ihnen mit dem Kabelschiesser legt (player/kabelschiesser.gd). - Jedes dieser Geraete ist ein gewoehnliches Loot. Sobald es irgendwo festsitzt, haengt es als Netz.Geraet am Stellwerk. - Strom bekommt es nur ueber ein Kabel. Kabel tragen Strom und Signal, wie die Kabelbaeume im Schiff. - Loest oder zerschneidet man es, faellt es aus dem Netz, und seine Kabel reissen dort ab. - Selbst Angebrachtes und Verlegtes merkt sich der Ort (stand/laden, main.gd speichert es im Spielstand).

**Innere Klassen:** `Ding`, `Strecke`

| Funktion | Kommentar im Code |
|---|---|
| [`static bei(l: Level) -> Bordgeraete`](../world/bordgeraete.gd#L93) | Der Knoten dieses Orts, null: hier gibt es kein Bordnetz mit Einstellungen. |
| [`static hinlegen(l: Level, ort: String) -> void`](../world/bordgeraete.gd#L108) | Loses Geraet zum Finden. Vor dem Zaehlen der Beute rufen, damit Mitgenommenes wegbleibt. |
| [`static loses(id: String) -> Loot`](../world/bordgeraete.gd#L140) |  |
| [`suchen() -> void`](../world/bordgeraete.gd#L149) |  |
| [`anmelden(l: Loot, name_: String, eigen := false) -> Ding`](../world/bordgeraete.gd#L155) |  |
| [`abmelden(x: Ding) -> void`](../world/bordgeraete.gd#L207) |  |
| [`buchse(x: Ding, port: String) -> Vector3`](../world/bordgeraete.gd#L334) | Weltpunkt eines eigenen Anschlusses |
| [`anschluss(n: Object, at: Vector3) -> Array`](../world/bordgeraete.gd#L345) | Anschluss am getroffenen Koerper: [Name, Ort, Titel] oder leer. Ein Verteiler bekommt fuer jedes Kabel einen neuen Abgang. |
| [`stueck(a: Vector3, b: Vector3) -> Cable`](../world/bordgeraete.gd#L378) | Ein Stueck Kabel zwischen zwei Schellen, haengt leicht durch. |
| [`verlegen(a: String, b: String, weg: PackedVector3Array, kabel: Array = [], bruch: Array = []) -> Strecke`](../world/bordgeraete.gd#L388) | Fertiger Weg von Anschluss a zu Anschluss b. kabel: schon gespannte Stuecke. bruch: was beim Laden schon durch war |
| [`anbringen(l: Loot) -> String`](../world/bordgeraete.gd#L441) | Loses Geraet an die naechste Flaeche setzen. Liefert "" oder warum es nicht geht. |
| [`festsetzen(l: Loot, n: Vector3) -> void`](../world/bordgeraete.gd#L502) | Halterungen zwischen Geraet und Wand, zerschneidbar wie alle |
| [`stand() -> Dictionary`](../world/bordgeraete.gd#L536) |  |
| [`laden(st: Dictionary) -> void`](../world/bordgeraete.gd#L547) |  |
| [`pfad(von: Vector3, nach: Vector3) -> PackedVector3Array`](../world/bordgeraete.gd#L1167) | Weg durch die offenen Raeume, von Durchgang zu Durchgang. Leer: kein Weg. |

### `world/brocken.gd` · Brocken

[Quelltext](../world/brocken.gd) · 461 Zeilen · Basis `RefCounted`

> Haengt ein Schnittstueck wirklich zusammen? Das Gitter in slicer.gd verbindet alles, was in benachbarten Zellen liegt, auch ueber Luft hinweg. Hier entscheidet die Oberflaeche selbst: Schalen (Dreiecke mit gemeinsamen Ecken) halten nur dann aneinander, wenn sie sich beruehren, durchdringen oder ineinander im Material stecken. Der Rest wird ein eigenes Stueck. Reine Rechenarbeit ohne Knoten, laeuft im Hintergrund.

| Funktion | Kommentar im Code |
|---|---|
| [`static ordnen(parts: Array, p: PackedVector3Array, comp: PackedInt32Array, lang: float, fuge: float, ws: Array, pace: Pace = null, nur_trennen := false) -> Array`](../world/brocken.gd#L16) | Ordnet die Dreiecke aller Stuecke eines Schnitts neu und passt comp (Gitterzelle -> Stueck) an. Das Gitter irrt in beide Richtungen: Getrenntes haengt ueber Luft zusammen, und kleine Teile fallen ab, obwohl sie fest sitzen. Bleibt nur ein Brocken uebrig, ist nichts ab: dann kommt eine leere Liste zurueck. fuge: Abstand zweier Schnittflaechen Grosse Stuecke, die der Schnitt getrennt hat, kommen nie wieder zusammen, nur Reste unter einem Zehntel. nur_trennen: auch die nicht |
| [`static gruppen(v: PackedVector3Array, lang: float, pace: Pace = null, fuge := INF, teil := PackedInt32Array(), ws := [], stuecke := PackedInt32Array()) -> Array`](../world/brocken.gd#L110) | [Brocken je Dreieck, Anzahl], der groesste ist Nummer 0. teil: Stueck je Dreieck, Kleinigkeiten kleben nur an ihrem eigenen. |
| [`static haut_haelt(parts: Array, ws: Array, fuge: float, pace: Pace = null) -> bool`](../world/brocken.gd#L377) | Haengen zwei Stuecke noch an ihrer Oberflaeche zusammen? Dann teilen sie sich Ecken, an denen kein Schnitt liegt. |

### `world/builder.gd` · Builder

[Quelltext](../world/builder.gd) · 306 Zeilen · Basis `RefCounted`

> Raeume als Quader-Hohlraeume. Die Waende sind der Rand ihrer Vereinigung: Wo sich zwei Hohlraeume beruehren, entsteht von selbst eine Oeffnung. Jede Wand besteht aus einzelnen Platten (spaeter einzeln schneidbar).

**Innere Klassen:** `Cell`

| Funktion | Kommentar im Code |
|---|---|
| [`static faces(cells: Array[Cell], me: Cell, holes: Array[Cell]) -> Array`](../world/builder.gd#L53) | Alle Randflaechen einer Menge von Quadern. out = -1: Waende zeigen nach innen (Raeume), +1: nach aussen (Huelle) |
| [`static build(cell: Cell, fs: Array, facing: float, rng: RandomNumberGenerator, walls: Array[Wall], ribs: Array = []) -> StaticBody3D`](../world/builder.gd#L104) | Baut Netz und Kollision fuer eine Zelle. facing: -1 nach innen, +1 nach aussen. Jede Wand (alle Rechtecke einer Ebene) bekommt ein eigenes Netz und wird in walls als schneidbar eingetragen. |

### `world/cable.gd` · Cable

[Quelltext](../world/cable.gd) · 308 Zeilen · Basis `Node3D`

> Kabelbaum als Punktkette (Verlet). In regelmaessigen Abstaenden festgezurrt, dazwischen mit Durchhang. cut() trennt ihn an einem Punkt in zwei eigenstaendige Haelften, die frei baumeln.

**Signale:** `was_cut(where: Vector3)`

| Funktion | Kommentar im Code |
|---|---|
| [`static strung(clamps: PackedVector3Array, slack := 1.12, out := Vector3.DOWN, radius_ := 0.028) -> Cable`](../world/cable.gd#L39) | clamps: Schellen. slack 1.1 = 10 Prozent laenger als der Abstand. out: Richtung von der Wand weg. |
| [`stellen(p: PackedVector3Array, r: PackedFloat32Array, fest: PackedByteArray, a: float, b: float) -> void`](../world/cable.gd#L115) | Lage aus einem gemerkten Stand (Schnittstand). |
| [`step(dt: float, spheres: Array[Vector4], viewer: Vector3) -> void`](../world/cable.gd#L157) | spheres: x,y,z = Mitte, w = Radius (Koerper und Pfoten des Spielers) |
| [`bump(where: Vector3, dir: Vector3, r := 0.5) -> void`](../world/cable.gd#L247) |  |
| [`burn(a: Vector3, b: Vector3, dt: float) -> bool`](../world/cable.gd#L256) | Strahl a-b gegen den Kabelbaum. Liefert true, sobald er durchtrennt ist. |
| [`cut(i: int, where: Vector3) -> void`](../world/cable.gd#L268) |  |

### `world/cutter.gd` · Cutter

[Quelltext](../world/cutter.gd) · 1602 Zeilen · Basis `Node`

> Fuehrt den Plasmastrahl durch die Welt. Alles ist schneidbar: Module, Ramsch, Moebel, Rohre, Waende, Huelle, Asteroiden. Pro Koerper wird die echte Strahlbahn gesammelt; ein Hintergrundauftrag prueft, ob etwas abgetrennt ist.

**Signale:** `split(title: String, broken: bool)`

**Innere Klassen:** `Solid`

| Funktion | Kommentar im Code |
|---|---|
| [`setup() -> void`](../world/cutter.gd#L71) |  |
| [`mitlaufen(auge := Vector3.INF) -> void`](../world/cutter.gd#L109) | Ab jetzt gelten alle Strahlen fuer den Augenblick dieses Aufrufs: ein loses Teil, das seitdem weggetrieben ist, wird dort geschnitten, wo die Form damals auf ihm lag. |
| [`mitlauf_ende() -> void`](../world/cutter.gd#L120) |  |
| [`mitlauf(n: Node3D) -> Transform3D`](../world/cutter.gd#L140) | So hat sich ein Teil seit dem Loslassen bewegt. Festes bewegt sich nur mit seinem Schiff. |
| [`bezug() -> Transform3D`](../world/cutter.gd#L164) | Wogegen Kabel, Halterungen und leere Stellen der Form ruhen. |
| [`beam(a: Vector3, b: Vector3, joined: bool, skip: Node3D, dt: float) -> void`](../world/cutter.gd#L169) | Ein Tick Strahl von a nach b. joined: der Strahl lief schon im letzten Tick (dann zaehlt die ueberstrichene Flaeche). |
| [`schneiden(k: Dictionary, linie: PackedVector2Array, zu: bool, skip: Node3D) -> void`](../world/cutter.gd#L248) | Eine gezeichnete Linie durch alle Teile, die der Schnittkoerper k beruehrt (CutTool._schnittkoerper). zu: geschlossen, das Innere wird ausgestanzt. Sonst ist es ein offener Schnitt: je gerades Stueck der Linie eine Schnittflaeche. Gerechnet wird in den Koordinaten jedes Teils, dort, wo die Form beim Loslassen auf ihm lag. Danach ist es gleich, wohin es treibt. |
| [`waende_vormerken(k: Dictionary, form: PackedVector2Array) -> void`](../world/cutter.gd#L312) | Welche Waende eine geschlossene Form ganz durchstoesst, steht schon beim Loslassen fest. Jede bekommt genau ihren Anteil, auch ueber Raumecken und bei flachem Blick, wo ein gezogener Schlitz den Uebergang zur Nachbarwand verfehlt. Reicht der Strahl an einer Wand eines Raums nicht durch, bleibt es dort bei Schlitzen: das Stueck haengt dann noch fest. |
| [`waende_schlitzen(k: Dictionary, form: PackedVector2Array) -> void`](../world/cutter.gd#L369) | Waende, die eine geschlossene Form nicht glatt durchstoesst, bekommen Schlitze entlang der Linie. Bei Rechteck und Kreis zieht sie der fahrende Strahl, eine Ladung hat keinen. Nach waende_vormerken und vor schneiden aufrufen. |
| [`beam_auf(teile: Array[Solid], a: Vector3, b: Vector3, joined: bool) -> void`](../world/cutter.gd#L532) | Strahl nur auf bestimmte Teile, fuer die Pruefung. |
| [`busy() -> bool`](../world/cutter.gd#L890) |  |
| [`static steckbrief(was: String) -> Array`](../world/cutter.gd#L1318) | [kg, Cr] eines heilen Teils, leer ohne Eintrag |
| [`loosen(s: Solid, v: Vector3) -> Loot`](../world/cutter.gd#L1566) | Ein fest verbautes Teil ganz aus seiner Befestigung loesen. |

### `world/einbau.gd` · Einbau

[Quelltext](../world/einbau.gd) · 286 Zeilen · Basis `Node`

> Module wieder einsetzen: Ein freier Platz nimmt jedes heile Modul derselben Art, egal in welcher Ausfuehrung. Haelt man eines in der Hand, leuchten die passenden Plaetze. Davor loslassen genuegt: Es rastet ein, Halterungen und Leitungen fassen wieder.

**Signale:** `eingesetzt(name_: String, l: Loot)`

**Innere Klassen:** `Platz`

| Funktion | Kommentar im Code |
|---|---|
| [`setup(l: Pruefschiff) -> void`](../world/einbau.gd#L26) |  |
| [`art_von(l: Loot) -> String`](../world/einbau.gd#L46) |  |
| [`frei(p: Platz) -> bool`](../world/einbau.gd#L50) |  |
| [`einsetzen(p: Platz, l: Loot) -> void`](../world/einbau.gd#L97) |  |
| [`fehlend() -> PackedStringArray`](../world/einbau.gd#L164) | Diese Plaetze waren im Plan leer. Beim eigenen Schiff sind das die fuenf Teile von der Bergeliste. |
| [`vollstaendig() -> bool`](../world/einbau.gd#L178) | Sitzen alle Teile? Ob die Triebwerke laufen, sagt netz.geraete.triebwerk_sb.laeuft. |
| [`stand() -> Dictionary`](../world/einbau.gd#L183) | Was auf welchem Platz sitzt, nur einfache Werte: laesst sich speichern. |
| [`setzen(s: Dictionary) -> void`](../world/einbau.gd#L198) | Einen gemerkten Stand wiederherstellen, am besten gleich nach dem Aufbau. |

### `world/fahrkorb.gd` · Fahrkorb

[Quelltext](../world/fahrkorb.gd) · 453 Zeilen · Basis `Node3D`

> Meridian Instrumentenmanufaktur Eine stationäre Spillwinde zieht den Arbeitskorb an der Außenschiene. Die Winde besitzt einen eigenen Strom- und Datenanschluss. Der Korb selbst ist mechanisch. Er benötigt keine Schleppleitung. Lokales Bezugssystem des Korbes: +X radial nach außen, +Y oben, +Z entlang der Schiene.

| Funktion | Kommentar im Code |
|---|---|
| [`einrichten(w: Neubau, s: int, id: String, motor: String) -> void`](../world/fahrkorb.gd#L52) |  |

### `world/fangnetz.gd` · Fangnetz

[Quelltext](../world/fangnetz.gd) · 118 Zeilen · Basis `Node3D`

> Lose Fangnetze an Haendlerschiffen: ein Netzbeutel haelt lose Teile fest, faengt Hereinfliegendes ab und gibt alles frei, sobald das Netz zerschnitten ist. Billig gerechnet: kein Seil, keine Teilchen, nur ein Quader. Alle paar Takte werden die losen Teile gesammelt, im Quader gedaempft und weich nach innen gedrueckt. Der Spieler kann ein Teil herausziehen, wenn er es haelt und weit genug herauszieht.

| Funktion | Kommentar im Code |
|---|---|
| [`ganz() -> bool`](../world/fangnetz.gd#L25) |  |
| [`static anlegen(level_: Level, netz: Node3D, lokal_mitte: Vector3, halb_: Vector3) -> Fangnetz`](../world/fangnetz.gd#L111) | Netz an einen festen Netzkoerper haengen. xf: Lage des Beutels in Weltkoordinaten (Mitte), halbe Kantenlaenge je Achse. |

### `world/feuer.gd` · Feuer

[Quelltext](../world/feuer.gd) · 350 Zeilen · Basis `Node3D`

> Feuer in Mikroschwerkraft. Regeln: - Treibstoff ist eine Fluessigkeit wie das Wasser (Wasser.sprit): Teilchen mit Masse, Zusammenhalt, Wandhaftung. Je Teilchen ein Tropfen mit Luft und Glut. Nahe Flammen zeichnen sich als eine. - Heisse Luft steigt nicht auf. Eine Flamme ist deshalb eine ruhige blaue Kugel und erstickt nach einigen Sekunden an ihrem Abgas. - Luftzug fuehrt frische Luft zu: Im Leckstrahl, im Sog oder in Bewegung brennt sie gross und gelb und so lange, wie Treibstoff da ist. - Im Feld einer Schwerkraftplatte steigt heisse Luft auf, dort brennt es wie auf einem Planeten. - Draussen im Vakuum geht jede Flamme aus, und Treibstoff verdampft. - Feuer springt auf Tropfen, Lecks und undichte Tanks ueber und brennt Kabel durch.

**Innere Klassen:** `Tropfen`

| Funktion | Kommentar im Code |
|---|---|
| [`static bei(l: Level) -> Feuer`](../world/feuer.gd#L79) | Das Feuer dieses Orts, bei Bedarf neu angelegt. |
| [`static liter(radius_: float) -> float`](../world/feuer.gd#L113) |  |
| [`static radius(liter_: float) -> float`](../world/feuer.gd#L117) |  |
| [`dazu(at: Vector3, v: Vector3, r: float, brennt := false) -> Tropfen`](../world/feuer.gd#L122) | Treibstoff mit der Menge einer Kugel vom Radius r. Voll: naechstes Teilchen nimmt ihn auf |
| [`zuenden(at: Vector3, weit: float) -> void`](../world/feuer.gd#L164) | Zuendquelle: alles im Umkreis faengt Feuer. |
| [`brennt_bei(at: Vector3, weit: float) -> bool`](../world/feuer.gd#L170) |  |

### `world/flare.gd` · Flare

[Quelltext](../world/flare.gd) · 104 Zeilen · Basis `Node3D`

> Magnesiumfackel: brennt auch im Vakuum rund 45 Sekunden, treibt mit Stroemung und Sog und entzuendet austretenden Treibstoff. Haengt an einem geworfenen Loot-Koerper. Hoechstens drei gleichzeitig, die aelteste erlischt.

| Funktion | Kommentar im Code |
|---|---|
| [`static throw_from(level: Level, at: Vector3, dir: Vector3, v0: Vector3) -> Flare`](../world/flare.gd#L17) |  |
| [`die() -> void`](../world/flare.gd#L64) |  |
| [`static level_von(n: Node) -> Level`](../world/flare.gd#L81) |  |

### `world/forces.gd` · Forces

[Quelltext](../world/forces.gd) · 58 Zeilen · Basis `Node3D`

> Kraftfeld im Raum: defekte Schwerkraftplatte, Sog, Leckstroemung oder Turbulenz. Alle Felder tragen sich in eine Liste ein; Spieler, Ramsch und Kabel fragen accel_at() ab.

**Aufzählungen:** `Kind { GRAVITY, RADIAL, JET, TURBULENCE }`

| Funktion | Kommentar im Code |
|---|---|
| [`static make(kind_: Kind, xf: Transform3D, half_: Vector3, strength_: float) -> Forces`](../world/forces.gd#L19) |  |
| [`static accel_at(p: Vector3) -> Vector3`](../world/forces.gd#L37) |  |

### `world/fx.gd` · Fx

[Quelltext](../world/fx.gd) · 75 Zeilen · Basis `Node3D`

> Funken und Staubwoelkchen aus einem kleinen Vorrat.

| Funktion | Kommentar im Code |
|---|---|
| [`static sparks(at: Vector3, dir := Vector3.UP) -> void`](../world/fx.gd#L66) |  |
| [`static dust(at: Vector3, dir := Vector3.UP) -> void`](../world/fx.gd#L72) |  |

### `world/haendlerbau.gd`

[Quelltext](../world/haendlerbau.gd) · 767 Zeilen · Basis `RefCounted`

> Gemeinsame Montagehilfen der beiden Haendler. Keine Aenderungen am Verhalten der Werft.

| Funktion | Kommentar im Code |
|---|---|
| [`static grundnamen() -> Dictionary`](../world/haendlerbau.gd#L730) |  |

### `world/hideout.gd` · Hideout

[Quelltext](../world/hideout.gd) · 341 Zeilen · Basis `RefCounted`

> Der Unterschlupf: Werkstatt in einem Asteroiden, aussen am Fels der Crewtrakt aus Containern mit Dock. Grundriss des Trakts nach der Skizze des Autors: Flur in der Mitte, Kabinen auf einer Seite, Kueche und Funkraum gegenueber.

| Funktion | Kommentar im Code |
|---|---|
| [`cells(lv: Level) -> void`](../world/hideout.gd#L15) |  |
| [`hull(lv: Level) -> void`](../world/hideout.gd#L45) | Aussenhaut: jeder Container in seiner eigenen Farbe, leicht versetzt. |
| [`fill(lv: Level) -> void`](../world/hideout.gd#L59) |  |

### `world/jenseits.gd` · Jenseits

[Quelltext](../world/jenseits.gd) · 381 Zeilen · Basis `Node`

> Macht aus einem vorhandenen Schiff eines, das von jenseits zurueckkam: Ort NAME_jenseits baut den Plan NAME und richtet danach an, was in data/schiffe/NAME_jenseits.json steht (entworfen von Codex, Modelle in models/jenseits_*.gd). - Belag und Risse liegen im Material aller Teile (kit/surface.gdshader, Weltwerte jenseits_*). Sie gelten nur hier. - Lampen spielen je Raum ein Muster, an Schadstellen springen Funken, manche Zuleitung ist durchtrennt und laesst sich flicken. - Rechner haengen am Verteiler ihres Raums. Sie zeigen Text und tun bei B gewissenhaft das Falsche. Drei Aufrufe aus werft.gd: moebel() vor sight und cutter, nachher() nach dem Bordnetz.

| Funktion | Kommentar im Code |
|---|---|
| [`static ist(schiff: String) -> bool`](../world/jenseits.gd#L23) |  |
| [`static plan(schiff: String) -> String`](../world/jenseits.gd#L28) | Name des Plans, aus dem es gebaut ist |
| [`static neu(l: Werft) -> Jenseits`](../world/jenseits.gd#L32) |  |
| [`lage(q: Dictionary) -> Transform3D`](../world/jenseits.gd#L60) | Lage eines Stuecks. Modelle: Wand: Ruecken bei z = 0, Front nach -Z. Boden: steht auf y = 0. Decke: haengt von y = 0 herab. Aussen: liegt mit y = 0 auf der Huelle, +Y zeigt hinaus, +Z zum Heck. |
| [`fehlt(q: Dictionary) -> bool`](../world/jenseits.gd#L93) | Einrichtung, die nicht mit zurueckkam |
| [`schief(q: Dictionary, xf: Transform3D) -> Transform3D`](../world/jenseits.gd#L98) | Einrichtung, die verrutscht oder verkantet ist |
| [`moebel() -> void`](../world/jenseits.gd#L108) |  |
| [`nachher() -> void`](../world/jenseits.gd#L131) |  |

### `world/kleber.gd` · Kleber

[Quelltext](../world/kleber.gd) · 250 Zeilen · Basis `Node`

> Gehaltenes klebrig machen: K. Haftet am naechsten Ding, das es beruehrt, auch geworfen Fester Grund: eingefroren. Beweglicher Grund: starres Gelenk, Gewicht haengt mit dran Loesen: K darauf, Klebstelle durchschneiden, abreissen

**Innere Klassen:** `Stelle`

| Funktion | Kommentar im Code |
|---|---|
| [`static bei(lv: Level) -> Kleber`](../world/kleber.gd#L28) |  |
| [`taste(p: Player, ziel: Loot) -> String`](../world/kleber.gd#L59) | Taste K. ziel: worauf die Figur blickt. Rueckgabe: Text fuer die Anzeige |
| [`geklebt(l: Loot) -> bool`](../world/kleber.gd#L80) |  |
| [`haften(l: Loot, grund: Node3D, at: Vector3, still := false, stoff: Material = null, tast := TAST) -> void`](../world/kleber.gd#L116) |  |
| [`loesen(l: Loot) -> void`](../world/kleber.gd#L220) |  |
| [`static ort(l: Loot) -> Vector3`](../world/kleber.gd#L243) | Spielstand: Ort der Klebstelle an festem Grund, sonst INF |

### `world/leck.gd` · Leck

[Quelltext](../world/leck.gd) · 112 Zeilen · Basis `Node3D`

> Offene Leitung: der Strahl schiebt alles Lose weg. Treibstoff entzuendet sich an Schneidstrahl, Fackel und Flammen, und was nicht gleich verbrennt, schwebt als Tropfen davon (Feuer).

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(l: Level, at: Vector3, dir: Vector3, m: String) -> Leck`](../world/leck.gd#L15) |  |
| [`loeschen() -> void`](../world/leck.gd#L89) |  |
| [`zuenden() -> void`](../world/leck.gd#L99) |  |

### `world/level.gd` · Level

[Quelltext](../world/level.gd) · 1262 Zeilen · Basis `Baukasten`

> Wrack der "Anselm Frey": Hangar, Gaenge, Lager, Crewdeck, Reaktorraum und zwei Wartungsschaechte in sechs Sektionen mit eigenem Gerippe, dazu der aufgerissene Bug und das Truemmerfeld. Der Bauplan steht in data/schiffe/wrack.json (tools/plan_wrack.py).

| Funktion | Kommentar im Code |
|---|---|
| [`luken_orte() -> Array`](../world/level.gd#L171) | Wartungsluken mit ihrer Mitte, fuer die Pruefung. |
| [`module(id: String, title: String, kg: float, value: int, at: Vector3, rot: Vector3, corners: Array, info := "", field: Forces = null, bracket := "halterung", box := Vector3.ZERO, parent: Node3D = null) -> Loot`](../world/level.gd#L773) |  |
| [`drop_item(d: Dictionary, at: Vector3) -> Loot`](../world/level.gd#L979) |  |
| [`shade(cell: String) -> void`](../world/level.gd#L1218) |  |

### `world/loot.gd` · Loot

[Quelltext](../world/loot.gd) · 271 Zeilen · Basis `RigidBody3D`

> Alles, was man greifen kann: Ramsch und Schiffsmodule. Module haengen an Halterungen, bis alle durchtrennt sind.

**Signale:** `came_loose(l: Loot)`

| Funktion | Kommentar im Code |
|---|---|
| [`static make(id_: String, title_: String, kg_: float, value_: int, info_ := "") -> Loot`](../world/loot.gd#L39) |  |
| [`unmount(m: Node3D) -> void`](../world/loot.gd#L92) |  |
| [`loosen() -> void`](../world/loot.gd#L99) |  |
| [`wegrechnung() -> void`](../world/loot.gd#L178) | Duenne, schnelle Stuecke rutschten sonst durch Waende. Fuer alle waere es zu teuer. Das Level ruft es je Schritt. |
| [`static shapes_of(id_: String) -> Array[Shape3D]`](../world/loot.gd#L205) | Kollisionsformen eines Modells: eine Huelle, bei offenen Teilen mehrere. |
| [`reshape(p: Dictionary) -> void`](../world/loot.gd#L266) | Nach einem Schnitt: neues Netz und neue Kollisionsform. |

### `world/nachruestung.gd` · Nachruestung

[Quelltext](../world/nachruestung.gd) · 221 Zeilen · Basis `RefCounted`

> Bringt Einstellungen, Vorraete, Waerme und Ausfuehrungen (world/stellwerk.gd) auf Schiffe mit aelterem Bauplan. Welche Ausfuehrung wo steht, sagt data/schiffe/ausstattung.json: Schiff -> Geraet oder "Modell\|Raum" -> Linie. Drei Aufrufe: vorher() nach dem Laden des Plans, moebel() vor cutter.setup(), nachher() nach _netz().

| Funktion | Kommentar im Code |
|---|---|
| [`static fuer(l: Baukasten, schiff: String) -> Nachruestung`](../world/nachruestung.gd#L20) |  |
| [`vorher() -> void`](../world/nachruestung.gd#L37) | Technik und Module, die erst noch gebaut werden: im Plan das Modell austauschen. |
| [`moebel() -> void`](../world/nachruestung.gd#L49) | Einrichtung steht schon: Netz und Kollision austauschen. Der Schneider liest beides erst danach. |
| [`nachher() -> void`](../world/nachruestung.gd#L87) |  |

### `world/netz.gd` · Netz

[Quelltext](../world/netz.gd) · 285 Zeilen · Basis `Node`

> Versorgungsnetz eines Schiffs: Strom, Treibstoff, Wasser und Luft, Daten. Regeln: - Eine Leitung besteht aus einzelnen Rohrstuecken. Fehlt eines oder ist es zerschnitten, fliesst dort nichts mehr. - Ein Geraet laeuft, wenn es heil, eingeschaltet und an alles angeschlossen ist, was es braucht. - Ein Pult steuert nur, was es ueber Strom und Datenleitung erreicht. - Lampen haengen in Reihe hinter dem Verteiler ihres Raums. Ein Schnitt durchs Kabel macht alles dahinter dunkel. - Aus offenen Treibstoff- und Wasserleitungen stroemt es, bis das Ventil zu oder die Quelle weg ist. Treibstoff brennt. - Steckbare Module (Batteriekern, Navigationscomputer) wirken, sobald sie im Fach sitzen.

**Signale:** `gemeldet(text: String)`

**Innere Klassen:** `Strang`, `Geraet`

| Funktion | Kommentar im Code |
|---|---|
| [`strang(medium: String, a: String, b: String, r: float) -> Strang`](../world/netz.gd#L57) |  |
| [`geraet(name_: String, titel: String) -> Geraet`](../world/netz.gd#L67) |  |
| [`static heil(n: Variant) -> bool`](../world/netz.gd#L75) |  |
| [`rechnen() -> void`](../world/netz.gd#L107) | Was ist versorgt? Quellen haengen selbst am Netz (Reaktor braucht Wasser, Wasser braucht Strom), deshalb wird gerechnet, bis sich nichts mehr aendert. |
| [`bruchstelle(at: Vector3, id: String, weit := 1.6) -> Array`](../world/netz.gd#L225) |  |
| [`flicken(q: Array) -> void`](../world/netz.gd#L239) |  |
| [`zeilen(g: Geraet) -> Array`](../world/netz.gd#L249) | Zeilen fuer die Anzeige am Pult: [Text, in Ordnung] |
| [`bedienen(g: Geraet) -> String`](../world/netz.gd#L268) | Taste B: das Pult schaltet, was es erreicht. Liefert eine Meldung. |

### `world/neu_alteisenmann.gd`

[Quelltext](../world/neu_alteisenmann.gd) · 1869 Zeilen · Basis `"res://world/haendlerbau.gd"`

> ALTEISENMANN Offener Schrottsammler mit zwei versetzten Magnetportalen. Zwei tiefe Längskufen tragen ein auswechselbares Arbeitsdeck. Seitlich ausgestellte Stahlwangen schützen die Schrottmulden. Unmöblierte Ausführung mit vollständiger Raumaufteilung, Innenverkleidung, Beleuchtung und betrieblicher Technik. Maße in Metern, Bug -Z, Oberseite +Y.

| Funktion | Kommentar im Code |
|---|---|
| [`bauen(werft: Neubau) -> void`](../world/neu_alteisenmann.gd#L65) |  |
| [`static namen() -> Dictionary`](../world/neu_alteisenmann.gd#L1804) |  |

### `world/neu_kolonialwaren.gd`

[Quelltext](../world/neu_kolonialwaren.gd) · 837 Zeilen · Basis `"res://world/haendlerbau.gd"`

> KOLONIALWAREN Ein fliegender Marktwagen mit gewoelbtem Streifendach, breiter Verkaufsseite und separatem Kundeneinstieg. Die Verkaufsklappe wird geoeffnet gebaut. Umschalt+K bewegt sie in unmittelbarer Naehe der Theke.

**Innere Klassen:** `Verkaufsklappe`

| Funktion | Kommentar im Code |
|---|---|
| [`bauen(werft: Neubau) -> void`](../world/neu_kolonialwaren.gd#L127) |  |
| [`static namen() -> Dictionary`](../world/neu_kolonialwaren.gd#L794) |  |

### `world/neu_nachtschwalbe.gd`

[Quelltext](../world/neu_nachtschwalbe.gd) · 1417 Zeilen · Basis `RefCounted`

> Nachtschwalbe Ziviler Flugfluegel mit zwei Suiten und einem durchgehenden Mittelgang. Alle Masse in Metern. Bug -Z, Steuerbord +X, oben +Y.

| Funktion | Kommentar im Code |
|---|---|
| [`bauen(w: Neubau) -> void`](../world/neu_nachtschwalbe.gd#L66) |  |
| [`static namen() -> Dictionary`](../world/neu_nachtschwalbe.gd#L1340) |  |

### `world/neu_nahtfalter.gd`

[Quelltext](../world/neu_nahtfalter.gd) · 1725 Zeilen · Basis `RefCounted`

> SENDA ORBITALTECHNIK NAHTFALTER 03 Kompakter Reparaturfalter mit zwei beweglichen Werkzeugfluegeln. Der Ursprung liegt in der Maschinenebene. Y = 0 ist die fertige Oberflaeche des Arbeitsdecks.

| Funktion | Kommentar im Code |
|---|---|
| [`static namen() -> Dictionary`](../world/neu_nahtfalter.gd#L58) |  |
| [`bauen(werft: Neubau) -> void`](../world/neu_nahtfalter.gd#L131) |  |

### `world/neu_packesel.gd`

[Quelltext](../world/neu_packesel.gd) · 1916 Zeilen · Basis `RefCounted`

> PACK ESEL II Kuestenschlepper im Asteroidenguertel. Vorverlegte, geneigte Fahrerkabine. Offene Ladeplattform mit drei unabhaengigen Spanngurten. Die vier Landebeine greifen an den seitlichen Laengstraegern an.

| Funktion | Kommentar im Code |
|---|---|
| [`bauen(werft: Neubau) -> void`](../world/neu_packesel.gd#L79) |  |
| [`static namen() -> Dictionary`](../world/neu_packesel.gd#L1849) |  |

### `world/neu_sonnenuhr.gd`

[Quelltext](../world/neu_sonnenuhr.gd) · 2338 Zeilen · Basis `RefCounted`

> MERIDIAN INSTRUMENTENMANUFAKTUR SONNENUHR · Messbühne M 36 Optische Werkstatt für die Vermessung geborgener Maschinen. Die Optiken sitzen auf abgestuften Instrumentensockeln. Radiale Rippen und eingelassene Kassetten gliedern den Messkreis. Die Bogenfüße besitzen eigene, verschraubte Widerlager. Die Maschinen hängen an profilierten Tragjochen. Null Grad ist der Bug. Die Teilung läuft in Zehnerschritten über Steuerbord nach achtern und über Backbord zurück.

| Funktion | Kommentar im Code |
|---|---|
| [`static namen() -> Dictionary`](../world/neu_sonnenuhr.gd#L87) |  |
| [`bauen(werft: Neubau) -> void`](../world/neu_sonnenuhr.gd#L136) |  |

### `world/neu_wasserhalle.gd`

[Quelltext](../world/neu_wasserhalle.gd) · 77 Zeilen · Basis `RefCounted`

> Wasserhalle: schlichter Pruefraum, sehr viel Wasser, zwei Schwallwaende. Wasser und Schwung: world/wasserschwung.gd Innen 14 x 6 x 6 m, Boden y = 0. Start der Figur mittig

| Funktion | Kommentar im Code |
|---|---|
| [`static namen() -> Dictionary`](../world/neu_wasserhalle.gd#L22) |  |
| [`bauen(werft: Neubau) -> void`](../world/neu_wasserhalle.gd#L26) |  |

### `world/neu_wasserkammer.gd`

[Quelltext](../world/neu_wasserkammer.gd) · 996 Zeilen · Basis `RefCounted`

> HYDROTECHNISCHE PRÜFKAMMER W 03 Lichte Maße 9 × 5 × 7 m Boden Y = 0 Prüffeld -Z · Ausstieg +Z · Rohrwand -X

| Funktion | Kommentar im Code |
|---|---|
| [`static namen() -> Dictionary`](../world/neu_wasserkammer.gd#L54) |  |
| [`bauen(werft: Neubau) -> void`](../world/neu_wasserkammer.gd#L87) |  |
| [`static CREME_FARBE() -> Color`](../world/neu_wasserkammer.gd#L499) |  |

### `world/neu_yacht.gd`

[Quelltext](../world/neu_yacht.gd) · 3593 Zeilen · Basis `RefCounted`

> AURELIA Zivile Langstreckenyacht mit zwei Schlafsuiten. Doppelsteuerstand mit tiefen Instrumententrägern, Seitenkonsolen, Mittelpedestal, mechanischen Steuerorganen und verglastem Bug. Bezugshöhe Y = 0 ist die fertige Fußbodenoberfläche. Bug nach -Z, Steuerbord nach +X.

| Funktion | Kommentar im Code |
|---|---|
| [`bauen(werft: Neubau) -> void`](../world/neu_yacht.gd#L139) |  |
| [`static namen() -> Dictionary`](../world/neu_yacht.gd#L3469) |  |

### `world/neubau.gd` · Neubau

[Quelltext](../world/neubau.gd) · 4851 Zeilen · Basis `Werft`

> Gemeinsame Werft fuer offene und geschlossene Arbeitsschiffe. Bezugssystem: +Y oben, -Z Bug, +X Steuerbord. Raumkaesten enthalten immer das lichte Innenmass.

**Innere Klassen:** `Baustil`, `NbTeil`, `NbKontakt`, `NbRing`, `Freiraum`, `NbKabel`, `NbWeg`

| Funktion | Kommentar im Code |
|---|---|
| [`static kasten(mitte: Vector3, groesse: Vector3) -> AABB`](../world/neubau.gd#L339) |  |
| [`static grenzen(a: Vector3, b: Vector3) -> AABB`](../world/neubau.gd#L343) |  |
| [`static flaeche(b: AABB, n: Vector3) -> Vector3`](../world/neubau.gd#L347) |  |
| [`static anschluss(b: AABB, n: Vector3, groesse: Vector3, delta: Vector3 = Vector3.ZERO, biss: float = 0.0) -> AABB`](../world/neubau.gd#L351) |  |
| [`static quer(n: Vector3) -> Basis`](../world/neubau.gd#L365) |  |
| [`static innenwand(innen: AABB, n: Vector3) -> AABB`](../world/neubau.gd#L369) |  |
| [`static aussenplatte(aussen: AABB, n: Vector3) -> AABB`](../world/neubau.gd#L382) |  |
| [`mass(id: String) -> AABB`](../world/neubau.gd#L393) |  |
| [`static auflage_y(mesh: Mesh, xf: Transform3D, feld: Rect2) -> float`](../world/neubau.gd#L447) | Hoechster Punkt der echten Dreiecke innerhalb einer XZ-Auflage. Das Rechteck liegt im Koordinatensystem von xf. Auch Schnittpunkte mitten in einer Dreieckskante werden erfasst. |
| [`modellauflage(id: String, feld: Rect2) -> float`](../world/neubau.gd#L482) |  |
| [`gedrehtes_mass(id: String, rot: Basis = Basis.IDENTITY, scl: Vector3 = Vector3.ONE) -> AABB`](../world/neubau.gd#L501) |  |
| [`bauteil(id: String) -> Node3D`](../world/neubau.gd#L513) |  |
| [`abmessung(id: String) -> AABB`](../world/neubau.gd#L522) |  |
| [`glattmaterial(tex_scale: float = 1.0, grime: float = 0.0, wear: float = 0.0) -> ShaderMaterial`](../world/neubau.gd#L600) |  |
| [`blechmaterial(s: Baustil = null) -> Material`](../world/neubau.gd#L623) |  |
| [`blechfarbe(s: Baustil, a: int, b: int, feld: int) -> Color`](../world/neubau.gd#L632) |  |
| [`block(id: String, b: AABB, farbe: Color, raum: String = "#haut", fase: float = 0.012, lack: bool = true, was: String = "", material: Material = null) -> AABB`](../world/neubau.gd#L647) |  |
| [`netzteil(id: String, k: MeshKit, ort: Vector3, rot: Basis, raum: String, m: Material) -> AABB`](../world/neubau.gd#L682) |  |
| [`modell(id: String, modell_id: String, basisflaeche: AABB, normale: Vector3, rot: Basis = Basis.IDENTITY, delta: Vector3 = Vector3.ZERO, raum: String = "#haut", biss: float = 0.0, m: Material = null, scl: Vector3 = Vector3.ONE) -> AABB`](../world/neubau.gd#L705) |  |
| [`modell_an(id: String, modell_id: String, xf: Transform3D, raum: String = "#haut", m: Material = null, scl: Vector3 = Vector3.ONE) -> AABB`](../world/neubau.gd#L737) |  |
| [`modul_an(id: String, modell_id: String, titel: String, kg: float, wert: int, xf: Transform3D, ecken: Array, raum: String, info: String = "") -> AABB`](../world/neubau.gd#L777) |  |
| [`tank_unter_deck(id: String, modell_id: String, titel: String, kg: float, wert: int, mitte_x: float, mitte_z: float, deck_y: float, konsolenhoehe: float, konsolenbreite: float, farbe: Color, info: String) -> AABB`](../world/neubau.gd#L834) | Tank mit zwei individuell bemessenen Aufhaengungen. Die Konsolenlaenge wird aus der realen Tankoberflaeche bestimmt. Die Halter bleiben die normalen abtrennbaren Modulhalter. |
| [`zylinder(id: String, a: Vector3, b: Vector3, radius: float, farbe: Color, raum: String = "#haut", radius_ende: float = -1.0, seiten: int = 16) -> AABB`](../world/neubau.gd#L931) | Geschlossener Drehkoerper zwischen zwei Anschlussflaechen. |
| [`profil_z(id: String, umriss: PackedVector2Array, z0: float, z1: float, farbe: Color, fase: float = 0.008, material: Material = null) -> AABB`](../world/neubau.gd#L957) | Ein geschlossener Traeger mit frei waehlbarem XY-Querschnitt. |
| [`raumkasten(raum: String, raumstil: String, innen: AABB, oeffnungen: Dictionary, s: Baustil, bug_offen: bool = false) -> AABB`](../world/neubau.gd#L1541) |  |
| [`portal(id: String, innen: AABB, n: Vector3, loch: Rect2, begehbar: bool = true) -> AABB`](../world/neubau.gd#L1592) |  |
| [`glasmaterial() -> StandardMaterial3D`](../world/neubau.gd#L1633) |  |
| [`fenster(id: String, innen: AABB, n: Vector3, loch: Rect2) -> AABB`](../world/neubau.gd#L1643) |  |
| [`prisma_x(id: String, x0: float, x1: float, umriss: PackedVector2Array, farbe: Color, m: Material, fase: float = 0.005) -> AABB`](../world/neubau.gd#L1722) | Ein Prisma mit beliebigem YZ-Querschnitt. Der Umriss besteht aus Punkten (z, y). |
| [`schraegfeld(id: String, gruppe: String, x0: float, x1: float, y0: float, y1: float, grund: float, steigung: float, t0: float, t1: float, farbe: Color, m: Material, fase: float = 0.005) -> AABB`](../world/neubau.gd#L1783) | z = grund + y * steigung Die Tiefenangaben messen senkrecht zur geneigten Wand. |
| [`schraegbug(id: String, innen: AABB, s: Baustil, ausladung: float, steigung: float, fenster_unten: float, fenster_oben: float, pfosten: float = 0.105, seitenrand: float = 0.22) -> AABB`](../world/neubau.gd#L1903) | Geneigte Front mit zwei Scheiben, Mittelpfosten, massiven Seitenwangen und getrennten Wandlagen. Der normale Raumkasten muss mit bug_offen gebaut sein. |
| [`deckenlicht(id: String, raum: String, innen: AABB, delta: Vector3 = Vector3.ZERO, s: Baustil = null) -> AABB`](../world/neubau.gd#L2068) |  |
| [`lichtband(id: String, raum: String, decke_y: float, x: float, z: float, laenge: float, s: Baustil, breite: float = 0.165) -> AABB`](../world/neubau.gd#L2106) | Flaches Leuchtenprofil mit zurueckgesetztem Diffusor. Das Profil sitzt mit seiner Rueckseite an der Decke. Gehaeuse und Lichtfeld bilden ein gemeinsames schneidbares Teil. |
| [`arbeitslicht(id: String, basisflaeche: AABB, n: Vector3, delta: Vector3, stromkreis: String, farbe: Color = Color(1.0, 0.82, 0.61)) -> AABB`](../world/neubau.gd#L2180) | Zusammengehoerige Leuchten koennen denselben Stromkreis benutzen. |
| [`geraet(q: Dictionary) -> void`](../world/neubau.gd#L2223) |  |
| [`echte_leitungen() -> void`](../world/neubau.gd#L2232) |  |
| [`netzanschluss(name_: String, teil_id: String, p: Vector3) -> void`](../world/neubau.gd#L2238) | Benannter Anschluss eines konkreten Geraets. Eine Dose darf mehrere Anschluesse besitzen. |
| [`netzdose(id: String, p: Vector3, mass_: Vector3, raum: String, farbe: Color = NB_EISEN) -> AABB`](../world/neubau.gd#L2250) |  |
| [`kabelraum(id: String, ab: int, raum: String) -> void`](../world/neubau.gd#L2305) | Wechsel des Montageraums ab einem bestimmten ursprünglichen Wegpunkt. Besonders für Leitungsdurchführungen zwischen Kabine und Außenhaut. |
| [`kabel(id: String, von: String, zu: String, weg: PackedVector3Array, raum: String = "#haut", radius: float = 0.028, daten: bool = false, bewegt: bool = false, durchhang: Vector3 = Vector3.DOWN, nur_daten: bool = false) -> void`](../world/neubau.gd#L3027) | Die Haltelaengen ergeben sich aus dem wirklichen Verlauf. Kein Kabel bekommt mehr als Cable.MAX Stuetzpunkte. |
| [`kabel_stellen(id: String, weg: PackedVector3Array) -> void`](../world/neubau.gd#L3346) | Mitwandernde Schellen eines Gelenkarms. Freie Schnittenden werden hierbei nie wieder festgesteckt. |
| [`kabel_abwerfen(id: String, ab_marke: int) -> void`](../world/neubau.gd#L3394) | Nach einem mechanischen Abriss fehlen die folgenden Schellen. |
| [`rohrweg(id: String, medium: String, von: String, zu: String, weg: PackedVector3Array, raum: String = "#haut", radius: float = 0.074, wand: float = 0.012) -> void`](../world/neubau.gd#L3503) |  |
| [`zange(id: String, pult_id: String, steuerung_id: String, halbabstand: float, wurzel_y: float, wurzel_z: float, raum: String = "kabine") -> void`](../world/neubau.gd#L3768) |  |
| [`stromschiene(id: String, von: String, zu: String, a: Vector3, b: Vector3, querschnitt: Vector3, raum: String = "#haut") -> void`](../world/neubau.gd#L3866) |  |
| [`kabelkanal(id: String, raum: String, a: Vector3, b: Vector3, n: Vector3, farben: Array[Color], breite: float = 0.145) -> void`](../world/neubau.gd#L3922) | Offener Leitungskanal auf einer Wand oder Decke. a und b liegen auf der Montageebene. n zeigt von der Montageebene in den Raum. Die drei Adern werden getrennt aufgebaut. |
| [`freiraum(id: String, b: AABB, auslassen: String = "") -> void`](../world/neubau.gd#L3993) |  |
| [`static ring_mischen(a: NbRing, b: NbRing, t: float) -> NbRing`](../world/neubau.gd#L4021) |  |
| [`ringplatte(id: String, a: PackedVector3Array, b: PackedVector3Array, farbe: Color, raum: String = "#haut", material: Material = null, wurzel: bool = false) -> AABB`](../world/neubau.gd#L4063) | Zwei Vierecke mit gleicher Umlaufrichtung bilden einen geschlossenen, einzeln schneidbaren Koerper. |
| [`ringseite(id: String, a: NbRing, b: NbRing, s: float, y0: float, y1: float, t0: float, t1: float, farbe: Color, raum: String, material: Material, wurzel: bool = false, fuge_hinten: float = 0.0) -> AABB`](../world/neubau.gd#L4137) |  |
| [`ringdeck(id: String, a: NbRing, b: NbRing, oben: bool, t0: float, t1: float, anteil0: float, anteil1: float, farbe: Color, raum: String, material: Material, wurzel: bool = false, fuge_hinten: float = 0.0) -> AABB`](../world/neubau.gd#L4190) |  |
| [`rumpfabschnitt(id: String, a: NbRing, b: NbRing, s: Baustil, raum: String, bb: int = 0, sb: int = 0, muster: int = 0) -> void`](../world/neubau.gd#L4223) | Ein vollstaendiges Laengsfeld mit achtseitigem Querschnitt. Seitenmaske: 0 = geschlossen, 1 = Fenster, 2 = freier Durchgang. bb und sb betreffen jeweils nur das senkrechte Mittelfeld. |
| [`pruefen_und_verbinden() -> void`](../world/neubau.gd#L4690) |  |

### `world/neubautragwerk.gd` · NeubauTragwerk

[Quelltext](../world/neubautragwerk.gd) · 46 Zeilen · Basis `Tragwerk`

> Freies Schiff ohne Ankerteil: der groesste zusammenhaengende Rest bleibt stehen, alles davon Getrennte loest sich. Im alten Tragwerk hing alles an den Raumkaesten. Hier gab es dafuer ein oder zwei Teile, mit denen das ganze Schiff zerfiel.

### `world/pace.gd` · Pace

[Quelltext](../world/pace.gd) · 25 Zeilen · Basis `RefCounted`

> Teilt lange Rechnungen in Haeppchen: nach ein paar Millisekunden geht es im naechsten Bild weiter. Noetig im Browser ohne Hintergrund-Threads. Auf dem Desktop rechnet der Schneider ohne Pace im Hintergrund.

| Funktion | Kommentar im Code |
|---|---|
| [`static make(t: SceneTree, usec := 9000) -> Pace`](../world/pace.gd#L11) |  |
| [`due() -> bool`](../world/pace.gd#L19) |  |
| [`rest() -> void`](../world/pace.gd#L23) |  |

### `world/pruefschiff.gd` · Pruefschiff

[Quelltext](../world/pruefschiff.gd) · 1205 Zeilen · Basis `Werft`

> Baut jedes Schiff aus tools/schiffbau.py, nicht nur das Pruefschiff. Schiff nach KONZEPT_MODULE.md: mehrere, auch schraege Rumpfteile, alle Modularten, jede Leitung von Anschluss zu Anschluss. Der Plan kommt aus tools/plan_pruefschiff.py, die Modularten aus data/module.json. - Kabelbaeume fuehren Strom und Daten zugleich: ein Schnitt trennt beides. - Rohre bestehen aus gebogenen Stuecken mit Muffen und haengen an Schellen. - Module haengen an Halterungen. Fehlt, woran eine Halterung sitzt, haelt sie nicht mehr. - Wird ein Modul ausgebaut, bleibt am offenen Rohr ein Leck. - Einstellungen und ihre Folgen rechnet das Stellwerk (world/stellwerk.gd), hier steht nur, wie sie aussehen.

| Funktion | Kommentar im Code |
|---|---|
| [`leitung(a: Vector3, b: Vector3, r: float, medium: String, flick := false, raum := "zw") -> Node3D`](../world/pruefschiff.gd#L777) | Flicken: Eine Drahtspule verbindet Strom und Daten zugleich. |

### `world/pruefstand.gd`

[Quelltext](../world/pruefstand.gd) · 122 Zeilen · Basis `Node3D`

> Schneidpruefstand an der Rueckwand des Hangars im Wrack: sechs Stationen, jede fuer eine Art zu schneiden, von rechts nach links (Blick zur Rueckwand, +Z: rechts ist -X). Hinter der dritten steht die Sprengkiste, ohne sie fehlen Ladungen, Minen und Blasterzellen fuer den Rest. Nichts ist verboten: Wer eine Station anders loest, bekommt eine gelbe statt einer gruenen Lampe. Der Stand steht bei jedem Besuch wieder heil da, seine Teile sind nichts wert. sprengzeug.gd legt ihn an.

| Funktion | Kommentar im Code |
|---|---|
| [`static passt(l: Level) -> bool`](../world/pruefstand.gd#L27) |  |

### `world/raetselbau.gd`

[Quelltext](../world/raetselbau.gd) · 1001 Zeilen · Basis `RefCounted`

> Zusätzliche Einbauten des Rätselschiffs. vorher() baut die Körper und Leitungen. nachher() verbindet sie mit dem fertigen Stellwerk.

| Funktion | Kommentar im Code |
|---|---|
| [`vorher(l: Level) -> void`](../world/raetselbau.gd#L15) |  |
| [`nachher() -> void`](../world/raetselbau.gd#L31) |  |

### `world/rumpf.gd` · Rumpf

[Quelltext](../world/rumpf.gd) · 578 Zeilen · Basis `RefCounted`

> Gerippe und Huelle einer Sektion: Spanten, Traeger, Halterungen fuer die Raumkaesten und verschraubte Huellenfelder. Ein Schiff aus der Werft hat einen Rumpf. Das Wrack besteht aus mehreren, die auch quer oder senkrecht stehen koennen (lage).

| Funktion | Kommentar im Code |
|---|---|
| [`ort(at: Vector3) -> Vector3`](../world/rumpf.gd#L22) |  |
| [`bauen() -> void`](../world/rumpf.gd#L26) |  |
| [`drin(at: Vector3) -> bool`](../world/rumpf.gd#L32) | Liegt ein Punkt der Welt im Achteck dieses Rumpfs? |
| [`viertel_bei(s: float, e: Vector3) -> Node3D`](../world/rumpf.gd#L144) |  |
| [`naechster(at: Vector3) -> Node3D`](../world/rumpf.gd#L153) | Naechster Spant, der an dieser Stelle noch steht. |
| [`blende() -> void`](../world/rumpf.gd#L371) | Eine unsichtbare Blende aus allen heilen Feldern dieser Sektion. |
| [`ohne(n: Node3D) -> void`](../world/rumpf.gd#L387) |  |
| [`an_huelle(n: Node3D) -> void`](../world/rumpf.gd#L557) | Anbauten draussen haengen am naechsten Huellenfeld. Faellt das, fallen sie mit. |

### `world/scanner.gd` · Scanner

[Quelltext](../world/scanner.gd) · 201 Zeilen · Basis `Node3D`

> "Beam Emittance": gruene Punktwolke dessen, was hinter der Wand liegt. Eng gebuendelt schaut der Strahl tief und scharf, weit aufgefaechert zeigt er viel, aber flach und verrauscht. Dichtes leuchtet heller. Nahe am laufenden Reaktor ueberstrahlt das Bild.

**Aufzählungen:** `{ OFF, TIGHT, WIDE }`

| Funktion | Kommentar im Code |
|---|---|
| [`next() -> void`](../world/scanner.gd#L60) |  |
| [`static cloud(m: Mesh) -> ArrayMesh`](../world/scanner.gd#L67) | Punkte gleichmaessig auf der Oberflaeche, einmal je Netz. |
| [`update(cam: Camera3D) -> void`](../world/scanner.gd#L107) |  |
| [`warn(a: Vector3, b: Vector3, skip: Object) -> String`](../world/scanner.gd#L183) | Was liegt hinter der Flaeche im Weg des Strahls? Nur, was der Scanner schon gezeigt hat. |

### `world/schichtzettel.gd` · Schichtzettel

[Quelltext](../world/schichtzettel.gd) · 134 Zeilen · Basis `CanvasLayer`

> Aufgabenzettel fuer einen Ort: zeigt oben rechts den naechsten Schritt, zaehlt mit und zahlt am Ende einmal eine Praemie. Die Reihenfolge ist nur ein Vorschlag, jeder Schritt zaehlt, sobald er erfuellt ist. Was geschafft ist, bleibt es. var z := Schichtzettel.neu(level, "abbau", "Schicht auf der Abbaustation", 120) z.schritt("Bohrlafette einschalten", func() -> bool: return ..., func() -> String: return "12 von 60 kg") z.schritt("...", func() -> bool: ..., Callable(), 150)      Praemie schon nach diesem Schritt Abgeschlossene Zettel stehen in Ausruestung.hat ("et_NAME") und reisen im Spielstand mit.

**Innere Klassen:** `Schritt`

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(l: Level, id_: String, titel_: String, lohn_: int) -> Schichtzettel`](../world/schichtzettel.gd#L29) |  |
| [`static erledigt(id_: String) -> bool`](../world/schichtzettel.gd#L39) |  |
| [`schritt(text: String, fertig: Callable, stand := Callable(), lohn_ := 0, wie := Callable()) -> void`](../world/schichtzettel.gd#L43) |  |
| [`uhr() -> String`](../world/schichtzettel.gd#L102) |  |

### `world/schnittstand.gd` · Schnittstand

[Quelltext](../world/schnittstand.gd) · 376 Zeilen · Basis `RefCounted`

> Was am Ort zerschnitten ist, ueberlebt den Ortswechsel. Jeder Ort baut sich immer gleich auf; hier steht nur, was danach anders ist: Loecher und Schlitze in Waenden, feste Teile, Kabel, Halterungen, geflickte Leitungen und lose Stuecke. Ablauf: anfang() gleich nach dem Aufbau, laden() mit dem Stand vom letzten Besuch, merken() beim Verlassen. Netze und Formen werden nicht kopiert, der Stand haelt sie nur fest. speicher.gd schreibt ihn auf die Festplatte. Angefangene Schnitte an festen Teilen und Beute gehen verloren, solange nichts abgetrennt ist. Schlitze in Waenden bleiben.

| Funktion | Kommentar im Code |
|---|---|
| [`anfang(l: Level) -> void`](../world/schnittstand.gd#L41) |  |
| [`merken(alt: Dictionary, da: Dictionary, ohne: Array) -> Dictionary`](../world/schnittstand.gd#L78) | da: Schluessel der Beute, die der Ort selbst wieder hinlegt. ohne: was mit auf die Reise geht. |
| [`laden(st: Dictionary) -> void`](../world/schnittstand.gd#L189) |  |
| [`form(l: Loot, st: Dictionary) -> void`](../world/schnittstand.gd#L361) | Beute, die der Ort wieder hinlegt, der aber schon ein Stueck fehlt. |

### `world/seam.gd` · Seam

[Quelltext](../world/seam.gd) · 79 Zeilen · Basis `MultiMeshInstance3D`

> Gluehende Schnittspur auf der Oberflaeche: ein Ringpuffer kurzer Streifen, die abkuehlen und verblassen.

| Funktion | Kommentar im Code |
|---|---|
| [`lift() -> void`](../world/seam.gd#L32) |  |
| [`trace(p: Vector3, n: Vector3, body: Object, seite := 0) -> void`](../world/seam.gd#L37) | seite 1: Austritt auf der Rueckseite |
| [`clear_on(body: Object) -> void`](../world/seam.gd#L75) | Nach dem Auftrennen glueht die Schnittflaeche selbst, die Spur darauf verschwindet. |

### `world/ship.gd` · Ship

[Quelltext](../world/ship.gd) · 298 Zeilen · Basis `Node3D`

> Begehbares, frei fliegendes Schiff. In Fahrt folgt es seiner Bahn und ist innen verstaut. Kommt der Marder nahe, haelt der Autopilot an: Dann steht das Schiff fest im Raum, alles ist begehbar und schneidbar wie im Wrack, und nichts wackelt. Beschaedigte Schiffe fliegen nicht mehr weiter.

| Funktion | Kommentar im Code |
|---|---|
| [`static make(l: Level, id_: String, lane: Array) -> Ship`](../world/ship.gd#L39) |  |
| [`build() -> void`](../world/ship.gd#L54) |  |
| [`part(mesh: String, at: Vector3, rot := Vector3.ZERO, exact := false, parent: Node3D = null, solid := true, mat: Material = null) -> Node3D`](../world/ship.gd#L101) | Ein Teil an Bord. exact: Kollision genau wie das Netz (Rahmen, Schalen). |
| [`lamp(at: Vector3, c: Color, e: float, r: float) -> void`](../world/ship.gd#L130) |  |
| [`stow(l: Loot, at: Vector3, rot := Vector3.ZERO) -> void`](../world/ship.gd#L146) | Loses an Bord: wird waehrend der Fahrt festgehalten. |
| [`enlist() -> void`](../world/ship.gd#L155) | Nach dem Bau der Welt: alle Teile beim Schneider anmelden. |
| [`local(p: Vector3) -> Vector3`](../world/ship.gd#L187) |  |
| [`gap(p: Vector3) -> float`](../world/ship.gd#L198) | Abstand zum Rumpf. |
| [`aboard(p: Vector3) -> bool`](../world/ship.gd#L203) |  |
| [`core(p: Vector3) -> bool`](../world/ship.gd#L212) | Gehoert dieser Punkt der Aussenschale noch zum Kern des Schiffs? |
| [`load_list() -> Array`](../world/ship.gd#L291) | Was liegt im Laderaum? [Anzahl, Gewicht, Wert] |

### `world/ship_arm.gd` · ShipArm

[Quelltext](../world/ship_arm.gd) · 212 Zeilen · Basis `Node3D`

> Greifarm auf dem Schiffsdach: Drehkranz, Ober- und Unterarm, Hand mit zwei Fingern. Gesteuert wird die Klaue, die Gelenke folgen.

| Funktion | Kommentar im Code |
|---|---|
| [`enlist() -> void`](../world/ship_arm.gd#L51) |  |
| [`whole() -> bool`](../world/ship_arm.gd#L58) |  |
| [`steer(dir: Vector3, dt: float) -> void`](../world/ship_arm.gd#L110) | Klaue verschieben (Weltrichtung, 0..1). Sie bleibt an Waenden haengen, statt hindurchzufahren. |
| [`grip() -> void`](../world/ship_arm.gd#L139) | Klaue schliessen oder oeffnen. |
| [`release() -> void`](../world/ship_arm.gd#L166) |  |

### `world/ship_fit.gd` · ShipFit

[Quelltext](../world/ship_fit.gd) · 151 Zeilen · Basis `RefCounted`

> Einrichtung der Schiffe. Rueckseiten der Moebel liegen bei +Z, alle Orte in Schiffsmassen.

| Funktion | Kommentar im Code |
|---|---|
| [`static fit(s: Ship) -> void`](../world/ship_fit.gd#L10) |  |

### `world/ship_plans.gd` · ShipPlans

[Quelltext](../world/ship_plans.gd) · 65 Zeilen · Basis `RefCounted`

> Bauplaene der begehbaren Schiffe. Aussen bleiben die Modelle nach den Skizzen des Autors, innen werden Raeume ausgehoehlt. Alles in Metern, bezogen auf den Schiffsmittelpunkt, Bug nach -Z. teile: [Name, Funktionen des Modells]; raeume: [Name, von, bis, Stil]; frei: nur ausgehoehlt (Scheiben, Luken)

| Funktion | Kommentar im Code |
|---|---|
| [`static of(id: String) -> Dictionary`](../world/ship_plans.gd#L10) |  |
| [`static kit(id: String, teil: String) -> MeshKit`](../world/ship_plans.gd#L34) | Ein Aussenteil in Schiffsmassen, noch massiv. |
| [`static hollow(id: String) -> Array[AABB]`](../world/ship_plans.gd#L55) | Alles, was ausgehoehlt wird: Raeume samt Wandstaerke, Luken, Scheiben. |

### `world/sight.gd` · Sight

[Quelltext](../world/sight.gd) · 278 Zeilen · Basis `Node`

> Zeichnet nur, was vom aktuellen Raum aus sichtbar sein kann. Raeume sind ueber ihre Oeffnungen verbunden. Fuer den Blick nach draussen zaehlt nicht der Raum, sondern die Sichtlinie: von der Kamera durch Tueren, Fenster und Schnittloecher.

| Funktion | Kommentar im Code |
|---|---|
| [`setup(l: Level) -> void`](../world/sight.gd#L25) |  |
| [`join(a: String, b: String) -> void`](../world/sight.gd#L84) |  |
| [`opened(a: String, b: String, gap := PackedVector3Array()) -> void`](../world/sight.gd#L96) | Ein Loch in der Wand: ab jetzt sieht man hindurch. |
| [`add(n: Node3D, r: String) -> void`](../world/sight.gd#L106) |  |
| [`room_at(p: Vector3, grow := 0.0) -> String`](../world/sight.gd#L124) |  |
| [`room_seen(r: String, from: String) -> bool`](../world/sight.gd#L215) |  |
| [`update(eye: Vector3) -> void`](../world/sight.gd#L232) |  |
| [`update_loot(tick: int) -> void`](../world/sight.gd#L275) | Loses wandert zwischen Raeumen, deshalb laufend pruefen (ein Teil pro Bild). |

### `world/slicer.gd` · Slicer

[Quelltext](../world/slicer.gd) · 2147 Zeilen · Basis `RefCounted`

> Trennt beliebige Dreiecksnetze entlang der Strahlbahn. Reine Rechenarbeit ohne Knoten, laeuft im Hintergrund. Keil (Wedge) = ebenes Stueck der Strahlbahn: {n, d, q: [4 Eckpunkte]}. Kurven bestehen aus mehreren Keilen. Netz = {v, n, c, uv, uv2} als Dreiecksliste (drei Eintraege pro Dreieck). Zusammenhang: ein feines Gitter aus Oberflaechenzellen. Der Strahl kappt Verbindungen; was keine mehr hat, ist ab.

| Funktion | Kommentar im Code |
|---|---|
| [`static soup(m: Mesh) -> Dictionary`](../world/slicer.gd#L12) |  |
| [`static soup_of(raw: Array, pace: Pace = null) -> Dictionary`](../world/slicer.gd#L19) |  |
| [`static to_mesh(s: Dictionary) -> ArrayMesh`](../world/slicer.gd#L54) |  |
| [`static wedge(a0: Vector3, b0: Vector3, b1: Vector3, a1: Vector3) -> Dictionary`](../world/slicer.gd#L69) |  |
| [`static in_quad(w: Dictionary, p: Vector3, eps := 0.0) -> bool`](../world/slicer.gd#L80) | Liegt p (auf der Keilebene) innerhalb des Vierecks? |
| [`static crosses(w: Dictionary, a: Vector3, b: Vector3, eps := 0.0) -> bool`](../world/slicer.gd#L92) |  |
| [`static samples(a: Vector3, b: Vector3, c: Vector3, step: float) -> PackedVector3Array`](../world/slicer.gd#L104) | Tastpunkte auf einem Dreieck, Abstand hoechstens step. Schmale Dreiecke brauchen nur eine Reihe. |
| [`static lattice(v: PackedVector3Array, pace: Pace = null, fine := 24.0) -> Dictionary`](../world/slicer.gd#L146) |  |
| [`static sever(g: Dictionary, ws: Array, pace: Pace = null) -> int`](../world/slicer.gd#L229) |  |
| [`static im_kegel(k: Dictionary, p: Vector3) -> Array`](../world/slicer.gd#L265) | Schnittkoerper einer geschlossenen Form in Koordinaten eines Teils. lage: vom Teil auf die Zeichenebene. Darin ist er eine Pyramide mit der Spitze im Auge ueber dem Umriss poly, abgeschnitten bei z0 (vorn) und z1 (Ende des Strahls). Liefert [liegt p in der Pyramide, Tiefe z]. |
| [`static stanzen(g: Dictionary, k: Dictionary, v: PackedVector3Array, pace: Pace = null) -> int`](../world/slicer.gd#L308) | Ausstanzen: Fuer jeden Knoten steht rechnerisch fest, ob er innen liegt. Jede Verbindung von innen nach aussen, die der Strahl ueberstreicht, wird gekappt, eine Luecke kann dabei nicht bleiben. Hinter dem Strahlende haelt das Stueck noch am Grund, aber nur, wenn dort Material ist. Endet der Strahl im Hohlraum einer Doppelwand, verbindet das Gitter beide Waende bloss ueber Luft. v: Netz des Teils. Liefert, wie viele neu gekappt sind. |
| [`static beteiligt(g: Dictionary, w: Dictionary) -> bool`](../world/slicer.gd#L341) | Liegt auf diesem Keil schon eine gekappte Verbindung? Dann hat eine fruehere Bahn sie erledigt, er gehoert trotzdem dazu. |
| [`static hold(g: Dictionary, w: Dictionary) -> float`](../world/slicer.gd#L354) | Anteil der Verbindungen quer zur Ebene des Keils, die noch halten. |
| [`static flood(g: Dictionary) -> PackedInt32Array`](../world/slicer.gd#L371) |  |
| [`static ruecken(s: Dictionary, w: Dictionary, alte: Array, lang: float, pace: Pace = null) -> void`](../world/slicer.gd#L557) | Kompletter Schnitt eines Koerpers. parts leer: er haengt noch zusammen. g.comp sagt danach, welche Zelle zu welchem Teil gehoert. Liegen Ecken des Koerpers genau auf der Schnittebene (Rohr laengs durch die Mitte), ist an ihnen nicht zu entscheiden, was oben und was unten ist. Darum rueckt eine neue Ebene in die naechste Luecke, hoechstens 0,04 % der Koerperlaenge. |
| [`static cut_solid(s: Dictionary, g: Dictionary, ws: Array, now: float, kerf := 0.0, pace: Pace = null) -> Array`](../world/slicer.gd#L611) |  |
| [`static treffer(v: PackedVector3Array, ws: Array, pace: Pace = null) -> AABB`](../world/slicer.gd#L652) | Wo die Keile die Oberflaeche wirklich treffen. Leerer Quader: nirgends. |
| [`static lupe(s: Dictionary, g: Dictionary, ws: Array, now: float, kerf: float, pace: Pace = null, stanzen_ := []) -> Array`](../world/slicer.gd#L689) | Kleine Kerne in grossen Teilen: rund um den Schnitt noch einmal mit feinem Gitter nachsehen. Was dort abgetrennt ist und den Rand des Ausschnitts nicht beruehrt, faellt heraus. Teil 0 ist immer der Rest. Leer: es haengt noch alles. Der Ausschnitt umfasst die neuen Keile und alles, was daran anschliesst, aber keine alten Schnitte anderswo. |
| [`static divide(s: Dictionary, ws: Array, n: int, pick: Callable, now: float, eps: float, g := {}, comp := PackedInt32Array(), kerf := 0.0, kerf_from := 0, pace: Pace = null) -> Array`](../world/slicer.gd#L830) | Verteilt alle Dreiecke auf n Teile und verschliesst die Schnittflaechen. |
| [`static fill(seg: Array, snap: float, einzeln := false) -> Array`](../world/slicer.gd#L1715) | Fuellt gerichtete Kanten streifenweise (Windungszahl), mit Loechern und ineinander steckenden Koerpern. |
| [`static inherit(g: Dictionary, comp: PackedInt32Array, part: int, s: Dictionary, ws: Array, pace: Pace = null) -> Dictionary`](../world/slicer.gd#L1781) | Gitter fuer ein abgetrenntes Stueck: seine Zellen samt schon gekappter Verbindungen, dazu neue Zellen auf der Schnittflaeche. |
| [`static moved(g: Dictionary, scl: float, shift: Vector3) -> Dictionary`](../world/slicer.gd#L1860) | Gitter mitskalieren und verschieben (gleichmaessige Skalierung). |
| [`static sweep(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3, c0: Array, c1: Array, more: float, plane := {}) -> Dictionary`](../world/slicer.gd#L1873) | Strahlstueck zwischen zwei Stellungen als Keil. c0/c1: Teil des Strahls nahe am Koerper, bestimmt die Ebene. |
| [`static weite(c0: Array, c1: Array) -> Vector3`](../world/slicer.gd#L1889) | Bewegung des Strahls am Koerper zwischen zwei Stellungen. |
| [`static laenger(w: Dictionary, weit: float) -> Dictionary`](../world/slicer.gd#L1912) | Dieselbe Bahn, am Ende um dieses Stueck verlaengert. |
| [`static teilen(w: Dictionary, more: float) -> Array`](../world/slicer.gd#L1925) | Kreuzen sich Anfang und Ende der Bahn (das Teil dreht sich um einen Punkt auf dem Strahl), sind es zwei Dreiecke. |
| [`static finish(parts: Array, scl: Vector3, recenter: Array, pace: Pace = null) -> void`](../world/slicer.gd#L1947) | Macht aus rohen Teilen fertige Stuecke: skaliert, zentriert, mit Huelle, Volumen und Ausdehnung. |
| [`static recentre(o: Dictionary) -> void`](../world/slicer.gd#L1974) | Ein fertiges Stueck auf seine Mitte schieben, ohne Volumen und Huelle neu zu rechnen. |
| [`static volume(v: PackedVector3Array) -> float`](../world/slicer.gd#L1985) |  |
| [`static hull_points(v: PackedVector3Array) -> PackedVector3Array`](../world/slicer.gd#L1993) | Wenige Randpunkte fuer eine konvexe Huelle. |
| [`static exact(v: PackedVector3Array) -> ConcavePolygonShape3D`](../world/slicer.gd#L2016) | Genaue Form fuer Festes: das Netz selbst. |
| [`static blocks(v: PackedVector3Array, box: AABB, hull: PackedVector3Array, pace: Pace = null) -> Array`](../world/slicer.gd#L2025) | Hohle, durchloecherte oder winklige Teile bekommen statt einer geschlossenen Huelle viele kleine: die Oberflaeche wird auf ein grobes Raster verteilt, jede belegte Zelle ergibt einen Block. |

### `world/spinne.gd` · Spinne

[Quelltext](../world/spinne.gd) · 587 Zeilen · Basis `RigidBody3D`

> Huellenkrabbler, Modell models/ut_spinne.gd Laufen: acht Beine mit eigenem Halt, zwei Vierergruppen im Wechsel Halt ab drei Beinen, sonst freier Flug Krallen: Risse im Stahl, mehrfach an derselben Stelle ein Loch Reiten: E auf- und absteigen, W A S D, Umschalt, Leertaste Sprung, R Spinne schlaff

**Innere Klassen:** `Bein`

| Funktion | Kommentar im Code |
|---|---|
| [`static setzen(lv: Level, at: Vector3, auf := Vector3.UP) -> Spinne`](../world/spinne.gd#L63) |  |
| [`sattel() -> Vector3`](../world/spinne.gd#L496) |  |
| [`aufsitzen(f: Player) -> void`](../world/spinne.gd#L512) |  |
| [`absteigen() -> void`](../world/spinne.gd#L530) |  |

### `world/stasefeld.gd`

[Quelltext](../world/stasefeld.gd) · 106 Zeilen · Basis `Node`

> Stasefeld der Abbaustation (KONZEPT_UTILITY.md): Der Rahmen ut_stasebox hält in seiner Mitte einen Würfel von 1,1 m still. Was darin liegt oder treibt, kommt zur Ruhe, auch Bruchstücke, die dort beim Schneiden entstehen: Sie bleiben, wo sie sind. Greifen geht weiter, wer ein Stück herausnimmt, hat es wieder frei. Stufen: aus, träge (höchstens 6 cm/s), voll (steht). Kommt vom Bauskript wie abbau_innen.gd: level, teile, werk.

### `world/steckfach.gd` · Steckfach

[Quelltext](../world/steckfach.gd) · 84 Zeilen · Basis `Node3D`

> Fach fuer ein steckbares Modul. Ein passendes, heiles Teil rastet ein: davor loslassen, hinhalten oder B. Zwei Klemmen halten es. Durchtrennt oder abgerissen ist es wieder lose, und das Geraet dahinter faellt aus.

| Funktion | Kommentar im Code |
|---|---|
| [`setzen(l: Loot, sofort := false) -> void`](../world/steckfach.gd#L15) |  |
| [`freigeben() -> bool`](../world/steckfach.gd#L41) | Das Gestell ist zerschnitten: was im Fach steckt, kommt frei. |
| [`pruefen() -> bool`](../world/steckfach.gd#L56) | true, wenn sich etwas geaendert hat. |
| [`passt(l: Loot, weit: float) -> bool`](../world/steckfach.gd#L73) |  |
| [`einstecken(l: Loot) -> void`](../world/steckfach.gd#L78) | Aus der Pfote oder frei schwebend |

### `world/stellwerk.gd` · Stellwerk

[Quelltext](../world/stellwerk.gd) · 750 Zeilen · Basis `Netz`

> Bordnetz mit Einstellungen, Regeln in KONZEPT_MODULE.md. Welche Stufen es gibt, steht im Steckbrief (tools/steckbriefe.py). - Strom: Jede Quelle liefert so viele kW, wie sie kann. Reicht es nicht, faellt aus, was den hoechsten Rang hat. - Druck: Tanks geben 3 bar, die Pumpe hebt ihn an, der Druckregler begrenzt ihn. Triebwerke brauchen rund 4 bar. - Waerme: Reaktor und Triebwerke werden heiss, wenn Leistung und Kuehlung nicht zusammenpassen, und schalten ab. - Vorrat: Tanks und Akkubank werden leer. Lecks kosten Vorrat, und damit Gewicht und Wert des Tanks. Was wann ausfaellt, steht hier. Wie es aussieht, macht das Schiff ueber `gestellt`.

**Signale:** `gestellt(g: Netz.Geraet)`

**Innere Klassen:** `Stellung`

| Funktion | Kommentar im Code |
|---|---|
| [`anlegen(g: Netz.Geraet, artname: String, art: Dictionary) -> Stellung`](../world/stellwerk.gd#L65) |  |
| [`stufe(name_: String, einstellung: String, sonst := 1) -> int`](../world/stellwerk.gd#L83) |  |
| [`einstellungen(g: Netz.Geraet) -> Array`](../world/stellwerk.gd#L91) | Alle Einstellungen eines Geraets: [Schluessel, Titel, Stufen, Folgen]. Verteiler haben eine je belegtem Abgang. |
| [`lampen_an(x: String) -> void`](../world/stellwerk.gd#L117) | Das Lampenkabel dieses Verteilers beginnt an diesem Abgang. |
| [`licht_offen(g: Netz.Geraet) -> bool`](../world/stellwerk.gd#L121) |  |
| [`stellen(g: Netz.Geraet, einstellung: String, wert: int) -> void`](../world/stellwerk.gd#L130) |  |
| [`fern(g: Netz.Geraet) -> Array[Netz.Geraet]`](../world/stellwerk.gd#L143) | Geraete, die sich vom Steuercomputer aus einstellen lassen: alle, zu denen sein Signal kommt. |
| [`bedienbar(g: Netz.Geraet) -> bool`](../world/stellwerk.gd#L157) |  |
| [`hinweis(g: Netz.Geraet) -> String`](../world/stellwerk.gd#L161) |  |
| [`bedienen(g: Netz.Geraet) -> String`](../world/stellwerk.gd#L172) |  |
| [`zeilen(g: Netz.Geraet) -> Array`](../world/stellwerk.gd#L195) |  |
| [`wert(g: Netz.Geraet, k: String) -> int`](../world/stellwerk.gd#L209) |  |
| [`zustand(g: Netz.Geraet) -> Array`](../world/stellwerk.gd#L214) | Messwerte am Geraet: [Text, in Ordnung] |
| [`rechnen() -> void`](../world/stellwerk.gd#L247) |  |
| [`neu_verdrahtet() -> void`](../world/stellwerk.gd#L277) | Nach dem Aufbau kam ein Geraet oder Kabel dazu oder weg. |
| [`neu_rechnen() -> void`](../world/stellwerk.gd#L284) |  |
| [`last(s: Stellung) -> float`](../world/stellwerk.gd#L428) |  |
| [`leistung(s: Stellung) -> float`](../world/stellwerk.gd#L440) |  |
| [`versorgung(g: Netz.Geraet) -> Array`](../world/stellwerk.gd#L462) | [kW Angebot, kW Bedarf, Verbraucher] in dem Teil des Netzes, an dem diese Quelle haengt. |
| [`triebwerksdruck(s: Stellung) -> float`](../world/stellwerk.gd#L543) | Druck am Triebwerk. Schiffe ohne Treibstoffpumpe haben eine im Triebwerk, dort stimmt er immer. |
| [`schub(g: Netz.Geraet) -> Dictionary`](../world/stellwerk.gd#L548) | Schub eines Triebwerks: {kraft 0..1, stottert, gemisch, waerme} |
| [`flicken(q: Array) -> void`](../world/stellwerk.gd#L583) |  |
| [`schritt(dt: float) -> void`](../world/stellwerk.gd#L599) |  |
| [`stufe_wasser(g: Netz.Geraet) -> int`](../world/stellwerk.gd#L618) | Kuehlung, die das Wasser hergibt: so hoch wie der Durchfluss des Aufbereiters, ohne Wasser keine. |

### `world/stichflamme.gd` · Stichflamme

[Quelltext](../world/stichflamme.gd) · 345 Zeilen · Basis `Node3D`

> Brennender Strahl aus einer Leitung oder einem Tank. Trifft er auf eine Flaeche, laeuft das Feuer dort flach auseinander: Ohne Schwere folgt es dem Schwung des Strahls, nicht der heissen Luft. Es heizt, was es trifft, und hinterlaesst Russ. Endet die Quelle, faellt die Flamme in sich zusammen.

| Funktion | Kommentar im Code |
|---|---|
| [`static an(l: Level, q: Node3D, lage_ := Transform3D.IDENTITY, weit_ := WEIT) -> Stichflamme`](../world/stichflamme.gd#L45) |  |
| [`static rauschen() -> Texture2D`](../world/stichflamme.gd#L56) | Kachelbares Rauschen, einmal gerechnet und von allen Flammen benutzt |
| [`static zunge() -> MeshInstance3D`](../world/stichflamme.gd#L69) |  |
| [`aus() -> void`](../world/stichflamme.gd#L170) |  |
| [`trifft(p: Vector3, dick := 0.0) -> bool`](../world/stichflamme.gd#L276) | Steht p im Feuer? |

### `world/stoffe.gd`

[Quelltext](../world/stoffe.gd) · 48 Zeilen · Basis `Node`

> Erde (ut_erd...): zerbroeselt nach dem Schnitt zu Staub Wasser: world/wasserwerk.gd, hier nur angelegt

### `world/strahl.gd` · Strahl

[Quelltext](../world/strahl.gd) · 164 Zeilen · Basis `MeshInstance3D`

> Triebwerksstrahl. Die Strahlachse ist -Z. Man setzt nur `ziel` (0 aus, 1 voller Schub); Zuenden, Aussetzen und Abschalten ergeben sich daraus. `druck` ist der Umgebungsdruck (0 Vakuum, 1 dichte Luft), solange er nicht an diesem Strahl selbst gesetzt wird.

**Aufzählungen:** `Art { HAUPT, STEUER, MARDER, MARDER_KLEIN }`

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(art: Art, skala_ := 1.0) -> Strahl`](../world/strahl.gd#L42) |  |
| [`abschalten() -> void`](../world/strahl.gd#L101) | Schub nimmt ab, danach verschwindet der Strahl von selbst. |

### `world/strahlform.gd` · Strahlform

[Quelltext](../world/strahlform.gd) · 136 Zeilen · Basis `RefCounted`

> Was trifft der Schneidstrahl? Immer das sichtbare Modell. Fuer Stoesse und Pfoten haben lose Teile und Module eine einfache Huelle, die oft weit vor dem Netz liegt. Deshalb bekommt jedes Teil in Reichweite einen unsichtbaren Zwilling mit genau seinem Netz, auf einer eigenen Ebene, die nur dieser Strahl sieht. Er entsteht erst, wenn das Teil gebraucht wird, und faehrt mit ihm mit. Teile, bei denen das nicht genau geht, stehen in KOLLISION.md.

| Funktion | Kommentar im Code |
|---|---|
| [`static strahl(raum: PhysicsDirectSpaceState3D, von: Vector3, nach: Vector3, ausser: Array[RID] = []) -> Dictionary`](../world/strahlform.gd#L18) | Wie intersect_ray, nur genau. ausser: RIDs, die der Strahl nicht sehen soll. |

### `world/tragwerk.gd` · Tragwerk

[Quelltext](../world/tragwerk.gd) · 114 Zeilen · Basis `RefCounted`

> Was woran haengt. Jedes Teil des Gerippes ist an Punkten mit anderen Teilen oder mit einem Raumkasten verbunden. Regel: Was keinen Weg mehr zu einem Raumkasten hat, loest sich. Ein Schnitt nimmt nur die Verbindungen mit, die am abgetrennten Stueck sitzen.

| Funktion | Kommentar im Code |
|---|---|
| [`tie(a: Node3D, b: Node3D, at: Vector3) -> void`](../world/tragwerk.gd#L12) |  |
| [`kennt(n: Node3D) -> bool`](../world/tragwerk.gd#L21) |  |
| [`halt(s: Cutter.Solid, n: int) -> PackedInt32Array`](../world/tragwerk.gd#L26) | Welche Stuecke halten noch? Liefert die Zahl der Verbindungen je Stueck und merkt sich, wohin jede gehoert. |
| [`umhaengen(alt: Node3D, neu: Dictionary) -> void`](../world/tragwerk.gd#L45) | Nach dem Zerteilen: Verbindungen auf die neuen Teile umhaengen. neu: Stueck -> Knoten, fehlende sind frei. |
| [`weg(n: Node3D) -> void`](../world/tragwerk.gd#L65) | Teil ganz verschwunden oder abgerissen. |
| [`pruefen() -> void`](../world/tragwerk.gd#L80) |  |

### `world/tueren.gd`

[Quelltext](../world/tueren.gd) · 73 Zeilen · Basis `Node`

> Elektrische Schiebetueren (lx_schiebetuer, lx_st_schiebetuer, alles mit "schiebetuer" im Namen): gleiten zur Seite, wenn der Spieler naeht, und schliessen wieder. Laeuft in jedem Level (Level.handgeraete). Im Plan sind sie feste Koerper (StaticBody3D, Meta "was"): offen hat die Tuer keine Kollision. Der Strom wird noch nicht geprueft.

### `world/wall.gd` · Wall

[Quelltext](../world/wall.gd) · 633 Zeilen · Basis `RefCounted`

> Eine schneidbare Wand. Schlitze sind 2D-Flaechen auf der Wand; schliesst sich einer zum Ring, faellt der Kern heraus. Damit ist jede Kurve in jedem Winkel moeglich, auch quer ueber Platten, Spanten und Tuerrahmen.

| Funktion | Kommentar im Code |
|---|---|
| [`static area2(p: PackedVector2Array) -> float`](../world/wall.gd#L47) |  |
| [`place() -> void`](../world/wall.gd#L55) | Weltlage merken, nach dem Bau und wenn ein Schiff gehalten hat. |
| [`height(p: Vector2) -> float`](../world/wall.gd#L61) | Hoehe der sichtbaren Oberflaeche ueber der Wandebene. |
| [`hit(a: Vector3, b: Vector3) -> Vector2`](../world/wall.gd#L71) | Strahl a-b. Liefert den Durchstosspunkt auf der Wand oder INF. Durch ist er, wenn er hinten herauskommt oder an der Stirnseite: eine Tuerlaibung ist nur 40 cm tief, flache Strahlen verlassen sie an der Hinterkante. |
| [`rein(h: Vector2, a: Vector3, b: Vector3) -> void`](../world/wall.gd#L141) | Der Strahl kommt von einer Nachbarwand herueber: der Schlitz beginnt schon am Rand. a, b: Strahl im letzten Tick |
| [`raus(a: Vector3, b: Vector3) -> void`](../world/wall.gd#L152) | Der Strahl wandert auf eine Nachbarwand: Schlitz bis ueber den Rand ziehen. |
| [`quer(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3) -> bool`](../world/wall.gd#L161) | Der Strahl schwenkt der Laenge nach durch die Wand, etwa an einer Tuerlaibung, auf die man von vorn schaut. Er kommt nie auf der Rueckseite heraus, trennt sie aber: der Schlitz liegt dort, wo die ueberstrichene Flaeche die Wandmitte schneidet. |
| [`durch(a: Vector3, d: Vector3) -> float`](../world/wall.gd#L194) | Weg vom Punkt a in Richtung d, bis der Strahl die Wand ganz durchquert hat, -1 wenn er sie nicht trifft. |
| [`kante() -> Array`](../world/wall.gd#L210) | Punkte am aeusseren Rand der Wand, alle 3 cm: [Ort, Richtung nach aussen] |
| [`beschneiden(poly: PackedVector2Array) -> Array`](../world/wall.gd#L225) | Ein herausgetrennter Umriss ohne das, was ueber die Wand hinausragt. Eine Wand mit Tuer besteht aus mehreren Rechtecken: ein Stueck um die Tuerecke liegt auf zweien oder dreien davon. Liefert [Flaechen, umschliesst eine Oeffnung]. |
| [`ueber_rand(poly: PackedVector2Array, weit: float) -> PackedVector2Array`](../world/wall.gd#L248) | Umriss eines Lochs, dort wo er am Wandrand endet ein Stueck darueber hinaus. Sonst wanderte bei einem schraegen Loch der Rand mit in die Tiefe, und hinten bliebe ein Streifen stehen. |
| [`zerfall() -> void`](../world/wall.gd#L265) | Welche Stuecke sind vom groessten Rest getrennt, haben also nur noch Kontakt zum Wandrand? |
| [`kontakte(p: PackedVector2Array) -> Array`](../world/wall.gd#L299) | Punkte, an denen ein abgetrenntes Stueck den Wandrand beruehrt: [Ort in der Welt, Richtung nach aussen] |
| [`stoff(p: Vector3) -> int`](../world/wall.gd#L323) | Was ist an diesem Punkt der Wand? -1 nichts, 0 feste Wand, sonst Nummer des offenen Stuecks + 1 |
| [`schliessen() -> void`](../world/wall.gd#L344) | Beim freien Zug wandert die Pfote mit, deshalb trifft der Schlitz in der hinteren Wand seinen Anfang um Zentimeter nicht. Hat sich der Ring vorn geschlossen, wird er auch hier geschlossen. |
| [`draw(to: Vector2) -> void`](../world/wall.gd#L360) | Schlitz bis zum neuen Punkt ziehen. Neue Kerne landen in queue. |
| [`area(z := 0.0) -> Array`](../world/wall.gd#L443) | Verbliebene Wandflaeche als Trapeze, vorn (z = 0) oder hinten. Nur lesen, das Ergebnis wird wiederverwendet. |
| [`slant(poly: PackedVector2Array) -> Vector2`](../world/wall.gd#L466) | Schraeger Durchstoss: Versatz der Hinterseite pro Meter Tiefe, gesehen vom Schneider auf die Mitte des Stuecks. |
| [`vorlage() -> Dictionary`](../world/wall.gd#L475) | Was der Schneider zum Rechnen braucht: die gemerkten Dreiecke, beim ersten Loch das Netz selbst. |
| [`oeffnen() -> void`](../world/wall.gd#L480) | Das Loch uebernehmen, das compute gerechnet hat. |
| [`compute(von: Dictionary, poly: PackedVector2Array, sl: Vector2, now: float, pace: Pace = null) -> void`](../world/wall.gd#L521) | Hintergrundrechnung: Kern aus dem Wandnetz loesen. Gerechnet wird nur im Umkreis des Schnitts, der Rest der Wand kommt unveraendert dazu. Auch die neue Kollision entsteht hier, damit das Bild nicht stockt. |
| [`rebuild() -> void`](../world/wall.gd#L616) | Nachdem holes und kerne von aussen gesetzt wurden (Spielstand): Restflaeche und Kollision neu rechnen. |

### `world/wasser.gd` · Wasser

[Quelltext](../world/wasser.gd) · 749 Zeilen · Basis `Node3D`

> Freies Wasser: Teilchen mit Volumen, Masse, Impuls Ablauf: Kraefte -> Thread (Druck, Zusammenhalt, Pfoten) -> Wandkontakt -> Uebernahme Takt 30 Hz, Wandkontakt auf zwei Physikschritte verteilt Mengenregel: Liter nur verschieben, nie loeschen Zwei Fluessigkeiten je Ort, unvermischt: bei() Wasser, sprit() Treibstoff (Flammen: world/feuer.gd)

| Funktion | Kommentar im Code |
|---|---|
| [`static bei(lv: Level) -> Wasser`](../world/wasser.gd#L71) |  |
| [`static sprit(lv: Level) -> Wasser`](../world/wasser.gd#L83) |  |
| [`static da(lv: Level) -> bool`](../world/wasser.gd#L96) |  |
| [`static most() -> int`](../world/wasser.gd#L100) |  |
| [`static schwerpunkt(b: RigidBody3D) -> Vector3`](../world/wasser.gd#L105) | Schwerpunkt gegen den Ursprung, Weltachsen |
| [`static abstand(liter: float) -> float`](../world/wasser.gd#L110) |  |
| [`menge() -> float`](../world/wasser.gd#L129) |  |
| [`dazu(at: Vector3, tempo: Vector3, liter: float, schmutz := 0.0, kalt := 0.0) -> int`](../world/wasser.gd#L138) |  |
| [`schwall(orte: PackedVector3Array, liter: float, tempo: Callable, schmutz := 0.0) -> void`](../world/wasser.gd#L164) | Menge auf viele Teilchen verteilt, orte: Startpunkte |
| [`weg(i: int) -> void`](../world/wasser.gd#L172) |  |
| [`naechstes(at: Vector3) -> int`](../world/wasser.gd#L233) |  |
| [`wecken() -> void`](../world/wasser.gd#L244) |  |
| [`static rechnen(e: Dictionary) -> void`](../world/wasser.gd#L360) |  |
| [`an_figur() -> int`](../world/wasser.gd#L735) | Beruehrt die Figur Wasser? Nummer des Stuecks, -1: nein |
| [`ort(i: int) -> Vector3`](../world/wasser.gd#L743) | Gezeichnete Lage eines Teilchens |
| [`anteil() -> float`](../world/wasser.gd#L748) | Glaettung: 0 alte, 1 neue Lage |

### `world/wasserbild.gd`

[Quelltext](../world/wasserbild.gd) · 189 Zeilen · Basis `Node3D`

> Wasseroberflaeche: Teilchen als weiche Flecken in ein kleines Nebenbild, daraus eine glatte Haut Nebenbild: R Dichte, G Tiefe x Dichte, B Frost x Dichte Einfacher Renderer (Web): Kugeln mit gemeinsamer Normale, kit/wasser_kugel.gdshader

| Funktion | Kommentar im Code |
|---|---|
| [`truebung(t: float) -> void`](../world/wasserbild.gd#L182) |  |
| [`strom(an: float) -> void`](../world/wasserbild.gd#L187) |  |

### `world/wasserschwung.gd`

[Quelltext](../world/wasserschwung.gd) · 59 Zeilen · Basis `Node`

> Wasserhalle: Fuellung und Schwung. Schalter an der Wand (B): ruht -> schaukelt laengs -> schwer nach unten

| Funktion | Kommentar im Code |
|---|---|
| [`fuellen() -> void`](../world/wasserschwung.gd#L30) | Zwei grosse Massen in den Aussenkammern, eine kleinere in der Mitte |
| [`weiter() -> String`](../world/wasserschwung.gd#L47) |  |

### `world/wasserwerk.gd`

[Quelltext](../world/wasserwerk.gd) · 1070 Zeilen · Basis `Node`

> Behaelter, Saugduese, Rohre und Wirkungen des Wassers. Freies Wasser: world/wasser.gd Tank: Fuellstand und Schwappmasse, Impuls nur zwischen Wasser und Tank getauscht Angelegt von world/stoffe.gd, je Ort einmal

**Innere Klassen:** `Tank`

| Funktion | Kommentar im Code |
|---|---|
| [`pegel(t: Tank, liter: float, trueb := -1.0) -> void`](../world/wasserwerk.gd#L223) | Neuer Fuellstand: Masse, Wert, Name |
| [`behaelter_bei(at: Vector3, weit: float) -> Tank`](../world/wasserwerk.gd#L484) |  |
| [`im_rohr() -> float`](../world/wasserwerk.gd#L680) |  |
| [`brocken(at: Vector3, tempo: Vector3, liter: float, trueb: float) -> Loot`](../world/wasserwerk.gd#L1016) |  |
| [`bilanz() -> Dictionary`](../world/wasserwerk.gd#L1061) | Gesamtmenge an diesem Ort, fuer Proben |

### `world/werft.gd` · Werft

[Quelltext](../world/werft.gd) · 320 Zeilen · Basis `Level`

> Ein Schiff mit Gerippe, gebaut aus einem Bauplan: Huellenfelder auf Spanten, Raumkaesten an Halterungen, dazwischen Leitungen. Der Zwischenraum heisst "zw" und ist ein eigener Raum.

### `world/werft_anzeige.gd`

[Quelltext](../world/werft_anzeige.gd) · 741 Zeilen · Basis `Node`

> Monitorwand, Skalenwand und Pegelturm. Sämtliche Anzeigen lesen den Zustand des vorhandenen Stellwerks. Die Bildschirmflächen tragen keine eigene Kollision.

**Innere Klassen:** `Seite`

### `world/werft_arm.gd`

[Quelltext](../world/werft_arm.gd) · 552 Zeilen · Basis `ShipArm`

> Werftgreifarm mit verstellbarem Ausschub und Wechselköpfen. Die Übernahme am Pult und die Kameraführung übernimmt main.gd. Die Last folgt der Hand über ShipArm._carry().

| Funktion | Kommentar im Code |
|---|---|
| [`whole() -> bool`](../world/werft_arm.gd#L120) |  |
| [`steer(dir: Vector3, dt: float) -> void`](../world/werft_arm.gd#L373) |  |
| [`grip() -> void`](../world/werft_arm.gd#L455) |  |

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
| [`static anbringen(dose: Node3D, schwerkraft := Vector3(0.0, -1.2, 0.0)) -> WerftStoffende`](../world/werft_stoffende.gd#L98) |  |
| [`zuruecksetzen() -> void`](../world/werft_stoffende.gd#L147) | Sinnvoll nach Teleportation, Laden eines Spielstands oder einer nachtraeglichen Aenderung des Nahtwinkels. |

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
| [`vorher(l: Level) -> void`](../world/werftbau.gd#L29) |  |
| [`nachher() -> void`](../world/werftbau.gd#L42) |  |

### `world/zange.gd` · Zange

[Quelltext](../world/zange.gd) · 1103 Zeilen · Basis `ShipArm`

> SENDA Doppelzange. Je Seite ein schwenkbarer Lagerbock, vier Kreisbogenabschnitte und ein nach innen gerichteter Werkzeugkopf. Die Glieder sind eigene schneidbare AnimatableBody3D. Alle Winkel werden intern im Bogenmass gefuehrt.

| Funktion | Kommentar im Code |
|---|---|
| [`enlist() -> void`](../world/zange.gd#L89) |  |
| [`spitze(seite: int) -> Node3D`](../world/zange.gd#L106) |  |
| [`stellung() -> PackedFloat32Array`](../world/zange.gd#L110) |  |
| [`whole() -> bool`](../world/zange.gd#L114) |  |
| [`kabelweg(seite: int) -> PackedVector3Array`](../world/zange.gd#L567) |  |
| [`anschlag(o: float) -> void`](../world/zange.gd#L744) | Oeffentliche Anschlagprobe. Keine zeitliche Animation. Auch hier bleiben vorhandene Hindernisse wirksam. |
| [`steer(dir: Vector3, dt: float) -> void`](../world/zange.gd#L818) |  |
| [`grip() -> void`](../world/zange.gd#L871) |  |
| [`release() -> void`](../world/zange.gd#L891) |  |

### `world/zusatznetz.gd` · Zusatznetz

[Quelltext](../world/zusatznetz.gd) · 224 Zeilen · Basis `Node`

> Technik, die ein Level nachtraeglich ans Bordnetz haengt, an beliebigem Ort: Kabelstrecken ueber mehrere Sektionen, Verteiler, Luefter mit Stroemung, Schleusen, die nur mit Strom aufgehen. Alles laesst sich schneiden, jedes Kabel kappen und flicken. var z := Zusatznetz.neu(self)                    vor sight.setup() und cutter.setup() z.kabel("s_hinten", "heck", [Punkte])            von einem Anschluss des Bordnetzes zu einem neuen z.luefter("luefter_heck", "heck", mitte, achse, 1.6, raum) z.schleuse("schleuse_bruecke", "bruecke", mitte, achse, raum) z.verteiler("v_heck", "heck", Transform, raum, [Raeume mit Lampen]) z.anschliessen()                                 nach _netz(), vor Nachruestung.nachher()

**Innere Klassen:** `Teil`

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(l: Level) -> Zusatznetz`](../world/zusatznetz.gd#L41) |  |
| [`kabel(von: String, nach: String, weg: Array, r := 0.05, medium := "strom", raum := "") -> void`](../world/zusatznetz.gd#L49) | Stromkabel in einzelnen Stuecken, damit es sich an jeder Stelle kappen und flicken laesst. |
| [`luefter(name_: String, strom: String, mitte: Vector3, achse: Vector3, gross := 1.6, raum := "", titel := "Schachtlüfter") -> Teil`](../world/zusatznetz.gd#L65) | achse: in diese Richtung blaest er. gross: Kantenlaenge des Schachts. |
| [`schleuse(name_: String, strom: String, mitte: Vector3, achse: Vector3, raum := "", titel := "Schleuse") -> Teil`](../world/zusatznetz.gd#L70) | achse: quer durch die Tuer. |
| [`verteiler(name_: String, strom: String, xf: Transform3D, raum: String, licht: Array = [], titel := "Verteiler") -> Teil`](../world/zusatznetz.gd#L74) |  |
| [`anschliessen() -> void`](../world/zusatznetz.gd#L100) |  |

## Spielfigur

### `player/ausruestung.gd` · Ausruestung

[Quelltext](../player/ausruestung.gd) · 41 Zeilen · Basis `RefCounted`

> Gekaufte Aufruestungen. Gilt fuer alle Figuren und bis zum Beenden des Spiels, wie Geld und Beutel. Der Laden ruft nimm(id), alle anderen fragen nur nach dem Wert. Preise stehen in KONZEPT_HANDEL.md.

| Funktion | Kommentar im Code |
|---|---|
| [`static nimm(id: String) -> bool`](../player/ausruestung.gd#L15) | true, wenn es neu ist |
| [`static duesenvorrat() -> float`](../player/ausruestung.gd#L22) |  |
| [`static schneidtiefe() -> float`](../player/ausruestung.gd#L26) |  |
| [`static packen() -> float`](../player/ausruestung.gd#L31) | So viel vom Gewicht des Rucksacks spuert die Figur |
| [`static scannerweite() -> float`](../player/ausruestung.gd#L35) |  |
| [`static ankauf() -> float`](../player/ausruestung.gd#L40) | Haendler zahlen mehr, wenn man sie richtig anfunkt |

### `player/auswahl.gd` · Auswahl

[Quelltext](../player/auswahl.gd) · 244 Zeilen · Basis `CanvasLayer`

> Wer geht hinaus? F3 oeffnet die Auswahl, das Spiel haelt so lange an. Jede Karte zeigt die lebende Figur, ihre Werte und wofuer man sie braucht. Gewechselt wird nur, wo der neue Koerper Platz hat.

| Funktion | Kommentar im Code |
|---|---|
| [`auf() -> void`](../player/auswahl.gd#L31) |  |
| [`zu() -> void`](../player/auswahl.gd#L48) |  |

### `player/camera_rig.gd` · CameraRig

[Quelltext](../player/camera_rig.gd) · 127 Zeilen · Basis `Camera3D`

> Freie Verfolgerkamera ohne festes Oben. Rollt sanft zur Schiffsachse zurueck, wenn man nichts tut.

| Funktion | Kommentar im Code |
|---|---|
| [`turn(d: Vector2) -> void`](../player/camera_rig.gd#L53) |  |

### `player/cut_tool.gd` · CutTool

[Quelltext](../player/cut_tool.gd) · 544 Zeilen · Basis `RefCounted`

> Schnittformen und Schnitthilfe. Frei zieht der Spieler den Strahl selbst; Schwert, Rechteck und Kreis zeichnet er vor, beim Loslassen faehrt der Arm sie ab. Frei und Schwert: Der Strahl ist so lang wie eingestellt, egal was im Weg ist, und schneidet alles, was er beruehrt. Rechteck und Kreis: Der Schnitt beginnt dort, wo die Linie liegt, und geht von da so tief wie eingestellt. Wie weit der Marder weg steht, ist gleich, solange die Linie in Reichweite ist (REICHT). Auch hier wird alles geschnitten, was in der Tiefe liegt. Ein Rechteck oder Kreis liegt auf der Flaeche unter dem Fadenkreuz und schneidet senkrecht zu ihr, egal von wo man schaut. Das Schwert liegt im Bild, jeder Punkt ist ein Strahl entlang der Sicht, ebenso eine Form, die in der Luft beginnt. Zusammen ergeben sie den Schnittkoerper, und den bekommt der Cutter am Ende der Fahrt in einem Stueck.

**Aufzählungen:** `{ FREE, SWORD, RECT, CIRCLE, LADUNG, MINE, BLASTER, KABEL, NETZ, SCHLEIM }`

| Funktion | Kommentar im Code |
|---|---|
| [`pick(m: int) -> void`](../player/cut_tool.gd#L64) |  |
| [`cancel() -> void`](../player/cut_tool.gd#L72) | Auch mitten in der Fahrt. Was bis dahin geschnitten ist, bleibt geschnitten. |
| [`schild(k: int) -> String`](../player/cut_tool.gd#L84) | Name fuer die Leiste unten, bei Sprengzeug mit dem Vorrat |
| [`ab_linie() -> bool`](../player/cut_tool.gd#L95) | Rechteck und Kreis rechnen ab der gezeichneten Linie, Frei und Schwert ab dem Marder. |
| [`step(dt: float, down: bool, roll: float, o: Vector3, view: Basis) -> void`](../player/cut_tool.gd#L100) | Ein Tick. o, view: Kamera; down: Schneidtaste; roll: Q und E drehen das Rechteck. |
| [`outline() -> PackedVector2Array`](../player/cut_tool.gd#L240) | Eckpunkte der Form auf der Zeichenebene, geschlossen und mit etwas Ueberstand. |
| [`thick(h: Dictionary, d: Vector3, unter: Array[Wall] = cutter.level.walls) -> float`](../player/cut_tool.gd#L437) | Dicke des getroffenen Koerpers entlang des Strahls: von hinten zurueckschauen, Fremdes ueberspringen. Bei Waenden rechnen, denn hinter der Wand liegt oft gleich die naechste desselben Raums. |

### `player/fell.gd` · Fell

[Quelltext](../player/fell.gd) · 310 Zeilen · Basis `RefCounted`

> Fell des Marders: Schichten ueber allen Fellflaechen (fell.gdshader) und die Physik dazu. - Traegheit: je Koerperteil eine gedaempfte Feder, die gegen die Beschleunigung ausschlaegt und nachschwingt. - Kraftfelder: Schwerkraftplatten legen das Fell in Zugrichtung, Sog und Leckstrahlen lassen es flattern. - Strom: nahe an stromfuehrender Technik straeubt es sich, auch durch Wände. So merkt man eine Leitung, bevor man schneidet. Kosten: ein Zeichenaufruf je Koerperteil, mit dem Abstand weniger Schichten, ab 7 m keine.

**Innere Klassen:** `Teil`

| Funktion | Kommentar im Code |
|---|---|
| [`dazu(mi: MeshInstance3D, ort := Vector3.ZERO, haar := 0.0) -> void`](../player/fell.gd#L53) |  |
| [`vorbereiten(netze: Dictionary, bau: Koerperbau) -> void`](../player/fell.gd#L76) | Fellnetze vorab bauen, damit beim Greifen oder Umschalten nichts ruckelt. |
| [`static schale(m: Mesh, id: String, bau: Koerperbau) -> ArrayMesh`](../player/fell.gd#L90) | Nur die Fellflaechen eines Netzes (Leuchten 0.011, Rauheit 0.95), Punkte verschmolzen. Buescheln sind beidseitig, ihre Normalen heben sich beim Verschmelzen auf: daran werden sie erkannt und weggelassen. |
| [`neu() -> void`](../player/fell.gd#L183) | Nach einem Wechsel der Figur: Schichten und Federn neu anfangen. |
| [`schritt(dt: float, kamera: Vector3) -> void`](../player/fell.gd#L188) |  |
| [`strom_nah(at: Vector3) -> float`](../player/fell.gd#L259) | Wie nah ist Strom? Offene Enden unter Spannung zaehlen am meisten, dann Geraete, dann heile Leitungen. |

### `player/figure.gd` · Figure

[Quelltext](../player/figure.gd) · 100 Zeilen · Basis `RefCounted`

> Setzt die Netze des Schiffsmarders zusammen. Glieder zeigen von der Gelenkmitte nach -Y, Rumpfteile nach -Z. Die Modelle stehen in models/marder_*.gd, der Schwanz entsteht hier.

| Funktion | Kommentar im Code |
|---|---|
| [`static wahl() -> String`](../player/figure.gd#L28) | Gewaehlte Figur. `-- jung`, `-- schneckenkatze` oder `-- tier` startet damit. |
| [`static nimm(id: String) -> void`](../player/figure.gd#L37) |  |
| [`static bau_von(id: String) -> Koerperbau`](../player/figure.gd#L46) |  |
| [`static parts(id := "anzug") -> Dictionary`](../player/figure.gd#L52) | Alle Teile als Netze. Unterschiedliche Namen der Modelldateien werden hier vereinheitlicht. |
| [`static schwanz_dick(bau: Koerperbau) -> float`](../player/figure.gd#L65) | Gerader Schlauch, den tail.gdshader entlang der Schwanzpunkte biegt. x bleibt 0, y/z tragen den Radius. |
| [`static tail_tube(bau: Koerperbau) -> ArrayMesh`](../player/figure.gd#L82) |  |

### `player/fischernetz.gd` · Fischernetz

[Quelltext](../player/fischernetz.gd) · 800 Zeilen · Basis `Node3D`

> Schleppnetz (Taste 9): acht Meter weit, mit Zugseil und Schlaufe am Rand. Rechte Maustaste wirft es aus, gehalten zieht sie die Schlaufe zu und holt den Beutel heran, H macht ihn wieder auf oder packt das leere Netz ein. Gerechnet als Knoten (Verlet), die nur auf Zug halten: ein Netz laesst sich nicht schieben. Lose Teile druecken gegen die Maschen, und was sie dabei an Schwung verlieren, zieht ueber die Leine am Marder. Der Schneider brennt Loecher hinein. Durch die faellt Beute heraus, und mit durchtrenntem Zugseil geht der Beutel nicht mehr zu. Ist die Schlaufe zu, haelt die Beute als Gruppe um ihren Schwerpunkt zusammen und das Netz legt sich darum. Ein zerknuelltes Netz hat keine eindeutige Innenseite mehr, mit den Maschen allein ginge dort alles verloren. CutTool legt den Knoten an und reicht die Taste durch, wie bei player/kabelschiesser.gd.

| Funktion | Kommentar im Code |
|---|---|
| [`schild() -> String`](../player/fischernetz.gd#L181) |  |
| [`kg() -> float`](../player/fischernetz.gd#L187) |  |
| [`step(_dt: float, down: bool, _o: Vector3, d: Vector3) -> void`](../player/fischernetz.gd#L198) | Ein Tick mit gewaehltem Netz, gerufen von CutTool.step. |
| [`auswerfen(d: Vector3) -> void`](../player/fischernetz.gd#L229) | Wirft das Netz: der Rand fliegt voraus und auseinander, die Mitte bleibt zurueck. So steht die Oeffnung nach vorn. |
| [`loesen() -> void`](../player/fischernetz.gd#L257) | H: Ein geschlossener Beutel geht auf, ein offenes Netz wird eingepackt. |
| [`umschliesst(p: Vector3) -> bool`](../player/fischernetz.gd#L623) | Raumwinkel aller Maschen: ringsum Netz ergibt eine volle Kugel |
| [`schneiden(a: Vector3, b: Vector3, sw: Dictionary, dt: float) -> void`](../player/fischernetz.gd#L713) | Der Schneider brennt durch, was der Strahl trifft (world/cutter.gd). sw: ganzer Schnittkoerper einer Form |

### `player/gang.gd` · Gang

[Quelltext](../player/gang.gd) · 262 Zeilen · Basis `RefCounted`

> Laeuft wie ein Saeugetier statt wie eine Spinne, aufgesetzt auf die Bewegung der ersten Version: - der Koerper haelt eine Hoehe, aus der die Pfoten wirklich auf dem Boden stehen, - gestreckte Beine schleifen nach und werden flach vorgezogen, - Schub und Drehung bauen sich auf, statt sofort voll da zu sein, - die Beine folgen einem Takt (kreuzweise, in Spruengen, taenzelnd), der sich an den Schritten selbst ausrichtet, - Tritte, die er nicht sieht, machen ihn in schwierigen Manoevern unsicher. Vor Gefahr, in der Enge und beim Festhalten tritt alles zurueck. `-- ohnegang` schaltet es ab.

| Funktion | Kommentar im Code |
|---|---|
| [`waehlen(id: String) -> void`](../player/gang.gd#L56) |  |
| [`dringend() -> bool`](../player/gang.gd#L73) | Muss er sofort greifen und darf nichts verzoegern? |
| [`frei() -> float`](../player/gang.gd#L78) | 1: freie Bahn, 0: Enge oder eine Oeffnung, durch die er kriecht |
| [`hoehe() -> float`](../player/gang.gd#L82) |  |
| [`schritt(dt: float) -> void`](../player/gang.gd#L92) | Vor den Gliedern, je Tick |
| [`fuehrt() -> bool`](../player/gang.gd#L130) | Gibt gerade der Takt die Folge vor? Sonst entscheidet jedes Bein fuer sich. |
| [`im_schritt(l: Player.Limb, schleift: float) -> float`](../player/gang.gd#L135) | Das Bein will los. So viel laenger (plus) oder kuerzer (minus) soll es noch schleifen, damit es zu seinem Platz im Takt abhebt. |
| [`kleben(l: Player.Limb) -> float`](../player/gang.gd#L144) | So weit streckt sich das Bein, bevor es loslaesst. Ist es im Takt spaet dran, laesst es frueher los. |
| [`hebt(l: Player.Limb) -> void`](../player/gang.gd#L154) | Das Bein hebt ab: Dauer der Schrittfolge messen und den Takt ein Stueck zu den Beinen hin ruecken |
| [`kraft() -> float`](../player/gang.gd#L164) | So kraeftig druecken die Beine: erst wenig, nach dem Ducken ueber das Uebliche hinaus, bis das Tempo stimmt |
| [`dauer(sonst: float) -> float`](../player/gang.gd#L168) |  |
| [`hub(l: Player.Limb) -> float`](../player/gang.gd#L174) |  |
| [`schleifen() -> float`](../player/gang.gd#L179) | So lange schleift die Pfote nach, wenn das Bein ausgestreckt ist |
| [`tritt(l: Player.Limb) -> void`](../player/gang.gd#L186) | Er hat eine Stelle gewaehlt. Sieht er sie, oder hat er sie gerade gesehen? Sonst wird er in schwierigen Lagen unsicher. |
| [`nachsetzen(l: Player.Limb) -> bool`](../player/gang.gd#L221) | Antippen: kurz beruehrt, dann eine Handbreit daneben neu gesetzt |

### `player/gemuet.gd` · Gemuet

[Quelltext](../player/gemuet.gd) · 294 Zeilen · Basis `RefCounted`

> Versuch: Gemuetszustaende und Schluesselposen. Wirkt nur auf die Zeichnung (player_view.gd), nie auf Kraefte oder Steuerung. - Fuenf Zustaende: neutral, neugierig, frierend, schockiert, panisch. Sie entstehen aus dem, was der Figur passiert. - Vier Schluesselposen je Schrittfolge (gestreckt, Landung, gesammelt, Abdruck) statt gleichmaessigem Krabbeln. - Alles laeuft ueber Federn, deren Haerte zur Figur gehoert. Nichts springt. Im Bewegungsparcours an, sonst mit `-- gemuet`. `-- ohnegemuet` schaltet es ueberall ab.

**Aufzählungen:** `{NEUTRAL, NEUGIERIG, FRIEREND, SCHOCKIERT, PANIK}`

| Funktion | Kommentar im Code |
|---|---|
| [`einschalten(ja: bool) -> void`](../player/gemuet.gd#L82) |  |
| [`neu(id: String) -> void`](../player/gemuet.gd#L87) |  |
| [`erschrecken(s: float) -> void`](../player/gemuet.gd#L112) | Auch von aussen: Knall, Funke, ploetzliches Licht. 1 ist ein voller Schreck. |
| [`schritt(dt: float, funken: int) -> void`](../player/gemuet.gd#L119) | Je Bild, vor dem Zeichnen |
| [`static pose(folge: Array, takt: float) -> Vector3`](../player/gemuet.gd#L241) | Die Schluesselpose an dieser Stelle der Schrittfolge: Ruecken, Becken, Kopf |
| [`bauch() -> float`](../player/gemuet.gd#L284) | Atem: so viel dicker ist der Bauch gerade |
| [`zittern(k: int) -> Vector3`](../player/gemuet.gd#L289) | Zittern kommt in Schueben. Drehung in rad, klein. |

### `player/greiffeld.gd` · Greiffeld

[Quelltext](../player/greiffeld.gd) · 99 Zeilen · Basis `MultiMeshInstance3D`

> Zeichnet das Greiffeld (Pip): unter jeder Pfote, die auf Luft steht, haengt eine leuchtende Pfote. Darunter liegen schwaechere und groessere bis zur Flaeche, wie Schichten dichter Luft. Unter Last ruecken sie zusammen, nach dem Abheben verblassen sie. Die Kraefte dazu rechnet player.gd (Limb.luft). Ein Zeichenaufruf fuer alles.

**Innere Klassen:** `Spur`

| Funktion | Kommentar im Code |
|---|---|
| [`schritt(dt: float) -> void`](../player/greiffeld.gd#L46) |  |

### `player/kabelschiesser.gd`

[Quelltext](../player/kabelschiesser.gd) · 379 Zeilen · Basis `Node3D`

> Kabelschiesser (Taste 8): verlegt Kabelbaeume Schuss fuer Schuss. Rechte Maustaste schiesst, H nimmt den letzten Schuss zurueck. - Der erste Schuss sitzt auf einem Anschluss: Verteiler, Akkubank oder eines der Geraete aus world/bordgeraete.gd. - Jeder weitere setzt eine Schelle dorthin, wo er trifft, und spannt das Kabel bis dahin. Zwischen zwei Schellen muss freie Bahn sein. - Der Schuss auf einen zweiten Anschluss schliesst den Strang. Ab dann fliessen Strom und Signal, und man kann ihn kappen und flicken. - Ein loses Geraet schraubt der erste Schuss an die naechste Wand. Ein Schuss auf eine Drahtspule fuellt die Trommel. CutTool legt den Knoten an und reicht die Taste durch, wie bei player/sprengzeug.gd.

| Funktion | Kommentar im Code |
|---|---|
| [`static vorrat() -> float`](../player/kabelschiesser.gd#L33) |  |
| [`zurueck() -> void`](../player/kabelschiesser.gd#L96) | Den letzten Schuss zuruecknehmen, das Kabel laeuft wieder auf die Trommel. |
| [`step(dt: float, down: bool, o: Vector3, d: Vector3) -> void`](../player/kabelschiesser.gd#L114) | Ein Tick mit gewaehltem Kabelschiesser, gerufen von CutTool.step. |
| [`ziel(h: Dictionary) -> Dictionary`](../player/kabelschiesser.gd#L142) | Was wuerde ein Schuss hier tun? {tun, at, n, text, gut, an, l}. tun: "" (geht nicht), spule, schrauben, anfang, schelle, ende |
| [`treffen(q: Dictionary) -> void`](../player/kabelschiesser.gd#L262) | Der Dorn sitzt. |

### `player/koerperbau.gd` · Koerperbau

[Quelltext](../player/koerperbau.gd) · 185 Zeilen · Basis `RefCounted`

> Die Masse eines Koerpers. Der Controller kennt keine festen Laengen mehr, er leitet alles hiervon ab: Reichweite, Stand, Haltwahl, Kollision, Kraft, Tragen, Schneiden, Kamera, Schwanz. Die Vorgaben hier sind der erwachsene Marder. Andere Figuren bringen ihre Masse als bau() in ihrer Modelldatei mit. Abgeleitete Massstaebe, 1.0 = Marder: g_arm, g_bein  Laenge der Glieder      stand   Hoehe ueber der Flaeche (Mittel der Glieder) rumpf          Laenge des Rumpfs       dicke   Umfang          kopf_g  Kopf

| Funktion | Kommentar im Code |
|---|---|
| [`static aus(d: Dictionary) -> Koerperbau`](../player/koerperbau.gd#L72) |  |
| [`durchmesser() -> float`](../player/koerperbau.gd#L153) | Durch so eine Oeffnung passt er gerade noch. |
| [`pruefen() -> PackedStringArray`](../player/koerperbau.gd#L175) | Was fuer den Controller nicht zusammenpasst. Leer: alles gut. Fuer Tests und neue Figuren. |

### `player/koerpergefuehl.gd` · Koerpergefuehl

[Quelltext](../player/koerpergefuehl.gd) · 311 Zeilen · Basis `RefCounted`

> Der Marder spuert seinen eigenen Koerper, damit er sich nicht ineinander verdreht: - Ellbogen und Knie suchen laufend die freie Seite (Winkel "dreh" um die Achse Schulter-Pfote, gefedert), - freie Pfoten weichen Nachbarn aus, - Halt, fuer den ein Glied quer ueber ein anderes greifen muesste, ist weniger wert, - bleibt trotzdem etwas verknotet, loest er das stoerende Glied und setzt neu an, - die Schnauze bleibt vor der Wand, der Blick geht kurz dorthin, wohin er greift. Alles wirkt auf Pfoten, Gelenke und Blick. Kraefte rechnet weiter player.gd.

| Funktion | Kommentar im Code |
|---|---|
| [`schalten(ein: bool) -> void`](../player/koerpergefuehl.gd#L49) | Aus: alles auf Null, damit nach einem Wechsel der Figur nichts haengen bleibt |
| [`static pol(l: Player.Limb, b: Basis, d: Vector3) -> Vector3`](../player/koerpergefuehl.gd#L59) | Natuerliche Richtung des Gelenks: Ellbogen nach hinten aussen, Knie nach vorn aussen. |
| [`static gelenk(l: Player.Limb, b: Basis, s: Vector3, h: Vector3, w: float) -> Vector3`](../player/koerpergefuehl.gd#L69) | Ellbogen oder Knie fuer Schulter s und Pfotengelenk h. |
| [`schritt(dt: float) -> void`](../player/koerpergefuehl.gd#L77) |  |
| [`halt_abzug(l: Player.Limb, s: Vector3, ort: Vector3, gefahr: bool) -> float`](../player/koerpergefuehl.gd#L204) | Abzug fuer einen Halt: Wie nah kaeme das gestreckte Glied an die anderen, und liegt der Punkt in seinem Bereich? |
| [`fang(l: Player.Limb, ruhe: Vector3) -> Vector3`](../player/koerpergefuehl.gd#L222) | Fangstellung vor einer Wand: alle vier Pfoten gespreizt voraus. |
| [`kopf_frei(wurzel: Vector3, dir: Vector3) -> Vector3`](../player/koerpergefuehl.gd#L244) | Blickrichtung so kippen, dass die Nasenspitze vor der Wand bleibt. |

### `player/maus.gd` · Maus

[Quelltext](../player/maus.gd) · 49 Zeilen · Basis `RefCounted`

> Ist die Maus eingefangen? Alle fragen hier statt bei Input: Mit Touch (touch.gd) gibt es keine Maus zum Einfangen, trotzdem muessen Spiel und Menues wissen, wer gerade die Eingaben bekommt.

| Funktion | Kommentar im Code |
|---|---|
| [`static rechts() -> bool`](../player/maus.gd#L20) |  |
| [`static einfach(env: Environment, v: Viewport) -> void`](../player/maus.gd#L25) | Im Browser gibt es nur den einfachen Renderer: ohne FSR, und dieselben Lampen wirken dort dunkler. |
| [`static sparen(l: Level) -> void`](../player/maus.gd#L38) | Schatten sind dort zwei Drittel aller Zeichenaufrufe. Ohne sie fiele die Sonne durch die Waende, deshalb scheint sie nur, solange man draussen ist. Fuer jede Szene mit Level einmal je Viertelsekunde. |

### `player/player.gd` · Player

[Quelltext](../player/player.gd) · 1448 Zeilen · Basis `Node3D`

> Schiffsmarder in Mikroschwerkraft: "intelligenter Ragdoll". Brust und Becken sind echte Starrkoerper mit Gelenk. Die vier Gliedmassen suchen selbst Halt und erzeugen dort echte Kraefte (mit Gegenkraft). Die Rueckenduese ist absichtlich schwach. Der Spieler gibt nur Richtung und Absicht vor.

**Signale:** `impact(strength: float, where: Vector3)`, `stepped(where: Vector3, normal: Vector3, force: float)`, `grabbed(item: RigidBody3D)`, `released(item: RigidBody3D)`

**Aufzählungen:** `{ FREE, SWING, PLANT, WORK, SHOVE }`

**Innere Klassen:** `Limb`

| Funktion | Kommentar im Code |
|---|---|
| [`verwandeln(neu: Koerperbau, an := Vector3.INF) -> void`](../player/player.gd#L228) | Wechselt den Koerper im laufenden Spiel. Ort, Blick und Tempo bleiben, Gehaltenes faellt aus der Hand. |
| [`platz_fuer(neu: Koerperbau) -> Vector3`](../player/player.gd#L269) | Wo hat ein anderer Koerper Platz, hier oder einen halben Schritt daneben? INF: nirgends. |
| [`teleport(at: Vector3, facing: Basis, v := Vector3.ZERO) -> void`](../player/player.gd#L333) |  |
| [`planted() -> int`](../player/player.gd#L538) |  |
| [`schwebt() -> bool`](../player/player.gd#L555) | Traegt ihn gerade sein Greiffeld ueber einer Flaeche? Dann bleibt er auf dieser Hoehe, statt zu ihr hin zu ziehen. |
| [`has_wish() -> bool`](../player/player.gd#L569) |  |
| [`beladen() -> float`](../player/player.gd#L575) | Rucksack gegen das eigene Gewicht, 0 ohne. rucksack.gd setzt ruecken_kg. Die Traegheit selbst kommt aus der Feder am Beutel, hier steht nur, wie er sich darauf einstellt: langsamer, traeger beim Drehen, frueher bremsen, kaum Sprint. |
| [`static waist_angles(q: Quaternion) -> Vector3`](../player/player.gd#L1133) | Taille aus der Drehung Brust -> Becken (in Brustkoordinaten): x Beugen, y Seite, z Verdrehen, im Bogenmass. Verdrehen ist die Drehung um die Wirbelsaeule (Z), Beugen und Seite der Rest (Schwenk). |
| [`grab(it: RigidBody3D, size: float) -> void`](../player/player.gd#L1160) |  |
| [`drop() -> void`](../player/player.gd#L1174) |  |
| [`throw_held(dir: Vector3) -> void`](../player/player.gd#L1194) |  |
| [`hands_needed() -> int`](../player/player.gd#L1210) |  |
| [`take_hold(n: Node3D, at: Vector3) -> void`](../player/player.gd#L1331) |  |
| [`let_go() -> void`](../player/player.gd#L1338) |  |
| [`reach_to(s: Vector3, d: Vector3) -> float`](../player/player.gd#L1413) | So weit streckt der Marder den Arm mit dem Schneider. In engen Schaechten zieht er ihn ein, sonst laege die Spitze hinter der Wand, die er schneiden will. |

### `player/player_view.gd` · PlayerView

[Quelltext](../player/player_view.gd) · 574 Zeilen · Basis `Node3D`

> Zeichnet den Marder: zwei Koerper, Taille, Kopf, vier IK-Glieder, Schwanz, Duesenflammen.

| Funktion | Kommentar im Code |
|---|---|
| [`neu_kleiden() -> void`](../player/player_view.gd#L129) | Nach einem Wechsel des Koerpers |

### `player/regung.gd` · Regung

[Quelltext](../player/regung.gd) · 203 Zeilen · Basis `RefCounted`

> Leben in der Zeichnung: Zehen, Abrollen der Pfoten, Schultern, die mitgehen, und eine Taille, die sich streckt und staucht. Liest nur aus dem Spieler und schreibt nie zurueck. Die Bewegung selbst bleibt die der Physik. `-- ohneregung` schaltet es ab.

| Funktion | Kommentar im Code |
|---|---|
| [`static im_shader(code: String, nach: String) -> String`](../player/regung.gd#L60) | Im Shader: vor void vertex() die Werte, hinter `nach` die Biegung. |
| [`neu(id: String) -> void`](../player/regung.gd#L65) |  |
| [`gelenk(vorn: bool) -> float`](../player/regung.gd#L79) |  |
| [`schritt(dt: float) -> void`](../player/regung.gd#L84) | Einmal je Bild, vor den Gliedern |
| [`glied(k: int, l: Player.Limb, lage: int, greift: bool, b: Basis, s: Vector3, ft: Vector3, hoch: float, dt: float) -> void`](../player/regung.gd#L115) | hoch: so weit ist die Sohle eines freien Glieds von der Flaeche weg. lage: was das Glied zeigt (Player.PLANT, ...), greift: umfasst eine Kante. s: Schulter, ft: Pfote, b: Koerper. |
| [`schulter(k: int) -> Vector3`](../player/regung.gd#L182) | Schulterweg im Koerper |
| [`roll(k: int) -> float`](../player/regung.gd#L188) | Um so viel ist die Ferse gehoben, gedreht um den Ballen |
| [`greift(k: int) -> bool`](../player/regung.gd#L192) |  |
| [`zehen(k: int) -> Vector3`](../player/regung.gd#L197) | Werte fuer den Shader. Liegt die Pfote auf, biegen sich die Zehen genau gegen das Abrollen und bleiben flach. |

### `player/rundlicht.gd` · Rundlicht

[Quelltext](../player/rundlicht.gd) · 23 Zeilen · Basis `OmniLight3D`

> Licht um die Figur herum, ohne Richtung. Es hellt auf, was in der Naehe ist, die Stirnlampe bleibt fuer die Ferne. Kein Schatten: Sonst wuerfe die Figur selbst einen auf alles, und es kostet Rechenzeit.

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(p_: Player) -> Rundlicht`](../player/rundlicht.gd#L9) |  |

### `player/schleimdose.gd` · Schleimdose

[Quelltext](../player/schleimdose.gd) · 371 Zeilen · Basis `Node3D`

> Schleimdose (Taste 0): Rechtsklick spritzt einen Klecks, gehalten einen dicken Klecks haftet, wo er trifft. Loses, das ihn beruehrt, klebt genau dort (world/kleber.gd) Klecks auf losem Teil: klebt das Teil an das Naechste, das er beruehrt Weg damit: Plasmastrahl verdampft ihn. CutTool legt den Knoten an

**Innere Klassen:** `Klecks`

| Funktion | Kommentar im Code |
|---|---|
| [`step(dt: float, down: bool, o: Vector3, d: Vector3) -> void`](../player/schleimdose.gd#L154) | Ein Tick mit gewaehlter Dose, gerufen von CutTool.step |
| [`radius_jetzt() -> float`](../player/schleimdose.gd#L180) |  |
| [`spritzen(von: Vector3, ziel: Vector3, r: float) -> void`](../player/schleimdose.gd#L192) |  |
| [`klatschen(grund: Node3D, at: Vector3, n: Vector3, r: float, still := false) -> Klecks`](../player/schleimdose.gd#L270) | Neuer Klecks. Auf einen vorhandenen getroffen: der wird dicker |
| [`darf(l: Loot) -> bool`](../player/schleimdose.gd#L344) |  |
| [`static merken(lv: Level) -> Array`](../player/schleimdose.gd#L350) |  |
| [`static laden(lv: Level, liste: Array) -> void`](../player/schleimdose.gd#L362) |  |

### `player/seesack.gd` · Seesack

[Quelltext](../player/seesack.gd) · 304 Zeilen · Basis `Node3D`

> Ein Seesack, lose ueber die Schulter geworfen. Der Koerper ist ein echtes Fundstueck (Loot), dieser Knoten haengt daran, haelt ihn am Gurt und zeichnet ihn. Bedienung, Speichern und Verkauf stehen in seesaecke.gd. - Der Gurt hat Spiel: Darin zieht nur eine schwache Feder zur Seite des Koerpers, erst am Ende strafft er sich. - Diese Feder wird mit dem Gewicht nicht staerker. Ein leerer Sack folgt sofort, ein voller haengt tiefer, schleppt nach und schwingt weiter, wenn die Figur schon steht. Die Gegenkraft bekommt sie zu spueren, einseitig zieht sie sie schief. - In der Enge rutscht er hinter die Figur und wird nachgezogen.

| Funktion | Kommentar im Code |
|---|---|
| [`static neu(form_: String, player: Player, v: PlayerView) -> Seesack`](../player/seesack.gd#L42) |  |
| [`static netz(id: String) -> Mesh`](../player/seesack.gd#L53) |  |
| [`wiegen() -> void`](../player/seesack.gd#L93) |  |
| [`last() -> float`](../player/seesack.gd#L102) | Gewicht gegen das der Figur |
| [`beule(kg: float) -> void`](../player/seesack.gd#L106) |  |
| [`umwerfen(s: float) -> void`](../player/seesack.gd#L112) |  |
| [`ablegen() -> void`](../player/seesack.gd#L133) |  |
| [`platz() -> Transform3D`](../player/seesack.gd#L161) | Platz an der Seite. Je schwerer, desto tiefer und weiter hinten. In der Enge hinter dem Becken. |
| [`tragen(dt: float) -> bool`](../player/seesack.gd#L175) | Ein Tick am Gurt. false: Er haengt fest und ist von der Schulter gerutscht. |

### `player/sprengzeug.gd`

[Quelltext](../player/sprengzeug.gd) · 442 Zeilen · Basis `Node3D`

> Schnittladung (5), Splittermine (6) und Blaster (7). Rechte Maustaste setzt oder schiesst, J zuendet alles Gesetzte. Geschnitten wird wie bei Rechteck und Kreis mit Cutter.schneiden, nur haengt der Schnittkoerper an der Flaeche statt am Blick. CutTool legt den Knoten beim ersten Tick an und reicht die Taste durch. Der Vorrat steht in Ausruestung.hat (sz_...) und wird so mitgespeichert, Nachschub gibt es am Pruefstand. Was haftet, ist beim Ortswechsel weg.

| Funktion | Kommentar im Code |
|---|---|
| [`static vorrat(m: int) -> int`](../player/sprengzeug.gd#L43) |  |
| [`step(dt: float, down: bool, o: Vector3, d: Vector3) -> void`](../player/sprengzeug.gd#L75) | Ein Tick mit gewaehltem Sprengzeug, gerufen von CutTool.step. |
| [`zuenden() -> void`](../player/sprengzeug.gd#L145) | Eine nach der anderen, in der Reihenfolge, in der sie gesetzt wurden. |

### `player/stopfgeste.gd`

[Quelltext](../player/stopfgeste.gd) · 1315 Zeilen · Basis `RefCounted`

> Einstecken und Herausholen als reine Rechnung im Brustraum (-Z Kopf, +Y Ruecken), geschrieben von Codex, Auftraege stopfgeste.txt und stopfgeste2.txt. tragesack.gd startet sie und legt sie auf Pfote, Teil und Deckel. Nachrechnen: tools/gestenpruef.gd, ansehen: tools/gestenfilm.gd

| Funktion | Kommentar im Code |
|---|---|
| [`beginnen(d: Dictionary) -> void`](../player/stopfgeste.gd#L42) |  |
| [`dauer() -> float`](../player/stopfgeste.gd#L93) |  |
| [`stand(t: float, sack: Transform3D, sack_mass: Vector3) -> Dictionary`](../player/stopfgeste.gd#L1298) |  |
| [`static nachziehen(alt: Dictionary, neu: Dictionary, dt: float) -> void`](../player/stopfgeste.gd#L1308) | Handgelenk und Ellbogen ziehen eine Spur nach: nimmt die letzten kurzen Rucke beim Umgreifen |

### `player/tragesack.gd`

[Quelltext](../player/tragesack.gd) · 368 Zeilen · Basis `Node3D`

> Der sichtbare Rucksack: Netze aus models/rucksack.gd, je Figur ein eigener. Hier bewegt sich nur, was man sieht. Koerper, Gewicht und Inhalt fuehrt rucksack.gd. - Der Sack wippt nach, je voller, desto traeger. Er wird mit jedem Teil dicker. - Der Deckel klappt auf, schlaegt zu und huepft bei Stoessen. - Riemen und Anhaenger sind Pendel: Sie schleppen nach, haengen im Sog und legen sich auf den Ruecken. - stopfen() und herausholen(): Die linke Pfote fuehrt das Teil aussen herum zur Oeffnung oder von dort nach vorn. Die Bewegung selbst rechnet stopfgeste.gd, hier wird sie nur gestartet, abgebrochen und auf Pfote, Teil und Deckel gelegt.

**Innere Klassen:** `Pendel`

| Funktion | Kommentar im Code |
|---|---|
| [`static da() -> bool`](../player/tragesack.gd#L97) |  |
| [`zeigen(an: bool) -> void`](../player/tragesack.gd#L146) |  |
| [`stand(getragen: bool, voll: float, gewicht: float, auf: bool, umriss: Material) -> void`](../player/tragesack.gd#L153) | Jeden Tick vom Rucksack: wo er sitzt, wie voll und wie schwer er ist. |
| [`folgen(x: Transform3D, dt: float) -> void`](../player/tragesack.gd#L166) | x: Beutelkoerper. Er liegt gekippt, die Oeffnung zeigt bei ihm nach oben. |
| [`stopfen(l: Loot, fertig: Callable) -> void`](../player/tragesack.gd#L257) | Das Teil in die Oeffnung fuehren. fertig wird gerufen, sobald es darin verschwunden ist. |
| [`herausholen(l: Loot) -> void`](../player/tragesack.gd#L265) | Das Teil haelt die Figur schon, es wiegt und stoesst ab sofort vor der Brust. Nur sein Bild kommt noch aus dem Sack. |
| [`bewegt() -> bool`](../player/tragesack.gd#L321) |  |
| [`laeuft() -> bool`](../player/tragesack.gd#L325) |  |
| [`fuehren(dt: float) -> void`](../player/tragesack.gd#L329) |  |

### `player/traglast.gd` · Traglast

[Quelltext](../player/traglast.gd) · 117 Zeilen · Basis `Node`

> Tragegestell: ein Modul haengt aussen auf dem Ruecken, die Pfoten bleiben frei. Es bleibt ein echter Koerper: Eine Feder haelt es, sein Gewicht bremst, es stoesst an und rutscht ab, wenn es irgendwo haengen bleibt. p.traglast.hindernis(l) nennt den Grund, warum es nicht geht ("" heisst: geht), anhaengen(l) und abnehmen() tun es.

**Signale:** `abgerutscht(teil: Loot)`

| Funktion | Kommentar im Code |
|---|---|
| [`grenze() -> float`](../player/traglast.gd#L24) | Kleine Figuren tragen hoechstens das Anderthalbfache ihres Gewichts. |
| [`hindernis(l: Loot) -> String`](../player/traglast.gd#L28) |  |
| [`anhaengen(l: Loot) -> bool`](../player/traglast.gd#L40) |  |
| [`abnehmen() -> Loot`](../player/traglast.gd#L66) |  |
| [`masse() -> float`](../player/traglast.gd#L77) |  |

## Orbit

### `orbit/anlagen.gd`

[Quelltext](../orbit/anlagen.gd) · 285 Zeilen · Basis `RefCounted`

> Stillgelegte Anlagen auf den kleinen Monden, gebaut mit dem Bordnetz der Schiffe (world/netz.gd). Reaktor braucht einen Batteriekern, Leitungen liegen offen im Gelaende und haben Luecken: Drahtspule oder Schlauchkupplung davorhalten, Taste B. Laeuft eine Anlage, liefert sie Ware, auch waehrend man weg ist. geraete  Name -> {titel, bei: Modell am Mond, gibt, braucht, fach: Batteriekern noetig, licht: schaltet die Lampen der Basis, ware: [Modell, Name, kg, Wert, Satz, alle s, hoechstens], auswurf: Ort am Modell} straenge [Medium, von, bis, Weg, Luecken]. Weg: Punkte ["Bauplatz", x, z] am Boden oder ["frei", Vector3] in Mondkoordinaten

**Signale:** `laeuft_alles`

| Funktion | Kommentar im Code |
|---|---|
| [`aufbauen(l: Level, m: Node3D, art_: String, plan: Dictionary) -> void`](../orbit/anlagen.gd#L52) |  |
| [`schritt(dt: float) -> void`](../orbit/anlagen.gd#L181) |  |
| [`abbauen() -> void`](../orbit/anlagen.gd#L227) | Beim Abflug merken, abbauen und das Netz leeren. |
| [`merken() -> void`](../orbit/anlagen.gd#L262) |  |
| [`zeilen() -> Array`](../orbit/anlagen.gd#L280) | Fuer die Anzeige: was laeuft, was fehlt. |

### `orbit/anselm.gd`

[Quelltext](../orbit/anselm.gd) · 86 Zeilen · Basis `"res://orbit/rumpf.gd"`

> Das Schiff, bei dem man ist, echt und mit allen Raeumen auf seiner Bahn: die Anselm Frey aus world/level.gd samt Unterschlupf oder ein anderes aus world/werft.gd (feld.im). Es kreist wie alle anderen. Gerechnet wird von ihr aus (uhrwerk.gd, anker): Ihre Waende, Kabel und Teile bleiben an ihrem Platz in der Welt, dafuer ziehen Himmel, Ringe und die anderen Schiffe vorbei. Fuer den Marder ist das dasselbe, und nichts im Wrack zittert.

| Funktion | Kommentar im Code |
|---|---|
| [`static auf_bahn(u: RefCounted, name_: String, ring: int, winkel: float) -> RefCounted`](../orbit/anselm.gd#L17) |  |
| [`aufstellen() -> void`](../orbit/anselm.gd#L36) |  |
| [`fahren(_dt: float, _abstand: float) -> void`](../orbit/anselm.gd#L41) |  |
| [`tempo(_p: Vector3) -> Vector3`](../orbit/anselm.gd#L45) |  |
| [`mitnahme(p: Vector3) -> Vector3`](../orbit/anselm.gd#L49) |  |
| [`drin(p: Vector3) -> bool`](../orbit/anselm.gd#L53) |  |
| [`gehoert(p: Vector3) -> bool`](../orbit/anselm.gd#L58) | Hier behandelt das Schiff Loses selbst, draussen nimmt es die Stroemung mit. |
| [`static bereich(p: Vector3) -> bool`](../orbit/anselm.gd#L63) | Loses im Wrack und im Unterschlupf behandelt das Wrack selbst. |
| [`treffer(stufe: int, staerke: float, wo: Vector3, aus: Vector3) -> void`](../orbit/anselm.gd#L68) | Ein Rempler geht durchs ganze Wrack: Loses fliegt durch die Raeume, bei harten Stoessen reisst an der Stelle die Huelle auf. |

### `orbit/ausgang.gd`

[Quelltext](../orbit/ausgang.gd) · 34 Zeilen · Basis `Node`

> Wer von einem Schiff weit genug wegfliegt, ist wieder im Orbit, dort, wo das Schiff steht. Ersetzt F4 als Rueckweg.

| Funktion | Kommentar im Code |
|---|---|
| [`abstand(p: Vector3) -> float`](../orbit/ausgang.gd#L18) |  |

### `orbit/bergeprobe.gd`

[Quelltext](../orbit/bergeprobe.gd) · 106 Zeilen · Basis `SceneTree`

> Bergung pruefen: godot --headless --fixed-fps 60 --path . -s orbit/bergeprobe.gd -- ortN [konsole] Ohne Zusatz: an jedem Wrack des Orts alle Bergeteile loesen, Boje setzen, warten, was gezahlt wird und wie schnell sie treiben. konsole: am Containerzug echte Schnitte durch die Konsolen eines Containers, sonst nichts.

### `orbit/bergung.gd`

[Quelltext](../orbit/bergung.gd) · 143 Zeilen · Basis `RefCounted`

> Bergen im Orbit: An jedem grossen Wrack sitzen Teile, fuer die ein Schlepper zahlt. Abschneiden (oder abreissen lassen), mit B eine Boje daransetzen, sie zieht das Teil in Blickrichtung davon. Weit genug vom Wrack ist es verkauft. Bezahlt wird nach dem Anteil, der noch dran ist: Wer durch die Ware schneidet, verliert Geld. Verkauftes steht in feld.fort und fehlt beim naechsten Besuch am Wrack.

**Signale:** `geborgen(titel: String, cr: int, anteil: float)`

| Funktion | Kommentar im Code |
|---|---|
| [`lose(p: Vector3) -> Array`](../orbit/bergung.gd#L25) | Lose Teile, fuer die es Geld gibt und die noch keine Boje haben. -> [[Loot, Abstand der Kiste zum Punkt p]] |
| [`griffbereit(p: Vector3) -> Loot`](../orbit/bergung.gd#L38) | Das Teil, an das der Marder jetzt eine Boje setzen kann |
| [`static preis(l: Loot) -> int`](../orbit/bergung.gd#L43) |  |
| [`boje(p: Vector3, dir: Vector3) -> String`](../orbit/bergung.gd#L48) | B: Boje setzen. Haengt schon eine nah genug daran, dreht sie in die neue Richtung. |
| [`static mitte(l: Loot) -> Vector3`](../orbit/bergung.gd#L89) |  |
| [`schritt(dt: float) -> void`](../orbit/bergung.gd#L93) |  |
| [`zeilen(r: Node3D) -> Array`](../orbit/bergung.gd#L125) | Was es an diesem Wrack zu holen gibt. -> [[Zeichen, Text]] |

### `orbit/beutel.gd`

[Quelltext](../orbit/beutel.gd) · 7 Zeilen · Basis `"res://rucksack.gd"`

> Turnbeutel im Orbit: verkauft wird im Bergekorb der Schiffe (orbit.gd), das Bergenetz am Wrack gibt es hier nicht.

### `orbit/boden.gd`

[Quelltext](../orbit/boden.gd) · 137 Zeilen · Basis `RefCounted`

> Mondgelaende in Schollen. Jede ist ein geschlossener Koerper: oben das feine Gelaende, an den Seiten und unten Fels. So muss ein Schnitt nur eine Scholle rechnen, und beim Anflug entsteht der Mond Stueck fuer Stueck.

| Funktion | Kommentar im Code |
|---|---|
| [`static teilen(netz: ArrayMesh, m: Dictionary) -> Dictionary`](../orbit/boden.gd#L9) | netz -> {v, n, c, uv, uv2, ecken, stuecke: [Dreiecke je Scholle], innen} |
| [`static koerper(q: Dictionary, dreiecke: PackedInt32Array) -> Array`](../orbit/boden.gd#L59) | Geschlossener Koerper aus diesen Dreiecken. Felder wie bei ArrayMesh. |
| [`static netz(felder: Array) -> ArrayMesh`](../orbit/boden.gd#L126) |  |
| [`static flaechen(felder: Array) -> PackedVector3Array`](../orbit/boden.gd#L132) |  |

### `orbit/eisregen.gd`

[Quelltext](../orbit/eisregen.gd) · 452 Zeilen · Basis `Node3D`

> Eisregen am Eismond: Alle ein bis zwei Minuten schleudert der Mond Splitter herauf. Erst eine Warnung, dann rund zwoelf Sekunden Beschuss. Was trifft, bricht in echte Stuecke des Splitters. Die sublimieren am Ende ihres Lebens. Es schubst Figur und Loses, den Schiffen tut es nichts. In einem Schiff ist man sicher, solange nichts durch die Luke kommt. Welcher Ort Eisregen hat und wie dicht, steht in system.gd ("eisregen"). Splitter und Truemmer sind keine Koerper, sondern Punkte mit einem Strahl je Tick, gezeichnet mit einem Aufruf je Form.

**Innere Klassen:** `Splitter`, `Truemmer`, `Schwade`

| Funktion | Kommentar im Code |
|---|---|
| [`beginnen() -> void`](../orbit/eisregen.gd#L185) |  |

### `orbit/feld.gd`

[Quelltext](../orbit/feld.gd) · 1047 Zeilen · Basis `Level`

> Ein Ort im Sonnensystem: etwas Stehendes in der Mitte, Schiffe, Wracks, Felsen und Trittsteine auf drei Ringen, dazu Splitter, die mit der Stroemung ziehen. Bewegung macht das Uhrwerk. Reisen: Das eigene Schiff bleibt, der Ort wechselt.

**Signale:** `angekommen(ort: int)`, `verlassen`

| Funktion | Kommentar im Code |
|---|---|
| [`static bahnen(u: RefCounted, nr: int) -> Array`](../orbit/feld.gd#L59) | Bahnen fuer einen Ort anlegen. -> [[Art, Schiff im Uhrwerk]] |
| [`static luecke_im_ring(o: Dictionary, ring: int) -> float`](../orbit/feld.gd#L90) | Mitte der groessten Luecke auf einem Ring |
| [`static bahn(u: RefCounted, art: String, ring: int, winkel: float) -> RefCounted`](../orbit/feld.gd#L103) |  |
| [`static besetzen(samen_: int) -> RefCounted`](../orbit/feld.gd#L144) |  |
| [`umstellen(name_: String, nach: Level = null) -> Dictionary`](../orbit/feld.gd#L222) | Bei einem anderen Schiff ankommen (nach: dieses Schiff mit seinen Raeumen) oder alle hinter sich lassen (name_ leer). Das Feld bleibt, wie es ist, nur steht danach ein anderes Schiff echt darin. -> siehe uhrwerk.gd umstellen |
| [`rumpf(s: RefCounted) -> Node3D`](../orbit/feld.gd#L482) |  |
| [`weiter(dt: float) -> void`](../orbit/feld.gd#L502) | Das Uhrwerk einen Tick weiter, als Letztes nach Marder und Schneider. |
| [`losfliegen(ziel: int) -> String`](../orbit/feld.gd#L519) | Mit dem Schiff, in dem der Marder sitzt, zu einem anderen Ort. -> "" oder warum es nicht geht |
| [`sprung_beginnen(ziel: int, r: Node3D) -> void`](../orbit/feld.gd#L552) | Sprung im eigenen Schiff, aufgerufen, wenn das Bild weiss ist. Der neue Ort entsteht, waehrend draussen der Tunnel vorbeizieht. |
| [`abschied(mein: Node3D) -> void`](../orbit/feld.gd#L847) | Merken, was hier noch liegt. Was mitgenommen oder verkauft ist, kommt nicht wieder. |
| [`einlagern(mein: Node3D) -> void`](../orbit/feld.gd#L863) | Vor dem Wechsel in eine andere Szene: Was im eigenen Schiff liegt, bleibt dort. |
| [`auslagern(r: Node3D) -> void`](../orbit/feld.gd#L875) |  |

### `orbit/feldprobe.gd`

[Quelltext](../orbit/feldprobe.gd) · 120 Zeilen · Basis `SceneTree`

> Fliegen heisst im selben Feld bleiben: Aus einem Schiff hinaus und weit weg, die Karte wechselt nicht. Dann zu einem anderen Schiff, das dabei echt wird, und alle stehen noch, wo sie waren. "$GODOT" --headless --fixed-fps 60 --path . -s orbit/feldprobe.gd -- VON [NACH]      z.B. kontor wrack

| Funktion | Kommentar im Code |
|---|---|
| [`ok(t: String, gut: bool) -> void`](../orbit/feldprobe.gd#L10) |  |

### `orbit/haltprobe.gd`

[Quelltext](../orbit/haltprobe.gd) · 91 Zeilen · Basis `SceneTree`

> Bleibt der Marder neben einem fahrenden Rumpf, und findet er an losen Stuecken Halt? Danach springt F5 zu den Stuecken des Felds. "$GODOT" --headless --fixed-fps 60 --path . -s orbit/haltprobe.gd [-- ZIEL ... \| alle]      ohne ZIEL: nur Mitbewegung und Halt

| Funktion | Kommentar im Code |
|---|---|
| [`ok(t: String, gut: bool) -> void`](../orbit/haltprobe.gd#L9) |  |

### `orbit/himmel.gd`

[Quelltext](../orbit/himmel.gd) · 245 Zeilen · Basis `Node3D`

> Himmel eines Orts: Planeten und Monde als echte Koerper weit draussen, wandernde Sonne, Planetenschatten, Staubstroemung. Der Hauptplanet steht fest am Himmel, Sonne und Sterne ziehen in einem Umlauf einmal herum.

| Funktion | Kommentar im Code |
|---|---|
| [`wechseln(nr: int) -> void`](../orbit/himmel.gd#L94) | Reise: der alte Himmel schrumpft weg, der neue waechst heran. |

### `orbit/huelle.gd`

[Quelltext](../orbit/huelle.gd) · 54 Zeilen · Basis `"res://orbit/rumpf.gd"`

> Ein betretbares Schiff in voller Groesse, solange man noch nicht bei ihm ist: ein einziges Netz aus tools/huellen.gd, ohne Raeume und ohne Kollision. Kommt der Marder heran, baut orbit.gd an derselben Stelle das echte Schiff auf.

| Funktion | Kommentar im Code |
|---|---|
| [`laden() -> void`](../orbit/huelle.gd#L9) |  |
| [`fahren(_dt: float, _abstand: float) -> void`](../orbit/huelle.gd#L46) |  |
| [`treffer(stufe: int, staerke: float, ort: Vector3, _aus: Vector3) -> void`](../orbit/huelle.gd#L52) |  |

### `orbit/karte.gd`

[Quelltext](../orbit/karte.gd) · 295 Zeilen · Basis `CanvasLayer`

> Sternenkarte (Taste M): das ganze System als Modell. Ziel waehlen, mit dem Schiff hinfliegen, in dem man gerade sitzt. Waehrend sie offen ist, steht das Spiel.

| Funktion | Kommentar im Code |
|---|---|
| [`auf() -> void`](../orbit/karte.gd#L124) |  |
| [`zu() -> void`](../orbit/karte.gd#L136) |  |
| [`los() -> void`](../orbit/karte.gd#L144) |  |
| [`waehlen(k: int) -> void`](../orbit/karte.gd#L196) |  |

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
| [`frei() -> bool`](../orbit/marder.gd#L24) |  |
| [`teleport(at: Vector3, facing: Basis, v := Vector3.ZERO) -> void`](../orbit/marder.gd#L83) |  |

### `orbit/monde.gd`

[Quelltext](../orbit/monde.gd) · 221 Zeilen · Basis `RefCounted`

> Kleine Monde mit Basen. Gelaende, Module und Einrichtung sind Modelle von Codex (models/monde.gd, mond_basis.gd, mond_technik.gd, mond_innen.gd). Hier steht, was wo steht. Ein Bauplatz ist eine Ebene am Mond: Richtung, Abstand vom Mittelpunkt, vorn. Module nennen Ort und Drehung auf dieser Ebene und versinken 0.4 m. "frei" steht irgendwo im Gelaende, die Hoehe kommt aus dem Netz.

| Funktion | Kommentar im Code |
|---|---|
| [`static plan(n: String) -> Dictionary`](../orbit/monde.gd#L69) | -> {teile: [{id, lage, anker, was}], licht: [[Ort, Farbe, Staerke, Reichweite]], kram: [Ort], plan: MONDE[n]} |
| [`static platz(n: String) -> Transform3D`](../orbit/monde.gd#L111) |  |
| [`static frei(form: Array, d: Vector3, dreh: float, breit: float, innen: bool, r: float) -> Transform3D`](../orbit/monde.gd#L154) | Lage frei im Gelaende: aufrecht zum Mittelpunkt, so tief, dass keine Ecke in der Luft steht. |
| [`static zug(m: Dictionary, p: Vector3) -> Vector3`](../orbit/monde.gd#L214) | Anziehung zum Mittelpunkt. In einem hohlen Mond ist man schwerelos. |

### `orbit/orbit.gd`

[Quelltext](../orbit/orbit.gd) · 595 Zeilen · Basis `"res://main.gd"`

> Orbit mit Uhrwerk. Hier beginnt das Spiel, im Hangar der Anselm Frey, und hier bleibt man: Das Schiff, bei dem man ist, steht echt im Feld (feld.im), alle anderen ziehen in voller Groesse vorbei. Hinausfliegen wechselt nichts. Kommt man an ein anderes Schiff heran, wird jenes echt (_heran), und alles steht danach, wo es war. Eine andere Region erreicht nur der Sprungantrieb. K schickt das naechste Schiff auf Rammkurs (nur zum Testen), F2 springt zum naechsten Ort.

| Funktion | Kommentar im Code |
|---|---|
| [`rammkurs(eile: float) -> String`](../orbit/orbit.gd#L261) | Das naechste freie Schiff rammt das, an dem der Marder ist. |
| [`eigenes() -> Node3D`](../orbit/orbit.gd#L321) | Das Schiff, dessen Ladung einem gehoert: das selbst gebaute, ohne eines das, in dem man zuletzt war. |
| [`operate() -> void`](../orbit/orbit.gd#L330) | B: im Wrack, im eigenen Schiff und in jedem Schiff mit Schild an Bord gehen, an einer Anlage nachsehen, was fehlt. |
| [`wechseln(ziel: String) -> void`](../orbit/orbit.gd#L361) | Zu einem anderen Schiff, ohne hinzufliegen: B im eigenen Schiff, F2 und F5. "orbit": mit dem eigenen Schiff ablegen. |
| [`flare(dir: Vector3) -> void`](../orbit/orbit.gd#L499) |  |

### `orbit/probe.gd`

[Quelltext](../orbit/probe.gd) · 848 Zeilen · Basis `SceneTree`

> Messungen zum Orbit-Prototyp: godot --headless --fixed-fps 60 --path . -s orbit/probe.gd -- NAME halt, lauf, schnitt [still], sprung [starr] [vorhalten], kisten [hart], klemm, schaden; mit Fenster: tempo [still], bilder Gemessen wird am Kahn (a), gerammt vom Schlepper (b). Das Uhrwerk allein prueft uhrprobe.gd.

| Funktion | Kommentar im Code |
|---|---|
| [`halt() -> bool`](../orbit/probe.gd#L80) |  |
| [`lauf() -> bool`](../orbit/probe.gd#L100) |  |
| [`sprung() -> bool`](../orbit/probe.gd#L112) | Von der Mitte zum naechsten Schiff: warten, bis eines nah ist, vorhalten, springen. starr: nur abstossen, danach treiben. |
| [`schnitt() -> bool`](../orbit/probe.gd#L162) |  |
| [`kisten() -> bool`](../orbit/probe.gd#L237) |  |
| [`klemm() -> bool`](../orbit/probe.gd#L300) | Marder steht aussen am Kahn, der Schlepper kommt genau dort an. |
| [`schaden() -> bool`](../orbit/probe.gd#L340) | Folgen je Stufe: was reisst ab? |
| [`tempo() -> bool`](../orbit/probe.gd#L360) |  |
| [`bilder() -> bool`](../orbit/probe.gd#L419) |  |
| [`mond() -> bool`](../orbit/probe.gd#L451) | Auf einem Mond: fallen lassen, landen, einmal herumlaufen, abspringen |
| [`mondbilder() -> bool`](../orbit/probe.gd#L509) | Fotos von einem Mond: von aussen, vom Boden, aus der Basis. Orte in Bauplatz- oder Weltmassen |
| [`graben() -> bool`](../orbit/probe.gd#L548) | Zehn Schnitte in den Mondboden an verschiedenen Stellen, die Haelfte genau auf einer Grenze zwischen zwei Schollen |
| [`haeuser() -> bool`](../orbit/probe.gd#L612) | In jedes Haus an der Innenwand des Hohlmonds hineinfliegen, dazu ins Gewaechshaus |
| [`aufgabe() -> bool`](../orbit/probe.gd#L645) | Mondanlage in Gang setzen: Batteriekern ans Fach, Luecken flicken, Ware abwarten, verlassen und wiederkommen |
| [`handel() -> bool`](../orbit/probe.gd#L690) | Verkaufen im Bergekorb, Haendler betreten, Ladung und Beute merken |
| [`basis() -> bool`](../orbit/probe.gd#L729) | Durch die Schleuse in die Basis: Knoten, dann Kuppel (Grubenmond und Frostmond) oder nur Knoten (Hohlmond) |
| [`reise() -> bool`](../orbit/probe.gd#L761) | Einmal durchs ganze System: Karte, Abflug, Flug, Ankunft an jedem Ort. bild: mit Fotos |
| [`schatten() -> bool`](../orbit/probe.gd#L831) | Planetenschatten: Sonne wandert hinter den Planeten und wieder heraus. Blick von der Mitte auf den Planeten |

### `orbit/rumpf.gd`

[Quelltext](../orbit/rumpf.gd) · 636 Zeilen · Basis `Node3D`

> Bewegter Rumpf. Wohin er faehrt, bestimmt allein das Uhrwerk (uhrwerk.gd). Dieser Knoten traegt die genauen, schneidbaren Teile als bewegte Koerper. Er wird als Letztes im Tick gesetzt: Knoten, Kollision und Marder stimmen dann ueberein.

**Signale:** `stoss(stufe: int, tempo: float, wo: Vector3)`

| Funktion | Kommentar im Code |
|---|---|
| [`aufstellen() -> void`](../orbit/rumpf.gd#L53) |  |
| [`tempo(p: Vector3) -> Vector3`](../orbit/rumpf.gd#L60) |  |
| [`mitnahme(p: Vector3) -> Vector3`](../orbit/rumpf.gd#L65) | Was mitfaehrt, wird mitgenommen, solange das Schiff ruhig faehrt. Einen Stoss spuert Loses erst durch die Wand. |
| [`fahren(dt: float, abstand: float) -> void`](../orbit/rumpf.gd#L70) |  |
| [`treffer(stufe: int, staerke: float, ort: Vector3, aus: Vector3) -> void`](../orbit/rumpf.gd#L231) | Folgen eines Zusammenstosses. mittel: Lampen und Angeschnittenes reissen ab. hart: dazu ein bis zwei Platten an der Stelle. |
| [`luecke(p: Vector3) -> float`](../orbit/rumpf.gd#L262) | Abstand zum Rumpf ohne Puffer. |
| [`drin(p: Vector3) -> bool`](../orbit/rumpf.gd#L278) |  |
| [`teil(k: MeshKit, at: Vector3, was: String, genau := false) -> void`](../orbit/rumpf.gd#L284) | Schneidbares Teil in Rumpfkoordinaten. |
| [`static vorbereiten(ids: Array) -> Dictionary`](../orbit/rumpf.gd#L308) | Im Hintergrund: Netze laden und ihre Flaechen auspacken. |
| [`modell(id: String, lage: Transform3D, anker := [], lose := false, was := "?", groesse := 1.0) -> void`](../orbit/rumpf.gd#L318) | Fertiges Modell als Teil, Kollision genau wie das Netz. |
| [`wrack(plan: Dictionary) -> void`](../orbit/rumpf.gd#L347) | Grosses Wrack aus mehreren Teilen, siehe wracks.gd. |
| [`mond_bauen(plan: Dictionary) -> void`](../orbit/rumpf.gd#L365) | Kleiner Mond mit seiner Basis, siehe monde.gd. |
| [`rohr(a: Vector3, b: Vector3, r: float, medium: String, geflickt := false) -> AnimatableBody3D`](../orbit/rumpf.gd#L416) | Leitungsstueck in Rumpfkoordinaten, schneidbar. |
| [`scholle(nummern: Array, felder: Array, flaechen: PackedVector3Array) -> AnimatableBody3D`](../orbit/rumpf.gd#L436) | Eine Scholle des Mondbodens. nummern: woraus sie besteht |
| [`verschmelzen(knoten: Array) -> void`](../orbit/rumpf.gd#L459) | Liegt eine Schnittform ueber mehreren heilen Schollen, werden sie vorher eine. Sonst hielte das Stueck an der Grenze fest. |
| [`uebernehmen(s: Cutter.Solid) -> void`](../orbit/rumpf.gd#L480) | Nach einem Schnitt baut der Schneider starre Teile in die Welt: hier werden daraus wieder bewegte Teile des Rumpfs. |
| [`haelt(p: Vector3) -> bool`](../orbit/rumpf.gd#L505) | Haelt diese Stelle noch am Gerippe? Kanten und Spanten tragen. |
| [`huette(tuer: float) -> void`](../orbit/rumpf.gd#L514) |  |
| [`bergekorb() -> void`](../orbit/rumpf.gd#L580) | Bergekorb im Heck: Was darin treibt, ist verkauft wie im Bergenetz am Wrack. |
| [`im_korb(p: Vector3) -> bool`](../orbit/rumpf.gd#L597) |  |
| [`schild(text: String) -> void`](../orbit/rumpf.gd#L602) | Schild an beiden Seiten und ueber der Luke. |
| [`platte(g: Vector3) -> void`](../orbit/rumpf.gd#L611) | Offene Platte als Trittstein. |
| [`anmelden() -> void`](../orbit/rumpf.gd#L633) | Beim Schneider anmelden, sobald alles steht. |

### `orbit/schattennetz.gd`

[Quelltext](../orbit/schattennetz.gd) · 35 Zeilen · Basis `SceneTree`

> Backt grobe Schattennetze fuer die Monde. Nach tools/bake.gd -- monde aufrufen: godot --headless --path . -s orbit/schattennetz.gd

### `orbit/schnitt.gd`

[Quelltext](../orbit/schnitt.gd) · 144 Zeilen · Basis `Cutter`

> Schneider fuer bewegte Ruempfe. Schnittbahnen liegen schon in Koerperkoordinaten, hier kommen nur Halt, Tempo und Zugehoerigkeit dazu.

| Funktion | Kommentar im Code |
|---|---|
| [`setup() -> void`](../orbit/schnitt.gd#L8) |  |
| [`loosen(s: Solid, v: Vector3) -> Loot`](../orbit/schnitt.gd#L88) | Was abreisst oder weiter zerteilt wird, bleibt das Teil, fuer das der Schlepper zahlt (siehe bergung.gd). |
| [`bezug() -> Transform3D`](../orbit/schnitt.gd#L115) |  |
| [`mitlaufen(auge := Vector3.INF) -> void`](../orbit/schnitt.gd#L125) |  |
| [`beam(a: Vector3, b: Vector3, joined: bool, skip: Node3D, dt: float) -> void`](../orbit/schnitt.gd#L135) |  |

### `orbit/sicht.gd`

[Quelltext](../orbit/sicht.gd) · 18 Zeilen · Basis `Sight`

> Im Prototyp gibt es keine Raeume: alles gilt als draussen und wird gezeichnet.

| Funktion | Kommentar im Code |
|---|---|
| [`add(_n: Node3D, _r: String) -> void`](../orbit/sicht.gd#L5) |  |
| [`room_at(_p: Vector3, _grow := 0.0) -> String`](../orbit/sicht.gd#L9) |  |
| [`update(_eye: Vector3) -> void`](../orbit/sicht.gd#L13) |  |
| [`update_loot(_t: int) -> void`](../orbit/sicht.gd#L17) |  |

### `orbit/sprung.gd`

[Quelltext](../orbit/sprung.gd) · 482 Zeilen · Basis `Node`

> Sprungantrieb im eigenen Schiff, Regeln in KONZEPT_SPRUNG.md. Kristallnetz: Spulen fangen Sonnenlicht, Glasleiter bringen es zur Kristallbank und zum Kern. Mit dem Strom hat das nichts zu tun. Koordinaten stehen auf Datenkarten. Die Ladung eines losen Kristalls steckt in seinem Wert, so uebersteht sie Beutel und Spielstand.

**Signale:** `gemeldet(text: String)`

| Funktion | Kommentar im Code |
|---|---|
| [`static neuer_stand() -> Dictionary`](../orbit/sprung.gd#L40) |  |
| [`static kristall(ladung: float) -> Loot`](../orbit/sprung.gd#L46) |  |
| [`static ladung_von(l: Loot) -> float`](../orbit/sprung.gd#L52) |  |
| [`static karte(nr: int) -> Loot`](../orbit/sprung.gd#L56) |  |
| [`static ziel_von(l: Loot) -> int`](../orbit/sprung.gd#L60) |  |
| [`static karten_bei(ort: int) -> Array`](../orbit/sprung.gd#L68) | Wo die Karte fuer ein Ziel liegt: Jeder Ort hat zwei, zusammen erreicht man damit alle. |
| [`static liegt_bei(nr: int) -> String`](../orbit/sprung.gd#L72) |  |
| [`static stoff(ladung: float) -> ShaderMaterial`](../orbit/sprung.gd#L80) |  |
| [`static kosten(von: int, nach: int) -> float`](../orbit/sprung.gd#L88) | Anteil der Ladung, den ein Sprung kostet: je weiter die Bahnen auseinander liegen, desto mehr. |
| [`static einbauen(rumpf: Node3D) -> void`](../orbit/sprung.gd#L98) | Vor dem Anmelden der Teile beim Schneider: alles hier ist schneidbar. |
| [`aufstellen(rumpf: Node3D) -> void`](../orbit/sprung.gd#L112) |  |
| [`da() -> bool`](../orbit/sprung.gd#L171) |  |
| [`heil(n: String) -> bool`](../orbit/sprung.gd#L176) | Ganz und noch an seinem Platz? |
| [`spulen() -> int`](../orbit/sprung.gd#L180) |  |
| [`ungedeckt(p: Vector3) -> bool`](../orbit/sprung.gd#L185) | Liegt dieser Punkt in einem Viertel, dessen Spule fehlt? |
| [`zeilen() -> Array`](../orbit/sprung.gd#L198) |  |
| [`geht(nach: int) -> String`](../orbit/sprung.gd#L212) | -> "" oder warum es nicht geht |
| [`laden(nach: int) -> String`](../orbit/sprung.gd#L231) |  |
| [`bedienen(p: Vector3, blick: Vector3) -> bool`](../orbit/sprung.gd#L263) | B: true, wenn etwas davon gemeint war |
| [`kursrechner(p: Vector3, blick: Vector3) -> bool`](../orbit/sprung.gd#L294) |  |
| [`losgelassen(l: RigidBody3D) -> void`](../orbit/sprung.gd#L344) | Losgelassen: Ist es nah genug an einem Geraet, nimmt das es an. |
| [`springen() -> void`](../orbit/sprung.gd#L355) |  |

### `orbit/sprungprobe.gd`

[Quelltext](../orbit/sprungprobe.gd) · 173 Zeilen · Basis `SceneTree`

> Sprungantrieb von vorn bis hinten: "$GODOT" --headless --fixed-fps 60 --path . -s orbit/sprungprobe.gd -- flug ort1 [ziel2] [bild] [spule] ziel0 und ort0: der Weg zur Anselm und zurück, dort wechselt die Szene. Kristall und Karte einlegen, laden, springen, ankommen. spule: vorher eine Feldspule entfernen. bild: mit Fenster, Fotos nach .tmp/

| Funktion | Kommentar im Code |
|---|---|
| [`ok(text: String, gut: bool) -> void`](../orbit/sprungprobe.gd#L20) |  |

### `orbit/spur.gd`

[Quelltext](../orbit/spur.gd) · 20 Zeilen · Basis `Seam`

> Gluehspur, die auch an bewegten Ruempfen haengen bleibt.

| Funktion | Kommentar im Code |
|---|---|
| [`trace(p: Vector3, n: Vector3, body: Object, seite := 0) -> void`](../orbit/spur.gd#L5) |  |

### `orbit/stueckbilder.gd`

[Quelltext](../orbit/stueckbilder.gd) · 54 Zeilen · Basis `SceneTree`

> Bilder fuers F5-Menue von allem, was im Feld faehrt und keine Raeume hat (system.gd stuecke) -> assets/orte/feld_NAME_a.jpg "$GODOT" --path . --position -4000,0 --resolution 1024x576 -s orbit/stueckbilder.gd -- speicher=user://probe.res [neu] [feld_NAME ...] Danach einmal --import.

### `orbit/system.gd`

[Quelltext](../orbit/system.gd) · 162 Zeilen · Basis `RefCounted`

> Das Sonnensystem zum Ausprobieren. Alle Namen sind Arbeitstitel, die Geschichte gehoert dem Autor. KOERPER fuer die Karte: Modell, Radius und Bahn in Karteneinheiten, Umlauf in Sekunden, um wen er kreist. ORTE zum Hinfliegen: was am Himmel steht, wie Sonne und Staub aussehen, was auf den Ringen faehrt.

| Funktion | Kommentar im Code |
|---|---|
| [`static schiffe(nr: int, flug: bool) -> Array`](../orbit/system.gd#L91) | Was auf den Ringen faehrt. Fliegt das eigene Schiff schon, liegt es nicht mehr im Dock. |
| [`static stuecke() -> Dictionary`](../orbit/system.gd#L97) | Was im Feld faehrt und keine eigenen Raeume hat, fuers F5-Menue: Ziel -> [Art, Name] |
| [`static wo_art(art: String) -> int`](../orbit/system.gd#L113) | Wo so ein Stueck seinen Platz hat, -1: nirgends |
| [`static huelle(ort: String) -> Mesh`](../orbit/system.gd#L124) | Aussenansicht eines betretbaren Schiffs, gebacken von tools/huellen.gd. null: gibt es nicht |
| [`static masse(ort: String, ersatz := AABB(Vector3(-6, -5, -15), Vector3(12, 10, 30))) -> Dictionary`](../orbit/system.gd#L130) | -> {mitte, halb, kloetze}. mitte: dieser Punkt des Schiffs faehrt auf der Bahn. ersatz: Kasten eines Schiffs ohne Huelle |
| [`static titel(ort: String) -> String`](../orbit/system.gd#L144) |  |
| [`static an_bord(nr: int, flug: bool) -> Array`](../orbit/system.gd#L149) | Welche Orte man bei diesem Ziel betreten kann |
| [`static wo(ort: String, flug: bool) -> int`](../orbit/system.gd#L158) | Bei welchem Ziel ein Ort liegt, -1: bei keinem |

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
| [`dazu(name_: String, halb_: Vector3, masse_: float, ring := -1, winkel := 0.0, kloetze_ := []) -> Schiff`](../orbit/uhrwerk.gd#L75) |  |
| [`static ring(k: int) -> float`](../orbit/uhrwerk.gd#L97) |  |
| [`static umlauf(r: float) -> float`](../orbit/uhrwerk.gd#L102) | Umlauf in Sekunden, zwischen den Ringen fliessend. r: Abstand von der Feldmitte |
| [`static punkt(r: float, w: float) -> Vector3`](../orbit/uhrwerk.gd#L113) |  |
| [`static strom(wo: Vector3) -> Vector3`](../orbit/uhrwerk.gd#L118) | Stroemung an einem Ort: damit treiben Staub, Truemmer und ein Marder, der danebengesprungen ist. |
| [`static luecke(a: Schiff, b: Schiff) -> Array`](../orbit/uhrwerk.gd#L140) | Abstand zweier Schiffe und Richtung von a nach b. Negativ heisst: sie beruehren sich. |
| [`static bis_zu(s: Schiff, p: Vector3) -> float`](../orbit/uhrwerk.gd#L178) | Abstand eines Punktes zum Schiff. |
| [`kurs(a: Schiff, b: Schiff, eile: float) -> void`](../orbit/uhrwerk.gd#L191) | Zwei Schiffe aufeinander zutreiben lassen. |
| [`schritt(dt: float, bei: Schiff = null) -> void`](../orbit/uhrwerk.gd#L246) | Ein Tick. bei: Schiff, an dem der Marder gerade ist. |
| [`strom_szene(wo: Vector3) -> Vector3`](../orbit/uhrwerk.gd#L264) | Stroemung an einem Ort der Szene |
| [`umstellen(neu: Schiff, neu_ort := Transform3D.IDENTITY) -> Dictionary`](../orbit/uhrwerk.gd#L505) | Von einem anderen Schiff aus rechnen, null: von der Feldmitte aus. Die Szene steht danach anders im Raum, die Bahnen bleiben. -> {um: Transform3D, tempo: Callable(Ort, Tempo) -> Tempo}, beides von der alten in die neue Szene |
| [`merken() -> Dictionary`](../orbit/uhrwerk.gd#L529) | Wo gerade alles ist. Damit geht es weiter, wenn ein anderes Schiff echt aufgebaut wird: kein Schiff springt. |
| [`setzen(d: Dictionary) -> void`](../orbit/uhrwerk.gd#L539) |  |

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
| [`static plan(n: String) -> Dictionary`](../orbit/wracks.gd#L11) | -> {teile: [{id, lage, anker, lose}], kloetze: [[Mitte, halbe Masse]]} |

## Modellbaukasten

### `kit/bruch.gd` · Bruch

[Quelltext](../kit/bruch.gd) · 113 Zeilen · Basis `RefCounted`

> Kantige Koerper aus Ebenen: schneiden, in Zellen zerlegen, in ein MeshKit legen. Ein Koerper ist eine Liste ebener Vielecke und (fast) konvex. Benutzt von models/eissplitter.gd und models/eisasteroid.gd.

| Funktion | Kommentar im Code |
|---|---|
| [`static block(h: float) -> Array[PackedVector3Array]`](../kit/bruch.gd#L8) | Wuerfel mit halber Kante h als Ausgangskoerper |
| [`static schnitt(koerper: Array[PackedVector3Array], n: Vector3, d: float) -> Array[PackedVector3Array]`](../kit/bruch.gd#L23) | Behaelt, was hinter der Ebene liegt (n * p &lt;= d), und verschliesst die Schnittflaeche. |
| [`static zerlegen(koerper: Array[PackedVector3Array], keime: PackedVector3Array) -> Array`](../kit/bruch.gd#L65) | Zerlegt in Zellen um die Keime: jede behaelt, was ihr naeher liegt als allen anderen. Zusammen ergeben sie wieder das Ganze. |
| [`static masse(koerper: Array[PackedVector3Array]) -> Array`](../kit/bruch.gd#L79) | [Schwerpunkt, Rauminhalt] |
| [`static ablegen(k: MeshKit, koerper: Array[PackedVector3Array], um := Vector3.ZERO) -> void`](../kit/bruch.gd#L98) | Legt den Koerper mit harten Kanten in das Netz. um: dieser Punkt kommt in den Ursprung |

### `kit/look.gd` · Look

[Quelltext](../kit/look.gd) · 97 Zeilen · Basis `RefCounted`

> Gemeinsame Materialien.

| Funktion | Kommentar im Code |
|---|---|
| [`static surface() -> ShaderMaterial`](../kit/look.gd#L9) |  |
| [`static variant(tex_scale: float, grime := 0.55, wear := 0.8) -> ShaderMaterial`](../kit/look.gd#L23) | Variante mit eigener Texturgroesse, Schmutz und Abrieb. |
| [`static lack(tex_scale: float, grime := 0.6, wear := 0.85) -> ShaderMaterial`](../kit/look.gd#L35) | Bauteile ut_...: warmer Lack blaettert ab und wirkt verbeult (lack in kit/surface.gdshader). |
| [`static wasser() -> ShaderMaterial`](../kit/look.gd#L45) | Pro Blase eigenes Material. Nur das Shaderprogramm wird geteilt. |
| [`static stoff(id: String, tex_scale: float, grime := 0.55, wear := 0.8) -> ShaderMaterial`](../kit/look.gd#L52) | Der Stoff eines Modells nach seinem Namen: Werftteile bekommen den abgeblaetterten Lack. |
| [`static eis(tex_scale: float, grime := 0.3, wear := 0.0, art := 1.0) -> ShaderMaterial`](../kit/look.gd#L64) |  |
| [`static skin() -> ShaderMaterial`](../kit/look.gd#L74) | Haut des Marders: wie surface, kann aber durchscheinend gerastert werden (fade 0..1). |
| [`static faded(code: String) -> String`](../kit/look.gd#L84) |  |
| [`static glow(c: Color, energy := 2.0, alpha := 1.0) -> StandardMaterial3D`](../kit/look.gd#L89) |  |

### `kit/mesh_kit.gd` · MeshKit

[Quelltext](../kit/mesh_kit.gd) · 607 Zeilen · Basis `RefCounted`

> Baukasten fuer prozedurale Modelle. Alles landet in EINEM Mesh mit EINEM Material. Einheiten: Meter. +Y oben, -Z vorne. Die Dreiecksrichtung wird automatisch korrigiert. Vertexdaten: COLOR.rgb = Farbe, UV = (Leuchten, Kantenabrieb), UV2 = (Metall, Rauheit)

| Funktion | Kommentar im Code |
|---|---|
| [`mat(color: Color, metal := 0.0, rough := 0.6, emission := 0.0) -> MeshKit`](../kit/mesh_kit.gd#L28) | Setzt das Material fuer alles, was danach gebaut wird. |
| [`push(pos := Vector3.ZERO, rot_deg := Vector3.ZERO, scl := Vector3.ONE) -> MeshKit`](../kit/mesh_kit.gd#L37) | Merkt sich die aktuelle Transformation und wendet eine neue relativ dazu an. |
| [`push_x(t: Transform3D) -> MeshKit`](../kit/mesh_kit.gd#L44) |  |
| [`push_dir(pos: Vector3, dir: Vector3) -> MeshKit`](../kit/mesh_kit.gd#L51) | Legt die lokale +Y-Achse auf dir (z. B. um Zylinder oder Bolzen auszurichten). |
| [`pop() -> MeshKit`](../kit/mesh_kit.gd#L55) |  |
| [`static basis_y(dir: Vector3) -> Basis`](../kit/mesh_kit.gd#L60) |  |
| [`vert(p: Vector3, n: Vector3, edge := 0.0) -> int`](../kit/mesh_kit.gd#L69) |  |
| [`tri(a: int, b: int, c: int) -> void`](../kit/mesh_kit.gd#L78) |  |
| [`quad(a: int, b: int, c: int, d: int) -> void`](../kit/mesh_kit.gd#L88) |  |
| [`raw(points: PackedVector3Array, indices: PackedInt32Array, smooth_deg := 40.0, colors := PackedColorArray()) -> MeshKit`](../kit/mesh_kit.gd#L95) | Beliebiges Dreiecksnetz. Winkel unter smooth_deg werden glatt schattiert. colors ist optional (eine Farbe pro Punkt). |
| [`box(size: Vector3, bevel := 0.004, center := Vector3.ZERO) -> MeshKit`](../kit/mesh_kit.gd#L176) | Quader mit gefasten Kanten. Die Fasen bekommen automatisch Kantenabrieb. |
| [`cyl(radius: float, height: float, sides := 16, bevel := 0.003, radius_top := -1.0) -> MeshKit`](../kit/mesh_kit.gd#L250) | Zylinder oder Kegelstumpf entlang Y, mittig. radius_top &lt; 0 bedeutet: gleicher Radius. |
| [`lathe(profile: PackedVector2Array, sides := 24, smooth_deg := 38.0, sweep_deg := 360.0) -> MeshKit`](../kit/mesh_kit.gd#L279) | Drehkoerper um Y. profile = (Radius, Hoehe) von unten nach oben, Aussenseite zuerst. Fuer hohle Teile laeuft das Profil aussen hoch und innen wieder herunter. |
| [`sphere(radius: float, sides := 16, rings := 10, squash := Vector3.ONE) -> MeshKit`](../kit/mesh_kit.gd#L309) |  |
| [`ellipsoid(r: Vector3, sides := 16, rings := 10) -> MeshKit`](../kit/mesh_kit.gd#L313) |  |
| [`torus(big_r: float, small_r: float, seg := 24, sides := 8, sweep_deg := 360.0) -> MeshKit`](../kit/mesh_kit.gd#L328) |  |
| [`static smooth_points(p: PackedVector3Array, sub := 4) -> PackedVector3Array`](../kit/mesh_kit.gd#L345) | Weiche Zwischenpunkte (Catmull-Rom) fuer tube(). |
| [`tube(p: PackedVector3Array, radius: float, sides := 8, caps := true, radii := PackedFloat32Array()) -> MeshKit`](../kit/mesh_kit.gd#L357) | Schlauch, Kabel, Griff oder Feder entlang einer Punktfolge. radii optional: ein Radius pro Punkt. |
| [`extrude(poly: PackedVector2Array, depth: float, bevel := 0.002, smooth_deg := 30.0) -> MeshKit`](../kit/mesh_kit.gd#L395) | Extrudiert einen 2D-Umriss (XY) mittig entlang Z, mit Fase. |
| [`frame(outer: PackedVector2Array, inner: PackedVector2Array, depth: float) -> MeshKit`](../kit/mesh_kit.gd#L441) | Rahmen oder Lochscheibe: Aussen- und Innenumriss mit GLEICHER Punktzahl, extrudiert entlang Z. |
| [`static ngon(radius: float, sides: int, start_deg := 0.0) -> PackedVector2Array`](../kit/mesh_kit.gd#L466) |  |
| [`static round_rect(w: float, h: float, r: float, seg := 4) -> PackedVector2Array`](../kit/mesh_kit.gd#L473) |  |
| [`static gear_outline(r_out: float, r_in: float, teeth: int) -> PackedVector2Array`](../kit/mesh_kit.gd#L482) |  |
| [`bolt(pos: Vector3, normal: Vector3, radius := 0.008) -> MeshKit`](../kit/mesh_kit.gd#L493) | Sechskantschraube auf einer Flaeche. |
| [`label(text: String, height: float) -> MeshKit`](../kit/mesh_kit.gd#L516) | Aufgedruckter Text. Liegt in der lokalen XY-Ebene, Blickrichtung +Z, mittig. Etwa 0.0005 ueber die Flaeche setzen, sonst flimmert es. Umlaute gibt es nicht. |
| [`add_kit(o: MeshKit, xf := Transform3D.IDENTITY) -> MeshKit`](../kit/mesh_kit.gd#L542) | Fuegt ein anderes Modell ein. |
| [`tri_count() -> int`](../kit/mesh_kit.gd#L559) |  |
| [`aabb() -> AABB`](../kit/mesh_kit.gd#L563) |  |
| [`recenter() -> MeshKit`](../kit/mesh_kit.gd#L573) | Verschiebt das ganze Modell so, dass sein Mittelpunkt im Ursprung liegt. |
| [`flaechen() -> PackedVector3Array`](../kit/mesh_kit.gd#L581) | Alle Dreiecke einzeln, wie Mesh.get_faces(), aber ohne sie von der Grafikkarte zurueckzulesen. |
| [`commit(into: ArrayMesh = null) -> ArrayMesh`](../kit/mesh_kit.gd#L589) |  |
| [`felder() -> Array`](../kit/mesh_kit.gd#L598) | Punkte, Normalen, Farben und Dreiecke in der Ordnung von Mesh.ARRAY_*. |

### `kit/verbund.gd`

[Quelltext](../kit/verbund.gd) · 88 Zeilen · Basis `RefCounted`

> Haengt ein Modell zusammen? Im Spiel haelt nur, was sich beruehrt (MODELL_VORGABEN.md, Abschnitt Zusammenhalt). Beim Backen rueckt schliessen() Teile, die knapp in der Luft schweben, an ihren Nachbarn heran. Was weiter weg ist, meldet es: das ist ein Fehler im Modell, oder es sind wirklich zwei getrennte Dinge.

| Funktion | Kommentar im Code |
|---|---|
| [`static schliessen(arrays: Array) -> Array`](../kit/verbund.gd#L11) | arrays: eine Netzoberflaeche. Liefert [arrays, Meldungen, zugeschobene Teile]. |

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
| [`models/fr_schiff.gd`](../models/fr_schiff.gd) | DIE MORGENPOST Ein Schiff für lange Sonntage Name:       Morgenpost Typ:        Reisendes Postamt, Teesalon und Aussichtsschiff Erbauer:    Geschwister Sora und Emil Venn, Freie Werft Pelagien Baujahr:    2191 Maße:       22,40 × 10,80 × 30,00 m einschließlich Sonnensegel Besatzung:  Zwei, dazu acht Gäste und gelegentlich eine Katze Die Geschwister Venn bauten die Morgenpost aus dem aufgegebenen Entwurf eines interplanetaren Segelrennboots. Als die letzte regelmäßige Postlinie der äußeren Siedlungen eingestellt wurde, übernahmen sie die Strecke und richteten zwischen den alten Navigationsständen einen Teesalon ein. Heute kennt man das Schiff an seinem geflickten goldenen Segel und daran, dass ein Brief persönlich übergeben wird. Gestaltung: Tiefes Petrol, warmes Porzellan und Aprikosengold. Die Silhouette folgt einem Mantarochen, dessen Flügelspitzen sich nach oben rollen. Der gläserne Wintergarten sitzt in der Mitte des Rückens. Hinter ihm entfaltet sich ein asymmetrisches Sonnensegel aus einzeln verspannten Bahnen. Die Außenhaut wird als zusammenhängendes parametrisches Loft mit analytisch angenäherten Normalen aufgebaut. Die seitlichen Triebwerkskörper entstehen unmittelbar im Flügelprofil. MeshKit besitzt ein gemeinsames Material ohne eigenen Transparenzkanal. Die großen Sichtflächen werden deshalb aus Metallrahmen, schmalen Glassäumen und Reflexstreifen aufgebaut. Die freien Sichtfelder lassen den eingerichteten Innenraum sehen. fr_salon verwendet dieselbe Einrichtung wie fr_boot. Die offene Schnittansicht hat keine Decke und keine Vorderwand. Alle Koordinaten in Metern. +Y oben, Bug nach -Z. Keine externen Modelle oder zusätzlichen Ressourcen. |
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
| [`models/norm.gd`](../models/norm.gd) | Normteile fuer Modulvarianten: Anschluesse und Haltelaschen genau dort, wo der Steckbrief (data/module.json) sie nennt. So passt jede Ausfuehrung einer Modulart an dieselben Leitungen und Halterungen. Benutzen: const N := preload("res://models/norm.gd") N.anschluesse(k, "pumpe")          alle Stutzen und Stopfbuchsen, sie reichen von der Dichtflaeche 0.12 m ins Modul hinein N.halter(k, "pumpe", farbe)        Laschen an allen Haltepunkten, 0.12 m gross, der Koerper muss sie beruehren Danach kein recenter(): Der Ursprung ist Teil der Norm. |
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
| [`models/ut_pete.gd`](../models/ut_pete.gd) | PETE — Sonnige Aussichten seit 2178. Hochaufgelöste Konservendose mit gewickeltem Stoffetikett. Das Motiv folgt der Pixelvorlage aus tools/pixel_pete.py. Außenmaß: Ø 85 mm, Höhe einschließlich Falz 110 mm. Ursprung Mitte Boden, Hauptmotiv nach -Z, +Y oben. Die Konstruktion erfolgt intern in Millimetern. Erst das fertige Modell wird in Meter übertragen. Die Stoffbahn besitzt eine eigene Innen- und Außenseite, eingewebte Farbkanten, eine überlappende Abschlusskante, einzelne Stiche und einen leicht unregelmäßigen Gewebeverlauf. Gesicht und Buchstaben werden auf die Zylinderform gebogen. |
| [`models/ut_rohrrig.gd`](../models/ut_rohrrig.gd) | Nachgerüstete Rohrtragwerke für kleine Arbeitsboote. Konstruktionsmaße in Millimetern, Ausgabe in Metern. Rohrwand 5 mm. Flansche, Schellen, Laschen und Nähte sind eigene Körper. Ursprung jeweils Mitte Standfläche, Vorderseite -Z. |
| [`models/ut_schleim.gd`](../models/ut_schleim.gd) |  |
| [`models/ut_schweissen_arme.gd`](../models/ut_schweissen_arme.gd) | Schweißtechnik und Gelenkbaukasten der Werft. Werkstattmaße in Millimetern, Schnittstelle in Metern. Alle Einzelteile behalten ihre Gelenk- und Montageursprünge. |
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
| [`tools/abbau_masse.py`](../tools/abbau_masse.py) | Masse der Modelle fuer die Abbaustation und die Steckbriefe, die tools/plan_abbau.py braucht, kurz als Text fuer Codex. |
| [`tools/abbaubild.gd`](../tools/abbaubild.gd) | Baut die Abbaustation auf und macht Bilder: godot --path . -s tools/abbaubild.gd -- ort=pruefschiff plan=abbau [nur=name,name] [an] [warten=Sekunden] Ansicht: Ort und Blickziel in Schiffsmassen (x, y, s). an: schaltet vorher alle Geraete ein. Schreibt nach .tmp/abbau/ |
| [`tools/abbauprobe.gd`](../tools/abbauprobe.gd) | Rechenprobe der Abbaustation, ohne Bild: godot --headless --path . -s tools/abbauprobe.gd -- ort=pruefschiff plan=abbau |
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
| [`tools/bake_werft.gd`](../tools/bake_werft.gd) | Abgeleitete Teile fuer Schiffe mit Gerippe: passend gekuerzte Tanks und Halterungen. Nach bake.gd aufrufen. |
| [`tools/bauzeichnung.py`](../tools/bauzeichnung.py) | Schnelle Arbeitszeichnung zum Bauplan, ohne Godot (Anleitung: SCHIFFBAU.md). |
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
| [`tools/etappenprobe.gd`](../tools/etappenprobe.gd) | Etappen aus PLAYTEST.md ueber den echten Spielstart (orbit.tscn), mit Speichern und Neustart dazwischen: godot --headless --fixed-fps 60 --path . -s tools/etappenprobe.gd -- speicher=user://probe_etappe.res neu stand godot --headless --fixed-fps 60 --path . -s tools/etappenprobe.gd -- speicher=user://probe_etappe.res neu ort=4 bei=zug zug godot --headless --fixed-fps 60 --path . -s tools/etappenprobe.gd -- speicher=user://probe_etappe.res neu auftrag   (danach: nochmal auftragda) ... neu kabel   (danach: nochmal kabelda)   Zerfallsbatterie und Magnetgreifer im Wrack anbringen und verbinden danach jeweils: ... -- speicher=user://probe_etappe.res nochmal [zugda] |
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
| [`tools/hallenprobe.gd`](../tools/hallenprobe.gd) | Wasserhalle: Menge, Schwappen durch die Schwallwaende, Zeit je Bild. Bilder: .tmp/bild/halle.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/hallenprobe.gd |
| [`tools/haltprobe.gd`](../tools/haltprobe.gd) | Haelt die Pfote ein kleines Teil wirklich? Abstand Pfote zu Griffstelle im gezeichneten Bild, in Ruhe, in Fahrt, nach dem Rucksack und wenn mitten im Einstecken schon das naechste Teil gegriffen wird. godot --path . -s tools/haltprobe.gd -- [jung\|schneckenkatze] [orbit] |
| [`tools/handel_rechnen.py`](../tools/handel_rechnen.py) | Rechnet die Wirtschaft aus KONZEPT_HANDEL.md durch:   python tools/handel_rechnen.py |
| [`tools/handelbild.gd`](../tools/handelbild.gd) | Bilder von Haendlerschiffen: godot --path . -s tools/handelbild.gd -- ort=kontor bilder=ORDNER |
| [`tools/handelprobe.gd`](../tools/handelprobe.gd) | Laden und Automatik pruefen: godot --path . -s tools/handelprobe.gd -- ort=kontor [bilder=ORDNER] |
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
| [`tools/klebprobe.gd`](../tools/klebprobe.gd) | Kleben: Wand, geworfen, Modul an loser Kiste, loesen, Klebstelle schneiden, Wand weg, Spielstand godot --headless --fixed-fps 60 --path . -s tools/klebprobe.gd |
| [`tools/knotenmass.gd`](../tools/knotenmass.gd) | Misst, wie oft sich der sichtbare Marder selbst durchdringt oder in die Wand taucht. Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/knotenmass.gd -- SZENE [ohnegefuehl] Szenen: landen schraeg drehen boden schacht kisten tragen wenden. Glieder zaehlen als Kapseln aus den gezeichneten Teilen. |
| [`tools/konzept_triebwerke.py`](../tools/konzept_triebwerke.py) | Konzeptblatt: sechs Triebwerkstypen (Sci-Fi, keine Raketenglocke, keine blauen Leuchtkreise). Aufruf: python tools/konzept_triebwerke.py [ziel.png] |
| [`tools/konzeptbild.gd`](../tools/konzeptbild.gd) | Bildtafel fuer Konzeptskizzen, ungebacken: je Entwurf von vorn, von hinten und aufgeschnitten -> .tmp/bild/ID.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/konzeptbild.gd -- kz_boote [id ...] |
| [`tools/konzepttafel.py`](../tools/konzepttafel.py) | Zwei Entwuerfe je Aufgabe untereinander mit Namen und Idee: python tools/konzepttafel.py AUSGABE ID "Titel" "Idee" [ID "Titel" "Idee" ...] |
| [`tools/lastprobe.gd`](../tools/lastprobe.gd) | Rucksack von leer bis voll: Tempo, Bremsweg, Wende, Aufprall und wie weit der Beutel hinterherhinkt. godot --headless --fixed-fps 60 --path . -s tools/lastprobe.gd -- [jung\|schneckenkatze] Gang im Wrack, echter Rucksack mit fester Masse. |
| [`tools/lochprobe.gd`](../tools/lochprobe.gd) | Durch welche Oeffnung kommt welche Figur? Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/lochprobe.gd -- jung Loch: quadratische Oeffnung in einer Wand. Rohr: zwei Meter Schacht. Knick: Schacht mit rechtem Winkel. Sog: so starker Gegenzug, gegen den sie an einer Wand noch vorankommt. Druck: Kiste mit dieser Masse, die sie aus dem Weg schiebt. |
| [`tools/loesen.gd`](../tools/loesen.gd) | Fest verbaute Teile: sitzt etwas doppelt, und bleibt beim Zerschneiden und Loesen das Material gleich? godot --headless --fixed-fps 60 --path . -s tools/loesen.gd -- [ort=NAME] doppelt \| teile [name...] doppelt: zwei gleiche Teile am selben Platz, Teile ohne deutschen Namen. teile: von jeder Sorte eines durchschneiden, alle Bruchstuecke loesen, Rauminhalt und Groesse vergleichen. |
| [`tools/luefterprobe.gd`](../tools/luefterprobe.gd) | Raetselschiff, Schachtluefter: zerschneiden, nichts doppelt, alles treibt frei godot --headless --fixed-fps 60 --path . -s tools/luefterprobe.gd [-- klemmen] |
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
| [`tools/ortbau.gd`](../tools/ortbau.gd) | Baut einen Ort und meldet Aufbauzeit, Raeume, Teile und Fehler. godot --headless --fixed-fps 60 --path . -s tools/ortbau.gd -- ort=NAME |
| [`tools/ortbilder.gd`](../tools/ortbilder.gd) | Bilder fuer das F5-Menue: jeder Ort einmal von aussen und einmal von innen am Startpunkt -> assets/orte/NAME_a.jpg, NAME_i.jpg godot --path . --position -4000,0 --resolution 1024x576 -s tools/ortbilder.gd [-- neu NAME ...]   (ohne speicher=, sonst laedt er einen Stand) Vorhandene Bilder bleiben, ausser mit neu. Danach einmal --import. Wer einen Plan umbaut, nimmt ihn mit neu NAME wieder auf. |
| [`tools/ortprobe.gd`](../tools/ortprobe.gd) | Kommt man aus dem Orbit an Bord und wieder zurueck? Mit echtem Szenenwechsel: godot --headless --fixed-fps 60 --path . -s tools/ortprobe.gd [-- raetsel abbau] |
| [`tools/ortsregister.gd`](../tools/ortsregister.gd) | Zaehlt an einem Ort nach, was wirklich da ist, und schreibt es nach data/orte.json. Daraus zeichnet der Teilekatalog seine Ortsblaetter. Aufruf ueber bash tools/ortsregister.sh, das nur zaehlt, was sich geaendert hat. Von Hand: godot --headless --path . -s tools/ortsregister.gd -- liste              was veraltet ist, ohne ein Level zu bauen godot --headless --path . -s tools/ortsregister.gd -- ort=tanker [pruefen] ort=pruefschiff plan=raetsel zaehlt einen Plan, den main.gd noch nicht als Ort kennt |
| [`tools/ortsregister.sh`](../tools/ortsregister.sh) | Ortsregister nachziehen, ein Ort nach dem anderen: |
| [`tools/parcoursprobe.gd`](../tools/parcoursprobe.gd) | Laeuft jede Figur ihren Weg im Bewegungsparcours bis ins Ziel? Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/parcoursprobe.gd -- [jung\|schneckenkatze] [weg=anzug\|jung\|schneckenkatze] [renn] [versatz=N] [bild=ORDNER] |
| [`tools/pixel_pete.py`](../tools/pixel_pete.py) | Pixelbild einer Dose 'Pete' (eigenes Etikett, erfundenes Maskottchen). Aufruf: python tools/pixel_pete.py [ziel.png] |
| [`tools/plan_abbau.py`](../tools/plan_abbau.py) | Abbaustation am Asteroiden. |
| [`tools/plan_abzweige.py`](../tools/plan_abzweige.py) | Rohre vom Hauptstrang zu jedem Geraet, siehe tools/abzweige.gd. |
| [`tools/plan_bauart_a.py`](../tools/plan_bauart_a.py) | Schreibt data/schiffe/bauart_a.json: den Bauplan des Frachters nach Bauart Anselm. |
| [`tools/plan_bergbau.py`](../tools/plan_bergbau.py) | Bergbauflotte: ein Grubenschiff mit allen neuen Bordgeraeten und fuenf weitere Ruempfe, nach denselben Regeln wie plan_risse.py. |
| [`tools/plan_eigner.py`](../tools/plan_eigner.py) | Das eigene Schiff, noch unfertig: fuenf Plaetze sind leer, und genau dafuer sammelt man Teile (Hud.NEEDS).   python tools/plan_eigner.py |
| [`tools/plan_haendler.py`](../tools/plan_haendler.py) | Zwei Haendlerschiffe: Alteisenmann (Schrotthaendler) und Kolonialwaren (fliegender Laden mit Ramsch). |
| [`tools/plan_kleinboote.py`](../tools/plan_kleinboote.py) | Kleine Utility-Boote: eine Kabine, viel Werkzeug, ein Container angeschnallt oder Platz fuer einen. Rostiger Lack, abgenutzt. |
| [`tools/plan_kontor.py`](../tools/plan_kontor.py) | Haendlerschiff Kontor: Module in einer offenen Warenhalle.   python tools/plan_kontor.py   Ansehen: ort=kontor |
| [`tools/plan_kraemer.py`](../tools/plan_kraemer.py) | Haendlerschiff Kraemer: Kleinteile, zwei Marktfenster zum Vorbeifliegen.   python tools/plan_kraemer.py   Ansehen: ort=kraemer |
| [`tools/plan_kutter.py`](../tools/plan_kutter.py) | Kutter mit außenliegenden Gussrippen und geschweißten Verstärkungen. |
| [`tools/plan_luxus.py`](../tools/plan_luxus.py) | Weisses ziviles Luxusschiff: breite Fluegel, Heckflossen, flache Turbinen, grosses Cockpit mit Glasfront, Kueche, zwei Schlafzimmer mit |
| [`tools/plan_messe.py`](../tools/plan_messe.py) | Ausstellungshalle: jede Modulart mit allen Ausfuehrungen nebeneinander.   python tools/plan_messe.py |
| [`tools/plan_pruefen.py`](../tools/plan_pruefen.py) | Prueft die Einrichtung eines Schiffs: python tools/plan_pruefen.py bauart_a |
| [`tools/plan_pruefschiff.py`](../tools/plan_pruefschiff.py) | Bauplan des Pruefschiffs nach KONZEPT_MODULE.md:   python tools/plan_pruefschiff.py |
| [`tools/plan_raetsel.py`](../tools/plan_raetsel.py) | Rätselschiff mit acht Rätselräumen. |
| [`tools/plan_raetsel_huelle.py`](../tools/plan_raetsel_huelle.py) | Huelle des Raetselschiffs: Lage der acht Raeume, Gaenge, Zwischenraeume, Steigschacht, Turm und Rumpf. |
| [`tools/plan_risse.py`](../tools/plan_risse.py) | Schreibt die Bauplaene der weiteren Schiffe nach data/schiffe und die Auftraege fuer ihre Einrichtung nach auftraege/. |
| [`tools/plan_rohrboote.py`](../tools/plan_rohrboote.py) | Drei kleine Rohrrig-Boote im Retrofit-Gerüstlook: nachträglich mit Rohr verstärkt, Containersattel und Mast aufgeschweißt. |
| [`tools/plan_stealth.py`](../tools/plan_stealth.py) | Nachtschwalbe: ziviles Stealth-Luxusschiff. Flacher Flügelrumpf, breites Cockpit mit Panoramafront, Flur mit zwei Schlafzimmern, |
| [`tools/plan_tauschhof.py`](../tools/plan_tauschhof.py) | Haendlerschiff Tauschhof: Schrott und Container, auf beiden Seiten offen.   python tools/plan_tauschhof.py   Ansehen: ort=tauschhof |
| [`tools/plan_utility.py`](../tools/plan_utility.py) | Ausstellungshalle fuer die Werft-Bauteile ut_... (KONZEPT_UTILITY.md): alle Modelle nach Zweck gruppiert, mit Schild. |
| [`tools/plan_werftschiff.py`](../tools/plan_werftschiff.py) | Werftschiff mit Werkhalle und schweren Stahlverstärkungen. |
| [`tools/plan_wrack.py`](../tools/plan_wrack.py) | Schreibt den Bauplan des Wracks der Anselm Frey nach data/schiffe/wrack.json:   python tools/plan_wrack.py |
| [`tools/play.gd`](../tools/play.gd) | Spieltest ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/play.gd -- rundkurs\|sprint\|bergen\|kabel |
| [`tools/posenbild.gd`](../tools/posenbild.gd) | Bilder der Figur in schwierigen Haltungen (mit Fenster): godot --fixed-fps 60 --path . -s tools/posenbild.gd -- ORDNER [pose ...] Je Pose drei Ansichten: ganze Figur, Schulter und Arme, Taille und Huefte. Waende sind unsichtbar. |
| [`tools/postprobe.gd`](../tools/postprobe.gd) | Leute und Papiere pruefen: godot --headless --path . -s tools/postprobe.gd [-- lesen=TAGE] [saat=7] |
| [`tools/pruefprobe.gd`](../tools/pruefprobe.gd) | Prueft das Pruefschiff im Spiel: godot --headless --fixed-fps 60 --path . -s tools/pruefprobe.gd -- ort=pruefschiff [bau\|netz\|leitungen\|module\|wege] ... bau: Laeuft alles, sitzen Leitungen am Modell? leitungen: jede einzeln durchschneiden, das Richtige muss ausfallen, danach flicken. module: jedes Modul und Bauteil durchschneiden, jedes muss in geschlossene Teile zerfallen. wege: Raeume und Zwischenraum begehbar? |
| [`tools/raetsel_masse.py`](../tools/raetsel_masse.py) | Masse aller Modelle, die der Bau der Raetselraeume braucht, kurz als Text: Name Breite Hoehe Tiefe (Mitte, falls nicht 0). |
| [`tools/raetselbild.gd`](../tools/raetselbild.gd) | Baut das Raetselschiff auf und macht je Raum ein Bild: godot --path . -s tools/raetselbild.gd -- ort=pruefschiff plan=raetsel [nur=name,name] Ansicht: Ort und Blickziel in Schiffsmassen (x, y, s). Schreibt nach .tmp/raetsel/ |
| [`tools/raeume_story.py`](../tools/raeume_story.py) | Acht Raetselraeume fuer den Storymodus, jeder mit einer anderen Art Hindernis. Gezeichnet von tools/raumriss.py. |
| [`tools/ragdollmass.gd`](../tools/ragdollmass.gd) | Misst, wie ruhig sich der Marder bewegt. Ohne Fenster, fester Zeitschritt: godot --headless --fixed-fps 60 --path . -s tools/ragdollmass.gd -- [slalom wand schacht kisten aufprall greifen] Taille: Winkel zwischen Brust und Becken (Beugen, Seite, Verdrehen) und Zittern (Aenderung der Relativdrehung je Tick). Pfoten: Sprung = Pfotentempo gegen die Schulter ueber 12 m/s im freien oder schwingenden Zustand. |
| [`tools/railgunprobe.gd`](../tools/railgunprobe.gd) | Railgun der Abbaustation: uebernehmen, bewegte Ziele halten und treffen, Blech durchschlagen, nachladen, eigenes Schiff schonen. godot --headless --fixed-fps 60 --path . -s tools/railgunprobe.gd -- ort=abbau      mit Fenster und "bild" auch ein Bild |
| [`tools/raumriss.gd`](../tools/raumriss.gd) | Zeichnet einzelne Raeume als aufgeschnittene Kaesten aus den Modellen des Spiels. Gebraucht von tools/raumriss.py, das die Raeume beschreibt und die Blaetter setzt:   godot --path . -s tools/raumriss.gd -- .tmp/zeichnung/raeume_in.json Teile: m Modell, b Quader, r Rohr, k Kugel, f Figur. Farben, Normalen und Tiefe wie bei tools/zeichnung.gd. |
| [`tools/raumriss.py`](../tools/raumriss.py) | Risse der Raetselraeume fuer den Storymodus: ein Blatt je Raum, dazu eine Uebersicht. |
| [`tools/reiseprobe.gd`](../tools/reiseprobe.gd) | Kommt beim Ortswechsel alles mit? godot --headless --path . -s tools/reiseprobe.gd Wrack -> Kraemer -> Tauschhof -> Kraemer: Beutel, getragenes Teil, Buch, verkaufte Ware, Tragegestell, Papiere. |
| [`tools/ringprobe.gd`](../tools/ringprobe.gd) | Sonnenuhr: Koerbe fahren und lassen sich am Pult abschalten, der Ringstrom haelt einen Schnitt aus und den zweiten nicht. godot --headless --fixed-fps 60 --path . -s tools/ringprobe.gd     (ohne speicher=) |
| [`tools/riss_story.py`](../tools/riss_story.py) | Risszeichnungen zur Geschichte der Anselm Frey, massstaeblich aus den Bauplaenen.   python tools/riss_story.py |
| [`tools/rohrprobe.gd`](../tools/rohrprobe.gd) | Endet ein Rohr im Nichts? Prueft jedes Ende von Bordnetz-Leitungen und Rohrbuendeln: dort muss ein Anschluss sein, also ein Geraet, ein weiteres Rohr oder eine Durchfuehrung. godot --headless --fixed-fps 60 --path . -s tools/rohrprobe.gd -- [ort=NAME] [alles] |
| [`tools/rucksackprobe.gd`](../tools/rucksackprobe.gd) | Rucksack an der Figur: Sitz, Schwingen, Einstecken, Gewicht. godot --path . -s tools/rucksackprobe.gd -- [jung\|schneckenkatze] [bilder=ORDNER] |
| [`tools/schichtprobe.gd`](../tools/schichtprobe.gd) | Etappen auf Abbaustation und Raetselschiff durchgespielt, ohne Maus: jede Aufgabe wird ueber die echten Geraete erfuellt. godot --headless --fixed-fps 60 --path . -s tools/schichtprobe.gd -- ort=abbau        oder ort=raetsel, ort=geologe (nur Handgeraete) |
| [`tools/schiffbau.py`](../tools/schiffbau.py) | Baukasten fuer Schiffe nach KONZEPT_MODULE.md. Anleitung: SCHIFFBAU.md, Beispiel: tools/plan_kutter.py |
| [`tools/schiffbau_handel.py`](../tools/schiffbau_handel.py) | Bauweisen fuer Haendlerschiffe, Grundlage ist tools/schiffbau.py. Konzept: KONZEPT_HANDEL.md |
| [`tools/schiffbau_probe.py`](../tools/schiffbau_probe.py) | Meldet die Pruefung in tools/schiffbau.py wirklich jeden Regelverstoss?   python tools/schiffbau_probe.py |
| [`tools/schiffbild.gd`](../tools/schiffbild.gd) | Ein Schiff von allen Seiten und jeder Raum von innen, je Schiff ein Bogen: .tmp/bild/NAME.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/schiffbild.gd -- NAME ...     (ohne speicher=) |
| [`tools/schiffe.gd`](../tools/schiffe.gd) | Schiffe: fliegen, anhalten, an Bord gehen, Pult und Greifarm, Ladung, Weiterflug, Schaden. godot --headless --fixed-fps 60 --path . -s tools/schiffe.gd -- flug\|bord\|arm\|schaden [schiff] |
| [`tools/schiffpruef.gd`](../tools/schiffpruef.gd) |  |
| [`tools/schiffpruef.py`](../tools/schiffpruef.py) |  |
| [`tools/schiffpruef.sh`](../tools/schiffpruef.sh) | schiffpruef.sh NAME ...: ein neu gebautes Schiff laden, vermessen, zerschneiden und aufnehmen. Ergebnis kurz, Bilder in .tmp/bild |
| [`tools/schleimprobe.gd`](../tools/schleimprobe.gd) | Schleimdose: Klecks sitzt am Ziel, Loses klebt daran, Klecks auf losem Teil, verdampfen, Spielstand. Mit Fenster Bilder: .tmp/bild/schleim.jpg godot --headless --fixed-fps 60 --path . -s tools/schleimprobe.gd |
| [`tools/schnitte.py`](../tools/schnitte.py) | Schnittzeichnungen des Raetselschiffs: was zwischen und um die acht Raeume liegt. |
| [`tools/schnitte_blaetter.py`](../tools/schnitte_blaetter.py) |  |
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
| [`tools/steckprobe.gd`](../tools/steckprobe.gd) | Raetselschiff: Batteriekern hinhalten und mit B stecken, Kran bekommt Strom godot --headless --fixed-fps 60 --path . -s tools/steckprobe.gd |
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
| [`tools/wasserprobe.gd`](../tools/wasserprobe.gd) | Wasser: Masse, Schwappen, Schnitt, Saugen, Rohr, Loeschen, Frost, Preis, Kosten godot --headless --fixed-fps 60 --path . -s tools/wasserprobe.gd -- [masse schneiden saugen loeschen frost figur strom]   (ohne speicher=) |
| [`tools/web_bauen.sh`](../tools/web_bauen.sh) | Webversion nach web/ bauen:   bash tools/web_bauen.sh |
| [`tools/web_pakete.gd`](../tools/web_pakete.gd) | Packt die Schiffsmodelle fuer die Webversion in zwei etwa gleich grosse Pakete (GitHub nimmt hoechstens 100 MB je Datei). godot --headless --path . -s tools/web_pakete.gd -- web |
| [`tools/wegprobe.gd`](../tools/wegprobe.gd) | Kommt jede Figur ueberall hin? Ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/wegprobe.gd -- ort=wrack masse         ab welcher Dicke ist welcher Raum erreichbar godot --headless --fixed-fps 60 --path . -s tools/wegprobe.gd -- ort=wrack flug jung      die Figur fliegt wirklich durch alle Raeume |
| [`tools/werftbild.gd`](../tools/werftbild.gd) | Bilder und Bildrate auf Schiffen mit Gerippe: godot --path . -s tools/werftbild.gd -- ort=bauart_a [ansicht ...] Ansicht: Ort und Blickrichtung in Schiffsmassen (x, y, s) |
| [`tools/werftprobe.gd`](../tools/werftprobe.gd) | Pruefung der Schiffe mit Gerippe: godot --headless --fixed-fps 60 --path . -s tools/werftprobe.gd -- ort=bauart_a rundgang\|strom\|sprit\|struktur\|pulte\|flicken\|allgemein |
| [`tools/werftschiffprobe.gd`](../tools/werftschiffprobe.gd) | Werftschiff: Aufbau und Wirkungen (Verpackung, Schweissarm, Traktor, Rahmen). godot --headless --fixed-fps 60 --path . -s tools/werftschiffprobe.gd -- ort=pruefschiff plan=werftschiff |
| [`tools/wrackprobe.gd`](../tools/wrackprobe.gd) | Prueft das Wrack der Anselm Frey: Strom, Wasser, Treibstoff, Halt und Zwischenraeume. godot --headless --fixed-fps 60 --path . -s tools/wrackprobe.gd -- strom\|wasser\|sprit\|probeschnitt\|halt\|gang |
| [`tools/zangenbild.gd`](../tools/zangenbild.gd) | Zange eines neuen Schiffs offen, halb und geschlossen: .tmp/bild/zange_NAME.jpg godot --path . --position -4000,0 --resolution 960x540 -s tools/zangenbild.gd -- neu_nahtfalter |
| [`tools/zangenprobe.gd`](../tools/zangenprobe.gd) |  |
| [`tools/zeichnung.gd`](../tools/zeichnung.gd) | Risszeichnungen: baut die Schiffe genau wie im Spiel (Werft), bricht sie auf und gibt Farbe, Normalen und Tiefe fuer tools/zeichnung.py aus.   godot --path . -s tools/zeichnung.gd -- blatt1\|blatt2\|blatt3\|blatt4\|blatt5 [Massstab] [ansicht ...] |
| [`tools/zeichnung.py`](../tools/zeichnung.py) | Macht aus den Durchgaengen von tools/zeichnung.gd die beschrifteten Risszeichnungen. |
| [`tools/zentralprobe.gd`](../tools/zentralprobe.gd) | Zentralcomputer pruefen: godot --path . -s tools/zentralprobe.gd -- ort=pruefschiff [bilder=ORDNER] |
| [`tools/zielprobe.gd`](../tools/zielprobe.gd) | Was kostet das Zielen je Tick? godot --headless --fixed-fps 60 --path . -s tools/zielprobe.gd [-- orbit] Vergleicht ausserdem an vielen Stellen im Wrack, ob die Vorauswahl dasselbe findet wie die Suche ueber alles. |

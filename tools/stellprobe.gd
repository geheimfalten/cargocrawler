extends "res://tools/pruefprobe.gd"
## Prueft die Einstellungen: godot --headless --fixed-fps 60 --path . -s tools/stellprobe.gd -- ort=pruefschiff [ruhe strom hitze druck platzen vorrat akku abgang pult wirkung tempo]
## Vorspulen: `lauf(s)` rechnet s Sekunden Waerme und Verbrauch, ohne auf die Welt zu warten.
var k: Stellwerk

func _nichts() -> void:
	k = n as Stellwerk

func lauf(s: float) -> void:
	for i in int(s * 2.0): k.schritt(0.5)

func st(a: String) -> Stellwerk.Stellung: return k.stellungen[a]
func ge(a: String) -> Netz.Geraet: return k.geraete[a]
func stell(a: String, e: String, w_: int) -> void: k.stellen(ge(a), e, w_)
func an(a: String) -> bool: return ge(a).laeuft

## Alles auf Anfang, Vorraete voll.
func neu() -> void:
	k = n as Stellwerk
	k.zeit = true
	for s: Stellwerk.Stellung in k.stellungen.values():
		s.waerme = 0.0
		s.heiss = false
		s.stand = 1.0
		for e: String in s.art.einstellungen: s.werte[e] = int(s.art.einstellungen[e].start)
		for e: String in s.werte: if e.contains("."): s.werte[e] = 1
		s.g.an = true
	k.rechnen()

func ruhe_() -> void:
	neu()
	lauf(300)
	var tot := []
	for g: Netz.Geraet in k.geraete.values(): if not g.laeuft: tot.push_back("%s: %s" % [g.titel, g.grund])
	say(tot.is_empty(), "Voreinstellung traegt alles fuenf Minuten lang %s" % str(tot))
	var v := k.versorgung(ge("reaktor"))
	say(v[1] <= v[0], "Verbrauch %d von %d kW" % [v[1], v[0]])
	say(st("reaktor").waerme == 0.0 and st("triebwerk_1").waerme == 0.0, "nichts wird warm")

func strom() -> void:
	neu()
	stell("reaktor", "Leistung", 0)
	var tw := ["triebwerk_1", "triebwerk_2", "triebwerk_3"].filter(func(a: String) -> bool: return not an(a)).size()
	say(not an("kran") and an("steuer") and an("v5") and an("wasser"), "gedrosselt: Kran faellt aus, Licht, Steuerung und Wasser bleiben (%d Triebwerke aus)" % tw)
	stell("schwerkraft", "Stärke", 0)
	for a in ["triebwerk_1", "triebwerk_2", "triebwerk_3"]: ge(a).an = false
	k.rechnen()
	say(an("kran"), "Verbraucher abgeschaltet: der Kran laeuft wieder")
	neu()
	stell("schrank", "Hauptschalter", 0)
	say(not an("triebwerk_1") and an("reaktor"), "Hauptschalter aus: Triebwerke aus, Reaktor laeuft")

func hitze() -> void:
	neu()
	stell("reaktor", "Leistung", 2)
	lauf(60)
	say(an("reaktor") and st("reaktor").waerme > 0.7, "volle Last mit normaler Kuehlung: nach 60 s %d %% warm" % roundi(st("reaktor").waerme * 100))
	stell("reaktor", "Kühlung", 2)
	lauf(5)
	say(st("reaktor").rate > 0.0, "starke Kuehlung allein genuegt nicht, das Wasser fehlt")
	stell("wasser", "Durchfluss", 2)
	lauf(60)
	say(an("reaktor") and st("reaktor").waerme == 0.0, "mit hohem Durchfluss kuehlt er ab und traegt volle Last")
	neu()
	stell("reaktor", "Leistung", 2)
	lauf(90)
	say(not an("reaktor") and ge("reaktor").grund == "überhitzt" and an("v5"), "ueberhitzt: Reaktor aus, Bruecke haengt an der Akkubank")
	stell("reaktor", "Leistung", 1)
	lauf(40)
	say(an("reaktor"), "abgekuehlt startet er wieder")
	neu()
	stell("triebwerk_1", "Gemisch", 0)
	lauf(30)
	say(an("triebwerk_1"), "mager bei vollem Schub: nach 30 s noch an, %d %% warm" % roundi(st("triebwerk_1").waerme * 100))
	lauf(10)
	say(not an("triebwerk_1") and an("triebwerk_2"), "danach schaltet es ab, die anderen laufen")
	lauf(40)
	say(not an("triebwerk_1"), "kalt zuendet es nicht von selbst")
	ge("triebwerk_1").an = true
	stell("triebwerk_1", "Schub", 0)
	lauf(120)
	say(an("triebwerk_1") and st("triebwerk_1").waerme == 0.0, "mager bei einem Drittel Schub haelt es durch")

func druck() -> void:
	neu()
	say(is_equal_approx(k.druck[ge("triebwerk_1").braucht.sprit], 4.0) and is_equal_approx(k.druck["pumpe.aus"], 5.0), "4 bar am Triebwerk, 5 bar hinter der Pumpe")
	stell("pumpe", "Druck", 0)
	say(k.schub(ge("triebwerk_1")).stottert and (w._schub.triebwerk_1[0] as Strahl).stoerung > 0.0, "niedriger Pumpendruck: Triebwerke stottern sichtbar")
	stell("pumpe", "Druck", 2)
	say(not k.schub(ge("triebwerk_1")).stottert and is_equal_approx(k.druck[ge("triebwerk_1").braucht.sprit], 4.0), "hoher Pumpendruck, Regler auf 4 bar: Triebwerke geschuetzt")
	stell("regler", "Enddruck", 2)
	lauf(30)
	say(st("triebwerk_1").waerme > 0.2, "Regler auf 6 bar: Triebwerke werden heiss (%d %%)" % roundi(st("triebwerk_1").waerme * 100))

func platzen() -> void:
	neu()
	var s: Netz.Strang = null
	for x in k.straenge: if x.b == "triebwerk_3.sprit": s = x
	s.bruch.push_back(1)
	k.rechnen()
	say(not an("triebwerk_3") and k.lecks.has(s), "Leitung zum Hecktriebwerk offen, sie leckt")
	(s.teile[1] as Node3D).queue_free()
	k.flicken([s, 1, Vector3.ZERO])
	lauf(20)
	say(an("triebwerk_3") and s.bruch.is_empty(), "geflickt haelt sie bei normalem Druck")
	stell("pumpe", "Druck", 2)
	stell("regler", "Enddruck", 2)
	lauf(3)
	say(s.bruch.is_empty(), "bei hohem Druck haelt der Flicken noch 3 s")
	lauf(3)
	await warten(0.5)
	say(s.bruch.has(1) and k.lecks.has(s) and not an("triebwerk_3") and an("triebwerk_1"), "dann platzt nur das geflickte Rohr")
	k.flicken([s, 1, Vector3.ZERO])

func vorrat() -> void:
	neu()
	var t := ge("tank_1").node as Loot
	var kg := t.kg
	var wert := t.value
	lauf(60)
	var normal := 1.0 - st("tank_1").stand
	say(normal > 0.02 and t.kg < kg and t.value < wert, "eine Minute Vollschub: Tank %d %% leer, %d -> %d kg, %d -> %d Cr" % [roundi(normal * 100), kg, t.kg, wert, t.value])
	neu()
	for a in ["triebwerk_1", "triebwerk_2", "triebwerk_3"]: stell(a, "Gemisch", 2)
	lauf(60)
	say(1.0 - st("tank_1").stand > normal * 1.4, "fettes Gemisch braucht mehr (%d %%)" % roundi((1.0 - st("tank_1").stand) * 100))
	lauf(1200)
	say(not an("tank_1") and not an("triebwerk_1") and ge("tank_1").grund == "leer", "Tanks leer: Triebwerke aus")
	say(t.value >= int(wert * 0.3), "leerer Tank ist noch %d Cr wert" % t.value)

func akku() -> void:
	neu()
	ge("reaktor").an = false
	k.rechnen()
	var v := k.versorgung(ge("akku"))
	say(an("v5") and an("steuer") and an("wasser") and not an("triebwerk_1"), "Reaktor aus: die Akkubank traegt Licht, Steuerung und Wasser (%d von %d kW)" % [v[1], v[0]])
	lauf(400)
	say(not an("v5") and ge("akku").grund == "leer", "nach %d s ist sie leer, das Schiff ist dunkel" % 400)
	ge("reaktor").an = true
	k.rechnen()
	say(not an("v5"), "Reaktor ein: ohne Wasser und Akku startet nichts")
	neu()
	st("akku").stand = 0.0
	stell("akku", "Betrieb", 0)
	lauf(120)
	say(st("akku").stand > 0.1, "laden: nach zwei Minuten %d %%" % roundi(st("akku").stand * 100))
	ge("reaktor").an = false
	k.rechnen()
	say(not an("v5"), "auf laden vergessen: im Notfall bleibt es dunkel")

func abgang() -> void:
	neu()
	var q := k.einstellungen(ge("v5"))
	print("         ", q.map(func(x: Array) -> String: return x[1]))
	for e: Array in q:
		if String(e[1]).ends_with(ge("steuer").titel): stell("v5", e[0], 0)
	say(not an("steuer") and an("v5") and ge("triebwerk_1").grund == "kein Signal", "Abgang zum Steuercomputer aus: kein Signal an den Triebwerken")
	neu()
	for e: Array in q:
		if String(e[1]).ends_with("Lampen"): stell("v5", e[0], 0)
	say(an("v5") and (w._lampen.bruecke as Array).all(func(x: Array) -> bool: return x[0].light_energy == 0.0), "Abgang Lampen aus: Bruecke dunkel, Verteiler laeuft")
	for e: Array in q: stell("v5", e[0], 1)
	say((w._lampen.bruecke as Array).any(func(x: Array) -> bool: return x[0].light_energy > 0.0), "wieder ein: hell")

func pult() -> void:
	neu()
	var f := k.fern(ge("steuer"))
	say(f.has(ge("triebwerk_1")) and f.has(ge("reaktor")) and not f.has(ge("regler")), "Steuercomputer erreicht %d Module, den Druckregler ohne Kabel nicht" % f.size())
	var b: Einstellpult = null # am Steuercomputer kann inzwischen der Zentralcomputer (zentrale.gd) davorsitzen
	for c in w.get_children(): if c is Einstellpult: b = c
	k.bedienen(ge("pumpe"))
	say(b.visible and k.offen, "Pult geht auf")
	b.taste(KEY_D)
	say(int(st("pumpe").werte.Druck) == 2, "D stellt hoeher")
	b.taste(KEY_D)
	say(int(st("pumpe").werte.Druck) == 2, "am Anschlag bleibt es stehen")
	b.taste(KEY_B)
	say(not b.visible and not k.offen, "B schliesst")
	b.auf(ge("steuer"))
	for i in f.size(): b.taste(KEY_E)
	say(b.nr == 0 and b.ist_fern(), "E blaettert einmal rundum")
	b.zu()
	ge("reaktor").an = false
	k.rechnen()
	say(k.bedienbar(ge("reaktor")) and not an("reaktor"), "abgeschalteter Reaktor laesst sich weiter einstellen")
	say(k.wert(ge("reaktor"), "Betrieb") == 0, "und zeigt Betrieb: aus")
	var l := ge("flutlicht").node as Loot
	var war := l.share
	l.share = 0.5
	k.rechnen()
	say(not k.bedienbar(ge("flutlicht")) and ge("flutlicht").grund == "zerstört", "zerschnittenes Modul: zerstoert, nicht einstellbar")
	l.share = war
	k.rechnen()
	neu()
	var ohne := []
	for a: String in k.stellungen:
		if k.einstellungen(ge(a)).size() and not w.pulte.any(func(x: Dictionary) -> bool: return x.geraet == ge(a)): ohne.push_back(a)
	say(ohne.is_empty(), "jedes einstellbare Modul laesst sich am Gehaeuse bedienen %s" % str(ohne))

func wirkung() -> void:
	neu()
	var f := (w._schub.triebwerk_1[2] as Forces)
	var voll := f.strength
	stell("triebwerk_1", "Schub", 0)
	say(f.strength < voll * 0.4, "ein Drittel Schub: Strahl drueckt mit %.0f statt %.0f" % [f.strength, voll])
	var g := (w._feld.schwerkraft[0] as Forces)
	stell("schwerkraft", "Stärke", 1)
	say(is_equal_approx(g.strength, 1.2), "Schwerkraft halb")
	stell("luft", "Luftmenge", 2)
	say((w._feld.luft[0] as Forces).strength > 0.4, "Luftzug an")
	stell("garten", "Licht", 0)
	say((w._feld.garten[0] as OmniLight3D).light_energy == 0.0, "Pflanzenlicht aus")
	stell("flutlicht", "Licht", 0)
	say(not an("flutlicht"), "Flutlicht aus")

func tempo() -> void:
	neu()
	var t := Time.get_ticks_usec()
	for i in 20: k.schritt(0.5)
	print("         Schritt alle 0.5 s: %.1f ms" % ((Time.get_ticks_usec() - t) / 20000.0))
	t = Time.get_ticks_usec()
	for i in 5: stell("reaktor", "Leistung", i % 2)
	print("         Umstellen mit Lastabwurf: %.1f ms" % ((Time.get_ticks_usec() - t) / 5000.0))
	t = Time.get_ticks_usec()
	for i in 50: k.rechnen()
	print("         Rechnen ohne Aenderung: %.2f ms" % ((Time.get_ticks_usec() - t) / 50000.0))

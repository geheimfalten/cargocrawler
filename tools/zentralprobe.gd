extends SceneTree
## Zentralcomputer pruefen: godot --path . -s tools/zentralprobe.gd -- ort=pruefschiff [bilder=ORDNER]
var fehler := 0
var ordner := ""
var m: Node
var z: Node
var k: Stellwerk


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="):
			ordner = a.trim_prefix("bilder=")
	_los()


func warte(n: int) -> void:
	for f in n:
		await process_frame


func bild(n: String) -> void:
	if ordner != "":
		root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


func druck(c: Key) -> void:
	for an: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = c
		e.physical_keycode = c
		e.pressed = an
		root.push_input(e)


func klick(at: Vector2) -> void:
	for an: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = z.schirm.fenster(at)
		e.pressed = an
		root.push_input(e, true)


## Alles, was sich durch eine Vorschau nicht aendern darf.
func abdruck() -> String:
	var t := PackedStringArray()
	for g: Netz.Geraet in k.geraete.values():
		t.push_back("%s %s %s %s %s %s" % [g.name, g.an, g.laeuft, g.grund, g.frist, g.braucht])
	for s: Stellwerk.Stellung in k.stellungen.values():
		t.push_back("%s %s %s %.3f %s" % [s.werte, s.abwurf, s.heiss, s.waerme, s.stand])
	return "\n".join(t) + str(k.nass) + str(k.druck)


## Geraet nach Namen, sonst das erste dieser Art: Die Schiffe benennen ihre Teile verschieden.
func ge(n: String) -> Netz.Geraet:
	if k.geraete.has(n):
		return k.geraete[n]
	for s: Stellwerk.Stellung in k.stellungen.values():
		if s.artname == n.get_slice("_", 0):
			return s.g
	return null


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(40)
	z = m.zentrale
	k = m.level.netz as Stellwerk
	ok("das Schiff hat einen Zentralcomputer", z != null and z.glas != null)
	if z == null or z.glas == null:
		quit(1)
		return
	var d: Vector3 = -z.glas.global_basis.z.normalized()
	for f in 80:
		m.p.teleport(z.glas.global_position - d * 1.7 + Vector3(0, -0.3, 0), Basis.looking_at(d), Vector3.ZERO)
		m.cam.rot = Basis.looking_at(d)
		await process_frame
	bild("z1_davor")
	ok("B wird am Steuercomputer angeboten", not m.desk.is_empty() and m.desk.geraet == z.steuer)
	var ta := Time.get_ticks_msec()
	await warte(60)
	print("  Bildrate davor: %d" % roundi(60000.0 / (Time.get_ticks_msec() - ta)))
	m.bot = false
	druck(KEY_B)
	await warte(50)
	ok("B öffnet ihn, die Welt läuft weiter", z.offen and not paused)
	bild("z2_offen")
	ta = Time.get_ticks_msec()
	await warte(60)
	print("  Bildrate offen: %d" % roundi(60000.0 / (Time.get_ticks_msec() - ta)))
	z.set_process(false)
	ta = Time.get_ticks_msec()
	await warte(60)
	print("  ein Bild zeichnen: %.1f ms" % (z.dauer / 1000.0))
	print("  Bildrate offen, Bild steht: %d" % roundi(60000.0 / (Time.get_ticks_msec() - ta)))
	z.set_process(true)
	print("  Module im Plan: %d, davon verstellbar %d, Meldungen: %s" % [z.geraete.size(), z.geraete.filter(func(g: Netz.Geraet) -> bool: return z.stellbar(g).size() > 0).size(), z.meldungen().map(func(q: Array) -> String: return q[1])])

	# Die Vorschau darf nichts veraendern und muss stimmen
	k.zeit = true
	z.waehlen(ge("reaktor"))
	var falsch := 0
	var rein := 0
	var geprueft := 0
	var t0 := Time.get_ticks_usec()
	for g: Netz.Geraet in z.geraete:
		for q: Array in z.stellbar(g):
			for w in (q[2] as Array).size():
				if w == z.stufe(g, q[0]) or not z.erreichbar(g):
					continue
				var vor := abdruck()
				var t2 := Time.get_ticks_usec()
				var p: Array = z.probe({g: {q[0]: w}})
				rein += Time.get_ticks_usec() - t2
				if abdruck() != vor:
					falsch += 1
					print("    Vorschau hat etwas verändert: %s %s" % [g.titel, q[1]])
				var war: int = z.stufe(g, q[0])
				z.stellen(g, q[0], w)
				for h: Netz.Geraet in p[1].laeuft:
					if h.laeuft != p[1].laeuft[h]:
						falsch += 1
						print("    Vorschau irrt: %s %s auf %s, %s läuft %s" % [g.titel, q[1], q[2][w], h.titel, h.laeuft])
				z._setzen(g, {q[0]: war}) # unmittelbar: vielleicht hat er sich gerade selbst das Signal abgedreht
				k.rechnen()
				geprueft += 1
	print("  %d Einstellungen durchgespielt, %.1f ms je Vorschau, %.1f ms samt Umstellen" % [geprueft, rein / 1000.0 / maxf(geprueft, 1), (Time.get_ticks_usec() - t0) / 1000.0 / maxf(geprueft, 1)])
	var t3 := Time.get_ticks_usec()
	for i in 20:
		z.meldungen()
	print("  Meldungen sammeln: %.1f ms" % ((Time.get_ticks_usec() - t3) / 20000.0))
	ok("Vorschau stimmt mit dem überein, was dann geschieht", falsch == 0)

	# Verstellen mit Tasten
	z.waehlen(ge("reaktor"))
	var alle: Array = z.stellbar(ge("reaktor"))
	for i in alle.size():
		if alle[i][0] == "Leistung":
			z.zeile = i
	druck(KEY_A)
	ok("A sucht nur aus", z.entwurf.size() > 0 and k.wert(ge("reaktor"), "Leistung") == 1)
	print("    Vorschau: %s" % [z.vorschau])
	await warte(10)
	bild("z3_vorschau")
	druck(KEY_SPACE)
	ok("Leertaste übernimmt", k.wert(ge("reaktor"), "Leistung") == 0)
	await warte(10)
	bild("z4_gedrosselt")
	print("    Meldungen: %s" % [z.meldungen().map(func(q: Array) -> String: return q[1])])
	# Programme
	druck(KEY_1)
	ok("Programm zeigt, was es ändert", z.programm == "Werk" and z.unterschied("Werk").size() > 0)
	await warte(10)
	bild("z5_programm")
	druck(KEY_SPACE)
	ok("Programm Werk stellt zurück", k.wert(ge("reaktor"), "Leistung") == 1 and z.unterschied("Werk").is_empty())
	z.merken("Speicher 1")
	z.stellen(ge("pumpe"), "Druck", 2)
	z.stellen(ge("reaktor"), "Leistung", 0)
	druck(KEY_2)
	druck(KEY_SPACE)
	ok("Speicher 1 holt beides zurück", k.wert(ge("pumpe"), "Druck") == 1 and k.wert(ge("reaktor"), "Leistung") == 1)
	# Triebwerke
	var tw := ge("triebwerk_1")
	z.stellen(tw, "!an", 1)
	ok("Triebwerk lässt sich zünden", tw.an and tw.laeuft)
	z.waehlen(tw)
	z.entwerfen("Gemisch", 0)
	print("    Triebwerk mager: %s" % [z.vorschau])
	await warte(10)
	bild("z6_triebwerk")
	z._verwerfen()
	# Maus: ein Zeichen im Plan anklicken
	await warte(10)
	var pumpe := ge("pumpe")
	klick(z._platz[pumpe])
	ok("Klick im Plan wählt %s" % z.wahl.titel, z.wahl == pumpe)
	await warte(12)
	for f: Array in z._flaechen: # Stufe "hoch" der Pumpe
		if (f[1] as Callable).get_method() == "_klick" and f[1].get_bound_arguments()[2] == 2:
			klick((f[0] as Rect2).get_center())
			break
	ok("Klick auf eine Stufe sucht sie aus", z.entwurf.get("wert", -1) == 2)
	await warte(10)
	bild("z7_pumpe")
	z._verwerfen()
	# Den eigenen Strom abdrehen: Die Vorschau muss davor warnen
	var gewarnt := false
	for g: Netz.Geraet in z.geraete:
		for q: Array in z.stellbar(g):
			if String(q[1]).contains(z.steuer.titel):
				z.waehlen(g)
				z.entwerfen(q[0], 0)
				gewarnt = z.vorschau.any(func(x: Array) -> bool: return String(x[0]).contains("selbst geht aus"))
				print("    Eigener Abgang: %s" % [z.vorschau])
				await warte(10)
				bild("z8b_selbst")
	ok("Vorschau warnt, wenn man sich selbst abschaltet", gewarnt)
	z._verwerfen()
	# Verteiler
	z.waehlen(ge("v2" if k.geraete.has("v2") else "verteiler"))
	await warte(10)
	bild("z8_verteiler")
	druck(KEY_X)
	await warte(10)
	bild("z9_seite")
	var t1 := Time.get_ticks_msec()
	await warte(60)
	print("  Bildrate am Zentralcomputer: %d" % roundi(60000.0 / (Time.get_ticks_msec() - t1)))
	# Signal weg: Kabel zwischen Heck und Computer durchtrennt
	z.stellen(tw, "!an", 0)
	var s: Netz.Strang = null
	for x in k.straenge:
		if x.medium == "daten" and (x.a.begins_with("reaktor.") or x.b.begins_with("reaktor.")):
			s = x
	if s:
		s.bruch.push_back(0)
		k.rechnen()
		await warte(15)
		ok("ohne Kabel antwortet der Reaktor nicht", not z.erreichbar(ge("reaktor")))
		var war := k.wert(ge("reaktor"), "Leistung")
		z.stellen(ge("reaktor"), "Leistung", 2)
		ok("und lässt sich nicht verstellen", k.wert(ge("reaktor"), "Leistung") == war)
		z.waehlen(ge("reaktor"))
		await warte(10)
		bild("z10_kein_signal")
		s.bruch.clear()
		k.rechnen()
	z.steuer.sperre = "Probe"
	k.rechnen()
	await warte(40)
	ok("ohne Strom geht er aus und die Kamera kehrt zurück", not z.offen and m.cam.current and z._hell == 0.0)
	z.steuer.sperre = ""
	k.rechnen()
	await warte(50)
	# am Gehaeuse bleibt das kleine Pult
	k.pultbild.call("auf", ge("pumpe"))
	ok("am Gehäuse geht weiter das kleine Pult auf", z.alt.visible and not z.offen)
	z.alt.call("zu")
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

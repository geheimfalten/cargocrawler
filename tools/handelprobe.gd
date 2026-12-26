extends SceneTree
## Laden und Automatik pruefen: godot --path . -s tools/handelprobe.gd -- ort=kontor [bilder=ORDNER]
var fehler := 0
var ordner := ""
var m: Node
var l: Node
var a: Node
var k: Stellwerk


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		if x.begins_with("bilder="):
			ordner = x.trim_prefix("bilder=")
	_los()


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func bild(n: String) -> void:
	if ordner != "" and DisplayServer.get_name() != "headless":
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


## Vor ein Modul stellen und es ansehen.
func vor(n: Node3D, weit := 1.7, hoch := 0.0) -> void:
	var d := n.global_basis.z.normalized()
	for f in 40:
		m.p.teleport(n.global_position - d * weit + Vector3(0, hoch - 0.25, 0), Basis.looking_at(d), Vector3.ZERO)
		m.cam.rot = Basis.looking_at(d)
		await physics_frame


## Das Teil in die Pfoten geben, auch nach einem Ortswechsel.
func halte(x: Loot) -> void:
	for f in 4:
		x.freeze = false
		x.global_position = m.p.chest.global_position + m.p.chest.global_basis * Vector3(0, -0.2, -0.6)
		x.linear_velocity = m.p.vel
		await physics_frame
	if m.p.held != x:
		m.p.grab(x, x.size)
	await warte(6)


func art(name_: String) -> Netz.Geraet:
	for s: Stellwerk.Stellung in k.stellungen.values():
		if s.artname == name_:
			return s.g
	return null


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(40)
	l = m.laden
	a = m.automat
	k = m.level.netz
	ok("Laden, Kasse, Waage und Automatik sind da", l != null and l.kasse != null and l.waage != null and a != null and a.rechner != null)
	var tot := []
	for g: Netz.Geraet in k.geraete.values():
		if not g.laeuft and g.grund != "ausgeschaltet":
			tot.push_back("%s: %s" % [g.titel, g.grund])
	ok("alles läuft %s" % [tot], tot.is_empty())
	var kw: Array = m.zentrale.strombilanz()
	print("  Ware %d Stück, Strom %d von %d kW, Fühler %d" % [l.ware.size(), kw[1], kw[0], a.fuehler.size()])
	ok("Ware liegt frei: nichts steckt ineinander", _frei())

	# Einkaufen
	await vor(l.kasse.node)
	await bild("h1_kasse")
	ok("Kasse lässt sich bedienen", not m.desk.is_empty() and m.desk.geraet == l.kasse)
	var w: Loot = null
	for x: Loot in l.ware:
		if w == null or l.preis(x.id) < l.preis(w.id) and x.kg < 40.0:
			w = x
	m.p.teleport(w.global_position + Vector3(0, -0.1, 0.8), Basis.IDENTITY)
	m.p.grab(w, w.size)
	await warte(10)
	ok("genommen steht es auf dem Zettel", l.zettel() == ([w] as Array[Loot]))
	m.hud.credits = 1
	l.bedienen(l.kasse)
	ok("zu wenig Geld: nichts passiert", w.has_meta("ware") and m.hud.credits == 1)
	m.hud.credits = 100
	await vor(l.kasse.node)
	await halte(w)
	await bild("h2_einkauf")
	l.bedienen(l.kasse)
	ok("bezahlt: %d Cr übrig, gehört dir" % m.hud.credits, m.hud.credits == 100 - l.preis_von(w) and not w.has_meta("ware"))
	m.p.drop()
	w.queue_free() # sonst treibt es auf die Waage
	# Zuruecklegen
	var z: Loot = l.ware[0]
	var platz: Vector3 = z.position
	m.p.teleport(platz + Vector3(0, 0, 1.0), Basis.IDENTITY)
	m.p.grab(z, z.size)
	await warte(5)
	m.p.drop()
	z.global_position = platz + Vector3(0.1, 0.1, 0)
	z.linear_velocity = Vector3.ZERO
	m.p.teleport(m.level.start, Basis.IDENTITY)
	await warte(40)
	ok("zurückgelegt: Zettel leer, Ware wieder am Platz", l.zettel().is_empty() and z.freeze and z.position.distance_to(platz) < 0.05)

	# Verkaufen
	var teil := Loot.make("r_kleinmotor", "Kleinmotor", 0.3, 28)
	teil.position = l.waage.node.global_position
	m.level.add_child(teil)
	await warte(15)
	ok("die Waage nimmt es und rüttelt", l.aufgelegt == teil and l._ruettelt > 0.0)
	await warte(110)
	ok("und nennt einen Preis mit Gründen: %s" % [l.angebot], l.angebot.get("preis", 0) > 0)
	await vor(l.kasse.node)
	await bild("h3_verkauf")
	var vorher: int = m.hud.credits
	var preis: int = l.angebot.preis
	l.bedienen(l.waage)
	await warte(30)
	ok("verkauft für %d Cr" % preis, m.hud.credits == vorher + preis and l.aufgelegt == null)
	var noch := Loot.make("r_kleinmotor", "Kleinmotor", 0.3, 28)
	noch.position = l.waage.node.global_position
	m.level.add_child(noch)
	await warte(130)
	ok("der zweite bringt weniger (%d Cr)" % l.angebot.preis, l.angebot.preis <= preis)
	m.p.teleport(l.waage.node.global_position + Vector3(0, 0, 1.2), Basis.IDENTITY)
	m.p.grab(noch, noch.size)
	await warte(5)
	ok("wieder herausgenommen: kein Geschäft", l.aufgelegt == null and is_instance_valid(noch) and not noch.freeze)
	m.p.drop()
	noch.queue_free()

	# Anschreiben
	var x: Loot = l.ware[1]
	m.p.teleport(m.level.ship_box.end + Vector3(8, 0, 8), Basis.IDENTITY)
	await halte(x)
	await warte(110)
	ok("ohne Zahlen hinaus: %d Cr stehen im Buch" % l.schulden, l.schulden == l.preis_von(x) and not x.has_meta("ware"))
	m.p.drop()
	l.bedienen(l.kasse)
	ok("an der Kasse getilgt", l.schulden == 0 or m.hud.credits == 0)

	# Fuehler
	m.p.teleport(m.level.start, Basis.IDENTITY)
	await warte(140)
	var bew: Netz.Geraet = art("fuehler_bewegung")
	m.p.teleport(m.level.start, Basis.IDENTITY, Vector3(0, 0, 1.2))
	await warte(12)
	ok("Bewegungsfühler meldet", a.stand[bew].meldet)
	var leck: Netz.Geraet = art("fuehler_leck")
	var warn: Netz.Geraet = art("warnleuchte")
	ok("Leckfühler ist still, Warnleuchte aus", not a.stand[leck].meldet and k.wert(warn, "Licht") == 0)
	var s: Netz.Strang = null
	for q in k.straenge:
		if q.medium == "sprit" and q.a.begins_with("tank_1"):
			s = q
	s.bruch.push_back(0)
	k.rechnen()
	await warte(40)
	ok("Leck im Maschinenraum: Fühler meldet, Regel schaltet die Warnleuchte ein", a.stand[leck].meldet and k.wert(warn, "Licht") == 1)
	await vor(a.rechner.node, 1.5, 0.3)
	await bild("h4_regeln_davor")
	a.auf(a.rechner)
	await warte(60)
	await bild("h5_regeln")
	ok("der Automatikrechner öffnet", a.offen)
	a.zeile = 4
	a.drehen(1)
	ok("neue Regel, noch ausgeschaltet", a.regeln[4].size() > 0 and not a.regeln[4].an)
	a.feld = 0
	a.taste(KEY_D)
	a.umschalten()
	ok("eingeschaltet", a.regeln[4].an)
	a.taste(KEY_X)
	ok("gelöscht", a.regeln[4].is_empty())
	a.zeile = a.REGELN
	a.taste(KEY_SPACE)
	a.text = ""
	for c in "Hallo":
		a._tippen(c)
	a.taste(KEY_ENTER)
	ok("Laufschrift getippt: %s" % a.text, a.text == "HALLO" and not a.tippt)
	a.zu()
	s.bruch.clear()
	k.rechnen()
	for t in Feuer.bei(m.level).tropfen.duplicate():
		t.p = Vector3(0, 200, 0)
	await warte(400)
	ok("Leck geflickt: Warnleuchte geht wieder aus", k.wert(warn, "Licht") == 0)
	# Kabel des Fuehlers durch: Die Regel schweigt
	var f: Netz.Strang = null
	for q in k.straenge:
		if q.medium == "daten" and (q.a.begins_with(leck.name + ".") or q.b.begins_with(leck.name + ".")):
			f = q
	f.bruch.push_back(0)
	k.rechnen()
	await warte(12)
	ok("Kabel durch: Fühler schweigt", a.trifft(leck.name, 0) == null)
	f.bruch.clear()
	k.rechnen()
	# Anzeigen
	for q: Dictionary in a._anzeigen:
		if q.art == "grossanzeige":
			for p in 5:
				k.stellen(q.g, "Programm", p)
				var n: Node3D = q.g.node
				var c := Camera3D.new()
				c.fov = 60
				root.add_child(c)
				c.look_at_from_position(n.global_position - n.global_basis.z * 1.35, n.global_position)
				m.p.teleport(n.global_position - n.global_basis.z * 4.0, Basis.IDENTITY)
				m.hud.visible = false
				c.make_current()
				await warte(20)
				await bild("h6_schirm_%d" % p)
				c.free()
				m.cam.make_current()
				m.hud.visible = true
		else:
			k.stellen(q.g, "Text", 2)
			await vor(q.g.node, 2.2, 0.0)
			await bild("h7_laufschrift")
	var t1 := Time.get_ticks_msec()
	for q in 60:
		await process_frame
	print("  Bildrate %d" % roundi(60000.0 / (Time.get_ticks_msec() - t1)))
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)


## Ueberschneiden sich ausgestellte Waren?
func _frei() -> bool:
	var gut := true
	for i in l.ware.size():
		var x: Loot = l.ware[i]
		var b := _knapp(x)
		for j in range(i + 1, l.ware.size()):
			var y: Loot = l.ware[j]
			if b.intersects(_knapp(y)):
				print("    %s steckt in %s bei %s" % [x.title, y.title, x.position])
				gut = false
	return gut


## Huelle des Teils, je Achse um hoechstens 12 mm, bei duennen Teilen um ein Fuenftel verkleinert.
func _knapp(x: Loot) -> AABB:
	var b: AABB = x.transform * x.mesh_i.mesh.get_aabb()
	var r := (b.size * 0.2).min(Vector3.ONE * 0.012)
	return AABB(b.position + r, b.size - r * 2.0)

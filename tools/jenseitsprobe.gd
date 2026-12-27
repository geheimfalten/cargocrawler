extends SceneTree
## Schiffe von jenseits: Rechner bedienen, Zuleitung flicken, Muster, Start. Mit Fenster und bilder=ORDNER ein Bogen der Rechner.
##   godot [--headless] --path . -s tools/jenseitsprobe.gd -- ort=tanker_jenseits speicher=user://probe_j.res [bilder=ORDNER]
var fehler := 0
var m: Node


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func warte(n: int) -> void:
	for f in n: await physics_frame


func _los() -> void:
	root.size = Vector2i(960, 720)
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(30)
	var l: Werft = m.level
	var j: Jenseits = l.jenseits
	var ordner := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="): ordner = a.trim_prefix("bilder=")
	print("== %s, Aufbau %d ms, %d feste Teile" % [m.ort, l.build_ms, l.cutter.fixed.size()])
	# Spieler frei am Start?
	var kugel := PhysicsShapeQueryParameters3D.new()
	kugel.shape = SphereShape3D.new()
	kugel.shape.radius = 0.35
	kugel.transform.origin = l.start
	kugel.collision_mask = 1
	ok("Startplatz frei", l.get_world_3d().direct_space_state.intersect_shape(kugel).is_empty())
	for raum: String in j.d.get("kabelschaden", []):
		var v: Netz.Geraet = l.netz.geraete.get("v_" + raum)
		ok("%s ohne Strom (%s)" % [raum, v.grund], v and not v.laeuft)
	for runde in 6:
		for s in l.netz.straenge:
			for k: int in s.bruch.duplicate():
				l.netz.flicken([s, k, Vector3.ZERO])
		await warte(12)
	for raum: String in j.d.get("kabelschaden", []):
		ok("%s nach dem Flicken versorgt" % raum, l.netz.geraete["v_" + raum].laeuft)
	var bilder: Array[Image] = []
	var k := Camera3D.new()
	k.fov = 50
	k.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(k)
	for r: Dictionary in j._rechner:
		var n: Node3D = r.n
		var vorn := -n.global_basis.z
		var mitte := n.global_transform * j._mitte(n)
		if r.has("schirm"): mitte = (r.schirm as Node3D).global_position - Vector3(0, 0.12, 0)
		m.p.teleport(mitte + vorn * 1.15, Basis.looking_at(-vorn, Vector3.UP), Vector3.ZERO)
		m.p.brake = true
		m.cam.rot = Basis.looking_at(-vorn, Vector3.UP)
		await warte(3)
		m._find_desk(mitte + vorn * 1.6, -vorn)
		ok("%s in %s: laeuft, im Blick, %s" % [r.g.titel, r.d.r, r.d.wirkung], r.g.laeuft and not m.desk.is_empty() and m.desk.geraet == r.g)
		l.netz.zeilen(r.g)
		(l.netz as Stellwerk).hinweis(r.g)
		if ordner != "":
			m.view.visible = false
			m.hud.visible = false
			for f in 330:
				m.p.teleport(mitte + vorn * 1.7, Basis.IDENTITY, Vector3.ZERO)
				k.look_at_from_position(mitte + vorn * 1.05 + n.global_basis.x * 0.22 + Vector3(0, 0.08, 0), mitte, Vector3.UP)
				k.make_current()
				await physics_frame
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			im.resize(960, 720)
			bilder.push_back(im)
		else:
			await warte(300)
		ok("Schirm zeigt Text", r.has("schirm") and (r.schirm as Label3D).text.length() > 20)
		var an0 := l.netz.geraete.values().map(func(g: Netz.Geraet) -> bool: return g.an)
		var f0 := Forces.all.size()
		var v0: Vector3 = m.p.vel
		var t: String = l.netz.bedienen(r.g)
		print("      B: " + t)
		await warte(2)
		match r.d.wirkung:
			"licht": ok("schaltet anderes Licht", an0 != l.netz.geraete.values().map(func(g: Netz.Geraet) -> bool: return g.an))
			"schwere": ok("falsche Schwerkraft", Forces.all.size() > f0)
			"stoss": ok("Luftstoss %.1f m/s" % (m.p.vel - v0).length(), (m.p.vel - v0).length() > 0.8)
			"kurzschluss": ok("alles dunkel", j._dunkel > 0.0)
			"waage": ok("wiegt", t.contains("kg"))
		for x in 4: l.netz.bedienen(r.g)
		if r.d.wirkung == "licht": # 5 Mal geschaltet: wieder an machen
			for g: Netz.Geraet in l.netz.geraete.values(): g.an = true
			l.netz.rechnen()
		await warte(130)
	if bilder.size():
		var b := Image.create(960 * bilder.size(), 720, false, Image.FORMAT_RGB8)
		for i in bilder.size(): b.blit_rect(bilder[i], Rect2i(0, 0, 960, 720), Vector2i(960 * i, 0))
		b.save_jpg("%s/rechner_%s.jpg" % [ordner, m.ort], 0.88)
	print("== %s: %d Fehler" % [m.ort, fehler])
	quit()

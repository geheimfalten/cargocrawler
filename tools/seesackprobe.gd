extends SceneTree
## Seesaecke: Umwerfen, Fuellen, Gewicht, Nachschwingen, Mitnehmen. Mit bilder=DATEI.png dazu leer, halb und voll nebeneinander.
##   godot [--headless] --fixed-fps 60 --path . -s tools/seesackprobe.gd -- [jung|schneckenkatze] speicher=user://probe.res [bilder=DATEI.png]
var fehler := 0
var m: Node
var see: Node
var k: Camera3D
var li: OmniLight3D


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func warte(n: int) -> void:
	for f in n: await physics_frame


func _initialize() -> void:
	_los()


func ding(kg: float) -> Loot:
	var l := Loot.make("j_datapad", "Probestück", kg, 10)
	l.position = m.p.chest.global_transform * Vector3(-0.1, -0.1, -0.7)
	m.level.add_child(l)
	return l


## Aus dem Stand t Ticks Vollgas, dann loslassen und X: Tempo, Bremsweg, groesster Abstand des Sacks von seinem Platz
func lauf(s: Seesack) -> String:
	m.p.teleport(Vector3(-40, 45, 60), Basis.IDENTITY, Vector3.ZERO)
	await warte(60)
	m.p.move = Vector3(0, 0, -1)
	m.p.sprint = true
	var weit := 0.0
	var nach := 0.0
	for f in 90:
		await physics_frame
		weit = maxf(weit, s.platz().origin.distance_to(s.l.global_position))
	var v: float = m.p.vel.length()
	m.p.move = Vector3.ZERO
	m.p.sprint = false
	m.p.brake = true
	var von: Vector3 = m.p.com
	var steht := 0
	for f in 240:
		await physics_frame
		nach = maxf(nach, s.platz().origin.distance_to(s.l.global_position))
		if steht == 0 and m.p.vel.length() < 0.3: steht = f
	m.p.brake = false
	return "nach 1,5 s %.1f m/s, Bremsweg %.2f m in %.1f s, Sack hinkt %.2f m, beim Bremsen %.2f m" % [v, von.distance_to(m.p.com), steht / 60.0, weit, nach]


func _los() -> void:
	root.size = Vector2i(1280, 720)
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(20)
	see = m.rucksack.seesaecke
	var ziel := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="): ziel = a.trim_prefix("bilder=")
	if ziel != "" and DisplayServer.get_name() != "headless":
		await _bilder(ziel)
		quit()
		return
	m.p.teleport(Vector3(0.0, 0.5, 5.6), Basis.IDENTITY, Vector3.ZERO)
	await warte(5)
	var a: Seesack = see.hinstellen("segeltuch", m.p.chest.global_transform * Vector3(-0.6, 0, -0.6))
	var b: Seesack = see.hinstellen("bergung", m.p.chest.global_transform * Vector3(0.6, 0, -0.6))
	await warte(10)
	ok("umgeworfen", see.umwerfen(a) and a.seite != 0.0)
	await warte(60)
	print("  leer: ", await lauf(a))
	for kg: float in [4.0, 10.0, 20.0]:
		ok("eingesteckt, %.0f kg" % kg, see.einstecken(ding(kg)))
		await warte(40)
		print("  %.1f kg: %s" % [a.l.mass, await lauf(a)])
	ok("Gewicht am Ruecken stimmt", absf(m.p.ruecken_kg - a.l.mass) < 0.01)
	ok("zweiter umgeworfen, andere Seite", see.umwerfen(b) and b.seite == -a.seite)
	await warte(60)
	var hoch: float = m.p.stats.max_hit
	ok("nichts ist abgerutscht", see.getragen().size() == 2)
	ok("Figur dreht sich nicht von selbst (%.2f rad/s)" % m.p.chest.angular_velocity.length(), m.p.chest.angular_velocity.length() < 0.5)
	var l: Loot = see.herausholen(a)
	ok("zuletzt hinein, zuerst heraus", l != null and l.kg == 20.0 and m.p.held == l)
	ok("wieder hinein", see.einstecken(l))
	await warte(40)
	m.rucksack.packen()
	var g: Dictionary = m.rucksack.gepaeck
	ok("zwei Saecke und drei Teile im Gepaeck", (g.get("seesaecke", []) as Array).size() == 2 and g.seesaecke[0].inhalt.size() + g.seesaecke[1].inhalt.size() == 3)
	see.auspacken(bytes_to_var(var_to_bytes(g)))
	await warte(5)
	ok("ausgepackt: vier Saecke da, neue wiegen gleich", see.alle.size() == 4 and absf(see.alle[2].l.mass + see.alle[3].l.mass - a.l.mass - b.l.mass) < 0.01)
	m.rucksack.gepaeck = {}
	see.abwerfen(false)
	await warte(60)
	ok("abgeworfen", see.getragen().size() == 1)
	var r: Seesack = see.getragen()[0]
	m.p.teleport(Vector3(0.0, 0.5, 5.6), Basis.IDENTITY, Vector3.ZERO)
	see.umwerfen(b if b.seite == 0.0 else a)
	see.abwerfen(false)
	await _enge()
	print("== Seesack %s: %d Fehler" % [m.p.bau.name, fehler])
	quit()


## Mit vollem Sack durch ein Rohr, das ihm ohne Sack bequem reicht
func _enge() -> void:
	for x in see.getragen(): x.ablegen()
	var weit: float = m.p.bau.durchmesser() + 0.34
	var o := Vector3(-40, 45, 60)
	for q: Vector3 in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0)]:
		var b := StaticBody3D.new()
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = Vector3(4 if q.x else 8.0, 4 if q.y else weit, 3)
		b.add_child(c)
		b.position = o + q * (weit * 0.5 + 2.0) + Vector3(0, 0, -3.5)
		m.add_child(b)
	m.p.teleport(o, Basis.IDENTITY, Vector3.ZERO)
	var s: Seesack = see.hinstellen("bergung", o)
	see.umwerfen(s)
	await warte(5)
	see.einstecken(ding(6.0))
	await warte(60)
	m.p.move = Vector3(0, 0, -1)
	var t := 0
	while t < 720 and m.p.com.z > o.z - 6.5:
		t += 1
		await physics_frame
	m.p.move = Vector3.ZERO
	await warte(60)
	ok("durch ein %.2f m weites Rohr in %.1f s" % [weit, t / 60.0], t < 720)
	print("  Sack noch umgeworfen: ", s.seite != 0.0)


func _bilder(ziel: String) -> void:
	m.hud.visible = false
	k = Camera3D.new()
	k.fov = 42
	k.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(k)
	li = OmniLight3D.new()
	li.light_energy = 0.7
	li.omni_range = 6.0
	root.add_child(li)
	for f in 30:
		m.p.teleport(Vector3(0.0, 0.5, 5.6), Basis(Vector3.UP, 0.4), Vector3.ZERO)
		await physics_frame
	m.p.brake = true
	var bild := Image.create(1920, 1440, false, Image.FORMAT_RGB8)
	var s: Seesack = see.hinstellen("segeltuch", m.p.chest.global_position)
	see.umwerfen(s)
	var t: Seesack
	for i in 3:
		if i == 1:
			for n in 5: see.einstecken(ding(1.2))
		elif i == 2:
			for n in 12: see.einstecken(ding(2.5))
			t = see.hinstellen("flicken", m.p.chest.global_position)
			see.umwerfen(t)
			for n in 6: see.einstecken(ding(2.0))
		await warte(150)
		print("Bild %d: Fuelle %.2f, %.1f kg" % [i, s.fuelle, s.l.mass])
		for j in 2:
			await _knips(bild, Vector3(1.55, 0.55, 0.5) if j == 0 else Vector3(0.7, 0.95, 1.35), Vector2i(i, j))
	bild.save_png(ziel)
	# die drei lose
	for x in see.getragen(): x.ablegen()
	var lose := Image.create(1920, 720, false, Image.FORMAT_RGB8)
	m.p.teleport(Vector3(-40, 45, 60), Basis.IDENTITY, Vector3.ZERO)
	for x in see.alle: x.l.global_position += Vector3(0, 60, 0)
	for i in 3:
		var u: Seesack = see.hinstellen(["segeltuch", "bergung", "flicken"][i], Vector3(0.0, 0.5, 5.6))
		u.fuelle = [0.15, 0.6, 1.0][i]
		u.l.freeze = true
		u.l.rotation = Vector3(0.3, 0.4, 1.1)
		await warte(60)
		for f in 3:
			k.global_position = u.l.global_position + Vector3(0.1, 0.45, 0.85)
			k.look_at(u.l.global_position)
			li.global_position = k.global_position + Vector3(-0.5, 0.6, 0)
			k.make_current()
			await process_frame
		await RenderingServer.frame_post_draw
		_rein(lose, Vector2i(i, 0))
		u.l.queue_free()
		await warte(3)
	lose.save_png(ziel.replace(".png", "_lose.png"))


func _rein(bild: Image, wo: Vector2i) -> void:
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.resize(1280, 720)
	bild.blit_rect(im, Rect2i(320, 0, 640, 720), Vector2i(wo.x * 640, wo.y * 720))


func _knips(bild: Image, von: Vector3, wo: Vector2i) -> void:
	var g: float = m.p.bau.gross
	for f in 4:
		var c: Transform3D = m.p.chest.get_global_transform_interpolated()
		k.look_at_from_position(c * (von * g), c * (Vector3(0, -0.02, 0.15) * g), c.basis.y)
		li.global_position = c * (von * g + Vector3(-0.6, 0.8, 0))
		k.make_current()
		await process_frame
	await RenderingServer.frame_post_draw
	_rein(bild, wo)

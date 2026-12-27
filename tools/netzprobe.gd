extends SceneTree
## Schleppnetz: auswerfen, zuziehen, schleppen, zerschneiden, einpacken.
##   godot [--headless] --fixed-fps 60 --path . -s tools/netzprobe.gd -- speicher=user://probe_n.res [bilder=DATEI.jpg]
var m: Node
var f: Fischernetz
var teile: Array[Loot] = []
var fehler := 0
var cam: Camera3D
var bild: Image
var nr := 0
var ziel := ""


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _s(sek: float, halten := false) -> void:
	for k in int(sek * 60.0):
		f.step(1.0 / 60.0, halten, Vector3.ZERO, Vector3.FORWARD)
		await physics_frame


func foto(von: Vector3, auf: Vector3) -> void:
	if ziel == "":
		return
	cam.look_at_from_position(von, auf)
	cam.make_current()
	for k in 2: await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.resize(960, 540)
	bild.blit_rect(im, Rect2i(0, 0, 960, 540), Vector2i(nr % 2 * 960, nr / 2 * 540))
	nr += 1


func laenge() -> float:
	var x := 0.0
	for k in f._lang.size():
		if f._lang[k] > 0.0 and f._fest[k] == 0:
			x = maxf(x, f.pts[f._paar[k * 2]].distance_to(f.pts[f._paar[k * 2 + 1]]) / (f._lang[k] * f.eng))
	return x


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="): ziel = a.trim_prefix("bilder=")
	root.size = Vector2i(1280, 720)
	bild = Image.create(1920, 1620, false, Image.FORMAT_RGB8)
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 60: await physics_frame
	cam = Camera3D.new()
	cam.fov = 60
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(cam)
	m.hud.visible = false
	var p: Player = m.p
	var o := Vector3(0, 0, 90)
	p.teleport(o, Basis.IDENTITY)
	for k in 10: await physics_frame
	m.tool.pick(CutTool.NETZ)
	f = m.tool.fang
	ok("Netz ist da", f != null)
	m.set_physics_process(false) # sonst laesst es die Taste gleich wieder los
	m.set_process(false)
	var w := RandomNumberGenerator.new()
	w.seed = 4
	for q: Array in [["f_tank_gross", 45.0], ["h_steinprobe", 0.6], ["ab_erz_eis", 6.0], ["batterie", 30.0], ["mk_eiskern", 9.0], ["h_dosen", 1.0], ["ut_ladungsrohr", 3.0], ["f_batterie", 40.0], ["ut_druckflasche", 12.0], ["g_feuerloescher", 8.0], ["ab_erz_eisen", 14.0]]:
		if not ResourceLoader.exists("res://assets/meshes/%s.res" % q[0]): continue
		var l := Loot.make(q[0], q[0], q[1], 10)
		l.is_module = true
		m.level.add_child(l)
		l.global_position = o + Vector3(w.randf_range(-1.1, 1.1), w.randf_range(-1.1, 1.1), -6.5 + w.randf_range(-0.8, 0.8))
		if l.size < 1.6: teile.push_back(l)
		else: l.queue_free()
	print("  Teile: ", teile.map(func(l: Loot) -> String: return "%s %.2f" % [l.id, l.size]))
	f.auswerfen(Vector3.FORWARD)
	await _s(0.35)
	await foto(o + Vector3(5, 2.5, 2.5), o + Vector3(0, 0, -3))
	await _s(0.75)
	print("  Netz bei z %.1f bis %.1f, Weite %.1f" % [f.pts[0].z - o.z, f.pts[f._k(8, 0)].z - o.z, f.pts[f._k(8, 0)].distance_to(f.pts[f._k(8, 8)])])
	ok("Netz ist ausgebreitet", f.pts[f._k(8, 0)].distance_to(f.pts[f._k(8, 8)]) > 4.5)
	await foto(o + Vector3(8, 4, 2.0), o + Vector3(0, 0, -6))
	await _s(2.0, true)
	for q: Callable in [f._beutel.bind(1.0 / 6000.0), f._umhuellen.bind(1.0 / 60.0), f._zeichnen]:
		var us := Time.get_ticks_usec()
		for k in 5: q.call()
		print("  %s %.2f ms" % [q.get_method(), (Time.get_ticks_usec() - us) / 5000.0])
	ok("%d von %d Teilen im Beutel" % [f.drin.size(), teile.size()], f.drin.size() >= teile.size() - 1)
	await foto(f._kern + Vector3(2.6, 1.3, 1.6), f._kern)
	await _s(5.0, true)
	var weit := p.com.distance_to(f.pts[f._k(8, 0)])
	print("  Marder %s, Kern %s r %.2f" % [p.vel, f._kern_v, f._kern_r])
	print("  Leine %.1f, Schlaufe in %.1f m, eng %.2f, Dehnung %.2f, drin %d" % [f.leine, weit, f.eng, laenge(), f.drin.size()])
	ok("Beutel herangeholt, nichts verloren", weit < 3.0 and f.drin.size() >= teile.size() - 1)
	await foto(p.com + Vector3(2.4, 1.2, 0.8), (p.com + f.pts[0]) * 0.5)
	# schleppen
	var n0 := f.drin.size()
	var vmax := 0.0
	p._impulse(Vector3(0, 0, 1) * 3.0 * p.bau.kg)
	for k in 5:
		await _s(1.0)
		for l in f.drin: vmax = maxf(vmax, l.linear_velocity.length())
	print("  nach 5 s Schleppen: Marder %s, Beute %s, drin %d, schnellstes Teil %.1f" % [p.chest.linear_velocity.snapped(Vector3.ONE * 0.1), f.drin[0].linear_velocity.snapped(Vector3.ONE * 0.1) if f.drin.size() else "", f.drin.size(), vmax])
	ok("Beute kommt mit und bremst ihn", f.drin.size() == n0 and vmax < 8.0 and f.drin.size() > 0 and f.drin[0].linear_velocity.z > 0.2)
	await foto(p.com + Vector3(2.9, 1.2, -1.0), (p.com + f.pts[0]) * 0.5)
	# zerschneiden
	var c := f.pts[f._k(4, 4)]
	var d := (c - p.com).normalized()
	for k in 30:
		c = f.pts[f._k(3 + k / 8, 4)]
		f.schneiden(p.com, c + (c - p.com).normalized() * 3.0, {}, 1.0 / 60.0)
		await _s(1.0 / 60.0)
	ok("Schneider reisst %d Maschen" % f.loch.count(1), f.loch.count(1) > 1)
	await _s(1.0)
	await foto(p.com + Vector3(2.9, 1.2, -0.5), (p.com + f.pts[0]) * 0.5)
	f.loesen()
	ok("offen, alles frei", f.drin.is_empty() and f.zug == 0.0)
	await _s(0.5)
	f.loesen()
	await _s(1.0)
	ok("eingepackt", not f.draussen and not f.visible)
	var l0 := f.loch.count(1)
	await _s(7.0)
	ok("er flickt es: %d statt %d Maschen offen" % [f.loch.count(1), l0], f.loch.count(1) < l0)
	print("== Netz: %d Fehler" % fehler)
	if ziel != "": bild.save_jpg(ziel, 0.9)
	quit()

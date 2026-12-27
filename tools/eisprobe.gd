extends SceneTree
## Eisregen am Eismond: Trifft er, schubst er nur wenig, schuetzt ein Schiff, reisst nichts ab?
##   godot [--headless] --fixed-fps 60 --path . -s tools/eisprobe.gd -- [jung|schneckenkatze] speicher=user://probe_e.res [bilder=DATEI.jpg]
const Feld := preload("res://orbit/feld.gd")
var m: Node
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


## Ein Schauer. draussen: die Figur haelt sich auf dem Dach des Schiffs fest
func schauer(r: Node3D, draussen: bool, bild := Callable()) -> Dictionary:
	var e: Node3D = m.level.eisregen
	var at := Vector3(0, r.halb.y + 0.45, 0) if draussen else Vector3(0, 0, 0)
	if draussen: # auf der Seite, von der es kommt
		at = Vector3.ZERO
	m.p.teleport(r.global_transform * at, r.global_basis, r.tempo(r.global_transform * at))
	m.p.brake = true
	e.beginnen()
	if draussen:
		var hin: Vector3 = (r.global_basis.inverse() * e.aus)
		var ax := hin.abs().max_axis_index()
		at = Vector3.ZERO
		at[ax] = signf(hin[ax]) * (r.halb[ax] + 0.55)
		var hoch := Vector3.ZERO
		hoch[ax] = signf(hin[ax])
		var b := Basis.looking_at(Vector3.FORWARD if ax != 2 else Vector3.RIGHT, hoch)
		m.p.teleport(r.global_transform * at, r.global_basis * b, r.tempo(r.global_transform * at))
		m.cam.rot = r.global_basis * b
		m.p.view = m.cam.rot
	e.treffer = {"figur": 0, "schiff": 0, "loses": 0}
	m.p.stats.hard_hits = 0
	var vmax := 0.0
	var am_schiff := 0
	var ticks := 0
	var los := Time.get_ticks_usec()
	while e.phase != "pause" or e.fliegt.size():
		await physics_frame
		ticks += 1
		vmax = maxf(vmax, m.p.vel.length())
		am_schiff += int(m.p.planted() > 0)
		if bild.is_valid(): await bild.call(ticks)
		if ticks > 60 * 40: break
	return {"t": e.treffer.duplicate(), "vmax": vmax, "halt": 100 * am_schiff / ticks, "weit": m.p.com.distance_to(r.global_position), "hart": m.p.stats.hard_hits, "ms": (Time.get_ticks_usec() - los) / 1000.0 / ticks}


func _los() -> void:
	Feld.ort = 1
	root.size = Vector2i(1280, 720)
	m = load("res://orbit/orbit.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for f in 60: await physics_frame
	var e: Node3D = m.level.eisregen
	e.rng.seed = 5
	e.immer = true
	e.uhr = 9999.0
	var r: Node3D = m.level.koerper.filter(func(x: Node3D) -> bool: return x.art == "kahn")[0]
	var teile0: int = r.teile.size()
	var ziel := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="): ziel = a.trim_prefix("bilder=")
	if ziel != "":
		await _bilder(r, ziel)
		quit()
		return
	var ms0 := Time.get_ticks_usec()
	for f in 300: await physics_frame
	print("  ohne Regen %.2f ms je Tick" % ((Time.get_ticks_usec() - ms0) / 300000.0))
	var s := 0
	for k in 3:
		var d := await schauer(r, true)
		print("  draussen: %s" % d)
		s += d.t.figur
		ok("bleibt beim Schiff, kein harter Stoss", d.hart == 0 and d.weit < 12.0)
	ok("Figur getroffen: %d in drei Schauern" % s, s > 2)
	var d := await schauer(r, false)
	print("  im Schiff: %s" % d)
	ok("im Schiff kaum getroffen", d.t.figur <= 2 and d.t.schiff > 3)
	ok("kein Teil abgerissen", r.teile.size() == teile0)
	for f in 60 * 18: await physics_frame
	ok("alles wieder weg", e.fliegt.is_empty() and e._stuecke.is_empty())
	e.uhr = 0.01
	for f in 60 * 8: await physics_frame
	ok("naechster Schauer kommt von selbst", e.phase == "regen")
	Feld.ort = 2
	for f in 60 * 12: await physics_frame
	ok("an anderen Orten keiner", e.phase == "pause" and e.fliegt.is_empty())
	print("== Eisregen %s: %d Fehler" % [m.p.bau.name, fehler])
	quit()


func _bilder(r: Node3D, ziel: String) -> void:
	var e: Node3D = m.level.eisregen
	m.hud.visible = false
	var o := Image.create(1920, 1080, false, Image.FORMAT_RGB8)
	var k := Camera3D.new()
	k.fov = 62
	k.far = 4000.0
	k.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(k)
	var n := [0]
	var letzte := [0]
	await schauer(r, true, func(t: int) -> void:
		var x: Transform3D = r.global_transform
		var hoch: Vector3 = m.p.chest.global_basis.y
		var vorn: Vector3 = -m.p.chest.global_basis.z
		var seite := vorn.cross(hoch)
		var c: Vector3 = m.p.com
		k.look_at_from_position(c + hoch * 1.7 + seite * (3.0 if n[0] % 2 else -2.2) - vorn * 2.2, c + hoch * (0.8 if n[0] % 2 else 0.2) + vorn * 1.2, hoch)
		k.make_current()
		if n[0] < 4 and t > 330 and e.treffer.figur + e.treffer.schiff > letzte[0] + 2 and t % 9 == 0:
			letzte[0] = e.treffer.figur + e.treffer.schiff
			for f in 3: await process_frame
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			im.resize(960, 540)
			o.blit_rect(im, Rect2i(0, 0, 960, 540), Vector2i(n[0] % 2 * 960, n[0] / 2 * 540))
			n[0] += 1)
	o.save_jpg(ziel, 0.9)
	print("Bilder: ", n[0])

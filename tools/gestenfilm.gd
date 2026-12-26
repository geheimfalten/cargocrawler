extends SceneTree
## Einstecken als Bildfolge aus zwei Blicken: godot --path . -s tools/gestenfilm.gd -- [jung|schneckenkatze] ziel=DATEI.png [kg=0.4] [teil=j_datapad] [fahrt] [raus]
## Prueft dabei je Bild, ob die Pfote am Teil bleibt, wie schnell sie sich bewegt und ob der Arm reicht.
const N := 12
var m: Node
var k: Camera3D


func _initialize() -> void:
	_los()


func arg(n: String, sonst: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(n + "="):
			return a.trim_prefix(n + "=")
	return sonst


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func _blick(von: Vector3, nach: Vector3) -> Image:
	var g: float = m.p.bau.gross
	var c: Transform3D = m.p.chest.get_global_transform_interpolated()
	k.look_at_from_position(c * (von * g), c * (nach * g), c.basis.y)
	k.make_current()
	await RenderingServer.frame_post_draw
	var i := root.get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	i.resize(480, 270, Image.INTERPOLATE_LANCZOS)
	return i.get_region(Rect2i(75, 0, 330, 270))


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(20)
	var r: Node = m.rucksack
	k = Camera3D.new()
	k.fov = 40
	k.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(k)
	m.hud.visible = false
	for f in 30:
		m.p.teleport(Vector3(0.0, 0.5, 5.6), Basis(Vector3.UP, 0.4), Vector3.ZERO)
		await physics_frame
	for l in Loot.all:
		if l.id == "h_turnbeutel":
			r.aufsetzen(l)
			break
	await warte(30)
	var teil := arg("teil", "j_datapad")
	var l := Loot.make(teil, teil, float(arg("kg", "0.4")), 10)
	l.position = m.p.chest.global_transform * Vector3(-0.1, -0.1, -0.5)
	m.level.add_child(l)
	m.p.grab(l, l.size)
	await warte(50)
	r._bild.visible = false
	Engine.time_scale = 0.05
	r.taste(KEY_T)
	if OS.get_cmdline_user_args().has("raus"):
		await warte(6)
		r.sack._abbrechen()
		await warte(4)
		r.herausnehmen(0)
	var blatt := Image.create(330 * 6, 270 * 4, false, Image.FORMAT_RGB8)
	for i in N:
		var ziel := (i + 0.5) / N
		while r.sack._t < ziel and r.sack.laeuft():
			await process_frame
		var a: Image = await _blick(Vector3(-1.35, 0.55, -1.0), Vector3(0, 0.03, 0.0))
		var b: Image = await _blick(Vector3(0.0, 1.5, -0.75), Vector3(0, 0.05, 0.0))
		blatt.blit_rect(a, Rect2i(0, 0, 330, 270), Vector2i(i % 6 * 330, i / 6 * 540))
		blatt.blit_rect(b, Rect2i(0, 0, 330, 270), Vector2i(i % 6 * 330, i / 6 * 540 + 270))
		var w: Vector3 = (m.view._seg[0][2] as Node3D).global_position
		var li: Player.Limb = m.p.limbs[0]
		print("%2d t %.2f  Pfote %s  Arm %.2f  Teil-Pfote %s" % [i, r.sack._t, (m.p.chest.get_global_transform_interpolated().affine_inverse() * w).snapped(Vector3.ONE * 0.01), w.distance_to(li.shoulder()) / (li.l1 + li.l2), "%.3f" % w.distance_to(l.global_position) if l.is_inside_tree() else "-"])
	blatt.save_png(arg("ziel", ".tmp/geste.png"))
	Engine.time_scale = 1.0
	quit()

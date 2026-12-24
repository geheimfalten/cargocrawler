extends SceneTree
## Greifarm mit echten Tasten: Pult ansehen, B, W und Leertaste, Maustaste, B. Bilder nach shots/.
func key(k: Key, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)

func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 5: await physics_frame
	var s: Ship = m.level.ships[0]
	s.stay = true
	s.speed = 0.0
	for k in 3: await physics_frame
	var at := s.xf * Vector3(0.1, 0.35, -5.2)
	var pult: Vector3 = s.stations[1].node.global_position + s.xf.basis.y * 0.3
	var b := Basis.looking_at((pult - at).normalized(), s.xf.basis.y)
	m.p.teleport(at, b)
	m.cam.rot = b
	m.cam._pivot = at
	m.bot = false
	m.hud.help = false
	m.hud.msg_t = 0.0
	for k in 40: await physics_frame
	print("Pult im Blick: ", m.desk.get("art", "nichts"))
	if DisplayServer.get_name() != "headless": root.get_texture().get_image().save_png("shots/pult.png")
	key(KEY_B, true); key(KEY_B, false)
	for k in 5: await physics_frame
	print("Arm uebernommen: ", m.rig != null)
	if m.rig == null:
		quit()
		return
	m.cam.rot = Basis.looking_at((s.xf.basis * Vector3(0.6, -0.35, -1)).normalized(), s.xf.basis.y)
	var c0: Vector3 = m.rig.claw.global_position
	var p0: Vector3 = m.p.com
	key(KEY_W, true); key(KEY_SPACE, true)
	for k in 60: await physics_frame
	key(KEY_W, false); key(KEY_SPACE, false)
	for k in 40: await physics_frame
	print("Klaue bewegt um %.2f m, Marder um %.2f m" % [m.rig.claw.global_position.distance_to(c0), m.p.com.distance_to(p0)])
	if DisplayServer.get_name() != "headless": root.get_texture().get_image().save_png("shots/armsicht.png")
	m.rig.grip()
	print("Meldung: ", m.rig.note)
	key(KEY_B, true); key(KEY_B, false)
	for k in 30: await physics_frame
	print("wieder beim Marder: ", m.rig == null and m.cam.focus == null, ", Kameraabstand %.1f m" % m.cam.global_position.distance_to(m.p.com))
	quit()

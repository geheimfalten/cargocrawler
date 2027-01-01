extends SceneTree
## Brennstrahl zieht eine Kurve ueber die Wand, von der Seite gesehen -> .tmp/bild/brenn_N.jpg. Mit dunkel ohne Raumlicht
##   godot --path . --position -4000,0 --resolution 1280x720 -s tools/brennbild.gd -- speicher=user://probe_brenn.res [dunkel]
const Main := preload("res://main.gd")
var m: Node


func bild(name_: String) -> void:
	await RenderingServer.frame_post_draw
	var g := root.get_texture().get_image()
	g.convert(Image.FORMAT_RGB8)
	g.save_jpg("res://.tmp/bild/brenn_%s.jpg" % name_, 0.92)


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await create_timer(2.5).timeout
	m.hud.visible = false
	if OS.get_cmdline_user_args().has("dunkel"):
		m.env.ambient_light_energy = 0.05
		for l in root.find_children("*", "Light3D", true, false):
			(l as Light3D).light_cull_mask = 0
	var ab: Vector3 = m.cam.global_position
	var w := root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ab, ab + Vector3(0.9, 0.05, -0.5).normalized() * 30.0, Player.LAYER_WORLD))
	var n: Vector3 = w.normal
	var quer := n.cross(Vector3.UP).normalized()
	var mitte: Vector3 = w.position + n * 1.5
	var duese := Node3D.new()
	m.level.add_child(duese)
	duese.global_transform = Transform3D(MeshKit.basis_y((-n + quer * 0.25).normalized()), mitte)
	var kam := Camera3D.new()
	kam.fov = 62.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	kam.compositor = m.cam.compositor
	root.add_child(kam)
	kam.global_position = w.position + n * 2.3 + quer * 2.6 + Vector3.UP * 0.35
	kam.look_at(w.position + n * 0.6)
	kam.make_current()
	var s := Brennstrahl.an(m.level, duese, Transform3D.IDENTITY, 2.6, 0.06)
	var von := Time.get_ticks_msec()
	var t := 0.0
	var gemacht := 0
	while t < 4.5:
		await physics_frame
		t = (Time.get_ticks_msec() - von) / 1000.0
		duese.global_position = mitte + quer * (-0.9 + t * 0.32) + Vector3.UP * 0.45 * sin(t * 1.5)
		if gemacht == 0 and t > 1.0 or gemacht == 1 and t > 4.0:
			gemacht += 1
			await bild("%d_schnitt" % gemacht)
	print("trifft: ", s.treffer.size() > 0, " Punkte ", s._punkte.size())
	for i in 9:
		kam.rotate_y(-0.035)
		await process_frame
	await bild("3_schwenk")
	s.aus()
	await create_timer(1.2).timeout
	kam.look_at(w.position + n * 0.3)
	await bild("4_aus")
	await create_timer(7.5).timeout
	print("aufgeraeumt: ", not is_instance_valid(s))
	quit()

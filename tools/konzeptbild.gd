extends SceneTree
## Bildtafel fuer Konzeptskizzen, ungebacken: je Entwurf von vorn, von hinten und aufgeschnitten -> .tmp/bild/ID.jpg
##   godot --path . --position -4000,0 --resolution 960x540 -s tools/konzeptbild.gd -- kz_boote [id ...]


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	root.msaa_3d = Viewport.MSAA_4X
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp/bild"))
	var welt := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("39434b")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("b9c8d6")
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	welt.environment = e
	root.add_child(welt)
	for q: Array in [[Vector3(-38, 160, 0), 1.7, Color("fff0dc"), true], [Vector3(-25, -60, 0), 1.1, Color("9fc2e6"), false]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = q[0]
		l.light_energy = q[1]
		l.light_color = q[2]
		l.shadow_enabled = q[3]
		l.directional_shadow_max_distance = 90.0
		root.add_child(l)
	var kam := Camera3D.new()
	kam.fov = 30.0
	root.add_child(kam)
	kam.make_current()
	await process_frame
	var arg := OS.get_cmdline_user_args()
	var s: GDScript = load("res://models/%s.gd" % arg[0])
	var texte: Dictionary = s.texte()
	for id: String in s.ids():
		if arg.size() > 1 and not arg.has(id):
			continue
		var bogen: Image
		var nr := 0
		for q: Array in [[Vector3(0.85, 0.42, -1), false], [Vector3(0.85, 0.3, 0.9), false], [Vector3(-1, 0.55, -0.35), true]]:
			var mi := MeshInstance3D.new()
			mi.mesh = s.build(id, q[1]).commit()
			mi.material_override = Look.variant(0.6, 0.25, 0.2)
			root.add_child(mi)
			var b := mi.mesh.get_aabb()
			var d: Vector3 = (q[0] as Vector3).normalized()
			kam.position = b.get_center() + d * b.size.length() * 1.5
			kam.look_at(b.get_center())
			for k in 6:
				await process_frame
			var g := root.get_texture().get_image()
			g.convert(Image.FORMAT_RGB8)
			if bogen == null:
				bogen = Image.create(g.get_width() * 3, g.get_height(), false, Image.FORMAT_RGB8)
			bogen.blit_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(g.get_width() * nr, 0))
			nr += 1
			if nr == 1:
				print("%s Kasten %s | %s" % [id, b.size.snappedf(0.1), texte.get(id, [])])
			mi.queue_free()
			await process_frame
		bogen.save_jpg("res://.tmp/bild/%s.jpg" % id, 0.9)
	quit()

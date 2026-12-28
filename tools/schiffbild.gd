extends SceneTree
## Ein Schiff von allen Seiten und jeder Raum von innen, je Schiff ein Bogen: .tmp/bild/NAME.jpg
##   godot --path . --position -4000,0 --resolution 960x540 -s tools/schiffbild.gd -- NAME ...     (ohne speicher=)
const Main := preload("res://main.gd")
var kam: Camera3D


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp/bild"))
	kam = Camera3D.new()
	kam.near = 0.05
	kam.far = 5000.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	for o in OS.get_cmdline_user_args():
		await _schiff(o)
	quit()


func _schiff(o: String) -> void:
	Main.ort = o
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	for k in 30:
		await physics_frame
	m.view.visible = false
	var L: Level = m.level
	var b := AABB(L.start, Vector3.ZERO)
	for n in L.get_children(): # Fels und Truemmer haben "draussen" oder keine Raumzuordnung
		if n is StaticBody3D and n.has_meta("raum"):
			for c in n.get_children():
				if c is MeshInstance3D and c.mesh:
					b = b.merge((c as MeshInstance3D).global_transform * c.mesh.get_aabb())
	print(o, " Kasten ", b.size.snapped(Vector3.ONE * 0.1), " Teile ", L.get_child_count())
	for x in L.find_children("*", "Node3D", true, false):
		if x is StaticBody3D and not x.has_meta("raum") and x.has_meta("draussen") and not b.has_point(x.global_position):
			x.visible = false
	var bilder: Array[Image] = []
	kam.fov = 45
	for r: Vector3 in [Vector3(0.8, 0.4, -0.7), Vector3(0.8, 0.35, 0.8), Vector3(-0.8, -0.45, -0.6), Vector3(1, 0.05, 0.0), Vector3(0.05, 1, 0.02), Vector3(-0.7, 0.4, 0.5)]:
		kam.global_position = b.get_center() + r.normalized() * b.size.length() * 0.85
		kam.look_at(b.get_center())
		bilder.push_back(await _bild(m))
	kam.fov = 85
	for q: Array in L.plan.d.raeume:
		var a: AABB = L.rooms[q[0]]
		for s: float in [1.0, -1.0]:
			kam.global_position = a.get_center() + a.size * Vector3(0.36 * s, 0.25, 0.4 * s)
			kam.look_at(a.get_center() - Vector3(0, a.size.y * 0.12, 0))
			bilder.push_back(await _bild(m))
	var g := bilder[0].get_size()
	var bogen := Image.create(g.x * 3, g.y * ceili(bilder.size() / 3.0), false, Image.FORMAT_RGB8)
	for k in bilder.size():
		bogen.blit_rect(bilder[k], Rect2i(Vector2i.ZERO, g), Vector2i(k % 3 * g.x, k / 3 * g.y))
	bogen.save_jpg("res://.tmp/bild/%s.jpg" % o, 0.9)
	kam.clear_current()
	m.queue_free()
	for k in 6:
		await process_frame
	paused = false


func _bild(m: Node) -> Image:
	m.p.teleport(kam.global_position, kam.global_basis)
	for k in 14:
		await process_frame
		kam.make_current()
		for c in root.find_children("*", "CanvasLayer", true, false):
			(c as CanvasLayer).visible = false
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im

extends SceneTree
## Bilder fuers F5-Menue von allem, was im Feld faehrt und keine Raeume hat (system.gd stuecke) -> assets/orte/feld_NAME_a.jpg
##   "$GODOT" --path . --position -4000,0 --resolution 1024x576 -s orbit/stueckbilder.gd -- speicher=user://probe.res [neu] [feld_NAME ...]
## Danach einmal --import.
const Main := preload("res://main.gd")
const System := preload("res://orbit/system.gd")


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	Main.ort = "wrack"
	change_scene_to_file("res://orbit/orbit.tscn")
	var m: Node = await _da(null)
	var kam := Camera3D.new()
	kam.far = 20000.0
	kam.fov = 42.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	var arg := OS.get_cmdline_user_args()
	var nur := Array(arg).filter(func(q: String) -> bool: return q.begins_with("feld_"))
	for z: String in nur if nur.size() else System.stuecke().keys():
		if not arg.has("neu") and FileAccess.file_exists("res://assets/orte/%s_a.jpg" % z):
			continue
		m.wechseln(z)
		m = await _da(m)
		m.bot_bleibt = true
		m.view.visible = false
		var r: Node3D = m.feld.koerper.filter(func(x: Node3D) -> bool: return x.art == System.stuecke()[z][0])[0]
		for c in m.find_children("*", "CanvasLayer", true, false):
			(c as CanvasLayer).visible = false
		var seite := Vector3(0.75, 0.38, 0.62).normalized()
		var licht: Vector3 = m.level._sun.global_basis.z # von der beleuchteten Seite
		seite.x *= -1.0 if licht.x < 0.0 else 1.0
		seite.z *= -1.0 if licht.z < 0.0 else 1.0
		for k in 25:
			kam.look_at_from_position(r.global_position + seite * clampf(r.halb.length() * 2.6, 7.0, 150.0), r.global_position)
			kam.make_current()
			await process_frame
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.resize(512, 288, Image.INTERPOLATE_LANCZOS)
		im.save_jpg("res://assets/orte/%s_a.jpg" % z, 0.86)
		print(z)
	quit()


func _da(alt: Variant) -> Node:
	while current_scene == null or alt != null and is_instance_valid(alt) and current_scene == alt or current_scene.get("p") == null or current_scene.get("rucksack") == null:
		await process_frame
	current_scene.bot = true
	for k in 20:
		await physics_frame
	return current_scene

extends SceneTree
## Zange eines neuen Schiffs offen, halb und geschlossen: .tmp/bild/zange_NAME.jpg
##   godot --path . --position -4000,0 --resolution 960x540 -s tools/zangenbild.gd -- neu_nahtfalter
const Main := preload("res://main.gd")


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	var o: String = OS.get_cmdline_user_args()[0]
	Main.ort = o
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	var kam := Camera3D.new()
	kam.far = 5000.0
	kam.fov = 50.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	for k in 30:
		await physics_frame
	m.hud.visible = false
	var z: Node3D = m.level.kran.arm
	var bogen: Image
	for i in 3:
		z.anschlag([1.0, 0.5, 0.0][i])
		for k in 40:
			await physics_frame
		kam.make_current()
		kam.position = Vector3(5.5, 9.5, -15.0)
		kam.look_at(Vector3(0, 0.5, -2.5))
		for k in 8:
			await process_frame
		var g := root.get_texture().get_image()
		g.convert(Image.FORMAT_RGB8)
		if bogen == null:
			bogen = Image.create(g.get_width() * 3, g.get_height(), false, Image.FORMAT_RGB8)
		bogen.blit_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(g.get_width() * i, 0))
	bogen.save_jpg("res://.tmp/bild/zange_%s.jpg" % o, 0.9)
	quit()

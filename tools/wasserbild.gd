extends SceneTree
## Bildfolge Wasser: Ruhe, Stoss, Aufspalten -> .tmp/bild/wasser.jpg, dazu Zeiten
##   godot --path . --position -4000,0 --resolution 960x540 -s tools/wasserbild.gd -- [ort]
const Main := preload("res://main.gd")
var kam: Camera3D
var bogen: Image
var nr := 0
var spalten := 3


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func knips(at: Vector3, auf: Vector3) -> void:
	kam.make_current()
	kam.position = at
	kam.look_at(auf)
	for k in 3:
		await process_frame
	var g := root.get_texture().get_image()
	g.convert(Image.FORMAT_RGB8)
	if bogen == null:
		bogen = Image.create(g.get_width() * spalten, g.get_height() * 3, false, Image.FORMAT_RGB8)
	bogen.blit_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(g.get_width() * (nr % spalten), g.get_height() * (nr / spalten)))
	nr += 1


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	var arg := OS.get_cmdline_user_args()
	Main.ort = arg[0] if arg.size() else "kontor"
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	kam = Camera3D.new()
	kam.far = 5000.0
	kam.fov = 60.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	await warte(30)
	m.hud.visible = false
	var o: Vector3 = m.level.start + Vector3(0, 0.3, 0)
	m.p.teleport(o + Vector3(0, 0, 6), Basis.IDENTITY)
	var w := Wasser.bei(m.level)
	var orte := PackedVector3Array()
	while orte.size() < 200:
		var q := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5
		if q.length() < 0.25:
			orte.push_back(o + q)
	w.schwall(orte, 50.0, func(_q: Vector3) -> Vector3: return Vector3.ZERO)
	await warte(120)
	await knips(o + Vector3(1.0, 0.45, 1.5), o)
	for i in w.v.size():
		w.v[i] += (w.p[i] - o).cross(Vector3(0.4, 1, 0)).normalized() * 0.7 + Vector3(0, signf(w.p[i].y - o.y) * 0.9, 0)
	w._neu = true
	for k in 4:
		await warte(22)
		await knips(o + Vector3(1.0, 0.45, 1.5), o)
	for i in w.v.size():
		w.v[i] += (w.p[i] - o).normalized() * 1.2 + Vector3(0, -2.2, 0)
	w._neu = true
	for k in 4:
		await warte(25)
		await knips(o + Vector3(1.6, 0.6, 2.4), o + Vector3(0, -0.5, 0))
	bogen.save_jpg("res://.tmp/bild/wasser.jpg", 0.9)
	print("Zeiten ", w.ms, " Menge %.2f, Stuecke %d" % [w.menge(), w.stuecke.size()])
	quit()

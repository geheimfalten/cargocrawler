extends SceneTree
## Wasserhalle: Menge, Schwappen durch die Schwallwaende, Zeit je Bild. Bilder: .tmp/bild/halle.jpg
##   godot --path . --position -4000,0 --resolution 960x540 -s tools/hallenprobe.gd
const Main := preload("res://main.gd")
var m: Node
var kam: Camera3D
var bogen: Image
var nr := 0


func knips() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var g := root.get_texture().get_image()
	g.convert(Image.FORMAT_RGB8)
	if bogen == null:
		bogen = Image.create(g.get_width() * 2, g.get_height() * 3, false, Image.FORMAT_RGB8)
	bogen.blit_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(g.get_width() * (nr % 2), g.get_height() * (nr / 2)))
	nr += 1


func lauf(sek: float, t: String) -> void:
	var w := Wasser.bei(m.level)
	w.ms.haupt_max = 0.0
	var n := 0
	var von := Time.get_ticks_usec()
	var lang := 0.0
	var e := Engine.get_physics_frames() + int(sek * 60.0)
	while Engine.get_physics_frames() < e:
		var a := Time.get_ticks_usec()
		await process_frame
		lang = maxf(lang, (Time.get_ticks_usec() - a) / 1000.0)
		n += 1
	var raus := 0
	var links := 0.0
	var tief := 0.0
	for i in w.p.size():
		var p := w.p[i]
		if absf(p.x) > 7.05 or p.y < -0.05 or p.y > 6.05 or absf(p.z) > 3.05:
			raus += 1
		if p.x < 0.0:
			links += w.l[i]
		tief += p.y * w.l[i]
	print("  %-10s %.0f l, %d Teilchen, draußen %d, links %.0f %%, Höhe %.1f m | %.0f Bilder/s, längstes %.0f ms | Haupt %.1f max %.1f, Thread %.1f ms" % [t, w.menge(), w.p.size(), raus, 100.0 * links / w.menge(), tief / w.menge(), n * 1e6 / (Time.get_ticks_usec() - von), lang, w.ms.haupt, w.ms.haupt_max, w.ms.thread])


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Main.ort = "neu_wasserhalle"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	kam = Camera3D.new()
	kam.fov = 80.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	kam.position = Vector3(-6.7, 5.0, 2.7)
	kam.look_at(Vector3(-1.2, 1.9, -1.2))
	m.hud.visible = false
	for k in 60:
		await physics_frame
	kam.make_current()
	await lauf(3.0, "ruht")
	knips()
	print("  ", m.level.netz.bedienen(m.level.netz.geraete["wh_schalter"]))
	for k in 3:
		await lauf([1.6, 1.7, 3.2][k], "schaukelt")
		knips()
	print("  ", m.level.netz.bedienen(m.level.netz.geraete["wh_schalter"]))
	await lauf(2.0, "schwer")
	knips()
	await lauf(5.0, "schwer")
	knips()
	if bogen:
		bogen.save_jpg("res://.tmp/bild/halle.jpg", 0.9)
	quit()

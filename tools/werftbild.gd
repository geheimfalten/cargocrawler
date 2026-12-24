extends SceneTree
## Bilder und Bildrate auf Schiffen mit Gerippe: godot --path . -s tools/werftbild.gd -- ort=bauart_a [ansicht ...]
## Ansicht: Ort und Blickrichtung in Schiffsmassen (x, y, s)
const V := {
	"bauart_a": {
		"aussen": [Vector3(24, 9, 84), Vector3(-0.62, -0.18, -0.9)], "heck": [Vector3(22, 8, -18), Vector3(-0.6, -0.2, 0.9)], "backbord": [Vector3(-30, 4, 26), Vector3(1, -0.1, 0.25)],
		"lade": [Vector3(3.8, 2.4, 34.6), Vector3(-0.55, -0.35, -1)], "lade2": [Vector3(3.2, 0.5, 22.2), Vector3(-0.55, -0.05, 1)], "reaktor": [Vector3(-4, 1.5, 11.0), Vector3(0.75, -0.2, -0.6)], "gang": [Vector3(-1.2, 0, 13), Vector3(0, 0, 1)],
		"flur": [Vector3(-1.2, 2.6, 37.4), Vector3(0.1, -0.05, 1)], "k1": [Vector3(-3.0, 3.0, 39.6), Vector3(-0.8, -0.35, -1)], "k3": [Vector3(4.4, 3.2, 37.6), Vector3(-0.7, -0.35, 1)], "messe": [Vector3(4.2, 3.2, 51), Vector3(-0.8, -0.3, -0.75)], "messe2": [Vector3(-1.2, 2.7, 45.4), Vector3(-0.5, -0.2, 1)],
		"werkstatt": [Vector3(4.2, -1.8, 43), Vector3(-0.8, -0.3, -0.75)], "luft": [Vector3(4.2, -1.9, 51), Vector3(-0.8, -0.25, -0.75)], "rechner": [Vector3(3.8, -1.9, 60.2), Vector3(-0.6, -0.25, -0.9)], "bruecke": [Vector3(1.2, 3.1, 54.2), Vector3(-0.15, -0.12, 1)], "bruecke2": [Vector3(-3.4, 3.2, 62.4), Vector3(0.6, -0.3, -1)],
		"zw_dach": [Vector3(-0.8, 4.75, 22), Vector3(0.1, 0, 1)], "zw_kanal": [Vector3(2.6, 0.0, 41.2), Vector3(-0.1, 0, 1)], "zw_tank": [Vector3(4.6, 0.2, 13), Vector3(-0.45, -0.1, 0.6)], "zw_boden": [Vector3(2.4, -4.8, 21), Vector3(-0.15, 0, -1)], "zw_heck": [Vector3(5.2, 3.2, 3.9), Vector3(-0.8, -0.4, -0.5)]}}
var m
var ort := ""

func _initialize() -> void:
	var names: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("ort="): ort = a.trim_prefix("ort=")
		else: names.push_back(a)
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 4: await process_frame
	print("Level %d ms" % m.level.build_ms)
	var sicht: Dictionary = V.get(ort, {})
	if sicht.is_empty(): # ohne feste Ansichten: einmal aussen und jeder Raum aus der Ecke
		var l: float = m.level.plan.d.form[-1][0]
		var b: float = m.level.plan.form(l * 0.3)[0]
		sicht["aussen"] = [Vector3(-b * 1.6 - l * 0.3, b * 0.9, l * 1.15), Vector3(0.62, -0.16, -0.8)]
		for q: Array in m.level.plan.d.raeume:
			var o := Vector3(q[5] - 0.45, q[6] - 0.5, q[7] - 0.45)
			sicht[q[0]] = [o, Vector3(q[2] + 0.3, q[3] + (q[6] - q[3]) * 0.35, q[4] + 0.3) - o]
	if names.is_empty(): names = sicht.keys()
	var cam := Camera3D.new()
	cam.fov = 74
	cam.near = 0.04
	root.add_child(cam)
	m.hud.visible = false
	for n: String in names:
		var q: Array = sicht[n]
		var at: Vector3 = m.level.plan.p(q[0].x, q[0].y, q[0].z)
		var d := Vector3(q[1].x, q[1].y, -q[1].z).normalized()
		m.p.teleport(at + Vector3(0, 0.0, 0) - d * (0.0 if n.begins_with("zw") else 60.0), Basis.IDENTITY)
		cam.look_at_from_position(at, at + d)
		cam.make_current()
		for k in 30: await process_frame
		var t := Time.get_ticks_usec()
		for k in 30: await process_frame
		print("%-10s %3.0f fps  %4d Zeichenaufrufe  %5d k Dreiecke  Physik %.1f ms  Raum %s" % [n, 30e6 / (Time.get_ticks_usec() - t), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, m.level.sight.where])
		root.get_texture().get_image().save_png("shots/%s_%s.png" % [ort, n])
	quit()

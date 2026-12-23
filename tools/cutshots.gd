extends SceneTree
## Bilder von Schnitten: godot --path . -s tools/cutshots.gd
## Name: [Standort des Marders, Blickziele der Strahlbahn, Kamera, Kameraziel, Aufnahme nach s (ab Schnittende), Tiefe]
var S := {
	"schnitt_tank": [Vector3(3.7, -0.5, -1.7), [Vector3(5.9, 1.3, -2.3), Vector3(5.9, -2.6, -1.1)], Vector3(3.9, 0.7, 0.4), Vector3(5.9, -0.6, -1.7), 2.2, 2.0],
	"schnitt_reaktor": [Vector3(0.2, 13.0, -24.7), [Vector3(-2.1, 13.5, -27.0), Vector3(2.1, 12.5, -27.0)], Vector3(2.6, 14.0, -24.6), Vector3(0, 12.9, -27), 3.0, 2.0],
	"schnitt_spur": [Vector3(0.1, -0.2, -20), [], Vector3(0.75, 0.55, -18.6), Vector3(-1.0, 0, -20.1), -0.9, 0.5],
	"schnitt_loch": [Vector3(0.1, -0.2, -20), [], Vector3(1.0, 0.45, -19.3), Vector3(-1.4, 0, -20.0), 3.2, 0.5],
	"schnitt_huelle": [Vector3(-10.8, 0.5, 6.6), ["h"], Vector3(-13.2, 1.6, 9.3), Vector3(-9, 0.3, 7), 3.0, 0.5],
}
var m: Node
var i := (4 if OS.get_cmdline_user_args().size() else 0) - 1
var t := 0.0
var cam: Camera3D
var worst := 0.0
var sum := 0.0
var n := 0
func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
func _process(dt: float) -> bool:
	if m.hud == null: return false
	if cam == null:
		cam = Camera3D.new()
		cam.fov = 58
		cam.near = 0.03
		root.add_child(cam)
		m.hud.help = false
		return not go()
	t += dt
	n += 1
	sum += dt
	worst = maxf(worst, dt)
	var s: Array = S.values()[i]
	cam.look_at_from_position(s[2], s[3])
	cam.make_current()
	m.cam.current = false
	var u := clampf((t - 0.8) / 2.0, 0.0, 1.0)
	var at := s[3] as Vector3
	if s[1].size() == 2: at = (s[1][0] as Vector3).lerp(s[1][1], u)
	elif s[1].size() == 1: at = Vector3(-9, 0.4 + sin(u * TAU * 1.06) * 0.9, 7.0 + cos(u * TAU * 1.06) * 0.9)
	else: at = Vector3(-1.2, sin(u * TAU * 1.06 + 1.2) * 0.46, -20 + cos(u * TAU * 1.06 + 1.2) * 0.46)
	m.p.beam_depth = s[5]
	m.cam.rot = Basis.looking_at((at - m.cam.global_position).normalized())
	m.p.cutting = t > 0.2 and t < 2.9
	if t < 0.75: m._was_cutting = false
	if t > 2.9 + float(s[4]) and (float(s[4]) < 0 or not m.level.cutter.busy()):
		root.get_texture().get_image().save_png("shots/%s.png" % S.keys()[i])
		print("%s: %.0f fps im Mittel, laengstes Bild %.0f ms, Stuecke %d, Loecher %d, Hintergrund bis %d ms" % [S.keys()[i], n / sum, worst * 1000, m.level.cutter.stats.pieces, m.level.cutter.stats.holes, m.level.cutter.stats.slowest])
		return not go()
	return false
func go() -> bool:
	i += 1
	if i >= S.size(): return false
	t = 0
	n = 0
	sum = 0
	worst = 0
	var s: Array = S.values()[i]
	m.p.cutting = false
	m.p.teleport(s[0], Basis.looking_at(((s[3] as Vector3) - (s[0] as Vector3)).normalized()))
	m.cam._pivot = s[0]
	m.cam.rot = Basis.looking_at(((s[3] as Vector3) - (s[0] as Vector3)).normalized())
	return true

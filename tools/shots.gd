extends SceneTree
## Bilder und Bildrate an festen Orten: godot --path . -s tools/shots.gd -- [namen...]
const S := {
	"hangar": [Vector3(-1.5, 0.2, 2.5), Vector3(0.35, -0.12, -1), Vector3.ZERO, 1.2],
	"tor": [Vector3(1.5, 0.3, 0), Vector3(-1, 0.02, 0.1), Vector3.ZERO, 1.2],
	"gang": [Vector3(0, 0, -9.5), Vector3(0.05, 0, -1), Vector3(0, 0, -1), 1.6],
	"lager": [Vector3(-2.6, 0, -17), Vector3(-1, -0.05, 0.25), Vector3.ZERO, 0.9],
	"knoten": [Vector3(0, -0.2, -25.3), Vector3(0.6, 0.1, -1), Vector3.ZERO, 0.9],
	"feld": [Vector3(5.2, 0, -27), Vector3(1, 0, 0), Vector3(0, 0, -1), 0.8],
	"crew": [Vector3(16.6, 0.1, -26.4), Vector3(1, -0.05, 0.12), Vector3.ZERO, 1.0],
	"reaktor": [Vector3(-3.8, 9.6, -22.6), Vector3(0.75, 0.45, -1), Vector3.ZERO, 1.2],
	"schacht": [Vector3(20.8, 5.45, -31), Vector3(-1, 0, 0), Vector3(0, 0, -1), 0.9],
	"aussen": [Vector3(-21, 4, 9), Vector3(0.9, -0.12, -0.65), Vector3.ZERO, 0.8],
	"vorn": [Vector3(-3.2, -2.2, 1.2), Vector3(-1, 0.05, 0.25), Vector3.ZERO, 1.6, Vector3(-1.15, 0.35, -0.75)],
	"kopf": [Vector3(-3.2, -2.2, 1.2), Vector3(-1, 0.05, 0.25), Vector3.ZERO, 1.4, Vector3(-1.05, 0.12, 0.1)],
	"seite": [Vector3(-3.2, -2.5, 1.2), Vector3(-1, 0, 0.1), Vector3(0, 0, -1), 0.75, Vector3(0.1, 0.45, 2.0)],
	"schneiden": [Vector3(0, -0.2, -12), Vector3(0.45, 0.62, -1), Vector3.ZERO, 1.3, Vector3(-1.0, 0.3, 0.9)],
	"tragen": [Vector3(0, -0.3, -20), Vector3(0, 0, 1), Vector3(0, 0, -1), 1.3, Vector3(0.85, 0.35, 1.7)],
	"tuer": [Vector3(0.3, 0, -5.6), Vector3(0, -0.02, -1), Vector3.ZERO, 1.2],
	"basis_aussen": [Vector3(-22, -9, 33), Vector3(-0.92, -0.25, -0.38), Vector3.ZERO, 1.2],
	"basis_raum": [Vector3(-51.2, -16.8, 21.6), Vector3(-1, -0.12, 0.12), Vector3.ZERO, 1.6],
	"scanner": [Vector3(0.3, 0, -14.5), Vector3(-1, -0.05, -0.55), Vector3.ZERO, 1.2],
	"scanner_weit": [Vector3(0.1, 0, -15.2), Vector3(-1, -0.1, -0.1), Vector3.ZERO, 1.2],
	"form": [Vector3(0.3, -0.2, -20.4), Vector3(-1, 0.12, -0.35), Vector3.ZERO, 1.2],
	"fackel": [Vector3(0, 0, -11), Vector3(0, 0.03, -1), Vector3.ZERO, 1.6],
	"trakt_aussen": [Vector3(-42.00, -12.00, 62.00), Vector3(-17.000, -5.000, -16.000), Vector3.ZERO, 1.2],
	"trakt_sonne": [Vector3(-77.00, -13.00, 59.00), Vector3(15.000, -4.000, -13.000), Vector3.ZERO, 1.2],
	"trakt_dock": [Vector3(-52.50, -15.40, 64.50), Vector3(-7.500, -1.600, -8.500), Vector3.ZERO, 1.2],
	"trakt_flur": [Vector3(-60.00, -17.00, 40.20), Vector3(0.000, -0.050, 11.800), Vector3.ZERO, 1.2],
	"trakt_kueche": [Vector3(-61.90, -16.80, 50.50), Vector3(-1.900, -0.550, 3.100), Vector3.ZERO, 1.2],
	"trakt_kueche2": [Vector3(-62.00, -16.90, 53.60), Vector3(-1.600, -0.400, -3.000), Vector3.ZERO, 1.2],
	"trakt_kabine": [Vector3(-58.20, -16.90, 41.60), Vector3(1.600, -0.350, -0.600), Vector3.ZERO, 1.2],
	"trakt_kabine2": [Vector3(-57.20, -16.90, 40.70), Vector3(-0.400, -0.400, 1.900), Vector3.ZERO, 1.2],
	"trakt_hochbett": [Vector3(-58.10, -16.90, 43.60), Vector3(1.200, -0.200, 1.400), Vector3.ZERO, 1.2],
	"trakt_funk": [Vector3(-61.70, -16.90, 46.40), Vector3(-1.900, -0.300, -1.800), Vector3.ZERO, 1.2],
	"trakt_eck": [Vector3(-58.10, -16.90, 52.00), Vector3(0.800, -0.100, 3.000), Vector3.ZERO, 1.2],
	"werkstatt": [Vector3(-57.00, -16.80, 22.40), Vector3(5.600, -0.500, -2.000), Vector3.ZERO, 1.2],
	"basis_werkbank": [Vector3(-53.2, -16.8, 21.9), Vector3(0.05, -0.12, 1), Vector3.ZERO, 1.2],
	"schiff": [Vector3(-46, 14, -62), Vector3(0.78, -0.17, 0.62), Vector3.ZERO, 1.0],
	"schiff2": [Vector3(-40, 12, 34), Vector3(0.74, -0.15, -0.66), Vector3.ZERO, 1.0],
	"feld_aussen": [Vector3(-14, 2, 0), Vector3(-1, -0.12, -0.55), Vector3.ZERO, 0.8],
}
var m: Node
var names: PackedStringArray
var i := -1
var t := 0.0
var n := 0
var t0 := 0
var cam2: Camera3D

func _initialize() -> void:
	names = OS.get_cmdline_user_args()
	if names.is_empty(): names = PackedStringArray(S.keys())
	t0 = Time.get_ticks_msec()
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)

func _go() -> bool:
	i += 1
	if i >= names.size(): return false
	var s: Array = S[names[i]]
	var b := Basis.looking_at((s[1] as Vector3).normalized(), Vector3.UP)
	m.p.teleport(s[0], b)
	m.cam.rot = b
	m.cam._pivot = s[0]
	m.p.move = s[2]
	m.hud.help = false
	m.hud.msg_t = 0
	t = 0
	n = 0
	if m.p.held: m.p.drop()
	m.scanner.mode = {"scanner": 1, "scanner_weit": 2}.get(names[i], 0)
	m.scanner.visible = m.scanner.mode > 0
	m.tool.cancel()
	m.tool.mode = 2 if names[i] == "form" else 0
	m.cut_down = names[i] == "form"
	if names[i] == "fackel":
		for k in 3: m.flare(Vector3(0.1 - k * 0.1, 0.05, -1).normalized() * (0.4 + k * 0.4))
	m.p.cutting = names[i] == "schneiden"
	if names[i] == "tragen":
		for l in Loot.all:
			if l.id == "batteriekern" and l.position.y < 5:
				for q in l.mounts.duplicate(): l.unmount(q)
				l.global_position = s[0] + b * Vector3(0, -0.3, -0.9)
				m.p.grab(l, l.size)
	if s.size() > 4:
		if cam2 == null:
			cam2 = Camera3D.new()
			cam2.fov = 50
			cam2.near = 0.03
			root.add_child(cam2)
		cam2.make_current()
	elif cam2:
		m.cam.make_current()
	return true

func _process(dt: float) -> bool:
	if i < 0:
		print("Laden: %d ms (Level %d ms)" % [Time.get_ticks_msec() - t0, m.level.build_ms])
		_go()
		return false
	t += dt
	if names[i] == "form" and t > 0.3: m.cam.rot = Basis.looking_at(Vector3(-1, 0.12 - minf(t - 0.3, 0.7) * 0.45, -0.35 + minf(t - 0.3, 0.7) * 0.6).normalized())
	if S[names[i]].size() > 4:
		var c: Vector3 = m.p.chest.global_position.lerp(m.p.pelvis.global_position, 0.3)
		cam2.look_at_from_position(c + (S[names[i]][4] as Vector3), c)
	n += 1
	if t > float(S[names[i]][3]):
		print("%s: %.0f fps, %d Zeichenaufrufe, %d k Dreiecke, Physik %.1f ms, Skript %.1f ms" % [names[i], n / t, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000])
		root.get_texture().get_image().save_png("shots/%s.png" % names[i])
		return not _go()
	return false

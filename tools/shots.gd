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
	"wrack_bug": [Vector3(-24, 12, -66), Vector3(0.62, -0.22, 0.75), Vector3.ZERO, 1.6],
	"wrack_heck": [Vector3(27, 13, 52), Vector3(-0.55, -0.24, -0.82), Vector3.ZERO, 1.6],
	"wrack_oben": [Vector3(30, 40, 6), Vector3(-0.55, -0.78, -0.55), Vector3.ZERO, 1.6],
	"wrack_schacht": [Vector3(10, 15, 3), Vector3(-0.55, -0.28, -0.8), Vector3.ZERO, 1.6],
	"wrack_bucht": [Vector3(9, 3.5, -50), Vector3(-0.75, -0.25, 0.65), Vector3.ZERO, 1.6],
	"zw_technik": [Vector3(-2.2, 0.3, -12.3), Vector3(-0.8, -0.05, 0.5), Vector3.ZERO, 1.6],
	"zw_gang": [Vector3(2.4, 0.4, -15.0), Vector3(0.25, 0.1, 1), Vector3.ZERO, 1.6],
	"zw_hangar": [Vector3(8.0, 2.8, 6.6), Vector3(-0.1, -0.35, -1), Vector3.ZERO, 1.6],
	"zw_dach": [Vector3(-3.0, 4.2, 7.0), Vector3(0.35, 0.02, -1), Vector3.ZERO, 1.6],
	"zw_heck": [Vector3(-4.6, 0.2, 20.6), Vector3(0.75, -0.1, -0.35), Vector3.ZERO, 1.6],
	"zw_heck2": [Vector3(5.5, 0.1, 11.2), Vector3(-0.8, 0.1, 0.6), Vector3.ZERO, 1.6],
	"zw_turm": [Vector3(-6.9, 9.0, -21.0), Vector3(0.9, 0.2, 0.35), Vector3.ZERO, 1.6],
	"zw_crew": [Vector3(14.2, 0.6, -21.6), Vector3(0.6, -0.2, 0.9), Vector3.ZERO, 1.6],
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
	"oben_flur": [Vector3(-60, -13.8, 44.2), Vector3(0.05, -0.12, 1), Vector3.ZERO, 1.2],
	"oben_wasch": [Vector3(-61.9, -13.7, 45.3), Vector3(-1.6, -0.4, 0.5), Vector3.ZERO, 1.2],
	"oben_wohn": [Vector3(-62.4, -13.6, 49.2), Vector3(-0.7, -0.25, 1), Vector3.ZERO, 1.2],
	"oben_lager": [Vector3(-57.6, -13.7, 49.3), Vector3(0.4, -0.2, -1), Vector3.ZERO, 1.2],
	"oben_ausguck": [Vector3(-60, -13.7, 54.3), Vector3(0.05, -0.16, 1), Vector3.ZERO, 1.2],
	"dock_blick": [Vector3(-60, -17, 47), Vector3(0, -0.02, 1), Vector3.ZERO, 1.2],
	"spur": [Vector3(-11.4, -1.2, -28.0), Vector3(1, 0, 0), Vector3.ZERO, 1.8],
	"feld_aussen": [Vector3(-14, 2, 0), Vector3(-1, -0.12, -0.55), Vector3.ZERO, 0.8],
}
## An Bord: Ort und Blickrichtung in Schiffsmassen, mit fuenftem Wert als feste Kamera
const SHIP := {
	"frachter_aussen": ["frachter", Vector3(-13, 5, -14), Vector3(0.68, -0.28, 0.7), true],
	"frachter_heck": ["frachter", Vector3(13, 6, 13), Vector3(-0.68, -0.32, -0.7), true],
	"frachter_kabine": ["frachter", Vector3(0.2, 0.5, -4.7), Vector3(-0.05, -0.28, -1), true],
	"frachter_kabine2": ["frachter", Vector3(0.9, 0.7, -6.4), Vector3(-0.75, -0.4, 1), true],
	"frachter_lade": ["frachter", Vector3(1.4, 0.9, -3.7), Vector3(-0.3, -0.2, 1), true],
	"frachter_lade2": ["frachter", Vector3(-0.3, 0.6, 3.8), Vector3(0.12, -0.12, -1), true],
	"frachter_maschine": ["frachter", Vector3(0, 0.7, 4.7), Vector3(0.1, -0.45, 1), true],
	"kreuz_aussen": ["kreuz", Vector3(-8, 6, -9), Vector3(0.66, -0.5, 0.72), true],
	"kreuz_luke": ["kreuz", Vector3(2.5, 4.5, -3.5), Vector3(-0.45, -0.75, 0.7), true],
	"kreuz_kabine": ["kreuz", Vector3(0.3, 0.45, 1.9), Vector3(-0.08, -0.2, -1), true],
	"kreuz_kabine2": ["kreuz", Vector3(0.4, 0.4, -1.7), Vector3(-0.2, -0.3, 1), true],
	"schlepper_aussen": ["schlepper", Vector3(-9, 4, -12), Vector3(0.6, -0.25, 0.75), true],
	"schlepper_heck": ["schlepper", Vector3(8, 6, 13), Vector3(-0.5, -0.35, -0.78), true],
	"schlepper_kabine": ["schlepper", Vector3(-0.2, 0.7, -1.8), Vector3(0.12, -0.25, -1), true],
	"schlepper_lade": ["schlepper", Vector3(1.2, 1.0, 3.6), Vector3(-0.35, -0.25, -1), true],
	"an_bord": ["frachter", Vector3(0, 0, -1.5), Vector3(0, -0.05, 1), false],
}
var m: Node
var names: PackedStringArray
var i := -1
var t := 0.0
var n := 0
var t0 := 0
var cam2: Camera3D
var plain := false

func _initialize() -> void:
	names = OS.get_cmdline_user_args()
	if names.has("ohneblende"): names.remove_at(names.find("ohneblende"))
	plain = names.has("ohnehud")
	if plain: names.remove_at(names.find("ohnehud"))
	if names.is_empty(): names = PackedStringArray(S.keys())
	t0 = Time.get_ticks_msec()
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)

func _of(n_: String) -> Ship:
	for x: Ship in m.level.ships:
		if x.id == SHIP[n_][0]: return x
	return null

func _row(n_: String) -> Array:
	if S.has(n_): return S[n_]
	var x := _of(n_)
	if not x.parked:
		x.stay = true
		x.speed = 0.0
		x._go(false)
	var q: Array = SHIP[n_]
	var g := x.global_transform
	return [g * (q[1] as Vector3), g.basis * (q[2] as Vector3), Vector3.ZERO, 1.2] + ([Vector3.ZERO] if q[3] else [])

func _go() -> bool:
	i += 1
	if i >= names.size(): return false
	var s: Array = _row(names[i])
	var b := Basis.looking_at((s[1] as Vector3).normalized(), Vector3.UP)
	if SHIP.has(names[i]):
		b = Basis.looking_at((s[1] as Vector3).normalized(), _of(names[i]).global_basis.y)
	m.p.teleport(s[0], b)
	m.cam.rot = b
	m.cam._pivot = s[0]
	m.p.move = s[2]
	m.hud.help = false
	m.hud.visible = not plain
	if plain and "katalog" in m and m.katalog:
		m.katalog.visible = false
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
	if names[i] == "spur": # Strich quer ueber ein aufgesetztes Feld der Huelle
		var best := Vector3.INF
		for w in m.level.walls:
			if w.cell.begins_with("kasten") and w.xf.basis.z.x < -0.9:
				for q: Array in w.relief:
					var c: Vector3 = w.xf * Vector3((q[0] as Rect2).get_center().x, (q[0] as Rect2).get_center().y, 0)
					if q[1] == 0.016 and absf(c.y) < 2.0 and c.distance_to(Vector3(-9, 0, -12)) < best.distance_to(Vector3(-9, 0, -12)): best = c
				for k in 120:
					m.level.cutter.seam.trace(best + Vector3(0, sin(k * 0.05) * 0.7, (k - 60) * 0.035), Vector3.LEFT, w.body)
				m.level.cutter.seam.lift()
		m.p.teleport(best + Vector3(-3.4, 0.4, 0.8), b)
		m.cam._pivot = best + Vector3(-3.4, 0.4, 0.8)
	if names[i] == "tragen":
		for l in Loot.all:
			if l.id == "batteriekern" and l.position.y < 5 and l.position.z < -20.0 and l.get_parent() == m.level:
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
	var row := _row(names[i])
	if SHIP.has(names[i]) and SHIP[names[i]][3]:
		var up: Vector3 = _of(names[i]).global_basis.y
		cam2.look_at_from_position(row[0], row[0] + row[1], up)
		cam2.fov = 72
		m.p.teleport(row[0] - row[1] * 0.0 + up * 60.0, Basis.IDENTITY)
	elif row.size() > 4:
		var c: Vector3 = m.p.chest.global_position.lerp(m.p.pelvis.global_position, 0.3)
		cam2.look_at_from_position(c + (row[4] as Vector3), c)
	n += 1
	if t > float(row[3]):
		print("%s: %.0f fps, %d Zeichenaufrufe, %d k Dreiecke, Physik %.1f ms, Skript %.1f ms" % [names[i], n / t, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000])
		root.get_texture().get_image().save_png("shots/%s.png" % names[i])
		return not _go()
	return false

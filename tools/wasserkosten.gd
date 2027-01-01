extends SceneTree
## Was kostet Wasser je Bild? Ohne, ruhig, bewegt. Mit Fenster:
##   godot --path . --position 0,0 --resolution 1280x720 -s tools/wasserkosten.gd -- [ort]
const Main := preload("res://main.gd")
var m: Node


func messen(was: String) -> void:
	var v := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	var w: Wasser = Wasser.bei(m.level) if Wasser.da(m.level) else null
	var nv := RID()
	if w and w.bild._neben:
		nv = w.bild._neben.get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(nv, true)
	for k in 30:
		await process_frame
	var t := Time.get_ticks_usec()
	var gpu := 0.0
	var gn := 0.0
	var cpu := 0.0
	var phy := 0.0
	var pro := 0.0
	const N := 150
	for k in N:
		await process_frame
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(v) / N
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(v) / N
		if nv.is_valid():
			gn += RenderingServer.viewport_get_measured_render_time_gpu(nv) / N
		phy += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0 / N
		pro += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0 / N
	print("%-22s Bild %.2f ms | GPU %.2f + Nebenbild %.2f | CPU Zeichnen %.2f | Physik %.2f | Skripte %.2f | Wasser Haupt %.2f max %.2f, Thread %.2f" % [was, (Time.get_ticks_usec() - t) / 1000.0 / N, gpu, gn, cpu, phy, pro, w.ms.haupt if w else 0.0, w.ms.haupt_max if w else 0.0, w.ms.thread if w else 0.0])


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var arg := OS.get_cmdline_user_args()
	Main.ort = arg[0] if arg.size() else "kontor"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	for k in 200:
		await process_frame
	await messen("ohne Wasser")
	var c: Camera3D = root.get_camera_3d()
	var o: Vector3 = c.global_position - c.global_basis.z * 3.0
	var w := Wasser.bei(m.level)
	for k in 200:
		w.dazu(o + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.4, Vector3.ZERO, 0.25)
	await messen("200 Teilchen ruhig")
	for r in 2:
		for i in w.v.size():
			w.v[i] = Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 6.0
		w._neu = true
		w.wecken()
		await messen("200 Teilchen wild")
	quit()

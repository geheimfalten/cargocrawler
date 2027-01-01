extends SceneTree
## Fackel, beschienener Staub und Lichtspuren aus der Spielkamera -> .tmp/bild/fackel_N.jpg, dazu Bildzeiten mit und ohne Einbrand
##   godot --path . --position -4000,0 --resolution 1280x720 -s tools/fackelbild.gd -- speicher=user://probe_fackel.res
const Main := preload("res://main.gd")
var m: Node


func bild(name_: String) -> void:
	await RenderingServer.frame_post_draw
	var g := root.get_texture().get_image()
	g.convert(Image.FORMAT_RGB8)
	g.save_jpg("res://.tmp/bild/fackel_%s%s.jpg" % ["dunkel_" if OS.get_cmdline_user_args().has("dunkel") else "", name_], 0.92)


func warte(s: float) -> void:
	await create_timer(s).timeout


func schwenk(n: int, je: Vector2) -> void:
	for i in n:
		m.cam.turn(je)
		await process_frame


func zeit(mit: bool) -> float:
	m.cam._einbrand.enabled = mit
	await warte(0.5)
	var v := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	var s := 0.0
	for i in 60:
		m.cam.turn(Vector2(3.0 if i % 20 < 10 else -3.0, 0))
		await process_frame
		s += RenderingServer.viewport_get_measured_render_time_gpu(v)
	return s / 60.0


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	Main._befehl = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("raum="):
			Main.ort = a.trim_prefix("raum=")
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(3.0)
	m.hud.visible = false
	if OS.get_cmdline_user_args().has("dunkel"):
		m.env.ambient_light_energy = 0.05
		for l in root.find_children("*", "Light3D", true, false):
			(l as Light3D).light_cull_mask = 0
	print("Einbrand: ", m.cam._einbrand != null)
	await bild("0_ohne")
	var hin: Vector3 = -m.cam.rot.z
	var f := Flare.throw_from(m.level, m.p.chest.global_position + hin * 0.7 + m.cam.rot.x * 0.35, hin, m.p.vel)
	f.body.linear_velocity = hin * 0.55 + m.cam.rot.x * 0.12
	await warte(0.4)
	await bild("1_wurf")
	await warte(3.0)
	print("im Raum: ", f.staub.emitting)
	await bild("2_staub")
	await schwenk(14, Vector2(28, 9))
	await bild("3_spur")
	await schwenk(10, Vector2(-34, 6))
	await bild("4_spur_zurueck")
	await warte(1.0)
	await bild("5_nach_1s")
	await warte(3.0)
	await bild("6_nach_4s")
	print("GPU ms mit %.2f" % await zeit(true))
	print("GPU ms ohne %.2f" % await zeit(false))
	print("GPU ms mit %.2f" % await zeit(true))
	quit()

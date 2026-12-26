extends SceneTree
## Baut das Raetselschiff auf und macht je Raum ein Bild: godot --path . -s tools/raetselbild.gd -- ort=pruefschiff plan=raetsel [nur=name,name]
## Ansicht: Ort und Blickziel in Schiffsmassen (x, y, s). Schreibt nach .tmp/raetsel/
const V := {
	"1_schacht": [Vector3(0, 0.15, 6.95), Vector3(0, 0, 12)], "1_maschine": [Vector3(2.6, 1.2, 15.1), Vector3(-1.5, -0.4, 20.5)],
	"2_pumpen": [Vector3(2.8, 1.3, 23.4), Vector3(-1.2, -0.5, 31)], "3_lade": [Vector3(3.4, 2.6, 36.0), Vector3(-0.8, -0.2, 46)], "3_lade2": [Vector3(-3.4, 2.4, 47.2), Vector3(0.5, -0.4, 38)],
	"4_stein": [Vector3(2.9, 1.2, 57.7), Vector3(-0.8, -0.2, 64)], "4_bruch": [Vector3(-16, 5, 57), Vector3(-3, 0.5, 64.5)], "5_kuehl": [Vector3(2.9, 1.2, 82.4), Vector3(-0.8, -0.3, 74)],
	"6_automatik": [Vector3(2.7, 1.1, 84.9), Vector3(-0.9, -0.3, 90)], "7_schleuse": [Vector3(2.7, 8.8, 95.9), Vector3(-1.2, 7.1, 88)], "7_bruecke": [Vector3(2.6, 8.7, 86.5), Vector3(-1.0, 7.0, 83.6)],
	"8_ausleger": [Vector3(-14, 13, 62), Vector3(0, 7, 76)], "8_steg": [Vector3(1.6, 9.8, 82.0), Vector3(0, 7.4, 71)], "hals": [Vector3(0.8, 0.5, 52.0), Vector3(0, -0.3, 56)],
	"zw_heck": [Vector3(5.0, 0.2, 22.6), Vector3(4.9, -0.2, 33)], "zw_bug": [Vector3(5.0, 0.2, 57.2), Vector3(4.9, -0.2, 68)], "hals2": [Vector3(0.3, 0.2, 48.6), Vector3(0, -0.4, 60)], "luke": [Vector3(0.9, 7.6, 85.6), Vector3(0, 7.1, 78)], "steig": [Vector3(0, 0.6, 94.0), Vector3(0, 5, 95.3)], "aussen": [Vector3(-52, 26, 118), Vector3(0, 0, 52)]}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(".tmp/raetsel")
	var nur: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("nur="):
			nur = Array(a.trim_prefix("nur=").split(","))
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 6:
		await process_frame
	print("Aufbau %d ms" % m.level.build_ms)
	for k in range(1, m.level.dauer.size()):
		print("  %-14s %6d ms" % [m.level.dauer[k][0], m.level.dauer[k][1] - m.level.dauer[k - 1][1]])
	for n: Node in m.level.find_children("*", "Node3D", true, false):
		if absf((n as Node3D).basis.determinant()) < 0.000001:
			print("GROESSE NULL: %s raum %s bei %s" % [n.get_meta("was", n.name), n.get_meta("raum", ""), m.level.plan.mitte - (n as Node3D).position.z if n.get_parent() == m.level else -1.0], (n as Node3D).position)
	var cam := Camera3D.new()
	cam.fov = 78
	cam.near = 0.04
	root.add_child(cam)
	m.hud.visible = false
	for n: String in V:
		if nur.size() and not nur.has(n):
			continue
		var a: Vector3 = m.level.plan.p(V[n][0].x, V[n][0].y, V[n][0].z)
		var b: Vector3 = m.level.plan.p(V[n][1].x, V[n][1].y, V[n][1].z)
		m.p.teleport(a - (b - a).normalized() * (0.0 if n.begins_with("zw") else 60.0), Basis.IDENTITY)
		cam.look_at_from_position(a, b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
		cam.make_current()
		for k in 24:
			await process_frame
		root.get_texture().get_image().save_png(".tmp/raetsel/%s.png" % n)
	for g: Netz.Geraet in m.level.netz.geraete.values():
		print("%-14s %-26s laeuft %s  %s" % [g.name if "name" in g else "?", g.titel, g.laeuft, g.sperre])
	quit()

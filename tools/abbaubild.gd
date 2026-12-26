extends SceneTree
## Baut die Abbaustation auf und macht Bilder: godot --path . -s tools/abbaubild.gd -- ort=pruefschiff plan=abbau [nur=name,name] [an] [warten=Sekunden]
## Ansicht: Ort und Blickziel in Schiffsmassen (x, y, s). an: schaltet vorher alle Geraete ein. Schreibt nach .tmp/abbau/
const V := {
	"gesamt": [Vector3(26, 22, 48), Vector3(14, -2, 16)], "von_vorn": [Vector3(38, 6, 30), Vector3(14, -1, 16)], "luke": [Vector3(6.2, 3.6, 21), Vector3(16, -2, 15)], "feld": [Vector3(25, 3.5, 19), Vector3(13, -1.5, 16)],
	"von_oben": [Vector3(17, 34, 17), Vector3(17, 0, 16.9)], "von_hinten": [Vector3(30, 8, -10), Vector3(14, -1, 16)],
	"holo": [Vector3(0, 0.2, 15.6), Vector3(0, 0.2, 19)], "stand_bb": [Vector3(2.4, 0.9, 19.8), Vector3(-2.6, -0.4, 16.2)], "stand_sb": [Vector3(-2.2, 0.8, 14.8), Vector3(2.6, -0.3, 19.6)], "stand_bug": [Vector3(0, 0.5, 14.6), Vector3(0.5, 0, 20.4)]}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(".tmp/abbau")
	var nur: Array = []
	var warten := 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("nur="):
			nur = Array(a.trim_prefix("nur=").split(","))
		if a.begins_with("warten="):
			warten = float(a.trim_prefix("warten="))
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 6:
		await process_frame
	print("Aufbau %d ms" % m.level.build_ms)
	var werk: Stellwerk = m.level.netz
	if OS.get_cmdline_user_args().has("an"):
		for q: Array in [["bohrer", "Gang", 1], ["tunnel", "Zug", 1], ["lidar", "Abtastung", 2], ["mast", "Stellung", 1], ["rover", "Auftrag", 2], ["schirm", "Ansicht", 1], ["fueller", "Druck", 1]]:
			if werk.geraete.has(q[0]):
				werk.stellen(werk.geraete[q[0]], q[1], q[2])
	if OS.get_cmdline_user_args().has("an"):
		werk.geraete.funk.an = true
		werk.rechnen()
	m.p.teleport(m.level.plan.p(0, 0, 17.4), Basis.IDENTITY)
	for k in int(warten * 60.0):
		await physics_frame
	for g: Netz.Geraet in werk.geraete.values():
		print("%-14s %-22s laeuft %-5s %s" % [g.name, g.titel, g.laeuft, g.grund])
	var messer: Loot = null
	for l in Loot.all:
		if l.id == "sm_messgeraet" and OS.get_cmdline_user_args().has("an"):
			messer = l
	var cam := Camera3D.new()
	cam.fov = 70
	cam.near = 0.04
	root.add_child(cam)
	m.hud.visible = false
	var orte := V.duplicate()
	var teile: Variant = m.level.get_meta("abbau_teile", {})
	for n: String in teile: # Nahaufnahme jedes Geraets: nah_NAME
		var k: Variant = (teile[n] as Array)[0] if teile[n] is Array and (teile[n] as Array).size() else teile[n]
		if k is Node3D and is_instance_valid(k):
			orte["nah_" + n] = k
	for n: String in orte:
		if nur.size() and not nur.has(n) or nur.is_empty() and n.begins_with("nah_"):
			continue
		if orte[n] is Node3D:
			var t: Node3D = orte[n]
			var b: AABB = (t.get_child(t.get_child_count() - 1) as MeshInstance3D).get_aabb()
			var mitte := t.global_transform * b.get_center()
			var weit := maxf(b.size.length() * 1.1, 0.5)
			cam.look_at_from_position(mitte + (-t.global_basis.z.normalized() * 0.85 + t.global_basis.x.normalized() * 0.3 + Vector3.UP * 0.3) * weit, mitte)
		else:
			var a: Vector3 = m.level.plan.p(orte[n][0].x, orte[n][0].y, orte[n][0].z)
			var b: Vector3 = m.level.plan.p(orte[n][1].x, orte[n][1].y, orte[n][1].z)
			cam.look_at_from_position(a, b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
		m.p.teleport(cam.position + cam.global_basis.z * (1.5 if n.begins_with("stand") or n.begins_with("nah") or n == "holo" else 40.0), Basis.IDENTITY)
		cam.make_current()
		if messer and n == "holo": # in der Pfote, Kamera dicht davor
			messer.global_position = m.p.chest.global_position - m.p.chest.global_basis.z * 0.45
			m.p.held = messer
			messer.global_transform = Transform3D(Basis.looking_at(-m.p.chest.global_basis.z), messer.global_position)
			var s: Loot = Loot.make("ab_erz_strahl", "Uranerz", 22, 240)
			s.position = m.level.plan.p(1.6, -1.2, 18.6)
			m.level.add_child(s)
			for k in 40:
				await physics_frame
			cam.look_at_from_position(messer.global_position + m.p.chest.global_basis * Vector3(0.45, 0.35, -0.55), messer.global_position + m.p.chest.global_basis * Vector3(0, 0.14, 0))
			m.level.netz.gemeldet.emit("")
		for k in 30:
			await process_frame
		root.get_texture().get_image().save_jpg(".tmp/abbau/%s.jpg" % n, 0.85)
	quit()

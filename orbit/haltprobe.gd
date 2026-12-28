extends SceneTree
## Bleibt der Marder neben einem fahrenden Rumpf, und findet er an losen Stuecken Halt? Danach springt F5 zu den Stuecken des Felds.
##   "$GODOT" --headless --fixed-fps 60 --path . -s orbit/haltprobe.gd [-- ZIEL ... | alle]      ohne ZIEL: nur Mitbewegung und Halt
const Main := preload("res://main.gd")
const Feld := preload("res://orbit/feld.gd")
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += int(not gut)
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func _da(alt: Variant) -> Node:
	while current_scene == null or alt != null and is_instance_valid(alt) and current_scene == alt or current_scene.get("p") == null or current_scene.get("rucksack") == null:
		await process_frame
	for k in 30:
		await physics_frame
	return current_scene


func _los() -> void:
	Main.ort = "wrack"
	change_scene_to_file("res://orbit/orbit.tscn")
	var m: Node = await _da(null)
	m.bot = true
	var ziele: Array = Array(OS.get_cmdline_user_args()).filter(func(q: String) -> bool: return not q.contains("="))
	if ziele == ["alle"]:
		ziele = load("res://debugmenue.gd").ziele(Main.ORTE).filter(func(q: String) -> bool: return q != "orbit")
	if ziele.is_empty():
		await _neben(m)
		await _halt(m)
	for z: String in ziele:
		var t := Time.get_ticks_msec()
		m.wechseln(z)
		m = await _da(m)
		m.bot = true
		var art: String = Feld.System.stuecke().get(z, [""])[0]
		var r: Node3D = m.p.schiff
		ok("%s: %s, Region %d, bei %s, %.1f s" % [z, load("res://debugmenue.gd").titel(z), Feld.ort, r.titel if r else "-", (Time.get_ticks_msec() - t) / 1000.0], r != null and r.art == art if art != "" else m.ort == z and m.feld.anselm != null)
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))


func _neben(m: Node) -> void:
	m.bot_bleibt = true
	for r: Node3D in m.feld.koerper.filter(func(x: Node3D) -> bool: return x.offen or x.art in ["kahn", "platte"]).slice(0, 3):
		for ab: float in [1.5, 5.0]:
			var at: Vector3 = r.global_transform * Vector3(0, r.halb.y + ab, 0)
			m.p._an = null # wie eben erst angekommen
			m.p.teleport(at, r.global_basis, r.tempo(at) + r.global_basis.x * 1.2) # rutscht seitlich weg
			for k in 180:
				await physics_frame
			var da: Vector3 = r.global_transform.affine_inverse() * m.p.com
			for k in 300:
				await physics_frame
			var weg := da.distance_to(r.global_transform.affine_inverse() * m.p.com)
			ok("%s, %.1f m daneben: Rumpf faehrt %.2f m/s, nach 5 s %.2f m verrutscht" % [r.titel, ab, r.v.length(), weg], weg < 0.6)


func _halt(m: Node) -> void:
	var r: Node3D = m.feld.koerper.filter(func(x: Node3D) -> bool: return x.offen)[0]
	for q: Array in [["j_frachtkiste", 12.0], ["tank", 38.0], ["gh_huelle_a", 300.0]]:
		var at: Vector3 = r.global_transform * Vector3(0, r.halb.y + 60.0, 0)
		var l := Loot.make(q[0], "Probestueck", q[1], 1)
		l.position = at
		m.feld.add_child(l)
		l.linear_velocity = Vector3(0.9, 0.3, 0)
		l.angular_velocity = Vector3(0, 0.15, 0)
		var k_: AABB = l.mesh_i.mesh.get_aabb()
		var hin := at + l.global_basis * (k_.get_center() + Vector3(0, k_.size.y * 0.5 + 0.75, 0))
		m.p.teleport(hin, Basis.IDENTITY, l.linear_velocity)
		m.p.brake = true
		var meist := 0
		for k in 300:
			await physics_frame
			meist = maxi(meist, m.p.planted())
		var weg: float = m.p._abstand(l)
		ok("%s (%.1f m, %.0f kg): bis %d Pfoten dran, nach 5 s %.2f m entfernt, %.2f m/s dagegen, Stueck %.2f m/s" % [q[0], k_.get_longest_axis_size(), q[1], meist, weg, m.p.vel.length(), l.linear_velocity.length()], meist >= 2 and weg < 1.2 and m.p.planted() > 0)
		m.p.brake = false
		m.p.view = Basis.IDENTITY
		m.p.move = Vector3.UP
		for k in 120:
			await physics_frame
		m.p.move = Vector3.ZERO
		ok("kommt wieder weg: %.1f m" % m.p._abstand(l), m.p._abstand(l) > 2.0)
		l.queue_free()

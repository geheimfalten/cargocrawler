extends SceneTree
## Stasefeld der Abbaustation: Anstoss, Schnitt und Bruchstuecke mit und ohne Feld.
##   godot --headless --fixed-fps 60 --path . -s tools/stasenprobe.gd -- ort=abbau
var m: Node
var c: Cutter


func _s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func _schnitt(l: Loot) -> void:
	var s: Cutter.Solid = c._lebend(l)
	var box: AABB = s.mi.global_transform * s.mi.mesh.get_aabb()
	var n := Vector3(0.2, 1.0, 0.1).normalized()
	var u := n.cross(Vector3.RIGHT).normalized()
	var v := n.cross(u)
	var r := box.size.length() * 0.7
	for k in 41:
		var p := box.get_center() + v * lerpf(-r, r, k / 40.0)
		c.beam_auf([s] as Array[Cutter.Solid], p - u * r, p + u * r, k > 0)
		await physics_frame
	await _s(0.5)
	while c.busy():
		await process_frame
	await _s(0.5)


func _stuecke(vor: Dictionary) -> Array[Loot]:
	var out: Array[Loot] = []
	for l in Loot.all:
		if l.id == "ut_lampe_kaefig" and (l.piece or not vor.has(l.get_instance_id()) or l.share < 0.99):
			out.push_back(l)
	return out


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(1.0)
	c = m.level.cutter
	var w: Stellwerk = m.level.netz
	var t: Dictionary = m.level.get_meta("abbau_teile")
	var box: Node3D = t.stase
	print("Rahmen: %s, laeuft %s %s" % [box != null, w.geraete.stase.laeuft, w.geraete.stase.grund])
	for stufe: int in [0, 1, 2]:
		w.stellen(w.geraete.stase, "Feld", stufe)
		var mitte := box.global_transform * Vector3(0, 0.8, 0)
		var l := Loot.make("ut_lampe_kaefig", "Käfiglampe", 0.6, 6)
		l.is_module = true
		l.position = mitte + Vector3(0.1, 0.0, 0.1)
		m.level.add_child(l)
		await _s(0.3)
		var vor := {}
		for x in Loot.all:
			vor[x.get_instance_id()] = true
		l.linear_velocity = Vector3(0.8, 0.3, 0.2)
		await _s(1.0)
		var weg1 := l.global_position.distance_to(mitte + Vector3(0.1, 0, 0.1))
		l.linear_velocity = Vector3(0.0, 0.0, 0.0)
		l.global_position = mitte
		await _s(0.2)
		await _schnitt(l)
		var stuecke := _stuecke(vor)
		for x in stuecke:
			x.apply_central_impulse(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * 0.3 * x.mass)
		var z0 := {}
		for x in stuecke:
			z0[x.get_instance_id()] = x.global_position
		await _s(3.0)
		var weit := 0.0
		for x in stuecke:
			if is_instance_valid(x):
				weit = maxf(weit, x.global_position.distance_to(z0[x.get_instance_id()]))
		print("Stufe %d (%s): angestossen 1 s -> %.2f m weit, %d Stuecke, davon im Rahmen %d, nach 3 s weiteste Drift %.2f m, Meldung drin=%s" % [stufe, ["aus", "traege", "voll"][stufe], weg1, stuecke.size(), stuecke.filter(func(x: Loot) -> bool: return is_instance_valid(x) and x.has_meta("stase")).size(), weit, box.get_meta("drin", 0)])
		for x in stuecke:
			if is_instance_valid(x):
				x.queue_free()
		if is_instance_valid(l):
			l.queue_free()
		await _s(0.3)
	print("Probelampen im Rahmen am Anfang: %d" % Loot.all.filter(func(x: Loot) -> bool: return x.id.begins_with("ut_lampe")).size())
	quit()

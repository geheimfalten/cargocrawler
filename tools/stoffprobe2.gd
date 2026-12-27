extends SceneTree
## Erde und Wasser: Erde zerbroeselt beim Schnitt, Tank laeuft aus, Blasen verschmelzen, Saugduese und Sichtrohr bringen Wasser ins Becken.
##   godot --headless --fixed-fps 60 --path . -s tools/stoffprobe2.gd -- ort=werftschiff
var m: Node
var L: Level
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
	await _s(0.3)


func _neu(id: String, kg: float, p: Vector3) -> Loot:
	var l := Loot.make(id, id, kg, 10)
	l.is_module = true
	l.position = p
	L.add_child(l)
	l.gravity_scale = 0.0
	return l


func _zahl(praefix: String) -> int:
	var n := 0
	for l in Loot.all:
		if is_instance_valid(l) and not l.is_queued_for_deletion() and l.id.begins_with(praefix):
			n += 1
	return n


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(1.0)
	L = m.level
	c = L.cutter
	var o: Vector3 = L.start + Vector3(0, 300, 0)
	# Erde
	var erde := _neu("ut_erdbrocken_gross", 20.0, o)
	await _s(0.5)
	print("Erde vor dem Schnitt: %d Stueck" % _zahl("ut_erd"))
	await _schnitt(erde)
	var nach := _zahl("ut_erd")
	await _s(3.0)
	print("Erde direkt nach dem Schnitt: %d, drei Sekunden spaeter: %d" % [nach, _zahl("ut_erd")])
	# Wasser
	var tank := _neu("ut_wassertank_sichtglas", 60.0, o + Vector3(10, 0, 0))
	await _s(0.5)
	tank.set_meta("pegel", 50.0)
	await _s(0.5)
	await _schnitt(tank)
	await _s(0.5)
	print("Wasserblasen nach dem Schnitt: %d (gross %d, klein %d), Tank-Pegel %.0f" % [_zahl("ut_wasserblase"), _zahl("ut_wasserblase_gross"), _zahl("ut_wasserblase_klein"), float(tank.get_meta("pegel", -1))])
	var becken := _neu("ut_auffangbecken", 10.0, o + Vector3(10, 0, 6))
	becken.freeze = true
	await _s(0.3)
	var gesamt := 0.0
	for l in Loot.all:
		if is_instance_valid(l) and l.id.begins_with("ut_wasserblase"):
			gesamt += float(l.get_meta("wasser", 0.0))
	print("Wasser in Blasen: %.0f Liter" % gesamt)
	# Blasen zum Becken schicken: sie sollen aufgenommen werden
	for l in Loot.all:
		if is_instance_valid(l) and l.id.begins_with("ut_wasserblase"):
			l.global_position = becken.global_position + Vector3(randf_range(-0.2, 0.2), 0.4, randf_range(-0.2, 0.2))
			l.linear_velocity = Vector3.ZERO
	await _s(2.0)
	print("Becken-Pegel %.0f Liter, uebrige Blasen %d" % [float(becken.get_meta("pegel", 0.0)), _zahl("ut_wasserblase")])
	# Verschmelzen
	var a := _neu("ut_wasserblase_klein", 4.0, o + Vector3(0, 6, 0))
	a.set_meta("wasser", 4.0)
	var b := _neu("ut_wasserblase_klein", 4.0, o + Vector3(0.2, 6, 0))
	b.set_meta("wasser", 4.0)
	var d := _neu("ut_wasserblase_klein", 4.0, o + Vector3(-0.2, 6, 0.1))
	d.set_meta("wasser", 4.0)
	await _s(1.0)
	print("3 kleine Blasen beruehrend: jetzt %d Blase(n), %d gross" % [_zahl("ut_wasserblase"), _zahl("ut_wasserblase_gross")])
	# Saugduese: Blase einsaugen, durch zwei Sichtrohre zum Becken
	for l in Loot.all.duplicate():
		if is_instance_valid(l) and l.id.begins_with("ut_wasserblase"):
			l.queue_free()
	await _s(0.3)
	var p0: Vector3 = o + Vector3(30, 0, 0)
	var bec2 := _neu("ut_auffangbecken", 10.0, p0 + Vector3(5.0, 0, 0))
	bec2.freeze = true
	for k in 2:
		var r := _neu("ut_sichtrohr_gerade", 3.0, p0 + Vector3(1.2 + 2.0 * k, 0, 0))
		r.freeze = true
	var duese := _neu("ut_saugduese", 1.0, p0 + Vector3(-0.1, 0, 0))
	duese.global_basis = Basis(Vector3.UP, -PI * 0.5)   # Spitze zeigt nach +X
	var bl := _neu("ut_wasserblase_klein", 4.0, p0 + Vector3(0.7, 0, 0))
	bl.set_meta("wasser", 4.0)
	Input.action_press("bedienen")
	var st: Node
	for n in L.get_children():
		if n.get_script() and String(n.get_script().resource_path).ends_with("stoffe.gd"):
			st = n
	for k in 90:
		st._saugen(duese, [bl] as Array[Loot], 1.0 / 60.0, st._ziele())
		await physics_frame
	Input.action_release("bedienen")
	print("Duese: Blase eingesaugt (uebrig %d), Fahrgaeste im Rohr: %d" % [_zahl("ut_wasserblase"), st._fahrgaeste.size()])
	await _s(5.0)
	print("Becken 2 Pegel %.0f Liter (soll 4)" % float(bec2.get_meta("pegel", 0.0)))
	quit()

extends SceneTree
## Erde zerbroeselt beim Schnitt. Wasser: tools/wasserprobe.gd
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
	quit()

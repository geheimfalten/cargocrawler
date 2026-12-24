extends SceneTree
## Fels um den Unterschlupf: grosser Asteroid mit einem Stollen nach +X, geschnitten mit dem Schneider des Spiels.
func _initialize() -> void:
	var s: Dictionary = await Slicer.soup(load("res://assets/meshes/%s.res" % Hideout.ROCK))
	for i in s.v.size():
		s.v[i] *= Hideout.ROCK_SCALE
	var r := 1.29
	var off := 1.5
	var c := [Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)]
	var ws := []
	for k in 4:
		var a: Vector2 = c[k]
		var b: Vector2 = c[(k + 1) % 4]
		ws.push_back(Slicer.wedge(Vector3(7 + off, a.x, a.y), Vector3(40, a.x, a.y), Vector3(40, b.x, b.y), Vector3(7 + off, b.x, b.y)))
	# zweiter Stollen nach +Z zum Crewtrakt (Mitte x = -6)
	var x0 := -6.0 + off
	for k in 4:
		var a: Vector2 = c[k]
		var b: Vector2 = c[(k + 1) % 4]
		ws.push_back(Slicer.wedge(Vector3(x0 + a.x, a.y, 7), Vector3(x0 + a.x, a.y, 40), Vector3(x0 + b.x, b.y, 40), Vector3(x0 + b.x, b.y, 7)))
	var pick := func(p: Vector3, _n: Array) -> int: return 1 if absf(p.y) < r and ((p.x > 7 + off and absf(p.z) < r) or (p.z > 7 and absf(p.x - x0) < r)) else 0
	var parts: Array = await Slicer.divide(s, ws, 2, pick, -1000.0, 0.0003)
	var m := Slicer.to_mesh(parts[0])
	ResourceSaver.save(m, "res://assets/meshes/basisfels.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(m.create_trimesh_shape(), "res://assets/meshes/basisfels_form.res", ResourceSaver.FLAG_COMPRESS)
	print("Fels: ", parts[0].v.size() / 3, " Dreiecke, herausgeschnitten ", parts[1].v.size() / 3)
	quit()

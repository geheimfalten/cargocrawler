extends SceneTree
## Backt grobe Schattennetze fuer die Monde. Nach tools/bake.gd -- monde aufrufen: godot --headless --path . -s proto/schattennetz.gd


func _initialize() -> void:
	for id in ["mo_grube", "mo_frost", "mo_hohl"]:
		var m: ArrayMesh = load("res://assets/meshes/%s.res" % id)
		var a := m.surface_get_arrays(0)
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", m.surface_get_format(0))
		im.generate_lods(60.0, 25.0, [])
		var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for k in im.get_surface_lod_count(0):
			var ix := im.get_surface_lod_indices(0, k)
			if ix.size() / 3 >= 9000 and ix.size() < best.size():
				best = ix
		var neu := []
		neu.resize(Mesh.ARRAY_MAX)
		# ein Stueck ins Gestein zurueckziehen, sonst ragt die grobe Form heraus und wirft Flecken. Punkte am selben Ort
		# muessen gemeinsam wandern, sonst reissen Luecken auf
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var mittel := {}
		for i in v.size():
			mittel[v[i]] = mittel.get(v[i], Vector3.ZERO) + n[i]
		var rein := PackedVector3Array()
		for i in v.size():
			rein.push_back(v[i] - (mittel[v[i]] as Vector3).normalized() * 0.45)
		neu[Mesh.ARRAY_VERTEX] = rein
		neu[Mesh.ARRAY_INDEX] = best
		var s := ArrayMesh.new()
		s.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, neu)
		ResourceSaver.save(s, "res://assets/meshes/%s_schatten.res" % id, ResourceSaver.FLAG_COMPRESS)
		print("schattennetz %s: %d statt %d Dreiecke" % [id, best.size() / 3, (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3])
	quit()

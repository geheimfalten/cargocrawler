extends SceneTree
## Dreht nach innen gestuelpte Koerper in gebackenen Modellen um. Der Schneider erkennt Material an der Aussenseite, ein
## umgestuelpter Koerper bliebe beim Schnitt hohl. Aufruf nach dem Backen: -s tools/bake_wenden.gd [-- id ...]
func _initialize() -> void:
	var ids: Array = OS.get_cmdline_user_args()
	if ids.is_empty():
		for f in DirAccess.get_files_at("res://assets/meshes"):
			if f.ends_with(".res") and not f.contains("_form"): ids.push_back(f.trim_suffix(".res"))
	var n := 0
	for id: String in ids:
		if wenden(id): n += 1
	print("%d Modelle umgestuelpt" % n)
	quit()

func wenden(id: String) -> bool:
	var pfad := "res://assets/meshes/%s.res" % id
	var m: ArrayMesh = load(pfad)
	if m == null or m.get_surface_count() != 1: return false
	var arr := m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	if arr[Mesh.ARRAY_INDEX] == null: return false
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var g := m.get_aabb().size.length()
	# zusammenhaengende Koerper ueber gleiche Orte finden
	var ids := {}
	var ort := PackedInt32Array()
	var par := PackedInt32Array()
	for p in v:
		var key := Vector3i((p / g * 40000.0).round())
		if not ids.has(key):
			ids[key] = par.size()
			par.push_back(par.size())
		ort.push_back(ids[key])
	var wurzel := func(a: int) -> int:
		while par[a] != a:
			par[a] = par[par[a]]
			a = par[a]
		return a
	for t in range(0, ix.size(), 3):
		for i in 2:
			var a: int = wurzel.call(ort[ix[t + i]])
			var b: int = wurzel.call(ort[ix[t + i + 1]])
			if a != b: par[a] = b
	var vol := {}
	var auf := {}
	var eins := {}
	for t in range(0, ix.size(), 3):
		var r: int = wurzel.call(ort[ix[t]])
		var a := v[ix[t]]
		var b := v[ix[t + 1]]
		var c := v[ix[t + 2]]
		vol[r] = vol.get(r, 0.0) + a.dot(c.cross(b)) / 6.0
		auf[r] = auf.get(r, Vector3.ZERO) + (b - a).cross(c - a)
		if not eins.has(r): eins[r] = t
	var falsch := {}
	for r: int in vol:
		if vol[r] > -1e-10 * g * g * g or (auf[r] as Vector3).length() > 1e-4 * g * g: continue
		# Hohlraum in einem anderen Koerper? Dann gehoert die Flaeche so.
		var t0: int = eins[r]
		var mitte := (v[ix[t0]] + v[ix[t0 + 1]] + v[ix[t0 + 2]]) / 3.0
		var dir := Vector3(0.137, 0.871, 0.472).normalized()
		var wind := 0
		for t in range(0, ix.size(), 3):
			if wurzel.call(ort[ix[t]]) == r: continue
			if Geometry3D.ray_intersects_triangle(mitte, dir, v[ix[t]], v[ix[t + 1]], v[ix[t + 2]]) != null:
				wind += 1 if (v[ix[t + 2]] - v[ix[t]]).cross(v[ix[t + 1]] - v[ix[t]]).dot(dir) > 0.0 else -1
		if wind <= 0: falsch[r] = true
	if falsch.is_empty(): return false
	var getan := {}
	for t in range(0, ix.size(), 3):
		if falsch.has(wurzel.call(ort[ix[t]])):
			var h := ix[t + 1]
			ix[t + 1] = ix[t + 2]
			ix[t + 2] = h
			for i in 3:
				if not getan.has(ix[t + i]):
					getan[ix[t + i]] = true
					var fn := (v[ix[t + 2]] - v[ix[t]]).cross(v[ix[t + 1]] - v[ix[t]])
					if nn[ix[t + i]].dot(fn) < 0.0: nn[ix[t + i]] = -nn[ix[t + i]]
	arr[Mesh.ARRAY_INDEX] = ix
	arr[Mesh.ARRAY_NORMAL] = nn
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, null, "", m.surface_get_format(0) & ~Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	im.generate_lods(60.0, 25.0, [])
	ResourceSaver.save(im.get_mesh(), pfad, ResourceSaver.FLAG_COMPRESS)
	print("  %s: %d Koerper gewendet" % [id, falsch.size()])
	return true

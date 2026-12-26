extends SceneTree
## Schneidet jedes Modell in fuenf Ebenen mit dem echten Schneider und schreibt Netz und Stuecke fuer tools/modellnaht.py.
##   godot --headless --path . -s tools/modellnaht.gd -- [0/3] [Modell ...]     Ausgabe: .tmp/modelle/NAME.bin
var c := Cutter.new()
var teil := 0
var von := 1
var ziel := "modelle"

func _initialize() -> void:
	await process_frame
	var ids := []
	for a in OS.get_cmdline_user_args():
		if a.contains("/"):
			teil = int(a.get_slice("/", 0))
			von = int(a.get_slice("/", 1))
		elif a == "ohne": Brocken.aus = true
		elif a.begins_with("ziel="): ziel = a.trim_prefix("ziel=")
		else: ids.push_back(a)
	if ids.is_empty():
		for f in DirAccess.get_files_at("res://assets/meshes"):
			if f.ends_with(".res") and not f.contains("_form") and not f.ends_with("_schatten.res"): ids.push_back(f.trim_suffix(".res"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp/" + ziel))
	for k in ids.size():
		if k % von == teil: await modell(ids[k])
		if k % 60 == 0: print("... ", k)
	c.free()
	print("fertig")
	quit()

func modell(id: String) -> void:
	var m: Mesh = load("res://assets/meshes/%s.res" % id)
	var raw := []
	for k in m.get_surface_count(): raw.push_back(m.surface_get_arrays(k))
	var b := m.get_aabb()
	var f := FileAccess.open("res://.tmp/%s/%s.bin" % [ziel, id], FileAccess.WRITE)
	_netz(f, (await Slicer.soup_of(raw)).v)
	var e: Array[Vector3] = [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	var lang := b.get_longest_axis_index()
	var mitte := b.get_center() + b.size * 0.013
	for q: Array in [[e[lang], 0.0], [e[lang], 0.27], [e[(lang + 1) % 3], 0.0], [e[(lang + 2) % 3], 0.0], [Vector3(0.6, 0.5, -0.62).normalized(), 0.0]]:
		var n: Vector3 = q[0]
		var s := await _schneiden(m, raw, b, mitte + n * b.size[lang] * q[1], n)
		f.store_32(s.parts.size())
		for p: Dictionary in s.parts:
			var v: PackedVector3Array = p.v
			if p.has("center"):
				for i in v.size(): v[i] += p.center
			_netz(f, v)

func _netz(f: FileAccess, v: PackedVector3Array) -> void:
	f.store_32(v.size())
	f.store_buffer(v.to_byte_array())

func _schneiden(m: Mesh, raw: Array, b: AABB, at: Vector3, n: Vector3) -> Cutter.Solid:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	root.add_child(mi)
	var s := Cutter.Solid.new()
	s.node = mi
	s.mi = mi
	s.size = b.get_longest_axis_size()
	s.fine = clampf(s.size / 0.14, 24.0, 48.0)
	c.tick += 5
	var d := n.cross(Vector3.UP if absf(n.y) < 0.8 else Vector3.RIGHT).normalized()
	var z := n.cross(d)
	var r := b.size.length() * 0.75
	var vor := []
	for k in 27:
		var o := at + z * lerpf(-r, r, k / 26.0)
		c.tick += 1
		c._mark(s, o - d * r, o + d * r, vor)
		vor = [o - d * r, o + d * r]
	c._commit(s)
	s.raw = raw
	var ws := s.fresh.duplicate()
	s.fresh = []
	var t0 := Time.get_ticks_msec()
	await Cutter._calc(s, ws, ws.duplicate(), 0.0, Vector3.ONE, false, null, true)
	print("ms %s %d %s" % [m.resource_path.get_file(), Time.get_ticks_msec() - t0, s.parts[0].get("zeiten", "") if s.parts.size() else ""])
	mi.queue_free()
	return s

extends SceneTree
## Hoehlt die Aussenmodelle der Schiffe aus (world/ship_plans.gd) und backt sie als x_<schiff>_<teil>.res.
## Aufruf: -s tools/bake_schiffe.gd -- [schiff ...]
func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var ids := OS.get_cmdline_user_args()
	for id: String in (ids if ids.size() else PackedStringArray(ShipPlans.ALL)):
		for q: Array in ShipPlans.of(id).teile:
			var raw := ShipPlans.kit(id, q[0]).commit()
			var lang := raw.get_aabb().get_longest_axis_size()
			var huelle: Dictionary = await Slicer.soup(raw)
			var name_ := "x_%s_%s" % [id, q[0]]
			var weg := 0
			# Raum fuer Raum: ueberlappen sich zwei Kaesten, trifft der zweite so auf fertige Waende
			for b: AABB in ShipPlans.hollow(id):
				b = await _ruecken(huelle, b, lang)
				var parts := _hoehlen(huelle, b)
				if parts[1].v.is_empty():
					continue
				huelle = parts[0]
				weg += parts[1].v.size() / 3
				if name_ == "x_kreuz_deck": # die Serviceklappe wird zum Lukendeckel
					var two := _hoehlen(parts[1], AABB(Vector3(-3, 0.885, -3), Vector3.ONE * 6.0))
					if two[1].v.size():
						save("x_kreuz_klappe", two[1])
						print("x_kreuz_klappe: %d Dreiecke" % (two[1].v.size() / 3))
			save(name_, huelle)
			print("%s: %d Dreiecke, ausgehoehlt %d" % [name_, huelle.v.size() / 3, weg])
	print("fertig in %d ms" % (Time.get_ticks_msec() - t0))
	quit()

## Waende, die genau in einer Flaeche des Modells liegen, ein Stueck danebenruecken.
func _ruecken(s: Dictionary, b: AABB, lang: float) -> AABB:
	s.erase("ecken")
	for a in 3:
		var e := Vector3.ZERO
		e[a] = 1.0
		var lage := []
		for k in 2:
			var w := {"n": e, "d": b.position[a] + b.size[a] * k, "q": [], "box": AABB()}
			await Slicer.ruecken(s, w, [], lang)
			lage.push_back(w.d)
		b.position[a] = lage[0]
		b.size[a] = lage[1] - lage[0]
	return b

## [Rest, Inhalt des Kastens], beide geschlossen. Die neuen Flaechen sind der Querschnitt des Materials an der Kastenwand.
func _hoehlen(s: Dictionary, b: AABB) -> Array:
	var out := []
	for k in 2:
		out.push_back({"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "uv2": PackedVector2Array()})
	var ws := _waende(b)
	var v: PackedVector3Array = s.v
	for t in range(0, v.size(), 3):
		var tri := [Slicer._corner(s, t), Slicer._corner(s, t + 1), Slicer._corner(s, t + 2)]
		var nah := b.grow(0.001).intersects(AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2]))
		for f: Array in (Slicer._shatter(tri, ws, 0.00001) if nah else [tri]):
			var o: Dictionary = out[1 if nah and b.has_point((f[0][0] + f[1][0] + f[2][0]) / 3.0) else 0]
			for x: Array in f:
				o.v.push_back(x[0])
				o.n.push_back(x[1])
				o.c.push_back(x[2])
				o.uv.push_back(x[3])
				o.uv2.push_back(x[4])
	for w: Dictionary in ws:
		var n: Vector3 = w.n
		var d: float = w.d
		var ux := MeshKit.basis_y(n).x
		var uy := n.cross(ux)
		var seg := []
		for t in range(0, v.size(), 3): # Umriss des Materials, Material links
			var p := PackedVector2Array()
			for i in 3:
				var a := v[t + i]
				var c := v[t + (i + 1) % 3]
				var sa := n.dot(a) - d
				var sc := n.dot(c) - d
				if (sa > 0.0) != (sc > 0.0):
					var x := a.lerp(c, sa / (sa - sc)) if sa > 0.0 else c.lerp(a, sc / (sc - sa))
					p.push_back(Vector2(ux.dot(x), uy.dot(x)))
			if p.size() == 2:
				var fn := (v[t + 2] - v[t]).cross(v[t + 1] - v[t])
				seg.push_back([p[1], p[0]] if (p[1] - p[0]).cross(Vector2(ux.dot(fn), uy.dot(fn))) > 0.0 else [p[0], p[1]])
		var rand := PackedVector2Array()
		for q: Vector3 in w.q:
			rand.push_back(Vector2(ux.dot(q), uy.dot(q)))
		var aussen := signf(n.dot((w.q[0] + w.q[2]) * 0.5 - b.get_center()))
		for z: Array in Slicer.fill(seg, 0.0001, true):
			for poly: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array(z), rand):
				for i in range(1, poly.size() - 1):
					for k in 2:
						Slicer._cap_tri(out[k], n * d, ux, uy, poly[0], poly[i], poly[i + 1], n * aussen * (1.0 if k else -1.0), -1000.0)
	return out

func _waende(b: AABB) -> Array:
	var ws := []
	for a in 3:
		var u := (a + 1) % 3
		var v := (a + 2) % 3
		for s in 2:
			var c := []
			for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var p := b.position
				p[a] += b.size[a] * s
				p[u] += b.size[u] * q.x
				p[v] += b.size[v] * q.y
				c.push_back(p)
			ws.push_back(Slicer.wedge(c[0], c[1], c[2], c[3]))
	return ws

func save(name_: String, p: Dictionary) -> void:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p.v
	a[Mesh.ARRAY_NORMAL] = p.n
	a[Mesh.ARRAY_COLOR] = p.c
	a[Mesh.ARRAY_TEX_UV] = p.uv
	a[Mesh.ARRAY_TEX_UV2] = p.uv2
	var st := SurfaceTool.new()
	st.create_from_arrays(a)
	st.index()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
	im.generate_lods(60.0, 25.0, [])
	ResourceSaver.save(im.get_mesh(), "res://assets/meshes/%s.res" % name_, ResourceSaver.FLAG_COMPRESS)

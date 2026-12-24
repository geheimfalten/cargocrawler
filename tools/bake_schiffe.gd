extends SceneTree
## Hoehlt die Aussenmodelle der Schiffe aus (world/ship_plans.gd) und backt sie als x_<schiff>_<teil>.res.
## Aufruf: -s tools/bake_schiffe.gd -- [schiff ...]
func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var ids := OS.get_cmdline_user_args()
	for id: String in (ids if ids.size() else PackedStringArray(ShipPlans.ALL)):
		var boxes := ShipPlans.hollow(id)
		var ws := []
		for b in boxes:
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
		var pick := func(p: Vector3, _n: Array) -> int:
			for b in boxes:
				if b.has_point(p): return 1
			return 0
		for q: Array in ShipPlans.of(id).teile:
			var k := ShipPlans.kit(id, q[0])
			var raw := k.commit()
			var all: Dictionary = await Slicer.soup(raw)
			var parts: Array = await Slicer.divide(all, ws, 2, pick, -1000.0, 0.00005)
			var name_ := "x_%s_%s" % [id, q[0]]
			save(name_, parts[0])
			var rest: Dictionary = parts[1]
			print("%s: %d Dreiecke, ausgehoehlt %d" % [name_, parts[0].v.size() / 3, rest.v.size() / 3])
			if id == "kreuz" and q[0] == "deck": # die Serviceklappe wird zum Lukendeckel
				var lid := []
				var y := 0.885
				lid.push_back(Slicer.wedge(Vector3(-3, y, -3), Vector3(3, y, -3), Vector3(3, y, 3), Vector3(-3, y, 3)))
				var two: Array = await Slicer.divide(rest, lid, 2, func(p: Vector3, _n: Array) -> int: return 1 if p.y > y else 0, -1000.0, 0.00005)
				save("x_kreuz_klappe", two[1])
				print("x_kreuz_klappe: %d Dreiecke" % (two[1].v.size() / 3))
	print("fertig in %d ms" % (Time.get_ticks_msec() - t0))
	quit()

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

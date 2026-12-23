extends SceneTree
## Netz-Schneider ohne Welt: jedes Modell in zufaelligen Winkeln durchtrennen. -s tools/test_cut.gd -- id [id ...]
func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	var bad := 0
	for id in OS.get_cmdline_user_args():
		rng.seed = hash(id)
		var s: Dictionary = await Slicer.soup(load("res://assets/meshes/%s.res" % id))
		var t0 := Time.get_ticks_msec()
		var g0: Dictionary = await Slicer.lattice(s.v)
		var tl := Time.get_ticks_msec() - t0
		var whole := Slicer.volume(s.v)
		var line := ""
		for k in 5:
			var g := g0.duplicate(true)
			var n := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
			var b := MeshKit.basis_y(n)
			var r: float = g.box.size.length()
			var c: Vector3 = g.box.get_center() + n * rng.randf_range(-0.12, 0.12) * g.box.get_shortest_axis_size()
			var w := Slicer.wedge(c - b.x * r - b.z * r, c + b.x * r - b.z * r, c + b.x * r + b.z * r, c - b.x * r + b.z * r)
			t0 = Time.get_ticks_msec()
			await Slicer.sever(g, [w])
			var parts: Array = await Slicer.cut_solid(s, g, [w], 0.0)
			var ms := Time.get_ticks_msec() - t0
			var vol := 0.0
			var wrong := 0
			for p in parts:
				vol += Slicer.volume(p.v)
				# jedes Teil muss ganz auf einer Seite liegen
				var hi := -INF
				var lo := INF
				for q in p.v:
					var d: float = (w.n as Vector3).dot(q) - w.d
					hi = maxf(hi, d)
					lo = minf(lo, d)
				if hi > r * 0.004 and lo < -r * 0.004: wrong += 1
			var err := absf(vol / whole - 1.0) * 100.0
			if parts.size() < 2 or wrong or err > 6.0: bad += 1
			line += " | %d Teile %d ms Vol %.1f%%%s" % [parts.size(), ms, err, " GEMISCHT %d" % wrong if wrong else ""]
		# halber Schnitt: darf nichts abtrennen. V-Schnitt: zwei Keile loesen eine Ecke heraus
		var bx: AABB = g0.box
		var m := bx.get_center()
		var L := bx.size.length()
		var ax := bx.get_longest_axis()
		var bb := MeshKit.basis_y(ax)
		var g1 := g0.duplicate(true)
		var h := Slicer.wedge(m - bb.x * L - bb.z * L, m + bb.x * L - bb.z * L, m + bb.x * L - bb.z * 0.0, m - bb.x * L)
		await Slicer.sever(g1, [h])
		var half: int = (await Slicer.cut_solid(s, g1, [h], 0.0)).size()
		var g2 := g0.duplicate(true)
		var up := bb.z * L
		var w1 := Slicer.wedge(m - bb.x * L, m + bb.x * L, m + bb.x * L + up + ax * L * 0.45, m - bb.x * L + up + ax * L * 0.45)
		var w2 := Slicer.wedge(m - bb.x * L, m + bb.x * L, m + bb.x * L + up - ax * L * 0.45, m - bb.x * L + up - ax * L * 0.45)
		await Slicer.sever(g2, [w1, w2])
		var vp: Array = await Slicer.cut_solid(s, g2, [w1, w2], 0.0)
		var vv := 0.0
		for q in vp: vv += Slicer.volume(q.v)
		line += " || halb %d, V-Schnitt %d Teile Vol %.1f%%" % [half, vp.size(), absf(vv / whole - 1.0) * 100.0]
		print("%s: %d Dreiecke, %d Zellen, Gitter %d ms%s" % [id, s.v.size() / 3, g0.p.size(), tl, line])
	print("AUFFAELLIG: ", bad)
	quit()

extends SceneTree
## Doppelwand am Netz selbst gerechnet, ohne Spielwelt:   godot --headless --path . -s tools/verbund.gd
## Doppelwand: zwei Platten mit 15 cm Luft, in die vordere wird ein Quadrat gestanzt, der Strahl endet im Hohlraum. Es muss
## herausfallen, die hintere Platte bleibt heil. Mit Steg dazwischen ebenso, ausser der Steg steht im Quadrat.
func _initialize() -> void:
	await process_frame
	for q: Array in [["Doppelwand 15 cm", 0.15, []], ["Doppelwand 15 cm, Stege aussen", 0.15, [-0.9, 0.9]], ["Doppelwand 15 cm, Steg im Quadrat", 0.15, [0.0]], ["Doppelwand 2 cm", 0.02, []]]:
		var k := MeshKit.new()
		k.box(Vector3(2, 2, 0.04), 0.0, Vector3(0, 0, 0))
		k.box(Vector3(2, 2, 0.04), 0.0, Vector3(0, 0, -0.04 - q[1]))
		for x: float in q[2]: k.box(Vector3(0.05, 1.9, q[1] + 0.02), 0.0, Vector3(x, 0, -0.02 - q[1] * 0.5))
		var a := 0.3
		var r := await _stanzen(k.commit(), 0.5, -0.02 - minf(q[1] * 0.5, 0.05), a)
		print("  %s: %d Stuecke, Kern %s" % [q[0], r.size(), str(r.map(func(p: Dictionary) -> Vector3: return (p.box as AABB).size.snapped(Vector3.ONE * 0.01)))])
	quit()

func _stanzen(m: Mesh, z0: float, z1: float, a: float) -> Array:
	var s := Cutter.Solid.new()
	s.size = m.get_aabb().get_longest_axis_size()
	s.fine = 24.0
	s.raw = [m.surface_get_arrays(0)]
	var poly := PackedVector2Array([Vector2(-a, -a), Vector2(a, -a), Vector2(a, a), Vector2(-a, a)])
	var k := {"lage": Transform3D.IDENTITY, "auge": Vector3(0, 0, 3), "z0": z0, "z1": z1, "poly": poly, "rahmen": Wall._box(poly), "keile": []}
	for i in 4:
		var w := Slicer.wedge(Cutter._im_kegel(k, poly[i], z0), Cutter._im_kegel(k, poly[i], z1), Cutter._im_kegel(k, poly[(i + 1) % 4], z1), Cutter._im_kegel(k, poly[(i + 1) % 4], z0))
		w["neu"] = true
		k.keile.push_back(w)
	await Cutter._calc(s, [], [], 0.0, Vector3.ONE, false, null, true, [k])
	return s.parts

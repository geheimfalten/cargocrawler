extends SceneTree
## Modelle: Flaechen gleicher Richtung, verschiedener Farbe, naeher als 2.5 mm uebereinander (Z-Flimmern)
##   godot --headless --path . -s tools/flimmerprobe.gd -- MODELL ...
const NAH := 0.0025


func _initialize() -> void:
	for id in OS.get_cmdline_user_args():
		var a := (load("res://assets/meshes/%s.res" % id) as Mesh).surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var f: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size()))
		var nach := {}
		for t in range(0, ix.size(), 3):
			var p := v[ix[t]]
			var q := v[ix[t + 1]]
			var r := v[ix[t + 2]]
			var n := (r - p).cross(q - p)
			if n.length() < 2e-5:
				continue
			n = n.normalized()
			var k := Vector3i((n * 20.0).round())
			if not nach.has(k):
				nach[k] = []
			nach[k].push_back([p, q, r, n, f[ix[t]], n.dot(p)])
		var bild := {}
		for k: Vector3i in nach:
			var l: Array = nach[k]
			for i in l.size():
				for j in range(i + 1, l.size()):
					var x: Array = l[i]
					var y: Array = l[j]
					if absf(x[5] - y[5]) > NAH or (x[3] as Vector3).dot(y[3]) < 0.9995 or (x[4] as Color).is_equal_approx(y[4]):
						continue
					var u := (x[3] as Vector3).cross(Vector3.UP if absf(x[3].y) < 0.9 else Vector3.RIGHT).normalized()
					var w := u.cross(x[3])
					var flach := func(z: Array) -> PackedVector2Array: return PackedVector2Array([Vector2(u.dot(z[0]), w.dot(z[0])), Vector2(u.dot(z[1]), w.dot(z[1])), Vector2(u.dot(z[2]), w.dot(z[2]))])
					for s: PackedVector2Array in Geometry2D.intersect_polygons(flach.call(x), flach.call(y)):
						var fl := 0.0
						for e in s.size():
							fl += s[e].cross(s[(e + 1) % s.size()])
						fl = absf(fl) * 5000.0 # cm2
						if fl > 0.05:
							var key := "%s  %s / %s" % [Vector3(k).normalized().snapped(Vector3.ONE * 0.1), (x[4] as Color).to_html(false), (y[4] as Color).to_html(false)]
							var alt: Array = bild.get(key, [0.0, 0.0, Vector3.ZERO])
							bild[key] = [alt[0] + fl, maxf(alt[1], absf(x[5] - y[5]) * 1000.0), u * s[0].x + w * s[0].y + (x[3] as Vector3) * float(x[5])]
		var ges := 0.0
		for key: String in bild:
			ges += bild[key][0]
		print("%s: %.1f cm2" % [id, ges])
		var namen := bild.keys()
		namen.sort_custom(func(m: String, o: String) -> bool: return bild[m][0] > bild[o][0])
		for key: String in namen.slice(0, 12):
			print("    %.1f cm2, %.2f mm  %s  bei %s" % [bild[key][0], bild[key][1], key, (bild[key][2] as Vector3).snapped(Vector3.ONE * 0.001)])
	quit()

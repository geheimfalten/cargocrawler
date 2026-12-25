extends SceneTree
## Rueckt die Anschluesse aus data/module.json auf die Oberflaeche ihrer Modelle: Strahl von aussen gegen die Anschlussrichtung.
func _initialize() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	var schlecht := 0
	for name_: String in d:
		if not ResourceLoader.exists("res://assets/meshes/%s.res" % d[name_].modell):
			print("  noch nicht gebacken: %s (%s)" % [name_, d[name_].modell])
			continue
		var m: Mesh = load("res://assets/meshes/%s.res" % d[name_].modell)
		var f := m.get_faces()
		for a: String in d[name_].anschluesse:
			var q: Dictionary = d[name_].anschluesse[a]
			var p := Vector3(q.p[0], q.p[1], q.p[2])
			var n := Vector3(q.n[0], q.n[1], q.n[2])
			var best := INF
			var von := p + n * 0.5
			for i in range(0, f.size(), 3):
				var h: Variant = Geometry3D.ray_intersects_triangle(von, -n, f[i], f[i + 1], f[i + 2])
				if h != null:
					best = minf(best, von.distance_to(h))
			if q.has("fest"):
				continue
			var weg := best - 0.5
			if best == INF or weg > 0.45:
				schlecht += 1
				print("  daneben: %s.%s %s" % [name_, a, "" if best == INF else "%.2f m" % weg])
				continue
			p = (von - n * best).snapped(Vector3.ONE * 0.001)
			q.p = [p.x, p.y, p.z]
	var w := FileAccess.open("res://data/module.json", FileAccess.WRITE)
	w.store_string(JSON.stringify(d, " ", false))
	print("%d Modularten, %d Anschluesse daneben" % [d.size(), schlecht])
	quit()

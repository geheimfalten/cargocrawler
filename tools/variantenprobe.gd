extends SceneTree
## Passt eine Modulvariante wirklich an die Stelle des Standardmodells?
##   godot --headless --path . -s tools/variantenprobe.gd -- models/var_LINIE.gd [weitere ...]
## Prueft: Aussenmass, jeder Anschluss liegt auf der Oberflaeche und ist frei, jeder Haltepunkt liegt am Koerper, nichts schwebt frei,
## Faecher der Akkubank leer, Bildschirm des Rechners frei.
var bad := 0
var arten: Dictionary
var masse: Dictionary


func say(ok: bool, id: String, t: String) -> void:
	if not ok:
		bad += 1
		print("  FEHLER %s: %s" % [id, t])


func _initialize() -> void:
	arten = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	masse = JSON.parse_string(FileAccess.get_file_as_string("res://data/masse.json"))
	for datei in OS.get_cmdline_user_args():
		var s: GDScript = load("res://" + datei)
		if s == null or not s.can_instantiate():
			say(false, datei, "laedt nicht")
			continue
		for id: String in s.ids():
			var b0 := bad
			pruefe(id, id.substr(id.find("_") + 1), s.build(id))
			if bad == b0:
				print("  ok     ", id)
	print("== %d Fehler" % bad)
	quit(1 if bad else 0)


func v(q: Array) -> Vector3:
	return Vector3(q[0], q[1], q[2])


func pruefe(id: String, art: String, k: MeshKit) -> void:
	if not arten.has(art) or k == null or k.tri_count() == 0:
		say(false, id, "unbekannte Art oder leer")
		return
	var m := k.commit()
	var f := m.get_faces()
	var a: Dictionary = arten[art]
	var gross := v(masse[a.modell][1])
	var b := m.get_aabb()
	for x: String in a.anschluesse: # Stutzen duerfen bis zu ihrer Dichtflaeche reichen
		gross = gross.max(v(a.anschluesse[x].p).abs() * 2.0)
	var ueber := (b.position.abs().max(b.end.abs()) - gross * 0.5)
	say(maxf(ueber.x, maxf(ueber.y, ueber.z)) < 0.03, id, "ragt %.2f / %.2f / %.2f m ueber das Aussenmass" % [ueber.x, ueber.y, ueber.z])
	say(k.tri_count() >= 1200 and k.tri_count() <= 18000, id, "%d Dreiecke" % k.tri_count())
	for x: String in a.anschluesse:
		var p := v(a.anschluesse[x].p)
		var n := v(a.anschluesse[x].n)
		var r := 0.05 if a.anschluesse[x].art == "kabel" else 0.1
		var u := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		var w := n.cross(u)
		var d := weg(f, p + n * 0.6, -n)
		say(absf(d - 0.6) < 0.006, id, "Anschluss %s: Oberflaeche %.0f mm daneben" % [x, (0.6 - d) * 1000.0])
		for z in 6: # Platz fuer Flansch und Stecker
			var o := p + n * 0.45 + (u * cos(TAU * z / 6.0) + w * sin(TAU * z / 6.0)) * r
			if weg(f, o, -n) < 0.43:
				say(false, id, "Anschluss %s ist verdeckt" % x)
				break
	for h: Array in a.halter:
		var nah := naechster(f, v(h))
		say(nah < 0.12, id, "Haltepunkt %s: Koerper %.2f m entfernt" % [str(v(h)), nah])
	var lose := inseln(f)
	say(lose[0] == 0, id, "%d Teile schweben frei, groesstes bei %s" % [lose[0], lose[1]])
	if a.has("faecher"):
		for q: Array in a.faecher.p:
			for o: Vector3 in [Vector3.ZERO, Vector3(0.24, 0.18, 0), Vector3(-0.24, 0.18, 0), Vector3(0.24, -0.18, 0), Vector3(-0.24, -0.18, 0)]:
				if weg(f, v(q) + o + Vector3(0, 0, -1.0), Vector3.BACK) < 1.1:
					say(false, id, "Fach bei x %.1f ist nicht frei" % q[0])
					break
	if art == "steuercomputer":
		var tief := []
		for o: Vector2 in [Vector2.ZERO, Vector2(0.24, 0.16), Vector2(-0.24, 0.16), Vector2(0.24, -0.16), Vector2(-0.24, -0.16)]:
			tief.push_back(weg(f, Vector3(-0.22 + o.x, 0.49 + o.y, -1.036), Vector3.BACK))
		say(tief.min() > 0.985 and tief.max() < 1.03, id, "Glas nicht eben oder verdeckt: %s" % str(tief))


func weg(f: PackedVector3Array, o: Vector3, d: Vector3) -> float:
	var best := INF
	for i in range(0, f.size(), 3):
		var h: Variant = Geometry3D.ray_intersects_triangle(o, d, f[i], f[i + 1], f[i + 2])
		if h != null:
			best = minf(best, (h as Vector3).distance_to(o))
	return best


func naechster(f: PackedVector3Array, p: Vector3) -> float:
	var best := INF
	for i in range(0, f.size(), 3):
		best = minf(best, zum_dreieck(p, f[i], f[i + 1], f[i + 2]))
	return best


static func zum_dreieck(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var n := (b - a).cross(c - a)
	if n.length_squared() > 1e-14:
		n = n.normalized()
		var q := p - n * n.dot(p - a)
		if (b - a).cross(q - a).dot(n) >= 0 and (c - b).cross(q - b).dot(n) >= 0 and (a - c).cross(q - c).dot(n) >= 0:
			return absf(n.dot(p - a))
	var d := INF
	for e: Array in [[a, b], [b, c], [c, a]]:
		d = minf(d, p.distance_to(Geometry3D.get_closest_point_to_segment(p, e[0], e[1])))
	return d


## Zusammenhaengende Koerper finden und schauen, welche keinen anderen beruehren: [Zahl, Ort des groessten]
func inseln(f: PackedVector3Array) -> Array:
	var nr := {}
	var eltern := []
	var wurzel := func(i: int) -> int:
		while eltern[i] != i:
			eltern[i] = eltern[eltern[i]]
			i = eltern[i]
		return i
	var ecke := PackedInt32Array()
	for p in f:
		var key := Vector3i((p * 5000.0).round())
		if not nr.has(key):
			nr[key] = eltern.size()
			eltern.push_back(eltern.size())
		ecke.push_back(nr[key])
	for i in range(0, f.size(), 3):
		for j in 2:
			var x: int = wurzel.call(ecke[i])
			var y: int = wurzel.call(ecke[i + j + 1])
			eltern[x] = y
	var teile := {}
	for i in range(0, f.size(), 3):
		var w: int = wurzel.call(ecke[i])
		if not teile.has(w):
			teile[w] = [AABB(f[i], Vector3.ZERO), []]
		for j in 3:
			teile[w][0] = (teile[w][0] as AABB).expand(f[i + j])
		(teile[w][1] as Array).push_back(i)
	var alle := teile.values()
	var gruppe := []
	for i in alle.size():
		gruppe.push_back(i)
	var finde := func(i: int) -> int:
		while gruppe[i] != i:
			i = gruppe[i]
		return i
	for i in alle.size():
		for j in i:
			if finde.call(i) != finde.call(j) and (alle[i][0] as AABB).grow(0.002).intersects((alle[j][0] as AABB).grow(0.002)) and beruehrt(f, alle[i][1], alle[j][1], alle[i][0], alle[j][0]):
				gruppe[finde.call(i)] = finde.call(j)
	var zahl := {}
	for i in alle.size():
		var g: int = finde.call(i)
		zahl[g] = zahl.get(g, 0.0) + (alle[i][0] as AABB).size.length()
	var haupt := 0
	for g: int in zahl:
		if zahl[g] > zahl.get(haupt, 0.0):
			haupt = g
	var gr := 0.0
	var ort := ""
	for i in alle.size():
		if finde.call(i) != haupt and (alle[i][0] as AABB).size.length() > gr:
			gr = (alle[i][0] as AABB).size.length()
			ort = "%s, %.2f m gross" % [str((alle[i][0] as AABB).get_center().snapped(Vector3.ONE * 0.01)), gr]
	return [zahl.size() - 1, ort]


## Stecken zwei Koerper ineinander? Kante des einen schneidet ein Dreieck des anderen, oder eine Ecke liegt hoechstens 3 mm daneben.
func beruehrt(f: PackedVector3Array, a: Array, b: Array, ka: AABB, kb: AABB) -> bool:
	var gemein := ka.grow(0.004).intersection(kb.grow(0.004))
	for q: Array in [[a, b], [b, a]]:
		var nah: Array = (q[1] as Array).filter(func(i: int) -> bool: return AABB(f[i], Vector3.ZERO).expand(f[i + 1]).expand(f[i + 2]).grow(0.001).intersects(gemein))
		for i: int in q[0]:
			if not AABB(f[i], Vector3.ZERO).expand(f[i + 1]).expand(f[i + 2]).grow(0.001).intersects(gemein):
				continue
			for e in 3:
				var o := f[i + e]
				var z := f[i + (e + 1) % 3]
				for t: int in nah:
					if Geometry3D.segment_intersects_triangle(o, z, f[t], f[t + 1], f[t + 2]) != null:
						return true
					if gemein.has_point(o) and zum_dreieck(o, f[t], f[t + 1], f[t + 2]) < 0.003:
						return true
	# eine Ecke im Innern des anderen (auch wenn alle Kanten genau durch Dreieckskanten laufen)
	for q: Array in [[a, b, kb], [b, a, ka]]:
		for i: int in q[0]:
			for e in 3:
				if (q[2] as AABB).has_point(f[i + e]) and drin(f, q[1], f[i + e]):
					return true
	return false


func drin(f: PackedVector3Array, t: Array, p: Vector3) -> bool:
	var n := 0
	for i: int in t:
		if Geometry3D.ray_intersects_triangle(p, Vector3(0.577, 0.601, 0.553).normalized(), f[i], f[i + 1], f[i + 2]) != null:
			n += 1
	return n % 2 == 1

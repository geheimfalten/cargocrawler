extends RefCounted
## Haengt ein Modell zusammen? Im Spiel haelt nur, was sich beruehrt (MODELL_VORGABEN.md, Abschnitt Zusammenhalt).
## Beim Backen rueckt schliessen() Teile, die knapp in der Luft schweben, an ihren Nachbarn heran. Was weiter weg ist, meldet es:
## das ist ein Fehler im Modell, oder es sind wirklich zwei getrennte Dinge.

const NAH := 0.02                ## m: bis hierhin wird zugeschoben, bei grossen Modellen bis 1 % der Laenge
const RAND := 0.002              ## m: so weit steckt es danach ineinander


## arrays: eine Netzoberflaeche. Liefert [arrays, Meldungen, zugeschobene Teile].
static func schliessen(arrays: Array) -> Array:
	var p: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(p.size()))
	var box := AABB(p[idx[0]], Vector3.ZERO)
	for i in idx:
		box = box.expand(p[i])
	var lang := box.get_longest_axis_size()
	var weit := maxf(NAH, lang * 0.01)
	var gerueckt := 0
	var fern := {}
	for runde in 60:
		var v := PackedVector3Array()
		for i in idx:
			v.push_back(p[i])
		var q: Array = await Brocken.gruppen(v, lang)
		var g: PackedInt32Array = q[0]
		var getan := false
		for k in range(1, q[1] as int):
			var mein := PackedInt32Array()
			var andere := PackedInt32Array()
			var kasten := AABB()
			for t in g.size():
				if g[t] == k:
					var d := AABB(v[t * 3], Vector3.ZERO).expand(v[t * 3 + 1]).expand(v[t * 3 + 2])
					kasten = d if mein.is_empty() else kasten.merge(d)
					mein.push_back(t * 3)
			for t in g.size():
				if g[t] != k and kasten.grow(weit * 1.5).intersects(AABB(v[t * 3], Vector3.ZERO).expand(v[t * 3 + 1]).expand(v[t * 3 + 2])):
					andere.push_back(t * 3)
			var weg := _luecke(v, mein, andere, weit)
			if weg == Vector3.INF:
				fern[kasten.get_center().snapped(Vector3.ONE * 0.01)] = kasten.get_longest_axis_size()
				continue
			var da := {}
			for t in mein:
				for i in 3:
					da[idx[t + i]] = true
			for i: int in da:
				p[i] += weg + weg.normalized() * RAND
			gerueckt += 1
			getan = true
			break # danach neu gruppieren
		if not getan:
			break
	arrays[Mesh.ARRAY_VERTEX] = p
	var meldung := []
	for m: Vector3 in fern:
		meldung.push_back("schwebt: Teil von %.2f m bei %s, mehr als %.0f mm Luft" % [fern[m], m, weit * 1000.0])
	return [arrays, meldung, gerueckt]


## Kuerzester Weg von den Dreiecken a zu den Dreiecken b, INF wenn weiter als weit
static func _luecke(v: PackedVector3Array, a: PackedInt32Array, b: PackedInt32Array, weit: float) -> Vector3:
	var best := weit
	var weg := Vector3.INF
	var kb: Array[AABB] = []
	for t in b:
		kb.push_back(AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2]))
	for t in a:
		var ka := AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2]).grow(best)
		for k in b.size():
			if not ka.intersects(kb[k]):
				continue
			for i in 3:
				for j in 3:
					var q := Geometry3D.get_closest_points_between_segments(v[t + i], v[t + (i + 1) % 3], v[b[k] + j], v[b[k] + (j + 1) % 3])
					var d := q[1] - q[0]
					if d.length() < best and d.length() > 1e-6:
						best = d.length()
						weg = d
				for r: Array in [[v[t + i], b[k], 1.0], [v[b[k] + i], t, -1.0]]: # Ecke ueber Flaeche
					var o: int = r[1]
					var n := (v[o + 1] - v[o]).cross(v[o + 2] - v[o]).normalized()
					var h := ((r[0] as Vector3) - v[o]).dot(n)
					if absf(h) < best and absf(h) > 1e-6 and Brocken._ueber(r[0], v[o], v[o + 1], v[o + 2], best):
						best = absf(h)
						weg = -n * h * (r[2] as float)
	return weg

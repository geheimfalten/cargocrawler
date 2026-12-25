extends RefCounted
## Mondgelaende in Schollen. Jede ist ein geschlossener Koerper: oben das feine Gelaende, an den Seiten und unten Fels.
## So muss ein Schnitt nur eine Scholle rechnen, und beim Anflug entsteht der Mond Stueck fuer Stueck.

const TIEF := 16.0             ## so weit reichen die Schollen eines vollen Mondes hinunter, darunter liegt der Kern


## netz -> {v, n, c, uv, uv2, ecken, stuecke: [Dreiecke je Scholle], innen}
static func teilen(netz: ArrayMesh, m: Dictionary) -> Dictionary:
	var a := netz.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var q := {"v": v, "n": a[Mesh.ARRAY_NORMAL], "c": a[Mesh.ARRAY_COLOR], "uv": a[Mesh.ARRAY_TEX_UV], "uv2": a[Mesh.ARRAY_TEX_UV2], "ix": ix, "mitte": (m.r + m.hohl) * 0.5 if m.hohl > 0.0 else 0.0}
	# gleiche Orte bekommen dieselbe Nummer, das Netz hat an Kanten mehrere Punkte
	var nr := {}
	var ecken := PackedInt32Array()
	ecken.resize(v.size())
	for i in v.size():
		if not nr.has(v[i]):
			nr[v[i]] = nr.size()
		ecken[i] = nr[v[i]]
	q["ecken"] = ecken
	var richtungen := _richtungen()
	var fach := {} # grobe Richtung -> Scholle, spart das Suchen
	var stuecke := []
	for k in richtungen.size():
		stuecke.push_back(PackedInt32Array())
	for t in ix.size() / 3:
		var d := (v[ix[t * 3]] + v[ix[t * 3 + 1]] + v[ix[t * 3 + 2]]).normalized()
		var key := Vector3i((d * 40.0).round())
		if not fach.has(key):
			var best := 0
			var bw := -2.0
			var kd := Vector3(key).normalized()
			for k in richtungen.size():
				var w := kd.dot(richtungen[k])
				if w > bw:
					bw = w
					best = k
			fach[key] = best
		var liste: PackedInt32Array = stuecke[fach[key]]
		liste.push_back(t)
		stuecke[fach[key]] = liste
	q["stuecke"] = stuecke
	return q


## 80 gleichmaessig verteilte Richtungen.
static func _richtungen() -> PackedVector3Array:
	var out := PackedVector3Array()
	for k in 80:
		var y := 1.0 - (k + 0.5) / 40.0
		var w := k * PI * (3.0 - sqrt(5.0))
		out.push_back(Vector3(cos(w) * sqrt(1.0 - y * y), y, sin(w) * sqrt(1.0 - y * y)))
	return out


## Geschlossener Koerper aus diesen Dreiecken. Felder wie bei ArrayMesh.
static func koerper(q: Dictionary, dreiecke: PackedInt32Array) -> Array:
	var v: PackedVector3Array = q.v
	var ix: PackedInt32Array = q.ix
	var ecken: PackedInt32Array = q.ecken
	var ov := PackedVector3Array()
	var on := PackedVector3Array()
	var oc := PackedColorArray()
	var ou := PackedVector2Array()
	var ow := PackedVector2Array()
	var oi := PackedInt32Array()
	var neu := {}
	var kanten := {}
	var summe := Vector3.ZERO
	for t in dreiecke:
		for k in 3:
			var i := ix[t * 3 + k]
			if not neu.has(i):
				neu[i] = ov.size()
				ov.push_back(v[i])
				on.push_back((q.n as PackedVector3Array)[i])
				oc.push_back((q.c as PackedColorArray)[i])
				ou.push_back((q.uv as PackedVector2Array)[i])
				ow.push_back((q.uv2 as PackedVector2Array)[i])
			oi.push_back(neu[i])
			summe += v[i]
			var j := ix[t * 3 + (k + 1) % 3]
			var hin := Vector2i(ecken[i], ecken[j])
			var her := Vector2i(hin.y, hin.x)
			if kanten.has(her):
				kanten.erase(her)
			else:
				kanten[hin] = Vector2i(i, j)
	var unten: float = q.mitte if q.mitte > 0.0 else TIEF
	var c := summe.normalized() * unten
	var dazu := func(p0: Vector3, p1: Vector3, p2: Vector3, farbe: Color) -> void:
		var n := (p2 - p0).cross(p1 - p0)
		if n.length_squared() < 1e-9:
			return
		n = n.normalized()
		for p: Vector3 in [p0, p1, p2]:
			oi.push_back(ov.size())
			ov.push_back(p)
			on.push_back(n)
			oc.push_back(farbe)
			ou.push_back(Vector2.ZERO)
			ow.push_back(Vector2(0.0, 0.92))
	for e: Vector2i in kanten.values():
		var a := v[e.x]
		var b := v[e.y]
		var a2 := a.normalized() * unten
		var b2 := b.normalized() * unten
		var f: Color = (q.c as PackedColorArray)[e.x].darkened(0.35)
		dazu.call(b, a, a2, f)
		dazu.call(b, a2, b2, f)
		if q.mitte == 0.0:
			dazu.call(b2, a2, c, f)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = ov
	out[Mesh.ARRAY_NORMAL] = on
	out[Mesh.ARRAY_COLOR] = oc
	out[Mesh.ARRAY_TEX_UV] = ou
	out[Mesh.ARRAY_TEX_UV2] = ow
	out[Mesh.ARRAY_INDEX] = oi
	return out


static func netz(felder: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	return m


static func flaechen(felder: Array) -> PackedVector3Array:
	var v: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
	var out := PackedVector3Array()
	for i in (felder[Mesh.ARRAY_INDEX] as PackedInt32Array):
		out.push_back(v[i])
	return out

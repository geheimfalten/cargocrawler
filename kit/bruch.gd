class_name Bruch
extends RefCounted
## Kantige Koerper aus Ebenen: schneiden, in Zellen zerlegen, in ein MeshKit legen. Ein Koerper ist eine Liste ebener Vielecke
## und (fast) konvex. Benutzt von models/eissplitter.gd und models/eisasteroid.gd.


## Wuerfel mit halber Kante h als Ausgangskoerper
static func block(h: float) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	for ax in 3:
		for s: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[ax] = s * h
			var u := Vector3.ZERO
			u[(ax + 1) % 3] = h
			var v := Vector3.ZERO
			v[(ax + 2) % 3] = h
			out.push_back(PackedVector3Array([n - u - v, n + u - v, n + u + v, n - u + v]))
	return out


## Behaelt, was hinter der Ebene liegt (n * p <= d), und verschliesst die Schnittflaeche.
static func schnitt(koerper: Array[PackedVector3Array], n: Vector3, d: float) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	var rand := PackedVector3Array()
	for f in koerper:
		var neu := PackedVector3Array()
		for i in f.size():
			var a := f[i]
			var b := f[(i + 1) % f.size()]
			var da := n.dot(a) - d
			var db := n.dot(b) - d
			if da <= 0.0:
				neu.push_back(a)
			if (da < 0.0 and db > 0.0) or (da > 0.0 and db < 0.0):
				var p := a.lerp(b, da / (da - db))
				neu.push_back(p)
				rand.push_back(p)
			elif da == 0.0:
				rand.push_back(a)
		if neu.size() >= 3:
			out.push_back(neu)
	if rand.size() < 3:
		return out
	var m := Vector3.ZERO
	for p in rand:
		m += p
	m /= rand.size()
	var x := n.cross(Vector3.RIGHT if absf(n.x) < 0.8 else Vector3.UP).normalized()
	var y := n.cross(x)
	var sort := Array(rand)
	sort.sort_custom(func(a: Vector3, b: Vector3) -> bool: return atan2((a - m).dot(y), (a - m).dot(x)) < atan2((b - m).dot(y), (b - m).dot(x)))
	var deckel := PackedVector3Array()
	for p: Vector3 in sort: # jeder Punkt kommt von zwei Nachbarflaechen
		if deckel.is_empty() or deckel[-1].distance_squared_to(p) > 1e-10:
			deckel.push_back(p)
	if deckel.size() > 2 and deckel[0].distance_squared_to(deckel[-1]) < 1e-10:
		deckel.remove_at(deckel.size() - 1)
	if deckel.size() >= 3:
		out.push_back(deckel)
	return out


## Zerlegt in Zellen um die Keime: jede behaelt, was ihr naeher liegt als allen anderen. Zusammen ergeben sie wieder das Ganze.
static func zerlegen(koerper: Array[PackedVector3Array], keime: PackedVector3Array) -> Array:
	var out := []
	for i in keime.size():
		var k := koerper
		for j in keime.size():
			if i != j and k.size():
				var n := (keime[j] - keime[i]).normalized()
				k = schnitt(k, n, n.dot((keime[i] + keime[j]) * 0.5))
		if k.size() >= 4:
			out.push_back(k)
	return out


## [Schwerpunkt, Rauminhalt]
static func masse(koerper: Array[PackedVector3Array]) -> Array:
	var innen := Vector3.ZERO
	var z := 0
	for f in koerper:
		for p in f:
			innen += p
			z += 1
	innen /= maxi(z, 1)
	var v := 0.0
	var m := Vector3.ZERO
	for f in koerper:
		for i in range(1, f.size() - 1):
			var t := absf((f[0] - innen).dot((f[i] - innen).cross(f[i + 1] - innen))) / 6.0
			v += t
			m += (innen + f[0] + f[i] + f[i + 1]) * 0.25 * t
	return [m / v if v > 0.0 else innen, v]


## Legt den Koerper mit harten Kanten in das Netz. um: dieser Punkt kommt in den Ursprung
static func ablegen(k: MeshKit, koerper: Array[PackedVector3Array], um := Vector3.ZERO) -> void:
	var innen: Vector3 = masse(koerper)[0]
	for f in koerper:
		var idx := PackedInt32Array()
		var pts := PackedVector3Array()
		var n := Vector3.ZERO
		for i in range(1, f.size() - 1):
			n += (f[i + 1] - f[0]).cross(f[i] - f[0])
		var aussen := n.dot(f[0] - innen) > 0.0
		for p in f:
			pts.push_back(p - um)
		for i in range(1, f.size() - 1):
			if (f[i + 1] - f[0]).cross(f[i] - f[0]).length_squared() > 1e-14:
				idx.append_array([0, i, i + 1] if aussen else [0, i + 1, i])
		if idx.size():
			k.raw(pts, idx, 8.0)

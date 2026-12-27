extends RefCounted
## Grosser Eisasteroid, angelehnt an ein Dodekaeder: zwoelf leicht schiefe Fuenfecke mit gefasten Kanten, abgebrochene Ecken,
## Wachstumsstufen auf den Flaechen und sechseckige Kristalle, die aus ihm herauswachsen. Etwa 28 m, im Orbit auf drei Viertel verkleinert.

const HELL := Color("cfe6ee")
const BLAU := Color("a9cfde")


static func ids() -> PackedStringArray:
	return ["asteroid_eis"] # asteroid_: bake.gd gibt ihm eine genaue Kollisionsform


static func build(_id: String) -> MeshKit:
	var k := MeshKit.new()
	var w := RandomNumberGenerator.new()
	w.seed = 808
	var ebenen := []
	var kern := Bruch.block(30.0)
	for q in _richtungen():
		var n := (q * Vector3(1.0, 0.94, 1.05) + _zufall(w) * 0.07).normalized()
		var d := 10.0 * w.randf_range(0.93, 1.07) * (1.0 + 0.1 * absf(n.y))
		kern = Bruch.schnitt(kern, n, d)
		ebenen.push_back([n, d])
	# Fasen: jede Kante zwischen zwei Nachbarflaechen, verschieden breit
	var roh := kern
	for i in 12:
		for j in range(i + 1, 12):
			var n: Vector3 = ebenen[i][0] + ebenen[j][0]
			if (ebenen[i][0] as Vector3).dot(ebenen[j][0]) > 0.2:
				n = n.normalized()
				kern = Bruch.schnitt(kern, n, _weit(roh, n) - w.randf_range(0.3, 0.75))
	# Ecken: ein paar sind grob abgebrochen
	for i in 9:
		var ecke: Vector3 = roh[(i * 5) % roh.size()][i % 3].normalized()
		var n := (ecke + _zufall(w) * 0.3).normalized()
		kern = Bruch.schnitt(kern, n, _weit(kern, n) * w.randf_range(0.88, 0.96))
	k.mat(HELL, 0.0, 0.9)
	Bruch.ablegen(k, kern)
	# Wachstumsstufen: duenne schiefe Platten auf den Hauptflaechen, nach oben kleiner
	for i in ebenen.size():
		var n: Vector3 = ebenen[i][0]
		var auf := _weit(kern, n)
		var quer := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		var hoch := n.cross(quer)
		var mitte := n * auf + quer * w.randf_range(-1.6, 1.6) + hoch * w.randf_range(-1.6, 1.6)
		var gross := w.randf_range(2.6, 4.2)
		for z in 1 + i % 3:
			var p := Bruch.block(9.0)
			p = Bruch.schnitt(p, Vector3.UP, 0.75)
			p = Bruch.schnitt(p, Vector3.DOWN, 1.4)
			var ecken := 5 + (i + z) % 3
			var dreh := w.randf() * TAU
			for s in ecken:
				var a := dreh + TAU * s / ecken + w.randf_range(-0.2, 0.2)
				p = Bruch.schnitt(p, Vector3(cos(a), w.randf_range(0.25, 0.7), sin(a)).normalized(), gross * w.randf_range(0.7, 1.0))
			var lage := Transform3D(Basis(quer, n, hoch), mitte + n * (0.7 * z))
			k.mat(BLAU.lerp(HELL, 0.35 + 0.3 * z), 0.0, 0.9)
			Bruch.ablegen(k, _bewegt(p, lage))
			gross *= 0.62
			mitte += (quer * w.randf_range(-1, 1) + hoch * w.randf_range(-1, 1)) * 0.6
	# Kleinere Kristalle wachsen schraeg aus Flaechen und Kanten
	for i in 16:
		var n := _zufall(w).normalized()
		var r := w.randf_range(1.6, 3.2) if i > 2 else w.randf_range(3.8, 4.8)
		var q := _kristall(w, r)
		var auf := _strahl(kern, n)
		var b := MeshKit.basis_y((n + _zufall(w) * 0.6).normalized())
		k.mat(BLAU.lerp(HELL, w.randf()), 0.0, 0.9)
		Bruch.ablegen(k, _bewegt(q, Transform3D(b, n * (auf + r * 0.22))))
	return k.recenter()


## Die zwoelf Flaechen eines Dodekaeders
static func _richtungen() -> PackedVector3Array:
	var g := (1.0 + sqrt(5.0)) * 0.5
	var out := PackedVector3Array()
	for a: float in [-1.0, 1.0]:
		for b: float in [-g, g]:
			out.append_array([Vector3(0, a, b).normalized(), Vector3(a, b, 0).normalized(), Vector3(b, 0, a).normalized()])
	return out


## Sechseckiger Kristall mit gefasten Kanten und schiefer sechsflaechiger Spitze nach +Y, r ist seine halbe Laenge
static func _kristall(w: RandomNumberGenerator, r: float) -> Array[PackedVector3Array]:
	var dick := r * w.randf_range(0.36, 0.52)
	var k := Bruch.block(r)
	for i in 6:
		var a := TAU * i / 6.0
		k = Bruch.schnitt(k, Vector3(cos(a), 0, sin(a)), dick * w.randf_range(0.88, 1.08))
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var n := Vector3(cos(a), 0, sin(a))
		k = Bruch.schnitt(k, n, _weit(k, n) - dick * 0.07)
	for i in 6:
		var a := TAU * i / 6.0
		var n := Vector3(cos(a), 0.85, sin(a)).normalized()
		k = Bruch.schnitt(k, n, n.y * r * w.randf_range(0.86, 1.0))
	return k


static func _zufall(w: RandomNumberGenerator) -> Vector3:
	return Vector3(w.randf_range(-1, 1), w.randf_range(-1, 1), w.randf_range(-1, 1))


static func _weit(k: Array[PackedVector3Array], n: Vector3) -> float:
	var d := -INF
	for f in k:
		for p in f:
			d = maxf(d, n.dot(p))
	return d


## So weit reicht der konvexe Koerper vom Ursprung in Richtung n
static func _strahl(k: Array[PackedVector3Array], n: Vector3) -> float:
	var weit := INF
	for f in k:
		var e := (f[1] - f[0]).cross(f[2] - f[0]).normalized()
		var x := e.dot(n)
		if absf(x) > 1e-4 and e.dot(f[0]) / x > 0.0:
			weit = minf(weit, e.dot(f[0]) / x)
	return weit


static func _bewegt(k: Array[PackedVector3Array], x: Transform3D) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	for f in k:
		out.push_back(x * f)
	return out

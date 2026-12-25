extends RefCounted
## Himmelskoerper mit gemeinsam unterteiltem Ikosaeder.
## Alle Oberflaechenfarben liegen direkt an den Stuetzpunkten.
## Die Urspruenge bleiben im jeweiligen Koerperzentrum.


static func ids() -> PackedStringArray:
	return [
		"hk_felsmond",
		"hk_eismond",
		"hk_vulkanmond",
		"hk_wuestenplanet",
		"hk_ozeanplanet",
		"hk_glutplanet",
		"hk_eisriese",
		"hk_ringplanet",
		"hk_ring",
		"hk_zwerg"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"hk_felsmond": _felsmond(k)
		"hk_eismond": _eismond(k)
		"hk_vulkanmond": _vulkanmond(k)
		"hk_wuestenplanet": _wuestenplanet(k)
		"hk_ozeanplanet": _ozeanplanet(k)
		"hk_glutplanet": _glutplanet(k)
		"hk_eisriese": _eisriese(k)
		"hk_ringplanet": _ringplanet(k)
		"hk_ring": _ring(k)
		"hk_zwerg": _zwerg(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsames Kugelnetz
# ---------------------------------------------------------------------------

class Kugel:
	var richtungen := PackedVector3Array()
	var indices := PackedInt32Array()
	var hoehen := PackedFloat32Array()
	var farben := PackedColorArray()
	var gross := PackedFloat32Array()
	var mittel := PackedFloat32Array()
	var fein := PackedFloat32Array()
	var korn := PackedFloat32Array()


static func _mitte(a: int, b: int, punkte: PackedVector3Array, kanten: Dictionary) -> int:
	var key: int = (mini(a, b) << 16) | maxi(a, b)
	if kanten.has(key):
		return int(kanten[key])
	var idx: int = punkte.size()
	punkte.push_back((punkte[a] + punkte[b]).normalized())
	kanten[key] = idx
	return idx


static func _ikosaeder() -> Kugel:
	var s := Kugel.new()
	var g: float = (1.0 + sqrt(5.0)) * 0.5
	s.richtungen = PackedVector3Array([
		Vector3(-1, g, 0), Vector3(1, g, 0),
		Vector3(-1, -g, 0), Vector3(1, -g, 0),
		Vector3(0, -1, g), Vector3(0, 1, g),
		Vector3(0, -1, -g), Vector3(0, 1, -g),
		Vector3(g, 0, -1), Vector3(g, 0, 1),
		Vector3(-g, 0, -1), Vector3(-g, 0, 1)
	])
	for i: int in s.richtungen.size():
		s.richtungen[i] = s.richtungen[i].normalized()

	# Uhrzeigersinn von aussen, entsprechend MeshKit.raw().
	s.indices = PackedInt32Array([
		0, 5, 11, 0, 1, 5, 0, 7, 1, 0, 10, 7, 0, 11, 10,
		1, 9, 5, 5, 4, 11, 11, 2, 10, 10, 6, 7, 7, 8, 1,
		3, 4, 9, 3, 2, 4, 3, 6, 2, 3, 8, 6, 3, 9, 8,
		4, 5, 9, 2, 11, 4, 6, 10, 2, 8, 7, 6, 9, 1, 8
	])

	for stufe: int in 5:
		var kanten: Dictionary = {}
		var neu := PackedInt32Array()
		neu.resize(s.indices.size() * 4)
		var j: int = 0
		for t: int in range(0, s.indices.size(), 3):
			var a: int = s.indices[t]
			var b: int = s.indices[t + 1]
			var c: int = s.indices[t + 2]
			var ab: int = _mitte(a, b, s.richtungen, kanten)
			var bc: int = _mitte(b, c, s.richtungen, kanten)
			var ca: int = _mitte(c, a, s.richtungen, kanten)
			neu[j] = a
			neu[j + 1] = ab
			neu[j + 2] = ca
			neu[j + 3] = b
			neu[j + 4] = bc
			neu[j + 5] = ab
			neu[j + 6] = c
			neu[j + 7] = ca
			neu[j + 8] = bc
			neu[j + 9] = ab
			neu[j + 10] = bc
			neu[j + 11] = ca
			j += 12
		s.indices = neu

	var n: int = s.richtungen.size()
	s.hoehen.resize(n)
	s.farben.resize(n)
	s.gross.resize(n)
	s.mittel.resize(n)
	s.fein.resize(n)
	s.korn.resize(n)
	return s


static func _rauschen(saat: int, frequenz: float, oktaven: int = 1) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = saat
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = frequenz
	if oktaven > 1:
		n.fractal_type = FastNoiseLite.FRACTAL_FBM
		n.fractal_octaves = oktaven
		n.fractal_lacunarity = 2.08
		n.fractal_gain = 0.49
	else:
		n.fractal_type = FastNoiseLite.FRACTAL_NONE
	return n


static func _zellen(saat: int, frequenz: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = saat
	n.noise_type = FastNoiseLite.TYPE_CELLULAR
	n.frequency = frequenz
	n.fractal_type = FastNoiseLite.FRACTAL_NONE
	n.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
	n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	n.cellular_jitter = 0.94
	return n


static func _basis(saat: int, frequenz: float = 1.65) -> Kugel:
	var s := _ikosaeder()
	var a := _rauschen(saat, frequenz, 3)
	var b := _rauschen(saat + 127, 5.8, 3)
	var c := _rauschen(saat + 379, 15.5, 2)
	var d := _rauschen(saat + 811, 36.0)
	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		s.gross[i] = a.get_noise_3dv(p)
		s.mittel[i] = b.get_noise_3dv(p)
		s.fein[i] = c.get_noise_3dv(p)
		s.korn[i] = d.get_noise_3dv(p)
	return s


static func _fertig(k: MeshKit, s: Kugel, achsen: Vector3 = Vector3.ONE, limit: float = 0.0299) -> void:
	var punkte := PackedVector3Array()
	punkte.resize(s.richtungen.size())
	for i: int in punkte.size():
		var h: float = clampf(s.hoehen[i], -limit, limit)
		punkte[i] = s.richtungen[i] * achsen * (1.0 + h)
	k.mat(Color("ffffff"), 0.0, 0.83)
	k.raw(punkte, s.indices, 60.0, s.farben)


static func _ton(c: Color, faktor: float) -> Color:
	return Color(
		clampf(c.r * faktor, 0.0, 1.0),
		clampf(c.g * faktor, 0.0, 1.0),
		clampf(c.b * faktor, 0.0, 1.0),
		1.0
	)


static func _glocke(x: float, breite: float) -> float:
	var u: float = x / breite
	return exp(-u * u)


static func _richtung(laenge: float, breite: float) -> Vector3:
	var lon: float = deg_to_rad(laenge)
	var lat: float = deg_to_rad(breite)
	return Vector3(sin(lon) * cos(lat), sin(lat), -cos(lon) * cos(lat))


static func _zufallsrichtung(rng: RandomNumberGenerator) -> Vector3:
	var y: float = rng.randf_range(-1.0, 1.0)
	var a: float = rng.randf_range(0.0, TAU)
	var r: float = sqrt(maxf(0.0, 1.0 - y * y))
	return Vector3(r * cos(a), y, r * sin(a))


# ---------------------------------------------------------------------------
# Einschlaege, Calderen und Auswurfmaterial
# ---------------------------------------------------------------------------

static func _krater(s: Kugel, mitte: Vector3, radius: float, tiefe: float,
		bodenfarbe: Color, wallfarbe: Color, deckung: float,
		zentralberg: float = 0.0, unruhe: float = 0.045) -> void:
	var reichweite: float = radius * 1.62
	var grenze: float = 1.0 - 0.5 * reichweite * reichweite
	var inv: float = 1.0 / radius
	for i: int in s.richtungen.size():
		var dotwert: float = s.richtungen[i].dot(mitte)
		if dotwert < grenze:
			continue
		var d: float = sqrt(maxf(0.0, 2.0 - 2.0 * dotwert)) * inv
		d *= 1.0 + unruhe * (s.mittel[i] + 0.45 * s.fein[i])
		var schale: float = 1.0 - smoothstep(0.35, 1.01, d)
		var wall: float = _glocke(d - 1.0, 0.185)
		var auswurf: float = _glocke(d - 1.13, 0.32)
		var berg: float = _glocke(d, 0.205) * zentralberg
		var relief: float = -schale + wall * 0.48 + berg
		s.hoehen[i] += tiefe * relief
		var c: Color = s.farben[i]
		c = c.lerp(bodenfarbe, clampf(schale * deckung, 0.0, 1.0))
		c = c.lerp(wallfarbe, clampf((wall * 0.83 + auswurf * 0.18) * deckung, 0.0, 1.0))
		c = c.lerp(wallfarbe, clampf(berg * 0.75, 0.0, 1.0))
		s.farben[i] = _ton(c, 1.0 + 0.055 * s.korn[i] * (schale + wall))


static func _strahlen(s: Kugel, mitte: Vector3, radius: float, phase: float) -> void:
	var basis: Basis = MeshKit.basis_y(mitte)
	var hell := Color("eee9d9")
	var grenze: float = cos(0.77)
	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var dp: float = p.dot(mitte)
		if dp < grenze:
			continue
		var d: float = sqrt(maxf(0.0, 2.0 - 2.0 * dp))
		var winkel: float = atan2(p.dot(basis.z), p.dot(basis.x))
		winkel += 0.032 * s.mittel[i] + 0.013 * s.fein[i]
		var a: float = maxf(0.0, cos(11.0 * winkel + phase + 0.8 * sin(3.0 * winkel)))
		var b: float = maxf(0.0, cos(19.0 * winkel - phase + 1.4 * sin(5.0 * winkel)))
		var strahl: float = pow(a, 9.0) * 0.85 + pow(b, 15.0) * 0.44
		var laenge: float = 0.52 + 0.13 * sin(7.0 * winkel + phase) + 0.08 * cos(4.0 * winkel)
		var abfall: float = 1.0 - smoothstep(radius, laenge + 0.09, d)
		var staub: float = 0.32 * _glocke(d - radius, radius * 0.9)
		var maske: float = smoothstep(radius * 0.65, radius, d)
		var f: float = (strahl * abfall + staub) * maske
		f *= 0.83 + 0.25 * s.fein[i] + 0.12 * s.korn[i]
		s.farben[i] = s.farben[i].lerp(hell, clampf(f, 0.0, 0.93))


# ---------------------------------------------------------------------------
# Felsmond
# ---------------------------------------------------------------------------

static func _felsmond(k: MeshKit) -> void:
	var s := _basis(41207, 1.95)
	var becken_a: Vector3 = _richtung(-24.0, 18.0)
	var becken_b: Vector3 = _richtung(13.0, 32.0)
	var becken_c: Vector3 = _richtung(28.0, -4.0)
	var becken_d: Vector3 = _richtung(-45.0, -13.0)
	var hoch := Color("b8b5ae")
	var tief := Color("77777a")
	var basalt := Color("494c54")
	var lava := Color("666970")

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var feld: float = maxf(p.dot(becken_a) - 0.868, p.dot(becken_b) - 0.933)
		feld = maxf(feld, p.dot(becken_c) - 0.942)
		feld = maxf(feld, p.dot(becken_d) - 0.963)
		feld += 0.052 * a + 0.028 * b + 0.009 * c
		var mare: float = smoothstep(-0.013, 0.012, feld)
		var rand: float = _glocke(feld, 0.022)
		var farbe: Color = tief.lerp(hoch, clampf(0.61 + 0.64 * a + 0.32 * b, 0.0, 1.0))
		var ebene: Color = basalt.lerp(lava, clampf(0.45 + 0.8 * b + 0.27 * c, 0.0, 1.0))
		farbe = farbe.lerp(ebene, mare)
		farbe = farbe.lerp(Color("c2bdb2"), 0.18 * rand)
		s.farben[i] = _ton(farbe, 1.0 + 0.105 * c + 0.095 * d)
		var rau: float = 0.011 * a + 0.007 * b + 0.004 * c + 0.0025 * d
		s.hoehen[i] = lerpf(rau, -0.006 + 0.002 * b + 0.001 * c, mare) + 0.003 * rand

	var rng := RandomNumberGenerator.new()
	rng.seed = 738291
	for j: int in 158:
		var m: Vector3 = _zufallsrichtung(rng)
		var r: float = 0.041 + 0.116 * pow(rng.randf(), 2.65)
		if m.dot(becken_a) > 0.89 and j % 3 != 0:
			continue
		var tiefe: float = clampf(r * 0.145, 0.006, 0.020)
		var frische: float = rng.randf_range(0.34, 0.78)
		_krater(s, m, r, tiefe, Color("55565a"), Color("d0cbc0"),
			frische, 0.27 if r > 0.105 else 0.0, 0.085)

	var jung_a: Vector3 = _richtung(9.0, -30.0)
	var jung_b: Vector3 = _richtung(-51.0, 39.0)
	_strahlen(s, jung_a, 0.112, 0.37)
	_strahlen(s, jung_b, 0.084, 2.19)
	_krater(s, jung_a, 0.112, 0.022, Color("77777b"), Color("f5f0e2"), 0.98, 0.44)
	_krater(s, jung_b, 0.084, 0.017, Color("838184"), Color("f3eee1"), 0.97, 0.29)
	_fertig(k, s)


# ---------------------------------------------------------------------------
# Eismond
# ---------------------------------------------------------------------------

static func _eismond(k: MeshKit) -> void:
	var s := _basis(92351, 1.45)
	var zellen := _zellen(92379, 2.45)
	var neben := _zellen(92441, 5.15)
	var verzug := _rauschen(92613, 2.0, 3)
	var eis := Color("eef3ed")
	var blau := Color("a8c9da")
	var frost := Color("fbfcf4")
	var rost := Color("873f2d")
	var mineral := Color("bc7352")

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var q: Vector3 = p + Vector3(
			verzug.get_noise_3dv(p),
			verzug.get_noise_3dv(p + Vector3(3.7, 1.4, 0.0)),
			verzug.get_noise_3dv(p + Vector3(0.0, 5.2, 2.1))
		) * 0.095
		var spalt: float = absf(zellen.get_noise_3dv(q) + 1.0)
		var klein: float = absf(neben.get_noise_3dv(q) + 1.0)
		var haupt: float = 1.0 - smoothstep(0.011, 0.090, spalt)
		var ader: float = (1.0 - smoothstep(0.005, 0.071, klein)) * smoothstep(-0.33, 0.28, a + 0.5 * b)
		var linie: float = absf(p.y * 0.84 + p.x * 0.38 + p.z * 0.31 + 0.095 * a + 0.025 * b)
		var bogen: float = 1.0 - smoothstep(0.004, 0.027, linie)
		var riss: float = maxf(haupt, maxf(ader * 0.73, bogen))
		var saum: float = _glocke(spalt - 0.12, 0.065)
		var pol: float = smoothstep(0.68, 0.87, p.y + 0.062 * b + 0.026 * c)
		var farbe: Color = blau.lerp(eis, clampf(0.62 + 0.74 * a + 0.35 * b, 0.0, 1.0))
		farbe = farbe.lerp(Color("d0e4eb"), saum * 0.55)
		farbe = farbe.lerp(frost, pol * 0.94)
		var oxid: Color = mineral.lerp(rost, clampf(0.48 + 0.72 * b + 0.28 * c, 0.0, 1.0))
		farbe = farbe.lerp(oxid, clampf(riss * (0.95 - 0.60 * pol), 0.0, 1.0))
		s.farben[i] = _ton(farbe, 1.0 + 0.037 * c + 0.028 * d)
		s.hoehen[i] = 0.003 * a + 0.0014 * b + 0.0007 * c
		s.hoehen[i] += 0.0018 * saum - 0.0045 * riss + 0.002 * pol

	var rng := RandomNumberGenerator.new()
	rng.seed = 89513
	for j: int in 9:
		var m: Vector3 = _zufallsrichtung(rng)
		var r: float = rng.randf_range(0.048, 0.104)
		_krater(s, m, r, r * 0.085, Color("99b8c8"), Color("fcfff8"), 0.72, 0.13)
	_fertig(k, s)


# ---------------------------------------------------------------------------
# Vulkanmond
# ---------------------------------------------------------------------------

static func _vulkanmond(k: MeshKit) -> void:
	var s := _basis(55903, 1.83)
	var strom := _rauschen(56011, 2.65, 2)
	var gelb := Color("e6c844")
	var ocker := Color("b47928")
	var schwefel := Color("f1dd74")
	var asche := Color("302927")
	var basalt := Color("181819")
	var glut := Color("ff7a20")
	var herd_a: Vector3 = _richtung(-22.0, 13.0)
	var herd_b: Vector3 = _richtung(41.0, -28.0)
	var basis_a: Basis = MeshKit.basis_y(herd_a)
	var basis_b: Basis = MeshKit.basis_y(herd_b)

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var farbe: Color = ocker.lerp(gelb, smoothstep(-0.42, 0.21, a + 0.41 * b))
		farbe = farbe.lerp(schwefel, smoothstep(0.18, 0.60, b + 0.32 * c) * 0.78)
		var decke: float = smoothstep(0.19, 0.46, -a + 0.47 * b + 0.20 * c)
		farbe = farbe.lerp(asche, decke * 0.91)

		var q: Vector3 = p + Vector3(b, a, c * 0.5) * 0.073
		var kanal: float = absf(strom.get_noise_3dv(q) + 0.12 * b)
		var alt: float = (1.0 - smoothstep(0.018, 0.105, kanal)) * smoothstep(-0.44, 0.22, b - 0.4 * a)
		var u: float = p.dot(basis_a.x)
		var v: float = p.dot(basis_a.z)
		var weg_a: float = absf(v - 0.17 * sin(5.1 * u) - 0.032 * b - 0.015 * c)
		var fluss_a: float = (1.0 - smoothstep(0.013, 0.052, weg_a))
		fluss_a *= smoothstep(-0.055, 0.055, u) * (1.0 - smoothstep(0.57, 0.79, u))
		fluss_a *= smoothstep(0.34, 0.68, p.dot(herd_a))
		u = p.dot(basis_b.x)
		v = p.dot(basis_b.z)
		var weg_b: float = absf(u + 0.11 * sin(7.5 * v) + 0.049 * b + 0.019 * c)
		var fluss_b: float = (1.0 - smoothstep(0.011, 0.048, weg_b))
		fluss_b *= smoothstep(-0.05, 0.05, v) * (1.0 - smoothstep(0.39, 0.64, v))
		fluss_b *= smoothstep(0.48, 0.79, p.dot(herd_b))
		var fluss: float = maxf(fluss_a, fluss_b)
		farbe = farbe.lerp(basalt, clampf(maxf(alt * 0.89, fluss * 1.4), 0.0, 1.0))
		farbe = farbe.lerp(Color("b33c16"), smoothstep(0.52, 0.97, fluss) * 0.9)
		s.farben[i] = _ton(farbe, 1.0 + 0.10 * c + 0.075 * d)
		s.hoehen[i] = 0.008 * a + 0.006 * b + 0.003 * c + 0.0015 * d
		s.hoehen[i] -= 0.003 * alt + 0.0035 * fluss

	var rng := RandomNumberGenerator.new()
	rng.seed = 104771
	for j: int in 24:
		var m: Vector3 = _zufallsrichtung(rng)
		if m.dot(herd_a) > 0.94 or m.dot(herd_b) > 0.94:
			continue
		var r: float = rng.randf_range(0.053, 0.153)
		_krater(s, m, r, r * 0.12, Color("211e20"), Color("9d5823"), 0.94, 0.0, 0.075)

	_krater(s, herd_a, 0.143, 0.022, Color("291b18"), Color("742f19"), 1.0, 0.0, 0.06)
	_krater(s, herd_b, 0.108, 0.019, Color("211b19"), Color("9e4820"), 1.0, 0.0, 0.04)

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var da: float = p.distance_to(herd_a) / 0.143
		var db: float = p.distance_to(herd_b) / 0.108
		var dist: float = minf(da, db) + 0.14 * s.fein[i] + 0.06 * s.korn[i]
		var halo: float = 1.0 - smoothstep(0.33, 0.84, dist)
		var kern: float = 1.0 - smoothstep(0.28, 0.57, dist)
		s.farben[i] = s.farben[i].lerp(Color("b53512"), halo)
		s.farben[i] = s.farben[i].lerp(glut, kern)
	_fertig(k, s)


# ---------------------------------------------------------------------------
# Wuestenplanet
# ---------------------------------------------------------------------------

static func _schlucht(lon: float, y: float, a: float, b: float, c: float) -> float:
	var x: float = wrapf(lon + 0.13, -PI, PI)
	var mitte: float = 0.064 * sin(3.1 * x) + 0.034 * sin(7.2 * x + 0.6)
	mitte += 0.032 * a + 0.022 * b + 0.009 * c
	var breite: float = 0.038 + 0.014 * sin(4.6 * x) + 0.009 * b
	var haupt: float = 1.0 - smoothstep(breite * 0.31, breite + 0.023, absf(y - mitte))
	haupt *= 1.0 - smoothstep(1.16, 1.57, absf(x))

	var ast: float = 0.0
	for j: int in 7:
		var start: float = -1.02 + float(j) * 0.33
		var u: float = x - start
		if u < -0.03 or u > 0.52:
			continue
		var seite: float = 1.0 if j % 2 == 0 else -1.0
		var laenge: float = 0.29 + 0.095 * sin(float(j) * 2.7 + 0.7)
		var verlauf: float = mitte + seite * (u * (0.52 + 0.16 * sin(float(j))) + 0.028 * sin(13.0 * u))
		verlauf += 0.018 * b + 0.012 * c
		var maske: float = smoothstep(-0.025, 0.035, u) * (1.0 - smoothstep(laenge, laenge + 0.09, u))
		var zweig: float = (1.0 - smoothstep(0.007, 0.039, absf(y - verlauf))) * maske
		ast = maxf(ast, zweig)
		if j % 2 == 0:
			var gabel: float = verlauf - seite * maxf(0.0, u - 0.13) * 0.77
			var teil: float = 1.0 - smoothstep(0.004, 0.027, absf(y - gabel))
			ast = maxf(ast, teil * maske * smoothstep(0.11, 0.16, u) * 0.8)
	return maxf(haupt, ast * 0.82)


static func _wuestenplanet(k: MeshKit) -> void:
	var s := _basis(67531, 1.32)
	var rost := Color("963e29")
	var ton := Color("bd6035")
	var sand := Color("e3b476")
	var staub := Color("edcd96")
	var grund := Color("592820")
	var eis := Color("eee7d4")

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var lon: float = atan2(p.x, -p.z)
		var farbe: Color = rost.lerp(ton, smoothstep(-0.48, 0.10, a + 0.38 * b))
		farbe = farbe.lerp(sand, smoothstep(-0.08, 0.43, a + 0.45 * b + 0.12 * c))
		var feld: float = smoothstep(-0.03, 0.33, b + 0.48 * a)
		feld *= 1.0 - smoothstep(0.66, 0.90, absf(p.y))
		var phase: float = 104.0 * (p.y * 0.87 + p.x * 0.34 - p.z * 0.17)
		phase += 8.5 * a + 3.2 * b + 0.65 * c
		var duene: float = pow(0.5 + 0.5 * sin(phase), 2.8) * feld
		farbe = farbe.lerp(staub, 0.42 * duene)
		var canyon: float = _schlucht(lon, p.y, a, b, c)
		var fels: float = 4.0 * canyon * (1.0 - canyon)
		farbe = farbe.lerp(Color("d28b54"), fels * 0.48)
		farbe = farbe.lerp(grund, smoothstep(0.18, 0.95, canyon) * 0.94)
		var pol: float = smoothstep(0.938, 0.978, absf(p.y) + 0.023 * b + 0.012 * c)
		farbe = farbe.lerp(eis, pol)
		s.farben[i] = _ton(farbe, 1.0 + 0.077 * c + 0.058 * d)
		s.hoehen[i] = 0.009 * a + 0.005 * b + 0.0025 * c + 0.001 * d
		s.hoehen[i] += 0.0025 * duene + 0.0035 * fels - 0.022 * canyon + 0.003 * pol

	var rng := RandomNumberGenerator.new()
	rng.seed = 719453
	for j: int in 13:
		var m: Vector3 = _zufallsrichtung(rng)
		if absf(m.y) < 0.29 or absf(m.y) > 0.87:
			continue
		var r: float = rng.randf_range(0.054, 0.143)
		_krater(s, m, r, r * 0.068, Color("8c4028"), Color("df9a61"), 0.51, 0.12, 0.09)
	_fertig(k, s)


# ---------------------------------------------------------------------------
# Ozeanplanet
# ---------------------------------------------------------------------------

static func _ozeanplanet(k: MeshKit) -> void:
	var s := _basis(81617, 1.73)
	var relief := _rauschen(81901, 4.35, 3)
	var tiefsee := Color("0b254c")
	var meer := Color("124b7d")
	var schelf := Color("218294")
	var lagune := Color("58b1ae")
	var strand := Color("e4d7a2")
	var wald := Color("436443")
	var gruen := Color("799051")
	var stein := Color("896b46")
	var eis := Color("e4f0ef")
	var achse_a: Vector3 = Vector3(0.31, 0.89, -0.33).normalized()
	var achse_b: Vector3 = Vector3(-0.74, 0.53, 0.41).normalized()
	var achse_c: Vector3 = Vector3(0.66, 0.62, 0.43).normalized()

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var r: float = relief.get_noise_3dv(p)
		var kette_a: float = absf(p.dot(achse_a) - 0.17 + 0.17 * a + 0.039 * b)
		var kette_b: float = absf(p.dot(achse_b) + 0.34 + 0.12 * a - 0.064 * b)
		var kette_c: float = absf(p.dot(achse_c) - 0.48 + 0.15 * b)
		var ruecken: float = maxf(_glocke(kette_a, 0.135), _glocke(kette_b, 0.105) * 0.92)
		ruecken = maxf(ruecken, _glocke(kette_c, 0.083) * 0.88)
		var landwert: float = ruecken * 0.71 + 0.39 * r + 0.21 * a + 0.16 * b + 0.085 * c - 0.58
		var land: float = smoothstep(-0.022, 0.032, landwert)
		var kueste: float = _glocke(landwert - 0.014, 0.045)
		var flach: float = smoothstep(-0.32, -0.032, landwert)
		var wasser: Color = tiefsee.lerp(meer, clampf(0.42 + 0.68 * a + 0.32 * b, 0.0, 1.0))
		wasser = wasser.lerp(schelf, flach * 0.89)
		wasser = wasser.lerp(lagune, _glocke(landwert + 0.055, 0.063) * 0.72)
		var insel: Color = wald.lerp(gruen, clampf(0.53 + 0.88 * b + 0.23 * c, 0.0, 1.0))
		insel = insel.lerp(stein, smoothstep(0.12, 0.34, landwert + 0.095 * c))
		var farbe: Color = wasser.lerp(insel, land)
		farbe = farbe.lerp(strand, kueste * 0.91)
		var polar: float = absf(p.y) + 0.046 * b + 0.021 * c + 0.009 * d
		var packeis: float = smoothstep(0.825, 0.90, polar)
		var eiskante: float = _glocke(polar - 0.846, 0.032)
		farbe = farbe.lerp(Color("85b9c9"), eiskante * 0.6)
		farbe = farbe.lerp(eis.lerp(Color("ffffff"), clampf(0.38 + 0.5 * b, 0.0, 1.0)), packeis)
		var struktur: float = lerpf(0.026 * c + 0.015 * d, 0.096 * c + 0.071 * d, land)
		s.farben[i] = _ton(farbe, 1.0 + struktur)
		var berg: float = clampf(landwert * 0.047, 0.0, 0.021)
		s.hoehen[i] = land * (0.002 + berg + 0.003 * c + 0.002 * d)
		s.hoehen[i] += packeis * (0.0025 + 0.0014 * b + 0.0006 * c)
	_fertig(k, s)


# ---------------------------------------------------------------------------
# Glutplanet
# ---------------------------------------------------------------------------

static func _glutplanet(k: MeshKit) -> void:
	var s := _basis(39067, 1.57)
	var platten := _zellen(39103, 3.15)
	var brueche := _zellen(39241, 6.85)
	var verzug := _rauschen(39509, 2.85, 3)
	var basalt := Color("100f13")
	var scholle := Color("30282a")
	var rand := Color("652819")
	var rot := Color("b83810")
	var glut := Color("ff7a20")

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var q: Vector3 = p + Vector3(
			verzug.get_noise_3dv(p),
			verzug.get_noise_3dv(p + Vector3(5.3, 0.0, 1.1)),
			verzug.get_noise_3dv(p + Vector3(2.4, 4.7, 0.0))
		) * 0.105
		var dist: float = absf(platten.get_noise_3dv(q) + 1.0)
		var fein_dist: float = absf(brueche.get_noise_3dv(q + Vector3(a, b, c) * 0.025) + 1.0)
		var hitze: float = clampf(0.55 + 0.72 * a - 0.34 * b + 0.18 * c, 0.0, 1.0)
		var breite: float = 0.063 + 0.064 * hitze
		var haupt: float = 1.0 - smoothstep(0.003, breite, dist)
		var neben: float = (1.0 - smoothstep(0.004, 0.084, fein_dist)) * smoothstep(0.24, 0.78, hitze)
		var riss: float = maxf(haupt, neben * 0.94)
		var waerme: float = maxf(1.0 - smoothstep(0.015, breite * 1.95, dist), neben)
		var farbe: Color = basalt.lerp(scholle, clampf(0.48 + 0.67 * a + 0.43 * b + 0.21 * c, 0.0, 1.0))
		farbe = _ton(farbe, 1.0 + 0.18 * c + 0.14 * d)
		farbe = farbe.lerp(rand, waerme * 0.86)
		farbe = farbe.lerp(rot, smoothstep(0.12, 0.68, riss))
		farbe = farbe.lerp(glut, smoothstep(0.46, 0.87, riss))
		s.farben[i] = farbe
		s.hoehen[i] = 0.009 * a + 0.007 * b + 0.004 * c + 0.002 * d
		s.hoehen[i] += 0.004 * _glocke(dist - breite * 1.3, 0.047)
		s.hoehen[i] -= 0.012 * riss + 0.003 * waerme
	_fertig(k, s)


# ---------------------------------------------------------------------------
# Gasriesen
# ---------------------------------------------------------------------------

static func _sturmkoordinate(p: Vector3, mitte: Vector3, breite: float, hoehe: float, neigung: float) -> Vector2:
	var rechts: Vector3 = mitte.cross(Vector3.UP).normalized()
	var oben: Vector3 = rechts.cross(mitte).normalized()
	var x: float = p.dot(rechts)
	var y: float = p.dot(oben)
	var cs: float = cos(neigung)
	var sn: float = sin(neigung)
	return Vector2((x * cs + y * sn) / breite, (y * cs - x * sn) / hoehe)


static func _eisriese(k: MeshKit) -> void:
	var s := _basis(28411, 1.38)
	var strich := _rauschen(28717, 4.1, 3)
	var sturm: Vector3 = _richtung(23.0, -24.0)
	var tief := Color("5796a7")
	var cyan := Color("85c2c7")
	var hell := Color("add9d5")
	var milch := Color("d0e7dc")
	var dunkel := Color("28576e")

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var lat: float = asin(clampf(p.y, -1.0, 1.0))
		var lon: float = atan2(p.x, -p.z)
		var faden: float = strich.get_noise_3dv(Vector3(p.x * 0.62, p.y * 4.5, p.z * 0.62))
		var uv: Vector2 = _sturmkoordinate(p, sturm, 0.205, 0.107, -0.13)
		var r: float = uv.length()
		var vorne: float = smoothstep(0.76, 0.91, p.dot(sturm))
		var wirbel: float = _glocke(r - 1.06, 0.75) * vorne
		var w: float = atan2(uv.y, uv.x)
		var y: float = lat + 0.016 * a + 0.007 * b + 0.004 * faden
		y += 0.013 * sin(3.0 * lon + 7.0 * lat) * cos(lat)
		y += 0.051 * wirbel * sin(w + r * 2.6)
		var band: float = 0.5 + 0.5 * sin(12.0 * y + 0.54 * sin(5.0 * y))
		var streifen: float = 0.5 + 0.5 * sin(35.0 * y + 0.8 * faden)
		var schleier: float = 0.5 + 0.5 * cos(62.0 * y + 1.2 * b)
		var farbe: Color = tief.lerp(cyan, 0.61 + 0.32 * band)
		farbe = farbe.lerp(hell, 0.18 + 0.41 * band + 0.12 * streifen)
		farbe = farbe.lerp(milch, 0.13 * schleier + 0.23 * smoothstep(0.63, 0.98, absf(p.y)))
		farbe = _ton(farbe, 1.0 + 0.049 * a + 0.033 * b + 0.026 * c + 0.016 * d)
		if vorne > 0.0:
			var kontur: float = r + 0.067 * b + 0.032 * c
			var saum: float = _glocke(kontur - 1.07, 0.21) * vorne
			var auge: float = (1.0 - smoothstep(0.57, 1.04, kontur)) * vorne
			var spirale: float = 0.5 + 0.5 * sin(3.0 * w + 9.0 * r + 0.7 * b)
			farbe = farbe.lerp(Color("d7ede5"), saum * (0.43 + 0.37 * spirale))
			farbe = farbe.lerp(dunkel.lerp(Color("407b8b"), spirale * 0.39), auge)
		s.farben[i] = farbe
		s.hoehen[i] = 0.0
	_fertig(k, s)


static func _ringplanet(k: MeshKit) -> void:
	var s := _basis(74177, 1.47)
	var wind := _rauschen(74209, 3.3, 3)
	var sturm: Vector3 = _richtung(-27.0, -21.0)
	var creme := Color("e9d5ac")
	var elfenbein := Color("f1e4c7")
	var ocker := Color("c49a5e")
	var braun := Color("95583e")
	var blau := Color("718492")
	var grau := Color("a4aaab")

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var lat: float = asin(clampf(p.y, -1.0, 1.0))
		var lon: float = atan2(p.x, -p.z)
		var uv: Vector2 = _sturmkoordinate(p, sturm, 0.279, 0.132, 0.075)
		var r: float = uv.length()
		var theta: float = atan2(uv.y, uv.x)
		var vorne: float = smoothstep(0.61, 0.88, p.dot(sturm))
		var wirbel: float = _glocke(r - 1.12, 0.83) * vorne
		var windfeld: float = wind.get_noise_3dv(Vector3(p.x * 0.82, p.y * 4.8, p.z * 0.82))
		var y: float = lat
		y += cos(lat) * (0.018 * sin(4.0 * lon + 8.0 * lat) + 0.010 * sin(9.0 * lon - 13.0 * lat))
		y += 0.025 * a + 0.017 * b + 0.007 * c + 0.012 * windfeld
		y += wirbel * (0.087 * sin(theta + r * 2.18) + 0.022 * sin(3.0 * theta + r * 4.0))

		var breit: float = 0.5 + 0.5 * sin(13.4 * y + 0.77 * sin(4.7 * y))
		var schmal: float = 0.5 + 0.5 * sin(31.7 * y + 0.48 * sin(11.0 * y) + 0.33 * windfeld)
		var faden: float = 0.5 + 0.5 * sin(74.0 * y + 0.8 * b + 0.53 * windfeld)
		var farbe: Color = ocker.lerp(creme, smoothstep(0.12, 0.87, breit))
		var rostband: float = _glocke(y + 0.365, 0.095) + 0.76 * _glocke(y - 0.286, 0.073)
		rostband += 0.53 * _glocke(y - 0.77, 0.09)
		farbe = farbe.lerp(braun, clampf(rostband * (0.77 + 0.19 * schmal), 0.0, 0.94))
		var grauband: float = _glocke(y - 0.095, 0.055) + 0.87 * _glocke(y + 0.73, 0.11)
		grauband += 0.79 * smoothstep(0.91, 1.35, absf(y))
		farbe = farbe.lerp(blau, clampf(grauband * 0.78, 0.0, 0.89))
		farbe = farbe.lerp(grau, 0.19 * (1.0 - schmal))
		farbe = farbe.lerp(elfenbein, 0.24 * smoothstep(0.54, 0.96, schmal) + 0.11 * faden)
		farbe = _ton(farbe, 1.0 + 0.054 * a + 0.046 * b + 0.035 * c + 0.022 * d)

		if vorne > 0.0:
			var oval: float = r + 0.054 * b + 0.026 * c
			var auge: float = (1.0 - smoothstep(0.78, 1.07, oval)) * vorne
			var saum: float = _glocke(oval - 1.11, 0.19) * vorne
			var spirale: float = 0.5 + 0.5 * sin(2.0 * theta + 11.0 * r + 0.83 * windfeld)
			var sturmfarbe: Color = Color("9b4931").lerp(Color("d38753"), 0.27 + 0.53 * spirale)
			sturmfarbe = sturmfarbe.lerp(Color("edba7c"), _glocke(oval - 0.58, 0.16) * 0.51)
			sturmfarbe = sturmfarbe.lerp(Color("763e32"), _glocke(oval, 0.27) * 0.66)
			farbe = farbe.lerp(elfenbein, saum * (0.48 + 0.36 * spirale))
			farbe = farbe.lerp(sturmfarbe, auge)
		s.farben[i] = farbe
		s.hoehen[i] = 0.0
	_fertig(k, s, Vector3(1.0, 0.94, 1.0))


# ---------------------------------------------------------------------------
# Ringsystem
# ---------------------------------------------------------------------------

static func _ring(k: MeshKit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 128309
	var innen := PackedFloat32Array([1.35, 1.688, 2.073])
	var aussen := PackedFloat32Array([1.615, 1.972, 2.30])
	var anzahl := PackedInt32Array([24, 29, 21])
	var staub := Color("8e765d")
	var eis := Color("d9dce0")
	var silber := Color("b5b6b4")
	var braun := Color("aa9174")
	var dunkel := Color("3b3634")
	var nummer: int = 0
	var h: float = 0.003

	for gruppe: int in 3:
		var n: int = anzahl[gruppe]
		var gewichte := PackedFloat32Array()
		var summe: float = 0.0
		for j: int in n:
			var gewicht: float = rng.randf_range(0.53, 1.48)
			gewicht *= 1.0 + 0.23 * sin(0.91 * float(j) + float(gruppe))
			gewichte.push_back(gewicht)
			summe += gewicht

		var r0: float = innen[gruppe]
		var fortschritt: float = 0.0
		for j: int in n:
			fortschritt += gewichte[j]
			var r1: float = lerpf(innen[gruppe], aussen[gruppe], fortschritt / summe)
			if j == n - 1:
				r1 = aussen[gruppe]
			var u: float = float(j) / float(n - 1)
			var wert: float = 0.45 + 0.23 * sin(0.67 * float(nummer))
			wert += 0.16 * sin(0.21 * float(nummer) + 0.72)
			wert += rng.randf_range(-0.16, 0.16)
			var farbe: Color = staub.lerp(eis, clampf(wert, 0.0, 1.0))
			match gruppe:
				0:
					farbe = farbe.lerp(braun, 0.35 + 0.21 * (1.0 - u))
				1:
					farbe = farbe.lerp(eis, 0.23 + 0.28 * sin(PI * u))
				2:
					farbe = farbe.lerp(silber, 0.24 + 0.24 * u)
			if nummer == 3 or nummer == 11 or nummer == 20 or nummer == 28 or nummer == 40 or nummer == 49 or nummer == 57 or nummer == 68:
				farbe = dunkel.lerp(Color("61574d"), rng.randf_range(0.0, 0.48))
			elif j == 0 or j == n - 1:
				farbe = farbe.lerp(Color("74675a"), 0.47)
			elif nummer % 13 == 6:
				farbe = farbe.lerp(Color("ebe9e0"), 0.76)
			farbe = _ton(farbe, rng.randf_range(0.94, 1.055))
			k.mat(farbe, 0.0, 0.78)

			# Getrennte Ober- und Unterseiten, Seitenwaende nur an freien Kanten.
			var profil := PackedVector2Array()
			profil.push_back(Vector2(r0, -h))
			profil.push_back(Vector2(r1, -h))
			if j == n - 1:
				profil.push_back(Vector2(r1, h))
				profil.push_back(Vector2(r0, h))
				k.lathe(profil, 144, 30.0)
			else:
				k.lathe(profil, 144, 30.0)
				k.lathe(PackedVector2Array([
					Vector2(r1, h), Vector2(r0, h)
				]), 144, 30.0)
			if j == 0:
				k.lathe(PackedVector2Array([
					Vector2(r0, h), Vector2(r0, -h)
				]), 144, 30.0)
			r0 = r1
			nummer += 1


# ---------------------------------------------------------------------------
# Unregelmaessiger Zwergplanet
# ---------------------------------------------------------------------------

static func _zwerg(k: MeshKit) -> void:
	var s := _basis(15317, 1.22)
	var fels := Color("625850")
	var staub := Color("a09381")
	var grau := Color("827d76")
	var schatten := Color("514943")
	var eis := Color("d9e3df")
	var mitte_a: Vector3 = _richtung(-23.0, 19.0)
	var mitte_b: Vector3 = _richtung(55.0, -24.0)
	var buckel: Vector3 = _richtung(-105.0, -27.0)
	var sattel: Vector3 = _richtung(147.0, 34.0)

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var form: float = 0.095 * a + 0.042 * b + 0.017 * c + 0.007 * d
		form += 0.064 * p.x * p.y - 0.047 * p.y * p.z
		form += 0.066 * smoothstep(0.35, 0.96, p.dot(buckel))
		form -= 0.079 * smoothstep(0.53, 0.99, p.dot(sattel))
		form += 0.024 * sin(4.0 * p.x + 2.1 * p.z) * cos(3.5 * p.y)
		s.hoehen[i] = form
		var farbe: Color = fels.lerp(staub, clampf(0.51 + 0.69 * a + 0.38 * b, 0.0, 1.0))
		farbe = farbe.lerp(grau, smoothstep(-0.2, 0.39, c + 0.34 * a) * 0.48)
		farbe = farbe.lerp(schatten, 0.31 * smoothstep(0.08, 0.46, -b))
		s.farben[i] = _ton(farbe, 1.0 + 0.105 * c + 0.084 * d)

	_krater(s, mitte_a, 0.371, 0.126, Color("777b79"), Color("b7aa94"), 0.87, 0.08, 0.095)
	_krater(s, mitte_b, 0.292, 0.107, Color("77736d"), Color("b8ae9e"), 0.93, 0.12, 0.085)

	for i: int in s.richtungen.size():
		var p: Vector3 = s.richtungen[i]
		var a: float = s.gross[i]
		var b: float = s.mittel[i]
		var c: float = s.fein[i]
		var d: float = s.korn[i]
		var da: float = p.distance_to(mitte_a) / 0.371
		var db: float = p.distance_to(mitte_b) / 0.292
		var dist: float = minf(da, db)
		var frost: float = 1.0 - smoothstep(0.32, 0.72, dist + 0.16 * b + 0.09 * c)
		var rand: float = _glocke(dist - 0.62, 0.15)
		var schnee: Color = eis.lerp(Color("aabfc4"), clampf(0.35 + 0.57 * a + 0.29 * b, 0.0, 1.0))
		var farbe: Color = s.farben[i].lerp(Color("999c94"), rand * 0.43)
		farbe = farbe.lerp(schnee, frost * 0.98)
		s.farben[i] = _ton(farbe, 1.0 + frost * (0.057 * c + 0.049 * d))

	# Die drei Gesamtmasse bleiben trotz der unregelmaessigen Form exakt erhalten.
	var punkte := PackedVector3Array()
	punkte.resize(s.richtungen.size())
	var minimum := Vector3(INF, INF, INF)
	var maximum := Vector3(-INF, -INF, -INF)
	for i: int in punkte.size():
		var p: Vector3 = s.richtungen[i] * (1.0 + s.hoehen[i])
		punkte[i] = p
		minimum = minimum.min(p)
		maximum = maximum.max(p)
	var massstab: Vector3 = Vector3(1.0, 0.8, 0.75) / (maximum - minimum)
	for i: int in punkte.size():
		punkte[i] = punkte[i] * massstab
	k.mat(Color("ffffff"), 0.0, 0.91)
	k.raw(punkte, s.indices, 60.0, s.farben)

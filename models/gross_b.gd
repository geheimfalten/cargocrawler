extends RefCounted

const H := Color("a3a39a")
const G := Color("8d8f89")
const S := Color("5d7480")
const E := Color("394852")
const D := Color("293338")
const R := Color("7a5038")
const O := Color("ea7a26")
const B := Color("c3c6bf")
const M := Color("929fa2")
const K := Color("191e20")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const CREME := Color("cec3a4")
const OCKER := Color("bb8059")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return [
		"gr_spant",
		"gr_spant_bruch",
		"gr_schale_oben",
		"gr_schale_seite",
		"gr_deck",
		"gr_kiel",
		"gr_zelle",
		"gw_segment",
		"gw_segment_bruch",
		"gw_gelenk",
		"gw_speiche",
		"gw_nabe",
		"gw_solar"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"gr_spant": _gr_spant(k)
		"gr_spant_bruch": _gr_spant_bruch(k)
		"gr_schale_oben": _gr_schale_oben(k)
		"gr_schale_seite": _gr_schale_seite(k)
		"gr_deck": _gr_deck(k)
		"gr_kiel": _gr_kiel(k)
		"gr_zelle": _gr_zelle(k)
		"gw_segment": _gw_segment(k)
		"gw_segment_bruch": _gw_segment_bruch(k)
		"gw_gelenk": _gw_gelenk(k)
		"gw_speiche": _gw_speiche(k)
		"gw_nabe": _gw_nabe(k)
		"gw_solar": _gw_solar(k)
	return k.recenter()


static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.008) -> void:
	k.mat(c, 0.45, 0.64).box(size, bevel, p)


static func _cyl(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, length: float, sides := 12) -> void:
	k.mat(c, 0.68, 0.47).push_dir(p, axis).cyl(r, length, sides, 0.005).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, r := 0.025) -> void:
	k.mat(M, 0.83, 0.39).bolt(p - axis * r * 0.29, axis, r)


static func _beam(k: MeshKit, c: Color, a: Vector3, b: Vector3, w: float, d: float, bevel := 0.006) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	_box(k, c, Vector3.ZERO, Vector3(w, a.distance_to(b) + 0.012, d), bevel)
	k.pop()


static func _pipe(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, sides := 12) -> void:
	k.mat(c, 0.54, 0.52).tube(PackedVector3Array([a, b]), r, sides)


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, ro: float, ri: float, length: float, sides := 24) -> void:
	var h := length * 0.5
	var f := minf(0.014, minf(length * 0.19, (ro - ri) * 0.24))
	k.push_dir(p, axis)
	k.mat(c, 0.67, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(ro - f, -h), Vector2(ro, -h + f),
		Vector2(ro, h - f), Vector2(ro - f, h),
		Vector2(ri + f, h), Vector2(ri, h - f),
		Vector2(ri, -h + f), Vector2(ri + f, -h),
		Vector2(ro - f, -h)
	]), sides, 28.0)
	k.pop()


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.0000000001:
		n = hint
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge), k.vert(d, n, edge))


# Zwei zusammenhängende Lagen mit geschlossenen Seiten und Stirnflächen.
static func _skin(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, cols: int, rows: int, paint: Color, lining: Color, torn := false, seed := 0) -> void:
	for j: int in rows - 1:
		for i: int in cols - 1:
			var q := j * cols + i
			var r := q + 1
			var t := q + cols
			var s := t + 1
			var n := a[q] - b[q] + a[s] - b[s]
			var color := paint
			if torn and j == rows - 2 and (i * 7 + seed) % 5 == 1:
				color = R
			k.mat(color, 0.45, 0.64)
			_face(k, a[q], a[r], a[s], a[t], n)
			k.mat(lining, 0.48, 0.68)
			_face(k, b[q], b[t], b[s], b[r], -n)
	for i: int in cols - 1:
		var q := (rows - 1) * cols + i
		k.mat(E, 0.64, 0.54)
		_face(k, a[i], b[i], b[i + 1], a[i + 1], a[i] - a[i + cols], 0.55)
		var end_color := E
		if torn:
			end_color = R if (i + seed) % 4 == 0 else B
		k.mat(end_color, 0.77, 0.43)
		_face(k, a[q], a[q + 1], b[q + 1], b[q], a[q] - a[q - cols], 1.0)
	for j: int in rows - 1:
		for e: int in 2:
			var q := j * cols + (cols - 1 if e == 1 else 0)
			var r := q + cols
			var step := -1 if e == 1 else 1
			k.mat(R if torn and j == rows - 2 else E, 0.58, 0.63)
			_face(k, a[q], a[r], b[r], b[q], a[q] - a[q + step], 0.7)


# Rechteckige Lochplatte mit radial unterteilter Außenkontur.
# Der Innenradius wird auf das Inkreismaß des Vielecks bezogen.
static func _hole_plate(k: MeshKit, c: Color, w: float, h: float, radius: float, depth: float, sides := 24) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var corner := atan2(h, w)
	var angles := PackedFloat32Array([corner, PI - corner, PI + corner, TAU - corner])
	var count := int(sides / 4)
	for j: int in 4:
		var start := angles[j]
		var finish := angles[(j + 1) % 4]
		if j == 3:
			finish += TAU
		for i: int in count:
			var angle := lerpf(start, finish, float(i) / float(count))
			var v := Vector2.from_angle(angle)
			var scale := minf(w * 0.5 / maxf(absf(v.x), 0.00001), h * 0.5 / maxf(absf(v.y), 0.00001))
			outer.push_back(v * scale)
			inner.push_back(v * (radius / cos((finish - start) / (2.0 * count))))
	k.mat(c, 0.48, 0.63).frame(outer, inner, depth)


# Ein gerader Doppel-T-Abschnitt. Die örtliche Y-Achse zeigt nach außen.
static func _spant_stab(k: MeshKit, length: float, holes: int, seed: int) -> void:
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(0, s * 0.26, 0), Vector3(length, 0.08, 0.5), 0.009)
	var pitch := length / holes
	for i: int in holes:
		var x := -length * 0.5 + (i + 0.5) * pitch
		k.push(Vector3(x, 0, 0))
		_hole_plate(k, S if (i + seed) % 5 != 0 else E, pitch, 0.464, 0.077, 0.092, 16)
		for s: float in [-1.0, 1.0]:
			_ring(k, R if (i + seed) % 4 == 0 else E, Vector3(0, 0, s * 0.048), Z, 0.122, 0.079, 0.058, 12)
		k.pop()
		if i % 2 == 0:
			for s: float in [-1.0, 1.0]:
				_box(k, E, Vector3(x - pitch * 0.32, 0, s * 0.127), Vector3(0.075, 0.46, 0.19), 0.006)


static func _spant_ecke(k: MeshKit) -> void:
	# Viertel rechts oben, mit getrennten Gurten und Gehrungssteg.
	var outer := PackedVector2Array([
		Vector2(4.5, 4), Vector2(4.62, 4),
		Vector2(5.5, 3.12), Vector2(5.5, 3)
	])
	var inner := PackedVector2Array([
		Vector2(4.5, 3.4), Vector2(4.59, 3.4),
		Vector2(4.9, 3.09), Vector2(4.9, 3)
	])
	for part: int in 3:
		var lo := 0.0
		var hi := 0.135
		var depth := 0.5
		if part == 1:
			lo = 0.865
			hi = 1.0
		elif part == 2:
			lo = 0.115
			hi = 0.885
			depth = 0.096
		var poly := PackedVector2Array()
		for i: int in 4:
			poly.push_back(outer[i].lerp(inner[i], lo))
		for i: int in range(3, -1, -1):
			poly.push_back(outer[i].lerp(inner[i], hi))
		k.mat(S, 0.58, 0.56).extrude(poly, depth, 0.005)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(4.89, 3.39, s * 0.069), Vector3(0, 0, -45))
		_box(k, E, Vector3.ZERO, Vector3(0.49, 0.29, 0.064), 0.012)
		for x: float in [-0.15, 0.15]:
			_bolt(k, Vector3(x, 0, s * 0.032), Z * s, 0.032)
		k.pop()


# Abriss eines Gurtes bzw. des Stegs in örtlicher +X-Richtung.
static func _spant_zahn(k: MeshKit, part: int, bend: float, seed: int) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var teeth := PackedFloat32Array([0.11, 0.28, 0.06, 0.19, 0.02, 0.24, 0.14, 0.32, 0.09, 0.17, 0.0, 0.22, 0.12])
	var cols := teeth.size()
	var rows := 8
	for j: int in rows:
		var t := float(j) / (rows - 1)
		for i: int in cols:
			var u := float(i) / (cols - 1)
			var x := t * (0.92 - teeth[(i + seed + part * 3) % cols])
			var dz := bend * t * t
			if part == 0:
				var p := Vector3(x, lerpf(-0.233, 0.233, u), dz)
				a.push_back(p + Z * 0.046)
				b.push_back(p - Z * 0.046)
			else:
				var s := 1.0 if part == 1 else -1.0
				var p := Vector3(x, s * 0.26, lerpf(-0.25, 0.25, u) + dz)
				a.push_back(p + Y * 0.04)
				b.push_back(p - Y * 0.04)
	_skin(k, a, b, cols, rows, S, E, true, seed + part)


static func _spant(k: MeshKit, broken: bool) -> void:
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			if broken and sx > 0.0 and sy > 0.0:
				continue
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3(sx, sy, 1))
			_spant_ecke(k)
			k.pop()
	k.push(Vector3(0, -3.7, 0), Vector3(0, 0, 180))
	_spant_stab(k, 9.02, 8, 1)
	k.pop()
	k.push(Vector3(-5.2, 0, 0), Vector3(0, 0, 90))
	_spant_stab(k, 6.02, 6, 2)
	k.pop()
	if broken:
		k.push(Vector3(-2.66, 3.7, 0))
		_spant_stab(k, 3.7, 3, 3)
		k.pop()
		k.push(Vector3(-0.83, 3.7, 0))
		for part: int in 3:
			_spant_zahn(k, part, 0.15, 2)
		k.pop()
		k.push(Vector3(5.2, -1.9, 0), Vector3(0, 0, -90))
		_spant_stab(k, 2.22, 2, 4)
		k.pop()
		k.push_x(Transform3D(Basis(Y, X, -Z), Vector3(5.2, -0.81, 0)))
		for part: int in 3:
			_spant_zahn(k, part, 0.15, 5)
		k.pop()
	else:
		k.push(Vector3(0, 3.7, 0))
		_spant_stab(k, 9.02, 8, 3)
		k.pop()
		k.push(Vector3(5.2, 0, 0), Vector3(0, 0, -90))
		_spant_stab(k, 6.02, 6, 4)
		k.pop()


static func _gr_spant(k: MeshKit) -> void:
	_spant(k, false)


static func _gr_spant_bruch(k: MeshKit) -> void:
	_spant(k, true)


# Dachblech mit aufgeworfenem, ausgefranstem Rand.
static func _dachrand(k: MeshKit, side: float) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var teeth := PackedFloat32Array([0.15, 0.03, 0.27, 0.08, 0.18, 0.0, 0.32, 0.12, 0.22, 0.04, 0.30, 0.09, 0.14, 0.02, 0.23, 0.06, 0.19])
	var cols := teeth.size()
	var rows := 7
	for j: int in rows:
		var t := float(j) / (rows - 1)
		for i: int in cols:
			var u := float(i) / (cols - 1)
			var tooth := teeth[(i + (4 if side > 0.0 else 0)) % cols]
			var x := side * lerpf(1.79, 0.8 + tooth, t)
			var z := lerpf(-1.72, 1.72, u)
			var lift := t * t * (0.085 + 0.12 * sin(u * PI * 3.0 + side))
			var p := Vector3(x, 0.18 + lift, z)
			a.push_back(p + Y * 0.06)
			b.push_back(p - Y * 0.06)
	_skin(k, a, b, cols, rows, H if side > 0.0 else G, E, true, 3)


static func _gr_schale_oben(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3(s * 2.625, 0.11, 0), Vector3(1.75, 0.18, 8.4), 0.012)
		_box(k, E, Vector3(0, 0.11, s * 2.85), Vector3(3.54, 0.18, 2.7), 0.012)
		_dachrand(k, s)
		for j: int in 4:
			var z := -3.15 + 2.1 * j
			var c := H if (j + (1 if s > 0.0 else 0)) % 3 != 0 else G
			_box(k, c, Vector3(s * 2.63, 0.25, z), Vector3(1.716, 0.16, 2.072), 0.023)
			_box(k, G if c == H else H, Vector3(s * 2.63, 0.34, z), Vector3(1.48, 0.075, 1.84), 0.024)
			for dz: float in [-0.91, 0.91]:
				_bolt(k, Vector3(s * 3.405, 0.33, z + dz), Y, 0.027)
		for i: int in 2:
			var x := s * (0.445 + 0.875 * i)
			for t: float in [-1.0, 1.0]:
				_box(k, G if i == 0 else H, Vector3(x, 0.245, t * 2.954), Vector3(0.85, 0.15, 2.438), 0.018)
				_box(k, S, Vector3(x, -0.115, t * 2.872), Vector3(0.105, 0.3, 2.64), 0.009)
				_box(k, E, Vector3(x, -0.27, t * 2.872), Vector3(0.21, 0.08, 2.64), 0.008)
		for x: float in [1.84, 2.58, 3.34]:
			_box(k, S, Vector3(s * x, -0.15, 0), Vector3(0.105, 0.37, 8.36), 0.009)
			_box(k, S, Vector3(s * x, -0.369, 0), Vector3(0.225, 0.162, 8.36), 0.014)
		for z: float in [-3.88, 3.88]:
			_box(k, E, Vector3(s * 2.57, -0.13, z), Vector3(1.77, 0.29, 0.125), 0.008)
		_box(k, S, Vector3(s * 3.445, 0.36, 0), Vector3(0.11, 0.18, 8.38), 0.012)
		for z: float in [-1.58, 1.58]:
			_box(k, R, Vector3(s * 1.35, 0.22, z), Vector3(0.48, 0.11, 0.12), 0.008)
	# Verbliebene Leitung unter dem rechten Feld.
	_pipe(k, GELB, Vector3(2.21, -0.12, -4.17), Vector3(2.21, -0.12, 4.17), 0.042)
	for z: float in [-3.7, -1.9, 0.2, 2.05, 3.72]:
		_box(k, E, Vector3(2.21, -0.05, z), Vector3(0.18, 0.20, 0.105), 0.012)


static func _beule(k: MeshKit, z0: float, seed: int) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var cols := 9
	var rows := 8
	for j: int in rows:
		var t := float(j) / (rows - 1)
		for i: int in cols:
			var u := float(i) / (cols - 1)
			var y := lerpf(-2.475, -0.58, t)
			var z := z0 + lerpf(-1.385, 1.385, u)
			var dent := sin(PI * u) * sin(PI * t)
			var x := 0.226 - dent * (0.14 + 0.058 * sin(12.0 * u + seed) + 0.036 * cos(13.0 * t))
			var p := Vector3(x, y, z)
			a.push_back(p + X * 0.065)
			b.push_back(p - X * 0.065)
	_skin(k, a, b, cols, rows, G if seed == 1 else H, E)


static func _gr_schale_seite(k: MeshKit) -> void:
	for i: int in 3:
		var z := (i - 1) * 2.8
		_beule(k, z, i)
		_box(k, G if i == 2 else H, Vector3(0.22, 1.77, z), Vector3(0.15, 1.46, 2.78), 0.018)
		# Lokales XY der Lochplatte entspricht -Z und Y.
		k.push_x(Transform3D(Basis(-Z, Y, X), Vector3(0.22, 0.23, z)))
		_hole_plate(k, G, 2.8, 1.66, 0.355, 0.16, 32)
		k.pop()
		_ring(k, E, Vector3(0.284, 0.23, z), X, 0.54, 0.356, 0.19, 32)
		_ring(k, K, Vector3(0.359, 0.23, z), X, 0.445, 0.355, 0.10, 32)
		_ring(k, M if i != 1 else R, Vector3(0.388, 0.23, z), X, 0.515, 0.427, 0.088, 32)
		_ring(k, S, Vector3(0.12, 0.23, z), X, 0.49, 0.356, 0.13, 24)
		for n: int in 8:
			var angle := TAU * n / 8.0
			var p := Vector3(0.432, 0.23 + cos(angle) * 0.472, z + sin(angle) * 0.472)
			_bolt(k, p, X, 0.023)
		for dy: float in [1.25, 2.28]:
			_box(k, S, Vector3(0.312, dy, z), Vector3(0.09, 0.092, 2.72), 0.008)
		for dz: float in [-1.13, 1.13]:
			_box(k, S, Vector3(-0.088, 0, z + dz), Vector3(0.49, 4.96, 0.105), 0.014)
			_box(k, E, Vector3(-0.384, 0, z + dz), Vector3(0.132, 4.96, 0.235), 0.012)
	for y: float in [-2.4, -0.55, 1.04, 2.4]:
		_box(k, E, Vector3(0.09, y, 0), Vector3(0.25, 0.15, 8.4), 0.012)
	_box(k, S, Vector3(0.36, 2.405, 0), Vector3(0.18, 0.19, 8.4), 0.012)
	_pipe(k, S, Vector3(-0.15, 1.67, -4.18), Vector3(-0.15, 1.67, 4.18), 0.085)
	_pipe(k, GELB, Vector3(-0.15, 1.43, -4.18), Vector3(-0.15, 1.43, 4.18), 0.043)
	for z: float in [-3.8, -1.5, 0.4, 1.6, 3.8]:
		_box(k, E, Vector3(-0.015, 1.55, z), Vector3(0.43, 0.46, 0.105), 0.012)


# Gitterrost mit umlaufendem Rahmen und miteinander verschweißten Stäben.
static func _rost(k: MeshKit, w: float, length: float, seed: int) -> void:
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * (w * 0.5 - 0.045), 0, 0), Vector3(0.09, 0.096, length), 0.006)
		_box(k, S, Vector3(0, 0, s * (length * 0.5 - 0.045)), Vector3(w - 0.16, 0.096, 0.09), 0.006)
	for i: int in 9:
		var x := lerpf(-w * 0.5 + 0.19, w * 0.5 - 0.19, float(i) / 8.0)
		_box(k, M if (i + seed) % 5 == 0 else G, Vector3(x, 0.008, 0), Vector3(0.062, 0.076, length - 0.14), 0.0)
	for j: int in 6:
		var z := lerpf(-length * 0.5 + 0.19, length * 0.5 - 0.19, float(j) / 5.0)
		_box(k, E if j != seed % 6 else R, Vector3(0, -0.017, z), Vector3(w - 0.14, 0.06, 0.055), 0.0)


static func _gr_deck(k: MeshKit) -> void:
	# Raster 2.10 m, freie Weite zwischen den Trägern 2.00 m.
	for i: int in 5:
		var x := -4.2 + i * 2.1
		_box(k, S, Vector3(x, -0.107, 0), Vector3(0.10, 0.186, 8.4), 0.007)
	for j: int in 5:
		var z := -4.15 + j * 2.075
		if j == 2:
			z = 0.0
		elif j == 1:
			z = -2.1
		elif j == 3:
			z = 2.1
		_box(k, E, Vector3(0, -0.105, z), Vector3(9.6, 0.168, 0.10), 0.006)
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * 4.53, -0.057, 0), Vector3(0.54, 0.224, 8.4), 0.015)
		_box(k, E, Vector3(s * 4.73, 0.048, 0), Vector3(0.10, 0.09, 8.38), 0.009)
		for j: int in 8:
			var z := -3.675 + j * 1.05
			_box(k, O if j % 3 == 0 else G, Vector3(s * 4.5, 0.06, z), Vector3(0.29, 0.065, 0.92), 0.008)
	for i: int in 4:
		for j: int in 4:
			if i == 2 and j == 1:
				continue
			var x := -3.15 + i * 2.1
			var z := -3.15 + j * 2.1
			var length := 2.064 if j == 1 or j == 2 else 2.035
			if j == 0:
				z += 0.018
			elif j == 3:
				z -= 0.018
			if i == 1 and j == 1:
				k.push(Vector3(x, 0.074, z), Vector3(-4.3, 0, 0))
				_rost(k, 2.066, length, 8)
				k.pop()
			else:
				k.push(Vector3(x, 0.006, z))
				_rost(k, 2.066, length, i * 3 + j)
				k.pop()
	for z: float in [-2.1, 0.0]:
		_box(k, O, Vector3(1.05, 0.005, z), Vector3(1.89, 0.071, 0.096), 0.006)
	for x: float in [0.0, 2.1]:
		_box(k, R, Vector3(x, 0.004, -1.05), Vector3(0.095, 0.07, 1.91), 0.006)


static func _gr_kiel(k: MeshKit) -> void:
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_box(k, S, Vector3(sx * 0.525, sy * 0.525, 0), Vector3(0.15, 0.15, 16.6), 0.014)
	var pitch := 1.64
	for j: int in 11:
		var z := -8.2 + j * pitch
		for face: int in 4:
			k.push(Vector3.ZERO, Vector3(0, 0, 90.0 * face))
			_box(k, E, Vector3(0, 0.516, z), Vector3(1.11, 0.135, 0.15), 0.009)
			if j < 10:
				var s := 1.0 if (j + face) % 2 == 0 else -1.0
				_beam(k, S if (j + face) % 7 != 0 else R,
					Vector3(-s * 0.501, 0.506, z),
					Vector3(s * 0.501, 0.506, z + pitch), 0.087, 0.087)
			k.pop()
		if j % 2 == 0:
			_box(k, E, Vector3(0, -0.20, z), Vector3(1.02, 0.12, 0.17), 0.009)
			for x: float in [-0.285, 0.02, 0.285]:
				_box(k, O if j == 4 else S, Vector3(x, -0.083, z), Vector3(0.17, 0.23, 0.12), 0.012)
	for i: int in 3:
		var x := -0.285 + i * 0.285
		var r := 0.092 if i == 0 else 0.069
		var c := ROT if i == 0 else (GELB if i == 1 else M)
		_pipe(k, c, Vector3(x, 0.046, -8.29), Vector3(x, 0.046, 8.29), r, 12)
		for z: float in [-8.11, -3.28, 0.0, 3.28, 8.11]:
			_cyl(k, E, Vector3(x, 0.046, z), Z, r + 0.028, 0.145)
			_cyl(k, M, Vector3(x, 0.046, z + 0.049), Z, r + 0.037, 0.055)
	for z: float in [-8.19, 8.19]:
		for s: float in [-1.0, 1.0]:
			_box(k, G, Vector3(s * 0.469, 0, z), Vector3(0.138, 1.04, 0.19), 0.012)
			for y: float in [-0.37, 0.37]:
				_bolt(k, Vector3(s * 0.469, y, z + signf(z) * 0.095), Z * signf(z), 0.036)


static func _gr_zelle(k: MeshKit) -> void:
	# Außenhaut, die Wandstärke beträgt 120 mm.
	for sy: float in [-1.0, 1.0]:
		_box(k, G, Vector3(0, sy * 1.34, 0), Vector3(4, 0.12, 5), 0.012)
	_box(k, H, Vector3(-1.94, 0, 0), Vector3(0.12, 2.58, 5), 0.01)
	_box(k, H, Vector3(0, 0, 2.44), Vector3(3.78, 2.58, 0.12), 0.009)
	# Tür von y=-1.24 bis y=0.76.
	for s: float in [-1.0, 1.0]:
		_box(k, H, Vector3(s * 1.24, 0, -2.44), Vector3(1.28, 2.58, 0.12), 0.009)
	_box(k, H, Vector3(0, 1.025, -2.44), Vector3(1.22, 0.53, 0.12), 0.007)
	_box(k, E, Vector3(0, -1.275, -2.44), Vector3(1.22, 0.07, 0.12), 0.006)
	# Fensteröffnung an +X.
	for s: float in [-1.0, 1.0]:
		_box(k, H, Vector3(1.94, 0, s * 1.5), Vector3(0.12, 2.58, 2.0), 0.009)
	_box(k, H, Vector3(1.94, -0.735, 0), Vector3(0.12, 1.11, 1.02), 0.006)
	_box(k, H, Vector3(1.94, 0.905, 0), Vector3(0.12, 0.77, 1.02), 0.006)
	k.push_x(Transform3D(Basis(-Z, Y, X), Vector3(1.902, 0.17, 0)))
	k.mat(E, 0.57, 0.58).frame(MeshKit.round_rect(1.22, 0.92, 0.10), MeshKit.round_rect(1.012, 0.712, 0.006), 0.116)
	k.pop()
	# Eingelassene Türzarge und Griffe.
	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3(s * 0.665, -0.23, -2.397), Vector3(0.128, 2.15, 0.146), 0.009)
		_box(k, O, Vector3(s * 0.704, 0.48, -2.329), Vector3(0.075, 0.37, 0.062), 0.006)
		k.mat(M, 0.71, 0.42).tube(PackedVector3Array([
			Vector3(s * 0.81, -0.29, -2.39),
			Vector3(s * 0.81, -0.23, -2.235),
			Vector3(s * 0.81, 0.15, -2.235),
			Vector3(s * 0.81, 0.21, -2.39)
		]), 0.031, 10)
	_box(k, E, Vector3(0, 0.831, -2.395), Vector3(1.45, 0.14, 0.15), 0.008)
	# Ausgeblichene Innenverkleidung mit breitem, unterbrochenem Farbbandsatz.
	for i: int in 6:
		var z := -1.975 + 0.79 * i
		_box(k, CREME, Vector3(-1.872, 0, z), Vector3(0.055, 2.49, 0.783), 0.005)
		_box(k, OCKER, Vector3(-1.846, 0.4, z), Vector3(0.056, 0.34, 0.776), 0.005)
		_box(k, OCKER, Vector3(-1.846, 0.70, z), Vector3(0.056, 0.082, 0.776), 0.005)
	for i: int in 5:
		var x := -1.48 + 0.74 * i
		_box(k, CREME, Vector3(x, 0, 2.369), Vector3(0.733, 2.49, 0.056), 0.006)
		_box(k, OCKER, Vector3(x, 0.4, 2.34), Vector3(0.728, 0.34, 0.058), 0.005)
	for s: float in [-1.0, 1.0]:
		_box(k, CREME, Vector3(1.87, 0, s * 1.45), Vector3(0.055, 2.48, 1.79), 0.006)
		_box(k, OCKER, Vector3(1.844, 0.4, s * 1.45), Vector3(0.055, 0.34, 1.78), 0.005)
		_box(k, E, Vector3(s * 1.81, -1.211, 0), Vector3(0.12, 0.15, 4.74), 0.009)
	# Wandkoje und festgezurrtes Polster.
	_box(k, S, Vector3(-1.394, -0.68, 0.69), Vector3(0.94, 0.135, 2.31), 0.024)
	_box(k, Color("777e70"), Vector3(-1.39, -0.54, 0.69), Vector3(0.875, 0.19, 2.22), 0.07)
	_box(k, Color("b9ae91"), Vector3(-1.405, -0.405, 1.45), Vector3(0.68, 0.15, 0.48), 0.069)
	for z: float in [-0.21, 0.83]:
		_box(k, Color("55594c"), Vector3(-1.39, -0.448, z), Vector3(0.89, 0.067, 0.105), 0.01)
		_box(k, E, Vector3(-0.949, -0.56, z), Vector3(0.069, 0.27, 0.11), 0.009)
		_beam(k, S, Vector3(-1.84, -1.17, z), Vector3(-1.08, -0.724, z), 0.084, 0.087)
	# Spind mit Belüftungslamellen und eingelassenem Verschluss.
	_box(k, S, Vector3(-1.49, -0.197, -1.51), Vector3(0.745, 2.15, 1.08), 0.028)
	_box(k, E, Vector3(-1.112, -0.19, -1.51), Vector3(0.077, 2.02, 0.98), 0.014)
	_box(k, G, Vector3(-1.064, -0.19, -1.51), Vector3(0.075, 1.95, 0.924), 0.018)
	for j: int in 6:
		_box(k, D, Vector3(-1.025, 0.38 + j * 0.061, -1.51), Vector3(0.055, 0.032, 0.55), 0.005)
	_box(k, E, Vector3(-1.012, -0.13, -1.84), Vector3(0.075, 0.32, 0.14), 0.015)
	_box(k, M, Vector3(-0.968, -0.13, -1.84), Vector3(0.071, 0.19, 0.066), 0.009)
	for z: float in [-1.8, -0.6, 0.6, 1.8]:
		_box(k, E, Vector3(0.35, 1.245, z), Vector3(1.14, 0.10, 0.23), 0.018)
		_box(k, CREME, Vector3(0.35, 1.184, z), Vector3(0.95, 0.055, 0.15), 0.014)


# Abgerundeter Gangquerschnitt mit vier geraden Feldern.
static func _gang_ecke(k: MeshKit, sx: float, sy: float, z0: float, z1: float) -> void:
	var poly := PackedVector2Array()
	for i: int in 7:
		var v := Vector2.from_angle(PI * 0.5 * i / 6.0)
		poly.push_back(Vector2(1.89, 1.035) + v * 0.635)
	for i: int in range(6, -1, -1):
		var v := Vector2.from_angle(PI * 0.5 * i / 6.0)
		poly.push_back(Vector2(1.89, 1.035) + v * 0.425)
	k.push(Vector3(0, 0, (z0 + z1) * 0.5), Vector3.ZERO, Vector3(sx, sy, 1))
	k.mat(S, 0.55, 0.57).extrude(poly, z1 - z0, 0.007)
	k.pop()


static func _gang_rippe(k: MeshKit, z: float, paint: Color) -> void:
	k.push(Vector3(0, 0, z))
	k.mat(paint, 0.55, 0.57)
	k.frame(MeshKit.round_rect(5.2, 3.6, 0.76, 5), MeshKit.round_rect(4.94, 3.25, 0.61, 5), 0.145)
	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3(s * 2.514, -0.74, 0), Vector3(0.156, 0.34, 0.24), 0.01)
		_box(k, O, Vector3(s * 2.535, -0.74, 0), Vector3(0.125, 0.20, 0.265), 0.012)
	k.pop()


# Aufgebogene Dachzungen, in -Z zunehmend aus der Hülle herausgeschält.
static func _gang_zunge(k: MeshKit, left: float, right: float, start: float, length: float, seed: int) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var cols := 10
	var rows := 9
	var teeth := PackedFloat32Array([0.13, 0.34, 0.08, 0.23, 0.0, 0.27, 0.11, 0.39, 0.17, 0.06])
	for j: int in rows:
		var t := float(j) / (rows - 1)
		for i: int in cols:
			var u := float(i) / (cols - 1)
			var z := start - t * (length - teeth[(i + seed) % cols])
			var x := lerpf(left, right, u)
			var lift := t * t * (0.125 + 0.025 * sin(u * PI * 2.0 + seed))
			var p := Vector3(x, 1.575 + lift, z)
			a.push_back(p + Y * 0.071)
			b.push_back(p - Y * 0.071)
	_skin(k, a, b, cols, rows, H if seed % 2 == 0 else G, E, true, seed)


static func _gang(k: MeshKit, broken: bool) -> void:
	var half := 2.5 if broken else 3.0
	var length := half * 2.0
	var start := -half
	var roof_start := 0.15 if broken else start
	# Bodenplatte mit vertiefter Mittelrinne.
	_box(k, S, Vector3(0, -1.595, 0), Vector3(3.82, 0.15, length), 0.012)
	for s: float in [-1.0, 1.0]:
		_box(k, G, Vector3(s * 1.047, -1.465, 0), Vector3(1.724, 0.15, length), 0.012)
		_box(k, E, Vector3(s * 0.202, -1.424, 0), Vector3(0.079, 0.13, length - 0.02), 0.009)
		_box(k, S, Vector3(s * 0.129, -1.504, 0), Vector3(0.062, 0.09, length - 0.02), 0.006)
		_gang_ecke(k, s, -1.0, start, half)
		_gang_ecke(k, s, 1.0, roof_start, half)
		# Zwei durchgehende Fensterbänder mit zurückgesetzten Scheiben.
		_box(k, H, Vector3(s * 2.42, -0.654, 0), Vector3(0.21, 0.79, length), 0.012)
		_box(k, G, Vector3(s * 2.42, 0.819, 0), Vector3(0.21, 0.46, length), 0.012)
		for y: float in [-0.245, 0.58]:
			_box(k, E, Vector3(s * 2.4, y, 0), Vector3(0.23, 0.109, length), 0.009)
		var bays := 4 if broken else 5
		var pitch := length / bays
		for j: int in bays:
			var z := start + (j + 0.5) * pitch
			if not (broken and j == 0):
				_box(k, Color("344e55"), Vector3(s * 2.378, 0.167, z), Vector3(0.108, 0.766, pitch - 0.062), 0.012)
				_box(k, Color("48636a"), Vector3(s * 2.435, 0.388, z), Vector3(0.055, 0.14, pitch - 0.15), 0.006)
			_box(k, S, Vector3(s * 2.412, 0.16, z + pitch * 0.5 - 0.05), Vector3(0.222, 0.88, 0.104), 0.009)
		_box(k, S, Vector3(s * 2.42, 0.16, start + 0.05), Vector3(0.21, 0.9, 0.10), 0.008)
		# Handlauf und Konsolen bleiben außerhalb des freien Gangprofils.
		_pipe(k, M, Vector3(s * 2.032, -0.26, start + 0.07), Vector3(s * 2.032, -0.26, half - 0.07), 0.046)
		for j: int in bays + 1:
			var z := lerpf(start + 0.11, half - 0.11, float(j) / bays)
			_box(k, E, Vector3(s * 2.18, -0.293, z), Vector3(0.34, 0.10, 0.105), 0.012)
			_cyl(k, O if j == 1 else S, Vector3(s * 2.032, -0.26, z), Z, 0.067, 0.105)
		# Gekapselte Leitungen entlang des unteren Schulterbogens.
		_pipe(k, M, Vector3(s * 2.327, -1.453, start + 0.02), Vector3(s * 2.327, -1.453, half - 0.02), 0.089)
		_pipe(k, GELB, Vector3(s * 2.151, -1.585, start + 0.02), Vector3(s * 2.151, -1.585, half - 0.02), 0.048)
		for j: int in 4:
			var z := lerpf(start + 0.19, half - 0.19, j / 3.0)
			_cyl(k, E, Vector3(s * 2.327, -1.453, z), Z, 0.119, 0.119)
			_box(k, S, Vector3(s * 2.18, -1.49, z), Vector3(0.33, 0.26, 0.11), 0.012)
	_box(k, H, Vector3(0, 1.565, (roof_start + half) * 0.5), Vector3(3.82, 0.21, half - roof_start), 0.013)
	for s: float in [-1.0, 1.0]:
		_box(k, G, Vector3(s * 0.935, 1.682, (roof_start + half) * 0.5), Vector3(1.81, 0.075, half - roof_start - 0.04), 0.012)
		_box(k, E, Vector3(s * 1.51, 1.432, (roof_start + half) * 0.5), Vector3(0.15, 0.10, half - roof_start - 0.03), 0.009)
	for j: int in 12:
		var z := lerpf(start + 0.12, half - 0.12, j / 11.0)
		_box(k, M, Vector3(0, -1.456, z), Vector3(0.37, 0.066, 0.078), 0.005)
	if broken:
		for z: float in [0.29, 1.38, 2.425]:
			_gang_rippe(k, z, S)
		_gang_zunge(k, -1.91, -1.14, 0.20, 1.52, 1)
		_gang_zunge(k, -1.145, -0.36, 0.20, 0.83, 2)
		_gang_zunge(k, -0.365, 0.29, 0.20, 0.53, 3)
		_gang_zunge(k, 0.285, 1.21, 0.20, 1.10, 4)
		_gang_zunge(k, 1.205, 1.91, 0.20, 1.88, 5)
		for s: float in [-1.0, 1.0]:
			# Aufgerissene Seitenwangen und abgebrochene Innenverkleidung.
			var poly := PackedVector2Array([
				Vector2(-2.5, 0.81), Vector2(-2.5, 1.05),
				Vector2(-2.28, 1.26), Vector2(-2.05, 1.10),
				Vector2(-1.86, 1.39), Vector2(-1.61, 1.19),
				Vector2(-1.33, 1.51), Vector2(-1.09, 1.27),
				Vector2(-0.75, 1.44), Vector2(-0.47, 1.32),
				Vector2(0.19, 1.54), Vector2(0.19, 0.81)
			])
			k.push_x(Transform3D(Basis(Z, Y, -X), Vector3(s * 2.36, 0, 0)))
			k.mat(G if s > 0.0 else R, 0.49, 0.65).extrude(poly, 0.14, 0.009)
			k.pop()
			k.mat(GELB, 0.39, 0.63).tube(PackedVector3Array([
				Vector3(s * 2.27, 1.07, 0.37),
				Vector3(s * 2.25, 1.25, -0.15),
				Vector3(s * 2.32, 1.32, -0.64),
				Vector3(s * 2.40, 1.23, -0.93)
			]), 0.035, 8)
	else:
		for z: float in [-2.925, -1.5, 0.0, 1.5, 2.925]:
			_gang_rippe(k, z, S if z != 0.0 else E)


static func _gw_segment(k: MeshKit) -> void:
	_gang(k, false)


static func _gw_segment_bruch(k: MeshKit) -> void:
	_gang(k, true)


# Geschlossener Keilring. Beide Stirnflächen folgen derselben linearen
# Tiefenfunktion mit entgegengesetztem Vorzeichen.
static func _keilring(k: MeshKit, outer: PackedVector2Array, inner: PackedVector2Array, factor: float, inset: float, paint: Color) -> void:
	var n := outer.size()
	var ao := PackedVector3Array()
	var ai := PackedVector3Array()
	var bo := PackedVector3Array()
	var bi := PackedVector3Array()
	for i: int in n:
		var p := outer[i]
		var q := inner[i]
		var hp := (0.525 + p.x * 0.275 / 2.7) * factor - inset
		var hq := (0.525 + q.x * 0.275 / 2.7) * factor - inset
		ao.push_back(Vector3(p.x, p.y, hp))
		ai.push_back(Vector3(q.x, q.y, hq))
		bo.push_back(Vector3(p.x, p.y, -hp))
		bi.push_back(Vector3(q.x, q.y, -hq))
	for i: int in n:
		var j := (i + 1) % n
		var normal := Vector3(outer[i].x - inner[i].x, outer[i].y - inner[i].y, 0)
		k.mat(paint, 0.61, 0.55)
		_face(k, ao[i], ao[j], ai[j], ai[i], Z, 0.5)
		_face(k, bo[i], bo[j], bi[j], bi[i], -Z, 0.5)
		k.mat(S, 0.57, 0.59)
		_face(k, ao[i], bo[i], bo[j], ao[j], normal, 0.45)
		k.mat(E, 0.56, 0.61)
		_face(k, ai[i], ai[j], bi[j], bi[i], -normal, 0.4)


static func _gw_gelenk(k: MeshKit) -> void:
	_keilring(k, MeshKit.round_rect(5.4, 3.8, 0.79, 7), MeshKit.round_rect(4.16, 2.84, 0.23, 7), 1.0, 0.0, S)
	_keilring(k, MeshKit.round_rect(5.28, 3.68, 0.74, 7), MeshKit.round_rect(4.04, 2.74, 0.18, 7), 0.86, 0.0, K)
	_keilring(k, MeshKit.round_rect(4.33, 2.98, 0.30, 7), MeshKit.round_rect(3.92, 2.66, 0.095, 7), 0.94, 0.008, M)
	for sy: float in [-1.0, 1.0]:
		for x: float in [-1.65, -0.55, 0.55, 1.65]:
			var h := 0.525 + x * 0.275 / 2.7
			_box(k, E, Vector3(x, sy * 1.755, 0), Vector3(0.32, 0.26, h * 1.71), 0.018)
			_box(k, O, Vector3(x, sy * 1.79, 0), Vector3(0.18, 0.206, h * 1.89), 0.018)
			for sz: float in [-1.0, 1.0]:
				var z := sz * (h - 0.067)
				_box(k, O, Vector3(x, sy * 1.638, z), Vector3(0.246, 0.37, 0.113), 0.015)
				_bolt(k, Vector3(x, sy * 1.564, z + 0.055 * sz), Z * sz, 0.034)
		for sx: float in [-1.0, 1.0]:
			var h := 0.525 + sx * 2.50 * 0.275 / 2.7
			_box(k, E, Vector3(sx * 2.55, sy * 0.85, 0), Vector3(0.27, 0.35, h * 1.76), 0.018)
			_box(k, O, Vector3(sx * 2.59, sy * 0.85, 0), Vector3(0.21, 0.196, h * 1.91), 0.012)
			_cyl(k, M, Vector3(sx * 2.59, sy * 0.85, 0), Y, 0.057, 0.40, 10)
	for sx: float in [-1.0, 1.0]:
		var h := 0.525 + sx * 2.42 * 0.275 / 2.7
		for sz: float in [-1.0, 1.0]:
			for y: float in [-0.5, 0.0, 0.5]:
				_bolt(k, Vector3(sx * 2.42, y, sz * h), Z * sz, 0.035)


static func _gw_speiche(k: MeshKit) -> void:
	_ring(k, G, Vector3.ZERO, Z, 0.728, 0.606, 9.0, 32)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_box(k, S, Vector3(sx * 0.871, sy * 0.871, 0), Vector3(0.158, 0.158, 8.98), 0.016)
	for j: int in 7:
		var z := -4.38 + j * 1.46
		_ring(k, E if j % 2 == 0 else S, Vector3(0, 0, z), Z, 0.825, 0.697, 0.165, 24)
		for face: int in 4:
			k.push(Vector3.ZERO, Vector3(0, 0, 90.0 * face))
			_box(k, S, Vector3(0, 0.861, z), Vector3(1.81, 0.135, 0.14), 0.01)
			_box(k, O if j == 3 else E, Vector3(0, 0.795, z), Vector3(0.256, 0.22, 0.194), 0.012)
			if j < 6:
				var s := 1.0 if (face + j) % 2 == 0 else -1.0
				_beam(k, S if (face + j) % 5 != 1 else G,
					Vector3(-s * 0.856, 0.846, z),
					Vector3(s * 0.856, 0.846, z + 1.46), 0.096, 0.096)
			k.pop()
	for sz: float in [-1.0, 1.0]:
		_ring(k, M, Vector3(0, 0, sz * 4.40), Z, 0.89, 0.61, 0.196, 32)
		_ring(k, K, Vector3(0, 0, sz * 4.437), Z, 0.71, 0.606, 0.12, 32)
		for i: int in 8:
			var angle := TAU * i / 8.0
			var p := Vector3(cos(angle) * 0.791, sin(angle) * 0.791, sz * 4.493)
			_bolt(k, p, Z * sz, 0.027)


# Achtkantige Nabe mit geraden Anschlussfeldern und vier abgeschrägten
# Längswänden. Der seitliche Anschluss durchbricht die ganze Wand.
static func _gw_nabe(k: MeshKit) -> void:
	var outer := PackedVector2Array([
		Vector2(2.18, 1.26), Vector2(1.26, 2.18),
		Vector2(-1.26, 2.18), Vector2(-2.18, 1.26),
		Vector2(-2.18, -1.26), Vector2(-1.26, -2.18),
		Vector2(1.26, -2.18), Vector2(2.18, -1.26)
	])
	var inner := PackedVector2Array([
		Vector2(1.98, 1.175), Vector2(1.175, 1.98),
		Vector2(-1.175, 1.98), Vector2(-1.98, 1.175),
		Vector2(-1.98, -1.175), Vector2(-1.175, -1.98),
		Vector2(1.175, -1.98), Vector2(1.98, -1.175)
	])
	for i: int in 8:
		if i == 3:
			continue
		var j := (i + 1) % 8
		var poly := PackedVector2Array([outer[i], outer[j], inner[j], inner[i]])
		k.push(Vector3(0, 0, 0.18))
		k.mat(H if i % 2 == 1 else G, 0.47, 0.61).extrude(poly, 4.38, 0.008)
		k.pop()
	# Gerade -X-Wand mit mittiger Durchgangsbohrung.
	k.push_x(Transform3D(Basis(Z, Y, -X), Vector3(-2.08, 0, 0)))
	_hole_plate(k, G, 4.04, 2.52, 0.658, 0.20, 32)
	k.pop()
	_box(k, G, Vector3(-2.08, 0, 2.19), Vector3(0.20, 2.52, 0.36), 0.007)
	_ring(k, E, Vector3(-2.176, 0, 0), X, 0.958, 0.658, 0.218, 32)
	_ring(k, M, Vector3(-2.242, 0, 0), X, 0.875, 0.657, 0.116, 32)
	_ring(k, K, Vector3(-2.215, 0, 0), X, 0.766, 0.655, 0.127, 32)
	# Hinterer geschlossener Deckel mit innerer Gegenplatte.
	k.push(Vector3(0, 0, 2.39))
	k.mat(S, 0.48, 0.60).extrude(outer, 0.22, 0.018)
	k.pop()
	_ring(k, E, Vector3(0, 0, 2.284), Z, 1.52, 1.35, 0.16, 24)
	# Frontschott mit 32 radialen Abschnitten.
	var front := PackedVector2Array()
	var bore := PackedVector2Array()
	for i: int in 8:
		for n: int in 4:
			var p := outer[i].lerp(outer[(i + 1) % 8], n / 4.0)
			front.push_back(p)
			bore.push_back(p.normalized() * 0.72)
	k.push(Vector3(0, 0, -1.972))
	k.mat(G, 0.53, 0.62).frame(front, bore, 0.196)
	k.pop()
	_ring(k, S, Vector3(0, 0, -2.143), Z, 1.35, 0.711, 0.32, 32)
	_ring(k, E, Vector3(0, 0, -2.317), Z, 1.205, 0.708, 0.236, 32)
	_ring(k, M, Vector3(0, 0, -2.421), Z, 1.119, 0.709, 0.158, 32)
	_ring(k, K, Vector3(0, 0, -2.429), Z, 0.896, 0.706, 0.137, 32)
	for i: int in 12:
		var angle := TAU * i / 12.0
		var v := Vector3(cos(angle), sin(angle), 0)
		_bolt(k, v * 1.251 - Z * 2.302, -Z, 0.039)
		if i % 2 == 0:
			k.push(v * 1.39 - Z * 2.142, Vector3(0, 0, rad_to_deg(angle)))
			_box(k, E, Vector3.ZERO, Vector3(0.49, 0.24, 0.177), 0.016)
			_box(k, O, Vector3(-0.064, 0, -0.077), Vector3(0.32, 0.167, 0.122), 0.014)
			k.pop()
	for i: int in 8:
		var angle := TAU * i / 8.0
		_bolt(k, Vector3(-2.286, cos(angle) * 0.811, sin(angle) * 0.811), -X, 0.033)
	for z: float in [-1.75, 1.84]:
		k.push(Vector3(0, 0, z))
		var collar := PackedVector2Array()
		var seat := PackedVector2Array()
		for p: Vector2 in outer:
			collar.push_back(p * (2.3 / 2.18))
			seat.push_back(p * 0.98)
		k.mat(S, 0.58, 0.56).frame(collar, seat, 0.178)
		k.pop()
	for sy: float in [-1.0, 1.0]:
		for x: float in [-0.82, 0.82]:
			_box(k, E, Vector3(x, sy * 2.207, 0.03), Vector3(0.17, 0.162, 3.65), 0.016)
			_box(k, M, Vector3(x, sy * 2.247, 0.25), Vector3(0.083, 0.104, 2.71), 0.012)
		_box(k, S, Vector3(2.206, sy * 0.74, 0.03), Vector3(0.166, 0.23, 3.63), 0.016)
		_pipe(k, GELB if sy > 0.0 else M, Vector3(2.219, sy * 0.46, -1.71), Vector3(2.219, sy * 0.46, 1.84), 0.065)
		for z: float in [-1.3, 0.0, 1.3]:
			_box(k, E, Vector3(2.208, sy * 0.56, z), Vector3(0.164, 0.34, 0.106), 0.012)


# Eine Solarzelle mit abgebrochener Ecke und erhaltenem Kontaktsteg.
static func _solarzelle(k: MeshKit, w: float, length: float, seed: int) -> void:
	var a := w * 0.5
	var b := length * 0.5
	var c := Color("344959")
	if seed % 5 == 0:
		c = Color("435868")
	elif seed % 5 == 2:
		c = Color("293d50")
	var poly := PackedVector2Array([
		Vector2(-a, -b + 0.026), Vector2(-a + 0.026, -b),
		Vector2(a - 0.026, -b), Vector2(a, -b + 0.026),
		Vector2(a, b - 0.026), Vector2(a - 0.026, b),
		Vector2(-a + 0.026, b), Vector2(-a, b - 0.026)
	])
	if seed % 4 == 1 or seed % 7 == 0:
		poly = PackedVector2Array([
			Vector2(-a, -b + 0.026), Vector2(-a + 0.026, -b),
			Vector2(a - 0.026, -b), Vector2(a, -b + 0.026),
			Vector2(a, -b * 0.06), Vector2(a * 0.63, b * 0.18),
			Vector2(a * 0.48, b * 0.05), Vector2(a * 0.17, b * 0.61),
			Vector2(-a * 0.13, b * 0.48), Vector2(-a * 0.42, b),
			Vector2(-a + 0.026, b), Vector2(-a, b - 0.026)
		])
	k.push_x(Transform3D(Basis(X, Z, -Y), Vector3.ZERO))
	k.mat(c, 0.43, 0.34).extrude(poly, 0.059, 0.004)
	k.pop()
	_box(k, Color("778a92"), Vector3(-a * 0.67, 0.017, 0), Vector3(0.018, 0.052, length - 0.08), 0.002)


static func _solar_feld(k: MeshKit, side: float, width: float, seed: int) -> void:
	# Zwei Reihen beiderseits des Hauptmasts.
	for sz: float in [-1.0, 1.0]:
		_box(k, E, Vector3(0, -0.045, sz * 0.868), Vector3(width, 0.09, 1.43), 0.012)
		_box(k, S, Vector3(0, 0.005, sz * 1.548), Vector3(width, 0.13, 0.104), 0.012)
		_box(k, M, Vector3(0, 0.012, sz * 0.207), Vector3(width, 0.105, 0.09), 0.008)
		for i: int in 5:
			var x := (i - 2) * (width - 0.112) / 5.0
			for j: int in 2:
				var code := seed + i * 13 + j * 7 + (4 if sz > 0.0 else 0)
				var z := sz * (0.535 + j * 0.631)
				if code % 11 == 3 or code % 13 == 6:
					_box(k, R, Vector3(x, -0.002, z), Vector3(0.074, 0.055, 0.52), 0.006)
					continue
				k.push(Vector3(x, 0.022, z), Vector3(0, 180 if side < 0.0 else 0, 0))
				_solarzelle(k, (width - 0.112) / 5.0 - 0.024, 0.602, code)
				k.pop()
		for sx: float in [-1.0, 1.0]:
			_box(k, S, Vector3(sx * (width * 0.5 - 0.036), 0, sz * 0.866), Vector3(0.075, 0.138, 1.43), 0.009)
		_box(k, E, Vector3(0, -0.095, sz * 0.83), Vector3(0.116, 0.086, 1.48), 0.009)
		_box(k, O, Vector3(0, -0.078, sz * 0.23), Vector3(0.211, 0.134, 0.173), 0.014)


static func _gw_solar(k: MeshKit) -> void:
	# Zwei um die Z-Achse geknickte Flügelhälften. Das Gelenk liegt
	# unterhalb der Außenkanten, der Mast folgt dem Knick.
	for s: float in [-1.0, 1.0]:
		var angle := s * 2.75
		k.push(Vector3(s * 2.245, 0.0, 0), Vector3(0, 0, angle))
		_cyl(k, S, Vector3.ZERO, X, 0.137, 4.49, 16)
		_cyl(k, E, Vector3(0, 0, 0), X, 0.149, 0.31, 16)
		for i: int in 2:
			var x := (i - 0.5) * 2.227
			k.push(Vector3(x, 0, 0))
			_solar_feld(k, s, 2.215, i * 19 + (2 if s > 0.0 else 7))
			k.pop()
		for x: float in [-2.106, -0.12, 0.12, 2.106]:
			_cyl(k, O if absf(x) > 2.0 else M, Vector3(x, 0, 0), X, 0.158, 0.099, 12)
		_pipe(k, GELB, Vector3(-2.21, -0.082, 0.14), Vector3(2.21, -0.082, 0.14), 0.033, 8)
		k.pop()
	_cyl(k, E, Vector3(0, -0.103, 0), Z, 0.145, 0.62, 16)
	for sz: float in [-1.0, 1.0]:
		_cyl(k, O, Vector3(0, -0.103, sz * 0.265), Z, 0.147, 0.097, 16)
		_cyl(k, M, Vector3(0, -0.103, sz * 0.327), Z, 0.092, 0.058, 12)
		_bolt(k, Vector3(0, -0.103, sz * 0.356), Z * sz, 0.042)

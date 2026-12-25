extends RefCounted

const H := Color("a3a39a")
const G := Color("8d8f89")
const S := Color("5d7480")
const E := Color("394b55")
const D := Color("303b40")
const R := Color("7a5038")
const OX := Color("593d30")
const B := Color("c3c6bf")
const M := Color("98a5a7")
const U := Color("191e20")
const O := Color("ea7a26")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const RUSS := Color("272928")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"gh_rahmen_v",
		"gh_rahmen_h",
		"gh_laengs",
		"gh_duese",
		"gh_huelle_a",
		"gh_huelle_b",
		"gh_kammer",
		"gt_gitter",
		"gt_kugel",
		"gt_kugel_offen",
		"gt_kugel_halb",
		"gt_kopf"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"gh_rahmen_v": _rahmen_v(k)
		"gh_rahmen_h": _rahmen_h(k)
		"gh_laengs": _laengs(k)
		"gh_duese": _duese(k)
		"gh_huelle_a": _huelle_a(k)
		"gh_huelle_b": _huelle_b(k)
		"gh_kammer": _kammer(k)
		"gt_gitter": _gitter(k)
		"gt_kugel": _kugel(k)
		"gt_kugel_offen": _kugel_offen(k)
		"gt_kugel_halb": _kugel_halb(k)
		"gt_kopf": _kopf(k)
	return k.recenter()


static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.012) -> void:
	k.mat(c, 0.47, 0.61).box(size, bevel, p)


static func _cyl(k: MeshKit, c: Color, p: Vector3, axis: Vector3, radius: float, length: float, sides := 16, bevel := 0.006) -> void:
	k.mat(c, 0.65, 0.49).push_dir(p, axis).cyl(radius, length, sides, bevel).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, radius := 0.04) -> void:
	k.mat(M, 0.85, 0.37).bolt(p - axis.normalized() * radius * 0.29, axis, radius)


static func _pipe(k: MeshKit, c: Color, points: PackedVector3Array, radius: float, sides := 10, subdivisions := 3) -> void:
	k.mat(c, 0.27 if c == U else 0.48, 0.73 if c == U else 0.55)
	k.tube(MeshKit.smooth_points(points, subdivisions), radius, sides)


static func _bar(k: MeshKit, c: Color, a: Vector3, b: Vector3, width: float, depth: float, bevel := 0.012) -> void:
	var v := b - a
	k.push_dir((a + b) * 0.5, v)
	_box(k, c, Vector3.ZERO, Vector3(width, v.length(), depth), bevel)
	k.pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, ro: float, ri: float, height: float, sides := 32) -> void:
	var h := height * 0.5
	var b := minf(0.014, minf(height * 0.2, (ro - ri) * 0.22))
	k.mat(c, 0.62, 0.51).push_dir(p, axis)
	k.lathe(PackedVector2Array([
		Vector2(ro - b, -h), Vector2(ro, -h + b),
		Vector2(ro, h - b), Vector2(ro - b, h),
		Vector2(ri, h), Vector2(ri, -h),
		Vector2(ro - b, -h)
	]), sides, 28.0)
	k.pop()


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.000000000001:
		n = hint
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge), k.vert(d, n, edge))


static func _skin_face(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, q: int, r: int, s: int, t: int, outside: Color, inside: Color) -> void:
	var n := a[q] + a[r] + a[s] + a[t] - b[q] - b[r] - b[s] - b[t]
	k.mat(outside, 0.46, 0.64)
	_face(k, a[q], a[r], a[s], a[t], n)
	k.mat(inside, 0.52, 0.69)
	_face(k, b[q], b[r], b[s], b[t], -n)


static func _edge(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, q: int, r: int, hint: Vector3, c: Color) -> void:
	k.mat(c, 0.79 if c == B else 0.49, 0.42 if c == B else 0.73)
	_face(k, a[q], a[r], b[r], b[q], hint, 0.95)


static func _oct(hx: float, hy: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(hx, hy - cut), Vector2(hx - cut, hy),
		Vector2(-hx + cut, hy), Vector2(-hx, hy - cut),
		Vector2(-hx, -hy + cut), Vector2(-hx + cut, -hy),
		Vector2(hx - cut, -hy), Vector2(hx, -hy + cut)
	])


static func _rect8(hx: float, hy: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(hx, hy), Vector2(hx * 0.78, hy),
		Vector2(-hx, hy), Vector2(-hx, hy * 0.78),
		Vector2(-hx, -hy), Vector2(-hx * 0.78, -hy),
		Vector2(hx, -hy), Vector2(hx, -hy * 0.78)
	])


static func _frame(k: MeshKit, c: Color, outer: PackedVector2Array, inner: PackedVector2Array, z: float, depth: float) -> void:
	k.mat(c, 0.54, 0.57).push(Z * z).frame(outer, inner, depth).pop()


# Massive Siebensegment-Ziffern mit eingelassener Rückseite.
static func _number(k: MeshKit, text: String, p: Vector3, height: float, c: Color) -> void:
	var masks := PackedInt32Array([63, 6, 91, 79, 102, 109, 125, 7, 127, 111])
	var pitch := height * 0.73
	var w := height * 0.53
	var stroke := height * 0.105
	for i: int in text.length():
		var digit := text.substr(i, 1).to_int()
		var center := p + X * ((float(i) - (text.length() - 1) * 0.5) * pitch)
		for j: int in 7:
			if (masks[digit] & (1 << j)) == 0:
				continue
			var offset := Vector3.ZERO
			var size := Vector3.ZERO
			if j == 0 or j == 3 or j == 6:
				offset.y = (height - stroke) * (0.5 if j == 0 else (-0.5 if j == 3 else 0.0))
				size = Vector3(w - stroke * 0.65, stroke, 0.052)
			else:
				offset.x = (w - stroke) * (0.5 if j == 1 or j == 2 else -0.5)
				offset.y = height * (0.244 if j == 1 or j == 5 else -0.244)
				size = Vector3(stroke, height * 0.5 - stroke * 0.83, 0.055)
			_box(k, c, center + offset, size, 0.005)


# Doppel-T-Profil in der lokalen XY-Ebene, Flansche in Z.
static func _ibeam(k: MeshKit, a: Vector3, b: Vector3, width: float, depth: float, c: Color) -> void:
	var v := b - a
	var along := v.normalized()
	var across := along.cross(Z).normalized()
	k.push_x(Transform3D(Basis(across, along, Z), (a + b) * 0.5))
	var flange := minf(depth * 0.24, 0.095)
	_box(k, E, Vector3.ZERO, Vector3(width * 0.31, v.length(), depth - flange * 1.65), 0.012)
	for s: float in [-1.0, 1.0]:
		_box(k, c, Z * s * (depth - flange) * 0.5, Vector3(width, v.length(), flange), 0.014)
	k.pop()


# Abgerissene Profilenden. Jede Lage hat eine eigene Zahnfolge.
static func _stump(k: MeshKit, p: Vector3, angle: float, seed: int) -> void:
	k.push(p, Vector3(0, 0, angle))
	var teeth := PackedFloat32Array([0.0, 0.12, 0.044, 0.18, 0.074, 0.149, 0.026, 0.095, 0.012])
	for part: int in 3:
		var outer := PackedVector3Array()
		var inner := PackedVector3Array()
		var cols := teeth.size()
		for j: int in 4:
			var t := float(j) / 3.0
			for i: int in cols:
				var u := float(i) / float(cols - 1) - 0.5
				var tooth := teeth[(i + part * 3 + seed) % cols]
				var zz := lerpf(0.15, -0.28, t)
				if j == 3:
					zz = -0.5 + tooth
				var bend := t * t * (0.046 + seed * 0.008)
				if part == 0:
					var v := Vector3(bend, u * 0.47, zz)
					outer.push_back(v + X * 0.035)
					inner.push_back(v - X * 0.035)
				else:
					var sy := 1.0 if part == 1 else -1.0
					var v := Vector3(u * 0.39 + bend, sy * (0.255 + bend * 0.39), zz)
					outer.push_back(v + Y * 0.034)
					inner.push_back(v - Y * 0.034)
		for j: int in 3:
			for i: int in cols - 1:
				var q := j * cols + i
				var paint := R if j == 2 and (i + seed) % 4 == 0 else S
				_skin_face(k, outer, inner, q, q + 1, q + cols + 1, q + cols, paint, E)
			for side: int in 2:
				var q := j * cols + (cols - 1 if side == 1 else 0)
				var near := q + (-1 if side == 1 else 1)
				_edge(k, outer, inner, q, q + cols, outer[q] - outer[near], E)
		for i: int in cols - 1:
			_edge(k, outer, inner, i, i + 1, Z, E)
			var q := 3 * cols + i
			_edge(k, outer, inner, q, q + 1, F, B if (i + part) % 3 != 0 else R)
	k.pop()


static func _rahmen_v(k: MeshKit) -> void:
	var outer := _oct(5.0, 3.5, 0.85)
	var inner := _oct(4.53, 3.03, 0.59)
	_frame(k, E, _oct(4.845, 3.345, 0.75), _oct(4.68, 3.18, 0.66), 0.16, 0.54)
	_frame(k, S, outer, inner, 0.445, 0.11)
	_frame(k, S, _oct(4.984, 3.484, 0.85), _oct(4.545, 3.045, 0.59), -0.126, 0.104)
	_frame(k, G, _oct(4.76, 3.26, 0.74), _rect8(1.34, 1.34), 0.084, 0.126)
	_frame(k, E, _oct(1.51, 1.51, 0.14), _rect8(1.2, 1.2), 0.126, 0.52)
	_frame(k, S, _oct(1.61, 1.61, 0.22), _rect8(1.205, 1.205), 0.391, 0.105)
	_frame(k, O, _oct(1.385, 1.385, 0.13), _rect8(1.21, 1.21), -0.135, 0.096)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_ibeam(k, Vector3(sx * 1.43, sy * 1.42, 0.18), Vector3(sx * 4.34, sy * 3.05, 0.18), 0.28, 0.48, S)
			_ibeam(k, Vector3(sx * 1.46, sy * 1.02, 0.16), Vector3(sx * 4.73, sy * 1.02, 0.16), 0.205, 0.39, S)
			var corner := Vector3(sx * 4.28, sy * 2.92, 0.412)
			_box(k, E, corner, Vector3(0.42, 0.35, 0.105), 0.028)
			_bolt(k, corner + Z * 0.05, Z, 0.044)
			_bolt(k, Vector3(sx * 1.44, sy * 1.37, 0.441), Z, 0.045)
			_stump(k, Vector3(sx * 4.43, sy * 2.71, 0), sx * sy * 12.0, (1 if sx > 0.0 else 0) + (2 if sy > 0.0 else 0))
		for y: float in [-1.99, 0.0, 1.99]:
			var x := 3.22 * sx
			_box(k, H if y > 0.0 else G, Vector3(x, y, 0.151), Vector3(1.86, 0.77, 0.085), 0.024)
			_box(k, E, Vector3(x, y - 0.28, 0.198), Vector3(1.62, 0.062, 0.058), 0.008)
		for sy: float in [-1.0, 1.0]:
			_ibeam(k, Vector3(sx * 0.91, sy * 1.43, 0.16), Vector3(sx * 0.91, sy * 3.28, 0.16), 0.23, 0.44, S)
		var y0 := 1.83 * sx
		_cyl(k, E, Vector3(sx * 3.73, y0, -0.015), F, 0.161, 0.22, 16)
		_ring(k, M, Vector3(sx * 3.73, y0, -0.128), F, 0.156, 0.081, 0.075, 16)
		_pipe(k, ROT, PackedVector3Array([
			Vector3(sx * 3.73, y0, -0.12),
			Vector3(sx * 3.66, y0, -0.29),
			Vector3(sx * 3.3, y0 - 0.14, -0.36),
			Vector3(sx * 3.09, y0 - 0.39, -0.315),
			Vector3(sx * 2.85, y0 - 0.48, -0.405)
		]), 0.072, 10)
		_pipe(k, GELB, PackedVector3Array([
			Vector3(sx * 4.27, -y0, 0.055),
			Vector3(sx * 4.17, -y0, -0.19),
			Vector3(sx * 3.92, -y0 + 0.15, -0.33),
			Vector3(sx * 3.55, -y0 + 0.29, -0.4)
		]), 0.038, 8)
	for sy: float in [-1.0, 1.0]:
		for i: int in 5:
			var x := (i - 2) * 0.28
			_box(k, O if i != 3 else R, Vector3(x, sy * 1.445, 0.454), Vector3(0.175, 0.115, 0.056), 0.009)


static func _rahmen_h(k: MeshKit) -> void:
	_frame(k, E, _oct(4.91, 3.41, 0.79), _rect8(0.66, 0.86), 0.0, 0.64)
	_frame(k, S, _oct(5.0, 3.5, 0.84), _oct(4.48, 2.98, 0.55), 0.0, 0.97)
	for sz: float in [-1.0, 1.0]:
		_frame(k, G if sz > 0.0 else H, _oct(4.77, 3.27, 0.7), _rect8(0.77, 0.97), sz * 0.327, 0.102)
		_frame(k, E, _oct(4.93, 3.43, 0.81), _oct(4.61, 3.11, 0.62), sz * 0.482, 0.11)
		_frame(k, S, _oct(0.93, 1.13, 0.18), _rect8(0.6, 0.8), sz * 0.39, 0.275)
		_frame(k, O, _oct(0.755, 0.955, 0.1), _rect8(0.605, 0.805), sz * 0.531, 0.075)
	for sx: float in [-1.0, 1.0]:
		var x := sx * 2.6
		for sy: float in [-1.0, 1.0]:
			for dx: float in [-0.74, 0.74]:
				var a := Vector3(x + dx, sy * 1.16, 0.423)
				var b := Vector3(x + dx * 1.71, sy * 3.13, 0.423)
				_ibeam(k, a, b, 0.275, 0.28, S)
			_box(k, E, Vector3(x, sy * 2.75, -0.4), Vector3(2.42, 0.43, 0.14), 0.035)
			_box(k, G, Vector3(x, sy * 2.75, -0.473), Vector3(2.19, 0.28, 0.08), 0.024)
			for dx: float in [-0.91, 0.91]:
				_bolt(k, Vector3(x + dx, sy * 2.75, -0.51), F, 0.055)
		_cyl(k, E, Vector3(x, 0, 0.004), Z, 1.5, 1.084, 40, 0.035)
		_cyl(k, G, Vector3(x, 0, 0.502), Z, 1.37, 0.148, 40, 0.022)
		_ring(k, M, Vector3(x, 0, 0.545), Z, 1.491, 1.22, 0.11, 40)
		_ring(k, E, Vector3(x, 0, 0.55), Z, 1.16, 1.065, 0.078, 36)
		_cyl(k, S, Vector3(x, 0, -0.513), F, 1.32, 0.146, 32, 0.025)
		_ring(k, R, Vector3(x, 0, -0.541), F, 1.455, 1.34, 0.075, 32)
		for i: int in 16:
			var v := Vector2.from_angle(TAU * i / 16.0)
			var p := Vector3(x + v.x * 1.342, v.y * 1.342, 0.583)
			_cyl(k, B if i % 5 != 2 else R, p, Z, 0.06, 0.034, 6, 0.004)
		for i: int in 8:
			var v := Vector2.from_angle(TAU * i / 8.0 + 0.2)
			_cyl(k, M, Vector3(x + v.x * 1.17, v.y * 1.17, -0.581), F, 0.07, 0.038, 6, 0.004)
	for sy: float in [-1.0, 1.0]:
		_box(k, S, Vector3(0, sy * 2.1, 0.408), Vector3(0.51, 1.97, 0.22), 0.025)
		_box(k, E, Vector3(0, sy * 2.1, 0.523), Vector3(0.22, 1.69, 0.075), 0.012)


static func _long_beam(k: MeshKit, x: float, y: float) -> void:
	_box(k, E, Vector3(x, y, 0), Vector3(0.15, 0.46, 7.59), 0.015)
	for sy: float in [-1.0, 1.0]:
		_box(k, S, Vector3(x, y + sy * 0.2475, 0), Vector3(0.6, 0.105, 7.6), 0.019)
	for z: float in [-3.47, -1.86, 1.86, 3.47]:
		_box(k, G, Vector3(x, y, z), Vector3(0.531, 0.441, 0.125), 0.017)
		for sx: float in [-1.0, 1.0]:
			_bolt(k, Vector3(x + sx * 0.263, y, z), X * sx, 0.034)


# Lokales X liegt quer über die betreffende Käfigseite.
static func _brace(k: MeshKit, a: Vector3, b: Vector3, broken: bool, seed: int) -> void:
	var v := b - a
	var along := v.normalized()
	var across := Y.cross(along).normalized()
	k.push_x(Transform3D(Basis(across, Y, along), a))
	var length := v.length()
	if not broken:
		_box(k, S, Vector3(0, 0, length * 0.5), Vector3(0.235, 0.2, length), 0.023)
		_box(k, E, Vector3(0, 0.096, length * 0.5), Vector3(0.094, 0.061, length - 0.065), 0.009)
	else:
		var teeth := PackedFloat32Array([0.18, 0.047, 0.129, 0.0, 0.14, 0.031, 0.2])
		for end: int in 2:
			var sign_z := 1.0 if end == 0 else -1.0
			var base := 0.0 if end == 0 else length
			var span := length * (0.455 if end == 0 else 0.442)
			var outer := PackedVector3Array()
			var inner := PackedVector3Array()
			var cols := teeth.size()
			for j: int in 7:
				var t := float(j) / 6.0
				for i: int in cols:
					var u := float(i) / float(cols - 1) - 0.5
					var zz := base + sign_z * span * t
					if j == 6:
						zz -= sign_z * teeth[(i + end * 2 + seed) % cols]
					var bend := sign_z * 0.25 * pow(t, 3.0)
					var p := Vector3(u * 0.235 + bend, sign_z * 0.066 * t * t, zz)
					outer.push_back(p + Y * 0.1)
					inner.push_back(p - Y * 0.1)
			for j: int in 6:
				for i: int in cols - 1:
					var q := j * cols + i
					_skin_face(k, outer, inner, q, q + 1, q + cols + 1, q + cols, R if j == 5 and i % 3 == 0 else S, E)
				for side: int in 2:
					var q := j * cols + (cols - 1 if side == 1 else 0)
					_edge(k, outer, inner, q, q + cols, X * (1.0 if side == 1 else -1.0), E)
			for i: int in cols - 1:
				_edge(k, outer, inner, i, i + 1, -Z * sign_z, E)
				var q := 6 * cols + i
				_edge(k, outer, inner, q, q + 1, Z * sign_z, B if i % 3 != 0 else R)
	for zz: float in [0.23, length - 0.23]:
		_box(k, E, Vector3(0, 0, zz), Vector3(0.32, 0.26, 0.32), 0.021)
		_bolt(k, Vector3(0, 0.128, zz), Y, 0.043)
	k.pop()


static func _laengs(k: MeshKit) -> void:
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_long_beam(k, sx * 4.5, sy * 3.0)
	for side: int in 4:
		var horizontal := side < 2
		var sign_side := 1.0 if side % 2 == 0 else -1.0
		var up := Y * sign_side if horizontal else X * sign_side
		var across := up.cross(Z)
		var half := 4.5 if horizontal else 3.0
		var offset := 3.0 if horizontal else 4.5
		k.push_x(Transform3D(Basis(across, up, Z), up * offset))
		var direction := 1.0 if side % 2 == 0 else -1.0
		var a := Vector3(-half * direction, 0, -3.48)
		var b := Vector3(half * direction, 0, 3.48)
		_brace(k, a, b, side == 2, side)
		for s: float in [-1.0, 1.0]:
			var x := s * (half - 0.19)
			var z := s * direction * 3.35
			_box(k, G, Vector3(x, 0.045, z), Vector3(0.49, 0.25, 0.62), 0.027)
			_box(k, O if side == 1 or side == 3 else S, Vector3(x, 0.175, z), Vector3(0.34, 0.084, 0.36), 0.012)
			_bolt(k, Vector3(x, 0.215, z), Y, 0.043)
		k.pop()
	# Geschützte Stromschiene an der Innenseite des oberen Gurtes.
	for sx: float in [-1.0, 1.0]:
		_cyl(k, E, Vector3(sx * 4.34, 3.0, 0), Z, 0.079, 7.46, 12)
		_cyl(k, GELB, Vector3(sx * 4.34, 3.11, 0), Z, 0.043, 7.42, 10)
		for z: float in [-2.7, -0.76, 0.84, 2.61]:
			_box(k, O, Vector3(sx * 4.365, 3.045, z), Vector3(0.23, 0.26, 0.11), 0.013)


static func _bell_radius(z: float) -> float:
	var t := clampf((z + 2.5) / 5.0, 0.0, 1.0)
	return 0.826 + 1.274 * (0.34 * t + 0.66 * t * t)


static func _bell_end(i: int) -> float:
	var notch := PackedFloat32Array([0.0, 0.13, 0.42, 0.31, 0.92, 0.66, 0.32, 0.16, 0.0])
	if i >= 5 and i <= 13:
		return 2.5 - notch[i - 5]
	return 2.5


static func _duese(k: MeshKit) -> void:
	var n := 48
	var rows := 17
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	for j: int in rows:
		var t := float(j) / float(rows - 1)
		for i: int in n:
			var angle := TAU * i / n
			var radial := Vector3(cos(angle), sin(angle), 0)
			var end := _bell_end(i)
			var z := lerpf(-2.5, 2.5, t)
			if j >= 12:
				z = lerpf(1.25, end, float(j - 12) / 4.0)
			var r := _bell_radius(z)
			var slope := 1.274 * (0.34 + 1.32 * ((z + 2.5) / 5.0)) / 5.0
			var thick := 0.1 * sqrt(1.0 + slope * slope)
			outer.push_back(radial * r + Z * z)
			inner.push_back(radial * (r - thick) + Z * z)
	for j: int in rows - 1:
		for i: int in n:
			var ni := (i + 1) % n
			var q := j * n + i
			var r := j * n + ni
			var s := r + n
			var t := q + n
			var paint := G if (i / 4) % 3 != 1 else H
			if j < 3:
				paint = E
			elif j >= 14:
				paint = RUSS if (i * 13 + j) % 7 < 5 else D
			elif j > 11 and (i * 7 + j * 3) % 17 < 3:
				paint = R
			if i >= 5 and i <= 12 and j >= 14:
				paint = R if (i + j) % 3 != 0 else OX
			k.mat(paint, 0.51, 0.65)
			var out_ids := PackedInt32Array()
			var in_ids := PackedInt32Array()
			for idx: int in [q, r, s, t]:
				var p := outer[idx]
				var radial := Vector3(p.x, p.y, 0).normalized()
				var slope := 1.274 * (0.34 + 1.32 * ((p.z + 2.5) / 5.0)) / 5.0
				var normal := (radial - Z * slope).normalized()
				out_ids.push_back(k.vert(p, normal, 0.7 if j == 15 else 0.0))
			k.quad(out_ids[0], out_ids[1], out_ids[2], out_ids[3])
			var soot := RUSS if j > 8 else Color("484844")
			if j > 12 and (i * 11 + j) % 9 < 3:
				soot = Color("1f2222")
			k.mat(soot, 0.34, 0.86)
			for idx: int in [q, r, s, t]:
				var p := inner[idx]
				var radial := Vector3(p.x, p.y, 0).normalized()
				var slope := 1.274 * (0.34 + 1.32 * ((p.z + 2.5) / 5.0)) / 5.0
				in_ids.push_back(k.vert(p, (-radial + Z * slope).normalized()))
			k.quad(in_ids[0], in_ids[1], in_ids[2], in_ids[3])
	for i: int in n:
		var ni := (i + 1) % n
		_edge(k, outer, inner, i, ni, F, E)
		var q := (rows - 1) * n + i
		var r := (rows - 1) * n + ni
		var hint := outer[q] + outer[r] - outer[q - n] - outer[r - n]
		var paint := B if i >= 5 and i <= 12 else D
		if i == 6 or i == 11:
			paint = R
		_edge(k, outer, inner, q, r, hint, paint)
	_ring(k, E, Z * -2.355, Z, 1.44, 0.785, 0.29, 40)
	_ring(k, M, Z * -2.405, Z, 1.485, 1.17, 0.16, 40)
	_ring(k, S, Z * -2.095, Z, 1.03, 0.84, 0.21, 32)
	for i: int in 16:
		var a := TAU * i / 16.0
		var radial := Vector3(cos(a), sin(a), 0)
		_cyl(k, B if i % 7 != 3 else R, radial * 1.307 + Z * -2.299, Z, 0.057, 0.08, 6, 0.005)
	for z: float in [-1.61, -0.59, 0.48, 1.33]:
		var r := _bell_radius(z)
		_ring(k, S if z < 1.0 else E, Z * z, Z, r + 0.084, r - 0.043, 0.115, 40)
	for i: int in 24:
		var a := TAU * i / 24.0
		var radial := Vector3(cos(a), sin(a), 0)
		var end := minf(2.31, _bell_end(i * 2) - 0.095)
		var path := PackedVector3Array()
		for j: int in 11:
			var z := lerpf(-2.18, end, float(j) / 10.0)
			path.push_back(radial * (_bell_radius(z) + 0.014) + Z * z)
		k.mat(E if i % 4 == 0 else M, 0.68, 0.54).tube(path, 0.037, 7)
	# Die zwei Randwülste enden beidseits der Kerbe.
	var lip := PackedVector3Array()
	for i: int in range(13, 54):
		var a := TAU * i / 48.0
		lip.push_back(Vector3(cos(a) * 2.054, sin(a) * 2.054, 2.398))
	k.mat(D, 0.56, 0.74).tube(lip, 0.046, 8)


# Die Deckhaut läuft von einem rechteckigen Außenrand zum gezackten Loch.
# Lokales XY ist die Blechfläche, Z die Stärke.
static func _panel_point(side: int, u: float, hx: float, hy: float) -> Vector2:
	match side:
		0: return Vector2(lerpf(-hx, hx, u), hy)
		1: return Vector2(hx, lerpf(hy, -hy, u))
		2: return Vector2(lerpf(hx, -hx, u), -hy)
		_: return Vector2(-hx, lerpf(-hy, hy, u))


static func _panel(k: MeshKit, roof: bool) -> void:
	var hx := 5.2 if roof else 3.5
	var hy := 3.5 if roof else 3.3
	var segments := 16
	var n := segments * 4
	var rows := 10
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	var tooth := PackedFloat32Array([
		0.035, 0.13, 0.048, 0.17, 0.012, 0.082, 0.04, 0.19,
		0.064, 0.0, 0.145, 0.052, 0.097, 0.018, 0.151, 0.039
	])
	for j: int in rows:
		var t := float(j) / float(rows - 1)
		for i: int in n:
			var side := int(i / segments)
			var u := float(i % segments) / float(segments)
			var start := _panel_point(side, u, hx, hy)
			var finish := _panel_point(side, u, 1.25 if roof else 0.79, 0.75 if roof else 0.79)
			var out2 := Vector2.ZERO
			match side:
				0: out2 = Vector2.UP * -1.0
				1: out2 = Vector2.RIGHT
				2: out2 = Vector2.DOWN * -1.0
				3: out2 = Vector2.LEFT
			var d := tooth[(i * 7 + side * 3) % tooth.size()]
			if roof:
				finish += out2 * d
				if i % segments == 0:
					finish = _panel_point(side, u, 1.34, 0.84)
			var point := start.lerp(finish, t)
			var wave := 0.0
			if roof:
				wave = 0.037 * sin(point.x * 4.7 + 0.23 * point.y) + 0.018 * sin(point.y * 2.1)
				wave *= sin(PI * t)
				if j >= 7:
					var lift := pow(float(j - 6) / 3.0, 2.0)
					var amount := 0.08 + 0.14 * (0.5 + 0.5 * sin(i * 1.73))
					if i == 7 or i == 36:
						amount = 0.245
					if i >= 23 and i <= 29:
						amount *= -0.91
					wave += lift * amount
				if j == rows - 1:
					wave = clampf(wave, -0.24, 0.245)
			else:
				var dent := exp(-0.88 * pow(point.x + 1.94, 2.0) - 1.21 * pow(point.y - 1.39, 2.0))
				var ridge := exp(-1.4 * pow(point.x - 1.62, 2.0) - 0.8 * pow(point.y + 1.35, 2.0))
				wave = (-0.177 * dent + 0.112 * ridge + 0.018 * sin(point.x * 4.3)) * sin(PI * t)
			var p := Vector3(point.x, point.y, wave)
			outer.push_back(p + Z * 0.055)
			inner.push_back(p - Z * 0.055)
	for j: int in rows - 1:
		for i: int in n:
			var ni := (i + 1) % n
			var q := j * n + i
			var r := j * n + ni
			var paint := H if (int(i / 8) + int(j / 5)) % 3 != 1 else G
			if roof and j == rows - 2 and (i * 7) % 11 < 4:
				paint = R
			_skin_face(k, outer, inner, q, r, r + n, q + n, paint, Color("717b7c"))
	for i: int in n:
		var ni := (i + 1) % n
		var q := (rows - 1) * n + i
		var r := (rows - 1) * n + ni
		_edge(k, outer, inner, i, ni, outer[i] - outer[i + n], E)
		var hint := outer[q] + outer[r] - outer[q - n] - outer[r - n]
		var paint := B if roof and i % 4 != 2 else (R if roof else E)
		_edge(k, outer, inner, q, r, hint, paint)


static func _huelle_a(k: MeshKit) -> void:
	k.push_x(Transform3D(Basis(X, F, Y), Vector3.ZERO))
	_panel(k, true)
	# Rückseitige Pfetten und überlappende Falze.
	for sx: float in [-1.0, 1.0]:
		for xx: float in [2.28, 4.48]:
			var x := sx * xx
			_box(k, E, Vector3(x, 0, -0.105), Vector3(0.105, 6.93, 0.287), 0.012)
			_box(k, S, Vector3(x, 0, -0.255), Vector3(0.279, 6.96, 0.09), 0.013)
			for yy: float in [-2.96, -1.48, 0.0, 1.48, 2.96]:
				_cyl(k, M if yy != 1.48 else R, Vector3(x, yy, -0.281), Z, 0.057, 0.038, 6, 0.004)
		_box(k, G, Vector3(sx * 5.073, 0, 0.034), Vector3(0.22, 6.985, 0.115), 0.012)
		_box(k, E, Vector3(sx * 4.938, 0, 0.029), Vector3(0.061, 6.97, 0.092), 0.009)
		for j: int in 7:
			_bolt(k, Vector3(sx * 5.074, (j - 3) * 1.04, 0.09), Z, 0.035)
	for sy: float in [-1.0, 1.0]:
		_box(k, S, Vector3(0, sy * 3.39, -0.055), Vector3(10.31, 0.195, 0.158), 0.017)
		_box(k, G, Vector3(0, sy * 3.385, 0.045), Vector3(9.78, 0.154, 0.084), 0.01)
		for i: int in 9:
			_cyl(k, M, Vector3((i - 4) * 1.08, sy * 3.386, 0.093), Z, 0.04, 0.05, 6, 0.004)
	# Verschraubte Nummerntafeln.
	for sx: float in [-1.0, 1.0]:
		var p := Vector3(sx * 3.31, 2.48 * sx, 0.065)
		_box(k, E, p, Vector3(1.71, 0.77, 0.135), 0.026)
		_box(k, G, p + Z * 0.062, Vector3(1.589, 0.658, 0.076), 0.016)
		_number(k, "407" if sx < 0.0 else "12", p + Z * 0.093, 0.465, D)
		for dx: float in [-0.739, 0.739]:
			_bolt(k, p + Vector3(dx, 0, 0.098), Z, 0.029)
	# Zwei stehengebliebene Enden eines ausgerissenen Querholms.
	for sx: float in [-1.0, 1.0]:
		_box(k, S, Vector3(sx * 3.36, -0.29, -0.123), Vector3(3.35, 0.108, 0.192), 0.014)
		_box(k, R, Vector3(sx * 1.75, -0.29, -0.135), Vector3(0.17, 0.16, 0.188), 0.017)
	k.pop()


static func _huelle_b(k: MeshKit) -> void:
	k.push_x(Transform3D(Basis(F, Y, X), Vector3.ZERO))
	_panel(k, false)
	for sx: float in [-1.0, 1.0]:
		_box(k, S, Vector3(sx * 3.386, 0, -0.061), Vector3(0.207, 6.57, 0.243), 0.014)
		_box(k, G, Vector3(sx * 3.385, 0, 0.065), Vector3(0.181, 6.55, 0.094), 0.014)
		for j: int in 7:
			_bolt(k, Vector3(sx * 3.382, (j - 3) * 0.965, 0.111), Z, 0.036)
		_box(k, E, Vector3(sx * 2.43, 0, -0.103), Vector3(0.103, 6.46, 0.23), 0.011)
		_box(k, S, Vector3(sx * 2.43, 0, -0.206), Vector3(0.241, 6.49, 0.088), 0.012)
	for sy: float in [-1.0, 1.0]:
		_box(k, E, Vector3(0, sy * 3.19, -0.052), Vector3(6.78, 0.21, 0.189), 0.017)
		_box(k, H, Vector3(0, sy * 3.188, 0.047), Vector3(6.51, 0.157, 0.086), 0.01)
		for j: int in 5:
			_bolt(k, Vector3((j - 2) * 1.41, sy * 3.188, 0.088), Z, 0.035)
	_frame(k, E, _oct(1.075, 1.075, 0.18), _rect8(0.71, 0.71), -0.027, 0.32)
	_frame(k, O, _oct(1.025, 1.025, 0.15), _rect8(0.7, 0.7), 0.137, 0.143)
	_frame(k, U, _oct(0.794, 0.794, 0.066), _rect8(0.705, 0.705), 0.206, 0.062)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_bolt(k, Vector3(sx * 0.871, sy * 0.872, 0.206), Z, 0.041)
		for y: float in [-0.46, 0.46]:
			_box(k, E, Vector3(sx * 1.037, y, 0.135), Vector3(0.198, 0.238, 0.156), 0.021)
			_cyl(k, M, Vector3(sx * 1.084, y, 0.17), Y, 0.08, 0.295, 12)
	# Versenkte Zuggriffe mit zwei Füßen.
	for sy: float in [-1.0, 1.0]:
		var y := 1.34 * sy
		_box(k, S, Vector3(0, y, 0.047), Vector3(0.94, 0.214, 0.145), 0.024)
		_pipe(k, M, PackedVector3Array([
			Vector3(-0.34, y, 0.091), Vector3(-0.32, y, 0.189),
			Vector3(-0.2, y, 0.207), Vector3(0.2, y, 0.207),
			Vector3(0.32, y, 0.189), Vector3(0.34, y, 0.091)
		]), 0.037, 8, 2)
	k.pop()


static func _wheel(k: MeshKit, p: Vector3, axis: Vector3, radius: float) -> void:
	k.push_dir(p, axis)
	_cyl(k, M, Vector3(0, -0.097, 0), Y, 0.043, 0.258, 12)
	_cyl(k, E, Vector3.ZERO, Y, 0.077, 0.086, 12)
	k.mat(ROT, 0.42, 0.58).torus(radius, 0.025, 20, 7)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, i * 60.0, 0))
		_box(k, ROT, Vector3.ZERO, Vector3(radius * 1.96, 0.038, 0.041), 0.008)
		k.pop()
	_cyl(k, B, Y * 0.047, Y, 0.045, 0.041, 6, 0.004)
	k.pop()


static func _kammer(k: MeshKit) -> void:
	_box(k, E, Vector3(0, -1.394, 0), Vector3(3.0, 0.212, 4.4), 0.047)
	_box(k, G, Vector3(0, -1.276, 0), Vector3(2.87, 0.11, 4.25), 0.023)
	for sx: float in [-1.0, 1.0]:
		_box(k, S, Vector3(sx * 1.286, -1.129, 0), Vector3(0.24, 0.239, 4.18), 0.024)
		for z: float in [-1.89, -0.54, 0.54, 1.89]:
			_bolt(k, Vector3(sx * 1.286, -1.012, z), Y, 0.049)
	# Gemeinsames Pumpengehäuse mit seitlichem Motor und Kühlrippen.
	_box(k, S, Vector3(0, -0.865, 0), Vector3(1.61, 0.807, 3.58), 0.085)
	_box(k, E, Vector3(0, -0.511, 0), Vector3(1.79, 0.177, 3.78), 0.037)
	_cyl(k, E, Vector3(-0.935, -0.678, 0), Z, 0.369, 3.29, 20, 0.035)
	for i: int in 9:
		_cyl(k, S if i % 4 != 1 else G, Vector3(-0.935, -0.678, (i - 4) * 0.32), Z, 0.409, 0.083, 16, 0.012)
	for sz: float in [-1.0, 1.0]:
		var z := sz * 1.022
		_cyl(k, E, Vector3(0, -0.35, z), Y, 0.559, 0.277, 20, 0.026)
		_ring(k, O, Vector3(0, -0.257, z), Y, 0.622, 0.453, 0.129, 20)
		k.mat(H if sz < 0.0 else G, 0.45, 0.58).push(Vector3(0, 0.382, z))
		k.sphere(0.912, 24, 16)
		k.mat(M, 0.72, 0.43).torus(0.907, 0.029, 24, 6)
		k.pop()
		_cyl(k, E, Vector3(0, 1.275, z), Y, 0.224, 0.191, 16, 0.014)
		_cyl(k, S, Vector3(0, 1.396, z), Y, 0.269, 0.116, 16, 0.012)
		_cyl(k, M, Vector3(0, 1.46, z), Y, 0.178, 0.08, 12, 0.008)
		for sx: float in [-1.0, 1.0]:
			_cyl(k, E, Vector3(sx * 0.847, 0.382, z), X, 0.228, 0.286, 16, 0.017)
			_cyl(k, M, Vector3(sx * 0.968, 0.382, z), X, 0.246, 0.089, 16, 0.009)
		_pipe(k, ROT, PackedVector3Array([
			Vector3(0.94, 0.382, z), Vector3(1.163, 0.382, z),
			Vector3(1.285, 0.236, z), Vector3(1.285, -0.11, z),
			Vector3(1.118, -0.384, z), Vector3(0.759, -0.586, z)
		]), 0.128, 12, 3)
		_cyl(k, E, Vector3(1.277, 0.052, z), Y, 0.188, 0.251, 16, 0.015)
		_cyl(k, M, Vector3(1.277, 0.15, z), Y, 0.202, 0.075, 16, 0.008)
		_wheel(k, Vector3(1.414, 0.038, z), X, 0.221)
		_pipe(k, ROT, PackedVector3Array([
			Vector3(-0.945, 0.382, z), Vector3(-1.206, 0.382, z),
			Vector3(-1.316, 0.192, z), Vector3(-1.288, -0.216, z),
			Vector3(-1.056, -0.43, z)
		]), 0.106, 10, 3)
	_cyl(k, ROT, Vector3(1.145, -0.789, 0), Z, 0.118, 3.68, 12)
	for z: float in [-1.66, -0.38, 0.38, 1.66]:
		_cyl(k, M, Vector3(1.145, -0.789, z), Z, 0.157, 0.088, 12)
		_box(k, O, Vector3(1.145, -0.962, z), Vector3(0.191, 0.27, 0.105), 0.012)
	_pipe(k, GELB, PackedVector3Array([
		Vector3(-0.79, -0.651, -1.69), Vector3(-1.23, -0.52, -1.77),
		Vector3(-1.379, -0.35, -1.322), Vector3(-1.38, -0.35, 1.33),
		Vector3(-1.19, -0.48, 1.75), Vector3(-0.76, -0.646, 1.72)
	]), 0.044, 8, 3)


static func _gitter(k: MeshKit) -> void:
	# Achteckiger Hohlraum mit mindestens 3.12 m Abstand zur Achse.
	for sz: float in [-1.0, 1.0]:
		var z := sz * 2.847
		_frame(k, E, _oct(3.433, 3.433, 1.69), _oct(3.217, 3.217, 1.531), z, 0.257)
		for dz: float in [-0.145, 0.145]:
			_frame(k, S, _oct(3.52, 3.52, 1.716), _oct(3.123, 3.123, 1.527), z + dz, 0.087)
		for side: int in 4:
			k.push(Vector3(0, 0, z), Vector3(0, 0, side * 90.0))
			_box(k, G, Vector3(0, 3.339, 0), Vector3(0.82, 0.365, 0.413), 0.032)
			_box(k, O, Vector3(0, 3.453, 0), Vector3(0.431, 0.19, 0.453), 0.018)
			for sx: float in [-1.0, 1.0]:
				_bolt(k, Vector3(sx * 0.289, 3.366, sz * 0.204), Z * sz, 0.046)
			k.pop()
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector3(sx * 3.37, sy * 3.37, 0)
			_cyl(k, S, p, Z, 0.194, 6.4, 16, 0.018)
			for sz: float in [-1.0, 1.0]:
				var z := sz * 2.847
				_cyl(k, E, p + Z * z, Z, 0.23, 0.445, 16, 0.019)
				_cyl(k, M, p + Z * (sz * 3.123), Z, 0.215, 0.124, 16, 0.012)
				var a := Vector3(sx * 2.532, sy * 2.532, z)
				var b := p + Z * z
				_bar(k, S, a, b, 0.295, 0.237, 0.019)
				_box(k, O, Vector3(sx * 2.768, sy * 2.768, z), Vector3(0.32, 0.32, 0.33), 0.029)
				_bolt(k, Vector3(sx * 2.768, sy * 2.768, z + sz * 0.163), Z * sz, 0.056)
			for z: float in [-1.61, 1.61]:
				_cyl(k, G, p + Z * z, Z, 0.224, 0.163, 12, 0.012)
	# Diagonalen liegen vollständig außerhalb des Kugelfreiraums.
	for side: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		var direction := 1.0 if side % 2 == 0 else -1.0
		var a := Vector3(-3.37 * direction, 3.37, -2.81)
		var b := Vector3(3.37 * direction, 3.37, 2.81)
		var v := b - a
		_cyl(k, S, (a + b) * 0.5, v, 0.125, v.length(), 12, 0.011)
		for t: float in [0.09, 0.49, 0.91]:
			_cyl(k, E, a.lerp(b, t), v, 0.163, 0.214, 12, 0.009)
		_cyl(k, M, a.lerp(b, 0.49), v, 0.172, 0.077, 12, 0.006)
		k.pop()


# Tankkoordinaten: Polachse +X, Winkel 0..PI bildet die untere Hälfte.
static func _tank_dir(phi: float, a: float) -> Vector3:
	return Vector3(-cos(phi), -sin(phi) * sin(a), sin(phi) * cos(a))


static func _tank_cell(mode: int, j: int, i: int, rows: int, n: int) -> bool:
	if j < 0 or j >= rows:
		return false
	if mode != 2:
		return true
	var col := posmod(i, n)
	if col < int(n / 2):
		return true
	return j >= 10 and j < 14


static func _tank_shell(k: MeshKit, mode: int) -> void:
	var n := 48
	var rows := 24
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	var normals := PackedVector3Array()
	var teeth := PackedFloat32Array([
		0.04, 0.17, 0.065, 0.22, 0.01, 0.118, 0.048, 0.181,
		0.085, 0.0, 0.136, 0.049, 0.205, 0.075, 0.151, 0.028
	])
	for j: int in rows + 1:
		for i: int in n:
			var a := TAU * i / n
			var phi := PI * j / rows
			var d := teeth[(i * 5 + 3) % teeth.size()]
			var lift := 0.0
			if mode == 1:
				if j <= 18:
					phi = 2.31 * float(j) / 18.0
				else:
					var t := float(j - 18) / 6.0
					var end := PI - asin((1.37 + d) / 3.0)
					phi = lerpf(2.31, end, t)
					lift = t * t * (0.094 + 0.233 * (0.5 + 0.5 * cos(i * 1.79)))
					if j == rows and i == 8:
						lift = 0.35
			if mode == 2:
				if (i == 0 or i == 24) and j > 0 and j < rows and (j < 10 or j > 14):
					var shift := 0.02 + teeth[(j * 7 + i) % teeth.size()] * 0.41
					a += shift if i == 0 else -shift
				if (j == 10 or j == 14) and i > 24:
					var shift := 0.012 + d * 0.15
					phi += -shift if j == 10 else shift
			var normal := _tank_dir(phi, a)
			var po := normal * 3.0
			var pi := normal * 2.88
			if mode == 1 and j > 18:
				var radial := Vector3(0, -sin(a), cos(a))
				var bend := lift * 0.31
				po += X * lift + radial * bend
				pi += X * lift + radial * bend
				po.x = minf(po.x, 3.0)
				pi.x = minf(pi.x, po.x - 0.105)
			# Eingezogener Polsitz für die obere Armatur.
			if po.y > 2.79:
				po.y = 2.79 + (po.y - 2.79) * 0.23
				pi.y = po.y - 0.12
			outer.push_back(po)
			inner.push_back(pi)
			normals.push_back(normal)
	for j: int in rows:
		for i: int in n:
			if not _tank_cell(mode, j, i, rows, n):
				continue
			var ni := (i + 1) % n
			var q := j * n + i
			var r := j * n + ni
			var s := r + n
			var t := q + n
			var paint := H
			if j < 4 or j >= 20:
				paint = G
			if (i >= 6 and i < 12 and j >= 5 and j < 10) or (i >= 29 and i < 36 and j >= 14 and j < 19):
				paint = Color("969b93")
			var cut := false
			if mode == 1 and j >= rows - 2:
				cut = true
			if mode == 2:
				cut = not _tank_cell(mode, j, i - 1, rows, n) or not _tank_cell(mode, j, i + 1, rows, n)
				if j > 0 and j < rows - 1:
					cut = cut or not _tank_cell(mode, j - 1, i, rows, n) or not _tank_cell(mode, j + 1, i, rows, n)
			if cut and (i * 11 + j * 7) % 9 < 4:
				paint = R
			if cut:
				_skin_face(k, outer, inner, q, r, s, t, paint, Color("58666b"))
			else:
				var out_ids := PackedInt32Array()
				var in_ids := PackedInt32Array()
				k.mat(paint, 0.42, 0.63)
				for idx: int in [q, r, s, t]:
					out_ids.push_back(k.vert(outer[idx], normals[idx]))
				k.quad(out_ids[0], out_ids[1], out_ids[2], out_ids[3])
				k.mat(Color("626f72"), 0.61, 0.58)
				for idx: int in [q, r, s, t]:
					in_ids.push_back(k.vert(inner[idx], -normals[idx]))
				k.quad(in_ids[0], in_ids[1], in_ids[2], in_ids[3])
			var fresh := B if (i * 3 + j) % 5 != 1 else R
			if mode == 1 and j == rows - 1:
				_edge(k, outer, inner, t, s, outer[t] + outer[s] - outer[q] - outer[r], fresh)
			if mode == 2:
				if not _tank_cell(mode, j, i - 1, rows, n):
					_edge(k, outer, inner, q, t, outer[q] + outer[t] - outer[r] - outer[s], fresh)
				if not _tank_cell(mode, j, i + 1, rows, n):
					_edge(k, outer, inner, r, s, outer[r] + outer[s] - outer[q] - outer[t], fresh)
				if j > 0 and not _tank_cell(mode, j - 1, i, rows, n):
					_edge(k, outer, inner, q, r, outer[q] + outer[r] - outer[t] - outer[s], fresh)
				if j < rows - 1 and not _tank_cell(mode, j + 1, i, rows, n):
					_edge(k, outer, inner, t, s, outer[t] + outer[s] - outer[q] - outer[r], fresh)


# Breite Spannbänder mit konischem Sitz auf der Kugel.
static func _tank_band(k: MeshKit, x: float, half: bool) -> void:
	var width := 0.205
	var lo := x - width * 0.5
	var hi := x + width * 0.5
	var r0 := sqrt(9.0 - lo * lo)
	var r1 := sqrt(9.0 - hi * hi)
	if not half:
		k.push_dir(Vector3.ZERO, X)
		k.mat(S, 0.65, 0.53).lathe(PackedVector2Array([
			Vector2(r0 - 0.04, lo), Vector2(r0 + 0.041, lo),
			Vector2(r0 + 0.056, lo + 0.017), Vector2(r1 + 0.056, hi - 0.017),
			Vector2(r1 + 0.041, hi), Vector2(r1 - 0.04, hi),
			Vector2(r0 - 0.04, lo)
		]), 40, 32.0)
		k.pop()
	else:
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for i: int in 25:
			var angle := lerpf(0.086, PI - 0.086, float(i) / 24.0)
			var radial := Vector3(0, -sin(angle), cos(angle))
			a.push_back(X * lo + radial * (r0 + 0.053))
			a.push_back(X * hi + radial * (r1 + 0.053))
			b.push_back(X * lo + radial * (r0 - 0.042))
			b.push_back(X * hi + radial * (r1 - 0.042))
		for i: int in 24:
			var q := i * 2
			_skin_face(k, a, b, q, q + 1, q + 3, q + 2, S, E)
			_edge(k, a, b, q, q + 2, -X, E)
			_edge(k, a, b, q + 1, q + 3, X, M)
		_edge(k, a, b, 0, 1, Y, R)
		_edge(k, a, b, 48, 49, Y, B)
	var radius := sqrt(9.0 - x * x)
	for sy: float in [-1.0, 1.0]:
		if half and sy > 0.0:
			continue
		var p := Vector3(x, sy * (radius + 0.032), 0)
		_box(k, E, p, Vector3(0.365, 0.133, 0.49), 0.024)
		_box(k, O, p + Y * sy * 0.053, Vector3(0.275, 0.104, 0.345), 0.014)
		for sz: float in [-1.0, 1.0]:
			_bolt(k, p + Vector3(0, sy * 0.104, sz * 0.105), Y * sy, 0.036)


static func _tank_mount(k: MeshKit, sx: float, sy: float) -> void:
	var axis := Vector3(sx, sy, 0).normalized()
	var p := axis * 2.962
	k.push_dir(p, axis)
	_cyl(k, E, Vector3.ZERO, Y, 0.354, 0.177, 16, 0.019)
	_box(k, S, Y * 0.114, Vector3(0.551, 0.219, 0.492), 0.036)
	_box(k, O, Y * 0.245, Vector3(0.451, 0.13, 0.395), 0.021)
	_box(k, U, Y * 0.306, Vector3(0.339, 0.077, 0.29), 0.012)
	for sx2: float in [-1.0, 1.0]:
		_bolt(k, Vector3(sx2 * 0.202, 0.217, 0), Y, 0.035)
	k.pop()


static func _tank_neck(k: MeshKit) -> void:
	_cyl(k, E, Vector3(0, 2.814, 0), Y, 0.445, 0.136, 24, 0.017)
	_cyl(k, S, Vector3(0, 2.884, 0), Y, 0.318, 0.122, 20, 0.014)
	_ring(k, M, Vector3(0, 2.94, 0), Y, 0.376, 0.217, 0.102, 24)
	_cyl(k, U, Vector3(0, 2.936, 0), Y, 0.227, 0.096, 16, 0.009)
	_cyl(k, G, Vector3(0, 2.966, 0), Y, 0.172, 0.068, 16, 0.008)
	for i: int in 8:
		var a := TAU * i / 8.0
		_cyl(k, B, Vector3(cos(a) * 0.296, 2.977, sin(a) * 0.296), Y, 0.033, 0.044, 6, 0.004)


static func _tank_seams(k: MeshKit, mode: int) -> void:
	for x: float in [-2.08, 0.0, 2.08]:
		if mode == 1 and x > 1.9:
			continue
		var radius := sqrt(9.0 - x * x)
		var path := PackedVector3Array()
		var count := 48 if mode != 2 or x == 0.0 else 24
		for i: int in count + 1:
			var angle := TAU * i / 48.0
			if mode == 2 and x != 0.0:
				angle = lerpf(0.103, PI - 0.103, float(i) / 24.0)
			var r := radius - 0.016
			if x == 0.0:
				r = 2.974
			var p := Vector3(x, -sin(angle) * r, cos(angle) * r)
			if p.y > 2.78:
				p.y = 2.78 + (p.y - 2.78) * 0.24
			path.push_back(p)
		k.mat(M if x != 2.08 else R, 0.71, 0.47).tube(path, 0.026, 6, not (mode != 2 or x == 0.0))


static func _tank_common(k: MeshKit, mode: int) -> void:
	_tank_shell(k, mode)
	_tank_seams(k, mode)
	for sx: float in [-1.0, 1.0]:
		_tank_band(k, sx * 1.22, mode == 2)
		for sy: float in [-1.0, 1.0]:
			if mode == 2 and sy > 0.0:
				continue
			_tank_mount(k, sx, sy)
	_tank_neck(k)


static func _kugel(k: MeshKit) -> void:
	_tank_common(k, 0)


static func _kugel_offen(k: MeshKit) -> void:
	_tank_common(k, 1)
	# Zwei versetzte, durchbrochene Schwallbleche außerhalb des Eintritts.
	for x: float in [-1.38, 0.43]:
		var radius := sqrt(2.88 * 2.88 - x * x) + 0.045
		var hole := 1.27 if x > 0.0 else 1.14
		k.push_x(Transform3D(Basis(Y, Z, X), X * x))
		var outside := MeshKit.ngon(radius, 32)
		var inside := MeshKit.ngon(hole, 32)
		for i: int in inside.size():
			inside[i] += Vector2(0.115 if x < 0.0 else -0.07, 0.075 if x > 0.0 else -0.12)
		k.mat(S if x < 0.0 else G, 0.55, 0.61).frame(outside, inside, 0.104)
		var rim := MeshKit.ngon(hole + 0.112, 32)
		for i: int in rim.size():
			rim[i] += Vector2(0.115 if x < 0.0 else -0.07, 0.075 if x > 0.0 else -0.12)
		_frame(k, E, rim, inside, 0.014, 0.173)
		for i: int in 8:
			var angle := TAU * i / 8.0
			var v := Vector3(cos(angle), sin(angle), 0)
			var a := v * (hole + 0.29) + Z * 0.062
			var b := v * (radius - 0.085) + Z * 0.062
			_bar(k, E, a, b, 0.105, 0.107, 0.012)
		k.pop()


static func _kugel_halb(k: MeshKit) -> void:
	_tank_common(k, 2)
	# Zurückgebogene Reste des inneren Befestigungsrings.
	for sx: float in [-1.0, 1.0]:
		var path := PackedVector3Array()
		for i: int in 17:
			var angle := lerpf(0.16, PI - 0.15, float(i) / 16.0)
			var radius := sqrt(2.88 * 2.88 - 0.97 * 0.97)
			path.push_back(Vector3(sx * 0.97, -sin(angle) * radius, cos(angle) * radius))
		k.mat(E, 0.65, 0.54).tube(path, 0.06, 8)
		for sz: float in [-1.0, 1.0]:
			var p := Vector3(sx * 0.97, -0.51, sz * 2.65)
			_box(k, R, p, Vector3(0.25, 0.27, 0.135), 0.018)


static func _hose_end(k: MeshKit, path: PackedVector3Array, radius: float, paint: Color) -> void:
	var p := MeshKit.smooth_points(path, 3)
	var last := p.size() - 1
	var dir := (p[last] - p[last - 1]).normalized()
	var end := p[last]
	k.mat(paint, 0.17, 0.78).tube(p, radius, 12)
	# Der Mantel endet in einer ausgefransten, dickwandigen Muffe.
	var basis := MeshKit.basis_y(dir)
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var n := 12
	for j: int in 2:
		for i: int in n:
			var angle := TAU * i / n
			var radial := basis.x * cos(angle) + basis.z * sin(angle)
			var length := -0.055 if j == 0 else 0.064 + 0.011 * ((i * 7) % 5)
			var center := end + dir * length
			a.push_back(center + radial * (radius + 0.012))
			b.push_back(center + radial * (radius - 0.045))
	for i: int in n:
		var ni := (i + 1) % n
		_skin_face(k, a, b, i, ni, ni + n, i + n, U, D)
		_edge(k, a, b, i, ni, -dir, E)
		_edge(k, a, b, i + n, ni + n, dir, M if i % 4 == 0 else R)
	_cyl(k, U, end - dir * 0.012, dir, radius - 0.035, 0.052, 12, 0.003)


static func _kopf(k: MeshKit) -> void:
	k.mat(E, 0.61, 0.52).push(Z * 0.853)
	k.extrude(_oct(2.5, 2.5, 0.66), 0.294, 0.035, 25.0)
	k.pop()
	_frame(k, S, _oct(2.465, 2.465, 0.648), _oct(2.205, 2.205, 0.523), 0.698, 0.146)
	_cyl(k, G, Vector3(0, 0, 0.716), Z, 1.892, 0.253, 36, 0.037)
	_ring(k, M, Vector3(0, 0, 0.61), Z, 1.94, 1.672, 0.154, 36)
	for i: int in 16:
		var angle := TAU * i / 16.0
		var p := Vector3(cos(angle) * 1.807, sin(angle) * 1.807, 0.534)
		_bolt(k, p, F, 0.061)
	for side: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		_box(k, S, Vector3(0, 2.047, 0.578), Vector3(1.504, 0.419, 0.318), 0.044)
		_box(k, O, Vector3(0, 2.107, 0.411), Vector3(0.627, 0.257, 0.144), 0.022)
		for sx: float in [-1.0, 1.0]:
			_bolt(k, Vector3(sx * 0.551, 2.052, 0.423), F, 0.056)
		k.pop()
	# Radialpumpe mit geripptem Motormantel.
	_cyl(k, E, Vector3(-0.465, 0.159, 0.264), Z, 0.941, 0.846, 28, 0.049)
	_cyl(k, S, Vector3(-0.465, 0.159, -0.141), Z, 0.86, 0.235, 28, 0.025)
	_ring(k, M, Vector3(-0.465, 0.159, -0.238), Z, 0.81, 0.622, 0.134, 28)
	_cyl(k, G, Vector3(-0.465, 0.159, -0.28), Z, 0.595, 0.161, 24, 0.025)
	_cyl(k, E, Vector3(-0.465, 0.159, -0.363), Z, 0.283, 0.134, 16, 0.014)
	for i: int in 12:
		var angle := TAU * i / 12.0
		var radial := Vector3(cos(angle), sin(angle), 0)
		var p := Vector3(-0.465, 0.159, 0.198) + radial * 0.935
		k.push(p, Vector3(0, 0, rad_to_deg(angle)))
		_box(k, S, Vector3.ZERO, Vector3(0.132, 0.112, 0.597), 0.016)
		k.pop()
		_cyl(k, B, Vector3(-0.465, 0.159, -0.303) + radial * 0.716, Z, 0.048, 0.047, 6, 0.004)
	# Breiter Verteiler neben der Pumpe.
	_box(k, E, Vector3(1.043, 0, 0.279), Vector3(0.889, 3.179, 0.72), 0.077)
	_box(k, G, Vector3(1.043, 0, -0.059), Vector3(0.775, 3.006, 0.192), 0.043)
	_cyl(k, ROT, Vector3(1.058, 0, -0.168), Y, 0.145, 2.904, 16, 0.017)
	for sy: float in [-1.0, 1.0]:
		_box(k, S, Vector3(1.049, sy * 1.259, -0.171), Vector3(0.649, 0.299, 0.323), 0.035)
		_cyl(k, M, Vector3(1.05, sy * 1.259, -0.334), Z, 0.211, 0.115, 16, 0.009)
		_pipe(k, ROT, PackedVector3Array([
			Vector3(0.992, sy * 0.799, -0.155),
			Vector3(0.681, sy * 0.799, -0.203),
			Vector3(0.409, sy * 0.719, -0.176),
			Vector3(0.266, sy * 0.608, 0.021)
		]), 0.103, 10, 3)
	_wheel(k, Vector3(1.052, 0.005, -0.498), F, 0.277)
	# Alle vier Abrisse bleiben vor der gemeinsamen Flanschplatte.
	for i: int in 4:
		var sx := -1.0 if i < 2 else 1.0
		var sy := 1.0 if i % 2 == 0 else -1.0
		var x := -1.61 if sx < 0.0 else 1.71
		var y := sy * (1.18 if sx < 0.0 else 1.48)
		var socket := Vector3(x, y, 0.374)
		_cyl(k, S, socket, Z, 0.267, 0.619, 16, 0.027)
		_cyl(k, M, Vector3(x, y, 0.073), Z, 0.286, 0.16, 16, 0.014)
		_cyl(k, E, Vector3(x, y, -0.061), Z, 0.209, 0.19, 16, 0.012)
		_cyl(k, O if i != 2 else R, Vector3(x, y, -0.117), Z, 0.221, 0.081, 16, 0.008)
		var end_z := -0.887 if i == 0 else (-0.81 if i == 1 else (-0.707 if i == 2 else -0.855))
		var path := PackedVector3Array([
			Vector3(x, y, -0.103),
			Vector3(x + sx * 0.065, y, -0.324),
			Vector3(x + sx * 0.211, y + sy * 0.11, -0.534),
			Vector3(x + sx * 0.313, y + sy * (0.202 + 0.035 * i), end_z + 0.132),
			Vector3(x + sx * 0.346, y + sy * (0.231 + 0.035 * i), end_z)
		])
		_hose_end(k, path, 0.135 if i != 2 else 0.119, U if i != 1 else ROT)
	# Stromzuleitung mit kurzen, gehaltenen Bögen.
	_pipe(k, GELB, PackedVector3Array([
		Vector3(-1.248, -0.509, 0.202),
		Vector3(-1.594, -0.619, 0.195),
		Vector3(-1.779, -0.39, 0.221),
		Vector3(-1.822, 0.226, 0.253),
		Vector3(-1.607, 0.699, 0.287),
		Vector3(-1.593, 1.103, 0.284)
	]), 0.049, 8, 3)
	_box(k, O, Vector3(-1.823, 0.025, 0.416), Vector3(0.191, 0.214, 0.417), 0.016)

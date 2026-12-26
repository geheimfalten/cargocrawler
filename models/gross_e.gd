extends RefCounted

const H := Color("a3a39a")
const G := Color("8d8f89")
const S := Color("5d7480")
const D := Color("394b54")
const M := Color("b3bab9")
const R := Color("7a5038")
const O := Color("ea7a26")
const K := Color("22292b")
const W := Color("d1cbb0")
const F := Color("c03a30")
const E := Color("d9a92e")
const B := Color("3f7fae")
const C := Color("8a4a3a")
const A := Color("b08f45")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return [
		"ga_boden", "ga_wand", "ga_dach", "ga_tor", "ga_kran", "ga_boot",
		"gc_traeger", "gc_traeger_bruch", "gc_kopf",
		"gc_container_offen", "gc_container_halb"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"ga_boden": _ga_boden(k)
		"ga_wand": _ga_wand(k)
		"ga_dach": _ga_dach(k)
		"ga_tor": _ga_tor(k)
		"ga_kran": _ga_kran(k)
		"ga_boot": _ga_boot(k)
		"gc_traeger": _gc_traeger(k)
		"gc_traeger_bruch": _gc_traeger_bruch(k)
		"gc_kopf": _gc_kopf(k)
		"gc_container_offen": _gc_container_offen(k)
		"gc_container_halb": _gc_container_halb(k)
	return k.recenter()


static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.008) -> void:
	k.mat(c, 0.48, 0.63).box(size, bevel, p)


static func _cyl(k: MeshKit, c: Color, p: Vector3, axis: Vector3, radius: float, length: float, sides := 12, bevel := 0.004) -> void:
	k.mat(c, 0.63, 0.48).push_dir(p, axis).cyl(radius, length, sides, bevel).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, radius := 0.027) -> void:
	k.mat(M, 0.78, 0.43).bolt(p - axis.normalized() * 0.005, axis, radius)


static func _bar(k: MeshKit, c: Color, a: Vector3, b: Vector3, width: float, depth: float, bevel := 0.006) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	_box(k, c, Vector3.ZERO, Vector3(width, a.distance_to(b) + 0.016, depth), bevel)
	k.pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, ro: float, ri: float, length: float, sides := 16) -> void:
	var h := length * 0.5
	var profile := PackedVector2Array([
		Vector2(ro, -h), Vector2(ro, h),
		Vector2(ri, h), Vector2(ri, -h), Vector2(ro, -h)
	])
	k.mat(c, 0.67, 0.48).push_dir(p, axis).lathe(profile, sides).pop()


static func _pipe(k: MeshKit, c: Color, a: Vector3, b: Vector3, radius: float) -> void:
	_ring(k, c, (a + b) * 0.5, b - a, radius, radius * 0.67, a.distance_to(b), 10)


static func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(x0, y0), Vector2(x1, y0),
		Vector2(x1, y1), Vector2(x0, y1)
	])


static func _oct(hx: float, hy: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(hx, hy - cut), Vector2(hx - cut, hy),
		Vector2(-hx + cut, hy), Vector2(-hx, hy - cut),
		Vector2(-hx, -hy + cut), Vector2(-hx + cut, -hy),
		Vector2(hx - cut, -hy), Vector2(hx, -hy + cut)
	])


static func _frame(k: MeshKit, c: Color, p: Vector3, w: float, h: float, iw: float, ih: float, depth: float, cut := 0.04) -> void:
	k.mat(c, 0.53, 0.59).push(p)
	k.frame(_oct(w * 0.5, h * 0.5, cut), _oct(iw * 0.5, ih * 0.5, cut * 0.65), depth)
	k.pop()


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.0000000001:
		return
	n = n.normalized()
	if n.dot(hint) < 0.0:
		n = -n
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge), k.vert(d, n, edge))


# Geschlossenes Blech aus zwei gleich unterteilten Gittern.
# Die erste Lage liegt auf der positiven Seite der angegebenen Normalen.
static func _skin(k: MeshKit, front: PackedVector3Array, back: PackedVector3Array, nx: int, ny: int, normal: Vector3, paint: Color, lining: Color, torn := false) -> void:
	var stride := nx + 1
	for j: int in ny:
		for i: int in nx:
			var q := j * stride + i
			var r := q + 1
			var s := r + stride
			var t := q + stride
			var col := paint
			if torn and j == ny - 1 and (i * 7 + 3) % 11 < 3:
				col = R
			k.mat(col, 0.45, 0.65)
			_face(k, front[q], front[r], front[s], front[t], normal)
			k.mat(lining, 0.48, 0.7)
			_face(k, back[q], back[r], back[s], back[t], -normal)
	for side: int in 2:
		var row := 0 if side == 0 else ny
		for i: int in nx:
			var q := row * stride + i
			var r := q + 1
			var near_q := q + stride if side == 0 else q - stride
			var hint := front[q] - front[near_q]
			var col := M if torn and side == 1 and i % 3 != 0 else R
			k.mat(col, 0.7, 0.5)
			_face(k, front[q], back[q], back[r], front[r], hint, 0.8)
		var column := 0 if side == 0 else nx
		for j: int in ny:
			var q := j * stride + column
			var r := q + stride
			var near_q := q + 1 if side == 0 else q - 1
			k.mat(lining, 0.55, 0.58)
			_face(k, front[q], back[q], back[r], front[r], front[q] - front[near_q], 0.5)


# Waagerechte Lochplatte, lokale Umrisskoordinaten sind X und Z.
static func _deck_plate(k: MeshKit, col: Color, y: float, thickness: float, z0: float, z1: float, hole: Rect2) -> void:
	var a := hole.position
	var b := hole.end
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.mat(col, 0.47, 0.66).frame(_rect(-4.5, z0, 4.5, z1), _rect(a.x, a.y, b.x, b.y), thickness)
	k.pop()


# Ausgerissene Schürze mit unabhängiger Zahnfolge für jede Blechlage.
static func _deck_tear(k: MeshKit, col: Color, y: float, thickness: float, start: float, finish: float, seed: int, lift: float) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var teeth := PackedFloat32Array([
		0.04, 0.31, 0.17, 0.52, 0.23, 0.09, 0.42, 0.13,
		0.57, 0.26, 0.06, 0.38, 0.18, 0.49, 0.12, 0.34
	])
	var n := 40
	for j: int in 4:
		var t := float(j) / 3.0
		for i: int in n + 1:
			var x := -4.5 + 9.0 * float(i) / float(n)
			var loss := teeth[(i * 5 + seed) % teeth.size()]
			if i == 7 + seed:
				loss = 0.0
			var end_z := finish - loss
			var z := lerpf(start, end_z, t)
			var bend := lift * t * t * (0.5 + 0.5 * sin(i * 1.71 + seed))
			var p := Vector3(x, y + bend, z)
			front.push_back(p + Y * thickness * 0.5)
			back.push_back(p - Y * thickness * 0.5)
	_skin(k, front, back, n, 3, Y, col, D, true)


# Doppel-T-Träger zwischen zwei Decklagen.
static func _deck_beam(k: MeshKit, x0: float, x1: float, z: float, low: float, high: float) -> void:
	var length := x1 - x0
	if length < 0.06:
		return
	var x := (x0 + x1) * 0.5
	_box(k, S, Vector3(x, (low + high) * 0.5, z), Vector3(length, high - low, 0.065), 0.005)
	for y: float in [low + 0.024, high - 0.024]:
		_box(k, D, Vector3(x, y, z), Vector3(length, 0.06, 0.18), 0.006)


static func _tie(k: MeshKit, x: float, z: float) -> void:
	_box(k, D, Vector3(x, 0.217, z), Vector3(0.39, 0.062, 0.32), 0.018)
	_box(k, R, Vector3(x, 0.239, z), Vector3(0.27, 0.046, 0.22), 0.009)
	k.mat(M, 0.77, 0.42).push(Vector3(x, 0.266, z))
	k.torus(0.105, 0.029, 16, 6)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(x + s * 0.105, 0.262, z), Vector3(0.065, 0.072, 0.074), 0.009)
		_bolt(k, Vector3(x + s * 0.154, 0.248, z), Y, 0.022)


static func _ga_boden(k: MeshKit) -> void:
	# Die beiden Häute hängen an Querträgern und den umlaufenden Randprofilen.
	var hole := Rect2(-3.43, 1.77, 1.66, 1.66)
	_deck_plate(k, H, 0.151, 0.10, -4.5, 3.73, hole)
	_deck_plate(k, G, -0.25, 0.10, -4.5, 3.73, hole)
	_deck_tear(k, H, 0.145, 0.10, 3.71, 4.5, 1, 0.092)
	_deck_tear(k, G, -0.245, 0.10, 3.71, 4.5, 5, 0.095)

	for i: int in 13:
		var z := -4.41 + i * 0.67
		if z > 1.66 and z < 3.54:
			_deck_beam(k, -4.49, -3.4, z, -0.214, 0.115)
			_deck_beam(k, -1.8, 4.49, z, -0.214, 0.115)
		else:
			_deck_beam(k, -4.49, 4.49, z, -0.214, 0.115)

	for x: float in [-4.43, 4.43, -1.19, 1.19]:
		_box(k, S, Vector3(x, -0.05, -0.36), Vector3(0.12, 0.33, 8.26), 0.009)
	for x: float in [-3.47, -1.73]:
		_box(k, R, Vector3(x, -0.047, 2.6), Vector3(0.10, 0.335, 1.83), 0.009)
	for z: float in [1.73, 3.47]:
		_box(k, S, Vector3(-2.6, -0.047, z), Vector3(1.84, 0.335, 0.10), 0.008)

	# Hochgezogene Laschen am Durchbruch.
	for i: int in 6:
		var z := 1.84 + i * 0.286
		var h := 0.058 + 0.025 * sin(i * 2.4)
		var poly := PackedVector2Array([
			Vector2(-3.71, 0.184), Vector2(-3.49, 0.184),
			Vector2(-3.35, 0.206 + h), Vector2(-3.39, 0.235 + h * 0.65),
			Vector2(-3.53, 0.224), Vector2(-3.71, 0.224)
		])
		k.mat(R if i % 3 == 0 else M, 0.68, 0.57)
		k.push(Vector3(0, 0, z)).extrude(poly, 0.242, 0.005).pop()

	# Landefeld mit unterbrochenen Leitlinien und Mittelmarke.
	for s: float in [-1.0, 1.0]:
		var x := 0.6 + s * 1.64
		for i: int in 6:
			_box(k, W, Vector3(x, 0.218, -2.91 + i * 1.04), Vector3(0.105, 0.05, 0.68), 0.003)
		for z: float in [-3.42, 2.95]:
			_box(k, W, Vector3(0.6 + s * 1.19, 0.218, z), Vector3(1.02, 0.05, 0.12), 0.004)
		for z: float in [-2.95, 2.49]:
			_tie(k, 0.6 + s * 1.96, z)
		_box(k, S, Vector3(0.6 + s * 0.76, 0.245, 0.08), Vector3(0.23, 0.11, 4.98), 0.013)
		_box(k, K, Vector3(0.6 + s * 0.76, 0.279, 0.08), Vector3(0.17, 0.042, 4.77), 0.007)
	for z: float in [-1.2, 1.2]:
		_box(k, W, Vector3(0.6, 0.219, z), Vector3(0.93, 0.05, 0.12), 0.003)
	_box(k, W, Vector3(0.6, 0.217, 0), Vector3(0.12, 0.05, 2.33), 0.003)
	for s: float in [-1.0, 1.0]:
		for i: int in 8:
			_box(k, G, Vector3(s * 4.12, 0.242, -3.95 + i * 1.03), Vector3(0.65, 0.116, 0.96), 0.008)


static func _ga_wand(k: MeshKit) -> void:
	# Außenblech mit durchlaufender Türöffnung. Die Spanten stehen zum Hangar.
	k.push_x(Transform3D(Basis(Z, Y, -X), Vector3(0.25, 0, 0)))
	k.mat(H, 0.46, 0.67).frame(_rect(-4.5, -2.7, 4.5, 2.7), _rect(0.79, -2.49, 2.21, -0.26), 0.10)
	k.pop()
	for y: float in [-2.61, 2.61]:
		_box(k, S, Vector3(-0.02, y, 0), Vector3(0.55, 0.18, 9.0), 0.012)
		_box(k, D, Vector3(-0.247, y, 0), Vector3(0.106, 0.17, 8.96), 0.009)

	for z: float in [-4.4, -3.23, -2.06, -0.89, 0.68, 2.32, 3.36, 4.4]:
		_box(k, S, Vector3(-0.015, 0, z), Vector3(0.47, 5.26, 0.095), 0.007)
		_box(k, D, Vector3(-0.255, 0, z), Vector3(0.09, 5.38, 0.22), 0.009)
		for y: float in [-2.22, 2.22]:
			_box(k, G, Vector3(-0.253, y, z), Vector3(0.094, 0.41, 0.285), 0.011)
			_bolt(k, Vector3(-0.293, y, z), -X, 0.024)

	# Drei getrennte Leitungen mit gemeinsamen, an der Außenhaut sitzenden Schuhen.
	for i: int in 3:
		var y := 0.59 + i * 0.265
		var col := F if i == 0 else (E if i == 1 else B)
		var radius := 0.071 if i != 1 else 0.049
		_pipe(k, col, Vector3(0.068, y, -4.47), Vector3(0.068, y, 4.47), radius)
		for z: float in [-4.31, -3.03, -1.75, -0.47, 0.81, 2.09, 3.37, 4.31]:
			_ring(k, D, Vector3(0.068, y, z), Z, radius + 0.022, radius - 0.008, 0.085, 10)
		for z: float in [-2.49, 2.71]:
			_ring(k, M, Vector3(0.068, y, z), Z, radius + 0.018, radius - 0.009, 0.135, 12)
	for z: float in [-4.31, -3.03, -1.75, -0.47, 0.81, 2.09, 3.37, 4.31]:
		_box(k, S, Vector3(0.162, 0.855, z), Vector3(0.119, 0.83, 0.095), 0.006)
		_box(k, O, Vector3(0.028, 0.855, z), Vector3(0.056, 0.81, 0.092), 0.006)

	# Zweistufige Zarge mit blank geriebenem Einstieg.
	for z: float in [0.769, 2.231]:
		_box(k, S, Vector3(-0.025, -1.37, z), Vector3(0.495, 2.32, 0.135), 0.012)
		_box(k, O, Vector3(-0.259, -1.37, z), Vector3(0.079, 2.31, 0.112), 0.007)
	for y: float in [-2.495, -0.245]:
		_box(k, M, Vector3(-0.024, y, 1.5), Vector3(0.5, 0.13, 1.59), 0.009)
	_box(k, D, Vector3(-0.23, 0.017, 1.5), Vector3(0.14, 0.29, 1.73), 0.014)
	for i: int in 7:
		_box(k, O if i % 2 == 0 else K, Vector3(-0.277, 0.017, 0.84 + i * 0.219), Vector3(0.046, 0.18, 0.19), 0.007)

	for z: float in [-3.72, -1.48, 2.87]:
		_box(k, G, Vector3(0.16, -1.12, z), Vector3(0.105, 1.75, 0.83), 0.017)
		for y: float in [-1.81, -0.43]:
			_box(k, S, Vector3(0.078, y, z), Vector3(0.09, 0.105, 0.73), 0.006)
		for i: int in 4:
			_box(k, D, Vector3(0.082, -1.42 + i * 0.17, z), Vector3(0.082, 0.068, 0.53), 0.005)

	for z: float in [-3.83, -2.65, -1.48, -0.16, 1.5, 2.82, 3.89]:
		_box(k, G, Vector3(0.19, 1.96, z), Vector3(0.085, 0.84, 0.88), 0.015)
		_box(k, R, Vector3(0.124, 1.64, z), Vector3(0.063, 0.078, 0.82), 0.005)


static func _ga_dach(k: MeshKit) -> void:
	# Das Lüfterfeld ist zwischen den beiden unterbrochenen Spanten offen.
	var hole := Rect2(1.77, -1.64, 1.26, 2.78)
	_deck_plate(k, G, 0.244, 0.112, -3.0, 2.16, hole)
	_deck_tear(k, G, 0.236, 0.11, 2.14, 3.0, 3, -0.22)

	for z: float in [-2.91, -2.13, -1.49, -0.78, -0.07, 0.64, 1.32, 2.06]:
		if z > -1.75 and z < 1.25:
			_deck_beam(k, -4.49, 1.79, z, -0.292, 0.211)
			_deck_beam(k, 3.01, 4.49, z, -0.292, 0.211)
		else:
			_deck_beam(k, -4.49, 4.49, z, -0.292, 0.211)

	for x: float in [-4.41, 4.41, -1.76, 0.63]:
		_box(k, S, Vector3(x, -0.041, -0.39), Vector3(0.13, 0.518, 5.22), 0.009)
		_box(k, D, Vector3(x, -0.259, -0.39), Vector3(0.265, 0.082, 5.21), 0.007)

	for x: float in [1.724, 3.076]:
		_box(k, S, Vector3(x, -0.025, -0.25), Vector3(0.14, 0.49, 3.02), 0.011)
		_box(k, M, Vector3(x, -0.265, -0.25), Vector3(0.18, 0.07, 2.96), 0.007)
		for i: int in 6:
			_bolt(k, Vector3(x, -0.293, -1.49 + 0.49 * i), -Y, 0.021)
	for z: float in [-1.687, 1.187]:
		_box(k, R, Vector3(2.4, -0.028, z), Vector3(1.47, 0.49, 0.135), 0.009)

	# Abgerissene Stummel der Lüfterbefestigung.
	for x: float in [1.73, 3.07]:
		for z: float in [-1.32, 0.84]:
			_box(k, O, Vector3(x, -0.159, z), Vector3(0.198, 0.2, 0.24), 0.015)

	for x: float in [-3.54, -2.47, -0.66, 1.17, 3.81]:
		var tail := 2.38 + 0.25 * sin(x * 3.1)
		_bar(k, R, Vector3(x, 0.155, 1.93), Vector3(x + 0.12, -0.045, tail), 0.12, 0.09)
		_bar(k, M, Vector3(x + 0.12, -0.045, tail), Vector3(x + 0.17, -0.143, tail + 0.13), 0.083, 0.075)

	for i: int in 3:
		var x := -3.37 + i * 0.23
		_pipe(k, B if i == 0 else D, Vector3(x, 0.075, -2.98), Vector3(x, 0.075, 2.12), 0.052)
	for z: float in [-2.83, -1.57, -0.31, 0.95, 2.03]:
		_box(k, S, Vector3(-3.14, 0.145, z), Vector3(0.76, 0.145, 0.10), 0.007)
		_box(k, M, Vector3(-3.14, 0.028, z), Vector3(0.73, 0.07, 0.11), 0.007)


# Das Türblatt hat eine verformte Vorder- und Rückhaut mit gleicher Stärke.
static func _gate_leaf(k: MeshKit, side: float) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var nx := 12
	var ny := 16
	for j: int in ny + 1:
		var v := float(j) / float(ny)
		var y := lerpf(-2.29, 2.29, v)
		for i: int in nx + 1:
			var u := float(i) / float(nx)
			var x := side * lerpf(0.655, 3.58, u)
			var dent := 0.0
			if side > 0.0:
				dent = 0.137 * exp(-2.7 * (x - 1.94) * (x - 1.94) - 1.55 * (y - 0.22) * (y - 0.22))
				dent *= sin(PI * u) * sin(PI * v)
			var p := Vector3(x, y, dent - 0.038)
			front.push_back(p + Z * 0.066)
			back.push_back(p - Z * 0.066)
	_skin(k, front, back, nx, ny, Z, H if side < 0.0 else G, G)

	_box(k, D, Vector3(side * 0.732, 0, -0.032), Vector3(0.235, 4.58, 0.33), 0.014)
	_box(k, M, Vector3(side * 0.63, 0, 0.007), Vector3(0.06, 4.52, 0.32), 0.007)
	_box(k, S, Vector3(side * 3.43, 0, -0.037), Vector3(0.29, 4.57, 0.305), 0.012)
	for y: float in [-2.12, -1.34, 1.42, 2.12]:
		_box(k, S, Vector3(side * 2.12, y, 0.065), Vector3(2.73, 0.135, 0.125), 0.009)
		_box(k, D, Vector3(side * 2.12, y, -0.134), Vector3(2.73, 0.108, 0.09), 0.008)
	for i: int in 12:
		var y := -2.035 + i * 0.369
		k.push(Vector3(side * 0.761, y, 0.145), Vector3(0, 0, -side * 27.0))
		_box(k, O if i % 2 == 0 else K, Vector3.ZERO, Vector3(0.159, 0.32, 0.052), 0.005)
		k.pop()
	for y: float in [-1.75, 1.78]:
		_box(k, G, Vector3(side * 2.13, y, 0.074), Vector3(1.91, 0.46, 0.11), 0.015)
		for i: int in 5:
			_box(k, D, Vector3(side * (1.45 + i * 0.34), y, 0.138), Vector3(0.21, 0.105, 0.05), 0.004)
	for y: float in [-1.92, -0.72, 0.73, 1.93]:
		_bolt(k, Vector3(side * 3.43, y, 0.112), Z, 0.042)


static func _ga_tor(k: MeshKit) -> void:
	# Umlaufender Kastenrahmen mit voneinander getrennten Laufbahnen.
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * 3.71, 0, 0), Vector3(0.38, 5.4, 0.5), 0.018)
		_box(k, D, Vector3(0, s * 2.49, 0), Vector3(7.16, 0.42, 0.5), 0.015)
		_box(k, M, Vector3(0, s * 2.265, 0.149), Vector3(7.23, 0.13, 0.16), 0.008)
		_box(k, S, Vector3(0, s * 2.26, -0.16), Vector3(7.23, 0.12, 0.15), 0.008)
		_gate_leaf(k, s)
		for y: float in [-1.83, 0.0, 1.83]:
			_box(k, R, Vector3(s * 3.537, y, 0.122), Vector3(0.195, 0.49, 0.226), 0.014)
			_cyl(k, M, Vector3(s * 3.515, y, 0.205), Z, 0.112, 0.088, 12)
	for i: int in 9:
		var x := -3.12 + i * 0.78
		_box(k, G, Vector3(x, 2.49, 0.209), Vector3(0.59, 0.24, 0.078), 0.009)
		if i % 3 == 1:
			_box(k, O, Vector3(x, 2.487, 0.222), Vector3(0.34, 0.17, 0.055), 0.008)


static func _crane_truck(k: MeshKit, side: float) -> void:
	var x := side * 3.65
	_box(k, D, Vector3(x, 0.342, 0), Vector3(0.6, 0.395, 1.4), 0.025)
	_box(k, S, Vector3(x, 0.543, 0), Vector3(0.58, 0.114, 1.37), 0.012)
	for z: float in [-0.45, 0.45]:
		_cyl(k, K, Vector3(x - side * 0.065, 0.385, z), X, 0.205, 0.485, 16)
		_cyl(k, M, Vector3(x - side * 0.297, 0.385, z), X, 0.135, 0.087, 12)
		_cyl(k, O, Vector3(x - side * 0.335, 0.385, z), X, 0.077, 0.055, 10)
		_box(k, O, Vector3(x, 0.18, z), Vector3(0.55, 0.18, 0.34), 0.016)
	for z: float in [-0.29, 0.29]:
		_bolt(k, Vector3(x - side * 0.288, 0.295, z), -X * side, 0.034)


static func _hook(k: MeshKit, p: Vector3) -> void:
	var path := PackedVector3Array([
		Vector3(0, 0.095, 0), Vector3(0, 0.037, 0),
		Vector3(-0.058, -0.006, 0), Vector3(-0.069, -0.064, 0),
		Vector3(-0.038, -0.111, 0), Vector3(0.026, -0.122, 0),
		Vector3(0.083, -0.085, 0), Vector3(0.094, -0.028, 0)
	])
	k.push(p)
	k.mat(M, 0.79, 0.43).tube(MeshKit.smooth_points(path, 3), 0.031, 8)
	_cyl(k, R, Vector3(0, 0.076, 0), Y, 0.054, 0.067, 10)
	_bar(k, D, Vector3(0.002, 0.023, 0), Vector3(0.088, -0.047, 0), 0.018, 0.026, 0.003)
	k.pop()


static func _ga_kran(k: MeshKit) -> void:
	# Zwei Hohlprofilbahnen, Endfahrwerke und zwischen den Bahnen geführte Katze.
	for s: float in [-1.0, 1.0]:
		_crane_truck(k, s)
		var z := s * 0.365
		_box(k, S, Vector3(0, 0.342, z), Vector3(7.08, 0.27, 0.086), 0.007)
		for y: float in [0.198, 0.485]:
			_box(k, G, Vector3(0, y, z), Vector3(7.11, 0.075, 0.29), 0.009)
		_box(k, M, Vector3(0, 0.172, z), Vector3(7.08, 0.054, 0.18), 0.006)
		for i: int in 10:
			_box(k, D, Vector3(-3.16 + i * 0.705, 0.346, z), Vector3(0.074, 0.28, 0.239), 0.005)
	for x: float in [-3.23, -1.71, 0.0, 1.68, 3.23]:
		_box(k, S, Vector3(x, 0.393, 0), Vector3(0.135, 0.19, 0.78), 0.009)

	var cx := -0.93
	_box(k, O, Vector3(cx, 0.133, 0), Vector3(1.13, 0.22, 1.07), 0.027)
	_box(k, D, Vector3(cx, 0.033, 0), Vector3(0.83, 0.188, 0.76), 0.02)
	for s: float in [-1.0, 1.0]:
		for dx: float in [-0.385, 0.385]:
			_cyl(k, K, Vector3(cx + dx, 0.205, s * 0.474), Z, 0.12, 0.15, 14)
			_cyl(k, M, Vector3(cx + dx, 0.205, s * 0.55), Z, 0.074, 0.055, 10)
		_box(k, G, Vector3(cx, 0.084, s * 0.49), Vector3(0.48, 0.143, 0.16), 0.011)
	_cyl(k, S, Vector3(cx, 0.023, 0), Z, 0.165, 0.66, 16)
	for z: float in [-0.294, 0.294]:
		_cyl(k, R, Vector3(cx, 0.023, z), Z, 0.188, 0.068, 16)
	_cyl(k, K, Vector3(cx, -0.078, 0), Y, 0.096, 0.154, 12)

	# Versetzte, sich berührende Kettenglieder.
	for i: int in 4:
		var rot := Vector3(90, 0, 0) if i % 2 == 0 else Vector3(0, 0, 90)
		k.push(Vector3(cx, -0.154 - i * 0.069, 0), rot)
		k.mat(M if i % 2 == 0 else D, 0.72, 0.46).torus(0.055, 0.022, 12, 6)
		k.pop()
	_hook(k, Vector3(cx, -0.447, 0))

	_pipe(k, E, Vector3(-3.48, 0.407, -0.553), Vector3(3.48, 0.407, -0.553), 0.032)
	for i: int in 7:
		_box(k, D, Vector3(-3.39 + i * 1.13, 0.408, -0.47), Vector3(0.09, 0.105, 0.233), 0.006)


# Geschlossener, konischer Rumpfabschnitt zwischen zwei achteckigen Querschnitten.
static func _hull_band(k: MeshKit, outer0: PackedVector2Array, outer1: PackedVector2Array, inner0: PackedVector2Array, inner1: PackedVector2Array, z0: float, z1: float, col: Color, glass := false) -> void:
	var n := outer0.size()
	for i: int in n:
		var j := (i + 1) % n
		var a := Vector3(outer0[i].x, outer0[i].y, z0)
		var b := Vector3(outer0[j].x, outer0[j].y, z0)
		var c := Vector3(outer1[j].x, outer1[j].y, z1)
		var d := Vector3(outer1[i].x, outer1[i].y, z1)
		var e := Vector3(inner0[i].x, inner0[i].y, z0)
		var f := Vector3(inner0[j].x, inner0[j].y, z0)
		var g := Vector3(inner1[j].x, inner1[j].y, z1)
		var h := Vector3(inner1[i].x, inner1[i].y, z1)
		var hint := (a + b + c + d - e - f - g - h) * 0.25
		var paint := col
		if glass and i in [0, 1, 2]:
			paint = Color("385762")
		k.mat(paint, 0.37, 0.28 if glass and i in [0, 1, 2] else 0.62)
		_face(k, a, b, c, d, hint)
		k.mat(D, 0.44, 0.68)
		_face(k, e, f, g, h, -hint)
		k.mat(S, 0.61, 0.55)
		_face(k, a, b, f, e, -Z, 0.5)
		_face(k, d, c, g, h, Z, 0.5)


static func _boat_seat(k: MeshKit, x: float) -> void:
	_box(k, S, Vector3(x, -0.461, -1.948), Vector3(0.31, 0.36, 0.39), 0.018)
	_box(k, D, Vector3(x, -0.257, -1.95), Vector3(0.525, 0.14, 0.5), 0.033)
	_box(k, K, Vector3(x, -0.197, -1.975), Vector3(0.46, 0.116, 0.435), 0.045)
	k.push(Vector3(x, 0.022, -1.73), Vector3(9, 0, 0))
	_box(k, S, Vector3.ZERO, Vector3(0.48, 0.61, 0.105), 0.032)
	_box(k, K, Vector3(0, 0.045, -0.066), Vector3(0.412, 0.48, 0.10), 0.036)
	_box(k, G, Vector3(0, 0.309, -0.035), Vector3(0.3, 0.18, 0.14), 0.029)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_bar(k, R, Vector3(x + s * 0.144, -0.169, -2.068), Vector3(x + s * 0.14, 0.213, -1.839), 0.043, 0.032, 0.004)


static func _boat_jet(k: MeshKit, side: float, z: float) -> void:
	_box(k, S, Vector3(side * 1.126, -0.175, z), Vector3(0.24, 0.57, 0.66), 0.04)
	_cyl(k, D, Vector3(side * 1.201, -0.175, z), X, 0.278, 0.216, 16)
	var profile := PackedVector2Array([
		Vector2(0.216, 0.0), Vector2(0.24, 0.067),
		Vector2(0.235, 0.119), Vector2(0.26, 0.188),
		Vector2(0.26, 0.204), Vector2(0.193, 0.204),
		Vector2(0.166, 0.113), Vector2(0.148, 0.02),
		Vector2(0.148, 0.0), Vector2(0.216, 0.0)
	])
	k.mat(M, 0.78, 0.47).push_dir(Vector3(side * 1.196, -0.175, z), X * side)
	k.lathe(profile, 16).pop()
	_cyl(k, K, Vector3(side * 1.299, -0.175, z), X, 0.158, 0.036, 16)
	_ring(k, R, Vector3(side * 1.353, -0.175, z), X, 0.255, 0.221, 0.047, 16)


static func _ga_boot(k: MeshKit) -> void:
	# Durchgehende Kabine. Die beiden Sitze liegen vor dem freien Frachtraum.
	var outer := _oct(1.11, 0.83, 0.25)
	var inner := _oct(1.01, 0.73, 0.19)
	var nose := _oct(0.83, 0.46, 0.19)
	var nose_in := _oct(0.73, 0.36, 0.14)
	_hull_band(k, outer, outer, inner, inner, -1.53, 2.415, H)
	_hull_band(k, nose, outer, nose_in, inner, -2.49, -1.52, G, true)
	k.mat(G, 0.53, 0.61).push(Vector3(0, 0, -2.535))
	k.extrude(nose, 0.13, 0.023).pop()

	# Das Heckschott hat eine freie, durchgehende Einstiegsluke.
	k.mat(S, 0.52, 0.6).push(Vector3(0, 0, 2.429))
	k.frame(outer, _oct(0.575, 0.55, 0.043), 0.13).pop()
	_frame(k, M, Vector3(0, 0, 2.495), 1.35, 1.29, 1.075, 1.034, 0.123, 0.052)
	_frame(k, K, Vector3(0, 0, 2.55), 1.17, 1.14, 1.035, 0.998, 0.066, 0.036)

	for s: float in [-1.0, 1.0]:
		# Seitlich aufgeschobene Klappenhälften.
		_box(k, G, Vector3(s * 0.834, 0, 2.533), Vector3(0.421, 1.105, 0.134), 0.019)
		_box(k, D, Vector3(s * 0.84, 0, 2.557), Vector3(0.258, 0.845, 0.086), 0.013)
		for y: float in [-0.43, 0.43]:
			_box(k, O, Vector3(s * 0.844, y, 2.56), Vector3(0.345, 0.091, 0.079), 0.006)
		_boat_seat(k, s * 0.428)

		# Kufen mit hochgezogenem Bug und drei verschraubten Beinen.
		var ski := PackedVector2Array([
			Vector2(-2.29, -0.822), Vector2(-2.04, -1.0),
			Vector2(2.19, -1.0), Vector2(2.29, -0.926),
			Vector2(2.12, -0.873), Vector2(-1.99, -0.873),
			Vector2(-2.25, -0.745)
		])
		k.push_x(Transform3D(Basis(Z, Y, -X), Vector3(s * 0.76, 0, 0)))
		k.mat(D, 0.64, 0.55).extrude(ski, 0.22, 0.012).pop()
		for z: float in [-1.67, 0.0, 1.73]:
			_box(k, S, Vector3(s * 0.76, -0.825, z), Vector3(0.18, 0.215, 0.29), 0.018)
			_box(k, M, Vector3(s * 0.76, -0.876, z), Vector3(0.25, 0.085, 0.375), 0.012)

		_boat_jet(k, s, -0.88)
		_boat_jet(k, s, 1.43)
		_box(k, S, Vector3(s * 1.105, 0.27, 0.39), Vector3(0.135, 0.25, 3.53), 0.015)
		for z: float in [-1.06, -0.32, 0.42, 1.16, 1.9]:
			_box(k, G, Vector3(s * 1.149, 0.269, z), Vector3(0.098, 0.18, 0.6), 0.012)
		for z: float in [-1.25, 0.71, 2.21]:
			_box(k, S, Vector3(s * 0.91, 0.649, z), Vector3(0.155, 0.174, 0.114), 0.016)

	# Die Frontscheibe ist die schräge obere Facette des Bugsegments.
	for x: float in [-0.635, 0.0, 0.635]:
		_bar(k, S, Vector3(x, 0.46, -2.48), Vector3(x, 0.83, -1.515), 0.053, 0.065)
	var crack := PackedVector3Array([
		Vector3(-0.41, 0.521, -2.354),
		Vector3(-0.27, 0.591, -2.17),
		Vector3(-0.31, 0.633, -2.066),
		Vector3(-0.135, 0.687, -1.921),
		Vector3(-0.185, 0.731, -1.81),
		Vector3(-0.063, 0.813, -1.591)
	])
	k.mat(K, 0.12, 0.79).tube(crack, 0.017, 6)
	k.mat(M, 0.6, 0.45).tube(PackedVector3Array([
		crack[2], Vector3(-0.476, 0.655, -2.008),
		Vector3(-0.56, 0.695, -1.904)
	]), 0.014, 6)
	_box(k, D, Vector3(0, 0.864, 0.31), Vector3(1.23, 0.115, 1.83), 0.028)
	_box(k, G, Vector3(0, 0.935, 0.31), Vector3(1.08, 0.13, 1.65), 0.032)
	for i: int in 6:
		_box(k, S, Vector3(0, 0.968, -0.26 + 0.224 * i), Vector3(0.79, 0.064, 0.093), 0.009)
	for x: float in [-0.51, 0.51]:
		_box(k, D, Vector3(x, -0.095, -2.552), Vector3(0.32, 0.17, 0.092), 0.014)
		k.mat(Color("d9d4b8"), 0.23, 0.32, 0.19)
		k.push_dir(Vector3(x, -0.095, -2.569), -Z).cyl(0.068, 0.062, 12, 0.007).pop()


# Trägerseite im lokalen System. +Y weist zur Containerwand.
static func _console(k: MeshKit, z: float) -> void:
	_box(k, S, Vector3(0, 1.003, z), Vector3(2.07, 0.125, 0.19), 0.009)
	_box(k, D, Vector3(0, 1.081, z), Vector3(1.31, 0.117, 0.34), 0.016)
	_box(k, O, Vector3(0, 1.151, z), Vector3(1.15, 0.098, 0.42), 0.013)
	for s: float in [-1.0, 1.0]:
		_box(k, O, Vector3(s * 0.617, 1.133, z), Vector3(0.185, 0.134, 0.365), 0.011)
		_box(k, K, Vector3(s * 0.391, 1.17, z), Vector3(0.208, 0.06, 0.26), 0.009)
		_bar(k, S, Vector3(s * 0.96, 1.005, z - 0.27), Vector3(s * 0.54, 1.116, z), 0.11, 0.12)
		_cyl(k, M, Vector3(s * 0.603, 1.13, z + 0.178), Z, 0.062, 0.075, 8, 0.0)


static func _truss_frame(k: MeshKit, z: float) -> void:
	_frame(k, S, Vector3(0, 0, z), 2.25, 2.25, 1.73, 1.73, 0.18, 0.115)
	_frame(k, D, Vector3(0, 0, z), 2.12, 2.12, 1.65, 1.65, 0.112, 0.088)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_box(k, G, Vector3(sx * 0.997, sy * 0.997, z), Vector3(0.32, 0.32, 0.17), 0.014)


static func _truss_side(k: MeshKit, broken: bool, side: int) -> void:
	var start := -2.5 if broken else -3.0
	var middle := -0.12 if broken else 0.0
	# Kurze Eckdiagonalen lassen in jeder Hälfte ein großes freies Rechteck.
	for s: float in [-1.0, 1.0]:
		_bar(k, S, Vector3(s * 0.995, 0.988, start + 0.84), Vector3(s * 0.32, 0.988, start + 0.075), 0.107, 0.115)
		_bar(k, D, Vector3(s * 0.995, 1.004, middle - 0.73), Vector3(s * 0.4, 1.004, middle - 0.045), 0.095, 0.104)
		if not broken:
			_bar(k, S, Vector3(s * 0.995, 0.988, 2.19), Vector3(s * 0.32, 0.988, 2.925), 0.107, 0.115)
			_bar(k, D, Vector3(s * 0.995, 1.004, 0.73), Vector3(s * 0.4, 1.004, 0.045), 0.095, 0.104)
		else:
			_bar(k, S, Vector3(s * 0.986, 0.985, 0.56), Vector3(s * 0.46, 0.987, -0.08), 0.11, 0.11)
	_console(k, -1.8)
	if not broken:
		_console(k, 1.8)
	elif side == 0 or side == 3:
		# Verbliebene Konsole mit einem ausgebrochenen Fuß.
		_box(k, S, Vector3(0, 1.011, 1.8), Vector3(2.07, 0.125, 0.18), 0.008)
		_box(k, O, Vector3(-0.19, 1.117, 1.8), Vector3(1.21, 0.166, 0.32), 0.015)
		_box(k, M, Vector3(-0.611, 1.157, 1.8), Vector3(0.212, 0.086, 0.23), 0.009)
		_bar(k, R, Vector3(0.955, 1.01, 1.6), Vector3(0.355, 1.106, 1.78), 0.103, 0.098)


static func _truss_lines(k: MeshKit, broken: bool) -> void:
	var z0 := -2.47 if broken else -2.97
	var z1 := 1.35 if broken else 2.97
	for i: int in 2:
		var x := -0.39 + i * 0.255
		var radius := 0.063 if i == 0 else 0.047
		_pipe(k, F if i == 0 else E, Vector3(x, 0.843, z0), Vector3(x, 0.843, z1), radius)
		for j: int in 5:
			var z := lerpf(z0 + 0.09, z1 - 0.09, float(j) / 4.0)
			_ring(k, M, Vector3(x, 0.843, z), Z, radius + 0.016, radius - 0.008, 0.071, 10)
		if broken:
			var path := PackedVector3Array([
				Vector3(x, 0.843, 1.324), Vector3(x + 0.023, 0.84, 1.51),
				Vector3(x - 0.09, 0.875, 1.74), Vector3(x - 0.073, 0.956, 1.92 + i * 0.175)
			])
			k.mat(F if i == 0 else E, 0.33, 0.62).tube(MeshKit.smooth_points(path, 3), radius, 8)
			_ring(k, M, path[3], path[3] - path[2], radius + 0.008, radius * 0.61, 0.055, 10)
	for j: int in 5:
		var z := lerpf(z0 + 0.09, z1 - 0.09, float(j) / 4.0)
		_box(k, D, Vector3(-0.263, 0.911, z), Vector3(0.58, 0.104, 0.11), 0.006)
		_box(k, S, Vector3(-0.665, 0.965, z), Vector3(0.744, 0.116, 0.117), 0.006)
		_box(k, O, Vector3(-0.263, 0.788, z), Vector3(0.5, 0.07, 0.092), 0.005)


static func _gc_traeger(k: MeshKit) -> void:
	# Vier Längsgurte tragen Querrahmen, Containerfüße und die Leitungstrasse.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_box(k, S, Vector3(sx * 1.004, sy * 1.004, 0), Vector3(0.242, 0.242, 6.0), 0.019)
			_box(k, D, Vector3(sx * 1.095, sy * 0.997, 0), Vector3(0.086, 0.29, 5.96), 0.007)
			_box(k, G, Vector3(sx * 0.998, sy * 1.097, 0), Vector3(0.286, 0.086, 5.96), 0.007)
	for z: float in [-2.91, 0.0, 2.91]:
		_truss_frame(k, z)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		_truss_side(k, false, i)
		k.pop()
	_truss_lines(k, false)


# Verdrillter Gurt mit versetzten, gezackten Stirnflächen.
static func _broken_chord(k: MeshKit, sx: float, sy: float, index: int) -> void:
	var ends := PackedFloat32Array([2.5, 1.58, 2.23, 1.97])
	var limit := ends[index]
	var slices := 7
	var points := PackedVector3Array()
	var section := _oct(0.12, 0.12, 0.027)
	for j: int in slices + 1:
		var t := float(j) / float(slices)
		var bend := t * t
		var center := Vector3(sx * (1.004 - 0.085 * bend), sy * (1.004 - 0.094 * bend), lerpf(0.24, limit - 0.075, t))
		for i: int in 8:
			var q := section[i].rotated(bend * (0.35 + index * 0.13))
			var p := center + Vector3(q.x, q.y, 0)
			if j == slices:
				p.z += 0.075 if i == 0 else -0.012 * ((i * 5 + index) % 8)
			points.push_back(p)
	for j: int in slices:
		for i: int in 8:
			var q := j * 8 + i
			var r := j * 8 + (i + 1) % 8
			var hint2 := (section[i] + section[(i + 1) % 8]).rotated(pow(float(j) / slices, 2.0) * (0.35 + index * 0.13))
			k.mat(R if j == slices - 1 and i % 3 == 0 else S, 0.58, 0.6)
			_face(k, points[q], points[r], points[r + 8], points[q + 8], Vector3(hint2.x, hint2.y, 0), 0.45)
	for e: int in 2:
		var base := 0 if e == 0 else slices * 8
		var center := Vector3.ZERO
		for i: int in 8:
			center += points[base + i] / 8.0
		for i: int in 8:
			var a := points[base + i]
			var b := points[base + (i + 1) % 8]
			var normal := (a - center).cross(b - center).normalized()
			if normal.dot(Z) * (1.0 if e == 1 else -1.0) < 0.0:
				normal = -normal
			k.mat(M if e == 1 else D, 0.75, 0.47)
			k.tri(k.vert(center, normal), k.vert(a, normal, 1.0), k.vert(b, normal, 1.0))


static func _gc_traeger_bruch(k: MeshKit) -> void:
	var index := 0
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_box(k, S, Vector3(sx * 1.004, sy * 1.004, -1.1), Vector3(0.242, 0.242, 2.8), 0.017)
			_box(k, D, Vector3(sx * 1.095, sy * 0.997, -1.14), Vector3(0.086, 0.29, 2.68), 0.007)
			_broken_chord(k, sx, sy, index)
			index += 1
	_truss_frame(k, -2.41)
	_truss_frame(k, -0.12)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		_truss_side(k, true, i)
		k.pop()
	_truss_lines(k, true)
	for s: float in [-1.0, 1.0]:
		_bar(k, R, Vector3(s * 0.985, -0.99, 0.53), Vector3(s * 0.63, -0.9, 1.04), 0.123, 0.11)
		_bar(k, M, Vector3(s * 0.63, -0.9, 1.04), Vector3(s * 0.57, -0.81, 1.177), 0.104, 0.086)


static func _head_lamp(k: MeshKit, x: float) -> void:
	_box(k, S, Vector3(x, 0.785, -1.174), Vector3(0.735, 0.69, 0.34), 0.056)
	_cyl(k, D, Vector3(x, 0.785, -1.319), -Z, 0.311, 0.202, 20)
	_ring(k, M, Vector3(x, 0.785, -1.41), Z, 0.293, 0.228, 0.12, 20)
	k.mat(Color("d6d6bd"), 0.22, 0.28, 0.31)
	k.push_dir(Vector3(x, 0.785, -1.412), -Z).cyl(0.234, 0.08, 20, 0.013).pop()
	for s: float in [-1.0, 1.0]:
		_box(k, D, Vector3(x + s * 0.124, 0.785, -1.458), Vector3(0.031, 0.514, 0.041), 0.005)


static func _gc_kopf(k: MeshKit) -> void:
	# Achtkantmantel. Das rechte Feld ist ein gelochtes Wartungsschott.
	var outer := _oct(2.2, 2.2, 0.83)
	var inner := _oct(2.045, 2.045, 0.746)
	for i: int in 8:
		if i == 7:
			continue
		var j := (i + 1) % 8
		var poly := PackedVector2Array([outer[i], outer[j], inner[j], inner[i]])
		k.mat(H if i % 2 == 0 else G, 0.51, 0.64)
		k.push(Vector3(0, 0, 0.196)).extrude(poly, 2.39, 0.006).pop()

	k.push_x(Transform3D(Basis(Z, Y, -X), Vector3(2.122, 0, 0)))
	k.mat(G, 0.48, 0.67).frame(_rect(-1.005, -1.38, 1.395, 1.38), _rect(-0.61, -0.61, 0.61, 0.61), 0.156)
	k.pop()
	k.push_x(Transform3D(Basis(Z, Y, -X), Vector3(2.077, 0, 0)))
	_frame(k, S, Vector3.ZERO, 1.52, 1.52, 1.13, 1.13, 0.238, 0.075)
	_frame(k, M, Vector3(0, 0, -0.071), 1.24, 1.24, 1.065, 1.065, 0.097, 0.043)
	k.pop()

	# Frontplatte und Durchstieg zum Mittelträger.
	k.mat(S, 0.53, 0.59).push(Vector3(0, 0, -1.045))
	k.extrude(outer, 0.19, 0.016).pop()
	k.mat(G, 0.53, 0.6).push(Vector3(0, 0, 1.404))
	k.frame(outer, _oct(0.81, 0.81, 0.057), 0.192).pop()
	_frame(k, S, Vector3(0, 0, 1.387), 2.43, 2.43, 1.54, 1.54, 0.226, 0.16)
	_frame(k, M, Vector3(0, 0, 1.431), 1.73, 1.73, 1.465, 1.465, 0.138, 0.045)

	# Rezess der Kupplung, konisches Maul und Verriegelungsbacken.
	_cyl(k, K, Vector3(0, 0, -1.173), Z, 0.852, 0.107, 24)
	var profile := PackedVector2Array([
		Vector2(0.88, 0.0), Vector2(0.934, 0.067),
		Vector2(0.921, 0.179), Vector2(0.819, 0.319),
		Vector2(0.733, 0.365), Vector2(0.56, 0.365),
		Vector2(0.496, 0.25), Vector2(0.415, 0.095),
		Vector2(0.415, 0.0), Vector2(0.88, 0.0)
	])
	k.mat(D, 0.72, 0.48).push_dir(Vector3(0, 0, -1.135), -Z)
	k.lathe(profile, 24).pop()
	_ring(k, M, Vector3(0, 0, -1.446), Z, 0.819, 0.704, 0.09, 24)
	_cyl(k, S, Vector3(0, 0, -1.226), Z, 0.274, 0.15, 16)
	_cyl(k, M, Vector3(0, 0, -1.326), Z, 0.147, 0.115, 12)
	for i: int in 8:
		var angle := TAU * float(i) / 8.0
		k.push(Vector3.ZERO, Vector3(0, 0, rad_to_deg(angle)))
		_box(k, O if i % 2 == 0 else S, Vector3(0.934, 0, -1.245), Vector3(0.34, 0.223, 0.242), 0.018)
		_bolt(k, Vector3(0.998, 0, -1.36), -Z, 0.043)
		k.pop()

	for s: float in [-1.0, 1.0]:
		_head_lamp(k, s * 1.406)
		# Massiver Schleppbügel mit offenem Auge.
		var x := s * 1.316
		_box(k, R, Vector3(x, -1.105, -1.191), Vector3(0.46, 0.59, 0.26), 0.035)
		_box(k, O, Vector3(x, -1.227, -1.32), Vector3(0.33, 0.38, 0.244), 0.024)
		k.mat(M, 0.78, 0.44).push(Vector3(x, -1.467, -1.369), Vector3(90, 0, 0))
		k.torus(0.222, 0.081, 18, 8).pop()
		_cyl(k, D, Vector3(x, -1.238, -1.36), X, 0.089, 0.45, 12)
	for y: float in [-1.76, 1.76]:
		_box(k, D, Vector3(0, y, -1.136), Vector3(1.92, 0.371, 0.15), 0.028)
		for i: int in 7:
			_box(k, G, Vector3(-0.78 + i * 0.26, y, -1.231), Vector3(0.145, 0.268, 0.104), 0.009)
	for y: float in [-1.04, 1.04]:
		for z: float in [-0.72, 0.0, 0.72]:
			_box(k, S, Vector3(2.047, y, z), Vector3(0.16, 0.23, 0.55), 0.011)
	for z: float in [-0.866, 0.936]:
		_frame(k, D, Vector3(0, 0, z), 4.138, 4.138, 3.77, 3.77, 0.13, 0.76)


# Gewellte Containerhaut. Die Wellen laufen quer zur Längsachse.
# Die innere Lage folgt der äußeren mit konstantem Abstand.
static func _corrugated(k: MeshKit, paint: Color, x0: float, x1: float, z0: float, z1: float, torn: bool, seed: int, amplitude := 0.066) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var nx := 8 if torn else 2
	var waves := maxi(2, int(round((z1 - z0) / 0.37)))
	var ny := waves * 4
	var teeth := PackedFloat32Array([
		0.013, 0.28, 0.064, 0.387, 0.16, 0.049, 0.32, 0.134, 0.22
	])
	for j: int in ny + 1:
		var t := float(j) / float(ny)
		var ridge := 1.0 if j % 4 == 1 or j % 4 == 2 else 0.0
		for i: int in nx + 1:
			var u := float(i) / float(nx)
			var x := lerpf(x0, x1, u)
			var loss := 0.0
			var bend := 0.0
			if torn:
				loss = teeth[(i * 5 + seed) % teeth.size()]
				if i == 3 and seed == 0:
					loss = 0.0
				var damage := clampf((t - 0.68) / 0.32, 0.0, 1.0)
				loss *= damage * damage
				bend = -0.107 * damage * damage * (0.5 + 0.5 * cos(i * 2.13 + seed))
			var z := lerpf(z0, z1, t) - loss
			var height := 1.199 + ridge * amplitude + bend
			front.push_back(Vector3(x, height, z))
			back.push_back(Vector3(x, height - 0.076, z))
	_skin(k, front, back, nx, ny, Y, paint, paint.darkened(0.18), torn)


static func _container_corner(k: MeshKit, sx: float, sy: float, z0: float, z1: float, paint: Color, broken: bool) -> void:
	var length := z1 - z0
	var z := (z0 + z1) * 0.5
	_box(k, paint.darkened(0.23), Vector3(sx * 1.207, sy * 1.207, z), Vector3(0.186, 0.186, length), 0.013)
	_box(k, paint, Vector3(sx * 1.256, sy * 1.118, z), Vector3(0.088, 0.201, length - 0.02), 0.008)
	_box(k, paint, Vector3(sx * 1.118, sy * 1.256, z), Vector3(0.201, 0.088, length - 0.02), 0.008)
	_box(k, D, Vector3(sx * 1.179, sy * 1.179, z0 + 0.116), Vector3(0.242, 0.242, 0.232), 0.018)
	if not broken:
		_box(k, D, Vector3(sx * 1.179, sy * 1.179, z1 - 0.116), Vector3(0.242, 0.242, 0.232), 0.018)
	else:
		_box(k, R, Vector3(sx * 1.195, sy * 1.195, z1 - 0.091), Vector3(0.202, 0.202, 0.147), 0.011)
		_box(k, M, Vector3(sx * 1.209, sy * 1.209, z1 - 0.025), Vector3(0.151, 0.151, 0.05), 0.006)


static func _container_front(k: MeshKit, paint: Color, z0: float) -> void:
	_box(k, paint, Vector3(0, 0, z0 + 0.048), Vector3(2.45, 2.45, 0.096), 0.011)
	_frame(k, paint.darkened(0.2), Vector3(0, 0, z0 + 0.094), 2.56, 2.56, 2.15, 2.15, 0.176, 0.072)
	for i: int in 7:
		var x := -0.921 + i * 0.307
		_box(k, paint.darkened(0.1), Vector3(x, 0, z0 + 0.129), Vector3(0.158, 2.245, 0.104), 0.016)
	for y: float in [-0.78, 0.78]:
		_box(k, R, Vector3(0, y, z0 + 0.169), Vector3(2.215, 0.088, 0.085), 0.007)


static func _container_floor(k: MeshKit, paint: Color, start: float, finish: float, broken: bool) -> void:
	k.push(Vector3.ZERO, Vector3(0, 0, 180))
	_corrugated(k, paint.darkened(0.17), -1.21, 1.21, start, finish, broken, 3, 0.061)
	k.pop()
	var z_end := finish - (0.43 if broken else 0.035)
	var length := z_end - start
	_box(k, Color("695c4a"), Vector3(0, -1.113, (start + z_end) * 0.5), Vector3(2.34, 0.095, length), 0.008)
	for x: float in [-0.75, 0.0, 0.75]:
		_box(k, D, Vector3(x, -1.18, (start + z_end) * 0.5), Vector3(0.105, 0.144, length), 0.009)


static func _lash_rails(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for y: float in [-0.81, 0.61]:
			_box(k, D, Vector3(s * 1.099, y, -0.094), Vector3(0.135, 0.146, 5.47), 0.009)
			for i: int in 12:
				var z := -2.57 + 0.444 * i
				_box(k, M, Vector3(s * 1.033, y, z), Vector3(0.065, 0.106, 0.203), 0.006)
				_box(k, K, Vector3(s * 1.004, y, z), Vector3(0.054, 0.055, 0.108), 0.005)


static func _pallet(k: MeshKit) -> void:
	# Gebrochene Latten bleiben an den drei Kufen befestigt.
	k.push(Vector3(-0.18, -1.056, -1.36), Vector3(0, -12, 0))
	var wood := Color("927655")
	var pale := Color("b19a73")
	for x: float in [-0.56, 0.0, 0.56]:
		_box(k, Color("70593f"), Vector3(x, 0.052, 0), Vector3(0.136, 0.13, 1.45), 0.011)
	for i: int in 7:
		var z := -0.621 + i * 0.207
		if i == 2 or i == 3:
			var poly := PackedVector2Array([
				Vector2(-0.71, -0.083), Vector2(0.17, -0.083),
				Vector2(0.29, -0.04), Vector2(0.11, -0.011),
				Vector2(0.24, 0.028), Vector2(0.14, 0.083),
				Vector2(-0.71, 0.083)
			])
			k.push(Vector3(0, 0.138, z), Vector3(90, 0, 0))
			k.mat(pale, 0.04, 0.87).extrude(poly, 0.066, 0.004).pop()
			_box(k, wood, Vector3(0.554, 0.138, z), Vector3(0.334, 0.066, 0.166), 0.005)
		else:
			_box(k, wood if i % 2 == 0 else pale, Vector3(0, 0.138, z), Vector3(1.43, 0.066, 0.168), 0.006)
	for x: float in [-0.56, 0.56]:
		for z: float in [-0.621, 0.621]:
			_cyl(k, D, Vector3(x, 0.17, z), Y, 0.022, 0.018, 8, 0.0)
	k.pop()


static func _container_doors(k: MeshKit) -> void:
	_frame(k, C.darkened(0.2), Vector3(0, 0, 2.89), 2.57, 2.57, 2.332, 2.22, 0.22, 0.065)
	# Rechter Flügel geschlossen, der linke um neunzig Grad nach innen geschwenkt.
	_box(k, C, Vector3(0.591, 0, 2.849), Vector3(1.161, 2.225, 0.095), 0.012)
	_box(k, D, Vector3(0.059, 0, 2.895), Vector3(0.094, 2.206, 0.105), 0.008)
	for y: float in [-0.855, -0.29, 0.275, 0.84]:
		_box(k, C.darkened(0.15), Vector3(0.595, y, 2.911), Vector3(0.985, 0.157, 0.086), 0.011)
	for x: float in [0.28, 0.926]:
		_cyl(k, M, Vector3(x, 0, 2.951), Y, 0.042, 2.258, 10)
		for y: float in [-0.93, -0.32, 0.32, 0.93]:
			_box(k, D, Vector3(x, y, 2.935), Vector3(0.152, 0.097, 0.129), 0.008)
		_box(k, R, Vector3(x - 0.086, -0.171, 2.965), Vector3(0.239, 0.069, 0.069), 0.006)

	_box(k, C, Vector3(-1.104, 0, 2.299), Vector3(0.098, 2.224, 1.165), 0.014)
	for y: float in [-0.87, -0.29, 0.29, 0.87]:
		_box(k, C.darkened(0.16), Vector3(-1.047, y, 2.307), Vector3(0.085, 0.158, 1.01), 0.011)
		_box(k, D, Vector3(-1.132, y, 2.807), Vector3(0.15, 0.156, 0.248), 0.009)
		_cyl(k, M, Vector3(-1.135, y, 2.851), Y, 0.071, 0.22, 10)
	for z: float in [1.862, 2.682]:
		_cyl(k, M, Vector3(-1.012, 0, z), Y, 0.039, 2.19, 10)
		for y: float in [-0.813, 0.813]:
			_box(k, D, Vector3(-1.037, y, z), Vector3(0.115, 0.116, 0.144), 0.007)


static func _gc_container_offen(k: MeshKit) -> void:
	# Eckprofile fassen die gewellten Einzelbleche und die beiden Stirnrahmen.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_container_corner(k, sx, sy, -3.0, 3.0, C, false)
		k.push(Vector3.ZERO, Vector3(0, 0, -sx * 90.0))
		_corrugated(k, C, -1.205, 1.205, -2.925, 2.91, false, 1)
		k.pop()

	_container_front(k, C, -3.0)
	_container_floor(k, C, -2.926, 2.894, false)
	# Abgerissene Dachmitte zwischen den beiden verbleibenden Randstreifen.
	_corrugated(k, C, -1.207, -0.799, -2.925, 2.911, false, 0)
	_corrugated(k, C, 0.799, 1.207, -2.925, 2.911, false, 1)
	_corrugated(k, C, -0.814, 0.814, -2.926, -0.879, true, 2)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_corrugated(k, C, -0.814, 0.814, -2.916, -0.877, true, 5)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_box(k, R, Vector3(s * 0.829, 1.136, 0), Vector3(0.102, 0.099, 2.83), 0.007)
		for i: int in 5:
			var z := -0.72 + i * 0.357
			var x := s * (0.784 + 0.024 * sin(i * 2.5))
			_bar(k, M if i % 3 == 0 else R, Vector3(s * 0.866, 1.163, z), Vector3(x, 1.259, z + 0.096), 0.061, 0.063, 0.004)

	_lash_rails(k)
	_pallet(k)
	_container_doors(k)


static func _gc_container_halb(k: MeshKit) -> void:
	# Unterschiedlich lange Holme und vier unabhängige Abrisskanten.
	var ends := PackedFloat32Array([1.54, 1.8, 1.31, 1.67])
	var index := 0
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_container_corner(k, sx, sy, -1.8, ends[index], A, true)
			index += 1

	_container_front(k, A, -1.8)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		var finish := 1.8 if i == 0 else 1.72 - i * 0.037
		_corrugated(k, A if i != 2 else A.darkened(0.17), -1.208, 1.208, -1.731, finish, true, i)
		# Innere Winkel und Schraubschuhe sitzen noch an der vorderen Stirnwand.
		for x: float in [-0.95, 0.95]:
			_box(k, R, Vector3(x, 1.111, -1.564), Vector3(0.15, 0.133, 0.319), 0.012)
			_bolt(k, Vector3(x, 1.05, -1.5), -Y, 0.028)
		for x: float in [-0.61, 0.61]:
			_box(k, A.darkened(0.24), Vector3(x, 1.117, -0.317), Vector3(0.107, 0.119, 2.764), 0.008)
			_bar(k, R, Vector3(x, 1.109, 0.993), Vector3(x + 0.044, 1.048, 1.223), 0.095, 0.073)
			_bar(k, M, Vector3(x + 0.044, 1.048, 1.223), Vector3(x + 0.093, 1.008, 1.315), 0.072, 0.064)
		k.pop()

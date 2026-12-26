extends RefCounted

const H := Color("a3a39a")
const G := Color("8d8f89")
const S := Color("5d7480")
const E := Color("394852")
const D := Color("283338")
const U := Color("191e20")
const R := Color("7a5038")
const O := Color("ea7a26")
const M := Color("b9c3c4")
const B := Color("3f7fae")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const EIS := Color("a1c5c6")
const FROST := Color("c0d8d5")
const ERDE := Color("39332e")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return [
		"gp_segment",
		"gp_segment_bruch",
		"gp_kappe",
		"gp_beet",
		"gp_lampen",
		"gp_tank",
		"gx_kern",
		"gx_kaefig",
		"gx_schild",
		"gx_mast",
		"gx_verteiler",
		"gx_fluegel",
		"gx_fluegel_bruch"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"gp_segment": _gp_segment(k)
		"gp_segment_bruch": _gp_segment_bruch(k)
		"gp_kappe": _gp_kappe(k)
		"gp_beet": _gp_beet(k)
		"gp_lampen": _gp_lampen(k)
		"gp_tank": _gp_tank(k)
		"gx_kern": _gx_kern(k)
		"gx_kaefig": _gx_kaefig(k)
		"gx_schild": _gx_schild(k)
		"gx_mast": _gx_mast(k)
		"gx_verteiler": _gx_verteiler(k)
		"gx_fluegel": _gx_fluegel(k)
		"gx_fluegel_bruch": _gx_fluegel_bruch(k)
	return k.recenter()


static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.008) -> void:
	k.mat(c, 0.46, 0.62).box(size, bevel, p)


static func _cyl(k: MeshKit, c: Color, p: Vector3, axis: Vector3, radius: float, length: float, sides := 12, bevel := 0.005) -> void:
	k.mat(c, 0.65, 0.48).push_dir(p, axis).cyl(radius, length, sides, bevel).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, radius := 0.027) -> void:
	k.mat(M, 0.83, 0.38).bolt(p - axis.normalized() * radius * 0.29, axis, radius)


static func _beam(k: MeshKit, c: Color, a: Vector3, b: Vector3, w: float, d: float, bevel := 0.007) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	_box(k, c, Vector3.ZERO, Vector3(w, a.distance_to(b) + 0.016, d), bevel)
	k.pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, ro: float, ri: float, length: float, sides := 16) -> void:
	var h := length * 0.5
	k.mat(c, 0.64, 0.49).push_dir(p, axis)
	k.lathe(PackedVector2Array([
		Vector2(ro, -h), Vector2(ro, h),
		Vector2(ri, h), Vector2(ri, -h), Vector2(ro, -h)
	]), sides, 24.0)
	k.pop()


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward: Vector3) -> void:
	var normal := (b - a).cross(c - a).normalized()
	if normal.dot(outward) < 0.0:
		normal = -normal
	k.quad(k.vert(a, normal), k.vert(b, normal), k.vert(c, normal), k.vert(d, normal))


# Transportierter Querschnitt mit zwei Rohrhaeuten und geschlossenen Stirnringen.
static func _pipe(k: MeshKit, color: Color, path: PackedVector3Array, radius: float, wall: float, sides := 10, torn := false) -> void:
	var count := path.size()
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedVector3Array()
	var side := MeshKit.basis_y(path[1] - path[0]).x
	for j: int in count:
		var tangent := (path[mini(j + 1, count - 1)] - path[maxi(j - 1, 0)]).normalized()
		tangents.push_back(tangent)
		side = (side - tangent * side.dot(tangent)).normalized()
		var up := tangent.cross(side)
		for i: int in sides:
			var angle := TAU * i / sides
			var n := side * cos(angle) + up * sin(angle)
			var offset := 0.0
			if torn and j == count - 1:
				offset = radius * 0.19 * (sin(i * 4.7) - 1.0)
			outer.push_back(path[j] + n * radius + tangent * offset)
			inner.push_back(path[j] + n * (radius - wall) + tangent * offset)
			normals.push_back(n)
	for j: int in count - 1:
		for i: int in sides:
			var a := j * sides + i
			var b := j * sides + (i + 1) % sides
			var c := b + sides
			var d := a + sides
			k.mat(color, 0.55, 0.51)
			k.quad(k.vert(outer[a], normals[a]), k.vert(outer[b], normals[b]),
				k.vert(outer[c], normals[c]), k.vert(outer[d], normals[d]))
			k.mat(D, 0.57, 0.74)
			k.quad(k.vert(inner[a], -normals[a]), k.vert(inner[b], -normals[b]),
				k.vert(inner[c], -normals[c]), k.vert(inner[d], -normals[d]))
	for end: int in 2:
		var j := 0 if end == 0 else count - 1
		var n := tangents[j] * (-1.0 if end == 0 else 1.0)
		k.mat(M if torn and end == 1 else E, 0.78, 0.43)
		for i: int in sides:
			var a := j * sides + i
			var b := j * sides + (i + 1) % sides
			_face(k, outer[a], outer[b], inner[b], inner[a], n)


static func _wheel(k: MeshKit, p: Vector3, axis: Vector3, radius: float) -> void:
	k.push_dir(p, axis)
	k.mat(R, 0.58, 0.59).torus(radius, radius * 0.105, 20, 6)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, i * 60.0, 0))
		_box(k, G, Vector3.ZERO, Vector3(radius * 1.94, radius * 0.15, radius * 0.13), 0.004)
		k.pop()
	_cyl(k, E, Vector3.ZERO, Y, radius * 0.23, radius * 0.38, 12)
	_cyl(k, M, Y * radius * 0.22, Y, radius * 0.14, radius * 0.12, 6, 0.002)
	k.pop()


static func _oct(apothem: float) -> PackedVector2Array:
	return MeshKit.ngon(apothem / cos(PI / 8.0), 8, 22.5)


static func _oct_ring(k: MeshKit, z: float, depth: float) -> void:
	k.mat(S, 0.64, 0.57).push(Z * z).frame(_oct(3.2), _oct(2.94), depth).pop()
	k.mat(E, 0.65, 0.58).push(Z * z).frame(_oct(2.955), _oct(2.875), depth * 0.72).pop()
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 45.0))
		_box(k, H if i % 3 != 1 else G, Vector3(0, 3.17, z), Vector3(2.28, 0.06, depth * 0.72), 0.009)
		for s: float in [-1.0, 1.0]:
			_bolt(k, Vector3(s * 0.97, 3.195, z), Y, 0.018)
		k.pop()


# Die Scheiben liegen zwischen zwei Laengsprofilen in der lokalen XZ-Ebene.
static func _glass(k: MeshKit, z: float, length: float, variant: int) -> void:
	k.mat(EIS if variant % 2 == 0 else Color("92b5ba"), 0.13, 0.40, 0.055)
	k.box(Vector3(2.405, 0.05, length), 0.005, Vector3(0, 3.065, z))
	for s: float in [-1.0, 1.0]:
		_box(k, U, Vector3(s * 1.184, 3.075, z), Vector3(0.055, 0.072, length), 0.005)
		_box(k, E, Vector3(s * 1.155, 3.107, z), Vector3(0.052, 0.053, length - 0.025), 0.005)
	# Eis sitzt als unregelmaessige Kruste unmittelbar auf der Scheibe.
	for j: int in 3:
		var sign_x := -1.0 if (j + variant) % 2 == 0 else 1.0
		var zz := z + (j - 1) * length * 0.27
		k.push(Vector3(sign_x * 1.11, 3.107, zz), Vector3(90, 0, 0))
		var w := -sign_x * (0.17 + 0.045 * ((j + variant) % 3))
		k.mat(FROST, 0.06, 0.82)
		k.extrude(PackedVector2Array([
			Vector2(0, -0.29), Vector2(w * 0.49, -0.21),
			Vector2(w, -0.04), Vector2(w * 0.54, 0.013),
			Vector2(w * 0.74, 0.13), Vector2(w * 0.18, 0.27),
			Vector2(0, 0.30)
		]), 0.05, 0.002)
		k.pop()


static func _shards(k: MeshKit, z: float, direction: float, variant: int) -> void:
	for j: int in 3:
		var x := -0.79 + j * 0.78
		var h := direction * (0.21 + 0.075 * ((j * 3 + variant) % 4))
		k.push(Vector3(x, 3.065, z), Vector3(90, 0, 0))
		k.mat(EIS if j != 1 else FROST, 0.18, 0.39)
		k.extrude(PackedVector2Array([
			Vector2(-0.385, -direction * 0.026),
			Vector2(0.385, -direction * 0.026),
			Vector2(0.35, h * 0.37), Vector2(0.19, h * 0.21),
			Vector2(0.11, h), Vector2(-0.015, h * 0.46),
			Vector2(-0.15, h * 0.69), Vector2(-0.22, h * 0.23),
			Vector2(-0.37, h * 0.51)
		]), 0.05, 0.002)
		k.pop()


static func _gp_segment(k: MeshKit) -> void:
	# Drei Spanten tragen acht durchlaufende Eckprofile.
	for z: float in [-2.895, 0.0, 2.895]:
		_oct_ring(k, z, 0.21)
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 45.0))
		_box(k, S, Vector3(1.235, 3.012, 0), Vector3(0.19, 0.235, 5.94), 0.021)
		_box(k, E, Vector3(1.245, 2.91, 0), Vector3(0.235, 0.075, 5.83), 0.009)
		_box(k, G if i % 3 != 0 else R, Vector3(1.265, 3.133, 0), Vector3(0.145, 0.064, 5.78), 0.009)
		for z: float in [-2.64, -0.26, 0.26, 2.64]:
			_box(k, O if i == 2 or i == 6 else H, Vector3(1.235, 3.065, z), Vector3(0.235, 0.20, 0.13), 0.012)
		for j: int in 2:
			var z := -1.45 if j == 0 else 1.45
			var index := i * 2 + j
			if index in [0, 3, 4, 6, 9, 11, 12, 15]:
				_glass(k, z, 2.71, index)
			elif index in [1, 7, 10, 14]:
				_shards(k, -0.095 if j == 0 else 0.095, -1.0 if j == 0 else 1.0, index)
		k.pop()


static func _gp_segment_bruch(k: MeshKit) -> void:
	_oct_ring(k, -1.89, 0.22)
	var ends: Array[float] = [1.94, 0.42, 1.26, -0.12, 0.92, 1.49, 0.12, 1.73]
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 45.0))
		var end_z := ends[i]
		var bend_z := end_z - 0.63
		var a := Vector3(1.235, 3.01, -1.91)
		var b := Vector3(1.235, 3.01, bend_z)
		var c := Vector3(1.13 - 0.055 * (i % 3), 2.99 - 0.035 * (i % 2), end_z - 0.29)
		var d := Vector3(0.91 + 0.075 * (i % 4), 2.946, end_z)
		_beam(k, S, a, b, 0.19, 0.20, 0.016)
		_beam(k, E, b, c, 0.183, 0.193, 0.013)
		_beam(k, R, c, d, 0.165, 0.176, 0.009)
		_beam(k, M, d - (d - c).normalized() * 0.067, d, 0.17, 0.18, 0.004)
		_box(k, H, Vector3(1.23, 3.035, -1.61), Vector3(0.245, 0.25, 0.15), 0.014)
		_bolt(k, Vector3(1.23, 3.158, -1.61), Y, 0.026)
		if i == 0 or i == 4 or i == 7:
			_box(k, E, Vector3(0, 3.025, -1.135), Vector3(2.52, 0.14, 0.125), 0.012)
			_glass(k, -1.46, 0.66, i)
			_shards(k, -1.085, 1.0, i)
		else:
			_shards(k, -1.79, 1.0, i)
		if i % 2 == 0:
			_pipe(k, E, PackedVector3Array([
				Vector3(1.185, 2.935, -1.83),
				Vector3(1.185, 2.935, bend_z - 0.12),
				c - X * 0.10,
				d - Vector3(0.18, 0.052, 0.12)
			]), 0.046, 0.012, 8, true)
		k.pop()


# Geschlossene Schale aus korrespondierenden, frei geformten Querschnitten.
static func _shell(k: MeshKit, sections: Array[PackedVector3Array], colors: Array[Color]) -> void:
	var n := sections[0].size()
	for j: int in sections.size():
		var next := (j + 1) % sections.size()
		k.mat(colors[j], 0.55, 0.57)
		for i: int in n:
			var ii := (i + 1) % n
			var a := sections[j][i]
			var b := sections[j][ii]
			var c := sections[next][ii]
			var d := sections[next][i]
			var normal := (b - a).cross(d - a).normalized()
			k.quad(k.vert(a, normal), k.vert(b, normal), k.vert(c, normal), k.vert(d, normal))


static func _cap_section(r: float, z: float, octagonal: float) -> PackedVector3Array:
	var result := PackedVector3Array()
	for i: int in 32:
		var a := TAU * i / 32.0
		var local := fposmod(a + PI / 8.0, PI / 4.0) - PI / 8.0
		var radius := r * lerpf(1.0, 1.0 / cos(local), octagonal)
		result.push_back(Vector3(cos(a) * radius, sin(a) * radius, z))
	return result


static func _gp_kappe(k: MeshKit) -> void:
	# Von der Schleuse radial nach aussen, ueber den Rand und innen zurueck.
	var sections: Array[PackedVector3Array] = [
		_cap_section(0.68, -0.74, 0.0),
		_cap_section(1.16, -0.72, 0.0),
		_cap_section(1.90, -0.56, 0.25),
		_cap_section(2.54, -0.26, 0.53),
		_cap_section(2.99, 0.19, 0.83),
		_cap_section(3.15, 0.58, 1.0),
		_cap_section(3.15, 0.80, 1.0),
		_cap_section(3.00, 0.80, 1.0),
		_cap_section(3.00, 0.61, 1.0),
		_cap_section(2.86, 0.275, 0.83),
		_cap_section(2.45, -0.13, 0.53),
		_cap_section(1.85, -0.415, 0.25),
		_cap_section(1.14, -0.57, 0.0),
		_cap_section(0.68, -0.59, 0.0)
	]
	var colors: Array[Color] = [G, H, H, G, S, E, M, E, S, G, G, S, E, D]
	_shell(k, sections, colors)
	k.mat(S, 0.62, 0.54).push(Z * 0.695).frame(_oct(3.2), _oct(3.115), 0.21).pop()
	_ring(k, E, Z * -0.685, Z, 0.91, 0.665, 0.23, 32)
	_ring(k, O, Z * -0.77, Z, 0.875, 0.727, 0.055, 32)
	_ring(k, U, Z * -0.706, Z, 0.715, 0.659, 0.15, 32)
	for i: int in 16:
		var angle := TAU * i / 16.0
		_bolt(k, Vector3(cos(angle) * 0.806, sin(angle) * 0.806, -0.793), -Z, 0.022)
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 0, 45.0 * i))
		_beam(k, S, Vector3(0, 1.04, -0.695), Vector3(0, 1.89, -0.52), 0.085, 0.10)
		_beam(k, S, Vector3(0, 1.87, -0.525), Vector3(0, 2.53, -0.22), 0.095, 0.11)
		_beam(k, E, Vector3(0, 2.51, -0.23), Vector3(0, 2.985, 0.233), 0.105, 0.12)
		_beam(k, E, Vector3(0, 2.97, 0.215), Vector3(0, 3.14, 0.65), 0.12, 0.12)
		k.pop()
	_cyl(k, E, Vector3(1.48, 0, -0.60), Z, 0.19, 0.28, 16)
	_cyl(k, M, Vector3(1.48, 0, -0.706), Z, 0.073, 0.105)
	_wheel(k, Vector3(1.48, 0, -0.752), -Z, 0.265)
	_box(k, E, Vector3(-1.39, 0.03, -0.604), Vector3(0.28, 0.53, 0.20), 0.028)
	_cyl(k, M, Vector3(-1.39, -0.115, -0.713), Z, 0.086, 0.11)
	_beam(k, M, Vector3(-1.39, -0.115, -0.745), Vector3(-1.57, 0.245, -0.745), 0.06, 0.065)
	_cyl(k, U, Vector3(-1.57, 0.245, -0.745), X, 0.051, 0.22)


static func _plant(k: MeshKit, p: Vector3, variant: int, height: float) -> void:
	k.push(p, Vector3(0, variant * 71.0, 0))
	var stem := PackedVector3Array([
		Vector3(0, -0.07, 0),
		Vector3(0.018, height * 0.29, 0.012),
		Vector3(-0.055, height * 0.56, -0.028),
		Vector3(0.037, height * 0.82, 0.022),
		Vector3(0.086, height, -0.045)
	])
	k.mat(Color("79684a"), 0.02, 0.91)
	k.tube(stem, 0.04, 8, true, PackedFloat32Array([0.068, 0.057, 0.046, 0.035, 0.019]))
	for j: int in 3:
		var origin := stem[j + 1]
		k.push(origin, Vector3(0, j * 137.0 + variant * 11.0, 0))
		var length := 0.27 + 0.043 * ((variant + j) % 4)
		var tip := Vector3(length, 0.095 - 0.029 * j, 0)
		k.mat(Color("81704d"), 0.02, 0.92)
		k.tube(PackedVector3Array([Vector3.ZERO, Vector3(length * 0.48, 0.092, 0), tip]), 0.022, 7)
		k.push(Vector3(length * 0.39, 0.073, 0), Vector3(-18.0 + j * 17.0, 0, 10.0 - j * 15.0))
		k.mat(Color("716847") if j % 2 == 0 else Color("8b7953"), 0.03, 0.94)
		k.extrude(PackedVector2Array([
			Vector2(-0.025, 0), Vector2(0.07, 0.085),
			Vector2(0.165, 0.113), Vector2(0.226, 0.077),
			Vector2(0.196, 0.043), Vector2(0.29, 0.025),
			Vector2(0.37, -0.06), Vector2(0.315, -0.058),
			Vector2(0.245, -0.121), Vector2(0.115, -0.095),
			Vector2(0.044, -0.047)
		]), 0.052, 0.004)
		_beam(k, Color("a28b60"), Vector3(0, 0, 0.024), Vector3(0.28, -0.026, 0.024), 0.021, 0.022, 0.002)
		k.pop()
		k.pop()
	k.mat(Color("64523a"), 0.02, 0.9).push(stem[4]).ellipsoid(Vector3(0.058, 0.059, 0.047), 8, 5).pop()
	k.pop()


static func _gp_beet(k: MeshKit) -> void:
	_box(k, E, Vector3(0, -0.363, 0), Vector3(2.23, 0.115, 5.52), 0.023)
	for s: float in [-1.0, 1.0]:
		_box(k, G, Vector3(s * 1.067, -0.244, 0), Vector3(0.105, 0.34, 5.52), 0.018)
		_box(k, S, Vector3(s * 1.072, -0.085, 0), Vector3(0.156, 0.085, 5.60), 0.013)
		_box(k, H, Vector3(0, -0.24, s * 2.713), Vector3(2.17, 0.32, 0.11), 0.016)
		for z: float in [-2.39, -0.81, 0.81, 2.39]:
			_box(k, S, Vector3(s * 0.82, -0.504, z), Vector3(0.21, 0.24, 0.235), 0.018)
			_box(k, E, Vector3(s * 0.82, -0.614, z), Vector3(0.34, 0.072, 0.35), 0.01)
			_box(k, O if absf(z) > 2.0 else R, Vector3(s * 1.095, -0.238, z), Vector3(0.11, 0.31, 0.13), 0.009)
			_bolt(k, Vector3(s * 1.14, -0.233, z), X * s, 0.021)
	k.mat(ERDE, 0.01, 0.98).box(Vector3(2.055, 0.235, 5.355), 0.024, Vector3(0, -0.209, 0))
	for i: int in 22:
		var x := 0.73 * sin(2.41 * i)
		var z := -2.44 + i * 0.231
		k.mat(Color("51483b") if i % 3 != 0 else Color("625c50"), 0.03, 0.93)
		k.push(Vector3(x, -0.101, z)).ellipsoid(Vector3(0.14 + 0.032 * (i % 3), 0.052, 0.122), 7, 4).pop()
	_pipe(k, B, PackedVector3Array([Vector3(-0.91, -0.025, -2.71), Vector3(-0.91, -0.025, 2.71)]), 0.073, 0.018, 12)
	for i: int in 6:
		var z := -2.46 + i * 0.984
		_box(k, O if i % 3 == 0 else G, Vector3(-0.965, -0.04, z), Vector3(0.26, 0.184, 0.093), 0.01)
		_pipe(k, B, PackedVector3Array([
			Vector3(-0.91, -0.025, z + 0.115),
			Vector3(-0.69, -0.025, z + 0.115),
			Vector3(-0.635, -0.07, z + 0.115),
			Vector3(-0.635, -0.131, z + 0.115)
		]), 0.033, 0.009, 8)
	for i: int in 9:
		var x := -0.29 if i % 2 == 0 else 0.43
		var z := -2.13 + i * 0.528
		var h := 0.675 if i == 4 else 0.43 + 0.056 * (i % 4)
		_plant(k, Vector3(x, -0.084, z), i, h)


static func _gp_lampen(k: MeshKit) -> void:
	_box(k, E, Vector3(0, 0.115, 0), Vector3(0.315, 0.17, 5.6), 0.022)
	_box(k, G, Vector3(0, 0.20, 0), Vector3(0.405, 0.075, 5.56), 0.009)
	for z: float in [-2.54, -1.25, 0.0, 1.25, 2.54]:
		_box(k, O, Vector3(0, 0.273, z), Vector3(0.27, 0.154, 0.16), 0.012)
		_box(k, S, Vector3(0, 0.317, z), Vector3(0.56, 0.066, 0.24), 0.008)
		for s: float in [-1.0, 1.0]:
			_bolt(k, Vector3(s * 0.213, 0.289, z), -Y, 0.022)
	k.mat(GELB, 0.19, 0.63)
	k.tube(PackedVector3Array([
		Vector3(0.181, 0.131, -2.74), Vector3(0.217, 0.104, -2.35),
		Vector3(0.23, 0.092, -1.25), Vector3(0.228, 0.082, 0),
		Vector3(0.232, 0.103, 1.25), Vector3(0.218, 0.117, 2.35),
		Vector3(0.172, 0.136, 2.74)
	]), 0.037, 9)
	for i: int in 7:
		var z := (i - 3) * 0.78
		_box(k, S, Vector3(0, 0.016, z), Vector3(0.61, 0.134, 0.64), 0.025)
		_box(k, H if i != 4 else G, Vector3(0, -0.06, z), Vector3(0.77, 0.103, 0.68), 0.016)
		_box(k, O if i % 3 == 0 else E, Vector3(0.205, 0.113, z), Vector3(0.14, 0.125, 0.084), 0.009)
		for s: float in [-1.0, 1.0]:
			_box(k, E, Vector3(s * 0.365, -0.15, z), Vector3(0.07, 0.20, 0.67), 0.009)
			_box(k, D, Vector3(0, -0.163, z + s * 0.295), Vector3(0.70, 0.15, 0.075), 0.008)
		if i == 1 or i == 5:
			_box(k, D, Vector3(0, -0.122, z), Vector3(0.625, 0.065, 0.48), 0.008)
			for j: int in 3:
				var x := (j - 1) * 0.19
				_cyl(k, E, Vector3(x, -0.171, z - 0.207), Z, 0.065, 0.126, 10)
				_pipe(k, M, PackedVector3Array([
					Vector3(x, -0.173, z - 0.18),
					Vector3(x + 0.012, -0.208, z - 0.06),
					Vector3(x + 0.047, -0.263, z + 0.04 * j)
				]), 0.039, 0.012, 8, true)
			k.mat(GELB, 0.15, 0.61).tube(PackedVector3Array([
				Vector3(-0.25, -0.13, z + 0.18),
				Vector3(-0.218, -0.25, z + 0.13),
				Vector3(-0.12, -0.318, z + 0.085),
				Vector3(-0.03, -0.207, z + 0.12)
			]), 0.022, 8)
		else:
			for j: int in 3:
				var x := (j - 1) * 0.20
				_cyl(k, G, Vector3(x, -0.204, z), Z, 0.084, 0.55, 12)
				k.mat(Color("cfb2ac") if j != 1 else Color("a9c5cf"), 0.09, 0.36, 0.23)
				k.push_dir(Vector3(x, -0.269, z), Z).cyl(0.081, 0.485, 12, 0.008).pop()
			for s: float in [-1.0, 1.0]:
				_box(k, M, Vector3(0, -0.277, z + s * 0.234), Vector3(0.65, 0.068, 0.054), 0.006)


static func _gp_tank(k: MeshKit) -> void:
	# Geschlossener Druckbehaelter, Innenprofil um 80 mm zurueckgesetzt.
	k.mat(G, 0.53, 0.57).push(Vector3(0, 0.05, 0), Vector3(90, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, -2.30), Vector2(0.28, -2.27),
		Vector2(0.50, -2.17), Vector2(0.65, -2.00),
		Vector2(0.73, -1.78), Vector2(0.75, -1.58),
		Vector2(0.75, 1.58), Vector2(0.73, 1.78),
		Vector2(0.65, 2.00), Vector2(0.50, 2.17),
		Vector2(0.28, 2.27), Vector2(0, 2.30),
		Vector2(0, 2.22), Vector2(0.26, 2.19),
		Vector2(0.45, 2.10), Vector2(0.58, 1.96),
		Vector2(0.65, 1.76), Vector2(0.67, 1.57),
		Vector2(0.67, -1.57), Vector2(0.65, -1.76),
		Vector2(0.58, -1.96), Vector2(0.45, -2.10),
		Vector2(0.26, -2.19), Vector2(0, -2.22)
	]), 28)
	k.pop()
	for z: float in [-1.31, 1.31]:
		# Seitlich abgeflachte Knebel halten die Sattelgurte.
		for s: float in [-1.0, 1.0]:
			_box(k, S, Vector3(s * 0.535, -0.565, z), Vector3(0.245, 0.36, 0.285), 0.022)
			_box(k, E, Vector3(s * 0.534, -0.756, z), Vector3(0.38, 0.088, 0.43), 0.012)
			_box(k, O, Vector3(s * 0.718, -0.214, z), Vector3(0.164, 0.225, 0.244), 0.015)
			_bolt(k, Vector3(s * 0.787, -0.212, z), X * s, 0.033)
		_box(k, E, Vector3(0, -0.688, z), Vector3(1.21, 0.12, 0.28), 0.014)
		k.mat(S, 0.58, 0.54).push(Vector3(0, 0.023, z), Vector3(90, 0, 0))
		k.lathe(PackedVector2Array([
			Vector2(0.775, -0.074), Vector2(0.775, 0.074),
			Vector2(0.728, 0.074), Vector2(0.728, -0.074),
			Vector2(0.775, -0.074)
		]), 28)
		k.pop()
	for z: float in [-1.69, 1.69]:
		_ring(k, E, Vector3(0, 0.047, z), Z, 0.751, 0.717, 0.082, 28)
	_pipe(k, B, PackedVector3Array([
		Vector3(0.59, 0.05, 1.86),
		Vector3(0.688, 0.05, 1.93),
		Vector3(0.701, 0.05, 2.045),
		Vector3(0.701, 0.05, 2.245)
	]), 0.088, 0.022, 14)
	_ring(k, M, Vector3(0.701, 0.05, 2.201), Z, 0.098, 0.065, 0.062, 14)
	_box(k, H, Vector3(0, 0.032, -2.268), Vector3(0.31, 0.26, 0.058), 0.011)
	for s: float in [-1.0, 1.0]:
		_bolt(k, Vector3(s * 0.10, 0.032, -2.289), -Z, 0.015)


# Ein Zylindersektor mit radialen Stirnflaechen, fuer den offenen Reaktormantel.
static func _sector(k: MeshKit, color: Color, ro: float, ri: float, za: float, zb: float, start: float, sweep: float, sides: int) -> void:
	k.mat(color, 0.61, 0.57)
	for i: int in sides:
		var a := start + sweep * i / sides
		var b := start + sweep * (i + 1) / sides
		var u := Vector3(cos(a), sin(a), 0)
		var v := Vector3(cos(b), sin(b), 0)
		var a0 := u * ro + Z * za
		var a1 := v * ro + Z * za
		var b0 := u * ro + Z * zb
		var b1 := v * ro + Z * zb
		var c0 := u * ri + Z * za
		var c1 := v * ri + Z * za
		var d0 := u * ri + Z * zb
		var d1 := v * ri + Z * zb
		k.mat(color, 0.59, 0.55)
		k.quad(k.vert(a0, u), k.vert(a1, v), k.vert(b1, v), k.vert(b0, u))
		k.mat(E, 0.61, 0.67)
		k.quad(k.vert(c0, -u), k.vert(c1, -v), k.vert(d1, -v), k.vert(d0, -u))
		k.mat(R, 0.58, 0.67)
		_face(k, a0, a1, c1, c0, -Z)
		_face(k, b0, b1, d1, d0, Z)
		if i == 0:
			_face(k, a0, b0, d0, c0, Vector3(sin(a), -cos(a), 0))
		if i == sides - 1:
			_face(k, a1, b1, d1, c1, Vector3(-sin(b), cos(b), 0))


static func _gx_kern(k: MeshKit) -> void:
	# Die ausgesparte Mantelzone bleibt auch am Innenradius breit genug.
	var cut := asin(0.84 / 1.75)
	_sector(k, G, 2.0, 1.75, -1.055, 1.055, PI * 0.5 + cut, TAU - 2.0 * cut, 32)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, 0 if s > 0 else 180, 0))
		k.mat(H, 0.58, 0.57).push(Vector3.ZERO, Vector3(90, 0, 0))
		k.lathe(PackedVector2Array([
			Vector2(2.0, 1.045), Vector2(2.0, 1.56),
			Vector2(1.945, 1.79), Vector2(1.80, 2.015),
			Vector2(1.55, 2.215), Vector2(1.19, 2.37),
			Vector2(0.65, 2.465), Vector2(0, 2.50),
			Vector2(0, 2.25), Vector2(0.62, 2.215),
			Vector2(1.115, 2.13), Vector2(1.435, 1.99),
			Vector2(1.635, 1.83), Vector2(1.722, 1.67),
			Vector2(1.75, 1.53), Vector2(1.75, 1.045),
			Vector2(2.0, 1.045)
		]), 32, 35.0)
		k.pop()
		_ring(k, E, Z * 1.385, Z, 1.765, 1.61, 0.145, 28)
		_cyl(k, S, Z * 1.387, Z, 1.645, 0.145, 28, 0.016)
		_ring(k, R, Z * 1.121, Z, 1.997, 1.735, 0.157, 32)
		for j: int in 12:
			var a := TAU * j / 12.0
			_bolt(k, Vector3(1.46 * cos(a), 1.46 * sin(a), 1.319), -Z, 0.042)
		k.pop()
	for i: int in 7:
		var angle := TAU * (i - 1) / 6.0
		var p := Vector3.ZERO if i == 0 else Vector3(cos(angle), sin(angle), 0) * 0.835
		k.mat(Color("65b9b8"), 0.28, 0.39, 0.32)
		k.push_dir(p, Z)
		k.lathe(PackedVector2Array([
			Vector2(0.205, -1.336), Vector2(0.205, 1.336),
			Vector2(0.155, 1.336), Vector2(0.155, -1.336),
			Vector2(0.205, -1.336)
		]), 14)
		k.pop()
		for s: float in [-1.0, 1.0]:
			_ring(k, E, p + Z * s * 1.26, Z, 0.269, 0.19, 0.168, 14)
			_ring(k, M, p + Z * s * 1.167, Z, 0.225, 0.192, 0.055, 14)
			_ring(k, S, p + Z * s * 0.66, Z, 0.22, 0.195, 0.05, 12)
	for s: float in [-1.0, 1.0]:
		var radial := Vector3(s * sin(cut), cos(cut), 0)
		for i: int in 7:
			var z := -0.92 + i * 0.305
			var p := radial * 1.868 + Z * z + X * s * 0.018
			k.push(p, Vector3(0, 0, -s * rad_to_deg(cut)))
			_box(k, R if i % 3 != 0 else D, Vector3.ZERO, Vector3(0.084, 0.232, 0.308), 0.008)
			_box(k, M if i % 3 == 0 else Color("674130"), Vector3(-s * 0.027, 0.017, 0.02), Vector3(0.058, 0.135, 0.12 + 0.023 * (i % 3)), 0.006)
			k.pop()


static func _gx_kaefig(k: MeshKit) -> void:
	# Vier Gurte und zwei offene Rahmen. Nur die acht Schuhe greifen zum Kern.
	for z: float in [-2.535, 2.535]:
		k.mat(S, 0.67, 0.54).push(Z * z)
		k.frame(MeshKit.round_rect(5.58, 5.58, 0.31, 3), MeshKit.round_rect(4.79, 4.79, 0.19, 3), 0.33)
		k.pop()
		k.mat(E, 0.65, 0.56).push(Z * z)
		k.frame(MeshKit.round_rect(4.825, 4.825, 0.20, 3), MeshKit.round_rect(4.65, 4.65, 0.15, 3), 0.205)
		k.pop()
		for i: int in 4:
			k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
			_box(k, G, Vector3(0, 2.677, z), Vector3(3.87, 0.23, 0.255), 0.018)
			for x: float in [-1.68, -0.84, 0.0, 0.84, 1.68]:
				_bolt(k, Vector3(x, 2.565, z + signf(z) * 0.15), Z * signf(z), 0.035)
			k.pop()
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var corner := Vector3(sx * 2.54, sy * 2.54, 0)
			_box(k, E, corner, Vector3(0.41, 0.41, 5.23), 0.043)
			_box(k, S, corner + X * sx * 0.164, Vector3(0.16, 0.48, 4.89), 0.016)
			_box(k, G, corner + Y * sy * 0.164, Vector3(0.45, 0.16, 4.86), 0.016)
			var radial := Vector3(sx, sy, 0).normalized()
			for sz: float in [-1.0, 1.0]:
				var z := sz * 1.24
				var a := corner + Z * z
				var b := radial * 2.045 + Z * z
				_beam(k, S, a, b, 0.31, 0.34, 0.025)
				_beam(k, E, a + Z * sz * 0.54, b + radial * 0.20, 0.148, 0.17, 0.012)
				k.push_dir(radial * 2.045 + Z * z, radial)
				_box(k, O, Vector3.ZERO, Vector3(0.54, 0.19, 0.435), 0.024)
				_box(k, U, Vector3(0, -0.075, 0), Vector3(0.485, 0.04, 0.37), 0.007)
				k.pop()
				_box(k, H, a, Vector3(0.49, 0.49, 0.31), 0.025)
				_bolt(k, a + X * sx * 0.227, X * sx, 0.042)
		# Die beiden Scharnierkonsolen verbinden sich mit beiden seitlichen Gurten.
		_box(k, S, Vector3(sx * 2.52, 0, 0), Vector3(0.29, 5.05, 0.35), 0.025)
		for sy: float in [-1.0, 1.0]:
			_beam(k, E, Vector3(sx * 2.52, sy * 2.46, sy * 0.89),
				Vector3(sx * 2.53, sy * 0.38, 0), 0.17, 0.17)
		_box(k, O, Vector3(sx * 2.575, 0, 0), Vector3(0.45, 0.81, 0.78), 0.035)
		_cyl(k, E, Vector3(sx * 2.592, 0, 0), Z, 0.207, 1.18, 16)
		for sz: float in [-1.0, 1.0]:
			_cyl(k, M, Vector3(sx * 2.592, 0, sz * 0.56), Z, 0.192, 0.13, 12)
			_bolt(k, Vector3(sx * 2.592, 0, sz * 0.621), Z * sz, 0.064)


# Zwei konvexe Halbachtecke, jeweils sternfoermig um die eigene Bohrung.
static func _shield_half(k: MeshKit, color: Color, scale: float, hole: float, depth: float, z: float, side: float) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var center := Vector2(2.0, 0)
	var a := 3.2 * scale
	var b := a * tan(PI / 8.0)
	var corners: Array[Vector2] = [
		Vector2(a, -b), Vector2(a, b), Vector2(b, a),
		Vector2(-0.006, a), Vector2(-0.006, -a), Vector2(b, -a)
	]
	for j: int in corners.size():
		var p := corners[j]
		var q := corners[(j + 1) % corners.size()]
		var steps := 8 if j == 3 else 5
		for i: int in steps:
			var v := p.lerp(q, float(i) / steps)
			outer.push_back(v)
			inner.push_back(center + (v - center).normalized() * hole)
	k.mat(color, 0.55, 0.59)
	k.push(Vector3(0, 0, z), Vector3(0, 0, 0 if side > 0 else 180))
	k.frame(outer, inner, depth)
	k.pop()


static func _gx_schild(k: MeshKit) -> void:
	for side: float in [-1.0, 1.0]:
		_shield_half(k, E, 0.984, 0.55, 0.155, -0.3725, side)
		_shield_half(k, G, 1.0, 0.555, 0.61, 0.0, side)
		_shield_half(k, H, 0.984, 0.55, 0.155, 0.3725, side)
		_ring(k, S, X * side * 2.0, Z, 0.624, 0.516, 0.885, 32)
		for sz: float in [-1.0, 1.0]:
			_ring(k, O, Vector3(side * 2.0, 0, sz * 0.41), Z, 0.703, 0.595, 0.077, 32)
			for j: int in 10:
				var a := TAU * j / 10.0
				_bolt(k, Vector3(side * 2.0 + 0.753 * cos(a), 0.753 * sin(a), sz * 0.433), Z * sz, 0.031)
	k.mat(O, 0.46, 0.62).push(Z * 0.03).frame(_oct(3.2), _oct(3.105), 0.655).pop()
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 45.0))
		for j: int in 5:
			var x := (j - 2) * 0.46
			_box(k, D if j % 2 == 0 else R, Vector3(x, 3.172, 0.027), Vector3(0.23, 0.056, 0.54), 0.005)
		k.pop()
	for i: int in 9:
		var angle := 0.73 + i * 2.38
		var radius := 0.65 + 0.255 * (i % 7)
		var p := Vector3(cos(angle) * radius, sin(angle) * radius, 0.435)
		if absf(p.x) > 1.18 and absf(p.y) < 0.92:
			p.y += 1.18
		var size := 0.083 + 0.026 * (i % 4)
		_ring(k, R, p, Z, size * 1.35, size * 0.75, 0.03, 9)
		_cyl(k, D, p - Z * 0.003, Z, size * 0.82, 0.035, 9, 0.003)
		for j: int in 3:
			var d := Vector3(cos(angle + j * 2.09), sin(angle + j * 2.09), 0)
			_beam(k, Color("60473c"), p + d * size, p + d * size * (1.7 + 0.17 * j), 0.022, 0.025, 0.002)


static func _gx_mast(k: MeshKit) -> void:
	k.mat(S, 0.66, 0.53).push(Z * 3.395)
	k.extrude(MeshKit.round_rect(2.2, 2.2, 0.19, 3), 0.21, 0.017)
	k.pop()
	_ring(k, E, Z * 3.292, Z, 0.82, 0.58, 0.14, 24)
	for i: int in 12:
		var a := TAU * i / 12.0
		_bolt(k, Vector3(cos(a) * 0.932, sin(a) * 0.932, 3.301), -Z, 0.039)
	var end_z: Array[float] = [-3.43, -2.74, -3.12, -2.34]
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		var end := end_z[i]
		var root := Vector3(0.86, 0.86, 3.35)
		var knee := Vector3(0.86, 0.86, -1.93)
		var mid := Vector3(0.81 - 0.047 * i, 0.89, (end - 1.93) * 0.5)
		var tip := Vector3(0.53 + 0.07 * i, 0.72 - 0.08 * i, end)
		_beam(k, S, root, knee, 0.205, 0.205, 0.016)
		_beam(k, G, knee, mid, 0.192, 0.191, 0.012)
		_beam(k, R, mid, tip, 0.181, 0.18, 0.01)
		_beam(k, M, tip - (tip - mid).normalized() * 0.081, tip, 0.185, 0.178, 0.004)
		for j: int in 5:
			var z := 3.13 - j * 1.244
			_box(k, E, Vector3(0, 0.86, z), Vector3(1.82, 0.135, 0.14), 0.009)
			_box(k, H if j != 4 else R, Vector3(0.86, 0.86, z), Vector3(0.285, 0.285, 0.19), 0.014)
			_bolt(k, Vector3(0.86, 0.989, z), Y, 0.031)
			if j < 4:
				var sx := 1.0 if (i + j) % 2 == 0 else -1.0
				_beam(k, S if j != 3 else G, Vector3(sx * 0.846, 0.852, z - 0.015),
					Vector3(-sx * 0.846, 0.852, z - 1.229), 0.112, 0.112, 0.009)
		if i != 3:
			_beam(k, E, Vector3(-0.85, 0.85, -1.83), mid, 0.115, 0.105)
		k.pop()
	var colors: Array[Color] = [ROT, GELB, B, B]
	for i: int in 4:
		var x := (i - 1.5) * 0.32
		var radius := 0.069 if i == 1 else 0.102
		var end := -2.53 - 0.23 * i
		var path := PackedVector3Array([
			Vector3(x, 0.28, 3.34),
			Vector3(x, 0.28, 2.98),
			Vector3(x, 0.28, -1.85),
			Vector3(x + 0.029, 0.225, -2.125),
			Vector3(x + 0.083, 0.074 - i * 0.03, end + 0.18),
			Vector3(x + 0.115, -0.005 - i * 0.045, end)
		])
		if i == 1:
			k.mat(GELB, 0.18, 0.66).tube(path, radius, 10)
			_cyl(k, M, path[path.size() - 1], path[path.size() - 1] - path[path.size() - 2], 0.054, 0.058, 8)
		else:
			_pipe(k, colors[i], path, radius, 0.022, 12, true)
		for j: int in 5:
			var z := 3.13 - j * 1.244
			_ring(k, O if j == 0 or j == 4 else G, Vector3(x, 0.28, z), Z, radius + 0.034, radius - 0.009, 0.107, 12)
	for j: int in 5:
		var z := 3.13 - j * 1.244
		_box(k, E, Vector3(0, 0.153, z), Vector3(1.79, 0.102, 0.146), 0.009)
		for s: float in [-1.0, 1.0]:
			_box(k, S, Vector3(s * 0.855, 0.493, z), Vector3(0.111, 0.73, 0.14), 0.009)
			_bolt(k, Vector3(s * 0.735, 0.113, z), -Y, 0.028)


static func _gx_verteiler(k: MeshKit) -> void:
	k.mat(S, 0.62, 0.55).push(Z * -1.085)
	k.extrude(MeshKit.round_rect(3.0, 3.0, 0.22, 4), 0.23, 0.021)
	k.pop()
	k.mat(E, 0.65, 0.53).push(Z * -0.963)
	k.frame(MeshKit.round_rect(2.81, 2.81, 0.23, 3), MeshKit.round_rect(2.53, 2.53, 0.16, 3), 0.09)
	k.pop()
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_bolt(k, Vector3(s * 1.29, t * 1.29, -0.952), Z, 0.052)
		# Pumpenmotor, Spiralgehaeuse und Lagerbund.
		var x := s * 0.69
		_cyl(k, E, Vector3(x, -0.36, -0.82), Z, 0.485, 0.33, 20, 0.018)
		_cyl(k, G, Vector3(x, -0.36, -0.296), Z, 0.407, 0.78, 20, 0.025)
		for j: int in 10:
			var a := TAU * j / 10.0
			var d := Vector3(cos(a), sin(a), 0)
			k.push(Vector3(x, -0.36, -0.319) + d * 0.408, Vector3(0, 0, rad_to_deg(a)))
			_box(k, S, Vector3.ZERO, Vector3(0.076, 0.068, 0.571), 0.006)
			k.pop()
		_cyl(k, S, Vector3(x, -0.36, 0.145), Z, 0.483, 0.236, 20, 0.023)
		_cyl(k, E, Vector3(x, -0.36, 0.305), Z, 0.357, 0.14, 16)
		_cyl(k, M, Vector3(x, -0.36, 0.387), Z, 0.196, 0.074, 16)
		for j: int in 8:
			var a := TAU * j / 8.0
			_bolt(k, Vector3(x + cos(a) * 0.413, -0.36 + sin(a) * 0.413, 0.252), Z, 0.029)
		_pipe(k, B, PackedVector3Array([
			Vector3(x, -0.36, 0.38),
			Vector3(x, -0.36, 0.64),
			Vector3(x, -0.313, 0.79),
			Vector3(x, -0.17, 0.89),
			Vector3(x, 0.12, 0.91),
			Vector3(x, 0.56, 0.91),
			Vector3(x, 0.745, 0.85),
			Vector3(x, 0.865, 0.696),
			Vector3(x, 0.89, 0.33),
			Vector3(x, 0.89, -0.988)
		]), 0.215, 0.045, 16)
		_ring(k, M, Vector3(x, -0.36, 0.492), Z, 0.263, 0.194, 0.099, 16)
		_ring(k, E, Vector3(x, 0.89, -0.84), Z, 0.32, 0.19, 0.29, 16)
		_ring(k, O, Vector3(x, 0.89, -0.638), Z, 0.251, 0.202, 0.127, 16)
		_box(k, S, Vector3(x, 0.89, -0.28), Vector3(0.56, 0.535, 0.37), 0.056)
		_cyl(k, E, Vector3(x, 1.172, -0.28), Y, 0.147, 0.22, 14)
		_cyl(k, M, Vector3(x, 1.31, -0.28), Y, 0.063, 0.21)
		_wheel(k, Vector3(x, 1.416, -0.28), Y, 0.302)
		_pipe(k, B, PackedVector3Array([
			Vector3(x + s * 0.33, -0.36, 0.135),
			Vector3(s * 1.182, -0.36, 0.135),
			Vector3(s * 1.275, -0.454, 0.135),
			Vector3(s * 1.29, -0.704, 0.135),
			Vector3(s * 1.29, -1.075, 0.135),
			Vector3(s * 1.29, -1.193, 0.032),
			Vector3(s * 1.29, -1.214, -0.24),
			Vector3(s * 1.29, -1.214, -0.99)
		]), 0.158, 0.034, 12)
		_ring(k, E, Vector3(s * 1.29, -1.214, -0.873), Z, 0.199, 0.139, 0.222, 12)
	_pipe(k, B, PackedVector3Array([
		Vector3(-0.702, 0.32, 0.91), Vector3(0.702, 0.32, 0.91)
	]), 0.15, 0.035, 14)
	_box(k, O, Vector3(0, 0.32, 0.91), Vector3(0.275, 0.367, 0.385), 0.034)
	_cyl(k, M, Vector3(0, 0.32, 1.119), Z, 0.099, 0.162, 12)
	_wheel(k, Vector3(0, 0.32, 1.153), Z, 0.19)


# Rechteckiges Lamellenblech mit gezacktem, tatsaechlich offenem Durchschuss.
static func _fin_hole(k: MeshKit, width: float, height: float, variant: int) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var points: Array[Vector2] = [
		Vector2(width * 0.5, -height * 0.5),
		Vector2(width * 0.5, height * 0.5),
		Vector2(-width * 0.5, height * 0.5),
		Vector2(-width * 0.5, -height * 0.5)
	]
	for j: int in 4:
		for i: int in 5:
			var v := points[j].lerp(points[(j + 1) % 4], i / 5.0)
			var n := v.normalized()
			var radius := 0.103 + 0.035 * (0.5 + 0.5 * sin((j * 5 + i) * 4.17 + variant))
			outer.push_back(v)
			inner.push_back(n * radius)
	k.mat(D, 0.72, 0.64).frame(outer, inner, 0.05)
	for i: int in 5:
		var a := TAU * i / 5.0 + variant
		var radial := Vector3(cos(a), sin(a), 0)
		var p := radial * 0.154
		k.push(p, Vector3(0, 0, rad_to_deg(a)))
		_beam(k, R if i % 2 == 0 else M, Vector3(0.04, 0, 0), Vector3(-0.027, 0, 0.046 + 0.008 * (i % 3)), 0.047, 0.052, 0.003)
		k.pop()


static func _wing_root(k: MeshKit, half: float) -> void:
	var x := -half + 0.25
	_cyl(k, S, Vector3(x, 0, 0), Z, 0.194, 4.95, 16, 0.012)
	for i: int in 5:
		var z := (i - 2) * 1.075
		_ring(k, O if i == 2 else E, Vector3(x, 0, z), Z, 0.25, 0.179, 0.43, 16)
		_box(k, S, Vector3(x + 0.171, 0, z), Vector3(0.29, 0.29, 0.32), 0.018)
		_bolt(k, Vector3(x + 0.254, 0.137, z), Y, 0.031)
	for s: float in [-1.0, 1.0]:
		_cyl(k, M, Vector3(x, 0, s * 2.419), Z, 0.207, 0.162, 12, 0.009)
	_pipe(k, B, PackedVector3Array([
		Vector3(x + 0.273, 0, -2.39), Vector3(x + 0.273, 0, 2.39)
	]), 0.162, 0.032, 14)
	for z: float in [-2.331, 2.331]:
		_cyl(k, E, Vector3(x + 0.273, 0, z), Z, 0.178, 0.139, 14)


static func _fin(k: MeshKit, a: float, b: float, z: float, hole: bool, variant: int) -> void:
	var width := b - a
	var color := D if variant % 3 != 0 else Color("34434a")
	if hole:
		var hx := lerpf(a, b, 0.38 if variant % 2 == 0 else 0.62)
		var left := hx - 0.27
		var right := hx + 0.27
		_box(k, color, Vector3((a + left) * 0.5, 0, z), Vector3(left - a + 0.012, 0.05, 0.407), 0.004)
		_box(k, color, Vector3((right + b) * 0.5, 0, z), Vector3(b - right + 0.012, 0.05, 0.407), 0.004)
		k.push(Vector3(hx, 0, z), Vector3(90, 0, 0))
		_fin_hole(k, 0.54, 0.407, variant)
		k.pop()
	else:
		_box(k, color, Vector3((a + b) * 0.5, 0, z), Vector3(width, 0.05, 0.407), 0.004)
	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3((a + b) * 0.5, 0, z + s * 0.173), Vector3(width - 0.015, 0.068, 0.052), 0.005)


static func _gx_fluegel(k: MeshKit) -> void:
	_wing_root(k, 3.5)
	_pipe(k, B, PackedVector3Array([
		Vector3(3.285, 0, -2.401), Vector3(3.285, 0, 2.401)
	]), 0.162, 0.032, 14)
	_box(k, S, Vector3(3.438, 0, 0), Vector3(0.124, 0.23, 4.96), 0.014)
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(0.10, 0, s * 2.421), Vector3(6.78, 0.22, 0.158), 0.015)
		_box(k, H, Vector3(0.14, 0.091, s * 2.414), Vector3(6.52, 0.071, 0.128), 0.007)
		_cyl(k, E, Vector3(3.285, 0, s * 2.347), Z, 0.179, 0.15, 14)
		_box(k, O, Vector3(3.297, 0, s * 2.342), Vector3(0.33, 0.32, 0.29), 0.021)
		_bolt(k, Vector3(3.295, 0.152, s * 2.344), Y, 0.034)
	for i: int in 10:
		var z := (i - 4.5) * 0.49
		_pipe(k, B, PackedVector3Array([
			Vector3(-3.00, 0, z), Vector3(3.299, 0, z)
		]), 0.083, 0.019, 10)
		for x: float in [-2.81, 3.119]:
			_ring(k, M if i % 3 != 0 else E, Vector3(x, 0, z), X, 0.113, 0.074, 0.13, 10)
		if i < 9:
			_fin(k, -2.93, 3.242, z + 0.245, i == 2 or i == 7, i)
	for x: float in [-2.62, -1.27, 0.08, 1.43, 2.78]:
		_box(k, S, Vector3(x, -0.079, 0), Vector3(0.092, 0.113, 4.78), 0.008)
		for j: int in 5:
			var z := (j - 2) * 0.98
			_box(k, G if j != 2 else O, Vector3(x, 0.039, z), Vector3(0.114, 0.154, 0.63), 0.008)
			_bolt(k, Vector3(x, 0.109, z), Y, 0.018)


static func _gx_fluegel_bruch(k: MeshKit) -> void:
	_wing_root(k, 2.5)
	var ends: Array[float] = [2.41, 1.81, 1.29, 1.62, 0.48, 0.86, 1.14, 0.19, 1.74, 2.12]
	var bends: Array[float] = [0.11, -0.13, 0.14, -0.09, 0.12, -0.15, 0.13, -0.11, 0.14, -0.09]
	for s: float in [-1.0, 1.0]:
		var end := 2.38 if s < 0 else 1.96
		_box(k, S, Vector3((-2.25 + end - 0.48) * 0.5, 0, s * 2.421),
			Vector3(end - 0.48 + 2.25, 0.22, 0.158), 0.014)
		var a := Vector3(end - 0.50, 0, s * 2.417)
		var b := Vector3(end - 0.19, 0.044, s * 2.34)
		var c := Vector3(end, 0.092, s * 2.205)
		_beam(k, R, a, b, 0.14, 0.15, 0.009)
		_beam(k, M, b, c, 0.12, 0.137, 0.007)
	for i: int in 10:
		var z := (i - 4.5) * 0.49
		var end := ends[i]
		var bend := bends[i]
		var dz := -0.135 if i % 2 == 0 else 0.145
		if i == 0:
			dz = 0.12
		if i == 9:
			dz = -0.154
		var path := PackedVector3Array([
			Vector3(-2.00, 0, z),
			Vector3(end - 0.64, 0, z),
			Vector3(end - 0.38, bend * 0.28, z + dz * 0.14),
			Vector3(end - 0.17, bend * 0.82, z + dz * 0.53),
			Vector3(end, bend, z + dz)
		])
		_pipe(k, B, path, 0.083, 0.019, 10, true)
		_ring(k, E if i % 2 == 0 else M, Vector3(-1.815, 0, z), X, 0.114, 0.074, 0.132, 10)
		if i < 9:
			var edge := minf(ends[i], ends[i + 1]) - 0.587
			_fin(k, -1.935, edge, z + 0.245, i == 1 or i == 6, i)
			k.push(Vector3(edge - 0.015, 0, z + 0.245), Vector3(90, 0, 0))
			k.mat(R if i % 3 == 0 else E, 0.66, 0.66)
			k.extrude(PackedVector2Array([
				Vector2(-0.024, -0.20), Vector2(0.22, -0.19),
				Vector2(0.125, -0.11), Vector2(0.31, -0.048),
				Vector2(0.073, 0.024), Vector2(0.155, 0.101),
				Vector2(0.096, 0.136), Vector2(0.28, 0.191),
				Vector2(-0.024, 0.20)
			]), 0.052, 0.003)
			k.pop()
	for x: float in [-1.675, -0.53]:
		_box(k, S, Vector3(x, -0.079, 0), Vector3(0.092, 0.113, 4.78), 0.008)
		for j: int in 5:
			var z := (j - 2) * 0.98
			_box(k, O if j == 1 else G, Vector3(x, 0.039, z), Vector3(0.114, 0.154, 0.63), 0.008)
			_bolt(k, Vector3(x, 0.109, z), Y, 0.018)
	# Ein stehengebliebener Querholm endet im ausgefransten Feld.
	_box(k, S, Vector3(0.62, -0.079, -1.692), Vector3(0.093, 0.113, 1.41), 0.008)
	_beam(k, R, Vector3(0.62, -0.079, -1.015), Vector3(0.775, -0.13, -0.824), 0.09, 0.10)

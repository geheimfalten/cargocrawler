extends RefCounted

const H := Color("a3a39a")
const G := Color("8d8f89")
const S := Color("5d7480")
const E := Color("394b55")
const D := Color("293338")
const K := Color("171c1e")
const R := Color("7a5038")
const OX := Color("553b30")
const M := Color("a4afb1")
const B := Color("c9cdc6")
const O := Color("ea7a26")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const BLAU := Color("3f7fae")
const GLAS := Color("465d61")
const RUSS := Color("262726")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"gb_bug",
		"gb_rumpf",
		"gb_deck",
		"gb_pult",
		"gb_schott",
		"gb_hals",
		"gb_mast",
		"gk_schild",
		"gk_ring",
		"gk_kegel",
		"gk_boden",
		"gk_sitze",
		"gk_kragen",
		"gk_duese"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"gb_bug": _gb_bug(k)
		"gb_rumpf": _gb_rumpf(k)
		"gb_deck": _gb_deck(k)
		"gb_pult": _gb_pult(k)
		"gb_schott": _gb_schott(k)
		"gb_hals": _gb_hals(k)
		"gb_mast": _gb_mast(k)
		"gk_schild": _gk_schild(k)
		"gk_ring": _gk_ring(k)
		"gk_kegel": _gk_kegel(k)
		"gk_boden": _gk_boden(k)
		"gk_sitze": _gk_sitze(k)
		"gk_kragen": _gk_kragen(k)
		"gk_duese": _gk_duese(k)
	return k.recenter()


static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.008) -> void:
	k.mat(c, 0.47, 0.64).box(size, bevel, p)


static func _cyl(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, length: float, sides := 12, bevel := 0.004) -> void:
	k.mat(c, 0.68, 0.48).push_dir(p, axis).cyl(r, length, sides, bevel).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, r := 0.026) -> void:
	k.mat(M, 0.86, 0.38).bolt(p - axis.normalized() * r * 0.29, axis, r)


static func _bar(k: MeshKit, c: Color, a: Vector3, b: Vector3, w: float, d: float, bevel := 0.006) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	_box(k, c, Vector3.ZERO, Vector3(w, a.distance_to(b) + 0.012, d), bevel)
	k.pop()


static func _pipe(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, sides := 10) -> void:
	k.mat(c, 0.48, 0.56).tube(PackedVector3Array([a, b]), r, sides)


static func _hose(k: MeshKit, c: Color, path: PackedVector3Array, r: float, sub := 3) -> void:
	k.mat(c, 0.29, 0.67).tube(MeshKit.smooth_points(path, sub), r, 8)


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, ro: float, ri: float, depth: float, sides := 32) -> void:
	var h := depth * 0.5
	var b := minf(0.012, minf(depth * 0.18, (ro - ri) * 0.22))
	k.mat(c, 0.67, 0.51).push_dir(p, axis)
	k.lathe(PackedVector2Array([
		Vector2(ro - b, -h), Vector2(ro, -h + b),
		Vector2(ro, h - b), Vector2(ro - b, h),
		Vector2(ri, h), Vector2(ri, -h),
		Vector2(ro - b, -h)
	]), sides, 28.0)
	k.pop()


static func _frame(k: MeshKit, c: Color, p: Vector3, w: float, h: float, border: float, depth: float, radius := 0.045) -> void:
	k.mat(c, 0.56, 0.57).push(p)
	k.frame(
		MeshKit.round_rect(w + border * 2.0, h + border * 2.0, radius + border, 3),
		MeshKit.round_rect(w, h, radius, 3),
		depth
	)
	k.pop()


static func _oct(hx: float, hy: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(hx, hy - cut), Vector2(hx - cut, hy),
		Vector2(-hx + cut, hy), Vector2(-hx, hy - cut),
		Vector2(-hx, -hy + cut), Vector2(-hx + cut, -hy),
		Vector2(hx - cut, -hy), Vector2(hx, -hy + cut)
	])


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.000000000001:
		n = hint
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge), k.vert(d, n, edge))


# Geschlossener Körper zwischen zwei gleich geordneten Vierecken.
static func _block(k: MeshKit, outer: PackedVector3Array, inner: PackedVector3Array, paint: Color, lining: Color, rim: Color) -> void:
	var center := Vector3.ZERO
	for i: int in 4:
		center += (outer[i] + inner[i]) * 0.125
	k.mat(paint, 0.44, 0.69)
	_face(k, outer[0], outer[1], outer[2], outer[3], outer[0] - inner[0])
	k.mat(lining, 0.51, 0.62)
	_face(k, inner[0], inner[1], inner[2], inner[3], inner[0] - outer[0])
	k.mat(rim, 0.65, 0.54)
	for i: int in 4:
		var j := (i + 1) % 4
		var hint := (outer[i] + outer[j] + inner[i] + inner[j]) * 0.25 - center
		_face(k, outer[i], outer[j], inner[j], inner[i], hint, 0.56)


static func _rad(a: float, r: float, z: float) -> Vector3:
	return Vector3(cos(a) * r, sin(a) * r, z)


# Offenes Rohr mit sichtbarer Innenwand und blanker Schnittkante.
static func _stump(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float) -> void:
	var length := a.distance_to(b)
	var wall := minf(0.032, r * 0.28)
	k.push_dir(a, b - a)
	k.mat(c, 0.55, 0.55).lathe(PackedVector2Array([
		Vector2(r, 0), Vector2(r, length - 0.035),
		Vector2(r - wall, length - 0.035),
		Vector2(r - wall, 0), Vector2(r, 0)
	]), 12)
	_ring(k, M, Y * (length - 0.02), Y, r + 0.006, r - wall, 0.04, 12)
	_ring(k, E, Y * 0.085, Y, r + 0.032, r - 0.012, 0.09, 12)
	k.pop()


# Kanzel. Die geneigte Front trägt sechs separate Fensterrahmen.
# Seitenwangen und Dach schließen an das offene Rumpfrohr an.
static func _gb_bug(k: MeshKit) -> void:
	var slope := 0.29
	var angle := rad_to_deg(atan(slope))
	var scale_y := sqrt(1.0 + slope * slope)
	var front := -0.73
	var low := front - 2.3 * slope
	var high := front + 2.3 * slope

	for s: float in [-1.0, 1.0]:
		var y := 2.2 * s
		var z0 := front + slope * y - 0.04
		_box(k, G if s < 0.0 else H, Vector3(0, y, (z0 + 1.5) * 0.5), Vector3(7.5, 0.2, 1.5 - z0), 0.016)
		for x: float in [-3.23, -1.3, 1.3, 3.23]:
			_box(k, S, Vector3(x, s * 2.045, (z0 + 1.46) * 0.5), Vector3(0.115, 0.13, 1.46 - z0), 0.009)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(3.9 * s, 0, 0), Vector3(0, -90, 0))
		k.mat(G if s < 0.0 else H, 0.46, 0.68).extrude(PackedVector2Array([
			Vector2(low + 0.04, -2.04), Vector2(1.5, -2.04),
			Vector2(1.5, 2.04), Vector2(high - 0.09, 2.04)
		]), 0.2, 0.014)
		k.pop()
		for sy: float in [-1.0, 1.0]:
			var a := Vector3(3.68 * s, 2.3 * sy, 0)
			var b := Vector3(4.0 * s, 1.98 * sy, 0)
			var za := front + slope * a.y
			var zb := front + slope * b.y
			var oa := Vector3(a.x, a.y, za)
			var ob := Vector3(b.x, b.y, zb)
			var inset := Vector3(-s * 0.142, -sy * 0.142, 0)
			_block(k, PackedVector3Array([
				oa, ob, Vector3(b.x, b.y, 1.5), Vector3(a.x, a.y, 1.5)
			]), PackedVector3Array([
				oa + inset, ob + inset, Vector3(b.x, b.y, 1.5) + inset, Vector3(a.x, a.y, 1.5) + inset
			]), S, E, M)

	k.push(Vector3(0, 0, front), Vector3(angle, 0, 0))
	var pitch := 1.245
	var window_y := 0.27
	var window_h := 2.14
	var bottom := -2.3 * scale_y + 0.035
	var top := 2.3 * scale_y - 0.035
	var sill := window_y - window_h * 0.5
	var brow := window_y + window_h * 0.5
	_box(k, G, Vector3(0, (bottom + sill) * 0.5, 0), Vector3(7.64, sill - bottom + 0.012, 0.2), 0.018)
	_box(k, H, Vector3(0, (top + brow) * 0.5, 0), Vector3(7.64, top - brow + 0.012, 0.2), 0.018)
	for i: int in 7:
		var x := (i - 3) * pitch
		_box(k, S, Vector3(x, window_y, 0), Vector3(0.175, window_h + 0.048, 0.225), 0.018)
		_box(k, E, Vector3(x, window_y, -0.122), Vector3(0.092, window_h + 0.14, 0.052), 0.007)
		for y: float in [-0.65, 1.19]:
			_bolt(k, Vector3(x, y, -0.148), F, 0.029)

	for i: int in 6:
		var x := (i - 2.5) * pitch
		_frame(k, E, Vector3(x, window_y, -0.026), 1.025, 1.96, 0.09, 0.238, 0.045)
		_frame(k, K, Vector3(x, window_y, 0.008), 1.014, 1.95, 0.032, 0.108, 0.04)
		if i == 1 or i == 4:
			for j: int in 3:
				var sy := -1.0 if j != 1 else 1.0
				var xx := x - 0.38 + j * 0.32
				k.push(Vector3(xx, window_y + sy * 0.985, 0))
				k.mat(Color("718889"), 0.24, 0.43).extrude(PackedVector2Array([
					Vector2(-0.09, 0.026 * sy), Vector2(0.09, 0.026 * sy),
					Vector2(0.035, -0.115 * sy)
				]), 0.05, 0.003)
				k.pop()
			continue
		k.push(Vector3(x, window_y, 0.004))
		k.mat(GLAS if i % 2 == 0 else Color("50666a"), 0.31, 0.46)
		k.extrude(MeshKit.round_rect(1.066, 2.005, 0.079, 4), 0.05, 0.005)
		var impact := Vector3(-0.22 + 0.105 * i, 0.3 - 0.16 * (i % 3), -0.023)
		for j: int in 5:
			var a := j * TAU / 5.0 + i * 0.55
			var end := Vector3(clampf(impact.x + cos(a) * 0.56, -0.49, 0.49), clampf(impact.y + sin(a) * 0.77, -0.94, 0.94), -0.023)
			var mid := impact.lerp(end, 0.53) + Vector3(0.031 * sin(a * 3.0), 0.042 * cos(a * 2.0), 0)
			k.mat(Color("a0b0aa"), 0.22, 0.5).tube(PackedVector3Array([impact, mid, end]), 0.006, 5)
			if j % 2 == 0:
				_pipe(k, D, mid, mid.lerp(end, 0.4) + Vector3(0.062, -0.037, 0), 0.004, 5)
		k.pop()

	for y: float in [-0.87, 1.42]:
		_box(k, S, Vector3(0, y, -0.119), Vector3(7.62, 0.109, 0.065), 0.009)
	for i: int in 6:
		var x := (i - 2.5) * pitch
		_box(k, H if i % 3 != 1 else G, Vector3(x, -1.56, -0.117), Vector3(1.17, 0.94, 0.057), 0.018)
		_box(k, E, Vector3(x, -1.28, -0.15), Vector3(0.81, 0.064, 0.021), 0.006)
		for j: int in 3:
			_box(k, R if i == 3 else M, Vector3(x - 0.3 + j * 0.3, -1.91, -0.15), Vector3(0.17, 0.048, 0.023), 0.004)
	k.pop()

	# Hinterer Anschlusskranz mit abgeschrägten Ecken.
	k.mat(S, 0.6, 0.53).push(Vector3(0, 0, 1.43))
	k.frame(_oct(3.985, 2.285, 0.31), _oct(3.68, 1.98, 0.17), 0.14)
	k.pop()


# Rechteckige Lochplatte in der lokalen XY-Ebene.
static func _panel_hole(k: MeshKit, c: Color, x0: float, x1: float, y0: float, y1: float, cx: float, cy: float, w: float, h: float, depth: float) -> void:
	var l := cx - w * 0.5
	var r := cx + w * 0.5
	var b := cy - h * 0.5
	var t := cy + h * 0.5
	_box(k, c, Vector3((x0 + l) * 0.5, (y0 + y1) * 0.5, 0), Vector3(l - x0, y1 - y0, depth), 0.006)
	_box(k, c, Vector3((x1 + r) * 0.5, (y0 + y1) * 0.5, 0), Vector3(x1 - r, y1 - y0, depth), 0.006)
	_box(k, c, Vector3(cx, (y0 + b) * 0.5, 0), Vector3(w + 0.012, b - y0, depth - 0.002), 0.006)
	_box(k, c, Vector3(cx, (y1 + t) * 0.5, 0), Vector3(w + 0.012, y1 - t, depth - 0.002), 0.006)


# Die Seitenwand ist um 10 cm zurückgesetzt. So bleiben die nach außen
# geschälten Bruchzungen innerhalb des gemeinsamen Hüllmaßes.
static func _rumpf_riss(k: MeshKit) -> void:
	k.push(Vector3(-3.8, 0, 0), Vector3(0, -90, 0))
	var lower := PackedVector2Array([
		Vector2(-2.5, -2.02), Vector2(2.5, -2.02),
		Vector2(2.5, -0.56), Vector2(1.43, -0.53),
		Vector2(1.06, -0.93), Vector2(0.69, -0.79),
		Vector2(0.32, -1.12), Vector2(-0.03, -0.87),
		Vector2(-0.41, -1.04), Vector2(-0.88, -0.82),
		Vector2(-1.32, -0.61), Vector2(-2.5, -0.57)
	])
	var upper := PackedVector2Array([
		Vector2(-2.5, 0.63), Vector2(-1.42, 0.56),
		Vector2(-1.04, 0.84), Vector2(-0.65, 1.2),
		Vector2(-0.35, 0.92), Vector2(0.08, 1.13),
		Vector2(0.47, 0.81), Vector2(0.87, 1.06),
		Vector2(1.22, 0.69), Vector2(2.5, 0.58),
		Vector2(2.5, 2.02), Vector2(-2.5, 2.02)
	])
	k.mat(G, 0.41, 0.7).extrude(lower, 0.2, 0.012)
	k.mat(H, 0.43, 0.66).extrude(upper, 0.2, 0.012)
	k.mat(G, 0.46, 0.66).extrude(PackedVector2Array([
		Vector2(-2.5, -0.65), Vector2(-1.29, -0.71),
		Vector2(-0.92, -0.49), Vector2(-1.2, -0.16),
		Vector2(-0.87, 0.11), Vector2(-1.11, 0.39),
		Vector2(-1.01, 0.91), Vector2(-2.5, 0.71)
	]), 0.195, 0.009)
	k.mat(G, 0.46, 0.66).extrude(PackedVector2Array([
		Vector2(1.04, -0.96), Vector2(2.5, -0.64),
		Vector2(2.5, 0.68), Vector2(1.19, 0.77),
		Vector2(0.93, 0.48), Vector2(1.19, 0.19),
		Vector2(0.88, -0.21), Vector2(1.13, -0.46)
	]), 0.196, 0.009)
	for i: int in 7:
		var s := -1.0 if i % 2 == 0 else 1.0
		var x := -0.76 + 0.245 * i
		var root := Vector3(x, s * (1.18 + 0.055 * sin(i * 3.0)), 0.065)
		var tip := Vector3(x + 0.13 * cos(i * 2.0), s * (0.765 + 0.06 * (i % 3)), 0.193)
		var v := Vector3(0.105, 0, 0)
		var off := Vector3(0, 0, -0.057)
		var outer := PackedVector3Array([root - v, root + v, tip + v * 0.24, tip - v * 0.35])
		_block(k, outer, PackedVector3Array([outer[0] + off, outer[1] + off, outer[2] + off, outer[3] + off]), R if i % 3 != 0 else S, OX, M)
	k.pop()


static func _gb_rumpf(k: MeshKit) -> void:
	k.push(Vector3(0, 2.2, 0), Vector3(90, 0, 0))
	_panel_hole(k, H, -3.72, 3.72, -2.5, 2.5, -1.5, 0.5, 1.25, 1.25, 0.2)
	_frame(k, O, Vector3(-1.5, 0.5, 0.034), 1.22, 1.22, 0.125, 0.132, 0.018)
	_frame(k, E, Vector3(-1.5, 0.5, 0.118), 1.24, 1.24, 0.17, 0.095, 0.025)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_bolt(k, Vector3(-1.5 + sx * 0.696, 0.5 + sy * 0.696, 0.165), Z, 0.027)
	k.pop()

	_box(k, G, Vector3(0, -2.2, 0), Vector3(7.44, 0.2, 5.0), 0.012)
	_box(k, H, Vector3(3.9, 0, 0), Vector3(0.2, 4.05, 5.0), 0.012)
	_rumpf_riss(k)

	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector3(sx * 3.84, sy * 2.14, 0)
			k.push(p, Vector3(0, 0, -45.0 * sx * sy))
			_box(k, S, Vector3.ZERO, Vector3(0.452, 0.2, 5.0), 0.012)
			k.pop()

	for z: float in [-2.405, -1.56, 1.55, 2.405]:
		k.mat(S, 0.57, 0.58).push(Vector3(0, 0, z))
		k.frame(_oct(3.82, 2.12, 0.23), _oct(3.61, 1.91, 0.01), 0.17)
		k.pop()
		for s: float in [-1.0, 1.0]:
			_box(k, E, Vector3(s * 3.72, 0, z), Vector3(0.11, 3.78, 0.205), 0.009)
			for sy: float in [-1.0, 1.0]:
				_bolt(k, Vector3(s * 3.714, sy * 1.72, z + 0.101), Z, 0.033)

	# Längstrassen an der geschlossenen Steuerbordwand.
	for i: int in 3:
		var y := 1.22 + 0.15 * i
		var c := BLAU if i == 0 else (GELB if i == 1 else ROT)
		_pipe(k, c, Vector3(3.684, y, -2.46), Vector3(3.684, y, 2.46), 0.043, 10)
		for z: float in [-2.34, -1.17, 0.0, 1.17, 2.34]:
			_ring(k, E, Vector3(3.684, y, z), Z, 0.065, 0.039, 0.075, 10)
	for z: float in [-2.34, -1.17, 0.0, 1.17, 2.34]:
		_box(k, S, Vector3(3.755, 1.37, z), Vector3(0.101, 0.55, 0.09), 0.009)
		_box(k, O if absf(z) < 0.01 else G, Vector3(3.638, 1.37, z), Vector3(0.055, 0.5, 0.072), 0.007)

	for x: float in [-3.15, -2.65, 0.0, 2.62, 3.15]:
		_box(k, E, Vector3(x, -2.035, 0), Vector3(0.105, 0.145, 4.95), 0.007)


# Dünne, geschlossene Riffeln mit flachen Stirnkanten.
static func _riffel(k: MeshKit, x: float, z: float, sign_x: float) -> void:
	var along := Vector3(0.085, 0, 0.047 * sign_x)
	var across := Vector3(-0.016 * sign_x, 0, 0.029)
	var p := Vector3(x, 0.125, z)
	var outer := PackedVector3Array([
		p - along - across, p + along - across, p + along + across, p - along + across
	])
	var down := Y * 0.026
	_block(k, outer, PackedVector3Array([
		outer[0] - down, outer[1] - down, outer[2] - down, outer[3] - down
	]), M, E, G)


static func _gb_deck(k: MeshKit) -> void:
	k.push(Vector3(0, 0.053, 0), Vector3(90, 0, 0))
	_panel_hole(k, G, -3.7, 3.7, -2.5, 2.5, 0, 0, 1.07, 1.07, 0.106)
	_frame(k, E, Vector3(0, 0, 0.046), 1.025, 1.025, 0.135, 0.112, 0.018)
	_frame(k, O, Vector3(0, 0, -0.037), 1.025, 1.025, 0.065, 0.068, 0.018)
	k.pop()

	for x: float in [-3.59, -2.35, -1.19, -0.61, 0.61, 1.19, 2.35, 3.59]:
		_box(k, S, Vector3(x, -0.055, 0), Vector3(0.082, 0.13, 4.985), 0.006)
		_box(k, E, Vector3(x, -0.105, 0), Vector3(0.16, 0.04, 4.97), 0.005)
	for z: float in [-2.4, -1.3, -0.61, 0.61, 1.3, 2.4]:
		_box(k, S, Vector3(0, -0.044, z), Vector3(7.35, 0.104, 0.096), 0.006)

	for j: int in 20:
		var z := -2.342 + j * 0.246
		for i: int in 24:
			var x := -3.48 + i * 0.3 + (0.06 if j % 2 == 1 else 0.0)
			if absf(x) < 0.76 and absf(z) < 0.74:
				continue
			_riffel(k, x, z, 1.0 if (i + j) % 2 == 0 else -1.0)

	for sx: float in [-1.0, 1.0]:
		for z: float in [-2.27, -1.15, 0.0, 1.15, 2.27]:
			_bolt(k, Vector3(sx * 3.58, 0.105, z), Y, 0.021)


# Einzelnes Bediensegment, im Grundriss entlang eines Bogens angeordnet.
static func _konsole(k: MeshKit, index: int) -> void:
	_box(k, E, Vector3(0, 0.14, 0), Vector3(0.775, 0.48, 0.62), 0.044)
	_box(k, G if index != 3 else H, Vector3(0, 0.375, 0.024), Vector3(0.786, 0.115, 0.72), 0.023)
	k.push(Vector3(0, 0.483, -0.123), Vector3(-24, 0, 0))
	_box(k, S, Vector3.ZERO, Vector3(0.717, 0.294, 0.19), 0.026)
	_box(k, K, Vector3(0, 0.008, 0.098), Vector3(0.635, 0.238, 0.055), 0.015)
	_box(k, Color("203437") if index != 2 else Color("17282c"), Vector3(0, 0.019, 0.127), Vector3(0.568, 0.177, 0.018), 0.007)
	for i: int in 3:
		_box(k, Color("718981") if i == 1 else E, Vector3(-0.23 + i * 0.062, -0.086, 0.132), Vector3(0.04, 0.015, 0.013), 0.002)
	k.pop()
	for i: int in 4:
		var x := -0.261 + 0.104 * i
		_box(k, K, Vector3(x, 0.438, 0.238), Vector3(0.076, 0.037, 0.112), 0.005)
		k.push(Vector3(x, 0.461, 0.238), Vector3(12.0 if (index + i) % 2 == 0 else -12.0, 0, 0))
		_box(k, M if i != 3 else R, Vector3.ZERO, Vector3(0.053, 0.042, 0.075), 0.005)
		k.pop()
	_cyl(k, E, Vector3(0.236, 0.452, 0.234), Y, 0.066, 0.068, 12)
	_cyl(k, M, Vector3(0.236, 0.488, 0.234), Y, 0.048, 0.035, 12)


static func _gb_pult(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * 1.42, -0.634, 0.033), Vector3(0.66, 0.132, 0.93), 0.024)
		_box(k, G, Vector3(s * 1.42, -0.322, 0.004), Vector3(0.45, 0.58, 0.63), 0.043)
		_box(k, E, Vector3(s * 1.42, -0.313, 0.319), Vector3(0.344, 0.415, 0.055), 0.015)
		for j: int in 5:
			_box(k, S, Vector3(s * 1.42, -0.445 + j * 0.063, 0.35), Vector3(0.28, 0.032, 0.032), 0.005)
		for x: float in [-0.24, 0.24]:
			_bolt(k, Vector3(s * 1.42 + x, -0.57, 0.394), Y, 0.026)

	_box(k, E, Vector3(0, -0.107, -0.018), Vector3(3.63, 0.19, 0.495), 0.026)
	for i: int in 5:
		var u := float(i - 2)
		k.push(Vector3(u * 0.775, 0, -0.238 + 0.094 * u * u), Vector3(0, -u * 10.0, 0))
		_konsole(k, i)
		k.pop()

	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 0.63, 0.424, 0.132)
		_box(k, K, p, Vector3(0.127, 0.077, 0.258), 0.014)
		var tip := p + Vector3(s * 0.023, 0.225, 0.104 * s)
		_pipe(k, M, p, tip, 0.023, 10)
		_cyl(k, K, tip, X, 0.049, 0.152, 12)
		_cyl(k, O, tip + X * s * 0.068, X, 0.043, 0.025, 10)

	# Offener Wartungskasten mit angeschlagener Klappe.
	_box(k, D, Vector3(0, -0.335, -0.211), Vector3(1.1, 0.49, 0.075), 0.013)
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * 0.52, -0.333, -0.016), Vector3(0.078, 0.487, 0.45), 0.009)
	_box(k, S, Vector3(0, -0.553, -0.012), Vector3(1.1, 0.072, 0.451), 0.01)
	_frame(k, G, Vector3(0, -0.334, 0.199), 0.937, 0.332, 0.068, 0.062, 0.033)
	for i: int in 4:
		var x := -0.37 + i * 0.235
		_box(k, E, Vector3(x, -0.284, -0.136), Vector3(0.107, 0.23, 0.111), 0.013)
		_hose(k, GELB, PackedVector3Array([
			Vector3(x, -0.219, -0.091), Vector3(x + 0.054, -0.245, 0.06),
			Vector3(x + 0.037, -0.43, 0.111), Vector3(x - 0.062, -0.476, -0.02),
			Vector3(x - 0.045, -0.393, -0.158)
		]), 0.018)
	_cyl(k, M, Vector3(0, -0.535, 0.237), X, 0.042, 1.012, 12)
	k.push(Vector3(0, -0.535, 0.237), Vector3(69, 0, 0))
	_box(k, H, Vector3(0, 0.177, 0), Vector3(1.035, 0.364, 0.061), 0.017)
	_box(k, E, Vector3(0, 0.293, -0.036), Vector3(0.32, 0.055, 0.033), 0.009)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * 1.939, 0.223, 0.134), Vector3(0.122, 0.371, 0.627), 0.018)


# Die geschlossene Querwand ist in drei Plattenzonen geteilt.
# Unterhalb der Tür bleibt ein eigener Durchstieg zum Kriechraum.
static func _gb_schott(k: MeshKit) -> void:
	k.mat(G, 0.46, 0.67).extrude(PackedVector2Array([
		Vector2(-4, -1.98), Vector2(-3.68, -2.3),
		Vector2(-0.617, -2.3), Vector2(-0.617, 2.3),
		Vector2(-3.68, 2.3), Vector2(-4, 1.98)
	]), 0.31, 0.012)
	k.mat(H, 0.46, 0.67).extrude(PackedVector2Array([
		Vector2(0.617, -2.3), Vector2(2.13, -2.3),
		Vector2(2.13, -1.21), Vector2(3.07, -1.21),
		Vector2(3.07, -2.3), Vector2(3.68, -2.3),
		Vector2(4, -1.98), Vector2(4, 1.98),
		Vector2(3.68, 2.3), Vector2(0.617, 2.3)
	]), 0.31, 0.012)
	_box(k, G, Vector3(2.6, -2.099, 0), Vector3(0.958, 0.402, 0.306), 0.009)
	for s: float in [-1.0, 1.0]:
		_box(k, H, Vector3(0, s * 1.558, 0), Vector3(1.25, 1.484, 0.308), 0.009)
	_frame(k, S, Vector3.ZERO, 1.215, 1.615, 0.157, 0.41, 0.012)
	_frame(k, E, Vector3(0, 0, 0.195), 1.212, 1.612, 0.076, 0.094, 0.01)
	_frame(k, O, Vector3(2.6, -1.55, 0.159), 0.914, 0.664, 0.092, 0.105, 0.01)
	_frame(k, S, Vector3(2.6, -1.55, -0.158), 0.92, 0.67, 0.105, 0.105, 0.012)

	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3(0.785, s * 0.983, 0.186), Vector3(3.38, 0.104, 0.124), 0.012)
		_box(k, M, Vector3(0.787, s * 0.984, 0.243), Vector3(3.25, 0.045, 0.014), 0.003)
		for i: int in 5:
			_bolt(k, Vector3(-0.81 + i * 0.795, s * 0.983, -0.159), F, 0.024)

	# Der Türflügel liegt auf der Führung rechts neben dem freien Durchgang.
	_box(k, S, Vector3(1.317, 0, 0.191), Vector3(1.326, 1.832, 0.109), 0.025)
	_box(k, G, Vector3(1.344, 0, 0.232), Vector3(1.12, 1.61, 0.035), 0.012)
	_box(k, O, Vector3(0.706, 0, 0.233), Vector3(0.073, 1.72, 0.033), 0.007)
	for y: float in [-0.58, 0.58]:
		_box(k, E, Vector3(1.36, y, 0.239), Vector3(0.89, 0.072, 0.022), 0.005)

	for x: float in [-3.59, -2.25, -0.95, 2.22, 3.57]:
		var low := -1.02 if x > 2.0 and x < 3.0 else -1.97
		_box(k, S, Vector3(x, (low + 1.97) * 0.5, -0.192), Vector3(0.126, 1.97 - low, 0.116), 0.009)
		for y: float in [1.32, 1.82]:
			_bolt(k, Vector3(x, y, -0.246), F, 0.025)

	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3(s * 2.24, 1.71, 0.166), Vector3(2.8, 0.12, 0.07), 0.008)
	for i: int in 7:
		_box(k, D, Vector3(-2.52, -0.52 + i * 0.137, 0.174), Vector3(1.14, 0.075, 0.06), 0.008)
		_box(k, S, Vector3(-2.52, -0.506 + i * 0.137, 0.206), Vector3(1.08, 0.033, 0.038), 0.005)


# Die vier Gangwände enden in unterschiedlich langen, geknickten Zungen.
static func _hals_wand(k: MeshKit, width: float, height: float, seed: int) -> void:
	_box(k, G if seed % 2 == 0 else H, Vector3(0, height - 0.1, -0.58), Vector3(width, 0.2, 2.84), 0.013)
	var n := 9
	var step := width / n
	for i: int in n:
		var x := -width * 0.5 + (i + 0.5) * step
		var length := 0.43 + 0.6 * (0.5 + 0.5 * sin(i * 3.73 + seed * 1.87))
		if i == 3 and seed == 0:
			length = 1.18
		var z1 := 0.82 + length
		var bend := 0.08 + 0.12 * (0.5 + 0.5 * cos(i * 2.63 + seed))
		var a := Vector3(x - step * 0.5, height, 0.815)
		var b := Vector3(x + step * 0.5, height, 0.815)
		var c := Vector3(x + step * 0.31, height - bend, z1 - 0.14)
		var d := Vector3(x - step * 0.46, height - bend * 0.71, z1)
		var off := Y * 0.145
		_block(k, PackedVector3Array([a, b, c, d]), PackedVector3Array([a - off, b - off, c - off, d - off]), R if (i + seed) % 4 == 1 else G, E, M)
		if i % 3 == 0:
			_bar(k, R, Vector3(x, height - 0.18, 0.65), Vector3(x - 0.018, height - bend - 0.146, z1 - 0.16), 0.066, 0.065, 0.004)


static func _gb_hals(k: MeshKit) -> void:
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		_hals_wand(k, 3.4 if i % 2 == 0 else 2.86, 1.6 if i % 2 == 0 else 1.7, i)
		k.pop()
	for z: float in [-1.89, -0.85, 0.24, 0.77]:
		k.mat(S, 0.58, 0.57).push(Vector3(0, 0, z))
		k.frame(_oct(1.62, 1.52, 0.16), _oct(1.235, 1.135, 0.02), 0.17)
		k.pop()
		for s: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				_bolt(k, Vector3(s * 1.41, sy * 1.28, z + 0.085), Z, 0.031)

	for i: int in 3:
		var x := -0.86 + i * 0.78
		var c := ROT if i == 0 else (GELB if i == 1 else BLAU)
		var a := Vector3(x, 1.29, -1.94)
		var b := Vector3(x, 1.29, 0.87)
		_pipe(k, c, a, b, 0.085, 12)
		for z: float in [-1.8, -0.65, 0.48, 0.79]:
			_box(k, E, Vector3(x, 1.38, z), Vector3(0.23, 0.145, 0.099), 0.008)
			_ring(k, M, Vector3(x, 1.29, z), Z, 0.111, 0.078, 0.072, 12)
		_stump(k, c, Vector3(x, 1.29, 0.82), Vector3(x + 0.14 * (i - 1), 1.26 - 0.02 * i, 1.91 - 0.15 * i), 0.085)

	for s: float in [-1.0, 1.0]:
		_box(k, E, Vector3(s * 1.395, -0.82, -0.53), Vector3(0.225, 0.114, 2.92), 0.009)
		_pipe(k, M, Vector3(s * 1.32, -0.733, -1.95), Vector3(s * 1.32, -0.733, 0.9), 0.036, 10)


# Gittermast mit eingefasster Parabolschale und geknicktem Ausleger.
static func _gb_mast(k: MeshKit) -> void:
	_box(k, S, Vector3(0, -1.71, 0), Vector3(1.56, 0.18, 1.48), 0.036)
	_box(k, G, Vector3(0, -1.576, 0), Vector3(1.085, 0.156, 1.03), 0.023)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bolt(k, Vector3(sx * 0.635, -1.62, sz * 0.59), Y, 0.058)
			_bar(k, S, Vector3(sx * 0.43, -1.55, sz * 0.4), Vector3(sx * 0.13, 1.16, sz * 0.13), 0.088, 0.088, 0.008)
			for j: int in 3:
				var y0 := -1.48 + j * 0.83
				var y1 := y0 + 0.84
				var r0 := 0.425 - j * 0.092
				var r1 := r0 - 0.093
				_bar(k, E, Vector3(sx * r0, y0, sz * r0 * 0.92), Vector3(-sx * r1, y1, sz * r1 * 0.92), 0.047, 0.045, 0.004)

	_cyl(k, E, Vector3(0, 0.035, 0), Y, 0.094, 3.27, 16)
	_cyl(k, M, Vector3(0, 1.537, 0), Y, 0.045, 0.526, 12)
	for y: float in [-1.39, -0.67, 0.18, 0.996]:
		_cyl(k, G, Vector3(0, y, 0), Y, 0.209, 0.11, 12)
	_pipe(k, S, Vector3(-1.2, -0.44, 0), Vector3(1.2, -0.44, 0), 0.056, 12)
	_pipe(k, M, Vector3(0, 0.17, -1.2), Vector3(0, 0.17, 0.43), 0.048, 12)
	_pipe(k, R, Vector3(0, 0.17, 0.418), Vector3(0.31, -0.09, 1.168), 0.048, 12)
	for s: float in [-1.0, 1.0]:
		_cyl(k, E, Vector3(s * 1.12, -0.44, 0), X, 0.083, 0.135, 12)
		_pipe(k, M, Vector3(s * 1.11, -0.45, 0), Vector3(s * 1.11, 0.026, 0), 0.022, 8)

	_bar(k, S, Vector3(0, 0.53, 0), Vector3(0, 0.83, -0.39), 0.18, 0.15)
	_cyl(k, E, Vector3(0, 0.83, -0.37), X, 0.173, 0.45, 16)
	k.push_dir(Vector3(0, 0.83, -0.42), Vector3(0, 0.33, -0.944))
	k.mat(H, 0.53, 0.59).lathe(PackedVector2Array([
		Vector2(0.065, -0.073), Vector2(0.24, -0.052),
		Vector2(0.43, -0.005), Vector2(0.63, 0.071),
		Vector2(0.82, 0.178), Vector2(0.846, 0.235),
		Vector2(0.795, 0.239), Vector2(0.61, 0.131),
		Vector2(0.41, 0.055), Vector2(0.212, 0.012),
		Vector2(0.065, -0.004), Vector2(0.065, -0.073)
	]), 32, 29.0)
	k.mat(S, 0.66, 0.45).push(Y * 0.211).torus(0.823, 0.032, 32, 7).pop()
	_cyl(k, E, Vector3.ZERO, Y, 0.145, 0.2, 16)
	for i: int in 6:
		var a := TAU * i / 6.0
		var v := Vector3(cos(a), 0, sin(a))
		_bar(k, S, v * 0.105 - Y * 0.06, v * 0.811 + Y * 0.185, 0.048, 0.051)
		if i % 2 == 0:
			_pipe(k, M, v * 0.705 + Y * 0.181, Y * 0.61, 0.017, 8)
	_cyl(k, K, Y * 0.589, Y, 0.076, 0.157, 12)
	_cyl(k, O, Y * 0.637, Y, 0.084, 0.053, 12)
	k.pop()


# Hitzeschild. Ein geschlossenes, ringförmig parametrisiertes Netz
# läuft von der ausgebrannten Lochkante bis zum äußeren Schalenrand.
static func _schild_z(p: Vector2) -> float:
	return -0.84 + 1.36 * p.length_squared() / 20.25


static func _schild_p(p: Vector2, offset: float) -> Vector3:
	return Vector3(p.x, p.y, _schild_z(p) + offset)


static func _schild_schale(k: MeshKit) -> void:
	var n := 80
	var rows := 12
	var hole := Vector2(2.4, 0.6)
	var front := PackedVector3Array()
	var rear := PackedVector3Array()
	for i: int in n:
		var a := TAU * i / n
		var dir := Vector2.from_angle(a)
		var proj := hole.dot(dir)
		var far := -proj + sqrt(proj * proj + 20.25 - hole.length_squared())
		var near := 0.786 + 0.048 * (0.5 + 0.5 * sin(i * 4.312)) + 0.034 * (0.5 + 0.5 * cos(i * 1.721))
		for j: int in rows + 1:
			var t := float(j) / rows
			var p := hole + dir * lerpf(near, far, t)
			front.push_back(_schild_p(p, 0))
			rear.push_back(_schild_p(p, 0.2))
	for i: int in n:
		var ni := (i + 1) % n
		for j: int in rows:
			var a := i * (rows + 1) + j
			var b := ni * (rows + 1) + j
			var c := b + 1
			var d := a + 1
			k.mat(OX if j == 0 else RUSS, 0.28, 0.88)
			_face(k, front[a], front[b], front[c], front[d], F)
			k.mat(R if j == 0 else G, 0.47, 0.7)
			_face(k, rear[a], rear[b], rear[c], rear[d], Z)
		var ia := i * (rows + 1)
		var ib := ni * (rows + 1)
		k.mat(M if i % 5 == 0 else OX, 0.58, 0.73)
		_face(k, front[ia], rear[ia], rear[ib], front[ib], Vector3(hole.x, hole.y, front[ia].z) - front[ia], 0.83)
		ia += rows
		ib += rows
		k.mat(E, 0.61, 0.58)
		_face(k, front[ia], front[ib], rear[ib], rear[ia], Vector3(front[ia].x, front[ia].y, 0), 0.7)


static func _schild_kachel(k: MeshKit, a: float, b: float, r0: float, r1: float, seed: int) -> void:
	var corners := PackedVector2Array([
		Vector2.from_angle(a) * r0, Vector2.from_angle(b) * r0,
		Vector2.from_angle(b) * r1, Vector2.from_angle(a) * r1
	])
	var hole := Vector2(2.4, 0.6)
	var center := Vector2.from_angle((a + b) * 0.5) * ((r0 + r1) * 0.5)
	var reach := 0.0
	for p: Vector2 in corners:
		reach = maxf(reach, center.distance_to(p))
	if center.distance_to(hole) < 0.89 + reach:
		return
	if seed % 23 == 4 or seed % 37 == 12 or (r1 > 3.9 and seed % 11 == 3):
		return
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	for p: Vector2 in corners:
		outer.push_back(_schild_p(p, -0.06))
		inner.push_back(_schild_p(p, 0.021))
	var c := Color("373735")
	match seed % 7:
		0: c = Color("494740")
		1: c = Color("242625")
		2: c = Color("403832")
		3: c = Color("303232")
		4: c = Color("514a40")
		5: c = Color("292b2b")
	_block(k, outer, inner, c, RUSS, OX if seed % 5 == 0 else K)


static func _gb_rib_schild(k: MeshKit, a: float, r0: float, r1: float, width: float) -> void:
	var side := Vector2(-sin(a), cos(a)) * width * 0.5
	var dir := Vector2.from_angle(a)
	var p := PackedVector2Array([dir * r0 - side, dir * r1 - side, dir * r1 + side, dir * r0 + side])
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	for q: Vector2 in p:
		outer.push_back(_schild_p(q, 0.345))
		inner.push_back(_schild_p(q, 0.178))
	_block(k, outer, inner, S, E, E)


static func _gk_schild(k: MeshKit) -> void:
	_schild_schale(k)
	_cyl(k, RUSS, Vector3(0, 0, -0.857), Z, 0.34, 0.086, 24, 0.009)
	for j: int in 9:
		var r0 := 0.342 + j * 0.46
		var r1 := r0 + 0.444
		var count := 8 + j * 6
		var step := TAU / count
		var shift := 0.48 * (j % 2)
		for i: int in count:
			var a := (i + shift) * step
			var gap := 0.008 / r0
			_schild_kachel(k, a + gap, a + step - gap, r0, r1, j * 113 + i * 17 + 3)

	# Auflageradius 3,35 m. Die Innenkante liegt jenseits des Brandlochs.
	var zbase := _schild_z(Vector2(3.37, 0)) + 0.166
	_ring(k, S, Vector3(0, 0, (0.9 + zbase) * 0.5), Z, 3.48, 3.34, 0.9 - zbase, 64)
	_ring(k, M, Vector3(0, 0, 0.85), Z, 3.496, 3.321, 0.1, 64)
	_ring(k, E, Vector3(0, 0, -0.538), Z, 0.62, 0.44, 0.19, 32)
	for i: int in 20:
		var a := TAU * i / 20.0
		var near_hole := absf(wrapf(a - 0.245, -PI, PI)) < 0.46
		for j: int in 5:
			var r0 := 0.54 + j * 0.574
			var r1 := r0 + 0.59
			if near_hole and r1 > 1.55:
				continue
			_gb_rib_schild(k, a, r0, r1, 0.089)
		_gb_rib_schild(k, a, 3.42, 4.42, 0.105)
		if i % 2 == 0:
			var pos := _rad(a, 3.409, 0.846)
			_bolt(k, pos, Z, 0.034)


# Zwei tragende Reifen, wechselweise schräge Fachwerkstäbe und
# innen offene Felder. Die Druckkugeln sitzen in paarigen Sätteln.
static func _gk_ring(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_ring(k, S, Z * s * 0.488, Z, 3.5, 2.68, 0.224, 48)
		_ring(k, E, Z * s * 0.391, Z, 3.408, 2.62, 0.102, 48)
		_ring(k, M, Z * s * 0.543, Z, 3.43, 3.315, 0.105, 48)

	for i: int in 12:
		var a := TAU * i / 12.0
		var sign_a := 1.0 if i % 2 == 0 else -1.0
		var a0 := a - sign_a * 0.14
		var a1 := a + sign_a * 0.14
		var p0 := _rad(a0, 3.09, -0.446)
		var p1 := _rad(a1, 3.09, 0.446)
		_bar(k, G if i % 4 != 1 else R, p0, p1, 0.198, 0.205, 0.014)
		_bar(k, S, p0 + _rad(a, 0.105, 0), p1 + _rad(a, 0.105, 0), 0.075, 0.238, 0.008)
		for s: float in [-1.0, 1.0]:
			var aa := a0 if s < 0.0 else a1
			k.push(_rad(aa, 3.09, s * 0.376), Vector3(0, 0, rad_to_deg(aa)))
			_box(k, E, Vector3.ZERO, Vector3(0.457, 0.328, 0.115), 0.014)
			k.pop()
			_bolt(k, _rad(aa, 3.037, s * 0.598), Z * s, 0.034)

	for i: int in 6:
		var a := (i + 0.5) * TAU / 6.0
		k.push(_rad(a, 3.067, 0), Vector3(0, 0, rad_to_deg(a)))
		_box(k, E, Vector3(0, 0, -0.35), Vector3(0.387, 0.43, 0.155), 0.016)
		_cyl(k, M, Vector3(0, 0, -0.261), Z, 0.112, 0.159, 12)
		k.mat(H if i % 2 == 0 else G, 0.51, 0.61).sphere(0.302, 14, 9)
		k.mat(S, 0.67, 0.48).push_dir(Vector3.ZERO, Z).torus(0.298, 0.026, 16, 6).pop()
		_cyl(k, E, Vector3(0, 0, 0.293), Z, 0.077, 0.091, 10)
		_box(k, O if i == 2 else S, Vector3(0, 0, 0.354), Vector3(0.228, 0.19, 0.101), 0.009)
		k.pop()

	for j: int in 2:
		var r := 2.763 + j * 0.134
		var c := ROT if j == 0 else BLAU
		k.mat(c, 0.46, 0.55).push_dir(Vector3(0, 0, -0.32), Z).torus(r, 0.036, 48, 7).pop()
		for i: int in 16:
			var a := TAU * i / 16.0
			k.push(_rad(a, r, -0.352), Vector3(0, 0, rad_to_deg(a)))
			_box(k, E, Vector3.ZERO, Vector3(0.105, 0.074, 0.121), 0.006)
			k.pop()


# Der Kegel besteht aus ebenen, geschlossenen Trapezblechen.
# Lokales X ist die Umfangsrichtung, Y die Kapselachse.
# Die Scherung hält beide Stirnflächen exakt in ihren Z-Ebenen.
static func _kegel_r(z: float) -> float:
	return 2.5 - z * (1.6 / 4.6)


static func _kegel_basis(a: float, half_angle: float) -> Basis:
	var radial := Vector3(cos(a), sin(a), 0)
	var tangent := Vector3(-sin(a), cos(a), 0)
	return Basis(tangent, Z - radial * (1.6 / 4.6) * cos(half_angle), radial)


static func _kegel_panel(k: MeshKit, poly: PackedVector2Array, c: Color, depth := 0.15) -> void:
	k.mat(c, 0.47, 0.66).extrude(poly, depth, 0.004, 17.0)


static func _kegel_trapez(k: MeshKit, lo: float, hi: float, half_angle: float, c: Color) -> void:
	var w0 := _kegel_r(lo) * sin(half_angle)
	var w1 := _kegel_r(hi) * sin(half_angle)
	_kegel_panel(k, PackedVector2Array([
		Vector2(-w0, lo), Vector2(w0, lo),
		Vector2(w1, hi), Vector2(-w1, hi)
	]), c)


# Trapezförmiger Fensterrahmen mit echter runder Bohrung.
static func _kegel_fenster(k: MeshKit, half_angle: float, zc: float, c: Color) -> void:
	var lo := zc - 0.49
	var hi := zc + 0.49
	_kegel_trapez(k, -2.3, lo, half_angle, c)
	_kegel_trapez(k, hi, 2.3, half_angle, c)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var radius := 0.277
	var slope := (1.6 / 4.6) * sin(half_angle)
	var center_w := _kegel_r(zc) * sin(half_angle)
	for i: int in 32:
		var a := TAU * i / 32.0
		var v := Vector2.from_angle(a)
		var t := 100.0
		if absf(v.y) > 0.00001:
			t = minf(t, 0.49 / absf(v.y))
		var divisor := absf(v.x) + slope * v.y
		if divisor > 0.00001:
			t = minf(t, center_w / divisor)
		outer.push_back(Vector2(0, zc) + v * t)
		inner.push_back(Vector2(0, zc) + v * radius)
	k.mat(c, 0.49, 0.64).frame(outer, inner, 0.15)
	_ring(k, S, Vector3(0, zc, 0.062), Z, 0.338, 0.252, 0.122, 24)
	_ring(k, K, Vector3(0, zc, 0.095), Z, 0.264, 0.231, 0.067, 24)
	_cyl(k, GLAS, Vector3(0, zc, 0.077), Z, 0.244, 0.055, 24)
	for i: int in 6:
		var a := TAU * i / 6.0
		_bolt(k, Vector3(cos(a) * 0.296, zc + sin(a) * 0.296, 0.122), Z, 0.014)


static func _kegel_luke(k: MeshKit, half_angle: float, side: float) -> void:
	var lo := -0.68
	var hi := 0.68
	_kegel_trapez(k, -2.3, lo, half_angle, G)
	_kegel_trapez(k, hi, 2.3, half_angle, H)
	var w0 := _kegel_r(lo) * sin(half_angle)
	var w1 := _kegel_r(hi) * sin(half_angle)
	var edge0 := w0 - 0.637 / cos(half_angle)
	var edge1 := w1 - 0.637 / cos(half_angle)
	_kegel_panel(k, PackedVector2Array([
		Vector2(side * edge0, lo), Vector2(-side * w0, lo),
		Vector2(-side * w1, hi), Vector2(side * edge1, hi)
	]), G)
	var p0 := Vector3(side * edge0, lo, 0.091)
	var p1 := Vector3(side * edge1, hi, 0.091)
	_bar(k, O, p0 - X * side * 0.052, p1 - X * side * 0.052, 0.102, 0.105)
	for z: float in [lo, hi]:
		var w := _kegel_r(z) * sin(half_angle)
		var start := w - 0.649 / cos(half_angle)
		_box(k, O, Vector3(side * (w + start) * 0.5, z + signf(z) * 0.058, 0.092), Vector3(w - start + 0.034, 0.113, 0.101), 0.009)
		_bolt(k, Vector3(side * (start - 0.052), z + signf(z) * 0.06, 0.142), Z, 0.021)


static func _kegel_bruch(k: MeshKit, half_angle: float, side: float) -> void:
	var w0 := _kegel_r(-2.3) * sin(half_angle)
	var w1 := _kegel_r(2.3) * sin(half_angle)
	var bottom := -1.48
	var wb := _kegel_r(bottom) * sin(half_angle)
	_kegel_trapez(k, -2.3, bottom, half_angle, OX)
	var poly := PackedVector2Array([
		Vector2(-side * wb, bottom),
		Vector2(-side * w1, 2.3),
		Vector2(side * w1, 2.3),
		Vector2(side * _kegel_r(1.13) * sin(half_angle), 1.13),
		Vector2(side * 0.155, 0.69),
		Vector2(side * 0.224, 0.46),
		Vector2(-side * 0.036, 0.01),
		Vector2(side * 0.023, -0.24),
		Vector2(-side * 0.235, -0.66),
		Vector2(-side * 0.194, -0.86),
		Vector2(-side * (wb - 0.055), bottom)
	])
	_kegel_panel(k, poly, G)
	for j: int in range(3, poly.size() - 1):
		var a := Vector3(poly[j].x, poly[j].y, 0.077)
		var b := Vector3(poly[j + 1].x, poly[j + 1].y, 0.077)
		_bar(k, M if j % 3 == 0 else R, a, b, 0.058, 0.055, 0.004)
		if j == 5 or j == 8:
			var q := a.lerp(b, 0.5)
			var end := q + Vector3(side * 0.08, -0.14, 0.135)
			_bar(k, R, q, end, 0.094, 0.059, 0.004)


static func _gk_kegel(k: MeshKit) -> void:
	var count := 16
	var step := TAU / count
	var half_angle := step * 0.5
	for i: int in count:
		var a := (i + 0.5) * step
		var basis := _kegel_basis(a, half_angle)
		var origin := _rad(a, 2.5 * cos(half_angle) - 0.075, 0)
		k.push_x(Transform3D(basis, origin))
		var paint := H if i % 3 != 1 else G
		if i == 0 or i == 15:
			_kegel_luke(k, half_angle, -1.0 if i == 0 else 1.0)
		elif i == 11 or i == 12:
			_kegel_bruch(k, half_angle, 1.0 if i == 11 else -1.0)
		elif i == 2 or i == 5:
			_kegel_fenster(k, half_angle, -0.25 if i == 2 else 0.12, paint)
		else:
			_kegel_trapez(k, -2.3, 2.3, half_angle, paint)

		if i != 11 and i != 12:
			var x0 := -_kegel_r(-2.22) * sin(half_angle) + 0.044
			var x1 := -_kegel_r(2.22) * sin(half_angle) + 0.044
			if i != 0:
				_bar(k, S, Vector3(x0, -2.22, -0.091), Vector3(x1, 2.22, -0.091), 0.086, 0.088)
			for j: int in 3:
				var z := -2.035 + j * 0.244
				var w := _kegel_r(z) * sin(half_angle)
				var width := w * (0.45 + 0.13 * ((i + j) % 3))
				var xx := -w * 0.47 + j * 0.13
				var length := 0.16 + 0.04 * ((i * 3 + j) % 4)
				k.push(Vector3(xx, z, 0.075))
				k.mat(RUSS if (i + j) % 3 != 0 else OX, 0.26, 0.91)
				k.extrude(PackedVector2Array([
					Vector2(-width * 0.5, -0.065), Vector2(width * 0.5, -0.065),
					Vector2(width * 0.24, length * 0.44), Vector2(width * 0.12, length),
					Vector2(-width * 0.133, length * 0.52), Vector2(-width * 0.39, length * 0.71)
				]), 0.017, 0.002)
				k.pop()
		k.pop()

	# Endringe liegen innerhalb der nominellen Kegelkontur.
	_ring(k, E, Vector3(0, 0, -2.235), Z, 3.238, 3.065, 0.13, 48)
	_ring(k, S, Vector3(0, 0, 2.226), Z, 1.681, 1.505, 0.148, 48)
	for i: int in 16:
		var a := TAU * i / 16.0
		var p := _rad(a, 1.595, 2.265)
		_bolt(k, p, Z, 0.023)


# Jede Hälfte des Bodens ist eine geschlossene Lochscheibe.
# Die beiden geraden Innenkanten treffen in der Mittellinie aufeinander.
static func _boden_halb(k: MeshKit, s: float) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var center := Vector2(s * 2.0, 0)
	var angles := PackedFloat32Array()
	var corner := atan2(3.1, 2.0)
	for i: int in 64:
		angles.push_back(TAU * i / 64.0)
	if s > 0.0:
		angles.push_back(PI - corner)
		angles.push_back(PI + corner)
	else:
		angles.push_back(corner)
		angles.push_back(TAU - corner)
	angles.sort()
	for a: float in angles:
		var v := Vector2.from_angle(a)
		var proj := center.dot(v)
		var t := -proj + sqrt(proj * proj + 3.1 * 3.1 - 4.0)
		if v.x * s < -0.00001:
			t = minf(t, -center.x / v.x)
		outer.push_back(center + v * t)
		inner.push_back(center + v * 0.522)
	k.mat(G if s < 0.0 else H, 0.48, 0.65).push(Vector3(0, 0, -0.022))
	k.frame(outer, inner, 0.156)
	k.pop()
	_ring(k, E, Vector3(s * 2.0, 0, 0.049), Z, 0.666, 0.508, 0.102, 32)
	_ring(k, O, Vector3(s * 2.0, 0, 0.076), Z, 0.58, 0.506, 0.048, 32)
	for i: int in 10:
		var a := TAU * i / 10.0
		_bolt(k, Vector3(s * 2.0 + cos(a) * 0.623, sin(a) * 0.623, 0.079), Z, 0.018)


static func _gk_boden(k: MeshKit) -> void:
	_boden_halb(k, -1.0)
	_boden_halb(k, 1.0)
	_ring(k, S, Vector3(0, 0, 0.051), Z, 3.09, 2.925, 0.098, 64)
	_ring(k, E, Vector3(0, 0, 0.054), Z, 1.121, 0.978, 0.092, 40)
	_box(k, E, Vector3(0, 0, 0.05), Vector3(0.132, 6.064, 0.1), 0.009)
	for i: int in 24:
		var a := TAU * i / 24.0
		var v := Vector2.from_angle(a)
		var start := 1.046
		var finish := 3.018
		var hole_center := Vector2(2.0 if v.x > 0.0 else -2.0, 0)
		var along := hole_center.dot(v)
		var dist := absf(hole_center.cross(v))
		if dist < 0.69:
			var delta := sqrt(0.69 * 0.69 - dist * dist)
			var near := along - delta
			var far := along + delta
			if near > start:
				_bar(k, S, _rad(a, start, 0.066), _rad(a, near + 0.04, 0.066), 0.066, 0.066)
			if far < finish:
				_bar(k, S, _rad(a, far - 0.04, 0.066), _rad(a, finish, 0.066), 0.066, 0.066)
		else:
			_bar(k, S, _rad(a, start, 0.066), _rad(a, finish, 0.066), 0.066, 0.066)
	for i: int in 16:
		var a := TAU * i / 16.0
		_bolt(k, _rad(a, 3.002, 0.077), Z, 0.022)


# Liegeschale mit aufgesetzten Polstern, separaten Gurtbändern und Schloss.
static func _liege(k: MeshKit, index: int) -> void:
	var broken := index == 1
	var cloth := Color("4d5754") if index == 0 else Color("62675d")
	var base := Color("343e40")
	for s: float in [-1.0, 1.0]:
		_bar(k, S, Vector3(-1.15, s * 0.393, -0.49), Vector3(0.95, s * 0.393, -0.49), 0.095, 0.105)
		_box(k, E, Vector3(-0.92, s * 0.393, -0.535), Vector3(0.28, 0.143, 0.18), 0.015)
		_cyl(k, M, Vector3(0.39, s * 0.392, -0.427), Y, 0.103, 0.124, 12)
		if not broken:
			_bar(k, G, Vector3(-1.08, s * 0.39, -0.426), Vector3(0.4, s * 0.39, -0.37), 0.091, 0.129)
		else:
			_bar(k, R, Vector3(-1.08, s * 0.39, -0.426), Vector3(-0.61, s * 0.4, -0.316), 0.088, 0.12)

	if broken:
		_box(k, D, Vector3(-0.86, 0, -0.395), Vector3(0.51, 0.76, 0.115), 0.021)
		k.push(Vector3(-0.83, 0, -0.308), Vector3(0, -9, 0))
		_box(k, cloth, Vector3.ZERO, Vector3(0.446, 0.66, 0.134), 0.043)
		k.pop()
		for s: float in [-1.0, 1.0]:
			_stump(k, S, Vector3(0.37, s * 0.373, -0.457), Vector3(0.59, s * 0.385, -0.148), 0.061)
			_hose(k, K, PackedVector3Array([
				Vector3(-0.83, s * 0.347, -0.377), Vector3(-0.51, s * 0.348, -0.166),
				Vector3(-0.19, s * 0.24, -0.245), Vector3(0.09, s * 0.327, -0.47)
			]), 0.032)
		return

	_box(k, base, Vector3(-0.327, 0, -0.374), Vector3(1.55, 0.82, 0.153), 0.057)
	for i: int in 3:
		_box(k, cloth, Vector3(-0.84 + i * 0.478, 0, -0.24), Vector3(0.458, 0.725, 0.154), 0.053)
	k.push(Vector3(0.381, 0, -0.365), Vector3(0, -42, 0))
	_box(k, E, Vector3(0.46, 0, 0), Vector3(1.043, 0.828, 0.143), 0.045)
	_box(k, cloth, Vector3(0.409, 0, 0.104), Vector3(0.84, 0.726, 0.153), 0.057)
	_box(k, K, Vector3(0.894, 0, 0.104), Vector3(0.273, 0.575, 0.197), 0.068)
	for s: float in [-1.0, 1.0]:
		_box(k, base, Vector3(0.444, s * 0.355, 0.157), Vector3(0.873, 0.119, 0.191), 0.038)
		_bar(k, K, Vector3(0.79, s * 0.263, 0.201), Vector3(0.032, s * 0.126, 0.199), 0.072, 0.045)
		_box(k, M, Vector3(0.638, s * 0.235, 0.224), Vector3(0.109, 0.105, 0.045), 0.008)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_bar(k, K, Vector3(0.025, s * 0.377, -0.263), Vector3(0.197, s * 0.055, -0.126), 0.087, 0.052)
		_bar(k, K, Vector3(0.266, s * 0.117, -0.135), Vector3(0.343, s * 0.133, -0.233), 0.08, 0.05)
	_box(k, M, Vector3(0.199, 0, -0.13), Vector3(0.165, 0.202, 0.078), 0.014)
	_box(k, R, Vector3(0.199, 0, -0.081), Vector3(0.109, 0.123, 0.038), 0.007)


static func _gk_sitze(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_box(k, S, Vector3(s * 1.126, 0, -0.618), Vector3(0.205, 3.6, 0.164), 0.021)
		_box(k, E, Vector3(s * 1.228, 0, -0.593), Vector3(0.144, 3.48, 0.124), 0.016)
		for y: float in [-1.62, -0.57, 0.57, 1.62]:
			_box(k, G, Vector3(s * 1.075, y, -0.63), Vector3(0.407, 0.221, 0.14), 0.017)
			_bolt(k, Vector3(s * 1.181, y, -0.56), Z, 0.033)
	for i: int in 3:
		var y := (i - 1) * 1.153
		for sy: float in [-1.0, 1.0]:
			_box(k, S, Vector3(0, y + sy * 0.391, -0.533), Vector3(2.314, 0.108, 0.128), 0.012)
		k.push(Vector3(0, y, 0))
		_liege(k, i)
		k.pop()

	# Gemeinsame Griffbügel am Kopfende der beiden verbliebenen Liegen.
	for s: float in [-1.0, 1.0]:
		var y := s * 1.153
		_pipe(k, M, Vector3(1.084, y - 0.304, 0.269), Vector3(1.084, y - 0.304, 0.657), 0.032, 10)
		_pipe(k, M, Vector3(1.084, y + 0.304, 0.269), Vector3(1.084, y + 0.304, 0.657), 0.032, 10)
		_cyl(k, K, Vector3(1.084, y, 0.657), Y, 0.043, 0.654, 12)


# Andockkragen mit seitlich geparktem, angeschlagenem Deckel.
static func _gk_kragen(k: MeshKit) -> void:
	_ring(k, S, Vector3(0, 0, -0.468), Z, 1.8, 0.766, 0.264, 48)
	_ring(k, G, Vector3(0, 0, -0.124), Z, 1.394, 0.732, 0.51, 48)
	_ring(k, E, Vector3(0, 0, 0.111), Z, 1.447, 0.722, 0.128, 48)
	_ring(k, M, Vector3(0, 0, 0.187), Z, 1.184, 0.711, 0.109, 48)
	k.mat(K, 0.12, 0.8).push_dir(Vector3(0, 0, 0.23), Z).torus(0.814, 0.039, 40, 8).pop()
	for i: int in 12:
		var a := i * TAU / 12.0
		k.push(Vector3.ZERO, Vector3(0, 0, rad_to_deg(a)))
		_box(k, E, Vector3(1.449, 0, -0.202), Vector3(0.389, 0.154, 0.365), 0.022)
		_box(k, S, Vector3(1.531, 0, 0.023), Vector3(0.204, 0.235, 0.28), 0.024)
		_cyl(k, M, Vector3(1.527, 0, 0.094), Y, 0.082, 0.294, 12)
		if i != 0 and i != 1 and i != 11:
			k.push(Vector3(1.526, 0, 0.112), Vector3(0, -17.0 if i != 7 else 11.0, 0))
			_box(k, G if i != 7 else R, Vector3(-0.058, 0, 0.14), Vector3(0.191, 0.177, 0.39), 0.02)
			_box(k, O if i % 3 == 0 else M, Vector3(-0.15, 0, 0.293), Vector3(0.253, 0.188, 0.105), 0.015)
			k.pop()
		_bolt(k, Vector3(1.671, 0, -0.34), Z, 0.036)
		k.pop()

	# Der Deckel ist am außermittigen Scharnier aufgeklappt.
	# Seine gesamte Projektion bleibt rechts von der Durchgangskante.
	_box(k, S, Vector3(0.968, 0, 0.215), Vector3(0.299, 0.689, 0.172), 0.018)
	_cyl(k, M, Vector3(0.934, 0, 0.293), Y, 0.082, 0.891, 16)
	for s: float in [-1.0, 1.0]:
		_cyl(k, E, Vector3(0.934, s * 0.35, 0.293), Y, 0.114, 0.132, 12)
	k.push(Vector3(0.934, 0, 0.293), Vector3(0, -13.0, 0))
	_cyl(k, G, Vector3(0.412, 0, 0), Z, 0.433, 0.129, 32)
	_ring(k, S, Vector3(0.412, 0, 0.063), Z, 0.434, 0.343, 0.075, 32)
	_cyl(k, E, Vector3(0.412, 0, 0.082), Z, 0.159, 0.087, 16)
	for i: int in 6:
		var a := TAU * i / 6.0
		_bar(k, M, Vector3(0.412, 0, 0.097) + _rad(a, 0.113, 0), Vector3(0.412, 0, 0.097) + _rad(a, 0.376, 0), 0.051, 0.051)
	_cyl(k, O, Vector3(0.412, 0, 0.132), Z, 0.092, 0.078, 12)
	k.pop()
	# Anschlag und Verriegelung am gegenüberliegenden Rand.
	_box(k, E, Vector3(-1.125, 0, 0.293), Vector3(0.218, 0.354, 0.248), 0.021)
	_box(k, O, Vector3(-1.128, 0, 0.455), Vector3(0.154, 0.219, 0.29), 0.018)
	_cyl(k, M, Vector3(-1.128, 0, 0.49), Y, 0.058, 0.311, 12)


# Zwei hohle, leicht auseinander gespreizte Bremsdüsen.
static func _bremsglocke(k: MeshKit, s: float) -> void:
	var axis := Vector3(0.188, s * 0.105, -0.977).normalized()
	var root := Vector3(0.113, s * 0.318, -0.192)
	k.push_dir(root, axis)
	k.mat(E, 0.73, 0.51).lathe(PackedVector2Array([
		Vector2(0.197, -0.11), Vector2(0.219, -0.061),
		Vector2(0.219, 0.096), Vector2(0.167, 0.144),
		Vector2(0.135, 0.231), Vector2(0.146, 0.341),
		Vector2(0.193, 0.49), Vector2(0.261, 0.684),
		Vector2(0.284, 0.803), Vector2(0.276, 0.841),
		Vector2(0.222, 0.841), Vector2(0.211, 0.779),
		Vector2(0.18, 0.665), Vector2(0.139, 0.523),
		Vector2(0.095, 0.369), Vector2(0.082, 0.232),
		Vector2(0.101, 0.116), Vector2(0.151, 0.046),
		Vector2(0.151, -0.11), Vector2(0.197, -0.11)
	]), 24, 31.0)
	_ring(k, R, Y * 0.776, Y, 0.289, 0.255, 0.083, 24)
	_ring(k, M, Y * 0.831, Y, 0.286, 0.22, 0.043, 24)
	_ring(k, S, Y * 0.063, Y, 0.246, 0.213, 0.093, 20)
	_ring(k, OX, Y * 0.285, Y, 0.157, 0.126, 0.087, 20)
	for i: int in 8:
		var a := TAU * i / 8.0
		var v := Vector3(cos(a), 0, sin(a))
		_bar(k, R if i % 4 == 0 else M, v * 0.141 + Y * 0.314, v * 0.266 + Y * 0.751, 0.027, 0.034, 0.003)
	k.pop()


static func _gk_duese(k: MeshKit) -> void:
	# Flansch und kurze Aufnahme liegen an der -X-Montagefläche.
	_cyl(k, S, Vector3(-0.619, 0, 0.401), X, 0.654, 0.162, 28, 0.013)
	_ring(k, M, Vector3(-0.622, 0, 0.401), X, 0.685, 0.55, 0.146, 28)
	_cyl(k, E, Vector3(-0.432, 0, 0.389), X, 0.447, 0.253, 20, 0.014)
	for i: int in 10:
		var a := TAU * i / 10.0
		_bolt(k, Vector3(-0.548, cos(a) * 0.594, 0.401 + sin(a) * 0.594), X, 0.033)
	_box(k, G, Vector3(0.044, 0, 0.366), Vector3(0.889, 1.093, 1.044), 0.089)
	_box(k, S, Vector3(0.437, 0, 0.372), Vector3(0.197, 1.17, 0.956), 0.049)
	_box(k, E, Vector3(0.537, 0, 0.391), Vector3(0.108, 0.942, 0.741), 0.027)
	_box(k, H, Vector3(0.594, 0, 0.391), Vector3(0.077, 0.817, 0.633), 0.018)
	for i: int in 6:
		_box(k, D, Vector3(0.636, -0.306 + i * 0.123, 0.421), Vector3(0.045, 0.067, 0.438), 0.008)
	for sy: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bolt(k, Vector3(0.632, sy * 0.35, 0.391 + sz * 0.263), X, 0.023)
		_box(k, S, Vector3(0.117, sy * 0.318, -0.097), Vector3(0.571, 0.535, 0.253), 0.044)
		_cyl(k, E, Vector3(0.115, sy * 0.318, -0.213), F, 0.254, 0.2, 20)
		_bremsglocke(k, sy)
		_bar(k, E, Vector3(-0.509, sy * 0.426, 0.62), Vector3(0.292, sy * 0.607, 0.779), 0.103, 0.093)
		_box(k, O, Vector3(0.315, sy * 0.586, 0.751), Vector3(0.237, 0.131, 0.145), 0.015)
		_hose(k, ROT if sy > 0.0 else BLAU, PackedVector3Array([
			Vector3(-0.316, sy * 0.412, 0.591),
			Vector3(-0.178, sy * 0.606, 0.562),
			Vector3(0.186, sy * 0.65, 0.322),
			Vector3(0.354, sy * 0.597, 0.011),
			Vector3(0.277, sy * 0.469, -0.194)
		]), 0.044)
		_box(k, E, Vector3(0.171, sy * 0.616, 0.331), Vector3(0.118, 0.168, 0.153), 0.01)
		_cyl(k, M, Vector3(0.625, sy * 0.462, 0.129), X, 0.064, 0.15, 12)
	_box(k, S, Vector3(0.003, 0, 0.91), Vector3(0.667, 0.548, 0.17), 0.026)
	_cyl(k, E, Vector3(0.006, 0, 1.003), Z, 0.207, 0.194, 16)
	_ring(k, M, Vector3(0.006, 0, 1.053), Z, 0.234, 0.175, 0.091, 16)

extends RefCounted

const STEEL := Color("778183")
const BRIGHT := Color("adb1a8")
const IRON := Color("394548")
const DARK := Color("222a2c")
const RUBBER := Color("191d20")
const GREEN := Color("476957")
const PALE := Color("788976")
const CREAM := Color("d3c8a9")
const WINE := Color("803d3c")
const RUST := Color("934b32")
const OXIDE := Color("62372b")
const YELLOW := Color("dca632")
const BLUE := Color("28568a")
const BLACK := Color("121719")


static func ids() -> PackedStringArray:
	return [
		"dock_balg",
		"dock_ring",
		"dock_kapsel",
		"dock_haltearm",
		"dock_greifer",
		"dock_kranhaken",
		"dock_tankrahmen",
		"dock_giesspfanne",
		"dock_schlauchbuendel",
		"dock_schaltpult"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var size := Vector3.ZERO
	match id:
		"dock_balg":
			_balg(k)
			size = Vector3(2.3, 2.3, 1.8)
		"dock_ring":
			_ring(k)
			size = Vector3(2.7, 2.7, 0.35)
		"dock_kapsel":
			_kapsel(k)
			size = Vector3(2.6, 2.3, 3.6)
		"dock_haltearm":
			_haltearm(k)
			size = Vector3(0.7, 2.6, 0.7)
		"dock_greifer":
			_greifer(k)
			size = Vector3(2.0, 2.2, 1.4)
		"dock_kranhaken":
			_kranhaken(k)
			size = Vector3(0.7, 1.6, 0.4)
		"dock_tankrahmen":
			_tankrahmen(k)
			size = Vector3(4.2, 1.9, 1.9)
		"dock_giesspfanne":
			_giesspfanne(k)
			size = Vector3(2.2, 2.2, 2.0)
		"dock_schlauchbuendel":
			_schlauchbuendel(k)
			size = Vector3(0.7, 0.5, 2.6)
		"dock_schaltpult":
			_schaltpult(k)
			size = Vector3(0.9, 1.1, 0.5)
		_:
			return k.recenter()
	var fitted := MeshKit.new()
	var scale_factor := size / k.aabb().size
	fitted.add_kit(k, Transform3D(Basis.from_scale(scale_factor), Vector3.ZERO))
	return fitted.recenter()


static func _bar(k: MeshKit, a: Vector3, b: Vector3, w: float, d: float, bevel := 0.008) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), d), bevel)
	k.pop()


static func _rod(k: MeshKit, a: Vector3, b: Vector3, r: float, sides := 12, bevel := 0.003) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), sides, bevel)
	k.pop()


static func _disc(k: MeshKit, p: Vector3, axis: Vector3, r: float, h: float, sides := 16) -> void:
	k.push_dir(p, axis).cyl(r, h, sides, minf(0.005, h * 0.12)).pop()


static func _window_frame(k: MeshKit, z: float, w: float, h: float, iw: float, ih: float, corner: float, inner_corner: float, depth: float) -> void:
	k.push(Vector3(0, 0, z))
	k.frame(MeshKit.round_rect(w, h, corner, 3), MeshKit.round_rect(iw, ih, inner_corner, 3), depth)
	k.pop()


static func _surface(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(outward) < 0.0:
		n = -n
	k.quad(k.vert(a, n), k.vert(b, n), k.vert(c, n), k.vert(d, n))


static func _loft(k: MeshKit, a: PackedVector2Array, za: float, b: PackedVector2Array, zb: float, inside := false) -> void:
	for i: int in a.size():
		var j := (i + 1) % a.size()
		var p := Vector3(a[i].x, a[i].y, za)
		var q := Vector3(a[j].x, a[j].y, za)
		var r := Vector3(b[j].x, b[j].y, zb)
		var t := Vector3(b[i].x, b[i].y, zb)
		var out := Vector3(p.x + q.x, p.y + q.y, 0)
		_surface(k, p, q, r, t, -out if inside else out)


static func _hydraulic(k: MeshKit, a: Vector3, b: Vector3, radius: float, paint: Color) -> void:
	var u := (b - a).normalized()
	var end := a.lerp(b, 0.62)
	k.mat(BRIGHT, 0.88, 0.23)
	_rod(k, a.lerp(b, 0.48), b, radius * 0.55)
	k.mat(paint, 0.55, 0.52)
	_rod(k, a, end, radius, 12, 0.005)
	k.mat(IRON, 0.75, 0.42)
	_rod(k, end - u * radius * 0.55, end + u * radius * 0.35, radius * 1.14)
	_rod(k, a + u * radius * 0.2, a + u * radius * 0.8, radius * 1.1)
	k.mat(STEEL, 0.8, 0.36)
	for p: Vector3 in [a, b]:
		_disc(k, p, Vector3.BACK, radius * 1.18, radius * 1.8, 12)


static func _sheave(k: MeshKit, p: Vector3, r: float, width: float) -> void:
	k.push_dir(p, Vector3.BACK)
	var h := width * 0.5
	k.mat(IRON, 0.8, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(r * 0.26, -h), Vector2(r * 0.94, -h),
		Vector2(r, -h * 0.78), Vector2(r, -h * 0.48),
		Vector2(r * 0.79, -h * 0.23), Vector2(r * 0.79, h * 0.23),
		Vector2(r, h * 0.48), Vector2(r, h * 0.78),
		Vector2(r * 0.94, h), Vector2(r * 0.26, h),
		Vector2(r * 0.26, -h)
	]), 16)
	k.mat(STEEL, 0.75, 0.35).cyl(r * 0.31, width * 1.26, 12, 0.004)
	k.pop()


static func _balg(k: MeshKit) -> void:
	for s: float in [-1, 1]:
		k.mat(STEEL, 0.72, 0.48)
		_window_frame(k, s * 0.829, 2.3, 2.3, 1.86, 1.86, 0.18, 0.035, 0.118)
		k.mat(IRON, 0.65, 0.55)
		_window_frame(k, s * 0.757, 2.21, 2.21, 1.875, 1.875, 0.15, 0.04, 0.036)
		k.mat(RUBBER, 0.02, 0.87)
		_window_frame(k, s * 0.891, 2.02, 2.02, 1.88, 1.88, 0.085, 0.04, 0.018)
		for a: int in 4:
			k.push(Vector3.ZERO, Vector3(0, 0, a * 90))
			k.mat(BRIGHT, 0.85, 0.4)
			for x: float in [-0.84, -0.29, 0.29, 0.84]:
				k.bolt(Vector3(x, 1.069, s * 0.888), Vector3(0, 0, s), 0.021)
			k.pop()
	var root := MeshKit.round_rect(1.99, 1.99, 0.105, 3)
	var crest := MeshKit.round_rect(2.22, 2.22, 0.215, 3)
	var mid := MeshKit.round_rect(2.195, 2.195, 0.2, 3)
	var inner := MeshKit.round_rect(1.855, 1.855, 0.032, 3)
	var inner_fold := MeshKit.round_rect(1.953, 1.953, 0.08, 3)
	for i: int in 9:
		var z := -0.765 + i * 0.17
		k.mat(Color("22272a"), 0.03, 0.8)
		_loft(k, root, z, mid, z + 0.053)
		k.mat(Color("303436"), 0.02, 0.73)
		_loft(k, mid, z + 0.053, crest, z + 0.073)
		_loft(k, crest, z + 0.073, crest, z + 0.097)
		_loft(k, crest, z + 0.097, mid, z + 0.117)
		k.mat(RUBBER, 0.02, 0.86)
		_loft(k, mid, z + 0.117, root, z + 0.17)
		_loft(k, inner, z, inner_fold, z + 0.085, true)
		_loft(k, inner_fold, z + 0.085, inner, z + 0.17, true)
	k.mat(Color("545347"), 0.05, 0.91)
	k.push(Vector3(1.112, 0.24, 0.085), Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.175, -0.114), Vector2(0.14, -0.137),
		Vector2(0.184, -0.073), Vector2(0.16, 0.121),
		Vector2(-0.128, 0.149), Vector2(-0.19, 0.083)
	]), 0.014, 0.004)
	k.mat(Color("a49772"), 0.1, 0.8)
	for j: int in 8:
		for sy: float in [-1, 1]:
			k.box(Vector3(0.018, 0.005, 0.002), 0.0007, Vector3(-0.134 + 0.037 * j, sy * 0.097, 0.008))
	k.pop()


static func _ring(k: MeshKit) -> void:
	k.mat(GREEN, 0.58, 0.54)
	_window_frame(k, 0.036, 2.7, 2.7, 1.88, 1.88, 0.37, 0.035, 0.244)
	k.mat(IRON, 0.78, 0.45)
	_window_frame(k, 0.155, 2.59, 2.59, 1.85, 1.85, 0.32, 0.024, 0.04)
	k.mat(STEEL, 0.8, 0.38)
	_window_frame(k, -0.09, 2.57, 2.57, 1.84, 1.84, 0.31, 0.018, 0.038)
	k.mat(RUBBER, 0.03, 0.8)
	_window_frame(k, -0.112, 2.015, 2.015, 1.855, 1.855, 0.106, 0.022, 0.026)
	k.mat(BRIGHT, 0.82, 0.37)
	_window_frame(k, -0.117, 2.08, 2.08, 2.029, 2.029, 0.135, 0.11, 0.018)
	for s: float in [-1, 1]:
		for y: float in [-0.69, 0.69]:
			k.push(Vector3(1.136 * s, y, -0.109), Vector3(0, 0, -s * 90))
			_jaw(k)
			k.pop()
		k.push(Vector3(0, 1.136 * s, -0.109), Vector3(0, 0, 90 - s * 90))
		_jaw(k)
		k.pop()
		for x: float in [-0.71, 0.71]:
			k.mat(BLACK, 0.25, 0.65)
			k.box(Vector3(0.72, 0.144, 0.015), 0.005, Vector3(x, s * 1.155, -0.112))
			k.mat(YELLOW, 0.36, 0.57)
			for j: int in 5:
				k.push(Vector3(x - 0.276 + j * 0.135, s * 1.155, -0.122))
				k.extrude(PackedVector2Array([
					Vector2(-0.057, -0.068), Vector2(0.006, -0.068),
					Vector2(0.058, 0.068), Vector2(-0.005, 0.068)
				]), 0.006, 0.001)
				k.pop()
		k.mat(IRON, 0.7, 0.39)
		_disc(k, Vector3(s * 1.16, 0, -0.118), Vector3.FORWARD, 0.091, 0.038)
		k.mat(BRIGHT, 0.7, 0.3)
		_disc(k, Vector3(s * 1.16, 0, -0.14), Vector3.FORWARD, 0.068, 0.018)
		k.mat(Color("54f39b"), 0.08, 0.19, 0.95)
		k.push(Vector3(s * 1.16, 0, -0.151)).ellipsoid(Vector3(0.053, 0.053, 0.022), 12, 6).pop()
		k.mat(STEEL, 0.83, 0.43)
		for y: float in [-0.96, -0.38, 0.38, 0.96]:
			k.bolt(Vector3(s * 1.212, y, -0.109), Vector3.FORWARD, 0.025)


static func _jaw(k: MeshKit) -> void:
	k.mat(DARK, 0.77, 0.45)
	k.box(Vector3(0.335, 0.297, 0.052), 0.018, Vector3(0, 0.01, -0.018))
	k.mat(YELLOW, 0.56, 0.54)
	k.push(Vector3(0, 0, -0.041))
	k.extrude(PackedVector2Array([
		Vector2(-0.112, 0.132), Vector2(-0.144, 0.065),
		Vector2(-0.115, -0.122), Vector2(-0.081, -0.194),
		Vector2(0.081, -0.194), Vector2(0.115, -0.122),
		Vector2(0.144, 0.065), Vector2(0.112, 0.132)
	]), 0.05, 0.009)
	k.pop()
	k.mat(IRON, 0.8, 0.37)
	k.box(Vector3(0.192, 0.046, 0.034), 0.005, Vector3(0, -0.172, -0.049))
	k.mat(BRIGHT, 0.86, 0.32)
	for x: float in [-0.084, 0.084]:
		_disc(k, Vector3(x, 0.055, -0.061), Vector3.BACK, 0.031, 0.018, 8)


static func _kapsel(k: MeshKit) -> void:
	var hull := MeshKit.round_rect(1.97, 2.12, 0.266, 1)
	var cabin := MeshKit.round_rect(1.777, 1.905, 0.129, 1)
	var hatch := MeshKit.round_rect(1.624, 1.624, 0.012, 1)
	k.mat(CREAM, 0.44, 0.56)
	k.push(Vector3(0, 0, 0.244)).frame(hull, cabin, 2.912).pop()
	k.mat(GREEN, 0.57, 0.52)
	k.push(Vector3(0, 0, 1.722)).frame(hull, hatch, 0.136).pop()
	k.mat(IRON, 0.72, 0.44)
	_window_frame(k, 1.772, 1.843, 1.843, 1.605, 1.605, 0.115, 0.002, 0.056)
	k.mat(RUBBER, 0.03, 0.8)
	_window_frame(k, 1.79, 1.727, 1.727, 1.622, 1.622, 0.06, 0.008, 0.02)
	for s: float in [-1, 1]:
		k.mat(WINE, 0.5, 0.55)
		k.box(Vector3(0.022, 0.34, 2.68), 0.009, Vector3(s * 0.987, 0.37, 0.24))
		k.mat(CREAM, 0.18, 0.61)
		k.push(Vector3(s * 1.003, 0.375, 0.54), Vector3(0, s * 90, 0))
		k.label("KAPSEL 2", 0.145)
		k.pop()
		k.mat(PALE, 0.48, 0.6)
		k.box(Vector3(0.033, 0.445, 0.86), 0.015, Vector3(s * 0.985, -0.326, 1.033))
		k.mat(IRON, 0.69, 0.45)
		for j: int in 5:
			k.box(Vector3(0.032, 0.029, 0.63), 0.005, Vector3(s * 1.005, -0.19 - 0.065 * j, 1.035))
		k.mat(STEEL, 0.7, 0.43)
		for y: float in [-1.078, 1.078]:
			_rod(k, Vector3(s * 0.804, y, -1.237), Vector3(s * 0.804, y, 1.714), 0.055, 12)
		for z: float in [-1.1, 0.32, 1.58]:
			k.mat(GREEN, 0.63, 0.52)
			_bar(k, Vector3(s * 0.801, -1.088, z), Vector3(s * 1.013, -0.765, z), 0.089, 0.09)
			_bar(k, Vector3(s * 0.801, 1.088, z), Vector3(s * 1.013, 0.765, z), 0.089, 0.09)
		k.mat(IRON, 0.65, 0.47)
		k.box(Vector3(0.075, 0.09, 2.75), 0.01, Vector3(s * 0.793, -0.866, 0.241))
		k.mat(YELLOW, 0.53, 0.52)
		k.tube(PackedVector3Array([
			Vector3(s * 0.872, -0.31, 1.39),
			Vector3(s * 0.794, -0.31, 1.39),
			Vector3(s * 0.794, 0.29, 1.39),
			Vector3(s * 0.872, 0.29, 1.39)
		]), 0.018, 8)
		_gondel(k, s)
	k.mat(IRON, 0.67, 0.51)
	k.box(Vector3(1.63, 0.091, 2.865), 0.016, Vector3(0, -0.881, 0.24))
	k.mat(Color("65736b"), 0.34, 0.68)
	k.box(Vector3(1.616, 0.036, 2.857), 0.003, Vector3(0, -0.9395, 0.24))
	k.mat(STEEL, 0.59, 0.55)
	for j: int in 13:
		k.box(Vector3(1.48, 0.014, 0.037), 0.004, Vector3(0, -0.831, -1.04 + j * 0.212))
	k.mat(WINE, 0.46, 0.59)
	for z: float in [-1.115, 1.57]:
		k.push(Vector3(0, 0, z))
		k.frame(MeshKit.round_rect(2.016, 2.17, 0.282, 1), MeshKit.round_rect(1.95, 2.096, 0.247, 1), 0.09)
		k.pop()
	var nose := MeshKit.round_rect(1.48, 1.31, 0.235, 1)
	var glass := MeshKit.round_rect(1.335, 1.156, 0.192, 1)
	k.mat(GREEN, 0.54, 0.5)
	_loft(k, hull, -1.212, nose, -1.728)
	k.mat(Color("65736b"), 0.34, 0.68)
	_loft(k, cabin, -1.212, glass, -1.708, true)
	k.mat(IRON, 0.8, 0.38)
	k.push(Vector3(0, 0, -1.73)).frame(nose, glass, 0.078).pop()
	k.mat(Color("254550"), 0.62, 0.17)
	k.push(Vector3(0, 0, -1.742)).extrude(glass, 0.035, 0.006).pop()
	k.mat(Color("406473"), 0.56, 0.19)
	for s: float in [-1, 1]:
		_surface(k, Vector3(0, -0.569, -1.781), Vector3(s * 0.473, -0.569, -1.762), Vector3(s * 0.473, 0.569, -1.762), Vector3(0, 0.569, -1.781), Vector3.FORWARD)
		k.mat(STEEL, 0.76, 0.39)
		_rod(k, Vector3(s * 0.479, -0.57, -1.769), Vector3(s * 0.479, 0.57, -1.769), 0.022, 8)
		k.mat(Color("406473"), 0.56, 0.19)
	k.mat(IRON, 0.76, 0.39)
	k.box(Vector3(0.049, 1.19, 0.044), 0.009, Vector3(0, 0, -1.778))
	k.mat(STEEL, 0.69, 0.45)
	for s: float in [-1, 1]:
		_rod(k, Vector3(-0.8, s * 1.078, -1.16), Vector3(0.8, s * 1.078, -1.16), 0.047, 10)
		_rod(k, Vector3(-0.8, s * 1.078, 1.64), Vector3(0.8, s * 1.078, 1.64), 0.047, 10)
	_sitz(k)


static func _gondel(k: MeshKit, s: float) -> void:
	k.mat(IRON, 0.74, 0.42)
	_disc(k, Vector3(s * 1.053, -0.155, -0.346), Vector3.RIGHT, 0.225, 0.19)
	k.mat(YELLOW, 0.49, 0.56)
	_disc(k, Vector3(s * 1.135, -0.155, -0.346), Vector3.RIGHT, 0.184, 0.073)
	k.push(Vector3(s * 1.133, -0.155, -0.346), Vector3(71, 0, 0))
	k.mat(WINE, 0.55, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.58), Vector2(0.101, -0.58),
		Vector2(0.157, -0.471), Vector2(0.167, -0.36),
		Vector2(0.167, 0.283), Vector2(0.143, 0.365),
		Vector2(0.104, 0.416), Vector2(0, 0.416)
	]), 16)
	k.mat(CREAM, 0.49, 0.55)
	k.push(Vector3(0, -0.188, 0)).cyl(0.172, 0.248, 16, 0.009).pop()
	k.mat(IRON, 0.82, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.103, 0.36), Vector2(0.106, 0.43),
		Vector2(0.157, 0.597), Vector2(0.157, 0.635),
		Vector2(0.134, 0.635), Vector2(0.078, 0.441),
		Vector2(0.078, 0.36)
	]), 16)
	k.mat(BLACK, 0.27, 0.85)
	_disc(k, Vector3(0, 0.428, 0), Vector3.UP, 0.084, 0.016)
	k.mat(STEEL, 0.8, 0.39)
	for y: float in [-0.399, 0.263]:
		_disc(k, Vector3(0, y, 0), Vector3.UP, 0.174, 0.042)
	k.pop()


static func _sitz(k: MeshKit) -> void:
	k.mat(IRON, 0.69, 0.54)
	k.box(Vector3(0.37, 0.367, 0.39), 0.037, Vector3(0, -0.651, -0.526))
	k.mat(PALE, 0.48, 0.57)
	k.box(Vector3(0.621, 0.112, 0.592), 0.039, Vector3(0, -0.422, -0.535))
	k.push(Vector3(0, 0.008, -0.246), Vector3(10, 0, 0))
	k.box(Vector3(0.583, 0.901, 0.107), 0.042)
	k.mat(Color("58443a"), 0.04, 0.88)
	k.box(Vector3(0.474, 0.654, 0.089), 0.037, Vector3(0, -0.045, -0.077))
	k.box(Vector3(0.338, 0.172, 0.131), 0.045, Vector3(0, 0.347, -0.079))
	k.mat(DARK, 0.05, 0.82)
	for x: float in [-0.147, 0.147]:
		k.box(Vector3(0.052, 0.602, 0.012), 0.004, Vector3(x, -0.043, -0.125))
	k.pop()
	k.mat(Color("675043"), 0.03, 0.84)
	k.box(Vector3(0.504, 0.105, 0.481), 0.042, Vector3(0, -0.337, -0.57))
	for s: float in [-1, 1]:
		k.mat(GREEN, 0.48, 0.58)
		k.box(Vector3(0.071, 0.224, 0.477), 0.028, Vector3(s * 0.284, -0.305, -0.529))
		k.mat(RUBBER, 0.04, 0.76)
		k.box(Vector3(0.082, 0.045, 0.303), 0.018, Vector3(s * 0.284, -0.183, -0.512))


static func _haltearm(k: MeshKit) -> void:
	k.mat(GREEN, 0.66, 0.52)
	k.box(Vector3(0.7, 0.117, 0.7), 0.025, Vector3(0, 0.0585, 0))
	k.mat(IRON, 0.8, 0.44)
	_disc(k, Vector3(0, 0.148, 0), Vector3.UP, 0.262, 0.095, 20)
	k.mat(YELLOW, 0.57, 0.54)
	_disc(k, Vector3(0, 0.214, 0), Vector3.UP, 0.208, 0.066)
	k.mat(BRIGHT, 0.82, 0.39)
	for x: float in [-0.268, 0.268]:
		for z: float in [-0.268, 0.268]:
			k.bolt(Vector3(x, 0.117, z), Vector3.UP, 0.032)
	var foot := Vector3(-0.051, 0.325, 0)
	var elbow := Vector3(0.132, 1.175, 0)
	var wrist := Vector3(-0.046, 2.015, 0)
	for s: float in [-1, 1]:
		var dz := Vector3(0, 0, 0.135 * s)
		k.mat(GREEN, 0.58, 0.54)
		_bar(k, foot + dz, elbow + dz, 0.201, 0.081, 0.018)
		k.mat(CREAM, 0.44, 0.59)
		_bar(k, elbow + dz, wrist + dz, 0.161, 0.077, 0.016)
		k.mat(IRON, 0.75, 0.44)
		_bar(k, foot + dz + Vector3(0, 0, s * 0.043), elbow + dz + Vector3(0, 0, s * 0.043), 0.049, 0.015, 0.004)
		k.mat(WINE, 0.48, 0.58)
		_bar(k, elbow.lerp(wrist, 0.22) + dz + Vector3(0, 0, s * 0.042), elbow.lerp(wrist, 0.68) + dz + Vector3(0, 0, s * 0.042), 0.078, 0.012, 0.003)
	for p: Vector3 in [foot, elbow, wrist]:
		k.mat(IRON, 0.78, 0.43)
		_disc(k, p, Vector3.BACK, 0.138, 0.392)
		k.mat(STEEL, 0.81, 0.34)
		_disc(k, p, Vector3.BACK, 0.086, 0.423)
		k.mat(YELLOW, 0.57, 0.51)
		for s: float in [-1, 1]:
			k.bolt(p + Vector3(0, 0, s * 0.2115), Vector3(0, 0, s), 0.04)
	_hydraulic(k, Vector3(-0.196, 0.292, 0), Vector3(-0.011, 1.116, 0), 0.067, WINE)
	_hydraulic(k, Vector3(0.258, 1.206, 0), Vector3(0.079, 1.957, 0), 0.055, GREEN)
	k.mat(RUBBER, 0.06, 0.8)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.178, 0.211, -0.094), Vector3(-0.234, 0.71, -0.095),
		Vector3(-0.092, 1.182, -0.099), Vector3(-0.144, 1.416, -0.092),
		Vector3(-0.202, 1.828, -0.094), Vector3(-0.1, 2.026, -0.091)
	]), 3), 0.021, 8)
	k.mat(GREEN, 0.63, 0.51)
	k.box(Vector3(0.443, 0.133, 0.281), 0.025, Vector3(0, 2.136, 0))
	for s: float in [-1, 1]:
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(s, 1, 1))
		k.mat(YELLOW, 0.62, 0.54)
		k.extrude(PackedVector2Array([
			Vector2(0.092, 2.111), Vector2(0.213, 2.105),
			Vector2(0.321, 2.316), Vector2(0.317, 2.499),
			Vector2(0.196, 2.6), Vector2(0.092, 2.575),
			Vector2(0.088, 2.511), Vector2(0.192, 2.451),
			Vector2(0.199, 2.324), Vector2(0.107, 2.244)
		]), 0.244, 0.013)
		k.mat(IRON, 0.76, 0.45)
		_disc(k, Vector3(0.165, 2.183, 0), Vector3.BACK, 0.068, 0.317, 12)
		k.mat(BRIGHT, 0.85, 0.37)
		_disc(k, Vector3(0.165, 2.183, 0), Vector3.BACK, 0.039, 0.335, 10)
		k.mat(DARK, 0.68, 0.52)
		k.box(Vector3(0.036, 0.075, 0.208), 0.005, Vector3(0.091, 2.538, 0))
		for j: int in 4:
			k.box(Vector3(0.021, 0.052, 0.018), 0.003, Vector3(0.07, 2.538, -0.075 + j * 0.05))
		k.pop()


static func _greifer(k: MeshKit) -> void:
	for s: float in [-1, 1]:
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(s, 1, 1))
		var shell := PackedVector2Array([
			Vector2(0.218, 0.068), Vector2(0.508, 0.086),
			Vector2(0.806, 0.213), Vector2(0.967, 0.457),
			Vector2(1.0, 0.718), Vector2(0.902, 1.037),
			Vector2(0.633, 1.218), Vector2(0.498, 1.184),
			Vector2(0.546, 1.026), Vector2(0.704, 0.89),
			Vector2(0.755, 0.646), Vector2(0.673, 0.445),
			Vector2(0.494, 0.291), Vector2(0.224, 0.194)
		])
		k.mat(RUST, 0.59, 0.71)
		k.extrude(shell, 1.218, 0.014, 24.0)
		for z: float in [-0.634, 0.634]:
			k.mat(BLUE, 0.51, 0.58)
			k.push(Vector3(0, 0, z))
			k.extrude(PackedVector2Array([
				Vector2(0.221, 0.116), Vector2(0.556, 0.142),
				Vector2(0.842, 0.287), Vector2(0.979, 0.549),
				Vector2(0.946, 0.886), Vector2(0.772, 1.139),
				Vector2(0.588, 1.28), Vector2(0.475, 1.213),
				Vector2(0.526, 0.947), Vector2(0.462, 0.627)
			]), 0.098, 0.012)
			k.pop()
			k.mat(IRON, 0.72, 0.49)
			_bar(k, Vector3(0.346, 0.205, z * 1.068), Vector3(0.799, 0.704, z * 1.068), 0.059, 0.033)
			k.mat(STEEL, 0.76, 0.5)
			for p: Vector2 in [Vector2(0.565, 0.311), Vector2(0.8, 0.503), Vector2(0.813, 0.846)]:
				_disc(k, Vector3(p.x, p.y, z * 1.077), Vector3.BACK, 0.031, 0.03, 8)
		k.mat(IRON, 0.78, 0.56)
		k.box(Vector3(0.169, 0.115, 1.339), 0.015, Vector3(0.267, 0.114, 0))
		for j: int in 6:
			if s < 0 and j == 4:
				continue
			k.mat(OXIDE if j % 3 == 0 else STEEL, 0.68, 0.61)
			k.push(Vector3(0, 0, -0.534 + j * 0.213))
			k.extrude(PackedVector2Array([
				Vector2(0.132, 0.0), Vector2(0.31, 0.049),
				Vector2(0.336, 0.175), Vector2(0.222, 0.158)
			]), 0.143, 0.007)
			k.pop()
		k.mat(IRON, 0.8, 0.45)
		_disc(k, Vector3(0.587, 1.14, 0), Vector3.BACK, 0.109, 1.37)
		k.mat(YELLOW, 0.53, 0.55)
		_disc(k, Vector3(0.587, 1.14, 0), Vector3.BACK, 0.063, 1.4, 12)
		for z: float in [-0.435, 0.435]:
			k.mat(BLUE, 0.58, 0.53)
			_bar(k, Vector3(0.587, 1.14, z), Vector3(0.118, 1.87, z), 0.156, 0.119, 0.018)
			_hydraulic(k, Vector3(0.832, 0.859, z), Vector3(0.254, 1.675, z), 0.063, IRON)
		k.pop()
	k.mat(BLUE, 0.56, 0.54)
	k.box(Vector3(0.769, 0.284, 1.105), 0.036, Vector3(0, 1.76, 0))
	k.mat(IRON, 0.75, 0.43)
	for z: float in [-0.529, 0.529]:
		k.box(Vector3(0.651, 0.405, 0.074), 0.023, Vector3(0, 1.912, z))
		for x: float in [-0.172, 0.172]:
			k.mat(BRIGHT, 0.83, 0.39)
			_disc(k, Vector3(x, 1.998, z), Vector3.BACK, 0.058, 0.11, 10)
			k.mat(IRON, 0.75, 0.43)
	for x: float in [-0.172, 0.172]:
		_sheave(k, Vector3(x, 2.033, 0), 0.167, 0.234)
		k.mat(STEEL, 0.79, 0.42)
		_disc(k, Vector3(x, 2.033, 0), Vector3.BACK, 0.043, 1.126, 12)
	k.mat(RUBBER, 0.04, 0.8)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.307, 1.853, -0.551), Vector3(0.464, 1.67, -0.589),
		Vector3(0.693, 1.374, -0.565), Vector3(0.719, 1.132, -0.45)
	]), 4), 0.024, 8)


static func _kranhaken(k: MeshKit) -> void:
	for z: float in [-0.083, 0.083]:
		_sheave(k, Vector3(0, 1.295, z), 0.272, 0.137)
	var cheek := PackedVector2Array([
		Vector2(-0.139, 0.825), Vector2(-0.302, 1.159),
		Vector2(-0.306, 1.394), Vector2(-0.237, 1.534),
		Vector2(-0.109, 1.6), Vector2(0.109, 1.6),
		Vector2(0.237, 1.534), Vector2(0.306, 1.394),
		Vector2(0.302, 1.159), Vector2(0.139, 0.825)
	])
	for s: float in [-1, 1]:
		k.mat(YELLOW, 0.57, 0.58)
		k.push(Vector3(0, 0, s * 0.168)).extrude(cheek, 0.044, 0.009).pop()
		k.mat(OXIDE, 0.6, 0.7)
		_disc(k, Vector3(0, 1.293, s * 0.185), Vector3.BACK, 0.157, 0.023)
		k.mat(STEEL, 0.81, 0.39)
		_disc(k, Vector3(0, 1.293, s * 0.194), Vector3.BACK, 0.11, 0.012)
		k.mat(IRON, 0.8, 0.4)
		_disc(k, Vector3(0, 1.293, s * 0.198), Vector3.BACK, 0.067, 0.004, 6)
		for x: float in [-0.193, 0.193]:
			k.mat(IRON, 0.79, 0.46)
			k.bolt(Vector3(x, 1.459, s * 0.19), Vector3(0, 0, s), 0.021)
			k.bolt(Vector3(x * 0.71, 1.02, s * 0.19), Vector3(0, 0, s), 0.021)
		k.mat(BLACK, 0.19, 0.66)
		k.push(Vector3(0, 1.105, s * 0.192))
		k.extrude(PackedVector2Array([
			Vector2(-0.167, -0.062), Vector2(-0.123, 0.014),
			Vector2(0.167, 0.014), Vector2(0.123, -0.062)
		]), 0.005, 0.001)
		k.pop()
	k.mat(IRON, 0.8, 0.43)
	_disc(k, Vector3(0, 0.899, 0), Vector3.BACK, 0.092, 0.375)
	_disc(k, Vector3(0, 0.728, 0), Vector3.UP, 0.112, 0.298)
	k.mat(STEEL, 0.75, 0.47)
	_disc(k, Vector3(0, 0.763, 0), Vector3.UP, 0.145, 0.111, 12)
	k.mat(OXIDE, 0.57, 0.69)
	_disc(k, Vector3(0, 0.676, 0), Vector3.UP, 0.136, 0.05, 16)
	k.mat(Color("645345"), 0.79, 0.52)
	_disc(k, Vector3(0, 0.496, 0), Vector3.UP, 0.099, 0.313, 16)
	for s: float in [-1, 1]:
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(s, 1, 1))
		var hook := PackedVector2Array([
			Vector2(-0.041, 0.566), Vector2(0.087, 0.566),
			Vector2(0.094, 0.392), Vector2(0.074, 0.278),
			Vector2(0.09, 0.195), Vector2(0.138, 0.157),
			Vector2(0.192, 0.152), Vector2(0.239, 0.184),
			Vector2(0.269, 0.254), Vector2(0.264, 0.346),
			Vector2(0.279, 0.422), Vector2(0.313, 0.394),
			Vector2(0.346, 0.313), Vector2(0.35, 0.203),
			Vector2(0.318, 0.108), Vector2(0.244, 0.033),
			Vector2(0.154, 0), Vector2(0.06, 0.012),
			Vector2(-0.023, 0.084), Vector2(-0.061, 0.191),
			Vector2(-0.052, 0.353)
		])
		k.mat(Color("766047"), 0.77, 0.52)
		k.extrude(hook, 0.177 if s > 0 else 0.171, 0.022, 46.0)
		k.mat(YELLOW, 0.56, 0.59)
		k.push(Vector3(0, 0, -0.09))
		k.extrude(PackedVector2Array([
			Vector2(0.023, 0.357), Vector2(0.052, 0.346),
			Vector2(0.045, 0.229), Vector2(0.081, 0.127),
			Vector2(0.157, 0.081), Vector2(0.219, 0.089),
			Vector2(0.181, 0.053), Vector2(0.106, 0.052),
			Vector2(0.037, 0.105), Vector2(0.008, 0.198)
		]), 0.009, 0.002)
		k.pop()
		k.mat(STEEL, 0.76, 0.43)
		_rod(k, Vector3(0.076, 0.48, 0), Vector3(0.268, 0.328 if s > 0 else 0.295, 0), 0.014, 8)
		_disc(k, Vector3(0.072, 0.477, 0), Vector3.BACK, 0.027, 0.191, 8)
		k.pop()


static func _tankrahmen(k: MeshKit) -> void:
	for sy: float in [-1, 1]:
		for sz: float in [-1, 1]:
			k.mat(GREEN, 0.61, 0.56)
			k.box(Vector3(4.13, 0.122, 0.108), 0.009, Vector3(0, sy * 0.883, sz * 0.889))
			for sx: float in [-1, 1]:
				k.mat(IRON, 0.77, 0.49)
				k.box(Vector3(0.171, 0.162, 0.16), 0.019, Vector3(sx * 2.0145, sy * 0.869, sz * 0.87))
				k.mat(BLACK, 0.25, 0.83)
				k.box(Vector3(0.081, 0.041, 0.008), 0.004, Vector3(sx * 2.0145, sy * 0.869, sz * 0.948))
				k.mat(GREEN, 0.63, 0.57)
				_bar(k, Vector3(sx * 1.994, sy * 0.409, sz * 0.882), Vector3(sx * 1.55, sy * 0.874, sz * 0.882), 0.072, 0.076)
	for sx: float in [-1, 1]:
		for s: float in [-1, 1]:
			k.mat(GREEN, 0.62, 0.54)
			k.box(Vector3(0.118, 1.726, 0.113), 0.009, Vector3(sx * 2.011, 0, s * 0.887))
			k.box(Vector3(0.117, 0.12, 1.75), 0.008, Vector3(sx * 2.011, s * 0.881, 0))
	k.push(Vector3(-0.147, -0.036, 0), Vector3(0, 0, -90))
	k.mat(Color("627762"), 0.57, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.817), Vector2(0.257, -1.795),
		Vector2(0.475, -1.726), Vector2(0.643, -1.592),
		Vector2(0.728, -1.429), Vector2(0.754, -1.285),
		Vector2(0.754, 1.264), Vector2(0.735, 1.397),
		Vector2(0.657, 1.536), Vector2(0.49, 1.67),
		Vector2(0.254, 1.746), Vector2(0, 1.775)
	]), 24, 38.0)
	for y: float in [-1.295, -0.482, 0.486, 1.28]:
		k.mat(IRON, 0.74, 0.46)
		k.push(Vector3(0, y, 0))
		k.lathe(PackedVector2Array([
			Vector2(0.747, -0.046), Vector2(0.774, -0.044),
			Vector2(0.782, -0.031), Vector2(0.782, 0.031),
			Vector2(0.774, 0.044), Vector2(0.747, 0.046)
		]), 24)
		k.pop()
	k.pop()
	for x: float in [-1.442, -0.629, 0.339, 1.133]:
		k.mat(GREEN, 0.56, 0.6)
		k.box(Vector3(0.105, 0.127, 1.75), 0.008, Vector3(x, -0.858, 0))
		for s: float in [-1, 1]:
			_bar(k, Vector3(x, -0.827, s * 0.648), Vector3(x, -0.459, s * 0.604), 0.108, 0.118)
	k.mat(GREEN, 0.62, 0.52)
	k.box(Vector3(0.372, 1.315, 1.226), 0.027, Vector3(1.784, -0.087, 0.025))
	k.mat(DARK, 0.67, 0.52)
	k.box(Vector3(0.049, 1.171, 1.094), 0.016, Vector3(1.967, -0.087, 0.025))
	for y: float in [-0.548, 0.374]:
		k.mat(STEEL, 0.73, 0.44)
		_rod(k, Vector3(2.008, y, -0.436), Vector3(2.008, y, 0.467), 0.034, 12)
	for z: float in [-0.285, 0.282]:
		k.mat(STEEL, 0.78, 0.42)
		_rod(k, Vector3(2.009, -0.55, z), Vector3(2.009, 0.389, z), 0.036)
		k.mat(GREEN, 0.62, 0.56)
		_disc(k, Vector3(2.023, 0.104, z), Vector3.RIGHT, 0.104, 0.102)
		k.mat(WINE if z < 0 else YELLOW, 0.54, 0.58)
		k.push_dir(Vector3(2.077, 0.104, z), Vector3.RIGHT)
		k.torus(0.114, 0.015, 16, 6)
		for a: int in 3:
			k.push(Vector3.ZERO, Vector3(0, a * 60, 0)).box(Vector3(0.22, 0.019, 0.018), 0.003).pop()
		k.pop()
		k.mat(BRIGHT, 0.78, 0.42)
		_disc(k, Vector3(2.048, -0.329, z), Vector3.RIGHT, 0.079, 0.093, 12)
		k.mat(BLACK, 0.04, 0.87)
		_disc(k, Vector3(2.094, -0.329, z), Vector3.RIGHT, 0.052, 0.012, 12)
	k.mat(GREEN, 0.65, 0.55)
	k.box(Vector3(0.631, 0.656, 0.115), 0.018, Vector3(1.564, -0.085, -0.749))
	k.push_dir(Vector3(1.568, -0.08, -0.841), Vector3.FORWARD)
	for s: float in [-1, 1]:
		k.mat(STEEL, 0.72, 0.46)
		_disc(k, Vector3(0, s * 0.081, 0), Vector3.UP, 0.291, 0.026, 20)
	k.mat(RUBBER, 0.04, 0.82)
	for j: int in 4:
		k.push(Vector3(0, -0.057 + j * 0.038, 0)).torus(0.232, 0.022, 20, 6).pop()
	k.mat(YELLOW, 0.55, 0.52)
	_disc(k, Vector3(0, 0.096, 0), Vector3.UP, 0.085, 0.033, 12)
	k.pop()
	k.mat(RUBBER, 0.04, 0.8)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(1.791, -0.079, -0.85), Vector3(1.851, -0.306, -0.855),
		Vector3(1.667, -0.577, -0.854), Vector3(1.368, -0.594, -0.83),
		Vector3(1.275, -0.386, -0.782)
	]), 3), 0.022, 8)
	for s: float in [-1, 1]:
		k.mat(IRON, 0.61, 0.57)
		k.box(Vector3(1.086, 0.427, 0.03), 0.009, Vector3(-0.43, 0.042, s * 0.757))
		for j: int in 2:
			k.push(Vector3(-0.685 + j * 0.511, 0.042, s * 0.781), Vector3(0, 0, 45))
			k.mat(CREAM if j == 0 else Color("b3463e"), 0.18, 0.62)
			k.box(Vector3(0.286, 0.286, 0.018), 0.004)
			k.mat(BLACK, 0.2, 0.63)
			k.push(Vector3(0, 0, s * 0.011))
			k.frame(MeshKit.round_rect(0.261, 0.261, 0.008, 1), MeshKit.round_rect(0.242, 0.242, 0.004, 1), 0.005)
			k.pop()
			k.pop()
	k.mat(IRON, 0.68, 0.53)
	_disc(k, Vector3(-0.26, 0.755, 0), Vector3.UP, 0.255, 0.112, 20)
	k.mat(GREEN, 0.54, 0.56)
	_disc(k, Vector3(-0.26, 0.827, 0), Vector3.UP, 0.269, 0.049, 20)
	k.mat(STEEL, 0.8, 0.41)
	for j: int in 8:
		var p := Vector2.from_angle(TAU * j / 8.0) * 0.215
		k.bolt(Vector3(-0.26 + p.x, 0.8515, p.y), Vector3.UP, 0.017)


static func _giesspfanne(k: MeshKit) -> void:
	k.mat(Color("894333"), 0.59, 0.71)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.033), Vector2(0.612, 0.033),
		Vector2(0.686, 0.073), Vector2(0.727, 0.167),
		Vector2(0.774, 0.655), Vector2(0.858, 1.487),
		Vector2(0.925, 2.071), Vector2(0.927, 2.153),
		Vector2(0.861, 2.153), Vector2(0.843, 2.054),
		Vector2(0.662, 0.257), Vector2(0.62, 0.168),
		Vector2(0, 0.168)
	]), 28, 35.0)
	k.mat(Color("44362e"), 0.14, 0.95)
	k.lathe(PackedVector2Array([
		Vector2(0.855, 2.157), Vector2(0.811, 2.148),
		Vector2(0.788, 2.088), Vector2(0.612, 0.345),
		Vector2(0.56, 0.271), Vector2(0, 0.271)
	]), 28, 27.0)
	k.mat(Color("a45a3d"), 0.66, 0.62)
	k.lathe(PackedVector2Array([
		Vector2(0.911, 2.017), Vector2(0.968, 2.031),
		Vector2(0.99, 2.084), Vector2(0.99, 2.154),
		Vector2(0.969, 2.2), Vector2(0.823, 2.2),
		Vector2(0.804, 2.16), Vector2(0.82, 2.123)
	]), 28, 30.0)
	k.mat(OXIDE, 0.7, 0.68)
	k.lathe(PackedVector2Array([
		Vector2(0.661, 0), Vector2(0.744, 0),
		Vector2(0.765, 0.035), Vector2(0.77, 0.155),
		Vector2(0.722, 0.196), Vector2(0.69, 0.143),
		Vector2(0.661, 0)
	]), 24)
	for y: float in [0.535, 1.512, 1.91]:
		var r := 0.713 + 0.1 * y
		k.mat(Color("71392d"), 0.67, 0.65)
		k.push(Vector3(0, y, 0))
		k.lathe(PackedVector2Array([
			Vector2(r - 0.007, -0.062), Vector2(r + 0.037, -0.062),
			Vector2(r + 0.045, -0.045), Vector2(r + 0.055, 0.046),
			Vector2(r + 0.049, 0.065), Vector2(r + 0.002, 0.065)
		]), 28)
		k.pop()
		for j: int in 24:
			var a := TAU * j / 24.0
			var n := Vector3(cos(a), 0, sin(a))
			k.mat(Color("a76548") if j % 5 == 0 else Color("704535"), 0.72, 0.58)
			k.push_dir(n * (r + 0.045) + Vector3(0, y, 0), n)
			k.ellipsoid(Vector3(0.03, 0.019, 0.03), 8, 4)
			k.pop()
	for j: int in 8:
		var a := j * 45.0 + 22.5
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		k.mat(RUST, 0.6, 0.69)
		_bar(k, Vector3(0, 0.192, 0.736), Vector3(0, 2.041, 0.921), 0.068, 0.041)
		k.pop()
	for s: float in [-1, 1]:
		k.push(Vector3(s * 0.85, 1.26, 0), Vector3(0, s * 90, 0))
		k.mat(OXIDE, 0.65, 0.68)
		k.extrude(PackedVector2Array([
			Vector2(-0.203, -0.411), Vector2(0.203, -0.411),
			Vector2(0.264, -0.248), Vector2(0.261, 0.377),
			Vector2(0.164, 0.509), Vector2(-0.164, 0.509),
			Vector2(-0.261, 0.377), Vector2(-0.264, -0.248)
		]), 0.136, 0.019)
		k.mat(Color("aa5b38"), 0.7, 0.58)
		_disc(k, Vector3(0, 0, 0.074), Vector3.BACK, 0.211, 0.105, 20)
		k.mat(Color("766459"), 0.83, 0.44)
		_disc(k, Vector3(0, 0, 0.156), Vector3.BACK, 0.142, 0.188, 20)
		k.mat(IRON, 0.81, 0.5)
		_disc(k, Vector3(0, 0, 0.228), Vector3.BACK, 0.166, 0.044, 16)
		k.mat(BRIGHT, 0.72, 0.52)
		for x: float in [-0.157, 0.157]:
			for y: float in [-0.285, 0.319]:
				k.bolt(Vector3(x, y, 0.068), Vector3.BACK, 0.029)
		k.pop()
	k.mat(Color("4a3027"), 0.28, 0.9)
	k.tube(PackedVector3Array([
		Vector3(-0.118, 2.19, -0.971), Vector3(-0.106, 2.116, -0.984),
		Vector3(-0.139, 2.068, -0.974), Vector3(-0.127, 2.01, -0.919),
		Vector3(-0.164, 1.968, -0.902)
	]), 0.009, 6)


static func _schlauchbuendel(k: MeshKit) -> void:
	var colors: Array[Color] = [Color("25292b"), Color("38372e"), Color("1b2527")]
	var bands: Array[Color] = [WINE, YELLOW, GREEN]
	for i: int in 3:
		var x := (i - 1) * 0.225
		var drop := 0.263 + i * 0.024
		var path := PackedVector3Array([
			Vector3(x, 0.12, -1.114),
			Vector3(x, 0.115, -0.946),
			Vector3(x + 0.016, 0.03, -0.662),
			Vector3(x + 0.021, -drop * 0.43, -0.301),
			Vector3(x - 0.006, -drop * 0.59, 0.025),
			Vector3(x - 0.015, -drop * 0.45, 0.353),
			Vector3(x - 0.012, -0.006, 0.673),
			Vector3(x, 0.104, 0.952),
			Vector3(x, 0.12, 1.114)
		])
		k.mat(colors[i], 0.03, 0.83)
		k.tube(MeshKit.smooth_points(path, 4), 0.087, 12)
		for s: float in [-1, 1]:
			k.push_dir(Vector3(x, 0.12, s * 1.102), Vector3(0, 0, s))
			k.mat(IRON, 0.74, 0.48)
			k.lathe(PackedVector2Array([
				Vector2(0.081, -0.125), Vector2(0.095, -0.111),
				Vector2(0.1, -0.083), Vector2(0.1, 0.014),
				Vector2(0.087, 0.036), Vector2(0.086, 0.074),
				Vector2(0.101, 0.082), Vector2(0.101, 0.13),
				Vector2(0.093, 0.139), Vector2(0.078, 0.139),
				Vector2(0.078, -0.125)
			]), 12)
			k.mat(bands[i], 0.41, 0.55)
			_disc(k, Vector3(0, -0.043, 0), Vector3.UP, 0.103, 0.045, 12)
			k.mat(BRIGHT, 0.82, 0.38)
			k.push(Vector3(0, 0.114, 0))
			k.lathe(PackedVector2Array([
				Vector2(0.071, -0.018), Vector2(0.108, -0.018),
				Vector2(0.108, 0.032), Vector2(0.093, 0.039),
				Vector2(0.093, 0.076), Vector2(0.085, 0.084),
				Vector2(0.064, 0.084), Vector2(0.064, -0.018),
				Vector2(0.071, -0.018)
			]), 12, 24.0)
			k.pop()
			k.mat(BLACK, 0.04, 0.91)
			_disc(k, Vector3(0, 0.139, 0), Vector3.UP, 0.0645, 0.009, 12)
			k.mat(STEEL, 0.78, 0.42)
			for j: int in 3:
				k.push(Vector3.ZERO, Vector3(0, j * 120, 0))
				k.box(Vector3(0.037, 0.058, 0.027), 0.004, Vector3(0, 0.111, 0.101))
				k.pop()
			k.pop()
	for s: float in [-1, 1]:
		k.push(Vector3(0, -0.078, s * 0.464), Vector3(-s * 20, 0, 0))
		k.mat(Color("75694f"), 0.23, 0.71)
		k.frame(MeshKit.round_rect(0.674, 0.267, 0.113, 3), MeshKit.round_rect(0.647, 0.236, 0.103, 3), 0.074)
		k.mat(STEEL, 0.72, 0.47)
		k.box(Vector3(0.115, 0.033, 0.093), 0.006, Vector3(0.087, 0.134, 0))
		k.mat(DARK, 0.72, 0.53)
		for x: float in [0.053, 0.121]:
			k.bolt(Vector3(x, 0.15, 0), Vector3.UP, 0.009)
		k.pop()


static func _schaltpult(k: MeshKit) -> void:
	k.mat(IRON, 0.69, 0.52)
	k.box(Vector3(0.864, 0.094, 0.477), 0.017, Vector3(0, 0.047, 0))
	k.mat(GREEN, 0.51, 0.58)
	k.box(Vector3(0.689, 0.611, 0.363), 0.028, Vector3(0, 0.374, 0.028))
	k.mat(DARK, 0.69, 0.54)
	k.box(Vector3(0.575, 0.493, 0.024), 0.009, Vector3(0, 0.361, -0.155))
	k.mat(PALE, 0.47, 0.61)
	k.box(Vector3(0.544, 0.467, 0.024), 0.011, Vector3(0, 0.361, -0.172))
	k.mat(IRON, 0.69, 0.49)
	for j: int in 6:
		k.box(Vector3(0.327, 0.017, 0.016), 0.003, Vector3(-0.046, 0.206 + j * 0.041, -0.186))
	k.mat(BRIGHT, 0.77, 0.43)
	for x: float in [-0.231, 0.231]:
		for y: float in [0.166, 0.553]:
			k.bolt(Vector3(x, y, -0.184), Vector3.FORWARD, 0.012)
	k.mat(IRON, 0.72, 0.46)
	k.tube(PackedVector3Array([
		Vector3(0.159, 0.489, -0.184), Vector3(0.159, 0.489, -0.222),
		Vector3(0.159, 0.376, -0.222), Vector3(0.159, 0.376, -0.184)
	]), 0.012, 8)
	k.mat(GREEN, 0.54, 0.55)
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.229, 0.612), Vector2(0.216, 0.612),
		Vector2(0.248, 0.68), Vector2(0.248, 0.748),
		Vector2(0.098, 0.82), Vector2(0.054, 1.067),
		Vector2(0.019, 1.1), Vector2(-0.225, 1.1)
	]), 0.9, 0.018)
	k.pop()
	k.push(Vector3(0, 0.943, -0.077), Vector3(-10, 0, 0))
	k.mat(IRON, 0.76, 0.45)
	k.box(Vector3(0.813, 0.267, 0.034), 0.012)
	k.mat(CREAM, 0.38, 0.59)
	k.box(Vector3(0.783, 0.243, 0.014), 0.005, Vector3(0, 0, -0.021))
	k.mat(DARK, 0.72, 0.42)
	_disc(k, Vector3(-0.153, 0, -0.037), Vector3.FORWARD, 0.118, 0.039, 24)
	k.mat(STEEL, 0.8, 0.36)
	k.push_dir(Vector3(-0.153, 0, -0.057), Vector3.FORWARD)
	k.torus(0.1, 0.009, 24, 6)
	k.pop()
	k.mat(Color("174b37"), 0.24, 0.21, 0.38)
	k.push(Vector3(-0.153, 0, -0.056)).ellipsoid(Vector3(0.094, 0.094, 0.013), 20, 8).pop()
	k.mat(Color("77de92"), 0.07, 0.29, 0.84)
	k.tube(PackedVector3Array([
		Vector3(-0.222, -0.009, -0.067),
		Vector3(-0.192, -0.009, -0.069),
		Vector3(-0.179, 0.018, -0.07),
		Vector3(-0.162, -0.036, -0.07),
		Vector3(-0.147, 0.038, -0.07),
		Vector3(-0.132, -0.002, -0.07),
		Vector3(-0.093, -0.002, -0.068)
	]), 0.0027, 5)
	k.mat(IRON, 0.63, 0.53)
	k.box(Vector3(0.284, 0.187, 0.013), 0.005, Vector3(0.185, 0, -0.033))
	for j: int in 4:
		var x := 0.085 + j * 0.066
		k.mat(BLACK, 0.53, 0.53)
		_disc(k, Vector3(x, 0.045, -0.044), Vector3.BACK, 0.022, 0.014, 12)
		k.mat(Color("75d59b") if j == 0 else Color("954c35"), 0.12, 0.32, 0.65 if j == 0 else 0.0)
		_disc(k, Vector3(x, 0.045, -0.055), Vector3.BACK, 0.015, 0.012, 12)
		k.mat(STEEL, 0.75, 0.44)
		_disc(k, Vector3(x, -0.038, -0.043), Vector3.BACK, 0.021, 0.015, 10)
		k.mat(DARK, 0.48, 0.54)
		_rod(k, Vector3(x, -0.038, -0.05), Vector3(x, -0.018 if j % 2 == 0 else -0.059, -0.082), 0.006, 8)
	k.mat(BRIGHT, 0.8, 0.42)
	for x: float in [-0.365, 0.365]:
		for y: float in [-0.096, 0.096]:
			k.bolt(Vector3(x, y, -0.028), Vector3.FORWARD, 0.009)
	k.pop()
	k.push(Vector3(0, 0.785, -0.171), Vector3(25.6, 0, 0))
	k.mat(IRON, 0.66, 0.49)
	k.box(Vector3(0.831, 0.025, 0.173), 0.008)
	for j: int in 3:
		var x := -0.303 + j * 0.141
		k.mat(BLACK, 0.04, 0.8)
		k.box(Vector3(0.079, 0.015, 0.132), 0.006, Vector3(x, 0.015, 0))
		k.mat(STEEL, 0.72, 0.43)
		_disc(k, Vector3(x, 0.029, 0), Vector3.RIGHT, 0.032, 0.063, 12)
		var tip := Vector3(x, 0.129, -0.043 + j * 0.034)
		k.mat(BRIGHT, 0.85, 0.32)
		_rod(k, Vector3(x, 0.03, 0), tip, 0.009, 8)
		k.mat(WINE if j == 2 else RUBBER, 0.12, 0.65)
		k.push(tip).ellipsoid(Vector3(0.026, 0.041, 0.026), 12, 6).pop()
	k.mat(YELLOW, 0.46, 0.54)
	_disc(k, Vector3(0.246, 0.02, 0), Vector3.UP, 0.076, 0.025, 20)
	k.mat(BLACK, 0.34, 0.62)
	_disc(k, Vector3(0.246, 0.045, 0), Vector3.UP, 0.039, 0.04, 16)
	k.mat(Color("ba362b"), 0.25, 0.41)
	k.push(Vector3(0.246, 0.071, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, -0.018), Vector2(0.045, -0.018),
		Vector2(0.063, -0.009), Vector2(0.067, 0.011),
		Vector2(0.059, 0.025), Vector2(0.046, 0.03),
		Vector2(0, 0.03)
	]), 20)
	k.pop()
	k.pop()
	for s: float in [-1, 1]:
		k.mat(STEEL, 0.77, 0.43)
		k.tube(PackedVector3Array([
			Vector3(s * 0.351, 0.664, 0.147),
			Vector3(s * 0.412, 0.535, 0.147),
			Vector3(s * 0.412, 0.28, 0.147),
			Vector3(s * 0.339, 0.244, 0.147)
		]), 0.018, 8)

extends RefCounted

## Ladehof der Haendlerschiffe. Meter, +Y oben, -Z Kundenseite.

const STAHL := Color("697779")
const HELL := Color("adb7b3")
const EISEN := Color("394548")
const DUNKEL := Color("252e30")
const GUMMI := Color("202527")
const GRUEN := Color("286052")
const GRUEN_H := Color("44806a")
const ROT := Color("a34732")
const GELB := Color("d5a33b")
const ORANGE := Color("e7772e")
const CREME := Color("e7d6ac")
const MESSING := Color("b48b50")
const KUPFER := Color("b56d47")
const LICHT := Color("ffe6ac")
const MINT := Color("79e2b0")
const F := Vector3.FORWARD
const U := Vector3.UP
const R := Vector3.RIGHT
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return [
		"hl_containergestell",
		"hl_schrottpresse",
		"hl_schrottwuerfel",
		"hl_grosses_schild",
		"hl_gittersteg",
		"hl_lichterkette",
		"hl_sackkarre",
		"hl_palettenboden",
		"hl_reklamefigur",
		"hl_klappladen",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"hl_containergestell": _containergestell(k)
		"hl_schrottpresse": _schrottpresse(k)
		"hl_schrottwuerfel": _schrottwuerfel(k)
		"hl_grosses_schild": _grosses_schild(k)
		"hl_gittersteg": _gittersteg(k)
		"hl_lichterkette": _lichterkette(k)
		"hl_sackkarre": _sackkarre(k)
		"hl_palettenboden": _palettenboden(k)
		"hl_reklamefigur": _reklamefigur(k)
		"hl_klappladen": _klappladen(k)
	return k.recenter()


# Gemeinsame Beschlaege

static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel: float = 0.006) -> void:
	k.mat(c, 0.43, 0.53).box(size, bevel, p)


static func _c(k: MeshKit, c: Color, p: Vector3, axis: Vector3, radius: float, length: float, sides: int = 12, bevel: float = 0.002) -> void:
	k.mat(c, 0.56, 0.42).push_dir(p, axis)
	k.cyl(radius, length, sides, bevel).pop()


static func _rod(k: MeshKit, c: Color, a: Vector3, b: Vector3, radius: float, sides: int = 8) -> void:
	k.mat(c, 0.51, 0.46).tube(PackedVector3Array([a, b]), radius, sides)


static func _hose(k: MeshKit, c: Color, points: PackedVector3Array, radius: float, sides: int = 8, sub: int = 3) -> void:
	k.mat(c, 0.12, 0.69).tube(MeshKit.smooth_points(points, sub), radius, sides)


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, radius: float = 0.012) -> void:
	k.mat(HELL, 0.81, 0.36).bolt(p - axis.normalized() * radius * 0.22, axis, radius)


static func _text(k: MeshKit, p: Vector3, word: String, height: float, c: Color = CREME, glow: float = 0.0) -> void:
	k.mat(c, 0.06, 0.61, glow).push(p, Vector3(0, 180, 0))
	k.label(word, height).pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, radius: float, wire: float, segments: int = 16, sides: int = 6) -> void:
	k.mat(c, 0.61, 0.39).push_dir(p, axis)
	k.torus(radius, wire, segments, sides).pop()


static func _oval(k: MeshKit, c: Color, p: Vector3, radii: Vector3, sides: int = 12, rings: int = 7) -> void:
	k.mat(c, 0.35, 0.47).push(p)
	k.ellipsoid(radii, sides, rings).pop()


static func _plate(k: MeshKit, c: Color, p: Vector3, w: float, h: float, depth: float, radius: float) -> void:
	k.mat(c, 0.42, 0.5).push(p)
	k.extrude(MeshKit.round_rect(w, h, radius, 2), depth, minf(depth * 0.22, 0.006)).pop()


static func _rim(k: MeshKit, c: Color, p: Vector3, w: float, h: float, width: float, depth: float, radius: float) -> void:
	k.mat(c, 0.58, 0.44).push(p)
	k.frame(
		MeshKit.round_rect(w, h, radius, 3),
		MeshKit.round_rect(w - width * 2.0, h - width * 2.0, maxf(0.002, radius - width), 3),
		depth
	).pop()


static func _band(k: MeshKit, c: Color, a: Vector3, b: Vector3, width: float, thick: float) -> void:
	# Flachband mit Breite in lokaler X-Richtung.
	k.mat(c, 0.08, 0.8).push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(width, a.distance_to(b) + 0.002, thick), minf(0.0015, thick * 0.2)).pop()


static func _socket(k: MeshKit, p: Vector3) -> void:
	# p liegt auf dem Gehaeuse. Die Buchse endet bei p + 0.05 U.
	_c(k, EISEN, p + U * 0.009, U, 0.064, 0.022, 8)
	_c(k, GELB, p + U * 0.029, U, 0.05, 0.024, 16)
	k.mat(GUMMI, 0.08, 0.67).push(p)
	k.lathe(PackedVector2Array([
		Vector2(0.043, 0.038), Vector2(0.043, 0.047),
		Vector2(0.04, 0.05), Vector2(0.028, 0.05),
		Vector2(0.026, 0.047), Vector2(0.026, 0.039),
		Vector2(0.043, 0.038),
	]), 16).pop()


static func _stripes(k: MeshKit, p: Vector3, count: int, step: float, height: float) -> void:
	k.push(p)
	for i: int in range(count):
		var x := (float(i) - float(count - 1) * 0.5) * step
		var h := height * 0.5
		k.mat(DUNKEL, 0.18, 0.66).push(Vector3(x, 0, 0))
		k.extrude(PackedVector2Array([
			Vector2(-step * 0.42, -h), Vector2(step * 0.04, -h),
			Vector2(step * 0.42, h), Vector2(-step * 0.04, h),
		]), 0.006, 0.0007).pop()
	k.pop()


# 3.00 x 1.80 x 1.80
# Die vier Anschlaege lassen 2.40 x 1.20 frei.
# Rollenoberkante -0.60, hinterer Anschlag +0.60.

static func _containergestell(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_b(k, GRUEN, Vector3(s * 1.39, 0, t * 0.79), Vector3(0.18, 1.68, 0.18), 0.022)
			for y: float in [-0.79, 0.79]:
				_b(k, EISEN, Vector3(s * 1.39, y, t * 0.79), Vector3(0.22, 0.22, 0.22), 0.022)
				_b(k, STAHL, Vector3(s * 1.39, y, t * 0.79), Vector3(0.18, 0.235, 0.15), 0.012) if false else _b(k, STAHL, Vector3(s * 1.39, y, t * 0.79), Vector3(0.19, 0.19, 0.215), 0.012)
			_b(k, GRUEN, Vector3(0, s * 0.81, t * 0.79), Vector3(2.68, 0.15, 0.15), 0.016)
			_b(k, STAHL, Vector3(s * 1.39, t * 0.81, 0), Vector3(0.16, 0.15, 1.5), 0.013)

		# Laengsversteifung ausserhalb der Ladekontur.
		_rod(k, HELL, Vector3(s * 1.4, -0.68, -0.73), Vector3(s * 1.4, 0.69, 0.73), 0.034, 10)
		_rod(k, EISEN, Vector3(s * 1.4, 0.68, -0.73), Vector3(s * 1.4, -0.69, 0.73), 0.026, 10)
		_c(k, GELB, Vector3(s * 1.4, 0, 0), R, 0.069, 0.094, 12)
		_b(k, EISEN, Vector3(s * 1.255, -0.702, 0), Vector3(0.11, 0.155, 1.61), 0.012)
		_b(k, HELL, Vector3(s * 1.226, 0, 0.681), Vector3(0.052, 1.28, 0.162), 0.01)
		_b(k, GRUEN_H, Vector3(s * 1.31, 0, 0.73), Vector3(0.16, 1.32, 0.09), 0.008)
		for y: float in [-0.64, 0.64]:
			_b(k, EISEN, Vector3(s * 1.33, y, -0.735), Vector3(0.2, 0.17, 0.19), 0.015)
			# Zweiteilige orange Klaue, seitlicher und waagerechter Backen.
			_b(k, ORANGE, Vector3(s * 1.253, y, -0.658), Vector3(0.106, 0.26, 0.245), 0.018)
			var sy := signf(y)
			_b(k, ORANGE, Vector3(s * 1.15, sy * 0.649, -0.654), Vector3(0.24, 0.098, 0.218), 0.016)
			_b(k, GUMMI, Vector3(s * 1.147, sy * 0.613, -0.65), Vector3(0.193, 0.026, 0.18), 0.004)
			_c(k, EISEN, Vector3(s * 1.28, y, -0.797), F, 0.058, 0.064, 12)
			_bolt(k, Vector3(s * 1.28, y, -0.829), F, 0.026)
			_b(k, CREME, Vector3(s * 1.397, y * 0.59, -0.883), Vector3(0.115, 0.039, 0.012), 0.002)

	# Rollen in einzeln austauschbaren Huelsen.
	for i: int in range(7):
		var z := -0.57 + i * 0.19
		_rod(k, EISEN, Vector3(-1.28, -0.665, z), Vector3(1.28, -0.665, z), 0.032, 10)
		for s: float in [-1.0, 1.0]:
			_c(k, STAHL if i != 4 else GRUEN_H, Vector3(s * 0.62, -0.665, z), R, 0.065, 1.13, 12, 0.005)
			_c(k, GUMMI, Vector3(s * 1.115, -0.665, z), R, 0.065, 0.081, 12, 0.003)

	_b(k, EISEN, Vector3(0, -0.745, 0), Vector3(0.105, 0.12, 1.52), 0.008)
	_b(k, GRUEN, Vector3(0, 0.682, 0.705), Vector3(2.55, 0.13, 0.17), 0.012)
	_b(k, GUMMI, Vector3(0, 0.665, 0.621), Vector3(2.35, 0.091, 0.042), 0.006)
	_rod(k, STAHL, Vector3(-1.3, -0.71, 0.79), Vector3(1.3, 0.71, 0.79), 0.032)
	_rod(k, STAHL, Vector3(1.3, -0.71, 0.82), Vector3(-1.3, 0.71, 0.82), 0.032)
	_plate(k, CREME, Vector3(-0.74, 0.798, -0.871), 0.73, 0.157, 0.029, 0.022)
	_text(k, Vector3(-0.74, 0.798, -0.891), "FRACHT 04", 0.069, GRUEN)
	# Frachtbriefhaken unter der oberen Traverse.
	_b(k, MESSING, Vector3(-0.265, 0.793, -0.862), Vector3(0.075, 0.111, 0.046), 0.008)
	_hose(k, HELL, PackedVector3Array([
		Vector3(-0.265, 0.808, -0.87), Vector3(-0.265, 0.752, -0.883),
		Vector3(-0.265, 0.689, -0.878), Vector3(-0.265, 0.67, -0.841),
		Vector3(-0.265, 0.701, -0.816),
	]), 0.011, 8)
	for x: float in [0.87, 1.08]:
		_b(k, GELB, Vector3(x, 0.81, -0.869), Vector3(0.101, 0.122, 0.015), 0.003)


# 2.20 x 2.40 x 1.80
# Kammer x +/-0.60, y -0.65 bis +0.25, z -0.70 bis +0.50.

static func _schrottpresse(k: MeshKit) -> void:
	_b(k, EISEN, Vector3(0, -1.047, 0.04), Vector3(2.2, 0.306, 1.72), 0.043)
	_b(k, ROT, Vector3(0, -0.79, 0.064), Vector3(2.09, 0.258, 1.61), 0.026)
	_b(k, STAHL, Vector3(0, -0.688, -0.08), Vector3(1.32, 0.076, 1.3), 0.009)
	_b(k, EISEN, Vector3(0, -0.181, 0.677), Vector3(1.41, 1.05, 0.354), 0.019)
	for i: int in range(7):
		var x := -0.51 + 0.17 * i
		_b(k, STAHL, Vector3(x, -0.19, 0.505), Vector3(0.137, 0.88, 0.02), 0.006)
		_b(k, DUNKEL, Vector3(x, -0.189, 0.493), Vector3(0.017, 0.695, 0.006), 0.002)

	for s: float in [-1.0, 1.0]:
		var x := s * 0.827
		_b(k, ROT, Vector3(x, -0.149, 0.045), Vector3(0.454, 1.397, 1.54), 0.031)
		_b(k, EISEN, Vector3(s * 0.663, -0.175, -0.108), Vector3(0.136, 1.018, 1.218), 0.014)
		_b(k, GRUEN, Vector3(s * 1.039, -0.147, 0.036), Vector3(0.093, 1.093, 1.272), 0.022)
		for z: float in [-0.507, 0.515]:
			_b(k, STAHL, Vector3(s * 1.062, -0.135, z), Vector3(0.076, 1.22, 0.084), 0.009)
		for y: float in [-0.54, 0.212]:
			_bolt(k, Vector3(x, y, -0.725), F, 0.028)
		for i: int in range(5):
			_b(k, DUNKEL, Vector3(s * 1.086, 0.132 - i * 0.074, 0.054), Vector3(0.012, 0.032, 0.564), 0.004)

	# Bewegliche Druckplatte und gestauchte Verschleissleisten.
	_b(k, EISEN, Vector3(0, 0.348, -0.095), Vector3(1.33, 0.196, 1.27), 0.025)
	_b(k, HELL, Vector3(0, 0.288, -0.103), Vector3(1.18, 0.076, 1.19), 0.008)
	for i: int in range(8):
		var x := -0.49 + 0.14 * i
		k.mat(STAHL, 0.78, 0.4).push(Vector3(x, 0.345, -0.736))
		k.extrude(PackedVector2Array([
			Vector2(-0.055, 0.066), Vector2(0.055, 0.066),
			Vector2(0.055, -0.056), Vector2(0.019, -0.056),
			Vector2(0.003, -0.022), Vector2(-0.022, -0.053),
			Vector2(-0.055, -0.053),
		]), 0.026, 0.003).pop()

	_b(k, ROT, Vector3(0, 0.58, 0.05), Vector3(2.15, 0.268, 1.6), 0.035)
	_b(k, EISEN, Vector3(0, 1.069, 0.057), Vector3(2.08, 0.162, 1.485), 0.024)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.434
		_c(k, HELL, Vector3(x, 0.762, -0.05), U, 0.119, 0.618, 16, 0.007)
		_c(k, GRUEN, Vector3(x, 0.882, -0.05), U, 0.192, 0.307, 16, 0.014)
		for y: float in [0.753, 0.98]:
			_c(k, EISEN, Vector3(x, y, -0.05), U, 0.205, 0.049, 16, 0.005)
		_c(k, GELB, Vector3(x, 0.802, -0.05), U, 0.195, 0.035, 16)
		_c(k, MESSING, Vector3(x, 0.907, -0.246), F, 0.047, 0.087, 8)
		_hose(k, GUMMI, PackedVector3Array([
			Vector3(x, 0.907, -0.275), Vector3(x, 0.896, -0.407),
			Vector3(s * 0.704, 0.812, -0.488), Vector3(s * 0.846, 0.759, -0.436),
			Vector3(s * 0.846, 0.671, -0.391),
		]), 0.025, 8)
		_b(k, STAHL, Vector3(s * 0.887, 0.847, 0.577), Vector3(0.138, 0.362, 0.147), 0.012)

	_socket(k, Vector3(0, 1.15, 0))
	_b(k, GELB, Vector3(0, -0.757, -0.765), Vector3(1.435, 0.158, 0.085), 0.01)
	_stripes(k, Vector3(0, -0.757, -0.81), 10, 0.138, 0.14)
	_plate(k, CREME, Vector3(0, 0.582, -0.762), 0.885, 0.177, 0.03, 0.032)
	_text(k, Vector3(0, 0.58, -0.783), "PRESSE 8", 0.093, ROT)

	# Absperrventil mit drei Speichen und einer drehbaren Kurbel.
	var hub := Vector3(-0.835, -0.133, -0.841)
	_c(k, EISEN, Vector3(-0.835, -0.133, -0.772), F, 0.084, 0.15, 12)
	_ring(k, GELB, hub, F, 0.171, 0.018, 24, 8)
	for i: int in range(3):
		var a := TAU * i / 3.0
		_rod(k, GELB, hub, hub + Vector3(cos(a), sin(a), 0) * 0.169, 0.012)
	_c(k, HELL, hub, F, 0.042, 0.057, 8)
	_c(k, GUMMI, hub + Vector3(0.171, 0, -0.025), F, 0.022, 0.068, 10)

	_plate(k, EISEN, Vector3(0.834, -0.112, -0.743), 0.294, 0.504, 0.065, 0.033)
	for i: int in range(3):
		var y := 0.027 - i * 0.135
		_c(k, HELL, Vector3(0.834, y, -0.784), F, 0.05, 0.022, 12)
		var c := MINT if i == 0 else (GELB if i == 1 else ROT)
		k.mat(c, 0.16, 0.31, 0.55 if i == 0 else 0.0)
		k.push_dir(Vector3(0.834, y, -0.805), F).cyl(0.038, 0.026, 12, 0.005).pop()
	_b(k, STAHL, Vector3(0, -1.055, -0.824), Vector3(1.47, 0.113, 0.025), 0.005)
	for x: float in [-0.52, -0.26, 0.0, 0.26, 0.52]:
		_b(k, DUNKEL, Vector3(x, -1.055, -0.84), Vector3(0.181, 0.047, 0.011), 0.003)


# 0.70 x 0.70 x 0.70
# Verdichtete, abwechselnd quer eingepresste Blechlagen.

static func _schrottwuerfel(k: MeshKit) -> void:
	var colors: Array[Color] = [STAHL, ROT, EISEN, KUPFER, GRUEN, HELL, GELB, STAHL, ROT, EISEN]
	_b(k, DUNKEL, Vector3.ZERO, Vector3(0.609, 0.626, 0.604), 0.035)
	for i: int in range(10):
		var y := -0.294 + 0.065 * i
		var bend := 0.009 * sin(i * 2.37)
		var end := 0.318 + 0.008 * cos(i * 1.13)
		var depth := 0.623 + 0.009 * sin(i * 1.45)
		k.push(Vector3(0, y, 0), Vector3(0, 90.0 * (i % 2), 0))
		k.mat(colors[i], 0.66, 0.61)
		k.extrude(PackedVector2Array([
			Vector2(-end, -0.025), Vector2(-0.221, -0.038),
			Vector2(-0.105, -0.023 + bend), Vector2(0.01, -0.035),
			Vector2(0.123, -0.024), Vector2(0.236, -0.034 - bend),
			Vector2(end, -0.022), Vector2(end - 0.006, 0.025),
			Vector2(0.23, 0.03 - bend), Vector2(0.188, 0.009),
			Vector2(0.164, 0.025), Vector2(0.043, 0.034 + bend),
			Vector2(-0.084, 0.018), Vector2(-0.192, 0.034),
			Vector2(-0.245, 0.013), Vector2(-end, 0.027),
		]), depth, 0.003).pop()

	# Sichtbare Falten, angerissene Kanten und aufgebogene Laschen.
	for face: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, face * 90.0, 0))
		for j: int in range(3):
			var x := -0.196 + j * 0.191 + 0.015 * sin(face + j)
			var y := -0.204 + ((j * 2 + face) % 4) * 0.128
			k.push(Vector3(x, y, -0.319), Vector3(0, 0, 8.0 * sin(face * 2 + j)))
			k.mat(colors[(face * 3 + j + 2) % colors.size()], 0.7, 0.55)
			k.extrude(PackedVector2Array([
				Vector2(-0.094, -0.052), Vector2(0.019, -0.067),
				Vector2(0.094, -0.045), Vector2(0.083, 0.043),
				Vector2(0.032, 0.056), Vector2(0.011, 0.015),
				Vector2(-0.002, 0.055), Vector2(-0.076, 0.048),
			]), 0.025, 0.002)
			_rod(k, HELL, Vector3(-0.084, -0.039, -0.012), Vector3(0.058, -0.045, -0.015), 0.005, 6)
			k.pop()
		k.pop()

	# Abgequetschte Rohrenden mit sichtbarer Innenwand.
	for i: int in range(5):
		var x := -0.233 + (i % 3) * 0.221
		var y := 0.19 if i < 3 else -0.191
		var rad := 0.041 if i % 2 == 0 else 0.052
		k.push(Vector3(x, y, -0.298), Vector3(90, 0, 0), Vector3(1.15, 1, 0.71))
		k.mat(KUPFER if i % 2 == 0 else HELL, 0.78, 0.46)
		k.lathe(PackedVector2Array([
			Vector2(rad, -0.052), Vector2(rad, 0.04),
			Vector2(rad - 0.008, 0.04), Vector2(rad - 0.008, -0.052),
			Vector2(rad, -0.052),
		]), 12).pop()

	for i: int in range(3):
		var z := -0.19 + i * 0.18
		k.push(Vector3(0.047 * sin(i), 0.333, z), Vector3(0, 0, 0))
		k.mat(colors[i + 3], 0.7, 0.51)
		k.extrude(PackedVector2Array([
			Vector2(-0.268, -0.024), Vector2(-0.17, -0.031),
			Vector2(-0.08, -0.012), Vector2(0.04, -0.025),
			Vector2(0.184, -0.017), Vector2(0.263, -0.025),
			Vector2(0.266, 0.004), Vector2(0.116, 0.017),
			Vector2(0.012, 0.002), Vector2(-0.079, 0.012),
			Vector2(-0.169, -0.002), Vector2(-0.269, 0.011),
		]), 0.16, 0.002).pop()

	_b(k, EISEN, Vector3(0, -0.334, 0), Vector3(0.574, 0.032, 0.558), 0.009)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.335, -0.063, 0.031), Vector3(0.03, 0.112, 0.384), 0.009)
		_b(k, ROT, Vector3(0.067, -0.109, s * 0.335), Vector3(0.317, 0.072, 0.03), 0.006)

	var wire_colors: Array[Color] = [GUMMI, ORANGE, GRUEN_H, KUPFER]
	for i: int in range(4):
		var y := -0.102 + i * 0.029
		_hose(k, wire_colors[i], PackedVector3Array([
			Vector3(-0.282, y - 0.043, -0.299),
			Vector3(-0.218, y, -0.331),
			Vector3(-0.091, y + 0.028, -0.335),
			Vector3(0.027, y - 0.016, -0.333),
			Vector3(0.118, y + 0.009, -0.328),
			Vector3(0.218, y + 0.085, -0.295),
		]), 0.007, 6, 3)
	_hose(k, GUMMI, PackedVector3Array([
		Vector3(0.294, 0.211, -0.158), Vector3(0.331, 0.171, -0.089),
		Vector3(0.336, 0.076, 0.093), Vector3(0.324, 0.104, 0.218),
		Vector3(0.298, 0.208, 0.242),
	]), 0.009, 7)


# 4.80 x 1.40 x 0.40
# Drei geschraubte Ausleger, acht geschuetzte Randlampen.

static func _grosses_schild(k: MeshKit) -> void:
	_plate(k, EISEN, Vector3(0, 0, -0.033), 4.8, 1.4, 0.119, 0.153)
	_plate(k, GRUEN, Vector3(0, 0, -0.092), 4.685, 1.282, 0.044, 0.123)
	_rim(k, MESSING, Vector3(0, 0, -0.118), 4.596, 1.201, 0.026, 0.019, 0.105)
	_rim(k, CREME, Vector3(0, 0, -0.119), 4.394, 0.887, 0.014, 0.014, 0.069)

	# Leicht versetzte Schattenfarbe des alten Siebdrucks.
	_text(k, Vector3(0.017, -0.021, -0.12), "AN UND VERKAUF", 0.351, DUNKEL)
	_text(k, Vector3(0, 0, -0.126), "AN UND VERKAUF", 0.351, CREME, 0.15)

	for s: float in [-1.0, 1.0]:
		for x: float in [-1.899, -0.63, 0.63, 1.899]:
			var y := s * 0.537
			_c(k, EISEN, Vector3(x, y, -0.133), F, 0.099, 0.052, 16, 0.005)
			_c(k, MESSING, Vector3(x, y, -0.158), F, 0.083, 0.025, 16, 0.003)
			k.mat(LICHT, 0.08, 0.26, 0.88).push(Vector3(x, y, -0.167))
			k.ellipsoid(Vector3(0.065, 0.065, 0.033), 12, 6).pop()
			for t: float in [-1.0, 1.0]:
				_rod(k, STAHL, Vector3(x + t * 0.044, y - 0.059, -0.164), Vector3(x + t * 0.044, y + 0.059, -0.164), 0.005, 6)
		for y: float in [-0.326, 0.326]:
			_bolt(k, Vector3(s * 2.306, y, -0.114), F, 0.022)
		_b(k, GELB, Vector3(s * 2.262, 0, -0.121), Vector3(0.043, 0.274, 0.018), 0.005)

	for x: float in [-1.77, 0.0, 1.77]:
		_b(k, STAHL, Vector3(x, 0, 0.041), Vector3(0.104, 1.144, 0.088), 0.011)
		_b(k, EISEN, Vector3(x, 0, 0.173), Vector3(0.252, 0.921, 0.054), 0.012)
		for s: float in [-1.0, 1.0]:
			_rod(k, HELL, Vector3(x, s * 0.496, 0.039), Vector3(x, s * 0.31, 0.175), 0.042, 10)
			_bolt(k, Vector3(x + 0.078, s * 0.36, 0.146), F, 0.018)
	for y: float in [-0.354, 0.354]:
		_b(k, GRUEN_H, Vector3(0, y, 0.061), Vector3(4.398, 0.072, 0.064), 0.008)
	_hose(k, GUMMI, PackedVector3Array([
		Vector3(-1.77, -0.324, 0.098), Vector3(-1.26, -0.424, 0.104),
		Vector3(-0.56, -0.458, 0.097), Vector3(0, -0.351, 0.101),
		Vector3(0.63, -0.448, 0.094), Vector3(1.77, -0.341, 0.107),
	]), 0.014, 7)
	_b(k, ROT, Vector3(1.77, -0.259, 0.104), Vector3(0.23, 0.185, 0.114), 0.012)


# 1.60 x 1.90 x 4.00
# Das Netz ist an allen vier Waenden durchbrochen.
# Die Handlaeufe begrenzen die lichte Breite auf 1.314 m.

static func _gittersteg(k: MeshKit) -> void:
	for i: int in range(5):
		var z := -1.944 + i * 0.972
		var c := GRUEN if i % 2 == 0 else STAHL
		for s: float in [-1.0, 1.0]:
			_rod(k, c, Vector3(s * 0.754, -0.902, z), Vector3(s * 0.754, 0.902, z), 0.042, 10)
			_rod(k, c, Vector3(-0.755, s * 0.903, z), Vector3(0.755, s * 0.903, z), 0.042, 10)
			for t: float in [-1.0, 1.0]:
				_b(k, EISEN, Vector3(s * 0.749, t * 0.899, z), Vector3(0.102, 0.102, 0.112), 0.016)
			_rod(k, STAHL, Vector3(s * 0.755, 0.063, z), Vector3(s * 0.689, 0.063, z), 0.023)
			_c(k, MESSING, Vector3(s * 0.692, 0.063, z), Z, 0.036, 0.062, 10)
			if i == 0 or i == 4:
				_b(k, GELB, Vector3(s * 0.754, 0.543, z), Vector3(0.09, 0.201, 0.097), 0.009)
				_b(k, CREME, Vector3(s * 0.754, -0.537, z), Vector3(0.09, 0.105, 0.097), 0.009)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_rod(k, EISEN, Vector3(s * 0.751, t * 0.901, -1.971), Vector3(s * 0.751, t * 0.901, 1.971), 0.031, 10)
		_rod(k, GELB, Vector3(s * 0.687, 0.063, -1.96), Vector3(s * 0.687, 0.063, 1.96), 0.03, 12)
		for z: float in [-1.458, -0.486, 0.486, 1.458]:
			_c(k, GUMMI, Vector3(s * 0.687, 0.063, z), Z, 0.032, 0.33, 10, 0.003)

		# Kettfaeden der Seiten, Dach und Boden.
		for j: int in range(1, 10):
			var y := -0.901 + 0.1802 * j
			_rod(k, STAHL, Vector3(s * 0.758, y, -1.95), Vector3(s * 0.758, y, 1.95), 0.007, 5)
		for j: int in range(1, 9):
			var x := -0.75 + j / 6.0
			_rod(k, STAHL if s > 0 else HELL, Vector3(x, s * 0.902, -1.95), Vector3(x, s * 0.902, 1.95), 0.008, 5)

		# Schussfaeden zwischen den Spanten.
		for j: int in range(1, 24):
			if j % 6 == 0:
				continue
			var z := -1.944 + j * 0.162
			_rod(k, HELL, Vector3(s * 0.764, -0.905, z), Vector3(s * 0.764, 0.905, z), 0.006, 5)
			_rod(k, STAHL, Vector3(-0.757, s * 0.909, z), Vector3(0.757, s * 0.909, z), 0.007, 5)

	# Rutschleisten und gut erkennbare Einflugrichtung.
	for x: float in [-0.477, 0.477]:
		_b(k, GRUEN_H, Vector3(x, -0.882, 0), Vector3(0.125, 0.041, 3.91), 0.006)
		for i: int in range(12):
			_b(k, EISEN if i % 3 else GELB, Vector3(x, -0.857, -1.76 + 0.32 * i), Vector3(0.109, 0.013, 0.046), 0.003)
	for s: float in [-1.0, 1.0]:
		for i: int in range(4):
			var z := -1.944 + i * 0.972
			_rod(k, GRUEN_H, Vector3(s * 0.778, -0.881, z), Vector3(s * 0.778, -0.463, z + 0.972), 0.012, 6)


# 4.00 x 0.45 x 0.12
# Das Tragseil ist an beiden Augen verpresst.

static func _lichterkette(k: MeshKit) -> void:
	var colors: Array[Color] = [
		Color("f2aa43"), Color("73d6b1"), Color("ed6951"),
		Color("e8d585"), Color("82b9e3"), Color("ed6951"),
		Color("73d6b1"), Color("f6b441"), Color("e8d585"),
	]
	var cable := PackedVector3Array()
	for i: int in range(41):
		var x := -1.9 + i * 0.095
		var y := -0.19 * (1.0 - x * x / 3.61)
		cable.push_back(Vector3(x, y, 0))
	k.mat(GUMMI, 0.06, 0.73).tube(cable, 0.009, 8)
	for s: float in [-1.0, 1.0]:
		_ring(k, MESSING, Vector3(s * 1.95, 0, 0), F, 0.04, 0.01, 20, 8)
		_c(k, STAHL, Vector3(s * 1.89, -0.003, 0), R, 0.018, 0.074, 10)
		for j: int in range(3):
			_c(k, GRUEN, Vector3(s * (1.867 + j * 0.018), -0.003, 0), R, 0.019, 0.006, 10, 0.001)

	for i: int in range(9):
		var x := (i - 4) * 0.38
		var y := -0.19 * (1.0 - x * x / 3.61)
		k.push(Vector3(x, y, 0))
		_c(k, GUMMI, Vector3(0, -0.009, 0), R, 0.017, 0.068, 10)
		_c(k, EISEN, Vector3(0, -0.033, 0), U, 0.03, 0.051, 12)
		_c(k, GRUEN if i != 6 else ROT, Vector3(0, -0.058, 0), U, 0.036, 0.034, 12, 0.004)
		_c(k, MESSING, Vector3(0, -0.078, 0), U, 0.032, 0.016, 12)
		# Birnen aus gedrehtem, farbigem Milchglas.
		k.mat(colors[i], 0.04, 0.26, 0.91 if i != 3 else 0.48)
		k.lathe(PackedVector2Array([
			Vector2(0, -0.21), Vector2(0.021, -0.206),
			Vector2(0.041, -0.194), Vector2(0.055, -0.177),
			Vector2(0.06, -0.155), Vector2(0.058, -0.135),
			Vector2(0.049, -0.119), Vector2(0.035, -0.102),
			Vector2(0.025, -0.088), Vector2(0.025, -0.079),
			Vector2(0, -0.079),
		]), 12, 55.0).pop()


# 0.70 x 1.40 x 0.60
# Eine am Ruecken gehalterte Druckflasche speist die Manoevrierduese.

static func _sackkarre(k: MeshKit) -> void:
	# Schaufel und umgelegte Vorderkante.
	_b(k, GRUEN, Vector3(0, -0.669, -0.086), Vector3(0.7, 0.062, 0.428), 0.012)
	_b(k, HELL, Vector3(0, -0.633, -0.274), Vector3(0.679, 0.022, 0.052), 0.004)
	for x: float in [-0.25, -0.125, 0.0, 0.125, 0.25]:
		_b(k, EISEN, Vector3(x, -0.634, -0.073), Vector3(0.038, 0.016, 0.312), 0.004)

	for s: float in [-1.0, 1.0]:
		var x := s * 0.271
		_rod(k, GRUEN_H, Vector3(x, -0.665, 0.088), Vector3(x, 0.569, 0.088), 0.031, 12)
		_b(k, EISEN, Vector3(x, -0.556, 0.079), Vector3(0.082, 0.168, 0.096), 0.012)
		_rod(k, STAHL, Vector3(x, -0.625, -0.18), Vector3(x, -0.426, 0.084), 0.019, 8)
		_bolt(k, Vector3(x, -0.551, 0.031), F, 0.016)
		_hose(k, GRUEN, PackedVector3Array([
			Vector3(x, 0.495, 0.088), Vector3(x, 0.606, 0.088),
			Vector3(x, 0.654, 0.121), Vector3(x, 0.66, 0.183),
			Vector3(x, 0.659, 0.267),
		]), 0.027, 10)
		_c(k, GUMMI, Vector3(x, 0.661, 0.21), Z, 0.039, 0.156, 12, 0.006)
		for j: int in range(4):
			_c(k, EISEN, Vector3(x, 0.661, 0.158 + j * 0.032), Z, 0.039, 0.009, 12, 0.001)
		_c(k, GELB, Vector3(x, 0.661, 0.289), Z, 0.034, 0.022, 12)
		_b(k, GELB, Vector3(x, 0.429, 0.087), Vector3(0.072, 0.068, 0.071), 0.009)

	for y: float in [-0.454, -0.039, 0.37]:
		_b(k, GRUEN, Vector3(0, y, 0.083), Vector3(0.559, 0.084, 0.058), 0.011)
		_b(k, GUMMI, Vector3(0, y, 0.049), Vector3(0.403, 0.047, 0.019), 0.004)

	# Druckbehaelter mit Spannschellen, Ventil und Hohlduese.
	k.push(Vector3(0, -0.044, 0.196))
	k.mat(ROT, 0.55, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.366), Vector2(0.044, -0.366),
		Vector2(0.077, -0.344), Vector2(0.094, -0.309),
		Vector2(0.097, -0.27), Vector2(0.097, 0.26),
		Vector2(0.089, 0.301), Vector2(0.066, 0.333),
		Vector2(0.035, 0.346), Vector2(0.035, 0.369),
		Vector2(0, 0.369),
	]), 16)
	for y: float in [-0.236, 0.218]:
		_c(k, EISEN, Vector3(0, y, 0), U, 0.104, 0.049, 16, 0.004)
		_b(k, STAHL, Vector3(0, y, -0.083), Vector3(0.386, 0.043, 0.041), 0.005)
		for s: float in [-1.0, 1.0]:
			_rod(k, HELL, Vector3(s * 0.178, y, -0.083), Vector3(s * 0.27, y, -0.11), 0.016)
	_c(k, MESSING, Vector3(0, 0.369, 0), U, 0.045, 0.055, 8)
	_c(k, EISEN, Vector3(0, 0.417, 0), U, 0.022, 0.06, 10)
	_ring(k, GELB, Vector3(0, 0.445, 0), U, 0.052, 0.009, 16, 6)
	_rod(k, GELB, Vector3(-0.052, 0.445, 0), Vector3(0.052, 0.445, 0), 0.007)
	_c(k, HELL, Vector3(0, -0.383, 0), U, 0.057, 0.062, 12)
	k.mat(EISEN, 0.76, 0.38).lathe(PackedVector2Array([
		Vector2(0.087, -0.566), Vector2(0.086, -0.549),
		Vector2(0.043, -0.461), Vector2(0.042, -0.401),
		Vector2(0.027, -0.401), Vector2(0.029, -0.466),
		Vector2(0.072, -0.55), Vector2(0.073, -0.566),
		Vector2(0.087, -0.566),
	]), 16)
	k.pop()

	_hose(k, GUMMI, PackedVector3Array([
		Vector3(0, 0.324, 0.196), Vector3(-0.121, 0.37, 0.226),
		Vector3(-0.218, 0.296, 0.168), Vector3(-0.241, -0.289, 0.173),
		Vector3(-0.15, -0.424, 0.213), Vector3(0, -0.467, 0.198),
	]), 0.012, 7)

	# Gurt flach gegen die leere Rueckenlehne gespannt.
	for s: float in [-1.0, 1.0]:
		_b(k, MESSING, Vector3(s * 0.273, 0.126, 0.076), Vector3(0.074, 0.094, 0.079), 0.008)
		_b(k, GELB, Vector3(s * 0.15, 0.126, 0.026), Vector3(0.258, 0.062, 0.013), 0.003)
	_rim(k, HELL, Vector3(0, 0.126, 0.013), 0.111, 0.09, 0.012, 0.028, 0.015)
	_c(k, EISEN, Vector3(0, 0.126, 0.005), U, 0.012, 0.074, 8)
	_b(k, ROT, Vector3(0.036, 0.126, -0.005), Vector3(0.066, 0.041, 0.018), 0.004)
	_plate(k, CREME, Vector3(0, 0.37, 0.043), 0.296, 0.072, 0.019, 0.012)
	_text(k, Vector3(0, 0.37, 0.031), "K-12", 0.046, GRUEN)


# 1.60 x 0.20 x 1.20
# Das Lochblech besteht aus gelochten, einzeln austauschbaren Streifen.

static func _lochfeld(k: MeshKit, p: Vector3, w: float, h: float, radius: float, c: Color) -> void:
	# Achteckiger Innenrand und korrespondierender rechteckiger Aussenrand.
	var a := w * 0.5
	var b := h * 0.5
	var outer := PackedVector2Array([
		Vector2(a, 0), Vector2(a, b), Vector2(0, b), Vector2(-a, b),
		Vector2(-a, 0), Vector2(-a, -b), Vector2(0, -b), Vector2(a, -b),
	])
	k.mat(c, 0.66, 0.53).push(p, Vector3(90, 0, 0))
	k.frame(outer, MeshKit.ngon(radius, 8), 0.022).pop()


static func _ratsche(k: MeshKit, x: float, s: float, index: int) -> void:
	var z := s * 0.506
	k.push(Vector3(x, 0, z), Vector3(0, 0 if s > 0 else 180, 0))
	var cloth := GELB if index != 2 else ROT
	# Ein kurzer, gefalteter Gurt haengt unter dem Palettenrand.
	_band(k, cloth, Vector3(0, 0.047, -0.036), Vector3(0, 0.035, 0.054), 0.066, 0.009)
	_band(k, cloth, Vector3(0, 0.035, 0.054), Vector3(0, -0.031, 0.081), 0.066, 0.009)
	_band(k, cloth, Vector3(0, -0.031, 0.081), Vector3(0, -0.087, 0.046), 0.066, 0.009)
	_band(k, cloth, Vector3(0, -0.087, 0.046), Vector3(0, -0.095, -0.042), 0.066, 0.01)
	_band(k, cloth, Vector3(0, -0.095, -0.042), Vector3(0, -0.056, -0.099 - index * 0.009), 0.066, 0.01)
	_b(k, EISEN, Vector3(0, -0.055, -0.098 - index * 0.009), Vector3(0.073, 0.021, 0.024), 0.004)
	_b(k, STAHL, Vector3(0, 0.047, -0.028), Vector3(0.122, 0.028, 0.121), 0.004)
	for t: float in [-1.0, 1.0]:
		_b(k, HELL, Vector3(t * 0.049, 0.063, -0.022), Vector3(0.015, 0.06, 0.106), 0.003)
		_c(k, MESSING, Vector3(t * 0.054, 0.065, -0.009), R, 0.027, 0.019, 8, 0.002)
	_c(k, EISEN, Vector3(0, 0.065, -0.009), R, 0.018, 0.123, 10)
	_b(k, cloth, Vector3(0, 0.081, -0.045), Vector3(0.074, 0.035, 0.052), 0.005)
	k.pop()


static func _palettenboden(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, GRUEN, Vector3(s * 0.757, -0.004, 0), Vector3(0.086, 0.127, 1.2), 0.012)
		_b(k, STAHL, Vector3(0, 0.006, s * 0.539), Vector3(1.469, 0.104, 0.086), 0.01)
		for t: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(s * 0.738, -0.049, t * 0.528), Vector3(0.121, 0.102, 0.139), 0.01)
			_bolt(k, Vector3(s * 0.751, 0.059, t * 0.528), U, 0.014)
	for x: float in [-0.48, 0.0, 0.48]:
		_b(k, EISEN, Vector3(x, -0.03, 0), Vector3(0.061, 0.094, 1.045), 0.007)

	for j: int in range(6):
		var z := -0.415 + j * 0.166
		_b(k, EISEN, Vector3(0, 0.022, z + 0.081), Vector3(1.445, 0.037, 0.021), 0.003)
		for i: int in range(8):
			var x := -0.623 + i * 0.178
			var color := HELL if j == 4 and i > 4 else STAHL
			_lochfeld(k, Vector3(x, 0.045, z), 0.176, 0.163, 0.047, color)

	for i: int in range(4):
		var s := -1.0 if i < 2 else 1.0
		var x := -0.472 if i % 2 == 0 else 0.472
		_ratsche(k, x, s, i)
	_b(k, CREME, Vector3(0, 0.015, -0.586), Vector3(0.323, 0.068, 0.014), 0.004)
	_text(k, Vector3(0, 0.015, -0.596), "P-16", 0.042, GRUEN)


# 0.90 x 1.80 x 0.80
# Gepresste Blechschalen, aufgesetzte Schnauze und genietete Haendlerweste.

static func _korb(k: MeshKit) -> void:
	# Offener Drahtkorb an der linken Pfote.
	k.push(Vector3(0.274, -0.107, -0.139))
	_b(k, GRUEN, Vector3(0, -0.136, 0), Vector3(0.292, 0.025, 0.239), 0.008)
	for y: float in [-0.119, -0.027, 0.061]:
		var w := 0.146 + (y + 0.119) * 0.095
		var d := 0.117 + (y + 0.119) * 0.105
		for s: float in [-1.0, 1.0]:
			_rod(k, MESSING, Vector3(-w, y, s * d), Vector3(w, y, s * d), 0.007, 6)
			_rod(k, MESSING, Vector3(s * w, y, -d), Vector3(s * w, y, d), 0.007, 6)
	for s: float in [-1.0, 1.0]:
		for i: int in range(5):
			var f := -1.0 + i * 0.5
			_rod(k, GRUEN_H, Vector3(f * 0.142, -0.132, s * 0.115), Vector3(f * 0.164, 0.065, s * 0.136), 0.006, 6)
		for i: int in range(3):
			var f := -0.7 + i * 0.7
			_rod(k, GRUEN_H, Vector3(s * 0.142, -0.132, f * 0.115), Vector3(s * 0.164, 0.065, f * 0.136), 0.006, 6)
		_hose(k, MESSING, PackedVector3Array([
			Vector3(s * 0.16, 0.051, 0),
			Vector3(s * 0.141, 0.145, -0.005),
			Vector3(s * 0.069, 0.218, -0.013),
			Vector3(0, 0.222, -0.016),
		]), 0.01, 7, 3)
	_c(k, GUMMI, Vector3(0, 0.222, -0.016), R, 0.017, 0.118, 10)
	k.pop()


static func _reklamefigur(k: MeshKit) -> void:
	var fell := Color("aa5936")
	var ohr := Color("713d2d")
	var nase := Color("302929")
	# Sockel mit vier Magnetfuessen.
	_b(k, GRUEN, Vector3(0, -0.841, 0.012), Vector3(0.9, 0.118, 0.569), 0.032)
	_b(k, MESSING, Vector3(0, -0.788, 0.012), Vector3(0.84, 0.035, 0.535), 0.012)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_bolt(k, Vector3(s * 0.355, -0.77, t * 0.195), U, 0.015)
		_oval(k, ohr, Vector3(s * 0.124, -0.715, -0.054), Vector3(0.109, 0.076, 0.163))
		_oval(k, fell, Vector3(s * 0.114, -0.534, 0.021), Vector3(0.104, 0.226, 0.116))
		for j: int in range(3):
			_oval(k, CREME, Vector3(s * 0.124 + (j - 1) * 0.039, -0.713, -0.194), Vector3(0.016, 0.018, 0.024), 8, 4)

	# Der buschige Schwanz liegt hinter dem Koerper und stuetzt die Figur.
	k.mat(ohr, 0.38, 0.51)
	var tail := PackedVector3Array([
		Vector3(0.048, -0.466, 0.117), Vector3(0.138, -0.584, 0.231),
		Vector3(0.224, -0.578, 0.296), Vector3(0.278, -0.473, 0.299),
		Vector3(0.29, -0.323, 0.291), Vector3(0.275, -0.215, 0.253),
		Vector3(0.232, -0.173, 0.211),
	])
	k.tube(tail, 0.08, 12, true, PackedFloat32Array([0.06, 0.081, 0.098, 0.101, 0.087, 0.061, 0.029]))
	_oval(k, CREME, Vector3(0.239, -0.186, 0.219), Vector3(0.047, 0.058, 0.047), 10, 6)
	# Rueckwaertiger Deckel der Schwanzschale.
	_c(k, MESSING, Vector3(0.276, -0.463, 0.388), Z, 0.022, 0.024, 10)

	_oval(k, fell, Vector3(0, -0.153, 0.018), Vector3(0.224, 0.398, 0.179), 16, 10)
	_oval(k, GRUEN, Vector3(0, -0.064, 0.017), Vector3(0.237, 0.306, 0.193), 16, 9)
	_oval(k, CREME, Vector3(0, 0.135, -0.106), Vector3(0.147, 0.199, 0.093), 14, 8)
	_b(k, MESSING, Vector3(0, -0.161, -0.162), Vector3(0.035, 0.288, 0.029), 0.007)
	for i: int in range(3):
		_c(k, GELB, Vector3(0, -0.057 - i * 0.087, -0.186), F, 0.018, 0.02, 10)
	_plate(k, CREME, Vector3(0, -0.856, -0.28), 0.574, 0.073, 0.028, 0.016)
	_text(k, Vector3(0, -0.856, -0.297), "MOIN!", 0.05, GRUEN)

	# Arm mit vorwaerts ausgestreckter Zeigepfote.
	_hose(k, GRUEN, PackedVector3Array([
		Vector3(-0.14, 0.127, 0), Vector3(-0.242, 0.123, -0.014),
		Vector3(-0.312, 0.069, -0.088), Vector3(-0.319, 0.077, -0.181),
	]), 0.074, 12)
	_c(k, GELB, Vector3(-0.318, 0.08, -0.184), F, 0.076, 0.047, 12, 0.006)
	_oval(k, fell, Vector3(-0.316, 0.091, -0.246), Vector3(0.078, 0.073, 0.093))
	_oval(k, CREME, Vector3(-0.302, 0.123, -0.324), Vector3(0.036, 0.036, 0.076), 12, 6)
	for j: int in range(2):
		_oval(k, CREME, Vector3(-0.349 + j * 0.041, 0.066, -0.3), Vector3(0.025, 0.027, 0.04), 8, 5)

	_hose(k, GRUEN, PackedVector3Array([
		Vector3(0.14, 0.117, 0), Vector3(0.237, 0.121, -0.022),
		Vector3(0.274, 0.151, -0.089), Vector3(0.276, 0.129, -0.144),
	]), 0.065, 10)
	_oval(k, fell, Vector3(0.274, 0.119, -0.154), Vector3(0.073, 0.053, 0.054), 10, 6)
	_korb(k)

	# Hals, Kopf, zwei gefalzte Ohrmuscheln.
	_c(k, ROT, Vector3(0, 0.285, 0), U, 0.145, 0.119, 16, 0.009)
	_oval(k, fell, Vector3(0, 0.529, -0.014), Vector3(0.276, 0.252, 0.214), 20, 12)
	for s: float in [-1.0, 1.0]:
		_oval(k, ohr, Vector3(s * 0.188, 0.763, -0.004), Vector3(0.096, 0.137, 0.07), 12, 8)
		_oval(k, CREME, Vector3(s * 0.188, 0.766, -0.044), Vector3(0.065, 0.099, 0.039), 12, 7)
		_oval(k, Color("c17b58"), Vector3(s * 0.188, 0.767, -0.067), Vector3(0.044, 0.074, 0.024), 10, 6)
		_oval(k, ohr, Vector3(s * 0.113, 0.556, -0.19), Vector3(0.086, 0.096, 0.041), 12, 7)
		_oval(k, CREME, Vector3(s * 0.108, 0.576, -0.219), Vector3(0.052, 0.061, 0.025), 12, 7)
		_oval(k, nase, Vector3(s * 0.102, 0.568, -0.238), Vector3(0.029, 0.038, 0.017), 10, 6)
		_oval(k, Color("fff3d4"), Vector3(s * 0.102 - 0.009, 0.582, -0.25), Vector3(0.009, 0.012, 0.007), 8, 5)
		_hose(k, ohr, PackedVector3Array([
			Vector3(s * 0.05, 0.669, -0.169),
			Vector3(s * 0.109, 0.691, -0.158),
			Vector3(s * 0.161, 0.666, -0.147),
		]), 0.011, 7)
		_oval(k, CREME, Vector3(s * 0.059, 0.443, -0.234), Vector3(0.099, 0.079, 0.081), 12, 7)
		for j: int in range(2):
			_rod(k, MESSING, Vector3(s * 0.112, 0.446 - j * 0.026, -0.269), Vector3(s * 0.246, 0.47 - j * 0.064, -0.262), 0.004, 6)

	_oval(k, nase, Vector3(0, 0.476, -0.304), Vector3(0.054, 0.037, 0.035), 12, 7)
	_hose(k, ohr, PackedVector3Array([
		Vector3(-0.077, 0.403, -0.298), Vector3(-0.038, 0.385, -0.288),
		Vector3(0, 0.399, -0.287), Vector3(0.038, 0.385, -0.288),
		Vector3(0.077, 0.403, -0.298),
	]), 0.006, 7)

	# Unregelmaessige Fehlstellen in der lackierten Weste.
	for i: int in range(3):
		var x := -0.129 + i * 0.017
		var y := -0.068 - i * 0.041
		k.mat(STAHL, 0.78, 0.49).push(Vector3(x, y, -0.147 - i * 0.004))
		k.extrude(PackedVector2Array([
			Vector2(-0.017, -0.008), Vector2(0.006, -0.013),
			Vector2(0.021, 0.001), Vector2(0.01, 0.006),
			Vector2(0.004, 0.014), Vector2(-0.014, 0.009),
		]), 0.008, 0.001).pop()


# 3.00 x 1.40 x 0.40
# Aufgestellte Klappe mit durchgehender freier Verkaufsdurchreiche.

static func _klappladen(k: MeshKit) -> void:
	# Wandseitige Schienen und geschraubte Konsolen.
	for s: float in [-1.0, 1.0]:
		var x := s * 1.427
		_b(k, GRUEN, Vector3(x, 0, 0.154), Vector3(0.146, 1.4, 0.092), 0.014)
		_b(k, EISEN, Vector3(x, 0, 0.102), Vector3(0.093, 1.312, 0.029), 0.007)
		for y: float in [-0.604, -0.32, 0.323, 0.606]:
			_bolt(k, Vector3(x, y, 0.087), F, 0.018)
		for y: float in [-0.566, 0.57]:
			_b(k, STAHL, Vector3(s * 1.342, y, 0.133), Vector3(0.166, 0.126, 0.119), 0.012)

	_b(k, EISEN, Vector3(0, 0.641, 0.144), Vector3(2.82, 0.118, 0.112), 0.014)
	_b(k, GRUEN, Vector3(0, -0.636, 0.146), Vector3(2.835, 0.128, 0.108), 0.011)

	# Hohlkasten der nach oben geklappten Verkaufsklappe.
	_b(k, GRUEN, Vector3(0, 0.57, -0.023), Vector3(2.838, 0.111, 0.354), 0.016)
	_b(k, CREME, Vector3(0, 0.621, -0.023), Vector3(2.727, 0.033, 0.312), 0.009)
	_b(k, ROT, Vector3(0, 0.563, -0.182), Vector3(2.876, 0.132, 0.036), 0.008)
	_b(k, MESSING, Vector3(0, 0.505, -0.177), Vector3(2.825, 0.023, 0.044), 0.004)
	for i: int in range(7):
		var x := -1.17 + i * 0.39
		_b(k, GRUEN_H, Vector3(x, 0.503, -0.018), Vector3(0.029, 0.031, 0.285), 0.004)
	for x: float in [-1.125, -0.375, 0.375, 1.125]:
		_c(k, HELL, Vector3(x, 0.584, 0.132), R, 0.051, 0.262, 12, 0.005)
		for t: float in [-1.0, 1.0]:
			_c(k, EISEN, Vector3(x + t * 0.106, 0.584, 0.132), R, 0.057, 0.038, 12, 0.004)
		_b(k, STAHL, Vector3(x, 0.629, 0.103), Vector3(0.139, 0.078, 0.057), 0.006)

	_text(k, Vector3(0, 0.566, -0.1995), "OFFEN", 0.083, CREME)
	for x: float in [-0.907, 0.907]:
		_b(k, EISEN, Vector3(x, 0.492, -0.092), Vector3(0.541, 0.043, 0.091), 0.008)
		k.mat(LICHT, 0.08, 0.3, 0.76)
		k.box(Vector3(0.488, 0.016, 0.059), 0.006, Vector3(x, 0.466, -0.092))
		for t: float in [-1.0, 1.0]:
			_b(k, MESSING, Vector3(x + t * 0.226, 0.476, -0.092), Vector3(0.018, 0.035, 0.078), 0.003)

	# Gasfedern mit verchromter Stange und beidseitigen Gelenkaugen.
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * 1.343, 0.066, 0.071)
		var b := Vector3(s * 1.343, 0.521, -0.137)
		var d := (b - a).normalized()
		_b(k, STAHL, Vector3(s * 1.373, 0.069, 0.093), Vector3(0.111, 0.126, 0.086), 0.009)
		_c(k, EISEN, a, R, 0.043, 0.091, 12)
		_c(k, EISEN, b, R, 0.042, 0.092, 12)
		_bolt(k, a - R * s * 0.045, -R * s, 0.017)
		_bolt(k, b - R * s * 0.046, -R * s, 0.017)
		_c(k, GRUEN_H, a + d * 0.165, d, 0.032, 0.265, 12, 0.004)
		_c(k, GELB, a + d * 0.268, d, 0.034, 0.039, 12, 0.003)
		_c(k, EISEN, a + d * 0.303, d, 0.033, 0.029, 12)
		_rod(k, HELL, a + d * 0.301, b, 0.016, 12)

	# Leere Theke, obere Nutzflaeche y = -0.45.
	_b(k, GRUEN, Vector3(0, -0.547, -0.009), Vector3(2.981, 0.155, 0.382), 0.019)
	_b(k, HELL, Vector3(0, -0.47, -0.008), Vector3(2.953, 0.04, 0.369), 0.009)
	_b(k, GELB, Vector3(0, -0.528, -0.19), Vector3(2.941, 0.043, 0.02), 0.004)
	_b(k, EISEN, Vector3(0, -0.603, -0.183), Vector3(2.852, 0.044, 0.034), 0.006)
	for s: float in [-1.0, 1.0]:
		_b(k, ROT, Vector3(s * 1.425, -0.544, -0.006), Vector3(0.124, 0.128, 0.376), 0.009)
		_rod(k, STAHL, Vector3(s * 1.276, -0.66, 0.145), Vector3(s * 1.276, -0.585, -0.145), 0.026, 10)
		_plate(k, EISEN, Vector3(s * 1.067, -0.564, -0.18), 0.205, 0.092, 0.037, 0.018)
		for t: float in [-1.0, 1.0]:
			_c(k, MESSING, Vector3(s * 1.067 + t * 0.064, -0.566, -0.19), F, 0.017, 0.019, 10)
		_b(k, HELL, Vector3(s * 1.067, -0.566, -0.191), Vector3(0.114, 0.028, 0.017), 0.004)

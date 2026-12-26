extends RefCounted
## Außenteile des Industriefrachters, Bauart Anselm.
## Maße in Metern. Lokale Drehkörper haben ihre Achse entlang Y.

const CREME := Color("d7d2b9")
const HELL := Color("c2cec5")
const BLECH := Color("a6b6af")
const STAHL := Color("5d7480")
const DUNKEL := Color("344751")
const EISEN := Color("78858a")
const BLANK := Color("acb3ae")
const GUMMI := Color("202729")
const GRUEN := Color("486c59")
const OCKER := Color("b18c49")
const ORANGE := Color("ea7a26")
const GELB := Color("d9a92e")
const ROT := Color("c03a30")
const BLAU := Color("2f7fb5")
const DATEN := Color("3f4a50")
const RUSS := Color("302e2c")
const HITZE := Color("716359")


static func ids() -> PackedStringArray:
	return [
		"f_triebwerk",
		"f_schubgeruest",
		"f_bugpanzer",
		"f_kuehlflaeche",
		"f_aufbau",
		"f_mast",
		"f_torrahmen",
		"f_torfluegel",
		"f_andockkragen",
		"f_poslampe_rot",
		"f_poslampe_gruen",
		"f_handlauf"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"f_triebwerk": _triebwerk(k)
		"f_schubgeruest": _schubgeruest(k)
		"f_bugpanzer": _bugpanzer(k)
		"f_kuehlflaeche": _kuehlflaeche(k)
		"f_aufbau": _aufbau(k)
		"f_mast": _mast(k)
		"f_torrahmen": _torrahmen(k)
		"f_torfluegel": _torfluegel(k)
		"f_andockkragen": _andockkragen(k)
		"f_poslampe_rot": _poslampe_rot(k)
		"f_poslampe_gruen": _poslampe_gruen(k)
		"f_handlauf": _handlauf(k)
	return k.recenter()


# Gemeinsame, geschlossene Bauteile.

static func _kasten(k: MeshKit, p: Vector3, size: Vector3, c: Color, b: float = 0.015) -> void:
	k.mat(c, 0.38, 0.57).box(size, b, p)


static func _rohr(k: MeshKit, a: Vector3, b: Vector3, r: float, c: Color, n: int = 10) -> void:
	k.mat(c, 0.58, 0.46)
	k.tube(PackedVector3Array([a, b]), r, n)


static func _zylinder(k: MeshKit, p: Vector3, axis: Vector3, r: float, h: float, c: Color, n: int = 16, bevel: float = 0.008) -> void:
	k.mat(c, 0.55, 0.47).push_dir(p, axis).cyl(r, h, n, bevel).pop()


static func _ring(k: MeshKit, ri: float, ra: float, y0: float, y1: float, c: Color, n: int = 24, b: float = 0.012) -> void:
	var f := minf(b, minf((ra - ri) * 0.4, (y1 - y0) * 0.4))
	k.mat(c, 0.61, 0.45).lathe(PackedVector2Array([
		Vector2(ri + f, y0),
		Vector2(ra - f, y0),
		Vector2(ra, y0 + f),
		Vector2(ra, y1 - f),
		Vector2(ra - f, y1),
		Vector2(ri + f, y1),
		Vector2(ri, y1 - f),
		Vector2(ri, y0 + f),
		Vector2(ri + f, y0)
	]), n, 25.0)


static func _sechskant(k: MeshKit, p: Vector3, axis: Vector3, r: float, c: Color = BLANK) -> void:
	_zylinder(k, p + axis.normalized() * r * 0.25, axis, r, r * 0.8, c, 6, r * 0.1)


static func _bogen(k: MeshKit, pts: PackedVector3Array, r: float, c: Color, n: int = 8, sub: int = 3) -> void:
	k.mat(c, 0.39, 0.5).tube(MeshKit.smooth_points(pts, sub), r, n)


static func _platte(k: MeshKit, p: Vector3, w: float, h: float, d: float, corner: float, c: Color, b: float = 0.012) -> void:
	k.mat(c, 0.38, 0.58).push(p)
	k.extrude(MeshKit.round_rect(w, h, corner, 2), d, b)
	k.pop()


static func _gitter(k: MeshKit, p: Vector3, w: float, h: float, count: int) -> void:
	k.push(p)
	_platte(k, Vector3.ZERO, w, h, 0.075, 0.065, DUNKEL)
	_kasten(k, Vector3(0, 0, -0.035), Vector3(w - 0.09, h - 0.09, 0.04), GUMMI, 0.008)
	for i: int in range(count):
		var y := (float(i) + 0.5) * (h - 0.13) / float(count) - (h - 0.13) * 0.5
		k.push(Vector3(0, y, -0.072), Vector3(-23, 0, 0))
		_kasten(k, Vector3.ZERO, Vector3(w - 0.13, 0.038, 0.105), EISEN, 0.006)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * (w * 0.5 - 0.042), 0, -0.06), Vector3(0.048, h - 0.07, 0.07), STAHL, 0.008)
	k.pop()


# Triebwerk. Der Flansch liegt bei lokal Y = 0, die Mündung bei 4.8.

static func _triebwerk(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	_zylinder(k, Vector3(0, 0.115, 0), Vector3.UP, 1.19, 0.23, STAHL, 32, 0.035)
	_zylinder(k, Vector3(0, 0.27, 0), Vector3.UP, 0.91, 0.17, DUNKEL, 24, 0.025)
	_zylinder(k, Vector3(0, 0.49, 0), Vector3.UP, 0.72, 0.42, EISEN, 24, 0.03)
	for i: int in range(12):
		var a := TAU * float(i) / 12.0
		_sechskant(k, Vector3(cos(a) * 1.045, 0.225, sin(a) * 1.045), Vector3.UP, 0.057)

	_ring(k, 0.97, 1.25, 0.52, 0.74, STAHL, 28, 0.035)
	_ring(k, 1.10, 1.275, 0.57, 0.635, OCKER, 28, 0.012)
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_zylinder(k, Vector3(0.925, 0.63, 0), Vector3.RIGHT, 0.15, 0.86, EISEN, 12, 0.02)
		_zylinder(k, Vector3(1.295, 0.63, 0), Vector3.RIGHT, 0.195, 0.13, DUNKEL, 12, 0.015)
		_sechskant(k, Vector3(1.35, 0.63, 0), Vector3.RIGHT, 0.10)
		_rohr(k, Vector3(0.86, 0.20, 0), Vector3(1.12, 0.55, 0), 0.085, STAHL)
		k.pop()

	k.mat(HITZE, 0.68, 0.55).lathe(PackedVector2Array([
		Vector2(0, 0.60), Vector2(0.64, 0.60),
		Vector2(0.77, 0.81), Vector2(0.77, 1.26),
		Vector2(0.70, 1.54), Vector2(0.59, 1.85),
		Vector2(0.56, 2.03), Vector2(0.44, 2.08),
		Vector2(0, 2.08), Vector2(0, 0.60)
	]), 28)

	_ring(k, 0.695, 0.85, 0.87, 1.0, EISEN, 24)
	_ring(k, 0.69, 0.83, 1.25, 1.36, STAHL, 24)
	_ring(k, 0.515, 0.65, 1.86, 2.00, OCKER, 24)

	# Doppelte Wandung mit durchgehendem Rücklauf auf der Innenseite.
	k.mat(Color("746e68"), 0.74, 0.54).lathe(PackedVector2Array([
		Vector2(0.48, 1.985),
		Vector2(0.585, 1.985),
		Vector2(0.605, 2.15),
		Vector2(0.695, 2.39),
		Vector2(0.87, 2.70),
		Vector2(1.09, 3.08),
		Vector2(1.30, 3.52),
		Vector2(1.47, 3.98),
		Vector2(1.575, 4.40),
		Vector2(1.61, 4.68),
		Vector2(1.50, 4.68),
		Vector2(1.465, 4.40),
		Vector2(1.36, 3.98),
		Vector2(1.19, 3.52),
		Vector2(0.98, 3.08),
		Vector2(0.76, 2.70),
		Vector2(0.585, 2.39),
		Vector2(0.495, 2.15),
		Vector2(0.48, 1.985)
	]), 32, 42.0)

	k.mat(RUSS, 0.34, 0.9).lathe(PackedVector2Array([
		Vector2(1.535, 4.48), Vector2(1.625, 4.48),
		Vector2(1.665, 4.61), Vector2(1.70, 4.66),
		Vector2(1.70, 4.765), Vector2(1.675, 4.8),
		Vector2(1.50, 4.8), Vector2(1.47, 4.77),
		Vector2(1.465, 4.54), Vector2(1.535, 4.48)
	]), 32, 28.0)
	_ring(k, 1.56, 1.666, 4.55, 4.62, HITZE, 32, 0.012)

	# Längsrippen und zwei umlaufende Versteifungsbänder.
	for i: int in range(10):
		k.push(Vector3.ZERO, Vector3(0, i * 36, 0))
		k.mat(Color("92765b"), 0.64, 0.51)
		k.tube(PackedVector3Array([
			Vector3(0.58, 2.05, 0),
			Vector3(0.695, 2.39, 0),
			Vector3(0.87, 2.70, 0),
			Vector3(1.09, 3.08, 0),
			Vector3(1.30, 3.52, 0),
			Vector3(1.47, 3.98, 0),
			Vector3(1.58, 4.42, 0),
			Vector3(1.60, 4.57, 0)
		]), 0.035, 6)
		k.pop()
	_ring(k, 1.055, 1.165, 3.065, 3.15, DUNKEL, 32)
	_ring(k, 1.43, 1.53, 3.94, 4.025, EISEN, 32)

	# Seitlich angeflanschte Turbopumpe.
	_kasten(k, Vector3(0.83, 1.15, 0.08), Vector3(0.55, 0.56, 0.42), STAHL, 0.055)
	_zylinder(k, Vector3(1.13, 1.20, 0.08), Vector3.BACK, 0.39, 0.58, GRUEN, 20, 0.05)
	_zylinder(k, Vector3(1.13, 1.20, -0.22), Vector3.BACK, 0.42, 0.105, EISEN, 20, 0.018)
	_zylinder(k, Vector3(1.13, 1.20, -0.315), Vector3.BACK, 0.25, 0.15, DUNKEL, 16, 0.025)
	_zylinder(k, Vector3(1.13, 1.20, 0.43), Vector3.BACK, 0.26, 0.24, OCKER, 16, 0.02)
	for i: int in range(6):
		var a := TAU * float(i) / 6.0
		_sechskant(k, Vector3(1.13 + 0.33 * cos(a), 1.20 + 0.33 * sin(a), -0.27), Vector3.FORWARD, 0.033)

	_bogen(k, PackedVector3Array([
		Vector3(0.66, 0.16, -0.65),
		Vector3(0.91, 0.38, -0.79),
		Vector3(1.27, 0.77, -0.79),
		Vector3(1.30, 1.17, -0.68),
		Vector3(1.13, 1.20, -0.34)
	]), 0.105, ROT, 10)
	_bogen(k, PackedVector3Array([
		Vector3(1.13, 1.20, 0.48),
		Vector3(1.10, 1.43, 0.65),
		Vector3(0.76, 1.64, 0.65),
		Vector3(0.42, 1.65, 0.43)
	]), 0.085, ROT, 10)

	var coil := PackedVector3Array()
	for i: int in range(81):
		var t := float(i) / 80.0
		var a := t * TAU * 4.0
		var r := 0.802 - 0.235 * t * t
		coil.push_back(Vector3(cos(a) * r, 1.03 + t * 0.90, sin(a) * r))
	k.mat(BLAU, 0.45, 0.42).tube(coil, 0.045, 8)
	_bogen(k, PackedVector3Array([
		Vector3(-0.74, 0.18, 0.34),
		Vector3(-0.94, 0.46, 0.43),
		Vector3(-0.96, 0.95, 0.38),
		Vector3(-0.72, 1.15, 0.27)
	]), 0.065, BLAU)
	k.pop()


# Vier kreisförmige Triebwerkssitze vor einem ausgesteiften Heckspant.

static func _schubgeruest(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(0, s * 3.81, -1.02), Vector3(10.55, 0.38, 0.36), STAHL, 0.045)
		_kasten(k, Vector3(s * 5.29, 0, -1.02), Vector3(0.42, 7.66, 0.36), STAHL, 0.045)
		_kasten(k, Vector3(0, s * 3.79, -0.815), Vector3(10.28, 0.15, 0.085), EISEN, 0.014)
		_rohr(k, Vector3(s * 3.4, -3.84, -1.0), Vector3(s * 3.4, 3.84, -1.0), 0.145, STAHL, 12)
		_rohr(k, Vector3(-5.3, s * 2.6, -1.0), Vector3(5.3, s * 2.6, -1.0), 0.145, STAHL, 12)

	_kasten(k, Vector3(0, 0, -1.01), Vector3(0.36, 7.78, 0.35), DUNKEL, 0.035)
	_kasten(k, Vector3(0, 0, -1.0), Vector3(10.65, 0.34, 0.32), DUNKEL, 0.035)
	_kasten(k, Vector3(0, 0, -0.81), Vector3(0.82, 0.82, 0.16), ORANGE, 0.045)

	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var x := sx * 3.4
			var y := sy * 2.6
			var corner := Vector3(sx * 5.13, sy * 3.68, -0.94)
			var inner := Vector3(sx * 0.16, sy * 0.16, -0.90)
			var side := Vector3(sx * 5.18, 0, -0.94)
			var top := Vector3(0, sy * 3.75, -0.94)

			_rohr(k, corner, Vector3(x + sx * 0.57, y + sy * 0.55, 0.94), 0.17, STAHL, 12)
			_rohr(k, inner, Vector3(x - sx * 0.60, y - sy * 0.53, 0.91), 0.16, STAHL, 12)
			_rohr(k, side, Vector3(x + sx * 0.65, y - sy * 0.43, 0.94), 0.135, EISEN, 10)
			_rohr(k, top, Vector3(x - sx * 0.64, y + sy * 0.47, 0.94), 0.135, EISEN, 10)
			_rohr(k, Vector3(x, sy * 3.8, -0.94), Vector3(x, y + sy * 0.82, 0.95), 0.12, STAHL)
			_rohr(k, Vector3(sx * 5.25, y, -0.94), Vector3(x + sx * 0.82, y, 0.95), 0.12, STAHL)
			_rohr(k, Vector3(x, 0, -0.94), Vector3(x, y - sy * 0.82, 0.95), 0.12, STAHL)

			k.push(Vector3(sx * 4.98, sy * 3.49, -0.78), Vector3.ZERO, Vector3(sx, sy, 1))
			k.mat(BLECH, 0.48, 0.52).extrude(PackedVector2Array([
				Vector2(-0.76, 0.31), Vector2(0.34, 0.31),
				Vector2(0.34, -0.67), Vector2(0.10, -0.67),
				Vector2(-0.76, 0.08)
			]), 0.15, 0.022)
			k.pop()

			_kasten(k, Vector3(x, y, -0.80), Vector3(0.58, 0.58, 0.18), ORANGE, 0.035)
			_rohr(k, Vector3(x, y, -0.83), Vector3(x + sx * 0.79, y, 0.86), 0.105, DUNKEL)

			k.push(Vector3(x, y, 0), Vector3(90, 0, 0))
			_ring(k, 0.61, 1.03, 0.77, 1.05, STAHL, 24, 0.035)
			_ring(k, 0.63, 0.99, 1.015, 1.20, BLANK, 24, 0.025)
			_ring(k, 0.59, 0.70, 0.86, 1.15, DUNKEL, 24)
			for i: int in range(8):
				var a := TAU * float(i) / 8.0
				_sechskant(k, Vector3(cos(a) * 0.85, 1.055, sin(a) * 0.85), Vector3.UP, 0.065, DUNKEL)
				k.push(Vector3.ZERO, Vector3(0, i * 45, 0))
				_kasten(k, Vector3(0.94, 0.88, 0), Vector3(0.27, 0.32, 0.115), OCKER if i % 2 == 0 else EISEN, 0.016)
				k.pop()
			k.pop()

			_sechskant(k, Vector3(sx * 5.12, sy * 3.66, -0.705), Vector3.BACK, 0.075)
			_sechskant(k, Vector3(sx * 4.58, sy * 3.66, -0.705), Vector3.BACK, 0.075)

	for s: float in [-1.0, 1.0]:
		_rohr(k, Vector3(-2.51, s * 2.6, 0.89), Vector3(2.51, s * 2.6, 0.89), 0.115, STAHL)
		_rohr(k, Vector3(s * 3.4, -1.71, 0.89), Vector3(s * 3.4, 1.71, 0.89), 0.115, STAHL)
		_rohr(k, Vector3(0, s * 2.6, 0.89), Vector3(0, s * 0.18, -0.84), 0.105, EISEN)


# Bugplatte mit umlaufend abgeschrägtem Umriss und massiven Schleppaugen.

static func _bugpanzer(k: MeshKit) -> void:
	var kontur := PackedVector2Array([
		Vector2(-3.62, -2.9), Vector2(3.62, -2.9),
		Vector2(4.4, -2.12), Vector2(4.4, 2.12),
		Vector2(3.62, 2.9), Vector2(-3.62, 2.9),
		Vector2(-4.4, 2.12), Vector2(-4.4, -2.12)
	])
	k.mat(STAHL, 0.52, 0.56).push(Vector3(0, 0, 0.86))
	k.extrude(kontur, 0.68, 0.09).pop()

	_platte(k, Vector3(0, 0, 0.34), 8.25, 5.19, 0.55, 0.55, DUNKEL, 0.065)
	_platte(k, Vector3(0, 0, 0.035), 7.85, 4.85, 0.34, 0.43, BLECH, 0.045)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 3.99, 0, 0.10), Vector3(0.23, 4.05, 0.34), ORANGE, 0.045)
		_kasten(k, Vector3(0, s * 2.48, 0.15), Vector3(6.96, 0.17, 0.30), ORANGE, 0.03)
		for t: float in [-1.0, 1.0]:
			k.push(Vector3(3.69 * s, 2.22 * t, 0.16), Vector3(0, 0, -45.0 * s * t))
			_kasten(k, Vector3.ZERO, Vector3(0.22, 0.80, 0.32), ORANGE, 0.03)
			k.pop()

	# Drei horizontale Panzerreihen mit versetzten Stößen.
	for s: float in [-1.0, 1.0]:
		_platte(k, Vector3(s * 1.86, 1.52, -0.225), 3.59, 1.46, 0.31, 0.16, HELL, 0.04)
		_platte(k, Vector3(s * 1.86, -1.52, -0.225), 3.59, 1.45, 0.31, 0.16, BLECH, 0.04)
		_platte(k, Vector3(s * 2.66, 0, -0.315), 1.99, 1.46, 0.45, 0.13, CREME, 0.04)
		_platte(k, Vector3(s * 1.83, -0.775, -0.275), 3.50, 0.105, 0.27, 0.04, ORANGE, 0.012)

		# Lampentopf, gestufter Reflektor und Schutzbügel.
		var lp := Vector3(s * 2.35, 1.49, -0.405)
		_platte(k, lp, 1.32, 0.93, 0.19, 0.17, DUNKEL, 0.025)
		k.push(lp, Vector3(-90, 0, 0))
		_zylinder(k, Vector3(0, 0.12, 0), Vector3.UP, 0.396, 0.20, GUMMI, 24, 0.025)
		_ring(k, 0.275, 0.38, 0.18, 0.315, EISEN, 24, 0.018)
		k.mat(Color("ecf5dc"), 0.15, 0.19, 0.92)
		k.push(Vector3(0, 0.26, 0)).ellipsoid(Vector3(0.288, 0.105, 0.288), 20, 7).pop()
		for q: float in [-1.0, 1.0]:
			_rohr(k, Vector3(q * 0.14, 0.285, -0.315), Vector3(q * 0.14, 0.385, -0.22), 0.021, DUNKEL, 8)
			_rohr(k, Vector3(q * 0.14, 0.385, -0.22), Vector3(q * 0.14, 0.385, 0.22), 0.021, DUNKEL, 8)
			_rohr(k, Vector3(q * 0.14, 0.385, 0.22), Vector3(q * 0.14, 0.285, 0.315), 0.021, DUNKEL, 8)
		k.pop()

		_gitter(k, Vector3(s * 1.59, -1.55, -0.407), 2.03, 0.80, 6)

		# Jedes Auge ist eine geschlossene, quer stehende Lochplatte.
		_kasten(k, Vector3(s * 2.83, 0, -0.57), Vector3(0.78, 1.02, 0.25), STAHL, 0.06)
		k.push(Vector3(s * 2.83, 0, -0.855), Vector3(0, 90, 0))
		k.mat(ORANGE, 0.45, 0.56)
		k.frame(MeshKit.round_rect(0.69, 0.79, 0.30, 5), MeshKit.round_rect(0.34, 0.39, 0.16, 5), 0.25)
		k.pop()
		for t: float in [-1.0, 1.0]:
			_sechskant(k, Vector3(s * 2.83 + t * 0.27, 0.35, -0.69), Vector3.FORWARD, 0.056)
			_sechskant(k, Vector3(s * 2.83 + t * 0.27, -0.35, -0.69), Vector3.FORWARD, 0.056)

		for x: float in [0.30, 3.37]:
			for y: float in [-2.025, -1.045, 1.045, 2.025]:
				_sechskant(k, Vector3(s * x, y, -0.377), Vector3.FORWARD, 0.055, STAHL)

	_platte(k, Vector3(0, 0, -0.40), 3.20, 1.49, 0.58, 0.18, HELL, 0.065)
	_platte(k, Vector3(0, 0, -0.72), 2.75, 1.10, 0.18, 0.15, CREME, 0.035)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 1.15, 0, -0.85), Vector3(0.13, 0.89, 0.15), STAHL, 0.025)
		for t: float in [-1.0, 1.0]:
			_sechskant(k, Vector3(s * 1.15, t * 0.30, -0.92), Vector3.FORWARD, 0.052)
	for i: int in range(5):
		_kasten(k, Vector3((i - 2) * 0.30, 0, -0.83), Vector3(0.16, 0.60, 0.12), BLECH, 0.035)


# Dachkühler mit vier austauschbaren Lamellenkassetten.

static func _kuehlflaeche(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.065, 0), Vector3(4.52, 0.13, 8.50), STAHL, 0.035)
	_kasten(k, Vector3(0, 0.155, 0), Vector3(4.12, 0.10, 8.27), DUNKEL, 0.025)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 2.19, 0.17, 0), Vector3(0.32, 0.20, 8.41), HELL, 0.04)
		_zylinder(k, Vector3(s * 2.16, 0.362, 0), Vector3.BACK, 0.151, 8.18, BLAU, 16, 0.025)
		for t: float in [-1.0, 1.0]:
			_zylinder(k, Vector3(s * 2.16, 0.362, t * 4.065), Vector3.BACK, 0.178, 0.195, STAHL, 16, 0.018)
			_zylinder(k, Vector3(s * 2.16, 0.362, t * 4.168), Vector3.BACK, 0.115, 0.075, BLANK, 12, 0.01)
		for j: int in range(5):
			var z := (j - 2) * 1.99
			_zylinder(k, Vector3(s * 2.16, 0.362, z), Vector3.BACK, 0.183, 0.105, ORANGE, 12, 0.012)
			_kasten(k, Vector3(s * 2.16, 0.245, z), Vector3(0.36, 0.22, 0.14), STAHL, 0.02)

	for j: int in range(4):
		var z := (float(j) - 1.5) * 1.99
		_kasten(k, Vector3(0, 0.218, z), Vector3(3.95, 0.10, 1.86), GUMMI, 0.02)
		for i: int in range(25):
			var x := (i - 12) * 0.151
			var c := Color("596a70") if i % 5 != 0 else Color("829193")
			_kasten(k, Vector3(x, 0.396, z), Vector3(0.047, 0.326, 1.80), c, 0.009)
		for s: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 1.944, 0.375, z), Vector3(0.116, 0.36, 1.88), STAHL, 0.016)
			_rohr(k, Vector3(s * 1.84, 0.36, z), Vector3(s * 2.16, 0.36, z), 0.073, BLAU)
		_kasten(k, Vector3(0, 0.551, z), Vector3(3.95, 0.072, 0.075), EISEN, 0.012)

	for j: int in range(5):
		var z := (j - 2) * 1.99
		_kasten(k, Vector3(0, 0.39, z), Vector3(4.12, 0.42, 0.12), BLECH, 0.022)
		for s: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 1.75, 0.531, z), Vector3(0.25, 0.12, 0.19), OCKER, 0.015)
			_sechskant(k, Vector3(s * 1.75, 0.547, z), Vector3.UP, 0.048, DUNKEL)


# Dachaufbau. Tür und Leiter liegen auf der Steuerbordseite.

static func _aufbau(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.075, 0), Vector3(3.4, 0.15, 11.2), STAHL, 0.035)
	_kasten(k, Vector3(0, 0.745, 0), Vector3(3.04, 1.26, 10.96), BLECH, 0.075)
	_kasten(k, Vector3(0, 1.385, 0), Vector3(3.27, 0.15, 11.11), STAHL, 0.035)
	_kasten(k, Vector3(0, 1.458, 0), Vector3(3.12, 0.075, 10.98), HELL, 0.025)

	for s: float in [-1.0, 1.0]:
		for i: int in range(6):
			var z := (float(i) - 2.5) * 1.79
			if s > 0.0 and i == 2:
				continue
			_kasten(k, Vector3(s * 1.525, 0.748, z), Vector3(0.065, 1.11, 1.745), HELL if i % 3 != 1 else CREME, 0.018)
		for i: int in range(7):
			var z := (i - 3) * 1.79
			_kasten(k, Vector3(s * 1.551, 0.745, z), Vector3(0.09, 1.19, 0.055), STAHL, 0.009)

		for t: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 1.49, 0.75, t * 5.415), Vector3(0.15, 1.25, 0.14), STAHL, 0.022)
			_kasten(k, Vector3(s * 1.51, 1.26, t * 5.415), Vector3(0.16, 0.16, 0.16), ORANGE, 0.018)

	# Seitliche Wartungstür, eingefasste Dichtung und Verriegelung.
	k.push(Vector3(1.545, 0.735, -0.895), Vector3(0, -90, 0))
	_platte(k, Vector3.ZERO, 1.34, 1.17, 0.10, 0.11, GUMMI, 0.018)
	_platte(k, Vector3(0, 0, -0.055), 1.23, 1.065, 0.085, 0.09, CREME, 0.018)
	_platte(k, Vector3(0, 0.13, -0.10), 0.91, 0.54, 0.045, 0.075, BLECH, 0.008)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(-0.56, s * 0.345, -0.095), Vector3(0.15, 0.18, 0.09), STAHL, 0.015)
		_zylinder(k, Vector3(-0.57, s * 0.345, -0.116), Vector3.UP, 0.043, 0.24, EISEN, 10)
		_sechskant(k, Vector3(0.52, s * 0.40, -0.10), Vector3.FORWARD, 0.031, STAHL)
	_kasten(k, Vector3(0.41, -0.13, -0.107), Vector3(0.18, 0.30, 0.085), DUNKEL, 0.018)
	_kasten(k, Vector3(0.36, -0.13, -0.142), Vector3(0.24, 0.058, 0.025), OCKER, 0.008)
	k.pop()

	# Gerichtete Lüftungsschlitze an beiden Stirnflächen.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.76, s * 5.48), Vector3(0, 180 if s > 0.0 else 0, 0))
		for t: float in [-1.0, 1.0]:
			_gitter(k, Vector3(t * 0.72, 0, -0.006), 1.20, 0.82, 6)
		k.pop()

	# Kabelkanal mit abnehmbaren Deckeln und abgesetzten Leitungen.
	_kasten(k, Vector3(-1.58, 0.47, 0), Vector3(0.15, 0.29, 10.43), DUNKEL, 0.022)
	for i: int in range(5):
		_kasten(k, Vector3(-1.66, 0.47, (i - 2) * 2.06), Vector3(0.063, 0.235, 1.95), BLECH, 0.012)
	for i: int in range(2):
		var y := 0.75 + i * 0.12
		_rohr(k, Vector3(-1.59, y, -5.15), Vector3(-1.59, y, 5.15), 0.042, GELB if i == 0 else DATEN, 8)
	for i: int in range(7):
		_kasten(k, Vector3(-1.594, 0.82, (i - 3) * 1.65), Vector3(0.15, 0.34, 0.075), STAHL, 0.012)

	# Leiter und kurze, über die Dachkante zurückgeführte Holme.
	for s: float in [-1.0, 1.0]:
		var z := 3.55 + s * 0.34
		_rohr(k, Vector3(1.654, 0.17, z), Vector3(1.654, 1.53, z), 0.035, STAHL)
		_bogen(k, PackedVector3Array([
			Vector3(1.654, 1.42, z), Vector3(1.654, 1.59, z),
			Vector3(1.55, 1.67, z), Vector3(1.40, 1.65, z),
			Vector3(1.36, 1.47, z)
		]), 0.032, OCKER)
		for y: float in [0.25, 1.23]:
			_kasten(k, Vector3(1.60, y, z), Vector3(0.16, 0.085, 0.10), ORANGE, 0.012)
	for i: int in range(5):
		var y := 0.28 + i * 0.255
		_rohr(k, Vector3(1.655, y, 3.19), Vector3(1.655, y, 3.91), 0.027, BLANK, 8)

	# Niedriger Dachhandlauf und verschraubte Inspektionsdeckel.
	for s: float in [-1.0, 1.0]:
		_rohr(k, Vector3(s * 1.31, 1.765, -5.12), Vector3(s * 1.31, 1.765, 5.12), 0.035, STAHL, 12)
		for i: int in range(7):
			var z := (i - 3) * 1.70
			_rohr(k, Vector3(s * 1.31, 1.45, z), Vector3(s * 1.31, 1.766, z), 0.033, STAHL)
			_kasten(k, Vector3(s * 1.31, 1.51, z), Vector3(0.16, 0.075, 0.16), ORANGE, 0.012)
	for i: int in range(3):
		var z := (i - 1) * 3.25
		_kasten(k, Vector3(0, 1.506, z), Vector3(1.84, 0.065, 2.34), DUNKEL, 0.023)
		_kasten(k, Vector3(0, 1.549, z), Vector3(1.72, 0.065, 2.22), BLECH, 0.022)
		for s: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 0.60, 1.585, z), Vector3(0.055, 0.055, 1.91), HELL, 0.01)


# Gittermast mit vier verjüngten Eckstielen und schwenkbarer Schüssel.

static func _mast(k: MeshKit) -> void:
	_zylinder(k, Vector3(0, 0.095, 0), Vector3.UP, 1.20, 0.19, STAHL, 32, 0.035)
	_zylinder(k, Vector3(0, 0.225, 0), Vector3.UP, 0.91, 0.15, BLECH, 24, 0.025)
	_zylinder(k, Vector3(0, 0.36, 0), Vector3.UP, 0.58, 0.19, DUNKEL, 20, 0.025)
	for i: int in range(12):
		var a := TAU * float(i) / 12.0
		_sechskant(k, Vector3(1.04 * cos(a), 0.186, 1.04 * sin(a)), Vector3.UP, 0.052)

	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_rohr(k, Vector3(0.55, 0.22, 0.55), Vector3(0.235, 5.12, 0.235), 0.068, STAHL, 12)
		_rohr(k, Vector3(0.78, 0.15, 0.42), Vector3(0.47, 1.31, 0.47), 0.075, EISEN)
		_kasten(k, Vector3(0.55, 0.34, 0.55), Vector3(0.19, 0.21, 0.19), ORANGE, 0.022)
		for j: int in range(6):
			var y0 := 0.42 + j * 0.75
			var y1 := y0 + 0.75
			var r0 := 0.55 - (y0 - 0.22) * 0.315 / 4.90
			var r1 := 0.55 - (y1 - 0.22) * 0.315 / 4.90
			var sign_x := 1.0 if j % 2 == 0 else -1.0
			_rohr(k, Vector3(-r0, y0, r0), Vector3(r0, y0, r0), 0.042, EISEN, 8)
			_rohr(k, Vector3(sign_x * r0, y0, r0), Vector3(-sign_x * r1, y1, r1), 0.036, STAHL, 8)
			_kasten(k, Vector3(r0, y0, r0), Vector3(0.14, 0.14, 0.14), BLECH, 0.012)
		k.pop()

	_rohr(k, Vector3(0, 0.35, 0), Vector3(0, 5.22, 0), 0.085, DATEN, 10)
	_rohr(k, Vector3(0.11, 0.35, 0), Vector3(0.11, 5.20, 0), 0.035, GELB, 8)
	_zylinder(k, Vector3(0, 4.99, 0), Vector3.UP, 0.46, 0.19, STAHL, 20, 0.025)
	_zylinder(k, Vector3(0, 5.145, 0), Vector3.UP, 0.32, 0.18, OCKER, 20, 0.02)
	_zylinder(k, Vector3(0, 5.34, 0), Vector3.RIGHT, 0.21, 0.83, DUNKEL, 16, 0.025)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.30, 5.27, 0), Vector3(0.15, 0.42, 0.25), STAHL, 0.025)
		_zylinder(k, Vector3(s * 0.425, 5.34, 0), Vector3.RIGHT, 0.119, 0.075, ORANGE, 12, 0.01)

	# Die Schüssel ist eine geschlossene Schale mit 45 mm Bodenstärke.
	k.push(Vector3(0, 5.41, 0), Vector3(-32, 0, 0))
	k.mat(HELL, 0.48, 0.49).lathe(PackedVector2Array([
		Vector2(0, -0.12), Vector2(0.18, -0.12),
		Vector2(0.40, -0.075), Vector2(0.65, 0.015),
		Vector2(0.88, 0.15), Vector2(1.06, 0.30),
		Vector2(1.10, 0.36), Vector2(1.085, 0.405),
		Vector2(1.035, 0.395), Vector2(0.85, 0.21),
		Vector2(0.62, 0.078), Vector2(0.38, -0.015),
		Vector2(0.16, -0.065), Vector2(0, -0.065),
		Vector2(0, -0.12)
	]), 32, 42.0)
	k.mat(STAHL, 0.63, 0.42).push(Vector3(0, 0.36, 0)).torus(1.083, 0.038, 32, 8).pop()
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 120 * i, 0))
		_rohr(k, Vector3(0.91, 0.232, 0), Vector3(0.055, 0.85, 0), 0.025, EISEN, 8)
		k.pop()
	_zylinder(k, Vector3(0, 0.84, 0), Vector3.UP, 0.125, 0.19, DUNKEL, 16, 0.02)
	_zylinder(k, Vector3(0, 0.94, 0), Vector3.UP, 0.083, 0.08, OCKER, 12, 0.012)
	k.pop()

	# Stabantennen am rückwärtigen Ausleger.
	_kasten(k, Vector3(0, 4.51, 0.59), Vector3(1.65, 0.13, 0.17), STAHL, 0.022)
	for s: float in [-1.0, 1.0]:
		_rohr(k, Vector3(s * 0.28, 4.07, 0.28), Vector3(s * 0.75, 4.51, 0.59), 0.042, STAHL)
		_zylinder(k, Vector3(s * 0.74, 4.64, 0.59), Vector3.UP, 0.087, 0.22, GUMMI, 12, 0.014)
		_rohr(k, Vector3(s * 0.74, 4.70, 0.59), Vector3(s * 0.82, 6.16 + s * 0.14, 0.86), 0.019, BLANK, 8)
		_zylinder(k, Vector3(s * 0.74, 4.74, 0.59), Vector3.UP, 0.056, 0.08, OCKER, 10, 0.01)

	_rohr(k, Vector3(0, 4.50, 0.59), Vector3(0, 5.13, 1.03), 0.055, STAHL)
	_rohr(k, Vector3(0, 5.10, 1.03), Vector3(0, 6.79, 1.03), 0.045, STAHL, 12)
	_zylinder(k, Vector3(0, 6.77, 1.03), Vector3.UP, 0.119, 0.12, DUNKEL, 16, 0.014)
	k.mat(Color("ff4937"), 0.12, 0.22, 1.0)
	k.push(Vector3(0, 6.88, 1.03)).ellipsoid(Vector3(0.092, 0.12, 0.092), 16, 8).pop()


# Ladetor. Die lichte Kontur bleibt über die gesamte Tiefe frei.

static func _torrahmen(k: MeshKit) -> void:
	var aussen := PackedVector2Array([
		Vector2(-2.5, -2.6), Vector2(2.5, -2.6),
		Vector2(2.5, 2.6), Vector2(-2.5, 2.6)
	])
	var innen := PackedVector2Array([
		Vector2(-2.1, -2.2), Vector2(2.1, -2.2),
		Vector2(2.1, 2.2), Vector2(-2.1, 2.2)
	])
	k.mat(STAHL, 0.50, 0.52).push(Vector3(0, 0, 0.095))
	k.frame(aussen, innen, 0.31).pop()

	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 2.31, 0, -0.085), Vector3(0.34, 5.03, 0.13), BLECH, 0.025)
		_kasten(k, Vector3(s * 2.22, 0, -0.157), Vector3(0.21, 4.40, 0.055), GUMMI, 0.008)
		_kasten(k, Vector3(s * 2.427, 0, -0.16), Vector3(0.074, 4.88, 0.075), DUNKEL, 0.012)

		# Aufgesetzte, durchgefärbte Warnstreifen.
		for i: int in range(11):
			var y := -1.99 + i * 0.391
			k.push(Vector3(s * 2.22, y, -0.192))
			k.mat(GELB, 0.24, 0.63).extrude(PackedVector2Array([
				Vector2(-0.09, -0.135 - s * 0.042),
				Vector2(0.09, -0.135 + s * 0.042),
				Vector2(0.09, 0.075 + s * 0.042),
				Vector2(-0.09, 0.075 - s * 0.042)
			]), 0.035, 0.004)
			k.pop()

		for i: int in range(7):
			_sechskant(k, Vector3(s * 2.427, (i - 3) * 0.74, -0.195), Vector3.FORWARD, 0.037)

		# Oberer und unterer Laufkanal mit zwei parallelen Lippen.
		_kasten(k, Vector3(0, s * 2.412, -0.085), Vector3(4.28, 0.34, 0.135), DUNKEL, 0.018)
		for t: float in [-1.0, 1.0]:
			_kasten(k, Vector3(0, s * 2.405 + t * 0.105, -0.175), Vector3(4.30, 0.064, 0.15), EISEN, 0.012)
		_rohr(k, Vector3(-2.16, s * 2.405, -0.158), Vector3(2.16, s * 2.405, -0.158), 0.036, BLANK, 10)

		for t: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 2.30, t * 2.385, -0.10), Vector3(0.37, 0.35, 0.16), STAHL, 0.03)
			_sechskant(k, Vector3(s * 2.405, t * 2.49, -0.178), Vector3.FORWARD, 0.035, BLANK)

		# Eingelassene Warnleuchte mit vorstehender Schutzblende.
		var p := Vector3(s * 2.29, 2.365, -0.175)
		_zylinder(k, p, Vector3.FORWARD, 0.145, 0.09, GUMMI, 20, 0.013)
		k.mat(Color("ffad35"), 0.08, 0.23, 0.95)
		k.push(Vector3(p.x, p.y, -0.212)).ellipsoid(Vector3(0.104, 0.104, 0.038), 20, 8).pop()
		_kasten(k, Vector3(p.x, 2.515, -0.19), Vector3(0.30, 0.045, 0.115), OCKER, 0.008)


# Erhabene, massive Buchstaben. Die Leserichtung ist die Ansicht von -Z.

static func _tor_schrift(k: MeshKit) -> void:
	k.mat(CREME, 0.23, 0.65)
	k.push(Vector3(0, 0.32, -0.063), Vector3(0, 180, 0))

	k.push(Vector3(-0.44, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.18, 0.25), Vector2(0.18, 0.25),
		Vector2(0.18, 0.163), Vector2(0.047, 0.163),
		Vector2(0.047, -0.25), Vector2(-0.047, -0.25),
		Vector2(-0.047, 0.163), Vector2(-0.18, 0.163)
	]), 0.035, 0.004)
	k.pop()

	k.frame(MeshKit.round_rect(0.35, 0.50, 0.115, 4), MeshKit.round_rect(0.17, 0.324, 0.052, 4), 0.035)

	k.push(Vector3(0.44, 0.102, 0))
	k.frame(MeshKit.round_rect(0.35, 0.296, 0.085, 4), MeshKit.round_rect(0.174, 0.133, 0.037, 4), 0.035)
	k.pop()
	k.box(Vector3(0.087, 0.238, 0.036), 0.004, Vector3(0.3085, -0.131, 0))
	k.push(Vector3(0.522, -0.132, 0.001), Vector3(0, 0, 31))
	k.box(Vector3(0.091, 0.258, 0.035), 0.004)
	k.pop()
	k.pop()


static func _torfluegel(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0, 0.055), Vector3(2.09, 4.46, 0.11), STAHL, 0.022)
	_platte(k, Vector3(0, 0, -0.005), 1.93, 4.23, 0.074, 0.095, BLECH, 0.012)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 1.0325, 0, 0.015), Vector3(0.085, 4.5, 0.16), GUMMI, 0.014)
		_kasten(k, Vector3(s * 0.943, 0, -0.037), Vector3(0.095, 4.34, 0.09), HELL, 0.012)
		_kasten(k, Vector3(0, s * 2.165, -0.03), Vector3(1.91, 0.13, 0.09), STAHL, 0.012)
		_kasten(k, Vector3(0, s * 2.158, -0.075), Vector3(1.80, 0.055, 0.035), OCKER, 0.006)
		for i: int in range(8):
			_sechskant(k, Vector3(s * 0.945, -1.99 + i * 0.565, -0.081), Vector3.FORWARD, 0.026, DUNKEL)

	for i: int in range(10):
		var y := -1.89 + i * 0.415
		if y > -0.12 and y < 0.76:
			continue
		_platte(k, Vector3(0, y, -0.043), 1.66, 0.225, 0.068, 0.085, HELL, 0.014)
		_kasten(k, Vector3(0, y - 0.024, -0.076), Vector3(1.43, 0.066, 0.035), BLECH, 0.01)

	_platte(k, Vector3(0, 0.32, -0.042), 1.68, 0.76, 0.042, 0.085, GRUEN, 0.008)
	_tor_schrift(k)

	# Griffmulde und eingelassener Bügel.
	_platte(k, Vector3(-0.63, -0.50, -0.067), 0.32, 0.65, 0.045, 0.075, DUNKEL, 0.008)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(-0.63, -0.50 + s * 0.21, -0.087), Vector3(0.15, 0.085, 0.04), OCKER, 0.007)
	_rohr(k, Vector3(-0.63, -0.725, -0.088), Vector3(-0.63, -0.275, -0.088), 0.022, BLANK, 12)

	# Rückseitige Verstärkungen bleiben innerhalb der Anschlagfläche.
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.71, 0, 0.087), Vector3(0.095, 4.21, 0.044), DUNKEL, 0.008)


# Andockring. Der Innendurchmesser ist auf die Apothemweite ausgelegt.

static func _andockkragen(k: MeshKit) -> void:
	var frei := 0.80 / cos(PI / 48.0)
	_ring(k, frei, 1.50, 0.0, 0.13, STAHL, 48, 0.022)
	_ring(k, frei + 0.012, 1.31, 0.105, 0.26, BLECH, 48, 0.018)
	_ring(k, frei, 1.035, 0.235, 0.415, DUNKEL, 48, 0.018)
	_ring(k, frei + 0.01, 0.988, 0.39, 0.47, GUMMI, 48, 0.014)
	_ring(k, 1.045, 1.215, 0.23, 0.335, EISEN, 40, 0.016)
	k.mat(GUMMI, 0.08, 0.73)
	k.push(Vector3(0, 0.455, 0)).torus(0.911, 0.039, 48, 8).pop()

	for i: int in range(16):
		var a := TAU * (float(i) + 0.5) / 16.0
		_sechskant(k, Vector3(cos(a) * 1.392, 0.127, sin(a) * 1.392), Vector3.UP, 0.044, BLANK)

	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_kasten(k, Vector3(1.262, 0.233, 0), Vector3(0.395, 0.24, 0.45), STAHL, 0.035)
		for s: float in [-1.0, 1.0]:
			_kasten(k, Vector3(1.268, 0.351, s * 0.171), Vector3(0.30, 0.245, 0.095), ORANGE, 0.018)
			_zylinder(k, Vector3(1.27, 0.397, s * 0.223), Vector3.BACK, 0.078, 0.063, EISEN, 12, 0.01)
			_sechskant(k, Vector3(1.27, 0.397, s * 0.25), Vector3(0, 0, s), 0.043, DUNKEL)

		_zylinder(k, Vector3(1.27, 0.397, 0), Vector3.BACK, 0.072, 0.43, BLANK, 12, 0.008)
		k.mat(STAHL, 0.62, 0.48)
		k.extrude(PackedVector2Array([
			Vector2(1.135, 0.314), Vector2(1.355, 0.314),
			Vector2(1.39, 0.46), Vector2(1.32, 0.57),
			Vector2(1.24, 0.60), Vector2(0.99, 0.60),
			Vector2(0.945, 0.555), Vector2(0.945, 0.495),
			Vector2(1.16, 0.485)
		]), 0.235, 0.018)
		_kasten(k, Vector3(1.055, 0.50, 0), Vector3(0.20, 0.06, 0.22), GUMMI, 0.012)
		k.pop()


# Positionslampen mit gerippter Fresnelhaube und geschlossenem Schutzkorb.

static func _poslampe_rot(k: MeshKit) -> void:
	_poslampe(k, Color("f23b30"), Color("a42620"), 0.0)


static func _poslampe_gruen(k: MeshKit) -> void:
	_poslampe(k, Color("47e98b"), Color("218251"), 45.0)


static func _poslampe(k: MeshKit, licht: Color, glas: Color, winkel: float) -> void:
	_zylinder(k, Vector3(0, 0.021, 0), Vector3.UP, 0.15, 0.042, STAHL, 24, 0.006)
	_zylinder(k, Vector3(0, 0.053, 0), Vector3.UP, 0.125, 0.04, GUMMI, 20, 0.005)
	_zylinder(k, Vector3(0, 0.080, 0), Vector3.UP, 0.131, 0.035, EISEN, 24, 0.005)
	_zylinder(k, Vector3(0, 0.102, 0), Vector3.UP, 0.107, 0.027, glas, 20, 0.004)

	k.mat(licht, 0.06, 0.20, 0.95)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.093), Vector2(0.088, 0.093),
		Vector2(0.099, 0.113), Vector2(0.099, 0.228),
		Vector2(0.095, 0.249), Vector2(0.082, 0.269),
		Vector2(0.060, 0.286), Vector2(0.033, 0.296),
		Vector2(0, 0.30), Vector2(0, 0.093)
	]), 24, 42.0)

	for i: int in range(4):
		var y := 0.129 + i * 0.029
		k.mat(glas, 0.12, 0.29, 0.58).push(Vector3(0, y, 0))
		k.torus(0.098, 0.006, 20, 6).pop()

	k.push(Vector3.ZERO, Vector3(0, winkel, 0))
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		k.mat(STAHL, 0.65, 0.43).tube(PackedVector3Array([
			Vector3(0.121, 0.075, 0),
			Vector3(0.121, 0.232, 0),
			Vector3(0.115, 0.266, 0),
			Vector3(0.098, 0.292, 0),
			Vector3(0.074, 0.314, 0),
			Vector3(0.043, 0.329, 0),
			Vector3(0, 0.335, 0)
		]), 0.009, 8)
		k.pop()
	k.pop()
	k.mat(STAHL, 0.62, 0.43).push(Vector3(0, 0.218, 0)).torus(0.121, 0.008, 24, 8).pop()
	_zylinder(k, Vector3(0, 0.335, 0), Vector3.UP, 0.034, 0.030, DUNKEL, 16, 0.004)
	for i: int in range(4):
		var a := TAU * (float(i) + 0.5) / 4.0
		_sechskant(k, Vector3(0.135 * cos(a), 0.041, 0.135 * sin(a)), Vector3.UP, 0.0105)


# Außenhandlauf mit zwei geschmiedeten Füßen und gebogenen Rohrenden.

static func _handlauf(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 0.92
		_kasten(k, Vector3(x, 0.0175, 0), Vector3(0.16, 0.035, 0.16), STAHL, 0.009)
		_zylinder(k, Vector3(x, 0.041, 0), Vector3.UP, 0.055, 0.034, ORANGE, 20, 0.006)
		_zylinder(k, Vector3(x, 0.065, 0), Vector3.UP, 0.039, 0.029, DUNKEL, 16, 0.004)
		for t: float in [-1.0, 1.0]:
			for q: float in [-1.0, 1.0]:
				_sechskant(k, Vector3(x + t * 0.055, 0.034, q * 0.055), Vector3.UP, 0.011, BLANK)

	var p := PackedVector3Array()
	p.push_back(Vector3(-0.92, 0.049, 0))
	p.push_back(Vector3(-0.92, 0.078, 0))
	for i: int in range(13):
		var a := PI - PI * 0.5 * float(i) / 12.0
		p.push_back(Vector3(-0.864 + 0.056 * cos(a), 0.08 + 0.056 * sin(a), 0))
	p.push_back(Vector3(0.864, 0.136, 0))
	for i: int in range(1, 13):
		var a := PI * 0.5 * (1.0 - float(i) / 12.0)
		p.push_back(Vector3(0.864 + 0.056 * cos(a), 0.08 + 0.056 * sin(a), 0))
	p.push_back(Vector3(0.92, 0.049, 0))
	k.mat(BLECH, 0.64, 0.43).tube(p, 0.024, 16)

	# Griffige Manschetten mit eingelassenen Abschlussringen.
	for s: float in [-1.0, 1.0]:
		_zylinder(k, Vector3(s * 0.61, 0.134, 0), Vector3.RIGHT, 0.026, 0.30, GUMMI, 16, 0.004)
		for t: float in [-1.0, 1.0]:
			_zylinder(k, Vector3(s * 0.61 + t * 0.146, 0.134, 0), Vector3.RIGHT, 0.0275, 0.022, OCKER, 16, 0.003)

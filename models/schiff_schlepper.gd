extends RefCounted

const OCKER := Color("ce832c")
const GELB := Color("e6a438")
const ORANGE := Color("ad5627")
const PANZER := Color("59676b")
const HELL := Color("89928e")
const STAHL := Color("758086")
const EISEN := Color("39454b")
const DUNKEL := Color("222c32")
const GUMMI := Color("141c21")
const GLAS := Color("10252f")
const KUPFER := Color("a5653d")
const WEISS := Color("e1ddc6")
const LICHT := Color("ffe6ac")
const CYAN := Color("74d5cf")
const ROT := Color("e3492b")


static func ids() -> PackedStringArray:
	return ["schlepper", "schlepper_klaue", "schlepper_gondel"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"schlepper":
			_schlepper(k)
		"schlepper_klaue":
			_klaue(k)
		"schlepper_gondel":
			_gondel(k)
	return k.recenter()


# Gedrehte Teile mit der Laengsachse entlang Z.
static func _zylinder_z(k: MeshKit, p: Vector3, r: float, l: float,
		farbe: Color, seiten: int = 16, fase: float = 0.008) -> void:
	k.mat(farbe, 0.68, 0.39)
	k.push_dir(p, Vector3.BACK).cyl(r, l, seiten, fase).pop()


static func _stange(k: MeshKit, a: Vector3, b: Vector3, r: float,
		farbe: Color, seiten: int = 10) -> void:
	k.mat(farbe, 0.72, 0.36)
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), seiten, 0.005)
	k.pop()


static func _niet(k: MeshKit, p: Vector3, n: Vector3, r: float) -> void:
	k.mat(HELL, 0.78, 0.4)
	k.push_dir(p + n.normalized() * r * 0.15, n)
	k.cyl(r, r * 0.7, 8, r * 0.13)
	k.pop()


static func _schrift(k: MeshKit, p: Vector3, rot: Vector3,
		inhalt: String, hoehe: float, farbe: Color) -> void:
	k.mat(farbe, 0.05, 0.72)
	k.push(p, rot).label(inhalt, hoehe).pop()


# Die Gondel besteht aus einer geschlossenen Druckhuelle, zwei Spannreifen,
# einem geschuetzten Ansaugkopf und einer tiefen, offenen Schubduese.
static func _gondel(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	k.mat(EISEN, 0.65, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.23),
		Vector2(0.39, -1.23),
		Vector2(0.50, -1.18),
		Vector2(0.59, -1.04),
		Vector2(0.625, -0.88),
		Vector2(0.625, 0.58),
		Vector2(0.59, 0.75),
		Vector2(0.49, 0.86),
		Vector2(0.43, 0.90),
		Vector2(0, 0.90)
	]), 20, 42.0)

	k.mat(OCKER, 0.36, 0.5)
	k.lathe(PackedVector2Array([
		Vector2(0.605, -0.91),
		Vector2(0.645, -0.88),
		Vector2(0.654, -0.80),
		Vector2(0.654, 0.40),
		Vector2(0.64, 0.48),
		Vector2(0.61, 0.50)
	]), 20)

	for y: float in [-0.74, 0.34]:
		k.mat(DUNKEL, 0.48, 0.53)
		k.push(Vector3(0, y, 0)).cyl(0.675, 0.147, 20, 0.009).pop()
		k.mat(STAHL, 0.76, 0.38)
		k.push(Vector3(0, y, 0)).cyl(0.70, 0.094, 20, 0.013).pop()

	# Laengsrippen und die Verschluesse der beiden Spannreifen.
	for i: int in 6:
		k.push(Vector3.ZERO, Vector3(0, i * 60.0 + 30.0, 0))
		k.mat(ORANGE if i == 2 else GELB, 0.38, 0.48)
		k.box(Vector3(0.105, 0.91, 0.043), 0.012, Vector3(0, -0.2, 0.653))
		k.mat(EISEN, 0.72, 0.42)
		k.box(Vector3(0.14, 0.135, 0.049), 0.012, Vector3(0, 0.34, 0.667))
		k.pop()

	# Vorderer Schutzring mit eingezogenem Sieb.
	k.mat(PANZER, 0.62, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.37, -1.30),
		Vector2(0.47, -1.30),
		Vector2(0.51, -1.265),
		Vector2(0.565, -1.12),
		Vector2(0.51, -1.09),
		Vector2(0.37, -1.20),
		Vector2(0.37, -1.30)
	]), 20, 32.0)

	k.mat(GUMMI, 0.22, 0.75)
	k.push(Vector3(0, -1.235, 0)).cyl(0.377, 0.025, 20, 0.004).pop()
	k.mat(STAHL, 0.68, 0.43)
	for j: int in 5:
		var x: float = (j - 2) * 0.126
		var l: float = 2.0 * sqrt(0.365 * 0.365 - x * x)
		k.box(Vector3(0.036, 0.042, l), 0.006, Vector3(x, -1.265, 0))

	# Dunkler Hals und aufgeweitete, innen zuruecklaufende Duese.
	k.mat(GUMMI, 0.35, 0.68)
	k.push(Vector3(0, 0.90, 0)).cyl(0.444, 0.055, 20, 0.008).pop()
	k.mat(Color("514b45"), 0.82, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0.47, 0.72),
		Vector2(0.515, 0.77),
		Vector2(0.51, 0.88),
		Vector2(0.55, 1.08),
		Vector2(0.63, 1.25),
		Vector2(0.63, 1.30),
		Vector2(0.558, 1.30),
		Vector2(0.535, 1.26),
		Vector2(0.425, 1.04),
		Vector2(0.365, 0.90)
	]), 20, 34.0)

	k.mat(HELL, 0.83, 0.35)
	k.lathe(PackedVector2Array([
		Vector2(0.605, 1.20),
		Vector2(0.646, 1.23),
		Vector2(0.646, 1.278),
		Vector2(0.627, 1.296)
	]), 20)

	k.mat(KUPFER, 0.78, 0.43)
	k.push(Vector3(0, 0.845, 0)).torus(0.511, 0.036, 20, 6).pop()
	k.mat(Color("477e82"), 0.42, 0.42, 0.27)
	k.push(Vector3(0, 0.938, 0)).torus(0.305, 0.022, 16, 5).pop()
	k.pop()


# Austauschbarer Greifer. Die Backen greifen mit versetzten Stahlzaehnen
# um das Werkstueck, die Kolben liegen hinter den geschuetzten Gelenken.
static func _klaue(k: MeshKit) -> void:
	k.mat(STAHL, 0.82, 0.28)
	k.push(Vector3(0, 0.485, 0)).sphere(0.315, 20, 12).pop()

	k.mat(EISEN, 0.7, 0.42)
	k.push(Vector3(0, 0.335, 0))
	k.lathe(PackedVector2Array([
		Vector2(0.19, -0.18),
		Vector2(0.255, -0.16),
		Vector2(0.298, -0.105),
		Vector2(0.323, -0.015),
		Vector2(0.32, 0.035),
		Vector2(0.289, 0.055),
		Vector2(0.267, -0.035),
		Vector2(0.19, -0.18)
	]), 20)
	k.pop()

	k.mat(ORANGE, 0.42, 0.48)
	k.push(Vector3(0, 0.205, 0)).cyl(0.273, 0.13, 16, 0.018).pop()
	k.mat(DUNKEL, 0.68, 0.49)
	k.box(Vector3(0.73, 0.235, 0.385), 0.047, Vector3(0, 0.089, 0))

	var backe := PackedVector2Array([
		Vector2(0.125, 0.095),
		Vector2(0.245, 0.175),
		Vector2(0.355, 0.145),
		Vector2(0.59, -0.065),
		Vector2(0.716, -0.245),
		Vector2(0.697, -0.36),
		Vector2(0.476, -0.695),
		Vector2(0.335, -0.776),
		Vector2(0.275, -0.718),
		Vector2(0.345, -0.575),
		Vector2(0.484, -0.316),
		Vector2(0.472, -0.238),
		Vector2(0.245, -0.082),
		Vector2(0.143, -0.052)
	])
	var wange := PackedVector2Array([
		Vector2(0.19, 0.104),
		Vector2(0.266, 0.131),
		Vector2(0.333, 0.105),
		Vector2(0.555, -0.094),
		Vector2(0.647, -0.237),
		Vector2(0.628, -0.322),
		Vector2(0.535, -0.369),
		Vector2(0.514, -0.215),
		Vector2(0.286, -0.043),
		Vector2(0.194, -0.025)
	])
	var zahn := PackedVector2Array([
		Vector2(0.433, -0.49),
		Vector2(0.52, -0.558),
		Vector2(0.473, -0.705),
		Vector2(0.324, -0.80),
		Vector2(0.228, -0.779),
		Vector2(0.257, -0.704),
		Vector2(0.325, -0.665)
	])

	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(s, 1, 1))
		k.mat(OCKER, 0.42, 0.52)
		k.extrude(backe, 0.258, 0.022, 24.0)

		for f: float in [-1.0, 1.0]:
			k.mat(GELB, 0.38, 0.48)
			k.push(Vector3(0, 0, f * 0.135)).extrude(wange, 0.031, 0.008).pop()

		k.mat(STAHL, 0.81, 0.37)
		k.extrude(zahn, 0.284, 0.012, 23.0)
		k.mat(DUNKEL, 0.73, 0.44)
		for j: int in 3:
			k.push(Vector3(0.306 + j * 0.042, -0.69 + j * 0.068, 0),
				Vector3(0, 0, -31))
			k.box(Vector3(0.082, 0.032, 0.293), 0.005)
			k.pop()

		_zylinder_z(k, Vector3(0.265, 0.041, 0), 0.115, 0.414, EISEN, 14)
		_zylinder_z(k, Vector3(0.265, 0.041, -0.212), 0.079, 0.039, HELL, 12)
		_zylinder_z(k, Vector3(0.265, 0.041, -0.236), 0.042, 0.025, DUNKEL, 6)
		_zylinder_z(k, Vector3(0.58, -0.254, -0.155), 0.049, 0.03, HELL, 8)

		_stange(k, Vector3(0.085, 0.123, 0.19),
			Vector3(0.381, -0.091, 0.19), 0.068, EISEN)
		_stange(k, Vector3(0.341, -0.062, 0.19),
			Vector3(0.565, -0.272, 0.19), 0.036, HELL)

		k.mat(GUMMI, 0.12, 0.69)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(0.113, 0.253, 0.143),
			Vector3(0.316, 0.212, 0.218),
			Vector3(0.455, 0.082, 0.232),
			Vector3(0.413, -0.089, 0.198)
		]), 3), 0.022, 7)
		k.pop()

	k.mat(PANZER, 0.63, 0.46)
	k.box(Vector3(0.238, 0.143, 0.055), 0.016, Vector3(0, 0.076, -0.202))
	_schrift(k, Vector3(0, 0.076, -0.235), Vector3(0, 180, 0),
		"6T", 0.071, WEISS)


# Ein Spant beschreibt die gerundete Druckhuelle in der XY-Ebene.
static func _spant(z: float, unten: float, oben: float,
		breite: float, radius: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	var umriss := MeshKit.round_rect(breite, oben - unten, radius, 4)
	for p: Vector2 in umriss:
		ring.push_back(Vector3(p.x, p.y + (oben + unten) * 0.5, z))
	return ring


static func _rumpf(k: MeshKit) -> void:
	var spanten: Array[PackedVector3Array] = [
		_spant(-2.97, -0.97, 0.97, 3.04, 0.39),
		_spant(-2.84, -1.16, 1.17, 3.35, 0.51),
		_spant(-2.36, -1.31, 1.47, 3.72, 0.67),
		_spant(-1.53, -1.41, 1.84, 3.98, 0.81),
		_spant(-0.61, -1.43, 2.01, 4.06, 0.88),
		_spant(0.42, -1.4, 2.035, 4.08, 0.87),
		_spant(1.33, -1.33, 1.9, 3.96, 0.79),
		_spant(2.2, -1.19, 1.61, 3.69, 0.68),
		_spant(2.83, -1.01, 1.24, 3.31, 0.57),
		_spant(3.13, -0.88, 1.04, 2.98, 0.42),
		_spant(3.21, -0.78, 0.94, 2.79, 0.36)
	]
	var m: int = spanten[0].size()
	var n: int = spanten.size()
	var zeilen: Array[PackedInt32Array] = []

	for i: int in n:
		var zeile := PackedInt32Array()
		for j: int in m:
			var p: Vector3 = spanten[i][j]
			var quer: Vector3 = (spanten[i][(j + 1) % m] - p).normalized()
			quer += (p - spanten[i][(j + m - 1) % m]).normalized()
			var laengs: Vector3 = spanten[mini(n - 1, i + 1)][j] - spanten[maxi(0, i - 1)][j]
			var normal: Vector3 = quer.cross(laengs).normalized()
			if normal.y < -0.48:
				k.mat(EISEN, 0.62, 0.54)
			elif normal.y > 0.45:
				k.mat(PANZER, 0.45, 0.53)
			else:
				k.mat(Color("465459"), 0.56, 0.52)
			zeile.push_back(k.vert(p, normal))
		zeilen.push_back(zeile)

	for i: int in range(n - 1):
		for j: int in m:
			var j2: int = (j + 1) % m
			k.quad(zeilen[i][j], zeilen[i][j2],
				zeilen[i + 1][j2], zeilen[i + 1][j])

	for e: int in [0, 1]:
		var idx: int = 0 if e == 0 else n - 1
		var richtung: Vector3 = Vector3.FORWARD if e == 0 else Vector3.BACK
		k.mat(EISEN, 0.6, 0.49)
		var mitte: int = k.vert(Vector3(0, 0, spanten[idx][0].z), richtung)
		for j: int in m:
			k.tri(mitte, k.vert(spanten[idx][j], richtung),
				k.vert(spanten[idx][(j + 1) % m], richtung))


# Die breite Scheibe neben dem hohen Sichtfenster laesst unten Platz
# fuer den schwenkbaren Arbeitsscheinwerfer.
static func _fenster(k: MeshKit, kontur: PackedVector2Array) -> void:
	var aussen := PackedVector2Array()
	var dichtung := PackedVector2Array()
	var innen := PackedVector2Array()
	var mitte := Vector2.ZERO
	for p: Vector2 in kontur:
		mitte += p
	mitte /= float(kontur.size())
	for p: Vector2 in kontur:
		aussen.push_back(p)
		dichtung.push_back(mitte + (p - mitte) * 0.918)
		innen.push_back(mitte + (p - mitte) * 0.865)

	k.mat(HELL, 0.66, 0.4)
	k.frame(aussen, dichtung, 0.14)
	k.mat(GUMMI, 0.08, 0.58)
	k.push(Vector3(0, 0, -0.012)).frame(dichtung, innen, 0.087).pop()
	k.mat(GLAS, 0.38, 0.115)
	k.push(Vector3(0, 0, 0.012)).extrude(innen, 0.078, 0.012).pop()

	for i: int in range(0, aussen.size(), 2):
		var q: Vector2 = aussen[i].lerp(dichtung[i], 0.48)
		_niet(k, Vector3(q.x, q.y, -0.07), Vector3.FORWARD, 0.018)


static func _kabine(k: MeshKit) -> void:
	k.push(Vector3(0, 0.057, -3.065), Vector3(9, 0, 0))
	k.mat(OCKER, 0.4, 0.49)
	k.push(Vector3(0, 0, 0.093))
	k.extrude(PackedVector2Array([
		Vector2(-1.61, -0.58),
		Vector2(-1.43, -0.96),
		Vector2(1.31, -0.96),
		Vector2(1.61, -0.67),
		Vector2(1.61, 0.615),
		Vector2(1.36, 0.985),
		Vector2(-1.33, 0.985),
		Vector2(-1.61, 0.675)
	]), 0.31, 0.061)
	k.pop()

	k.push(Vector3(0, 0, -0.085))
	_fenster(k, PackedVector2Array([
		Vector2(-1.465, -0.52),
		Vector2(-1.285, -0.80),
		Vector2(-0.238, -0.80),
		Vector2(-0.136, -0.687),
		Vector2(-0.066, 0.713),
		Vector2(-0.176, 0.832),
		Vector2(-1.264, 0.832),
		Vector2(-1.465, 0.582)
	]))
	_fenster(k, PackedVector2Array([
		Vector2(0.026, 0.018),
		Vector2(0.115, -0.082),
		Vector2(1.345, -0.082),
		Vector2(1.473, 0.058),
		Vector2(1.473, 0.557),
		Vector2(1.274, 0.832),
		Vector2(0.113, 0.832),
		Vector2(0.026, 0.742)
	]))
	k.pop()

	k.mat(PANZER, 0.55, 0.43)
	k.box(Vector3(2.84, 0.105, 0.264), 0.032, Vector3(0, 0.925, -0.09))
	k.mat(EISEN, 0.7, 0.45)
	k.box(Vector3(0.096, 1.59, 0.114), 0.019, Vector3(-0.04, 0, -0.113))

	# Zwei unten angeschlagene Wischer mit separaten Gummilippen.
	for p: Vector3 in [Vector3(-1.16, -0.723, -0.172), Vector3(1.22, -0.033, -0.172)]:
		var s: float = -1.0 if p.x > 0.0 else 1.0
		_zylinder_z(k, p, 0.045, 0.061, STAHL, 8)
		var ende := p + Vector3(0.46 * s, 0.225, -0.03)
		_stange(k, p, ende, 0.014, EISEN, 6)
		k.mat(GUMMI, 0.13, 0.61)
		k.push(ende, Vector3(0, 0, s * 8.0))
		k.box(Vector3(0.49, 0.026, 0.027), 0.004)
		k.pop()

	k.mat(DUNKEL, 0.7, 0.48)
	k.box(Vector3(1.34, 0.627, 0.20), 0.057, Vector3(0.785, -0.507, -0.101))
	k.mat(ORANGE, 0.4, 0.52)
	k.box(Vector3(1.23, 0.535, 0.131), 0.038, Vector3(0.785, -0.505, -0.223))
	_schrift(k, Vector3(1.056, -0.432, -0.294), Vector3(0, 180, 0),
		"IMU-7", 0.126, WEISS)
	for i: int in 4:
		k.mat(DUNKEL, 0.46, 0.58)
		k.box(Vector3(0.068, 0.117, 0.021), 0.005,
			Vector3(0.88 + i * 0.106, -0.637, -0.295))
	k.pop()


static func _scheinwerfer(k: MeshKit) -> void:
	k.push(Vector3(0.463, -0.421, -3.405), Vector3(-6, -8, 0))
	k.mat(PANZER, 0.62, 0.47)
	k.box(Vector3(0.61, 0.608, 0.425), 0.078, Vector3(0, 0, 0.113))

	for s: float in [-1.0, 1.0]:
		k.mat(OCKER, 0.38, 0.49)
		k.box(Vector3(0.075, 0.448, 0.352), 0.024, Vector3(s * 0.308, -0.035, 0.045))
		k.mat(STAHL, 0.76, 0.35)
		k.push_dir(Vector3(s * 0.352, 0, 0), Vector3.RIGHT)
		k.cyl(0.083, 0.061, 12, 0.007)
		k.pop()

	k.push_dir(Vector3(0, 0, -0.075), Vector3.FORWARD)
	k.mat(DUNKEL, 0.65, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.19, -0.08),
		Vector2(0.256, -0.017),
		Vector2(0.276, 0.052),
		Vector2(0.276, 0.165),
		Vector2(0.255, 0.186),
		Vector2(0.222, 0.186),
		Vector2(0.205, 0.145),
		Vector2(0.172, 0.026)
	]), 20)
	k.mat(HELL, 0.81, 0.29)
	k.push(Vector3(0, 0.175, 0)).torus(0.244, 0.021, 20, 6).pop()
	k.mat(LICHT, 0.08, 0.19, 0.84)
	k.push(Vector3(0, 0.139, 0)).ellipsoid(Vector3(0.219, 0.045, 0.219), 20, 8).pop()
	k.mat(STAHL, 0.74, 0.41)
	for x: float in [-0.094, 0.094]:
		k.box(Vector3(0.013, 0.025, 0.463), 0.003, Vector3(x, 0.201, 0))
	k.pop()
	k.pop()


# Dachpanzer entlang der Steigung des Buckels.
static func _dachplatte(k: MeshKit, p: Vector3, winkel: float,
		breite: float, laenge: float, farbe: Color) -> void:
	k.push(p, Vector3(winkel, 0, 0))
	k.mat(DUNKEL, 0.46, 0.58)
	k.box(Vector3(breite + 0.038, 0.126, laenge + 0.035), 0.029, Vector3(0, -0.048, 0))
	k.mat(farbe, 0.43, 0.48)
	k.box(Vector3(breite, 0.139, laenge), 0.032, Vector3(0, 0.014, 0))
	for s: float in [-1.0, 1.0]:
		k.mat(HELL, 0.62, 0.44)
		k.box(Vector3(0.066, 0.051, laenge - 0.115), 0.012,
			Vector3(s * (breite * 0.5 - 0.09), 0.093, 0))
		for j: int in 4:
			var z: float = (float(j) / 3.0 - 0.5) * (laenge - 0.24)
			_niet(k, Vector3(s * (breite * 0.5 - 0.09), 0.119, z),
				Vector3.UP, 0.025)
	k.pop()


static func _dach(k: MeshKit) -> void:
	_dachplatte(k, Vector3(0.52, 1.494, -2.205), -25.0, 1.045, 1.359, OCKER)
	_dachplatte(k, Vector3(-0.603, 1.489, -2.205), -25.0, 0.957, 1.359, PANZER)
	_dachplatte(k, Vector3(0, 1.934, -1.079), -10.5, 1.974, 0.898, OCKER)

	# Hochgezogener Luftsammler mit einer eingelassenen Lamellenbank.
	k.push(Vector3(-0.645, 1.764, -1.952), Vector3(-23, 0, 0))
	k.mat(EISEN, 0.65, 0.49)
	k.box(Vector3(0.649, 0.24, 0.933), 0.06)
	k.mat(OCKER, 0.43, 0.51)
	k.box(Vector3(0.689, 0.128, 0.96), 0.043, Vector3(0, 0.104, 0))
	k.mat(GUMMI, 0.18, 0.73)
	k.box(Vector3(0.52, 0.118, 0.038), 0.012, Vector3(0, -0.005, -0.472))
	for i: int in 5:
		k.mat(HELL, 0.7, 0.45)
		k.box(Vector3(0.025, 0.107, 0.029), 0.004,
			Vector3((i - 2) * 0.097, -0.004, -0.498))
	k.pop()

	# Querlasche der Bugplatten, Laengskonsolen und Querjoch der Kuehler.
	k.mat(EISEN, 0.68, 0.49)
	k.push(Vector3(-0.061, 1.445, -2.184), Vector3(-25, 0, 0))
	k.box(Vector3(0.089, 0.038, 0.154), 0.004)
	k.pop()
	k.box(Vector3(0.068, 0.032, 0.114), 0.004, Vector3(0.23, 1.99, -0.565))
	k.box(Vector3(0.068, 0.028, 0.245), 0.004, Vector3(0.23, 2.007, 0.9745))
	k.box(Vector3(0.27, 0.086, 0.174), 0.012, Vector3(0, 1.81, 1.674))

	# Flacher Wartungsdeckel mit verriegeltem Buegel.
	k.mat(DUNKEL, 0.63, 0.55)
	k.push(Vector3(0.23, 2.012, 0.172)).cyl(0.685, 0.123, 24, 0.026).pop()
	k.mat(HELL, 0.53, 0.48)
	k.push(Vector3(0.23, 2.084, 0.172)).cyl(0.61, 0.097, 24, 0.018).pop()
	k.mat(PANZER, 0.56, 0.48)
	k.push(Vector3(0.23, 2.136, 0.172)).cyl(0.498, 0.038, 20, 0.009).pop()
	k.mat(GELB, 0.46, 0.45)
	k.tube(PackedVector3Array([
		Vector3(0.018, 2.147, 0.172),
		Vector3(0.018, 2.212, 0.172),
		Vector3(0.063, 2.229, 0.172),
		Vector3(0.397, 2.229, 0.172),
		Vector3(0.442, 2.212, 0.172),
		Vector3(0.442, 2.147, 0.172)
	]), 0.022, 8)

	for i: int in 8:
		var v: Vector2 = Vector2.from_angle(i * TAU / 8.0) * 0.556
		_niet(k, Vector3(0.23 + v.x, 2.133, 0.172 + v.y), Vector3.UP, 0.026)

	# Hintere Kuehlflaechen folgen dem abfallenden Heck.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.615, 1.81, 1.674), Vector3(18, 0, 0))
		k.mat(GUMMI, 0.26, 0.72)
		k.box(Vector3(0.97, 0.165, 1.23), 0.045)
		for i: int in 7:
			k.mat(PANZER if i != 5 else STAHL, 0.62, 0.46)
			k.push(Vector3(0, 0.094, (i - 3) * 0.153), Vector3(-15, 0, 0))
			k.box(Vector3(0.88, 0.058, 0.116), 0.012)
			k.pop()
		k.pop()


static func _flanke(k: MeshKit, s: float) -> void:
	# Lokal +Z zeigt aus der Bordwand.
	k.push(Vector3(s * 1.954, 0.342, -0.184), Vector3(0, 90.0 * s, 0))
	k.mat(DUNKEL, 0.57, 0.52)
	k.box(Vector3(2.494, 1.403, 0.169), 0.068)
	k.mat(OCKER, 0.4, 0.5)
	k.push(Vector3(0, 0, 0.079))
	k.extrude(PackedVector2Array([
		Vector2(-1.185, -0.462),
		Vector2(-1.014, -0.648),
		Vector2(0.957, -0.648),
		Vector2(1.184, -0.41),
		Vector2(1.184, 0.493),
		Vector2(1.012, 0.649),
		Vector2(-0.959, 0.649),
		Vector2(-1.185, 0.407)
	]), 0.093, 0.025)
	k.pop()

	k.mat(PANZER, 0.55, 0.49)
	k.box(Vector3(0.806, 0.789, 0.085), 0.041, Vector3(-0.573, -0.039, 0.142))
	k.mat(GUMMI, 0.12, 0.72)
	k.box(Vector3(0.686, 0.575, 0.037), 0.012, Vector3(-0.573, -0.063, 0.187))
	for i: int in 5:
		k.mat(STAHL, 0.66, 0.45)
		k.push(Vector3(-0.573, -0.267 + i * 0.102, 0.216), Vector3(-19, 0, 0))
		k.box(Vector3(0.619, 0.047, 0.089), 0.009)
		k.pop()

	k.mat(ORANGE, 0.39, 0.53)
	k.box(Vector3(0.947, 0.127, 0.021), 0.006, Vector3(0.53, -0.284, 0.133))
	_schrift(k, Vector3(0.52, 0.153, 0.132), Vector3.ZERO, "MU-07", 0.213, WEISS)
	_schrift(k, Vector3(0.514, -0.086, 0.132), Vector3.ZERO, "REPAIR", 0.088, DUNKEL)

	for y: float in [-0.52, 0.52]:
		for i: int in 5:
			_niet(k, Vector3((i - 2) * 0.455, y, 0.126), Vector3.BACK, 0.026)

	k.mat(HELL, 0.7, 0.41)
	k.tube(PackedVector3Array([
		Vector3(0.971, -0.238, 0.129),
		Vector3(0.971, -0.238, 0.238),
		Vector3(0.971, -0.185, 0.269),
		Vector3(0.971, 0.23, 0.269),
		Vector3(0.971, 0.283, 0.238),
		Vector3(0.971, 0.283, 0.129)
	]), 0.025, 8)
	k.pop()

	# Fensterstreben und Konsolen zu den beiden Gondeln.
	k.mat(EISEN, 0.66, 0.46)
	for y: float in [0.19, 0.68]:
		k.box(Vector3(0.038, 0.084, 0.256), 0.005,
			Vector3(s * 1.99, y, -1.554))
	k.box(Vector3(0.064, 0.652, 0.128), 0.008,
		Vector3(s * 1.954, -0.6805, -1.19))
	k.box(Vector3(0.046, 0.046, 0.097), 0.005,
		Vector3(s * 1.96, -0.158, 1.1065))

	# Seitliche Scheibe auf der abgeschraegten Cockpitschulter.
	k.push(Vector3(s * 1.82, 0.435, -2.204), Vector3(0, s * 109.0, 0))
	k.mat(DUNKEL, 0.54, 0.48)
	k.box(Vector3(1.107, 0.82, 0.141), 0.064)
	k.mat(HELL, 0.63, 0.43)
	k.push(Vector3(0, 0, 0.079))
	k.frame(MeshKit.round_rect(1.034, 0.759, 0.143, 2),
		MeshKit.round_rect(0.92, 0.644, 0.103, 2), 0.077)
	k.pop()
	k.mat(GLAS, 0.37, 0.13)
	k.push(Vector3(0, 0, 0.077))
	k.extrude(MeshKit.round_rect(0.927, 0.652, 0.105, 2), 0.047, 0.009)
	k.pop()
	k.pop()


static func _aufhaengung(k: MeshKit, s: float, hinten: bool) -> void:
	var z: float = 2.45 if hinten else -0.665
	var y: float = -0.427 if hinten else -1.55
	var innen := Vector3(s * 1.352, 0.052 if hinten else -0.437, z - 0.23)
	var aussen := Vector3(s * 2.257, y + 0.268, z - 0.12)
	k.push_dir((innen + aussen) * 0.5, aussen - innen)
	k.mat(EISEN, 0.66, 0.46)
	k.box(Vector3(0.481, innen.distance_to(aussen) + 0.27, 0.807), 0.07)
	k.mat(ORANGE, 0.46, 0.48)
	k.box(Vector3(0.535, 0.267, 0.844), 0.043)
	k.pop()

	_stange(k, innen + Vector3(0, 0.133, 0.41),
		aussen + Vector3(0, 0, 0.437), 0.099, STAHL, 12)
	k.mat(GUMMI, 0.15, 0.66)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		innen + Vector3(0, 0.194, -0.292),
		Vector3(s * 1.976, y + 0.86, z - 0.48),
		Vector3(s * 2.295, y + 0.782, z - 0.387),
		Vector3(s * 2.30, y + 0.58, z - 0.275)
	]), 3), 0.051, 8)

	k.push(Vector3(s * 2.30, y, z))
	_gondel(k)
	k.pop()


static func _greifarm(k: MeshKit) -> void:
	# Kurzer, zweifach abgestuetzter Ausleger an der linken Bugschulter.
	k.mat(EISEN, 0.64, 0.47)
	k.push(Vector3(-1.67, 0.014, -2.457), Vector3(0, 18, 0))
	k.box(Vector3(0.517, 0.916, 0.757), 0.085)
	k.pop()

	var basis := Vector3(-1.752, 0.134, -2.496)
	var kopf := Vector3(-2.231, 0.109, -3.276)
	k.push_dir((basis + kopf) * 0.5, kopf - basis)
	k.mat(OCKER, 0.45, 0.51)
	k.box(Vector3(0.414, 0.981, 0.429), 0.063)
	k.mat(PANZER, 0.71, 0.42)
	for y: float in [-0.351, 0.31]:
		k.box(Vector3(0.464, 0.126, 0.487), 0.025, Vector3(0, y, 0))
	k.pop()

	_stange(k, Vector3(-1.755, -0.395, -2.496),
		Vector3(-2.118, -0.133, -3.17), 0.102, EISEN, 12)
	k.mat(GUMMI, 0.16, 0.68)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-1.79, 0.391, -2.34),
		Vector3(-2.066, 0.52, -2.551),
		Vector3(-2.335, 0.47, -2.91),
		Vector3(-2.371, 0.253, -3.216)
	]), 4), 0.056, 9)

	_zylinder_z(k, Vector3(-2.231, 0.109, -3.244), 0.346, 0.21, PANZER, 18, 0.025)
	k.push(Vector3(-2.231, -0.376, -3.43))
	_klaue(k)
	k.pop()


static func _heck(k: MeshKit) -> void:
	k.push(Vector3(0, 0.056, 3.218))
	k.mat(DUNKEL, 0.62, 0.51)
	k.push(Vector3(0, 0, 0.017))
	k.extrude(MeshKit.round_rect(2.589, 1.53, 0.299, 3), 0.117, 0.031)
	k.pop()
	k.mat(PANZER, 0.55, 0.48)
	k.push(Vector3(0, 0, 0.099))
	k.frame(MeshKit.round_rect(2.447, 1.403, 0.271, 3),
		MeshKit.round_rect(2.22, 1.194, 0.208, 3), 0.094)
	k.pop()

	# Schleppkupplung mit vertieftem Maul und Querbolzen.
	_zylinder_z(k, Vector3(0, 0, 0.143), 0.492, 0.178, EISEN, 20, 0.025)
	k.push_dir(Vector3(0, 0, 0.19), Vector3.BACK)
	k.mat(OCKER, 0.48, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0.393, 0.02),
		Vector2(0.419, 0.058),
		Vector2(0.40, 0.171),
		Vector2(0.362, 0.208),
		Vector2(0.257, 0.208),
		Vector2(0.223, 0.166),
		Vector2(0.223, 0.021)
	]), 20)
	k.pop()
	_zylinder_z(k, Vector3(0, 0, 0.239), 0.225, 0.026, GUMMI, 16)
	_stange(k, Vector3(0, -0.316, 0.348), Vector3(0, 0.316, 0.348), 0.066, HELL, 12)

	for s: float in [-1.0, 1.0]:
		k.mat(HELL, 0.67, 0.43)
		k.box(Vector3(0.367, 0.802, 0.103), 0.027, Vector3(s * 0.827, 0, 0.117))
		for j: int in 4:
			k.mat(GUMMI, 0.21, 0.67)
			k.box(Vector3(0.273, 0.063, 0.031), 0.008,
				Vector3(s * 0.827, 0.213 - j * 0.136, 0.176))
		k.mat(ROT, 0.12, 0.28, 0.73)
		k.box(Vector3(0.223, 0.064, 0.042), 0.013,
			Vector3(s * 0.827, 0.326, 0.181))
	k.pop()


static func _unterseite(k: MeshKit) -> void:
	k.mat(EISEN, 0.68, 0.53)
	k.box(Vector3(1.805, 0.239, 3.703), 0.092, Vector3(0, -1.344, -0.19))
	k.mat(PANZER, 0.55, 0.52)
	for i: int in 3:
		k.box(Vector3(1.479, 0.103, 1.094), 0.031,
			Vector3(0, -1.482, -1.34 + i * 1.151))

	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.48, 0.53)
		k.box(Vector3(0.167, 0.18, 3.615), 0.034, Vector3(s * 0.86, -1.472, -0.19))
		k.mat(EISEN, 0.68, 0.49)
		for z: float in [-1.32, -0.19, 0.94]:
			k.box(Vector3(0.111, 0.036, 0.094), 0.005,
				Vector3(s * 0.9935, -1.502, z))
		k.mat(STAHL, 0.78, 0.42)
		k.tube(PackedVector3Array([
			Vector3(s * 1.105, -1.119, -2.263),
			Vector3(s * 1.105, -1.417, -1.903),
			Vector3(s * 1.105, -1.502, -1.596),
			Vector3(s * 1.105, -1.502, 1.24),
			Vector3(s * 1.105, -1.354, 1.705),
			Vector3(s * 1.105, -1.072, 1.931)
		]), 0.062, 10)


static func _schlepper(k: MeshKit) -> void:
	_rumpf(k)
	_kabine(k)
	_scheinwerfer(k)
	_dach(k)
	_unterseite(k)
	_heck(k)

	for s: float in [-1.0, 1.0]:
		_flanke(k, s)
		_aufhaengung(k, s, false)
		_aufhaengung(k, s, true)

		# Positionsleuchten sitzen in eigenen Schutzgehaeusen.
		k.mat(DUNKEL, 0.61, 0.47)
		k.box(Vector3(0.238, 0.145, 0.329), 0.029,
			Vector3(s * 1.676, 1.199, -1.326))
		k.mat(ROT if s < 0.0 else CYAN, 0.11, 0.25, 0.78)
		k.box(Vector3(0.194, 0.076, 0.128), 0.019,
			Vector3(s * 1.69, 1.208, -1.473))

	_greifarm(k)

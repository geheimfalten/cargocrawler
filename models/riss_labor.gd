extends RefCounted

const CREME := Color("dedaca")
const SALBEI := Color("b5c5b9")
const STAHL := Color("5d7480")
const EISEN := Color("384951")
const ALU := Color("a6b1b1")
const GRUEN := Color("526b55")
const OCKER := Color("b68b43")
const ORANGE := Color("ea7a26")
const GUMMI := Color("202628")
const STROM := Color("d9a92e")
const TREIBSTOFF := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const GLAS := Color("243c40")
const LICHT := Color("87de9b")
const EIS := Color("d6ebed")


static func ids() -> PackedStringArray:
	return [
		"lb_gewaechskuppel",
		"lb_handschuhkasten",
		"lb_abzug",
		"lb_kryolager",
		"lb_labortisch",
		"lb_teleskop",
		"lb_antennenring",
		"lb_triebwerk"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"lb_gewaechskuppel": _gewaechskuppel(k)
		"lb_handschuhkasten": _handschuhkasten(k)
		"lb_abzug": _abzug(k)
		"lb_kryolager": _kryolager(k)
		"lb_labortisch": _labortisch(k)
		"lb_teleskop": _teleskop(k)
		"lb_antennenring": _antennenring(k)
		"lb_triebwerk": _triebwerk(k)
	return k.recenter()


# Gemeinsame Beschlaege und Instrumente.

static func _ring(k: MeshKit, aussen: float, innen: float, hoehe: float, n: int) -> void:
	var h := hoehe * 0.5
	k.lathe(PackedVector2Array([
		Vector2(innen, -h),
		Vector2(aussen, -h),
		Vector2(aussen, h),
		Vector2(innen, h),
		Vector2(innen, -h)
	]), n)


static func _rohr(k: MeshKit, a: Vector3, b: Vector3, r: float, n: int = 8) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, 0.0)
	k.pop()


static func _griff(k: MeshKit, pos: Vector3, breite: float, tiefe: float) -> void:
	var w := breite * 0.5
	k.push(pos)
	k.mat(EISEN, 0.65, 0.42)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.055, 0.065, tiefe), 0.008, Vector3(s * w, 0, -tiefe * 0.5))
	k.mat(ALU, 0.8, 0.32)
	_rohr(k, Vector3(-w - 0.017, 0, -tiefe + 0.012), Vector3(w + 0.017, 0, -tiefe + 0.012), 0.019)
	k.pop()


static func _anzeige(k: MeshKit, pos: Vector3, breite: float) -> void:
	k.push(pos)
	k.mat(EISEN, 0.5, 0.46)
	k.box(Vector3(breite, 0.143, 0.068), 0.013)
	k.mat(Color("102b24"), 0.15, 0.22, 0.13)
	k.box(Vector3(breite - 0.044, 0.103, 0.036), 0.014, Vector3(0, 0, -0.025))
	k.mat(LICHT, 0.04, 0.33, 0.72)
	for i: int in range(5):
		var h := 0.016 + 0.008 * float((i * 3 + 1) % 5)
		k.box(Vector3(0.013, h, 0.032), 0.0, Vector3(-breite * 0.29 + i * breite * 0.095, h * 0.5 - 0.028, -0.031))
	k.box(Vector3(breite * 0.19, 0.009, 0.031), 0.0, Vector3(breite * 0.244, 0.015, -0.032))
	k.pop()


static func _schranktuer(k: MeshKit, pos: Vector3, w: float, h: float, farbe: Color) -> void:
	k.push(pos)
	k.mat(EISEN, 0.5, 0.55)
	k.box(Vector3(w, h, 0.055), 0.009)
	k.mat(farbe, 0.34, 0.52)
	k.box(Vector3(w - 0.022, h - 0.022, 0.052), 0.013, Vector3(0, 0, -0.019))
	_griff(k, Vector3(0, h * 0.32, -0.038), minf(w * 0.48, 0.25), 0.055)
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.7, 0.43)
		k.box(Vector3(0.039, 0.076, 0.041), 0.005, Vector3(w * 0.5 - 0.033, h * 0.3 * s, -0.037))
	k.pop()


static func _kolben(k: MeshKit, pos: Vector3, groesse: float, farbe: Color) -> void:
	k.push(pos, Vector3.ZERO, Vector3.ONE * groesse)
	k.mat(farbe, 0.12, 0.22)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.083, 0),
		Vector2(0.093, 0.014),
		Vector2(0.09, 0.048),
		Vector2(0.037, 0.154),
		Vector2(0.031, 0.173),
		Vector2(0.031, 0.246),
		Vector2(0.039, 0.25),
		Vector2(0.039, 0.268),
		Vector2(0, 0.268)
	]), 12)
	k.mat(Color("c3d9d3"), 0.28, 0.19)
	k.push(Vector3(0, 0.254, 0))
	_ring(k, 0.043, 0.025, 0.031, 12)
	k.pop()
	k.mat(GUMMI, 0.06, 0.79)
	k.push(Vector3(0, 0.281, 0)).cyl(0.027, 0.037, 10, 0.002, 0.033).pop()
	k.pop()


static func _flasche(k: MeshKit, pos: Vector3, r: float, h: float, farbe: Color, deckel: Color) -> void:
	k.push(pos)
	k.mat(farbe, 0.13, 0.29)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(r * 0.83, 0),
		Vector2(r, h * 0.065),
		Vector2(r, h * 0.68),
		Vector2(r * 0.88, h * 0.76),
		Vector2(r * 0.52, h * 0.83),
		Vector2(r * 0.52, h * 0.94),
		Vector2(0, h * 0.94)
	]), 10)
	k.mat(deckel, 0.23, 0.53)
	k.push(Vector3(0, h * 0.94, 0)).cyl(r * 0.68, h * 0.15, 10, 0.003).pop()
	k.mat(CREME, 0.03, 0.76)
	k.box(Vector3(r * 1.22, h * 0.30, 0.03), 0.003, Vector3(0, h * 0.44, -r + 0.009))
	k.pop()


# Gewaechskuppel. Die Rippen folgen einem abgeflachten Ellipsoid.

static func _blatt(k: MeshKit, a: Vector3, b: Vector3, breite: float, farbe: Color) -> void:
	var laenge := a.distance_to(b)
	k.mat(farbe, 0.0, 0.78)
	k.push_dir((a + b) * 0.5, b - a)
	k.ellipsoid(Vector3(breite, laenge * 0.54, 0.019), 5, 3)
	k.pop()


static func _farn(k: MeshKit, pos: Vector3, winkel: float) -> void:
	k.push(pos, Vector3(0, winkel, 0))
	for i: int in range(5):
		k.push(Vector3.ZERO, Vector3(0, i * 72, 0))
		var h := 0.28 + 0.055 * float(i % 3)
		var spitze := Vector3(0.38, h * 0.83, 0)
		k.mat(Color("648348"), 0.0, 0.81)
		k.tube(PackedVector3Array([
			Vector3(0, -0.025, 0),
			Vector3(0.09, h * 0.7, 0),
			Vector3(0.23, h, 0),
			spitze
		]), 0.016, 5)
		for j: int in range(3):
			var p := Vector3(0.095 + 0.071 * j, h * (0.71 + 0.14 * j), 0)
			for s: float in [-1.0, 1.0]:
				var c := Color("72984f") if (i + j) % 2 == 0 else Color("447844")
				_blatt(k, p, p + Vector3(0.099, 0.027, s * (0.125 - 0.018 * j)), 0.038, c)
		_blatt(k, Vector3(0.225, h, 0), spitze + Vector3(0.055, -0.032, 0), 0.048, Color("87a856"))
		k.pop()
	k.pop()


static func _tomate(k: MeshKit, pos: Vector3, winkel: float) -> void:
	k.push(pos, Vector3(0, winkel, 0))
	k.mat(OCKER, 0.2, 0.71)
	_rohr(k, Vector3(-0.035, -0.035, 0), Vector3(-0.035, 0.93, 0), 0.017, 6)
	k.mat(Color("52773c"), 0.0, 0.83)
	k.tube(PackedVector3Array([
		Vector3(0, -0.035, 0),
		Vector3(0.028, 0.25, 0),
		Vector3(-0.015, 0.49, 0.012),
		Vector3(0.022, 0.73, 0),
		Vector3(0.053, 0.89, 0.017)
	]), 0.019, 6)
	for i: int in range(4):
		var s := -1.0 if i % 2 == 0 else 1.0
		var p := Vector3(0.006, 0.21 + 0.158 * i, 0)
		var q := p + Vector3(s * 0.17, 0.09, -0.055)
		k.mat(Color("537c42"), 0.0, 0.8)
		_rohr(k, p, q, 0.016, 5)
		_blatt(k, q, q + Vector3(s * 0.14, 0.052, 0.04), 0.063, Color("73954b"))
		_blatt(k, q, q + Vector3(s * 0.036, 0.115, -0.085), 0.054, Color("416d38"))
		k.mat(Color("b9422e") if i != 3 else Color("94a747"), 0.02, 0.39)
		k.push(q + Vector3(0, -0.045, -0.012)).sphere(0.061, 7, 4, Vector3(1, 0.91, 1)).pop()
	k.mat(Color("78934b"), 0.0, 0.81)
	_blatt(k, Vector3(0.022, 0.72, 0), Vector3(0.135, 0.96, 0.03), 0.069, Color("78934b"))
	k.pop()


static func _baum(k: MeshKit, pos: Vector3) -> void:
	k.push(pos)
	k.mat(Color("786042"), 0.0, 0.85)
	k.tube(PackedVector3Array([
		Vector3(0, -0.06, 0),
		Vector3(-0.046, 0.42, 0.03),
		Vector3(0.023, 0.83, 0),
		Vector3(-0.036, 1.19, 0.025),
		Vector3(0.061, 1.52, 0)
	]), 0.068, 8, true, PackedFloat32Array([0.113, 0.085, 0.069, 0.047, 0.027]))
	for i: int in range(6):
		var a := TAU * i / 6.0
		var p := Vector3(0, 0.66 + 0.105 * i, 0)
		var q := Vector3(cos(a) * 0.34, 1.19 + 0.077 * i, sin(a) * 0.34)
		k.mat(Color("806548"), 0.0, 0.86)
		k.tube(PackedVector3Array([p, p.lerp(q, 0.62) + Vector3(0, -0.08, 0), q]), 0.043, 6, true, PackedFloat32Array([0.049, 0.033, 0.02]))
		var c := Color("537c43") if i % 2 == 0 else Color("6c904c")
		k.mat(c, 0.0, 0.84)
		k.push(q, Vector3(0, -i * 60, 12)).ellipsoid(Vector3(0.345, 0.26, 0.28), 8, 5).pop()
		k.mat(Color("84a257"), 0.0, 0.82)
		k.push(q + Vector3(0.08 * cos(a), 0.16, 0.08 * sin(a))).ellipsoid(Vector3(0.23, 0.19, 0.21), 7, 4).pop()
	k.mat(Color("628849"), 0.0, 0.86)
	k.push(Vector3(0.045, 1.625, 0)).ellipsoid(Vector3(0.34, 0.285, 0.32), 9, 5).pop()
	k.pop()


static func _beet(k: MeshKit, pos: Vector3, w: float, d: float) -> void:
	k.push(pos)
	k.mat(GRUEN, 0.36, 0.63)
	k.box(Vector3(w, 0.215, d), 0.032, Vector3(0, 0.105, 0))
	k.mat(Color("493d32"), 0.0, 0.95)
	k.box(Vector3(w - 0.087, 0.071, d - 0.087), 0.019, Vector3(0, 0.216, 0))
	k.mat(SALBEI, 0.45, 0.52)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(w + 0.028, 0.069, 0.055), 0.009, Vector3(0, 0.23, s * (d * 0.5 - 0.014)))
		k.box(Vector3(0.055, 0.066, d - 0.045), 0.008, Vector3(s * (w * 0.5 - 0.014), 0.232, 0))
	k.pop()


static func _gewaechskuppel(k: MeshKit) -> void:
	k.mat(STAHL, 0.67, 0.48)
	k.push(Vector3(0, 0.095, 0)).cyl(2.5, 0.19, 48, 0.025).pop()
	k.mat(SALBEI, 0.36, 0.56)
	k.push(Vector3(0, 0.19, 0)).cyl(2.365, 0.075, 40, 0.012).pop()
	k.mat(EISEN, 0.58, 0.53)
	k.push(Vector3(0, 0.213, 0))
	_ring(k, 2.46, 2.32, 0.105, 48)
	k.pop()

	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		var pfad := PackedVector3Array()
		for j: int in range(10):
			var a := PI * 0.5 * float(j) / 9.0
			pfad.push_back(Vector3(2.397 * cos(a), 0.235 + 2.265 * sin(a), 0))
		k.mat(STAHL, 0.72, 0.43)
		k.tube(pfad, 0.054, 6)
		k.mat(ORANGE, 0.55, 0.47)
		k.box(Vector3(0.157, 0.17, 0.19), 0.016, Vector3(2.39, 0.282, 0))
		k.mat(ALU, 0.73, 0.41)
		k.push(Vector3(2.39, 0.36, 0)).cyl(0.036, 0.047, 6, 0.003).pop()
		k.pop()

	for j: int in [3, 6]:
		var a := PI * 0.5 * float(j) / 9.0
		k.mat(STAHL, 0.68, 0.46)
		k.push(Vector3(0, 0.235 + 2.265 * sin(a), 0))
		_ring(k, 2.397 * cos(a) + 0.036, 2.397 * cos(a) - 0.036, 0.076, 36)
		k.pop()

	k.mat(EISEN, 0.66, 0.43)
	k.push(Vector3(0, 2.505, 0)).cyl(0.287, 0.12, 20, 0.016).pop()
	k.mat(CREME, 0.46, 0.51)
	k.push(Vector3(0, 2.565, 0)).cyl(0.214, 0.07, 20, 0.008, 0.174).pop()
	k.mat(Color("c9e6d0"), 0.07, 0.29, 0.53)
	k.push(Vector3(0, 2.435, 0)).cyl(0.195, 0.055, 16, 0.008).pop()

	_beet(k, Vector3(0, 0.22, 0.48), 1.28, 1.34)
	_beet(k, Vector3(-1.27, 0.22, 0), 0.86, 2.33)
	_beet(k, Vector3(1.27, 0.22, 0), 0.86, 2.33)
	_beet(k, Vector3(0, 0.22, -1.27), 1.35, 0.72)
	_baum(k, Vector3(0, 0.46, 0.48))

	for i: int in range(3):
		_tomate(k, Vector3(1.27, 0.463, -0.74 + i * 0.74), 17.0 + i * 46.0)
		_farn(k, Vector3(-1.27, 0.46, -0.73 + i * 0.73), i * 31.0)
	_farn(k, Vector3(-0.31, 0.46, -1.27), 27.0)
	_farn(k, Vector3(0.32, 0.46, -1.27), 58.0)

	k.mat(WASSER, 0.32, 0.47)
	k.tube(PackedVector3Array([
		Vector3(-1.69, 0.335, 0.97),
		Vector3(-1.8, 0.335, 0.97),
		Vector3(-1.8, 0.335, -1.1),
		Vector3(-1.57, 0.335, -1.42),
		Vector3(-0.68, 0.335, -1.71),
		Vector3(0.68, 0.335, -1.71),
		Vector3(1.57, 0.335, -1.42),
		Vector3(1.8, 0.335, -1.1),
		Vector3(1.8, 0.335, 0.97),
		Vector3(1.69, 0.335, 0.97)
	]), 0.036, 8)
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.49, 0.51)
		k.box(Vector3(0.19, 0.13, 0.094), 0.012, Vector3(s * 1.752, 0.319, -0.37))


# Handschuhkasten mit durchbrochener Front und seitlicher Probenschleuse.

static func _handschuhkasten(k: MeshKit) -> void:
	k.mat(STAHL, 0.64, 0.47)
	k.box(Vector3(1.32, 0.12, 0.76), 0.024, Vector3(-0.14, 0.06, 0.045))
	k.box(Vector3(1.32, 0.115, 0.79), 0.018, Vector3(-0.14, 0.548, 0.045))
	for x: float in [-0.728, 0.448]:
		for z: float in [-0.258, 0.35]:
			k.box(Vector3(0.099, 0.47, 0.095), 0.012, Vector3(x, 0.303, z))

	k.mat(GRUEN, 0.39, 0.56)
	k.box(Vector3(0.707, 0.402, 0.614), 0.023, Vector3(-0.332, 0.304, 0.058))
	_schranktuer(k, Vector3(-0.333, 0.304, -0.256), 0.675, 0.369, SALBEI)
	k.mat(DATEN, 0.16, 0.69)
	k.tube(PackedVector3Array([
		Vector3(0.113, 0.518, 0.18),
		Vector3(0.113, 0.329, 0.18),
		Vector3(0.184, 0.198, 0.18),
		Vector3(0.36, 0.195, 0.18),
		Vector3(0.433, 0.31, 0.18),
		Vector3(0.433, 0.515, 0.18)
	]), 0.027, 8)

	k.mat(CREME, 0.39, 0.49)
	k.box(Vector3(1.3, 1.015, 0.109), 0.021, Vector3(-0.14, 1.0725, 0.3955))
	for x: float in [-0.741, 0.461]:
		k.box(Vector3(0.098, 1.015, 0.714), 0.016, Vector3(x, 1.0725, 0.03))
	k.box(Vector3(1.3, 0.109, 0.755), 0.019, Vector3(-0.14, 1.525, 0.042))
	k.mat(SALBEI, 0.4, 0.55)
	k.box(Vector3(1.324, 0.145, 0.78), 0.021, Vector3(-0.138, 1.6275, 0.04))

	k.mat(EISEN, 0.66, 0.4)
	k.push(Vector3(-0.14, 1.04, -0.304))
	k.frame(MeshKit.round_rect(1.298, 0.922, 0.089, 4), MeshKit.round_rect(1.145, 0.779, 0.065, 4), 0.083)
	k.pop()

	for s: float in [-1.0, 1.0]:
		var x := -0.14 + s * 0.283
		k.push(Vector3(x, 1.04, -0.306))
		k.mat(GLAS, 0.27, 0.17)
		var fenster := MeshKit.round_rect(0.574, 0.805, 0.044, 5)
		var loch := MeshKit.ngon(0.143, 24, 7.5)
		for j: int in range(loch.size()):
			loch[j] += Vector2(0, -0.053)
		k.frame(fenster, loch, 0.052)
		k.pop()

		k.push_dir(Vector3(x, 0.987, -0.347), Vector3.FORWARD)
		k.mat(ALU, 0.81, 0.36)
		_ring(k, 0.207, 0.139, 0.064, 24)
		k.mat(GUMMI, 0.05, 0.78)
		k.lathe(PackedVector2Array([
			Vector2(0.14, -0.109),
			Vector2(0.161, -0.109),
			Vector2(0.161, 0.024),
			Vector2(0.184, 0.043),
			Vector2(0.184, 0.081),
			Vector2(0.166, 0.103),
			Vector2(0.124, 0.103),
			Vector2(0.109, 0.082),
			Vector2(0.109, -0.093),
			Vector2(0.14, -0.109)
		]), 24)
		k.mat(Color("323839"), 0.08, 0.71)
		k.push(Vector3(0, 0.066, 0)).torus(0.178, 0.013, 20, 6).pop()
		k.pop()

		for j: int in range(6):
			var a := TAU * j / 6.0
			k.mat(EISEN, 0.72, 0.39)
			k.push_dir(Vector3(x + cos(a) * 0.19, 0.987 + sin(a) * 0.19, -0.383), Vector3.FORWARD)
			k.cyl(0.012, 0.032, 6, 0.0)
			k.pop()

	k.mat(STAHL, 0.62, 0.45)
	k.box(Vector3(0.036, 0.799, 0.055), 0.005, Vector3(-0.14, 1.04, -0.332))
	k.mat(ORANGE, 0.36, 0.53)
	k.box(Vector3(0.392, 0.042, 0.04), 0.005, Vector3(-0.508, 1.612, -0.354))
	_anzeige(k, Vector3(0.235, 1.619, -0.353), 0.344)

	k.push_dir(Vector3(0.624, 1.037, 0.043), Vector3.RIGHT)
	k.mat(STAHL, 0.63, 0.44)
	k.cyl(0.261, 0.316, 24, 0.015)
	k.mat(CREME, 0.43, 0.5)
	k.push(Vector3(0, 0.04, 0)).cyl(0.237, 0.285, 24, 0.012).pop()
	for y: float in [-0.118, 0.148]:
		k.mat(EISEN, 0.74, 0.39)
		k.push(Vector3(0, y, 0))
		_ring(k, 0.273, 0.211, 0.043, 24)
		k.pop()
	k.mat(ALU, 0.77, 0.32)
	k.push(Vector3(0, 0.19, 0)).cyl(0.245, 0.065, 24, 0.012).pop()
	k.mat(GLAS, 0.31, 0.2)
	k.push(Vector3(0, 0.222, 0)).cyl(0.158, 0.035, 20, 0.007).pop()
	k.mat(ORANGE, 0.46, 0.49)
	k.box(Vector3(0.063, 0.076, 0.272), 0.011, Vector3(0, 0.238, 0))
	k.pop()


# Abzug mit halb abgesenktem Schieber und fest eingespanntem Kolben.

static func _abzug(k: MeshKit) -> void:
	k.mat(STAHL, 0.61, 0.49)
	k.box(Vector3(1.76, 0.108, 0.735), 0.015, Vector3(0, 0.054, 0.025))
	k.mat(SALBEI, 0.34, 0.55)
	k.box(Vector3(1.744, 0.714, 0.687), 0.027, Vector3(0, 0.423, 0.052))
	for x: float in [-0.425, 0.425]:
		_schranktuer(k, Vector3(x, 0.43, -0.298), 0.826, 0.642, CREME)

	k.mat(EISEN, 0.57, 0.4)
	k.box(Vector3(1.8, 0.098, 0.8), 0.019, Vector3(0, 0.79, 0))
	k.mat(Color("8e9c94"), 0.52, 0.37)
	k.box(Vector3(1.651, 0.048, 0.688), 0.009, Vector3(0, 0.845, 0.016))

	k.mat(CREME, 0.38, 0.52)
	k.box(Vector3(1.76, 1.286, 0.081), 0.014, Vector3(0, 1.444, 0.3595))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.104, 1.285, 0.736), 0.014, Vector3(s * 0.842, 1.444, 0.023))
		k.mat(STAHL, 0.72, 0.42)
		k.box(Vector3(0.07, 1.235, 0.096), 0.008, Vector3(s * 0.837, 1.442, -0.342))
		k.mat(GUMMI, 0.08, 0.71)
		k.box(Vector3(0.033, 1.19, 0.043), 0.004, Vector3(s * 0.798, 1.46, -0.339))
		k.mat(CREME, 0.38, 0.52)

	k.mat(SALBEI, 0.44, 0.51)
	k.box(Vector3(1.8, 0.252, 0.787), 0.024, Vector3(0, 2.174, 0.0065))
	k.mat(EISEN, 0.58, 0.47)
	k.box(Vector3(0.872, 0.152, 0.052), 0.011, Vector3(-0.305, 2.171, -0.379))
	for i: int in range(10):
		k.mat(ALU, 0.7, 0.38)
		k.box(Vector3(0.043, 0.111, 0.041), 0.004, Vector3(-0.684 + 0.084 * i, 2.171, -0.379))
	_anzeige(k, Vector3(0.499, 2.174, -0.353), 0.389)

	k.mat(Color("c4e5cf"), 0.09, 0.29, 0.61)
	k.box(Vector3(1.28, 0.049, 0.142), 0.012, Vector3(0, 2.037, 0.075))
	k.mat(Color("75908e"), 0.29, 0.21)
	k.box(Vector3(1.551, 0.576, 0.041), 0.008, Vector3(0, 1.771, -0.306))
	k.mat(STAHL, 0.66, 0.4)
	k.push(Vector3(0, 1.771, -0.316))
	k.frame(MeshKit.round_rect(1.606, 0.621, 0.033, 3), MeshKit.round_rect(1.502, 0.519, 0.019, 3), 0.066)
	k.pop()
	k.mat(ORANGE, 0.42, 0.48)
	k.box(Vector3(1.563, 0.047, 0.061), 0.006, Vector3(0, 1.468, -0.346))
	_griff(k, Vector3(0, 1.478, -0.33), 0.398, 0.063)

	k.mat(GRUEN, 0.47, 0.53)
	k.box(Vector3(1.27, 0.63, 0.049), 0.012, Vector3(0, 1.226, 0.308))
	for i: int in range(5):
		k.mat(EISEN, 0.53, 0.51)
		k.box(Vector3(1.145, 0.041, 0.041), 0.005, Vector3(0, 0.973 + i * 0.105, 0.279))

	k.mat(EISEN, 0.68, 0.41)
	k.box(Vector3(0.456, 0.057, 0.33), 0.013, Vector3(-0.315, 0.891, -0.002))
	k.mat(ALU, 0.83, 0.31)
	_rohr(k, Vector3(-0.491, 0.9, 0.075), Vector3(-0.491, 1.76, 0.075), 0.019)
	_rohr(k, Vector3(-0.491, 1.241, 0.075), Vector3(-0.245, 1.241, -0.04), 0.017)
	k.mat(ORANGE, 0.51, 0.45)
	k.box(Vector3(0.079, 0.073, 0.072), 0.009, Vector3(-0.491, 1.241, 0.075))
	k.push(Vector3(-0.245, 1.241, -0.04))
	_ring(k, 0.077, 0.037, 0.044, 12)
	k.pop()
	_kolben(k, Vector3(-0.245, 0.916, -0.04), 1.42, Color("85b2ae"))

	k.mat(GUMMI, 0.06, 0.74)
	k.push(Vector3(0.254, 0.888, -0.053)).cyl(0.168, 0.047, 16, 0.007).pop()
	k.mat(ALU, 0.73, 0.34)
	k.push(Vector3(0.254, 0.924, -0.053)).cyl(0.149, 0.053, 16, 0.008).pop()
	_kolben(k, Vector3(0.254, 0.948, -0.053), 1.16, Color("91b9b3"))
	_flasche(k, Vector3(0.588, 0.865, 0.082), 0.078, 0.284, Color("916b37"), GUMMI)

	k.mat(WASSER, 0.31, 0.46)
	k.tube(PackedVector3Array([
		Vector3(-0.695, 1.259, 0.323),
		Vector3(-0.695, 1.259, 0.146),
		Vector3(-0.695, 1.207, 0.071),
		Vector3(-0.695, 1.124, 0.071)
	]), 0.023, 8)
	k.mat(OCKER, 0.73, 0.4)
	k.push_dir(Vector3(-0.695, 1.259, 0.243), Vector3.FORWARD).cyl(0.052, 0.092, 10, 0.005).pop()


# Kryolager. Drei durchbrochene Frontsegmente, dahinter echte Kammern.

static func _reif(k: MeshKit, pos: Vector3, versatz: int) -> void:
	k.push(pos)
	for i: int in range(13):
		var a := TAU * float(i) / 13.0 + versatz * 0.29
		var r := 0.263 + 0.007 * float((i + versatz) % 3)
		var h := 0.032 + 0.011 * float((i * 5 + versatz) % 4)
		k.mat(EIS if i % 3 != 0 else Color("a9cbd5"), 0.04, 0.46)
		k.push(Vector3(cos(a) * r, sin(a) * r, 0), Vector3(8, 0, rad_to_deg(a) - 90.0))
		k.cyl(0.029, h, 5, 0.0, 0.016)
		k.pop()
	k.pop()


static func _kryodeckel(k: MeshKit, pos: Vector3, offen: bool) -> void:
	k.push(pos)
	k.mat(STAHL, 0.69, 0.42)
	k.push_dir(Vector3.ZERO, Vector3.FORWARD).cyl(0.271, 0.084, 28, 0.012).pop()
	k.mat(CREME, 0.39, 0.46)
	k.push_dir(Vector3(0, 0, -0.045), Vector3.FORWARD).cyl(0.238, 0.055, 24, 0.011).pop()
	if offen:
		k.mat(GUMMI, 0.08, 0.71)
		k.push_dir(Vector3(0, 0, -0.075), Vector3.FORWARD)
		_ring(k, 0.219, 0.172, 0.044, 24)
		k.pop()
		k.mat(ALU, 0.72, 0.33)
		k.push_dir(Vector3(0, 0, -0.079), Vector3.FORWARD).cyl(0.164, 0.04, 20, 0.005).pop()
	else:
		k.mat(EISEN, 0.68, 0.44)
		k.push_dir(Vector3(0, 0, -0.074), Vector3.FORWARD).cyl(0.103, 0.047, 16, 0.008).pop()
		k.mat(ORANGE, 0.54, 0.46)
		k.push(Vector3(0, 0, -0.108), Vector3(0, 0, -22))
		k.box(Vector3(0.323, 0.057, 0.054), 0.011)
		k.pop()
		k.mat(ALU, 0.81, 0.32)
		k.push_dir(Vector3(0, 0, -0.135), Vector3.FORWARD).cyl(0.037, 0.037, 6, 0.003).pop()
	k.pop()


static func _kryolager(k: MeshKit) -> void:
	k.mat(STAHL, 0.65, 0.48)
	k.box(Vector3(1.8, 0.142, 0.766), 0.021, Vector3(0, 0.071, 0.067))
	k.box(Vector3(1.8, 0.144, 0.766), 0.023, Vector3(0, 2.128, 0.067))
	k.mat(SALBEI, 0.39, 0.53)
	k.box(Vector3(1.76, 1.975, 0.122), 0.018, Vector3(0, 1.101, 0.389))
	for x: float in [-0.827, 0.827]:
		k.box(Vector3(0.123, 1.969, 0.718), 0.017, Vector3(x, 1.099, 0.063))

	k.mat(CREME, 0.38, 0.5)
	k.box(Vector3(0.619, 1.956, 0.626), 0.021, Vector3(-0.483, 1.1, 0.031))
	k.box(Vector3(0.229, 1.956, 0.63), 0.017, Vector3(0.68, 1.1, 0.031))
	k.mat(GRUEN, 0.45, 0.56)
	k.box(Vector3(0.403, 1.796, 0.064), 0.012, Vector3(-0.562, 1.1, -0.283))
	_anzeige(k, Vector3(-0.559, 1.873, -0.331), 0.319)

	for i: int in range(3):
		var y := 0.453 + i * 0.647
		k.push(Vector3(0.193, y, 0))
		k.mat(ALU, 0.65, 0.39)
		k.push_dir(Vector3(0, 0, 0.016), Vector3.FORWARD)
		_ring(k, 0.307, 0.233, 0.658, 28)
		k.pop()
		k.mat(Color("2b4d59"), 0.41, 0.42)
		k.push_dir(Vector3(0, 0, 0.293), Vector3.FORWARD).cyl(0.248, 0.084, 24, 0.008).pop()
		k.mat(CREME, 0.38, 0.52)
		k.push(Vector3(0, 0, -0.261))
		k.frame(MeshKit.round_rect(0.751, 0.644, 0.04, 6), MeshKit.ngon(0.25, 28, 6.42857), 0.103)
		k.pop()
		k.mat(EISEN, 0.64, 0.43)
		k.push_dir(Vector3(0, 0, -0.306), Vector3.FORWARD)
		_ring(k, 0.304, 0.232, 0.064, 28)
		k.pop()
		k.mat(Color("a8ced9"), 0.24, 0.35)
		k.push_dir(Vector3(0, 0, -0.334), Vector3.FORWARD)
		_ring(k, 0.282, 0.235, 0.034, 28)
		k.pop()
		_reif(k, Vector3(0, 0, -0.348), i)

		if i == 1:
			k.mat(Color("83b5c3"), 0.24, 0.32)
			for z: float in [-0.19, 0.04]:
				k.push_dir(Vector3(0, 0, z), Vector3.FORWARD)
				_ring(k, 0.241, 0.207, 0.046, 24)
				k.pop()
			k.mat(STAHL, 0.69, 0.4)
			k.box(Vector3(0.345, 0.042, 0.451), 0.008, Vector3(0, -0.155, 0.018))
			for x: float in [-0.091, 0.0, 0.091]:
				_flasche(k, Vector3(x, -0.136, -0.078), 0.038, 0.188, Color("b3d2d3"), GRUEN)
			_kryodeckel(k, Vector3(-0.634, 0, -0.35), true)
			k.mat(ORANGE, 0.5, 0.46)
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(0.242, 0.069, 0.067), 0.009, Vector3(-0.317, s * 0.108, -0.346))
			k.mat(ALU, 0.79, 0.34)
			_rohr(k, Vector3(-0.317, -0.172, -0.349), Vector3(-0.317, 0.172, -0.349), 0.035)
		else:
			_kryodeckel(k, Vector3(0, 0, -0.2965), false)
			k.mat(STAHL, 0.62, 0.45)
			k.box(Vector3(0.123, 0.196, 0.093), 0.013, Vector3(-0.273, 0, -0.308))
		k.pop()

	for j: int in range(2):
		var x := 0.657 + j * 0.108
		k.mat(WASSER, 0.35, 0.43)
		k.tube(PackedVector3Array([
			Vector3(x, 0.174, -0.231),
			Vector3(x, 0.174, -0.342),
			Vector3(x, 0.247, -0.377),
			Vector3(x, 1.962, -0.377),
			Vector3(x, 2.022, -0.337),
			Vector3(x, 2.022, -0.231)
		]), 0.033, 8)
		for y: float in [0.343, 0.958, 1.606]:
			k.mat(ALU, 0.71, 0.37)
			k.push(Vector3(x, y, -0.377)).cyl(0.046, 0.066, 10, 0.004).pop()
			k.mat(STAHL, 0.6, 0.45)
			k.box(Vector3(0.061, 0.051, 0.116), 0.005, Vector3(x, y, -0.31))

	for i: int in range(6):
		k.mat(EISEN, 0.51, 0.49)
		k.box(Vector3(0.302, 0.041, 0.046), 0.005, Vector3(-0.565, 0.321 + i * 0.073, -0.321))


# Labortisch mit Reagenzienbord, Brenner und mechanischer Waage.

static func _labortisch(k: MeshKit) -> void:
	k.mat(STAHL, 0.68, 0.46)
	for x: float in [-1.109, 1.109]:
		for z: float in [-0.301, 0.305]:
			k.box(Vector3(0.098, 0.86, 0.098), 0.012, Vector3(x, 0.466, z))
			k.mat(GUMMI, 0.04, 0.77)
			k.box(Vector3(0.137, 0.068, 0.137), 0.012, Vector3(x, 0.034, z))
			k.mat(STAHL, 0.68, 0.46)
		k.box(Vector3(0.083, 0.093, 0.677), 0.008, Vector3(x, 0.205, 0))
	k.box(Vector3(2.22, 0.103, 0.079), 0.008, Vector3(0, 0.212, 0.304))
	k.box(Vector3(2.29, 0.13, 0.705), 0.013, Vector3(0, 0.796, 0))

	k.mat(GRUEN, 0.42, 0.55)
	k.box(Vector3(0.698, 0.65, 0.599), 0.022, Vector3(-0.716, 0.478, 0.018))
	for i: int in range(3):
		_schranktuer(k, Vector3(-0.716, 0.257 + i * 0.204, -0.285), 0.669, 0.197, SALBEI)
	k.mat(CREME, 0.36, 0.51)
	k.box(Vector3(0.576, 0.512, 0.56), 0.019, Vector3(0.788, 0.517, 0.042))
	_schranktuer(k, Vector3(0.788, 0.511, -0.248), 0.554, 0.472, CREME)

	k.mat(EISEN, 0.66, 0.43)
	k.box(Vector3(2.4, 0.097, 0.8), 0.018, Vector3(0, 0.8735, 0))
	k.mat(Color("a2afa5"), 0.54, 0.36)
	k.box(Vector3(2.364, 0.047, 0.762), 0.012, Vector3(0, 0.932, 0))
	k.mat(STAHL, 0.68, 0.42)
	for x: float in [-1.092, 0.006, 1.092]:
		k.box(Vector3(0.05, 0.678, 0.069), 0.007, Vector3(x, 1.261, 0.34))
	k.mat(SALBEI, 0.43, 0.51)
	k.box(Vector3(2.276, 0.056, 0.243), 0.009, Vector3(0, 1.253, 0.257))
	k.box(Vector3(2.276, 0.051, 0.245), 0.008, Vector3(0, 1.5745, 0.257))
	k.mat(EISEN, 0.62, 0.46)
	k.box(Vector3(2.195, 0.075, 0.042), 0.006, Vector3(0, 1.309, 0.157))

	for i: int in range(10):
		var farbe := Color("785637")
		var deckel := GUMMI
		match i % 4:
			1:
				farbe = Color("7ea9a3")
				deckel = CREME
			2:
				farbe = Color("b5ae78")
				deckel = GRUEN
			3:
				farbe = Color("426e65")
				deckel = OCKER
		_flasche(k, Vector3(-0.964 + i * 0.214, 1.277, 0.259), 0.059 + 0.007 * (i % 2), 0.198 + 0.019 * (i % 3), farbe, deckel)

	k.mat(OCKER, 0.65, 0.38)
	k.box(Vector3(0.478, 0.047, 0.188), 0.007, Vector3(-0.888, 0.975, -0.105))
	k.box(Vector3(0.478, 0.042, 0.167), 0.007, Vector3(-0.888, 1.102, -0.105))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.035, 0.161, 0.169), 0.005, Vector3(-0.888 + s * 0.218, 1.041, -0.105))
	for i: int in range(5):
		var x := -1.051 + i * 0.0815
		k.mat(Color("95c4bb") if i % 2 == 0 else Color("b9a867"), 0.15, 0.23)
		k.push(Vector3(x, 1.082, -0.105)).cyl(0.026, 0.211, 8, 0.004).pop()
		k.mat(GUMMI, 0.07, 0.7)
		k.push(Vector3(x, 1.19, -0.105)).cyl(0.03, 0.036, 8, 0.003).pop()

	_kolben(k, Vector3(-0.436, 0.951, -0.128), 0.94, Color("78aaa3"))
	_kolben(k, Vector3(-0.218, 0.951, 0.027), 0.76, Color("9bb9b4"))

	k.push(Vector3(0.122, 0.949, -0.143))
	k.mat(EISEN, 0.68, 0.41)
	k.push(Vector3(0, 0.028, 0)).cyl(0.112, 0.056, 16, 0.008, 0.089).pop()
	k.mat(OCKER, 0.79, 0.34)
	k.push(Vector3(0, 0.097, 0)).cyl(0.045, 0.102, 12, 0.005).pop()
	k.mat(ALU, 0.8, 0.32)
	k.push(Vector3(0, 0.188, 0))
	_ring(k, 0.039, 0.018, 0.137, 12)
	k.pop()
	k.mat(GUMMI, 0.06, 0.72)
	_rohr(k, Vector3(0.015, 0.077, 0), Vector3(0.111, 0.077, 0), 0.021)
	k.pop()
	k.mat(TREIBSTOFF, 0.21, 0.56)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.227, 1.026, -0.143),
		Vector3(0.354, 0.989, -0.121),
		Vector3(0.398, 0.983, 0.079),
		Vector3(0.394, 1.015, 0.251),
		Vector3(0.394, 1.116, 0.316)
	]), 2), 0.018, 7)
	k.mat(OCKER, 0.72, 0.4)
	k.box(Vector3(0.091, 0.09, 0.103), 0.008, Vector3(0.394, 1.14, 0.325))
	k.mat(STAHL, 0.61, 0.46)
	k.box(Vector3(0.076, 0.274, 0.057), 0.006, Vector3(0.394, 1.084, 0.35))

	k.push(Vector3(0.792, 0.949, -0.1))
	k.mat(GRUEN, 0.45, 0.49)
	k.box(Vector3(0.551, 0.121, 0.381), 0.024, Vector3(0, 0.06, 0))
	k.mat(EISEN, 0.65, 0.39)
	k.push(Vector3(0, 0.142, 0.024)).cyl(0.098, 0.066, 16, 0.008).pop()
	k.mat(ALU, 0.83, 0.27)
	k.push(Vector3(0, 0.169, 0.024))
	k.lathe(PackedVector2Array([
		Vector2(0, -0.017),
		Vector2(0.128, -0.017),
		Vector2(0.181, 0.026),
		Vector2(0.181, 0.059),
		Vector2(0.148, 0.059),
		Vector2(0.116, 0.019),
		Vector2(0, 0.019)
	]), 20)
	k.pop()
	k.mat(GLAS, 0.26, 0.22)
	k.box(Vector3(0.247, 0.073, 0.038), 0.006, Vector3(-0.071, 0.062, -0.186))
	k.mat(LICHT, 0.05, 0.31, 0.64)
	for i: int in range(4):
		k.box(Vector3(0.023, 0.036, 0.032), 0.003, Vector3(-0.146 + i * 0.048, 0.062, -0.195))
	k.mat(OCKER, 0.62, 0.39)
	k.push_dir(Vector3(0.171, 0.061, -0.203), Vector3.FORWARD).cyl(0.034, 0.051, 10, 0.004).pop()
	k.pop()


# Offener Spiegeltubus mit Fangspiegelspinne und beidseitigen Lagern.

static func _teleskop(k: MeshKit) -> void:
	k.mat(STAHL, 0.69, 0.46)
	k.push(Vector3(0, 0.078, 0.172)).cyl(0.831, 0.156, 32, 0.016).pop()
	k.mat(EISEN, 0.68, 0.47)
	k.push(Vector3(0, 0.183, 0.172)).cyl(0.714, 0.11, 28, 0.011).pop()
	k.mat(SALBEI, 0.47, 0.49)
	k.push(Vector3(0, 0.284, 0.172)).cyl(0.657, 0.132, 28, 0.013, 0.585).pop()
	k.mat(STAHL, 0.72, 0.43)
	k.box(Vector3(1.74, 0.181, 0.709), 0.029, Vector3(0, 0.389, 0.172))

	for i: int in range(8):
		var a := TAU * float(i) / 8.0
		k.mat(ALU, 0.78, 0.36)
		k.push(Vector3(cos(a) * 0.77, 0.167, 0.172 + sin(a) * 0.77)).cyl(0.031, 0.046, 6, 0.003).pop()

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.796, 0, 0.172), Vector3(0, 90, 0))
		k.mat(STAHL, 0.67, 0.46)
		k.extrude(PackedVector2Array([
			Vector2(-0.354, 0.344),
			Vector2(0.354, 0.344),
			Vector2(0.296, 0.661),
			Vector2(0.225, 1.655),
			Vector2(0.169, 1.804),
			Vector2(-0.169, 1.804),
			Vector2(-0.225, 1.655),
			Vector2(-0.29, 0.661)
		]), 0.152, 0.018)
		k.mat(SALBEI, 0.47, 0.51)
		k.push(Vector3(0, 0, s * 0.076))
		k.extrude(PackedVector2Array([
			Vector2(-0.237, 0.512),
			Vector2(0.237, 0.512),
			Vector2(0.125, 1.387),
			Vector2(-0.125, 1.387)
		]), 0.047, 0.009)
		k.pop()
		k.pop()

		k.mat(EISEN, 0.74, 0.39)
		k.push_dir(Vector3(s * 0.754, 1.62, 0.172), Vector3(s, 0, 0)).cyl(0.23, 0.226, 24, 0.012).pop()
		k.mat(ORANGE, 0.53, 0.46)
		k.push_dir(Vector3(s * 0.866, 1.62, 0.172), Vector3(s, 0, 0)).cyl(0.173, 0.068, 20, 0.009).pop()
		k.mat(ALU, 0.8, 0.33)
		k.push_dir(Vector3(s * 0.88, 1.62, 0.172), Vector3(s, 0, 0)).cyl(0.104, 0.039, 16, 0.006).pop()

	k.push(Vector3(0, 1.62, 0), Vector3(90, 0, 0))
	k.mat(EISEN, 0.65, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(0.602, -2.1),
		Vector2(0.699, -2.1),
		Vector2(0.727, -2.071),
		Vector2(0.727, -1.92),
		Vector2(0.686, -1.883),
		Vector2(0.686, 1.638),
		Vector2(0.714, 1.695),
		Vector2(0.714, 1.857),
		Vector2(0.594, 1.857),
		Vector2(0.594, -1.998),
		Vector2(0.602, -2.1)
	]), 32)

	k.mat(CREME, 0.42, 0.48)
	for y: float in [-1.423, -0.48, 0.491, 1.303]:
		var h := 0.867 if y < 1.0 else 0.681
		k.push(Vector3(0, y, 0))
		_ring(k, 0.706, 0.664, h, 32)
		k.pop()

	for y: float in [-1.884, -0.95, 0.011, 0.951, 1.688]:
		k.mat(STAHL, 0.69, 0.43)
		k.push(Vector3(0, y, 0))
		_ring(k, 0.746, 0.657, 0.092, 32)
		k.pop()

	k.mat(STAHL, 0.71, 0.45)
	k.push(Vector3(0, 0.172, 0))
	_ring(k, 0.78, 0.672, 0.21, 32)
	k.pop()
	k.mat(GUMMI, 0.08, 0.82)
	for y: float in [-1.707, -0.802, 0.217, 1.217]:
		k.push(Vector3(0, y, 0))
		_ring(k, 0.61, 0.536, 0.046, 28)
		k.pop()

	k.mat(Color("869da4"), 0.94, 0.12)
	k.lathe(PackedVector2Array([
		Vector2(0, 1.62),
		Vector2(0.164, 1.614),
		Vector2(0.329, 1.588),
		Vector2(0.484, 1.542),
		Vector2(0.597, 1.491),
		Vector2(0.615, 1.491),
		Vector2(0.615, 1.701),
		Vector2(0, 1.701)
	]), 32)
	k.mat(STAHL, 0.7, 0.43)
	k.push(Vector3(0, 1.833, 0)).cyl(0.696, 0.157, 28, 0.014).pop()
	k.mat(SALBEI, 0.47, 0.48)
	k.push(Vector3(0, 1.957, 0)).cyl(0.492, 0.145, 24, 0.013, 0.391).pop()
	k.mat(EISEN, 0.69, 0.42)
	k.push(Vector3(0, 2.039, 0)).cyl(0.249, 0.122, 20, 0.011).pop()

	k.mat(EISEN, 0.76, 0.34)
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90 + 45, 0))
		k.box(Vector3(0.556, 0.076, 0.035), 0.004, Vector3(0.351, -1.784, 0))
		k.pop()
	k.push(Vector3(0, -1.786, 0)).cyl(0.132, 0.174, 20, 0.008).pop()
	k.mat(Color("afc2c6"), 0.91, 0.14)
	k.push(Vector3(0, -1.701, 0)).cyl(0.124, 0.044, 20, 0.005, 0.101).pop()

	for i: int in range(6):
		k.push(Vector3.ZERO, Vector3(0, i * 60 + 30, 0))
		k.mat(STAHL, 0.65, 0.43)
		k.box(Vector3(0.057, 3.532, 0.053), 0.006, Vector3(0.71, -0.103, 0))
		k.mat(ORANGE, 0.49, 0.49)
		for y: float in [-1.842, 1.634]:
			k.box(Vector3(0.078, 0.131, 0.093), 0.009, Vector3(0.715, y, 0))
		k.pop()
	k.pop()

	k.mat(DATEN, 0.19, 0.62)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.22, 1.351, 1.983),
		Vector3(0.436, 1.177, 1.832),
		Vector3(0.568, 0.821, 1.365),
		Vector3(0.676, 0.613, 0.846),
		Vector3(0.739, 0.555, 0.413)
	]), 3), 0.033, 8)
	k.mat(STROM, 0.25, 0.55)
	k.tube(PackedVector3Array([
		Vector3(-0.754, 1.528, 0.336),
		Vector3(-0.754, 1.295, 0.382),
		Vector3(-0.754, 0.689, 0.441),
		Vector3(-0.672, 0.423, 0.422)
	]), 0.023, 8)


# Die Innenradien sind um die Polygonsehne korrigiert.
# Auch zwischen zwei Stuetzpunkten bleiben 4.2 m Radius frei.

static func _antennenring(k: MeshKit) -> void:
	var n := 96
	var innen := 4.2 / cos(PI / float(n))
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.73, 0.43)
		k.push(Vector3(0, s * 0.242, 0))
		_ring(k, 4.467, 4.299, 0.105, n)
		k.pop()
		k.mat(SALBEI, 0.48, 0.48)
		k.push(Vector3(0, s * 0.29, 0))
		_ring(k, 4.427, 4.351, 0.048, n)
		k.pop()

	k.mat(EISEN, 0.66, 0.46)
	k.push(Vector3.ZERO)
	_ring(k, 4.356, 4.302, 0.415, n)
	k.pop()

	for i: int in range(48):
		var a := i * 7.5
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		k.mat(STAHL, 0.68, 0.45)
		k.box(Vector3(0.126, 0.497, 0.061), 0.006, Vector3(4.392, 0, 0))
		var s := 1.0 if i % 2 == 0 else -1.0
		var b := deg_to_rad(7.5)
		k.mat(ALU, 0.68, 0.44)
		_rohr(k, Vector3(4.413, -s * 0.232, 0), Vector3(4.413 * cos(b), s * 0.232, -4.413 * sin(b)), 0.025, 6)
		k.pop()

	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.mat(GRUEN, 0.49, 0.52)
		k.box(Vector3(0.166, 0.384, 0.235), 0.016, Vector3(4.461, 0, 0))
		k.mat(EISEN, 0.73, 0.4)
		_rohr(k, Vector3(4.501, 0, 0), Vector3(4.664, 0, 0), 0.058, 10)
		k.mat(CREME, 0.32, 0.43)
		k.push_dir(Vector3(4.557, 0, 0), Vector3.RIGHT).cyl(0.077, 0.071, 10, 0.004).pop()
		k.mat(ALU, 0.81, 0.33)
		for s: float in [-1.0, 1.0]:
			_rohr(k, Vector3(4.664, s * 0.021, 0), Vector3(4.664, s * 0.45, 0), 0.036, 8)
			k.mat(GUMMI, 0.08, 0.72)
			k.push(Vector3(4.664, s * 0.079, 0)).cyl(0.036, 0.076, 8, 0.003).pop()
			k.mat(ALU, 0.81, 0.33)
		k.mat(OCKER, 0.68, 0.41)
		k.push(Vector3(4.664, 0, 0)).cyl(0.036, 0.079, 8, 0.003).pop()
		k.pop()

	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90 + 45, 0))
		k.mat(ORANGE, 0.51, 0.47)
		k.box(Vector3(4.401 - innen, 0.574, 0.364), 0.016, Vector3((4.401 + innen) * 0.5, 0, 0))
		k.mat(EISEN, 0.68, 0.41)
		k.push_dir(Vector3(innen + 0.032, 0, 0), Vector3.LEFT).cyl(0.127, 0.064, 16, 0.006).pop()
		k.mat(OCKER, 0.73, 0.35)
		k.push_dir(Vector3(innen + 0.019, 0, 0), Vector3.LEFT).cyl(0.074, 0.038, 12, 0.003).pop()
		k.mat(ALU, 0.81, 0.35)
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(4.265, s * 0.29, 0)).cyl(0.039, 0.052, 6, 0.003).pop()
		k.pop()
	k.pop()


# Geschlossene Duesenwand mit durchgehendem Hohlprofil.
# Lokal verlaeuft die Brennkammer entlang +Y, im Modell entlang +Z.

static func _triebwerk(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	k.mat(STAHL, 0.77, 0.42)
	k.push(Vector3(0, -1.014, 0)).cyl(0.592, 0.172, 32, 0.014).pop()
	k.mat(EISEN, 0.75, 0.46)
	k.push(Vector3(0, -0.919, 0)).cyl(0.488, 0.106, 28, 0.009).pop()
	k.mat(SALBEI, 0.49, 0.53)
	k.push(Vector3(0, -0.803, 0)).cyl(0.424, 0.179, 28, 0.012, 0.373).pop()

	for i: int in range(12):
		var a := TAU * float(i) / 12.0
		k.mat(ALU, 0.81, 0.34)
		k.push(Vector3(0.537 * cos(a), -0.913, 0.537 * sin(a))).cyl(0.033, 0.058, 6, 0.004).pop()

	k.mat(Color("53636a"), 0.84, 0.44)
	k.lathe(PackedVector2Array([
		Vector2(0.218, -0.793),
		Vector2(0.353, -0.793),
		Vector2(0.382, -0.716),
		Vector2(0.382, -0.542),
		Vector2(0.348, -0.391),
		Vector2(0.29, -0.263),
		Vector2(0.276, -0.162),
		Vector2(0.312, -0.033),
		Vector2(0.41, 0.151),
		Vector2(0.546, 0.403),
		Vector2(0.666, 0.666),
		Vector2(0.748, 0.912),
		Vector2(0.771, 1.029),
		Vector2(0.771, 1.077),
		Vector2(0.697, 1.077),
		Vector2(0.687, 0.993),
		Vector2(0.667, 0.908),
		Vector2(0.586, 0.688),
		Vector2(0.469, 0.427),
		Vector2(0.333, 0.177),
		Vector2(0.238, -0.005),
		Vector2(0.201, -0.146),
		Vector2(0.209, -0.281),
		Vector2(0.268, -0.426),
		Vector2(0.3, -0.558),
		Vector2(0.3, -0.681),
		Vector2(0.218, -0.793)
	]), 40, 42.0)

	k.mat(Color("252c30"), 0.46, 0.86)
	k.lathe(PackedVector2Array([
		Vector2(0.68, 0.989),
		Vector2(0.774, 0.989),
		Vector2(0.8, 1.014),
		Vector2(0.8, 1.075),
		Vector2(0.783, 1.1),
		Vector2(0.684, 1.1),
		Vector2(0.669, 1.072),
		Vector2(0.669, 1.021),
		Vector2(0.68, 0.989)
	]), 40)

	k.mat(Color("353a3b"), 0.58, 0.73)
	k.lathe(PackedVector2Array([
		Vector2(0.56, 0.648),
		Vector2(0.603, 0.648),
		Vector2(0.684, 0.901),
		Vector2(0.705, 1.016),
		Vector2(0.655, 1.016),
		Vector2(0.638, 0.916),
		Vector2(0.56, 0.648)
	]), 40)

	k.mat(EISEN, 0.72, 0.49)
	k.push(Vector3(0, -0.744, 0)).cyl(0.307, 0.081, 28, 0.007).pop()
	k.mat(Color("171e21"), 0.48, 0.79)
	k.push(Vector3(0, -0.697, 0)).cyl(0.203, 0.043, 24, 0.004).pop()

	for y: float in [-0.691, -0.575, -0.46]:
		k.mat(OCKER, 0.76, 0.43)
		k.push(Vector3(0, y, 0))
		_ring(k, 0.411, 0.347, 0.047, 28)
		k.pop()
	k.mat(STAHL, 0.76, 0.43)
	k.push(Vector3(0, -0.176, 0))
	_ring(k, 0.329, 0.255, 0.089, 28)
	k.pop()
	k.push(Vector3(0, 0.413, 0))
	_ring(k, 0.582, 0.516, 0.055, 32)
	k.pop()
	k.push(Vector3(0, 0.829, 0))
	_ring(k, 0.748, 0.688, 0.062, 36)
	k.pop()

	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.mat(Color("98704a"), 0.77, 0.46)
		k.tube(PackedVector3Array([
			Vector3(0.383, -0.715, 0),
			Vector3(0.396, -0.548, 0),
			Vector3(0.36, -0.387, 0),
			Vector3(0.301, -0.252, 0),
			Vector3(0.297, -0.151, 0),
			Vector3(0.332, -0.032, 0),
			Vector3(0.428, 0.15, 0),
			Vector3(0.56, 0.4, 0),
			Vector3(0.681, 0.665, 0),
			Vector3(0.76, 0.91, 0),
			Vector3(0.773, 1.01, 0)
		]), 0.022, 6)
		k.pop()

	k.mat(TREIBSTOFF, 0.37, 0.47)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.478, -1.046, 0.082),
		Vector3(0.586, -0.902, 0.082),
		Vector3(0.608, -0.652, 0.082),
		Vector3(0.584, -0.469, 0.082),
		Vector3(0.466, -0.371, 0.082),
		Vector3(0.322, -0.364, 0.082)
	]), 3), 0.052, 10)

	k.mat(ALU, 0.78, 0.37)
	for y: float in [-0.795, -0.563]:
		k.push(Vector3(0.603, y, 0.082)).cyl(0.071, 0.071, 12, 0.005).pop()
	k.mat(ORANGE, 0.55, 0.46)
	k.box(Vector3(0.244, 0.074, 0.124), 0.009, Vector3(0.496, -0.573, 0.082))
	k.mat(OCKER, 0.76, 0.39)
	k.push_dir(Vector3(0.397, -0.367, 0.082), Vector3.RIGHT).cyl(0.081, 0.099, 12, 0.006).pop()

	k.mat(DATEN, 0.27, 0.64)
	k.tube(PackedVector3Array([
		Vector3(-0.454, -1.01, -0.125),
		Vector3(-0.51, -0.849, -0.125),
		Vector3(-0.498, -0.594, -0.125),
		Vector3(-0.413, -0.422, -0.125),
		Vector3(-0.311, -0.376, -0.125)
	]), 0.026, 8)
	k.mat(GRUEN, 0.48, 0.54)
	k.box(Vector3(0.166, 0.193, 0.162), 0.018, Vector3(-0.417, -0.632, -0.125))
	k.mat(STROM, 0.29, 0.52)
	k.tube(PackedVector3Array([
		Vector3(-0.386, -0.942, 0.084),
		Vector3(-0.453, -0.826, 0.084),
		Vector3(-0.453, -0.711, 0.041),
		Vector3(-0.432, -0.674, -0.07)
	]), 0.021, 8)
	k.pop()

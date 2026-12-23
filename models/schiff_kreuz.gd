extends RefCounted

# KREUZ KX-4 / vierarmiger Frachtberger
# Lokales Koordinatensystem der Greifer: +X nach aussen, Z entlang der Drehachse.

const STAHL := Color("77848a")
const BLANK := Color("b4bdbb")
const GUSS := Color("414e55")
const RAHMEN := Color("29363e")
const GUMMI := Color("20282b")
const TIEFE := Color("10191e")
const LACK := Color("d38a30")
const GELB := Color("efb443")
const WEISS := Color("d8d6c5")
const PETROL := Color("286669")
const ROT := Color("b84b32")
const MESSING := Color("a87943")
const LICHT := Color("75e3d1")


static func ids() -> PackedStringArray:
	return ["kreuz", "kreuz_ausleger"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"kreuz":
			_kreuz(k)
		"kreuz_ausleger":
			_kreuz_ausleger(k)
	return k.recenter()


static func _kreuz(k: MeshKit) -> void:
	_rumpf(k)
	_sensor(k)
	_antrieb(k)
	_winde(k)

	# Die vier Schwenkachsen sind quer zur jeweiligen Schliessrichtung gelagert.
	_gelenktraeger(k, Vector3(-0.55, 0.02, -0.665), 139.0, 0)
	_gelenktraeger(k, Vector3(0.55, 0.02, -0.665), 41.0, 1)
	_gelenktraeger(k, Vector3(-0.55, 0.02, 0.665), -139.0, 2)
	_gelenktraeger(k, Vector3(0.55, 0.02, 0.665), -41.0, 3)

	_ausgleichsleine(k)


static func _kreuz_ausleger(k: MeshKit) -> void:
	_ausleger(k, 3)


static func _gelenktraeger(k: MeshKit, ort: Vector3, winkel: float, typ: int) -> void:
	k.push(ort, Vector3(0, winkel, 0))
	k.mat(RAHMEN, 0.68, 0.48)
	k.box(Vector3(0.56, 0.32, 0.47), 0.045, Vector3(-0.24, -0.025, 0))

	for s: float in [-1.0, 1.0]:
		k.mat(GUSS, 0.64, 0.46)
		k.push(Vector3(0, 0, s * 0.288))
		k.extrude(PackedVector2Array([
			Vector2(-0.49, -0.16),
			Vector2(-0.43, 0.14),
			Vector2(-0.12, 0.205),
			Vector2(0.065, 0.18),
			Vector2(0.15, 0.09),
			Vector2(0.155, -0.085),
			Vector2(0.035, -0.19),
			Vector2(-0.27, -0.205)
		]), 0.075, 0.012)
		k.pop()

	_ausleger(k, typ)
	k.pop()


static func _rumpf(k: MeshKit) -> void:
	# Laengstragwerk mit eingezogener Taille und abgesetzten Panzerblechen.
	k.mat(RAHMEN, 0.72, 0.46)
	k.push(Vector3(0, -0.035, 0), Vector3(-90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.28, -1.32),
		Vector2(-0.43, -1.12),
		Vector2(-0.47, -0.72),
		Vector2(-0.35, -0.33),
		Vector2(-0.35, 0.37),
		Vector2(-0.46, 0.73),
		Vector2(-0.39, 1.12),
		Vector2(-0.23, 1.30),
		Vector2(0.23, 1.30),
		Vector2(0.39, 1.12),
		Vector2(0.46, 0.73),
		Vector2(0.35, 0.37),
		Vector2(0.35, -0.33),
		Vector2(0.47, -0.72),
		Vector2(0.43, -1.12),
		Vector2(0.28, -1.32)
	]), 0.47, 0.045)
	k.pop()

	for z: float in [-0.665, 0.665]:
		k.mat(GUSS, 0.65, 0.48)
		k.box(Vector3(1.055, 0.365, 0.42), 0.062, Vector3(0, -0.005, z))
		k.mat(STAHL, 0.7, 0.41)
		k.box(Vector3(0.83, 0.068, 0.32), 0.018, Vector3(0, 0.195, z))
		for s: float in [-1.0, 1.0]:
			k.mat(BLANK, 0.82, 0.32)
			k.bolt(Vector3(s * 0.325, 0.224, z), Vector3.UP, 0.026)

	# Oberes Elektronikgehaeuse.
	k.mat(PETROL, 0.38, 0.51)
	k.push(Vector3(0, 0.243, -0.045), Vector3(-90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.31, -0.60),
		Vector2(-0.34, -0.39),
		Vector2(-0.33, 0.39),
		Vector2(-0.23, 0.63),
		Vector2(0.23, 0.63),
		Vector2(0.33, 0.39),
		Vector2(0.34, -0.39),
		Vector2(0.31, -0.60)
	]), 0.245, 0.035)
	k.pop()

	k.mat(GUMMI, 0.15, 0.78)
	k.box(Vector3(0.565, 0.028, 0.70), 0.012, Vector3(0, 0.366, -0.10))
	k.mat(WEISS, 0.31, 0.54)
	k.box(Vector3(0.535, 0.037, 0.665), 0.014, Vector3(0, 0.387, -0.10))

	k.mat(PETROL, 0.28, 0.61)
	k.push(Vector3(0, 0.410, -0.19), Vector3(-90, 0, 0))
	k.label("KX-4", 0.125)
	k.pop()
	k.mat(GUSS, 0.28, 0.62)
	k.push(Vector3(0, 0.410, -0.045), Vector3(-90, 0, 0))
	k.label("BERGER", 0.057)
	k.pop()

	k.mat(LACK, 0.38, 0.48)
	k.box(Vector3(0.475, 0.012, 0.055), 0.003, Vector3(0, 0.408, 0.115))

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.76, 0.4)
		k.box(Vector3(0.075, 0.12, 0.76), 0.017, Vector3(s * 0.355, 0.20, -0.01))
		k.mat(GUMMI, 0.1, 0.76)
		k.box(Vector3(0.046, 0.16, 0.52), 0.014, Vector3(s * 0.365, -0.065, 0))
		for j: int in range(4):
			k.mat(GUSS, 0.65, 0.48)
			k.box(Vector3(0.063, 0.18, 0.041), 0.008,
				Vector3(s * 0.379, -0.058, -0.195 + j * 0.13))

	# Unterseitige Prallplatte und gefederte Auflage fuer die geborgene Fracht.
	k.mat(GUSS, 0.62, 0.52)
	k.box(Vector3(0.62, 0.115, 1.52), 0.034, Vector3(0, -0.275, 0.02))
	k.mat(GUMMI, 0.05, 0.87)
	k.box(Vector3(0.51, 0.095, 1.24), 0.028, Vector3(0, -0.355, 0.02))
	for j: int in range(5):
		k.mat(RAHMEN, 0.17, 0.8)
		k.box(Vector3(0.48, 0.036, 0.095), 0.012,
			Vector3(0, -0.407, -0.44 + j * 0.23))


static func _sensor(k: MeshKit) -> void:
	# Stirnseitiger Entfernungsmesser mit zurueckgesetzter Optik.
	k.mat(LACK, 0.42, 0.48)
	k.box(Vector3(0.66, 0.42, 0.40), 0.065, Vector3(0, 0.005, -1.115))
	k.mat(RAHMEN, 0.64, 0.44)
	k.box(Vector3(0.56, 0.315, 0.115), 0.035, Vector3(0, 0.005, -1.322))

	k.push_dir(Vector3(-0.075, 0.005, -1.37), Vector3.FORWARD)
	k.mat(STAHL, 0.8, 0.36)
	k.lathe(PackedVector2Array([
		Vector2(0.123, -0.035),
		Vector2(0.139, -0.017),
		Vector2(0.139, 0.045),
		Vector2(0.123, 0.065),
		Vector2(0.096, 0.065),
		Vector2(0.089, 0.045),
		Vector2(0.089, -0.022),
		Vector2(0.123, -0.035)
	]), 16)
	k.mat(TIEFE, 0.37, 0.24)
	k.push(Vector3(0, 0.008, 0)).cyl(0.092, 0.034, 16, 0.004).pop()
	k.mat(Color("326e78"), 0.45, 0.15, 0.19)
	k.push(Vector3(0, 0.027, 0)).ellipsoid(Vector3(0.074, 0.014, 0.074), 16, 5).pop()
	k.pop()

	for y: float in [-0.057, 0.057]:
		k.mat(GUMMI, 0.15, 0.64)
		k.box(Vector3(0.105, 0.065, 0.026), 0.009, Vector3(0.158, y, -1.385))
		k.mat(LICHT if y > 0.0 else GELB, 0.12, 0.25, 0.84)
		k.box(Vector3(0.078, 0.036, 0.016), 0.006, Vector3(0.158, y, -1.404))

	k.mat(STAHL, 0.73, 0.43)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.285, 0.135, -1.21),
		Vector3(-0.295, 0.215, -1.37),
		Vector3(-0.225, 0.225, -1.445),
		Vector3(0.225, 0.225, -1.445),
		Vector3(0.295, 0.215, -1.37),
		Vector3(0.285, 0.135, -1.21)
	]), 2), 0.018, 7)


static func _antrieb(k: MeshKit) -> void:
	k.mat(GUSS, 0.64, 0.5)
	k.box(Vector3(0.71, 0.39, 0.45), 0.055, Vector3(0, -0.015, 1.075))

	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(s * 0.181, -0.018, 1.265), Vector3.BACK)
		k.mat(STAHL, 0.81, 0.4)
		k.lathe(PackedVector2Array([
			Vector2(0.135, -0.075),
			Vector2(0.15, -0.025),
			Vector2(0.15, 0.025),
			Vector2(0.119, 0.07),
			Vector2(0.142, 0.174),
			Vector2(0.142, 0.19),
			Vector2(0.121, 0.19),
			Vector2(0.092, 0.075),
			Vector2(0.083, 0.008),
			Vector2(0.135, -0.075)
		]), 14)
		k.mat(TIEFE, 0.46, 0.71)
		k.push(Vector3(0, 0.024, 0)).cyl(0.092, 0.024, 14, 0.0).pop()
		k.mat(MESSING, 0.72, 0.46)
		k.push(Vector3(0, 0.027, 0)).cyl(0.158, 0.027, 14, 0.004).pop()
		k.mat(GUMMI, 0.3, 0.72)
		k.push(Vector3(0, 0.046, 0)).cyl(0.099, 0.018, 14, 0.002).pop()
		k.pop()

	k.mat(PETROL, 0.47, 0.49)
	k.box(Vector3(0.565, 0.105, 0.33), 0.027, Vector3(0, 0.207, 1.07))
	k.mat(TIEFE, 0.32, 0.72)
	for j: int in range(4):
		k.box(Vector3(0.37, 0.016, 0.027), 0.004,
			Vector3(0, 0.263, 0.965 + j * 0.066))


static func _winde(k: MeshKit) -> void:
	# Querliegende Seiltrommel mit seitlichen Lagerboecken.
	for s: float in [-1.0, 1.0]:
		k.mat(GUSS, 0.68, 0.48)
		k.box(Vector3(0.078, 0.255, 0.30), 0.022, Vector3(s * 0.248, 0.324, 0.68))

	k.push_dir(Vector3(0, 0.421, 0.68), Vector3.RIGHT)
	k.mat(GUSS, 0.7, 0.48)
	k.cyl(0.114, 0.65, 14, 0.012)
	k.mat(GUMMI, 0.18, 0.81)
	k.cyl(0.148, 0.337, 16, 0.008)
	for s: float in [-1.0, 1.0]:
		k.mat(LACK, 0.43, 0.48)
		k.push(Vector3(0, s * 0.184, 0)).cyl(0.185, 0.038, 16, 0.007).pop()
		k.mat(BLANK, 0.8, 0.36)
		k.push(Vector3(0, s * 0.333, 0)).cyl(0.074, 0.04, 8, 0.006).pop()

	k.mat(Color("65706d"), 0.53, 0.62)
	for j: int in range(5):
		k.push(Vector3(0, -0.13 + j * 0.065, 0))
		k.torus(0.15, 0.013, 14, 5)
		k.pop()
	k.pop()

	k.mat(STAHL, 0.72, 0.44)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.28, 0.325, 0.55),
		Vector3(-0.28, 0.595, 0.60),
		Vector3(-0.19, 0.65, 0.66),
		Vector3(0.19, 0.65, 0.66),
		Vector3(0.28, 0.595, 0.60),
		Vector3(0.28, 0.325, 0.55)
	]), 2), 0.022, 7)


static func _ausgleichsleine(k: MeshKit) -> void:
	# Die Leine liegt ausserhalb der linken Rumpfseite zwischen zwei Achskappen.
	var a := Vector3(-0.786, 0.256, -0.395)
	var b := Vector3(-0.786, 0.256, 0.395)

	for p: Vector3 in [a, b]:
		k.mat(MESSING, 0.72, 0.43)
		k.push(Vector3(p.x, 0.191, p.z)).cyl(0.048, 0.137, 10, 0.006).pop()
		k.mat(STAHL, 0.8, 0.34)
		k.push_dir(p, Vector3.RIGHT).torus(0.049, 0.013, 12, 6).pop()

	var leine := PackedVector3Array([
		a,
		Vector3(-0.815, 0.275, -0.32),
		Vector3(-0.86, 0.23, -0.145),
		Vector3(-0.876, 0.193, 0.035),
		Vector3(-0.852, 0.22, 0.225),
		Vector3(-0.811, 0.275, 0.33),
		b
	])
	k.mat(Color("b59a68"), 0.35, 0.7)
	k.tube(MeshKit.smooth_points(leine, 3), 0.014, 7)
	k.mat(ROT, 0.28, 0.54)
	k.push_dir(Vector3(-0.875, 0.197, 0.026), Vector3(0.015, -0.025, 1))
	k.cyl(0.026, 0.105, 8, 0.004)
	k.pop()


static func _ausleger(k: MeshKit, typ: int) -> void:
	var breite := 0.78
	var laenge := 1.0
	var farbe := LACK
	var tiefe := 1.0
	match typ:
		0:
			breite = 0.675
			laenge = 0.945
			farbe = WEISS
			tiefe = 0.82
		1:
			breite = 0.79
			laenge = 1.0
			farbe = LACK
			tiefe = 0.93
		2:
			breite = 0.815
			laenge = 0.988
			farbe = LACK
			tiefe = 1.0
		3:
			breite = 0.765
			laenge = 1.0
			farbe = PETROL
			tiefe = 1.08

	_scharnier(k, farbe)

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(laenge, 1.0, 1.0))
	_armholm(k, farbe)
	_fangtrichter(k, breite, tiefe, farbe, typ)
	_hydraulik(k, typ)
	_greifzinken(k, breite, tiefe, typ)
	k.pop()


static func _scharnier(k: MeshKit, farbe: Color) -> void:
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.mat(GUSS, 0.71, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.265),
		Vector2(0.18, -0.265),
		Vector2(0.209, -0.244),
		Vector2(0.22, -0.19),
		Vector2(0.22, 0.19),
		Vector2(0.209, 0.244),
		Vector2(0.18, 0.265),
		Vector2(0, 0.265)
	]), 16)
	k.mat(farbe, 0.43, 0.47)
	k.cyl(0.226, 0.285, 16, 0.012)

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.8, 0.39)
		k.push(Vector3(0, s * 0.287, 0)).cyl(0.15, 0.116, 14, 0.009).pop()
		k.mat(GUMMI, 0.24, 0.68)
		k.push(Vector3(0, s * 0.346, 0)).cyl(0.118, 0.021, 14, 0.003).pop()
		k.mat(BLANK, 0.84, 0.33)
		k.push(Vector3(0, s * 0.365, 0)).cyl(0.081, 0.035, 6, 0.005).pop()
		k.mat(RAHMEN, 0.69, 0.5)
		k.push(Vector3(0, s * 0.384, 0)).cyl(0.034, 0.012, 6, 0.002).pop()
	k.pop()


static func _armholm(k: MeshKit, farbe: Color) -> void:
	k.mat(RAHMEN, 0.7, 0.47)
	k.extrude(PackedVector2Array([
		Vector2(0.045, -0.15),
		Vector2(0.25, -0.185),
		Vector2(0.77, -0.20),
		Vector2(1.05, -0.275),
		Vector2(1.275, -0.21),
		Vector2(1.27, 0.11),
		Vector2(0.86, 0.145),
		Vector2(0.29, 0.14),
		Vector2(0.06, 0.17)
	]), 0.35, 0.023)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 0.18))
		k.mat(farbe, 0.41, 0.5)
		k.extrude(PackedVector2Array([
			Vector2(0.14, -0.105),
			Vector2(0.32, -0.153),
			Vector2(0.76, -0.168),
			Vector2(1.10, -0.225),
			Vector2(1.18, -0.14),
			Vector2(1.10, 0.09),
			Vector2(0.41, 0.11),
			Vector2(0.21, 0.075)
		]), 0.055, 0.011)
		k.pop()

		k.mat(GUSS, 0.66, 0.48)
		k.box(Vector3(0.425, 0.085, 0.018), 0.007,
			Vector3(0.61, -0.037, s * 0.211))
		k.mat(STAHL, 0.76, 0.4)
		k.bolt(Vector3(0.31, -0.036, s * 0.203), Vector3(0, 0, s), 0.022)

	# Unten liegender Zuganker.
	k.mat(STAHL, 0.78, 0.39)
	_stab(k, Vector3(0.20, -0.15, 0), Vector3(1.16, -0.322, 0), 0.061, 10)
	k.mat(GUSS, 0.67, 0.46)
	_stab(k, Vector3(0.18, -0.145, 0), Vector3(0.64, -0.228, 0), 0.093, 12)


static func _stab(k: MeshKit, a: Vector3, b: Vector3, radius: float, seiten: int) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(radius, a.distance_to(b), seiten, 0.006)
	k.pop()


static func _hydraulik(k: MeshKit, typ: int) -> void:
	var a := Vector3(0.105, 0.208, -0.055)
	var b := Vector3(1.19, 0.237, -0.055)
	var d := (b - a).normalized()

	k.mat(GUSS, 0.68, 0.46)
	k.box(Vector3(0.155, 0.165, 0.20), 0.019, Vector3(0.15, 0.173, -0.055))
	k.box(Vector3(0.16, 0.19, 0.19), 0.019, Vector3(1.15, 0.173, -0.055))
	k.mat(BLANK, 0.9, 0.24)
	_stab(k, a, b, 0.043, 10)
	k.mat(GUSS, 0.72, 0.42)
	_stab(k, a, a + d * 0.63, 0.083, 12)
	k.mat(MESSING, 0.79, 0.37)
	_stab(k, a + d * 0.586, a + d * 0.652, 0.092, 12)

	# Druckleitung mit Bewegungsreserve am Gelenk.
	k.mat(GUMMI, 0.08, 0.73)
	var schlauch := PackedVector3Array([
		Vector3(-0.025, 0.16, 0.116),
		Vector3(0.02, 0.295, 0.155),
		Vector3(0.155, 0.345, 0.178),
		Vector3(0.35, 0.261, 0.163),
		Vector3(0.63, 0.195, 0.135),
		Vector3(0.88, 0.18, 0.13),
		Vector3(1.096, 0.174, 0.167)
	])
	k.tube(MeshKit.smooth_points(schlauch, 2), 0.022, 7)

	k.mat(ROT if typ == 3 else MESSING, 0.55, 0.47)
	k.push_dir(Vector3(0.633, 0.20, 0.135), Vector3(1, -0.15, 0))
	k.cyl(0.035, 0.07, 8, 0.004)
	k.pop()


# Achteckige Querschnitte mit abgeflachten Ecken.
# Die geneigte Hochachse knickt das Fangmaul zur Frachtseite ab.
static func _querschnitt(x: float, y: float, w: float, h: float, neigung: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	var hoch := Vector3(sin(neigung), cos(neigung), 0)
	var mitte := Vector3(x, y, 0)
	var e := minf(w * 0.30, h * 0.45)
	for q: Vector2 in [
		Vector2(-w + e, h),
		Vector2(w - e, h),
		Vector2(w, h - e),
		Vector2(w, -h + e),
		Vector2(w - e, -h),
		Vector2(-w + e, -h),
		Vector2(-w, -h + e),
		Vector2(-w, h - e)
	]:
		ring.push_back(mitte + Vector3.BACK * q.x + hoch * q.y)
	return ring


static func _mantel(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, innen: bool, abrieb: float = 0.0) -> void:
	for i: int in range(8):
		var j := (i + 1) % 8
		var p := a[i]
		var q := a[j]
		var r := b[j]
		var s := b[i]
		var n := (s - p).cross(q - p).normalized()
		if innen:
			n = -n
		k.quad(k.vert(p, n, abrieb), k.vert(q, n, abrieb),
			k.vert(r, n, abrieb), k.vert(s, n, abrieb))


static func _stirnring(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, n: Vector3) -> void:
	for i: int in range(8):
		var j := (i + 1) % 8
		k.quad(k.vert(a[i], n, 1.0), k.vert(a[j], n, 1.0),
			k.vert(b[j], n, 1.0), k.vert(b[i], n, 1.0))


static func _boden(k: MeshKit, ring: PackedVector3Array, mitte: Vector3, n: Vector3) -> void:
	var c := k.vert(mitte, n)
	for i: int in range(8):
		var j := (i + 1) % 8
		k.tri(c, k.vert(ring[i], n), k.vert(ring[j], n))


static func _fangtrichter(k: MeshKit, w: float, t: float, farbe: Color, typ: int) -> void:
	var winkel := 0.64
	var n := Vector3(cos(winkel), -sin(winkel), 0)
	var vorn := Vector3(1.752, -0.47 * t, 0)
	var h := 0.38

	var r0 := _querschnitt(0.79, -0.025, 0.205, 0.166, 0.0)
	var r1 := _querschnitt(1.01, -0.058, 0.292, 0.218, 0.10)
	var r2 := _querschnitt(1.247, -0.116 * t, w * 0.60, 0.266, 0.24)
	var r3 := _querschnitt(1.485, -0.255 * t, w * 0.86, 0.323, 0.46)
	var r4 := _querschnitt(1.685, -0.418 * t, w * 0.982, 0.372, winkel)
	var r5 := _querschnitt(vorn.x, vorn.y, w, h, winkel)

	k.mat(GUSS, 0.69, 0.47)
	_mantel(k, r0, r1, false)
	k.mat(farbe, 0.43, 0.49)
	_mantel(k, r1, r2, false)
	_mantel(k, r2, r3, false)
	k.mat(farbe.darkened(0.075), 0.46, 0.51)
	_mantel(k, r3, r4, false)

	# Durchgehende metallene Stosskante, dahinter eine hohle, dunkle Aufnahme.
	k.mat(STAHL, 0.8, 0.39)
	_mantel(k, r4, r5, false, 0.8)
	var i5 := _querschnitt(vorn.x, vorn.y, w - 0.073, h - 0.066, winkel)
	_stirnring(k, r5, i5, n)

	var i4 := _querschnitt(1.67, -0.407 * t, w - 0.095, 0.296, winkel)
	var i3 := _querschnitt(1.46, -0.242 * t, w * 0.75, 0.246, 0.46)
	var i2 := _querschnitt(1.235, -0.108 * t, w * 0.49, 0.186, 0.24)
	k.mat(GUMMI, 0.16, 0.81)
	_mantel(k, i5, i4, true)
	k.mat(RAHMEN, 0.55, 0.64)
	_mantel(k, i4, i3, true)
	k.mat(TIEFE, 0.28, 0.83)
	_mantel(k, i3, i2, true)
	_boden(k, i2, Vector3(1.235, -0.108 * t, 0), Vector3(cos(0.24), -sin(0.24), 0))

	# Aussenliegende Versteifungsrippen folgen der Aufweitung des Blechs.
	for s: float in [-1.0, 1.0]:
		var rippe := PackedVector3Array([
			Vector3(0.89, 0.131, s * 0.125),
			Vector3(1.047, 0.168, s * 0.182),
			Vector3(1.313, -0.116 * t + 0.264, s * w * 0.425),
			Vector3(1.633, -0.255 * t + 0.294, s * w * 0.645),
			Vector3(1.906, -0.418 * t + 0.304, s * w * 0.752)
		])
		k.mat(STAHL if typ == 3 else GUSS, 0.74, 0.43)
		k.tube(rippe, 0.027, 7)

	# Die drei gepolsterten Backen haben einen herausnehmbaren Einsatz.
	# Am vierten Arm ist er ausgebaut, die komplette Tiefe bleibt sichtbar.
	if typ != 3:
		_backeneinsatz(k, vorn, winkel, w, typ)
	else:
		_offene_backe(k, vorn, winkel, w)

	_warnfeld(k, w, t, typ)


static func _backeneinsatz(k: MeshKit, vorn: Vector3, winkel: float, w: float, typ: int) -> void:
	var n := Vector3(cos(winkel), -sin(winkel), 0)
	k.push(vorn - n * 0.105, Vector3(0, 0, -rad_to_deg(winkel)))
	k.mat(GUSS, 0.65, 0.51)
	k.box(Vector3(0.125, 0.535, (w - 0.088) * 2.0), 0.035)

	var anzahl := 4 if typ == 0 else 5
	var nutz := (w - 0.127) * 2.0
	var teilung := nutz / float(anzahl)
	for j: int in range(anzahl):
		var z := -nutz * 0.5 + (j + 0.5) * teilung
		k.mat(GUMMI, 0.08, 0.86)
		k.box(Vector3(0.095, 0.438, teilung - 0.022), 0.018,
			Vector3(0.063, 0, z))
		k.mat(Color("394344"), 0.13, 0.76)
		k.box(Vector3(0.03, 0.275, teilung * 0.64), 0.009,
			Vector3(0.112, -0.015, z))
	k.pop()


static func _offene_backe(k: MeshKit, vorn: Vector3, winkel: float, w: float) -> void:
	var n := Vector3(cos(winkel), -sin(winkel), 0)
	k.push(vorn - n * 0.175, Vector3(0, 0, -rad_to_deg(winkel)))
	for s: float in [-1.0, 1.0]:
		k.mat(GUSS, 0.7, 0.5)
		k.box(Vector3(0.26, 0.075, 0.105), 0.013,
			Vector3(-0.027, -0.175, s * (w - 0.194)))
		k.mat(MESSING, 0.76, 0.43)
		k.push_dir(Vector3(0.105, -0.175, s * (w - 0.194)), Vector3.RIGHT)
		k.cyl(0.041, 0.035, 8, 0.004)
		k.pop()
	k.pop()


static func _warnfeld(k: MeshKit, w: float, t: float, typ: int) -> void:
	# Eingelassene Kennplatte auf dem rueckwaertigen Teil des Trichters.
	var x := 1.41
	var y := 0.105 - (t - 1.0) * 0.18
	k.push(Vector3(x, y + 0.023, 0), Vector3(0, 0, -18.0))
	k.mat(RAHMEN, 0.45, 0.54)
	k.box(Vector3(0.204, 0.037, w * 0.76), 0.012)
	k.mat(GELB if typ != 0 else ROT, 0.32, 0.5)
	k.box(Vector3(0.17, 0.014, w * 0.70), 0.005, Vector3(0, 0.022, 0))
	k.mat(TIEFE, 0.19, 0.65)
	for j: int in range(3):
		k.push(Vector3(0, 0.033, (j - 1) * 0.133), Vector3(0, -28, 0))
		k.box(Vector3(0.174, 0.008, 0.048), 0.002)
		k.pop()
	k.pop()


static func _greifzinken(k: MeshKit, w: float, t: float, typ: int) -> void:
	# Zwei nach innen gekruemmte Lastfinger unter jeder Trichterschale.
	for s: float in [-1.0, 1.0]:
		var versatz := 0.0
		if typ == 3 and s > 0.0:
			versatz = 0.065
		var z := s * (w - 0.202)
		k.push(Vector3(0, -0.47 * (t - 1.0), z))
		k.mat(GUSS, 0.75, 0.45)
		k.extrude(PackedVector2Array([
			Vector2(1.34, -0.415),
			Vector2(1.545, -0.49),
			Vector2(1.645, -0.665),
			Vector2(1.605, -0.854),
			Vector2(1.47, -1.015 + versatz),
			Vector2(1.285, -1.091 + versatz),
			Vector2(1.105, -1.062 + versatz),
			Vector2(1.057, -0.981 + versatz),
			Vector2(1.30, -0.938 + versatz),
			Vector2(1.415, -0.845),
			Vector2(1.45, -0.72),
			Vector2(1.365, -0.595)
		]), 0.135, 0.016)

		k.mat(STAHL, 0.82, 0.37)
		k.push_dir(Vector3(1.495, -0.676, 0), Vector3.BACK)
		k.cyl(0.089, 0.174, 12, 0.009)
		k.pop()

		k.mat(GUMMI, 0.08, 0.87)
		k.push(Vector3(1.242, -0.955 + versatz, 0), Vector3(0, 0, 10.0))
		k.box(Vector3(0.235, 0.066, 0.151), 0.013)
		k.pop()

		k.mat(GELB if typ != 3 else ROT, 0.4, 0.51)
		k.push(Vector3(1.11, -1.014 + versatz, 0), Vector3(0, 0, 12.0))
		k.box(Vector3(0.088, 0.091, 0.149), 0.012)
		k.pop()
		k.pop()

extends RefCounted

const CREME := Color("ded9bc")
const HELL := Color("bdcbc1")
const STAHL := Color("5d7480")
const DUNKEL := Color("354851")
const GRUEN := Color("486857")
const OCKER := Color("b18b43")
const ORANGE := Color("ea7a26")
const GUMMI := Color("202729")
const METALL := Color("a5aca6")
const STROM := Color("d9a92e")
const TREIBSTOFF := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const GLAS := Color("174639")
const PHOSPHOR := Color("86e6a1")
const PAPIER := Color("e9dfbc")


static func ids() -> PackedStringArray:
	return [
		"vm_parabol",
		"vm_ausleger",
		"vm_triebwerk",
		"vm_lidar",
		"vm_solarfluegel",
		"vm_messtisch",
		"vm_schlafnische",
		"vm_kartenschrank"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"vm_parabol": _parabol(k)
		"vm_ausleger": _ausleger(k)
		"vm_triebwerk": _triebwerk(k)
		"vm_lidar": _lidar(k)
		"vm_solarfluegel": _solarfluegel(k)
		"vm_messtisch": _messtisch(k)
		"vm_schlafnische": _schlafnische(k)
		"vm_kartenschrank": _kartenschrank(k)
	return k.recenter()


static func _stab(k: MeshKit, a: Vector3, b: Vector3, r: float, n: int = 8) -> void:
	k.tube(PackedVector3Array([a, b]), r, n)


static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3, r: float, h: float, n: int = 16, fase: float = 0.003) -> void:
	k.push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _ring(k: MeshKit, p: Vector3, achse: Vector3, aussen: float, innen: float, h: float, n: int = 24) -> void:
	var d := h * 0.5
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(aussen, -d),
		Vector2(aussen, d),
		Vector2(innen, d),
		Vector2(innen, -d),
		Vector2(aussen, -d)
	]), n, 20.0)
	k.pop()


static func _griff(k: MeshKit, p: Vector3, breite: float, tiefe: float, r: float) -> void:
	var w := breite * 0.5
	k.push(p)
	k.tube(PackedVector3Array([
		Vector3(-w, 0, 0.008),
		Vector3(-w, 0, -tiefe * 0.65),
		Vector3(-w + r * 1.5, 0, -tiefe),
		Vector3(w - r * 1.5, 0, -tiefe),
		Vector3(w, 0, -tiefe * 0.65),
		Vector3(w, 0, 0.008)
	]), r, 8)
	k.pop()


static func _parabol(k: MeshKit) -> void:
	# Die lokale Y-Achse der Drehkoerper zeigt zum Schiff.
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	var profil := PackedVector2Array()
	for i: int in range(13):
		var r := 2.055 * float(i) / 12.0
		profil.push_back(Vector2(r, 0.355 - 0.182 * r * r))
	for i: int in range(12, -1, -1):
		var r := 2.055 * float(i) / 12.0
		profil.push_back(Vector2(r, 0.425 - 0.182 * r * r))
	k.mat(CREME, 0.32, 0.57).lathe(profil, 48, 42.0)

	# Umlaufendes, geschlossenes Randprofil.
	k.mat(STAHL, 0.72, 0.41)
	k.lathe(PackedVector2Array([
		Vector2(2.045, -0.458),
		Vector2(2.087, -0.458),
		Vector2(2.100, -0.441),
		Vector2(2.100, -0.337),
		Vector2(2.078, -0.316),
		Vector2(2.018, -0.316),
		Vector2(2.018, -0.413),
		Vector2(2.045, -0.458)
	]), 48, 22.0)

	# Radiale Paneelfugen und rueckwaertige Fachwerkrippen.
	for i: int in range(16):
		k.push(Vector3.ZERO, Vector3(0, i * 22.5, 0))
		var fuge := PackedVector3Array()
		var rippe := PackedVector3Array()
		for j: int in range(9):
			var r := 0.245 + 1.79 * float(j) / 8.0
			fuge.push_back(Vector3(r, 0.351 - 0.182 * r * r, 0))
			rippe.push_back(Vector3(r, 0.443 - 0.182 * r * r, 0))
		k.mat(Color("89988e"), 0.38, 0.61).tube(fuge, 0.009, 5)
		k.mat(STAHL, 0.72, 0.46).tube(rippe, 0.033, 6)
		if i % 2 == 0:
			k.mat(DUNKEL, 0.69, 0.47)
			_stab(k, Vector3(0.27, 0.564, 0), Vector3(1.63, -0.031, 0), 0.034, 7)
			k.mat(ORANGE, 0.45, 0.48)
			k.box(Vector3(0.115, 0.074, 0.112), 0.009, Vector3(1.985, -0.337, 0))
		k.pop()

	for r: float in [0.83, 1.48]:
		var y := 0.354 - 0.182 * r * r
		k.mat(Color("94a39a"), 0.46, 0.56)
		k.push(Vector3(0, y, 0)).torus(r, 0.011, 48, 5).pop()

	# Zentralkonus und Lager auf der Rueckseite.
	k.mat(GRUEN, 0.46, 0.51)
	k.push(Vector3(0, 0.455, 0)).cyl(0.43, 0.23, 24, 0.015, 0.31).pop()
	k.mat(GUMMI, 0.1, 0.73)
	k.push(Vector3(0, 0.583, 0)).cyl(0.324, 0.065, 24, 0.008).pop()
	k.mat(STAHL, 0.76, 0.4)
	k.push(Vector3(0, 0.643, 0)).cyl(0.36, 0.095, 24, 0.009).pop()
	k.mat(ORANGE, 0.5, 0.45)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.105, 0.208, 0.33), 0.022, Vector3(s * 0.224, 0.756, 0))
	k.mat(DUNKEL, 0.73, 0.4)
	_scheibe(k, Vector3(0, 0.755, 0), Vector3.RIGHT, 0.132, 0.62, 20, 0.012)
	k.mat(METALL, 0.81, 0.35)
	for s: float in [-1.0, 1.0]:
		_scheibe(k, Vector3(s * 0.321, 0.755, 0), Vector3.RIGHT, 0.088, 0.04, 12)
	k.mat(STAHL, 0.67, 0.48)
	k.box(Vector3(0.45, 0.09, 0.29), 0.012, Vector3(0, 0.855, 0))
	k.pop()

	# Dreibein mit breiten Befestigungsschuhen.
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 0, 90 + i * 120))
		var fuss := Vector3(1.77, 0, -0.226)
		var kopf := Vector3(0.137, 0, -0.736)
		k.mat(ORANGE, 0.45, 0.5)
		k.push(fuss, Vector3(0, 32, 0))
		k.box(Vector3(0.23, 0.175, 0.085), 0.014)
		k.pop()
		k.mat(STAHL, 0.74, 0.39)
		_stab(k, fuss, kopf, 0.042, 10)
		k.mat(METALL, 0.78, 0.33)
		_stab(k, fuss.lerp(kopf, 0.07), fuss.lerp(kopf, 0.145), 0.054, 10)
		if i == 0:
			k.mat(DATEN, 0.16, 0.68)
			k.tube(PackedVector3Array([
				Vector3(1.78, 0.038, -0.21),
				Vector3(1.57, 0.048, -0.325),
				Vector3(0.62, 0.044, -0.62),
				Vector3(0.12, 0.044, -0.756)
			]), 0.016, 7)
		k.pop()

	k.mat(STAHL, 0.66, 0.4)
	_scheibe(k, Vector3(0, 0, 0.33), Vector3.BACK, 0.277, 0.1, 24)
	k.mat(GRUEN, 0.45, 0.5)
	_scheibe(k, Vector3(0, 0, -0.727), Vector3.BACK, 0.17, 0.228, 20, 0.013)
	k.mat(OCKER, 0.72, 0.38)
	_scheibe(k, Vector3(0, 0, -0.621), Vector3.BACK, 0.195, 0.048, 20)
	k.mat(GUMMI, 0.12, 0.69)
	_scheibe(k, Vector3(0, 0, -0.846), Vector3.BACK, 0.151, 0.042, 20)
	k.mat(HELL, 0.36, 0.46)
	_scheibe(k, Vector3(0, 0, -0.877), Vector3.BACK, 0.117, 0.046, 20, 0.008)
	k.mat(METALL, 0.75, 0.35)
	for i: int in range(6):
		var v := Vector2.from_angle(TAU * i / 6.0) * 0.224
		k.bolt(Vector3(v.x, v.y, 0.276), Vector3.FORWARD, 0.018)


static func _ausleger(k: MeshKit) -> void:
	# Quadratischer Gittertraeger mit acht abwechselnd ausgesteiften Feldern.
	var ecken: Array[Vector3] = [
		Vector3(-0.174, -0.174, 0),
		Vector3(0.174, -0.174, 0),
		Vector3(0.174, 0.174, 0),
		Vector3(-0.174, 0.174, 0)
	]
	k.mat(STAHL, 0.73, 0.43)
	for e: Vector3 in ecken:
		_stab(k, e + Vector3(0, 0, -2.37), e + Vector3(0, 0, 2.84), 0.029, 8)

	for i: int in range(9):
		var z := 2.8 - i * 0.64
		k.mat(GRUEN if i % 4 == 0 else STAHL, 0.62, 0.48)
		for j: int in range(4):
			var a := ecken[j] + Vector3(0, 0, z)
			var b := ecken[(j + 1) % 4] + Vector3(0, 0, z)
			_stab(k, a, b, 0.023, 7)
			if i < 8:
				var p := a if (i + j) % 2 == 0 else b
				var q := b if (i + j) % 2 == 0 else a
				_stab(k, p, q + Vector3(0, 0, -0.64), 0.016, 6)
		if i % 4 == 0:
			for e: Vector3 in ecken:
				k.mat(ORANGE, 0.42, 0.51)
				k.box(Vector3(0.078, 0.078, 0.09), 0.009, e + Vector3(0, 0, z))

	# Rueckflansch und gedichteter Kabeldurchgang.
	k.mat(STAHL, 0.7, 0.45)
	k.box(Vector3(0.6, 0.6, 0.09), 0.018, Vector3(0, 0, 2.955))
	k.mat(HELL, 0.41, 0.54)
	_scheibe(k, Vector3(0, 0, 2.86), Vector3.BACK, 0.259, 0.118, 20, 0.012)
	k.mat(GUMMI, 0.08, 0.72)
	_scheibe(k, Vector3(0, 0, 2.794), Vector3.BACK, 0.103, 0.07, 16)
	k.mat(METALL, 0.78, 0.33)
	for x: float in [-0.235, 0.235]:
		for y: float in [-0.235, 0.235]:
			k.bolt(Vector3(x, y, 2.906), Vector3.FORWARD, 0.022)

	# Durchgehender Kabelbaum, an den Zwischenrahmen angeklammert.
	for s: float in [-1.0, 1.0]:
		k.mat(STROM if s > 0 else DATEN, 0.1, 0.65)
		k.tube(PackedVector3Array([
			Vector3(s * 0.034, 0, 2.8),
			Vector3(s * 0.058, -0.128, 2.63),
			Vector3(s * 0.058, -0.163, 2.16),
			Vector3(s * 0.058, -0.163, -2.3),
			Vector3(s * 0.043, -0.06, -2.45)
		]), 0.015, 7)
	for i: int in range(1, 8, 2):
		k.mat(DUNKEL, 0.62, 0.48)
		k.box(Vector3(0.183, 0.059, 0.048), 0.006, Vector3(0, -0.169, 2.8 - i * 0.64))

	# Seitlich ausgerichtete Messkoepfe.
	for s: float in [-1.0, 1.0]:
		var z := -1.68 if s > 0 else -1.04
		k.mat(ORANGE, 0.46, 0.5)
		k.box(Vector3(0.095, 0.204, 0.155), 0.012, Vector3(s * 0.174, 0.094, z))
		k.mat(HELL, 0.46, 0.51)
		_scheibe(k, Vector3(s * 0.225, 0.083, z), Vector3.RIGHT, 0.098, 0.104, 16, 0.009)
		k.mat(GUMMI, 0.12, 0.64)
		_scheibe(k, Vector3(s * 0.28, 0.083, z), Vector3.RIGHT, 0.074, 0.036, 16)
		k.mat(Color("395e68"), 0.36, 0.18)
		_scheibe(k, Vector3(s * 0.29, 0.083, z), Vector3.RIGHT, 0.056, 0.02, 16)

	# Magnetometer mit drei orthogonalen Schutzbuegeln.
	k.mat(STAHL, 0.69, 0.43)
	_scheibe(k, Vector3(0, 0, -2.365), Vector3.BACK, 0.264, 0.1, 20, 0.012)
	k.mat(ORANGE, 0.47, 0.47)
	_scheibe(k, Vector3(0, 0, -2.435), Vector3.BACK, 0.155, 0.068, 16)
	k.mat(GRUEN, 0.35, 0.54)
	_scheibe(k, Vector3(0, 0, -2.58), Vector3.BACK, 0.102, 0.254, 16, 0.012)
	k.mat(CREME, 0.24, 0.51)
	k.push(Vector3(0, 0, -2.762)).ellipsoid(Vector3(0.16, 0.16, 0.194), 16, 10).pop()
	k.mat(OCKER, 0.68, 0.43)
	for d: Vector3 in [Vector3.UP, Vector3.RIGHT, Vector3.BACK]:
		k.push_dir(Vector3(0, 0, -2.762), d).torus(0.184, 0.016, 20, 6).pop()
	k.mat(STAHL, 0.69, 0.44)
	_scheibe(k, Vector3(0, 0, -2.967), Vector3.BACK, 0.068, 0.066, 12, 0.007)


static func _triebwerk(k: MeshKit) -> void:
	# Durchgaengig hohle Glocke. Innen- und Aussenkontur bilden einen Ring.
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.mat(Color("687479"), 0.8, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.287, -0.5),
		Vector2(0.294, -0.413),
		Vector2(0.27, -0.322),
		Vector2(0.25, -0.226),
		Vector2(0.254, -0.14),
		Vector2(0.285, -0.035),
		Vector2(0.34, 0.083),
		Vector2(0.414, 0.225),
		Vector2(0.494, 0.391),
		Vector2(0.564, 0.57),
		Vector2(0.615, 0.74),
		Vector2(0.649, 0.917),
		Vector2(0.65, 0.974),
		Vector2(0.577, 0.974),
		Vector2(0.575, 0.925),
		Vector2(0.541, 0.756),
		Vector2(0.49, 0.591),
		Vector2(0.421, 0.417),
		Vector2(0.343, 0.254),
		Vector2(0.27, 0.113),
		Vector2(0.212, -0.012),
		Vector2(0.18, -0.128),
		Vector2(0.176, -0.231),
		Vector2(0.197, -0.338),
		Vector2(0.22, -0.422),
		Vector2(0.216, -0.5),
		Vector2(0.287, -0.5)
	]), 40, 35.0)

	# Verrusster Muendungsring mit nach innen gezogener Lippe.
	k.mat(Color("292e2e"), 0.42, 0.87)
	k.lathe(PackedVector2Array([
		Vector2(0.633, 0.861),
		Vector2(0.667, 0.876),
		Vector2(0.676, 0.93),
		Vector2(0.68, 0.979),
		Vector2(0.667, 1.0),
		Vector2(0.575, 1.0),
		Vector2(0.565, 0.982),
		Vector2(0.566, 0.929),
		Vector2(0.553, 0.866),
		Vector2(0.633, 0.861)
	]), 40, 28.0)
	k.mat(Color("42494a"), 0.62, 0.66)
	k.push(Vector3(0, 0.895, 0)).torus(0.661, 0.017, 40, 6).pop()

	# Geschlossene Brennkammer hinter dem Hals.
	k.mat(DUNKEL, 0.76, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.928),
		Vector2(0.297, -0.928),
		Vector2(0.337, -0.879),
		Vector2(0.337, -0.676),
		Vector2(0.304, -0.575),
		Vector2(0.281, -0.47),
		Vector2(0.216, -0.47),
		Vector2(0.239, -0.59),
		Vector2(0.265, -0.689),
		Vector2(0.265, -0.84),
		Vector2(0, -0.84)
	]), 28, 32.0)
	k.mat(STAHL, 0.77, 0.42)
	k.push(Vector3(0, -0.945, 0)).cyl(0.51, 0.11, 32, 0.013).pop()
	k.mat(GRUEN, 0.5, 0.51)
	k.push(Vector3(0, -0.836, 0)).cyl(0.372, 0.117, 24, 0.009).pop()

	for y: float in [-0.73, -0.615, -0.494, -0.385]:
		var r := 0.342
		if y > -0.65:
			r = 0.316
		if y > -0.52:
			r = 0.289
		k.mat(OCKER, 0.75, 0.4)
		k.push(Vector3(0, y, 0)).torus(r, 0.024, 24, 7).pop()

	k.mat(METALL, 0.8, 0.36)
	for i: int in range(12):
		var v := Vector2.from_angle(TAU * i / 12.0) * 0.433
		k.bolt(Vector3(v.x, -0.894, v.y), Vector3.UP, 0.023)

	# Laengsrippen und Befestigungsschellen der Kuehlmantelsegmente.
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.mat(Color("98794c"), 0.76, 0.42)
		k.tube(PackedVector3Array([
			Vector3(0.29, -0.42, 0),
			Vector3(0.263, -0.22, 0),
			Vector3(0.265, -0.14, 0),
			Vector3(0.299, -0.035, 0),
			Vector3(0.353, 0.083, 0),
			Vector3(0.427, 0.225, 0),
			Vector3(0.507, 0.391, 0),
			Vector3(0.577, 0.57, 0),
			Vector3(0.628, 0.74, 0),
			Vector3(0.654, 0.881, 0)
		]), 0.017, 6)
		if i % 3 == 0:
			k.mat(STAHL, 0.72, 0.45)
			k.box(Vector3(0.069, 0.083, 0.099), 0.01, Vector3(0.6655, 0.915, 0))
		k.pop()
	k.pop()

	# Treibstoffleitung vom Flansch zum seitlichen Einspritzventil.
	k.mat(TREIBSTOFF, 0.37, 0.48)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.398, 0.077, -0.922),
		Vector3(0.439, 0.077, -0.79),
		Vector3(0.456, 0.077, -0.58),
		Vector3(0.42, 0.077, -0.446),
		Vector3(0.269, 0.077, -0.411)
	]), 3), 0.041, 10)
	k.mat(ORANGE, 0.45, 0.48)
	k.box(Vector3(0.161, 0.151, 0.078), 0.012, Vector3(0.385, 0.077, -0.682))
	k.mat(METALL, 0.77, 0.39)
	_scheibe(k, Vector3(0.325, 0.077, -0.411), Vector3.RIGHT, 0.066, 0.085, 8)
	_scheibe(k, Vector3(0.418, 0.077, -0.853), Vector3.BACK, 0.058, 0.056, 8)

	k.mat(WASSER, 0.29, 0.53)
	k.tube(PackedVector3Array([
		Vector3(-0.363, -0.12, -0.915),
		Vector3(-0.399, -0.12, -0.791),
		Vector3(-0.399, -0.12, -0.552),
		Vector3(-0.348, -0.12, -0.473),
		Vector3(-0.236, -0.12, -0.435)
	]), 0.026, 8)
	k.mat(STAHL, 0.7, 0.44)
	k.box(Vector3(0.141, 0.09, 0.07), 0.008, Vector3(-0.353, -0.12, -0.644))


static func _lidar(k: MeshKit) -> void:
	# Feststehender Sockel mit Drehkranz und elastischer Dichtung.
	k.mat(STAHL, 0.7, 0.43)
	k.push(Vector3(0, -0.499, 0)).cyl(0.45, 0.102, 32, 0.012).pop()
	k.mat(GRUEN, 0.47, 0.51)
	k.push(Vector3(0, -0.402, 0)).cyl(0.352, 0.107, 24, 0.01, 0.298).pop()
	k.mat(GUMMI, 0.12, 0.7)
	k.push(Vector3(0, -0.331, 0)).cyl(0.304, 0.056, 24, 0.006).pop()
	k.mat(METALL, 0.81, 0.34)
	k.push(Vector3(0, -0.289, 0)).cyl(0.331, 0.059, 24, 0.006).pop()
	k.mat(ORANGE, 0.51, 0.46)
	k.push(Vector3(0, -0.247, 0)).cyl(0.347, 0.047, 24, 0.005).pop()
	k.mat(METALL, 0.78, 0.36)
	for i: int in range(8):
		var v := Vector2.from_angle(TAU * i / 8.0) * 0.397
		k.bolt(Vector3(v.x, -0.451, v.y), Vector3.UP, 0.019)

	# Gabel mit seitlichen Schwenklagern.
	k.mat(STAHL, 0.67, 0.46)
	k.box(Vector3(0.776, 0.111, 0.432), 0.027, Vector3(0, -0.187, 0.022))
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.69, 0.45)
		k.push(Vector3(s * 0.356, 0.012, 0.022), Vector3(0, 90, 0))
		k.extrude(PackedVector2Array([
			Vector2(-0.184, -0.213),
			Vector2(0.184, -0.213),
			Vector2(0.139, 0.18),
			Vector2(0.075, 0.249),
			Vector2(-0.075, 0.249),
			Vector2(-0.139, 0.18)
		]), 0.088, 0.012)
		k.pop()
		k.mat(GUMMI, 0.13, 0.69)
		_scheibe(k, Vector3(s * 0.325, 0.156, 0.022), Vector3.RIGHT, 0.125, 0.103, 20)
		k.mat(ORANGE, 0.49, 0.47)
		_scheibe(k, Vector3(s * 0.406, 0.156, 0.022), Vector3.RIGHT, 0.118, 0.049, 20, 0.008)
		k.mat(DUNKEL, 0.72, 0.43)
		_scheibe(k, Vector3(s * 0.43, 0.156, 0.022), Vector3.RIGHT, 0.077, 0.04, 12)

	# Abgerundetes Sensorgehaeuse und hintere Wartungsklappe.
	k.mat(HELL, 0.42, 0.5)
	k.push(Vector3(0, 0.198, 0.043))
	k.extrude(MeshKit.round_rect(0.626, 0.54, 0.098, 4), 0.572, 0.018)
	k.pop()
	k.mat(GRUEN, 0.48, 0.53)
	k.box(Vector3(0.482, 0.364, 0.075), 0.023, Vector3(0, 0.193, 0.346))
	k.mat(DUNKEL, 0.59, 0.51)
	for i: int in range(6):
		k.box(Vector3(0.31, 0.018, 0.034), 0.004, Vector3(0, 0.103 + i * 0.038, 0.389))

	k.mat(CREME, 0.38, 0.52)
	k.box(Vector3(0.51, 0.071, 0.486), 0.019, Vector3(0, 0.485, 0.019))
	k.mat(OCKER, 0.65, 0.43)
	_scheibe(k, Vector3(0, 0.521, 0.063), Vector3.UP, 0.083, 0.058, 16)

	# Getrennte Sende- und Empfangsoptik.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.149
		var r := 0.134 if s < 0 else 0.112
		k.mat(DUNKEL, 0.69, 0.41)
		_scheibe(k, Vector3(x, 0.207, -0.275), Vector3.BACK, r, 0.108, 24, 0.008)
		k.mat(OCKER, 0.75, 0.37)
		_scheibe(k, Vector3(x, 0.207, -0.332), Vector3.BACK, r * 0.96, 0.036, 24)
		k.mat(GUMMI, 0.12, 0.66)
		_ring(k, Vector3(x, 0.207, -0.378), Vector3.BACK, r, r - 0.032, 0.099, 24)
		k.mat(Color("163b48") if s < 0 else Color("235454"), 0.33, 0.12, 0.12)
		k.push(Vector3(x, 0.207, -0.355))
		k.ellipsoid(Vector3(r - 0.025, r - 0.025, 0.049), 20, 8)
		k.pop()
		k.mat(Color("8ed5cd"), 0.29, 0.14, 0.37)
		k.push(Vector3(x - 0.026, 0.238, -0.397))
		k.ellipsoid(Vector3(0.017, 0.011, 0.007), 10, 5)
		k.pop()

	k.mat(STAHL, 0.63, 0.44)
	k.box(Vector3(0.586, 0.039, 0.232), 0.008, Vector3(0, 0.389, -0.334))
	k.mat(DATEN, 0.13, 0.71)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.182, 0.087, 0.366),
		Vector3(-0.193, -0.016, 0.412),
		Vector3(-0.15, -0.177, 0.395),
		Vector3(-0.113, -0.228, 0.242),
		Vector3(-0.093, -0.235, 0.161)
	]), 3), 0.019, 8)
	k.mat(Color("a0e3a8"), 0.1, 0.27, 0.8)
	_scheibe(k, Vector3(0, 0.019, -0.252), Vector3.BACK, 0.023, 0.035, 12)


static func _solarfluegel(k: MeshKit) -> void:
	# Vier tragende Kassetten mit getrennten Zellfeldern.
	k.mat(STAHL, 0.76, 0.44)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(5.72, 0.13, 0.093), 0.012, Vector3(0.14, -0.009, s * 1.1535))
	for i: int in range(5):
		var x := -2.68 + i * 1.403
		k.box(Vector3(0.079, 0.152, 2.288), 0.009, Vector3(x, -0.008, 0))

	for f: int in range(4):
		var mitte := -1.9785 + f * 1.403
		k.mat(Color("344953"), 0.59, 0.5)
		k.box(Vector3(1.358, 0.054, 2.243), 0.009, Vector3(mitte, -0.016, 0))
		k.mat(HELL, 0.57, 0.46)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(1.32, 0.047, 0.035), 0.004, Vector3(mitte, 0.031, s * 1.086))

		# Unterseitige Diagonalversteifung.
		k.mat(STAHL, 0.72, 0.44)
		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(mitte - 0.65, -0.049, s * 1.08), Vector3(mitte + 0.65, -0.049, -s * 1.08), 0.023, 6)

		for i: int in range(4):
			for j: int in range(8):
				var x := mitte + (i - 1.5) * 0.324
				var z := (j - 3.5) * 0.264
				var farbe := Color("24466e")
				if (i + j + f) % 3 == 0:
					farbe = Color("294f7d")
				elif (i * 3 + j + f) % 5 == 0:
					farbe = Color("1e3c62")
				if f == 2 and i == 1 and j == 4:
					farbe = Color("3f5871")
				k.mat(farbe, 0.48, 0.23)
				k.box(Vector3(0.313, 0.038, 0.253), 0.0, Vector3(x, 0.028, z))
				k.mat(Color("809bb0"), 0.76, 0.32)
				k.box(Vector3(0.007, 0.009, 0.248), 0.0, Vector3(x + 0.04, 0.048, z))

		k.mat(OCKER, 0.78, 0.37)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.016, 0.016, 2.11), 0.0, Vector3(mitte + s * 0.645, 0.045, 0))

	# Verzweigter Sprung in einer Zelle.
	k.push(Vector3(-1.9785 + 2.0 * 1.403 - 0.162, 0.05, 0.132))
	k.mat(Color("101d2a"), 0.16, 0.8)
	k.tube(PackedVector3Array([
		Vector3(-0.148, 0, -0.119),
		Vector3(-0.074, 0, -0.076),
		Vector3(-0.088, 0, -0.031),
		Vector3(-0.013, 0, 0.012),
		Vector3(0.006, 0, 0.007),
		Vector3(0.073, 0, 0.084),
		Vector3(0.149, 0, 0.112)
	]), 0.006, 6)
	k.tube(PackedVector3Array([
		Vector3(-0.013, 0, 0.012),
		Vector3(-0.046, 0, 0.062),
		Vector3(-0.036, 0, 0.097),
		Vector3(-0.069, 0, 0.123)
	]), 0.004, 5)
	k.tube(PackedVector3Array([
		Vector3(0.006, 0, 0.007),
		Vector3(0.075, 0, -0.008),
		Vector3(0.093, 0, -0.058),
		Vector3(0.146, 0, -0.076)
	]), 0.004, 5)
	k.pop()

	# Gelenkwelle und Anschluss an der Fluegelwurzel.
	k.mat(DUNKEL, 0.75, 0.4)
	_scheibe(k, Vector3(-2.828, 0, 0), Vector3.BACK, 0.079, 2.276, 12, 0.006)
	for z: float in [-0.95, 0.0, 0.95]:
		k.mat(ORANGE, 0.5, 0.47)
		k.box(Vector3(0.324, 0.2, 0.173), 0.014, Vector3(-2.838, 0, z))
		k.mat(STAHL, 0.72, 0.43)
		_scheibe(k, Vector3(-2.825, 0, z + 0.111), Vector3.BACK, 0.09, 0.06, 12)
	k.mat(STROM, 0.17, 0.59)
	k.tube(PackedVector3Array([
		Vector3(-2.947, -0.047, -0.054),
		Vector3(-2.686, -0.064, -0.158),
		Vector3(-2.409, -0.068, -0.158),
		Vector3(2.874, -0.068, -0.158)
	]), 0.016, 7)
	k.mat(DATEN, 0.16, 0.65)
	_stab(k, Vector3(-2.876, -0.063, 0.158), Vector3(2.91, -0.063, 0.158), 0.015, 7)
	for i: int in range(5):
		var x := -2.68 + i * 1.403
		k.mat(ORANGE, 0.46, 0.48)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.117, 0.048, 0.131), 0.007, Vector3(x, 0.068, s * 1.112))
		k.mat(GRUEN, 0.47, 0.52)
		k.box(Vector3(0.117, 0.047, 0.407), 0.007, Vector3(x, -0.073, 0))


static func _roehre(k: MeshKit, x: float, variante: int) -> void:
	k.push(Vector3(x, 0.421, 0.071))
	k.mat(CREME, 0.32, 0.53)
	k.push(Vector3(0, 0, 0.043))
	k.extrude(MeshKit.round_rect(0.528, 0.418, 0.054, 3), 0.383, 0.014)
	k.pop()
	k.mat(GRUEN, 0.42, 0.56)
	k.push(Vector3(0, 0.019, -0.154))
	k.frame(MeshKit.round_rect(0.476, 0.337, 0.049, 3), MeshKit.round_rect(0.414, 0.275, 0.042, 3), 0.063)
	k.pop()
	k.mat(GUMMI, 0.08, 0.69)
	k.push(Vector3(0, 0.019, -0.168))
	k.frame(MeshKit.round_rect(0.421, 0.284, 0.041, 3), MeshKit.round_rect(0.385, 0.248, 0.036, 3), 0.043)
	k.pop()
	k.mat(GLAS, 0.17, 0.18, 0.26)
	k.push(Vector3(0, 0.019, -0.164))
	k.extrude(MeshKit.round_rect(0.401, 0.264, 0.041, 4), 0.044, 0.011)
	k.pop()

	# Eingelassene Messgitter und Phosphorspur.
	k.mat(Color("38765b"), 0.11, 0.29, 0.28)
	for i: int in range(-2, 3):
		k.box(Vector3(0.355, 0.0025, 0.005), 0.0, Vector3(0, 0.019 + i * 0.041, -0.186))
	for i: int in range(-3, 4):
		k.box(Vector3(0.0025, 0.218, 0.005), 0.0, Vector3(i * 0.049, 0.019, -0.1865))
	k.mat(PHOSPHOR, 0.06, 0.22, 0.92)
	if variante == 0:
		var spur := PackedVector3Array()
		for i: int in range(25):
			var t := float(i) / 24.0
			var y := 0.018 * sin(t * 18.0) + 0.012 * cos(t * 36.0)
			y += 0.078 * exp(-pow((t - 0.58) * 15.0, 2.0))
			spur.push_back(Vector3(-0.173 + 0.346 * t, 0.012 + y, -0.188))
		k.tube(spur, 0.0035, 5)
	else:
		for r: float in [0.045, 0.093]:
			k.push_dir(Vector3(0, 0.019, -0.188), Vector3.BACK)
			k.torus(r, 0.0027, 20, 4)
			k.pop()
		_stab(k, Vector3(0, 0.019, -0.188), Vector3(0.079, 0.078, -0.188), 0.0035, 5)
		for v: Vector2 in [Vector2(-0.046, 0.042), Vector2(0.067, -0.021), Vector2(0.027, 0.068)]:
			_scheibe(k, Vector3(v.x, v.y + 0.019, -0.189), Vector3.BACK, 0.006, 0.008, 6, 0.0)

	k.mat(DUNKEL, 0.58, 0.49)
	for i: int in range(3):
		_scheibe(k, Vector3(0.105 + i * 0.048, -0.172, -0.157), Vector3.BACK, 0.017, 0.035, 10)
	k.mat(Color("a1dc85"), 0.12, 0.27, 0.77)
	_scheibe(k, Vector3(-0.198, -0.173, -0.152), Vector3.BACK, 0.009, 0.022, 8)
	k.mat(STAHL, 0.62, 0.48)
	for i: int in range(5):
		k.box(Vector3(0.305, 0.016, 0.032), 0.003, Vector3(0, -0.094 + i * 0.047, 0.239))
	k.pop()


static func _messtisch(k: MeshKit) -> void:
	# Durchgehende Rueckschiene, Seitenwangen und freie Beinflaeche.
	k.mat(STAHL, 0.65, 0.49)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.082, 0.737, 0.603), 0.014, Vector3(s * 0.635, -0.2815, 0.022))
		k.mat(GUMMI, 0.1, 0.73)
		k.box(Vector3(0.119, 0.052, 0.662), 0.009, Vector3(s * 0.635, -0.624, 0))
		k.mat(HELL, 0.38, 0.54)
		k.box(Vector3(0.044, 0.55, 0.475), 0.01, Vector3(s * 0.658, -0.272, 0.03))
		k.mat(STAHL, 0.65, 0.49)
	k.box(Vector3(1.29, 0.29, 0.068), 0.009, Vector3(0, -0.1, 0.316))
	k.mat(GRUEN, 0.43, 0.51)
	k.box(Vector3(1.4, 0.084, 0.7), 0.014, Vector3(0, 0.079, 0))
	k.mat(CREME, 0.23, 0.56)
	k.box(Vector3(1.37, 0.037, 0.668), 0.009, Vector3(0, 0.132, -0.004))
	k.mat(GUMMI, 0.09, 0.76)
	k.box(Vector3(1.341, 0.038, 0.037), 0.007, Vector3(0, 0.093, -0.33))

	# Geraetetraeger und zwei getrennte Bildroehren.
	k.mat(STAHL, 0.67, 0.46)
	k.box(Vector3(1.181, 0.085, 0.355), 0.012, Vector3(0, 0.185, 0.135))
	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.42, 0.53)
		k.box(Vector3(0.093, 0.499, 0.074), 0.009, Vector3(s * 0.567, 0.369, 0.313))
	_roehre(k, -0.285, 0)
	_roehre(k, 0.285, 1)
	k.mat(STAHL, 0.61, 0.46)
	k.box(Vector3(1.205, 0.041, 0.416), 0.008, Vector3(0, 0.6295, 0.131))

	# Streifenschreiber mit Papierrolle, Achse, Schreibbruecke und Feder.
	k.push(Vector3(-0.334, 0.151, -0.222))
	k.mat(HELL, 0.38, 0.51)
	k.box(Vector3(0.552, 0.052, 0.227), 0.009, Vector3(0, 0.022, 0))
	k.mat(DUNKEL, 0.62, 0.46)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.045, 0.139, 0.116), 0.01, Vector3(s * 0.231, 0.085, 0.044))
	_scheibe(k, Vector3(0, 0.119, 0.047), Vector3.RIGHT, 0.026, 0.533, 12)
	k.mat(PAPIER, 0.02, 0.82)
	_scheibe(k, Vector3(0, 0.119, 0.047), Vector3.RIGHT, 0.067, 0.397, 20, 0.004)
	k.box(Vector3(0.391, 0.032, 0.166), 0.003, Vector3(0, 0.059, -0.029))
	k.mat(STAHL, 0.72, 0.42)
	_stab(k, Vector3(-0.234, 0.106, -0.052), Vector3(0.234, 0.106, -0.052), 0.014, 8)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.034, 0.085, 0.042), 0.005, Vector3(s * 0.23, 0.076, -0.052))
	k.mat(OCKER, 0.67, 0.42)
	k.box(Vector3(0.056, 0.05, 0.044), 0.006, Vector3(0.057, 0.104, -0.052))
	k.mat(DUNKEL, 0.45, 0.49)
	_stab(k, Vector3(0.057, 0.105, -0.062), Vector3(0.023, 0.075, -0.089), 0.006, 6)
	k.mat(Color("566e73"), 0.03, 0.75)
	var kurve := PackedVector3Array()
	for i: int in range(20):
		kurve.push_back(Vector3(-0.174 + i * 0.018, 0.075, -0.083 + 0.015 * sin(i * 1.3)))
	k.tube(kurve, 0.0025, 5)
	k.pop()

	# Bedienfeld mit Tastenreihen und zwei grossen Drehreglern.
	k.mat(DUNKEL, 0.61, 0.49)
	k.box(Vector3(0.577, 0.044, 0.207), 0.012, Vector3(0.333, 0.169, -0.219))
	for j: int in range(3):
		for i: int in range(7):
			k.mat(CREME if j < 2 else HELL, 0.18, 0.58)
			if i == 6 and j == 2:
				k.mat(OCKER, 0.4, 0.51)
			k.box(Vector3(0.04, 0.022, 0.038), 0.004, Vector3(0.101 + i * 0.05, 0.199, -0.276 + j * 0.053))
	for x: float in [0.486, 0.567]:
		k.mat(GUMMI, 0.14, 0.62)
		_scheibe(k, Vector3(x, 0.208, -0.221), Vector3.UP, 0.033, 0.05, 12)
		k.mat(CREME, 0.23, 0.51)
		k.box(Vector3(0.008, 0.007, 0.024), 0.001, Vector3(x, 0.232, -0.232))

	# Untertischverteiler mit farbcodiertem Kabelbaum.
	k.mat(GRUEN, 0.45, 0.55)
	k.box(Vector3(0.327, 0.19, 0.201), 0.014, Vector3(0.409, -0.084, 0.199))
	for i: int in range(3):
		k.mat(DATEN if i != 1 else STROM, 0.12, 0.67)
		var x := 0.308 + i * 0.088
		k.tube(PackedVector3Array([
			Vector3(x, -0.092, 0.116),
			Vector3(x, -0.092, 0.061),
			Vector3(x, -0.182, 0.03),
			Vector3(x - 0.097, -0.243, 0.086),
			Vector3(x - 0.097, -0.223, 0.291)
		]), 0.013, 7)


static func _vorhang(k: MeshKit, y: float, seite: float, anzahl: int) -> void:
	# Geschlossene, gefaltete Stoffbahn mit durchgehender Materialstaerke.
	var kontur := PackedVector2Array()
	var breite := float(anzahl) * 0.046
	for i: int in range(anzahl + 1):
		var z := 0.021 if i % 2 == 0 else -0.021
		kontur.push_back(Vector2(i * 0.046 - breite * 0.5, z))
	for i: int in range(anzahl, -1, -1):
		var z := 0.021 if i % 2 == 0 else -0.021
		kontur.push_back(Vector2(i * 0.046 - breite * 0.5, z + 0.04))
	var x := seite * (0.887 - breite * 0.5)
	k.mat(Color("657b68") if seite < 0 else Color("778975"), 0.02, 0.92)
	k.push(Vector3(x, y, -0.379), Vector3(90, 0, 0))
	k.extrude(kontur, 0.716, 0.003, 24.0)
	k.pop()
	k.mat(OCKER, 0.42, 0.55)
	for i: int in range(0, anzahl + 1, 2):
		var px := x - breite * 0.5 + i * 0.046
		k.push_dir(Vector3(px, y + 0.371, -0.382), Vector3.RIGHT)
		k.torus(0.03, 0.008, 10, 5)
		k.pop()
	k.mat(Color("4c6355"), 0.04, 0.86)
	k.box(Vector3(breite + 0.015, 0.053, 0.084), 0.008, Vector3(x, y - 0.081, -0.363))


static func _schlafnische(k: MeshKit) -> void:
	# Gemeinsame Wand, Wangen und drei tragende Querboeden.
	k.mat(HELL, 0.34, 0.58)
	k.box(Vector3(1.925, 1.965, 0.065), 0.013, Vector3(0, 0, 0.4175))
	for s: float in [-1.0, 1.0]:
		k.mat(CREME, 0.28, 0.59)
		k.box(Vector3(0.087, 2.0, 0.864), 0.014, Vector3(s * 0.9565, 0, 0.018))
		k.mat(STAHL, 0.68, 0.48)
		k.box(Vector3(0.076, 1.975, 0.086), 0.009, Vector3(s * 0.953, 0, -0.407))

	for y: float in [-0.957, 0.0, 0.957]:
		k.mat(STAHL, 0.66, 0.46)
		k.box(Vector3(1.91, 0.086, 0.85), 0.012, Vector3(0, y, 0.005))
		k.mat(GRUEN, 0.45, 0.54)
		k.box(Vector3(1.845, 0.064, 0.065), 0.009, Vector3(0, y, -0.411))

	for i: int in range(2):
		var boden := -0.916 + i * 0.957
		var mitte := boden + 0.439
		k.mat(Color("b9b69b"), 0.01, 0.87)
		k.box(Vector3(1.804, 0.137, 0.702), 0.046, Vector3(0, boden + 0.063, 0.018))
		k.mat(Color("d4cdae"), 0.02, 0.81)
		k.box(Vector3(1.791, 0.049, 0.692), 0.021, Vector3(0, boden + 0.13, 0.018))

		# Kissen und abgestepptes Deckbett.
		var kopfseite := -1.0 if i == 0 else 1.0
		k.mat(Color("e6dfc7"), 0.01, 0.88)
		k.push(Vector3(kopfseite * 0.659, boden + 0.192, 0.029), Vector3(0, 0, kopfseite * 7.0))
		k.box(Vector3(0.413, 0.117, 0.563), 0.052)
		k.pop()
		var decke := Color("788f83") if i == 0 else Color("8c7956")
		k.mat(decke, 0.02, 0.91)
		k.box(Vector3(1.193, 0.085, 0.666), 0.035, Vector3(-kopfseite * 0.247, boden + 0.178, 0.018))
		for j: int in range(5):
			var px := -kopfseite * 0.247 + (j - 2) * 0.226
			k.mat(decke.lightened(0.045), 0.01, 0.92)
			k.box(Vector3(0.211, 0.044, 0.637), 0.019, Vector3(px, boden + 0.212, 0.018))
		k.mat(Color("c3bda1"), 0.01, 0.87)
		k.box(Vector3(0.139, 0.069, 0.676), 0.024, Vector3(kopfseite * 0.321, boden + 0.217, 0.019))

		# Leselampe mit Gelenkarm, Schirm und diffuser Leuchtflaeche.
		var lx := kopfseite * 0.696
		k.mat(STAHL, 0.62, 0.47)
		k.box(Vector3(0.184, 0.179, 0.061), 0.012, Vector3(lx, boden + 0.598, 0.367))
		k.mat(OCKER, 0.68, 0.42)
		_scheibe(k, Vector3(lx, boden + 0.603, 0.327), Vector3.BACK, 0.046, 0.055, 12)
		k.mat(DUNKEL, 0.68, 0.5)
		_stab(k, Vector3(lx, boden + 0.604, 0.321), Vector3(lx - kopfseite * 0.062, boden + 0.662, 0.142), 0.019, 8)
		k.push(Vector3(lx - kopfseite * 0.062, boden + 0.623, 0.141), Vector3(15, 0, -kopfseite * 14.0))
		k.mat(GRUEN, 0.46, 0.5)
		k.cyl(0.091, 0.095, 16, 0.006, 0.047)
		k.mat(Color("fff0b7"), 0.02, 0.33, 0.84)
		k.push(Vector3(0, -0.048, 0)).cyl(0.073, 0.031, 16, 0.005).pop()
		k.pop()

		# Ablagefach am Fussende.
		k.mat(GRUEN, 0.4, 0.55)
		k.box(Vector3(0.327, 0.043, 0.19), 0.006, Vector3(-kopfseite * 0.728, boden + 0.443, 0.298))
		k.box(Vector3(0.327, 0.081, 0.036), 0.005, Vector3(-kopfseite * 0.728, boden + 0.47, 0.213))
		k.mat(OCKER, 0.3, 0.61)
		k.box(Vector3(0.145, 0.087, 0.092), 0.008, Vector3(-kopfseite * 0.728, boden + 0.5, 0.308))

		# Vorhangstange und verschieden weit zugezogene Vorhaenge.
		k.mat(METALL, 0.76, 0.38)
		_stab(k, Vector3(-0.947, mitte + 0.371, -0.382), Vector3(0.947, mitte + 0.371, -0.382), 0.019, 10)
		_vorhang(k, mitte, kopfseite, 8 if i == 0 else 14)
		_vorhang(k, mitte, -kopfseite, 4)

		# Haltebuegel an der offenen Bettkante.
		k.mat(ORANGE, 0.48, 0.49)
		var gx := -kopfseite * 0.187
		k.tube(PackedVector3Array([
			Vector3(gx - 0.235, boden - 0.023, -0.343),
			Vector3(gx - 0.235, boden + 0.225, -0.343),
			Vector3(gx - 0.204, boden + 0.258, -0.343),
			Vector3(gx + 0.204, boden + 0.258, -0.343),
			Vector3(gx + 0.235, boden + 0.225, -0.343),
			Vector3(gx + 0.235, boden - 0.023, -0.343)
		]), 0.019, 8)


static func _kartenblatt(k: MeshKit, p: Vector3, winkel: float, farbe: Color) -> void:
	k.push(p, Vector3(0, winkel, 0))
	k.mat(farbe, 0.01, 0.85)
	k.box(Vector3(0.311, 0.031, 0.189), 0.003)
	k.mat(Color("759694"), 0.03, 0.76)
	for i: int in range(-2, 3):
		k.box(Vector3(0.279, 0.004, 0.0025), 0.0, Vector3(0, 0.015, i * 0.032))
	for i: int in range(-3, 4):
		k.box(Vector3(0.0025, 0.004, 0.156), 0.0, Vector3(i * 0.039, 0.0155, 0))
	k.mat(Color("876c42"), 0.04, 0.73)
	k.tube(PackedVector3Array([
		Vector3(-0.137, 0.017, 0.045),
		Vector3(-0.09, 0.017, 0.029),
		Vector3(-0.069, 0.017, 0.042),
		Vector3(-0.038, 0.017, 0.016),
		Vector3(-0.021, 0.017, -0.023),
		Vector3(0.041, 0.017, -0.048),
		Vector3(0.074, 0.017, -0.027),
		Vector3(0.127, 0.017, -0.061)
	]), 0.003, 5)
	k.mat(Color("a94c37"), 0.03, 0.72)
	for v: Vector2 in [Vector2(-0.09, 0.029), Vector2(-0.021, -0.023), Vector2(0.074, -0.027)]:
		_scheibe(k, Vector3(v.x, 0.017, v.y), Vector3.UP, 0.007, 0.006, 6, 0.0)
	k.pop()


static func _kartenschrank(k: MeshKit) -> void:
	# Offener Korpus mit echten Auszuegen.
	k.mat(STAHL, 0.65, 0.48)
	k.box(Vector3(0.9, 0.083, 0.388), 0.012, Vector3(0, -0.7585, 0.106))
	k.box(Vector3(0.9, 0.069, 0.388), 0.012, Vector3(0, 0.7655, 0.106))
	k.mat(HELL, 0.4, 0.56)
	k.box(Vector3(0.849, 1.494, 0.046), 0.008, Vector3(0, 0.008, 0.277))
	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.46, 0.54)
		k.box(Vector3(0.057, 1.489, 0.373), 0.009, Vector3(s * 0.4215, 0.007, 0.1035))
		k.mat(STAHL, 0.65, 0.45)
		k.box(Vector3(0.048, 1.469, 0.048), 0.006, Vector3(s * 0.418, 0.007, -0.073))
		k.mat(GUMMI, 0.12, 0.73)
		k.box(Vector3(0.084, 0.041, 0.306), 0.006, Vector3(s * 0.376, -0.7795, 0.111))

	for i: int in range(10):
		var y := -0.645 + i * 0.144
		var offen := i == 6
		var vorn := -0.232 if offen else -0.079
		var farbe := HELL if i % 3 != 1 else CREME
		if offen:
			farbe = Color("a8bbae")

		# Fuehrungen und flacher Schubkasten mit getrennten Seitenwaenden.
		k.mat(DUNKEL, 0.71, 0.46)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.042, 0.036, 0.329), 0.004, Vector3(s * 0.38, y - 0.044, 0.092))
		k.mat(STAHL, 0.67, 0.5)
		k.box(Vector3(0.738, 0.032, 0.313), 0.004, Vector3(0, y - 0.042, vorn + 0.163))
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.032, 0.092, 0.301), 0.004, Vector3(s * 0.355, y - 0.008, vorn + 0.163))
		k.box(Vector3(0.721, 0.096, 0.033), 0.004, Vector3(0, y - 0.007, vorn + 0.306))

		k.mat(farbe, 0.35, 0.55)
		k.box(Vector3(0.779, 0.132, 0.043), 0.009, Vector3(0, y, vorn))
		k.mat(GRUEN, 0.44, 0.51)
		k.box(Vector3(0.21, 0.077, 0.032), 0.005, Vector3(-0.231, y, vorn - 0.029))
		k.mat(PAPIER, 0.02, 0.83)
		k.box(Vector3(0.174, 0.047, 0.012), 0.002, Vector3(-0.231, y, vorn - 0.045))
		k.mat(DATEN, 0.15, 0.65)
		for j: int in range(3):
			var w := 0.092 + float((i + j * 3) % 5) * 0.012
			k.box(Vector3(w, 0.0035, 0.004), 0.0, Vector3(-0.304 + w * 0.5, y + (j - 1) * 0.011, vorn - 0.051))

		k.mat(DUNKEL, 0.65, 0.46)
		_griff(k, Vector3(0.08, y, vorn - 0.019), 0.198, 0.034, 0.013)
		k.mat(METALL, 0.8, 0.35)
		for x: float in [-0.019, 0.179]:
			_scheibe(k, Vector3(x, y, vorn - 0.024), Vector3.BACK, 0.022, 0.019, 10)
		k.mat(ORANGE if offen else OCKER, 0.46, 0.49)
		k.box(Vector3(0.047, 0.062, 0.035), 0.006, Vector3(0.321, y, vorn - 0.031))

		if offen:
			_kartenblatt(k, Vector3(-0.163, y - 0.011, -0.095), -4.0, PAPIER)
			_kartenblatt(k, Vector3(0.158, y - 0.011, -0.093), 3.0, Color("d5d9bb"))
			_kartenblatt(k, Vector3(-0.044, y + 0.018, -0.104), 6.0, Color("e7d6a5"))

	# Oberes Schloss mit versenktem Schliesszylinder.
	k.mat(DUNKEL, 0.72, 0.45)
	_scheibe(k, Vector3(0.316, 0.745, -0.089), Vector3.BACK, 0.031, 0.036, 12)
	k.mat(OCKER, 0.78, 0.36)
	_scheibe(k, Vector3(0.316, 0.745, -0.109), Vector3.BACK, 0.021, 0.017, 12)
	k.mat(GUMMI, 0.08, 0.72)
	k.box(Vector3(0.006, 0.023, 0.007), 0.001, Vector3(0.316, 0.745, -0.118))

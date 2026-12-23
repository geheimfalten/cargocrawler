extends RefCounted

const STAHL := Color("626d70")
const EISEN := Color("394548")
const DUNKEL := Color("222c30")
const ZINK := Color("92938a")
const PETROL := Color("386966")
const OCKER := Color("c79539")
const ORANGE := Color("dc692f")
const ROST := Color("91492a")
const OXID := Color("603929")
const KUPFER := Color("ad7447")
const CREME := Color("e2d3ac")
const STOFF := Color("477773")
const WEINROT := Color("91483e")
const LICHT := Color("ffce79")


static func ids() -> PackedStringArray:
	return [
		"kabine", "hakenleiste", "ofen", "gemeinschaftstisch",
		"hocker", "rundfenster", "felsstuetze", "grubenlampe",
		"kistenregal", "teppich", "rosttuer", "rosttuer_scharnier"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"kabine": _kabine(k)
		"hakenleiste": _hakenleiste(k)
		"ofen": _ofen(k)
		"gemeinschaftstisch": _gemeinschaftstisch(k)
		"hocker": _hocker(k)
		"rundfenster": _rundfenster(k)
		"felsstuetze": _felsstuetze(k)
		"grubenlampe": _grubenlampe(k)
		"kistenregal": _kistenregal(k)
		"teppich": _teppich(k)
		"rosttuer": _rosttuer(k)
		"rosttuer_scharnier": _rosttuer_scharnier(k)
	return k.recenter()


static func _blech(k: MeshKit, farbe: Color, pos: Vector3, groesse: Vector3, fase: float = 0.006) -> void:
	k.mat(farbe, 0.48, 0.64).box(groesse, fase, pos)


static func _schrift(k: MeshKit, pos: Vector3, wort: String, hoehe: float, farbe: Color) -> void:
	k.mat(farbe, 0.04, 0.78)
	k.push(pos, Vector3(0, 180, 0)).label(wort, hoehe).pop()


static func _stab(k: MeshKit, a: Vector3, b: Vector3, radius: float, seiten: int = 8) -> void:
	k.tube(PackedVector3Array([a, b]), radius, seiten)


static func _scheibe(k: MeshKit, pos: Vector3, radius: float, dicke: float, seiten: int = 16) -> void:
	k.push_dir(pos, Vector3.FORWARD).cyl(radius, dicke, seiten, minf(0.003, dicke * 0.2)).pop()


static func _griff(k: MeshKit, pos: Vector3, breite: float, tiefe: float, radius: float) -> void:
	var w := breite * 0.5
	var p := PackedVector3Array([
		Vector3(-w, 0, 0),
		Vector3(-w, 0, -tiefe * 0.66),
		Vector3(-w + tiefe * 0.32, 0, -tiefe),
		Vector3(w - tiefe * 0.32, 0, -tiefe),
		Vector3(w, 0, -tiefe * 0.66),
		Vector3(w, 0, 0)
	])
	k.push(pos).tube(MeshKit.smooth_points(p, 2), radius, 8).pop()


static func _kabine(k: MeshKit) -> void:
	# Geschweisste Schlafzelle mit einer offenen Vorderseite.
	_blech(k, EISEN, Vector3(0, 1.1, 0.515), Vector3(2.2, 2.2, 0.07), 0.018)
	_blech(k, Color("506461"), Vector3(0, 1.24, 0.47), Vector3(2.02, 1.7, 0.035), 0.012)
	for s: float in [-1.0, 1.0]:
		_blech(k, STAHL, Vector3(s * 1.045, 1.1, 0.005), Vector3(0.11, 2.19, 1.07), 0.018)
		_blech(k, PETROL, Vector3(s * 1.038, 1.1, -0.502), Vector3(0.116, 2.13, 0.09), 0.012)
		_blech(k, EISEN, Vector3(s * 0.95, 1.24, 0.428), Vector3(0.045, 1.65, 0.055))
		for y: float in [0.12, 1.07, 2.08]:
			k.mat(ZINK, 0.76, 0.48).bolt(Vector3(s * 1.038, y, -0.547), Vector3.FORWARD, 0.016)
	_blech(k, STAHL, Vector3(0, 2.145, 0), Vector3(2.17, 0.11, 1.07), 0.02)
	_blech(k, EISEN, Vector3(0, 0.165, 0.005), Vector3(2.16, 0.33, 1.06), 0.022)
	_blech(k, PETROL, Vector3(0, 0.186, -0.511), Vector3(1.97, 0.248, 0.045), 0.014)
	for x: float in [-0.49, 0.49]:
		_blech(k, DUNKEL, Vector3(x, 0.185, -0.534), Vector3(0.884, 0.188, 0.013), 0.005)
		_blech(k, STAHL, Vector3(x, 0.185, -0.542), Vector3(0.855, 0.163, 0.012), 0.004)
		_blech(k, DUNKEL, Vector3(x, 0.222, -0.55), Vector3(0.18, 0.033, 0.009), 0.004)
	# Die Matratze sitzt hinter der vorstehenden Bettkante.
	k.mat(Color("b7a481"), 0.0, 0.96).box(Vector3(1.96, 0.177, 0.88), 0.065, Vector3(0, 0.411, -0.008))
	k.mat(Color("d2c19b"), 0.0, 0.94).box(Vector3(1.949, 0.038, 0.879), 0.016, Vector3(0, 0.463, -0.01))
	k.mat(WEINROT, 0.0, 0.97).box(Vector3(1.29, 0.105, 0.866), 0.045, Vector3(0.333, 0.527, -0.016))
	k.mat(Color("ac6150"), 0.0, 0.94).box(Vector3(0.22, 0.128, 0.874), 0.045, Vector3(-0.233, 0.541, -0.016))
	for x: float in [-0.283, -0.186]:
		k.mat(CREME, 0.0, 0.94).box(Vector3(0.014, 0.009, 0.793), 0.003, Vector3(x, 0.605, -0.016))
	k.mat(Color("d9c7a6"), 0.0, 0.98)
	k.push(Vector3(-0.699, 0.566, 0.018), Vector3(0, -5, -8))
	k.ellipsoid(Vector3(0.292, 0.113, 0.392), 20, 10)
	k.pop()
	# Regal mit zwei abgegriffenen Handbuechern und einer Blechdose.
	_blech(k, KUPFER, Vector3(-0.54, 1.336, 0.276), Vector3(0.858, 0.042, 0.36), 0.009)
	_blech(k, EISEN, Vector3(-0.54, 1.354, 0.1), Vector3(0.864, 0.058, 0.022))
	for x: float in [-0.862, -0.222]:
		k.mat(STAHL, 0.6, 0.58)
		_stab(k, Vector3(x, 1.12, 0.449), Vector3(x, 1.318, 0.142), 0.014)
	for i: int in 2:
		var bx := -0.783 + i * 0.087
		var bh := 0.25 - i * 0.035
		_blech(k, WEINROT if i == 0 else PETROL, Vector3(bx, 1.357 + bh * 0.5, 0.267), Vector3(0.08, bh, 0.216), 0.006)
		_blech(k, CREME, Vector3(bx, 1.416, 0.156), Vector3(0.066, 0.024, 0.009), 0.002)
	k.mat(Color("83918b"), 0.59, 0.53).push(Vector3(-0.384, 1.445, 0.252)).cyl(0.079, 0.175, 16, 0.006).pop()
	k.mat(OCKER, 0.26, 0.72).push(Vector3(-0.384, 1.477, 0.252)).cyl(0.081, 0.033, 16, 0.002).pop()
	# Gelenkarm und nach unten gerichteter Schirm.
	k.mat(DUNKEL, 0.62, 0.5)
	_scheibe(k, Vector3(-0.766, 1.827, 0.424), 0.076, 0.064)
	k.tube(PackedVector3Array([
		Vector3(-0.766, 1.827, 0.415), Vector3(-0.74, 1.88, 0.177),
		Vector3(-0.556, 1.83, -0.016), Vector3(-0.556, 1.788, -0.018)
	]), 0.018, 10)
	k.mat(OCKER, 0.43, 0.54).push(Vector3(-0.556, 1.73, -0.018))
	k.lathe(PackedVector2Array([
		Vector2(0.112, -0.057), Vector2(0.119, -0.05),
		Vector2(0.064, 0.045), Vector2(0.044, 0.064),
		Vector2(0, 0.064)
	]), 20)
	k.pop()
	k.mat(LICHT, 0.0, 0.32, 0.92).push(Vector3(-0.556, 1.673, -0.018)).cyl(0.109, 0.016, 20, 0.005).pop()
	# Schiene und zusammengezogener Stoff.
	k.mat(ZINK, 0.72, 0.42)
	_stab(k, Vector3(-1.01, 2.022, -0.466), Vector3(1.01, 2.022, -0.466), 0.018, 12)
	for i: int in 8:
		var x := 0.009 + i * 0.134
		k.mat(KUPFER, 0.68, 0.45).push_dir(Vector3(x, 2.014, -0.466), Vector3.RIGHT).torus(0.032, 0.005, 12, 5).pop()
	_vorhang(k)
	_blech(k, DUNKEL, Vector3(-0.555, 2.134, -0.534), Vector3(0.635, 0.107, 0.028), 0.009)
	_blech(k, KUPFER, Vector3(-0.555, 2.134, -0.548), Vector3(0.598, 0.088, 0.014), 0.005)
	_schrift(k, Vector3(-0.555, 2.134, -0.56), "MARA - 07", 0.058, DUNKEL)


static func _vorhang_punkt(u: float, v: float) -> Vector3:
	var welle := TAU * (7.0 * u + 0.075 * sin(v * 4.1 + u * 3.2))
	var x := -0.045 + 1.018 * u + 0.083 * sin(v * PI) * (1.0 - u)
	var y := 1.994 - v * (1.59 + 0.026 * sin(13.0 * u) + 0.012 * cos(welle))
	var z := -0.469 + (0.036 + 0.023 * v) * cos(welle) + 0.01 * sin(5.0 * v + u)
	return Vector3(x, y, z)


static func _vorhang(k: MeshKit) -> void:
	var reihen := PackedFloat32Array([0.0, 0.028, 0.24, 0.49, 0.72, 0.886, 0.906, 0.966, 1.0])
	for j: int in reihen.size() - 1:
		var farbe := STOFF
		if j == 0 or j == 7:
			farbe = Color("315854")
		elif j == 5:
			farbe = Color("c7ab73")
		k.mat(farbe, 0.0, 0.97)
		for i: int in 56:
			var u0 := float(i) / 56.0
			var u1 := float(i + 1) / 56.0
			var v0 := reihen[j]
			var v1 := reihen[j + 1]
			var a := _vorhang_punkt(u0, v0)
			var b := _vorhang_punkt(u1, v0)
			var c := _vorhang_punkt(u1, v1)
			var d := _vorhang_punkt(u0, v1)
			var n0 := (_vorhang_punkt(u0 + 0.001, v0) - _vorhang_punkt(u0 - 0.001, v0)).cross(d - a).normalized()
			var n1 := (_vorhang_punkt(u1 + 0.001, v0) - _vorhang_punkt(u1 - 0.001, v0)).cross(c - b).normalized()
			k.quad(k.vert(a, n0), k.vert(b, n1), k.vert(c, n1), k.vert(d, n0))
			var hinten := Vector3(0, 0, 0.005)
			k.quad(k.vert(a + hinten, -n0), k.vert(d + hinten, -n0), k.vert(c + hinten, -n1), k.vert(b + hinten, -n1))
	for u: float in [0.0, 1.0]:
		var rand := PackedVector3Array()
		for j: int in 13:
			rand.push_back(_vorhang_punkt(u, float(j) / 12.0))
		k.mat(Color("294844"), 0.0, 0.95).tube(rand, 0.006, 5)


static func _hakenleiste(k: MeshKit) -> void:
	k.mat(PETROL, 0.49, 0.66)
	k.push(Vector3(0, 0, 0.044)).extrude(MeshKit.round_rect(1.6, 0.2, 0.031, 3), 0.032, 0.005).pop()
	_blech(k, EISEN, Vector3(0, -0.048, 0.024), Vector3(1.535, 0.059, 0.016), 0.005)
	_blech(k, OCKER, Vector3(0, 0.074, 0.024), Vector3(1.485, 0.012, 0.012), 0.003)
	for s: float in [-1.0, 1.0]:
		for y: float in [-0.062, 0.052]:
			k.mat(ZINK, 0.71, 0.47).bolt(Vector3(s * 0.761, y, 0.027), Vector3.FORWARD, 0.011)
	for i: int in 8:
		var x := (i - 3.5) * 0.192
		k.push(Vector3(x, 0, 0), Vector3(0, 0, -5 if i == 5 else 0))
		_blech(k, STAHL if i != 5 else ROST, Vector3(0, -0.006, 0.017), Vector3(0.071, 0.123, 0.023), 0.009)
		k.mat(ZINK if i != 5 else KUPFER, 0.74, 0.51)
		var weg := PackedVector3Array([
			Vector3(0, 0.029, 0.012),
			Vector3(0, -0.036, -0.003),
			Vector3(0, -0.064, -0.022),
			Vector3(0, -0.06, -0.042),
			Vector3(0, -0.036, -0.05),
			Vector3(0, -0.011, -0.049)
		])
		k.tube(MeshKit.smooth_points(weg, 3), 0.009, 8)
		k.mat(ORANGE if i == 5 else DUNKEL, 0.12, 0.73)
		k.push(Vector3(0, -0.009, -0.049)).ellipsoid(Vector3(0.012, 0.016, 0.011), 10, 6).pop()
		k.mat(DUNKEL, 0.56, 0.5)
		_scheibe(k, Vector3(0, 0.038, 0.004), 0.009, 0.009, 8)
		_schrift(k, Vector3(x * 0.0 + 0.051, 0.033, 0.026), str(i + 1), 0.028, CREME)
		k.pop()


static func _ofen(k: MeshKit) -> void:
	for x: float in [-0.337, 0.337]:
		for z: float in [-0.226, 0.226]:
			_blech(k, DUNKEL, Vector3(x, 0.066, z), Vector3(0.124, 0.132, 0.14), 0.016)
			_blech(k, STAHL, Vector3(x, 0.022, z), Vector3(0.151, 0.044, 0.16), 0.008)
	_blech(k, EISEN, Vector3(0, 0.474, 0.026), Vector3(0.838, 0.736, 0.6), 0.046)
	_blech(k, Color("55564c"), Vector3(0, 0.474, -0.257), Vector3(0.801, 0.652, 0.083), 0.027)
	_blech(k, DUNKEL, Vector3(0, 0.844, 0.018), Vector3(0.9, 0.074, 0.664), 0.018)
	_blech(k, STAHL, Vector3(0, 0.879, 0.018), Vector3(0.866, 0.029, 0.642), 0.011)
	# Alte Kuehlrippen der Heizeinheit.
	for s: float in [-1.0, 1.0]:
		for i: int in 7:
			var z := -0.204 + i * 0.074
			_blech(k, STAHL if i != 2 else OXID, Vector3(s * 0.421, 0.472, z), Vector3(0.048, 0.543, 0.025), 0.007)
		_blech(k, OCKER, Vector3(s * 0.347, 0.47, -0.301), Vector3(0.051, 0.589, 0.025), 0.006)
		for y: float in [0.211, 0.721]:
			k.mat(ZINK, 0.68, 0.54).bolt(Vector3(s * 0.347, y, -0.3135), Vector3.FORWARD, 0.014)
	# Nachgeruestete Feuerklappe mit unterbrochenem Glutspalt.
	k.mat(DUNKEL, 0.59, 0.63).push(Vector3(0, 0.535, -0.307))
	k.extrude(MeshKit.round_rect(0.612, 0.328, 0.051, 4), 0.037, 0.008)
	k.pop()
	k.mat(Color("79503a"), 0.54, 0.76).push(Vector3(0, 0.535, -0.326))
	k.frame(MeshKit.round_rect(0.586, 0.302, 0.043, 4), MeshKit.round_rect(0.527, 0.244, 0.029, 4), 0.022)
	k.pop()
	_blech(k, Color("181c1d"), Vector3(0, 0.548, -0.328), Vector3(0.501, 0.169, 0.015), 0.006)
	k.mat(Color("e64e1e"), 0.0, 0.48, 0.86).box(Vector3(0.466, 0.063, 0.009), 0.004, Vector3(0, 0.546, -0.339))
	k.mat(Color("ffb448"), 0.0, 0.34, 1.0).box(Vector3(0.442, 0.021, 0.007), 0.002, Vector3(0, 0.54, -0.345))
	for i: int in 7:
		_blech(k, DUNKEL, Vector3((i - 3) * 0.065, 0.547, -0.347), Vector3(0.012, 0.091, 0.012), 0.003)
	_blech(k, DUNKEL, Vector3(0, 0.267, -0.306), Vector3(0.569, 0.121, 0.032), 0.008)
	for i: int in 9:
		_blech(k, STAHL, Vector3((i - 4) * 0.055, 0.268, -0.324), Vector3(0.022, 0.085, 0.019), 0.005)
	_schrift(k, Vector3(-0.078, 0.749, -0.304), "HK-40", 0.046, CREME)
	k.mat(KUPFER, 0.7, 0.46)
	_scheibe(k, Vector3(0.217, 0.748, -0.312), 0.046, 0.037)
	_blech(k, DUNKEL, Vector3(0.217, 0.75, -0.335), Vector3(0.013, 0.067, 0.016), 0.004)
	# Kochring und offener, mehrfach geschellter Rauchabzug.
	k.mat(DUNKEL, 0.72, 0.56).push(Vector3(-0.16, 0.9, -0.052)).cyl(0.202, 0.024, 28, 0.006).pop()
	k.mat(ZINK, 0.68, 0.5).push(Vector3(-0.16, 0.914, -0.052)).torus(0.153, 0.006, 28, 6).pop()
	k.push(Vector3(0.235, 0, 0.16))
	k.mat(EISEN, 0.7, 0.6).lathe(PackedVector2Array([
		Vector2(0.143, 0.883), Vector2(0.15, 0.906),
		Vector2(0.143, 0.942), Vector2(0.104, 0.966),
		Vector2(0.104, 1.278), Vector2(0.112, 1.286),
		Vector2(0.112, 1.3), Vector2(0.09, 1.3),
		Vector2(0.088, 1.288), Vector2(0.088, 0.902),
		Vector2(0.143, 0.883)
	]), 24)
	for y: float in [1.01, 1.231]:
		k.mat(KUPFER, 0.66, 0.58).push(Vector3(0, y, 0)).cyl(0.113, 0.029, 24, 0.004).pop()
		_blech(k, ZINK, Vector3(0, y, -0.114), Vector3(0.044, 0.035, 0.022), 0.004)
	k.pop()


static func _gemeinschaftstisch(k: MeshKit) -> void:
	# Zwei geborgene Maschinenboecke mit eingeschweisster Fussstrebe.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.624
		_blech(k, EISEN, Vector3(x, 0.035, 0), Vector3(0.151, 0.07, 0.77), 0.016)
		_blech(k, STAHL, Vector3(x, 0.677, 0), Vector3(0.144, 0.084, 0.758), 0.012)
		for t: float in [-1.0, 1.0]:
			k.push(Vector3(x, 0.36, t * 0.235), Vector3(-t * 13.0, 0, 0))
			_blech(k, PETROL, Vector3.ZERO, Vector3(0.101, 0.653, 0.115), 0.012)
			_blech(k, OCKER, Vector3(0, -0.193, 0), Vector3(0.108, 0.052, 0.121), 0.007)
			k.pop()
			_blech(k, DUNKEL, Vector3(x, 0.013, t * 0.313), Vector3(0.157, 0.026, 0.123), 0.006)
		k.mat(ZINK, 0.69, 0.48)
		_stab(k, Vector3(x, 0.23, -0.27), Vector3(x, 0.23, 0.27), 0.032, 10)
	_blech(k, STAHL, Vector3(0, 0.226, 0), Vector3(1.34, 0.083, 0.087), 0.009)
	for x: float in [-0.624, 0.624]:
		k.mat(KUPFER, 0.66, 0.53)
		_scheibe(k, Vector3(x, 0.227, -0.051), 0.047, 0.022, 12)
	# Lukendeckel, die umlaufende Dichtung bleibt sichtbar.
	k.push(Vector3(0, 0.746, 0), Vector3(-90, 0, 0))
	k.mat(EISEN, 0.6, 0.59).extrude(MeshKit.round_rect(1.8, 0.9, 0.133, 5), 0.089, 0.014)
	k.mat(ZINK, 0.58, 0.57).push(Vector3(0, 0, 0.041))
	k.frame(MeshKit.round_rect(1.77, 0.87, 0.122, 5), MeshKit.round_rect(1.608, 0.708, 0.071, 5), 0.026)
	k.pop()
	k.mat(DUNKEL, 0.1, 0.82).push(Vector3(0, 0, 0.045))
	k.frame(MeshKit.round_rect(1.619, 0.719, 0.076, 5), MeshKit.round_rect(1.56, 0.66, 0.055, 5), 0.012)
	k.pop()
	k.mat(Color("75817a"), 0.35, 0.69).push(Vector3(0, 0, 0.041))
	k.extrude(MeshKit.round_rect(1.565, 0.665, 0.055, 4), 0.022, 0.006)
	k.pop()
	for s: float in [-1.0, 1.0]:
		for x: float in [-0.688, -0.347, 0.0, 0.347, 0.688]:
			k.mat(EISEN, 0.7, 0.49).bolt(Vector3(x, s * 0.392, 0.054), Vector3.BACK, 0.011)
		for y: float in [-0.208, 0.208]:
			k.mat(EISEN, 0.7, 0.49).bolt(Vector3(s * 0.84, y, 0.054), Vector3.BACK, 0.011)
		_blech(k, DUNKEL, Vector3(s * 0.657, 0, 0.053), Vector3(0.124, 0.296, 0.008), 0.003)
		_blech(k, KUPFER, Vector3(s * 0.657, 0, 0.058), Vector3(0.039, 0.234, 0.009), 0.003)
	k.mat(Color("d9c69d"), 0.08, 0.79).push(Vector3(-0.393, -0.245, 0.057)).label("LUKE 03", 0.051).pop()
	k.pop()
	_blech(k, OCKER, Vector3(0, 0.733, -0.445), Vector3(0.46, 0.051, 0.012), 0.004)
	_schrift(k, Vector3(0, 0.733, -0.456), "F-18", 0.032, DUNKEL)


static func _hocker(k: MeshKit) -> void:
	k.mat(PETROL, 0.43, 0.71)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.018), Vector2(0.173, 0.018),
		Vector2(0.183, 0.034), Vector2(0.185, 0.106),
		Vector2(0.19, 0.122), Vector2(0.19, 0.143),
		Vector2(0.184, 0.155), Vector2(0.184, 0.296),
		Vector2(0.191, 0.308), Vector2(0.191, 0.328),
		Vector2(0.184, 0.342), Vector2(0.182, 0.407),
		Vector2(0.171, 0.424), Vector2(0, 0.424)
	]), 28)
	for y: float in [0.018, 0.414]:
		k.mat(EISEN, 0.68, 0.55).push(Vector3(0, y, 0)).cyl(0.198, 0.036, 28, 0.007).pop()
	for y: float in [0.133, 0.318]:
		k.mat(ZINK, 0.68, 0.57).push(Vector3(0, y, 0)).torus(0.19, 0.007, 28, 6).pop()
	k.mat(OCKER, 0.33, 0.75).push(Vector3(0, 0.264, 0)).cyl(0.186, 0.047, 28, 0.002).pop()
	# Aufgenaehte Polsterhaube ueber dem alten Fassdeckel.
	k.mat(WEINROT, 0.0, 0.94)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.423), Vector2(0.173, 0.423),
		Vector2(0.193, 0.433), Vector2(0.2, 0.449),
		Vector2(0.198, 0.469), Vector2(0.185, 0.487),
		Vector2(0.149, 0.497), Vector2(0.071, 0.5),
		Vector2(0, 0.497)
	]), 28)
	k.mat(Color("c48767"), 0.0, 0.91).push(Vector3(0, 0.47, 0)).torus(0.195, 0.0038, 32, 5).pop()
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_blech(k, KUPFER, Vector3(0, 0.404, -0.194), Vector3(0.044, 0.061, 0.01), 0.004)
		k.mat(DUNKEL, 0.52, 0.56).bolt(Vector3(0, 0.393, -0.199), Vector3.FORWARD, 0.007)
		k.pop()
	_blech(k, Color("dad1ae"), Vector3(0, 0.212, -0.184), Vector3(0.138, 0.057, 0.012), 0.004)
	_schrift(k, Vector3(0, 0.212, -0.192), "20 L", 0.031, DUNKEL)


static func _rundfenster(k: MeshKit) -> void:
	# Der Durchlass bleibt von der vorderen Dichtung bis zur Wand offen.
	k.push_dir(Vector3.ZERO, Vector3.FORWARD)
	k.mat(EISEN, 0.68, 0.58).lathe(PackedVector2Array([
		Vector2(0.677, -0.125), Vector2(0.692, -0.117),
		Vector2(0.7, -0.099), Vector2(0.7, -0.041),
		Vector2(0.687, -0.025), Vector2(0.665, -0.017),
		Vector2(0.665, 0.066), Vector2(0.647, 0.095),
		Vector2(0.589, 0.105), Vector2(0.568, 0.098),
		Vector2(0.536, 0.079), Vector2(0.519, 0.049),
		Vector2(0.519, -0.102), Vector2(0.533, -0.125),
		Vector2(0.677, -0.125)
	]), 48)
	k.mat(Color("788480"), 0.56, 0.56).lathe(PackedVector2Array([
		Vector2(0.651, 0.057), Vector2(0.67, 0.064),
		Vector2(0.674, 0.083), Vector2(0.663, 0.098),
		Vector2(0.59, 0.113), Vector2(0.567, 0.101),
		Vector2(0.576, 0.077), Vector2(0.651, 0.057)
	]), 48)
	k.mat(Color("222a29"), 0.06, 0.89).push(Vector3(0, 0.075, 0)).torus(0.539, 0.017, 48, 8).pop()
	k.mat(KUPFER, 0.72, 0.51).push(Vector3(0, 0.097, 0)).torus(0.568, 0.007, 48, 6).pop()
	for i: int in 16:
		var p := Vector2.from_angle(TAU * i / 16.0 + PI / 16.0) * 0.624
		k.mat(ROST if i == 3 or i == 12 else ZINK, 0.69, 0.49)
		k.bolt(Vector3(p.x, 0.102, p.y), Vector3.UP, 0.021)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 90 * i, 0))
		_blech(k, OCKER if i != 3 else ROST, Vector3(0.624, 0.108, 0), Vector3(0.067, 0.014, 0.074), 0.005)
		_blech(k, DUNKEL, Vector3(0.625, 0.117, 0), Vector3(0.034, 0.006, 0.012), 0.002)
		k.pop()
	k.pop()


static func _felsstuetze(k: MeshKit) -> void:
	# Die Last verteilt sich ueber zwei quadratische Kopfplatten.
	for s: float in [-1.0, 1.0]:
		var y := 1.3 + s * 1.26
		_blech(k, STAHL, Vector3(0, y, 0), Vector3(0.5, 0.08, 0.5), 0.012)
		_blech(k, EISEN, Vector3(0, y - s * 0.046, 0), Vector3(0.412, 0.044, 0.412), 0.01)
		for x: float in [-0.201, 0.201]:
			for z: float in [-0.201, 0.201]:
				k.mat(ZINK, 0.74, 0.49).bolt(Vector3(x, y - s * 0.041, z), Vector3(0, -s, 0), 0.019)
		for i: int in 4:
			k.push(Vector3(0, y - s * 0.055, 0), Vector3(0, 90 * i, 0))
			k.mat(PETROL, 0.51, 0.66)
			k.extrude(PackedVector2Array([
				Vector2(0.098, 0), Vector2(0.216, 0),
				Vector2(0.208, -s * 0.055), Vector2(0.113, -s * 0.208),
				Vector2(0.098, -s * 0.208)
			]), 0.037, 0.005)
			k.pop()
	k.mat(PETROL, 0.52, 0.67)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.075), Vector2(0.17, 0.075),
		Vector2(0.17, 0.129), Vector2(0.146, 0.173),
		Vector2(0.135, 0.254), Vector2(0.135, 1.54),
		Vector2(0.15, 1.565), Vector2(0.15, 1.659),
		Vector2(0.132, 1.686), Vector2(0, 1.686)
	]), 24)
	k.mat(ZINK, 0.81, 0.36).push(Vector3(0, 2.053, 0)).cyl(0.103, 0.958, 24, 0.006).pop()
	for y: float in [0.233, 1.503, 1.663, 2.413]:
		k.mat(EISEN, 0.67, 0.55).push(Vector3(0, y, 0)).cyl(0.155 if y < 2.0 else 0.137, 0.061, 24, 0.008).pop()
	k.mat(OCKER, 0.37, 0.66).push(Vector3(0, 1.393, 0)).cyl(0.138, 0.139, 24, 0.004).pop()
	k.mat(DUNKEL, 0.58, 0.58).push(Vector3(0, 1.423, 0)).cyl(0.14, 0.025, 24, 0.002).pop()
	# Verriegelungsbolzen mit Sicherungsring.
	k.mat(KUPFER, 0.7, 0.48).push_dir(Vector3(0, 1.607, 0), Vector3.RIGHT).cyl(0.032, 0.388, 14, 0.005).pop()
	k.mat(ZINK, 0.78, 0.39).push_dir(Vector3(0.176, 1.566, 0), Vector3.RIGHT).torus(0.049, 0.006, 18, 6).pop()
	for i: int in 6:
		k.mat(DUNKEL, 0.55, 0.64)
		_scheibe(k, Vector3(0, 1.777 + i * 0.103, -0.103), 0.016, 0.008, 10)
	_blech(k, DUNKEL, Vector3(0, 0.978, -0.134), Vector3(0.132, 0.23, 0.022), 0.007)
	_blech(k, KUPFER, Vector3(0, 0.978, -0.147), Vector3(0.114, 0.204, 0.009), 0.003)
	_schrift(k, Vector3(0, 1.019, -0.156), "S8", 0.048, DUNKEL)
	_schrift(k, Vector3(0, 0.945, -0.156), "16T", 0.036, DUNKEL)
	k.mat(EISEN, 0.6, 0.61)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.116, 0.375, -0.055), Vector3(0.182, 0.397, -0.055),
		Vector3(0.184, 0.678, -0.055), Vector3(0.122, 0.712, -0.055)
	]), 3), 0.013, 8)


static func _grubenlampe(k: MeshKit) -> void:
	# Sockel mit Gummipuffer und eingelassener Kontaktplatte.
	k.mat(DUNKEL, 0.22, 0.78).push(Vector3(0, 0.014, 0)).cyl(0.113, 0.028, 24, 0.006).pop()
	k.mat(OCKER, 0.47, 0.62).lathe(PackedVector2Array([
		Vector2(0, 0.018), Vector2(0.108, 0.018),
		Vector2(0.12, 0.028), Vector2(0.12, 0.043),
		Vector2(0.112, 0.052), Vector2(0.085, 0.061),
		Vector2(0.075, 0.067), Vector2(0, 0.067)
	]), 24)
	k.mat(Color("ffcc78"), 0.02, 0.29, 0.94)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.055), Vector2(0.066, 0.055),
		Vector2(0.077, 0.072), Vector2(0.081, 0.101),
		Vector2(0.081, 0.156), Vector2(0.074, 0.185),
		Vector2(0.058, 0.201), Vector2(0, 0.205)
	]), 24)
	# Korbstaebe greifen in beide geboerdelten Ringe.
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, i * 45, 0))
		k.mat(STAHL if i != 2 else KUPFER, 0.68, 0.53)
		k.tube(PackedVector3Array([
			Vector3(0.101, 0.044, 0), Vector3(0.107, 0.062, 0),
			Vector3(0.108, 0.152, 0), Vector3(0.102, 0.183, 0),
			Vector3(0.079, 0.211, 0)
		]), 0.0048, 7)
		k.pop()
	for y: float in [0.075, 0.158]:
		k.mat(EISEN, 0.73, 0.46).push(Vector3(0, y, 0)).torus(0.108, 0.005, 28, 6).pop()
	k.mat(PETROL, 0.54, 0.61).lathe(PackedVector2Array([
		Vector2(0, 0.194), Vector2(0.076, 0.194),
		Vector2(0.094, 0.203), Vector2(0.096, 0.215),
		Vector2(0.087, 0.223), Vector2(0.055, 0.237),
		Vector2(0.044, 0.245), Vector2(0, 0.245)
	]), 24)
	k.mat(KUPFER, 0.71, 0.47).push(Vector3(0, 0.244, 0)).cyl(0.039, 0.022, 18, 0.004).pop()
	k.mat(EISEN, 0.72, 0.49)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0, 0.25, 0), Vector3(0, 0.272, 0),
		Vector3(-0.018, 0.287, 0), Vector3(-0.025, 0.309, 0),
		Vector3(-0.012, 0.328, 0), Vector3(0.009, 0.333, 0),
		Vector3(0.026, 0.319, 0), Vector3(0.025, 0.3, 0)
	]), 3), 0.0065, 9)
	k.mat(ORANGE, 0.22, 0.67).push(Vector3(0.025, 0.3, 0)).sphere(0.0075, 10, 6).pop()
	for i: int in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		k.mat(ZINK, 0.7, 0.46).bolt(Vector3(cos(a) * 0.101, 0.049, sin(a) * 0.101), Vector3.UP, 0.006)
	_blech(k, DUNKEL, Vector3(0, 0.034, -0.118), Vector3(0.049, 0.021, 0.008), 0.002)
	_schrift(k, Vector3(0, 0.034, -0.123), "G7", 0.013, CREME)


static func _kistenregal(k: MeshKit) -> void:
	var lacke: Array[Color] = [
		Color("526967"), Color("7a7358"), Color("49615e"),
		Color("666e69"), Color("825941"), Color("476560"),
		Color("656958"), Color("3e5659"), Color("78796b")
	]
	var nummern: Array[String] = ["A3", "08", "C4", "12", "B6", "19", "F2", "07", "E5"]
	for j: int in 3:
		for i: int in 3:
			var index := j * 3 + i
			k.push(Vector3((i - 1) * 0.6, 0.3 + j * 0.6, 0))
			_regalkiste(k, lacke[index], nummern[index], index)
			k.pop()
	# Blechlaschen verbinden die ehemals losen Frachtkisten.
	for x: float in [-0.3, 0.3]:
		for y: float in [0.6, 1.2]:
			_blech(k, KUPFER, Vector3(x, y, -0.239), Vector3(0.134, 0.127, 0.018), 0.006)
			for s: float in [-1.0, 1.0]:
				k.mat(ZINK, 0.71, 0.54).bolt(Vector3(x + s * 0.043, y + s * 0.039, -0.248), Vector3.FORWARD, 0.009)
	# Eine zusammengerollte Decke und ein Stapel Ersatzfilter.
	k.mat(WEINROT, 0.0, 0.97).push_dir(Vector3(-0.614, 0.773, 0.006), Vector3.RIGHT).cyl(0.115, 0.431, 18, 0.017).pop()
	for x: float in [-0.737, -0.496]:
		k.mat(CREME, 0.0, 0.9).push_dir(Vector3(x, 0.773, 0.006), Vector3.RIGHT).cyl(0.118, 0.026, 18, 0.003).pop()
	for i: int in 3:
		_blech(k, OCKER if i == 1 else STAHL, Vector3(0.59, 0.09 + i * 0.083, 0.025), Vector3(0.397, 0.074, 0.302), 0.009)
		_blech(k, DUNKEL, Vector3(0.59, 0.09 + i * 0.083, -0.128), Vector3(0.208, 0.023, 0.011), 0.003)


static func _regalkiste(k: MeshKit, lack: Color, nummer: String, index: int) -> void:
	_blech(k, DUNKEL, Vector3(0, 0, 0.229), Vector3(0.586, 0.585, 0.042), 0.008)
	for s: float in [-1.0, 1.0]:
		_blech(k, lack, Vector3(s * 0.276, 0, 0.006), Vector3(0.048, 0.595, 0.468), 0.008)
		_blech(k, lack, Vector3(0, s * 0.274, 0.004), Vector3(0.514, 0.048, 0.462), 0.006)
		_blech(k, STAHL, Vector3(s * 0.271, 0, -0.222), Vector3(0.055, 0.548, 0.037), 0.006)
		_blech(k, EISEN, Vector3(0, s * 0.266, -0.219), Vector3(0.528, 0.062, 0.04), 0.005)
	_blech(k, lack, Vector3(0, 0, 0.202), Vector3(0.431, 0.424, 0.025), 0.009)
	_blech(k, ZINK, Vector3(0, 0, 0.187), Vector3(0.039, 0.438, 0.019), 0.004)
	_blech(k, OCKER if index % 3 != 1 else CREME, Vector3(-0.133, 0.266, -0.241), Vector3(0.175, 0.051, 0.01), 0.003)
	_schrift(k, Vector3(-0.133, 0.266, -0.251), nummer, 0.035, DUNKEL)
	if index == 1 or index == 5 or index == 6:
		_blech(k, lack, Vector3(0, -0.025, -0.045), Vector3(0.46, 0.416, 0.351), 0.019)
		_blech(k, EISEN, Vector3(0, -0.025, -0.22), Vector3(0.414, 0.356, 0.026), 0.008)
		_blech(k, lack, Vector3(0, -0.031, -0.234), Vector3(0.378, 0.314, 0.013), 0.005)
		_blech(k, DUNKEL, Vector3(0, 0.07, -0.241), Vector3(0.178, 0.047, 0.011), 0.004)
		_blech(k, ZINK, Vector3(0, 0.079, -0.248), Vector3(0.143, 0.018, 0.009), 0.003)
	elif index == 7:
		_blech(k, KUPFER, Vector3(0, -0.017, -0.005), Vector3(0.505, 0.032, 0.416), 0.005)
		for i: int in 4:
			_blech(k, WEINROT if i == 2 else PETROL, Vector3(-0.163 + i * 0.091, 0.1, 0.006), Vector3(0.076, 0.198, 0.277), 0.005)


static func _teppich(k: MeshKit) -> void:
	# Unterschiedlich hohe Webbahnen bilden eine weiche, leicht verzogene Kante.
	var nx := 32
	var nz := 20
	for j: int in nz:
		for i: int in nx:
			var x0 := -0.918 + 1.836 * float(i) / nx
			var x1 := -0.918 + 1.836 * float(i + 1) / nx
			var z0 := -0.65 + 1.3 * float(j) / nz
			var z1 := -0.65 + 1.3 * float(j + 1) / nz
			var rand := mini(mini(i, nx - 1 - i), mini(j, nz - 1 - j))
			var farbe := Color("87473e")
			if rand == 0:
				farbe = Color("503e37")
			elif rand == 1:
				farbe = Color("c39960")
			elif rand == 2:
				farbe = Color("365653")
			elif rand == 3:
				farbe = Color("b98152")
			else:
				var dx := absf(fmod(float(i) + 0.5, 8.0) - 4.0)
				var dz := absf(float(j) + 0.5 - 10.0)
				if dx + dz == 4.0:
					farbe = Color("dbbd86")
				elif dx + dz < 4.0:
					farbe = Color("456863")
				if dx + dz == 1.0:
					farbe = Color("bd783d")
			if (i * 13 + j * 7) % 11 == 0:
				farbe = farbe.darkened(0.08)
			k.mat(farbe, 0.0, 0.99)
			var a := _teppich_punkt(x0, z0)
			var b := _teppich_punkt(x1, z0)
			var c := _teppich_punkt(x1, z1)
			var d := _teppich_punkt(x0, z1)
			var n := (d - a).cross(b - a).normalized()
			k.quad(k.vert(a, n), k.vert(b, n), k.vert(c, n), k.vert(d, n))
	k.mat(Color("493a32"), 0.0, 0.99).box(Vector3(1.835, 0.012, 1.299), 0.004, Vector3(0, 0.006, 0))
	# Geschlossene Saeume und ungleich lange, teilweise fehlende Fransen.
	for s: float in [-1.0, 1.0]:
		for i: int in nx:
			var x0 := -0.918 + 1.836 * float(i) / nx
			var x1 := -0.918 + 1.836 * float(i + 1) / nx
			var a := _teppich_punkt(x0, s * 0.65)
			var b := _teppich_punkt(x1, s * 0.65)
			var n := Vector3(0, 0, s)
			var c := Vector3(b.x, 0.006, b.z)
			var d := Vector3(a.x, 0.006, a.z)
			k.mat(Color("624536"), 0.0, 0.99)
			k.quad(k.vert(a, n), k.vert(b, n), k.vert(c, n), k.vert(d, n))
		for j: int in nz:
			var z0 := -0.65 + 1.3 * float(j) / nz
			var z1 := -0.65 + 1.3 * float(j + 1) / nz
			var a := _teppich_punkt(s * 0.918, z0)
			var b := _teppich_punkt(s * 0.918, z1)
			var n := Vector3(s, 0, 0)
			var c := Vector3(b.x, 0.006, b.z)
			var d := Vector3(a.x, 0.006, a.z)
			k.mat(Color("624536"), 0.0, 0.99)
			k.quad(k.vert(a, n), k.vert(b, n), k.vert(c, n), k.vert(d, n))
		for i: int in 61:
			if i == 9 or i == 10 or i == 43 or (s > 0.0 and i == 24):
				continue
			var z := -0.629 + i * 0.0209
			var laenge := 0.043 + 0.033 * (0.5 + 0.5 * sin(i * 7.31 + s))
			if i == 30:
				laenge = 0.077
			var knick := 0.011 * sin(i * 2.81 + s * 2.0)
			k.mat(Color("c7a36f") if i % 4 != 0 else Color("8f694c"), 0.0, 1.0)
			k.tube(PackedVector3Array([
				Vector3(s * 0.91, 0.012, z),
				Vector3(s * (0.918 + laenge * 0.52), 0.009, z + knick * 0.3),
				Vector3(s * (0.918 + laenge), 0.0055, z + knick)
			]), 0.0048, 4, true, PackedFloat32Array([0.006, 0.0048, 0.003]))
	# Ein aufgestepptes Reparaturstueck in der Ecke.
	k.push(Vector3(-0.682, 0.025, 0.408), Vector3(0, 8, 0))
	k.mat(Color("586a5c"), 0.0, 0.99).box(Vector3(0.183, 0.006, 0.129), 0.002)
	for s: float in [-1.0, 1.0]:
		for i: int in 7:
			k.mat(CREME, 0.0, 0.98)
			_stab(k, Vector3(-0.074 + i * 0.024, 0.0285 - 0.025, s * 0.053), Vector3(-0.064 + i * 0.024, 0.0285 - 0.025, s * 0.053), 0.0014, 4)
	k.pop()


static func _teppich_punkt(x: float, z: float) -> Vector3:
	var y := 0.018 + 0.0022 * sin(17.0 * x + 3.0 * z) + 0.0016 * cos(23.0 * z - 2.0 * x)
	y += 0.004 * pow(absf(z) / 0.65, 8.0) * (0.5 + 0.5 * sin(12.0 * x))
	return Vector3(x, y, z)


static func _rostinsel(k: MeshKit, pos: Vector3, breite: float, hoehe: float, tiefe: float, seed_value: int, farbe: Color) -> void:
	# Unregelmaessiger Umriss einer aufgequollenen Rostschuppe.
	var poly := PackedVector2Array()
	for i: int in 10:
		var a := TAU * i / 10.0
		var r := 0.77 + 0.16 * sin(i * 2.37 + seed_value * 1.71) + 0.07 * cos(i * 4.13 + seed_value)
		poly.push_back(Vector2(cos(a) * breite * r, sin(a) * hoehe * r))
	k.mat(farbe, 0.18, 0.94).push(pos).extrude(poly, tiefe, minf(0.0018, tiefe * 0.22), 12.0).pop()


static func _rosttuer_scharnier(k: MeshKit) -> void:
	_scharnier(k, true)


static func _scharnier(k: MeshKit, markiert: bool) -> void:
	# Die Achse sitzt am linken Rand der sichtbaren Blattseite.
	# Lokale Rueckseite bei Z = 0, Vorderkante bei Z = -0.14.
	k.mat(OXID, 0.38, 0.84)
	k.push(Vector3(0, 0, -0.019))
	k.extrude(PackedVector2Array([
		Vector2(-0.08, -0.083), Vector2(-0.054, -0.108),
		Vector2(0.054, -0.108), Vector2(0.076, -0.083),
		Vector2(0.076, 0.083), Vector2(0.054, 0.108),
		Vector2(-0.054, 0.108), Vector2(-0.08, 0.083)
	]), 0.038, 0.005)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_blech(k, ROST, Vector3(0.019, s * 0.077, -0.06), Vector3(0.09, 0.052, 0.069), 0.008)
		k.mat(Color("824125"), 0.41, 0.83)
		k.push(Vector3(0.035, s * 0.076, -0.095)).cyl(0.045, 0.065, 12, 0.005).pop()
		k.mat(Color("b77442"), 0.48, 0.72)
		k.bolt(Vector3(-0.047, s * 0.071, -0.038), Vector3.FORWARD, 0.015)
	_blech(k, Color("79503b"), Vector3(-0.008, 0, -0.064), Vector3(0.102, 0.07, 0.067), 0.007)
	k.mat(Color("a2522c"), 0.37, 0.86).push(Vector3(0.035, 0, -0.095)).cyl(0.043, 0.077, 14, 0.005).pop()
	k.mat(DUNKEL, 0.65, 0.64).push(Vector3(0.035, 0, -0.095)).cyl(0.025, 0.24, 12, 0.003).pop()
	for s: float in [-1.0, 1.0]:
		k.mat(KUPFER, 0.53, 0.67).push(Vector3(0.035, s * 0.112, -0.095)).cyl(0.032, 0.014, 12, 0.002).pop()
	k.mat(ORANGE if markiert else Color("c16b32"), 0.19, 0.74)
	k.push(Vector3(0.035, 0.006, -0.095)).cyl(0.0445, 0.024, 14, 0.002).pop()
	_rostinsel(k, Vector3(-0.043, -0.012, -0.04), 0.029, 0.035, 0.012, 5, ROST)
	if markiert:
		_blech(k, ORANGE, Vector3(-0.047, 0.024, -0.043), Vector3(0.055, 0.018, 0.012), 0.003)
		_blech(k, ORANGE, Vector3(-0.047, -0.024, -0.044), Vector3(0.055, 0.013, 0.013), 0.003)


static func _rosttuer(k: MeshKit) -> void:
	# Das geschlossene Grundblatt deckt exakt die rechteckige Oeffnung ab.
	# Von -Z gesehen liegt die linke Kante bei positivem X.
	_blech(k, Color("513b31"), Vector3(0, 0, 0.049), Vector3(1.6, 2.0, 0.062), 0.0)
	_blech(k, Color("76513a"), Vector3(0, 0, 0.018), Vector3(1.57, 1.972, 0.032), 0.012)
	_blech(k, Color("a47a33"), Vector3(0, 0, 0.003), Vector3(1.46, 1.862, 0.024), 0.01)
	# Erhabene Randprofile und eine dunkle, zugesetzte Dichtfuge.
	for s: float in [-1.0, 1.0]:
		_blech(k, OXID, Vector3(s * 0.747, 0, 0.004), Vector3(0.087, 1.965, 0.053), 0.007)
		_blech(k, Color("95602e"), Vector3(0, s * 0.945, 0.003), Vector3(1.415, 0.091, 0.052), 0.008)
		_blech(k, DUNKEL, Vector3(s * 0.681, 0, -0.012), Vector3(0.019, 1.793, 0.018), 0.004)
		_blech(k, Color("bd8b35"), Vector3(0, s * 0.828, -0.012), Vector3(1.318, 0.084, 0.025), 0.007)
	# Eingepresste Felder der ehemaligen Schiebetuer.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("754c30"), 0.42, 0.8).push(Vector3(0, s * 0.465, -0.012))
		k.frame(MeshKit.round_rect(1.207, 0.565, 0.065, 2), MeshKit.round_rect(1.139, 0.497, 0.045, 2), 0.024)
		k.pop()
	# Zusammenhaengende Reste der gelben Deckfarbe.
	k.mat(Color("d5a33d"), 0.23, 0.79)
	k.push(Vector3(0, 0, -0.012))
	k.extrude(PackedVector2Array([
		Vector2(-0.546, 0.702), Vector2(-0.489, 0.723),
		Vector2(0.399, 0.723), Vector2(0.51, 0.683),
		Vector2(0.531, 0.591), Vector2(0.463, 0.574),
		Vector2(0.476, 0.519), Vector2(0.369, 0.487),
		Vector2(0.316, 0.434), Vector2(0.199, 0.453),
		Vector2(0.146, 0.401), Vector2(-0.135, 0.421),
		Vector2(-0.224, 0.386), Vector2(-0.36, 0.433),
		Vector2(-0.483, 0.421), Vector2(-0.515, 0.486),
		Vector2(-0.494, 0.553), Vector2(-0.56, 0.588)
	]), 0.014, 0.002)
	k.pop()
	_schrift(k, Vector3(0, 0.577, -0.025), "TOR 1", 0.178, Color("302e27"))
	k.mat(Color("c29232"), 0.29, 0.8)
	k.push(Vector3(0, 0, -0.012))
	k.extrude(PackedVector2Array([
		Vector2(-0.539, -0.278), Vector2(-0.388, -0.246),
		Vector2(-0.314, -0.304), Vector2(-0.326, -0.379),
		Vector2(-0.248, -0.403), Vector2(-0.29, -0.49),
		Vector2(-0.236, -0.554), Vector2(-0.345, -0.597),
		Vector2(-0.389, -0.686), Vector2(-0.528, -0.644),
		Vector2(-0.493, -0.548), Vector2(-0.566, -0.5)
	]), 0.013, 0.002)
	k.pop()
	# Dicke Ausbluehungen, teilweise mit hellerem, abgesprengtem Kern.
	var stellen: Array[Vector4] = [
		Vector4(-0.591, 0.758, 0.119, 0.107),
		Vector4(0.525, 0.357, 0.143, 0.166),
		Vector4(-0.546, -0.687, 0.153, 0.134),
		Vector4(0.401, -0.653, 0.231, 0.156),
		Vector4(0.098, -0.826, 0.185, 0.089),
		Vector4(-0.652, -0.169, 0.104, 0.188),
		Vector4(0.29, 0.789, 0.125, 0.078),
		Vector4(-0.249, 0.301, 0.087, 0.069)
	]
	for i: int in stellen.size():
		var p := stellen[i]
		_rostinsel(k, Vector3(p.x, p.y, -0.025), p.z, p.w, 0.026, i + 2, OXID)
		if i < 5:
			_rostinsel(k, Vector3(p.x + p.z * 0.12, p.y - p.w * 0.13, -0.039), p.z * 0.67, p.w * 0.61, 0.014, i + 13, Color("aa542b"))
	# Drei vollstaendige, deutlich vorspringende Scharnierkoerper.
	for y: float in [-0.704, 0.0, 0.704]:
		k.push(Vector3(0.714, y, 0.06))
		_scharnier(k, false)
		k.pop()
	# Zentralverschluss mit gegossenem, fuenfspeichigem Handrad.
	k.mat(EISEN, 0.63, 0.62)
	_scheibe(k, Vector3(0, 0, -0.02), 0.148, 0.043, 20)
	k.mat(KUPFER, 0.62, 0.58)
	_scheibe(k, Vector3(0, 0, -0.046), 0.071, 0.052, 16)
	k.push_dir(Vector3(0, 0, -0.061), Vector3.FORWARD)
	k.mat(Color("a54d2e"), 0.44, 0.73).torus(0.235, 0.019, 32, 8)
	for i: int in 5:
		var a := TAU * i / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		k.mat(Color("8c432d"), 0.54, 0.69)
		_stab(k, d * 0.045, d * 0.234, 0.013, 8)
	k.mat(ZINK, 0.71, 0.5).cyl(0.048, 0.034, 8, 0.004)
	k.pop()

extends RefCounted

const CREME := Color("ded9bc")
const HELL := Color("b8c8bc")
const STAHL := Color("5d7480")
const DUNKEL := Color("344751")
const EISEN := Color("829094")
const CHROM := Color("b7c1bd")
const GRUEN := Color("48705b")
const OCKER := Color("ad8542")
const ORANGE := Color("ea7a26")
const GUMMI := Color("20282b")
const RUSS := Color("28272a")
const STROM := Color("d9a92e")
const TREIBSTOFF := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const GLAS := Color("284b43")
const LICHT := Color("83efa0")
const KUPFER := Color("a16a49")
const GESTEIN := [
	Color("76685a"), Color("a28b70"), Color("514d4b"),
	Color("87604b"), Color("92938a"), Color("575e55"),
	Color("b09b7e"), Color("68584f"), Color("777b75"),
	Color("775044"), Color("aaa393"), Color("47494a")
]


static func ids() -> PackedStringArray:
	return [
		"ge_bohrturm", "ge_probenkarussell", "ge_landekralle",
		"ge_zentrifuge", "ge_mikroskoptisch", "ge_kernlager",
		"ge_rover", "ge_triebwerk"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ZERO
	match id:
		"ge_bohrturm":
			_bohrturm(k)
			mass = Vector3(2.4, 6.0, 2.4)
		"ge_probenkarussell":
			_probenkarussell(k)
			mass = Vector3(1.8, 1.8, 1.8)
		"ge_landekralle":
			_landekralle(k)
			mass = Vector3(1.6, 2.6, 2.0)
		"ge_zentrifuge":
			_zentrifuge(k)
			mass = Vector3(1.0, 1.2, 0.9)
		"ge_mikroskoptisch":
			_mikroskoptisch(k)
			mass = Vector3(1.6, 1.5, 0.8)
		"ge_kernlager":
			_kernlager(k)
			mass = Vector3(2.0, 2.0, 0.6)
		"ge_rover":
			_rover(k)
			mass = Vector3(1.8, 1.5, 2.8)
		"ge_triebwerk":
			_triebwerk(k)
			mass = Vector3(1.8, 1.8, 2.4)
		_:
			return k
	var faktor := mass / k.aabb().size
	var fertig := MeshKit.new()
	fertig.add_kit(k, Transform3D(Basis.from_scale(faktor), Vector3.ZERO))
	return fertig.recenter()


static func _kasten(k: MeshKit, farbe: Color, p: Vector3, groesse: Vector3, fase := 0.006) -> void:
	k.mat(farbe, 0.38, 0.53).box(groesse, fase, p)


static func _zyl(k: MeshKit, farbe: Color, p: Vector3, r: float, h: float, n := 16, fase := 0.003) -> void:
	k.mat(farbe, 0.55, 0.46).push(p).cyl(r, h, n, fase).pop()


static func _achse(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, r: float, n := 12, fase := 0.002) -> void:
	k.mat(farbe, 0.64, 0.43).push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, fase).pop()


static func _strebe(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, breite: float, tiefe: float) -> void:
	k.mat(farbe, 0.55, 0.51).push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b) + 0.018, tiefe), 0.005).pop()


static func _leitung(k: MeshKit, farbe: Color, punkte: PackedVector3Array, r: float, n := 8, sub := 3) -> void:
	k.mat(farbe, 0.12, 0.65).tube(MeshKit.smooth_points(punkte, sub), r, n, true)


static func _ring(k: MeshKit, farbe: Color, y: float, aussen: float, innen: float, hoehe: float, n := 24) -> void:
	var u := y - hoehe * 0.5
	var o := y + hoehe * 0.5
	k.mat(farbe, 0.61, 0.47).lathe(PackedVector2Array([
		Vector2(aussen, u), Vector2(aussen, o),
		Vector2(innen, o), Vector2(innen, u), Vector2(aussen, u)
	]), n)


static func _schrauben(k: MeshKit, y: float, radius: float, menge: int, r: float) -> void:
	k.mat(CHROM, 0.83, 0.37)
	for i: int in range(menge):
		var a := TAU * float(i) / float(menge)
		k.push(Vector3(cos(a) * radius, y, sin(a) * radius))
		k.cyl(r, r * 0.82, 6, 0.0).pop()


static func _anzeige(k: MeshKit, p: Vector3, w: float, h: float) -> void:
	_kasten(k, DUNKEL, p, Vector3(w, h, 0.058), 0.012)
	_kasten(k, GLAS, p + Vector3(0, 0, -0.024), Vector3(w * 0.84, h * 0.76, 0.036), 0.009)
	for i: int in range(3):
		var l := w * (0.53 - float(i) * 0.09)
		var q := p + Vector3((w * 0.57 - l) * 0.5, h * (0.19 - i * 0.19), -0.041)
		k.mat(LICHT, 0.05, 0.32, 0.65).box(Vector3(l, h * 0.065, 0.009), 0.0, q)


static func _kolben(k: MeshKit, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	_achse(k, GRUEN, a, a + d * 0.62, r, 12)
	_achse(k, EISEN, a + d * 0.55, a + d * 0.65, r * 1.14, 12)
	_achse(k, CHROM, a + d * 0.60, b, r * 0.58, 12)
	_achse(k, DUNKEL, a + d * 0.04, a + d * 0.12, r * 1.12, 12)


static func _bohrturm(k: MeshKit) -> void:
	# Vier Eckgurte mit versetzten Diagonalen und durchbrochenen Querrahmen.
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_kasten(k, STAHL, Vector3(1.04, 0.12, 1.04), Vector3(0.15, 5.08, 0.15), 0.014)
		for y: float in [-2.32, -1.12, 0.08, 1.28, 2.48]:
			_kasten(k, STAHL, Vector3(0, y, 1.04), Vector3(2.15, 0.115, 0.14), 0.008)
			_kasten(k, ORANGE, Vector3(1.04, y, 1.04), Vector3(0.235, 0.17, 0.235), 0.014)
		for j: int in range(4):
			var y0 := -2.32 + j * 1.2
			var s := 1.0 if (j + i) % 2 == 0 else -1.0
			_strebe(k, STAHL, Vector3(-s * 1.025, y0, 1.04), Vector3(s * 1.025, y0 + 1.2, 1.04), 0.082, 0.092)
		for y: float in [-2.32, 1.28, 2.48]:
			_strebe(k, DUNKEL, Vector3(0, y, 1.04), Vector3(0, y, 0.28), 0.135, 0.15)
		k.pop()

	# Zentrische Führungsbuchsen und mehrteiliges Gestänge.
	for y: float in [-2.32, 1.28, 2.48]:
		_ring(k, GRUEN, y, 0.39, 0.175, 0.22, 20)
		_ring(k, EISEN, y + 0.095, 0.33, 0.148, 0.075, 20)
	_zyl(k, EISEN, Vector3(0, -0.21, 0), 0.158, 4.93, 16, 0.008)
	for y: float in [-2.01, -0.87, 0.27, 1.41]:
		_zyl(k, DUNKEL, Vector3(0, y, 0), 0.207, 0.19, 16)
		_zyl(k, CHROM, Vector3(0, y + 0.064, 0), 0.215, 0.044, 16, 0.0)

	# Schneidkopf mit hohlem Mantel und einzeln eingelassenen Hartmetallzähnen.
	k.mat(DUNKEL, 0.74, 0.42).lathe(PackedVector2Array([
		Vector2(0.40, -2.91), Vector2(0.40, -2.78),
		Vector2(0.32, -2.70), Vector2(0.23, -2.59),
		Vector2(0.13, -2.59), Vector2(0.13, -2.73),
		Vector2(0.295, -2.82), Vector2(0.295, -2.91),
		Vector2(0.40, -2.91)
	]), 24)
	_ring(k, OCKER, -2.795, 0.414, 0.35, 0.068)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.push(Vector3(0, -2.918, 0.355), Vector3(0, 0, 12))
		_kasten(k, CHROM, Vector3.ZERO, Vector3(0.105, 0.145, 0.128), 0.012)
		k.pop().pop()

	# Getriebe, gerippter Motor und seitlicher Anschlusskasten.
	_zyl(k, DUNKEL, Vector3(0, 1.64, 0), 0.43, 0.43, 20, 0.025)
	_zyl(k, GRUEN, Vector3(0, 2.30, 0), 0.53, 1.04, 24, 0.045)
	for i: int in range(6):
		_zyl(k, STAHL, Vector3(0, 1.92 + i * 0.104, 0), 0.566, 0.044, 20, 0.0)
	_zyl(k, CREME, Vector3(0, 2.84, 0), 0.515, 0.26, 24, 0.035)
	_zyl(k, DUNKEL, Vector3(0, 2.965, 0), 0.34, 0.07, 16)
	_schrauben(k, 2.969, 0.426, 8, 0.027)
	_kasten(k, HELL, Vector3(0.58, 2.05, -0.22), Vector3(0.36, 0.69, 0.50), 0.035)
	_kasten(k, ORANGE, Vector3(0.62, 1.76, -0.22), Vector3(0.39, 0.095, 0.54), 0.012)
	_anzeige(k, Vector3(0.60, 2.16, -0.477), 0.255, 0.17)
	for i: int in range(4):
		_kasten(k, DUNKEL, Vector3(0.60, 1.94 - i * 0.041, -0.482), Vector3(0.23, 0.017, 0.035), 0.002)

	for s: float in [-1.0, 1.0]:
		var f := WASSER if s < 0.0 else STROM
		_leitung(k, f, PackedVector3Array([
			Vector3(s * 0.36, 2.56, -0.21),
			Vector3(s * 0.78, 2.70, -0.40),
			Vector3(s * 0.89, 2.27, -0.66),
			Vector3(s * 0.85, 0.82, -0.77),
			Vector3(s * 0.80, -0.80, -0.80),
			Vector3(s * 0.76, -2.10, -0.68),
			Vector3(s * 0.25, -2.32, -0.13)
		]), 0.044, 8, 3)
		for y: float in [-1.12, 0.08, 1.28]:
			_kasten(k, ORANGE, Vector3(s * 0.88, y, -0.88), Vector3(0.16, 0.075, 0.39), 0.009)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(0.74, 2.20, -0.21), Vector3(0.94, 2.16, 0.16),
		Vector3(0.97, 1.45, 0.58), Vector3(1.035, 1.28, 1.01)
	]), 0.026)


static func _stein(k: MeshKit, index: int, h: float) -> void:
	var punkte := PackedVector3Array()
	var dreiecke := PackedInt32Array()
	var farben := PackedColorArray()
	var basis: Color = GESTEIN[index % GESTEIN.size()]
	for j: int in range(3):
		for i: int in range(7):
			var a := TAU * float(i) / 7.0 + j * 0.12
			var f := 0.87 + 0.12 * sin(i * 4.71 + index * 2.13 + j)
			var r := 0.136 * f
			var y := 0.0
			if j == 1:
				y = h * (0.47 + 0.08 * cos(i + index))
				r *= 1.08
			elif j == 2:
				y = h * (0.88 + 0.12 * sin(i * 2.7 + index))
				r *= 0.76
			punkte.push_back(Vector3(cos(a) * r, y, sin(a) * r * 1.22))
			farben.push_back(basis.lightened(0.045 * float((i + j + index) % 4)))
	for j: int in range(2):
		for i: int in range(7):
			var a := j * 7 + i
			var b := j * 7 + (i + 1) % 7
			dreiecke.append_array([a, a + 7, b, b, a + 7, b + 7])
	for i: int in range(1, 6):
		dreiecke.append_array([0, (i + 1), i])
		dreiecke.append_array([14, 14 + i, 15 + i])
	k.mat(basis, 0.04, 0.93).raw(punkte, dreiecke, 12.0, farben)


static func _probenkarussell(k: MeshKit) -> void:
	_zyl(k, DUNKEL, Vector3(0, -0.825, 0), 0.71, 0.15, 32, 0.024)
	_zyl(k, GRUEN, Vector3(0, -0.70, 0), 0.61, 0.19, 24, 0.022)
	_zyl(k, OCKER, Vector3(0, -0.603, 0), 0.63, 0.055, 24)
	_zyl(k, STAHL, Vector3(0, -0.53, 0), 0.90, 0.105, 36, 0.016)
	_zyl(k, HELL, Vector3(0, -0.466, 0), 0.857, 0.055, 36)
	_zyl(k, GRUEN, Vector3(0, 0.025, 0), 0.323, 1.05, 24, 0.022)
	_zyl(k, STAHL, Vector3(0, 0.61, 0), 0.245, 0.32, 20)
	_zyl(k, CREME, Vector3(0, 0.792, 0), 0.345, 0.16, 24, 0.022)
	_zyl(k, DUNKEL, Vector3(0, 0.874, 0), 0.21, 0.052, 20)
	_schrauben(k, 0.87, 0.277, 6, 0.022)
	_ring(k, STAHL, 0.475, 0.89, 0.808, 0.095, 36)
	_ring(k, HELL, -0.359, 0.896, 0.843, 0.19, 36)
	_ring(k, OCKER, -0.253, 0.89, 0.842, 0.045, 36)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.push(Vector3.ZERO, Vector3(0, 15, 0))
		_kasten(k, STAHL, Vector3(0, 0.004, 0.565), Vector3(0.043, 0.94, 0.56), 0.006)
		_kasten(k, HELL, Vector3(0, 0.017, 0.848), Vector3(0.064, 0.97, 0.06), 0.006)
		k.pop()
		_kasten(k, GUMMI, Vector3(0, -0.405, 0.615), Vector3(0.259, 0.078, 0.37), 0.012)
		k.push(Vector3(0, -0.373, 0.605), Vector3(0, i * 13, 0))
		_stein(k, i, 0.43 + 0.052 * float(i % 5))
		k.pop()
		_kasten(k, OCKER if i % 3 == 0 else CREME, Vector3(0, -0.344, 0.89), Vector3(0.243, 0.098, 0.036), 0.005)
		for j: int in range(4):
			var f := DUNKEL if ((i + 1) & (1 << j)) != 0 else STAHL
			_kasten(k, f, Vector3(-0.066 + j * 0.044, -0.343, 0.909), Vector3(0.023, 0.058, 0.009), 0.0)
		if i % 3 == 0:
			_strebe(k, GRUEN, Vector3(0, 0.68, 0.17), Vector3(0, 0.475, 0.85), 0.095, 0.085)
			_kasten(k, ORANGE, Vector3(0, 0.48, 0.849), Vector3(0.145, 0.13, 0.098), 0.009)
		k.pop()
	_kasten(k, GRUEN, Vector3(0, -0.665, -0.67), Vector3(0.455, 0.23, 0.28), 0.025)
	_anzeige(k, Vector3(0.037, -0.663, -0.815), 0.266, 0.126)
	_achse(k, OCKER, Vector3(-0.147, -0.665, -0.795), Vector3(-0.147, -0.665, -0.855), 0.043, 12)


static func _landekralle(k: MeshKit) -> void:
	_kasten(k, STAHL, Vector3(0, 1.215, 0), Vector3(1.20, 0.17, 1.39), 0.033)
	_kasten(k, HELL, Vector3(0, 1.086, 0), Vector3(0.91, 0.13, 1.05), 0.021)
	for x: float in [-0.46, 0.46]:
		for z: float in [-0.55, 0.55]:
			_zyl(k, ORANGE, Vector3(x, 1.105, z), 0.095, 0.10, 12)
			_zyl(k, CHROM, Vector3(x, 1.045, z), 0.055, 0.064, 6, 0.0)
	_zyl(k, DUNKEL, Vector3(0, 0.957, 0), 0.406, 0.19, 20)
	_zyl(k, GRUEN, Vector3(0, 0.59, 0), 0.324, 0.68, 20, 0.018)
	_zyl(k, OCKER, Vector3(0, 0.315, 0), 0.351, 0.108, 20)
	_zyl(k, CHROM, Vector3(0, -0.03, 0), 0.225, 0.69, 20)
	for y: float in [0.46, 0.57, 0.68, 0.79]:
		_zyl(k, STAHL, Vector3(0, y, 0), 0.343, 0.044, 16, 0.0)
	_zyl(k, DUNKEL, Vector3(0, -0.355, 0), 0.344, 0.24, 20, 0.018)
	_zyl(k, ORANGE, Vector3(0, -0.40, 0), 0.36, 0.073, 20)
	_zyl(k, EISEN, Vector3(0, -0.505, 0), 0.267, 0.12, 20)
	_schrauben(k, -0.224, 0.285, 8, 0.026)

	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 90 + i * 120, 0))
		for s: float in [-1.0, 1.0]:
			_kasten(k, STAHL, Vector3(0.317, -0.394, s * 0.139), Vector3(0.34, 0.31, 0.085), 0.018)
		_achse(k, EISEN, Vector3(0.411, -0.411, -0.211), Vector3(0.411, -0.411, 0.211), 0.102, 14)
		for s: float in [-1.0, 1.0]:
			_achse(k, OCKER, Vector3(0.411, -0.411, s * 0.194), Vector3(0.411, -0.411, s * 0.241), 0.062, 6, 0.0)
		k.mat(GRUEN, 0.59, 0.48).extrude(PackedVector2Array([
			Vector2(0.30, -0.34), Vector2(0.46, -0.286),
			Vector2(0.68, -0.485), Vector2(0.91, -0.768),
			Vector2(0.95, -0.96), Vector2(0.821, -1.15),
			Vector2(0.705, -1.13), Vector2(0.739, -0.93),
			Vector2(0.60, -0.733), Vector2(0.33, -0.518)
		]), 0.19, 0.018)
		k.mat(EISEN, 0.78, 0.41).extrude(PackedVector2Array([
			Vector2(0.742, -0.967), Vector2(0.92, -0.926),
			Vector2(0.86, -1.17), Vector2(0.615, -1.30),
			Vector2(0.552, -1.27), Vector2(0.703, -1.134)
		]), 0.212, 0.012)
		k.mat(DUNKEL, 0.73, 0.45).extrude(PackedVector2Array([
			Vector2(0.73, -1.15), Vector2(0.815, -1.18),
			Vector2(0.615, -1.30), Vector2(0.551, -1.27)
		]), 0.223, 0.005)
		_kasten(k, ORANGE, Vector3(0.33, 0.685, 0), Vector3(0.22, 0.22, 0.229), 0.024)
		_kolben(k, Vector3(0.396, 0.68, 0), Vector3(0.717, -0.618, 0), 0.079)
		for p: Vector3 in [Vector3(0.396, 0.68, 0), Vector3(0.717, -0.618, 0)]:
			_achse(k, STAHL, p + Vector3(0, 0, -0.14), p + Vector3(0, 0, 0.14), 0.077, 12)
		_leitung(k, GUMMI, PackedVector3Array([
			Vector3(0.25, 0.94, 0.13), Vector3(0.48, 0.91, 0.15),
			Vector3(0.53, 0.656, 0.14), Vector3(0.556, 0.23, 0.09),
			Vector3(0.56, 0.025, 0.03)
		]), 0.027, 8, 3)
		k.pop()

	_leitung(k, WASSER, PackedVector3Array([
		Vector3(-0.27, 1.09, 0.26), Vector3(-0.40, 0.84, 0.34),
		Vector3(-0.405, 0.36, 0.298), Vector3(-0.36, -0.12, 0.29),
		Vector3(-0.20, -0.335, 0.192)
	]), 0.035)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(0.22, 1.09, 0.34), Vector3(0.34, 0.85, 0.35),
		Vector3(0.31, 0.34, 0.25), Vector3(0.194, -0.335, 0.20)
	]), 0.021)


static func _zentrifuge(k: MeshKit) -> void:
	# Unterbau und Bedienpult.
	_kasten(k, DUNKEL, Vector3(0, -0.528, 0), Vector3(0.91, 0.104, 0.80), 0.027)
	for x: float in [-0.352, 0.352]:
		for z: float in [-0.304, 0.304]:
			_zyl(k, GUMMI, Vector3(x, -0.565, z), 0.064, 0.07, 12)
	_kasten(k, HELL, Vector3(0, -0.379, 0), Vector3(1.0, 0.267, 0.86), 0.052)
	_kasten(k, CREME, Vector3(0, -0.321, -0.389), Vector3(0.88, 0.186, 0.122), 0.024)
	_anzeige(k, Vector3(0.166, -0.315, -0.446), 0.32, 0.127)
	for x: float in [-0.316, -0.184]:
		_achse(k, DUNKEL, Vector3(x, -0.317, -0.433), Vector3(x, -0.317, -0.501), 0.055, 16)
		_achse(k, OCKER, Vector3(x, -0.317, -0.492), Vector3(x, -0.317, -0.513), 0.043, 12)
		_kasten(k, CREME, Vector3(x, -0.294, -0.513), Vector3(0.009, 0.036, 0.009), 0.001)
	for s: float in [-1.0, 1.0]:
		for i: int in range(5):
			_kasten(k, DUNKEL, Vector3(s * 0.494, -0.395, -0.15 + i * 0.07), Vector3(0.032, 0.075, 0.031), 0.004)

	# Offener Kessel mit ausgeformter Innenwand und Rotor.
	k.push(Vector3(0, 0, 0.018))
	k.mat(CREME, 0.34, 0.49).lathe(PackedVector2Array([
		Vector2(0.43, -0.292), Vector2(0.457, -0.238),
		Vector2(0.457, -0.071), Vector2(0.445, -0.043),
		Vector2(0.389, -0.043), Vector2(0.381, -0.077),
		Vector2(0.381, -0.256), Vector2(0.43, -0.292)
	]), 32)
	_ring(k, GUMMI, -0.043, 0.427, 0.389, 0.035, 32)
	_zyl(k, DUNKEL, Vector3(0, -0.243, 0), 0.39, 0.067, 28)
	_zyl(k, EISEN, Vector3(0, -0.185, 0), 0.317, 0.08, 28)
	_zyl(k, GRUEN, Vector3(0, -0.125, 0), 0.145, 0.17, 20, 0.015)
	_zyl(k, CHROM, Vector3(0, -0.034, 0), 0.088, 0.05, 16)
	_zyl(k, DUNKEL, Vector3(0, -0.005, 0), 0.044, 0.03, 6, 0.0)
	for i: int in range(10):
		k.push(Vector3.ZERO, Vector3(0, i * 36, 0))
		_strebe(k, STAHL, Vector3(0, -0.131, 0.103), Vector3(0, -0.137, 0.262), 0.078, 0.059)
		k.push(Vector3(0, -0.104, 0.263), Vector3(-19, 0, 0))
		_ring(k, DUNKEL, -0.012, 0.058, 0.036, 0.102, 12)
		_zyl(k, Color("a3c6b8"), Vector3(0, 0.015, 0), 0.038, 0.185, 12, 0.007)
		_zyl(k, GESTEIN[(i + 3) % 12], Vector3(0, 0.041, 0), 0.039, 0.059, 12, 0.0)
		_zyl(k, OCKER if i % 2 == 0 else GRUEN, Vector3(0, 0.113, 0), 0.044, 0.044, 12)
		k.pop().pop()
	k.pop()

	# Scharnier mit aufstehendem Deckel, Dichtung und Sichtfenster.
	_achse(k, STAHL, Vector3(-0.30, -0.062, 0.394), Vector3(0.30, -0.062, 0.394), 0.064, 16)
	for x: float in [-0.228, 0.228]:
		_kasten(k, ORANGE, Vector3(x, -0.119, 0.376), Vector3(0.107, 0.268, 0.113), 0.014)
	k.push(Vector3(0, 0.273, 0.389), Vector3(90, 0, 0))
	_ring(k, CREME, 0.0, 0.414, 0.195, 0.095, 32)
	_ring(k, STAHL, -0.041, 0.397, 0.349, 0.05, 32)
	_ring(k, GUMMI, -0.054, 0.341, 0.306, 0.038, 32)
	_ring(k, EISEN, -0.041, 0.225, 0.174, 0.047, 28)
	_zyl(k, GLAS, Vector3(0, -0.017, 0), 0.189, 0.045, 28)
	_schrauben(k, -0.058, 0.372, 10, 0.014)
	k.pop()
	_kasten(k, ORANGE, Vector3(0, 0.653, 0.372), Vector3(0.20, 0.075, 0.108), 0.014)
	_kasten(k, DUNKEL, Vector3(0, -0.108, -0.406), Vector3(0.169, 0.108, 0.084), 0.013)
	_kasten(k, ORANGE, Vector3(0, -0.089, -0.448), Vector3(0.112, 0.055, 0.045), 0.009)


static func _mikroskoptisch(k: MeshKit) -> void:
	# Tischgestell und Schubladenblock.
	for x: float in [-0.701, 0.701]:
		for z: float in [-0.301, 0.301]:
			_kasten(k, STAHL, Vector3(x, 0.353, z), Vector3(0.076, 0.65, 0.076), 0.009)
			_kasten(k, GUMMI, Vector3(x, 0.031, z), Vector3(0.113, 0.062, 0.115), 0.008)
		_kasten(k, STAHL, Vector3(x, 0.188, 0), Vector3(0.068, 0.064, 0.66), 0.005)
	_kasten(k, STAHL, Vector3(0, 0.189, 0.3), Vector3(1.42, 0.075, 0.065), 0.007)
	_kasten(k, HELL, Vector3(0, 0.594, 0.30), Vector3(1.44, 0.153, 0.062), 0.008)
	_kasten(k, DUNKEL, Vector3(0, 0.671, 0), Vector3(1.59, 0.074, 0.787), 0.012)
	_kasten(k, CREME, Vector3(0, 0.727, 0), Vector3(1.60, 0.066, 0.8), 0.014)
	_kasten(k, GRUEN, Vector3(0.467, 0.452, 0.035), Vector3(0.446, 0.405, 0.592), 0.022)
	for i: int in range(3):
		var y := 0.324 + i * 0.125
		_kasten(k, HELL, Vector3(0.465, y, -0.268), Vector3(0.412, 0.112, 0.049), 0.008)
		_achse(k, DUNKEL, Vector3(0.374, y, -0.328), Vector3(0.556, y, -0.328), 0.016, 8, 0.0)
		for x: float in [0.383, 0.547]:
			_achse(k, EISEN, Vector3(x, y, -0.287), Vector3(x, y, -0.329), 0.017, 8, 0.0)

	# Mikroskop mit C-förmigem Gussarm.
	k.push(Vector3(-0.24, 0.76, 0.005))
	_kasten(k, GRUEN, Vector3(0, 0.043, 0), Vector3(0.43, 0.086, 0.486), 0.03)
	_kasten(k, DUNKEL, Vector3(0, 0.078, -0.025), Vector3(0.358, 0.053, 0.36), 0.013)
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.mat(CREME, 0.37, 0.48).extrude(PackedVector2Array([
		Vector2(-0.213, 0.060), Vector2(-0.218, 0.345),
		Vector2(-0.169, 0.478), Vector2(-0.048, 0.548),
		Vector2(0.104, 0.548), Vector2(0.124, 0.447),
		Vector2(-0.043, 0.431), Vector2(-0.096, 0.377),
		Vector2(-0.113, 0.125), Vector2(0.024, 0.057)
	]), 0.135, 0.013)
	k.pop()
	_zyl(k, CHROM, Vector3(0, 0.131, -0.068), 0.078, 0.065, 16)
	_zyl(k, GLAS, Vector3(0, 0.167, -0.068), 0.064, 0.032, 16)
	_kasten(k, DUNKEL, Vector3(0, 0.217, -0.021), Vector3(0.34, 0.052, 0.273), 0.008)
	_kasten(k, Color("96bab0"), Vector3(0, 0.251, -0.042), Vector3(0.193, 0.032, 0.086), 0.004)
	_zyl(k, GESTEIN[3], Vector3(0, 0.270, -0.055), 0.033, 0.012, 12, 0.0)
	for x: float in [-0.106, 0.106]:
		_kasten(k, OCKER, Vector3(x, 0.254, -0.04), Vector3(0.023, 0.035, 0.114), 0.004)
	_zyl(k, DUNKEL, Vector3(0, 0.435, -0.066), 0.112, 0.074, 20)
	_zyl(k, EISEN, Vector3(0, 0.398, -0.066), 0.114, 0.034, 20)
	for i: int in range(3):
		k.push(Vector3(0, 0.387, -0.066), Vector3(0, i * 120, 0))
		k.push(Vector3(0, 0, 0.059), Vector3(-13, 0, 0))
		_zyl(k, CHROM, Vector3(0, -0.041, 0), 0.032, 0.099, 12)
		_zyl(k, OCKER, Vector3(0, -0.063, 0), 0.035, 0.018, 12, 0.0)
		_zyl(k, GUMMI, Vector3(0, -0.094, 0), 0.025, 0.033, 12)
		k.pop().pop()
	_kasten(k, GRUEN, Vector3(0, 0.523, -0.046), Vector3(0.211, 0.139, 0.195), 0.024)
	for s: float in [-1.0, 1.0]:
		var a := Vector3(s * 0.046, 0.553, -0.074)
		var b := Vector3(s * 0.065, 0.691, -0.177)
		_achse(k, EISEN, a, b, 0.038, 14)
		_achse(k, GUMMI, a.lerp(b, 0.70), b + (b - a) * 0.14, 0.045, 14)
		_achse(k, GLAS, b, b + (b - a) * 0.16, 0.031, 12)
		_achse(k, DUNKEL, Vector3(s * 0.048, 0.322, 0.149), Vector3(s * 0.133, 0.322, 0.149), 0.064, 16)
		_achse(k, OCKER, Vector3(s * 0.126, 0.322, 0.149), Vector3(s * 0.153, 0.322, 0.149), 0.039, 12)
	k.pop()

	# Gelenkleuchte mit ringförmiger Fassung.
	_zyl(k, ORANGE, Vector3(0.633, 0.792, 0.277), 0.08, 0.09, 16)
	var a := Vector3(0.633, 0.783, 0.277)
	var b := Vector3(0.661, 1.24, 0.225)
	var c := Vector3(0.416, 1.402, 0.022)
	var d := Vector3(0.369, 1.32, -0.052)
	for s: float in [-1.0, 1.0]:
		var versatz := Vector3(s * 0.025, 0, 0)
		_strebe(k, HELL, a + versatz, b + versatz, 0.026, 0.036)
		_strebe(k, STAHL, b + versatz, c + versatz, 0.027, 0.035)
	for p: Vector3 in [a, b, c]:
		_achse(k, DUNKEL, p - Vector3(0.056, 0, 0), p + Vector3(0.056, 0, 0), 0.043, 12)
		_achse(k, OCKER, p + Vector3(0.042, 0, 0), p + Vector3(0.067, 0, 0), 0.026, 8)
	_achse(k, GRUEN, c, d, 0.037, 12)
	k.push(Vector3(0.338, 1.30, -0.165), Vector3(-15, 0, -8))
	_ring(k, CREME, 0.0, 0.166, 0.105, 0.065, 28)
	_ring(k, DUNKEL, 0.023, 0.153, 0.116, 0.031, 28)
	k.mat(Color("d7f0db"), 0.05, 0.3, 0.48).push(Vector3(0, -0.026, 0))
	k.torus(0.134, 0.016, 24, 6).pop()
	_zyl(k, Color("87aaa1"), Vector3.ZERO, 0.11, 0.034, 24)
	k.pop()
	_leitung(k, STROM, PackedVector3Array([
		Vector3(0.646, 0.784, 0.273), Vector3(0.699, 0.965, 0.248),
		Vector3(0.706, 1.219, 0.225), Vector3(0.584, 1.346, 0.142),
		Vector3(0.421, 1.4, 0.022)
	]), 0.012, 6, 3)

	# Dünnschliffe in einer flachen, unterteilten Ablage.
	_kasten(k, STAHL, Vector3(0.327, 0.784, -0.121), Vector3(0.482, 0.048, 0.35), 0.008)
	for i: int in range(4):
		var x := 0.16 + i * 0.111
		_kasten(k, Color("a0c1b6"), Vector3(x, 0.821, -0.12), Vector3(0.092, 0.032, 0.262), 0.004)
		_kasten(k, GESTEIN[i + 2], Vector3(x, 0.84, -0.139), Vector3(0.069, 0.013, 0.114), 0.003)
		_kasten(k, CREME, Vector3(x, 0.84, -0.022), Vector3(0.081, 0.014, 0.053), 0.002)
	_kasten(k, GRUEN, Vector3(-0.565, 0.878, 0.219), Vector3(0.242, 0.236, 0.222), 0.018)
	_anzeige(k, Vector3(-0.565, 0.893, 0.103), 0.196, 0.131)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(-0.54, 0.85, 0.22), Vector3(-0.414, 0.819, 0.287),
		Vector3(-0.283, 0.829, 0.237), Vector3(-0.24, 0.946, 0.165)
	]), 0.014, 6)


static func _kernlager(k: MeshKit) -> void:
	for x: float in [-0.94, 0.94]:
		for z: float in [-0.242, 0.242]:
			_kasten(k, STAHL, Vector3(x, 0, z), Vector3(0.091, 1.93, 0.09), 0.009)
			for y: float in [-0.955, 0.955]:
				_kasten(k, DUNKEL, Vector3(x, y, z), Vector3(0.12, 0.09, 0.116), 0.008)
		for y: float in [-0.903, -0.015, 0.903]:
			_kasten(k, HELL, Vector3(x, y, 0), Vector3(0.092, 0.072, 0.505), 0.007)
	_kasten(k, STAHL, Vector3(0, 0.944, 0), Vector3(1.91, 0.093, 0.56), 0.012)
	_kasten(k, DUNKEL, Vector3(0, -0.938, 0), Vector3(1.91, 0.10, 0.56), 0.012)
	for s: float in [-1.0, 1.0]:
		_strebe(k, STAHL, Vector3(-0.923, -0.91 * s, 0.247), Vector3(0.923, 0.91 * s, 0.247), 0.056, 0.048)

	for j: int in range(5):
		var y := -0.841 + j * 0.351
		_kasten(k, HELL, Vector3(0, y, 0), Vector3(1.88, 0.052, 0.56), 0.007)
		_kasten(k, GRUEN, Vector3(0, y + 0.035, -0.27), Vector3(1.866, 0.106, 0.048), 0.006)
		_kasten(k, CREME, Vector3(-0.655, y + 0.036, -0.291), Vector3(0.337, 0.071, 0.035), 0.004)
		for m: int in range(5):
			if m <= j:
				_kasten(k, DUNKEL, Vector3(-0.77 + m * 0.053, y + 0.036, -0.310), Vector3(0.025, 0.043, 0.008), 0.0)
		for x: float in [-0.875, 0.875]:
			_kasten(k, ORANGE, Vector3(x, y + 0.061, -0.249), Vector3(0.088, 0.142, 0.089), 0.007)
			_achse(k, CHROM, Vector3(x, y + 0.064, -0.284), Vector3(x, y + 0.064, -0.311), 0.023, 6, 0.0)

		for t: int in range(2):
			var z := -0.124 + t * 0.246
			for s: float in [-1.0, 1.0]:
				k.push(Vector3(0, y + 0.063, z + s * 0.083), Vector3(s * 37, 0, 0))
				_kasten(k, EISEN, Vector3.ZERO, Vector3(1.76, 0.042, 0.123), 0.004)
				k.pop()
			var debut := -0.855
			for m: int in range(3):
				var longueur := 0.537 + 0.022 * sin(j * 3.4 + t * 1.7 + m * 2.0)
				var fin := debut + longueur
				var index := (j * 2 + t + m) % 12
				var r := 0.089 + 0.005 * sin(j + m * 2.0)
				var centre := y + 0.142
				var a := Vector3(debut, centre, z)
				var b := Vector3(fin, centre, z)
				_achse(k, GESTEIN[index], a, b, r, 12, 0.004)
				var anteil := 0.27 + 0.11 * float((j + t + m) % 4)
				var mitte := a.lerp(b, anteil)
				var f: Color = GESTEIN[(index + 4) % 12]
				_achse(k, f, mitte - Vector3(0.026, 0, 0), mitte + Vector3(0.026, 0, 0), r + 0.0035, 12, 0.0)
				if (j + m + t) % 3 == 0:
					_achse(k, CREME, a + Vector3(0.04, 0, 0), a + Vector3(0.081, 0, 0), r + 0.005, 12, 0.0)
				debut = fin + 0.025


static func _rad(k: MeshKit, s: float, z: float) -> void:
	var p := Vector3(s * 0.702, 0.342, z)
	_achse(k, STAHL, Vector3(s * 0.389, 0.393, z), p, 0.109, 12, 0.0)
	k.push(p, Vector3(0, 0, -90 * s))
	k.mat(GUMMI, 0.09, 0.8).lathe(PackedVector2Array([
		Vector2(0.245, -0.142), Vector2(0.291, -0.113),
		Vector2(0.299, 0.113), Vector2(0.245, 0.142),
		Vector2(0.157, 0.142), Vector2(0.157, -0.142),
		Vector2(0.245, -0.142)
	]), 16)
	_zyl(k, STAHL, Vector3.ZERO, 0.185, 0.295, 16, 0.0)
	_zyl(k, GRUEN, Vector3(0, 0.153, 0), 0.143, 0.05, 12, 0.0)
	_zyl(k, OCKER, Vector3(0, 0.182, 0), 0.074, 0.044, 8, 0.0)
	_schrauben(k, 0.18, 0.108, 5, 0.015)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.push(Vector3(0, 0, 0.304), Vector3(0, 0, 14 if i % 2 == 0 else -14))
		_kasten(k, EISEN, Vector3.ZERO, Vector3(0.077, 0.268, 0.073), 0.0)
		k.pop().pop()
	k.pop()


static func _rover(k: MeshKit) -> void:
	# Längsträger und sechs einzeln angelenkte Klauenräder.
	_kasten(k, DUNKEL, Vector3(0, 0.398, 0.052), Vector3(1.073, 0.223, 1.976), 0.042)
	for s: float in [-1.0, 1.0]:
		_kasten(k, STAHL, Vector3(s * 0.468, 0.499, 0.06), Vector3(0.115, 0.174, 2.15), 0.015)
		for z: float in [-0.783, 0.04, 0.863]:
			_rad(k, s, z)
			_strebe(k, GRUEN, Vector3(s * 0.465, 0.561, z + 0.146), Vector3(s * 0.645, 0.347, z), 0.078, 0.091)
			_achse(k, OCKER, Vector3(s * 0.509, 0.554, z - 0.115), Vector3(s * 0.644, 0.35, z), 0.035, 8, 0.0)
	_kasten(k, HELL, Vector3(0, 0.577, 0.075), Vector3(1.139, 0.136, 2.098), 0.036)
	_kasten(k, GUMMI, Vector3(0, 0.65, -0.16), Vector3(0.88, 0.037, 1.126), 0.008)

	# Heckaggregat mit Kühlschlitzen und seitlichen Behältern.
	_kasten(k, GRUEN, Vector3(0, 0.788, 0.785), Vector3(1.036, 0.393, 0.671), 0.046)
	_kasten(k, CREME, Vector3(0, 0.991, 0.784), Vector3(1.058, 0.084, 0.692), 0.018)
	for i: int in range(7):
		_kasten(k, DUNKEL, Vector3(-0.355 + i * 0.119, 0.809, 1.118), Vector3(0.067, 0.204, 0.037), 0.006)
	for s: float in [-1.0, 1.0]:
		_achse(k, HELL, Vector3(s * 0.515, 0.798, 0.555), Vector3(s * 0.515, 0.798, 1.021), 0.112, 12)
		for z: float in [0.62, 0.956]:
			_achse(k, ORANGE, Vector3(s * 0.515, 0.798, z - 0.024), Vector3(s * 0.515, 0.798, z + 0.024), 0.122, 12, 0.0)
		_kasten(k, STAHL, Vector3(s * 0.445, 0.652, -0.931), Vector3(0.142, 0.179, 0.227), 0.018)
		_achse(k, DUNKEL, Vector3(s * 0.445, 0.686, -1.01), Vector3(s * 0.445, 0.686, -1.078), 0.079, 12)
		_achse(k, Color("d5e5c4"), Vector3(s * 0.445, 0.686, -1.06), Vector3(s * 0.445, 0.686, -1.088), 0.062, 12, 0.0)

	# Gefederter Sitz, Überrollbügel und Steuerstand.
	_zyl(k, STAHL, Vector3(0, 0.726, 0.125), 0.18, 0.16, 16)
	_kasten(k, DUNKEL, Vector3(0, 0.81, 0.125), Vector3(0.543, 0.121, 0.494), 0.039)
	_kasten(k, Color("525b50"), Vector3(0, 0.869, 0.131), Vector3(0.49, 0.107, 0.445), 0.037)
	k.push(Vector3(0, 1.062, 0.348), Vector3(12, 0, 0))
	_kasten(k, DUNKEL, Vector3.ZERO, Vector3(0.53, 0.516, 0.127), 0.036)
	_kasten(k, Color("515c50"), Vector3(0, 0.012, -0.052), Vector3(0.46, 0.454, 0.101), 0.034)
	_kasten(k, GUMMI, Vector3(0, 0.265, 0), Vector3(0.32, 0.144, 0.143), 0.03)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_strebe(k, STAHL, Vector3(s * 0.388, 0.625, 0.398), Vector3(s * 0.388, 1.407, 0.434), 0.065, 0.065)
		_strebe(k, STAHL, Vector3(s * 0.388, 1.393, 0.436), Vector3(s * 0.455, 0.969, 0.912), 0.058, 0.058)
		_kasten(k, ORANGE, Vector3(s * 0.389, 0.713, 0.401), Vector3(0.113, 0.127, 0.114), 0.009)
	_kasten(k, STAHL, Vector3(0, 1.425, 0.432), Vector3(0.846, 0.077, 0.093), 0.012)
	_kasten(k, CREME, Vector3(0, 1.463, 0.434), Vector3(0.345, 0.074, 0.159), 0.012)
	_strebe(k, STAHL, Vector3(0, 0.636, -0.53), Vector3(0, 1.017, -0.344), 0.092, 0.097)
	k.push(Vector3(0, 1.019, -0.346), Vector3(24, 180, 0))
	_kasten(k, GRUEN, Vector3.ZERO, Vector3(0.473, 0.2, 0.128), 0.019)
	_anzeige(k, Vector3(0.022, 0, -0.069), 0.272, 0.135)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_achse(k, DUNKEL, Vector3(s * 0.184, 0.908, -0.351), Vector3(s * 0.254, 1.047, -0.22), 0.027, 8)
		_achse(k, GUMMI, Vector3(s * 0.237, 1.015, -0.254), Vector3(s * 0.271, 1.083, -0.188), 0.041, 10)

	# Schwenkbarer Sammelgreifer vor der Vorderachse.
	_zyl(k, ORANGE, Vector3(0, 0.675, -0.836), 0.192, 0.114, 16)
	_zyl(k, STAHL, Vector3(0, 0.748, -0.836), 0.144, 0.101, 16)
	var a := Vector3(0, 0.77, -0.836)
	var b := Vector3(0, 1.105, -1.13)
	var c := Vector3(0, 0.79, -1.404)
	_strebe(k, OCKER, a, b, 0.148, 0.135)
	_strebe(k, HELL, b, c, 0.132, 0.12)
	_kolben(k, Vector3(0.099, 0.745, -0.92), Vector3(0.099, 1.076, -1.126), 0.035)
	for p: Vector3 in [a, b, c]:
		_achse(k, DUNKEL, p - Vector3(0.124, 0, 0), p + Vector3(0.124, 0, 0), 0.079, 12)
		_achse(k, ORANGE, p - Vector3(0.144, 0, 0), p - Vector3(0.11, 0, 0), 0.048, 8, 0.0)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(-0.116, 0.701, -0.803), Vector3(-0.124, 0.976, -0.91),
		Vector3(-0.105, 1.171, -1.12), Vector3(-0.097, 1.045, -1.309),
		Vector3(-0.068, 0.809, -1.405)
	]), 0.021, 7)
	for s: float in [-1.0, 1.0]:
		k.push(c, Vector3.ZERO, Vector3(s, 1, 1))
		k.mat(GRUEN, 0.63, 0.47).extrude(PackedVector2Array([
			Vector2(0.018, 0.023), Vector2(0.118, 0.042),
			Vector2(0.238, -0.116), Vector2(0.215, -0.274),
			Vector2(0.098, -0.355), Vector2(0.067, -0.328),
			Vector2(0.141, -0.228), Vector2(0.152, -0.147)
		]), 0.104, 0.008)
		_strebe(k, EISEN, Vector3(0.185, -0.261, 0), Vector3(0.076, -0.339, 0), 0.048, 0.111)
		k.pop()
	_leitung(k, STROM, PackedVector3Array([
		Vector3(-0.414, 0.753, 0.597), Vector3(-0.468, 0.69, 0.315),
		Vector3(-0.479, 0.687, -0.247), Vector3(-0.31, 0.651, -0.71),
		Vector3(-0.09, 0.689, -0.829)
	]), 0.022, 7)


static func _triebwerk(k: MeshKit) -> void:
	# Lokales +Y zeigt nach dem Drehen in Ausströmrichtung +Z.
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	# Montageflansch und Einspritzkopf.
	_zyl(k, STAHL, Vector3(0, -1.126, 0), 0.706, 0.148, 32, 0.018)
	_zyl(k, DUNKEL, Vector3(0, -1.035, 0), 0.566, 0.111, 28, 0.012)
	_zyl(k, HELL, Vector3(0, -0.828, 0), 0.486, 0.375, 28, 0.035)
	_schrauben(k, -1.049, 0.626, 16, 0.032)
	_zyl(k, GRUEN, Vector3(0, -0.63, 0), 0.513, 0.117, 28, 0.011)
	_zyl(k, EISEN, Vector3(0, -0.53, 0), 0.413, 0.145, 28, 0.01)
	_zyl(k, DUNKEL, Vector3(0, -0.448, 0), 0.344, 0.102, 28, 0.008)
	_schrauben(k, -0.565, 0.463, 12, 0.023)
	for y: float in [-0.961, -0.873, -0.786, -0.699]:
		_ring(k, STAHL, y, 0.506, 0.455, 0.038, 28)

	# Geschlossenes Glockenprofil. Radiale Wandstärke 0.085 bis 0.105 m.
	# Die Innenkontur bleibt bis zum Hals frei.
	k.mat(STAHL, 0.73, 0.49).lathe(PackedVector2Array([
		Vector2(0.351, -0.465),
		Vector2(0.355, -0.393),
		Vector2(0.324, -0.286),
		Vector2(0.317, -0.194),
		Vector2(0.338, -0.074),
		Vector2(0.389, 0.075),
		Vector2(0.473, 0.257),
		Vector2(0.579, 0.451),
		Vector2(0.691, 0.667),
		Vector2(0.779, 0.871),
		Vector2(0.838, 1.057),
		Vector2(0.858, 1.153),
		Vector2(0.858, 1.175),
		Vector2(0.767, 1.175),
		Vector2(0.753, 1.071),
		Vector2(0.693, 0.894),
		Vector2(0.603, 0.699),
		Vector2(0.493, 0.492),
		Vector2(0.386, 0.292),
		Vector2(0.300, 0.108),
		Vector2(0.249, -0.048),
		Vector2(0.226, -0.179),
		Vector2(0.232, -0.302),
		Vector2(0.259, -0.412),
		Vector2(0.259, -0.465),
		Vector2(0.351, -0.465)
	]), 40, 42.0)

	# Dunkler, massiver Austrittsring mit verrusstem Innenfalz.
	k.mat(RUSS, 0.37, 0.87).lathe(PackedVector2Array([
		Vector2(0.833, 1.018), Vector2(0.86, 1.054),
		Vector2(0.887, 1.122), Vector2(0.90, 1.157),
		Vector2(0.90, 1.188), Vector2(0.886, 1.20),
		Vector2(0.759, 1.20), Vector2(0.748, 1.175),
		Vector2(0.735, 1.083), Vector2(0.742, 1.047),
		Vector2(0.833, 1.018)
	]), 40, 32.0)
	_ring(k, EISEN, 1.112, 0.891, 0.838, 0.043, 40)
	_ring(k, DUNKEL, -0.251, 0.359, 0.299, 0.092, 32)
	_ring(k, OCKER, -0.128, 0.356, 0.306, 0.052, 32)

	# Außenliegende Verstärkungsrippen folgen der Glockenkrümmung.
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		var profil := PackedVector2Array([
			Vector2(0.315, -0.238), Vector2(0.354, -0.232),
			Vector2(0.368, -0.063), Vector2(0.426, 0.081),
			Vector2(0.508, 0.254), Vector2(0.614, 0.446),
			Vector2(0.726, 0.665), Vector2(0.813, 0.864),
			Vector2(0.871, 1.059), Vector2(0.835, 1.081),
			Vector2(0.765, 0.869), Vector2(0.676, 0.669),
			Vector2(0.565, 0.457), Vector2(0.461, 0.263),
			Vector2(0.377, 0.081), Vector2(0.324, -0.062)
		])
		k.mat(KUPFER if i % 3 == 0 else EISEN, 0.72, 0.45).extrude(profil, 0.048, 0.004)
		_kasten(k, ORANGE, Vector3(0.354, -0.189, 0), Vector3(0.072, 0.105, 0.086), 0.009)
		k.pop()

	# Rote Sammelleitung, zwei eingespeiste Bögen und Verschraubungen.
	k.mat(TREIBSTOFF, 0.35, 0.52).push(Vector3(0, -0.77, 0))
	k.torus(0.557, 0.045, 32, 8).pop()
	for s: float in [-1.0, 1.0]:
		_leitung(k, TREIBSTOFF, PackedVector3Array([
			Vector3(s * 0.585, -1.135, 0.16),
			Vector3(s * 0.657, -1.014, 0.169),
			Vector3(s * 0.668, -0.83, 0.149),
			Vector3(s * 0.541, -0.771, 0.111),
			Vector3(s * 0.487, -0.704, 0.064),
			Vector3(s * 0.421, -0.564, 0.026),
			Vector3(s * 0.302, -0.455, 0.02)
		]), 0.049, 10, 3)
		_achse(k, EISEN, Vector3(s * 0.622, -1.09, 0.16), Vector3(s * 0.655, -1.012, 0.167), 0.069, 10)
		_achse(k, OCKER, Vector3(s * 0.484, -0.691, 0.06), Vector3(s * 0.45, -0.62, 0.042), 0.063, 8)
		_kasten(k, ORANGE, Vector3(s * 0.549, -0.767, -0.052), Vector3(0.13, 0.11, 0.114), 0.009)

	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 45 + i * 90, 0))
		_strebe(k, STAHL, Vector3(0.601, -1.078, 0), Vector3(0.364, -0.33, 0), 0.075, 0.086)
		_kasten(k, ORANGE, Vector3(0.577, -1.003, 0), Vector3(0.13, 0.126, 0.138), 0.013)
		k.pop()
	_leitung(k, STROM, PackedVector3Array([
		Vector3(-0.18, -1.122, -0.529), Vector3(-0.19, -0.982, -0.566),
		Vector3(-0.147, -0.79, -0.545), Vector3(-0.085, -0.575, -0.467),
		Vector3(-0.034, -0.47, -0.313)
	]), 0.022, 8)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(0.18, -1.118, -0.528), Vector3(0.21, -0.932, -0.558),
		Vector3(0.208, -0.755, -0.503), Vector3(0.14, -0.591, -0.449)
	]), 0.019, 8)
	k.pop()

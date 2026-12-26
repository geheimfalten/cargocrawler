extends RefCounted

const CREME := Color("d8d2c2")
const GRAU := Color("a3a39a")
const STAHL := Color("5d7480")
const ROST := Color("7a5038")
const ORANGE := Color("ea7a26")
const OCKER := Color("b58c49")
const GUMMI := Color("30383a")
const DUNKEL := Color("40525a")
const ALU := Color("a8b2ae")
const STOFF := Color("70877e")
const BLAU := Color("587687")
const ROT := Color("995f50")
const PAPIER := Color("e1d3a4")
const GOLD := Color("d2a64e")
const GRUEN := Color("71946c")
const GLAS := Color("365c50")
const MILCH := Color("e8dfc9")


static func ids() -> PackedStringArray:
	return [
		"mi_koje", "mi_kueche", "mi_tisch", "mi_bank", "mi_pult",
		"mi_regal", "mi_spind", "mi_anzugstaender", "mi_ofen", "mi_laterne",
		"mk_bohrkern", "mk_eiskern", "mk_erz", "mk_topfpflanze", "mk_helm",
		"mk_radio", "mk_werkzeugkiste", "mk_modellschiff", "mk_akku",
		"mk_gesteinsbohrer"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"mi_koje": _koje(k)
		"mi_kueche": _kueche(k)
		"mi_tisch": _tisch(k)
		"mi_bank": _bank(k)
		"mi_pult": _pult(k)
		"mi_regal": _regal(k)
		"mi_spind": _spind(k)
		"mi_anzugstaender": _anzugstaender(k)
		"mi_ofen": _ofen(k)
		"mi_laterne": _laterne(k)
		"mk_bohrkern": _bohrkern(k)
		"mk_eiskern": _eiskern(k)
		"mk_erz": _erz(k)
		"mk_topfpflanze": _topfpflanze(k)
		"mk_helm": _helm(k)
		"mk_radio": _radio(k)
		"mk_werkzeugkiste": _werkzeugkiste(k)
		"mk_modellschiff": _modellschiff(k)
		"mk_akku": _akku(k)
		"mk_gesteinsbohrer": _gesteinsbohrer(k)
	return k.recenter()


# Gemeinsame geschlossene Bauteile. Die Modellkoordinaten beginnen am Boden.
static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, b: float = 0.012, metal: float = 0.25) -> void:
	k.mat(c, metal, 0.64).box(size, b, p)


static func _rund(k: MeshKit, c: Color, p: Vector3, r: float, h: float, n: int = 12, rt: float = -1.0) -> void:
	k.mat(c, 0.42, 0.55).push(p).cyl(r, h, n, 0.006, rt).pop()


static func _achse(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, n: int = 12, rt: float = -1.0) -> void:
	k.mat(c, 0.46, 0.53).push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, 0.005, rt).pop()


static func _rohr(k: MeshKit, c: Color, pts: PackedVector3Array, r: float = 0.032, n: int = 8) -> void:
	k.mat(c, 0.36, 0.59).tube(pts, r, n, true)


static func _ei(k: MeshKit, c: Color, p: Vector3, rad: Vector3, n: int = 12, rings: int = 6) -> void:
	k.mat(c, 0.04, 0.83).push(p).ellipsoid(rad, n, rings).pop()


static func _front(k: MeshKit, c: Color, p: Vector3, r: float, d: float, n: int = 12) -> void:
	k.mat(c, 0.45, 0.52).push_dir(p, Vector3.FORWARD).cyl(r, d, n, 0.005).pop()


static func _rahmen(k: MeshKit, c: Color, p: Vector3, w: float, h: float, rand: float, tiefe: float) -> void:
	var a := MeshKit.round_rect(w, h, minf(w, h) * 0.19, 3)
	var b := MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, minf(w - rand * 2.0, h - rand * 2.0) * 0.16, 3)
	k.mat(c, 0.44, 0.58).push(p).frame(a, b, tiefe).pop()


static func _griff(k: MeshKit, c: Color, p: Vector3, breite: float, hoehe: float, r: float = 0.032) -> void:
	var x := breite * 0.5
	var e := minf(0.045, x * 0.36)
	k.push(p)
	_rohr(k, c, PackedVector3Array([
		Vector3(-x, 0, 0), Vector3(-x, hoehe - e, 0),
		Vector3(-x + e, hoehe, 0), Vector3(x - e, hoehe, 0),
		Vector3(x, hoehe - e, 0), Vector3(x, 0, 0)
	]), r, 10)
	k.pop()


static func _becher(k: MeshKit, p: Vector3, c: Color, seite: float) -> void:
	k.push(p)
	k.mat(c, 0.16, 0.47).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.067, 0), Vector2(0.078, 0.012),
		Vector2(0.085, 0.135), Vector2(0.082, 0.15),
		Vector2(0.032, 0.15), Vector2(0.028, 0.056), Vector2(0, 0.056)
	]), 12)
	_rohr(k, c, PackedVector3Array([
		Vector3(0.057 * seite, 0.117, 0),
		Vector3(0.121 * seite, 0.113, 0),
		Vector3(0.136 * seite, 0.082, 0),
		Vector3(0.12 * seite, 0.042, 0),
		Vector3(0.055 * seite, 0.038, 0)
	]), 0.03)
	k.pop()


static func _foto(k: MeshKit, p: Vector3, c: Color, winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_box(k, MILCH, Vector3.ZERO, Vector3(0.19, 0.215, 0.055), 0.008, 0.0)
	_box(k, c, Vector3(0, 0.013, -0.009), Vector3(0.156, 0.148, 0.052), 0.005, 0.0)
	_box(k, OCKER, Vector3(0.015, 0.096, -0.014), Vector3(0.074, 0.052, 0.054), 0.005, 0.0)
	k.pop()


# Zwei Schlafnischen mit unterschiedlich weit zugezogenen Stoffbahnen.
static func _koje(k: MeshKit) -> void:
	_box(k, GRAU, Vector3(0, 0.95, 0.438), Vector3(2.192, 1.892, 0.116), 0.025)
	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(s * 1.04, 0.95, 0), Vector3(0.12, 1.896, 0.99), 0.024)
		_box(k, DUNKEL, Vector3(s * 1.02, 0.067, -0.008), Vector3(0.15, 0.134, 0.966), 0.015)
	for y: float in [0.105, 0.99, 1.84]:
		_box(k, STAHL, Vector3(0, y, 0), Vector3(2.12, 0.12, 1.0), 0.022)
		_box(k, CREME, Vector3(0, y + 0.004, -0.452), Vector3(1.95, 0.083, 0.086), 0.012)
	for i: int in 2:
		var y := 0.16 + i * 0.885
		_box(k, MILCH, Vector3(0, y + 0.061, 0.005), Vector3(1.97, 0.145, 0.79), 0.055, 0.0)
		var decke := STOFF if i == 0 else BLAU
		_box(k, decke, Vector3(0.25, y + 0.159, 0.002), Vector3(1.405, 0.115, 0.765), 0.045, 0.0)
		_box(k, decke, Vector3(0.26, y + 0.105, -0.358), Vector3(1.38, 0.206, 0.093), 0.039, 0.0)
		_box(k, GRAU, Vector3(-0.385, y + 0.187, -0.005), Vector3(0.185, 0.113, 0.762), 0.044, 0.0)
		for j: int in 3:
			_ei(k, decke, Vector3(-0.12 + j * 0.34, y + 0.207, 0.01), Vector3(0.205, 0.042, 0.348), 10, 4)
		_ei(k, CREME, Vector3(-0.727, y + 0.181, 0.008), Vector3(0.255, 0.12, 0.34))
		_achse(k, ALU, Vector3(-1.01, y + 0.695, -0.437), Vector3(1.01, y + 0.695, -0.437), 0.033)
		var count := 5 if i == 0 else 8
		for j: int in count:
			var x := 0.934 - j * 0.087
			var h := 0.585 + 0.022 * sin(j * 1.7)
			var z := -0.443 + 0.014 * cos(j * PI)
			_box(k, BLAU if j % 2 == 0 else STAHL, Vector3(x, y + 0.69 - h * 0.5, z), Vector3(0.115, h, 0.082), 0.034, 0.0)
			_box(k, OCKER, Vector3(x, y + 0.672, z), Vector3(0.067, 0.092, 0.085), 0.014)
		_foto(k, Vector3(-0.75, y + 0.475, 0.362), ROT if i == 0 else BLAU, -7.0)
		_foto(k, Vector3(-0.516, y + 0.505, 0.359), STOFF if i == 0 else OCKER, 5.0)
		_box(k, ORANGE, Vector3(-0.883, y + 0.006, -0.451), Vector3(0.135, 0.073, 0.085), 0.013)
	_rohr(k, STAHL, PackedVector3Array([
		Vector3(-0.93, 0.12, -0.44), Vector3(-0.93, 1.02, -0.45),
		Vector3(-0.9, 1.12, -0.438)
	]), 0.036)
	for y: float in [0.36, 0.63, 0.9]:
		_achse(k, STAHL, Vector3(-1.01, y, -0.447), Vector3(-0.727, y, -0.447), 0.039)
	_box(k, STAHL, Vector3(-0.742, 0.565, -0.445), Vector3(0.074, 0.91, 0.078), 0.019)


static func _dose(k: MeshKit, p: Vector3, c: Color, h: float) -> void:
	k.push(p)
	_rund(k, c, Vector3(0, h * 0.5, 0), 0.106, h, 12, 0.111)
	_rund(k, ALU, Vector3(0, h - 0.018, 0), 0.117, 0.055)
	_rund(k, OCKER, Vector3(0, 0.04, 0), 0.112, 0.058)
	_box(k, PAPIER, Vector3(0, h * 0.54, -0.085), Vector3(0.123, 0.088, 0.055), 0.009, 0.0)
	k.pop()


static func _kueche(k: MeshKit) -> void:
	_box(k, GRAU, Vector3(0, 1, 0.34), Vector3(2.6, 2, 0.12), 0.025)
	_box(k, DUNKEL, Vector3(0, 0.075, 0.025), Vector3(2.48, 0.15, 0.69), 0.023)
	_box(k, STAHL, Vector3(0, 0.485, 0.035), Vector3(2.57, 0.77, 0.7), 0.03)
	_box(k, ALU, Vector3(0, 0.875, 0), Vector3(2.6, 0.12, 0.8), 0.025)
	for i: int in 4:
		var x := -0.9525 + i * 0.635
		_box(k, CREME if i != 2 else GRAU, Vector3(x, 0.485, -0.31), Vector3(0.608, 0.661, 0.105), 0.023)
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(x - 0.125, 0.704, -0.34), Vector3(x - 0.125, 0.704, -0.365),
			Vector3(x + 0.125, 0.704, -0.365), Vector3(x + 0.125, 0.704, -0.34)
		]), 0.031)
		_box(k, DUNKEL, Vector3(x, 0.225, -0.339), Vector3(0.34, 0.063, 0.06), 0.012)
	_box(k, STAHL, Vector3(0, 1.604, 0.143), Vector3(2.56, 0.091, 0.475), 0.016)
	_box(k, STAHL, Vector3(0, 1.955, 0.169), Vector3(2.57, 0.09, 0.45), 0.016)
	for x: float in [-1.216, 0.0, 1.216]:
		_box(k, CREME, Vector3(x, 1.78, 0.153), Vector3(0.12, 0.354, 0.445), 0.014)
	for i: int in 4:
		_dose(k, Vector3(-1.01 + i * 0.263, 1.642, 0.127), STOFF if i % 2 == 0 else CREME, 0.23 if i != 2 else 0.19)
	for i: int in 3:
		_dose(k, Vector3(0.216 + i * 0.31, 1.642, 0.126), OCKER if i == 1 else GRAU, 0.237)
	# Wasserkocher mit dickem Ausguss und hochgezogenem Buegel.
	k.push(Vector3(-0.921, 0.93, -0.043))
	_rund(k, GUMMI, Vector3(0, 0.036, 0), 0.204, 0.072, 16)
	k.mat(CREME, 0.36, 0.43).lathe(PackedVector2Array([
		Vector2(0, 0.059), Vector2(0.156, 0.059), Vector2(0.187, 0.093),
		Vector2(0.194, 0.205), Vector2(0.163, 0.292), Vector2(0.125, 0.328),
		Vector2(0, 0.328)
	]), 16)
	_rund(k, STAHL, Vector3(0, 0.327, 0), 0.133, 0.052)
	_rund(k, GUMMI, Vector3(0, 0.366, 0), 0.052, 0.067)
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(-0.14, 0.11, 0), Vector3(-0.243, 0.137, 0),
		Vector3(-0.268, 0.26, 0), Vector3(-0.202, 0.323, 0),
		Vector3(-0.111, 0.31, 0)
	]), 0.038)
	_achse(k, ALU, Vector3(0.119, 0.148, 0), Vector3(0.266, 0.297, 0), 0.082, 12, 0.053)
	_front(k, OCKER, Vector3(0, 0.158, -0.168), 0.055, 0.064)
	k.pop()
	# Abtropfwanne mit geschlossener Rueckwand und einzelnen Rippen.
	_box(k, DUNKEL, Vector3(0.659, 0.952, -0.036), Vector3(0.983, 0.065, 0.56), 0.024)
	k.push(Vector3(0.659, 0.989, -0.036), Vector3(90, 0, 0))
	_rahmen(k, ALU, Vector3.ZERO, 1.035, 0.614, 0.061, 0.089)
	k.pop()
	for i: int in 6:
		_box(k, STAHL, Vector3(0.314 + i * 0.137, 0.989, -0.036), Vector3(0.055, 0.06, 0.434), 0.018)
	_rohr(k, ALU, PackedVector3Array([
		Vector3(0.744, 0.934, 0.237), Vector3(0.744, 1.276, 0.237),
		Vector3(0.744, 1.322, 0.183), Vector3(0.744, 1.322, 0.005),
		Vector3(0.744, 1.245, -0.03)
	]), 0.035, 10)
	_achse(k, STAHL, Vector3(-0.52, 1.493, 0.205), Vector3(0.485, 1.493, 0.205), 0.035)
	for x: float in [-0.46, -0.145, 0.17]:
		_box(k, ORANGE, Vector3(x, 1.49, 0.221), Vector3(0.08, 0.145, 0.175), 0.018)
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(x, 1.519, 0.18), Vector3(x, 1.292, 0.18),
			Vector3(x, 1.272, 0.032), Vector3(x, 1.305, -0.015)
		]), 0.032)
		_becher(k, Vector3(x, 1.287, 0.071), CREME if x < 0 else ROT, 1.0)
	_becher(k, Vector3(-0.313, 0.93, -0.173), STOFF, -1.0)


static func _tisch(k: MeshKit) -> void:
	_box(k, STAHL, Vector3(0, 0.582, 0), Vector3(1.8, 0.102, 1.1), 0.027)
	_box(k, CREME, Vector3(0, 0.626, 0), Vector3(1.765, 0.065, 1.065), 0.02)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.658
		_box(k, DUNKEL, Vector3(x, 0.514, 0), Vector3(0.15, 0.115, 0.868), 0.021)
		for z: float in [-0.386, 0.386]:
			_achse(k, STAHL, Vector3(x - s * 0.086, 0.045, z), Vector3(x, 0.54, z), 0.048)
			_rund(k, GUMMI, Vector3(x - s * 0.086, 0.04, z), 0.079, 0.08)
			_achse(k, ORANGE, Vector3(x - 0.09, 0.505, z), Vector3(x + 0.09, 0.505, z), 0.064)
			_achse(k, ALU, Vector3(x - s * 0.052, 0.211, z), Vector3(x - s * 0.333, 0.531, z), 0.032)
		_achse(k, STAHL, Vector3(x - s * 0.067, 0.144, -0.392), Vector3(x - s * 0.067, 0.144, 0.392), 0.039)
	_box(k, ROST, Vector3(0, 0.673, 0), Vector3(0.876, 0.066, 0.876), 0.019)
	for ix: int in 6:
		for iz: int in 6:
			var x := (ix - 2.5) * 0.13
			var z := (iz - 2.5) * 0.13
			_box(k, PAPIER if (ix + iz) % 2 == 0 else STOFF, Vector3(x, 0.689, z), Vector3(0.128, 0.051, 0.128), 0.004, 0.04)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.293, 0.293]:
			_box(k, ORANGE, Vector3(s * 0.45, 0.672, z), Vector3(0.114, 0.126, 0.09), 0.014)
			_front(k, DUNKEL, Vector3(s * 0.458, 0.669, z - 0.034), 0.034, 0.056, 8)
	var felder: Array[Vector2i] = [
		Vector2i(0, 1), Vector2i(2, 1), Vector2i(3, 2), Vector2i(5, 0),
		Vector2i(1, 4), Vector2i(2, 3), Vector2i(4, 3), Vector2i(5, 4)
	]
	for i: int in felder.size():
		var f := felder[i]
		var p := Vector3((f.x - 2.5) * 0.13, 0.736, (f.y - 2.5) * 0.13)
		_rund(k, ROT if i < 4 else BLAU, p, 0.048, 0.064, 10, 0.039)
	_becher(k, Vector3(-0.687, 0.65, -0.218), CREME, -1.0)
	_becher(k, Vector3(0.689, 0.65, 0.245), OCKER, 1.0)


static func _bank(k: MeshKit) -> void:
	_box(k, STAHL, Vector3(0, 0.221, 0), Vector3(1.55, 0.388, 0.567), 0.035)
	_box(k, GRAU, Vector3(0, 0.231, -0.255), Vector3(1.447, 0.293, 0.073), 0.016)
	_box(k, DUNKEL, Vector3(0, 0.388, 0), Vector3(1.6, 0.095, 0.6), 0.019)
	for s: float in [-1.0, 1.0]:
		_box(k, ROST, Vector3(s * 0.727, 0.208, 0), Vector3(0.112, 0.416, 0.595), 0.023)
		_box(k, STAHL, Vector3(s * 0.69, 0.622, 0.236), Vector3(0.095, 0.546, 0.117), 0.016)
		_box(k, ORANGE, Vector3(s * 0.498, 0.324, -0.264), Vector3(0.111, 0.164, 0.071), 0.015)
		_front(k, DUNKEL, Vector3(s * 0.498, 0.323, -0.269), 0.041, 0.061, 8)
		for z: float in [-0.219, 0.219]:
			_box(k, GUMMI, Vector3(s * 0.669, 0.042, z), Vector3(0.188, 0.084, 0.145), 0.024)
		_achse(k, STAHL, Vector3(s * 0.565, 0.11, -0.263), Vector3(s * 0.244, 0.344, -0.263), 0.035)
		_achse(k, STAHL, Vector3(s * 0.244, 0.11, -0.265), Vector3(s * 0.565, 0.344, -0.265), 0.035)
	_box(k, CREME, Vector3(0, 0.217, -0.265), Vector3(0.369, 0.163, 0.069), 0.012)
	for i: int in 3:
		var x := (i - 1) * 0.503
		var c := STOFF if i != 1 else GRAU
		_box(k, DUNKEL, Vector3(x, 0.447, -0.047), Vector3(0.503, 0.084, 0.497), 0.032, 0.0)
		_box(k, c, Vector3(x, 0.495, -0.048), Vector3(0.498, 0.141, 0.493), 0.058, 0.0)
		_ei(k, c, Vector3(x, 0.548, -0.042), Vector3(0.247, 0.045, 0.236), 12, 4)
		_box(k, c, Vector3(x, 0.731, 0.197), Vector3(0.503, 0.32, 0.168), 0.062, 0.0)
		_box(k, DUNKEL, Vector3(x, 0.884, 0.208), Vector3(0.49, 0.032 + 0.02, 0.136), 0.022, 0.0)
		_front(k, OCKER, Vector3(x, 0.728, 0.135), 0.036, 0.055, 10)
	_box(k, STAHL, Vector3(0, 0.735, 0.257), Vector3(1.493, 0.233, 0.085), 0.018)
	_box(k, ROT, Vector3(0.55, 0.512, -0.263), Vector3(0.166, 0.089, 0.065), 0.019, 0.0)


static func _schirm(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_box(k, STAHL, Vector3(0, 0, 0.056), Vector3(0.643, 0.48, 0.32), 0.058)
	_rahmen(k, CREME, Vector3(0, 0, -0.103), 0.623, 0.451, 0.065, 0.115)
	_rahmen(k, GUMMI, Vector3(0, 0, -0.112), 0.517, 0.352, 0.052, 0.091)
	k.mat(GLAS, 0.1, 0.24, 0.29).push(Vector3(0, 0, -0.115))
	k.ellipsoid(Vector3(0.24, 0.157, 0.066), 16, 8).pop()
	for i: int in 5:
		var x := -0.132 + i * 0.066
		var h := 0.058 + 0.068 * absf(sin(i * 1.87 + 0.3))
		k.mat(Color("91c88b"), 0.03, 0.32, 0.67)
		k.box(Vector3(0.052, h, 0.057), 0.007, Vector3(x, -0.051 + h * 0.5, -0.148 + 0.016 * absf(x / 0.132)))
	k.pop()


static func _pult(k: MeshKit) -> void:
	_box(k, DUNKEL, Vector3(0, 0.075, 0.035), Vector3(1.55, 0.15, 0.785), 0.026)
	_box(k, STAHL, Vector3(0, 0.424, 0.06), Vector3(1.49, 0.686, 0.708), 0.035)
	for s: float in [-1.0, 1.0]:
		_box(k, GRAU, Vector3(s * 0.361, 0.423, -0.287), Vector3(0.696, 0.55, 0.103), 0.025)
		for j: int in 4:
			_box(k, DUNKEL, Vector3(s * 0.361, 0.254 + j * 0.078, -0.32), Vector3(0.481, 0.052, 0.061), 0.011)
		_box(k, ORANGE, Vector3(s * 0.646, 0.614, -0.32), Vector3(0.076, 0.125, 0.067), 0.014)
	_box(k, CREME, Vector3(0, 0.777, 0), Vector3(1.6, 0.15, 0.9), 0.037)
	_box(k, STAHL, Vector3(0, 1.103, 0.282), Vector3(1.527, 0.594, 0.336), 0.042)
	_schirm(k, Vector3(-0.372, 1.13, 0.111))
	_schirm(k, Vector3(0.372, 1.13, 0.111))
	_box(k, DUNKEL, Vector3(0, 1.354, 0.18), Vector3(1.53, 0.092, 0.525), 0.019)
	k.push(Vector3(0, 0.854, -0.235), Vector3(-10, 0, 0))
	_box(k, STAHL, Vector3.ZERO, Vector3(1.5, 0.088, 0.386), 0.019)
	for i: int in 5:
		var x := -0.61 + i * 0.143
		_rund(k, GUMMI, Vector3(x, 0.058, -0.053), 0.057, 0.065, 12)
		_rund(k, OCKER if i == 3 else ALU, Vector3(x, 0.096, -0.053), 0.046, 0.062, 10)
		_box(k, CREME, Vector3(x, 0.056, 0.087), Vector3(0.094, 0.055, 0.067), 0.009)
	for i: int in 4:
		var x := 0.154 + i * 0.137
		_box(k, GUMMI, Vector3(x, 0.04, -0.005), Vector3(0.081, 0.067, 0.254), 0.013)
		_box(k, ORANGE if i == 0 else GRAU, Vector3(x, 0.084, -0.079 + i * 0.047), Vector3(0.111, 0.06, 0.083), 0.013)
	k.pop()
	for i: int in 2:
		k.push(Vector3(0.534 - i * 0.208, 1.003 + i * 0.043, -0.058), Vector3(0, 0, -8 + i * 14))
		_box(k, PAPIER if i == 0 else MILCH, Vector3.ZERO, Vector3(0.184, 0.187, 0.053), 0.008, 0.0)
		_box(k, OCKER, Vector3(0, 0.081, -0.015), Vector3(0.08, 0.052, 0.055), 0.006, 0.0)
		k.pop()


# Unregelmaessige geschlossene Gesteinskoerper mit facettierten Schichten.
static func _fels(k: MeshKit, rad: Vector3, seed_nr: int, n: int, lagen: int, erz: bool) -> void:
	var punkte := PackedVector3Array()
	var ind := PackedInt32Array()
	var farben := PackedColorArray()
	var palette: Array[Color] = [
		Color("77766b"), Color("8c8270"), Color("676e6a"),
		Color("898a7e"), Color("a0947d"), Color("6b6259")
	]
	punkte.push_back(Vector3(0, -rad.y, 0))
	farben.push_back(palette[seed_nr % palette.size()])
	for j: int in range(1, lagen):
		var f := float(j) / lagen
		var t := PI * f
		for i: int in n:
			var a := TAU * i / n
			var phase := seed_nr * 1.31
			var wobble := 0.904 + 0.057 * sin(a * 3.0 + phase + j * 0.71) + 0.035 * cos(a * 5.0 - j * 0.84)
			var rr := pow(sin(t), 0.73) * wobble
			var yy := -cos(t) + sin(t) * 0.042 * sin(a * 4.0 + j + phase)
			var v := Vector3(cos(a) * rr, yy, sin(a) * rr)
			if j == lagen / 2 and i % maxi(1, n / 4) == 0:
				v = Vector3(cos(a), 0, sin(a))
			punkte.push_back(v * rad)
			var c := palette[(seed_nr + j + int(1.5 + sin(a * 3.0 + j))) % palette.size()]
			if erz:
				var ader := 0.48 + 0.105 * sin(a * 2.0 + 0.3) + 0.045 * cos(a * 5.0)
				if absf(f - ader) < 0.049 or (i == 3 and j > lagen / 2 and j < lagen - 2):
					c = GOLD if (i + j) % 3 != 0 else Color("f0cc75")
			farben.push_back(c)
	var oben := punkte.size()
	punkte.push_back(Vector3(0, rad.y, 0))
	farben.push_back(palette[(seed_nr + 2) % palette.size()])
	for i: int in n:
		var q := (i + 1) % n
		ind.append_array(PackedInt32Array([0, 1 + q, 1 + i]))
		for j: int in range(lagen - 2):
			var a := 1 + j * n + i
			var b := 1 + j * n + q
			ind.append_array(PackedInt32Array([a, b, b + n, a, b + n, a + n]))
		var last := 1 + (lagen - 2) * n
		ind.append_array(PackedInt32Array([last + i, last + q, oben]))
	k.mat(GRAU, 0.32 if erz else 0.08, 0.84).raw(punkte, ind, 23.0, farben)


static func _regal(k: MeshKit) -> void:
	_box(k, GRAU, Vector3(0, 1, 0.188), Vector3(1.792, 1.992, 0.116), 0.018)
	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(s * 0.84, 1, 0), Vector3(0.12, 2, 0.5), 0.017)
		_box(k, DUNKEL, Vector3(s * 0.822, 0.078, 0), Vector3(0.146, 0.144, 0.494), 0.023)
	for j: int in 5:
		var y := 0.06 + j * 0.47
		_box(k, STAHL, Vector3(0, y, 0), Vector3(1.77, 0.116, 0.49), 0.016)
		_box(k, ALU, Vector3(0, y + 0.015, -0.208), Vector3(1.556, 0.077, 0.082), 0.011)
	for j: int in 4:
		var y := 0.12 + j * 0.47
		for x: float in [-0.268, 0.268]:
			_box(k, GRAU, Vector3(x, y + 0.175, 0.014), Vector3(0.12, 0.37, 0.414), 0.012)
		for i: int in 3:
			var x := (i - 1) * 0.541
			var nr := j * 3 + i
			_box(k, ROST if nr == 7 else DUNKEL, Vector3(x, y + 0.024, -0.023), Vector3(0.396, 0.06, 0.373), 0.014)
			var ry := 0.102 + 0.026 * sin(nr * 1.71)
			var rx := 0.159 + 0.021 * cos(nr * 2.14)
			k.push(Vector3(x, y + 0.04 + ry, -0.035))
			_fels(k, Vector3(rx, ry, 0.143), nr, 8, 5, nr == 5 or nr == 9)
			k.pop()
			_box(k, PAPIER if nr != 5 else OCKER, Vector3(x, y + 0.023, -0.217), Vector3(0.174, 0.079, 0.06), 0.009, 0.0)
			_box(k, ORANGE if nr == 9 else STAHL, Vector3(x + 0.125, y + 0.047, -0.202), Vector3(0.065, 0.11, 0.068), 0.012)


static func _spindtuer(k: MeshKit, c: Color) -> void:
	_box(k, c, Vector3(0, 0, 0), Vector3(0.414, 1.792, 0.083), 0.021)
	for y: float in [-0.681, 0.575]:
		for i: int in 3:
			_box(k, DUNKEL, Vector3(0, y + i * 0.077, -0.025), Vector3(0.249, 0.052, 0.055), 0.012)
	_box(k, CREME, Vector3(0, 0.348, -0.028), Vector3(0.242, 0.138, 0.056), 0.011)
	_box(k, OCKER, Vector3(-0.031, 0.347, -0.038), Vector3(0.127, 0.075, 0.056), 0.007)
	_box(k, STAHL, Vector3(0.135, -0.014, -0.048), Vector3(0.081, 0.257, 0.083), 0.018)
	_front(k, GUMMI, Vector3(0.135, 0.057, -0.078), 0.037, 0.056, 10)
	for y: float in [-0.733, 0.733]:
		_rund(k, ROST, Vector3(-0.184, y, 0), 0.036, 0.161, 10)


static func _spind(k: MeshKit) -> void:
	_box(k, STAHL, Vector3(0, 1, 0.238), Vector3(0.892, 1.992, 0.116), 0.02)
	for x: float in [-0.39, 0, 0.39]:
		_box(k, STAHL, Vector3(x, 1, 0.064), Vector3(0.12, 1.956, 0.442), 0.015)
	for y: float in [0.06, 1.94]:
		_box(k, DUNKEL, Vector3(0, y, 0.043), Vector3(0.896, 0.12, 0.514), 0.019)
	k.push(Vector3(-0.22, 1, -0.19))
	_spindtuer(k, CREME)
	k.pop()
	# Die zweite Tuer steht nach innen zurueckgeschlagen im rechten Fach.
	k.push(Vector3(0.351, 1, -0.05), Vector3(0, -83, 0))
	_spindtuer(k, GRAU)
	_foto(k, Vector3(-0.018, 0.203, 0.043), BLAU, -8.0)
	k.pop()
	for y: float in [0.435, 1.546]:
		_box(k, GRAU, Vector3(0.207, y, 0.015), Vector3(0.346, 0.091, 0.372), 0.014)
	for i: int in 3:
		_box(k, STOFF if i != 1 else OCKER, Vector3(0.192, 0.17 + i * 0.082, -0.008), Vector3(0.24, 0.097, 0.299), 0.033, 0.0)
	_achse(k, ALU, Vector3(0.025, 1.423, 0.047), Vector3(0.369, 1.423, 0.047), 0.031)
	_rohr(k, OCKER, PackedVector3Array([
		Vector3(0.196, 1.426, 0.049), Vector3(0.196, 1.341, 0.049),
		Vector3(0.114, 1.255, 0.049), Vector3(0.28, 1.255, 0.049),
		Vector3(0.195, 1.341, 0.049)
	]), 0.03)
	_box(k, BLAU, Vector3(0.186, 0.97, 0.054), Vector3(0.21, 0.626, 0.165), 0.052, 0.0)
	_box(k, STOFF, Vector3(0.148, 0.935, -0.039), Vector3(0.116, 0.546, 0.083), 0.031, 0.0)
	_box(k, OCKER, Vector3(0.212, 1.163, -0.04), Vector3(0.139, 0.098, 0.062), 0.013, 0.0)
	_dose(k, Vector3(0.19, 1.586, 0.005), CREME, 0.251)


static func _anzugstaender(k: MeshKit) -> void:
	_box(k, DUNKEL, Vector3(0, 0.057, 0), Vector3(0.9, 0.114, 0.7), 0.029)
	_box(k, STAHL, Vector3(0, 0.105, 0.108), Vector3(0.754, 0.089, 0.401), 0.02)
	_achse(k, STAHL, Vector3(0, 0.084, 0.26), Vector3(0, 1.816, 0.26), 0.059)
	_achse(k, STAHL, Vector3(-0.369, 1.401, 0.24), Vector3(0.369, 1.401, 0.24), 0.05)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.137
		_box(k, GUMMI, Vector3(x, 0.175, -0.094), Vector3(0.236, 0.128, 0.405), 0.041)
		_box(k, GRAU, Vector3(x, 0.258, -0.077), Vector3(0.222, 0.188, 0.357), 0.06, 0.06)
		_achse(k, CREME, Vector3(x, 0.267, -0.026), Vector3(x * 0.92, 0.858, 0.006), 0.108, 12, 0.128)
		for j: int in 3:
			_rund(k, GRAU, Vector3(x, 0.481 + j * 0.067, -0.013), 0.119, 0.066, 12)
		_box(k, STAHL, Vector3(x, 0.563, -0.105), Vector3(0.157, 0.197, 0.092), 0.034)
		_rund(k, OCKER, Vector3(x, 0.343, -0.021), 0.117, 0.071)
		_ei(k, CREME, Vector3(s * 0.277, 1.329, 0.003), Vector3(0.135, 0.169, 0.157))
		_achse(k, GRAU, Vector3(s * 0.3, 1.333, 0), Vector3(s * 0.348, 1.036, -0.026), 0.111, 12, 0.091)
		_achse(k, CREME, Vector3(s * 0.348, 1.063, -0.026), Vector3(s * 0.333, 0.802, -0.098), 0.094, 12, 0.082)
		for j: int in 2:
			_rund(k, DUNKEL, Vector3(s * 0.347, 1.015 + j * 0.063, -0.032), 0.101, 0.065, 10)
		_rund(k, OCKER, Vector3(s * 0.333, 0.829, -0.091), 0.092, 0.069, 10)
		_ei(k, GUMMI, Vector3(s * 0.327, 0.737, -0.116), Vector3(0.088, 0.126, 0.103), 10, 6)
		_ei(k, GRAU, Vector3(s * 0.275, 0.759, -0.171), Vector3(0.047, 0.07, 0.047), 8, 4)
	_box(k, STAHL, Vector3(0, 1.145, 0.182), Vector3(0.47, 0.579, 0.253), 0.046)
	_box(k, CREME, Vector3(0, 1.117, -0.007), Vector3(0.501, 0.659, 0.407), 0.102, 0.03)
	_ei(k, GRAU, Vector3(0, 0.879, -0.008), Vector3(0.26, 0.194, 0.207))
	_box(k, DUNKEL, Vector3(0, 0.933, -0.004), Vector3(0.535, 0.108, 0.423), 0.032)
	_box(k, ORANGE, Vector3(0, 0.937, -0.213), Vector3(0.149, 0.106, 0.066), 0.017)
	_box(k, STAHL, Vector3(0, 1.237, -0.206), Vector3(0.319, 0.247, 0.101), 0.027)
	for x: float in [-0.088, 0.088]:
		_front(k, GUMMI, Vector3(x, 1.245, -0.255), 0.056, 0.073)
		_front(k, ALU, Vector3(x, 1.245, -0.288), 0.039, 0.056, 10)
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(0.085, 1.242, -0.291), Vector3(0.193, 1.175, -0.31),
		Vector3(0.233, 1.016, -0.302), Vector3(0.248, 0.932, -0.207),
		Vector3(0.239, 0.959, 0.119)
	]), 0.034, 10)
	_rund(k, STAHL, Vector3(0, 1.469, 0), 0.204, 0.106, 16)
	_ei(k, CREME, Vector3(0, 1.675, 0.003), Vector3(0.219, 0.225, 0.221), 16, 8)
	_ei(k, GUMMI, Vector3(0, 1.677, -0.113), Vector3(0.199, 0.166, 0.138), 16, 8)
	k.mat(Color("b48e49"), 0.74, 0.25).push(Vector3(0, 1.679, -0.139))
	k.ellipsoid(Vector3(0.182, 0.145, 0.13), 16, 8).pop()


static func _ofen(k: MeshKit) -> void:
	for x: float in [-0.272, 0.272]:
		for z: float in [-0.231, 0.231]:
			_achse(k, STAHL, Vector3(x, 0.034, z), Vector3(x * 0.78, 0.385, z * 0.78), 0.06, 10)
			_rund(k, ROST, Vector3(x, 0.04, z), 0.087, 0.08, 10)
	k.mat(GRAU, 0.58, 0.67).lathe(PackedVector2Array([
		Vector2(0, 0.191), Vector2(0.177, 0.191), Vector2(0.265, 0.229),
		Vector2(0.332, 0.323), Vector2(0.351, 0.423), Vector2(0.351, 0.849),
		Vector2(0.332, 0.947), Vector2(0.258, 1.019), Vector2(0.154, 1.057),
		Vector2(0, 1.057)
	]), 20)
	for y: float in [0.362, 0.874]:
		_rund(k, ROST, Vector3(0, y, 0), 0.365, 0.077, 20)
		for s: float in [-1.0, 1.0]:
			_box(k, STAHL, Vector3(s * 0.363, y, 0), Vector3(0.135, 0.093, 0.155), 0.016)
			_achse(k, ALU, Vector3(s * 0.387, y, 0), Vector3(s * 0.45, y, 0), 0.046, 8)
	_front(k, DUNKEL, Vector3(0, 0.625, -0.293), 0.253, 0.143, 20)
	_front(k, ROST, Vector3(0, 0.625, -0.347), 0.221, 0.088, 20)
	_front(k, GUMMI, Vector3(0, 0.625, -0.369), 0.165, 0.06, 16)
	k.mat(Color("bc7140"), 0.12, 0.44, 0.33)
	k.push_dir(Vector3(0, 0.625, -0.374), Vector3.FORWARD).cyl(0.128, 0.051, 16, 0.005).pop()
	for i: int in 3:
		_box(k, DUNKEL, Vector3(0, 0.553 + i * 0.073, -0.374), Vector3(0.27, 0.052, 0.057), 0.009)
	_box(k, ORANGE, Vector3(0.237, 0.625, -0.337), Vector3(0.143, 0.088, 0.121), 0.017)
	_box(k, STAHL, Vector3(-0.216, 0.627, -0.318), Vector3(0.086, 0.295, 0.108), 0.016)
	_rund(k, DUNKEL, Vector3(0, 1.066, 0.054), 0.174, 0.14, 16)
	_rohr(k, STAHL, PackedVector3Array([
		Vector3(0, 1.038, 0.054), Vector3(0, 1.208, 0.054),
		Vector3(0.035, 1.279, 0.087), Vector3(0.166, 1.338, 0.177),
		Vector3(0.204, 1.413, 0.195), Vector3(0.204, 1.509, 0.195)
	]), 0.104, 16)
	k.push(Vector3(0.204, 1.464, 0.195))
	k.mat(ROST, 0.54, 0.71).lathe(PackedVector2Array([
		Vector2(0.113, 0), Vector2(0.113, 0.071), Vector2(0.137, 0.084),
		Vector2(0.137, 0.136), Vector2(0.063, 0.136), Vector2(0.063, 0),
		Vector2(0.113, 0)
	]), 16)
	k.pop()
	_rohr(k, OCKER, PackedVector3Array([
		Vector3(-0.269, 0.856, 0.125), Vector3(-0.37, 0.961, 0.145),
		Vector3(-0.375, 1.064, 0.129), Vector3(-0.283, 1.109, 0.077),
		Vector3(-0.113, 1.058, 0.058)
	]), 0.034)


static func _laterne(k: MeshKit) -> void:
	_rund(k, GUMMI, Vector3(0, 0.034, 0), 0.17, 0.068, 16)
	_rund(k, STAHL, Vector3(0, 0.085, 0), 0.2, 0.082, 16, 0.181)
	k.mat(Color("ffce83"), 0.06, 0.27, 0.91).lathe(PackedVector2Array([
		Vector2(0, 0.106), Vector2(0.124, 0.106), Vector2(0.148, 0.145),
		Vector2(0.151, 0.311), Vector2(0.131, 0.365), Vector2(0, 0.365)
	]), 16)
	for i: int in 6:
		var a := TAU * i / 6
		var v := Vector3(cos(a), 0, sin(a)) * 0.162
		_achse(k, STAHL, v + Vector3.UP * 0.082, v + Vector3.UP * 0.382, 0.031, 8)
	_rund(k, OCKER, Vector3(0, 0.378, 0), 0.19, 0.077, 16, 0.161)
	_rund(k, STAHL, Vector3(0, 0.427, 0), 0.145, 0.079, 16, 0.086)
	_rund(k, DUNKEL, Vector3(0, 0.469, 0), 0.078, 0.077, 12)
	k.mat(ROST, 0.64, 0.58).push(Vector3(0, 0.514, 0), Vector3(90, 0, 0))
	k.torus(0.055, 0.031, 16, 8).pop()
	_front(k, ORANGE, Vector3(0, 0.08, -0.166), 0.039, 0.065, 10)


# Die Kernbohrungen haben gemeinsame, schraeg verlaufende Schichtgrenzen.
# Pro Mantelfeld werden vier Eckpunkte mit eigener Gesteinsfarbe gesetzt.
static func _kern(k: MeshKit, eis: bool) -> void:
	var n := 16
	var m := 22
	var stein: Array[Color] = [
		Color("877e6c"), Color("a49b88"), Color("706c64"), Color("b7aa91"),
		Color("8d8270"), Color("645e58"), Color("9a8b72"), Color("777970")
	]
	var frost: Array[Color] = [
		Color("8eb9c9"), Color("b8d5dc"), Color("6c9eb6"), Color("a5c9d6"),
		Color("d2e3df"), Color("759cb1"), Color("91b7c8"), Color("b2cfd6")
	]
	var ringe: Array[PackedVector3Array] = []
	for j: int in range(m + 1):
		var ring := PackedVector3Array()
		for i: int in n:
			var a := TAU * i / n
			var z := -0.45 + 0.9 * j / m
			if j > 0 and j < m:
				z += 0.016 * cos(a + j * 0.16) + 0.004 * sin(a * 3.0 + j * 0.61)
			var r := 0.089 + 0.001 * cos(a * 4.0)
			if j == 0 or j == m:
				r -= 0.006
			ring.push_back(Vector3(r * cos(a), r * sin(a), z))
		ringe.push_back(ring)
	for j: int in m:
		for i: int in n:
			var q := (i + 1) % n
			var a := TAU * i / n
			var b := TAU * q / n
			var na := Vector3(cos(a), sin(a), 0)
			var nb := Vector3(cos(b), sin(b), 0)
			var index := (j + int(j / 3)) % 8
			var c := frost[index] if eis else stein[index]
			if eis and j >= 8 and j <= 12 and i >= 8 and i <= 12:
				var dist := Vector2(i - 10, j - 10).length()
				if dist < 2.35:
					c = Color("456c81") if dist > 1.2 else Color("535d5c")
			if not eis and (j == 5 or j == 16):
				c = OCKER if i % 4 != 0 else Color("a17c49")
			k.mat(c, 0.09 if eis else 0.03, 0.27 if eis else 0.86)
			var v0 := k.vert(ringe[j][i], na)
			var v1 := k.vert(ringe[j][q], nb)
			var v2 := k.vert(ringe[j + 1][q], nb)
			var v3 := k.vert(ringe[j + 1][i], na)
			k.quad(v0, v1, v2, v3)
	for j: int in [0, m]:
		var normal := Vector3.FORWARD if j == 0 else Vector3.BACK
		var z := -0.45 if j == 0 else 0.45
		k.mat(frost[1] if eis else stein[2], 0.05, 0.37 if eis else 0.88)
		var mitte := k.vert(Vector3(0, 0, z), normal)
		for i: int in n:
			var a := k.vert(ringe[j][i], normal, 1.0)
			var b := k.vert(ringe[j][(i + 1) % n], normal, 1.0)
			k.tri(mitte, a, b)


static func _bohrkern(k: MeshKit) -> void:
	_kern(k, false)


static func _eiskern(k: MeshKit) -> void:
	_kern(k, true)


static func _erz(k: MeshKit) -> void:
	_fels(k, Vector3(0.25, 0.2, 0.225), 4, 24, 16, true)


static func _blatt(k: MeshKit, p: Vector3, richtung: Vector3, c: Color, breite: float) -> void:
	var l := richtung.length()
	k.mat(c, 0.0, 0.79).push_dir(p, richtung)
	k.extrude(PackedVector2Array([
		Vector2(-0.03, 0), Vector2(-breite, l * 0.39),
		Vector2(-breite * 0.87, l * 0.72), Vector2(-0.026, l),
		Vector2(0.025, l * 0.98), Vector2(breite, l * 0.56),
		Vector2(0.03, 0)
	]), 0.055, 0.008, 35.0).pop()


static func _topfpflanze(k: MeshKit) -> void:
	k.mat(ALU, 0.64, 0.61).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.115, 0), Vector2(0.128, 0.019),
		Vector2(0.128, 0.219), Vector2(0.137, 0.232), Vector2(0.137, 0.251),
		Vector2(0.077, 0.251), Vector2(0.077, 0.057), Vector2(0, 0.057)
	]), 16)
	_rund(k, ROST, Vector3(0, 0.029, 0), 0.134, 0.057, 16)
	_rund(k, STOFF, Vector3(0, 0.124, 0), 0.132, 0.108, 16)
	_rund(k, Color("655343"), Vector3(0, 0.147, 0), 0.085, 0.187, 16)
	_box(k, PAPIER, Vector3(0, 0.139, -0.108), Vector3(0.143, 0.101, 0.058), 0.012, 0.0)
	_rohr(k, Color("697b4a"), PackedVector3Array([
		Vector3(0, 0.197, 0), Vector3(0.009, 0.305, 0.008),
		Vector3(-0.018, 0.388, 0), Vector3(0.006, 0.468, 0.013)
	]), 0.031)
	var blattfarben: Array[Color] = [
		Color("73905f"), Color("829d6b"), Color("587d58"),
		Color("9a9e60"), Color("67885b"), Color("8d9f71")
	]
	for i: int in 6:
		var a := TAU * i / 6 + 0.19
		var y := 0.273 + (i % 3) * 0.037
		var ziel := Vector3(cos(a) * 0.136, 0.089 + (i % 2) * 0.061, sin(a) * 0.14)
		_blatt(k, Vector3(0, y, 0), ziel, blattfarben[i], 0.049)
	_blatt(k, Vector3(-0.012, 0.379, 0), Vector3(0.038, 0.166, 0.012), GRUEN, 0.045)
	_blatt(k, Vector3(-0.01, 0.354, 0), Vector3(-0.082, 0.136, -0.034), Color("9ba568"), 0.049)


static func _helm(k: MeshKit) -> void:
	_rund(k, GUMMI, Vector3(0, 0.033, 0.022), 0.163, 0.066, 16)
	_rund(k, STAHL, Vector3(0, 0.071, 0.022), 0.178, 0.065, 16)
	_ei(k, CREME, Vector3(0, 0.222, 0.039), Vector3(0.188, 0.178, 0.186), 20, 10)
	_ei(k, DUNKEL, Vector3(0, 0.22, -0.056), Vector3(0.19, 0.159, 0.146), 20, 8)
	k.mat(Color("c39b53"), 0.78, 0.21).push(Vector3(0, 0.218, -0.083))
	k.ellipsoid(Vector3(0.176, 0.144, 0.142), 20, 10).pop()
	for s: float in [-1.0, 1.0]:
		_achse(k, STAHL, Vector3(s * 0.146, 0.206, 0.012), Vector3(s * 0.2, 0.206, 0.012), 0.072)
		_achse(k, OCKER, Vector3(s * 0.155, 0.206, 0.012), Vector3(s * 0.201, 0.206, 0.012), 0.042, 8)
		_box(k, GRAU, Vector3(s * 0.117, 0.096, -0.087), Vector3(0.088, 0.092, 0.111), 0.026)
	_box(k, GUMMI, Vector3(0, 0.084, -0.139), Vector3(0.173, 0.075, 0.092), 0.02)
	_box(k, ALU, Vector3(0, 0.084, -0.164), Vector3(0.113, 0.056, 0.059), 0.012)
	_box(k, OCKER, Vector3(0.025, 0.362, 0.051), Vector3(0.082, 0.056, 0.165), 0.018)


static func _radio(k: MeshKit) -> void:
	_box(k, STAHL, Vector3(0, 0.103, 0.009), Vector3(0.4, 0.199, 0.182), 0.027)
	_box(k, CREME, Vector3(0, 0.107, -0.058), Vector3(0.376, 0.173, 0.078), 0.018)
	_front(k, GUMMI, Vector3(-0.089, 0.104, -0.069), 0.079, 0.061, 16)
	_front(k, GRAU, Vector3(-0.089, 0.104, -0.074), 0.069, 0.055, 16)
	for i: int in 3:
		_box(k, DUNKEL, Vector3(-0.089, 0.062 + i * 0.042, -0.077), Vector3(0.123 - absf(i - 1) * 0.024, 0.029 + 0.021, 0.055), 0.012)
	_box(k, DUNKEL, Vector3(0.09, 0.142, -0.074), Vector3(0.15, 0.069, 0.055), 0.012)
	k.mat(Color("a9bc8c"), 0.12, 0.37, 0.21)
	k.box(Vector3(0.124, 0.052, 0.055), 0.009, Vector3(0.09, 0.143, -0.078))
	for x: float in [0.055, 0.134]:
		_front(k, GUMMI, Vector3(x, 0.062, -0.078), 0.035, 0.062, 12)
		_front(k, OCKER if x > 0.1 else ALU, Vector3(x, 0.062, -0.083), 0.03, 0.058, 10)
	_griff(k, GUMMI, Vector3(-0.041, 0.183, 0.026), 0.179, 0.082, 0.03)
	_rund(k, ROST, Vector3(0.138, 0.199, 0.047), 0.043, 0.064, 10)
	_achse(k, ALU, Vector3(0.14, 0.212, 0.049), Vector3(0.026, 0.272, 0.062), 0.03, 8)
	_achse(k, ALU, Vector3(0.044, 0.263, 0.06), Vector3(-0.123, 0.267, 0.065), 0.03, 8)
	for s: float in [-1.0, 1.0]:
		_box(k, GUMMI, Vector3(s * 0.141, 0.027, 0.013), Vector3(0.081, 0.054, 0.141), 0.014)


static func _werkzeugkiste(k: MeshKit) -> void:
	_box(k, STAHL, Vector3(0, 0.115, 0), Vector3(0.584, 0.21, 0.286), 0.026)
	_box(k, DUNKEL, Vector3(0, 0.196, 0), Vector3(0.6, 0.065, 0.3), 0.013)
	_box(k, OCKER, Vector3(0, 0.228, 0), Vector3(0.594, 0.09, 0.294), 0.025)
	_box(k, ROST, Vector3(0, 0.043, 0), Vector3(0.596, 0.086, 0.296), 0.021)
	for s: float in [-1.0, 1.0]:
		_box(k, ALU, Vector3(s * 0.252, 0.129, 0), Vector3(0.073, 0.235, 0.299), 0.015)
		_box(k, ORANGE, Vector3(s * 0.163, 0.186, -0.125), Vector3(0.079, 0.136, 0.061), 0.014)
		_front(k, DUNKEL, Vector3(s * 0.163, 0.176, -0.132), 0.031, 0.054, 8)
		_achse(k, DUNKEL, Vector3(s * 0.106, 0.218, 0.117), Vector3(s * 0.227, 0.218, 0.117), 0.033, 10)
		_box(k, GUMMI, Vector3(s * 0.119, 0.261, 0), Vector3(0.086, 0.07, 0.123), 0.015)
	_griff(k, GUMMI, Vector3(0, 0.254, 0), 0.238, 0.065, 0.031)
	_achse(k, GRAU, Vector3(-0.079, 0.317, 0), Vector3(0.079, 0.317, 0), 0.033, 12)
	_box(k, CREME, Vector3(0, 0.119, -0.121), Vector3(0.187, 0.084, 0.06), 0.009)
	_box(k, STOFF, Vector3(-0.023, 0.119, -0.129), Vector3(0.104, 0.055, 0.055), 0.006)
	for x: float in [-0.202, 0.202]:
		_box(k, STAHL, Vector3(x, 0.256, 0), Vector3(0.065, 0.052, 0.236), 0.012)


static func _modellschiff(k: MeshKit) -> void:
	# Aus einem abgesaegten Profil, zwei Ventilen und einem alten Schalter.
	k.mat(STAHL, 0.48, 0.63).push(Vector3(0, 0.067, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.25, 0.047), Vector2(-0.18, -0.047),
		Vector2(-0.115, -0.067), Vector2(0.168, -0.067),
		Vector2(0.232, -0.021), Vector2(0.25, 0.04),
		Vector2(0.127, 0.052), Vector2(-0.154, 0.052)
	]), 0.155, 0.012).pop()
	_box(k, ROST, Vector3(0.008, 0.11, 0), Vector3(0.408, 0.055, 0.181), 0.013)
	_box(k, CREME, Vector3(-0.025, 0.147, 0), Vector3(0.204, 0.101, 0.143), 0.02)
	_box(k, STOFF, Vector3(-0.044, 0.182, 0), Vector3(0.159, 0.065, 0.156), 0.013)
	_box(k, GRAU, Vector3(-0.043, 0.202, 0), Vector3(0.188, 0.054, 0.167), 0.012)
	for x: float in [-0.085, -0.004]:
		_front(k, GUMMI, Vector3(x, 0.161, -0.069), 0.032, 0.057, 10)
		_front(k, Color("8eb0ac"), Vector3(x, 0.161, -0.072), 0.027, 0.054, 10)
	_achse(k, OCKER, Vector3(0.101, 0.114, 0), Vector3(0.115, 0.223, 0), 0.04, 10, 0.033)
	_rund(k, DUNKEL, Vector3(0.115, 0.224, 0), 0.044, 0.052, 10)
	for s: float in [-1.0, 1.0]:
		_achse(k, ALU, Vector3(0.106, 0.071, s * 0.065), Vector3(0.218, 0.071, s * 0.065), 0.035, 10)
		_achse(k, ROST, Vector3(0.189, 0.071, s * 0.065), Vector3(0.249, 0.071, s * 0.065), 0.034, 10)
	_box(k, ORANGE, Vector3(-0.18, 0.119, 0), Vector3(0.066, 0.062, 0.193), 0.01)
	_rund(k, ALU, Vector3(-0.177, 0.154, 0), 0.032, 0.087, 8)


static func _akku(k: MeshKit) -> void:
	_box(k, GUMMI, Vector3(0, 0.048, 0), Vector3(0.35, 0.096, 0.3), 0.022)
	_box(k, GRAU, Vector3(0, 0.17, 0), Vector3(0.323, 0.266, 0.272), 0.024)
	_box(k, STAHL, Vector3(0, 0.28, 0), Vector3(0.35, 0.087, 0.3), 0.017)
	for s: float in [-1.0, 1.0]:
		_box(k, DUNKEL, Vector3(s * 0.135, 0.164, 0), Vector3(0.068, 0.25, 0.292), 0.014)
		_box(k, ORANGE, Vector3(s * 0.108, 0.309, 0.026), Vector3(0.08, 0.068, 0.12), 0.013)
		_rund(k, ROT if s < 0 else GUMMI, Vector3(s * 0.109, 0.323, -0.082), 0.04, 0.07, 12)
		_rund(k, ALU, Vector3(s * 0.109, 0.351, -0.082), 0.031, 0.06, 10)
	_griff(k, GUMMI, Vector3(0, 0.294, 0.033), 0.209, 0.074, 0.032)
	_box(k, GUMMI, Vector3(0, 0.181, -0.117), Vector3(0.209, 0.133, 0.068), 0.012)
	for i: int in 3:
		var c := Color("8bb878") if i < 2 else Color("53625a")
		k.mat(c, 0.09, 0.36, 0.46 if i < 2 else 0.0)
		k.box(Vector3(0.052, 0.076, 0.056), 0.007, Vector3((i - 1) * 0.061, 0.182, -0.128))
	_box(k, OCKER, Vector3(0, 0.094, -0.121), Vector3(0.165, 0.056, 0.059), 0.008)
	for i: int in 3:
		_box(k, STAHL, Vector3(0, 0.1 + i * 0.065, 0.118), Vector3(0.213, 0.053, 0.058), 0.011)


static func _gesteinsbohrer(k: MeshKit) -> void:
	# Die Bohrachse verlaeuft in X. Der Seitenbuegel schuetzt den Abzug.
	_box(k, STAHL, Vector3(0.22, 0.272, 0), Vector3(0.416, 0.222, 0.251), 0.052)
	_achse(k, GRAU, Vector3(0.016, 0.282, 0), Vector3(0.388, 0.282, 0), 0.118, 16)
	_achse(k, DUNKEL, Vector3(0.36, 0.282, 0), Vector3(0.45, 0.282, 0), 0.113, 16, 0.091)
	for i: int in 3:
		var x := 0.249 + i * 0.053
		_achse(k, GUMMI, Vector3(x - 0.027, 0.282, 0), Vector3(x + 0.027, 0.282, 0), 0.121, 12)
	_box(k, OCKER, Vector3(0.121, 0.287, -0.103), Vector3(0.179, 0.134, 0.092), 0.021)
	_front(k, GUMMI, Vector3(0.12, 0.284, -0.133), 0.054, 0.069, 12)
	_front(k, ALU, Vector3(0.12, 0.284, -0.146), 0.036, 0.058, 10)
	_achse(k, ORANGE, Vector3(-0.059, 0.282, 0), Vector3(0.053, 0.282, 0), 0.128, 16, 0.118)
	_achse(k, STAHL, Vector3(-0.137, 0.282, 0), Vector3(-0.046, 0.282, 0), 0.087, 16, 0.108)
	_achse(k, GUMMI, Vector3(-0.178, 0.282, 0), Vector3(-0.115, 0.282, 0), 0.078, 12)
	_achse(k, ALU, Vector3(-0.416, 0.282, 0), Vector3(-0.155, 0.282, 0), 0.043, 12)
	var spirale := PackedVector3Array()
	for i: int in 31:
		var a := TAU * 2.4 * i / 30
		spirale.push_back(Vector3(-0.396 + 0.229 * i / 30, 0.282 + cos(a) * 0.046, sin(a) * 0.046))
	_rohr(k, DUNKEL, spirale, 0.03, 8)
	_achse(k, ALU, Vector3(-0.45, 0.282, 0), Vector3(-0.381, 0.282, 0), 0.033, 8, 0.066)
	k.mat(GUMMI, 0.09, 0.82).push(Vector3(0, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(0.174, 0.211), Vector2(0.207, 0.051),
		Vector2(0.24, 0.015), Vector2(0.356, 0.015),
		Vector2(0.364, 0.078), Vector2(0.319, 0.224)
	]), 0.14, 0.013).pop()
	_box(k, STAHL, Vector3(0.29, 0.041, 0), Vector3(0.184, 0.082, 0.187), 0.021)
	_box(k, ORANGE, Vector3(0.177, 0.158, 0), Vector3(0.072, 0.098, 0.093), 0.013)
	_rohr(k, STAHL, PackedVector3Array([
		Vector3(0.069, 0.201, 0), Vector3(0.066, 0.113, 0),
		Vector3(0.106, 0.069, 0), Vector3(0.249, 0.069, 0)
	]), 0.034, 10)
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(-0.012, 0.281, 0.074), Vector3(-0.015, 0.267, 0.14),
		Vector3(-0.01, 0.144, 0.14), Vector3(0.043, 0.106, 0.14),
		Vector3(0.144, 0.109, 0.14), Vector3(0.181, 0.206, 0.084)
	]), 0.035, 10)

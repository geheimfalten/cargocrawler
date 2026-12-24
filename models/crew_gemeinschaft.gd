extends RefCounted

const GRUEN := Color("516455")
const HELLGRUEN := Color("75816a")
const OLIV := Color("484f36")
const DUNKELGRUEN := Color("303e35")
const CREME := Color("d3c9ac")
const ELFENBEIN := Color("e1d9bf")
const WEINROT := Color("813d39")
const ROT := Color("ad4234")
const GELB := Color("d8a43c")
const STAHL := Color("89928e")
const ALU := Color("b0b4a9")
const EISEN := Color("414a49")
const GUMMI := Color("222728")
const SCHWARZ := Color("141a1b")
const ROST := Color("87492e")
const BRAUN := Color("694b36")
const PAPIER := Color("d9cea7")
const GLAS := Color("344b47")
const PHOSPHOR := Color("79b686")
const WARM := Color("ffe4ac")


static func ids() -> PackedStringArray:
	return [
		"g_rundtisch",
		"g_drehhocker",
		"g_kuechenzeile",
		"g_theke",
		"g_kuehlschrank",
		"g_feuerloescher",
		"g_funkgestell",
		"g_leitplatz",
		"g_leitstuhl",
		"g_kartenwand",
		"g_wassertank",
		"g_deckenleuchte"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var ziel := Vector3.ZERO
	match id:
		"g_rundtisch":
			_rundtisch(k)
			ziel = Vector3(1.5, 0.8, 1.5)
		"g_drehhocker":
			_drehhocker(k)
			ziel = Vector3(0.42, 0.55, 0.42)
		"g_kuechenzeile":
			_kuechenzeile(k)
			ziel = Vector3(2.4, 2.1, 0.65)
		"g_theke":
			_theke(k)
			ziel = Vector3(1.7, 1.0, 0.55)
		"g_kuehlschrank":
			_kuehlschrank(k)
			ziel = Vector3(0.75, 1.7, 0.7)
		"g_feuerloescher":
			_feuerloescher(k)
			ziel = Vector3(0.32, 0.7, 0.25)
		"g_funkgestell":
			_funkgestell(k)
			ziel = Vector3(1.3, 1.75, 0.75)
		"g_leitplatz":
			_leitplatz(k)
			ziel = Vector3(1.5, 2.0, 0.9)
		"g_leitstuhl":
			_leitstuhl(k)
			ziel = Vector3(0.7, 1.25, 0.75)
		"g_kartenwand":
			_kartenwand(k)
			ziel = Vector3(1.8, 1.1, 0.05)
		"g_wassertank":
			_wassertank(k)
			ziel = Vector3(0.8, 1.3, 0.6)
		"g_deckenleuchte":
			_deckenleuchte(k)
			ziel = Vector3(1.2, 0.12, 0.3)
		_:
			return k.recenter()

	# Auch vorstehende Beschlaege, Kabel und geoeffnete Tueren
	# gehoeren zum vorgegebenen Einbaumass.
	var ist := k.aabb().size
	var fertig := MeshKit.new()
	fertig.push(Vector3.ZERO, Vector3.ZERO, ziel / ist)
	fertig.add_kit(k)
	fertig.pop()
	return fertig.recenter()


# Gemeinsame Beschlaege und Oberflaechen.

static func _box(k: MeshKit, c: Color, p: Vector3, s: Vector3, b := 0.004, m := 0.25, r := 0.61) -> void:
	k.mat(c, m, r).box(s, b, p)


static func _zyl(k: MeshKit, c: Color, p: Vector3, radius: float, h: float, n := 16, b := 0.002, m := 0.45) -> void:
	k.mat(c, m, 0.52).push(p).cyl(radius, h, n, b).pop()


static func _front(k: MeshKit, c: Color, p: Vector3, radius: float, h: float, n := 12, b := 0.001) -> void:
	k.mat(c, 0.4, 0.48).push_dir(p, Vector3.FORWARD).cyl(radius, h, n, b).pop()


static func _schrift(k: MeshKit, c: Color, p: Vector3, t: String, h: float) -> void:
	k.mat(c, 0.03, 0.75).push(p, Vector3(0, 180, 0)).label(t, h).pop()


static func _leitung(k: MeshKit, c: Color, punkte: PackedVector3Array, radius: float, seiten := 7, sub := 3) -> void:
	k.mat(c, 0.08, 0.72).tube(MeshKit.smooth_points(punkte, sub), radius, seiten)


static func _griff(k: MeshKit, p: Vector3, breite: float, tiefe: float, radius: float, c: Color) -> void:
	var a := breite * 0.5
	k.push(p)
	_leitung(k, c, PackedVector3Array([
		Vector3(-a, 0, 0),
		Vector3(-a, 0, -tiefe * 0.7),
		Vector3(-a + radius * 2.0, 0, -tiefe),
		Vector3(a - radius * 2.0, 0, -tiefe),
		Vector3(a, 0, -tiefe * 0.7),
		Vector3(a, 0, 0)
	]), radius, 8, 2)
	k.pop()


static func _rahmen(k: MeshKit, c: Color, p: Vector3, w: float, h: float, rand: float, d: float, radius: float) -> void:
	k.mat(c, 0.38, 0.53).push(p)
	k.frame(
		MeshKit.round_rect(w, h, radius, 3),
		MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, maxf(0.002, radius - rand), 3),
		d
	)
	k.pop()


static func _rundplatte(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, radius: float, b := 0.003) -> void:
	k.mat(c, 0.26, 0.58).push(p)
	k.extrude(MeshKit.round_rect(w, h, radius, 4), d, b)
	k.pop()


static func _rostfahne(k: MeshKit, p: Vector3, w: float, h: float) -> void:
	k.mat(ROST, 0.12, 0.91).push(p)
	k.extrude(PackedVector2Array([
		Vector2(-w * 0.5, 0),
		Vector2(w * 0.42, 0),
		Vector2(w * 0.28, -h * 0.19),
		Vector2(w * 0.12, -h * 0.23),
		Vector2(w * 0.16, -h * 0.79),
		Vector2(w * 0.03, -h),
		Vector2(-w * 0.09, -h * 0.44),
		Vector2(-w * 0.32, -h * 0.35)
	]), 0.0014, 0.0)
	k.pop()


static func _notiz(k: MeshKit, p: Vector3, w: float, h: float, winkel: float, farbe: Color, magnet: Color) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_box(k, farbe, Vector3.ZERO, Vector3(w, h, 0.002), 0.0003, 0.0, 0.91)
	for i: int in 4:
		var l := w * (0.62 if i != 2 else 0.41)
		_box(k, Color("716e5b"), Vector3(-w * 0.35 + l * 0.5, h * (0.16 - i * 0.14), -0.002), Vector3(l, 0.0025, 0.001), 0.0, 0.0)
	_front(k, magnet, Vector3(w * 0.13, h * 0.39, -0.005), minf(w, h) * 0.09, 0.009, 10)
	k.pop()


# Gemeinschaftstisch mit sechs Gurtbeschlaegen.

static func _rundtisch(k: MeshKit) -> void:
	k.mat(GRUEN, 0.48, 0.62)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.276, 0),
		Vector2(0.288, 0.009),
		Vector2(0.288, 0.024),
		Vector2(0.252, 0.036),
		Vector2(0.171, 0.054),
		Vector2(0.112, 0.126),
		Vector2(0.093, 0.176),
		Vector2(0.093, 0.635),
		Vector2(0.124, 0.673),
		Vector2(0.265, 0.705),
		Vector2(0.265, 0.723),
		Vector2(0, 0.723)
	]), 24)
	_zyl(k, EISEN, Vector3(0, 0.164, 0), 0.102, 0.032, 24)
	_zyl(k, ALU, Vector3(0, 0.585, 0), 0.098, 0.041, 24)
	_zyl(k, GUMMI, Vector3(0, 0.614, 0), 0.099, 0.014, 24)
	for i: int in 6:
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		k.mat(STAHL, 0.8, 0.42).bolt(Vector3(0.245, 0.037, 0), Vector3.UP, 0.013)
		_box(k, EISEN, Vector3(0.376, 0.713, 0), Vector3(0.461, 0.026, 0.045), 0.005)
		k.pop()

	_zyl(k, EISEN, Vector3(0, 0.74, 0), 0.732, 0.052, 48, 0.008)
	_zyl(k, CREME, Vector3(0, 0.774, 0), 0.728, 0.04, 48, 0.008, 0.12)
	k.mat(WEINROT, 0.24, 0.7)
	k.lathe(PackedVector2Array([
		Vector2(0.724, 0.726),
		Vector2(0.743, 0.726),
		Vector2(0.75, 0.733),
		Vector2(0.75, 0.771),
		Vector2(0.743, 0.783),
		Vector2(0.726, 0.783),
		Vector2(0.724, 0.726)
	]), 48)
	k.mat(ALU, 0.72, 0.42).push(Vector3(0, 0.79, 0)).torus(0.721, 0.01, 48, 6).pop()
	for i: int in 6:
		k.push(Vector3.ZERO, Vector3(0, i * 60 + 30, 0))
		_box(k, GUMMI, Vector3(0, 0.75, -0.744), Vector3(0.105, 0.041, 0.012), 0.005)
		_box(k, STAHL, Vector3(0, 0.75, -0.751), Vector3(0.061, 0.027, 0.008), 0.003)
		_box(k, SCHWARZ, Vector3(0, 0.75, -0.756), Vector3(0.038, 0.011, 0.004), 0.001)
		k.pop()

	# Ein eingebrannter, stellenweise unterbrochener Topfbodenabdruck.
	k.push(Vector3(0.286, 0.795, -0.179), Vector3(0, 17, 0))
	k.mat(Color("775037"), 0.0, 0.94)
	k.lathe(PackedVector2Array([
		Vector2(0.105, 0),
		Vector2(0.118, 0),
		Vector2(0.118, 0.001),
		Vector2(0.105, 0.001),
		Vector2(0.105, 0)
	]), 32, 20.0, 284.0)
	k.mat(Color("49372b"), 0.0, 0.95)
	k.push(Vector3(0.002, 0.0014, 0), Vector3(0, 66, 0))
	k.lathe(PackedVector2Array([
		Vector2(0.111, 0),
		Vector2(0.114, 0),
		Vector2(0.114, 0.0008),
		Vector2(0.111, 0.0008)
	]), 22, 20.0, 203.0)
	k.pop()
	k.pop()

	# Zwei tiefe Kerben im Belag, feiner Abrieb kommt vom Shader.
	k.mat(Color("87785e"), 0.0, 0.88)
	k.tube(PackedVector3Array([
		Vector3(-0.49, 0.795, 0.135),
		Vector3(-0.34, 0.795, 0.098),
		Vector3(-0.263, 0.795, 0.062)
	]), 0.0014, 5)
	k.tube(PackedVector3Array([
		Vector3(-0.39, 0.795, 0.152),
		Vector3(-0.316, 0.795, 0.127)
	]), 0.0011, 5)


static func _drehhocker(k: MeshKit) -> void:
	k.mat(GRUEN, 0.48, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.161, 0),
		Vector2(0.17, 0.007),
		Vector2(0.17, 0.021),
		Vector2(0.143, 0.03),
		Vector2(0.087, 0.045),
		Vector2(0.058, 0.091),
		Vector2(0.052, 0.246),
		Vector2(0.055, 0.263),
		Vector2(0, 0.263)
	]), 20)
	for i: int in 4:
		var a := Vector2.from_angle(PI * 0.5 * i + PI * 0.25) * 0.136
		k.mat(ALU, 0.75, 0.48).bolt(Vector3(a.x, 0.03, a.y), Vector3.UP, 0.011)
	_zyl(k, GUMMI, Vector3(0, 0.253, 0), 0.06, 0.035, 20)
	_zyl(k, ALU, Vector3(0, 0.339, 0), 0.037, 0.16, 20, 0.002, 0.8)
	_zyl(k, EISEN, Vector3(0, 0.416, 0), 0.075, 0.042, 20)
	_zyl(k, GUMMI, Vector3(0, 0.441, 0), 0.149, 0.025, 24)
	_zyl(k, GRUEN, Vector3(0, 0.456, 0), 0.199, 0.026, 32, 0.006)
	k.mat(WEINROT, 0.02, 0.72)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.464),
		Vector2(0.192, 0.464),
		Vector2(0.205, 0.471),
		Vector2(0.21, 0.487),
		Vector2(0.208, 0.515),
		Vector2(0.2, 0.534),
		Vector2(0.18, 0.544),
		Vector2(0.143, 0.55),
		Vector2(0.078, 0.548),
		Vector2(0, 0.543)
	]), 32, 47.0)
	k.mat(Color("a66650"), 0.0, 0.79).push(Vector3(0, 0.489, 0)).torus(0.207, 0.003, 32, 5).pop()
	k.mat(Color("35231f"), 0.0, 0.97)
	k.tube(PackedVector3Array([
		Vector3(-0.157, 0.548, -0.037),
		Vector3(-0.122, 0.551, -0.049),
		Vector3(-0.103, 0.55, -0.037),
		Vector3(-0.076, 0.549, -0.06),
		Vector3(-0.046, 0.548, -0.052),
		Vector3(-0.014, 0.549, -0.085)
	]), 0.003, 5)
	k.tube(PackedVector3Array([
		Vector3(-0.103, 0.551, -0.037),
		Vector3(-0.097, 0.55, -0.015),
		Vector3(-0.077, 0.55, -0.004)
	]), 0.0017, 5)
	k.mat(Color("bd9b68"), 0.0, 0.95).tube(PackedVector3Array([
		Vector3(-0.125, 0.552, -0.049),
		Vector3(-0.105, 0.552, -0.038),
		Vector3(-0.087, 0.551, -0.052)
	]), 0.0013, 5)
	_leitung(k, EISEN, PackedVector3Array([
		Vector3(0.035, 0.405, 0),
		Vector3(0.104, 0.401, -0.018),
		Vector3(0.153, 0.38, -0.03)
	]), 0.007, 7, 2)
	_box(k, GUMMI, Vector3(0.162, 0.38, -0.03), Vector3(0.059, 0.019, 0.032), 0.007)


# Kombuese.

static func _schranktuer(k: MeshKit, w: float, h: float, c: Color, seite: float) -> void:
	_box(k, c, Vector3.ZERO, Vector3(w, h, 0.028), 0.007)
	_box(k, DUNKELGRUEN, Vector3(seite * (w * 0.5 - 0.065), h * 0.32, -0.017), Vector3(0.081, 0.062, 0.009), 0.005)
	_griff(k, Vector3(seite * (w * 0.5 - 0.065), h * 0.32, -0.019), 0.051, 0.023, 0.006, ALU)
	for y: float in [-0.31, 0.31]:
		_box(k, STAHL, Vector3(-seite * (w * 0.5 - 0.016), h * y, -0.016), Vector3(0.027, 0.075, 0.011), 0.003)


static func _kanister(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_rundplatte(k, Color("c4c3a2"), Vector3(0, 0.213, 0), 0.298, 0.426, 0.245, 0.035, 0.014)
	for x: float in [-0.112, 0.112]:
		_box(k, Color("aaa98e"), Vector3(x, 0.2, -0.124), Vector3(0.019, 0.346, 0.012), 0.005)
	_box(k, HELLGRUEN, Vector3(0, 0.227, -0.126), Vector3(0.174, 0.116, 0.009), 0.003)
	_schrift(k, ELFENBEIN, Vector3(0, 0.235, -0.132), "H2O", 0.034)
	_schrift(k, CREME, Vector3(0, 0.196, -0.132), "20 L", 0.015)
	_zyl(k, WEINROT, Vector3(-0.092, 0.439, 0), 0.044, 0.038, 12)
	_leitung(k, Color("b8b99a"), PackedVector3Array([
		Vector3(-0.025, 0.409, 0),
		Vector3(-0.019, 0.473, 0),
		Vector3(0.007, 0.489, 0),
		Vector3(0.103, 0.486, 0),
		Vector3(0.116, 0.423, 0)
	]), 0.017, 8, 2)
	k.pop()


static func _kochplatte(k: MeshKit, p: Vector3, radius: float) -> void:
	k.push(p)
	_zyl(k, STAHL, Vector3(0, 0.009, 0), radius, 0.018, 24, 0.004)
	_zyl(k, SCHWARZ, Vector3(0, 0.02, 0), radius * 0.91, 0.014, 24, 0.002)
	for f: float in [0.39, 0.69]:
		k.mat(EISEN, 0.65, 0.67).push(Vector3(0, 0.027, 0)).torus(radius * f, 0.003, 20, 4).pop()
	k.pop()


static func _kuechenzeile(k: MeshKit) -> void:
	_box(k, EISEN, Vector3(0, 0.058, 0.061), Vector3(2.31, 0.116, 0.455), 0.009)
	_box(k, DUNKELGRUEN, Vector3(0, 0.46, 0.289), Vector3(2.38, 0.82, 0.04), 0.006)
	_box(k, GRUEN, Vector3(0, 0.116, 0.044), Vector3(2.38, 0.044, 0.53), 0.005)
	for x: float in [-1.174, -0.601, -0.003, 0.596, 1.174]:
		_box(k, GRUEN, Vector3(x, 0.488, 0.043), Vector3(0.033, 0.736, 0.531), 0.004)
	_box(k, EISEN, Vector3(0, 0.825, 0.046), Vector3(2.38, 0.062, 0.531), 0.005)

	for x: float in [-0.301, 0.297, 0.89]:
		k.push(Vector3(x, 0.47, -0.224))
		_schranktuer(k, 0.577, 0.684, CREME if x < 0.5 else HELLGRUEN, -1.0 if x > 0 else 1.0)
		k.pop()

	# Geoeffnete linke Tuer, dahinter der befestigte Wasservorrat.
	_kanister(k, Vector3(-0.873, 0.14, 0.021))
	_box(k, GUMMI, Vector3(-0.874, 0.32, -0.117), Vector3(0.443, 0.046, 0.017), 0.003)
	_box(k, ALU, Vector3(-0.739, 0.32, -0.129), Vector3(0.053, 0.052, 0.012), 0.003)
	_leitung(k, GUMMI, PackedVector3Array([
		Vector3(-0.965, 0.592, 0.017),
		Vector3(-1.027, 0.67, 0.027),
		Vector3(-0.925, 0.753, 0.144),
		Vector3(-0.763, 0.829, 0.183)
	]), 0.012, 7, 3)
	k.push(Vector3(-1.163, 0.47, -0.221), Vector3(0, 32, 0))
	k.push(Vector3(0.272, 0, 0))
	_schranktuer(k, 0.544, 0.684, CREME, 1.0)
	_box(k, HELLGRUEN, Vector3(0, 0, 0.016), Vector3(0.46, 0.592, 0.009), 0.004)
	k.pop()
	k.pop()

	# Arbeitsplatte aus vier Teilen mit echter Aussparung fuer die Spuele.
	_box(k, ALU, Vector3(-1.054, 0.883, 0.02), Vector3(0.292, 0.058, 0.59), 0.008, 0.73)
	_box(k, ALU, Vector3(0.426, 0.883, 0.02), Vector3(1.548, 0.058, 0.59), 0.008, 0.73)
	_box(k, ALU, Vector3(-0.628, 0.883, 0.253), Vector3(0.566, 0.058, 0.124), 0.005, 0.73)
	_box(k, ALU, Vector3(-0.628, 0.883, -0.228), Vector3(0.566, 0.058, 0.094), 0.005, 0.73)
	_box(k, EISEN, Vector3(0, 0.86, -0.272), Vector3(2.38, 0.024, 0.017), 0.004)

	k.push(Vector3(-0.628, 0.914, 0.005), Vector3(90, 0, 0))
	_rahmen(k, STAHL, Vector3.ZERO, 0.603, 0.418, 0.035, 0.016, 0.052)
	_rahmen(k, Color("697774"), Vector3(0, 0, 0.075), 0.542, 0.356, 0.012, 0.15, 0.042)
	_rundplatte(k, Color("798784"), Vector3(0, 0, 0.15), 0.529, 0.344, 0.012, 0.033)
	k.pop()
	_zyl(k, EISEN, Vector3(-0.628, 0.777, 0.005), 0.054, 0.012, 16)
	_zyl(k, SCHWARZ, Vector3(-0.628, 0.785, 0.005), 0.035, 0.006, 16)
	_zyl(k, STAHL, Vector3(-0.63, 0.946, 0.246), 0.033, 0.072, 12)
	_leitung(k, ALU, PackedVector3Array([
		Vector3(-0.63, 0.958, 0.246),
		Vector3(-0.63, 1.121, 0.246),
		Vector3(-0.63, 1.176, 0.202),
		Vector3(-0.63, 1.176, 0.061),
		Vector3(-0.63, 1.126, 0.032)
	]), 0.014, 9, 3)
	_zyl(k, EISEN, Vector3(-0.63, 1.115, 0.032), 0.018, 0.026, 12)
	_box(k, WEINROT, Vector3(-0.571, 0.983, 0.244), Vector3(0.101, 0.015, 0.026), 0.005)
	_kochplatte(k, Vector3(0.368, 0.912, 0.02), 0.186)
	_kochplatte(k, Vector3(0.84, 0.912, 0.02), 0.157)
	for x: float in [0.365, 0.84]:
		_front(k, GUMMI, Vector3(x, 0.829, -0.282), 0.031, 0.028, 12)
		_box(k, CREME, Vector3(x, 0.846, -0.298), Vector3(0.004, 0.015, 0.003), 0.0)

	# Rueckwand, Aufhaengeschienen und Gewuerzbord.
	_box(k, Color("a6aaa0"), Vector3(0, 1.473, 0.302), Vector3(2.36, 1.184, 0.026), 0.004)
	for x: float in [-1.132, 0.05, 1.132]:
		_box(k, GRUEN, Vector3(x, 1.512, 0.274), Vector3(0.045, 1.176, 0.045), 0.005)
		for y: float in [1.029, 2.043]:
			k.mat(ALU, 0.7, 0.5).bolt(Vector3(x, y, 0.251), Vector3.FORWARD, 0.009)
	_box(k, GRUEN, Vector3(0, 1.591, 0.169), Vector3(2.36, 0.041, 0.282), 0.006)
	_box(k, CREME, Vector3(0, 2.078, 0.173), Vector3(2.37, 0.044, 0.282), 0.006)
	for x: float in [-1.162, 1.162]:
		_box(k, HELLGRUEN, Vector3(x, 1.832, 0.171), Vector3(0.04, 0.465, 0.279), 0.006)
	for i: int in 8:
		var x := -0.98 + i * 0.235
		var h := 0.18 + float(i % 3) * 0.025
		var farbe := CREME
		if i % 3 == 1:
			farbe = WEINROT
		elif i % 3 == 2:
			farbe = HELLGRUEN
		_zyl(k, farbe, Vector3(x, 1.613 + h * 0.5, 0.147), 0.077, h, 12, 0.004, 0.18)
		_zyl(k, EISEN if i != 3 else GELB, Vector3(x, 1.621 + h, 0.147), 0.081, 0.023, 12)
		_box(k, PAPIER, Vector3(x, 1.727, 0.069), Vector3(0.072, 0.046, 0.004), 0.001)
		_schrift(k, EISEN, Vector3(x, 1.728, 0.065), str(i + 1), 0.023)
	_box(k, STAHL, Vector3(0, 1.682, 0.033), Vector3(2.328, 0.027, 0.021), 0.005)
	for x: float in [-1.13, -0.4, 0.4, 1.13]:
		_box(k, EISEN, Vector3(x, 1.644, 0.032), Vector3(0.018, 0.103, 0.022), 0.003)
	_rostfahne(k, Vector3(1.09, 1.566, 0.287), 0.024, 0.173)
	_rostfahne(k, Vector3(-1.075, 1.567, 0.287), 0.018, 0.095)


static func _theke(k: MeshKit) -> void:
	for x: float in [-0.754, 0.754]:
		for z: float in [-0.193, 0.193]:
			_box(k, EISEN, Vector3(x, 0.017, z), Vector3(0.139, 0.034, 0.127), 0.005)
			k.mat(STAHL, 0.7, 0.5).bolt(Vector3(x, 0.034, z), Vector3.UP, 0.012)
		_box(k, GRUEN, Vector3(x, 0.493, 0), Vector3(0.065, 0.92, 0.45), 0.009)
		_box(k, HELLGRUEN, Vector3(x, 0.489, -0.231), Vector3(0.069, 0.904, 0.024), 0.005)
	_box(k, DUNKELGRUEN, Vector3(0, 0.516, 0.212), Vector3(1.49, 0.85, 0.035), 0.005)
	for i: int in 13:
		var x := -0.66 + i * 0.11
		_box(k, GRUEN, Vector3(x, 0.521, 0.236), Vector3(0.057, 0.786, 0.018), 0.005)
	_box(k, HELLGRUEN, Vector3(0, 0.137, -0.003), Vector3(1.497, 0.043, 0.442), 0.006)
	_box(k, STAHL, Vector3(0, 0.509, -0.001), Vector3(1.498, 0.038, 0.441), 0.006)
	_box(k, WEINROT, Vector3(0, 0.533, -0.222), Vector3(1.493, 0.045, 0.018), 0.004)
	_box(k, EISEN, Vector3(0, 0.927, 0), Vector3(1.627, 0.047, 0.505), 0.007)
	k.push(Vector3(0, 0.971, 0), Vector3(90, 0, 0))
	k.mat(CREME, 0.22, 0.63)
	k.extrude(PackedVector2Array([
		Vector2(-0.85, -0.275),
		Vector2(0.779, -0.275),
		Vector2(0.79, -0.25),
		Vector2(0.815, -0.248),
		Vector2(0.85, -0.212),
		Vector2(0.85, 0.275),
		Vector2(-0.85, 0.275)
	]), 0.058, 0.006)
	k.pop()
	_box(k, WEINROT, Vector3(-0.036, 0.964, -0.275), Vector3(1.622, 0.035, 0.012), 0.003)
	k.push(Vector3(0.81, 0.965, -0.247), Vector3(0, -42, -7))
	_box(k, BRAUN, Vector3.ZERO, Vector3(0.068, 0.033, 0.012), 0.002)
	k.pop()
	_rostfahne(k, Vector3(0.748, 0.908, -0.245), 0.021, 0.14)

	# Drahtkoerbe fuer vier Tassen, mit unterem Anschlag.
	for i: int in 4:
		var x := -0.534 + i * 0.336
		_box(k, EISEN, Vector3(x, 0.877, -0.126), Vector3(0.038, 0.104, 0.04), 0.004)
		k.mat(ALU, 0.7, 0.45)
		k.push(Vector3(x, 0.828, -0.166)).torus(0.083, 0.006, 18, 6).pop()
		k.push(Vector3(x, 0.711, -0.166)).torus(0.059, 0.005, 16, 5).pop()
		for s: float in [-1.0, 1.0]:
			k.tube(PackedVector3Array([
				Vector3(x + s * 0.081, 0.828, -0.166),
				Vector3(x + s * 0.059, 0.711, -0.166),
				Vector3(x, 0.706, -0.166)
			]), 0.005, 6)
	# Eine vergessene Emailletasse.
	k.push(Vector3(-0.198, 0.712, -0.166))
	k.mat(ELFENBEIN, 0.28, 0.46).lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.05, 0),
		Vector2(0.06, 0.015),
		Vector2(0.068, 0.132),
		Vector2(0.062, 0.132),
		Vector2(0.054, 0.017),
		Vector2(0, 0.012)
	]), 18)
	k.mat(WEINROT, 0.3, 0.52).push(Vector3(0, 0.132, 0)).torus(0.065, 0.004, 18, 5).pop()
	_leitung(k, ELFENBEIN, PackedVector3Array([
		Vector3(0.058, 0.106, 0),
		Vector3(0.104, 0.102, 0),
		Vector3(0.109, 0.053, 0),
		Vector3(0.056, 0.033, 0)
	]), 0.008, 7, 3)
	k.pop()


static func _kuehlschrank(k: MeshKit) -> void:
	for x: float in [-0.273, 0.273]:
		for z: float in [-0.208, 0.244]:
			_zyl(k, GUMMI, Vector3(x, 0.034, z), 0.048, 0.068, 12)
	_rundplatte(k, Color("b5b39a"), Vector3(0, 0.871, 0.068), 0.75, 1.658, 0.554, 0.091, 0.031)
	_rundplatte(k, GUMMI, Vector3(0, 0.879, -0.211), 0.721, 1.581, 0.036, 0.067, 0.009)
	_rundplatte(k, CREME, Vector3(0, 0.869, -0.251), 0.734, 1.603, 0.107, 0.083, 0.026)
	# Mehrere gewoelbte Schichten bilden die gepresste Tuerhaut.
	_rundplatte(k, Color("d8cfb3"), Vector3(0, 0.878, -0.299), 0.681, 1.533, 0.055, 0.103, 0.021)
	_rundplatte(k, Color("dcd3b7"), Vector3(0, 0.883, -0.323), 0.601, 1.417, 0.025, 0.107, 0.011)
	_box(k, EISEN, Vector3(0, 0.123, -0.325), Vector3(0.57, 0.086, 0.025), 0.008)
	for i: int in 9:
		_box(k, SCHWARZ, Vector3(-0.236 + i * 0.059, 0.123, -0.34), Vector3(0.028, 0.054, 0.006), 0.002)
	for y: float in [0.315, 1.443]:
		_box(k, STAHL, Vector3(0.354, y, -0.2), Vector3(0.042, 0.123, 0.067), 0.009)
		_zyl(k, EISEN, Vector3(0.363, y, -0.225), 0.018, 0.139, 12)
	k.push(Vector3(-0.268, 0.898, -0.332), Vector3(0, 0, 90))
	_griff(k, Vector3.ZERO, 0.381, 0.071, 0.018, ALU)
	k.pop()
	for y: float in [0.707, 1.089]:
		_rundplatte(k, WEINROT, Vector3(-0.268, y, -0.339), 0.063, 0.082, 0.024, 0.016)
	_rahmen(k, ALU, Vector3(0.133, 1.486, -0.339), 0.209, 0.072, 0.009, 0.011, 0.019)
	_box(k, GRUEN, Vector3(0.133, 1.486, -0.341), Vector3(0.188, 0.052, 0.008), 0.004)
	_schrift(k, ELFENBEIN, Vector3(0.133, 1.486, -0.348), "K-48", 0.027)
	_notiz(k, Vector3(0.065, 1.183, -0.339), 0.209, 0.232, -7.0, PAPIER, WEINROT)
	_notiz(k, Vector3(0.168, 0.883, -0.339), 0.145, 0.149, 11.0, Color("c2c6ad"), GELB)
	_notiz(k, Vector3(-0.091, 0.559, -0.339), 0.184, 0.125, 4.0, Color("d7b993"), GRUEN)
	_front(k, WEINROT, Vector3(-0.13, 1.392, -0.345), 0.034, 0.018, 16)
	_front(k, HELLGRUEN, Vector3(0.191, 0.421, -0.345), 0.026, 0.018, 16)
	_rostfahne(k, Vector3(0.261, 0.373, -0.337), 0.022, 0.145)
	_rostfahne(k, Vector3(-0.264, 0.66, -0.337), 0.014, 0.079)
	# Rueckseitiger Waermetauscher.
	_box(k, EISEN, Vector3(0, 0.847, 0.351), Vector3(0.568, 1.347, 0.025), 0.006)
	for i: int in 12:
		_box(k, SCHWARZ, Vector3(0, 0.256 + i * 0.107, 0.368), Vector3(0.524, 0.021, 0.018), 0.003)
	for x: float in [-0.25, 0.25]:
		_box(k, GUMMI, Vector3(x, 0.845, 0.38), Vector3(0.019, 1.265, 0.014), 0.003)


# Zwei Loescher mit getrennten Wandkonsolen.

static func _feuerloescher(k: MeshKit) -> void:
	for i: int in 2:
		var x := -0.082 if i == 0 else 0.082
		k.push(Vector3(x, 0, 0))
		_box(k, EISEN, Vector3(0, 0.328, 0.102), Vector3(0.126, 0.599, 0.029), 0.007)
		_box(k, STAHL, Vector3(0, 0.024, 0.032), Vector3(0.143, 0.037, 0.172), 0.006)
		for y: float in [0.076, 0.591]:
			k.mat(ALU, 0.75, 0.42).bolt(Vector3(0, y, 0.086), Vector3.FORWARD, 0.008)
		k.mat(ROT if i == 0 else Color("973a30"), 0.32, 0.57)
		k.lathe(PackedVector2Array([
			Vector2(0, 0.039),
			Vector2(0.052, 0.039),
			Vector2(0.066, 0.051),
			Vector2(0.071, 0.069),
			Vector2(0.071, 0.464),
			Vector2(0.067, 0.49),
			Vector2(0.055, 0.51),
			Vector2(0.025, 0.532),
			Vector2(0.022, 0.55),
			Vector2(0, 0.55)
		]), 16)
		_zyl(k, GUMMI, Vector3(0, 0.054, 0), 0.074, 0.033, 16)
		_zyl(k, EISEN, Vector3(0, 0.202, 0), 0.075, 0.038, 16, 0.002)
		_box(k, STAHL, Vector3(0, 0.201, -0.077), Vector3(0.051, 0.044, 0.011), 0.003)
		_zyl(k, STAHL, Vector3(0, 0.553, 0), 0.027, 0.047, 12)
		_box(k, EISEN, Vector3(0, 0.585, 0), Vector3(0.044, 0.045, 0.048), 0.005)
		k.push(Vector3(0.015, 0.619, 0), Vector3(0, 0, 12))
		_box(k, ROT, Vector3.ZERO, Vector3(0.124, 0.019, 0.033), 0.005)
		k.pop()
		_box(k, GUMMI, Vector3(0.023, 0.595, 0), Vector3(0.103, 0.014, 0.027), 0.004)
		_front(k, EISEN, Vector3(-0.015, 0.56, -0.035), 0.026, 0.023, 12)
		_front(k, ELFENBEIN, Vector3(-0.015, 0.56, -0.048), 0.021, 0.005, 12, 0.0)
		k.mat(WEINROT).tube(PackedVector3Array([
			Vector3(-0.015, 0.56, -0.052),
			Vector3(-0.024, 0.574, -0.052)
		]), 0.0016, 5)
		_leitung(k, GUMMI, PackedVector3Array([
			Vector3(0.021, 0.574, 0),
			Vector3(0.057, 0.565, -0.013),
			Vector3(0.074, 0.499, -0.055),
			Vector3(0.07, 0.341, -0.076),
			Vector3(0.054, 0.255, -0.083)
		]), 0.009, 7, 3)
		k.mat(SCHWARZ, 0.12, 0.7).push_dir(Vector3(0.049, 0.229, -0.085), Vector3(0.18, 1, 0.1))
		k.cyl(0.018, 0.063, 10, 0.002, 0.01)
		k.pop()
		_box(k, CREME, Vector3(-0.004, 0.363, -0.071), Vector3(0.092, 0.154, 0.005), 0.002)
		_box(k, WEINROT, Vector3(-0.004, 0.416, -0.075), Vector3(0.086, 0.037, 0.004), 0.001)
		_schrift(k, ELFENBEIN, Vector3(-0.004, 0.416, -0.078), "ABC", 0.019)
		_schrift(k, EISEN, Vector3(-0.004, 0.367, -0.075), "6 KG", 0.016)
		for j: int in 3:
			_box(k, BRAUN, Vector3(-0.004, 0.339 - j * 0.012, -0.075), Vector3(0.065 - j * 0.008, 0.003, 0.002), 0.0)
		k.mat(GELB, 0.54, 0.5).push(Vector3(-0.041, 0.604, -0.025), Vector3(90, 0, 0))
		k.torus(0.015, 0.0025, 12, 5)
		k.pop()
		k.pop()


# Funkgeraete.

static func _drehknopf(k: MeshKit, p: Vector3, radius: float, winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_front(k, STAHL, Vector3.ZERO, radius * 1.22, 0.009, 10, 0.0)
	_front(k, GUMMI, Vector3(0, 0, -0.017), radius, 0.032, 12, 0.002)
	_box(k, CREME, Vector3(0, radius * 0.54, -0.035), Vector3(0.0035, radius * 0.65, 0.003), 0.0005)
	k.pop()


static func _led(k: MeshKit, p: Vector3, c: Color, an: bool) -> void:
	_front(k, SCHWARZ, p, 0.012, 0.009, 8, 0.0)
	k.mat(c if an else Color("39433a"), 0.04, 0.32, 0.65 if an else 0.0)
	k.push(p + Vector3(0, 0, -0.006)).ellipsoid(Vector3(0.008, 0.008, 0.005), 8, 4).pop()


static func _funkgestell(k: MeshKit) -> void:
	_box(k, EISEN, Vector3(0, 0.047, 0.07), Vector3(1.3, 0.094, 0.607), 0.012)
	for x: float in [-0.561, 0.561]:
		_box(k, GUMMI, Vector3(x, 0.028, 0.06), Vector3(0.105, 0.056, 0.636), 0.008)
	for i: int in 4:
		var y := 0.296 + i * 0.414
		var c := OLIV if i % 2 == 0 else Color("566044")
		k.push(Vector3(0, y, 0))
		_box(k, c, Vector3(0, 0, 0.079), Vector3(1.256, 0.397, 0.58), 0.026)
		_box(k, DUNKELGRUEN, Vector3(0, 0, -0.207), Vector3(1.221, 0.362, 0.042), 0.012)
		_box(k, EISEN, Vector3(0, 0, -0.231), Vector3(1.094, 0.309, 0.023), 0.006)
		for x: float in [-0.594, 0.594]:
			for sy: float in [-1.0, 1.0]:
				_box(k, DUNKELGRUEN, Vector3(x, sy * 0.161, 0.082), Vector3(0.085, 0.08, 0.597), 0.009)
			_box(k, SCHWARZ, Vector3(x, 0, -0.233), Vector3(0.06, 0.204, 0.022), 0.004)
			k.push(Vector3(x, 0, -0.247), Vector3(0, 0, 90))
			_griff(k, Vector3.ZERO, 0.155, 0.04, 0.009, STAHL)
			k.pop()
		# Lueftungsfeld und unterschiedliche Empfaengerfronten.
		for j: int in 6:
			_box(k, SCHWARZ, Vector3(0.345, -0.094 + j * 0.035, -0.246), Vector3(0.257, 0.015, 0.008), 0.002)
		_box(k, GUMMI, Vector3(-0.103, 0.058, -0.249), Vector3(0.294, 0.114, 0.019), 0.005)
		_box(k, GLAS, Vector3(-0.103, 0.06, -0.26), Vector3(0.265, 0.085, 0.006), 0.002, 0.25, 0.25)
		if i == 1 or i == 3:
			_schrift(k, Color("8ba58a"), Vector3(-0.101, 0.059, -0.265), "14.26" if i == 1 else "08.41", 0.038)
		else:
			for j: int in 7:
				_box(k, Color("778779"), Vector3(-0.205 + j * 0.034, 0.067, -0.265), Vector3(0.003, 0.026 if j % 3 == 0 else 0.014, 0.002), 0.0)
		_drehknopf(k, Vector3(0.107, 0.049, -0.249), 0.047, -35.0 + i * 28.0)
		for j: int in 3:
			_front(k, ALU, Vector3(-0.447 + j * 0.077, 0.05, -0.254), 0.026, 0.023, 8, 0.0)
			_front(k, SCHWARZ, Vector3(-0.447 + j * 0.077, 0.05, -0.268), 0.016, 0.009, 8, 0.0)
		for j: int in 3:
			_led(k, Vector3(-0.165 + j * 0.053, -0.081, -0.251), PHOSPHOR if j != 2 else GELB, (i == 2 and j == 0) or (i == 0 and j == 2))
		_box(k, Color("c2b891"), Vector3(0.102, -0.088, -0.247), Vector3(0.125, 0.046, 0.006), 0.001)
		_schrift(k, SCHWARZ, Vector3(0.102, -0.088, -0.252), "R-" + str(i + 1), 0.023)
		_box(k, GELB if i == 2 else HELLGRUEN, Vector3(-0.395, -0.088, -0.247), Vector3(0.17, 0.049, 0.006), 0.001)
		k.pop()

	# Zwei breite textile Spanngurte ueber alle vier Koffer.
	for x: float in [-0.516, 0.516]:
		_box(k, Color("353a29"), Vector3(x, 0.899, -0.266), Vector3(0.047, 1.684, 0.015), 0.003, 0.02, 0.9)
		_box(k, Color("3c422e"), Vector3(x, 1.742, 0.048), Vector3(0.047, 0.016, 0.641), 0.003, 0.02, 0.88)
		_box(k, Color("353a29"), Vector3(x, 0.9, 0.376), Vector3(0.047, 1.677, 0.014), 0.002)
		_box(k, STAHL, Vector3(x, 0.666, -0.279), Vector3(0.067, 0.115, 0.022), 0.005)
		_box(k, GUMMI, Vector3(x, 0.666, -0.292), Vector3(0.044, 0.073, 0.007), 0.002)
		_box(k, ALU, Vector3(x, 0.672, -0.299), Vector3(0.059, 0.016, 0.011), 0.002)

	# Durchhaengende Patchleitungen, zwei davon mit gemeinsamen Schellen.
	for i: int in 4:
		var x := -0.447 + float(i % 3) * 0.077
		var y := 0.346 + i * 0.414
		var seitlich := -0.23 + i * 0.038
		_leitung(k, GUMMI if i != 2 else Color("8b8c75"), PackedVector3Array([
			Vector3(x, y, -0.268),
			Vector3(x, y - 0.018, -0.323),
			Vector3(seitlich - 0.079, y - 0.157, -0.361),
			Vector3(seitlich, 0.218 + i * 0.027, -0.364),
			Vector3(0.004 + i * 0.023, 0.129 + i * 0.025, -0.328),
			Vector3(0.156 + i * 0.022, 0.11, -0.232)
		]), 0.009 if i != 2 else 0.012, 7, 3)
		_front(k, STAHL, Vector3(x, y, -0.285), 0.019, 0.04, 8, 0.001)
	_box(k, Color("a39c75"), Vector3(-0.155, 0.258, -0.368), Vector3(0.15, 0.019, 0.019), 0.003)
	_rostfahne(k, Vector3(0.58, 1.694, -0.232), 0.017, 0.103)


# Leitstand mit gegeneinander geneigten Monitoren.

static func _monitor(k: MeshKit, p: Vector3, neigung: float, aktiv: bool) -> void:
	k.push(p, Vector3(neigung, 0, 0))
	_rundplatte(k, CREME, Vector3.ZERO, 1.227, 0.445, 0.158, 0.035, 0.009)
	_rahmen(k, GUMMI, Vector3(0, 0, -0.089), 0.867, 0.407, 0.034, 0.042, 0.027)
	_rundplatte(k, Color("1b302c") if aktiv else Color("1c2526"), Vector3(0, 0, -0.095), 0.814, 0.35, 0.019, 0.016, 0.003)
	for s: float in [-1.0, 1.0]:
		_box(k, EISEN, Vector3(s * 0.485, 0, -0.085), Vector3(0.014, 0.307, 0.014), 0.003)
		for y: float in [-0.166, 0.166]:
			k.mat(STAHL, 0.75, 0.44).bolt(Vector3(s * 0.565, y, -0.08), Vector3.FORWARD, 0.008)
	for i: int in 4:
		_box(k, GUMMI, Vector3(0.549, 0.087 - i * 0.056, -0.091), Vector3(0.047, 0.031, 0.023), 0.003)
	_drehknopf(k, Vector3(-0.546, -0.066, -0.085), 0.031, 31.0 if aktiv else -28.0)
	_led(k, Vector3(-0.549, 0.084, -0.088), PHOSPHOR, aktiv)
	if aktiv:
		for i: int in 7:
			_box(k, Color("294339"), Vector3(-0.3 + i * 0.1, 0, -0.106), Vector3(0.0016, 0.298, 0.0015), 0.0)
		for i: int in 5:
			_box(k, Color("2c453b"), Vector3(0, -0.12 + i * 0.06, -0.107), Vector3(0.753, 0.0016, 0.0015), 0.0)
		var kurve := PackedVector3Array()
		for i: int in 65:
			var u := float(i) / 64.0
			var y := 0.014 * sin(u * 33.0) + 0.009 * sin(u * 71.0)
			y += 0.105 * exp(-pow((u - 0.36) * 30.0, 2.0))
			y -= 0.068 * exp(-pow((u - 0.41) * 38.0, 2.0))
			y += 0.058 * exp(-pow((u - 0.74) * 24.0, 2.0))
			kurve.push_back(Vector3(-0.375 + u * 0.75, y, -0.11))
		k.mat(PHOSPHOR, 0.0, 0.42, 0.34).tube(kurve, 0.0024, 5)
		k.mat(Color("78a682"), 0.0, 0.55, 0.2)
		k.push(Vector3(0.283, 0.13, -0.11), Vector3(0, 180, 0)).label("CH 04", 0.019).pop()
	k.pop()


static func _leitplatz(k: MeshKit) -> void:
	for x: float in [-0.683, 0.683]:
		_box(k, EISEN, Vector3(x, 0.024, 0.017), Vector3(0.128, 0.048, 0.802), 0.006)
		_box(k, GRUEN, Vector3(x, 0.405, 0.139), Vector3(0.085, 0.751, 0.548), 0.009)
		_box(k, CREME, Vector3(x, 1.332, 0.341), Vector3(0.108, 1.336, 0.14), 0.009)
		for z: float in [-0.329, 0.355]:
			k.mat(ALU, 0.7, 0.46).bolt(Vector3(x, 0.048, z), Vector3.UP, 0.013)
	_box(k, DUNKELGRUEN, Vector3(0, 0.596, 0.37), Vector3(1.358, 0.331, 0.088), 0.007)
	_box(k, EISEN, Vector3(0, 1.292, 0.365), Vector3(1.297, 1.105, 0.109), 0.007)
	_box(k, CREME, Vector3(0, 0.772, -0.009), Vector3(1.5, 0.066, 0.882), 0.012)
	_box(k, GRUEN, Vector3(0, 0.765, -0.446), Vector3(1.474, 0.039, 0.022), 0.006)
	_monitor(k, Vector3(0, 1.047, 0.152), 13.0, true)
	_monitor(k, Vector3(0, 1.506, 0.152), -13.0, false)

	# Oberschrank mit zwei Klappen und abgeschirmter Lichtleiste.
	_box(k, GRUEN, Vector3(0, 1.871, 0.17), Vector3(1.494, 0.258, 0.516), 0.012)
	for x: float in [-0.367, 0.367]:
		_box(k, CREME, Vector3(x, 1.878, -0.094), Vector3(0.721, 0.222, 0.029), 0.007)
		_box(k, GUMMI, Vector3(x, 1.819, -0.113), Vector3(0.135, 0.044, 0.015), 0.004)
		_griff(k, Vector3(x, 1.816, -0.119), 0.096, 0.019, 0.006, ALU)
	_box(k, EISEN, Vector3(0, 1.739, -0.021), Vector3(1.158, 0.031, 0.103), 0.005)
	k.mat(WARM, 0.0, 0.4, 0.58).box(Vector3(1.104, 0.012, 0.072), 0.004, Vector3(0, 1.72, -0.023))

	# Flache Tastatur mit abgesetzten Funktionsbloecken.
	_box(k, EISEN, Vector3(0.063, 0.824, -0.21), Vector3(0.795, 0.038, 0.258), 0.009)
	for j: int in 4:
		for i: int in 11:
			var c := GUMMI if i < 9 else HELLGRUEN
			if i == 10 and j == 3:
				c = WEINROT
			_box(k, c, Vector3(-0.281 + i * 0.062, 0.848, -0.288 + j * 0.052), Vector3(0.053, 0.018, 0.042), 0.002)
	_box(k, ALU, Vector3(0.046, 0.849, -0.321), Vector3(0.259, 0.015, 0.023), 0.003)

	# Telefonhoerer in einer metallenen Gabel.
	_box(k, GRUEN, Vector3(-0.543, 0.848, -0.168), Vector3(0.189, 0.081, 0.343), 0.015)
	for z: float in [-0.281, -0.053]:
		_box(k, STAHL, Vector3(-0.543, 0.9, z), Vector3(0.174, 0.047, 0.06), 0.008)
		_zyl(k, GUMMI, Vector3(-0.543, 0.937, z), 0.081, 0.074, 16, 0.011)
		_zyl(k, SCHWARZ, Vector3(-0.543, 0.975, z), 0.063, 0.018, 16, 0.005)
	_leitung(k, GUMMI, PackedVector3Array([
		Vector3(-0.543, 0.94, -0.291),
		Vector3(-0.543, 0.986, -0.25),
		Vector3(-0.543, 1.003, -0.17),
		Vector3(-0.543, 0.986, -0.091),
		Vector3(-0.543, 0.94, -0.049)
	]), 0.032, 10, 3)
	var spirale := PackedVector3Array()
	for i: int in 73:
		var a := float(i) * TAU / 8.0
		spirale.push_back(Vector3(-0.657 + 0.014 * cos(a), 0.854 + 0.014 * sin(a), -0.345 + i * 0.0039))
	k.mat(SCHWARZ, 0.0, 0.75).tube(spirale, 0.0045, 5)
	_leitung(k, SCHWARZ, PackedVector3Array([
		Vector3(-0.543, 0.928, -0.306),
		Vector3(-0.613, 0.899, -0.36),
		Vector3(-0.643, 0.854, -0.345)
	]), 0.006, 6, 2)
	_leitung(k, SCHWARZ, PackedVector3Array([
		Vector3(-0.643, 0.854, -0.064),
		Vector3(-0.625, 0.849, 0.013),
		Vector3(-0.56, 0.844, -0.027)
	]), 0.006, 6, 2)
	_schrift(k, CREME, Vector3(0.526, 0.764, -0.459), "C-02", 0.021)


# Gefederter Leitstuhl.

static func _leitstuhl(k: MeshKit) -> void:
	for x: float in [-0.221, 0.221]:
		_box(k, EISEN, Vector3(x, 0.028, 0), Vector3(0.089, 0.056, 0.75), 0.006)
		_box(k, SCHWARZ, Vector3(x, 0.056, 0), Vector3(0.041, 0.011, 0.688), 0.002)
		_box(k, STAHL, Vector3(x, 0.083, 0.023), Vector3(0.072, 0.047, 0.452), 0.005)
		for z: float in [-0.323, 0.323]:
			k.mat(ALU, 0.8, 0.46).bolt(Vector3(x, 0.056, z), Vector3.UP, 0.012)
	_box(k, GRUEN, Vector3(0, 0.122, 0.025), Vector3(0.529, 0.054, 0.43), 0.008)
	_zyl(k, EISEN, Vector3(0, 0.173, 0.026), 0.152, 0.075, 20)
	_zyl(k, ALU, Vector3(0, 0.284, 0.026), 0.071, 0.217, 16)
	var feder := PackedVector3Array()
	for i: int in 97:
		var a := i * TAU / 16.0
		feder.push_back(Vector3(0.104 * cos(a), 0.194 + 0.00205 * i, 0.026 + 0.104 * sin(a)))
	k.mat(Color("69706b"), 0.74, 0.53).tube(feder, 0.012, 7)
	_zyl(k, GUMMI, Vector3(0, 0.398, 0.026), 0.143, 0.047, 20)
	_box(k, EISEN, Vector3(0, 0.438, 0), Vector3(0.554, 0.075, 0.537), 0.017)
	_box(k, GUMMI, Vector3(0, 0.506, -0.021), Vector3(0.558, 0.118, 0.536), 0.039, 0.02, 0.79)
	for i: int in 5:
		_box(k, Color("343c3a"), Vector3(-0.188 + i * 0.094, 0.564, -0.031), Vector3(0.087, 0.026, 0.401), 0.011, 0.0, 0.81)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.247, 0.574, -0.014), Vector3(0, 0, s * 12.0))
		_box(k, Color("29312f"), Vector3.ZERO, Vector3(0.094, 0.125, 0.473), 0.026, 0.02, 0.78)
		k.pop()
		_box(k, EISEN, Vector3(s * 0.302, 0.596, 0.091), Vector3(0.039, 0.319, 0.064), 0.006)
		_box(k, GRUEN, Vector3(s * 0.302, 0.746, -0.02), Vector3(0.069, 0.044, 0.34), 0.009)
		_box(k, GUMMI, Vector3(s * 0.302, 0.78, -0.036), Vector3(0.096, 0.059, 0.371), 0.018, 0.0, 0.75)
		_front(k, STAHL, Vector3(s * 0.301, 0.604, 0.055), 0.021, 0.015, 10)
	# Geformte Rueckenschale mit hohem Nackenpolster.
	k.push(Vector3(0, 0.832, 0.221), Vector3(10, 0, 0))
	k.mat(GRUEN, 0.32, 0.62)
	k.extrude(PackedVector2Array([
		Vector2(-0.236, -0.346),
		Vector2(-0.288, -0.207),
		Vector2(-0.275, 0.168),
		Vector2(-0.204, 0.286),
		Vector2(-0.145, 0.315),
		Vector2(0.145, 0.315),
		Vector2(0.204, 0.286),
		Vector2(0.275, 0.168),
		Vector2(0.288, -0.207),
		Vector2(0.236, -0.346)
	]), 0.073, 0.012)
	_rundplatte(k, GUMMI, Vector3(0, -0.008, -0.056), 0.467, 0.554, 0.083, 0.075, 0.019)
	for i: int in 5:
		_rundplatte(k, Color("343b38"), Vector3(0, -0.204 + i * 0.095, -0.101), 0.374, 0.087, 0.035, 0.026, 0.009)
	for x: float in [-0.231, 0.231]:
		_rundplatte(k, Color("252d2b"), Vector3(x, -0.047, -0.077), 0.085, 0.431, 0.117, 0.039, 0.013)
	for x: float in [-0.095, 0.095]:
		_box(k, ALU, Vector3(x, 0.306, 0), Vector3(0.025, 0.169, 0.024), 0.004)
	_rundplatte(k, GUMMI, Vector3(0, 0.355, -0.033), 0.367, 0.163, 0.128, 0.05, 0.021)
	_box(k, EISEN, Vector3(0, -0.053, 0.048), Vector3(0.127, 0.502, 0.044), 0.008)
	k.pop()
	# Verstellhebel und aufgerissene linke Armauflage.
	_leitung(k, ALU, PackedVector3Array([
		Vector3(0.189, 0.422, -0.028),
		Vector3(0.289, 0.399, -0.088),
		Vector3(0.319, 0.418, -0.172)
	]), 0.009, 7, 2)
	_box(k, GELB, Vector3(0.318, 0.419, -0.188), Vector3(0.044, 0.036, 0.085), 0.009)
	k.mat(Color("9e8054"), 0.0, 0.96).tube(PackedVector3Array([
		Vector3(-0.317, 0.811, -0.155),
		Vector3(-0.305, 0.811, -0.117),
		Vector3(-0.314, 0.811, -0.083),
		Vector3(-0.296, 0.811, -0.054)
	]), 0.0026, 5)


# Pinnwand mit kartiertem Truemmerfeld.

static func _kartenwand(k: MeshKit) -> void:
	_box(k, EISEN, Vector3(0, 0, 0.009), Vector3(1.8, 1.1, 0.032), 0.006)
	_box(k, Color("8b7959"), Vector3(0, 0, -0.008), Vector3(1.748, 1.048, 0.011), 0.003, 0.0, 0.96)
	_rahmen(k, GRUEN, Vector3(0, 0, -0.003), 1.8, 1.1, 0.035, 0.039, 0.035)
	for x: float in [-0.876, 0.876]:
		for y: float in [-0.524, 0.524]:
			k.mat(ALU, 0.8, 0.43).bolt(Vector3(x, y, -0.023), Vector3.FORWARD, 0.007)
	_box(k, Color("b4b49a"), Vector3(-0.231, 0.012, -0.015), Vector3(1.118, 0.892, 0.003), 0.001, 0.0, 0.91)
	# Entfaerbter Untergrund, wo ein Dokument abgenommen wurde.
	_box(k, Color("c7b58b"), Vector3(0.598, 0.239, -0.015), Vector3(0.391, 0.335, 0.003), 0.001, 0.0, 0.98)
	for x: float in [0.426, 0.768]:
		_front(k, BRAUN, Vector3(x, 0.384, -0.018), 0.005, 0.003, 7, 0.0)
	_box(k, Color("af9a72"), Vector3(0.594, 0.073, -0.018), Vector3(0.385, 0.009, 0.002), 0.0)
	# Koordinatennetz und Legende.
	for i: int in 11:
		_box(k, Color("919c87"), Vector3(-0.737 + i * 0.101, 0.004, -0.018), Vector3(0.0016, 0.791, 0.0015), 0.0)
	for i: int in 9:
		_box(k, Color("919c87"), Vector3(-0.23, -0.386 + i * 0.098, -0.019), Vector3(1.017, 0.0016, 0.0015), 0.0)
	_schrift(k, DUNKELGRUEN, Vector3(-0.564, 0.422, -0.02), "FELD 07", 0.033)
	_schrift(k, EISEN, Vector3(0.156, -0.412, -0.02), "4 KM", 0.018)
	_box(k, EISEN, Vector3(0.161, -0.382, -0.021), Vector3(0.151, 0.005, 0.002), 0.0)

	# Unregelmaessige Felsfragmente entlang eines gebogenen Streubandes.
	for i: int in 31:
		var u := float(i) / 30.0
		var x := -0.707 + u * 0.948
		var y := -0.244 + u * 0.549 + 0.117 * sin(i * 2.39)
		var radius := 0.009 + 0.022 * (0.5 + 0.5 * sin(i * 4.83))
		var umriss := PackedVector2Array()
		for j: int in 7:
			var a := TAU * j / 7.0
			var f := radius * (0.81 + 0.2 * sin(i * 1.12 + j * 5.31))
			umriss.push_back(Vector2(cos(a) * f * 1.45, sin(a) * f))
		k.mat(Color("5b675c") if i % 3 != 0 else Color("78806b"), 0.0, 0.93)
		k.push(Vector3(x, y, -0.021), Vector3(0, 0, i * 37.0))
		k.extrude(umriss, 0.002, 0.0)
		k.pop()

	var punkte := PackedVector3Array([
		Vector3(-0.697, 0.226, -0.025),
		Vector3(-0.458, -0.177, -0.025),
		Vector3(-0.179, 0.058, -0.025),
		Vector3(0.142, 0.304, -0.025),
		Vector3(0.245, -0.239, -0.025),
		Vector3(0.529, -0.092, -0.025),
		Vector3(0.687, -0.32, -0.025)
	])
	for i: int in punkte.size() - 1:
		var a := punkte[i]
		var b := punkte[i + 1]
		var mitte := (a + b) * 0.5 + Vector3(0, -0.019, -0.001)
		k.mat(WEINROT if i < 4 else GELB, 0.0, 0.9).tube(PackedVector3Array([a, mitte, b]), 0.0024, 5)
	k.mat(WEINROT, 0.0, 0.9).tube(PackedVector3Array([
		punkte[1], Vector3(-0.108, -0.266, -0.026), punkte[4]
	]), 0.002, 5)
	for i: int in punkte.size():
		var p := punkte[i]
		_front(k, STAHL, p + Vector3(0, 0, 0.004), 0.005, 0.015, 7, 0.0)
		_front(k, ROT if i % 2 == 0 else GELB, p + Vector3(0, 0, -0.006), 0.011, 0.008, 9)
	_notiz(k, Vector3(0.512, -0.108, -0.019), 0.239, 0.195, -6.0, PAPIER, ROT)
	_notiz(k, Vector3(0.674, -0.336, -0.019), 0.232, 0.16, 8.0, Color("c6c5a6"), GELB)
	_notiz(k, Vector3(-0.659, -0.335, -0.024), 0.188, 0.119, -12.0, Color("d4b989"), GRUEN)
	for x: float in [-0.764, 0.301]:
		for y: float in [-0.409, 0.432]:
			_front(k, Color("927446"), Vector3(x, y, -0.022), 0.009, 0.009, 8)


# Frischwasserspeicher mit Füllstandsanzeige.

static func _wassertank(k: MeshKit) -> void:
	for x: float in [-0.305, 0.305]:
		_box(k, GRUEN, Vector3(x, 0.626, 0.235), Vector3(0.08, 1.217, 0.081), 0.007)
		for y: float in [0.089, 1.164]:
			_box(k, EISEN, Vector3(x, y, 0.256), Vector3(0.164, 0.094, 0.073), 0.006)
			k.mat(ALU, 0.75, 0.48).bolt(Vector3(x, y, 0.217), Vector3.FORWARD, 0.013)
	_box(k, EISEN, Vector3(0, 0.044, 0.029), Vector3(0.8, 0.088, 0.501), 0.009)
	k.push(Vector3(0, 0, 0.021), Vector3.ZERO, Vector3(1.0, 1.0, 0.648))
	k.mat(Color("b7bda1"), 0.18, 0.65)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.081),
		Vector2(0.235, 0.081),
		Vector2(0.315, 0.105),
		Vector2(0.367, 0.157),
		Vector2(0.382, 0.221),
		Vector2(0.382, 1.049),
		Vector2(0.372, 1.101),
		Vector2(0.326, 1.157),
		Vector2(0.249, 1.196),
		Vector2(0.116, 1.215),
		Vector2(0, 1.215)
	]), 32, 48.0)
	for y: float in [0.27, 0.981]:
		k.mat(GRUEN, 0.54, 0.57)
		k.push(Vector3(0, y, 0))
		k.lathe(PackedVector2Array([
			Vector2(0.377, -0.033),
			Vector2(0.395, -0.033),
			Vector2(0.396, 0.033),
			Vector2(0.377, 0.033),
			Vector2(0.377, -0.033)
		]), 32)
		k.pop()
	k.pop()
	_zyl(k, EISEN, Vector3(0, 1.226, 0.021), 0.113, 0.051, 20)
	_zyl(k, GRUEN, Vector3(0, 1.269, 0.021), 0.134, 0.062, 20, 0.008)
	for i: int in 8:
		k.push(Vector3(0, 1.27, 0.021), Vector3(0, i * 45, 0))
		_box(k, DUNKELGRUEN, Vector3(0.13, 0, 0), Vector3(0.021, 0.044, 0.029), 0.003)
		k.pop()

	# Schauglas mit zwei Schutzstaeben und dunklem Wasserstand.
	_box(k, EISEN, Vector3(-0.152, 0.64, -0.218), Vector3(0.139, 0.769, 0.041), 0.012)
	_box(k, CREME, Vector3(-0.152, 0.64, -0.242), Vector3(0.11, 0.723, 0.011), 0.004)
	_zyl(k, Color("789c96"), Vector3(-0.166, 0.645, -0.265), 0.021, 0.674, 12, 0.002, 0.15)
	_zyl(k, Color("345d5d"), Vector3(-0.166, 0.489, -0.266), 0.022, 0.361, 12, 0.002, 0.08)
	_zyl(k, Color("90b4a3"), Vector3(-0.166, 0.672, -0.266), 0.023, 0.01, 12)
	for x: float in [-0.2, -0.132]:
		_zyl(k, ALU, Vector3(x, 0.64, -0.282), 0.005, 0.692, 8, 0.0)
	for y: float in [0.296, 0.984]:
		_box(k, GRUEN, Vector3(-0.166, y, -0.261), Vector3(0.099, 0.053, 0.076), 0.006)
		_front(k, STAHL, Vector3(-0.166, y, -0.306), 0.015, 0.024, 8)
	for i: int in 13:
		var w := 0.026 if i % 3 == 0 else 0.015
		_box(k, SCHWARZ, Vector3(-0.109, 0.333 + i * 0.051, -0.251), Vector3(w, 0.004, 0.003), 0.0)
	_box(k, GRUEN, Vector3(0.107, 0.76, -0.222), Vector3(0.232, 0.133, 0.018), 0.005)
	_schrift(k, ELFENBEIN, Vector3(0.107, 0.78, -0.234), "H2O", 0.046)
	_schrift(k, CREME, Vector3(0.107, 0.731, -0.234), "180 L", 0.022)

	# Auslaufhahn mit Handrad und abgewinkelter Tueller.
	_front(k, EISEN, Vector3(0.103, 0.297, -0.233), 0.066, 0.064, 16)
	_front(k, Color("a68750"), Vector3(0.103, 0.297, -0.287), 0.035, 0.086, 12)
	_zyl(k, Color("9c7c49"), Vector3(0.103, 0.327, -0.32), 0.032, 0.088, 12)
	_zyl(k, STAHL, Vector3(0.103, 0.392, -0.32), 0.012, 0.058, 10)
	k.mat(WEINROT, 0.38, 0.61).push(Vector3(0.103, 0.425, -0.32))
	k.torus(0.061, 0.009, 20, 7)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		k.box(Vector3(0.112, 0.012, 0.012), 0.003)
		k.pop()
	k.pop()
	_leitung(k, Color("a98b54"), PackedVector3Array([
		Vector3(0.103, 0.294, -0.317),
		Vector3(0.103, 0.284, -0.366),
		Vector3(0.103, 0.254, -0.384),
		Vector3(0.103, 0.194, -0.384)
	]), 0.021, 10, 3)
	_zyl(k, EISEN, Vector3(0.103, 0.195, -0.384), 0.029, 0.037, 12)
	_zyl(k, SCHWARZ, Vector3(0.103, 0.174, -0.384), 0.02, 0.008, 12, 0.0)
	_rostfahne(k, Vector3(0.216, 0.946, -0.191), 0.022, 0.144)


# Deckenmontage. Die leuchtende Flaeche liegt an der Unterseite.

static func _deckenleuchte(k: MeshKit) -> void:
	_box(k, GRUEN, Vector3(0, 0.095, 0), Vector3(1.2, 0.05, 0.3), 0.01, 0.46)
	_box(k, EISEN, Vector3(0, 0.068, 0), Vector3(1.166, 0.035, 0.275), 0.007)
	_box(k, GUMMI, Vector3(0, 0.052, 0), Vector3(1.121, 0.023, 0.239), 0.006)
	k.mat(WARM, 0.02, 0.39, 0.84)
	k.box(Vector3(1.089, 0.03, 0.212), 0.009, Vector3(0, 0.037, 0))
	for z: float in [-0.066, 0.0, 0.066]:
		k.mat(Color("ffedc7"), 0.0, 0.33, 0.93)
		k.push_dir(Vector3(0, 0.027, z), Vector3.RIGHT)
		k.cyl(0.012, 1.055, 10, 0.002)
		k.pop()
	for z: float in [-0.124, 0.124]:
		_box(k, ALU, Vector3(0, 0.032, z), Vector3(1.146, 0.048, 0.015), 0.003, 0.72)
	for x: float in [-0.562, 0.562]:
		_box(k, CREME, Vector3(x, 0.04, 0), Vector3(0.045, 0.069, 0.268), 0.006)
		for z: float in [-0.098, 0.098]:
			k.mat(EISEN, 0.76, 0.46).bolt(Vector3(x, 0.006, z), Vector3.DOWN, 0.007)
	# Zweiteiliges Schutzgitter mit einer eingedrueckten Querstrebe.
	for i: int in 13:
		var x := -0.518 + i * 0.0863
		var versatz := 0.012 if i == 9 else 0.0
		k.mat(STAHL, 0.74, 0.46).tube(PackedVector3Array([
			Vector3(x, 0.042, -0.125),
			Vector3(x, 0.011, -0.116),
			Vector3(x + versatz, 0.006 + versatz, -0.038),
			Vector3(x + versatz * 0.45, 0.006, 0.071),
			Vector3(x, 0.011, 0.116),
			Vector3(x, 0.042, 0.125)
		]), 0.0045, 6)
	for z: float in [-0.075, 0.0, 0.075]:
		k.mat(STAHL, 0.76, 0.44).push_dir(Vector3(0, 0.005, z), Vector3.RIGHT)
		k.cyl(0.0045, 1.113, 8, 0.0)
		k.pop()
	for x: float in [-0.461, 0.461]:
		_box(k, EISEN, Vector3(x, 0.11, 0), Vector3(0.089, 0.02, 0.294), 0.004)
		for z: float in [-0.137, 0.137]:
			_box(k, GELB if x < 0 else ALU, Vector3(x, 0.067, z), Vector3(0.053, 0.044, 0.018), 0.003)
	_schrift(k, CREME, Vector3(-0.33, 0.095, -0.152), "L-12", 0.019)

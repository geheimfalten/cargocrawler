extends RefCounted

const STAHL := Color("637476")
const EISEN := Color("354347")
const BLANK := Color("abb1a6")
const GUMMI := Color("222b2b")
const SCHWARZ := Color("141e20")
const GRUEN := Color("286052")
const HELLGRUEN := Color("50816b")
const ROST := Color("a64732")
const ROT := Color("c45336")
const SENF := Color("d5a038")
const GELB := Color("f1bd38")
const CREME := Color("e6d9b8")
const MESSING := Color("b18c4f")
const HOLZ := Color("986341")
const HOLZ_HELL := Color("b47e50")
const HOLZ_DUNKEL := Color("71482f")
const LEDER := Color("654334")
const GURT := Color("9b692e")
const GLAS := Color("102b2b")
const LICHT := Color("ffbf68")
const MINT := Color("83e7b0")
const PAPIER := Color("e8dbb5")
const TINTE := Color("34454a")
const U := Vector3.UP
const F := Vector3.FORWARD
const Z := Vector3.BACK
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return [
		"hl_theke",
		"hl_kasse",
		"hl_schwingwaage",
		"hl_kassentor",
		"hl_leuchtschild",
		"hl_tauschtisch",
		"hl_schuldenbuch",
		"hl_markise"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"hl_theke": _theke(k)
		"hl_kasse": _kasse(k)
		"hl_schwingwaage": _schwingwaage(k)
		"hl_kassentor": _kassentor(k)
		"hl_leuchtschild": _leuchtschild(k)
		"hl_tauschtisch": _tauschtisch(k)
		"hl_schuldenbuch": _schuldenbuch(k)
		"hl_markise": _markise(k)
	return k.recenter()


# Gemeinsame Beschlaege der Haendlerschiffe.
static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase: float = 0.006, metall: float = 0.36, rau: float = 0.55) -> void:
	k.mat(c, metall, rau).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n: int = 16, fase: float = 0.002) -> void:
	k.mat(c, 0.58, 0.42).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _stange(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, n: int = 10) -> void:
	k.mat(c, 0.55, 0.46).push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, minf(r * 0.18, 0.002))
	k.pop()


static func _rohr(k: MeshKit, c: Color, punkte: PackedVector3Array, r: float, n: int = 8) -> void:
	k.mat(c, 0.43, 0.48).tube(punkte, r, n)


static func _ring(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, draht: float, seg: int = 16, seiten: int = 6) -> void:
	k.mat(c, 0.68, 0.39).push_dir(p, achse).torus(r, draht, seg, seiten).pop()


static func _bolzen(k: MeshKit, p: Vector3, normal: Vector3, r: float = 0.009) -> void:
	k.mat(BLANK, 0.75, 0.38).bolt(p - normal * r * 0.23, normal, r)


static func _schrift(k: MeshKit, wort: String, p: Vector3, h: float, c: Color = CREME, glow: float = 0.0) -> void:
	k.mat(c, 0.04, 0.62, glow).push(p, Vector3(0, 180, 0))
	k.label(wort, h)
	k.pop()


static func _rundblech(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, r: float) -> void:
	k.mat(c, 0.38, 0.49).push(p)
	k.extrude(MeshKit.round_rect(w, h, r, 3), d, minf(0.004, d * 0.18))
	k.pop()


static func _rahmen(k: MeshKit, c: Color, p: Vector3, w: float, h: float, rand: float, d: float, r: float) -> void:
	k.mat(c, 0.53, 0.42).push(p)
	k.frame(MeshKit.round_rect(w, h, r, 3), MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, maxf(0.001, r - rand), 3), d)
	k.pop()


# Bezugspunkt ist die Oberseite des Gehaeuses.
# Der gelbe Bund hat 50 mm Aussenradius, die Muendung liegt 50 mm darueber.
static func _stutzen(k: MeshKit, y: float) -> void:
	k.push(Vector3(0, y, 0))
	_c(k, EISEN, Vector3(0, 0.006, 0), U, 0.059, 0.016, 8, 0.002)
	_c(k, GELB, Vector3(0, 0.022, 0), U, 0.05, 0.020, 20, 0.002)
	k.mat(STAHL, 0.75, 0.36)
	k.lathe(PackedVector2Array([
		Vector2(0.042, 0.029),
		Vector2(0.042, 0.045),
		Vector2(0.038, 0.050),
		Vector2(0.028, 0.050),
		Vector2(0.025, 0.046),
		Vector2(0.025, 0.030),
		Vector2(0.042, 0.029)
	]), 20)
	_c(k, SCHWARZ, Vector3(0, 0.032, 0), U, 0.026, 0.004, 16, 0.0)
	for a: int in 3:
		var t := TAU * float(a) / 3.0
		_c(k, MESSING, Vector3(cos(t) * 0.013, 0.037, sin(t) * 0.013), U, 0.0035, 0.008, 8, 0.0006)
	k.pop()


# Flacher Textilgurt zwischen zwei Punkten. Die lokale X-Achse gibt die Breite an.
static func _band(k: MeshKit, c: Color, a: Vector3, b: Vector3, breite: float, dicke: float, quer: Vector3 = X) -> void:
	var laengs := (b - a).normalized()
	var normal := quer.cross(laengs).normalized()
	var seitlich := laengs.cross(normal).normalized()
	k.push_x(Transform3D(Basis(seitlich, laengs, normal), (a + b) * 0.5))
	_b(k, c, Vector3.ZERO, Vector3(breite, a.distance_to(b) + 0.001, dicke), minf(0.0015, dicke * 0.3), 0.0, 0.89)
	k.pop()


static func _griff(k: MeshKit, p: Vector3, breite: float, tiefe: float, r: float, c: Color) -> void:
	var s := breite * 0.5
	k.push(p)
	_rohr(k, c, MeshKit.smooth_points(PackedVector3Array([
		Vector3(-s, 0, 0),
		Vector3(-s, 0, -tiefe * 0.65),
		Vector3(-s + r * 1.8, 0, -tiefe),
		Vector3(s - r * 1.8, 0, -tiefe),
		Vector3(s, 0, -tiefe * 0.65),
		Vector3(s, 0, 0)
	]), 3), r, 8)
	for seite: float in [-1.0, 1.0]:
		_c(k, EISEN, Vector3(s * seite, 0, -0.003), F, r * 1.65, 0.012, 10, 0.001)
	k.pop()


# -------------------------------------------------------------------------------
# Ladentheke. Die drei Faecher sind nach +Z offen.
# -------------------------------------------------------------------------------

static func _theke(k: MeshKit) -> void:
	# Durchgehender Sockel mit zurueckgesetzter Schattenfuge.
	_b(k, EISEN, Vector3(0, -0.515, 0), Vector3(2.56, 0.070, 0.654), 0.014)
	_b(k, STAHL, Vector3(0, -0.465, 0), Vector3(2.58, 0.054, 0.674), 0.009)
	_b(k, GRUEN, Vector3(0, -0.026, -0.310), Vector3(2.54, 0.842, 0.046), 0.009)

	for s: float in [-1.0, 1.0]:
		_b(k, GRUEN, Vector3(s * 1.258, -0.024, 0), Vector3(0.064, 0.848, 0.654), 0.012)
		_b(k, STAHL, Vector3(s * 1.263, -0.030, 0.325), Vector3(0.068, 0.838, 0.026), 0.005)
		_b(k, EISEN, Vector3(s * 1.264, -0.484, 0.308), Vector3(0.066, 0.095, 0.068), 0.008)

	for x: float in [-0.415, 0.415]:
		_b(k, STAHL, Vector3(x, -0.025, 0.008), Vector3(0.035, 0.836, 0.630), 0.005)
		_b(k, HELLGRUEN, Vector3(x, -0.024, 0.324), Vector3(0.049, 0.842, 0.028), 0.004)

	# Eigene Boeden und niedrige Anschlagleisten, keine geschlossenen Einsatzkaesten.
	for i: int in 3:
		var x := float(i - 1) * 0.827
		_b(k, Color("7d8981"), Vector3(x, -0.425, 0.010), Vector3(0.786, 0.026, 0.612), 0.004)
		_b(k, MESSING, Vector3(x, -0.402, 0.315), Vector3(0.790, 0.042, 0.024), 0.004)
		_b(k, HOLZ_DUNKEL, Vector3(x, 0.341, 0.306), Vector3(0.786, 0.073, 0.048), 0.005, 0.0, 0.82)
		_b(k, CREME, Vector3(x, 0.342, 0.333), Vector3(0.125, 0.042, 0.008), 0.002)
		k.mat(TINTE, 0.0, 0.7).push(Vector3(x, 0.342, 0.338))
		k.label("0" + str(i + 1), 0.027)
		k.pop()
		for s: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(x + s * 0.353, -0.353, 0.310), Vector3(0.038, 0.088, 0.038), 0.005)
			_ring(k, BLANK, Vector3(x + s * 0.353, -0.328, 0.340), X, 0.022, 0.005, 12, 5)

	# Alte Bohlen auf der Kundenseite, mit versetzten Stoessen.
	for i: int in 5:
		var y := -0.331 + float(i) * 0.145
		var stoss := -0.62 + float((i * 3) % 5) * 0.305
		var farbe := HOLZ if i % 2 == 0 else HOLZ_HELL
		var links := stoss + 1.205
		var rechts := 1.205 - stoss
		_b(k, farbe, Vector3(-1.205 + links * 0.5, y, -0.340), Vector3(links - 0.005, 0.138, 0.036), 0.005, 0.0, 0.84)
		_b(k, HOLZ if i % 3 == 0 else HOLZ_DUNKEL, Vector3(stoss + rechts * 0.5, y, -0.340), Vector3(rechts - 0.005, 0.138, 0.036), 0.005, 0.0, 0.83)

	for x: float in [-1.216, -0.414, 0.414, 1.216]:
		_b(k, GRUEN, Vector3(x, -0.037, -0.358), Vector3(0.060, 0.797, 0.033), 0.006)
		for y: float in [-0.377, 0.291]:
			_bolzen(k, Vector3(x, y, -0.3745), F, 0.011)

	# Reparaturblech und handgemaltes Kassenzeichen.
	_b(k, ROST, Vector3(0.775, -0.206, -0.363), Vector3(0.384, 0.184, 0.020), 0.008)
	for x: float in [0.616, 0.934]:
		for y: float in [-0.267, -0.145]:
			_bolzen(k, Vector3(x, y, -0.373), F, 0.008)
	_rundblech(k, GRUEN, Vector3(0, 0.058, -0.370), 0.650, 0.220, 0.025, 0.036)
	_schrift(k, "KASSE", Vector3(0, 0.070, -0.384), 0.098)
	_b(k, SENF, Vector3(0, -0.012, -0.384), Vector3(0.459, 0.009, 0.005), 0.001)

	# Platte aus vier unterschiedlich breiten alten Dielen.
	_b(k, EISEN, Vector3(0, 0.381, 0), Vector3(2.596, 0.062, 0.684), 0.012)
	for i: int in 4:
		var z := -0.240 + float(i) * 0.160
		var farbe := HOLZ_HELL if i == 1 or i == 3 else HOLZ
		_b(k, farbe, Vector3(0, 0.427, z), Vector3(2.525, 0.057, 0.155), 0.006, 0.0, 0.78)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 1.278, 0.420, 0), Vector3(0.044, 0.082, 0.680), 0.008)
		_b(k, MESSING, Vector3(0, 0.417, s * 0.330), Vector3(2.514, 0.067, 0.026), 0.005)

	# Handlaeufe mit isolierten Griffstrecken, beidseitig abgestuetzt.
	for s: float in [-1.0, 1.0]:
		var z := s * 0.380
		_stange(k, BLANK, Vector3(-1.218, 0.304, z), Vector3(1.218, 0.304, z), 0.016, 12)
		for x: float in [-1.190, -0.414, 0.414, 1.190]:
			_stange(k, STAHL, Vector3(x, 0.337, s * 0.316), Vector3(x, 0.304, z), 0.017, 8)
			_c(k, MESSING, Vector3(x, 0.304, z), X, 0.020, 0.045, 12, 0.002)
		for x: float in [-0.800, 0.0, 0.800]:
			_c(k, GUMMI, Vector3(x, 0.304, z), X, 0.020, 0.458, 12, 0.002)

	# Flache, innen ausgedrehte Zahlschale mit Haltefeder.
	k.push(Vector3(-0.783, 0.4555, -0.058), Vector3.ZERO, Vector3(1.22, 1, 0.88))
	k.mat(MESSING, 0.76, 0.35).lathe(PackedVector2Array([
		Vector2(0, 0.000),
		Vector2(0.107, 0.000),
		Vector2(0.125, 0.011),
		Vector2(0.145, 0.054),
		Vector2(0.145, 0.063),
		Vector2(0.140, 0.068),
		Vector2(0.132, 0.066),
		Vector2(0.111, 0.023),
		Vector2(0.101, 0.017),
		Vector2(0, 0.017)
	]), 24)
	k.pop()
	_b(k, GRUEN, Vector3(-0.783, 0.481, 0.076), Vector3(0.098, 0.051, 0.038), 0.005)
	_rohr(k, BLANK, PackedVector3Array([
		Vector3(-0.811, 0.492, 0.076),
		Vector3(-0.811, 0.525, 0.045),
		Vector3(-0.811, 0.544, -0.013),
		Vector3(-0.755, 0.544, -0.013),
		Vector3(-0.755, 0.525, 0.045),
		Vector3(-0.755, 0.492, 0.076)
	]), 0.006, 8)

	for x: float in [-1.156, 0.452, 1.157]:
		for z: float in [-0.234, 0.234]:
			_b(k, EISEN, Vector3(x, 0.463, z), Vector3(0.089, 0.018, 0.048), 0.004)
			_ring(k, MESSING, Vector3(x, 0.480, z), Z, 0.022, 0.005, 12, 5)


# -------------------------------------------------------------------------------
# Registrierkasse. Das Glas bleibt frei fuer die Anzeige des Spiels.
# -------------------------------------------------------------------------------

static func _kasse(k: MeshKit) -> void:
	# Gussfuss und hinterer Maschinenblock.
	_b(k, GUMMI, Vector3(0, -0.359, 0.037), Vector3(0.680, 0.032, 0.502), 0.009)
	_b(k, EISEN, Vector3(0, -0.322, 0.035), Vector3(0.700, 0.066, 0.530), 0.012)
	_b(k, GRUEN, Vector3(0, -0.189, 0.116), Vector3(0.674, 0.268, 0.368), 0.021)
	_b(k, STAHL, Vector3(0, -0.092, 0.017), Vector3(0.684, 0.071, 0.498), 0.012)
	_b(k, MESSING, Vector3(0, -0.124, -0.227), Vector3(0.652, 0.018, 0.025), 0.003)

	# Ausgezogene Schublade mit offenen Muenzfaechern und Federklammern.
	_b(k, EISEN, Vector3(0, -0.219, -0.079), Vector3(0.605, 0.142, 0.037), 0.006)
	_b(k, STAHL, Vector3(0, -0.285, -0.173), Vector3(0.582, 0.019, 0.231), 0.003)
	for s: float in [-1.0, 1.0]:
		_b(k, BLANK, Vector3(s * 0.286, -0.235, -0.173), Vector3(0.014, 0.104, 0.229), 0.003)
		_b(k, EISEN, Vector3(s * 0.311, -0.252, -0.131), Vector3(0.023, 0.028, 0.209), 0.003)
	for x: float in [-0.144, 0.0, 0.144]:
		_b(k, STAHL, Vector3(x, -0.246, -0.186), Vector3(0.009, 0.069, 0.187), 0.002)
	for x: float in [-0.216, -0.072, 0.072, 0.216]:
		_rohr(k, MESSING, PackedVector3Array([
			Vector3(x - 0.022, -0.260, -0.098),
			Vector3(x - 0.022, -0.207, -0.124),
			Vector3(x - 0.022, -0.250, -0.228),
			Vector3(x + 0.022, -0.250, -0.228),
			Vector3(x + 0.022, -0.207, -0.124),
			Vector3(x + 0.022, -0.260, -0.098)
		]), 0.003, 5)
	_rundblech(k, ROST, Vector3(0, -0.229, -0.283), 0.612, 0.128, 0.034, 0.017)
	_rahmen(k, MESSING, Vector3(0, -0.229, -0.297), 0.303, 0.072, 0.009, 0.006, 0.016)
	_b(k, GUMMI, Vector3(0, -0.229, -0.297), Vector3(0.268, 0.044, 0.005), 0.002)
	_b(k, BLANK, Vector3(0, -0.218, -0.298), Vector3(0.210, 0.012, 0.004), 0.001)
	for x: float in [-0.267, 0.267]:
		_c(k, MESSING, Vector3(x, -0.229, -0.297), F, 0.015, 0.006, 12, 0.001)
		_b(k, SCHWARZ, Vector3(x, -0.229, -0.299), Vector3(0.003, 0.013, 0.002), 0.0005)

	# Schraeges Tastenpult vor dem unteren Rand des Anzeigekastens.
	k.push(Vector3(0, -0.066, -0.167), Vector3(-20, 0, 0))
	_b(k, EISEN, Vector3.ZERO, Vector3(0.632, 0.057, 0.211), 0.010)
	_b(k, GRUEN, Vector3(0, 0.028, 0), Vector3(0.607, 0.013, 0.192), 0.004)
	for reihe: int in 3:
		for spalte: int in 8:
			var x := -0.249 + float(spalte) * 0.071
			var z := -0.060 + float(reihe) * 0.060
			var farbe := CREME
			if spalte == 0:
				farbe = ROST
			elif spalte == 7:
				farbe = SENF
			elif spalte == 6:
				farbe = HELLGRUEN
			_c(k, SCHWARZ, Vector3(x, 0.038, z), U, 0.020, 0.012, 8, 0.0)
			_c(k, farbe, Vector3(x, 0.049, z), U, 0.023, 0.016, 10, 0.002)
			k.mat(TINTE if spalte > 0 else CREME, 0.0, 0.68)
			k.push(Vector3(x, 0.0578, z), Vector3(-90, 180, 0))
			k.label(str((reihe * 8 + spalte) % 10), 0.017)
			k.pop()
	k.pop()

	# Einteiliges Gussteil mit gerundeten Schultern.
	_rundblech(k, GRUEN, Vector3(0, 0.141, 0.035), 0.662, 0.368, 0.465, 0.052)
	_rundblech(k, EISEN, Vector3(0, 0.150, -0.225), 0.642, 0.350, 0.121, 0.035)
	_rahmen(k, MESSING, Vector3(0, 0.160, -0.285), 0.578, 0.329, 0.012, 0.019, 0.026)
	_rahmen(k, GUMMI, Vector3(0, 0.160, -0.290), 0.551, 0.317, 0.008, 0.015, 0.012)

	# Exakt 520 x 300 mm. Vorderseite z = -0.300, Mittelpunkt y = 0.160.
	k.mat(GLAS, 0.12, 0.16).box(Vector3(0.520, 0.300, 0.014), 0.0, Vector3(0, 0.160, -0.293))

	# Rueckseitige Wartungsklappe mit Luftschlitzen und Typenschild.
	_rundblech(k, HELLGRUEN, Vector3(0, 0.133, 0.271), 0.524, 0.271, 0.026, 0.025)
	for i: int in 5:
		_b(k, EISEN, Vector3(-0.061, 0.088 + float(i) * 0.029, 0.284), Vector3(0.303, 0.012, 0.009), 0.002)
		_b(k, STAHL, Vector3(-0.061, 0.094 + float(i) * 0.029, 0.290), Vector3(0.307, 0.008, 0.012), 0.002)
	_b(k, CREME, Vector3(0.171, 0.129, 0.285), Vector3(0.104, 0.081, 0.009), 0.002)
	k.mat(TINTE, 0.0, 0.65).push(Vector3(0.171, 0.129, 0.2905))
	k.label("K-7", 0.025)
	k.pop()
	for x: float in [-0.233, 0.233]:
		for y: float in [0.024, 0.242]:
			_bolzen(k, Vector3(x, y, 0.284), Z, 0.007)

	# Kurbel rechts aus Sicht des Kunden, mit drehbarer Holzrolle.
	_c(k, EISEN, Vector3(-0.332, -0.021, 0.074), X, 0.076, 0.036, 20, 0.004)
	_c(k, MESSING, Vector3(-0.351, -0.021, 0.074), X, 0.056, 0.016, 18)
	_c(k, BLANK, Vector3(-0.364, -0.021, 0.074), X, 0.026, 0.026, 12)
	_stange(k, ROST, Vector3(-0.370, -0.021, 0.074), Vector3(-0.370, -0.139, -0.017), 0.015, 8)
	_c(k, MESSING, Vector3(-0.374, -0.139, -0.017), X, 0.023, 0.040, 12)
	_c(k, HOLZ_HELL, Vector3(-0.388, -0.139, -0.017), X, 0.029, 0.024, 14, 0.004)
	_c(k, MESSING, Vector3(0.338, -0.027, 0.077), X, 0.046, 0.024, 16)
	_c(k, EISEN, Vector3(0.366, -0.027, 0.077), X, 0.031, 0.040, 12)
	_c(k, SENF, Vector3(0.391, -0.027, 0.077), X, 0.025, 0.018, 12)
	_stutzen(k, 0.325)


# -------------------------------------------------------------------------------
# Schwingwaage. Acht unabhaengige, diagonal angelenkte Schraubenfedern.
# -------------------------------------------------------------------------------

static func _feder(k: MeshKit, a: Vector3, b: Vector3) -> void:
	var laenge := a.distance_to(b)
	var punkte := PackedVector3Array()
	k.push_dir(a, b - a)
	punkte.push_back(Vector3.ZERO)
	punkte.push_back(Vector3(0, 0.025, 0))
	punkte.push_back(Vector3(0.024, 0.036, 0))
	for i: int in 41:
		var f := float(i) / 40.0
		var t := f * TAU * 5.0
		punkte.push_back(Vector3(0.027 * cos(t), lerpf(0.042, laenge - 0.042, f), 0.027 * sin(t)))
	punkte.push_back(Vector3(0.024, laenge - 0.036, 0))
	punkte.push_back(Vector3(0, laenge - 0.025, 0))
	punkte.push_back(Vector3(0, laenge, 0))
	k.mat(BLANK, 0.81, 0.32).tube(punkte, 0.0065, 5)
	_c(k, SENF, Vector3(0, 0.012, 0), U, 0.021, 0.027, 8, 0.002)
	_c(k, EISEN, Vector3(0, laenge - 0.012, 0), U, 0.021, 0.027, 8, 0.002)
	k.pop()


static func _instrument(k: MeshKit) -> void:
	# Lokales +Z zeigt nach aussen.
	_c(k, EISEN, Vector3(0, 0, -0.025), Z, 0.224, 0.096, 28, 0.009)
	_c(k, MESSING, Vector3(0, 0, 0.020), Z, 0.211, 0.028, 28, 0.004)
	_c(k, CREME, Vector3(0, 0, 0.036), Z, 0.192, 0.010, 28, 0.001)
	_ring(k, STAHL, Vector3(0, 0, 0.044), Z, 0.201, 0.008, 28, 6)

	for i: int in 31:
		var t := deg_to_rad(-125.0 + float(i) * 250.0 / 30.0)
		var gross := i % 5 == 0
		var l := 0.031 if gross else 0.016
		var r := 0.172 - l * 0.5
		k.push(Vector3(sin(t) * r, cos(t) * r, 0.043), Vector3(0, 0, -rad_to_deg(t)))
		_b(k, ROST if i >= 26 else TINTE, Vector3.ZERO, Vector3(0.006 if gross else 0.003, l, 0.003), 0.0)
		k.pop()

	for i: int in 7:
		var t := deg_to_rad(-125.0 + float(i) * 250.0 / 6.0)
		k.mat(TINTE, 0.0, 0.7).push(Vector3(sin(t) * 0.119, cos(t) * 0.119, 0.043))
		k.label(str(i * 5), 0.022)
		k.pop()
	k.mat(GRUEN, 0.0, 0.7).push(Vector3(0, -0.078, 0.043))
	k.label("KG", 0.030)
	k.pop()
	k.push(Vector3(0, 0, 0.050), Vector3(0, 0, -34))
	k.mat(ROST, 0.42, 0.42).extrude(PackedVector2Array([
		Vector2(-0.010, -0.043),
		Vector2(0.010, -0.043),
		Vector2(0.005, 0.098),
		Vector2(0, 0.154),
		Vector2(-0.005, 0.098)
	]), 0.008, 0.001)
	k.pop()
	_c(k, EISEN, Vector3(0, 0, 0.055), Z, 0.022, 0.016, 12)
	_c(k, MESSING, Vector3(0, 0, 0.063), Z, 0.012, 0.008, 10)


static func _schwingwaage(k: MeshKit) -> void:
	# Aeusserer Messrahmen mit durchlaufenden Eckholmen.
	for x: float in [-0.691, 0.691]:
		for z: float in [-0.691, 0.691]:
			_b(k, GRUEN, Vector3(x, -0.025, z), Vector3(0.088, 1.550, 0.088), 0.012)
			for y: float in [-0.787, 0.737]:
				_b(k, EISEN, Vector3(x, y, z), Vector3(0.118, 0.126, 0.118), 0.014)
				if z < 0:
					_bolzen(k, Vector3(x, y, -0.750), F, 0.012)
	for y: float in [-0.789, 0.739]:
		for s: float in [-1.0, 1.0]:
			_b(k, STAHL, Vector3(0, y, s * 0.691), Vector3(1.370, 0.084, 0.087), 0.009)
			_b(k, STAHL, Vector3(s * 0.691, y, 0), Vector3(0.087, 0.084, 1.370), 0.009)
			_b(k, SENF, Vector3(s * 0.523, y, -0.736), Vector3(0.136, 0.066, 0.016), 0.003)

	_b(k, EISEN, Vector3(0, 0.742, 0), Vector3(0.150, 0.086, 1.359), 0.009)
	_b(k, GRUEN, Vector3(0, 0.770, 0), Vector3(0.259, 0.060, 0.239), 0.013)
	_stutzen(k, 0.800)

	# Freier Korb von 900 mm Kantenlaenge. Die Vorderseite hat nur einen Rand.
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_stange(k, ROST, Vector3(-0.435, s * 0.435, t * 0.435), Vector3(0.435, s * 0.435, t * 0.435), 0.015, 8)
			_stange(k, ROST, Vector3(s * 0.435, -0.435, t * 0.435), Vector3(s * 0.435, 0.435, t * 0.435), 0.015, 8)
			_stange(k, ROST, Vector3(s * 0.435, t * 0.435, -0.435), Vector3(s * 0.435, t * 0.435, 0.435), 0.015, 8)

	for i: int in 5:
		var p := -0.29 + float(i) * 0.145
		for s: float in [-1.0, 1.0]:
			_rohr(k, BLANK, PackedVector3Array([
				Vector3(s * 0.435, p, -0.435),
				Vector3(s * 0.435, p, 0.435)
			]), 0.006, 6)
			_rohr(k, STAHL, PackedVector3Array([
				Vector3(p, s * 0.435, -0.435),
				Vector3(p, s * 0.435, 0.435)
			]), 0.007, 6)
		_rohr(k, BLANK, PackedVector3Array([
			Vector3(p, -0.435, 0.435),
			Vector3(p, 0.435, 0.435)
		]), 0.006, 6)
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(-0.435, p, 0.435),
			Vector3(0.435, p, 0.435)
		]), 0.006, 6)

	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var innen := Vector3(x * 0.435, y * 0.435, z * 0.435)
				var aussen := Vector3(x * 0.675, y * 0.738 - 0.025, z * 0.675)
				_b(k, EISEN, innen, Vector3(0.046, 0.046, 0.046), 0.006)
				_feder(k, innen, aussen)

	# Seitliche Gummizuege und eingehakte Spanner liegen ausserhalb der Einfuelloeffnung.
	for s: float in [-1.0, 1.0]:
		_rohr(k, GUMMI, PackedVector3Array([
			Vector3(s * 0.435, -0.422, -0.391),
			Vector3(s * 0.451, 0.0, -0.029),
			Vector3(s * 0.435, 0.422, 0.381)
		]), 0.010, 6)
		_b(k, SENF, Vector3(s * 0.444, 0.0, -0.029), Vector3(0.032, 0.064, 0.057), 0.005)

	# Die seitliche Messuhr ist fest mit dem aeusseren Rahmen verbunden.
	_b(k, EISEN, Vector3(-0.659, 0, 0), Vector3(0.048, 0.103, 1.340), 0.008)
	_b(k, GRUEN, Vector3(-0.639, 0, 0), Vector3(0.098, 0.348, 0.343), 0.014)
	k.push(Vector3(-0.683, 0, 0), Vector3(0, -90, 0))
	_instrument(k)
	k.pop()
	_b(k, GRUEN, Vector3(0, -0.785, -0.737), Vector3(0.552, 0.097, 0.023), 0.005)
	_schrift(k, "MASSE", Vector3(0, -0.785, -0.750), 0.054)


# -------------------------------------------------------------------------------
# Kassentor. Durchgang x = +/-0.85, y = +/-0.95, ueber die gesamte Tiefe frei.
# -------------------------------------------------------------------------------

static func _kassentor(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 1.000
		_b(k, EISEN, Vector3(x, -0.025, 0), Vector3(0.300, 2.242, 0.428), 0.022)
		_b(k, GRUEN, Vector3(x, 0, -0.203), Vector3(0.270, 1.938, 0.066), 0.014)
		_b(k, GRUEN, Vector3(x, 0, 0.203), Vector3(0.270, 1.938, 0.066), 0.014)
		# Edelstahlleisten an der Durchflugkante.
		_b(k, BLANK, Vector3(s * 0.866, 0, 0), Vector3(0.032, 1.902, 0.390), 0.005)
		for z: float in [-0.226, 0.226]:
			_b(k, GUMMI, Vector3(x, 0, z), Vector3(0.149, 1.729, 0.032), 0.009)
			for i: int in 6:
				var y := -0.696 + float(i) * 0.2784
				k.mat(MINT if i < 5 else LICHT, 0.08, 0.24, 0.88)
				k.box(Vector3(0.095, 0.249, 0.025), 0.010, Vector3(x, y, signf(z) * 0.2375))
				_b(k, MESSING, Vector3(x, y - 0.130, signf(z) * 0.239), Vector3(0.122, 0.012, 0.019), 0.002)

		# Seitliche Wartungsfuge, Kabel und Schutzbuegel.
		_b(k, STAHL, Vector3(s * 1.127, 0, 0), Vector3(0.036, 1.842, 0.264), 0.006)
		for y: float in [-0.804, -0.275, 0.275, 0.804]:
			_b(k, SENF, Vector3(s * 1.124, y, 0), Vector3(0.050, 0.047, 0.363), 0.006)
		for y: float in [-1.052, 1.032]:
			_b(k, ROST, Vector3(x, y, 0), Vector3(0.296, 0.175, 0.482), 0.016)
			for dx: float in [-0.084, 0.084]:
				_bolzen(k, Vector3(x + dx, y, -0.241), F, 0.010)
				_bolzen(k, Vector3(x + dx, y, 0.241), Z, 0.010)

	# Unterer Anschlag und oberer Quertraeger greifen nur ausserhalb der Oeffnung.
	_b(k, EISEN, Vector3(0, -1.075, 0), Vector3(2.296, 0.250, 0.443), 0.017)
	_b(k, STAHL, Vector3(0, -0.973, 0), Vector3(1.712, 0.046, 0.423), 0.006)
	_b(k, GRUEN, Vector3(0, -1.081, -0.219), Vector3(1.706, 0.154, 0.044), 0.010)
	_b(k, GRUEN, Vector3(0, -1.081, 0.219), Vector3(1.706, 0.154, 0.044), 0.010)
	for i: int in 11:
		var x := float(i - 5) * 0.144
		for z: float in [-0.243, 0.243]:
			k.push(Vector3(x, -1.081, z), Vector3(0, 0, -28))
			_b(k, SENF, Vector3.ZERO, Vector3(0.061, 0.115, 0.010), 0.002)
			k.pop()

	_b(k, EISEN, Vector3(0, 1.050, 0), Vector3(2.296, 0.200, 0.438), 0.016)
	_b(k, GRUEN, Vector3(0, 1.054, 0), Vector3(1.776, 0.188, 0.462), 0.012)
	_stutzen(k, 1.150)

	for seite: int in 2:
		k.push(Vector3.ZERO, Vector3(0, float(seite) * 180.0, 0))
		_rundblech(k, SCHWARZ, Vector3(0, 1.054, -0.232), 1.602, 0.161, 0.023, 0.024)
		_rahmen(k, MESSING, Vector3(0, 1.054, -0.241), 1.614, 0.172, 0.009, 0.012, 0.026)
		_schrift(k, "BEZAHLT", Vector3(0.094, 1.054, -0.245), 0.112, LICHT, 0.95)

		# Das Fragezeichen fehlt im MeshKit-Zeichensatz.
		k.mat(LICHT, 0.03, 0.28, 0.95)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(-0.320, 1.082, -0.245),
			Vector3(-0.332, 1.102, -0.245),
			Vector3(-0.359, 1.108, -0.245),
			Vector3(-0.386, 1.094, -0.245),
			Vector3(-0.385, 1.071, -0.245),
			Vector3(-0.359, 1.052, -0.245),
			Vector3(-0.353, 1.036, -0.245)
		]), 3), 0.005, 6)
		k.push_dir(Vector3(-0.353, 1.009, -0.247), F).cyl(0.007, 0.006, 10, 0.001).pop()
		for x: float in [-0.702, 0.702]:
			_b(k, STAHL, Vector3(x, 1.054, -0.243), Vector3(0.080, 0.084, 0.008), 0.003)
			k.mat(MINT, 0.05, 0.24, 0.85).push_dir(Vector3(x, 1.054, -0.247), F)
			k.cyl(0.022, 0.006, 14, 0.001)
			k.pop()
		k.pop()


# -------------------------------------------------------------------------------
# Leuchtschild. Die Glasroehren werden in einer lokalen Frontansicht gebogen.
# -------------------------------------------------------------------------------

static func _neon(k: MeshKit, punkte: PackedVector2Array, weich: bool = false) -> void:
	var weg := PackedVector3Array()
	for p: Vector2 in punkte:
		weg.push_back(Vector3(p.x, p.y, 0.082))
	if weich:
		weg = MeshKit.smooth_points(weg, 4)
	k.mat(LICHT, 0.04, 0.21, 1.0).tube(weg, 0.018, 10)
	for i: int in [0, weg.size() - 1]:
		var p := weg[i]
		_c(k, GUMMI, Vector3(p.x, p.y, 0.052), Z, 0.020, 0.052, 10, 0.002)
		_c(k, MESSING, Vector3(p.x, p.y, 0.067), Z, 0.022, 0.013, 12, 0.0015)


static func _neon_f(k: MeshKit, x: float, unten: bool) -> void:
	_neon(k, PackedVector2Array([
		Vector2(x + 0.101, 0.135),
		Vector2(x - 0.074, 0.135),
		Vector2(x - 0.093, 0.130),
		Vector2(x - 0.101, 0.113),
		Vector2(x - 0.101, -0.188)
	]))
	_neon(k, PackedVector2Array([
		Vector2(x - 0.101, -0.020),
		Vector2(x + 0.068, -0.020)
	]))
	if unten:
		_neon(k, PackedVector2Array([
			Vector2(x - 0.101, -0.188),
			Vector2(x + 0.101, -0.188)
		]))


static func _leuchtschild(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_rundblech(k, GRUEN, Vector3(0, -0.025, -0.022), 1.800, 0.550, 0.090, 0.060)
	_rahmen(k, EISEN, Vector3(0, -0.025, 0.022), 1.776, 0.526, 0.023, 0.028, 0.052)
	_rahmen(k, SENF, Vector3(0, -0.025, 0.038), 1.713, 0.464, 0.007, 0.008, 0.036)
	for x: float in [-0.796, 0.796]:
		for y: float in [-0.211, 0.161]:
			_bolzen(k, Vector3(x, y, 0.023), Z, 0.010)

	# Rueckseitige Aufhaengeschienen und Anschlusskasten.
	for x: float in [-0.654, 0.654]:
		_b(k, STAHL, Vector3(x, -0.025, -0.079), Vector3(0.081, 0.414, 0.042), 0.006)
		for y: float in [-0.162, 0.112]:
			_b(k, GUMMI, Vector3(x, y, -0.098), Vector3(0.023, 0.066, 0.004), 0.001)
	_b(k, EISEN, Vector3(0, 0.058, -0.079), Vector3(0.382, 0.238, 0.041), 0.012)
	_b(k, ROST, Vector3(0, 0.058, -0.099), Vector3(0.233, 0.073, 0.002), 0.0005)
	_rohr(k, GUMMI, MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.176, 0.060, -0.083),
		Vector3(-0.293, 0.055, -0.083),
		Vector3(-0.384, -0.075, -0.083),
		Vector3(-0.623, -0.082, -0.083)
	]), 3), 0.009, 7)

	# O mit leicht abgeflachten Seiten.
	_neon(k, PackedVector2Array([
		Vector2(-0.574, -0.182),
		Vector2(-0.638, -0.190),
		Vector2(-0.709, -0.166),
		Vector2(-0.735, -0.103),
		Vector2(-0.735, 0.053),
		Vector2(-0.706, 0.113),
		Vector2(-0.635, 0.136),
		Vector2(-0.565, 0.113),
		Vector2(-0.536, 0.053),
		Vector2(-0.536, -0.105),
		Vector2(-0.548, -0.151)
	]), true)

	_neon_f(k, -0.313, false)
	_neon_f(k, 0.0, false)
	_neon_f(k, 0.313, true)
	_neon(k, PackedVector2Array([
		Vector2(0.528, -0.188),
		Vector2(0.528, 0.115),
		Vector2(0.534, 0.133),
		Vector2(0.547, 0.124),
		Vector2(0.721, -0.175),
		Vector2(0.734, -0.188),
		Vector2(0.741, -0.173),
		Vector2(0.741, 0.135)
	]))

	# Porzellanhalter entlang der langen, frei liegenden Rohrstrecken.
	for x: float in [-0.735, -0.536, -0.414, -0.101, 0.212, 0.528, 0.741]:
		_c(k, CREME, Vector3(x, 0.051, 0.045), Z, 0.014, 0.045, 10, 0.002)
		_b(k, MESSING, Vector3(x, 0.051, 0.064), Vector3(0.047, 0.012, 0.014), 0.002)
	k.pop()
	_stutzen(k, 0.250)


# -------------------------------------------------------------------------------
# Tauschtisch. Zwei leere, von gegenueberliegenden Seiten erreichbare Mulden.
# -------------------------------------------------------------------------------

static func _mulde(k: MeshKit, farbe: Color) -> void:
	# Die Mulde wird aus einem Boden und vier nach aussen gestellten Waenden gebaut.
	_b(k, EISEN, Vector3(0, 0.191, 0), Vector3(1.370, 0.043, 0.354), 0.010)
	_b(k, Color("77877b"), Vector3(0, 0.214, 0), Vector3(1.323, 0.017, 0.327), 0.004)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.261, s * 0.189), Vector3(s * 19.0, 0, 0))
		_b(k, farbe, Vector3.ZERO, Vector3(1.437, 0.147, 0.026), 0.005)
		k.pop()
		k.push(Vector3(s * 0.694, 0.261, 0), Vector3(0, 0, -s * 17.0))
		_b(k, farbe, Vector3.ZERO, Vector3(0.029, 0.146, 0.397), 0.005)
		k.pop()
		_stange(k, BLANK, Vector3(-0.721, 0.332, s * 0.213), Vector3(0.721, 0.332, s * 0.213), 0.012, 10)
		_stange(k, BLANK, Vector3(s * 0.719, 0.332, -0.213), Vector3(s * 0.719, 0.332, 0.213), 0.012, 10)

	# Spanngurte ueber den Mulden, mit getrennten Klemmen auf beiden Seiten.
	for x: float in [-0.406, 0.406]:
		_band(k, GURT, Vector3(x, 0.341, -0.218), Vector3(x, 0.341, 0.218), 0.047, 0.007)
		_band(k, SENF, Vector3(x + 0.013, 0.345, -0.207), Vector3(x + 0.013, 0.345, 0.207), 0.004, 0.002)
		for s: float in [-1.0, 1.0]:
			_band(k, GURT, Vector3(x, 0.341, s * 0.218), Vector3(x, 0.252, s * 0.211), 0.047, 0.008)
			_b(k, EISEN, Vector3(x, 0.252, s * 0.209), Vector3(0.068, 0.051, 0.032), 0.005)
		k.push(Vector3(x, 0.351, -0.109), Vector3(-90, 0, 0))
		_rahmen(k, MESSING, Vector3.ZERO, 0.074, 0.062, 0.009, 0.011, 0.014)
		_b(k, BLANK, Vector3(0, 0, 0.004), Vector3(0.058, 0.009, 0.008), 0.001)
		k.pop()


static func _tauschtisch(k: MeshKit) -> void:
	# Zwei geschweisste Seitenboecke mit offenen Feldern.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.819
		_b(k, EISEN, Vector3(x, -0.439, 0), Vector3(0.148, 0.072, 1.130), 0.014)
		_b(k, GRUEN, Vector3(x, 0.111, 0), Vector3(0.132, 0.104, 1.162), 0.013)
		for z: float in [-0.462, 0.462]:
			_b(k, STAHL, Vector3(x, -0.156, z), Vector3(0.094, 0.524, 0.103), 0.010)
			_b(k, ROST, Vector3(x, -0.360, z), Vector3(0.114, 0.086, 0.125), 0.008)
			_bolzen(k, Vector3(x + s * 0.057, -0.360, z), X * s, 0.012)
		_stange(k, HELLGRUEN, Vector3(x, -0.377, -0.430), Vector3(x, 0.070, 0.435), 0.024, 10)
		_stange(k, HELLGRUEN, Vector3(x, -0.377, 0.430), Vector3(x, 0.070, -0.435), 0.024, 10)
		_b(k, MESSING, Vector3(x, -0.153, 0), Vector3(0.066, 0.113, 0.113), 0.007)
		_c(k, EISEN, Vector3(s * 0.871, -0.153, 0), X, 0.044, 0.058, 14)
		_b(k, STAHL, Vector3(s * 0.790, -0.246, 0), Vector3(0.050, 0.110, 0.070), 0.005) # traegt die untere Strebe

	for z: float in [-0.499, 0.499]:
		_b(k, EISEN, Vector3(0, 0.112, z), Vector3(1.620, 0.091, 0.101), 0.009)
		_b(k, HOLZ_HELL, Vector3(0, 0.150, z), Vector3(1.596, 0.065, 0.159), 0.007, 0.0, 0.79)
		_b(k, MESSING, Vector3(0, 0.145, signf(z) * 0.586), Vector3(1.734, 0.053, 0.028), 0.005)
		for x: float in [-0.635, 0.635]:
			_bolzen(k, Vector3(x, 0.145, signf(z) * 0.593), Z * signf(z), 0.008)

	_b(k, STAHL, Vector3(0, -0.316, 0), Vector3(1.651, 0.065, 0.095), 0.008)
	_b(k, GRUEN, Vector3(0, 0.127, 0), Vector3(1.697, 0.104, 0.131), 0.009)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.480, 0.154, 0), Vector3(0.077, 0.057, 1.037), 0.006)
		k.push(Vector3(0, 0, s * 0.315), Vector3(0, 0 if s < 0 else 180, 0))
		_mulde(k, GRUEN if s < 0 else ROST)
		k.pop()

	# Kurzer Wippbalken laengs zwischen den beiden Waagschalen.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.078, 0.173, 0), Vector3(0, 90, 0))
		k.mat(STAHL, 0.62, 0.44).extrude(PackedVector2Array([
			Vector2(-0.092, 0),
			Vector2(0.092, 0),
			Vector2(0.039, 0.213),
			Vector2(-0.039, 0.213)
		]), 0.026, 0.004)
		k.pop()
	_c(k, MESSING, Vector3(0, 0.353, 0), X, 0.036, 0.226, 18, 0.004)
	_b(k, SENF, Vector3(0, 0.362, 0), Vector3(0.094, 0.039, 0.344), 0.007)
	for s: float in [-1.0, 1.0]:
		_c(k, EISEN, Vector3(0, 0.362, s * 0.151), X, 0.029, 0.111, 12)
		_stange(k, BLANK, Vector3(0, 0.358, s * 0.151), Vector3(0, 0.304, s * 0.121), 0.011, 8)

	# Beidseitig sichtbare Gleichstandsmarke.
	for x: float in [-0.340, 0.340]:
		_b(k, EISEN, Vector3(x, 0.281, 0), Vector3(0.046, 0.239, 0.042), 0.006)
		_rundblech(k, GRUEN, Vector3(x, 0.407, 0), 0.202, 0.136, 0.046, 0.026)
		for s: float in [-1.0, 1.0]:
			for y: float in [0.390, 0.424]:
				k.mat(CREME, 0.1, 0.45, 0.26)
				k.box(Vector3(0.111, 0.011, 0.008), 0.002, Vector3(x, y, s * 0.026))
		_b(k, SENF, Vector3(x, 0.322, 0), Vector3(0.057, 0.015, 0.055), 0.002)


# -------------------------------------------------------------------------------
# Aufgeschlagenes Schuldenbuch. Gebundene Seiten mit gekruemmtem Falz.
# -------------------------------------------------------------------------------

static func _buchseite(k: MeshKit, s: float) -> void:
	# Lokale X-Achse laeuft vom Falz zum Seitenrand.
	var profil := PackedVector2Array([
		Vector2(0.002, -0.019),
		Vector2(0.163, -0.019),
		Vector2(0.167, -0.015),
		Vector2(0.167, 0.009),
		Vector2(0.152, 0.012),
		Vector2(0.105, 0.015),
		Vector2(0.052, 0.017),
		Vector2(0.022, 0.015),
		Vector2(0.010, 0.010),
		Vector2(0.002, 0.004)
	])
	k.push(Vector3.ZERO, Vector3(0, 0 if s > 0 else 180, 0))
	k.mat(PAPIER, 0.0, 0.89).extrude(profil, 0.246, 0.0008)

	# Einzelne dunklere Papierlagen an den Schnittkanten.
	for i: int in 5:
		var y := -0.014 + float(i) * 0.0044
		var papierfarbe := Color("bda982") if i % 2 == 0 else Color("d2c19b")
		_b(k, papierfarbe, Vector3(0.1671, y, 0), Vector3(0.0008, 0.0008, 0.237), 0.0, 0.0, 0.95)
		for z: float in [-0.1232, 0.1232]:
			_b(k, papierfarbe, Vector3(0.087, y, z), Vector3(0.153, 0.0008, 0.0008), 0.0, 0.0, 0.95)
	k.pop()


static func _papierhoehe(x: float) -> float:
	var a := absf(x)
	if a < 0.022:
		return lerpf(0.010, 0.015, clampf((a - 0.010) / 0.012, 0.0, 1.0))
	if a < 0.052:
		return lerpf(0.015, 0.017, (a - 0.022) / 0.030)
	if a < 0.105:
		return lerpf(0.017, 0.015, (a - 0.052) / 0.053)
	if a < 0.152:
		return lerpf(0.015, 0.012, (a - 0.105) / 0.047)
	return lerpf(0.012, 0.009, clampf((a - 0.152) / 0.015, 0.0, 1.0))


static func _tintenstrich(k: MeshKit, a: Vector2, b: Vector2, breite: float, c: Color, abstand: float = 0.0007) -> void:
	var d := (b - a).normalized().orthogonal() * breite * 0.5
	k.mat(c, 0.0, 0.91)
	var ids_linie := PackedInt32Array()
	for p: Vector2 in [a - d, a + d, b + d, b - d]:
		ids_linie.push_back(k.vert(Vector3(p.x, _papierhoehe(p.x) + abstand, p.y), U))
	k.quad(ids_linie[0], ids_linie[1], ids_linie[2], ids_linie[3])


static func _buchdruck(k: MeshKit, wort: String, x: float, z: float, h: float, c: Color) -> void:
	# Projektion der Schrift auf die leicht gewoelbte Seite.
	var px := h / 7.0
	var w := float(wort.length() * 6 - 1)
	for i: int in wort.length():
		var code: String = MeshKit.FONT.get(wort[i], "")
		if code.is_empty():
			continue
		for spalte: int in 5:
			var bits := code.substr(spalte * 2, 2).hex_to_int()
			var zeile := 0
			while zeile < 7:
				if bits & (1 << zeile):
					var ende := zeile
					while ende < 6 and bits & (1 << (ende + 1)):
						ende += 1
					var xx := x + (float(i * 6 + spalte) - w * 0.5 + 0.5) * px
					var za := z + (float(zeile) - 3.5) * px
					var zb := z + (float(ende + 1) - 3.5) * px
					_tintenstrich(k, Vector2(xx, za), Vector2(xx, zb), px, c, 0.0012)
					zeile = ende
				zeile += 1


static func _schuldenbuch(k: MeshKit) -> void:
	# Lederdeckel, Ruecken und gestossene Messingecken.
	for s: float in [-1.0, 1.0]:
		_b(k, LEDER, Vector3(s * 0.091, -0.024, 0), Vector3(0.178, 0.012, 0.280), 0.004, 0.0, 0.83)
		_b(k, ROST, Vector3(s * 0.093, -0.018, 0), Vector3(0.167, 0.004, 0.267), 0.001, 0.0, 0.78)
		_buchseite(k, s)
		for z: float in [-0.130, 0.130]:
			_b(k, MESSING, Vector3(s * 0.168, -0.019, z), Vector3(0.023, 0.009, 0.019), 0.002)
			_c(k, BLANK, Vector3(s * 0.171, -0.013, z), U, 0.003, 0.004, 8, 0.0005)
	_b(k, HOLZ_DUNKEL, Vector3(0, -0.014, 0), Vector3(0.020, 0.030, 0.274), 0.006, 0.0, 0.82)
	_rohr(k, Color("baa47b"), PackedVector3Array([
		Vector3(0.0, 0.004, -0.123),
		Vector3(0.0, 0.005, 0.0),
		Vector3(0.0, 0.004, 0.123)
	]), 0.0025, 6)

	# Buchhaltungslinien folgen der Kruemmung jeder Seite.
	for s: float in [-1.0, 1.0]:
		for i: int in 12:
			var z := -0.077 + float(i) * 0.016
			for j: int in 3:
				var a := 0.024
				var b := 0.052
				if j == 1:
					a = 0.052
					b = 0.105
				elif j == 2:
					a = 0.105
					b = 0.152
				_tintenstrich(k, Vector2(s * a, z), Vector2(s * b, z), 0.00065, Color("889487"))
		for x: float in [0.038, 0.112]:
			_tintenstrich(k, Vector2(s * x, -0.088), Vector2(s * x, 0.104), 0.0008, Color("b47d67"))

	_buchdruck(k, "OFFEN", -0.089, -0.100, 0.012, ROST)
	_buchdruck(k, "SOLL", 0.088, -0.100, 0.012, GRUEN)
	var werte: Array[String] = ["12", "48", "7", "105", "36", "18", "52", "9", "24"]
	for seite: int in 2:
		var x0 := -0.152 if seite == 0 else 0.024
		for i: int in 9:
			var z := -0.069 + float(i) * 0.016
			var laenge := 0.029 + float((i * 7 + seite * 3) % 11) * 0.003
			var start := x0 + 0.010
			for j: int in 5:
				var a := start + laenge * float(j) / 5.0
				var b := start + laenge * float(j + 1) / 5.0
				var versatz := 0.0014 if (j + i) % 2 == 0 else -0.0011
				_tintenstrich(k, Vector2(a, z + versatz), Vector2(b - 0.0006, z - versatz), 0.001, TINTE, 0.0011)
			var betrag := werte[(i + seite * 3) % werte.size()]
			_buchdruck(k, betrag, x0 + 0.106, z, 0.008, TINTE)
			if (i + seite) % 3 == 0:
				_tintenstrich(k, Vector2(x0 + 0.083, z + 0.004), Vector2(x0 + 0.125, z - 0.005), 0.0016, ROST, 0.0020)
				_tintenstrich(k, Vector2(x0 + 0.086, z + 0.006), Vector2(x0 + 0.125, z - 0.002), 0.0008, ROST, 0.0021)

	# Lesezeichen unter dem oberen Papierstapel.
	_band(k, GRUEN, Vector3(0.012, 0.008, 0.093), Vector3(0.021, -0.009, 0.137), 0.012, 0.002)
	_b(k, MESSING, Vector3(0.021, -0.009, 0.135), Vector3(0.015, 0.005, 0.009), 0.001)

	# Kettenanschlag am Deckel. Die Glieder sind abwechselnd aufgestellt und flach.
	_b(k, MESSING, Vector3(-0.148, 0.012, -0.111), Vector3(0.032, 0.011, 0.023), 0.003)
	_c(k, EISEN, Vector3(-0.148, 0.018, -0.111), U, 0.007, 0.009, 10, 0.001)
	var weg := PackedVector3Array([
		Vector3(-0.148, 0.021, -0.111),
		Vector3(-0.137, 0.021, -0.118),
		Vector3(-0.124, 0.021, -0.121),
		Vector3(-0.111, 0.021, -0.121),
		Vector3(-0.098, 0.021, -0.120),
		Vector3(-0.085, 0.021, -0.118),
		Vector3(-0.072, 0.021, -0.116),
		Vector3(-0.059, 0.021, -0.115),
		Vector3(-0.046, 0.021, -0.116),
		Vector3(-0.033, 0.021, -0.119),
		Vector3(-0.020, 0.021, -0.122),
		Vector3(-0.007, 0.021, -0.124),
		Vector3(0.006, 0.021, -0.124),
		Vector3(0.019, 0.021, -0.122),
		Vector3(0.032, 0.021, -0.119),
		Vector3(0.045, 0.021, -0.116)
	])
	for i: int in weg.size():
		var richtung := (weg[mini(i + 1, weg.size() - 1)] - weg[maxi(i - 1, 0)]).normalized()
		var normal := U if i % 2 == 0 else richtung.cross(U).normalized()
		var quer := richtung.cross(normal).normalized()
		k.push_x(Transform3D(Basis(richtung, normal, quer), weg[i]))
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.35, 1, 1))
		k.mat(MESSING if i == 7 else STAHL, 0.78, 0.33).torus(0.007, 0.002, 12, 5)
		k.pop()
		k.pop()
	_ring(k, MESSING, Vector3(0.055, 0.021, -0.115), U, 0.011, 0.0025, 16, 6)


# -------------------------------------------------------------------------------
# Segeltuchmarkise. Geschwungene Bahnen, gesaeumter Volant und aufgenaehte Flicken.
# -------------------------------------------------------------------------------

static func _segelpunkt(x: float, t: float) -> Vector3:
	var z := lerpf(0.574, -0.609, t)
	var durchhang := 0.061 * sin(PI * t)
	var welle := 0.011 * cos((x + 1.6) * TAU / 0.4) * sin(PI * t)
	return Vector3(x, 0.380 - 0.504 * t - durchhang + welle, z)


static func _segelnormal(x: float, t: float) -> Vector3:
	var dx := _segelpunkt(x + 0.001, t) - _segelpunkt(x - 0.001, t)
	var dt := _segelpunkt(x, t + 0.001) - _segelpunkt(x, t - 0.001)
	return dx.cross(dt).normalized()


static func _stofffeld(k: MeshKit, c: Color, x0: float, x1: float, t0: float, t1: float, nx: int, nt: int, hoehe: float, doppelt: bool) -> void:
	k.mat(c, 0.0, 0.94)
	var lagen := 2 if doppelt else 1
	for lage: int in lagen:
		var s := 1.0 if lage == 0 else -1.0
		var ids_feld := PackedInt32Array()
		for j: int in nt + 1:
			var t := lerpf(t0, t1, float(j) / float(nt))
			for i: int in nx + 1:
				var x := lerpf(x0, x1, float(i) / float(nx))
				var n := _segelnormal(x, t)
				var p := _segelpunkt(x, t) + n * (hoehe + s * 0.002)
				ids_feld.push_back(k.vert(p, n * s))
		for j: int in nt:
			for i: int in nx:
				var a := j * (nx + 1) + i
				k.quad(ids_feld[a], ids_feld[a + 1], ids_feld[a + nx + 2], ids_feld[a + nx + 1])


static func _flicken(k: MeshKit, x0: float, x1: float, t0: float, t1: float, farbe: Color) -> void:
	_stofffeld(k, farbe, x0, x1, t0, t1, 5, 5, 0.006, false)
	# Die Naehte folgen dem Durchhang der Bespannung.
	for seite: int in 4:
		var a := Vector2(x0 + 0.012, t0 + 0.010)
		var b := Vector2(x1 - 0.012, t0 + 0.010)
		if seite == 1:
			a = Vector2(x1 - 0.012, t0 + 0.010)
			b = Vector2(x1 - 0.012, t1 - 0.010)
		elif seite == 2:
			a = Vector2(x1 - 0.012, t1 - 0.010)
			b = Vector2(x0 + 0.012, t1 - 0.010)
		elif seite == 3:
			a = Vector2(x0 + 0.012, t1 - 0.010)
			b = Vector2(x0 + 0.012, t0 + 0.010)
		for i: int in 8:
			var u := a.lerp(b, float(i) / 8.0)
			var v := a.lerp(b, (float(i) + 0.58) / 8.0)
			var p := _segelpunkt(u.x, u.y) + _segelnormal(u.x, u.y) * 0.011
			var q := _segelpunkt(v.x, v.y) + _segelnormal(v.x, v.y) * 0.011
			_rohr(k, CREME, PackedVector3Array([p, q]), 0.0018, 5)


static func _volant(k: MeshKit, x: float, c: Color) -> void:
	var umriss := PackedVector2Array()
	umriss.push_back(Vector2(-0.1995, -0.118))
	umriss.push_back(Vector2(0.1995, -0.118))
	umriss.push_back(Vector2(0.1995, -0.311))
	for i: int in 13:
		var t := float(i) / 12.0
		umriss.push_back(Vector2(0.1995 - 0.399 * t, -0.323 - 0.117 * sin(PI * t)))
	umriss.push_back(Vector2(-0.1995, -0.311))
	k.mat(c, 0.0, 0.92).push(Vector3(x, 0, -0.623))
	k.extrude(umriss, 0.013, 0.0018, 36.0)
	k.pop()

	var saum := PackedVector3Array()
	for i: int in 13:
		var t := float(i) / 12.0
		saum.push_back(Vector3(x + 0.196 - 0.392 * t, -0.320 - 0.118 * sin(PI * t), -0.632))
	_rohr(k, Color("b58b5e") if c == CREME else Color("7c382b"), saum, 0.005, 6)


static func _markise(k: MeshKit) -> void:
	# Montageprofil und Wickelrolle an der Rueckwand.
	_b(k, EISEN, Vector3(0, 0.338, 0.615), Vector3(3.160, 0.148, 0.070), 0.011)
	_stange(k, STAHL, Vector3(-1.574, 0.392, 0.566), Vector3(1.574, 0.392, 0.566), 0.058, 20)
	for s: float in [-1.0, 1.0]:
		_c(k, ROST, Vector3(s * 1.569, 0.391, 0.566), X, 0.059, 0.060, 16, 0.004)
		_b(k, GRUEN, Vector3(s * 1.467, 0.221, 0.604), Vector3(0.153, 0.402, 0.092), 0.012)
		for y: float in [0.067, 0.370]:
			_bolzen(k, Vector3(s * 1.467, y, 0.558), F, 0.012)

	# Acht einzeln geschnittene Bahnen und umgelegte Laengsnaehte.
	for i: int in 8:
		var x0 := -1.600 + float(i) * 0.400
		var x1 := x0 + 0.400
		var farbe := ROST if i % 2 == 0 else CREME
		_stofffeld(k, farbe, x0, x1, 0.0, 1.0, 5, 10, 0.0, true)
		_volant(k, (x0 + x1) * 0.5, farbe)

	for i: int in 9:
		var x := -1.594 + float(i) * 0.3985
		var punkte := PackedVector3Array()
		for j: int in 13:
			var t := float(j) / 12.0
			punkte.push_back(_segelpunkt(x, t) + _segelnormal(x, t) * 0.003)
		_rohr(k, Color("c2ab82") if i % 2 == 0 else Color("8c3d2c"), punkte, 0.004, 6)

	# Flickstellen unterschiedlicher Herkunft.
	_flicken(k, -1.104, -0.822, 0.430, 0.650, Color("b36a4a"))
	_flicken(k, 0.550, 0.757, 0.180, 0.326, Color("c6b58c"))
	_flicken(k, 1.214, 1.468, 0.748, 0.903, Color("9e4936"))

	# Vordere Spannstange und zwei gelenkige, diagonal abgestuetzte Arme.
	_stange(k, EISEN, Vector3(-1.574, -0.133, -0.603), Vector3(1.574, -0.133, -0.603), 0.034, 16)
	_stange(k, MESSING, Vector3(-1.565, -0.131, -0.637), Vector3(1.565, -0.131, -0.637), 0.013, 10)
	for s: float in [-1.0, 1.0]:
		var x := s * 1.467
		var hinten := Vector3(x, 0.102, 0.561)
		var knie := Vector3(x, -0.065, 0.012)
		var vorn := Vector3(x, -0.143, -0.598)
		_stange(k, GRUEN, hinten, knie, 0.028, 12)
		_stange(k, STAHL, knie, vorn, 0.022, 12)
		_stange(k, BLANK, Vector3(x, 0.308, 0.548), Vector3(x, -0.055, 0.040), 0.015, 10)
		_c(k, EISEN, hinten, X, 0.051, 0.098, 14, 0.004)
		_c(k, MESSING, knie, X, 0.046, 0.084, 14, 0.004)
		_c(k, ROST, vorn, X, 0.047, 0.087, 14, 0.004)
		_bolzen(k, knie + X * s * 0.042, X * s, 0.013)
		_bolzen(k, hinten + X * s * 0.049, X * s, 0.012)
		_bolzen(k, vorn + X * s * 0.0435, X * s, 0.010)

	# Auswechselbarer Saumstreifen mit Oesen und kurzen Verschnuerungen.
	for i: int in 8:
		var x := -1.400 + float(i) * 0.400
		_ring(k, MESSING, Vector3(x, -0.186, -0.633), Z, 0.015, 0.003, 12, 5)
		_rohr(k, Color("c9b68c"), PackedVector3Array([
			Vector3(x - 0.012, -0.129, -0.638),
			Vector3(x - 0.009, -0.174, -0.638),
			Vector3(x, -0.188, -0.638),
			Vector3(x + 0.009, -0.174, -0.638),
			Vector3(x + 0.012, -0.129, -0.638)
		]), 0.003, 5)

	# Kleines angenaehtes Gewicht im tiefsten Bogen des Volants.
	_b(k, Color("79392c"), Vector3(-1.400, -0.439, -0.625), Vector3(0.056, 0.022, 0.019), 0.004, 0.05, 0.81)

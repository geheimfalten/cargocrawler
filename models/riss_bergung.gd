extends RefCounted

const CREME := Color("d8d5bc")
const HELL := Color("b3c5b9")
const STAHL := Color("5d7480")
const DUNKEL := Color("344751")
const EISEN := Color("78858a")
const CHROM := Color("b3bfc1")
const GRUEN := Color("477361")
const OCKER := Color("b68a40")
const ORANGE := Color("ea7a26")
const GUMMI := Color("20282b")
const STROM := Color("d9a92e")
const TREIBSTOFF := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const KUPFER := Color("a66c43")
const RUSS := Color("292b2d")
const GLUT := Color("ff9c36")


static func ids() -> PackedStringArray:
	return [
		"bs_kranarm",
		"bs_greifklaue",
		"bs_seilwinde",
		"bs_schneidportal",
		"bs_schmelzofen",
		"bs_flutlicht",
		"bs_wrackstueck",
		"bs_triebwerk"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"bs_kranarm": _kranarm(k)
		"bs_greifklaue": _greifklaue(k)
		"bs_seilwinde": _seilwinde(k)
		"bs_schneidportal": _schneidportal(k)
		"bs_schmelzofen": _schmelzofen(k)
		"bs_flutlicht": _flutlicht(k)
		"bs_wrackstueck": _wrackstueck(k)
		"bs_triebwerk": _triebwerk(k)
	return k.recenter()


static func _kasten(k: MeshKit, farbe: Color, p: Vector3, mass: Vector3, fase: float = 0.012) -> void:
	k.mat(farbe, 0.48, 0.53).box(mass, fase, p)


static func _welle(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, r: float, n: int = 12, fase: float = 0.006) -> void:
	k.mat(farbe, 0.72, 0.39)
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, fase)
	k.pop()


static func _holm(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, breite: float, tiefe: float, fase: float = 0.012) -> void:
	k.mat(farbe, 0.52, 0.51)
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b), tiefe), fase)
	k.pop()


static func _leitung(k: MeshKit, farbe: Color, punkte: PackedVector3Array, radius: float, sub: int = 3) -> void:
	k.mat(farbe, 0.17, 0.58)
	k.tube(MeshKit.smooth_points(punkte, sub), radius, 8, true)


static func _ring(k: MeshKit, farbe: Color, p: Vector3, achse: Vector3, r: float, draht: float, n: int = 20) -> void:
	k.mat(farbe, 0.68, 0.42)
	k.push_dir(p, achse).torus(r, draht, n, 6).pop()


static func _bolzen(k: MeshKit, p: Vector3, achse: Vector3, r: float) -> void:
	var d := achse.normalized()
	k.mat(CHROM, 0.82, 0.34)
	k.push_dir(p + d * r * 0.25, d).cyl(r, r * 0.7, 6, 0.0).pop()


static func _lochkranz(k: MeshKit, p: Vector3, achse: Vector3, radius: float, anzahl: int, kopf: float) -> void:
	k.push_dir(p, achse)
	for i: int in range(anzahl):
		var a := TAU * float(i) / float(anzahl)
		_bolzen(k, Vector3(cos(a) * radius, 0, sin(a) * radius), Vector3.UP, kopf)
	k.pop()


static func _kolben(k: MeshKit, a: Vector3, b: Vector3, r: float) -> void:
	var d := b - a
	var u := d.normalized()
	_welle(k, GRUEN, a, a + d * 0.63, r, 12, 0.012)
	_welle(k, DUNKEL, a + d * 0.57, a + d * 0.66, r * 1.12, 12)
	_welle(k, CHROM, a + d * 0.64, b, r * 0.56, 12)
	_welle(k, OCKER, a + d * 0.08, a + d * 0.14, r * 1.06, 12)
	_welle(k, EISEN, b - u * r * 0.8, b + u * r * 0.35, r * 0.81, 10)


static func _lager_x(k: MeshKit, p: Vector3, breite: float, r: float) -> void:
	_welle(k, DUNKEL, p - Vector3.RIGHT * breite * 0.5, p + Vector3.RIGHT * breite * 0.5, r, 16)
	for s: float in [-1.0, 1.0]:
		var d := Vector3.RIGHT * s
		var q := p + d * breite * 0.5
		_welle(k, OCKER, q - d * 0.035, q + d * 0.035, r * 0.82, 12)
		_welle(k, CHROM, q + d * 0.024, q + d * 0.062, r * 0.49, 8)


static func _kranarm(k: MeshKit) -> void:
	# Decksebene y = 0, Drehachse im hinteren Viertel.
	var fuss := Vector3(0, 0, 3.10)
	k.push(fuss)
	k.mat(STAHL, 0.63, 0.49)
	k.cyl(0.9, 0.16, 32, 0.018)
	k.pop()
	_welle(k, GUMMI, Vector3(0, 0.065, 3.1), Vector3(0, 0.23, 3.1), 0.76, 24)
	k.mat(EISEN, 0.8, 0.41)
	k.push(Vector3(0, 0.26, 3.1), Vector3(90, 0, 0))
	k.extrude(MeshKit.gear_outline(0.83, 0.765, 24), 0.105, 0.003)
	k.pop()
	_welle(k, GRUEN, Vector3(0, 0.29, 3.1), Vector3(0, 0.49, 3.1), 0.72, 24)
	_lochkranz(k, Vector3(0, 0.08, 3.1), Vector3.UP, 0.838, 12, 0.035)
	_kasten(k, STAHL, Vector3(0, 0.57, 3.07), Vector3(1.37, 0.22, 1.27), 0.045)

	var wurzel := Vector3(0, 0.89, 3.28)
	var knie := Vector3(0, 2.77, 1.04)
	var spitze := Vector3(0, 1.68, -3.73)

	for s: float in [-1.0, 1.0]:
		var x := 0.49 * s
		k.push(Vector3(x, 0, 3.08), Vector3(0, 90, 0))
		k.mat(HELL, 0.46, 0.53)
		k.extrude(PackedVector2Array([
			Vector2(-0.56, 0.53), Vector2(0.54, 0.53),
			Vector2(0.4, 0.78), Vector2(0.02, 1.17),
			Vector2(-0.34, 1.18), Vector2(-0.53, 0.91)
		]), 0.19, 0.024)
		k.pop()

	# Doppelwandiger Unterarm mit aufgesetzten Gurtblechen.
	for s: float in [-1.0, 1.0]:
		var versatz := Vector3(0.29 * s, 0, 0)
		var a := wurzel + versatz
		var b := knie + versatz
		_holm(k, HELL, a, b, 0.245, 0.49, 0.03)
		var achse := (b - a).normalized()
		var oben := Vector3(0, -achse.z, achse.y)
		for t: float in [-1.0, 1.0]:
			_holm(k, STAHL, a + oben * t * 0.226, b + oben * t * 0.226, 0.285, 0.067, 0.009)
		for j: int in range(3):
			var q := a.lerp(b, 0.23 + float(j) * 0.26)
			_holm(k, GRUEN, q - oben * 0.2, q + oben * 0.2, 0.27, 0.08, 0.008)

	# Langer, leicht geneigter Ausleger mit verjüngter Stirn.
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.mat(CREME, 0.45, 0.51)
	k.extrude(PackedVector2Array([
		Vector2(-1.22, 2.53), Vector2(-0.82, 2.43),
		Vector2(3.66, 1.48), Vector2(3.9, 1.56),
		Vector2(3.91, 1.81), Vector2(3.62, 1.94),
		Vector2(-0.89, 3.09), Vector2(-1.2, 3.02)
	]), 0.56, 0.026)
	k.pop()

	var laengs := (spitze - knie).normalized()
	var normal := Vector3(0, -laengs.z, laengs.y)
	_holm(k, STAHL, Vector3(0, 3.075, 0.92), Vector3(0, 1.917, -3.65), 0.62, 0.085)
	_holm(k, STAHL, Vector3(0, 2.49, 0.98), Vector3(0, 1.492, -3.67), 0.61, 0.08)
	for i: int in range(5):
		var f := 0.12 + 0.178 * float(i)
		var q := knie.lerp(spitze, f)
		var h := 0.29 - 0.065 * f
		for s: float in [-1.0, 1.0]:
			var v := Vector3(0.285 * s, 0, 0)
			_holm(k, HELL, q + v - normal * h, q + v + normal * h, 0.06, 0.09, 0.008)

	_lager_x(k, wurzel, 1.28, 0.22)
	_lager_x(k, knie, 1.08, 0.31)
	_lager_x(k, spitze, 0.71, 0.205)

	for s: float in [-1.0, 1.0]:
		var a := Vector3(0.59 * s, 0.68, 2.62)
		var b := Vector3(0.49 * s, 2.14, 1.77)
		_kolben(k, a, b, 0.106)
		_welle(k, ORANGE, a - Vector3.RIGHT * 0.115, a + Vector3.RIGHT * 0.115, 0.135, 10)
		_welle(k, EISEN, Vector3(0.28 * s, b.y, b.z), Vector3(0.62 * s, b.y, b.z), 0.125, 10)
		var c := Vector3(0.46 * s, 1.64, 2.38)
		var d := Vector3(0.38 * s, 2.23, -0.57)
		_kolben(k, c, d, 0.082)
		_welle(k, STAHL, Vector3(0.22 * s, c.y, c.z), Vector3(0.54 * s, c.y, c.z), 0.105, 10)
		_welle(k, ORANGE, Vector3(0.24 * s, d.y, d.z), Vector3(0.47 * s, d.y, d.z), 0.104, 10)

	# Die obere Wartungskappe bestimmt die Gesamthöhe.
	_kasten(k, ORANGE, Vector3(0, 3.045, 1.04), Vector3(0.73, 0.15, 0.32), 0.022)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(0.48, 0.58, 3.41), Vector3(0.66, 0.98, 3.14),
		Vector3(0.59, 1.67, 2.32), Vector3(0.58, 2.48, 1.4),
		Vector3(0.39, 2.87, 0.98), Vector3(0.34, 2.94, 0.53),
		Vector3(0.315, 2.36, -1.68), Vector3(0.29, 1.8, -3.66)
	]), 0.034)
	_leitung(k, STROM, PackedVector3Array([
		Vector3(-0.46, 0.59, 3.31), Vector3(-0.625, 1.05, 2.99),
		Vector3(-0.52, 2.47, 1.29), Vector3(-0.38, 2.91, 0.94),
		Vector3(-0.32, 2.69, -0.13), Vector3(-0.31, 1.86, -3.49)
	]), 0.025)

	# Seilscheibe und kompakter Lasthaken.
	_welle(k, GUMMI, Vector3(-0.15, 1.68, -3.73), Vector3(0.15, 1.68, -3.73), 0.27, 20)
	for s: float in [-1.0, 1.0]:
		_welle(k, CHROM, Vector3(0.143 * s, 1.68, -3.73), Vector3(0.185 * s, 1.68, -3.73), 0.258, 16)
		_welle(k, EISEN, Vector3(0.07 * s, 1.66, -3.91), Vector3(0.07 * s, 0.97, -3.91), 0.026, 8, 0.0)
	_kasten(k, ORANGE, Vector3(0, 0.97, -3.86), Vector3(0.35, 0.22, 0.24), 0.035)
	_welle(k, DUNKEL, Vector3(0, 0.8, -3.84), Vector3(0, 0.91, -3.84), 0.104, 12)
	k.push(Vector3(0, 0, -3.84))
	k.mat(EISEN, 0.84, 0.4)
	k.extrude(PackedVector2Array([
		Vector2(-0.064, 0.84), Vector2(0.064, 0.84),
		Vector2(0.068, 0.72), Vector2(0.18, 0.615),
		Vector2(0.205, 0.48), Vector2(0.15, 0.355),
		Vector2(0.035, 0.288), Vector2(-0.115, 0.303),
		Vector2(-0.215, 0.4), Vector2(-0.224, 0.53),
		Vector2(-0.163, 0.638), Vector2(-0.142, 0.51),
		Vector2(-0.091, 0.427), Vector2(0.016, 0.408),
		Vector2(0.086, 0.47), Vector2(0.08, 0.56),
		Vector2(-0.055, 0.68)
	]), 0.135, 0.012)
	k.pop()


static func _greifklaue(k: MeshKit) -> void:
	# Sechs Schalen mit radialen Gelenkachsen.
	var schalen := MeshKit.new()
	for i: int in range(6):
		schalen.push(Vector3.ZERO, Vector3(0, 15.0 + 60.0 * float(i), 0))
		schalen.mat(STAHL, 0.64, 0.48)
		schalen.extrude(PackedVector2Array([
			Vector2(0.29, 0.47), Vector2(0.52, 0.58),
			Vector2(0.76, 0.45), Vector2(1.09, 0.17),
			Vector2(1.28, -0.19), Vector2(1.29, -0.53),
			Vector2(1.16, -0.79), Vector2(0.86, -1.025),
			Vector2(0.39, -1.20), Vector2(0.45, -1.075),
			Vector2(0.78, -0.88), Vector2(0.985, -0.64),
			Vector2(1.035, -0.38), Vector2(0.955, -0.13),
			Vector2(0.74, 0.12), Vector2(0.45, 0.245)
		]), 0.34, 0.016)

		# Seitliche Wangen und austauschbare Schneide.
		for s: float in [-1.0, 1.0]:
			schalen.push(Vector3(0, 0, 0.17 * s))
			schalen.mat(GRUEN, 0.49, 0.53)
			schalen.extrude(PackedVector2Array([
				Vector2(0.48, 0.44), Vector2(0.67, 0.42),
				Vector2(1.035, 0.106), Vector2(1.211, -0.24),
				Vector2(1.20, -0.51), Vector2(1.06, -0.73),
				Vector2(0.824, -0.917), Vector2(0.957, -0.697),
				Vector2(1.103, -0.43), Vector2(1.06, -0.153),
				Vector2(0.86, 0.111), Vector2(0.59, 0.29)
			]), 0.056, 0.008)
			schalen.pop()
		schalen.mat(EISEN, 0.86, 0.41)
		schalen.extrude(PackedVector2Array([
			Vector2(0.34, -1.20), Vector2(0.43, -1.045),
			Vector2(0.77, -0.87), Vector2(0.89, -0.981),
			Vector2(0.69, -1.099), Vector2(0.44, -1.19)
		]), 0.376, 0.012)
		_welle(schalen, DUNKEL, Vector3(0.48, 0.4, -0.245), Vector3(0.48, 0.4, 0.245), 0.143, 12)
		for s: float in [-1.0, 1.0]:
			_welle(schalen, OCKER, Vector3(0.48, 0.4, 0.22 * s), Vector3(0.48, 0.4, 0.27 * s), 0.104, 10)
			_bolzen(schalen, Vector3(0.48, 0.4, 0.267 * s), Vector3.BACK * s, 0.057)
		_kolben(schalen, Vector3(0.32, 0.77, 0), Vector3(1.04, 0.055, 0), 0.081)
		_welle(schalen, ORANGE, Vector3(1.04, 0.055, -0.205), Vector3(1.04, 0.055, 0.205), 0.095, 10)
		_holm(schalen, HELL, Vector3(0.21, 0.59, 0), Vector3(0.49, 0.4, 0), 0.22, 0.25, 0.016)
		schalen.pop()

	# Die versetzte Sechserteilung hat gleiche Projektionen auf X und Z.
	var ausdehnung := schalen.aabb().size
	var faktor := Vector3(2.6 / ausdehnung.x, 1.0, 2.6 / ausdehnung.z)
	k.push(Vector3.ZERO, Vector3.ZERO, faktor)
	k.add_kit(schalen)
	k.pop()

	_welle(k, DUNKEL, Vector3(0, 0.28, 0), Vector3(0, 0.5, 0), 0.435, 18)
	_welle(k, GRUEN, Vector3(0, 0.45, 0), Vector3(0, 0.81, 0), 0.46, 18)
	_welle(k, HELL, Vector3(0, 0.755, 0), Vector3(0, 0.885, 0), 0.395, 18)
	_welle(k, EISEN, Vector3(0, 0.86, 0), Vector3(0, 0.96, 0), 0.245, 16)
	_lochkranz(k, Vector3(0, 0.885, 0), Vector3.UP, 0.328, 6, 0.035)
	k.push(Vector3(0, 1.015, 0))
	k.mat(OCKER, 0.7, 0.45)
	k.frame(MeshKit.round_rect(0.39, 0.37, 0.15, 4), MeshKit.round_rect(0.193, 0.196, 0.08, 4), 0.145)
	k.pop()
	_welle(k, CHROM, Vector3(0, 1.086, -0.112), Vector3(0, 1.086, 0.112), 0.054, 12)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(0.1, 0.88, 0.18), Vector3(0.19, 0.93, 0.31),
		Vector3(0.33, 0.84, 0.37), Vector3(0.36, 0.66, 0.27)
	]), 0.028)


static func _seilwinde(k: MeshKit) -> void:
	# Grundrahmen und Lagerböcke.
	_kasten(k, STAHL, Vector3(0, 0.075, 0), Vector3(2.0, 0.15, 1.6), 0.03)
	for s: float in [-1.0, 1.0]:
		_kasten(k, DUNKEL, Vector3(0, 0.17, 0.593 * s), Vector3(1.89, 0.12, 0.16), 0.018)
		for z: float in [-0.675, 0.675]:
			_bolzen(k, Vector3(0.86 * s, 0.15, z), Vector3.UP, 0.043)
		k.push(Vector3(0.712 * s, 0, 0), Vector3(0, 90, 0))
		k.mat(HELL, 0.48, 0.55)
		k.extrude(PackedVector2Array([
			Vector2(-0.67, 0.17), Vector2(0.67, 0.17),
			Vector2(0.67, 0.32), Vector2(0.363, 1.04),
			Vector2(0.18, 1.205), Vector2(-0.18, 1.205),
			Vector2(-0.363, 1.04), Vector2(-0.67, 0.32)
		]), 0.13, 0.022)
		k.pop()
		_holm(k, STAHL, Vector3(0.78 * s, 0.23, -0.53), Vector3(0.78 * s, 0.85, -0.1), 0.075, 0.11)
		_holm(k, STAHL, Vector3(0.78 * s, 0.23, 0.53), Vector3(0.78 * s, 0.85, 0.1), 0.075, 0.11)

	var mitte := Vector3(0, 0.91, 0)
	_welle(k, DUNKEL, Vector3(-0.91, 0.91, 0), Vector3(0.91, 0.91, 0), 0.196, 20)
	_welle(k, EISEN, Vector3(-0.605, 0.91, 0), Vector3(0.605, 0.91, 0), 0.45, 24)
	for s: float in [-1.0, 1.0]:
		var d := Vector3.RIGHT * s
		_welle(k, GRUEN, mitte + d * 0.55, mitte + d * 0.632, 0.69, 32, 0.015)
		_ring(k, OCKER, mitte + d * 0.606, d, 0.659, 0.029, 28)
		_welle(k, STAHL, mitte + d * 0.738, mitte + d * 0.847, 0.293, 16)
		_welle(k, EISEN, mitte + d * 0.833, mitte + d * 0.888, 0.215, 16)
		_lochkranz(k, mitte + d * 0.847, d, 0.252, 6, 0.027)

	# Eng gewickeltes Stahlseil als zusammenhängende Schraubenlinie.
	var seil := PackedVector3Array()
	var windungen := 16
	var schritte := windungen * 20
	for i: int in range(schritte + 1):
		var t := float(i) / float(schritte)
		var a := TAU * float(windungen) * t
		seil.push_back(Vector3(-0.526 + 1.052 * t, 0.91 + 0.477 * cos(a), -0.477 * sin(a)))
	k.mat(Color("929b9b"), 0.87, 0.37)
	k.tube(seil, 0.035, 6, true)

	# Auslauf über eine querliegende Führungsrolle.
	_leitung(k, EISEN, PackedVector3Array([
		Vector3(0.526, 1.387, 0), Vector3(0.525, 1.34, -0.245),
		Vector3(0.46, 1.13, -0.482), Vector3(0.285, 0.77, -0.645),
		Vector3(0.185, 0.55, -0.711), Vector3(0.12, 0.348, -0.75)
	]), 0.035)
	for s: float in [-1.0, 1.0]:
		_kasten(k, ORANGE, Vector3(0.49 * s, 0.365, -0.653), Vector3(0.116, 0.409, 0.18), 0.016)
	_welle(k, CHROM, Vector3(-0.535, 0.47, -0.642), Vector3(0.535, 0.47, -0.642), 0.086, 16)
	_welle(k, DUNKEL, Vector3(-0.52, 0.271, -0.642), Vector3(0.52, 0.271, -0.642), 0.064, 12)

	# Planetengetriebe und Bremsgehäuse.
	_welle(k, GRUEN, Vector3(0.842, 0.91, 0), Vector3(0.985, 0.91, 0), 0.37, 20)
	_welle(k, HELL, Vector3(0.969, 0.91, 0), Vector3(1.0, 0.91, 0), 0.266, 20)
	_welle(k, DUNKEL, Vector3(-0.979, 0.91, 0), Vector3(-0.842, 0.91, 0), 0.325, 20)
	_welle(k, OCKER, Vector3(-1.0, 0.91, 0), Vector3(-0.966, 0.91, 0), 0.228, 16)
	_kasten(k, GRUEN, Vector3(0.865, 0.44, 0.33), Vector3(0.235, 0.46, 0.43), 0.033)
	_leitung(k, STROM, PackedVector3Array([
		Vector3(0.865, 0.37, 0.48), Vector3(0.92, 0.31, 0.598),
		Vector3(0.91, 0.19, 0.65), Vector3(0.64, 0.14, 0.65)
	]), 0.026)


static func _schneidportal(k: MeshKit) -> void:
	# Freier Querschnitt zwischen x = +/-3.9 bis y = 3.2.
	for s: float in [-1.0, 1.0]:
		var x := 4.2 * s
		_kasten(k, STAHL, Vector3(x, 0.09, 0), Vector3(0.6, 0.18, 1.6), 0.025)
		_kasten(k, GRUEN, Vector3(x, 0.261, 0), Vector3(0.54, 0.23, 1.425), 0.035)
		for t: float in [-1.0, 1.0]:
			var z := 0.509 * t
			_welle(k, DUNKEL, Vector3(x - 0.265, 0.226, z), Vector3(x + 0.265, 0.226, z), 0.181, 16)
			_welle(k, EISEN, Vector3(x - 0.283, 0.226, z), Vector3(x + 0.283, 0.226, z), 0.103, 12)
			_kasten(k, ORANGE, Vector3(x, 0.39, z), Vector3(0.49, 0.105, 0.265), 0.015)
			_bolzen(k, Vector3(x + s * 0.19, 0.443, z), Vector3.UP, 0.037)

		# Zwei Flansche mit zurückgesetztem Steg.
		_kasten(k, STAHL, Vector3(x, 1.972, 0), Vector3(0.245, 3.31, 0.624), 0.018)
		for t: float in [-1.0, 1.0]:
			_kasten(k, HELL, Vector3(x, 1.98, 0.31 * t), Vector3(0.526, 3.31, 0.118), 0.015)
			_holm(k, STAHL, Vector3(x, 0.33, 0.59 * t), Vector3(x, 1.225, 0.302 * t), 0.325, 0.156)
		for j: int in range(4):
			var y := 0.755 + 0.692 * float(j)
			_kasten(k, STAHL, Vector3(x, y, 0), Vector3(0.48, 0.073, 0.681), 0.008)
			_bolzen(k, Vector3(x + 0.123 * s, y, -0.37), Vector3.FORWARD, 0.03)
			_bolzen(k, Vector3(x - 0.123 * s, y, -0.37), Vector3.FORWARD, 0.03)

		_kasten(k, GRUEN, Vector3(x, 3.497, 0), Vector3(0.59, 0.564, 0.904), 0.03)
		_kasten(k, ORANGE, Vector3(x, 3.334, -0.461), Vector3(0.55, 0.117, 0.067), 0.009)
		_kasten(k, DUNKEL, Vector3(x, 1.46, -0.403), Vector3(0.371, 0.727, 0.105), 0.02)
		_kasten(k, CREME, Vector3(x, 1.46, -0.467), Vector3(0.322, 0.638, 0.072), 0.014)
		for j: int in range(4):
			_kasten(k, STAHL, Vector3(x, 1.321 + float(j) * 0.064, -0.508), Vector3(0.22, 0.032, 0.038), 0.004)
		k.mat(Color("79dd9b"), 0.1, 0.3, 0.65)
		k.box(Vector3(0.19, 0.085, 0.035), 0.009, Vector3(x, 1.667, -0.51))

	# Geschlossener Brückenkasten und beidseitige Schienen.
	_kasten(k, STAHL, Vector3(0, 3.644, 0), Vector3(8.86, 0.646, 0.615), 0.033)
	_kasten(k, HELL, Vector3(0, 3.986, 0), Vector3(8.93, 0.127, 0.811), 0.017)
	_kasten(k, DUNKEL, Vector3(0, 3.27, 0), Vector3(8.81, 0.14, 0.776), 0.015)
	for t: float in [-1.0, 1.0]:
		_kasten(k, CHROM, Vector3(0, 3.417, 0.351 * t), Vector3(8.36, 0.075, 0.112), 0.009)
		_kasten(k, EISEN, Vector3(0, 3.875, 0.351 * t), Vector3(8.36, 0.068, 0.111), 0.009)
		for i: int in range(10):
			var x := -3.834 + float(i) * 0.852
			_kasten(k, HELL, Vector3(x, 3.647, 0.313 * t), Vector3(0.071, 0.512, 0.077), 0.008)

	for i: int in range(9):
		var x := -3.834 + float(i) * 0.852
		var a := Vector3(x, 3.464, 0.337)
		var b := Vector3(x + 0.852, 3.823, 0.337)
		if i % 2 == 1:
			a.y = 3.823
			b.y = 3.464
		_holm(k, HELL, a, b, 0.061, 0.062, 0.007)

	# Energiezufuhr im geschützten Kanal auf der Brücke.
	_kasten(k, GRUEN, Vector3(0, 4.078, 0.194), Vector3(8.39, 0.112, 0.239), 0.017)
	for i: int in range(11):
		_kasten(k, EISEN, Vector3(-3.97 + 0.794 * float(i), 4.137, 0.194), Vector3(0.095, 0.055, 0.265), 0.007)
	for j: int in range(2):
		var z := -0.147 - 0.105 * float(j)
		var farbe := STROM if j == 0 else WASSER
		_welle(k, farbe, Vector3(-4.1, 4.083, z), Vector3(4.1, 4.083, z), 0.041, 10, 0.0)

	# Laufwagen mit eingefahrenem Schneidkopf.
	k.push(Vector3(-1.27, 0, 0))
	_kasten(k, GRUEN, Vector3(0, 3.697, -0.456), Vector3(1.045, 0.74, 0.22), 0.039)
	_kasten(k, CREME, Vector3(0, 3.751, -0.584), Vector3(0.875, 0.516, 0.139), 0.027)
	_kasten(k, STAHL, Vector3(0, 4.111, -0.179), Vector3(1.073, 0.178, 0.734), 0.018)
	for s: float in [-1.0, 1.0]:
		_kasten(k, ORANGE, Vector3(0.427 * s, 3.675, -0.603), Vector3(0.117, 0.66, 0.123), 0.014)
		for y: float in [3.439, 3.89]:
			_welle(k, DUNKEL, Vector3(0.398 * s, y, -0.665), Vector3(0.398 * s, y, -0.705), 0.078, 12)
			_bolzen(k, Vector3(0.398 * s, y, -0.704), Vector3.FORWARD, 0.038)
	_kasten(k, DUNKEL, Vector3(0, 3.728, -0.665), Vector3(0.435, 0.404, 0.159), 0.028)
	_welle(k, EISEN, Vector3(0, 3.363, -0.625), Vector3(0, 3.69, -0.625), 0.151, 16)
	_welle(k, KUPFER, Vector3(0, 3.294, -0.625), Vector3(0, 3.414, -0.625), 0.13, 16)
	k.mat(DUNKEL, 0.79, 0.42)
	k.push(Vector3(0, 3.257, -0.625)).cyl(0.069, 0.114, 16, 0.005, 0.118).pop()
	k.mat(Color("a0e9ce"), 0.25, 0.3, 0.78)
	k.push(Vector3(0, 3.218, -0.625)).cyl(0.049, 0.036, 12, 0.003).pop()
	_leitung(k, WASSER, PackedVector3Array([
		Vector3(0.28, 4.056, -0.28), Vector3(0.31, 4.063, -0.55),
		Vector3(0.283, 3.83, -0.708), Vector3(0.221, 3.54, -0.726),
		Vector3(0.102, 3.424, -0.674)
	]), 0.032)
	_leitung(k, STROM, PackedVector3Array([
		Vector3(-0.32, 4.076, -0.155), Vector3(-0.316, 4.027, -0.562),
		Vector3(-0.286, 3.847, -0.711), Vector3(-0.177, 3.711, -0.709)
	]), 0.029)
	k.pop()


static func _schmelzofen(k: MeshKit) -> void:
	# Fundament mit zwei Kippzapfen.
	_kasten(k, STAHL, Vector3(0, 0.09, 0), Vector3(2.6, 0.18, 2.2), 0.035)
	_kasten(k, DUNKEL, Vector3(0, 0.196, 0.07), Vector3(2.27, 0.14, 1.872), 0.024)
	for s: float in [-1.0, 1.0]:
		var x := 1.079 * s
		_kasten(k, GRUEN, Vector3(x, 0.733, 0.077), Vector3(0.236, 1.21, 0.614), 0.035)
		_holm(k, STAHL, Vector3(x, 0.22, 0.735), Vector3(x, 1.15, 0.188), 0.198, 0.209, 0.021)
		_holm(k, STAHL, Vector3(x, 0.22, -0.676), Vector3(x, 1.15, -0.073), 0.198, 0.209, 0.021)
		_welle(k, DUNKEL, Vector3(0.77 * s, 1.19, 0.067), Vector3(1.247 * s, 1.19, 0.067), 0.215, 16)
		_welle(k, OCKER, Vector3(1.223 * s, 1.19, 0.067), Vector3(1.287 * s, 1.19, 0.067), 0.15, 16)
		_lochkranz(k, Vector3(1.286 * s, 1.19, 0.067), Vector3.RIGHT * s, 0.106, 6, 0.02)
		for z: float in [-0.88, 0.88]:
			_bolzen(k, Vector3(1.115 * s, 0.18, z), Vector3.UP, 0.049)

	# Feuerschale mit geschlossenem Boden und zurückgesetzter Innenwand.
	k.push(Vector3(0, 0, 0.065))
	k.mat(Color("66493e"), 0.35, 0.77)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.283), Vector2(0.49, 0.283),
		Vector2(0.704, 0.43), Vector2(0.846, 0.77),
		Vector2(0.91, 1.32), Vector2(0.89, 1.723),
		Vector2(0.811, 1.779), Vector2(0.706, 1.779),
		Vector2(0.683, 1.55), Vector2(0.612, 0.836),
		Vector2(0.46, 0.55), Vector2(0, 0.55)
	]), 32)
	k.mat(GRUEN, 0.57, 0.59)
	k.lathe(PackedVector2Array([
		Vector2(0.661, 0.415), Vector2(0.759, 0.415),
		Vector2(0.872, 0.774), Vector2(0.935, 1.287),
		Vector2(0.933, 1.514), Vector2(0.862, 1.514),
		Vector2(0.847, 1.272), Vector2(0.78, 0.785),
		Vector2(0.661, 0.415)
	]), 28)
	for y: float in [0.762, 1.365]:
		var r := 0.873 if y < 1.0 else 0.932
		_ring(k, STAHL, Vector3(0, y, 0), Vector3.UP, r, 0.054, 28)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, float(i) * 30.0, 0))
		_holm(k, EISEN, Vector3(0.829, 0.667, 0), Vector3(0.93, 1.45, 0), 0.083, 0.071, 0.008)
		k.pop()

	k.mat(GLUT, 0.16, 0.37, 1.0)
	k.push(Vector3(0, 1.559, 0)).cyl(0.924, 0.101, 32, 0.008).pop()
	k.mat(Color("ffcf68"), 0.12, 0.34, 1.0)
	k.push(Vector3(0, 1.669, 0)).cyl(0.7, 0.08, 32, 0.005).pop()
	k.mat(DUNKEL, 0.71, 0.5)
	k.lathe(PackedVector2Array([
		Vector2(0.704, 1.593), Vector2(0.946, 1.593),
		Vector2(0.977, 1.652), Vector2(0.977, 1.728),
		Vector2(0.931, 1.801), Vector2(0.718, 1.801),
		Vector2(0.704, 1.593)
	]), 32)
	_lochkranz(k, Vector3(0, 1.8, 0), Vector3.UP, 0.864, 12, 0.032)
	k.pop()

	# Kurze offene Gießrinne mit feuerfester Auskleidung.
	k.push(Vector3(0, 1.642, -0.85), Vector3(-12, 0, 0))
	_kasten(k, EISEN, Vector3(0, -0.048, 0), Vector3(0.53, 0.119, 0.445), 0.017)
	for s: float in [-1.0, 1.0]:
		_kasten(k, OCKER, Vector3(0.224 * s, 0.037, 0), Vector3(0.091, 0.206, 0.445), 0.014)
	k.mat(GLUT, 0.15, 0.41, 0.94)
	k.box(Vector3(0.348, 0.045, 0.432), 0.008, Vector3(0, 0.019, 0))
	k.pop()

	# Rückwärtiger Haubenträger und Hohlhaube.
	for s: float in [-1.0, 1.0]:
		_kasten(k, STAHL, Vector3(0.607 * s, 1.275, 0.876), Vector3(0.143, 2.272, 0.19), 0.016)
		_holm(k, HELL, Vector3(0.607 * s, 2.31, 0.876), Vector3(0.607 * s, 2.31, 0.302), 0.138, 0.152)
		_kasten(k, ORANGE, Vector3(0.607 * s, 1.925, 0.876), Vector3(0.195, 0.142, 0.235), 0.012)
	k.push(Vector3(0, 0, 0.065))
	k.mat(HELL, 0.55, 0.56)
	k.lathe(PackedVector2Array([
		Vector2(0.878, 2.025), Vector2(0.975, 2.025),
		Vector2(0.975, 2.137), Vector2(0.834, 2.258),
		Vector2(0.396, 2.531), Vector2(0.342, 2.584),
		Vector2(0.342, 2.763), Vector2(0.259, 2.763),
		Vector2(0.259, 2.536), Vector2(0.751, 2.201),
		Vector2(0.878, 2.104), Vector2(0.878, 2.025)
	]), 32)
	_ring(k, DUNKEL, Vector3(0, 2.071, 0), Vector3.UP, 0.964, 0.043, 28)
	k.mat(STAHL, 0.72, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.253, 2.706), Vector2(0.401, 2.706),
		Vector2(0.401, 2.8), Vector2(0.253, 2.8),
		Vector2(0.253, 2.706)
	]), 24)
	k.pop()

	_kasten(k, GRUEN, Vector3(-1.105, 0.576, -0.47), Vector3(0.326, 0.583, 0.352), 0.027)
	_kasten(k, GUMMI, Vector3(-1.105, 0.657, -0.658), Vector3(0.246, 0.217, 0.055), 0.013)
	k.mat(Color("77d995"), 0.08, 0.28, 0.7)
	k.box(Vector3(0.189, 0.153, 0.036), 0.012, Vector3(-1.105, 0.66, -0.687))
	_leitung(k, WASSER, PackedVector3Array([
		Vector3(-1.11, 0.52, -0.352), Vector3(-1.205, 0.815, -0.257),
		Vector3(-1.128, 1.445, -0.229), Vector3(-0.937, 1.445, -0.128)
	]), 0.039)
	_leitung(k, STROM, PackedVector3Array([
		Vector3(-1.104, 0.416, -0.494), Vector3(-1.181, 0.284, -0.643),
		Vector3(-0.957, 0.22, -0.768), Vector3(-0.525, 0.24, -0.718),
		Vector3(-0.446, 0.618, -0.666)
	]), 0.032)


static func _flutlicht(k: MeshKit) -> void:
	# Montagefuß und schwenkbarer Mast.
	_kasten(k, STAHL, Vector3(0, 0.045, 0), Vector3(0.667, 0.09, 0.8), 0.021)
	_welle(k, DUNKEL, Vector3(0, 0.074, 0.061), Vector3(0, 0.184, 0.061), 0.245, 20)
	_welle(k, GRUEN, Vector3(0, 0.16, 0.061), Vector3(0, 0.337, 0.061), 0.182, 20)
	_welle(k, HELL, Vector3(0, 0.301, 0.061), Vector3(0, 1.42, 0.061), 0.096, 16)
	_welle(k, ORANGE, Vector3(0, 0.321, 0.061), Vector3(0, 0.405, 0.061), 0.123, 16)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(0.248 * s, 0.09, 0.297 * t), Vector3.UP, 0.033)

	_kasten(k, GRUEN, Vector3(0, 0.642, 0.147), Vector3(0.292, 0.328, 0.251), 0.028)
	_kasten(k, CREME, Vector3(0, 0.647, 0.282), Vector3(0.246, 0.276, 0.044), 0.01)
	_leitung(k, STROM, PackedVector3Array([
		Vector3(0.14, 0.12, 0.15), Vector3(0.181, 0.236, 0.161),
		Vector3(0.161, 0.411, 0.18), Vector3(0.112, 0.542, 0.194)
	]), 0.022)

	# Geschweißte Gabel mit vier einzeln gelagerten Reflektoren.
	_kasten(k, STAHL, Vector3(0, 1.277, 0.187), Vector3(1.2, 0.117, 0.123), 0.018)
	for s: float in [-1.0, 1.0]:
		_kasten(k, STAHL, Vector3(0.547 * s, 1.294, 0.078), Vector3(0.106, 0.929, 0.147), 0.016)
		_holm(k, GRUEN, Vector3(0, 0.785, 0.106), Vector3(0.539 * s, 1.254, 0.165), 0.083, 0.085)
		_leitung(k, STROM, PackedVector3Array([
			Vector3(0.083 * s, 0.771, 0.187), Vector3(0.145 * s, 0.953, 0.255),
			Vector3(0.362 * s, 1.113, 0.258), Vector3(0.409 * s, 1.373, 0.251),
			Vector3(0.329 * s, 1.562, 0.19)
		]), 0.019)
		for j: int in range(2):
			var y := 1.031 + float(j) * 0.519
			var x := 0.277 * s
			_welle(k, OCKER, Vector3(0.405 * s, y, 0.046), Vector3(0.593 * s, y, 0.046), 0.073, 12)
			_welle(k, STAHL, Vector3(0, y, 0.053), Vector3(x, y, 0.053), 0.049, 10)
			k.push(Vector3(x, y, -0.08), Vector3(-90, 0, 0))
			k.mat(GRUEN, 0.57, 0.5)
			k.lathe(PackedVector2Array([
				Vector2(0, -0.295), Vector2(0.116, -0.295),
				Vector2(0.152, -0.258), Vector2(0.17, -0.167),
				Vector2(0.236, 0.028), Vector2(0.241, 0.144),
				Vector2(0.22, 0.181), Vector2(0, 0.181)
			]), 20)
			for a: float in [-0.224, -0.16, -0.096]:
				_ring(k, DUNKEL, Vector3(0, a, 0), Vector3.UP, 0.17 + (a + 0.224) * 0.32, 0.019, 16)
			k.mat(CREME, 0.51, 0.42)
			k.lathe(PackedVector2Array([
				Vector2(0.197, 0.136), Vector2(0.25, 0.136),
				Vector2(0.25, 0.226), Vector2(0.232, 0.25),
				Vector2(0.202, 0.25), Vector2(0.197, 0.136)
			]), 24)
			k.mat(CHROM, 0.87, 0.24)
			k.lathe(PackedVector2Array([
				Vector2(0.068, 0.155), Vector2(0.201, 0.17),
				Vector2(0.209, 0.226), Vector2(0.17, 0.222),
				Vector2(0.068, 0.185), Vector2(0.068, 0.155)
			]), 20)
			k.mat(Color("fff1bd"), 0.11, 0.23, 1.0)
			k.push(Vector3(0, 0.218, 0)).cyl(0.186, 0.065, 24, 0.009).pop()
			k.mat(Color("fff9df"), 0.03, 0.18, 1.0)
			k.push(Vector3(0, 0.246, 0)).ellipsoid(Vector3(0.133, 0.041, 0.133), 16, 6).pop()
			k.pop()


static func _wrackstueck(k: MeshKit) -> void:
	# Aufgerissene Seitenwand. Die Kontur bildet die offenen Bruchkanten.
	k.push(Vector3(0, 0, 2.13))
	k.mat(HELL, 0.46, 0.64)
	k.extrude(PackedVector2Array([
		Vector2(-2.5, -1.35), Vector2(-2.218, -1.456),
		Vector2(-1.785, -1.333), Vector2(-1.27, -1.428),
		Vector2(-0.743, -1.301), Vector2(0.225, -1.394),
		Vector2(0.894, -1.406), Vector2(1.372, -1.266),
		Vector2(1.845, -1.387), Vector2(2.274, -1.287),
		Vector2(2.174, -1.005), Vector2(2.5, -0.816),
		Vector2(2.118, -0.74), Vector2(2.362, -0.494),
		Vector2(2.013, -0.345), Vector2(2.224, -0.125),
		Vector2(1.844, 0.044), Vector2(2.109, 0.327),
		Vector2(1.802, 0.299), Vector2(1.981, 0.732),
		Vector2(1.591, 0.605), Vector2(1.347, 1.066),
		Vector2(1.212, 0.84), Vector2(0.933, 1.258),
		Vector2(0.681, 1.027), Vector2(0.484, 1.399),
		Vector2(0.241, 1.12), Vector2(-0.048, 1.5),
		Vector2(-0.481, 1.281), Vector2(-0.721, 1.392),
		Vector2(-1.155, 1.202), Vector2(-1.474, 1.424),
		Vector2(-1.782, 1.196), Vector2(-2.245, 1.333),
		Vector2(-2.102, 0.807), Vector2(-2.411, 0.697),
		Vector2(-2.143, 0.35), Vector2(-2.434, 0.059),
		Vector2(-2.263, -0.197), Vector2(-2.473, -0.521),
		Vector2(-2.234, -0.923)
	]), 0.14, 0.009, 18.0)
	k.pop()

	# Abgerissene Bodenfelder, mit versetzten Zacken und fehlender Ecke.
	k.push(Vector3(0, -1.427, 0), Vector3(90, 0, 0))
	k.mat(Color("9baea9"), 0.54, 0.65)
	k.extrude(PackedVector2Array([
		Vector2(-2.4, 2.142), Vector2(2.232, 2.142),
		Vector2(2.386, 1.739), Vector2(2.166, 1.314),
		Vector2(2.426, 0.844), Vector2(2.13, 0.681),
		Vector2(2.316, 0.26), Vector2(1.83, 0.154),
		Vector2(1.945, -0.269), Vector2(1.534, -0.352),
		Vector2(1.681, -0.781), Vector2(1.172, -0.671),
		Vector2(0.875, -1.147), Vector2(0.726, -0.9),
		Vector2(0.445, -1.537), Vector2(0.17, -1.379),
		Vector2(-0.021, -1.939), Vector2(-0.29, -1.581),
		Vector2(-0.621, -2.046), Vector2(-0.85, -1.733),
		Vector2(-1.214, -2.2), Vector2(-1.473, -1.838),
		Vector2(-1.678, -2.009), Vector2(-1.84, -1.625),
		Vector2(-2.205, -1.753), Vector2(-2.093, -1.226),
		Vector2(-2.433, -1.005), Vector2(-2.173, -0.574),
		Vector2(-2.4, -0.216), Vector2(-2.17, 0.268),
		Vector2(-2.482, 0.903), Vector2(-2.241, 1.312)
	]), 0.146, 0.008, 15.0)
	k.pop()

	# Hüllfelder mit aufgesetzten, unterschiedlich langen Versteifungen.
	for i: int in range(3):
		var x := -1.499 + 1.117 * float(i)
		_kasten(k, CREME if i == 1 else HELL, Vector3(x, -0.574, 2.056), Vector3(1.074, 1.163, 0.068), 0.013)
		_kasten(k, STAHL, Vector3(x, -0.575, 2.015), Vector3(0.957, 0.057, 0.064), 0.006)
		for s: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(x + s * 0.451, -0.132, 2.025), Vector3.FORWARD, 0.033)
			_bolzen(k, Vector3(x + s * 0.451, -1.063, 2.025), Vector3.FORWARD, 0.033)

	# Unterbrochene Längsträger.
	_kasten(k, STAHL, Vector3(-0.126, -1.208, 1.865), Vector3(4.414, 0.204, 0.252), 0.017)
	_kasten(k, DUNKEL, Vector3(-0.08, 0.268, 1.906), Vector3(3.901, 0.167, 0.207), 0.012)
	_kasten(k, EISEN, Vector3(-0.135, 0.268, 1.809), Vector3(3.922, 0.226, 0.061), 0.009)

	var xs: Array[float] = [-1.863, -0.571, 0.769, 1.687]
	var hoehen: Array[float] = [1.029, 1.333, 0.825, 0.395]
	var enden: Array[float] = [-1.67, -1.883, -1.093, -0.337]
	for i: int in range(4):
		var x := xs[i]
		var oben := hoehen[i]
		var ende := enden[i]
		var a := Vector3(x, -1.26, 1.862)
		var b := Vector3(x, oben, 1.862)
		_holm(k, STAHL, a, b, 0.098, 0.279, 0.009)
		for s: float in [-1.0, 1.0]:
			var v := Vector3(0, 0, 0.128 * s)
			_holm(k, STAHL, a + v, b + v, 0.236, 0.063, 0.007)
		var c := Vector3(x, -1.246, ende)
		_holm(k, STAHL, a, c, 0.098, 0.226, 0.009)
		for s: float in [-1.0, 1.0]:
			var v := Vector3(0, 0.099 * s, 0)
			_holm(k, STAHL, a + v, c + v, 0.222, 0.053, 0.007)
		_holm(k, EISEN, Vector3(x, -1.247, 1.245), Vector3(x, -0.653, 1.83), 0.139, 0.155)
		_kasten(k, ORANGE, Vector3(x, -1.127, 0.577), Vector3(0.262, 0.105, 0.345), 0.011)
		_bolzen(k, Vector3(x, -1.075, 0.577), Vector3.UP, 0.045)
		var knick := Vector3(x + 0.151 * sin(float(i) * 2.37 + 0.4), oben + 0.129, 1.631)
		_holm(k, DUNKEL, b - Vector3.UP * 0.087, knick, 0.126, 0.176, 0.01)

	# Nach außen umgelegte Blechzungen.
	k.push(Vector3(1.71, 0.131, 2.065), Vector3(-19, -31, -8))
	k.mat(HELL, 0.51, 0.6)
	k.extrude(PackedVector2Array([
		Vector2(-0.173, -0.192), Vector2(0.222, -0.259),
		Vector2(0.627, -0.049), Vector2(0.338, 0.031),
		Vector2(0.531, 0.389), Vector2(0.104, 0.271),
		Vector2(-0.154, 0.387)
	]), 0.094, 0.007)
	k.pop()
	k.push(Vector3(-1.17, -1.359, -1.593), Vector3(63, 0, 9))
	k.mat(CREME, 0.43, 0.62)
	k.extrude(PackedVector2Array([
		Vector2(-0.435, 0.057), Vector2(0.406, 0.057),
		Vector2(0.324, -0.281), Vector2(0.117, -0.159),
		Vector2(-0.119, -0.489), Vector2(-0.332, -0.27)
	]), 0.088, 0.007)
	k.pop()

	# Abgerissene Leitungstrasse und frei auslaufende Kabelenden.
	_kasten(k, DUNKEL, Vector3(-0.812, 0.704, 1.776), Vector3(2.611, 0.189, 0.217), 0.016)
	var farben: Array[Color] = [STROM, WASSER, DATEN, TREIBSTOFF]
	for i: int in range(4):
		var y := 0.643 + 0.082 * float(i)
		var z := 1.661 - 0.049 * float(i)
		var laenge := 0.823 + 0.184 * float(i)
		var q := Vector3(0.56 + float(i) * 0.233, -laenge + 0.343, 0.27 - float(i) * 0.318)
		var vor := Vector3(q.x - 0.096, q.y + 0.255, q.z + 0.285)
		_leitung(k, farben[i], PackedVector3Array([
			Vector3(-1.927, y, 1.737), Vector3(-1.62, y, z),
			Vector3(-0.674, y, z), Vector3(0.126, y - 0.038, z),
			Vector3(0.39 + 0.164 * float(i), y - 0.135, z - 0.289),
			Vector3(q.x + 0.106, 0.114, 0.762 - float(i) * 0.14),
			vor, q
		]), 0.033 + 0.003 * float(i))
		var d := (q - vor).normalized()
		_welle(k, GUMMI, q - d * 0.092, q + d * 0.025, 0.051, 10)
		_welle(k, KUPFER, q + d * 0.012, q + d * 0.117, 0.021, 8, 0.002)
	for x: float in [-1.721, -0.727, 0.136]:
		_kasten(k, ORANGE, Vector3(x, 0.759, 1.621), Vector3(0.09, 0.422, 0.295), 0.012)

	# Schief stehender Rest eines Schaltschranks.
	k.push(Vector3(-1.279, -0.813, 0.919), Vector3(0, -8, -6))
	_kasten(k, GRUEN, Vector3.ZERO, Vector3(0.718, 1.032, 0.513), 0.032)
	_kasten(k, GUMMI, Vector3(0, 0.092, -0.265), Vector3(0.578, 0.632, 0.065), 0.016)
	_kasten(k, STAHL, Vector3(0.034, 0.101, -0.296), Vector3(0.426, 0.429, 0.058), 0.013)
	for j: int in range(5):
		_kasten(k, EISEN, Vector3(0.03, -0.037 + 0.066 * float(j), -0.335), Vector3(0.325, 0.035, 0.048), 0.006)
	k.pop()


static func _triebwerk(k: MeshKit) -> void:
	# Lokales Y entspricht der Schubachse +Z.
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	# Geschlossener Flansch und Brennkammer.
	k.mat(STAHL, 0.72, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.6), Vector2(0.945, -1.6),
		Vector2(1.011, -1.548), Vector2(1.011, -1.39),
		Vector2(0.938, -1.343), Vector2(0.663, -1.343),
		Vector2(0.607, -1.271), Vector2(0, -1.271)
	]), 32)
	_lochkranz(k, Vector3(0, -1.344, 0), Vector3.UP, 0.856, 16, 0.049)
	_welle(k, GRUEN, Vector3(0, -1.403, 0), Vector3(0, -0.691, 0), 0.632, 24)
	_welle(k, DUNKEL, Vector3(0, -1.28, 0), Vector3(0, -1.114, 0), 0.705, 24)
	_welle(k, HELL, Vector3(0, -0.843, 0), Vector3(0, -0.653, 0), 0.679, 24)
	_ring(k, OCKER, Vector3(0, -1.103, 0), Vector3.UP, 0.644, 0.041, 24)
	_ring(k, EISEN, Vector3(0, -0.835, 0), Vector3.UP, 0.659, 0.043, 24)

	for i: int in range(12):
		var winkel := float(i) * 30.0
		k.push(Vector3.ZERO, Vector3(0, winkel, 0))
		_holm(k, STAHL, Vector3(0.846, -1.415, 0), Vector3(0.604, -0.733, 0), 0.091, 0.101, 0.012)
		k.pop()

	# Durchgehende Glockenwand mit gerundetem Hals und hohler Mündung.
	# Die Innenkontur bleibt auch im steilen Übergang deutlich über 50 mm entfernt.
	k.mat(Color("707b80"), 0.83, 0.42)
	k.lathe(PackedVector2Array([
		Vector2(0.353, -0.743),
		Vector2(0.578, -0.743),
		Vector2(0.602, -0.658),
		Vector2(0.557, -0.536),
		Vector2(0.485, -0.422),
		Vector2(0.448, -0.311),
		Vector2(0.451, -0.199),
		Vector2(0.495, -0.041),
		Vector2(0.596, 0.16),
		Vector2(0.752, 0.404),
		Vector2(0.902, 0.675),
		Vector2(1.018, 0.947),
		Vector2(1.102, 1.222),
		Vector2(1.153, 1.467),
		Vector2(1.153, 1.56),
		Vector2(1.046, 1.56),
		Vector2(1.046, 1.478),
		Vector2(0.994, 1.248),
		Vector2(0.912, 0.988),
		Vector2(0.798, 0.722),
		Vector2(0.65, 0.459),
		Vector2(0.492, 0.216),
		Vector2(0.389, 0.003),
		Vector2(0.344, -0.173),
		Vector2(0.34, -0.326),
		Vector2(0.38, -0.461),
		Vector2(0.449, -0.575),
		Vector2(0.466, -0.634),
		Vector2(0.353, -0.634),
		Vector2(0.353, -0.743)
	]), 40, 42.0)

	# Dunkle, dicke Auskleidung im heißen Teil der Düse.
	k.mat(Color("443d39"), 0.53, 0.73)
	k.lathe(PackedVector2Array([
		Vector2(0.3, -0.635), Vector2(0.473, -0.635),
		Vector2(0.455, -0.573), Vector2(0.386, -0.455),
		Vector2(0.346, -0.323), Vector2(0.35, -0.175),
		Vector2(0.395, 0.001), Vector2(0.497, 0.211),
		Vector2(0.654, 0.454), Vector2(0.604, 0.483),
		Vector2(0.445, 0.241), Vector2(0.34, 0.028),
		Vector2(0.292, -0.16), Vector2(0.289, -0.336),
		Vector2(0.332, -0.479), Vector2(0.393, -0.582),
		Vector2(0.3, -0.582), Vector2(0.3, -0.635)
	]), 32, 42.0)

	# Rußgeschwärzter, umgebördelter Mündungsring.
	k.mat(RUSS, 0.44, 0.82)
	k.lathe(PackedVector2Array([
		Vector2(1.091, 1.305), Vector2(1.136, 1.305),
		Vector2(1.169, 1.438), Vector2(1.2, 1.479),
		Vector2(1.2, 1.559), Vector2(1.171, 1.6),
		Vector2(1.031, 1.6), Vector2(1.008, 1.562),
		Vector2(1.006, 1.46), Vector2(0.979, 1.329),
		Vector2(1.037, 1.318), Vector2(1.069, 1.469),
		Vector2(1.091, 1.469), Vector2(1.091, 1.305)
	]), 40, 34.0)

	# Verstärkungsringe und längs geführte Kühlrippen.
	_ring(k, KUPFER, Vector3(0, -0.32, 0), Vector3.UP, 0.466, 0.047, 24)
	_ring(k, STAHL, Vector3(0, 0.393, 0), Vector3.UP, 0.748, 0.042, 28)
	_ring(k, DUNKEL, Vector3(0, 1.089, 0), Vector3.UP, 1.067, 0.043, 32)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, 30.0 * float(i), 0))
		k.mat(KUPFER, 0.77, 0.49)
		k.tube(PackedVector3Array([
			Vector3(0.497, -0.442, 0),
			Vector3(0.454, -0.31, 0),
			Vector3(0.461, -0.2, 0),
			Vector3(0.503, -0.041, 0),
			Vector3(0.605, 0.16, 0),
			Vector3(0.762, 0.404, 0),
			Vector3(0.912, 0.675, 0),
			Vector3(1.028, 0.947, 0),
			Vector3(1.11, 1.222, 0),
			Vector3(1.139, 1.348, 0)
		]), 0.026, 6, true)
		k.pop()

	# Treibstoffverteiler mit zwei Flanschverschraubungen.
	_leitung(k, TREIBSTOFF, PackedVector3Array([
		Vector3(0.73, -1.423, -0.232),
		Vector3(0.856, -1.304, -0.271),
		Vector3(0.892, -1.125, -0.276),
		Vector3(0.883, -0.724, -0.265),
		Vector3(0.774, -0.531, -0.197),
		Vector3(0.566, -0.476, -0.115),
		Vector3(0.461, -0.463, -0.068)
	]), 0.083)
	_welle(k, DUNKEL, Vector3(0.885, -1.139, -0.273), Vector3(0.885, -1.029, -0.273), 0.119, 12)
	_welle(k, OCKER, Vector3(0.885, -0.835, -0.268), Vector3(0.885, -0.767, -0.268), 0.111, 12)
	_holm(k, ORANGE, Vector3(0.585, -0.801, -0.183), Vector3(0.888, -0.801, -0.268), 0.09, 0.111)
	_leitung(k, WASSER, PackedVector3Array([
		Vector3(-0.625, -1.427, 0.38),
		Vector3(-0.768, -1.259, 0.461),
		Vector3(-0.739, -0.807, 0.448),
		Vector3(-0.55, -0.605, 0.325),
		Vector3(-0.406, -0.398, 0.231)
	]), 0.048)
	_leitung(k, DATEN, PackedVector3Array([
		Vector3(-0.329, -1.421, -0.622),
		Vector3(-0.419, -1.198, -0.706),
		Vector3(-0.412, -0.907, -0.634),
		Vector3(-0.313, -0.781, -0.537)
	]), 0.031)
	k.pop()

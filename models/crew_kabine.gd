extends RefCounted

const GRUEN := Color("536e60")
const HELLGRUEN := Color("809181")
const DUNKELGRUEN := Color("344c43")
const CREME := Color("d3cbb3")
const ELFENBEIN := Color("e4dcc6")
const WEINROT := Color("813e40")
const ROTHELL := Color("a65b50")
const STAHL := Color("818a88")
const BLECH := Color("626e70")
const EISEN := Color("394347")
const GUMMI := Color("222a2c")
const GELB := Color("dda83e")
const ROST := Color("985737")
const STOFF := Color("b8b39f")
const PAPIER := Color("ddd5ba")
const TINTE := Color("384c52")
const GLAS := Color("263d40")


static func ids() -> PackedStringArray:
	return [
		"k_bett", "k_hochbett", "k_schrank", "k_schreibtisch",
		"k_kugelsessel", "k_plakat", "k_wandlamellen", "k_eimer",
		"k_gelenklampe", "k_nachttisch", "k_kabinentuer",
		"k_vorhangfenster"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ZERO
	match id:
		"k_bett":
			_bett(k)
			mass = Vector3(2.0, 0.9, 0.95)
		"k_hochbett":
			_hochbett(k)
			mass = Vector3(2.1, 2.1, 1.0)
		"k_schrank":
			_schrank(k)
			mass = Vector3(0.95, 2.0, 0.5)
		"k_schreibtisch":
			_schreibtisch(k)
			mass = Vector3(1.3, 1.0, 0.65)
		"k_kugelsessel":
			_kugelsessel(k)
			mass = Vector3(0.95, 1.05, 0.9)
		"k_plakat":
			_plakat(k)
			mass = Vector3(0.7, 0.95, 0.03)
		"k_wandlamellen":
			_wandlamellen(k)
			mass = Vector3(1.9, 1.1, 0.14)
		"k_eimer":
			_eimer(k)
			mass = Vector3(0.36, 0.46, 0.3)
		"k_gelenklampe":
			_gelenklampe(k)
			mass = Vector3(0.3, 0.7, 0.45)
		"k_nachttisch":
			_nachttisch(k)
			mass = Vector3(0.45, 0.5, 0.4)
		"k_kabinentuer":
			_kabinentuer(k)
			mass = Vector3(0.95, 1.9, 0.08)
		"k_vorhangfenster":
			_vorhangfenster(k)
			mass = Vector3(1.5, 1.1, 0.16)
	if mass != Vector3.ZERO:
		var fertig := MeshKit.new()
		var faktor := mass / k.aabb().size
		fertig.add_kit(k, Transform3D(Basis.from_scale(faktor), Vector3.ZERO))
		k = fertig
	return k.recenter()


# Gemeinsame Beschlaege und Oberflaechen.

static func _kasten(k: MeshKit, p: Vector3, groesse: Vector3, farbe: Color, fase := 0.004, metall := 0.3, rau := 0.65) -> void:
	k.mat(farbe, metall, rau).box(groesse, fase, p)


static func _stange(k: MeshKit, a: Vector3, b: Vector3, r: float, farbe: Color, seiten := 10) -> void:
	k.mat(farbe, 0.65, 0.44)
	k.push_dir((a + b) * 0.5, b - a).cyl(r, a.distance_to(b), seiten, r * 0.15).pop()


static func _strebe(k: MeshKit, a: Vector3, b: Vector3, breite: float, tiefe: float, farbe: Color) -> void:
	k.mat(farbe, 0.52, 0.56)
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b), tiefe), minf(breite, tiefe) * 0.15)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, r: float, tiefe: float, farbe: Color, seiten := 16) -> void:
	k.mat(farbe, 0.45, 0.53)
	k.push_dir(p, Vector3.FORWARD).cyl(r, tiefe, seiten, minf(0.002, tiefe * 0.2)).pop()


static func _schrift(k: MeshKit, p: Vector3, wort: String, hoehe: float, farbe: Color, licht := 0.0) -> void:
	k.mat(farbe, 0.0, 0.75, licht)
	k.push(p, Vector3(0, 180, 0)).label(wort, hoehe).pop()


static func _rahmen(k: MeshKit, p: Vector3, w: float, h: float, steg: float, r: float, d: float, farbe: Color, seg := 3) -> void:
	k.mat(farbe, 0.45, 0.56)
	k.push(p)
	k.frame(
		MeshKit.round_rect(w, h, r, seg),
		MeshKit.round_rect(w - 2.0 * steg, h - 2.0 * steg, maxf(0.001, r - steg), seg),
		d
	)
	k.pop()


static func _griff(k: MeshKit, p: Vector3, breite: float, ausladung: float, r: float, farbe: Color) -> void:
	var halb := breite * 0.5
	var linie := PackedVector3Array([
		p + Vector3(-halb, 0, 0),
		p + Vector3(-halb, 0, -ausladung * 0.65),
		p + Vector3(-halb + r * 1.6, 0, -ausladung),
		p + Vector3(halb - r * 1.6, 0, -ausladung),
		p + Vector3(halb, 0, -ausladung * 0.65),
		p + Vector3(halb, 0, 0)
	])
	k.mat(farbe, 0.48, 0.52).tube(linie, r, 8)


static func _rostfahne(k: MeshKit, p: Vector3, laenge: float, breite: float) -> void:
	k.mat(ROST, 0.08, 0.93)
	k.push(p)
	k.extrude(PackedVector2Array([
		Vector2(-breite, 0),
		Vector2(breite, 0),
		Vector2(breite * 0.46, -laenge * 0.24),
		Vector2(breite * 0.27, -laenge),
		Vector2(-breite * 0.12, -laenge * 0.69),
		Vector2(-breite * 0.35, -laenge * 0.36)
	]), 0.0012, 0.0)
	k.pop()


# Bettzeug mit gewellter Oberseite und umgeschlagener Webkante.

static func _kissen(k: MeshKit, p: Vector3, farbe: Color, winkel: float) -> void:
	k.push(p, Vector3(0, winkel, -5))
	k.mat(farbe, 0.0, 0.96)
	k.ellipsoid(Vector3(0.239, 0.092, 0.304), 16, 8)
	var naht := PackedVector3Array()
	for i: int in 25:
		var a := TAU * float(i) / 24.0
		naht.push_back(Vector3(0.237 * cos(a), -0.003, 0.302 * sin(a)))
	k.mat(STOFF, 0.0, 0.94).tube(naht, 0.004, 5, false)
	for s: float in [-1.0, 1.0]:
		k.mat(farbe, 0.0, 0.95)
		k.push(Vector3(0.105, 0.035, s * 0.125), Vector3(0, 0, -9))
		k.ellipsoid(Vector3(0.112, 0.049, 0.114), 8, 4)
		k.pop()
	k.pop()


static func _deckenpunkt(u: float, v: float, variante: int) -> Vector3:
	var z := -0.377 + 0.754 * v
	var anfang := -0.305 + 0.087 * sin(v * 3.9 + variante) + 0.045 * v
	var x := lerpf(anfang, 0.915, u)
	var welle := 0.013 * sin(18.0 * v + 4.0 * u + variante)
	welle += 0.008 * cos(13.0 * u - 8.0 * v)
	var rand := pow(absf(v * 2.0 - 1.0), 8.0)
	var y := 0.044 + welle - 0.065 * rand
	y += 0.037 * exp(-pow((u - 0.15) / 0.09, 2.0))
	y -= 0.032 * pow(u, 9.0)
	return Vector3(x, y, z)


static func _decke(k: MeshKit, farbe: Color, saum: Color, variante: int) -> void:
	var nx := 12
	var nz := 10
	var oben := PackedInt32Array()
	var unten := PackedInt32Array()
	for i: int in nx + 1:
		for j: int in nz + 1:
			var u := float(i) / nx
			var v := float(j) / nz
			var p := _deckenpunkt(u, v, variante)
			var dx := _deckenpunkt(u + 0.002, v, variante) - _deckenpunkt(u - 0.002, v, variante)
			var dz := _deckenpunkt(u, v + 0.002, variante) - _deckenpunkt(u, v - 0.002, variante)
			var n := dz.cross(dx).normalized()
			k.mat(farbe, 0.0, 0.96)
			oben.push_back(k.vert(p, n))
			k.mat(saum, 0.0, 0.94)
			unten.push_back(k.vert(p - Vector3(0, 0.018, 0), -n))
	for i: int in nx:
		for j: int in nz:
			var a := i * (nz + 1) + j
			var b := a + nz + 1
			k.quad(oben[a], oben[b], oben[b + 1], oben[a + 1])
			k.quad(unten[a], unten[a + 1], unten[b + 1], unten[b])
	for j: int in nz:
		for i: int in [0, nx]:
			var a := i * (nz + 1) + j
			k.quad(oben[a], oben[a + 1], unten[a + 1], unten[a])
	for i: int in nx:
		for j: int in [0, nz]:
			var a := i * (nz + 1) + j
			var b := a + nz + 1
			k.quad(oben[a], unten[a], unten[b], oben[b])

	# Zurueckgeschlagener, heller Streifen.
	var falte := PackedInt32Array()
	for i: int in 5:
		for j: int in 13:
			var t := float(i) / 4.0
			var v := float(j) / 12.0
			var p := _deckenpunkt(0.018 + t * 0.177, v, variante)
			p.y += 0.012 + 0.023 * sin(PI * t)
			k.mat(saum, 0.0, 0.97)
			falte.push_back(k.vert(p, Vector3(0.23 * (t - 0.5), 1, 0).normalized()))
	for i: int in 4:
		for j: int in 12:
			var a := i * 13 + j
			k.quad(falte[a], falte[a + 13], falte[a + 14], falte[a + 1])

	var kante := PackedVector3Array()
	for j: int in 19:
		var v := float(j) / 18.0
		var p := _deckenpunkt(0.195, v, variante) + Vector3(0, 0.015, 0)
		kante.push_back(p)
		var d := 0.032 + 0.019 * absf(sin(j * 2.73))
		k.mat(ELFENBEIN if j % 3 != 0 else STOFF, 0.0, 0.98)
		k.tube(PackedVector3Array([
			p,
			p + Vector3(d * 0.58, 0.003, 0.006 * cos(j)),
			p + Vector3(d, -0.012, 0.009 * sin(j * 4.0))
		]), 0.0038, 4)
	k.mat(saum, 0.0, 0.95).tube(kante, 0.005, 5)
	for u: float in [0.76, 0.79]:
		var streifen := PackedVector3Array()
		for j: int in 13:
			streifen.push_back(_deckenpunkt(u, float(j) / 12.0, variante) + Vector3(0, 0.005, 0))
		k.mat(saum, 0.0, 0.95).tube(streifen, 0.004, 5)


static func _gurt(k: MeshKit, x: float, farbe: Color, hoehe: float) -> void:
	var pfad := PackedVector3Array([
		Vector3(x, -0.132, -0.402),
		Vector3(x, -0.024, -0.405),
		Vector3(x, hoehe - 0.025, -0.374),
		Vector3(x, hoehe, -0.25),
		Vector3(x, hoehe + 0.008, 0.02),
		Vector3(x, hoehe - 0.005, 0.28),
		Vector3(x, hoehe - 0.032, 0.375),
		Vector3(x, -0.045, 0.403),
		Vector3(x, -0.132, 0.4)
	])
	for i: int in pfad.size() - 1:
		var a := pfad[i]
		var b := pfad[i + 1]
		var d := b - a
		k.mat(farbe, 0.0, 0.92)
		k.push((a + b) * 0.5, Vector3(rad_to_deg(atan2(d.z, d.y)), 0, 0))
		k.box(Vector3(0.055, d.length() + 0.003, 0.008), 0.0)
		k.pop()
	_rahmen(k, Vector3(x, -0.065, -0.414), 0.074, 0.058, 0.009, 0.011, 0.013, STAHL, 2)
	_kasten(k, Vector3(x, -0.064, -0.423), Vector3(0.048, 0.015, 0.008), GELB, 0.002)


static func _liege(k: MeshKit, y: float, variante: int, mit_gurten: bool) -> void:
	k.push(Vector3(0, y, 0))
	_kasten(k, Vector3(0, -0.158, 0), Vector3(1.94, 0.085, 0.816), GRUEN, 0.014)
	_kasten(k, Vector3(0, -0.067, 0), Vector3(1.89, 0.142, 0.787), STOFF, 0.039, 0.0, 0.93)
	_kasten(k, Vector3(0, -0.101, -0.394), Vector3(1.79, 0.009, 0.008), CREME, 0.003, 0.0)
	if variante == 0:
		_kissen(k, Vector3(-0.664, 0.075, 0.015), ELFENBEIN, -5)
		_decke(k, WEINROT, Color("c4947b"), 0)
	else:
		_kissen(k, Vector3(-0.652, 0.078, -0.038), Color("b5c3b4"), 7)
		_decke(k, Color("526f70"), Color("a7b6a2"), 2)
	if mit_gurten:
		_gurt(k, 0.176, GUMMI, 0.074)
		_gurt(k, 0.615, DUNKELGRUEN, 0.067)
	else:
		_gurt(k, 0.48, GUMMI, 0.073)
	k.pop()


static func _bett(k: MeshKit) -> void:
	_liege(k, 0.55, 0, true)
	for x: float in [-0.936, 0.936]:
		for z: float in [-0.349, 0.349]:
			_kasten(k, Vector3(x, 0.193, z), Vector3(0.064, 0.357, 0.066), BLECH, 0.008)
			_kasten(k, Vector3(x, 0.017, z), Vector3(0.103, 0.034, 0.102), GUMMI, 0.007)
	_kasten(k, Vector3(-0.973, 0.597, 0), Vector3(0.054, 0.606, 0.832), GRUEN, 0.015)
	_kasten(k, Vector3(-0.94, 0.699, 0), Vector3(0.03, 0.278, 0.735), HELLGRUEN, 0.012)
	_kasten(k, Vector3(-0.968, 0.884, 0), Vector3(0.064, 0.032, 0.845), STAHL, 0.009)
	_kasten(k, Vector3(0.969, 0.405, 0), Vector3(0.053, 0.245, 0.825), GRUEN, 0.012)

	# Unterbau mit einer herausgezogenen Blechschublade.
	_kasten(k, Vector3(0, 0.076, 0.014), Vector3(1.755, 0.044, 0.708), EISEN, 0.006)
	_kasten(k, Vector3(0, 0.213, 0.342), Vector3(1.744, 0.254, 0.029), DUNKELGRUEN)
	for x: float in [-0.86, 0.0, 0.86]:
		_kasten(k, Vector3(x, 0.221, 0.004), Vector3(0.029, 0.257, 0.682), GRUEN)
	_kasten(k, Vector3(-0.43, 0.218, -0.35), Vector3(0.822, 0.245, 0.042), HELLGRUEN, 0.008)
	_griff(k, Vector3(-0.43, 0.238, -0.37), 0.183, 0.036, 0.009, STAHL)
	_schrift(k, Vector3(-0.712, 0.161, -0.376), "01", 0.035, CREME)

	k.push(Vector3(0.43, 0.105, -0.23))
	_kasten(k, Vector3(0, 0, 0), Vector3(0.8, 0.021, 0.61), BLECH)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.394, 0.084, 0), Vector3(0.016, 0.185, 0.609), STAHL, 0.003)
		_kasten(k, Vector3(s * 0.389, 0.176, 0), Vector3(0.028, 0.014, 0.61), GRUEN, 0.003)
	_kasten(k, Vector3(0, 0.081, 0.297), Vector3(0.783, 0.174, 0.018), BLECH)
	_kasten(k, Vector3(0, 0.111, -0.312), Vector3(0.825, 0.244, 0.034), GRUEN, 0.008)
	_griff(k, Vector3(0, 0.132, -0.327), 0.183, 0.036, 0.009, STAHL)
	_schrift(k, Vector3(-0.276, 0.055, -0.334), "02", 0.035, CREME)
	for i: int in 3:
		k.push(Vector3(-0.18, 0.038 + 0.033 * i, -0.145), Vector3(0, i * 5 - 8, 0))
		_kasten(k, Vector3.ZERO, Vector3(0.315, 0.038, 0.236), STOFF if i != 1 else WEINROT, 0.016, 0.0, 0.94)
		k.pop()
	k.mat(DUNKELGRUEN, 0.0, 0.94).push(Vector3(0.207, 0.065, -0.151))
	k.ellipsoid(Vector3(0.135, 0.066, 0.129), 10, 5).pop()
	k.pop()
	for x: float in [-0.933, 0.933]:
		k.mat(STAHL, 0.76, 0.42).bolt(Vector3(x, 0.393, -0.411), Vector3.FORWARD, 0.012)


static func _hochbett(k: MeshKit) -> void:
	_liege(k, 0.446, 1, false)
	_liege(k, 1.571, 0, false)
	for x: float in [-1.013, 1.013]:
		for z: float in [-0.405, 0.405]:
			_kasten(k, Vector3(x, 1.05, z), Vector3(0.068, 2.1, 0.067), GRUEN, 0.009)
			_kasten(k, Vector3(x, 0.027, z), Vector3(0.094, 0.054, 0.089), EISEN, 0.006)
			_kasten(k, Vector3(x, 2.079, z), Vector3(0.074, 0.042, 0.074), GUMMI, 0.006)
		for y: float in [0.298, 0.647, 1.422, 1.91]:
			_kasten(k, Vector3(x, y, 0), Vector3(0.061, 0.055, 0.813), HELLGRUEN, 0.007)
	for y: float in [0.29, 1.414]:
		_kasten(k, Vector3(0, y, -0.412), Vector3(2.022, 0.089, 0.048), GRUEN, 0.008)
		for x: float in [-0.943, 0.943]:
			_scheibe(k, Vector3(x, y, -0.441), 0.016, 0.012, STAHL, 8)
	_kasten(k, Vector3(0, 1.919, 0.405), Vector3(2.02, 0.056, 0.054), GRUEN)
	_strebe(k, Vector3(-1, 0.319, 0.416), Vector3(0.99, 1.4, 0.416), 0.034, 0.02, BLECH)
	_strebe(k, Vector3(1, 0.319, 0.429), Vector3(-0.99, 1.4, 0.429), 0.034, 0.02, BLECH)

	# Absturzschutz mit freiem Einstieg an der Leiter.
	for x: float in [-0.95, -0.27, 0.417]:
		_kasten(k, Vector3(x, 1.716, -0.413), Vector3(0.034, 0.505, 0.038), GRUEN)
	for y: float in [1.761, 1.957]:
		_stange(k, Vector3(-0.995, y, -0.414), Vector3(0.434, y, -0.414), 0.021, HELLGRUEN, 10)
	_kasten(k, Vector3(-0.969, 1.72, 0), Vector3(0.032, 0.34, 0.751), GRUEN, 0.009)
	_kasten(k, Vector3(-0.969, 0.584, 0), Vector3(0.032, 0.304, 0.751), GRUEN, 0.009)

	for x: float in [0.565, 0.925]:
		var fuss := Vector3(x, 0.036, -0.566)
		var kopf := Vector3(x - 0.072, 1.889, -0.431)
		_strebe(k, fuss, kopf, 0.043, 0.042, STAHL)
		_kasten(k, fuss, Vector3(0.064, 0.069, 0.065), GUMMI, 0.009)
		_stange(k, kopf, kopf + Vector3(0, 0, 0.053), 0.022, GELB, 8)
	for i: int in 6:
		var t := 0.096 + i * 0.145
		var p := Vector3(0.745 - 0.072 * t, 0.036 + 1.853 * t, -0.566 + 0.135 * t)
		_kasten(k, p, Vector3(0.381, 0.031, 0.079), STAHL, 0.006)
		_kasten(k, p + Vector3(0, 0.017, -0.004), Vector3(0.282, 0.008, 0.054), GUMMI, 0.002, 0.0)
	_schrift(k, Vector3(-0.725, 1.417, -0.441), "B-2", 0.042, CREME)
	_schrift(k, Vector3(-0.725, 0.29, -0.441), "B-1", 0.042, CREME)


# Blechspind.

static func _buegel(k: MeshKit, p: Vector3, winkel: float, farbe: Color) -> void:
	k.push(p, Vector3(0, winkel, 0))
	var draht := PackedVector3Array([
		Vector3(0.023, 0.003, 0),
		Vector3(0.021, 0.027, 0),
		Vector3(0.002, 0.04, 0),
		Vector3(-0.021, 0.032, 0),
		Vector3(-0.028, 0.012, 0),
		Vector3(-0.016, -0.011, 0),
		Vector3(0, -0.027, 0),
		Vector3(0, -0.064, 0),
		Vector3(-0.142, -0.135, 0),
		Vector3(-0.157, -0.156, 0),
		Vector3(-0.14, -0.171, 0),
		Vector3(0.14, -0.171, 0),
		Vector3(0.157, -0.156, 0),
		Vector3(0.142, -0.135, 0),
		Vector3(0, -0.064, 0)
	])
	k.mat(farbe, 0.65, 0.48).tube(draht, 0.0055, 7)
	k.pop()


static func _spindtuer(k: MeshKit, offen: bool) -> void:
	_kasten(k, Vector3.ZERO, Vector3(0.448, 1.89, 0.031), HELLGRUEN if offen else GRUEN, 0.008)
	_rahmen(k, Vector3(0, 0, -0.017), 0.406, 1.836, 0.012, 0.019, 0.009, DUNKELGRUEN, 2)
	for y: float in [-0.764, 0.723]:
		for i: int in 4:
			var yy := y + 0.039 * i
			_kasten(k, Vector3(0, yy, -0.019), Vector3(0.278, 0.018, 0.009), GUMMI, 0.003)
			k.push(Vector3(0, yy + 0.008, -0.027), Vector3(-19, 0, 0))
			_kasten(k, Vector3.ZERO, Vector3(0.293, 0.022, 0.018), HELLGRUEN, 0.004)
			k.pop()
	var x := 0.165 if offen else -0.165
	_kasten(k, Vector3(x, 0.028, -0.027), Vector3(0.068, 0.213, 0.021), EISEN, 0.009)
	_kasten(k, Vector3(x, 0.038, -0.042), Vector3(0.026, 0.117, 0.024), STAHL, 0.005)
	_scheibe(k, Vector3(x, -0.045, -0.042), 0.019, 0.017, GELB, 10)
	_kasten(k, Vector3(x, -0.046, -0.052), Vector3(0.005, 0.017, 0.004), GUMMI, 0.0)
	if offen:
		for sx: float in [-0.194, 0.194]:
			_kasten(k, Vector3(sx, 0, 0.024), Vector3(0.022, 1.804, 0.026), BLECH)
		_kasten(k, Vector3(0, -0.471, 0.038), Vector3(0.354, 0.118, 0.044), DUNKELGRUEN, 0.005)
	else:
		k.push(Vector3(0.008, 0.463, -0.019), Vector3(0, 0, -7))
		_kasten(k, Vector3.ZERO, Vector3(0.236, 0.113, 0.005), CREME, 0.002, 0.0)
		_schrift(k, Vector3(0, 0.014, -0.004), "C-17", 0.039, WEINROT)
		_kasten(k, Vector3(0, -0.028, -0.004), Vector3(0.172, 0.009, 0.002), WEINROT, 0.0, 0.0)
		k.pop()
		k.push(Vector3(0.082, 0.256, -0.022), Vector3(0, 0, 13))
		_scheibe(k, Vector3.ZERO, 0.063, 0.005, GELB, 18)
		_scheibe(k, Vector3(0, 0, -0.0035), 0.051, 0.003, WEINROT, 18)
		_schrift(k, Vector3(0, 0, -0.006), "7", 0.055, CREME)
		k.pop()


static func _schrank(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 1, 0.206), Vector3(0.95, 1.99, 0.028), DUNKELGRUEN, 0.008)
	for x: float in [-0.459, 0.459]:
		_kasten(k, Vector3(x, 1, 0.031), Vector3(0.032, 1.986, 0.365), GRUEN, 0.005)
		_kasten(k, Vector3(x, 1, -0.153), Vector3(0.034, 1.974, 0.032), STAHL)
	for y: float in [0.025, 1.975]:
		_kasten(k, Vector3(0, y, 0.022), Vector3(0.95, 0.05, 0.389), GRUEN, 0.008)
	_kasten(k, Vector3(0, 1, 0.019), Vector3(0.024, 1.91, 0.361), BLECH)
	for y: float in [0.352, 1.658]:
		_kasten(k, Vector3(-0.229, y, 0.026), Vector3(0.433, 0.023, 0.344), STAHL)
		_kasten(k, Vector3(-0.229, y - 0.012, -0.145), Vector3(0.434, 0.042, 0.019), HELLGRUEN)
	_stange(k, Vector3(-0.44, 1.537, 0.022), Vector3(-0.012, 1.537, 0.022), 0.014, STAHL)
	_buegel(k, Vector3(-0.359, 1.519, 0.022), 83, STAHL)
	_buegel(k, Vector3(-0.25, 1.519, 0.022), 72, GELB)
	_buegel(k, Vector3(-0.135, 1.519, 0.022), 94, BLECH)

	for i: int in 3:
		k.push(Vector3(-0.231, 0.396 + 0.06 * i, 0.012), Vector3(0, -4 + 3 * i, 0))
		_kasten(k, Vector3.ZERO, Vector3(0.339, 0.065, 0.26), STOFF if i != 1 else WEINROT, 0.023, 0.0, 0.94)
		k.pop()
	_kasten(k, Vector3(-0.239, 1.777, 0.037), Vector3(0.337, 0.179, 0.24), Color("9b8767"), 0.012, 0.0)
	_kasten(k, Vector3(-0.239, 1.777, -0.087), Vector3(0.063, 0.17, 0.008), CREME, 0.002, 0.0)
	k.push(Vector3(0.231, 1, -0.18))
	_spindtuer(k, false)
	k.pop()

	# Linker Fluegel schwenkt um seine aeussere Kante.
	k.push(Vector3(-0.458, 1, -0.173), Vector3(0, 34, 0))
	k.push(Vector3(0.224, 0, 0))
	_spindtuer(k, true)
	k.pop()
	k.pop()
	for y: float in [0.19, 0.99, 1.799]:
		_stange(k, Vector3(-0.46, y - 0.057, -0.179), Vector3(-0.46, y + 0.057, -0.179), 0.017, STAHL)
		_stange(k, Vector3(0.46, y - 0.057, -0.179), Vector3(0.46, y + 0.057, -0.179), 0.017, STAHL)
	_rostfahne(k, Vector3(0.428, 1.794, -0.205), 0.154, 0.009)


# Arbeitsplatz.

static func _rechner(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.014, 0), Vector3(0.395, 0.028, 0.263), EISEN, 0.009)
	_kasten(k, Vector3(0, 0.029, 0.027), Vector3(0.355, 0.006, 0.14), GUMMI, 0.002)
	for j: int in 5:
		for i: int in 12:
			var x := -0.157 + 0.028 * i + (j % 2) * 0.003
			var z := 0.079 - j * 0.025
			_kasten(k, Vector3(x, 0.034, z), Vector3(0.024, 0.006, 0.02), BLECH if i != 11 else WEINROT, 0.0)
	_kasten(k, Vector3(0, 0.034, -0.048), Vector3(0.137, 0.006, 0.017), STAHL, 0.002)
	_kasten(k, Vector3(-0.017, 0.029, -0.092), Vector3(0.112, 0.004, 0.053), BLECH, 0.002)
	for x: float in [-0.144, 0.144]:
		_stange(k, Vector3(x - 0.036, 0.029, 0.114), Vector3(x + 0.036, 0.029, 0.114), 0.014, STAHL, 10)

	k.push(Vector3(0, 0.029, 0.114), Vector3(14, 0, 0))
	_kasten(k, Vector3(0, 0.127, 0), Vector3(0.396, 0.258, 0.022), GUMMI, 0.008)
	_rahmen(k, Vector3(0, 0.132, -0.012), 0.38, 0.23, 0.012, 0.015, 0.008, EISEN)
	k.mat(Color("214639"), 0.1, 0.28, 0.23)
	k.box(Vector3(0.353, 0.202, 0.006), 0.002, Vector3(0, 0.132, -0.014))
	_schrift(k, Vector3(-0.076, 0.212, -0.0185), "LINK LOST", 0.018, Color("92cf92"), 0.49)
	for i: int in 7:
		var w := 0.058 + 0.012 * ((i * 7) % 9)
		k.mat(Color("79ac7c"), 0.0, 0.61, 0.34)
		k.box(Vector3(w, 0.003, 0.0015), 0.0, Vector3(-0.154 + w * 0.5, 0.178 - i * 0.016, -0.0187))
	var graph := PackedVector3Array()
	for i: int in 14:
		graph.push_back(Vector3(0.021 + i * 0.01, 0.122 + 0.023 * sin(i * 1.3) + 0.009 * cos(i * 2.1), -0.02))
	k.mat(Color("9bdb98"), 0.0, 0.51, 0.52).tube(graph, 0.002, 4)
	k.mat(Color("b4d479"), 0.0, 0.4, 0.65)
	k.box(Vector3(0.012, 0.004, 0.003), 0.001, Vector3(0.166, 0.013, -0.012))
	k.pop()


static func _becher(k: MeshKit) -> void:
	k.mat(CREME, 0.19, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.034, 0),
		Vector2(0.038, 0.005), Vector2(0.042, 0.1),
		Vector2(0.043, 0.104), Vector2(0.038, 0.106),
		Vector2(0.035, 0.1), Vector2(0.031, 0.012),
		Vector2(0, 0.012)
	]), 16)
	k.mat(WEINROT, 0.12, 0.52)
	k.push(Vector3(0, 0.103, 0)).torus(0.041, 0.003, 16, 5).pop()
	k.mat(Color("4b3226"), 0.0, 0.3)
	k.push(Vector3(0, 0.066, 0)).cyl(0.033, 0.002, 16, 0.0).pop()
	k.mat(CREME, 0.14, 0.45)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.037, 0.084, 0),
		Vector3(0.066, 0.083, 0),
		Vector3(0.074, 0.057, 0),
		Vector3(0.062, 0.03, 0),
		Vector3(0.036, 0.027, 0)
	]), 3), 0.006, 7)
	_schrift(k, Vector3(0, 0.052, -0.042), "17", 0.022, WEINROT)


static func _notizheft(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.006, 0), Vector3(0.188, 0.012, 0.233), WEINROT, 0.004, 0.0)
	_kasten(k, Vector3(0.003, 0.016, 0), Vector3(0.176, 0.013, 0.222), PAPIER, 0.003, 0.0)
	for i: int in 9:
		_kasten(k, Vector3(0.007, 0.0235, -0.079 + i * 0.019), Vector3(0.138, 0.001, 0.0015), Color("89928a"), 0.0, 0.0)
	for i: int in 5:
		var w := 0.056 + 0.012 * ((i * 3) % 5)
		_kasten(k, Vector3(-0.052 + w * 0.5, 0.0246, 0.075 - i * 0.019), Vector3(w, 0.001, 0.003), TINTE, 0.0, 0.0)
	for i: int in 7:
		var z := -0.088 + 0.029 * i
		k.mat(STAHL, 0.7, 0.51).push(Vector3(-0.087, 0.013, z), Vector3(90, 0, 0))
		k.torus(0.013, 0.0018, 8, 4).pop()
	_stange(k, Vector3(0.068, 0.031, -0.087), Vector3(0.04, 0.031, 0.085), 0.005, GRUEN, 8)
	_stange(k, Vector3(0.04, 0.031, 0.085), Vector3(0.038, 0.031, 0.098), 0.0035, STAHL, 6)


static func _schreibtisch(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.702, 0), Vector3(1.3, 0.052, 0.65), CREME, 0.013, 0.15)
	_kasten(k, Vector3(0, 0.673, 0), Vector3(1.275, 0.024, 0.627), GRUEN, 0.006)
	_kasten(k, Vector3(0, 0.692, -0.325), Vector3(1.255, 0.021, 0.011), STAHL, 0.004)
	_kasten(k, Vector3(0, 0.742, 0.306), Vector3(1.265, 0.032, 0.024), HELLGRUEN)
	var fuesse := PackedVector3Array([
		Vector3(-0.555, 0.022, -0.236),
		Vector3(0.555, 0.022, -0.236),
		Vector3(0.015, 0.022, 0.262)
	])
	var gelenke := PackedVector3Array([
		Vector3(-0.285, 0.64, -0.117),
		Vector3(0.285, 0.64, -0.117),
		Vector3(0.015, 0.64, 0.083)
	])
	var mitte := Vector3(0, 0.356, 0.001)
	for i: int in 3:
		var a := fuesse[i]
		var b := gelenke[i]
		_kasten(k, a, Vector3(0.142, 0.026, 0.104), BLECH, 0.009)
		_kasten(k, a - Vector3(0, 0.015, 0), Vector3(0.129, 0.014, 0.094), GUMMI, 0.004)
		_strebe(k, a, b, 0.046, 0.038, GRUEN)
		_strebe(k, a.lerp(b, 0.395), mitte, 0.022, 0.019, STAHL)
		_kasten(k, b, Vector3(0.106, 0.059, 0.078), EISEN, 0.007)
		_scheibe(k, b + Vector3(0, 0, -0.043), 0.019, 0.017, GELB, 10)
		for s: float in [-1.0, 1.0]:
			k.mat(STAHL, 0.71, 0.46).bolt(a + Vector3(s * 0.048, 0.013, 0), Vector3.UP, 0.007)
	_stange(k, mitte - Vector3(0, 0.04, 0), mitte + Vector3(0, 0.04, 0), 0.043, EISEN)
	_strebe(k, Vector3(-0.43, 0.647, -0.119), Vector3(0.43, 0.647, -0.119), 0.035, 0.04, BLECH)
	k.push(Vector3(-0.077, 0.728, 0.033), Vector3(0, -7, 0))
	_rechner(k)
	k.pop()
	k.push(Vector3(0.354, 0.728, 0.145), Vector3(0, 17, 0))
	_becher(k)
	k.pop()
	k.push(Vector3(0.367, 0.728, -0.116), Vector3(0, -13, 0))
	_notizheft(k)
	k.pop()
	k.mat(GUMMI, 0.0, 0.83)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.266, 0.748, 0.12),
		Vector3(-0.398, 0.735, 0.159),
		Vector3(-0.49, 0.735, 0.26),
		Vector3(-0.606, 0.736, 0.237),
		Vector3(-0.649, 0.708, 0.203),
		Vector3(-0.623, 0.543, 0.179),
		Vector3(-0.523, 0.451, 0.151)
	]), 3), 0.005, 6)
	_kasten(k, Vector3(-0.521, 0.447, 0.151), Vector3(0.031, 0.022, 0.024), GUMMI, 0.003)


# Drehstuhl mit offener Kugelschale.

static func _kugelsessel(k: MeshKit) -> void:
	for i: int in 5:
		k.push(Vector3.ZERO, Vector3(0, i * 72 + 18, 0))
		_strebe(k, Vector3(0.027, 0.177, 0), Vector3(0.331, 0.093, 0), 0.048, 0.039, BLECH)
		_kasten(k, Vector3(0.329, 0.088, 0), Vector3(0.065, 0.053, 0.062), EISEN, 0.009)
		_stange(k, Vector3(0.332, 0.044, -0.037), Vector3(0.332, 0.044, 0.037), 0.009, STAHL, 8)
		for s: float in [-1.0, 1.0]:
			k.push_dir(Vector3(0.332, 0.044, s * 0.024), Vector3.BACK)
			k.mat(GUMMI, 0.0, 0.88).cyl(0.044, 0.023, 12, 0.006)
			k.pop()
			_scheibe(k, Vector3(0.332, 0.044, s * 0.037), 0.017, 0.004, STAHL, 8)
		k.pop()
	k.mat(EISEN, 0.66, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.103), Vector2(0.06, 0.103),
		Vector2(0.074, 0.133), Vector2(0.075, 0.173),
		Vector2(0.054, 0.196), Vector2(0.046, 0.262),
		Vector2(0, 0.262)
	]), 16)
	_stange(k, Vector3(0, 0.198, 0), Vector3(0, 0.371, 0), 0.032, STAHL, 14)
	_stange(k, Vector3(0, 0.322, 0), Vector3(0.213, 0.302, -0.065), 0.009, BLECH, 8)
	_kasten(k, Vector3(0.22, 0.302, -0.067), Vector3(0.09, 0.023, 0.041), GUMMI, 0.01, 0.0)

	k.push(Vector3(0, 0.697, 0.026), Vector3(-34, 0, 0), Vector3(1, 0.93, 0.95))
	k.mat(GRUEN, 0.24, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.425), Vector2(0.113, -0.412),
		Vector2(0.234, -0.367), Vector2(0.33, -0.296),
		Vector2(0.403, -0.201), Vector2(0.453, -0.095),
		Vector2(0.474, 0.005), Vector2(0.471, 0.063),
		Vector2(0.459, 0.078), Vector2(0.437, 0.076),
		Vector2(0.43, 0.043), Vector2(0.426, -0.032),
		Vector2(0.391, -0.148), Vector2(0.32, -0.25),
		Vector2(0.221, -0.327), Vector2(0.113, -0.367),
		Vector2(0, -0.378)
	]), 28, 42.0)
	k.mat(CREME, 0.14, 0.64).push(Vector3(0, 0.07, 0))
	k.torus(0.454, 0.016, 28, 7).pop()
	k.mat(WEINROT, 0.0, 0.94)
	k.lathe(PackedVector2Array([
		Vector2(0.11, -0.355), Vector2(0.222, -0.316),
		Vector2(0.325, -0.233), Vector2(0.389, -0.126),
		Vector2(0.419, -0.014), Vector2(0.417, 0.033),
		Vector2(0.402, 0.051), Vector2(0.374, 0.048),
		Vector2(0.353, 0.006), Vector2(0.338, -0.073),
		Vector2(0.292, -0.168), Vector2(0.214, -0.235),
		Vector2(0.106, -0.275), Vector2(0, -0.286),
		Vector2(0, -0.355), Vector2(0.11, -0.355)
	]), 24, 48.0)
	k.mat(ROTHELL, 0.0, 0.92).push(Vector3(0, 0.037, 0))
	k.torus(0.393, 0.006, 24, 5).pop()
	k.pop()

	k.mat(Color("904b48"), 0.0, 0.96)
	k.push(Vector3(0, 0.495, -0.077), Vector3(5, 0, 0))
	k.ellipsoid(Vector3(0.346, 0.093, 0.302), 20, 8)
	var naht := PackedVector3Array()
	for i: int in 25:
		var a := TAU * float(i) / 24.0
		naht.push_back(Vector3(0.343 * cos(a), 0, 0.299 * sin(a)))
	k.mat(Color("bc8270"), 0.0, 0.91).tube(naht, 0.005, 5, false)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_scheibe(k, Vector3(s * 0.12, 0.58, -0.094), 0.012, 0.009, WEINROT, 8)


# Verblichenes Reiseplakat.

static func _plakat(k: MeshKit) -> void:
	# Farbige Vorderseite eines einzigen geschlossenen Drucktraegers.
	const NX := 64
	const NY := 88
	const DX := 0.010
	const DY := 0.010
	const ZV := -0.009
	const ZH := 0.009

	var vorne := Vector3.FORWARD
	var hinten := Vector3.BACK
	var breite := NX * DX
	var hoehe := NY * DY

	# Rahmen mit vier auf Stoss liegenden Leisten.
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.335, 0, 0),
			Vector3(0.030, 0.950, 0.030), GRUEN, 0.004)
		_kasten(k, Vector3(0, s * 0.4575, 0),
			Vector3(0.640, 0.035, 0.030), GRUEN, 0.004)

	for iy: int in NY:
		var y0 := iy * DY - hoehe * 0.5
		var y1 := y0 + DY

		for ix: int in NX:
			var x0 := ix * DX - breite * 0.5
			var x1 := x0 + DX
			var x := (x0 + x1) * 0.5
			var y := (y0 + y1) * 0.5

			var farbe := _plakatfarbe(x, y, ix, iy)
			k.mat(farbe, 0.0, 0.91)
			k.quad(
				k.vert(Vector3(x0, y0, ZV), vorne),
				k.vert(Vector3(x1, y0, ZV), vorne),
				k.vert(Vector3(x1, y1, ZV), vorne),
				k.vert(Vector3(x0, y1, ZV), vorne)
			)

	# Die Randflaechen haben dieselbe Unterteilung wie das Druckbild.
	k.mat(BLECH, 0.31, 0.68)

	var rand := PackedVector3Array()

	for ix: int in NX:
		rand.push_back(Vector3(ix * DX - breite * 0.5, -hoehe * 0.5, ZV))
	for iy: int in NY:
		rand.push_back(Vector3(breite * 0.5, iy * DY - hoehe * 0.5, ZV))
	for ix: int in NX:
		rand.push_back(Vector3(breite * 0.5 - ix * DX, hoehe * 0.5, ZV))
	for iy: int in NY:
		rand.push_back(Vector3(-breite * 0.5, hoehe * 0.5 - iy * DY, ZV))

	var rueckmitte := k.vert(Vector3(0, 0, ZH), hinten)

	for i: int in rand.size():
		var a := rand[i]
		var b := rand[(i + 1) % rand.size()]
		var c := Vector3(b.x, b.y, ZH)
		var d := Vector3(a.x, a.y, ZH)
		var n := (b - a).cross(Vector3.BACK).normalized()

		k.quad(
			k.vert(a, n), k.vert(b, n),
			k.vert(c, n), k.vert(d, n)
		)
		k.tri(rueckmitte, k.vert(c, hinten), k.vert(d, hinten))


static func _plakatfarbe(
	x: float, y: float, ix: int, iy: int
) -> Color:
	var c := Color("cfc2a1")

	if absf(x) < 0.29 and y > -0.29 and y < 0.39:
		c = Color("405c60")

		var p := Vector2(x - 0.013, y - 0.088)
		if p.length() < 0.205:
			c = Color("bd875e")
			var q := p.rotated(deg_to_rad(17.0))
			var v := q.y + 0.004 * sin(q.x * 68.0)
			for i: int in 7:
				var unten := -0.145 + i * 0.046
				var h := 0.008 + 0.004 * (i % 3)
				if v >= unten and v < unten + h:
					c = Color("d4ae7b") if i % 2 == 0 else Color("99604d")

		var bahn := Vector2(x - 0.006, y - 0.086).rotated(-0.35)
		var ellipse := Vector2(bahn.x / 0.278, bahn.y / 0.067)
		if absf(ellipse.length() - 1.0) < 0.052:
			if p.length() >= 0.205 or bahn.y < 0.0:
				c = Color("dfd0a6")

		if Vector2(x + 0.214, y - 0.281).length() < 0.034:
			c = Color("d6cfad")

		if y > 0.29 and y < 0.36:
			if (ix * 17 + iy * 7) % 29 == 0:
				c = ELFENBEIN

		if x > 0.12 and y > 0.22 and x + y > 0.51:
			if (ix + iy) % 3 == 0:
				c = Color("c2ab7b")

		if y >= -0.29 and y < -0.18:
			c = Color("784b44")

	if _plakatschrift("FERNWEH", ix, iy, 11, 17):
		c = Color("e2d4b0")
	if _plakatschrift("ORBIT 07", ix, iy, 8, 6):
		c = Color("795145")

	if iy == 3 and ix >= 9 and ix < 55:
		c = WEINROT

	return c


static func _plakatschrift(
	wort: String, ix: int, iy: int,
	links: int, unten: int
) -> bool:
	var x := ix - links
	var y := iy - unten
	if x < 0 or y < 0 or y >= 7:
		return false

	var zeichen := floori(float(x) / 6.0)
	var spalte := x % 6

	if zeichen >= wort.length() or spalte >= 5:
		return false

	# Von der Vorderseite bei -Z lesbar.
	zeichen = wort.length() - 1 - zeichen
	spalte = 4 - spalte

	var hex: String = MeshKit.FONT.get(wort[zeichen], "")
	if hex.is_empty():
		return false

	var bits := hex.substr(spalte * 2, 2).hex_to_int()
	return (bits & (1 << (6 - y))) != 0


static func _wandlamellen(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0, 0.054), Vector3(1.897, 1.097, 0.032), EISEN, 0.007)
	for x: float in [-0.921, 0.921]:
		_kasten(k, Vector3(x, 0, 0.025), Vector3(0.058, 1.1, 0.06), GRUEN, 0.006)
	for y: float in [-0.53, 0.53]:
		_kasten(k, Vector3(0, y, 0.013), Vector3(1.9, 0.04, 0.076), BLECH, 0.005)
	var rand := PackedVector2Array([
		Vector2(-0.896, -0.507), Vector2(0.896, -0.507),
		Vector2(0.896, 0.507), Vector2(-0.896, 0.507)
	])
	for i: int in 12:
		var y := -0.814 + 0.148 * i
		var delta := 0.0
		var z := 0.008
		var winkel := -0.223
		if i == 4:
			delta = 0.027
			z = -0.016
			winkel = -0.208
		elif i == 8:
			delta = -0.024
			z = -0.022
			winkel = -0.243
		var poly := PackedVector2Array([
			Vector2(-1.1, y - 1.1 * winkel - 0.064 + delta),
			Vector2(1.1, y + 1.1 * winkel - 0.064 + delta),
			Vector2(1.1, y + 1.1 * winkel + 0.064 + delta),
			Vector2(-1.1, y - 1.1 * winkel + 0.064 + delta)
		])
		var teile: Array[PackedVector2Array] = Geometry2D.intersect_polygons(rand, poly)
		for teil: PackedVector2Array in teile:
			if teil.size() >= 3:
				var farbe := CREME if i % 3 != 0 else Color("c0bfaa")
				if i == 4 or i == 8:
					farbe = HELLGRUEN
				k.mat(farbe, 0.27, 0.74)
				k.push(Vector3(0, 0, z)).extrude(teil, 0.049, 0.004).pop()
		for x: float in [-0.845, 0.845]:
			var yy := y + x * winkel + delta
			if absf(yy) < 0.47:
				_scheibe(k, Vector3(x, yy, z - 0.027), 0.009, 0.007, BLECH, 8)
	for x: float in [-0.921, 0.921]:
		for y: float in [-0.46, 0.0, 0.46]:
			k.mat(STAHL, 0.72, 0.44).bolt(Vector3(x, y, -0.006), Vector3.FORWARD, 0.011)

	# Eingeklemmter Zettel mit einer umgeknickten Ecke.
	k.push(Vector3(-0.492, 0.033, -0.052), Vector3(0, 0, -6))
	k.mat(PAPIER, 0.0, 0.97)
	k.extrude(PackedVector2Array([
		Vector2(-0.095, 0.121), Vector2(0.095, 0.121),
		Vector2(0.095, -0.087), Vector2(0.061, -0.121),
		Vector2(-0.095, -0.121)
	]), 0.002, 0.0)
	k.mat(Color("b9ad90"), 0.0, 0.94).push(Vector3(0, 0, -0.002))
	k.extrude(PackedVector2Array([
		Vector2(0.061, -0.121), Vector2(0.061, -0.087),
		Vector2(0.095, -0.087)
	]), 0.001, 0.0).pop()
	_schrift(k, Vector3(0, 0.063, -0.002), "06.30", 0.026, WEINROT)
	for i: int in 5:
		var w := 0.081 + (i % 3) * 0.022
		_kasten(k, Vector3(-0.067 + 0.5 * w, 0.025 - i * 0.021, -0.002), Vector3(w, 0.003, 0.001), TINTE, 0.0, 0.0)
	k.pop()
	_kasten(k, Vector3(-0.48, 0.151, -0.041), Vector3(0.147, 0.056, 0.047), EISEN, 0.006)
	_kasten(k, Vector3(-0.48, 0.137, -0.066), Vector3(0.098, 0.056, 0.012), GELB, 0.004)
	_stange(k, Vector3(-0.545, 0.162, -0.069), Vector3(-0.415, 0.162, -0.069), 0.008, STAHL, 8)


# Papierkorb mit konischen Blechwaenden und zerknuelltem Papier.

static func _papierknauel(k: MeshKit, p: Vector3, r: float, variante: int) -> void:
	k.push(p, Vector3(19 * variante, 31 * variante, 13 * variante))
	var punkte := PackedVector3Array()
	var indizes := PackedInt32Array()
	var farben := PackedColorArray()
	var n := 9
	var ringe := 5
	for j: int in ringe + 1:
		var f := PI * float(j) / ringe
		for i: int in n:
			var a := TAU * float(i) / n + 0.23 * (j % 2)
			var d := 0.81 + 0.22 * sin(i * 9.36 + j * 5.13 + variante)
			if j == 0 or j == ringe:
				d = 0.83
			punkte.push_back(Vector3(cos(a) * sin(f), cos(f) * 0.91, sin(a) * sin(f)) * r * d)
			farben.push_back(PAPIER if (i + j + variante) % 4 != 0 else Color("bbb39c"))
	for j: int in ringe:
		for i: int in n:
			var a := j * n + i
			var b := j * n + (i + 1) % n
			if j > 0:
				indizes.append_array([a, b, a + n])
			if j < ringe - 1:
				indizes.append_array([b, b + n, a + n])
	k.mat(PAPIER, 0.0, 0.98).raw(punkte, indizes, 17.0, farben)
	k.pop()


static func _eimer(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.014, 0), Vector3(0.283, 0.028, 0.226), GUMMI, 0.009)
	_kasten(k, Vector3(0, 0.034, 0), Vector3(0.29, 0.027, 0.236), DUNKELGRUEN, 0.005)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.226, s * 0.128), Vector3(s * 4.1, 0, 0))
		k.mat(GRUEN, 0.33, 0.74)
		k.extrude(PackedVector2Array([
			Vector2(-0.141, -0.193), Vector2(0.141, -0.193),
			Vector2(0.174, 0.193), Vector2(-0.174, 0.193)
		]), 0.012, 0.003)
		for x: float in [-0.088, 0.0, 0.088]:
			_kasten(k, Vector3(x, 0, s * 0.007), Vector3(0.019, 0.298, 0.007), HELLGRUEN, 0.003)
		k.pop()
		k.push(Vector3(s * 0.156, 0.226, 0), Vector3(0, 90, -s * 4.8))
		k.mat(GRUEN, 0.34, 0.72)
		k.extrude(PackedVector2Array([
			Vector2(-0.113, -0.193), Vector2(0.113, -0.193),
			Vector2(0.144, 0.193), Vector2(-0.144, 0.193)
		]), 0.012, 0.003)
		k.pop()
	k.push(Vector3(0, 0.422, 0), Vector3(90, 0, 0))
	_rahmen(k, Vector3.ZERO, 0.36, 0.3, 0.02, 0.025, 0.029, BLECH, 4)
	k.pop()
	_kasten(k, Vector3(0, 0.223, -0.143), Vector3(0.15, 0.075, 0.008), CREME, 0.004, 0.0)
	_schrift(k, Vector3(0, 0.222, -0.149), "PAP", 0.034, GRUEN)
	_papierknauel(k, Vector3(-0.063, 0.291, 0.035), 0.103, 1)
	_papierknauel(k, Vector3(0.065, 0.308, -0.024), 0.099, 2)
	_papierknauel(k, Vector3(-0.077, 0.384, -0.05), 0.078, 3)
	_papierknauel(k, Vector3(0.028, 0.388, 0.05), 0.084, 4)
	_papierknauel(k, Vector3(0.088, 0.387, -0.069), 0.063, 5)
	k.push(Vector3(-0.011, 0.378, -0.014), Vector3(13, 16, -24))
	_kasten(k, Vector3.ZERO, Vector3(0.09, 0.151, 0.003), ELFENBEIN, 0.001, 0.0)
	for i: int in 4:
		_kasten(k, Vector3(0, 0.052 - i * 0.013, -0.002), Vector3(0.065, 0.002, 0.001), TINTE, 0.0, 0.0)
	k.pop()


# Gelenkleuchte.

static func _lampengelenk(k: MeshKit, p: Vector3, r: float) -> void:
	k.push_dir(p, Vector3.RIGHT)
	k.mat(EISEN, 0.63, 0.48).cyl(r, 0.105, 14, 0.004)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push_dir(p + Vector3(s * 0.056, 0, 0), Vector3.RIGHT)
		k.mat(GELB, 0.42, 0.56).cyl(r * 0.72, 0.014, 12, 0.002)
		k.pop()
		k.mat(STAHL, 0.8, 0.42).bolt(p + Vector3(s * 0.063, 0, 0), Vector3(s, 0, 0), r * 0.29)


static func _gelenklampe(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 0.128, 0.18), Vector3(0.145, 0.231, 0.045), GRUEN, 0.014)
	_kasten(k, Vector3(0, 0.128, 0.153), Vector3(0.118, 0.192, 0.021), BLECH, 0.007)
	for x: float in [-0.047, 0.047]:
		for y: float in [0.047, 0.209]:
			k.mat(STAHL, 0.74, 0.44).bolt(Vector3(x, y, 0.141), Vector3.FORWARD, 0.007)
	_kasten(k, Vector3(0, 0.07, 0.127), Vector3(0.042, 0.052, 0.028), GUMMI, 0.005)
	_kasten(k, Vector3(0, 0.077, 0.11), Vector3(0.028, 0.031, 0.012), WEINROT, 0.003)
	var a := Vector3(0, 0.179, 0.117)
	var b := Vector3(0, 0.629, 0.021)
	var c := Vector3(0, 0.465, -0.178)
	_strebe(k, Vector3(0, 0.18, 0.17), a, 0.071, 0.065, EISEN)
	for s: float in [-1.0, 1.0]:
		var d := Vector3(s * 0.038, 0, 0)
		_strebe(k, a + d, b + d, 0.022, 0.034, HELLGRUEN)
		_strebe(k, b + d, c + d, 0.023, 0.034, GRUEN)
	_stange(k, a.lerp(b, 0.14) - Vector3(0, 0, 0.031), a.lerp(b, 0.83) - Vector3(0, 0, 0.031), 0.007, STAHL, 8)
	_lampengelenk(k, a, 0.038)
	_lampengelenk(k, b, 0.034)
	_lampengelenk(k, c, 0.03)

	var feder := PackedVector3Array()
	var start := a.lerp(b, 0.19) + Vector3(0, 0, -0.032)
	var ende := a.lerp(b, 0.61) + Vector3(0, 0, -0.032)
	for i: int in 73:
		var t := float(i) / 72.0
		var phi := t * TAU * 12.0
		feder.push_back(start.lerp(ende, t) + Vector3(0.012 * cos(phi), 0, 0.012 * sin(phi)))
	k.mat(STAHL, 0.76, 0.43).tube(feder, 0.0025, 4)

	k.mat(GUMMI, 0.0, 0.84)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.035, 0.1, 0.139),
		Vector3(-0.072, 0.156, 0.091),
		Vector3(-0.066, 0.381, 0.048),
		Vector3(-0.061, 0.623, 0.051),
		Vector3(-0.049, 0.669, 0.009),
		Vector3(-0.052, 0.58, -0.101),
		Vector3(-0.045, 0.466, -0.182)
	]), 3), 0.005, 6)

	k.push(c + Vector3(0, -0.015, -0.009), Vector3(19, 0, 0))
	k.mat(GRUEN, 0.46, 0.57)
	k.lathe(PackedVector2Array([
		Vector2(0.149, -0.161), Vector2(0.15, -0.151),
		Vector2(0.143, -0.139), Vector2(0.109, -0.105),
		Vector2(0.069, -0.042), Vector2(0.053, -0.025),
		Vector2(0.05, 0.017), Vector2(0.042, 0.029),
		Vector2(0, 0.029), Vector2(0, 0.012),
		Vector2(0.039, 0.012), Vector2(0.041, -0.035),
		Vector2(0.06, -0.052), Vector2(0.102, -0.116),
		Vector2(0.137, -0.15), Vector2(0.139, -0.161),
		Vector2(0.149, -0.161)
	]), 20)
	k.mat(CREME, 0.29, 0.5)
	k.push(Vector3(0, -0.157, 0)).torus(0.144, 0.006, 20, 6).pop()
	k.mat(Color("f6c982"), 0.0, 0.32, 0.86)
	k.push(Vector3(0, -0.142, 0)).ellipsoid(Vector3(0.129, 0.026, 0.129), 20, 6).pop()
	k.mat(Color("ffe3a2"), 0.0, 0.26, 1.0)
	k.push(Vector3(0, -0.16, 0)).ellipsoid(Vector3(0.075, 0.015, 0.075), 16, 5).pop()
	k.pop()


# Nachttisch und Wecker.

static func _wecker(k: MeshKit) -> void:
	for x: float in [-0.057, 0.057]:
		_kasten(k, Vector3(x, 0.008, 0), Vector3(0.025, 0.016, 0.053), GUMMI, 0.004)
	_kasten(k, Vector3(0, 0.056, 0), Vector3(0.19, 0.097, 0.084), WEINROT, 0.015)
	_rahmen(k, Vector3(0, 0.056, -0.042), 0.177, 0.081, 0.009, 0.015, 0.012, STAHL, 3)
	_kasten(k, Vector3(0, 0.056, -0.046), Vector3(0.157, 0.062, 0.007), GUMMI, 0.003, 0.12, 0.28)
	_schrift(k, Vector3(0, 0.058, -0.051), "03.17", 0.032, Color("c6d786"), 0.47)
	k.mat(Color("d3df96"), 0.0, 0.5, 0.49)
	k.box(Vector3(0.004, 0.004, 0.002), 0.0, Vector3(0, 0.065, -0.051))
	_kasten(k, Vector3(0, 0.108, 0), Vector3(0.083, 0.014, 0.036), CREME, 0.005)
	for x: float in [-0.068, 0.068]:
		k.mat(EISEN, 0.3, 0.6).push(Vector3(x, 0.107, 0))
		k.cyl(0.01, 0.014, 10, 0.002).pop()
	for i: int in 5:
		_kasten(k, Vector3(0.095, 0.037 + i * 0.009, 0.004), Vector3(0.003, 0.004, 0.042), EISEN, 0.001)


static func _nachttisch(k: MeshKit) -> void:
	for x: float in [-0.184, 0.184]:
		for z: float in [-0.155, 0.155]:
			_kasten(k, Vector3(x, 0.016, z), Vector3(0.051, 0.032, 0.052), GUMMI, 0.006)
	for x: float in [-0.212, 0.212]:
		_kasten(k, Vector3(x, 0.195, 0), Vector3(0.026, 0.343, 0.389), GRUEN, 0.006)
	_kasten(k, Vector3(0, 0.195, 0.184), Vector3(0.416, 0.337, 0.021), DUNKELGRUEN)
	_kasten(k, Vector3(0, 0.043, 0), Vector3(0.426, 0.032, 0.389), BLECH)
	_kasten(k, Vector3(0, 0.26, 0), Vector3(0.421, 0.021, 0.378), HELLGRUEN)
	_kasten(k, Vector3(0, 0.373, 0), Vector3(0.45, 0.033, 0.4), CREME, 0.008)
	_kasten(k, Vector3(0, 0.313, -0.182), Vector3(0.395, 0.082, 0.027), HELLGRUEN, 0.005)
	_griff(k, Vector3(0, 0.315, -0.194), 0.103, 0.022, 0.006, STAHL)
	_kasten(k, Vector3(0, 0.059, -0.184), Vector3(0.411, 0.019, 0.023), STAHL, 0.003)
	for i: int in 3:
		var farbe := WEINROT if i == 0 else (GRUEN if i == 1 else Color("917954"))
		k.push(Vector3(-0.063 + i * 0.007, 0.079 + i * 0.035, -0.018), Vector3(0, -5 + i * 6, 0))
		_kasten(k, Vector3.ZERO, Vector3(0.232, 0.031, 0.253), farbe, 0.003, 0.0)
		_kasten(k, Vector3(0.004, 0, -0.003), Vector3(0.222, 0.021, 0.25), PAPIER, 0.001, 0.0)
		_kasten(k, Vector3(0, 0, -0.129), Vector3(0.231, 0.032, 0.009), farbe, 0.003, 0.0)
		if i == 2:
			_schrift(k, Vector3(0, 0, -0.135), "BAHNEN", 0.015, CREME)
		k.pop()
	k.push(Vector3(-0.046, 0.389, -0.049), Vector3(0, -8, 0))
	_wecker(k)
	k.pop()
	_kasten(k, Vector3(0.137, 0.393, 0.071), Vector3(0.1, 0.007, 0.133), PAPIER, 0.002, 0.0)
	for i: int in 4:
		_kasten(k, Vector3(0.135, 0.3975, 0.044 + 0.017 * i), Vector3(0.067, 0.001, 0.002), TINTE, 0.0, 0.0)
	k.mat(GUMMI, 0.0, 0.9)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.064, 0.422, -0.005),
		Vector3(-0.101, 0.398, 0.076),
		Vector3(-0.142, 0.397, 0.174),
		Vector3(-0.152, 0.383, 0.199),
		Vector3(-0.149, 0.279, 0.198)
	]), 3), 0.004, 6)


# Schiebetuer mit durchgehendem Fensterdurchbruch.

static func _kabinentuer(k: MeshKit) -> void:
	var aussen := MeshKit.round_rect(0.913, 1.858, 0.039, 5)
	var innen := MeshKit.round_rect(0.415, 0.343, 0.061, 5)
	for i: int in innen.size():
		innen[i] += Vector2(0, 0.478)
	k.mat(CREME, 0.34, 0.68).frame(aussen, innen, 0.045)
	_rahmen(k, Vector3(0, 0, 0.004), 0.95, 1.9, 0.026, 0.043, 0.061, GRUEN, 5)
	_rahmen(k, Vector3(0, 0, -0.023), 0.892, 1.832, 0.012, 0.035, 0.014, HELLGRUEN, 4)

	for s: float in [-1.0, 1.0]:
		_rahmen(k, Vector3(0, 0.478, s * 0.024), 0.485, 0.413, 0.037, 0.087, 0.022, BLECH, 5)
		_rahmen(k, Vector3(0, 0.478, s * 0.03), 0.424, 0.351, 0.018, 0.063, 0.016, GUMMI, 5)
	k.mat(GLAS, 0.36, 0.16)
	k.push(Vector3(0, 0.478, 0)).extrude(MeshKit.round_rect(0.402, 0.329, 0.052, 5), 0.012, 0.003).pop()
	k.mat(Color("557173"), 0.14, 0.29)
	k.push(Vector3(0, 0.478, -0.007))
	k.extrude(PackedVector2Array([
		Vector2(-0.172, 0.102), Vector2(-0.116, 0.139),
		Vector2(0.104, -0.12), Vector2(0.07, -0.134)
	]), 0.001, 0.0)
	k.pop()
	for x: float in [-0.209, 0.209]:
		for y: float in [0.335, 0.621]:
			k.mat(STAHL, 0.73, 0.45).bolt(Vector3(x, y, -0.035), Vector3.FORWARD, 0.008)
	_kasten(k, Vector3(0, -0.003, -0.026), Vector3(0.85, 0.057, 0.011), GRUEN, 0.002)
	_kasten(k, Vector3(0, -0.049, -0.026), Vector3(0.85, 0.011, 0.01), WEINROT, 0.002)

	# Leerer, oben offener Einschub fuer das Namensschild.
	_kasten(k, Vector3(0, 0.179, -0.025), Vector3(0.342, 0.098, 0.008), Color("a29e8d"), 0.004)
	_kasten(k, Vector3(0, 0.14, -0.035), Vector3(0.355, 0.019, 0.019), STAHL, 0.003)
	for x: float in [-0.168, 0.168]:
		_kasten(k, Vector3(x, 0.181, -0.034), Vector3(0.019, 0.099, 0.018), STAHL, 0.003)
		_scheibe(k, Vector3(x, 0.148, -0.045), 0.005, 0.004, EISEN, 8)

	# Griffmulde und Schieberiegel.
	_rahmen(k, Vector3(-0.34, -0.139, -0.029), 0.137, 0.329, 0.021, 0.034, 0.027, STAHL, 4)
	_kasten(k, Vector3(-0.34, -0.139, -0.027), Vector3(0.101, 0.293, 0.01), GUMMI, 0.004)
	_kasten(k, Vector3(-0.366, -0.139, -0.038), Vector3(0.025, 0.252, 0.018), BLECH, 0.006)
	_kasten(k, Vector3(-0.335, -0.236, -0.04), Vector3(0.042, 0.035, 0.015), GELB, 0.004)
	_scheibe(k, Vector3(-0.34, 0.076, -0.029), 0.034, 0.013, EISEN)
	_scheibe(k, Vector3(-0.34, 0.076, -0.038), 0.021, 0.012, STAHL, 12)
	_kasten(k, Vector3(-0.34, 0.076, -0.045), Vector3(0.006, 0.027, 0.004), GUMMI, 0.0)

	_rahmen(k, Vector3(0.03, -0.614, -0.026), 0.611, 0.367, 0.02, 0.024, 0.016, HELLGRUEN, 3)
	_kasten(k, Vector3(0.03, -0.614, -0.028), Vector3(0.563, 0.316, 0.011), EISEN, 0.003)
	for i: int in 8:
		var y := -0.751 + i * 0.039
		k.push(Vector3(0.03, y, -0.037), Vector3(-23 if i != 5 else -11, 0, 0))
		_kasten(k, Vector3.ZERO, Vector3(0.554, 0.029, 0.017), CREME, 0.004)
		k.pop()
	for x: float in [-0.405, 0.405]:
		for y: float in [-0.861, 0.853]:
			k.mat(STAHL, 0.7, 0.48).bolt(Vector3(x, y, -0.024), Vector3.FORWARD, 0.01)
	_rostfahne(k, Vector3(0.404, 0.843, -0.027), 0.137, 0.009)
	_rostfahne(k, Vector3(-0.207, 0.325, -0.027), 0.074, 0.006)
	_kasten(k, Vector3(0, -0.865, -0.028), Vector3(0.792, 0.069, 0.016), BLECH, 0.005)
	_schrift(k, Vector3(0.294, -0.865, -0.038), "C-03", 0.031, CREME)


# Fenster und geraffter Stoff.

static func _vorhangpunkt(s: float, u: float, v: float) -> Vector3:
	var mitte := exp(-pow((v - 0.56) / 0.223, 2.0))
	var aussen := 0.71 - 0.012 * sin(v * PI)
	var innen := 0.255 + 0.234 * mitte + 0.048 * v
	if s < 0.0:
		innen += 0.042 * (1.0 - v)
	var x := s * lerpf(innen, aussen, u)
	var y := -0.485 + 0.969 * v
	y += (1.0 - v) * (0.017 * cos(u * 15.0 + s) + 0.022 * u)
	y -= 0.023 * sin(u * PI) * (1.0 - mitte)
	var phase := u * TAU * 5.0 + 0.42 * sin(5.0 * v + s) + 0.24 * sin(11.0 * v + u)
	var z := -0.041 - (0.031 - 0.014 * mitte) * cos(phase)
	z -= 0.012 * sin(PI * v) + 0.009 * sin(phase * 2.0)
	return Vector3(x, y, z)


static func _vorhang(k: MeshKit, s: float) -> void:
	var nx := 30
	var ny := 12
	var vorne := PackedInt32Array()
	var hinten := PackedInt32Array()
	for i: int in nx + 1:
		for j: int in ny + 1:
			var u := float(i) / nx
			var v := float(j) / ny
			var p := _vorhangpunkt(s, u, v)
			var dx := _vorhangpunkt(s, u + 0.001, v) - _vorhangpunkt(s, u - 0.001, v)
			var dy := _vorhangpunkt(s, u, v + 0.001) - _vorhangpunkt(s, u, v - 0.001)
			var n := dy.cross(dx).normalized() * s
			var farbe := Color("8d4a47") if s < 0.0 else Color("87433f")
			if i <= 1 or i >= nx - 1 or j == 0:
				farbe = Color("ac6c5e")
			elif j == 1 or j == ny - 1:
				farbe = Color("98554c")
			k.mat(farbe, 0.0, 0.96)
			vorne.push_back(k.vert(p, n))
			k.mat(Color("75413e"), 0.0, 0.97)
			hinten.push_back(k.vert(p + Vector3(0, 0, 0.003), -n))
	for i: int in nx:
		for j: int in ny:
			var a := i * (ny + 1) + j
			var b := a + ny + 1
			k.quad(vorne[a], vorne[b], vorne[b + 1], vorne[a + 1])
			k.quad(hinten[a], hinten[a + 1], hinten[b + 1], hinten[b])
	for i: int in nx:
		for j: int in [0, ny]:
			var a := i * (ny + 1) + j
			var b := a + ny + 1
			k.quad(vorne[a], hinten[a], hinten[b], vorne[b])
	for i: int in [0, nx]:
		for j: int in ny:
			var a := i * (ny + 1) + j
			k.quad(vorne[a], vorne[a + 1], hinten[a + 1], hinten[a])

	var saum := PackedVector3Array()
	for j: int in ny + 1:
		saum.push_back(_vorhangpunkt(s, 0.0, float(j) / ny) + Vector3(0, 0, -0.002))
	k.mat(Color("c48c72"), 0.0, 0.95).tube(saum, 0.0035, 5)
	for i: int in 6:
		var p := _vorhangpunkt(s, float(i) / 5.0, 1.0)
		k.push(Vector3(p.x, 0.496, -0.044), Vector3(0, 0, 90))
		k.mat(STAHL, 0.63, 0.51).torus(0.021, 0.003, 8, 4).pop()
		_kasten(k, Vector3(p.x, 0.474, -0.048), Vector3(0.018, 0.042, 0.013), WEINROT, 0.003, 0.0)
	var band := PackedVector3Array()
	for i: int in 13:
		var u := float(i) / 12.0
		var p := _vorhangpunkt(s, u, 0.56)
		p.z = -0.086 - 0.007 * sin(PI * u)
		p.y += 0.013 * sin(PI * u)
		band.push_back(p)
	k.mat(Color("bf9d6a"), 0.0, 0.91).tube(band, 0.013, 6)
	var haken := Vector3(s * 0.704, 0.064, -0.082)
	k.mat(GELB, 0.52, 0.53)
	k.tube(PackedVector3Array([
		haken + Vector3(0, 0, 0.074),
		haken,
		haken + Vector3(-s * 0.018, -0.019, -0.008),
		haken + Vector3(-s * 0.031, -0.007, -0.008),
		haken + Vector3(-s * 0.028, 0.014, -0.004)
	]), 0.006, 7)


static func _vorhangfenster(k: MeshKit) -> void:
	_rahmen(k, Vector3(0, 0, 0.043), 1.5, 1.1, 0.05, 0.063, 0.068, GRUEN, 5)
	_rahmen(k, Vector3(0, 0, 0.01), 1.429, 1.029, 0.024, 0.05, 0.031, STAHL, 4)
	_rahmen(k, Vector3(0, 0, 0.018), 1.393, 0.992, 0.018, 0.042, 0.034, GUMMI, 4)
	_kasten(k, Vector3(0, -0.524, 0.001), Vector3(1.48, 0.043, 0.111), CREME, 0.008)
	_stange(k, Vector3(-0.731, 0.503, -0.044), Vector3(0.731, 0.503, -0.044), 0.012, STAHL, 12)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.714, 0.506, -0.012), Vector3(0.037, 0.045, 0.084), BLECH, 0.006)
		_stange(k, Vector3(s * 0.721, 0.503, -0.044), Vector3(s * 0.745, 0.503, -0.044), 0.021, GELB, 10)
		_vorhang(k, s)
		for y: float in [-0.456, 0.44]:
			k.mat(STAHL, 0.73, 0.48).bolt(Vector3(s * 0.724, y, 0.006), Vector3.FORWARD, 0.009)
	_rostfahne(k, Vector3(0.724, 0.43, 0.004), 0.096, 0.006)

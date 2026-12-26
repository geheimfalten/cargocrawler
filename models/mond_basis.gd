extends RefCounted

const CREME := Color("d8d2c2")
const GRAU := Color("a3a39a")
const STAHL := Color("5d7480")
const ROST := Color("7a5038")
const ORANGE := Color("ea7a26")
const GUMMI := Color("30383a")
const DUNKEL := Color("435259")
const STAUB := Color("96856d")
const SAND := Color("b8a47c")
const OCKER := Color("c29b50")
const HELL := Color("e6e2d3")
const METALL := Color("89969a")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const BLAU := Color("2f7fb5")
const GLAS := Color("b2cbb0")


static func ids() -> PackedStringArray:
	return [
		"mb_schleuse",
		"mb_gang",
		"mb_knoten",
		"mb_wohnkuppel",
		"mb_gewaechshaus",
		"mb_werkhalle",
		"mb_labor",
		"mb_kappe"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"mb_schleuse":
			_schleuse(k)
		"mb_gang":
			_gang(k)
		"mb_knoten":
			_knoten(k)
		"mb_wohnkuppel":
			_wohnkuppel(k)
		"mb_gewaechshaus":
			_gewaechshaus(k)
		"mb_werkhalle":
			_werkhalle(k)
		"mb_labor":
			_labor(k)
		"mb_kappe":
			_kappe(k)
	return k.recenter()


# Alle Bauhoehen beziehen sich auf die Unterkante des Sockels.
# Bei den Anschlussbauteilen zeigt die lokale Z-Achse nach aussen.

static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, b := 0.012) -> void:
	k.mat(c, 0.28, 0.65).box(size, b, p)


static func _stab(k: MeshKit, c: Color, a: Vector3, b: Vector3, r := 0.035, n := 8) -> void:
	k.mat(c, 0.48, 0.55).push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, 0.0).pop()


static func _schlauch(k: MeshKit, c: Color, p: PackedVector3Array, r := 0.04) -> void:
	k.mat(c, 0.12, 0.72).tube(MeshKit.smooth_points(p, 3), r, 8, true)


static func _rechteck(w: float, h: float, y := 0.0) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(w * 0.5, y + h * 0.5),
		Vector2(-w * 0.5, y + h * 0.5),
		Vector2(-w * 0.5, y - h * 0.5),
		Vector2(w * 0.5, y - h * 0.5)
	])


static func _ring(k: MeshKit, c: Color, p: Vector3, ro: float, ri: float, d: float, n := 24) -> void:
	k.mat(c, 0.48, 0.54).push(p)
	k.frame(MeshKit.ngon(ro, n), MeshKit.ngon(ri, n), d).pop()


static func _schraube(k: MeshKit, p: Vector3, normal: Vector3, r := 0.032) -> void:
	k.mat(METALL, 0.75, 0.42).push_dir(p, normal)
	k.cyl(r, 0.06, 6, 0.0).pop()


static func _sockel(k: MeshKit, w: float, d: float) -> void:
	_box(k, STAUB, Vector3(0, 0.20, 0), Vector3(w, 0.40, d), 0.055)
	_box(k, DUNKEL, Vector3(0, 0.435, 0), Vector3(w - 0.045, 0.12, d - 0.045), 0.018)
	_box(k, GRAU, Vector3(0, 0.49, 0), Vector3(w - 0.10, 0.12, d - 0.10), 0.012)
	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(s * (w * 0.5 - 0.095), 0.32, 0),
			Vector3(0.15, 0.21, d - 0.15), 0.022)
		for z: float in [-0.32, 0.32]:
			_box(k, ROST, Vector3(s * (w * 0.5 - 0.074), 0.22, z * d),
				Vector3(0.14, 0.30, 0.23), 0.018)


static func _flansch(k: MeshKit, grenze: float, laenge := 0.29) -> void:
	# Die lichte Kontur bleibt auch in der gesamten Laenge des Stutzens frei.
	k.mat(STAHL, 0.58, 0.49).push(Vector3(0, 1.45, grenze - laenge * 0.5 - 0.045))
	k.frame(_rechteck(1.79, 1.99), _rechteck(1.52, 1.72), laenge).pop()
	k.mat(GUMMI, 0.05, 0.85).push(Vector3(0, 1.45, grenze - 0.097))
	k.frame(_rechteck(1.82, 2.02), _rechteck(1.53, 1.73), 0.096).pop()
	k.mat(ORANGE, 0.32, 0.57).push(Vector3(0, 1.45, grenze - 0.045))
	k.frame(_rechteck(1.80, 2.00), _rechteck(1.50, 1.70), 0.09).pop()
	for s: float in [-1.0, 1.0]:
		for y: float in [0.72, 1.45, 2.18]:
			_schraube(k, Vector3(s * 0.825, y, grenze - 0.03), Vector3.BACK, 0.034)
		_schraube(k, Vector3(s * 0.49, 2.375, grenze - 0.03), Vector3.BACK, 0.033)
		_schraube(k, Vector3(s * 0.49, 0.525, grenze - 0.03), Vector3.BACK, 0.033)


static func _stirn(k: MeshKit, w: float, h: float, grenze: float, c: Color, inset := 0.18) -> void:
	var z := grenze - inset
	k.mat(c, 0.25, 0.67).push(Vector3(0, 0, z))
	k.frame(_rechteck(w, h - 0.43, (h + 0.43) * 0.5),
		_rechteck(1.56, 1.76, 1.45), 0.16).pop()
	_flansch(k, grenze, inset + 0.13)


static func _fensterwand(k: MeshKit, w: float, y0: float, y1: float,
		y: float, r: float, z: float, d: float, c: Color) -> void:
	# Ein auf den rechteckigen Rand projizierter Kreis gibt eine geschlossene
	# Wand mit echter Bohrung, einschliesslich aller vier Aussenecken.
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	var winkel := PackedFloat32Array()
	for i: int in 24:
		winkel.push_back(TAU * i / 24.0)
	for sx: float in [-1.0, 1.0]:
		for yy: float in [y0, y1]:
			winkel.push_back(fposmod(atan2(yy - y, sx * w * 0.5), TAU))
	winkel.sort()
	var letzter := -1.0
	for a: float in winkel:
		if a - letzter < 0.0001:
			continue
		letzter = a
		var v := Vector2.from_angle(a)
		var tx := w * 0.5 / maxf(absf(v.x), 0.00001)
		var ty := (y1 - y if v.y > 0 else y - y0) / maxf(absf(v.y), 0.00001)
		aussen.push_back(Vector2(0, y) + v * minf(tx, ty))
		innen.push_back(Vector2(0, y) + v * (r + 0.024))
	k.mat(c, 0.26, 0.64).push(Vector3(0, 0, z))
	k.frame(aussen, innen, d).pop()
	_ring(k, STAHL, Vector3(0, y, z), r + 0.115, r + 0.009, d + 0.075)
	_ring(k, GUMMI, Vector3(0, y, z), r + 0.042, r / cos(PI / 24.0), d + 0.095)
	for i: int in 8:
		var v := Vector2.from_angle(TAU * i / 8.0) * (r + 0.078)
		_schraube(k, Vector3(v.x, y + v.y, z + d * 0.5 + 0.031), Vector3.BACK, 0.027)


static func _warnband(k: MeshKit, p: Vector3, w: float, h: float, anzahl: int) -> void:
	_box(k, GUMMI, p, Vector3(w, h, 0.062), 0.008)
	var schritt := w / anzahl
	for i: int in anzahl:
		var x := -w * 0.5 + i * schritt
		var v := schritt * 0.32
		var poly := PackedVector2Array([
			Vector2(x + 0.015, -h * 0.44),
			Vector2(x + schritt * 0.49, -h * 0.44),
			Vector2(x + schritt * 0.49 + v, h * 0.44),
			Vector2(x + 0.015 + v, h * 0.44)
		])
		k.mat(ORANGE, 0.23, 0.63).push(p + Vector3(0, 0, 0.013))
		k.extrude(poly, 0.054, 0.0).pop()


static func _lampe(k: MeshKit, p: Vector3, l: float) -> void:
	_box(k, DUNKEL, p, Vector3(l + 0.12, 0.115, 0.20), 0.024)
	k.mat(Color("e6e8cd"), 0.08, 0.36, 0.22)
	k.box(Vector3(l, 0.072, 0.145), 0.018, p - Vector3(0, 0.055, 0))
	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, p + Vector3(s * (l * 0.5 - 0.045), -0.035, 0),
			Vector3(0.065, 0.13, 0.215), 0.01)


static func _sack(k: MeshKit, p: Vector3, size: Vector3, rot: Vector3, i: int) -> void:
	var farben: Array[Color] = [SAND, Color("ac9b79"), Color("c1ad88"), Color("a99b80")]
	k.push(p, rot)
	k.mat(farben[i % 4], 0.0, 0.94).box(size, minf(size.y * 0.40, 0.105))
	var ende := size.x * 0.5 - 0.054
	_box(k, STAUB, Vector3(ende, 0, 0), Vector3(0.086, size.y * 0.87, size.z * 0.94), 0.032)
	k.pop()


static func _bogen(k: MeshKit, c: Color, rx: float, ry: float, y: float,
		dicke: float, z: float, tiefe: float, a0: float, a1: float, seg: int) -> void:
	# Geschlossener, elliptischer Tonnenabschnitt mit massiven Schnittenden.
	var p := PackedVector2Array()
	for i: int in seg + 1:
		var a := lerpf(a0, a1, float(i) / seg)
		p.push_back(Vector2(rx * cos(a), y + ry * sin(a)))
	for i: int in range(seg, -1, -1):
		var a := lerpf(a0, a1, float(i) / seg)
		p.push_back(Vector2((rx - dicke) * cos(a), y + (ry - dicke) * sin(a)))
	k.mat(c, 0.28, 0.62).push(Vector3(0, 0, z))
	k.extrude(p, tiefe, 0.0, 33.0).pop()


static func _bogenstirn(k: MeshKit, rx: float, ry: float, y: float,
		z: float, mit_tuer: bool, c: Color) -> void:
	var p := PackedVector2Array()
	for i: int in 25:
		var a := PI * i / 24.0
		p.push_back(Vector2(rx * cos(a), y + ry * sin(a)))
	p.push_back(Vector2(-rx, 0.43))
	if mit_tuer:
		p.push_back(Vector2(-0.78, 0.43))
		p.push_back(Vector2(-0.78, 2.33))
		p.push_back(Vector2(0.78, 2.33))
		p.push_back(Vector2(0.78, 0.43))
	p.push_back(Vector2(rx, 0.43))
	k.mat(c, 0.24, 0.66).push(Vector3(0, 0, z))
	k.extrude(p, 0.16, 0.0).pop()


# ---------------------------------------------------------------------------
# Luftschleuse
# ---------------------------------------------------------------------------

static func _schleuse(k: MeshKit) -> void:
	_sockel(k, 3.0, 4.0)
	for a: float in [0.0, 180.0]:
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		_stirn(k, 2.76, 2.86, 2.0, CREME)
		_warnband(k, Vector3(0, 2.645, 1.919), 2.43, 0.215, 10)
		for s: float in [-1.0, 1.0]:
			_box(k, STAHL, Vector3(s * 1.265, 1.60, 1.85),
				Vector3(0.16, 2.35, 0.20), 0.025)
			_box(k, OCKER, Vector3(s * 1.265, 1.39, 1.951),
				Vector3(0.145, 0.30, 0.065), 0.012)
		k.pop()

	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	_fensterwand(k, 3.72, 0.44, 2.85, 1.94, 0.245, 1.34, 0.16, CREME)
	k.pop()
	_box(k, GRAU, Vector3(-1.34, 1.645, 0), Vector3(0.16, 2.41, 3.72), 0.018)
	_box(k, CREME, Vector3(0, 2.85, 0), Vector3(2.84, 0.18, 3.82), 0.05)

	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(s * 1.405, 2.815, 0), Vector3(0.17, 0.23, 3.81), 0.036)
		_box(k, STAHL, Vector3(s * 1.405, 0.68, 0), Vector3(0.18, 0.19, 3.78), 0.027)
		for z: float in [-1.69, -0.77, 0.77, 1.69]:
			_box(k, STAHL, Vector3(s * 1.425, 1.68, z),
				Vector3(0.15, 2.47, 0.135), 0.022)
			for yy: float in [0.79, 2.61]:
				_schraube(k, Vector3(s * 1.47, yy, z), Vector3(s, 0, 0), 0.041)
		for z: float in [-1.27, 1.27]:
			_box(k, GRAU, Vector3(s * 1.414, 1.72, z),
				Vector3(0.10, 1.65, 0.71), 0.026)

	for z: float in [-1.67, -0.76, 0.76, 1.67]:
		_box(k, STAHL, Vector3(0, 2.934, z), Vector3(2.85, 0.132, 0.14), 0.022)

	# Klappbare, geschlitzte Sitzbaenke.
	for s: float in [-1.0, 1.0]:
		var x := s * 1.055
		for z: float in [-1.09, 0.07]:
			_box(k, STAHL, Vector3(x, 0.765, z), Vector3(0.105, 0.45, 0.12), 0.014)
			_box(k, ORANGE, Vector3(s * 1.18, 0.955, z),
				Vector3(0.19, 0.15, 0.145), 0.017)
			_stab(k, METALL, Vector3(s * 1.25, 0.65, z),
				Vector3(s * 0.875, 0.94, z), 0.036)
		for i: int in 3:
			_box(k, OCKER if i == 1 else GRAU,
				Vector3(s * (0.89 + 0.15 * i), 0.995, -0.51),
				Vector3(0.137, 0.10, 1.53), 0.022)
		_box(k, DUNKEL, Vector3(s * 1.225, 1.205, -0.51),
			Vector3(0.10, 0.20, 1.52), 0.03)

	# Zwei Wandhaken mit unterschiedlich weit herunterhaengenden Schlaeuchen.
	for i: int in 2:
		var z := 0.56 + i * 0.66
		var tief := 0.95 - i * 0.17
		_box(k, ORANGE, Vector3(-1.231, 2.10, z), Vector3(0.095, 0.28, 0.21), 0.022)
		_schlauch(k, METALL, PackedVector3Array([
			Vector3(-1.25, 2.12, z),
			Vector3(-1.045, 2.07, z),
			Vector3(-0.985, 2.15, z),
			Vector3(-0.985, 2.23, z)
		]), 0.037)
		_schlauch(k, GUMMI if i == 0 else BLAU, PackedVector3Array([
			Vector3(-1.14, 1.28, z - 0.15),
			Vector3(-1.13, 1.83, z - 0.17),
			Vector3(-1.09, 2.16, z - 0.07),
			Vector3(-1.075, 2.17, z + 0.09),
			Vector3(-1.095, 1.69, z + 0.19),
			Vector3(-1.08, tief, z + 0.14),
			Vector3(-1.04, tief - 0.08, z - 0.09),
			Vector3(-1.00, 1.36, z - 0.10)
		]), 0.043)
		_stab(k, OCKER, Vector3(-1.00, 1.31, z - 0.10),
			Vector3(-1.00, 1.47, z - 0.10), 0.064, 10)
		_stab(k, METALL, Vector3(-1.14, 1.23, z - 0.15),
			Vector3(-1.14, 1.38, z - 0.15), 0.058, 10)

	# Schalttafel mit versenktem Bildschirm, Tasten und Kabelabgang.
	k.push(Vector3(1.215, 1.75, 1.105), Vector3(0, -90, 0))
	_box(k, STAHL, Vector3.ZERO, Vector3(0.79, 0.84, 0.16), 0.035)
	_box(k, GRAU, Vector3(0, 0, 0.087), Vector3(0.72, 0.77, 0.065), 0.016)
	_box(k, GUMMI, Vector3(0, 0.127, 0.122), Vector3(0.56, 0.355, 0.067), 0.022)
	k.mat(Color("779e90"), 0.13, 0.39, 0.07)
	k.box(Vector3(0.47, 0.265, 0.055), 0.017, Vector3(0, 0.13, 0.143))
	for i: int in 4:
		_box(k, ORANGE if i == 3 else DUNKEL, Vector3(-0.225 + i * 0.15, -0.19, 0.145),
			Vector3(0.104, 0.11, 0.095), 0.015)
	for x: float in [-0.305, 0.305]:
		for y: float in [-0.325, 0.325]:
			_schraube(k, Vector3(x, y, 0.117), Vector3.BACK, 0.026)
	k.pop()
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(1.176, 1.38, 1.29),
		Vector3(1.17, 1.12, 1.30),
		Vector3(1.19, 0.87, 1.50),
		Vector3(1.21, 0.53, 1.52)
	]), 0.038)
	_lampe(k, Vector3(0, 2.725, -0.81), 1.19)
	_lampe(k, Vector3(0, 2.725, 0.81), 1.19)


# ---------------------------------------------------------------------------
# Gangroehre
# ---------------------------------------------------------------------------

static func _gang(k: MeshKit) -> void:
	_sockel(k, 2.4, 4.0)
	# Die hohen Schultern lassen oberhalb des Anschlusses Platz fuer den Bogen.
	_bogen(k, CREME, 1.105, 0.50, 2.039, 0.135, 0, 3.76, 0, PI, 24)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, 90.0 * s, 0))
		if s > 0:
			_fensterwand(k, 3.76, 0.44, 2.055, 1.62, 0.265, 1.035, 0.14, CREME)
		else:
			_box(k, GRAU, Vector3(0, 1.2475, 1.035), Vector3(3.76, 1.615, 0.14), 0.012)
		k.pop()

	for a: float in [0.0, 180.0]:
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		k.push(Vector3(0, 0.004, 0))
		_bogenstirn(k, 1.101, 0.496, 2.031, 1.815, true, GRAU)
		k.pop()
		_flansch(k, 2.0, 0.32)
		k.pop()

	for i: int in 7:
		var z := -1.80 + i * 0.60
		_bogen(k, STAHL, 1.18, 0.565, 2.035, 0.145, z, 0.12, 0, PI, 20)
		for s: float in [-1.0, 1.0]:
			if s > 0 and i == 3:
				_box(k, STAHL, Vector3(1.115, 0.835, z), Vector3(0.13, 0.80, 0.12), 0.014)
			else:
				_box(k, STAHL, Vector3(s * 1.115, 1.245, z),
					Vector3(0.13, 1.635, 0.12), 0.014)
			_box(k, ROST if i == 1 else STAHL, Vector3(s * 1.12, 0.61, z),
				Vector3(0.16, 0.24, 0.19), 0.024)

	# Die Sandsaecke folgen der linken Bogenhaelfte und lassen das Fenster frei.
	for j: int in 3:
		var a := 1.80 + j * 0.42
		for i: int in 5:
			var z := -1.43 + i * 0.71 + (0.065 if j == 1 else 0.0)
			var x := 1.02 * cos(a)
			var y := 2.035 + 0.48 * sin(a)
			var neigung := rad_to_deg(atan2(-0.48 * cos(a), 1.02 * sin(a)))
			_sack(k, Vector3(x, y, z), Vector3(0.455, 0.17, 0.735),
				Vector3(0, 0, neigung), i + j)
	for i: int in 5:
		_sack(k, Vector3(-1.08, 1.945, -1.43 + i * 0.71),
			Vector3(0.21, 0.35, 0.73), Vector3(0, 0, -8), i + 2)

	# Durchgehende Innenhandlaeufe mit zur Wand zurueckgebogenen Enden.
	for s: float in [-1.0, 1.0]:
		_schlauch(k, OCKER, PackedVector3Array([
			Vector3(s * 0.99, 1.215, -1.62),
			Vector3(s * 0.875, 1.215, -1.56),
			Vector3(s * 0.866, 1.215, -1.35),
			Vector3(s * 0.866, 1.215, 1.35),
			Vector3(s * 0.875, 1.215, 1.56),
			Vector3(s * 0.99, 1.215, 1.62)
		]), 0.038)
		for z: float in [-1.25, -0.46, 0.46, 1.25]:
			_stab(k, STAHL, Vector3(s * 0.865, 1.215, z),
				Vector3(s * 1.01, 1.215, z), 0.034)
			_box(k, ORANGE, Vector3(s * 0.955, 1.215, z),
				Vector3(0.075, 0.15, 0.105), 0.014)

	var leitungen: Array[Color] = [ROT, GELB, BLAU]
	for i: int in 3:
		var y := 1.565 + 0.153 * i
		var x := -0.886 + i * 0.012
		_stab(k, leitungen[i], Vector3(x, y, -1.765), Vector3(x, y, 1.765), 0.047, 10)
		for z: float in [-1.48, -0.59, 0.59, 1.48]:
			_stab(k, METALL, Vector3(x, y, z - 0.042), Vector3(x, y, z + 0.042), 0.064, 10)
			_box(k, STAHL, Vector3(-0.948, y, z), Vector3(0.115, 0.085, 0.073), 0.009)
	for z: float in [-1.05, 1.05]:
		_lampe(k, Vector3(0, 2.367, z), 0.63)


# ---------------------------------------------------------------------------
# Kreuzung
# ---------------------------------------------------------------------------

static func _knoten(k: MeshKit) -> void:
	_sockel(k, 3.6, 3.6)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		var unten: float = 0.434 if i % 2 == 0 else 0.438
		var oben: float = 2.63 if i % 2 == 0 else 2.626
		k.mat(CREME if i % 2 == 0 else GRAU, 0.25, 0.67).push(Vector3(0, 0, 1.62))
		k.frame(_rechteck(3.39, oben - unten, (oben + unten) * 0.5),
			_rechteck(1.56, 1.76, 1.45), 0.16).pop()
		_flansch(k, 1.80, 0.31)
		for s: float in [-1.0, 1.0]:
			_box(k, STAHL, Vector3(s * 1.39, 1.58, 1.665),
				Vector3(0.18, 2.29, 0.19), 0.027)
			_box(k, GRAU, Vector3(s * 1.125, 1.52, 1.696),
				Vector3(0.29, 1.81, 0.12), 0.018)
			_box(k, DUNKEL, Vector3(s * 1.13, 0.81, 1.741),
				Vector3(0.26, 0.25, 0.10), 0.014)
			for j: int in 3:
				_box(k, METALL, Vector3(s * 1.13, 0.74 + j * 0.07, 1.775),
					Vector3(0.20, 0.05, 0.05), 0.006)
			_schlauch(k, OCKER, PackedVector3Array([
				Vector3(s * 1.26, 1.02, 1.57),
				Vector3(s * 1.26, 1.055, 1.42),
				Vector3(s * 1.26, 1.29, 1.40),
				Vector3(s * 1.26, 1.75, 1.40),
				Vector3(s * 1.26, 1.81, 1.57)
			]), 0.037)
		_box(k, STAHL, Vector3(0, 2.58, 1.653), Vector3(3.42, 0.172 if i % 2 == 0 else 0.18, 0.206), 0.026)
		k.pop()

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_box(k, STAHL, Vector3(sx * 1.627, 1.55, sz * 1.627),
				Vector3(0.285, 2.31, 0.285), 0.045)
			_box(k, ROST, Vector3(sx * 1.627, 0.64, sz * 1.627),
				Vector3(0.32, 0.33, 0.32), 0.041)

	# Quadratischer Dachkranz mit kreisrundem, wirklich offenem Zentrum.
	var rand := PackedVector2Array()
	var loch := PackedVector2Array()
	for i: int in 48:
		var v := Vector2.from_angle(TAU * i / 48.0)
		rand.push_back(v * (1.72 / maxf(absf(v.x), absf(v.y))))
		loch.push_back(v * 1.345)
	k.mat(CREME, 0.26, 0.64).push(Vector3(0, 2.625, 0), Vector3(90, 0, 0))
	k.frame(rand, loch, 0.165).pop()

	k.mat(STAHL, 0.55, 0.54)
	k.lathe(PackedVector2Array([
		Vector2(1.30, 2.545), Vector2(1.46, 2.545),
		Vector2(1.49, 2.68), Vector2(1.42, 2.765),
		Vector2(1.29, 2.765), Vector2(1.30, 2.545)
	]), 36)

	# Sechs massive, gebogene Radialrippen. Dazwischen bleibt der Himmel frei.
	for i: int in 6:
		k.push(Vector3.ZERO, Vector3(0, i * 60.0, 0))
		var p := PackedVector2Array([
			Vector2(0.17, 3.025), Vector2(0.50, 2.995),
			Vector2(0.86, 2.89), Vector2(1.17, 2.735),
			Vector2(1.34, 2.625), Vector2(1.45, 2.73),
			Vector2(1.25, 2.88), Vector2(0.91, 3.045),
			Vector2(0.54, 3.14), Vector2(0.17, 3.18)
		])
		k.mat(STAHL, 0.51, 0.53).extrude(p, 0.155, 0.012)
		_box(k, ORANGE if i == 4 else METALL, Vector3(1.326, 2.738, 0),
			Vector3(0.235, 0.16, 0.24), 0.022)
		_schraube(k, Vector3(1.332, 2.805, 0), Vector3.UP, 0.042)
		k.pop()

	k.mat(DUNKEL, 0.62, 0.53).push(Vector3(0, 3.075, 0))
	k.cyl(0.265, 0.18, 24, 0.023).pop()
	k.mat(GRAU, 0.42, 0.58).push(Vector3(0, 3.155, 0))
	k.cyl(0.21, 0.09, 24, 0.018).pop()
	for i: int in 6:
		var a := TAU * i / 6.0
		_schraube(k, Vector3(0.18 * cos(a), 2.995, 0.18 * sin(a)),
			Vector3.DOWN, 0.029)

	# Bodenmarkierung als eingelassener, tragender Revisionsring.
	k.mat(STAHL, 0.53, 0.59).push(Vector3(0, 0.525, 0), Vector3(90, 0, 0))
	k.frame(MeshKit.ngon(0.83, 24), MeshKit.ngon(0.71, 24), 0.07).pop()
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		_box(k, OCKER, Vector3(0, 0.529, 1.155), Vector3(0.135, 0.06, 0.58), 0.009)
		k.pop()


# ---------------------------------------------------------------------------
# Wohnkuppel
# ---------------------------------------------------------------------------

static func _kuppelschale(k: MeshKit, r0: float, y0: float, r1: float, y1: float,
		c: Color, dicke: float) -> void:
	var delta := Vector2(r1 - r0, y1 - y0).normalized()
	var innen := Vector2(-delta.y, delta.x) * dicke
	var p0 := Vector2(r0, y0)
	var p1 := Vector2(r1, y1)
	k.mat(c, 0.27, 0.66)
	k.lathe(PackedVector2Array([p0, p1, p1 + innen, p0 + innen, p0]), 36, 20.0)


static func _wohnkuppel(k: MeshKit) -> void:
	k.mat(STAUB, 0.16, 0.87).push(Vector3(0, 0.20, 0))
	k.cyl(3.75, 0.40, 48, 0.045).pop()
	k.mat(DUNKEL, 0.42, 0.67).push(Vector3(0, 0.43, 0))
	k.cyl(3.64, 0.14, 48, 0.014).pop()

	# Dielen auf geschlossener Unterkonstruktion, mit versetzten Stossfugen.
	var holz: Array[Color] = [
		Color("ae9372"), Color("bca180"), Color("a68e74"),
		Color("b39978"), Color("c0a885")
	]
	for i: int in 27:
		var x := (i - 13) * 0.25
		var rand := absf(x) + 0.125
		var halb := sqrt(maxf(0.01, 3.51 * 3.51 - rand * rand))
		var stoss := (float(i % 4) - 1.5) * 0.43
		stoss = clampf(stoss, -halb * 0.54, halb * 0.54)
		_box(k, holz[i % 5], Vector3(x, 0.51, (stoss - halb) * 0.5),
			Vector3(0.245, 0.08, halb + stoss - 0.006), 0.006)
		_box(k, holz[(i + 2) % 5], Vector3(x, 0.51, (stoss + halb) * 0.5),
			Vector3(0.245, 0.08, halb - stoss - 0.006), 0.006)

	var apothem := 3.475
	var breite := 2.0 * apothem * tan(PI / 12.0)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 30.0 * i, 0))
		if i == 0 or i == 6:
			# Tiefer Anschlussstutzen zwischen Rundbau und Modulgrenze.
			k.mat(CREME, 0.26, 0.62).push(Vector3(0, 0, apothem))
			k.frame(_rechteck(breite + 0.025, 2.13, 1.505),
				_rechteck(1.56, 1.76, 1.45), 0.16).pop()
			_flansch(k, 4.0, 0.63)
			for s: float in [-1.0, 1.0]:
				_box(k, STAHL, Vector3(s * 0.845, 1.44, 3.68),
					Vector3(0.14, 2.01, 0.47), 0.015)
			_box(k, STAUB, Vector3(0, 0.23, 3.69),
				Vector3(1.81, 0.46, 0.60), 0.035)
			_box(k, GRAU, Vector3(0, 0.485, 3.67),
				Vector3(1.69, 0.13, 0.55), 0.012)
			_box(k, CREME, Vector3(0, 2.435, 3.68),
				Vector3(1.83, 0.15, 0.50), 0.022)
		elif i == 2 or i == 4 or i == 8 or i == 10:
			_fensterwand(k, breite + 0.025, 0.43, 2.57, 1.715, 0.40, apothem, 0.16, CREME)
			_box(k, STAHL, Vector3(0, 1.16, 3.39), Vector3(1.15, 0.09, 0.28), 0.018)
		else:
			_box(k, CREME if i % 3 != 0 else GRAU, Vector3(0, 1.50, apothem),
				Vector3(breite + 0.025, 2.14, 0.16), 0.014)
			_box(k, GRAU if i % 3 != 0 else CREME, Vector3(0, 1.62, 3.57),
				Vector3(breite - 0.19, 1.44, 0.09), 0.023)
		_box(k, STAHL, Vector3(breite * 0.5 - 0.012, 1.50, 3.47),
			Vector3(0.145, 2.21, 0.21), 0.019)
		_box(k, ROST if i == 7 else STAHL, Vector3(0, 2.49, 3.485),
			Vector3(breite + 0.035, 0.16, 0.23), 0.024)
		if i != 0 and i != 6:
			_box(k, STAUB, Vector3(0, 0.70, 3.52),
				Vector3(breite, 0.33, 0.20), 0.028)
		k.pop()

	# Ueberlappende Dachschuppen mit abgetreppten, umlaufenden Falzen.
	_kuppelschale(k, 3.645, 2.465, 3.47, 2.88, CREME, 0.17)
	_kuppelschale(k, 3.515, 2.825, 3.135, 3.32, GRAU, 0.17)
	_kuppelschale(k, 3.185, 3.265, 2.635, 3.705, CREME, 0.17)
	_kuppelschale(k, 2.705, 3.65, 1.965, 4.025, Color("c7c5b6"), 0.17)
	_kuppelschale(k, 2.035, 3.975, 1.21, 4.245, CREME, 0.16)
	_kuppelschale(k, 1.29, 4.195, 0.47, 4.34, GRAU, 0.16)

	var falze: Array[Vector2] = [
		Vector2(3.48, 2.85), Vector2(3.15, 3.29),
		Vector2(2.66, 3.68), Vector2(2.00, 4.005), Vector2(1.25, 4.22)
	]
	for f: Vector2 in falze:
		k.mat(STAHL, 0.46, 0.59).push(Vector3(0, f.y, 0))
		k.torus(f.x, 0.041, 36, 6).pop()

	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30.0 + 15.0, 0))
		var linie := PackedVector3Array([
			Vector3(0, 2.51, 3.595), Vector3(0, 2.855, 3.47),
			Vector3(0, 3.30, 3.14), Vector3(0, 3.68, 2.655),
			Vector3(0, 4.005, 1.995), Vector3(0, 4.22, 1.245),
			Vector3(0, 4.31, 0.65)
		])
		k.mat(STAHL if i % 3 == 0 else METALL, 0.46, 0.54).tube(linie, 0.047, 6, true)
		k.pop()

	# Sackring mit zwei ausgesparten Zugaengen und versetzter zweiter Lage.
	for j: int in 2:
		for i: int in 32:
			var a := TAU * (i + 0.5 * j) / 32.0
			if absf(sin(a)) < 0.33:
				continue
			k.push(Vector3.ZERO, Vector3(0, rad_to_deg(a), 0))
			var r := 3.765 if j == 0 else 3.70
			_sack(k, Vector3(0, 0.53 + j * 0.235, r),
				Vector3(0.755, 0.265, 0.45), Vector3(0, 0, (i % 3 - 1) * 2.0), i + j)
			k.pop()

	# Aufgesetzte Haube ueber dem offenen Dachhals.
	k.mat(DUNKEL, 0.57, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(0.43, 4.15), Vector2(0.565, 4.15),
		Vector2(0.565, 4.395), Vector2(0.43, 4.395),
		Vector2(0.43, 4.15)
	]), 24)
	for i: int in 8:
		var a := TAU * i / 8.0
		_stab(k, STAHL, Vector3(0.50 * cos(a), 4.34, 0.50 * sin(a)),
			Vector3(0.50 * cos(a), 4.535, 0.50 * sin(a)), 0.04)
	k.mat(CREME, 0.36, 0.59).push(Vector3(0, 4.535, 0))
	k.cyl(0.705, 0.13, 28, 0.024, 0.575).pop()
	k.mat(STAHL, 0.43, 0.55).push(Vector3(0, 4.485, 0))
	k.torus(0.645, 0.043, 28, 6).pop()


# ---------------------------------------------------------------------------
# Gewaechshaus
# ---------------------------------------------------------------------------

static func _pflanze(k: MeshKit, p: Vector3, i: int, lebend: bool) -> void:
	var h := 0.28 + 0.065 * (i % 5)
	var stamm := Color("758754") if lebend else Color("97784b")
	var blatt := Color("71965b") if lebend else Color("b29865")
	var knick := -0.12 if i % 2 == 0 else 0.11
	k.push(p, Vector3(0, i * 47.0, 0))
	var spitze := Vector3(knick, h, 0.045)
	k.mat(stamm, 0.0, 0.91).tube(PackedVector3Array([
		Vector3(0, -0.045, 0), Vector3(0.025, h * 0.46, 0),
		Vector3(knick * 0.45, h * 0.79, -0.025), spitze
	]), 0.031, 6, true)
	for j: int in 3:
		var a := j * 2.34 + i * 0.33
		var anfang := Vector3(0.015 + knick * j * 0.18, h * (0.42 + j * 0.17), -0.012)
		var ende := anfang + Vector3(0.17 * cos(a), 0.10, 0.17 * sin(a))
		var sp := ende + Vector3(0.09 * cos(a), 0.085 if lebend else -0.115, 0.09 * sin(a))
		k.mat(stamm, 0.0, 0.91).tube(PackedVector3Array([anfang, ende, sp]), 0.03, 6, true)
		if lebend or j == 1:
			k.mat(blatt, 0.0, 0.88).push_dir((ende + sp) * 0.5, sp - ende)
			k.ellipsoid(Vector3(0.059, 0.125, 0.033), 7, 4).pop()
	k.pop()


static func _gewaechshaus(k: MeshKit) -> void:
	_sockel(k, 5.0, 9.0)
	for s: float in [-1.0, 1.0]:
		_box(k, GRAU, Vector3(s * 2.36, 0.855, 0), Vector3(0.17, 0.85, 8.72), 0.018)
		_box(k, STAHL, Vector3(s * 2.37, 1.22, 0), Vector3(0.22, 0.17, 8.77), 0.021)
		_box(k, STAUB, Vector3(s * 2.375, 0.63, 0), Vector3(0.21, 0.24, 8.78), 0.022)

	_bogenstirn(k, 2.42, 2.085, 1.23, 4.33, false, GRAU)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_bogenstirn(k, 2.42, 2.085, 1.23, 4.30, true, CREME)
	_flansch(k, 4.5, 0.35)
	_warnband(k, Vector3(0, 2.635, 4.396), 1.60, 0.16, 7)
	k.pop()

	# Acht Joche zu je sechs Feldern. Genau 24 von 48 Feldern sind offen.
	for i: int in 9:
		var z := -4.28 + i * 1.07
		_bogen(k, STAHL, 2.50, 2.17, 1.23, 0.175, z, 0.15, 0, PI, 24)
		for s: float in [-1.0, 1.0]:
			_box(k, STAHL, Vector3(s * 2.404, 0.86, z),
				Vector3(0.19, 0.86, 0.155), 0.017)
			_box(k, ORANGE if i == 0 or i == 8 else ROST,
				Vector3(s * 2.393, 1.22, z), Vector3(0.209, 0.205, 0.23), 0.021)
	for i: int in 8:
		for j: int in 6:
			if (i + j + (1 if i >= 4 else 0)) % 2 == 0:
				continue
			var a0 := PI * j / 6.0
			var a1 := PI * (j + 1) / 6.0
			_bogen(k, GLAS if (i + j) % 3 != 0 else Color("a3bda5"),
				2.435, 2.105, 1.23, 0.13, -3.745 + i * 1.07, 1.015, a0, a1, 5)
	for j: int in range(1, 6):
		var a := PI * j / 6.0
		var p := Vector3(2.365 * cos(a), 1.23 + 2.035 * sin(a), 0)
		_stab(k, STAHL, p + Vector3(0, 0, -4.36), p + Vector3(0, 0, 4.36), 0.076, 8)

	# Zwei lange Beete mit Bodenwanne, Erde, umgelegtem Rand und Fuessen.
	for s: float in [-1.0, 1.0]:
		var x := s * 1.395
		_box(k, DUNKEL, Vector3(x, 0.795, 0), Vector3(1.255, 0.16, 7.52), 0.026)
		_box(k, Color("78634c"), Vector3(x, 0.932, 0), Vector3(1.115, 0.23, 7.32), 0.033)
		for q: float in [-1.0, 1.0]:
			_box(k, GRAU, Vector3(x + q * 0.604, 0.95, 0),
				Vector3(0.105, 0.37, 7.56), 0.015)
			_box(k, STAHL, Vector3(x + q * 0.61, 1.118, 0),
				Vector3(0.145, 0.086, 7.59), 0.015)
			_box(k, GRAU, Vector3(x, 0.95, q * 3.73), Vector3(1.29, 0.37, 0.12), 0.018)
		for j: int in 5:
			var z := -3.48 + j * 1.74
			_box(k, STAHL, Vector3(x, 0.638, z), Vector3(1.10, 0.215, 0.17), 0.019)
			for q: float in [-1.0, 1.0]:
				_box(k, ROST if j == 3 else STAHL, Vector3(x + q * 0.626, 0.923, z),
					Vector3(0.12, 0.41, 0.13), 0.014)

		for q: float in [-1.0, 1.0]:
			var px := x + q * 0.34
			_stab(k, GUMMI, Vector3(px, 1.06, -3.59), Vector3(px, 1.06, 3.59), 0.033, 8)
			for j: int in 6:
				var z := -3.0 + j * 1.20
				_stab(k, BLAU, Vector3(px, 1.06, z - 0.046),
					Vector3(px, 1.06, z + 0.046), 0.049, 8)
				_stab(k, GUMMI, Vector3(px, 1.065, z),
					Vector3(px - q * 0.13, 1.015, z), 0.03, 6)
		_stab(k, BLAU, Vector3(x - 0.35, 1.06, 3.56), Vector3(x + 0.35, 1.06, 3.56), 0.046)
		_schlauch(k, GUMMI, PackedVector3Array([
			Vector3(x, 1.06, 3.56), Vector3(x, 1.19, 3.71),
			Vector3(x, 1.19, 3.95), Vector3(x, 0.79, 4.05),
			Vector3(x, 0.78, 4.29)
		]), 0.045)
		for j: int in 11:
			var px := x + (0.155 if j % 2 == 0 else -0.15)
			var z := -3.21 + j * 0.635
			var lebend := (j == 2 and s > 0) or (j == 8 and s < 0) or (j == 5 and s > 0)
			_pflanze(k, Vector3(px, 1.032, z), j + (3 if s > 0 else 0), lebend)

	# Verteiler und Ruecklauf an der geschlossenen Stirnseite.
	_box(k, STAHL, Vector3(0, 1.32, 4.195), Vector3(0.74, 0.91, 0.19), 0.036)
	_box(k, CREME, Vector3(0, 1.32, 4.095), Vector3(0.63, 0.81, 0.09), 0.022)
	for s: float in [-1.0, 1.0]:
		_stab(k, BLAU, Vector3(s * 0.24, 0.79, 4.15),
			Vector3(s * 1.405, 0.79, 4.15), 0.048)
		_stab(k, BLAU, Vector3(s * 0.24, 0.75, 4.15),
			Vector3(s * 0.24, 1.10, 4.15), 0.048)
		_ring(k, ORANGE, Vector3(s * 0.17, 1.45, 4.014), 0.115, 0.058, 0.09, 12)
		_stab(k, DUNKEL, Vector3(s * 0.17, 1.45, 3.96),
			Vector3(s * 0.17, 1.45, 4.14), 0.063)


# ---------------------------------------------------------------------------
# Werkhalle
# ---------------------------------------------------------------------------

static func _werkhalle(k: MeshKit) -> void:
	_sockel(k, 7.0, 7.0)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stirn(k, 6.73, 3.83, 3.5, GRAU)
	k.pop()

	# Das Tor hat zwischen den Fuehrungen und unter dem Kasten
	# durchgehend 4.40 x 2.80 Meter freien Querschnitt.
	for s: float in [-1.0, 1.0]:
		_box(k, CREME, Vector3(s * 2.875, 2.125, 3.325),
			Vector3(1.04, 3.40, 0.17), 0.016)
		_box(k, STAHL, Vector3(s * 2.28, 1.955, 3.34),
			Vector3(0.16, 2.83, 0.28), 0.019)
		_box(k, ORANGE, Vector3(s * 2.255, 1.95, 3.447),
			Vector3(0.11, 2.80, 0.10), 0.014)
		for j: int in 5:
			_box(k, DUNKEL, Vector3(s * 2.452, 0.84 + j * 0.55, 3.415),
				Vector3(0.175, 0.16, 0.12), 0.015)
			_schraube(k, Vector3(s * 2.452, 0.84 + j * 0.55, 3.46), Vector3.BACK, 0.037)
	_box(k, GRAU, Vector3(0, 3.62, 3.30), Vector3(6.76, 0.50, 0.19), 0.019)
	_box(k, STAHL, Vector3(0, 3.62, 3.31), Vector3(4.99, 0.51, 0.38), 0.056)
	_box(k, CREME, Vector3(0, 3.66, 3.428), Vector3(4.66, 0.32, 0.125), 0.03)
	_warnband(k, Vector3(0, 3.46, 3.445), 4.38, 0.155, 18)
	for s: float in [-1.0, 1.0]:
		_box(k, DUNKEL, Vector3(s * 2.42, 3.62, 3.325),
			Vector3(0.23, 0.55, 0.34), 0.031)

	# Seitenschalen und gepresste, geschlossene Wellblechprofile.
	for s: float in [-1.0, 1.0]:
		_box(k, GRAU, Vector3(s * 3.30, 2.13, 0), Vector3(0.16, 3.41, 6.75), 0.015)
		k.push(Vector3.ZERO, Vector3(0, 90.0 * s, 0))
		for i: int in 26:
			var x := -3.125 + i * 0.25
			var poly := PackedVector2Array([
				Vector2(x - 0.126, 3.345), Vector2(x - 0.075, 3.345),
				Vector2(x - 0.041, 3.425), Vector2(x + 0.041, 3.425),
				Vector2(x + 0.075, 3.345), Vector2(x + 0.126, 3.345),
				Vector2(x + 0.126, 3.403), Vector2(x + 0.111, 3.403),
				Vector2(x + 0.072, 3.486), Vector2(x - 0.072, 3.486),
				Vector2(x - 0.111, 3.403), Vector2(x - 0.126, 3.403)
			])
			k.mat(CREME if i % 7 != 2 else Color("c3c0ae"), 0.37, 0.63)
			k.push(Vector3(0, 2.15, 0), Vector3(90, 0, 0))
			k.extrude(poly, 3.03, 0.0, 12.0).pop()
		k.pop()
		for z: float in [-3.28, -1.64, 0.0, 1.64, 3.28]:
			_box(k, STAHL, Vector3(s * 3.392, 2.13, z),
				Vector3(0.216, 3.52, 0.17), 0.025)
			_box(k, ROST, Vector3(s * 3.369, 0.70, z),
				Vector3(0.25, 0.40, 0.26), 0.025)
		for yy: float in [0.65, 3.72]:
			_box(k, STAHL, Vector3(s * 3.382, yy, 0),
				Vector3(0.225, 0.19, 6.85), 0.022)

	_box(k, CREME, Vector3(0, 3.86, 0), Vector3(6.87, 0.18, 6.86), 0.036)
	for i: int in 8:
		var z := -3.15 + i * 0.90
		_box(k, STAHL, Vector3(0, 3.946, z), Vector3(6.89, 0.108, 0.12), 0.018)
		_box(k, DUNKEL, Vector3(0, 3.745, z), Vector3(6.57, 0.135, 0.115), 0.012)

	# Kranbahn mit zwei Laengstraegern, Laufrollen und verschobenem Querjoch.
	for s: float in [-1.0, 1.0]:
		var x := s * 2.47
		_box(k, STAHL, Vector3(x, 3.495, 0), Vector3(0.105, 0.39, 6.28), 0.012)
		for y: float in [3.335, 3.645]:
			_box(k, METALL, Vector3(x, y, 0), Vector3(0.32, 0.085, 6.30), 0.011)
		for z: float in [-2.83, -1.40, 0.0, 1.40, 2.83]:
			_box(k, STAHL, Vector3(s * 2.84, 3.53, z),
				Vector3(0.85, 0.145, 0.20), 0.017)
			_stab(k, STAHL, Vector3(s * 3.22, 3.03, z),
				Vector3(s * 2.49, 3.54, z), 0.061)
		_box(k, OCKER, Vector3(x, 3.257, -0.75), Vector3(0.49, 0.20, 0.76), 0.027)
		for z: float in [-0.99, -0.51]:
			_stab(k, GUMMI, Vector3(x - 0.205, 3.335, z),
				Vector3(x + 0.205, 3.335, z), 0.113, 12)

	_box(k, OCKER, Vector3(0, 3.18, -0.75), Vector3(5.18, 0.27, 0.23), 0.022)
	for yy: float in [3.045, 3.295]:
		_box(k, DUNKEL, Vector3(0, yy, -0.75), Vector3(5.22, 0.08, 0.35), 0.012)
	_box(k, STAHL, Vector3(-0.94, 2.965, -0.75), Vector3(0.67, 0.28, 0.49), 0.035)
	_stab(k, ROST, Vector3(-1.17, 2.85, -0.75),
		Vector3(-0.71, 2.85, -0.75), 0.145, 14)
	for x: float in [-1.075, -0.805]:
		_stab(k, GUMMI, Vector3(x, 2.84, -0.75), Vector3(x, 2.27, -0.75), 0.031)
	_box(k, ORANGE, Vector3(-0.94, 2.29, -0.75), Vector3(0.38, 0.18, 0.19), 0.028)
	_schlauch(k, DUNKEL, PackedVector3Array([
		Vector3(-0.94, 2.25, -0.75), Vector3(-0.94, 2.12, -0.75),
		Vector3(-1.04, 1.99, -0.75), Vector3(-0.98, 1.87, -0.75),
		Vector3(-0.83, 1.89, -0.75), Vector3(-0.80, 1.99, -0.75)
	]), 0.049)

	# Leere Regale mit gelochten Pfosten und unterschiedlich alten Einlegeboeden.
	for s: float in [-1.0, 1.0]:
		for j: int in 2:
			var z := -1.68 + j * 3.03
			for q: float in [-1.0, 1.0]:
				for x: float in [2.675, 3.14]:
					_box(k, STAHL, Vector3(s * x, 1.60, z + q * 1.30),
						Vector3(0.105, 2.12, 0.105), 0.012)
			for i: int in 4:
				var y := 0.75 + i * 0.55
				_box(k, GRAU if (i + j) % 3 != 0 else Color("b8ad96"),
					Vector3(s * 2.926, y, z), Vector3(0.625, 0.093, 2.70), 0.014)
				_box(k, ROST if i == 0 else DUNKEL, Vector3(s * 2.65, y - 0.047, z),
					Vector3(0.095, 0.113, 2.71), 0.012)
			_stab(k, METALL, Vector3(s * 3.15, 0.66, z - 1.29),
				Vector3(s * 3.15, 2.52, z + 1.29), 0.036)
	for x: float in [-1.45, 1.45]:
		for z: float in [-2.24, 1.84]:
			_lampe(k, Vector3(x, 3.69, z), 1.18)


# ---------------------------------------------------------------------------
# Labor
# ---------------------------------------------------------------------------

static func _labor(k: MeshKit) -> void:
	# Achteckiger Aufbau mit vier durchgehenden, schraegen Eckpaneelen.
	var grund := PackedVector2Array([
		Vector2(-2.10, -3.0), Vector2(2.10, -3.0),
		Vector2(2.50, -2.60), Vector2(2.50, 2.60),
		Vector2(2.10, 3.0), Vector2(-2.10, 3.0),
		Vector2(-2.50, 2.60), Vector2(-2.50, -2.60)
	])
	k.mat(STAUB, 0.15, 0.86).push(Vector3(0, 0.20, 0), Vector3(90, 0, 0))
	k.extrude(grund, 0.40, 0.045).pop()
	k.mat(GRAU, 0.28, 0.64).push(Vector3(0, 0.465, 0), Vector3(90, 0, 0))
	k.extrude(grund, 0.17, 0.022).pop()

	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stirn(k, 4.17, 2.98, 3.0, CREME)
	k.pop()
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	_stirn(k, 5.17, 2.98, 2.5, GRAU)
	k.pop()

	# Zwei gleiche lichte Rechteckfenster in den gegenueberliegenden Arbeitswaenden.
	for i: int in 2:
		var w := 4.17 if i == 0 else 5.17
		var z := 2.82 if i == 0 else 2.32
		k.push(Vector3.ZERO, Vector3(0, 0 if i == 0 else -90, 0))
		k.mat(CREME, 0.24, 0.65).push(Vector3(0, 0, z))
		k.frame(_rechteck(w, 2.55, 1.705), _rechteck(1.25, 0.75, 2.025), 0.16).pop()
		k.mat(STAHL, 0.53, 0.48).push(Vector3(0, 2.025, z))
		k.frame(_rechteck(1.46, 0.96), _rechteck(1.215, 0.715), 0.235).pop()
		k.mat(GUMMI, 0.06, 0.85).push(Vector3(0, 2.025, z))
		k.frame(_rechteck(1.31, 0.81), _rechteck(1.20, 0.70), 0.26).pop()
		_box(k, METALL, Vector3(0, 1.585, z - 0.055),
			Vector3(1.52, 0.10, 0.32), 0.018)
		for s: float in [-1.0, 1.0]:
			for yy: float in [1.61, 2.44]:
				_schraube(k, Vector3(s * 0.67, yy, z + 0.102), Vector3.BACK, 0.031)
			_box(k, GRAU, Vector3(s * (w * 0.25 + 0.42), 1.61, z + 0.085),
				Vector3(w * 0.5 - 1.07, 1.91, 0.085), 0.025)
		k.pop()

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.push(Vector3(sx * 2.185, 0, sz * 2.685),
				Vector3(0, 45.0 * sx * sz, 0))
			_box(k, STAHL, Vector3(0, 1.73, 0), Vector3(0.65, 2.64, 0.22), 0.035)
			_box(k, GRAU, Vector3(0, 1.74, sz * 0.108),
				Vector3(0.43, 2.22, 0.085), 0.018)
			for yy: float in [0.74, 2.69]:
				_box(k, ORANGE if yy < 1.0 else METALL, Vector3(0, yy, sz * 0.11),
					Vector3(0.54, 0.15, 0.12), 0.018)
			k.pop()

	var dach := PackedVector2Array([
		Vector2(-2.05, -2.94), Vector2(2.05, -2.94),
		Vector2(2.44, -2.55), Vector2(2.44, 2.55),
		Vector2(2.05, 2.94), Vector2(-2.05, 2.94),
		Vector2(-2.44, 2.55), Vector2(-2.44, -2.55)
	])
	k.mat(STAHL, 0.45, 0.57).push(Vector3(0, 2.985, 0), Vector3(90, 0, 0))
	k.extrude(dach, 0.21, 0.029).pop()
	k.mat(CREME, 0.29, 0.57).push(Vector3(0, 3.095, 0), Vector3(90, 0, 0))
	k.extrude(dach, 0.135, 0.028).pop()
	for x: float in [-1.79, -0.61, 0.61, 1.79]:
		_box(k, STAHL, Vector3(x, 3.152, 0), Vector3(0.115, 0.096, 5.39), 0.013)
	for z: float in [-2.54, 2.54]:
		_box(k, METALL, Vector3(0, 3.135, z), Vector3(4.18, 0.116, 0.16), 0.016)

	# Werkbaenke mit Sockelruecksprung, Schubladen und eingelassenen Griffen.
	for i: int in 2:
		k.push(Vector3.ZERO, Vector3(0, 0 if i == 0 else -90, 0))
		var z := 2.39 if i == 0 else 1.89
		var l := 3.63 if i == 0 else 3.93
		var versatz := 0.0 if i == 0 else -0.32
		_box(k, DUNKEL, Vector3(versatz, 0.65, z + 0.075),
			Vector3(l - 0.12, 0.22, 0.57), 0.019)
		_box(k, GRAU, Vector3(versatz, 0.925, z),
			Vector3(l, 0.48, 0.71), 0.024)
		_box(k, HELL, Vector3(versatz, 1.215, z - 0.025),
			Vector3(l + 0.08, 0.13, 0.81), 0.025)
		_box(k, STAHL, Vector3(versatz, 1.178, z - 0.41),
			Vector3(l + 0.08, 0.105, 0.075), 0.013)
		for j: int in 5:
			var x := versatz + (j - 2) * (l / 5.0)
			for q: int in 2:
				var y := 0.818 + q * 0.212
				_box(k, CREME if j % 2 == 0 else Color("c4c6b8"),
					Vector3(x, y, z - 0.365), Vector3(l / 5.0 - 0.031, 0.195, 0.08), 0.012)
				_box(k, DUNKEL, Vector3(x, y + 0.027, z - 0.414),
					Vector3(0.24, 0.066, 0.075), 0.012)
		k.pop()

	# Abzug mit dicker, schraeger Blechhaube und zwei Filterkassetten.
	k.push(Vector3(-1.27, 0, 2.315))
	var haube := PackedVector2Array([
		Vector2(-0.565, 1.965), Vector2(0.565, 1.965),
		Vector2(0.565, 2.125), Vector2(0.305, 2.48),
		Vector2(-0.305, 2.48), Vector2(-0.565, 2.125)
	])
	k.mat(STAHL, 0.46, 0.56).extrude(haube, 0.80, 0.024)
	_box(k, GRAU, Vector3(0, 2.675, 0.095), Vector3(0.55, 0.49, 0.47), 0.036)
	_box(k, DUNKEL, Vector3(0, 1.965, 0), Vector3(1.01, 0.092, 0.67), 0.017)
	for i: int in 7:
		_box(k, METALL, Vector3(-0.42 + i * 0.14, 1.915, 0),
			Vector3(0.078, 0.064, 0.61), 0.009)
	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(s * 0.522, 1.63, 0.30), Vector3(0.085, 0.73, 0.17), 0.013)
	_box(k, OCKER, Vector3(0, 2.06, -0.401), Vector3(0.70, 0.095, 0.065), 0.012)
	k.pop()

	# Doppelarmatur und Versorgungskanaele.
	for s: float in [-1.0, 1.0]:
		_stab(k, BLAU if s < 0 else ROT, Vector3(1.17 + s * 0.13, 1.24, 2.56),
			Vector3(1.17 + s * 0.13, 1.41, 2.56), 0.048)
		_stab(k, METALL, Vector3(1.17 + s * 0.13, 1.38, 2.56),
			Vector3(1.17, 1.38, 2.56), 0.037)
	_schlauch(k, METALL, PackedVector3Array([
		Vector3(1.17, 1.36, 2.56), Vector3(1.17, 1.56, 2.56),
		Vector3(1.17, 1.64, 2.415), Vector3(1.17, 1.60, 2.26),
		Vector3(1.17, 1.52, 2.26)
	]), 0.035)
	for z: float in [-1.77, -0.54, 0.69, 1.75]:
		_lampe(k, Vector3(0, 2.835, z), 2.36)


# ---------------------------------------------------------------------------
# Verschlussdeckel
# ---------------------------------------------------------------------------

static func _kappe(k: MeshKit) -> void:
	# Die Dichtseite liegt bei Z = -0.20. Der Mittelpunkt ihrer Kontur
	# liegt in X und Y exakt auf der Modellachse.
	k.push(Vector3.ZERO, Vector3(90, 0, 0), Vector3(1.0, 1.0, 1.10))
	k.mat(GUMMI, 0.04, 0.88)
	k.lathe(PackedVector2Array([
		Vector2(0.77, -0.20), Vector2(0.94, -0.20),
		Vector2(0.965, -0.175), Vector2(0.965, -0.115),
		Vector2(0.77, -0.115), Vector2(0.77, -0.20)
	]), 40)
	k.mat(STAHL, 0.61, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.175), Vector2(0.93, -0.175),
		Vector2(0.985, -0.14), Vector2(1.0, -0.095),
		Vector2(1.0, -0.045), Vector2(0.965, -0.012),
		Vector2(0.84, -0.012), Vector2(0.81, 0.015),
		Vector2(0.0, 0.015)
	]), 40)
	k.mat(CREME, 0.32, 0.62)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.065), Vector2(0.825, -0.065),
		Vector2(0.84, -0.01), Vector2(0.815, 0.025),
		Vector2(0.745, 0.048), Vector2(0.0, 0.048)
	]), 40)
	k.mat(DUNKEL, 0.54, 0.54).push(Vector3(0, 0.035, 0))
	k.torus(0.775, 0.037, 40, 8).pop()
	k.mat(OCKER, 0.35, 0.63).push(Vector3(0, -0.006, 0))
	k.torus(0.905, 0.035, 40, 6).pop()
	k.pop()

	# Umlaufende Spannpratzen und eingelassene Sechskantkoepfe.
	for i: int in 16:
		var a := TAU * i / 16.0
		var v := Vector2.from_angle(a)
		var p := Vector3(v.x * 0.895, v.y * 0.9845, 0.0)
		k.push(p, Vector3(0, 0, rad_to_deg(a)))
		_box(k, ROST if i == 11 else STAHL, Vector3.ZERO,
			Vector3(0.158, 0.125, 0.105), 0.019)
		k.mat(METALL, 0.76, 0.41).push(Vector3(0, 0, 0.056), Vector3(90, 0, 0))
		k.cyl(0.044, 0.063, 6, 0.005).pop()
		k.pop()

	# Vier versteifende, flach auslaufende Pressrippen.
	for i: int in 4:
		var a := 45.0 + i * 90.0
		k.push(Vector3.ZERO, Vector3(0, 0, a))
		var rippe := PackedVector2Array([
			Vector2(0.16, -0.075), Vector2(0.65, -0.055),
			Vector2(0.72, -0.03), Vector2(0.72, 0.03),
			Vector2(0.65, 0.055), Vector2(0.16, 0.075)
		])
		k.mat(GRAU, 0.38, 0.60).push(Vector3(0, 0, 0.053))
		k.extrude(rippe, 0.085, 0.012).pop()
		k.pop()

	_warnband(k, Vector3(0, 0.655, 0.063), 0.91, 0.157, 5)
	_warnband(k, Vector3(0, -0.655, 0.063), 0.91, 0.157, 5)

	# Zentralverschluss, Spindel, Handrad und abgewinkelter Kurbelknauf.
	k.mat(DUNKEL, 0.63, 0.48).push(Vector3(0, 0, 0.066), Vector3(90, 0, 0))
	k.cyl(0.235, 0.12, 24, 0.018).pop()
	k.mat(METALL, 0.72, 0.42).push(Vector3(0, 0, 0.121), Vector3(90, 0, 0))
	k.cyl(0.145, 0.115, 12, 0.012).pop()
	k.mat(ORANGE, 0.44, 0.52).push(Vector3(0, 0, 0.154), Vector3(90, 0, 0))
	k.torus(0.358, 0.046, 32, 8).pop()

	for i: int in 5:
		var a := TAU * i / 5.0 + 0.18
		var v := Vector3(cos(a), sin(a), 0)
		_stab(k, ORANGE, Vector3(0, 0, 0.137) + v * 0.09,
			Vector3(0, 0, 0.154) + v * 0.359, 0.037, 8)

	k.mat(DUNKEL, 0.56, 0.56).push(Vector3(0, 0, 0.155), Vector3(90, 0, 0))
	k.cyl(0.096, 0.09, 8, 0.009).pop()
	for i: int in 6:
		var a := TAU * i / 6.0
		_schraube(k, Vector3(0.185 * cos(a), 0.185 * sin(a), 0.122),
			Vector3.BACK, 0.029)

	# Zwei schwere, seitliche Verriegelungen.
	for s: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(s * 0.614, 0, 0.071),
			Vector3(0.28, 0.21, 0.10), 0.023)
		_stab(k, ROST if s < 0 else METALL, Vector3(s * 0.62, -0.155, 0.107),
			Vector3(s * 0.62, 0.155, 0.107), 0.052, 10)
		_box(k, ORANGE, Vector3(s * 0.61, 0.016, 0.12),
			Vector3(0.195, 0.083, 0.092), 0.015)

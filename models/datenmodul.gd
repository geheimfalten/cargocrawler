extends RefCounted

# Alle Bauteile sind in Millimetern bemasst.
# -Z ist die Griffseite, +Z die Steckseite.
const EISEN := Color("394548")
const STAHL := Color("657579")
const BLANK := Color("aeb4aa")
const ZINN := Color("c6c6b5")
const MESSING := Color("bc9553")
const GOLD := Color("e2bc70")
const GUMMI := Color("252d2e")
const SCHWARZ := Color("11191b")
const TINTE := Color("263638")
const CREME := Color("e5d9b8")
const PAPIER := Color("e9debd")
const LACK := Color("477069")
const LACK_DUNKEL := Color("304e4c")
const ORANGE := Color("d87936")
const ROST := Color("91492f")
const KOHLE := Color("382d26")
const GLAS := Color("153b31")
const PHOSPHOR := Color("79b98c")
const F := Vector3.FORWARD
const Z := Vector3.BACK
const U := Vector3.UP
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return [
		"dm_ausleihe",
		"dm_grundriss",
		"dm_licht",
		"dm_funkbuch",
		"dm_schneider",
		"dm_duesen",
		"dm_pack",
		"dm_scanner",
		"dm_leser"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"dm_ausleihe": _ausleihe(k)
		"dm_grundriss": _grundriss(k)
		"dm_licht": _licht(k)
		"dm_funkbuch": _funkbuch(k)
		"dm_schneider": _schneider(k)
		"dm_duesen": _duesen(k)
		"dm_pack": _pack(k)
		"dm_scanner": _scanner(k)
		"dm_leser": _leser(k)
	k.pop()
	if id == "dm_leser":
		return k
	return k.recenter()


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase: float = 1.0, metall: float = 0.12, rau: float = 0.62) -> void:
	k.mat(c, metall, rau).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n: int = 12, fase: float = 0.5) -> void:
	k.mat(c, 0.62, 0.43).push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _schrift(k: MeshKit, p: Vector3, s: String, h: float, c: Color = CREME) -> void:
	k.mat(c, 0.02, 0.77).push(p, Vector3(0, 180, 0))
	k.label(s, h)
	k.pop()


# Lokale XY-Ebene auf der Oberseite. Die Schrift steht vom Griff aus richtig.
static func _oben(k: MeshKit, p: Vector3) -> void:
	k.push_x(Transform3D(Basis(-X, Z, U), p))


static func _strich(k: MeshKit, c: Color, a: Vector2, b: Vector2, breite: float = 1.8, tiefe: float = 1.3, hoehe: float = 0.5) -> void:
	var d := b - a
	var m := (a + b) * 0.5
	k.push(Vector3(m.x, m.y, hoehe), Vector3(0, 0, rad_to_deg(d.angle())))
	_b(k, c, Vector3.ZERO, Vector3(d.length() + breite * 0.35, breite, tiefe), 0.0, 0.06, 0.72)
	k.pop()


static func _linie(k: MeshKit, c: Color, punkte: PackedVector2Array, breite: float = 1.8, hoehe: float = 0.5) -> void:
	for i: int in range(punkte.size() - 1):
		_strich(k, c, punkte[i], punkte[i + 1], breite, 1.3, hoehe)


static func _bogen(k: MeshKit, c: Color, mitte: Vector2, radius: float, start: float, ende: float, seg: int = 8, breite: float = 1.8) -> void:
	var punkte := PackedVector3Array()
	for i: int in range(seg + 1):
		var winkel := deg_to_rad(lerpf(start, ende, float(i) / float(seg)))
		var p := mitte + Vector2.from_angle(winkel) * radius
		punkte.push_back(Vector3(p.x, p.y, 0.35))
	k.mat(c, 0.06, 0.69).tube(punkte, breite * 0.5, 5, true)


static func _kasten(k: MeshKit, c: Color, p: Vector2, w: float, h: float, rand: float = 1.8) -> void:
	k.mat(c, 0.08, 0.72).push(Vector3(p.x, p.y, 0.5))
	k.frame(
		MeshKit.round_rect(w, h, 1.5, 1),
		MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, 0.7, 1),
		1.3
	)
	k.pop()


# Zwei massive Schalen mit einer schmalen, umlaufenden Zwischenlage.
# Die seitlichen Schienen lassen die Fuehrungsnut in der Mitte frei.
# Der Griff belegt genau die vorderen 45 mm.
static func _kassette(k: MeshKit, farbe: Color, dunkel: Color, papier: Color, akzent: Color, kurz: String, zeile1: String, zeile2: String, nummer: int) -> void:
	_b(k, dunkel, Vector3(0, -7.3, -5), Vector3(116, 13.4, 146), 2.2)
	_b(k, GUMMI, Vector3(0, 0, -5), Vector3(114, 3.2, 144), 0.9)
	_b(k, farbe, Vector3(0, 7.1, -5), Vector3(116, 12.2, 146), 2.1)

	# Die Unterseite ist zwischen den vier Schraubensitzen zurueckgesetzt.
	_b(k, dunkel, Vector3(0, -14.2, 14), Vector3(89, 2.0, 89), 0.8)
	for s: float in [-1.0, 1.0]:
		_b(k, farbe, Vector3(s * 57.4, 7.5, 16), Vector3(5.2, 10.5, 105), 1.2)
		_b(k, dunkel, Vector3(s * 57.4, -7.8, 16), Vector3(5.2, 10.8, 105), 1.2)
		_b(k, EISEN, Vector3(s * 57.8, -0.2, 17), Vector3(1.6, 3.5, 100), 0.3)

	# Griffruecken, seitliche Wangen und tiefe Querrillen.
	_b(k, dunkel, Vector3(0, -0.3, -56.5), Vector3(119, 29.4, 43), 3.2)
	for s: float in [-1.0, 1.0]:
		_b(k, farbe, Vector3(55.8 * s, 0, -57.5), Vector3(8.4, 31.6, 44), 2.6)
	for i: int in range(4):
		var z := -71.5 + float(i) * 10.0
		_b(k, farbe, Vector3(0, 14.7, z), Vector3(108, 4.6, 6.4), 1.6)
		_b(k, dunkel, Vector3(0, -14.9, z), Vector3(108, 4.2, 6.4), 1.4)

	# Das Stirnschild bleibt nach dem Einstecken vollstaendig sichtbar.
	_b(k, EISEN, Vector3(0, 0, -77.4), Vector3(98, 25, 4.0), 1.5, 0.46)
	_b(k, akzent, Vector3(0, 0, -78.7), Vector3(87, 20, 1.6), 0.65)
	_schrift(k, Vector3(0, 0, -80), kurz, 12.0, TINTE if akzent.get_luminance() > 0.32 else CREME)
	for s: float in [-1.0, 1.0]:
		_c(k, ZINN, Vector3(46.5 * s, 0, -79.0), F, 1.7, 1.6, 8, 0.2)

	# Rahmen und Boden der eingelassenen Papiermulde, lichte Weite 95 x 75.
	_oben(k, Vector3(0, 13.9, 12.5))
	k.mat(farbe, 0.13, 0.57)
	k.frame(
		MeshKit.round_rect(108, 87, 5, 2),
		MeshKit.round_rect(95, 75, 2.5, 2),
		4.2
	)
	k.pop()
	_b(k, dunkel, Vector3(0, 13.25, 12.5), Vector3(95, 1.3, 75), 0.5)
	_b(k, papier, Vector3(0, 13.9, 12.5), Vector3(93.8, 1.0, 73.8), 0.35, 0.0, 0.91)

	_oben(k, Vector3(0, 14.4, 12.5))
	_b(k, akzent, Vector3(-41.5, 0, 0.25), Vector3(5.5, 66, 0.9), 0.0, 0.02, 0.8)
	_b(k, akzent, Vector3(3, -7.5, 0.25), Vector3(77, 1.1, 0.9), 0.0, 0.02, 0.8)
	k.mat(TINTE, 0.0, 0.85)
	var text_y := -16.3 if zeile2 != "" else -21.2
	k.push(Vector3(3, text_y, 0.65)).label(zeile1, 8.0).pop()
	if zeile2 != "":
		k.push(Vector3(3, -28, 0.65)).label(zeile2, 7.6).pop()
	# Der Zeichensatz des Baukastens hat kein U mit Umlaut.
	if nummer == 6:
		var u_x := 3.0 - 6.0 * 8.0 / 7.0
		for s: float in [-1.0, 1.0]:
			_b(k, TINTE, Vector3(u_x + s * 1.8, text_y + 5.7, 0.3), Vector3(1.5, 1.5, 0.9), 0.0)

	# Kleine eingelegte Kennziffer am oberen Rand des Papiers.
	_b(k, akzent, Vector3(34, 27, 0.25), Vector3(14, 11, 0.9), 0.0)
	k.mat(CREME if akzent.get_luminance() < 0.32 else TINTE, 0.0, 0.76)
	k.push(Vector3(34, 27, 1.25)).label("0" + str(nummer), 5.6).pop()
	k.pop()

	_kontakte(k, farbe, dunkel)
	_schrauben(k)


static func _kontakte(k: MeshKit, farbe: Color, dunkel: Color) -> void:
	# Zurueckgesetzter Isolator zwischen zwei vorstehenden Schutzlippen.
	_b(k, GUMMI, Vector3(0, 0, 69.5), Vector3(108, 20, 9), 1.1)
	_b(k, farbe, Vector3(0, 11.6, 72.5), Vector3(113, 6.8, 15), 1.5)
	_b(k, dunkel, Vector3(0, -11.8, 72.5), Vector3(113, 6.4, 15), 1.5)
	for s: float in [-1.0, 1.0]:
		_b(k, dunkel, Vector3(s * 54.5, 0, 72.5), Vector3(7, 24, 15), 1.3)

	for gruppe: int in range(4):
		var mitte := -37.5 + 25.0 * float(gruppe)
		for j: int in range(3):
			var x := mitte + (float(j) - 1.0) * 7.0
			_b(k, GOLD, Vector3(x, 0, 74.4), Vector3(4.5, 13, 2.0), 0.55, 0.92, 0.27)
			_b(k, MESSING, Vector3(x, -5.3, 75.3), Vector3(3.1, 2.2, 1.2), 0.0, 0.83, 0.4)
	for x: float in [-25.0, 0.0, 25.0]:
		_b(k, dunkel, Vector3(x, 0, 75.5), Vector3(3.4, 20.0, 9), 0.85)


static func _schrauben(k: MeshKit) -> void:
	for x: float in [-48.0, 48.0]:
		for z: float in [-29.0, 56.0]:
			_c(k, EISEN, Vector3(x, -14.0, z), -U, 4.5, 2.1, 10, 0.3)
			_c(k, BLANK, Vector3(x, -15.5, z), -U, 3.2, 1.8, 10, 0.35)
			k.push(Vector3(x, -16.4, z), Vector3(0, x + z, 0))
			_b(k, GUMMI, Vector3.ZERO, Vector3(4.3, 0.8, 0.85), 0.0)
			k.pop()


# Der Stift ist mit der Schnur an der Griffwange befestigt.
# Seine gesamte Laenge liegt vor dem spaeteren Schachtmund.
static func _ausleihe(k: MeshKit) -> void:
	var c := Color("d4c6a2")
	var d := Color("9b8e70")
	var a := Color("a74e36")
	_kassette(k, c, d, Color("eee3bf"), a, "LISTE", "WERKSTATT", "AUSLEIHE", 1)

	_oben(k, Vector3(0, 14.4, 12.5))
	_kasten(k, TINTE, Vector2(0, 13), 29, 32, 2.1)
	_b(k, a, Vector3(0, 28.5, 0.55), Vector3(15, 5, 1.4), 0.5)
	for i: int in range(3):
		var y := 20.0 - float(i) * 8.0
		_strich(k, TINTE, Vector2(-4, y), Vector2(10, y), 1.6)
		_linie(k, a, PackedVector2Array([
			Vector2(-11, y), Vector2(-9, y - 2), Vector2(-6, y + 2)
		]), 1.5)
	k.pop()

	# Abgegriffener sechskantiger Lackstift mit Holzspitze und Graphit.
	_b(k, d, Vector3(59.3, 1.5, -68), Vector3(4, 11, 10), 1.2)
	_c(k, MESSING, Vector3(61, 1.5, -68), X, 3.7, 3, 10, 0.4)
	k.mat(Color("d4a039"), 0.05, 0.72)
	k.push_dir(Vector3(63.1, -1.0, -57), Z).cyl(3.8, 27, 6, 0.35).pop()
	k.mat(Color("cba678"), 0.0, 0.85)
	k.push_dir(Vector3(63.1, -1.0, -40.5), Z).cyl(3.75, 6.6, 6, 0.0, 1.05).pop()
	k.mat(EISEN, 0.1, 0.78)
	k.push_dir(Vector3(63.1, -1.0, -36.3), Z).cyl(1.1, 2.2, 6, 0.0, 0.35).pop()
	_c(k, BLANK, Vector3(63.1, -1.0, -69.5), Z, 3.95, 4.6, 8, 0.35)
	k.mat(Color("ac6650"), 0.0, 0.9)
	k.push_dir(Vector3(63.1, -1, -73), Z).cyl(3.55, 3.5, 8, 0.45).pop()

	k.mat(Color("8e7753"), 0.0, 0.94)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(60.5, 3.2, -68),
		Vector3(63.6, 5.1, -71),
		Vector3(67.1, 3.8, -74),
		Vector3(68.0, -0.4, -71),
		Vector3(66.3, -3.4, -68),
		Vector3(63.2, -4.1, -67),
		Vector3(60.1, -2.0, -65)
	]), 2), 1.05, 6, true)
	k.push_dir(Vector3(63.1, -1, -66.5), Z).torus(3.8, 0.85, 10, 5).pop()


# Die drei Raumgruppen und ihre Gaenge sind einzeln erhaben gepraegt.
static func _grundriss(k: MeshKit) -> void:
	var c := Color("7191a2")
	var d := Color("425e70")
	var a := Color("30576a")
	_kassette(k, c, d, Color("d6ded4"), a, "PLAN", "GRUNDRISS", "", 2)

	_oben(k, Vector3(0, 14.4, 12.5))
	_kasten(k, a, Vector2(-17, 21), 19, 15, 2)
	_kasten(k, a, Vector2(9, 23), 17, 12, 2)
	_kasten(k, a, Vector2(16, 3), 23, 12, 2)
	_kasten(k, a, Vector2(-15, 2), 14, 10, 1.8)
	_linie(k, a, PackedVector2Array([
		Vector2(-8, 20), Vector2(-3, 20), Vector2(-3, 23), Vector2(1, 23)
	]), 2.1)
	_linie(k, a, PackedVector2Array([
		Vector2(9, 17.5), Vector2(9, 12), Vector2(16, 12), Vector2(16, 8)
	]), 2.1)
	_strich(k, a, Vector2(-9, 2), Vector2(5, 2), 2.1)
	_strich(k, a, Vector2(-17, 7), Vector2(-17, 14), 2.1)
	_b(k, ORANGE, Vector3(-17, 21, 0.6), Vector3(5, 5, 1.5), 0.4)
	k.pop()

	# Nachtraeglich ersetzte Fuehrungsleiste.
	_b(k, BLANK, Vector3(-58.6, 7.4, 24), Vector3(2.8, 7.5, 49), 0.7, 0.76)
	for z: float in [5.0, 43.0]:
		_c(k, EISEN, Vector3(-59.4, 7.4, z), -X, 1.6, 1.2, 8, 0.15)


static func _licht(k: MeshKit) -> void:
	var c := Color("dfb337")
	var d := Color("997326")
	var a := Color("9c5524")
	_kassette(k, c, d, Color("eee1b6"), a, "LICHT", "LAMPEN", "STOLLEN", 3)

	_oben(k, Vector3(0, 14.4, 12.5))
	_bogen(k, TINTE, Vector2(0, 17), 10.5, -43, 223, 13, 2.2)
	_linie(k, TINTE, PackedVector2Array([
		Vector2(-7.7, 9.8), Vector2(-5, 6), Vector2(-5, 2),
		Vector2(5, 2), Vector2(5, 6), Vector2(7.7, 9.8)
	]), 2.0)
	_strich(k, TINTE, Vector2(-4, -1), Vector2(4, -1), 2.2)
	_linie(k, a, PackedVector2Array([
		Vector2(-3, 5), Vector2(-5, 16), Vector2(0, 12),
		Vector2(5, 16), Vector2(3, 5)
	]), 1.6)
	for winkel: float in [0.0, 45.0, 90.0, 135.0, 180.0]:
		var v := Vector2.from_angle(deg_to_rad(winkel))
		_strich(k, a, Vector2(0, 17) + v * 13.5, Vector2(0, 17) + v * 17.0, 1.7)
	k.pop()

	# Eingesunkene, dunkel verglaste Schmelzstelle an der Griffkante.
	k.mat(Color("694329"), 0.07, 0.39)
	k.push(Vector3(54.5, 12.9, -69), Vector3(0, -12, 0))
	k.ellipsoid(Vector3(5.3, 3.4, 8.5), 9, 5)
	k.pop()
	k.mat(Color("8e5425"), 0.05, 0.45)
	k.push(Vector3(57.1, 7.9, -73.3))
	k.ellipsoid(Vector3(2.85, 6.0, 4.9), 8, 5)
	k.pop()
	k.mat(KOHLE, 0.03, 0.68)
	k.tube(PackedVector3Array([
		Vector3(48, 15.6, -72),
		Vector3(52, 16, -69),
		Vector3(55.1, 14.6, -65),
		Vector3(58.3, 11, -63),
		Vector3(59.0, 7, -65)
	]), 0.95, 5, true)


# Das Band umschliesst beide Schalen und liegt auf den Fuehrungen auf.
static func _band(k: MeshKit, z: float, breite: float, c: Color, schloss: bool) -> void:
	_b(k, c, Vector3(0, 14.5, z), Vector3(118, 3.5, breite), 0.65, 0.02, 0.8)
	_b(k, c, Vector3(0, -14.9, z), Vector3(118, 3.4, breite), 0.65, 0.02, 0.8)
	for s: float in [-1.0, 1.0]:
		_b(k, c, Vector3(s * 58.9, -0.2, z), Vector3(2.2, 31.7, breite), 0.55, 0.02, 0.8)
	if schloss:
		_b(k, c, Vector3(47, 14.8, z), Vector3(11, 4.3, breite + 2.2), 0.7)
		_b(k, EISEN, Vector3(47, 16.3, z), Vector3(5, 1.3, breite - 0.8), 0.25)


static func _funkbuch(k: MeshKit) -> void:
	var c := Color("335a43")
	var d := Color("233c32")
	var a := Color("37674d")
	_kassette(k, c, d, Color("d7d0ac"), a, "FUNK", "FUNKBUCH", "", 4)

	_oben(k, Vector3(0, 14.4, 12.5))
	_linie(k, TINTE, PackedVector2Array([
		Vector2(-9, -2), Vector2(0, 22), Vector2(9, -2)
	]), 2.3)
	_strich(k, TINTE, Vector2(-11, -2), Vector2(11, -2), 2.3)
	_strich(k, TINTE, Vector2(-5, 8), Vector2(5, 8), 1.8)
	_strich(k, TINTE, Vector2(-6, 1), Vector2(4, 11), 1.5)
	_strich(k, TINTE, Vector2(6, 1), Vector2(-4, 11), 1.5)
	_bogen(k, a, Vector2(0, 22), 6.5, 18, 162, 8, 2)
	_bogen(k, a, Vector2(0, 22), 11.5, 18, 162, 10, 2)
	k.mat(a, 0.15, 0.62).push_dir(Vector3(0, 22, 0.6), Z).cyl(2.6, 1.5, 10, 0.3).pop()
	k.pop()

	_band(k, 57.5, 11, Color("202827"), false)
	_b(k, Color("333a34"), Vector3(-26, 16.1, 57.5), Vector3(27, 1.3, 10), 0.35, 0.02, 0.74)
	_b(k, Color("393f35"), Vector3(-12.4, 16.15, 58), Vector3(3.5, 1.4, 8), 0.3)


static func _duesenbild(k: MeshKit, c: Color, strahl: bool) -> void:
	k.mat(c, 0.1, 0.64).push(Vector3(0, 0, 0.55))
	k.extrude(PackedVector2Array([
		Vector2(-10, 30), Vector2(10, 30), Vector2(10, 24),
		Vector2(6, 21), Vector2(6, 14), Vector2(10, 10),
		Vector2(-10, 10), Vector2(-6, 14), Vector2(-6, 21),
		Vector2(-10, 24)
	]), 1.5, 0.25)
	k.pop()
	_b(k, CREME, Vector3(0, 23.5, 1.45), Vector3(15, 1.5, 0.8), 0.0)
	_b(k, CREME, Vector3(0, 14, 1.45), Vector3(10, 1.5, 0.8), 0.0)
	if strahl:
		_strich(k, ORANGE, Vector2(0, 10), Vector2(0, -4), 3.2)
		_strich(k, c, Vector2(-9, -3), Vector2(-3, 1), 1.7)
		_strich(k, c, Vector2(9, -3), Vector2(3, 1), 1.7)
	else:
		for i: int in range(3):
			var x := (float(i) - 1.0) * 5.5
			_strich(k, c, Vector2(x, 7.5), Vector2(x * 1.7, -3.5), 2.2)


static func _schneider(k: MeshKit) -> void:
	var c := Color("dc7332")
	var d := Color("914526")
	var a := Color("8c3d27")
	_kassette(k, c, d, Color("e3d3ad"), a, "STRAHL", "SCHNEIDKOPF", "PFLEGE", 5)

	_oben(k, Vector3(0, 14.4, 12.5))
	_duesenbild(k, TINTE, true)
	k.pop()

	# Mehrere ineinander verlaufende Brandstellen auf der rechten Wange.
	for i: int in range(4):
		var z := -24.0 + float(i) * 10.0
		var h := 3.5 + float((i * 3) % 4)
		k.mat(KOHLE if i != 2 else Color("603723"), 0.04, 0.84)
		k.push(Vector3(58.4, 7.6, z), Vector3(13.0 * float(i), 0, 0))
		k.ellipsoid(Vector3(1.55, h, 7.2), 8, 5)
		k.pop()
	k.mat(Color("4a3123"), 0.02, 0.81)
	k.tube(PackedVector3Array([
		Vector3(53, 13.0, -29),
		Vector3(55, 13.3, -25),
		Vector3(57.5, 12.4, -21),
		Vector3(58.4, 11.4, -13),
		Vector3(58.7, 10.8, -8)
	]), 1.0, 6, true)


static func _duesen(k: MeshKit) -> void:
	var c := Color("82b9c8")
	var d := Color("477d8c")
	var a := Color("346b80")
	_kassette(k, c, d, Color("dce5d8"), a, "SCHUB", "DUSEN", "EINSTELLEN", 6)

	_oben(k, Vector3(0, 14.4, 12.5))
	_duesenbild(k, a, false)
	k.pop()

	_band(k, -30.5, 4.5, Color("c7bc95"), true)
	_band(k, 57.5, 4.5, Color("b8ad89"), true)


static func _pack(k: MeshKit) -> void:
	var c := Color("aa7b4c")
	var d := Color("755137")
	var a := Color("75452e")
	_kassette(k, c, d, Color("ddc294"), a, "PACKEN", "RICHTIG", "PACKEN", 7)

	_oben(k, Vector3(0, 14.4, 12.5))
	_kasten(k, a, Vector2(0, 12), 27, 28, 2.2)
	_kasten(k, a, Vector2(0, 28), 12, 6, 1.6)
	_kasten(k, TINTE, Vector2(0, 7), 18, 11, 1.7)
	_strich(k, a, Vector2(-12, 18), Vector2(12, 18), 2.2)
	for s: float in [-1.0, 1.0]:
		_strich(k, TINTE, Vector2(s * 7, 21), Vector2(s * 7, 15), 2.2)
		_kasten(k, a, Vector2(s * 16, 7), 6, 13, 1.6)
	k.pop()

	# Nur die linke Haelfte des alten Aufklebers haftet noch.
	_oben(k, Vector3(24, 13.4, 60.5))
	k.mat(Color("d7bd80"), 0.0, 0.92)
	k.extrude(PackedVector2Array([
		Vector2(-21, -5), Vector2(2, -5), Vector2(5, -3.5),
		Vector2(1, -2), Vector2(6, 0), Vector2(2, 1.5),
		Vector2(4, 3.5), Vector2(-1, 5), Vector2(-21, 5)
	]), 1.6, 0.15)
	_b(k, ROST, Vector3(-16, 0, 0.95), Vector3(3.5, 8, 0.8), 0.0)
	_b(k, a, Vector3(-7.5, 1.6, 0.95), Vector3(8, 1.25, 0.8), 0.0)
	_b(k, a, Vector3(-9, -1.5, 0.95), Vector3(5, 1.25, 0.8), 0.0)
	k.pop()


static func _scanner(k: MeshKit) -> void:
	var c := Color("827b91")
	var d := Color("514c63")
	var a := Color("57496d")
	_kassette(k, c, d, Color("dcd6c7"), a, "ECHO", "ECHOLOT", "TABELLEN", 8)

	_oben(k, Vector3(0, 14.4, 12.5))
	_kasten(k, TINTE, Vector2(-3, 2), 25, 10, 2)
	_b(k, a, Vector3(-3, 2, 0.55), Vector3(6, 4, 1.4), 0.4)
	for i: int in range(3):
		_bogen(k, a, Vector2(-3, 7), 8.0 + 6.7 * float(i), 29, 151, 9, 2.1)
	k.pop()

	# Dunkles Sichtfenster mit einem verzweigten Sprung neben dem Papier.
	_oben(k, Vector3(-52.3, 15.8, 13))
	k.mat(EISEN, 0.52, 0.45)
	k.frame(MeshKit.round_rect(9.8, 40, 2, 2), MeshKit.round_rect(6.6, 35, 1.2, 2), 2.2)
	_b(k, Color("344955"), Vector3(0, 0, 0.1), Vector3(7.2, 36, 1.6), 0.55, 0.2, 0.23)
	_linie(k, SCHWARZ, PackedVector2Array([
		Vector2(-2.8, 13), Vector2(0.7, 7), Vector2(-1.3, 2),
		Vector2(1.6, -4), Vector2(-1.2, -10), Vector2(1.5, -16)
	]), 0.75, 1.05)
	_linie(k, Color("94a6aa"), PackedVector2Array([
		Vector2(-1.2, 2), Vector2(1.4, 3.5), Vector2(3, 7)
	]), 0.65, 1.0)
	k.pop()


# -----------------------------------------------------------------------------
# Wandleser. Der Rueckenkasten traegt die Schachtwaende und die rechte Tafel.
# Der freie Einschubraum beginnt bei -100 und endet an der Rueckwand bei +30.
# -----------------------------------------------------------------------------

static func _leser(k: MeshKit) -> void:
	# Rueckwand und geschlossener Installationsraum hinter den Schaechten.
	_b(k, LACK_DUNKEL, Vector3(0, 0, 65), Vector3(754, 566, 70), 4, 0.48)
	_b(k, LACK, Vector3(0, 270, -21), Vector3(756, 38, 118), 4, 0.42)
	_b(k, LACK_DUNKEL, Vector3(0, -270, -21), Vector3(756, 38, 118), 4, 0.42)
	_b(k, LACK, Vector3(-365, 0, -23), Vector3(26, 518, 124), 3, 0.42)
	_b(k, LACK, Vector3(365, 0, -23), Vector3(26, 518, 124), 3, 0.42)

	# Senkrechte Stege und Querriegel lassen acht durchgehende Oeffnungen.
	# Die Innenflaechen der Stege liegen exakt an den Schachtgrenzen.
	_b(k, EISEN, Vector3(-346.5, 0, -26), Vector3(11, 430, 116), 0, 0.5)
	_b(k, EISEN, Vector3(-180, 0, -26), Vector3(58, 430, 116), 0, 0.5)
	_b(k, EISEN, Vector3(8.5, 0, -26), Vector3(55, 430, 116), 0, 0.5)
	for x: float in [-275.0, -85.0]:
		for y: float in [-110.0, 0.0, 110.0]:
			_b(k, EISEN, Vector3(x, y, -26), Vector3(132, 64, 116), 0, 0.5)
		_b(k, EISEN, Vector3(x, 202, -26), Vector3(132, 28, 116), 0, 0.5)
		_b(k, EISEN, Vector3(x, -202, -26), Vector3(132, 28, 116), 0, 0.5)

	# Kopf- und Fussblech verbinden die Stege mit dem Schrank.
	_b(k, LACK, Vector3(-159, 235, -28), Vector3(388, 46, 120), 3, 0.46)
	_b(k, LACK, Vector3(-159, -235, -28), Vector3(388, 46, 120), 3, 0.46)
	for x: float in [-275.0, -85.0]:
		for y: float in [165.0, 55.0, -55.0, -165.0]:
			_schacht(k, x, y)
		_schild(k, Vector3(x, 250, -90), 151, 35, "BASIS" if x < -200.0 else "WERKZEUG", 17.0)

	# Separate, mehrfach verschraubte Bedientafel.
	_b(k, LACK_DUNKEL, Vector3(193, 0, -7), Vector3(326, 510, 86), 5, 0.45)
	_b(k, LACK, Vector3(208, 122, -50), Vector3(326, 260, 18), 5, 0.45)
	_b(k, Color("807e69"), Vector3(208, -135, -49), Vector3(326, 247, 21), 4, 0.54)
	_b(k, EISEN, Vector3(40, 0, -57), Vector3(12, 510, 18), 2, 0.58)

	_bildschirm(k)
	_bedienung(k)
	_lueftung(k)
	_kabel(k)
	_laschen(k)
	_lackschaden(k)

	# Verschraubungen der beiden unterschiedlich alten Frontbleche.
	for x: float in [57.0, 359.0]:
		for y: float in [-242.0, -26.0, 13.0, 236.0]:
			_c(k, BLANK, Vector3(x, y, -61), F, 5.1, 6, 10, 0.65)
			k.push(Vector3(x, y, -64), Vector3(0, 0, x + y))
			_b(k, EISEN, Vector3.ZERO, Vector3(6.4, 1.2, 1.4), 0.0)
			k.pop()


static func _schild(k: MeshKit, p: Vector3, w: float, h: float, text: String, schrift: float) -> void:
	_b(k, EISEN, p, Vector3(w, h, 11), 2.5, 0.55)
	_b(k, CREME, p + F * 5.3, Vector3(w - 6, h - 5, 3.2), 1.1, 0.1, 0.72)
	_schrift(k, p + F * 7.6, text, schrift, TINTE)
	for s: float in [-1.0, 1.0]:
		_c(k, STAHL, p + Vector3(s * (w * 0.5 - 8), 0, -6.5), F, 2.2, 2.8, 8, 0.25)


static func _schacht(k: MeshKit, x: float, y: float) -> void:
	k.push(Vector3(x, y, 0))

	# Dunkler Boden des Schachts. Seine Vorderflaeche ist z = +30.
	_b(k, SCHWARZ, Vector3(0, 0, 34), Vector3(134, 48, 8), 0.8, 0.08, 0.87)

	# Geschlossene, gefaltete Blechlippe mit nach innen laufender Fase.
	# An der tiefsten Stelle bleiben 132 x 46 mm vollstaendig frei.
	_einfuehrung(k)

	# Fassung rechts neben dem Einschub. Der schwarze Einsatz leuchtet nicht.
	_c(k, EISEN, Vector3(82, 0, -86), F, 8.5, 10, 12, 1.0)
	k.mat(BLANK, 0.75, 0.39).push_dir(Vector3(82, 0, -92), F)
	k.lathe(PackedVector2Array([
		Vector2(6.9, -3), Vector2(7.3, -2),
		Vector2(7.3, 2), Vector2(6.4, 3),
		Vector2(6, 3), Vector2(6, -3), Vector2(6.9, -3)
	]), 12)
	k.pop()
	k.mat(SCHWARZ, 0.05, 0.53).push_dir(Vector3(82, 0, -92.2), F)
	k.cyl(6, 3.5, 12, 0.4)
	k.pop()

	# Kurze blanke Befestigungsstifte ausserhalb der Oeffnung.
	for s: float in [-1.0, 1.0]:
		_c(k, EISEN, Vector3(s * 70, 27.5, -97.8), F, 1.9, 3.6, 8, 0.2)
	k.pop()


# Vier geschlossene Trapezprofile. Die aeussere Stirnkante sitzt bei -100.
# Der lichte Querschnitt verjuengt sich von 140 x 54 auf 132 x 46.
static func _einfuehrung(k: MeshKit) -> void:
	k.mat(BLANK, 0.81, 0.34)
	var waagerecht := PackedVector2Array([
		Vector2(23, -83), Vector2(23, -92),
		Vector2(27, -100), Vector2(33, -100),
		Vector2(35, -98), Vector2(35, -82)
	])
	var senkrecht := PackedVector2Array([
		Vector2(66, -83), Vector2(66, -92),
		Vector2(70, -100), Vector2(74, -100),
		Vector2(76, -98), Vector2(76, -82)
	])
	for s: float in [-1.0, 1.0]:
		var basis_h := Basis(Vector3(0, s, 0), Z, Vector3(s, 0, 0))
		k.push_x(Transform3D(basis_h, Vector3.ZERO))
		k.extrude(waagerecht, 148, 0.55)
		k.pop()
		var basis_v := Basis(Vector3(s, 0, 0), Z, Vector3(0, -s, 0))
		k.push_x(Transform3D(basis_v, Vector3.ZERO))
		k.extrude(senkrecht, 54, 0.55)
		k.pop()


# Gewoelbtes, geschlossenes Glas mit sieben konzentrischen Konturen.
# Das Zentrum liegt bei -85, der Rand verschwindet in der Gummidichtung.
static func _roehre(k: MeshKit) -> void:
	var umriss := MeshKit.round_rect(240, 170, 23, 5)
	var n := umriss.size()
	var vorher := PackedInt32Array()
	k.mat(GLAS, 0.13, 0.22, 0.17)
	var mitte := k.vert(Vector3(0, 0, -85), F)
	for ring: int in range(1, 8):
		var t := float(ring) / 7.0
		var aktuell := PackedInt32Array()
		for q: Vector2 in umriss:
			var p := q * t
			var normal := Vector3(p.x * 0.0011, p.y * 0.0022, -1).normalized()
			aktuell.push_back(k.vert(Vector3(p.x, p.y, -85.0 + 8.0 * t * t), normal))
		for i: int in range(n):
			var j := (i + 1) % n
			if ring == 1:
				k.tri(mitte, aktuell[i], aktuell[j])
			else:
				k.quad(vorher[i], vorher[j], aktuell[j], aktuell[i])
		vorher = aktuell

	var hinten := k.vert(Vector3(0, 0, -52), Z)
	for i: int in range(n):
		var j := (i + 1) % n
		var a := umriss[i]
		var b := umriss[j]
		var normal := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		var v0 := k.vert(Vector3(a.x, a.y, -77), normal)
		var v1 := k.vert(Vector3(b.x, b.y, -77), normal)
		var v2 := k.vert(Vector3(b.x, b.y, -52), normal)
		var v3 := k.vert(Vector3(a.x, a.y, -52), normal)
		k.quad(v0, v1, v2, v3)
		var ha := k.vert(Vector3(a.x, a.y, -52), Z)
		var hb := k.vert(Vector3(b.x, b.y, -52), Z)
		k.tri(hinten, ha, hb)


# Kurze Phosphorstriche folgen der Kruemmung der Glasflaeche.
static func _bildzeile(k: MeshKit, x0: float, x1: float, y: float, hell: bool) -> void:
	var punkte := PackedVector3Array()
	for i: int in range(7):
		var x := lerpf(x0, x1, float(i) / 6.0)
		var t := maxf(absf(x) / 120.0, absf(y) / 85.0)
		punkte.push_back(Vector3(x, y, -85.35 + 8.0 * t * t))
	k.mat(PHOSPHOR if hell else Color("487f62"), 0.0, 0.48, 0.46 if hell else 0.28)
	k.tube(punkte, 1.05 if hell else 0.8, 5, true)


static func _bildschirm(k: MeshKit) -> void:
	k.push(Vector3(210, 90, 0))
	k.mat(EISEN, 0.48, 0.5).push(Vector3(0, 0, -67))
	k.frame(
		MeshKit.round_rect(286, 214, 27, 4),
		MeshKit.round_rect(247, 177, 24, 4),
		31
	)
	k.pop()
	k.mat(GUMMI, 0.04, 0.74).push(Vector3(0, 0, -73))
	k.frame(
		MeshKit.round_rect(258, 188, 25, 4),
		MeshKit.round_rect(235, 165, 21, 4),
		22
	)
	k.pop()
	_roehre(k)

	# Eine alte tabellarische Anzeige mit zwei kurzen Statusspalten.
	_bildzeile(k, -93, -32, 52, true)
	_bildzeile(k, -20, 37, 52, false)
	_bildzeile(k, 64, 89, 52, true)
	_bildzeile(k, -93, 92, 41, false)
	for i: int in range(5):
		var y := 25.0 - float(i) * 17.0
		_bildzeile(k, -89, -77, y, i == 2)
		_bildzeile(k, -65, -12.0 + float((i * 17) % 36), y, i == 2)
		_bildzeile(k, 45, 59.0 + float((i * 11) % 27), y, i == 2)
	_bildzeile(k, -89, -62, -60, true)
	k.pop()


static func _bedienung(k: MeshKit) -> void:
	# Drehknopf mit geriffeltem Bakelitmantel und heller Indexmarke.
	k.push(Vector3(115, -76, 0))
	_c(k, EISEN, Vector3(0, 0, -62), F, 40, 12, 24, 1.6)
	_c(k, BLANK, Vector3(0, 0, -69), F, 33, 6, 24, 0.7)
	k.mat(GUMMI, 0.06, 0.57).push_dir(Vector3(0, 0, -82), F)
	k.lathe(PackedVector2Array([
		Vector2(0, -13), Vector2(26, -13),
		Vector2(29, -10), Vector2(29, 9),
		Vector2(26, 13), Vector2(0, 13)
	]), 24)
	k.pop()
	for i: int in range(16):
		var winkel := float(i) * 22.5
		k.push(Vector3.ZERO, Vector3(0, 0, winkel))
		_b(k, Color("303b3b"), Vector3(0, 28.7, -82), Vector3(4, 3.5, 17), 0.8)
		k.pop()
	for i: int in range(11):
		var winkel := -125.0 + float(i) * 25.0
		k.push(Vector3.ZERO, Vector3(0, 0, winkel))
		_b(k, CREME, Vector3(0, 36, -68.3), Vector3(1.8, 5.0, 1.4), 0.0)
		k.pop()
	k.push(Vector3.ZERO, Vector3(0, 0, 32))
	_b(k, CREME, Vector3(0, 15, -95.3), Vector3(4.0, 19, 2.2), 0.7)
	k.pop()
	_c(k, STAHL, Vector3(0, 0, -95), F, 5.5, 3.2, 12, 0.5)
	k.pop()

	# Zwei robuste Kippschalter in Sechskantmuttern.
	for i: int in range(2):
		var x := 221.0 + float(i) * 77.0
		var s := 1.0 if i == 0 else -1.0
		_b(k, EISEN, Vector3(x, -75, -61), Vector3(49, 67, 11), 3.5, 0.54)
		_c(k, BLANK, Vector3(x, -75, -69), F, 16, 11, 6, 1.1)
		_c(k, GUMMI, Vector3(x, -75, -75), F, 11, 8, 12, 0.75)
		var a := Vector3(x, -75, -76)
		var b := Vector3(x, -75 + s * 12, -92)
		_c(k, ZINN, (a + b) * 0.5, b - a, 3.7, a.distance_to(b) + 2.0, 10, 0.55)
		k.mat(ORANGE if i == 0 else CREME, 0.04, 0.62)
		k.push_dir(b, b - a).ellipsoid(Vector3(6.3, 7.5, 6.3), 10, 6).pop()
		_b(k, CREME, Vector3(x, -49, -67), Vector3(13, 2.5, 1.8), 0.0)
		_b(k, GUMMI, Vector3(x, -101, -67), Vector3(13, 2.5, 1.8), 0.0)

	_schild(k, Vector3(209, -219, -66), 238, 42, "MODULLESER", 21.0)


static func _lueftung(k: MeshKit) -> void:
	# Dunkler Luftkasten mit einzeln abgekanteten Lamellen.
	_b(k, SCHWARZ, Vector3(208, -155, -61), Vector3(268, 65, 12), 4, 0.24, 0.85)
	k.mat(EISEN, 0.58, 0.49).push(Vector3(208, -155, -67))
	k.frame(
		MeshKit.round_rect(275, 72, 7, 2),
		MeshKit.round_rect(256, 55, 4, 2),
		13
	)
	k.pop()
	for i: int in range(6):
		var y := -177.5 + float(i) * 9.0
		k.push(Vector3(208, y, -70.5), Vector3(-24, 0, 0))
		_b(k, STAHL, Vector3.ZERO, Vector3(260, 4.2, 13), 0.8, 0.62)
		k.pop()
	for x: float in [137.0, 279.0]:
		_b(k, EISEN, Vector3(x, -155, -68.5), Vector3(6, 56, 9), 0.7, 0.56)


static func _kabel(k: MeshKit) -> void:
	# Verschraubung an der Unterkante, kurzer Bogen zur hinteren Tuelle.
	_c(k, EISEN, Vector3(248, -286, 3), -U, 19, 15, 12, 1.5)
	_c(k, BLANK, Vector3(248, -294, 3), -U, 16, 9, 6, 0.9)
	k.mat(GUMMI, 0.04, 0.78)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(248, -291, 3),
		Vector3(248, -300, 11),
		Vector3(248, -301, 30),
		Vector3(248, -298, 49),
		Vector3(248, -289, 65),
		Vector3(248, -278, 73)
	]), 3), 8, 10, true)
	_c(k, EISEN, Vector3(248, -282, 73), -U, 15, 15, 12, 1.0)
	_c(k, STAHL, Vector3(248, -289, 73), -U, 12.5, 6, 10, 0.7)


static func _laschen(k: MeshKit) -> void:
	# Alle Laschen liegen mit ihrer Rueckseite in der Montageebene z = 100.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var x := sx * 365.0
			var y := sy * 277.0
			_b(k, STAHL, Vector3(x, y, 89), Vector3(70, 66, 22), 6, 0.7)
			_b(k, LACK_DUNKEL, Vector3(sx * 358, sy * 265, 70), Vector3(40, 36, 29), 3, 0.5)
			var p := Vector3(sx * 384, sy * 293, 77)
			_c(k, EISEN, p, F, 12, 5, 14, 0.6)
			_c(k, BLANK, p + F * 5, F, 8.7, 8, 6, 1.0)
			_b(k, EISEN, p + F * 9, Vector3(10, 2.2, 1.5), 0.0)


static func _lackschaden(k: MeshKit) -> void:
	# Zwei groessere Ausbrueche im Lack und eine alte Reparatur am Sockel.
	k.mat(Color("888c7f"), 0.74, 0.52)
	k.push(Vector3(-330, -238, -88.3))
	k.extrude(PackedVector2Array([
		Vector2(-16, -7), Vector2(-10, -9), Vector2(-5, -6),
		Vector2(0, -8), Vector2(5, -4), Vector2(16, -3),
		Vector2(12, 1), Vector2(7, 2), Vector2(5, 6),
		Vector2(-3, 4), Vector2(-7, 7), Vector2(-13, 3)
	]), 1.9, 0.25)
	k.pop()
	k.mat(Color("986145"), 0.39, 0.83)
	k.push(Vector3(343, 218, -59.4))
	k.extrude(PackedVector2Array([
		Vector2(-11, 7), Vector2(-5, 10), Vector2(8, 7),
		Vector2(12, 2), Vector2(7, -2), Vector2(9, -8),
		Vector2(1, -6), Vector2(-3, -9), Vector2(-6, -2)
	]), 2, 0.3)
	k.pop()

	_b(k, Color("847762"), Vector3(-170, -237, -89), Vector3(103, 27, 8), 2, 0.52)
	for x: float in [-211.0, -129.0]:
		_c(k, BLANK, Vector3(x, -237, -93), F, 3.6, 4, 8, 0.4)
	_schrift(k, Vector3(-170, -237, -93.8), "08", 12, TINTE)

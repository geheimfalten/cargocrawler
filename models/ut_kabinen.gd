extends RefCounted

## Einmannkabinen und Werkzeug für kleine Arbeitsboote.
## Baumaße in Millimetern, Ausgabe in Metern.
## Ursprung Mitte Standfläche, Bedienseite -Z, Montagefläche +Z.
## Beschläge, Bleche, Glasschalen und Leitungen sind einzelne Körper.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b88136")
const ROT := Color("a53e30")
const GELB := Color("e0b324")
const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const NAHT := Color("777b78")
const GUMMI := Color("252a2c")
const SCHLAUCH := Color("30383b")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")
const CREME := Color("ded6b9")
const PAPIER := Color("e3dbc1")
const KLEBER := Color("b6ac8b")
const HOLZ := Color("986b43")
const HOLZHELL := Color("b58a57")
const POLSTER := Color("5b5144")
const GURT := Color("61574a")
const GLAS := Color("48656a")
const GLASALT := Color("506765")
const BILD := Color("122124")
const GRUEN := Color("3ad98a")
const WEISS := Color("fff0c8")
const BLAU := Color("42677d")
const SCHLAUCHROT := Color("8f3930")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_einmannkabine_a",
		"ut_einmannkabine_b",
		"ut_einmannkabine_offen",
		"ut_kabinendach_luke",
		"ut_werkzeugkiste_gross",
		"ut_werkzeugwagen",
		"ut_werkzeugausleger",
		"ut_ersatzteilrack",
		"ut_gasflaschenrack",
		"ut_kabelkanal_aussen",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_einmannkabine_a":
			_einmannkabine_a(k)
		"ut_einmannkabine_b":
			_einmannkabine_b(k)
		"ut_einmannkabine_offen":
			_einmannkabine_offen(k)
		"ut_kabinendach_luke":
			_kabinendach_luke(k)
		"ut_werkzeugkiste_gross":
			_werkzeugkiste_gross(k)
		"ut_werkzeugwagen":
			_werkzeugwagen(k)
		"ut_werkzeugausleger":
			_werkzeugausleger(k)
		"ut_ersatzteilrack":
			_ersatzteilrack(k)
		"ut_gasflaschenrack":
			_gasflaschenrack(k)
		"ut_kabelkanal_aussen":
			_kabelkanal_aussen(k)
		_:
			push_error("Unbekanntes Kabinenteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen und Werkstattbeschläge
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ, SCHLAUCHROT]:
		k.mat(c, 0.05, 0.78)
	elif c in [GLAS, GLASALT]:
		k.mat(c, 0.22, 0.17)
	elif c == BILD:
		k.mat(c, 0.14, 0.24)
	elif c == GRUEN:
		k.mat(c, 0.08, 0.38, 0.35)
	elif c == WEISS:
		k.mat(c, 0.05, 0.35, 0.85)
	else:
		k.mat(c, 0.08, 0.72)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase := 0.0, rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, c: Color,
	n := 12, fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 8
) -> void:
	if a.distance_squared_to(b) < 0.001:
		return

	_rad(k, (a + b) * 0.5, b - a, r, a.distance_to(b), c, n)


static func _holm(
	k: MeshKit, a: Vector3, b: Vector3,
	breite: float, tiefe: float, c: Color, fase := 0.0
) -> void:
	var d := b - a

	if d.length_squared() < 0.001:
		return

	_stoff(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(Vector3(breite, d.length(), tiefe), fase)
	k.pop()


static func _rohr(
	k: MeshKit, p: Vector3, achse: Vector3,
	aussen: float, innen: float, lang: float,
	c: Color, n := 12
) -> void:
	var h := lang * 0.5

	_stoff(k, c)
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(aussen, -h),
		Vector2(aussen, h),
		Vector2(innen, h),
		Vector2(innen, -h),
		Vector2(aussen, -h),
	]), n, 24.0)
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color,
	seg := 16, seiten := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, seg, seiten)
	k.pop()


static func _draht(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color, seiten := 7
) -> void:
	_stoff(k, c)
	k.tube(punkte, r, seiten, true)


static func _schlauch(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color = SCHLAUCH, sub := 3
) -> void:
	_draht(k, MeshKit.smooth_points(punkte, sub), r, c, 8)


static func _blech(
	k: MeshKit, p: Vector3, umriss: PackedVector2Array,
	tiefe: float, c: Color, fase := 0.0,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(umriss, tiefe, fase)
	k.pop()


static func _rahmen(
	k: MeshKit, p: Vector3,
	b: float, h: float, rand: float, tiefe: float,
	c: Color, rot := Vector3.ZERO
) -> void:
	var r := minf(rand * 0.7, minf(b, h) * 0.12)

	_stoff(k, c)
	k.push(p, rot)
	k.frame(
		MeshKit.round_rect(b, h, r + rand * 0.35, 2),
		MeshKit.round_rect(b - rand * 2, h - rand * 2, r, 2),
		tiefe
	)
	k.pop()


static func _schraube(
	k: MeshKit, p: Vector3, normal: Vector3,
	r := 9.0, c: Color = STAHL
) -> void:
	var n := normal.normalized()

	_rad(k, p + n, n, r * 1.32, 8, EISEN, 10)
	_rad(k, p + n * 5, n, r, 12, c, 6, 1)


static func _druck(
	k: MeshKit, p: Vector3, text: String,
	hoehe: float, tinte: Color = CREME,
	winkel := 0.0
) -> void:
	# Geschlossene Druckstriche aus dem Zeichensatz von MeshKit.
	var vorlage := MeshKit.new()
	vorlage.label(text, hoehe)

	var v: PackedVector3Array = vorlage.felder()[Mesh.ARRAY_VERTEX]

	_stoff(k, tinte)
	k.push(p, Vector3(0, 180, winkel))

	for i: int in range(0, v.size(), 4):
		var a := v[i]
		var b := v[i + 2]
		var mass := (b - a).abs()

		k.box(
			Vector3(mass.x * 0.97, mass.y, 3.0),
			0.0, (a + b) * 0.5
		)

	k.pop()


static func _schild(
	k: MeshKit, p: Vector3, text: String,
	hoehe: float, grund: Color = SCHWARZ
) -> void:
	var breit := float(text.length() * 6 - 1) * hoehe / 7.0

	_b(k, p, Vector3(breit + 16, hoehe + 12, 10), grund, 1.5)
	_druck(k, p + Vector3(0, 0, -5), text, hoehe)


static func _zettel(
	k: MeshKit, p: Vector3, text: String,
	winkel := -6.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))

	_b(k, Vector3.ZERO, Vector3(112, 82, 8), PAPIER, 1)
	_druck(k, Vector3(0, 8, -4), text, 19, DUNKEL, -3)

	for i: int in 2:
		_b(k, Vector3(-8, -13 - i * 10, -4),
			Vector3(63 - i * 12, 3, 3), BRAUN)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 37, 34, -4),
			Vector3(43, 16, 5), KLEBER, 0,
			Vector3(0, 0, s * 12))

	k.pop()


static func _raupe(
	k: MeshKit, a: Vector3, b: Vector3, r := 5.0
) -> void:
	var p := PackedVector3Array()
	var quer := MeshKit.basis_y(b - a).x

	for i: int in 9:
		var f := float(i) / 8.0
		p.push_back(a.lerp(b, f) + quer * sin(float(i) * 2.73) * r * 0.32)

	_draht(k, p, r, NAHT, 6)


static func _flicken(
	k: MeshKit, p: Vector3, b: float, h: float,
	c: Color = GRUND, winkel := -3.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))

	_blech(k, Vector3.ZERO, PackedVector2Array([
		Vector2(-b * 0.50, -h * 0.43),
		Vector2(b * 0.42, -h * 0.50),
		Vector2(b * 0.50, -h * 0.22),
		Vector2(b * 0.47, h * 0.43),
		Vector2(b * 0.12, h * 0.50),
		Vector2(-b * 0.50, h * 0.41),
	]), 12, c, 1)

	_raupe(k, Vector3(-b * 0.48, -h * 0.43, -5),
		Vector3(b * 0.40, -h * 0.49, -5), 4)

	_raupe(k, Vector3(-b * 0.48, h * 0.41, -5),
		Vector3(b * 0.12, h * 0.49, -5), 4)

	k.pop()


static func _warnband(
	k: MeshKit, p: Vector3,
	breite: float, hoehe: float, zahl: int
) -> void:
	_b(k, p, Vector3(breite, hoehe, 10), GELB, 1)

	var teil := breite / float(zahl)
	var schraeg := minf(teil * 0.28, hoehe * 0.58)

	for i: int in zahl:
		var x := -breite * 0.5 + float(i) * teil + 3.0

		_blech(k, p + Vector3(x, 0, -5), PackedVector2Array([
			Vector2(0, -hoehe * 0.46),
			Vector2(teil * 0.44, -hoehe * 0.46),
			Vector2(teil * 0.44 + schraeg, hoehe * 0.46),
			Vector2(schraeg, hoehe * 0.46),
		]), 4, SCHWARZ)


static func _griff(
	k: MeshKit, p: Vector3, breite: float,
	ausladung: float, r: float, c: Color,
	rot := Vector3.ZERO
) -> void:
	k.push(p, rot)

	var x := breite * 0.5

	_draht(k, PackedVector3Array([
		Vector3(-x, 0, 8),
		Vector3(-x, 0, -ausladung + r),
		Vector3(-x + r, 0, -ausladung),
		Vector3(x - r, 0, -ausladung),
		Vector3(x, 0, -ausladung + r),
		Vector3(x, 0, 8),
	]), r, c, 8)

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * x, 0, -2),
			Vector3.BACK, r * 1.55, 17, EISEN, 10)

	k.pop()


static func _kettenglied(
	k: MeshKit, p: Vector3,
	rot: Vector3, c: Color
) -> void:
	_stoff(k, c)
	k.push(p, rot)

	k.frame(
		MeshKit.round_rect(48, 29, 14, 2),
		MeshKit.round_rect(34, 15, 7, 2),
		8
	)

	k.pop()


# ---------------------------------------------------------------------------
# Sitz, Gurt und Instrumente
# ---------------------------------------------------------------------------

static func _sitz(k: MeshKit, p: Vector3, gurt: bool) -> void:
	k.push(p)

	_b(k, Vector3(0, 20, 0), Vector3(435, 40, 390), EISEN, 6)

	for x: float in [-145.0, 145.0]:
		_b(k, Vector3(x, 57, 0), Vector3(38, 59, 380), DUNKEL, 4)

	_rad(k, Vector3(0, 173, 0), Vector3.UP, 83, 257, STAHL, 12, 4)
	_rohr(k, Vector3(0, 145, 0), Vector3.UP,
		106, 77, 152, BRAUN, 12)

	_b(k, Vector3(0, 306, 0), Vector3(492, 52, 453), GRUND, 8)
	_b(k, Vector3(0, 357, -12), Vector3(505, 78, 455), POLSTER, 25)

	# Rückenlehne und zwei seitliche Verstärkungen.
	_b(k, Vector3(0, 656, 203), Vector3(478, 655, 73),
		POLSTER, 24, Vector3(7, 0, 0))

	for s: float in [-1.0, 1.0]:
		_holm(k, Vector3(s * 216, 302, 151),
			Vector3(s * 216, 965, 244), 35, 44, EISEN, 4)

		_rad(k, Vector3(s * 243, 339, 156),
			Vector3.RIGHT, 39, 43, STAHL, 10, 3)

		_b(k, Vector3(s * 249, 490, 47),
			Vector3(33, 248, 36), BRAUN, 4)

		_b(k, Vector3(s * 249, 611, 3),
			Vector3(66, 49, 290), GUMMI, 12)

	_b(k, Vector3(0, 1003, 249), Vector3(313, 143, 111),
		POLSTER, 25)

	# Klebebandreparatur am linken Sitzrand.
	_b(k, Vector3(-154, 395, -95),
		Vector3(56, 9, 197), KLEBER, 1, Vector3(0, 0, -2))

	_b(k, Vector3(-155, 367, -231),
		Vector3(55, 64, 10), KLEBER, 1)

	if gurt:
		# Zwei Schultergurte, zwei Beckengurte und Schrittgurt.
		for s: float in [-1.0, 1.0]:
			_holm(k, Vector3(s * 151, 953, 198),
				Vector3(s * 90, 660, 131), 53, 12, GURT)

			_holm(k, Vector3(s * 90, 670, 131),
				Vector3(s * 18, 425, -40), 53, 12, GURT)

			_holm(k, Vector3(s * 233, 399, 48),
				Vector3(s * 18, 425, -40), 48, 13, GURT)

			_b(k, Vector3(s * 112, 774, 157),
				Vector3(65, 53, 19), MESSING, 3,
				Vector3(7, 0, -s * 11))

		_holm(k, Vector3(0, 387, -213),
			Vector3(0, 425, -40), 46, 13, GURT)

		_rad(k, Vector3(0, 425, -40), Vector3.BACK,
			47, 28, EISEN, 12, 3)
		_rad(k, Vector3(0, 425, -56), Vector3.BACK,
			29, 16, ROT, 10, 2)

	k.pop()


static func _schirm(
	k: MeshKit, p: Vector3,
	b: float, h: float, art: int
) -> void:
	k.push(p)

	_b(k, Vector3(0, 0, 30), Vector3(b + 32, h + 32, 70),
		DUNKEL, 8)

	_rahmen(k, Vector3(0, 0, -7), b + 29, h + 29,
		19, 19, EISEN)

	_b(k, Vector3(0, 0, -10), Vector3(b, h, 14), BILD, 3)

	for i: int in 5:
		var y := (float(i) - 2.0) * h * 0.145
		var lang := b * (0.32 + 0.44 * absf(sin(float(i + art) * 1.37)))

		_b(k, Vector3(-b * 0.4 + lang * 0.5, y, -17),
			Vector3(lang, 3.5, 3), GRUEN)

	_b(k, Vector3(b * 0.38, -h * 0.36, -17),
		Vector3(13, 9, 4), GELB if art == 1 else GRUEN)

	k.pop()


static func _pult(k: MeshKit, p: Vector3, breit: float, klein: bool) -> void:
	# Das Bedienfeld schaut zum Sitz, also entlang +Z.
	k.push(p, Vector3(0, 180, 0))

	var h := 215.0 if klein else 275.0

	_b(k, Vector3(0, 0, 0), Vector3(breit, h, 145), BRAUN, 12)
	_b(k, Vector3(0, 0, -74), Vector3(breit - 28, h - 22, 14), LACK, 3)

	var w := breit * 0.245

	for i: int in 3:
		var x := float(i - 1) * breit * 0.305
		_schirm(k, Vector3(x, 30, -94), w,
			88.0 if klein else 125.0, i)

	for i: int in 9:
		var x := (float(i) - 4.0) * breit * 0.095
		var y := -h * 0.36

		_b(k, Vector3(x, y, -86),
			Vector3(33, 23, 18), SCHWARZ, 2)

		var t := 7.0 if i % 3 == 0 else -5.0

		_stab(k, Vector3(x, y, -89),
			Vector3(x, y + t, -113), 6, STAHL, 6)

		_rad(k, Vector3(x, y + t, -114), Vector3.BACK,
			9, 14, ROT if i == 7 else GUMMI, 8)

	k.pop()


static func _steuerhorn(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p)

	_rad(k, Vector3.ZERO, Vector3.UP, 61, 58, DUNKEL, 12, 3)
	_rad(k, Vector3(0, 37, 0), Vector3.UP, 46, 31, GUMMI, 10, 3)

	_stab(k, Vector3(0, 40, 0), Vector3(-s * 46, 212, -45),
		17, STAHL)

	_stab(k, Vector3(-s * 46, 197, -43),
		Vector3(-s * 64, 329, -27), 32, GUMMI, 10)

	_rad(k, Vector3(-s * 64, 326, -28), Vector3.UP,
		24, 21, ROT, 10, 2)

	_b(k, Vector3(-s * 48, 270, -53),
		Vector3(29, 55, 22), MESSING, 4)

	k.pop()


# ---------------------------------------------------------------------------
# Geschlossene Einmannkabine
# ---------------------------------------------------------------------------

static func _einmannkabine_a(k: MeshKit) -> void:
	# Bodenwanne und Unterzüge.
	_b(k, Vector3(0, 45, 0), Vector3(2000, 90, 2400), GRUND, 10)

	for x: float in [-829.0, 829.0]:
		_b(k, Vector3(x, 89, 0), Vector3(100, 28, 2300), EISEN, 3)

	# Vier Eckpfosten.
	for x: float in [-930.0, 930.0]:
		for z: float in [-1090.0, 1130.0]:
			_b(k, Vector3(x, 1110, z),
				Vector3(104, 2100, 112), LACK, 7)

	# Rückwand aus drei getrennten Blechen und zwei Stoßprofilen.
	for i: int in 3:
		var x := float(i - 1) * 620.0
		_b(k, Vector3(x, 1115, 1187),
			Vector3(626, 2080, 26), BRAUN if i == 1 else ROST, 2)

	for x: float in [-310.0, 310.0]:
		_b(k, Vector3(x, 1115, 1167),
			Vector3(60, 2085, 32), GRUND, 3)

	# Backbordwand mit eingelassenem Seitenfenster.
	_rahmen(k, Vector3(-969, 1134, 25),
		2220, 2080, 191, 30, LACK, Vector3(0, 90, 0))

	_b(k, Vector3(-966, 602, 25),
		Vector3(28, 1030, 2080), BRAUN, 3)

	_b(k, Vector3(-966, 1508, 25),
		Vector3(4, 823, 1870), GLASALT)

	_b(k, Vector3(-951, 1110, 25),
		Vector3(46, 53, 2140), EISEN, 3)

	for z: float in [-468.0, 481.0]:
		_b(k, Vector3(-950, 1510, z),
			Vector3(48, 859, 46), GRUND, 2)

	# Steuerbord. Schiebetür vor der seitlichen Einstiegsöffnung.
	_b(k, Vector3(953, 1110, -694),
		Vector3(38, 2050, 780), LACK, 4)

	_b(k, Vector3(953, 1110, 1007),
		Vector3(38, 2050, 248), ROST, 4)

	_b(k, Vector3(951, 2030, 290),
		Vector3(43, 236, 1240), BRAUN, 4)

	_b(k, Vector3(950, 142, 290),
		Vector3(45, 135, 1250), EISEN, 3)

	# Führungsschiene und untere Führung.
	_b(k, Vector3(976, 1932, 34),
		Vector3(48, 63, 2066), STAHL, 4)

	_b(k, Vector3(976, 204, 34),
		Vector3(48, 40, 2066), DUNKEL, 3)

	# Das Türblatt hat eine eigene geschlossene Fensterfassung.
	k.push(Vector3(980, 1058, 281), Vector3(0, -90, 0))

	_rahmen(k, Vector3.ZERO, 1210, 1742, 116, 22, LACK)

	_b(k, Vector3(0, -338, 0),
		Vector3(1000, 862, 17), GRUND, 2)

	_b(k, Vector3(0, 418, 0),
		Vector3(992, 689, 4), GLAS)

	_b(k, Vector3(0, 89, -4),
		Vector3(1050, 38, 27), EISEN, 2)

	_b(k, Vector3(408, -254, 5),
		Vector3(79, 366, 26), BRAUN, 3)

	k.pop()

	for z: float in [-120.0, 685.0]:
		_rad(k, Vector3(980, 1918, z),
			Vector3.RIGHT, 41, 36, EISEN, 12, 2)

	# Frontwand und Winkelprofile um das große Fenster.
	_b(k, Vector3(0, 517, -1113),
		Vector3(1870, 882, 34), LACK, 5)

	_b(k, Vector3(0, 2052, -1112),
		Vector3(1890, 165, 33), BRAUN, 4)

	_rahmen(k, Vector3(0, 1460, -1126),
		1860, 1140, 74, 34, GRUND)

	_rahmen(k, Vector3(0, 1460, -1100),
		1790, 1068, 31, 72, STAHL)

	_b(k, Vector3(0, 1460, -1110),
		Vector3(1748, 1026, 4), GLAS)

	_b(k, Vector3(0, 1460, -1141),
		Vector3(39, 1055, 40), EISEN, 2)

	# Regenkante und verbogene rechte Tropfnase.
	_b(k, Vector3(0, 2087, -1144),
		Vector3(1950, 16, 112), ROST, 2)

	_b(k, Vector3(-194, 2068, -1193),
		Vector3(1550, 43, 14), LACK, 1)

	_b(k, Vector3(765, 2060, -1190),
		Vector3(370, 39, 14), GRUND, 1,
		Vector3(0, 0, -3))

	# Dach mit gesonderter Kante.
	_b(k, Vector3(0, 2168, 23),
		Vector3(1990, 64, 2340), BRAUN, 8)

	_b(k, Vector3(0, 2140, -1120),
		Vector3(1960, 48, 75), LACK, 4)

	# Innenausbau.
	_sitz(k, Vector3(0, 82, 365), true)

	for x: float in [-435.0, 435.0]:
		_b(k, Vector3(x, 465, -680),
			Vector3(80, 775, 82), DUNKEL, 5)

	_b(k, Vector3(0, 812, -668),
		Vector3(1270, 60, 376), GRUND, 6)

	_pult(k, Vector3(0, 946, -754), 1230, false)

	# Innenliegende Türgriffe und Griff neben dem Instrumentenblock.
	for z: float in [-348.0, 908.0]:
		_griff(k, Vector3(935, 1170, z),
			333, 71, 16, GELB, Vector3(0, 90, 90))

	_griff(k, Vector3(-960, 817, -666),
		340, 75, 15, STAHL, Vector3(0, -90, 90))

	# Deckenlampe mit einzelnem Drahtkorb.
	_b(k, Vector3(0, 2114, 103),
		Vector3(476, 55, 164), DUNKEL, 7)

	_b(k, Vector3(0, 2083, 103),
		Vector3(423, 20, 125), WEISS, 5)

	for x: float in [-181.0, -91.0, 0.0, 91.0, 181.0]:
		_draht(k, PackedVector3Array([
			Vector3(x, 2100, 31),
			Vector3(x, 2061, 31),
			Vector3(x, 2061, 175),
			Vector3(x, 2100, 175),
		]), 5, STAHL, 6)

	# Rohrförmiger Flaschenhalter an der Innenwand.
	_b(k, Vector3(-916, 677, 610),
		Vector3(87, 292, 168), GRUND, 3)

	_rohr(k, Vector3(-824, 699, 610),
		Vector3.UP, 72, 62, 161, EISEN, 14)

	_rad(k, Vector3(-824, 622, 610),
		Vector3.UP, 70, 14, STAHL, 14)

	_b(k, Vector3(-869, 698, 610),
		Vector3(74, 28, 132), BRAUN, 2)

	# Außenreparaturen.
	_flicken(k, Vector3(-522, 521, -1134), 373, 242, GRUND, 5)
	_flicken(k, Vector3(609, 328, -1134), 279, 181, ROST, -7)

	_warnband(k, Vector3(0, 169, -1134), 833, 64, 10)
	_schild(k, Vector3(235, 703, -1134), "HBS-17", 48)

	for x: float in [-836.0, 836.0]:
		for y: float in [940.0, 1980.0]:
			_schraube(k, Vector3(x, y, -1143), Vector3.FORWARD, 13)


# ---------------------------------------------------------------------------
# Blasenkanzel
# ---------------------------------------------------------------------------

## Ein geschlossenes, facettiertes Glasfeld zwischen zwei Kuppelrippen.
## Außen- und Innenseite liegen vier Millimeter auseinander.
static func _glasfeld(
	k: MeshKit, a: float, b: float, nummer: int
) -> void:
	var radien: Array[Vector2] = [
		Vector2(844, 1040),
		Vector2(855, 1050),
		Vector2(827, 1000),
		Vector2(745, 875),
		Vector2(576, 669),
		Vector2(305, 347),
		Vector2(128, 146),
	]

	var hoehen: Array[float] = [
		484.0, 907.0, 1270.0, 1560.0, 1770.0, 1915.0, 1960.0
	]

	var p := PackedVector3Array()
	var innen := PackedVector3Array()

	for i: int in hoehen.size():
		var r := radien[i]

		for j: int in 4:
			var w := lerpf(a, b, float(j) / 3.0)
			var n := Vector3(cos(w), 0, sin(w)).normalized()

			var ort := Vector3(r.x * cos(w), hoehen[i], r.y * sin(w))
			var steigung := float(i) / float(hoehen.size() - 1)
			var normal := n.lerp(Vector3.UP, steigung * 0.85).normalized()

			p.push_back(ort)
			innen.push_back(ort - normal * 4.0)

	_stoff(k, GLASALT if nummer in [2, 5] else GLAS)

	for i: int in hoehen.size() - 1:
		for j: int in 3:
			var q := i * 4 + j
			var n := (
				(p[q + 4] - p[q]).cross(p[q + 1] - p[q])
			).normalized()

			if n.dot(p[q] - Vector3(0, 485, 0)) < 0.0:
				n = -n

			k.quad(
				k.vert(p[q], n),
				k.vert(p[q + 1], n),
				k.vert(p[q + 5], n),
				k.vert(p[q + 4], n)
			)

			k.quad(
				k.vert(innen[q], -n),
				k.vert(innen[q + 4], -n),
				k.vert(innen[q + 5], -n),
				k.vert(innen[q + 1], -n)
			)

		for j: int in [0, 3]:
			var q := i * 4 + j
			var w := a if j == 0 else b
			var n := Vector3(-sin(w), 0, cos(w))

			if j == 0:
				n = -n

			k.quad(
				k.vert(p[q], n),
				k.vert(innen[q], n),
				k.vert(innen[q + 4], n),
				k.vert(p[q + 4], n)
			)

	for i: int in [0, hoehen.size() - 1]:
		var n := Vector3.DOWN if i == 0 else Vector3.UP

		for j: int in 3:
			var q := i * 4 + j
			k.quad(
				k.vert(p[q], n),
				k.vert(p[q + 1], n),
				k.vert(innen[q + 1], n),
				k.vert(innen[q], n)
			)

	# Dunkle Bruchkante auf dem vorderen Feld.
	if nummer == 6:
		var riss := PackedVector3Array([
			p[4],
			p[4].lerp(p[9], 0.42),
			p[8].lerp(p[9], 0.67),
			p[9].lerp(p[13], 0.43),
			p[13],
			p[13].lerp(p[14], 0.46),
		])

		_draht(k, riss, 3.5, DUNKEL, 5)

		_draht(k, PackedVector3Array([
			riss[2],
			p[9].lerp(p[10], 0.25),
			p[9].lerp(p[14], 0.38),
		]), 2.8, SCHWARZ, 5)


static func _einmannkabine_b(k: MeshKit) -> void:
	# Bodenrahmen mit rechteckigem Einstieg vor dem Sitz.
	_rahmen(k, Vector3(0, 30, 0), 1800, 2200,
		142, 60, GRUND, Vector3(90, 0, 0))

	_b(k, Vector3(0, 47, 384),
		Vector3(1550, 34, 1220), BRAUN, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 568, 47, -591),
			Vector3(411, 34, 767), ROST, 3)

	_b(k, Vector3(0, 47, -942),
		Vector3(798, 34, 115), EISEN, 3)

	_rahmen(k, Vector3(0, 68, -550),
		790, 729, 48, 31, STAHL, Vector3(90, 0, 0))

	# Scharnier und zwei Griffmulden neben der offenen Bodenluke.
	_rad(k, Vector3(-376, 82, -555),
		Vector3.BACK, 24, 619, MESSING, 12, 2)

	_griff(k, Vector3(423, 67, -551),
		276, 54, 13, GELB, Vector3(90, 90, 0))

	# Achteckiger, hohler Sockel.
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var b := TAU * float(i + 1) / 8.0

		var p := Vector3(844 * cos(a), 265, 1040 * sin(a))
		var q := Vector3(844 * cos(b), 265, 1040 * sin(b))
		var d := q - p
		var winkel := -rad_to_deg(atan2(d.z, d.x))

		_b(k, (p + q) * 0.5,
			Vector3(d.length() + 19, 451, 24),
			LACK if i % 3 else GRUND, 3, Vector3(0, winkel, 0))

		_b(k, (p + q) * 0.5 + Vector3.UP * 211,
			Vector3(d.length() + 26, 54, 57),
			EISEN, 3, Vector3(0, winkel, 0))

		_b(k, (p + q) * 0.5 - Vector3.UP * 194,
			Vector3(d.length() + 21, 44, 58),
			BRAUN, 3, Vector3(0, winkel, 0))

		_glasfeld(k, a, b, i)

		# Kuppelrippen folgen den gemeinsamen Feldkanten.
		var versatz := 0.0

		if i == 5:
			versatz = 17.0

		var rippe := PackedVector3Array([
			Vector3(844 * cos(a), 464, 1040 * sin(a)),
			Vector3(855 * cos(a), 907, 1050 * sin(a)),
			Vector3(827 * cos(a) + versatz, 1270, 1000 * sin(a)),
			Vector3(745 * cos(a), 1560, 875 * sin(a)),
			Vector3(576 * cos(a), 1770, 669 * sin(a)),
			Vector3(305 * cos(a), 1915, 347 * sin(a)),
			Vector3(128 * cos(a), 1960, 146 * sin(a)),
		])

		_draht(k, rippe, 24, ROST if i == 5 else BRAUN, 8)

		_rad(k, rippe[0], Vector3.UP, 34, 66, STAHL, 10, 2)

	# Zentraler Abschluss der acht Rippen.
	_rad(k, Vector3(0, 1954, 0), Vector3.UP,
		187, 52, EISEN, 16, 4)

	_rad(k, Vector3(0, 1982, 0), Vector3.UP,
		146, 36, LACK, 16, 4)

	_sitz(k, Vector3(0, 63, 201), true)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 402, 320, 81),
			Vector3(137, 532, 174), GRUND, 7)

		_b(k, Vector3(s * 402, 591, 81),
			Vector3(211, 37, 275), BRAUN, 5)

		_steuerhorn(k, Vector3(s * 402, 615, 32), s)

	# Kurze Instrumentenbrücke über dem Einstieg.
	for s: float in [-1.0, 1.0]:
		_holm(k, Vector3(s * 542, 87, -733),
			Vector3(s * 416, 716, -726), 46, 55, EISEN, 3)

	_b(k, Vector3(0, 700, -727),
		Vector3(929, 76, 195), BRAUN, 6)

	_pult(k, Vector3(0, 815, -732), 820, true)

	# Kabelkanal und reparierter Sockel.
	_flicken(k, Vector3(280, 278, -940), 214, 138, GRUND, 3)

	_schlauch_dummy(k)


static func _schlauch_dummy(k: MeshKit) -> void:
	# Geschützter Kabelstrang unter der Instrumentenbrücke.
	for i: int in 3:
		var x := -425.0 + float(i) * 18.0

		_schlauch(k, PackedVector3Array([
			Vector3(x, 714, -700),
			Vector3(x - 65, 521, -684),
			Vector3(x - 98, 287, -664),
			Vector3(x - 110, 93, -655),
			Vector3(x - 110, 56, -655),
		]), 11, SCHLAUCH if i != 1 else KUPFER, 2)


# ---------------------------------------------------------------------------
# Offene Schlepperkabine
# ---------------------------------------------------------------------------

static func _einmannkabine_offen(k: MeshKit) -> void:
	_b(k, Vector3(0, 35, 0),
		Vector3(1600, 70, 1800), GRUND, 8)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 666, 85, 0),
			Vector3(118, 49, 1720), BRAUN, 4)

		# Vorderes und hinteres Käfigrohr.
		for z: float in [-810.0, 810.0]:
			_rad(k, Vector3(s * 710, 93, z),
				Vector3.UP, 76, 69, EISEN, 12, 4)

			_rohr(k, Vector3(s * 710, 1020, z),
				Vector3.UP, 44, 35, 1890,
				LACK if z < 0.0 else ROST, 12)

			_rohr(k, Vector3(s * 710, 1935, z),
				Vector3.UP, 56, 38, 96, STAHL, 12)

		_rohr(k, Vector3(s * 710, 1957, 0),
			Vector3.BACK, 43, 34, 1705, BRAUN, 12)

		# Seitlich hochgezogene Rammschutzstreben.
		_stab(k, Vector3(s * 710, 141, 795),
			Vector3(s * 710, 672, 266), 27, GRUND)

		_stab(k, Vector3(s * 710, 662, 274),
			Vector3(s * 710, 672, -812), 27, LACK)

		_stab(k, Vector3(s * 710, 670, -812),
			Vector3(s * 710, 134, -805), 22, EISEN)

		_b(k, Vector3(s * 705, 395, -645),
			Vector3(24, 479, 322), ROST, 3)

	# Zwei Dachquerrohre.
	for z: float in [-810.0, 810.0]:
		_rohr(k, Vector3(0, 1948, z),
			Vector3.RIGHT, 43, 34, 1475, LACK, 12)

	# Einzelne Dachstäbe.
	for i: int in 13:
		var x := -648.0 + float(i) * 108.0

		_stab(k, Vector3(x, 1954, -815),
			Vector3(x, 1954, 815), 10,
			EISEN if i != 5 else ROST, 6)

	for i: int in 9:
		var z := -696.0 + float(i) * 174

		_stab(k, Vector3(-715, 1965, z),
			Vector3(715, 1965, z), 9, STAHL, 6)

	# Rückseitige Kreuzstrebe mit ausgewechselter Lasche.
	_stab(k, Vector3(-707, 200, 812),
		Vector3(705, 1795, 812), 29, BRAUN)

	_stab(k, Vector3(703, 200, 786),
		Vector3(-709, 1795, 786), 26, ROST)

	_b(k, Vector3(0, 996, 784),
		Vector3(172, 201, 37), GRUND, 6,
		Vector3(0, 0, -11))

	# Windabweiser und flache Blechkante vor dem Pult.
	_blech(k, Vector3(0, 0, -830), PackedVector2Array([
		Vector2(-699, 115),
		Vector2(699, 115),
		Vector2(706, 799),
		Vector2(532, 914),
		Vector2(-475, 931),
		Vector2(-701, 821),
	]), 24, LACK, 4)

	_b(k, Vector3(0, 882, -854),
		Vector3(1380, 95, 78), BRAUN, 4,
		Vector3(-7, 0, 0))

	_warnband(k, Vector3(0, 260, -846), 684, 67, 9)
	_schild(k, Vector3(-363, 570, -846), "TKM-9", 43)

	# Maschendraht zwischen den vorderen Pfosten.
	_rahmen(k, Vector3(0, 1392, -807),
		1412, 905, 42, 37, EISEN)

	for i: int in 17:
		var x := -656.0 + float(i) * 82.0
		var knick := 14.0 if i == 3 else 0.0

		_draht(k, PackedVector3Array([
			Vector3(x, 964, -811),
			Vector3(x + knick, 1361, -811),
			Vector3(x, 1818, -811),
		]), 5, STAHL, 5)

	for i: int in 11:
		var y := 988.0 + float(i) * 80.0
		_stab(k, Vector3(-683, y, -805),
			Vector3(683, y, -805), 5, EISEN, 5)

	_sitz(k, Vector3(0, 66, 281), true)

	# Klappbarer Instrumententräger am rechten Drehbolzen.
	_b(k, Vector3(605, 642, -453), Vector3(205, 87, 125), ROST, 7)

	_rad(k, Vector3(558, 701, -452),
		Vector3.UP, 54, 153, MESSING, 14, 3)

	_b(k, Vector3(176, 755, -465),
		Vector3(835, 54, 74), EISEN, 4)

	_pult(k, Vector3(0, 856, -481), 919, true)

	_steuerhorn(k, Vector3(-249, 610, 191), -1.0)


# ---------------------------------------------------------------------------
# Runde Dachluke
# ---------------------------------------------------------------------------

static func _kabinendach_luke(k: MeshKit) -> void:
	# Hohlring und getrennte Dichtlippe.
	_rohr(k, Vector3(0, 26, 0), Vector3.UP,
		450, 354, 52, ROST, 32)

	_rohr(k, Vector3(0, 53, 0), Vector3.UP,
		407, 363, 43, EISEN, 28)

	_ring(k, Vector3(0, 72, 0), Vector3.UP,
		382, 13, GUMMI, 28, 8)

	# Die Deckelscheibe liegt an einer Seite höher.
	k.push(Vector3(0, 92, 0), Vector3(0, 0, 1.8))

	_rad(k, Vector3.ZERO, Vector3.UP, 408, 29, LACK, 28, 5)
	_rohr(k, Vector3(0, 19, 0), Vector3.UP,
		393, 368, 24, BRAUN, 28)

	for i: int in 8:
		var a := TAU * float(i) / 8.0

		k.push(Vector3.ZERO, Vector3(0, rad_to_deg(a), 0))
		_b(k, Vector3(212, 19, 0), Vector3(312, 22, 23), GRUND, 2)
		k.pop()

	_rad(k, Vector3(0, 36, 0), Vector3.UP, 94, 58, EISEN, 16, 4)
	_rad(k, Vector3(0, 82, 0), Vector3.UP, 33, 83, MESSING, 12, 2)

	# Handrad mit fünf einzeln eingesetzten Speichen.
	_ring(k, Vector3(0, 119, 0), Vector3.UP,
		170, 15, STAHL, 24, 8)

	for i: int in 5:
		var a := TAU * float(i) / 5.0

		_stab(k, Vector3(0, 119, 0),
			Vector3(cos(a) * 173, 119, sin(a) * 173),
			11, EISEN, 8)

	_rad(k, Vector3(0, 124, 0), Vector3.UP, 47, 31, GRUND, 8, 2)

	k.pop()

	# Vertikaler Schließknauf als höchster Punkt.
	_rad(k, Vector3(0, 228, 0), Vector3.UP, 24, 44, MESSING, 8, 2)

	# Hinteres Scharnier mit zwei Lagerböcken.
	for x: float in [-113.0, 113.0]:
		_b(k, Vector3(x, 62, 375),
			Vector3(102, 99, 99), BRAUN, 6)

		_rad(k, Vector3(x, 105, 376),
			Vector3.RIGHT, 42, 109, EISEN, 12, 3)

	_rad(k, Vector3(0, 105, 376),
		Vector3.RIGHT, 23, 368, STAHL, 14, 2)

	_b(k, Vector3(0, 106, 336),
		Vector3(118, 33, 107), GRUND, 3)

	# Zwei Knebel. Der rechte sitzt schief im Anschlag.
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 320, 86, -182),
			Vector3.UP, 25, 117, STAHL, 10, 2)

		_b(k, Vector3(s * 316, 139, -185),
			Vector3(117, 27, 38), GELB, 4,
			Vector3(0, 17 if s > 0 else -38, 0))

		if s > 0:
			_b(k, Vector3(350, 119, -198),
				Vector3(55, 53, 47), ROST, 4,
				Vector3(0, 13, -12))

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		_schraube(k, Vector3(cos(a) * 427, 49, sin(a) * 427),
			Vector3.UP, 11)


# ---------------------------------------------------------------------------
# Einzelwerkzeuge
# ---------------------------------------------------------------------------

static func _schluessel(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p, Vector3(0, winkel, 0))

	_b(k, Vector3.ZERO, Vector3(201, 19, 31), STAHL, 4)

	_rohr(k, Vector3(-109, 0, 0), Vector3.UP,
		33, 19, 21, STAHL, 12)

	_blech(k, Vector3(92, 0, 0), PackedVector2Array([
		Vector2(-22, -15),
		Vector2(5, -34),
		Vector2(40, -29),
		Vector2(54, -13),
		Vector2(20, -14),
		Vector2(9, 3),
		Vector2(22, 19),
		Vector2(54, 17),
		Vector2(37, 34),
		Vector2(0, 31),
		Vector2(-22, 13),
	]), 21, ALU, 1, Vector3(90, 0, 0))

	k.pop()


static func _hammer(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p, Vector3(0, winkel, 0))

	_b(k, Vector3(-17, 0, 0), Vector3(283, 32, 32), HOLZHELL, 6)
	_b(k, Vector3(-102, 0, 0), Vector3(116, 43, 41), GUMMI, 5)
	_b(k, Vector3(123, 0, 2), Vector3(57, 55, 157), EISEN, 5)

	_rad(k, Vector3(123, 0, -75), Vector3.BACK,
		36, 31, STAHL, 10, 2)

	_b(k, Vector3(123, 0, 84), Vector3(42, 32, 52),
		DUNKEL, 4, Vector3(0, 0, 8))

	k.pop()


static func _zange(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p, Vector3(0, winkel, 0))

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(-117, s * 5, s * 44),
			Vector3(10, s * 5, -s * 7), 12, EISEN)

		_stab(k, Vector3(-124, s * 5, s * 46),
			Vector3(-43, s * 5, s * 18), 17,
			ROT if s > 0 else GUMMI)

		_stab(k, Vector3(0, s * 5, 0),
			Vector3(63, s * 5, -s * 23), 12, STAHL)

		_stab(k, Vector3(58, s * 5, -s * 23),
			Vector3(101, s * 5, -s * 8), 10, STAHL)

	_rad(k, Vector3.ZERO, Vector3.UP, 19, 39, MESSING, 10, 2)
	k.pop()


static func _schrauber(k: MeshKit, p: Vector3, rot := Vector3.ZERO) -> void:
	k.push(p, rot)

	_rad(k, Vector3(0, 39, -15), Vector3.BACK,
		58, 181, LACK, 14, 6)

	_rad(k, Vector3(0, 39, -112), Vector3.BACK,
		46, 54, EISEN, 12, 3)

	_rad(k, Vector3(0, 39, -157), Vector3.BACK,
		21, 53, STAHL, 8, 1)

	_rohr(k, Vector3(0, 39, -190), Vector3.BACK,
		25, 15, 39, DUNKEL, 8)

	_rad(k, Vector3(0, 39, 76), Vector3.BACK,
		52, 28, GRUND, 12, 3)

	_b(k, Vector3(0, -46, 25), Vector3(65, 137, 64),
		GUMMI, 10, Vector3(-10, 0, 0))

	_b(k, Vector3(0, -106, 39), Vector3(79, 31, 79), BRAUN, 5)
	_b(k, Vector3(0, -27, -13), Vector3(27, 50, 25), MESSING, 3)

	_rad(k, Vector3(0, -129, 40), Vector3.UP,
		15, 35, MESSING, 8, 1)

	for i: int in 4:
		_b(k, Vector3(0, 94, -57 + i * 27),
			Vector3(62, 9, 10), DUNKEL, 1)

	k.pop()


# ---------------------------------------------------------------------------
# Große Montagekiste
# ---------------------------------------------------------------------------

static func _werkzeugkiste_gross(k: MeshKit) -> void:
	_b(k, Vector3(0, 24, 0),
		Vector3(1160, 48, 584), DUNKEL, 6)

	# Korpus aus einzelnen Blechen.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 552, 210, 0),
			Vector3(24, 363, 555), LACK, 3)

		_b(k, Vector3(s * 539, 234, 0),
			Vector3(39, 32, 578), EISEN, 3)

		_b(k, Vector3(s * 551, 377, 0),
			Vector3(43, 30, 567), BRAUN, 3)

	_b(k, Vector3(0, 205, 277),
		Vector3(1120, 362, 26), ROST, 3)

	_b(k, Vector3(0, 302, -271),
		Vector3(1127, 158, 25), LACK, 3)

	_b(k, Vector3(0, 241, 0),
		Vector3(1101, 24, 548), EISEN, 2)

	# Schubfach mit herausstehendem Griff.
	_b(k, Vector3(0, 65, -12),
		Vector3(1080, 19, 546), BRAUN, 2)

	_b(k, Vector3(0, 141, -273),
		Vector3(1090, 163, 28), GRUND, 4)

	_griff(k, Vector3(0, 149, -281), 309, 13, 6, STAHL)

	for x: float in [-488.0, 488.0]:
		_rad(k, Vector3(x, 145, -285), Vector3.BACK,
			18, 20, MESSING, 8, 2)

	# Werkzeugtrennwände.
	_b(k, Vector3(-73, 300, 0),
		Vector3(12, 115, 519), BRAUN, 1)

	_b(k, Vector3(-305, 298, 4),
		Vector3(465, 109, 12), GRUND, 1)

	_b(k, Vector3(305, 292, 19),
		Vector3(491, 98, 12), EISEN, 1)

	_schluessel(k, Vector3(-304, 262, -133), -8)
	_hammer(k, Vector3(-310, 274, 140), 4)
	_zange(k, Vector3(213, 271, -126), -9)

	k.push(Vector3(281, 312, 157), Vector3(0, 90, 0),
		Vector3.ONE * 0.76)
	_schrauber(k, Vector3.ZERO, Vector3(0, 0, 90))
	k.pop()

	# Halb geöffneter Deckel, aus Blech mit getrennten Randprofilen.
	# Seine obere Kante reicht bis y = 700.
	k.push(Vector3(0, 389, 258), Vector3(34, 0, 0))

	_b(k, Vector3(0, 0, -258),
		Vector3(1110, 14, 531), LACK, 3)

	for x: float in [-544.0, 544.0]:
		_b(k, Vector3(x, -10, -252),
			Vector3(31, 35, 533), BRAUN, 3)

	for z: float in [-507.0, -9.0]:
		_b(k, Vector3(0, -9, z),
			Vector3(1100, 37, 29), GRUND, 3)

	for x: float in [-281.0, 0.0, 281.0]:
		_b(k, Vector3(x, -10, -254),
			Vector3(22, 23, 480), EISEN, 2)

	_b(k, Vector3(0, 3, -529),
		Vector3(1110, 16, 15), ROST, 2)

	k.pop()

	# Scharniere, Deckelstütze und seitliche Tragegriffe.
	for x: float in [-368.0, 368.0]:
		_rad(k, Vector3(x, 389, 262),
			Vector3.RIGHT, 27, 172, STAHL, 12, 2)

		_b(k, Vector3(x, 349, 267),
			Vector3(104, 85, 35), EISEN, 3)

	_stab(k, Vector3(-535, 318, 12),
		Vector3(-535, 576, -21), 12, MESSING)

	for s: float in [-1.0, 1.0]:
		_griff(k, Vector3(s * 558, 283, 0),
			240, 32, 10, STAHL,
			Vector3(0, -s * 90, 0))

	_ring(k, Vector3(473, 343, -277),
		Vector3.BACK, 36, 10, MESSING, 14, 6)

	_schild(k, Vector3(-302, 305, -287), "HBS-42", 32)
	_zettel(k, Vector3(244, 304, -286), "17", 7)

	# Drei alte Schrammen als dünne eingelassene Stahlspäne.
	for i: int in 3:
		_b(k, Vector3(-282 + i * 18, 135 + i * 13, -287),
			Vector3(106 - i * 18, 4, 5), STAHL, 0,
			Vector3(0, 0, -12))

	_b(k, Vector3(0, 695, -181),
		Vector3(243, 10, 26), EISEN, 2)


# ---------------------------------------------------------------------------
# Werkzeugwagen
# ---------------------------------------------------------------------------

static func _rolle(k: MeshKit, p: Vector3, gespiegelt: bool) -> void:
	k.push(p, Vector3(0, 180 if gespiegelt else 0, 0))

	_rad(k, Vector3(0, 133, 0), Vector3.UP,
		53, 34, STAHL, 12, 3)

	_rad(k, Vector3(0, 113, 0), Vector3.UP,
		34, 45, EISEN, 12, 2)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 38, 89, -9),
			Vector3(13, 94, 77), BRAUN, 3,
			Vector3(-10, 0, 0))

	_rad(k, Vector3(0, 55, -17), Vector3.RIGHT,
		55, 59, GUMMI, 16, 5)

	_rad(k, Vector3(0, 55, -17), Vector3.RIGHT,
		31, 79, STAHL, 12, 2)

	_rad(k, Vector3(0, 55, -17), Vector3.RIGHT,
		14, 105, MESSING, 8, 1)

	# Bremspedal.
	_b(k, Vector3(0, 99, 37), Vector3(93, 18, 74),
		GRUND, 3, Vector3(-14, 0, 0))

	k.pop()


static func _werkzeugwagen(k: MeshKit) -> void:
	for x: float in [-375.0, 375.0]:
		for z: float in [-192.0, 192.0]:
			_rolle(k, Vector3(x, 0, z), z > 0.0)

	_b(k, Vector3(0, 167, 0),
		Vector3(965, 49, 600), DUNKEL, 6)

	_b(k, Vector3(0, 202, 0),
		Vector3(906, 31, 551), ROST, 3)

	# Wangen und Rückblech.
	for x: float in [-438.0, 438.0]:
		_b(k, Vector3(x, 568, 0),
			Vector3(23, 770, 551), LACK, 3)

		_b(k, Vector3(x, 567, -248),
			Vector3(49, 772, 50), BRAUN, 4)

	_b(k, Vector3(0, 570, 265),
		Vector3(893, 779, 22), GRUND, 3)

	# Drei getrennte Schubladen mit Böden und Seitenblechen.
	for i: int in 3:
		var y := 322.0 + i * 231.0
		var z := -18.0 if i == 1 else 0.0

		_b(k, Vector3(0, y - 93, z),
			Vector3(832, 14, 496), EISEN, 2)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 410, y - 11, z),
				Vector3(13, 174, 491), BRAUN, 1)

			_b(k, Vector3(s * 422, y - 89, 0),
				Vector3(27, 21, 494), STAHL, 2)

		_b(k, Vector3(0, y - 12, 240 + z),
			Vector3(823, 175, 14), GRUND, 1)

		_b(k, Vector3(0, y, -245 + z),
			Vector3(825, 208, 23),
			LACK if i != 1 else ROST, 5)

		_b(k, Vector3(0, y + 44, -259 + z),
			Vector3(636, 51, 15), DUNKEL, 3)

		_griff(k, Vector3(0, y + 44, -262 + z),
			549, 15, 5, STAHL)

		_schild(k, Vector3(-301, y - 41, -258 + z),
			"0%d" % (i + 1), 22)

	# Gummierte Arbeitsfläche und hochstehende Randlippen.
	_b(k, Vector3(0, 960, 0),
		Vector3(948, 43, 585), BRAUN, 5)

	_b(k, Vector3(0, 984, 0),
		Vector3(900, 16, 538), GUMMI, 3)

	for x: float in [-462.0, 462.0]:
		_b(k, Vector3(x, 992, 0),
			Vector3(25, 74, 570), LACK, 3)

	_b(k, Vector3(0, 995, 277),
		Vector3(939, 81, 26), ROST, 3)

	# Durchgehender Schiebegriff.
	for x: float in [-363.0, 363.0]:
		_stab(k, Vector3(x, 982, 241),
			Vector3(x, 1082, 227), 16, STAHL)

	_rad(k, Vector3(0, 1082, 227), Vector3.RIGHT,
		18, 772, GUMMI, 12, 2)

	# Aufgesetzter Haken rechts und Reparaturblech.
	_draht(k, PackedVector3Array([
		Vector3(439, 833, 18),
		Vector3(488, 833, 18),
		Vector3(488, 759, 18),
		Vector3(463, 744, 18),
		Vector3(457, 768, 18),
	]), 12, MESSING, 8)

	_b(k, Vector3(-473, 683, 9),
		Vector3(54, 163, 238), GRUND, 4)

	_zettel(k, Vector3(199, 739, -260), "TKM", -5)
	_zettel(k, Vector3(328, 279, -260), "12", 8)

	_warnband(k, Vector3(0, 169, -293), 502, 32, 9)


# ---------------------------------------------------------------------------
# Klappbarer Werkzeugausleger
# ---------------------------------------------------------------------------

static func _werkzeugausleger(k: MeshKit) -> void:
	# Montageplatte mit sechs Bolzen auf der zugänglichen Seite.
	_b(k, Vector3(0, 700, 873),
		Vector3(800, 1400, 54), GRUND, 8)

	for x: float in [-322.0, 322.0]:
		for y: float in [94.0, 700.0, 1306.0]:
			_schraube(k, Vector3(x, y, 842),
				Vector3.FORWARD, 24, STAHL)

	# Offene Lagerböcke und Schwenkachse.
	for y: float in [363.0, 1112.0]:
		_b(k, Vector3(0, y, 741),
			Vector3(345, 39, 244), BRAUN, 5)

		_rohr(k, Vector3(0, y, 656),
			Vector3.UP, 99, 57, 86, EISEN, 16)

	_rad(k, Vector3(0, 733, 656),
		Vector3.UP, 63, 896, MESSING, 16, 4)

	# Zweiteiliger Ausleger aus Wangen und Abstandhaltern.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 81, 1055, 304),
			Vector3(22, 158, 762), LACK, 3)

		_b(k, Vector3(s * 68, 1038, -374),
			Vector3(18, 135, 717), BRAUN, 3)

		_holm(k, Vector3(s * 81, 414, 667),
			Vector3(s * 81, 1019, 139), 26, 55, GRUND, 3)

	for z: float in [637.0, 424.0, 148.0, -36.0]:
		_b(k, Vector3(0, 1055, z),
			Vector3(174, 123, 24), EISEN, 2)

	for z: float in [-112.0, -403.0, -698.0]:
		_b(k, Vector3(0, 1038, z),
			Vector3(143, 109, 23), ROST, 2)

	_rad(k, Vector3(0, 1044, -37),
		Vector3.RIGHT, 75, 235, STAHL, 14, 4)

	_rad(k, Vector3(0, 1044, -37),
		Vector3.RIGHT, 49, 259, MESSING, 10, 2)

	# Hydraulikzylinder mit separater Kolbenstange.
	var a := Vector3(131, 469, 666)
	var b := Vector3(131, 1026, 44)
	var d := (b - a).normalized()

	_stab(k, a, a.lerp(b, 0.62), 53, ROST, 14)

	_stab(k, a.lerp(b, 0.58), b, 27, ALU, 12)

	_rad(k, a.lerp(b, 0.60), d, 62, 56, EISEN, 12, 3)

	for p: Vector3 in [a, b]:
		_rad(k, p, Vector3.RIGHT, 48, 121, STAHL, 12, 3)

	# Federzug am äußeren Ende.
	_b(k, Vector3(0, 938, -690),
		Vector3(135, 116, 108), GRUND, 5)

	_rad(k, Vector3(0, 834, -690),
		Vector3.RIGHT, 131, 114, LACK, 18, 6)

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 60, 834, -690),
			Vector3.RIGHT, 109, 21, EISEN, 16, 3)

		_rad(k, Vector3(s * 73, 834, -690),
			Vector3.RIGHT, 37, 23, MESSING, 8, 2)

	_stab(k, Vector3(0, 730, -690),
		Vector3(0, 480, -690), 7, STAHL)

	_ring(k, Vector3(0, 461, -690),
		Vector3.BACK, 26, 8, MESSING, 14, 6)

	_b(k, Vector3(0, 425, -690),
		Vector3(38, 61, 33), STAHL, 4)

	_schrauber(k, Vector3(0, 332, -690))

	# Seitlicher Schlauchhalter mit drei losen Schlaufen.
	_b(k, Vector3(-245, 753, 812),
		Vector3(202, 211, 85), BRAUN, 7)

	for i: int in 3:
		_ring(k, Vector3(-244, 680, 766 - i * 27),
			Vector3.BACK, 135, 12, SCHLAUCH, 18, 6)

	_b(k, Vector3(-244, 797, 735),
		Vector3(48, 76, 150), STAHL, 4)

	# Zulauf am Lager, Schlauch auf dem Ausleger und Rücklauf zum Werkzeug.
	_schlauch(k, PackedVector3Array([
		Vector3(-240, 784, 791),
		Vector3(-175, 1038, 742),
		Vector3(-114, 1187, 574),
		Vector3(-111, 1180, 233),
		Vector3(-123, 1137, -36),
		Vector3(-102, 1136, -404),
		Vector3(-75, 1094, -670),
		Vector3(-137, 805, -741),
		Vector3(-163, 411, -635),
		Vector3(-102, 192, -592),
		Vector3(0, 203, -650),
	]), 15, SCHLAUCH, 3)

	for z: float in [374.0, 190.0, -332.0, -539.0]:
		var y := 1147.0 if z > 0 else 1104.0
		_b(k, Vector3(-92, y, z),
			Vector3(81, 99, 20), STAHL, 2)

	_schild(k, Vector3(0, 941, -747), "HBS", 25)

	# Schutzkappe der Werkzeugaufnahme.
	_rohr(k, Vector3(0, 371, -881),
		Vector3.BACK, 32, 18, 38, EISEN, 12)


# ---------------------------------------------------------------------------
# Außenrack für Ersatzteile
# ---------------------------------------------------------------------------

static func _ersatzteilrack(k: MeshKit) -> void:
	_b(k, Vector3(0, 24, 14.5),
		Vector3(2000, 48, 571), GRUND, 6)

	for x: float in [-965.0, -225.0, 965.0]:
		_b(k, Vector3(x, 494, 255),
			Vector3(57, 892, 68), BRAUN, 4)

		_b(k, Vector3(x, 155.75, -24),
			Vector3(58, 215.5, 490), LACK, 4)

	_b(k, Vector3(0, 970, 258),
		Vector3(1975, 60, 84), ROST, 4)

	for y: float in [293.0, 616.0]:
		_b(k, Vector3(-595, y, 259),
			Vector3(683, 53, 63), BRAUN, 4)
		_b(k, Vector3(370, y, 259),
			Vector3(1133, 53, 63), BRAUN, 4)

	# Drei getrennte Flachbleche, leicht gegeneinander versetzt.
	for i: int in 3:
		var z := 170.0 - float(i) * 25.0

		_b(k, Vector3(-598 + i * 5, 392, z),
			Vector3(658 - i * 11, 704 - i * 29, 14),
			STAHL if i == 0 else (GRUND if i == 1 else ROST),
			2, Vector3(0, 0, -0.5 + i * 0.6))

	# Das vorderste Blech ist eingedrückt und nachgebessert.
	_flicken(k, Vector3(-596, 481, 111),
		246, 145, BRAUN, -7)

	# Zwei Hohlrohre quer über das obere Fach.
	for i: int in 2:
		var y := 804.0 + float(i) * 107.0

		_rohr(k, Vector3(-551, y, -34), Vector3.RIGHT,
			53, 42, 824, STAHL if i == 0 else ROST, 16)

		for x: float in [-889.0, -315.0]:
			_rohr(k, Vector3(x, y, -34), Vector3.RIGHT,
				64, 47, 47, EISEN, 14)

			_b(k, Vector3(x, y, 102),
				Vector3(39, 50, 288), BRAUN, 3)

	# Ersatzfass mit hohler Wand und zwei getrennten Deckeln.
	_rohr(k, Vector3(67, 356, 4), Vector3.UP,
		218, 204, 630, ROT, 20)

	for y: float in [52.0, 665.0]:
		_rad(k, Vector3(67, y, 4), Vector3.UP,
			211, 22, GRUND, 20, 3)

	for y: float in [99.0, 333.0, 608.0]:
		_rohr(k, Vector3(67, y, 4), Vector3.UP,
			230, 211, 29, EISEN, 18)

	_rad(k, Vector3(150, 686, 48), Vector3.UP,
		30, 28, MESSING, 8, 2)

	# Kleine Holzkiste aus Boden, Seiten und Deckel.
	_b(k, Vector3(648, 64, 9),
		Vector3(548, 41, 467), HOLZ, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(648 + s * 254, 242, 9),
			Vector3(33, 371, 458), HOLZHELL, 2)

		_b(k, Vector3(648, 242, 9 + s * 211),
			Vector3(529, 370, 29), HOLZ, 2)

	_b(k, Vector3(648, 427, 9),
		Vector3(549, 35, 468), HOLZHELL, 3)

	for x: float in [452.0, 844.0]:
		_b(k, Vector3(x, 241, -219),
			Vector3(45, 407, 30), EISEN, 2)

	_zettel(k, Vector3(630, 242, -220), "K-8", 5)

	# Radlager auf der Kiste. Innen- und Außenring mit einzelnen Kugeln.
	_rohr(k, Vector3(647, 638, 0), Vector3.BACK,
		197, 164, 119, STAHL, 24)

	_rohr(k, Vector3(647, 638, 0), Vector3.BACK,
		111, 74, 126, EISEN, 20)

	_stoff(k, ALU)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		var p := Vector3(647 + cos(a) * 137, 638 + sin(a) * 137, 0)
		k.push(p)
		k.sphere(32, 8, 5)
		k.pop()

	# Spanngurte über Blechfach, Fass und Lager.
	for x: float in [-796.0, -401.0, 67.0, 647.0]:
		var h := 739.0
		var vorn := 102.0

		if x > 0.0:
			h = 690.0 if x < 300.0 else 842.0
			vorn = -232.0 if x < 300.0 else -245.0

		_b(k, Vector3(x, (h + 41) * 0.5, vorn),
			Vector3(47, h - 55, 13), GURT, 2)

		_b(k, Vector3(x, h, (vorn + 250.0) * 0.5),
			Vector3(47, 14, 263.0 - vorn), GURT, 2)

		_b(k, Vector3(x, (h + 41) * 0.5, 249),
			Vector3(47, h - 55, 15), GURT, 2)

		_b(k, Vector3(x, 245, vorn - 9),
			Vector3(76, 101, 28), MESSING, 4)

		_b(k, Vector3(x, 246, vorn - 25),
			Vector3(53, 58, 14), DUNKEL, 2)

	k.push(Vector3(-569, 26, -283.5), Vector3.ZERO, Vector3(1, 1, 2.5))
	_warnband(k, Vector3.ZERO, 649, 30, 8)
	k.pop()


# ---------------------------------------------------------------------------
# Schweißgasflaschen
# ---------------------------------------------------------------------------

static func _gasflasche(
	k: MeshKit, p: Vector3, c: Color, seite: float
) -> void:
	k.push(p)

	# Geschlossene Druckflasche mit hohlem Innenraum.
	_stoff(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(115, 0),
		Vector2(139, 20),
		Vector2(149, 64),
		Vector2(149, 846),
		Vector2(145, 899),
		Vector2(129, 933),
		Vector2(91, 970),
		Vector2(49, 992),
		Vector2(42, 1018),
		Vector2(0, 1018),
		Vector2(0, 1004),
		Vector2(29, 1004),
		Vector2(37, 982),
		Vector2(82, 959),
		Vector2(117, 925),
		Vector2(133, 893),
		Vector2(137, 844),
		Vector2(137, 65),
		Vector2(128, 28),
		Vector2(107, 13),
		Vector2(0, 13),
	]), 20, 38.0)

	_rohr(k, Vector3(0, 48, 0), Vector3.UP,
		157, 141, 69, EISEN, 18)

	_rohr(k, Vector3(0, 850, 0), Vector3.UP,
		154, 144, 43, CREME, 18)

	_rad(k, Vector3(0, 1028, 0), Vector3.UP,
		48, 43, MESSING, 12, 3)

	_rad(k, Vector3(0, 1076, 0), Vector3.UP,
		24, 73, STAHL, 10, 2)

	# Ventilhandrad.
	_ring(k, Vector3(0, 1110, 0), Vector3.UP,
		45, 8, GRUND, 14, 6)

	for a: float in [0.0, 120.0, 240.0]:
		var d := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		_stab(k, Vector3(0, 1110, 0),
			Vector3(0, 1110, 0) + d * 46, 6, STAHL, 6)

	# Schutzkappe als offener Metallkorb.
	_rohr(k, Vector3(0, 1003, 0), Vector3.UP,
		79, 48, 30, GRUND, 14)

	for x: float in [-68.0, 68.0]:
		_b(k, Vector3(x, 1083, 10),
			Vector3(15, 162, 58), c, 3)

	_rad(k, Vector3(0, 1160, 10), Vector3.UP,
		84, 24, c, 14, 3)

	# Druckminderer mit Messinggehäuse und Skala.
	_rad(k, Vector3(0, 1054, -67), Vector3.BACK,
		23, 119, MESSING, 10, 2)

	_rad(k, Vector3(0, 1054, -126), Vector3.BACK,
		57, 48, MESSING, 14, 3)

	_rad(k, Vector3(0, 1054, -152), Vector3.BACK,
		47, 13, CREME, 14, 1)

	_b(k, Vector3(6 * seite, 1064, -159),
		Vector3(5, 55, 4), SCHWARZ, 0,
		Vector3(0, 0, -28 * seite))

	_rad(k, Vector3(0, 1054, -161), Vector3.BACK,
		7, 8, EISEN, 8)

	k.pop()


static func _gasflaschenrack(k: MeshKit) -> void:
	_b(k, Vector3(0, 30, 0),
		Vector3(900, 60, 500), BRAUN, 7)

	for x: float in [-414.0, 414.0]:
		_b(k, Vector3(x, 673, 208),
			Vector3(58, 1254, 72), LACK, 5)

		_b(k, Vector3(x, 175, 0),
			Vector3(53, 252, 450), GRUND, 4)

		_holm(k, Vector3(x, 154, -189),
			Vector3(x, 505, 208), 33, 44, ROST, 3)

	for y: float in [297.0, 746.0, 1268.0]:
		_b(k, Vector3(0, y, 215),
			Vector3(850, 64, 70), BRAUN, 5)

	_gasflasche(k, Vector3(-192, 56, 15), ROT, -1.0)
	_gasflasche(k, Vector3(192, 56, 15), BLAU, 1.0)

	# Halbkreisförmige Auflagen hinter den Flaschen.
	for x: float in [-192.0, 192.0]:
		for y: float in [302.0, 750.0]:
			_b(k, Vector3(x, y, 166),
				Vector3(218, 48, 65), GUMMI, 5)

	# Zwei Kettensicherungen mit einzeln wechselnden Gliedern.
	for y: float in [403.0, 819.0]:
		for i: int in 23:
			var f := float(i) / 22.0
			var x := lerpf(-405.0, 405.0, f)
			var durchhang := sin(f * PI) * 26.0
			var z := -144.0 - sin(f * PI) * 12.0

			_kettenglied(
				k, Vector3(x, y - durchhang, z),
				Vector3(90 if i % 2 else 0, 0, -5.0 * cos(f * PI)),
				STAHL if i % 6 == 0 else EISEN
			)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 413, y, 26),
				Vector3(35, 48, 370), GRUND, 3)

			_ring(k, Vector3(s * 405, y, -143),
				Vector3.UP, 25, 8, MESSING, 12, 6)

	# Brennerschlauch auf einem aufgeschraubten Halter.
	_b(k, Vector3(0, 712, -147),
		Vector3(84, 84, 143), EISEN, 5)

	for i: int in 3:
		_ring(k, Vector3(0, 576, -180 - float(i) * 23),
			Vector3.BACK, 151, 11,
			SCHLAUCHROT if i != 1 else SCHLAUCH, 22, 6)

	_b(k, Vector3(0, 724, -205),
		Vector3(42, 50, 84), STAHL, 4)

	_schlauch(k, PackedVector3Array([
		Vector3(-192, 1110, -110),
		Vector3(-280, 1048, -148),
		Vector3(-268, 930, -164),
		Vector3(-182, 788, -178),
		Vector3(-84, 708, -185),
		Vector3(0, 716, -186),
	]), 12, SCHLAUCHROT, 3)

	_warnband(k, Vector3(0, 31, -244), 587, 35, 8)

	# Nummern an den seitlichen Flaschenhaltern.
	_schild(k, Vector3(-192, 193, -135), "01", 26)
	_schild(k, Vector3(192, 193, -135), "02", 26)


# ---------------------------------------------------------------------------
# Außenliegender Kabelkanal
# ---------------------------------------------------------------------------

static func _kabelkanal_aussen(k: MeshKit) -> void:
	# Hintere Montageleisten. Der Kanal bleibt von vorn einsehbar.
	for y: float in [18.0, 182.0]:
		_b(k, Vector3(0, y, 113),
			Vector3(2000, 36, 24), BRAUN, 3)

	# Einzelne Tragschuhe.
	var stellen: Array[float] = [
		-957.0, -501.0, -56.0, 416.0, 957.0
	]

	for i: int in stellen.size():
		var x := stellen[i]

		_b(k, Vector3(x, 100, 97),
			Vector3(63, 188, 31), GRUND if i == 2 else LACK, 3)

		_b(k, Vector3(x, 20, 0),
			Vector3(65, 25, 231), EISEN, 3)

		_b(k, Vector3(x, 180, 0),
			Vector3(65, 25, 231), BRAUN, 3)

		_b(k, Vector3(x, 100, -106),
			Vector3(64, 177, 24), ROST if i == 3 else LACK, 3)

		for y: float in [35.0, 165.0]:
			_schraube(k, Vector3(x, y, -114),
				Vector3.FORWARD, 8, STAHL)

	# Getrennte Schutzrohre, mit leicht versetzten Muffen.
	for j: int in 2:
		var y := 58.0 + float(j) * 77.0
		var z := 40.0 if j == 0 else 43.0

		for i: int in 4:
			var x0 := stellen[i]
			var x1 := stellen[i + 1]

			_rohr(k, Vector3((x0 + x1) * 0.5, y, z),
				Vector3.RIGHT, 28, 21, x1 - x0 + 13,
				EISEN if i != 2 else ROST, 12)

		for i: int in stellen.size():
			var x := stellen[i]

			_rohr(k, Vector3(x, y, z), Vector3.RIGHT,
				36, 24, 69, STAHL if i != 1 else MESSING, 12)

			_b(k, Vector3(x, y, 77),
				Vector3(40, 31, 37), DUNKEL, 2)

	# Sichtbare Adern vor den Schutzrohren.
	var farben: Array[Color] = [
		SCHLAUCH, SCHLAUCHROT, GUMMI, KUPFER, SCHLAUCH, SCHWARZ
	]

	for i: int in farben.size():
		var reihe := floori(float(i) / 3.0)
		var spalte := i % 3
		var y := 58.0 + float(reihe) * 72.0 + float(spalte - 1) * 22.0
		var z := -45.0 - float(reihe) * 19.0
		var p := PackedVector3Array()

		for j: int in stellen.size():
			var x := stellen[j]

			if j > 0:
				var vor := stellen[j - 1]
				var mitte := (vor + x) * 0.5
				var hang := 6.0 + float(i % 3) * 2.0
				var beule := -12.0 if j == 3 else 0.0

				p.push_back(Vector3(mitte, y - hang, z + beule))

			p.push_back(Vector3(x, y, z))

		_draht(k, p, 10, farben[i], 8)

	# Gebrochene Schelle durch eine schiefe Stahlbrücke ersetzt.
	_b(k, Vector3(181, 100, -82),
		Vector3(32, 151, 29), STAHL, 2, Vector3(0, 0, 8))

	_b(k, Vector3(171, 164, -24),
		Vector3(45, 23, 147), GRUND, 2)

	_b(k, Vector3(193, 38, -24),
		Vector3(45, 23, 147), GRUND, 2)

	# Isolierband an der beschädigten unteren Kabelgruppe.
	for i: int in 5:
		var x := -320.0 + float(i) * 24.0

		_rahmen(k, Vector3(x, 51, -45),
			48, 76, 9, 30,
			SCHWARZ if i % 2 == 0 else GUMMI,
			Vector3(0, 90, -3))

	# Bündelschellen greifen in die Adern und den vorderen Träger.
	for x: float in stellen:
		for y: float in [58.0, 130.0]:
			var z := -45.0 if y < 100.0 else -64.0

			_rahmen(k, Vector3(x, y, z),
				41, 76, 10, 44,
				EISEN, Vector3(0, 90, 0))

			_b(k, Vector3(x, y, (z - 106.0) * 0.5),
				Vector3(37, 23, absf(z + 106.0) + 15),
				BRAUN, 2)

	# Kabelbinder mit stehen gelassenen Enden.
	for x: float in [-708.0, 690.0]:
		_rahmen(k, Vector3(x, 91, -55),
			69, 154, 10, 16, SCHWARZ, Vector3(0, 90, 0))

		_b(k, Vector3(x, 145, -90),
			Vector3(23, 23, 22), GUMMI, 2)

		_b(k, Vector3(x + 24, 153, -93),
			Vector3(64, 9, 9), SCHWARZ, 0,
			Vector3(0, 0, 14))

	# Abnehmbare Kennzeichnungsfahne an der mittleren Schelle.
	_b(k, Vector3(-55, 102, -117),
		Vector3(153, 64, 12), GRUND, 2)

	_druck(k, Vector3(-55, 102, -123), "TKM-4", 25)

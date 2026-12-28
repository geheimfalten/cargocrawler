extends RefCounted

## KOLONIALWAREN
## Ein kleiner, seit Jahrzehnten umgebauter fliegender Laden.
## Verblasste Stoffe, lackierte Stahlgestelle, Messingbeschläge,
## handbeschriftete Angebote und ausgesprochen entbehrliche Waren.
## Bauhilfen in Millimetern, Ausgabe in Metern.
## Ursprung Mitte Standfläche, Bedienseite -Z.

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
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")
const CREME := Color("ded6b9")
const PAPIER := Color("e3dbc1")
const PAPPE := Color("ae895e")
const BAND := Color("b6ac8b")
const HOLZ := Color("986b43")
const HOLZHELL := Color("b58a57")
const HOLZDUNKEL := Color("705034")
const GLAS := Color("94b9b9")
const WASSER := Color("528eaa")
const BILD := Color("122124")
const GRUEN := Color("80d995")
const WEISS := Color("fff0c8")
const BLAU := Color("42677d")
const STOFFROT := Color("bc6555")
const STOFFHELL := Color("d9c9a6")
const STOFFDUNKEL := Color("947b61")
const SEIL := Color("9c8b69")
const APFEL := Color("b64436")
const APFELGRUEN := Color("8da653")
const ZITRONE := Color("e6c94b")
const PLASTIKROT := Color("dc5144")
const PLASTIKBLAU := Color("478bb5")
const PLASTIKGELB := Color("f0c750")
const PLASTIKGRUEN := Color("71aa83")
const ROSA := Color("d58c9b")
const LILA := Color("8e739f")
const ORANGE := Color("e98b42")
const WACHS := Color("e8d8ae")
const LICHT := Color("fff3cf")
const BLITZ := Color("e4faff")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_klapptheke",
		"ut_markise",
		"ut_kassenapparat",
		"ut_warenregal",
		"ut_pfandautomat",
		"ut_obststeige",
		"ut_ramschmagazin",
		"ut_sofortbildkamera",
		"ut_ramsch_spielzeug_set",
		"ut_ramsch_deko_set",
		"ut_wasserspender_laden",
		"ut_laden_schild",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_klapptheke":
			_theke(k)
		"ut_markise":
			_markise(k)
		"ut_kassenapparat":
			_kasse(k)
		"ut_warenregal":
			_regal(k)
		"ut_pfandautomat":
			_pfand(k)
		"ut_obststeige":
			_obst(k)
		"ut_ramschmagazin":
			_magazin(k)
		"ut_sofortbildkamera":
			_kamera(k)
		"ut_ramsch_spielzeug_set":
			_spielzeug(k)
		"ut_ramsch_deko_set":
			_deko(k)
		"ut_wasserspender_laden":
			_wasser(k)
		"ut_laden_schild":
			_schild(k)
		_:
			push_error("Unbekannte Kolonialware: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GLAS, WASSER]:
		k.mat(c, 0.18, 0.15)
	elif c in [GUMMI, SCHWARZ, SEIL, STOFFHELL, STOFFROT, STOFFDUNKEL]:
		k.mat(c, 0.03, 0.86)
	elif c in [PLASTIKROT, PLASTIKBLAU, PLASTIKGELB, PLASTIKGRUEN, ROSA, LILA]:
		k.mat(c, 0.04, 0.34)
	elif c in [LICHT, BLITZ, GRUEN, BILD]:
		k.mat(c, 0.08, 0.2)
	else:
		k.mat(c, 0.04, 0.7)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase := 0.0, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, c: Color, n := 12, fase := 0.0
) -> void:
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 7
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + 5.0, c, n)


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color, n := 16, seiten := 6
) -> void:
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.torus(r, draht, n, seiten)
	k.pop()


static func _rohr(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, wand: float, c: Color, n := 16
) -> void:
	var t := h * 0.5
	var innen := r - wand
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.lathe(PackedVector2Array([
		Vector2(innen, -t),
		Vector2(r, -t),
		Vector2(r, t),
		Vector2(innen, t),
		Vector2(innen, -t),
	]), n)
	k.pop()


static func _kugel(
	k: MeshKit, p: Vector3, radien: Vector3,
	c: Color, n := 12, reihen := 7
) -> void:
	var profil := PackedVector2Array()
	for i: int in range(reihen + 1):
		var a := -PI * 0.5 + PI * float(i) / float(reihen)
		profil.push_back(Vector2(maxf(0.0, cos(a)), sin(a)))
	profil[0] = Vector2(0, -1)
	profil[reihen] = Vector2(0, 1)
	_mat(k, c)
	k.push(p, Vector3.ZERO, radien)
	k.lathe(profil, n)
	k.pop()


static func _glaskugel(k: MeshKit, p: Vector3, r: float) -> void:
	var profil := PackedVector2Array()
	for i: int in range(13):
		var a := -1.12 + 2.69 * float(i) / 12.0
		profil.push_back(Vector2(cos(a) * r, sin(a) * r))
	for i: int in range(12, -1, -1):
		var a := -1.12 + 2.69 * float(i) / 12.0
		profil.push_back(Vector2(cos(a) * (r - 4), sin(a) * (r - 4)))
	profil.push_back(profil[0])
	_mat(k, GLAS)
	k.push(p)
	k.lathe(profil, 18)
	k.pop()


static func _leitung(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color, n := 6
) -> void:
	_mat(k, c)
	k.tube(punkte, r, n, true)


static func _schrift(
	k: MeshKit, text: String, p: Vector3,
	hoehe: float, c: Color, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.label(text, hoehe)
	k.pop()


static func _bolzen(
	k: MeshKit, p: Vector3, achse: Vector3, r := 11.0
) -> void:
	_rad(k, p, achse, r * 1.3, 7, DUNKEL, 10)
	_rad(k, p + achse.normalized() * 4, achse, r, 12, STAHL, 6)


static func _zettel(
	k: MeshKit, p: Vector3, w: float, h: float,
	text: String, winkel := -4.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_b(k, Vector3.ZERO, Vector3(w, h, 4), PAPIER)
	_b(k, Vector3(-w * 0.23, h * 0.42, -2),
		Vector3(w * 0.31, h * 0.19, 4), BAND, 0, Vector3(0, 0, 8))
	_b(k, Vector3(w * 0.28, -h * 0.42, -2),
		Vector3(w * 0.24, h * 0.18, 4), BAND, 0, Vector3(0, 0, -9))
	_schrift(k, text, Vector3(0, 0, -3),
		minf(h * 0.4, w / maxf(float(text.length()), 1.0)), DUNKEL)
	k.pop()


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float, c: Color
) -> void:
	_b(k, p, Vector3(w, h, 12), c)
	for s: float in [-1.0, 1.0]:
		_stab(k, p + Vector3(-w * 0.47, s * h * 0.47, -5),
			p + Vector3(w * 0.47, s * h * 0.47, -5), 5, NAHT, 6)
		_stab(k, p + Vector3(s * w * 0.47, -h * 0.45, -5),
			p + Vector3(s * w * 0.47, h * 0.45, -5), 5, NAHT, 6)


static func _kasten(
	k: MeshKit, p: Vector3, mass: Vector3,
	wand: float, c: Color, deckel := true
) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z
	k.push(p)
	_b(k, Vector3(0, -h * 0.5 + wand * 0.5, 0),
		Vector3(w, wand, t), c)
	if deckel:
		_b(k, Vector3(0, h * 0.5 - wand * 0.5, 0),
			Vector3(w - 2, wand, t - 2), c)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w - wand) * 0.5, 0, 0),
			Vector3(wand, h - 4, t - 2), c)
		_b(k, Vector3(0, 0, s * (t - wand) * 0.5),
			Vector3(w - wand, h - 5, wand), c)
	k.pop()


# ---------------------------------------------------------------------------
# Klapptheke mit leerer Fangtasche
# ---------------------------------------------------------------------------

static func _thekenpunkt(u: float, v: float) -> Vector3:
	var x := 1320.0 * u
	var z := -535.0 + v * 1040.0
	var senke := (1.0 - u * u) * sin(v * PI)
	var y := 911.0 - 480.0 * senke - 36.0 * (1.0 - u * u)
	return Vector3(x, y, z)


static func _theke(k: MeshKit) -> void:
	# Die alte Seitenwand ist waagrecht ausgeschwenkt.
	for i: int in 5:
		var x := -1184.0 + float(i) * 592.0
		_b(k, Vector3(x, 1074, -7),
			Vector3(590, 12, 1320), LACK if i != 3 else OCKER)
		_b(k, Vector3(x, 1026, -7),
			Vector3(566, 12, 1314), BRAUN)
		_b(k, Vector3(x, 1084, -7),
			Vector3(581, 12, 1295), HOLZHELL if i % 2 else HOLZ)

	for x: float in [-1470.0, -890.0, -298.0, 298.0, 890.0, 1470.0]:
		_b(k, Vector3(x, 1050, 0), Vector3(60, 82, 1330), GRUND)
		_b(k, Vector3(x, 1090, 0), Vector3(42, 16, 1320), STAHL)

	for z: float in [-649.0, 645.0]:
		_b(k, Vector3(0, 1032, z), Vector3(3000, 108, 72), BRAUN, 6)

	_b(k, Vector3(0, 1019, -681), Vector3(2940, 113, 24), LACK)
	_b(k, Vector3(0, 1085, -677), Vector3(2980, 27, 38), MESSING)
	_b(k, Vector3(0, 959, -677), Vector3(2980, 25, 38), EISEN)

	for i: int in 7:
		var x := -1200.0 + float(i) * 400.0
		var text: String = ["3 CR", "8 CR", "2 CR", "5 CR", "1 CR", "9 CR", "4 CR"][i]
		_zettel(k, Vector3(x, 1020, -694), 250, 76, text, float(i % 3) - 1.0)

	for x: float in [-1290.0, -430.0, 430.0, 1290.0]:
		_b(k, Vector3(x, 1090, 667), Vector3(210, 220, 66), GRUND, 5)
		_rad(k, Vector3(x, 1060, 634), X, 45, 277, STAHL, 14)
		for s: float in [-1.0, 1.0]:
			_rohr(k, Vector3(x + s * 84, 1060, 634),
				X, 56, 68, 18, BRAUN, 12)
			_bolzen(k, Vector3(x + s * 61, 1150, 632), -Z)

	for s: float in [-1.0, 1.0]:
		var x := s * 1360.0
		_b(k, Vector3(x, 535, 626), Vector3(112, 1070, 108), BRAUN, 5)
		_b(k, Vector3(x, 71, 652), Vector3(218, 142, 96), GRUND, 5)
		_stab(k, Vector3(x, 100, 615), Vector3(x, 551, 38), 34, EISEN)
		_stab(k, Vector3(x, 551, 38), Vector3(x, 1005, -561), 33, LACK)
		_rad(k, Vector3(x, 551, 38), X, 62, 116, STAHL, 12)
		_rad(k, Vector3(x + s * 55, 551, 38), X, 33, 40, MESSING, 8)
		_b(k, Vector3(x, 955, 0), Vector3(86, 128, 1130), BRAUN)

	# Eigene Seile zwischen den vier Randholmen.
	for z: float in [-535.0, 505.0]:
		_stab(k, Vector3(-1360, 911, z), Vector3(1360, 911, z),
			18, EISEN)
	for i: int in 17:
		var u := -1.0 + float(i) / 8.0
		var punkte := PackedVector3Array()
		for j: int in 9:
			punkte.push_back(_thekenpunkt(u, float(j) / 8.0))
		_leitung(k, punkte, 7.5, SEIL, 5)
	for j: int in 9:
		var punkte := PackedVector3Array()
		for i: int in 17:
			punkte.push_back(_thekenpunkt(-1.0 + float(i) / 8.0, float(j) / 8.0))
		_leitung(k, punkte, 7, STOFFDUNKEL, 5)

	_flicken(k, Vector3(-1360, 342, 571), 103, 172, ROST)


# ---------------------------------------------------------------------------
# Markise
# ---------------------------------------------------------------------------

static func _markisenpunkt(t: float) -> Vector3:
	return Vector3(0, 815 - t * 485 - sin(t * PI) * 65, 690 - t * 1420)


static func _markise(k: MeshKit) -> void:
	_rad(k, Vector3(0, 815, 690), X, 85, 3120, BRAUN, 20)
	_rad(k, Vector3(0, 815, 690), X, 36, 3200, STAHL, 14)
	_rad(k, Vector3(0, 330, -730), X, 41, 3150, EISEN, 14)

	for s: float in [-1.0, 1.0]:
		var x := s * 1450.0
		_b(k, Vector3(x, 588, 757), Vector3(175, 565, 86), GRUND, 6)
		_b(k, Vector3(x, 800, 707), Vector3(153, 170, 143), LACK, 6)
		for y: float in [378.0, 625.0]:
			_bolzen(k, Vector3(x, y, 709), -Z, 17)
		_stab(k, Vector3(x, 421, 715), Vector3(x, 271, 65), 29, BRAUN)
		_stab(k, Vector3(x, 271, 65), Vector3(x, 326, -730), 27, LACK)
		_stab(k, Vector3(x, 779, 690), Vector3(x, 271, 65), 18, EISEN)
		_rad(k, Vector3(x, 271, 65), X, 57, 91, STAHL, 12)
		_rad(k, Vector3(x + s * 44, 271, 65), X, 23, 18, MESSING, 8)
		_rohr(k, Vector3(x, 330, -730), X, 54, 105, 19, BRAUN)

	# Zwölf Stoffbahnen mit leichtem Durchhang zwischen den Spriegeln.
	for i: int in 12:
		var x := -1463.0 + float(i) * 266.0
		var c := STOFFROT if i % 2 == 0 else STOFFHELL
		if i == 8:
			c = Color("ac6354")
		for j: int in 6:
			var a := _markisenpunkt(float(j) / 6.0)
			var b := _markisenpunkt(float(j + 1) / 6.0)
			var d := b - a
			var winkel := rad_to_deg(atan2(-d.y, d.z))
			_b(k, (a + b) * 0.5 + X * x,
				Vector3(266, 6, d.length() + 3), c, 0,
				Vector3(winkel, 0, 0))
			_stab(k, a + X * (x - 130), b + X * (x - 130),
				4, STOFFDUNKEL, 5)

		# Ausgebleichter, unterschiedlich langer Volant.
		var laenge := 278.0 + float((i * 13) % 39)
		_b(k, Vector3(x, 320 - laenge * 0.5, -767),
			Vector3(264, laenge, 8), c, 0, Vector3(4, 0, 0))
		_rad(k, Vector3(x, 320 - laenge, -778),
			X, 8, 261, STOFFDUNKEL, 7)

	for j: int in [2, 4]:
		var p := _markisenpunkt(float(j) / 6.0)
		_stab(k, p + Vector3(-1450, -15, 0),
			p + Vector3(1450, -15, 0), 19, EISEN)

	# Aufgenähter Ersatzstoff und einzelne dunkle Nähte.
	var mitte := _markisenpunkt(0.75)
	k.push(mitte + Vector3(-665, 4, 0), Vector3(-13, 0, 0))
	_b(k, Vector3.ZERO, Vector3(215, 8, 195), STOFFDUNKEL)
	for s: float in [-1.0, 1.0]:
		for i: int in 6:
			_b(k, Vector3(-85 + i * 34, 4, s * 83),
				Vector3(22, 4, 5), CREME)
	k.pop()

	for i: int in 8:
		_b(k, Vector3(375 + i * 39, 101 + i % 3 * 12, -782),
			Vector3(25, 40 + i * 5, 5), STOFFDUNKEL)

	_b(k, Vector3(-1450, 315, 731), Vector3(140, 115, 64), BRAUN)
	_stab(k, Vector3(-1450, 322, 701), Vector3(-1450, 110, 605), 13, STAHL)
	_rad(k, Vector3(-1450, 107, 605), X, 24, 136, GUMMI)


# ---------------------------------------------------------------------------
# Mechanische Kasse
# ---------------------------------------------------------------------------

static func _kasse(k: MeshKit) -> void:
	for x: float in [-247.0, 247.0]:
		for z: float in [-66.0, 206.0]:
			_rad(k, Vector3(x, 15, z), Y, 30, 30, GUMMI, 10)

	_b(k, Vector3(0, 42, 65), Vector3(600, 40, 370), BRAUN, 6)
	_b(k, Vector3(0, 153, 68), Vector3(590, 25, 360), LACK, 5)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 286, 104, 68), Vector3(22, 103, 360), GRUND)
		_b(k, Vector3(s * 264, 90, 0), Vector3(30, 28, 366), STAHL)
	_b(k, Vector3(0, 103, 237), Vector3(565, 100, 23), BRAUN)

	# Herausgezogene Schublade mit fünf Münzfächern.
	_b(k, Vector3(0, 69, -79), Vector3(522, 12, 324), EISEN)
	_b(k, Vector3(0, 99, -238), Vector3(552, 90, 20), LACK, 4)
	_b(k, Vector3(0, 92, 75), Vector3(519, 60, 10), DUNKEL)
	for i: int in 6:
		_b(k, Vector3(-255 + i * 102, 91, -79),
			Vector3(10, 54, 317), DUNKEL)
	_b(k, Vector3(0, 92, -74), Vector3(515, 51, 10), EISEN)

	for i: int in 5:
		for j: int in range(2 + i % 3):
			_rad(k, Vector3(-205 + i * 102 + j * 4, 76 + j * 6, -155),
				Y, 27 - i * 2, 7, MESSING if i % 2 else ALU, 12)
		_b(k, Vector3(-204 + i * 102, 81, -7),
			Vector3(76, 11, 104), PAPIER, 2, Vector3(0, i - 2, 0))

	# Geschwungene Seiten der Kasse aus getrennten Blechen.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 265, 253, 85),
			Vector3(33, 205, 279), BRAUN, 7)
		_bolzen(k, Vector3(s * 265, 208, -57), -Z, 9)
	_b(k, Vector3(0, 258, 207), Vector3(542, 211, 59), GRUND, 7)
	_b(k, Vector3(0, 235, 32), Vector3(531, 23, 232),
		LACK, 4, Vector3(-24, 0, 0))

	k.push(Vector3(0, 248, 28), Vector3(-24, 0, 0))
	for j: int in 3:
		for i: int in 8:
			var x := -210.0 + i * 60.0
			var z := -72.0 + j * 66.0
			_rad(k, Vector3(x, 16, z), Y, 8, 33, STAHL, 8)
			_rad(k, Vector3(x, 33, z), Y, 21, 14,
				CREME if j != 2 else SCHWARZ, 10)
			_rad(k, Vector3(x, 40, z), Y, 13, 3,
				DUNKEL if j != 2 else CREME, 8)
	k.pop()

	_b(k, Vector3(-36, 367, 161), Vector3(413, 137, 111), LACK, 9)
	_b(k, Vector3(-36, 372, 102), Vector3(375, 93, 14), BILD)
	for i: int in 5:
		var x := -176.0 + i * 70.0
		_b(k, Vector3(x, 372, 94), Vector3(58, 76, 8), SCHWARZ)
		_schrift(k, str([0, 0, 3, 7, 5][i]), Vector3(x, 372, 89), 46, CREME)

	# Klingel und seitlicher Rückstellhebel.
	_rad(k, Vector3(225, 366, 173), Y, 18, 103, STAHL)
	_kugel(k, Vector3(225, 421, 173), Vector3(65, 49, 65), MESSING)
	_rad(k, Vector3(225, 474, 173), Y, 13, 36, EISEN, 8)
	_rad(k, Vector3(225, 492, 173), Y, 27, 16, MESSING, 12)
	_rad(k, Vector3(-285, 269, 115), X, 28, 30, MESSING)
	_stab(k, Vector3(-289, 269, 115), Vector3(-289, 338, 42), 9, STAHL)
	_rad(k, Vector3(-288, 338, 42), X, 12, 24, GUMMI)
	_schrift(k, "TKM", Vector3(0, 99, -249), 34, CREME)


# ---------------------------------------------------------------------------
# Verkaufsware
# ---------------------------------------------------------------------------

static func _dose(k: MeshKit, p: Vector3, r: float, h: float, c: Color) -> void:
	k.push(p)
	_rad(k, Y * h * 0.5, Y, r, h, c, 10)
	for y: float in [5.0, h - 5.0]:
		_rad(k, Y * y, Y, r + 2, 10, ALU, 10)
	_rad(k, Y * h * 0.52, Y, r + 1, h * 0.31, CREME, 10)
	_b(k, Vector3(0, h * 0.52, -r),
		Vector3(r * 0.89, h * 0.14, 5), c)
	k.pop()


static func _flasche(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)
	_mat(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(40, 0),
		Vector2(46, 9), Vector2(46, 156),
		Vector2(40, 177), Vector2(20, 200),
		Vector2(18, 252), Vector2(0, 252),
	]), 10)
	_rad(k, Y * 250, Y, 23, 21, MESSING, 10)
	_rad(k, Y * 99, Y, 47, 74, CREME, 10)
	_b(k, Vector3(0, 100, -46), Vector3(44, 48, 5), ROT)
	k.pop()


static func _paket(k: MeshKit, p: Vector3, mass: Vector3, c: Color) -> void:
	k.push(p)
	_b(k, Y * mass.y * 0.5, mass, c, 4)
	_b(k, Vector3(0, mass.y * 0.5, -mass.z * 0.5),
		Vector3(mass.x * 0.71, mass.y * 0.38, 6), CREME)
	_b(k, Vector3(0, mass.y * 0.5, -mass.z * 0.5 - 3),
		Vector3(mass.x * 0.44, mass.y * 0.13, 4), BLAU)
	_b(k, Vector3(0, mass.y - 3, 0), Vector3(24, 8, mass.z + 4), BAND)
	k.pop()


static func _regal(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for z: float in [-218.0, 218.0]:
			_b(k, Vector3(s * 763, 1000, z),
				Vector3(74, 2000, 64), BRAUN, 5)
		_b(k, Vector3(s * 748, 995, 0),
			Vector3(16, 1920, 372), LACK)
		_stab(k, Vector3(s * 772, 130, -195),
			Vector3(s * 772, 860, 195), 16, EISEN)

	_b(k, Vector3(0, 998, 238), Vector3(1452, 1950, 16), GRUND)

	for j: int in 6:
		var y: float = 54.0 + float(j) * 382.0

		_b(k, Vector3(0, y, 17),
			Vector3(1452, 24, 426), HOLZ)

		_b(k, Vector3(0, y - 12, -220),
			Vector3(1452, 52, 48), LACK)

		if j < 5:
			for x: float in [-245.0, 245.0]:
				_b(k, Vector3(x, y + 191, 17),
					Vector3(16, 358, 426), BRAUN)
		if j == 5:
			continue

		for f: int in 3:
			var x := -490.0 + float(f) * 490.0
			if (j + f) % 3 == 0:
				for i: int in 4:
					_regaldose(k, Vector3(x - 165 + i * 110, y + 12, -87),
						49, 166 + (i % 2) * 22,
						[ROT, OCKER, BLAU, PLASTIKGRUEN][i])
				for i: int in 3:
					_regaldose(k, Vector3(x - 135 + i * 135, y + 12, 75),
						57, 210, BRAUN if i == 1 else OCKER)
			elif (j + f) % 3 == 1:
				for i: int in 4:
					_regalflasche(k, Vector3(x - 165 + i * 110, y + 12, -72),
						BLAU if i % 2 else PLASTIKGRUEN)
			else:
				for i: int in 3:
					_regalpaket(k, Vector3(x - 147 + i * 147, y + 12, -28),
						Vector3(134, 218 + i * 22, 245),
						[PAPPE, ROSA, OCKER][i])

			_b(k, Vector3(x, y - 11, -247),
				Vector3(140, 40, 6), PAPIER)
			_schrift(k, "%d CR" % (2 + (j + f * 3) % 9),
				Vector3(x, y - 11, -255), 16, DUNKEL)

		# 120-mm-Raster mit zwei getrennten Stabebenen.
		for dy: float in [92.0, 186.0]:
			_b(k, Vector3(0, y + dy, -224),
				Vector3(1452, 18, 16), STAHL, 2)

		for i: int in 11:
			var x: float = -600.0 + float(i) * 120.0
			_b(k, Vector3(x, y + 105, -208),
				Vector3(16, 182, 16), EISEN, 2)

	_b(k, Vector3(0, 1989, -220),
		Vector3(1452, 22, 48), GRUND)
	_schrift(k, "ALLES DA", Vector3(0, 1964, -249), 33, CREME)


static func _regaldose(
	k: MeshKit, p: Vector3, r: float, h: float, c: Color
) -> void:
	# Fuenf aufeinanderfolgende Koerper, keine Etikettenhuelse.
	var y: Array[float] = [0.0, 10.0, h * 0.35, h * 0.68, h - 10.0, h]
	var farben: Array[Color] = [ALU, c, CREME, c, ALU]

	for i: int in 5:
		var radius: float = r + 2.0 if i == 0 or i == 4 else r
		_rad(k, p + Y * ((y[i] + y[i + 1]) * 0.5),
			Y, radius, y[i + 1] - y[i], farben[i], 12)


static func _regalflasche(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)

	_mat(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(40, 0),
		Vector2(46, 9), Vector2(46, 62),
		Vector2(0, 62)
	]), 12)

	_rad(k, Y * 99, Y, 46, 74, CREME, 12)

	_mat(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 136), Vector2(46, 136),
		Vector2(46, 156), Vector2(40, 177),
		Vector2(20, 200), Vector2(18, 239),
		Vector2(0, 239)
	]), 12)

	_rad(k, Y * 249.75, Y, 23, 21.5, MESSING, 12)
	k.pop()


static func _regalpaket(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color
) -> void:
	var h: float = mass.y
	var z: float = -mass.z * 0.5

	_b(k, p + Y * ((h - 10.0) * 0.5),
		Vector3(mass.x, h - 10.0, mass.z), c, 3)

	_b(k, p + Vector3(0, h - 5.0, 0),
		Vector3(mass.x, 10, mass.z), BAND, 2)

	_b(k, p + Vector3(0, h * 0.5, z - 4),
		Vector3(mass.x * 0.71, h * 0.38, 8), CREME)

	_b(k, p + Vector3(0, h * 0.5, z - 12),
		Vector3(mass.x * 0.44, h * 0.13, 8), BLAU)


# ---------------------------------------------------------------------------
# Pfandautomat
# ---------------------------------------------------------------------------

static func _pfand(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 395, 46, 0), Vector3(160, 92, 740), BRAUN, 8)
		_b(k, Vector3(s * 493, 980, 0), Vector3(14, 1820, 780), LACK)
		for z: float in [-338.0, 339.0]:
			_b(k, Vector3(s * 462, 982, z),
				Vector3(65, 1820, 66), GRUND, 6)

	_b(k, Vector3(0, 85, 0), Vector3(990, 22, 785), EISEN)
	_b(k, Vector3(0, 1890, 0), Vector3(1000, 20, 800), BRAUN, 4)
	_b(k, Vector3(0, 982, 393), Vector3(990, 1810, 14), ROST)

	# Geteilte Front um die Rücknahmeöffnung.
	_b(k, Vector3(0, 521, -354), Vector3(936, 864, 14), LACK)
	_b(k, Vector3(0, 1700, -354), Vector3(934, 365, 14), OCKER)
	_b(k, Vector3(-397, 1236, -354), Vector3(148, 582, 14), LACK)
	_b(k, Vector3(299, 1236, -354), Vector3(345, 582, 14), BRAUN)

	_rohr(k, Vector3(-103, 1236, -219), Z, 221, 280, 13, DUNKEL, 24)
	_ring(k, Vector3(-103, 1236, -361), Z, 210, 26, MESSING, 24)
	_rad(k, Vector3(-103, 1236, -81), Z, 209, 15, GUMMI, 20)
	_rad(k, Vector3(-103, 1423, -321), X, 21, 289, STAHL, 12)
	_b(k, Vector3(-103, 1310, -293),
		Vector3(293, 229, 12), EISEN, 3, Vector3(-14, 0, 0))
	_schrift(k, "HIER", Vector3(-103, 1300, -305), 50, CREME,
		Vector3(-14, 0, 0))

	_b(k, Vector3(295, 1337, -368), Vector3(273, 213, 37), DUNKEL, 5)
	_b(k, Vector3(295, 1337, -387), Vector3(246, 187, 7), BILD)
	_schrift(k, "2 CR", Vector3(295, 1370, -392), 53, GRUEN)
	for i: int in 3:
		_b(k, Vector3(275, 1318 - i * 23, -391),
			Vector3(160 - i * 21, 6, 4), GRUEN)

	_b(k, Vector3(291, 1078, -367), Vector3(269, 129, 42), EISEN, 5)
	_b(k, Vector3(291, 1106, -389), Vector3(207, 23, 11), SCHWARZ)
	_b(k, Vector3(291, 1048, -391), Vector3(167, 127, 3), PAPIER,
		0, Vector3(5, 0, 0))
	for i: int in 5:
		_b(k, Vector3(285, 1080 - i * 17, -395),
			Vector3(106 - (i % 2) * 37, 3, 3), DUNKEL)

	_b(k, Vector3(0, 1710, -366), Vector3(820, 211, 20), GRUND)
	_schrift(k, "PFAND", Vector3(0, 1710, -378), 135, CREME)
	_flicken(k, Vector3(-260, 417, -364), 301, 213, BRAUN)
	_zettel(k, Vector3(158, 724, -363), 411, 168, "NUR LEER", -7)
	_zettel(k, Vector3(-199, 850, -363), 249, 91, "KEIN GLAS", 5)

	for x: float in [-408.0, 408.0]:
		for y: float in [143.0, 890.0, 1812.0]:
			_bolzen(k, Vector3(x, y, -363), -Z, 14)

	for i: int in 8:
		_b(k, Vector3(230, 230 + i * 32, -368),
			Vector3(320, 16, 22), DUNKEL, 3)


# ---------------------------------------------------------------------------
# Obststeige
# ---------------------------------------------------------------------------

static func _steige(
	k: MeshKit, tiefe: float, hoehe: float, c: Color
) -> void:
	for i: int in 5:
		var z := (-0.4 + float(i) * 0.2) * tiefe
		_b(k, Vector3(0, 9, z),
			Vector3(590, 18, tiefe * 0.192), HOLZ if i % 2 else HOLZHELL)

	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 279, hoehe * 0.5, q * (tiefe * 0.5 - 21)),
				Vector3(42, hoehe, 42), HOLZDUNKEL)
		for i: int in 2:
			var y := 42.0 + float(i) * (hoehe - 80.0)
			_b(k, Vector3(0, y, s * (tiefe * 0.5 - 7)),
				Vector3(591, 64, 14), c)
			_b(k, Vector3(s * 293, y, 0),
				Vector3(14, 62, tiefe - 12), HOLZ)
			for x: float in [-278.0, 278.0]:
				_rad(k, Vector3(x, y, s * (tiefe * 0.5 - 3)),
					Z, 5, 6, STAHL, 6)

	_b(k, Vector3(0, 41, -tiefe * 0.5 + 2),
		Vector3(215, 48, 7), PAPIER)


static func _frucht(k: MeshKit, p: Vector3, zitrone: bool, gruen: bool) -> void:
	if zitrone:
		_kugel(k, p, Vector3(48, 41, 42), ZITRONE, 9, 5)
		for s: float in [-1.0, 1.0]:
			_rad(k, p + X * 45 * s, X, 8, 12, OCKER, 6)
	else:
		var c := APFELGRUEN if gruen else APFEL
		_kugel(k, p, Vector3(48, 46, 47), c, 10, 6)
		_stab(k, p + Y * 36, p + Vector3(5, 58, 0), 3, HOLZDUNKEL, 5)
		_b(k, p + Vector3(10, 52, 0),
			Vector3(22, 4, 12), APFELGRUEN, 0, Vector3(0, 10, 18))


static func _obst(k: MeshKit) -> void:
	_steige(k, 400, 235, HOLZHELL)

	for j: int in 3:
		for i: int in 5:
			var p := Vector3(-210 + i * 105, 62, -110 + j * 110)
			_frucht(k, p, (i + j) % 3 == 0, i % 3 == 1)

	for j: int in 2:
		for i: int in 4:
			var p := Vector3(-157 + i * 105, 144, -55 + j * 110)
			_frucht(k, p, (i + j) % 2 == 0, j == 1)

	for i: int in 3:
		_frucht(k, Vector3(-105 + i * 105, 226, 0), i == 1, false)

	# Locker über die oberste Lage gespanntes feinmaschiges Netz.
	for i: int in 11:
		var x := -270.0 + float(i) * 54.0
		var linie := PackedVector3Array()
		for j: int in 7:
			var z := -182.0 + float(j) * 60.6667
			var y := 222 + 74 * (1.0 - absf(x) / 280.0) * sin(PI * float(j) / 6.0)
			linie.push_back(Vector3(x, y, z))
		_leitung(k, linie, 3.5, SEIL, 5)

	for j: int in 7:
		var z := -182.0 + float(j) * 60.6667
		var linie := PackedVector3Array()
		for i: int in 11:
			var x := -270.0 + float(i) * 54.0
			var y := 222 + 74 * (1.0 - absf(x) / 280.0) * sin(PI * float(j) / 6.0)
			linie.push_back(Vector3(x, y, z))
		_leitung(k, linie, 3.5, BAND, 5)

	_schrift(k, "FRISCH", Vector3(0, 42, -203), 29, BRAUN)


# ---------------------------------------------------------------------------
# Aufgeklapptes Ramschmagazin
# ---------------------------------------------------------------------------

static func _druck(
	k: MeshKit, x: float, y: float, z: float,
	w: float, t: float, c: Color
) -> void:
	_b(k, Vector3(x, y, z), Vector3(w, 0.8, t), c)


static func _magazin(k: MeshKit) -> void:
	# Titelseite und Rückseite liegen außen unter den Innenseiten.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 74, 10, 0), Vector3(0, 0, -s * 5))
		var umschlag := BLAU if s < 0 else STOFFROT

		_b(k, Vector3(0, 0, 0), Vector3(148, 2, 220), umschlag)
		_b(k, Vector3(0, 2, 0), Vector3(146, 3, 217), CREME)
		_b(k, Vector3(0, 4, 0), Vector3(144, 2, 214), PAPIER)

		# Außendruck.
		_druck(k, 0, -1.3, 8, 113, 124, PLASTIKBLAU)
		_druck(k, -16, -1.7, 22, 52, 53, OCKER)
		_schrift(k, "ORBIT", Vector3(0, -1.5, -77), 25,
			CREME, Vector3(-90, 0, 0))

		# Zweispaltiger Innendruck.
		_druck(k, 0, 5.3, -81, 122, 18, umschlag)
		_druck(k, -25, 5.4, -25, 67, 68, PLASTIKBLAU)
		_druck(k, -35, 5.9, -35, 31, 33, PLASTIKGELB)
		_druck(k, -13, 6.1, -9, 35, 18, ROSA)

		for i: int in 9:
			_druck(k, 35, 5.5, -56 + i * 7,
				43 - (i % 3) * 4, 2, DUNKEL)
		for i: int in 8:
			_druck(k, -3, 5.5, 23 + i * 8,
				116 - (i % 4) * 7, 2.5, EISEN)
		_schrift(k, "7" if s < 0 else "8",
			Vector3(s * 52, 5.7, 94), 9, BRAUN, Vector3(90, 0, 0))
		k.pop()

	_rad(k, Vector3(0, 17, 0), Z, 7, 218, HOLZDUNKEL, 8)
	for z: float in [-56.0, 56.0]:
		_leitung(k, PackedVector3Array([
			Vector3(-8, 15, z), Vector3(-6, 24, z),
			Vector3(6, 24, z), Vector3(8, 15, z),
		]), 1.5, STAHL, 5)

	# Ausgefranste, umgeschlagene Ecke am rechten Blatt.
	for i: int in 5:
		_b(k, Vector3(119 + i * 5, 12 + i * 2.4, 96 - i * 3),
			Vector3(8, 2, 23 - i * 3), CREME, 0,
			Vector3(-18, 0, 21))


# ---------------------------------------------------------------------------
# Sofortbildkamera
# ---------------------------------------------------------------------------

static func _kamera(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 49, 37), Vector3(166, 98, 120), 8, CREME)
	_b(k, Vector3(0, 19, 36), Vector3(173, 34, 124), DUNKEL, 6)
	_b(k, Vector3(0, 64, -25), Vector3(158, 65, 12), BLAU, 4)

	_rad(k, Vector3(-13, 65, -38), Z, 32, 29, SCHWARZ, 16)
	_ring(k, Vector3(-13, 65, -53), Z, 27, 4, ALU, 16, 5)
	_rad(k, Vector3(-13, 65, -54), Z, 21, 7, GLAS, 16)
	_rad(k, Vector3(-13, 65, -58), Z, 13, 4, BILD, 12)
	_rad(k, Vector3(56, 68, -34), Z, 12, 15, PLASTIKROT, 10)

	_b(k, Vector3(-43, 116, 22), Vector3(74, 48, 50), DUNKEL, 4)
	_b(k, Vector3(-43, 116, -5), Vector3(65, 36, 8), BLITZ, 2)
	for i: int in 5:
		_b(k, Vector3(-67 + i * 12, 116, -10),
			Vector3(3, 31, 3), WEISS)

	_b(k, Vector3(38, 109, 46), Vector3(61, 29, 51), SCHWARZ, 3)
	_b(k, Vector3(38, 109, 19), Vector3(45, 18, 6), GLAS)
	_rad(k, Vector3(63, 101, 2), Y, 13, 17, ROT, 10)

	# Fotoausgabe und halb ausgeworfenes Bild.
	_b(k, Vector3(0, 17, -29), Vector3(134, 16, 15), SCHWARZ)
	_b(k, Vector3(0, 16, -64), Vector3(114, 3, 72), PAPIER)
	_b(k, Vector3(0, 18, -62), Vector3(99, 2, 53), BLAU)
	_b(k, Vector3(-11, 19, -64), Vector3(54, 2, 24), STOFFROT)
	_rad(k, Vector3(27, 20, -73), Y, 9, 2, ZITRONE, 10)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 82, 59, 49), Vector3(14, 28, 24), EISEN)
	_leitung(k, PackedVector3Array([
		Vector3(-83, 59, 49), Vector3(-87, 30, 78),
		Vector3(-66, 10, 94), Vector3(-20, 5, 96),
		Vector3(42, 7, 95), Vector3(82, 26, 82),
		Vector3(84, 60, 48),
	]), 3, GUMMI, 6)


# ---------------------------------------------------------------------------
# Plastikspielzeug
# ---------------------------------------------------------------------------

static func _spielzeug(k: MeshKit) -> void:
	_steige(k, 500, 143, BRAUN)
	_schrift(k, "SPIEL", Vector3(0, 42, -253), 27, ROT)

	# Kleines, völlig unbrauchbares Raumschiff.
	k.push(Vector3(-148, 80, -92), Vector3(0, -12, 0))
	_kugel(k, Vector3(0, 0, 0), Vector3(45, 40, 105), PLASTIKBLAU)
	_b(k, Vector3(0, -12, 15), Vector3(205, 17, 77), PLASTIKROT, 6)
	_kugel(k, Vector3(0, 30, -19), Vector3(33, 25, 41), GLAS)
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 50, -9, 55), Z, 23, 79, PLASTIKGELB, 10)
		_b(k, Vector3(s * 66, 11, 50),
			Vector3(10, 65, 47), PLASTIKBLAU, 3, Vector3(19, 0, 0))
	k.pop()

	# Gummiente.
	_kugel(k, Vector3(116, 91, -103),
		Vector3(82, 73, 94), PLASTIKGELB)
	_kugel(k, Vector3(116, 171, -139),
		Vector3(54, 57, 54), PLASTIKGELB)
	_kugel(k, Vector3(116, 155, -190),
		Vector3(48, 15, 30), ORANGE, 10, 5)
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(116 + s * 26, 183, -184), Z, 8, 9, SCHWARZ, 8)
		_kugel(k, Vector3(116 + s * 65, 99, -82),
			Vector3(24, 39, 52), ORANGE, 8, 5)

	# Ball mit zwei aufgesetzten Farbringen.
	_kugel(k, Vector3(-157, 118, 116), Vector3(101, 101, 101), PLASTIKROT)
	_ring(k, Vector3(-157, 118, 116), Y, 99, 5, CREME, 16, 5)
	_ring(k, Vector3(-157, 118, 116), X, 99, 5, PLASTIKGELB, 16, 5)

	# Kreisel mit Holzstift.
	_rad(k, Vector3(40, 82, 112), Y, 12, 130, HOLZ, 8)
	_mat(k, PLASTIKGRUEN)
	k.push(Vector3(40, 91, 112))
	k.lathe(PackedVector2Array([
		Vector2(0, -58), Vector2(20, -40),
		Vector2(73, 3), Vector2(78, 20),
		Vector2(58, 34), Vector2(0, 43),
	]), 14)
	k.pop()
	_ring(k, Vector3(40, 110, 112), Y, 75, 6, PLASTIKGELB, 14, 5)
	_rad(k, Vector3(40, 161, 112), Y, 17, 55, PLASTIKROT, 10)

	# Zahnradfigur mit viel zu großen Schuhen.
	k.push(Vector3(194, 0, 104))
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 34, 37, -8), Vector3(57, 40, 85), PLASTIKBLAU, 9)
		_rad(k, Vector3(s * 30, 83, 0), Y, 13, 76, PLASTIKGELB, 8)
		_stab(k, Vector3(s * 39, 157, 0),
			Vector3(s * 74, 190, -20), 11, ROSA)
		_kugel(k, Vector3(s * 73, 191, -20), Vector3.ONE * 17, CREME, 8, 4)
	_rad(k, Vector3(0, 145, 0), Z, 55, 51, PLASTIKGRUEN, 12)
	for i: int in 10:
		var a := TAU * float(i) / 10.0
		_b(k, Vector3(sin(a) * 55, 145 + cos(a) * 55, 0),
			Vector3(18, 23, 44), PLASTIKGRUEN, 2,
			Vector3(0, 0, -rad_to_deg(a)))
	_rad(k, Vector3(0, 201, 0), Y, 15, 57, MESSING)
	_kugel(k, Vector3(0, 250, 0), Vector3(48, 50, 44), CREME)
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 17, 257, -40), Z, 7, 9, SCHWARZ, 8)
	_b(k, Vector3(0, 234, -42), Vector3(29, 6, 6), ROT)
	k.pop()


# ---------------------------------------------------------------------------
# Dekorationskiste
# ---------------------------------------------------------------------------

static func _deko(k: MeshKit) -> void:
	_steige(k, 500, 155, HOLZHELL)
	_schrift(k, "DEKO", Vector3(0, 42, -253), 28, BLAU)

	# Schneekugel mit winzigem Haus und Baum.
	_rad(k, Vector3(-149, 51, -107), Y, 104, 66, BRAUN, 16, 5)
	_rad(k, Vector3(-149, 82, -107), Y, 99, 16, MESSING, 16)
	_glaskugel(k, Vector3(-149, 162, -107), 95)
	_rad(k, Vector3(-149, 91, -107), Y, 67, 17, WEISS, 12)
	_b(k, Vector3(-165, 117, -105), Vector3(47, 45, 42), CREME)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(-165 + s * 15, 143, -105),
			Vector3(39, 8, 52), ROT, 0, Vector3(0, 0, -s * 31))
	_rad(k, Vector3(-111, 121, -116), Y, 7, 53, HOLZ, 6)
	_kugel(k, Vector3(-111, 146, -116), Vector3(20, 34, 20),
		PLASTIKGRUEN, 8, 5)

	# Lavalampe mit farbigen Wachstropfen.
	k.push(Vector3(12, 17, 122))
	_rad(k, Y * 36, Y, 65, 72, ALU, 14, 5)
	_mat(k, GLAS)
	k.lathe(PackedVector2Array([
		Vector2(49, 60), Vector2(59, 78),
		Vector2(60, 128), Vector2(35, 290),
		Vector2(31, 301), Vector2(27, 301),
		Vector2(31, 289), Vector2(56, 128),
		Vector2(55, 80), Vector2(45, 60),
		Vector2(49, 60),
	]), 16)
	_rad(k, Y * 318, Y, 39, 48, ALU, 14)
	_rad(k, Y * 343, Y, 30, 11, MESSING, 12)
	_kugel(k, Vector3(0, 112, 0), Vector3(44, 47, 44), ROSA)
	_kugel(k, Vector3(5, 170, 0), Vector3(26, 39, 26), PLASTIKROT)
	_kugel(k, Vector3(-5, 225, 0), Vector3(21, 31, 21), ROSA)
	_kugel(k, Vector3(0, 268, 0), Vector3(15, 24, 15), PLASTIKROT)
	k.pop()

	# Wackelkopf mit kurzer sichtbarer Drahtfeder.
	_rad(k, Vector3(146, 35, -101), Y, 76, 34, BLAU, 14)
	_kugel(k, Vector3(146, 104, -101), Vector3(53, 65, 49), PLASTIKBLAU)
	var feder := PackedVector3Array()
	for i: int in 25:
		var a := float(i) * PI / 3.0
		feder.push_back(Vector3(146 + cos(a) * 14, 151 + i * 2.5,
			-101 + sin(a) * 14))
	_leitung(k, feder, 4, STAHL, 5)
	_kugel(k, Vector3(146, 251, -101), Vector3(70, 65, 64), CREME)
	_rad(k, Vector3(146, 303, -101), Y, 75, 16, LILA, 14)
	_rad(k, Vector3(146, 326, -101), Y, 50, 41, LILA, 14)
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(146 + s * 25, 258, -158), Z, 10, 11, DUNKEL, 8)
	_b(k, Vector3(146, 234, -163), Vector3(33, 8, 9), ROT)

	# Postkartenständer mit drei verschiedenen Druckmotiven.
	_b(k, Vector3(-162, 34, 125), Vector3(178, 35, 122), HOLZ)
	_rad(k, Vector3(-162, 212, 157), Y, 10, 376, MESSING, 8)
	for i: int in 3:
		var y := 128.0 + i * 101.0
		_b(k, Vector3(-162, y, 142), Vector3(146, 96, 7), PAPIER)
		_b(k, Vector3(-162, y, 137), Vector3(128, 78, 4),
			[BLAU, LILA, STOFFROT][i])
		_rad(k, Vector3(-194, y + 12, 133), Z, 20, 6, PLASTIKGELB, 10)
		_b(k, Vector3(-149, y - 19, 132),
			Vector3(89, 15, 5), CREME, 0, Vector3(0, 0, 9))
		_stab(k, Vector3(-238, y - 43, 128),
			Vector3(-86, y - 43, 128), 6, MESSING)

	# Leerer Messinghalter mit einem kurzen Kerzenrest.
	_rad(k, Vector3(192, 34, 133), Y, 65, 32, MESSING, 14)
	_rad(k, Vector3(192, 102, 133), Y, 16, 121, MESSING, 10)
	_rad(k, Vector3(192, 158, 133), Y, 51, 19, MESSING, 14)
	_rohr(k, Vector3(192, 184, 133), Y, 31, 51, 7, MESSING, 12)
	_rad(k, Vector3(192, 207, 133), Y, 25, 87, WACHS, 12)
	_rad(k, Vector3(192, 253, 133), Y, 3, 17, SCHWARZ, 6)


# ---------------------------------------------------------------------------
# Wasserspender
# ---------------------------------------------------------------------------

static func _wasser(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for z: float in [-173.0, 173.0]:
			_rad(k, Vector3(s * 172, 20, z), Y, 34, 40, GUMMI, 10)

	_b(k, Vector3(0, 55, 0), Vector3(500, 48, 500), BRAUN, 7)
	_b(k, Vector3(0, 471, 215), Vector3(447, 804, 14), GRUND)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 213, 470, 0), Vector3(14, 800, 433), LACK)
		_b(k, Vector3(s * 196, 470, -195),
			Vector3(39, 798, 43), BRAUN, 4)

	_b(k, Vector3(0, 309, -201), Vector3(407, 478, 12), LACK)
	_b(k, Vector3(0, 791, -201), Vector3(407, 147, 12), LACK)
	_b(k, Vector3(0, 633, -58), Vector3(398, 192, 12), EISEN)
	_b(k, Vector3(0, 544, -148), Vector3(407, 23, 191), STAHL, 3)
	for i: int in 12:
		_b(k, Vector3(-159 + i * 29, 558, -157),
			Vector3(13, 11, 154), DUNKEL)

	_b(k, Vector3(0, 866, 0), Vector3(473, 40, 469), CREME, 8)
	_rad(k, Vector3(0, 905, 18), Y, 126, 67, DUNKEL, 18)
	_rohr(k, Vector3(0, 938, 18), Y, 109, 62, 22, ALU, 16)

	# Vier Millimeter starke, geschlossene Kanisterwand.
	k.push(Vector3(0, 0, 18))
	_mat(k, GLAS)
	k.lathe(PackedVector2Array([
		Vector2(71, 926),
		Vector2(75, 926),
		Vector2(75, 988),
		Vector2(158, 1032),
		Vector2(191, 1080),
		Vector2(195, 1418),
		Vector2(180, 1473),
		Vector2(143, 1500),
		Vector2(0, 1500),
		Vector2(0, 1496),
		Vector2(141, 1496),
		Vector2(176, 1470),
		Vector2(191, 1417),
		Vector2(187, 1082),
		Vector2(155, 1035),
		Vector2(71, 991),
		Vector2(71, 926),
	]), 24)

	# Der Pegel endet deutlich unter der oberen Schulter.
	_mat(k, WASSER)
	k.lathe(PackedVector2Array([
		Vector2(0, 939),
		Vector2(67, 939),
		Vector2(67, 995),
		Vector2(151, 1042),
		Vector2(180, 1088),
		Vector2(183, 1288),
		Vector2(0, 1288),
	]), 20)

	for y: float in [1103.0, 1395.0]:
		_ring(k, Y * y, Y, 192, 9, GLAS, 20, 5)
	_ring(k, Y * 1288, Y, 184, 5, WASSER, 20, 5)
	k.pop()

	# Hahn und Hebel.
	_rad(k, Vector3(-47, 741, -163), Z, 28, 203, MESSING, 12)
	ones_hahn(k)
	_b(k, Vector3(-47, 783, -215), Vector3(83, 18, 43), BLAU, 5)
	_rad(k, Vector3(-47, 763, -215), Y, 12, 42, STAHL, 8)

	# Seitlich eingebauter Stapelspender für Pappbecher.
	_b(k, Vector3(161, 621, -114), Vector3(67, 271, 125), BRAUN, 5)
	_rohr(k, Vector3(155, 625, -177), Y, 63, 227, 8, ALU, 14)
	for i: int in 5:
		var y := 501.0 + i * 24.0
		_rohr(k, Vector3(155, y, -177), Y,
			46 + i * 1.5, 33, 5, CREME, 12)

	_zettel(k, Vector3(0, 376, -209), 289, 126, "1 BECHER", -3)
	_schrift(k, "HBS", Vector3(0, 193, -209), 62, CREME)
	for i: int in 5:
		_b(k, Vector3(0, 104 + i * 13, -209),
			Vector3(276, 6, 8), DUNKEL)


static func ones_hahn(k: MeshKit) -> void:
	_rad(k, Vector3(-47, 707, -225), Y, 22, 82, MESSING, 12)
	_rohr(k, Vector3(-47, 664, -225), Y, 24, 32, 7, STAHL, 12)


# ---------------------------------------------------------------------------
# Leuchtschild
# ---------------------------------------------------------------------------

static func _schild(k: MeshKit) -> void:
	# Dünne Rückwand und die beiden Haltearme zur Bordwand.
	_b(k, Vector3(0, 300, 6), Vector3(1580, 570, 12), GRUND)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 580, 300, 26),
			Vector3(92, 490, 48), BRAUN, 4)
		_b(k, Vector3(s * 580, 300, 43),
			Vector3(166, 220, 14), EISEN)
		for y: float in [114.0, 488.0]:
			_bolzen(k, Vector3(s * 580, y, 2), -Z, 13)

		_b(k, Vector3(s * 778, 300, -8),
			Vector3(44, 600, 54), LACK, 5)
		_b(k, Vector3(0, 22 + (s + 1.0) * 278.0, -7),
			Vector3(1570, 44, 56), LACK, 5)

	_b(k, Vector3(0, 303, -4), Vector3(1510, 428, 15), BRAUN)
	_b(k, Vector3(0, 303, -14), Vector3(1480, 403, 10), DUNKEL)

	# Getrennte Messingbuchstaben auf einer alten Emaillefläche.
	var wort := "KOLONIAL"
	for i: int in wort.length():
		var x := -612.5 + float(i) * 175.0
		_b(k, Vector3(x, 305, -19),
			Vector3(164, 259, 11), GRUND if i == 5 else BRAUN, 4)
		_schrift(k, wort.substr(i, 1), Vector3(x, 309, -26),
			178, MESSING)

		# Einzelne Fassungen, die sechste ist dunkel und schief.
		var defekt := i == 5
		var p := Vector3(x, 490, -23)
		_rad(k, p, Z, 29, 23, EISEN, 12)
		if defekt:
			_rad(k, p - Z * 12, Vector3(0.17, 0.08, 1),
				22, 15, SCHWARZ, 10)
			_stab(k, p + Vector3(-8, -9, -13),
				p + Vector3(9, 8, -18), 3, KUPFER, 5)
		else:
			_rad(k, p - Z * 14, Z, 21, 22, LICHT, 12, 4)
			_ring(k, p - Z * 11, Z, 23, 4, MESSING, 12, 5)

		_rad(k, Vector3(x, 113, -25), Z, 19, 17, EISEN, 10)
		_rad(k, Vector3(x, 113, -36), Z, 14, 17,
			LICHT if i % 2 == 0 else LAMPE_FARBE(), 10)

	_b(k, Vector3(0, 159, -24), Vector3(1411, 10, 12), MESSING)
	_b(k, Vector3(0, 444, -24), Vector3(1411, 10, 12), MESSING)

	for s: float in [-1.0, 1.0]:
		for y: float in [55.0, 545.0]:
			_bolzen(k, Vector3(s * 751, y, -30), -Z, 13)

	_flicken(k, Vector3(-660, 54, -26), 128, 40, ROST)
	_zettel(k, Vector3(576, 59, -29), 257, 55, "OFFEN", 2)


static func LAMPE_FARBE() -> Color:
	return Color("efbc73")

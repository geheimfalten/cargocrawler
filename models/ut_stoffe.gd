extends RefCounted

## Erde und Wasser für die Arbeits- und Handelsschiffe.
## Ausschließlich Geometrie. Zerfall, Pegeländerung, Strömung und
## Verschmelzen der Blasen übernimmt später das Spiel.
##
## Erde besteht aus verwachsenen, einzeln schneidbaren Körpern.
## Wasserblasen haben ihren Ursprung im Kugelmittelpunkt.
## Sichtrohre bleiben innen frei. Die gerade Strecke verläuft entlang X.
## Der Bogen verbindet die linke Stirnseite mit der oberen Stirnseite.
##
## Maße der Bauhilfen in Millimetern, Ausgabe in Metern.
## +Y oben, Vorderseite -Z, Montagefläche +Z.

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
const BAND := Color("b6ac8b")
const GLAS := Color("a5c8cc")
const GLASRAND := Color("729aa3")
const BILD := Color("122124")
const GRUEN := Color("80d995")
const BLAU := Color("42677d")
const WASSER := Color("75b9d1")
const WASSERHELL := Color("b4e1eb")
const WASSERTIEF := Color("579bb9")
const ERDE := Color("6b4a32")
const ERDEDUNKEL := Color("5a3d28")
const ERDEHELL := Color("80603f")
const LEHM := Color("92704c")
const HUMUS := Color("493323")
const STEIN := Color("878078")
const STEINHELL := Color("aaa193")
const STEINDUNKEL := Color("625e56")
const WURZEL := Color("ae8659")
const FASER := Color("c4a477")
const SACK := Color("b1a17c")
const SACKHELL := Color("c7b995")
const SACKDUNKEL := Color("877655")
const SACKGRUEN := Color("617b50")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_erdbrocken",
		"ut_erdbrocken_gross",
		"ut_erdsack",
		"ut_wasserblase_klein",
		"ut_wasserblase_gross",
		"ut_wassertank_sichtglas",
		"ut_sichtrohr_gerade",
		"ut_sichtrohr_bogen",
		"ut_saugduese",
		"ut_auffangbecken",
		"ut_wasserventil_hand",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_erdbrocken":
			_brocken(k, false)
		"ut_erdbrocken_gross":
			_brocken(k, true)
		"ut_erdsack":
			_erdsack(k)
		"ut_wasserblase_klein":
			_blase(k, false)
		"ut_wasserblase_gross":
			_blase(k, true)
		"ut_wassertank_sichtglas":
			_tank(k)
		"ut_sichtrohr_gerade":
			_gerade(k)
		"ut_sichtrohr_bogen":
			_bogen(k)
		"ut_saugduese":
			_duese(k)
		"ut_auffangbecken":
			_becken(k)
		"ut_wasserventil_hand":
			_handventil(k)
		_:
			push_error("Unbekanntes Stoffmodell: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstoffe und geschlossene Grundformen
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [ERDE, ERDEDUNKEL, ERDEHELL, LEHM, HUMUS]:
		k.mat(c, 0.0, 0.98)
	elif c in [STEIN, STEINHELL, STEINDUNKEL]:
		k.mat(c, 0.03, 0.89)
	elif c in [WURZEL, FASER, SACK, SACKHELL, SACKDUNKEL, SACKGRUEN]:
		k.mat(c, 0.0, 0.91)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ]:
		k.mat(c, 0.04, 0.81)
	elif c in [GLAS, GLASRAND]:
		k.mat(c, 0.18, 0.12)
	elif c in [WASSER, WASSERHELL, WASSERTIEF]:
		k.mat(c, 0.02, 0.055)
	elif c in [GRUEN, BILD]:
		k.mat(c, 0.12, 0.22)
	else:
		k.mat(c, 0.06, 0.72)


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
	r: float, c: Color, n := 7, zugabe := 5.0
) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + zugabe, c, n)


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color,
	n := 16, seiten := 6
) -> void:
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.torus(r, draht, n, seiten)
	k.pop()


static func _rohr(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, wand: float, c: Color, n := 16
) -> void:
	var innen := maxf(1.0, r - wand)
	var t := h * 0.5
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


static func _leitung(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color, n := 6
) -> void:
	if punkte.size() < 2:
		return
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
	k: MeshKit, p: Vector3, achse: Vector3,
	r := 11.0, c := STAHL
) -> void:
	var d := achse.normalized()
	_rad(k, p, d, r * 1.32, 7, DUNKEL, 10)
	_rad(k, p + d * 4, d, r, 12, c, 6)


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float, c: Color
) -> void:
	_b(k, p, Vector3(w, h, 12), c)
	for s: float in [-1.0, 1.0]:
		_stab(k, p + Vector3(-w * 0.47, s * h * 0.47, -5),
			p + Vector3(w * 0.47, s * h * 0.47, -5), 5, NAHT, 6)
		_stab(k, p + Vector3(s * w * 0.47, -h * 0.45, -5),
			p + Vector3(s * w * 0.47, h * 0.45, -5), 5, NAHT, 6)


static func _zettel(
	k: MeshKit, p: Vector3, w: float, h: float,
	text: String, winkel := -4.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_b(k, Vector3.ZERO, Vector3(w, h, 4), PAPIER)
	_b(k, Vector3(-w * 0.22, h * 0.42, -2),
		Vector3(w * 0.32, h * 0.19, 4), BAND, 0, Vector3(0, 0, 7))
	_b(k, Vector3(w * 0.29, -h * 0.42, -2),
		Vector3(w * 0.26, h * 0.18, 4), BAND, 0, Vector3(0, 0, -11))
	_schrift(k, text, Vector3(0, 0, -3),
		minf(h * 0.4, w / maxf(float(text.length()), 1.0)), DUNKEL)
	k.pop()


static func _warnung(
	k: MeshKit, p: Vector3, w: float, h: float, zahl: int
) -> void:
	_b(k, p, Vector3(w, h, 8), SCHWARZ)
	var schritt := w / float(zahl)
	for i: int in zahl:
		var x := -w * 0.5 + schritt * (float(i) + 0.5)
		_b(k, p + Vector3(x, 0, -4),
			Vector3(schritt * 0.44, h * 0.86, 7),
			GELB, 0, Vector3(0, 0, -19))


static func _kugel(
	k: MeshKit, p: Vector3, radien: Vector3,
	c: Color, n := 12, reihen := 8,
	rot := Vector3.ZERO
) -> void:
	var profil := PackedVector2Array()
	for i: int in range(reihen + 1):
		var a := -PI * 0.5 + PI * float(i) / float(reihen)
		profil.push_back(Vector2(maxf(0.0, cos(a)), sin(a)))
	profil[0] = Vector2(0, -1)
	profil[reihen] = Vector2(0, 1)

	_mat(k, c)
	k.push(p, rot, radien)
	k.lathe(profil, n, 180.0)
	k.pop()


# ---------------------------------------------------------------------------
# Erde
# ---------------------------------------------------------------------------

## Unregelmäßiger, kantiger Klumpen mit versetzten Schulterhöhen.
## Die wenigen Profilringe erzeugen deutlich erkennbare Bruchflächen.
static func _klumpen(
	k: MeshKit, p: Vector3, radien: Vector3,
	c: Color, art: int, rot := Vector3.ZERO
) -> void:
	var profil := PackedVector2Array()
	match art % 4:
		0:
			profil = PackedVector2Array([
				Vector2(0, -1),
				Vector2(0.65, -0.83),
				Vector2(1.0, -0.22),
				Vector2(0.91, 0.43),
				Vector2(0.56, 0.88),
				Vector2(0, 1),
			])
		1:
			profil = PackedVector2Array([
				Vector2(0, -1),
				Vector2(0.79, -0.71),
				Vector2(0.87, -0.37),
				Vector2(1, 0.28),
				Vector2(0.74, 0.66),
				Vector2(0, 1),
			])
		2:
			profil = PackedVector2Array([
				Vector2(0, -1),
				Vector2(0.46, -0.86),
				Vector2(0.96, -0.55),
				Vector2(1, 0.06),
				Vector2(0.58, 0.78),
				Vector2(0, 1),
			])
		_:
			profil = PackedVector2Array([
				Vector2(0, -1),
				Vector2(0.55, -0.91),
				Vector2(0.93, -0.45),
				Vector2(1.0, 0.44),
				Vector2(0.48, 0.94),
				Vector2(0, 1),
			])

	_mat(k, c)
	k.push(p, rot, radien)
	k.lathe(profil, 7 + art % 3, 18.0)
	k.pop()


static func _kruemel(
	k: MeshKit, p: Vector3, r: float, c: Color, nr: int
) -> void:
	_klumpen(k, p,
		Vector3(r, r * (0.66 + 0.12 * float(nr % 3)), r * 0.85),
		c, nr, Vector3(nr * 11 % 31, nr * 47 % 180, nr * 17 % 39))


static func _wurzel(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color
) -> void:
	_leitung(k, punkte, r, c, 5)
	for i: int in range(1, punkte.size() - 1):
		var p := punkte[i]
		var s := -1.0 if i % 2 == 0 else 1.0
		var q := p + Vector3(12 * s, -14, -5)
		_stab(k, p, q, r * 0.49, FASER, 5, 2)
		_stab(k, q, q + Vector3(7 * s, -13, 3),
			r * 0.29, FASER, 5, 2)


static func _brocken(k: MeshKit, gross: bool) -> void:
	if gross:
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 2.0)

	# Verwachsener Kern mit abgeflachter Standseite.
	_klumpen(k, Vector3(-18, 178, 7),
		Vector3(196, 178, 173), ERDE, 0)
	_klumpen(k, Vector3(86, 190, 23),
		Vector3(153, 151, 148), ERDEDUNKEL, 1, Vector3(4, 17, -8))
	_klumpen(k, Vector3(-124, 222, -22),
		Vector3(126, 117, 153), ERDEHELL, 2)
	_klumpen(k, Vector3(15, 290, -27),
		Vector3(145, 110, 125), ERDE, 3)
	_klumpen(k, Vector3(23, 164, -112),
		Vector3(153, 119, 113), ERDEDUNKEL, 1)
	_klumpen(k, Vector3(-45, 154, 111),
		Vector3(135, 120, 114), ERDEHELL, 2)
	_klumpen(k, Vector3(142, 128, -28),
		Vector3(108, 94, 103), ERDE, 0)

	# Gröbere, noch am Mutterboden haftende Krümel.
	var farben: Array[Color] = [ERDE, ERDEDUNKEL, ERDEHELL, LEHM, HUMUS]
	for i: int in 18:
		var a := TAU * float(i) / 18.0
		var r := 23.0 + float((i * 13) % 17)
		var p := Vector3(
			cos(a) * (189.0 + float(i % 3) * 6.0),
			123.0 + float((i * 41) % 131),
			sin(a) * (167.0 + float(i % 4) * 4.0)
		)
		_kruemel(k, p, r, farben[i % farben.size()], i)

	for i: int in 10:
		var a := float(i) * 2.39996
		var radius := 32.0 + float(i % 4) * 24.0
		var p := Vector3(cos(a) * radius,
			362 - radius * 0.27, sin(a) * radius - 24)
		_kruemel(k, p, 17 + i % 4 * 3, farben[(i + 2) % 5], i + 2)

	# Eingelagerter Kies.
	_klumpen(k, Vector3(-98, 239, -157),
		Vector3(44, 32, 41), STEIN, 2, Vector3(11, 23, -14))
	_klumpen(k, Vector3(125, 269, -99),
		Vector3(52, 33, 39), STEINHELL, 1, Vector3(7, -15, 20))
	_klumpen(k, Vector3(138, 132, 118),
		Vector3(42, 34, 37), STEINDUNKEL, 3)
	_klumpen(k, Vector3(-133, 278, 80),
		Vector3(39, 38, 42), STEIN, 0)

	_wurzel(k, PackedVector3Array([
		Vector3(-109, 307, -108),
		Vector3(-142, 270, -145),
		Vector3(-151, 226, -159),
		Vector3(-134, 194, -175),
		Vector3(-145, 157, -158),
		Vector3(-120, 121, -152),
		Vector3(-103, 93, -150),
	]), 5.5, WURZEL)

	_wurzel(k, PackedVector3Array([
		Vector3(26, 369, -49),
		Vector3(46, 347, -91),
		Vector3(36, 319, -132),
		Vector3(65, 288, -145),
		Vector3(84, 259, -155),
	]), 4, FASER)

	if gross:
		_wurzelballen(k)
		k.pop()


static func _wurzelballen(k: MeshKit) -> void:
	_klumpen(k, Vector3(-21, 208, -159),
		Vector3(93, 88, 52), HUMUS, 2)
	_klumpen(k, Vector3(41, 186, -170),
		Vector3(66, 75, 38), ERDEHELL, 1)

	for i: int in 7:
		var a := float(i) * 0.78
		var x := -74.0 + float(i) * 23.0
		_wurzel(k, PackedVector3Array([
			Vector3(x * 0.3, 311, -121),
			Vector3(x, 281, -157),
			Vector3(x + sin(a) * 24, 242, -191),
			Vector3(x - cos(a) * 19, 210, -207),
			Vector3(x + 13, 164, -199),
			Vector3(x - 9, 131, -182),
			Vector3(x + sin(a) * 28, 102, -153),
		]), 3.5 + float(i % 3), WURZEL if i % 2 else FASER)

	for i: int in 6:
		var a := float(i) * 1.0472
		_kruemel(k, Vector3(118 * cos(a), 299, 112 * sin(a)),
			26, STEIN if i % 2 else STEINDUNKEL, i)


# ---------------------------------------------------------------------------
# Offener Erdsack
# ---------------------------------------------------------------------------

static func _erdsack(k: MeshKit) -> void:
	# Ovaler, dünnwandiger Sack. Der obere Rand bleibt offen.
	_mat(k, SACK)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.6))
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(181, 0),
		Vector2(221, 31),
		Vector2(242, 117),
		Vector2(250, 297),
		Vector2(243, 466),
		Vector2(226, 591),
		Vector2(205, 693),
		Vector2(217, 749),
		Vector2(209, 750),
		Vector2(197, 695),
		Vector2(218, 590),
		Vector2(235, 465),
		Vector2(242, 298),
		Vector2(234, 117),
		Vector2(213, 37),
		Vector2(177, 8),
		Vector2(0, 8),
	]), 20, 32.0)
	k.pop()

	# Doppelter Saum, schief umgeschlagene Ecken und Längsnähte.
	for s: float in [-1.0, 1.0]:
		_leitung(k, PackedVector3Array([
			Vector3(s * 179, 9, 0),
			Vector3(s * 233, 86, 0),
			Vector3(s * 244, 273, 0),
			Vector3(s * 235, 473, 0),
			Vector3(s * 217, 588, 0),
			Vector3(s * 204, 696, 0),
			Vector3(s * 216, 749, 0),
		]), 6, SACKDUNKEL)

		_b(k, Vector3(s * 184, 711, -50),
			Vector3(69, 84, 9), SACKHELL, 0,
			Vector3(8, s * 31, s * 9))

	for i: int in 16:
		var a := TAU * float(i) / 16.0
		var b := TAU * float(i + 1) / 16.0
		_stab(k, Vector3(cos(a) * 214, 746, sin(a) * 128),
			Vector3(cos(b) * 214, 746, sin(b) * 128),
			7, SACKDUNKEL, 6)

	# Geschlossener Erdkern mit überquellender Oberfläche.
	_mat(k, ERDEDUNKEL)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.6))
	k.lathe(PackedVector2Array([
		Vector2(0, 8),
		Vector2(174, 8),
		Vector2(205, 44),
		Vector2(231, 120),
		Vector2(238, 290),
		Vector2(231, 460),
		Vector2(214, 587),
		Vector2(192, 691),
		Vector2(196, 727),
		Vector2(149, 754),
		Vector2(0, 760),
	]), 16)
	k.pop()

	_klumpen(k, Vector3(-52, 747, 4),
		Vector3(117, 53, 87), ERDE, 0)
	_klumpen(k, Vector3(89, 737, 12),
		Vector3(99, 52, 80), ERDEHELL, 2)

	for i: int in 14:
		var a := float(i) * 2.39996
		var r := 40.0 + float(i % 4) * 33.0
		_kruemel(k, Vector3(cos(a) * r,
			765 - r * 0.13, sin(a) * r * 0.59),
			13 + i % 4 * 3, ERDE if i % 2 else ERDEDUNKEL, i)

	# Bedruckte Vorderseite folgt dem Bauch des Sacks.
	_b(k, Vector3(0, 317, -139), Vector3(296, 231, 8), SACKGRUEN, 3)
	_b(k, Vector3(0, 320, -144), Vector3(269, 196, 5), SACKHELL)
	_schrift(k, "ERDE", Vector3(0, 354, -148), 66, SACKGRUEN)
	_schrift(k, "20 L", Vector3(0, 275, -148), 39, BRAUN)

	_stab(k, Vector3(0, 439, -138),
		Vector3(0, 512, -128), 5, SACKGRUEN)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 27, 482, -134),
			Vector3(64, 21, 6), SACKGRUEN, 2,
			Vector3(0, 0, s * 28))

	for i: int in 5:
		_b(k, Vector3(-81 + i * 36, 92 + i % 2 * 4, -138),
			Vector3(29, 7, 5), SACKDUNKEL, 0, Vector3(0, 0, -7))


# ---------------------------------------------------------------------------
# Wasserblasen
# ---------------------------------------------------------------------------

## 24 Umfangssegmente, acht Breitengradabschnitte außen.
## Die innere Grenzfläche erhält weniger Segmente.
## Beide Kugeln besitzen denselben Mittelpunktbezug für die Spielphysik.
static func _blase(k: MeshKit, gross: bool) -> void:
	if gross:
		# Zwei leicht gegeneinander verzogene Oberflächen.
		_kugel(k, Vector3.ZERO,
			Vector3(400, 389, 395), WASSER, 24, 10)
		_kugel(k, Vector3(-11, 13, -9),
			Vector3(365, 350, 359), WASSERHELL, 16, 8,
			Vector3(5, 0, -7))
	else:
		_kugel(k, Vector3.ZERO,
			Vector3(150, 150, 150), WASSER, 24, 8)
		_kugel(k, Vector3(-4, 5, -3),
			Vector3(136, 136, 136), WASSERHELL, 16, 6)


# ---------------------------------------------------------------------------
# Sichtglastank
# ---------------------------------------------------------------------------

static func _tank(k: MeshKit) -> void:
	# Kufen und Bodenwanne.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 429, 42, 0),
			Vector3(157, 84, 1140), BRAUN, 6)
		_b(k, Vector3(s * 429, 12, 0),
			Vector3(184, 24, 1180), EISEN, 4)

	_b(k, Vector3(0, 85, 0), Vector3(1200, 14, 1200), GRUND)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 593, 143, 0),
			Vector3(14, 124, 1190), LACK)
		_b(k, Vector3(0, 143, s * 593),
			Vector3(1187, 124, 14), BRAUN)
		_b(k, Vector3(s * 573, 200, 0),
			Vector3(54, 25, 1190), EISEN)
		_b(k, Vector3(0, 200, s * 573),
			Vector3(1130, 25, 54), EISEN)

	# Vier tragende Ecken aus Winkelprofilen.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(k, Vector3(sx * 538, 780, sz * 507),
				Vector3(76, 1360, 14), BRAUN)
			_b(k, Vector3(sx * 569, 780, sz * 535),
				Vector3(14, 1360, 75), LACK)
			_b(k, Vector3(sx * 531, 780, sz * 564),
				Vector3(87, 1360, 15), LACK)
			for y: float in [232.0, 771.0, 1385.0]:
				_b(k, Vector3(sx * 535, y, sz * 536),
					Vector3(98, 67, 93), GRUND, 4)
				_bolzen(k, Vector3(sx * 535, y, sz * 584),
					Z * sz, 13)

	# Geschlossene Wanne aus sechs getrennten Wandbaugruppen.
	_b(k, Vector3(0, 192, 0), Vector3(1030, 12, 1020), EISEN)
	_b(k, Vector3(0, 1439, 0), Vector3(1060, 12, 1050), BRAUN)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 511, 817, 0),
			Vector3(12, 1250, 1028), LACK if s > 0 else BRAUN)
		for y: float in [325.0, 824.0, 1325.0]:
			_b(k, Vector3(s * 525, y, 0),
				Vector3(35, 56, 1050), GRUND)

	_b(k, Vector3(0, 818, 509), Vector3(1020, 1250, 12), GRUND)
	for x: float in [-300.0, 0.0, 300.0]:
		_b(k, Vector3(x, 818, 521), Vector3(44, 1230, 26), EISEN)

	# Frontöffnung mit tatsächlicher, vier Millimeter starker Scheibe.
	_b(k, Vector3(0, 299, -508), Vector3(1030, 218, 12), BRAUN)
	_b(k, Vector3(0, 1341, -508), Vector3(1030, 196, 12), LACK)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 451, 822, -508),
			Vector3(121, 865, 12), GRUND)
		_b(k, Vector3(s * 393, 820, -518),
			Vector3(35, 874, 22), GUMMI)
		_b(k, Vector3(s * 404, 820, -535),
			Vector3(42, 883, 25), STAHL)

	_b(k, Vector3(0, 820, -512),
		Vector3(801, 862, 4), GLAS)

	for y: float in [400.0, 1240.0]:
		_b(k, Vector3(0, y, -519),
			Vector3(829, 38, 25), GUMMI)
		_b(k, Vector3(0, y, -534),
			Vector3(846, 44, 25), STAHL)

	for s: float in [-1.0, 1.0]:
		for i: int in 6:
			_bolzen(k, Vector3(s * 405, 430 + i * 156, -549), -Z, 11)
		for x: float in [-260.0, 0.0, 260.0]:
			_bolzen(k, Vector3(x, 820 + s * 420, -549), -Z, 10)

	# Eigener geschlossener Füllkörper.
	# Behälterinnenraum von y = 198 bis 1433, halber Pegel bei 815,5.
	_b(k, Vector3(0, 506.75, 0),
		Vector3(1008, 617.5, 1004), WASSER, 3)

	# Pegellatte mit Halterungen, langen und kurzen Teilstrichen.
	_b(k, Vector3(311, 820, -535),
		Vector3(86, 843, 18), DUNKEL, 3)
	_b(k, Vector3(311, 820, -545),
		Vector3(69, 829, 7), CREME)

	for i: int in 21:
		var y := 433.0 + i * 38.5
		var lang := i % 5 == 0
		var w := 49.0 if lang else 25.0
		_b(k, Vector3(339 - w * 0.5, y, -549),
			Vector3(w, 4 if lang else 2.5, 4), DUNKEL)
		if lang:
			_schrift(k, str(i * 5), Vector3(302, y + 13, -551),
				14, BLAU)

	# Verstärkungsrahmen am oberen Ende.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 537, 1453, 0),
			Vector3(85, 61, 1140), BRAUN, 5)
		_b(k, Vector3(0, 1453, s * 537),
			Vector3(1110, 61, 85), LACK, 5)

	# Füllstutzen mit Bajonettdeckel.
	_rohr(k, Vector3(-217, 1491, 89), Y, 108, 109, 14, EISEN, 20)
	_rohr(k, Vector3(-217, 1535, 89), Y, 136, 33, 45, MESSING, 20)
	_rad(k, Vector3(-217, 1560, 89), Y, 121, 31, BRAUN, 18, 4)
	_b(k, Vector3(-217, 1581, 89), Vector3(147, 38, 39), STAHL, 5)

	for i: int in 6:
		var a := TAU * float(i) / 6.0
		_bolzen(k, Vector3(-217 + cos(a) * 119,
			1550, 89 + sin(a) * 119), Y, 8)

	# Entlüfter mit seitlichen Schlitzen.
	_rohr(k, Vector3(290, 1492, 185), Y, 41, 112, 8, STAHL, 12)
	_rad(k, Vector3(290, 1532, 185), Y, 66, 23, DUNKEL, 14)
	for i: int in 4:
		_rohr(k, Vector3(290, 1543 + i * 12, 185),
			Y, 62, 9, 29, EISEN, 14)
	_rad(k, Vector3(290, 1587, 185), Y, 70, 26, LACK, 16, 4)

	# Unterer Ablass mit Handrad und Anschluss.
	_rohr(k, Vector3(-193, 299, -543), Z, 58, 97, 12, MESSING)
	_rohr(k, Vector3(-193, 299, -584), Z, 75, 32, 31, EISEN)
	_rad(k, Vector3(-193, 348, -558), Y, 24, 106, MESSING)
	_handrad(k, Vector3(-193, 396, -558), Y, 66, 8, ROT)

	_schrift(k, "H2O", Vector3(-100, 1344, -517), 100, CREME)
	_zettel(k, Vector3(264, 1337, -517), 226, 104, "NUR WASSER", -3)
	_flicken(k, Vector3(303, 300, -516), 214, 112, ROST)
	_warnung(k, Vector3(0, 144, -596), 510, 41, 10)


# ---------------------------------------------------------------------------
# Sichtrohre
# ---------------------------------------------------------------------------

## Alle Flansche lassen einen freien Durchlass von 180 mm.
static func _flansch(
	k: MeshKit, p: Vector3, achse: Vector3,
	r := 150.0, innen := 90.0, dicke := 34.0
) -> void:
	k.push_dir(p, achse.normalized())

	_rohr(k, Vector3.ZERO, Y, r, dicke, r - innen, BRAUN, 24)
	_rohr(k, Y * (dicke * 0.5 - 2),
		Y, innen + 18, 9, 18, GUMMI, 20)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var q := Vector3(cos(a) * (r - 21), 0, sin(a) * (r - 21))
		_rad(k, q, Y, 10, dicke + 8, STAHL, 8)
		_rad(k, q - Y * (dicke * 0.5 + 2), Y, 14, 13, EISEN, 6)

	k.pop()


static func _schelle(k: MeshKit, p: Vector3, achse: Vector3) -> void:
	k.push_dir(p, achse.normalized())
	_rohr(k, Vector3.ZERO, Y, 114, 39, 17, EISEN, 20)
	_rohr(k, Vector3.ZERO, Y, 121, 22, 12, STAHL, 20)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, s * 14, 113), Vector3(71, 16, 49), BRAUN, 3)
	_rad(k, Vector3(0, 0, 124), Y, 10, 64, STAHL, 8)
	_rad(k, Vector3(0, -30, 124), Y, 15, 12, MESSING, 6)
	k.pop()


static func _gerade(k: MeshKit) -> void:
	var mitte := Vector3(0, 150, 0)

	# Durchgehende Glasröhre mit vier Millimetern Wandstärke.
	_rohr(k, mitte, X, 98, 1940, 4, GLAS, 24)

	# Rückwärtige Schutzschale aus schmalen gekanteten Blechen.
	# Der vordere Sektor bleibt über die gesamte Länge durchsichtig.
	for i: int in 9:
		var a := deg_to_rad(-100.0 + float(i) * 25.0)
		var p := mitte + Vector3(0, sin(a) * 102, cos(a) * 102)
		_b(k, p, Vector3(1900, 47, 10),
			BRAUN if i in [1, 7] else LACK,
			0, Vector3(-rad_to_deg(a), 0, 0))

	# Schlanke Schutzkanten oberhalb und unterhalb des Sichtstreifens.
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(-965, 150 + s * 91, -40),
			Vector3(965, 150 + s * 91, -40), 12, STAHL, 8)

	for s: float in [-1.0, 1.0]:
		_flansch(k, Vector3(s * 978, 150, 0), X * s)
		_rohr(k, Vector3(s * 931, 150, 0),
			X, 119, 77, 26, GRUND, 20)

	for x: float in [-665.0, -225.0, 225.0, 665.0]:
		_schelle(k, Vector3(x, 150, 0), X)
		_b(k, Vector3(x, 150, 133),
			Vector3(114, 139, 34), BRAUN, 4)
		for y: float in [104.0, 196.0]:
			_rad(k, Vector3(x, y, 142), Z, 12, 16, STAHL, 6)

	# Zwei Durchflussmarken am Rand der Scheibe.
	for x: float in [-460.0, 445.0]:
		_b(k, Vector3(x, 238, -54),
			Vector3(146, 25, 21), DUNKEL)
		_stab(k, Vector3(x - 51, 238, -65),
			Vector3(x + 44, 238, -65), 4, CREME, 5)
		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(x + 46, 238, -65),
				Vector3(x + 24, 238 + s * 10, -65), 4, CREME, 5)


## Mittellinie eines 90-Grad-Bogens mit Radius 600 mm.
static func _bogenpunkt(a: float) -> Vector3:
	return Vector3(-350 + 600 * sin(a), 750 - 600 * cos(a), 0)


static func _bogen(k: MeshKit) -> void:
	var segmente := 12
	var schritt := PI * 0.5 / float(segmente)

	# Kurze, offene Glasrohrsegmente bilden die durchgehende Kurve.
	for i: int in segmente:
		var a := float(i) * schritt
		var b := float(i + 1) * schritt
		var p := _bogenpunkt(a)
		var q := _bogenpunkt(b)
		var achse := (q - p).normalized()
		var mitte := (p + q) * 0.5
		var laenge := p.distance_to(q)
		_rohr(k, mitte, achse, 98, laenge + 14, 4, GLAS, 16)

		# Rückwärtige, segmentierte Stahlhalbschale.
		var radial := Vector3(sin((a + b) * 0.5), -cos((a + b) * 0.5), 0)
		for j: int in 5:
			var winkel := deg_to_rad(-72.0 + j * 36.0)
			var n := radial * sin(winkel) + Z * cos(winkel)
			var quer := n.cross(achse).normalized()
			var basis := Basis(achse, quer, n)
			_mat(k, BRAUN if i == 7 else LACK)
			k.push_x(Transform3D(basis, mitte + n * 102))
			k.box(Vector3(laenge + 15, 67, 10))
			k.pop()

	# Zwei durchgehende Leitprofile entlang der sichtbaren Vorderkante.
	for s: float in [-1.0, 1.0]:
		var punkte := PackedVector3Array()
		for i: int in range(segmente + 1):
			var a := i * schritt
			var radial := Vector3(sin(a), -cos(a), 0)
			punkte.push_back(_bogenpunkt(a) + radial * s * 86 - Z * 48)
		_leitung(k, punkte, 10, STAHL, 7)

	# Kurze gerade Anschlussenden.
	_rohr(k, Vector3(-365, 150, 0), X, 108, 63, 16, EISEN, 18)
	_rohr(k, Vector3(250, 765, 0), Y, 108, 63, 16, EISEN, 18)
	_flansch(k, Vector3(-378, 150, 0), -X)
	_flansch(k, Vector3(250, 778, 0), Y)

	for i: int in [3, 6, 9]:
		var a := float(i) * schritt
		var p := _bogenpunkt(a)
		var d := Vector3(cos(a), sin(a), 0)
		_schelle(k, p, d)
		_b(k, p + Z * 134, Vector3(93, 93, 32), BRAUN, 4)

	# Nachträglich gesetzte, kürzere Reparaturschelle.
	var mitte := _bogenpunkt(8.0 * schritt)
	var tangente := Vector3(cos(8.0 * schritt), sin(8.0 * schritt), 0)
	_rohr(k, mitte, tangente, 112, 24, 19, ROST, 16)


# ---------------------------------------------------------------------------
# Handsaugdüse
# ---------------------------------------------------------------------------

static func _duese(k: MeshKit) -> void:
	# Ovaler Trichter. Rotationsachse lokal Y, Mündung nach -Z.
	k.push(Vector3(0, 114, -196), Vector3(90, 0, 0),
		Vector3(1.0, 1.0, 0.36))
	_mat(k, LACK)
	k.lathe(PackedVector2Array([
		Vector2(286, -254),
		Vector2(300, -254),
		Vector2(300, -226),
		Vector2(265, -178),
		Vector2(218, -109),
		Vector2(148, -6),
		Vector2(93, 82),
		Vector2(78, 162),
		Vector2(78, 231),
		Vector2(67, 231),
		Vector2(67, 162),
		Vector2(82, 77),
		Vector2(137, -12),
		Vector2(206, -116),
		Vector2(253, -185),
		Vector2(286, -231),
		Vector2(286, -254),
	]), 24)
	k.pop()

	# Gummilippe in einzelnen Segmenten.
	var lippe := PackedVector3Array()
	for i: int in range(25):
		var a := TAU * float(i) / 24.0
		lippe.push_back(Vector3(289 * cos(a), 114 + 104 * sin(a), -439))
	_leitung(k, lippe, 10, GUMMI, 7)

	# Seitliche Verstärkungsrippen über dem Trichter.
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 272, 114, -423),
			Vector3(s * 70, 114, -80), 12, BRAUN, 7)
		_b(k, Vector3(s * 257, 114, -417),
			Vector3(47, 66, 34), GRUND, 4)
		_bolzen(k, Vector3(s * 257, 114, -436), -Z, 9)

	# Übergang vom flachen Trichter zum runden Schlauchanschluss.
	_rohr(k, Vector3(0, 114, 71), Z, 74, 148, 12, BRAUN, 18)
	_rohr(k, Vector3(0, 114, 191), Z, 65, 203, 9, EISEN, 16)
	_rohr(k, Vector3(0, 114, 341), Z, 70, 218, 10, SCHLAUCH, 18)

	for z: float in [106.0, 240.0, 281.0, 325.0, 369.0, 416.0]:
		_rohr(k, Vector3(0, 114, z), Z, 79, 19, 18,
			STAHL if z < 260 else GUMMI, 16)

	# Handgriff mit Metallkern und gummierter Griffzone.
	_stab(k, Vector3(0, 162, 46), Vector3(0, 268, 65), 23, BRAUN)
	_stab(k, Vector3(0, 161, 244), Vector3(0, 268, 229), 23, BRAUN)
	_rad(k, Vector3(0, 269, 147), Z, 23, 192, STAHL, 12)
	_rad(k, Vector3(0, 270, 147), Z, 30, 145, GUMMI, 12, 3)

	for i: int in 6:
		_rohr(k, Vector3(0, 270, 92 + i * 22), Z, 30, 8, 5, DUNKEL, 12)

	_b(k, Vector3(0, 229, 30), Vector3(82, 62, 72), GRUND, 5)
	_b(k, Vector3(0, 255, 18),
		Vector3(48, 24, 44), ROT, 4, Vector3(-8, 0, 0))
	_rad(k, Vector3(0, 232, -8), Z, 12, 11, DUNKEL, 10)
	_rad(k, Vector3(0, 232, -14), Z, 8, 7, GRUEN, 10)

	_leitung(k, PackedVector3Array([
		Vector3(31, 220, 49),
		Vector3(51, 191, 73),
		Vector3(58, 156, 100),
		Vector3(55, 152, 238),
		Vector3(43, 150, 278),
	]), 6, SCHWARZ)

	_b(k, Vector3(0, 157, -233),
		Vector3(179, 15, 89), BRAUN, 3, Vector3(-13, 0, 0))
	_schrift(k, "TKM", Vector3(0, 168, -232),
		36, CREME, Vector3(77, 0, 0))


# ---------------------------------------------------------------------------
# Auffangbecken
# ---------------------------------------------------------------------------

static func _becken(k: MeshKit) -> void:
	# Füße halten den Ablauf unter dem Becken frei.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(k, Vector3(sx * 487, 49, sz * 487),
				Vector3(99, 98, 99), BRAUN, 5)
			_b(k, Vector3(sx * 487, 11, sz * 487),
				Vector3(142, 22, 142), EISEN)

	# Aus vier Blechen zusammengesetzter Boden um den freien Ablauf.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 336, 94, 0),
			Vector3(474, 12, 1144), EISEN)
		_b(k, Vector3(0, 94, s * 336),
			Vector3(204, 12, 474), STAHL)

		_b(k, Vector3(s * 569, 226, 0),
			Vector3(12, 276, 1148), LACK)
		_b(k, Vector3(0, 226, s * 569),
			Vector3(1144, 276, 12), BRAUN if s < 0 else LACK)

		_b(k, Vector3(s * 571, 361, 0),
			Vector3(58, 44, 1200), BRAUN, 5)
		_b(k, Vector3(0, 361, s * 571),
			Vector3(1110, 44, 58), LACK, 5)

		for q: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 555, 220, q * 550),
				Vector3(48, 270, 48), GRUND)

	# Ablaufstutzen mit herausnehmbarem Siebkorb.
	_rohr(k, Vector3(0, 65, 0), Y, 109, 97, 15, EISEN, 20)
	_rohr(k, Vector3(0, 24, 0), Y, 130, 32, 40, BRAUN, 20)
	_rohr(k, Vector3(0, 111, 0), Y, 124, 27, 37, STAHL, 20)
	_rohr(k, Vector3(0, 143, 0), Y, 94, 59, 8, DUNKEL, 16)
	_ring(k, Vector3(0, 170, 0), Y, 91, 8, MESSING, 20, 6)

	for i: int in range(-4, 5):
		var a := float(i) * 19.0
		var lang := sqrt(maxf(0.0, 89.0 * 89.0 - a * a))
		_stab(k, Vector3(a, 164, -lang),
			Vector3(a, 164, lang), 4, STAHL, 5)
		_stab(k, Vector3(-lang, 169, a),
			Vector3(lang, 169, a), 4, EISEN, 5)

	# Grobes Fangrost vor dem Ablauf.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 251, 129, 0),
			Vector3(22, 69, 576), BRAUN)
		_b(k, Vector3(0, 129, s * 274),
			Vector3(513, 69, 22), BRAUN)

	for i: int in range(-5, 6):
		var x := float(i) * 44.0
		if absf(x) < 110:
			for s: float in [-1.0, 1.0]:
				_stab(k, Vector3(x, 151, s * 270),
					Vector3(x, 151, s * 79), 7, STAHL, 6)
		else:
			_stab(k, Vector3(x, 151, -270),
				Vector3(x, 151, 270), 7, STAHL, 6)

	# Einlauf an der hinteren Kante.
	_rohr(k, Vector3(-332, 307, 471), Z, 72, 220, 12, LACK, 16)
	_rohr(k, Vector3(-332, 307, 381), Z, 92, 40, 35, EISEN, 16)
	_rohr(k, Vector3(-332, 307, 554), Z, 91, 51, 34, BRAUN, 16)
	_b(k, Vector3(-332, 217, 482),
		Vector3(189, 74, 117), GRUND, 5)
	_b(k, Vector3(-332, 155, 482),
		Vector3(62, 126, 67), EISEN)

	# Füllstandsstift mit Schutzbügel und farbiger Spitze.
	_rad(k, Vector3(433, 116, -374), Y, 47, 43, MESSING, 12)
	_rad(k, Vector3(433, 245, -374), Y, 13, 288, STAHL, 10)
	_rad(k, Vector3(433, 369, -374), Y, 22, 62, ROT, 10)
	_rohr(k, Vector3(433, 192, -374), Y, 44, 69, 32, OCKER, 12)
	for i: int in 5:
		_rad(k, Vector3(433, 229 + i * 27, -374), Y,
			17, 7, SCHWARZ if i % 2 else CREME, 8)

	_stab(k, Vector3(475, 105, -374),
		Vector3(475, 343, -374), 10, EISEN)
	_stab(k, Vector3(475, 343, -374),
		Vector3(433, 343, -374), 10, EISEN)

	_flicken(k, Vector3(-324, 218, -578), 225, 125, GRUND)
	_zettel(k, Vector3(202, 230, -578), 267, 100, "SIEB LEEREN")
	_schrift(k, "HBS", Vector3(0, 357, -595), 30, CREME)


# ---------------------------------------------------------------------------
# Handrad und Absperrventil
# ---------------------------------------------------------------------------

static func _handrad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color
) -> void:
	k.push_dir(p, achse.normalized())
	_ring(k, Vector3.ZERO, Y, r, draht, c, 20, 6)
	_rad(k, Vector3.ZERO, Y, draht * 2.5, draht * 3.5, MESSING, 10)
	for i: int in 4:
		var a := TAU * float(i) / 4.0
		_stab(k, Vector3.ZERO, Vector3(cos(a) * r, 0, sin(a) * r),
			draht * 0.68, c, 7)
	_rad(k, Y * draht * 1.9, Y, draht * 1.3, draht * 1.4, STAHL, 6)
	k.pop()


static func _handventil(k: MeshKit) -> void:
	# Freier Durchgang entlang X.
	var mitte := Vector3(0, 84, 0)
	_rohr(k, mitte, X, 59, 256, 12, BRAUN, 16)
	_rohr(k, mitte, X, 78, 114, 32, LACK, 18)

	for s: float in [-1.0, 1.0]:
		var x := s * 130.0
		_rohr(k, Vector3(x, 84, 0), X, 84, 32, 38, EISEN, 18)
		_rohr(k, Vector3(s * 145, 84, 0), X, 58, 10, 12, GUMMI, 16)

		for i: int in 6:
			var a := TAU * float(i) / 6.0
			var p := Vector3(x - s * 13, 84 + cos(a) * 67, sin(a) * 67)
			_rad(k, p, X, 7, 29, MESSING, 6)
			_rad(k, p - X * s * 11, X, 10, 9, STAHL, 6)

	# Ventilhals und Stopfbuchse.
	_rad(k, Vector3(0, 148, 0), Y, 46, 73, BRAUN, 14)
	_rad(k, Vector3(0, 181, 0), Y, 59, 23, EISEN, 14)
	_rad(k, Vector3(0, 199, 0), Y, 39, 29, MESSING, 8)
	_rad(k, Vector3(0, 235, 0), Y, 15, 83, STAHL, 10)

	for i: int in 5:
		_rohr(k, Vector3(0, 214 + i * 9, 0), Y,
			18, 5, 6, DUNKEL, 10)

	_handrad(k, Vector3(0, 271, 0), Y, 106, 11, ROT)

	# Aufnahme für die gut sichtbare Stellungsanzeige.
	_b(k, Vector3(0, 136, -76),
		Vector3(130, 80, 46), GRUND, 5)
	_b(k, Vector3(0, 149, -106),
		Vector3(180, 77, 25), DUNKEL, 4)
	_b(k, Vector3(0, 149, -120),
		Vector3(164, 64, 8), CREME)
	_b(k, Vector3(-41, 149, -125),
		Vector3(75, 50, 5), GRUEN)
	_b(k, Vector3(41, 149, -125),
		Vector3(75, 50, 5), ROT)

	_schrift(k, "AUF", Vector3(-41, 149, -129), 22, DUNKEL)
	_schrift(k, "ZU", Vector3(41, 149, -129), 23, CREME)
	_stab(k, Vector3(0, 197, -111),
		Vector3(-41, 175, -132), 5, MESSING, 6)
	_rad(k, Vector3(0, 195, -110), Z, 12, 22, STAHL, 8)

	# Zwei Montagefüße und rückwärtiger Haltewinkel.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 76, 14, 48),
			Vector3(61, 28, 141), BRAUN, 3)
		_stab(k, Vector3(s * 76, 19, 41),
			Vector3(s * 76, 83, 12), 15, EISEN)
		_bolzen(k, Vector3(s * 76, 27, 98), Y, 8)

	_b(k, Vector3(0, 71, 114), Vector3(191, 20, 72), GRUND)
	_b(k, Vector3(0, 89, 89), Vector3(77, 58, 67), BRAUN, 4)
	_b(k, Vector3(0, 84, -134), Vector3(105, 24, 32), BRAUN, 3)
	_stab(k, Vector3(0, 84, -71), Vector3(0, 84, -126), 12, EISEN)
	_schrift(k, "W7", Vector3(0, 84, -150), 17, CREME)

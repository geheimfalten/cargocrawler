extends RefCounted

## DER ALTEISENMANN
## Sortieren, prüfen, wiegen, verdichten und verkaufen.
## Nachgerüstete Handelstechnik eines alten Zweimann-Schrottkahns.
## Maße der Bauhilfen in Millimetern, Ausgabe in Metern.
## +Y oben, Bedienseite -Z, Montagefläche +Z.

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
const KUPFERALT := Color("87533c")
const SEIL := Color("998565")
const SEILHELL := Color("b5a385")
const SEILDUNKEL := Color("665b48")
const CREME := Color("ded6b9")
const PAPPE := Color("ad895c")
const PAPIER := Color("e3dbc1")
const KLEBER := Color("b6ac8b")
const BILD := Color("122124")
const GRUEN := Color("80d995")
const CYAN := Color("74d9cc")
const WEISS := Color("fff0c8")
const BLAU := Color("42677d")
const LAMPE := Color("ff9c36")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_sortiermulde",
		"ut_magnetbuegel",
		"ut_fangnetz_voll",
		"ut_fangnetz_klein",
		"ut_materialscanner",
		"ut_traegheitswaage",
		"ut_schrottballenpresse",
		"ut_preistafel_klapp",
		"ut_auslage_stase",
		"ut_funkwerbung_lautsprecher",
		"ut_eichplakette_tafel",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_sortiermulde":
			_mulde(k)
		"ut_magnetbuegel":
			_magnet(k)
		"ut_fangnetz_voll":
			_netz(k, false)
		"ut_fangnetz_klein":
			_netz(k, true)
		"ut_materialscanner":
			_scanner(k)
		"ut_traegheitswaage":
			_waage(k)
		"ut_schrottballenpresse":
			_presse(k)
		"ut_preistafel_klapp":
			_preise(k)
		"ut_auslage_stase":
			_auslage(k)
		"ut_funkwerbung_lautsprecher":
			_funk(k)
		"ut_eichplakette_tafel":
			_plaketten(k)
		_:
			push_error("Unbekanntes Händlerteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstoffe und geschlossene Einzelkörper
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER, KUPFERALT]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHWARZ, SEIL, SEILHELL, SEILDUNKEL]:
		k.mat(c, 0.04, 0.86)
	elif c in [BILD, CYAN, GRUEN, LAMPE]:
		k.mat(c, 0.15, 0.23)
	else:
		k.mat(c, 0.06, 0.75)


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
	r: float, c: Color, n := 8, zugabe := 5.0
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + zugabe, c, n)


static func _rohr(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, wand: float, c: Color, n := 16
) -> void:
	var t := h * 0.5
	var innen := maxf(1.0, r - wand)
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


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color, n := 16, seiten := 6
) -> void:
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.torus(r, draht, n, seiten)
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
	r := 14.0, c := STAHL
) -> void:
	_rad(k, p, achse, r * 1.28, 8, DUNKEL, 10)
	_rad(k, p + achse.normalized() * 5, achse, r, 13, c, 6)


static func _rahmen(
	k: MeshKit, p: Vector3, w: float, h: float,
	t: float, rand: float, c: Color
) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, p + X * s * (w - rand) * 0.5,
			Vector3(rand, h, t), c)
		_b(k, p + Y * s * (h - rand) * 0.5,
			Vector3(w - rand * 2 + 12, rand, t - 2), c)


static func _warnung(
	k: MeshKit, p: Vector3, breite: float,
	hoehe: float, zahl: int
) -> void:
	_b(k, p, Vector3(breite, hoehe, 10), SCHWARZ)
	var schritt := breite / float(zahl)
	for i: int in zahl:
		var x := -breite * 0.5 + schritt * (float(i) + 0.5)
		_b(k, p + Vector3(x, 0, -4),
			Vector3(schritt * 0.46, hoehe * 0.88, 8),
			GELB, 0, Vector3(0, 0, -18))


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float, c: Color
) -> void:
	_b(k, p, Vector3(w, h, 12), c)
	for s: float in [-1.0, 1.0]:
		_stab(k, p + Vector3(-w * 0.48, s * h * 0.48, -5),
			p + Vector3(w * 0.48, s * h * 0.48, -5), 7, NAHT, 6)
		_stab(k, p + Vector3(s * w * 0.48, -h * 0.45, -5),
			p + Vector3(s * w * 0.48, h * 0.45, -5), 6, NAHT, 6)


static func _zettel(
	k: MeshKit, p: Vector3, w: float, h: float,
	text: String, winkel := -4.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_b(k, Vector3.ZERO, Vector3(w, h, 4), PAPIER)
	_b(k, Vector3(-w * 0.22, h * 0.44, -2),
		Vector3(w * 0.34, 20, 4), KLEBER, 0, Vector3(0, 0, 8))
	_b(k, Vector3(w * 0.28, -h * 0.43, -2),
		Vector3(w * 0.24, 17, 4), KLEBER, 0, Vector3(0, 0, -11))
	_schrift(k, text, Vector3(0, 0, -3),
		minf(h * 0.38, w / maxf(1.0, float(text.length())) * 1.15), DUNKEL)
	k.pop()


static func _siegel(
	k: MeshKit, p: Vector3, r: float, nummer: String
) -> void:
	_rad(k, p, -Z, r, 10, MESSING, 20)
	_ring(k, p - Z * 5, Z, r * 0.83, 2.5, KUPFERALT, 16, 5)
	_schrift(k, nummer, p - Z * 6, r * 0.54, DUNKEL)
	for s: float in [-1.0, 1.0]:
		_rad(k, p + Vector3(s * r * 0.67, 0, -5),
			Z, r * 0.085, 8, STAHL, 6)


static func _display(
	k: MeshKit, p: Vector3, w: float, h: float, text: String
) -> void:
	_b(k, p, Vector3(w, h, 34), DUNKEL, 5)
	_b(k, p - Z * 17, Vector3(w - 26, h - 24, 8), BILD, 2)
	_schrift(k, text, p + Vector3(0, h * 0.12, -22),
		minf(h * 0.32, w / maxf(1.0, float(text.length()))), GRUEN)
	for i: int in 3:
		var breite := (w - 48) * (0.53 + 0.15 * float(i))
		_b(k, p + Vector3((-w + 48 + breite) * 0.5,
			-h * 0.15 - float(i) * h * 0.073, -21),
			Vector3(breite, 3, 4), GRUEN)


static func _zahnrad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, dicke: float, c: Color, zaehne := 12
) -> void:
	k.push_dir(p, achse.normalized())
	_rohr(k, Vector3.ZERO, Y, r * 0.87, dicke, r * 0.17, c, 20)
	_rohr(k, Vector3.ZERO, Y, r * 0.29, dicke * 1.32,
		r * 0.13, STAHL, 12)
	for i: int in 5:
		var a := TAU * float(i) / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		_stab(k, d * r * 0.22, d * r * 0.77,
			r * 0.082, c, 6)
	for i: int in zaehne:
		var a := TAU * float(i) / float(zaehne)
		var d := Vector3(cos(a), 0, sin(a))
		_b(k, d * r * 0.907,
			Vector3(r * 0.186, dicke * 0.91, r * 2.45 / float(zaehne)),
			c, 0, Vector3(0, -rad_to_deg(a), 0))
	k.pop()


static func _ventil(k: MeshKit, p: Vector3, groesse: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * groesse)
	_rohr(k, Vector3.ZERO, X, 56, 240, 10, BRAUN, 12)
	for s: float in [-1.0, 1.0]:
		_rohr(k, X * 110 * s, X, 76, 24, 30, STAHL, 12)
	_rad(k, Y * 43, Y, 58, 106, ROST, 12)
	_rad(k, Y * 118, Y, 15, 76, MESSING, 8)
	_ring(k, Y * 150, Y, 85, 10, ROT, 14)
	for i: int in 3:
		var a := TAU * float(i) / 3.0
		_stab(k, Y * 150, Vector3(cos(a) * 85, 150, sin(a) * 85),
			8, ROT, 6)
	k.pop()


static func _kiste(k: MeshKit, p: Vector3, mass: Vector3, c: Color) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z
	k.push(p)
	for s: float in [-1.0, 1.0]:
		_b(k, X * s * (w * 0.5 - 6), Vector3(12, h - 10, t), c)
		_b(k, Y * s * (h * 0.5 - 6), Vector3(w, 12, t - 8), c)
		_b(k, Z * s * (t * 0.5 - 6), Vector3(w - 10, h, 12), c)
		_b(k, X * s * w * 0.32, Vector3(25, h + 8, t + 8), DUNKEL)
	_b(k, Vector3(0, 0, -t * 0.5 - 4),
		Vector3(w * 0.42, h * 0.23, 12), ALU)
	k.pop()


static func _trommel(k: MeshKit, p: Vector3, r: float, breite: float) -> void:
	_rohr(k, p, X, r * 0.42, breite, 12, EISEN, 12)
	for s: float in [-1.0, 1.0]:
		_rohr(k, p + X * s * (breite * 0.5 - 7),
			X, r, 16, r * 0.67, BRAUN, 16)
	for i: int in 5:
		var x := (float(i) - 2.0) * (breite - 30) / 5.0
		_ring(k, p + X * x, X, r * 0.59,
			(breite - 30) * 0.105, GUMMI, 12, 5)


# ---------------------------------------------------------------------------
# Sortiermulde
# ---------------------------------------------------------------------------

static func _mulde(k: MeshKit) -> void:
	# Zwei Kufen tragen die einzeln eingesetzten Bodenbleche.
	for x: float in [-1000.0, 1000.0]:
		_b(k, Vector3(x, 67, 0), Vector3(155, 90, 1770), BRAUN, 6)
		_b(k, Vector3(x, 11, 0), Vector3(193, 22, 1850), EISEN)

	for i: int in 4:
		var z: float = -675.0 + float(i) * 450.0
		_b(k, Vector3(0, 120, z),
			Vector3(2860, 16, 450), BRAUN if i == 2 else ROST)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1438, 626, 0),
			Vector3(16, 1028, 1800), LACK)
		_b(k, Vector3(s * 1460, 1170, 0),
			Vector3(80, 60, 2000), BRAUN, 6)

		for z: float in [-855.0, -300.0, 300.0, 855.0]:
			_b(k, Vector3(s * 1473, 626, z),
				Vector3(54, 1028, 65), GRUND)

		_b(k, Vector3(0, 1170, s * 960),
			Vector3(2840, 60, 80), LACK, 5)
		_b(k, Vector3(0, 120, s * 932),
			Vector3(2860, 64, 64), EISEN)

	# Vorderwand mit tatsächlicher Öffnung der Ablaufklappe.
	_b(k, Vector3(0, 646, 924), Vector3(2860, 988, 16), BRAUN)
	_b(k, Vector3(0, 795, -924), Vector3(2860, 690, 16), LACK)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 880, 301, -924),
			Vector3(1100, 298, 16), GRUND)
		_b(k, Vector3(s * 307, 301, -944),
			Vector3(46, 298, 56), STAHL)

	_b(k, Vector3(0, 301, -947), Vector3(568, 298, 14), BRAUN)
	_rad(k, Vector3(0, 454, -952), X, 26, 685, EISEN)
	for x: float in [-220.0, 220.0]:
		_rohr(k, Vector3(x, 454, -952), X, 35, 86, 13, STAHL)
		_b(k, Vector3(x, 197, -966), Vector3(44, 115, 36), OCKER)

	for x: float in [-1370.0, -820.0, 820.0, 1370.0]:
		_b(k, Vector3(x, 646, -956),
			Vector3(69, 988, 48), BRAUN)
		for y: float in [240.0, 1040.0]:
			_bolzen(k, Vector3(x, y, -984), -Z)

	for x: float in [-490.0, 490.0]:
		_b(k, Vector3(x, 303, 0), Vector3(16, 350, 1800), EISEN)
		_b(k, Vector3(x, 493, 0), Vector3(48, 30, 1800), STAHL)

	_flicken(k, Vector3(-1090, 680, -938), 330, 220, GRUND)
	_handelswarnung(k, Vector3(0, 1087, -932), 1250, 85, 10)
	_schrift(k, "FE 04", Vector3(0, 817, -939), 132, CREME)

	for i: int in 9:
		var x := 610.0 + float(i) * 65.0
		_stab(k, Vector3(x, 670, -931),
			Vector3(x + 38, 730 + float(i % 3) * 28, -931),
			3.5, STAHL, 5)

	# Linkes Fach mit Blechabschnitten.
	for i: int in 7:
		var a := float(i)
		_b(k, Vector3(-969 + sin(a) * 36, 140 + a * 24, -85 + a * 23),
			Vector3(736 - a * 26, 24, 1190 - a * 47),
			[LACK, EISEN, GRUND, STAHL, ROST, BRAUN, OCKER][i],
			0, Vector3(0, -7 + a * 2, 0))
	_b(k, Vector3(-920, 304, 350), Vector3(620, 16, 470),
		STAHL, 0, Vector3(0, 4, 0))

	# Mittleres Fach mit offenen Rohrenden.
	for i: int in 4:
		var x := -315.0 + float(i) * 210.0
		_rohr(k, Vector3(x, 231, -40 + i * 31),
			Z, 103, 1380 - i * 56, 10, ROST if i == 1 else EISEN, 12)
	for i: int in 3:
		_rohr(k, Vector3(-210 + i * 210, 401, 65),
			Z, 100, 1240 - i * 73, 9, BRAUN if i == 2 else STAHL, 12)

	_zahnrad(k, Vector3(964, 169, -330), Y, 360, 80, EISEN, 15)
	_zahnrad(k, Vector3(907, 254, -286), Y, 248, 68, ROST, 13)
	_ventil(k, Vector3(1000, 205, 400), 1.15)

	for i: int in 5:
		_ring(k, Vector3(1010 + i * 10, 160 + i * 29, 600 - i * 12),
			Vector3(0.06 * i, 1, 0.09), 210 - i * 8, 19,
			GUMMI if i != 3 else KUPFERALT, 14, 5)


# ---------------------------------------------------------------------------
# Magnetbügel
# ---------------------------------------------------------------------------

static func _magnet(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 1500
		_b(k, Vector3(x, 32, 0), Vector3(400, 64, 800), BRAUN, 9)
		_b(k, Vector3(x, 79, 0), Vector3(285, 58, 480), GRUND, 5)
		_rohr(k, Vector3(x, 1152, 0), Y, 116, 2180, 12, LACK, 20)
		_rohr(k, Vector3(x, 155, 0), Y, 148, 150, 42, BRAUN)
		_rohr(k, Vector3(x, 2120, 0), Y, 138, 155, 32, EISEN)

		for z: float in [-300.0, 300.0]:
			for dx: float in [-135.0, 135.0]:
				_bolzen(k, Vector3(x + dx, 64, z), Y, 21)
			_stab(k, Vector3(x, 90, z),
				Vector3(x, 530, 0), 39, BRAUN)

		_stab(k, Vector3(x, 2190, 0),
			Vector3(s * 1240, 2420, 0), 115, LACK, 14)
		_stab(k, Vector3(x, 1760, 0),
			Vector3(s * 840, 2400, 0), 51, GRUND)

		for y: float in [620.0, 1390.0, 1930.0]:
			_rohr(k, Vector3(x, y, 0), Y, 130, 48, 23, STAHL)
			_b(k, Vector3(x - s * 114, y, -87),
				Vector3(90, 50, 90), EISEN)

		for i: int in 3:
			var z := -71.0 + float(i) * 35.0
			_leitung(k, PackedVector3Array([
				Vector3(x - s * 94, 120, z),
				Vector3(x - s * 136, 310, z),
				Vector3(x - s * 136, 2020, z),
				Vector3(x - s * 200, 2200, z),
				Vector3(s * 1110, 2300, z),
				Vector3(s * 390, 2300, z),
				Vector3(s * 300, 2040, z),
			]), 17, GUMMI if i != 1 else KUPFERALT)

	_rohr(k, Vector3(0, 2420, 0), X, 116, 2550, 12, LACK, 20)
	_b(k, Vector3(0, 2310, 0), Vector3(840, 160, 510), BRAUN, 12)
	_b(k, Vector3(0, 2145, 0), Vector3(440, 290, 330), EISEN, 9)
	_rad(k, Vector3(0, 1895, 0), Y, 260, 530, DUNKEL, 24)

	for y: float in [1680.0, 2110.0]:
		_rad(k, Vector3(0, y, 0), Y, 385, 46, BRAUN, 24, 5)

	for i: int in 10:
		_ring(k, Vector3(0, 1718 + i * 39, 0),
			Y, 309, 22, KUPFER if i % 3 != 0 else KUPFERALT, 20, 6)

	_b(k, Vector3(0, 1615, 0), Vector3(1180, 100, 640), EISEN, 12)
	_warnung(k, Vector3(0, 1615, -323), 1090, 75, 12)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 485, 1530, 0),
			Vector3(150, 109, 500), DUNKEL, 6)
		_ring(k, Vector3(s * 532, 1460, -145), Z, 62, 18, STAHL)
		_b(k, Vector3(s * 532, 1510, -145),
			Vector3(68, 85, 52), BRAUN)

	# Loses Alteisen an getrennten Polschuhen.
	for i: int in 5:
		var x := -478.0 + float(i) * 239.0
		var h := 350.0 + float((i * 73) % 260)
		_b(k, Vector3(x, 1514, 0), Vector3(166, 120, 95), STAHL)
		_b(k, Vector3(x, 1459 - h * 0.5, 0),
			Vector3(198, h, 14), [ROST, GRUND, STAHL, BRAUN, LACK][i])
		_b(k, Vector3(x, 1480 - h, -8),
			Vector3(164, 37, 14), EISEN)

	_b(k, Vector3(1050, 2512, 0), Vector3(180, 90, 185), DUNKEL, 6)
	_rad(k, Vector3(1050, 2562, 0), Y, 65, 76, LAMPE, 14, 5)
	_b(k, Vector3(-1500, 1090, -120),
		Vector3(230, 330, 65), BRAUN, 5)
	_schrift(k, "M7", Vector3(-1500, 1100, -154), 83, CREME)


# ---------------------------------------------------------------------------
# Fangnetze
# Die beiden Netzflächen treffen sich am tiefsten Punkt der Tasche.
# Die Maschen folgen der ausgebeulten Kontur der Ladung.
# ---------------------------------------------------------------------------

static func _netzpunkt(
	u: float, v: float, vorne: bool, klein: bool
) -> Vector3:
	var w := 550.0 if klein else 1150.0
	var h := 950.0 if klein else 1550.0
	var t := 360.0 if klein else 655.0
	var rand := absf(u)
	var bauch := sin(v * PI)
	var mitte := 1.0 - u * u
	var x := u * w * (1.0 - 0.13 * v + 0.035 * bauch)
	var y := 16.0 + (h - 16.0) * (1.0 - v)
	y += (h * 0.19 * rand * rand) * v
	y -= h * 0.12 * mitte * (1.0 - v)
	var breite := (0.32 * (1.0 - v) + 0.83 * bauch)
	breite *= 1.0 - 0.28 * rand * rand

	var druck := 0.0
	if vorne:
		druck = 0.045 * sin(u * 8.0 + v * 3.0) * bauch
		if klein:
			druck += 0.08 * exp(-18.0 * (u * u + (v - 0.5) * (v - 0.5)))

	var z := t * (breite + druck) * (-1.0 if vorne else 1.0)
	return Vector3(x, y, z)


static func _netz(k: MeshKit, klein: bool) -> void:
	var nx := 8 if klein else 12
	var ny := 7 if klein else 10
	var r := 8.0 if klein else 11.0
	var w := 550.0 if klein else 1150.0
	var h := 950.0 if klein else 1550.0
	var t := 360.0 if klein else 655.0

	# Vier Haken, je zwei an der vorderen und hinteren Lippe.
	for s: float in [-1.0, 1.0]:
		for vorne: bool in [true, false]:
			var p := _netzpunkt(s, 0, vorne, klein)
			var z := (t - 25.0) * (-1.0 if vorne else 1.0)
			var a := Vector3(s * w, h - 12, z)
			_stab(k, p, a, r * 1.45, SEILDUNKEL, 7)
			_ring(k, a, Z, 29, 10, STAHL, 10, 5)
			_b(k, Vector3(s * (w + 16), h + 10, z),
				Vector3(68, 80, 42), BRAUN, 5)
			_rad(k, a + X * s * 12, Z, 13, 55, STAHL, 6)

	# Einzelne tragende Längsschnüre und Querbindungen.
	for vorne: bool in [true, false]:
		for i: int in range(nx + 1):
			var u := -1.0 + 2.0 * float(i) / float(nx)
			for j: int in ny:
				if klein and vorne and i in [4, 5] and j in [3, 4]:
					continue
				var a := _netzpunkt(u, float(j) / ny, vorne, klein)
				var b := _netzpunkt(u, float(j + 1) / ny, vorne, klein)
				var c := SEILDUNKEL if i == 0 or i == nx else SEIL
				_stab(k, a, b, r * (1.35 if i == 0 or i == nx else 1.0),
					c, 5, 9)

		for j: int in range(ny + 1):
			if j == ny and not vorne:
				continue
			var v := float(j) / float(ny)
			for i: int in nx:
				if klein and vorne and j == 4 and i in [3, 4, 5]:
					continue
				var a := _netzpunkt(-1.0 + 2.0 * float(i) / nx, v, vorne, klein)
				var b := _netzpunkt(-1.0 + 2.0 * float(i + 1) / nx, v, vorne, klein)
				_stab(k, a, b, r * (1.45 if j == 0 else 0.94),
					SEILHELL if j % 3 == 0 else SEIL, 5, 8)

	# Seitliche Schnürung schließt die Tasche.
	for s: float in [-1.0, 1.0]:
		for j: int in ny:
			var v := float(j) / float(ny)
			var a := _netzpunkt(s, v, true, klein)
			var b := _netzpunkt(s, v, false, klein)
			_stab(k, a, b, r, SEILDUNKEL, 5)
			if j < ny - 1:
				_stab(k, a, _netzpunkt(s, float(j + 1) / ny, false, klein),
					r * 0.8, SEIL, 5)

	if klein:
		_netzinhalt_klein(k)
	else:
		_netzinhalt_gross(k)


static func _netzinhalt_gross(k: MeshKit) -> void:
	# Die untersten Stücke liegen in der durchhängenden Naht.
	_rohr(k, Vector3(0, 135, 0), X, 124, 1120, 14, EISEN, 14)
	_rohr(k, Vector3(-240, 348, 100), X, 117, 1180, 11, ROST, 14)
	_kiste(k, Vector3(-535, 626, -65), Vector3(670, 420, 660), BRAUN)
	_kiste(k, Vector3(475, 490, 35), Vector3(670, 480, 650), GRUND)

	_zahnrad(k, Vector3(-505, 696, -425), Z, 284, 78, STAHL, 13)
	_zahnrad(k, Vector3(470, 590, -339), Z, 249, 62, ROST, 12)
	_trommel(k, Vector3(488, 949, 15), 235, 348)
	_ventil(k, Vector3(-645, 921, 57), 1.2)
	_rohr(k, Vector3(0, 827, 300), X, 90, 1370, 9, OCKER, 12)
	_rohr(k, Vector3(10, 1000, 235), X, 85, 1090, 10, STAHL, 12)

	# Ein einzelner verlorener Arbeitsschuh, nur die Sohle ist übrig.
	k.push(Vector3(-112, 941, -375), Vector3(9, -8, 18))
	_b(k, Vector3.ZERO, Vector3(125, 320, 38), GUMMI, 12)
	_b(k, Vector3(0, -98, -15), Vector3(113, 111, 38), SCHWARZ, 8)
	for i: int in 6:
		_b(k, Vector3(0, -115 + i * 45, -21),
			Vector3(105, 18, 12), SEILDUNKEL, 0, Vector3(0, 0, 9))
	k.pop()


static func _netzinhalt_klein(k: MeshKit) -> void:
	_rohr(k, Vector3(0, 104, 0), X, 91, 590, 12, EISEN, 12)
	_kiste(k, Vector3(-135, 344, 20), Vector3(455, 320, 360), BRAUN)
	_zahnrad(k, Vector3(-152, 401, -174), Z, 182, 48, STAHL, 11)
	_ventil(k, Vector3(-84, 562, 5), 0.86)

	# Das Rohr schiebt sich durch die gerissene Masche.
	var a := Vector3(80, 535, 132)
	var b := Vector3(132, 390, -369)
	_rohr(k, (a + b) * 0.5, b - a, 76, a.distance_to(b), 10, ROST, 14)

	for i: int in [4, 5]:
		var u := -1.0 + 2.0 * float(i) / 8.0
		var p := _netzpunkt(u, 3.0 / 7.0, true, true)
		_leitung(k, PackedVector3Array([
			p, p + Vector3(14, -48, -9), p + Vector3(-12, -95, -14)
		]), 8, SEILHELL, 5)
		var q := _netzpunkt(u, 5.0 / 7.0, true, true)
		_stab(k, q, q + Vector3(24, 66, -18), 7, SEILDUNKEL, 5)


# ---------------------------------------------------------------------------
# Materialscanner
# ---------------------------------------------------------------------------

static func _scanner(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 522
		_b(k, Vector3(x, 42, 0), Vector3(156, 84, 800), BRAUN, 8)
		_b(k, Vector3(x, 907, 142), Vector3(133, 1700, 248), LACK, 9)
		_b(k, Vector3(x, 913, 18), Vector3(94, 1450, 14), GRUND)
		_b(k, Vector3(s * 451, 981, 93),
			Vector3(30, 1260, 118), DUNKEL)
		_b(k, Vector3(s * 437, 981, 91),
			Vector3(12, 1190, 74), CYAN)

		for y: float in [306.0, 660.0, 1285.0, 1580.0]:
			_b(k, Vector3(x, y, 139), Vector3(149, 40, 267), BRAUN)
			_bolzen(k, Vector3(x, y, 3), -Z, 12)

		_stab(k, Vector3(x, 72, -332),
			Vector3(x, 395, 56), 28, EISEN)
		_b(k, Vector3(s * 452, 259, 0),
			Vector3(64, 160, 800), BRAUN, 5)
		_b(k, Vector3(s * 452, 325, 0),
			Vector3(75, 38, 800), STAHL)

	_b(k, Vector3(0, 1720, 137), Vector3(1180, 160, 300), LACK, 8)
	_b(k, Vector3(0, 1638, 100), Vector3(892, 34, 154), DUNKEL)
	_b(k, Vector3(0, 1619, 100), Vector3(842, 16, 108), WEISS)
	_schrift(k, "VEKTRA  S4", Vector3(0, 1722, -15), 69, CREME)

	# Förderband mit zwei Walzen und einzeln gerippten Mitnehmern.
	for z: float in [-330.0, 330.0]:
		_rad(k, Vector3(0, 250, z), X, 70, 914, EISEN, 16)
		_rad(k, Vector3(0, 250, z), X, 29, 1000, STAHL, 10)
	_b(k, Vector3(0, 314, 0), Vector3(854, 16, 662), GUMMI)
	_b(k, Vector3(0, 186, 0), Vector3(854, 16, 662), GUMMI)
	for i: int in 12:
		_b(k, Vector3(0, 325, -308 + i * 56),
			Vector3(848, 15, 16), DUNKEL)

	_b(k, Vector3(410, 1070, -44), Vector3(345, 292, 142), BRAUN, 8)
	_display(k, Vector3(410, 1095, -119), 304, 171, "CU 96")
	for i: int in 4:
		_rad(k, Vector3(316 + i * 63, 963, -122),
			Z, 19, 24, GRUEN if i == 0 else SCHWARZ, 10)
	_b(k, Vector3(-465, 852, -5), Vector3(250, 325, 78), GRUND, 5)
	_zettel(k, Vector3(-465, 858, -45), 210, 210, "FE 12")
	_siegel(k, Vector3(-520, 605, 7), 36, "08")

	_leitung(k, PackedVector3Array([
		Vector3(525, 940, 7), Vector3(547, 805, -20),
		Vector3(551, 455, -22), Vector3(487, 330, -100),
	]), 15, GUMMI)


# ---------------------------------------------------------------------------
# Trägheitswaage
# ---------------------------------------------------------------------------

static func _feder(
	k: MeshKit, p: Vector3, hoehe: float, r: float, windungen: int
) -> void:
	var linie := PackedVector3Array()
	var n := windungen * 10
	for i: int in range(n + 1):
		var f := float(i) / float(n)
		var a := TAU * float(windungen) * f
		linie.push_back(p + Vector3(cos(a) * r, f * hoehe, sin(a) * r))
	_leitung(k, linie, 9, STAHL, 6)


static func _waage(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 704, 45, 0), Vector3(192, 90, 1600), BRAUN, 8)
		_b(k, Vector3(0, 89, s * 635), Vector3(1450, 70, 132), GRUND, 5)
		_b(k, Vector3(s * 680, 479, 70),
			Vector3(112, 800, 170), LACK, 7)
		_stab(k, Vector3(s * 680, 112, 540),
			Vector3(s * 680, 700, 70), 36, EISEN)

		# Seitliches Schutzgitter außerhalb der beweglichen Gabel.
		for y: float in [155.0, 770.0]:
			_stab(k, Vector3(s * 748, y, -665),
				Vector3(s * 748, y, 665), 19, BRAUN)
		for j: int in 11:
			var z := -655 + j * 131
			_stab(k, Vector3(s * 748, 146, z),
				Vector3(s * 748, 780, z), 9, EISEN, 6)
		for z: float in [-655.0, 655.0]:
			_stab(k, Vector3(s * 748, 73, z),
				Vector3(s * 748, 784, z), 22, OCKER)

	_rad(k, Vector3(0, 522, 70), X, 62, 1500, EISEN, 18)
	for s: float in [-1.0, 1.0]:
		_rohr(k, Vector3(s * 646, 522, 70), X, 91, 98, 36, MESSING)
		_b(k, Vector3(s * 412, 515, -64),
			Vector3(85, 112, 1300), LACK, 6)
		_b(k, Vector3(s * 412, 577, -362),
			Vector3(110, 31, 699), GUMMI)
		_b(k, Vector3(s * 412, 625, -692),
			Vector3(100, 160, 58), OCKER, 7)
		_b(k, Vector3(s * 412, 133, -479),
			Vector3(185, 42, 190), EISEN)
		_b(k, Vector3(s * 412, 451, -479),
			Vector3(185, 42, 190), EISEN)
		_feder(k, Vector3(s * 412, 145, -479), 298, 66, 6)
		_rad(k, Vector3(s * 412, 295, -479), Y, 21, 320, DUNKEL)

	_b(k, Vector3(0, 516, 541), Vector3(1010, 118, 122), STAHL, 6)
	for i: int in 5:
		_b(k, Vector3(0, 417 + i * 49, 589),
			Vector3(552, 47, 272), EISEN if i % 2 else DUNKEL, 4)
	_rad(k, Vector3(0, 508, 588), Y, 31, 282, MESSING, 10)

	# Doppelseitiger Anzeigekasten am festen Querjoch.
	_b(k, Vector3(0, 850, 70), Vector3(1420, 68, 100), BRAUN)
	_b(k, Vector3(0, 894, 70), Vector3(592, 212, 150), LACK, 9)
	_display(k, Vector3(0, 895, -8), 490, 163, "248 KG")
	k.push(Vector3(0, 895, 148), Vector3(0, 180, 0))
	_display(k, Vector3.ZERO, 490, 163, "248 KG")
	k.pop()
	_siegel(k, Vector3(675, 693, -19), 49, "24")
	_schrift(k, "TKM", Vector3(-675, 700, -18), 37, CREME)
	_warnung(k, Vector3(0, 91, -705), 690, 54, 9)


# ---------------------------------------------------------------------------
# Schrottballenpresse
# ---------------------------------------------------------------------------

static func _ballen(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	# Unterschiedliche Zuschnitte, gemeinsame Schichthoehen.
	for j: int in 9:
		var grenze: Array[float] = [
			-343.5,
			-116.0 + 16.0 * sin(j * 1.3),
			116.0 + 18.0 * cos(j * 1.7),
			343.5
		]

		for i: int in 3:
			var c: Color = [ROST, EISEN, BRAUN, STAHL, GRUND, LACK][(i + j * 2) % 6]
			var x: float = (grenze[i] + grenze[i + 1]) * 0.5
			var tiefe: float = 690.0 - 8.0 * float((j * 5 + i) % 4)

			_b(k, Vector3(x, 32.5 + j * 48, 0),
				Vector3(grenze[i + 1] - grenze[i], 48, tiefe),
				c, 2)

	for x: float in [-208.0, 208.0]:
		for z: float in [-353.0, 353.0]:
			_b(k, Vector3(x, 224.5, z),
				Vector3(34, 432, 16), DUNKEL)

		for y: float in [0.0, 449.0]:
			_b(k, Vector3(x, y, 0),
				Vector3(34, 17, 722), DUNKEL)

		_b(k, Vector3(x, 312, -370),
			Vector3(57, 66, 18), MESSING)
	k.pop()


# Farbige Felder bilden zusammen eine geschlossene Warnleiste.
# p bezeichnet die hintere Auflageflaeche.
static func _handelswarnung(
	k: MeshKit, p: Vector3,
	breite: float, hoehe: float, zahl: int
) -> void:
	var schritt: float = breite / float(zahl * 2)

	for i: int in range(zahl * 2):
		var x: float = -breite * 0.5 + schritt * (i + 0.5)
		_b(k, p + Vector3(x, 0, -6),
			Vector3(schritt, hoehe, 12),
			GELB if i % 2 == 0 else SCHWARZ)


static func _presse(k: MeshKit) -> void:
	for x: float in [-1360.0, -325.0, 1240.0]:
		_b(k, Vector3(x, 58.5, 0), Vector3(225, 117, 1960), BRAUN, 8)
	_b(k, Vector3(0, 146, 0), Vector3(3000, 58, 2000), EISEN, 8)

	# Offene Presskammer links, Ausstoßbett rechts.
	for x: float in [-1370.0, 270.0]:
		for z: float in [-746.0, 746.0]:
			_b(k, Vector3(x, 947.5, z),
				Vector3(152, 1275, 169), LACK, 8)
			_b(k, Vector3(x, 242.5, z),
				Vector3(193, 135, 208), GRUND, 6)
			_b(k, Vector3(x, 1672.5, z),
				Vector3(193, 175, 208), GRUND, 6)

			for y: float in [245.0, 1650.0]:
				_bolzen(k, Vector3(x, y, z - 108), -Z, 22)

		_b(k, Vector3(x, 559.5, 0),
			Vector3(16, 769, 1284), BRAUN)
		for z: float in [-520.0, -45.0, 450.0]:
			var s: float = -1.0 if x < 0.0 else 1.0
			_b(k, Vector3(x + s * 53, 527.5, z),
				Vector3(90, 705, 60), EISEN)

	_b(k, Vector3(-550, 600, 764),
		Vector3(1447, 850, 16), GRUND)
	_b(k, Vector3(-550, 252.5, -758),
		Vector3(1447, 155, 91), LACK, 6)
	_handelswarnung(k, Vector3(-550, 250, -803.5), 1400, 99, 14)

	for z: float in [-698.0, 698.0]:
		_b(k, Vector3(-550, 1860, z),
			Vector3(1870, 200, 230), BRAUN, 8)
	for x: float in [-1130.0, -550.0, 30.0]:
		_b(k, Vector3(x, 1865, 0),
			Vector3(170, 190, 1166), LACK, 7)

	# Zylinder, blanke Kolbenstangen und mehrlagiger Stempel.
	for x: float in [-941.0, -159.0]:
		_b(k, Vector3(x, 1820, 0),
			Vector3(196, 152, 1166), GRUND, 7)
		_rad(k, Vector3(x, 1572, 0), Y, 164, 344, OCKER, 18, 5)
		_rad(k, Vector3(x, 1928, 0), Y, 190, 64, EISEN, 18)
		_rad(k, Vector3(x, 1980, 0), Y, 122, 40, BRAUN, 16)
		_rad(k, Vector3(x, 1363, 0), Y, 182, 74, STAHL, 18)
		_rad(k, Vector3(x, 1210, 0), Y, 83, 232, STAHL, 16)
		_rad(k, Vector3(x, 1064, 0), Y, 133, 60, DUNKEL, 14)

		for i: int in 2:
			var dx := 35.0 * float(i)
			_leitung(k, PackedVector3Array([
				Vector3(x + 138, 1570 + dx, 15),
				Vector3(x + 235, 1570 + dx, 50),
				Vector3(x + 265, 1650, 270 + dx),
				Vector3(x + 260, 1810, 500 + dx),
				Vector3(x + 190, 1850, 662),
			]), 18, GUMMI)

	_b(k, Vector3(-550, 972, 0), Vector3(1460, 124, 1260), EISEN, 8)
	_b(k, Vector3(-550, 896, 0), Vector3(1460, 28, 1260), STAHL)
	for i: int in 8:
		_b(k, Vector3(-1180 + i * 180, 869.5, 0),
			Vector3(32, 25, 1240), DUNKEL)

	# Ausstoßrollen und fertiger Ballen.
	for i: int in 7:
		_rad(k, Vector3(507 + i * 143, 222, 82), Z, 57, 1370, EISEN, 10)
	for z: float in [-603.0, 767.0]:
		_b(k, Vector3(941, 211, z), Vector3(1110, 115, 71), BRAUN)
	_ballen(k, Vector3(970, 274, 116))

	_b(k, Vector3(379, 840, -817), Vector3(360, 515, 178), BRAUN, 8)
	_display(k, Vector3(379, 938, -912), 311, 171, "350 BAR")
	for i: int in 3:
		var c: Color = [GRUEN, GELB, ROT][i]
		_rad(k, Vector3(275 + i * 104, 744, -920), Z, 33, 47, c, 12)
	_schrift(k, "HBS 41", Vector3(380, 636, -909), 39, CREME)
	_flicken(k, Vector3(-1123, 1871, -819), 340, 120, LACK)


# ---------------------------------------------------------------------------
# Mechanische Preistafel
# ---------------------------------------------------------------------------

static func _walze(k: MeshKit, p: Vector3, ziffer: int) -> void:
	k.push(p)
	_rad(k, Vector3.ZERO, X, 46, 128, SCHWARZ, 10)
	for i: int in 10:
		var a := float(i) * 36.0
		k.push(Vector3.ZERO, Vector3(a, 0, 0))
		_b(k, Vector3(0, 0, -44), Vector3(123, 29, 7),
			DUNKEL if i % 2 else EISEN)
		if i == 0 or i == 1 or i == 9:
			_schrift(k, str((ziffer + i) % 10), Vector3(0, 0, -48),
				24, CREME)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_rad(k, X * 65 * s, X, 49, 8, MESSING, 12)
	k.pop()


static func _preise(k: MeshKit) -> void:
	_b(k, Vector3(0, 450, 54), Vector3(1200, 900, 12), BRAUN)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 577.5, 450, 8.5),
			Vector3(45, 900, 79), LACK)
		_b(k, Vector3(0, 450 + s * 427.5, 8.5),
			Vector3(1110, 45, 79), LACK)

	_b(k, Vector3(0, 760, 26),
		Vector3(1110, 190, 44), GRUND)
	_schrift(k, "ALTEISEN", Vector3(0, 770, -2), 108, CREME)

	for y: float in [296.0, 636.0]:
		_b(k, Vector3(0, y, 7.5),
			Vector3(1110, 37, 81), EISEN)

	_rad(k, Vector3(0, 491, -6), X, 12, 1110, STAHL, 10)
	var zahlen: Array[int] = [0, 1, 2, 0, 8, 5]

	for i: int in 6:
		var x: float = -437.5 + float(i) * 175.0

		k.push(Vector3(x, 491, -6))
		_rad(k, Vector3.ZERO, X, 38, 122, SCHWARZ, 10)

		for j: int in 10:
			k.push(Vector3.ZERO, Vector3(j * 36.0, 0, 0))
			_b(k, Vector3(0, 0, -42),
				Vector3(122, 23, 12),
				DUNKEL if j % 2 else EISEN)

			if j in [0, 1, 9]:
				_schrift(k, str((zahlen[i] + j) % 10),
					Vector3(0, 0, -53), 22, CREME)
			k.pop()

		for s: float in [-1.0, 1.0]:
			_rad(k, X * 65 * s, X, 49, 8, MESSING, 12)
		k.pop()

		_b(k, Vector3(x, 388, 23),
			Vector3(140, 65, 50), BRAUN)
		_schrift(k, ["FE", "CU", "AL", "NI", "ZN", "SN"][i],
			Vector3(x, 389, -8), 34, CREME)

		_b(k, Vector3(x, 580, 23),
			Vector3(140, 62, 50), GRUND)
		_rad(k, Vector3(x, 575, -13), Z, 15, 22, MESSING, 8)

	for i: int in 7:
		var x: float = -525.0 + float(i) * 175.0
		_b(k, Vector3(x, 466, 12),
			Vector3(22, 303, 72), ROST)
		_bolzen(k, Vector3(x, 492, -28), -Z, 10)

	_b(k, Vector3(0, 161, 26),
		Vector3(1110, 208, 44), GRUND)

	k.push(Vector3(-75, 160, -2), Vector3(0, 0, -3))
	_b(k, Vector3.ZERO, Vector3(835, 152, 12), PAPPE)
	_schrift(k, "CU HEUTE +5", Vector3(0, 0, -12), 65, SCHWARZ)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(345 * s, 47, -10),
			Vector3(84, 40, 8), KLEBER, 0, Vector3(0, 0, s * 13))
	k.pop()

	_rad(k, Vector3(455, 169, -2), Z, 59, 12, MESSING, 20)
	_ring(k, Vector3(455, 169, -13), Z, 49, 5, KUPFERALT, 20, 8)
	_schrift(k, "31", Vector3(455, 169, -14), 31, DUNKEL)
	for s: float in [-1.0, 1.0]:
		for y: float in [78.0, 823.0]:
			_bolzen(k, Vector3(s * 576, y, -31), -Z, 13)
		_b(k, Vector3(s * 570, 450, -40), Vector3(46, 120, 40), EISEN, 3)


# ---------------------------------------------------------------------------
# Staseauslage
# ---------------------------------------------------------------------------

static func _auslage(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 650, 800, 0),
			Vector3(100, 1600, 800), BRAUN, 8)
		_b(k, Vector3(s * 650, 800, -387),
			Vector3(78, 1570, 22), LACK)
		for y: float in [64.0, 543.0, 1023.0, 1534.0]:
			_bolzen(k, Vector3(s * 650, y, -389), -Z, 13)

	_b(k, Vector3(0, 800, 394), Vector3(1250, 1570, 12), GRUND)

	for i: int in 4:
		var y := 53.0 + float(i) * 498.0
		_b(k, Vector3(0, y, 0), Vector3(1290, 58, 780), LACK, 5)
		_b(k, Vector3(0, y - 4, -386), Vector3(1270, 59, 27), EISEN)

	for i: int in 3:
		var y := 53.0 + float(i) * 498.0

		# Eigene Feldspule mit innerer Lichtkante und Speiseleitung.
		_rad(k, Vector3(-118, y + 47, 0), Y, 270, 56, DUNKEL, 20)
		_ring(k, Vector3(-118, y + 74, 0), Y, 230, 25, MESSING, 22, 6)
		_ring(k, Vector3(-118, y + 79, 0), Y, 194, 12, CYAN, 20, 5)
		_b(k, Vector3(-118, y + 59, 305), Vector3(96, 65, 178), EISEN)
		_leitung(k, PackedVector3Array([
			Vector3(-118, y + 60, 320),
			Vector3(-245, y + 100, 362),
			Vector3(-437, y + 122, 366),
			Vector3(-575, y + 81, 355),
		]), 14, GUMMI)

		# Schmale Probenträger halten die Ware bei ausgeschaltetem Feld.
		_rad(k, Vector3(-118, y + 123, 0), Y, 24, 115, STAHL, 8)
		_rad(k, Vector3(-118, y + 175, 0), Y, 100, 18, DUNKEL, 12)

		match i:
			0:
				_zahnrad(k, Vector3(-118, y + 280, 0), Z, 140, 50, STAHL, 12)
			1:
				_ventil(k, Vector3(-118, y + 233, 0), 0.94)
			2:
				_trommel(k, Vector3(-118, y + 286, 0), 111, 142)

		_b(k, Vector3(412, y + 218, 186),
			Vector3(274, 349, 37), BRAUN, 5)
		_b(k, Vector3(412, y + 217, 164),
			Vector3(248, 320, 12), DUNKEL)
		_schrift(k, ["RAD", "VENTIL", "KABEL"][i],
			Vector3(412, y + 306, 155), 40, CREME)
		_schrift(k, ["35 CR", "68 CR", "24 CR"][i],
			Vector3(412, y + 208, 155), 57, GELB)
		_siegel(k, Vector3(412, y + 112, 154), 39, str(21 + i))
		_b(k, Vector3(412, y + 45, 186),
			Vector3(287, 60, 95), EISEN)

		for j: int in 4:
			_rad(k, Vector3(-546, y + 104 + j * 71, 381),
				Z, 17, 28, CYAN if j == i else DUNKEL, 8)

	_schrift(k, "PROBEN", Vector3(0, 1544, -401), 42, CREME)


# ---------------------------------------------------------------------------
# Funkwerbung
# ---------------------------------------------------------------------------

static func _funk(k: MeshKit) -> void:
	_b(k, Vector3(0, 25, 100), Vector3(395, 50, 400), BRAUN, 7)
	_rad(k, Vector3(0, 78, 130), Y, 109, 87, EISEN, 16)
	_rohr(k, Vector3(0, 646, 130), Y, 52, 1160, 9, LACK, 16)
	for y: float in [210.0, 680.0, 999.0]:
		_rohr(k, Vector3(0, y, 130), Y, 65, 48, 22, STAHL, 12)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 159, 44, 30),
			Vector3(0, 408, 130), 23, BRAUN)
		_bolzen(k, Vector3(s * 147, 50, 235), Y, 16)

	# Hohles Horn mit zurückgebördelter Mündung.
	k.push(Vector3(0, 1120, -41), Vector3(90, 0, 0))
	_mat(k, BRAUN)
	k.lathe(PackedVector2Array([
		Vector2(270, -259),
		Vector2(280, -259),
		Vector2(280, -238),
		Vector2(224, -200),
		Vector2(160, -124),
		Vector2(108, -28),
		Vector2(73, 86),
		Vector2(66, 145),
		Vector2(55, 145),
		Vector2(62, 82),
		Vector2(97, -33),
		Vector2(149, -130),
		Vector2(214, -208),
		Vector2(270, -245),
		Vector2(270, -259),
	]), 28)
	k.pop()

	_ring(k, Vector3(0, 1120, -286), Z, 267, 13, LACK, 28, 6)
	_rad(k, Vector3(0, 1120, 149), Z, 94, 150, DUNKEL, 16, 5)
	_rad(k, Vector3(0, 1120, 228), Z, 75, 58, STAHL, 14)
	_rad(k, Vector3(0, 1120, 81), Z, 50, 46, SCHWARZ, 12)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 108, 1045, 130),
			Vector3(37, 226, 130), EISEN, 5)
		_rad(k, Vector3(s * 110, 1120, 125), X, 35, 77, MESSING, 10)
	_b(k, Vector3(0, 952, 130), Vector3(245, 60, 143), GRUND, 6)

	# Werbeschild mit eigener Rückwand und verblichenen Reliefbuchstaben.
	_b(k, Vector3(0, 574, 68), Vector3(800, 334, 14), GRUND)
	_rahmen(k, Vector3(0, 574, 52), 800, 334, 39, 30, LACK)
	_b(k, Vector3(0, 574, 55), Vector3(748, 282, 14), BRAUN)
	_schrift(k, "ALTEISEN", Vector3(0, 634, 46), 96, CREME)
	_schrift(k, "KAUFT", Vector3(0, 505, 46), 98, CREME)
	for y: float in [458.0, 690.0]:
		_b(k, Vector3(0, y, 113), Vector3(610, 44, 95), EISEN)

	# Mikrofonkapsel mit gelochtem Schutzkorb.
	_stab(k, Vector3(40, 314, 130), Vector3(225, 324, 30), 18, STAHL)
	_rad(k, Vector3(225, 324, 12), Z, 58, 102, DUNKEL, 14)
	_rad(k, Vector3(225, 324, -38), Z, 49, 16, EISEN, 14)
	for i: int in 5:
		_b(k, Vector3(225, 294 + i * 15, -47),
			Vector3(71, 6, 9), SCHWARZ)
	_leitung(k, PackedVector3Array([
		Vector3(225, 324, 63), Vector3(247, 235, 87),
		Vector3(192, 166, 96), Vector3(76, 174, 123),
		Vector3(52, 225, 133),
	]), 10, GUMMI)


# ---------------------------------------------------------------------------
# Eichplaketten und wiederholte Prüfungen
# ---------------------------------------------------------------------------

static func _plaketten(k: MeshKit) -> void:
	_b(k, Vector3(0, 200, 24), Vector3(500, 400, 12), BRAUN, 3)
	_rahmen(k, Vector3(0, 200, 13), 500, 400, 24, 23, LACK)
	_b(k, Vector3(0, 323, 13), Vector3(452, 82, 12), GRUND)
	_schrift(k, "EICHAMT 7", Vector3(0, 325, 5), 46, CREME)

	for s: float in [-1.0, 1.0]:
		for y: float in [30.0, 370.0]:
			_bolzen(k, Vector3(s * 229, y, 1), -Z, 10)

	for i: int in 3:
		var x := -151.0 + float(i) * 151.0
		var p := Vector3(x, 205, 11)
		if i == 2:
			# Die letzte Plakette wurde über einer alten Niete festgezogen.
			k.push(p, Vector3(0, 7, -6))
			_rad(k, Vector3.ZERO, Z, 63, 12, MESSING, 18)
			_ring(k, Vector3(0, 0, -6), Z, 52, 3, KUPFERALT, 16, 5)
			_schrift(k, "29", Vector3(0, 0, -8), 35, DUNKEL)
			_b(k, Vector3(33, -41, -7), Vector3(45, 25, 7),
				KUPFERALT, 0, Vector3(-17, 0, -18))
			k.pop()
		else:
			_siegel(k, p, 63, "17" if i == 0 else "23")

		for j: int in 8:
			var a := TAU * float(j) / 8.0
			var q := p + Vector3(sin(a) * 43, cos(a) * 43, -6)
			_rad(k, q, Z, 2.8, 5, KUPFERALT, 5)

		# Drahtplombe unter jedem Prüfstempel.
		_leitung(k, PackedVector3Array([
			Vector3(x - 25, 155, 5),
			Vector3(x - 20, 120, -5),
			Vector3(x, 93, -10),
			Vector3(x + 21, 119, -5),
			Vector3(x + 24, 156, 5),
		]), 3.5, STAHL, 5)
		_rad(k, Vector3(x, 91, -10), Z, 25, 22,
			ROT if i == 2 else EISEN, 12)
		_schrift(k, str(i + 4), Vector3(x, 91, -22), 21, CREME)

	_b(k, Vector3(0, 43, 10), Vector3(347, 39, 12), STAHL)
	_schrift(k, "TKM 0482", Vector3(0, 43, 2), 24, DUNKEL)
	_rad(k, Vector3(151, 91, -23), Z, 12, 14, GRUND, 8)

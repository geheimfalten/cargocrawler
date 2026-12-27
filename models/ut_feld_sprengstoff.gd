extends RefCounted

## Feldtechnik und Bergbauausrüstung der Werft.
## Werkstattmaße in Millimetern, Schnittstelle in Metern.
## Die Sprengausrüstung besteht ausschließlich aus äußeren Spielmodellen.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const ROT := Color("a33729")
const OCKER := Color("b58034")
const GELB := Color("e0b324")
const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("c0c9ca")
const EISEN := Color("505b60")
const DUNKEL := Color("343f45")
const NAHT := Color("818783")
const MESSING := Color("b89050")
const KUPFER := Color("b9784a")
const KUPFERHELL := Color("d49a67")
const PATINA := Color("637e72")
const GUMMI := Color("252a2d")
const SCHLAUCH := Color("30383b")
const KABELROT := Color("9e3029")
const PORZELLAN := Color("ded9c5")
const CREME := Color("e7dfc5")
const PAPIER := Color("dfd3ad")
const BAND := Color("ada386")
const HOLZ := Color("875136")
const HOLZHELL := Color("a16a42")
const GLAS := Color("527679")
const BILD := Color("112124")
const FELD := Color("66f2d9")
const GRUEN := Color("83d59b")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_traktor_schale",
		"ut_traktor_ring",
		"ut_traktor_stab",
		"ut_traktor_haengend",
		"ut_stase_generator",
		"ut_stase_gitter",
		"ut_stase_kapsel",
		"ut_feldregler",
		"ut_feldkabel_dose",
		"ut_sprengkiste",
		"ut_ladungsrohr",
		"ut_haftladung",
		"ut_zuendkabelrolle",
		"ut_zuender",
		"ut_ladungsregal",
		"ut_ladegeraet",
		"ut_bohrlochkappe",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_traktor_schale":
			_traktor_schale(k)
		"ut_traktor_ring":
			_traktor_ring(k)
		"ut_traktor_stab":
			_traktor_stab(k)
		"ut_traktor_haengend":
			_traktor_haengend(k)
		"ut_stase_generator":
			_stase_generator(k)
		"ut_stase_gitter":
			_stase_gitter(k)
		"ut_stase_kapsel":
			_stase_kapsel(k)
		"ut_feldregler":
			_feldregler(k)
		"ut_feldkabel_dose":
			_feldkabel_dose(k)
		"ut_sprengkiste":
			_sprengkiste(k)
		"ut_ladungsrohr":
			_ladungsrohr(k)
		"ut_haftladung":
			_haftladung(k)
		"ut_zuendkabelrolle":
			_zuendkabelrolle(k)
		"ut_zuender":
			_zuender(k)
		"ut_ladungsregal":
			_ladungsregal(k)
		"ut_ladegeraet":
			_ladegeraet(k)
		"ut_bohrlochkappe":
			_bohrlochkappe(k)
		_:
			push_error("Unbekanntes Werftteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstattgrundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, ROT, OCKER, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING,
			KUPFER, KUPFERHELL, PATINA]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ, KABELROT]:
		k.mat(c, 0.04, 0.78)
	elif c == FELD:
		k.mat(c, 0.12, 0.18, 1.0)
	elif c == GRUEN:
		k.mat(c, 0.08, 0.33, 0.4)
	elif c == GLAS:
		k.mat(c, 0.23, 0.16)
	elif c == PORZELLAN:
		k.mat(c, 0.05, 0.31)
	else:
		k.mat(c, 0.08, 0.69)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, fase := 0.0, rot := Vector3.ZERO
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
	_rad(k, (a + b) * 0.5, b - a, r, a.distance_to(b), c, n)


static func _holm(
	k: MeshKit, a: Vector3, b: Vector3,
	w: float, t: float, c: Color, fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), t), fase)
	k.pop()


static func _rohr(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, wand: float, c: Color, n := 12
) -> void:
	var l := a.distance_to(b)
	var innen := r - wand

	_stoff(k, c)
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, l),
		Vector2(innen, l),
		Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color,
	n := 14, m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _oval(
	k: MeshKit, p: Vector3, r: Vector3,
	c: Color, n := 12, m := 7
) -> void:
	_stoff(k, c)
	k.push(p)
	k.ellipsoid(r, n, m)
	k.pop()


static func _schlauch(
	k: MeshKit, p: PackedVector3Array,
	r: float, c := SCHLAUCH, sub := 2, n := 7
) -> void:
	_stoff(k, c)
	k.tube(MeshKit.smooth_points(p, sub), r, n, true)


static func _profil(
	k: MeshKit, p: Vector3, poly: PackedVector2Array,
	t: float, c: Color, rot := Vector3.ZERO,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(poly, t, fase)
	k.pop()


static func _rahmen(
	k: MeshKit, p: Vector3,
	aussen: Vector2, innen: Vector2,
	t: float, c: Color, rot := Vector3.ZERO,
	r := 12.0, seg := 2
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.frame(
		MeshKit.round_rect(aussen.x, aussen.y, r, seg),
		MeshKit.round_rect(innen.x, innen.y, r * 0.55, seg),
		t
	)
	k.pop()


static func _schraube(
	k: MeshKit, p: Vector3, normal: Vector3, r := 12.0
) -> void:
	_rad(k, p + normal * r * 0.12,
		normal, r, r * 0.96, STAHL, 6)


## Die einzelnen Druckstriche werden als geschlossene Körper eingesetzt.
static func _druck(
	k: MeshKit, p: Vector3, text: String,
	h: float, c: Color, rot := Vector3.ZERO
) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var punkte: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, rot)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stoff(k, c)

	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var d := (b - a).abs()
		k.box(Vector3(d.x * 0.96, d.y, 6), 0.0, (a + b) * 0.5)

	k.pop()
	k.pop()


static func _schild(
	k: MeshKit, p: Vector3, text: String,
	h: float, rot := Vector3.ZERO,
	grund := SCHWARZ, tinte := CREME
) -> void:
	var w := float(text.length() * 6 - 1) * h / 7.0

	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w + h * 0.67, h * 1.53, 12), grund)
	_druck(k, Vector3(0, 0, -6), text, h, tinte)
	k.pop()


static func _zettel(
	k: MeshKit, p: Vector3, nummer: String,
	rot := Vector3.ZERO
) -> void:
	k.push(p, rot)

	_b(k, Vector3.ZERO, Vector3(111, 139, 9), PAPIER)
	_b(k, Vector3(-17, 64, -4),
		Vector3(76, 19, 9), BAND, 0.0, Vector3(0, 0, -7))
	_b(k, Vector3(27, -63, -4),
		Vector3(49, 18, 9), BAND, 0.0, Vector3(0, 0, 9))

	_druck(k, Vector3(0, 27, -5), nummer, 28, SCHWARZ,
		Vector3(0, 0, -4))

	for i: int in 3:
		_b(k, Vector3(-5, -9 - i * 14, -5),
			Vector3(77 - i * 8, 4, 7), EISEN)

	k.pop()


static func _warnband(
	k: MeshKit, p: Vector3, w: float, h: float,
	zahl: int, rot := Vector3.ZERO
) -> void:
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w, h, 12), GELB)
	var teil := w / float(zahl)
	var schraeg := minf(h * 0.52, teil * 0.30)

	for i: int in zahl:
		_profil(k, Vector3(-w * 0.5 + teil * i, 0, -6),
			PackedVector2Array([
				Vector2(0, -h * 0.46),
				Vector2(teil * 0.45, -h * 0.46),
				Vector2(teil * 0.45 + schraeg, h * 0.46),
				Vector2(schraeg, h * 0.46),
			]), 8, SCHWARZ)
	k.pop()


static func _naht(
	k: MeshKit, a: Vector3, b: Vector3,
	r := 8.0, zahl := 9
) -> void:
	var punkte := PackedVector3Array()
	var radien := PackedFloat32Array()
	var basis := MeshKit.basis_y(b - a)

	for i: int in zahl + 1:
		var t := float(i) / float(zahl)
		var q := a.lerp(b, t)
		q += basis.x * sin(i * 2.71) * r * 0.16
		punkte.push_back(q)
		radien.push_back(r * (1.0 + 0.14 * sin(i * 3.48)))

	k.mat(NAHT, 0.8, 0.4)
	k.tube(punkte, r, 6, true, radien)


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float,
	c: Color, rot := Vector3.ZERO
) -> void:
	var poly := PackedVector2Array([
		Vector2(-w * 0.49, -h * 0.43),
		Vector2(w * 0.31, -h * 0.50),
		Vector2(w * 0.50, -h * 0.26),
		Vector2(w * 0.47, h * 0.46),
		Vector2(-w * 0.34, h * 0.50),
		Vector2(-w * 0.50, h * 0.22),
	])

	k.push(p, rot)
	_profil(k, Vector3.ZERO, poly, 14, c)

	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_naht(k, Vector3(a.x, a.y, -4),
			Vector3(b.x, b.y, -4), 7, 3)

	k.pop()


## Hohles Blechgehäuse. p ist die Mitte des Außenmaßes.
static func _kasten(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, offen := false
) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z

	k.push(p)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * (w * 0.5 - 6), 0, 0),
			Vector3(12, h, t), c)
		_b(k, Vector3(0, d * (h * 0.5 - 6), 0),
			Vector3(w - 12, 12, t - 8), c)

	_b(k, Vector3(0, 0, t * 0.5 - 6),
		Vector3(w - 12, h - 12, 12), c)

	if not offen:
		_b(k, Vector3(0, 0, -t * 0.5 + 6),
			Vector3(w - 12, h - 12, 12), c)

	k.pop()


static func _instrument(
	k: MeshKit, p: Vector3, r: float, winkel: float
) -> void:
	k.push(p)

	_rad(k, Vector3.ZERO, Vector3.FORWARD,
		r, 24, SCHWARZ, 16, 3)
	_rad(k, Vector3(0, 0, -13), Vector3.FORWARD,
		r * 0.85, 10, CREME, 16)

	for i: int in 9:
		k.push(Vector3(0, -r * 0.13, -18), Vector3(0, 0, -68 + i * 17))
		_b(k, Vector3(0, r * 0.69, 0),
			Vector3(4, r * 0.15, 7), ROT if i >= 7 else SCHWARZ)
		k.pop()

	k.push(Vector3(0, -r * 0.13, -19), Vector3(0, 0, winkel))
	_b(k, Vector3(0, r * 0.29, 0),
		Vector3(5, r * 0.71, 8), ROT)
	k.pop()

	_rad(k, Vector3(0, -r * 0.13, -22),
		Vector3.FORWARD, r * 0.09, 9, EISEN, 8)
	k.pop()


static func _schalter(k: MeshKit, p: Vector3, an: bool) -> void:
	_rad(k, p, Vector3.FORWARD, 23, 25, EISEN, 8)
	var ende := p + Vector3(0, 27 if an else -27, -42)
	_stab(k, p, ende, 7, STAHL, 6)
	_rad(k, ende, Vector3.RIGHT, 11, 33,
		ROT if an else SCHWARZ, 8)


# ---------------------------------------------------------------------------
# Emitterschale
# Kugelgelenk im Ursprung. Der Schalenmittelpunkt liegt darüber.
# ---------------------------------------------------------------------------

static func _traktor_schale(k: MeshKit) -> void:
	_rad(k, Vector3(0, -417, 0), Vector3.UP,
		359, 66, EISEN, 24, 7)
	_rad(k, Vector3(0, -366, 0), Vector3.UP,
		288, 62, BRAUN, 20, 6)
	_rohr(k, Vector3(0, -351, 0), Vector3(0, -115, 0),
		205, 28, LACK, 20)
	_rad(k, Vector3(0, -125, 0), Vector3.UP,
		224, 52, DUNKEL, 20, 5)

	_oval(k, Vector3.ZERO, Vector3(187, 187, 187),
		STAHL, 20, 12)

	# Horizontaler Gabelträger und seitliche Lager.
	_b(k, Vector3(0, 42, 42),
		Vector3(1190, 102, 150), BRAUN, 12)

	for d: float in [-1.0, 1.0]:
		_profil(k, Vector3(d * 584, 0, 0), PackedVector2Array([
			Vector2(-153, 12),
			Vector2(148, 12),
			Vector2(245, 220),
			Vector2(200, 425),
			Vector2(76, 499),
			Vector2(-58, 449),
			Vector2(-123, 236),
		]), 72, LACK, Vector3(0, 90, 0), 8)

		_rad(k, Vector3(d * 601, 263, 0),
			Vector3.RIGHT, 133, 142, EISEN, 16, 5)
		_rad(k, Vector3(d * 673, 263, 0),
			Vector3.RIGHT, 91, 54, STAHL, 12, 4)

		for i: int in 6:
			var a := TAU * float(i) / 6.0
			_schraube(k,
				Vector3(d * 693, 263 + 67 * cos(a), 67 * sin(a)),
				Vector3.RIGHT * d, 10)

	# Parabolische Außen- und Innenhaut um die Z-Achse.
	k.push(Vector3(0, 263, 0), Vector3(90, 0, 0),
		Vector3(1.0, 1.0, 0.82))

	k.mat(STAHL, 0.8, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(126, 181),
		Vector2(226, 151),
		Vector2(342, 92),
		Vector2(444, 10),
		Vector2(535, -97),
		Vector2(574, -159),
		Vector2(586, -151),
		Vector2(547, -86),
		Vector2(456, 21),
		Vector2(351, 104),
		Vector2(232, 165),
		Vector2(126, 195),
		Vector2(126, 181),
	]), 32, 35.0)

	k.mat(ROST, 0.1, 0.72)
	k.push(Vector3(0, -150, 0))
	k.torus(576, 17, 32, 6)
	k.pop()

	# Hintere Versteifungsrippen folgen dem Schalenprofil.
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(134, 184),
			Vector2(252, 147),
			Vector2(365, 85),
			Vector2(469, 0),
			Vector2(568, -128),
			Vector2(552, -75),
			Vector2(471, 40),
			Vector2(352, 137),
			Vector2(145, 226),
		]), 14, BRAUN if i % 3 == 0 else EISEN)
		k.pop()

	k.pop()

	# Achsträger an der Schalenrückseite.
	for d: float in [-1.0, 1.0]:
		_holm(k, Vector3(d * 545, 263, 0),
			Vector3(d * 132, 263, 207), 75, 58, GRUND, 5)

	_rad(k, Vector3(0, 263, 203),
		Vector3.BACK, 171, 126, BRAUN, 20, 5)
	_rohr(k, Vector3(0, 263, 236),
		Vector3(0, 263, 574), 138, 31, DUNKEL, 16)

	for i: int in 8:
		var z := 274.0 + i * 37.0
		_rohr(k, Vector3(0, 263, z),
			Vector3(0, 263, z + 15), 187, 61,
			STAHL if i != 5 else ROST, 16)

	_rad(k, Vector3(0, 263, 581),
		Vector3.BACK, 151, 59, LACK, 16)
	_rad(k, Vector3(0, 263, 647),
		Vector3.BACK, 94, 106, EISEN, 12)

	# Zentraler Strahlkern.
	_rohr(k, Vector3(0, 263, 195),
		Vector3(0, 263, -467), 128, 27, BRAUN, 20)

	for i: int in 6:
		var z := -67.0 - i * 65.0
		_rohr(k, Vector3(0, 263, z),
			Vector3(0, 263, z - 31), 149, 30, KUPFER, 16)

	_rohr(k, Vector3(0, 263, -449),
		Vector3(0, 263, -579), 143, 39, PORZELLAN, 20)
	_rohr(k, Vector3(0, 263, -559),
		Vector3(0, 263, -626), 153, 36, MESSING, 20)
	_oval(k, Vector3(0, 263, -610),
		Vector3(130, 130, 90), FELD, 20, 10)

	for i: int in 3:
		var x := -74.0 + i * 74.0
		_schlauch(k, PackedVector3Array([
			Vector3(x, -271, 148),
			Vector3(x - 31, -244, 323),
			Vector3(x - 65, -80, 457),
			Vector3(x - 61, 93, 495),
			Vector3(x, 203, 483),
		]), 20, KUPFER if i == 1 else SCHLAUCH)

	_b(k, Vector3(-53, -78, 450),
		Vector3(225, 39, 67), BAND, 4)

	_schild(k, Vector3(0, -360, -287), "HBS-7", 42)


# ---------------------------------------------------------------------------
# Ringemitter
# Zwölf getrennte Spulenpakete auf einem geschlossenen Ringträger.
# Der freie Radius beträgt durchgehend 750 mm.
# ---------------------------------------------------------------------------

static func _traktor_ring(k: MeshKit) -> void:
	_rohr(k, Vector3(0, 0, -113),
		Vector3(0, 0, 113), 848, 98, EISEN, 48)

	for d: float in [-1.0, 1.0]:
		_ring(k, Vector3(0, 0, d * 119),
			Vector3.BACK, 801, 31, BRAUN, 40, 6)

	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 30))

		var c := LACK if i % 3 != 1 else GRUND

		_b(k, Vector3(0, 862, 0),
			Vector3(296, 136, 286), c, 10)

		_b(k, Vector3(0, 942, 0),
			Vector3(246, 85, 264), DUNKEL, 7)

		for j: int in 5:
			var z := -112.0 + 56.0 * j
			_b(k, Vector3(0, 949, z),
				Vector3(263, 65, 26),
				KUPFER if j % 2 == 0 else KUPFERHELL, 4)

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(d * 130, 891, 0),
				Vector3(37, 155, 316), PORZELLAN, 5)
			_b(k, Vector3(0, 864, d * 161),
				Vector3(283, 92, 48), c, 5)

			_rad(k, Vector3(d * 95, 862, -183),
				Vector3.FORWARD, 20, 34, STAHL, 6)

		_b(k, Vector3(0, 780, -119),
			Vector3(177, 42, 36), SCHWARZ, 4)
		_b(k, Vector3(0, 779, -138),
			Vector3(143, 21, 14), FELD)

		if i % 3 == 0:
			_b(k, Vector3(0, 981, 0),
				Vector3(102, 38, 177), ROST, 4)

		# Vorgebogener Anschluss zwischen benachbarten Spulen.
		_schlauch(k, PackedVector3Array([
			Vector3(111, 899, 110),
			Vector3(179, 902, 125),
			Vector3(248, 874, 129),
			Vector3(337, 815, 118),
		]), 14, SCHLAUCH, 2, 6)

		k.pop()

	_schild(k, Vector3(0, -865, -185), "TKM", 43)


# ---------------------------------------------------------------------------
# Handtraktor
# ---------------------------------------------------------------------------

static func _traktor_stab(k: MeshKit) -> void:
	# Griffmitte und Handschutz.
	_b(k, Vector3(0, -28, 0),
		Vector3(84, 162, 85), GUMMI, 12, Vector3(-8, 0, 0))
	_b(k, Vector3(0, -109, 12),
		Vector3(108, 32, 98), BRAUN, 5)

	for i: int in 4:
		_b(k, Vector3(0, -36 - i * 17, -34 + i * 2),
			Vector3(89, 8, 20), SCHWARZ, 2)

	k.mat(EISEN, 0.8, 0.4)
	k.tube(PackedVector3Array([
		Vector3(0, 16, -123),
		Vector3(0, -69, -125),
		Vector3(0, -92, -98),
		Vector3(0, -96, -16),
	]), 11, 8, true)

	_b(k, Vector3(0, -21, -71),
		Vector3(21, 68, 23), MESSING, 3, Vector3(-15, 0, 0))

	_b(k, Vector3(0, 53, 43),
		Vector3(161, 130, 345), LACK, 11)
	_b(k, Vector3(0, 111, 42),
		Vector3(133, 28, 263), BRAUN, 5)

	# Rückwärtige Energiepatrone.
	_rad(k, Vector3(0, 41, 316),
		Vector3.BACK, 76, 234, DUNKEL, 12)
	_rohr(k, Vector3(0, 41, 403),
		Vector3(0, 41, 504), 83, 23, BRAUN)
	_rad(k, Vector3(0, 41, 521),
		Vector3.BACK, 69, 58, STAHL, 12)

	# Stab und Spulensatz.
	_stab(k, Vector3(0, 40, -103),
		Vector3(0, 0, -268), 54, EISEN, 12)
	_rohr(k, Vector3(0, 0, -245),
		Vector3(0, 0, -581), 57, 17, BRAUN)

	for i: int in 5:
		var z := -284.0 - i * 51.0
		_rohr(k, Vector3(0, 0, z),
			Vector3(0, 0, z - 23), 79, 31, KUPFER, 10)

	_rohr(k, Vector3(0, 0, -531),
		Vector3(0, 0, -606), 68, 23, PORZELLAN)
	_oval(k, Vector3(0, 0, -600),
		Vector3(49, 49, 50), FELD, 12, 6)

	# Seitliche Bügel schützen das Handgerät.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 97, 33, -21),
			Vector3(56, 70, 155), GRUND, 7)

		_schlauch(k, PackedVector3Array([
			Vector3(d * 87, 42, -58),
			Vector3(d * 101, 48, -178),
			Vector3(d * 83, 22, -262),
			Vector3(d * 53, 0, -307),
		]), 10, SCHLAUCH, 2, 6)


# ---------------------------------------------------------------------------
# Deckenprojektor
# Die ausdrücklich vorgegebenen Montage- und Mündungskoordinaten
# ergeben eine Gesamthöhe von 1,5 m.
# ---------------------------------------------------------------------------

static func _traktor_haengend(k: MeshKit) -> void:
	_b(k, Vector3(0, 971, 0),
		Vector3(1200, 58, 1200), BRAUN, 11)
	_b(k, Vector3(0, 911, 0),
		Vector3(1027, 82, 1027), GRUND, 8)

	for x: float in [-498, 498]:
		for z: float in [-498, 498]:
			_rad(k, Vector3(x, 927, z),
				Vector3.DOWN, 53, 64, STAHL, 10)
			_schraube(k, Vector3(x, 894, z), Vector3.DOWN, 24)

	_rad(k, Vector3(0, 846, 0), Vector3.UP,
		342, 124, DUNKEL, 24, 6)
	_rohr(k, Vector3(0, 509, 0), Vector3(0, 801, 0),
		265, 36, LACK, 24)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 45 + i * 90, 0))

		var a := Vector3(519, 906, 0)
		var b := Vector3(343, 34, 0)

		if i == 2:
			_holm(k, a, Vector3(462, 482, 16),
				75, 74, ROST, 5)
			_holm(k, Vector3(462, 492, 16), b,
				75, 74, ROST, 5)
		else:
			_holm(k, a, b, 75, 74, LACK, 5)

		_b(k, Vector3(513, 881, 0),
			Vector3(123, 121, 142), EISEN, 6)
		_b(k, Vector3(342, 45, 0),
			Vector3(141, 147, 131), BRAUN, 6)
		_rad(k, Vector3(345, 48, 0),
			Vector3.BACK, 47, 168, STAHL, 10)

		_schlauch(k, PackedVector3Array([
			Vector3(283, 825, 0),
			Vector3(378, 688, 21),
			Vector3(400, 461, 29),
			Vector3(383, 258, 22),
			Vector3(330, 45, 8),
		]), 21)

		k.pop()

	# Hohlkegel, innere Projektorfläche und breite Mündung.
	k.mat(BRAUN, 0.1, 0.72)
	k.lathe(PackedVector2Array([
		Vector2(535, -447),
		Vector2(517, -356),
		Vector2(412, -89),
		Vector2(350, 163),
		Vector2(281, 493),
		Vector2(275, 555),
		Vector2(239, 555),
		Vector2(247, 480),
		Vector2(318, 152),
		Vector2(380, -97),
		Vector2(481, -363),
		Vector2(502, -447),
		Vector2(535, -447),
	]), 28)

	for i: int in 7:
		var y := 100.0 + i * 59.0
		var r := 375.0 - i * 13.0
		_rohr(k, Vector3(0, y, 0), Vector3(0, y + 28, 0),
			r, 48, KUPFER if i % 2 == 0 else STAHL, 20)

	_rohr(k, Vector3(0, -500, 0), Vector3(0, -417, 0),
		553, 69, EISEN, 28)
	_rohr(k, Vector3(0, -489, 0), Vector3(0, -451, 0),
		499, 29, FELD, 28)

	_rad(k, Vector3(0, 461, 0), Vector3.UP,
		264, 43, GLAS, 20)
	_rad(k, Vector3(0, 429, 0), Vector3.UP,
		175, 34, FELD, 20)

	_warnband(k, Vector3(0, 967, -594), 756, 39, 12)


# ---------------------------------------------------------------------------
# Stasegenerator
# Der Würfel x/z = +/-250 und y = 250 bis 750 bleibt vollständig frei.
# ---------------------------------------------------------------------------

static func _stase_generator(k: MeshKit) -> void:
	_b(k, Vector3(0, 41, 0),
		Vector3(1200, 82, 800), DUNKEL, 9)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 455, 122, 0),
			Vector3(256, 116, 752), BRAUN, 7)
		_b(k, Vector3(0, 117, d * 310),
			Vector3(883, 91, 91), GRUND, 6)

	_b(k, Vector3(0, 186, 0),
		Vector3(756, 55, 615), EISEN, 6)

	# Vier Spulentürme mit keramischen Zwischenstücken.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * 443.0
			var z := sz * 253.0

			_rad(k, Vector3(x, 208, z), Vector3.UP,
				138, 118, EISEN, 16, 4)
			_rohr(k, Vector3(x, 249, z), Vector3(x, 1624, z),
				91, 21, BRAUN, 14)

			for i: int in 6:
				var y := 282.0 + i * 210.0
				_rohr(k, Vector3(x, y, z),
					Vector3(x, y + 138, z),
					113, 31, KUPFER, 14)
				_rohr(k, Vector3(x, y + 122, z),
					Vector3(x, y + 176, z),
					124, 45, PORZELLAN, 12)

				_rohr(k, Vector3(x, y + 32, z),
					Vector3(x, y + 51, z),
					121, 16, KUPFERHELL, 12)

			_rad(k, Vector3(x, 1581, z), Vector3.UP,
				128, 107, LACK, 16, 5)
			_rad(k, Vector3(x, 1652, z), Vector3.UP,
				93, 58, STAHL, 12)

			_b(k, Vector3(x - sx * 105, 864, z),
				Vector3(47, 1023, 74), EISEN, 5)

			for j: int in 4:
				_b(k, Vector3(x - sx * 131, 438 + j * 256, z),
					Vector3(18, 128, 53), FELD)

			_schlauch(k, PackedVector3Array([
				Vector3(x, 198, z),
				Vector3(x + sx * 122, 335, z),
				Vector3(x + sx * 129, 882, z),
				Vector3(x + sx * 118, 1441, z),
				Vector3(x, 1612, z),
			]), 13, SCHLAUCH)

			for y: float in [546, 1128]:
				_b(k, Vector3(x + sx * 116, y, z),
					Vector3(62, 33, 52), BAND)

	# Obere Verteilung und Servicebrücke.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(0, 1683, d * 253),
			Vector3(998, 76, 124), GRUND, 6)
		_b(k, Vector3(d * 443, 1690, 0),
			Vector3(116, 90, 562), LACK, 7)

	_kasten(k, Vector3(0, 1726, 0),
		Vector3(499, 148, 533), BRAUN)
	_schild(k, Vector3(0, 1723, -270), "VEKTRA", 58)

	# Bedienpult vor der freien Kammer.
	_b(k, Vector3(0, 472, -335),
		Vector3(465, 712, 110), GRUND, 9)
	_b(k, Vector3(0, 806, -331),
		Vector3(553, 215, 106), LACK, 10)

	for x: float in [-137, 137]:
		_instrument(k, Vector3(x, 837, -378), 57,
			-31 if x < 0 else 17)

	for i: int in 5:
		_rad(k, Vector3(-164 + i * 82, 739, -387),
			Vector3.FORWARD, 17, 26,
			MESSING if i == 2 else SCHWARZ, 8)

	_warnband(k, Vector3(0, 158, -383), 401, 55, 8)


# ---------------------------------------------------------------------------
# Feldtür
# Freier Durchgang zwischen x = +/-1100 und y = 200 bis 2400.
# ---------------------------------------------------------------------------

static func _stase_gitter(k: MeshKit) -> void:
	_b(k, Vector3(0, 45, 0),
		Vector3(3000, 90, 300), EISEN, 7)
	_b(k, Vector3(0, 133, 0),
		Vector3(2952, 112, 251), BRAUN, 7)
	_b(k, Vector3(0, 185, 0),
		Vector3(2243, 30, 259), STAHL, 4)

	for d: float in [-1.0, 1.0]:
		var x := d * 1300.0

		_kasten(k, Vector3(x, 1300, 36),
			Vector3(354, 2390, 216), GRUND)

		_b(k, Vector3(d * 1469, 1301, 0),
			Vector3(62, 2398, 287), BRAUN, 6)

		_b(k, Vector3(d * 1155, 1301, 0),
			Vector3(101, 2223, 131), EISEN, 5)

		for i: int in 8:
			var y := 338.0 + i * 273.0
			_b(k, Vector3(x, y, -82),
				Vector3(257, 218, 93), LACK, 8)

			for j: int in 3:
				_b(k, Vector3(x, y - 64 + j * 63, -128),
					Vector3(221, 27, 38), KUPFER, 4)

			_b(k, Vector3(d * 1140, y, -25),
				Vector3(80, 193, 159), PORZELLAN, 6)
			_b(k, Vector3(d * 1108, y, -35),
				Vector3(16, 151, 104), FELD)

			_b(k, Vector3(d * 1421, y, -105),
				Vector3(49, 230, 82), BRAUN)

			if i % 2 == 0:
				_schraube(k, Vector3(d * 1421, y, -141),
					Vector3.FORWARD, 12)

		for j: int in 2:
			var px := d * (1370.0 + j * 49.0)
			_schlauch(k, PackedVector3Array([
				Vector3(px, 171, -74),
				Vector3(px, 538, -95),
				Vector3(px - d * 8, 1200, -102),
				Vector3(px, 1912, -99),
				Vector3(px, 2451, -70),
			]), 13, SCHLAUCH)

		for y: float in [533, 1188, 1904]:
			_b(k, Vector3(d * 1393, y, -94),
				Vector3(112, 35, 83), BAND)

		_flicken(k, Vector3(d * 1469, 882, -143),
			48, 165, ROST)

	# Der Schaltkasten sitzt vollständig oberhalb der Öffnung.
	_kasten(k, Vector3(0, 2500, 0),
		Vector3(3000, 200, 268), BRAUN)

	_b(k, Vector3(0, 2497, -128),
		Vector3(887, 158, 33), LACK, 7)
	_b(k, Vector3(0, 2495, -142),
		Vector3(491, 86, 13), BILD)

	for i: int in 9:
		_b(k, Vector3(-201 + i * 50, 2495, -147),
			Vector3(25, 48, 6), GRUEN if i < 7 else SCHWARZ)

	for x: float in [-924, 924]:
		_warnband(k, Vector3(x, 2503, -135), 712, 87, 11)

	_schild(k, Vector3(-1269, 2500, -134), "TKM", 54)


# ---------------------------------------------------------------------------
# Probenkapsel
# ---------------------------------------------------------------------------

static func _stase_kapsel(k: MeshKit) -> void:
	# Kugelschale mit vier Millimetern Wandstärke und offenen Polkappen.
	var profil := PackedVector2Array()
	var r := 318.0

	for i: int in 13:
		var a := deg_to_rad(-55.0 + 110.0 * float(i) / 12.0)
		profil.push_back(Vector2(r * cos(a), r * sin(a)))

	for i: int in range(12, -1, -1):
		var a := deg_to_rad(-55.0 + 110.0 * float(i) / 12.0)
		profil.push_back(Vector2((r - 4.0) * cos(a), (r - 4.0) * sin(a)))

	profil.push_back(profil[0])
	k.mat(GLAS, 0.19, 0.17)
	k.lathe(profil, 24, 48.0)

	for d: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO,
			Vector3(0, 0, 0 if d > 0 else 180))

		k.mat(GRUND, 0.1, 0.72)
		k.lathe(PackedVector2Array([
			Vector2(203, 239),
			Vector2(207, 265),
			Vector2(174, 305),
			Vector2(108, 329),
			Vector2(0, 329),
			Vector2(0, 315),
			Vector2(104, 315),
			Vector2(166, 293),
			Vector2(190, 260),
			Vector2(185, 239),
			Vector2(203, 239),
		]), 20)

		_rohr(k, Vector3(0, 242, 0), Vector3(0, 274, 0),
			219, 28, MESSING, 20)

		_rad(k, Vector3(0, 334, 0),
			Vector3.UP, 109, 32, EISEN, 16, 4)
		k.pop()

	# Zwei breite Halteringe und vier Schutzbügel.
	_ring(k, Vector3.ZERO, Vector3.UP,
		329, 21, EISEN, 24, 6)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		k.mat(STAHL, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(0, -268, 179),
			Vector3(0, -222, 243),
			Vector3(0, -116, 306),
			Vector3(0, 0, 330),
			Vector3(0, 116, 306),
			Vector3(0, 222, 243),
			Vector3(0, 268, 179),
		]), 14, 8, true)

		_b(k, Vector3(0, 0, 323),
			Vector3(63, 76, 44), BRAUN, 5)
		k.pop()

	_b(k, Vector3(0, 0, -317),
		Vector3(236, 126, 52), LACK, 8)
	_b(k, Vector3(0, 0, -342),
		Vector3(196, 84, 12), BILD)

	for i: int in 5:
		_b(k, Vector3(-66 + i * 33, 0, -347),
			Vector3(17, 47, 6), GRUEN if i < 4 else SCHWARZ)


# ---------------------------------------------------------------------------
# Feldregler
# ---------------------------------------------------------------------------

static func _feldregler(k: MeshKit) -> void:
	_b(k, Vector3(0, 39, 0),
		Vector3(900, 78, 600), EISEN, 9)
	_b(k, Vector3(0, 103, 23),
		Vector3(739, 86, 467), BRAUN, 6)

	_kasten(k, Vector3(0, 473, 54),
		Vector3(674, 737, 411), GRUND)

	for x: float in [-321, 321]:
		_b(k, Vector3(x, 475, -143),
			Vector3(39, 688, 43), ROST, 4)

	# Sicherungstür mit eigenem Rahmen und Riegel.
	_rahmen(k, Vector3(-47, 441, -155),
		Vector2(453, 528), Vector2(389, 464),
		35, EISEN, Vector3.ZERO, 15, 2)

	_b(k, Vector3(-47, 441, -165),
		Vector3(396, 476, 14), BRAUN)

	for y: float in [276, 599]:
		_rad(k, Vector3(-259, y, -174),
			Vector3.UP, 17, 99, STAHL, 8)

	_b(k, Vector3(139, 434, -183),
		Vector3(39, 141, 41), DUNKEL, 4)
	_rad(k, Vector3(139, 461, -210),
		Vector3.FORWARD, 24, 31, MESSING, 8)

	for i: int in 5:
		_b(k, Vector3(-65, 265 + 28 * i, -175),
			Vector3(249, 12, 24), SCHWARZ)

	_zettel(k, Vector3(-105, 554, -174),
		"63", Vector3(0, 0, -9))

	# Breiter Pultaufsatz.
	_kasten(k, Vector3(0, 977, 0),
		Vector3(872, 339, 542), LACK)

	_b(k, Vector3(0, 1143, 0),
		Vector3(892, 34, 560), BRAUN, 6)

	# Acht einzeln geführte Schiebepegel.
	for i: int in 8:
		var x := -343.0 + i * 98.0

		_b(k, Vector3(x, 974, -269),
			Vector3(78, 246, 24), EISEN, 4)
		_b(k, Vector3(x, 974, -282),
			Vector3(14, 217, 12), SCHWARZ)

		var y := 895.0 + float((i * 43 + 17) % 158)
		_b(k, Vector3(x, y, -286),
			Vector3(64, 34, 28), PORZELLAN, 4)
		_b(k, Vector3(x, y, -298),
			Vector3(44, 7, 4), ROT)

		for j: int in 5:
			_b(k, Vector3(x + 24, 891 + j * 41, -283),
				Vector3(12, 4, 8), CREME)

	# Oberer Instrumentenbalken.
	_b(k, Vector3(0, 1212, 26),
		Vector3(828, 176, 275), GRUND, 9)

	for x: float in [-289, 289]:
		_instrument(k, Vector3(x, 1212, -116),
			72, -28 if x < 0 else 31)

	_b(k, Vector3(0, 1213, -113),
		Vector3(353, 128, 20), DUNKEL, 5)
	_b(k, Vector3(0, 1213, -125),
		Vector3(326, 102, 14), BILD)

	for i: int in 13:
		var y := 1213.0 + sin(i * 0.73) * 28.0
		_b(k, Vector3(-144 + i * 24, y, -133),
			Vector3(19, 7, 8), GRUEN)

	# Eingedrückte seitliche Abdeckung und verschweißter Flicken.
	_b(k, Vector3(339, 449, 23),
		Vector3(16, 391, 271), ROST, 0.0, Vector3(0, 0, -1.5))
	_flicken(k, Vector3(347, 467, 11),
		155, 191, STAHL, Vector3(0, -90, 0))

	_schild(k, Vector3(0, 786, -152), "OSTRAVA", 47)


# ---------------------------------------------------------------------------
# Feldkabel-Verteilerdose
# ---------------------------------------------------------------------------

static func _feldkabel_dose(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 250, 57),
		Vector3(500, 500, 186), BRAUN)

	_b(k, Vector3(0, 250, -35),
		Vector3(463, 465, 19), GRUND, 5)

	for x: float in [-218, 218]:
		for y: float in [32, 468]:
			_schraube(k, Vector3(x, y, -43),
				Vector3.FORWARD, 14)

	for i: int in 6:
		var x := -151.0 + 151.0 * (i % 3)
		var y := 147.0 if i < 3 else 344.0

		_rad(k, Vector3(x, y, -52),
			Vector3.FORWARD, 67, 32, EISEN, 10)
		_rohr(k, Vector3(x, y, -61),
			Vector3(x, y, -119), 51, 19, PORZELLAN, 12)

		for j: int in 2:
			var z := -75.0 - j * 26.0
			_rohr(k, Vector3(x, y, z),
				Vector3(x, y, z - 13), 61, 19, PORZELLAN, 12)

		_rohr(k, Vector3(x, y, -108),
			Vector3(x, y, -150), 44, 12,
			PATINA if i == 4 else MESSING, 12)

		_rad(k, Vector3(x, y, -79),
			Vector3.FORWARD, 33, 28, SCHWARZ, 10)

		for j: int in 3:
			var a := TAU * float(j) / 3.0
			_rad(k, Vector3(x + 16 * cos(a), y + 16 * sin(a), -110),
				Vector3.FORWARD, 6, 48, KUPFER, 6)

	_schild(k, Vector3(0, 245, -45), "TKM-6", 25)
	_flicken(k, Vector3(156, 452, -45), 88, 46, ROST)


# ---------------------------------------------------------------------------
# Bergbaukiste
# Zwei getrennte Gehäusehälften mit übergreifenden Verschlüssen.
# ---------------------------------------------------------------------------

static func _sprengkiste(k: MeshKit) -> void:
	# Unterwanne.
	_b(k, Vector3(0, 12, 0),
		Vector3(774, 24, 476), BRAUN)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 378, 146, 0),
			Vector3(18, 271, 464), GRUND)

		for i: int in 3:
			_b(k, Vector3(0, 61 + i * 83, d * 229),
				Vector3(765, 87, 15),
				HOLZ if i != 1 else HOLZHELL)

		_b(k, Vector3(0, 279, d * 231),
			Vector3(788, 41, 28), GRUND)

		_b(k, Vector3(d * 379, 273, 0),
			Vector3(33, 50, 475), GRUND)

	# Deckel mit eigener Kante und Scharnierleiste.
	_b(k, Vector3(0, 378, 0),
		Vector3(786, 19, 481), BRAUN)
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 382, 337, 0),
			Vector3(24, 91, 474), ROT)
		_b(k, Vector3(0, 337, d * 230),
			Vector3(777, 90, 23), ROT)

		_b(k, Vector3(d * 252, 390, 0),
			Vector3(69, 20, 491), EISEN, 3)

		for z: float in [-216, 216]:
			_b(k, Vector3(d * 383, 158, z),
				Vector3(34, 308, 66), EISEN, 4)
			_b(k, Vector3(d * 383, 345, z),
				Vector3(34, 95, 66), STAHL, 4)

		_rad(k, Vector3(d * 237, 295, 232),
			Vector3.RIGHT, 18, 124, STAHL, 8)

		_b(k, Vector3(d * 248, 280, -236),
			Vector3(75, 134, 25), EISEN, 4)
		_b(k, Vector3(d * 248, 265, -242),
			Vector3(43, 82, 16), MESSING, 3)

		_b(k, Vector3(d * 248, 198, -237),
			Vector3(34, 66, 23), EISEN)

		_schraube(k, Vector3(d * 248, 329, -246),
			Vector3.FORWARD, 9)

	_warnband(k, Vector3(0, 78, -238), 695, 49, 13)
	_schild(k, Vector3(0, 188, -238), "KALVARI", 46)
	_druck(k, Vector3(0, 387, 19),
		"34", 91, CREME, Vector3(90, -7, 0))

	_flicken(k, Vector3(380, 143, -62),
		130, 112, ROST, Vector3(0, -90, 0))


# ---------------------------------------------------------------------------
# Ladungsrohr
# Äußerer, verschlossener Spielgegenstand mit auswechselbaren Farbringen.
# ---------------------------------------------------------------------------

static func _ladungsrohr(k: MeshKit) -> void:
	_rohr(k, Vector3(0, 0, -267),
		Vector3(0, 0, 251), 63, 9, STAHL, 16)

	_rad(k, Vector3(0, 0, -271),
		Vector3.BACK, 65, 38, GRUND, 16, 4)
	_rad(k, Vector3(0, 0, -292),
		Vector3.BACK, 54, 16, EISEN, 12)

	_rad(k, Vector3(0, 0, 252),
		Vector3.BACK, 66, 47, BRAUN, 12)
	_rad(k, Vector3(0, 0, 280),
		Vector3.BACK, 48, 40, ROT, 12, 4)

	for z: float in [-193, 153]:
		_rohr(k, Vector3(0, 0, z - 17),
			Vector3(0, 0, z + 17), 70, 13, GELB, 16)

		_rohr(k, Vector3(0, 0, z + 10),
			Vector3(0, 0, z + 26), 69, 12, SCHWARZ, 16)

	_b(k, Vector3(0, 57, -22),
		Vector3(71, 14, 155), PAPIER, 2)
	_druck(k, Vector3(0, 64, -22),
		"7", 35, SCHWARZ, Vector3(90, 0, 0))


# ---------------------------------------------------------------------------
# Magnetische Bergbauladung
# Unterseite im Ursprung, ebene magnetische Rückseite bei +Z.
# ---------------------------------------------------------------------------

static func _haftladung(k: MeshKit) -> void:
	_b(k, Vector3(0, 70, 130),
		Vector3(300, 140, 40), EISEN, 6)

	_b(k, Vector3(0, 70, 87),
		Vector3(277, 121, 65), GRUND, 8)

	_b(k, Vector3(0, 70, -18),
		Vector3(252, 100, 177), BRAUN, 13)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 126, 70, -17),
			Vector3(31, 119, 191), ROT, 5)

		_b(k, Vector3(d * 89, 70, -100),
			Vector3(38, 126, 29), DUNKEL, 4)

		_schraube(k, Vector3(d * 89, 70, -113),
			Vector3.FORWARD, 12)

	_rad(k, Vector3(0, 70, -111),
		Vector3.FORWARD, 46, 39, EISEN, 12)
	_rad(k, Vector3(0, 70, -134),
		Vector3.FORWARD, 34, 32, ROT, 10, 4)

	_b(k, Vector3(0, 120, -21),
		Vector3(147, 17, 111), OCKER, 3)
	_druck(k, Vector3(0, 128, -22),
		"12", 39, SCHWARZ, Vector3(90, 0, 0))

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 89, 14, -11),
			Vector3(49, 28, 196), GUMMI, 4)


# ---------------------------------------------------------------------------
# Kabeltrommel
# Die Kabelwindungen sind einzeln geschlossene Schlaufen.
# ---------------------------------------------------------------------------

static func _zuendkabelrolle(k: MeshKit) -> void:
	# Flache Standfüße.
	for x: float in [-158, 158]:
		_b(k, Vector3(x, 17, 0),
			Vector3(117, 34, 298), EISEN, 5)
		_holm(k, Vector3(x, 19, 102),
			Vector3(0, 246, 102), 37, 31, BRAUN, 3)
		_holm(k, Vector3(x, 19, -88),
			Vector3(0, 246, -88), 37, 31, BRAUN, 3)

	_rad(k, Vector3(0, 250, 0), Vector3.BACK,
		57, 237, EISEN, 14)

	_rohr(k, Vector3(0, 250, -85),
		Vector3(0, 250, 86), 112, 23, BRAUN, 16)

	for d: float in [-1.0, 1.0]:
		var z := d * 81.0

		_rohr(k, Vector3(0, 250, z - 9),
			Vector3(0, 250, z + 9), 250, 35, GRUND, 24)

		for i: int in 6:
			k.push(Vector3(0, 250, z), Vector3(0, 0, i * 60))
			_b(k, Vector3(0, 132, 0),
				Vector3(43, 202, 19), LACK)
			k.pop()

		_rad(k, Vector3(0, 250, z),
			Vector3.BACK, 73, 32, EISEN, 12)

	# Rote Kabelwicklung aus drei Lagen.
	for j: int in 3:
		var r := 121.0 + j * 35.0
		for i: int in 5:
			_ring(k, Vector3(0, 250, -58 + i * 29),
				Vector3.BACK, r, 19, KABELROT, 18, 5)

	# Handkurbel mit frei erkennbarer Griffform.
	_rad(k, Vector3(0, 250, -111),
		Vector3.FORWARD, 37, 40, STAHL, 10)
	_b(k, Vector3(57, 279, -120),
		Vector3(142, 31, 22), OCKER, 4, Vector3(0, 0, 26))
	_rad(k, Vector3(116, 307, -131),
		Vector3.FORWARD, 20, 38, GUMMI, 10)

	# Kabelende und zwei isolierte Klemmen.
	_schlauch(k, PackedVector3Array([
		Vector3(-152, 136, -44),
		Vector3(-201, 102, -65),
		Vector3(-177, 57, -98),
		Vector3(-113, 62, -109),
	]), 10, KABELROT)

	for i: int in 2:
		var x := -123.0 + i * 61.0
		_b(k, Vector3(x, 58, -105),
			Vector3(55, 37, 49), SCHWARZ, 4)
		_b(k, Vector3(x, 82, -106),
			Vector3(38, 29, 42), MESSING, 3)
		_b(k, Vector3(x, 38, -92),
			Vector3(37, 33, 56), EISEN)

	_b(k, Vector3(-90, 29, -85),
		Vector3(213, 28, 61), GRUND)
	_schild(k, Vector3(0, 249, 121),
		"HBS", 28, Vector3(0, 180, 0))


# ---------------------------------------------------------------------------
# Zündkasten
# Der Stempel, die Kurbel und die Schutzabdeckung bleiben äußere Beschläge.
# ---------------------------------------------------------------------------

static func _zuender(k: MeshKit) -> void:
	_b(k, Vector3(0, 20, 0),
		Vector3(450, 40, 450), EISEN, 6)

	_kasten(k, Vector3(0, 158, 14),
		Vector3(383, 254, 354), BRAUN)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 183, 162, -151),
			Vector3(35, 267, 42), GRUND, 4)
		_b(k, Vector3(d * 183, 162, 172),
			Vector3(35, 267, 42), GRUND, 4)

	_b(k, Vector3(0, 291, 12),
		Vector3(407, 35, 385), ROST, 6)
	_b(k, Vector3(0, 164, -170),
		Vector3(330, 212, 25), OCKER, 5)

	_instrument(k, Vector3(-59, 173, -190), 73, -21)

	# Verschlossene rote Sicherungsabdeckung.
	_b(k, Vector3(100, 178, -186),
		Vector3(94, 132, 29), DUNKEL, 4)
	_b(k, Vector3(100, 184, -205),
		Vector3(83, 118, 28), ROT, 7)
	_rad(k, Vector3(100, 235, -206),
		Vector3.RIGHT, 13, 104, STAHL, 8)

	# Handstempel über der Deckplatte.
	_rad(k, Vector3(-46, 316, 27),
		Vector3.UP, 82, 36, EISEN, 14)
	_rohr(k, Vector3(-46, 317, 27),
		Vector3(-46, 374, 27), 48, 19, MESSING)
	_stab(k, Vector3(-46, 328, 27),
		Vector3(-46, 430, 27), 34, STAHL, 12)
	_rad(k, Vector3(-46, 426, 27),
		Vector3.RIGHT, 24, 281, GUMMI, 12, 4)

	# Seitliche Kurbel.
	_rad(k, Vector3(193, 165, 16),
		Vector3.RIGHT, 45, 42, EISEN, 10)
	_b(k, Vector3(205, 192, 69),
		Vector3(24, 30, 142), STAHL, 3,
		Vector3(-28, 0, 0))
	_rad(k, Vector3(207, 224, 125),
		Vector3.RIGHT, 20, 36, GUMMI, 8)

	_schild(k, Vector3(0, 67, -185), "TKM", 29)
	_flicken(k, Vector3(-191, 157, 41),
		105, 89, GRUND, Vector3(0, 90, 0))


# ---------------------------------------------------------------------------
# Magazinschrank
# Zwei Spalten mit je fünf offenen Fächern.
# Vier eingesetzte Spielmodelle liegen quer auf den Fachböden.
# ---------------------------------------------------------------------------

static func _ladungsregal(k: MeshKit) -> void:
	# Rückwand und einzelne Seitenbleche.
	_b(k, Vector3(0, 900, 243),
		Vector3(1200, 1800, 14), GRUND)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 593, 900, 0),
			Vector3(14, 1800, 500), BRAUN)

		_b(k, Vector3(d * 564, 900, -204),
			Vector3(56, 1788, 79), ROST, 5)

		_b(k, Vector3(d * 554, 900, 210),
			Vector3(79, 1788, 61), EISEN)

	_b(k, Vector3(0, 897, 15),
		Vector3(18, 1742, 441), EISEN)

	for i: int in 6:
		var y := 33.0 + i * 346.0
		_b(k, Vector3(0, y, 9),
			Vector3(1184, 14, 460), STAHL)
		_b(k, Vector3(0, y + 8, -198),
			Vector3(1148, 55, 43), BRAUN, 4)
		_b(k, Vector3(0, y + 3, 216),
			Vector3(1177, 39, 46), GRUND)

	_b(k, Vector3(0, 18, 0),
		Vector3(1198, 36, 495), DUNKEL, 4)
	_b(k, Vector3(0, 1781, 0),
		Vector3(1198, 38, 495), LACK, 4)

	# Vier Fächer mit schräg liegenden Ladungsrohren.
	# Die Diagonale nutzt die Tiefe der offenen Fächer.
	for i: int in 4:
		var spalte := -1.0 if i == 0 or i == 3 else 1.0
		var fach: int = [0, 1, 2, 4][i]
		var x := spalte * 280.0
		var y := 33.0 + fach * 346.0

		k.push(Vector3(x, y + 136, 16),
			Vector3(0, 54.0 * spalte, 17.0 * spalte))

		# Geschlossener Transportköcher mit Warnmanschetten.
		_rad(k, Vector3.ZERO, Vector3.BACK,
			62, 514, STAHL, 12)
		for d: float in [-1.0, 1.0]:
			_rad(k, Vector3(0, 0, d * 257),
				Vector3.BACK, 66, 45, ROT, 12)
			_rohr(k, Vector3(0, 0, d * 183 - 14),
				Vector3(0, 0, d * 183 + 14),
				69, 14, GELB, 12)
		k.pop()

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(x + d * 108, y + 57, 14),
				Vector3(62, 105, 253), EISEN, 4)

	# Gittertür aus Einzelstäben.
	for x: float in [-508, 508]:
		_b(k, Vector3(x, 901, -231),
			Vector3(49, 1705, 35), LACK, 4)

	for y: float in [73, 899, 1726]:
		_b(k, Vector3(0, y, -231),
			Vector3(1044, 51, 37), GRUND, 5)

	for i: int in 13:
		var x := -459.0 + i * 76.5
		_stab(k, Vector3(x, 63, -228),
			Vector3(x, 1741, -228), 8, EISEN, 6)

	for i: int in 12:
		var y := 141.0 + i * 137.0
		_stab(k, Vector3(-524, y, -236),
			Vector3(524, y, -236), 7, STAHL, 6)

	for y: float in [231, 901, 1568]:
		_rad(k, Vector3(-533, y, -222),
			Vector3.UP, 23, 131, STAHL, 8)

	# Vorhängeschloss und Schließhaspe am rechten Pfosten.
	_b(k, Vector3(481, 888, -226),
		Vector3(152, 72, 39), EISEN, 5)
	_ring(k, Vector3(455, 891, -229),
		Vector3.BACK, 39, 10, STAHL, 12, 5)
	_b(k, Vector3(455, 839, -228),
		Vector3(98, 76, 44), MESSING, 7)
	_rad(k, Vector3(455, 841, -247),
		Vector3.FORWARD, 13, 6, SCHWARZ, 8)

	_warnband(k, Vector3(0, 1724, -239),
		798, 43, 14)

	_b(k, Vector3(-259, 899, -234),
		Vector3(341, 91, 22), DUNKEL)
	_schild(k, Vector3(-259, 899, -240), "HBS-10", 40)

	_flicken(k, Vector3(593, 1301, 47),
		206, 166, ROST, Vector3(0, -90, 0))


# ---------------------------------------------------------------------------
# Hand-Ladegerät
# Ursprung in der Griffmitte, Mündungsrand bei z = -600.
# ---------------------------------------------------------------------------

static func _ladegeraet(k: MeshKit) -> void:
	_b(k, Vector3(0, 25, 22),
		Vector3(171, 147, 286), BRAUN, 12)
	_b(k, Vector3(0, 81, -20),
		Vector3(194, 63, 237), LACK, 6)

	# Durchgehender Rohrkörper mit offenem vorderem Ende.
	_rohr(k, Vector3(0, 46, -600),
		Vector3(0, 46, -92), 76, 12, STAHL, 16)
	_rohr(k, Vector3(0, 46, -600),
		Vector3(0, 46, -554), 84, 16, EISEN, 16)

	for z: float in [-477, -249, -137]:
		_rohr(k, Vector3(0, 46, z - 18),
			Vector3(0, 46, z + 18), 87, 18, GRUND, 12)

	# Rückwärtiger Schubgriff.
	_stab(k, Vector3(0, 46, 138),
		Vector3(0, 46, 552), 26, ALU, 12)
	_rad(k, Vector3(0, 46, 538),
		Vector3.BACK, 59, 55, EISEN, 12)
	_b(k, Vector3(0, 46, 574),
		Vector3(254, 52, 52), GUMMI, 9)

	# Sichtbare Feder als geschlossener Drahtkörper.
	var feder := PackedVector3Array()
	for i: int in 65:
		var a := TAU * 8.0 * float(i) / 64.0
		feder.push_back(Vector3(
			39 * cos(a),
			46 + 39 * sin(a),
			153 + i * 5.85
		))

	k.mat(EISEN, 0.8, 0.4)
	k.tube(feder, 7, 6, true)

	# Griff und Bügel.
	_b(k, Vector3(0, -45, 0),
		Vector3(83, 187, 76), GUMMI, 11,
		Vector3(-9, 0, 0))
	_b(k, Vector3(0, -127, 13),
		Vector3(103, 49, 99), GRUND, 6)

	k.mat(STAHL, 0.8, 0.4)
	k.tube(PackedVector3Array([
		Vector3(0, -12, -106),
		Vector3(0, -90, -121),
		Vector3(0, -133, -89),
		Vector3(0, -132, 0),
	]), 12, 8, true)

	# Seitliche Magazintasche aus einzelnen Blechen.
	_kasten(k, Vector3(102, -56, -34),
		Vector3(96, 238, 244), GRUND, true)
	_b(k, Vector3(104, -59, -156),
		Vector3(89, 219, 12), BRAUN)

	for y: float in [-111, 2]:
		_b(k, Vector3(99, y, -160),
			Vector3(101, 31, 14), EISEN)

	_b(k, Vector3(-112, 15, -28),
		Vector3(76, 85, 174), ROST, 7)
	_b(k, Vector3(-109, 57, -33),
		Vector3(55, 20, 138), EISEN)

	_b(k, Vector3(0, 140, -18),
		Vector3(106, 70, 94), OCKER, 7)
	_schild(k, Vector3(0, 139, -65), "TKM", 24)


# ---------------------------------------------------------------------------
# Bohrlochverschluss
# Unterer Gummimantel, hohle Stahlhülse und verschraubte Deckplatte.
# ---------------------------------------------------------------------------

static func _bohrlochkappe(k: MeshKit) -> void:
	k.mat(GUMMI, 0.02, 0.82)
	k.lathe(PackedVector2Array([
		Vector2(139, 0),
		Vector2(156, 13),
		Vector2(164, 37),
		Vector2(152, 51),
		Vector2(168, 68),
		Vector2(158, 87),
		Vector2(173, 101),
		Vector2(172, 124),
		Vector2(129, 124),
		Vector2(127, 91),
		Vector2(119, 42),
		Vector2(119, 0),
		Vector2(139, 0),
	]), 24, 25.0)

	_rohr(k, Vector3(0, 8, 0), Vector3(0, 141, 0),
		130, 17, EISEN, 20)

	_rad(k, Vector3(0, 136, 0),
		Vector3.UP, 200, 34, STAHL, 24, 5)
	_rad(k, Vector3(0, 157, 0),
		Vector3.UP, 164, 24, BRAUN, 20, 4)

	_rohr(k, Vector3(0, 161, 0), Vector3(0, 183, 0),
		90, 35, EISEN, 16)
	_rad(k, Vector3(0, 179, 0),
		Vector3.UP, 63, 25, GRUND, 12, 3)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_rad(k, Vector3(137 * cos(a), 172, 137 * sin(a)),
			Vector3.UP, 17, 22, STAHL, 6, 2)

	# Flach einklappbarer Griff und angeschweißte Lagerböcke.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 73, 179, 0),
			Vector3(34, 38, 49), EISEN, 4)
		_rad(k, Vector3(d * 74, 185, 0),
			Vector3.BACK, 15, 63, MESSING, 8)

	_stab(k, Vector3(-79, 187, 0),
		Vector3(79, 187, 0), 13, STAHL, 8)

	_naht(k, Vector3(-117, 165, -69),
		Vector3(-62, 165, -108), 7, 5)
	_druck(k, Vector3(0, 171, 116),
		"8", 34, CREME, Vector3(90, 0, 0))

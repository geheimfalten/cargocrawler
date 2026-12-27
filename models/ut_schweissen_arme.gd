extends RefCounted

## Schweißtechnik und Gelenkbaukasten der Werft.
## Werkstattmaße in Millimetern, Schnittstelle in Metern.
## Alle Einzelteile behalten ihre Gelenk- und Montageursprünge.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b98132")
const GELB := Color("e0b324")
const ROT := Color("a33c2c")
const STAHL := Color("9aa3a6")
const ALU := Color("c0c9ca")
const EISEN := Color("505b60")
const DUNKEL := Color("354147")
const SCHWARZ := Color("1a1d1f")
const GUMMI := Color("25292b")
const SCHLAUCH := Color("30383b")
const MESSING := Color("bd9554")
const KUPFER := Color("b7774f")
const NAHT := Color("858887")
const BRAND := Color("513c35")
const ANLAUF := Color("625b62")
const PORZELLAN := Color("dbd6bc")
const CREME := Color("e5ddc3")
const PAPIER := Color("ded3ad")
const BAND := Color("b6ab8e")
const GLAS := Color("234649")
const LASERGLAS := Color("68c6bc")
const BILD := Color("102024")
const LICHT := Color("81dfb5")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_schweissarm_schiene",
		"ut_schweisskopf_a",
		"ut_schweisskopf_b",
		"ut_schweissgeraet",
		"ut_schweisszange",
		"ut_schweissnaht_platte",
		"ut_flickplatte",
		"ut_arm_sockel",
		"ut_arm_glied_lang",
		"ut_arm_glied_kurz",
		"ut_arm_teleskop",
		"ut_kopf_zange",
		"ut_kopf_kralle",
		"ut_kopf_saugnapf",
		"ut_kopf_werkzeug",
		"ut_greifarm_klein",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_schweissarm_schiene":
			_schweissarm_schiene(k)
		"ut_schweisskopf_a":
			_schweisskopf_a(k)
		"ut_schweisskopf_b":
			_schweisskopf_b(k)
		"ut_schweissgeraet":
			_schweissgeraet(k)
		"ut_schweisszange":
			_schweisszange(k)
		"ut_schweissnaht_platte":
			_schweissnaht_platte(k)
		"ut_flickplatte":
			_flickplatte(k)
		"ut_arm_sockel":
			_arm_sockel(k)
		"ut_arm_glied_lang":
			_arm_glied_lang(k)
		"ut_arm_glied_kurz":
			_arm_glied_kurz(k)
		"ut_arm_teleskop":
			_arm_teleskop(k)
		"ut_kopf_zange":
			_kopf_zange(k)
		"ut_kopf_kralle":
			_kopf_kralle(k)
		"ut_kopf_saugnapf":
			_kopf_saugnapf(k)
		"ut_kopf_werkzeug":
			_kopf_werkzeug(k)
		"ut_greifarm_klein":
			_greifarm_klein(k)
		_:
			push_error("Unbekanntes Werftteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstattgrundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, GELB, ROT]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, MESSING, KUPFER, NAHT]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ]:
		k.mat(c, 0.04, 0.79)
	elif c in [GLAS, LASERGLAS]:
		k.mat(c, 0.22, 0.17)
	elif c == LICHT:
		k.mat(c, 0.08, 0.33, 0.4)
	elif c == PORZELLAN:
		k.mat(c, 0.04, 0.31)
	else:
		k.mat(c, 0.13, 0.66)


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
	k: MeshKit, p: Vector3, aussen: Vector2,
	innen: Vector2, t: float, c: Color,
	rot := Vector3.ZERO, r := 12.0, seg := 2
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
	k: MeshKit, p: Vector3, n: Vector3, r := 12.0
) -> void:
	_rad(k, p + n * r * 0.12, n, r, r * 0.96, STAHL, 6)


static func _druck(
	k: MeshKit, p: Vector3, text: String,
	h: float, c: Color, rot := Vector3.ZERO
) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var v: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, rot)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stoff(k, c)

	for i: int in range(0, v.size(), 4):
		var a := v[i]
		var b := v[i + 2]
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
	_b(k, Vector3.ZERO, Vector3(116, 144, 9), PAPIER)
	_b(k, Vector3(-16, 68, -4),
		Vector3(79, 19, 9), BAND, 0.0, Vector3(0, 0, -6))
	_b(k, Vector3(29, -66, -4),
		Vector3(51, 18, 9), BAND, 0.0, Vector3(0, 0, 8))
	_druck(k, Vector3(0, 29, -5), nummer, 28, SCHWARZ,
		Vector3(0, 0, -4))

	for i: int in 3:
		_b(k, Vector3(-5, -8 - i * 14, -5),
			Vector3(79 - i * 8, 4, 7), EISEN)
	k.pop()


static func _warnband(
	k: MeshKit, p: Vector3, w: float, h: float,
	zahl: int, rot := Vector3.ZERO
) -> void:
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w, h, 12), GELB)
	var teil := w / float(zahl)
	var schraeg := minf(h * 0.51, teil * 0.30)

	for i: int in zahl:
		_profil(k, Vector3(-w * 0.5 + teil * i, 0, -6),
			PackedVector2Array([
				Vector2(0, -h * 0.46),
				Vector2(teil * 0.46, -h * 0.46),
				Vector2(teil * 0.46 + schraeg, h * 0.46),
				Vector2(schraeg, h * 0.46),
			]), 8, SCHWARZ)
	k.pop()


static func _naht(
	k: MeshKit, a: Vector3, b: Vector3,
	r := 9.0, zahl := 9, c := NAHT
) -> void:
	var p := PackedVector3Array()
	var radien := PackedFloat32Array()
	var basis := MeshKit.basis_y(b - a)

	for i: int in zahl + 1:
		var t := float(i) / float(zahl)
		var q := a.lerp(b, t)
		q += basis.x * sin(i * 2.71) * r * 0.16
		p.push_back(q)
		radien.push_back(r * (1.0 + 0.145 * sin(i * 3.48)))

	_stoff(k, c)
	k.tube(p, r, 6, true, radien)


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


## Geflanschter Werkzeuganschluss mit freier zentraler Durchführung.
static func _flansch(
	k: MeshKit, y: float, richtung: float,
	r := 130.0, c := STAHL
) -> void:
	var a := Vector3(0, y, 0)
	var b := Vector3(0, y + richtung * 35.0, 0)

	_rohr(k, a, b, r, r * 0.69, c, 20)
	_rohr(k, Vector3(0, y + richtung * 28.0, 0),
		Vector3(0, y + richtung * 65.0, 0),
		r * 0.75, r * 0.46, EISEN, 16)

	for i: int in 6:
		var t := TAU * float(i) / 6.0
		_schraube(k,
			Vector3(cos(t) * r * 0.83, y + richtung * 34.0,
				sin(t) * r * 0.83),
			Vector3.UP * richtung, r * 0.079)


static func _hydraulik(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color
) -> void:
	var d := b - a
	var n := d.normalized()

	_rohr(k, a, a + d * 0.61, r, r * 0.25, c)
	_stab(k, a + d * 0.54, b, r * 0.61, ALU, 12)

	_rad(k, a + d * 0.025, n, r * 1.11, r * 0.57, EISEN, 12)
	_rohr(k, a + d * 0.56, a + d * 0.63,
		r * 1.12, r * 0.57, EISEN)
	_rad(k, b - n * r * 0.23, n, r * 0.77, r * 0.66, STAHL, 10)


# ---------------------------------------------------------------------------
# Deckenschweißarm
# Ursprung auf der oberen Montageebene des Laufwagens.
# Der Aufstellpunkt bei y = 2.2 ergibt eine untere Spitze bei y = 0.
# ---------------------------------------------------------------------------

static func _schweissarm_schiene(k: MeshKit) -> void:
	# Laufwagen mit freiem Schienenkanal.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(0, -49, d * 394),
			Vector3(1200, 98, 212), BRAUN, 8)
		_b(k, Vector3(0, -133, d * 339),
			Vector3(1080, 106, 90), LACK, 7)

		for x: float in [-445, 445]:
			_rad(k, Vector3(x, -94, d * 421),
				Vector3.BACK, 84, 138, EISEN, 16, 5)
			_rad(k, Vector3(x, -94, d * 488),
				Vector3.BACK, 45, 24, STAHL, 10)
			_b(k, Vector3(x, -159, d * 335),
				Vector3(175, 115, 93), GRUND, 7)

	for x: float in [-441, 0, 441]:
		_b(k, Vector3(x, -179, 0),
			Vector3(120, 83, 774), EISEN, 6)

	_b(k, Vector3(0, -223, 0),
		Vector3(761, 77, 612), LACK, 10)
	_rad(k, Vector3(0, -280, 0), Vector3.UP,
		258, 76, DUNKEL, 20, 6)
	_rad(k, Vector3(0, -328, 0), Vector3.UP,
		231, 53, STAHL, 20)

	_warnband(k, Vector3(0, -52, -496), 688, 51, 12)
	_schild(k, Vector3(-355, -136, -386), "HBS-4", 34)

	# Schultergabel und erster Drehbolzen.
	for z: float in [-150, 150]:
		_b(k, Vector3(0, -411, z),
			Vector3(297, 191, 55), BRAUN, 10)
		_rad(k, Vector3(0, -486, z),
			Vector3.BACK, 129, 59, BRAUN, 16, 4)

	_rad(k, Vector3(0, -486, 0),
		Vector3.BACK, 82, 396, EISEN, 16, 4)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(0, -486, d * 202),
			Vector3.BACK, 57, 28, STAHL, 10)

	# Oberarm als geschweißter Hohlkasten.
	var schulter := Vector3(0, -486, 0)
	var ellenbogen := Vector3(374, -1178, 0)
	var hand := Vector3(-76, -1795, 0)

	_armkasten(k, schulter, ellenbogen, 210, 218, LACK)
	_armkasten(k, ellenbogen, hand, 161, 168, GRUND)

	_rad(k, ellenbogen, Vector3.BACK, 154, 306, BRAUN, 18, 6)
	_rad(k, ellenbogen, Vector3.BACK, 102, 355, EISEN, 16, 3)

	for d: float in [-1.0, 1.0]:
		_rad(k, ellenbogen + Vector3(0, 0, d * 181),
			Vector3.BACK, 66, 21, STAHL, 12)

	_hydraulik(k, Vector3(-76, -548, 94),
		Vector3(238, -1162, 94), 39, BRAUN)

	_b(k, Vector3(-57, -548, 94),
		Vector3(107, 89, 84), EISEN, 5)
	_b(k, Vector3(265, -1152, 94),
		Vector3(139, 95, 98), EISEN, 6)

	_rad(k, hand, Vector3.BACK, 118, 212, EISEN, 14, 4)
	_rad(k, hand + Vector3(0, 0, -107),
		Vector3.BACK, 78, 28, STAHL, 12)

	# Schweißkopf und hohle Gasdüse.
	_b(k, Vector3(-76, -1876, 0),
		Vector3(163, 165, 154), OCKER, 10)
	_rad(k, Vector3(-76, -1970, 0),
		Vector3.UP, 72, 81, DUNKEL, 12)
	_rohr(k, Vector3(-76, -1994, 0),
		Vector3(-76, -2084, 0), 54, 18, PORZELLAN)
	_rohr(k, Vector3(-76, -2070, 0),
		Vector3(-76, -2192, 0), 35, 10, KUPFER)
	_stab(k, Vector3(-76, -1988, 0),
		Vector3(-76, -2200, 0), 7, STAHL)

	# Drei einzelne Adern mit Bandagen und einer äußeren Schlaufe.
	for i: int in 3:
		var z := -105.0 + i * 42.0
		_schlauch(k, PackedVector3Array([
			Vector3(-251, -218, z),
			Vector3(-349, -395, z),
			Vector3(-215, -714, z),
			Vector3(28, -984, z),
			Vector3(175, -1194, z),
			Vector3(124, -1457, z),
			Vector3(-130, -1667, z),
			Vector3(-169, -1821, z),
			Vector3(-124, -1922, z * 0.55),
		]), 18, KUPFER if i == 1 else SCHLAUCH)

	for q: Vector3 in [
		Vector3(-214, -714, -63),
		Vector3(174, -1194, -63),
		Vector3(-130, -1667, -63),
	]:
		_b(k, q, Vector3(66, 34, 138), BAND, 3)

	_flicken(k, Vector3(357, -1174, -157),
		141, 98, GRUND)


static func _armkasten(
	k: MeshKit, a: Vector3, b: Vector3,
	w: float, t: float, c: Color
) -> void:
	var l := a.distance_to(b)
	var y := (b - a).normalized()
	var z := Vector3.BACK
	var x := y.cross(z).normalized()

	k.push_x(Transform3D(Basis(x, y, z), (a + b) * 0.5))

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * (w * 0.5 - 8), 0, 0),
			Vector3(16, l, t), c)
		_b(k, Vector3(0, 0, d * (t * 0.5 - 6)),
			Vector3(w - 12, l, 12), c)
		_b(k, Vector3(0, d * (l * 0.5 - 20), 0),
			Vector3(w - 8, 40, t - 8), EISEN)

	for i: int in 3:
		var pos := -l * 0.29 + l * 0.29 * i
		_b(k, Vector3(0, pos, -t * 0.5),
			Vector3(w * 0.74, 23, 16), BRAUN)

	k.pop()


# ---------------------------------------------------------------------------
# Drahtvorschub und Laserschweißkopf
# ---------------------------------------------------------------------------

static func _schweisskopf_a(k: MeshKit) -> void:
	_flansch(k, 0, -1)

	_b(k, Vector3(-17, -153, 0),
		Vector3(204, 194, 193), LACK, 12)

	_b(k, Vector3(-18, -157, -97),
		Vector3(183, 162, 12), GRUND)

	# Sichtbarer Drahtvorschub mit zwei Rollen.
	for y: float in [-123, -191]:
		_rad(k, Vector3(47, y, -108), Vector3.BACK,
			34, 40, EISEN, 10)
		_rad(k, Vector3(47, y, -131), Vector3.BACK,
			22, 18, MESSING, 10)

	_stab(k, Vector3(15, -72, -125),
		Vector3(15, -232, -125), 5, KUPFER, 6)

	_b(k, Vector3(105, -154, 0),
		Vector3(90, 110, 125), BRAUN, 6)
	_b(k, Vector3(-130, -151, 0),
		Vector3(40, 142, 135), STAHL, 5)

	_rad(k, Vector3(0, -268, 0), Vector3.UP,
		82, 67, EISEN, 14, 4)
	_rohr(k, Vector3(0, -293, 0), Vector3(0, -363, 0),
		62, 24, PORZELLAN)
	_rohr(k, Vector3(0, -350, 0), Vector3(0, -405, 0),
		53, 20, MESSING)
	_rohr(k, Vector3(0, -394, 0), Vector3(0, -488, 0),
		38, 11, KUPFER)

	_stab(k, Vector3(0, -283, 0),
		Vector3(0, -500, 0), 6, STAHL, 8)

	_schlauch(k, PackedVector3Array([
		Vector3(-72, -49, 62),
		Vector3(-96, -107, 126),
		Vector3(-77, -224, 132),
		Vector3(-33, -300, 43),
	]), 14)

	_b(k, Vector3(-80, -201, 111),
		Vector3(45, 30, 78), BAND)

	_b(k, Vector3(-40, -185, -143),
		Vector3(75, 29, 14), STAHL)
	_schild(k, Vector3(-39, -154, -106), "A", 29)


static func _schweisskopf_b(k: MeshKit) -> void:
	_flansch(k, 0, -1)

	# Länglicher Optikmantel mit freier Strahlführung.
	_rohr(k, Vector3(0, -53, 0), Vector3(0, -333, 0),
		112, 28, GRUND, 16)

	for i: int in 7:
		var y := -78.0 - i * 34.0
		_rohr(k, Vector3(0, y + 7, 0),
			Vector3(0, y - 7, 0), 150, 46,
			STAHL if i != 4 else ROST, 12)

	_rohr(k, Vector3(0, -307, 0), Vector3(0, -369, 0),
		126, 48, EISEN, 16)

	k.mat(MESSING, 0.8, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(59, -473),
		Vector2(66, -436),
		Vector2(105, -365),
		Vector2(105, -349),
		Vector2(77, -349),
		Vector2(77, -369),
		Vector2(45, -435),
		Vector2(43, -473),
		Vector2(59, -473),
	]), 16)

	_rohr(k, Vector3(0, -461, 0), Vector3(0, -550, 0),
		63, 16, DUNKEL, 16)

	# Schutzglas ist eine geschlossene, 4 mm starke Scheibe.
	_rad(k, Vector3(0, -516, 0), Vector3.UP,
		52, 4, LASERGLAS, 16)
	_rohr(k, Vector3(0, -508, 0), Vector3(0, -530, 0),
		54, 13, ALU, 12)

	_b(k, Vector3(0, -214, -117),
		Vector3(88, 161, 44), BRAUN, 5)
	_b(k, Vector3(0, -211, -140),
		Vector3(59, 49, 15), BILD)
	_b(k, Vector3(0, -211, -147),
		Vector3(33, 9, 6), LICHT)


# ---------------------------------------------------------------------------
# Fahrbares Schweißgerät
# ---------------------------------------------------------------------------

static func _gasflasche(
	k: MeshKit, p: Vector3, c: Color
) -> void:
	k.push(p)
	_stoff(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(74, 0),
		Vector2(96, 27),
		Vector2(96, 708),
		Vector2(87, 756),
		Vector2(60, 794),
		Vector2(31, 812),
		Vector2(31, 838),
		Vector2(22, 838),
		Vector2(22, 805),
		Vector2(53, 786),
		Vector2(78, 750),
		Vector2(86, 706),
		Vector2(86, 31),
		Vector2(70, 11),
		Vector2(0, 11),
	]), 16)

	_rohr(k, Vector3(0, 16, 0), Vector3(0, 53, 0),
		104, 17, EISEN)
	_rohr(k, Vector3(0, 674, 0), Vector3(0, 724, 0),
		102, 16, CREME)

	_rad(k, Vector3(0, 849, 0), Vector3.UP,
		34, 43, MESSING, 10)
	_rad(k, Vector3(0, 881, 0), Vector3.UP,
		13, 38, STAHL, 8)
	_ring(k, Vector3(0, 893, 0), Vector3.UP,
		44, 8, ROT, 10, 5)

	_stab(k, Vector3(-46, 893, 0),
		Vector3(46, 893, 0), 7, STAHL, 6)

	_rad(k, Vector3(0, 852, -31), Vector3.FORWARD,
		29, 31, DUNKEL, 10)
	_rad(k, Vector3(0, 852, -48), Vector3.FORWARD,
		24, 9, CREME, 10)
	_b(k, Vector3(4, 857, -52),
		Vector3(4, 26, 6), SCHWARZ, 0.0, Vector3(0, 0, -35))
	k.pop()


static func _kette(k: MeshKit, x: float, y: float, z: float) -> void:
	# Die einzelnen Glieder greifen ineinander.
	for i: int in 9:
		var a := lerpf(-1.28, 1.28, float(i) / 8.0)
		var p := Vector3(x + sin(a) * 111, y, z - cos(a) * 111)
		k.push(p, Vector3(0, -rad_to_deg(a), 0),
			Vector3(1.37, 1, 1))

		_ring(k, Vector3.ZERO,
			Vector3.BACK if i % 2 == 0 else Vector3.UP,
			14, 5, STAHL, 8, 4)
		k.pop()

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(x + d * 106, y, z + 25),
			Vector3(26, 51, 130), EISEN)


static func _kabeltrommel(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_rad(k, Vector3.ZERO, Vector3.RIGHT,
		59, 137, EISEN, 14)
	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 66, 0, 0), Vector3.RIGHT,
			143, 17, LACK, 18, 3)
		_rad(k, Vector3(d * 75, 0, 0), Vector3.RIGHT,
			44, 28, STAHL, 10)

	for i: int in 5:
		_ring(k, Vector3(-45 + i * 22, 0, 0),
			Vector3.RIGHT, 77, 19, GUMMI, 12, 5)
		_ring(k, Vector3(-45 + i * 22, 0, 0),
			Vector3.RIGHT, 108, 16, SCHLAUCH, 12, 5)

	_b(k, Vector3(-79, 47, 0),
		Vector3(22, 131, 22), STAHL, 4)
	_rad(k, Vector3(-90, 103, 0),
		Vector3.RIGHT, 15, 58, GUMMI, 8)

	k.pop()


static func _helm(k: MeshKit, p: Vector3) -> void:
	k.push(p, Vector3(7, -9, -8))

	# Offene Rückseite und schräg angesetzte Wangen.
	_rahmen(k, Vector3.ZERO,
		Vector2(203, 247), Vector2(148, 77),
		14, GRUND, Vector3.ZERO, 19, 2)

	_b(k, Vector3(0, 0, -3),
		Vector3(157, 85, 4), GLAS)

	_rahmen(k, Vector3(0, 0, -8),
		Vector2(174, 105), Vector2(138, 64),
		17, SCHWARZ, Vector3.ZERO, 8, 2)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 94, 0, 52),
			Vector3(14, 222, 119), BRAUN,
			0.0, Vector3(0, -8.0 * d, 0))
		_rad(k, Vector3(d * 95, 44, 65),
			Vector3.RIGHT, 23, 29, EISEN, 8)

	_b(k, Vector3(0, 116, 48),
		Vector3(187, 14, 112), ROST, 0.0, Vector3(7, 0, 0))

	_ring(k, Vector3(0, 111, 54),
		Vector3.BACK, 41, 8, GUMMI, 10, 5)
	k.pop()


static func _schweissgeraet(k: MeshKit) -> void:
	# Fahrgestell und Räder.
	for x: float in [-342, 342]:
		_b(k, Vector3(x, 159, 0),
			Vector3(65, 77, 568), BRAUN, 5)

	for z: float in [-183, 183]:
		_stab(k, Vector3(-409, 94, z),
			Vector3(409, 94, z), 22, STAHL)
		for d: float in [-1.0, 1.0]:
			_rad(k, Vector3(d * 407, 94, z),
				Vector3.RIGHT, 94, 86, GUMMI, 16, 6)
			_rad(k, Vector3(d * 436, 94, z),
				Vector3.RIGHT, 50, 26, STAHL, 12)
			_b(k, Vector3(d * 341, 115, z),
				Vector3(65, 98, 65), EISEN)

	_b(k, Vector3(0, 195, 0),
		Vector3(817, 22, 600), EISEN, 5)

	# Stromquelle aus einzelnen Mantelblechen.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 254, 542, -93),
			Vector3(14, 704, 356), LACK)
		_b(k, Vector3(0, 542, -93 + d * 171),
			Vector3(515, 704, 14), BRAUN)

	for y: float in [221, 879]:
		_b(k, Vector3(0, y, -93),
			Vector3(533, 38, 369), GRUND, 5)

	_b(k, Vector3(0, 733, -269),
		Vector3(495, 277, 26), LACK, 7)
	_b(k, Vector3(-41, 774, -283),
		Vector3(267, 109, 16), BILD)

	for i: int in 4:
		_b(k, Vector3(-65, 803 - i * 19, -291),
			Vector3(169 - i * 21, 7, 8), LICHT)

	for x: float in [-176, -62, 52, 166]:
		_rad(k, Vector3(x, 646, -282),
			Vector3.FORWARD, 35, 35, SCHWARZ, 10)
		_b(k, Vector3(x, 658, -298),
			Vector3(7, 28, 4), CREME)

	for i: int in 8:
		_b(k, Vector3(0, 353 + i * 27, -273),
			Vector3(394, 12, 29), DUNKEL, 0.0,
			Vector3(-15, 0, 0))

	for x: float in [-143, 143]:
		_rad(k, Vector3(x, 277, -272),
			Vector3.FORWARD, 42, 24, EISEN, 10)
		_rohr(k, Vector3(x, 277, -277),
			Vector3(x, 277, -300), 32, 10, MESSING, 10)

	# Tragbügel und Querhalter für die Flaschen.
	for x: float in [-335, 335]:
		_stab(k, Vector3(x, 171, 235),
			Vector3(x, 1172, 235), 23, BRAUN)
		_stab(k, Vector3(x, 1136, 235),
			Vector3(x, 1172, 113), 23, BRAUN)

	_stab(k, Vector3(-352, 1172, 113),
		Vector3(352, 1172, 113), 28, GUMMI)

	for y: float in [452, 795]:
		_b(k, Vector3(0, y, 257),
			Vector3(707, 61, 58), EISEN, 5)

	for i: int in 2:
		var x := -133.0 + i * 266.0
		_gasflasche(k, Vector3(x, 199, 171),
			ROT if i == 0 else OCKER)
		_kette(k, x, 452, 171)
		_kette(k, x, 795, 171)

	# Seitlich angesetzte Kabeltrommel.
	_b(k, Vector3(-278, 635, -75),
		Vector3(91, 135, 125), EISEN, 6)
	_kabeltrommel(k, Vector3(-329, 637, -74))

	_schlauch(k, PackedVector3Array([
		Vector3(-340, 569, -150),
		Vector3(-367, 418, -211),
		Vector3(-325, 293, -246),
		Vector3(-240, 260, -264),
		Vector3(-143, 277, -277),
	]), 15)

	_schlauch(k, PackedVector3Array([
		Vector3(133, 1047, 171),
		Vector3(201, 1048, 76),
		Vector3(231, 951, -12),
		Vector3(215, 881, -57),
	]), 13)

	# Haken und Schutzhelm.
	_stab(k, Vector3(238, 858, -143),
		Vector3(363, 858, -143), 13, STAHL)
	_stab(k, Vector3(356, 851, -143),
		Vector3(356, 908, -143), 13, STAHL)
	_helm(k, Vector3(327, 750, -193))

	_flicken(k, Vector3(258, 445, -90),
		150, 104, GRUND, Vector3(0, -90, 0))
	_schild(k, Vector3(0, 574, -274), "HBS-6", 34)


# ---------------------------------------------------------------------------
# Handschweißgerät
# Griffmitte im Ursprung. Die Düse endet bei (0, -20, -550).
# ---------------------------------------------------------------------------

static func _schweisszange(k: MeshKit) -> void:
	_b(k, Vector3(0, 24, -45),
		Vector3(129, 108, 332), BRAUN, 13)
	_b(k, Vector3(0, 60, -35),
		Vector3(166, 69, 269), LACK, 9)

	# Pistolengriff und abgewinkelter Abzug.
	_b(k, Vector3(0, -26, 0),
		Vector3(85, 133, 77), GUMMI, 11,
		Vector3(-10, 0, 0))
	_b(k, Vector3(0, -83, 11),
		Vector3(99, 34, 85), DUNKEL, 6)

	for i: int in 4:
		_b(k, Vector3(0, -14 - i * 18, -33 + i * 3),
			Vector3(91, 9, 22), SCHWARZ, 2)

	_b(k, Vector3(0, -16, -69),
		Vector3(25, 68, 24), MESSING, 3,
		Vector3(-17, 0, 0))

	# Geschlossener Handbügel, links und rechts greifbar.
	for d: float in [-1.0, 1.0]:
		k.mat(EISEN, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(d * 37, 18, -141),
			Vector3(d * 48, -42, -148),
			Vector3(d * 48, -77, -122),
			Vector3(d * 42, -84, -19),
			Vector3(d * 35, -72, 2),
		]), 10, 7, true)

	# Zweiter Pfotengriff quer vor dem Gehäuse.
	_stab(k, Vector3(-175, 12, -173),
		Vector3(175, 12, -173), 22, STAHL)
	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 119, 12, -173),
			Vector3.RIGHT, 29, 108, GUMMI, 10, 3)

	# Isolierter Hals und Gasführung.
	_rad(k, Vector3(0, 0, -221),
		Vector3.FORWARD, 59, 65, EISEN, 12, 4)
	_stab(k, Vector3(0, 0, -239),
		Vector3(0, -20, -406), 34, BRAUN, 10)
	_rohr(k, Vector3(0, -20, -390),
		Vector3(0, -20, -463), 38, 14, PORZELLAN)
	_rohr(k, Vector3(0, -20, -451),
		Vector3(0, -20, -550), 27, 9, KUPFER)

	_stab(k, Vector3(0, -19, -383),
		Vector3(0, -20, -544), 4, STAHL, 6)

	# Drahtspule mit eigenem Haltebügel.
	_b(k, Vector3(0, 17, 147),
		Vector3(74, 64, 144), EISEN, 5)
	_rad(k, Vector3(0, 11, 244),
		Vector3.RIGHT, 41, 150, DUNKEL, 10)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 73, 11, 244),
			Vector3.RIGHT, 89, 15, OCKER, 14)

	_rohr(k, Vector3(-69, 11, 244),
		Vector3(69, 11, 244), 75, 40, KUPFER, 14)

	for i: int in 4:
		_ring(k, Vector3(-49 + i * 32, 11, 244),
			Vector3.RIGHT, 74, 5, MESSING, 12, 4)

	_b(k, Vector3(0, 12, 334),
		Vector3(92, 48, 32), GRUND, 5)

	_schlauch(k, PackedVector3Array([
		Vector3(49, 53, 213),
		Vector3(72, 66, 139),
		Vector3(58, 60, 67),
		Vector3(46, 56, -5),
	]), 8, KUPFER)

	_schild(k, Vector3(84, 56, -56),
		"TKM", 22, Vector3(0, -90, 0))


# ---------------------------------------------------------------------------
# Schweißproben und Reparaturblech
# ---------------------------------------------------------------------------

static func _schweissnaht_platte(k: MeshKit) -> void:
	# Zwei Blechhälften mit untergelegten und verschweißten Prüfprofilen.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 302, 65, 0),
			Vector3(596, 14, 600),
			STAHL if d < 0 else EISEN)

		_b(k, Vector3(d * 531, 32, 0),
			Vector3(19, 64, 570), EISEN)
		_b(k, Vector3(d * 531, 7, 0),
			Vector3(111, 14, 584), STAHL)

		for z: float in [-241, 241]:
			_b(k, Vector3(d * 285, 36, z),
				Vector3(512, 57, 14), DUNKEL)

		# Brennrand aus mehreren getrennten, unregelmäßigen Streifen.
		for i: int in 8:
			var z := -260.0 + i * 74.0
			var w := 35.0 + 12.0 * sin(i * 1.93)
			_b(k, Vector3(d * (w * 0.5 + 6), 72, z),
				Vector3(w, 10, 79), BRAND,
				0.0, Vector3(0, d * (i % 3 - 1) * 5, 0))

			_b(k, Vector3(d * (w + 17), 71.5, z + 3),
				Vector3(26, 9, 75), ANLAUF)

	# Wurzelraupe und obere Deckraupe verbinden beide Hälften.
	_naht(k, Vector3(0, 58, -286),
		Vector3(0, 58, 286), 15, 31, DUNKEL)
	_naht(k, Vector3(0, 75, -280),
		Vector3(0, 75, 280), 18, 35, NAHT)

	for i: int in 24:
		var z := -276.0 + i * 24.0
		var x := sin(i * 2.46) * 3.7
		k.mat(STAHL, 0.8, 0.4)
		k.push(Vector3(x, 83, z), Vector3(0, -13 + i % 4, 0))
		k.ellipsoid(Vector3(21, 17, 16), 8, 4)
		k.pop()

	# Abgekühlte Schweißspritzer.
	for i: int in 15:
		var x := (48.0 + (i * 37) % 106) * (-1.0 if i % 2 == 0 else 1.0)
		var z := -253.0 + (i * 83) % 495
		_rad(k, Vector3(x, 73, z), Vector3.UP,
			5 + i % 5, 8 + i % 4, NAHT, 6)

	_druck(k, Vector3(-381, 73, 131),
		"17", 61, SCHWARZ, Vector3(90, -8, 0))


static func _flickplatte(k: MeshKit) -> void:
	# Die nominelle Plattenstärke liegt entlang Y.
	# Die plane Unterseite dient als Auflage auf der Schadstelle.
	var umriss := PackedVector2Array([
		Vector2(-400, -264),
		Vector2(-361, -300),
		Vector2(-93, -300),
		Vector2(-81, -278),
		Vector2(-59, -300),
		Vector2(335, -300),
		Vector2(400, -245),
		Vector2(400, 91),
		Vector2(378, 104),
		Vector2(400, 129),
		Vector2(400, 248),
		Vector2(349, 300),
		Vector2(-295, 300),
		Vector2(-321, 276),
		Vector2(-362, 291),
		Vector2(-400, 241),
	])

	_profil(k, Vector3(0, 7, 0), umriss,
		14, GRUND, Vector3(90, 0, 0))

	for i: int in umriss.size():
		var a := umriss[i] * 0.953
		var b := umriss[(i + 1) % umriss.size()] * 0.953
		_naht(k, Vector3(a.x, 15, a.y),
			Vector3(b.x, 15, b.y), 11, 5)

	# Nachträglich eingeschweißte Verstärkung mit abgeschlagener Ecke.
	_profil(k, Vector3(-77, 17, -24),
		PackedVector2Array([
			Vector2(-228, -152),
			Vector2(195, -152),
			Vector2(229, -117),
			Vector2(220, 136),
			Vector2(151, 154),
			Vector2(-225, 148),
		]), 14, ROST, Vector3(90, 0, 0))

	for x: float in [-273, 113]:
		_b(k, Vector3(x, 35, -21),
			Vector3(30, 49, 271), EISEN)
		_b(k, Vector3(x, 61, -21),
			Vector3(61, 14, 267), STAHL)

	for z: float in [-124, 81]:
		_b(k, Vector3(-77, 39, z),
			Vector3(409, 39, 20), BRAUN)

	_b(k, Vector3(-80, 66, 0),
		Vector3(415, 14, 154), OCKER)
	_druck(k, Vector3(-81, 76, 0),
		"TKM-17", 57, SCHWARZ, Vector3(90, 0, 0))

	# Zwei angeschweißte, flach gedrückte Laschen.
	for z: float in [-144, 144]:
		_b(k, Vector3(267, 27, z),
			Vector3(126, 38, 40), EISEN)
		_b(k, Vector3(267, 52, z),
			Vector3(101, 28, 53), STAHL)
		_rad(k, Vector3(267, 68, z),
			Vector3.UP, 21, 24, EISEN, 8)


# ---------------------------------------------------------------------------
# Sockel und Gelenkglieder
# ---------------------------------------------------------------------------

static func _arm_sockel(k: MeshKit) -> void:
	_rad(k, Vector3(0, 41, 0), Vector3.UP,
		550, 82, EISEN, 32, 8)

	_rohr(k, Vector3(0, 70, 0), Vector3(0, 155, 0),
		507, 87, GRUND, 28)
	_rohr(k, Vector3(0, 143, 0), Vector3(0, 207, 0),
		481, 111, SCHWARZ, 28)

	for i: int in 30:
		k.push(Vector3.ZERO, Vector3(0, 12 * i, 0))
		_b(k, Vector3(0, 173, 477),
			Vector3(57, 49, 44), STAHL, 3)
		k.pop()

	_rad(k, Vector3(0, 232, 0), Vector3.UP,
		506, 72, LACK, 28, 8)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		_schraube(k, Vector3(cos(a) * 521, 82, sin(a) * 521),
			Vector3.UP, 18)

	# Zwei Wangen mit exakt 420 mm freiem Abstand.
	for d: float in [-1.0, 1.0]:
		var x := d * 275.0

		_profil(k, Vector3(x, 0, 0), PackedVector2Array([
			Vector2(-365, 242),
			Vector2(365, 242),
			Vector2(337, 323),
			Vector2(174, 759),
			Vector2(112, 865),
			Vector2(64, 900),
			Vector2(-71, 900),
			Vector2(-146, 844),
			Vector2(-286, 449),
		]), 130, LACK, Vector3(0, 90, 0), 9)

		_rad(k, Vector3(d * 332, 700, 0),
			Vector3.RIGHT, 154, 72, GRUND, 16, 5)
		_rad(k, Vector3(d * 375, 700, 0),
			Vector3.RIGHT, 121, 46, EISEN, 16, 4)
		_rad(k, Vector3(d * 404, 700, 0),
			Vector3.RIGHT, 82, 32, STAHL, 12, 3)

		for i: int in 6:
			var a := TAU * float(i) / 6.0
			_schraube(k, Vector3(d * 398,
				700 + 103 * sin(a), 103 * cos(a)),
				Vector3.RIGHT * d, 11)

		# Dreieckige Rippen stützen die Gabel gegen den Drehkranz.
		for z: float in [-187, 187]:
			_profil(k, Vector3(0, 0, z),
				PackedVector2Array([
					Vector2(d * 321, 250),
					Vector2(d * 462, 250),
					Vector2(d * 336, 544),
					Vector2(d * 321, 554),
				]), 25, BRAUN)

		_naht(k, Vector3(d * 344, 266, -242),
			Vector3(d * 344, 266, 242), 12, 11)

		# Wartungsleitung an der Außenseite der Wange.
		_schlauch(k, PackedVector3Array([
			Vector3(d * 364, 657, 43),
			Vector3(d * 421, 561, 49),
			Vector3(d * 432, 413, 81),
			Vector3(d * 388, 267, 103),
		]), 17)

		_b(k, Vector3(d * 413, 417, 78),
			Vector3(67, 34, 56), BAND, 3)

	_b(k, Vector3(0, 281, -370),
		Vector3(367, 83, 111), BRAUN, 6)
	_warnband(k, Vector3(0, 283, -427), 326, 50, 6)
	_schild(k, Vector3(0, 227, -506), "HBS-11", 44)


## Längsträger aus Stegblechen mit einzeln aufgesetzten Verstärkungen.
## Die untere Drehachse liegt bei y = 0.
## Das obere Gelenk liegt am angegebenen Anschlussmaß.
static func _glied(
	k: MeshKit, l: float, w: float,
	t: float, spalt: float, kurz: bool
) -> void:
	var halbe := w * 0.5
	var tiefe := t * 0.5
	var r := 109.0 if kurz else 139.0
	var farbe := ROST if kurz else LACK
	var z := -tiefe * 0.20
	var breit := w - 76.0
	var dick := t * 0.54
	var unten := r * 0.38
	var oben := l - r * 1.40
	var mitte := (unten + oben) * 0.5
	var lang := oben - unten

	# Untere Zunge mit Querbuchse.
	var zunge := 260.0 if kurz else 326.0
	_b(k, Vector3(0, r * 0.92, 0),
		Vector3(zunge, r * 1.91, r * 1.50), farbe, 10)
	_rad(k, Vector3.ZERO, Vector3.RIGHT,
		r, zunge, EISEN, 18, 5)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * (zunge * 0.5 - 4), 0, 0),
			Vector3.RIGHT, r * 0.71, 24, STAHL, 12)
		_rad(k, Vector3(d * (zunge * 0.5 + 7), 0, 0),
			Vector3.RIGHT, r * 0.44, 18, DUNKEL, 10)

	# Hoher, hohler Kasten.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * (breit * 0.5 - 7), mitte, z),
			Vector3(14, lang, dick), farbe)

		_b(k, Vector3(0, mitte, z + d * (dick * 0.5 - 6)),
			Vector3(breit - 12, lang, 12),
			BRAUN if d > 0 else farbe)

		_b(k, Vector3(d * (breit * 0.5 - 4), mitte, z - dick * 0.5),
			Vector3(27, lang, 35), GRUND)

	for y: float in [unten + 23, oben - 23]:
		_b(k, Vector3(0, y, z),
			Vector3(breit - 8, 46, dick - 8), EISEN)

	var zahl := 3 if kurz else 5
	for i: int in zahl:
		var y := lerpf(r * 2.0, oben - 70.0,
			float(i) / float(zahl - 1))

		_b(k, Vector3(0, y, z - dick * 0.5 - 2),
			Vector3(breit + 16, 54, 24), BRAUN, 4)

		_b(k, Vector3(0, y, z),
			Vector3(breit - 15, 12, dick - 12), EISEN)

		for d: float in [-1.0, 1.0]:
			_schraube(k,
				Vector3(d * (breit * 0.5 - 30), y,
					z - dick * 0.5 - 14),
				Vector3.FORWARD, 10)

	# Seitliche hydraulische Ausschubhilfe.
	var hz := tiefe - (42.0 if kurz else 55.0)
	var hr := 36.0 if kurz else 47.0

	for y: float in [r * 1.73, oben - 76.0]:
		_b(k, Vector3(0, y, (hz + z) * 0.5),
			Vector3(115, 78, hz - z + 52), EISEN, 6)
		_rad(k, Vector3(0, y, hz),
			Vector3.RIGHT, hr * 1.14, 142, STAHL, 10)

	_hydraulik(k, Vector3(0, r * 1.73, hz),
		Vector3(0, oben - 76.0, hz), hr, GRUND)

	for d: float in [-1.0, 1.0]:
		var x := d * (halbe - 34.0)
		var r0 := 12.0 if kurz else 15.0

		_schlauch(k, PackedVector3Array([
			Vector3(d * 65, r * 1.64, hz),
			Vector3(x, r * 2.13, hz * 0.72),
			Vector3(x, l * 0.42, hz * 0.66),
			Vector3(x - d * 9, l * 0.63, hz * 0.74),
			Vector3(x, oben - 146, hz * 0.8),
			Vector3(d * 63, oben - 70, hz),
		]), r0, SCHLAUCH)

		for f: float in [0.34, 0.62]:
			_b(k, Vector3(d * (halbe - 44), l * f, hz * 0.53),
				Vector3(54, 32, hz * 0.66), BAND, 3)

	# Obere Gabel. Die Wangen reichen seitlich bis zum Nennmaß.
	var wangendicke := (w - spalt) * 0.5
	var wx := spalt * 0.5 + wangendicke * 0.5

	_b(k, Vector3(0, oben - 9, 0),
		Vector3(w, 112, dick), farbe, 8)

	for d: float in [-1.0, 1.0]:
		_profil(k, Vector3(d * wx, 0, 0),
			PackedVector2Array([
				Vector2(-dick * 0.48, oben - 55),
				Vector2(dick * 0.48, oben - 55),
				Vector2(r * 0.87, l - 26),
				Vector2(r * 0.58, l + r * 0.64),
				Vector2(-r * 0.54, l + r * 0.64),
				Vector2(-r * 0.91, l - 12),
			]), wangendicke, farbe, Vector3(0, 90, 0), 4)

		_rad(k, Vector3(d * wx, l, 0), Vector3.RIGHT,
			r * 0.83, wangendicke, EISEN, 16)
		_rad(k, Vector3(d * (halbe - 6), l, 0),
			Vector3.RIGHT, r * 0.53, 12, STAHL, 12)

	# Aufgesetzter, eingedrückter Reparatursteg vorne.
	_flicken(k, Vector3(0, l * 0.43, z - dick * 0.5 - 2),
		breit * 0.64, kurz and 147.0 or 216.0,
		STAHL, Vector3(0, 0, -4))

	_schild(k, Vector3(0, l * 0.71, z - dick * 0.5 - 5),
		"TKM" if kurz else "HBS", 39)

	_warnband(k, Vector3(0, oben - 12, -dick * 0.5 - 4),
		w * 0.68, 45, 5)


static func _arm_glied_lang(k: MeshKit) -> void:
	_glied(k, 3000, 400, 500, 340, false)


static func _arm_glied_kurz(k: MeshKit) -> void:
	# Das kurze Glied nimmt den 300-mm-Teleskopschaft auf.
	_glied(k, 1600, 340, 400, 300, true)


# ---------------------------------------------------------------------------
# Teleskop
# Drei geschachtelte, innen freie Rohrkörper.
# Die Stopfbuchsen verbinden die Stufen am jeweiligen Auszug.
# ---------------------------------------------------------------------------

static func _arm_teleskop(k: MeshKit) -> void:
	_rohr(k, Vector3(0, 0, 0), Vector3(0, 930, 0),
		139, 18, BRAUN, 20)

	_rohr(k, Vector3(0, 786, 0), Vector3(0, 1702, 0),
		113, 15, STAHL, 20)

	_rohr(k, Vector3(0, 1552, 0), Vector3(0, 2357, 0),
		89, 14, ALU, 20)

	_rohr(k, Vector3(0, 0, 0), Vector3(0, 72, 0),
		150, 39, EISEN, 20)

	_rohr(k, Vector3(0, 873, 0), Vector3(0, 951, 0),
		150, 45, LACK, 20)
	_rohr(k, Vector3(0, 941, 0), Vector3(0, 973, 0),
		125, 22, GUMMI, 20)

	_rohr(k, Vector3(0, 1646, 0), Vector3(0, 1724, 0),
		125, 45, GRUND, 20)
	_rohr(k, Vector3(0, 1714, 0), Vector3(0, 1745, 0),
		103, 23, GUMMI, 20)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_schraube(k, Vector3(135 * cos(a), 951, 135 * sin(a)),
			Vector3.UP, 9)
		_schraube(k, Vector3(111 * cos(a), 1724, 111 * sin(a)),
			Vector3.UP, 8)

	# Geschraubte Führungsschienen an den Außenseiten.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 136, 465, 0),
			Vector3(24, 735, 52), GRUND, 4)

		for y: float in [147, 452, 793]:
			_b(k, Vector3(d * 132, y, 0),
				Vector3(32, 37, 78), EISEN)

	# Anschlagmarken auf dem mittleren Rohr.
	for i: int in 7:
		_b(k, Vector3(0, 1038 + 79 * i, -110),
			Vector3(63 if i % 3 == 0 else 38, 9, 14), SCHWARZ)

	_flansch(k, 2400, -1, 130, STAHL)
	_schild(k, Vector3(0, 464, -138), "HBS", 45)


# ---------------------------------------------------------------------------
# Hydraulische Zweibackenzange
# Die beiden Backenachsen liegen bei x = +/-200, y = 400.
# ---------------------------------------------------------------------------

static func _kopf_zange(k: MeshKit) -> void:
	_flansch(k, 0, 1)

	_rad(k, Vector3(0, 101, 0), Vector3.UP,
		112, 103, BRAUN, 16, 6)

	for d: float in [-1.0, 1.0]:
		_profil(k, Vector3(0, 0, d * 155),
			PackedVector2Array([
				Vector2(-94, 86),
				Vector2(94, 86),
				Vector2(285, 300),
				Vector2(303, 436),
				Vector2(204, 488),
				Vector2(118, 450),
				Vector2(0, 301),
				Vector2(-118, 450),
				Vector2(-204, 488),
				Vector2(-303, 436),
				Vector2(-285, 300),
			]), 34, LACK, Vector3.ZERO, 5)

	_b(k, Vector3(0, 162, 0),
		Vector3(238, 92, 338), GRUND, 8)

	for d: float in [-1.0, 1.0]:
		var x := d * 200.0

		_rad(k, Vector3(x, 400, 0),
			Vector3.BACK, 85, 374, EISEN, 16, 4)

		for z: float in [-190, 190]:
			_rad(k, Vector3(x, 400, z),
				Vector3.BACK, 57, 34, STAHL, 12)
			_rad(k, Vector3(x, 400, z * 1.09),
				Vector3.BACK, 29, 18, MESSING, 8)

		var poly := PackedVector2Array([
			Vector2(d * 141, 331),
			Vector2(d * 242, 329),
			Vector2(d * 342, 492),
			Vector2(d * 350, 637),
			Vector2(d * 290, 760),
			Vector2(d * 229, 800),
			Vector2(d * 25, 800),
			Vector2(d * 18, 707),
			Vector2(d * 169, 683),
			Vector2(d * 208, 599),
			Vector2(d * 208, 514),
			Vector2(d * 146, 450),
		])
		_profil(k, Vector3.ZERO, poly, 235,
			BRAUN if d < 0 else ROST, Vector3.ZERO, 7)

		# Geschlossene Gummibacken mit einzeln aufgesetzten Rillen.
		_b(k, Vector3(d * 22, 751, 0),
			Vector3(44, 93, 231), GUMMI, 5)

		for i: int in 5:
			_b(k, Vector3(d * 27, 752, -95 + i * 47),
				Vector3(28, 96, 18), SCHWARZ)

		_hydraulik(k, Vector3(d * 49, 176, 0),
			Vector3(d * 254, 490, 0), 36, OCKER)

		_rad(k, Vector3(d * 253, 485, 0),
			Vector3.BACK, 41, 257, STAHL, 10)

		_schlauch(k, PackedVector3Array([
			Vector3(d * 60, 126, -76),
			Vector3(d * 139, 162, -192),
			Vector3(d * 225, 257, -224),
			Vector3(d * 247, 368, -190),
			Vector3(d * 213, 400, -149),
		]), 14)

		_b(k, Vector3(d * 217, 277, -197),
			Vector3(47, 45, 106), BAND)

	# Axiale Schutzscheiben reichen bis +/-250 mm.
	for z: float in [-232, 232]:
		_b(k, Vector3(0, 169, z),
			Vector3(201, 78, 36), EISEN, 4)
		_b(k, Vector3(0, 168, z * 0.81),
			Vector3(129, 57, 80), EISEN)

	_schild(k, Vector3(0, 169, -248), "HBS", 31)


# ---------------------------------------------------------------------------
# Vierfingerkralle
# Vier gebogene, offene Schrottfinger auf radialen Lagerböcken.
# ---------------------------------------------------------------------------

static func _kopf_kralle(k: MeshKit) -> void:
	_flansch(k, 0, 1)
	_rad(k, Vector3(0, 111, 0),
		Vector3.UP, 154, 115, GRUND, 16, 6)
	_rad(k, Vector3(0, 179, 0),
		Vector3.UP, 232, 57, EISEN, 20, 5)

	_rohr(k, Vector3(0, 186, 0), Vector3(0, 390, 0),
		104, 20, BRAUN, 16)
	_rad(k, Vector3(0, 396, 0),
		Vector3.UP, 115, 51, STAHL, 16)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 90 * i, 0))

		for z: float in [-72, 72]:
			_b(k, Vector3(193, 252, z),
				Vector3(115, 158, 34), LACK, 7)
			_rad(k, Vector3(204, 302, z),
				Vector3.BACK, 62, 38, LACK, 12)

		_rad(k, Vector3(204, 302, 0),
			Vector3.BACK, 42, 221, STAHL, 12)

		# Gebogener Finger mit spitzer, einwärts gerichteter Zahnkante.
		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(156, 262),
			Vector2(239, 265),
			Vector2(356, 402),
			Vector2(438, 594),
			Vector2(450, 739),
			Vector2(395, 853),
			Vector2(327, 900),
			Vector2(354, 796),
			Vector2(360, 697),
			Vector2(319, 566),
			Vector2(248, 452),
			Vector2(165, 354),
		]), 112, LACK if i % 2 == 0 else BRAUN,
			Vector3.ZERO, 5)

		for d: float in [-1.0, 1.0]:
			_profil(k, Vector3(0, 0, d * 55),
				PackedVector2Array([
					Vector2(187, 305),
					Vector2(229, 303),
					Vector2(327, 437),
					Vector2(407, 630),
					Vector2(413, 706),
					Vector2(381, 694),
					Vector2(305, 492),
				]), 13, GRUND)

		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(325, 900),
			Vector2(354, 795),
			Vector2(405, 790),
			Vector2(390, 852),
		]), 128, STAHL, Vector3.ZERO, 3)

		_hydraulik(k, Vector3(67, 365, 0),
			Vector3(306, 492, 0), 35, ROST)
		_rad(k, Vector3(300, 484, 0),
			Vector3.BACK, 40, 150, EISEN, 10)

		_schlauch(k, PackedVector3Array([
			Vector3(51, 149, -43),
			Vector3(137, 213, -112),
			Vector3(218, 321, -128),
			Vector3(268, 419, -92),
			Vector3(296, 477, -51),
		]), 13)

		_b(k, Vector3(210, 314, -106),
			Vector3(43, 35, 67), BAND)

		if i == 0:
			_flicken(k, Vector3(351, 561, -57),
				88, 142, STAHL, Vector3(0, 0, 24))

		k.pop()


# ---------------------------------------------------------------------------
# Saugteller mit echtem offenem Innenraum
# ---------------------------------------------------------------------------

static func _kopf_saugnapf(k: MeshKit) -> void:
	_flansch(k, 400, -1)

	_rohr(k, Vector3(0, 261, 0), Vector3(0, 349, 0),
		112, 47, BRAUN, 20)
	_rohr(k, Vector3(0, 244, 0), Vector3(0, 282, 0),
		148, 62, EISEN, 24)

	# Durchgehende Innenhaut des gefalteten Gummibalgs.
	var profil := PackedVector2Array([
		Vector2(198, 83),
		Vector2(198, 104),
		Vector2(159, 119),
		Vector2(191, 139),
		Vector2(149, 157),
		Vector2(181, 176),
		Vector2(139, 195),
		Vector2(170, 214),
		Vector2(126, 237),
		Vector2(127, 259),
		Vector2(105, 259),
		Vector2(103, 231),
		Vector2(143, 213),
		Vector2(111, 194),
		Vector2(152, 175),
		Vector2(122, 156),
		Vector2(163, 138),
		Vector2(132, 118),
		Vector2(175, 98),
		Vector2(175, 83),
		Vector2(198, 83),
	])
	k.mat(GUMMI, 0.02, 0.83)
	k.lathe(profil, 24, 28.0)

	k.mat(SCHWARZ, 0.02, 0.78)
	k.lathe(PackedVector2Array([
		Vector2(350, 0),
		Vector2(350, 16),
		Vector2(330, 29),
		Vector2(266, 46),
		Vector2(205, 83),
		Vector2(194, 106),
		Vector2(169, 106),
		Vector2(179, 72),
		Vector2(247, 31),
		Vector2(309, 13),
		Vector2(326, 0),
		Vector2(350, 0),
	]), 32, 32.0)

	_rohr(k, Vector3(0, 78, 0), Vector3(0, 102, 0),
		208, 29, STAHL, 24)

	# Radiale Anpressrippen auf der Telleroberseite.
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 30 * i, 0))
		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(181, 78),
			Vector2(199, 105),
			Vector2(297, 40),
			Vector2(327, 22),
			Vector2(272, 35),
		]), 15, GUMMI)
		k.pop()

	# Unterdruckanschluss mit außenliegender Schlaufe.
	_rad(k, Vector3(111, 299, 0),
		Vector3.RIGHT, 32, 92, MESSING, 10)
	_schlauch(k, PackedVector3Array([
		Vector3(135, 299, 0),
		Vector3(209, 278, 0),
		Vector3(228, 221, -22),
		Vector3(215, 151, -49),
		Vector3(184, 94, -57),
	]), 18)

	_b(k, Vector3(204, 152, -48),
		Vector3(47, 28, 61), BAND, 3)

	_b(k, Vector3(0, 297, -105),
		Vector3(144, 64, 33), GRUND, 5)
	_schild(k, Vector3(0, 297, -123), "TKM", 30)


# ---------------------------------------------------------------------------
# Werkzeugwechsler
# Drei Werkzeuge sitzen auf einem gemeinsamen drehbaren Teller.
# ---------------------------------------------------------------------------

static func _kopf_werkzeug(k: MeshKit) -> void:
	_flansch(k, 0, 1)

	_rad(k, Vector3(0, 103, 0),
		Vector3.UP, 144, 106, GRUND, 16, 5)

	_rad(k, Vector3(0, 169, 0),
		Vector3.UP, 174, 49, EISEN, 20, 4)

	# Teller mit drei vorstehenden Aufnahmeblöcken.
	_rad(k, Vector3(0, 211, 0),
		Vector3.UP, 197, 55, LACK, 20, 5)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		_schraube(k, Vector3(cos(a) * 165, 238,
			sin(a) * 165), Vector3.UP, 10)

	var orte: Array[Vector3] = [
		Vector3(-154, 0, -47),
		Vector3(0, 0, 107),
		Vector3(154, 0, -47),
	]

	for i: int in 3:
		var p := orte[i]
		k.push(p)

		_b(k, Vector3(0, 252, 0),
			Vector3(124, 64, 124), BRAUN, 8)
		_rad(k, Vector3(0, 305, 0),
			Vector3.UP, 59, 72, DUNKEL, 12, 3)
		_rohr(k, Vector3(0, 319, 0), Vector3(0, 362, 0),
			61, 21, MESSING, 12)

		match i:
			0:
				# Bohrer mit einzeln gewundener Schneide.
				_stab(k, Vector3(0, 325, 0),
					Vector3(0, 651, 0), 23, STAHL, 12)

				var wendel := PackedVector3Array()
				for j: int in 37:
					var a := TAU * 3.0 * float(j) / 36.0
					wendel.push_back(Vector3(
						cos(a) * 27,
						362 + j * 7.5,
						sin(a) * 27
					))
				k.mat(EISEN, 0.8, 0.4)
				k.tube(wendel, 11, 6, true)

				k.mat(STAHL, 0.8, 0.4)
				k.push(Vector3(0, 672, 0))
				k.cyl(27, 56, 10, 1, 3)
				k.pop()

			1:
				# Schlaghammer mit verstärktem Meißelschaft.
				_rad(k, Vector3(0, 419, 0),
					Vector3.UP, 54, 173, ROST, 12, 4)
				for y: float in [376, 461]:
					_rohr(k, Vector3(0, y, 0), Vector3(0, y + 19, 0),
						62, 17, EISEN)
				_stab(k, Vector3(0, 492, 0),
					Vector3(0, 606, 0), 24, STAHL)
				_profil(k, Vector3.ZERO, PackedVector2Array([
					Vector2(-22, 585),
					Vector2(22, 585),
					Vector2(47, 645),
					Vector2(49, 671),
					Vector2(-49, 671),
					Vector2(-47, 645),
				]), 45, ALU, Vector3.ZERO, 3)

			2:
				# Brenner mit keramischem Übergang und Gasdüse.
				_rad(k, Vector3(0, 407, 0),
					Vector3.UP, 47, 145, PORZELLAN, 12)
				_rohr(k, Vector3(0, 465, 0),
					Vector3(0, 535, 0), 43, 16, MESSING)
				_rohr(k, Vector3(0, 524, 0),
					Vector3(0, 645, 0), 29, 11, KUPFER)
				_stab(k, Vector3(0, 471, 0),
					Vector3(0, 651, 0), 6, STAHL)

				_schlauch(k, PackedVector3Array([
					Vector3(17, 284, -13),
					Vector3(55, 353, -47),
					Vector3(62, 423, -40),
					Vector3(28, 468, -16),
				]), 12)

		k.pop()

	# Feststehende seitliche Verriegelungen.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 206, 214, -48),
			Vector3(88, 72, 93), EISEN, 5)
		_rad(k, Vector3(d * 215, 229, -94),
			Vector3.FORWARD, 26, 38, MESSING, 8)

	_b(k, Vector3(0, 212, -183),
		Vector3(188, 67, 34), BRAUN, 4)
	_schild(k, Vector3(0, 212, -194), "HBS", 28)


# ---------------------------------------------------------------------------
# Kleiner, vollständig montierter Wandarm
# Rückseite der Wagenplatte bei z = +400.
# ---------------------------------------------------------------------------

static func _greifarm_klein(k: MeshKit) -> void:
	# Schienenwagen aus Rückenblech, beiden Schienen und Rollen.
	_b(k, Vector3(0, 900, 393),
		Vector3(1500, 1800, 14), GRUND)

	for x: float in [-642, 642]:
		_b(k, Vector3(x, 900, 350),
			Vector3(121, 1780, 89), BRAUN, 8)
		_b(k, Vector3(x, 900, 298),
			Vector3(76, 1741, 27), STAHL, 4)

		for y: float in [143, 523, 1277, 1657]:
			_b(k, Vector3(x, y, 366),
				Vector3(172, 87, 57), EISEN)
			_schraube(k, Vector3(x, y, 333),
				Vector3.FORWARD, 16)

	for y: float in [168, 1632]:
		_b(k, Vector3(0, y, 353),
			Vector3(1377, 102, 79), BRAUN, 6)

	# Wagen mit einzelnen Querstreben.
	for x: float in [-527, 527]:
		_b(k, Vector3(x, 1021, 273),
			Vector3(107, 738, 102), LACK, 7)

		for y: float in [724, 1302]:
			_rad(k, Vector3(x, y, 249),
				Vector3.BACK, 112, 111, EISEN, 14, 5)
			_rad(k, Vector3(x, y, 189),
				Vector3.BACK, 56, 35, STAHL, 12)

			_b(k, Vector3(x, y, 261),
				Vector3(248, 99, 77), GRUND, 6)

	for y: float in [744, 1013, 1282]:
		_b(k, Vector3(0, y, 276),
			Vector3(1096, 109, 105), LACK, 8)

	_b(k, Vector3(0, 1014, 218),
		Vector3(841, 596, 14), ROST)

	_rad(k, Vector3(-198, 1097, 176),
		Vector3.BACK, 222, 96, EISEN, 20, 7)
	_rad(k, Vector3(-198, 1097, 111),
		Vector3.BACK, 182, 63, OCKER, 18, 6)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_schraube(k, Vector3(-198 + cos(a) * 151,
			1097 + sin(a) * 151, 79),
			Vector3.FORWARD, 13)

	# Zwei übereinander liegende Armglieder.
	var schulter := Vector3(-198, 1097, 35)
	var ellenbogen := Vector3(347, 1418, 35)
	var hand := Vector3(144, 688, -147)

	_rad(k, schulter, Vector3.BACK, 129, 172, GRUND, 16, 5)
	_armkasten(k, schulter, ellenbogen, 171, 151, LACK)

	_rad(k, ellenbogen, Vector3.BACK, 134, 241, EISEN, 16, 5)
	_rad(k, Vector3(347, 1418, -87),
		Vector3.BACK, 91, 47, STAHL, 14)

	# Unterarm in einer zweiten Tiefenebene.
	_rad(k, Vector3(347, 1418, -129),
		Vector3.BACK, 87, 119, BRAUN, 14)
	_armkasten(k, Vector3(347, 1418, -147),
		hand, 143, 128, BRAUN)

	_hydraulik(k, Vector3(-176, 1151, -35),
		Vector3(273, 1486, -35), 32, GRUND)
	_b(k, Vector3(263, 1460, -31),
		Vector3(118, 109, 66), EISEN, 6)

	_hydraulik(k, Vector3(295, 1354, -214),
		Vector3(106, 745, -214), 32, ROST)
	_b(k, Vector3(304, 1344, -201),
		Vector3(96, 112, 60), DUNKEL)
	_b(k, Vector3(125, 733, -197),
		Vector3(97, 105, 73), DUNKEL)

	# Handgelenk und geschlossene Zweifingerzange.
	_rad(k, hand, Vector3.BACK, 102, 183, EISEN, 14, 4)
	_rad(k, Vector3(144, 688, -245),
		Vector3.BACK, 66, 39, STAHL, 12)

	_b(k, Vector3(144, 591, -208),
		Vector3(341, 125, 174), LACK, 11)

	for d: float in [-1.0, 1.0]:
		var x := 144 + d * 129
		_rad(k, Vector3(x, 541, -222),
			Vector3.BACK, 64, 197, EISEN, 12)
		_rad(k, Vector3(x, 541, -326),
			Vector3.BACK, 37, 28, STAHL, 10)

		_profil(k, Vector3(144, 0, -249),
			PackedVector2Array([
				Vector2(d * 91, 554),
				Vector2(d * 162, 552),
				Vector2(d * 230, 438),
				Vector2(d * 201, 292),
				Vector2(d * 66, 210),
				Vector2(d * 12, 209),
				Vector2(d * 10, 281),
				Vector2(d * 105, 344),
				Vector2(d * 125, 428),
			]), 136, BRAUN if d < 0 else LACK,
			Vector3.ZERO, 6)

		_b(k, Vector3(144 + d * 17, 251, -249),
			Vector3(34, 86, 148), GUMMI, 5)

		_stab(k, Vector3(144 + d * 51, 613, -275),
			Vector3(144 + d * 149, 449, -275),
			19, ALU)

	# Flexible Leitungsschleifen aus drei einzeln schneidbaren Adern.
	for i: int in 3:
		var z := -41.0 - i * 33.0
		_schlauch(k, PackedVector3Array([
			Vector3(-423, 1024, 251),
			Vector3(-468, 1221, 104),
			Vector3(-355, 1438, z),
			Vector3(-61, 1577, z),
			Vector3(245, 1575, z),
			Vector3(398, 1433, z),
			Vector3(461, 1174, z - 108),
			Vector3(384, 894, z - 163),
			Vector3(245, 724, z - 158),
			Vector3(175, 660, -233),
		]), 13, KUPFER if i == 1 else SCHLAUCH)

	for p: Vector3 in [
		Vector3(-355, 1438, -74),
		Vector3(246, 1575, -74),
		Vector3(461, 1174, -182),
		Vector3(383, 894, -237),
	]:
		_b(k, p, Vector3(47, 36, 112), BAND, 3)

	# Eingedrückte Schutzhaube vor dem letzten Kupplungsblock.
	_b(k, Vector3(145, 594, -333),
		Vector3(238, 98, 83), GRUND, 7)
	_b(k, Vector3(143, 594, -382),
		Vector3(179, 65, 36), EISEN, 5)

	_warnband(k, Vector3(0, 1290, 217),
		388, 60, 7)
	_schild(k, Vector3(0, 745, 218), "TKM-4", 46)
	_flicken(k, Vector3(-358, 882, 209),
		175, 127, STAHL, Vector3(0, 0, -5))
	_zettel(k, Vector3(297, 1004, 209),
		"26", Vector3(0, 0, 7))

extends RefCounted

## Nachgerüstete Rohrtragwerke für kleine Arbeitsboote.
## Konstruktionsmaße in Millimetern, Ausgabe in Metern.
## Rohrwand 5 mm. Flansche, Schellen, Laschen und Nähte sind eigene Körper.
## Ursprung jeweils Mitte Standfläche, Vorderseite -Z.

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
const SEIL := Color("777875")
const TAU := Color("a99265")
const HOLZ := Color("986b43")
const BLAU := Color("42677d")

const RECHTS := Vector3.RIGHT
const HOCH := Vector3.UP
const VORN := Vector3.FORWARD
const HINTEN := Vector3.BACK


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_rohrstrebe_lang",
		"ut_rohrstrebe_kreuz",
		"ut_rohrbogen_knoten",
		"ut_knotenplatte",
		"ut_rohrring_rumpf",
		"ut_rohrkaefig_dach",
		"ut_rohrmast_ausleger",
		"ut_rohrsattel_container",
		"ut_rohrsattel_halb",
		"ut_abspannseile_satz",
		"ut_rohrleiter_aussen",
		"ut_rohrkonsole_werkzeug",
		"ut_rohrpoller_gruppe",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_rohrstrebe_lang":
			_strebe_lang(k)
		"ut_rohrstrebe_kreuz":
			_strebe_kreuz(k)
		"ut_rohrbogen_knoten":
			_bogen_knoten(k)
		"ut_knotenplatte":
			_knotenplatte(k)
		"ut_rohrring_rumpf":
			_rumpfring(k)
		"ut_rohrkaefig_dach":
			_dachkaefig(k)
		"ut_rohrmast_ausleger":
			_mast(k)
		"ut_rohrsattel_container":
			_sattel(k, false)
		"ut_rohrsattel_halb":
			_sattel(k, true)
		"ut_abspannseile_satz":
			_abspannseile(k)
		"ut_rohrleiter_aussen":
			_leiter(k)
		"ut_rohrkonsole_werkzeug":
			_werkzeugkonsole(k)
		"ut_rohrpoller_gruppe":
			_poller(k)
		_:
			push_error("Unbekanntes Rohrgerüst: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstoffe und Grundkörper
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c == SEIL:
		k.mat(c, 0.64, 0.57)
	elif c in [GUMMI, SCHWARZ]:
		k.mat(c, 0.05, 0.81)
	elif c in [TAU, HOLZ]:
		k.mat(c, 0.02, 0.89)
	else:
		k.mat(c, 0.08, 0.72)


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase := 0.0,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n := 12,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color,
	n := 8
) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length(), c, n)


static func _steg(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	breite: float,
	tiefe: float,
	c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	_stoff(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(Vector3(breite, d.length(), tiefe))
	k.pop()


## Ringquerschnitt mit zwei Stirnflächen und echter Innenwand.
static func _huelse(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	aussen: float,
	innen: float,
	laenge: float,
	c: Color,
	n := 12
) -> void:
	var h := laenge * 0.5
	var profil := PackedVector2Array([
		Vector2(aussen, -h),
		Vector2(aussen, h),
		Vector2(innen, h),
		Vector2(innen, -h),
		Vector2(aussen, -h),
	])

	_stoff(k, c)
	k.push_dir(p, achse)
	k.lathe(profil, n, 35.0)
	k.pop()


static func _rohr(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color,
	n := 12
) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	_huelse(k, (a + b) * 0.5, d, r, r - 5.0, d.length(), c, n)


## Jeder Abschnitt bleibt ein eigener schneidbarer Rohrkörper.
static func _rohrzug(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 10
) -> void:
	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var d := (b - a).normalized()
		if i > 0:
			a -= d * 9.0
		if i < punkte.size() - 2:
			b += d * 9.0
		_rohr(k, a, b, r, c, n)


static func _leitung(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 7
) -> void:
	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var d := (b - a).normalized()
		if i > 0:
			a -= d * r * 0.65
		if i < punkte.size() - 2:
			b += d * r * 0.65
		_stab(k, a, b, r, c, n)


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	draht: float,
	c: Color,
	n := 16,
	m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _bolzen(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r := 10.0,
	c := STAHL
) -> void:
	var d := normal.normalized()
	_rad(k, p + d * 1.0, d, r * 1.38, 6.0, EISEN, 10)
	_rad(k, p + d * 6.0, d, r, 12.0, c, 6, 1.0)


static func _naht(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r := 5.0
) -> void:
	_stab(k, a, b, r, NAHT, 6)


static func _kragen(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	c := ROST,
	breite := 52.0
) -> void:
	_huelse(k, p, achse, r + 9.0, r - 2.0, breite, c, 12)
	_ring(k, p + achse.normalized() * (breite * 0.5 - 2.0),
		achse, r + 3.0, 5.0, NAHT, 12, 5)


static func _flicken(
	k: MeshKit,
	p: Vector3,
	mass: Vector2,
	c := ROST,
	winkel := -4.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_b(k, Vector3.ZERO, Vector3(mass.x, mass.y, 10), c, 1.5)
	var x := mass.x * 0.5 - 3.0
	var y := mass.y * 0.5 - 3.0
	_naht(k, Vector3(-x, -y, -4), Vector3(x, -y, -4), 4.0)
	_naht(k, Vector3(-x, y, -4), Vector3(-x, -y, -4), 4.0)
	_naht(k, Vector3(x, -y, -4), Vector3(x, y, -4), 4.0)
	k.pop()


## Warnblech mit einzeln aufgesetzten schrägen Markierungen.
static func _warnung(
	k: MeshKit,
	p: Vector3,
	breite: float,
	hoehe: float,
	zahl: int
) -> void:
	_b(k, p, Vector3(breite, hoehe, 10), GELB, 1.0)
	var schritt := breite / float(zahl)
	for i: int in zahl:
		var x := -breite * 0.5 + (float(i) + 0.5) * schritt
		_b(k, p + Vector3(x, 0, -5),
			Vector3(schritt * 0.40, hoehe * 0.83, 4),
			SCHWARZ, 0.0, Vector3(0, 0, -22))


## Geschlossene erhabene Buchstaben aus den Rechtecken der Kit-Schrift.
static func _schrift(
	k: MeshKit,
	p: Vector3,
	text: String,
	hoehe: float,
	c: Color
) -> void:
	var vorlage := MeshKit.new()
	vorlage.label(text, hoehe)
	var v: PackedVector3Array = vorlage.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, Vector3(0, 180, 0))
	for i: int in range(0, v.size() - 3, 4):
		var lo := v[i]
		var hi := v[i]
		for j: int in range(1, 4):
			lo = lo.min(v[i + j])
			hi = hi.max(v[i + j])
		_b(k, (lo + hi) * 0.5,
			Vector3(hi.x - lo.x, hi.y - lo.y, 3.0), c)
	k.pop()


static func _schild(
	k: MeshKit,
	p: Vector3,
	text: String,
	breite: float,
	hoehe: float
) -> void:
	_b(k, p, Vector3(breite, hoehe, 8), DUNKEL, 1.0)
	var h := minf(hoehe * 0.60, breite / maxf(1.0, text.length() * 0.91))
	_schrift(k, p + Vector3(0, 0, -4.5), text, h, CREME)


## Offenes Spannschloss mit zwei Zugstangen und Gegenmuttern.
static func _spanner(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c := STAHL
) -> void:
	var d := b - a
	var h := d.length() * 0.5

	k.push_dir((a + b) * 0.5, d)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 15, -h + 27, 0),
			Vector3(s * 15, h - 27, 0), 6.0, c, 7)
		_rad(k, Vector3(0, s * (h - 28), 0),
			HOCH, 21.0, 22.0, c, 8)
		_rad(k, Vector3(0, s * (h - 13), 0),
			HOCH, 13.0, 12.0, MESSING, 6)
		_stab(k, Vector3(0, s * (h - 35), 0),
			Vector3(0, s * h, 0), 7.0, EISEN, 8)

	k.pop()


static func _spannseil(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r := 5.0
) -> void:
	var d := (b - a).normalized()
	var p := a.lerp(b, 0.36)
	var h := minf(105.0, a.distance_to(b) * 0.22)
	var u := p - d * h
	var v := p + d * h
	_stab(k, a, u + d * 7.0, r, SEIL, 7)
	_spanner(k, u, v)
	_stab(k, v - d * 7.0, b, r, SEIL, 7)


# ---------------------------------------------------------------------------
# Gerade Leiterstrebe
# ---------------------------------------------------------------------------

static func _strebe_lang(k: MeshKit) -> void:
	for y: float in [85.0, 315.0]:
		_rohr(k, Vector3(-1970, y, 0),
			Vector3(1970, y, 0), 55, LACK, 16)

		for s: float in [-1.0, 1.0]:
			_kragen(k, Vector3(s * 1910, y, 0),
				RECHTS, 55, BRAUN, 65)

	for i: int in range(-3, 4):
		var x := float(i) * 500.0
		var c := BRAUN if i == 2 else OCKER
		_rohr(k, Vector3(x, 122, 0),
			Vector3(x, 278, 0), 32, c, 10)
		_ring(k, Vector3(x, 133, 0), HOCH,
			30, 5, NAHT, 10, 5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1977, 200, 0),
			Vector3(22, 400, 400), GRUND, 4)
		_b(k, Vector3(s * 1962, 200, 0),
			Vector3(14, 350, 240), LACK, 2)

		for y: float in [38.0, 362.0]:
			for z: float in [-155.0, 155.0]:
				_bolzen(k, Vector3(s * 1988, y, z),
					RECHTS * s, 14)

		for y: float in [85.0, 315.0]:
			_ring(k, Vector3(s * 1957, y, 0),
				RECHTS, 54, 6, NAHT, 14, 5)

	for x: float in [-1180.0, 835.0]:
		_kragen(k, Vector3(x, 315, 0),
			RECHTS, 55, ROST, 70)
		_b(k, Vector3(x, 315, -65),
			Vector3(62, 92, 14), BRAUN, 2)
		for y: float in [290.0, 340.0]:
			_bolzen(k, Vector3(x, y, -72), VORN, 8)

	_b(k, Vector3(-250, 200, -34),
		Vector3(520, 132, 12), BRAUN, 2)
	_schild(k, Vector3(-250, 215, -42), "HBS-60", 258, 58)
	_warnung(k, Vector3(-250, 158, -42), 465, 34, 9)


# ---------------------------------------------------------------------------
# Kreuzrahmen mit versetzten Diagonalen
# ---------------------------------------------------------------------------

static func _strebe_kreuz(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_rohr(k, Vector3(s * 945, 38, 0),
			Vector3(s * 945, 1962, 0), 55, LACK, 12)
		_rohr(k, Vector3(-965, 1000 + s * 945, 0),
			Vector3(965, 1000 + s * 945, 0), 55, BRAUN, 12)

		for t: float in [-1.0, 1.0]:
			var p := Vector3(s * 869, 1000 + t * 869, 0)

			_b(k, p + Vector3(0, 0, -65),
				Vector3(262, 262, 28), GRUND, 5)
			_b(k, p + Vector3(0, 0, 65),
				Vector3(250, 250, 28), BRAUN, 4)

			for u: float in [-1.0, 1.0]:
				_bolzen(k, p + Vector3(u * 85, 0, -79),
					VORN, 12)
				_bolzen(k, p + Vector3(0, u * 85, 79),
					HINTEN, 12)

			_naht(k, p + Vector3(-110, -115, -77),
				p + Vector3(110, -115, -77))

	_rohr(k, Vector3(-913, 87, -101),
		Vector3(913, 1913, -101), 45, LACK, 12)

	_rohrzug(k, PackedVector3Array([
		Vector3(-913, 1913, 101),
		Vector3(-225, 1220, 101),
		Vector3(45, 942, 105),
		Vector3(913, 87, 101),
	]), 45, BRAUN, 12)

	var axe := Vector3(1, 1, 0).normalized()
	_kragen(k, Vector3(-320, 680, -101),
		axe, 45, ROST, 250)

	_huelse(k, Vector3(0, 1000, -101),
		axe, 49, 42, 105, EISEN, 12)
	_b(k, Vector3(0, 1000, 0),
		Vector3(120, 120, 135), DUNKEL, 5)

	_b(k, Vector3(945, 1470, 88),
		Vector3(110, 285, 124), BRAUN, 3)
	_flicken(k, Vector3(945, 1470, 21),
		Vector2(88, 174), ROST, -2)

	_warnung(k, Vector3(-945, 1000, -58), 94, 250, 3)


# ---------------------------------------------------------------------------
# Vorgefertigter Rohrbogen mit Knotenblech
# ---------------------------------------------------------------------------

static func _bogen_knoten(k: MeshKit) -> void:
	var mitte := Vector3(-740, 60, 0)
	var punkte := PackedVector3Array()

	for i: int in 13:
		var a := PI * 0.5 * float(i) / 12.0
		punkte.push_back(mitte + Vector3(cos(a), sin(a), 0) * 1480.0)

	_rohrzug(k, punkte, 60, LACK, 14)

	for i: int in [2, 5, 8, 11]:
		var a := PI * 0.5 * float(i) / 12.0
		_kragen(k, punkte[i], Vector3(-sin(a), cos(a), 0),
			60, ROST if i == 5 else BRAUN, 58)

	_rohr(k, Vector3(-740, 45, 0),
		Vector3(755, 45, 0), 45, BRAUN)
	_rohr(k, Vector3(-755, 45, 0),
		Vector3(-755, 1555, 0), 45, GRUND)

	# Eckblech aus drei abgestuften, ineinandergreifenden Segmenten.
	_b(k, Vector3(-530, 130, -53),
		Vector3(530, 245, 24), LACK, 3)
	_b(k, Vector3(-613, 308, -52),
		Vector3(360, 134, 26), ROST, 2)
	_b(k, Vector3(-700, 424, -51),
		Vector3(180, 116, 28), GRUND, 2)

	_naht(k, Vector3(-772, 249, -65),
		Vector3(-440, 249, -65), 6)
	_naht(k, Vector3(-772, 371, -65),
		Vector3(-620, 371, -65), 6)

	for x: float in [-735.0, -545.0, -350.0]:
		_bolzen(k, Vector3(x, 87, -65), VORN, 14)

	for y: float in [230.0, 400.0]:
		_bolzen(k, Vector3(-735, y, -65), VORN, 14)

	_rohr(k, Vector3(-610, 190, 32),
		punkte[4] + Vector3(0, 0, 20), 38, OCKER)
	_rohr(k, Vector3(-680, 330, 32),
		punkte[8] + Vector3(0, 0, 20), 38, BRAUN)

	_b(k, Vector3(717, 28, 0),
		Vector3(166, 56, 300), GRUND, 3)
	_b(k, Vector3(-772, 1505, 0),
		Vector3(56, 190, 300), GRUND, 3)

	for z: float in [-105.0, 105.0]:
		_bolzen(k, Vector3(680, 56, z), HOCH, 11)
		_bolzen(k, Vector3(-744, 1460, z), RECHTS, 11)

	_schild(k, Vector3(-545, 171, -68), "TKM-90", 205, 48)


# ---------------------------------------------------------------------------
# Flache Knotenplatte
# ---------------------------------------------------------------------------

static func _knotenplatte(k: MeshKit) -> void:
	_b(k, Vector3(0, 300, 41),
		Vector3(600, 600, 18), BRAUN, 5)

	_rad(k, Vector3(0, 300, 25), HINTEN,
		231, 22, LACK, 24, 3)
	_huelse(k, Vector3(0, 300, 11),
		HINTEN, 197, 161, 18, EISEN, 24)

	for i: int in 12:
		var a := PI * 2.0 * float(i) / 12.0
		var p := Vector3(cos(a) * 178, 300 + sin(a) * 178, 2)
		_bolzen(k, p, VORN, 11, MESSING if i == 4 else STAHL)

	for i: int in 3:
		var a := PI * 2.0 * float(i) / 3.0 + PI * 0.5
		var d := Vector3(cos(a), sin(a), 0)
		var p := Vector3(0, 300, 0) + d * 86.0

		_rohr(k, p + Vector3(0, 0, 22),
			p + Vector3(0, 0, -50), 43,
			ROST if i == 1 else LACK, 16)
		_ring(k, p + Vector3(0, 0, 12),
			HINTEN, 44, 6, NAHT, 16, 5)
		_huelse(k, p + Vector3(0, 0, -36),
			HINTEN, 48, 41, 20, STAHL, 16)

	for x: float in [-255.0, 255.0]:
		for y: float in [45.0, 555.0]:
			_bolzen(k, Vector3(x, y, 32), VORN, 14)

	_flicken(k, Vector3(-194, 530, 29),
		Vector2(134, 60), GRUND, -7)
	_schild(k, Vector3(135, 47, 29), "HBS-3", 164, 47)


# ---------------------------------------------------------------------------
# Rumpfring mit freiem Durchlass
# ---------------------------------------------------------------------------

static func _rumpfring(k: MeshKit) -> void:
	var o := Vector3(0, 1500, 0)
	var n := 24

	for i: int in n:
		var a := PI * 2.0 * float(i) / float(n)
		var b := PI * 2.0 * float(i + 1) / float(n)
		var u := Vector3(cos(a), sin(a), 0)
		var v := Vector3(cos(b), sin(b), 0)
		var p := o + u * 1436.0
		var q := o + v * 1436.0
		var d := (q - p).normalized()

		var farbe := LACK
		if i in [3, 4, 17]:
			farbe = ROST
		elif i % 4 == 0:
			farbe = BRAUN

		_rohr(k, p - d * 10, q + d * 10, 56, farbe, 10)

		if i % 3 == 0:
			var tangente := Vector3(-u.y, u.x, 0)
			var winkel := rad_to_deg(a)

			# Die acht Speichen enden vor dem freien Radius 1200.
			_rohr(k, o + u * 1205,
				o + u * 1418, 42, BRAUN, 10)

			_huelse(k, o + u * 1234, u,
				49, 39, 43, STAHL, 10)

			_b(k, o + u * 1440,
				Vector3(120, 157, 400), GRUND, 3,
				Vector3(0, 0, winkel))

			_b(k, o + u * 1370 + Vector3(0, 0, -160),
				Vector3(145, 132, 18), LACK, 2,
				Vector3(0, 0, winkel))

			for s: float in [-1.0, 1.0]:
				var loch := o + u * 1340 + tangente * s * 41
				_bolzen(k, loch + Vector3(0, 0, -169),
					VORN, 10)

			_ring(k, o + u * 1387, u,
				41, 6, NAHT, 10, 5)

		elif i % 3 == 1:
			_kragen(k, p, Vector3(-u.y, u.x, 0), 56,
				ROST if i == 16 else EISEN, 54)


# ---------------------------------------------------------------------------
# Dachkäfig
# ---------------------------------------------------------------------------

static func _dachkaefig(k: MeshKit) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * 1420.0
			var z := sz * 1220.0

			_b(k, Vector3(x, 9, z),
				Vector3(160, 18, 160), GRUND, 3)
			_rohr(k, Vector3(x, 10, z),
				Vector3(x, 437, z), 48, LACK)
			_ring(k, Vector3(x, 19, z), HOCH,
				48, 6, NAHT, 12, 5)

			for a: float in [-1.0, 1.0]:
				_bolzen(k, Vector3(x + a * 55, 18, z + a * 51),
					HOCH, 9)

			_rohr(k, Vector3(x, 235, z),
				Vector3(x - sx * 218, 430, z),
				30, BRAUN, 10)

		_rohr(k, Vector3(sx * 1420, 440, -1250),
			Vector3(sx * 1420, 440, 1250), 50, BRAUN)

	for sz: float in [-1.0, 1.0]:
		_rohr(k, Vector3(-1450, 440, sz * 1220),
			Vector3(1450, 440, sz * 1220), 50, LACK)

	for x: float in [-710.0, 0.0, 710.0]:
		_rohr(k, Vector3(x, 442, -1200),
			Vector3(x, 442, 1200), 37,
			ROST if x == 710.0 else OCKER)

		for z: float in [-1165.0, 1165.0]:
			_kragen(k, Vector3(x, 442, z),
				HINTEN, 37, BRAUN, 45)

	# Ein nachträglich eingesetztes Gitterfeld.
	for i: int in 9:
		var x := -1370.0 + float(i) * 77.0
		_stab(k, Vector3(x, 478, -1210),
			Vector3(x, 478, 1210), 8, EISEN, 6)

	for i: int in 20:
		var z := -1140.0 + float(i) * 120.0
		_stab(k, Vector3(-1410, 488, z),
			Vector3(-700, 488, z), 7, STAHL, 6)

	_b(k, Vector3(0, 480, 0),
		Vector3(190, 26, 160), GRUND, 3)
	_ring(k, Vector3(0, 540, 0), HINTEN,
		47, 13, STAHL, 18, 7)
	_b(k, Vector3(0, 505, 0),
		Vector3(105, 50, 34), BRAUN, 3)

	for x: float in [-1060.0, 1060.0]:
		_warnung(k, Vector3(x, 440, -1271), 335, 65, 6)

	_schild(k, Vector3(0, 440, -1271), "VEKTRA", 245, 62)


# ---------------------------------------------------------------------------
# Dreiecksmast mit Rollenbock und Federhaken
# ---------------------------------------------------------------------------

static func _mast(k: MeshKit) -> void:
	var fuss: Array[Vector3] = [
		Vector3(-257, 0, 208),
		Vector3(257, 0, 208),
		Vector3(0, 0, -227),
	]

	_b(k, Vector3(0, 12, 0),
		Vector3(800, 24, 800), BRAUN, 4)

	for x: float in [-342.0, 342.0]:
		for z: float in [-342.0, 342.0]:
			_bolzen(k, Vector3(x, 24, z), HOCH, 16)

	for i: int in 3:
		var p := fuss[i]
		_rad(k, p + HOCH * 31, HOCH,
			82, 26, GRUND, 12, 2)
		_rohr(k, p + HOCH * 33, p + HOCH * 2890,
			43, LACK if i != 1 else BRAUN, 12)
		_ring(k, p + HOCH * 45, HOCH, 43, 6, NAHT, 12, 5)

		_b(k, p + HOCH * 105,
			Vector3(135, 155, 14), GRUND, 2)

		for y: float in [425.0, 1630.0, 2810.0]:
			_kragen(k, p + HOCH * y, HOCH, 43,
				ROST if i == 1 else EISEN, 42)

	for j: int in 3:
		var a := fuss[j]
		var b := fuss[(j + 1) % 3]

		for i: int in 7:
			var y := 100.0 + float(i) * 390.0
			var p := a if i % 2 == 0 else b
			var q := b if i % 2 == 0 else a
			_rohr(k, p + HOCH * y,
				q + HOCH * (y + 390.0), 30,
				ROST if i == 4 and j == 0 else OCKER, 8)

		for y: float in [100.0, 1270.0, 2830.0]:
			_rohr(k, a + HOCH * y, b + HOCH * y,
				30, BRAUN, 8)

	# Rollenbock am Mastkopf.
	_b(k, Vector3(0, 2880, 0),
		Vector3(620, 36, 580), GRUND, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 66, 3012, -125),
			Vector3(18, 266, 260), LACK, 4)
		_rad(k, Vector3(s * 82, 3050, -125),
			RECHTS, 31, 32, STAHL, 8, 2)

	_rad(k, Vector3(0, 3050, -125),
		RECHTS, 125, 102, EISEN, 20, 4)
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 49, 3050, -125),
			RECHTS, 150, 16, BRAUN, 20, 2)
	_rad(k, Vector3(0, 3050, -125),
		RECHTS, 20, 205, MESSING, 10)

	var umlauf := PackedVector3Array()
	umlauf.push_back(Vector3(0, 2090, -260))
	for i: int in 11:
		var a := PI * float(i) / 10.0
		umlauf.push_back(Vector3(0, 3050 + sin(a) * 132,
			-125 - cos(a) * 132))
	umlauf.push_back(Vector3(0, 2890, 7))
	_leitung(k, umlauf, 9, SEIL, 7)

	_rad(k, Vector3(0, 2090, -260), HOCH,
		24, 66, MESSING, 10)
	_leitung(k, PackedVector3Array([
		Vector3(0, 2065, -260),
		Vector3(-44, 2010, -260),
		Vector3(-43, 1940, -260),
		Vector3(0, 1915, -260),
		Vector3(50, 1945, -260),
		Vector3(55, 1990, -260),
	]), 16, STAHL, 9)
	_stab(k, Vector3(-9, 2050, -260),
		Vector3(53, 1982, -260), 6, GELB)

	for s: float in [-1.0, 1.0]:
		var unten := Vector3(s * 353, 46, -341)
		var oben := Vector3(s * 245, 2670, 192)

		_b(k, unten, Vector3(65, 66, 46), GRUND, 3)
		_ring(k, unten + HOCH * 30, HINTEN,
			23, 8, STAHL, 12, 6)
		_spannseil(k, unten + HOCH * 49, oben, 6)
		_kragen(k, Vector3(s * 257, 2670, 208),
			HOCH, 43, ROST, 50)

	_warnung(k, Vector3(0, 2880, -293), 440, 33, 9)


# ---------------------------------------------------------------------------
# Sattelstützen und Zurrbügel
# ---------------------------------------------------------------------------

static func _sattelstuetze(
	k: MeshKit,
	x: float,
	alt: bool
) -> void:
	var farbe := ROST if alt else LACK

	_rohrzug(k, PackedVector3Array([
		Vector3(x, 510, -1335),
		Vector3(x, 328, -1335),
		Vector3(x, 204, -1210),
		Vector3(x, 154, -1040),
		Vector3(x, 154, 1040),
		Vector3(x, 204, 1210),
		Vector3(x, 328, 1335),
		Vector3(x, 510, 1335),
	]), 48, farbe, 10)

	for s: float in [-1.0, 1.0]:
		var z := s * 1125.0
		_b(k, Vector3(x, 203, z),
			Vector3(198, 22, 277), BRAUN, 2)
		_b(k, Vector3(x, 224, z),
			Vector3(174, 28, 260), GUMMI, 3)
		_b(k, Vector3(x, 135, z),
			Vector3(14, 148, 220), GRUND, 2)
		_naht(k, Vector3(x - 5, 195, z - 92),
			Vector3(x - 5, 195, z + 92), 6)

		for dx: float in [-65.0, 65.0]:
			_bolzen(k, Vector3(x + dx, 214, z + s * 108),
				HOCH, 9)


static func _zurrbuegel(
	k: MeshKit,
	x: float,
	s: float,
	alt: bool
) -> void:
	var z := s * 1340.0
	var farbe := BRAUN if alt else LACK
	var knick := 28.0 if alt else 0.0

	_rohrzug(k, PackedVector3Array([
		Vector3(x - 210, 178, s * 1125),
		Vector3(x - 210, 355, z),
		Vector3(x - 210 + knick, 675, z),
		Vector3(x - 135, 760, z),
		Vector3(x + 135, 760, z),
		Vector3(x + 210, 675, z),
		Vector3(x + 210, 355, z),
		Vector3(x + 210, 178, s * 1125),
	]), 40, farbe, 10)

	for dx: float in [-210.0, 210.0]:
		_b(k, Vector3(x + dx, 170, s * 1125),
			Vector3(105, 160, 130), GRUND, 2)
		_rad(k, Vector3(x + dx, 222, s * 1185),
			HINTEN, 22, 55, MESSING, 10)

	_spannseil(k, Vector3(x - 205, 381, z),
		Vector3(x + 205, 635, z), 6)

	_b(k, Vector3(x, 729, z - s * 12),
		Vector3(260, 74, 26), BRAUN, 3)

	if s < 0.0:
		_warnung(k, Vector3(x, 730, z - 27),
			243, 57, 5)


static func _sattel(k: MeshKit, halb: bool) -> void:
	var h := 1500.0 if halb else 3000.0
	var anzahl := 2 if halb else 4

	for s: float in [-1.0, 1.0]:
		var z := s * 1125.0

		_rohr(k, Vector3(-h + 15, 105, z),
			Vector3(h - 15, 105, z), 59, BRAUN, 14)

		for sx: float in [-1.0, 1.0]:
			_b(k, Vector3(sx * (h - 12), 109, z),
				Vector3(24, 218, 245), GRUND, 3)

			_kragen(k, Vector3(sx * (h - 117), 105, z),
				RECHTS, 59, ROST, 75)

			var x := sx * (h - 127)
			_b(k, Vector3(x, 265, s * 1308),
				Vector3(245, 240, 74), LACK, 3)

			# Führungsschräge der Containerkante.
			_b(k, Vector3(x, 394, s * 1336),
				Vector3(228, 166, 24), OCKER, 2,
				Vector3(-s * 24.0, 0, 0))

			_b(k, Vector3(x, 169, s * 1225),
				Vector3(200, 80, 196), BRAUN, 3)

			_rad(k, Vector3(x, 286, s * 1350),
				HINTEN, 28, 100, MESSING, 10)

			if s < 0.0:
				_warnung(k, Vector3(x, 365, -1357),
					202, 48, 4)

	for i: int in anzahl:
		var x := lerpf(-h + 410, h - 410,
			float(i) / float(anzahl - 1))

		_sattelstuetze(k, x, i == 1)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 25, s * 1125),
				Vector3(250, 50, 245), GRUND, 3)

		var seite := -1.0 if i % 2 == 0 else 1.0
		_zurrbuegel(k, x, seite, i == 1)

		if halb:
			var z := -seite * 1285
			_rad(k, Vector3(x, 270, z), RECHTS,
				38, 140, EISEN, 10)
			_stab(k, Vector3(x, 270, z),
				Vector3(x + 171, 408, z), 13, STAHL)
			_stab(k, Vector3(x + 145, 387, z),
				Vector3(x + 221, 448, z), 19, GUMMI)

	var schild_x := 0.0 if halb else -h + 920.0
	_b(k, Vector3(schild_x, 105, -1188),
		Vector3(350, 91, 16), GRUND, 2)
	_schild(k, Vector3(schild_x, 105, -1198),
		"TKM-10" if halb else "TKM-20", 295, 64)


# ---------------------------------------------------------------------------
# Abspannseile
# ---------------------------------------------------------------------------

static func _seilanker(
	k: MeshKit,
	p: Vector3,
	richtung: Vector3,
	c: Color
) -> Vector3:
	_b(k, p, Vector3(160, 154, 20), c, 3)

	var d := richtung.normalized()
	var mitte := p + d * 29.0 + VORN * 48.0

	_b(k, p + d * 17.0 + VORN * 26.0,
		Vector3(61, 58, 50), EISEN, 3)
	_ring(k, mitte, HINTEN, 29, 10, STAHL, 12, 6)

	for s: float in [-1.0, 1.0]:
		_bolzen(k, p + Vector3(s * 56, -s * 50, -10),
			VORN, 9)

	return mitte + d * 26.0


static func _abspannseile(k: MeshKit) -> void:
	# Zwei schmale Montageschienen verbinden die acht Anschlaglaschen.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 920, 750, 91),
			Vector3(160, 1500, 18), BRAUN, 3)

		for y: float in [95.0, 510.0, 990.0, 1405.0]:
			_b(k, Vector3(s * 920, y, 65),
				Vector3(112, 128, 40), GRUND, 2)

	for i: int in 4:
		var ya: float = [95.0, 510.0, 990.0, 1405.0][i]
		var yb: float = [990.0, 1405.0, 95.0, 510.0][i]
		var z := 43.0 - float(i) * 25.0

		var a := Vector3(-920, ya, z)
		var b := Vector3(920, yb, z)

		for p: Vector3 in [a, b]:
			_b(k, Vector3(p.x, p.y, (p.z + 78.0) * 0.5),
				Vector3(88, 90, 88.0 - p.z), EISEN, 2)

		var start := _seilanker(k, a, b - a,
			ROST if i == 2 else LACK)
		var ende := _seilanker(k, b, a - b, BRAUN)

		if i == 3:
			var knick := start.lerp(ende, 0.35) + Vector3(0, -85, 0)
			_spannseil(k, start, knick, 6)
			var punkte := PackedVector3Array()
			for j: int in 10:
				var t := float(j) / 9.0
				var p := knick.lerp(ende, t)
				p.y -= sin(t * PI) * 92.0
				p.z -= sin(t * PI) * 14.0
				punkte.push_back(p)
			_leitung(k, punkte, 6, SEIL, 7)
		else:
			_spannseil(k, start, ende, 6)

	_schild(k, Vector3(-920, 750, 80), "HBS", 128, 56)


# ---------------------------------------------------------------------------
# Außenleiter
# ---------------------------------------------------------------------------

static func _leiter(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 207.0
		var punkte := PackedVector3Array([
			Vector3(x, 0, -20),
			Vector3(x, 940, -20),
			Vector3(x - (10.0 if s > 0 else 0.0), 1170, -17),
			Vector3(x, 1440, -20),
			Vector3(x, 2400, -20),
		])
		_rohrzug(k, punkte, 33, LACK, 12)

		_rad(k, Vector3(x, 2394, -20), HOCH,
			35, 12, GUMMI, 12)

		for y: float in [160.0, 1190.0, 2200.0]:
			_b(k, Vector3(x, y, 42),
				Vector3(60, 88, 104), BRAUN, 2)
			_b(k, Vector3(x, y, 92),
				Vector3(86, 145, 16), GRUND, 2)
			_kragen(k, Vector3(x, y, -20),
				HOCH, 33, ROST, 47)
			for dy: float in [-49.0, 49.0]:
				_bolzen(k, Vector3(x, y + dy, 84),
					VORN, 8)

	for i: int in 9:
		var y := 140.0 + float(i) * 260.0
		var c := STAHL if i == 4 else BRAUN
		_rohr(k, Vector3(-195, y, -26),
			Vector3(195, y, -26), 30, c, 10)

		if i == 4:
			for s: float in [-1.0, 1.0]:
				_kragen(k, Vector3(s * 156, y, -26),
					RECHTS, 30, GRUND, 49)
		else:
			_stab(k, Vector3(-138, y + 26, -36),
				Vector3(138, y + 26, -36), 5, EISEN, 6)

	for y: float in [1910.0, 2325.0]:
		_rohrzug(k, PackedVector3Array([
			Vector3(-207, y, -20),
			Vector3(-211, y, -61),
			Vector3(-155, y, -70),
			Vector3(155, y, -70),
			Vector3(211, y, -61),
			Vector3(207, y, -20),
		]), 30, OCKER, 10)

	_b(k, Vector3(-207, 1650, -56),
		Vector3(67, 175, 12), ROST, 2)
	_warnung(k, Vector3(-207, 1650, -64), 57, 142, 2)


# ---------------------------------------------------------------------------
# Werkzeugkonsole
# ---------------------------------------------------------------------------

static func _werkzeugkonsole(k: MeshKit) -> void:
	for x: float in [-540.0, 540.0]:
		_b(k, Vector3(x, 400, 240),
			Vector3(120, 800, 20), GRUND, 3)

		_rohr(k, Vector3(x, 70, 224),
			Vector3(x, 70, -191), 39, BRAUN)
		_rohr(k, Vector3(x, 688, 224),
			Vector3(x, 70, -179), 32, LACK)

		for y: float in [60.0, 740.0]:
			for dx: float in [-33.0, 33.0]:
				_bolzen(k, Vector3(x + dx, y, 230),
					VORN, 10)

	_rohr(k, Vector3(-575, 78, -190),
		Vector3(575, 78, -190), 42, LACK, 14)
	_rohr(k, Vector3(-570, 638, 202),
		Vector3(570, 638, 202), 39, BRAUN, 12)

	_b(k, Vector3(0, 109, 13),
		Vector3(1130, 16, 419), ROST, 2)
	_b(k, Vector3(0, 131, -195),
		Vector3(1130, 62, 14), GRUND, 2)
	_b(k, Vector3(0, 421, 211),
		Vector3(1090, 454, 16), LACK, 2)

	_flicken(k, Vector3(407, 551, 201),
		Vector2(164, 105), BRAUN, 6)

	# Drei einzeln angeschweißte Werkzeugtaschen.
	for x: float in [-405.0, -175.0, 62.0]:
		_b(k, Vector3(x, 388, 164),
			Vector3(129, 36, 86), EISEN, 2)
		_b(k, Vector3(x, 425, 123),
			Vector3(130, 95, 14), BRAUN, 2)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(x + s * 58, 426, 162),
				Vector3(14, 92, 84), GRUND, 1)
			_bolzen(k, Vector3(x + s * 42, 423, 116),
				VORN, 7)

		_naht(k, Vector3(x - 55, 375, 203),
			Vector3(x + 55, 375, 203), 5)

	# Maulschlüssel.
	_b(k, Vector3(-405, 458, 159),
		Vector3(36, 352, 19), STAHL, 4)
	_huelse(k, Vector3(-405, 289, 159),
		HINTEN, 41, 24, 22, STAHL, 12)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(-405, 609, 159),
			Vector3(-405 + s * 38, 641, 159), 17, STAHL)
		_stab(k, Vector3(-405 + s * 38, 634, 159),
			Vector3(-405 + s * 38, 686, 159), 15, STAHL)

	# Zange mit versetzten Schenkeln.
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(-175 + s * 45, 258, 157 + s * 7),
			Vector3(-175 - s * 9, 511, 157 + s * 7),
			13, EISEN)
		_stab(k, Vector3(-175 + s * 45, 258, 157 + s * 7),
			Vector3(-175 + s * 18, 386, 157 + s * 7),
			18, ROT)
		_stab(k, Vector3(-175, 486, 157 + s * 7),
			Vector3(-175 + s * 24, 572, 157 + s * 7),
			15, STAHL)

	_rad(k, Vector3(-175, 481, 157),
		HINTEN, 25, 50, MESSING, 10)

	# Hammer mit Holzstiel und nachträglicher Griffwicklung.
	_stab(k, Vector3(62, 245, 163),
		Vector3(62, 598, 163), 21, HOLZ, 10)
	_b(k, Vector3(62, 604, 163),
		Vector3(182, 63, 64), EISEN, 8)
	_b(k, Vector3(146, 604, 163),
		Vector3(27, 70, 72), STAHL, 4)
	_rad(k, Vector3(62, 292, 163), HOCH,
		24, 98, GUMMI, 10)

	# Ölkanne auf dem unteren Blech.
	_rad(k, Vector3(285, 201, -40), HOCH,
		83, 174, ROT, 16, 4)
	_rad(k, Vector3(285, 289, -40), HOCH,
		86, 16, EISEN, 16, 2)
	_rad(k, Vector3(285, 311, -40), HOCH,
		31, 37, MESSING, 10)
	_leitung(k, PackedVector3Array([
		Vector3(285, 327, -40),
		Vector3(283, 375, -40),
		Vector3(239, 430, -40),
		Vector3(178, 444, -40),
	]), 10, MESSING)

	_leitung(k, PackedVector3Array([
		Vector3(351, 247, -40),
		Vector3(394, 257, -40),
		Vector3(400, 168, -40),
		Vector3(349, 161, -40),
	]), 11, EISEN)

	# Schlauchbügel und drei Windungen.
	_b(k, Vector3(403, 440, 151),
		Vector3(64, 62, 127), BRAUN, 3)
	_stab(k, Vector3(403, 423, 130),
		Vector3(403, 423, -166), 17, STAHL)
	_stab(k, Vector3(403, 414, -166),
		Vector3(403, 489, -166), 17, STAHL)

	for i: int in 3:
		_ring(k, Vector3(403, 331, 50 - i * 32),
			HINTEN, 103, 14, GUMMI, 18, 6)

	_leitung(k, PackedVector3Array([
		Vector3(502, 331, -14),
		Vector3(507, 253, -62),
		Vector3(481, 155, -134),
		Vector3(435, 145, -181),
	]), 13, GUMMI)
	_rad(k, Vector3(435, 145, -181),
		RECHTS, 18, 53, MESSING, 8)

	_warnung(k, Vector3(-338, 132, -204), 370, 43, 7)
	_schild(k, Vector3(90, 132, -204), "OSTRAVA", 294, 45)


# ---------------------------------------------------------------------------
# Rohrpoller mit Tauwerk
# ---------------------------------------------------------------------------

static func _poller(k: MeshKit) -> void:
	_b(k, Vector3(0, 13, 0),
		Vector3(1200, 26, 800), BRAUN, 5)

	for x: float in [-550.0, 0.0, 550.0]:
		for z: float in [-352.0, 352.0]:
			_bolzen(k, Vector3(x, 26, z), HOCH, 15)

	var ort: Array[Vector3] = [
		Vector3(-384, 0, -113),
		Vector3(0, 0, 143),
		Vector3(384, 0, -113),
	]

	for i: int in 3:
		var p := ort[i]
		var c := LACK if i == 0 else BRAUN
		if i == 2:
			c = ROST

		_rad(k, p + HOCH * 37, HOCH,
			127, 34, GRUND, 16, 3)

		_rohr(k, p + HOCH * 42,
			p + HOCH * 474, 60, c, 16)

		_ring(k, p + HOCH * 54, HOCH,
			61, 8, NAHT, 16, 6)

		_huelse(k, p + HOCH * 104,
			HOCH, 76, 57, 99, EISEN, 16)

		_rad(k, p + HOCH * 462, HOCH,
			90, 32, c, 16, 3)
		_rad(k, p + HOCH * 485, HOCH,
			105, 30, EISEN, 16, 4)

		for j: int in 4:
			var a := PI * 0.5 * float(j)
			var d := Vector3(cos(a), 0, sin(a))
			_bolzen(k, p + d * 99 + HOCH * 54,
				HOCH, 10)

		# Verstärkungsrippen am Fuß.
		for s: float in [-1.0, 1.0]:
			_b(k, p + Vector3(s * 82, 100, 0),
				Vector3(65, 94, 14), GRUND, 2)
			_naht(k, p + Vector3(s * 62, 57, -6),
				p + Vector3(s * 111, 57, -6), 5)

		# Unterschiedlich lange Rostnasen unter dem oberen Kragen.
		for j: int in 3:
			var x := -21.0 + float(j) * 18.0
			var h := 48.0 + float((i * 3 + j * 7) % 5) * 15.0
			var z := -sqrt(3600.0 - x * x)
			_b(k, p + Vector3(x, 451 - h * 0.5, z),
				Vector3(8 + j * 2, h, 6), ROST)

	# Tauwicklungen sind getrennte, geschlossene Körper.
	for i: int in 4:
		_ring(k, ort[0] + HOCH * (170 + i * 27),
			HOCH, 70, 15, TAU, 18, 7)

	for i: int in 2:
		_ring(k, ort[1] + HOCH * (167 + i * 28),
			HOCH, 70, 15, TAU, 18, 7)

	_leitung(k, PackedVector3Array([
		Vector3(-384, 251, -183),
		Vector3(-303, 221, -183),
		Vector3(-210, 161, -156),
		Vector3(-114, 138, -76),
		Vector3(-76, 153, 43),
		Vector3(-68, 173, 143),
	]), 14, TAU, 8)

	_leitung(k, PackedVector3Array([
		Vector3(55, 190, 184),
		Vector3(111, 132, 237),
		Vector3(159, 57, 265),
		Vector3(244, 39, 262),
		Vector3(311, 39, 216),
		Vector3(368, 39, 246),
	]), 14, TAU, 8)

	for i: int in 5:
		var a := float(i - 2)
		_stab(k, Vector3(357, 39, 240),
			Vector3(408 + i * 5, 34 + absf(a) * 3, 260 + a * 12),
			4.0, TAU, 6)

	_flicken(k, Vector3(195, 13, -397),
		Vector2(175, 21), ROST, 0.0)

extends RefCounted

## Zurr- und Anschlagtechnik für kleine Arbeitsboote.
## Baumaße in Millimetern, Ausgabe in Metern.
## Ursprung Mitte Standfläche. Containerlänge entlang X.
## Der gespannte Quergurt liegt in seiner lokalen XY-Ebene.
## Beim Einbau um 90 Grad um Y drehen, damit er quer zum Container läuft.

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
const KLEBER := Color("b6ac8b")
const GURT := Color("bb7334")
const GURTALT := Color("89502c")
const GURTRAND := Color("d49b50")
const FASER := Color("d4b88b")
const KETTE := Color("687174")
const OEL := Color("39332d")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_zurrgurt_quer",
		"ut_zurrgurt_lose",
		"ut_zurrkette_spanner",
		"ut_containerwiege",
		"ut_containerwiege_halb",
		"ut_schlepphaken",
		"ut_kettenzug",
		"ut_anschlagpunkt_reihe",
		"ut_ladeboden_riffelblech",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_zurrgurt_quer":
			_zurrgurt_quer(k)
		"ut_zurrgurt_lose":
			_zurrgurt_lose(k)
		"ut_zurrkette_spanner":
			_zurrkette_spanner(k)
		"ut_containerwiege":
			_containerwiege(k)
		"ut_containerwiege_halb":
			_containerwiege_halb(k)
		"ut_schlepphaken":
			_schlepphaken(k)
		"ut_kettenzug":
			_kettenzug(k)
		"ut_anschlagpunkt_reihe":
			_anschlagpunkt_reihe(k)
		"ut_ladeboden_riffelblech":
			_ladeboden_riffelblech(k)
		_:
			push_error("Unbekanntes Zurrteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER, KETTE]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHWARZ, OEL]:
		k.mat(c, 0.04, 0.81)
	elif c in [GURT, GURTALT, GURTRAND, FASER]:
		k.mat(c, 0.02, 0.86)
	else:
		k.mat(c, 0.07, 0.73)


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
	if a.distance_squared_to(b) < 0.001:
		return

	_rad(k, (a + b) * 0.5, b - a, r, a.distance_to(b), c, n)


static func _holm(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	breite: float,
	tiefe: float,
	c: Color,
	fase := 0.0
) -> void:
	var d := b - a

	if d.length_squared() < 0.001:
		return

	_stoff(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(Vector3(breite, d.length(), tiefe), fase)
	k.pop()


static func _rohr(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	aussen: float,
	innen: float,
	lang: float,
	c: Color,
	n := 14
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
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	draht: float,
	c: Color,
	seg := 16,
	seiten := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, seg, seiten)
	k.pop()


static func _draht(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	seiten := 7
) -> void:
	_stoff(k, c)
	k.tube(punkte, r, seiten, true)


static func _blech(
	k: MeshKit,
	p: Vector3,
	umriss: PackedVector2Array,
	tiefe: float,
	c: Color,
	fase := 0.0,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(umriss, tiefe, fase)
	k.pop()


static func _schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r := 9.0,
	c: Color = STAHL
) -> void:
	var n := normal.normalized()

	_rad(k, p + n * 1.0, n, r * 1.36, 8.0, EISEN, 10)
	_rad(k, p + n * 5.0, n, r, 12.0, c, 6, 1.0)


static func _druck(
	k: MeshKit,
	p: Vector3,
	text: String,
	hoehe: float,
	tinte: Color = CREME,
	winkel := 0.0
) -> void:
	# label() liefert die Striche. Jeder Strich erhält eine Rückseite.
	var vorlage := MeshKit.new()
	vorlage.label(text, hoehe)

	var v: PackedVector3Array = vorlage.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, Vector3(0, 180, winkel))
	_stoff(k, tinte)

	for i: int in range(0, v.size(), 4):
		var a := v[i]
		var b := v[i + 2]
		var mitte := (a + b) * 0.5
		var mass := (b - a).abs()

		k.box(
			Vector3(mass.x * 0.97, mass.y, 3.0),
			0.0,
			mitte
		)

	k.pop()


static func _schild(
	k: MeshKit,
	p: Vector3,
	text: String,
	hoehe: float,
	grund: Color = SCHWARZ
) -> void:
	var breite := float(text.length() * 6 - 1) * hoehe / 7.0

	_b(k, p, Vector3(breite + 16, hoehe + 12, 9), grund, 1.5)
	_druck(k, p + Vector3(0, 0, -4.5), text, hoehe)


static func _warnband(
	k: MeshKit,
	p: Vector3,
	breite: float,
	hoehe: float,
	zahl: int
) -> void:
	_b(k, p, Vector3(breite, hoehe, 10), GELB, 1.0)

	var teil := breite / float(zahl)
	var schraeg := minf(teil * 0.28, hoehe * 0.58)

	for i: int in zahl:
		var x := -breite * 0.5 + float(i) * teil + 3.0

		_blech(
			k,
			p + Vector3(x, 0, -5),
			PackedVector2Array([
				Vector2(0, -hoehe * 0.46),
				Vector2(teil * 0.44, -hoehe * 0.46),
				Vector2(teil * 0.44 + schraeg, hoehe * 0.46),
				Vector2(schraeg, hoehe * 0.46),
			]),
			4.0, SCHWARZ
		)


static func _raupe(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r := 5.0
) -> void:
	var punkte := PackedVector3Array()
	var d := b - a
	var quer := MeshKit.basis_y(d).x

	for i: int in 10:
		var f := float(i) / 9.0
		punkte.push_back(a + d * f + quer * sin(float(i) * 2.7) * r * 0.34)

	_draht(k, punkte, r, NAHT, 6)


# ---------------------------------------------------------------------------
# Gewebeband, Ratschen und Kettenbeschläge
# ---------------------------------------------------------------------------

## Flaches Band in der XY-Ebene. Die Breite liegt entlang Z.
## Die abgesetzten Enden der einzelnen Bahnen überlappen sich.
static func _band(
	k: MeshKit,
	a: Vector2,
	b: Vector2,
	c: Color = GURT,
	breite := 50.0,
	dicke := 4.0,
	z := 0.0
) -> void:
	var d := b - a
	var lang := d.length()

	if lang < 0.01:
		return

	var mitte := (a + b) * 0.5

	_b(
		k,
		Vector3(mitte.x, mitte.y, z),
		Vector3(lang, dicke, breite),
		c,
		0.0,
		Vector3(0, 0, rad_to_deg(d.angle()))
	)


## Geschlossener Bogen aus einem vier Millimeter starken Gurtstreifen.
static func _bandbogen(
	k: MeshKit,
	mitte: Vector2,
	r: float,
	von: float,
	bis: float,
	c: Color = GURT,
	breite := 50.0,
	dicke := 4.0,
	z := 0.0,
	segmente := 8
) -> void:
	var p := PackedVector2Array()

	for i: int in segmente + 1:
		var a := deg_to_rad(lerpf(von, bis, float(i) / float(segmente)))
		p.push_back(Vector2.from_angle(a) * (r + dicke * 0.5))

	for i: int in range(segmente, -1, -1):
		var a := deg_to_rad(lerpf(von, bis, float(i) / float(segmente)))
		p.push_back(Vector2.from_angle(a) * (r - dicke * 0.5))

	_blech(k, Vector3(mitte.x, mitte.y, z), p, breite, c)


static func _saum(
	k: MeshKit,
	a: Vector2,
	b: Vector2
) -> void:
	var normal := (b - a).normalized().orthogonal()

	for z: float in [-21.0, 21.0]:
		_band(
			k, a + normal * 1.9, b + normal * 1.9,
			GURTRAND, 3.5, 1.6, z
		)


static func _fransen(
	k: MeshKit,
	p: Vector3,
	richtung: Vector3,
	lang := 32.0
) -> void:
	var d := richtung.normalized()
	var quer := Vector3(-d.y, d.x, 0)

	for i: int in 11:
		var z := -22.0 + float(i) * 4.4
		var a := p + Vector3(0, 0, z) - d * 6.0
		var f := 0.45 + 0.5 * absf(sin(float(i) * 3.73))
		var b := a + d * lang * f + quer * sin(float(i) * 2.1) * 3.0

		_stab(k, a, b, 1.3, FASER if i % 3 else GURTALT, 5)


## Einzelnes ovales Kettenglied. Seine lange Achse ist X.
## Der geschlossene Rahmen erhält einen achteckigen Außen- und Innenzug.
static func _glied(
	k: MeshKit,
	p: Vector3,
	lang: float,
	breit: float,
	draht: float,
	c: Color,
	rot := Vector3.ZERO
) -> void:
	var aussen := MeshKit.round_rect(
		lang, breit, breit * 0.49, 3
	)

	var innen := MeshKit.round_rect(
		lang - 2.0 * draht,
		breit - 2.0 * draht,
		breit * 0.49 - draht,
		3
	)

	_stoff(k, c)
	k.push(p, rot)
	k.frame(aussen, innen, draht)
	k.pop()


## Kettenstücke mit abwechselnd querstehenden Gliedern.
static func _kette(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	zahl: int,
	breit: float,
	draht: float,
	c: Color = KETTE
) -> void:
	var d := b - a

	if zahl < 2 or d.length_squared() < 0.01:
		return

	var schritt := d.length() / float(zahl - 1)
	var x := d.normalized()
	var hilfe := Vector3.BACK

	if absf(x.dot(hilfe)) > 0.92:
		hilfe = Vector3.UP

	var y := hilfe.cross(x).normalized()
	var z := x.cross(y).normalized()
	var basis := Basis(x, y, z)

	for i: int in zahl:
		var p := a.lerp(b, float(i) / float(zahl - 1))
		var lage := basis * Basis(Vector3.RIGHT, PI * 0.5 if i % 2 else 0.0)

		k.push_x(Transform3D(lage, p))
		_glied(
			k, Vector3.ZERO,
			schritt + draht * 1.65,
			breit, draht,
			STAHL if i % 7 == 3 else c
		)
		k.pop()


## Offener Schmiedehaken mit verdicktem Rücken und schmaler Spitze.
## Anschluss oben am Schaft, Öffnung zur positiven X-Seite.
static func _haken(
	k: MeshKit,
	p: Vector3,
	faktor: float,
	c: Color,
	rot := Vector3.ZERO
) -> void:
	k.push(p, rot, Vector3.ONE * faktor)

	_blech(k, Vector3.ZERO, PackedVector2Array([
		Vector2(-15, 5),
		Vector2(15, 5),
		Vector2(15, -29),
		Vector2(2, -48),
		Vector2(-10, -70),
		Vector2(-10, -89),
		Vector2(0, -104),
		Vector2(20, -111),
		Vector2(39, -105),
		Vector2(52, -92),
		Vector2(59, -70),
		Vector2(68, -66),
		Vector2(72, -91),
		Vector2(67, -116),
		Vector2(49, -136),
		Vector2(20, -146),
		Vector2(-12, -141),
		Vector2(-37, -123),
		Vector2(-47, -96),
		Vector2(-44, -67),
		Vector2(-29, -42),
		Vector2(-15, -22),
	]), 32, c, 2.5)

	_rad(k, Vector3(0, -12, 0), Vector3.UP, 22, 23, EISEN, 12, 2)
	_ring(k, Vector3(0, 18, 0), Vector3.BACK, 24, 9, STAHL, 14, 6)

	# Kleine federnde Sicherungszunge.
	_stab(k, Vector3(5, -34, -9), Vector3(59, -80, -9), 5, MESSING, 6)
	_rad(k, Vector3(7, -34, 0), Vector3.BACK, 7, 42, STAHL, 8)

	k.pop()


static func _ratsche(k: MeshKit, p: Vector3, rot := Vector3.ZERO) -> void:
	k.push(p, rot)

	# Offene U-Schale mit zwei einzeln schneidbaren Wangen.
	_b(k, Vector3(0, 8, 0), Vector3(254, 16, 86), EISEN, 3)

	var umriss := PackedVector2Array([
		Vector2(-126, 4),
		Vector2(124, 4),
		Vector2(126, 30),
		Vector2(85, 49),
		Vector2(40, 54),
		Vector2(22, 67),
		Vector2(-18, 67),
		Vector2(-47, 42),
		Vector2(-116, 35),
	])

	for s: float in [-1.0, 1.0]:
		_blech(
			k, Vector3(0, 0, s * 39),
			umriss, 10, LACK if s < 0.0 else ROST, 1.5
		)

	_rad(k, Vector3(-87, 30, 0), Vector3.BACK, 15, 100, STAHL, 12, 2)
	_rad(k, Vector3(0, 40, 0), Vector3.BACK, 22, 116, MESSING, 16, 2)
	_rad(k, Vector3(88, 30, 0), Vector3.BACK, 13, 104, STAHL, 12, 1)

	for s: float in [-1.0, 1.0]:
		_stoff(k, EISEN)
		k.push(Vector3(0, 40, s * 30))
		k.extrude(MeshKit.gear_outline(32, 25, 12), 9, 0.0)
		k.pop()

		_rad(
			k, Vector3(0, 40, s * 55),
			Vector3.BACK, 14, 10, STAHL, 6, 1
		)

		# Hebelarme mit einem gemeinsamen Griff.
		_blech(k, Vector3(0, 0, s * 28), PackedVector2Array([
			Vector2(-12, 34),
			Vector2(7, 28),
			Vector2(157, 125),
			Vector2(150, 145),
			Vector2(132, 144),
			Vector2(-12, 54),
		]), 9, LACK, 1)

	_rad(k, Vector3(144, 139, 0), Vector3.BACK, 15, 82, STAHL, 12, 1)
	_rad(k, Vector3(144, 139, 0), Vector3.BACK, 21, 54, GUMMI, 12, 2)

	_b(k, Vector3(39, 61, 0), Vector3(40, 12, 64), GRUND, 2,
		Vector3(0, 0, 14))

	# Aufgeschweißter Ersatzanschlag.
	_b(k, Vector3(-70, 19, -46), Vector3(54, 22, 8), GRUND, 1)
	_raupe(k, Vector3(-94, 10, -49), Vector3(-46, 10, -49), 3.5)

	k.pop()


# ---------------------------------------------------------------------------
# Gespannter Quergurt
# ---------------------------------------------------------------------------

static func _zurrgurt_quer(k: MeshKit) -> void:
	# Freier Containerquerschnitt von -1300 bis +1300 und 0 bis 2600.
	# Ecken außerhalb des freien Querschnitts.
	for s: float in [-1.0, 1.0]:
		var x := s * 1340.0

		_band(k, Vector2(x, 122), Vector2(x, 2590), GURT)
		_saum(k, Vector2(x, 145), Vector2(x, 2570))

		if s < 0.0:
			_bandbogen(k, Vector2(-1300, 2580), 40, 84, 187)
		else:
			_bandbogen(k, Vector2(1300, 2580), 40, -7, 96)

		# Doppelt gelegtes Band am unteren Beschlag.
		_band(k, Vector2(x + s * 3, 104), Vector2(x + s * 3, 298), GURTALT)
		_band(k, Vector2(x, 108), Vector2(x, 172), GURT)

		for y: float in [185.0, 205.0, 251.0, 269.0]:
			_b(
				k, Vector3(x + s * 4, y, 0),
				Vector3(9, 4, 53), FASER
			)

		# Flache Öse und kompakter Haken außerhalb der Containerwand.
		_glied(
			k, Vector3(s * 1342, 112, 0),
			76, 52, 12, STAHL, Vector3(0, 0, 90)
		)

		var haken := PackedVector2Array([
			Vector2(1328, 112),
			Vector2(1358, 112),
			Vector2(1358, 77),
			Vector2(1343, 65),
			Vector2(1332, 46),
			Vector2(1338, 31),
			Vector2(1354, 23),
			Vector2(1373, 31),
			Vector2(1384, 55),
			Vector2(1395, 58),
			Vector2(1400, 36),
			Vector2(1390, 13),
			Vector2(1373, 0),
			Vector2(1342, 0),
			Vector2(1318, 15),
			Vector2(1307, 40),
			Vector2(1312, 70),
			Vector2(1328, 86),
		])

		if s < 0.0:
			for i: int in haken.size():
				haken[i].x = -haken[i].x

		_blech(k, Vector3.ZERO, haken, 32, EISEN, 2)

		_rad(
			k, Vector3(s * 1343, 96, 0),
			Vector3.BACK, 13, 65, MESSING, 10, 1
		)

	# Die beiden Dachbahnen enden auf der Ratschenachse.
	_band(k, Vector2(-1308, 2620), Vector2(-72, 2620), GURT)
	_band(k, Vector2(72, 2620), Vector2(1308, 2620), GURTALT)
	_saum(k, Vector2(-1280, 2620), Vector2(-122, 2620))
	_saum(k, Vector2(122, 2620), Vector2(1280, 2620))

	_ratsche(k, Vector3(0, 2610, 0))

	# Kurzes überstehendes, verdrehtes Bandende.
	_band(k, Vector2(0, 2649), Vector2(-110, 2694), GURTALT)
	_band(k, Vector2(-103, 2691), Vector2(-196, 2680), GURT)
	_band(k, Vector2(-190, 2681), Vector2(-232, 2650), GURTALT)
	_fransen(k, Vector3(-230, 2651, 0), Vector3(-1, -0.5, 0), 31)

	# Hochstehender Entriegelungsbügel.
	_draht(k, PackedVector3Array([
		Vector3(129, 2745, -18),
		Vector3(145, 2779, -18),
		Vector3(160, 2794, -12),
		Vector3(171, 2794, 0),
		Vector3(160, 2794, 12),
		Vector3(145, 2779, 18),
		Vector3(129, 2745, 18),
	]), 6, STAHL, 8)


# ---------------------------------------------------------------------------
# Loser Gurt
# ---------------------------------------------------------------------------

static func _zurrgurt_lose(k: MeshKit) -> void:
	# Aufhängeöse, Querbolzen und Ratsche.
	_ring(k, Vector3(0, 1935, 0), Vector3.BACK, 51, 14, STAHL, 20, 8)

	_b(k, Vector3(0, 1871, 0), Vector3(100, 54, 78), BRAUN, 6)
	_rad(k, Vector3(0, 1887, 0), Vector3.BACK, 18, 148, MESSING, 12, 2)

	k.push(Vector3(-12, 1844, 0), Vector3(0, 0, 180),
		Vector3(0.82, 0.82, 0.82))
	_ratsche(k, Vector3.ZERO)
	k.pop()

	_haken(k, Vector3(65, 1880, 10), 0.85, EISEN, Vector3(0, 0, 18))

	# Linke Bahn mit Knicken und abgeriebener Webkante.
	var links := PackedVector2Array([
		Vector2(-77, 1838),
		Vector2(-92, 1610),
		Vector2(-75, 1410),
		Vector2(-101, 1150),
		Vector2(-88, 930),
		Vector2(-119, 697),
		Vector2(-100, 460),
		Vector2(-138, 225),
		Vector2(-130, 62),
	])

	for i: int in links.size() - 1:
		var a := links[i]
		var b := links[i + 1]
		var d := (b - a).normalized()

		_band(k, a - d * 4, b + d * 4, GURT if i % 3 else GURTALT, 50, 4, -19)
		_band(k, a - d * 3, b + d * 3, GURTRAND, 4, 5.5, -40)

	# Rechte Bahn mit losem Überschlag.
	var rechts := PackedVector2Array([
		Vector2(68, 1825),
		Vector2(88, 1620),
		Vector2(75, 1370),
		Vector2(122, 1080),
		Vector2(89, 820),
		Vector2(113, 594),
		Vector2(96, 380),
		Vector2(134, 174),
		Vector2(130, 62),
	])

	for i: int in rechts.size() - 1:
		var a := rechts[i]
		var b := rechts[i + 1]
		var d := (b - a).normalized()

		_band(k, a - d * 4, b + d * 4, GURTALT if i > 4 else GURT, 50, 4, 23)
		_band(k, a - d * 3, b + d * 3, GURTRAND, 4, 5.5, 44)

	# Die beiden Bahnen gehen mit weichen Knicken auf den Boden.
	_bandbogen(k, Vector2(-190, 62), 60, -96, 7, GURTALT, 50, 4, -19)
	_band(k, Vector2(-250, 2), Vector2(-184, 2), GURTALT, 50, 4, -19)

	_bandbogen(k, Vector2(190, 62), 60, 173, 276, GURT, 50, 4, 23)
	_band(k, Vector2(184, 2), Vector2(250, 2), GURT, 50, 4, 23)

	# Verknotete Bahn mit einer nach vorn gezogenen Schlaufe.
	_bandbogen(k, Vector2(-130, 260), 41, -105, 235, GURT, 48, 5, -40, 15)
	_bandbogen(k, Vector2(-111, 252), 34, 25, 342, GURTALT, 46, 5, -64, 15)
	_band(k, Vector2(-145, 283), Vector2(-94, 219), GURTALT, 48, 6, -55)

	_b(k, Vector3(-116, 255, -53), Vector3(41, 22, 70), GURT, 3,
		Vector3(0, 0, -22))

	_band(k, Vector2(-128, 233), Vector2(-172, 171), GURT, 48, 4, -76)
	_fransen(k, Vector3(-171, 173, -76), Vector3(-0.2, -1, 0), 32)

	# Kabelbinder um die aufgedoppelte Bahn.
	for y: float in [1515.0, 1532.0]:
		_b(k, Vector3(-84, y, -19), Vector3(15, 7, 61), SCHWARZ, 1)
		_b(k, Vector3(-78, y, -48), Vector3(12, 12, 12), GUMMI, 1)

	# Kleine vernähte Werftmarke.
	_b(k, Vector3(88, 1298, 23), Vector3(22, 82, 61), CREME, 2,
		Vector3(0, 0, 9))
	_b(k, Vector3(88, 1298, 56), Vector3(18, 72, 12), GURTALT, 1,
		Vector3(0, 0, 9))

	# Hintere Schlaufe des aufgewickelten Restbands.
	_bandbogen(k, Vector2(62, 1770), 39, -90, 210, GURTALT, 50, 5, 75, 12)
	_b(k, Vector3(64, 1810, 51), Vector3(42, 18, 58), GURT, 2)


# ---------------------------------------------------------------------------
# Kettenspanner
# ---------------------------------------------------------------------------

static func _zurrkette_spanner(k: MeshKit) -> void:
	# Spannschloss mit offenem Mittelteil.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, 200 + s * 48, 0),
			Vector3(258, 22, 66), LACK if s > 0.0 else BRAUN, 5)

		_rohr(k, Vector3(s * 130, 200, 0),
			Vector3.RIGHT, 48, 23, 70, EISEN, 16)

		_rad(k, Vector3(s * 171, 200, 0),
			Vector3.RIGHT, 27, 119, STAHL, 14, 2)

		_rad(k, Vector3(s * 165, 200, 0),
			Vector3.RIGHT, 40, 27, MESSING, 6, 2)

		_glied(k, Vector3(s * 233, 200, 0),
			82, 67, 16, EISEN)

		# Sichtbare Gewindegänge außerhalb der Hülse.
		for i: int in 5:
			_rad(k, Vector3(s * (182 + i * 7), 200, 0),
				Vector3.RIGHT, 29, 3.5, DUNKEL, 12)

		_kette(
			k,
			Vector3(s * 256, 200, 0),
			Vector3(s * 337, 200, 0),
			4, 39, 10
		)

	# Haken an beiden Zugenden.
	_haken(k, Vector3(-338, 200, 0), 0.76, ROST, Vector3(0, 0, -90))
	_haken(k, Vector3(338, 200, 0), 0.76, STAHL, Vector3(0, 0, 90))

	# Verstärkte Hakenspitzen bilden die äußersten Punkte.
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 440, 215, 0), Vector3.BACK,
			10, 28, EISEN, 12, 1)

	# Durchgesteckter Hebel mit einem blanken und einem geflickten Griff.
	_rad(k, Vector3(0, 200, 0), Vector3.UP, 17, 374, STAHL, 12, 2)
	_rad(k, Vector3(0, 363, 0), Vector3.UP, 28, 74, GUMMI, 12, 3)
	_rad(k, Vector3(0, 37, 0), Vector3.UP, 28, 74, GRUND, 12, 3)

	# Sicherungssplint und seine beiden gespreizten Schenkel.
	_rad(k, Vector3(125, 200, 0), Vector3.BACK, 9, 270, STAHL, 8)
	_ring(k, Vector3(125, 200, -124), Vector3.UP, 20, 6, MESSING, 14, 6)

	_stab(k, Vector3(125, 200, 104), Vector3(106, 200, 144), 6, STAHL)
	_stab(k, Vector3(125, 200, 104), Vector3(146, 200, 144), 6, STAHL)

	# Sicherungsdraht auf der Vorderseite.
	_draht(k, PackedVector3Array([
		Vector3(125, 200, -112),
		Vector3(108, 237, -124),
		Vector3(65, 267, -132),
		Vector3(24, 258, -112),
		Vector3(0, 238, -26),
	]), 4, KUPFER, 6)

	_schild(k, Vector3(-61, 248, -36), "TKM", 17)


# ---------------------------------------------------------------------------
# Containerwiegen
# ---------------------------------------------------------------------------

static func _traeger(
	k: MeshKit,
	mitte: Vector3,
	lang: float,
	quer: bool,
	c: Color
) -> void:
	# Geschweißtes I-Profil aus Steg und zwei Flanschen.
	var rot := Vector3(0, 90, 0) if quer else Vector3.ZERO

	k.push(mitte, rot)

	_b(k, Vector3(0, 13, 0), Vector3(lang, 26, 155), c, 3)
	_b(k, Vector3(0, 101, 0), Vector3(lang - 12, 170, 15), c, 1.5)
	_b(k, Vector3(0, 188, 0), Vector3(lang, 24, 166), EISEN, 3)

	var zahl := maxi(2, ceili(lang / 720.0))

	for i: int in zahl:
		var x := -lang * 0.5 + (float(i) + 0.5) * lang / float(zahl)

		_b(k, Vector3(x, 100, 0), Vector3(12, 164, 143),
			ROST if i % 3 == 0 else BRAUN, 1)

	k.pop()


static func _keil(
	k: MeshKit,
	p: Vector3,
	seite: float,
	verbogen: bool,
	halb: bool
) -> void:
	# Lokales +Z zeigt aus der Wiege.
	k.push(p, Vector3(0, 0 if seite > 0.0 else 180, 0))

	_b(k, Vector3(0, 30, 0), Vector3(334, 60, 222), BRAUN, 5)

	var schranke := PackedVector2Array([
		Vector2(-100, 42),
		Vector2(-100, 112),
		Vector2(20, 492),
		Vector2(61, 500),
		Vector2(98, 484),
		Vector2(98, 42),
	])

	if verbogen:
		schranke = PackedVector2Array([
			Vector2(-100, 42),
			Vector2(-100, 112),
			Vector2(-13, 390),
			Vector2(-24, 439),
			Vector2(11, 468),
			Vector2(74, 467),
			Vector2(98, 375),
			Vector2(98, 42),
		])

	for x: float in [-136.0, 136.0]:
		_blech(
			k, Vector3(x, 0, 0),
			schranke, 14,
			GRUND if verbogen else LACK,
			1.5, Vector3(0, -90, 0)
		)

	# Rampe verbindet beide Seitenbleche.
	var a := Vector3(0, 102, -96)
	var b := Vector3(0, 489, 24)

	if verbogen:
		b = Vector3(0, 398, -10)

	_holm(k, a, b, 284, 16, OCKER, 2)

	if verbogen:
		_holm(k, Vector3(0, 389, -12),
			Vector3(0, 448, -21), 280, 15, GRUND, 1)

		_b(k, Vector3(0, 457, 17), Vector3(283, 16, 89), ROST, 2,
			Vector3(-9, 0, 0))

		_raupe(k, Vector3(-134, 386, -19), Vector3(134, 386, -19), 6)
	else:
		_b(k, Vector3(0, 492, 52), Vector3(285, 16, 91), GELB, 2)

	# Hintere Querstreben, seitlich offen.
	for y: float in [108.0, 251.0, 374.0]:
		_b(k, Vector3(0, y, 84), Vector3(285, 22, 24), EISEN, 2)

	_rad(k, Vector3(0, 135, 0), Vector3.RIGHT, 33, 325, MESSING, 14, 2)

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 149, 135, 0), Vector3.RIGHT,
			47, 22, EISEN, 12, 2)

		_rad(k, Vector3(s * 161, 135, 0), Vector3.RIGHT,
			26, 14, MESSING, 6, 1)

	if halb:
		# Kurze Wiege mit umlegbarem Spannhebel.
		_holm(k, Vector3(0, 136, 8), Vector3(99, 288, 70),
			27, 23, GRUND, 3)

		_rad(k, Vector3(98, 285, 70), Vector3.RIGHT,
			21, 113, GUMMI, 10, 2)

		_rad(k, Vector3(0, 135, 23), Vector3.BACK,
			30, 69, MESSING, 10, 2)
	else:
		# Drehverschluss mit durchgestecktem Sicherungsstift.
		_rad(k, Vector3(0, 146, 68), Vector3.BACK,
			41, 59, DUNKEL, 14, 2)

		_b(k, Vector3(0, 146, 93), Vector3(132, 30, 24),
			MESSING, 5, Vector3(0, 0, 12))

		_stab(k, Vector3(-48, 109, 91),
			Vector3(-48, 179, 91), 7, STAHL)

	k.pop()


static func _wiege(k: MeshKit, lang: float, halb: bool) -> void:
	var h := lang * 0.5

	for s: float in [-1.0, 1.0]:
		_traeger(k, Vector3(0, 0, s * 1195), lang, false,
			LACK if s < 0.0 else BRAUN)

	var schwellen: Array[float] = []

	if halb:
		schwellen = [-1130.0, 1130.0]
	else:
		schwellen = [-2620.0, -910.0, 910.0, 2620.0]

	for x: float in schwellen:
		_traeger(k, Vector3(x, 3, 0), 2510, true, GRUND)

		# Verschraubte Gummiauflagen über den Schwellen.
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 210, s * 1040),
				Vector3(328, 32, 326), GUMMI, 5)

			for dx: float in [-125.0, 125.0]:
				_schraube(k,
					Vector3(x + dx, 222, s * 1040),
					Vector3.UP, 11, STAHL)

	# Vier außenliegende Führungsschrägen.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * (h - 190.0)
			var p := Vector3(x, 200, sz * 1289)

			_keil(k, p, sz, sx > 0.0 and sz < 0.0, halb)

			_b(k, Vector3(x, 175, sz * 1245),
				Vector3(350, 74, 255), EISEN, 5)

			_b(k, Vector3(x, 211, sz * 1170),
				Vector3(292, 39, 164), GUMMI, 4)

			# Dreieckiges Knotenblech neben der Schräge.
			_blech(k, Vector3(x, 0, sz * 1263),
				PackedVector2Array([
					Vector2(-161, 20),
					Vector2(161, 20),
					Vector2(161, 192),
					Vector2(-161, 93),
				]), 12, ROST, 1)

	# Unterbrochene Warnfelder auf beiden Längsträgern.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 1195),
			Vector3(0, 180 if s > 0.0 else 0, 0))

		for sx: float in [-1.0, 1.0]:
			var x := sx * (h - 560.0)

			_b(k, Vector3(x, 104, -15),
				Vector3(570, 92, 24), BRAUN, 3)

			_warnband(k, Vector3(x, 104, -28), 534, 65, 7)

		k.pop()

	# Werkstattflicken an der vorderen Wange.
	_b(k, Vector3(-125, 105, -1212), Vector3(414, 139, 18),
		GRUND, 3, Vector3(0, 0, -2))

	_raupe(k, Vector3(-325, 45, -1221), Vector3(65, 31, -1221), 6)
	_raupe(k, Vector3(-321, 177, -1221), Vector3(68, 164, -1221), 6)

	_schild(k, Vector3(-125, 107, -1224),
		"HBS-3" if halb else "HBS-6", 42)

	# Stirnseitige Verschlussbleche und eingelassene Bolzen.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(k, Vector3(sx * (h - 10), 98, sz * 1195),
				Vector3(20, 171, 150), ROST, 2)

			_rad(k, Vector3(sx * (h - 13), 103, sz * 1195),
				Vector3.RIGHT, 29, 22, MESSING, 6, 1)


static func _containerwiege(k: MeshKit) -> void:
	_wiege(k, 6000.0, false)


static func _containerwiege_halb(k: MeshKit) -> void:
	_wiege(k, 3000.0, true)


# ---------------------------------------------------------------------------
# Schlepphaken
# ---------------------------------------------------------------------------

static func _schlepphaken(k: MeshKit) -> void:
	# Flache rückwärtige Montageplatte. Alle Schrauben nach vorn.
	_b(k, Vector3(0, 300, 372), Vector3(900, 600, 56), GRUND, 10)

	for x: float in [-365.0, 365.0]:
		for y: float in [84.0, 300.0, 516.0]:
			_schraube(k, Vector3(x, y, 341), Vector3.FORWARD, 32, STAHL)

	# Zwei offene Lagerwangen mit angeschweißten Fußblechen.
	var wange := PackedVector2Array([
		Vector2(-142, 84),
		Vector2(344, 56),
		Vector2(354, 539),
		Vector2(236, 518),
		Vector2(54, 462),
		Vector2(-120, 397),
		Vector2(-164, 344),
		Vector2(-170, 210),
	])

	for s: float in [-1.0, 1.0]:
		_blech(k, Vector3(s * 153, 0, 0), wange, 36,
			LACK if s < 0.0 else BRAUN, 5, Vector3(0, -90, 0))

		_b(k, Vector3(s * 165, 300, 333),
			Vector3(196, 476, 34), ROST, 4)

		_raupe(k, Vector3(s * 179, 88, 313),
			Vector3(s * 179, 510, 313), 9)

		_rad(k, Vector3(s * 174, 280, 0),
			Vector3.RIGHT, 109, 63, DUNKEL, 18, 4)

		_rad(k, Vector3(s * 203, 280, 0),
			Vector3.RIGHT, 80, 31, STAHL, 16, 3)

	# Durchgehender Lagerbolzen.
	_rad(k, Vector3(0, 280, 0), Vector3.RIGHT,
		55, 496, MESSING, 18, 3)

	_rad(k, Vector3(-249, 280, 0), Vector3.RIGHT,
		75, 29, STAHL, 8, 3)

	# Massiver gekrümmter Haken als geschlossenes Schmiedestück.
	# In der lokalen XY-Ebene entspricht X der Welt-Z-Achse.
	var maul := PackedVector2Array([
		Vector2(114, 302),
		Vector2(89, 367),
		Vector2(18, 393),
		Vector2(-32, 378),
		Vector2(-78, 340),
		Vector2(-106, 251),
		Vector2(-146, 201),
		Vector2(-205, 178),
		Vector2(-260, 183),
		Vector2(-296, 219),
		Vector2(-311, 277),
		Vector2(-304, 343),
		Vector2(-327, 379),
		Vector2(-350, 365),
		Vector2(-387, 284),
		Vector2(-400, 200),
		Vector2(-379, 130),
		Vector2(-329, 73),
		Vector2(-244, 44),
		Vector2(-159, 51),
		Vector2(-76, 92),
		Vector2(-25, 147),
		Vector2(34, 178),
		Vector2(95, 220),
	])

	_blech(k, Vector3.ZERO, maul, 167, EISEN, 9,
		Vector3(0, -90, 0))

	# Reparaturblech auf einer Wange.
	_blech(k, Vector3(-178, 0, 0), PackedVector2Array([
		Vector2(67, 218),
		Vector2(268, 181),
		Vector2(286, 355),
		Vector2(119, 385),
		Vector2(73, 342),
	]), 18, GRUND, 3, Vector3(0, -90, 0))

	_raupe(k, Vector3(-188, 225, 75), Vector3(-188, 189, 262), 7)

	# Sicherungsfalle über dem Fangmaul.
	_holm(k, Vector3(0, 349, -50), Vector3(0, 344, -329),
		76, 26, GELB, 4)

	_rad(k, Vector3(0, 350, -65), Vector3.RIGHT,
		28, 244, STAHL, 14, 2)

	_b(k, Vector3(0, 354, -307),
		Vector3(95, 42, 47), ROST, 5)

	# Rückstellfeder als einzelne kurze Stäbe um die Achse.
	var letzter := Vector3.ZERO

	for i: int in 55:
		var f := float(i) / 54.0
		var a := TAU * f * 5.0

		var p := Vector3(
			-112.0 + f * 224.0,
			350.0 + cos(a) * 38.0,
			-65.0 + sin(a) * 38.0
		)

		if i > 0:
			var d := (p - letzter).normalized()
			_stab(k, letzter - d * 3, p + d * 3, 6, STAHL, 6)

		letzter = p

	_stab(k, Vector3(-112, 388, -65), Vector3(-133, 394, -56), 7, STAHL)
	_stab(k, Vector3(112, 388, -65), Vector3(72, 356, -114), 7, STAHL)

	# Herausziehbarer Sicherungsbolzen mit Kettchen.
	_rad(k, Vector3(250, 280, 0), Vector3.UP, 12, 190, STAHL, 10, 1)
	_ring(k, Vector3(250, 382, 0), Vector3.RIGHT, 25, 9, MESSING, 14, 6)

	_kette(k, Vector3(250, 395, 4),
		Vector3(259, 411, 150), 7, 27, 7, KETTE)

	_kette(k, Vector3(259, 411, 148),
		Vector3(244, 473, 300), 7, 29, 7, KETTE)

	_ring(k, Vector3(244, 476, 315), Vector3.RIGHT, 27, 10, STAHL, 14, 6)
	_b(k, Vector3(244, 476, 339), Vector3(43, 74, 30), BRAUN, 3)

	_schild(k, Vector3(0, 511, 340), "OSTRAVA", 32)


# ---------------------------------------------------------------------------
# Handkettenzug
# ---------------------------------------------------------------------------

static func _kettenzug(k: MeshKit) -> void:
	# Zwei geschlossene Gehäuseschalen mit freiliegender Kettennut.
	_rad(k, Vector3(0, 836, 0), Vector3.BACK,
		211, 170, EISEN, 20, 8)

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(0, 836, s * 103), Vector3.BACK,
			225, 48, LACK if s < 0.0 else BRAUN, 20, 7)

		_rohr(k, Vector3(0, 836, s * 133), Vector3.BACK,
			187, 166, 29, GRUND, 20)

		_rad(k, Vector3(0, 836, s * 146), Vector3.BACK,
			79, 56, STAHL, 16, 5)

		_rad(k, Vector3(0, 836, s * 178), Vector3.BACK,
			49, 44, MESSING, 8, 3)

	# Wechselnde Schraubenköpfe auf der Vorderseite.
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var p := Vector3(cos(a) * 143, 836 + sin(a) * 143, -126)

		_schraube(k, p, Vector3.FORWARD, 12, STAHL if i != 3 else MESSING)

	# Kettenführungen.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 211, 708, 0),
			Vector3(76, 112, 206), ROST, 7)

		_rad(k, Vector3(s * 213, 686, -79),
			Vector3.BACK, 26, 75, STAHL, 12, 2)

	# Obere Zugöse und oberer Haken.
	_b(k, Vector3(0, 1046, 0), Vector3(97, 90, 100), DUNKEL, 6)
	_ring(k, Vector3(0, 1127, 0), Vector3.BACK,
		57, 16, STAHL, 18, 7)

	_haken(k, Vector3(-18, 1047, 0), 0.95, EISEN,
		Vector3(0, 0, 180))

	# Tragkette zum unteren Haken.
	_kette(k, Vector3(-59, 666, 5), Vector3(-59, 175, 5),
		14, 43, 11, KETTE)

	_kette(k, Vector3(59, 666, 5), Vector3(59, 175, 5),
		14, 43, 11, KETTE)

	# Unterflasche aus zwei Laschen und einer Rolle.
	_rad(k, Vector3(0, 162, 5), Vector3.BACK,
		75, 60, EISEN, 16, 3)

	for s: float in [-1.0, 1.0]:
		_blech(k, Vector3(0, 0, 5 + s * 37), PackedVector2Array([
			Vector2(-79, 187),
			Vector2(-61, 223),
			Vector2(56, 223),
			Vector2(81, 188),
			Vector2(72, 139),
			Vector2(26, 103),
			Vector2(-26, 103),
			Vector2(-74, 137),
		]), 17, GRUND if s < 0.0 else LACK, 2)

	_rad(k, Vector3(0, 162, 5), Vector3.BACK, 22, 126, MESSING, 10, 2)

	_haken(k, Vector3(0, 116.8, 5), 0.8, STAHL)

	# Handkette rechts, Rücklauf mit leichtem seitlichem Versatz.
	# Die langen Glieder bleiben als Einzelkörper erhalten.
	_kette(k, Vector3(218, 685, -56),
		Vector3(248, 302, -56), 11, 34, 9, KETTE)

	_kette(k, Vector3(279, 684, -56),
		Vector3(279, 302, -56), 11, 34, 9, KETTE)

	_glied(k, Vector3(263, 286, -56), 70, 40, 10, STAHL)
	_glied(k, Vector3(263, 309, -56), 64, 37, 9, ROST,
		Vector3(84, 0, 0))

	# Seitlicher Ausleger hält die zweite Kettenbahn.
	_b(k, Vector3(250, 703, -48), Vector3(100, 44, 58), LACK, 4)
	_rad(k, Vector3(278, 693, -56), Vector3.BACK, 22, 82, STAHL, 10, 2)

	# Beschädigte Schutzlasche links.
	_blech(k, Vector3(0, 0, -20), PackedVector2Array([
		Vector2(-201, 740),
		Vector2(-264, 715),
		Vector2(-300, 646),
		Vector2(-277, 622),
		Vector2(-241, 638),
		Vector2(-219, 685),
		Vector2(-188, 706),
	]), 30, GRUND, 2)

	_raupe(k, Vector3(-221, 716, -37), Vector3(-200, 739, -37), 5)
	_schild(k, Vector3(0, 936, -132), "HBS", 31)


# ---------------------------------------------------------------------------
# Zurrösenschiene
# ---------------------------------------------------------------------------

static func _anschlagpunkt_reihe(k: MeshKit) -> void:
	# Aufgeschweißte Hutprofilschiene.
	_b(k, Vector3(0, 10, 0), Vector3(2000, 20, 300), GRUND, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, 36, s * 86),
			Vector3(1980, 49, 14), BRAUN, 2)

	_b(k, Vector3(0, 65, 0),
		Vector3(1960, 20, 190), ROST, 3)

	var lacke: Array[Color] = [STAHL, EISEN, ROST, STAHL, BRAUN, KETTE]

	for i: int in 6:
		var x := -825.0 + float(i) * 330.0
		var c := lacke[i]

		_b(k, Vector3(x, 78, 0),
			Vector3(212, 26, 164), LACK if i % 2 == 0 else BRAUN, 4)

		# Die Querachse steckt in beiden Lagerlaschen.
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(x + s * 61, 99, 0),
				Vector3(24, 50, 88), EISEN, 4)

			_schraube(k, Vector3(x + s * 84, 88, 47),
				Vector3.UP, 10)

		_rad(k, Vector3(x, 111, 0), Vector3.RIGHT,
			15, 170, MESSING if i == 1 else STAHL, 12, 1)

		if i == 4:
			# Abgerissene Öse. Die beiden Stümpfe bleiben am Bolzen.
			_draht(k, PackedVector3Array([
				Vector3(x - 15, 108, 0),
				Vector3(x - 42, 120, 0),
				Vector3(x - 50, 149, 1),
				Vector3(x - 44, 166, 2),
			]), 12, ROST, 8)

			_draht(k, PackedVector3Array([
				Vector3(x + 16, 108, 0),
				Vector3(x + 39, 116, 0),
				Vector3(x + 52, 131, -7),
			]), 12, EISEN, 8)

			_rad(k, Vector3(x - 44, 165, 2),
				Vector3(0.3, 1, 0), 12, 8, ALU, 8)

			continue

		var winkel := 0.0

		if i == 1:
			winkel = 12.0
		elif i == 3:
			winkel = -23.0
		elif i == 5:
			winkel = 31.0

		k.push(Vector3(x, 111, 0), Vector3(winkel, 0, 0))

		_glied(k, Vector3(0, 39, 0), 139, 100, 18, c)

		# Aufgedoppelte Nase am Gelenk.
		_b(k, Vector3(0, 2, 0),
			Vector3(74, 23, 26), EISEN, 3)

		k.pop()

	# Verbogenes Ersatzblech an der gebrochenen Öse.
	_b(k, Vector3(496, 34, -98),
		Vector3(191, 44, 14), GRUND, 2, Vector3(0, 0, -3))

	_raupe(k, Vector3(404, 15, -104), Vector3(587, 6, -104), 4)

	for x: float in [-940.0, -660.0, -330.0, 0.0, 330.0, 660.0, 940.0]:
		for z: float in [-121.0, 121.0]:
			_schraube(k, Vector3(x, 18, z), Vector3.UP, 11)

	_schild(k, Vector3(-500, 39, -96), "TKM-6", 19)


# ---------------------------------------------------------------------------
# Verbeulter Ladeboden
# ---------------------------------------------------------------------------

## Höhenfeld einer einzelnen Platte.
## Alle vier Bleche haben eine eigene Unterseite und eigene Stirnwände.
static func _bodenhoehe(
	x: float,
	z: float,
	nummer: int
) -> float:
	var y := 52.0

	# Zwei langgezogene Druckstellen und eine eingedrückte Ecke.
	var d1 := Vector2((x - 375.0) / 405.0, (z + 285.0) / 310.0)
	var d2 := Vector2((x + 760.0) / 320.0, (z - 550.0) / 360.0)
	var d3 := Vector2((x - 1050.0) / 230.0, (z - 920.0) / 235.0)

	y -= 28.0 * exp(-d1.length_squared())
	y -= 23.0 * exp(-d2.length_squared())
	y -= 18.0 * exp(-d3.length_squared())

	y += 3.2 * sin(x * 0.006 + float(nummer)) * sin(z * 0.008)

	# Hochgebogene Außenkante der vorderen rechten Platte.
	if nummer == 1:
		var rand := clampf((x - 1080.0) / 420.0, 0.0, 1.0)
		var vorn := clampf((-z - 910.0) / 390.0, 0.0, 1.0)
		y += 37.0 * rand * vorn

	return y


static func _bodenpunkt(
	x: float,
	z: float,
	nummer: int
) -> Vector3:
	return Vector3(x, _bodenhoehe(x, z, nummer), z)


static func _flaeche(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	normal: Vector3
) -> void:
	var n1 := (b - a).cross(c - a).normalized()
	var n2 := (c - a).cross(d - a).normalized()

	if n1.dot(normal) < 0.0:
		n1 = -n1
	if n2.dot(normal) < 0.0:
		n2 = -n2

	k.tri(k.vert(a, n1), k.vert(b, n1), k.vert(c, n1))
	k.tri(k.vert(a, n2), k.vert(c, n2), k.vert(d, n2))


static func _loch(ix: int, iz: int, nx: int, nz: int) -> bool:
	return (
		(ix == 1 or ix == nx - 2)
		and (iz == 1 or iz == nz - 2)
	)


static func _bodenplatte(
	k: MeshKit,
	x0: float,
	x1: float,
	z0: float,
	z1: float,
	nummer: int,
	c: Color
) -> void:
	# Schmale Randzellen ergeben durchgehende rechteckige Abläufe.
	var xs: Array[float] = [
		x0,
		x0 + 62.0,
		x0 + 119.0,
		x0 + 337.0,
		x0 + 558.0,
		x0 + 750.0,
		x1 - 558.0,
		x1 - 337.0,
		x1 - 119.0,
		x1 - 62.0,
		x1,
	]

	var zs: Array[float] = [
		z0,
		z0 + 62.0,
		z0 + 110.0,
		z0 + 319.0,
		z0 + 528.0,
		z1 - 528.0,
		z1 - 319.0,
		z1 - 110.0,
		z1 - 62.0,
		z1,
	]

	var nx := xs.size() - 1
	var nz := zs.size() - 1
	var tiefe := Vector3(0, 14, 0)

	_stoff(k, c)

	for ix: int in nx:
		for iz: int in nz:
			if _loch(ix, iz, nx, nz):
				continue

			var a := _bodenpunkt(xs[ix], zs[iz], nummer)
			var b := _bodenpunkt(xs[ix + 1], zs[iz], nummer)
			var d := _bodenpunkt(xs[ix], zs[iz + 1], nummer)
			var e := _bodenpunkt(xs[ix + 1], zs[iz + 1], nummer)

			_flaeche(k, a, b, e, d, Vector3.UP)
			_flaeche(k, a - tiefe, d - tiefe, e - tiefe, b - tiefe,
				Vector3.DOWN)

			if ix == 0 or _loch(ix - 1, iz, nx, nz):
				_flaeche(k, a, d, d - tiefe, a - tiefe, Vector3.LEFT)

			if ix == nx - 1 or _loch(ix + 1, iz, nx, nz):
				_flaeche(k, b, e, e - tiefe, b - tiefe, Vector3.RIGHT)

			if iz == 0 or _loch(ix, iz - 1, nx, nz):
				_flaeche(k, a, b, b - tiefe, a - tiefe, Vector3.FORWARD)

			if iz == nz - 1 or _loch(ix, iz + 1, nx, nz):
				_flaeche(k, d, e, e - tiefe, d - tiefe, Vector3.BACK)

	# Geprägte Riffelpaare. Jede Rippe ist ein eigener geschlossener Körper.
	for ix: int in range(2, nx - 2):
		for iz: int in range(2, nz - 2):
			var x := (xs[ix] + xs[ix + 1]) * 0.5
			var z := (zs[iz] + zs[iz + 1]) * 0.5

			var a := _bodenpunkt(xs[ix], zs[iz], nummer)
			var b := _bodenpunkt(xs[ix + 1], zs[iz], nummer)
			var d := _bodenpunkt(xs[ix], zs[iz + 1], nummer)
			var e := _bodenpunkt(xs[ix + 1], zs[iz + 1], nummer)

			var mitte := (a + e) * 0.5
			var u := (b - a).normalized()
			var n := (d - a).cross(b - a).normalized()
			var v := u.cross(n).normalized()
			var basis := Basis(u, n, v).orthonormalized()

			var winkel := 34.0 if (ix + iz + nummer) % 2 == 0 else -34.0

			k.push_x(Transform3D(basis, Vector3(x, mitte.y, z)))

			for s: float in [-1.0, 1.0]:
				_b(k, Vector3(s * 25, 1, 0),
					Vector3(18, 12, 88),
					STAHL if (ix + iz) % 4 else EISEN,
					0.0, Vector3(0, winkel, 0))

			k.pop()

	# Die Bolzen liegen außerhalb der Ablauföffnungen.
	for i: int in 5:
		var x := lerpf(x0 + 170.0, x1 - 170.0, float(i) / 4.0)

		for z: float in [z0 + 34.0, z1 - 34.0]:
			var p := _bodenpunkt(x, z, nummer)
			_rad(k, p + Vector3(0, 1, 0),
				Vector3.UP, 15, 12, EISEN, 8)
			_rad(k, p + Vector3(0, 5, 0),
				Vector3.UP, 10, 10, STAHL, 6)


static func _ladeboden_riffelblech(k: MeshKit) -> void:
	# Schmale Unterzüge tragen die vier unabhängigen Bleche.
	# Zwischen den Unterzügen bleiben die Abflusslöcher offen.
	for x: float in [-1468.0, -735.0, 0.0, 735.0, 1468.0]:
		_b(k, Vector3(x, 22, 0),
			Vector3(42, 44, 2580), DUNKEL, 2)

	for z: float in [-1272.0, 0.0, 1272.0]:
		_b(k, Vector3(0, 17, z),
			Vector3(2980, 34, 40), BRAUN, 2)

	_bodenplatte(k, -1500, -5, -1300, -5, 0, EISEN)
	_bodenplatte(k, 5, 1500, -1300, -5, 1, ROST)
	_bodenplatte(k, -1500, -5, 5, 1300, 2, STAHL)
	_bodenplatte(k, 5, 1500, 5, 1300, 3, DUNKEL)

	# Überlappende Reparaturlasche an der Mittelnaht.
	var flick := PackedVector2Array([
		Vector2(-217, -45),
		Vector2(182, -52),
		Vector2(230, -13),
		Vector2(199, 61),
		Vector2(-179, 54),
		Vector2(-223, 27),
	])

	_blech(k, Vector3(-12, 51, 836),
		flick, 14, GRUND, 1, Vector3(90, 0, 0))

	_raupe(k, Vector3(-216, 58, 798),
		Vector3(163, 58, 787), 5)

	_raupe(k, Vector3(-188, 58, 889),
		Vector3(185, 58, 897), 5)

	# Losgerissene, wieder angepunktete Kante am vorderen Eck.
	_blech(k, Vector3(0, 0, -1292), PackedVector2Array([
		Vector2(1070, 34),
		Vector2(1190, 43),
		Vector2(1310, 57),
		Vector2(1410, 72),
		Vector2(1500, 83),
		Vector2(1500, 100),
		Vector2(1431, 96),
		Vector2(1295, 76),
		Vector2(1175, 58),
		Vector2(1070, 49),
	]), 16, GRUND, 1)

	_raupe(k, Vector3(1090, 49, -1293),
		Vector3(1195, 55, -1293), 5)

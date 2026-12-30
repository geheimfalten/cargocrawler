extends RefCounted

# ASTERION B-1
# ASTERION UKW-7

const KERN := "batteriekern"
const RADIO := "ut_bordradio"

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const GRAPHIT := Color("242e35")
const SCHWARZ := Color("121c23")
const GUMMI := Color("192126")
const STAHL := Color("697c81")
const ALU := Color("a8b8b8")
const ZINN := Color("c3ccc5")
const KUPFER := Color("cc7942")
const MESSING := Color("e2ad56")

const GOLD := Color("e6a52b")
const HONIG := Color("f5bd42")
const ORANGE := Color("ca641c")
const ROT := Color("cb3932")
const BLAU := Color("286682")
const KREIDE := Color("ece9d5")
const LADUNG := Color("b5ff72")
const LEER := Color("42564a")

const PETROL := Color("34474e")
const TIEFBLAU := Color("18363d")
const EMAILLE := Color("b4bdb8")
const CREME := Color("e0d9b8")
const MEMBRAN := Color("253c42")
const SKALA := Color("153237")
const TUERKIS := Color("57e3d3")
const ZEIGER := Color("ff8541")
const TASTE := Color("acb8ac")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		KERN,
		RADIO
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	# Werkstattmaße in Millimetern
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		KERN:
			_batteriekern(k)

		RADIO:
			k.push(Y * 250.0)
			_bordradio(k)
			k.pop()

		_:
			push_error("Unbekanntes Asterion-Modell " + id)

	k.pop()

	assert(k.tri_count() <= 6000, id + " über Dreiecksgrenze")

	return k


# ---------------------------------------------------------------------------
# Werkstoffe und Grundformen
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color, e: float = 0.0) -> void:
	if e > 0.0:
		k.mat(c, 0.06, 0.19, e)
	elif c in [STAHL, ALU, ZINN, KUPFER, MESSING]:
		k.mat(c, 0.82, 0.34)
	elif c in [GUMMI, SCHWARZ, MEMBRAN]:
		k.mat(c, 0.035, 0.82)
	elif c in [SKALA, LEER]:
		k.mat(c, 0.15, 0.24)
	elif c in [PETROL, GRAPHIT, TIEFBLAU]:
		k.mat(c, 0.56, 0.46)
	else:
		k.mat(c, 0.22, 0.48)


static func _b(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.0,
	rot: Vector3 = Vector3.ZERO,
	e: float = 0.0
) -> void:
	_mat(k, c, e)
	k.push(p, rot)
	k.box(m, fase)
	k.pop()


static func _rad(
	k: MeshKit,
	p: Vector3,
	d: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 12,
	fase: float = 2.0
) -> void:
	_mat(k, c)
	k.push_dir(p, d)
	k.cyl(r, h, n, fase)
	k.pop()


static func _profil(
	k: MeshKit,
	p: Vector3,
	poly: PackedVector2Array,
	tiefe: float,
	c: Color,
	fase: float = 0.0,
	rot: Vector3 = Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.extrude(poly, tiefe, fase, 24.0)
	k.pop()


static func _huelse(
	k: MeshKit,
	p: Vector3,
	d: Vector3,
	ri: float,
	ra: float,
	h: float,
	c: Color,
	n: int = 12
) -> void:
	var t := h * 0.5

	_mat(k, c)
	k.push_dir(p, d)
	k.lathe(PackedVector2Array([
		Vector2(ri, -t),
		Vector2(ra, -t),
		Vector2(ra, t),
		Vector2(ri, t),
		Vector2(ri, -t)
	]), n, 20.0)
	k.pop()


# Erhabene Punktschrift

static func _punkte(
	k: MeshKit,
	p: Vector3,
	zeilen: Array[String],
	c: Color,
	e: float = 0.0
) -> void:
	var breite := float(zeilen[0].length() - 1) * 6.0
	var hoehe := float(zeilen.size() - 1) * 6.0

	for j: int in zeilen.size():
		var zeile := zeilen[j]

		for i: int in zeile.length():
			if zeile.substr(i, 1) != "1":
				continue

			var x := float(i) * 12.0 - breite
			var y := hoehe - float(j) * 12.0

			_b(
				k, p + Vector3(x, y, 0),
				Vector3(7, 7, 13),
				c, 0.0, Vector3.ZERO, e
			)


# ---------------------------------------------------------------------------
# Asterion B-1
# Sechs prismatische Speicherzellen
# ---------------------------------------------------------------------------

static func _batteriekern(k: MeshKit) -> void:
	_schuh(k)
	_zellen(k)
	_spannwerk(k)
	_pole(k)
	_tragegriff(k)

	for winkel: float in [0.0, 180.0]:
		k.push(Vector3.ZERO, Vector3(0, winkel, 0))
		_ladeanzeige(k)
		k.pop()


static func _schuh(k: MeshKit) -> void:
	# Durchgehender Klemmkörper

	_b(
		k, Vector3(0, -209, 0),
		Vector3(600, 82, 374),
		GRAPHIT, 9.0
	)

	# Vorderseite

	k.push(Vector3.ZERO, Vector3(0, 180, 0))

	_punkte(
		k, Vector3(0, -209, 188.5),
		[
			"110 000 010",
			"101 000 110",
			"110 111 010",
			"101 000 010",
			"110 000 111"
		],
		KREIDE
	)

	for s: float in [-1.0, 1.0]:
		for i: int in 3:
			var x := s * (148.0 + float(i) * 35.0)

			_b(
				k, Vector3(x, -209, 188.5),
				Vector3(17, 44, 13),
				GOLD, 0.0,
				Vector3(0, 0, -s * 19.0)
			)

	k.pop()


static func _zellen(k: MeshKit) -> void:
	# Einzelzellen mit gekappten Schultern

	var umriss := PackedVector2Array([
		Vector2(-38, -129),
		Vector2(-24, -143),
		Vector2(24, -143),
		Vector2(38, -129),
		Vector2(38, 129),
		Vector2(24, 143),
		Vector2(-24, 143),
		Vector2(-38, 129)
	])

	for i: int in 6:
		var x := (float(i) - 2.5) * 84.0
		var farbe := GOLD

		if i == 0 or i == 5:
			farbe = ORANGE
		elif i == 2 or i == 3:
			farbe = HONIG

		_profil(
			k, Vector3(x, -45, 0),
			umriss, 258.0, farbe, 6.0,
			Vector3(90, 0, 0)
		)


static func _spannwerk(k: MeshKit) -> void:
	# Oberes Druckjoch

	_b(
		k, Vector3(0, 104, 0),
		Vector3(584, 52, 320),
		GRAPHIT, 9.0
	)

	# Vier außenliegende Zuganker

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(
				k, Vector3(sx * 274, -45, sz * 111),
				Vector3(36, 266, 62),
				ALU, 6.0
			)

			_b(
				k, Vector3(sx * 293, -45, sz * 111),
				Vector3(14, 172, 32),
				GUMMI, 4.0
			)

		_rad(
			k, Vector3(sx * 260, 104, -164),
			V, 14.0, 20.0, STAHL, 6, 2.0
		)


static func _pole(k: MeshKit) -> void:
	# Keramikisolatoren und Kupferzungen

	for s: float in [-1.0, 1.0]:
		var farbe := ROT if s > 0.0 else BLAU

		_b(
			k, Vector3(s * 182, 88, -166),
			Vector3(100, 96, 26),
			farbe, 8.0
		)

		_b(
			k, Vector3(s * 182, 88, -184),
			Vector3(52, 60, 22),
			KUPFER, 5.0
		)

	# Plus

	var plus := PackedVector2Array([
		Vector2(-6, -18),
		Vector2(6, -18),
		Vector2(6, -6),
		Vector2(18, -6),
		Vector2(18, 6),
		Vector2(6, 6),
		Vector2(6, 18),
		Vector2(-6, 18),
		Vector2(-6, 6),
		Vector2(-18, 6),
		Vector2(-18, -6),
		Vector2(-6, -6)
	])

	_profil(
		k, Vector3(96, 104, -164),
		plus, 20.0, KREIDE
	)

	# Minus

	_b(
		k, Vector3(-96, 104, -164),
		Vector3(36, 12, 20),
		KREIDE
	)


static func _tragegriff(k: MeshKit) -> void:
	# Geschmiedete Griffwangen

	for s: float in [-1.0, 1.0]:
		var wange := PackedVector2Array([
			Vector2(s * 85, 206),
			Vector2(s * 120, 171),
			Vector2(s * 120, 122),
			Vector2(s * 181, 122),
			Vector2(s * 181, 201),
			Vector2(s * 138, 244),
			Vector2(s * 85, 244)
		])

		_profil(
			k, Vector3.ZERO,
			wange, 44.0, GOLD, 5.0
		)

		_rad(
			k, Vector3(s * 150, 156, -25),
			V, 14.0, 18.0, STAHL, 8, 2.0
		)

	# Griffpolster

	_b(
		k, Vector3(0, 225, 0),
		Vector3(188, 50, 64),
		GUMMI, 9.0
	)


static func _ladeanzeige(k: MeshKit) -> void:
	# Mittleres Spannband

	_b(
		k, Vector3(0, -45, 155),
		Vector3(132, 262, 36),
		SCHWARZ, 9.0
	)

	# Hochspannungszeichen

	var blitz := PackedVector2Array([
		Vector2(6, 58),
		Vector2(-43, -9),
		Vector2(-9, -9),
		Vector2(-24, -59),
		Vector2(42, 11),
		Vector2(9, 11)
	])

	_profil(
		k, Vector3(0, -75, 179),
		blitz, 24.0, HONIG, 2.0
	)

	# Fünf Ladestufen

	for i: int in 5:
		var x := float(i - 2) * 22.0
		var an := i < 4

		_b(
			k, Vector3(x, 28, 181),
			Vector3(14, 32, 28),
			LADUNG if an else LEER,
			0.0, Vector3.ZERO,
			0.92 if an else 0.0
		)


# ---------------------------------------------------------------------------
# Asterion UKW-7
# Tragbares Bordradio
# ---------------------------------------------------------------------------

static func _bordradio(k: MeshKit) -> void:
	_radiogehaeuse(k)
	_radiogriffe(k)
	_antenne(k)

	# Front

	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_lautsprecher(k)
	_senderband(k)
	_bedienfeld(k)
	k.pop()

	_rueckwand(k)


static func _radiogehaeuse(k: MeshKit) -> void:
	# Altes Asterion-Druckgehäuse

	var rumpf := PackedVector2Array([
		Vector2(-260, -197),
		Vector2(-221, -236),
		Vector2(221, -236),
		Vector2(260, -197),
		Vector2(260, 122),
		Vector2(222, 160),
		Vector2(-222, 160),
		Vector2(-260, 122)
	])

	_profil(
		k, Vector3.ZERO,
		rumpf, 290.0, PETROL, 11.0
	)

	# Keramikschalen

	var deckel := PackedVector2Array([
		Vector2(-248, -187),
		Vector2(-216, -220),
		Vector2(216, -220),
		Vector2(248, -187),
		Vector2(248, 114),
		Vector2(215, 147),
		Vector2(-215, 147),
		Vector2(-248, 114)
	])

	for s: float in [-1.0, 1.0]:
		_profil(
			k, Z * s * 148.0,
			deckel, 22.0,
			EMAILLE if s < 0.0 else STAHL,
			5.0
		)

		# Standkufen

		_b(
			k, Vector3(s * 156, -240, 0),
			Vector3(112, 20, 270),
			GUMMI, 5.0
		)

		# Seitliche Kühlrippen

		_b(
			k, Vector3(s * 262, -37, 0),
			Vector3(34, 292, 254),
			TIEFBLAU, 7.0
		)

		for i: int in 7:
			var z := float(i - 3) * 34.0

			_b(
				k, Vector3(s * 286, -37, z),
				Vector3(28, 260, 14),
				STAHL, 4.0
			)


static func _radiogriffe(k: MeshKit) -> void:
	# Rohrbügel des Vorgängers

	for x: float in [-185.0, 185.0]:
		for z: float in [-112.0, 112.0]:
			_b(
				k, Vector3(x, 169, z),
				Vector3(58, 32, 58),
				STAHL, 6.0
			)

		var griff := PackedVector3Array([
			Vector3(x, 178, -112),
			Vector3(x, 204, -112),
			Vector3(x, 221, -99),
			Vector3(x, 228, -77),
			Vector3(x, 228, 77),
			Vector3(x, 221, 99),
			Vector3(x, 204, 112),
			Vector3(x, 178, 112)
		])

		_mat(k, ALU)
		k.tube(griff, 14.0, 10, true)

		_huelse(
			k, Vector3(x, 228, 0),
			Z, 8.0, 22.0, 130.0,
			GUMMI, 12
		)


static func _antenne(k: MeshKit) -> void:
	# Antennenfuß

	_rad(
		k, Vector3(100, 174, -82),
		Y, 30.0, 42.0,
		TIEFBLAU, 12, 4.0
	)

	# Ausgezogene Teleskopantenne

	k.push(
		Vector3(100, 187, -82),
		Vector3(0, 0, 25)
	)

	_rad(
		k, Y * 93.0,
		Y, 12.0, 186.0,
		STAHL, 10, 2.0
	)

	_rad(
		k, Y * 251.0,
		Y, 7.0, 148.0,
		ALU, 8, 1.5
	)

	_rad(
		k, Y * 333.0,
		Y, 14.0, 30.0,
		ROT, 10, 3.0
	)

	k.pop()


static func _lautsprecher(k: MeshKit) -> void:
	var mitte := Vector3(-110, -61, 0)

	# Membrantopf mit Staubkalotte

	k.push_dir(mitte, Z)

	_mat(k, MEMBRAN)

	k.lathe(PackedVector2Array([
		Vector2(0, 152),
		Vector2(108, 152),
		Vector2(108, 174),
		Vector2(93, 174),
		Vector2(72, 165),
		Vector2(36, 165),
		Vector2(24, 177),
		Vector2(0, 177)
	]), 24, 32.0)

	# Vernickelter Fassungsring

	_mat(k, ZINN)

	k.lathe(PackedVector2Array([
		Vector2(103, 166),
		Vector2(119, 166),
		Vector2(119, 183),
		Vector2(114, 188),
		Vector2(103, 188),
		Vector2(103, 166)
	]), 24, 24.0)

	k.pop()

	# Schutzgitter mit einzelnen Stegen

	for i: int in 9:
		var x := float(i - 4) * 22.0
		var h := sqrt(113.0 * 113.0 - x * x)

		_b(
			k, mitte + Vector3(x, 0, 189),
			Vector3(10, h * 2.0, 14),
			PETROL
		)


static func _senderband(k: MeshKit) -> void:
	# Frequenzfenster

	_b(
		k, Vector3(0, 100, 164),
		Vector3(420, 68, 22),
		SKALA, 6.0
	)

	# Beleuchtete Skala

	_b(
		k, Vector3(0, 81, 176),
		Vector3(382, 10, 14),
		TUERKIS, 0.0, Vector3.ZERO, 0.89
	)

	for i: int in 17:
		var x := float(i - 8) * 22.0
		var lang := i % 4 == 0
		var h := 26.0 if lang else 12.0

		_b(
			k, Vector3(x, 97.0 + h * 0.5, 176),
			Vector3(6, h, 14),
			CREME, 0.0, Vector3.ZERO,
			0.42 if lang else 0.18
		)

	# Orangefarbener Abstimmzeiger

	_b(
		k, Vector3(55, 108, 179),
		Vector3(6, 34, 20),
		ZEIGER, 0.0, Vector3.ZERO, 0.68
	)


static func _bedienfeld(k: MeshKit) -> void:
	# Schaltplatte

	_b(
		k, Vector3(116, -60, 163),
		Vector3(198, 226, 20),
		TIEFBLAU, 6.0
	)

	# Vier Senderspeicher

	for i: int in 4:
		var x := 50.0 + float(i) * 44.0

		_b(
			k, Vector3(x, 24, 179),
			Vector3(32, 26, 24),
			ROT if i == 0 else TASTE,
			5.0
		)

	# Lautstärke und Abstimmung

	for i: int in 2:
		var x := 69.0 if i == 0 else 163.0
		var winkel := -38.0 if i == 0 else 46.0

		k.push(
			Vector3(x, -58, 0),
			Vector3(0, 0, winkel)
		)

		_rad(
			k, Z * 176.0,
			Z, 37.0, 18.0,
			MESSING, 16, 3.0
		)

		_rad(
			k, Z * 193.0,
			Z, 29.0, 28.0,
			GUMMI, 12, 4.0
		)

		_b(
			k, Vector3(0, 13, 209),
			Vector3(8, 16, 16),
			CREME
		)

		k.pop()

	# Empfangsart

	_punkte(
		k, Vector3(116, -135, 174.5),
		[
			"111 10001",
			"100 11011",
			"110 10101",
			"100 10001",
			"100 10001"
		],
		TUERKIS, 0.62
	)


static func _rueckwand(k: MeshKit) -> void:
	# Batteriefach

	_b(
		k, Vector3(0, -104, 164),
		Vector3(342, 142, 22),
		PETROL, 6.0
	)

	_b(
		k, Vector3(0, -62, 179),
		Vector3(90, 23, 20),
		SCHWARZ, 5.0
	)

	for x: float in [-146.0, 146.0]:
		_rad(
			k, Vector3(x, -111, 178),
			Z, 11.0, 18.0,
			ALU, 6, 2.0
		)

	# Lüftungslamellen

	for i: int in 6:
		var y := -10.0 + float(i) * 25.0

		_b(
			k, Vector3(0, y, 162),
			Vector3(218, 12, 18),
			TIEFBLAU, 3.0
		)

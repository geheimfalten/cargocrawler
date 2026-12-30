extends RefCounted

## Wasserbehälter · Baureihe W
## Millimeter · Standfläche Y = 0 · Front -Z

const GROSS := "ut_wassertank_gross"
const GROSS_GL := "ut_wassertank_gross_scheibe"
const TRAG := "ut_wassertank_trag"
const TRAG_GL := "ut_wassertank_trag_scheibe"

const LACK := Color("bd582b")
const BRAUN := Color("81452c")
const GRUND := Color("73392c")
const ROST := Color("955033")
const PETROL := Color("286467")
const BLAU := Color("347e87")
const HELLBLAU := Color("69aaa6")
const CREME := Color("e4dbbd")
const GELB := Color("e4b548")
const ROT := Color("b73c32")
const STAHL := Color("a6ada9")
const ALU := Color("c2cbc7")
const EISEN := Color("536166")
const DUNKEL := Color("313f45")
const MESSING := Color("b88d4b")
const KUPFER := Color("b06c48")
const GUMMI := Color("232c30")
const GLAS := Color("a5d9db")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return PackedStringArray([
		GROSS,
		GROSS_GL,
		TRAG,
		TRAG_GL
	])


static func hohlraum(id: String) -> AABB:
	match id:
		GROSS, GROSS_GL:
			return AABB(
				Vector3(-0.505, 0.198, -0.502),
				Vector3(1.010, 1.235, 1.005)
			)

		TRAG, TRAG_GL:
			return AABB(
				Vector3(-0.250, 0.070, -0.200),
				Vector3(0.500, 0.500, 0.400)
			)

		_:
			push_error("Wasserbehälter: unbekannte Kennung " + id)
			return AABB()


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_wassertank_gross":
			_gross(k)

		"ut_wassertank_gross_scheibe":
			_scheibe(k, 384, 404, 820, -502)

		"ut_wassertank_trag":
			_trag(k)

		"ut_wassertank_trag_scheibe":
			_scheibe(k, 192, 182, 320, -200)

		_:
			push_error("Wasserbehälter: unbekanntes Modell " + id)

	k.pop()

	if k.tri_count() > 9000:
		push_error(
			"Wasserbehälter: Dreiecksgrenze überschritten: %s (%d)"
			% [id, k.tri_count()]
		)

	return k


# ---------------------------------------------------------------------------
# Werkstoffe
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [STAHL, ALU, EISEN, DUNKEL, MESSING, KUPFER]:
		k.mat(c, 0.80, 0.38, 0.0)
	elif c == GUMMI:
		k.mat(c, 0.025, 0.84, 0.0)
	elif c == GLAS:
		k.mat(c, 0.08, 0.075, 0.0)
	elif c in [PETROL, BLAU, HELLBLAU]:
		k.mat(c, 0.22, 0.42, 0.0)
	else:
		k.mat(c, 0.14, 0.63, 0.0)


static func _b(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 3.0
) -> void:
	_mat(k, c)
	k.box(m, fase, p)


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 12,
	fase: float = 2.0
) -> void:
	_mat(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _rohr(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	wand: float,
	c: Color,
	n: int = 16
) -> void:
	var innen := r - wand
	var t := h * 0.5

	_mat(k, c)
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(innen, -t),
		Vector2(r, -t),
		Vector2(r, t),
		Vector2(innen, t),
		Vector2(innen, -t)
	]), n)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color
) -> void:
	var d := b - a
	_rad(k, (a + b) * 0.5, d, r, d.length() + 8.0, c, 10, 1.0)


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	draht: float,
	c: Color
) -> void:
	_mat(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, 24, 8)
	k.pop()


static func _bolzen(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float
) -> void:
	_rad(k, p + achse * 1.0, achse, r * 1.25, 12, DUNKEL, 10, 1.0)
	_rad(k, p + achse * 9.0, achse, r, 14, ALU, 6, 1.5)


static func _rechteck(
	x: float,
	y0: float,
	y1: float,
	z: float
) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(-x, y0, z),
		Vector3(x, y0, z),
		Vector3(x, y1, z),
		Vector3(-x, y1, z)
	])


static func _umriss(
	hx: float,
	hy: float
) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-hx, -hy),
		Vector2(hx, -hy),
		Vector2(hx, hy),
		Vector2(-hx, hy)
	])


static func _rahmen(
	k: MeshKit,
	p: Vector3,
	aussen: Vector2,
	innen: Vector2,
	t: float,
	c: Color,
	rot: Vector3 = Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.frame(
		_umriss(aussen.x, aussen.y),
		_umriss(innen.x, innen.y),
		t
	)
	k.pop()


# ---------------------------------------------------------------------------
# Geschlossene Doppelhaut
# ---------------------------------------------------------------------------

static func _feld(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	um: bool = false
) -> void:
	var n := (b - a).cross(d - a).normalized()

	if um:
		n = -n

	k.quad(
		k.vert(a, n),
		k.vert(b, n),
		k.vert(c, n),
		k.vert(d, n)
	)


static func _band(
	k: MeshKit,
	a: PackedVector3Array,
	b: PackedVector3Array,
	um: bool = false
) -> void:
	for i: int in 4:
		var j := (i + 1) % 4
		_feld(k, a[i], a[j], b[j], b[i], um)


static func _deckel(
	k: MeshKit,
	p: PackedVector3Array,
	um: bool
) -> void:
	_feld(k, p[0], p[1], p[2], p[3], um)


static func _schale(
	k: MeshKit,
	hx: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	wand: float,
	loch_x: float,
	loch_y: float,
	loch_mitte: float,
	farbe: Color
) -> void:
	var av := _rechteck(hx + wand, y0 - wand, y1 + wand, z0 - wand)
	var ah := _rechteck(hx + wand, y0 - wand, y1 + wand, z1 + wand)

	var iv := _rechteck(hx, y0, y1, z0)
	var ih := _rechteck(hx, y0, y1, z1)

	var la := _rechteck(
		loch_x,
		loch_mitte - loch_y,
		loch_mitte + loch_y,
		z0 - wand
	)

	var li := _rechteck(
		loch_x,
		loch_mitte - loch_y,
		loch_mitte + loch_y,
		z0
	)

	# Außenmantel und Rückwand
	_mat(k, farbe)
	_band(k, av, ah)
	_deckel(k, ah, false)

	# Innenmantel
	_mat(k, STAHL)
	_band(k, iv, ih, true)
	_deckel(k, ih, true)

	# Vorderwand mit freiem Ausschnitt
	_mat(k, farbe)
	_band(k, av, la, true)

	_mat(k, ALU)
	_band(k, iv, li)

	# Fensterlaibung
	_mat(k, EISEN)
	_band(k, la, li, true)


static func _scheibe(
	k: MeshKit,
	hx: float,
	hy: float,
	y: float,
	z: float
) -> void:
	# Innenfläche bündig mit dem lichten Hohlraum
	var hinten := _rechteck(hx, y - hy, y + hy, z)

	# Konischer Glassitz
	var vorn := _rechteck(
		hx + 6.0,
		y - hy - 6.0,
		y + hy + 6.0,
		z - 10.0
	)

	_mat(k, GLAS)

	_band(k, vorn, hinten)
	_deckel(k, vorn, true)
	_deckel(k, hinten, false)


# ---------------------------------------------------------------------------
# Kennzeichnung und Pegel
# ---------------------------------------------------------------------------

static func _tropfen(
	k: MeshKit,
	p: Vector3,
	groesse: float,
	c: Color
) -> void:
	var poly := PackedVector2Array([
		Vector2(0, 0.60),
		Vector2(0.15, 0.34),
		Vector2(0.30, 0.12),
		Vector2(0.355, -0.055),
		Vector2(0.328, -0.216),
		Vector2(0.234, -0.347),
		Vector2(0.10, -0.410),
		Vector2(-0.10, -0.410),
		Vector2(-0.234, -0.347),
		Vector2(-0.328, -0.216),
		Vector2(-0.355, -0.055),
		Vector2(-0.30, 0.12),
		Vector2(-0.15, 0.34)
	])

	for i: int in poly.size():
		poly[i] *= groesse

	_mat(k, c)
	k.push(p)
	k.extrude(poly, 12, 2.0)
	k.pop()


static func _pegel(
	k: MeshKit,
	x: float,
	y: float,
	z: float,
	hoehe: float,
	breite: float,
	zahl: int
) -> void:
	_b(
		k, Vector3(x, y, z - 7),
		Vector3(breite, hoehe + 32, 24),
		DUNKEL, 4
	)

	for i: int in zahl + 1:
		var h := y - hoehe * 0.5 + hoehe * float(i) / float(zahl)
		var lang := i % 5 == 0
		var l := breite * (0.73 if lang else 0.42)

		_b(
			k,
			Vector3(x - breite * 0.36 + l * 0.5, h, z - 20),
			Vector3(l, 8 if lang else 6, 12),
			GELB if lang else CREME,
			1.0
		)


static func _handrad(
	k: MeshKit,
	p: Vector3,
	r: float,
	draht: float
) -> void:
	_ring(k, p, Y, r, draht, ROT)
	_rad(k, p, Y, 15, 22, EISEN, 12)

	for i: int in 4:
		var a := TAU * float(i) / 4.0
		var d := Vector3(cos(a), 0, sin(a))

		_stab(
			k, p + d * 10,
			p + d * (r - 3.0),
			5.5, ROT
		)


# ---------------------------------------------------------------------------
# W 1253 · Vorratstank
# ---------------------------------------------------------------------------

static func _gross(k: MeshKit) -> void:
	_schale(
		k,
		505, 198, 1433,
		-502, 503,
		18, 384, 404, 820,
		LACK
	)

	# Staplerkufen
	for s: float in [-1.0, 1.0]:
		_b(
			k, Vector3(s * 429, 13, 0),
			Vector3(184, 26, 1180),
			EISEN, 5
		)

		_b(
			k, Vector3(s * 429, 52, 0),
			Vector3(152, 68, 1134),
			BRAUN, 6
		)

	# Bodenplatte
	_b(k, Vector3(0, 90, 0), Vector3(1200, 24, 1200), GRUND, 5)

	for s: float in [-1.0, 1.0]:
		_b(
			k, Vector3(s * 408, 141, 0),
			Vector3(145, 94, 1096),
			EISEN, 6
		)

		_b(
			k, Vector3(0, 133, s * 563),
			Vector3(1150, 78, 42),
			BRAUN, 5
		)

	# Eckschutz
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(
				k,
				Vector3(sx * 545, 774.5, sz * 478),
				Vector3(64, 1361, 96),
				BRAUN, 6
			)

			_b(
				k,
				Vector3(sx * 534, 782, sz * 541),
				Vector3(96, 1308, 48),
				GRUND, 5
			)

			for y: float in [253.0, 820.0, 1380.0]:
				_b(
					k, Vector3(sx * 541, y, sz * 558),
					Vector3(102, 68, 34),
					EISEN, 5
				)

				_bolzen(
					k, Vector3(sx * 541, y, sz * 575),
					Z * sz, 12
				)

	# Seitliche Sicken
	for s: float in [-1.0, 1.0]:
		for y: float in [327.0, 814.0, 1318.0]:
			_b(
				k, Vector3(s * 539, y, 0),
				Vector3(48, 52, 888),
				GRUND, 5
			)

	# Rücken
	for x: float in [-302.0, 0.0, 302.0]:
		_b(
			k, Vector3(x, 810, 531),
			Vector3(49, 1220, 36),
			EISEN, 5
		)

	# Schauöffnung 768 × 808 mm
	_rahmen(
		k, Vector3(0, 820, -526),
		Vector2(432, 452),
		Vector2(396, 416),
		24, GUMMI
	)

	_rahmen(
		k, Vector3(0, 820, -545),
		Vector2(444, 464),
		Vector2(406, 426),
		26, STAHL
	)

	for s: float in [-1.0, 1.0]:
		for i: int in 5:
			_bolzen(
				k, Vector3(s * 425, 484 + i * 168, -558),
				V, 10
			)

		for x: float in [-276.0, 0.0, 276.0]:
			_bolzen(
				k, Vector3(x, 820 + s * 445, -558),
				V, 10
			)

	_pegel(k, 475, 820, -520, 800, 42, 20)

	# Wasserzeichen
	_b(
		k, Vector3(0, 1358, -527),
		Vector3(351, 118, 26), PETROL, 8
	)

	_tropfen(k, Vector3(-96, 1351, -541), 84, CREME)

	for i: int in 3:
		_b(
			k, Vector3(47, 1337 + i * 22, -541),
			Vector3(143, 9, 12),
			HELLBLAU, 2
		)

	# Oberer Schutzkranz
	_rahmen(
		k, Vector3(0, 1461, 0),
		Vector2(588, 587),
		Vector2(481, 480),
		36, BRAUN,
		Vector3(90, 0, 0)
	)

	# Füllverschluss
	_rohr(k, Vector3(-217, 1484, 89), Y, 108, 82, 16, EISEN, 20)
	_rohr(k, Vector3(-217, 1533, 89), Y, 136, 32, 46, MESSING, 20)
	_rad(k, Vector3(-217, 1556, 89), Y, 121, 30, BRAUN, 20, 4)

	_b(
		k, Vector3(-217, 1581.5, 89),
		Vector3(147, 37, 39),
		STAHL, 5
	)

	for i: int in 6:
		var a := TAU * float(i) / 6.0

		_bolzen(
			k,
			Vector3(-217 + cos(a) * 126, 1549, 89 + sin(a) * 126),
			Y, 8
		)

	# Entlüfter
	_rohr(k, Vector3(290, 1508, 185), Y, 42, 130, 10, STAHL, 16)

	for i: int in 3:
		_rohr(
			k, Vector3(290, 1510 + i * 22, 185),
			Y, 66, 12, 31, DUNKEL, 16
		)

	_rad(k, Vector3(290, 1582, 185), Y, 70, 36, LACK, 16, 5)

	# Ablassarmatur
	_rohr(
		k, Vector3(-193, 272, -565),
		Z, 53, 108, 15, MESSING, 20
	)

	_rohr(
		k, Vector3(-193, 272, -610),
		Z, 68, 32, 30, EISEN, 20
	)

	_rad(
		k, Vector3(-193, 336, -580),
		Y, 18, 70, MESSING, 12
	)

	_handrad(k, Vector3(-193, 373, -580), 44, 8)

	# Verschleißplatte
	_b(
		k, Vector3(279, 282, -527),
		Vector3(222, 97, 26),
		ROST, 5
	)

	for s: float in [-1.0, 1.0]:
		_bolzen(k, Vector3(279 + s * 81, 282, -540), V, 9)


# ---------------------------------------------------------------------------
# W 100 · Tragbehälter
# ---------------------------------------------------------------------------

static func _trag(k: MeshKit) -> void:
	_schale(
		k,
		250, 70, 570,
		-200, 200,
		16, 192, 182, 320,
		PETROL
	)

	# Gummifüße mit durchgehenden Kufen
	for s: float in [-1.0, 1.0]:
		_b(
			k, Vector3(s * 189, 12, 0),
			Vector3(99, 24, 422),
			GUMMI, 5
		)

		_b(
			k, Vector3(s * 189, 39, 0),
			Vector3(81, 46, 402),
			EISEN, 5
		)

	# Seitenpanzer
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_b(
				k, Vector3(s * 271, 320, t * 170),
				Vector3(26, 518, 56),
				BLAU, 5
			)

		for y: float in [107.0, 320.0, 529.0]:
			_b(
				k, Vector3(s * 271, y, 0),
				Vector3(24, 32, 304),
				DUNKEL, 4
			)

	# Schauöffnung 384 × 364 mm
	_rahmen(
		k, Vector3(0, 320, -222),
		Vector2(231, 221),
		Vector2(204, 194),
		24, GUMMI
	)

	_rahmen(
		k, Vector3(0, 320, -241),
		Vector2(240, 230),
		Vector2(212, 202),
		26, ALU
	)

	for s: float in [-1.0, 1.0]:
		for y: float in [156.0, 320.0, 484.0]:
			_bolzen(k, Vector3(s * 226, y, -254), V, 8)

		for x: float in [-137.0, 137.0]:
			_bolzen(k, Vector3(x, 320 + s * 216, -254), V, 8)

	# Rückseitige Messlatte
	_b(
		k, Vector3(0, 320, 223),
		Vector3(104, 482, 26),
		DUNKEL, 5
	)

	for i: int in 11:
		var lang := i % 5 == 0
		var l := 76.0 if lang else 43.0

		_b(
			k,
			Vector3(35 - l * 0.5, 103 + i * 43.4, 237),
			Vector3(l, 9 if lang else 6, 12),
			GELB if lang else CREME,
			1.5
		)

	# Zwei geschlossene Bügelgriffe
	for s: float in [-1.0, 1.0]:
		_mat(k, EISEN)

		k.push(
			Vector3(s * 187, 658, 0),
			Vector3(0, -90, 0)
		)

		k.frame(
			MeshKit.round_rect(368, 158, 47, 4),
			MeshKit.round_rect(278, 76, 24, 4),
			34
		)

		k.pop()

		_b(
			k, Vector3(s * 187, 719, 0),
			Vector3(48, 42, 209),
			GUMMI, 12
		)

		for z: float in [-127.0, 127.0]:
			_b(
				k, Vector3(s * 187, 589, z),
				Vector3(69, 23, 72),
				STAHL, 5
			)

			_bolzen(
				k, Vector3(s * 210, 600, z),
				Y, 7
			)

	# Bajonettverschluss
	_rohr(k, Vector3(0, 598, -49), Y, 68, 38, 14, EISEN, 20)
	_rad(k, Vector3(0, 626, -49), Y, 77, 32, GELB, 20, 4)

	_b(
		k, Vector3(0, 650, -49),
		Vector3(105, 28, 29),
		DUNKEL, 5
	)

	# Erhabene Volumenkennzeichnung
	_b(
		k, Vector3(150, 320, 223),
		Vector3(155, 94, 26),
		BLAU, 5
	)

	_b(
		k, Vector3(99, 320, 237),
		Vector3(11, 62, 12),
		CREME, 1.5
	)

	for x: float in [144.0, 194.0]:
		_rahmen(
			k, Vector3(x, 320, 237),
			Vector2(19, 31),
			Vector2(9, 20),
			12, CREME
		)

	# Tropfenrelief
	_b(
		k, Vector3(-150, 320, 223),
		Vector3(146, 152, 26),
		BLAU, 6
	)

	_tropfen(k, Vector3(-150, 316, 237), 114, CREME)

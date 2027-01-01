extends "res://world/haendlerbau.gd"

## ALTEISENMANN
##
## Offener Schrottsammler mit zwei versetzten Magnetportalen.
## Zwei tiefe Längskufen tragen ein auswechselbares Arbeitsdeck.
## Seitlich ausgestellte Stahlwangen schützen die Schrottmulden.
##
## Unmöblierte Ausführung mit vollständiger Raumaufteilung,
## Innenverkleidung, Beleuchtung und betrieblicher Technik.
##
## Maße in Metern, Bug -Z, Oberseite +Y.

const BUG: float = -16.30
const DECK_H: float = 1.00
const BREITE: float = 5.50
const BORD: float = 5.20
const HECK: float = 14.10

const ROST: Color = Color("87422c")
const ZIEGEL: Color = Color("ac5032")
const SENF: Color = Color("c79a39")
const PETROL: Color = Color("476965")
const SCHWARZ: Color = Color("292f31")

const AE_GRAPHIT: Color = Color("242a2c")
const AE_GUSS: Color = Color("454e50")
const AE_BLANK: Color = Color("a6ada9")
const AE_GUMMI: Color = Color("202426")
const AE_GRUND: Color = Color("653c30")
const AE_HONIG: Color = Color("ffb446")
const AE_LICHT: Color = Color("ffe6b4")
const AE_GLUT: Color = Color("ed7636")
const AE_GLUTKERN: Color = Color("ffcd83")
const AE_ROT: Color = Color("d75235")
const AE_GRUEN: Color = Color("8ed7ae")
const AE_GLASS: Color = Color("38565a")

const AE_WAND: Color = Color("596368")
const AE_WAND_DUNKEL: Color = Color("404a50")
const AE_WAND_HELL: Color = Color("737e82")
const AE_PANZER: Color = Color("343e44")
const AE_BODEN: Color = Color("30383d")
const AE_DECKE: Color = Color("485258")

const AE_SEITEN: Array[float] = [-1.0, 1.0]

const FLICKEN: Array[Color] = [
	Color("94482f"),
	Color("b45a37"),
	Color("654c3e"),
	Color("987646"),
	Color("526967"),
	Color("ac5938"),
	Color("6a7470"),
	Color("743d30"),
	Color("b46537")
]

var kontor: AABB
var kabine: AABB
var maschine: AABB


func bauen(werft: Neubau) -> void:
	_beginn(werft, "Alteisenmann", false)

	stil.bleche = FLICKEN.duplicate()
	stil.innen = [
		AE_WAND,
		AE_WAND_DUNKEL,
		AE_WAND_HELL,
		Color("505b60")
	]

	stil.boden = AE_BODEN
	stil.decke = AE_DECKE
	stil.spant = SCHWARZ
	stil.kante = ROST
	stil.akzent = SENF
	stil.raster = Vector2(1.56, 1.25)
	stil.innenraster = Vector2(1.48, 0.96)
	stil.bodenraster = Vector2(0.92, 1.36)
	stil.licht = Color(0.84, 0.92, 1.0)
	stil.lichtenergie = 1.95
	stil.lichtweite = 5.40

	innenmat = w.glattmaterial(0.84, 0.055, 0.012)

	_aufbau()
	_innenbleche()
	_arbeitsdeck()
	_bugkufen()
	_schrottanlage()
	_netze()

	# Die Kabine bleibt vollständig unmöbliert.
	# Im Kontor und Maschinenraum bleibt die Betriebstechnik.
	_kontor()
	_maschinenraum()

	_heckantrieb()
	_dach()
	_beleuchtung()
	_lichtstrom()

	w.start = Vector3(0, 1.55, 3.52)
	_kontrolle()


# ===========================================================================
# Grundformen
# ===========================================================================

static func _ae_stoff(
	k: MeshKit,
	c: Color,
	leuchten: float = 0.0
) -> void:
	if leuchten > 0.0:
		k.mat(c, 0.06, 0.22, clampf(leuchten, 0.0, 1.0))
	elif c in [AE_BLANK, AE_GUSS]:
		k.mat(c, 0.83, 0.39)
	elif c in [
		AE_WAND, AE_WAND_DUNKEL, AE_WAND_HELL,
		AE_PANZER, AE_BODEN, AE_DECKE
	]:
		k.mat(c, 0.76, 0.46)
	elif c in [AE_GRAPHIT, AE_GUMMI, SCHWARZ]:
		k.mat(c, 0.09, 0.79)
	elif c == AE_GLASS:
		k.mat(c, 0.24, 0.17)
	else:
		k.mat(c, 0.13, 0.71)


static func _ae_box(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.0,
	leuchten: float = 0.0
) -> void:
	_ae_stoff(k, c, leuchten)
	k.push(p)
	k.box(m, fase)
	k.pop()


static func _ae_rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 12,
	fase: float = 0.0,
	leuchten: float = 0.0
) -> void:
	_ae_stoff(k, c, leuchten)
	k.push_dir(p, achse.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _ae_bolzen(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r: float = 0.035
) -> void:
	var n: Vector3 = normal.normalized()
	var h: float = r * 0.28

	_ae_rad(
		k, p + n * h * 0.5,
		n, r * 1.32, h, AE_GUSS, 12
	)

	_ae_rad(
		k, p + n * (h + r * 0.31),
		n, r, r * 0.62, AE_BLANK, 6, r * 0.06
	)


static func _ae_rahmen(
	k: MeshKit,
	p: Vector3,
	b: Basis,
	breite: float,
	hoehe: float,
	rand: float,
	tiefe: float,
	c: Color
) -> void:
	var aussen: PackedVector2Array = MeshKit.round_rect(
		breite, hoehe, rand * 1.40, 3
	)

	var innen: PackedVector2Array = MeshKit.round_rect(
		breite - rand * 2.0,
		hoehe - rand * 2.0,
		rand * 0.40, 3
	)

	_ae_stoff(k, c)
	k.push_x(Transform3D(b, p))
	k.frame(aussen, innen, tiefe)
	k.pop()


static func _ae_seite(
	k: MeshKit,
	poly: PackedVector2Array,
	x0: float,
	x1: float,
	c: Color
) -> void:
	var b: Basis = Basis(
		Vector3.BACK, Vector3.UP, Vector3.LEFT
	)

	_ae_stoff(k, c)
	k.push_x(Transform3D(
		b, Vector3((x0 + x1) * 0.5, 0, 0)
	))
	k.extrude(poly, x1 - x0, 0.0)
	k.pop()


static func _ae_deck(
	k: MeshKit,
	poly: PackedVector2Array,
	y0: float,
	y1: float,
	c: Color
) -> void:
	var b: Basis = Basis(
		Vector3.RIGHT, Vector3.BACK, Vector3.DOWN
	)

	_ae_stoff(k, c)
	k.push_x(Transform3D(
		b, Vector3(0, (y0 + y1) * 0.5, 0)
	))
	k.extrude(poly, y1 - y0, 0.0)
	k.pop()


static func _ae_huelse(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	ra: float,
	ri: float,
	h: float,
	c: Color,
	n: int = 16
) -> void:
	_ae_stoff(k, c)
	k.push_dir(p, achse.normalized())

	k.lathe(PackedVector2Array([
		Vector2(ra, -h * 0.5),
		Vector2(ra, h * 0.5),
		Vector2(ri, h * 0.5),
		Vector2(ri, -h * 0.5),
		Vector2(ra, -h * 0.5)
	]), n, 25.0)

	k.pop()


func _ae_teil(
	id: String,
	k: MeshKit,
	p: Vector3,
	b: Basis = Basis.IDENTITY
) -> AABB:
	return w.netzteil(id, k, p, b, "#haut", blech)


# ===========================================================================
# Räume, Schotten und Innenverkleidung
# ===========================================================================

func _aufbau() -> void:
	kontor = _raum(
		"kontor", "Ankauf und Kontor",
		[
			[1.46, 4.80],
			[2.15, 4.80],
			[4.95, 4.80],
			[6.20, 4.80]
		],
		[0, 1, 0],
		[0, 1, 0]
	)

	kabine = _raum(
		"kabine", "Kabine des Händlers",
		[
			[6.40, 4.80],
			[7.16, 4.80],
			[9.30, 4.80],
			[10.05, 4.80]
		],
		[0, 1, 0],
		[0, 0, 0]
	)

	maschine = _raum(
		"maschine", "Maschinenraum",
		[
			[10.25, 4.80],
			[11.65, 4.80],
			[12.95, 4.52],
			[HECK, 4.16]
		],
		[0, 0, 0],
		[0, 0, 0],
		"schacht"
	)

	_abschluss(
		"bug_kontor", _vorn("kontor"),
		DECK_H, 1.46, "kontor", 3, true
	)

	_schott("kontor", "kabine")
	_schott("kabine", "maschine")

	_abschluss(
		"heck_maschine", _hinten("maschine"),
		HECK, HECK + T, "maschine", 0, true
	)


func _innenbleche() -> void:
	var m: Material = innenmat

	for e: Neubau.NbTeil in w._nb_teile:
		var innen: bool = (
			(e.id.begins_with("schale_") and e.id.ends_with("_innen"))
			or e.id.begins_with("schott_")
			or (
				e.id.begins_with("bug_kontor")
				and (
					e.id.ends_with("_pfosten")
					or e.id.ends_with("_ecke")
					or e.id.ends_with("_mittelsteg")
				)
			)
		)

		if not innen:
			continue

		for kind: Node in e.node.get_children():
			var mi: MeshInstance3D = kind as MeshInstance3D

			if mi != null:
				mi.material_override = m


# ===========================================================================
# Arbeitsdeck
# ===========================================================================

func _arbeitsdeck() -> void:
	var grenzen_x: Array[float] = [
		-BREITE, -3.76, -1.02, 1.02, 3.76, BREITE
	]

	var n: int = 9
	var dz: float = (DECK_H - BUG) / float(n)

	for i: int in range(n):
		var z0: float = BUG + i * dz
		var z1: float = BUG + (i + 1) * dz

		for j: int in range(grenzen_x.size() - 1):
			var c: Color = FLICKEN[
				posmod(i * 7 + j * 3, FLICKEN.size())
			]

			if j == 2:
				c = STAHL if i % 3 != 1 else PETROL

			_block(
				"deckplatte_%02d_%d" % [i, j],
				Vector3(grenzen_x[j], -0.24, z0),
				Vector3(grenzen_x[j + 1], 0, z1),
				c, "#haut", 0.012
			)

		_block(
			"querjoch_%02d" % i,
			Vector3(-BREITE, -0.56, z0 + 0.12),
			Vector3(BREITE, -0.24, z0 + 0.44),
			EISEN, "#haut", 0.018
		)

		for s: int in [-1, 1]:
			var tag: String = "%02d_%d" % [i, s]

			_block(
				"bordwand_" + tag,
				Vector3(s * BORD, 0, z0),
				Vector3(s * BREITE, 0.96, z1),
				FLICKEN[posmod(i + 3 * s, FLICKEN.size())],
				"#haut", 0.018
			)

			_block(
				"reling_" + tag,
				Vector3(s * BORD, 0.96, z0),
				Vector3(s * BREITE, 1.08, z1),
				SENF if i % 3 == 0 else EISEN,
				"#haut", 0.013
			)

			_block(
				"bordrippe_" + tag,
				Vector3(s * 5.10, 0, z0 + 0.28),
				Vector3(s * BORD, 0.92, z0 + 0.46),
				EISEN, "#haut", 0.012
			)

			_ae_bordwange(s, i, z0, z1)

		_ae_deckunterseite(i, z0, z1)

	for s: int in [-1, 1]:
		var tag: String = str(s)

		_block(
			"kiel_" + tag,
			Vector3(s * 2.12, -1.34, BUG),
			Vector3(s * 3.64, -0.56, DECK_H),
			ROST, "#haut", 0.055
		)

		_block(
			"kielsohle_" + tag,
			Vector3(s * 2.26, -1.53, BUG),
			Vector3(s * 3.50, -1.34, DECK_H),
			SCHWARZ, "#haut", 0.040
		)

		for i: int in range(5):
			var z: float = -14.90 + i * 3.30

			_block(
				"kielbeschlag_%d_%d" % [s, i],
				Vector3(s * 3.64, -1.27, z),
				Vector3(s * 3.80, -0.66, z + 1.32),
				SENF if i == 1 else EISEN,
				"#haut", 0.020
			)

		_ae_laengstraeger(s)
		_ae_hilfstriebwerk(s, 0, -13.46)
		_ae_hilfstriebwerk(s, 1, -3.68)

	_block(
		"deckabschluss",
		Vector3(-5.08, -0.56, 0.70),
		Vector3(5.08, -0.24, DECK_H),
		EISEN
	)


func _ae_bordwange(
	s: int,
	i: int,
	z0: float,
	z1: float
) -> void:
	var ausladung: Array[float] = [
		0.19, 0.49, 0.72,
		0.38, 0.61, 0.36,
		0.76, 0.52, 0.25
	]

	var index: int = i if s < 0 else 8 - i
	var tief: float = ausladung[index]
	var l: float = z1 - z0
	var k: MeshKit = MeshKit.new()

	var basis: Basis = Basis(
		Vector3.RIGHT * float(s),
		Vector3.UP,
		Vector3.BACK * float(s)
	)

	_ae_deck(k, PackedVector2Array([
		Vector2(0, -l * 0.5 + 0.035),
		Vector2(tief * 0.52, -l * 0.5 + 0.035),
		Vector2(tief, -l * 0.5 + 0.31),
		Vector2(tief, l * 0.5 - 0.30),
		Vector2(tief * 0.65, l * 0.5 - 0.035),
		Vector2(0, l * 0.5 - 0.035)
	]), -0.51, -0.24,
		FLICKEN[posmod(i * 2 + s, FLICKEN.size())])

	_ae_box(
		k, Vector3(0.075, -0.12, 0),
		Vector3(0.15, 0.24, l - 0.17),
		AE_GUSS, 0.008
	)

	var aussen: Basis = Basis(
		Vector3.FORWARD, Vector3.UP, Vector3.RIGHT
	)

	_ae_rahmen(
		k, Vector3(tief + 0.025, -0.375, 0),
		aussen, l - 0.76, 0.218, 0.036, 0.05, AE_GUSS
	)

	_ae_box(
		k, Vector3(tief + 0.009, -0.375, 0),
		Vector3(0.018, 0.126, l - 0.87),
		AE_GRAPHIT, 0.003
	)

	for t: float in AE_SEITEN:
		_ae_bolzen(
			k,
			Vector3(
				tief + 0.05, -0.375,
				t * (l - 0.796) * 0.5
			),
			Vector3.RIGHT, 0.012
		)

	_ae_teil(
		"seitenpanzer_%02d_%d" % [i, s],
		k, Vector3(s * BREITE, 0, (z0 + z1) * 0.5),
		basis
	)


func _ae_deckunterseite(
	i: int,
	z0: float,
	z1: float
) -> void:
	var k: MeshKit = MeshKit.new()
	var ende: float = minf(z1 - 0.12, 0.67)
	var z: float = (z0 + 0.50 + ende) * 0.5
	var tiefe: float = ende - z0 - 0.50

	var bodenbasis: Basis = Basis(
		Vector3.RIGHT, Vector3.BACK, Vector3.DOWN
	)

	_ae_rahmen(
		k, Vector3(0, -0.293, 0),
		bodenbasis, 1.75, tiefe, 0.095, 0.106, AE_GUSS
	)

	_ae_box(
		k, Vector3(0, -0.259, 0),
		Vector3(1.49, 0.038, tiefe - 0.25),
		AE_GRUND if i % 3 != 0 else PETROL, 0.009
	)

	for j: int in range(5):
		_ae_box(
			k, Vector3(-0.54 + float(j) * 0.27, -0.291, 0),
			Vector3(0.075, 0.026, tiefe - 0.39),
			SCHWARZ, 0.005
		)

	for sx: float in AE_SEITEN:
		for sz: float in AE_SEITEN:
			_ae_bolzen(
				k,
				Vector3(
					sx * 0.827, -0.346,
					sz * (tiefe * 0.5 - 0.17)
				),
				Vector3.DOWN, 0.023
			)

	_ae_teil("deckkassette_%02d" % i, k, Vector3(0, 0, z))


func _ae_laengstraeger(s: int) -> void:
	var k: MeshKit = MeshKit.new()
	var l: float = DECK_H - BUG

	_ae_box(
		k, Vector3(0, -0.625, 0),
		Vector3(0.66, 0.13, l), AE_GUSS, 0.012
	)

	_ae_box(
		k, Vector3(0, -0.925, 0),
		Vector3(0.16, 0.47, l), ROST
	)

	_ae_box(
		k, Vector3(0, -1.225, 0),
		Vector3(0.60, 0.13, l), AE_BLANK, 0.012
	)

	for i: int in range(10):
		var z: float = -8.10 + float(i) * 1.80

		for t: float in AE_SEITEN:
			_ae_box(
				k, Vector3(t * 0.18, -0.925, z),
				Vector3(0.20, 0.47, 0.074),
				SENF if i in [1, 7] else AE_GUSS
			)

	_ae_teil(
		"fugenstahl_%d" % s,
		k, Vector3(s * 4.62, 0, (BUG + DECK_H) * 0.5)
	)


func _ae_hilfstriebwerk(
	s: int,
	nummer: int,
	z: float
) -> void:
	var k: MeshKit = MeshKit.new()

	_ae_box(
		k, Vector3(0, -0.070, 0),
		Vector3(1.02, 0.14, 1.30), AE_GUSS, 0.021
	)

	_ae_rad(
		k, Vector3(0, -0.205, 0),
		Vector3.UP, 0.445, 0.13, ROST, 20, 0.012
	)

	_ae_huelse(
		k, Vector3(0, -0.415, 0),
		Vector3.UP, 0.414, 0.324, 0.29, AE_BLANK, 20
	)

	_ae_rad(
		k, Vector3(0, -0.286, 0),
		Vector3.UP, 0.309, 0.032, AE_GRAPHIT, 20
	)

	_ae_rad(
		k, Vector3(0, -0.315, 0),
		Vector3.UP, 0.235, 0.026, AE_GLUT, 20, 0.0, 0.64
	)

	_ae_rad(
		k, Vector3(0, -0.337, 0),
		Vector3.UP, 0.151, 0.018, AE_GLUTKERN, 16, 0.0, 0.84
	)

	for sx: float in AE_SEITEN:
		for sz: float in AE_SEITEN:
			_ae_bolzen(
				k, Vector3(sx * 0.395, -0.14, sz * 0.50),
				Vector3.DOWN, 0.037
			)

	_ae_teil(
		"hilfstriebwerk_%d_%d" % [s, nummer],
		k, Vector3(s * 2.88, -1.53, z)
	)


# ===========================================================================
# Bugkufen und Leuchten
# ===========================================================================

func _bugkufen() -> void:
	for s: int in [-1, 1]:
		var x: float = s * 2.88
		var tag: String = str(s)

		w.prisma_x(
			"rammkufe_" + tag,
			x - 0.76, x + 0.76,
			PackedVector2Array([
				Vector2(-18.32, -0.91),
				Vector2(BUG, -1.34),
				Vector2(BUG, -0.56),
				Vector2(-18.32, 0.30)
			]),
			ZIEGEL, blech, 0.024
		)

		_block(
			"rammschuh_" + tag,
			Vector3(x - 0.83, -0.96, -18.60),
			Vector3(x + 0.83, 0.38, -18.32),
			SCHWARZ, "#haut", 0.045
		)

		_block(
			"rammstreifen_" + tag,
			Vector3(x - 0.67, -0.39, -18.68),
			Vector3(x + 0.67, -0.17, -18.60),
			SENF, "#haut", 0.012
		)

		_ae_bugbeschlag(s, x)

		if s < 0:
			_ae_buglicht(x)

	_block(
		"bugtritt",
		Vector3(-1.0, -0.24, -17.32),
		Vector3(1.0, 0.0, BUG), STAHL
	)


func _ae_bugbeschlag(s: int, x: float) -> void:
	var k: MeshKit = MeshKit.new()

	var poly: PackedVector2Array = PackedVector2Array([
		Vector2(-18.18, -0.798),
		Vector2(-16.46, -1.151),
		Vector2(-16.46, -0.635),
		Vector2(-18.18, 0.085)
	])

	var x0: float = minf(s * 0.76, s * 0.875)
	var x1: float = maxf(s * 0.76, s * 0.875)

	_ae_seite(k, poly, x0, x1, AE_GUSS)

	var n: Vector3 = Vector3.RIGHT * float(s)

	_ae_rad(
		k, Vector3(s * 0.925, -0.536, -17.68),
		n, 0.252, 0.10, SENF, 16, 0.009
	)

	_ae_rad(
		k, Vector3(s * 0.998, -0.536, -17.68),
		n, 0.169, 0.046, AE_GRAPHIT, 16
	)

	for j: int in range(6):
		var a: float = TAU * float(j) / 6.0

		_ae_bolzen(
			k,
			Vector3(
				s * 0.975,
				-0.536 + sin(a) * 0.207,
				-17.68 + cos(a) * 0.207
			),
			n, 0.020
		)

	_ae_teil("armaufnahme_%d" % s, k, Vector3(x, 0, 0))


func _ae_buglicht(x: float) -> void:
	var k: MeshKit = MeshKit.new()
	var laengs: Vector3 = Vector3(0, -0.86, 2.02).normalized()
	var normal: Vector3 = laengs.cross(Vector3.RIGHT).normalized()
	var basis: Basis = Basis(Vector3.RIGHT, -laengs, normal)

	var z: float = -17.91
	var y: float = 0.30 - (z + 18.32) * 0.86 / 2.02

	_ae_box(
		k, Vector3(0, 0, 0.025),
		Vector3(1.36, 0.36, 0.05), ROST, 0.008
	)

	_ae_rahmen(
		k, Vector3(0, 0, 0.105),
		Basis.IDENTITY, 1.32, 0.326,
		0.046, 0.11, AE_GUSS
	)

	_ae_box(
		k, Vector3(0, 0, 0.066),
		Vector3(1.205, 0.211, 0.032),
		AE_GRAPHIT, 0.004
	)

	for i: int in range(7):
		var xx: float = -0.510 + float(i) * 0.170

		_ae_rad(
			k, Vector3(xx, 0, 0.094),
			Vector3.BACK, 0.072, 0.024,
			AE_BLANK, 12, 0.002
		)

		_ae_rad(
			k, Vector3(xx, 0, 0.119),
			Vector3.BACK, 0.056, 0.026,
			AE_HONIG if i in [0, 1, 5, 6] else AE_LICHT,
			16, 0.004, 0.88
		)

	_ae_teil("buglichtleiste_bb", k, Vector3(x, y, z), basis)


# ===========================================================================
# Magnetportale und Sortieranlage
# ===========================================================================

func _magnetportal(
	s: int,
	z: float,
	hoehe: float,
	farbe: Color
) -> void:
	var x: float = s * 3.02
	var tag: String = "bb" if s < 0 else "sb"

	var mulde: AABB = _boden(
		"mulde_" + tag, "ut_sortiermulde",
		x, z, Vector3.FORWARD,
		Vector3(3.34, 1.87, 4.90), "#haut"
	)

	var decke: float = maxf(hoehe, mulde.end.y + 2.30)

	for j: int in [-1, 1]:
		var px: float = x + j * 1.90

		var fuss: AABB = _kasten(
			"portalfuss_%s_%d" % [tag, j],
			Vector3(px, 0.115, z),
			Vector3(0.34, 0.23, 1.30),
			SCHWARZ
		)

		_block(
			"portalpfosten_%s_%d" % [tag, j],
			Vector3(px - 0.13, fuss.end.y, z - 0.38),
			Vector3(px + 0.13, decke, z + 0.38),
			farbe, "#haut", 0.022
		)

		for i: int in range(3):
			var y: float = 0.62 + i * 0.85

			_block(
				"portalwarnung_%s_%d_%d" % [tag, j, i],
				Vector3(px - 0.13, y, z - 0.44),
				Vector3(px + 0.13, y + 0.20, z - 0.38),
				SENF, "#haut", 0.008
			)

		var k: MeshKit = MeshKit.new()

		_ae_box(
			k, Vector3(0, -0.245, 0.035),
			Vector3(0.215, 0.49, 0.07),
			AE_GUSS, 0.008
		)

		for sy: float in [-0.12, -0.37]:
			_ae_bolzen(
				k, Vector3(0, sy, 0.07),
				Vector3.BACK, 0.035
			)

		_ae_teil(
			"portalknoten_%s_%d" % [tag, j],
			k, Vector3(px, decke, z + 0.38)
		)

	var traeger: AABB = _kasten(
		"portalbruecke_" + tag,
		Vector3(x, decke + 0.19, z),
		Vector3(4.14, 0.38, 2.04),
		farbe, "#haut", 0.032
	)

	_kasten(
		"portalholm_" + tag,
		Vector3(x, traeger.end.y + 0.12, z),
		Vector3(4.04, 0.24, 0.48), SCHWARZ
	)

	_ae_portalhaut(tag, x, z, traeger.end.y)

	var magnet: AABB = _ware(
		"magnet_" + tag, "ut_magnetbuegel",
		Vector3(x, decke, z),
		Vector3.DOWN, Vector3.FORWARD,
		Vector3(3.38, 2.04, 1.94), "#haut"
	)

	w.freiraum(
		"hubraum_" + tag,
		Neubau.grenzen(
			Vector3(x - 1.46, mulde.end.y + 0.035, z - 0.74),
			Vector3(x + 1.46, magnet.position.y - 0.035, z + 0.74)
		)
	)

	_strom("magnet_" + tag, "Sortiermagnet " + tag.to_upper())

	var lampenname: String = "decklicht_" + tag

	w.arbeitslicht(
		lampenname,
		traeger, Vector3.FORWARD, Vector3.ZERO,
		"arbeitsdeck", Color(1.0, 0.89, 0.70)
	)

	if not licht.has("arbeitsdeck"):
		licht["arbeitsdeck"] = lampenname


func _ae_portalhaut(
	tag: String,
	x: float,
	z: float,
	y: float
) -> void:
	var k: MeshKit = MeshKit.new()
	var oben: Basis = Basis(
		Vector3.RIGHT, Vector3.FORWARD, Vector3.UP
	)

	for sz: float in AE_SEITEN:
		for i: int in range(3):
			var xx: float = float(i - 1) * 1.30

			_ae_rahmen(
				k, Vector3(xx, 0.041, sz * 0.625),
				oben, 1.20, 0.58, 0.069, 0.082, AE_GUSS
			)

			_ae_box(
				k, Vector3(xx, 0.017, sz * 0.625),
				Vector3(1.01, 0.034, 0.39),
				PETROL if i == 1 else AE_GRUND, 0.006
			)

			for sx: float in AE_SEITEN:
				_ae_bolzen(
					k,
					Vector3(xx + sx * 0.565, 0.082, sz * 0.625),
					Vector3.UP, 0.021
				)

	_ae_teil("portalhaut_" + tag, k, Vector3(x, y, z))


func _schrottanlage() -> void:
	_magnetportal(-1, -12.88, 4.45, ZIEGEL)
	_magnetportal(1, -9.48, 4.96, PETROL)

	_boden(
		"presse", "ut_schrottballenpresse",
		3.02, -14.54, Vector3.LEFT,
		Vector3(3.90, 4.60, 3.16), "#haut"
	)

	_boden(
		"scanner", "ut_materialscanner",
		-3.02, -8.16, Vector3.RIGHT,
		Vector3(3.70, 3.20, 3.02), "#haut"
	)

	_boden(
		"waage", "ut_traegheitswaage",
		-3.02, -4.72, Vector3.RIGHT,
		Vector3(3.72, 2.30, 3.02), "#haut"
	)

	_boden(
		"auslage", "ut_auslage_stase",
		3.02, -4.72, Vector3.LEFT,
		Vector3(3.72, 2.50, 3.48), "#haut"
	)

	_boden(
		"preistafel", "ut_preistafel_klapp",
		-3.02, -1.29, Vector3.FORWARD,
		Vector3(3.68, 2.90, 2.55), "#haut"
	)

	_boden(
		"schrottkiste", "ut_werkzeugkiste_gross",
		3.02, -1.25, Vector3.LEFT,
		Vector3(3.32, 1.40, 2.42), "#haut"
	)

	_strom("presse", "Schrottballenpresse")
	_strom("scanner", "Materialscanner")
	_strom("waage", "Trägheitswaage")
	_strom("auslage", "Staseauslage")
	_strom("preistafel", "Ankaufspreise")


func _netze() -> void:
	var gross: float = w.mass("ut_fangnetz_voll").size.x + 0.46
	var klein: float = w.mass("ut_fangnetz_klein").size.x + 0.46
	var platz: float = DECK_H - BUG - 0.70

	if gross + klein + 0.60 <= platz:
		for s: int in [-1, 1]:
			var vorne: bool = s < 0

			var zg: float = (
				BUG + 0.35 + gross * 0.5
				if vorne
				else DECK_H - 0.35 - gross * 0.5
			)

			var zk: float = (
				DECK_H - 0.35 - klein * 0.5
				if vorne
				else BUG + 0.35 + klein * 0.5
			)

			_fangnetz(
				"fangnetz_gross_%d" % s,
				"ut_fangnetz_voll",
				s, BREITE, zg, 0.70, EISEN
			)

			_fangnetz(
				"fangnetz_klein_%d" % s,
				"ut_fangnetz_klein",
				s, BREITE, zk, 0.70, ROST
			)
	else:
		_fangnetz(
			"fangnetz_gross_bb", "ut_fangnetz_voll",
			-1.0, BREITE, -7.65, 0.70, EISEN
		)

		_fangnetz(
			"fangnetz_klein_sb", "ut_fangnetz_klein",
			1.0, BREITE, -7.65, 0.70, ROST
		)


# ===========================================================================
# Betriebliche Technik im Kontor
#
# Die bisherigen Geräte bleiben mit ihren ursprünglichen Positionen
# und Ausrichtungen erhalten. Die Kasse erhält ausschließlich eine
# kompakte technische Aufnahme anstelle der vollständigen Theke.
# ===========================================================================

func _kontor() -> void:
	# Bisherige Position der Kasse:
	# Plattenmitte (-2.68, 1.0575, 3.20), Versatz X = -0.69.
	# Die Montagehöhe der Kassenunterseite bleibt bei 1.105 m.
	var kassen_x: float = -3.37
	var kassen_z: float = 3.20

	_block(
		"kontorsockel",
		Vector3(kassen_x - 0.32, 0.0, kassen_z - 0.29),
		Vector3(kassen_x + 0.32, 1.01, kassen_z + 0.29),
		AE_PANZER, "kontor", 0.018
	)

	var platte: AABB = _block(
		"kontorplatte",
		Vector3(kassen_x - 0.57, 1.01, kassen_z - 0.43),
		Vector3(kassen_x + 0.57, 1.105, kassen_z + 0.43),
		AE_GUSS, "kontor", 0.012
	)

	_auf(
		"handelskasse", "ut_kassenapparat", platte,
		Vector3.ZERO,
		Vector3(1.06, 0.84, 0.78),
		"kontor", Vector3.BACK
	)

	_boden(
		"fahrstand", "s_steuerpult",
		2.72, 2.36, Vector3.BACK,
		Vector3(2.95, 1.70, 1.42), "kontor"
	)

	_boden(
		"rechner", "f_rechner",
		3.42, 5.43, Vector3.FORWARD,
		Vector3(1.48, 2.74, 1.10), "kontor"
	)

	_strom("handelskasse", "Ankaufskasse")
	_strom("fahrstand", "Fahrstand")
	_strom("rechner", "Handelsrechner")


# ===========================================================================
# Maschinenraum
#
# Die zentrale Energieversorgung bleibt erhalten.
# Werkstatteinrichtung und lose Ausrüstung entfallen.
# ===========================================================================

func _maschinenraum() -> void:
	_hauptstrom("maschine", "Alteisenmann")


# ===========================================================================
# Heckantrieb
# ===========================================================================

func _heckantrieb() -> void:
	var z: float = HECK + T

	_block(
		"schubholm",
		Vector3(-5.07, 0.48, z),
		Vector3(5.07, 2.66, z + 0.48),
		SCHWARZ, "#haut", 0.062
	)

	for s: int in [-1, 1]:
		var x: float = s * 3.31
		var tag: String = "bb" if s < 0 else "sb"

		_kasten(
			"motorlager_" + tag,
			Vector3(x, 1.57, z + 0.70),
			Vector3(2.96, 2.58, 0.44),
			ROST if s < 0 else PETROL,
			"#haut", 0.060
		)

		_motor(
			"triebwerk_" + tag,
			x, 1.57, z + 0.92,
			1.24, 1.80,
			ZIEGEL if s < 0 else STAHL
		)

		_block(
			"heckschutz_" + tag,
			Vector3(x - 1.62, 2.86, z + 0.48),
			Vector3(x + 1.62, 3.10, z + 2.19),
			EISEN, "#haut", 0.032
		)

		_ae_schubkasten(s, tag, z)

	_ae_schaufelabschluss(z)


func _ae_schubkasten(
	s: int,
	tag: String,
	z: float
) -> void:
	var k: MeshKit = MeshKit.new()
	var innen_x: float = 5.07
	var aussen_x: float = 6.53
	var x: float = (innen_x + aussen_x) * 0.5

	_ae_box(
		k, Vector3(s * x, 1.57, 0.24),
		Vector3(1.46, 1.94, 0.48),
		ROST if s < 0 else PETROL, 0.035
	)

	_ae_rahmen(
		k, Vector3(s * x, 1.57, 1.45),
		Basis.IDENTITY,
		1.46, 1.94, 0.155, 1.94, AE_GUSS
	)

	for j: int in range(3):
		var y: float = 1.12 + float(j) * 0.45

		_ae_box(
			k, Vector3(s * x, y, 0.511),
			Vector3(0.96, 0.34, 0.062),
			AE_GRAPHIT, 0.012
		)

		_ae_box(
			k, Vector3(s * x, y, 0.558),
			Vector3(0.79, 0.21, 0.032),
			AE_GLUT, 0.008, 0.54
		)

		_ae_box(
			k, Vector3(s * x, y, 0.584),
			Vector3(0.56, 0.083, 0.020),
			AE_GLUTKERN, 0.005, 0.76
		)

	_ae_rahmen(
		k, Vector3(s * x, 1.57, 2.515),
		Basis.IDENTITY,
		1.53, 2.01, 0.19, 0.19, AE_BLANK
	)

	for sy: float in AE_SEITEN:
		_ae_box(
			k, Vector3(s * x, 1.57 + sy * 0.225, 1.93),
			Vector3(1.15, 0.052, 0.70),
			AE_GRUND, 0.005
		)

	_ae_box(
		k, Vector3(s * x, 2.625, 1.35),
		Vector3(1.25, 0.17, 1.64), SCHWARZ, 0.018
	)

	for j: int in range(4):
		var zz: float = 0.72 + float(j) * 0.37

		_ae_box(
			k, Vector3(s * 6.585, 1.57, zz),
			Vector3(0.11, 1.56, 0.13),
			SENF if j == 1 else ROST, 0.009
		)

	var seitennormal: Vector3 = Vector3.RIGHT * float(s)

	for j: int in range(4):
		var zz: float = 0.72 + float(j) * 0.37

		for sy: float in AE_SEITEN:
			_ae_bolzen(
				k,
				Vector3(s * 6.64, 1.57 + sy * 0.62, zz),
				seitennormal, 0.039
			)

	_ae_teil("schubkasten_" + tag, k, Vector3(0, 0, z))


func _ae_schaufelabschluss(z: float) -> void:
	var k: MeshKit = MeshKit.new()

	_ae_seite(k, PackedVector2Array([
		Vector2(0.02, 0.48),
		Vector2(0.46, 0.48),
		Vector2(0.46, 0.08),
		Vector2(1.28, -0.32),
		Vector2(1.91, -0.39),
		Vector2(2.03, -0.60),
		Vector2(1.92, -0.76),
		Vector2(1.14, -0.69),
		Vector2(0.02, -0.14)
	]), -5.02, 5.02, ROST)

	_ae_box(
		k, Vector3(0, -0.855, 1.78),
		Vector3(10.36, 0.19, 0.28),
		AE_GUSS, 0.018
	)

	_ae_seite(k, PackedVector2Array([
		Vector2(1.64, -0.7348718),
		Vector2(1.92, -0.76),
		Vector2(1.64, -0.76)
	]), -4.98, 4.98, AE_GRUND)

	for i: int in range(9):
		var x: float = -4.56 + float(i) * 1.14

		_ae_seite(k, PackedVector2Array([
			Vector2(1.92, -0.78),
			Vector2(2.26, -0.78),
			Vector2(2.59, -0.89),
			Vector2(2.59, -1.025),
			Vector2(2.37, -1.09),
			Vector2(1.92, -0.94)
		]), x - 0.42, x + 0.42,
			AE_BLANK if i % 3 != 1 else AE_GUSS)

		for sx: float in AE_SEITEN:
			_ae_bolzen(
				k, Vector3(x + sx * 0.25, -0.953, 2.59),
				Vector3.BACK, 0.036
			)

	for s: float in AE_SEITEN:
		var x0: float = minf(s * 5.02, s * 5.18)
		var x1: float = maxf(s * 5.02, s * 5.18)

		_ae_seite(k, PackedVector2Array([
			Vector2(0.10, 0.40),
			Vector2(0.43, 0.40),
			Vector2(1.95, -0.28),
			Vector2(2.08, -0.49),
			Vector2(1.92, -0.72),
			Vector2(1.18, -0.65),
			Vector2(0.10, -0.12)
		]), x0, x1, SENF)

	_ae_teil("schaufelabschluss", k, Vector3(0, 0, z))


# ===========================================================================
# Dach und Kanzel
# ===========================================================================

func _dach() -> void:
	var y: float = H + T

	_ae_fensterhaube(y)
	_ae_dachabschluss(y)
	_ae_dachfelder(y)

	_kasten(
		"mastfuss",
		Vector3(-2.78, y + 0.15, 4.64),
		Vector3(1.38, 0.30, 1.62), ROST
	)

	var mast: AABB = _kasten(
		"reklamemast",
		Vector3(-2.78, y + 1.68, 4.64),
		Vector3(0.42, 2.76, 0.54), SENF
	)

	_ware(
		"lautsprecher", "ut_funkwerbung_lautsprecher",
		Neubau.flaeche(mast, Vector3.FORWARD),
		Vector3.FORWARD, Vector3.FORWARD,
		Vector3(2.50, 2.20, 1.75), "#haut"
	)

	_strom("lautsprecher", "Funkwerbung")

	_kasten(
		"mastkopf",
		Vector3(-2.78, mast.end.y + 0.11, 4.64),
		Vector3(1.20, 0.22, 0.68), SCHWARZ
	)

	_ae_antennen(y)
	_ae_dachelektrik(y)

	for i: int in range(3):
		_ae_filterbank(i, y)


func _ae_fensterhaube(y: float) -> void:
	var k: MeshKit = MeshKit.new()

	_ae_deck(k, PackedVector2Array([
		Vector2(-4.44, 0.16),
		Vector2(4.44, 0.16),
		Vector2(5.04, 0.62),
		Vector2(5.04, 1.82),
		Vector2(4.66, 2.08),
		Vector2(-4.66, 2.08),
		Vector2(-5.04, 1.82),
		Vector2(-5.04, 0.62)
	]), 0.0, 0.14, ROST)

	_ae_seite(k, PackedVector2Array([
		Vector2(0.16, 0.14),
		Vector2(0.16, 0.0),
		Vector2(0.08, -0.145),
		Vector2(-0.045, -0.145),
		Vector2(-0.045, -0.025),
		Vector2(0.055, 0.14)
	]), -4.44, 4.44, AE_GUSS)

	var oben: Basis = Basis(
		Vector3.RIGHT, Vector3.FORWARD, Vector3.UP
	)

	for i: int in range(5):
		var x: float = -3.48 + float(i) * 1.74

		_ae_rahmen(
			k, Vector3(x, 0.178, 1.08),
			oben, 1.60, 1.28, 0.073,
			0.076, AE_GUSS
		)

		_ae_box(
			k, Vector3(x, 0.154, 1.08),
			Vector3(1.40, 0.028, 1.08),
			FLICKEN[(i + 2) % FLICKEN.size()], 0.006
		)

		for sx: float in AE_SEITEN:
			for sz: float in AE_SEITEN:
				_ae_bolzen(
					k,
					Vector3(
						x + sx * 0.763, 0.216,
						1.08 + sz * 0.49
					),
					Vector3.UP, 0.019
				)

	_ae_teil("kanzelvordach", k, Vector3(0, y, 0))

	for s: int in [-1, 1]:
		var seitenteil: MeshKit = MeshKit.new()

		_ae_deck(seitenteil, PackedVector2Array([
			Vector2(s * 4.36, 2.22),
			Vector2(s * 5.22, 2.22),
			Vector2(s * 5.47, 2.52),
			Vector2(s * 5.47, 4.77),
			Vector2(s * 5.20, 5.04),
			Vector2(s * 4.36, 5.04)
		]), 0.0, 0.105, EISEN)

		_ae_box(
			seitenteil,
			Vector3(s * 5.42, -0.068, 3.645),
			Vector3(0.10, 0.136, 2.25), ROST, 0.009
		)

		_ae_teil(
			"fensterdach_%d" % s,
			seitenteil, Vector3(0, y, 0)
		)


func _ae_dachabschluss(y: float) -> void:
	var k: MeshKit = MeshKit.new()

	_ae_seite(k, PackedVector2Array([
		Vector2(13.13, 0.0),
		Vector2(14.03, 0.0),
		Vector2(15.23, -0.21),
		Vector2(15.77, -0.37),
		Vector2(15.83, -0.16),
		Vector2(15.35, 0.09),
		Vector2(14.07, 0.30),
		Vector2(13.13, 0.30)
	]), -4.03, 4.03, AE_GRUND)

	for i: int in range(8):
		var x: float = -3.50 + float(i)

		_ae_seite(k, PackedVector2Array([
			Vector2(15.77, -0.37),
			Vector2(15.83, -0.16),
			Vector2(16.13, -0.20),
			Vector2(16.26, -0.35),
			Vector2(16.22, -0.47),
			Vector2(15.94, -0.47)
		]), x - 0.405, x + 0.405,
			AE_BLANK if i % 3 != 0 else SENF)

	for s: float in AE_SEITEN:
		var a: float = minf(s * 4.03, s * 4.19)
		var b: float = maxf(s * 4.03, s * 4.19)

		_ae_seite(k, PackedVector2Array([
			Vector2(13.38, 0.01),
			Vector2(14.03, 0.01),
			Vector2(15.77, -0.37),
			Vector2(15.83, -0.16),
			Vector2(15.34, 0.17),
			Vector2(14.10, 0.43),
			Vector2(13.38, 0.25)
		]), a, b, ZIEGEL)

	var oben: Basis = Basis(
		Vector3.RIGHT, Vector3.FORWARD, Vector3.UP
	)

	for i: int in range(4):
		var x: float = -2.91 + float(i) * 1.94

		_ae_rahmen(
			k, Vector3(x, 0.34, 13.59),
			oben, 1.73, 0.70, 0.075, 0.08, AE_GUSS
		)

		_ae_box(
			k, Vector3(x, 0.314, 13.59),
			Vector3(1.52, 0.028, 0.49),
			FLICKEN[i], 0.006
		)

	_ae_teil("dachschaufel", k, Vector3(0, y, 0))


func _ae_dachfelder(y: float) -> void:
	var oben: Basis = Basis(
		Vector3.RIGHT, Vector3.FORWARD, Vector3.UP
	)

	for s: int in [-1, 1]:
		for j: int in range(2):
			var k: MeshKit = MeshKit.new()
			var z: float = 6.89 + float(j) * 1.71
			var x: float = s * 3.54

			_ae_rahmen(
				k, Vector3(0, 0.048, 0),
				oben, 1.76, 1.50, 0.105, 0.096, AE_GUSS
			)

			_ae_box(
				k, Vector3(0, 0.018, 0),
				Vector3(1.48, 0.036, 1.22),
				FLICKEN[posmod(j + s * 2, FLICKEN.size())],
				0.010
			)

			for i: int in range(4):
				_ae_box(
					k, Vector3(0, 0.051, -0.42 + i * 0.28),
					Vector3(1.17, 0.030, 0.068),
					AE_GRUND, 0.006
				)

			for sx: float in AE_SEITEN:
				for sz: float in AE_SEITEN:
					_ae_bolzen(
						k,
						Vector3(sx * 0.827, 0.096, sz * 0.59),
						Vector3.UP, 0.025
					)

			_ae_teil(
				"dachkassette_%d_%d" % [s, j],
				k, Vector3(x, y, z)
			)


# ===========================================================================
# Antennenarray und elektrische Dachgeräte
# ===========================================================================

func _ae_antennen(y: float) -> void:
	var k: MeshKit = MeshKit.new()

	_ae_box(
		k, Vector3(0, 0.095, 0),
		Vector3(3.32, 0.19, 1.32), PETROL, 0.025
	)

	_ae_box(
		k, Vector3(0, 0.30, 0),
		Vector3(3.06, 0.22, 0.43), AE_GUSS, 0.018
	)

	for s: float in AE_SEITEN:
		for t: float in AE_SEITEN:
			_ae_bolzen(
				k, Vector3(s * 1.43, 0.19, t * 0.485),
				Vector3.UP, 0.055
			)

	var hoehen: Array[float] = [1.32, 2.02, 2.68, 1.87, 1.08]

	for i: int in range(5):
		var x: float = -1.20 + float(i) * 0.60
		var h: float = hoehen[i]

		_ae_rad(
			k, Vector3(x, 0.485, 0),
			Vector3.UP, 0.135, 0.15,
			ROST if i % 2 == 0 else SENF, 12, 0.008
		)

		_ae_rad(
			k, Vector3(x, 0.635, 0),
			Vector3.UP, 0.093, 0.15, AE_GUMMI, 12
		)

		_ae_rad(
			k, Vector3(x, 0.71 + h * 0.5, 0),
			Vector3.UP, 0.037, h, AE_BLANK, 10
		)

		_ae_rad(
			k, Vector3(x, 0.755 + h, 0),
			Vector3.UP, 0.051, 0.09,
			AE_ROT if i == 2 else AE_GRAPHIT,
			10, 0.004, 0.68 if i == 2 else 0.0
		)

	for s: float in AE_SEITEN:
		_ae_box(
			k, Vector3(s * 0.89, 0.285, -0.43),
			Vector3(0.63, 0.19, 0.31), AE_GRUND, 0.014
		)

		_ae_box(
			k, Vector3(s * 0.89, 0.285, -0.597),
			Vector3(0.45, 0.082, 0.024), AE_GLASS, 0.004
		)

		for i: int in range(3):
			_ae_box(
				k,
				Vector3(s * 0.89 - 0.13 + i * 0.13, 0.285, -0.616),
				Vector3(0.072, 0.035, 0.014),
				AE_GRUEN if i < 2 else AE_HONIG,
				0.002, 0.57
			)

	_ae_teil("antennenarray", k, Vector3(1.89, y, 4.08))


func _ae_dachelektrik(y: float) -> void:
	var k: MeshKit = MeshKit.new()
	var oben: Basis = Basis(
		Vector3.RIGHT, Vector3.FORWARD, Vector3.UP
	)

	_ae_box(
		k, Vector3(0, 0.085, 0),
		Vector3(3.95, 0.17, 2.86), ROST, 0.030
	)

	for s: int in [-1, 1]:
		var x: float = s * 0.94
		var h: float = 0.56 if s < 0 else 0.38

		_ae_box(
			k, Vector3(x, 0.17 + h * 0.5, 0.17),
			Vector3(1.56, h, 1.96),
			PETROL if s < 0 else AE_GRUND, 0.026
		)

		_ae_rahmen(
			k, Vector3(x, 0.17 + h + 0.043, 0.17),
			oben, 1.46, 1.85, 0.09, 0.086, AE_GUSS
		)

		_ae_box(
			k, Vector3(x, 0.17 + h + 0.016, 0.17),
			Vector3(1.21, 0.032, 1.59),
			AE_GRAPHIT, 0.008
		)

		for i: int in range(8):
			var xx: float = x - 0.49 + float(i) * 0.14

			_ae_box(
				k, Vector3(xx, 0.17 + h + 0.084, 0.17),
				Vector3(0.046, 0.104, 1.38),
				AE_BLANK, 0.005
			)

		_ae_box(
			k, Vector3(x, 0.17 + h * 0.5, -0.845),
			Vector3(1.06, 0.235, 0.07),
			SCHWARZ, 0.009
		)

		for j: int in range(4):
			_ae_rad(
				k,
				Vector3(
					x - 0.33 + float(j) * 0.22,
					0.17 + h * 0.5, -0.897
				),
				Vector3.FORWARD, 0.056, 0.034,
				AE_GRUEN if j < 3 else AE_HONIG,
				12, 0.004, 0.53
			)

	_ae_teil("dachelektrik", k, Vector3(0, y, 8.04))


# ===========================================================================
# Flache Filterbänke
# ===========================================================================

func _ae_filterbank(i: int, y: float) -> void:
	var x: float = -2.55 + float(i) * 2.55
	var tag: String = str(i)
	var farbe: Color = FLICKEN[i + 2]
	var h: float = 0.48 if i == 1 else 0.37

	var sockel: AABB = _kasten(
		"abluftsockel_" + tag,
		Vector3(x, y + 0.095, 11.79),
		Vector3(2.12, 0.19, 2.36),
		EISEN, "#haut", 0.018
	)

	var k: MeshKit = MeshKit.new()

	_ae_box(
		k, Vector3(0, h * 0.5, 0.85),
		Vector3(1.90, h, 0.22), farbe, 0.012
	)

	for s: float in AE_SEITEN:
		_ae_seite(k, PackedVector2Array([
			Vector2(-1.03, 0),
			Vector2(0.74, 0),
			Vector2(0.74, h),
			Vector2(-0.67, h),
			Vector2(-1.03, h * 0.63)
		]), s * 0.86 - 0.09, s * 0.86 + 0.09, farbe)

	_ae_box(
		k, Vector3(0, 0.033, -0.145),
		Vector3(1.54, 0.066, 1.77),
		AE_GRAPHIT, 0.005
	)

	_ae_teil(
		"abluftkasten_" + tag,
		k, Vector3(x, sockel.end.y, 11.79)
	)

	for j: int in range(5):
		var z: float = 11.79 - 0.64 + float(j) * 0.29

		_kasten(
			"abluftlamelle_%d_%d" % [i, j],
			Vector3(
				x,
				sockel.end.y + 0.066 + (h - 0.066) * 0.5,
				z
			),
			Vector3(1.54, h - 0.066, 0.055),
			STAHL, "#haut", 0.006
		)

	var deckel: MeshKit = MeshKit.new()
	var oben: Basis = Basis(
		Vector3.RIGHT, Vector3.FORWARD, Vector3.UP
	)

	_ae_rahmen(
		deckel, Vector3(0, 0.054, 0.03),
		oben, 2.00, 1.48, 0.15, 0.108, SCHWARZ
	)

	for s: float in AE_SEITEN:
		for t: float in AE_SEITEN:
			_ae_bolzen(
				deckel,
				Vector3(s * 0.915, 0.108, 0.03 + t * 0.54),
				Vector3.UP, 0.031
			)

	_ae_teil(
		"abluftdeckel_" + tag,
		deckel, Vector3(x, sockel.end.y + h, 11.79)
	)


# ===========================================================================
# Beleuchtung und begehbare Bereiche
# ===========================================================================

func _beleuchtung() -> void:
	_lampe("licht_kontor_bb", "kontor", -2.50, 3.59)
	_lampe("licht_kontor_sb", "kontor", 2.48, 4.32)
	_lampe("licht_kabine", "kabine", 0.0, 8.24)
	_lampe("licht_maschine", "maschine", 0.0, 11.89)


func _kontrolle() -> void:
	w.freiraum(
		"arbeitsweg",
		Neubau.grenzen(
			Vector3(-0.73, 0.08, -17.20),
			Vector3(0.73, 2.16, 12.18)
		)
	)

	w.freiraum(
		"spielerstart",
		Neubau.kasten(w.start, Vector3.ONE * 0.82)
	)

	w.freiraum(
		"kontor_bediengang",
		Neubau.grenzen(
			Vector3(-1.05, 0.10, 3.83),
			Vector3(1.05, 2.12, 5.63)
		)
	)

	w.freiraum(
		"kabine_durchgang",
		Neubau.grenzen(
			Vector3(-0.78, 0.10, 6.61),
			Vector3(0.78, 2.12, 9.86)
		)
	)


# ===========================================================================
# Bauteilnamen
# ===========================================================================

static func namen() -> Dictionary:
	var n: Dictionary = grundnamen()

	n.merge({
		"deckplatte_": "Arbeitsdeckplatte",
		"querjoch_": "Deckquerträger",
		"bordwand_": "Schrottbordwand",
		"bordrippe_": "Bordwandstrebe",
		"reling_": "Schutzreling",
		"kiel_": "Lastkiel",
		"kielsohle_": "Kielsohle",
		"kielbeschlag_": "Kielbeschlag",
		"deckabschluss": "Deckabschluss",
		"rammkufe_": "Schrottfangkufe",
		"rammschuh_": "Rammschuh",
		"rammstreifen_": "Warnbeschlag",
		"bugtritt": "Einstiegsstufe",
		"portalfuss_": "Kranfuß",
		"portalpfosten_": "Kranstütze",
		"portalwarnung_": "Warnmarkierung",
		"portalbruecke_": "Magnetbrücke",
		"portalholm_": "Kranholm",
		"kontorsockel": "Tresensockel",
		"kontorplatte": "Schreibplatte",
		"handelskasse": "Ankaufskasse",
		"fahrstand": "Fahrstand",
		"rechner": "Handelsrechner",
		"heckschutz_": "Triebwerksschutz",
		"mastfuss": "Mastfuß",
		"reklamemast": "Reklamemast",
		"mastkopf": "Mastkopf",
		"abluftsockel_": "Filterlager",
		"abluftkasten_": "Abluftfilter",
		"abluftdeckel_": "Filterhaube",
		"abluftlamelle_": "Lüftungslamelle",
		"seitenpanzer_": "Ausgestellte Schrottfangwange",
		"deckkassette_": "Wartungskassette des Arbeitsdecks",
		"fugenstahl_": "Geschweißter Längsträger",
		"hilfstriebwerk_": "Unterflur-Rangierdüse",
		"armaufnahme_": "Anbauplatte für Greifarm",
		"buglichtleiste_bb": "Eingefasste Bugleuchten",
		"portalknoten_": "Knotenblech der Magnetbrücke",
		"portalhaut_": "Wartungsdeckel der Magnetbrücke",
		"schubholm": "Schubquerträger",
		"motorlager_": "Triebwerkslager",
		"schubkasten_": "Äußerer Stahl-Schubkasten",
		"schaufelabschluss": "Heckschaufel mit Verschleißzähnen",
		"kanzelvordach": "Vorgezogene Kanzelhaube",
		"fensterdach_": "Seitliches Regenschutzblech",
		"dachschaufel": "Gezahnter Dachabschluss",
		"dachkassette_": "Eingelassene Dachkassette",
		"antennenarray": "Mehrfachantenne des Händlers",
		"dachelektrik": "Elektrischer Dachschaltschrank",
		"ut_sortiermulde": "Sortiermulde",
		"ut_magnetbuegel": "Magnetbügel",
		"ut_schrottballenpresse": "Schrottballenpresse",
		"ut_materialscanner": "Materialscanner",
		"ut_traegheitswaage": "Trägheitswaage",
		"ut_auslage_stase": "Staseauslage",
		"ut_preistafel_klapp": "Klappbare Preistafel",
		"ut_funkwerbung_lautsprecher": "Werbelautsprecher",
		"ut_kassenapparat": "Ankaufskasse",
		"ut_werkzeugkiste_gross": "Werkzeugkiste"
	}, true)

	return n

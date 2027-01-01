extends RefCounted

## HYDROTECHNISCHE PRÜFKAMMER W 03
## Lichte Maße 9 × 5 × 7 m
## Boden Y = 0
## Prüffeld -Z · Ausstieg +Z · Rohrwand -X

const EMAILLE := Color("d9dfd6")
const KREIDE := Color("e9e9d8")
const PETROL := Color("25545b")
const BLAU := Color("35747b")
const HELLBLAU := Color("6eb5b6")
const GRAPHIT := Color("344850")
const DUNKEL := Color("24363e")
const EISEN := Color("536366")
const STAHL := Color("a3b2b1")
const ALU := Color("c5ceca")
const MESSING := Color("b08c54")
const GUMMI := Color("242e31")
const GELB := Color("efbd43")
const ORANGE := Color("da6a32")
const ROT := Color("b8392d")
const HONIG := Color("ffac38")
const OPAL := Color("74f1df")
const LICHT := Color("efffff")
const WARM := Color("fff1d2")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const RAUM := "wasserkammer"

const HALB_X := 4.50
const HALB_Z := 3.50
const H := 5.00
const T := 0.20

const TANK_BB := Vector3(-3.0, 0, 1.5)
const TANK_SB := Vector3(3.0, 0, 1.5)

const PROBE_A := Vector3(0.430, 1.720, -2.755)
const PROBE_B := Vector3(1.870, 1.720, -2.755)

var w: Neubau
var stil: Neubau.Baustil

var innen: Material
var blech: Material
var metall: Material


static func namen() -> Dictionary:
	return {
		"wk_boden": "Wasserdichter Kammerboden",
		"wk_decke": "Deckenblech der Wasserkammer",
		"wk_rohrwand": "Montagewand für Sichtrohre",
		"wk_messwand": "Pegelwand",
		"wk_stirn": "Elektrische Prüfwand",
		"wk_heck": "Außenwand der Wasserkammer",
		"wk_sturz": "Sturz des Außeneinstiegs",
		"wk_einstieg": "Einstiegsrahmen",
		"wk_griff": "Haltegriff am Außeneinstieg",
		"wk_marke": "Eingelassene Pegelmarke",
		"wk_skala": "Messlatte der Prüfkammer",
		"wk_warnfeld": "Sicherheitsmarkierung",
		"wk_teilerfuss": "Fuß der Abrisskante",
		"wk_teiler": "Abrisskante für Wasser",
		"wk_akku": "Bordspeicher der Prüfkammer",
		"wk_verteiler": "Elektrischer Prüfverteiler",
		"wk_probe": "Warnleuchte der Leitfähigkeitsprobe",
		"wk_licht_bb": "Linke Hallenleuchte",
		"wk_licht_sb": "Rechte Hallenleuchte",
		"wk_kabel_probe": "Freie Prüflitze",
		"wk_kabel_akku": "Hauptzuleitung",
		"wk_kabel_licht": "Beleuchtungsleitung",
		"wk_": "Bauteil der Wasserkammer",
		"leitung_strom": "Stromleitung",
		"leitung_daten": "Datenleitung",
		"leitung_wasser": "Wasserrohr",
		"stecker": "Kabelstecker",
		"schelle": "Kabelschelle"
	}


func bauen(werft: Neubau) -> void:
	w = werft
	w.echte_leitungen()

	w.plan.d.titel = "WASSERKAMMER · Hydrotechnischer Prüfstand W 03"
	w.start = Vector3(0.74, 1.42, 2.568)

	stil = Neubau.Baustil.new()
	stil.bleche = [PETROL, BLAU, EMAILLE]
	stil.innen = [EMAILLE, KREIDE, HELLBLAU]
	stil.boden = GRAPHIT
	stil.decke = KREIDE
	stil.spant = EISEN
	stil.kante = PETROL
	stil.akzent = GELB
	stil.glatt = true
	stil.lack = false
	stil.rost_jedes = 0
	stil.grime = 0.048
	stil.wear = 0.042
	stil.licht = Color("eaffff")
	stil.lichtenergie = 2.15
	stil.lichtweite = 7.5
	w.stil = stil

	innen = w.glattmaterial(0.83, 0.022, 0.025)
	blech = w.glattmaterial(0.76, 0.046, 0.054)
	metall = Look.variant(0.81, 0.061, 0.084)

	_raum()
	_huelle()
	_einstieg()
	_pegelwand()
	_abrisskante()
	_speicher()
	_verteiler()
	_probe()
	_hallenlicht()
	_freiraum()
	_kabelbaum()


# ---------------------------------------------------------------------------
# Bauwerkzeuge
# ---------------------------------------------------------------------------

func _block(
	id: String,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.009,
	mat: Material = null
) -> AABB:
	return w.block(
		id,
		Neubau.kasten(p, m),
		c, RAUM, fase, true, "",
		mat if mat != null else innen
	)


func _fest(
	id: String,
	k: MeshKit,
	p: Vector3,
	mat: Material = null,
	b: Basis = Basis.IDENTITY
) -> AABB:
	return w.netzteil(
		id, k, p, b, RAUM,
		mat if mat != null else blech
	)


static func _profil(
	z: float,
	x0: float,
	x1: float,
	y0: float,
	y1: float
) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(x0, y0, z),
		Vector3(x1, y0, z),
		Vector3(x1, y1, z),
		Vector3(x0, y1, z)
	])


func _platte(
	id: String,
	a: Vector3,
	b: Vector3,
	c: Color,
	wurzel: bool = false
) -> void:
	var bb := Neubau.grenzen(a, b)
	var p := bb.position
	var q := bb.end

	w.ringplatte(
		id,
		_profil(p.z, p.x, q.x, p.y, q.y),
		_profil(q.z, p.x, q.x, p.y, q.y),
		c, RAUM, innen, wurzel
	)


static func _mat(k: MeshKit, c: Color, e: float = 0.0) -> void:
	if e > 0.0:
		k.mat(c, 0.07, 0.20, e)
	elif c in [ALU, STAHL, MESSING, EISEN]:
		k.mat(c, 0.79, 0.38)
	elif c == GUMMI:
		k.mat(c, 0.03, 0.79)
	else:
		k.mat(c, 0.21, 0.48)


static func _b(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.009,
	e: float = 0.0
) -> void:
	_mat(k, c, e)
	k.box(m, fase, p)


static func _r(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	radius: float,
	h: float,
	c: Color,
	n: int = 16,
	e: float = 0.0
) -> void:
	_mat(k, c, e)
	k.push_dir(p, achse)
	k.cyl(radius, h, n, minf(0.006, h * 0.15))
	k.pop()


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	radius: float,
	draht: float,
	c: Color
) -> void:
	_mat(k, c)
	k.push_dir(p, achse)
	k.torus(radius, draht, 24, 8)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color
) -> void:
	var d := b - a
	_r(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, 12)


func _geraet(
	id: String,
	titel: String,
	braucht: Dictionary,
	gibt: Dictionary = {},
	licht: Array = []
) -> void:
	w.dinge["technik|" + id] = w.bauteil(id)

	var q := {
		"n": id,
		"t": titel,
		"steht": id,
		"braucht": braucht,
		"gibt": gibt
	}

	if not licht.is_empty():
		q["licht"] = licht

	w.geraet(q)


func _leitung(
	id: String,
	von: String,
	zu: String,
	anfang: String,
	ende: String,
	punkte: Array,
	radius: float = 0.028,
	hang: Vector3 = Vector3.DOWN
) -> void:
	var weg := PackedVector3Array(punkte)

	w.netzanschluss(von, anfang, weg[0])
	w.netzanschluss(zu, ende, weg[-1])

	w.kabel(
		id, von, zu, weg,
		RAUM, radius, false, false, hang
	)


func _lampe(
	id: String,
	p: Vector3,
	m: ShaderMaterial,
	farbe: Color,
	energie: float,
	weite: float,
	schatten: bool
) -> void:
	var o := OmniLight3D.new()

	o.position = p
	o.light_color = farbe
	o.light_energy = energie
	o.light_specular = 0.38
	o.omni_range = weite
	o.omni_attenuation = 1.42
	o.shadow_enabled = schatten

	o.set_meta("raum", RAUM)
	o.set_meta("e", o.light_energy)

	w.add_child(o)
	w.bauteil(id).set_meta("licht", o)

	if not w._lampen.has(id):
		w._lampen[id] = []

	w._lampen[id].push_back([o, m, false])


# ---------------------------------------------------------------------------
# Kammer und Außenöffnung
# ---------------------------------------------------------------------------

func _raum() -> void:
	var p := Vector3(-HALB_X, 0, -HALB_Z)
	var q := Vector3(HALB_X, H, HALB_Z)

	w._cell(RAUM, p, q, "kabine")

	w.plan.d.raeume.push_back([
		RAUM, "Hydrotechnische Prüfkammer",
		p.x, p.y, -q.z,
		q.x, q.y, -p.z,
		"kabine"
	])

	var a := Vector3(-1.0, 0, HALB_Z - 0.012)
	var b := Vector3(1.0, 2.56, HALB_Z + T + 0.022)

	w._cell("wk_ausstieg", a, b, "tuer", Z)

	w.plan.d.oeffnungen.push_back([
		"wk_ausstieg",
		a.x, a.y, -b.z,
		b.x, b.y, -a.z,
		"heck"
	])


func _huelle() -> void:
	# Durchgehende Bodenwanne
	_platte(
		"wk_boden",
		Vector3(-4.625, -T, -3.625),
		Vector3(4.625, 0, 3.625),
		GRAPHIT, true
	)

	_platte(
		"wk_decke",
		Vector3(-4.625, H, -3.625),
		Vector3(4.625, H + T, 3.625),
		KREIDE
	)

	# Freie Montagefläche für Sichtrohre
	_platte(
		"wk_rohrwand",
		Vector3(-HALB_X - T, -0.012, -3.510),
		Vector3(-HALB_X, H + 0.012, 3.510),
		EMAILLE
	)

	_platte(
		"wk_messwand",
		Vector3(HALB_X, -0.012, -3.510),
		Vector3(HALB_X + T, H + 0.012, 3.510),
		BLAU
	)

	# Stirnwand
	_platte(
		"wk_stirn",
		Vector3(-4.590, -0.006, -HALB_Z - T),
		Vector3(4.590, H + 0.006, -HALB_Z),
		EMAILLE
	)

	# Heckwand mit offenem Einstieg
	for s: int in [-1, 1]:
		var tag := "bb" if s < 0 else "sb"

		_platte(
			"wk_heck_" + tag,
			Vector3(s * 1.0, -0.006, HALB_Z),
			Vector3(s * 4.590, 2.569, HALB_Z + T),
			PETROL
		)

	_platte(
		"wk_sturz",
		Vector3(-4.590, 2.56, HALB_Z + 0.008),
		Vector3(4.590, H + 0.006, HALB_Z + 0.190),
		EMAILLE
	)


# ---------------------------------------------------------------------------
# Einstieg
# ---------------------------------------------------------------------------

func _einstieg() -> void:
	for s: int in [-1, 1]:
		var tag := "bb" if s < 0 else "sb"
		var x := float(s) * 1.112

		_block(
			"wk_einstieg_" + tag,
			Vector3(x, 1.285, 3.465),
			Vector3(0.176, 2.414, 0.090),
			GELB, 0.014
		)

		var k := MeshKit.new()

		for y: float in [-0.431, 0.431]:
			_b(
				k, Vector3(0, y, 0),
				Vector3(0.106, 0.097, 0.158),
				EISEN, 0.016
			)

		_stab(
			k,
			Vector3(0, -0.451, -0.081),
			Vector3(0, 0.451, -0.081),
			0.035, ALU
		)

		_fest(
			"wk_griff_" + tag, k,
			Vector3(x, 1.294, 3.351),
			metall
		)

	_block(
		"wk_einstieg_oben",
		Vector3(0, 2.689, 3.473),
		Vector3(2.396, 0.177, 0.090),
		GELB, 0.014
	)

	# Richtungsmarkierung
	var k := MeshKit.new()

	_b(
		k, Vector3.ZERO,
		Vector3(1.364, 0.425, 0.048),
		PETROL, 0.022
	)

	_mat(k, CREME_FARBE())
	k.push(Vector3(0, 0, -0.026))
	k.extrude(PackedVector2Array([
		Vector2(-0.339, -0.044),
		Vector2(-0.118, -0.044),
		Vector2(-0.118, -0.131),
		Vector2(0.109, 0),
		Vector2(-0.118, 0.131),
		Vector2(-0.118, 0.044),
		Vector2(-0.339, 0.044)
	]), 0.018, 0.004)
	k.pop()

	_b(
		k, Vector3(0.256, 0, -0.027),
		Vector3(0.038, 0.262, 0.018),
		KREIDE, 0.004
	)

	_fest("wk_warnfeld_ausstieg", k, Vector3(0, 3.174, 3.493))


static func CREME_FARBE() -> Color:
	return KREIDE


# ---------------------------------------------------------------------------
# Pegelwand
# ---------------------------------------------------------------------------

func _pegelwand() -> void:
	# Zwei Referenzmaßstäbe
	for s: int in [-1, 1]:
		var tag := "vorn" if s < 0 else "hinten"
		var z := float(s) * 2.514

		_block(
			"wk_skala_" + tag,
			Vector3(4.471, 2.50, z),
			Vector3(0.078, 4.564, 0.392),
			DUNKEL, 0.013
		)

		for j: int in 19:
			var y := 0.25 + float(j) * 0.25
			var lang := j % 4 == 3
			var mittel := j % 2 == 1

			var l := 0.126
			if mittel:
				l = 0.198
			if lang:
				l = 0.296

			_block(
				"wk_marke_%s_%02d" % [tag, j],
				Vector3(
					4.428, y,
					z - 0.151 + l * 0.5
				),
				Vector3(0.020, 0.034 if lang else 0.021, l),
				GELB if lang else KREIDE,
				0.004
			)

	# Horizontale Wasserlinien
	for j: int in 4:
		var y := float(j + 1)

		_block(
			"wk_marke_horizont_%d" % j,
			Vector3(4.492, y, 0),
			Vector3(0.032, 0.029, 4.412),
			HELLBLAU, 0.005
		)

	# Geschlossenes Tropfenrelief
	var k := MeshKit.new()

	_mat(k, KREIDE)
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(0, 0.332),
		Vector2(0.092, 0.171),
		Vector2(0.171, 0.043),
		Vector2(0.194, -0.065),
		Vector2(0.158, -0.166),
		Vector2(0.084, -0.228),
		Vector2(0, -0.248),
		Vector2(-0.084, -0.228),
		Vector2(-0.158, -0.166),
		Vector2(-0.194, -0.065),
		Vector2(-0.171, 0.043),
		Vector2(-0.092, 0.171)
	]), 0.038, 0.007)
	k.pop()

	_fest("wk_marke_tropfen", k, Vector3(4.490, 3.494, 0))


# ---------------------------------------------------------------------------
# Abrisskante
# ---------------------------------------------------------------------------

func _abrisskante() -> void:
	# Niedrige, gerundete Bodenaufnahme
	var fuss := MeshKit.new()

	_mat(fuss, DUNKEL)
	fuss.push(Vector3.ZERO, Vector3(90, 0, 0))
	fuss.extrude(
		MeshKit.round_rect(0.576, 0.902, 0.143, 5),
		0.152, 0.018
	)
	fuss.pop()

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_r(
				fuss, Vector3(s * 0.212, 0.080, t * 0.291),
				Y, 0.031, 0.028, STAHL, 8
			)

	_fest(
		"wk_teilerfuss", fuss,
		Vector3(0, 0.066, 0), metall
	)

	# Vertikale Doppelschneide
	var k := MeshKit.new()

	_mat(k, STAHL)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	k.extrude(PackedVector2Array([
		Vector2(-0.009, -0.341),
		Vector2(0.009, -0.341),
		Vector2(0.091, -0.059),
		Vector2(0.091, 0.063),
		Vector2(0.009, 0.341),
		Vector2(-0.009, 0.341),
		Vector2(-0.091, 0.063),
		Vector2(-0.091, -0.059)
	]), 2.624, 0.005)

	k.pop()

	# Gelbe Kopfmarkierung
	_mat(k, GELB)
	k.push(Vector3(0, 1.343, 0), Vector3(90, 0, 0))

	k.extrude(PackedVector2Array([
		Vector2(-0.015, -0.350),
		Vector2(0.015, -0.350),
		Vector2(0.102, -0.063),
		Vector2(0.102, 0.068),
		Vector2(0.015, 0.350),
		Vector2(-0.015, 0.350),
		Vector2(-0.102, 0.068),
		Vector2(-0.102, -0.063)
	]), 0.080, 0.007)

	k.pop()

	_fest(
		"wk_teiler", k,
		Vector3(0, 1.461, 0), metall
	)


# ---------------------------------------------------------------------------
# Elektrische Prüfwand
# ---------------------------------------------------------------------------

func _speicher() -> void:
	var k := MeshKit.new()

	_b(
		k, Vector3.ZERO,
		Vector3(0.820, 1.400, 0.900),
		PETROL, 0.051
	)

	for i: int in 4:
		var y := -0.486 + float(i) * 0.324

		_b(
			k, Vector3(0, y, 0.466),
			Vector3(0.714, 0.271, 0.052),
			GRAPHIT, 0.021
		)

		_b(
			k, Vector3(-0.071, y, 0.505),
			Vector3(0.342, 0.059, 0.044),
			STAHL, 0.011
		)

		for j: int in 3:
			_r(
				k, Vector3(0.172 + float(j) * 0.062, y, 0.495),
				Z, 0.018, 0.029,
				OPAL if i < 3 else HELLBLAU, 10, 0.32
			)

	for s: float in [-1.0, 1.0]:
		_b(
			k, Vector3(s * 0.365, 0, 0.449),
			Vector3(0.044, 1.273, 0.049),
			EISEN, 0.009
		)

	_fest("wk_akku", k, Vector3(-1.910, 1.520, -3.060))

	_geraet(
		"wk_akku",
		"Bordspeicher W 03",
		{},
		{"strom": "wk_plus"}
	)


func _verteiler() -> void:
	var k := MeshKit.new()

	_b(
		k, Vector3.ZERO,
		Vector3(0.820, 1.400, 0.900),
		GRAPHIT, 0.048
	)

	_b(
		k, Vector3(0, 0, 0.460),
		Vector3(0.717, 1.265, 0.041),
		EMAILLE, 0.023
	)

	for i: int in 3:
		var y := 0.378 - i * 0.378

		_b(
			k, Vector3(0, y, 0.490),
			Vector3(0.586, 0.263, 0.041),
			PETROL, 0.013
		)

		_r(
			k, Vector3(-0.164, y, 0.522),
			Z, 0.086, 0.041, DUNKEL
		)

		_r(
			k, Vector3(-0.164, y, 0.551),
			Z, 0.058, 0.033,
			ORANGE if i == 2 else STAHL
		)

		_b(
			k, Vector3(0.087, y, 0.523),
			Vector3(0.193, 0.075, 0.041),
			DUNKEL, 0.010
		)

		for j: int in 3:
			_b(
				k,
				Vector3(0.034 + j * 0.054, y, 0.547),
				Vector3(0.030, 0.034, 0.021),
				HELLBLAU if i != 2 else GELB,
				0.005, 0.42
			)

	_fest("wk_verteiler", k, Vector3(0.020, 1.520, -3.060))

	_geraet(
		"wk_verteiler",
		"Prüfverteiler",
		{"strom": "wk_eingang"},
		{"strom": "wk_bord"}
	)


func _probe() -> void:
	var k := MeshKit.new()

	# Gehäuse
	_b(
		k, Vector3.ZERO,
		Vector3(0.660, 1.170, 0.900),
		ORANGE, 0.045
	)

	_b(
		k, Vector3(0, -0.241, 0.459),
		Vector3(0.552, 0.463, 0.044),
		DUNKEL, 0.021
	)

	# Vergitterte Kühlfläche
	for i: int in 5:
		_b(
			k, Vector3(0, -0.402 + i * 0.080, 0.488),
			Vector3(0.428, 0.028, 0.029),
			EISEN, 0.006
		)

	# Warnleuchte
	var p := Vector3(0, 0.265, 0.466)

	_r(k, p, Z, 0.224, 0.068, DUNKEL, 24)
	_r(k, p + Z * 0.043, Z, 0.188, 0.044, MESSING, 24)

	_mat(k, HONIG, 1.0)
	k.push_dir(p + Z * 0.062, Z)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.010),
		Vector2(0.159, -0.010),
		Vector2(0.163, 0.032),
		Vector2(0.147, 0.088),
		Vector2(0.108, 0.125),
		Vector2(0.059, 0.146),
		Vector2(0, 0.153)
	]), 24, 48.0)
	k.pop()

	_ring(k, p + Z * 0.065, Z, 0.179, 0.016, STAHL)

	# Seitliche Warnmarken
	for s: float in [-1.0, 1.0]:
		_b(
			k,
			Vector3(s * 0.273, 0.257, 0.454),
			Vector3(0.042, 0.469, 0.032),
			GELB, 0.006
		)

	var m := Look.variant(0.91).duplicate() as ShaderMaterial

	_fest(
		"wk_probe", k,
		Vector3(2.200, 1.520, -3.060), m
	)

	_lampe(
		"wk_probe",
		Vector3(2.200, 1.785, -2.251),
		m, Color("ff9c36"),
		1.16, 3.25, false
	)

	_geraet(
		"wk_probe",
		"Warnleuchte der Leitfähigkeitsprobe",
		{"strom": "wk_probe_ein"},
		{}, ["wk_probe"]
	)


# ---------------------------------------------------------------------------
# Hallenbeleuchtung
# ---------------------------------------------------------------------------

func _hallenlicht() -> void:
	for s: int in [-1, 1]:
		var tag := "bb" if s < 0 else "sb"
		var id := "wk_licht_" + tag
		var x := float(s) * 1.720

		var k := MeshKit.new()

		_b(
			k, Vector3.ZERO,
			Vector3(0.430, 0.168, 3.540),
			PETROL, 0.029
		)

		_b(
			k, Vector3(0, -0.097, 0),
			Vector3(0.354, 0.046, 3.411),
			LICHT, 0.017, 1.0
		)

		for t: float in [-1.0, 1.0]:
			_b(
				k, Vector3(t * 0.193, -0.099, 0),
				Vector3(0.033, 0.062, 3.469),
				ALU, 0.009
			)

		for j: int in 6:
			var z := -1.543 + j * 0.6172

			_b(
				k, Vector3(0, -0.125, z),
				Vector3(0.391, 0.024, 0.023),
				EISEN, 0.005
			)

		var m := Look.variant(0.91).duplicate() as ShaderMaterial

		_fest(id, k, Vector3(x, 4.926, 0.150), m)

		_lampe(
			id, Vector3(x, 4.524, 0.178),
			m, Color("e3f7ff") if s < 0 else Color("fff2d8"),
			2.36, 7.85, true
		)

		_geraet(
			id,
			"Hallenlicht " + ("Backbord" if s < 0 else "Steuerbord"),
			{"strom": "wk_licht_ein_" + tag},
			{}, [id]
		)


# ---------------------------------------------------------------------------
# Stromversorgung
# ---------------------------------------------------------------------------

func _kabelbaum() -> void:
	# Speicher und Verteiler
	_leitung(
		"wk_kabel_akku",
		"wk_plus", "wk_eingang",
		"wk_akku", "wk_verteiler", [
			Vector3(-1.500, 1.357, -2.827),
			Vector3(-0.390, 1.357, -2.827)
		], 0.036, Vector3.DOWN * 1.8
	)

	# Frei hängende Prüflitze
	_leitung(
		"wk_kabel_probe",
		"wk_bord", "wk_probe_ein",
		"wk_verteiler", "wk_probe", [
			PROBE_A,
			PROBE_B
		], 0.031, Vector3.DOWN * 6.0
	)

	# Unabhängige Lichtabgänge
	for s: int in [-1, 1]:
		var tag := "bb" if s < 0 else "sb"
		var x := float(s)

		_leitung(
			"wk_kabel_licht_" + tag,
			"wk_bord", "wk_licht_ein_" + tag,
			"wk_verteiler", "wk_licht_" + tag, [
				Vector3(0.020 + x * 0.220, 2.220, -3.260),
				Vector3(x * 0.400, 3.120, -3.340),
				Vector3(x * 0.960, 4.030, -3.340),
				Vector3(x * 1.500, 4.760, -3.310),
				Vector3(x * 1.720, 4.870, -2.620),
				Vector3(x * 1.720, 4.926, -1.620)
			], 0.025
		)


# ---------------------------------------------------------------------------
# Stellflächen und Verkehrswege
# ---------------------------------------------------------------------------

func _freiraum() -> void:
	# Tankplätze mit Montagezugabe
	w.freiraum(
		"wk_tankplatz_bb",
		Neubau.kasten(
			TANK_BB + Y * 1.020,
			Vector3(1.620, 1.990, 1.660)
		)
	)

	w.freiraum(
		"wk_tankplatz_sb",
		Neubau.kasten(
			TANK_SB + Y * 1.020,
			Vector3(1.620, 1.990, 1.660)
		)
	)

	# Äußerer Einstieg
	w.freiraum(
		"wk_ausstieg_licht",
		Neubau.grenzen(
			Vector3(-0.955, 0.041, 2.176),
			Vector3(0.955, 2.492, 3.858)
		)
	)

	# Längsgänge beiderseits der Schneide
	for s: int in [-1, 1]:
		var tag := "bb" if s < 0 else "sb"

		w.freiraum(
			"wk_laengsgang_" + tag,
			Neubau.grenzen(
				Vector3(s * 0.443, 0.044, -2.060),
				Vector3(s * 1.959, 2.355, 2.634)
			)
		)

	# Arbeitsbereich vor Probe und Speicher
	w.freiraum(
		"wk_pruefplatz",
		Neubau.grenzen(
			Vector3(-2.820, 0.045, -2.112),
			Vector3(2.966, 2.308, -0.815)
		)
	)

	# Freie Rohrwand
	w.freiraum(
		"wk_sichtrohre",
		Neubau.grenzen(
			Vector3(-4.470, 0.339, -2.884),
			Vector3(-3.912, 4.644, 2.878)
		)
	)

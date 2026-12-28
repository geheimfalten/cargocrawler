extends RefCounted

## MERIDIAN INSTRUMENTENMANUFAKTUR
## SONNENUHR · Messbühne M 36
##
## Eine optische Werkstatt für die Vermessung geborgener Maschinen.
##
## Der Prüfling liegt im freien Mittelpunkt des Messkreises.
## Die Kanzel blickt nach achtern in den Kreis.
## Die beiden Winden sitzen unter dem äußeren Schienenkranz.
##
## Null Grad ist der Bug. Die Teilung läuft in Zehnerschritten
## über Steuerbord nach achtern und über Backbord zurück.

const ROSE := Color("cc8179")
const LACHS := Color("df9b88")
const EMAILLE := Color("f0dbba")
const ELFENBEIN := Color("f7ead1")
const BRONZE := Color("a96d45")
const MESSING := Color("c69b5a")
const GOLD := Color("e2bc77")
const KUPFER := Color("b87952")
const PFLAUME := Color("59394d")
const SAMT := Color("875065")
const WEIN := Color("793e53")
const HOLZ := Color("825338")
const BIRNE := Color("b58157")
const EISEN := Color("49454d")
const ALU := Color("bcbeb6")
const STAHL := Color("797b7c")
const GUMMI := Color("29252f")
const GLAS := Color("437b7b")
const OPAL := Color("8de2d2")
const HONIG := Color("ffbd72")
const LICHT := Color("fff0ca")
const ANZEIGE := Color("173a3d")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const RI := 4.82
const RA := 6.96
const RK := 5.48
const YK := -0.433

const ZK := -5.66
const BODEN := 0.14
const DECKE := 2.64

const HALB := 2.36
const TIEFE := 1.80
const ECKE := 1.40
const SEITE := 0.84

const TEILUNG := 36

const ABGRIFFE := [
	2, 4, 8, 9, 12, 16,
	20, 24, 27, 28, 32, 34
]

const MESSORTE := [4, 8, 12, 24, 28, 32]

const MESSNAMEN := [
	"Autokollimator",
	"Teilkreisfernrohr",
	"Spaltmikroskop",
	"Vergleichsfernrohr",
	"Spektralprisma",
	"Fluchtfernrohr"
]

var w: Neubau
var stil: Neubau.Baustil

var emaille: Material
var innen: Material
var metall: Material
var glas: StandardMaterial3D

var dosen: Dictionary = {}


static func namen() -> Dictionary:
	return {
		"su_ringfeld": "Begehbares Teilkreisfeld",
		"su_flansch": "Verschraubter Ringflansch",
		"su_schiene": "Bronzene Laufkranzschiene",
		"su_innenring": "Innerer Versteifungsring",
		"su_teilung": "Eingelegte Winkelmarke",
		"su_grad": "Messingene Gradzahl",
		"su_bogen_aussen": "Äußerer Meridianbogen",
		"su_bogen_innen": "Emaillierte Bogenführung",
		"su_bogen_steg": "Distanzsteg des Meridianbogens",
		"su_laufkatze": "Zenit-Laufkatze",
		"su_messkopf": "Optischer Messkopf",
		"su_korb": "Arbeitskorb",
		"su_winde": "Spillwinde des Arbeitskorbs",
		"su_dose": "Ringverteilerdose",
		"su_ringkabel": "Doppelt gespeister Ringkabelbaum",
		"su_einspeisung": "Ringeinspeisung",
		"su_kanzelboden": "Boden der Messkanzel",
		"su_kanzeldach": "Dach der Messkanzel",
		"su_kuppel": "Emaillierte Kuppelhaube",
		"su_brust": "Roséfarbene Kanzelbrüstung",
		"su_fenster": "Geneigte Kanzelscheibe",
		"su_sprosse": "Bronzene Fenstersprosse",
		"su_sturz": "Einstiegssturz",
		"su_sitz": "Drehsitz des Optikers",
		"su_werktisch": "Uhrmacherwerktisch",
		"su_akku": "Bordspeicher",
		"su_verteiler": "Meridian-Bordverteiler",
		"su_leselicht": "Werkstattbeleuchtung",
		"su_maschinenjoch": "Maschinenhausaufhängung",
		"su_maschinenhaus": "Schale des Maschinenhauses",
		"su_pumpe": "Treibstoffpumpe",
		"su_": "Meridian-Bauteil",
		"p_koerbe": "Fahrpult der Arbeitskörbe",
		"tank_meridian": "Treibstoffbehälter",
		"triebwerk": "Meridian-Manteltriebwerk",
		"leitung_strom": "Stromleitung",
		"leitung_daten": "Datenleitung",
		"leitung_sprit": "Treibstoffrohr",
		"rohrmuffe": "Rohrmuffe",
		"stecker": "Kabelstecker",
		"schelle": "Kabelschelle",
		"scheibe": "Kanzelscheibe"
	}


func bauen(werft: Neubau) -> void:
	w = werft
	w.echte_leitungen()

	w.plan.d.titel = "SONNENUHR · Meridian Instrumentenmanufaktur"
	w.start = Vector3(-1.12, 1.27, ZK)

	stil = Neubau.Baustil.new()
	stil.bleche = [ROSE, EMAILLE, SAMT, BRONZE]
	stil.innen = [ELFENBEIN, EMAILLE, ROSE]
	stil.glatt = true
	stil.lack = false
	stil.grime = 0.024
	stil.wear = 0.037
	stil.boden = PFLAUME
	stil.decke = ELFENBEIN
	stil.licht = Color("ffe6bc")
	stil.lichtenergie = 1.44
	stil.lichtweite = 5.5
	stil.rost_jedes = 0
	w.stil = stil

	emaille = w.glattmaterial(0.80, 0.028, 0.033)
	innen = w.glattmaterial(0.92, 0.012, 0.014)
	metall = Look.variant(0.81, 0.057, 0.093)

	glas = w.glasmaterial()
	glas.albedo_color = Color(0.19, 0.50, 0.51, 0.33)
	glas.roughness = 0.085

	_raum()
	_ring()
	_kanzel()
	_einrichtung()
	_bogen()
	_optiken()
	_maschinen()
	_dosen()
	_winden()
	_bordnetz()
	_ringnetz()
	_maschinennetz()
	_koerbe()
	_freiraum()

	# Die Körbe gehören zum räumlichen Umriss des Schiffes.
	w._nb_schiff = w._nb_schiff.merge(
		Neubau.grenzen(
			Vector3(-8.81, -2.47, -7.91),
			Vector3(8.81, 5.72, 9.12)
		)
	)


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _d(a: float) -> Vector3:
	return Vector3(sin(a), 0, -cos(a))


static func _t(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


static func _winkel(i: int) -> float:
	return TAU * float(i) / float(TEILUNG)


static func _ort(i: int, r: float, y: float) -> Vector3:
	return _d(_winkel(i)) * r + Y * y


static func _radial(i: int) -> Basis:
	var a := _winkel(i)
	return Basis(_d(a), Y, _t(a))


static func _tag(s: int) -> String:
	return "bb" if s < 0 else "sb"


static func _kab(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, ZK + z)


func _fest(
	id: String,
	k: MeshKit,
	p: Vector3,
	raum: String = "#haut",
	b: Basis = Basis.IDENTITY,
	mat: Material = null
) -> AABB:
	return w.netzteil(
		id, k, p, b, raum,
		mat if mat != null else emaille
	)


func _box(
	id: String,
	p: Vector3,
	m: Vector3,
	c: Color,
	raum: String = "#haut",
	fase: float = 0.014
) -> AABB:
	return w.block(
		id, Neubau.kasten(p, m),
		c, raum, fase, true, "",
		innen if raum == "kanzel" else emaille
	)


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


static func _mat(k: MeshKit, c: Color, e: float = 0.0) -> void:
	if e > 0.0:
		k.mat(c, 0.08, 0.18, e)
	elif c in [BRONZE, MESSING, GOLD, KUPFER, EISEN, STAHL, ALU]:
		k.mat(c, 0.82, 0.35)
	elif c in [HOLZ, BIRNE, SAMT, GUMMI]:
		k.mat(c, 0.035, 0.74)
	elif c in [GLAS, ANZEIGE]:
		k.mat(c, 0.29, 0.16)
	else:
		k.mat(c, 0.32, 0.43)


static func _b(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.012,
	rot: Vector3 = Vector3.ZERO,
	e: float = 0.0
) -> void:
	_mat(k, c, e)
	k.push(p, rot)
	k.box(m, fase)
	k.pop()


static func _r(
	k: MeshKit,
	p: Vector3,
	d: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 16,
	e: float = 0.0,
	r2: float = -1.0
) -> void:
	_mat(k, c, e)
	k.push_dir(p, d)
	k.cyl(r, h, n, minf(0.011, r * 0.09), r2)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color
) -> void:
	var d := b - a
	_r(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, 10)


static func _reifen(
	k: MeshKit,
	p: Vector3,
	d: Vector3,
	r: float,
	dr: float,
	c: Color,
	n: int = 24
) -> void:
	_mat(k, c)
	k.push_dir(p, d)
	k.torus(r, dr, n, 8)
	k.pop()


static func _schrift(
	k: MeshKit,
	p: Vector3,
	rot: Vector3,
	text: String,
	h: float,
	c: Color
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.label(text, h)
	k.pop()


static func _ellipsoid(
	k: MeshKit,
	p: Vector3,
	r: Vector3,
	c: Color
) -> void:
	_mat(k, c)
	k.push(p)
	k.ellipsoid(r, 24, 12)
	k.pop()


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


func _kabel(
	id: String,
	von: String,
	zu: String,
	teil_a: String,
	teil_b: String,
	p: Array,
	raum: String = "#haut",
	daten: bool = false,
	radius: float = 0.027,
	hang: Vector3 = Vector3.DOWN
) -> void:
	var weg := PackedVector3Array(p)

	w.netzanschluss(von, teil_a, weg[0])
	w.netzanschluss(zu, teil_b, weg[-1])

	w.kabel(
		id, von, zu, weg, raum,
		radius, daten, false, hang
	)


func _rohr(
	id: String,
	von: String,
	zu: String,
	teil_a: String,
	teil_b: String,
	p: Array
) -> void:
	var weg := PackedVector3Array(p)

	w.netzanschluss(von, teil_a, weg[0])
	w.netzanschluss(zu, teil_b, weg[-1])

	w.rohrweg(
		id, "sprit", von, zu,
		weg, "#haut", 0.071, 0.012
	)


# ---------------------------------------------------------------------------
# Sichtzellen und Zugänge
# ---------------------------------------------------------------------------

func _raum() -> void:
	var b := Neubau.grenzen(
		_kab(-1.56, BODEN, -0.93),
		_kab(1.56, DECKE, 0.93)
	)

	w._cell("kanzel", b.position, b.end, "kabine")

	w.plan.d.raeume.push_back([
		"kanzel", "Optische Werkstatt",
		b.position.x, b.position.y, -b.end.z,
		b.end.x, b.end.y, -b.position.z,
		"kabine"
	])

	# Die Sichtzellen folgen den gekappten Ecken der Kabine.
	for s: int in [-1, 1]:
		var tag := _tag(s)

		var e := Neubau.grenzen(
			_kab(s * 1.51, BODEN, -0.77),
			_kab(s * 2.49, 2.30, 0.77)
		)

		var n := X * float(s)

		w._cell(
			"su_einstieg_" + tag,
			e.position, e.end, "tuer", n
		)

		w.plan.d.oeffnungen.push_back([
			"su_einstieg_" + tag,
			e.position.x, e.position.y, -e.end.z,
			e.end.x, e.end.y, -e.position.z,
			"backbord" if s < 0 else "steuerbord"
		])

		var f := Neubau.grenzen(
			_kab(-1.24, BODEN, s * 0.88),
			_kab(1.24, 2.45, s * 1.72)
		)

		w._cell(
			"su_sicht_" + tag,
			f.position, f.end, "tuer", Z * float(s)
		)


# ---------------------------------------------------------------------------
# Der begehbare Messkreis
# ---------------------------------------------------------------------------

func _sektor(
	id: String,
	a: float,
	b: float,
	ri: float,
	ra: float,
	y0: float,
	y1: float,
	c: Color,
	mat: Material,
	wurzel: bool = false
) -> void:
	var d := _d(a)
	var q := _d(b)

	var p0 := PackedVector3Array([
		d * ri + Y * y0,
		d * ra + Y * y0,
		d * ra + Y * y1,
		d * ri + Y * y1
	])

	var p1 := PackedVector3Array([
		q * ri + Y * y0,
		q * ra + Y * y0,
		q * ra + Y * y1,
		q * ri + Y * y1
	])

	w.ringplatte(id, p0, p1, c, "#haut", mat, wurzel)


func _ring() -> void:
	var halb := deg_to_rad(4.91)
	var schienenhalb := deg_to_rad(4.83)
	var flanschhalb := deg_to_rad(0.93)

	for i: int in TEILUNG:
		var a := _winkel(i)
		var id := "%02d" % i

		var c := EMAILLE

		if i % 3 == 0:
			c = ROSE
		elif i % 3 == 2:
			c = ELFENBEIN

		# Jedes Lauffeld besitzt seine eigene Schnittgeometrie.
		_sektor(
			"su_ringfeld_" + id,
			a - halb, a + halb,
			RI, RA, -0.20, 0.0,
			c, emaille, i == 0
		)

		# Der Flansch unter der Fuge trägt beide Nachbarfelder.
		var f := a + deg_to_rad(5.0)

		_sektor(
			"su_flansch_" + id,
			f - flanschhalb, f + flanschhalb,
			4.88, 6.91, -0.34, -0.190,
			BRONZE, metall
		)

		_sektor(
			"su_schiene_" + id,
			a - schienenhalb, a + schienenhalb,
			6.765, 6.94, -0.468, -0.330,
			BRONZE, metall
		)

		_sektor(
			"su_innenring_" + id,
			a - schienenhalb, a + schienenhalb,
			4.91, 5.085, -0.458, -0.330,
			PFLAUME, emaille
		)

		# In der Kanzel liegt die Teilung unter dem Fußboden.
		if i <= 2 or i >= 34:
			continue

		# Die beiden vorderen Fernrohre reichen seitlich bis über
		# die benachbarte Winkelmarke. Diese Striche entfallen.
		if i in MESSORTE or i in [3, 9, 27, 33]:
			continue

		_sektor(
			"su_teilung_" + id,
			a - deg_to_rad(0.155),
			a + deg_to_rad(0.155),
			5.02, 5.66 if i % 3 == 0 else 5.34,
			-0.007, 0.012,
			PFLAUME, emaille
		)

		if i % 3 == 0:
			var k := MeshKit.new()

			_b(
				k, Vector3.ZERO,
				Vector3(0.322, 0.024, 0.488),
				BRONZE, 0.007
			)

			_schrift(
				k, Vector3(0, 0.018, 0),
				Vector3(-90, 90, 0),
				"%03d" % (i * 10), 0.107,
				ELFENBEIN
			)

			_fest(
				"su_grad_" + id,
				k, _ort(i, 5.98, 0.006),
				"#haut", _radial(i), metall
			)


# ---------------------------------------------------------------------------
# Achtseitige Kanzel mit geneigtem Fensterkranz
# ---------------------------------------------------------------------------

func _platte(
	id: String,
	z0: float,
	z1: float,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	c: Color
) -> void:
	w.ringplatte(
		id,
		_profil(ZK + z0, -x0, x0, y0, y1),
		_profil(ZK + z1, -x1, x1, y0, y1),
		c, "kanzel", innen
	)


static func _eckpunkt(
	q: Vector2,
	y: float,
	faktor: float
) -> Vector3:
	return Vector3(q.x * faktor, y, ZK + q.y * faktor)


func _facette(
	id: String,
	p: Vector2,
	q: Vector2,
	y0: float,
	y1: float,
	f0: float,
	f1: float,
	dicke: float,
	c: Color,
	mat: Material
) -> void:
	var a := PackedVector3Array([
		_eckpunkt(p, y0, f0 - dicke),
		_eckpunkt(p, y0, f0),
		_eckpunkt(p, y1, f1),
		_eckpunkt(p, y1, f1 - dicke)
	])

	var b := PackedVector3Array([
		_eckpunkt(q, y0, f0 - dicke),
		_eckpunkt(q, y0, f0),
		_eckpunkt(q, y1, f1),
		_eckpunkt(q, y1, f1 - dicke)
	])

	w.ringplatte(id, a, b, c, "kanzel", mat)


func _kanzel() -> void:
	# Drei Bodenfelder bilden ein Achteck.
	_platte(
		"su_kanzelboden_vorn",
		-1.865, -0.845,
		1.432, 2.425,
		-0.010, BODEN, PFLAUME
	)

	_platte(
		"su_kanzelboden_mitte",
		-0.845, 0.845,
		2.425, 2.425,
		-0.010, BODEN, PFLAUME
	)

	_platte(
		"su_kanzelboden_hinten",
		0.845, 1.865,
		2.425, 1.432,
		-0.010, BODEN, PFLAUME
	)

	var ecken := PackedVector2Array([
		Vector2(-ECKE, -TIEFE),
		Vector2(ECKE, -TIEFE),
		Vector2(HALB, -SEITE),
		Vector2(HALB, SEITE),
		Vector2(ECKE, TIEFE),
		Vector2(-ECKE, TIEFE),
		Vector2(-HALB, SEITE),
		Vector2(-HALB, -SEITE)
	])

	for i: int in 8:
		var p := ecken[i]
		var q := ecken[(i + 1) % 8]

		var id := "%02d" % i

		if i == 2 or i == 6:
			# Beide Durchstiege führen unmittelbar auf den Ring.
			_facette(
				"su_sturz_" + id, p, q,
				2.335, DECKE + 0.009,
				0.872, 0.84, 0.062,
				BRONZE, metall
			)
			continue

		if i == 0:
			# Durchführungsfenster der beiden unabhängigen Ringabgänge.
			var links := Vector2(-0.225, -TIEFE)
			var rechts := Vector2(0.426, -TIEFE)

			_facette(
				"su_brust_vorn_unten", p, q,
				0.130, 0.374,
				1.0, 1.0, 0.058,
				ROSE, emaille
			)

			_facette(
				"su_brust_vorn_bb", p, links,
				0.374, 0.746,
				1.0, 1.0, 0.058,
				ROSE, emaille
			)

			_facette(
				"su_brust_vorn_sb", rechts, q,
				0.374, 0.746,
				1.0, 1.0, 0.058,
				ROSE, emaille
			)

			_facette(
				"su_brust_vorn_oben", p, q,
				0.746, 1.035,
				1.0, 1.0, 0.058,
				ROSE, emaille
			)
		else:
			_facette(
				"su_brust_" + id, p, q,
				0.130, 1.035,
				1.0, 1.0, 0.058,
				ROSE if i % 2 == 0 else LACHS,
				emaille
			)

		var l := p.lerp(q, 0.051)
		var r := p.lerp(q, 0.949)

		# Die Sprossen stehen auf der Brüstung leicht nach innen.
		# Auch ihre Stirnseiten enden vor den Eckflächen der Brüstung.
		var rand := 0.014 / p.distance_to(q)

		_facette(
			"su_sprosse_" + id + "_l",
			p.lerp(q, rand), l, 1.025, DECKE + 0.009,
			0.992, 0.84, 0.045,
			BRONZE, metall
		)

		_facette(
			"su_sprosse_" + id + "_r",
			r, p.lerp(q, 1.0 - rand), 1.025, DECKE + 0.009,
			0.992, 0.84, 0.045,
			BRONZE, metall
		)

		_facette(
			"su_fenster_" + id,
			l, r, 1.025, DECKE + 0.008,
			0.982, 0.822, 0.023,
			Color.WHITE, glas
		)

	# Die Dachplatten folgen dem kleineren oberen Achteck.
	_platte(
		"su_kanzeldach_vorn",
		-1.554, -0.71,
		1.201, 2.022,
		DECKE, 2.775, ELFENBEIN
	)

	_platte(
		"su_kanzeldach_mitte",
		-0.71, 0.71,
		2.022, 2.022,
		DECKE, 2.775, EMAILLE
	)

	_platte(
		"su_kanzeldach_hinten",
		0.71, 1.554,
		2.022, 1.201,
		DECKE, 2.775, ELFENBEIN
	)

	var k := MeshKit.new()

	# Flache Uhrglasform mit vergoldeter Fassung.
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.30, 1, 1))
	_mat(k, EMAILLE)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.010),
		Vector2(1.26, -0.010),
		Vector2(1.32, 0.041),
		Vector2(1.245, 0.108),
		Vector2(1.06, 0.175),
		Vector2(0.77, 0.242),
		Vector2(0.37, 0.286),
		Vector2(0, 0.294)
	]), 40, 48.0)
	k.pop()

	_reifen(k, Y * 0.289, Y, 0.347, 0.037, BRONZE, 32)
	_r(k, Y * 0.326, Y, 0.284, 0.092, GLAS, 24)

	_fest("su_kuppel", k, _kab(0, 2.775, 0), "kanzel")

	# Die Herstellerplakette sitzt oberhalb der Leitungsdurchführung.
	var schild := MeshKit.new()

	_b(
		schild, Vector3.ZERO,
		Vector3(1.323, 0.198, 0.034),
		WEIN, 0.012
	)

	_schrift(
		schild, Vector3(0, 0, -0.023),
		Vector3(0, 180, 0),
		"MERIDIAN", 0.118, GOLD
	)

	_fest(
		"su_fabrikschild", schild,
		_kab(0, 0.881, -1.810), "#haut"
	)


# ---------------------------------------------------------------------------
# Arbeitsplatz des Optikers
# ---------------------------------------------------------------------------

func _einrichtung() -> void:
	_sitz()
	_pult()
	_werktisch()
	_speicher()
	_leselicht()


func _sitz() -> void:
	var k := MeshKit.new()

	_r(k, Y * 0.046, Y, 0.287, 0.110, BRONZE, 24)
	_r(k, Y * 0.226, Y, 0.104, 0.266, MESSING, 16)
	_r(k, Y * 0.365, Y, 0.149, 0.054, PFLAUME)

	_b(
		k, Vector3(0, 0.443, 0),
		Vector3(0.608, 0.128, 0.554),
		HOLZ, 0.044
	)

	_b(
		k, Vector3(0, 0.549, 0.009),
		Vector3(0.575, 0.110, 0.524),
		SAMT, 0.047
	)

	_b(
		k, Vector3(0, 0.894, -0.261),
		Vector3(0.601, 0.799, 0.137),
		PFLAUME, 0.056
	)

	_b(
		k, Vector3(0, 0.906, -0.175),
		Vector3(0.524, 0.681, 0.071),
		SAMT, 0.032
	)

	_b(
		k, Vector3(0, 1.346, -0.258),
		Vector3(0.374, 0.132, 0.143),
		ROSE, 0.051
	)

	for s: float in [-1.0, 1.0]:
		_stab(
			k, Vector3(s * 0.292, 0.47, -0.162),
			Vector3(s * 0.322, 0.725, -0.162),
			0.031, MESSING
		)

		_b(
			k, Vector3(s * 0.323, 0.738, -0.025),
			Vector3(0.079, 0.064, 0.358),
			HOLZ
		)

	_fest("su_sitz", k, _kab(0.160, BODEN, 0.915), "kanzel")


static func _zifferblatt(
	k: MeshKit,
	p: Vector3,
	r: float,
	winkel: float,
	c: Color
) -> void:
	_r(k, p, Z, r, 0.041, MESSING, 24)
	_r(k, p - Z * 0.023, Z, r * 0.86, 0.019, c, 24)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		var d := Vector3(sin(a), cos(a), 0)

		_b(
			k, p + d * r * 0.69 - Z * 0.037,
			Vector3(0.009, r * 0.15, 0.009),
			EISEN, 0.002, Vector3(0, 0, -i * 30.0)
		)

	var zeiger := Vector3(sin(winkel), cos(winkel), 0)

	_stab(
		k, p - Z * 0.047,
		p - Z * 0.047 + zeiger * r * 0.59,
		0.007, WEIN
	)

	_r(k, p - Z * 0.052, Z, 0.014, 0.016, BRONZE, 10)


func _pult() -> void:
	var k := MeshKit.new()

	for s: float in [-1.0, 1.0]:
		_b(
			k, Vector3(s * 0.556, 0.351, 0),
			Vector3(0.097, 0.722, 0.318),
			BRONZE
		)

		_b(
			k, Vector3(s * 0.556, 0.043, 0),
			Vector3(0.197, 0.101, 0.378),
			PFLAUME
		)

	_b(
		k, Y * 0.768,
		Vector3(1.532, 0.137, 0.398),
		BIRNE, 0.035
	)

	_b(
		k, Vector3(0, 0.999, 0.081),
		Vector3(1.441, 0.34, 0.139),
		PFLAUME, 0.038
	)

	_b(
		k, Vector3(0, 1.009, 0.002),
		Vector3(0.566, 0.262, 0.036),
		ANZEIGE
	)

	for j: int in 5:
		_b(
			k, Vector3(-0.063, 0.917 + j * 0.042, -0.022),
			Vector3(0.281 + (j % 3) * 0.052, 0.012, 0.015),
			OPAL, 0.002, Vector3.ZERO, 0.72
		)

	_zifferblatt(k, Vector3(-0.493, 1.008, 0.005), 0.132, 0.67, EMAILLE)
	_zifferblatt(k, Vector3(0.493, 1.008, 0.005), 0.132, -0.89, EMAILLE)

	for s: float in [-1.0, 1.0]:
		_r(k, Vector3(s * 0.428, 0.854, -0.108),
			Y, 0.067, 0.045, MESSING)

		_r(k, Vector3(s * 0.428, 0.887, -0.108),
			Y, 0.046, 0.043, ROSE)

		_b(
			k, Vector3(s * 0.147, 0.851, -0.124),
			Vector3(0.151, 0.041, 0.088),
			EISEN
		)

		_stab(
			k, Vector3(s * 0.147, 0.858, -0.124),
			Vector3(s * 0.147, 0.944, -0.154),
			0.016, ALU
		)

		_r(
			k, Vector3(s * 0.147, 0.947, -0.154),
			X, 0.027, 0.063, ROSE
		)

	_fest("p_koerbe", k, _kab(0.160, BODEN, 1.425), "kanzel")

	w.dinge["technik|p_koerbe"] = w.bauteil("p_koerbe")

	w.geraet({
		"n": "p_koerbe",
		"t": "Fahrpult beider Arbeitskörbe",
		"steht": "p_koerbe",
		"pult": "schalter",
		"steuert": ["su_winde_bb", "su_winde_sb"],
		"braucht": {"strom": "fahrpult"},
		"gibt": {"daten": "fahrpult"}
	})


func _werktisch() -> void:
	var k := MeshKit.new()

	# Flache Schubladen für Blenden, Linsen und Messstifte.
	_b(
		k, Vector3(-0.335, 0.362, 0),
		Vector3(0.477, 0.742, 0.608),
		HOLZ, 0.026
	)

	for j: int in 5:
		var y := 0.092 + float(j) * 0.139

		_b(
			k, Vector3(-0.335, y, 0.313),
			Vector3(0.431, 0.119, 0.039),
			BIRNE
		)

		_r(k, Vector3(-0.335, y, 0.349), Z,
			0.028, 0.043, MESSING, 12)

	_b(
		k, Vector3(0.491, 0.362, 0),
		Vector3(0.105, 0.742, 0.572),
		HOLZ
	)

	_b(
		k, Y * 0.768,
		Vector3(1.218, 0.096, 0.713),
		BIRNE, 0.022
	)

	_b(
		k, Vector3(-0.065, 0.823, 0.027),
		Vector3(0.889, 0.029, 0.496),
		GLAS, 0.009
	)

	# Kleine Armillarsphäre auf einem schweren Drehteller.
	var mitte := Vector3(-0.250, 1.126, 0.014)

	_r(k, Vector3(-0.250, 0.872, 0.014),
		Y, 0.216, 0.083, BRONZE, 24)

	_stab(
		k, Vector3(-0.250, 0.907, 0.014),
		mitte, 0.023, GOLD
	)

	_reifen(k, mitte, Z, 0.225, 0.017, MESSING)
	_reifen(k, mitte, X, 0.191, 0.014, BRONZE)
	_reifen(k, mitte, Vector3(0.28, 1, 0.15),
		0.159, 0.012, GOLD)

	_ellipsoid(k, mitte, Vector3.ONE * 0.054, OPAL)

	# Feinmechanische Drehbank mit Spindel und Handrad.
	_b(
		k, Vector3(0.276, 0.874, 0.049),
		Vector3(0.409, 0.083, 0.244),
		EISEN
	)

	for s: float in [-1.0, 1.0]:
		_b(
			k, Vector3(0.276 + s * 0.157, 0.972, 0.049),
			Vector3(0.091, 0.141, 0.175),
			ROSE
		)

	_r(k, Vector3(0.276, 1.017, 0.049), X,
		0.035, 0.329, ALU, 12)

	_reifen(k, Vector3(0.495, 1.017, 0.049), X,
		0.079, 0.013, MESSING, 16)

	_stab(
		k, Vector3(0.428, 1.017, 0.049),
		Vector3(0.504, 1.017, 0.049),
		0.016, BRONZE
	)

	for j: int in 3:
		var a := TAU * float(j) / 3.0
		var d := Vector3(0, cos(a), sin(a))

		_stab(
			k, Vector3(0.495, 1.017, 0.049),
			Vector3(0.495, 1.017, 0.049) + d * 0.078,
			0.009, MESSING
		)

	# An der Rückkante hängen die Linsenfassungen nach Durchmesser.
	_b(
		k, Vector3(0, 1.139, -0.309),
		Vector3(1.119, 0.658, 0.054),
		HOLZ
	)

	for j: int in 6:
		var x := -0.448 + float(j) * 0.177

		_stab(
			k, Vector3(x, 1.366, -0.290),
			Vector3(x, 1.366, -0.231),
			0.012, MESSING
		)

		_reifen(
			k, Vector3(x, 1.310, -0.234),
			Z, 0.052 + float(j % 3) * 0.009,
			0.011, GOLD, 16
		)

	_fest(
		"su_werktisch", k,
		_kab(-0.811, BODEN, -0.985), "kanzel"
	)


func _speicher() -> void:
	var k := MeshKit.new()

	_b(
		k, Y * 0.474,
		Vector3(0.61, 0.968, 0.64),
		PFLAUME, 0.048
	)

	for j: int in 4:
		var y := 0.137 + float(j) * 0.223

		_b(
			k, Vector3(0, y, 0.328),
			Vector3(0.531, 0.192, 0.043),
			ROSE, 0.015
		)

		_b(
			k, Vector3(-0.052, y, 0.357),
			Vector3(0.231, 0.044, 0.028),
			MESSING
		)

		for i: int in 2:
			_r(k, Vector3(0.128 + i * 0.063, y, 0.356),
				Z, 0.017, 0.028, OPAL, 10, 0.65)

	_fest(
		"su_akku", k,
		_kab(1.054, BODEN, -1.146), "kanzel"
	)

	_geraet("su_akku", "Bordspeicher", {}, {"strom": "akku_plus"})

	k = MeshKit.new()

	_b(
		k, Y * 0.512,
		Vector3(0.50, 1.044, 0.66),
		WEIN, 0.042
	)

	_b(
		k, Vector3(0, 0.520, 0.337),
		Vector3(0.446, 0.954, 0.041),
		BRONZE, 0.019
	)

	for j: int in 3:
		var y := 0.229 + j * 0.266

		_b(
			k, Vector3(0, y, 0.365),
			Vector3(0.362, 0.205, 0.038),
			PFLAUME
		)

		_r(k, Vector3(-0.086, y, 0.397),
			Z, 0.059, 0.052, EMAILLE, 16)

		_b(
			k, Vector3(0.067, y, 0.394),
			Vector3(0.097, 0.036, 0.028),
			OPAL, 0.005, Vector3.ZERO, 0.77
		)

	_fest(
		"su_verteiler", k,
		_kab(0.101, BODEN, -1.171), "kanzel"
	)

	_geraet(
		"su_verteiler", "Meridian-Bordverteiler",
		{"strom": "verteiler_ein"},
		{"strom": "ring"}
	)


func _leselicht() -> void:
	var k := MeshKit.new()

	_b(
		k, Vector3(0, -0.039, 0),
		Vector3(0.953, 0.098, 0.203),
		BRONZE, 0.027
	)

	_b(
		k, Vector3(0, -0.105, 0),
		Vector3(0.867, 0.058, 0.156),
		LICHT, 0.024, Vector3.ZERO, 1.6
	)

	var m := Look.variant(0.91).duplicate() as ShaderMaterial

	_fest(
		"su_leselicht", k,
		_kab(-0.263, DECKE, -0.871),
		"kanzel", Basis.IDENTITY, m
	)

	var o := OmniLight3D.new()
	o.position = _kab(-0.263, 2.367, -0.634)
	o.light_color = Color("ffe7bb")
	o.light_energy = 1.48
	o.omni_range = 5.24
	o.shadow_enabled = true
	o.set_meta("raum", "kanzel")
	o.set_meta("e", o.light_energy)
	w.add_child(o)

	w.bauteil("su_leselicht").set_meta("licht", o)

	if not w._lampen.has("kanzel"):
		w._lampen["kanzel"] = []

	w._lampen["kanzel"].push_back([o, m, false])

	_geraet(
		"su_leselicht", "Licht der Optikerwerkstatt",
		{"strom": "leselicht"}, {}, ["kanzel"]
	)


# ---------------------------------------------------------------------------
# Meridianbogen
# ---------------------------------------------------------------------------

static func _bogenpunkt(
	a: float,
	r: float,
	z: float
) -> Vector3:
	return Vector3(cos(a) * r, sin(a) * r, z)


func _bogenteil(
	id: String,
	a: float,
	b: float,
	ri: float,
	ra: float,
	tiefe: float,
	c: Color
) -> void:
	var p := PackedVector3Array()
	var q := PackedVector3Array()

	for z: float in [-tiefe, tiefe]:
		var e := PackedVector3Array([
			_bogenpunkt(a, ri, z),
			_bogenpunkt(a, ra, z),
			_bogenpunkt(b, ra, z),
			_bogenpunkt(b, ri, z)
		])

		if z < 0:
			p = e
		else:
			q = e

	w.ringplatte(id, p, q, c, "#haut", metall)


func _bogen() -> void:
	const N := 17

	var schritt := PI / float(N)
	const FUGE := 0.0028
	const TIEFE := 0.084
	const BISS := 0.009

	var faktor := cos(schritt * 0.5 - FUGE)

	for j: int in N:
		var a := float(j) * schritt
		var b := float(j + 1) * schritt

		# An den Stößen bleiben die einzelnen Bogenfelder getrennt.
		# Nur die zwei Bogenfüße reichen in das begehbare Ringfeld.
		var anfang := a + FUGE if j > 0 else -0.00175
		var ende := b - FUGE if j < N - 1 else PI + 0.00175

		_bogenteil(
			"su_bogen_aussen_%02d" % j,
			anfang, ende,
			5.37, 5.57, TIEFE, BRONZE
		)

		_bogenteil(
			"su_bogen_innen_%02d" % j,
			anfang, ende,
			4.94, 5.05, TIEFE, EMAILLE
		)

	# Eine aufgesetzte Lasche verbindet jeweils zwei äußere und
	# zwei innere Segmente. Ihre Befestigungstiefe beträgt 9 mm.
	for j: int in range(1, N):
		var a := float(j) * schritt

		var radial := Vector3(cos(a), sin(a), 0)
		var tangent := Vector3(-sin(a), cos(a), 0)

		var p := PackedVector3Array()
		var q := PackedVector3Array()

		for z: float in [-0.129, -TIEFE + BISS]:
			var rand := PackedVector3Array([
				radial * 4.961 - tangent * 0.105 + Z * z,
				radial * 5.527 - tangent * 0.105 + Z * z,
				radial * 5.527 + tangent * 0.105 + Z * z,
				radial * 4.961 + tangent * 0.105 + Z * z
			])

			if z < -0.10:
				p = rand
			else:
				q = rand

		w.ringplatte(
			"su_bogen_steg_%02d" % j,
			p, q, MESSING, "#haut", metall
		)

	var k := MeshKit.new()

	# Die Laufkatze sitzt am Zenit mit dem Objektiv nach unten.
	_b(
		k, Vector3.ZERO,
		Vector3(0.557, 0.139, 0.415),
		PFLAUME, 0.032
	)

	for s: float in [-1.0, 1.0]:
		_r(k, Vector3(s * 0.186, -0.092, 0),
			Z, 0.082, 0.447, MESSING)

		_b(
			k, Vector3(s * 0.205, -0.202, 0),
			Vector3(0.075, 0.238, 0.184),
			BRONZE
		)

	_r(k, Vector3(0, -0.292, 0), Y,
		0.238, 0.142, ROSE, 24)

	_r(k, Vector3(0, -0.411, 0), Y,
		0.196, 0.116, EISEN, 24)

	_r(k, Vector3(0, -0.474, 0), Y,
		0.159, 0.034, OPAL, 24, 1.13)

	_reifen(k, Vector3(0, -0.473, 0), Y,
		0.188, 0.023, GOLD)

	var y := 4.94 * faktor - 0.059

	var m := Look.variant(0.88).duplicate() as ShaderMaterial

	_fest(
		"su_laufkatze", k,
		Vector3(0, y, 0), "#haut", Basis.IDENTITY, m
	)

	_messlicht(
		"su_laufkatze", Vector3(0, y - 0.564, 0),
		m, OPAL, 0.39
	)

	_geraet(
		"su_laufkatze", "Zenit-Laufkatze",
		{"strom": "zenit", "daten": "zenit"},
		{}, ["su_laufkatze"]
	)


# ---------------------------------------------------------------------------
# Optische Messköpfe
# ---------------------------------------------------------------------------

func _messlicht(
	id: String,
	p: Vector3,
	m: ShaderMaterial,
	c: Color,
	energie: float
) -> void:
	var o := OmniLight3D.new()

	o.position = p
	o.light_color = c
	o.light_energy = energie
	o.omni_range = 2.35
	o.shadow_enabled = false
	o.set_meta("raum", "#haut")
	o.set_meta("e", o.light_energy)

	w.add_child(o)
	w.bauteil(id).set_meta("licht", o)

	if not w._lampen.has(id):
		w._lampen[id] = []

	w._lampen[id].push_back([o, m, false])


func _optiken() -> void:
	for j: int in MESSORTE.size():
		var i: int = MESSORTE[j]
		var id := "su_messkopf_%02d" % i

		var k := MeshKit.new()

		# Der Fuß kragt nach innen über die freie Ringöffnung.
		_b(
			k, Vector3(-0.055, 0.053, 0),
			Vector3(0.911, 0.126, 0.564),
			PFLAUME, 0.031
		)

		_r(k, Vector3(-0.14, 0.175, 0),
			Y, 0.309, 0.141, SAMT, 24)

		_r(k, Vector3(-0.14, 0.270, 0),
			Y, 0.277, 0.069, MESSING, 24)

		var h := 0.942 + float(j % 3) * 0.143

		_r(
			k, Vector3(-0.14, (0.292 + h - 0.244) * 0.5, 0),
			Y, 0.119, h - 0.292 - 0.226,
			BRONZE, 16
		)

		# Zwei Lagerwangen halten das schwenkbare Messrohr.
		for s: float in [-1.0, 1.0]:
			_b(
				k, Vector3(-0.14, h - 0.193, s * 0.281),
				Vector3(0.141, 0.433, 0.057),
				MESSING
			)

			_r(k, Vector3(-0.14, h, s * 0.293),
				Z, 0.084, 0.115, PFLAUME, 16)

		_b(
			k, Vector3(-0.14, h - 0.362, 0),
			Vector3(0.205, 0.098, 0.583),
			BRONZE
		)

		var farbe := EMAILLE if j % 2 == 0 else SAMT

		_r(
			k, Vector3(-0.14, h, 0),
			-X, 0.218, 0.878,
			farbe, 24, 0.0, 0.252
		)

		_r(k, Vector3(-0.598, h, 0),
			X, 0.267, 0.079, BRONZE, 24)

		_r(k, Vector3(-0.647, h, 0),
			X, 0.222, 0.034, OPAL, 24, 1.24)

		_reifen(
			k, Vector3(-0.659, h, 0),
			X, 0.249, 0.025, GOLD, 28
		)

		_r(k, Vector3(0.32, h, 0),
			X, 0.181, 0.072, EISEN, 20)

		_r(k, Vector3(0.373, h, 0),
			X, 0.112, 0.064, MESSING, 20)

		_r(k, Vector3(0.414, h, 0),
			X, 0.076, 0.036, GLAS, 16)

		# Die sechs Köpfe tragen unterschiedliche Okularfassungen.
		for n: int in 1 + j % 3:
			_reifen(
				k, Vector3(0.122 + n * 0.058, h, 0),
				X, 0.227, 0.015, MESSING, 24
			)

		if j == 1 or j == 4:
			_reifen(
				k, Vector3(-0.14, h, 0),
				Z, 0.331, 0.026, GOLD, 32
			)

		if j == 2 or j == 5:
			_b(
				k, Vector3(-0.273, h + 0.256, 0),
				Vector3(0.287, 0.059, 0.228),
				ROSE
			)

		var m := Look.variant(0.86).duplicate() as ShaderMaterial

		_fest(
			id, k, _ort(i, 4.97, 0.0),
			"#haut", _radial(i), m
		)

		_messlicht(
			id, _ort(i, 4.218, h),
			m, OPAL, 0.27
		)

		var anschluss := "optik_%02d" % i

		_geraet(
			id, String(MESSNAMEN[j]),
			{"strom": anschluss, "daten": anschluss},
			{}, [id]
		)


# ---------------------------------------------------------------------------
# Zwei hängende Maschinenhäuser
# ---------------------------------------------------------------------------

func _maschinen() -> void:
	for s: int in [-1, 1]:
		var tag := _tag(s)
		var x := float(s) * 2.06

		_box(
			"su_maschinenjoch_" + tag,
			Vector3(x, -0.419, 5.61),
			Vector3(0.426, 0.458, 0.456),
			BRONZE
		)

		var k := MeshKit.new()

		# Ein flacher, beidseitig gerundeter Rücken.
		var kontur := PackedVector2Array([
			Vector2(-0.61, -1.67),
			Vector2(-0.86, -1.26),
			Vector2(-0.86, 1.03),
			Vector2(-0.63, 1.51),
			Vector2(0.63, 1.51),
			Vector2(0.86, 1.03),
			Vector2(0.86, -1.26),
			Vector2(0.61, -1.67)
		])

		_mat(k, PFLAUME)
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.extrude(kontur, 0.212, 0.042)
		k.pop()

		for t: float in [-1.0, 1.0]:
			_b(
				k, Vector3(t * 0.756, -0.018, -0.091),
				Vector3(0.088, 0.186, 2.35),
				SAMT, 0.026
			)

		_fest(
			"su_maschinenhaus_" + tag,
			k, Vector3(x, -0.744, 5.555)
		)

		_tank(s)
		_pumpe(s)
		_motor(s)


func _tank(s: int) -> void:
	var tag := _tag(s)
	var id := "tank_meridian_" + tag
	var x := float(s) * 2.06

	var k := MeshKit.new()

	k.push_dir(Vector3.ZERO, Z)
	_mat(k, ROSE)

	k.lathe(PackedVector2Array([
		Vector2(0, -0.973),
		Vector2(0.221, -0.946),
		Vector2(0.384, -0.854),
		Vector2(0.469, -0.701),
		Vector2(0.486, -0.54),
		Vector2(0.486, 0.54),
		Vector2(0.469, 0.701),
		Vector2(0.384, 0.854),
		Vector2(0.221, 0.946),
		Vector2(0, 0.973)
	]), 28, 51.0)

	k.pop()

	for t: float in [-1.0, 1.0]:
		_reifen(
			k, Z * t * 0.505,
			Z, 0.493, 0.020, BRONZE, 28
		)

	_r(k, Z * 0.989, Z, 0.118, 0.093, MESSING, 16)

	_fest(id, k, Vector3(x, -1.353, 4.776))

	_geraet(
		id, "Treibstoffbehälter " + tag.to_upper(),
		{}, {"sprit": "vorrat_" + tag}
	)


func _pumpe(s: int) -> void:
	var tag := _tag(s)
	var id := "su_pumpe_" + tag
	var x := float(s) * 2.06
	var k := MeshKit.new()

	_r(k, Vector3.ZERO, Z, 0.191, 0.376, EMAILLE, 20)

	for t: float in [-1.0, 1.0]:
		_r(k, Z * t * 0.194,
			Z, 0.217, 0.041, BRONZE, 20)

		_r(k, Z * t * 0.242,
			Z, 0.106, 0.075, KUPFER, 16)

	_r(
		k, X * float(s) * 0.234,
		X, 0.126, 0.137, SAMT, 16
	)

	_r(
		k, X * float(s) * 0.316,
		X, 0.091, 0.053, MESSING, 16
	)

	_b(
		k, Vector3(0, 0.339, 0),
		Vector3(0.143, 0.347, 0.238),
		BRONZE
	)

	_fest(id, k, Vector3(x, -1.353, 6.365), "#haut",
		Basis.IDENTITY, metall)

	_geraet(
		id, "Treibstoffpumpe " + tag.to_upper(),
		{"strom": "pumpenstrom_" + tag, "sprit": "saug_" + tag},
		{"sprit": "druck_" + tag}
	)


func _motor(s: int) -> void:
	var tag := _tag(s)
	var id := "triebwerk_" + tag
	var x := float(s) * 2.06

	var k := MeshKit.new()

	k.push_dir(Vector3.ZERO, Z)

	_mat(k, BRONZE)

	k.lathe(PackedVector2Array([
		Vector2(0, -1.00),
		Vector2(0.446, -1.00),
		Vector2(0.532, -0.935),
		Vector2(0.568, -0.78),
		Vector2(0.545, -0.51),
		Vector2(0.421, -0.28),
		Vector2(0.405, -0.07),
		Vector2(0.482, 0.25),
		Vector2(0.669, 0.69),
		Vector2(0.754, 0.91),
		Vector2(0.755, 1.00),
		Vector2(0.667, 1.00),
		Vector2(0.622, 0.843),
		Vector2(0.412, 0.341),
		Vector2(0.327, 0.098),
		Vector2(0, 0.098)
	]), 32, 36.0)

	k.pop()

	_r(k, Z * -0.761, Z, 0.584, 0.094, PFLAUME, 28)

	_reifen(k, Z * -0.445, Z, 0.516, 0.036, MESSING, 28)
	_reifen(k, Z * 0.936, Z, 0.751, 0.032, GOLD, 32)

	_r(k, Z * 0.124, Z, 0.325, 0.053, HONIG, 24, 2.72)

	for j: int in 8:
		var a := TAU * float(j) / 8.0
		var d := Vector3(cos(a), sin(a), 0)

		_stab(
			k, d * 0.435 + Z * 0.061,
			d * 0.709 + Z * 0.818,
			0.021, MESSING
		)

	# Verlängerte Aufhängung. Der vordere Teil reicht bis Z 6,889.
	# Oberkante bei Y -0,840, zehn Millimeter im Maschinenrücken.
	_b(
		k, Vector3(0, 0.682, -1.013),
		Vector3(0.376, 0.220, 0.364),
		WEIN, 0.019
	)

	# Der hintere Schenkel greift am vorderen Düsenmantel an.
	_b(
		k, Vector3(0, 0.584, -0.879),
		Vector3(0.312, 0.102, 0.185),
		BRONZE, 0.013
	)

	_fest(id, k, Vector3(x, -1.632, 8.084))

	_geraet(
		id, "Manteltriebwerk " + tag.to_upper(),
		{"strom": "motorstrom_" + tag, "sprit": "duese_" + tag}
	)


# ---------------------------------------------------------------------------
# Physische Verteilerdosen und Spillwinden
# ---------------------------------------------------------------------------

func _dosen() -> void:
	for i: int in ABGRIFFE:
		var id := "su_dose_%02d" % i
		var p := _ort(i, RK, -0.350)
		var k := MeshKit.new()

		_b(
			k, Vector3.ZERO,
			Vector3(0.282, 0.320, 0.321),
			WEIN, 0.026
		)

		_b(
			k, Vector3(0, -0.170, 0),
			Vector3(0.244, 0.038, 0.282),
			BRONZE
		)

		for t: float in [-1.0, 1.0]:
			_r(k, Vector3(0, -0.083, t * 0.168),
				Z, 0.071, 0.036, MESSING, 12)

		_fest(id, k, p, "#haut", _radial(i), metall)

		dosen[i] = id
		w.dinge["technik|" + id] = w.bauteil(id)


func _winden() -> void:
	for s: int in [-1, 1]:
		var tag := _tag(s)
		var i := 8 if s > 0 else 28
		var id := "su_winde_" + tag

		var k := MeshKit.new()

		_r(k, Y * 0.046, Y, 0.251, 0.316, SAMT, 24)
		_r(k, Y * -0.132, Y, 0.267, 0.061, BRONZE, 24)

		_r(k, Y * -0.208, Y, 0.187, 0.114, EISEN, 20)

		_reifen(k, Y * -0.192, Y,
			0.191, 0.021, MESSING)

		for j: int in 8:
			var a := TAU * float(j) / 8.0

			_r(
				k, Vector3(cos(a) * 0.216, -0.167, sin(a) * 0.216),
				Y, 0.017, 0.025, GOLD, 8
			)

		_fest(id, k, _ort(i, 6.290, -0.394),
			"#haut", _radial(i), metall)

		_geraet(
			id, "Korbwinde " + ("Backbord" if s < 0 else "Steuerbord"),
			{"strom": "winde_" + tag, "daten": "winde_" + tag}
		)


# ---------------------------------------------------------------------------
# Stromversorgung der Kanzel
# ---------------------------------------------------------------------------

func _bordnetz() -> void:
	_kabel(
		"su_hauptsicherung",
		"akku_plus", "verteiler_ein",
		"su_akku", "su_verteiler", [
			_kab(0.749, 0.596, -1.131),
			_kab(0.351, 0.596, -1.131)
		], "kanzel", false, 0.034
	)

	# Das Pult erhält Leistung und speist die Steuerdaten zurück.
	# Das Bündel folgt der Kuppeldecke. Der Quergang bleibt stufenfrei.
	_kabel(
		"su_pultleitung",
		"ring", "fahrpult",
		"su_verteiler", "p_koerbe", [
			_kab(0.245, 1.174, -1.102),
			_kab(0.338, 2.361, -1.129),
			_kab(0.504, 2.539, -0.751),
			_kab(0.562, 2.541, 0.063),
			_kab(0.564, 2.534, 0.899),
			_kab(0.558, 2.491, 1.312),
			_kab(0.558, 1.309, 1.506)
		], "kanzel", true, 0.024
	)

	_kabel(
		"su_lichtleitung",
		"ring", "leselicht",
		"su_verteiler", "su_leselicht", [
			_kab(0.097, 1.174, -1.232),
			_kab(0.097, 1.398, -1.386),
			_kab(0.097, 1.849, -1.456),
			_kab(0.097, 2.268, -1.347),
			_kab(0.097, 2.470, -1.157),
			_kab(0.097, 2.552, -0.965)
		], "kanzel", false, 0.023
	)

	# Zwei getrennte Leitungen durch dieselbe offene Durchführung.
	for s: int in [-1, 1]:
		var i := 2 if s > 0 else 34
		var tag := _tag(s)
		var x := -0.056 if s < 0 else 0.252

		var p := _ort(i, RK, YK)
		var d := _d(_winkel(i))

		var port := "ring_%02d" % i

		w.kabelraum("su_einspeisung_" + tag, 0, "kanzel")
		w.kabelraum("su_einspeisung_" + tag, 3, "#haut")

		_kabel(
			"su_einspeisung_" + tag,
			"ring", port,
			"su_verteiler", String(dosen[i]), [
				_kab(x, 0.564, -1.501),
				_kab(x, 0.564, -1.941),
				_kab(x, 0.309, -2.051),
				_kab(x, -0.317, -2.051),
				Vector3(x, -0.586, -7.367),
				Vector3(float(s) * 0.658, -0.596, -6.656),
				Vector3(float(s) * 1.179, -0.596, -5.993),
				p + d * 0.538 - Y * 0.079,
				p + d * 0.141
			], "#haut", true, 0.031
		)

		_dose_in_strang(
			"su_einspeisung_" + tag, i,
			p + d * 0.141
		)


## Ein zerstörter Dosenkörper unterbricht die anschließenden Stränge.
## Die Dose ist kein unsichtbarer Verbindungsweg.
func _dose_in_strang(
	kabel_id: String,
	i: int,
	p: Vector3
) -> void:
	var n := w.bauteil(String(dosen[i]))

	for weg: Neubau.NbWeg in w._nb_wege:
		if weg.id != kabel_id:
			continue

		var strang := weg.strang

		if strang.teile.has(n):
			continue

		strang.wege.push_back([p, _ort(i, RK, YK)])
		strang.raeume.push_back("#haut")
		strang.teile.push_back(n)


# ---------------------------------------------------------------------------
# Der geschlossene elektrische Ring
# ---------------------------------------------------------------------------

func _ringnetz() -> void:
	# Beide Enden der Kette hängen an verschiedenen physischen
	# Einspeisungen desselben Verteilers.
	#
	# Beispiel:
	# Ein Schnitt 04 -> 08 lässt 08 über 12 -> 09 -> 08 versorgt.
	# Ein weiterer Schnitt 09 -> 12 isoliert 08 und 09.
	for j: int in range(ABGRIFFE.size() - 1):
		var a: int = ABGRIFFE[j]
		var b: int = ABGRIFFE[j + 1]
		var id := "su_ringkabel_%02d_%02d" % [a, b]

		var weg: Array = []
		var anfang := _ort(a, RK, YK) + _t(_winkel(a)) * 0.184
		var ende := _ort(b, RK, YK) - _t(_winkel(b)) * 0.184

		weg.push_back(anfang)

		# Die Schellen sitzen jeweils an einer Feldmitte.
		for i: int in range(a + 1, b):
			weg.push_back(_ort(i, RK, YK))

		weg.push_back(ende)

		_kabel(
			id, "ring_%02d" % a, "ring_%02d" % b,
			String(dosen[a]), String(dosen[b]),
			weg, "#haut", true, 0.032
		)

		_dose_in_strang(id, a, anfang)
		_dose_in_strang(id, b, ende)

	# Jeder Messkopf besitzt eine einzeln trennbare Stichleitung.
	for i: int in MESSORTE:
		var id := "su_optikkabel_%02d" % i
		var anschluss := "optik_%02d" % i
		var start := _ort(i, RK - 0.141, YK)

		_kabel(
			id, "ring_%02d" % i, anschluss,
			String(dosen[i]), "su_messkopf_%02d" % i, [
				start,
				_ort(i, 5.202, -0.592),
				_ort(i, 4.762, -0.612),
				_ort(i, 4.532, -0.379),
				_ort(i, 4.532, -0.010)
			], "#haut", true, 0.024
		)

		_dose_in_strang(id, i, start)

	# Kurzer Abgang zu jeder der beiden Winden.
	for s: int in [-1, 1]:
		var tag := _tag(s)
		var i := 8 if s > 0 else 28
		var id := "su_windenkabel_" + tag
		var start := _ort(i, RK + 0.141, YK)

		_kabel(
			id, "ring_%02d" % i, "winde_" + tag,
			String(dosen[i]), "su_winde_" + tag, [
				start,
				_ort(i, 5.837, -0.457),
				_ort(i, 6.039, -0.406)
			], "#haut", true, 0.028
		)

		_dose_in_strang(id, i, start)

	_bogenkabel()


func _bogenkabel() -> void:
	# Das flexible Kabel liegt an der achteren Flanke des Messbogens.
	# Die Stromversorgung der Laufkatze kann separat getroffen werden.
	var p: Array = [
		_ort(9, RK - 0.141, YK),
		Vector3(5.174, -0.575, 0.185),
		Vector3(4.702, -0.568, 0.185),
		Vector3(4.702, 0.037, 0.185),
		Vector3(4.986, 0.217, 0.185)
	]

	for j: int in range(1, 10):
		var a := PI * 0.5 * float(j) / 10.0
		p.push_back(_bogenpunkt(a, 4.986, 0.185))

	# Die letzte Schelle sitzt auf dem Bogen.
	# Der kurze freie Bogen läuft von hinten in die Laufkatze.
	p.push_back(Vector3(0.491, 4.941, 0.185))
	p.push_back(Vector3(0.162, 4.858, 0.2075))

	_kabel(
		"su_zenitkabel", "ring_09", "zenit",
		String(dosen[9]), "su_laufkatze",
		p, "#haut", true, 0.024, Vector3.ZERO
	)

	_dose_in_strang("su_zenitkabel", 9, p[0])


# ---------------------------------------------------------------------------
# Antrieb
# ---------------------------------------------------------------------------

func _maschinennetz() -> void:
	for s: int in [-1, 1]:
		var tag := _tag(s)
		var x := float(s) * 2.06
		var i := 16 if s > 0 else 20
		var bus := "ring_%02d" % i
		var dose := String(dosen[i])

		_rohr(
			"su_saugrohr_" + tag,
			"vorrat_" + tag, "saug_" + tag,
			"tank_meridian_" + tag, "su_pumpe_" + tag, [
				Vector3(x, -1.353, 5.8115),
				Vector3(x, -1.353, 6.0855)
			]
		)

		_rohr(
			"su_druckrohr_" + tag,
			"druck_" + tag, "duese_" + tag,
			"su_pumpe_" + tag, "triebwerk_" + tag, [
				Vector3(x, -1.353, 6.6445),
				Vector3(x, -1.353, 7.084)
			]
		)

		var start := _ort(i, RK + 0.141, YK)
		var id := "su_pumpenkabel_" + tag

		_kabel(
			id, bus, "pumpenstrom_" + tag,
			dose, "su_pumpe_" + tag, [
				start,
				Vector3(x + s * 0.324, -0.535, 5.396),
				Vector3(x + s * 0.683, -0.543, 5.617),
				Vector3(x + s * 0.939, -0.697, 5.86),
				Vector3(x + s * 0.949, -1.016, 6.128),
				Vector3(x + s * 0.601, -1.282, 6.365),
				Vector3(x + s * 0.3425, -1.353, 6.365)
			], "#haut", false, 0.025
		)

		_dose_in_strang(id, i, start)

		start = _ort(i, RK - 0.141, YK)
		id = "su_motorkabel_" + tag

		_kabel(
			id, bus, "motorstrom_" + tag,
			dose, "triebwerk_" + tag, [
				start,
				Vector3(x - s * 0.571, -0.551, 5.096),
				Vector3(x - s * 0.945, -0.662, 5.498),
				Vector3(x - s * 0.957, -0.916, 6.134),
				Vector3(x - s * 0.853, -1.073, 6.671),
				Vector3(x - s * 0.822, -1.472, 7.315),
				Vector3(x - s * 0.584, -1.632, 7.323)
			], "#haut", false, 0.027
		)

		_dose_in_strang(id, i, start)


# ---------------------------------------------------------------------------
# Arbeitskörbe
# ---------------------------------------------------------------------------

func _koerbe() -> void:
	for s: int in [-1, 1]:
		var tag := _tag(s)

		var korb := Fahrkorb.new()
		korb.name = "Meridian_Korb_" + tag

		korb.einrichten(
			w, s,
			"su_korb_" + tag,
			"su_winde_" + tag
		)

		w.add_child(korb)


# ---------------------------------------------------------------------------
# Begehbarkeit
# ---------------------------------------------------------------------------

func _freiraum() -> void:
	# Freier Quergang zwischen beiden Türen.
	w.freiraum(
		"sonnenuhr_quergang",
		Neubau.grenzen(
			_kab(-2.405, 0.292, -0.56),
			_kab(2.405, 2.205, 0.56)
		)
	)

	for s: int in [-1, 1]:
		var tag := _tag(s)

		w.freiraum(
			"sonnenuhr_einstieg_" + tag,
			Neubau.grenzen(
				_kab(s * 2.405, 0.178, -0.57),
				_kab(s * 2.86, 2.18, 0.57)
			)
		)

	# Die schmalste Stelle liegt neben den beiden Bogenfüßen.
	# Kleine, achsenparallele Prüffelder an den vier Hauptachsen.
	for i: int in [9, 27]:
		var a := _winkel(i)
		var p := _d(a) * 6.262

		w.freiraum(
			"sonnenuhr_bogenweg_%02d" % i,
			Neubau.kasten(
				p + Y * 0.948,
				Vector3(1.166, 1.82, 0.514)
			)
		)

	w.freiraum(
		"sonnenuhr_heckweg",
		Neubau.grenzen(
			Vector3(-0.43, 0.054, 5.59),
			Vector3(0.43, 1.94, 6.79)
		)
	)

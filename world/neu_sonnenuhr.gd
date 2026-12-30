extends RefCounted

## MERIDIAN INSTRUMENTENMANUFAKTUR
## SONNENUHR · Messbühne M 36
##
## Optische Werkstatt für die Vermessung geborgener Maschinen.
## Die Optiken sitzen auf abgestuften Instrumentensockeln.
## Radiale Rippen und eingelassene Kassetten gliedern den Messkreis.
## Die Bogenfüße besitzen eigene, verschraubte Widerlager.
## Die Maschinen hängen an profilierten Tragjochen.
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
const SEITEN := [-1.0, 1.0]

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
		"su_bogenfuss": "Widerlager des Meridianbogens",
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
		"su_fabrikschild": "Herstellerplakette",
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
	dosen.clear()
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

	w._nb_schiff = w._nb_schiff.merge(
		Neubau.grenzen(
			Vector3(-8.81, -2.47, -7.91),
			Vector3(8.81, 5.72, 9.12)
		)
	)


# ===========================================================================
# Grundformen
# ===========================================================================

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
		k.mat(c, 0.08, 0.18, clampf(e, 0.0, 1.0))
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
	k.cyl(r, h, n, minf(0.006, r * 0.055), r2)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.00000001:
		return
	_r(k, (a + b) * 0.5, d, r, d.length(), c, 12)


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


## Profilierter, hohler Bund mit geschlossenen Stirnflächen.
static func _bund(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	ra: float,
	ri: float,
	h: float,
	c: Color,
	n: int = 24
) -> void:
	var f := minf(0.006, minf(h * 0.22, (ra - ri) * 0.24))

	_mat(k, c)
	k.push_dir(p, achse)

	k.lathe(PackedVector2Array([
		Vector2(ra - f, -h * 0.5),
		Vector2(ra, -h * 0.5 + f),
		Vector2(ra, h * 0.5 - f),
		Vector2(ra - f, h * 0.5),
		Vector2(ri, h * 0.5),
		Vector2(ri, -h * 0.5),
		Vector2(ra - f, -h * 0.5)
	]), n, 24.0)

	k.pop()


## Sechskantkopf mit geschlossener Unterlegscheibe.
static func _bolzen(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r: float = 0.023,
	c: Color = GOLD
) -> void:
	var n := normal.normalized()
	var h := r * 0.28

	_mat(k, BRONZE)
	k.push_dir(p + n * h * 0.5, n)
	k.cyl(r * 1.30, h, 12, 0.0)
	k.pop()

	_mat(k, c)
	k.push_dir(p + n * (h + r * 0.29), n)
	k.cyl(r, r * 0.58, 6, r * 0.07)
	k.pop()


## Achtseitige, waagerechte Montageplatte.
static func _sockel(
	k: MeshKit,
	p: Vector3,
	wert_x: float,
	wert_z: float,
	h: float,
	ecke: float,
	c: Color
) -> void:
	var a := wert_x * 0.5
	var b := wert_z * 0.5

	var poly := PackedVector2Array([
		Vector2(-a + ecke, -b),
		Vector2(a - ecke, -b),
		Vector2(a, -b + ecke),
		Vector2(a, b - ecke),
		Vector2(a - ecke, b),
		Vector2(-a + ecke, b),
		Vector2(-a, b - ecke),
		Vector2(-a, -b + ecke)
	])

	_mat(k, c)
	k.push_x(Transform3D(Basis(X, Z, -Y), p))
	k.extrude(poly, h, 0.0)
	k.pop()


## Rechteckige Fassung mit echtem, offenem Innenfeld.
static func _fassung(
	k: MeshKit,
	p: Vector3,
	b: Basis,
	breite: float,
	hoehe: float,
	rand: float,
	tiefe: float,
	c: Color
) -> void:
	var aussen := MeshKit.round_rect(
		breite, hoehe, rand * 1.4, 3
	)

	var innerer := MeshKit.round_rect(
		breite - rand * 2.0,
		hoehe - rand * 2.0,
		rand * 0.4, 3
	)

	_mat(k, c)
	k.push_x(Transform3D(b, p))
	k.frame(aussen, innerer, tiefe)
	k.pop()


## Geschlossene dreieckige Versteifungsrippe in der XY-Ebene.
static func _rippe(
	k: MeshKit,
	p: Vector3,
	breite: float,
	hoehe: float,
	tiefe: float,
	c: Color
) -> void:
	_mat(k, c)
	k.push(p)

	k.extrude(PackedVector2Array([
		Vector2.ZERO,
		Vector2(breite, 0),
		Vector2(0, hoehe)
	]), tiefe, 0.0)

	k.pop()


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


# ===========================================================================
# Sichtzellen und Zugänge
# ===========================================================================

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

	for s: int in [-1, 1]:
		var tag := _tag(s)

		var e := Neubau.grenzen(
			_kab(s * 1.51, BODEN, -0.77),
			_kab(s * 2.49, 2.30, 0.77)
		)

		w._cell(
			"su_einstieg_" + tag,
			e.position, e.end, "tuer", X * float(s)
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


# ===========================================================================
# Messkreis mit profilierten Ringfeldern
# ===========================================================================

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

		_sektor(
			"su_ringfeld_" + id,
			a - halb, a + halb,
			RI, RA, -0.20, 0.0,
			c, emaille, i == 0
		)

		var f := a + deg_to_rad(5.0)

		_sektor(
			"su_flansch_" + id,
			f - flanschhalb, f + flanschhalb,
			4.88, 6.91, -0.34, -0.20,
			BRONZE, metall
		)

		_sektor(
			"su_schiene_" + id,
			a - schienenhalb, a + schienenhalb,
			6.765, 6.94, -0.468, -0.34,
			BRONZE, metall
		)

		_sektor(
			"su_innenring_" + id,
			a - schienenhalb, a + schienenhalb,
			4.91, 5.085, -0.458, -0.34,
			PFLAUME, emaille
		)

		_ringkassette(i)

		if i <= 2 or i >= 34:
			continue

		if i in MESSORTE or i in [3, 9, 27, 33]:
			continue

		_sektor(
			"su_teilung_" + id,
			a - deg_to_rad(0.155),
			a + deg_to_rad(0.155),
			5.02, 5.66 if i % 3 == 0 else 5.34,
			0.0, 0.012,
			PFLAUME, emaille
		)

		if i % 3 == 0:
			var k := MeshKit.new()

			_sockel(k, Y * 0.006,
				0.366, 0.532, 0.012, 0.038, MESSING)

			_fassung(k, Y * 0.021, Basis(X, -Z, Y),
				0.342, 0.506, 0.021, 0.018, BRONZE)

			_b(k, Y * 0.017,
				Vector3(0.286, 0.010, 0.447),
				PFLAUME, 0.003)

			_schrift(
				k, Y * 0.0225,
				Vector3(-90, 90, 0),
				"%03d" % (i * 10), 0.107,
				ELFENBEIN
			)

			_fest(
				"su_grad_" + id, k,
				_ort(i, 5.98, 0.0),
				"#haut", _radial(i), metall
			)


func _ringkassette(i: int) -> void:
	var k := MeshKit.new()

	# Die Unterseite erhält zwei tragende Rippen.
	# Beide liegen innerhalb der radialen Flanschgrenzen.
	for sz: float in SEITEN:
		_b(k, Vector3(5.875, -0.239, sz * 0.247),
			Vector3(1.65, 0.078, 0.052),
			BRONZE, 0.005)

		_b(k, Vector3(6.23, -0.302, sz * 0.247),
			Vector3(0.82, 0.048, 0.088),
			MESSING, 0.005)

	# Steg zur äußeren Laufkranzschiene.
	_b(k, Vector3(6.822, -0.27, 0),
		Vector3(0.102, 0.14, 0.58), EISEN, 0.005)

	# Gesonderte Auflage für den inneren Versteifungsring.
	_b(k, Vector3(4.97, -0.27, 0),
		Vector3(0.102, 0.14, 0.44), BRONZE, 0.005)

	# Große, nach unten offene Wartungsfassung.
	# An den Maschinenjochen und Winden bleiben die Anschlussräume frei.
	if i not in [8, 16, 20, 28]:
		_fassung(
			k, Vector3(6.205, -0.224, 0),
			Basis(X, Z, -Y),
			0.87, 0.384, 0.043, 0.048, PFLAUME
		)

		_b(k, Vector3(6.205, -0.209, 0),
			Vector3(0.764, 0.018, 0.280),
			SAMT, 0.004)

		for j: int in 5:
			var x := 5.925 + float(j) * 0.14

			_b(k, Vector3(x, -0.226, 0),
				Vector3(0.023, 0.016, 0.218),
				KUPFER, 0.003)

	# Bündige Randbeschläge oberhalb des Laufkranzes.
	# Die Durchstiege und die Kanzelgrundfläche bleiben frei.
	if i >= 3 and i <= 33:
		for sz: float in SEITEN:
			var p := Vector3(6.65, 0.006, sz * 0.354)

			_sockel(k, p, 0.276, 0.119, 0.012, 0.025, BRONZE)

			for sx: float in SEITEN:
				_bolzen(k,
					p + Vector3(sx * 0.086, 0.006, 0),
					Y, 0.014)

	_fest(
		"su_ringkassette_%02d" % i,
		k, Vector3.ZERO, "#haut", _radial(i), metall
	)


# ===========================================================================
# Achtseitige Messkanzel
# ===========================================================================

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
	_platte("su_kanzelboden_vorn",
		-1.865, -0.845, 1.432, 2.425,
		0.0, BODEN, PFLAUME)

	_platte("su_kanzelboden_mitte",
		-0.845, 0.845, 2.425, 2.425,
		0.0, BODEN, PFLAUME)

	_platte("su_kanzelboden_hinten",
		0.845, 1.865, 2.425, 1.432,
		0.0, BODEN, PFLAUME)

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
			_facette(
				"su_sturz_" + id, p, q,
				2.335, DECKE,
				0.872, 0.84, 0.062,
				BRONZE, metall
			)
			continue

		if i == 0:
			var links := Vector2(-0.225, -TIEFE)
			var rechts := Vector2(0.426, -TIEFE)

			_facette("su_brust_vorn_unten", p, q,
				BODEN, 0.374, 1.0, 1.0, 0.058,
				ROSE, emaille)

			_facette("su_brust_vorn_bb", p, links,
				0.374, 0.746, 1.0, 1.0, 0.058,
				ROSE, emaille)

			_facette("su_brust_vorn_sb", rechts, q,
				0.374, 0.746, 1.0, 1.0, 0.058,
				ROSE, emaille)

			_facette("su_brust_vorn_oben", p, q,
				0.746, 1.035, 1.0, 1.0, 0.058,
				ROSE, emaille)
		else:
			_facette("su_brust_" + id, p, q,
				BODEN, 1.035, 1.0, 1.0, 0.058,
				ROSE if i % 2 == 0 else LACHS,
				emaille)

		var l := p.lerp(q, 0.051)
		var r := p.lerp(q, 0.949)
		var rand := 0.014 / p.distance_to(q)

		_facette("su_sprosse_" + id + "_l",
			p.lerp(q, rand), l, 1.035, DECKE,
			0.992, 0.84, 0.045, BRONZE, metall)

		_facette("su_sprosse_" + id + "_r",
			r, p.lerp(q, 1.0 - rand), 1.035, DECKE,
			0.992, 0.84, 0.045, BRONZE, metall)

		_facette("su_fenster_" + id,
			l, r, 1.035, DECKE,
			0.982, 0.822, 0.023, Color.WHITE, glas)

		_brustkassette(i, p, q)

	_platte("su_kanzeldach_vorn",
		-1.554, -0.71, 1.201, 2.022,
		DECKE, 2.775, ELFENBEIN)

	_platte("su_kanzeldach_mitte",
		-0.71, 0.71, 2.022, 2.022,
		DECKE, 2.775, EMAILLE)

	_platte("su_kanzeldach_hinten",
		0.71, 1.554, 2.022, 1.201,
		DECKE, 2.775, ELFENBEIN)

	_kuppel()

	var schild := MeshKit.new()

	_b(schild, Vector3.ZERO,
		Vector3(1.323, 0.198, 0.034),
		WEIN, 0.012)

	_schrift(schild, Vector3(0, 0, -0.0175),
		Vector3(0, 180, 0),
		"MERIDIAN", 0.118, GOLD)

	for s: float in SEITEN:
		_bolzen(schild, Vector3(s * 0.595, 0, -0.017),
			V, 0.016)

	_fest("su_fabrikschild", schild,
		_kab(0, 0.881, -1.817), "#haut")


func _brustkassette(i: int, p: Vector2, q: Vector2) -> void:
	var k := MeshKit.new()

	var richtung := Vector3(q.x - p.x, 0, q.y - p.y)
	var breite := richtung.length()
	var u := richtung.normalized()
	var n := u.cross(Y).normalized()

	if n.dot(Vector3(p.x, 0, p.y)) < 0.0:
		n = -n

	var basis := Basis(Y.cross(n), Y, n)
	var mitte := _kab(
		(p.x + q.x) * 0.5, 0.0, (p.y + q.y) * 0.5
	)

	# Durchgehender Sockel trägt die Brüstung über dem Bodenrand.
	_b(k, Vector3(0, 0.194, 0.022),
		Vector3(breite - 0.10, 0.108, 0.044),
		BRONZE, 0.008)

	if i != 0:
		var feld := breite - 0.22

		_fassung(k, Vector3(0, 0.593, 0.024),
			Basis.IDENTITY, feld, 0.546,
			0.049, 0.048, MESSING)

		_b(k, Vector3(0, 0.593, 0.011),
			Vector3(feld - 0.13, 0.416, 0.022),
			SAMT if i % 2 == 0 else ROSE, 0.008)

		for s: float in SEITEN:
			_b(k, Vector3(s * (feld * 0.5 - 0.115), 0.593, 0.031),
				Vector3(0.035, 0.345, 0.018),
				GOLD, 0.004)

	# Die Sohlbank schließt die geneigten Fensterelemente nach unten ab.
	if i != 0:
		_b(k, Vector3(0, 0.994, 0.029),
			Vector3(breite - 0.08, 0.082, 0.058),
			BRONZE, 0.008)

	_fest("su_brustkassette_%02d" % i,
		k, mitte, "#haut", basis)


func _kuppel() -> void:
	var k := MeshKit.new()

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.30, 1, 1))

	# Geschlossener Dachflansch mit freier Innenöffnung.
	_bund(k, Y * 0.025, Y,
		1.355, 1.218, 0.050, BRONZE, 48)

	_mat(k, EMAILLE)

	k.lathe(PackedVector2Array([
		Vector2(0, 0.0),
		Vector2(1.213, 0.0),
		Vector2(1.213, 0.050),
		Vector2(1.302, 0.050),
		Vector2(1.245, 0.108),
		Vector2(1.06, 0.175),
		Vector2(0.77, 0.242),
		Vector2(0.37, 0.286),
		Vector2(0, 0.286)
	]), 48, 48.0)

	for j: int in 20:
		var a := TAU * float(j) / 20.0

		_bolzen(k,
			Vector3(cos(a) * 1.329, 0.050, sin(a) * 1.329),
			Y, 0.013, GOLD)

	k.pop()

	_bund(k, Y * 0.308, Y,
		0.359, 0.285, 0.044, BRONZE, 32)

	_r(k, Y * 0.329, Y, 0.280, 0.086, GLAS, 32)

	_fest("su_kuppel", k, _kab(0, 2.775, 0), "kanzel")


# ===========================================================================
# Arbeitsplatz des Optikers
# ===========================================================================

func _einrichtung() -> void:
	_sitz()
	_pult()
	_werktisch()
	_speicher()
	_leselicht()


func _sitz() -> void:
	var k := MeshKit.new()

	_r(k, Y * 0.046, Y, 0.287, 0.092, BRONZE, 24)
	_r(k, Y * 0.220, Y, 0.104, 0.256, MESSING, 16)
	_r(k, Y * 0.365, Y, 0.149, 0.034, PFLAUME)

	for i: int in 6:
		var a := TAU * float(i) / 6.0
		_bolzen(k, Vector3(cos(a) * 0.214, 0.092,
			sin(a) * 0.214), Y, 0.019)

	_b(k, Y * 0.443,
		Vector3(0.608, 0.122, 0.554), HOLZ, 0.035)

	_b(k, Vector3(0, 0.554, 0.036),
		Vector3(0.560, 0.100, 0.411), SAMT, 0.040)

	_b(k, Vector3(0, 0.899, -0.238),
		Vector3(0.601, 0.790, 0.137), PFLAUME, 0.044)

	_b(k, Vector3(0, 0.960, -0.134),
		Vector3(0.524, 0.650, 0.071), SAMT, 0.030)

	_b(k, Vector3(0, 1.353, -0.238),
		Vector3(0.374, 0.118, 0.143), ROSE, 0.038)

	for s: float in SEITEN:
		_r(k, Vector3(s * 0.319, 0.443, -0.090),
			X, 0.042, 0.030, MESSING, 12)

		_b(k, Vector3(s * 0.324, 0.575, -0.090),
			Vector3(0.040, 0.262, 0.052), BRONZE, 0.004)

		_b(k, Vector3(s * 0.324, 0.738, -0.025),
			Vector3(0.079, 0.064, 0.275), HOLZ, 0.012)

	_fest("su_sitz", k, _kab(0.160, BODEN, 0.915), "kanzel")


static func _zifferblatt(
	k: MeshKit,
	p: Vector3,
	r: float,
	winkel: float,
	c: Color
) -> void:
	_r(k, p, Z, r, 0.020, MESSING, 24)
	_r(k, p - Z * 0.016, Z, r * 0.86, 0.012, c, 24)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		var d := Vector3(sin(a), cos(a), 0)

		_b(k, p + d * r * 0.69 - Z * 0.024,
			Vector3(0.009, r * 0.15, 0.004),
			EISEN, 0.001, Vector3(0, 0, -i * 30.0))

	var zeiger := Vector3(sin(winkel), cos(winkel), 0)

	_b(k, p - Z * 0.025 + zeiger * r * 0.28,
		Vector3(0.010, r * 0.56, 0.006),
		WEIN, 0.001, Vector3(0, 0, -rad_to_deg(winkel)))

	_r(k, p - Z * 0.032, Z, 0.014, 0.008, BRONZE, 10)


func _pult() -> void:
	var k := MeshKit.new()

	for s: float in SEITEN:
		_b(k, Vector3(s * 0.556, 0.040, 0),
			Vector3(0.197, 0.080, 0.378), PFLAUME)

		_b(k, Vector3(s * 0.556, 0.390, 0),
			Vector3(0.097, 0.620, 0.318), BRONZE)

		for t: float in SEITEN:
			_bolzen(k, Vector3(s * 0.556 + t * 0.073,
				0.080, 0), Y, 0.013)

	_b(k, Y * 0.768,
		Vector3(1.532, 0.136, 0.398), BIRNE, 0.027)

	_b(k, Vector3(0, 1.0025, 0.081),
		Vector3(1.441, 0.333, 0.139), PFLAUME, 0.024)

	_b(k, Vector3(0, 1.009, -0.0045),
		Vector3(0.566, 0.262, 0.032), ANZEIGE)

	for j: int in 5:
		_b(k, Vector3(-0.063, 0.917 + j * 0.042, -0.0255),
			Vector3(0.281 + (j % 3) * 0.052, 0.012, 0.010),
			OPAL, 0.002, Vector3.ZERO, 0.72)

	_zifferblatt(k, Vector3(-0.493, 1.008, 0.0015),
		0.132, 0.67, EMAILLE)

	_zifferblatt(k, Vector3(0.493, 1.008, 0.0015),
		0.132, -0.89, EMAILLE)

	for s: float in SEITEN:
		_r(k, Vector3(s * 0.428, 0.856, -0.108),
			Y, 0.067, 0.040, MESSING)

		_r(k, Vector3(s * 0.428, 0.897, -0.108),
			Y, 0.046, 0.042, ROSE)

		_b(k, Vector3(s * 0.147, 0.856, -0.124),
			Vector3(0.151, 0.040, 0.088), EISEN)

		_r(k, Vector3(s * 0.147, 0.911, -0.124),
			Y, 0.016, 0.070, ALU, 12)

		_b(k, Vector3(s * 0.147, 0.962, -0.124),
			Vector3(0.069, 0.032, 0.045), ROSE, 0.008)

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

	_b(k, Vector3(-0.335, 0.360, 0),
		Vector3(0.477, 0.720, 0.608), HOLZ, 0.022)

	for j: int in 5:
		var y := 0.092 + float(j) * 0.139

		_b(k, Vector3(-0.335, y, 0.3235),
			Vector3(0.431, 0.119, 0.039), BIRNE)

		_r(k, Vector3(-0.335, y, 0.3645), Z,
			0.028, 0.043, MESSING, 12)

	_b(k, Vector3(0.491, 0.360, 0),
		Vector3(0.105, 0.720, 0.572), HOLZ)

	_b(k, Y * 0.768,
		Vector3(1.218, 0.096, 0.713), BIRNE, 0.022)

	_b(k, Vector3(-0.065, 0.826, 0.027),
		Vector3(0.889, 0.020, 0.496), GLAS, 0.006)

	# Armillarsphäre mit abgestuftem Standfuß.
	var mitte := Vector3(-0.250, 1.151, 0.014)

	_r(k, Vector3(-0.250, 0.876, 0.014),
		Y, 0.216, 0.080, BRONZE, 24)

	_r(k, Vector3(-0.250, 0.924, 0.014),
		Y, 0.065, 0.016, GOLD, 16)

	_reifen(k, mitte, Z, 0.202, 0.017, MESSING, 32)
	_reifen(k, mitte, X, 0.166, 0.014, BRONZE, 28)
	_reifen(k, mitte, Y, 0.134, 0.012, GOLD, 24)

	_stab(k, mitte - X * 0.185, mitte - X * 0.146,
		0.009, MESSING)

	_stab(k, mitte + X * 0.146, mitte + X * 0.185,
		0.009, MESSING)

	_stab(k, mitte - Z * 0.152, mitte - Z * 0.146,
		0.008, BRONZE)

	_ellipsoid(k, mitte, Vector3.ONE * 0.054, OPAL)

	_stab(k, mitte - X * 0.122, mitte - X * 0.054,
		0.009, BRONZE)

	# Drehbank auf eigenem Sockel neben der Glaseinlage.
	_b(k, Vector3(0.276, 0.862, 0.049),
		Vector3(0.409, 0.052, 0.244), EISEN)

	for s: float in SEITEN:
		_b(k, Vector3(0.276 + s * 0.157, 0.965, 0.049),
			Vector3(0.091, 0.154, 0.175), ROSE)

	_r(k, Vector3(0.276, 1.017, 0.049), X,
		0.035, 0.223, ALU, 12)

	_r(k, Vector3(0.497, 1.017, 0.049), X,
		0.020, 0.037, BRONZE, 12)

	_reifen(k, Vector3(0.495, 1.017, 0.049),
		X, 0.079, 0.013, MESSING, 16)

	for j: int in 3:
		var a := TAU * float(j) / 3.0
		var d := Vector3(0, cos(a), sin(a))
		var p := Vector3(0.495, 1.017, 0.049)

		_stab(k, p + d * 0.020, p + d * 0.066,
			0.008, MESSING)

	# Wandhalter für die sechs Fassungsmuster.
	_b(k, Vector3(0, 1.145, -0.309),
		Vector3(1.119, 0.658, 0.054), HOLZ)

	for j: int in 6:
		var x := -0.448 + float(j) * 0.177
		var radius := 0.052 + float(j % 3) * 0.009

		_bund(k, Vector3(x, 1.310, -0.267),
			Z, radius + 0.011, radius - 0.011,
			0.030, GOLD, 20)

	_fest("su_werktisch", k,
		_kab(-0.811, BODEN, -0.985), "kanzel")


func _speicher() -> void:
	var k := MeshKit.new()

	_sockel(k, Y * 0.024,
		0.676, 0.708, 0.048, 0.056, BRONZE)

	_b(k, Y * 0.503,
		Vector3(0.61, 0.910, 0.64),
		PFLAUME, 0.035)

	for j: int in 4:
		var y := 0.157 + float(j) * 0.218

		_b(k, Vector3(0, y, 0.3415),
			Vector3(0.531, 0.192, 0.043),
			ROSE, 0.013)

		_b(k, Vector3(-0.052, y, 0.377),
			Vector3(0.231, 0.044, 0.028), MESSING)

		for i: int in 2:
			_r(k, Vector3(0.128 + i * 0.063, y, 0.377),
				Z, 0.017, 0.028, OPAL, 10, 0.65)

	_fest("su_akku", k,
		_kab(1.054, BODEN, -1.146), "kanzel")

	_geraet("su_akku", "Bordspeicher", {}, {"strom": "akku_plus"})

	k = MeshKit.new()

	_sockel(k, Y * 0.024,
		0.566, 0.714, 0.048, 0.044, BRONZE)

	_b(k, Y * 0.541,
		Vector3(0.50, 0.986, 0.66), WEIN, 0.032)

	_b(k, Vector3(0, 0.540, 0.3505),
		Vector3(0.446, 0.938, 0.041), BRONZE, 0.014)

	for j: int in 3:
		var y := 0.229 + j * 0.266

		_b(k, Vector3(0, y, 0.390),
			Vector3(0.362, 0.205, 0.038), PFLAUME)

		_r(k, Vector3(-0.086, y, 0.435),
			Z, 0.059, 0.052, EMAILLE, 16)

		_b(k, Vector3(0.067, y, 0.423),
			Vector3(0.097, 0.036, 0.028),
			OPAL, 0.005, Vector3.ZERO, 0.77)

	_fest("su_verteiler", k,
		_kab(0.101, BODEN, -1.171), "kanzel")

	_geraet(
		"su_verteiler", "Meridian-Bordverteiler",
		{"strom": "verteiler_ein"},
		{"strom": "ring"}
	)


func _leselicht() -> void:
	var k := MeshKit.new()

	_sockel(k, -Y * 0.016,
		1.035, 0.257, 0.032, 0.042, MESSING)

	_b(k, -Y * 0.060,
		Vector3(0.953, 0.056, 0.203), BRONZE, 0.012)

	_b(k, -Y * 0.111,
		Vector3(0.867, 0.046, 0.156),
		LICHT, 0.018, Vector3.ZERO, 1.0)

	var m := Look.variant(0.91).duplicate() as ShaderMaterial

	_fest("su_leselicht", k,
		_kab(-0.263, DECKE, -0.871),
		"kanzel", Basis.IDENTITY, m)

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

	_geraet("su_leselicht", "Licht der Optikerwerkstatt",
		{"strom": "leselicht"}, {}, ["kanzel"])


# ===========================================================================
# Meridianbogen mit tragenden Widerlagern
# ===========================================================================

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


func _bogenfuss(s: int) -> void:
	var k := MeshKit.new()

	# Zwei getrennte Sockelwangen fassen den Bogen seitlich.
	for sz: float in SEITEN:
		_sockel(k, Vector3(0, 0.024, sz * 0.216),
			0.744, 0.264, 0.048, 0.040, BRONZE)

		_b(k, Vector3(0, 0.134, sz * 0.129),
			Vector3(0.662, 0.172, 0.090), PFLAUME, 0.008)

		for sx: float in SEITEN:
			_bolzen(k,
				Vector3(sx * 0.268, 0.048, sz * 0.263),
				Y, 0.023)

			_rippe(k,
				Vector3(sx * 0.239, 0.048, sz * 0.200),
				-sx * 0.120, 0.151, 0.040, MESSING)

	# Mittlerer Steg verbindet die beiden Wangen im Bogenzwischenraum.
	_b(k, Vector3(0, 0.103, 0),
		Vector3(0.18, 0.206, 0.168), BRONZE, 0.005)

	_fest("su_bogenfuss_" + _tag(s),
		k, Vector3(float(s) * 5.21, 0, 0),
		"#haut", Basis.IDENTITY, metall)


func _bogen() -> void:
	const N := 17
	const FUGE := 0.0028
	const BOGENTIEFE := 0.084

	var schritt := PI / float(N)
	var faktor := cos(schritt * 0.5 - FUGE)

	for j: int in N:
		var a := float(j) * schritt
		var b := float(j + 1) * schritt

		var anfang := a + FUGE if j > 0 else 0.0
		var ende := b - FUGE if j < N - 1 else PI

		_bogenteil("su_bogen_aussen_%02d" % j,
			anfang, ende, 5.37, 5.57, BOGENTIEFE, BRONZE)

		_bogenteil("su_bogen_innen_%02d" % j,
			anfang, ende, 4.94, 5.05, BOGENTIEFE, EMAILLE)

	for s: int in [-1, 1]:
		_bogenfuss(s)

	# Profilierte Brücken verbinden die getrennten Bogenfelder.
	for j: int in range(1, N):
		var a := float(j) * schritt
		var radial := Vector3(cos(a), sin(a), 0)
		var tangent := Vector3(-sin(a), cos(a), 0)
		var k := MeshKit.new()

		_sockel_bogen(k)

		_fest("su_bogen_steg_%02d" % j,
			k, radial * 5.244,
			"#haut", Basis(radial, tangent, Z), metall)

	var k := MeshKit.new()

	_b(k, Vector3.ZERO,
		Vector3(0.557, 0.118, 0.415), PFLAUME, 0.021)

	for s: float in SEITEN:
		_b(k, Vector3(s * 0.205, -0.1335, 0),
			Vector3(0.075, 0.149, 0.184), BRONZE)

		for sz: float in SEITEN:
			_r(k, Vector3(s * 0.205, -0.136, sz * 0.132),
				Z, 0.064, 0.080, MESSING, 16)

	_r(k, Vector3(0, -0.279, 0), Y,
		0.238, 0.142, ROSE, 24)

	_r(k, Vector3(0, -0.400, 0), Y,
		0.196, 0.100, EISEN, 24)

	_r(k, Vector3(0, -0.467, 0), Y,
		0.159, 0.034, OPAL, 24, 1.0)

	_bund(k, Vector3(0, -0.469, 0), Y,
		0.196, 0.163, 0.038, GOLD, 32)

	var y := 4.94 * faktor - 0.059
	var m := Look.variant(0.88).duplicate() as ShaderMaterial

	_fest("su_laufkatze", k,
		Vector3(0, y, 0), "#haut", Basis.IDENTITY, m)

	_messlicht("su_laufkatze",
		Vector3(0, y - 0.564, 0), m, OPAL, 0.39)

	_geraet("su_laufkatze", "Zenit-Laufkatze",
		{"strom": "zenit", "daten": "zenit"},
		{}, ["su_laufkatze"])


static func _sockel_bogen(k: MeshKit) -> void:
	# Vorderes Verbindungsblech am Meridianbogen.
	var poly := PackedVector2Array([
		Vector2(-0.283, -0.075),
		Vector2(-0.253, -0.105),
		Vector2(0.253, -0.105),
		Vector2(0.283, -0.075),
		Vector2(0.283, 0.075),
		Vector2(0.253, 0.105),
		Vector2(-0.253, 0.105),
		Vector2(-0.283, 0.075)
	])

	_mat(k, MESSING)
	k.push(Vector3(0, 0, -0.1065))
	k.extrude(poly, 0.045, 0.0)
	k.pop()

	_fassung(k, Vector3(0, 0, -0.139),
		Basis.IDENTITY, 0.258, 0.142,
		0.019, 0.020, BRONZE)

	_b(k, Vector3(0, 0, -0.133),
		Vector3(0.205, 0.089, 0.008), WEIN, 0.003)

	for sx: float in SEITEN:
		for sy: float in SEITEN:
			_bolzen(k, Vector3(sx * 0.212, sy * 0.052, -0.129),
				V, 0.018)


# ===========================================================================
# Optische Messköpfe mit gestuften Instrumentenfundamenten
# ===========================================================================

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


static func _instrumentenfuss(k: MeshKit, j: int) -> void:
	# Der breite Fuß läuft vom inneren Kranz in das Ringfeld.
	# Die Unterkante liegt an der Oberseite des begehbaren Paneels.
	_sockel(k, Vector3(-0.055, 0.022, 0),
		0.911, 0.672, 0.044, 0.076, BRONZE)

	_sockel(k, Vector3(-0.080, 0.061, 0),
		0.762, 0.569, 0.034, 0.061,
		PFLAUME if j % 2 == 0 else WEIN)

	# Seitlich angeformte Zuglaschen auf dem breiteren Grundflansch.
	for sx: float in SEITEN:
		for sz: float in SEITEN:
			_bolzen(k,
				Vector3(-0.055 + sx * 0.356, 0.044, sz * 0.302),
				Y, 0.019)

	# Große metallische Drehlagerfassung.
	_r(k, Vector3(-0.14, 0.099, 0),
		Y, 0.270, 0.042, MESSING, 32)

	_r(k, Vector3(-0.14, 0.173, 0),
		Y, 0.241, 0.106, SAMT, 32)

	_bund(k, Vector3(-0.14, 0.173, 0),
		Y, 0.260, 0.245, 0.106, BRONZE, 32)

	_r(k, Vector3(-0.14, 0.244, 0),
		Y, 0.277, 0.036, GOLD, 32)

	_r(k, Vector3(-0.14, 0.277, 0),
		Y, 0.206, 0.030, BRONZE, 24)

	for n: int in 8:
		var a := TAU * float(n) / 8.0

		_bolzen(k, Vector3(
			-0.14 + cos(a) * 0.239,
			0.262,
			sin(a) * 0.239
		), Y, 0.014, EISEN)


func _optiken() -> void:
	for j: int in MESSORTE.size():
		var i: int = MESSORTE[j]
		var id := "su_messkopf_%02d" % i
		var k := MeshKit.new()

		_instrumentenfuss(k, j)

		var h := 0.942 + float(j % 3) * 0.143
		var oben := h - 0.411

		_r(k, Vector3(-0.14, (0.292 + oben) * 0.5, 0),
			Y, 0.119, oben - 0.292, BRONZE, 20)

		_bund(k, Vector3(-0.14, 0.321, 0),
			Y, 0.154, 0.119, 0.058, MESSING, 20)

		# Querjoch und Wangen bilden eine geschlossene Lastkette.
		_b(k, Vector3(-0.14, h - 0.362, 0),
			Vector3(0.245, 0.098, 0.624), BRONZE, 0.008)

		for s: float in SEITEN:
			_b(k, Vector3(-0.14, h - 0.1065, s * 0.281),
				Vector3(0.141, 0.413, 0.057), MESSING, 0.009)

			_r(k, Vector3(-0.14, h, s * 0.330),
				Z, 0.084, 0.041, PFLAUME, 20)

			_r(k, Vector3(-0.14, h, s * 0.3625),
				Z, 0.055, 0.024, GOLD, 16)

			_r(k, Vector3(-0.14, h, s * 0.24375),
				Z, 0.046, 0.0175, EISEN, 16)

		var farbe := EMAILLE if j % 2 == 0 else SAMT

		# Optischer Tubus mit abgestufter Objektivfassung.
		_r(k, Vector3(-0.14, h, 0),
			-X, 0.235, 0.878, farbe, 32)

		_r(k, Vector3(-0.608, h, 0),
			X, 0.267, 0.058, BRONZE, 32)

		_r(k, Vector3(-0.654, h, 0),
			X, 0.222, 0.034, OPAL, 32, 1.0)

		_bund(k, Vector3(-0.661, h, 0),
			X, 0.263, 0.225, 0.048, GOLD, 32)

		_r(k, Vector3(0.327, h, 0),
			X, 0.181, 0.056, EISEN, 24)

		_r(k, Vector3(0.380, h, 0),
			X, 0.112, 0.050, MESSING, 24)

		_r(k, Vector3(0.4185, h, 0),
			X, 0.076, 0.027, GLAS, 20)

		# Unterschiedliche Fokussierringe der sechs Instrumente.
		for n: int in 1 + j % 3:
			_bund(k, Vector3(0.123 + n * 0.058, h, 0),
				X, 0.252, 0.235, 0.032, MESSING, 32)

		if j == 2 or j == 5:
			_b(k, Vector3(-0.273, h + 0.2645, 0),
				Vector3(0.287, 0.059, 0.228), ROSE, 0.008)

		var m := Look.variant(0.86).duplicate() as ShaderMaterial

		_fest(id, k, _ort(i, 4.97, 0.0),
			"#haut", _radial(i), m)

		_messlicht(id, _ort(i, 4.218, h), m, OPAL, 0.27)

		var anschluss := "optik_%02d" % i

		_geraet(id, String(MESSNAMEN[j]),
			{"strom": anschluss, "daten": anschluss},
			{}, [id])


# ===========================================================================
# Maschinenhäuser und Tragjoche
# ===========================================================================

func _maschinen() -> void:
	for s: int in [-1, 1]:
		var tag := _tag(s)
		var x := float(s) * 2.06

		var joch := MeshKit.new()

		# Obere und untere Auflage mit dazwischenliegendem Kasten.
		_sockel(joch, Y * 0.176,
			0.52, 0.47, 0.086, 0.055, BRONZE)

		_b(joch, Y * -0.006,
			Vector3(0.246, 0.278, 0.284), EISEN, 0.009)

		_sockel(joch, Y * -0.182,
			0.62, 0.514, 0.074, 0.060, MESSING)

		for sx: float in SEITEN:
			for sz: float in SEITEN:
				_rippe(joch,
					Vector3(sx * 0.123, -0.145, sz * 0.095),
					sx * 0.131, 0.239, 0.047, BRONZE)

				_bolzen(joch,
					Vector3(sx * 0.241, -0.145, sz * 0.176),
					Y, 0.022)

		_fest("su_maschinenjoch_" + tag,
			joch, Vector3(x, -0.419, 5.61),
			"#haut", Basis.IDENTITY, metall)

		var k := MeshKit.new()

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
		k.push_x(Transform3D(Basis(X, Z, -Y), Vector3.ZERO))
		k.extrude(kontur, 0.212, 0.032)
		k.pop()

		for t: float in SEITEN:
			# Außenliegende Längsgurte mit abgestuften Wartungsfeldern.
			_b(k, Vector3(t * 0.754, -0.142, -0.091),
				Vector3(0.104, 0.072, 2.16), SAMT, 0.008)

			for j: int in 4:
				var z := -0.90 + float(j) * 0.54

				_b(k, Vector3(t * 0.754, -0.194, z),
					Vector3(0.082, 0.032, 0.416),
					BRONZE, 0.005)

				_bolzen(k, Vector3(t * 0.754, -0.210, z),
					-Y, 0.019)

		# Zwei Lagersättel reichen bis zur Oberseite des Tanks.
		for z: float in [-1.284, -0.274]:
			_b(k, Vector3(0, -0.1145, z),
				Vector3(0.220, 0.017, 0.136),
				BRONZE, 0.002)

		_fest("su_maschinenhaus_" + tag,
			k, Vector3(x, -0.744, 5.555))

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

	# Der Behälter besitzt einen eigenen, geschlossenen Innenmantel.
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
		Vector2(0.118, 0.963),
		Vector2(0.090, 0.963),
		Vector2(0.090, 0.939),
		Vector2(0.214, 0.921),
		Vector2(0.364, 0.836),
		Vector2(0.443, 0.693),
		Vector2(0.460, 0.537),
		Vector2(0.460, -0.537),
		Vector2(0.443, -0.693),
		Vector2(0.364, -0.836),
		Vector2(0.214, -0.921),
		Vector2(0, -0.947)
	]), 32, 48.0)

	k.pop()

	for t: float in SEITEN:
		_bund(k, Z * t * 0.505,
			Z, 0.503, 0.486, 0.061, BRONZE, 32)

	_bund(k, Z * 0.99925, Z,
		0.118, 0.090, 0.0725, MESSING, 24)

	_fest(id, k, Vector3(x, -1.353, 4.776))

	_geraet(id, "Treibstoffbehälter " + tag.to_upper(),
		{}, {"sprit": "vorrat_" + tag})


func _pumpe(s: int) -> void:
	var tag := _tag(s)
	var id := "su_pumpe_" + tag
	var x := float(s) * 2.06
	var k := MeshKit.new()

	_r(k, Vector3.ZERO, Z, 0.191, 0.347, EMAILLE, 24)

	for t: float in SEITEN:
		_r(k, Z * t * 0.194,
			Z, 0.217, 0.041, BRONZE, 24)

		_bund(k, Z * t * 0.247,
			Z, 0.106, 0.071, 0.065, KUPFER, 20)

	_r(k, X * float(s) * 0.24675,
		X, 0.126, 0.1115, SAMT, 16)

	_r(k, X * float(s) * 0.3225,
		X, 0.091, 0.040, MESSING, 16)

	# Profilierter Pumpenhalter bis zur Unterkante des Maschinenhauses.
	_b(k, Vector3(0, 0.347, 0),
		Vector3(0.143, 0.312, 0.238), BRONZE, 0.008)

	_b(k, Vector3(0, 0.474, 0.145),
		Vector3(0.246, 0.058, 0.052), MESSING, 0.005)

	_fest(id, k, Vector3(x, -1.353, 6.365),
		"#haut", Basis.IDENTITY, metall)

	_geraet(id, "Treibstoffpumpe " + tag.to_upper(),
		{"strom": "pumpenstrom_" + tag, "sprit": "saug_" + tag},
		{"sprit": "druck_" + tag})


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
		Vector2(0.568, -0.808),
		Vector2(0.568, -0.714),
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
	]), 40, 36.0)

	k.pop()

	_bund(k, Z * -0.761, Z,
		0.584, 0.568, 0.094, PFLAUME, 40)

	_r(k, Z * 0.1245, Z,
		0.315, 0.053, HONIG, 32, 1.0)

	# Vorderer Aufhängeschuh auf dem abgeflachten Tragrücken.
	_b(k, Vector3(0, 0.683, -1.013),
		Vector3(0.376, 0.198, 0.364), WEIN, 0.014)

	_b(k, Vector3(0, 0.576, -0.842),
		Vector3(0.312, 0.016, 0.026), BRONZE, 0.002)

	for sx: float in SEITEN:
		_b(k, Vector3(sx * 0.214, 0.693, -1.062),
			Vector3(0.052, 0.178, 0.236), MESSING, 0.006)

		for z: float in [-1.125, -0.995]:
			_bolzen(k, Vector3(sx * 0.240, 0.693, z),
				X * sx, 0.020)

	_fest(id, k, Vector3(x, -1.632, 8.084))

	_geraet(id, "Manteltriebwerk " + tag.to_upper(),
		{"strom": "motorstrom_" + tag, "sprit": "duese_" + tag})


# ===========================================================================
# Physische Verteilerdosen und Spillwinden
# ===========================================================================

func _dosen() -> void:
	for i: int in ABGRIFFE:
		var id := "su_dose_%02d" % i
		var p := _ort(i, RK, -0.350)
		var k := MeshKit.new()

		# Die obere Fassung geht unmittelbar in das Ringfeld über.
		_sockel(k, Y * 0.132,
			0.370, 0.390, 0.036, 0.032, BRONZE)

		_b(k, Y * -0.0185,
			Vector3(0.282, 0.265, 0.321),
			WEIN, 0.018)

		_b(k, Y * -0.170,
			Vector3(0.244, 0.038, 0.282), BRONZE, 0.008)

		_fassung(k, Y * -0.197,
			Basis(X, Z, -Y),
			0.208, 0.242, 0.019, 0.016, MESSING)

		for t: float in SEITEN:
			_r(k, Vector3(0, -0.083, t * 0.17225),
				Z, 0.071, 0.0235, MESSING, 16)

			_bolzen(k, Vector3(t * 0.155, 0.114, 0),
				-Y, 0.012)

		_fest(id, k, p, "#haut", _radial(i), metall)

		dosen[i] = id
		w.dinge["technik|" + id] = w.bauteil(id)


func _winden() -> void:
	for s: int in [-1, 1]:
		var tag := _tag(s)
		var i := 8 if s > 0 else 28
		var id := "su_winde_" + tag

		var k := MeshKit.new()

		# Verschraubter Montageflansch unter dem Ringpaneel.
		_r(k, Y * 0.173, Y, 0.305, 0.042, BRONZE, 32)

		_r(k, Y * 0.025, Y, 0.251, 0.254, SAMT, 32)
		_r(k, Y * -0.1325, Y, 0.267, 0.061, BRONZE, 32)
		_r(k, Y * -0.214, Y, 0.187, 0.102, EISEN, 24)

		_bund(k, Y * -0.206, Y,
			0.206, 0.187, 0.035, MESSING, 24)

		for j: int in 8:
			var a := TAU * float(j) / 8.0

			_bolzen(k, Vector3(
				cos(a) * 0.226, -0.163, sin(a) * 0.226
			), -Y, 0.014)

		_fest(id, k, _ort(i, 6.290, -0.394),
			"#haut", _radial(i), metall)

		_geraet(
			id, "Korbwinde " + ("Backbord" if s < 0 else "Steuerbord"),
			{"strom": "winde_" + tag, "daten": "winde_" + tag}
		)


# ===========================================================================
# Stromversorgung der Kanzel
# ===========================================================================

func _bordnetz() -> void:
	_kabel(
		"su_hauptsicherung",
		"akku_plus", "verteiler_ein",
		"su_akku", "su_verteiler", [
			_kab(0.749, 0.596, -1.131),
			_kab(0.351, 0.596, -1.131)
		], "kanzel", false, 0.034
	)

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


# ===========================================================================
# Geschlossener elektrischer Ring
# ===========================================================================

func _ringnetz() -> void:
	for j: int in range(ABGRIFFE.size() - 1):
		var a: int = ABGRIFFE[j]
		var b: int = ABGRIFFE[j + 1]
		var id := "su_ringkabel_%02d_%02d" % [a, b]

		var weg: Array = []
		var anfang := _ort(a, RK, YK) + _t(_winkel(a)) * 0.184
		var ende := _ort(b, RK, YK) - _t(_winkel(b)) * 0.184

		weg.push_back(anfang)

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
				_ort(i, 4.532, 0.0)
			], "#haut", true, 0.024
		)

		_dose_in_strang(id, i, start)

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

	p.push_back(Vector3(0.491, 4.941, 0.185))
	p.push_back(Vector3(0.162, 4.858, 0.2075))

	_kabel(
		"su_zenitkabel", "ring_09", "zenit",
		String(dosen[9]), "su_laufkatze",
		p, "#haut", true, 0.024, Vector3.ZERO
	)

	_dose_in_strang("su_zenitkabel", 9, p[0])


# ===========================================================================
# Treibstoff- und Stromversorgung der Maschinenhäuser
# ===========================================================================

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


# ===========================================================================
# Arbeitskörbe
# ===========================================================================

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


# ===========================================================================
# Begehbarkeit und freizuhaltende Bereiche
# ===========================================================================

func _freiraum() -> void:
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

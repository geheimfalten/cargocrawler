extends RefCounted

## SENDA ORBITALTECHNIK
## NAHTFALTER 03
##
## Kompakter Reparaturfalter mit zwei beweglichen Werkzeugfluegeln.
## Der Ursprung liegt in der Maschinenebene.
## Y = 0 ist die fertige Oberflaeche des Arbeitsdecks.

const PORZELLAN := Color("e9eeeb")
const KREIDE := Color("d7dfdc")
const KARMIN := Color("c82c3d")
const DUNKELROT := Color("8c2636")
const NACHT := Color("26313e")
const GRAPHIT := Color("344350")
const ALU := Color("becbd0")
const STAHL := Color("81919c")
const EISEN := Color("46535b")
const KUPFER := Color("b97449")
const MESSING := Color("c6a05e")
const GUMMI := Color("1b252d")
const POLSTER := Color("833243")
const BILD := Color("102731")
const LASER := Color("67fff0")
const WARM := Color("ffe6bc")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const HALB := 1.90
const H := 2.62

const BUG := -5.10
const V_FORM := 1.14
const RAKE := 0.48
const STIRN := 0.18

const SOLL := -2.52
const HECK := 1.76
const ENDE := 1.92

const TUER_V := -1.00
const TUER_H := 0.54

const DREH_X := 3.04
const DREH_Y := 0.56
const DREH_Z := 1.45

var w: Neubau
var stil: Neubau.Baustil
var lack: Material
var innen: Material
var metall: Material


static func namen() -> Dictionary:
	return {
		"nf_boden": "Kabinenboden",
		"nf_bugboden": "Keilboden der Kanzel",
		"nf_dach": "Dachschale",
		"nf_bugdach": "Dach der Bugkanzel",
		"nf_first": "Karminroter Dachfirst",
		"nf_wand": "Kabinenwand",
		"nf_heck": "Rückwand der Werkstatt",
		"nf_scheibe": "Geneigte Panoramascheibe",
		"nf_pfosten": "Kanzelpfosten",
		"nf_fassung": "Scheibenfassung",
		"nf_bruestung": "Bugbrüstung",
		"nf_sturz": "Oberer Scheibenrahmen",
		"nf_einstieg": "Einstieg",
		"nf_griff": "Einstiegsbügel",
		"nf_tritt": "Trittblech",
		"nf_deck": "Gefaltetes Maschinendeck",
		"nf_kiel": "Kielträger",
		"nf_rand": "Seitliche Stoßkante",
		"nf_motorspant": "Triebwerksspant",
		"nf_motorbett": "Triebwerksbett",
		"nf_kanal": "Abnehmbare Leitungsverkleidung",
		"nf_durchlass": "Leitungsdurchführung",
		"nf_werkbank": "Schweißwerkbank",
		"nf_werkzeug": "Werkzeugwand",
		"nf_schublade": "Werkzeugschublade",
		"nf_schraubstock": "Schraubstock",
		"nf_loet": "Lötstation",
		"nf_regal": "Ersatzteilablage",
		"nf_kiste": "Kiste mit Brennerdüsen",
		"nf_sitz": "Schweißpilotensitz",
		"nf_monitor": "Werkstückmonitor",
		"nf_schild": "Senda-Fabrikschild",
		"nf_gaslager": "Gasflaschenlager",
		"nf_gasflasche": "Schutzgasflasche",
		"nf_flaschengurt": "Spannbügel",
		"nf_haspelbock": "Haspellager",
		"nf_haspel": "Schweißdrahthaspel",
		"nf_tanklager": "Tanksattel",
		"nf_pumpenhalter": "Pumpenhalter",
		"nf_pumpe": "Treibstoffpumpe",
		"nf_steuereinheit": "Flügelsteuerung",
		"nf_anschluss": "Anschlusskasten",
		"nf_kuehler": "Kühlkörper",
		"nf_lampe": "Arbeitslicht",
		"nf_sicherung": "Hauptsicherung",
		"nf_akku": "Bordspeicher",
		"nf_verteiler": "Bordverteiler",
		"nf_dose": "Verteilerdose",
		"nf_": "Senda-Bauteil",
		"tank_senda": "Treibstofftank",
		"triebwerk": "Senda-Schubtriebwerk",
		"p_zange": "Bedienpult der Werkzeugzange",
		"drehfuss": "Drehkranz des Werkzeugflügels",
		"zange_lagerbock": "Neigelager",
		"zange_glied_1": "Innerer Werkzeugflügel",
		"zange_glied_2": "Mittlerer Werkzeugflügel",
		"zange_glied_3": "Roter Gelenkarm",
		"zange_glied_4": "Äußerer Werkzeugflügel",
		"zange_brenner": "Greifbacken mit Schweißbrenner",
		"zangenkabel": "Beweglicher Kabelbaum",
		"leitung_strom": "Stromleitung",
		"leitung_daten": "Datenleitung",
		"leitung_sprit": "Treibstoffrohr",
		"leitung_wasser": "Wasserrohr",
		"rohrmuffe": "Rohrmuffe",
		"stecker": "Kabelstecker",
		"schelle": "Kabelschelle",
		"scheibe": "Panoramascheibe"
	}


func bauen(werft: Neubau) -> void:
	w = werft
	w.echte_leitungen()

	w.plan.d.titel = "NAHTFALTER · Senda Orbitaltechnik"
	w.start = Vector3(-1.08, 1.22, -0.26)

	stil = Neubau.Baustil.new()
	stil.bleche = [PORZELLAN, KREIDE, PORZELLAN, KARMIN]
	stil.innen = [PORZELLAN, KREIDE]
	stil.glatt = true
	stil.lack = false
	stil.grime = 0.017
	stil.wear = 0.026
	stil.boden = GRAPHIT
	stil.decke = PORZELLAN
	stil.licht = Color("fff1d9")
	stil.lichtenergie = 1.73
	stil.lichtweite = 5.75
	stil.rost_jedes = 0
	w.stil = stil

	lack = w.glattmaterial(0.94, 0.021, 0.024)
	innen = w.glattmaterial(0.89, 0.008, 0.0)
	metall = Look.variant(0.83, 0.09, 0.12)

	_raum()
	_kanzel()
	_kabine()
	_deck()
	_drehfuesse()
	_neigelager()
	_einrichtung()
	_technik()
	_heckausstattung()
	_beleuchtung()
	_leitungen()

	w.zange(
		"zange", "p_zange", "nf_steuereinheit",
		DREH_X, DREH_Y, DREH_Z
	)

	_freiraum()


# ---------------------------------------------------------------------------
# Konstruktionswerkzeuge
# ---------------------------------------------------------------------------

func _kasten(
	id: String,
	p: Vector3,
	m: Vector3,
	c: Color,
	raum: String = "#haut",
	fase: float = 0.017
) -> AABB:
	return w.block(
		id, Neubau.kasten(p, m), c, raum, fase, true, "",
		innen if raum == "kabine" else lack
	)


func _grenzen(
	id: String,
	a: Vector3,
	b: Vector3,
	c: Color,
	raum: String = "#haut",
	fase: float = 0.017
) -> AABB:
	return w.block(
		id, Neubau.grenzen(a, b), c, raum,
		fase, true, "", innen if raum == "kabine" else lack
	)


func _fest(
	id: String,
	k: MeshKit,
	p: Vector3,
	raum: String = "#haut",
	mat: Material = null,
	rot: Basis = Basis.IDENTITY
) -> AABB:
	var b := w.netzteil(
		id, k, p, rot, raum, mat if mat != null else lack
	)
	return b


func _geraet(
	id: String,
	titel: String,
	braucht: Dictionary,
	gibt: Dictionary = {}
) -> void:
	w.dinge["technik|" + id] = w.bauteil(id)

	var q := {
		"n": id,
		"t": titel,
		"steht": id,
		"braucht": braucht,
		"gibt": gibt
	}
	w.geraet(q)


func _anschluss(name_: String, id: String, p: Vector3) -> void:
	w.netzanschluss(name_, id, p)


static func _bug(x: float, y: float) -> float:
	return BUG + absf(x) * V_FORM + y * RAKE


static func _profil(
	x: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float
) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(x, y0, z0),
		Vector3(x, y0, z1),
		Vector3(x, y1, z1),
		Vector3(x, y1, z0)
	])


func _wurzel(
	id: String,
	a: Vector3,
	b: Vector3,
	farbe: Color,
	raum: String
) -> void:
	var p := Neubau.grenzen(a, b)

	w.ringplatte(
		id,
		_profil(p.position.x, p.position.y, p.end.y,
			p.position.z, p.end.z),
		_profil(p.end.x, p.position.y, p.end.y,
			p.position.z, p.end.z),
		farbe, raum, innen, true
	)


func _deckfeld(
	id: String,
	z0: float,
	z1: float,
	x0: float,
	x1: float,
	unten: float,
	oben: float,
	c: Color
) -> void:
	# Der Sporn liegt über den beiden Düsenmänteln.
	# Seine Oberseite und die Anschlüsse am Heck bleiben erhalten.
	if id == "nf_deck_sporn":
		unten += 0.055

	var a := PackedVector3Array([
		Vector3(-x0, unten, z0),
		Vector3(x0, unten, z0),
		Vector3(x0, oben, z0),
		Vector3(-x0, oben, z0)
	])

	var b := PackedVector3Array([
		Vector3(-x1, unten, z1),
		Vector3(x1, unten, z1),
		Vector3(x1, oben, z1),
		Vector3(-x1, oben, z1)
	])

	w.ringplatte(id, a, b, c, "#haut", lack)


func _scheibenfeld(
	id: String,
	s: float,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	t0: float,
	t1: float,
	c: Color,
	mat: Material
) -> void:
	var pa := PackedVector3Array()
	var pb := PackedVector3Array()

	for x: float in [x0, x1]:
		var p := PackedVector3Array([
			Vector3(s * x, y0, _bug(x, y0) + t0),
			Vector3(s * x, y0, _bug(x, y0) + t1),
			Vector3(s * x, y1, _bug(x, y1) + t1),
			Vector3(s * x, y1, _bug(x, y1) + t0)
		])

		if is_equal_approx(x, x0):
			pa = p
		else:
			pb = p

	w.ringplatte(id, pa, pb, c, "kabine", mat)


# ---------------------------------------------------------------------------
# Lichter Raum aus dem tatsaechlichen V-Querschnitt
# ---------------------------------------------------------------------------

func _raum() -> void:
	var vorn := _bug(HALB, H) + STIRN
	var innenbox := Neubau.grenzen(
		Vector3(-HALB, 0, vorn),
		Vector3(HALB, H, HECK)
	)

	w._cell("kabine", innenbox.position, innenbox.end, "kabine")

	w.plan.d.raeume.push_back([
		"kabine", "Schweißkanzel",
		innenbox.position.x, innenbox.position.y, -innenbox.end.z,
		innenbox.end.x, innenbox.end.y, -innenbox.position.z,
		"kabine"
	])

	# Weitere, ineinander uebergehende Sichtzellen folgen dem Keil.
	# Die schmale Spitze ist kein eigener begehbarer Raum.
	for i: int in 3:
		var y := 2.55 - float(i) * 0.57
		var x := 1.47 - float(i) * 0.37
		var z := _bug(x, y) + STIRN

		w._cell(
			"kanzel_vorn_%d" % i,
			Vector3(-x, 0, z),
			Vector3(x, y, vorn + 0.08),
			"tuer", Vector3.FORWARD
		)

	var einstieg := Neubau.grenzen(
		Vector3(-2.10, 0, TUER_V),
		Vector3(-HALB, 2.25, TUER_H)
	)

	w._cell("einstieg", einstieg.position, einstieg.end,
		"tuer", Vector3.LEFT)

	w.plan.d.oeffnungen.push_back([
		"einstieg",
		einstieg.position.x, 0.0, -einstieg.end.z,
		einstieg.end.x, 2.25, -einstieg.position.z,
		"backbord"
	])


# ---------------------------------------------------------------------------
# Doppelkeil aus zwei schraegen Frontscheiben
# ---------------------------------------------------------------------------

func _kanzel() -> void:
	var glas := w.glasmaterial()
	glas.albedo_color = Color(0.15, 0.42, 0.53, 0.31)
	glas.roughness = 0.11

	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"

		# Der Bugboden laeuft von der Mittelnaht zu beiden Seiten.
		var a := _profil(0.0, -0.20, 0.0, _bug(0.0, 0.0), SOLL)
		var b := _profil(
			s * HALB, -0.20, 0.0,
			_bug(HALB, 0.0), SOLL
		)

		w.ringplatte(
			"nf_bugboden_" + tag, a, b,
			GRAPHIT, "kabine", innen, true
		)

		var dach_a := _profil(
			0.0, H, H + 0.16,
			_bug(0.0, H), -1.32
		)
		var dach_b := _profil(
			s * HALB, H, H + 0.16,
			_bug(HALB, H), -1.32
		)

		w.ringplatte(
			"nf_bugdach_" + tag,
			dach_a, dach_b, PORZELLAN, "kabine", innen, true
		)

		_scheibenfeld(
			"nf_bruestung_" + tag,
			s, 0.0, HALB, 0.0, 0.43,
			0.0, STIRN, PORZELLAN, innen
		)

		_scheibenfeld(
			"nf_sturz_" + tag,
			s, 0.0, HALB, 2.43, H,
			0.0, STIRN, PORZELLAN, innen
		)

		_scheibenfeld(
			"nf_pfosten_mitte_" + tag,
			s, 0.0, 0.053, 0.43, 2.43,
			0.0, STIRN, NACHT, metall
		)

		_scheibenfeld(
			"nf_pfosten_aussen_" + tag,
			s, 1.778, HALB, 0.43, 2.43,
			0.0, STIRN, KARMIN, lack
		)

		_scheibenfeld(
			"nf_fassung_unten_" + tag,
			s, 0.053, 1.778, 0.43, 0.495,
			0.026, 0.147, NACHT, metall
		)

		_scheibenfeld(
			"nf_fassung_oben_" + tag,
			s, 0.053, 1.778, 2.365, 2.43,
			0.026, 0.147, NACHT, metall
		)

		_scheibenfeld(
			"nf_scheibe_" + tag,
			s, 0.053, 1.778, 0.495, 2.365,
			0.057, 0.119, Color.WHITE, glas
		)

		var x0 := HALB if s > 0.0 else -HALB - 0.14
		var x1 := HALB + 0.14 if s > 0.0 else -HALB

		w.prisma_x(
			"nf_wand_keil_" + tag,
			x0, x1,
			PackedVector2Array([
				Vector2(_bug(HALB, 0.0), 0.0),
				Vector2(-1.20, 0.0),
				Vector2(-1.20, H),
				Vector2(_bug(HALB, H), H)
			]),
			PORZELLAN, innen, 0.012
		)

	# Der rote, gefaltete First sitzt auf beiden Dachhaelften.
	_kasten("nf_first_vorn",
		Vector3(0, H + 0.194, -2.493),
		Vector3(0.101, 0.068, 2.30), KARMIN, "#haut", 0.013)


# ---------------------------------------------------------------------------
# Kabine und Einstieg
# ---------------------------------------------------------------------------

func _kabine() -> void:
	_wurzel(
		"nf_boden_mitte",
		Vector3(-HALB, -0.20, SOLL),
		Vector3(HALB, 0.0, ENDE), GRAPHIT, "kabine"
	)

	_wurzel(
		"nf_dach_mitte",
		Vector3(-HALB, H, -1.32),
		Vector3(HALB, H + 0.16, ENDE), PORZELLAN, "kabine"
	)

	_grenzen("nf_wand_sb",
		Vector3(HALB, 0, -1.20),
		Vector3(HALB + 0.14, H, ENDE),
		PORZELLAN, "kabine")

	_grenzen("nf_wand_bb_v",
		Vector3(-2.04, 0, -1.20),
		Vector3(-HALB, H, TUER_V),
		KARMIN, "kabine", 0.012)

	_grenzen("nf_wand_bb_h",
		Vector3(-2.04, 0, TUER_H),
		Vector3(-HALB, H, ENDE),
		PORZELLAN, "kabine")

	_grenzen("nf_einstieg_sturz",
		Vector3(-2.04, 2.25, TUER_V),
		Vector3(-HALB, H, TUER_H),
		KARMIN, "kabine")

	# Die Rueckwand besitzt eine echte Aussparung fuer den Kabelbaum.
	_grenzen("nf_heck_unten",
		Vector3(-HALB, 0, HECK),
		Vector3(HALB, 1.86, ENDE),
		PORZELLAN, "kabine")

	_grenzen("nf_heck_oben",
		Vector3(-HALB, 2.22, HECK),
		Vector3(HALB, H, ENDE),
		PORZELLAN, "kabine")

	_grenzen("nf_heck_bb",
		Vector3(-HALB, 1.86, HECK),
		Vector3(-0.74, 2.22, ENDE),
		PORZELLAN, "kabine")

	_grenzen("nf_heck_sb",
		Vector3(0.48, 1.86, HECK),
		Vector3(HALB, 2.22, ENDE),
		PORZELLAN, "kabine")

	_kasten("nf_first_hinten",
		Vector3(0, H + 0.194, 0.289),
		Vector3(0.101, 0.068, 3.23),
		KARMIN, "#haut", 0.013)

	# Tritt und Griff sitzen an unterschiedlichen Teilen.
	_grenzen("nf_tritt",
		Vector3(-2.785, -0.151, TUER_V - 0.055),
		Vector3(-HALB, 0.0, TUER_H + 0.055),
		KARMIN, "#haut", 0.027)

	for i: int in 7:
		var z := -0.919 + i * 0.226
		_kasten("nf_einstieg_rost_%d" % i,
			Vector3(-2.365, 0.015, z),
			Vector3(0.641, 0.030, 0.049),
			EISEN, "#haut", 0.007)

	var griff := MeshKit.new()
	griff.mat(ALU, 0.79, 0.32)

	griff.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0, 0, 0),
		Vector3(-0.112, 0.031, 0),
		Vector3(-0.132, 0.142, 0),
		Vector3(-0.132, 0.788, 0),
		Vector3(-0.109, 0.899, 0),
		Vector3(0, 0.931, 0)
	]), 4), 0.026, 10, true)

	_fest("nf_griff",
		griff, Vector3(-2.04, 0.748, TUER_H + 0.102),
		"#haut", metall)

	# Die Herstellerkennung ist in das Heckblech eingelassen.
	var schild := MeshKit.new()
	schild.mat(NACHT, 0.31, 0.38)
	schild.box(Vector3(1.695, 0.398, 0.041), 0.016)
	schild.mat(PORZELLAN, 0.13, 0.37)
	schild.push(Vector3(0, 0.036, 0.026))
	schild.label("SENDA  03", 0.185)
	schild.pop()

	schild.mat(KARMIN, 0.24, 0.33)
	schild.box(Vector3(1.378, 0.031, 0.025),
		0.006, Vector3(0, -0.129, 0.027))

	_fest("nf_schild", schild,
		Vector3(0, 1.485, ENDE + 0.0205), "#haut", lack)


# ---------------------------------------------------------------------------
# Maschinenfloss und Lager der Werkzeugfluegel
# ---------------------------------------------------------------------------

func _deck() -> void:
	# Die Deckfelder tragen den Kabinenboden von unten.
	_deckfeld("nf_deck_vorn",
		-2.52, 0.15, 1.89, 2.36,
		-0.39, -0.20, NACHT)

	_deckfeld("nf_deck_schulter",
		0.15, 1.92, 2.36, 3.88,
		-0.39, -0.20, GRAPHIT)

	_deckfeld("nf_deck_heck_v",
		1.92, 3.51, 3.88, 4.02,
		-0.39, -0.20, NACHT)

	_deckfeld("nf_deck_heck_h",
		3.51, 5.43, 4.02, 2.73,
		-0.39, -0.20, NACHT)

	_deckfeld("nf_deck_sporn",
		5.43, 6.14, 2.73, 0.81,
		-0.39, -0.20, GRAPHIT)

	# Abgesetzte weisse Wartungsplatten auf dem Heck.
	_grenzen("nf_deck_wartung_mitte",
		Vector3(-1.245, -0.20, 1.94),
		Vector3(1.245, 0, 5.401), KREIDE)

	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"

		_grenzen("nf_deck_wartung_" + tag,
			Vector3(s * 1.263, -0.20, 2.233),
			Vector3(s * 3.194, 0, 4.581), GRAPHIT)

		_grenzen("nf_rand_" + tag,
			Vector3(s * 3.217, -0.20, 2.258),
			Vector3(s * 3.39, -0.046, 4.345), KARMIN)

		_grenzen("nf_kiel_" + tag,
			Vector3(s * 0.77, -0.592, -1.913),
			Vector3(s * 0.967, -0.39, 1.947), EISEN)

	# Der zentrale Heckspant endet vor der Tankaufnahme.
	_grenzen("nf_motorspant",
		Vector3(-2.332, -0.587, 4.751),
		Vector3(2.332, -0.39, 5.233), EISEN)


func _drehfuesse() -> void:
	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"
		var x := s * DREH_X

		# Konsolen schliessen seitlich an den schmalen Deckabschnitt an.
		_grenzen("nf_anschluss_fluegel_" + tag,
			Vector3(s * 2.091, -0.20, 0.704),
			Vector3(s * 3.806, 0, 2.196), KARMIN)

		var k := MeshKit.new()

		k.mat(KARMIN, 0.33, 0.35)
		k.lathe(PackedVector2Array([
			Vector2(0, 0),
			Vector2(0.677, 0),
			Vector2(0.716, 0.049),
			Vector2(0.716, 0.218),
			Vector2(0.652, 0.306),
			Vector2(0.581, 0.358),
			Vector2(0, 0.358)
		]), 24)

		k.mat(NACHT, 0.48, 0.29)
		k.push(Vector3(0, 0.369, 0))
		k.cyl(0.532, 0.045, 24, 0.008)
		k.pop()

		k.mat(LASER, 0.08, 0.19, 1.42)
		k.push(Vector3(0, 0.399, 0))
		k.torus(0.469, 0.028, 32, 8)
		k.pop()

		for a: float in [-1.0, 1.0]:
			k.mat(KARMIN, 0.31, 0.37)
			k.box(Vector3(0.132, 0.25, 0.29),
				0.024, Vector3(a * 0.391, 0.463, 0))

			k.mat(STAHL, 0.76, 0.34)
			k.push_dir(Vector3(a * 0.392, 0.56, 0), X)
			k.lathe(PackedVector2Array([
				Vector2(0.121, -0.066),
				Vector2(0.178, -0.066),
				Vector2(0.178, 0.066),
				Vector2(0.121, 0.066),
				Vector2(0.121, -0.066)
			]), 16)
			k.pop()

		_fest("drehfuss_" + tag, k,
			Vector3(x, 0, DREH_Z), "#haut", lack)


# ---------------------------------------------------------------------------
# Pilot, Werkstatt und Stauraum
# ---------------------------------------------------------------------------

func _einrichtung() -> void:
	_pilot()
	_werkbank()
	_speicher()


func _pilot() -> void:
	var k := MeshKit.new()

	# Die beiden Beine lassen den mittleren Versorgungskanal frei.
	for s: float in [-1.0, 1.0]:
		k.mat(EISEN, 0.68, 0.44)
		k.box(Vector3(0.176, 0.768, 0.364), 0.026,
			Vector3(s * 0.527, 0.384, 0))

	k.mat(PORZELLAN, 0.15, 0.29)
	k.box(Vector3(1.552, 0.189, 0.565), 0.041,
		Vector3(0, 0.849, 0))

	k.mat(NACHT, 0.36, 0.33)
	k.push(Vector3(0, 1.054, -0.154), Vector3(-16, 0, 0))
	k.box(Vector3(1.444, 0.394, 0.132), 0.031)

	for i: int in 3:
		var x := (i - 1) * 0.463

		k.mat(BILD, 0.12, 0.19)
		k.box(Vector3(0.428, 0.303, 0.024), 0.009,
			Vector3(x, 0.011, 0.073))

		k.mat(LASER, 0.04, 0.24, 0.98)

		for j: int in 4:
			var laenge := 0.172 + ((j + i) % 4) * 0.044
			k.box(Vector3(laenge, 0.016, 0.016),
				0.003, Vector3(x - 0.161 + laenge * 0.5,
				0.093 - j * 0.052, 0.093))

	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.76, 0.35)
		k.push(Vector3(s * 0.62, 0.972, 0.155))
		k.cyl(0.068, 0.068, 12, 0.009)
		k.pop()

		k.mat(GUMMI, 0.04, 0.75)
		k.push(Vector3(s * 0.62, 1.079, 0.182), Vector3(16, 0, 0))
		k.cyl(0.039, 0.184, 12, 0.011)
		k.pop()

		k.mat(KARMIN, 0.18, 0.41)
		k.push(Vector3(s * 0.62, 1.177, 0.208))
		k.ellipsoid(Vector3(0.055, 0.044, 0.057))
		k.pop()

	for i: int in 7:
		k.mat(KARMIN if i == 0 else ALU, 0.41, 0.37)
		k.push(Vector3((i - 3) * 0.112, 0.958, 0.155))
		k.cyl(0.034, 0.039, 8, 0.004)
		k.pop()

	_fest("p_zange", k, Vector3(0, 0, -2.65), "kabine", innen)

	w.dinge["technik|p_zange"] = w.bauteil("p_zange")
	w.geraet({
		"n": "p_zange",
		"t": "Schweiß- und Greifpult",
		"steht": "p_zange",
		"pult": "arm",
		"steuert": ["zange"],
		"braucht": {"strom": "pult_ein"},
		"gibt": {"daten": "pult_ein"}
	})

	# Hochgezogener Sitz mit roter Schale und seitlichen Armlehnen.
	var sitz := MeshKit.new()

	sitz.mat(STAHL, 0.77, 0.32)
	sitz.push(Y * 0.056).cyl(0.345, 0.112, 20, 0.014).pop()
	sitz.push(Y * 0.282).cyl(0.139, 0.365, 16, 0.012).pop()

	sitz.mat(PORZELLAN, 0.12, 0.32)
	sitz.box(Vector3(0.683, 0.145, 0.635), 0.047,
		Vector3(0, 0.503, 0))

	sitz.mat(POLSTER, 0.02, 0.76)
	sitz.box(Vector3(0.586, 0.131, 0.542), 0.049,
		Vector3(0, 0.636, -0.027))

	sitz.mat(KARMIN, 0.18, 0.39)
	sitz.push(Vector3(0, 0.958, 0.287), Vector3(8, 0, 0))
	sitz.box(Vector3(0.674, 0.872, 0.148), 0.063)
	sitz.mat(POLSTER, 0.025, 0.72)
	sitz.box(Vector3(0.565, 0.684, 0.09), 0.036,
		Vector3(0, 0.047, -0.105))
	sitz.pop()

	sitz.mat(PORZELLAN, 0.12, 0.32)
	sitz.box(Vector3(0.431, 0.215, 0.173), 0.061,
		Vector3(0, 1.446, 0.374))

	for s: float in [-1.0, 1.0]:
		sitz.mat(EISEN, 0.73, 0.37)
		sitz.box(Vector3(0.069, 0.261, 0.092), 0.013,
			Vector3(s * 0.333, 0.646, 0.151))
		sitz.mat(KARMIN, 0.22, 0.41)
		sitz.box(Vector3(0.097, 0.085, 0.424), 0.023,
			Vector3(s * 0.333, 0.798, 0))

	_fest("nf_sitz", sitz, Vector3(0, 0, -1.565), "kabine", innen)


func _werkbank() -> void:
	_grenzen("nf_werkbank_unterbau",
		Vector3(0.523, 0, 0.997),
		Vector3(1.787, 0.816, 1.691), NACHT, "kabine")

	_grenzen("nf_werkbank_platte",
		Vector3(0.477, 0.816, 0.934),
		Vector3(1.849, 0.901, 1.728), ALU, "kabine", 0.022)

	for i: int in 3:
		var y := 0.16 + i * 0.231

		_kasten("nf_schublade_%d" % i,
			Vector3(1.153, y, 0.974),
			Vector3(1.126, 0.199, 0.046),
			KARMIN if i == 2 else GRAPHIT, "kabine", 0.012)

		_kasten("nf_schublade_griff_%d" % i,
			Vector3(1.153, y + 0.033, 0.928),
			Vector3(0.331, 0.041, 0.046), STAHL, "kabine", 0.008)

	var werkzeug := MeshKit.new()
	werkzeug.mat(GRAPHIT, 0.39, 0.45)
	werkzeug.box(Vector3(1.24, 0.793, 0.064), 0.018)

	for i: int in 7:
		var x := -0.498 + i * 0.166
		var l := 0.236 + float(i % 3) * 0.067

		werkzeug.mat(ALU, 0.77, 0.29)
		werkzeug.push_dir(Vector3(x, 0.182, -0.058), Z)
		werkzeug.torus(0.051, 0.015, 12, 6)
		werkzeug.pop()

		werkzeug.push(Vector3(x, 0.147 - l * 0.5, -0.061))
		werkzeug.cyl(0.018, l, 8, 0.003)
		werkzeug.pop()

		werkzeug.mat(KARMIN if i % 2 else KREIDE, 0.14, 0.5)
		werkzeug.push(Vector3(x, 0.132 - l, -0.061))
		werkzeug.cyl(0.031, 0.137, 10, 0.007)
		werkzeug.pop()

	_fest("nf_werkzeug", werkzeug,
		Vector3(1.173, 1.423, HECK - 0.032), "kabine", innen)

	var stock := MeshKit.new()
	stock.mat(STAHL, 0.77, 0.42)
	stock.push(Vector3(0, 0.038, 0)).cyl(0.153, 0.076, 12, 0.009).pop()
	stock.mat(KARMIN, 0.43, 0.44)
	stock.box(Vector3(0.303, 0.127, 0.212), 0.017,
		Vector3(0, 0.128, 0))

	for s: float in [-1.0, 1.0]:
		stock.mat(EISEN, 0.82, 0.35)
		stock.box(Vector3(0.069, 0.105, 0.237), 0.012,
			Vector3(s * 0.111, 0.223, 0))

	stock.mat(ALU, 0.84, 0.28)
	stock.push_dir(Vector3(0.193, 0.135, 0), X)
	stock.cyl(0.019, 0.119, 8, 0.003)
	stock.pop()
	stock.push(Vector3(0.25, 0.135, 0))
	stock.cyl(0.016, 0.201, 8, 0.002)
	stock.pop()

	_fest("nf_schraubstock", stock,
		Vector3(0.782, 0.901, 1.213), "kabine", metall)

	var loet := MeshKit.new()
	loet.mat(GRAPHIT, 0.32, 0.43)
	loet.box(Vector3(0.434, 0.267, 0.347), 0.033,
		Vector3(0, 0.1335, 0))
	loet.mat(BILD, 0.15, 0.23)
	loet.box(Vector3(0.239, 0.126, 0.025), 0.008,
		Vector3(-0.054, 0.152, -0.184))

	loet.mat(LASER, 0.07, 0.25, 0.92)
	loet.push(Vector3(-0.054, 0.156, -0.203), Vector3(0, 180, 0))
	loet.label("420", 0.077)
	loet.pop()

	loet.mat(KARMIN, 0.22, 0.4)
	loet.push_dir(Vector3(0.139, 0.142, -0.197), V)
	loet.cyl(0.049, 0.057, 12, 0.006)
	loet.pop()

	_fest("nf_loet", loet,
		Vector3(1.504, 0.901, 1.368), "kabine", innen)

	_geraet("nf_loet", "Lötstation", {"strom": "loeten"})

	# Sichtbare Ersatzduesen ueber dem Arbeitsplatz.
	_kasten("nf_regal",
		Vector3(1.168, 2.057, 1.564),
		Vector3(1.279, 0.057, 0.392), ALU, "kabine", 0.011)

	for i: int in 4:
		_kasten("nf_kiste_%d" % i,
			Vector3(0.74 + i * 0.284, 2.178, 1.551),
			Vector3(0.245, 0.185, 0.266),
			KARMIN if i == 1 else KREIDE, "kabine", 0.022)


func _speicher() -> void:
	var akku := MeshKit.new()

	akku.mat(GRAPHIT, 0.36, 0.49)
	akku.box(Vector3(0.608, 1.692, 0.559), 0.042,
		Vector3(0, 0.846, 0))

	for i: int in 4:
		var y := 0.239 + i * 0.369

		akku.mat(KREIDE, 0.16, 0.39)
		akku.box(Vector3(0.518, 0.333, 0.066),
			0.016, Vector3(0, y, -0.304))

		akku.mat(NACHT, 0.41, 0.38)
		akku.box(Vector3(0.396, 0.105, 0.036),
			0.011, Vector3(0, y + 0.045, -0.35))

		for j: int in 4:
			akku.mat(LASER, 0.06, 0.22, 0.73)
			akku.box(Vector3(0.049, 0.032, 0.016),
				0.004, Vector3(-0.117 + j * 0.078, y + 0.049, -0.374))

		akku.mat(STAHL, 0.73, 0.34)
		akku.box(Vector3(0.205, 0.039, 0.04),
			0.009, Vector3(0, y - 0.073, -0.35))

	_fest("nf_akku", akku,
		Vector3(-1.489, 0, 1.393), "kabine", innen)

	_geraet("nf_akku", "Bordspeicher", {}, {"strom": "akku_plus"})

	# Sicherungsautomat unmittelbar neben dem Speicher.
	_kasten("nf_sicherung", Vector3(-0.995, 1.203, 1.622),
		Vector3(0.211, 0.387, 0.276), KARMIN, "kabine", 0.022)

	_geraet("nf_sicherung", "Hauptsicherung",
		{"strom": "sicherung_ein"}, {"strom": "sicherung_aus"})

	var verteiler := MeshKit.new()
	verteiler.mat(KARMIN, 0.24, 0.39)
	verteiler.box(Vector3(0.572, 1.242, 0.336), 0.037)

	for i: int in 5:
		var y := 0.437 - i * 0.214

		verteiler.mat(NACHT, 0.42, 0.43)
		verteiler.box(Vector3(0.459, 0.171, 0.038),
			0.012, Vector3(0, y, -0.181))

		verteiler.mat(ALU, 0.71, 0.32)
		verteiler.box(Vector3(0.176, 0.061, 0.048),
			0.009, Vector3(-0.069, y, -0.217))

		verteiler.mat(LASER, 0.08, 0.28, 0.91)
		verteiler.push_dir(Vector3(0.147, y, -0.219), V)
		verteiler.cyl(0.034, 0.044, 10, 0.005)
		verteiler.pop()

	_fest("nf_verteiler", verteiler,
		Vector3(-0.456, 1.112, 1.592), "kabine", innen)

	_geraet("nf_verteiler", "Bordverteiler",
		{"strom": "verteiler_ein"}, {"strom": "bord"})


# ---------------------------------------------------------------------------
# Getrennte Maschinenkreise
# ---------------------------------------------------------------------------

func _technik() -> void:
	# Unter dem Heck haengt ein gemeinsamer Quertank.
	# Zwei getrennte Pumpen und zwei getrennte Motorleitungen.
	var tank := MeshKit.new()

	tank.mat(STAHL, 0.74, 0.38)
	tank.lathe(PackedVector2Array([
		Vector2(0, -1.956),
		Vector2(0.229, -1.926),
		Vector2(0.421, -1.803),
		Vector2(0.498, -1.623),
		Vector2(0.512, -1.472),
		Vector2(0.512, 1.472),
		Vector2(0.498, 1.623),
		Vector2(0.421, 1.803),
		Vector2(0.229, 1.926),
		Vector2(0, 1.956)
	]), 24, 48.0)

	for s: float in [-1.0, 1.0]:
		tank.mat(NACHT, 0.47, 0.39)
		tank.push(Vector3(0, s * 0.803, 0))
		tank.lathe(PackedVector2Array([
			Vector2(0.506, -0.064),
			Vector2(0.543, -0.064),
			Vector2(0.543, 0.064),
			Vector2(0.506, 0.064),
			Vector2(0.506, -0.064)
		]), 24)
		tank.pop()

	_fest("tank_senda", tank,
		Vector3(0, -1.207, 2.994),
		"#haut", metall, MeshKit.basis_y(X))

	_geraet("tank_senda", "Treibstofftank", {}, {"sprit": "tank_aus"})

	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"

		_grenzen("nf_tanklager_" + tag,
			Vector3(s * 0.716, -0.674, 2.864),
			Vector3(s * 0.89, -0.39, 3.124), GRAPHIT)

		var x := s * 1.43

		# Ein kurzer, senkrechter Hangbeschlag ueber der Pumpe.
		_grenzen("nf_pumpenhalter_" + tag,
			Vector3(x - 0.12, -1.01, 4.09),
			Vector3(x + 0.12, -0.39, 4.31), EISEN)

		var pumpe := MeshKit.new()
		pumpe.mat(KARMIN, 0.42, 0.41)
		pumpe.push_dir(Vector3.ZERO, Z)
		pumpe.cyl(0.197, 0.414, 16, 0.018)
		pumpe.pop()

		for t: float in [-1.0, 1.0]:
			pumpe.mat(ALU, 0.74, 0.33)
			pumpe.push_dir(Vector3(0, 0, t * 0.216), Z)
			pumpe.cyl(0.178, 0.053, 16, 0.008)
			pumpe.pop()

		pumpe.mat(NACHT, 0.48, 0.41)
		pumpe.push_dir(Vector3(s * 0.216, 0, 0), X)
		pumpe.cyl(0.124, 0.259, 12, 0.012)
		pumpe.pop()

		pumpe.mat(KUPFER, 0.73, 0.34)
		pumpe.push_dir(Vector3(s * 0.361, 0, 0), X)
		pumpe.cyl(0.082, 0.052, 12, 0.007)
		pumpe.pop()

		_fest("nf_pumpe_" + tag, pumpe,
			Vector3(x, -1.207, 4.20), "#haut", metall)

		_geraet("nf_pumpe_" + tag, "Treibstoffpumpe " + tag.to_upper(),
			{"strom": "pumpe_" + tag, "sprit": "ansaugung_" + tag},
			{"sprit": "druck_" + tag})

		# Der Motor wird ueber seine breite vordere Schulter gehalten.
		_grenzen("nf_motorbett_" + tag,
			Vector3(x - 0.331, -0.808, 5.247),
			Vector3(x + 0.331, -0.39, 5.465), GRAPHIT)

		_motor(tag, x)

		_anschluss("tank_aus", "tank_senda", Vector3(x, -1.207, 3.506))
		_anschluss("ansaugung_" + tag, "nf_pumpe_" + tag,
			Vector3(x, -1.207, 3.9575))
		_anschluss("druck_" + tag, "nf_pumpe_" + tag,
			Vector3(x, -1.207, 4.4425))
		_anschluss("sprit_" + tag, "triebwerk_" + tag,
			Vector3(x, -1.207, 5.465))

		w.rohrweg(
			"nf_saugrohr_" + tag, "sprit",
			"tank_aus", "ansaugung_" + tag,
			PackedVector3Array([
				Vector3(x, -1.207, 3.506),
				Vector3(x, -1.207, 3.9575)
			]), "#haut", 0.077, 0.012
		)

		w.rohrweg(
			"nf_druckrohr_" + tag, "sprit",
			"druck_" + tag, "sprit_" + tag,
			PackedVector3Array([
				Vector3(x, -1.207, 4.4425),
				Vector3(x, -1.207, 4.931),
				Vector3(x, -1.207, 5.465)
			]), "#haut", 0.079, 0.012
		)


func _motor(tag: String, x: float) -> void:
	var k := MeshKit.new()
	var l := 2.146
	var r := 0.836

	# Der Ursprung des Antriebs liegt in der Mitte seiner Laenge.
	k.push_dir(Vector3(0, 0, -l * 0.5), Z)
	k.mat(NACHT, 0.47, 0.35)

	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.543, 0),
		Vector2(0.617, 0.093),
		Vector2(0.692, 0.237),
		Vector2(0.705, 0.48),
		Vector2(0.558, 0.911),
		Vector2(0.531, 1.128),
		Vector2(0.613, 1.469),
		Vector2(r, 2.031),
		Vector2(r, l),
		Vector2(0.736, l),
		Vector2(0.717, 2.039),
		Vector2(0.482, 1.493),
		Vector2(0.389, 1.194),
		Vector2(0, 1.194)
	]), 28)

	k.mat(STAHL, 0.78, 0.31)
	for q: Vector2 in [
		Vector2(0.708, 0.346),
		Vector2(0.536, 1.081),
		Vector2(0.831, 2.052)
	]:
		k.push(Y * q.y)
		k.torus(q.x, 0.025, 28, 8)
		k.pop()

	k.mat(LASER, 0.07, 0.20, 2.25)
	k.push(Y * 1.219)
	k.cyl(0.393, 0.034, 24, 0.007)
	k.pop()

	k.push(Y * 1.574)
	k.torus(0.518, 0.025, 24, 8)
	k.pop()

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		var p := d * 0.553 + Y * 1.147
		var q := d * 0.812 + Y * 1.982

		k.mat(EISEN, 0.73, 0.34)
		k.push_dir((p + q) * 0.5, q - p)
		k.cyl(0.021, p.distance_to(q), 8, 0.004)
		k.pop()

	k.pop()

	var id := "triebwerk_" + tag
	_fest(id, k, Vector3(x, -1.207, 5.465 + l * 0.5),
		"#haut", metall)

	_geraet(id, "Senda-Triebwerk " + tag.to_upper(),
		{"strom": "motor_" + tag, "sprit": "sprit_" + tag})


# ---------------------------------------------------------------------------
# Feststehende Neigelager
# ---------------------------------------------------------------------------

func _neigelager() -> void:
	for seite: int in [-1, 1]:
		var tag := "bb" if seite < 0 else "sb"
		var id := "drehfuss_" + tag
		var x := float(seite) * DREH_X

		var n := w.bauteil(id) as StaticBody3D
		if n == null:
			push_error("Nahtfalter: Drehfuß fehlt: " + id)
			continue

		var alt := w.abmessung(id)
		var boden := alt.position.y
		var mitte := Vector3(x, DREH_Y, DREH_Z)

		var k := MeshKit.new()

		# Die Montagefläche am Deck bleibt erhalten.
		# Oberhalb des flachen Kranzes ist die Mitte vollständig offen.
		var h0 := boden - DREH_Y
		var h1 := -0.250

		if h0 >= h1 - 0.045:
			push_error("Nahtfalter: Drehfuß zu hoch: " + id)
			continue

		k.mat(KARMIN, 0.37, 0.35)
		k.lathe(PackedVector2Array([
			Vector2(0, h0),
			Vector2(0.575, h0),
			Vector2(0.621, h0 + 0.027),
			Vector2(0.621, h1 - 0.033),
			Vector2(0.590, h1),
			Vector2(0.384, h1),
			Vector2(0.354, h1 - 0.027),
			Vector2(0, h1 - 0.027)
		]), 32)

		k.mat(NACHT, 0.67, 0.34)
		k.push(Y * (h1 - 0.008))
		k.lathe(PackedVector2Array([
			Vector2(0.437, -0.016),
			Vector2(0.558, -0.016),
			Vector2(0.558, 0.017),
			Vector2(0.437, 0.017),
			Vector2(0.437, -0.016)
		]), 32)
		k.pop()

		# Zwei tragende Wangen mit tatsächlicher Bohrung um X.
		# Die Innenflächen liegen bei ±334,5 mm.
		# Der mittlere Lagerkörper endet bei ±332,5 mm.
		for s: float in [-1.0, 1.0]:
			var px := s * 0.397

			k.mat(KARMIN, 0.36, 0.37)
			k.box(
				Vector3(0.122, 0.129, 0.218),
				0.012, Vector3(px, -0.202, 0)
			)

			k.mat(STAHL, 0.76, 0.32)
			k.push_dir(Vector3(px, 0, 0), X)

			k.lathe(PackedVector2Array([
				Vector2(0.114, -0.0625),
				Vector2(0.173, -0.0625),
				Vector2(0.184, -0.0515),
				Vector2(0.184, 0.0515),
				Vector2(0.173, 0.0625),
				Vector2(0.114, 0.0625),
				Vector2(0.114, -0.0625)
			]), 32)

			k.pop()

		# Anschlussdose hinter dem Schwenkbereich.
		k.mat(NACHT, 0.52, 0.41)
		k.box(
			Vector3(0.242, 0.078, 0.135),
			0.012, Vector3(0, -0.225, 0.392)
		)

		k.mat(MESSING, 0.77, 0.32)
		k.push_dir(Vector3(0, -0.220, 0.468), Z)
		k.cyl(0.059, 0.039, 16, 0.006)
		k.pop()

		# Der bisherige Knoten bleibt bestehen. Alle Referenzen auf ihn,
		# seine Plan-ID und seine Tragwerkszuordnung bleiben gültig.
		var mi: MeshInstance3D = null

		for kind: Node in n.get_children():
			if kind is MeshInstance3D and mi == null:
				mi = kind as MeshInstance3D
			elif kind is CollisionShape3D:
				n.remove_child(kind)
				kind.free()

		if mi == null:
			push_error("Nahtfalter: Drehfuß ohne Mesh: " + id)
			continue

		var xf := n.transform.affine_inverse() * Transform3D(
			Basis.IDENTITY, mitte
		)

		mi.mesh = k.commit()
		mi.transform = xf
		mi.material_override = lack

		# Die statische Kollision folgt ebenfalls beiden Bohrungen.
		var form := ConcavePolygonShape3D.new()
		form.set_faces(k.flaechen())

		var cs := CollisionShape3D.new()
		cs.shape = form
		cs.transform = xf
		n.add_child(cs)

		var e: Neubau.NbTeil = w._nb_teile[int(w._nb_index[id])]
		e.box = Transform3D(Basis.IDENTITY, mitte) * k.aabb()
		e.flach = e.box
		e.ecken = PackedVector3Array()

		w._nb_schiff = w._nb_schiff.merge(e.box)


# ---------------------------------------------------------------------------
# Schutzgas, Draht und Fluegelsteuerung
# ---------------------------------------------------------------------------

func _heckausstattung() -> void:
	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"

		_grenzen("nf_gaslager_" + tag,
			Vector3(s * 1.33, 0, 2.519),
			Vector3(s * 3.106, 0.149, 4.534), EISEN)

		for j: int in 3:
			var x := s * (1.65 + float(j) * 0.55)
			var k := MeshKit.new()
			var c := KARMIN if j == 0 else ALU

			k.mat(c, 0.47, 0.36)
			k.lathe(PackedVector2Array([
				Vector2(0, -0.856),
				Vector2(0.063, -0.856),
				Vector2(0.063, -0.749),
				Vector2(0.142, -0.708),
				Vector2(0.204, -0.626),
				Vector2(0.221, -0.531),
				Vector2(0.221, 0.687),
				Vector2(0.203, 0.766),
				Vector2(0.139, 0.817),
				Vector2(0, 0.839)
			]), 20, 42.0)

			k.mat(MESSING, 0.82, 0.31)
			k.push(Y * -0.876)
			k.cyl(0.084, 0.062, 12, 0.007)
			k.pop()

			for z: float in [-0.39, 0.432]:
				k.mat(NACHT, 0.54, 0.42)
				k.push(Y * z)
				k.lathe(PackedVector2Array([
					Vector2(0.214, -0.047),
					Vector2(0.245, -0.047),
					Vector2(0.245, 0.047),
					Vector2(0.214, 0.047),
					Vector2(0.214, -0.047)
				]), 20)
				k.pop()

			_fest("nf_gasflasche_%s_%d" % [tag, j], k,
				Vector3(x, 0.394, 3.593),
				"#haut", lack, MeshKit.basis_y(Z))

		# Die beiden Haspeln sind von hinten erreichbar.
		var hx := s * 0.69

		_kasten("nf_haspelbock_" + tag,
			Vector3(hx, 0.154, 4.308),
			Vector3(0.761, 0.308, 0.84), GRAPHIT)

		var t := MeshKit.new()
		t.mat(STAHL, 0.68, 0.39)
		t.push_dir(Vector3.ZERO, X)
		t.cyl(0.194, 0.652, 20, 0.014)
		t.pop()

		for a: float in [-1.0, 1.0]:
			t.mat(KARMIN, 0.29, 0.36)
			t.push_dir(X * a * 0.308, X)
			t.cyl(0.424, 0.052, 20, 0.012)
			t.pop()

		t.mat(KUPFER, 0.76, 0.37)

		for j: int in 8:
			t.push_dir(X * (-0.2415 + j * 0.069), X)
			t.torus(0.311, 0.032, 24, 8)
			t.pop()

		_fest("nf_haspel_" + tag, t,
			Vector3(hx, 0.732, 4.308), "#haut", metall)

	# Gemeinsamer Regler, getrennte Ausgaenge fuer beide Seiten.
	var k := MeshKit.new()

	k.mat(NACHT, 0.33, 0.39)
	k.box(Vector3(1.313, 0.824, 0.664),
		0.062, Vector3(0, 0.412, 0))

	k.mat(KARMIN, 0.33, 0.34)
	k.box(Vector3(1.149, 0.097, 0.549),
		0.025, Vector3(0, 0.857, 0))

	for i: int in 7:
		k.mat(STAHL, 0.69, 0.43)
		k.box(Vector3(0.094, 0.519, 0.084),
			0.014, Vector3(-0.447 + i * 0.149, 0.414, 0.365))

	k.mat(LASER, 0.08, 0.21, 0.95)
	k.box(Vector3(0.584, 0.044, 0.025),
		0.008, Vector3(0, 0.871, 0.283))

	_fest("nf_steuereinheit", k,
		Vector3(0, 0, 2.608), "#haut", lack)

	w.dinge["technik|nf_steuereinheit"] = w.bauteil("nf_steuereinheit")

	w.geraet({
		"n": "zange",
		"t": "Senda-Werkzeugzange",
		"steht": "nf_steuereinheit",
		"braucht": {"strom": "regler_ein", "daten": "regler_ein"},
		"gibt": {"strom": "zange_bus", "daten": "zange_bus"}
	})

	# Separate physische Zuleitungen zu den beiden Drehkraenzen.
	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"
		var x := s * DREH_X

		var a := Vector3(s * 0.6565, 0.501, 2.538)
		var b := Vector3(x, 0.34, DREH_Z + 0.4875)

		_anschluss("zange_bus", "nf_steuereinheit", a)
		_anschluss("zange_aus_" + tag, "drehfuss_" + tag, b)

		w.kabel(
			"nf_fluegelzufuhr_" + tag,
			"zange_bus", "zange_aus_" + tag,
			PackedVector3Array([
				a,
				Vector3(s * 0.931, 0.496, 2.286),
				Vector3(s * 1.306, 0.333, 2.141),
				Vector3(s * 2.137, 0.284, 2.124),
				Vector3(s * 2.584, 0.182, 2.241),
				Vector3(x, 0.315, 2.207),
				b
			]), "#haut", 0.032, true
		)

		w.dinge["technik|drehfuss_" + tag] = w.bauteil("drehfuss_" + tag)

		w.geraet({
			"n": "lager_" + tag,
			"t": "Drehkranz " + tag.to_upper(),
			"steht": "drehfuss_" + tag,
			"braucht": {
				"strom": "zange_aus_" + tag,
				"daten": "zange_aus_" + tag
			},
			"gibt": {
				"strom": "zange_lager_" + tag,
				"daten": "zange_lager_" + tag
			}
		})


# ---------------------------------------------------------------------------
# Arbeitslicht
# ---------------------------------------------------------------------------

func _beleuchtung() -> void:
	w.lichtband(
		"nf_lampe_kanzel", "kabine",
		H, 0.163, -0.167, 1.769, stil, 0.198
	)

	w.geraet({
		"n": "nf_lampe_kanzel",
		"t": "Kanzelbeleuchtung",
		"steht": "nf_lampe_kanzel",
		"braucht": {"strom": "licht_kanzel"},
		"licht": ["kabine"]
	})

	var werklicht := Neubau.Baustil.new()
	werklicht.licht = Color("d8fffb")
	werklicht.lichtenergie = 1.24
	werklicht.lichtweite = 3.64

	w.lichtband(
		"nf_lampe_bank", "kabine",
		H, 1.172, 1.193, 0.854, werklicht, 0.149
	)

	# Eigene Schaltgruppe fuer die zweite Leuchte im selben Raum.
	var gruppe: Array = w._lampen["kabine"]
	var eintrag: Array = gruppe.pop_back()
	w._lampen["nf_werklicht"] = [eintrag]

	w.geraet({
		"n": "nf_lampe_bank",
		"t": "Werkbankbeleuchtung",
		"steht": "nf_lampe_bank",
		"braucht": {"strom": "licht_bank"},
		"licht": ["nf_werklicht"]
	})


# ---------------------------------------------------------------------------
# Kabelbaum
# ---------------------------------------------------------------------------

func _kabel(
	id: String,
	von: String,
	zu: String,
	a_id: String,
	b_id: String,
	punkte: Array,
	raum: String = "kabine",
	daten: bool = false,
	r: float = 0.027
) -> void:
	var weg := PackedVector3Array(punkte)
	_anschluss(von, a_id, weg[0])
	_anschluss(zu, b_id, weg[-1])

	w.kabel(id, von, zu, weg, raum, r, daten)


func _leitungen() -> void:
	# Speicher -> Hauptsicherung -> Verteiler.
	_kabel("nf_akkuplus", "akku_plus", "sicherung_ein",
		"nf_akku", "nf_sicherung", [
			Vector3(-1.185, 1.203, 1.486),
			Vector3(-1.153, 1.203, 1.427),
			Vector3(-1.1005, 1.203, 1.526)
		], "kabine", false, 0.023)

	_kabel("nf_hauptleitung", "sicherung_aus", "verteiler_ein",
		"nf_sicherung", "nf_verteiler", [
			Vector3(-0.8895, 1.203, 1.573),
			Vector3(-0.819, 1.203, 1.47),
			Vector3(-0.742, 1.203, 1.568)
		], "kabine", false, 0.026)

	# Der Kabelbaum steigt am Verteiler zur Decke.
	# Erst vor dem Quergang geht er an Steuerbord wieder nach unten.
	_kabel("nf_pultleitung", "bord", "pult_ein",
		"nf_verteiler", "p_zange", [
			Vector3(-0.416, 1.733, 1.541),
			Vector3(-0.416, 2.368, 1.593),
			Vector3(0.336, 2.524, 0.954),
			Vector3(1.386, 2.516, 0.396),
			Vector3(1.751, 2.431, -0.571),
			Vector3(1.797, 1.835, -1.102),
			Vector3(1.796, 0.942, -1.305),
			Vector3(1.728, 0.121, -1.407),
			Vector3(1.147, 0.092, -1.497),
			Vector3(0.643, 0.106, -1.551),
			Vector3(0.684, 0.139, -2.393),
			Vector3(0.527, 0.344, -2.468)
		], "kabine", true, 0.031)

	# Die Verkleidung ist selbst kein Leiter.
	# Kabel und Deckel lassen sich getrennt treffen.
	_grenzen("nf_kanal_vorn",
		Vector3(0.459, 0.203, -2.292),
		Vector3(0.861, 0.258, -0.757),
		KREIDE, "kabine", 0.012)

	for i: int in 2:
		var z := -2.157 + i * 1.26
		_grenzen("nf_kanal_steg_%d" % i,
			Vector3(0.803, 0, z - 0.047),
			Vector3(0.861, 0.203, z + 0.047),
			STAHL, "kabine", 0.008)

	# Oberer Verteilerabgang zur Kanzelleuchte.
	_kabel("nf_kabinenlicht", "bord", "licht_kanzel",
		"nf_verteiler", "nf_lampe_kanzel", [
			Vector3(-0.569, 1.733, 1.573),
			Vector3(-0.569, 2.364, 1.538),
			Vector3(-0.569, 2.507, 1.238),
			Vector3(-0.372, 2.521, 0.681),
			Vector3(0.064, 2.568, 0.614)
		])

	_kabel("nf_banklicht", "bord", "licht_bank",
		"nf_verteiler", "nf_lampe_bank", [
			Vector3(-0.272, 1.733, 1.524),
			Vector3(-0.272, 2.357, 1.481),
			Vector3(0.166, 2.48, 1.476),
			Vector3(0.812, 2.491, 1.413),
			Vector3(1.098, 2.562, 1.363)
		])

	_kabel("nf_loetleitung", "bord", "loeten",
		"nf_verteiler", "nf_loet", [
			Vector3(-0.17, 0.781, 1.546),
			Vector3(0.146, 0.739, 1.52),
			Vector3(0.286, 1.127, 1.499),
			Vector3(0.406, 1.227, 1.461),
			Vector3(1.079, 1.236, 1.401),
			Vector3(1.287, 1.085, 1.368)
		], "kabine", false, 0.024)

	# Der Regler ist ein Verbraucher mit zwei notwendigen Medien.
	# Das Kabel geht durch die ausgesparte Heckdurchfuehrung.
	w.kabelraum("nf_reglerleitung", 2, "#haut")

	_kabel("nf_reglerleitung", "bord", "regler_ein",
		"nf_verteiler", "nf_steuereinheit", [
			Vector3(-0.367, 1.733, 1.641),
			Vector3(-0.367, 1.989, 1.676),
			Vector3(-0.367, 2.026, 1.974),
			Vector3(-0.367, 1.848, 2.159),
			Vector3(-0.367, 1.092, 2.258),
			Vector3(-0.367, 0.716, 2.276)
		], "kabine", true, 0.033)

	# Die Pumpen- und Motorabgaenge besitzen jeweils eigene Endpunkte.
	for seite: int in [-1, 1]:
		var s := float(seite)
		var tag := "bb" if seite < 0 else "sb"
		var x := s * 1.43

		var dx := -0.119 if s < 0 else 0.186
		var dx2 := -0.574 if s < 0 else 0.381

		var dose := "nf_dose_" + tag

		w.netzdose(
			dose, Vector3(s * 1.086, 0.146, 3.402),
			Vector3(0.253, 0.292, 0.382),
			"#haut", KARMIN
		)

		w.kabelraum("nf_heckzufuhr_" + tag, 3, "#haut")

		_kabel("nf_heckzufuhr_" + tag, "bord", "heck_" + tag,
			"nf_verteiler", dose, [
				Vector3(-0.17, 1.393 + s * 0.115, 1.538),
				Vector3(dx, 1.667, 1.468),
				Vector3(dx, 2.118, 1.618),
				Vector3(dx2, 2.126, 1.987),
				Vector3(s * 0.816, 1.786, 2.137),
				Vector3(s * 0.957, 0.597, 2.475),
				Vector3(s * 1.086, 0.292, 3.314)
			], "kabine", false, 0.027)

		_geraet(dose, "Heckverteiler " + tag.to_upper(),
			{"strom": "heck_" + tag},
			{"strom": "ausgang_" + tag})

		_kabel("nf_pumpenkabel_" + tag,
			"ausgang_" + tag, "pumpe_" + tag,
			dose, "nf_pumpe_" + tag, [
				Vector3(s * 1.2125, 0.193, 3.463),
				Vector3(s * 1.263, 0.247, 3.551),
				Vector3(s * 1.285, 0.241, 4.621),
				Vector3(s * 2.185, -0.073, 4.674),
				Vector3(s * 3.375, -0.146, 4.624),
				Vector3(s * 3.474, -0.506, 4.479),
				Vector3(s * 2.706, -0.671, 4.242),
				Vector3(s * 2.073, -0.948, 4.212),
				Vector3(x + s * 0.387, -1.207, 4.2)
			], "#haut", false, 0.026)

		_kabel("nf_motorkabel_" + tag,
			"ausgang_" + tag, "motor_" + tag,
			dose, "triebwerk_" + tag, [
				Vector3(s * 1.086, 0.173, 3.593),
				Vector3(s * 1.181, 0.151, 3.857),
				Vector3(s * 1.209, 0.143, 4.797),
				Vector3(s * 1.486, 0.107, 5.36),
				Vector3(s * 1.843, -0.026, 5.712),
				Vector3(s * 1.924, -0.472, 5.931),
				Vector3(s * 1.886, -0.715, 5.821)
			], "#haut", false, 0.029)


# ---------------------------------------------------------------------------
# Bewegungs- und Durchgangsraum
# ---------------------------------------------------------------------------

func _freiraum() -> void:
	w.freiraum(
		"nahtfalter_einstieg",
		Neubau.grenzen(
			Vector3(-2.738, 0.049, -0.926),
			Vector3(-0.824, 2.14, 0.474)
		)
	)

	# Der rechteckige Gang endet vor dem geneigten Fensterrahmen.
	# Der weitere Zugang zum Sitz folgt dem sich verjüngenden Bug.
	var gang_vorn := _bug(HALB, H) + STIRN + 0.065

	w.freiraum(
		"nahtfalter_laufweg",
		Neubau.grenzen(
			Vector3(-1.806, 0.044, gang_vorn),
			Vector3(-0.609, 1.989, 0.756)
		)
	)

	w.freiraum(
		"nahtfalter_werkstatt",
		Neubau.grenzen(
			Vector3(-0.75, 0.283, -0.431),
			Vector3(1.76, 1.82, 0.823)
		)
	)

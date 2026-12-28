extends RefCounted

## AURELIA
## Zivile Langstreckenyacht mit zwei Schlafsuiten.
##
## Bezugshoehe Y = 0 ist die fertige Fussbodenoberflaeche.
## Alle Stationen geben lichte Innenmasse an.

const H: float = 3.40
const UNTEN: float = 0.62
const OBEN: float = 2.62

const BUG: float = -14.90
const BUGRAKE: float = 0.65
const BUGBREITE: float = 3.40
const BUG_ENDE: float = -11.85

const SALON_V: float = -6.40
const SALON_H: float = 2.50
const SUITE_H: float = 8.50
const HECK: float = 11.85

const HALB: float = 5.45
const HECKBREITE: float = 4.05
const TRENNWAND: float = 0.18
const GANG: float = 0.96
const GLASWAND: float = 0.15

const EINSTIEG_V: float = -1.35
const EINSTIEG_H: float = 0.35

const PORZELLAN: Color = Color("e6e5df")
const ELFENBEIN: Color = Color("e8e3d6")
const PERL: Color = Color("c9c8c0")
const SILBER: Color = Color("aab5b9")
const GRAPHIT: Color = Color("203541")
const NACHT: Color = Color("162832")
const GOLD: Color = Color("b99b63")
const HOLZ: Color = Color("ae8762")
const POLSTER: Color = Color("aab9ba")
const TEPPICH: Color = Color("637984")
const KIEL: Color = Color("87939a")
const HOLZ_DUNKEL: Color = Color("795239")
const HOLZ_HELL: Color = Color("caa77c")
const ROT: Color = Color("ef6051")
const GRUEN: Color = Color("50e2ac")

const ADERN: Array[Color] = [
	Color("6b8794"),
	Color("ceb683"),
	Color("859499")
]

var w: Neubau
var lux: Neubau.Baustil
var technik: Neubau.Baustil

var ringe: Array[Neubau.NbRing] = []
var bugring: Neubau.NbRing
var heckring: Neubau.NbRing

var cockpit: AABB
var salon: AABB
var gang: AABB
var maschine: AABB
var suite_bb: AABB
var suite_sb: AABB

var akku: AABB
var verteiler: AABB
var einstieg: AABB
var fluegel: AABB
var tank: AABB
var heckplatte: AABB

var lichtkreise: Dictionary = {}


func bauen(werft: Neubau) -> void:
	w = werft
	w.plan.d.titel = "Aurelia"

	_stil()
	_stationieren()
	_raeume()
	_rumpf()
	_front()
	_heck()
	_schotten()
	_einstieg()
	_fahrstand()
	_salon()
	_schlafzimmer(-1.0, suite_bb, "suite_bb")
	_schlafzimmer(1.0, suite_sb, "suite_sb")
	_versorgung()
	_aussen()
	_beleuchtung()
	_bordnetz()
	_kontrolle()


## --------------------------------------------------------------------
## Material
## --------------------------------------------------------------------

func _stil() -> void:
	lux = Neubau.Baustil.new()

	lux.bleche = [
		Color("e6e5df"),
		Color("d6d7d2"),
		Color("e4e3dc"),
		Color("cecfc9"),
		Color("e7e5df"),
		Color("dcdcd5"),
		Color("e2e2da")
	]

	lux.innen = [
		Color("e8e3d6"),
		Color("ede9df"),
		Color("e4dfd3"),
		Color("e9e5db")
	]

	lux.boden = HOLZ
	lux.decke = Color("e5e4de")
	lux.spant = GRAPHIT
	lux.kante = GRAPHIT
	lux.akzent = GOLD
	lux.licht = Color(1.0, 0.89, 0.74)

	lux.glatt = true
	lux.kontur = true
	lux.unterseite = KIEL
	lux.schulter = PERL
	lux.fensterband = GRAPHIT
	lux.konturfarbe = GOLD
	lux.konturhoehe = 0.042

	lux.raster = Vector2(1.58, 1.35)
	lux.innenraster = Vector2(1.08, 1.20)
	lux.bodenraster = Vector2(0.78, 1.70)

	lux.spantbreite = 0.135
	lux.fase = 0.008
	lux.innenfase = 0.004
	lux.rost_jedes = 0
	lux.lack = false
	lux.tex_scale = 0.92
	lux.grime = 0.0
	lux.wear = 0.0
	lux.lichtenergie = 1.95
	lux.lichtweite = 6.35
	lux.muster = 2

	technik = Neubau.Baustil.new()
	technik.innen = [
		Color("a4b0b1"),
		Color("a9b5b4"),
		Color("b0bab8")
	]
	technik.boden = Color("7c898b")
	technik.decke = Color("c6cdca")
	technik.licht = Color(0.91, 0.96, 1.0)
	technik.lichtenergie = 1.55
	technik.lichtweite = 5.25
	technik.rost_jedes = 0
	technik.lack = false
	technik.grime = 0.0
	technik.wear = 0.0
	technik.glatt = true
	technik.kontur = true
	technik.bleche = lux.bleche.duplicate()
	technik.spant = lux.spant
	technik.kante = lux.kante
	technik.unterseite = lux.unterseite
	technik.schulter = lux.schulter
	technik.fensterband = lux.fensterband
	technik.konturfarbe = lux.konturfarbe
	technik.konturhoehe = lux.konturhoehe
	technik.raster = lux.raster
	technik.muster = lux.muster

	w.stil = lux


func _weiss() -> Material:
	return w.glattmaterial(0.90, 0.005, 0.0)


func _innenmaterial() -> Material:
	return w.glattmaterial(1.0, 0.0, 0.0)


func _metall() -> Material:
	return w.glattmaterial(0.90, 0.012, 0.0)


## --------------------------------------------------------------------
## Stationen und Raumaufteilung
## --------------------------------------------------------------------

func _stationieren() -> void:
	bugring = Neubau.NbRing.new(BUG, BUGBREITE, H, BUGRAKE)
	heckring = Neubau.NbRing.new(HECK, HECKBREITE, H)

	ringe.push_back(bugring)
	ringe.push_back(Neubau.NbRing.new(BUG_ENDE, BUGBREITE, H))

	# Sanft ausgestellte Schulter mit engeren Stationen am Bug.
	ringe.push_back(Neubau.NbRing.new(-10.95, 3.69, H))
	ringe.push_back(Neubau.NbRing.new(-9.85, 4.18, H))
	ringe.push_back(Neubau.NbRing.new(-8.85, 4.63, H))
	ringe.push_back(Neubau.NbRing.new(-8.05, 4.96, H))
	ringe.push_back(Neubau.NbRing.new(-7.23, 5.26, H))
	ringe.push_back(Neubau.NbRing.new(SALON_V, HALB, H))

	# Fenster, Einstieg und Schotten bestimmen die Teilung.
	for z: float in [
		-5.92,
		-3.85,
		EINSTIEG_V,
		EINSTIEG_H,
		2.08,
		SALON_H,
		4.10,
		6.32,
		8.08,
		SUITE_H
	]:
		ringe.push_back(Neubau.NbRing.new(z, HALB, H))

	ringe.push_back(Neubau.NbRing.new(9.25, 5.27, H))
	ringe.push_back(Neubau.NbRing.new(10.05, 4.96, H))
	ringe.push_back(Neubau.NbRing.new(10.95, 4.52, H))
	ringe.push_back(heckring)


func _zelle(
	id: String,
	b: AABB,
	art: String = "luxus",
	offen: Vector3 = Vector3.ZERO
) -> void:
	w._cell(id, b.position, b.end, art, offen)

	if art == "tuer":
		return

	var liste: Array = w.plan.d.raeume
	liste.push_back([
		id,
		"",
		b.position.x,
		b.position.y,
		-b.end.z,
		b.end.x,
		b.end.y,
		-b.position.z,
		art
	])


func _raeume() -> void:
	cockpit = Neubau.grenzen(
		Vector3(-HALB, 0.0, BUG),
		Vector3(HALB, H, SALON_V)
	)

	salon = Neubau.grenzen(
		Vector3(-HALB, 0.0, SALON_V),
		Vector3(HALB, H, SALON_H)
	)

	gang = Neubau.grenzen(
		Vector3(-GANG, 0.0, SALON_H),
		Vector3(GANG, H, SUITE_H)
	)

	var vorne: float = SALON_H + TRENNWAND
	var hinten: float = SUITE_H - TRENNWAND
	var innen: float = GANG + GLASWAND

	suite_bb = Neubau.grenzen(
		Vector3(-HALB, 0.0, vorne),
		Vector3(-innen, H, hinten)
	)

	suite_sb = Neubau.grenzen(
		Vector3(innen, 0.0, vorne),
		Vector3(HALB, H, hinten)
	)

	maschine = Neubau.grenzen(
		Vector3(-HALB, 0.0, SUITE_H),
		Vector3(HALB, H, HECK)
	)

	_zelle("cockpit", cockpit, "luxus", Vector3.FORWARD)
	_zelle("salon", salon)
	_zelle("gang", gang)
	_zelle("suite_bb", suite_bb)
	_zelle("suite_sb", suite_sb)
	_zelle("maschine", maschine, "schacht")

	# Die seitlichen Fenster kennen eigene Sichtzellen.
	_sichtfenster("fenster_salon_bb", -1.0, -5.92, 2.08)
	_sichtfenster("fenster_salon_sb", 1.0, -5.92, EINSTIEG_V)
	_sichtfenster("fenster_salon_sb_h", 1.0, EINSTIEG_H, 2.08)
	_sichtfenster("fenster_suite_bb", -1.0, 4.10, 8.08)
	_sichtfenster("fenster_suite_sb", 1.0, 4.10, 8.08)

	# Einstieg auf Steuerbord.
	einstieg = Neubau.grenzen(
		Vector3(HALB, 1.03, EINSTIEG_V),
		Vector3(HALB + Neubau.NB_WAND, OBEN, EINSTIEG_H)
	)

	_zelle("tuer_bord", einstieg, "tuer", Vector3.RIGHT)

	var oeffnungen: Array = w.plan.d.oeffnungen
	oeffnungen.push_back([
		"tuer_bord",
		einstieg.position.x,
		einstieg.position.y,
		-einstieg.end.z,
		einstieg.end.x,
		einstieg.end.y,
		-einstieg.position.z,
		"steuerbord"
	])

	# Im Salon, Blickrichtung zum Cockpit.
	w.start = Vector3(
		salon.get_center().x,
		1.55,
		salon.end.z - 1.20
	)


func _sichtfenster(
	id: String,
	s: float,
	z0: float,
	z1: float
) -> void:
	var b: AABB = Neubau.grenzen(
		Vector3(s * HALB, UNTEN + 0.115, z0),
		Vector3(s * (HALB + Neubau.NB_WAND), OBEN - 0.115, z1)
	)

	_zelle(id, b, "tuer", Vector3.RIGHT * s)


## --------------------------------------------------------------------
## Achtseitiger Rumpf
## --------------------------------------------------------------------

func _rumpf() -> void:
	for i: int in range(ringe.size() - 1):
		var a: Neubau.NbRing = ringe[i]
		var b: Neubau.NbRing = ringe[i + 1]
		var z: float = (a.z + b.z) * 0.5

		var bb: int = 0
		var sb: int = 0
		var raum: String = "cockpit"

		if z >= SALON_V and z < SALON_H:
			raum = "salon"

			if z > -5.92 and z < 2.08:
				bb = 1
				sb = 1

			if z > EINSTIEG_V and z < EINSTIEG_H:
				sb = 2

		elif z >= SALON_H and z < SUITE_H:
			raum = "gang"

			if z > 4.10 and z < 8.08:
				bb = 1
				sb = 1

		elif z >= SUITE_H:
			raum = "maschine"

		elif z > BUG_ENDE and z < -8.05:
			bb = 1
			sb = 1

		var abschnittstil: Neubau.Baustil = (
			technik if raum == "maschine" else lux
		)

		w.rumpfabschnitt(
			"rumpf_%02d" % i,
			a,
			b,
			abschnittstil,
			raum,
			bb,
			sb,
			i
		)


## --------------------------------------------------------------------
## Panoramabug
## --------------------------------------------------------------------

func _front() -> void:
	var tief: float = 0.38
	var halb: float = bugring.breite + Neubau.NB_WAND
	var glas_unten: float = 0.82
	var glas_oben: float = OBEN
	var glas_breite: float = 2.885
	var steg: float = 0.084

	# Die Unterkante des Bugs ist zum Anschluss der Instrumente
	# zu einer kurzen senkrechten Stirnflaeche ausgezogen.
	var stirn_z: float = BUG - 0.65
	var y0: float = -Neubau.NB_WAND
	var y1: float = 0.0

	_frontsegment(
		"bug_unterboden",
		y0, y1,
		bugring.halb(0.0) + Neubau.NB_WAND,
		bugring.halb(0.0) + Neubau.NB_WAND,
		stirn_z,
		stirn_z,
		bugring.ebene(y0),
		bugring.ebene(y1),
		PERL
	)

	_frontsegment(
		"bug_kinn",
		0.0, UNTEN,
		bugring.halb(0.0) + Neubau.NB_WAND,
		halb,
		stirn_z,
		stirn_z,
		bugring.ebene(0.0),
		bugring.ebene(UNTEN),
		PORZELLAN
	)

	_frontsegment(
		"bug_sims",
		UNTEN,
		glas_unten,
		halb,
		halb,
		stirn_z,
		bugring.ebene(glas_unten) - tief,
		bugring.ebene(UNTEN),
		bugring.ebene(glas_unten),
		GRAPHIT
	)

	# Die Frontpfosten folgen der geneigten letzten Station.
	var t: float = tief / sqrt(1.0 + BUGRAKE * BUGRAKE)
	var grund: float = BUG - tief

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"
		var x0: float = -halb if s < 0.0 else glas_breite
		var x1: float = -glas_breite if s < 0.0 else halb

		w.schraegfeld(
			"bug_pfosten_" + seite,
			"yacht_front",
			x0, x1,
			glas_unten, glas_oben,
			grund, BUGRAKE,
			0.0, t,
			PORZELLAN,
			_weiss(),
			0.008
		)

		var g0: float = -glas_breite if s < 0.0 else steg * 0.5
		var g1: float = -steg * 0.5 if s < 0.0 else glas_breite

		w.schraegfeld(
			"bug_panorama_" + seite,
			"yacht_front",
			g0, g1,
			glas_unten, glas_oben,
			grund, BUGRAKE,
			0.082, 0.120,
			Color.WHITE,
			w.glasmaterial(),
			0.002
		)

	w.schraegfeld(
		"bug_mittelpfosten",
		"yacht_front",
		-steg * 0.5, steg * 0.5,
		glas_unten, glas_oben,
		grund, BUGRAKE,
		0.0, t,
		GRAPHIT,
		_metall(),
		0.005
	)

	_frontsegment(
		"bug_stirnband",
		OBEN, H,
		halb,
		bugring.halb(H) + Neubau.NB_WAND,
		bugring.ebene(OBEN) - tief,
		bugring.ebene(H) - tief,
		bugring.ebene(OBEN),
		bugring.ebene(H),
		PORZELLAN
	)

	_frontsegment(
		"bug_dachabschluss",
		H, H + Neubau.NB_WAND,
		bugring.halb(H) + Neubau.NB_WAND,
		bugring.halb(H) + Neubau.NB_WAND,
		bugring.ebene(H) - tief,
		bugring.ebene(H + Neubau.NB_WAND) - tief,
		bugring.ebene(H),
		bugring.ebene(H + Neubau.NB_WAND),
		PERL
	)

	# Die beiden Anbauteile haben ihren Ruecken bei Z = 0.
	var unterbau: AABB = Neubau.grenzen(
		Vector3(-2.10, -Neubau.NB_WAND, stirn_z),
		Vector3(2.10, UNTEN, stirn_z + 0.10)
	)

	w.modell(
		"sensor",
		"lx_sensorleiste",
		unterbau,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(0.0, 0.275, 0.0),
		"#haut",
		0.0,
		_weiss()
	)

	w.modell(
		"scheinwerfer",
		"lx_scheinwerferarray",
		unterbau,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(0.0, -0.275, 0.0),
		"#haut",
		0.0,
		_weiss()
	)


func _frontsegment(
	id: String,
	y0: float,
	y1: float,
	b0: float,
	b1: float,
	v0: float,
	v1: float,
	h0: float,
	h1: float,
	col: Color
) -> void:
	var a: PackedVector3Array = PackedVector3Array([
		Vector3(-b0, y0, v0),
		Vector3(b0, y0, v0),
		Vector3(b1, y1, v1),
		Vector3(-b1, y1, v1)
	])

	var b: PackedVector3Array = PackedVector3Array([
		Vector3(-b0, y0, h0),
		Vector3(b0, y0, h0),
		Vector3(b1, y1, h1),
		Vector3(-b1, y1, h1)
	])

	if id.begins_with("heckabschluss_"):
		# Eigenstaendige innere und aeussere Heckplatte.
		# Die Innenplatte bleibt im Maschinenraum sichtbar,
		# wenn Sight die Aussenhaut abschaltet.
		var trennung: PackedVector3Array = PackedVector3Array()

		for i: int in range(4):
			trennung.push_back(
				a[i].lerp(b[i], Neubau.NB_INNEN / (h0 - v0))
			)

		w.ringplatte(
			id + "_innen",
			a, trennung,
			technik.innen[1],
			"maschine", _innenmaterial(), true
		)
		w.ringplatte(
			id,
			trennung, b,
			col, "#haut", _weiss()
		)
	else:
		w.ringplatte(id, a, b, col, "#haut", _weiss())


## --------------------------------------------------------------------
## Heckabschluss, Sprungring und Turbinen
## --------------------------------------------------------------------

func _heck() -> void:
	var dicke: float = 0.36
	var y: Array[float] = [
		-Neubau.NB_WAND,
		0.0,
		UNTEN,
		OBEN,
		H,
		H + Neubau.NB_WAND
	]

	for i: int in range(y.size() - 1):
		var y0: float = y[i]
		var y1: float = y[i + 1]

		var b0: float = heckring.halb(y0) + Neubau.NB_WAND
		var b1: float = heckring.halb(y1) + Neubau.NB_WAND

		_frontsegment(
			"heckabschluss_%d" % i,
			y0, y1,
			b0, b1,
			HECK, HECK,
			HECK + dicke,
			HECK + dicke,
			GRAPHIT if i == 2 else PERL
		)

	heckplatte = Neubau.grenzen(
		Vector3(-HECKBREITE, 0.0, HECK),
		Vector3(HECKBREITE, H, HECK + dicke)
	)

	var ringmass: AABB = w.mass("lx_ftl_ring")
	var turbinemass: AABB = w.mass("lx_turbine_flach")

	var mitte_y: float = H * 0.5
	var motor_x: float = (
		ringmass.size.x * 0.5
		+ 0.18
		+ turbinemass.size.x * 0.5
	)

	var flansch: AABB = Neubau.anschluss(
		heckplatte,
		Vector3.BACK,
		Vector3(
			motor_x * 2.0 + turbinemass.size.x + 0.12,
			1.26,
			0.24
		)
	)

	w.block(
		"heck_schubholm",
		flansch,
		SILBER,
		"#haut",
		0.045,
		false,
		"",
		_metall()
	)

	# Zentraler Sprunganker. Die Ringflaeche sitzt vor
	# einer zurueckgesetzten dunklen Stirnplatte.
	var p0: Vector3 = Vector3(0.0, mitte_y, flansch.end.z)
	var p1: Vector3 = p0 + Vector3.BACK * 0.18

	var kern: AABB = w.zylinder(
		"sprunganker",
		p0,
		p1,
		ringmass.size.x * 0.49,
		NACHT,
		"#haut",
		-1.0,
		32
	)

	w.modell(
		"sprungring",
		"lx_ftl_ring",
		kern,
		Vector3.BACK,
		Basis(Vector3.UP, PI),
		Vector3.ZERO,
		"#haut",
		0.0,
		_weiss()
	)

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"

		var rahmen: AABB = Neubau.anschluss(
			flansch,
			Vector3.BACK,
			Vector3(
				turbinemass.size.x - 0.16,
				turbinemass.size.y * 0.90,
				0.30
			),
			Vector3(s * motor_x, 0.0, 0.0)
		)

		w.block(
			"turbinenlager_" + seite,
			rahmen,
			GRAPHIT,
			"#haut",
			0.035,
			false,
			"",
			_metall()
		)

		var b: AABB = w.modell(
			"turbine_" + seite,
			"lx_turbine_flach",
			rahmen,
			Vector3.BACK,
			Basis(Vector3.UP, PI),
			Vector3.ZERO,
			"#haut",
			0.0,
			_weiss()
		)

		# Die lx-Turbine hat ihren Ursprung an der Montageebene.
		# Die Schubfunktion des Baukastens erwartet die Netzmitte.
		_ursprung_mittig("turbine_" + seite, b)
		_gondel(seite, s, flansch, b)


func _gondel(
	seite: String,
	s: float,
	flansch: AABB,
	motor: AABB
) -> void:
	var innen: float = minf(
		absf(motor.position.x), absf(motor.end.x)
	)
	var aussen: float = maxf(
		absf(motor.position.x), absf(motor.end.x)
	)
	var z0: float = flansch.end.z
	var z1: float = motor.end.z - 0.34
	var unten: float = motor.position.y
	var oben: float = motor.end.y
	var fuss: float = flansch.position.y
	var kopf: float = flansch.end.y

	# Das Unterbett traegt die Turbine ueber die gesamte Breite.
	var bett: AABB = Neubau.grenzen(
		Vector3(s * innen, fuss, z0),
		Vector3(s * aussen, unten, z1)
	)
	w.block(
		"gondel_bett_" + seite,
		bett, KIEL, "#haut", 0.018,
		false, "", _metall()
	)

	# Innenholm mit Abstand zum zentralen Sprungring.
	var holm: AABB = Neubau.grenzen(
		Vector3(s * (innen - 0.105), fuss, z0),
		Vector3(s * innen, kopf, z1 - 0.12)
	)
	w.block(
		"gondel_holm_" + seite,
		holm, GRAPHIT, "#haut", 0.014,
		false, "", _metall()
	)

	# Dachverkleidung.
	var haube: AABB = Neubau.grenzen(
		Vector3(s * innen, oben, z0),
		Vector3(s * aussen, kopf, z1 - 0.25)
	)
	w.block(
		"gondel_haube_" + seite,
		haube, PORZELLAN, "#haut", 0.022,
		false, "", _weiss()
	)

	# Die Aussenwange verjuengt sich zum Austritt.
	var a: PackedVector3Array = PackedVector3Array([
		Vector3(s * aussen, fuss, z0),
		Vector3(s * (aussen + 0.23), fuss + 0.09, z0),
		Vector3(s * (aussen + 0.23), kopf - 0.09, z0),
		Vector3(s * aussen, kopf, z0)
	])
	var b: PackedVector3Array = PackedVector3Array([
		Vector3(s * aussen, unten + 0.04, z1),
		Vector3(s * (aussen + 0.08), unten + 0.12, z1),
		Vector3(s * (aussen + 0.08), oben - 0.12, z1),
		Vector3(s * aussen, oben - 0.04, z1)
	])
	w.ringplatte(
		"gondel_wange_" + seite,
		a, b, PERL, "#haut", _weiss()
	)

	# Messingabschluss auf der Haube.
	var leiste: AABB = Neubau.anschluss(
		haube,
		Vector3.UP,
		Vector3(0.048, 0.024, haube.size.z - 0.24),
		Vector3(s * (haube.size.x * 0.5 - 0.12), 0, 0)
	)

	w.block(
		"gondel_zierleiste_" + seite,
		leiste, GOLD, "#haut", 0.004,
		false, "", _metall()
	)


func _ursprung_mittig(id: String, b: AABB) -> void:
	var n: Node3D = w.bauteil(id)
	var alt: Transform3D = n.transform
	var neu: Transform3D = Transform3D(alt.basis, b.get_center())
	var korr: Transform3D = neu.affine_inverse() * alt

	for kind: Node in n.get_children():
		if kind is Node3D:
			var k: Node3D = kind as Node3D
			k.transform = korr * k.transform

	n.transform = neu


## --------------------------------------------------------------------
## Aufteilung der Schlafsuiten
## --------------------------------------------------------------------

func _schotten() -> void:
	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"

		_querschott(
			"schott_v_" + seite,
			s,
			SALON_H,
			SALON_H + TRENNWAND
		)

		_querschott(
			"schott_h_" + seite,
			s,
			SUITE_H - TRENNWAND,
			SUITE_H
		)

		_suite_wand(s, seite)


func _querschott(
	id: String,
	s: float,
	z0: float,
	z1: float
) -> void:
	var y: Array[float] = [0.0, UNTEN, OBEN, H]
	var r: Neubau.NbRing = Neubau.NbRing.new(z0, HALB, H)

	for i: int in range(y.size() - 1):
		var y0: float = y[i]
		var y1: float = y[i + 1]

		var a: PackedVector3Array = PackedVector3Array([
			Vector3(s * GANG, y0, z0),
			Vector3(s * r.halb(y0), y0, z0),
			Vector3(s * r.halb(y1), y1, z0),
			Vector3(s * GANG, y1, z0)
		])

		var b: PackedVector3Array = PackedVector3Array()

		for p: Vector3 in a:
			b.push_back(p + Vector3.BACK * (z1 - z0))

		w.ringplatte(
			"%s_%d" % [id, i],
			a,
			b,
			lux.innen[i % lux.innen.size()],
			"gang",
			_innenmaterial()
		)


func _suite_wand(s: float, seite: String) -> void:
	var z0: float = SALON_H + TRENNWAND
	var z1: float = SUITE_H - TRENNWAND

	var tuer_mass: AABB = w.mass("lx_schiebetuer")
	var glas_mass: AABB = w.mass("lx_gitterglaswand")

	var tuer0: float = z0 + 0.42
	var tuer1: float = tuer0 + tuer_mass.size.x + 0.04
	var glas0: float = tuer1
	var glas1: float = glas0 + glas_mass.size.x

	var x: float = s * (GANG + GLASWAND * 0.5)
	var raum: String = "suite_" + seite

	_laengswand(
		"wand_v_" + seite,
		x,
		z0,
		tuer0,
		0.0,
		H
	)

	_laengswand(
		"wand_h_" + seite,
		x,
		glas1,
		z1,
		0.0,
		H
	)

	_laengswand(
		"tuersturz_" + seite,
		x,
		tuer0,
		tuer1,
		tuer_mass.size.y,
		H
	)

	_laengswand(
		"glassturz_" + seite,
		x,
		glas0,
		glas1,
		glas_mass.size.y,
		H
	)

	# Das Gitterglas nimmt die gesamte Trennwandstaerke ein.
	var glasrot: Basis = Basis(Vector3.UP, -PI * 0.5)
	var gm: AABB = w.gedrehtes_mass("lx_gitterglaswand", glasrot)
	var gp: Vector3 = Vector3(
		x,
		gm.size.y * 0.5,
		(glas0 + glas1) * 0.5
	) - gm.get_center()

	w.modell_an(
		"gitterglas_" + seite,
		"lx_gitterglaswand",
		Transform3D(glasrot, gp),
		raum,
		_innenmaterial()
	)

	# Die Tuer gleitet vor der Glaswand auf der Gangseite.
	# Ihre lokale X-Achse zeigt fuer beide Suiten nach +Z.
	var rot: Basis = Basis(Vector3.UP, -PI * 0.5)
	var tm: AABB = w.gedrehtes_mass("lx_schiebetuer", rot)

	var tx: float = s * (GANG - 0.025 - tm.size.x * 0.5)
	var tz: float = (tuer0 + tuer1) * 0.5

	var ziel: AABB = Neubau.kasten(
		Vector3(tx, tm.size.y * 0.5, tz),
		tm.size
	)

	var xf: Transform3D = Transform3D(
		rot,
		ziel.get_center() - tm.get_center()
	)

	var tuer: AABB = w.modell_an(
		"schiebetuer_" + seite,
		"lx_schiebetuer",
		xf,
		"gang",
		_weiss()
	)

	var weg: float = tuer_mass.size.x * 0.98
	var schiene0: float = tuer.position.z - 0.030
	var schiene1: float = tuer.end.z + weg + 0.030

	# Die Laufschiene reicht vom Blatt bis zur Trennwand.
	var schiene: AABB = Neubau.grenzen(
		Vector3(
			s * (GANG - tm.size.x - 0.06),
			tuer.end.y,
			schiene0
		),
		Vector3(
			s * GANG,
			tuer.end.y + 0.105,
			schiene1
		)
	)

	w.block(
		"laufschiene_" + seite,
		schiene,
		SILBER,
		"gang",
		0.008,
		false,
		"",
		_metall()
	)

	var offen: AABB = tuer
	offen.position.z += weg
	var fahrt: AABB = tuer.merge(offen)

	w.freiraum(
		"tuerfahrt_" + seite,
		fahrt.grow(-0.005),
		"schiebetuer_" + seite
	)

	var durchgang: AABB = Neubau.grenzen(
		Vector3(s * GANG, 0.0, tuer0),
		Vector3(s * (GANG + GLASWAND), tuer_mass.size.y, tuer1)
	)

	_zelle("tuer_" + raum, durchgang, "tuer")

	var tueren: Array = w.plan.d.tueren
	tueren.push_back([
		durchgang.position.x,
		durchgang.position.y,
		-durchgang.end.z,
		durchgang.end.x,
		durchgang.end.y,
		-durchgang.position.z
	])


func _laengswand(
	id: String,
	x: float,
	z0: float,
	z1: float,
	y0: float,
	y1: float
) -> void:
	var b: AABB = Neubau.kasten(
		Vector3(x, (y0 + y1) * 0.5, (z0 + z1) * 0.5),
		Vector3(GLASWAND, y1 - y0, z1 - z0)
	)

	w.block(
		id,
		b,
		ELFENBEIN,
		"gang",
		0.007,
		false,
		"",
		_innenmaterial()
	)


## --------------------------------------------------------------------
## Einstieg
## --------------------------------------------------------------------

func _einstieg() -> void:
	var aussen: float = HALB + Neubau.NB_WAND
	var z: float = (EINSTIEG_V + EINSTIEG_H) * 0.5

	# Die Schwelle wird auf die untere Rumpffacette gesetzt.
	var schwelle: AABB = Neubau.grenzen(
		Vector3(HALB, UNTEN, EINSTIEG_V),
		Vector3(aussen, 1.03, EINSTIEG_H)
	)

	w.block(
		"einstieg_schwelle",
		schwelle,
		SILBER,
		"#haut",
		0.012,
		false,
		"",
		_metall()
	)

	# Zwei Lager unter dem hinteren Ende der Rampe.
	var lager_h: float = 0.11
	var lager_l: float = 0.38
	var rampenmass: AABB = w.mass("lx_einstiegsrampe")

	for s: float in [-1.0, 1.0]:
		var lager: AABB = Neubau.kasten(
			Vector3(
				aussen + lager_l * 0.5,
				UNTEN + lager_h * 0.5,
				z + s * (rampenmass.size.x * 0.5 - 0.13)
			),
			Vector3(lager_l, lager_h, 0.16)
		)

		w.block(
			"rampenlager_" + ("v" if s < 0.0 else "h"),
			lager,
			GRAPHIT,
			"#haut",
			0.008,
			false,
			"",
			_metall()
		)

	var rot: Basis = Neubau.quer(Vector3.RIGHT)
	var rm: AABB = w.gedrehtes_mass("lx_einstiegsrampe", rot)

	var ziel: AABB = Neubau.kasten(
		Vector3(
			aussen + rm.size.x * 0.5,
			UNTEN + lager_h + rm.size.y * 0.5,
			z
		),
		rm.size
	)

	w.modell_an(
		"rampe",
		"lx_einstiegsrampe",
		Transform3D(rot, ziel.get_center() - rm.get_center()),
		"#haut",
		_weiss()
	)

	# Innere Stufen bleiben vollstaendig innerhalb des
	# senkrechten Teils der Bordwand.
	var x0: float = HALB - 0.53

	var podium: AABB = Neubau.grenzen(
		Vector3(x0, UNTEN, EINSTIEG_V + 0.10),
		Vector3(HALB, 1.03, EINSTIEG_H - 0.10)
	)

	w.block(
		"einstieg_podium",
		podium,
		ELFENBEIN,
		"salon",
		0.018,
		false,
		"",
		_innenmaterial()
	)

	var stufe: AABB = Neubau.grenzen(
		Vector3(HALB - 1.04, UNTEN, EINSTIEG_V + 0.10),
		Vector3(x0, 0.79, EINSTIEG_H - 0.10)
	)

	w.block(
		"einstieg_stufe",
		stufe,
		HOLZ,
		"salon",
		0.014,
		false,
		"",
		_innenmaterial()
	)

	# Stuetzen enden am Fussboden vor der schraegen Bordwand.
	var innen_x: float = HALB - 1.06

	var sockel: AABB = Neubau.grenzen(
		Vector3(innen_x - 0.24, 0.0, EINSTIEG_V + 0.10),
		Vector3(innen_x, 0.79, EINSTIEG_H - 0.10)
	)

	w.block(
		"einstieg_sockel",
		sockel,
		ELFENBEIN,
		"salon",
		0.012,
		false,
		"",
		_innenmaterial()
	)

	var tritt: AABB = Neubau.anschluss(
		sockel,
		Vector3.LEFT,
		Vector3(0.40, 0.40, sockel.size.z),
		Vector3(0.0, -0.195, 0.0)
	)

	w.block(
		"einstieg_tritt",
		tritt,
		HOLZ,
		"salon",
		0.014,
		false,
		"",
		_innenmaterial()
	)


## --------------------------------------------------------------------
## Einrichtung
## --------------------------------------------------------------------

func _boden(
	id: String,
	modell: String,
	raum: String,
	x: float,
	z: float,
	winkel: float = 0.0
) -> AABB:
	var rot: Basis = Basis(Vector3.UP, deg_to_rad(winkel))
	var m: AABB = w.gedrehtes_mass(modell, rot)

	var ort: Vector3 = Vector3(
		x - m.get_center().x,
		-m.position.y,
		z - m.get_center().z
	)

	return w.modell_an(
		id,
		modell,
		Transform3D(rot, ort),
		raum,
		_innenmaterial()
	)


func _fahrstand() -> void:
	# Die vordere Unterkante liegt einen Viertelmeter hinter
	# dem Schnitt der geneigten Scheibe mit dem Fussboden.
	var pultmass: Vector3 = w.mass("lx_cockpitpult_breit").size
	var pult_z: float = bugring.ebene(1.10) + 0.30 + pultmass.z * 0.5

	var pult: AABB = _boden(
		"fahrpult",
		"lx_cockpitpult_breit",
		"cockpit",
		0.0,
		pult_z,
		180.0
	)

	var sitz: Vector3 = w.mass("lx_pilotensitz_luxus").size
	var z: float = pult.end.z + 0.33 + sitz.z * 0.5

	for s: float in [-1.0, 1.0]:
		var x: float = s * pult.size.x * 0.245

		_boden(
			"fahrersitz_" + ("bb" if s < 0.0 else "sb"),
			"lx_pilotensitz_luxus",
			"cockpit",
			x,
			z
		)

	# Hinter den Piloten bleibt ein breiter Verteilerraum.
	_boden(
		"navigation",
		"f_rechner",
		"cockpit",
		-2.45,
		-8.72,
		90.0
	)

	_boden(
		"cockpit_pflanzen",
		"lx_pflanzkasten",
		"cockpit",
		2.34,
		-8.55,
		-90.0
	)

	# Niedrige Ablage zwischen Fahrstand und Salon.
	var ablage: AABB = Neubau.kasten(
		Vector3(-2.75, 0.32, -7.24),
		Vector3(1.65, 0.64, 0.58)
	)

	w.block(
		"navigation_ablage",
		ablage,
		ELFENBEIN,
		"cockpit",
		0.027,
		false,
		"",
		_innenmaterial()
	)

	w.modell(
		"fernglas",
		"h_fernglas",
		ablage,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(0.28, 0.0, 0.0),
		"cockpit"
	)


func _salon() -> void:
	# Kueche an der vorderen Backbordseite.
	# Die Einbautiefe folgt dem schmalsten Querschnitt am Boden.
	var kueche_mass: AABB = w.gedrehtes_mass(
		"lx_kuechenzeile_lux",
		Basis(Vector3.UP, -PI * 0.5)
	)

	var bodenrand: float = HALB - 1.06

	var kueche: AABB = _boden(
		"kueche",
		"lx_kuechenzeile_lux",
		"salon",
		-bodenrand + kueche_mass.size.x * 0.5 + 0.12,
		SALON_V + 0.50 + kueche_mass.size.z * 0.5,
		-90.0
	)

	# Essbereich und Sitzgruppe sind seitlich versetzt.
	# Der Mittelgang bleibt frei.
	var sofa_mass: AABB = w.gedrehtes_mass(
		"lx_sofa_salon",
		Basis(Vector3.UP, -PI * 0.5)
	)

	var sofa: AABB = _boden(
		"sofa_bb",
		"lx_sofa_salon",
		"salon",
		-bodenrand + sofa_mass.size.x * 0.5 + 0.18,
		kueche.end.z + 0.74 + sofa_mass.size.z * 0.5,
		-90.0
	)

	var tisch: AABB = _boden(
		"salontisch",
		"lx_tisch_rund",
		"salon",
		sofa.end.x + 0.58 + 0.50,
		sofa.get_center().z
	)

	w.modell(
		"schach",
		"h_schachbrett",
		tisch,
		Vector3.UP,
		Basis(Vector3.UP, 0.20),
		Vector3.ZERO,
		"salon"
	)

	var sofa2: AABB = _boden(
		"sofa_sb",
		"lx_sofa_salon",
		"salon",
		2.18,
		SALON_V + 1.15,
		180.0
	)

	var tisch2: AABB = _boden(
		"lesetisch",
		"lx_tisch_rund",
		"salon",
		sofa2.get_center().x,
		sofa2.end.z + 0.48 + 0.50
	)

	_leseablage(tisch2)
	_bar(kueche)
	_salonteppich()
	_pflanzmoebel()


func _leseablage(tisch: AABB) -> void:
	var rot: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var buch: AABB = w.gedrehtes_mass("h_buch_technik", rot)
	var mitte: Vector3 = tisch.get_center()
	var breite: float = buch.size.x + 0.075
	var laenge: float = buch.size.z + 0.075

	var feld: Rect2 = Rect2(
		mitte.x - breite * 0.5,
		mitte.z - laenge * 0.5,
		breite, laenge
	)

	var y: float = w.modellauflage("lesetisch", feld)
	if not is_finite(y):
		return

	var tablette: AABB = Neubau.kasten(
		Vector3(mitte.x, y + 0.014, mitte.z),
		Vector3(breite, 0.028, laenge)
	)

	w.block(
		"buchablage",
		tablette,
		HOLZ_DUNKEL,
		"salon",
		0.006,
		false,
		"",
		_innenmaterial()
	)

	var n: Node3D = w.bauteil("buchablage")
	n.set_meta("nb_auflage_id", "lesetisch")
	n.set_meta("nb_auflage_y", y)

	w.modell(
		"lesebuch",
		"h_buch_technik",
		tablette,
		Vector3.UP,
		rot,
		Vector3.ZERO,
		"salon",
		0.0,
		_innenmaterial()
	)


func _bar(kueche: AABB) -> void:
	# Halbhohe Trennung zwischen Kueche und Sitzgruppe.
	var x0: float = kueche.end.x + 0.12
	var x1: float = -1.50
	var z1: float = kueche.end.z - 0.10
	var z0: float = z1 - 0.68

	var sockel: AABB = Neubau.grenzen(
		Vector3(x0 + 0.10, 0.0, z0 + 0.075),
		Vector3(x1 - 0.10, 0.12, z1 - 0.075)
	)

	w.block(
		"bar_sockel", sockel,
		GRAPHIT, "salon", 0.012,
		false, "", _metall()
	)

	var korpus: AABB = Neubau.grenzen(
		Vector3(x0 + 0.045, sockel.end.y, z0 + 0.035),
		Vector3(x1 - 0.045, 0.91, z1 - 0.035)
	)

	w.block(
		"bar_korpus", korpus,
		HOLZ_DUNKEL, "salon", 0.019,
		false, "", _innenmaterial()
	)

	var saum: AABB = Neubau.anschluss(
		korpus, Vector3.UP,
		Vector3(korpus.size.x, 0.024, korpus.size.z)
	)
	w.block(
		"bar_messing", saum,
		GOLD, "salon", 0.005,
		false, "", _metall()
	)

	var platte: AABB = Neubau.grenzen(
		Vector3(x0, saum.end.y, z0),
		Vector3(x1, saum.end.y + 0.070, z1)
	)
	w.block(
		"bar_platte", platte,
		HOLZ_HELL, "salon", 0.021,
		false, "", _innenmaterial()
	)

	w.modell(
		"bar_thermoskanne",
		"h_thermoskanne",
		platte,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(-platte.size.x * 0.25, 0, 0),
		"salon", 0.0, _innenmaterial()
	)

	w.modell(
		"bar_kochbuch",
		"h_kochbuch",
		platte,
		Vector3.UP,
		Basis(Vector3.RIGHT, PI * 0.5),
		Vector3(platte.size.x * 0.22, 0, 0),
		"salon", 0.0, _innenmaterial()
	)


func _salonteppich() -> void:
	var x: float = 0.74
	var z0: float = SALON_V + 0.52
	var z1: float = SALON_H - 0.36

	var b: AABB = Neubau.grenzen(
		Vector3(-x, 0, z0),
		Vector3(x, 0.018, z1)
	)

	var k: MeshKit = MeshKit.new()
	k.mat(TEPPICH, 0.0, 0.94)
	k.box(b.size, 0.004)

	w.netzteil(
		"salon_teppich",
		k, b.get_center(), Basis.IDENTITY,
		"salon", _innenmaterial()
	)

	for s: float in [-1.0, 1.0]:
		var rand: AABB = Neubau.grenzen(
			Vector3(s * x, 0.0, z0),
			Vector3(s * (x + 0.026), b.end.y, z1)
		)

		w.block(
			"salon_teppichrand_" + ("bb" if s < 0.0 else "sb"),
			rand, GOLD, "salon", 0.003,
			false, "", _metall()
		)


func _pflanzmoebel() -> void:
	var x: float = 2.18
	var z: float = SALON_H - 0.54
	var pflanze: AABB = w.mass("lx_pflanzkasten")

	var fuss: AABB = Neubau.kasten(
		Vector3(x, 0.055, z),
		Vector3(pflanze.size.x + 0.38, 0.11, pflanze.size.z + 0.12)
	)

	w.block(
		"pflanzbank_fuss", fuss,
		GRAPHIT, "salon", 0.012,
		false, "", _metall()
	)

	var bank: AABB = Neubau.anschluss(
		fuss,
		Vector3.UP,
		Vector3(fuss.size.x + 0.12, 0.32, fuss.size.z + 0.08)
	)

	w.block(
		"pflanzbank_korpus", bank,
		HOLZ, "salon", 0.022,
		false, "", _innenmaterial()
	)

	var rand: AABB = Neubau.anschluss(
		bank,
		Vector3.UP,
		Vector3(bank.size.x, 0.025, bank.size.z)
	)

	w.block(
		"pflanzbank_messing", rand,
		GOLD, "salon", 0.005,
		false, "", _metall()
	)

	w.modell(
		"salon_pflanzen",
		"lx_pflanzkasten",
		rand,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3.ZERO,
		"salon", 0.0, _innenmaterial()
	)


func _schlafzimmer(
	s: float,
	b: AABB,
	raum: String
) -> void:
	var seite: String = "bb" if s < 0.0 else "sb"
	var innen_x: float = GANG + GLASWAND
	var aussen_x: float = HALB - 1.06
	var mitte_x: float = s * (innen_x + aussen_x) * 0.5

	var bett_mass: AABB = w.mass("lx_bett_doppel")
	var bett_z: float = b.end.z - bett_mass.size.z * 0.5 - 0.10

	var bett: AABB = _boden(
		"bett_" + seite,
		"lx_bett_doppel",
		raum,
		mitte_x,
		bett_z
	)

	var schrank_mass: AABB = w.mass("lx_schrank_einbau")
	var schrank_x: float = s * (
		aussen_x - schrank_mass.size.x * 0.5 - 0.12
	)
	var schrank_z: float = b.position.z + schrank_mass.size.z * 0.5 + 0.10

	_boden(
		"kleiderschrank_" + seite,
		"lx_schrank_einbau",
		raum,
		schrank_x,
		schrank_z,
		180.0
	)

	var pflanzen_mass: AABB = w.gedrehtes_mass(
		"lx_pflanzkasten",
		Basis(Vector3.UP, PI * 0.5)
	)

	_boden(
		"pflanzen_" + seite,
		"lx_pflanzkasten",
		raum,
		s * (aussen_x - pflanzen_mass.size.x * 0.5 - 0.10),
		bett.position.z - pflanzen_mass.size.z * 0.5 - 0.36,
		90.0 * s
	)

	var nachttisch_x: float = mitte_x - s * (
		bett.size.x * 0.5 + 0.25 + 0.06
	)

	var beistell: AABB = Neubau.kasten(
		Vector3(nachttisch_x, 0.245, bett.end.z - 0.38),
		Vector3(0.50, 0.49, 0.52)
	)

	w.block(
		"nachttisch_" + seite,
		beistell,
		HOLZ,
		raum,
		0.020,
		false,
		"",
		_innenmaterial()
	)

	var ding: String = "h_spieluhr" if s < 0.0 else "h_radio"

	w.modell(
		"persoenlich_" + seite,
		ding,
		beistell,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3.ZERO,
		raum
	)


## --------------------------------------------------------------------
## Bad und Stromversorgung
## --------------------------------------------------------------------

func _versorgung() -> void:
	var bad_mass: AABB = w.mass("lx_bad_modul")
	var bad_z: float = HECK - bad_mass.size.z * 0.5 - 0.14

	_boden(
		"bad",
		"lx_bad_modul",
		"maschine",
		1.94,
		bad_z
	)

	var am: AABB = w.mass("f_akkubank")
	var hm: AABB = w.mass("halterung")
	var dist: float = hm.size.z - Neubau.NB_BISS * 2.0

	var position: Vector3 = Vector3(
		-1.38,
		1.47,
		HECK - dist - am.end.z
	)

	var ecken: Array = []

	for sign_: float in [-1.0, 1.0]:
		ecken.push_back(Vector3(
			0.0,
			sign_ * (am.size.y * 0.5 - 0.22),
			am.end.z + hm.size.z * 0.5 - Neubau.NB_BISS
		))

	akku = w.modul_an(
		"akku",
		"f_akkubank",
		"Aurelia Bordakkumulator",
		620.0,
		620,
		Transform3D(Basis.IDENTITY, position),
		ecken,
		"maschine",
		"Versorgt Innenraeume, Navigation und die beiden Turbinen."
	)

	var rueck: AABB = Neubau.grenzen(
		Vector3(-HECKBREITE, 0.0, HECK),
		Vector3(HECKBREITE, H, HECK + 0.36)
	)

	var vm: AABB = w.mass("f_verteiler")

	verteiler = w.modell(
		"verteiler",
		"f_verteiler",
		rueck,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(
			akku.end.x + 0.22 + vm.size.x * 0.5,
			akku.get_center().y - rueck.get_center().y,
			0.0
		),
		"maschine",
		0.0,
		_innenmaterial()
	)

	var luefter: AABB = w.mass("lx_st_lebenserhaltung_schrank")

	_boden(
		"lebenserhaltung",
		"lx_st_lebenserhaltung_schrank",
		"maschine",
		-2.62,
		SUITE_H + 0.25 + luefter.size.z * 0.5,
		180.0
	)

	# Die Hauptsicherung verbindet beide Gehaeuse direkt.
	var y: float = verteiler.get_center().y
	var z: float = verteiler.get_center().z

	w.stromschiene(
		"hauptsicherung",
		"akku_plus",
		"verteiler_ein",
		Vector3(akku.end.x, y, z),
		Vector3(verteiler.position.x, y, z),
		Vector3(0.0, 0.065, 0.065),
		"maschine"
	)

	w.kabelkanal(
		"technikkanal",
		"maschine",
		Vector3(verteiler.get_center().x, verteiler.end.y, HECK),
		Vector3(verteiler.get_center().x, H, HECK),
		Vector3.FORWARD,
		ADERN
	)


## --------------------------------------------------------------------
## Fluegel, Leitwerk, Antenne und externer Tank
## --------------------------------------------------------------------

func _aussen() -> void:
	var draussen_unten: float = -Neubau.NB_WAND
	var draussen_oben: float = H + Neubau.NB_WAND

	var fl_scale: Vector3 = Vector3(1.32, 1.0, 1.0)
	var fl_mass: AABB = w.gedrehtes_mass(
		"lx_fluegel_breit",
		Basis.IDENTITY,
		fl_scale
	)

	var fl_z: float = 3.25

	# Der Fluegel laeuft in einem Stueck unter dem Rumpf durch.
	# Sein Mittelteil sitzt auf einem eigenen durchgehenden Sattel.
	var sattel: AABB = Neubau.kasten(
		Vector3(0.0, draussen_unten - 0.10, fl_z),
		Vector3(3.40, 0.20, fl_mass.size.z - 0.42)
	)

	w.block(
		"fluegelsattel",
		sattel,
		PERL,
		"#haut",
		0.035,
		false,
		"",
		_weiss()
	)

	fluegel = w.modell(
		"fluegel",
		"lx_fluegel_breit",
		sattel,
		Vector3.DOWN,
		Basis.IDENTITY,
		Vector3.ZERO,
		"#haut",
		0.0,
		_weiss(),
		fl_scale
	)

	# Die Flossen stehen auf den ebenen hinteren Dachfeldern.
	var fm: AABB = w.mass("lx_heckflosse")
	var flossen_z: float = SUITE_H - fm.size.z * 0.5 - 0.24
	var flossen_x: float = HALB - 1.18 - 0.72

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"

		var fuss: AABB = Neubau.kasten(
			Vector3(s * flossen_x, draussen_oben + 0.06, flossen_z),
			Vector3(0.50, 0.12, fm.size.z + 0.12)
		)

		w.block(
			"flossenfuss_" + seite,
			fuss,
			SILBER,
			"#haut",
			0.025,
			false,
			"",
			_metall()
		)

		w.modell(
			"leitwerk_" + seite,
			"lx_heckflosse",
			fuss,
			Vector3.UP,
			Basis.IDENTITY,
			Vector3.ZERO,
			"#haut",
			0.0,
			_weiss()
		)

	# Der Antennenfuss verwendet den unteren Modellrand.
	# Das Modell hat seinen Ursprung in halber Hoehe.
	var antenne: AABB = w.mass("lx_antenne_gross")
	var antennen_z: float = 5.92

	var podest: AABB = Neubau.kasten(
		Vector3(0.0, draussen_oben + 0.12, antennen_z),
		Vector3(
			antenne.size.x * 0.82,
			0.24,
			antenne.size.z + 0.10
		)
	)

	w.block(
		"antennenpodest",
		podest,
		PERL,
		"#haut",
		0.045,
		false,
		"",
		_weiss()
	)

	w.modell(
		"antenne",
		"lx_antenne_gross",
		podest,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3.ZERO,
		"#haut",
		0.0,
		_weiss()
	)

	_aussentank()
	_positionslichter()


func _aussentank() -> void:
	var tm: AABB = w.mass("lx_zusatztank_extern")
	var z: float = SALON_V + 0.56 + tm.size.z * 0.5

	tank = w.tank_unter_deck(
		"aussentank",
		"lx_zusatztank_extern",
		"Aurelia Reservetank",
		890.0,
		740,
		0.0,
		z,
		-Neubau.NB_WAND,
		0.18,
		1.08,
		SILBER,
		"Abnehmbarer Reservetank fuer Langstreckenfluege."
	)


func _positionslichter() -> void:
	var dach: float = H + Neubau.NB_WAND
	var x: float = HALB - 1.18 + Neubau.NB_WAND - 0.23
	var z: float = (SALON_V - 5.92) * 0.5

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"
		var farbe: Color = ROT if s < 0.0 else GRUEN

		var fuss: AABB = Neubau.kasten(
			Vector3(s * x, dach + 0.025, z),
			Vector3(0.17, 0.050, 0.30)
		)

		w.block(
			"position_fuss_" + seite,
			fuss, GRAPHIT, "#haut", 0.008,
			false, "", _metall()
		)

		var k: MeshKit = MeshKit.new()
		k.mat(farbe, 0.05, 0.18, 2.3)
		k.box(Vector3(0.128, 0.066, 0.255), 0.018)

		var id: String = "position_licht_" + seite
		var mat: ShaderMaterial = w.glattmaterial(
			1.0, 0.0, 0.0
		).duplicate() as ShaderMaterial

		var b: AABB = w.netzteil(
			id, k,
			Vector3(s * x, fuss.end.y + 0.033, z),
			Basis.IDENTITY, "#haut", mat
		)

		var n: Node3D = w.bauteil(id)
		w.dinge["technik|" + id] = n

		var o: OmniLight3D = OmniLight3D.new()
		o.position = Neubau.flaeche(b, Vector3.UP) + Vector3.UP * 0.055
		o.light_color = farbe
		o.light_energy = 0.29
		o.light_specular = 0.25
		o.omni_range = 1.10
		o.set_meta("raum", "#haut")
		o.set_meta("e", o.light_energy)
		w.add_child(o)
		n.set_meta("licht", o)

		if not w._lampen.has(id):
			w._lampen[id] = []

		w._lampen[id].push_back([o, mat, false])
		lichtkreise[id] = id


## --------------------------------------------------------------------
## Beleuchtung
## --------------------------------------------------------------------

func _leuchte(
	id: String,
	raum: String,
	b: AABB,
	x: float,
	z: float,
	s: Neubau.Baustil
) -> void:
	var laenge: float = 2.05

	if raum == "salon":
		laenge = 2.55
	elif raum == "gang":
		laenge = 4.35
	elif raum.begins_with("suite_"):
		laenge = 3.85
	elif raum == "maschine":
		laenge = 1.62

	# Das Ende des Profils bleibt innerhalb des zugeordneten Raums.
	var platz: float = 2.0 * minf(z - b.position.z, b.end.z - z)
	laenge = minf(laenge, platz - 0.12)

	w.lichtband(
		id, raum, b.end.y,
		x, z, laenge, s
	)

	if not lichtkreise.has(raum):
		lichtkreise[raum] = id


func _beleuchtung() -> void:
	_leuchte("licht_cockpit", "cockpit", cockpit, 0.0, -11.18, lux)
	_leuchte("licht_navigation", "cockpit", cockpit, 0.0, -8.32, lux)

	_leuchte("licht_salon", "salon", salon, -2.35, -4.35, lux)
	_leuchte("licht_salon_bb", "salon", salon, -2.26, -0.48, lux)
	_leuchte("licht_salon_sb", "salon", salon, 2.12, -3.72, lux)
	_leuchte("licht_einstieg", "salon", salon, 2.24, 0.77, lux)

	_leuchte("licht_gang", "gang", gang, 0.0, 5.62, lux)

	_leuchte("licht_suite_bb", "suite_bb", suite_bb, -2.70, 5.55, lux)
	_leuchte("licht_suite_sb", "suite_sb", suite_sb, 2.70, 5.55, lux)

	_leuchte("licht_maschine", "maschine", maschine, 0.0, 9.58, technik)


## --------------------------------------------------------------------
## Bordsysteme
## --------------------------------------------------------------------

func _bordnetz() -> void:
	w.geraet({
		"n": "akku",
		"t": "Bordakkumulator",
		"ist": "akku",
		"gibt": {"strom": "akku_plus"}
	})

	w.geraet({
		"n": "verteiler",
		"t": "Hauptverteiler",
		"steht": "verteiler",
		"braucht": {"strom": "verteiler_ein"},
		"gibt": {"strom": "bord"}
	})

	for raum: String in lichtkreise:
		w.geraet({
			"n": "beleuchtung_" + raum,
			"t": "Beleuchtung " + raum.capitalize(),
			"steht": lichtkreise[raum],
			"braucht": {"strom": "bord"},
			"licht": [raum]
		})

	w.geraet({
		"n": "rechner",
		"t": "Navigationsrechner",
		"steht": "navigation",
		"braucht": {"strom": "bord"}
	})

	w.geraet({
		"n": "kurs",
		"t": "Fahrstand",
		"steht": "fahrpult",
		"braucht": {"strom": "bord"}
	})

	w.geraet({
		"n": "sensorik",
		"t": "Fernsensoren",
		"steht": "sensor",
		"braucht": {"strom": "bord"}
	})

	w.geraet({
		"n": "funk",
		"t": "Langstreckenfunk",
		"steht": "antenne",
		"braucht": {"strom": "bord"}
	})

	w.geraet({
		"n": "leben",
		"t": "Lebenserhaltung",
		"steht": "lebenserhaltung",
		"braucht": {"strom": "bord"}
	})

	w.geraet({
		"n": "sprung",
		"t": "Sprungantrieb",
		"steht": "sprungring",
		"braucht": {"strom": "bord"}
	})

	for seite: String in ["bb", "sb"]:
		w.geraet({
			"n": "triebwerk_" + seite,
			"t": "Turbine " + ("Backbord" if seite == "bb" else "Steuerbord"),
			"steht": "turbine_" + seite,
			"braucht": {"strom": "bord"}
		})


## --------------------------------------------------------------------
## Kontrollvolumen
## --------------------------------------------------------------------

func _kontrolle() -> void:
	w.freiraum(
		"spielerstart",
		Neubau.kasten(w.start, Vector3.ONE * 0.80)
	)

	w.freiraum(
		"mittelgang",
		Neubau.grenzen(
			Vector3(-0.60, 0.30, SALON_H),
			Vector3(0.60, 2.05, SUITE_H)
		)
	)

	w.freiraum(
		"zugang_fahrstand",
		Neubau.grenzen(
			Vector3(-0.60, 0.25, -10.80),
			Vector3(0.60, 2.05, SALON_H)
		)
	)

	w.freiraum(
		"einstieg_licht",
		Neubau.grenzen(
			Vector3(HALB, 1.055, EINSTIEG_V + 0.08),
			Vector3(HALB + Neubau.NB_WAND, OBEN - 0.025, EINSTIEG_H - 0.08)
		)
	)

	print(
		"Aurelia | %d Stationen | Frontneigung %.2f Grad"
		% [ringe.size(), rad_to_deg(atan(BUGRAKE))]
	)

	print(
		"Aurelia | Einstieg %.3f x %.3f m | Gang %.3f m"
		% [
			einstieg.size.z,
			einstieg.size.y,
			GANG * 2.0 - 0.45
		]
	)


## --------------------------------------------------------------------
## Anzeigenamen fuer geborgene und abgeschnittene Teile
## --------------------------------------------------------------------

static func namen() -> Dictionary:
	return {
		"rumpf_": "Rumpfplatte",
		"bug_panorama_": "Panoramascheibe",
		"bug_mittelpfosten": "Fenstersteg",
		"bug_pfosten_": "Bugspant",
		"bug_unterboden": "Bugunterboden",
		"bug_kinn": "Bugverkleidung",
		"bug_sims": "Fensterbrüstung",
		"bug_stirnband": "Stirnverkleidung",
		"bug_dachabschluss": "Dachabschluss",
		"heckabschluss_": "Heckverkleidung",
		"heck_schubholm": "Schubträger",
		"schott_": "Raumschott",
		"wand_": "Trennwand",
		"tuersturz_": "Türsturz",
		"glassturz_": "Glaswandträger",
		"laufschiene_": "Türschiene",
		"lx_schiebetuer": "Elektrische Schiebetür",
		"lx_gitterglaswand": "Gitterglaswand",
		"einstieg_schwelle": "Lukenschwelle",
		"einstieg_podium": "Einstiegspodest",
		"einstieg_stufe": "Einstiegsstufe",
		"einstieg_sockel": "Treppensockel",
		"einstieg_tritt": "Trittstufe",
		"rampenlager_": "Rampenlager",
		"lx_einstiegsrampe": "Einstiegsrampe",
		"lx_cockpitpult_breit": "Luxussteuerpult",
		"lx_pilotensitz_luxus": "Pilotensessel",
		"lx_kuechenzeile_lux": "Küchenzeile",
		"lx_sofa_salon": "Salonsofa",
		"lx_tisch_rund": "Salontisch",
		"lx_pflanzkasten": "Pflanzkasten",
		"lx_bett_doppel": "Doppelbett",
		"lx_schrank_einbau": "Einbauschrank",
		"lx_bad_modul": "Sanitärmodul",
		"lx_st_lebenserhaltung_schrank": "Lebenserhaltung",
		"nachttisch_": "Nachttisch",
		"navigation_ablage": "Navigationsablage",
		"f_rechner": "Navigationsrechner",
		"f_deckenlampe": "Deckenleuchte",
		"f_akkubank": "Bordakkumulator",
		"f_verteiler": "Stromverteiler",
		"leitung_strom": "Stromschiene",
		"technikkanal_": "Leitungskanal",
		"fluegelsattel": "Flügelsattel",
		"lx_fluegel_breit": "Tragflügel",
		"flossenfuss_": "Leitwerkslager",
		"lx_heckflosse": "Heckflosse",
		"lx_turbine_flach": "Flachturbine",
		"turbinenlager_": "Turbinenlager",
		"lx_ftl_ring": "Sprungring",
		"sprunganker": "Sprunganker",
		"lx_antenne_gross": "Parabolantenne",
		"antennenpodest": "Antennenpodest",
		"lx_sensorleiste": "Sensorleiste",
		"lx_scheinwerferarray": "Scheinwerferleiste",
		"lx_zusatztank_extern": "Reservetank",
		"tankkonsole_": "Tankhalterung",
		"aussentank_konsole_": "Tankkonsole",
		"gondel_bett_": "Turbinenbett",
		"gondel_holm_": "Gondelholm",
		"gondel_haube_": "Turbinenhaube",
		"gondel_wange_": "Gondelverkleidung",
		"gondel_zierleiste_": "Messingleiste",
		"position_fuss_": "Leuchtensockel",
		"position_licht_": "Positionsleuchte",
		"licht_": "Deckenlichtband",
		"buchablage": "Buchablage",
		"salon_teppichrand_": "Teppicheinfassung",
		"salon_teppich": "Salonteppich",
		"pflanzbank_fuss": "Pflanzbanksockel",
		"pflanzbank_korpus": "Pflanzbank",
		"pflanzbank_messing": "Messingabschluss",
		"bar_sockel": "Barsockel",
		"bar_korpus": "Barschrank",
		"bar_messing": "Messingabschluss",
		"bar_platte": "Bartresen",
		"h_thermoskanne": "Thermoskanne",
		"h_kochbuch": "Kochbuch",
		"h_fernglas": "Fernglas",
		"h_schachbrett": "Schachbrett",
		"h_buch_technik": "Technikbuch",
		"h_spieluhr": "Spieluhr",
		"h_radio": "Radio",
		"scheibe": "Sicherheitsglas"
	}

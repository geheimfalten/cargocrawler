extends RefCounted

## AURELIA
## Zivile Langstreckenyacht mit zwei Schlafsuiten.
## Doppelsteuerstand mit tiefen Instrumententrägern, Seitenkonsolen,
## Mittelpedestal, mechanischen Steuerorganen und verglastem Bug.
##
## Bezugshöhe Y = 0 ist die fertige Fußbodenoberfläche.
## Bug nach -Z, Steuerbord nach +X.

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
const TAILLE: float = 4.92
const HECKBREITE: float = 5.12
const TRENNWAND: float = 0.18
const GANG: float = 0.96
const GLASWAND: float = 0.15

const EINSTIEG_V: float = -1.35
const EINSTIEG_H: float = 0.35

# Außenlackierung

const PORZELLAN: Color = Color("e6e5df")
const ELFENBEIN: Color = Color("e8e3d6")
const PERL: Color = Color("c9c8c0")
const SILBER: Color = Color("aab5b9")
const GRAPHIT: Color = Color("203541")
const NACHT: Color = Color("162832")
const GOLD: Color = Color("b99b63")
const HOLZ: Color = Color("ae8762")
const HOLZ_DUNKEL: Color = Color("795239")
const HOLZ_HELL: Color = Color("caa77c")
const KIEL: Color = Color("87939a")
const ROT: Color = Color("ef6051")
const GRUEN: Color = Color("50e2ac")

const TITAN: Color = Color("657781")
const CHAMPAGNER: Color = Color("d7bf91")
const LICHTWARM: Color = Color("ffe6bc")
const LICHTKALT: Color = Color("a6e2df")

# Innenausbau

const INNEN_KALK: Color = Color("c8c4b8")
const INNEN_SAND: Color = Color("bcb7aa")
const INNEN_STEIN: Color = Color("aaaead")
const INNEN_TAUPE: Color = Color("aaa397")
const INNEN_NEBEL: Color = Color("b8bfbc")
const INNEN_DECKE: Color = Color("b7bab5")
const INNEN_BODEN: Color = Color("716e65")
const INNEN_BRONZE: Color = Color("9c835d")
const INNEN_SOCKEL: Color = Color("555e60")
const INNEN_FUGE: Color = Color("343f43")
const INNEN_KANAL: Color = Color("929b99")
const INNEN_RAHMEN: Color = Color("778382")
const INNEN_TRITT: Color = Color("817666")

const TECHNIK_BODEN: Color = Color("576468")
const TECHNIK_DECKE: Color = Color("96a3a4")
const TECHNIK_WAND: Color = Color("899899")

# Fahrstand

const CP_TUERKIS: Color = Color("487b79")
const CP_HELL: Color = Color("759c96")
const CP_DUNKEL: Color = Color("29494b")
const CP_GUSS: Color = Color("39484c")
const CP_GUMMI: Color = Color("1d2729")
const CP_ZIFFER: Color = Color("101c20")
const CP_SKALA: Color = Color("d6e5d7")
const CP_ZEIGER: Color = Color("f4d28a")
const CP_SIGNAL: Color = Color("e09a47")
const CP_ROT: Color = Color("bb5340")
const CP_GRUEN: Color = Color("77d7a1")
const CP_LEDER: Color = Color("46575a")
const CP_POLSTER: Color = Color("647575")
const CP_RAHMEN: Color = Color("53666a")

const CP_PILOT_X: float = 1.02
const CP_PULT_Z: float = -13.46
const CP_SITZ_Z: float = -11.75
const CP_DECKE: float = 2.42
const CP_DACH_V: float = -12.98
const CP_DACH_H: float = -8.02

const ADERN: Array[Color] = [
	Color("6b8794"),
	Color("ceb683"),
	Color("859499")
]

const SEITEN: Array[float] = [-1.0, 1.0]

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

var mat_aussen: Material
var mat_innen: Material
var mat_technik: Material
var mat_metall: Material
var mat_innenmetall: Material


func bauen(werft: Neubau) -> void:
	w = werft
	w.plan.d.titel = "Aurelia"

	ringe.clear()
	lichtkreise.clear()

	_stil()
	_stationieren()
	_raeume()
	_rumpf()
	_front()
	_heck()
	_schotten()
	_einstieg()

	_fahrstand()
	_versorgung()

	_aussen()
	_luftfuehrung()
	_beleuchtung()
	_bordnetz()
	_kontrolle()


# --------------------------------------------------------------------
# Materialgestaltung
# --------------------------------------------------------------------

func _stil() -> void:
	lux = Neubau.Baustil.new()

	lux.bleche = [
		PORZELLAN,
		Color("d6d7d2"),
		Color("e4e3dc"),
		Color("cecfc9"),
		Color("e7e5df"),
		Color("dcdcd5"),
		Color("e2e2da")
	]

	lux.innen = [
		INNEN_KALK,
		INNEN_SAND,
		INNEN_NEBEL,
		INNEN_STEIN,
		INNEN_TAUPE,
		Color("c1bdb1"),
		Color("b4b8b2")
	]

	lux.boden = INNEN_BODEN
	lux.decke = INNEN_DECKE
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

	lux.raster = Vector2(1.35, 1.12)
	lux.innenraster = Vector2(1.08, 0.94)
	lux.bodenraster = Vector2(0.68, 1.12)

	lux.spantbreite = 0.135
	lux.fase = 0.008
	lux.innenfase = 0.008
	lux.rost_jedes = 0
	lux.lack = false
	lux.tex_scale = 0.92
	lux.grime = 0.0
	lux.wear = 0.0
	lux.lichtenergie = 1.65
	lux.lichtweite = 6.35
	lux.muster = 2

	technik = Neubau.Baustil.new()

	technik.innen = [
		TECHNIK_WAND,
		Color("929f9e"),
		Color("849192"),
		Color("a0aaa6"),
		Color("77878a")
	]

	technik.boden = TECHNIK_BODEN
	technik.decke = TECHNIK_DECKE
	technik.licht = Color(0.91, 0.96, 1.0)
	technik.lichtenergie = 1.45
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
	technik.innenraster = Vector2(0.92, 0.86)
	technik.bodenraster = Vector2(0.72, 0.84)
	technik.innenfase = 0.009
	technik.muster = lux.muster

	w.stil = lux

	mat_aussen = w.glattmaterial(0.90, 0.005, 0.0)
	mat_metall = w.glattmaterial(0.90, 0.012, 0.0)

	mat_innen = w.glattmaterial(0.82, 0.064, 0.043)
	mat_technik = w.glattmaterial(0.77, 0.105, 0.078)
	mat_innenmetall = w.glattmaterial(0.84, 0.048, 0.056)


func _weiss() -> Material:
	return mat_aussen


func _innenmaterial() -> Material:
	return mat_innen


func _metall() -> Material:
	return mat_metall


func _innenbleche_ab(erster: int, maschinenbereich: bool) -> void:
	var material: Material = (
		mat_technik if maschinenbereich else mat_innen
	)

	for i: int in range(erster, w._nb_teile.size()):
		var e: Neubau.NbTeil = w._nb_teile[i]

		if not e.id.ends_with("_innen"):
			continue

		if e.node == null:
			continue

		for kind: Node in e.node.get_children():
			var mi: MeshInstance3D = kind as MeshInstance3D

			if mi != null:
				mi.material_override = material


# --------------------------------------------------------------------
# Grundformen
# --------------------------------------------------------------------

static func _seite(s: float) -> String:
	return "bb" if s < 0.0 else "sb"


static func _stoff(
	k: MeshKit,
	c: Color,
	e: float = 0.0
) -> void:
	if e > 0.0:
		k.mat(c, 0.06, 0.22, clampf(e, 0.0, 1.0))
	elif c in [
		GOLD, SILBER, TITAN, CHAMPAGNER,
		KIEL, INNEN_BRONZE, INNEN_RAHMEN
	]:
		k.mat(c, 0.81, 0.29)
	elif c in [HOLZ, HOLZ_DUNKEL, HOLZ_HELL]:
		k.mat(c, 0.04, 0.58)
	elif c in [INNEN_KANAL, INNEN_SOCKEL, CP_GUSS, CP_RAHMEN]:
		k.mat(c, 0.48, 0.51)
	elif c in [INNEN_FUGE, CP_GUMMI, CP_LEDER, CP_POLSTER]:
		k.mat(c, 0.07, 0.76)
	elif c in [CP_TUERKIS, CP_HELL, CP_DUNKEL]:
		k.mat(c, 0.25, 0.55)
	elif c == CP_ZIFFER:
		k.mat(c, 0.10, 0.31)
	else:
		k.mat(c, 0.26, 0.35)


static func _b(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.008,
	e: float = 0.0
) -> void:
	_stoff(k, c, e)
	k.push(p)
	k.box(m, fase)
	k.pop()


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 16,
	e: float = 0.0
) -> void:
	_stoff(k, c, e)
	k.push_dir(p, achse)
	k.cyl(r, h, n, minf(0.006, h * 0.12))
	k.pop()


func _teil(
	id: String,
	k: MeshKit,
	p: Vector3,
	raum: String = "#haut",
	basis: Basis = Basis.IDENTITY
) -> AABB:
	var material: Material = mat_aussen

	if raum == "maschine":
		material = mat_technik
	elif raum != "#haut":
		material = mat_innen

	return w.netzteil(id, k, p, basis, raum, material)


func _block(
	id: String,
	p: Vector3,
	m: Vector3,
	c: Color,
	raum: String = "#haut",
	fase: float = 0.012
) -> AABB:
	var material: Material = mat_aussen
	var metallisch: bool = c in [
		GOLD, SILBER, TITAN, KIEL,
		INNEN_BRONZE, INNEN_RAHMEN
	]

	if raum == "#haut":
		material = mat_metall if metallisch else mat_aussen
	elif raum == "maschine":
		material = mat_technik
	else:
		material = mat_innenmetall if metallisch else mat_innen

	return w.block(
		id, Neubau.kasten(p, m),
		c, raum, fase, false, "", material
	)


static func _rahmen(
	k: MeshKit,
	p: Vector3,
	breite: float,
	hoehe: float,
	rand: float,
	tiefe: float,
	radius: float,
	c: Color
) -> void:
	var aussen: PackedVector2Array = MeshKit.round_rect(
		breite, hoehe, radius, 4
	)

	var innen: PackedVector2Array = MeshKit.round_rect(
		breite - rand * 2.0,
		hoehe - rand * 2.0,
		maxf(0.006, radius - rand), 4
	)

	_stoff(k, c)
	k.push(p)
	k.frame(aussen, innen, tiefe)
	k.pop()


static func _aufbauform(
	k: MeshKit,
	unten: Vector2,
	oben: Vector2,
	hoehe: float,
	versatz: Vector2,
	c: Color
) -> void:
	var a: PackedVector2Array = MeshKit.round_rect(
		unten.x, unten.y,
		minf(unten.x, unten.y) * 0.19, 3
	)

	var b: PackedVector2Array = MeshKit.round_rect(
		oben.x, oben.y,
		minf(oben.x, oben.y) * 0.19, 3
	)

	_stoff(k, c)

	var mitte_a: Vector3 = Vector3.ZERO
	var mitte_b: Vector3 = Vector3(versatz.x, hoehe, versatz.y)

	for i: int in range(a.size()):
		var j: int = (i + 1) % a.size()
		var p: Vector3 = Vector3(a[i].x, 0, a[i].y)
		var q: Vector3 = Vector3(a[j].x, 0, a[j].y)
		var r: Vector3 = Vector3(b[j].x, 0, b[j].y) + mitte_b
		var t: Vector3 = Vector3(b[i].x, 0, b[i].y) + mitte_b

		var n: Vector3 = (t - p).cross(q - p).normalized()

		k.quad(
			k.vert(p, n, 1.0),
			k.vert(q, n, 1.0),
			k.vert(r, n, 1.0),
			k.vert(t, n, 1.0)
		)

		k.tri(
			k.vert(mitte_a, Vector3.DOWN),
			k.vert(p, Vector3.DOWN),
			k.vert(q, Vector3.DOWN)
		)

		k.tri(
			k.vert(mitte_b, Vector3.UP),
			k.vert(t, Vector3.UP),
			k.vert(r, Vector3.UP)
		)


func _breite_bei(z: float) -> float:
	if z <= BUG:
		return BUGBREITE

	for i: int in range(ringe.size() - 1):
		var a: Neubau.NbRing = ringe[i]
		var b: Neubau.NbRing = ringe[i + 1]

		if z <= b.z:
			return lerpf(
				a.breite,
				b.breite,
				(z - a.z) / (b.z - a.z)
			)

	return HECKBREITE


# --------------------------------------------------------------------
# Stationen und Räume
# --------------------------------------------------------------------

func _stationieren() -> void:
	bugring = Neubau.NbRing.new(BUG, BUGBREITE, H, BUGRAKE)
	heckring = Neubau.NbRing.new(HECK, HECKBREITE, H)

	ringe.push_back(bugring)

	var stationen: Array[Vector2] = [
		Vector2(BUG_ENDE, BUGBREITE),
		Vector2(-10.95, 3.69),
		Vector2(-9.85, 4.18),
		Vector2(-8.85, 4.63),
		Vector2(-8.05, 4.96),
		Vector2(-7.23, 5.26),
		Vector2(SALON_V, HALB),
		Vector2(-5.92, HALB),
		Vector2(-3.85, HALB),
		Vector2(EINSTIEG_V, HALB),
		Vector2(EINSTIEG_H, HALB),
		Vector2(2.08, HALB),
		Vector2(SALON_H, HALB),
		Vector2(2.68, HALB),
		Vector2(3.36, 5.30),
		Vector2(4.10, 5.12),
		Vector2(5.18, 4.98),
		Vector2(6.32, TAILLE),
		Vector2(7.36, TAILLE),
		Vector2(8.08, 4.96),
		Vector2(8.32, 5.00),
		Vector2(SUITE_H, 5.00),
		Vector2(9.25, 5.02),
		Vector2(10.05, 5.06),
		Vector2(10.95, 5.10)
	]

	for p: Vector2 in stationen:
		ringe.push_back(Neubau.NbRing.new(p.x, p.y, H))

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
		id, "",
		b.position.x, b.position.y, -b.end.z,
		b.end.x, b.end.y, -b.position.z,
		art
	])


func _raeume() -> void:
	cockpit = Neubau.grenzen(
		Vector3(-HALB, 0, BUG),
		Vector3(HALB, H, SALON_V)
	)

	salon = Neubau.grenzen(
		Vector3(-HALB, 0, SALON_V),
		Vector3(HALB, H, SALON_H)
	)

	gang = Neubau.grenzen(
		Vector3(-GANG, 0, SALON_H),
		Vector3(GANG, H, SUITE_H)
	)

	var vorne: float = SALON_H + TRENNWAND
	var hinten: float = SUITE_H - TRENNWAND
	var innen: float = GANG + GLASWAND

	suite_bb = Neubau.grenzen(
		Vector3(-HALB, 0, vorne),
		Vector3(-innen, H, hinten)
	)

	suite_sb = Neubau.grenzen(
		Vector3(innen, 0, vorne),
		Vector3(HALB, H, hinten)
	)

	maschine = Neubau.grenzen(
		Vector3(-HECKBREITE, 0, SUITE_H),
		Vector3(HECKBREITE, H, HECK)
	)

	_zelle("cockpit", cockpit, "luxus", Vector3.FORWARD)
	_zelle("salon", salon)
	_zelle("gang", gang)
	_zelle("suite_bb", suite_bb)
	_zelle("suite_sb", suite_sb)
	_zelle("maschine", maschine, "schacht")

	_sichtfenster("fenster_cockpit_bb", -1.0, BUG_ENDE, -8.05)
	_sichtfenster("fenster_cockpit_sb", 1.0, BUG_ENDE, -8.05)
	_sichtfenster("fenster_salon_bb", -1.0, -5.92, 2.08)
	_sichtfenster("fenster_salon_sb", 1.0, -5.92, EINSTIEG_V)
	_sichtfenster("fenster_salon_sb_h", 1.0, EINSTIEG_H, 2.08)
	_sichtfenster("fenster_suite_bb", -1.0, 4.10, 8.08)
	_sichtfenster("fenster_suite_sb", 1.0, 4.10, 8.08)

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

	w.start = Vector3(0, 1.55, salon.end.z - 1.20)


func _sichtfenster(
	id: String,
	s: float,
	z0: float,
	z1: float
) -> void:
	var klein: float = minf(_breite_bei(z0), _breite_bei(z1))
	var gross: float = maxf(_breite_bei(z0), _breite_bei(z1))

	for r: Neubau.NbRing in ringe:
		if r.z > z0 and r.z < z1:
			klein = minf(klein, r.breite)
			gross = maxf(gross, r.breite)

	var b: AABB = Neubau.grenzen(
		Vector3(s * klein, UNTEN + 0.115, z0),
		Vector3(s * (gross + Neubau.NB_WAND), OBEN - 0.115, z1)
	)

	_zelle(id, b, "tuer", Vector3.RIGHT * s)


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

		var erster: int = w._nb_teile.size()

		w.rumpfabschnitt(
			"rumpf_%02d" % i,
			a, b, abschnittstil,
			raum, bb, sb, i
		)

		_innenbleche_ab(erster, raum == "maschine")


# --------------------------------------------------------------------
# Panoramabug
# --------------------------------------------------------------------

func _front() -> void:
	var tief: float = 0.38
	var halb: float = bugring.breite + Neubau.NB_WAND
	var glas_unten: float = 0.74
	var glas_oben: float = OBEN
	var glas_breite: float = 2.885
	var steg: float = 0.084
	var stirn_z: float = BUG - 0.65
	var y0: float = -Neubau.NB_WAND
	var bodenhalb: float = bugring.halb(0.0) + Neubau.NB_WAND
	var dachhalb: float = bugring.halb(H) + Neubau.NB_WAND

	# Die ursprünglichen Außenkonturen bleiben erhalten.
	# Die unteren Sichtfelder ersetzen vollständige Materialabschnitte.
	var sicht_x: float = minf(2.48, bodenhalb - 0.15)
	var mitte_x: float = 0.38

	_bugzone(
		"bug_unterboden",
		y0, 0.0, bodenhalb, bodenhalb,
		stirn_z, stirn_z,
		bugring.ebene(y0), bugring.ebene(0.0),
		mitte_x, sicht_x, PERL, true
	)

	_bugzone(
		"bug_kinn",
		0.0, UNTEN, bodenhalb, halb,
		stirn_z, stirn_z,
		bugring.ebene(0.0), bugring.ebene(UNTEN),
		mitte_x, sicht_x, PORZELLAN, true
	)

	_bugzone(
		"bug_sims",
		UNTEN, glas_unten, halb, halb,
		stirn_z, bugring.ebene(glas_unten) - tief,
		bugring.ebene(UNTEN), bugring.ebene(glas_unten),
		mitte_x, sicht_x, GRAPHIT, true
	)

	var t: float = tief / sqrt(1.0 + BUGRAKE * BUGRAKE)
	var grund: float = BUG - tief

	for s: float in SEITEN:
		var seite: String = _seite(s)
		var x0: float = -halb if s < 0.0 else glas_breite
		var x1: float = -glas_breite if s < 0.0 else halb

		w.schraegfeld(
			"bug_pfosten_" + seite,
			"yacht_front", x0, x1,
			glas_unten, glas_oben,
			grund, BUGRAKE, 0.0, t,
			PORZELLAN, _weiss(), 0.008
		)

		var g0: float = -glas_breite if s < 0.0 else steg * 0.5
		var g1: float = -steg * 0.5 if s < 0.0 else glas_breite

		w.schraegfeld(
			"bug_panorama_" + seite,
			"yacht_front", g0, g1,
			glas_unten, glas_oben,
			grund, BUGRAKE,
			0.082, 0.120,
			Color.WHITE, w.glasmaterial(), 0.002
		)

	w.schraegfeld(
		"bug_mittelpfosten",
		"yacht_front",
		-steg * 0.5, steg * 0.5,
		glas_unten, glas_oben,
		grund, BUGRAKE, 0.0, t,
		GRAPHIT, _metall(), 0.005
	)

	_frontsegment(
		"bug_stirnband",
		OBEN, H, halb, dachhalb,
		bugring.ebene(OBEN) - tief,
		bugring.ebene(H) - tief,
		bugring.ebene(OBEN), bugring.ebene(H),
		PORZELLAN
	)

	_frontsegment(
		"bug_dachabschluss",
		H, H + Neubau.NB_WAND,
		dachhalb, dachhalb,
		bugring.ebene(H) - tief,
		bugring.ebene(H + Neubau.NB_WAND) - tief,
		bugring.ebene(H),
		bugring.ebene(H + Neubau.NB_WAND),
		PERL
	)

	var unterbau: AABB = Neubau.grenzen(
		Vector3(-2.10, -Neubau.NB_WAND, stirn_z),
		Vector3(2.10, UNTEN, stirn_z + 0.10)
	)

	w.modell(
		"sensor", "lx_sensorleiste",
		unterbau, Vector3.FORWARD, Basis.IDENTITY,
		Vector3(0, 0.275, 0), "#haut", 0.0, _weiss()
	)

	w.modell(
		"scheinwerfer", "lx_scheinwerferarray",
		unterbau, Vector3.FORWARD, Basis.IDENTITY,
		Vector3(0, -0.275, 0), "#haut", 0.0, _weiss()
	)


func _bugzone(
	id: String,
	y0: float,
	y1: float,
	b0: float,
	b1: float,
	v0: float,
	v1: float,
	h0: float,
	h1: float,
	mitte: float,
	sicht: float,
	farbe: Color,
	verglast: bool
) -> void:
	if not verglast or sicht <= mitte + 0.12:
		_frontsegment(
			id, y0, y1, b0, b1,
			v0, v1, h0, h1, farbe
		)
		return

	# Der Mittelträger behält die ursprüngliche Bauteil-ID.
	_bugstreifen(
		id, y0, y1,
		-mitte, mitte, -mitte, mitte,
		v0, v1, h0, h1,
		farbe, _weiss()
	)

	for s: float in SEITEN:
		var seite: String = _seite(s)

		var glas0: float = minf(s * mitte, s * sicht)
		var glas1: float = maxf(s * mitte, s * sicht)

		_bugstreifen(
			"cockpit_glas_" + id + "_" + seite,
			y0, y1,
			glas0, glas1, glas0, glas1,
			v0, v1, h0, h1,
			Color.WHITE, w.glasmaterial()
		)

		_bugstreifen(
			id + "_wange_" + seite,
			y0, y1,
			minf(s * sicht, s * b0),
			maxf(s * sicht, s * b0),
			minf(s * sicht, s * b1),
			maxf(s * sicht, s * b1),
			v0, v1, h0, h1,
			farbe, _weiss()
		)


func _bugstreifen(
	id: String,
	y0: float,
	y1: float,
	x00: float,
	x01: float,
	x10: float,
	x11: float,
	v0: float,
	v1: float,
	h0: float,
	h1: float,
	farbe: Color,
	material: Material
) -> void:
	var a: PackedVector3Array = PackedVector3Array([
		Vector3(x00, y0, v0),
		Vector3(x01, y0, v0),
		Vector3(x11, y1, v1),
		Vector3(x10, y1, v1)
	])

	var b: PackedVector3Array = PackedVector3Array([
		Vector3(x00, y0, h0),
		Vector3(x01, y0, h0),
		Vector3(x11, y1, h1),
		Vector3(x10, y1, h1)
	])

	w.ringplatte(id, a, b, farbe, "#haut", material)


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
		var trennung: PackedVector3Array = PackedVector3Array()

		for i: int in range(4):
			trennung.push_back(
				a[i].lerp(b[i], Neubau.NB_INNEN / (h0 - v0))
			)

		w.ringplatte(
			id + "_innen", a, trennung,
			technik.innen[1], "maschine",
			mat_technik, true
		)

		w.ringplatte(
			id, trennung, b, col, "#haut", _weiss()
		)
	else:
		w.ringplatte(id, a, b, col, "#haut", _weiss())


# --------------------------------------------------------------------
# Heck, Sprungring und Turbinen
# --------------------------------------------------------------------

func _heck() -> void:
	var dicke: float = 0.36

	var y: Array[float] = [
		-Neubau.NB_WAND, 0.0, UNTEN, OBEN,
		H, H + Neubau.NB_WAND
	]

	for i: int in range(y.size() - 1):
		var y0: float = y[i]
		var y1: float = y[i + 1]

		_frontsegment(
			"heckabschluss_%d" % i,
			y0, y1,
			heckring.halb(y0) + Neubau.NB_WAND,
			heckring.halb(y1) + Neubau.NB_WAND,
			HECK, HECK, HECK + dicke, HECK + dicke,
			GRAPHIT if i == 2 else PERL
		)

	heckplatte = Neubau.grenzen(
		Vector3(-HECKBREITE, 0, HECK),
		Vector3(HECKBREITE, H, HECK + dicke)
	)

	var ringmass: AABB = w.mass("lx_ftl_ring")
	var turbinemass: AABB = w.mass("lx_turbine_flach")
	var mitte_y: float = H * 0.5

	var motor_x: float = (
		ringmass.size.x * 0.5 + 0.18 + turbinemass.size.x * 0.5
	)

	var flansch: AABB = Neubau.anschluss(
		heckplatte, Vector3.BACK,
		Vector3(
			motor_x * 2.0 + turbinemass.size.x + 0.12,
			maxf(1.26, turbinemass.size.y + 0.32),
			0.24
		)
	)

	w.block(
		"heck_schubholm", flansch, SILBER,
		"#haut", 0.045, false, "", _metall()
	)

	var p0: Vector3 = Vector3(0, mitte_y, flansch.end.z)
	var p1: Vector3 = p0 + Vector3.BACK * 0.18

	var kern: AABB = w.zylinder(
		"sprunganker", p0, p1,
		ringmass.size.x * 0.49,
		NACHT, "#haut", -1.0, 32
	)

	w.modell(
		"sprungring", "lx_ftl_ring",
		kern, Vector3.BACK,
		Basis(Vector3.UP, PI),
		Vector3.ZERO, "#haut", 0.0, _weiss()
	)

	for s: float in SEITEN:
		var seite: String = _seite(s)

		var rahmen: AABB = Neubau.anschluss(
			flansch, Vector3.BACK,
			Vector3(
				turbinemass.size.x - 0.16,
				turbinemass.size.y * 0.90,
				0.30
			),
			Vector3(s * motor_x, 0, 0)
		)

		w.block(
			"turbinenlager_" + seite,
			rahmen, GRAPHIT, "#haut",
			0.035, false, "", _metall()
		)

		var b: AABB = w.modell(
			"turbine_" + seite,
			"lx_turbine_flach",
			rahmen, Vector3.BACK,
			Basis(Vector3.UP, PI),
			Vector3.ZERO, "#haut", 0.0, _weiss()
		)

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
	var z1: float = motor.end.z - 0.20
	var unten: float = motor.position.y
	var oben: float = motor.end.y
	var fuss: float = flansch.position.y
	var kopf: float = flansch.end.y

	var bett: AABB = Neubau.grenzen(
		Vector3(s * innen, fuss, z0),
		Vector3(s * aussen, unten, z1)
	)

	w.block(
		"gondel_bett_" + seite,
		bett, KIEL, "#haut", 0.018,
		false, "", _metall()
	)

	var holm: AABB = Neubau.grenzen(
		Vector3(s * (innen - 0.105), fuss, z0),
		Vector3(s * innen, kopf, z1 - 0.12)
	)

	w.block(
		"gondel_holm_" + seite,
		holm, GRAPHIT, "#haut", 0.014,
		false, "", _metall()
	)

	var haube: AABB = Neubau.grenzen(
		Vector3(s * innen, oben, z0),
		Vector3(s * aussen, kopf, z1 - 0.25)
	)

	w.block(
		"gondel_haube_" + seite,
		haube, PORZELLAN, "#haut", 0.022,
		false, "", _weiss()
	)

	var a: PackedVector3Array = PackedVector3Array([
		Vector3(s * aussen, fuss, z0),
		Vector3(s * (aussen + 0.42), fuss + 0.12, z0),
		Vector3(s * (aussen + 0.42), kopf - 0.12, z0),
		Vector3(s * aussen, kopf, z0)
	])

	var b: PackedVector3Array = PackedVector3Array([
		Vector3(s * aussen, unten + 0.04, z1),
		Vector3(s * (aussen + 0.10), unten + 0.12, z1),
		Vector3(s * (aussen + 0.10), oben - 0.12, z1),
		Vector3(s * aussen, oben - 0.04, z1)
	])

	w.ringplatte(
		"gondel_wange_" + seite,
		a, b, PERL, "#haut", _weiss()
	)

	var leiste: AABB = Neubau.anschluss(
		haube, Vector3.UP,
		Vector3(0.048, 0.024, haube.size.z - 0.24),
		Vector3(s * (haube.size.x * 0.5 - 0.12), 0, 0)
	)

	w.block(
		"gondel_zierleiste_" + seite,
		leiste, GOLD, "#haut", 0.004,
		false, "", _metall()
	)

	var breite: float = haube.size.x - 0.62
	var laenge: float = haube.size.z - 0.34

	if breite > 0.40 and laenge > 0.45:
		var k: MeshKit = MeshKit.new()
		var rand: float = 0.055

		k.push(Vector3(0, 0.042, 0), Vector3(-90, 0, 0))

		_rahmen(
			k, Vector3.ZERO,
			breite, laenge, rand, 0.084, 0.11, SILBER
		)

		k.pop()

		_b(
			k, Vector3(0, 0.011, 0),
			Vector3(breite - 0.16, 0.022, laenge - 0.16),
			NACHT, 0.005
		)

		for i: int in range(7):
			var z: float = (
				(float(i) - 3.0) * (laenge - 0.24) / 7.0
			)

			_b(
				k, Vector3(0, 0.043, z),
				Vector3(
					breite - 0.23,
					0.042,
					minf(0.038, (laenge - 0.24) / 12.0)
				),
				CHAMPAGNER if i == 3 else TITAN,
				0.005
			)

		_teil(
			"gondel_waermetauscher_" + seite,
			k,
			Vector3(
				haube.get_center().x,
				haube.end.y,
				haube.get_center().z
			)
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


# --------------------------------------------------------------------
# Konstruktive Innenwände und Schiebetüren
# --------------------------------------------------------------------

func _schotten() -> void:
	for s: float in SEITEN:
		var seite: String = _seite(s)

		_querschott(
			"schott_v_" + seite,
			s, SALON_H, SALON_H + TRENNWAND
		)

		_querschott(
			"schott_h_" + seite,
			s, SUITE_H - TRENNWAND, SUITE_H
		)

		_suite_wand(s, seite)


func _querschott(
	id: String,
	s: float,
	z0: float,
	z1: float
) -> void:
	var y: Array[float] = [
		0.0, 0.145, UNTEN, 0.685, 1.12,
		1.155, 2.18, 2.22, OBEN, H
	]

	var farben: Array[Color] = [
		INNEN_SOCKEL,
		INNEN_TAUPE,
		INNEN_RAHMEN,
		INNEN_SAND,
		INNEN_BRONZE,
		INNEN_KALK,
		INNEN_RAHMEN,
		INNEN_NEBEL,
		INNEN_DECKE
	]

	var r0: Neubau.NbRing = Neubau.NbRing.new(
		z0, _breite_bei(z0), H
	)

	var r1: Neubau.NbRing = Neubau.NbRing.new(
		z1, _breite_bei(z1), H
	)

	for i: int in range(y.size() - 1):
		var y0: float = y[i]
		var y1: float = y[i + 1]

		var a: PackedVector3Array = PackedVector3Array([
			Vector3(s * GANG, y0, z0),
			Vector3(s * r0.halb(y0), y0, z0),
			Vector3(s * r0.halb(y1), y1, z0),
			Vector3(s * GANG, y1, z0)
		])

		var b: PackedVector3Array = PackedVector3Array([
			Vector3(s * GANG, y0, z1),
			Vector3(s * r1.halb(y0), y0, z1),
			Vector3(s * r1.halb(y1), y1, z1),
			Vector3(s * GANG, y1, z1)
		])

		var material: Material = mat_innen

		if i in [2, 4, 6]:
			material = mat_innenmetall

		w.ringplatte(
			"%s_%d" % [id, i],
			a, b, farben[i],
			"gang", material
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

	_laengswand("wand_v_" + seite, x, z0, tuer0, 0.0, H)
	_laengswand("wand_h_" + seite, x, glas1, z1, 0.0, H)

	_laengswand(
		"tuersturz_" + seite,
		x, tuer0, tuer1, tuer_mass.size.y, H
	)

	_laengswand(
		"glassturz_" + seite,
		x, glas0, glas1, glas_mass.size.y, H
	)

	var rot: Basis = Basis(Vector3.UP, -PI * 0.5)

	var gm: AABB = w.gedrehtes_mass(
		"lx_gitterglaswand", rot
	)

	var gp: Vector3 = Vector3(
		x, gm.size.y * 0.5, (glas0 + glas1) * 0.5
	) - gm.get_center()

	w.modell_an(
		"gitterglas_" + seite,
		"lx_gitterglaswand",
		Transform3D(rot, gp),
		raum, _innenmaterial()
	)

	var tm: AABB = w.gedrehtes_mass("lx_schiebetuer", rot)
	var tx: float = s * (GANG - 0.025 - tm.size.x * 0.5)
	var tz: float = (tuer0 + tuer1) * 0.5

	var ziel: AABB = Neubau.kasten(
		Vector3(tx, tm.size.y * 0.5, tz), tm.size
	)

	var tuer: AABB = w.modell_an(
		"schiebetuer_" + seite,
		"lx_schiebetuer",
		Transform3D(rot, ziel.get_center() - tm.get_center()),
		"gang", _innenmaterial()
	)

	var weg: float = tuer_mass.size.x * 0.98
	var schiene0: float = tuer.position.z - 0.030
	var schiene1: float = tuer.end.z + weg + 0.030

	var schiene: AABB = Neubau.grenzen(
		Vector3(
			s * (GANG - tm.size.x - 0.06),
			tuer.end.y, schiene0
		),
		Vector3(s * GANG, tuer.end.y + 0.105, schiene1)
	)

	w.block(
		"laufschiene_" + seite,
		schiene, INNEN_RAHMEN, "gang",
		0.008, false, "", mat_innenmetall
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
		Vector3(s * GANG, 0, tuer0),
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
	if z1 <= z0 or y1 <= y0:
		return

	if y0 > 0.0:
		_block(
			id,
			Vector3(x, (y0 + y1) * 0.5, (z0 + z1) * 0.5),
			Vector3(GLASWAND, y1 - y0, z1 - z0),
			INNEN_NEBEL, "gang", 0.007
		)
		return

	var grenzen: Array[float] = [
		0.0, 0.145, 0.685, 1.12, 1.155, 2.22, H
	]

	var farben: Array[Color] = [
		INNEN_SOCKEL,
		INNEN_TAUPE,
		INNEN_SAND,
		INNEN_BRONZE,
		INNEN_KALK,
		INNEN_NEBEL
	]

	for i: int in range(grenzen.size() - 1):
		var unten: float = maxf(y0, grenzen[i])
		var oben: float = minf(y1, grenzen[i + 1])

		if oben <= unten:
			continue

		var teilname: String = id if i == 0 else "%s_%d" % [id, i]

		_block(
			teilname,
			Vector3(x, (unten + oben) * 0.5, (z0 + z1) * 0.5),
			Vector3(GLASWAND, oben - unten, z1 - z0),
			farben[i], "gang",
			minf(0.006, (oben - unten) * 0.15)
		)


# --------------------------------------------------------------------
# Einstieg
# --------------------------------------------------------------------

func _einstieg() -> void:
	var aussen: float = HALB + Neubau.NB_WAND
	var z: float = (EINSTIEG_V + EINSTIEG_H) * 0.5

	var schwelle: AABB = Neubau.grenzen(
		Vector3(HALB, UNTEN, EINSTIEG_V),
		Vector3(aussen, 1.03, EINSTIEG_H)
	)

	w.block(
		"einstieg_schwelle",
		schwelle, SILBER, "#haut",
		0.012, false, "", _metall()
	)

	var lager_h: float = 0.11
	var lager_l: float = 0.38
	var rampenmass: AABB = w.mass("lx_einstiegsrampe")

	for s: float in SEITEN:
		_block(
			"rampenlager_" + ("v" if s < 0.0 else "h"),
			Vector3(
				aussen + lager_l * 0.5,
				UNTEN + lager_h * 0.5,
				z + s * (rampenmass.size.x * 0.5 - 0.13)
			),
			Vector3(lager_l, lager_h, 0.16),
			GRAPHIT, "#haut", 0.008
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
		"rampe", "lx_einstiegsrampe",
		Transform3D(rot, ziel.get_center() - rm.get_center()),
		"#haut", _weiss()
	)

	var x0: float = HALB - 0.53
	var innen_x: float = HALB - 1.06

	var podium: AABB = Neubau.grenzen(
		Vector3(x0, UNTEN, EINSTIEG_V + 0.10),
		Vector3(HALB, 1.03, EINSTIEG_H - 0.10)
	)

	w.block(
		"einstieg_podium", podium, INNEN_STEIN,
		"salon", 0.018, false, "", mat_innen
	)

	var stufe: AABB = Neubau.grenzen(
		Vector3(innen_x, UNTEN, EINSTIEG_V + 0.10),
		Vector3(x0, 0.79, EINSTIEG_H - 0.10)
	)

	w.block(
		"einstieg_stufe", stufe, INNEN_TRITT,
		"salon", 0.014, false, "", mat_innen
	)

	var sockel: AABB = Neubau.grenzen(
		Vector3(innen_x - 0.24, 0, EINSTIEG_V + 0.10),
		Vector3(innen_x, 0.79, EINSTIEG_H - 0.10)
	)

	w.block(
		"einstieg_sockel", sockel, INNEN_SOCKEL,
		"salon", 0.012, false, "", mat_innen
	)

	var tritt: AABB = Neubau.anschluss(
		sockel, Vector3.LEFT,
		Vector3(0.40, 0.40, sockel.size.z),
		Vector3(0, -0.195, 0)
	)

	w.block(
		"einstieg_tritt", tritt, INNEN_TRITT,
		"salon", 0.014, false, "", mat_innen
	)


# --------------------------------------------------------------------
# Betriebliche Einbauten
# --------------------------------------------------------------------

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

	var material: Material = (
		mat_technik if raum == "maschine" else mat_innen
	)

	return w.modell_an(
		id, modell, Transform3D(rot, ort),
		raum, material
	)


# ====================================================================
# Doppelsteuerstand
#
# Die Instrumentenflächen zeigen zum Heck und sind zum Piloten geneigt.
# Alle Einbauten besitzen geschlossene Querschnitte.
# Die beiden Fußräume bleiben vor den Sitzen offen.
# ====================================================================

func _fahrstand() -> void:
	_instrumententraeger()
	_mittelpedestal()

	for s: float in SEITEN:
		_instrumentenbrett(s)
		_seitenkonsole(s)
		_pilotensitz(s)
		_steuerknueppel(s)
		_pedale(s)

	_cockpitdach()
	_dachkonsole()

	_boden(
		"navigation",
		"f_rechner",
		"cockpit",
		-2.45, -8.72, 90.0
	)


# Geschlossenes Profil in der YZ-Ebene.
# Die Punkte werden als (Z, Y) übergeben.
static func _cp_profil(
	k: MeshKit,
	punkte: PackedVector2Array,
	breite: float,
	x: float,
	farbe: Color,
	fase: float = 0.004
) -> void:
	var basis: Basis = Basis(
		Vector3.BACK,
		Vector3.UP,
		Vector3.LEFT
	)

	_stoff(k, farbe)
	k.push_x(
		Transform3D(basis, Vector3(x, 0, 0))
	)
	k.extrude(punkte, breite, fase, 25.0)
	k.pop()


static func _cp_schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r: float = 0.009
) -> void:
	_stoff(k, SILBER)
	k.push_dir(p + normal * 0.004, normal)
	k.cyl(r, 0.008, 6, 0.001)
	k.pop()


func _instrumententraeger() -> void:
	var k: MeshKit = MeshKit.new()

	# Zentrales Fußstück mit breiter Lastverteilung.
	_b(
		k, Vector3(0, 0.045, 0),
		Vector3(0.58, 0.09, 0.65),
		CP_GUSS, 0.014
	)

	_cp_profil(k, PackedVector2Array([
		Vector2(-0.245, 0.090),
		Vector2(0.245, 0.090),
		Vector2(0.245, 0.390),
		Vector2(0.170, 0.650),
		Vector2(-0.170, 0.650),
		Vector2(-0.245, 0.370)
	]), 0.36, 0.0, CP_DUNKEL, 0.009)

	# Querjoch unter beiden Instrumentenbrettern.
	_b(
		k, Vector3(0, 0.705, 0),
		Vector3(3.34, 0.110, 0.34),
		CP_GUSS, 0.012
	)

	# In der Mitte sitzt das gemeinsame Hauptgerät.
	_b(
		k, Vector3(0, 0.975, 0),
		Vector3(0.50, 0.430, 0.34),
		CP_TUERKIS, 0.016
	)

	_b(
		k, Vector3(0, 0.985, 0.182),
		Vector3(0.436, 0.348, 0.024),
		CP_GUMMI, 0.007
	)

	_b(
		k, Vector3(0, 1.030, 0.201),
		Vector3(0.376, 0.204, 0.014),
		NACHT, 0.004
	)

	for i: int in range(5):
		var y: float = 0.956 + float(i) * 0.035
		var laenge: float = 0.194 + float(i % 3) * 0.052

		_b(
			k, Vector3(-0.158 + laenge * 0.5, y, 0.210),
			Vector3(laenge, 0.008, 0.004),
			LICHTKALT if i != 3 else CP_SIGNAL,
			0.0, 0.50
		)

	for i: int in range(6):
		var x: float = (float(i) - 2.5) * 0.062

		_b(
			k, Vector3(x, 0.866, 0.205),
			Vector3(0.041, 0.039, 0.022),
			CP_GRUEN if i == 0 else CP_RAHMEN,
			0.003
		)

	_b(
		k, Vector3(0, 1.209, 0.022),
		Vector3(0.54, 0.038, 0.43),
		CP_GUMMI, 0.007
	)

	# Die ursprüngliche Geräte-ID bleibt für das Bordnetz erhalten.
	_teil(
		"fahrpult", k,
		Vector3(0, 0, CP_PULT_Z),
		"cockpit"
	)


func _instrumentenbrett(s: float) -> void:
	var seite: String = _seite(s)
	var k: MeshKit = MeshKit.new()

	# Die hintere Oberfläche des Trägers folgt der Instrumentenneigung.
	# Bei Y = 0.76 beginnt sie bei Z = 0.20.
	# Bei Y = 1.24 endet sie bei Z = 0.04.
	_cp_profil(k, PackedVector2Array([
		Vector2(-0.245, 0.760),
		Vector2(0.200, 0.760),
		Vector2(0.040, 1.240),
		Vector2(-0.310, 1.240),
		Vector2(-0.345, 1.115),
		Vector2(-0.345, 0.905)
	]), 1.30, 0.0, CP_TUERKIS, 0.006)

	# Auskragende Sonnenblende.
	_b(
		k, Vector3(0, 1.261, -0.078),
		Vector3(1.34, 0.042, 0.514),
		CP_GUMMI, 0.009
	)

	_b(
		k, Vector3(0, 1.286, 0.112),
		Vector3(1.20, 0.008, 0.055),
		CP_RAHMEN, 0.002
	)

	# Bedienebene mit zehn analogen Instrumenten.
	var neigung: float = -rad_to_deg(atan(1.0 / 3.0))

	k.push(
		Vector3(0, 1.0, 0.120),
		Vector3(neigung, 0, 0)
	)

	for reihe: int in range(2):
		for spalte: int in range(5):
			var x: float = (float(spalte) - 2.0) * 0.246
			var y: float = 0.112 - float(reihe) * 0.222
			var gross: bool = reihe == 0 and spalte in [1, 2, 3]
			var r: float = 0.098 if gross else 0.082
			var nummer: int = reihe * 5 + spalte

			var winkel: float = (
				-112.0 + float((nummer * 53 + (11 if s > 0.0 else 0)) % 218)
			)

			_cp_instrument(
				k, Vector3(x, y, 0),
				r, winkel, nummer
			)

	for x: float in [-0.610, 0.610]:
		for y: float in [-0.205, 0.205]:
			_cp_schraube(k, Vector3(x, y, 0), Vector3.BACK)

	k.pop()

	_teil(
		"instrumententafel_" + seite,
		k,
		Vector3(s * CP_PILOT_X, 0, CP_PULT_Z),
		"cockpit"
	)


static func _cp_instrument(
	k: MeshKit,
	p: Vector3,
	r: float,
	winkel: float,
	nummer: int
) -> void:
	k.push(p)

	# Getrennter Grundkörper und umlaufender Instrumentenring.
	_rad(
		k, Vector3(0, 0, 0.009),
		Vector3.BACK, r, 0.018,
		CP_GUMMI, 16
	)

	_stoff(k, TITAN if nummer % 3 != 0 else CHAMPAGNER)
	k.push_dir(Vector3(0, 0, 0.025), Vector3.BACK)

	k.lathe(PackedVector2Array([
		Vector2(r * 0.96, -0.007),
		Vector2(r * 0.96, 0.007),
		Vector2(r * 0.80, 0.007),
		Vector2(r * 0.80, -0.007),
		Vector2(r * 0.96, -0.007)
	]), 16, 20.0)

	k.pop()

	_rad(
		k, Vector3(0, 0, 0.021),
		Vector3.BACK, r * 0.775, 0.006,
		CP_ZIFFER, 16
	)

	# Erhabene Skalenstriche aus geschlossenen kleinen Körpern.
	for i: int in range(11):
		var a: float = -130.0 + float(i) * 26.0
		var hell: bool = i % 2 == 0
		var farbe: Color = CP_SKALA

		if i == 10 and nummer % 2 == 0:
			farbe = CP_ROT
		elif i == 0 and nummer % 3 == 0:
			farbe = CP_GRUEN

		k.push(Vector3.ZERO, Vector3(0, 0, a))

		_b(
			k, Vector3(0, r * 0.639, 0.0255),
			Vector3(
				r * 0.056,
				r * (0.154 if hell else 0.088),
				0.003
			),
			farbe, 0.0
		)

		k.pop()

	# Die Nadel liegt vor dem Zifferblatt und endet vor der Skala.
	k.push(Vector3.ZERO, Vector3(0, 0, winkel))

	_b(
		k, Vector3(0, r * 0.247, 0.0255),
		Vector3(r * 0.065, r * 0.494, 0.003),
		CP_ZEIGER, 0.0
	)

	k.pop()

	_rad(
		k, Vector3(0, 0, 0.029),
		Vector3.BACK, r * 0.105, 0.004,
		SILBER, 8
	)

	k.pop()


func _mittelpedestal() -> void:
	var k: MeshKit = MeshKit.new()

	# Niederer, durchgehender Mitteltunnel zwischen beiden Sitzen.
	_b(
		k, Vector3(0, 0.044, 0),
		Vector3(0.49, 0.088, 1.62),
		CP_GUSS, 0.012
	)

	_cp_profil(k, PackedVector2Array([
		Vector2(-0.760, 0.088),
		Vector2(0.760, 0.088),
		Vector2(0.760, 0.405),
		Vector2(0.646, 0.535),
		Vector2(-0.610, 0.535),
		Vector2(-0.760, 0.394)
	]), 0.418, 0.0, CP_DUNKEL, 0.008)

	_b(
		k, Vector3(0, 0.5525, 0.018),
		Vector3(0.450, 0.035, 1.218),
		CP_TUERKIS, 0.006
	)

	# Zwei getrennte Schubhebel mit mechanischen Sockeln.
	for s: float in SEITEN:
		var x: float = s * 0.092

		_b(
			k, Vector3(x, 0.579, -0.218),
			Vector3(0.128, 0.018, 0.465),
			CP_GUMMI, 0.004
		)

		_b(
			k, Vector3(x, 0.606, -0.202),
			Vector3(0.064, 0.036, 0.128),
			TITAN, 0.004
		)

		_b(
			k, Vector3(x, 0.730, -0.202),
			Vector3(0.028, 0.212, 0.048),
			SILBER, 0.003
		)

		_b(
			k, Vector3(x, 0.870, -0.202),
			Vector3(0.133, 0.068, 0.102),
			CP_GUMMI, 0.014
		)

		_b(
			k, Vector3(x, 0.909, -0.202),
			Vector3(0.086, 0.010, 0.050),
			CP_SIGNAL if s < 0.0 else CP_GRUEN,
			0.002
		)

	# Drehschalter hinter den Schubhebeln.
	for i: int in range(3):
		for s: float in SEITEN:
			var x: float = s * 0.106
			var z: float = 0.120 + float(i) * 0.135

			_rad(
				k, Vector3(x, 0.581, z),
				Vector3.UP, 0.043, 0.022,
				CP_GUSS, 12
			)

			_rad(
				k, Vector3(x, 0.614, z),
				Vector3.UP, 0.032, 0.044,
				CP_GUMMI, 10
			)

			_b(
				k, Vector3(x, 0.638, z),
				Vector3(0.009, 0.004, 0.043),
				CP_SKALA, 0.0
			)

	_teil(
		"mittelpedestal", k,
		Vector3(0, 0, -12.26),
		"cockpit"
	)


func _seitenkonsole(s: float) -> void:
	var k: MeshKit = MeshKit.new()

	_b(
		k, Vector3(0, 0.045, 0),
		Vector3(0.435, 0.09, 1.86),
		CP_GUSS, 0.012
	)

	_cp_profil(k, PackedVector2Array([
		Vector2(-0.870, 0.090),
		Vector2(0.870, 0.090),
		Vector2(0.870, 0.460),
		Vector2(0.718, 0.640),
		Vector2(-0.722, 0.640),
		Vector2(-0.870, 0.510)
	]), 0.385, 0.0, CP_DUNKEL, 0.009)

	_b(
		k, Vector3(0, 0.659, 0),
		Vector3(0.438, 0.038, 1.418),
		CP_TUERKIS, 0.006
	)

	# Drei voneinander getrennte Schalterkassetten.
	for gruppe: int in range(3):
		var z: float = -0.455 + float(gruppe) * 0.455

		_b(
			k, Vector3(0, 0.687, z),
			Vector3(0.349, 0.018, 0.388),
			CP_RAHMEN, 0.004
		)

		for reihe: int in range(3):
			for spalte: int in range(3):
				var x: float = (float(spalte) - 1.0) * 0.101
				var dz: float = (float(reihe) - 1.0) * 0.111
				var nr: int = gruppe * 9 + reihe * 3 + spalte

				_cp_schalter_oben(
					k, Vector3(x, 0.696, z + dz), nr
				)

	# Äußere gepolsterte Armauflage.
	_b(
		k, Vector3(s * 0.195, 0.706, 0),
		Vector3(0.040, 0.056, 1.31),
		CP_LEDER, 0.010
	)

	_teil(
		"seitenkonsole_" + _seite(s),
		k, Vector3(s * 1.925, 0, -12.025),
		"cockpit"
	)


static func _cp_schalter_oben(
	k: MeshKit,
	p: Vector3,
	nr: int
) -> void:
	var farbe: Color = INNEN_KALK

	if nr % 11 == 0:
		farbe = CP_ROT
	elif nr % 7 == 0:
		farbe = CP_SIGNAL
	elif nr % 5 == 0:
		farbe = CP_GRUEN

	_b(
		k, p + Vector3(0, 0.006, 0),
		Vector3(0.060, 0.012, 0.069),
		CP_GUMMI, 0.002
	)

	if nr % 4 == 0:
		_rad(
			k, p + Vector3(0, 0.026, 0),
			Vector3.UP, 0.021, 0.028,
			farbe, 8
		)
	else:
		_b(
			k, p + Vector3(0, 0.027, 0),
			Vector3(0.024, 0.030, 0.025),
			SILBER, 0.002
		)

		_b(
			k, p + Vector3(0, 0.050, 0),
			Vector3(0.038, 0.016, 0.034),
			farbe, 0.003
		)


func _pilotensitz(s: float) -> void:
	var k: MeshKit = MeshKit.new()

	# Fest verschraubte Führungsschienen.
	for t: float in SEITEN:
		var x: float = t * 0.215

		_b(
			k, Vector3(x, 0.036, 0),
			Vector3(0.080, 0.072, 0.79),
			TITAN, 0.008
		)

		for z: float in [-0.325, 0.325]:
			_cp_schraube(
				k, Vector3(x, 0.072, z),
				Vector3.UP, 0.015
			)

		_b(
			k, Vector3(x, 0.219, 0),
			Vector3(0.066, 0.294, 0.43),
			CP_GUSS, 0.007
		)

	_b(
		k, Vector3(0, 0.395, 0),
		Vector3(0.658, 0.058, 0.652),
		CP_RAHMEN, 0.012
	)

	_b(
		k, Vector3(0, 0.488, -0.048),
		Vector3(0.588, 0.128, 0.524),
		CP_LEDER, 0.034
	)

	# Die Lehne liegt hinter der Sitzfläche.
	_cp_profil(k, PackedVector2Array([
		Vector2(0.224, 0.424),
		Vector2(0.316, 0.424),
		Vector2(0.446, 1.188),
		Vector2(0.425, 1.285),
		Vector2(0.332, 1.285),
		Vector2(0.302, 1.185)
	]), 0.604, 0.0, CP_POLSTER, 0.016)

	_b(
		k, Vector3(0, 1.332, 0.375),
		Vector3(0.308, 0.094, 0.084),
		CP_RAHMEN, 0.009
	)

	_b(
		k, Vector3(0, 1.470, 0.375),
		Vector3(0.428, 0.182, 0.178),
		CP_LEDER, 0.034
	)

	for t: float in SEITEN:
		_b(
			k, Vector3(t * 0.312, 0.570, 0.092),
			Vector3(0.036, 0.292, 0.133),
			CP_GUSS, 0.006
		)

		_b(
			k, Vector3(t * 0.312, 0.745, -0.035),
			Vector3(0.077, 0.058, 0.414),
			CP_LEDER, 0.012
		)

	_teil(
		"pilotensitz_" + _seite(s),
		k, Vector3(s * CP_PILOT_X, 0, CP_SITZ_Z),
		"cockpit"
	)


func _steuerknueppel(s: float) -> void:
	var k: MeshKit = MeshKit.new()

	_rad(
		k, Vector3(0, 0.035, 0),
		Vector3.UP, 0.137, 0.070,
		CP_GUSS, 16
	)

	# Faltenbalg mit geschlossenem, abgestuftem Profil.
	_stoff(k, CP_GUMMI)

	k.lathe(PackedVector2Array([
		Vector2(0.0, 0.070),
		Vector2(0.109, 0.070),
		Vector2(0.109, 0.094),
		Vector2(0.082, 0.110),
		Vector2(0.097, 0.127),
		Vector2(0.072, 0.146),
		Vector2(0.083, 0.166),
		Vector2(0.061, 0.184),
		Vector2(0.069, 0.203),
		Vector2(0.048, 0.225),
		Vector2(0.0, 0.225)
	]), 12, 24.0)

	_rad(
		k, Vector3(0, 0.455, 0),
		Vector3.UP, 0.028, 0.460,
		TITAN, 12
	)

	_b(
		k, Vector3(0, 0.716, 0),
		Vector3(0.097, 0.062, 0.093),
		CP_GUSS, 0.010
	)

	_b(
		k, Vector3(0, 0.837, 0),
		Vector3(0.073, 0.180, 0.082),
		CP_GUMMI, 0.015
	)

	_b(
		k, Vector3(0, 0.958, 0),
		Vector3(0.128, 0.062, 0.112),
		CP_GUSS, 0.011
	)

	_rad(
		k, Vector3(s * 0.028, 0.997, 0),
		Vector3.UP, 0.019, 0.016,
		CP_ROT, 10
	)

	_rad(
		k, Vector3(-s * 0.025, 0.997, 0),
		Vector3.UP, 0.014, 0.016,
		CP_GRUEN, 10
	)

	_teil(
		"steuerknueppel_" + _seite(s),
		k, Vector3(s * CP_PILOT_X, 0, -12.345),
		"cockpit"
	)


func _pedale(s: float) -> void:
	for t: float in SEITEN:
		var k: MeshKit = MeshKit.new()

		_b(
			k, Vector3(0, 0.024, 0),
			Vector3(0.202, 0.048, 0.326),
			CP_GUSS, 0.006
		)

		_cp_profil(k, PackedVector2Array([
			Vector2(-0.122, 0.048),
			Vector2(0.125, 0.048),
			Vector2(0.125, 0.104),
			Vector2(-0.058, 0.266),
			Vector2(-0.122, 0.266)
		]), 0.108, 0.0, TITAN, 0.004)

		# Aufliegende geneigte Trittfläche.
		_cp_profil(k, PackedVector2Array([
			Vector2(-0.058, 0.266),
			Vector2(0.125, 0.104),
			Vector2(0.145, 0.1266),
			Vector2(-0.038, 0.2886)
		]), 0.194, 0.0, CP_GUMMI, 0.002)

		var tag: String = _seite(s) + "_" + _seite(t)

		_teil(
			"pedal_" + tag,
			k,
			Vector3(
				s * CP_PILOT_X + t * 0.153,
				0, -12.860
			),
			"cockpit"
		)


# --------------------------------------------------------------------
# Abgehängte Cockpitdecke mit seitlichen Schrägen
# --------------------------------------------------------------------

func _cockpitdach() -> void:
	# Die mittlere Installationsgasse bleibt für die vorhandenen
	# Luftkanäle und die beiden Lichtbänder offen.
	var zwerte: Array[float] = [
		CP_DACH_V, -11.85, -10.95, -9.85, -8.85, CP_DACH_H
	]

	for s: float in SEITEN:
		var seite: String = _seite(s)

		for i: int in range(zwerte.size() - 1):
			var z0: float = zwerte[i]
			var z1: float = zwerte[i + 1]
			var z: float = (z0 + z1) * 0.5
			var l: float = z1 - z0
			var tag: String = "%s_%02d" % [seite, i]

			var aussen0: float = minf(
				2.75, _breite_bei(z0) - 0.72
			)

			var aussen1: float = minf(
				2.75, _breite_bei(z1) - 0.72
			)

			# Horizontales Schulterfeld.
			_block(
				"cockpit_decke_" + tag,
				Vector3(s * 1.205, CP_DECKE + 0.035, z),
				Vector3(0.970, 0.070, l),
				INNEN_NEBEL if i % 2 == 0 else INNEN_KALK,
				"cockpit", 0.005
			)

			# Geschlossene, nach außen abfallende Dachschräge.
			var a: PackedVector3Array = PackedVector3Array([
				Vector3(s * 1.690, CP_DECKE, z0),
				Vector3(s * aussen0, 2.160, z0),
				Vector3(s * aussen0, 2.230, z0),
				Vector3(s * 1.690, CP_DECKE + 0.070, z0)
			])

			var b: PackedVector3Array = PackedVector3Array([
				Vector3(s * 1.690, CP_DECKE, z1),
				Vector3(s * aussen1, 2.160, z1),
				Vector3(s * aussen1, 2.230, z1),
				Vector3(s * 1.690, CP_DECKE + 0.070, z1)
			])

			w.ringplatte(
				"cockpit_dachschraege_" + tag,
				a, b,
				CP_HELL if i % 2 == 0 else INNEN_RAHMEN,
				"cockpit", mat_innen
			)

			# Tragende Abhängung bis zur originalen Decke.
			# Vorne folgt der Abschluss der schrägen Bughaut.
			var aufhaengung_z: float = z
			var vordergrenze: float = bugring.ebene(H) + 0.10

			if aufhaengung_z < vordergrenze:
				aufhaengung_z = vordergrenze

			if aufhaengung_z <= z1 - 0.055:
				_block(
					"cockpit_haenger_" + tag,
					Vector3(
						s * 1.10,
						(CP_DECKE + 0.070 + H) * 0.5,
						aufhaengung_z
					),
					Vector3(
						0.085,
						H - CP_DECKE - 0.070,
						0.100
					),
					TITAN, "cockpit", 0.004
				)

		# Durchlaufende Randblende an der offenen Installationsgasse.
		_block(
			"cockpit_blende_" + seite,
			Vector3(
				s * 0.755, CP_DECKE - 0.037,
				(CP_DACH_V + CP_DACH_H) * 0.5
			),
			Vector3(
				0.070, 0.074, CP_DACH_H - CP_DACH_V
			),
			CP_DUNKEL, "cockpit", 0.006
		)

		# Schmale, zurückgesetzte Orientierungsleiste.
		var licht: MeshKit = MeshKit.new()

		_b(
			licht, Vector3.ZERO,
			Vector3(0.038, 0.012, CP_DACH_H - CP_DACH_V - 0.12),
			LICHTKALT, 0.002, 0.38
		)

		_teil(
			"cockpit_leiste_" + seite,
			licht,
			Vector3(
				s * 0.755, CP_DECKE - 0.080,
				(CP_DACH_V + CP_DACH_H) * 0.5
			),
			"cockpit"
		)


func _dachkonsole() -> void:
	var k: MeshKit = MeshKit.new()

	# Der Kasten sitzt zwischen den beiden Schulterfeldern.
	# Die seitlichen Auflagen schließen bei X = +/-0.72 an.
	_b(
		k, Vector3(0, 0.035, 0),
		Vector3(1.44, 0.070, 0.70),
		CP_GUSS, 0.008
	)

	_b(
		k, Vector3(0, -0.039, 0),
		Vector3(1.30, 0.078, 0.62),
		CP_DUNKEL, 0.012
	)

	for gruppe: int in range(3):
		var x: float = (float(gruppe) - 1.0) * 0.412

		_b(
			k, Vector3(x, -0.089, 0),
			Vector3(0.388, 0.022, 0.530),
			CP_TUERKIS if gruppe != 1 else CP_HELL,
			0.004
		)

		for reihe: int in range(3):
			for spalte: int in range(4):
				var dx: float = (float(spalte) - 1.5) * 0.083
				var z: float = -0.153 + float(reihe) * 0.121
				var nr: int = gruppe * 12 + reihe * 4 + spalte

				k.push(
					Vector3(x + dx, -0.100, z),
					Vector3(180, 0, 0)
				)

				_cp_schalter_oben(k, Vector3.ZERO, nr)
				k.pop()

		for i: int in range(4):
			var dx: float = (float(i) - 1.5) * 0.080

			_rad(
				k, Vector3(x + dx, -0.106, 0.201),
				Vector3.DOWN, 0.017, 0.012,
				CP_SIGNAL if i == 3 else LICHTKALT,
				10, 0.48
			)

	_teil(
		"dachkonsole", k,
		Vector3(0, CP_DECKE, -12.54),
		"cockpit"
	)


# --------------------------------------------------------------------
# Maschinenraum und Versorgung
# --------------------------------------------------------------------

func _versorgung() -> void:
	var am: AABB = w.mass("f_akkubank")
	var hm: AABB = w.mass("halterung")
	var dist: float = hm.size.z - Neubau.NB_BISS * 2.0

	var position: Vector3 = Vector3(
		-1.38, 1.47, HECK - dist - am.end.z
	)

	var ecken: Array = []

	for sign_: float in SEITEN:
		ecken.push_back(Vector3(
			0,
			sign_ * (am.size.y * 0.5 - 0.22),
			am.end.z + hm.size.z * 0.5 - Neubau.NB_BISS
		))

	akku = w.modul_an(
		"akku", "f_akkubank",
		"Aurelia Bordakkumulator",
		620.0, 620,
		Transform3D(Basis.IDENTITY, position),
		ecken, "maschine",
		"Versorgt Innenräume, Navigation und die beiden Turbinen."
	)

	var rueck: AABB = Neubau.grenzen(
		Vector3(-HECKBREITE, 0, HECK),
		Vector3(HECKBREITE, H, HECK + 0.36)
	)

	var vm: AABB = w.mass("f_verteiler")

	verteiler = w.modell(
		"verteiler", "f_verteiler",
		rueck, Vector3.FORWARD, Basis.IDENTITY,
		Vector3(
			akku.end.x + 0.22 + vm.size.x * 0.5,
			akku.get_center().y - rueck.get_center().y,
			0
		),
		"maschine", 0.0, mat_technik
	)

	var luefter: AABB = w.mass("lx_st_lebenserhaltung_schrank")

	_boden(
		"lebenserhaltung",
		"lx_st_lebenserhaltung_schrank",
		"maschine", -2.62,
		SUITE_H + 0.25 + luefter.size.z * 0.5,
		180.0
	)

	var y: float = verteiler.get_center().y
	var z: float = verteiler.get_center().z

	w.stromschiene(
		"hauptsicherung",
		"akku_plus", "verteiler_ein",
		Vector3(akku.end.x, y, z),
		Vector3(verteiler.position.x, y, z),
		Vector3(0, 0.065, 0.065),
		"maschine"
	)

	w.kabelkanal(
		"technikkanal", "maschine",
		Vector3(verteiler.get_center().x, verteiler.end.y, HECK),
		Vector3(verteiler.get_center().x, H, HECK),
		Vector3.FORWARD, ADERN
	)


# --------------------------------------------------------------------
# Außenhaut und Aufbauten
# --------------------------------------------------------------------

func _aussen() -> void:
	var draussen_unten: float = -Neubau.NB_WAND
	var draussen_oben: float = H + Neubau.NB_WAND

	var fl_scale: Vector3 = Vector3(1.32, 1.0, 1.0)

	var fl_mass: AABB = w.gedrehtes_mass(
		"lx_fluegel_breit", Basis.IDENTITY, fl_scale
	)

	var fl_z: float = 3.25

	var sattel: AABB = _block(
		"fluegelsattel",
		Vector3(0, draussen_unten - 0.10, fl_z),
		Vector3(3.40, 0.20, fl_mass.size.z - 0.42),
		PERL, "#haut", 0.035
	)

	fluegel = w.modell(
		"fluegel", "lx_fluegel_breit",
		sattel, Vector3.DOWN, Basis.IDENTITY,
		Vector3.ZERO, "#haut", 0.0, _weiss(), fl_scale
	)

	var fm: AABB = w.mass("lx_heckflosse")
	var flossen_z: float = SUITE_H - fm.size.z * 0.5 - 0.24
	var flossen_x: float = TAILLE - 1.18 - 0.60

	for s: float in SEITEN:
		var seite: String = _seite(s)
		var k: MeshKit = MeshKit.new()

		_aufbauform(
			k,
			Vector2(0.96, fm.size.z + 0.82),
			Vector2(0.53, fm.size.z + 0.16),
			0.18, Vector2(0, 0.06),
			PERL
		)

		_teil(
			"flossenwurzel_" + seite,
			k,
			Vector3(s * flossen_x, draussen_oben, flossen_z - 0.06)
		)

		var fuss: AABB = _block(
			"flossenfuss_" + seite,
			Vector3(s * flossen_x, draussen_oben + 0.24, flossen_z),
			Vector3(0.50, 0.12, fm.size.z + 0.12),
			SILBER, "#haut", 0.025
		)

		w.modell(
			"leitwerk_" + seite,
			"lx_heckflosse", fuss, Vector3.UP,
			Basis.IDENTITY, Vector3.ZERO,
			"#haut", 0.0, _weiss()
		)

	var antenne: AABB = w.mass("lx_antenne_gross")
	var antennen_z: float = 5.92

	var podest: AABB = _block(
		"antennenpodest",
		Vector3(0, draussen_oben + 0.12, antennen_z),
		Vector3(
			antenne.size.x * 0.82,
			0.24,
			antenne.size.z + 0.10
		),
		PERL, "#haut", 0.045
	)

	w.modell(
		"antenne", "lx_antenne_gross",
		podest, Vector3.UP, Basis.IDENTITY,
		Vector3.ZERO, "#haut", 0.0, _weiss()
	)

	_salonmodule()
	_schubschultern()
	_dachtraeger()
	_heckdeck()
	_aussentank()
	_positionslichter()


func _salonmodule() -> void:
	var x: float = HALB + Neubau.NB_WAND

	for s: float in SEITEN:
		var seite: String = _seite(s)

		var felder: Array[Vector2] = [
			Vector2(-5.92, -3.85),
			Vector2(-3.85, EINSTIEG_V)
		]

		if s < 0.0:
			felder.push_back(Vector2(EINSTIEG_V, EINSTIEG_H))

		felder.push_back(Vector2(EINSTIEG_H, 2.08))

		for i: int in range(felder.size()):
			var f: Vector2 = felder[i]
			var laenge: float = f.y - f.x
			var z: float = (f.x + f.y) * 0.5
			var tag: String = "%s_%02d" % [seite, i]
			var ausladung: float = 0.42 if i == 0 else 0.54

			var unten: PackedVector3Array = PackedVector3Array([
				Vector3(s * x, UNTEN, f.x),
				Vector3(
					s * (x + ausladung * 0.65),
					UNTEN + 0.04, f.x
				),
				Vector3(
					s * (x + ausladung * 0.65),
					UNTEN + 0.115, f.x
				),
				Vector3(s * x, UNTEN + 0.115, f.x)
			])

			var hinten: PackedVector3Array = PackedVector3Array([
				Vector3(s * x, UNTEN, f.y),
				Vector3(s * (x + ausladung), UNTEN + 0.04, f.y),
				Vector3(s * (x + ausladung), UNTEN + 0.115, f.y),
				Vector3(s * x, UNTEN + 0.115, f.y)
			])

			w.ringplatte(
				"salonmodul_sims_" + tag,
				unten, hinten, PERL, "#haut", _weiss()
			)

			_block(
				"salonmodul_dach_" + tag,
				Vector3(
					s * (x + ausladung * 0.5),
					OBEN - 0.0575, z
				),
				Vector3(ausladung, 0.115, laenge),
				PORZELLAN, "#haut", 0.014
			)

			_block(
				"salonmodul_schatten_" + tag,
				Vector3(
					s * (x + ausladung * 0.67),
					OBEN - 0.131, z
				),
				Vector3(ausladung * 0.38, 0.032, laenge - 0.10),
				GRAPHIT, "#haut", 0.006
			)

			for ende: int in range(2):
				var zp: float = (
					f.x + 0.035 if ende == 0 else f.y - 0.035
				)

				var tiefe: float = ausladung * 0.55

				_block(
					"salonmodul_spant_%s_%d" % [tag, ende],
					Vector3(
						s * (x + tiefe * 0.5),
						(UNTEN + OBEN) * 0.5 - 0.016,
						zp
					),
					Vector3(
						tiefe,
						OBEN - UNTEN - 0.262,
						0.070
					),
					SILBER, "#haut", 0.007
				)


func _schubschultern() -> void:
	var zwerte: Array[float] = [
		SUITE_H, 9.25, 10.05, 10.95, HECK
	]

	var ausladung: Array[float] = [
		0.12, 0.44, 0.91, 1.30, 1.48
	]

	var hoehe: Array[float] = [
		0.79, 0.74, 0.65, 0.52, 0.40
	]

	for s: float in SEITEN:
		var seite: String = _seite(s)

		for i: int in range(zwerte.size() - 1):
			var z0: float = zwerte[i]
			var z1: float = zwerte[i + 1]
			var x0: float = _breite_bei(z0) + Neubau.NB_WAND
			var x1: float = _breite_bei(z1) + Neubau.NB_WAND
			var tag: String = "%s_%02d" % [seite, i]

			var a: PackedVector3Array = _schulterprofil(
				s, z0, x0, ausladung[i], hoehe[i]
			)

			var b: PackedVector3Array = _schulterprofil(
				s, z1, x1, ausladung[i + 1], hoehe[i + 1]
			)

			w.ringplatte(
				"schubschulter_" + tag,
				a, b, PORZELLAN, "#haut", _weiss()
			)

			var p: PackedVector3Array = PackedVector3Array([
				Vector3(s * x0, 0.76, z0),
				Vector3(s * (x0 + ausladung[i] * 0.65), 0.86, z0),
				Vector3(s * (x0 + ausladung[i] * 0.65), 1.04, z0),
				Vector3(s * x0, 1.04, z0)
			])

			var q: PackedVector3Array = PackedVector3Array([
				Vector3(s * x1, 0.76, z1),
				Vector3(s * (x1 + ausladung[i + 1] * 0.65), 0.86, z1),
				Vector3(s * (x1 + ausladung[i + 1] * 0.65), 1.04, z1),
				Vector3(s * x1, 1.04, z1)
			])

			w.ringplatte(
				"schulterkanal_" + tag,
				p, q, GRAPHIT, "#haut", _metall()
			)

		_gepaeck(s)


static func _schulterprofil(
	s: float,
	z: float,
	x: float,
	ausladung: float,
	h: float
) -> PackedVector3Array:
	var mitte: float = 1.71

	return PackedVector3Array([
		Vector3(s * x, mitte - h * 0.78, z),
		Vector3(s * (x + ausladung), mitte - h * 0.30, z),
		Vector3(s * (x + ausladung), mitte + h * 0.30, z),
		Vector3(s * x, mitte + h, z)
	])


func _gepaeck(s: float) -> void:
	var seite: String = _seite(s)
	var z0: float = 8.10
	var z1: float = 8.30
	var x0: float = _breite_bei(z0) + Neubau.NB_WAND
	var x1: float = _breite_bei(z1) + Neubau.NB_WAND

	var a: PackedVector3Array = PackedVector3Array([
		Vector3(s * x0, 0.94, z0),
		Vector3(s * (x0 + 0.16), 0.94, z0),
		Vector3(s * (x0 + 0.16), 2.29, z0),
		Vector3(s * x0, 2.29, z0)
	])

	var b: PackedVector3Array = PackedVector3Array([
		Vector3(s * x1, 0.94, z1),
		Vector3(s * (x1 + 0.16), 0.94, z1),
		Vector3(s * (x1 + 0.16), 2.29, z1),
		Vector3(s * x1, 2.29, z1)
	])

	w.ringplatte(
		"gepaeckhalter_" + seite,
		a, b, TITAN, "#haut", _metall()
	)

	var k: MeshKit = MeshKit.new()
	var x: float = maxf(x0, x1) + 0.16
	var delta: float = absf(x1 - x0)

	if delta > 0.0001:
		var c: PackedVector3Array = PackedVector3Array([
			Vector3(s * (x0 + 0.16), 0.97, z0),
			Vector3(s * (x + 0.04), 0.97, z0),
			Vector3(s * (x + 0.04), 2.26, z0),
			Vector3(s * (x0 + 0.16), 2.26, z0)
		])

		var d: PackedVector3Array = PackedVector3Array([
			Vector3(s * (x1 + 0.16), 0.97, z1),
			Vector3(s * (x + 0.04), 0.97, z1),
			Vector3(s * (x + 0.04), 2.26, z1),
			Vector3(s * (x1 + 0.16), 2.26, z1)
		])

		w.ringplatte(
			"gepaeckanschlag_" + seite,
			c, d, GRAPHIT, "#haut", _metall()
		)

		x += 0.04

	for i: int in range(2):
		var y: float = 1.29 + float(i) * 0.65

		_b(
			k, Vector3(s * 0.155, y, 0),
			Vector3(0.31, 0.56, 0.34),
			HOLZ_DUNKEL if i == 0 else GRAPHIT, 0.045
		)

		for t: float in SEITEN:
			_b(
				k, Vector3(s * 0.324, y + t * 0.16, 0),
				Vector3(0.028, 0.046, 0.27),
				CHAMPAGNER, 0.006
			)

	_teil(
		"reisegepaeck_" + seite,
		k, Vector3(s * x, 0, 8.20)
	)


# --------------------------------------------------------------------
# Navigationsbrücke und versenkte Dachfelder
# --------------------------------------------------------------------

func _dachtraeger() -> void:
	var dach: float = H + Neubau.NB_WAND
	var z: float = -10.56
	var k: MeshKit = MeshKit.new()

	for s: float in SEITEN:
		for t: float in SEITEN:
			_b(
				k, Vector3(s * 1.38, 0.055, t * 0.91),
				Vector3(0.40, 0.11, 0.48),
				PERL, 0.025
			)

			_b(
				k, Vector3(s * 1.38, 0.205, t * 0.91),
				Vector3(0.16, 0.19, 0.23),
				TITAN, 0.016
			)

		_b(
			k, Vector3(s * 1.38, 0.365, 0),
			Vector3(0.18, 0.13, 2.52),
			SILBER, 0.018
		)

	for i: int in range(4):
		var dz: float = -1.08 + float(i) * 0.72

		_b(
			k, Vector3(0, 0.365, dz),
			Vector3(2.58, 0.105, 0.125),
			TITAN, 0.013
		)

	_teil("navigationsbruecke", k, Vector3(0, dach, z))

	var geraet: MeshKit = MeshKit.new()

	_b(
		geraet, Vector3(0, 0.085, 0),
		Vector3(1.58, 0.17, 0.84),
		GRAPHIT, 0.042
	)

	_b(
		geraet, Vector3(0, 0.196, 0),
		Vector3(1.46, 0.052, 0.74),
		PORZELLAN, 0.015
	)

	for s: float in SEITEN:
		_rad(
			geraet, Vector3(s * 0.49, 0.269, 0),
			Vector3.UP, 0.143, 0.094,
			SILBER, 24
		)

		_rad(
			geraet, Vector3(s * 0.49, 0.348, 0),
			Vector3.UP, 0.104, 0.064,
			NACHT, 24
		)

	_teil(
		"navigationselektronik",
		geraet,
		Vector3(0, dach + 0.4175, z)
	)

	var lampen: MeshKit = MeshKit.new()

	_b(
		lampen, Vector3.ZERO,
		Vector3(2.32, 0.18, 0.11),
		GRAPHIT, 0.018
	)

	for i: int in range(8):
		var x: float = (float(i) - 3.5) * 0.275

		_rad(
			lampen, Vector3(x, 0, -0.068),
			Vector3.FORWARD, 0.066, 0.026,
			SILBER, 16
		)

		_rad(
			lampen, Vector3(x, 0, -0.091),
			Vector3.FORWARD, 0.049, 0.020,
			LICHTWARM, 16, 0.88
		)

	_teil(
		"navigationslicht",
		lampen,
		Vector3(0, dach + 0.365, z - 1.1975)
	)


func _heckdeck() -> void:
	var dach: float = H + Neubau.NB_WAND
	var k: MeshKit = MeshKit.new()

	k.push(Vector3(0, 0.09, 0), Vector3(-90, 0, 0))

	_rahmen(
		k, Vector3.ZERO,
		3.44, 2.52, 0.16, 0.18,
		0.32, PORZELLAN
	)

	k.pop()

	_b(
		k, Vector3(0, 0.021, 0),
		Vector3(2.96, 0.042, 2.04),
		NACHT, 0.012
	)

	for i: int in range(9):
		var z: float = (float(i) - 4.0) * 0.215
		var breite: float = 2.76 - absf(float(i) - 4.0) * 0.055

		_b(
			k, Vector3(0, 0.083, z),
			Vector3(breite, 0.082, 0.083),
			SILBER if i % 3 == 0 else TITAN,
			0.012
		)

	_teil(
		"heckdeck_wanne",
		k, Vector3(0, dach, 10.33)
	)

	for s: float in SEITEN:
		var seite: String = _seite(s)

		var a: PackedVector3Array = PackedVector3Array([
			Vector3(s * 1.91, dach, 8.89),
			Vector3(s * 3.51, dach, 8.89),
			Vector3(s * 3.38, dach + 0.17, 8.89),
			Vector3(s * 2.02, dach + 0.37, 8.89)
		])

		var b: PackedVector3Array = PackedVector3Array([
			Vector3(s * 1.91, dach, 11.73),
			Vector3(s * 3.67, dach, 11.73),
			Vector3(s * 3.57, dach + 0.055, 11.73),
			Vector3(s * 2.02, dach + 0.115, 11.73)
		])

		w.ringplatte(
			"heckdeck_ruecken_" + seite,
			a, b, PERL, "#haut", _weiss()
		)


func _aussentank() -> void:
	var tm: AABB = w.mass("lx_zusatztank_extern")

	var hinten: float = HECK - 0.20 - tm.size.z * 0.5
	var z: float = SALON_V + 0.56 + tm.size.z * 0.5

	if hinten - tm.size.z * 0.5 >= fluegel.end.z + 0.18:
		z = hinten

	tank = w.tank_unter_deck(
		"aussentank",
		"lx_zusatztank_extern",
		"Aurelia Reservetank",
		890.0, 740,
		0.0, z,
		-Neubau.NB_WAND,
		0.18, 1.08, SILBER,
		"Abnehmbarer Reservetank für Langstreckenflüge."
	)


func _positionslichter() -> void:
	var dach: float = H + Neubau.NB_WAND
	var x: float = HALB - 1.18 + Neubau.NB_WAND - 0.23
	var z: float = (SALON_V - 5.92) * 0.5

	for s: float in SEITEN:
		var seite: String = _seite(s)
		var farbe: Color = ROT if s < 0.0 else GRUEN

		var fuss: AABB = _block(
			"position_fuss_" + seite,
			Vector3(s * x, dach + 0.025, z),
			Vector3(0.17, 0.050, 0.30),
			GRAPHIT, "#haut", 0.008
		)

		var k: MeshKit = MeshKit.new()
		k.mat(farbe, 0.05, 0.18, 1.0)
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

		o.position = Neubau.flaeche(
			b, Vector3.UP
		) + Vector3.UP * 0.055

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


# --------------------------------------------------------------------
# Sichtbare Luftführung und indirekte Deckenbeleuchtung
# --------------------------------------------------------------------

func _luftfuehrung() -> void:
	for s: float in SEITEN:
		var seite: String = _seite(s)

		_luftkanal(
			"luftkanal_cockpit_" + seite,
			"cockpit", s * 0.49, -12.15, SALON_V
		)

		_luftkanal(
			"luftkanal_salon_" + seite,
			"salon", s * 0.49, SALON_V, SALON_H
		)

		_luftkanal(
			"luftkanal_gang_" + seite,
			"gang", s * 0.49, SALON_H, SUITE_H
		)

		_luftkanal(
			"luftkanal_maschine_" + seite,
			"maschine", s * 0.49, SUITE_H, HECK - 0.32
		)

		_lichtvoute(s)


func _luftkanal(
	id: String,
	raum: String,
	x: float,
	z0: float,
	z1: float
) -> void:
	var k: MeshKit = MeshKit.new()
	var l: float = z1 - z0

	_stoff(k, INNEN_KANAL)

	k.frame(
		MeshKit.round_rect(0.25, 0.185, 0.045, 3),
		MeshKit.round_rect(0.204, 0.139, 0.022, 3),
		l
	)

	var breite: float = 0.21
	var laenge: float = minf(0.84, l - 0.16)

	if laenge > 0.24:
		k.push(Vector3(0, -0.1115, 0), Vector3(90, 0, 0))

		_rahmen(
			k, Vector3.ZERO,
			breite, laenge, 0.022, 0.038,
			0.035, INNEN_RAHMEN
		)

		k.pop()

		for i: int in range(7):
			var z: float = (
				(float(i) - 3.0) * (laenge - 0.10) / 7.0
			)

			_b(
				k, Vector3(0, -0.1055, z),
				Vector3(0.15, 0.026, 0.026),
				INNEN_FUGE, 0.005
			)

	_teil(
		id, k,
		Vector3(x, H - 0.0925, (z0 + z1) * 0.5),
		raum
	)


func _lichtvoute(s: float) -> void:
	var k: MeshKit = MeshKit.new()
	var l: float = 6.82

	_b(
		k, Vector3(0, -0.045, 0),
		Vector3(0.32, 0.09, l),
		INNEN_NEBEL, 0.018
	)

	_b(
		k, Vector3(s * 0.132, -0.135, 0),
		Vector3(0.056, 0.09, l - 0.08),
		INNEN_RAHMEN, 0.009
	)

	_b(
		k, Vector3(-s * 0.015, -0.101, 0),
		Vector3(0.15, 0.022, l - 0.16),
		LICHTWARM if s < 0.0 else LICHTKALT,
		0.005, 0.48
	)

	_teil(
		"salon_voute_" + _seite(s),
		k, Vector3(s * 3.47, H, -1.91),
		"salon"
	)


# --------------------------------------------------------------------
# Beleuchtung
# --------------------------------------------------------------------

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

	var platz: float = 2.0 * minf(
		z - b.position.z,
		b.end.z - z
	)

	laenge = minf(laenge, platz - 0.12)

	if laenge <= 0.0:
		return

	w.lichtband(id, raum, b.end.y, x, z, laenge, s)

	if not lichtkreise.has(raum):
		lichtkreise[raum] = id


func _beleuchtung() -> void:
	_leuchte(
		"licht_cockpit", "cockpit",
		cockpit, 0.0, -11.18, lux
	)

	_leuchte(
		"licht_navigation", "cockpit",
		cockpit, 0.0, -8.32, lux
	)

	_leuchte(
		"licht_salon", "salon",
		salon, -2.35, -4.35, lux
	)

	_leuchte(
		"licht_salon_bb", "salon",
		salon, -2.26, -0.48, lux
	)

	_leuchte(
		"licht_salon_sb", "salon",
		salon, 2.12, -3.72, lux
	)

	_leuchte(
		"licht_einstieg", "salon",
		salon, 2.24, 0.77, lux
	)

	_leuchte(
		"licht_gang", "gang",
		gang, 0.0, 5.62, lux
	)

	_leuchte(
		"licht_suite_bb", "suite_bb",
		suite_bb, -2.70, 5.55, lux
	)

	_leuchte(
		"licht_suite_sb", "suite_sb",
		suite_sb, 2.70, 5.55, lux
	)

	_leuchte(
		"licht_maschine", "maschine",
		maschine, 0.0, 9.58, technik
	)


# --------------------------------------------------------------------
# Bordsysteme
# --------------------------------------------------------------------

func _verbraucher(
	id: String,
	titel: String,
	teil: String
) -> void:
	w.geraet({
		"n": id,
		"t": titel,
		"steht": teil,
		"braucht": {"strom": "bord"}
	})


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

	_verbraucher("rechner", "Navigationsrechner", "navigation")
	_verbraucher("kurs", "Fahrstand", "fahrpult")
	_verbraucher("sensorik", "Fernsensoren", "sensor")
	_verbraucher("funk", "Langstreckenfunk", "antenne")
	_verbraucher("leben", "Lebenserhaltung", "lebenserhaltung")
	_verbraucher("sprung", "Sprungantrieb", "sprungring")

	_verbraucher(
		"dachnavigation",
		"Navigationsbrücke",
		"navigationselektronik"
	)

	for seite: String in ["bb", "sb"]:
		_verbraucher(
			"triebwerk_" + seite,
			"Turbine " + (
				"Backbord" if seite == "bb" else "Steuerbord"
			),
			"turbine_" + seite
		)


# --------------------------------------------------------------------
# Kontrollvolumen
# --------------------------------------------------------------------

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

	# Freier Zugang bis unmittelbar hinter die Pilotensitze.
	w.freiraum(
		"cockpit_zugang_mitte",
		Neubau.grenzen(
			Vector3(-0.36, 0.10, -11.39),
			Vector3(0.36, 2.08, -10.80)
		)
	)

	for s: float in SEITEN:
		w.freiraum(
			"cockpit_zugang_" + _seite(s),
			Neubau.grenzen(
				Vector3(s * 0.62, 0.12, -11.20),
				Vector3(s * 1.48, 2.05, -10.20)
			)
		)

	w.freiraum(
		"einstieg_licht",
		Neubau.grenzen(
			Vector3(HALB, 1.055, EINSTIEG_V + 0.08),
			Vector3(
				HALB + Neubau.NB_WAND,
				OBEN - 0.025,
				EINSTIEG_H - 0.08
			)
		)
	)

	w.freiraum(
		"salon_frei_bb",
		Neubau.grenzen(
			Vector3(-3.95, 0.08, SALON_V + 0.15),
			Vector3(-0.68, 2.18, SALON_H - 0.15)
		)
	)

	w.freiraum(
		"salon_frei_sb",
		Neubau.grenzen(
			Vector3(0.68, 0.08, SALON_V + 0.15),
			Vector3(3.55, 2.18, SALON_H - 0.15)
		)
	)

	for s: float in SEITEN:
		w.freiraum(
			"suite_frei_" + _seite(s),
			Neubau.grenzen(
				Vector3(
					s * 1.30,
					0.08,
					SALON_H + TRENNWAND + 0.15
				),
				Vector3(
					s * 3.60,
					2.18,
					SUITE_H - TRENNWAND - 0.15
				)
			)
		)

	print(
		"Aurelia | %d Stationen | Frontneigung %.2f Grad"
		% [ringe.size(), rad_to_deg(atan(BUGRAKE))]
	)

	print(
		"Aurelia | Salon %.2f m | Taille %.2f m | Heck %.2f m"
		% [HALB * 2.0, TAILLE * 2.0, HECKBREITE * 2.0]
	)

	print(
		"Aurelia | Einstieg %.3f x %.3f m | Gang %.3f m"
		% [
			einstieg.size.z,
			einstieg.size.y,
			GANG * 2.0 - 0.45
		]
	)

	print(
		"Aurelia | Doppelsteuerstand | Cockpitschultern %.2f m"
		% CP_DECKE
	)


# --------------------------------------------------------------------
# Anzeigenamen für geborgene und abgeschnittene Teile
# --------------------------------------------------------------------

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
		"cockpit_glas_": "Untere Bugscheibe",
		"cockpit_decke_": "Kanzeldeckenplatte",
		"cockpit_dachschraege_": "Kanzelschräge",
		"cockpit_haenger_": "Kanzelaufhängung",
		"cockpit_blende_": "Kanzelblende",
		"cockpit_leiste_": "Orientierungsleiste",
		"fahrpult": "Fahrstand",
		"instrumententafel_": "Pilotentafel",
		"pilotensitz_": "Pilotensessel",
		"steuerknueppel_": "Steuerknüppel",
		"pedal_": "Steuerpedal",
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
		"fluegelsattel": "Tragflügelsattel",
		"lx_fluegel_breit": "Tragflügel",
		"flossenfuss_": "Leitwerkslager",
		"flossenwurzel_": "Leitwerkswurzel",
		"lx_heckflosse": "Heckflosse",
		"lx_turbine_flach": "Flachturbine",
		"turbinenlager_": "Turbinenlager",
		"lx_ftl_ring": "Sprungring",
		"sprunganker": "Sprunganker",
		"lx_antenne_gross": "Parabolantenne",
		"lx_sensorleiste": "Sensorleiste",
		"lx_scheinwerferarray": "Scheinwerferleiste",
		"lx_zusatztank_extern": "Reservetank",
		"tankkonsole_": "Tankhalterung",
		"aussentank_konsole_": "Tankkonsole",
		"gondel_bett_": "Turbinenbett",
		"gondel_holm_": "Turbinenholm",
		"gondel_haube_": "Turbinenhaube",
		"gondel_wange_": "Gondelverkleidung",
		"gondel_zierleiste_": "Messingleiste",
		"gondel_waermetauscher_": "Turbinenwärmetauscher",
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
		"scheibe": "Sicherheitsglas",
		"salonmodul_sims_": "Auskragender Fenstersims",
		"salonmodul_dach_": "Fensterüberstand",
		"salonmodul_schatten_": "Fensterblende",
		"salonmodul_spant_": "Fenstermodulspant",
		"schubschulter_": "Antriebsschulter",
		"schulterkanal_": "Schulterverkleidung",
		"heckdeck_wanne": "Versenktes Maschinenfeld",
		"heckdeck_ruecken_": "Maschinenhausverkleidung",
		"navigationsbruecke": "Navigationsträger",
		"navigationselektronik": "Navigationselektronik",
		"navigationslicht": "Navigationsscheinwerfer",
		"gepaeckhalter_": "Gepäckhalter",
		"gepaeckanschlag_": "Gepäckanschlag",
		"reisegepaeck_": "Reisegepäck",
		"seitenkonsole_": "Pilotenkonsole",
		"mittelpedestal": "Schubhebelkonsole",
		"dachkonsole": "Überkopfkonsole",
		"fernseher": "Salonbildschirm",
		"medienfach_": "Medienfach",
		"kleiderschrank_": "Kabinenstaufach",
		"kopfteil_": "Gepolstertes Kopfteil",
		"cockpit_pflanzen": "Rankwand",
		"salon_pflanzen": "Rankwand",
		"pflanzen_": "Kabinenbegrünung",
		"luftkanal_": "Lüftungskanal",
		"salon_voute_": "Indirekte Salonbeleuchtung"
	}

extends RefCounted

## PACK ESEL II
##
## Kuestenschlepper im Asteroidenguertel.
## Vorverlegte, geneigte Fahrerkabine.
## Offene Ladeplattform mit drei unabhaengigen Spanngurten.
## Die vier Landebeine greifen an den seitlichen Laengstraegern an.

const DECKBREITE: float = 5.20
const DECKDICKE: float = 0.160
const KIELHOEHE: float = 0.640

const KABINE: Vector3 = Vector3(4.00, 2.65, 4.00)
const MASCHINE: Vector3 = Vector3(2.32, 2.50, 4.12)

const EINGANG: Vector2 = Vector2(1.44, 1.90)

const BUGLAENGE: float = 1.72
const BUGSTEIGUNG: float = 0.320
const BUGPUFFER: float = 0.140

const SCHUBBALKEN: float = 0.46
const MOTORFLANSCH: float = 0.34
const MOTORABSTAND: float = 0.32

const FRACHTSPIEL: float = 0.80
const RAHMENRAND: float = 0.09

const ROTORANGE: Color = Color("b95025")
const ORANGE: Color = Color("d06b30")
const REPARATUR: Color = Color("87442e")
const GRUND: Color = Color("794038")
const STAHL: Color = Color("526066")
const DUNKEL: Color = Color("29363b")
const ALU: Color = Color("a6b0ac")
const GELB: Color = Color("dba23a")
const GURT: Color = Color("db922c")

const ADERN: Array[Color] = [
	Color("a44535"),
	Color("e2ad39"),
	Color("477994")
]

var w: Neubau
var fahrstil: Neubau.Baustil
var werkstil: Neubau.Baustil

var deck: AABB
var kab: AABB
var mas: AABB
var kab_aussen: AABB
var mas_aussen: AABB
var frachtfeld: AABB
var nase: AABB

var kiel_mitte: AABB
var kiel_links: AABB
var kiel_rechts: AABB

var motor_x: float
var ladung: AABB
var rahmen_links: AABB
var rahmen_rechts: AABB

var akku: AABB
var verteiler: AABB
var rechner: AABB
var pult: AABB
var kopfpult: AABB

var licht_k1: AABB
var licht_k2: AABB
var licht_m1: AABB
var licht_m2: AABB


func bauen(werft: Neubau) -> void:
	w = werft
	w.plan.d.titel = "Packesel"

	_stile()
	_aufteilen()
	_unterbau()
	_bug()
	_kabine()
	_maschinenschacht()
	_fracht()
	_antriebe()
	_bordnetz()
	_freie_wege()


func _stile() -> void:
	fahrstil = Neubau.Baustil.new()
	fahrstil.bleche = [
		Color("c85f29"),
		Color("bc5427"),
		Color("c36530"),
		Color("a54a29"),
		Color("c75b25"),
		Color("94442c"),
		Color("824238"),
		Color("d37132"),
		Color("ab562d"),
		Color("bd5b2b"),
		Color("a94e25")
	]
	fahrstil.innen = [
		Color("b5ab91"),
		Color("a69a82"),
		Color("a99f88"),
		Color("b9af95"),
		Color("a69d87")
	]
	fahrstil.spant = Color("394848")
	fahrstil.boden = Color("59605a")
	fahrstil.decke = Color("c2b9a2")
	fahrstil.kante = Color("95442a")
	fahrstil.akzent = Color("c46b32")
	fahrstil.rost = Color("3b4645")
	fahrstil.licht = Color(1.0, 0.76, 0.51)
	fahrstil.raster = Vector2(1.27, 1.02)
	fahrstil.innenraster = Vector2(1.06, 0.88)
	fahrstil.bodenraster = Vector2(0.88, 0.85)
	fahrstil.kante_breite = 0.26
	fahrstil.rost_jedes = 5
	fahrstil.tex_scale = 0.82
	fahrstil.grime = 0.30
	fahrstil.wear = 0.34
	fahrstil.lichtenergie = 1.38
	fahrstil.lichtweite = 4.55

	werkstil = Neubau.Baustil.new()
	werkstil.bleche = [
		Color("9a482b"),
		Color("ba5528"),
		Color("894232"),
		Color("a9502a"),
		Color("b16133"),
		Color("7d4037"),
		Color("b95225"),
		Color("bd622f")
	]
	werkstil.innen = [
		Color("697779"),
		Color("5a686d"),
		Color("68736f"),
		Color("74807d")
	]
	werkstil.boden = Color("404d53")
	werkstil.decke = Color("87928c")
	werkstil.rost = Color("344249")
	werkstil.spant = Color("34434a")
	werkstil.kante = Color("784434")
	werkstil.akzent = Color("af5b30")
	werkstil.licht = Color(1.0, 0.88, 0.69)
	werkstil.raster = Vector2(1.03, 0.91)
	werkstil.innenraster = Vector2(0.81, 0.78)
	werkstil.bodenraster = Vector2(0.78, 0.74)
	werkstil.kante_breite = 0.26
	werkstil.rost_jedes = 2
	werkstil.tex_scale = 0.91
	werkstil.grime = 0.39
	werkstil.wear = 0.40
	werkstil.lichtenergie = 1.28
	werkstil.lichtweite = 4.15
	werkstil.farbstart = 3

	w.stil = fahrstil


## --------------------------------------------------------------------
## Hauptmasse
## --------------------------------------------------------------------

func _aufteilen() -> void:
	var wand: float = Neubau.NB_WAND
	var motor: AABB = w.mass("ct_triebwerk")
	var container: AABB = w.gedrehtes_mass(
		"ut_container_instrumente",
		Basis(Vector3.UP, PI * 0.5)
	)

	var kab_laenge: float = KABINE.z + wand
	var mas_laenge: float = MASCHINE.z + wand * 2.0
	var fracht_laenge: float = container.size.z + FRACHTSPIEL * 2.0

	var laenge: float = kab_laenge + fracht_laenge + mas_laenge
	var gesamt: float = (
		BUGLAENGE
		+ BUGPUFFER
		+ laenge
		+ SCHUBBALKEN
		+ MOTORFLANSCH
		+ motor.size.z
	)

	var z0: float = -gesamt * 0.5 + BUGLAENGE + BUGPUFFER

	deck = AABB(
		Vector3(-DECKBREITE * 0.5, -DECKDICKE, z0),
		Vector3(DECKBREITE, DECKDICKE, laenge)
	)

	kab = AABB(
		Vector3(-KABINE.x * 0.5, deck.end.y + wand, z0),
		KABINE
	)

	mas = AABB(
		Vector3(
			-MASCHINE.x * 0.5,
			deck.end.y + wand,
			deck.end.z - wand - MASCHINE.z
		),
		MASCHINE
	)

	kab_aussen = kab.grow(wand)
	kab_aussen.position.z += wand
	kab_aussen.size.z -= wand

	mas_aussen = mas.grow(wand)

	frachtfeld = AABB(
		Vector3(
			deck.position.x,
			deck.position.y,
			kab_aussen.end.z
		),
		Vector3(
			deck.size.x,
			deck.size.y,
			mas_aussen.position.z - kab_aussen.end.z
		)
	)

	motor_x = (motor.size.x + MOTORABSTAND) * 0.5


## --------------------------------------------------------------------
## Tragwerk
## --------------------------------------------------------------------

func _unterbau() -> void:
	var abschnitte: Array[AABB] = [
		AABB(
			deck.position,
			Vector3(deck.size.x, deck.size.y, kab_aussen.size.z)
		),
		frachtfeld,
		AABB(
			Vector3(deck.position.x, deck.position.y, mas_aussen.position.z),
			Vector3(deck.size.x, deck.size.y, mas_aussen.size.z)
		)
	]

	for i: int in range(abschnitte.size()):
		var grund: AABB = abschnitte[i]
		var nx: int = 3
		var nz: int = 4 if i == 1 else 3

		for ix: int in range(nx):
			for iz: int in range(nz):
				var r: Rect2 = Rect2(
					grund.position.x,
					grund.position.z,
					grund.size.x,
					grund.size.z
				)

				var fl: Rect2 = Neubau._nb_kachel(r, ix, iz, nx, nz)

				if iz == 0 and i > 0:
					fl.position.y += Neubau.NB_FUGE * 0.5
					fl.size.y -= Neubau.NB_FUGE * 0.5

				if iz == nz - 1 and i < abschnitte.size() - 1:
					fl.size.y -= Neubau.NB_FUGE * 0.5

				var b: AABB = AABB(
					Vector3(fl.position.x, deck.position.y, fl.position.y),
					Vector3(fl.size.x, DECKDICKE, fl.size.y)
				)

				var col: Color = STAHL
				if i == 1:
					col = Color("4c595c") if (ix + iz) % 3 != 0 else Color("5b6260")
				else:
					col = Color("6b493c") if (ix + iz) % 2 == 0 else Color("794a35")

				w.block(
					"deck_%d_%d_%d" % [i, ix, iz],
					b,
					col,
					"#haut",
					0.010,
					false
				)

	kiel_mitte = _laengstraeger("kiel_mitte", 0.0, 0.42, DUNKEL)
	kiel_links = _laengstraeger("kiel_bb", -motor_x, 0.34, STAHL)
	kiel_rechts = _laengstraeger("kiel_sb", motor_x, 0.34, STAHL)

	# Zwischen den drei durchgehenden Kielen bleiben offene Felder.
	var balken: Array[AABB] = [
		kiel_links,
		kiel_mitte,
		kiel_rechts
	]

	var stationen: Array[float] = [
		kab_aussen.get_center().z,
		frachtfeld.position.z,
		frachtfeld.get_center().z,
		frachtfeld.end.z,
		mas_aussen.get_center().z
	]

	for j: int in range(stationen.size()):
		for i: int in range(balken.size() - 1):
			var a: AABB = balken[i]
			var b: AABB = balken[i + 1]
			var tief: float = 0.18

			var q: AABB = AABB(
				Vector3(
					a.end.x,
					a.position.y,
					stationen[j] - tief * 0.5
				),
				Vector3(b.position.x - a.end.x, a.size.y, tief)
			)

			w.block(
				"quer_%d_%d" % [j, i],
				q,
				STAHL,
				"#haut",
				0.010,
				false
			)

	_seitenschultern()
	_landegestell()
	_steuerduesen()


func _laengstraeger(
	id: String,
	x: float,
	breite: float,
	farbe: Color
) -> AABB:
	var b: AABB = AABB(
		Vector3(
			x - breite * 0.5,
			deck.position.y - KIELHOEHE,
			deck.position.z
		),
		Vector3(breite, KIELHOEHE, deck.size.z)
	)

	return w.block(
		id,
		b,
		farbe,
		"#haut",
		0.018,
		false
	)


func _seitenschultern() -> void:
	var innen_x: float = kiel_rechts.end.x
	var rand_x: float = deck.end.x
	var unten: float = kiel_mitte.position.y
	var oben: float = deck.position.y
	var knick_x: float = rand_x - 0.28
	var knick_y: float = unten + 0.30
	var zahl: int = 9

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"

		var umriss: PackedVector2Array = PackedVector2Array([
			Vector2(s * innen_x, unten),
			Vector2(s * knick_x, unten),
			Vector2(s * rand_x, knick_y),
			Vector2(s * rand_x, oben),
			Vector2(s * innen_x, oben)
		])

		for i: int in range(zahl):
			var z0: float = lerpf(
				deck.position.z,
				deck.end.z,
				float(i) / float(zahl)
			)
			var z1: float = lerpf(
				deck.position.z,
				deck.end.z,
				float(i + 1) / float(zahl)
			)

			if i != 0:
				z0 += Neubau.NB_FUGE * 0.5
			if i != zahl - 1:
				z1 -= Neubau.NB_FUGE * 0.5

			var col: Color = w.blechfarbe(werkstil, i, 1, 2)

			w.profil_z(
				"schulter_%s_%d" % [seite, i],
				umriss,
				z0,
				z1,
				col,
				0.014,
				w.blechmaterial(werkstil)
			)

		# Kurze Scheuerschuhe auf dem geraden oberen Teil.
		for i: int in range(3):
			var z: float = lerpf(
				frachtfeld.position.z,
				frachtfeld.end.z,
				float(i + 1) / 4.0
			)

			var b: AABB = Neubau.kasten(
				Vector3(
					s * (rand_x + 0.052),
					(oben + knick_y) * 0.5,
					z
				),
				Vector3(0.104, 0.19, 1.08)
			)

			w.block(
				"scheuerschuh_%s_%d" % [seite, i],
				b,
				DUNKEL,
				"#haut",
				0.020,
				false
			)


func _landegestell() -> void:
	var x: float = (
		kiel_rechts.end.x
		+ deck.end.x
		- 0.28
	) * 0.5

	var stationen: Array[float] = [
		kab_aussen.get_center().z,
		mas_aussen.get_center().z
	]

	for s: float in [-1.0, 1.0]:
		for i: int in range(stationen.size()):
			var id: String = "bein_%s_%d" % [
				"bb" if s < 0.0 else "sb",
				i
			]

			var anschlag: Vector3 = Vector3(
				x * s,
				kiel_mitte.position.y,
				stationen[i]
			)

			var sockel: AABB = Neubau.kasten(
				anschlag + Vector3.DOWN * 0.090,
				Vector3(0.40, 0.18, 0.68)
			)

			w.block(id + "_sockel", sockel, REPARATUR)

			var p0: Vector3 = Neubau.flaeche(sockel, Vector3.DOWN)
			var p1: Vector3 = p0 + Vector3.DOWN * 0.30
			var p2: Vector3 = p1 + Vector3.DOWN * 0.105
			var p3: Vector3 = p2 + Vector3.DOWN * 0.30

			w.zylinder(
				id + "_daempfer",
				p0,
				p1,
				0.155,
				ROTORANGE,
				"#haut",
				0.132
			)

			w.zylinder(
				id + "_manschette",
				p1,
				p2,
				0.148,
				DUNKEL
			)

			w.zylinder(
				id + "_kolben",
				p2,
				p3,
				0.080,
				ALU
			)

			var fuss: AABB = Neubau.kasten(
				p3 + Vector3.DOWN * 0.065,
				Vector3(0.64, 0.13, 0.83)
			)

			w.block(
				id + "_fuss",
				fuss,
				STAHL,
				"#haut",
				0.038,
				false
			)

			var sohle: AABB = Neubau.anschluss(
				fuss,
				Vector3.DOWN,
				Vector3(0.58, 0.055, 0.76)
			)

			w.block(
				id + "_sohle",
				sohle,
				DUNKEL,
				"#haut",
				0.014,
				false
			)


func _steuerduesen() -> void:
	var z_v: float = kab_aussen.position.z + kab_aussen.size.z * 0.19
	var z_h: float = mas_aussen.end.z - mas_aussen.size.z * 0.18

	for s: float in [-1.0, 1.0]:
		for i: int in range(2):
			var z: float = z_v if i == 0 else z_h
			var n: Vector3 = Vector3.RIGHT * s

			var p: Vector3 = Vector3(
				s * deck.size.x * 0.5,
				deck.position.y - 0.165,
				z
			)

			_duese(
				"steuer_%s_%d" % ["bb" if s < 0.0 else "sb", i],
				p,
				n
			)

	# Zwei nach unten gerichtete Duesen zum Abheben.
	for s: float in [-1.0, 1.0]:
		var x: float = s * (
			kiel_rechts.end.x + deck.end.x - 0.28
		) * 0.5

		_duese(
			"hub_" + ("bb" if s < 0.0 else "sb"),
			Vector3(
				x,
				kiel_mitte.position.y,
				frachtfeld.get_center().z
			),
			Vector3.DOWN
		)


func _duese(id: String, p: Vector3, n: Vector3) -> void:
	var ende: Vector3 = p + n * 0.075

	w.zylinder(
		id + "_fuss",
		p,
		ende,
		0.145,
		STAHL
	)

	var k: MeshKit = MeshKit.new()
	k.mat(DUNKEL, 0.74, 0.42)
	k.lathe(PackedVector2Array([
		Vector2(0.105, 0.000),
		Vector2(0.086, 0.055),
		Vector2(0.145, 0.205),
		Vector2(0.145, 0.225),
		Vector2(0.115, 0.225),
		Vector2(0.060, 0.062),
		Vector2(0.065, 0.000),
		Vector2(0.105, 0.000)
	]), 16)

	w.netzteil(
		id + "_glocke",
		k,
		ende,
		MeshKit.basis_y(n),
		"#haut",
		Look.variant(0.92, 0.45, 0.46)
	)


## --------------------------------------------------------------------
## Bug und Fahrstand
## --------------------------------------------------------------------

func _bug() -> void:
	var halb: float = deck.size.x * 0.5
	var y0: float = kiel_mitte.position.y
	var y1: float = deck.end.y

	# Die Nase ruht auf einer nach vorn schmaler werdenden
	# massiven Kielverlaengerung.
	var umriss: PackedVector2Array = PackedVector2Array([
		Vector2(-halb, 0.0),
		Vector2(halb, 0.0),
		Vector2(halb, BUGLAENGE * 0.40),
		Vector2(halb - 0.44, BUGLAENGE),
		Vector2(-halb + 0.44, BUGLAENGE),
		Vector2(-halb, BUGLAENGE * 0.40)
	])

	var k: MeshKit = MeshKit.new()
	k.mat(REPARATUR, 0.48, 0.62)
	k.extrude(umriss, y1 - y0, 0.035)

	var p: Vector3 = Vector3(
		deck.get_center().x,
		(y0 + y1) * 0.5,
		deck.position.z
	)

	var bug: AABB = w.netzteil(
		"bugkiel",
		k,
		p,
		Basis(Vector3.RIGHT, -PI * 0.5),
		"#haut",
		w.blechmaterial(werkstil)
	)

	for s: float in [-1.0, 1.0]:
		var bb: AABB = Neubau.anschluss(
			bug,
			Vector3.FORWARD,
			Vector3(1.32, 0.40, BUGPUFFER),
			Vector3(s * 1.04, 0.0, 0.0)
		)

		w.block(
			"bugschuh_" + ("bb" if s < 0.0 else "sb"),
			bb,
			DUNKEL,
			"#haut",
			0.030,
			false
		)


func _kabine() -> void:
	var tuer: Rect2 = Rect2(
		kab.end.z - EINGANG.x - 0.90,
		kab.position.y + 0.32,
		EINGANG.x,
		EINGANG.y
	)

	var links: Rect2 = Rect2(
		kab.position.z + 0.25,
		kab.position.y + 0.98,
		2.08,
		1.35
	)

	var loecher: Dictionary = {
		Vector3.RIGHT: tuer,
		Vector3.LEFT: links
	}

	kab_aussen = w.raumkasten(
		"kabine",
		"kabine",
		kab,
		loecher,
		fahrstil,
		true
	)

	nase = w.schraegbug(
		"kanzel",
		kab,
		fahrstil,
		BUGLAENGE,
		BUGSTEIGUNG,
		0.96,
		2.37,
		0.105,
		0.19
	)

	w.portal("tuer_kabine", kab, Vector3.RIGHT, tuer)
	w.fenster("seitenglas", kab, Vector3.LEFT, links)

	var boden: AABB = Neubau.innenwand(kab, Vector3.DOWN)
	var pultmass: Vector3 = w.mass("s_steuerpult").size

	var pult_z: float = kab.position.z + 0.08 + pultmass.z * 0.5

	pult = w.modell(
		"steuerpult",
		"s_steuerpult",
		boden,
		Vector3.UP,
		Basis(Vector3.UP, PI),
		Vector3(0.0, 0.0, pult_z - boden.get_center().z),
		"kabine",
		0.0,
		Look.variant(0.9).duplicate()
	)

	var sitzmass: Vector3 = w.mass("s_pilotensitz").size
	var sitz_z: float = pult.end.z + 0.24 + sitzmass.z * 0.5

	var sitz: AABB = w.modell(
		"pilotensitz",
		"s_pilotensitz",
		boden,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(0.0, 0.0, sitz_z - boden.get_center().z),
		"kabine"
	)

	var seite: Vector3 = w.mass("s_seitenpult").size
	var x: float = pult.position.x - 0.15 - seite.x * 0.5

	w.modell(
		"seitenpult",
		"s_seitenpult",
		boden,
		Vector3.UP,
		Basis(Vector3.UP, PI),
		Vector3(
			x,
			0.0,
			sitz.get_center().z - boden.get_center().z
		),
		"kabine"
	)

	var rm: Vector3 = w.mass("f_rechner").size
	var rx: float = kab.position.x + 0.12 + rm.x * 0.5
	var rz: float = kab.end.z - rm.z * 0.5

	rechner = w.modell(
		"rechner",
		"f_rechner",
		boden,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(rx, 0.0, rz - boden.get_center().z),
		"kabine"
	)

	var decke: AABB = Neubau.innenwand(kab, Vector3.UP)

	kopfpult = w.modell(
		"schalter_oben",
		"s_ueberkopf",
		decke,
		Vector3.DOWN,
		Basis(Vector3.UP, PI),
		Vector3(
			0.0,
			0.0,
			pult.get_center().z - decke.get_center().z
		),
		"kabine"
	)

	_wohnplatz()
	_kabinenlicht()
	_kabine_aussen(tuer)


func _wohnplatz() -> void:
	var rueck: AABB = Neubau.innenwand(kab, Vector3.BACK)

	# Die Koje liegt quer zur Flugrichtung.
	# Ihr freier Rand bleibt hinter dem Einstiegsquerschnitt.
	var koje: AABB = w.modell(
		"ruhekoje",
		"s_notkoje",
		rueck,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(
			0.38,
			-0.60,
			0.0
		),
		"kabine"
	)

	var stau: AABB = w.modell(
		"staunetz",
		"s_staunetz",
		rueck,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(-0.23, 0.37, 0.0),
		"kabine",
		Neubau.NB_BISS
	)

	if w.has_mesh("k_plakat"):
		var bild: AABB = w.mass("k_plakat")
		var f: float = minf(
			0.68 / bild.size.x,
			0.88 / bild.size.y
		)
		var px: float = stau.end.x + 0.17 + bild.size.x * f * 0.5

		w.modell(
			"plakat",
			"k_plakat",
			rueck,
			Vector3.FORWARD,
			Basis.IDENTITY,
			Vector3(px, 0.39, 0.0),
			"kabine",
			0.0,
			null,
			Vector3.ONE * f
		)

	# Ein flacher Staubehaelter unter der Koje.
	var h: float = koje.position.y - kab.position.y - 0.10

	if h > 0.16:
		var kiste: AABB = Neubau.kasten(
			Vector3(
				koje.get_center().x,
				kab.position.y + h * 0.5,
				koje.get_center().z
			),
			Vector3(koje.size.x - 0.20, h, koje.size.z - 0.10)
		)

		w.block(
			"kojenkasten",
			kiste,
			Color("586c5a"),
			"kabine",
			0.016,
			false
		)

		var griff: AABB = Neubau.anschluss(
			kiste,
			Vector3.FORWARD,
			Vector3(0.28, 0.060, 0.045)
		)

		w.block(
			"kojengriff",
			griff,
			ALU,
			"kabine",
			0.008,
			false
		)

	var bb: AABB = Neubau.innenwand(kab, Vector3.LEFT)
	var sb: AABB = Neubau.innenwand(kab, Vector3.RIGHT)

	# Unter dem Seitenfenster und ueber dem Einstieg.
	w.modell(
		"handlauf_fahrer",
		"f_handlauf",
		bb,
		Vector3.RIGHT,
		Neubau.quer(Vector3.RIGHT),
		Vector3(0.0, -0.64, -0.72),
		"kabine",
		Neubau.NB_BISS
	)

	w.modell(
		"handlauf_tuer_k",
		"f_handlauf",
		sb,
		Vector3.LEFT,
		Neubau.quer(Vector3.LEFT),
		Vector3(0.0, 1.095, 0.38),
		"kabine",
		Neubau.NB_BISS
	)


func _kabinenlicht() -> void:
	var z1: float = kab.position.z + 1.55
	var z2: float = kab.end.z - 0.66

	licht_k1 = w.deckenlicht(
		"licht_kabine",
		"kabine",
		kab,
		Vector3(0.0, 0.0, z1 - kab.get_center().z),
		fahrstil
	)

	licht_k2 = w.deckenlicht(
		"licht_koje",
		"kabine",
		kab,
		Vector3(-0.82, 0.0, z2 - kab.get_center().z),
		fahrstil
	)

	var y: float = kab.end.y

	w.kabelkanal(
		"kanal_pult",
		"kabine",
		Vector3(0.0, y, kopfpult.end.z),
		Vector3(0.0, y, licht_k1.position.z),
		Vector3.DOWN,
		ADERN
	)

	w.kabelkanal(
		"kanal_fahrstand",
		"kabine",
		Vector3(-0.40, y, licht_k1.end.z),
		Vector3(-0.40, y, licht_k2.position.z),
		Vector3.DOWN,
		ADERN
	)

	var x: float = rechner.get_center().x
	var z: float = kab.end.z

	w.kabelkanal(
		"kanal_rechner",
		"kabine",
		Vector3(x, rechner.end.y, z),
		Vector3(x, y, z),
		Vector3.FORWARD,
		ADERN
	)

	w.kabelkanal(
		"kanal_rechner_decke",
		"kabine",
		Vector3(x, y, licht_k2.end.z),
		Vector3(x, y, z - 0.050),
		Vector3.DOWN,
		ADERN
	)


func _kabine_aussen(tuer: Rect2) -> void:
	var dach: AABB = Neubau.aussenplatte(kab_aussen, Vector3.UP)

	var sockel: AABB = Neubau.anschluss(
		dach,
		Vector3.UP,
		Vector3(1.08, 0.16, 0.94),
		Vector3(-0.82, 0.0, 0.60)
	)

	w.block("radarsockel", sockel, REPARATUR)

	w.modell(
		"radar",
		"nm_radar",
		sockel,
		Vector3.UP
	)

	for s: float in [-1.0, 1.0]:
		var lampe: String = "f_poslampe_rot" if s < 0.0 else "f_poslampe_gruen"
		var lm: Vector3 = w.mass(lampe).size

		var x: float = s * (
			kab.size.x * 0.5 - lm.x * 0.5 - 0.12
		)

		var z: float = kab.position.z + lm.z * 0.5 + 0.17

		w.modell(
			"position_" + ("bb" if s < 0.0 else "sb"),
			lampe,
			dach,
			Vector3.UP,
			Basis.IDENTITY,
			Vector3(x, 0.0, z - dach.get_center().z)
		)

	var seite: AABB = Neubau.aussenplatte(kab_aussen, Vector3.RIGHT)
	var reparatur_rot: Basis = Basis(Vector3.BACK, -PI * 0.5)
	var z_frei: float = (kab.position.z + tuer.position.x) * 0.5

	w.modell(
		"flicken_kabine",
		"ut_flickplatte",
		seite,
		Vector3.RIGHT,
		reparatur_rot,
		Vector3(
			0.0,
			-kab.size.y * 0.18,
			z_frei - seite.get_center().z
		),
		"#haut",
		Neubau.NB_BISS
	)

	var tritt: AABB = Neubau.anschluss(
		seite,
		Vector3.RIGHT,
		Vector3(0.32, 0.10, tuer.size.x + 0.20),
		Vector3(
			0.0,
			tuer.position.y - 0.12 - seite.get_center().y,
			tuer.get_center().x - seite.get_center().z
		)
	)

	w.block("tritt_kabine", tritt, GELB, "#haut", 0.012)

	# Das Arbeitslicht blickt entlang der offenen Ladung.
	var rueck: AABB = Neubau.aussenplatte(kab_aussen, Vector3.BACK)

	for s: float in [-1.0, 1.0]:
		w.arbeitslicht(
			"decklicht_" + ("bb" if s < 0.0 else "sb"),
			rueck,
			Vector3.BACK,
			Vector3(s * 1.89, 0.66, 0.0),
			"kabine"
		)

	w.start = Vector3(
		kab_aussen.end.x + 1.35,
		tuer.get_center().y,
		tuer.get_center().x + 0.42
	)


## --------------------------------------------------------------------
## Maschinenraum
## --------------------------------------------------------------------

func _maschinenschacht() -> void:
	var tuer: Rect2 = Rect2(
		mas.get_center().z - EINGANG.x * 0.5,
		mas.position.y + 0.30,
		EINGANG.x,
		EINGANG.y
	)

	mas_aussen = w.raumkasten(
		"maschine",
		"schacht",
		mas,
		{Vector3.RIGHT: tuer},
		werkstil
	)

	w.portal("tuer_maschine", mas, Vector3.RIGHT, tuer)

	var links: AABB = Neubau.innenwand(mas, Vector3.LEFT)
	var rot: Basis = Basis(Vector3.UP, -PI * 0.5)

	var vm: AABB = w.gedrehtes_mass("f_verteiler", rot)
	var vz: float = mas.position.z + 0.20 + vm.size.z * 0.5

	verteiler = w.modell(
		"verteiler",
		"f_verteiler",
		links,
		Vector3.RIGHT,
		rot,
		Vector3(0.0, 0.0, vz - links.get_center().z),
		"maschine"
	)

	var am: AABB = w.mass("f_akkubank")
	var hm: AABB = w.mass("halterung")

	var freie_tiefe: float = hm.size.z - Neubau.NB_BISS * 2.0
	var az: float = mas.end.z - 0.18 - am.size.x * 0.5
	var ax: float = mas.position.x + freie_tiefe + am.size.z * 0.5
	var ay: float = mas.get_center().y

	var ecken: Array = []
	var halter_z: float = am.end.z + hm.size.z * 0.5 - Neubau.NB_BISS

	for s: float in [-1.0, 1.0]:
		ecken.push_back(Vector3(
			0.0,
			s * (am.size.y * 0.5 - 0.22),
			halter_z
		))

	akku = w.modul_an(
		"akku",
		"f_akkubank",
		"Akkubank Packesel",
		620.0,
		480,
		Transform3D(rot, Vector3(ax, ay, az)),
		ecken,
		"maschine",
		"Versorgt Fahrstand und beide elektrischen Hauptantriebe."
	)

	var front: AABB = Neubau.innenwand(mas, Vector3.FORWARD)

	w.modell(
		"schalttafel",
		"s_schalttafel",
		front,
		Vector3.BACK,
		Basis(Vector3.UP, PI),
		Vector3(mas.size.x * 0.17, 0.0, 0.0),
		"maschine",
		Neubau.NB_BISS
	)

	var hinten: AABB = Neubau.innenwand(mas, Vector3.BACK)

	w.modell(
		"werkzeugbrett",
		"ut_anbau_werkzeugbrett",
		hinten,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(0.32, 0.0, 0.0),
		"maschine",
		Neubau.NB_BISS
	)

	var rechts: AABB = Neubau.innenwand(mas, Vector3.RIGHT)

	w.modell(
		"handlauf_maschine",
		"f_handlauf",
		rechts,
		Vector3.LEFT,
		Neubau.quer(Vector3.LEFT),
		Vector3(0.0, 1.075, 0.0),
		"maschine",
		Neubau.NB_BISS
	)

	# Kleines Netz fuer Sicherungen und Werkzeug.
	var stau_z: float = (mas.position.z + tuer.position.x) * 0.5

	w.modell(
		"maschinenstau",
		"s_staunetz",
		rechts,
		Vector3.LEFT,
		Neubau.quer(Vector3.LEFT),
		Vector3(
			0.0,
			-0.12,
			stau_z - rechts.get_center().z
		),
		"maschine",
		Neubau.NB_BISS,
		null,
		Vector3(0.78, 0.85, 0.85)
	)

	_maschinenlicht()
	_maschine_aussen(tuer)


func _maschinenlicht() -> void:
	var z0: float = verteiler.get_center().z
	var z1: float = mas.end.z - 0.86
	var x: float = 0.16
	var y: float = mas.end.y

	licht_m1 = w.deckenlicht(
		"licht_maschine",
		"maschine",
		mas,
		Vector3(x, 0.0, z0 - mas.get_center().z),
		werkstil
	)

	licht_m2 = w.deckenlicht(
		"licht_akku",
		"maschine",
		mas,
		Vector3(x, 0.0, z1 - mas.get_center().z),
		werkstil
	)

	w.kabelkanal(
		"kanal_verteiler",
		"maschine",
		Vector3(mas.position.x, verteiler.end.y, z0),
		Vector3(mas.position.x, y, z0),
		Vector3.RIGHT,
		ADERN
	)

	w.kabelkanal(
		"kanal_verteiler_decke",
		"maschine",
		Vector3(mas.position.x + 0.050, y, z0),
		Vector3(licht_m1.position.x, y, z0),
		Vector3.DOWN,
		ADERN
	)

	w.kabelkanal(
		"kanal_maschinenlicht",
		"maschine",
		Vector3(x, y, licht_m1.end.z),
		Vector3(x, y, licht_m2.position.z),
		Vector3.DOWN,
		ADERN
	)


func _maschine_aussen(tuer: Rect2) -> void:
	var links: AABB = Neubau.aussenplatte(mas_aussen, Vector3.LEFT)
	var rechts: AABB = Neubau.aussenplatte(mas_aussen, Vector3.RIGHT)
	var dach: AABB = Neubau.aussenplatte(mas_aussen, Vector3.UP)

	for s: float in [-1.0, 1.0]:
		w.modell(
			"kuehler_" + ("vorn" if s < 0.0 else "hinten"),
			"c_lamellen",
			links,
			Vector3.LEFT,
			Neubau.quer(Vector3.LEFT),
			Vector3(0.0, 0.18, s * mas.size.z * 0.25),
			"#haut",
			Neubau.NB_BISS
		)

	var z_vorn: float = (mas.position.z + tuer.position.x) * 0.5

	w.modell(
		"kabelrolle",
		"ut_anbau_kabeltrommel",
		rechts,
		Vector3.RIGHT,
		Neubau.quer(Vector3.RIGHT),
		Vector3(0.0, 0.0, z_vorn - rechts.get_center().z),
		"#haut",
		Neubau.NB_BISS
	)

	var z_achtern: float = (tuer.end.x + mas.end.z) * 0.5

	w.modell(
		"flicken_maschine",
		"ut_flickplatte",
		rechts,
		Vector3.RIGHT,
		Basis(Vector3.BACK, -PI * 0.5),
		Vector3(
			0.0,
			-0.18,
			z_achtern - rechts.get_center().z
		),
		"#haut",
		Neubau.NB_BISS
	)

	w.modell(
		"ersatzteile",
		"ut_ersatzteilrack",
		dach,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(0.0, 0.0, mas.size.z * 0.24)
	)

	w.modell(
		"schweissflicken",
		"ut_schweissnaht_platte",
		dach,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(0.0, 0.0, -mas.size.z * 0.24),
		"#haut",
		Neubau.NB_BISS
	)

	# Ein zugreifbarer Ersatzteilkasten auf der freien Deckschulter.
	var kiste_mass: AABB = w.gedrehtes_mass(
		"ut_werkzeugkiste_gross",
		Basis(Vector3.UP, PI * 0.5)
	)

	var x: float = (
		mas_aussen.position.x
		- kiste_mass.size.x * 0.5
		- 0.16
	)

	w.modell(
		"werkzeugkiste",
		"ut_werkzeugkiste_gross",
		deck,
		Vector3.UP,
		Basis(Vector3.UP, PI * 0.5),
		Vector3(
			x,
			0.0,
			mas.get_center().z - deck.get_center().z
		)
	)


## --------------------------------------------------------------------
## Ladung
## --------------------------------------------------------------------

func _fracht() -> void:
	var rot: Basis = Basis(Vector3.UP, PI * 0.5)
	var cm: AABB = w.gedrehtes_mass("ut_container_instrumente", rot)

	var z: float = frachtfeld.get_center().z
	var laenge: float = cm.size.z + RAHMENRAND * 2.0
	var breite: float = cm.size.x + 0.40

	var quer_h: float = 0.15
	var quer_t: float = 0.20
	var schiene_b: float = 0.22
	var schiene_h: float = 0.16

	var traeger: Array[AABB] = []

	for i: int in range(4):
		var anteil: float = float(i) / 3.0
		var zz: float = lerpf(
			z - (laenge - quer_t) * 0.5,
			z + (laenge - quer_t) * 0.5,
			anteil
		)

		var q: AABB = Neubau.kasten(
			Vector3(0.0, deck.end.y + quer_h * 0.5, zz),
			Vector3(breite, quer_h, quer_t)
		)

		w.block(
			"zurrquer_%d" % i,
			q,
			STAHL,
			"#haut",
			0.010,
			false
		)

		traeger.push_back(q)

	var schiene_x: float = cm.size.x * 0.5 - schiene_b * 0.5 + 0.12
	var schiene_y: float = traeger[0].end.y + schiene_h * 0.5

	for s: float in [-1.0, 1.0]:
		var b: AABB = Neubau.kasten(
			Vector3(s * schiene_x, schiene_y, z),
			Vector3(schiene_b, schiene_h, laenge)
		)

		var id: String = "zurrschiene_" + ("bb" if s < 0.0 else "sb")
		w.block(id, b, ROTORANGE, "#haut", 0.012)

		if s < 0.0:
			rahmen_links = b
		else:
			rahmen_rechts = b

	var auflage: AABB = rahmen_links.merge(rahmen_rechts)

	ladung = w.modell(
		"container",
		"ut_container_instrumente",
		auflage,
		Vector3.UP,
		rot,
		Vector3.ZERO,
		"#haut",
		0.0,
		Look.lack(0.76, 0.39, 0.44)
	)

	for i: int in range(3):
		var anteil: float = float(i + 1) / 4.0
		var zz: float = lerpf(
			ladung.position.z,
			ladung.end.z,
			anteil
		)
		_gurt(i, zz)

	var anschlag_rot: Basis = Basis(Vector3.UP, PI * 0.5)
	var anschlag: AABB = w.gedrehtes_mass(
		"ut_anschlagpunkt_reihe",
		anschlag_rot
	)

	for s: float in [-1.0, 1.0]:
		var x: float = s * (
			deck.size.x * 0.5 - anschlag.size.x * 0.5 - 0.12
		)

		w.modell(
			"anschlag_" + ("bb" if s < 0.0 else "sb"),
			"ut_anschlagpunkt_reihe",
			frachtfeld,
			Vector3.UP,
			anschlag_rot,
			Vector3(x, 0.0, 0.0)
		)


func _gurt(nummer: int, z: float) -> void:
	var dicke: float = 0.038
	var breite: float = 0.118
	var luft: float = 0.024

	var x: float = ladung.size.x * 0.5 + luft + dicke * 0.5
	var oben: float = ladung.end.y
	var unten: float = rahmen_links.end.y
	var hoehe: float = oben - unten

	var prefix: String = "gurt_%d" % nummer

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"
		var schiene: AABB = rahmen_links if s < 0.0 else rahmen_rechts

		var schenkel: AABB = Neubau.kasten(
			Vector3(s * x, unten + hoehe * 0.5, z),
			Vector3(dicke, hoehe, breite)
		)

		w.block(
			prefix + "_" + seite,
			schenkel,
			GURT,
			"#haut",
			0.005,
			false
		)

		var norm: Vector3 = Vector3.RIGHT * s

		var schloss: AABB = Neubau.anschluss(
			schenkel,
			norm,
			Vector3(0.086, 0.26, 0.175),
			Vector3(0.0, -hoehe * 0.28, 0.0),
			Neubau.NB_BISS
		)

		w.block(
			prefix + "_schloss_" + seite,
			schloss,
			DUNKEL,
			"#haut",
			0.008,
			false
		)

		var lasche: AABB = Neubau.anschluss(
			schiene,
			norm,
			Vector3(0.064, schiene.size.y * 0.80, 0.19),
			Vector3(0.0, 0.0, z - schiene.get_center().z),
			Neubau.NB_BISS
		)

		w.block(
			prefix + "_lasche_" + seite,
			lasche,
			GELB,
			"#haut",
			0.007,
			false
		)

	var dachband: AABB = Neubau.kasten(
		Vector3(0.0, oben + dicke * 0.5, z),
		Vector3(x * 2.0 + dicke, dicke, breite)
	)

	w.block(
		prefix + "_oben",
		dachband,
		GURT,
		"#haut",
		0.005,
		false
	)


## --------------------------------------------------------------------
## Heck
## --------------------------------------------------------------------

func _antriebe() -> void:
	var motor: AABB = w.mass("ct_triebwerk")
	var balken_b: float = motor_x * 2.0 + motor.size.x + 0.18
	var balken_h: float = KIELHOEHE + DECKDICKE + 0.26

	var balken: AABB = AABB(
		Vector3(
			-balken_b * 0.5,
			kiel_mitte.position.y,
			deck.end.z
		),
		Vector3(balken_b, balken_h, SCHUBBALKEN)
	)

	w.block("schubtraeger", balken, REPARATUR, "#haut", 0.035)

	var motor_y: float = (
		kiel_mitte.position.y
		+ motor.size.y * 0.5
		+ 0.12
	)

	var flansch_b: float = motor.size.x * 0.86
	var flansch_h: float = motor.size.y * 0.88

	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"
		var x: float = s * motor_x

		var flansch: AABB = Neubau.anschluss(
			balken,
			Vector3.BACK,
			Vector3(flansch_b, flansch_h, MOTORFLANSCH),
			Vector3(x, motor_y - balken.get_center().y, 0.0)
		)

		var hx: float = flansch.size.x * 0.5
		var hy: float = flansch.size.y * 0.5
		var e: float = minf(hx, hy) * 0.35

		var umriss: PackedVector2Array = PackedVector2Array([
			Vector2(-hx + e, -hy),
			Vector2(hx - e, -hy),
			Vector2(hx, -hy + e),
			Vector2(hx, hy - e),
			Vector2(hx - e, hy),
			Vector2(-hx + e, hy),
			Vector2(-hx, hy - e),
			Vector2(-hx, -hy + e)
		])

		var k: MeshKit = MeshKit.new()
		k.mat(ROTORANGE, 0.50, 0.59)
		k.extrude(umriss, flansch.size.z, 0.018)

		var wirklich: AABB = w.netzteil(
			"motorflansch_" + seite,
			k,
			flansch.get_center(),
			Basis.IDENTITY,
			"#haut",
			w.blechmaterial(werkstil)
		)

		w.modell(
			"motor_" + seite,
			"ct_triebwerk",
			wirklich,
			Vector3.BACK
		)


## --------------------------------------------------------------------
## Stromkreise
## --------------------------------------------------------------------

func _bordnetz() -> void:
	var schiene_x: float = verteiler.get_center().x
	var schiene_y: float = verteiler.get_center().y

	var a: Vector3 = Vector3(
		schiene_x,
		schiene_y,
		akku.position.z
	)
	var b: Vector3 = Vector3(
		schiene_x,
		schiene_y,
		verteiler.end.z
	)

	w.stromschiene(
		"hauptsicherung",
		"akku_plus",
		"verteiler_ein",
		a,
		b,
		Vector3(0.070, 0.070, 0.0),
		"maschine"
	)

	_kielstrom(
		"fahrstand",
		kiel_mitte,
		mas.get_center().z,
		kab.get_center().z,
		"bugstrom"
	)

	_kielstrom(
		"antrieb_bb",
		kiel_links,
		mas.get_center().z,
		deck.end.z - 0.22,
		"schub_bb"
	)

	_kielstrom(
		"antrieb_sb",
		kiel_rechts,
		mas.get_center().z,
		deck.end.z - 0.22,
		"schub_sb"
	)

	w.geraet({
		"n": "akku",
		"t": "Akkubank",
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

	w.geraet({
		"n": "licht_maschine",
		"t": "Maschinenlicht",
		"steht": "licht_maschine",
		"braucht": {"strom": "bord"},
		"licht": ["maschine"]
	})

	w.geraet({
		"n": "licht_kabine",
		"t": "Kabinenlicht und Arbeitslicht",
		"steht": "licht_kabine",
		"braucht": {"strom": "bugstrom"},
		"licht": ["kabine"]
	})

	w.geraet({
		"n": "rechner",
		"t": "Bordrechner",
		"steht": "rechner",
		"braucht": {"strom": "bugstrom"}
	})

	w.geraet({
		"n": "kurs",
		"t": "Steuerpult",
		"steht": "steuerpult",
		"braucht": {"strom": "bugstrom"}
	})

	w.geraet({
		"n": "triebwerk_bb",
		"t": "Triebwerk Backbord",
		"steht": "motor_bb",
		"braucht": {"strom": "schub_bb"}
	})

	w.geraet({
		"n": "triebwerk_sb",
		"t": "Triebwerk Steuerbord",
		"steht": "motor_sb",
		"braucht": {"strom": "schub_sb"}
	})


func _kielstrom(
	id: String,
	kiel: AABB,
	z0: float,
	z1: float,
	ziel: String
) -> void:
	var kastenmass: Vector3 = Vector3(
		kiel.size.x * 0.78,
		0.12,
		0.24
	)

	var anschluesse: Array[AABB] = []

	for i: int in range(2):
		var z: float = z0 if i == 0 else z1

		var b: AABB = Neubau.anschluss(
			kiel,
			Vector3.DOWN,
			kastenmass,
			Vector3(0.0, 0.0, z - kiel.get_center().z)
		)

		w.block(
			"stromkasten_%s_%d" % [id, i],
			b,
			DUNKEL,
			"#haut",
			0.009,
			false
		)

		anschluesse.push_back(b)

	var richtung: float = signf(z1 - z0)
	var a: AABB = anschluesse[0]
	var b: AABB = anschluesse[1]

	var xa: float = kiel.get_center().x
	var h: float = 0.046
	var y: float = kiel.position.y - h * 0.5

	var start_z: float = a.get_center().z + richtung * a.size.z * 0.5
	var ende_z: float = b.get_center().z - richtung * b.size.z * 0.5

	w.stromschiene(
		"strom_" + id,
		"bord",
		ziel,
		Vector3(xa, y, start_z),
		Vector3(xa, y, ende_z),
		Vector3(0.076, h, 0.0)
	)


## --------------------------------------------------------------------
## Kontrollvolumen
## --------------------------------------------------------------------

func _freie_wege() -> void:
	var tuer_k: AABB = w.rooms["tuer_kabine"]
	var tuer_m: AABB = w.rooms["tuer_maschine"]

	var weg_k: AABB = AABB(
		Vector3(
			kab.get_center().x - 0.45,
			tuer_k.get_center().y - 0.70,
			tuer_k.get_center().z - 0.55
		),
		Vector3(
			kab.end.x - kab.get_center().x + 0.45,
			1.40,
			1.10
		)
	)

	w.freiraum("einstieg_kabine", weg_k)

	var gang_min: float = akku.end.x + 0.06
	var gang_max: float = mas.end.x - 0.30

	if gang_max - gang_min < 1.10:
		push_warning("Packesel: Maschinengang unter 1.10 m")

	var weg_m: AABB = AABB(
		Vector3(
			gang_min,
			tuer_m.get_center().y - 0.70,
			tuer_m.get_center().z - 0.55
		),
		Vector3(
			mas.end.x - gang_min,
			1.40,
			1.10
		)
	)

	w.freiraum("einstieg_maschine", weg_m)

	var gang: AABB = AABB(
		Vector3(
			gang_min,
			tuer_m.get_center().y - 0.70,
			mas.position.z + 0.40
		),
		Vector3(
			gang_max - gang_min,
			1.40,
			mas.size.z - 0.80
		)
	)

	w.freiraum("maschinengang", gang)

	w.freiraum(
		"spielerstart",
		Neubau.kasten(w.start, Vector3.ONE * 0.80)
	)

	print(
		"Packesel II | lichte Einstiege %.2f x %.2f m"
		% [EINGANG.x, EINGANG.y]
	)
	print(
		"Packesel II | gepruefter Maschinenweg %.3f m"
		% [gang_max - gang_min]
	)
	print(
		"Packesel II | Frontneigung %.2f Grad"
		% rad_to_deg(atan(BUGSTEIGUNG))
	)


static func namen() -> Dictionary:
	return {
		"deck_": "Deckblech",
		"kiel_mitte": "Mittelkiel",
		"kiel_bb": "Backbordkiel",
		"kiel_sb": "Steuerbordkiel",
		"quer_": "Querträger",
		"schulter_": "Seitenträger",
		"scheuerschuh_": "Scheuerschuh",
		"bein_": "Landebein",
		"steuer_": "Steuerdüse",
		"hub_": "Hubdüse",
		"bugkiel": "Bugkiel",
		"bugschuh_": "Bugpuffer",
		"kanzel_glas_": "Frontscheibe",
		"kanzel_pfosten_": "Fensterpfosten",
		"kanzel_wange_": "Bugwange",
		"kanzel_bruestung_": "Fensterbrüstung",
		"kanzel_sturz_": "Fenstersturz",
		"kanzel_boden": "Kanzelboden",
		"kanzel_dach": "Kanzeldach",
		"kabine_dachkante_": "Kabinendachkante",
		"maschine_dachkante_": "Maschinendachkante",
		"kabine_": "Kabinenplatte",
		"maschine_": "Maschinenraumplatte",
		"seitenglas_": "Fensterrahmen",
		"scheibe": "Seitenscheibe",
		"radarsockel": "Radarsockel",
		"nm_radar": "Radaranlage",
		"f_poslampe_rot": "Positionslicht Backbord",
		"f_poslampe_gruen": "Positionslicht Steuerbord",
		"tritt_kabine": "Einstiegstritt",
		"c_strahler": "Arbeitsscheinwerfer",
		"c_lamellen": "Kühlrippen",
		"ut_flickplatte": "Flickblech",
		"ut_schweissnaht_platte": "Reparaturblech",
		"ut_anbau_kabeltrommel": "Kabeltrommel",
		"ut_anbau_werkzeugbrett": "Werkzeugbrett",
		"ut_werkzeugkiste_gross": "Werkzeugkiste",
		"ut_ersatzteilrack": "Ersatzteilregal",
		"s_steuerpult": "Steuerpult",
		"s_pilotensitz": "Pilotensitz",
		"s_seitenpult": "Seitenpult",
		"s_ueberkopf": "Deckenschalter",
		"s_notkoje": "Schlafkoje",
		"s_staunetz": "Staunetz",
		"s_schalttafel": "Schalttafel",
		"f_rechner": "Bordrechner",
		"f_handlauf": "Handlauf",
		"f_deckenlampe": "Deckenleuchte",
		"k_plakat": "Reiseplakat",
		"kojenkasten": "Kojenstauraum",
		"kojengriff": "Schubladengriff",
		"f_akkubank": "Akkubank",
		"f_verteiler": "Hauptverteiler",
		"halterung": "Gerätehalterung",
		"kanal_": "Kabelkanal",
		"leitung_strom": "Stromschiene",
		"stromkasten_": "Anschlusskasten",
		"zurrquer_": "Zurrquerträger",
		"zurrschiene_": "Zurrschiene",
		"ut_container_instrumente": "Instrumentencontainer",
		"ut_anschlagpunkt_reihe": "Anschlagleiste",
		"gurt_": "Spanngurt",
		"schubtraeger": "Schubträger",
		"motorflansch_": "Triebwerksflansch",
		"ct_triebwerk": "Haupttriebwerk"
	}

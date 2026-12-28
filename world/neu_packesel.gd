extends RefCounted

## PACK ESEL
##
## Kurzes elektrisches Arbeitsboot.
##
##      -Z
##       |
##   Bugschutz
##   Fahrerkabine
##   offenes Frachtdeck
##   Maschinenschacht
##   Schubtraeger
##   zwei Haupttriebwerke
##       |
##      +Z
##
## Bezugshoehe Y = 0 ist die Oberseite des durchgehenden Decks.

const DECKBREITE: float = 5.20
const DECKDICKE: float = 0.160
const KIELHOEHE: float = 0.640

const KABINE: Vector3 = Vector3(4.00, 2.65, 4.00)
const MASCHINE: Vector3 = Vector3(2.32, 2.50, 4.12)

const EINGANG: Vector2 = Vector2(1.44, 1.90)
const SICHT: Vector2 = Vector2(2.00, 1.20)

const BUGLAENGE: float = 0.90
const SCHUBBALKEN: float = 0.46
const MOTORFLANSCH: float = 0.34

const MOTORABSTAND: float = 0.32
const FRACHTSPIEL: float = 0.80
const RAHMENRAND: float = 0.09

const ROTORANGE: Color = Color("bd5122")
const ORANGE: Color = Color("d36b29")
const REPARATUR: Color = Color("914327")
const STAHL: Color = Color("4b5c62")
const DUNKEL: Color = Color("283339")
const GELB: Color = Color("dfa936")
const GURT: Color = Color("dc9024")

var w: Neubau

var deck: AABB
var kab: AABB
var mas: AABB
var kab_aussen: AABB
var mas_aussen: AABB
var frachtfeld: AABB

var kiel_mitte: AABB
var kiel_links: AABB
var kiel_rechts: AABB
var motor_links: AABB
var motor_rechts: AABB

var akku: AABB
var verteiler: AABB
var motor_x: float
var ladung: AABB
var rahmen_links: AABB
var rahmen_rechts: AABB


func bauen(werft: Neubau) -> void:
	w = werft

	_aufteilen()
	_unterbau()
	_bug()
	_kabine()
	_maschinenschacht()
	_fracht()
	_antriebe()
	_bordnetz()
	_freie_wege()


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

	var kab_laenge: float = KABINE.z + wand * 2.0
	var mas_laenge: float = MASCHINE.z + wand * 2.0
	var fracht_laenge: float = container.size.z + FRACHTSPIEL * 2.0

	var laenge: float = kab_laenge + fracht_laenge + mas_laenge
	var gesamt: float = (
		BUGLAENGE
		+ laenge
		+ SCHUBBALKEN
		+ MOTORFLANSCH
		+ motor.size.z
	)

	# Schiffsmittelpunkt in Z liegt bei Null.
	var z0: float = -gesamt * 0.5 + BUGLAENGE

	deck = AABB(
		Vector3(-DECKBREITE * 0.5, -DECKDICKE, z0),
		Vector3(DECKBREITE, DECKDICKE, laenge)
	)

	kab = AABB(
		Vector3(-KABINE.x * 0.5, deck.end.y + wand, z0 + wand),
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
## Tragendes Deck und Kiel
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

	# Die Deckplatten sitzen auf durchgehenden Laengstraegern.
	# An den beiden Abschnittsgrenzen bleibt eine echte Fuge.
	for i: int in range(abschnitte.size()):
		var b: AABB = abschnitte[i]

		if i > 0:
			b.position.z += Neubau.NB_FUGE * 0.5
			b.size.z -= Neubau.NB_FUGE * 0.5

		if i < abschnitte.size() - 1:
			b.size.z -= Neubau.NB_FUGE * 0.5

		w.block(
			"deck_%d" % i,
			b,
			STAHL if i == 1 else REPARATUR,
			"#haut",
			0.014,
			i != 1
		)

	kiel_mitte = _laengstraeger("kiel_mitte", 0.0, 0.42, DUNKEL)
	kiel_links = _laengstraeger("kiel_bb", -motor_x, 0.34, STAHL)
	kiel_rechts = _laengstraeger("kiel_sb", motor_x, 0.34, STAHL)

	var randbreite: float = 0.22
	var rand_x: float = (deck.size.x - randbreite) * 0.5

	var links: AABB = _laengstraeger(
		"scheuerleiste_bb",
		-rand_x,
		randbreite,
		ROTORANGE
	)
	var rechts: AABB = _laengstraeger(
		"scheuerleiste_sb",
		rand_x,
		randbreite,
		ORANGE
	)

	# Querverbindungen zwischen den Laengstraegern.
	# Jeder Abschnitt endet an der Seitenflaeche seines Nachbarn.
	var balken: Array[AABB] = [
		links,
		kiel_links,
		kiel_mitte,
		kiel_rechts,
		rechts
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
			var breite: float = b.position.x - a.end.x
			var tief: float = 0.18

			var q: AABB = AABB(
				Vector3(
					a.end.x,
					a.position.y,
					stationen[j] - tief * 0.5
				),
				Vector3(breite, a.size.y, tief)
			)

			w.block(
				"quer_%d_%d" % [j, i],
				q,
				STAHL,
				"#haut",
				0.009,
				false
			)

	# Die Scheuerleisten tragen einzelne auswechselbare Schuhe.
	for s: float in [-1.0, 1.0]:
		var rand: AABB = links if s < 0.0 else rechts
		var n: Vector3 = Vector3.RIGHT * s

		for j: int in range(3):
			var z: float = lerpf(
				frachtfeld.position.z,
				frachtfeld.end.z,
				float(j + 1) / 4.0
			)
			var groesse: Vector3 = Vector3(0.10, 0.28, 1.12)
			var delta: Vector3 = Vector3(
				0.0,
				0.0,
				z - rand.get_center().z
			)
			var bb: AABB = Neubau.anschluss(
				rand,
				n,
				groesse,
				delta
			)

			w.block(
				"schuh_%s_%d" % ["bb" if s < 0.0 else "sb", j],
				bb,
				REPARATUR if j == 1 else DUNKEL,
				"#haut",
				0.022,
				j == 1
			)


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
		farbe == ROTORANGE or farbe == ORANGE
	)


## --------------------------------------------------------------------
## Bug
## --------------------------------------------------------------------

func _bug() -> void:
	var halb: float = deck.size.x * 0.5
	var hoehe: float = DECKDICKE + KIELHOEHE + 0.38
	var fase: float = minf(BUGLAENGE * 0.72, halb * 0.32)

	# Das Polygon liegt lokal in XY.
	# Nach der Drehung zeigt sein Y nach -Z.
	var umriss: PackedVector2Array = PackedVector2Array([
		Vector2(-halb, 0.0),
		Vector2(halb, 0.0),
		Vector2(halb, BUGLAENGE - fase),
		Vector2(halb - fase, BUGLAENGE),
		Vector2(-halb + fase, BUGLAENGE),
		Vector2(-halb, BUGLAENGE - fase)
	])

	var k: MeshKit = MeshKit.new()
	k.mat(ROTORANGE, 0.48, 0.66)
	k.extrude(umriss, hoehe, 0.035)

	var p: Vector3 = Vector3(
		deck.get_center().x,
		kiel_mitte.position.y + hoehe * 0.5,
		deck.position.z
	)

	var bug: AABB = w.netzteil(
		"bugpanzer",
		k,
		p,
		Basis(Vector3.RIGHT, -PI * 0.5),
		"#haut",
		Look.lack(0.40, 0.75, 0.95)
	)

	# Schlepphaken im geraden Mittelteil des Bugpanzers.
	w.modell(
		"schlepphaken",
		"ut_schlepphaken",
		bug,
		Vector3.UP
	)

	# Zwei getrennte Verschleissplatten auf der Stirnflaeche.
	var breite: float = (halb - fase) * 0.54

	for s: float in [-1.0, 1.0]:
		var bb: AABB = Neubau.anschluss(
			bug,
			Vector3.FORWARD,
			Vector3(breite, hoehe * 0.48, 0.10),
			Vector3(s * (halb - fase) * 0.52, 0.0, 0.0)
		)

		w.block(
			"bugschuh_" + ("bb" if s < 0.0 else "sb"),
			bb,
			DUNKEL,
			"#haut",
			0.025,
			false
		)


## --------------------------------------------------------------------
## Fahrerkabine
## --------------------------------------------------------------------

func _kabine() -> void:
	var tuer: Rect2 = Rect2(
		kab.end.z - EINGANG.x - 0.38,
		kab.position.y + 0.32,
		EINGANG.x,
		EINGANG.y
	)

	var front: Rect2 = Rect2(
		kab.get_center().x - SICHT.x * 0.5,
		kab.position.y + 1.08,
		SICHT.x,
		SICHT.y
	)

	var links: Rect2 = Rect2(
		kab.position.z + 0.42,
		kab.position.y + 1.08,
		SICHT.x,
		SICHT.y
	)

	var loecher: Dictionary = {
		Vector3.RIGHT: tuer,
		Vector3.FORWARD: front,
		Vector3.LEFT: links
	}

	kab_aussen = w.raumkasten(
		"kabine",
		"kabine",
		kab,
		loecher,
		Color("a79f87")
	)

	w.portal("tuer_kabine", kab, Vector3.RIGHT, tuer)
	w.fenster("frontglas", kab, Vector3.FORWARD, front)
	w.fenster("seitenglas", kab, Vector3.LEFT, links)

	var boden: AABB = _boden(kab)
	var pultmass: Vector3 = w.mass("s_steuerpult").size

	var pult_z: float = (
		kab.position.z
		+ 0.18
		+ pultmass.z * 0.5
	)

	var pult: AABB = w.modell(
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
	var sitz_z: float = pult.end.z + 0.32 + sitzmass.z * 0.5

	var sitz: AABB = w.modell(
		"pilotensitz",
		"s_pilotensitz",
		boden,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(0.0, 0.0, sitz_z - boden.get_center().z),
		"kabine"
	)

	# Nebenpult neben dem Hauptpult.
	var seite: Vector3 = w.mass("s_seitenpult").size
	var x: float = pult.position.x - 0.18 - seite.x * 0.5

	w.modell(
		"seitenpult",
		"s_seitenpult",
		boden,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(
			x - boden.get_center().x,
			0.0,
			sitz.get_center().z - boden.get_center().z
		),
		"kabine"
	)

	# Der Rechner steht hinten an Backbord.
	var rechner: Vector3 = w.mass("f_rechner").size
	var rechner_x: float = kab.position.x + 0.12 + rechner.x * 0.5
	var rechner_z: float = kab.end.z - 0.12 - rechner.z * 0.5

	w.modell(
		"rechner",
		"f_rechner",
		boden,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(
			rechner_x - boden.get_center().x,
			0.0,
			rechner_z - boden.get_center().z
		),
		"kabine"
	)

	# Staunetz an der Rueckwand, rechts vom Rechner.
	var rueck: AABB = _innenwand(kab, Vector3.BACK)
	w.modell(
		"staunetz",
		"s_staunetz",
		rueck,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(0.12, 0.12, 0.0),
		"kabine",
		Neubau.NB_BISS
	)

	# Ueberkopfschalter sitzen ueber dem Frontpult.
	var decke: AABB = _decke(kab)
	w.modell(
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

	w.deckenlicht(
		"licht_kabine",
		"kabine",
		kab,
		Vector3(0.0, 0.0, kab.size.z * 0.14)
	)

	_kabine_aussen(tuer)


func _kabine_aussen(tuer: Rect2) -> void:
	# Ein asymmetrischer Dachaufbau laesst die Silhouette
	# auch aus der Entfernung als Arbeitsboot erkennen.
	var dach: AABB = _aussenplatte(kab_aussen, Vector3.UP)

	var sockel: AABB = Neubau.anschluss(
		dach,
		Vector3.UP,
		Vector3(1.18, 0.18, 1.06),
		Vector3(
			-kab.size.x * 0.24,
			0.0,
			kab.size.z * 0.20
		)
	)

	w.block("radarsockel", sockel, REPARATUR)

	w.modell(
		"radar",
		"nm_radar",
		sockel,
		Vector3.UP
	)

	# Die Positionslampen sitzen auf den vorderen Dachecken.
	for s: float in [-1.0, 1.0]:
		var lampe: String = "f_poslampe_rot" if s < 0.0 else "f_poslampe_gruen"
		var lm: Vector3 = w.mass(lampe).size

		var x: float = s * (
			kab_aussen.size.x * 0.5 - lm.x * 0.5 - 0.14
		)

		var z: float = (
			kab_aussen.position.z
			+ lm.z * 0.5
			+ 0.15
		)

		w.modell(
			"position_" + ("bb" if s < 0.0 else "sb"),
			lampe,
			dach,
			Vector3.UP,
			Basis.IDENTITY,
			Vector3(x, 0.0, z - dach.get_center().z)
		)

	# Reparaturblech auf dem geschlossenen Teil der Steuerbordwand.
	var seite: AABB = _aussenplatte(kab_aussen, Vector3.RIGHT)
	var reparatur_rot: Basis = Basis(Vector3.BACK, -PI * 0.5)
	var reparatur: AABB = w.gedrehtes_mass(
		"ut_flickplatte",
		reparatur_rot
	)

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
		minf(Neubau.NB_BISS, reparatur.size.x * 0.125)
	)

	# Eine von Hand austauschbare Trittplatte unter dem Einstieg.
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

	# Start etwas hinter der Einstiegsmitte mit freier Sicht nach vorn.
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

	var loecher: Dictionary = {
		Vector3.RIGHT: tuer
	}

	mas_aussen = w.raumkasten(
		"maschine",
		"schacht",
		mas,
		loecher,
		Color("697779")
	)

	w.portal("tuer_maschine", mas, Vector3.RIGHT, tuer)

	var links: AABB = _innenwand(mas, Vector3.LEFT)
	var rot: Basis = Basis(Vector3.UP, -PI * 0.5)

	# Der Verteiler ist schmaler als die Akkubank tief ist.
	# Er sitzt im vorderen Abschnitt derselben Wand.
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

	# Zwei mittige Halter stehen exakt normal auf der Wand.
	# Der Halter ist 100 mm tief.
	# An beiden Enden greifen jeweils 10 mm ein.
	var am: AABB = w.mass("f_akkubank")
	var hm: AABB = w.mass("halterung")

	var freie_tiefe: float = hm.size.z - Neubau.NB_BISS * 2.0
	var az: float = mas.end.z - 0.18 - am.size.x * 0.5
	var ax: float = mas.position.x + freie_tiefe + am.size.z * 0.5
	var ay: float = mas.get_center().y

	var ecken: Array = []
	var halter_z: float = (
		am.end.z
		+ hm.size.z * 0.5
		- Neubau.NB_BISS
	)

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

	w.deckenlicht(
		"licht_maschine",
		"maschine",
		mas,
		Vector3(0.12, 0.0, 0.0)
	)

	# Kleine Schalttafel an der vorderen Stirnwand.
	var front: AABB = _innenwand(mas, Vector3.FORWARD)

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

	# Wartungsunterlagen am Heckschott.
	var hinten: AABB = _innenwand(mas, Vector3.BACK)

	w.modell(
		"werkzeugbrett",
		"ut_anbau_werkzeugbrett",
		hinten,
		Vector3.FORWARD,
		Basis.IDENTITY,
		Vector3(0.24, 0.0, 0.0),
		"maschine",
		Neubau.NB_BISS
	)

	_maschine_aussen(tuer)


func _maschine_aussen(tuer: Rect2) -> void:
	var links: AABB = _aussenplatte(mas_aussen, Vector3.LEFT)
	var rechts: AABB = _aussenplatte(mas_aussen, Vector3.RIGHT)
	var dach: AABB = _aussenplatte(mas_aussen, Vector3.UP)

	# Zwei getrennte Kuehlfelder an Backbord.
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

	# Kabelrolle vor der Maschinenluke.
	var z_vorn: float = (mas.position.z + tuer.position.x) * 0.5

	w.modell(
		"kabelrolle",
		"ut_anbau_kabeltrommel",
		rechts,
		Vector3.RIGHT,
		Neubau.quer(Vector3.RIGHT),
		Vector3(
			0.0,
			0.0,
			z_vorn - rechts.get_center().z
		),
		"#haut",
		Neubau.NB_BISS
	)

	# Separater Flicken hinter der Luke.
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

	# Das Ersatzteilrack steht auf dem hinteren Dachfeld.
	w.modell(
		"ersatzteile",
		"ut_ersatzteilrack",
		dach,
		Vector3.UP,
		Basis.IDENTITY,
		Vector3(0.0, 0.0, mas.size.z * 0.24)
	)

	# Flache Inspektionsplatte auf dem vorderen Dachfeld.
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


## --------------------------------------------------------------------
## Frachtdeck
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

	# Vier Quertraeger auf der Ladeplatte.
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

	# Die Schienen liegen unter den beiden langen Containerkanten.
	# Aussen bleiben je 120 mm fuer die Gurtbeschlaege frei.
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

	# Die gemeinsame obere Ebene ist die Ladeauflage.
	var auflage: AABB = rahmen_links.merge(rahmen_rechts)

	ladung = w.modell(
		"container",
		"ut_container_instrumente",
		auflage,
		Vector3.UP,
		rot
	)

	# Drei unabhaengige, durchgehende Spanngurte.
	# Ihre Lage folgt ausschliesslich der Containerlaenge.
	for i: int in range(3):
		var anteil: float = float(i + 1) / 4.0
		var zz: float = lerpf(
			ladung.position.z,
			ladung.end.z,
			anteil
		)
		_gurt(i, zz)

	# Auf beiden Seiten bleibt ein schmaler Arbeitsstreifen.
	# Die Anschlagpunkte stehen ausserhalb des Zurrrahmens.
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

	# Die senkrechten Schenkel werden bis zur Unterkante
	# des oberen Gurtstuecks gefuehrt.
	for s: float in [-1.0, 1.0]:
		var seite: String = "bb" if s < 0.0 else "sb"
		var schiene: AABB = rahmen_links if s < 0.0 else rahmen_rechts

		var schenkel: AABB = Neubau.kasten(
			Vector3(
				s * x,
				unten + hoehe * 0.5,
				z
			),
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

		# Spannschloss an der Aussenseite des Bandes.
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

		# Die Lasche sitzt an der Aussenseite der Zurrschiene.
		# Sie ist unterhalb des senkrechten Gurts angebracht.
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

	# Das obere Band liegt auf dem Containerdach.
	# Die beiden Enden ueberdecken die Stirnflaechen der Schenkel.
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
## Heck und Antriebe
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

	w.block(
		"schubtraeger",
		balken,
		REPARATUR,
		"#haut",
		0.035
	)

	# Jede Gondel besitzt eine eigene Schubplatte.
	# Der untere Teil der Platte liegt am Quertraeger an.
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

		var halb_x: float = flansch.size.x * 0.5
		var halb_y: float = flansch.size.y * 0.5
		var eck: float = minf(halb_x, halb_y) * 0.35

		var umriss: PackedVector2Array = PackedVector2Array([
			Vector2(-halb_x + eck, -halb_y),
			Vector2(halb_x - eck, -halb_y),
			Vector2(halb_x, -halb_y + eck),
			Vector2(halb_x, halb_y - eck),
			Vector2(halb_x - eck, halb_y),
			Vector2(-halb_x + eck, halb_y),
			Vector2(-halb_x, halb_y - eck),
			Vector2(-halb_x, -halb_y + eck)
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
			Look.lack(0.45, 0.68, 0.90)
		)

		var triebwerk: AABB = w.modell(
			"motor_" + seite,
			"ct_triebwerk",
			wirklich,
			Vector3.BACK
		)

		if s < 0.0:
			motor_links = triebwerk
		else:
			motor_rechts = triebwerk


## --------------------------------------------------------------------
## Bordsysteme
## --------------------------------------------------------------------

func _bordnetz() -> void:
	# Die gelbe Akkuschiene liegt im freien Abschnitt zwischen
	# Batteriegehaeuse und Verteiler.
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

	# Drei getrennte Abgaenge unter den Kieltraegern.
	# Die Endkaesten sind die Durchfuehrungspunkte ins Schiff.
	# Innerhalb der Kaesten erfolgt der Anschluss an das Geraet.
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

	# Alle Geraeteknoten existieren bereits.
	# Baukasten._netz uebernimmt ihre Zustandswechsel.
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
		"t": "Kabinenlicht",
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
## Freie Wege
## --------------------------------------------------------------------

func _freie_wege() -> void:
	# Die Kontrollvolumen enden knapp vor den Anschlussflaechen.
	# Kein Moebel und kein Stromkasten darf dort hineinragen.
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
	var gang_max: float = mas.end.x - 0.06

	if gang_max - gang_min < 1.10:
		push_warning("Packesel: Maschinengang unter 1.10 m")

	var weg_m: AABB = AABB(
		Vector3(
			gang_min,
			tuer_m.get_center().y - 0.70,
			tuer_m.get_center().z - 0.55
		),
		Vector3(
			gang_max - gang_min,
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
		"Packesel | lichte Einstiege %.2f x %.2f m"
		% [EINGANG.x, EINGANG.y]
	)
	print(
		"Packesel | Maschinengang %.3f m | Ladedeck %.3f m"
		% [mas.end.x - akku.end.x, frachtfeld.size.z]
	)


## --------------------------------------------------------------------
## Bezugsebenen
## --------------------------------------------------------------------

func _boden(innen: AABB) -> AABB:
	return _innenwand(innen, Vector3.DOWN)


func _decke(innen: AABB) -> AABB:
	return _innenwand(innen, Vector3.UP)


func _innenwand(innen: AABB, n: Vector3) -> AABB:
	var achse: int = n.abs().max_axis_index()
	var b: AABB = innen
	b.size[achse] = Neubau.NB_INNEN

	if n[achse] > 0.0:
		b.position[achse] = innen.end[achse]
	else:
		b.position[achse] = innen.position[achse] - Neubau.NB_INNEN

	return b


func _aussenplatte(aussen: AABB, n: Vector3) -> AABB:
	var achse: int = n.abs().max_axis_index()
	var b: AABB = aussen
	b.size[achse] = Neubau.NB_HAUT

	if n[achse] > 0.0:
		b.position[achse] = aussen.end[achse] - Neubau.NB_HAUT
	else:
		b.position[achse] = aussen.position[achse]

	return b

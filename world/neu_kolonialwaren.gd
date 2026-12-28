extends "res://world/haendlerbau.gd"

## KOLONIALWAREN
## Ein fliegender Marktwagen mit gewoelbtem Streifendach,
## breiter Verkaufsseite und separatem Kundeneinstieg.
##
## Die Verkaufsklappe wird geoeffnet gebaut.
## Umschalt+K bewegt sie in unmittelbarer Naehe der Theke.

const BUG: float = -12.00
const LADEN_V: float = -6.00
const LADEN_H: float = 5.80
const HECK: float = 10.85
const HALB: float = 4.20
const AUSSEN: float = HALB + T

const TUE_V: float = -5.70
const TUE_H: float = -4.10

const THEKE_V: float = -2.95
const THEKE_H: float = 1.35
const THEKE_Z: float = -0.80
const THEKE_Y: float = 1.16
const KLAPP_L: float = 1.75

const MINZE: Color = Color("6eb1a0")
const PETROL: Color = Color("286761")
const HIMBEERE: Color = Color("bd504d")
const SAFRAN: Color = Color("e7ad42")
const VANILLE: Color = Color("efe2bf")
const KIRSCHE: Color = Color("893e39")
const PFLAUME: Color = Color("6f505a")
const BIRKE: Color = Color("c39461")
const BLAU: Color = Color("517a87")

const DACHFARBEN: Array[Color] = [
	Color("bd504d"),
	Color("efe2bf"),
	Color("6eb1a0"),
	Color("efe2bf"),
	Color("e7ad42"),
	Color("efe2bf")
]

var kabine: AABB
var laden: AABB
var maschine: AABB


## Der Beschlag bewegt die beiden vorhandenen Bauteile gemeinsam.
## Kein zweites Netz, keine doppelte Kollisionsgeometrie.
class Verkaufsklappe:
	extends Node

	var blatt: Node3D
	var theke: Node3D
	var basis_blatt: Transform3D
	var basis_theke: Transform3D
	var achse: Vector3
	var winkel: float = 0.0
	var ziel: float = 0.0

	func einrichten(a: Node3D, b: Node3D, p: Vector3) -> void:
		blatt = a
		theke = b
		basis_blatt = a.transform
		basis_theke = b.transform
		achse = p
		set_physics_process(false)

	func _unhandled_key_input(event: InputEvent) -> void:
		var taste: InputEventKey = event as InputEventKey
		if taste == null:
			return
		if not taste.pressed or taste.echo:
			return
		if taste.keycode != KEY_K or not taste.shift_pressed:
			return
		if not is_instance_valid(blatt) or not is_instance_valid(theke):
			return
		if not blatt.is_inside_tree() or not theke.is_inside_tree():
			return
		if not blatt.visible or not theke.visible:
			return

		var kamera: Camera3D = get_viewport().get_camera_3d()
		if kamera == null:
			return

		var schiff: Node3D = blatt.get_parent() as Node3D
		if schiff == null:
			return

		var lokal: Vector3 = schiff.to_local(kamera.global_position)
		if lokal.distance_to(achse) > 4.20:
			return

		# Die Klappe wird allein von der Ladenseite bedient.
		if lokal.x > achse.x - 0.15:
			return

		ziel = PI * 0.5 if ziel < 0.1 else 0.0
		set_physics_process(true)
		get_viewport().set_input_as_handled()

	func _physics_process(delta: float) -> void:
		if not is_instance_valid(blatt) or not is_instance_valid(theke):
			set_physics_process(false)
			return

		if not blatt.is_inside_tree() or not theke.is_inside_tree():
			set_physics_process(false)
			return

		winkel = move_toward(winkel, ziel, delta * 0.78)

		var rot: Basis = Basis(Vector3.BACK, winkel)
		var xf: Transform3D = Transform3D(rot, achse - rot * achse)

		blatt.transform = xf * basis_blatt
		theke.transform = xf * basis_theke

		if is_equal_approx(winkel, ziel):
			set_physics_process(false)


func bauen(werft: Neubau) -> void:
	_beginn(werft, "Kolonialwaren", true)

	stil.bleche = [
		VANILLE, MINZE, VANILLE, SAFRAN,
		VANILLE, PETROL, VANILLE, HIMBEERE
	]
	stil.innen = [
		Color("eee2c9"),
		Color("e7dcc1"),
		Color("f1e5cc"),
		Color("e7d6b7")
	]
	stil.boden = BIRKE
	stil.decke = VANILLE
	stil.spant = PETROL
	stil.kante = PETROL
	stil.akzent = SAFRAN
	stil.raster = Vector2(1.72, 1.28)
	stil.innenraster = Vector2(1.40, 1.20)
	stil.bodenraster = Vector2(0.89, 1.84)
	stil.muster = 2
	stil.licht = Color(1.0, 0.88, 0.68)
	stil.lichtenergie = 1.70
	stil.lichtweite = 5.25
	stil.kontur = true
	stil.konturfarbe = SAFRAN
	stil.konturhoehe = 0.048
	stil.unterseite = PETROL
	stil.fensterband = MINZE
	stil.schulter = VANILLE

	_rumpf()
	_marktdach()
	_einstieg()
	_verkaufsseite()
	_warenwand()
	_mittelinseln()
	_kasse()
	_kabine()
	_technik()
	_antrieb()
	_beleuchtung()
	_lichtstrom()

	w.start = Vector3(0, 1.55, -4.86)
	_kontrolle()


func _rumpf() -> void:
	kabine = _raum(
		"kabine", "Fahrerhaus und Koje",
		[
			[BUG, 2.52],
			[-10.85, 3.36],
			[-9.05, HALB],
			[-7.03, HALB],
			[-6.20, HALB]
		],
		[0, 1, 1, 0],
		[0, 1, 1, 0]
	)

	laden = _raum(
		"laden", "Kolonialwaren",
		[
			[LADEN_V, HALB],
			[TUE_V, HALB],
			[TUE_H, HALB],
			[THEKE_V, HALB],
			[THEKE_H, HALB],
			[2.04, HALB],
			[4.78, HALB],
			[LADEN_H, HALB]
		],
		[0, 0, 0, 0, 0, 0, 0],
		[0, 2, 0, 2, 0, 1, 0]
	)

	maschine = _raum(
		"maschine", "Maschinenschacht",
		[
			[6.00, HALB],
			[7.52, HALB],
			[9.04, 3.92],
			[HECK, 3.63]
		],
		[0, 0, 0],
		[0, 0, 0],
		"schacht"
	)

	_abschluss(
		"bug_fahrerhaus", _vorn("kabine"),
		BUG - T, BUG, "kabine", 2, true
	)
	_schott("kabine", "laden")
	_schott("laden", "maschine")
	_abschluss(
		"heck_schacht", _hinten("maschine"),
		HECK, HECK + T, "maschine", 0, true
	)

	# Heller, weit vorgezogener Sonnenblendschutz.
	_block(
		"bug_schirm",
		Vector3(-2.61, 2.66, BUG - T - 0.65),
		Vector3(2.61, 2.82, BUG - T),
		HIMBEERE, "#haut", 0.032
	)

	_block(
		"bug_stossstange",
		Vector3(-2.72, 0.24, BUG - T - 0.25),
		Vector3(2.72, 0.52, BUG - T),
		PETROL, "#haut", 0.042
	)


func _marktdach() -> void:
	# Tonnenprofil aus einzelnen, geschlossenen Dachsegmenten.
	# Die breite ebene Unterkante liegt auf der Dachhaut.
	var y: float = H + T
	var halb: float = HALB - DACH + T - 0.12
	var z0: float = -6.72
	var z1: float = 6.75
	var anzahl: int = 18
	var dz: float = (z1 - z0) / float(anzahl)

	var profil: PackedVector2Array = PackedVector2Array()
	profil.push_back(Vector2(-halb, y))
	profil.push_back(Vector2(halb, y))

	for j: int in range(13):
		var a: float = PI * float(j) / 12.0
		profil.push_back(Vector2(
			cos(a) * halb,
			y + 0.105 + sin(a) * 0.91
		))

	for i: int in range(anzahl):
		var a: float = z0 + dz * i
		var b: float = z0 + dz * (i + 1)

		if i > 0:
			a += 0.006
		if i < anzahl - 1:
			b -= 0.006

		w.profil_z(
			"marktdach_%02d" % i,
			profil, a, b,
			DACHFARBEN[i % DACHFARBEN.size()],
			0.008, blech
		)

	# Vorne und hinten eine breite Abschlussleiste.
	for s: int in [-1, 1]:
		var z: float = z0 - 0.09 if s < 0 else z1 + 0.09

		w.profil_z(
			"dachabschluss_%d" % s,
			profil, z - 0.09, z + 0.09,
			PETROL, 0.012, blech
		)

	# Abgesetzte Schienen auf der Unterseite des Marktwagens.
	for s: int in [-1, 1]:
		_block(
			"fahrkufe_%d" % s,
			Vector3(s * 2.02, -0.84, -8.85),
			Vector3(s * 2.64, -T, 8.80),
			PETROL, "#haut", 0.046
		)

		_block(
			"kufensohle_%d" % s,
			Vector3(s * 2.10, -0.98, -8.85),
			Vector3(s * 2.56, -0.84, 8.80),
			DUNKEL, "#haut", 0.028
		)

		for j: int in 6:
			var z: float = -8.38 + j * 3.02
			_block(
				"kufenflicken_%d_%d" % [s, j],
				Vector3(s * 2.64, -0.80, z),
				Vector3(s * 2.76, -0.50, z + 0.61),
				SAFRAN if j % 2 == 0 else HIMBEERE,
				"#haut", 0.012
			)


func _einstieg() -> void:
	var b: AABB = Neubau.grenzen(
		Vector3(HALB, U, TUE_V),
		Vector3(AUSSEN, O, TUE_H)
	)

	_oeffnung("kundeneingang", b, Vector3.RIGHT)

	# Das Podest beginnt an der ebenen Unterseite des Durchgangs.
	_block(
		"einstiegsschwelle",
		Vector3(AUSSEN, U - 0.14, TUE_V),
		Vector3(AUSSEN + 0.32, U, TUE_H),
		PETROL
	)

	_block(
		"einstiegspodest",
		Vector3(AUSSEN + 0.32, U - 0.14, TUE_V - 0.11),
		Vector3(AUSSEN + 1.53, U, TUE_H + 0.11),
		BIRKE, "#haut", 0.023
	)

	for s: int in [-1, 1]:
		var z: float = TUE_V - 0.065 if s < 0 else TUE_H + 0.065

		_kasten(
			"einstiegspfosten_%d" % s,
			Vector3(AUSSEN + 1.34, U + 0.45, z),
			Vector3(0.11, 0.90, 0.09),
			PETROL
		)

		_kasten(
			"einstiegsgriff_%d" % s,
			Vector3(AUSSEN + 0.71, U + 0.96, z),
			Vector3(1.42, 0.12, 0.09),
			SAFRAN
		)

	_block(
		"einstiegsblende",
		Vector3(AUSSEN, 2.82, TUE_V - 0.12),
		Vector3(AUSSEN + 0.83, 2.98, TUE_H + 0.12),
		HIMBEERE, "#haut", 0.022
	)

	# Der obere Teil des Durchgangs darf die Blende tragen.
	# Die Blende beginnt ausserhalb der eigentlichen Oeffnung.


func _verkaufsseite() -> void:
	# Die untere Bordwand traegt die Theke und ihren Beschlag.
	_block(
		"verkaufsbruestung",
		Vector3(HALB, U, THEKE_V),
		Vector3(AUSSEN, THEKE_Y, THEKE_H),
		MINZE, "laden", 0.017
	)

	_block(
		"verkaufssturz",
		Vector3(HALB, 2.96, THEKE_V),
		Vector3(AUSSEN, O, THEKE_H),
		PETROL, "laden", 0.012
	)

	_oeffnung(
		"verkaufsfenster",
		Neubau.grenzen(
			Vector3(HALB, THEKE_Y, THEKE_V),
			Vector3(AUSSEN, 2.96, THEKE_H)
		),
		Vector3.RIGHT, false
	)

	# Ein Fensterbrett auf der Innenseite nimmt die Obstkisten auf.
	var brett: AABB = _block(
		"obstbrett",
		Vector3(3.27, 1.06, THEKE_V + 0.06),
		Vector3(HALB, THEKE_Y, THEKE_H - 0.06),
		BIRKE, "laden", 0.015
	)

	for i: int in 3:
		var z: float = THEKE_Z + (i - 1) * 1.32

		_boden(
			"obststeige_%d" % i,
			"ut_obststeige", brett.get_center().x, z,
			Vector3.RIGHT,
			Vector3(0.82, 0.63, 1.18),
			"laden", brett.end.y
		)

	# Holzblatt und originaler Klappmechanismus.
	# Der Drehpunkt liegt an der oberen hinteren Blattkante.
	var blatt: AABB = _block(
		"thekenblatt",
		Vector3(AUSSEN, THEKE_Y - 0.10, THEKE_V + 0.12),
		Vector3(AUSSEN + KLAPP_L, THEKE_Y, THEKE_H - 0.12),
		BIRKE, "#haut", 0.014
	)

	_ware(
		"klapptheke",
		"ut_klapptheke",
		Vector3(blatt.get_center().x, blatt.position.y, THEKE_Z),
		Vector3.DOWN, Vector3.RIGHT,
		Vector3(KLAPP_L - 0.08, 0.48, blatt.size.z - 0.10),
		"#haut", innenmat
	)

	for s: int in [-1, 1]:
		var z0: float = THEKE_V if s < 0 else THEKE_H - 0.12

		_block(
			"thekenlager_%d" % s,
			Vector3(AUSSEN, THEKE_Y - 0.22, z0),
			Vector3(AUSSEN + 0.25, THEKE_Y + 0.12, z0 + 0.12),
			MESSING, "#haut", 0.016
		)

	var klappe: Verkaufsklappe = Verkaufsklappe.new()
	w.add_child(klappe)

	klappe.einrichten(
		w.bauteil("thekenblatt"),
		w.bauteil("klapptheke"),
		Vector3(AUSSEN, THEKE_Y, THEKE_Z)
	)

	# Die Markise besitzt eine eigene durchgehende Dachkonsole.
	_block(
		"markisenruecken",
		Vector3(AUSSEN, 3.06, THEKE_V - 0.46),
		Vector3(AUSSEN + 0.22, 4.69, THEKE_H + 0.46),
		PETROL, "#haut", 0.023
	)

	var markise: AABB = _ware(
		"markise", "ut_markise",
		Vector3(AUSSEN + 0.22, 3.61, THEKE_Z),
		Vector3.RIGHT, Vector3.RIGHT,
		Vector3(2.42, 1.02, 5.12),
		"#haut", innenmat
	)

	var schild_y: float = maxf(4.43, markise.end.y + 0.42)

	_ware(
		"ladenschild", "ut_laden_schild",
		Vector3(AUSSEN + 0.22, schild_y, THEKE_Z),
		Vector3.RIGHT, Vector3.RIGHT,
		Vector3(0.46, 0.70, 4.94),
		"#haut", innenmat
	)

	_strom("ladenschild", "Leuchtschild")

	# Der oberste Punkt des Netzes bleibt unter der Klappmechanik.
	_fangnetz(
		"fangnetz_theke",
		"ut_fangnetz_klein",
		1.0, AUSSEN, THEKE_Z, 0.32, PETROL
	)


func _warenwand() -> void:
	# Durchgehende Regalwand auf Backbord.
	# Die vier Felder behalten voneinander unabhaengige Bauraeume.
	var daten: Array = [
		["warenregal_v", "ut_warenregal", -4.49, 2.65],
		["magazin", "ut_ramschmagazin", -1.48, 2.74],
		["warenregal_h", "ut_warenregal", 1.52, 2.68],
		["pfand", "ut_pfandautomat", 4.37, 2.34]
	]

	for q: Array in daten:
		var id: String = String(q[0])
		var z: float = float(q[2])

		var sockel: AABB = _kasten(
			"regalsockel_" + id,
			Vector3(-3.13, 0.07, z),
			Vector3(1.30, 0.14, float(q[3])),
			PETROL, "laden", 0.015
		)

		_boden(
			id, String(q[1]), -3.13, z,
			Vector3.RIGHT,
			Vector3(1.24, 2.72, float(q[3]) - 0.06),
			"laden", sockel.end.y
		)

	_strom("pfand", "Pfandautomat")
	_strom("magazin", "Warenmagazin")

	# Leuchtende Farbleiste unmittelbar unter der Decke.
	_block(
		"regalblende",
		Vector3(-3.47, 3.18, -5.83),
		Vector3(-3.16, H, 5.57),
		HIMBEERE, "laden", 0.025
	)


func _mittelinseln() -> void:
	# Zwei niedrige Verkaufstische. Zwischen Warenwand und
	# Inseln bleibt ein zweiter, schmalerer Bediengang.
	var farben: Array[Color] = [HIMBEERE, MINZE]

	for i: int in 2:
		var z: float = -2.48 + i * 3.60
		var tag: String = str(i)
		var x: float = -1.32

		_kasten(
			"inselsockel_" + tag,
			Vector3(x, 0.11, z),
			Vector3(0.76, 0.22, 2.42),
			PETROL, "laden"
		)

		_kasten(
			"insel_" + tag,
			Vector3(x, 0.49, z),
			Vector3(0.94, 0.54, 2.62),
			farben[i], "laden", 0.030
		)

		var platte: AABB = _kasten(
			"inselplatte_" + tag,
			Vector3(x, 0.81, z),
			Vector3(1.02, 0.10, 2.72),
			VANILLE, "laden", 0.016
		)

		var modell: String = (
			"ut_ramsch_spielzeug_set" if i == 0
			else "ut_ramsch_deko_set"
		)

		_auf(
			"sonderangebot_" + tag,
			modell, platte, Vector3.ZERO,
			Vector3(0.94, 1.10, 2.60),
			"laden", Vector3.RIGHT
		)

	# Wasser und ein kleines Regal am Ende der Einkaufsrunde.
	_boden(
		"wasserspender", "ut_wasserspender_laden",
		-1.47, 4.42, Vector3.RIGHT,
		Vector3(1.05, 2.20, 1.58), "laden"
	)

	_strom("wasserspender", "Wasserspender")


func _kasse() -> void:
	# Kasse und Fotostation hinter dem Verkaufsfenster.
	_kasten(
		"kassensockel",
		Vector3(2.59, 0.105, 3.08),
		Vector3(1.16, 0.21, 2.54),
		PETROL, "laden"
	)

	_kasten(
		"kassenmoebel",
		Vector3(2.59, 0.575, 3.08),
		Vector3(1.31, 0.73, 2.68),
		HIMBEERE, "laden", 0.032
	)

	var platte: AABB = _kasten(
		"kassenplatte",
		Vector3(2.59, 0.99, 3.08),
		Vector3(1.43, 0.10, 2.82),
		BIRKE, "laden", 0.017
	)

	_auf(
		"kasse", "ut_kassenapparat", platte,
		Vector3(0, 0, -0.65),
		Vector3(1.22, 0.95, 1.14),
		"laden", Vector3.LEFT
	)

	_auf(
		"fotokamera", "ut_sofortbildkamera", platte,
		Vector3(0, 0, 0.72),
		Vector3(1.05, 1.10, 1.08),
		"laden", Vector3.LEFT
	)

	_strom("kasse", "Ladenkasse")
	_strom("fotokamera", "Sofortbildkamera")

	# Pflanzkasten am hinteren Schott.
	_boden(
		"ladenpflanzen", "lx_pflanzkasten",
		2.55, 5.10, Vector3.FORWARD,
		Vector3(2.34, 1.12, 0.82), "laden"
	)

	# Angebotsstapel neben der Eingangstuer, ausserhalb der Laufbahn.
	for j: int in 2:
		_boden(
			"obst_eingang_%d" % j,
			"ut_obststeige",
			2.32 + j * 1.00, -3.50,
			Vector3.FORWARD,
			Vector3(0.88, 0.72, 0.82), "laden"
		)


func _kabine() -> void:
	# Der schmalere Bug bestimmt die Breite des Fahrerplatzes.
	_boden(
		"fahrstand", "s_steuerpult",
		0.0, -11.12, Vector3.BACK,
		Vector3(3.65, 1.68, 1.34), "kabine"
	)

	_boden(
		"fahrersitz", "lx_pilotensitz_luxus",
		0.0, -9.61, Vector3.FORWARD,
		Vector3(1.14, 1.72, 1.10), "kabine"
	)

	_koje("kabine", -2.44, -7.68, Vector3.FORWARD)

	_boden(
		"kleiderschrank", "lx_schrank_einbau",
		3.04, -7.19, Vector3.FORWARD,
		Vector3(1.38, 2.64, 1.28), "kabine"
	)

	var tisch: AABB = _kasten(
		"tisch_fruehstueck",
		Vector3(2.55, 0.38, -8.84),
		Vector3(1.78, 0.76, 1.03),
		BIRKE, "kabine", 0.025
	)

	_auf(
		"radio", "h_radio", tisch,
		Vector3(0.39, 0, 0),
		Vector3(0.63, 0.45, 0.58), "kabine"
	)

	_auf(
		"tischobst", "ut_obststeige", tisch,
		Vector3(-0.40, 0, 0),
		Vector3(0.74, 0.52, 0.80), "kabine"
	)

	_ware(
		"plakat", "k_plakat",
		Vector3(-2.50, 1.76, kabine.end.z),
		Vector3.FORWARD, Vector3.FORWARD,
		Vector3(0.85, 1.10, 0.08), "kabine"
	)

	_strom("fahrstand", "Fahrstand")


func _technik() -> void:
	_hauptstrom("maschine", "Kolonialwaren")
	_werkstatt("maschine", 7.31, 2.99)

	_boden(
		"rechner", "f_rechner",
		2.53, 9.25, Vector3.LEFT,
		Vector3(1.27, 2.54, 1.38),
		"maschine"
	)

	_strom("rechner", "Warenwirtschaft")


func _antrieb() -> void:
	var z: float = HECK + T

	_block(
		"schubholm",
		Vector3(-3.86, 0.51, z),
		Vector3(3.86, 2.89, z + 0.28),
		PETROL, "#haut", 0.044
	)

	# Grosser Mittelmotor, seitlich zwei kleinere Rangierduesen.
	for s: int in [-1, 0, 1]:
		var x: float = s * 2.66
		var r: float = 1.13 if s == 0 else 0.69
		var laenge: float = 1.98 if s == 0 else 1.31

		var tag: String = "mitte"
		if s < 0:
			tag = "bb"
		elif s > 0:
			tag = "sb"

		_kasten(
			"motorlager_" + tag,
			Vector3(x, 1.70, z + 0.42),
			Vector3(r * 2.10, r * 2.10, 0.28),
			SAFRAN if s == 0 else VANILLE,
			"#haut", 0.045
		)

		_motor(
			"triebwerk_" + tag,
			x, 1.70, z + 0.56,
			r, laenge,
			HIMBEERE if s == 0 else MINZE
		)

	# Kleine farbige Heckhaube oberhalb der Duesen.
	_block(
		"heckhaube",
		Vector3(-3.35, 2.89, z),
		Vector3(3.35, 3.09, z + 0.83),
		SAFRAN, "#haut", 0.031
	)


func _beleuchtung() -> void:
	_lampe("licht_kabine", "kabine", 0.0, -8.24, 2.22)

	_lampe("licht_laden_v", "laden", -1.16, -4.20, 2.34)
	_lampe("licht_laden_m", "laden", -1.16, -0.70, 2.64)
	_lampe("licht_laden_h", "laden", -1.16, 3.38, 2.54)

	_lampe("licht_theke", "laden", 2.43, -1.12, 2.80)
	_lampe("licht_kasse", "laden", 2.43, 3.36, 2.16)

	_lampe("licht_schacht", "maschine", 0.0, 8.29, 1.96)


func _kontrolle() -> void:
	w.freiraum(
		"kundengang",
		Neubau.grenzen(
			Vector3(-0.68, 0.26, -8.66),
			Vector3(0.68, 2.12, 8.70)
		)
	)

	w.freiraum(
		"eingang_innen",
		Neubau.grenzen(
			Vector3(0.68, 0.23, TUE_V + 0.065),
			Vector3(HALB, 2.18, TUE_H - 0.065)
		)
	)

	w.freiraum(
		"zugang_theke",
		Neubau.grenzen(
			Vector3(0.70, 0.22, -2.70),
			Vector3(3.18, 2.18, 1.10)
		)
	)

	w.freiraum(
		"spielerstart",
		Neubau.kasten(w.start, Vector3.ONE * 0.82)
	)


static func namen() -> Dictionary:
	var n: Dictionary = grundnamen()
	n.merge({
		"marktdach_": "Gestreiftes Marktdach",
		"dachabschluss_": "Dachabschluss",
		"fahrkufe_": "Fahrkufe",
		"kufensohle_": "Kufensohle",
		"kufenflicken_": "Kufenbeschlag",
		"bug_schirm": "Sonnenblende",
		"bug_stossstange": "Stoßstange",
		"einstiegsschwelle": "Ladenschwelle",
		"einstiegspodest": "Einstiegspodest",
		"einstiegspfosten_": "Geländerpfosten",
		"einstiegsgriff_": "Handlauf",
		"einstiegsblende": "Eingangsblende",
		"verkaufsbruestung": "Verkaufsbrüstung",
		"verkaufssturz": "Verkaufsfenstersturz",
		"obstbrett": "Obstauslage",
		"thekenblatt": "Klappbare Holztheke",
		"thekenlager_": "Thekenscharnier",
		"markisenruecken": "Markisenträger",
		"regalsockel_": "Regalsockel",
		"regalblende": "Regalabschluss",
		"inselsockel_": "Verkaufssockel",
		"insel_": "Verkaufstisch",
		"inselplatte_": "Auslageplatte",
		"kassensockel": "Kassensockel",
		"kassenmoebel": "Kassenmöbel",
		"kassenplatte": "Kassenplatte",
		"heckhaube": "Heckhaube",
		"ut_klapptheke": "Klappmechanik",
		"ut_markise": "Markise",
		"ut_laden_schild": "Ladenschild",
		"ut_obststeige": "Obststeige",
		"ut_warenregal": "Warenregal",
		"ut_kassenapparat": "Registrierkasse",
		"ut_pfandautomat": "Pfandautomat",
		"ut_ramschmagazin": "Ramschmagazin",
		"ut_sofortbildkamera": "Sofortbildkamera",
		"ut_ramsch_spielzeug_set": "Spielzeugsortiment",
		"ut_ramsch_deko_set": "Dekorationssortiment",
		"ut_wasserspender_laden": "Wasserspender"
	}, true)
	return n

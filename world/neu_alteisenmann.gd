extends "res://world/haendlerbau.gd"

## ALTEISENMANN
## Offener Schrottsammler mit zwei versetzten Magnetportalen.
## Zwei tiefe Laengskufen tragen ein auswechselbares Arbeitsdeck.
## Das Kontor bildet die verglaste Stirn des achteren Aufbaus.

const BUG: float = -16.30
const DECK_H: float = 1.00
const BREITE: float = 5.50
const BORD: float = 5.20
const HECK: float = 14.10

const ROST: Color = Color("87422c")
const ZIEGEL: Color = Color("ac5032")
const SENF: Color = Color("c79a39")
const PETROL: Color = Color("476965")
const ALTWEISS: Color = Color("b9b29a")
const SCHWARZ: Color = Color("292f31")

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
		Color("a8a18e"),
		Color("958e7b"),
		Color("a39c84"),
		Color("898f85")
	]
	stil.boden = Color("535b58")
	stil.decke = Color("a39b85")
	stil.spant = SCHWARZ
	stil.kante = ROST
	stil.akzent = SENF
	stil.raster = Vector2(1.56, 1.25)
	stil.innenraster = Vector2(1.18, 1.08)
	stil.bodenraster = Vector2(1.15, 1.15)
	stil.licht = Color(1.0, 0.79, 0.56)
	stil.lichtenergie = 1.75
	stil.lichtweite = 5.40

	innenmat = w.glattmaterial(0.88, 0.045, 0.0)
	_aufbau()
	_innenbleche()
	_arbeitsdeck()
	_bugkufen()
	_schrottanlage()
	_netze()
	_kontor()
	_kabine()
	_maschinenraum()
	_heckantrieb()
	_dach()
	_beleuchtung()
	_lichtstrom()

	w.start = Vector3(0, 1.55, 3.52)
	_kontrolle()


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
	var m: Material = w.glattmaterial(0.88, 0.045, 0.0)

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


func _arbeitsdeck() -> void:
	var grenzen_x: Array[float] = [
		-BREITE, -3.76, -1.02, 1.02, 3.76, BREITE
	]
	var n: int = 9
	var dz: float = (DECK_H - BUG) / float(n)

	# Die offenen Deckplatten sitzen auf durchgehenden Kufen
	# und Querjochen. Der Anschluss an das Kontor ist buendig.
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

			# Die Streben liegen auf der Deckseite der Bordwand.
			_block(
				"bordrippe_" + tag,
				Vector3(s * 5.10, 0, z0 + 0.28),
				Vector3(s * BORD, 0.92, z0 + 0.46),
				EISEN, "#haut", 0.012
			)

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

		for i: int in 5:
			var z: float = -14.90 + i * 3.30
			_block(
				"kielbeschlag_%d_%d" % [s, i],
				Vector3(s * 3.64, -1.27, z),
				Vector3(s * 3.80, -0.66, z + 1.32),
				SENF if i == 1 else EISEN,
				"#haut", 0.020
			)

	# Lastverteiler unter dem hinteren Ende des Arbeitsdecks.
	_block(
		"deckabschluss",
		Vector3(-5.08, -0.56, 0.70),
		Vector3(5.08, -0.24, DECK_H),
		EISEN
	)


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

	# Freier mittlerer Einstieg zwischen den beiden Bugkufen.
	_block(
		"bugtritt",
		Vector3(-1.0, -0.24, -17.32),
		Vector3(1.0, 0.0, BUG),
		STAHL
	)


func _magnetportal(
	s: int,
	z: float,
	hoehe: float,
	farbe: Color
) -> void:
	var x: float = s * 3.02
	var tag: String = "bb" if s < 0 else "sb"

	var mulde: AABB = _boden(
		"mulde_" + tag,
		"ut_sortiermulde",
		x, z, Vector3.FORWARD,
		Vector3(3.34, 1.87, 4.90),
		"#haut"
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

		for i: int in 3:
			var y: float = 0.62 + i * 0.85
			_block(
				"portalwarnung_%s_%d_%d" % [tag, j, i],
				Vector3(px - 0.13, y, z - 0.44),
				Vector3(px + 0.13, y + 0.20, z - 0.38),
				SENF, "#haut", 0.008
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
		Vector3(4.04, 0.24, 0.48),
		SCHWARZ
	)

	var magnet: AABB = _ware(
		"magnet_" + tag,
		"ut_magnetbuegel",
		Vector3(x, decke, z),
		Vector3.DOWN, Vector3.FORWARD,
		Vector3(3.38, 2.04, 1.94),
		"#haut"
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
	# Laengen in Schiffsrichtung entsprechen der lokalen X-Achse.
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


func _kontor() -> void:
	# Verkaufstresen mit zurueckgesetztem Sockel,
	# breiter Schreibplatte und eingelassener Geldkante.
	_block(
		"kontorsockel",
		Vector3(-4.05, 0, 2.87),
		Vector3(-1.31, 0.17, 3.52),
		SCHWARZ, "kontor"
	)

	_block(
		"kontortresen",
		Vector3(-4.18, 0.17, 2.79),
		Vector3(-1.18, 1.01, 3.60),
		HOLZ, "kontor", 0.028
	)

	var platte: AABB = _block(
		"kontorplatte",
		Vector3(-4.28, 1.01, 2.70),
		Vector3(-1.08, 1.105, 3.70),
		ALTWEISS, "kontor", 0.019
	)

	_block(
		"kontorkante",
		Vector3(-4.20, 0.88, 2.73),
		Vector3(-1.16, 0.98, 2.79),
		MESSING, "kontor", 0.009
	)

	_auf(
		"handelskasse", "ut_kassenapparat", platte,
		Vector3(-0.69, 0, 0),
		Vector3(1.06, 0.84, 0.78),
		"kontor", Vector3.BACK
	)

	_auf(
		"kontor_radio", "h_radio", platte,
		Vector3(0.82, 0, 0),
		Vector3(0.61, 0.48, 0.50), "kontor"
	)

	_boden(
		"kontorstuhl", "lx_pilotensitz_luxus",
		-2.70, 4.73, Vector3.FORWARD,
		Vector3(1.05, 1.65, 1.05), "kontor"
	)

	_ware(
		"eichung", "ut_eichplakette_tafel",
		Vector3(-2.66, 1.72, kontor.end.z),
		Vector3.FORWARD, Vector3.FORWARD,
		Vector3(2.42, 1.44, 0.22), "kontor"
	)

	_boden(
		"fahrstand", "s_steuerpult",
		2.72, 2.36, Vector3.BACK,
		Vector3(2.95, 1.70, 1.42), "kontor"
	)

	_boden(
		"fahrersitz", "lx_pilotensitz_luxus",
		2.72, 3.92, Vector3.FORWARD,
		Vector3(1.12, 1.75, 1.10), "kontor"
	)

	_boden(
		"rechner", "f_rechner",
		3.42, 5.43, Vector3.FORWARD,
		Vector3(1.48, 2.74, 1.10), "kontor"
	)

	_strom("handelskasse", "Ankaufskasse")
	_strom("fahrstand", "Fahrstand")
	_strom("rechner", "Handelsrechner")


func _kabine() -> void:
	_koje("kabine", -2.86, 8.19, Vector3.FORWARD)

	_boden(
		"kleiderschrank", "lx_schrank_einbau",
		3.45, 9.25, Vector3.FORWARD,
		Vector3(1.62, 2.62, 1.12), "kabine"
	)

	var tisch: AABB = _block(
		"tisch_kabine",
		Vector3(1.35, 0, 6.78),
		Vector3(4.10, 0.79, 7.55),
		PETROL, "kabine", 0.021
	)

	_auf(
		"kabinenradio", "h_radio", tisch,
		Vector3(0.68, 0, 0),
		Vector3(0.70, 0.55, 0.55), "kabine"
	)

	_auf(
		"fernglas", "h_fernglas", tisch,
		Vector3(-0.70, 0, 0),
		Vector3(0.65, 0.55, 0.54), "kabine"
	)

	_kasten(
		"sitz_kabine",
		Vector3(2.03, 0.24, 8.24),
		Vector3(0.73, 0.48, 0.67),
		HOLZ, "kabine", 0.032
	)

	_ware(
		"kabinenplakat", "k_plakat",
		Vector3(2.69, 1.89, kabine.position.z),
		Vector3.BACK, Vector3.BACK,
		Vector3(0.85, 1.10, 0.08), "kabine"
	)


func _maschinenraum() -> void:
	_hauptstrom("maschine", "Alteisenmann")
	_werkstatt("maschine", 11.54, 3.29)

	_boden(
		"trommel", "ut_anbau_kabeltrommel",
		2.60, 13.12, Vector3.LEFT,
		Vector3(1.52, 1.65, 1.05), "maschine"
	)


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


func _dach() -> void:
	var y: float = H + T

	# Asymmetrischer Reklamemast mit Wartungskasten.
	_kasten(
		"mastfuss",
		Vector3(-2.78, y + 0.15, 4.64),
		Vector3(1.38, 0.30, 1.62),
		ROST
	)

	var mast: AABB = _kasten(
		"reklamemast",
		Vector3(-2.78, y + 1.68, 4.64),
		Vector3(0.42, 2.76, 0.54),
		SENF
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
		Vector3(1.20, 0.22, 0.68),
		SCHWARZ
	)

	# Unterschiedlich hohe Filter- und Abluftkaesten.
	for i: int in 3:
		var x: float = -2.55 + i * 2.55
		var hoch: float = [0.78, 1.40, 0.98][i]
		var tag: String = str(i)

		var sockel: AABB = _kasten(
			"abluftsockel_" + tag,
			Vector3(x, y + 0.13, 11.88),
			Vector3(1.52, 0.26, 1.74),
			EISEN
		)

		var turm: AABB = _kasten(
			"abluftkasten_" + tag,
			Vector3(x, sockel.end.y + hoch * 0.5, 11.88),
			Vector3(1.22, hoch, 1.40),
			FLICKEN[i + 2]
		)

		_kasten(
			"abluftdeckel_" + tag,
			Vector3(x, turm.end.y + 0.08, 11.88),
			Vector3(1.43, 0.16, 1.62),
			SCHWARZ
		)

		for j: int in 5:
			_kasten(
				"abluftlamelle_%d_%d" % [i, j],
				Vector3(
					x, sockel.end.y + 0.15 + j * 0.115, 11.14
				),
				Vector3(0.90, 0.042, 0.08),
				STAHL, "#haut", 0.007
			)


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
		"kontortresen": "Ankaufstresen",
		"kontorplatte": "Schreibplatte",
		"kontorkante": "Messingkante",
		"heckschutz_": "Triebwerksschutz",
		"mastfuss": "Mastfuß",
		"reklamemast": "Reklamemast",
		"mastkopf": "Mastkopf",
		"abluftsockel_": "Filterlager",
		"abluftkasten_": "Abluftfilter",
		"abluftdeckel_": "Filterhaube",
		"abluftlamelle_": "Lüftungslamelle",
		"ut_sortiermulde": "Sortiermulde",
		"ut_magnetbuegel": "Magnetbügel",
		"ut_schrottballenpresse": "Schrottballenpresse",
		"ut_materialscanner": "Materialscanner",
		"ut_traegheitswaage": "Trägheitswaage",
		"ut_auslage_stase": "Staseauslage",
		"ut_preistafel_klapp": "Klappbare Preistafel",
		"ut_eichplakette_tafel": "Eichplakette",
		"ut_funkwerbung_lautsprecher": "Werbelautsprecher",
		"ut_kassenapparat": "Ankaufskasse",
		"ut_werkzeugkiste_gross": "Werkzeugkiste",
		"ut_anbau_kabeltrommel": "Kabeltrommel"
	}, true)
	return n

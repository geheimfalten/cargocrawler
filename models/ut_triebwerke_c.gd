extends RefCounted

## TKM WALZWERK C
##
## Schweres Schlitztriebwerk für Arbeits- und Handelsschiffe.
## Überarbeitung des ursprünglichen TKM Walzwerk.
##
## Zwei breite Lüfterbänke mit tiefen, einzeln eingesetzten
## Kühllamellen fassen einen durchgehenden Plasmaschlitz ein.
## Massive Stahlbacken, stumpfe Schweißstege und verschraubte
## Lastgurte bilden die tragende Konstruktion.
##
## Der Blick durch die Lüfterfelder reicht bis zu den innenliegenden
## Wärmetauschern. Hinter dem Schubspalt liegen gestaffelte Glutkörper.
##
## Ursprung Mitte Anschlussfläche, Z = 0.
## Ausströmrichtung +Z, Oberseite +Y. Maße in Metern.
## Anschlussachsen X = +/-1,755 m und Y = +/-0,980 m.
## Maximale Höhe 2,360 m, Tiefe 1,9055 m.
##
## Alle Bauteile werden aus geschlossenen Einzelkörpern aufgebaut.
## Feste Verbindungen liegen auf gemeinsamen Kontaktgrenzen.
## Bewegliche Versorgungsleitungen gehören in den Schiffsplan.
## Keine externen Modelle oder Materialien erforderlich.


# ===========================================================================
# Materialien
# ===========================================================================

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b88136")
const ROT := Color("a53e30")
const GELB := Color("e0b324")

const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const SCHWARZ := Color("1a1d1f")
const GRAPHIT := Color("2c3235")
const NAHT := Color("777b78")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")

const GUMMI := Color("252a2c")
const SCHLAUCH := Color("30383b")
const CREME := Color("ded6b9")

const HITZE := Color("59443a")
const ZUNDER := Color("47342c")
const KERAMIK := Color("756c60")
const ASCHE := Color("928878")
const RUSS := Color("211c19")
const SCHLUND := Color("321b14")

const GLUT_DUNKEL := Color("9c341b")
const GLUT_ROT := Color("dc4b1f")
const GLUT := Color("ff842e")
const GLUT_HELL := Color("ffb64f")
const GLUT_WEISS := Color("ffe0a0")
const GLUT_KERN := Color("fff0c7")

const SEITEN := [-1.0, 1.0]
const BUDGET := 9000

# Gemeinsame Bezugsebenen der Konstruktion.
const INNEN_X := 1.590
const SCHLITZ_Y := 0.180
const BACKEN_Y := 0.345
const BANK_Y := 0.825
const GURT_Y := 1.090

const FELDER := 6
const FELD_RASTER := 0.520
const LAMELLEN := 10
const LAMELLEN_RASTER := 0.044
const LAMELLEN_DICKE := 0.012


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"tw_plasmaschlitz_c",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"tw_plasmaschlitz_c":
			_plasmaschlitz_c(k)
		_:
			push_error("Unbekanntes Triebwerk: " + id)

	if k.tri_count() > BUDGET:
		push_warning(
			"%s: %d Dreiecke, vorgesehen sind höchstens %d." %
			[id, k.tri_count(), BUDGET]
		)

	return k


# ===========================================================================
# Werkstattgrundformen
# ===========================================================================

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ]:
		k.mat(c, 0.05, 0.78)
	elif c in [HITZE, ZUNDER]:
		k.mat(c, 0.58, 0.61)
	elif c in [KERAMIK, ASCHE]:
		k.mat(c, 0.12, 0.83)
	elif c in [RUSS, SCHLUND]:
		k.mat(c, 0.04, 0.94)
	elif c in [
		GLUT_DUNKEL, GLUT_ROT, GLUT,
		GLUT_HELL, GLUT_WEISS, GLUT_KERN
	]:
		k.mat(c, 0.03, 0.37)
	else:
		k.mat(c, 0.08, 0.72)


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase := 0.0,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


## Quader zwischen exakt angegebenen Grenzflächen.
static func _block(
	k: MeshKit,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	fase := 0.0
) -> void:
	var a := Vector3(x0, y0, z0)
	var b := Vector3(x1, y1, z1)

	_b(k, (a + b) * 0.5, b - a, c, fase)


## Gespiegelter Quader mit positiven Abständen von der Mittelachse.
static func _paar_y(
	k: MeshKit,
	s: float,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	fase := 0.0
) -> void:
	_block(k,
		x0, x1,
		minf(s * y0, s * y1),
		maxf(s * y0, s * y1),
		z0, z1, c, fase)


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n := 10,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _blech(
	k: MeshKit,
	p: Vector3,
	poly: PackedVector2Array,
	dicke: float,
	c: Color,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(poly, dicke, 0.0)
	k.pop()


## Montage auf einer ebenen Oberfläche.
## Der Schraubenkopf beginnt genau an der angegebenen Fläche.
static func _schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r := 0.025,
	c := STAHL
) -> void:
	var h := r * 0.78

	_rad(k, p + normal * (h * 0.5),
		normal, r, h, c, 6)


## Ein hohles Rohr mit geschlossenen Ringflächen an beiden Enden.
## Lokale Rohrachse entlang Y.
static func _hohlrohr_y(
	k: MeshKit,
	p: Vector3,
	r: float,
	innen: float,
	laenge: float,
	c: Color,
	n := 10
) -> void:
	_stoff(k, c)
	k.push(p, Vector3(90, 0, 0))

	k.frame(
		MeshKit.ngon(r, n),
		MeshKit.ngon(innen, n),
		laenge
	)

	k.pop()


## Geschlossene Schweißraupe mit dreieckigem Querschnitt.
## Die beiden Katheten liegen an den rechtwinkligen Stahlflächen an.
static func _kehlnaht_x(
	k: MeshKit,
	x0: float,
	x1: float,
	y: float,
	z: float,
	sy: float,
	sz: float,
	r := 0.014
) -> void:
	var poly := PackedVector2Array([
		Vector2(0, 0),
		Vector2(-sz * r, 0),
		Vector2(0, sy * r),
	])

	_blech(k, Vector3((x0 + x1) * 0.5, y, z),
		poly, x1 - x0, NAHT, Vector3(0, 90, 0))


## Geschlossene Schweißraupe entlang Z.
static func _kehlnaht_z(
	k: MeshKit,
	x: float,
	y: float,
	z0: float,
	z1: float,
	sx: float,
	sy: float,
	r := 0.012
) -> void:
	var poly := PackedVector2Array([
		Vector2(0, 0),
		Vector2(sx * r, 0),
		Vector2(0, sy * r),
	])

	_blech(k, Vector3(x, y, (z0 + z1) * 0.5),
		poly, z1 - z0, NAHT)


# ===========================================================================
# TKM WALZWERK C
# ===========================================================================

static func _plasmaschlitz_c(k: MeshKit) -> void:
	_anschluss(k)
	_seitenrahmen(k)
	_plasmakammer(k)

	for s: float in SEITEN:
		_lastgurt(k, s)
		_stahlbacke(k, s)
		_waermetauscher(k, s)
		_luefterbank(k, s)
		_dachhaut(k, s)

	_seitenkuehlung(k)
	_verschleiss(k)


# ===========================================================================
# 01 — Anschluss am Rumpf
#
# Die ursprünglichen vier Anschlussbereiche bleiben erhalten.
# Die beiden Querauflagen enden an den inneren Säulenflächen.
# ===========================================================================

static func _anschluss(k: MeshKit) -> void:
	for s: float in SEITEN:
		# Seitliche Anschlussblöcke der alten Ausführung.
		_b(k, Vector3(s * 1.755, 0, 0.178),
			Vector3(0.285, 2.310, 0.356), BRAUN, 0.017)

		# Obere und untere Anschlussauflage.
		_b(k, Vector3(0, s * 0.980, 0.096),
			Vector3(3.225, 0.260, 0.192), DUNKEL)

	# Separates, dünnes Schott zwischen den Anschlussauflagen.
	_block(k,
		-1.6125, 1.6125,
		-0.850, 0.850,
		0.047, 0.059, DUNKEL)

	# Rückwärtige Spanten des Maschinenraums.
	for x: float in [-1.420, -0.780, 0.0, 0.780, 1.420]:
		_b(k, Vector3(x, 0, 0.098),
			Vector3(0.064, 1.700, 0.078),
			GRUND if x == 0.0 else EISEN)

	# Zweite Wand als Träger der Glutkammer und der Wärmetauscher.
	_block(k,
		-1.590, 1.590,
		-0.850, 0.850,
		0.137, 0.151, SCHLUND)

	# Die seitlichen Randstücke schließen die schmalen Zwischenräume.
	for s: float in SEITEN:
		_b(k, Vector3(s * 1.60125, 0, 0.2075),
			Vector3(0.0225, 1.700, 0.297), EISEN)


# ===========================================================================
# 02 — Tragende Seitenrahmen
#
# Tiefe Doppel-T-Profile. Die sichtbaren Hohlräume bleiben frei.
# ===========================================================================

static func _seitenrahmen(k: MeshKit) -> void:
	for s: float in SEITEN:
		# Innere Wand des Schubkanals.
		_b(k, Vector3(s * 1.60125, 0, 0.95025),
			Vector3(0.0225, 2.180, 1.1885), DUNKEL)

		# Durchgehender Rücken des Lastprofils.
		_b(k, Vector3(s * 1.755, 0, 0.95025),
			Vector3(0.062, 2.310, 1.1885), ROST)

		# Zwei breite Flansche.
		for sy: float in SEITEN:
			_b(k, Vector3(s * 1.66825, sy * 1.037, 0.95025),
				Vector3(0.1115, 0.106, 1.1885), EISEN)

			_b(k, Vector3(s * 1.8405, sy * 1.037, 0.95025),
				Vector3(0.109, 0.106, 1.1885), EISEN)

		# Ausgesteifte Taschen zwischen den Flanschen.
		for i: int in 4:
			var z := 0.474 + float(i) * 0.315

			_b(k, Vector3(s * 1.66825, 0, z),
				Vector3(0.1115, 1.968, 0.044),
				BRAUN if i % 2 == 0 else EISEN)

			_b(k, Vector3(s * 1.8405, 0, z),
				Vector3(0.109, 1.968, 0.044),
				ROST if i == 2 else BRAUN)

		# Massiver, nach achtern vorstehender Säulenkopf.
		_b(k, Vector3(s * 1.755, 0, 1.603),
			Vector3(0.319, 2.360, 0.117), BRAUN, 0.011)

		# Dunkle Anschlussleiste an der inneren Schlundwand.
		_b(k, Vector3(s * 1.59275, 0, 1.603),
			Vector3(0.0055, 2.110, 0.117), DUNKEL)

		# Stahlbeschlag über der lackierten Stirnfläche.
		_b(k, Vector3(s * 1.755, 0, 1.690),
			Vector3(0.245, 2.246, 0.057), EISEN, 0.009)

		for i: int in 7:
			var y := -1.005 + float(i) * 0.335

			_schraube(k,
				Vector3(s * 1.755, y, 1.7185),
				Vector3.BACK, 0.036,
				STAHL if i != 4 else ROST)

		# Lange seitliche Stahlbacke bis an die Austrittsebene.
		_b(k, Vector3(s * 1.611, 0, 1.75875),
			Vector3(0.042, 1.640, 0.1945), HITZE)

		# Vertikale Abschlussschiene, sichtbar neben den Lamellen.
		_b(k, Vector3(s * 1.625, 0, 1.872),
			Vector3(0.070, 1.640, 0.032), STAHL)


# ===========================================================================
# 03 — Plasmakammer
#
# Ein breiter Glutstreifen mit unterschiedlich heißen Segmenten.
# Alle Farbzonen sind eigene, aufeinanderliegende Körper.
# Der Schubweg bleibt über die gesamte Breite offen.
# ===========================================================================

static func _plasmakammer(k: MeshKit) -> void:
	# Dunkle, rotglühende Rückwand.
	_block(k,
		-1.590, 1.590,
		-SCHLITZ_Y, SCHLITZ_Y,
		0.151, 0.179, GLUT_DUNKEL)

	# Die einzelnen Glutsegmente liegen vor dem dunklen Grund.
	for i: int in 24:
		var x := -1.495 + float(i) * 0.130
		var h := 0.285 - float(i % 4) * 0.009
		var y := float((i % 3) - 1) * 0.006

		_b(k, Vector3(x, y, 0.194),
			Vector3(0.116, h, 0.030),
			GLUT_ROT if i % 5 == 0 else GLUT)

		_b(k, Vector3(x, y, 0.216),
			Vector3(0.099, h * 0.68, 0.014),
			GLUT if i % 5 == 0 else GLUT_HELL)

		_b(k, Vector3(x, y, 0.229),
			Vector3(0.079, h * 0.31, 0.012),
			GLUT_HELL if i % 4 == 0 else GLUT_WEISS)

		if i in [3, 7, 10, 11, 12, 15, 19, 21]:
			_b(k, Vector3(x, y, 0.240),
				Vector3(0.053, 0.032, 0.010), GLUT_KERN)

	# Aus einzelnen Platten zusammengesetzte Innenauskleidung.
	for s: float in SEITEN:
		for i: int in 7:
			var z0 := 0.256 + float(i) * 0.210
			var z1 := z0 + 0.195

			_paar_y(k, s,
				-1.574, 1.574,
				0.166, SCHLITZ_Y,
				z0, z1,
				HITZE if i < 3 else KERAMIK)

		# Kurze, dunklere Endsegmente der Auskleidung.
		_paar_y(k, s,
			-1.574, 1.574,
			0.166, SCHLITZ_Y,
			1.726, 1.790, ZUNDER)


# ===========================================================================
# 04 — Massive Lastgurte
#
# Durchgehende, verschraubte Stahlträger oberhalb und unterhalb
# der Lüfterfelder. Hinter den Gurten bleibt das Profil offen.
# ===========================================================================

static func _lastgurt(k: MeshKit, s: float) -> void:
	# Übergang von der originalen Anschlussauflage.
	_paar_y(k, s,
		-1.590, 1.590,
		0.850, 1.090,
		0.192, 0.356, BRAUN)

	# Unterer Flansch des Hohlprofils.
	_paar_y(k, s,
		-1.590, 1.590,
		BANK_Y, 0.875,
		0.356, 1.530, EISEN)

	# Oberer Flansch.
	_paar_y(k, s,
		-1.590, 1.590,
		1.035, GURT_Y,
		0.356, 1.530, BRAUN)

	# Stege in den offenen Profilkammern.
	for i: int in 7:
		var x := -1.560 + float(i) * FELD_RASTER

		_b(k, Vector3(x, s * 0.955, 0.943),
			Vector3(0.060, 0.160, 1.174),
			ROST if i in [1, 5] else EISEN)

	# Geschmiedeter Stirnträger.
	_paar_y(k, s,
		-1.590, 1.590,
		BANK_Y, GURT_Y,
		1.530, 1.762, ROST, 0.012)

	# Breite Deckschiene mit blanken Kanten.
	_paar_y(k, s,
		-1.565, 1.565,
		0.875, 1.045,
		1.762, 1.820, EISEN, 0.007)

	_paar_y(k, s,
		-1.535, 1.535,
		0.904, 1.016,
		1.820, 1.849, STAHL)

	# Die großen Köpfe sitzen in einer gleichmäßigen Reihe.
	for i: int in 13:
		var x := -1.500 + float(i) * 0.250

		_schraube(k, Vector3(x, s * 0.960, 1.849),
			Vector3.BACK, 0.028,
			DUNKEL if i % 4 == 1 else EISEN)


# ===========================================================================
# 05 — Schwere Stahlbacken am Durchlass
#
# Der zentrale Spalt wird von zwei langen, flachen Stahlprofilen
# eingefasst. Die Lippe ist stumpf und über die gesamte Länge gerade.
# ===========================================================================

static func _stahlbacke(k: MeshKit, s: float) -> void:
	# Unterteil der Backe, zugleich Wand des Plasmakanals.
	_paar_y(k, s,
		-1.590, 1.590,
		SCHLITZ_Y, 0.218,
		0.151, 1.530, DUNKEL)

	# Äußere Deckplatte der Backe.
	_paar_y(k, s,
		-1.590, 1.590,
		0.309, BACKEN_Y,
		0.151, 1.530, EISEN)

	# Querstege im Inneren der beiden Hohlprofile.
	for i: int in 13:
		var x := -1.500 + float(i) * 0.250

		_b(k, Vector3(x, s * 0.2635, 0.8405),
			Vector3(0.048, 0.091, 1.379),
			ZUNDER if i % 3 == 0 else DUNKEL)

	# Massiver Mundblock über die ganze Schlitzbreite.
	_paar_y(k, s,
		-1.590, 1.590,
		SCHLITZ_Y, BACKEN_Y,
		1.530, 1.805, EISEN)

	# Angelaufene, auswechselbare Stahlleiste.
	_paar_y(k, s,
		-1.590, 1.590,
		SCHLITZ_Y, 0.303,
		1.805, 1.863, HITZE)

	# Stumpfe keramische Verschleißlippe.
	_paar_y(k, s,
		-1.590, 1.590,
		SCHLITZ_Y, 0.237,
		1.863, 1.9055, KERAMIK)

	# Schmale sichtbare Stirnkante oberhalb der Lippe.
	_paar_y(k, s,
		-1.570, 1.570,
		0.249, 0.291,
		1.863, 1.881, STAHL)

	# Schweißraupe an der Stufe der beiden Mundprofile.
	_kehlnaht_x(k,
		-1.558, 1.558,
		s * 0.303, 1.805,
		s, 1.0, 0.015)


# ===========================================================================
# 06 — Gestaffelte Wärmetauscher hinter den Lüftergittern
#
# Die hintere Ebene trägt die einzelnen Wärmeblöcke.
# Vor jeder Gruppe sitzen eine Sammelschiene und dunkle Kühlfinger.
# Zwischen den Fingern bleibt der glühende Grund sichtbar.
# ===========================================================================

static func _waermetauscher(k: MeshKit, s: float) -> void:
	# Dunkler Träger, unmittelbar auf dem Maschinenschott.
	_paar_y(k, s,
		-1.590, 1.590,
		BACKEN_Y, BANK_Y,
		0.151, 0.191, GRAPHIT)

	for feld: int in range(FELDER):
		var x := -1.300 + float(feld) * FELD_RASTER

		# Einzelne Wärmetauscherkassette.
		_b(k, Vector3(x, s * 0.585, 0.241),
			Vector3(0.464, 0.418, 0.100),
			ZUNDER if feld % 2 == 0 else HITZE)

		# Rotbraune, zurückgesetzte Wärmefläche.
		_b(k, Vector3(x, s * 0.585, 0.305),
			Vector3(0.434, 0.352, 0.028),
			GLUT_DUNKEL if feld in [1, 2, 3, 4] else SCHLUND)

		# Zwei waagerechte Sammelschienen.
		for sy: float in SEITEN:
			_b(k, Vector3(x, s * 0.585 + sy * 0.145, 0.349),
				Vector3(0.416, 0.043, 0.060), KUPFER)

		# Senkrechte Kühlfinger der zweiten Ebene.
		for j: int in 5:
			var xx := x - 0.168 + float(j) * 0.084

			_b(k, Vector3(xx, s * 0.585, 0.424),
				Vector3(0.034, 0.334, 0.090),
				EISEN if j % 2 == 0 else DUNKEL)

		# Gestaffelte Bereiche mit unterschiedlicher Restglut.
		for j: int in 4:
			var xx := x - 0.126 + float(j) * 0.084

			_b(k, Vector3(xx, s * 0.585, 0.327),
				Vector3(0.029, 0.172, 0.016),
				GLUT_ROT if (j + feld) % 4 == 0 else GLUT_DUNKEL)

	# Dunkle Zwischenebene mit großen Durchblicken.
	for i: int in 7:
		var x := -1.560 + float(i) * FELD_RASTER

		_b(k, Vector3(x, s * 0.585, 0.718),
			Vector3(0.046, 0.480, 1.054),
			DUNKEL if i % 2 == 0 else ZUNDER)

	# Oberer und unterer Rand der tiefen Lüftungskammer.
	for feld: int in range(FELDER):
		var x := -1.300 + float(feld) * FELD_RASTER

		_b(k, Vector3(x, s * 0.365, 0.849),
			Vector3(0.474, 0.040, 0.722), HITZE)

		_b(k, Vector3(x, s * 0.805, 0.849),
			Vector3(0.474, 0.040, 0.722), DUNKEL)


# ===========================================================================
# 07 — Lüfterbänke
#
# Sechs breite Felder pro Seite mit je zehn dünnen, tiefen Lamellen.
# Der Querschnitt besitzt eine zurückgesetzte Stirnkante und
# gerundete Übergänge durch kleine, stumpfe Abschrägungen.
# ===========================================================================

static func _luefterbank(k: MeshKit, s: float) -> void:
	# Hintere Halteschienen der Lamellen.
	_paar_y(k, s,
		-1.590, 1.590,
		BACKEN_Y, 0.377,
		1.245, 1.530, GRAPHIT)

	_paar_y(k, s,
		-1.590, 1.590,
		0.793, BANK_Y,
		1.245, 1.530, DUNKEL)

	# Massive, stumpfe Zwischenstege.
	for i: int in 7:
		var x := -1.560 + float(i) * FELD_RASTER

		_laststeg(k, x, s, i)

	# 120 einzeln trennbare Lüfterlamellen.
	for feld: int in range(FELDER):
		var mitte := -1.300 + float(feld) * FELD_RASTER

		for j: int in range(LAMELLEN):
			var x := mitte + (
				float(j) - float(LAMELLEN - 1) * 0.5
			) * LAMELLEN_RASTER

			_lamelle(k, x, s, feld, j)


static func _lamelle(
	k: MeshKit,
	x: float,
	s: float,
	feld: int,
	nummer: int
) -> void:
	# Die lokale X-Koordinate wird nach der Drehung zu -Z.
	# Lokales Y beschreibt den Abstand von der Schlitzmitte.
	var hinten := 1.265
	var vorn := 1.691

	# Die sechs Felder bilden eine leicht gestaffelte Stirnfläche.
	if feld in [0, 5]:
		vorn -= 0.036
	elif feld in [1, 4]:
		vorn -= 0.016

	# Eine einzelne ersetzte und eine zurückgebogene Lamelle.
	if feld == 4 and nummer == 6 and s > 0.0:
		vorn -= 0.047

	if feld == 1 and nummer == 3 and s < 0.0:
		vorn += 0.019

	var kontur := PackedVector2Array([
		Vector2(-hinten, s * 0.377),
		Vector2(-1.492, s * 0.377),
		Vector2(-vorn + 0.030, s * 0.398),
		Vector2(-vorn, s * 0.428),
		Vector2(-vorn, s * 0.742),
		Vector2(-vorn + 0.030, s * 0.772),
		Vector2(-1.492, s * 0.793),
		Vector2(-hinten, s * 0.793),
	])

	var farbe := DUNKEL

	if nummer % 4 == 0:
		farbe = EISEN
	elif nummer % 4 == 2:
		farbe = GRAPHIT

	if feld == 1 and nummer == 3 and s < 0.0:
		farbe = STAHL

	if feld == 4 and nummer == 6 and s > 0.0:
		farbe = HITZE

	_blech(k, Vector3(x, 0, 0),
		kontur, LAMELLEN_DICKE, farbe,
		Vector3(0, 90, 0))

	# Geschliffene Stirnkante auf ausgewählten Lamellen.
	if nummer % 3 == 0:
		_b(k, Vector3(x, s * 0.585, vorn + 0.004),
			Vector3(0.010, 0.294, 0.008),
			STAHL if nummer != 9 else EISEN)


# ---------------------------------------------------------------------------
# Laststege zwischen den Lüfterfeldern
# ---------------------------------------------------------------------------

static func _laststeg(
	k: MeshKit,
	x: float,
	s: float,
	nummer: int
) -> void:
	# Hinterer Steg zwischen den beiden Lamellenhaltern.
	_b(k, Vector3(x, s * 0.585, 1.3875),
		Vector3(0.060, 0.416, 0.285), EISEN)

	# Stahlstütze zwischen Mundblock und äußerem Lastgurt.
	# Die Stütze besitzt über die gesamte Länge eine stumpfe Stirn.
	var kontur := PackedVector2Array([
		Vector2(-1.530, s * BACKEN_Y),
		Vector2(-1.773, s * BACKEN_Y),
		Vector2(-1.773, s * 0.408),
		Vector2(-1.733, s * 0.460),
		Vector2(-1.733, s * 0.705),
		Vector2(-1.762, s * 0.755),
		Vector2(-1.762, s * BANK_Y),
		Vector2(-1.530, s * BANK_Y),
	])

	var farbe := EISEN

	if nummer == 0 or nummer == 6:
		farbe = BRAUN
	elif nummer == 2 or nummer == 5:
		farbe = ROST

	_blech(k, Vector3(x, 0, 0),
		kontur, 0.060, farbe, Vector3(0, 90, 0))

	# Die beiden äußeren Profile schließen bündig an die Seitenwand an.
	# Die inneren bekommen beidseitige Schweißraupen.
	if nummer > 0 and nummer < 6:
		for sx: float in SEITEN:
			_kehlnaht_z(k,
				x + sx * 0.030,
				s * BACKEN_Y,
				1.548, 1.748,
				sx, s, 0.012)

			_kehlnaht_z(k,
				x + sx * 0.030,
				s * BANK_Y,
				1.548, 1.738,
				sx, -s, 0.012)

	# Heller, blank geschliffener Steg zwischen den dunklen Lamellen.
	_b(k, Vector3(x, s * 0.5825, 1.739),
		Vector3(0.046, 0.205, 0.012), STAHL)


# ===========================================================================
# 08 — Hitzeschutz und Maschinenverkleidung
# ===========================================================================

static func _dachhaut(k: MeshKit, s: float) -> void:
	# Sechs einzelne, leicht unterschiedlich alte Schutzfelder.
	for i: int in 6:
		var x := -1.300 + float(i) * FELD_RASTER
		var farbe := BRAUN

		if s > 0.0:
			farbe = LACK if i in [1, 2, 4] else BRAUN
		elif i in [0, 3]:
			farbe = GRUND

		_b(k, Vector3(x, s * 1.097, 0.947),
			Vector3(0.504, 0.014, 1.130), farbe)

		# Freiliegende Längsprofile der Hitzeschilde.
		for sx: float in SEITEN:
			_b(k, Vector3(x + sx * 0.175, s * 1.119, 0.947),
				Vector3(0.038, 0.030, 1.070),
				ROST if i == 3 else EISEN)

		# Keramische Wärmeschutzplatten über dem heißen Kanal.
		for j: int in 3:
			var z := 0.591 + float(j) * 0.356

			_b(k, Vector3(x, s * 1.111, z),
				Vector3(0.272, 0.014, 0.337),
				KERAMIK if (i + j) % 3 else ASCHE)

	# Querliegende Abschlussleiste über der schweren Stirnplatte.
	_paar_y(k, s,
		-1.565, 1.565,
		1.090, 1.138,
		1.565, 1.699,
		BRAUN if s < 0.0 else LACK)

	# Vier sichtbare Klemmbügel auf der Abschlussleiste.
	for x: float in [-1.300, -0.520, 0.520, 1.300]:
		_b(k, Vector3(x, s * 1.151, 1.632),
			Vector3(0.108, 0.026, 0.103), STAHL)

		_schraube(k,
			Vector3(x, s * 1.164, 1.632),
			Vector3.UP * s, 0.018, DUNKEL)


# ===========================================================================
# 09 — Seitliche Kühlung
#
# Zwei eigenständige Hohlrohre je Seite mit sichtbaren Stirnringen.
# Die Halter sitzen zwischen den Rippen des seitlichen Lastprofils.
# ===========================================================================

static func _seitenkuehlung(k: MeshKit) -> void:
	for s: float in SEITEN:
		for i: int in 2:
			var z := 0.628 + float(i) * 0.630
			var x := s * 1.943

			# Anschlusskästen oberhalb und unterhalb der Rohre.
			for sy: float in SEITEN:
				_b(k, Vector3(s * 1.8795, sy * 1.037, z),
					Vector3(0.169, 0.106, 0.142),
					GRUND if i == 1 else BRAUN)

			# Hohlrohr zwischen den beiden Anschlusskästen.
			_hohlrohr_y(k, Vector3(x, 0, z),
				0.030, 0.020, 1.968, KUPFER, 10)

			# Die beiden Schellen bestehen aus getrennten Hohlringen.
			# Innenradius und Segmentierung folgen dem Rohrmantel.
			for sy: float in SEITEN:
				_hohlrohr_y(k,
					Vector3(x, sy * 0.713, z),
					0.043, 0.030, 0.065, EISEN, 10)

		# Seitliche Wartungsplatte auf dem äußeren Steg.
		_b(k, Vector3(s * 1.793, 0, 0.9465),
			Vector3(0.014, 0.812, 0.233), LACK)

		# Fünf aufgesetzte Kühlleisten.
		for j: int in 5:
			var y := -0.304 + float(j) * 0.152

			_b(k, Vector3(s * 1.823, y, 0.9465),
				Vector3(0.046, 0.035, 0.195), EISEN)


# ===========================================================================
# 10 — Reparaturen und Gebrauchsspuren
# ===========================================================================

static func _verschleiss(k: MeshKit) -> void:
	# Ausgetauschtes Stück der oberen Wärmeschutzplatte.
	# Der Flicken liegt auf einer einzelnen Keramikkassette.
	var flicken := PackedVector2Array([
		Vector2(-0.109, -0.119),
		Vector2(0.083, -0.119),
		Vector2(0.109, -0.085),
		Vector2(0.109, 0.115),
		Vector2(-0.084, 0.115),
		Vector2(-0.109, 0.086),
	])

	_blech(k, Vector3(-0.780, 1.124, 1.303),
		flicken, 0.012, GRUND, Vector3(90, 0, 0))

	for x: float in [-0.846, -0.714]:
		_schraube(k,
			Vector3(x, 1.130, 1.303),
			Vector3.UP, 0.017, STAHL)

	# Kleine Messingplakette auf dem oberen Lastgurt.
	_b(k, Vector3(0.125, 0.960, 1.855),
		Vector3(0.161, 0.073, 0.012), MESSING)

	# Eingesetzte dunkle Kennzeichnungsstreifen.
	_b(k, Vector3(0.125, 0.973, 1.864),
		Vector3(0.119, 0.009, 0.006), DUNKEL)

	_b(k, Vector3(0.105, 0.949, 1.864),
		Vector3(0.079, 0.008, 0.006), DUNKEL)

	# Kleine blank gescheuerte Stellen am unteren Mundprofil.
	for i: int in 5:
		var x := -1.175 + float(i) * 0.535
		var w := 0.084 + float(i % 3) * 0.037

		_b(k, Vector3(x, -0.270, 1.883),
			Vector3(w, 0.009, 0.004), ALU)

	# Rostige Ersatzlasche neben der linken Schraubenreihe.
	_b(k, Vector3(-1.755, 0.5025, 1.7255),
		Vector3(0.182, 0.169, 0.014), GRUND)

	for x: float in [-1.808, -1.702]:
		_schraube(k,
			Vector3(x, 0.5025, 1.7325),
			Vector3.BACK, 0.019, STAHL)

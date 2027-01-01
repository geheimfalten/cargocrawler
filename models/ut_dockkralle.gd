extends RefCounted

## ANSELM FREY — HANGARKRAN UND DOCKINGKRALLE
##
## Eine ausfahrbare Schwerlastklemme über dem Hangartor.
## Zwei parallele Deckenführungen tragen die querliegende Traverse.
## Die linke Backe ist fest, die rechte fährt auf der Querführung.
## Beide Backen besitzen einen eigenen drehbaren Anschluss.
##
## Koordinaten in Metern.
## +Y oben, -Z aus dem Hangar heraus, X quer zur Einflugrichtung.
##
## Einbauhierarchie in neutraler Stellung
##
## Schiene
##   Traverse                 ( 0.00, -0.60,  0.00)
##     Gelenk links           (-6.80, -1.20, -0.25)
##       Backe fest           ( 0.00, -0.48,  0.00)
##     Gelenk rechts          ( 6.80, -1.20,  0.25)
##       Backe beweglich      ( 0.00, -0.48,  0.00)
##
## Die Gelenkverschiebung erfolgt im lokalen System der Traverse.
## Die Backen werden gemeinsam mit ihrem jeweiligen Gelenk versetzt.
##
## Lichte Öffnung bei parallelen Backen
##   vollständig geöffnet     12.00 m
##   rechte Gelenkachse        6.80 m
##   geschlossene Stellung    -5.20 m
##   nutzbarer Querhub        12.00 m
##
## Die Kontaktflächen der Beläge liegen jeweils 0.80 m
## von der lokalen Gelenkachse entfernt.
##
## Die Bewegungssteuerung, Halterungen, Kollisionsabfragen und
## beweglichen Versorgungsleitungen gehören in den Schiffsplan
## beziehungsweise in die Spiellogik.
##
## Alle Modellteile verwenden ausschließlich MeshKit.
## Keine externen Modelle, beweglichen Nodes oder Lichtknoten.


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

const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const NAHT := Color("777b78")
const GUMMI := Color("252a2c")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")

const CREME := Color("ded6b9")
const WARNLICHT := Color("ffac35")
const FREIGABE := Color("76e6b6")
const ARBEITSLICHT := Color("e0efff")

const SEITEN := [-1.0, 1.0]
const BUDGET := 9000


# ===========================================================================
# Einbaumaße
# ===========================================================================

const SCHIENE_X := 2.00
const SCHIENE_HALB := 6.50
const SCHIENE_UNTEN := -0.60

const TRAVERSE_HALB := 7.72
const TRAVERSE_UNTEN := -1.20
const TRAVERSE_Z_MIN := -5.00
const TRAVERSE_Z_MAX := 5.00

const GELENK_HOEHE := 0.48
const GELENK_FEST_X := -6.80
const GELENK_OFFEN_X := 6.80
const GELENK_ZU_X := -5.20
const GELENK_VERSATZ_Z := 0.25

const BACKE_HOEHE := 5.40
const BELAG_X := 0.80
const OEFFNUNG_MAX := 12.00


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_kralle_schiene",
		"ut_kralle_traverse",
		"ut_kralle_backe_fest",
		"ut_kralle_backe_beweglich",
		"ut_kralle_gelenk",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"ut_kralle_schiene":
			_schiene(k)

		"ut_kralle_traverse":
			_traverse(k)

		"ut_kralle_backe_fest":
			_backe(k, 1.0, false)

		"ut_kralle_backe_beweglich":
			_backe(k, -1.0, true)

		"ut_kralle_gelenk":
			_gelenk(k)

		_:
			push_error("Unbekanntes Krallenteil: " + id)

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
		k.mat(c, 0.10, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.80, 0.40)
	elif c in [GUMMI, SCHWARZ]:
		k.mat(c, 0.05, 0.78)
	elif c == WARNLICHT:
		k.mat(c, 0.08, 0.24, 0.78)
	elif c == FREIGABE:
		k.mat(c, 0.08, 0.22, 0.72)
	elif c == ARBEITSLICHT:
		k.mat(c, 0.08, 0.20, 0.90)
	else:
		k.mat(c, 0.08, 0.72)


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase: float = 0.0
) -> void:
	_stoff(k, c)
	k.push(p)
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
	fase: float = 0.0
) -> void:
	var a := Vector3(x0, y0, z0)
	var b := Vector3(x1, y1, z1)

	_b(k, (a + b) * 0.5, b - a, c, fase)


## Gespiegelter Quader in lokalen Backenkoordinaten.
## Positives U zeigt immer zur gegriffenen Schiffshülle.
static func _u_block(
	k: MeshKit,
	s: float,
	u0: float,
	u1: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	fase: float = 0.0
) -> void:
	_block(k,
		minf(s * u0, s * u1),
		maxf(s * u0, s * u1),
		y0, y1, z0, z1, c, fase)


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 12,
	fase: float = 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


## Geschlossener Sechskantkopf auf einer ebenen Oberfläche.
static func _schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r: float = 0.035,
	c: Color = STAHL
) -> void:
	var h := r * 0.72
	var n := normal.normalized()

	_rad(k, p + n * (h * 0.5), n, r, h, c, 6)


## Geschlossener Ring mit Innen- und Außenmantel.
## Die lokale Drehachse liegt auf Y.
static func _ring_y(
	k: MeshKit,
	p: Vector3,
	aussen: float,
	innen: float,
	h: float,
	c: Color,
	n: int = 24
) -> void:
	_stoff(k, c)
	k.push(p)

	k.lathe(PackedVector2Array([
		Vector2(aussen, -h * 0.5),
		Vector2(aussen, h * 0.5),
		Vector2(innen, h * 0.5),
		Vector2(innen, -h * 0.5),
		Vector2(aussen, -h * 0.5),
	]), n, 28.0)

	k.pop()


## Geschlossener prismatischer Körper aus einer XY-Kontur.
static func _blech(
	k: MeshKit,
	poly: PackedVector2Array,
	z0: float,
	z1: float,
	c: Color
) -> void:
	_stoff(k, c)
	k.push(Vector3(0, 0, (z0 + z1) * 0.5))
	k.extrude(poly, z1 - z0, 0.0)
	k.pop()


## Gespiegelte XY-Kontur einer Greifbacke.
static func _backenprofil(
	k: MeshKit,
	s: float,
	poly: PackedVector2Array,
	z0: float,
	z1: float,
	c: Color
) -> void:
	var umriss := PackedVector2Array()

	for p: Vector2 in poly:
		umriss.push_back(Vector2(s * p.x, p.y))

	_blech(k, umriss, z0, z1, c)


## Dreieckige Kehlnaht entlang der Z-Achse.
## Der Querschnitt liegt vollständig im freien Innenwinkel.
static func _naht_z(
	k: MeshKit,
	x: float,
	y: float,
	z0: float,
	z1: float,
	sx: float,
	sy: float,
	r: float = 0.018
) -> void:
	_blech(k, PackedVector2Array([
		Vector2(x, y),
		Vector2(x + sx * r, y),
		Vector2(x, y + sy * r),
	]), z0, z1, NAHT)


## Warnfeld aus geschlossenen, voneinander getrennten Farbsegmenten.
## Montage auf einer zum Betrachter gerichteten Fläche bei -Z.
static func _warnfeld(
	k: MeshKit,
	x: float,
	y: float,
	z: float,
	breite: float,
	hoehe: float,
	anzahl: int
) -> void:
	var schritt := breite / float(anzahl)

	for i: int in anzahl:
		var xx := x - breite * 0.5 + (float(i) + 0.5) * schritt

		_b(k, Vector3(xx, y, z - 0.012),
			Vector3(schritt, hoehe, 0.024),
			GELB if i % 2 == 0 else SCHWARZ)


## Rechteckige Arbeitsleuchte mit eigenem Gehäuse.
## Die Rückseite des Gehäuses liegt auf der Montagefläche.
static func _leuchte(
	k: MeshKit,
	x: float,
	y: float,
	z: float,
	breite: float,
	hoehe: float,
	c: Color
) -> void:
	_b(k, Vector3(x, y, z - 0.036),
		Vector3(breite, hoehe, 0.072), DUNKEL, 0.009)

	_b(k, Vector3(x, y, z - 0.084),
		Vector3(breite - 0.046, hoehe - 0.036, 0.024),
		c, 0.004)


# ===========================================================================
# 01 — FESTE HANGARSCHIENE
#
# Ursprung in der Mitte der oberen Montageebene.
# Zwei geschweißte Doppel-T-Führungen mit Querverbänden.
# Untere Laufebene bei Y = -0.60 m.
# ===========================================================================

static func _schiene(k: MeshKit) -> void:
	for s: float in SEITEN:
		var x := s * SCHIENE_X

		# Durchgehender Anschlussflansch am Hangardach.
		_block(k,
			x - 0.42, x + 0.42,
			-0.09, 0.0,
			-SCHIENE_HALB, SCHIENE_HALB,
			BRAUN, 0.012)

		# Tragender Mittelsteg.
		_block(k,
			x - 0.075, x + 0.075,
			-0.46, -0.09,
			-SCHIENE_HALB, SCHIENE_HALB,
			ROST)

		# Unterer Flansch.
		_block(k,
			x - 0.34, x + 0.34,
			-0.54, -0.46,
			-SCHIENE_HALB, SCHIENE_HALB,
			EISEN)

		# Zwei blanke Laufflächen je Schiene.
		for t: float in SEITEN:
			var xx := x + t * 0.19

			_b(k, Vector3(xx, -0.57, 0),
				Vector3(0.18, 0.06, 13.0), STAHL)

		# Aussteifungen beidseits des senkrechten Steges.
		for i: int in 9:
			var z := -6.0 + float(i) * 1.50

			for t: float in SEITEN:
				_b(k, Vector3(x + t * 0.19, -0.275, z),
					Vector3(0.23, 0.37, 0.064),
					LACK if i % 4 == 0 else EISEN)

		# Befestigungsköpfe unter dem äußeren Dachflansch.
		for i: int in 12:
			var z := -6.05 + float(i) * 1.10

			_schraube(k,
				Vector3(x + s * 0.355, -0.09, z),
				Vector3.DOWN, 0.034)

		# Bremsanschläge dicht vor den Schienenenden.
		# Der freie Laufbereich der Traverse endet bei +/-5 m.
		for sz: float in SEITEN:
			_b(k, Vector3(x, -0.70, sz * 6.31),
				Vector3(0.60, 0.20, 0.28), GRUND, 0.012)

			_b(k, Vector3(x, -0.70, sz * 6.125),
				Vector3(0.52, 0.16, 0.09), GUMMI)

	# Querverbände verbinden beide oberen Träger.
	# Ihre Stirnseiten enden an den inneren Stegflächen.
	for i: int in 5:
		var z := -5.25 + float(i) * 2.625

		_block(k,
			-1.925, 1.925,
			-0.295, -0.155,
			z - 0.12, z + 0.12,
			DUNKEL)

		_block(k,
			-1.925, 1.925,
			-0.155, -0.09,
			z - 0.17, z + 0.17,
			EISEN)

	# Mittige, geschlossene Anschlussplatte des vorderen Querverbands.
	_block(k,
		-0.46, 0.46,
		-0.39, -0.295,
		-5.36, -5.14,
		LACK, 0.008)

	_leuchte(k, 0.0, -0.3425, -5.36,
		0.62, 0.080, WARNLICHT)


# ===========================================================================
# 02 — AUSFAHRBARE TRAVERSE
#
# Ursprung auf der oberen Kontaktfläche der vier Gleitschuhe.
# Die beiden Schienenachsen liegen bei X = +/-2.00 m.
# Unterhalb des offenen Kastenfachwerks läuft die Querführung.
# ===========================================================================

static func _traverse(k: MeshKit) -> void:
	_laufwagen(k)
	_quertraeger(k)
	_querfuehrung(k)
	_traversenenden(k)


static func _laufwagen(k: MeshKit) -> void:
	for s: float in SEITEN:
		var x := s * SCHIENE_X

		# Zwei getrennte Laufwagen auf jeder Deckenschiene.
		for sz: float in SEITEN:
			var z := sz * 0.65

			for t: float in SEITEN:
				_b(k, Vector3(x + t * 0.19, -0.035, z),
					Vector3(0.16, 0.07, 0.54), DUNKEL)

			_b(k, Vector3(x, -0.125, z),
				Vector3(0.72, 0.11, 0.68), LACK, 0.012)

			# Seitlich sichtbare Lagerdeckel.
			for t: float in SEITEN:
				_rad(k,
					Vector3(x + t * 0.385, -0.125, z),
					Vector3.RIGHT, 0.046, 0.05, STAHL, 10)

		# Gemeinsame Sattelplatte über der Traverse.
		_b(k, Vector3(x, -0.225, 0),
			Vector3(0.88, 0.09, 2.00), EISEN, 0.012)


static func _quertraeger(k: MeshKit) -> void:
	# Durchgehende obere und untere Gurtplatte.
	_block(k,
		-TRAVERSE_HALB, TRAVERSE_HALB,
		-0.39, -0.27,
		-1.00, 1.00,
		BRAUN, 0.012)

	_block(k,
		-TRAVERSE_HALB, TRAVERSE_HALB,
		-1.02, -0.90,
		-1.00, 1.00,
		EISEN, 0.012)

	# Zwei lange Stege lassen einen freien Tunnel in der Mitte.
	for sz: float in SEITEN:
		_b(k, Vector3(0, -0.645, sz * 0.68),
			Vector3(15.44, 0.51, 0.09), ROST)

	# Querliegende Schotten zwischen den beiden Stegen.
	for i: int in 13:
		var x := -7.20 + float(i) * 1.20

		_b(k, Vector3(x, -0.645, 0),
			Vector3(0.085, 0.51, 1.27),
			EISEN if i % 3 != 0 else GRUND)

	# Außenseitige Rippen mit geschweißten Füßen.
	for i: int in 13:
		var x := -7.20 + float(i) * 1.20

		for sz: float in SEITEN:
			_b(k, Vector3(x, -0.645, sz * 0.845),
				Vector3(0.105, 0.51, 0.24),
				LACK if i % 3 == 0 else BRAUN)

			var z0 := minf(sz * 0.75, sz * 0.94)
			var z1 := maxf(sz * 0.75, sz * 0.94)

			for sx: float in SEITEN:
				_naht_z(k,
					x + sx * 0.0525, -0.90,
					z0, z1, sx, 1.0, 0.016)

	# Große, ruhige Verkleidungsfelder vor ausgewählten Kammern.
	for i: int in 6:
		var x := -6.60 + float(i) * 2.40

		_b(k, Vector3(x, -0.645, -0.745),
			Vector3(1.02, 0.43, 0.04),
			LACK if i in [0, 2, 5] else GRUND,
			0.008)

		for sx: float in SEITEN:
			for sy: float in SEITEN:
				_schraube(k,
					Vector3(
						x + sx * 0.43,
						-0.645 + sy * 0.15,
						-0.765
					),
					Vector3.FORWARD, 0.026)

	# Drei große Arbeitsleuchten am vorderen Untergurt.
	for x: float in [-5.40, 0.0, 5.40]:
		_leuchte(k, x, -0.96, -1.00,
			0.58, 0.105, ARBEITSLICHT)


static func _querfuehrung(k: MeshKit) -> void:
	# Tragende Sohle des Querwagens.
	_block(k,
		-7.60, 7.60,
		-1.11, -1.02,
		-0.94, 0.94,
		DUNKEL)

	# Drei durchgehende Gleitbahnen.
	# Alle Unterseiten liegen exakt auf Y = -1.20 m.
	for z: float in [-0.60, 0.0, 0.60]:
		_b(k, Vector3(0, -1.155, z),
			Vector3(15.10, 0.09, 0.32), STAHL)

	# Kleine Endanschläge außerhalb des Gelenkweges.
	for s: float in SEITEN:
		_b(k, Vector3(s * 7.63, -1.115, 0),
			Vector3(0.06, 0.19, 1.72), ROST)

	# Warnmarkierung auf der Front des oberen Gurtes.
	for x: float in [-6.65, 6.65]:
		_warnfeld(k, x, -0.33, -1.00,
			1.60, 0.085, 8)


static func _traversenenden(k: MeshKit) -> void:
	# Stumpfe Endkappen an beiden Stirnseiten des Querträgers.
	for s: float in SEITEN:
		_b(k, Vector3(s * 7.775, -0.645, 0),
			Vector3(0.11, 0.75, 1.96), LACK, 0.014)

		for sy: float in SEITEN:
			for z: float in [-0.75, 0.0, 0.75]:
				_schraube(k,
					Vector3(s * 7.83, -0.645 + sy * 0.27, z),
					Vector3.RIGHT * s, 0.045)

		# Signalgeber an den beiden äußersten Ecken.
		_leuchte(k, s * 7.775, -0.64, -0.98,
			0.085, 0.30, WARNLICHT)


# ===========================================================================
# 03 — GEMEINSAMES DREHGELENK
#
# Je eine Instanz unter der festen und der beweglichen Aufnahme.
# Ursprung Mitte der oberen Gleitplatte.
# Drehachse Y, untere Anschlussfläche bei Y = -0.48 m.
#
# Die oberen Gleitschuhe folgen den drei Bahnen der Traverse.
# Der untere Drehteller nimmt die jeweilige Backe auf.
# ===========================================================================

static func _gelenk(k: MeshKit) -> void:
	# Breite Gleitplatte mit durchgehend ebener Oberseite.
	_b(k, Vector3(0, -0.055, 0),
		Vector3(1.42, 0.11, 1.32), DUNKEL, 0.012)

	# Querwagen mit abgeschrägten Ecken.
	var wagen := PackedVector2Array([
		Vector2(-0.69, -0.11),
		Vector2(0.69, -0.11),
		Vector2(0.69, -0.18),
		Vector2(0.57, -0.25),
		Vector2(-0.57, -0.25),
		Vector2(-0.69, -0.18),
	])

	_blech(k, wagen, -0.60, 0.60, LACK)

	# Getrennte innere und äußere Lagerteile.
	# Der Kern und die Außenhülse sitzen in radialem Abstand.
	_rad(k, Vector3(0, -0.325, 0),
		Vector3.UP, 0.325, 0.15, EISEN, 24)

	_ring_y(k, Vector3(0, -0.325, 0),
		0.54, 0.36, 0.15, STAHL, 24)

	# Geschlossener unterer Drehteller.
	_rad(k, Vector3(0, -0.44, 0),
		Vector3.UP, 0.58, 0.08, BRAUN, 24, 0.008)

	# Seitliche Lagerdeckel am Wagen.
	for s: float in SEITEN:
		_rad(k, Vector3(0, -0.18, s * 0.625),
			Vector3.BACK, 0.060, 0.05, DUNKEL, 12)

		_rad(k, Vector3(0, -0.18, s * 0.665),
			Vector3.BACK, 0.036, 0.03, MESSING, 8)

		for x: float in [-0.46, 0.46]:
			_schraube(k,
				Vector3(x, -0.18, s * 0.60),
				Vector3.BACK * s, 0.032)

	# Zwei kleine Zustandsanzeigen auf der Vorderseite.
	_leuchte(k, -0.26, -0.18, -0.60,
		0.20, 0.09, FREIGABE)

	_leuchte(k, 0.26, -0.18, -0.60,
		0.20, 0.09, WARNLICHT)


# ===========================================================================
# 04 UND 05 — GREIFBACKEN
#
# Beide Modelle verwenden dieselbe lokale Höhenaufteilung.
# Die feste Backe greift nach +X, die bewegliche nach -X.
#
# U bezeichnet die lokale Richtung zum Schiff.
# Die äußerste Kontaktfläche liegt bei U = 0.80 m.
# Die unteren Enden sind stumpf und ohne hervorstehende Fangspitzen.
# ===========================================================================

static func _backe(
	k: MeshKit,
	s: float,
	beweglich: bool
) -> void:
	_backenkopf(k, s, beweglich)
	_backentraeger(k, s, beweglich)
	_druckplatte(k, s)
	_gummibelaege(k, s)
	_backenantrieb(k, s, beweglich)
	_backenwarnung(k, s, beweglich)


# ---------------------------------------------------------------------------
# Anschlusskopf und Schulter
# ---------------------------------------------------------------------------

static func _backenkopf(
	k: MeshKit,
	s: float,
	beweglich: bool
) -> void:
	# Obere Anschlussplatte unter dem Drehteller.
	# Die Oberseite bleibt frei von Schraubenköpfen.
	_b(k, Vector3(0, -0.07, 0),
		Vector3(1.22, 0.14, 1.40), EISEN, 0.012)

	# Breite, nach außen abgestützte Schulter.
	var schulter := PackedVector2Array([
		Vector2(-0.56, -0.14),
		Vector2(0.54, -0.14),
		Vector2(0.54, -0.40),
		Vector2(0.46, -0.54),
		Vector2(0.46, -0.72),
		Vector2(-0.42, -0.72),
		Vector2(-0.60, -0.51),
		Vector2(-0.60, -0.28),
	])

	_backenprofil(k, s, schulter, -0.64, 0.64,
		LACK if beweglich else BRAUN)

	# Stirnseitige Anschlussdeckel.
	for sz: float in SEITEN:
		_rad(k, Vector3(s * -0.04, -0.415, sz * 0.685),
			Vector3.BACK, 0.205, 0.09, DUNKEL, 16)

		_rad(k, Vector3(s * -0.04, -0.415, sz * 0.755),
			Vector3.BACK, 0.155, 0.05, STAHL, 16, 0.004)

		for i: int in 6:
			var a := TAU * float(i) / 6.0
			var x := s * -0.04 + cos(a) * 0.113
			var y := -0.415 + sin(a) * 0.113

			_schraube(k, Vector3(x, y, sz * 0.78),
				Vector3.BACK * sz, 0.022, EISEN)


# ---------------------------------------------------------------------------
# Offener, geschweißter Rückenträger
# ---------------------------------------------------------------------------

static func _backentraeger(
	k: MeshKit,
	s: float,
	beweglich: bool
) -> void:
	# Innerer, durchgehender Laststeg.
	_u_block(k, s,
		0.30, 0.46,
		-5.10, -0.72,
		-0.64, 0.64,
		EISEN)

	# Äußerer Rücken mit einem eingezogenen unteren Ende.
	var ruecken := PackedVector2Array([
		Vector2(-0.42, -0.72),
		Vector2(-0.24, -0.72),
		Vector2(-0.24, -4.65),
		Vector2(-0.11, -5.10),
		Vector2(-0.29, -5.10),
		Vector2(-0.42, -4.69),
	])

	_backenprofil(k, s, ruecken, -0.64, 0.64,
		ROST if beweglich else GRUND)

	# Längsstege auf Vorder- und Rückseite.
	# Sie enden vor der Verjüngung des unteren Rückens.
	for sz: float in SEITEN:
		_b(k, Vector3(s * 0.03, -2.685, sz * 0.545),
			Vector3(0.54, 3.93, 0.13),
			LACK if beweglich else BRAUN)

	# Querschotten innerhalb des offenen Kastenprofils.
	for i: int in 6:
		var y := -0.91 - float(i) * 0.70

		_u_block(k, s,
			-0.24, 0.30,
			y - 0.045, y + 0.045,
			-0.48, 0.48,
			EISEN)

	# Geschlossener Fuß zwischen den unteren Profilenden.
	var fuss := PackedVector2Array([
		Vector2(-0.24, -4.65),
		Vector2(0.30, -4.65),
		Vector2(0.30, -5.10),
		Vector2(-0.11, -5.10),
	])

	_backenprofil(k, s, fuss, -0.61, 0.61, DUNKEL)

	# Massive untere Abschlusskappe.
	var kappe := PackedVector2Array([
		Vector2(-0.29, -5.10),
		Vector2(0.46, -5.10),
		Vector2(0.46, -5.28),
		Vector2(0.34, -BACKE_HOEHE),
		Vector2(-0.10, -BACKE_HOEHE),
		Vector2(-0.29, -5.24),
	])

	_backenprofil(k, s, kappe, -0.64, 0.64, LACK)

	# Vier aufgesetzte Schutzplatten über den tragenden Längsstegen.
	for sz: float in SEITEN:
		for i: int in 4:
			var y := -1.22 - float(i) * 0.94

			_b(k, Vector3(s * 0.03, y, sz * 0.635),
				Vector3(0.46, 0.80, 0.05),
				OCKER if beweglich else ROST, 0.008)

			for sy: float in SEITEN:
				_schraube(k,
					Vector3(s * 0.03, y + sy * 0.31, sz * 0.66),
					Vector3.BACK * sz, 0.033)


# ---------------------------------------------------------------------------
# Stahlsohle und austauschbare Druckschuhe
# ---------------------------------------------------------------------------

static func _druckplatte(k: MeshKit, s: float) -> void:
	# Grundplatte mit einer durchgehenden, ebenen Rückseite.
	_u_block(k, s,
		0.46, 0.55,
		-5.08, -0.74,
		-0.75, 0.75,
		STAHL, 0.009)

	# Fünf voneinander abgesetzte Stahlkassetten.
	for i: int in 5:
		var y := -1.19 - float(i) * 0.86

		_u_block(k, s,
			0.55, 0.64,
			y - 0.39, y + 0.39,
			-0.72, 0.72,
			DUNKEL, 0.008)

		# Kleine seitliche Halteschuhe.
		for sz: float in SEITEN:
			_b(k, Vector3(s * 0.595, y, sz * 0.755),
				Vector3(0.075, 0.56, 0.07),
				LACK, 0.006)

			for sy: float in SEITEN:
				_schraube(k,
					Vector3(s * 0.595, y + sy * 0.19, sz * 0.79),
					Vector3.BACK * sz, 0.024)


static func _gummibelaege(k: MeshKit, s: float) -> void:
	# Jede Kassette trägt drei breite Gummiblöcke.
	# Die Zwischenräume sind echte, durchgehende Profilrillen.
	for i: int in 5:
		var y := -1.19 - float(i) * 0.86

		for j: int in 3:
			var z := float(j - 1) * 0.46

			_u_block(k, s,
				0.64, BELAG_X,
				y - 0.355, y + 0.355,
				z - 0.205, z + 0.205,
				GUMMI, 0.024)


# ---------------------------------------------------------------------------
# Geschützte Spannmechanik am Außenrücken
# ---------------------------------------------------------------------------

static func _backenantrieb(
	k: MeshKit,
	s: float,
	beweglich: bool
) -> void:
	# Zwei getrennte Lagerbrücken tragen die Spannwelle.
	for y: float in [-1.04, -4.20]:
		_u_block(k, s,
			-0.78, -0.42,
			y - 0.13, y + 0.13,
			-0.37, 0.37,
			BRAUN, 0.012)

	# Zwei parallele Spannaggregate.
	for sz: float in SEITEN:
		var x := s * -0.61
		var z := sz * 0.205

		# Oberer Anschlussflansch.
		_rad(k, Vector3(x, -1.22, z),
			Vector3.UP, 0.139, 0.10, STAHL, 12)

		# Hohles Zylindergehäuse.
		_ring_y(k, Vector3(x, -2.145, z),
			0.116, 0.076, 1.75,
			LACK if beweglich else ROST, 16)

		# Verschlusskopf mit axialer Bohrung.
		_ring_y(k, Vector3(x, -3.08, z),
			0.132, 0.076, 0.12, EISEN, 16)

		# Sichtbarer massiver Druckstempel.
		# Er beginnt bündig an der Stirnfläche des Verschlusskopfes.
		_rad(k, Vector3(x, -3.555, z),
			Vector3.UP, 0.085, 0.83, ALU, 16)

		# Unterer Druckfuß.
		_rad(k, Vector3(x, -4.02, z),
			Vector3.UP, 0.125, 0.10, STAHL, 12)

	# Die bewegliche Backe besitzt einen größeren Stellkasten.
	if beweglich:
		_u_block(k, s,
			-0.94, -0.78,
			-1.16, -0.92,
			-0.33, 0.33,
			LACK, 0.012)

		_u_block(k, s,
			-0.97, -0.94,
			-1.12, -0.96,
			-0.26, 0.26,
			DUNKEL, 0.005)

		for sz: float in SEITEN:
			_rad(k,
				Vector3(s * -0.985, -1.04, sz * 0.16),
				Vector3.RIGHT, 0.042, 0.03,
				FREIGABE if sz > 0.0 else WARNLICHT, 10)

	else:
		# Mechanischer Feststeller der unbeweglichen Aufnahme.
		_u_block(k, s,
			-0.87, -0.78,
			-1.15, -0.93,
			-0.30, 0.30,
			EISEN, 0.008)

		for sz: float in SEITEN:
			_schraube(k,
				Vector3(s * -0.87, -1.04, sz * 0.18),
				Vector3.RIGHT * -s, 0.052)


# ---------------------------------------------------------------------------
# Kennzeichnung und Beleuchtung
# ---------------------------------------------------------------------------

static func _backenwarnung(
	k: MeshKit,
	s: float,
	beweglich: bool
) -> void:
	# Warnblöcke auf den vier vorderen Verkleidungsfeldern.
	# Die Schraubenreihen bleiben frei.
	for i: int in 4:
		var y := -1.22 - float(i) * 0.94

		_warnfeld(k, s * 0.03, y, -0.66,
			0.37, 0.32, 4)

	# Die Leuchten sitzen auf der Stirnseite der unteren Abschlusskappe.
	_leuchte(k, s * 0.075, -5.205, -0.64,
		0.38, 0.115,
		WARNLICHT if beweglich else FREIGABE)

	# Gelbe Stirnmarkierung auf der Rückseite des Abschlusses.
	_b(k, Vector3(s * 0.075, -5.205, 0.652),
		Vector3(0.40, 0.11, 0.024), GELB, 0.004)

extends RefCounted

## SPIELZEUG-SCHIFFE
##
## Zwei eigenständige Miniaturen aus der Spielzeugwerkstatt.
## Massive, durchgefärbte Spielzeugkörper mit geschlossenen Konturen.
##
## 01  GA-Arbeitsboot    Kleiner orangefarbener Hafenarbeiter
## 02  Modellschiff      Klassischer zweifarbiger Küstendampfer
##
## Konstruktionsmaße intern in Millimetern.
## Ausgabe in Metern, Gesamtlänge jeweils 300 mm.
## Ursprung Mitte Unterkante, Bug -Z, Oberseite +Y.
##
## Die Einzelkörper treffen sich an gemeinsamen Kontaktflächen.
## Sämtliche Aufbauten gehören zur festen Spielzeuggeometrie.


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
const GUMMI := Color("252a2c")
const MESSING := Color("b58e50")

const CREME := Color("ded6b9")
const HOLZ := Color("986b43")
const HOLZHELL := Color("b58a57")
const GLAS := Color("48656a")
const BILD := Color("122124")
const BLAU := Color("42677d")

const EMAIL := Color("eee9d9")
const MARINE := Color("264760")
const KIRSCHE := Color("b83e35")
const TUERKIS := Color("467e84")
const HONIG := Color("d6a354")
const SIGNAL := Color("efa331")
const FENSTER := Color("315369")
const PORZELLAN := Color("f5f0df")

const SEITEN := [-1.0, 1.0]
const MM := 0.001
const BUDGET := 2500


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_zeug_gaboot",
		"ut_zeug_modellschiff",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * MM)

	match id:
		"ut_zeug_gaboot":
			_gaboot(k)
		"ut_zeug_modellschiff":
			_modellschiff(k)
		_:
			push_error("Unbekanntes Spielzeug: " + id)

	k.pop()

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
	elif c in [STAHL, ALU, EISEN, DUNKEL, MESSING]:
		k.mat(c, 0.80, 0.40)
	elif c in [GUMMI, SCHWARZ]:
		k.mat(c, 0.05, 0.78)
	elif c in [GLAS, BILD, FENSTER]:
		k.mat(c, 0.22, 0.17)
	elif c in [EMAIL, PORZELLAN, MARINE, KIRSCHE, TUERKIS]:
		k.mat(c, 0.12, 0.36)
	elif c in [HOLZ, HOLZHELL, HONIG]:
		k.mat(c, 0.04, 0.62)
	elif c == SIGNAL:
		k.mat(c, 0.08, 0.28)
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


## Quader zwischen sechs festgelegten Grenzflächen.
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


## Waagerechter Grundriss mit Punkten in der Reihenfolge (X, Z).
static func _deck(
	k: MeshKit,
	poly: PackedVector2Array,
	y0: float,
	y1: float,
	c: Color
) -> void:
	var basis := Basis(
		Vector3.RIGHT,
		Vector3.BACK,
		Vector3.DOWN
	)

	_stoff(k, c)

	k.push_x(Transform3D(
		basis,
		Vector3(0, (y0 + y1) * 0.5, 0)
	))

	k.extrude(poly, y1 - y0, 0.0)
	k.pop()


## Seitenkontur in der Reihenfolge (Z, Y).
static func _seite(
	k: MeshKit,
	poly: PackedVector2Array,
	x0: float,
	x1: float,
	c: Color
) -> void:
	var basis := Basis(
		Vector3.BACK,
		Vector3.UP,
		Vector3.LEFT
	)

	_stoff(k, c)

	k.push_x(Transform3D(
		basis,
		Vector3((x0 + x1) * 0.5, 0, 0)
	))

	k.extrude(poly, x1 - x0, 0.0)
	k.pop()


## Horizontale Oberfläche eines konvexen Rumpfquerschnitts.
static func _abschluss(
	k: MeshKit,
	ring: PackedVector2Array,
	y: float,
	normal: Vector3
) -> void:
	var mitte := Vector2.ZERO

	for p: Vector2 in ring:
		mitte += p

	mitte /= float(ring.size())

	var zentrum := k.vert(
		Vector3(mitte.x, y, mitte.y),
		normal
	)

	var punkte := PackedInt32Array()

	for p: Vector2 in ring:
		punkte.push_back(k.vert(
			Vector3(p.x, y, p.y),
			normal,
			0.5
		))

	for i: int in ring.size():
		var j := (i + 1) % ring.size()

		k.tri(zentrum, punkte[i], punkte[j])


## Geschlossener Rumpfabschnitt zwischen zwei konvexen Grundrissen.
## Beide Umrisse laufen vom linken Bugpunkt über die rechte Bordwand.
## Jede Seitenfläche besteht aus zwei Dreiecken mit eigenen Normalen.
static func _rumpfstufe(
	k: MeshKit,
	unten: PackedVector2Array,
	oben: PackedVector2Array,
	y0: float,
	y1: float,
	c: Color
) -> void:
	if unten.size() != oben.size() or unten.size() < 3:
		push_error("Ungültige Querschnitte der Spielzeugrumpfstufe.")
		return

	_stoff(k, c)

	_abschluss(k, unten, y0, Vector3.DOWN)
	_abschluss(k, oben, y1, Vector3.UP)

	for i: int in unten.size():
		var j := (i + 1) % unten.size()

		var a := Vector3(unten[i].x, y0, unten[i].y)
		var b := Vector3(unten[j].x, y0, unten[j].y)
		var d := Vector3(oben[i].x, y1, oben[i].y)
		var e := Vector3(oben[j].x, y1, oben[j].y)

		var n0 := (d - a).cross(b - a).normalized()
		var n1 := (d - b).cross(e - b).normalized()

		k.tri(
			k.vert(a, n0, 0.4),
			k.vert(d, n0, 0.4),
			k.vert(b, n0, 0.4)
		)

		k.tri(
			k.vert(b, n1, 0.4),
			k.vert(d, n1, 0.4),
			k.vert(e, n1, 0.4)
		)


## Geschlossener rechteckiger Bügel mit freier Durchsicht.
static func _buegel(
	k: MeshKit,
	p: Vector3,
	breite: float,
	hoehe: float,
	rand: float,
	tiefe: float,
	c: Color
) -> void:
	var x := breite * 0.5
	var y := hoehe * 0.5
	var u := x - rand
	var v := y - rand

	var aussen := PackedVector2Array([
		Vector2(-x, -y),
		Vector2(x, -y),
		Vector2(x, y),
		Vector2(-x, y),
	])

	var innen := PackedVector2Array([
		Vector2(-u, -v),
		Vector2(u, -v),
		Vector2(u, v),
		Vector2(-u, v),
	])

	_stoff(k, c)
	k.push(p)
	k.frame(aussen, innen, tiefe)
	k.pop()


# ===========================================================================
# 01 — GA-ARBEITSBOOT
#
# Breiter Arbeitsschlepper mit gedrungener Vorschiffskabine,
# schwarzen Scheuerleisten und kleinem Bergeportal am Heck.
#
# Länge 300 mm, Breite 162 mm, Höhe 115 mm.
# ===========================================================================

static func _gaboot(k: MeshKit) -> void:
	_ga_rumpf(k)
	_ga_fahrerhaus(k)
	_ga_arbeitsdeck(k)
	_ga_antrieb(k)


static func _ga_rumpf(k: MeshKit) -> void:
	# Eingezogener, ebener Boden für einen sicheren Stand.
	var boden := PackedVector2Array([
		Vector2(-22, -133),
		Vector2(22, -133),
		Vector2(43, -116),
		Vector2(56, -84),
		Vector2(56, 103),
		Vector2(48, 119),
		Vector2(-48, 119),
		Vector2(-56, 103),
		Vector2(-56, -84),
		Vector2(-43, -116),
	])

	var wasserlinie := PackedVector2Array([
		Vector2(-27, -148),
		Vector2(27, -148),
		Vector2(52, -128),
		Vector2(70, -88),
		Vector2(70, 111),
		Vector2(59, 130),
		Vector2(-59, 130),
		Vector2(-70, 111),
		Vector2(-70, -88),
		Vector2(-52, -128),
	])

	var bord := PackedVector2Array([
		Vector2(-29, -150),
		Vector2(29, -150),
		Vector2(55, -129),
		Vector2(72, -88),
		Vector2(72, 111),
		Vector2(60, 132),
		Vector2(-60, 132),
		Vector2(-72, 111),
		Vector2(-72, -88),
		Vector2(-55, -129),
	])

	_rumpfstufe(k, boden, wasserlinie, 0.0, 17.0, DUNKEL)
	_rumpfstufe(k, wasserlinie, bord, 17.0, 31.0, LACK)

	# Orangefarbene Bordwand mit geraden Flächen für die Puffer.
	_deck(k, bord, 31.0, 43.0, LACK)

	# Je zwei breite, stumpfe Gummipuffer.
	for s: float in SEITEN:
		for z: float in [-43.0, 60.0]:
			_b(k, Vector3(s * 76.5, 37, z),
				Vector3(9, 12, 80), GUMMI, 1.5)

	# Abgesetztes Arbeitsdeck.
	_deck(k, PackedVector2Array([
		Vector2(-25, -141),
		Vector2(25, -141),
		Vector2(49, -122),
		Vector2(65, -84),
		Vector2(65, 107),
		Vector2(55, 125),
		Vector2(-55, 125),
		Vector2(-65, 107),
		Vector2(-65, -84),
		Vector2(-49, -122),
	]), 43.0, 47.0, EISEN)


static func _ga_fahrerhaus(k: MeshKit) -> void:
	# Stämmiger Kabinensockel mit schräger Stirn.
	_seite(k, PackedVector2Array([
		Vector2(-111, 47),
		Vector2(-12, 47),
		Vector2(-12, 67),
		Vector2(-104, 67),
	]), -43.0, 43.0, LACK)

	# Das Fensterband ist selbst ein massiver, geschlossener Körper.
	_seite(k, PackedVector2Array([
		Vector2(-104, 67),
		Vector2(-12, 67),
		Vector2(-15, 92),
		Vector2(-93, 92),
	]), -41.0, 41.0, GLAS)

	# Breites cremefarbenes Dach mit abgestumpften Ecken.
	_deck(k, PackedVector2Array([
		Vector2(-38, -99),
		Vector2(38, -99),
		Vector2(47, -90),
		Vector2(47, -17),
		Vector2(41, -9),
		Vector2(-41, -9),
		Vector2(-47, -17),
		Vector2(-47, -90),
	]), 92.0, 99.0, CREME)

	# Seitliche Fensterpfosten liegen auf den ebenen Kabinenwänden.
	for s: float in SEITEN:
		for z: float in [-70.0, -39.0]:
			_b(k, Vector3(s * 42.5, 79.5, z),
				Vector3(3, 25, 4), OCKER)

	# Kleine gelbe Rundumleuchte auf einem dunklen Fuß.
	_rad(k, Vector3(0, 101, -33),
		Vector3.UP, 9.0, 4.0, DUNKEL, 10)

	_rad(k, Vector3(0, 109, -33),
		Vector3.UP, 7.0, 12.0, SIGNAL, 10, 1.4)

	# Zwei eingelassene Spielzeugscheinwerfer an der Bugkante.
	for s: float in SEITEN:
		_rad(k, Vector3(s * 15, 37, -150),
			Vector3.UP, 0.0, 0.0, CREME, 8)


static func _ga_arbeitsdeck(k: MeshKit) -> void:
	# Geschlossener Werkzeugkasten vor der Bergeeinrichtung.
	_block(k, -35, 35, 47, 61, 0, 35, BRAUN, 1.5)
	_block(k, -36, 36, 61, 66, -1, 36, OCKER, 0.8)

	# Hinteres Bergeportal.
	_buegel(k, Vector3(0, 72, 92),
		112.0, 50.0, 8.0, 12.0, GELB)

	# Querliegende Windentrommel zwischen den Portalstützen.
	_rad(k, Vector3(0, 70, 92),
		Vector3.RIGHT, 10.0, 84.0, DUNKEL, 12)

	for s: float in SEITEN:
		_rad(k, Vector3(s * 45, 70, 92),
			Vector3.RIGHT, 14.0, 6.0, ROST, 12)

	# Zwei breite Poller für das Spielzeugtau.
	for s: float in SEITEN:
		_rad(k, Vector3(s * 47, 52, 48),
			Vector3.UP, 6.0, 10.0, STAHL, 8)

		_rad(k, Vector3(s * 47, 59, 48),
			Vector3.UP, 8.0, 4.0, DUNKEL, 8)


static func _ga_antrieb(k: MeshKit) -> void:
	# Die Heckfläche endet bei Z = 132 mm.
	# Beide Triebwerkskörper stehen vollständig dahinter.
	for s: float in SEITEN:
		var x := s * 30.0

		_b(k, Vector3(x, 37, 138),
			Vector3(37, 12, 12), DUNKEL, 1.0)

		_b(k, Vector3(x, 37, 146),
			Vector3(31, 10, 4), STAHL, 0.6)

		_b(k, Vector3(x, 37, 149),
			Vector3(23, 6, 2), SCHWARZ)


# ===========================================================================
# 02 — MODELLSCHIFF
#
# Klassischer kleiner Küstendampfer mit ausgeprägtem Vorsteven,
# dunkelblauem Rumpf, hellem Holzdeck und rotem Schornstein.
#
# Länge 300 mm, Breite 120 mm, Höhe 120 mm.
# ===========================================================================

static func _modellschiff(k: MeshKit) -> void:
	_ms_rumpf(k)
	_ms_aufbau(k)
	_ms_schornstein(k)
	_ms_vordeck(k)


static func _ms_rumpf(k: MeshKit) -> void:
	# Schmale Standfläche und nach oben ausfallende Bordwände.
	var kiel := PackedVector2Array([
		Vector2(-3, -120),
		Vector2(3, -120),
		Vector2(16, -100),
		Vector2(28, -63),
		Vector2(36, -18),
		Vector2(36, 88),
		Vector2(28, 118),
		Vector2(17, 127),
		Vector2(-17, 127),
		Vector2(-28, 118),
		Vector2(-36, 88),
		Vector2(-36, -18),
		Vector2(-28, -63),
		Vector2(-16, -100),
	])

	var wasserlinie := PackedVector2Array([
		Vector2(-4, -143),
		Vector2(4, -143),
		Vector2(24, -119),
		Vector2(43, -76),
		Vector2(54, -25),
		Vector2(54, 97),
		Vector2(45, 131),
		Vector2(27, 144),
		Vector2(-27, 144),
		Vector2(-45, 131),
		Vector2(-54, 97),
		Vector2(-54, -25),
		Vector2(-43, -76),
		Vector2(-24, -119),
	])

	var bord := PackedVector2Array([
		Vector2(-4, -150),
		Vector2(4, -150),
		Vector2(27, -125),
		Vector2(48, -80),
		Vector2(60, -26),
		Vector2(60, 98),
		Vector2(50, 135),
		Vector2(30, 150),
		Vector2(-30, 150),
		Vector2(-50, 135),
		Vector2(-60, 98),
		Vector2(-60, -26),
		Vector2(-48, -80),
		Vector2(-27, -125),
	])

	_rumpfstufe(k, kiel, wasserlinie, 0.0, 17.0, KIRSCHE)
	_rumpfstufe(k, wasserlinie, bord, 17.0, 38.0, MARINE)

	# Heller, umlaufender Deckabschluss.
	_deck(k, bord, 38.0, 43.0, EMAIL)

	# Zurückgesetztes Holzdeck.
	_deck(k, PackedVector2Array([
		Vector2(-3, -139),
		Vector2(3, -139),
		Vector2(22, -118),
		Vector2(42, -76),
		Vector2(54, -24),
		Vector2(54, 96),
		Vector2(45, 130),
		Vector2(27, 143),
		Vector2(-27, 143),
		Vector2(-45, 130),
		Vector2(-54, 96),
		Vector2(-54, -24),
		Vector2(-42, -76),
		Vector2(-22, -118),
	]), 43.0, 47.0, HOLZHELL)


static func _ms_aufbau(k: MeshKit) -> void:
	# Langes weißes Passagierdeck.
	_deck(k, PackedVector2Array([
		Vector2(-27, -69),
		Vector2(27, -69),
		Vector2(37, -55),
		Vector2(37, 87),
		Vector2(29, 100),
		Vector2(-29, 100),
		Vector2(-37, 87),
		Vector2(-37, -55),
	]), 47.0, 67.0, PORZELLAN)

	# Runde, dunkelblaue Bullaugen auf beiden Seiten.
	for s: float in SEITEN:
		for i: int in 6:
			var z := -43.0 + float(i) * 23.0

			_rad(k, Vector3(s * 38, 57, z),
				Vector3.RIGHT, 5.0, 2.0, FENSTER, 10)

	# Oberdeck mit einem schmalen Überstand.
	_deck(k, PackedVector2Array([
		Vector2(-29, -72),
		Vector2(29, -72),
		Vector2(40, -57),
		Vector2(40, 89),
		Vector2(31, 103),
		Vector2(-31, 103),
		Vector2(-40, 89),
		Vector2(-40, -57),
	]), 67.0, 72.0, EMAIL)

	# Kleine, nach vorn gesetzte Kommandobrücke.
	_seite(k, PackedVector2Array([
		Vector2(-64, 72),
		Vector2(-8, 72),
		Vector2(-8, 79),
		Vector2(-62, 79),
	]), -29.0, 29.0, TUERKIS)

	_seite(k, PackedVector2Array([
		Vector2(-62, 79),
		Vector2(-8, 79),
		Vector2(-10, 92),
		Vector2(-57, 92),
	]), -27.0, 27.0, FENSTER)

	_block(k, -31, 31, 92, 97, -62, -6, PORZELLAN, 1.0)

	# Kleine hintere Decksluke.
	_block(k, -19, 19, 72, 77, 68, 91, HOLZ, 1.0)


static func _ms_schornstein(k: MeshKit) -> void:
	# Geschlossene, massive Spielzeugnachbildung.
	# Der Schornstein besitzt eine leicht geneigte Silhouette.
	_seite(k, PackedVector2Array([
		Vector2(12, 72),
		Vector2(40, 72),
		Vector2(45, 80),
		Vector2(15, 80),
	]), -17.0, 17.0, MARINE)

	_seite(k, PackedVector2Array([
		Vector2(15, 80),
		Vector2(45, 80),
		Vector2(53, 109),
		Vector2(23, 109),
	]), -14.0, 14.0, KIRSCHE)

	_seite(k, PackedVector2Array([
		Vector2(23, 109),
		Vector2(53, 109),
		Vector2(54, 114),
		Vector2(24, 114),
	]), -14.0, 14.0, EMAIL)

	_seite(k, PackedVector2Array([
		Vector2(24, 114),
		Vector2(54, 114),
		Vector2(56, 120),
		Vector2(26, 120),
	]), -15.0, 15.0, SCHWARZ)


static func _ms_vordeck(k: MeshKit) -> void:
	# Niedrige, honigfarbene Ladeluke.
	_deck(k, PackedVector2Array([
		Vector2(-12, -112),
		Vector2(12, -112),
		Vector2(20, -99),
		Vector2(20, -81),
		Vector2(-20, -81),
		Vector2(-20, -99),
	]), 47.0, 54.0, HONIG)

	# Kleiner aufgesetzter Lukengriff.
	_b(k, Vector3(0, 56, -95),
		Vector3(18, 4, 5), MESSING, 0.6)

	# Zwei feste Poller auf dem freien Achterdeck.
	for s: float in SEITEN:
		_rad(k, Vector3(s * 21, 51, 120),
			Vector3.UP, 4.5, 8.0, MARINE, 8)

		_rad(k, Vector3(s * 21, 56.5, 120),
			Vector3.UP, 6.0, 3.0, MESSING, 8)

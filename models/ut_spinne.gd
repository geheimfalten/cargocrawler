extends RefCounted

## DIE SPINNE
##
## Achtbeiniger Hüllenkrabbler aus der Bergungswerft.
## Geschraubte Panzerbleche, freiliegende Kabelbäume,
## zwei Auspuffrohre und unterschiedlich bestückte Suchaugen.
##
## Maße in Metern. +Y oben, -Z vorne.
##
## Montagehierarchie:
##
## ut_spinne_koerper
##   ut_spinne_huefte       8 Instanzen
##     ut_spinne_schenkel   8 Instanzen
##       ut_spinne_schiene  8 Instanzen
##         ut_spinne_kralle 8 Instanzen
##
## Alle beweglichen Modelle haben ihren Ursprung im Drehpunkt.
## Die Montage erfolgt ohne Spiegelung der Meshes.
## Die Geometrie des Körpers bleibt ein einziges Bauteil.
##
## Der Kontaktpunkt KRALLENKONTAKT liegt an der Schneide.
## Materialschäden und Haftkräfte gehören in die Spiellogik.


const EISEN: Color = Color("51595b")
const GUSS: Color = Color("393f42")
const GRAPHIT: Color = Color("24282b")
const SCHWARZ: Color = Color("171b1e")
const STAHL: Color = Color("929c9c")
const BLANK: Color = Color("bdc4bf")
const TITAN: Color = Color("68767a")
const LACK: Color = Color("84999a")
const PETROL: Color = Color("526e70")
const GRUND: Color = Color("713d2d")
const ROST: Color = Color("9b5033")
const ROSTHELL: Color = Color("b76a43")
const OCKER: Color = Color("c28b3c")
const MESSING: Color = Color("b19052")
const KUPFER: Color = Color("a36542")
const GUMMI: Color = Color("202427")
const ROT: Color = Color("9e3f34")
const GELB: Color = Color("c7a746")
const BLAU: Color = Color("416783")
const GRUEN: Color = Color("58795b")
const KERAMIK: Color = Color("d0c8ab")
const CYAN: Color = Color("4de5df")
const EISLICHT: Color = Color("bafff7")
const HONIG: Color = Color("ffac36")
const GLUT: Color = Color("ffe19a")
const SIGNAL: Color = Color("f45532")
const HARTMETALL: Color = Color("44474a")

const SEITEN: Array[float] = [-1.0, 1.0]

const HUEFT_X: float = 0.435
const HUEFT_Z: Array[float] = [-0.66, -0.22, 0.22, 0.66]
const FAECHER: Array[float] = [36.0, 12.0, -12.0, -36.0]

const HUEFTARM: float = 0.255
const HUEFT_ABSENKUNG: float = 0.165
const SCHENKEL_L: float = 0.690
const SCHIENE_L: float = 0.790
const KRALLE_L: float = 0.275

const SCHENKEL_RUHE: float = 24.0
const SCHIENE_RUHE: float = -90.0
const KRALLE_RUHE: float = -24.0

const HUEFTE_MIN: float = -8.0
const HUEFTE_MAX: float = 8.0
const SCHENKEL_MIN: float = 8.0
const SCHENKEL_MAX: float = 42.0
const SCHIENE_MIN: float = -112.0
const SCHIENE_MAX: float = -68.0
const KRALLE_MIN: float = -46.0
const KRALLE_MAX: float = 2.0

const KRALLENKONTAKT: Vector3 = Vector3(KRALLE_L, 0.0, 0.0)
const KRALLENRICHTUNG: Vector3 = Vector3.RIGHT

const DREIECK_LIMIT: int = 9000

# Auflösung der kleinen, mehrfach vorkommenden Körperdetails.
const KABEL_SEITEN: int = 5
const STUTZEN_SEITEN: int = 6
const FLANSCH_SEITEN: int = 10
const AUGEN_SEITEN: int = 14
const AUSPUFF_SEITEN: int = 10


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_spinne_koerper",
		"ut_spinne_huefte",
		"ut_spinne_schenkel",
		"ut_spinne_schiene",
		"ut_spinne_kralle",
	])


static func build(id: String) -> MeshKit:
	var k: MeshKit = MeshKit.new()

	match id:
		"ut_spinne_koerper":
			_koerper(k)
		"ut_spinne_huefte":
			_huefte(k)
		"ut_spinne_schenkel":
			_schenkel(k)
		"ut_spinne_schiene":
			_schiene(k)
		"ut_spinne_kralle":
			_kralle(k)
		_:
			push_error("Unbekanntes Spinnenteil: " + id)
			return k

	var anzahl: int = k.tri_count()

	assert(
		anzahl > 0 and anzahl <= DREIECK_LIMIT,
		"%s hat %d Dreiecke, erlaubt sind %d"
		% [id, anzahl, DREIECK_LIMIT]
	)

	return k


## Optionale Gesamtprüfung für alle fünf Modellarten.
static func dreiecksbericht() -> Dictionary:
	var bericht: Dictionary = {}

	for id: String in ids():
		var k: MeshKit = build(id)
		bericht[id] = k.tri_count()

	return bericht


# ===========================================================================
# Montage und Gelenke
# ===========================================================================

## Bein 0 bis 3: Backbord, von vorne nach hinten.
## Bein 4 bis 7: Steuerbord, von vorne nach hinten.
## Der zusätzliche Schwenkwinkel wird in Grad angegeben.
static func hueftaufnahme(
	bein: int,
	schwenk: float = 0.0
) -> Transform3D:
	assert(bein >= 0 and bein < 8)

	var reihe: int = bein % 4
	var seite: float = -1.0 if bein < 4 else 1.0

	var winkel: float = FAECHER[reihe]
	winkel += clampf(schwenk, HUEFTE_MIN, HUEFTE_MAX)

	if seite < 0.0:
		winkel = 180.0 - winkel

	return Transform3D(
		Basis(Vector3.UP, deg_to_rad(winkel)),
		Vector3(seite * HUEFT_X, 0.0, HUEFT_Z[reihe])
	)


static func schenkelaufnahme(
	winkel: float = SCHENKEL_RUHE
) -> Transform3D:
	return Transform3D(
		Basis(
			Vector3.BACK,
			deg_to_rad(clampf(winkel, SCHENKEL_MIN, SCHENKEL_MAX))
		),
		Vector3(HUEFTARM, -HUEFT_ABSENKUNG, 0.0)
	)


static func schienenaufnahme(
	winkel: float = SCHIENE_RUHE
) -> Transform3D:
	return Transform3D(
		Basis(
			Vector3.BACK,
			deg_to_rad(clampf(winkel, SCHIENE_MIN, SCHIENE_MAX))
		),
		Vector3(SCHENKEL_L, 0.0, 0.0)
	)


static func krallenaufnahme(
	winkel: float = KRALLE_RUHE
) -> Transform3D:
	return Transform3D(
		Basis(
			Vector3.BACK,
			deg_to_rad(clampf(winkel, KRALLE_MIN, KRALLE_MAX))
		),
		Vector3(SCHIENE_L, 0.0, 0.0)
	)


## Lokaler Kontaktpunkt relativ zum Körper.
static func kontaktpunkt(
	bein: int,
	schwenk: float = 0.0,
	schenkel: float = SCHENKEL_RUHE,
	schiene: float = SCHIENE_RUHE,
	kralle: float = KRALLE_RUHE
) -> Vector3:
	var t: Transform3D = hueftaufnahme(bein, schwenk)
	t = t * schenkelaufnahme(schenkel)
	t = t * schienenaufnahme(schiene)
	t = t * krallenaufnahme(kralle)

	return t * KRALLENKONTAKT


static func standhoehe() -> float:
	return -kontaktpunkt(0).y


# ===========================================================================
# Materialien und Grundformen
# ===========================================================================

static func _stoff(
	k: MeshKit,
	c: Color,
	licht: float = 0.0
) -> void:
	if licht > 0.0:
		k.mat(c, 0.08, 0.19, clampf(licht, 0.0, 1.0))
	elif c in [STAHL, BLANK, TITAN, EISEN, GUSS, HARTMETALL]:
		k.mat(c, 0.84, 0.39)
	elif c in [KUPFER, MESSING]:
		k.mat(c, 0.79, 0.43)
	elif c in [ROST, ROSTHELL, GRUND]:
		k.mat(c, 0.17, 0.87)
	elif c in [GUMMI, SCHWARZ]:
		k.mat(c, 0.035, 0.87)
	elif c == GRAPHIT:
		k.mat(c, 0.49, 0.61)
	elif c == KERAMIK:
		k.mat(c, 0.09, 0.48)
	else:
		k.mat(c, 0.22, 0.69)


static func _box(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.0,
	licht: float = 0.0
) -> void:
	_stoff(k, c, licht)
	k.box(m, fase, p)


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 12,
	fase: float = 0.0,
	licht: float = 0.0,
	oben: float = -1.0
) -> void:
	_stoff(k, c, licht)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase, oben)
	k.pop()


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	ra: float,
	ri: float,
	h: float,
	c: Color,
	n: int = 16
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)

	k.lathe(PackedVector2Array([
		Vector2(ra, -h * 0.5),
		Vector2(ra, h * 0.5),
		Vector2(ri, h * 0.5),
		Vector2(ri, -h * 0.5),
		Vector2(ra, -h * 0.5),
	]), n, 22.0)

	k.pop()


## Zweiteilige Schrauben der beweglichen Baugruppen.
static func _schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r: float = 0.014,
	c: Color = STAHL
) -> void:
	var n: Vector3 = normal.normalized()

	_rad(
		k, p + n * r * 0.14,
		n, r * 1.28, r * 0.28, GUSS, 8
	)

	_rad(
		k, p + n * r * 0.57,
		n, r, r * 0.58, c, 6
	)


## Geschlossener Sechskantkopf für die zahlreichen Karosserieschrauben.
## Eine extrudierte Sechseckplatte benötigt 20 Dreiecke.
static func _karosserieschraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r: float = 0.014,
	c: Color = STAHL
) -> void:
	var n: Vector3 = normal.normalized()
	var h: float = r * 0.86
	var hilfe: Vector3 = (
		Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT
	)
	var x: Vector3 = hilfe.cross(n).normalized()
	var y: Vector3 = n.cross(x).normalized()

	_stoff(k, c)
	k.push_x(Transform3D(
		Basis(x, y, n),
		p + n * h * 0.5
	))
	k.extrude(MeshKit.ngon(r * 1.10, 6, 30.0), h, 0.0, 15.0)
	k.pop()


static func _platte(
	k: MeshKit,
	poly: PackedVector2Array,
	z0: float,
	z1: float,
	c: Color,
	fase: float = 0.0
) -> void:
	_stoff(k, c)
	k.push(Vector3(0, 0, (z0 + z1) * 0.5))
	k.extrude(poly, z1 - z0, fase, 24.0)
	k.pop()


static func _seitenblech(
	k: MeshKit,
	poly: PackedVector2Array,
	x0: float,
	x1: float,
	c: Color,
	fase: float = 0.0
) -> void:
	var b: Basis = Basis(
		Vector3.BACK,
		Vector3.UP,
		Vector3.LEFT
	)

	_stoff(k, c)
	k.push_x(Transform3D(
		b, Vector3((x0 + x1) * 0.5, 0, 0)
	))
	k.extrude(poly, x1 - x0, fase, 24.0)
	k.pop()


## Die Kabel verwenden direkt ihre konstruierten Stützpunkte.
## Geschlossene Endflächen und ein fünfeckiger Querschnitt.
static func _kabel(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color
) -> void:
	_stoff(k, c)
	k.tube(punkte, r, KABEL_SEITEN, true)


# ===========================================================================
# Körper
# ===========================================================================

static func _koerper(k: MeshKit) -> void:
	_unterwagen(k)
	_motorblock(k)
	_gesicht(k)
	_ruecken(k)

	for s: float in SEITEN:
		_seitenkasten(k, s)
		_auspuff(k, s)
		_kabelbaum(k, s)

	_warnleuchte(k)


static func _unterwagen(k: MeshKit) -> void:
	_box(
		k, Vector3(0, 0.130, 0),
		Vector3(0.94, 0.140, 1.64),
		GUSS, 0.025
	)

	_box(
		k, Vector3(0, 0.035, 0),
		Vector3(0.57, 0.050, 1.40),
		GRAPHIT, 0.009
	)

	for i: int in range(5):
		_box(
			k, Vector3(0, 0.005, -0.48 + i * 0.24),
			Vector3(0.45, 0.010, 0.061),
			EISEN
		)

	for s: float in SEITEN:
		for i: int in range(4):
			var z: float = HUEFT_Z[i]
			var x: float = s * HUEFT_X

			_rad(
				k, Vector3(x, 0.030, z),
				Vector3.UP, 0.125, 0.060,
				EISEN, FLANSCH_SEITEN
			)

			_box(
				k, Vector3(s * 0.488, 0.135, z),
				Vector3(0.036, 0.100, 0.220),
				ROST if i == 2 else TITAN
			)

			_karosserieschraube(
				k, Vector3(s * 0.506, 0.135, z),
				Vector3.RIGHT * s, 0.025
			)


static func _motorblock(k: MeshKit) -> void:
	_box(
		k, Vector3(0, 0.425, 0.020),
		Vector3(0.760, 0.450, 1.440),
		GRAPHIT, 0.040
	)

	_box(
		k, Vector3(0, 0.426, 0.805),
		Vector3(0.630, 0.360, 0.130),
		GRUND, 0.019
	)

	_box(
		k, Vector3(0, 0.426, 0.887),
		Vector3(0.520, 0.266, 0.034),
		GUSS, 0.008
	)

	for i: int in range(7):
		_box(
			k, Vector3(-0.210 + i * 0.070, 0.426, 0.919),
			Vector3(0.030, 0.204, 0.030),
			STAHL if i % 3 == 0 else EISEN
		)

	for s: float in SEITEN:
		_rad(
			k, Vector3(s * 0.218, 0.271, 0.881),
			Vector3.BACK, 0.019, 0.022,
			SCHWARZ, 8
		)

		_rad(
			k, Vector3(s * 0.218, 0.271, 0.899),
			Vector3.BACK, 0.014, 0.014,
			SIGNAL, 8, 0.0, 0.52
		)


static func _gesicht(k: MeshKit) -> void:
	_box(
		k, Vector3(0, 0.427, -0.753),
		Vector3(0.588, 0.328, 0.106),
		EISEN, 0.017
	)

	_platte(k, PackedVector2Array([
		Vector2(-0.304, 0.278),
		Vector2(0.304, 0.278),
		Vector2(0.354, 0.332),
		Vector2(0.354, 0.540),
		Vector2(0.288, 0.614),
		Vector2(-0.288, 0.614),
		Vector2(-0.354, 0.540),
		Vector2(-0.354, 0.332),
	]), -1.014, -0.806, ROST, 0.012)

	for s: float in SEITEN:
		var x: float = s * 0.165
		var kalt: bool = s < 0.0

		_box(
			k, Vector3(x, 0.444, -1.027),
			Vector3(0.294, 0.250, 0.026),
			PETROL if kalt else GRUND, 0.010
		)

		_rad(
			k, Vector3(x, 0.449, -1.058),
			Vector3.FORWARD, 0.111, 0.036,
			GRAPHIT, AUGEN_SEITEN, 0.004
		)

		_ring(
			k, Vector3(x, 0.449, -1.096),
			Vector3.FORWARD,
			0.105, 0.078, 0.040,
			STAHL if kalt else MESSING,
			AUGEN_SEITEN
		)

		_rad(
			k, Vector3(x, 0.449, -1.090),
			Vector3.FORWARD, 0.074, 0.028,
			CYAN if kalt else HONIG,
			AUGEN_SEITEN, 0.0, 0.90
		)

		_rad(
			k, Vector3(x, 0.449, -1.109),
			Vector3.FORWARD, 0.052, 0.010,
			EISLICHT if kalt else GLUT,
			AUGEN_SEITEN, 0.0, 1.0
		)

		for t: float in SEITEN:
			_karosserieschraube(
				k,
				Vector3(
					x + s * 0.119,
					0.444 + t * 0.091,
					-1.040
				),
				Vector3.FORWARD, 0.012
			)

	_box(
		k, Vector3(0, 0.447, -1.040),
		Vector3(0.030, 0.287, 0.052),
		EISEN, 0.005
	)

	_seitenblech(k, PackedVector2Array([
		Vector2(-1.077, 0.614),
		Vector2(-0.813, 0.614),
		Vector2(-0.706, 0.650),
		Vector2(-0.706, 0.686),
		Vector2(-0.821, 0.658),
		Vector2(-1.077, 0.640),
	]), -0.333, 0.333, ROSTHELL, 0.004)

	# Rückläufe der Optik.
	for i: int in range(5):
		var x: float = -0.212 + float(i) * 0.106

		_rad(
			k, Vector3(x, 0.265, -0.908),
			Vector3.DOWN, 0.027, 0.026,
			GUSS, STUTZEN_SEITEN
		)

		_kabel(k, PackedVector3Array([
			Vector3(x, 0.252, -0.908),
			Vector3(x, 0.184, -0.908),
			Vector3(x, 0.151, -0.879),
			Vector3(x, 0.144, -0.840),
			Vector3(x, 0.144, -0.820),
		]), 0.011, KUPFER if i == 1 else GUMMI)


static func _ruecken(k: MeshKit) -> void:
	_seitenblech(k, PackedVector2Array([
		Vector2(-0.700, 0.650),
		Vector2(-0.145, 0.650),
		Vector2(-0.145, 0.803),
		Vector2(-0.325, 0.803),
		Vector2(-0.700, 0.690),
	]), -0.354, 0.354, LACK, 0.009)

	_seitenblech(k, PackedVector2Array([
		Vector2(0.025, 0.650),
		Vector2(0.691, 0.650),
		Vector2(0.691, 0.736),
		Vector2(0.584, 0.803),
		Vector2(0.025, 0.803),
	]), -0.345, 0.345, GRUND, 0.010)

	# Offener Querstreifen zwischen beiden Deckeln.
	for i: int in range(7):
		var x: float = -0.270 + i * 0.090

		_box(
			k, Vector3(x, 0.708, -0.060),
			Vector3(0.047, 0.116, 0.130),
			EISEN if i != 3 else KUPFER
		)

	# Massive, geschlossene Kühlrippen.
	for i: int in range(6):
		var z: float = 0.092 + i * 0.084

		_box(
			k, Vector3(0, 0.824, z),
			Vector3(0.431, 0.042, 0.035),
			TITAN if i % 2 == 0 else EISEN
		)

	for s: float in SEITEN:
		for z: float in [0.105, 0.422]:
			_karosserieschraube(
				k, Vector3(s * 0.291, 0.803, z),
				Vector3.UP, 0.019
			)

		_karosserieschraube(
			k, Vector3(s * 0.298, 0.803, -0.232),
			Vector3.UP, 0.018
		)

	# Zwei Leitungsbögen über der offenen Wartungsfuge.
	for s: float in SEITEN:
		var x: float = s * 0.138

		for z: float in [-0.231, 0.048]:
			_rad(
				k, Vector3(x, 0.821, z),
				Vector3.UP, 0.018, 0.036,
				MESSING, STUTZEN_SEITEN
			)

		_kabel(k, PackedVector3Array([
			Vector3(x, 0.839, -0.231),
			Vector3(x, 0.895, -0.231),
			Vector3(x, 0.944, -0.191),
			Vector3(x, 0.966, -0.117),
			Vector3(x, 0.963, -0.049),
			Vector3(x, 0.939, 0.014),
			Vector3(x, 0.905, 0.048),
			Vector3(x, 0.839, 0.048),
		]), 0.012, ROT if s < 0.0 else GUMMI)


# ===========================================================================
# Seitliche Wartungskästen
# ===========================================================================

static func _seitenkasten(k: MeshKit, s: float) -> void:
	var n: Vector3 = Vector3.RIGHT * s

	_box(
		k, Vector3(s * 0.400, 0.448, 0.058),
		Vector3(0.040, 0.350, 0.578),
		EISEN
	)

	var x0: float = minf(s * 0.420, s * 0.466)
	var x1: float = maxf(s * 0.420, s * 0.466)

	_seitenblech(k, PackedVector2Array([
		Vector2(-0.240, 0.305),
		Vector2(-0.204, 0.249),
		Vector2(0.278, 0.249),
		Vector2(0.355, 0.320),
		Vector2(0.355, 0.585),
		Vector2(0.298, 0.657),
		Vector2(-0.185, 0.657),
		Vector2(-0.240, 0.602),
	]), x0, x1, LACK, 0.009)

	_box(
		k, Vector3(s * 0.476, 0.537, 0.099),
		Vector3(0.020, 0.137, 0.244),
		GRAPHIT
	)

	for i: int in range(5):
		_box(
			k,
			Vector3(s * 0.495, 0.537, 0.011 + i * 0.044),
			Vector3(0.018, 0.110, 0.020),
			GRUEN if i != 4 else TITAN
		)

	_box(
		k, Vector3(s * 0.471, 0.365, 0.158),
		Vector3(0.010, 0.074, 0.166),
		OCKER
	)

	for t: float in SEITEN:
		_karosserieschraube(
			k, Vector3(s * 0.476, 0.365, 0.158 + t * 0.057),
			n, 0.009
		)

	_rad(
		k, Vector3(s * 0.478, 0.373, -0.086),
		n, 0.040, 0.024, GUSS, 8
	)

	_rad(
		k, Vector3(s * 0.498, 0.373, -0.086),
		n, 0.024, 0.016,
		SIGNAL, 8, 0.0, 0.68
	)

	for z: float in [-0.171, 0.286]:
		for y: float in [0.314, 0.592]:
			_karosserieschraube(
				k, Vector3(s * 0.466, y, z),
				n, 0.015
			)

	# Hinteres Lagergehäuse.
	_box(
		k, Vector3(s * 0.421, 0.418, 0.550),
		Vector3(0.082, 0.278, 0.330),
		ROST, 0.014
	)

	_rad(
		k, Vector3(s * 0.484, 0.419, 0.559),
		n, 0.123, 0.044, GUSS, FLANSCH_SEITEN
	)

	_ring(
		k, Vector3(s * 0.524, 0.419, 0.559),
		n, 0.106, 0.071, 0.036,
		STAHL, FLANSCH_SEITEN
	)

	_rad(
		k, Vector3(s * 0.521, 0.419, 0.559),
		n, 0.061, 0.030, GRAPHIT, FLANSCH_SEITEN
	)

	_rad(
		k, Vector3(s * 0.547, 0.419, 0.559),
		n, 0.033, 0.022, MESSING, 6
	)


static func _kabelbaum(k: MeshKit, s: float) -> void:
	var farben: Array[Color] = [
		ROT, BLAU, GELB, GUMMI, GRUEN
	]

	for i: int in range(5):
		var y: float = 0.292 + float(i) * 0.071
		var ausladung: float = 0.449 + float(i % 3) * 0.025
		var n: Vector3 = Vector3.RIGHT * s

		for z: float in [-0.622, -0.302]:
			_rad(
				k, Vector3(s * 0.396, y, z),
				n, 0.023, 0.032,
				MESSING if i == 2 else EISEN,
				STUTZEN_SEITEN
			)

		_kabel(k, PackedVector3Array([
			Vector3(s * 0.412, y, -0.622),
			Vector3(s * 0.433, y, -0.622),
			Vector3(s * ausladung, y - 0.021, -0.565),
			Vector3(s * (ausladung + 0.014), y - 0.039, -0.455),
			Vector3(s * ausladung, y - 0.012, -0.356),
			Vector3(s * 0.433, y, -0.302),
			Vector3(s * 0.412, y, -0.302),
		]), 0.012, farben[i])


# ===========================================================================
# Auspuffanlage
# ===========================================================================

static func _auspuff(k: MeshKit, s: float) -> void:
	var x: float = s * 0.281
	var z: float = 0.607
	var fuss_z: float = 0.520

	_rad(
		k, Vector3(x, 0.825, fuss_z),
		Vector3.UP, 0.056, 0.044,
		GUSS, AUSPUFF_SEITEN
	)

	var h: float = 0.284 if s < 0.0 else 0.237

	_stoff(k, ROST)
	k.push(Vector3(x, 0.847, fuss_z))

	k.lathe(PackedVector2Array([
		Vector2(0.051, 0.000),
		Vector2(0.051, 0.027),
		Vector2(0.043, 0.038),
		Vector2(0.043, h - 0.047),
		Vector2(0.049, h - 0.039),
		Vector2(0.049, h - 0.013),
		Vector2(0.036, h),
		Vector2(0.027, h),
		Vector2(0.027, 0.000),
		Vector2(0.051, 0.000),
	]), AUSPUFF_SEITEN, 20.0)

	k.pop()

	_ring(
		k, Vector3(x, 0.847 + h + 0.009, fuss_z),
		Vector3.UP, 0.036, 0.027, 0.018,
		BLANK, AUSPUFF_SEITEN
	)

	var anfang: Vector3 = Vector3(
		x, 0.847 + h + 0.018, fuss_z
	)

	var weg: PackedVector3Array = PackedVector3Array([
		anfang,
		anfang + Vector3(0, 0.038, 0),
		anfang + Vector3(0, 0.067, 0.012),
		anfang + Vector3(0, 0.089, 0.040),
		anfang + Vector3(0, 0.101, z - fuss_z),
	])

	_gebogenes_rohr(
		k, weg, 0.035, 0.027,
		TITAN, AUSPUFF_SEITEN
	)


static func _gebogenes_rohr(
	k: MeshKit,
	weg: PackedVector3Array,
	ra: float,
	ri: float,
	c: Color,
	n: int
) -> void:
	_stoff(k, c)

	var aussen: PackedInt32Array = PackedInt32Array()
	var innen: PackedInt32Array = PackedInt32Array()
	var punkte_a: PackedVector3Array = PackedVector3Array()
	var punkte_i: PackedVector3Array = PackedVector3Array()

	var letzte: int = weg.size() - 1

	for j: int in range(weg.size()):
		var tangente: Vector3 = (
			weg[mini(letzte, j + 1)] - weg[maxi(0, j - 1)]
		).normalized()

		var quer: Vector3 = tangente.cross(Vector3.RIGHT).normalized()

		for i: int in range(n):
			var a: float = TAU * float(i) / float(n)
			var radial: Vector3 = (
				Vector3.RIGHT * cos(a) + quer * sin(a)
			)

			var pa: Vector3 = weg[j] + radial * ra
			var pi: Vector3 = weg[j] + radial * ri

			punkte_a.push_back(pa)
			punkte_i.push_back(pi)

			aussen.push_back(k.vert(pa, radial))
			innen.push_back(k.vert(pi, -radial))

	for j: int in range(letzte):
		for i: int in range(n):
			var a: int = j * n + i
			var b: int = j * n + (i + 1) % n

			k.quad(
				aussen[a], aussen[b],
				aussen[b + n], aussen[a + n]
			)

			k.quad(
				innen[a], innen[a + n],
				innen[b + n], innen[b]
			)

	for e: int in [0, letzte]:
		var normal: Vector3 = (
			(weg[0] - weg[1]).normalized()
			if e == 0
			else (weg[letzte] - weg[letzte - 1]).normalized()
		)

		for i: int in range(n):
			var a: int = e * n + i
			var b: int = e * n + (i + 1) % n

			k.quad(
				k.vert(punkte_a[a], normal, 1.0),
				k.vert(punkte_a[b], normal, 1.0),
				k.vert(punkte_i[b], normal, 1.0),
				k.vert(punkte_i[a], normal, 1.0)
			)


static func _warnleuchte(k: MeshKit) -> void:
	var p: Vector3 = Vector3(-0.055, 0.803, -0.259)

	_rad(
		k, p + Vector3.UP * 0.013,
		Vector3.UP, 0.047, 0.026,
		GRAPHIT, 10
	)

	_rad(
		k, p + Vector3.UP * 0.035,
		Vector3.UP, 0.042, 0.018,
		MESSING, 10
	)

	_stoff(k, HONIG, 0.89)
	k.push(p + Vector3.UP * 0.044)

	k.lathe(PackedVector2Array([
		Vector2(0.000, 0.000),
		Vector2(0.036, 0.000),
		Vector2(0.036, 0.048),
		Vector2(0.031, 0.063),
		Vector2(0.020, 0.073),
		Vector2(0.000, 0.077),
	]), 10, 42.0)

	k.pop()


# ===========================================================================
# Hüftantrieb
#
# Drehpunkt bei (0, 0, 0).
# Drehachse +Y.
# ===========================================================================

static func _huefte(k: MeshKit) -> void:
	_rad(
		k, Vector3(0, -0.018, 0),
		Vector3.UP, 0.118, 0.036,
		STAHL, 20, 0.003
	)

	_rad(
		k, Vector3(0, -0.052, 0),
		Vector3.UP, 0.106, 0.032,
		GRAPHIT, 20, 0.003
	)

	_rad(
		k, Vector3(0, -0.081, 0),
		Vector3.UP, 0.113, 0.026,
		ROST, 16, 0.003
	)

	_box(
		k, Vector3(0.011, -0.112, 0),
		Vector3(0.164, 0.036, 0.174),
		GUSS, 0.005
	)

	_platte(k, PackedVector2Array([
		Vector2(-0.056, -0.130),
		Vector2(0.093, -0.130),
		Vector2(0.194, -0.103),
		Vector2(0.255, -0.103),
		Vector2(0.302, -0.133),
		Vector2(0.302, -0.200),
		Vector2(0.258, -0.226),
		Vector2(0.135, -0.226),
		Vector2(0.029, -0.206),
		Vector2(-0.056, -0.185),
	]), -0.105, -0.065, EISEN, 0.005)

	_box(
		k, Vector3(0.016, -0.154, -0.015),
		Vector3(0.126, 0.048, 0.100),
		GUSS, 0.004
	)

	var p: Vector3 = Vector3(HUEFTARM, -HUEFT_ABSENKUNG, 0)

	_rad(
		k, p + Vector3(0, 0, -0.060),
		Vector3.BACK, 0.055, 0.010,
		MESSING, 16
	)

	_rad(
		k, p + Vector3(0, 0, -0.117),
		Vector3.FORWARD, 0.070, 0.024,
		TITAN, 16, 0.003
	)

	_rad(
		k, p + Vector3(0, 0, -0.139),
		Vector3.FORWARD, 0.048, 0.020,
		GRAPHIT, 16, 0.002
	)

	_rad(
		k, p + Vector3(0, 0, -0.156),
		Vector3.FORWARD, 0.028, 0.014,
		BLANK, 6, 0.002
	)

	_box(
		k, Vector3(0.010, -0.167, 0.046),
		Vector3(0.101, 0.074, 0.022),
		ROST, 0.005
	)

	for i: int in range(3):
		_box(
			k, Vector3(-0.020 + i * 0.030, -0.167, 0.063),
			Vector3(0.012, 0.048, 0.012),
			STAHL, 0.002
		)

	for x: float in [0.013, 0.112, 0.165]:
		_schraube(
			k, Vector3(x, -0.171, -0.105),
			Vector3.FORWARD, 0.014
		)


# ===========================================================================
# Oberschenkel
#
# Lokale Längsachse +X.
# Proximales Gelenk am Ursprung.
# Distales Gelenk bei (SCHENKEL_L, 0, 0).
# ===========================================================================

static func _schenkel(k: MeshKit) -> void:
	var l: float = SCHENKEL_L

	_platte(k, PackedVector2Array([
		Vector2(-0.070, -0.035),
		Vector2(-0.043, -0.070),
		Vector2(0.035, -0.076),
		Vector2(0.131, -0.052),
		Vector2(0.435, -0.052),
		Vector2(l - 0.095, -0.080),
		Vector2(l + 0.030, -0.080),
		Vector2(l + 0.075, -0.037),
		Vector2(l + 0.075, 0.036),
		Vector2(l + 0.033, 0.078),
		Vector2(l - 0.045, 0.078),
		Vector2(l - 0.150, 0.061),
		Vector2(0.206, 0.076),
		Vector2(0.073, 0.070),
		Vector2(-0.035, 0.070),
		Vector2(-0.070, 0.034),
	]), -0.045, 0.045, EISEN, 0.009)

	_rad(
		k, Vector3(0, 0, -0.050),
		Vector3.FORWARD, 0.054, 0.010,
		STAHL, 16
	)

	_rad(
		k, Vector3(0, 0, 0.058),
		Vector3.BACK, 0.063, 0.026,
		GUSS, 16, 0.003
	)

	_rad(
		k, Vector3(0, 0, 0.081),
		Vector3.BACK, 0.045, 0.020,
		STAHL, 16, 0.002
	)

	_rad(
		k, Vector3(0, 0, 0.098),
		Vector3.BACK, 0.027, 0.014,
		GRAPHIT, 8
	)

	_rad(
		k, Vector3(l, 0, 0.050),
		Vector3.BACK, 0.061, 0.010,
		MESSING, 16
	)

	_rad(
		k, Vector3(l, 0, -0.061),
		Vector3.FORWARD, 0.070, 0.032,
		TITAN, 16, 0.003
	)

	_rad(
		k, Vector3(l, 0, -0.088),
		Vector3.FORWARD, 0.049, 0.022,
		GRAPHIT, 16, 0.002
	)

	_rad(
		k, Vector3(l, 0, -0.108),
		Vector3.FORWARD, 0.026, 0.018,
		BLANK, 6, 0.002
	)

	_platte(k, PackedVector2Array([
		Vector2(0.103, -0.035),
		Vector2(0.164, -0.048),
		Vector2(0.434, -0.044),
		Vector2(0.556, -0.054),
		Vector2(0.585, -0.026),
		Vector2(0.560, 0.045),
		Vector2(0.206, 0.063),
		Vector2(0.124, 0.049),
	]), -0.069, -0.045, LACK, 0.004)

	_platte(k, PackedVector2Array([
		Vector2(0.444, -0.034),
		Vector2(0.548, -0.042),
		Vector2(0.565, -0.022),
		Vector2(0.546, 0.034),
		Vector2(0.445, 0.039),
	]), -0.076, -0.069, ROST, 0.001)

	for x: float in [0.157, 0.397]:
		_schraube(
			k, Vector3(x, 0.012, -0.069),
			Vector3.FORWARD, 0.014
		)

	_box(
		k, Vector3(0.332, 0.004, 0.054),
		Vector3(0.430, 0.069, 0.018),
		GUSS, 0.004
	)

	for i: int in range(4):
		_box(
			k, Vector3(0.174 + i * 0.104, 0.004, 0.070),
			Vector3(0.028, 0.052, 0.014),
			OCKER if i == 1 else TITAN,
			0.002
		)


# ===========================================================================
# Unterschenkel
# ===========================================================================

static func _schiene(k: MeshKit) -> void:
	var l: float = SCHIENE_L

	_platte(k, PackedVector2Array([
		Vector2(-0.073, -0.034),
		Vector2(-0.040, -0.073),
		Vector2(0.047, -0.079),
		Vector2(0.134, -0.098),
		Vector2(0.450, -0.090),
		Vector2(l - 0.086, -0.052),
		Vector2(l + 0.022, -0.052),
		Vector2(l + 0.051, -0.024),
		Vector2(l + 0.051, 0.024),
		Vector2(l + 0.023, 0.052),
		Vector2(l - 0.071, 0.052),
		Vector2(0.407, 0.081),
		Vector2(0.137, 0.103),
		Vector2(0.048, 0.078),
		Vector2(-0.038, 0.073),
		Vector2(-0.073, 0.035),
	]), 0.065, 0.155, GUSS, 0.009)

	_rad(
		k, Vector3(0, 0, 0.060),
		Vector3.FORWARD, 0.061, 0.010,
		STAHL, 16
	)

	_rad(
		k, Vector3(0, 0, 0.171),
		Vector3.BACK, 0.071, 0.032,
		TITAN, 16, 0.004
	)

	_rad(
		k, Vector3(0, 0, 0.199),
		Vector3.BACK, 0.051, 0.024,
		GRAPHIT, 16, 0.003
	)

	_rad(
		k, Vector3(0, 0, 0.220),
		Vector3.BACK, 0.030, 0.018,
		BLANK, 8, 0.002
	)

	_platte(k, PackedVector2Array([
		Vector2(0.093, -0.046),
		Vector2(0.137, -0.084),
		Vector2(0.440, -0.077),
		Vector2(0.661, -0.044),
		Vector2(0.688, -0.012),
		Vector2(0.674, 0.039),
		Vector2(0.400, 0.068),
		Vector2(0.145, 0.090),
		Vector2(0.097, 0.054),
	]), 0.155, 0.183, LACK, 0.005)

	_platte(k, PackedVector2Array([
		Vector2(0.483, -0.057),
		Vector2(0.640, -0.035),
		Vector2(0.666, -0.012),
		Vector2(0.653, 0.028),
		Vector2(0.552, 0.038),
		Vector2(0.522, 0.014),
		Vector2(0.480, 0.017),
	]), 0.183, 0.192, ROST, 0.002)

	for y: float in [-0.048, 0.048]:
		_schraube(
			k, Vector3(0.164, y, 0.183),
			Vector3.BACK, 0.014
		)

	_schraube(
		k, Vector3(0.403, -0.039, 0.183),
		Vector3.BACK, 0.013
	)

	_schraube(
		k, Vector3(0.610, -0.004, 0.192),
		Vector3.BACK, 0.013
	)

	_box(
		k, Vector3(0.290, 0.019, 0.188),
		Vector3(0.116, 0.048, 0.010),
		OCKER, 0.002
	)

	for i: int in range(3):
		_box(
			k, Vector3(0.254 + i * 0.036, 0.019, 0.196),
			Vector3(0.012, 0.036, 0.006),
			GRAPHIT, 0.001
		)

	_platte(k, PackedVector2Array([
		Vector2(0.190, -0.053),
		Vector2(0.475, -0.047),
		Vector2(0.570, -0.023),
		Vector2(0.570, 0.025),
		Vector2(0.190, 0.057),
	]), 0.045, 0.065, TITAN, 0.003)

	_rad(
		k, Vector3(l, 0, 0.060),
		Vector3.FORWARD, 0.046, 0.010,
		MESSING, 14
	)

	_rad(
		k, Vector3(l, 0, 0.166),
		Vector3.BACK, 0.048, 0.022,
		EISEN, 14, 0.002
	)

	_rad(
		k, Vector3(l, 0, 0.185),
		Vector3.BACK, 0.030, 0.016,
		STAHL, 8, 0.002
	)


# ===========================================================================
# Einzelne Greifkralle
# ===========================================================================

static func _kralle(k: MeshKit) -> void:
	_platte(k, PackedVector2Array([
		Vector2(-0.046, -0.022),
		Vector2(-0.026, -0.045),
		Vector2(0.028, -0.045),
		Vector2(0.071, -0.035),
		Vector2(0.071, 0.035),
		Vector2(0.028, 0.045),
		Vector2(-0.026, 0.045),
		Vector2(-0.046, 0.022),
	]), -0.038, 0.038, EISEN, 0.005)

	_rad(
		k, Vector3(0, 0, 0.0465),
		Vector3.BACK, 0.039, 0.017,
		STAHL, 14
	)

	_rad(
		k, Vector3(0, 0, -0.049),
		Vector3.FORWARD, 0.042, 0.022,
		GRAPHIT, 14, 0.002
	)

	_rad(
		k, Vector3(0, 0, -0.068),
		Vector3.FORWARD, 0.027, 0.016,
		BLANK, 6, 0.002
	)

	_platte(k, PackedVector2Array([
		Vector2(0.071, -0.030),
		Vector2(0.116, -0.033),
		Vector2(0.144, -0.026),
		Vector2(0.144, 0.030),
		Vector2(0.111, 0.042),
		Vector2(0.071, 0.030),
	]), -0.033, 0.033, ROST, 0.003)

	for s: float in SEITEN:
		_schraube(
			k, Vector3(0.108, 0.004, s * 0.033),
			Vector3.BACK * s, 0.013
		)

	_zahn(k)


static func _zahn(k: MeshKit) -> void:
	# Querschnitte entlang +X.
	# Je Station werden Y-Mitte, halbe Höhe und halbe Breite angegeben.
	var stationen: Array[Vector4] = [
		Vector4(0.144, 0.002, 0.025, 0.026),
		Vector4(0.177, 0.008, 0.023, 0.023),
		Vector4(0.216, 0.011, 0.017, 0.017),
		Vector4(0.249, 0.007, 0.010, 0.010),
		Vector4(KRALLE_L, 0.000, 0.0025, 0.0035),
	]

	var ringe: Array[PackedVector3Array] = []

	for q: Vector4 in stationen:
		var ring: PackedVector3Array = PackedVector3Array([
			Vector3(q.x, q.y - q.z, -q.w * 0.46),
			Vector3(q.x, q.y - q.z, q.w * 0.46),
			Vector3(q.x, q.y - q.z * 0.46, q.w),
			Vector3(q.x, q.y + q.z * 0.46, q.w),
			Vector3(q.x, q.y + q.z, q.w * 0.46),
			Vector3(q.x, q.y + q.z, -q.w * 0.46),
			Vector3(q.x, q.y + q.z * 0.46, -q.w),
			Vector3(q.x, q.y - q.z * 0.46, -q.w),
		])

		ringe.push_back(ring)

	for j: int in range(ringe.size() - 1):
		var a: PackedVector3Array = ringe[j]
		var b: PackedVector3Array = ringe[j + 1]

		var mitte: Vector3 = Vector3(
			(stationen[j].x + stationen[j + 1].x) * 0.5,
			(stationen[j].y + stationen[j + 1].y) * 0.5,
			0.0
		)

		for i: int in range(8):
			var f: int = (i + 1) % 8

			var p0: Vector3 = a[i]
			var p1: Vector3 = a[f]
			var p2: Vector3 = b[f]
			var p3: Vector3 = b[i]

			var normal: Vector3 = (
				(p1 - p0).cross(p3 - p0).normalized()
			)

			var flaechenmitte: Vector3 = (
				p0 + p1 + p2 + p3
			) * 0.25

			if normal.dot(flaechenmitte - mitte) < 0.0:
				normal = -normal

			if j == ringe.size() - 2:
				_stoff(k, BLANK)
			elif i in [0, 4]:
				_stoff(k, STAHL)
			elif i in [2, 6]:
				_stoff(k, HARTMETALL)
			else:
				_stoff(k, TITAN)

			k.quad(
				k.vert(p0, normal, 0.15),
				k.vert(p1, normal, 0.15),
				k.vert(p2, normal, 0.75),
				k.vert(p3, normal, 0.75)
			)

	# Geschlossene Wurzel und tatsächliche Kontaktfläche.
	for e: int in [0, ringe.size() - 1]:
		var normal: Vector3 = (
			Vector3.LEFT if e == 0 else Vector3.RIGHT
		)

		var ring: PackedVector3Array = ringe[e]
		var mitte: Vector3 = Vector3(
			stationen[e].x, stationen[e].y, 0.0
		)

		_stoff(k, HARTMETALL if e == 0 else BLANK)

		var zentrum: int = k.vert(mitte, normal)

		for i: int in range(8):
			k.tri(
				zentrum,
				k.vert(ring[i], normal, 1.0),
				k.vert(ring[(i + 1) % 8], normal, 1.0)
			)

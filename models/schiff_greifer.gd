extends RefCounted
## Beweglicher Bergungsgreifer HBS-9.
## Alle Koordinaten beziehen sich auf die jeweilige mechanische Achse.

const OCKER := Color("dc862d")
const ORANGE := Color("b95324")
const HELL := Color("ded6bd")
const STAHL := Color("697579")
const KANTE := Color("959e9b")
const EISEN := Color("39454a")
const BAND := Color("30383b")
const GUMMI := Color("1b2326")
const TIEF := Color("10181c")
const KUPFER := Color("a66c43")
const LICHT := Color("ffe4a0")
const CHROM := Color("b9c5c6")
const ALTLACK := Color("a9652c")
const ROST := Color("82482e")


static func ids() -> PackedStringArray:
	return [
		"arm_sockel",
		"arm_ober",
		"arm_unter",
		"arm_hand",
		"arm_finger",
		"arm_ablage"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"arm_sockel": _arm_sockel(k)
		"arm_ober": _arm_ober(k)
		"arm_unter": _arm_unter(k)
		"arm_hand": _arm_hand(k)
		"arm_finger": _arm_finger(k)
		"arm_ablage": _arm_ablage(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Bauteile
# ---------------------------------------------------------------------------

## Seitenblech mit Umriss in der ZY-Ebene und Materialstaerke entlang X.
static func _wange(k: MeshKit, x: float, umriss: PackedVector2Array,
		dicke: float, fase: float) -> void:
	k.push(Vector3(x, 0, 0), Vector3(0, -90, 0))
	k.extrude(umriss, dicke, fase)
	k.pop()


static func _stange(k: MeshKit, a: Vector3, b: Vector3, radius: float,
		seiten: int = 12, fase: float = 0.004) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(radius, a.distance_to(b), seiten, fase)
	k.pop()


static func _scheibe(k: MeshKit, pos: Vector3, achse: Vector3,
		radius: float, dicke: float, seiten: int, fase: float) -> void:
	k.push_dir(pos, achse)
	k.cyl(radius, dicke, seiten, fase)
	k.pop()


## Die Unterlegscheibe wird leicht in die Montageflaeche eingelassen.
static func _schraube(k: MeshKit, pos: Vector3, n: Vector3,
		radius: float) -> void:
	k.bolt(pos - n.normalized() * radius * 0.23, n, radius)


## Lagerdeckel mit eingelassenem Sechskant und Sicherungsmarkierung.
static func _lagerdeckel(k: MeshKit, pos: Vector3, n: Vector3,
		r: float) -> void:
	k.push_dir(pos, n)
	k.mat(BAND, 0.76, 0.48)
	k.push(Vector3(0, r * 0.035, 0))
	k.cyl(r, r * 0.22, 16, r * 0.045)
	k.pop()

	k.mat(STAHL, 0.79, 0.38)
	k.push(Vector3(0, r * 0.17, 0))
	k.cyl(r * 0.76, r * 0.15, 16, r * 0.035)
	k.pop()

	k.mat(TIEF, 0.55, 0.59)
	k.push(Vector3(0, r * 0.245, 0))
	k.cyl(r * 0.47, r * 0.07, 12, 0.0)
	k.pop()

	k.mat(KANTE, 0.86, 0.34)
	k.push(Vector3(0, r * 0.30, 0))
	k.cyl(r * 0.36, r * 0.16, 6, r * 0.025)
	k.pop()

	k.mat(HELL, 0.26, 0.62)
	k.box(Vector3(r * 0.11, r * 0.06, r * 0.22),
		r * 0.012, Vector3(0, r * 0.247, r * 0.605))
	k.pop()


## Beidseitige Lager einer Gabel. Der Zwischenraum bleibt frei.
static func _gabel_lager(k: MeshKit, y: float, innen: float,
		aussen: float, radius: float) -> void:
	for s: float in [-1.0, 1.0]:
		var n := Vector3(s, 0, 0)
		var mitte := Vector3(s * (innen + aussen) * 0.5, y, 0)
		k.mat(EISEN, 0.74, 0.46)
		_scheibe(k, mitte, n, radius, aussen - innen, 20, 0.009)
		_lagerdeckel(k, Vector3(s * aussen, y, 0), n, radius * 0.82)


## Geschlossenes Gelenkauge am schmalen Ende eines Traegers.
static func _auge(k: MeshKit, breite: float, radius: float) -> void:
	k.mat(BAND, 0.77, 0.44)
	_scheibe(k, Vector3.ZERO, Vector3.RIGHT,
		radius, breite - 0.020, 20, 0.012)
	for s: float in [-1.0, 1.0]:
		var n := Vector3(s, 0, 0)
		k.mat(STAHL, 0.83, 0.36)
		_scheibe(k, n * (breite * 0.5 - 0.010), n,
			radius * 0.79, 0.020, 16, 0.004)
		k.mat(TIEF, 0.56, 0.53)
		_scheibe(k, n * (breite * 0.5 - 0.006), n,
			radius * 0.48, 0.008, 12, 0.0)


## Geschlossene, erhabene Schrift aus dem Zeichensatz des MeshKit.
## Lokale Leserichtung entlang X, Sichtseite +Z.
static func _typenschild(k: MeshKit, wort: String, hoehe: float) -> void:
	var px := hoehe / 7.0
	var breite := float(wort.length() * 6 - 1) * px
	k.mat(BAND, 0.52, 0.56)
	k.box(Vector3(breite + 0.086, hoehe + 0.054, 0.018), 0.006)
	k.mat(HELL, 0.20, 0.58)
	for ci: int in wort.length():
		var hex: String = MeshKit.FONT.get(wort[ci], "")
		if hex.is_empty():
			continue
		for cx: int in 5:
			var bits := hex.substr(cx * 2, 2).hex_to_int()
			var y := 0
			while y < 7:
				if (bits & (1 << y)) == 0:
					y += 1
					continue
				var ende := y
				while ende < 6 and (bits & (1 << (ende + 1))) != 0:
					ende += 1
				var x0 := (float(ci * 6 + cx) + 0.5) * px - breite * 0.5
				var y0 := (3.0 - float(y + ende) * 0.5) * px
				k.box(Vector3(px * 0.97, float(ende - y + 1) * px, 0.008),
					0.0, Vector3(x0, y0, 0.010))
				y = ende + 1


## Hydraulikaggregat entlang der lokalen Y-Achse.
## Die beiden Enden sitzen auf den angeschweissten Lagerboecken.
static func _hydraulik(k: MeshKit, a: Vector3, b: Vector3,
		r: float, anschluss: float) -> void:
	var laenge := a.distance_to(b)
	var hub := laenge * 0.585
	k.push_dir(a, b - a)

	k.mat(EISEN, 0.77, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, r * 0.12),
		Vector2(r * 0.65, r * 0.12),
		Vector2(r * 0.88, r * 0.42),
		Vector2(r, r * 0.72),
		Vector2(r, hub - r * 0.65),
		Vector2(r * 0.92, hub - r * 0.40),
		Vector2(r * 0.92, hub),
		Vector2(0, hub)
	]), 14)

	k.mat(ORANGE, 0.44, 0.58)
	_stange(k, Vector3(0, r * 0.95, 0),
		Vector3(0, hub - r * 1.20, 0), r * 1.035, 14, 0.007)

	k.mat(STAHL, 0.79, 0.39)
	for y: float in [r * 0.82, hub - r * 0.88]:
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			r * 1.12, r * 0.34, 14, 0.005)

	k.mat(BAND, 0.71, 0.48)
	_scheibe(k, Vector3(0, hub, 0), Vector3.UP,
		r * 1.07, r * 0.48, 14, 0.006)

	k.mat(KUPFER, 0.78, 0.39)
	_scheibe(k, Vector3(0, hub + r * 0.23, 0), Vector3.UP,
		r * 0.82, r * 0.18, 12, 0.003)

	k.mat(CHROM, 0.93, 0.22)
	_stange(k, Vector3(0, hub + r * 0.24, 0),
		Vector3(0, laenge - r * 0.36, 0), r * 0.52, 14, 0.004)

	k.mat(EISEN, 0.76, 0.45)
	_stange(k, Vector3(0, laenge - r * 0.86, 0),
		Vector3(0, laenge - r * 0.12, 0), r * 0.68, 12, 0.005)

	for y: float in [0.0, laenge]:
		k.mat(BAND, 0.74, 0.46)
		_scheibe(k, Vector3(0, y, 0), Vector3.RIGHT,
			r * 0.79, r * 2.48, 12, 0.006)
		k.mat(KANTE, 0.84, 0.32)
		for s: float in [-1.0, 1.0]:
			_scheibe(k, Vector3(s * r * 1.25, y, 0), Vector3.RIGHT,
				r * 0.44, r * 0.20, 6, 0.003)

	# Starre Ruecklaufleitung mit zwei Winkelverschraubungen.
	var z := anschluss * r * 1.27
	var y1 := r * 1.42
	var y2 := hub - r * 1.64
	k.mat(KUPFER, 0.77, 0.44)
	for y: float in [y1, y2]:
		_stange(k, Vector3(0, y, anschluss * r * 0.89),
			Vector3(0, y, z), r * 0.245, 6, 0.003)
	k.mat(STAHL, 0.81, 0.39)
	k.tube(PackedVector3Array([
		Vector3(0, y1, z * 0.95),
		Vector3(0, y1 + r * 0.16, z),
		Vector3(0, y2 - r * 0.16, z),
		Vector3(0, y2, z * 0.95)
	]), r * 0.123, 8, true)
	k.pop()


static func _schlauch(k: MeshKit, punkte: PackedVector3Array,
		radius: float) -> void:
	k.mat(GUMMI, 0.08, 0.83)
	k.tube(MeshKit.smooth_points(punkte, 3), radius, 8, true)
	var ende := punkte.size() - 1
	k.mat(KUPFER, 0.76, 0.43)
	for i: int in [0, ende]:
		var j := 1 if i == 0 else ende - 1
		var d := (punkte[j] - punkte[i]).normalized()
		_stange(k, punkte[i] - d * radius * 0.3,
			punkte[i] + d * radius * 2.5, radius * 1.47, 8, 0.003)


# ---------------------------------------------------------------------------
# Sockel, Drehachse Y, Montageebene y = 0
# ---------------------------------------------------------------------------

static func _arm_sockel(k: MeshKit) -> void:
	# Bei 24 Segmenten liegen die vier Hauptrichtungen genau auf R = 0.65.
	k.mat(EISEN, 0.76, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.626, 0),
		Vector2(0.650, 0.018),
		Vector2(0.650, 0.073),
		Vector2(0.636, 0.089),
		Vector2(0.550, 0.089),
		Vector2(0.531, 0.111),
		Vector2(0.531, 0.147),
		Vector2(0, 0.147)
	]), 24)

	k.mat(KANTE, 0.83, 0.35)
	for i: int in 16:
		var winkel := TAU * float(i) / 16.0
		var p := Vector3(cos(winkel) * 0.591, 0.089, sin(winkel) * 0.591)
		_schraube(k, p, Vector3.UP, 0.023)

	# Geschlossener Zahnkranz mit breiten, angefasten Zaehnen.
	k.mat(BAND, 0.80, 0.42)
	k.push(Vector3(0, 0.169, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.gear_outline(0.598, 0.546, 36), 0.091, 0.005, 12.0)
	k.pop()

	k.mat(STAHL, 0.84, 0.36)
	_scheibe(k, Vector3(0, 0.226, 0), Vector3.UP,
		0.531, 0.038, 24, 0.006)

	k.mat(OCKER, 0.42, 0.55)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.237),
		Vector2(0.515, 0.237),
		Vector2(0.535, 0.252),
		Vector2(0.535, 0.291),
		Vector2(0.483, 0.353),
		Vector2(0.457, 0.367),
		Vector2(0, 0.367)
	]), 24)

	k.mat(ORANGE, 0.46, 0.57)
	_scheibe(k, Vector3(0, 0.292, 0), Vector3.UP,
		0.540, 0.023, 24, 0.004)

	# Die Innenflaechen der beiden Wangen liegen bei x = +/-0.22.
	var blech := PackedVector2Array([
		Vector2(-0.299, 0.333),
		Vector2(-0.283, 0.453),
		Vector2(-0.221, 0.675),
		Vector2(-0.183, 0.829),
		Vector2(-0.121, 0.927),
		Vector2(-0.068, 0.958),
		Vector2(0.077, 0.958),
		Vector2(0.150, 0.902),
		Vector2(0.192, 0.808),
		Vector2(0.245, 0.586),
		Vector2(0.313, 0.383),
		Vector2(0.300, 0.333)
	])
	for s: float in [-1.0, 1.0]:
		k.mat(OCKER, 0.44, 0.55)
		_wange(k, s * 0.292, blech, 0.144, 0.015)

		k.mat(ORANGE, 0.48, 0.57)
		_wange(k, s * 0.368, PackedVector2Array([
			Vector2(-0.251, 0.375),
			Vector2(-0.223, 0.484),
			Vector2(-0.140, 0.693),
			Vector2(-0.078, 0.713),
			Vector2(-0.111, 0.544),
			Vector2(-0.112, 0.401)
		]), 0.030, 0.006)

		# Ausgesteifte Fuesse der Gabel.
		k.mat(EISEN, 0.70, 0.49)
		for z: float in [-0.157, 0.157]:
			k.push(Vector3(0, 0, z))
			k.extrude(PackedVector2Array([
				Vector2(s * 0.346, 0.349),
				Vector2(s * 0.443, 0.349),
				Vector2(s * 0.432, 0.395),
				Vector2(s * 0.348, 0.581)
			]), 0.046, 0.006)
			k.pop()

		k.mat(KANTE, 0.81, 0.38)
		for z: float in [-0.186, 0.186]:
			_schraube(k, Vector3(s * 0.364, 0.462, z),
				Vector3(s, 0, 0), 0.017)

	_gabel_lager(k, 0.8, 0.220, 0.377, 0.169)

	# Schmierverteiler an der Rueckseite des Drehkranzes.
	k.mat(BAND, 0.71, 0.48)
	k.box(Vector3(0.281, 0.093, 0.117), 0.013, Vector3(0, 0.378, 0.335))
	k.mat(STAHL, 0.77, 0.42)
	k.box(Vector3(0.235, 0.063, 0.026), 0.005, Vector3(0, 0.378, 0.395))

	for s: float in [-1.0, 1.0]:
		k.mat(KUPFER, 0.74, 0.44)
		_scheibe(k, Vector3(s * 0.086, 0.378, 0.413),
			Vector3.BACK, 0.021, 0.030, 6, 0.003)
		k.mat(GUMMI, 0.09, 0.83)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(s * 0.086, 0.378, 0.421),
			Vector3(s * 0.116, 0.416, 0.445),
			Vector3(s * 0.202, 0.488, 0.360),
			Vector3(s * 0.286, 0.518, 0.246),
			Vector3(s * 0.286, 0.525, 0.202)
		]), 3), 0.012, 7, true)


# ---------------------------------------------------------------------------
# Oberarm, X-Achsen bei y = 0 und y = 3.0
# ---------------------------------------------------------------------------

static func _arm_ober(k: MeshKit) -> void:
	_auge(k, 0.420, 0.201)

	# Massiver Uebergang vom Lager in den geschweissten Kastentraeger.
	k.mat(OCKER, 0.43, 0.54)
	_wange(k, 0.0, PackedVector2Array([
		Vector2(-0.172, -0.035),
		Vector2(-0.199, 0.113),
		Vector2(-0.222, 0.326),
		Vector2(-0.207, 0.527),
		Vector2(0.203, 0.527),
		Vector2(0.224, 0.343),
		Vector2(0.209, 0.166),
		Vector2(0.157, -0.047)
	]), 0.362, 0.022)

	# Zwei durchgehende Gurte und drei offene, gerundete Fenster.
	for s: float in [-1.0, 1.0]:
		k.mat(OCKER, 0.42, 0.54)
		k.box(Vector3(0.378, 2.164, 0.081), 0.014,
			Vector3(0, 1.506, s * 0.181))

		k.mat(ORANGE, 0.46, 0.58)
		k.box(Vector3(0.264, 1.942, 0.023), 0.007,
			Vector3(0, 1.489, s * 0.223))

		for j: int in 3:
			var y := 0.841 + float(j) * 0.661
			k.push(Vector3(s * 0.159, y, 0), Vector3(0, -90, 0))
			k.mat(OCKER, 0.45, 0.54)
			k.frame(MeshKit.round_rect(0.371, 0.678, 0.045, 3),
				MeshKit.round_rect(0.228, 0.444, 0.071, 3), 0.057)
			k.pop()

			# Eingefasste Innenkante der Durchbrueche.
			k.push(Vector3(s * 0.188, y, 0), Vector3(0, -90, 0))
			k.mat(EISEN, 0.72, 0.49)
			k.frame(MeshKit.round_rect(0.258, 0.474, 0.086, 3),
				MeshKit.round_rect(0.221, 0.437, 0.068, 3), 0.016)
			k.pop()

	# Querschotte verbinden beide Wangen, ohne die Fenster auszufuellen.
	k.mat(EISEN, 0.72, 0.49)
	for y: float in [0.521, 1.172, 1.833, 2.493]:
		k.box(Vector3(0.323, 0.066, 0.338), 0.008, Vector3(0, y, 0))

	# Schild auf dem vorderen Gurt, von -Z lesbar.
	k.push(Vector3(0, 1.469, -0.237), Vector3(0, 180, 90))
	_typenschild(k, "HBS-9", 0.115)
	k.pop()

	k.mat(KANTE, 0.81, 0.37)
	for y: float in [1.207, 1.731]:
		_schraube(k, Vector3(0, y, -0.246), Vector3.FORWARD, 0.010)

	# Konischer Gabelansatz und offene Gabel mit 0.36 m lichter Weite.
	k.mat(ORANGE, 0.45, 0.57)
	_wange(k, 0.0, PackedVector2Array([
		Vector2(-0.219, 2.408),
		Vector2(-0.231, 2.529),
		Vector2(-0.199, 2.668),
		Vector2(0.188, 2.668),
		Vector2(0.232, 2.542),
		Vector2(0.220, 2.408)
	]), 0.388, 0.016)

	var gabel := PackedVector2Array([
		Vector2(-0.196, 2.469),
		Vector2(-0.222, 2.613),
		Vector2(-0.195, 2.814),
		Vector2(-0.166, 3.028),
		Vector2(-0.125, 3.108),
		Vector2(-0.055, 3.151),
		Vector2(0.061, 3.151),
		Vector2(0.139, 3.096),
		Vector2(0.169, 3.016),
		Vector2(0.202, 2.772),
		Vector2(0.223, 2.590),
		Vector2(0.190, 2.469)
	])
	for s: float in [-1.0, 1.0]:
		k.mat(OCKER, 0.43, 0.55)
		_wange(k, s * 0.236, gabel, 0.112, 0.013)

		k.mat(ALTLACK, 0.50, 0.63)
		_wange(k, s * 0.292, PackedVector2Array([
			Vector2(-0.169, 2.535),
			Vector2(-0.157, 2.681),
			Vector2(-0.109, 2.837),
			Vector2(-0.050, 2.834),
			Vector2(-0.074, 2.550)
		]), 0.023, 0.005)

		k.mat(KANTE, 0.81, 0.37)
		for z: float in [-0.121, 0.121]:
			_schraube(k, Vector3(s * 0.292, 2.611, z),
				Vector3(s, 0, 0), 0.015)

	_gabel_lager(k, 3.0, 0.180, 0.302, 0.153)

	# Doppelwandige Zylinderboecke an der Rueckseite.
	for y: float in [0.382, 2.536]:
		for s: float in [-1.0, 1.0]:
			k.mat(EISEN, 0.71, 0.47)
			k.push(Vector3(0, y, 0))
			_wange(k, s * 0.108, PackedVector2Array([
				Vector2(0.167, -0.132),
				Vector2(0.315, -0.091),
				Vector2(0.411, -0.058),
				Vector2(0.428, 0.018),
				Vector2(0.402, 0.072),
				Vector2(0.312, 0.094),
				Vector2(0.175, 0.131)
			]), 0.045, 0.007)
			k.pop()

	_hydraulik(k, Vector3(0, 0.382, 0.363),
		Vector3(0, 2.536, 0.363), 0.094, 1.0)

	# Druck- und Ruecklaufschlauch mit Entlastungsschlaufen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.151
		_schlauch(k, PackedVector3Array([
			Vector3(s * 0.109, 0.487, 0.235),
			Vector3(x, 0.538, 0.303),
			Vector3(s * 0.178, 0.709, 0.344),
			Vector3(s * 0.172, 1.017, 0.321),
			Vector3(s * 0.164, 1.686, 0.307),
			Vector3(s * 0.176, 2.096, 0.325),
			Vector3(s * 0.166, 2.303, 0.353),
			Vector3(s * 0.117, 2.442, 0.263),
			Vector3(s * 0.104, 2.475, 0.219)
		]), 0.018)

		for y: float in [0.973, 1.732, 2.119]:
			k.mat(STAHL, 0.77, 0.43)
			k.box(Vector3(0.057, 0.045, 0.136), 0.007,
				Vector3(s * 0.167, y, 0.269))

	# Protektoren an den beiden vorderen Gurtenden.
	for y: float in [0.602, 2.341]:
		k.mat(BAND, 0.70, 0.52)
		k.box(Vector3(0.336, 0.095, 0.027), 0.007,
			Vector3(0, y, -0.233))
		k.mat(HELL, 0.26, 0.62)
		for x: float in [-0.092, 0.0, 0.092]:
			k.push(Vector3(x, y, -0.248), Vector3(0, 0, -29))
			k.box(Vector3(0.033, 0.078, 0.009), 0.002)
			k.pop()


# ---------------------------------------------------------------------------
# Unterarm, X-Achse bei y = 0, Flanschflaeche bei y = 2.7
# ---------------------------------------------------------------------------

static func _arm_unter(k: MeshKit) -> void:
	_auge(k, 0.340, 0.166)

	k.mat(OCKER, 0.42, 0.54)
	_wange(k, 0.0, PackedVector2Array([
		Vector2(-0.144, -0.046),
		Vector2(-0.185, 0.146),
		Vector2(-0.195, 0.309),
		Vector2(-0.169, 0.635),
		Vector2(-0.137, 1.189),
		Vector2(-0.119, 1.648),
		Vector2(-0.104, 1.878),
		Vector2(0.103, 1.878),
		Vector2(0.133, 1.391),
		Vector2(0.168, 0.731),
		Vector2(0.194, 0.339),
		Vector2(0.175, 0.132),
		Vector2(0.139, -0.048)
	]), 0.292, 0.017)

	# Seitlich aufgedoppelte Schubplatten mit langen offenen Fenstern.
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.45, 0.56)
		_wange(k, s * 0.147, PackedVector2Array([
			Vector2(-0.150, 0.226),
			Vector2(-0.140, 0.518),
			Vector2(-0.086, 1.576),
			Vector2(-0.040, 1.715),
			Vector2(0.066, 1.643),
			Vector2(0.109, 0.919),
			Vector2(0.151, 0.345),
			Vector2(0.111, 0.218)
		]), 0.026, 0.007)

		k.push(Vector3(s * 0.161, 0.936, 0), Vector3(0, -90, 0))
		k.mat(BAND, 0.68, 0.51)
		k.frame(MeshKit.round_rect(0.179, 1.035, 0.069, 3),
			MeshKit.round_rect(0.113, 0.939, 0.046, 3), 0.018)
		k.pop()

		k.mat(EISEN, 0.68, 0.54)
		_wange(k, s * 0.160, PackedVector2Array([
			Vector2(-0.052, 0.523),
			Vector2(-0.042, 1.354),
			Vector2(0.039, 1.354),
			Vector2(0.051, 0.523)
		]), 0.009, 0.002)

		k.mat(KANTE, 0.82, 0.37)
		for y: float in [0.313, 1.538]:
			_schraube(k, Vector3(s * 0.160, y, 0),
				Vector3(s, 0, 0), 0.014)

	# Rueckengurt mit Wartungsdeckel und Haltegriff.
	k.mat(ALTLACK, 0.46, 0.62)
	_wange(k, 0.0, PackedVector2Array([
		Vector2(0.162, 0.294),
		Vector2(0.199, 0.294),
		Vector2(0.154, 1.188),
		Vector2(0.125, 1.642),
		Vector2(0.105, 1.642),
		Vector2(0.139, 0.767)
	]), 0.211, 0.006)

	k.mat(EISEN, 0.75, 0.46)
	k.push(Vector3(0, 0.744, 0.179), Vector3(-3.2, 0, 0))
	k.box(Vector3(0.188, 0.384, 0.029), 0.011)
	k.mat(KANTE, 0.81, 0.38)
	for x: float in [-0.069, 0.069]:
		for y: float in [-0.152, 0.152]:
			_schraube(k, Vector3(x, y, 0.0145), Vector3.BACK, 0.010)
	k.mat(STAHL, 0.77, 0.41)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.055, -0.065, 0.010),
		Vector3(-0.055, -0.065, 0.050),
		Vector3(-0.039, -0.052, 0.065),
		Vector3(0.039, 0.052, 0.065),
		Vector3(0.055, 0.065, 0.050),
		Vector3(0.055, 0.065, 0.010)
	]), 3), 0.009, 8, true)
	k.pop()

	# Geschuetzte Stirn des Teleskopkastens.
	k.mat(EISEN, 0.75, 0.45)
	k.box(Vector3(0.322, 0.181, 0.288), 0.021, Vector3(0, 1.783, 0))
	k.mat(ORANGE, 0.48, 0.57)
	k.box(Vector3(0.333, 0.070, 0.301), 0.012, Vector3(0, 1.779, 0))
	k.mat(GUMMI, 0.09, 0.81)
	k.box(Vector3(0.270, 0.056, 0.235), 0.012, Vector3(0, 1.882, 0))

	# Ausfahrender, schmalerer Vierkant mit blanken Fuehrungsleisten.
	k.mat(STAHL, 0.80, 0.39)
	k.box(Vector3(0.224, 0.684, 0.194), 0.018, Vector3(0, 2.201, 0))
	for s: float in [-1.0, 1.0]:
		k.mat(KANTE, 0.86, 0.31)
		k.box(Vector3(0.016, 0.572, 0.081), 0.004,
			Vector3(s * 0.112, 2.208, 0))
		k.mat(BAND, 0.67, 0.52)
		k.box(Vector3(0.084, 0.545, 0.015), 0.004,
			Vector3(0, 2.199, s * 0.097))

	# Boecke und Arbeitszylinder auf -Z.
	for y: float in [0.307, 2.381]:
		var z0 := -0.151 if y < 1.0 else -0.072
		for s: float in [-1.0, 1.0]:
			k.mat(EISEN, 0.72, 0.48)
			k.push(Vector3(0, y, 0))
			_wange(k, s * 0.082, PackedVector2Array([
				Vector2(z0, -0.109),
				Vector2(-0.303, -0.067),
				Vector2(-0.335, -0.036),
				Vector2(-0.335, 0.038),
				Vector2(-0.284, 0.076),
				Vector2(z0, 0.110)
			]), 0.037, 0.006)
			k.pop()

	_hydraulik(k, Vector3(0, 0.307, -0.277),
		Vector3(0, 2.381, -0.277), 0.072, -1.0)

	for s: float in [-1.0, 1.0]:
		_schlauch(k, PackedVector3Array([
			Vector3(s * 0.105, 0.205, -0.157),
			Vector3(s * 0.132, 0.337, -0.241),
			Vector3(s * 0.139, 0.562, -0.247),
			Vector3(s * 0.134, 1.097, -0.208),
			Vector3(s * 0.128, 1.507, -0.194),
			Vector3(s * 0.126, 1.681, -0.203),
			Vector3(s * 0.106, 1.754, -0.136)
		]), 0.014)

		k.mat(STAHL, 0.75, 0.46)
		for y: float in [0.611, 1.386]:
			k.box(Vector3(0.042, 0.046, 0.102), 0.006,
				Vector3(s * 0.133, y, -0.192))

	# Drehanschluss, exakt 0.30 m Durchmesser an der oberen Dichtflaeche.
	k.mat(EISEN, 0.78, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, 2.483),
		Vector2(0.119, 2.483),
		Vector2(0.137, 2.512),
		Vector2(0.137, 2.564),
		Vector2(0.119, 2.585),
		Vector2(0.115, 2.630),
		Vector2(0, 2.630)
	]), 20)

	k.mat(KUPFER, 0.76, 0.43)
	_scheibe(k, Vector3(0, 2.596, 0), Vector3.UP,
		0.123, 0.020, 20, 0.003)
	k.mat(BAND, 0.73, 0.46)
	_scheibe(k, Vector3(0, 2.634, 0), Vector3.UP,
		0.138, 0.043, 20, 0.005)
	k.mat(STAHL, 0.82, 0.36)
	_scheibe(k, Vector3(0, 2.673, 0), Vector3.UP,
		0.150, 0.054, 20, 0.006)

	k.mat(KANTE, 0.83, 0.35)
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var n := Vector3(cos(a), 0, sin(a))
		_schraube(k, Vector3(0, 2.538, 0) + n * 0.135,
			n, 0.010)


# ---------------------------------------------------------------------------
# Hand, Ursprung in der unteren Flanschflaeche
# ---------------------------------------------------------------------------

static func _arm_hand(k: MeshKit) -> void:
	# Koaxiales Drehgelenk und gekapseltes Axiallager.
	k.mat(STAHL, 0.82, 0.37)
	_scheibe(k, Vector3(0, 0.022, 0), Vector3.UP,
		0.150, 0.044, 20, 0.005)
	k.mat(BAND, 0.75, 0.44)
	_scheibe(k, Vector3(0, 0.063, 0), Vector3.UP,
		0.133, 0.056, 20, 0.006)
	k.mat(KUPFER, 0.77, 0.42)
	_scheibe(k, Vector3(0, 0.086, 0), Vector3.UP,
		0.138, 0.015, 20, 0.002)
	k.mat(EISEN, 0.75, 0.45)
	_scheibe(k, Vector3(0, 0.112, 0), Vector3.UP,
		0.157, 0.048, 20, 0.006)
	k.mat(ORANGE, 0.45, 0.57)
	_scheibe(k, Vector3(0, 0.145, 0), Vector3.UP,
		0.173, 0.046, 20, 0.007)

	# Handflaeche mit schraeg ansteigenden Schultern.
	k.mat(OCKER, 0.43, 0.55)
	k.extrude(PackedVector2Array([
		Vector2(-0.148, 0.123),
		Vector2(-0.221, 0.160),
		Vector2(-0.282, 0.214),
		Vector2(-0.300, 0.258),
		Vector2(-0.300, 0.302),
		Vector2(-0.252, 0.324),
		Vector2(-0.158, 0.337),
		Vector2(-0.111, 0.378),
		Vector2(0.111, 0.378),
		Vector2(0.158, 0.337),
		Vector2(0.252, 0.324),
		Vector2(0.300, 0.302),
		Vector2(0.300, 0.258),
		Vector2(0.282, 0.214),
		Vector2(0.221, 0.160),
		Vector2(0.148, 0.123)
	]), 0.352, 0.016)

	# Gabelwangen beginnen bei |z| = 0.134.
	# Dazwischen verbleiben 8 mm Spiel fuer den 0.26 m breiten Finger.
	for s: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			k.push(Vector3(0, 0, f * 0.161))
			k.mat(ORANGE, 0.47, 0.56)
			k.extrude(PackedVector2Array([
				Vector2(s * 0.128, 0.249),
				Vector2(s * 0.274, 0.242),
				Vector2(s * 0.298, 0.278),
				Vector2(s * 0.300, 0.455),
				Vector2(s * 0.283, 0.489),
				Vector2(s * 0.247, 0.500),
				Vector2(s * 0.210, 0.491),
				Vector2(s * 0.180, 0.456),
				Vector2(s * 0.166, 0.369)
			]), 0.054, 0.007)
			k.pop()

			var n := Vector3(0, 0, f)
			var p := Vector3(s * 0.260, 0.420, f * 0.186)
			k.mat(BAND, 0.75, 0.45)
			_scheibe(k, p, n, 0.040, 0.021, 16, 0.004)
			k.mat(STAHL, 0.80, 0.38)
			_scheibe(k, p + n * 0.012, n, 0.031, 0.012, 12, 0.002)
			k.mat(KANTE, 0.85, 0.32)
			_scheibe(k, p + n * 0.019, n, 0.018, 0.010, 6, 0.0015)

			k.mat(KANTE, 0.79, 0.39)
			_schraube(k, Vector3(s * 0.226, 0.292, f * 0.188),
				n, 0.011)

	# Mittlerer Steg mit druckfestem Arbeitslicht.
	k.mat(EISEN, 0.72, 0.47)
	k.box(Vector3(0.229, 0.156, 0.363), 0.019,
		Vector3(0, 0.297, 0))

	k.mat(BAND, 0.69, 0.52)
	k.box(Vector3(0.202, 0.107, 0.033), 0.009,
		Vector3(0, 0.301, -0.182))

	k.mat(STAHL, 0.78, 0.40)
	k.push(Vector3(0, 0.301, -0.198))
	k.frame(MeshKit.round_rect(0.175, 0.082, 0.020, 3),
		MeshKit.round_rect(0.145, 0.055, 0.013, 3), 0.022)
	k.pop()

	k.mat(LICHT, 0.10, 0.24, 0.94)
	k.box(Vector3(0.148, 0.059, 0.017), 0.005,
		Vector3(0, 0.301, -0.199))

	k.mat(EISEN, 0.73, 0.46)
	for x: float in [-0.041, 0.041]:
		k.box(Vector3(0.008, 0.069, 0.008), 0.0015,
			Vector3(x, 0.301, -0.206))

	# Rueckseitiger Anschlussdeckel mit zentralem Steckverbinder.
	k.mat(BAND, 0.69, 0.51)
	k.box(Vector3(0.196, 0.129, 0.022), 0.008,
		Vector3(0, 0.288, 0.183))
	k.mat(STAHL, 0.78, 0.39)
	_scheibe(k, Vector3(0, 0.287, 0.195), Vector3.BACK,
		0.045, 0.018, 12, 0.003)
	k.mat(KUPFER, 0.76, 0.43)
	_scheibe(k, Vector3(0, 0.287, 0.203), Vector3.BACK,
		0.029, 0.012, 8, 0.002)
	k.mat(TIEF, 0.25, 0.72)
	_scheibe(k, Vector3(0, 0.287, 0.207), Vector3.BACK,
		0.018, 0.006, 12, 0.001)

	k.mat(KANTE, 0.81, 0.37)
	for x: float in [-0.072, 0.072]:
		for y: float in [0.245, 0.331]:
			_schraube(k, Vector3(x, y, 0.194), Vector3.BACK, 0.009)

	# Gekapselte Leitungen zu den beiden Fingerantrieben.
	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.08, 0.83)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(s * 0.068, 0.362, 0.058),
			Vector3(s * 0.096, 0.394, 0.066),
			Vector3(s * 0.135, 0.407, 0.095),
			Vector3(s * 0.169, 0.400, 0.129),
			Vector3(s * 0.192, 0.395, 0.151)
		]), 3), 0.011, 8, true)
		k.mat(KUPFER, 0.76, 0.44)
		_stange(k, Vector3(s * 0.065, 0.352, 0.058),
			Vector3(s * 0.082, 0.380, 0.061), 0.016, 6, 0.002)


# ---------------------------------------------------------------------------
# Rechter Greiffinger, lokale Z-Achse durch den Ursprung
# ---------------------------------------------------------------------------

static func _arm_finger(k: MeshKit) -> void:
	# Gekruemmter Schmiedekoerper mit abgeflachtem Aussenbogen.
	# Der groesste X-Wert liegt am Knick bei (0.20, 0.40).
	k.mat(OCKER, 0.45, 0.54)
	k.extrude(PackedVector2Array([
		Vector2(-0.068, -0.032),
		Vector2(-0.040, -0.068),
		Vector2(0.021, -0.077),
		Vector2(0.068, -0.046),
		Vector2(0.095, 0.039),
		Vector2(0.132, 0.148),
		Vector2(0.183, 0.291),
		Vector2(0.200, 0.400),
		Vector2(0.189, 0.493),
		Vector2(0.150, 0.614),
		Vector2(0.087, 0.729),
		Vector2(0.010, 0.835),
		Vector2(-0.047, 0.890),
		Vector2(-0.100, 0.881),
		Vector2(-0.119, 0.839),
		Vector2(-0.084, 0.774),
		Vector2(-0.020, 0.674),
		Vector2(0.026, 0.573),
		Vector2(0.058, 0.463),
		Vector2(0.063, 0.383),
		Vector2(0.045, 0.295),
		Vector2(0.008, 0.190),
		Vector2(-0.042, 0.104),
		Vector2(-0.074, 0.043)
	]), 0.202, 0.012, 26.0)

	# Das geschlossene Lagerauge endet exakt bei z = +/-0.13.
	k.mat(BAND, 0.76, 0.45)
	_scheibe(k, Vector3.ZERO, Vector3.BACK, 0.082, 0.232, 20, 0.008)

	for s: float in [-1.0, 1.0]:
		var n := Vector3(0, 0, s)
		k.mat(STAHL, 0.82, 0.36)
		_scheibe(k, n * 0.119, n, 0.063, 0.022, 16, 0.004)
		k.mat(TIEF, 0.57, 0.53)
		_scheibe(k, n * 0.126, n, 0.036, 0.006, 14, 0.001)
		k.mat(KUPFER, 0.76, 0.41)
		k.push(n * 0.124, Vector3(90, 0, 0))
		k.lathe(PackedVector2Array([
			Vector2(0.036, -0.004),
			Vector2(0.046, -0.004),
			Vector2(0.046, 0.004),
			Vector2(0.036, 0.004),
			Vector2(0.036, -0.004)
		]), 16)
		k.pop()

		# Seitliche Verstaerkungsrippen folgen dem Lastpfad bis zur Spitze.
		k.push(Vector3(0, 0, s * 0.102))
		k.mat(ORANGE, 0.49, 0.56)
		k.extrude(PackedVector2Array([
			Vector2(0.015, 0.080),
			Vector2(0.066, 0.082),
			Vector2(0.116, 0.213),
			Vector2(0.166, 0.354),
			Vector2(0.168, 0.430),
			Vector2(0.142, 0.541),
			Vector2(0.083, 0.667),
			Vector2(0.005, 0.788),
			Vector2(-0.049, 0.835),
			Vector2(-0.060, 0.804),
			Vector2(0.003, 0.706),
			Vector2(0.072, 0.558),
			Vector2(0.099, 0.432),
			Vector2(0.096, 0.349),
			Vector2(0.057, 0.210)
		]), 0.022, 0.005)
		k.pop()

		k.mat(EISEN, 0.72, 0.49)
		k.push(Vector3(0.132, 0.409, s * 0.113), Vector3(0, 0, -4))
		k.frame(MeshKit.round_rect(0.056, 0.174, 0.024, 3),
			MeshKit.round_rect(0.034, 0.146, 0.015, 3), 0.012)
		k.pop()

		k.mat(KANTE, 0.82, 0.37)
		for p: Vector2 in [
			Vector2(0.075, 0.182),
			Vector2(0.120, 0.530),
			Vector2(0.033, 0.712)
		]:
			_schraube(k, Vector3(p.x, p.y, s * 0.113), n, 0.010)

	# Stahltraeger der auswechselbaren inneren Gummibacke.
	k.mat(EISEN, 0.73, 0.49)
	k.extrude(PackedVector2Array([
		Vector2(0.037, 0.313),
		Vector2(0.083, 0.336),
		Vector2(0.083, 0.443),
		Vector2(0.049, 0.578),
		Vector2(-0.002, 0.696),
		Vector2(-0.058, 0.773),
		Vector2(-0.091, 0.758),
		Vector2(-0.052, 0.665),
		Vector2(-0.009, 0.554),
		Vector2(0.024, 0.436)
	]), 0.224, 0.007)

	k.mat(GUMMI, 0.07, 0.86)
	k.extrude(PackedVector2Array([
		Vector2(0.013, 0.334),
		Vector2(0.052, 0.333),
		Vector2(0.050, 0.441),
		Vector2(0.019, 0.564),
		Vector2(-0.031, 0.682),
		Vector2(-0.078, 0.762),
		Vector2(-0.112, 0.742),
		Vector2(-0.076, 0.660),
		Vector2(-0.032, 0.546),
		Vector2(0.002, 0.430)
	]), 0.238, 0.006)

	# Quer zur Greifrichtung verlaufende, einzeln gefaste Gummirippen.
	var kontakt := PackedVector2Array([
		Vector2(0.013, 0.345),
		Vector2(0.002, 0.430),
		Vector2(-0.032, 0.546),
		Vector2(-0.076, 0.660),
		Vector2(-0.108, 0.734)
	])
	for i: int in 4:
		var a := kontakt[i]
		var b := kontakt[i + 1]
		var d := (b - a).normalized()
		var winkel := rad_to_deg(atan2(-d.x, d.y))
		for j: int in 3:
			var p := a.lerp(b, (float(j) + 0.5) / 3.0)
			k.push(Vector3(p.x, p.y, 0), Vector3(0, 0, winkel))
			k.mat(Color("293236"), 0.08, 0.80)
			k.box(Vector3(0.023, 0.020, 0.246), 0.004,
				Vector3(-0.004, 0, 0))
			k.pop()

	# Blank geschliffener, austauschbarer Endschuh.
	k.mat(STAHL, 0.83, 0.35)
	k.extrude(PackedVector2Array([
		Vector2(-0.069, 0.774),
		Vector2(-0.025, 0.779),
		Vector2(0.015, 0.815),
		Vector2(-0.024, 0.873),
		Vector2(-0.076, 0.925),
		Vector2(-0.120, 0.950),
		Vector2(-0.148, 0.933),
		Vector2(-0.155, 0.902),
		Vector2(-0.119, 0.844)
	]), 0.230, 0.008)

	k.mat(CHROM, 0.90, 0.27)
	k.extrude(PackedVector2Array([
		Vector2(-0.115, 0.859),
		Vector2(-0.097, 0.879),
		Vector2(-0.105, 0.917),
		Vector2(-0.120, 0.950),
		Vector2(-0.148, 0.933),
		Vector2(-0.159, 0.904)
	]), 0.242, 0.005)

	for s: float in [-1.0, 1.0]:
		k.mat(BAND, 0.72, 0.47)
		_scheibe(k, Vector3(-0.066, 0.837, s * 0.115),
			Vector3.BACK, 0.022, 0.010, 12, 0.002)
		k.mat(KANTE, 0.86, 0.32)
		_scheibe(k, Vector3(-0.066, 0.837, s * 0.121),
			Vector3.BACK, 0.014, 0.009, 6, 0.002)


# ---------------------------------------------------------------------------
# Ablagebock, 1.0 x 0.5 x 0.5 m, Montageebene y = 0
# ---------------------------------------------------------------------------

static func _arm_ablage(k: MeshKit) -> void:
	# Durchgehende, gefaste Grundplatte mit vier Montagepunkten.
	k.mat(EISEN, 0.76, 0.48)
	k.box(Vector3(1.0, 0.069, 0.5), 0.013, Vector3(0, 0.0345, 0))
	k.mat(STAHL, 0.78, 0.41)
	k.box(Vector3(0.788, 0.044, 0.396), 0.009, Vector3(0, 0.078, 0))

	for s: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			var p := Vector3(s * 0.438, 0.069, f * 0.172)
			k.mat(BAND, 0.72, 0.50)
			_scheibe(k, p + Vector3.UP * 0.004, Vector3.UP,
				0.041, 0.012, 12, 0.002)
			k.mat(KANTE, 0.83, 0.36)
			_schraube(k, p + Vector3.UP * 0.010, Vector3.UP, 0.024)

	# Zwei tragende Portalbleche mit Durchbruechen.
	var aussen := PackedVector2Array([
		Vector2(-0.386, 0.088),
		Vector2(-0.382, 0.176),
		Vector2(-0.347, 0.291),
		Vector2(-0.312, 0.400),
		Vector2(-0.253, 0.438),
		Vector2(-0.183, 0.356),
		Vector2(-0.111, 0.296),
		Vector2(0.111, 0.296),
		Vector2(0.183, 0.356),
		Vector2(0.253, 0.438),
		Vector2(0.312, 0.400),
		Vector2(0.347, 0.291),
		Vector2(0.382, 0.176),
		Vector2(0.386, 0.088)
	])
	var innen := PackedVector2Array([
		Vector2(-0.291, 0.143),
		Vector2(-0.290, 0.172),
		Vector2(-0.271, 0.222),
		Vector2(-0.242, 0.272),
		Vector2(-0.212, 0.286),
		Vector2(-0.175, 0.251),
		Vector2(-0.106, 0.220),
		Vector2(0.106, 0.220),
		Vector2(0.175, 0.251),
		Vector2(0.212, 0.286),
		Vector2(0.242, 0.272),
		Vector2(0.271, 0.222),
		Vector2(0.290, 0.172),
		Vector2(0.291, 0.143)
	])
	for f: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, f * 0.151))
		k.mat(OCKER, 0.45, 0.55)
		k.frame(aussen, innen, 0.072)
		k.pop()

		k.mat(ORANGE, 0.48, 0.57)
		k.box(Vector3(0.734, 0.046, 0.027), 0.006,
			Vector3(0, 0.115, f * 0.188))

		for s: float in [-1.0, 1.0]:
			k.mat(KANTE, 0.83, 0.37)
			_schraube(k, Vector3(s * 0.327, 0.174, f * 0.187),
				Vector3(0, 0, f), 0.015)
			_schraube(k, Vector3(s * 0.273, 0.344, f * 0.187),
				Vector3(0, 0, f), 0.014)

	# Querverbindungen und versteifte Schultern.
	for s: float in [-1.0, 1.0]:
		k.mat(EISEN, 0.73, 0.48)
		k.box(Vector3(0.064, 0.137, 0.309), 0.009,
			Vector3(s * 0.337, 0.151, 0))

		k.mat(ORANGE, 0.45, 0.57)
		k.push(Vector3(0, 0, 0))
		k.extrude(PackedVector2Array([
			Vector2(s * 0.278, 0.097),
			Vector2(s * 0.391, 0.097),
			Vector2(s * 0.367, 0.171),
			Vector2(s * 0.318, 0.327),
			Vector2(s * 0.280, 0.368),
			Vector2(s * 0.265, 0.316)
		]), 0.047, 0.007)
		k.pop()

		k.mat(BAND, 0.69, 0.53)
		k.box(Vector3(0.043, 0.041, 0.294), 0.005,
			Vector3(s * 0.350, 0.203, 0))

	# Geschlossene, gekantete Sattelschale.
	k.mat(EISEN, 0.74, 0.47)
	k.extrude(PackedVector2Array([
		Vector2(-0.343, 0.402),
		Vector2(-0.304, 0.458),
		Vector2(-0.249, 0.458),
		Vector2(-0.190, 0.376),
		Vector2(-0.118, 0.332),
		Vector2(-0.058, 0.319),
		Vector2(0.058, 0.319),
		Vector2(0.118, 0.332),
		Vector2(0.190, 0.376),
		Vector2(0.249, 0.458),
		Vector2(0.304, 0.458),
		Vector2(0.343, 0.402),
		Vector2(0.312, 0.350),
		Vector2(0.234, 0.306),
		Vector2(0.141, 0.268),
		Vector2(-0.141, 0.268),
		Vector2(-0.234, 0.306),
		Vector2(-0.312, 0.350)
	]), 0.416, 0.009)

	# Tiefe Gummimulde mit hochgezogenen, nachgiebigen Seitenlippen.
	var mulde := PackedVector2Array([
		Vector2(-0.305, 0.444),
		Vector2(-0.302, 0.487),
		Vector2(-0.287, 0.500),
		Vector2(-0.248, 0.500),
		Vector2(-0.229, 0.485),
		Vector2(-0.189, 0.427),
		Vector2(-0.148, 0.389),
		Vector2(-0.093, 0.367),
		Vector2(-0.043, 0.359),
		Vector2(0.043, 0.359),
		Vector2(0.093, 0.367),
		Vector2(0.148, 0.389),
		Vector2(0.189, 0.427),
		Vector2(0.229, 0.485),
		Vector2(0.248, 0.500),
		Vector2(0.287, 0.500),
		Vector2(0.302, 0.487),
		Vector2(0.305, 0.444),
		Vector2(0.253, 0.433),
		Vector2(0.194, 0.357),
		Vector2(0.116, 0.317),
		Vector2(0.054, 0.305),
		Vector2(-0.054, 0.305),
		Vector2(-0.116, 0.317),
		Vector2(-0.194, 0.357),
		Vector2(-0.253, 0.433)
	])
	k.mat(GUMMI, 0.08, 0.85)
	k.extrude(mulde, 0.438, 0.006, 28.0)

	# Sechs breite, quer zur Ablagerichtung laufende Gummistege.
	var rippe := PackedVector2Array([
		Vector2(-0.195, 0.423),
		Vector2(-0.185, 0.439),
		Vector2(-0.140, 0.401),
		Vector2(-0.089, 0.380),
		Vector2(-0.041, 0.373),
		Vector2(0.041, 0.373),
		Vector2(0.089, 0.380),
		Vector2(0.140, 0.401),
		Vector2(0.185, 0.439),
		Vector2(0.195, 0.423),
		Vector2(0.148, 0.380),
		Vector2(0.090, 0.359),
		Vector2(0.042, 0.351),
		Vector2(-0.042, 0.351),
		Vector2(-0.090, 0.359),
		Vector2(-0.148, 0.380)
	])
	for i: int in 6:
		k.push(Vector3(0, 0, -0.175 + float(i) * 0.070))
		k.mat(Color("2a3335"), 0.09, 0.79)
		k.extrude(rippe, 0.027, 0.003, 27.0)
		k.pop()

	# Verschraubte Halteleisten sichern den wechselbaren Einsatz.
	for f: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(0, 0, f * 0.218))
			k.mat(ALTLACK, 0.49, 0.61)
			k.extrude(PackedVector2Array([
				Vector2(s * 0.193, 0.354),
				Vector2(s * 0.242, 0.418),
				Vector2(s * 0.289, 0.431),
				Vector2(s * 0.310, 0.407),
				Vector2(s * 0.267, 0.365),
				Vector2(s * 0.224, 0.338)
			]), 0.024, 0.004)
			k.pop()

			k.mat(KANTE, 0.81, 0.38)
			_schraube(k, Vector3(s * 0.259, 0.389, f * 0.230),
				Vector3(0, 0, f), 0.012)

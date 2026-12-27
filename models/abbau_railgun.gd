extends RefCounted

## Massewerfer der Abbaustation.
## Alle Maße in Metern. Die Gelenke bleiben in Einbaukoordinaten.
## Blickrichtung und Ausschussrichtung sind -Z.

const BLAU := Color("365775")
const HELL := Color("527995")
const TIEF := Color("233c50")
const STAHL := Color("697984")
const ALU := Color("b2c0c5")
const EISEN := Color("414e57")
const SCHWARZ := Color("171f25")
const GUMMI := Color("242b30")
const KUPFER := Color("b87349")
const KUPFERHELL := Color("d79a68")
const PATINA := Color("668e81")
const CREME := Color("e6dfc7")
const PORZELLAN := Color("d9d8c8")
const GELB := Color("dfb735")
const ROT := Color("973d36")
const GLAS := Color("10252e")
const LICHT := Color("79ebd8")
const RUSS := Color("292b2d")
const WOLFRAM := Color("616770")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"rg_sockel",
		"rg_turm",
		"rg_lauf",
		"rg_magazin",
		"rg_geschoss",
		"rg_pult",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"rg_sockel":
			_sockel(k)
		"rg_turm":
			_turm(k)
		"rg_lauf":
			_lauf(k)
		"rg_magazin":
			_magazin(k)
		"rg_geschoss":
			_geschoss(k)
		"rg_pult":
			_pult(k)
		_:
			push_error("Unbekanntes Massewerferteil: " + id)
	return k


# ---------------------------------------------------------------------------
# Beschläge, Rohrstücke und geschlossene Aufdrucke
# ---------------------------------------------------------------------------

static func _box(
	k: MeshKit, p: Vector3, mass: Vector3, farbe: Color,
	fase := 0.006, rot := Vector3.ZERO
) -> void:
	k.mat(farbe, 0.55, 0.48)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, farbe: Color,
	n := 16, fase := 0.003
) -> void:
	k.mat(farbe, 0.76, 0.39)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _rohr(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, wand: float, farbe: Color, n := 16
) -> void:
	var h := a.distance_to(b)
	var innen := r - wand
	k.mat(farbe, 0.78, 0.38)
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, h),
		Vector2(innen, h),
		Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _kabel(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, farbe := GUMMI
) -> void:
	k.mat(farbe, 0.13, 0.68)
	k.tube(MeshKit.smooth_points(punkte, 3), r, 8, true)


static func _bolzen(
	k: MeshKit, p: Vector3, normal: Vector3,
	r := 0.018
) -> void:
	k.mat(ALU, 0.83, 0.36)
	k.bolt(p - normal.normalized() * r * 0.24, normal, r)


static func _schild(
	k: MeshKit, p: Vector3, text: String,
	h: float, rot := Vector3.ZERO
) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var punkte: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]
	var w := float(text.length() * 6 - 1) * h / 7.0

	k.push(p, rot)
	k.mat(SCHWARZ, 0.35, 0.5)
	k.box(Vector3(w + h * 0.55, h * 1.48, 0.012), 0.002)

	k.push(Vector3(0, 0, -0.006), Vector3(0, 180, 0))
	k.mat(CREME, 0.22, 0.49)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var d := (b - a).abs()
		k.box(
			Vector3(d.x * 0.96, d.y, 0.003),
			0.0, (a + b) * 0.5
		)
	k.pop()
	k.pop()


static func _warnung(
	k: MeshKit, p: Vector3, w: float, h: float,
	zahl: int, rot := Vector3.ZERO
) -> void:
	k.push(p, rot)
	k.mat(GELB, 0.4, 0.52)
	k.box(Vector3(w, h, 0.018), 0.003)
	var schritt := w / float(zahl)
	var schraeg := minf(h * 0.52, schritt * 0.28)
	for i: int in zahl:
		var x := -w * 0.5 + schritt * i
		k.mat(SCHWARZ, 0.32, 0.56)
		k.push(Vector3(x, 0, -0.010))
		k.extrude(PackedVector2Array([
			Vector2(0, -h * 0.46),
			Vector2(schritt * 0.48, -h * 0.46),
			Vector2(schritt * 0.48 + schraeg, h * 0.46),
			Vector2(schraeg, h * 0.46),
		]), 0.006, 0.0)
		k.pop()
	k.pop()


static func _rahmen(
	k: MeshKit, p: Vector3,
	aussen: Vector2, innen: Vector2,
	tiefe: float, farbe: Color, radius := 0.025
) -> void:
	k.push(p)
	k.mat(farbe, 0.7, 0.43)
	k.frame(
		MeshKit.round_rect(aussen.x, aussen.y, radius, 3),
		MeshKit.round_rect(innen.x, innen.y, minf(radius * 0.5, 0.012), 3),
		tiefe
	)
	k.pop()


# ---------------------------------------------------------------------------
# Drehkranz
# Die breite Grundplatte trägt den hohlen Lagersitz und die äußeren Rippen.
# ---------------------------------------------------------------------------

static func _sockel(k: MeshKit) -> void:
	_rad(k, Vector3(0, 0.045, 0), Vector3.UP,
		0.9, 0.09, TIEF, 40, 0.012)

	k.mat(BLAU, 0.59, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0.79, 0.078),
		Vector2(0.79, 0.135),
		Vector2(0.68, 0.305),
		Vector2(0.68, 0.354),
		Vector2(0.55, 0.354),
		Vector2(0.55, 0.30),
		Vector2(0.65, 0.13),
		Vector2(0.65, 0.078),
		Vector2(0.79, 0.078),
	]), 32)

	_rohr(k, Vector3(0, 0.335, 0), Vector3(0, 0.403, 0),
		0.71, 0.18, STAHL, 36)
	_rohr(k, Vector3(0, 0.392, 0), Vector3(0, 0.453, 0),
		0.665, 0.16, SCHWARZ, 36)
	_rad(k, Vector3(0, 0.47, 0), Vector3.UP,
		0.69, 0.06, HELL, 36, 0.009)

	for i: int in 16:
		var a := float(i) * 22.5
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		_bolzen(k, Vector3(0, 0.09, -0.84), Vector3.UP, 0.026)

		if i % 2 == 0:
			_box(k, Vector3(0, 0.184, -0.742),
				Vector3(0.085, 0.235, 0.097), HELL,
				0.008, Vector3(29, 0, 0))

		k.pop()

	for i: int in 32:
		k.push(Vector3.ZERO, Vector3(0, i * 11.25, 0))
		_box(k, Vector3(0, 0.418, -0.663),
			Vector3(0.061, 0.045, 0.033), EISEN, 0.002)
		k.pop()

	# Anschlussfläche am Außenrand des Sockels.
	_box(k, Vector3(0.756, 0.195, 0),
		Vector3(0.18, 0.19, 0.23), BLAU, 0.018)
	_rad(k, Vector3(0.846, 0.20, 0), Vector3.RIGHT,
		0.084, 0.025, SCHWARZ, 12)
	_rohr(k, Vector3(0.85, 0.2, 0), Vector3(0.88, 0.2, 0),
		0.066, 0.016, GELB, 16)

	_box(k, Vector3(0, 0.167, -0.77),
		Vector3(0.38, 0.125, 0.12), TIEF, 0.012)
	_schild(k, Vector3(0, 0.171, -0.832), "HBS-18", 0.047)


# ---------------------------------------------------------------------------
# Gabelturm
# Zwei tragende Wangen lassen zwischen x = -0.41 und +0.41 Platz.
# Die Kondensatorkessel sitzen auf den hinteren Auslegern.
# ---------------------------------------------------------------------------

static func _turm(k: MeshKit) -> void:
	_rad(k, Vector3(0, 0.067, 0), Vector3.UP,
		0.65, 0.134, EISEN, 32, 0.012)

	_box(k, Vector3(0, 0.154, 0.025),
		Vector3(1.47, 0.16, 1.48), BLAU, 0.04)

	for d: float in [-1.0, 1.0]:
		var x := d * 0.535

		# Seitliche Gabelwange, im lokalen XY-Umriss entlang Z extrudiert.
		k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
		k.mat(BLAU, 0.6, 0.45)
		k.extrude(PackedVector2Array([
			Vector2(-0.77, 0.13),
			Vector2(0.84, 0.13),
			Vector2(0.80, 0.29),
			Vector2(0.37, 0.91),
			Vector2(0.19, 1.09),
			Vector2(-0.18, 1.09),
			Vector2(-0.35, 0.92),
			Vector2(-0.49, 0.57),
			Vector2(-0.77, 0.45),
		]), 0.25, 0.022)
		k.pop()

		_box(k, Vector3(d * 0.657, 0.49, -0.43),
			Vector3(0.074, 0.80, 0.12), HELL,
			0.012, Vector3(37, 0, 0))

		_box(k, Vector3(d * 0.665, 0.44, 0.35),
			Vector3(0.075, 0.64, 0.11), STAHL,
			0.009, Vector3(-29, 0, 0))

		_rad(k, Vector3(d * 0.673, 0.75, 0),
			Vector3.RIGHT, 0.264, 0.085, TIEF, 24, 0.008)
		_rad(k, Vector3(d * 0.731, 0.75, 0),
			Vector3.RIGHT, 0.21, 0.055, ALU, 24, 0.006)
		_rad(k, Vector3(d * 0.767, 0.75, 0),
			Vector3.RIGHT, 0.165, 0.036, SCHWARZ, 20)
		_rad(k, Vector3(d * 0.791, 0.75, 0),
			Vector3.RIGHT, 0.105, 0.025, KUPFER, 16)

		for i: int in 8:
			var a := TAU * float(i) / 8.0
			_bolzen(k, Vector3(d * 0.759,
				0.75 + cos(a) * 0.182, sin(a) * 0.182),
				Vector3.RIGHT * d, 0.013)

		# Hintere Tragkonsole und Kondensatorkessel.
		_box(k, Vector3(d * 0.61, 0.245, 0.718),
			Vector3(0.46, 0.13, 0.55), TIEF, 0.02)

		var cp := Vector3(d * 0.613, 0, 0.762)
		k.push(cp)
		k.mat(HELL, 0.53, 0.41)
		k.lathe(PackedVector2Array([
			Vector2(0, 0.305),
			Vector2(0.17, 0.305),
			Vector2(0.207, 0.344),
			Vector2(0.207, 0.987),
			Vector2(0.184, 1.044),
			Vector2(0.14, 1.067),
			Vector2(0, 1.067),
		]), 20)

		for y: float in [0.39, 0.91]:
			_rohr(k, Vector3(0, y - 0.035, 0),
				Vector3(0, y + 0.035, 0),
				0.225, 0.026, CREME, 20)

		for i: int in 5:
			var y := 0.48 + 0.08 * i
			_rohr(k, Vector3(0, y, 0), Vector3(0, y + 0.022, 0),
				0.215, 0.015, EISEN, 16)

		_rad(k, Vector3(0, 1.09, 0), Vector3.UP,
			0.104, 0.065, PORZELLAN, 14)
		_rad(k, Vector3(0, 1.146, 0), Vector3.UP,
			0.071, 0.055, KUPFER, 12)
		_rad(k, Vector3(0, 1.183, 0), Vector3.UP,
			0.059, 0.034, ALU, 12)
		k.pop()

		# Zwei getrennte Leitungen mit gemeinsamem Klemmbock.
		_box(k, Vector3(d * 0.65, 0.87, 0.331),
			Vector3(0.19, 0.16, 0.12), EISEN, 0.012)

		for j: int in 2:
			var dx := (float(j) - 0.5) * 0.065
			_kabel(k, PackedVector3Array([
				Vector3(d * 0.613 + dx, 1.145, 0.762),
				Vector3(d * 0.613 + dx, 1.158, 0.57),
				Vector3(d * 0.64 + dx, 1.075, 0.42),
				Vector3(d * 0.65 + dx, 0.91, 0.34),
			]), 0.022, KUPFER if j == 0 else GUMMI)

		_kabel(k, PackedVector3Array([
			Vector3(d * 0.67, 0.74, -0.18),
			Vector3(d * 0.775, 0.62, -0.29),
			Vector3(d * 0.79, 0.41, -0.25),
			Vector3(d * 0.715, 0.22, -0.23),
		]), 0.026)

		_box(k, Vector3(d * 0.535, 0.245, -0.821),
			Vector3(0.245, 0.18, 0.358), BLAU, 0.018)
		_warnung(k, Vector3(d * 0.535, 0.247, -0.993),
			0.21, 0.082, 4)

	# Kamera mit tiefem Blendschutz und eingesetzter Linse.
	_box(k, Vector3(0.736, 0.889, -0.326),
		Vector3(0.228, 0.20, 0.38), CREME, 0.021)
	_rad(k, Vector3(0.736, 0.89, -0.53), Vector3.FORWARD,
		0.092, 0.071, EISEN, 16)
	_rohr(k, Vector3(0.736, 0.89, -0.55),
		Vector3(0.736, 0.89, -0.655), 0.089, 0.012, SCHWARZ)
	_rad(k, Vector3(0.736, 0.89, -0.571),
		Vector3.FORWARD, 0.076, 0.024, GLAS, 16)
	k.mat(LICHT, 0.15, 0.2, 0.23)
	k.push(Vector3(0.736, 0.89, -0.585))
	k.ellipsoid(Vector3(0.051, 0.051, 0.015), 12, 6)
	k.pop()

	# Aufgenietetes Ersatzblech an der linken Wange.
	_box(k, Vector3(-0.671, 0.485, -0.104),
		Vector3(0.031, 0.203, 0.31), PATINA, 0.007)
	for y: float in [0.417, 0.55]:
		for z: float in [-0.219, 0.008]:
			_bolzen(k, Vector3(-0.687, y, z), Vector3.LEFT, 0.012)

	_schild(k, Vector3(-0.69, 0.483, -0.105),
		"TKM-6", 0.037, Vector3(0, 90, 0))


# ---------------------------------------------------------------------------
# Schienenlauf
# Vier Längsträger halten die durchgehende rechteckige Öffnung frei.
# Die Klammern umschließen die Träger und verbinden beide Seiten.
# ---------------------------------------------------------------------------

static func _lauf(k: MeshKit) -> void:
	for d: float in [-1.0, 1.0]:
		# Kupferflächen bei x = +/-0.06.
		_box(k, Vector3(d * 0.116, 0, -1.20),
			Vector3(0.112, 0.16, 4.52), KUPFER, 0.004)

		_box(k, Vector3(d * 0.205, 0, -1.195),
			Vector3(0.092, 0.256, 4.5), PORZELLAN, 0.009)

		_box(k, Vector3(d * 0.272, 0, -1.19),
			Vector3(0.066, 0.313, 4.46), TIEF, 0.009)

		# Isolierte Ober- und Unterkante des freien Kanals.
		_box(k, Vector3(0, d * 0.106, -1.20),
			Vector3(0.135, 0.092, 4.52), PORZELLAN, 0.003)

		_box(k, Vector3(0, d * 0.183, -1.19),
			Vector3(0.34, 0.088, 4.47), BLAU, 0.009)

		_box(k, Vector3(d * 0.211, 0.213, -1.25),
			Vector3(0.063, 0.046, 4.28), KUPFERHELL, 0.006)

		_box(k, Vector3(d * 0.211, -0.214, -1.25),
			Vector3(0.062, 0.05, 4.28), STAHL, 0.005)

	# Dreizehn Klammern, Abstand 350 mm.
	for i: int in 13:
		var z := -3.30 + float(i) * 0.35
		var farbe := STAHL if i % 3 == 0 else BLAU

		_rahmen(k, Vector3(0, 0, z),
			Vector2(0.698, 0.584), Vector2(0.57, 0.43),
			0.092, farbe, 0.055)

		for d: float in [-1.0, 1.0]:
			_box(k, Vector3(d * 0.318, 0, z),
				Vector3(0.083, 0.195, 0.115),
				CREME if i % 4 == 0 else HELL, 0.007)

			_rad(k, Vector3(d * 0.364, 0, z),
				Vector3.RIGHT, 0.037, 0.025, ALU, 6, 0.002)

		if i % 2 == 0:
			_box(k, Vector3(0, 0.287, z),
				Vector3(0.272, 0.042, 0.12), SCHWARZ, 0.005)
			_box(k, Vector3(0, 0.31, z),
				Vector3(0.19, 0.02, 0.074), KUPFER, 0.003)

	# Zwei rücklaufende, geklemmte Stromleitungen.
	for d: float in [-1.0, 1.0]:
		_kabel(k, PackedVector3Array([
			Vector3(d * 0.31, 0.16, -3.275),
			Vector3(d * 0.329, 0.178, -2.63),
			Vector3(d * 0.324, 0.177, -1.92),
			Vector3(d * 0.335, 0.177, -1.21),
			Vector3(d * 0.327, 0.18, -0.52),
			Vector3(d * 0.315, 0.189, 0.13),
			Vector3(d * 0.302, 0.204, 0.85),
		]), 0.022, GUMMI)

		_kabel(k, PackedVector3Array([
			Vector3(d * 0.303, -0.15, -3.275),
			Vector3(d * 0.328, -0.177, -2.6),
			Vector3(d * 0.325, -0.18, -1.91),
			Vector3(d * 0.328, -0.175, -1.22),
			Vector3(d * 0.32, -0.178, -0.52),
			Vector3(d * 0.305, -0.18, 0.12),
			Vector3(d * 0.303, -0.18, 0.88),
		]), 0.017, KUPFER)

	# Verrußter Mündungsrahmen, ohne Verschluss vor dem Spalt.
	_rahmen(k, Vector3(0, 0, -3.431),
		Vector2(0.76, 0.646), Vector2(0.125, 0.125),
		0.138, RUSS, 0.045)

	_rahmen(k, Vector3(0, 0, -3.355),
		Vector2(0.78, 0.67), Vector2(0.61, 0.48),
		0.07, EISEN, 0.055)

	for d: float in [-1.0, 1.0]:
		_box(k, Vector3(d * 0.275, 0, -3.477),
			Vector3(0.093, 0.394, 0.035), SCHWARZ, 0.006)

	# Rückwärtige Schlittenführung und Ladeklappe.
	_rahmen(k, Vector3(0, 0, 0.688),
		Vector2(0.75, 0.65), Vector2(0.49, 0.36),
		0.65, TIEF, 0.051)

	_rahmen(k, Vector3(0, 0, 1.037),
		Vector2(0.76, 0.66), Vector2(0.126, 0.126),
		0.126, STAHL, 0.05)

	_box(k, Vector3(0, 0.329, 0.705),
		Vector3(0.529, 0.062, 0.487), CREME, 0.011)

	for x: float in [-0.19, 0.19]:
		_rad(k, Vector3(x, 0.315, 0.93), Vector3.RIGHT,
			0.038, 0.14, ALU, 12)
		_bolzen(k, Vector3(x, 0.36, 0.54), Vector3.UP, 0.012)

	# Seitliche Lagerzapfen. Die Achse bleibt im Ursprung.
	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 0.344, 0, 0),
			Vector3.RIGHT, 0.24, 0.092, EISEN, 20, 0.006)

		_box(k, Vector3(d * 0.353, -0.005, -0.57),
			Vector3(0.036, 0.238, 0.58), HELL, 0.008)

		_warnung(k, Vector3(d * 0.371, -0.007, -0.57),
			0.47, 0.105, 7, Vector3(0, -90.0 * d, 0))

	# Unterer Anschlag bestimmt die Unterkante.
	_box(k, Vector3(0, -0.322, 0.657),
		Vector3(0.44, 0.076, 0.46), EISEN, 0.012)

	_schild(k, Vector3(0, -0.251, 1.095),
		"VEKTRA", 0.047, Vector3(0, 180, 0))


# ---------------------------------------------------------------------------
# Trommelmagazin
# Tragender Mantel mit zwei Deckeln, zwölf Kammermarken und Zuführschacht.
# ---------------------------------------------------------------------------

static func _magazin(k: MeshKit) -> void:
	_rohr(k, Vector3(0, 0, -0.408), Vector3(0, 0, 0.408),
		0.228, 0.025, BLAU, 28)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(0, 0, d * 0.413),
			Vector3.BACK, 0.245, 0.056, STAHL, 28, 0.006)
		_rad(k, Vector3(0, 0, d * 0.44),
			Vector3.BACK, 0.125, 0.02, TIEF, 20)

		for i: int in 12:
			var a := TAU * float(i) / 12.0
			var p := Vector3(cos(a) * 0.183, sin(a) * 0.183, d * 0.439)
			_rad(k, p, Vector3.BACK, 0.023, 0.014,
				KUPFER if i == 0 else EISEN, 8, 0.0)

	for z: float in [-0.301, 0.29]:
		_rohr(k, Vector3(0, 0, z - 0.035),
			Vector3(0, 0, z + 0.035), 0.25, 0.032, CREME, 24)

	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 30.0))
		_box(k, Vector3(0, 0.228, 0),
			Vector3(0.036, 0.023, 0.74), HELL, 0.004)
		k.pop()

	_box(k, Vector3(0.249, 0, 0.045),
		Vector3(0.102, 0.23, 0.52), TIEF, 0.013)
	_box(k, Vector3(-0.249, 0, -0.018),
		Vector3(0.102, 0.15, 0.36), EISEN, 0.01)

	_schild(k, Vector3(-0.295, 0, -0.018),
		"HBS-12", 0.038, Vector3(0, 90, 0))


# ---------------------------------------------------------------------------
# Geschoss
# Der Kern steckt in den beiden Führungsschuhen des Aluminiumschlittens.
# ---------------------------------------------------------------------------

static func _geschoss(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))

	k.mat(WOLFRAM, 0.88, 0.29)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.16),
		Vector2(0.027, -0.16),
		Vector2(0.032, -0.15),
		Vector2(0.032, 0.087),
		Vector2(0.027, 0.115),
		Vector2(0.011, 0.158),
		Vector2(0.004, 0.17),
		Vector2(0, 0.17),
	]), 16)

	for y: float in [-0.126, 0.049]:
		_rohr(k, Vector3(0, y - 0.022, 0),
			Vector3(0, y + 0.022, 0),
			0.043, 0.014, ALU, 16)

	for d: float in [-1.0, 1.0]:
		_box(k, Vector3(d * 0.037, -0.035, 0),
			Vector3(0.016, 0.245, 0.046), ALU, 0.003)
		_box(k, Vector3(0, -0.035, d * 0.037),
			Vector3(0.046, 0.245, 0.016), STAHL, 0.003)

	_rad(k, Vector3(0, -0.16, 0), Vector3.UP,
		0.04, 0.02, ALU, 16, 0.002)

	_rohr(k, Vector3(0, -0.105, 0),
		Vector3(0, -0.092, 0), 0.044, 0.015, KUPFER, 16)
	k.pop()


# ---------------------------------------------------------------------------
# Bedienpult
# Ein geschweißter Fuß trägt Bildschirm, Griffe, Hebel und offenen Einfüllstutzen.
# ---------------------------------------------------------------------------

static func _pult(k: MeshKit) -> void:
	_box(k, Vector3(0, 0.049, 0),
		Vector3(0.95, 0.098, 0.70), TIEF, 0.018)

	_box(k, Vector3(0, 0.139, 0.046),
		Vector3(0.65, 0.11, 0.482), STAHL, 0.014)
	_box(k, Vector3(-0.045, 0.435, 0.061),
		Vector3(0.476, 0.568, 0.368), BLAU, 0.032)

	_box(k, Vector3(-0.045, 0.445, -0.128),
		Vector3(0.39, 0.39, 0.031), TIEF, 0.008)

	for i: int in 7:
		_box(k, Vector3(-0.045, 0.334 + i * 0.036, -0.149),
			Vector3(0.294, 0.016, 0.033), SCHWARZ, 0.003,
			Vector3(-16, 0, 0))

	_box(k, Vector3(0, 0.723, 0),
		Vector3(0.887, 0.139, 0.594), HELL, 0.021)

	_warnung(k, Vector3(0, 0.718, -0.301),
		0.68, 0.074, 12)

	# Schirmebene mit lokaler Normalenrichtung -Z.
	k.push(Vector3(0, 0.98, -0.12), Vector3(25, 0, 0))
	_box(k, Vector3(0, 0, 0.075),
		Vector3(0.52, 0.407, 0.14), BLAU, 0.018)
	_rahmen(k, Vector3(0, 0, 0.002),
		Vector2(0.492, 0.371), Vector2(0.42, 0.30),
		0.038, SCHWARZ, 0.019)

	k.mat(GLAS, 0.18, 0.22, 0.025)
	k.box(Vector3(0.42, 0.30, 0.018), 0.0,
		Vector3(0, 0, 0.009))

	for x: float in [-0.227, 0.227]:
		for y: float in [-0.163, 0.163]:
			_bolzen(k, Vector3(x, y, -0.017), Vector3.FORWARD, 0.009)
	k.pop()

	# Steg vom Schirmgehäuse zur Blende.
	_box(k, Vector3(-0.052, 1.155, 0.045),
		Vector3(0.30, 0.09, 0.05), BLAU, 0.006)
	_box(k, Vector3(-0.052, 1.221, 0.048),
		Vector3(0.39, 0.058, 0.15), TIEF, 0.01)

	# Griffe aus gebogenem Rohr mit Gummihülsen.
	for d: float in [-1.0, 1.0]:
		var x := d * 0.365
		_rad(k, Vector3(x, 0.788, -0.215),
			Vector3.UP, 0.059, 0.054, SCHWARZ, 12)

		_kabel(k, PackedVector3Array([
			Vector3(x, 0.79, -0.215),
			Vector3(x, 0.834, -0.278),
			Vector3(x, 0.909, -0.299),
			Vector3(x, 1.04, -0.286),
			Vector3(x, 1.074, -0.236),
			Vector3(d * 0.248, 1.067, -0.164),
		]), 0.022, STAHL)

		_rad(k, Vector3(x, 0.965, -0.294),
			Vector3(0, 1, 0.1), 0.034, 0.158, GUMMI, 12)

		for i: int in 4:
			_rad(k, Vector3(x, 0.918 + i * 0.031,
				-0.298 + i * 0.003),
				Vector3(0, 1, 0.1), 0.036, 0.009, SCHWARZ, 10, 0.001)

	# Schrotttrichter mit durchgehender Innenwand.
	k.push(Vector3(0.33, 0.9, 0.05))
	k.mat(STAHL, 0.74, 0.41)
	k.lathe(PackedVector2Array([
		Vector2(0.068, -0.135),
		Vector2(0.068, -0.035),
		Vector2(0.137, 0.073),
		Vector2(0.137, 0.098),
		Vector2(0.120, 0.098),
		Vector2(0.120, 0.078),
		Vector2(0.051, -0.029),
		Vector2(0.051, -0.135),
		Vector2(0.068, -0.135),
	]), 20)
	_rohr(k, Vector3(0, 0.079, 0), Vector3(0, 0.105, 0),
		0.145, 0.016, GELB, 20)
	k.pop()

	# Ladehebel.
	_rad(k, Vector3(-0.345, 0.811, 0.092),
		Vector3.RIGHT, 0.062, 0.105, EISEN, 14)
	k.mat(ALU, 0.78, 0.34)
	k.tube(PackedVector3Array([
		Vector3(-0.345, 0.82, 0.092),
		Vector3(-0.345, 0.982, 0.145),
		Vector3(-0.345, 1.053, 0.173),
	]), 0.017, 8, true)
	_rad(k, Vector3(-0.345, 1.055, 0.173),
		Vector3.RIGHT, 0.037, 0.15, ROT, 12)

	_schild(k, Vector3(-0.045, 0.59, -0.148),
		"OSTRAVA", 0.036)

	for x: float in [-0.406, 0.406]:
		for z: float in [-0.282, 0.282]:
			_bolzen(k, Vector3(x, 0.098, z), Vector3.UP, 0.022)

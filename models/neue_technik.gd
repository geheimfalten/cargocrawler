extends RefCounted

## Bordtechnik und bewegliche Einzelteile.
## Meter, Montageflächen und mechanische Achsen in Einbaukoordinaten.
## Die Typenschilder verwenden den Zeichensatz des MeshKit.

const BLAU := Color("315e78")
const BLAUHELL := Color("547f94")
const EMAIL := Color("e1ddc8")
const PORZELLAN := Color("eee9d9")
const OCHSENBLUT := Color("783632")
const ROT := Color("ac4036")
const OLIV := Color("636b55")
const OLIVHELL := Color("858d74")
const PETROL := Color("346d70")
const VIOLETT := Color("514866")
const GRAPHIT := Color("303b43")
const EISEN := Color("465158")
const STAHL := Color("77848a")
const ALU := Color("a8b4b6")
const CHROM := Color("c5cecc")
const SCHWARZ := Color("171e22")
const GUMMI := Color("24282b")
const KUPFER := Color("b76e43")
const MESSING := Color("b99958")
const GELB := Color("e3ba38")
const WEISS := Color("e7e5d7")
const EIS := Color("abd7df")
const HEISS := Color("a54a36")
const GLUT := Color("c4422a")
const GRUEN := Color("78d6a5")
const TITAN := Color("737b85")
const ROST := Color("81513e")


static func ids() -> PackedStringArray:
	return [
		"nm_kondensator",
		"nm_sicherung",
		"nm_sicherungspatrone",
		"nm_umschalter",
		"nm_zerfallsbatterie",
		"nm_waermepumpe",
		"nm_klappradiator",
		"nm_radiatorlamelle",
		"nm_kreisel",
		"nm_kreiselrad",
		"nm_radar",
		"nm_radarbalken",
		"nm_prallschild",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"nm_kondensator": _kondensator(k)
		"nm_sicherung": _sicherung(k)
		"nm_sicherungspatrone": _sicherungspatrone(k)
		"nm_umschalter": _umschalter(k)
		"nm_zerfallsbatterie": _zerfallsbatterie(k)
		"nm_waermepumpe": _waermepumpe(k)
		"nm_klappradiator": _klappradiator(k)
		"nm_radiatorlamelle": _radiatorlamelle(k)
		"nm_kreisel": _kreisel(k)
		"nm_kreiselrad": _kreiselrad(k)
		"nm_radar": _radar(k)
		"nm_radarbalken": _radarbalken(k)
		"nm_prallschild": _prallschild(k)
		_:
			push_error("Unbekanntes Bordgerät: " + id)
	return k


# ---------------------------------------------------------------------------
# Beschläge, Rohrstücke und Schilder
# ---------------------------------------------------------------------------

static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, h: float, n: int = 12, fase: float = 0.002) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(k: MeshKit, a: Vector3, b: Vector3,
		r: float, n: int = 10, fase: float = 0.002) -> void:
	_scheibe(k, (a + b) * 0.5, b - a, r, a.distance_to(b), n, fase)


static func _holm(k: MeshKit, a: Vector3, b: Vector3,
		w: float, d: float, fase: float = 0.003) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), d), fase)
	k.pop()


static func _rohr(k: MeshKit, a: Vector3, b: Vector3,
		r: float, innen: float, n: int = 12) -> void:
	var l := a.distance_to(b)
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0), Vector2(r, l),
		Vector2(innen, l), Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 24.0)
	k.pop()


static func _ring(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, draht: float, n: int = 20, seiten: int = 6) -> void:
	k.push_dir(p, achse)
	k.torus(r, draht, n, seiten)
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3, n: Vector3,
		r: float = 0.009) -> void:
	k.mat(CHROM, 0.85, 0.34)
	k.bolt(p - n.normalized() * r * 0.25, n, r)


static func _schraube(k: MeshKit, p: Vector3, r: float = 0.008) -> void:
	k.mat(ALU, 0.81, 0.38)
	_scheibe(k, p, Vector3.FORWARD, r, 0.006, 8, 0.0)
	k.mat(SCHWARZ, 0.57, 0.55)
	k.box(Vector3(r * 1.34, r * 0.22, 0.003), 0.0,
		p + Vector3(0, 0, -0.003))


## Geschlossene Druckzeichen aus den Rechtecken von label().
## Die Buchstaben stecken etwas im Schildträger.
static func _schild(k: MeshKit, p: Vector3, text: String,
		h: float, grund: Color = SCHWARZ, tinte: Color = WEISS) -> void:
	var font := MeshKit.new()
	font.label(text, h)
	var punkte: PackedVector3Array = font.felder()[Mesh.ARRAY_VERTEX]
	var w := float(text.length() * 6 - 1) * h / 7.0
	var d := maxf(0.003, h * 0.15)

	k.push(p, Vector3(0, 180, 0))
	k.mat(grund, 0.35, 0.53)
	k.box(Vector3(w + h * 0.55, h * 1.52, d), d * 0.24)

	k.mat(tinte, 0.18, 0.52)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var mass := (b - a).abs()
		var mitte := (a + b) * 0.5
		mitte.z = d * 0.5
		k.box(Vector3(mass.x * 0.97, mass.y, 0.002), 0.0, mitte)
	k.pop()


## Gelber Kabelanschluss mit offener Aufnahme und vier Kontaktstiften.
## Die Oberkante des Isolierrings liegt genau bei y.
static func _kabel(k: MeshKit, y: float) -> void:
	k.push(Vector3(0, y, 0.05))

	k.mat(GRAPHIT, 0.76, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.079), Vector2(0.053, -0.079),
		Vector2(0.058, -0.072), Vector2(0.058, -0.055),
		Vector2(0.050, -0.049), Vector2(0.050, -0.011),
		Vector2(0.038, -0.011), Vector2(0.038, -0.049),
		Vector2(0, -0.049),
	]), 16, 25.0)

	k.mat(GELB, 0.22, 0.54)
	_rohr(k, Vector3(0, -0.021, 0), Vector3.ZERO, 0.060, 0.037, 16)

	k.mat(MESSING, 0.82, 0.37)
	for x: float in [-0.014, 0.014]:
		for z: float in [-0.014, 0.014]:
			_scheibe(k, Vector3(x, -0.035, z), Vector3.UP,
				0.0045, 0.032, 6, 0.0)

	k.pop()


## Offener Flansch mit umlaufender Dichtfläche.
static func _wasser(k: MeshKit, x: float) -> void:
	k.push(Vector3(x, -0.6, 0.05))

	k.mat(STAHL, 0.83, 0.37)
	k.lathe(PackedVector2Array([
		Vector2(0.070, 0), Vector2(0.070, 0.026),
		Vector2(0.049, 0.031), Vector2(0.042, 0.040),
		Vector2(0.042, 0.115), Vector2(0.030, 0.115),
		Vector2(0.030, 0), Vector2(0.070, 0),
	]), 16, 24.0)

	k.mat(GUMMI, 0.06, 0.72)
	_rohr(k, Vector3(0, 0.023, 0), Vector3(0, 0.033, 0),
		0.063, 0.046, 16)

	k.mat(ALU, 0.82, 0.4)
	for i: int in 4:
		var a := TAU * float(i) / 4.0 + PI * 0.25
		_scheibe(k, Vector3(0.056 * cos(a), 0.028, 0.056 * sin(a)),
			Vector3.UP, 0.008, 0.013, 6, 0.0)

	k.pop()


static func _instrument(k: MeshKit, p: Vector3, r: float,
		winkel: float) -> void:
	k.push(p)

	k.mat(SCHWARZ, 0.66, 0.46)
	_scheibe(k, Vector3(0, 0, -0.012), Vector3.FORWARD,
		r, 0.032, 16, 0.004)

	k.mat(EMAIL, 0.12, 0.52)
	_scheibe(k, Vector3(0, 0, -0.028), Vector3.FORWARD,
		r * 0.84, 0.009, 16, 0.001)

	k.mat(CHROM, 0.88, 0.27)
	_ring(k, Vector3(0, 0, -0.028), Vector3.FORWARD,
		r * 0.90, 0.006, 20, 6)

	for i: int in 11:
		k.push(Vector3(0, 0, -0.033), Vector3(0, 0, -115.0 + i * 23.0))
		k.mat(ROT if i > 8 else SCHWARZ, 0.25, 0.48)
		k.box(Vector3(0.003, r * 0.135, 0.003), 0.0,
			Vector3(0, r * 0.68, 0))
		k.pop()

	k.push(Vector3(0, 0, -0.035), Vector3(0, 0, winkel))
	k.mat(ROT, 0.45, 0.42)
	k.box(Vector3(0.0045, r * 0.79, 0.006), 0.0,
		Vector3(0, r * 0.26, 0))
	k.pop()

	k.mat(EISEN, 0.76, 0.38)
	_scheibe(k, Vector3(0, 0, -0.038), Vector3.FORWARD,
		r * 0.105, 0.009, 8, 0.001)
	k.pop()


# ---------------------------------------------------------------------------
# Kondensatorbank
# Der blaue Rücken trägt drei Querböden und sechs Speicherkörper.
# Die vorderen Streben halten das getrennt schneidbare Schutzgitter.
# ---------------------------------------------------------------------------

static func _kondensator(k: MeshKit) -> void:
	k.mat(BLAU, 0.46, 0.53)
	k.box(Vector3(1.2, 1.334, 0.065), 0.012, Vector3(0, -0.033, 0.2425))

	for x: float in [-0.565, 0.565]:
		k.mat(BLAUHELL, 0.49, 0.52)
		k.box(Vector3(0.07, 1.327, 0.426), 0.009,
			Vector3(x, -0.033, 0.016))

	for y: float in [-0.666, -0.055, 0.601]:
		k.mat(BLAU, 0.5, 0.55)
		k.box(Vector3(1.12, 0.066, 0.455), 0.009,
			Vector3(0, y, 0.005))

	for rang: int in 2:
		var y := -0.633 + float(rang) * 0.611
		for i: int in 3:
			var x := float(i - 1) * 0.323
			k.push(Vector3(x, y, 0.004))

			k.mat(ALU if i != 1 else STAHL, 0.72, 0.39)
			k.lathe(PackedVector2Array([
				Vector2(0, -0.007), Vector2(0.117, -0.007),
				Vector2(0.133, 0.009), Vector2(0.133, 0.350),
				Vector2(0.127, 0.374), Vector2(0.113, 0.390),
				Vector2(0, 0.390),
			]), 14, 30.0)

			k.mat(GRAPHIT, 0.58, 0.51)
			for h: float in [0.048, 0.325]:
				_scheibe(k, Vector3(0, h, 0), Vector3.UP,
					0.139, 0.025, 14, 0.002)

			k.mat(PORZELLAN, 0.12, 0.35)
			k.lathe(PackedVector2Array([
				Vector2(0, 0.384), Vector2(0.044, 0.384),
				Vector2(0.053, 0.401), Vector2(0.032, 0.414),
				Vector2(0.050, 0.428), Vector2(0.030, 0.440),
				Vector2(0.030, 0.459), Vector2(0, 0.459),
			]), 10, 22.0)

			k.mat(KUPFER, 0.81, 0.37)
			_scheibe(k, Vector3(0, 0.475, 0), Vector3.UP,
				0.019, 0.052, 8, 0.001)
			k.pop()

		k.mat(KUPFER, 0.84, 0.35)
		k.box(Vector3(0.872, 0.023, 0.055), 0.003,
			Vector3(0, y + 0.492, 0.004))

	# Verbindung der beiden Sammelschienen.
	k.mat(KUPFER, 0.84, 0.38)
	k.box(Vector3(0.036, 0.644, 0.052), 0.003,
		Vector3(-0.426, 0.165, 0.004))

	k.mat(EISEN, 0.78, 0.44)
	for x: float in [-0.524, 0.524]:
		k.box(Vector3(0.046, 1.245, 0.071), 0.005,
			Vector3(x, -0.033, -0.225))
	for y: float in [-0.635, 0.565]:
		k.box(Vector3(1.083, 0.043, 0.072), 0.005,
			Vector3(0, y, -0.226))

	# Flache Gitterstäbe halten den Blick auf die Bank frei.
	k.mat(STAHL, 0.78, 0.42)
	for i: int in 13:
		var x := float(i - 6) * 0.079
		k.box(Vector3(0.012, 1.209, 0.017), 0.0,
			Vector3(x, -0.035, -0.254))

	for i: int in 12:
		var y := -0.585 + float(i) * 0.10
		k.box(Vector3(1.057, 0.012, 0.018), 0.0,
			Vector3(0, y, -0.266))

	# Entladehaken mit isoliertem Griff.
	k.mat(MESSING, 0.77, 0.41)
	k.tube(PackedVector3Array([
		Vector3(0.475, 0.31, -0.068),
		Vector3(0.475, 0.423, -0.068),
		Vector3(0.493, 0.445, -0.068),
		Vector3(0.521, 0.445, -0.068),
		Vector3(0.544, 0.418, -0.068),
		Vector3(0.544, 0.376, -0.068),
	]), 0.012, 8)

	k.mat(GUMMI, 0.08, 0.77)
	_scheibe(k, Vector3(0.475, 0.176, -0.068), Vector3.UP,
		0.024, 0.281, 10, 0.005)

	k.mat(BLAUHELL, 0.45, 0.55)
	for y: float in [0.086, 0.277]:
		k.box(Vector3(0.093, 0.022, 0.033), 0.003,
			Vector3(0.512, y, -0.068))

	k.mat(GELB, 0.32, 0.52)
	k.box(Vector3(0.155, 0.142, 0.020), 0.005,
		Vector3(-0.342, 0.42, -0.260))
	k.mat(SCHWARZ, 0.25, 0.55)
	k.push(Vector3(-0.342, 0.42, -0.271))
	k.extrude(PackedVector2Array([
		Vector2(0.008, 0.057), Vector2(-0.033, 0.004),
		Vector2(-0.006, 0.004), Vector2(-0.021, -0.055),
		Vector2(0.034, 0.012), Vector2(0.006, 0.012),
	]), 0.006, 0.0)
	k.pop()

	_schild(k, Vector3(0.2, -0.635, -0.263), "VEKTRA", 0.033)
	_kabel(k, 0.7)


# ---------------------------------------------------------------------------
# Sicherungen
# Die offene Fassung bleibt zwischen den beiden Kontaktfedern frei.
# ---------------------------------------------------------------------------

static func _sicherungspatrone(k: MeshKit) -> void:
	k.mat(PORZELLAN, 0.08, 0.32)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.080), Vector2(0.029, -0.080),
		Vector2(0.032, -0.069), Vector2(0.032, -0.054),
		Vector2(0.029, -0.047), Vector2(0.029, 0.047),
		Vector2(0.032, 0.054), Vector2(0.032, 0.069),
		Vector2(0.029, 0.080), Vector2(0, 0.080),
	]), 12, 30.0)

	for d: float in [-1.0, 1.0]:
		k.mat(CHROM, 0.91, 0.29)
		_scheibe(k, Vector3(0, d * 0.086, 0), Vector3.UP,
			0.035, 0.028, 12, 0.002)
		k.mat(MESSING, 0.78, 0.42)
		_ring(k, Vector3(0, d * 0.072, 0), Vector3.UP,
			0.031, 0.0025, 12, 5)

	k.mat(ROT, 0.22, 0.44)
	_scheibe(k, Vector3(0, 0.026, 0), Vector3.UP,
		0.030, 0.009, 12, 0.0)


static func _sicherung(k: MeshKit) -> void:
	k.mat(EMAIL, 0.39, 0.55)
	k.box(Vector3(0.617, 0.834, 0.055), 0.012,
		Vector3(0.0415, -0.033, 0.0975))

	k.mat(GRAPHIT, 0.69, 0.48)
	k.box(Vector3(0.563, 0.692, 0.027), 0.005,
		Vector3(0.037, -0.025, 0.061))

	for y: float in [-0.12, 0.177]:
		for i: int in 3:
			var x := float(i - 1) * 0.18

			k.mat(OLIVHELL, 0.22, 0.61)
			k.box(Vector3(0.132, 0.257, 0.025), 0.005,
				Vector3(x, y, 0.039))

			for d: float in [-1.0, 1.0]:
				var cy := y + d * 0.113
				k.mat(MESSING, 0.79, 0.38)
				k.box(Vector3(0.073, 0.023, 0.094), 0.003,
					Vector3(x, cy, -0.014))
				k.mat(CHROM, 0.82, 0.32)
				_scheibe(k, Vector3(x, cy - d * 0.011, -0.031),
					Vector3.UP, 0.025, 0.009, 8, 0.0)

			if i == 2 and y < 0.0:
				continue

			k.push(Vector3(x, y, -0.031))
			_sicherungspatrone(k)
			k.pop()

	# Schutzklappe auf der linken Seite um 90 Grad geöffnet.
	k.mat(EMAIL, 0.44, 0.53)
	k.box(Vector3(0.022, 0.780, 0.226), 0.005,
		Vector3(-0.339, -0.034, -0.012))

	k.mat(STAHL, 0.77, 0.42)
	for y: float in [-0.31, 0.24]:
		k.box(Vector3(0.095, 0.048, 0.041), 0.004,
			Vector3(-0.293, y, 0.081))
		_scheibe(k, Vector3(-0.325, y, 0.081), Vector3.UP,
			0.017, 0.102, 10, 0.002)

	k.mat(OLIV, 0.47, 0.53)
	for y: float in [-0.398, 0.344]:
		k.box(Vector3(0.566, 0.046, 0.078), 0.005,
			Vector3(0.037, y, 0.046))

	_schild(k, Vector3(0.024, -0.398, 0.006), "TKM-6", 0.027)
	_schild(k, Vector3(0.18, -0.294, 0.045), "6", 0.027, GELB, SCHWARZ)

	for x: float in [-0.215, 0.286]:
		for y: float in [-0.398, 0.344]:
			_schraube(k, Vector3(x, y, 0.006))

	_kabel(k, 0.45)


# ---------------------------------------------------------------------------
# Messerschalter
# Der isolierte Quergriff verbindet die beiden Messer mechanisch.
# ---------------------------------------------------------------------------

static func _umschalter(k: MeshKit) -> void:
	k.mat(OCHSENBLUT, 0.49, 0.52)
	k.box(Vector3(0.6, 0.734, 0.075), 0.014,
		Vector3(0, -0.033, 0.1375))

	k.mat(GRAPHIT, 0.55, 0.55)
	k.box(Vector3(0.531, 0.617, 0.040), 0.008,
		Vector3(0, -0.023, 0.086))

	for x: float in [-0.103, 0.103]:
		for y: float in [-0.226, 0.178]:
			k.mat(EMAIL, 0.12, 0.37)
			_scheibe(k, Vector3(x, y, 0.032), Vector3.FORWARD,
				0.060, 0.080, 12, 0.006)

			k.mat(KUPFER, 0.84, 0.36)
			k.box(Vector3(0.078, 0.091, 0.032), 0.005,
				Vector3(x, y, -0.016))

			for d: float in [-1.0, 1.0]:
				k.box(Vector3(0.013, 0.079, 0.065), 0.002,
					Vector3(x + d * 0.024, y, -0.058))

			_bolzen(k, Vector3(x, y - 0.024, -0.033),
				Vector3.FORWARD, 0.010)

		k.mat(PORZELLAN, 0.13, 0.36)
		_scheibe(k, Vector3(x, -0.029, 0.025),
			Vector3.FORWARD, 0.050, 0.095, 12, 0.005)

		k.mat(KUPFER, 0.87, 0.31)
		k.box(Vector3(0.035, 0.254, 0.021), 0.003,
			Vector3(x, 0.073, -0.061))

		k.mat(MESSING, 0.83, 0.34)
		_scheibe(k, Vector3(x, -0.029, -0.049),
			Vector3.FORWARD, 0.039, 0.066, 12, 0.004)
		_bolzen(k, Vector3(x, -0.029, -0.082),
			Vector3.FORWARD, 0.013)

		k.mat(EISEN, 0.79, 0.43)
		_holm(k, Vector3(x, 0.13, -0.065),
			Vector3(x, 0.229, -0.139), 0.025, 0.022)

	k.mat(GUMMI, 0.07, 0.75)
	_scheibe(k, Vector3(0, 0.228, -0.139),
		Vector3.RIGHT, 0.036, 0.322, 16, 0.005)

	k.mat(ROT, 0.28, 0.55)
	for x: float in [-0.136, 0.136]:
		_scheibe(k, Vector3(x, 0.228, -0.139),
			Vector3.RIGHT, 0.035, 0.015, 12, 0.001)

	_schild(k, Vector3(-0.218, 0.178, 0.065), "A", 0.060, EMAIL, SCHWARZ)
	_schild(k, Vector3(-0.218, -0.226, 0.065), "B", 0.060, EMAIL, SCHWARZ)
	_schild(k, Vector3(0, -0.356, 0.098), "HBS-2", 0.036)

	for x: float in [-0.27, 0.27]:
		for y: float in [-0.364, 0.294]:
			_schraube(k, Vector3(x, y, 0.099), 0.011)

	_kabel(k, 0.4)


# ---------------------------------------------------------------------------
# Zerfallsbatterie
# Acht radiale Kühlfinnen verbinden den Generatorblock mit den Endplatten.
# ---------------------------------------------------------------------------

static func _zerfallsbatterie(k: MeshKit) -> void:
	k.mat(OLIV, 0.58, 0.53)
	k.box(Vector3(0.60, 0.068, 0.60), 0.015,
		Vector3(0, -0.441, 0))

	k.mat(OLIVHELL, 0.53, 0.5)
	k.box(Vector3(0.37, 0.801, 0.043), 0.008,
		Vector3(0, -0.0185, 0.2785))

	k.mat(GRAPHIT, 0.74, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.423), Vector2(0.195, -0.423),
		Vector2(0.218, -0.390), Vector2(0.218, -0.338),
		Vector2(0.189, -0.308), Vector2(0.189, 0.285),
		Vector2(0.213, 0.310), Vector2(0.213, 0.351),
		Vector2(0.181, 0.385), Vector2(0, 0.385),
	]), 20, 29.0)

	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 45.0 + 22.5, 0))
		k.mat(OLIV if i % 2 == 0 else OLIVHELL, 0.66, 0.48)
		k.push(Vector3.ZERO, Vector3(0, -90, 0))
		k.extrude(PackedVector2Array([
			Vector2(0.174, -0.363),
			Vector2(0.240, -0.363),
			Vector2(0.282, -0.309),
			Vector2(0.282, 0.255),
			Vector2(0.240, 0.329),
			Vector2(0.174, 0.329),
		]), 0.029, 0.004)
		k.pop()
		k.pop()

	k.mat(STAHL, 0.79, 0.43)
	for i: int in 7:
		var y := -0.278 + i * 0.082
		_rohr(k, Vector3(0, y, 0), Vector3(0, y + 0.018, 0),
			0.204, 0.182, 20)

	k.mat(GLUT, 0.36, 0.38, 0.24)
	_rohr(k, Vector3(0, 0.274, 0), Vector3(0, 0.290, 0),
		0.195, 0.182, 20)

	k.mat(OLIVHELL, 0.56, 0.5)
	_scheibe(k, Vector3(0, 0.385, 0), Vector3.UP,
		0.197, 0.050, 20, 0.007)

	# Griffe auf den beiden Flanken.
	for d: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.82, 0.39)
		k.tube(PackedVector3Array([
			Vector3(d * 0.182, 0.332, -0.070),
			Vector3(d * 0.247, 0.332, -0.070),
			Vector3(d * 0.269, 0.308, -0.070),
			Vector3(d * 0.269, 0.092, -0.070),
			Vector3(d * 0.245, 0.070, -0.070),
			Vector3(d * 0.172, 0.070, -0.070),
		]), 0.014, 8)
		k.mat(GUMMI, 0.09, 0.77)
		_scheibe(k, Vector3(d * 0.269, 0.199, -0.070),
			Vector3.UP, 0.020, 0.145, 10, 0.003)

	# Strahlenwarnzeichen auf der vorderen Wartungskappe.
	k.mat(OLIV, 0.5, 0.54)
	k.box(Vector3(0.185, 0.272, 0.066), 0.008,
		Vector3(0, -0.065, -0.210))

	k.mat(GELB, 0.36, 0.52)
	_scheibe(k, Vector3(0, -0.027, -0.245),
		Vector3.FORWARD, 0.078, 0.012, 20, 0.002)

	k.mat(SCHWARZ, 0.25, 0.52)
	_scheibe(k, Vector3(0, -0.027, -0.253),
		Vector3.FORWARD, 0.012, 0.006, 12, 0.0)

	for i: int in 3:
		k.push(Vector3(0, -0.027, -0.253), Vector3(0, 0, i * 120.0))
		k.extrude(PackedVector2Array([
			Vector2(-0.009, 0.016), Vector2(-0.032, 0.055),
			Vector2(-0.016, 0.061), Vector2(0, 0.064),
			Vector2(0.016, 0.061), Vector2(0.032, 0.055),
			Vector2(0.009, 0.016),
		]), 0.006, 0.0)
		k.pop()

	_schild(k, Vector3(0, -0.151, -0.244), "OSTRAVA", 0.024)
	_kabel(k, 0.475)


# ---------------------------------------------------------------------------
# Wärmepumpe
# Auf der linken Seite sitzt der vereiste Verdampfer.
# Rechts führt die heiße Druckleitung zum zweiten Flansch.
# ---------------------------------------------------------------------------

static func _waermepumpe(k: MeshKit) -> void:
	k.mat(PETROL, 0.52, 0.53)
	k.box(Vector3(1.10, 1.066, 0.068), 0.013,
		Vector3(0, 0.001, 0.316))

	for x: float in [-0.514, 0.514]:
		k.mat(EISEN, 0.74, 0.48)
		k.box(Vector3(0.072, 1.045, 0.537), 0.009,
			Vector3(x, 0, 0.0395))

	for y: float in [-0.492, 0.497]:
		k.mat(PETROL, 0.52, 0.54)
		k.box(Vector3(1.06, 0.074, 0.569), 0.009,
			Vector3(0, y, 0.0375))

	# Kompressor mit gewölbten Enden und Mittelnaht.
	k.push(Vector3(0, -0.124, 0.013))
	k.mat(BLAU, 0.64, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.341), Vector2(0.119, -0.341),
		Vector2(0.162, -0.318), Vector2(0.185, -0.276),
		Vector2(0.185, 0.126), Vector2(0.174, 0.165),
		Vector2(0.143, 0.198), Vector2(0.091, 0.219),
		Vector2(0, 0.225),
	]), 18, 38.0)

	k.mat(STAHL, 0.84, 0.36)
	for y: float in [-0.245, 0.092]:
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			0.195, 0.031, 18, 0.004)

	k.mat(GRAPHIT, 0.65, 0.5)
	for i: int in 6:
		_scheibe(k, Vector3(0, -0.193 + i * 0.045, 0),
			Vector3.UP, 0.189, 0.012, 16, 0.001)
	k.pop()

	# Rippenregister mit echten Zwischenräumen.
	for d: float in [-1.0, 1.0]:
		var farbe := EIS if d < 0.0 else KUPFER

		k.mat(STAHL, 0.76, 0.44)
		for y: float in [-0.32, 0.02, 0.36]:
			k.box(Vector3(0.295, 0.032, 0.403), 0.004,
				Vector3(d * 0.35, y, 0.091))

		var weg := PackedVector3Array()
		weg.push_back(Vector3(d * 0.3, -0.502, 0.05))
		weg.push_back(Vector3(d * 0.3, -0.411, 0.05))
		weg.push_back(Vector3(d * 0.3, -0.384, -0.066))

		for j: int in 6:
			var y := -0.337 + float(j) * 0.119
			var x1 := d * (0.260 if j % 2 == 0 else 0.443)
			var x2 := d * (0.443 if j % 2 == 0 else 0.260)

			weg.push_back(Vector3(x1, y, -0.126))
			weg.push_back(Vector3(x2, y, -0.126))

			if j < 5:
				weg.push_back(Vector3(x2 + d * 0.016, y + 0.038, -0.126))
				weg.push_back(Vector3(x2 + d * 0.016, y + 0.081, -0.126))

		weg.push_back(Vector3(d * 0.243, 0.345, -0.126))
		weg.push_back(Vector3(d * 0.182, 0.376, -0.119))
		weg.push_back(Vector3(d * 0.107, 0.355, -0.061))
		weg.push_back(Vector3(d * 0.097, 0.060, -0.028))

		k.mat(farbe, 0.40 if d < 0.0 else 0.84, 0.43)
		k.tube(weg, 0.028, 8)

		k.mat(EIS if d < 0.0 else HEISS, 0.36, 0.54)
		for j: int in 5:
			var y := -0.337 + j * 0.119
			_scheibe(k, Vector3(d * 0.351, y, -0.126),
				Vector3.RIGHT, 0.034, 0.101, 10, 0.003)

		_wasser(k, d * 0.3)

	# Eisansatz an den unteren Windungen.
	k.mat(Color("d4e9e9"), 0.08, 0.34)
	for i: int in 5:
		var x := -0.407 + i * 0.033
		var h := 0.034 + 0.013 * float(i % 3)
		k.push(Vector3(x, -0.355 - h * 0.5, -0.141))
		k.cyl(0.003, h, 6, 0.0, 0.013)
		k.pop()

	# Ventilblock und Manometer.
	k.mat(PETROL, 0.53, 0.47)
	k.box(Vector3(0.298, 0.266, 0.316), 0.013,
		Vector3(0, 0.269, 0.141))
	k.mat(STAHL, 0.78, 0.4)
	k.box(Vector3(0.249, 0.234, 0.283), 0.012,
		Vector3(0, 0.265, -0.151))

	_instrument(k, Vector3(0, 0.282, -0.293), 0.096, -32.0)

	k.mat(GRAPHIT, 0.67, 0.48)
	k.box(Vector3(0.185, 0.059, 0.042), 0.004,
		Vector3(0, 0.172, -0.308))
	_schild(k, Vector3(0, 0.172, -0.330), "KALVARI", 0.025)

	k.mat(ROT, 0.42, 0.48)
	_scheibe(k, Vector3(0.087, 0.265, -0.318),
		Vector3.FORWARD, 0.018, 0.064, 10, 0.002)

	_kabel(k, 0.6)


# ---------------------------------------------------------------------------
# Klappradiator
# Acht getrennte dünne Platten liegen in den seitlichen Scheren.
# Der untere Rahmen bildet die Montagefläche auf der Außenhaut.
# ---------------------------------------------------------------------------

static func _klappradiator(k: MeshKit) -> void:
	k.mat(TITAN, 0.78, 0.43)
	for x: float in [-0.803, 0.803]:
		k.box(Vector3(0.094, 0.079, 1.3), 0.008,
			Vector3(x, -0.2105, 0))

	for z: float in [-0.602, 0.602]:
		k.box(Vector3(1.622, 0.076, 0.096), 0.008,
			Vector3(0, -0.211, z))

	k.mat(GRAPHIT, 0.76, 0.49)
	for z: float in [-0.32, 0.0, 0.32]:
		k.box(Vector3(1.588, 0.042, 0.049), 0.005,
			Vector3(0, -0.203, z))

	# Lamellen mit abwechselnden Endprofilen.
	for i: int in 8:
		var y := -0.144 + float(i) * 0.042
		var d := -1.0 if i % 2 == 0 else 1.0

		k.mat(Color("53677a") if i % 2 == 0 else Color("627789"),
			0.71, 0.43)
		k.box(Vector3(1.5, 0.022, 1.10), 0.003,
			Vector3(0, y, 0))

		k.mat(ALU, 0.83, 0.37)
		_scheibe(k, Vector3(0, y, d * 0.546), Vector3.RIGHT,
			0.017, 1.568, 10, 0.0015)

		for x: float in [-0.738, 0.738]:
			k.mat(STAHL, 0.79, 0.42)
			k.box(Vector3(0.039, 0.035, 1.05), 0.002,
				Vector3(x, y, 0))

	# Scherenarme an beiden Längsseiten.
	for d: float in [-1.0, 1.0]:
		var x := d * 0.792

		k.mat(EISEN, 0.81, 0.41)
		for z: float in [-0.518, 0.518]:
			k.box(Vector3(0.060, 0.378, 0.056), 0.006,
				Vector3(x, -0.007, z))

		for j: int in 2:
			var z0 := -0.515 + float(j) * 0.515
			var z1 := z0 + 0.515

			k.mat(ALU, 0.82, 0.37)
			_holm(k, Vector3(x - d * 0.014, -0.176, z0),
				Vector3(x - d * 0.014, 0.175, z1), 0.024, 0.042)
			k.mat(STAHL, 0.8, 0.43)
			_holm(k, Vector3(x + d * 0.014, 0.175, z0),
				Vector3(x + d * 0.014, -0.176, z1), 0.024, 0.042)

			k.mat(GRAPHIT, 0.78, 0.47)
			_scheibe(k, Vector3(x, 0, (z0 + z1) * 0.5),
				Vector3.RIGHT, 0.033, 0.082, 12, 0.003)

			_bolzen(k, Vector3(x + d * 0.041, 0, (z0 + z1) * 0.5),
				Vector3(d, 0, 0), 0.012)

		k.mat(TITAN, 0.76, 0.43)
		k.box(Vector3(0.065, 0.050, 1.195), 0.005,
			Vector3(x, 0.175, 0))

	# Scharnierleiste mit abgesetzten Lagerhülsen.
	k.mat(EISEN, 0.8, 0.4)
	_scheibe(k, Vector3(0, 0.209, 0.583),
		Vector3.RIGHT, 0.026, 1.66, 16, 0.003)

	for i: int in 7:
		var x := -0.714 + i * 0.238
		k.mat(ALU if i % 2 == 0 else STAHL, 0.82, 0.38)
		_rohr(k, Vector3(x - 0.101, 0.209, 0.583),
			Vector3(x + 0.101, 0.209, 0.583), 0.041, 0.024, 12)

		k.mat(STAHL, 0.81, 0.41)
		k.box(Vector3(0.093, 0.028, 0.107), 0.004,
			Vector3(x, 0.173, 0.528))

	# Außenliegende Kühlkanäle der obersten Platte.
	k.mat(CHROM, 0.82, 0.39)
	for i: int in 9:
		var z := -0.463 + float(i) * 0.110
		_scheibe(k, Vector3(0, 0.162, z), Vector3.RIGHT,
			0.008, 1.405, 8, 0.0)

	_schild(k, Vector3(0, -0.210, -0.650), "ASTERION", 0.034)


# Ursprung auf der Scharnierachse. Das Blatt erstreckt sich nach -Z.
static func _radiatorlamelle(k: MeshKit) -> void:
	k.mat(Color("50687b"), 0.75, 0.4)
	k.box(Vector3(1.5, 0.018, 1.086), 0.002,
		Vector3(0, -0.004, -0.557))

	k.mat(ALU, 0.84, 0.36)
	for x: float in [-0.735, 0.735]:
		k.box(Vector3(0.030, 0.032, 1.062), 0.002,
			Vector3(x, 0, -0.561))

	# Das Scharnier liegt mit seiner Achse auf der hinteren Blattkante.
	k.mat(STAHL, 0.83, 0.4)
	_scheibe(k, Vector3.ZERO, Vector3.RIGHT, 0.012, 1.48, 12, 0.001)

	for i: int in 5:
		var x := -0.6 + i * 0.3
		_rohr(k, Vector3(x - 0.102, 0, 0),
			Vector3(x + 0.102, 0, 0), 0.0175, 0.011, 12)

	# Flache, aufgelötete Schlange mit halbkreisförmigen Umkehrbögen.
	var p := PackedVector3Array()
	var y := 0.009
	var abstand := 0.121

	for i: int in 8:
		var d := 1.0 if i % 2 == 0 else -1.0
		var z := -0.119 - i * abstand
		p.push_back(Vector3(-d * 0.625, y, z))
		p.push_back(Vector3(d * 0.625, y, z))

		if i < 7:
			for j: int in range(1, 6):
				var t := PI * float(j) / 6.0
				p.push_back(Vector3(
					d * (0.625 + sin(t) * abstand * 0.5),
					y,
					z - (1.0 - cos(t)) * abstand * 0.5
				))

	k.mat(CHROM, 0.89, 0.31)
	k.tube(p, 0.0085, 7)

	k.mat(MESSING, 0.77, 0.4)
	for z: float in [-0.119, -0.966]:
		_scheibe(k, Vector3(-0.643, 0.007, z),
			Vector3.RIGHT, 0.010, 0.060, 8, 0.0)


# ---------------------------------------------------------------------------
# Kreiselblock
# Zwei horizontale Ringbügel und vier senkrechte Streben bilden den Käfig.
# Alle Innenkanten bleiben außerhalb der freien Kugel mit Radius 0,36.
# ---------------------------------------------------------------------------

static func _kreisel(k: MeshKit) -> void:
	k.mat(VIOLETT, 0.57, 0.51)

	for y: float in [-0.436, 0.385]:
		_rohr(k, Vector3(0, y - 0.031, 0), Vector3(0, y + 0.031, 0),
			0.465, 0.361, 32)

	# Rückwärtige Montageholme und vier äußere Längsverbindungen.
	for d: float in [-1.0, 1.0]:
		k.mat(EISEN, 0.78, 0.43)
		k.box(Vector3(0.087, 0.878, 0.078), 0.009,
			Vector3(d * 0.192, -0.027, 0.436))

		for z: float in [-0.294, 0.294]:
			k.mat(STAHL, 0.81, 0.39)
			_scheibe(k, Vector3(d * 0.294, -0.027, z),
				Vector3.UP, 0.031, 0.846, 12, 0.003)

			k.mat(VIOLETT, 0.56, 0.52)
			for y: float in [-0.405, 0.352]:
				_scheibe(k, Vector3(d * 0.294, y, z),
					Vector3.UP, 0.044, 0.068, 12, 0.004)

	# Versteifungsringe in der Äquatorebene.
	k.mat(TITAN, 0.8, 0.4)
	for y: float in [-0.106, 0.106]:
		_ring(k, Vector3(0, y, 0), Vector3.UP, 0.416, 0.024, 32, 8)

	# Die beiden Lagerbrücken liegen vollständig oberhalb und unterhalb
	# des freien Kugelraums.
	for d: float in [-1.0, 1.0]:
		var y := 0.386 if d > 0 else -0.427

		k.mat(VIOLETT, 0.58, 0.48)
		k.box(Vector3(0.95, 0.045, 0.104), 0.007,
			Vector3(0, y, 0))
		k.box(Vector3(0.102, 0.044, 0.918), 0.006,
			Vector3(0, y, 0))

		k.mat(GRAPHIT, 0.78, 0.45)
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			0.129, 0.047, 20, 0.005)

		k.mat(ALU, 0.86, 0.35)
		var ya := 0.374 if d > 0 else -0.456
		_rohr(k, Vector3(0, ya - 0.011, 0),
			Vector3(0, ya + 0.011, 0), 0.093, 0.047, 16)

		for i: int in 4:
			var a := float(i) * PI * 0.5 + PI * 0.25
			k.mat(MESSING, 0.83, 0.34)
			_scheibe(k,
				Vector3(0.104 * cos(a), y + d * 0.025, 0.104 * sin(a)),
				Vector3.UP, 0.011, 0.014, 6, 0.001)

	k.mat(GRAPHIT, 0.75, 0.46)
	_scheibe(k, Vector3(0, -0.459, 0), Vector3.UP,
		0.066, 0.032, 16, 0.003)

	# Anschlusskasten auf der vorderen Querstrebe.
	k.mat(VIOLETT, 0.54, 0.53)
	k.box(Vector3(0.296, 0.091, 0.075), 0.008,
		Vector3(0, -0.392, -0.4375))
	_schild(k, Vector3(0, -0.392, -0.474), "HBS", 0.039)

	_kabel(k, 0.475)


static func _kreiselrad(k: MeshKit) -> void:
	k.mat(GRAPHIT, 0.88, 0.35)
	k.lathe(PackedVector2Array([
		Vector2(0.317, -0.126),
		Vector2(0.336, -0.113),
		Vector2(0.340, -0.099),
		Vector2(0.340, 0.099),
		Vector2(0.336, 0.113),
		Vector2(0.317, 0.126),
		Vector2(0.271, 0.126),
		Vector2(0.254, 0.109),
		Vector2(0.254, -0.109),
		Vector2(0.271, -0.126),
		Vector2(0.317, -0.126),
	]), 32, 28.0)

	k.mat(ALU, 0.87, 0.34)
	for y: float in [-0.088, 0.088]:
		_rohr(k, Vector3(0, y - 0.010, 0),
			Vector3(0, y + 0.010, 0), 0.339, 0.331, 32)

	k.mat(STAHL, 0.84, 0.38)
	_scheibe(k, Vector3.ZERO, Vector3.UP, 0.087, 0.260, 20, 0.008)

	for i: int in 8:
		var a := float(i) * 45.0
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		k.mat(TITAN, 0.79, 0.4)
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.extrude(PackedVector2Array([
			Vector2(0.054, -0.037),
			Vector2(0.102, -0.041),
			Vector2(0.229, -0.021),
			Vector2(0.272, -0.035),
			Vector2(0.272, 0.035),
			Vector2(0.218, 0.021),
			Vector2(0.091, 0.045),
			Vector2(0.054, 0.039),
		]), 0.069, 0.005)
		k.pop()

		k.mat(ALU, 0.83, 0.38)
		k.box(Vector3(0.188, 0.019, 0.019), 0.003,
			Vector3(0.170, 0.038, 0))
		k.pop()

	for d: float in [-1.0, 1.0]:
		k.mat(CHROM, 0.89, 0.28)
		_scheibe(k, Vector3(0, d * 0.162, 0),
			Vector3.UP, 0.043, 0.096, 16, 0.004)
		k.mat(MESSING, 0.84, 0.35)
		_scheibe(k, Vector3(0, d * 0.132, 0),
			Vector3.UP, 0.064, 0.021, 16, 0.002)

	# Unwuchtmarkierung am schweren Kranz.
	k.mat(GELB, 0.29, 0.54)
	k.box(Vector3(0.041, 0.015, 0.050), 0.002,
		Vector3(0, 0.125, -0.295))


# ---------------------------------------------------------------------------
# Radarsockel und Schlitzstrahler
# Der Sockel endet bei y = 0,7. Die Auflage des Balkens beginnt bei y = 0.
# ---------------------------------------------------------------------------

static func _radar(k: MeshKit) -> void:
	k.mat(EISEN, 0.79, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.382, 0),
		Vector2(0.400, 0.014), Vector2(0.400, 0.053),
		Vector2(0.384, 0.068), Vector2(0.315, 0.068),
		Vector2(0.300, 0.092), Vector2(0, 0.092),
	]), 24, 27.0)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_bolzen(k, Vector3(0.355 * cos(a), 0.068, 0.355 * sin(a)),
			Vector3.UP, 0.017)

	k.mat(Color("b7b7a4"), 0.49, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.077), Vector2(0.288, 0.077),
		Vector2(0.302, 0.102), Vector2(0.302, 0.170),
		Vector2(0.277, 0.208), Vector2(0.222, 0.424),
		Vector2(0.222, 0.483), Vector2(0.250, 0.501),
		Vector2(0.250, 0.542), Vector2(0, 0.542),
	]), 20, 32.0)

	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, i * 45.0, 0))
		k.mat(STAHL, 0.74, 0.44)
		k.extrude(PackedVector2Array([
			Vector2(0.278, 0.079), Vector2(0.347, 0.079),
			Vector2(0.341, 0.121), Vector2(0.227, 0.447),
			Vector2(0.209, 0.447),
		]), 0.027, 0.003)
		k.pop()

	k.mat(GRAPHIT, 0.79, 0.4)
	_scheibe(k, Vector3(0, 0.558, 0), Vector3.UP,
		0.263, 0.050, 24, 0.005)

	k.mat(ALU, 0.87, 0.34)
	_scheibe(k, Vector3(0, 0.603, 0), Vector3.UP,
		0.226, 0.058, 24, 0.006)

	k.mat(SCHWARZ, 0.65, 0.49)
	_ring(k, Vector3(0, 0.626, 0), Vector3.UP,
		0.202, 0.014, 24, 6)

	k.mat(CHROM, 0.91, 0.29)
	_scheibe(k, Vector3(0, 0.662, 0), Vector3.UP,
		0.167, 0.076, 24, 0.006)

	k.mat(BLAU, 0.52, 0.52)
	k.box(Vector3(0.250, 0.164, 0.104), 0.013,
		Vector3(0, 0.284, -0.257))
	k.mat(GRAPHIT, 0.72, 0.46)
	k.box(Vector3(0.206, 0.120, 0.022), 0.004,
		Vector3(0, 0.284, -0.313))

	_schild(k, Vector3(0, 0.305, -0.325), "TKM", 0.033)

	k.mat(GRUEN, 0.12, 0.31, 0.42)
	_scheibe(k, Vector3(0.066, 0.254, -0.326),
		Vector3.FORWARD, 0.009, 0.010, 10, 0.001)

	for x: float in [-0.088, 0.088]:
		_schraube(k, Vector3(x, 0.252, -0.324))


static func _radarbalken(k: MeshKit) -> void:
	# Drehauflage und symmetrischer Tragbügel.
	k.mat(GRAPHIT, 0.78, 0.42)
	_scheibe(k, Vector3(0, 0.029, 0), Vector3.UP,
		0.158, 0.058, 20, 0.004)

	k.mat(STAHL, 0.81, 0.39)
	k.box(Vector3(0.415, 0.081, 0.235), 0.012,
		Vector3(0, 0.078, 0.023))

	for d: float in [-1.0, 1.0]:
		k.mat(TITAN, 0.79, 0.42)
		_holm(k, Vector3(d * 0.104, 0.065, 0.065),
			Vector3(d * 0.495, 0.165, 0.065), 0.050, 0.066)

	# Tragende Rückwanne mit konisch zulaufenden Enden.
	k.mat(Color("a9a495"), 0.51, 0.54)
	k.push(Vector3(0, 0, 0.045))
	k.extrude(PackedVector2Array([
		Vector2(-0.95, 0.156),
		Vector2(-0.895, 0.108),
		Vector2(-0.246, 0.108),
		Vector2(-0.188, 0.085),
		Vector2(0.188, 0.085),
		Vector2(0.246, 0.108),
		Vector2(0.895, 0.108),
		Vector2(0.95, 0.156),
		Vector2(0.95, 0.342),
		Vector2(0.895, 0.400),
		Vector2(-0.895, 0.400),
		Vector2(-0.95, 0.342),
	]), 0.260, 0.012)
	k.pop()

	k.mat(GRAPHIT, 0.74, 0.42)
	k.box(Vector3(1.807, 0.207, 0.078), 0.008,
		Vector3(0, 0.254, -0.116))

	# Zwei Reihen versetzter Schlitze zwischen den Wellenleiterstegen.
	k.mat(SCHWARZ, 0.68, 0.52)
	k.box(Vector3(1.729, 0.151, 0.021), 0.004,
		Vector3(0, 0.254, -0.154))

	k.mat(ALU, 0.85, 0.38)
	for y: float in [0.177, 0.254, 0.331]:
		k.box(Vector3(1.747, 0.013, 0.021), 0.002,
			Vector3(0, y, -0.1645))

	for rang: int in 2:
		for i: int in 22:
			var x := -0.823 + i * 0.0765 + rang * 0.018
			var y := 0.216 + rang * 0.077
			k.push(Vector3(x, y, -0.165),
				Vector3(0, 0, -17.0 if rang == 0 else 17.0))
			k.mat(MESSING, 0.79, 0.39)
			k.box(Vector3(0.015, 0.059, 0.019), 0.0015)
			k.pop()

	for d: float in [-1.0, 1.0]:
		k.mat(OCHSENBLUT, 0.49, 0.52)
		k.box(Vector3(0.057, 0.203, 0.081), 0.006,
			Vector3(d * 0.905, 0.253, -0.116))

		for y: float in [0.185, 0.320]:
			_schraube(k, Vector3(d * 0.905, y, -0.157), 0.009)

	_schild(k, Vector3(0, 0.129, -0.087), "TKM-19", 0.024)


# ---------------------------------------------------------------------------
# Prallschild
# Die beiden Bleche sind eigenständige geschlossene Netze.
# Nur das vordere Blech erhält einen Durchschuss.
# Vier mal vier Bolzen und der umlaufende Rand verbinden beide Wände.
# ---------------------------------------------------------------------------

static func _einschlag(p: Vector2, hinten: bool) -> float:
	var a := p.distance_to(Vector2(-0.375, 0.375))
	var b := p.distance_to(Vector2(0.458333, 0.208333))
	var c := p.distance_to(Vector2(0.125, -0.541667))

	if hinten:
		return 0.022 * exp(-a * a / 0.015)

	var tief := 0.044 * exp(-a * a / 0.011)
	tief += 0.029 * exp(-b * b / 0.007)
	tief += 0.021 * exp(-c * c / 0.005)
	return tief


static func _blechpunkt(i: int, j: int, hinten: bool,
		rueckseite: bool) -> Vector3:
	var x := -1.0 + float(i) / 12.0
	var y := -1.0 + float(j) / 12.0
	var p := Vector2(x, y)
	var z := 0.0

	if hinten:
		if rueckseite:
			z = 0.140
		else:
			z = 0.066 + _einschlag(p, true)
	else:
		z = (-0.112 if rueckseite else -0.140) + _einschlag(p, false)

		# Ausgebrochene Ecken am Durchschuss.
		if i >= 7 and i <= 8 and j >= 16 and j <= 17:
			var dx := -1.0 if i == 7 else 1.0
			var dy := -1.0 if j == 16 else 1.0
			x += dx * (0.011 if j == 16 else 0.020)
			y += dy * (0.019 if i == 7 else 0.009)
			z += 0.016 if i == j - 9 else 0.006

	return Vector3(x, y, z)


static func _flaeche(k: MeshKit, a: Vector3, b: Vector3,
		c: Vector3, d: Vector3, soll: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(soll) < 0.0:
		n = -n

	var m := (c - a).cross(d - a).normalized()
	if m.dot(soll) < 0.0:
		m = -m

	k.tri(k.vert(a, n), k.vert(b, n), k.vert(c, n))
	k.tri(k.vert(a, m), k.vert(c, m), k.vert(d, m))


static func _prallblech(k: MeshKit, hinten: bool) -> void:
	var vorn := PackedVector3Array()
	var ruecken := PackedVector3Array()

	for j: int in 25:
		for i: int in 25:
			vorn.push_back(_blechpunkt(i, j, hinten, false))
			ruecken.push_back(_blechpunkt(i, j, hinten, true))

	for j: int in 24:
		for i: int in 24:
			if not hinten and i == 7 and j == 16:
				continue

			var a := j * 25 + i
			var b := a + 1
			var c := a + 26
			var d := a + 25

			var p := Vector2(
				-1.0 + (float(i) + 0.5) / 12.0,
				-1.0 + (float(j) + 0.5) / 12.0
			)
			var schaden := _einschlag(p, hinten)

			if hinten:
				k.mat(EISEN if schaden < 0.005 else STAHL, 0.77, 0.47)
			elif schaden > 0.017:
				k.mat(TITAN, 0.85, 0.39)
			elif schaden > 0.005:
				k.mat(Color("8e8d82"), 0.69, 0.51)
			else:
				k.mat(Color("b9b7a8"), 0.58, 0.53)

			_flaeche(k, vorn[a], vorn[b], vorn[c], vorn[d],
				Vector3.FORWARD)

			k.mat(GRAPHIT if hinten else STAHL, 0.78, 0.49)
			_flaeche(k, ruecken[a], ruecken[b], ruecken[c], ruecken[d],
				Vector3.BACK)

			# Außenkanten und die vier Innenwände des Durchschusses.
			k.mat(STAHL, 0.81, 0.44)

			if i == 0 or (not hinten and i == 8 and j == 16):
				_flaeche(k, vorn[a], vorn[d], ruecken[d], ruecken[a],
					Vector3.LEFT)

			if i == 23 or (not hinten and i == 6 and j == 16):
				_flaeche(k, vorn[b], vorn[c], ruecken[c], ruecken[b],
					Vector3.RIGHT)

			if j == 0 or (not hinten and i == 7 and j == 17):
				_flaeche(k, vorn[a], vorn[b], ruecken[b], ruecken[a],
					Vector3.DOWN)

			if j == 23 or (not hinten and i == 7 and j == 15):
				_flaeche(k, vorn[d], vorn[c], ruecken[c], ruecken[d],
					Vector3.UP)


static func _prallschild(k: MeshKit) -> void:
	_prallblech(k, false)
	_prallblech(k, true)

	# Die Bolzen reichen auf beiden Seiten mindestens 10 mm ins Blech.
	for i: int in 4:
		for j: int in 4:
			var x := -0.81 + float(i) * 0.54
			var y := -0.81 + float(j) * 0.54

			k.mat(STAHL, 0.83, 0.4)
			_stab(k, Vector3(x, y, -0.125),
				Vector3(x, y, 0.082), 0.023, 8, 0.0)

			k.mat(TITAN, 0.78, 0.42)
			for z: float in [-0.108, 0.063]:
				_scheibe(k, Vector3(x, y, z), Vector3.BACK,
					0.042, 0.018, 10, 0.0)

	# Geschlossener Rand mit zurückgesetzten Eckverbindungen.
	k.mat(GRAPHIT, 0.77, 0.47)
	for d: float in [-1.0, 1.0]:
		k.box(Vector3(0.032, 1.945, 0.202), 0.004,
			Vector3(d * 0.975, 0, -0.023))
		k.box(Vector3(1.964, 0.032, 0.202), 0.004,
			Vector3(0, d * 0.975, -0.023))

	# Eingelassene Kennzeichnung im oberen Rand zwischen den Blechen.
	k.mat(EISEN, 0.69, 0.46)
	k.box(Vector3(0.310, 0.018, 0.126), 0.003,
		Vector3(0, 0.989, -0.023))

	k.push(Vector3(0, 0.997, -0.023), Vector3(90, 0, 0))
	_schild(k, Vector3.ZERO, "HBS", 0.028)
	k.pop()

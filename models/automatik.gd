extends RefCounted

const STAHL := Color("587482")
const DUNKEL := Color("354b57")
const EISEN := Color("444e51")
const BLANK := Color("a5aca6")
const CREME := Color("d8d1b8")
const LACK := Color("a2ada4")
const GRUEN := Color("356451")
const GUMMI := Color("20282a")
const SCHWARZ := Color("10191b")
const GLAS := Color("102522")
const GELB := Color("dfb334")
const ORANGE := Color("d67532")
const MESSING := Color("b49a5e")
const KUPFER := Color("b57450")
const ROT := Color("b7463e")
const BLAU := Color("397eaf")
const LED := Color("81efad")
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"rt_grossanzeige",
		"rt_laufschrift",
		"rt_nebenrechner",
		"rt_fuehler_bewegung",
		"rt_fuehler_waerme",
		"rt_fuehler_leck",
		"rt_warnleuchte"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"rt_grossanzeige": _grossanzeige(k)
		"rt_laufschrift": _laufschrift(k)
		"rt_nebenrechner": _nebenrechner(k)
		"rt_fuehler_bewegung": _bewegung(k)
		"rt_fuehler_waerme": _waerme(k)
		"rt_fuehler_leck": _leck(k)
		"rt_warnleuchte": _warnleuchte(k)
	return k.recenter()


# Gemeinsame Beschlaege und Bedienbauteile.
static func _blech(k: MeshKit, c: Color, p: Vector3, size: Vector3, b: float = 0.004) -> void:
	k.mat(c, 0.38, 0.54).box(size, b, p)


static func _platte(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, r: float, b: float = 0.003) -> void:
	k.mat(c, 0.36, 0.52).push(p)
	k.extrude(MeshKit.round_rect(w, h, r, 3), d, b)
	k.pop()


static func _scheibe(k: MeshKit, c: Color, p: Vector3, r: float, d: float, n: int = 12, b: float = 0.001) -> void:
	k.mat(c, 0.58, 0.42).push_dir(p, F)
	k.cyl(r, d, n, b)
	k.pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, r: float, draht: float, n: int = 16) -> void:
	k.mat(c, 0.56, 0.43).push_dir(p, F)
	k.torus(r, draht, n, 6)
	k.pop()


static func _schraube(k: MeshKit, p: Vector3, r: float) -> void:
	k.mat(BLANK, 0.78, 0.38).bolt(p - F * (r * 0.22), F, r)


static func _schrift(k: MeshKit, p: Vector3, wort: String, h: float, c: Color = CREME) -> void:
	k.mat(c, 0.06, 0.66).push(p, Vector3(0, 180, 0))
	k.label(wort, h)
	k.pop()


static func _rohr(k: MeshKit, c: Color, punkte: PackedVector3Array, r: float, n: int = 6) -> void:
	k.mat(c, 0.55, 0.43).tube(punkte, r, n)


# Oberkante des Anschlusses ist gleichzeitig die obere Modellgrenze.
# Der gelbe Kennring und der Bund haben jeweils 45 mm Aussenradius.
static func _stutzen(k: MeshKit, oben: float, z: float) -> void:
	k.push(Vector3(0, oben, z))
	k.mat(EISEN, 0.66, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.049),
		Vector2(0.041, -0.049),
		Vector2(0.045, -0.045),
		Vector2(0.045, -0.033),
		Vector2(0.039, -0.029),
		Vector2(0.039, -0.004),
		Vector2(0.036, 0.0),
		Vector2(0.028, 0.0),
		Vector2(0.026, -0.004),
		Vector2(0.026, -0.025),
		Vector2(0.0, -0.025)
	]), 12)
	k.mat(GELB, 0.24, 0.46)
	k.push(Vector3(0, -0.019, 0)).cyl(0.045, 0.012, 12, 0.0015).pop()
	k.mat(GUMMI, 0.05, 0.76)
	k.push(Vector3(0, -0.011, 0)).cyl(0.0265, 0.005, 12, 0.0007).pop()
	k.pop()


# Freie, senkrechte Bildflaeche. Die Dichtung liegt hinter der Glasebene.
static func _glas(k: MeshKit, y: float, z: float, w: float, h: float) -> void:
	_blech(k, GUMMI, Vector3(0, y, z + 0.016), Vector3(w + 0.024, h + 0.024, 0.022), 0.005)
	k.mat(GLAS, 0.16, 0.16)
	k.box(Vector3(w, h, 0.016), 0.0, Vector3(0, y, z + 0.008))


static func _grossanzeige(k: MeshKit) -> void:
	# Gehaeuse bis y=0.71, Anschluss bis y=0.75.
	# Vorderkante der Eckbeschlaege -0.10, Glas -0.09.
	_platte(k, DUNKEL, Vector3(0, -0.02, 0.030), 2.344, 1.402, 0.140, 0.063, 0.012)
	_platte(k, EISEN, Vector3(0, -0.02, 0.079), 2.236, 1.302, 0.034, 0.053, 0.007)
	_platte(k, STAHL, Vector3(0, -0.02, -0.030), 2.400, 1.460, 0.104, 0.050, 0.012)

	_glas(k, 0.05, -0.090, 2.20, 1.24)

	# Schmale obere Falz und massiver unterer Serviceholm.
	_blech(k, DUNKEL, Vector3(0, 0.691, -0.082), Vector3(2.224, 0.038, 0.024), 0.005)
	_blech(k, GRUEN, Vector3(0, -0.654, -0.078), Vector3(2.238, 0.146, 0.032), 0.009)
	_blech(k, EISEN, Vector3(0, -0.725, -0.066), Vector3(2.270, 0.050, 0.042), 0.007)

	for s: float in [-1.0, 1.0]:
		_blech(k, DUNKEL, Vector3(s * 1.151, 0.050, -0.078), Vector3(0.084, 1.268, 0.032), 0.008)
		_blech(k, LACK, Vector3(s * 1.115, 0.050, -0.090), Vector3(0.014, 1.212, 0.013), 0.003)

		# Ausgeklinkte Eckschuhe auf den seitlichen Rahmenholmen.
		for t: float in [-1.0, 1.0]:
			var y: float = 0.635 if t > 0.0 else -0.660
			var farbe: Color = LACK if s < 0.0 and t < 0.0 else STAHL
			k.mat(farbe, 0.49, 0.48)
			k.push(Vector3(s * 1.151, y, -0.081))
			k.extrude(PackedVector2Array([
				Vector2(-0.043, -0.061),
				Vector2(0.030, -0.061),
				Vector2(0.049, -0.042),
				Vector2(0.049, 0.040),
				Vector2(0.028, 0.061),
				Vector2(-0.043, 0.061)
			]), 0.038, 0.005)
			k.pop()

		# Drei eingesenkte Sechskantbolzen je Seite.
		for y: float in [-0.485, 0.050, 0.525]:
			_scheibe(k, GUMMI, Vector3(s * 1.154, y, -0.091), 0.025, 0.008, 12, 0.001)
			k.mat(BLANK, 0.82, 0.35).push_dir(Vector3(s * 1.154, y, -0.095), F)
			k.cyl(0.016, 0.009, 6, 0.0015)
			k.pop()

		# Rueckseitige Tragschienen mit Langlochplatten.
		_blech(k, EISEN, Vector3(s * 0.877, -0.023, 0.084), Vector3(0.113, 1.196, 0.032), 0.006)
		for y: float in [-0.510, 0.465]:
			_blech(k, GUMMI, Vector3(s * 0.877, y, 0.097), Vector3(0.043, 0.119, 0.006), 0.002)
			_blech(k, DUNKEL, Vector3(s * 0.877, y, 0.098), Vector3(0.022, 0.082, 0.004), 0.001)

		# Entlueftung in zwei Gruppen auf der oberen Schmalseite.
		for i: int in 15:
			var x: float = s * (0.154 + i * 0.061)
			_blech(k, SCHWARZ, Vector3(x, 0.707, -0.009), Vector3(0.036, 0.006, 0.084), 0.002)
			_blech(k, LACK, Vector3(x + 0.014, 0.708, -0.009), Vector3(0.005, 0.004, 0.072), 0.001)

	# Verschraubte, anders lackierte Wartungsblende.
	_platte(k, CREME, Vector3(0.770, -0.651, -0.093), 0.434, 0.091, 0.014, 0.013, 0.003)
	_schrift(k, Vector3(0.770, -0.651, -0.104), "RT-24 / 06", 0.040, DUNKEL)
	for x: float in [-0.934, -0.853, -0.772]:
		_blech(k, GUMMI, Vector3(x, -0.655, -0.094), Vector3(0.057, 0.036, 0.012), 0.004)
		var leuchtfarbe: Color = LED if x < -0.9 else LACK
		k.mat(leuchtfarbe, 0.12, 0.31, 0.55 if x < -0.9 else 0.0)
		k.box(Vector3(0.036, 0.016, 0.008), 0.002, Vector3(x, -0.655, -0.096))

	_stutzen(k, 0.75, 0.0)


static func _laufschrift(k: MeshKit) -> void:
	_platte(k, DUNKEL, Vector3(0, -0.020, 0.013), 2.366, 0.284, 0.114, 0.028, 0.007)
	_platte(k, STAHL, Vector3(0, -0.020, -0.022), 2.400, 0.300, 0.068, 0.027, 0.007)
	_glas(k, 0.0, -0.064, 2.24, 0.20)

	_blech(k, GRUEN, Vector3(0, 0.119, -0.056), Vector3(2.250, 0.030, 0.028), 0.004)
	_blech(k, GRUEN, Vector3(0, -0.134, -0.054), Vector3(2.258, 0.060, 0.032), 0.006)
	_blech(k, LACK, Vector3(0, -0.156, -0.065), Vector3(2.153, 0.009, 0.010), 0.002)

	for s: float in [-1.0, 1.0]:
		_blech(k, CREME if s > 0 else LACK, Vector3(s * 1.162, -0.016, -0.047), Vector3(0.070, 0.272, 0.038), 0.008)
		_blech(k, DUNKEL, Vector3(s * 1.162, -0.010, -0.064), Vector3(0.042, 0.107, 0.012), 0.004)
		for y: float in [-0.116, 0.084]:
			_schraube(k, Vector3(s * 1.162, y, -0.060), 0.012)

		# Hinten gefaltete Haltewinkel.
		for x: float in [0.382, 0.958]:
			_platte(k, EISEN, Vector3(s * x, -0.019, 0.060), 0.140, 0.226, 0.020, 0.016, 0.004)
			_blech(k, GUMMI, Vector3(s * x, -0.014, 0.066), Vector3(0.030, 0.135, 0.008), 0.002)
			for y: float in [-0.100, 0.061]:
				k.mat(BLANK, 0.72, 0.41).push_dir(Vector3(s * x, y, 0.065), Vector3.BACK)
				k.cyl(0.014, 0.010, 6, 0.001)
				k.pop()

		# Kiemen im oberen Blech, mit abgesetzter Falzkante.
		for i: int in 12:
			var x: float = s * (0.178 + i * 0.073)
			_blech(k, GUMMI, Vector3(x, 0.129, 0.004), Vector3(0.042, 0.008, 0.064), 0.002)
			_blech(k, BLANK, Vector3(x - 0.016, 0.132, 0.004), Vector3(0.008, 0.008, 0.060), 0.002)

	# Ersatzlasche mit zwei kurzen Nietkoepfen am unteren Saum.
	_blech(k, LACK, Vector3(-0.831, -0.135, -0.064), Vector3(0.236, 0.042, 0.012), 0.003)
	for x: float in [-0.922, -0.740]:
		_scheibe(k, EISEN, Vector3(x, -0.135, -0.067), 0.009, 0.006, 8, 0.001)
	_schrift(k, Vector3(0.812, -0.133, -0.074), "ZEILE 04", 0.025)
	_stutzen(k, 0.17, 0.0)


# Schraegpult mit zwei parallelen Buchsenreihen.
# Lokales -Z ist die Normale der Bedienflaeche.
static func _patchfeld(k: MeshKit) -> void:
	k.push(Vector3(0, 0.004, -0.153), Vector3(35, 0, 0))
	_platte(k, DUNKEL, Vector3.ZERO, 0.826, 0.407, 0.052, 0.027, 0.007)
	_platte(k, LACK, Vector3(0, 0.003, -0.028), 0.785, 0.362, 0.018, 0.016, 0.004)
	_blech(k, GRUEN, Vector3(0, 0.075, -0.038), Vector3(0.734, 0.175, 0.014), 0.004)

	var farben: Array[Color] = [ROT, GELB, BLAU, Color("63a98b")]
	var links: Array[float] = [-0.300, -0.138, 0.024, 0.186]
	var rechts: Array[float] = [-0.186, -0.024, 0.138, 0.300]
	for i: int in 4:
		var a: float = links[i]
		var b: float = rechts[i]
		var c: Color = farben[i]
		var versatz: float = 0.008 * float(i % 2)
		for p: Vector2 in [Vector2(a, 0.124), Vector2(b, 0.027)]:
			_scheibe(k, EISEN, Vector3(p.x, p.y, -0.048), 0.025, 0.014, 8, 0.002)
			_scheibe(k, MESSING, Vector3(p.x, p.y, -0.058), 0.018, 0.018, 10, 0.0015)
			_scheibe(k, c, Vector3(p.x, p.y, -0.074), 0.013, 0.028, 10, 0.002)
		var kabel := PackedVector3Array([
			Vector3(a, 0.124, -0.081),
			Vector3(a, 0.124, -0.107),
			Vector3(a + 0.014, 0.115, -0.130 - versatz),
			Vector3(a + 0.061, 0.080, -0.145 - versatz),
			Vector3(b - 0.014, 0.040, -0.129 - versatz),
			Vector3(b, 0.027, -0.108),
			Vector3(b, 0.027, -0.081)
		])
		k.mat(c, 0.05, 0.63).tube(MeshKit.smooth_points(kabel, 3), 0.008, 7)

	# Freie Buchsen in den Zwischenraeumen.
	for i: int in 3:
		var x: float = -0.162 + 0.162 * i
		_scheibe(k, MESSING, Vector3(x, 0.075, -0.050), 0.016, 0.012, 10, 0.001)
		_scheibe(k, SCHWARZ, Vector3(x, 0.075, -0.057), 0.010, 0.005, 10, 0.0005)

	for row: int in 2:
		var y: float = -0.058 - row * 0.076
		_blech(k, EISEN, Vector3(0, y, -0.037), Vector3(0.729, 0.056, 0.012), 0.003)
		for i: int in 8:
			var x: float = -0.305 + i * 0.087
			var richtung: float = -1.0 if (i + row * 3) % 5 < 2 else 1.0
			_scheibe(k, BLANK, Vector3(x, y, -0.047), 0.015, 0.013, 6, 0.001)
			_scheibe(k, GUMMI, Vector3(x, y, -0.054), 0.010, 0.009, 8, 0.001)
			var fuss := Vector3(x, y, -0.055)
			var spitze := Vector3(x, y + richtung * 0.014, -0.083)
			_rohr(k, BLANK, PackedVector3Array([fuss, spitze]), 0.004, 6)
			k.mat(CREME if i != 6 else ROT, 0.12, 0.47)
			k.push_dir(spitze, spitze - fuss).cyl(0.007, 0.018, 8, 0.0015).pop()
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_schraube(k, Vector3(s * 0.380, t * 0.166, -0.036), 0.009)
	k.pop()


static func _kartenschrank(k: MeshKit) -> void:
	_platte(k, DUNKEL, Vector3(0, -0.482, 0.020), 0.880, 0.636, 0.520, 0.034, 0.010)
	_platte(k, SCHWARZ, Vector3(0, -0.492, -0.239), 0.777, 0.480, 0.026, 0.024, 0.004)

	# Einzelne Steckkarten mit Griffnasen, Kontaktleisten und Statuspunkten.
	for i: int in 9:
		var x: float = -0.316 + i * 0.079
		var c: Color = GRUEN if i != 5 else Color("8c805a")
		_blech(k, c, Vector3(x, -0.486, -0.244), Vector3(0.048, 0.394, 0.039), 0.003)
		_blech(k, LACK, Vector3(x - 0.018, -0.486, -0.263), Vector3(0.009, 0.366, 0.009), 0.001)
		for j: int in 3:
			_blech(k, GUMMI, Vector3(x + 0.006, -0.398 - 0.072 * j, -0.265), Vector3(0.025, 0.045, 0.011), 0.002)
		_blech(k, MESSING, Vector3(x, -0.640, -0.263), Vector3(0.033, 0.030, 0.010), 0.002)
		k.mat(LED if i % 3 != 1 else GELB, 0.08, 0.36, 0.58)
		k.box(Vector3(0.014, 0.011, 0.009), 0.001, Vector3(x, -0.324, -0.268))

	# Geschweisstes Schutzgitter vor den Karten.
	for i: int in 13:
		var x: float = -0.354 + i * 0.059
		_blech(k, EISEN, Vector3(x, -0.492, -0.279), Vector3(0.008, 0.452, 0.012), 0.0015)
	for i: int in 8:
		var y: float = -0.690 + i * 0.056
		_blech(k, BLANK, Vector3(0, y, -0.287), Vector3(0.746, 0.008, 0.009), 0.0015)

	k.mat(STAHL, 0.51, 0.47).push(Vector3(0, -0.492, -0.273))
	k.frame(MeshKit.round_rect(0.826, 0.528, 0.031, 3), MeshKit.round_rect(0.730, 0.426, 0.016, 3), 0.054)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_blech(k, LACK, Vector3(s * 0.403, -0.488, -0.263), Vector3(0.036, 0.120, 0.049), 0.006)
		for y: float in [-0.711, -0.272]:
			_schraube(k, Vector3(s * 0.385, y, -0.288), 0.012)


static func _nebenrechner(k: MeshKit) -> void:
	# Durchgehende Rueckwanne und abgesetzter Bildschirmkopf.
	_platte(k, EISEN, Vector3(0, -0.014, 0.177), 0.852, 1.526, 0.246, 0.047, 0.010)
	_platte(k, STAHL, Vector3(0, 0.468, 0.117), 0.900, 0.584, 0.348, 0.039, 0.012)
	_platte(k, GRUEN, Vector3(0, 0.450, -0.057), 0.754, 0.506, 0.043, 0.028, 0.007)
	_glas(k, 0.45, -0.090, 0.62, 0.42)

	for s: float in [-1.0, 1.0]:
		_blech(k, CREME, Vector3(s * 0.349, 0.450, -0.077), Vector3(0.048, 0.446, 0.025), 0.006)
		for y: float in [0.262, 0.636]:
			_schraube(k, Vector3(s * 0.349, y, -0.087), 0.012)
		_blech(k, DUNKEL, Vector3(s * 0.405, 0.453, -0.050), Vector3(0.055, 0.438, 0.036), 0.006)
		for i: int in 8:
			_blech(k, GUMMI, Vector3(s * 0.405, 0.298 + i * 0.043, -0.068), Vector3(0.033, 0.018, 0.010), 0.003)

		# Seitliche Wangen schliessen den Keil unter dem Bedienfeld.
		k.mat(STAHL, 0.4, 0.55)
		k.push(Vector3(s * 0.417, 0, 0), Vector3(0, 90, 0))
		k.extrude(PackedVector2Array([
			Vector2(-0.201, -0.228),
			Vector2(0.270, -0.228),
			Vector2(0.283, -0.162),
			Vector2(0.038, 0.191),
			Vector2(-0.201, 0.191)
		]), 0.056, 0.007)
		k.pop()

		# Hintere Verriegelungsprofile.
		_blech(k, DUNKEL, Vector3(s * 0.293, -0.008, 0.283), Vector3(0.088, 1.386, 0.034), 0.006)
		for y: float in [-0.644, 0.622]:
			_blech(k, GUMMI, Vector3(s * 0.293, y, 0.295), Vector3(0.034, 0.076, 0.010), 0.003)

	_platte(k, CREME, Vector3(0, 0.716, -0.058), 0.431, 0.065, 0.020, 0.009, 0.003)
	_schrift(k, Vector3(0, 0.716, -0.072), "AUTOMATIK", 0.043, DUNKEL)
	_kartenschrank(k)
	_patchfeld(k)
	_stutzen(k, 0.80, 0.0)


# Gemeinsame Wandhalterung der drei kleinen Messgeraete.
# Die Rueckplatte endet exakt bei +tiefe/2.
static func _halter(k: MeshKit, w: float, h: float, tiefe: float, c: Color) -> void:
	var oben: float = h * 0.5 - 0.040
	var hinten: float = tiefe * 0.5
	_platte(k, DUNKEL, Vector3(0, -0.020, hinten - 0.012), w, h - 0.040, 0.024, 0.019, 0.0025)
	_platte(k, c, Vector3(0, -0.020, (hinten - 0.032) * 0.5), w - 0.024, h - 0.058, hinten - 0.008, 0.018, 0.003)
	_blech(k, EISEN, Vector3(0, oben - 0.019, 0.015), Vector3(0.111, 0.038, 0.120), 0.005)
	_stutzen(k, h * 0.5, 0.015)
	for s: float in [-1.0, 1.0]:
		_schraube(k, Vector3(s * (w * 0.5 - 0.026), -h * 0.5 + 0.028, -0.012), 0.0065)


# Linse aus versetzten, einzeln eben schattierten Dreiecksfacetten.
static func _facetten(k: MeshKit) -> void:
	var punkte := PackedVector3Array()
	var indizes := PackedInt32Array()
	var farben := PackedColorArray()
	var radien: Array[float] = [0.071, 0.065, 0.050, 0.028]
	var tiefen: Array[float] = [-0.043, -0.065, -0.083, -0.095]
	var n: int = 16
	for j: int in 4:
		for i: int in n:
			var a: float = TAU * (float(i) + 0.5 * (j % 2)) / n
			punkte.push_back(Vector3(cos(a) * radien[j], sin(a) * radien[j], tiefen[j]))
			var c: Color = Color("a9cbc6") if (i + j) % 3 == 0 else Color("c8dfd5")
			farben.push_back(c)
	for j: int in 3:
		for i: int in n:
			var a: int = j * n + i
			var b: int = j * n + (i + 1) % n
			var c: int = a + n
			var d: int = b + n
			indizes.append_array(PackedInt32Array([a, b, c, b, d, c]))
	var spitze: int = punkte.size()
	punkte.push_back(Vector3(0, 0, -0.100))
	farben.push_back(Color("e0eee0"))
	for i: int in n:
		indizes.append_array(PackedInt32Array([3 * n + i, 3 * n + (i + 1) % n, spitze]))
	k.mat(Color("c8dfd5"), 0.07, 0.23, 0.08)
	k.raw(punkte, indizes, 0.0, farben)


static func _bewegung(k: MeshKit) -> void:
	_halter(k, 0.22, 0.28, 0.20, CREME)
	k.push(Vector3(0, -0.009, 0))
	_scheibe(k, DUNKEL, Vector3(0, 0, -0.020), 0.092, 0.029, 20, 0.003)
	_scheibe(k, GUMMI, Vector3(0, 0, -0.035), 0.080, 0.021, 20, 0.002)
	_ring(k, BLANK, Vector3(0, 0, -0.042), 0.075, 0.005, 20)
	_facetten(k)
	for a: float in [0.0, 120.0, 240.0]:
		var d := Vector2.from_angle(deg_to_rad(a)) * 0.085
		_scheibe(k, BLANK, Vector3(d.x, d.y, -0.035), 0.005, 0.006, 6, 0.0007)
	k.pop()

	_platte(k, GRUEN, Vector3(0, -0.112, -0.015), 0.103, 0.028, 0.009, 0.006, 0.001)
	_scheibe(k, GUMMI, Vector3(-0.032, -0.112, -0.022), 0.009, 0.009, 10, 0.001)
	k.mat(LED, 0.02, 0.21, 0.85)
	k.push(Vector3(-0.032, -0.112, -0.027)).ellipsoid(Vector3(0.006, 0.006, 0.004), 10, 5).pop()
	_schrift(k, Vector3(0.016, -0.112, -0.0205), "IR-3", 0.012)


static func _waerme(k: MeshKit) -> void:
	_halter(k, 0.20, 0.34, 0.18, GRUEN)
	_platte(k, EISEN, Vector3(0, -0.004, -0.014), 0.146, 0.196, 0.017, 0.020, 0.002)
	_platte(k, SCHWARZ, Vector3(0, -0.004, -0.023), 0.113, 0.164, 0.009, 0.016, 0.0015)

	# Keramiktraeger und gewendelter Messdraht.
	for s: float in [-1.0, 1.0]:
		_blech(k, CREME, Vector3(0, -0.004 + s * 0.073, -0.043), Vector3(0.072, 0.023, 0.044), 0.004)
		k.mat(MESSING, 0.72, 0.36)
		k.push(Vector3(0, -0.004 + s * 0.064, -0.052)).cyl(0.021, 0.017, 10, 0.0015).pop()

	var spirale := PackedVector3Array()
	for i: int in 65:
		var t: float = float(i) / 64.0
		var a: float = TAU * 8.0 * t
		spirale.push_back(Vector3(0.017 * cos(a), -0.063 + t * 0.118, -0.052 + 0.017 * sin(a)))
	k.mat(KUPFER, 0.74, 0.35).tube(spirale, 0.0032, 6)

	# Gebogene Korbstreben vor der Wicklung.
	for s: float in [-1.0, 1.0]:
		_rohr(k, BLANK, PackedVector3Array([
			Vector3(s * 0.052, -0.085, -0.021),
			Vector3(s * 0.052, -0.085, -0.064),
			Vector3(s * 0.047, -0.076, -0.081),
			Vector3(s * 0.043, -0.061, -0.086),
			Vector3(s * 0.043, 0.052, -0.086),
			Vector3(s * 0.047, 0.068, -0.081),
			Vector3(s * 0.052, 0.077, -0.064),
			Vector3(s * 0.052, 0.077, -0.021)
		]), 0.004, 6)

	for y: float in [-0.046, 0.037]:
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(-0.063, y, -0.021),
			Vector3(-0.063, y, -0.063),
			Vector3(-0.043, y, -0.082),
			Vector3(0.043, y, -0.082),
			Vector3(0.063, y, -0.063),
			Vector3(0.063, y, -0.021)
		]), 0.0035, 6)

	# Emaillierte Vergleichsskala mit roter Grenzmarke.
	_platte(k, CREME, Vector3(0, -0.123, -0.015), 0.119, 0.044, 0.012, 0.006, 0.0015)
	for i: int in 11:
		var x: float = -0.048 + i * 0.0096
		var lang: bool = i % 5 == 0
		var h: float = 0.018 if lang else 0.010
		_blech(k, ROT if i >= 9 else DUNKEL, Vector3(x, -0.114 - h * 0.5, -0.022), Vector3(0.002, h, 0.002), 0.0)
	_blech(k, ROT, Vector3(0.021, -0.133, -0.023), Vector3(0.004, 0.015, 0.002), 0.0)


static func _leck(k: MeshKit) -> void:
	_halter(k, 0.26, 0.30, 0.20, STAHL)
	k.push(Vector3(0, -0.009, 0))
	_scheibe(k, EISEN, Vector3(0, 0, -0.019), 0.095, 0.029, 16, 0.003)
	_scheibe(k, GRUEN, Vector3(0, 0, -0.034), 0.070, 0.025, 16, 0.003)

	# Hohler, nach vorn aufgeweiteter Ansaugtrichter.
	k.push_dir(Vector3.ZERO, F)
	k.mat(LACK, 0.52, 0.44)
	k.lathe(PackedVector2Array([
		Vector2(0.043, 0.034),
		Vector2(0.047, 0.048),
		Vector2(0.060, 0.059),
		Vector2(0.085, 0.078),
		Vector2(0.092, 0.083),
		Vector2(0.092, 0.093),
		Vector2(0.088, 0.100),
		Vector2(0.080, 0.100),
		Vector2(0.077, 0.094),
		Vector2(0.077, 0.087),
		Vector2(0.052, 0.067),
		Vector2(0.038, 0.055),
		Vector2(0.034, 0.034),
		Vector2(0.043, 0.034)
	]), 20)
	k.pop()

	_ring(k, GELB, Vector3(0, 0, -0.089), 0.092, 0.005, 20)
	_scheibe(k, GUMMI, Vector3(0, 0, -0.049), 0.043, 0.012, 16, 0.001)
	_scheibe(k, MESSING, Vector3(0, 0, -0.056), 0.036, 0.011, 18, 0.001)

	# Die dunklen Poren sind in versetzten konzentrischen Reihen angeordnet.
	for j: int in 3:
		var n: int = 6 + 6 * j
		var r: float = 0.008 + 0.010 * j
		for i: int in n:
			var a: float = TAU * (float(i) + 0.5 * (j % 2)) / n
			var p := Vector3(cos(a) * r, sin(a) * r, -0.0625)
			k.mat(Color("554c35"), 0.32, 0.80).push_dir(p, F)
			k.cyl(0.0026, 0.002, 5, 0.0)
			k.pop()
	_scheibe(k, EISEN, Vector3(0, 0, -0.063), 0.004, 0.003, 6, 0.0005)
	k.pop()

	_platte(k, CREME, Vector3(0, -0.126, -0.014), 0.126, 0.028, 0.010, 0.005, 0.001)
	_schrift(k, Vector3(0, -0.126, -0.020), "GAS-08", 0.014, DUNKEL)


static func _warnleuchte(k: MeshKit) -> void:
	# Rueckplatte und tief gezogener Sockel fuer die stehende Drehhaube.
	_platte(k, DUNKEL, Vector3(0, -0.020, 0.113), 0.260, 0.300, 0.034, 0.025, 0.004)
	_platte(k, STAHL, Vector3(0, -0.020, 0.086), 0.219, 0.273, 0.042, 0.021, 0.004)
	_blech(k, GRUEN, Vector3(0, -0.127, 0.004), Vector3(0.225, 0.070, 0.206), 0.012)
	_blech(k, EISEN, Vector3(0, 0.110, 0.044), Vector3(0.124, 0.040, 0.139), 0.006)
	_stutzen(k, 0.17, 0.030)

	for s: float in [-1.0, 1.0]:
		for y: float in [-0.135, 0.092]:
			_schraube(k, Vector3(s * 0.108, y, 0.094), 0.008)
		_blech(k, ORANGE, Vector3(s * 0.093, -0.116, -0.056), Vector3(0.030, 0.052, 0.078), 0.005)

	k.push(Vector3(0, 0, -0.029))
	k.mat(EISEN, 0.65, 0.42)
	k.push(Vector3(0, -0.088, 0)).cyl(0.092, 0.036, 20, 0.004).pop()
	k.mat(BLANK, 0.75, 0.36)
	k.push(Vector3(0, -0.069, 0)).cyl(0.087, 0.014, 20, 0.002).pop()
	k.mat(GUMMI, 0.07, 0.73)
	k.push(Vector3(0, -0.059, 0)).torus(0.079, 0.005, 20, 6).pop()

	# Orange Signalhaube mit prismatisch abgestuften Fresnel-Ringen.
	k.mat(Color("e87921"), 0.08, 0.19, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.063),
		Vector2(0.076, -0.063),
		Vector2(0.080, -0.055),
		Vector2(0.080, 0.034),
		Vector2(0.078, 0.050),
		Vector2(0.071, 0.065),
		Vector2(0.058, 0.076),
		Vector2(0.039, 0.084),
		Vector2(0.018, 0.088),
		Vector2(0.0, 0.089)
	]), 20, 45.0)

	for i: int in 4:
		var y: float = -0.046 + i * 0.023
		k.mat(Color("ff9b32") if i != 2 else Color("c65a19"), 0.10, 0.25, 0.43)
		k.push(Vector3(0, y, 0))
		k.lathe(PackedVector2Array([
			Vector2(0.079, -0.005),
			Vector2(0.083, -0.002),
			Vector2(0.083, 0.001),
			Vector2(0.079, 0.005)
		]), 20)
		k.pop()
	k.pop()

	# Zwei durchgehende Schutzbuegel, oben am Wandblech verankert.
	for s: float in [-1.0, 1.0]:
		var x: float = s * 0.068
		_rohr(k, BLANK, PackedVector3Array([
			Vector3(x, -0.126, -0.069),
			Vector3(x, -0.126, -0.101),
			Vector3(x, -0.115, -0.117),
			Vector3(x, -0.094, -0.123),
			Vector3(x, 0.067, -0.123),
			Vector3(x, 0.090, -0.116),
			Vector3(x, 0.105, -0.095),
			Vector3(x, 0.109, -0.056),
			Vector3(x, 0.109, 0.071)
		]), 0.007, 8)
		_blech(k, EISEN, Vector3(x, 0.108, 0.059), Vector3(0.031, 0.031, 0.035), 0.004)

	_rohr(k, STAHL, PackedVector3Array([
		Vector3(-0.103, 0.001, 0.070),
		Vector3(-0.106, 0.001, -0.049),
		Vector3(-0.098, 0.001, -0.092),
		Vector3(-0.069, 0.001, -0.119),
		Vector3(0.069, 0.001, -0.119),
		Vector3(0.098, 0.001, -0.092),
		Vector3(0.106, 0.001, -0.049),
		Vector3(0.103, 0.001, 0.070)
	]), 0.005, 6)

	_blech(k, CREME, Vector3(0, -0.135, -0.099), Vector3(0.100, 0.031, 0.009), 0.002)
	_schrift(k, Vector3(0, -0.135, -0.1045), "ALARM", 0.015, DUNKEL)

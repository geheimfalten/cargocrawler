extends RefCounted
## Baureihe 9
## Die Anschlusskoordinaten bestimmen den Ursprung aller acht Varianten.

const N := preload("res://models/norm.gd")

const WEISS := Color("dfe4e6")
const GRAPHIT := Color("1d2226")
const LICHT := Color("f0b95a")
const KARMIN := Color("8f2b2b")
const GLAS := Color("092e24")
const HALTER := Color("ea7a26")


static func ids() -> PackedStringArray:
	return [
		"g9_reaktor",
		"g9_akkubank",
		"g9_triebwerk",
		"g9_steuercomputer",
		"g9_pumpe",
		"g9_luftaufbereiter",
		"g9_schwerkraftplatte",
		"g9_verteiler",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"g9_reaktor": _reaktor(k)
		"g9_akkubank": _akkubank(k)
		"g9_triebwerk": _triebwerk(k)
		"g9_steuercomputer": _steuercomputer(k)
		"g9_pumpe": _pumpe(k)
		"g9_luftaufbereiter": _luftaufbereiter(k)
		"g9_schwerkraftplatte": _schwerkraftplatte(k)
		"g9_verteiler": _verteiler(k)
	return k


# Gemeinsame Oberflaechen und Fertigungsdetails

static func _material(k: MeshKit, c: Color) -> void:
	if c == LICHT:
		k.mat(c, 0.05, 0.22, 0.8)
	elif c == WEISS:
		k.mat(c, 0.32, 0.29)
	elif c == GRAPHIT:
		k.mat(c, 0.58, 0.34)
	elif c == GLAS:
		k.mat(c, 0.18, 0.13)
	else:
		k.mat(c, 0.35, 0.32)


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase := 0.006) -> void:
	_material(k, c)
	k.box(size, fase, p)


static func _platte(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, ecke: float, fase := 0.005) -> void:
	_material(k, c)
	k.push(p).extrude(MeshKit.round_rect(w, h, ecke, 1), d, fase, 0.0).pop()


static func _rahmen(k: MeshKit, c: Color, p: Vector3, w: float, h: float, rand: float, d: float, ecke: float) -> void:
	var a := MeshKit.round_rect(w, h, ecke, 1)
	var i := MeshKit.round_rect(w - 2.0 * rand, h - 2.0 * rand, maxf(0.005, ecke - rand * 0.5), 1)
	_material(k, c)
	k.push(p).frame(a, i, d).pop()


static func _steg(k: MeshKit, c: Color, a: Vector3, b: Vector3, w: float, t: float, fase := 0.006) -> void:
	var v := b - a
	_material(k, c)
	k.push_dir((a + b) * 0.5, v).box(Vector3(w, v.length() + 0.016, t), fase).pop()


static func _scheibe(k: MeshKit, c: Color, p: Vector3, r: float, d: float, seiten := 12, fase := 0.005) -> void:
	_material(k, c)
	k.push(p).extrude(MeshKit.ngon(r, seiten), d, fase, 0.0).pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, aussen: float, innen: float, d: float, seiten := 12) -> void:
	_material(k, c)
	k.push(p).frame(MeshKit.ngon(aussen, seiten), MeshKit.ngon(innen, seiten), d).pop()


static func _ring_y(k: MeshKit, c: Color, y: float, aussen: float, innen: float, d: float, seiten := 12) -> void:
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	_ring(k, c, Vector3.ZERO, aussen, innen, d, seiten)
	k.pop()


static func _scheibe_y(k: MeshKit, c: Color, y: float, r: float, d: float, seiten := 12, fase := 0.005) -> void:
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	_scheibe(k, c, Vector3.ZERO, r, d, seiten, fase)
	k.pop()


## label() liefert die Schriftkonturen. Jeder zusammenhaengende
## senkrechte Strich wird als geschlossener Einsatz in die Haut eingelassen.
## p bezeichnet die Oberflaeche der Front.
static func _schrift(k: MeshKit, p: Vector3, text: String, h: float, c := GRAPHIT) -> void:
	var muster := MeshKit.new()
	muster.label(text, h)
	_material(k, c)
	k.push(p, Vector3(0, 180, 0))
	for i: int in range(0, muster._v.size(), 4):
		var a: Vector3 = muster._v[i]
		var b: Vector3 = muster._v[i + 2]
		var mitte := (a + b) * 0.5
		mitte.z = -0.009
		k.box(Vector3(b.x - a.x - h * 0.008, b.y - a.y, 0.022), 0.0, mitte)
	k.pop()


## Magnetischer Verschluss mit eingelassener Kontaktflaeche.
## Lokale Front bei z = 0.
static func _magnet(k: MeshKit, p: Vector3, breite := 0.12) -> void:
	k.push(p)
	_platte(k, GRAPHIT, Vector3(0, 0, 0.007), breite, 0.052, 0.028, 0.012, 0.003)
	_platte(k, WEISS, Vector3(0, 0, -0.001), breite - 0.022, 0.034, 0.024, 0.008, 0.002)
	_b(k, GRAPHIT, Vector3(breite * 0.22, 0, -0.006), Vector3(0.012, 0.021, 0.024), 0.002)
	k.pop()


## Griffmulde zwischen zwei erhoehten, abgeschraegten Wangen.
## Die dunkle Rueckwand liegt hinter der Vorderkante der Wangen.
static func _griff(k: MeshKit, p: Vector3, w: float) -> void:
	k.push(p)
	_platte(k, GRAPHIT, Vector3(0, 0, 0.006), w, 0.112, 0.036, 0.026, 0.005)
	_platte(k, WEISS, Vector3(0, 0.043, -0.016), w + 0.012, 0.041, 0.052, 0.014, 0.006)
	_platte(k, WEISS, Vector3(0, -0.046, -0.009), w - 0.018, 0.032, 0.042, 0.01, 0.005)
	for s: float in [-1.0, 1.0]:
		_b(k, GRAPHIT, Vector3(s * (w * 0.5 - 0.014), 0, -0.008), Vector3(0.027, 0.074, 0.034), 0.005)
	k.pop()


## Geschlossenes, polygonales Drehprofil mit ebenen Mantelfacetten.
## Die Profilfolge laeuft aussen nach oben und innen zurueck.
static func _facettenprofil(k: MeshKit, c: Color, profil: PackedVector2Array, seiten: int) -> void:
	_material(k, c)
	for j: int in range(profil.size() - 1):
		var p := profil[j]
		var q := profil[j + 1]
		for i: int in range(seiten):
			var a := TAU * float(i) / float(seiten)
			var b := TAU * float(i + 1) / float(seiten)
			var u := Vector3(cos(a), 0, sin(a))
			var v := Vector3(cos(b), 0, sin(b))
			var p0 := u * p.x + Vector3.UP * p.y
			var p1 := v * p.x + Vector3.UP * p.y
			var q1 := v * q.x + Vector3.UP * q.y
			var q0 := u * q.x + Vector3.UP * q.y
			var n := (q0 - p0).cross(p1 - p0).normalized()
			if p.x == 0.0:
				n = (q0 - p0).cross(q1 - p0).normalized()
			k.quad(k.vert(p0, n, 0.5), k.vert(p1, n, 0.5), k.vert(q1, n, 0.5), k.vert(q0, n, 0.5))


# ASTERION / Reaktor
# Freitragende Fassung mit acht radialen Lastpfaden und zwei Feldringen.

static func _reaktor(k: MeshKit) -> void:
	_scheibe_y(k, GRAPHIT, 0.0, 0.314, 1.926, 12, 0.018)
	_scheibe_y(k, LICHT, 0.0, 0.341, 1.548, 12, 0.012)

	# Die schmalen Zwischenraeume der Keramiksegmente geben den Kern frei.
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, 15.0 + 30.0 * i, 0))
		_platte(k, GRAPHIT, Vector3(0, 0, -0.342), 0.161, 1.706, 0.07, 0.042, 0.008)
		_platte(k, WEISS, Vector3(0, 0, -0.379), 0.145, 1.594, 0.045, 0.036, 0.006)
		for s: float in [-1.0, 1.0]:
			_platte(k, GRAPHIT, Vector3(0, s * 0.738, -0.4), 0.089, 0.041, 0.024, 0.01, 0.003)
		k.pop()

	for s: float in [-1.0, 1.0]:
		# Mehrstufiger Abschluss mit schmaler Trennfuge.
		_scheibe_y(k, GRAPHIT, s * 0.863, 0.451, 0.176, 12, 0.016)
		_scheibe_y(k, WEISS, s * 0.941, 0.475, 0.122, 12, 0.015)
		_scheibe_y(k, GRAPHIT, s * 1.011, 0.387, 0.056, 12, 0.008)
		_scheibe_y(k, WEISS, s * 1.054, 0.314, 0.076, 12, 0.012)
		_scheibe_y(k, GRAPHIT, s * 1.087, 0.17, 0.052, 12, 0.006)

		# Die Anschlusslaschen werden von den radialen Konsolen getragen.
		for i: int in range(4):
			k.push(Vector3.ZERO, Vector3(0, 90.0 * i, 0))
			_b(k, GRAPHIT, Vector3(0, s * 0.932, -0.553), Vector3(0.105, 0.092, 0.362), 0.012)
			_b(k, WEISS, Vector3(0, s * 0.992, -0.546), Vector3(0.086, 0.046, 0.309), 0.008)
			_b(k, GRAPHIT, Vector3(0, s * 0.947, -0.691), Vector3(0.132, 0.112, 0.077), 0.008)
			k.pop()

		# Zwei konzentrische, nur an vier Speichen gefasste Feldringe.
		var y := s * 0.519
		_ring_y(k, GRAPHIT, y, 0.732, 0.637, 0.092, 16)
		_ring_y(k, WEISS, y + s * 0.031, 0.766, 0.662, 0.067, 16)
		_ring_y(k, LICHT, y - s * 0.036, 0.74, 0.708, 0.032, 16)
		for i: int in range(4):
			k.push(Vector3.ZERO, Vector3(0, 45.0 + i * 90.0, 0))
			_b(k, GRAPHIT, Vector3(0, y, -0.522), Vector3(0.052, 0.064, 0.305), 0.008)
			_b(k, WEISS, Vector3(0, y + s * 0.026, -0.542), Vector3(0.033, 0.031, 0.244), 0.005)
			k.pop()

	# Typenschild auf der vorderen Stirnverkleidung.
	_platte(k, WEISS, Vector3(0, 0.916, -0.461), 0.35, 0.126, 0.065, 0.027, 0.006)
	_schrift(k, Vector3(0, 0.916, -0.4935), "ASTERION 9", 0.033)
	N.anschluesse(k, "reaktor")
	N.halter(k, "reaktor", HALTER)


# ASTERION / Akkubank
# Drei durchgehend offene Einschuebe. Kein Bauteil liegt im Einsetzvolumen.

static func _akkubank(k: MeshKit) -> void:
	# Durchgehende Rueckschale. Ihre Vorderseite liegt bei z = 0.204.
	_platte(k, GRAPHIT, Vector3(0, 0, 0.272), 2.548, 1.804, 0.136, 0.106, 0.014)
	_platte(k, WEISS, Vector3(0, 0, 0.322), 2.467, 1.712, 0.06, 0.092, 0.009)

	# Decke und Boden der Einschuebe bei y = 0.442 und -0.142.
	_b(k, GRAPHIT, Vector3(0, 0.494, -0.036), Vector3(2.51, 0.104, 0.562), 0.009)
	_b(k, GRAPHIT, Vector3(0, -0.194, -0.036), Vector3(2.51, 0.104, 0.562), 0.009)

	# Seitliche Waende und die beiden Mittelstege.
	for x: float in [-1.2, -0.4, 0.4, 1.2]:
		_b(k, GRAPHIT, Vector3(x, 0.15, -0.035), Vector3(0.116, 0.63, 0.566), 0.008)
		_platte(k, WEISS, Vector3(x, 0.15, -0.309), 0.088, 0.66, 0.058, 0.021, 0.005)
		for y: float in [-0.078, 0.378]:
			_platte(k, GRAPHIT, Vector3(x, y, -0.334), 0.046, 0.081, 0.022, 0.011, 0.003)

	# Geschlossene obere und untere Elektronikkammer.
	_platte(k, WEISS, Vector3(0, 0.678, -0.014), 2.574, 0.388, 0.628, 0.075, 0.016)
	_platte(k, WEISS, Vector3(0, -0.552, -0.014), 2.574, 0.671, 0.628, 0.098, 0.018)

	# Schmale, versetzte Abschlusskappen.
	_platte(k, GRAPHIT, Vector3(0, -0.879, -0.001), 2.414, 0.073, 0.572, 0.028, 0.008)
	_platte(k, WEISS, Vector3(0, -0.91, -0.001), 2.318, 0.067, 0.528, 0.028, 0.008)
	_b(k, GRAPHIT, Vector3(0.4, 0.869, 0), Vector3(0.274, 0.057, 0.248), 0.012)

	for i: int in range(3):
		var x := (i - 1) * 0.8
		# Kontaktbett und Schluesselflaechen bleiben hinter z = 0.18.
		_platte(k, GRAPHIT, Vector3(x, 0.15, 0.208), 0.624, 0.51, 0.042, 0.045, 0.005)
		_rahmen(k, WEISS, Vector3(x, 0.15, 0.201), 0.45, 0.31, 0.026, 0.035, 0.049)
		_platte(k, GRAPHIT, Vector3(x, 0.15, 0.205), 0.223, 0.158, 0.041, 0.022, 0.004)
		for j: int in range(3):
			_b(k, WEISS, Vector3(x - 0.067 + j * 0.067, 0.15, 0.197), Vector3(0.031, 0.102, 0.03), 0.004)

		# Ladestand in einem gemeinsamen dunklen Schlitz je Fach.
		_platte(k, GRAPHIT, Vector3(x, 0.58, -0.322), 0.63, 0.075, 0.038, 0.018, 0.004)
		var laenge := 0.496 - 0.112 * i
		_b(k, LICHT, Vector3(x - 0.269 + laenge * 0.5, 0.58, -0.338), Vector3(laenge, 0.021, 0.024), 0.003)
		_b(k, WEISS, Vector3(x + 0.274, 0.58, -0.337), Vector3(0.021, 0.035, 0.024), 0.003)
		_magnet(k, Vector3(x, -0.306, -0.328), 0.18)

	# Untere Serviceklappe mit umlaufend freier Fuge.
	_platte(k, GRAPHIT, Vector3(0, -0.601, -0.323), 2.256, 0.325, 0.041, 0.053, 0.005)
	_platte(k, WEISS, Vector3(0, -0.601, -0.337), 2.22, 0.291, 0.032, 0.044, 0.005)
	_schrift(k, Vector3(0, -0.601, -0.353), "ASTERION 9", 0.053)
	N.anschluesse(k, "akkubank")


# ASTERION / Haupttriebwerk
# Die Glocke ist ein einziges geschlossenes Hohlprofil.
# Die lokale Y-Achse des Profils wird auf die positive Z-Achse gelegt.

static func _triebwerk(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	_facettenprofil(k, GRAPHIT, PackedVector2Array([
		Vector2(0.405, -0.37),
		Vector2(0.445, -0.272),
		Vector2(0.467, -0.102),
		Vector2(0.538, 0.104),
		Vector2(0.722, 0.482),
		Vector2(0.937, 0.911),
		Vector2(1.133, 1.346),
		Vector2(1.238, 1.668),
		Vector2(1.251, 1.754),
		Vector2(1.227, 1.787),
		Vector2(1.137, 1.787),
		Vector2(1.121, 1.718),
		Vector2(1.018, 1.393),
		Vector2(0.825, 0.961),
		Vector2(0.611, 0.534),
		Vector2(0.427, 0.151),
		Vector2(0.351, -0.071),
		Vector2(0.33, -0.245),
		Vector2(0.323, -0.37),
		Vector2(0.405, -0.37),
	]), 12)

	# Keramische Aussenhaut und abgesetzte Austrittslippe.
	_facettenprofil(k, WEISS, PackedVector2Array([
		Vector2(0.555, 0.112),
		Vector2(0.752, 0.49),
		Vector2(0.968, 0.916),
		Vector2(1.158, 1.337),
		Vector2(1.205, 1.486),
		Vector2(1.177, 1.509),
		Vector2(1.104, 1.322),
		Vector2(0.906, 0.901),
		Vector2(0.691, 0.471),
		Vector2(0.514, 0.126),
		Vector2(0.555, 0.112),
	]), 12)

	_facettenprofil(k, LICHT, PackedVector2Array([
		Vector2(1.204, 1.547),
		Vector2(1.218, 1.586),
		Vector2(1.181, 1.597),
		Vector2(1.162, 1.55),
		Vector2(1.204, 1.547),
	]), 12)

	_facettenprofil(k, WEISS, PackedVector2Array([
		Vector2(1.24, 1.649),
		Vector2(1.273, 1.711),
		Vector2(1.273, 1.757),
		Vector2(1.249, 1.781),
		Vector2(1.209, 1.767),
		Vector2(1.197, 1.694),
		Vector2(1.24, 1.649),
	]), 12)
	k.pop()

	# Die Brennkammer schliesst erst weit vor dem Glockenhals.
	_scheibe(k, GRAPHIT, Vector3(0, 0, -0.834), 0.522, 1.008, 12, 0.024)
	_scheibe(k, GRAPHIT, Vector3(0, 0, -0.348), 0.353, 0.061, 12, 0.006)
	_ring(k, LICHT, Vector3(0, 0, -0.318), 0.302, 0.272, 0.03, 12)
	_scheibe(k, GRAPHIT, Vector3(0, 0, -0.315), 0.196, 0.059, 12, 0.007)

	_scheibe(k, WEISS, Vector3(0, 0, -0.87), 0.639, 0.757, 12, 0.028)
	_scheibe(k, GRAPHIT, Vector3(0, 0, -1.244), 0.654, 0.101, 12, 0.009)
	_scheibe(k, WEISS, Vector3(0, 0, -1.39), 0.699, 0.246, 12, 0.018)
	_scheibe(k, GRAPHIT, Vector3(0, 0, -1.548), 0.62, 0.15, 12, 0.014)
	_ring(k, GRAPHIT, Vector3(0, 0, -0.507), 0.661, 0.47, 0.094, 12)
	_ring(k, LICHT, Vector3(0, 0, -0.468), 0.623, 0.585, 0.045, 12)
	_ring(k, WEISS, Vector3(0, 0, -0.424), 0.592, 0.457, 0.074, 12)

	# Vier diagonale Schubstreben mit vorne verbreiterten Schuhen.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var fuss := Vector3(sx * 0.624, sy * 0.624, -1.65)
			var kopf := Vector3(sx * 0.408, sy * 0.408, -0.514)
			_steg(k, GRAPHIT, fuss, kopf, 0.114, 0.128, 0.014)
			_steg(k, WEISS, fuss + Vector3(sx * 0.035, sy * 0.035, 0.035), kopf + Vector3(sx * 0.035, sy * 0.035, 0), 0.076, 0.093, 0.009)
			_platte(k, GRAPHIT, Vector3(sx * 0.624, sy * 0.624, -1.646), 0.209, 0.209, 0.148, 0.042, 0.009)
			_steg(k, WEISS, Vector3(sx * 0.368, sy * 0.368, -1.542), fuss, 0.143, 0.126, 0.01)

	# Der seitlich versetzte Brennstoffhals sitzt auf einer eigenen Konsole.
	_platte(k, GRAPHIT, Vector3(0.608, 0, -1.572), 0.53, 0.339, 0.244, 0.069, 0.014)
	_platte(k, WEISS, Vector3(0.698, 0, -1.653), 0.387, 0.303, 0.102, 0.062, 0.009)
	_platte(k, GRAPHIT, Vector3(-0.419, -0.419, -1.629), 0.244, 0.233, 0.122, 0.039, 0.009)
	_platte(k, WEISS, Vector3(0, 0.191, -1.626), 0.522, 0.163, 0.061, 0.032, 0.006)
	_schrift(k, Vector3(0, 0.191, -1.6565), "ASTERION 9", 0.047)
	N.anschluesse(k, "triebwerk")
	N.halter(k, "triebwerk", HALTER)


# VEKTRA / Zentralcomputer
# Zwei geneigte Gehaeusehaelften. Das Glas besitzt eine eigene senkrechte Fassung.

static func _steuercomputer(k: MeshKit) -> void:
	# Rueckgrat und vier in die Rueckschale eingelassene Montagearme.
	_platte(k, GRAPHIT, Vector3(0, 0, 0.227), 0.433, 1.634, 0.184, 0.077, 0.015)
	for s: float in [-1.0, 1.0]:
		_platte(k, GRAPHIT, Vector3(0, s * 0.664, 0.271), 1.055, 0.164, 0.103, 0.041, 0.009)
		for x: float in [-0.464, 0.464]:
			_platte(k, WEISS, Vector3(x, s * 0.664, 0.293), 0.151, 0.167, 0.063, 0.032, 0.006)

	# Oberes Pult. Die geneigte Front bleibt hinter der Glasebene.
	k.push(Vector3(0, 0.467, 0.129), Vector3(5, 0, 0))
	_platte(k, GRAPHIT, Vector3.ZERO, 1.133, 0.829, 0.211, 0.078, 0.015)
	_platte(k, WEISS, Vector3(0, 0, -0.067), 1.151, 0.805, 0.101, 0.075, 0.012)
	k.pop()

	# Starre Aufnahme des Netzanschlusses.
	_platte(k, GRAPHIT, Vector3(-0.36, 0.841, 0.16), 0.221, 0.116, 0.184, 0.028, 0.008)

	# Glasfront exakt auf z = -0.036, Breite 0.53, Hoehe 0.37.
	_platte(k, GRAPHIT, Vector3(-0.22, 0.49, 0.021), 0.573, 0.415, 0.096, 0.018, 0.005)
	_b(k, GLAS, Vector3(-0.22, 0.49, -0.022), Vector3(0.53, 0.37, 0.028), 0.0)

	# Schmale Statusspalte auf der rechten Seite.
	_platte(k, GRAPHIT, Vector3(0.314, 0.494, 0.011), 0.324, 0.528, 0.094, 0.046, 0.008)
	_b(k, LICHT, Vector3(0.206, 0.516, -0.031), Vector3(0.021, 0.333, 0.025), 0.003)
	for i: int in range(5):
		_b(k, WEISS, Vector3(0.32, 0.635 - i * 0.061, -0.03), Vector3(0.112 - i * 0.012, 0.02, 0.025), 0.003)
	_schrift(k, Vector3(0.328, 0.31, -0.036), "VEKTRA 9", 0.031, WEISS)

	# Durchgehende Schattenfuge zwischen den beiden Haelften.
	_platte(k, GRAPHIT, Vector3(0, 0.071, 0.041), 1.035, 0.129, 0.324, 0.041, 0.011)

	# Unteres Pult mit nach vorn geneigter glatter Bedienflaeche.
	k.push(Vector3(0, -0.367, -0.038), Vector3(17, 0, 0))
	_platte(k, GRAPHIT, Vector3.ZERO, 1.046, 0.925, 0.192, 0.086, 0.014)
	_platte(k, WEISS, Vector3(0, 0, -0.084), 1.071, 0.908, 0.096, 0.082, 0.012)
	_platte(k, GRAPHIT, Vector3(0, 0.032, -0.132), 0.909, 0.527, 0.046, 0.052, 0.006)
	_platte(k, GRAPHIT, Vector3(0, 0.032, -0.151), 0.866, 0.488, 0.028, 0.042, 0.004)

	# Kapazitive Tastenpunkte und ein linearer Regler.
	for j: int in range(3):
		for i: int in range(5):
			var p := Vector3(-0.339 + 0.119 * i, 0.171 - 0.124 * j, -0.161)
			_scheibe(k, LICHT if j == 0 or i == 0 else WEISS, p, 0.014, 0.023, 8, 0.002)
	_b(k, LICHT, Vector3(0.302, 0.03, -0.161), Vector3(0.02, 0.326, 0.023), 0.003)
	_b(k, WEISS, Vector3(0.302, 0.074, -0.169), Vector3(0.112, 0.031, 0.025), 0.004)
	_magnet(k, Vector3(0.308, -0.335, -0.132), 0.142)
	_schrift(k, Vector3(-0.22, -0.33, -0.132), "BR 9", 0.045)
	k.pop()

	# Rueckseitige Bruecke zur unteren Montageebene.
	_steg(k, GRAPHIT, Vector3(0, -0.231, 0.202), Vector3(0, -0.716, -0.091), 0.342, 0.164, 0.015)
	_platte(k, WEISS, Vector3(0, -0.841, -0.126), 0.839, 0.12, 0.214, 0.048, 0.012)

	N.anschluesse(k, "steuercomputer")
	# Die Normlasche ist 50 mm tief. Ihre Rueckseite endet bei +0.345.
	k.push(Vector3(0, 0, -0.02))
	N.halter(k, "steuercomputer", HALTER)
	k.pop()


# ASTERION / Treibstoffpumpe
# Vollstaendig gekapselter Laeufer mit polygonalem Leuchtring.

static func _pumpe(k: MeshKit) -> void:
	_platte(k, GRAPHIT, Vector3(0, -0.071, 0.006), 0.972, 0.849, 0.745, 0.128, 0.022)
	_platte(k, WEISS, Vector3(0, -0.071, -0.066), 0.957, 0.824, 0.672, 0.124, 0.019)
	_platte(k, WEISS, Vector3(0, -0.064, 0.348), 0.891, 0.782, 0.123, 0.114, 0.013)

	# Durchgehende Druckbruecke zwischen den genormten Flanschen.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.459, 0, 0), Vector3(0, 90, 0))
		_scheibe(k, GRAPHIT, Vector3.ZERO, 0.194, 0.126, 12, 0.009)
		_ring(k, WEISS, Vector3(0, 0, s * 0.038), 0.17, 0.103, 0.044, 12)
		k.pop()

	# Anschlussbett unter der oberen Dichtflaeche.
	_platte(k, GRAPHIT, Vector3(0, 0.326, 0.203), 0.242, 0.096, 0.212, 0.028, 0.008)

	# Laeuferdeckel. Die leuchtende Fuge bleibt zwischen zwei Facettenringen sichtbar.
	_scheibe(k, GRAPHIT, Vector3(0, -0.026, -0.396), 0.337, 0.083, 16, 0.012)
	_ring(k, WEISS, Vector3(0, -0.026, -0.431), 0.321, 0.272, 0.058, 16)
	_ring(k, LICHT, Vector3(0, -0.026, -0.437), 0.278, 0.245, 0.047, 16)
	_scheibe(k, GRAPHIT, Vector3(0, -0.026, -0.44), 0.25, 0.07, 16, 0.009)
	_scheibe(k, WEISS, Vector3(0, -0.026, -0.464), 0.212, 0.047, 16, 0.009)
	_schrift(k, Vector3(0, -0.007, -0.4875), "ASTERION", 0.035)
	_schrift(k, Vector3(0, -0.084, -0.4875), "9", 0.051)

	# Zwei versenkte Griffe in den oberen Schultern.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.34, 0.22, -0.392), Vector3(0, 0, -s * 56.0))
		_griff(k, Vector3.ZERO, 0.19)
		k.pop()

	# Geteilte Grundschienen reichen bis zu den vier Laschen.
	for s: float in [-1.0, 1.0]:
		_b(k, GRAPHIT, Vector3(s * 0.407, -0.493, 0), Vector3(0.177, 0.152, 0.875), 0.015)
		_b(k, WEISS, Vector3(s * 0.411, -0.546, 0), Vector3(0.158, 0.083, 0.755), 0.012)
		for z: float in [-0.42, 0.42]:
			_b(k, GRAPHIT, Vector3(s * 0.453, -0.552, z), Vector3(0.139, 0.131, 0.101), 0.009)
		_magnet(k, Vector3(s * 0.401, -0.378, -0.397), 0.106)

	N.anschluesse(k, "pumpe")
	N.halter(k, "pumpe", HALTER)


# KALVARI / Luftaufbereiter
# Asymmetrische Doppelsaeule mit geschlossenem Filtereinschub.

static func _luftaufbereiter(k: MeshKit) -> void:
	# Innere Druckschale und rueckwaertiger Versorgungskanal.
	_platte(k, GRAPHIT, Vector3(-0.034, -0.014, 0.076), 1.389, 2.319, 0.73, 0.139, 0.024)
	_platte(k, WEISS, Vector3(-0.044, -0.014, 0.334), 1.351, 2.242, 0.278, 0.122, 0.017)
	_platte(k, GRAPHIT, Vector3(0.448, -0.031, 0.445), 0.294, 2.046, 0.115, 0.069, 0.012)

	# Seitliche Haltebruecken, mit der tragenden Rueckwand verzahnt.
	for y: float in [-0.964, 0.964]:
		_platte(k, GRAPHIT, Vector3(0, y, 0.45), 1.628, 0.169, 0.136, 0.041, 0.011)
		for x: float in [-0.764, 0.764]:
			_platte(k, WEISS, Vector3(x, y, 0.489), 0.165, 0.182, 0.077, 0.029, 0.006)

	# Das Wasserbett bleibt unter dem Flansch.
	_platte(k, WEISS, Vector3(-0.432, 1.117, 0.113), 0.567, 0.177, 0.539, 0.055, 0.012)
	_platte(k, GRAPHIT, Vector3(-0.48, 1.191, 0.125), 0.301, 0.061, 0.285, 0.024, 0.006)

	# Seitliche Konsole fuer den Netzanschluss.
	_platte(k, GRAPHIT, Vector3(0.715, 0.4, 0.2), 0.204, 0.279, 0.247, 0.042, 0.009)
	_platte(k, WEISS, Vector3(0.775, 0.4, 0.2), 0.091, 0.228, 0.208, 0.028, 0.007)

	# Die linke glatte Schale traegt den Karminstreifen.
	_platte(k, WEISS, Vector3(-0.471, -0.017, -0.304), 0.54, 2.315, 0.316, 0.099, 0.017)
	_platte(k, KARMIN, Vector3(-0.581, -0.008, -0.456), 0.079, 2.135, 0.043, 0.026, 0.005)
	_platte(k, GRAPHIT, Vector3(-0.357, 0.829, -0.453), 0.191, 0.373, 0.047, 0.037, 0.005)
	_b(k, LICHT, Vector3(-0.357, 0.857, -0.473), Vector3(0.023, 0.224, 0.026), 0.003)
	_schrift(k, Vector3(-0.357, 0.698, -0.4765), "9", 0.043, WEISS)

	# Die obere rechte Haelfte bildet einen tiefen Lamellenkanal.
	_platte(k, GRAPHIT, Vector3(0.248, 0.617, -0.328), 0.845, 1.071, 0.231, 0.084, 0.012)
	_rahmen(k, WEISS, Vector3(0.248, 0.617, -0.439), 0.858, 1.087, 0.056, 0.089, 0.078)
	for i: int in range(15):
		var x := -0.087 + i * 0.0478
		k.push(Vector3(x, 0.617, -0.46), Vector3(0, -16, 0))
		_platte(k, WEISS, Vector3.ZERO, 0.025, 0.993, 0.102, 0.009, 0.003)
		k.pop()

	# Geschlossenes Filterfach. Der Rand liegt knapp vor der Kassette.
	_platte(k, GRAPHIT, Vector3(0.248, -0.571, -0.333), 0.851, 1.166, 0.256, 0.096, 0.015)
	_rahmen(k, WEISS, Vector3(0.248, -0.571, -0.453), 0.861, 1.176, 0.045, 0.079, 0.089)
	_platte(k, WEISS, Vector3(0.248, -0.571, -0.455), 0.743, 1.057, 0.069, 0.067, 0.009)
	_platte(k, KARMIN, Vector3(0.248, -0.198, -0.483), 0.599, 0.033, 0.025, 0.01, 0.003)
	_griff(k, Vector3(0.248, -0.423, -0.485), 0.402)
	_schrift(k, Vector3(0.248, -0.711, -0.4895), "KALVARI 9", 0.049)
	for x: float in [0.038, 0.458]:
		_magnet(k, Vector3(x, -0.965, -0.4895), 0.139)

	# Abgesetzter unterer Luftsammler.
	_platte(k, GRAPHIT, Vector3(-0.034, -1.154, -0.015), 1.281, 0.128, 0.746, 0.055, 0.011)
	_platte(k, WEISS, Vector3(-0.034, -1.214, -0.015), 1.148, 0.109, 0.677, 0.042, 0.01)

	N.anschluesse(k, "luftaufbereiter")
	# Die nominelle Montageebene z = 0.56 liegt hinter dem Aussenmass.
	# Die Laschen sitzen deshalb buendig in der hinteren Haltebruecke.
	k.push(Vector3(0, 0, -0.035))
	N.halter(k, "luftaufbereiter", HALTER)
	k.pop()


# ASTERION / Schwerkraftplatte
# Abgeflachte Waben auf einem durchgehenden, geschlossenen Traeger.

static func _schwerkraftplatte(k: MeshKit) -> void:
	# Lokales -Z ist nach der Drehung die begehbare Oberseite.
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	_platte(k, GRAPHIT, Vector3(0, 0, 0.019), 1.552, 1.552, 0.094, 0.103, 0.009)
	_rahmen(k, WEISS, Vector3(0, 0, -0.008), 1.574, 1.574, 0.073, 0.1, 0.099)
	_platte(k, GRAPHIT, Vector3(0, 0, -0.019), 1.449, 1.449, 0.058, 0.076, 0.006)

	# Axiale Rasterkoordinaten fuer 19 vollstaendige Sechsecke.
	# Jeder Leuchtrahmen ist in der dunklen Grundplatte verankert.
	for q: int in range(-2, 3):
		for r: int in range(-2, 3):
			if absi(q + r) > 2:
				continue
			var x := 0.222 * q
			var y := 0.25634 * (r + 0.5 * q)
			var mitte := Vector3(x, y, -0.041)
			_ring(k, LICHT, mitte, 0.145, 0.122, 0.035, 6)
			_scheibe(k, GRAPHIT, Vector3(x, y, -0.046), 0.137, 0.043, 6, 0.005)

	# Vier magnetisch eingesetzte Eckfelder.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.push(Vector3(sx * 0.581, sy * 0.568, -0.041), Vector3(0, 0, -sx * sy * 45.0))
			_platte(k, GRAPHIT, Vector3.ZERO, 0.223, 0.106, 0.04, 0.024, 0.005)
			_b(k, WEISS, Vector3(0, 0, -0.012), Vector3(0.132, 0.025, 0.026), 0.003)
			k.pop()

	_platte(k, GRAPHIT, Vector3(0, -0.673, -0.041), 0.509, 0.085, 0.043, 0.021, 0.005)
	_schrift(k, Vector3(0, -0.673, -0.0625), "ASTERION 9", 0.036, WEISS)
	k.pop()

	# Versorgungsbett innerhalb der Plattenstaerke.
	_b(k, GRAPHIT, Vector3(0.689, 0, 0), Vector3(0.152, 0.127, 0.188), 0.009)
	N.anschluesse(k, "schwerkraftplatte")

	# Die genormten Haltepunkte liegen 20 mm ausserhalb der Platte.
	# Nur die Laschen werden in X in den weissen Rand eingelassen.
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(0.946, 1, 1))
	N.halter(k, "schwerkraftplatte", HALTER)
	k.pop()


# VEKTRA / Verteiler
# Zwei Vierergruppen, acht optische Zustandsanzeigen und eine Serviceklappe.

static func _verteiler(k: MeshKit) -> void:
	# Tragende Rueckwanne mit durchgehenden Anschlussleisten.
	_platte(k, GRAPHIT, Vector3(0, 0, 0.045), 0.735, 1.017, 0.184, 0.057, 0.012)
	_platte(k, WEISS, Vector3(0, 0, -0.024), 0.778, 0.982, 0.189, 0.063, 0.013)
	for s: float in [-1.0, 1.0]:
		_platte(k, GRAPHIT, Vector3(0, s * 0.482, 0.046), 0.709, 0.108, 0.17, 0.029, 0.008)
		_platte(k, WEISS, Vector3(0, s * 0.464, -0.054), 0.739, 0.091, 0.119, 0.026, 0.007)
		for x: float in [-0.304, 0.304]:
			_platte(k, GRAPHIT, Vector3(x, s * 0.464, 0.104), 0.131, 0.132, 0.076, 0.023, 0.005)

	# Die Frontschale bildet den erhoehten Rand der versenkten Klappe.
	_rahmen(k, WEISS, Vector3(0, -0.063, -0.111), 0.692, 0.603, 0.042, 0.074, 0.051)
	_platte(k, GRAPHIT, Vector3(0, -0.063, -0.109), 0.596, 0.507, 0.043, 0.041, 0.005)

	# Acht Sicherungsschieber in zwei Baenken.
	for j: int in range(2):
		for i: int in range(4):
			var x := -0.201 + 0.134 * i
			var y := 0.046 - j * 0.168
			_platte(k, GRAPHIT, Vector3(x, y, -0.126), 0.105, 0.14, 0.03, 0.016, 0.003)
			_platte(k, WEISS, Vector3(x, y + 0.011, -0.135), 0.077, 0.088, 0.025, 0.012, 0.003)
			_b(k, GRAPHIT, Vector3(x, y + 0.031, -0.137), Vector3(0.046, 0.015, 0.022), 0.002)

	# Acht einzelne Lichtpunkte in einer gemeinsamen, schmalen Fuge.
	_platte(k, GRAPHIT, Vector3(0, 0.319, -0.116), 0.644, 0.081, 0.042, 0.021, 0.004)
	for i: int in range(8):
		var x := -0.266 + i * 0.076
		_scheibe(k, LICHT, Vector3(x, 0.319, -0.134), 0.015, 0.024, 8, 0.002)

	# Die Verriegelung bleibt unterhalb der Vorderkante des Rahmens.
	_platte(k, WEISS, Vector3(0, -0.262, -0.128), 0.196, 0.039, 0.028, 0.012, 0.003)
	_b(k, GRAPHIT, Vector3(0.058, -0.262, -0.135), Vector3(0.019, 0.023, 0.022), 0.002)
	_schrift(k, Vector3(0, 0.406, -0.1185), "VEKTRA 9", 0.039)

	N.anschluesse(k, "verteiler")
	# Die 50 mm tiefen Laschen schliessen mit der Rueckseite ab.
	k.push(Vector3(0, 0, -0.035))
	N.halter(k, "verteiler", HALTER)
	k.pop()

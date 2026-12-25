extends RefCounted
## HBS und TKM Schwerlast
## Austauschmodule fuer Werften, Erzfrachter und Bergbaustationen.
## Alle Masse beziehen sich auf das unveraenderliche Modulkoordinatensystem.

const N := preload("res://models/norm.gd")

const BLAU := Color("24507c")
const DUNKELBLAU := Color("183650")
const SAND := Color("b99a6e")
const GUSS := Color("8d8f89")
const EISEN := Color("39444a")
const SCHWARZ := Color("1b2024")
const BLANK := Color("b4bab9")
const STAHL := Color("66757c")
const ROT := Color("bd352c")
const GELB := Color("e6b52d")
const CREME := Color("e5dfc9")
const MESSING := Color("b18c49")
const ORANGE := Color("ea7a26")
const KERN := Color("59d6dc")
const LICHT := Color("fff0ca")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD
const O := Vector3.ZERO


static func ids() -> PackedStringArray:
	return [
		"in_pumpe",
		"in_tank",
		"in_druckregler",
		"in_triebwerk",
		"in_steuerduese",
		"in_reaktor",
		"in_flutlicht",
		"in_ventil"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"in_pumpe": _pumpe(k)
		"in_tank": _tank(k)
		"in_druckregler": _druckregler(k)
		"in_triebwerk": _triebwerk(k)
		"in_steuerduese": _steuerduese(k)
		"in_reaktor": _reaktor(k)
		"in_flutlicht": _flutlicht(k)
		"in_ventil": _ventil(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Gussteile, Beschriftungen und Instrumente
# ---------------------------------------------------------------------------

static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase := 0.008) -> void:
	k.mat(c, 0.46, 0.51).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n := 16, fase := 0.003) -> void:
	k.mat(c, 0.52, 0.46).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _rohr(k: MeshKit, c: Color, punkte: PackedVector3Array, r: float, n := 8) -> void:
	k.mat(c, 0.5, 0.45).tube(punkte, r, n, true)


static func _traeger(k: MeshKit, c: Color, a: Vector3, b: Vector3, w: float, t: float, fase := 0.006) -> void:
	var d := b - a
	k.push_dir((a + b) * 0.5, d)
	_b(k, c, O, Vector3(w, d.length(), t), fase)
	k.pop()


## Geschlossener Ring mit rechteckigem Querschnitt.
static func _ring(k: MeshKit, c: Color, p: Vector3, achse: Vector3, innen: float, aussen: float, h: float, n := 20) -> void:
	var d := h * 0.5
	k.mat(c, 0.62, 0.42).push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(innen, -d),
		Vector2(aussen, -d),
		Vector2(aussen, d),
		Vector2(innen, d),
		Vector2(innen, -d)
	]), n, 25.0)
	k.pop()


## Eingelassene Sechskantkoepfe mit ausreichend tiefem Schaft.
static func _bolzen(k: MeshKit, p: Vector3, achse: Vector3, r: float) -> void:
	_c(k, BLANK, p + achse.normalized() * 0.002, achse, r, 0.024, 6, 0.0015)


static func _kranz(k: MeshKit, p: Vector3, achse: Vector3, radius: float, anzahl: int, r: float, versatz := 0.0) -> void:
	k.push_dir(p, achse)
	for i: int in range(anzahl):
		var a := TAU * float(i) / float(anzahl) + versatz
		_bolzen(k, Vector3(cos(a) * radius, 0, sin(a) * radius), Y, r)
	k.pop()


## Die Schriftvorlage liefert die Striche der Kit-Schrift.
## Jeder Strich wird als eigener massiver Gusssteg in die Platte eingelassen.
## Lokale Leserichtung +Z.
static func _relief(k: MeshKit, text: String, h: float, c: Color) -> void:
	var vorlage := MeshKit.new()
	vorlage.label(text, h)
	k.mat(c, 0.4, 0.5)
	var spalt := minf(0.0007, h * 0.012)
	for i: int in range(0, vorlage._v.size(), 4):
		var a: Vector3 = vorlage._v[i]
		var b: Vector3 = vorlage._v[i + 2]
		var mitte := (a + b) * 0.5
		var breite := absf(b.x - a.x) - spalt
		var hoehe := absf(b.y - a.y)
		k.box(Vector3(breite, hoehe, 0.022), 0.0, mitte - Z * 0.006)


static func _schrift(k: MeshKit, p: Vector3, text: String, h: float, c := CREME) -> void:
	k.push(p, Vector3(0, 180, 0))
	_relief(k, text, h, c)
	k.pop()


## Schild mit geschlossener Rueckwand und zwei eingelassenen Nieten.
static func _schild(k: MeshKit, p: Vector3, w: float, h: float, text: String, th: float, grund := SCHWARZ, schrift := CREME) -> void:
	_b(k, grund, p, Vector3(w, h, 0.032), 0.005)
	_schrift(k, p + F * 0.016, text, th, schrift)
	for s: float in [-1.0, 1.0]:
		_c(k, BLANK, p + Vector3(s * (w * 0.5 - 0.017), 0, -0.012), F, 0.006, 0.020, 6, 0.0)


## Geschmiedete Hebeoese mit massiver angeschweisster Sohle.
## Die Oeffnung liegt in der XY-Ebene.
static func _oese(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	_b(k, c, p - Y * (r * 0.68), Vector3(r * 2.15, r * 0.78, r * 0.88), r * 0.10)
	_ring(k, c, p, Z, r * 0.49, r, r * 0.69, 14)


## Handrad mit durchgehender Nabe, vier Speichen und Sicherungsmutter.
static func _rad(k: MeshKit, p: Vector3, achse: Vector3, r: float, c := ROT) -> void:
	k.push_dir(p, achse)
	var dicke := maxf(0.011, r * 0.105)
	k.mat(c, 0.36, 0.46).torus(r - dicke, dicke, 20, 6)
	for i: int in range(4):
		k.push(O, Vector3(0, i * 90.0, 0))
		_b(k, c, X * (r * 0.46), Vector3(r * 0.86, 0.023, maxf(0.022, r * 0.16)), 0.004)
		k.pop()
	_c(k, c, O, Y, r * 0.235, 0.044, 12, 0.003)
	_c(k, BLANK, Y * 0.022, Y, r * 0.145, 0.022, 6, 0.0015)
	k.pop()


## Manometer mit gestuftem Gehaeuse, Skalenstrichen und Zeiger.
## p ist die Mitte des Gehaeuses, Blickrichtung -Z.
static func _uhr(k: MeshKit, p: Vector3, r: float, winkel: float) -> void:
	k.push(p)
	_c(k, SCHWARZ, O, F, r, 0.064, 16, 0.005)
	_c(k, BLANK, F * 0.027, F, r * 0.93, 0.025, 16, 0.002)
	_c(k, CREME, F * 0.035, F, r * 0.79, 0.023, 16, 0.001)
	for i: int in range(7):
		var a := -120.0 + i * 40.0
		k.push(F * 0.040, Vector3(0, 0, a))
		var farbe := ROT if i >= 5 else SCHWARZ
		_b(k, farbe, Y * (r * 0.63), Vector3(0.0045, r * 0.16, 0.020), 0.0)
		k.pop()
	k.push(F * 0.043, Vector3(0, 0, winkel))
	_b(k, ROT, Y * (r * 0.24), Vector3(0.007, r * 0.77, 0.021), 0.0)
	k.pop()
	_c(k, SCHWARZ, F * 0.046, F, 0.009, 0.022, 8, 0.0)
	k.pop()


# ---------------------------------------------------------------------------
# HBS K3-12  Dreistufige Kreiselpumpe
# ---------------------------------------------------------------------------

static func _pumpe(k: MeshKit) -> void:
	N.anschluesse(k, "pumpe")
	N.halter(k, "pumpe", ORANGE)

	# Zwei Maschinenbetten mit durchgehenden Querjochen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.448, -0.526, 0), Vector3(0.145, 0.132, 0.884), 0.016)
		_b(k, BLAU, Vector3(0, -0.459, s * 0.302), Vector3(1.014, 0.108, 0.134), 0.013)
		_b(k, GELB, Vector3(s * 0.448, -0.487, -0.435), Vector3(0.135, 0.049, 0.032), 0.005)

	_b(k, DUNKELBLAU, Vector3(0, -0.348, -0.028), Vector3(0.558, 0.205, 0.632), 0.033)

	# Gemeinsamer Saug- und Drucksammler.
	_c(k, GUSS, O, X, 0.103, 1.008, 16, 0.008)
	for s: float in [-1.0, 1.0]:
		_c(k, BLAU, X * (s * 0.397), X, 0.138, 0.112, 16, 0.006)
		_c(k, BLANK, X * (s * 0.453), X, 0.142, 0.032, 16, 0.003)
		_b(k, BLAU, Vector3(s * 0.306, -0.176, 0), Vector3(0.115, 0.320, 0.154), 0.014)

	# Drei axial versetzte Spiralgehaeuse mit wachsendem Querschnitt.
	for j: int in range(3):
		var z := -0.275 + j * 0.116
		var radius := 0.266 + j * 0.011
		_c(k, BLAU, Vector3(-0.035, -0.038, z), Z, radius, 0.130, 20, 0.012)
		_c(k, EISEN, Vector3(-0.035, -0.038, z - 0.052), Z, radius + 0.012, 0.035, 20, 0.003)
		var weg := PackedVector3Array()
		var radien := PackedFloat32Array()
		for i: int in range(13):
			var t := float(i) / 12.0
			var a := -0.5 * PI + t * 1.76 * PI
			var rr := 0.118 + t * 0.123
			weg.push_back(Vector3(-0.035 + cos(a) * rr, -0.038 + sin(a) * rr, z - 0.057))
			radien.push_back(0.025 + t * 0.033)
		k.mat(BLAU, 0.48, 0.5).tube(weg, 0.035, 7, true, radien)

	_c(k, GUSS, Vector3(-0.035, -0.038, -0.355), F, 0.155, 0.071, 16, 0.009)
	_c(k, BLAU, Vector3(-0.035, -0.038, -0.399), F, 0.113, 0.050, 16, 0.006)
	_kranz(k, Vector3(-0.035, -0.038, -0.390), F, 0.132, 8, 0.014)
	_schrift(k, Vector3(-0.035, -0.038, -0.424), "HBS", 0.062)

	# Querliegender Elektromotor mit Kuehlmantel und Winkelgetriebe.
	_b(k, BLAU, Vector3(-0.279, 0.052, 0.201), Vector3(0.250, 0.355, 0.302), 0.042)
	_c(k, SCHWARZ, Vector3(-0.137, 0.072, 0.235), X, 0.135, 0.145, 16, 0.008)
	_c(k, GELB, Vector3(-0.119, 0.072, 0.235), X, 0.161, 0.115, 16, 0.008)
	_c(k, BLAU, Vector3(0.142, 0.072, 0.235), X, 0.191, 0.429, 20, 0.014)
	for i: int in range(12):
		k.push(Vector3(0.142, 0.072, 0.235), Vector3(i * 30.0, 0, 0))
		_b(k, BLAU, Y * 0.194, Vector3(0.383, 0.052, 0.025), 0.005)
		k.pop()
	_c(k, EISEN, Vector3(0.367, 0.072, 0.235), X, 0.207, 0.058, 20, 0.007)
	_c(k, GUSS, Vector3(0.411, 0.072, 0.235), X, 0.158, 0.056, 16, 0.010)
	for i: int in range(5):
		_b(k, SCHWARZ, Vector3(0.435, -0.008 + i * 0.040, 0.235), Vector3(0.024, 0.021, 0.206), 0.004)

	# Klemmenkasten unter der genormten Netzbuchse.
	_b(k, DUNKELBLAU, Vector3(0, 0.278, 0.203), Vector3(0.222, 0.140, 0.196), 0.016)
	_b(k, GUSS, Vector3(0, 0.342, 0.203), Vector3(0.246, 0.035, 0.215), 0.005)

	# Messbruecke vor dem Motor.
	_b(k, BLAU, Vector3(-0.090, 0.233, -0.142), Vector3(0.385, 0.124, 0.163), 0.017)
	for s: float in [-1.0, 1.0]:
		var x := -0.090 + s * 0.109
		_c(k, MESSING, Vector3(x, 0.319, -0.161), Y, 0.024, 0.133, 10, 0.002)
		_uhr(k, Vector3(x, 0.408, -0.161), 0.088, 34.0 * s - 12.0)

	# Regelspindel und freistehendes Handrad rechts.
	_c(k, BLAU, Vector3(0.337, 0.175, -0.036), Y, 0.074, 0.342, 12, 0.006)
	_c(k, BLANK, Vector3(0.337, 0.414, -0.036), Y, 0.026, 0.248, 10, 0.002)
	_c(k, GUSS, Vector3(0.337, 0.337, -0.036), Y, 0.087, 0.047, 12, 0.004)
	_rad(k, Vector3(0.337, 0.557, -0.036), Y, 0.143)
	_oese(k, Vector3(-0.331, 0.264, 0.252), 0.066, GUSS)

	# Schutzbuegel um die vorderen Instrumente.
	_rohr(k, GELB, PackedVector3Array([
		Vector3(-0.448, -0.462, -0.327),
		Vector3(-0.448, 0.452, -0.327),
		Vector3(-0.402, 0.526, -0.327),
		Vector3(0.070, 0.526, -0.327),
		Vector3(0.125, 0.481, -0.327),
		Vector3(0.125, 0.195, -0.327)
	]), 0.023, 8)
	_b(k, BLAU, Vector3(0.125, 0.178, -0.264), Vector3(0.075, 0.092, 0.167), 0.009)
	_schild(k, Vector3(0, -0.457, -0.376), 0.443, 0.080, "MAX 12 BAR", 0.041)


# ---------------------------------------------------------------------------
# HBS D40  Liegender Druckbehaelter
# ---------------------------------------------------------------------------

static func _tank(k: MeshKit) -> void:
	N.anschluesse(k, "tank")
	N.halter(k, "tank", ORANGE)

	# Geschlossener Druckkoerper mit gewoelbten Boeden.
	k.mat(BLAU, 0.46, 0.47).push_dir(O, Z)
	k.lathe(PackedVector2Array([
		Vector2(0, -2.046),
		Vector2(0.181, -2.046),
		Vector2(0.346, -2.014),
		Vector2(0.525, -1.945),
		Vector2(0.682, -1.833),
		Vector2(0.798, -1.693),
		Vector2(0.848, -1.536),
		Vector2(0.859, -1.390),
		Vector2(0.859, 1.390),
		Vector2(0.848, 1.536),
		Vector2(0.798, 1.693),
		Vector2(0.682, 1.833),
		Vector2(0.525, 1.945),
		Vector2(0.346, 2.014),
		Vector2(0.181, 2.046),
		Vector2(0, 2.046)
	]), 32, 42.0)
	k.pop()

	# Vier umlaufende Verstaerkungsringe mit schmaler blanker Kante.
	for z: float in [-1.335, -0.465, 0.465, 1.335]:
		_ring(k, DUNKELBLAU, Z * z, Z, 0.825, 0.923, 0.132, 28)
		_ring(k, GUSS, Z * (z - 0.045), Z, 0.901, 0.936, 0.035, 28)
		for s: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(0, s * 0.915, z), Vector3(0.214, 0.115, 0.153), 0.014)
			_b(k, EISEN, Vector3(s * 0.915, 0, z), Vector3(0.115, 0.214, 0.153), 0.014)

	# Diagonale Sattelstuecke greifen in Mantel und Normlaschen.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for z: float in [-1.05, 1.29]:
				_traeger(k, GUSS,
					Vector3(sx * 0.536, sy * 0.536, z),
					Vector3(sx * 0.940, sy * 0.940, z),
					0.149, 0.132, 0.012)

			# Vier durchgehende Schutzrohre.
			_c(k, EISEN, Vector3(sx * 0.942, sy * 0.942, 0), Z, 0.064, 3.722, 12, 0.005)
			for sz: float in [-1.0, 1.0]:
				var ecke := Vector3(sx * 0.942, sy * 0.942, sz * 1.805)
				_b(k, SCHWARZ, ecke, Vector3(0.235, 0.235, 0.292), 0.036)
				_b(k, GELB, ecke + Z * (sz * 0.122), Vector3(0.214, 0.214, 0.067), 0.016)
				_bolzen(k, ecke + Z * (sz * 0.155), Z * sz, 0.027)

	# Stirnrahmen mit diagonal abgestuetzten Ecken.
	for sz: float in [-1.0, 1.0]:
		var z := sz * 1.793
		for s: float in [-1.0, 1.0]:
			_c(k, GUSS, Vector3(0, s * 0.942, z), X, 0.058, 1.924, 12, 0.004)
			_c(k, GUSS, Vector3(s * 0.942, 0, z), Y, 0.058, 1.924, 12, 0.004)
			for t: float in [-1.0, 1.0]:
				_traeger(k, BLAU,
					Vector3(s * 0.942, t * 0.592, z),
					Vector3(s * 0.592, t * 0.942, z),
					0.092, 0.116, 0.009)

	# Laengsgurte zwischen Rahmen und Ringlaschen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(0, s * 0.954, 0), Vector3(0.145, 0.078, 3.614), 0.012)
		_b(k, EISEN, Vector3(s * 0.954, 0, 0), Vector3(0.078, 0.145, 3.614), 0.012)

	# Wartungsmannloch auf dem hinteren Boden.
	_c(k, DUNKELBLAU, Z * 1.973, Z, 0.471, 0.158, 28, 0.018)
	_c(k, BLANK, Z * 2.037, Z, 0.455, 0.074, 28, 0.006)
	_c(k, SCHWARZ, Z * 2.068, Z, 0.372, 0.044, 24, 0.004)
	_c(k, BLAU, Z * 2.087, Z, 0.351, 0.049, 24, 0.007)
	_kranz(k, Z * 2.074, Z, 0.412, 16, 0.024, PI / 16.0)
	for s: float in [-1.0, 1.0]:
		_b(k, GUSS, Vector3(s * 0.154, 0, 2.106), Vector3(0.055, 0.291, 0.044), 0.008)
	k.push(Vector3(0, 0, 2.112))
	_relief(k, "HBS", 0.085, CREME)
	k.pop()

	# Verstarkter Hals hinter dem genormten Brennstoffflansch.
	_c(k, GUSS, Z * -2.008, Z, 0.175, 0.112, 20, 0.009)
	_c(k, DUNKELBLAU, Z * -2.051, Z, 0.156, 0.047, 20, 0.004)
	_kranz(k, Z * -2.075, F, 0.139, 8, 0.012)

	# Flache gegossene Werksplatten auf beiden langen Seiten.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.846, 0.228, 0), Vector3(0, -s * 90.0, 0))
		_b(k, DUNKELBLAU, O, Vector3(0.803, 0.319, 0.155), 0.026)
		_b(k, GUSS, F * 0.074, Vector3(0.746, 0.265, 0.036), 0.009)
		_schrift(k, Vector3(0, 0.049, -0.092), "HBS", 0.123, SCHWARZ)
		_schrift(k, Vector3(0, -0.074, -0.092), "MAX 12 BAR", 0.053, SCHWARZ)
		k.pop()

	# Hubpunkte im oberen Schutzrahmen.
	for z: float in [-1.335, 1.335]:
		for s: float in [-1.0, 1.0]:
			_b(k, BLAU, Vector3(s * 0.397, 0.811, z), Vector3(0.211, 0.205, 0.148), 0.019)
			_oese(k, Vector3(s * 0.397, 0.948, z), 0.105, GUSS)


# ---------------------------------------------------------------------------
# HBS DR-12  Membrandruckregler mit Federhaube
# ---------------------------------------------------------------------------

static func _druckregler(k: MeshKit) -> void:
	N.anschluesse(k, "druckregler")

	# Nur die untersten 24 mm der Normlaschen werden auf die verfuegbare
	# Bodenfreiheit gestaucht. Die Haltepunkte und Schrauben bleiben stehen.
	var beginn := k._v.size()
	N.halter(k, "druckregler", ORANGE)
	for i: int in range(beginn, k._v.size()):
		var v: Vector3 = k._v[i]
		if v.y < -0.36:
			v.y = -0.36 + (v.y + 0.36) * 0.60
			k._v[i] = v

	_b(k, EISEN, Vector3(0, -0.302, 0), Vector3(0.464, 0.112, 0.423), 0.016)
	_b(k, BLAU, Vector3(0, -0.143, 0), Vector3(0.493, 0.291, 0.337), 0.036)
	_c(k, GUSS, Vector3(0, -0.096, 0), X, 0.104, 0.738, 16, 0.006)

	for s: float in [-1.0, 1.0]:
		_c(k, BLAU, Vector3(s * 0.267, -0.096, 0), X, 0.137, 0.124, 16, 0.008)
		_c(k, BLANK, Vector3(s * 0.335, -0.096, 0), X, 0.140, 0.038, 16, 0.003)
		_kranz(k, Vector3(s * 0.354, -0.096, 0), X * s, 0.116, 6, 0.012)
		_b(k, DUNKELBLAU, Vector3(s * 0.188, -0.196, 0), Vector3(0.061, 0.193, 0.376), 0.009)

	# Membrankammer mit umlaufender Trennfuge.
	_c(k, DUNKELBLAU, Y * 0.003, Y, 0.211, 0.081, 20, 0.008)
	_c(k, BLANK, Y * 0.039, Y, 0.216, 0.035, 20, 0.004)
	_c(k, SCHWARZ, Y * 0.053, Y, 0.205, 0.023, 20, 0.002)
	_c(k, BLAU, Y * 0.069, Y, 0.212, 0.035, 20, 0.004)
	_kranz(k, Y * 0.0865, Y, 0.190, 10, 0.013, PI / 10.0)

	# Ausgestellte Federhaube mit schmalem Hals.
	k.mat(BLAU, 0.5, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.071),
		Vector2(0.161, 0.071),
		Vector2(0.161, 0.103),
		Vector2(0.145, 0.125),
		Vector2(0.103, 0.184),
		Vector2(0.089, 0.231),
		Vector2(0.077, 0.250),
		Vector2(0, 0.250)
	]), 20)
	for i: int in range(8):
		k.push(O, Vector3(0, i * 45.0, 0))
		_traeger(k, BLAU, Vector3(0.150, 0.091, 0), Vector3(0.081, 0.232, 0), 0.026, 0.032, 0.004)
		k.pop()
	_c(k, GUSS, Y * 0.246, Y, 0.087, 0.036, 12, 0.004)
	_c(k, BLANK, Y * 0.291, Y, 0.031, 0.100, 10, 0.002)
	_rad(k, Y * 0.337, Y, 0.152)

	# Getrennte Vor- und Hinterdruckanzeigen.
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 0.221, 0.105, -0.143)
		_c(k, MESSING, Vector3(s * 0.221, 0.018, -0.119), Y, 0.026, 0.164, 10, 0.003)
		_c(k, EISEN, p + Z * 0.034, Z, 0.044, 0.091, 10, 0.003)
		_uhr(k, p, 0.084, -28.0 + s * 39.0)

	# Federbelastetes Sicherheitsventil mit gelbem Probehebel.
	_c(k, MESSING, Vector3(0.303, 0.041, 0.067), Y, 0.046, 0.189, 12, 0.004)
	_c(k, GUSS, Vector3(0.303, 0.124, 0.067), Y, 0.059, 0.049, 12, 0.004)
	_c(k, ROT, Vector3(0.303, 0.164, 0.067), Y, 0.033, 0.071, 10, 0.003)
	_c(k, BLANK, Vector3(0.303, 0.197, 0.067), Z, 0.024, 0.104, 10, 0.002)
	_traeger(k, GELB, Vector3(0.282, 0.189, 0.067), Vector3(0.420, 0.244, 0.067), 0.032, 0.044, 0.005)
	_b(k, SCHWARZ, Vector3(0.409, 0.241, 0.067), Vector3(0.068, 0.039, 0.056), 0.007)

	# Rueckseitige Sollwertplombe und vorderes Gusstypenschild.
	_b(k, GUSS, Vector3(0, -0.133, 0.175), Vector3(0.226, 0.109, 0.051), 0.008)
	k.push(Vector3(0, -0.133, 0.2005))
	_relief(k, "12 BAR", 0.036, SCHWARZ)
	k.pop()
	_schild(k, Vector3(0, -0.145, -0.174), 0.289, 0.112, "HBS", 0.074, DUNKELBLAU, CREME)
	_b(k, GELB, Vector3(0, -0.279, -0.210), Vector3(0.286, 0.037, 0.028), 0.004)


# ---------------------------------------------------------------------------
# HBS ST-40  Schwerlast-Haupttriebwerk
# ---------------------------------------------------------------------------

static func _triebwerk(k: MeshKit) -> void:
	N.anschluesse(k, "triebwerk")
	N.halter(k, "triebwerk", ORANGE)

	# Geschlossener Schubrahmen. Die Normlaschen sitzen auf den Eckknoten.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.635, 0, -1.646), Vector3(0.176, 1.452, 0.158), 0.019)
		_b(k, EISEN, Vector3(0, s * 0.635, -1.644), Vector3(1.448, 0.172, 0.151), 0.018)
		for t: float in [-1.0, 1.0]:
			var a := Vector3(s * 0.633, t * 0.633, -1.644)
			var b := Vector3(s * 0.482, t * 0.482, -0.467)
			_b(k, BLAU, a, Vector3(0.235, 0.235, 0.176), 0.025)
			_traeger(k, BLAU, a, b, 0.161, 0.145, 0.015)
			_traeger(k, GUSS,
				Vector3(s * 0.635, t * 0.571, -1.509),
				Vector3(s * 0.122, t * 0.510, -0.715),
				0.084, 0.097, 0.009)

	# Einspritzkopf und Brennkammer.
	_c(k, DUNKELBLAU, Z * -1.055, Z, 0.498, 1.113, 24, 0.029)
	_c(k, GUSS, Z * -1.517, Z, 0.589, 0.163, 24, 0.015)
	_c(k, BLAU, Z * -1.602, Z, 0.396, 0.125, 24, 0.014)
	_c(k, EISEN, Z * -0.554, Z, 0.698, 0.214, 24, 0.015)
	_c(k, BLANK, Z * -0.453, Z, 0.724, 0.068, 24, 0.006)
	_kranz(k, Z * -0.487, F, 0.662, 12, 0.029)

	# Hinter den beiden Normhaelsen sitzen getrennte Versorgungskonsolen.
	_b(k, BLAU, Vector3(0.742, 0, -1.609), Vector3(0.268, 0.315, 0.211), 0.023)
	_c(k, GUSS, Vector3(0.770, 0, -1.658), Z, 0.148, 0.105, 16, 0.006)
	_b(k, SCHWARZ, Vector3(-0.420, -0.420, -1.605), Vector3(0.269, 0.264, 0.216), 0.021)
	_b(k, GELB, Vector3(-0.420, -0.420, -1.703), Vector3(0.190, 0.190, 0.037), 0.005)

	# Kurze, breite Glocke. Das Profil schliesst sich am Hals.
	# Die Innenkontur bleibt durchgehend mindestens 0.10 m zurueckgesetzt.
	k.mat(STAHL, 0.78, 0.39).push_dir(O, Z)
	k.lathe(PackedVector2Array([
		Vector2(0.370, -0.495),
		Vector2(0.536, -0.495),
		Vector2(0.603, -0.359),
		Vector2(0.639, -0.174),
		Vector2(0.734, 0.064),
		Vector2(0.885, 0.352),
		Vector2(1.018, 0.682),
		Vector2(1.111, 1.014),
		Vector2(1.164, 1.368),
		Vector2(1.184, 1.685),
		Vector2(1.178, 1.773),
		Vector2(1.155, 1.793),
		Vector2(1.049, 1.793),
		Vector2(1.027, 1.753),
		Vector2(1.024, 1.678),
		Vector2(1.008, 1.386),
		Vector2(0.962, 1.069),
		Vector2(0.875, 0.745),
		Vector2(0.750, 0.432),
		Vector2(0.599, 0.135),
		Vector2(0.493, -0.123),
		Vector2(0.451, -0.303),
		Vector2(0.370, -0.405),
		Vector2(0.370, -0.495)
	]), 32, 40.0)
	k.pop()

	# Dunkler, zurueckliegender Kammerboden am geschlossenen Ende.
	_c(k, SCHWARZ, Z * -0.418, Z, 0.419, 0.090, 24, 0.008)
	_c(k, EISEN, Z * -0.377, Z, 0.276, 0.042, 20, 0.004)
	_c(k, SCHWARZ, Z * -0.357, Z, 0.195, 0.031, 20, 0.003)

	# Fuenf massive Spannringe.
	var ringdaten: Array[Vector3] = [
		Vector3(-0.146, 0.607, 0.739),
		Vector3(0.283, 0.802, 0.946),
		Vector3(0.726, 0.995, 1.121),
		Vector3(1.182, 1.105, 1.231),
		Vector3(1.658, 1.150, 1.273)
	]
	for i: int in range(ringdaten.size()):
		var q: Vector3 = ringdaten[i]
		var farbe := GUSS if i == 4 else DUNKELBLAU
		_ring(k, farbe, Z * q.x, Z, q.y, q.z, 0.104, 28)

	# Aussenliegende Kuehlrohre folgen der Glockenkontur.
	for i: int in range(16):
		k.push(O, Vector3(0, 0, i * 22.5))
		_rohr(k, BLANK, PackedVector3Array([
			Vector3(0.565, 0, -0.427),
			Vector3(0.646, 0, -0.168),
			Vector3(0.748, 0, 0.072),
			Vector3(0.899, 0, 0.358),
			Vector3(1.031, 0, 0.690),
			Vector3(1.126, 0, 1.030),
			Vector3(1.179, 0, 1.379),
			Vector3(1.194, 0, 1.676)
		]), 0.031, 7)
		k.pop()

	# Zwei seitliche Turbopumpen mit gerippten Lagergehaeusen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.868
		_b(k, EISEN, Vector3(s * 0.660, 0, -1.054), Vector3(0.451, 0.285, 0.335), 0.025)
		_c(k, BLAU, Vector3(x, 0, -1.062), Z, 0.245, 0.742, 18, 0.018)
		_c(k, GUSS, Vector3(x, 0, -1.385), Z, 0.283, 0.122, 18, 0.011)
		_c(k, DUNKELBLAU, Vector3(x, 0, -1.463), Z, 0.187, 0.084, 16, 0.009)
		_c(k, BLANK, Vector3(x, 0, -0.726), Z, 0.268, 0.078, 18, 0.006)
		for j: int in range(6):
			k.push(Vector3(x, 0, -1.054), Vector3(0, 0, j * 60.0))
			_b(k, BLAU, X * 0.248, Vector3(0.059, 0.042, 0.481), 0.006)
			k.pop()

		# Ausgeschwungene Kraftstoffleitungen zum Einspritzkopf.
		_rohr(k, ROT, PackedVector3Array([
			Vector3(x, s * 0.165, -1.313),
			Vector3(x, s * 0.390, -1.274),
			Vector3(s * 0.742, s * 0.563, -1.123),
			Vector3(s * 0.398, s * 0.697, -0.959),
			Vector3(s * 0.189, s * 0.655, -0.776),
			Vector3(s * 0.156, s * 0.445, -0.639)
		]), 0.083, 10)
		_c(k, BLANK, Vector3(x, s * 0.231, -1.301), Y, 0.111, 0.069, 12, 0.004)

		_rohr(k, ROT, PackedVector3Array([
			Vector3(x, -s * 0.165, -0.912),
			Vector3(x, -s * 0.389, -0.819),
			Vector3(s * 0.743, -s * 0.545, -0.639),
			Vector3(s * 0.492, -s * 0.405, -0.514)
		]), 0.060, 9)

	# Versorgungsbogen hinter dem Kraftstoffanschluss.
	_rohr(k, ROT, PackedVector3Array([
		Vector3(0.766, 0, -1.627),
		Vector3(0.947, 0, -1.572),
		Vector3(1.026, 0, -1.480),
		Vector3(0.942, 0, -1.350)
	]), 0.073, 10)

	# Typenschild auf dem Einspritzkopf.
	_b(k, DUNKELBLAU, Vector3(0, 0.129, -1.661), Vector3(0.632, 0.306, 0.063), 0.015)
	_schrift(k, Vector3(0, 0.182, -1.6925), "HBS", 0.118)
	_schrift(k, Vector3(0, 0.045, -1.6925), "40 T", 0.069, GELB)

	# Gelbe Schubrahmenmarkierungen.
	for s: float in [-1.0, 1.0]:
		_b(k, GELB, Vector3(0, s * 0.635, -1.714), Vector3(0.487, 0.074, 0.037), 0.006)


# ---------------------------------------------------------------------------
# HBS SD-8  Gepanzerte Steuerduese
# ---------------------------------------------------------------------------

static func _steuerduese(k: MeshKit) -> void:
	N.anschluesse(k, "steuerduese")
	N.halter(k, "steuerduese", ORANGE)

	# Vierkantiger Gusskorb mit verstaerkten Eckknoten.
	for s: float in [-1.0, 1.0]:
		_b(k, BLAU, Vector3(s * 0.321, 0, -0.251), Vector3(0.109, 0.719, 0.133), 0.015)
		_b(k, BLAU, Vector3(0, s * 0.305, -0.249), Vector3(0.714, 0.103, 0.138), 0.014)
		for t: float in [-1.0, 1.0]:
			_b(k, GUSS, Vector3(s * 0.325, t * 0.305, -0.228), Vector3(0.139, 0.137, 0.128), 0.018)
			_traeger(k, EISEN,
				Vector3(s * 0.318, t * 0.302, -0.216),
				Vector3(s * 0.254, t * 0.254, 0.502),
				0.066, 0.070, 0.009)

	# Druckkammer und Zulaufblock.
	_c(k, BLAU, Z * -0.230, Z, 0.253, 0.380, 20, 0.018)
	_c(k, GUSS, Z * -0.410, Z, 0.240, 0.077, 20, 0.007)
	_c(k, EISEN, Z * -0.497, Z, 0.134, 0.150, 16, 0.009)
	_c(k, BLANK, Z * -0.522, Z, 0.163, 0.044, 16, 0.004)
	_kranz(k, Z * -0.544, F, 0.142, 8, 0.012)

	# Doppeltes, voneinander unabhaengig betaetigtes Ventil.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.155
		_c(k, GUSS, Vector3(x, 0, -0.454), Z, 0.084, 0.182, 12, 0.006)
		_c(k, ROT, Vector3(x, 0, -0.538), Z, 0.077, 0.048, 12, 0.003)
		_c(k, BLANK, Vector3(x, 0, -0.563), Z, 0.040, 0.032, 8, 0.002)
		_c(k, EISEN, Vector3(x, 0.102, -0.436), Y, 0.047, 0.192, 12, 0.004)
		_c(k, MESSING, Vector3(x, 0.196, -0.436), Y, 0.059, 0.045, 10, 0.003)
		_c(k, SCHWARZ, Vector3(x, 0.224, -0.436), Y, 0.037, 0.038, 8, 0.003)
		_rohr(k, ROT, PackedVector3Array([
			Vector3(x, -0.032, -0.481),
			Vector3(x, -0.141, -0.477),
			Vector3(s * 0.113, -0.198, -0.400),
			Vector3(s * 0.085, -0.183, -0.282)
		]), 0.027, 8)

	# Seitlich angegossener elektrischer Verteiler.
	_b(k, DUNKELBLAU, Vector3(0.279, 0, -0.348), Vector3(0.191, 0.173, 0.163), 0.014)
	_b(k, GUSS, Vector3(0.363, 0, -0.348), Vector3(0.040, 0.156, 0.151), 0.005)

	# Dickwandige, am Hals geschlossene Duesenglocke.
	k.mat(STAHL, 0.77, 0.39).push_dir(O, Z)
	k.lathe(PackedVector2Array([
		Vector2(0.097, -0.113),
		Vector2(0.193, -0.113),
		Vector2(0.201, -0.029),
		Vector2(0.209, 0.072),
		Vector2(0.255, 0.191),
		Vector2(0.303, 0.326),
		Vector2(0.335, 0.472),
		Vector2(0.346, 0.593),
		Vector2(0.342, 0.632),
		Vector2(0.288, 0.632),
		Vector2(0.283, 0.591),
		Vector2(0.274, 0.484),
		Vector2(0.247, 0.350),
		Vector2(0.201, 0.218),
		Vector2(0.149, 0.090),
		Vector2(0.137, -0.015),
		Vector2(0.097, -0.072),
		Vector2(0.097, -0.113)
	]), 24, 40.0)
	k.pop()
	_c(k, SCHWARZ, Z * -0.066, Z, 0.147, 0.067, 18, 0.005)
	_ring(k, GUSS, Z * 0.025, Z, 0.179, 0.251, 0.063, 20)
	_ring(k, DUNKELBLAU, Z * 0.264, Z, 0.263, 0.335, 0.058, 24)
	_ring(k, GUSS, Z * 0.542, Z, 0.322, 0.395, 0.076, 24)

	# Acht Schutzstaebe um die Glocke, ohne den Strahlweg zu kreuzen.
	for i: int in range(8):
		k.push(O, Vector3(0, 0, 22.5 + i * 45.0))
		_rohr(k, EISEN, PackedVector3Array([
			Vector3(0.239, 0, -0.169),
			Vector3(0.295, 0, -0.105),
			Vector3(0.321, 0, 0.224),
			Vector3(0.383, 0, 0.539)
		]), 0.023, 8)
		k.pop()

	# Vier gelbe Stossleisten am Austrittsring.
	for i: int in range(4):
		k.push(O, Vector3(0, 0, i * 90.0))
		_b(k, GELB, Vector3(0.386, 0, 0.544), Vector3(0.061, 0.149, 0.091), 0.012)
		k.pop()

	_schild(k, Vector3(0, -0.307, -0.323), 0.311, 0.092, "HBS", 0.058, DUNKELBLAU)
	_b(k, GELB, Vector3(0, 0.308, -0.316), Vector3(0.250, 0.041, 0.033), 0.005)


# ---------------------------------------------------------------------------
# HBS R8  Reaktor mit acht vorgespannten Zugankern
# ---------------------------------------------------------------------------

static func _reaktor(k: MeshKit) -> void:
	N.anschluesse(k, "reaktor")
	N.halter(k, "reaktor", ORANGE)

	# Durchgehender, geschlossener Leuchtkern.
	k.mat(KERN, 0.14, 0.29, 0.8).push_dir(O, Y).cyl(0.491, 1.735, 28, 0.026).pop()

	# Massiver Stahlboden, Deckel und Halsstuecke.
	for s: float in [-1.0, 1.0]:
		_c(k, DUNKELBLAU, Y * (s * 0.856), Y, 0.622, 0.204, 24, 0.018)
		_c(k, GUSS, Y * (s * 0.936), Y, 0.692, 0.109, 24, 0.009)
		_c(k, BLAU, Y * (s * 1.004), Y, 0.554, 0.122, 24, 0.014)
		_c(k, EISEN, Y * (s * 1.060), Y, 0.301, 0.102, 20, 0.008)
		_c(k, BLANK, Y * (s * 1.091), Y, 0.184, 0.055, 18, 0.004)
		_kranz(k, Y * (s * 1.065), Y * s, 0.417, 10, 0.023)

		# Radiale Aufnahmen fuer alle vier Normlaschen je Kopf.
		for i: int in range(4):
			k.push(O, Vector3(0, i * 90.0, 0))
			_b(k, BLAU, Vector3(0.654, s * 0.938, 0), Vector3(0.241, 0.150, 0.171), 0.016)
			_b(k, GELB, Vector3(0.753, s * 0.937, 0), Vector3(0.055, 0.119, 0.150), 0.008)
			k.pop()

	# Acht massive Zuganker mit getrennten Muttern und Unterlagen.
	for i: int in range(8):
		var a := 22.5 + i * 45.0
		k.push(O, Vector3(0, a, 0))
		_c(k, BLANK, X * 0.664, Y, 0.052, 1.974, 12, 0.004)
		for s: float in [-1.0, 1.0]:
			_c(k, EISEN, Vector3(0.664, s * 0.885, 0), Y, 0.083, 0.117, 12, 0.004)
			_c(k, GUSS, Vector3(0.664, s * 0.982, 0), Y, 0.074, 0.093, 6, 0.006)
			_c(k, BLANK, Vector3(0.664, s * 1.028, 0), Y, 0.040, 0.037, 10, 0.002)
		k.pop()

	# Segmentierter Rippenmantel. Zwischen den Segmenten bleiben
	# schmale, tief eingelassene Sichtschlitze zum Kern.
	for i: int in range(12):
		k.push(O, Vector3(0, i * 30.0, 0))
		_b(k, BLAU, Vector3(0.501, 0, 0), Vector3(0.125, 1.572, 0.211), 0.017)
		_b(k, DUNKELBLAU, Vector3(0.561, 0, 0), Vector3(0.042, 1.510, 0.157), 0.007)
		_b(k, GUSS, Vector3(0.581, 0, 0), Vector3(0.034, 1.355, 0.042), 0.006)
		k.pop()

	# Die Rippen sind vollstaendige Ringe mit geschlossenem Querschnitt.
	for j: int in range(7):
		var y := -0.660 + j * 0.220
		var farbe := GUSS if j == 3 else BLAU
		_ring(k, farbe, Y * y, Y, 0.472, 0.611, 0.047, 18)

	# Zwei kraeftige Schutzguertel im Bereich der Zuganker.
	for s: float in [-1.0, 1.0]:
		_ring(k, EISEN, Y * (s * 0.750), Y, 0.514, 0.710, 0.082, 24)
		_ring(k, GELB, Y * (s * 0.750), Y, 0.686, 0.723, 0.033, 24)

	# Zweiseitige, seitlich verschraubte Servicekassetten.
	for s: float in [-1.0, 1.0]:
		k.push(O, Vector3(0, 90.0 * (s + 1.0), 0))
		_b(k, DUNKELBLAU, Vector3(0, 0, -0.584), Vector3(0.327, 0.397, 0.122), 0.019)
		_b(k, GUSS, Vector3(0, 0, -0.646), Vector3(0.303, 0.360, 0.043), 0.008)
		_b(k, SCHWARZ, Vector3(0, 0.036, -0.667), Vector3(0.262, 0.206, 0.026), 0.005)
		_schrift(k, Vector3(0, 0.074, -0.680), "HBS", 0.071)
		_schrift(k, Vector3(0, -0.015, -0.680), "R-8", 0.041, GELB)
		for j: int in range(3):
			var farbe := KERN if j < 2 else ROT
			k.mat(farbe, 0.2, 0.33, 0.45)
			k.push_dir(Vector3(-0.069 + j * 0.069, -0.117, -0.670), F).cyl(0.017, 0.029, 10, 0.002).pop()
		k.pop()

	# Obere Hebeoesen ausserhalb des Netzanschlusses.
	for s: float in [-1.0, 1.0]:
		_oese(k, Vector3(s * 0.389, 1.095, 0), 0.097, GUSS)


# ---------------------------------------------------------------------------
# TKM F4  Bergbaustrahler mit vier einzeln gefassten Leuchten
# ---------------------------------------------------------------------------

static func _flutlicht(k: MeshKit) -> void:
	N.anschluesse(k, "flutlicht")
	N.halter(k, "flutlicht", ORANGE)

	# Schwerer, zweigeteilter Standfuss mit Montagekufen.
	for s: float in [-1.0, 1.0]:
		_b(k, SCHWARZ, Vector3(s * 0.412, -0.806, 0), Vector3(0.199, 0.136, 0.533), 0.019)
		_b(k, SAND, Vector3(s * 0.412, -0.743, 0), Vector3(0.221, 0.082, 0.487), 0.012)
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * 0.412, -0.702, t * 0.174), Y, 0.023)
	_b(k, SAND, Vector3(0, -0.744, 0), Vector3(0.892, 0.161, 0.353), 0.023)
	_b(k, SCHWARZ, Vector3(0, -0.803, 0), Vector3(0.252, 0.092, 0.226), 0.013)
	_c(k, EISEN, Vector3(0, -0.636, 0), Y, 0.190, 0.108, 18, 0.009)
	_c(k, GUSS, Vector3(0, -0.583, 0), Y, 0.167, 0.058, 18, 0.005)
	_kranz(k, Vector3(0, -0.554, 0), Y, 0.139, 8, 0.015)

	# Gabel mit schraeg ansteigenden Seitenarmen und Drehzapfen.
	for s: float in [-1.0, 1.0]:
		_traeger(k, SAND, Vector3(s * 0.109, -0.593, 0.039),
			Vector3(s * 0.488, -0.393, 0.039), 0.123, 0.157, 0.016)
		_b(k, SAND, Vector3(s * 0.488, -0.094, 0.039), Vector3(0.113, 0.671, 0.153), 0.015)
		_b(k, SCHWARZ, Vector3(s * 0.488, 0.162, 0.039), Vector3(0.134, 0.241, 0.204), 0.021)
		_c(k, GUSS, Vector3(s * 0.484, 0.177, 0.039), X, 0.122, 0.186, 16, 0.007)
		_c(k, GELB, Vector3(s * 0.562, 0.177, 0.039), X, 0.085, 0.048, 12, 0.005)
		_c(k, SCHWARZ, Vector3(s * 0.582, 0.177, 0.039), X, 0.045, 0.030, 6, 0.003)

	# Gemeinsamer Leuchtentraeger.
	_b(k, SCHWARZ, Vector3(0, 0.260, 0.089), Vector3(0.904, 1.045, 0.269), 0.049)
	_b(k, SAND, Vector3(0, 0.260, -0.030), Vector3(0.949, 1.074, 0.141), 0.035)
	_b(k, EISEN, Vector3(0, 0.260, 0.210), Vector3(0.817, 0.938, 0.094), 0.016)

	# Vier geschlossene Reflektortopfe mit innenliegendem Leuchtkoerper.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector3(sx * 0.225, 0.260 + sy * 0.248, 0)
			k.push(p)
			_c(k, SCHWARZ, F * 0.110, F, 0.218, 0.187, 20, 0.012)
			_c(k, GUSS, F * 0.191, F, 0.211, 0.079, 20, 0.007)
			_ring(k, SAND, F * 0.229, F, 0.166, 0.216, 0.055, 20)
			_ring(k, BLANK, F * 0.247, F, 0.154, 0.182, 0.035, 20)
			k.mat(LICHT, 0.08, 0.22, 0.9)
			k.push_dir(F * 0.236, F).cyl(0.163, 0.056, 24, 0.009).pop()
			k.mat(LICHT, 0.1, 0.20, 0.9)
			k.push(F * 0.254).ellipsoid(Vector3(0.149, 0.149, 0.036), 16, 6).pop()
			for i: int in range(4):
				var a := PI * 0.25 + i * PI * 0.5
				_bolzen(k, Vector3(cos(a) * 0.196, sin(a) * 0.196, -0.2565), F, 0.011)
			k.pop()

	# Hintere Kuehlrippen mit freiem Luftspalt dazwischen.
	for i: int in range(11):
		var x := -0.360 + i * 0.072
		var laenge := 0.784 if i == 0 or i == 10 else 0.884
		_b(k, SCHWARZ, Vector3(x, 0.264, 0.295), Vector3(0.030, laenge, 0.155), 0.006)
	for s: float in [-1.0, 1.0]:
		_b(k, GUSS, Vector3(0, 0.260 + s * 0.382, 0.330), Vector3(0.774, 0.041, 0.087), 0.006)

	# Rohrkorb vor den Linsen. Die Querstaebe liegen vor dem Glas.
	for s: float in [-1.0, 1.0]:
		_rohr(k, SCHWARZ, PackedVector3Array([
			Vector3(s * 0.430, -0.226, -0.047),
			Vector3(s * 0.478, -0.225, -0.298),
			Vector3(s * 0.478, -0.185, -0.346),
			Vector3(s * 0.478, 0.751, -0.346),
			Vector3(s * 0.451, 0.804, -0.306),
			Vector3(s * 0.427, 0.762, -0.046)
		]), 0.027, 9)
	for y: float in [-0.189, 0.029, 0.260, 0.491, 0.709]:
		_c(k, EISEN, Vector3(0, y, -0.342), X, 0.014, 0.972, 8, 0.001)
	_c(k, SCHWARZ, Vector3(0, 0.260, -0.347), Y, 0.021, 0.925, 8, 0.002)
	_b(k, GELB, Vector3(0, 0.789, -0.158), Vector3(0.879, 0.069, 0.256), 0.014)

	# Obere Handhabe.
	_rohr(k, SCHWARZ, PackedVector3Array([
		Vector3(-0.239, 0.738, 0.067),
		Vector3(-0.239, 0.836, 0.067),
		Vector3(-0.192, 0.868, 0.067),
		Vector3(0.192, 0.868, 0.067),
		Vector3(0.239, 0.836, 0.067),
		Vector3(0.239, 0.738, 0.067)
	]), 0.026, 9)

	# Gepanzerte Leitung von der Basis in das hintere Vorschaltgeraet.
	_rohr(k, SCHWARZ, PackedVector3Array([
		Vector3(0, -0.725, 0.109),
		Vector3(0.096, -0.634, 0.162),
		Vector3(0.274, -0.508, 0.235),
		Vector3(0.312, -0.371, 0.251),
		Vector3(0.287, -0.184, 0.229)
	]), 0.031, 8)
	_schild(k, Vector3(0, -0.738, -0.181), 0.382, 0.129, "TKM", 0.083, SCHWARZ, GELB)
	_b(k, GELB, Vector3(0, -0.666, -0.178), Vector3(0.244, 0.032, 0.033), 0.004)


# ---------------------------------------------------------------------------
# HBS KS-12  Keilschieber mit Handrad und angekettetem Pruefschild
# ---------------------------------------------------------------------------

static func _ventil(k: MeshKit) -> void:
	N.anschluesse(k, "ventil")

	# Durchgehender geschlossener Rohrkoerper mit axialer Bohrung.
	_ring(k, BLAU, O, Z, 0.047, 0.108, 0.323, 20)

	# Zwei schwere Leitungsflansche mit je acht eingelassenen Bolzen.
	for s: float in [-1.0, 1.0]:
		_ring(k, GUSS, Z * (s * 0.126), Z, 0.049, 0.166, 0.071, 24)
		_ring(k, BLANK, Z * (s * 0.154), Z, 0.053, 0.169, 0.036, 24)
		_kranz(k, Z * (s * 0.172), Z * s, 0.145, 8, 0.013, PI / 8.0)
		_ring(k, DUNKELBLAU, Z * (s * 0.094), Z, 0.081, 0.127, 0.039, 20)

	# Keilkammer mit ausgepraegtem unterem Schiebersumpf.
	k.mat(BLAU, 0.48, 0.49)
	k.extrude(PackedVector2Array([
		Vector2(-0.126, 0.098),
		Vector2(-0.139, 0.056),
		Vector2(-0.135, -0.055),
		Vector2(-0.106, -0.139),
		Vector2(-0.071, -0.177),
		Vector2(0.071, -0.177),
		Vector2(0.106, -0.139),
		Vector2(0.135, -0.055),
		Vector2(0.139, 0.056),
		Vector2(0.126, 0.098)
	]), 0.170, 0.012)
	_b(k, DUNKELBLAU, Vector3(0, -0.162, 0), Vector3(0.171, 0.068, 0.152), 0.012)
	_c(k, GUSS, Vector3(0, -0.201, 0), Y, 0.055, 0.040, 10, 0.004)
	_c(k, BLANK, Vector3(0, -0.225, 0), Y, 0.033, 0.030, 6, 0.002)

	# Obere Deckelfuge und acht Deckelschrauben.
	_b(k, GUSS, Vector3(0, 0.089, 0), Vector3(0.303, 0.050, 0.191), 0.010)
	_b(k, SCHWARZ, Vector3(0, 0.110, 0), Vector3(0.288, 0.024, 0.177), 0.004)
	_b(k, BLAU, Vector3(0, 0.126, 0), Vector3(0.296, 0.038, 0.184), 0.007)
	for s: float in [-1.0, 1.0]:
		for x: float in [-0.119, -0.047, 0.047, 0.119]:
			_bolzen(k, Vector3(x, 0.145, s * 0.069), Y, 0.010)

	# Offenes Joch mit sichtbar gefuehrter Spindel.
	for s: float in [-1.0, 1.0]:
		_traeger(k, GUSS, Vector3(s * 0.104, 0.131, 0),
			Vector3(s * 0.077, 0.218, 0), 0.037, 0.054, 0.005)
		_b(k, BLAU, Vector3(s * 0.108, 0.131, 0), Vector3(0.062, 0.052, 0.093), 0.007)
	_b(k, GUSS, Vector3(0, 0.211, 0), Vector3(0.197, 0.038, 0.064), 0.007)
	_c(k, MESSING, Y * 0.158, Y, 0.039, 0.055, 12, 0.004)
	_c(k, BLANK, Y * 0.199, Y, 0.016, 0.137, 12, 0.0015)
	_c(k, MESSING, Y * 0.219, Y, 0.034, 0.041, 10, 0.003)

	# Grosses Handrad, dessen Rand ueber das Joch hinausragt.
	_rad(k, Y * 0.262, Y, 0.204)
	for i: int in range(8):
		k.push(Y * 0.262, Vector3(0, 22.5 + i * 45.0, 0))
		_b(k, ROT, X * 0.187, Vector3(0.043, 0.039, 0.034), 0.007)
		k.pop()

	# Seitliche Gussrippen und Herstellerplatte.
	for s: float in [-1.0, 1.0]:
		_traeger(k, BLAU, Vector3(s * 0.125, 0.073, 0),
			Vector3(s * 0.099, -0.133, 0), 0.047, 0.110, 0.006)
		_b(k, DUNKELBLAU, Vector3(s * 0.142, -0.016, 0), Vector3(0.040, 0.119, 0.124), 0.008)
		k.push(Vector3(s * 0.162, -0.016, 0), Vector3(0, -s * 90.0, 0))
		_schrift(k, O, "HBS", 0.038, CREME)
		k.pop()

	# Kettenauge am Deckel und kurze, verschweisste Kettenglieder.
	_b(k, EISEN, Vector3(-0.164, 0.088, -0.021), Vector3(0.064, 0.046, 0.052), 0.007)
	_ring(k, BLANK, Vector3(-0.192, 0.069, -0.021), Z, 0.012, 0.026, 0.022, 10)
	for i: int in range(6):
		var p := Vector3(-0.197 - i * 0.006, 0.041 - i * 0.035, -0.021)
		var d := Z if i % 2 == 0 else X
		k.push_dir(p, d)
		k.push(O, O, Vector3(1.0, 1.0, 1.34))
		_ring(k, BLANK, O, Y, 0.009, 0.020, 0.021, 10)
		k.pop()
		k.pop()

	# Das Pruefschild ist mit dem letzten Glied fest verbunden.
	k.push(Vector3(-0.228, -0.193, -0.021), Vector3(0, 0, -8.0))
	_b(k, GELB, O, Vector3(0.119, 0.126, 0.031), 0.009)
	_b(k, SCHWARZ, Vector3(0, -0.007, -0.013), Vector3(0.103, 0.087, 0.022), 0.004)
	_schrift(k, Vector3(0, 0.009, -0.024), "12", 0.031, GELB)
	_schrift(k, Vector3(0, -0.026, -0.024), "BAR", 0.021, CREME)
	_c(k, BLANK, Vector3(0, 0.046, -0.009), F, 0.012, 0.029, 8, 0.001)
	k.pop()

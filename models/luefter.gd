extends RefCounted
## Schachtluefter und Schiebeschleuse im Maschinenheck.
## +Y oben, -Z Einlaufseite, +Z Motorseite.

const STAHL := Color("5d7480")
const LACK := Color("a3a39a")
const ROST := Color("7a5038")
const GUMMI := Color("1d2225")
const BLANK := Color("aab0ac")
const GELB := Color("d9a92e")
const ORANGE := Color("ea7a26")
const GLAS := Color("738985")
const U := Vector3.UP
const F := Vector3.FORWARD
const Z := Vector3.BACK
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return ["lu_rahmen", "lu_rotor", "lu_schott", "lu_schottrahmen"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"lu_rahmen": _rahmen(k)
		"lu_rotor": _rotor(k)
		"lu_schott": _schott(k)
		"lu_schottrahmen": _schottrahmen(k)
	return k.recenter()


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase := 0.006) -> void:
	if c == GUMMI:
		k.mat(c, 0.02, 0.88)
	elif c == ROST:
		k.mat(c, 0.32, 0.86)
	elif c == BLANK:
		k.mat(c, 0.88, 0.32)
	else:
		k.mat(c, 0.48, 0.58)
	k.box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, h: float, n := 16, fase := 0.004) -> void:
	if c == GUMMI:
		k.mat(c, 0.02, 0.86)
	elif c == ROST:
		k.mat(c, 0.35, 0.85)
	elif c == BLANK:
		k.mat(c, 0.88, 0.3)
	else:
		k.mat(c, 0.5, 0.55)
	k.push_dir(p, axis).cyl(r, h, n, fase).pop()


## Durchgehender Sechskantkopf mit versenktem Schaft.
## p bezeichnet die Oberflaeche des tragenden Bauteils.
static func _bolzen(k: MeshKit, p: Vector3, axis: Vector3, r: float, c := BLANK) -> void:
	_c(k, c, p + axis * 0.003, axis, r, 0.032, 6, 0.003)


## Eingelassene Kabelkupplung. Der gelbe Kragen endet genau bei p.
static func _buchse(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_c(k, ROST, Vector3(0, -0.049, 0), U, 0.078, 0.062, 8, 0.005)
	_c(k, GUMMI, Vector3(0, -0.027, 0), U, 0.058, 0.038, 16, 0.003)
	k.mat(GELB, 0.38, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0.068, -0.037),
		Vector2(0.068, -0.005),
		Vector2(0.063, 0.0),
		Vector2(0.034, 0.0),
		Vector2(0.031, -0.004),
		Vector2(0.031, -0.037),
		Vector2(0.068, -0.037)
	]), 20)
	k.pop()


## Quadratischer Gussrahmen mit kreisrundem Schacht.
## Die polygonale Innenwand ist dem freien Kreis umbeschrieben.
static func _rahmen(k: MeshKit) -> void:
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	var n := 64
	for i: int in range(n):
		var d := Vector2.from_angle(TAU * float(i) / float(n))
		aussen.push_back(d * (1.16 / maxf(absf(d.x), absf(d.y))))
		innen.push_back(d * 1.119)
	k.mat(STAHL, 0.55, 0.64)
	k.frame(aussen, innen, 0.354)

	# Umgelegte Aussenholme. Der obere Holm ist an der Buchse geteilt.
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 1.17, 0, 0.004), Vector3(0.06, 2.32, 0.398), 0.009)
		_b(k, LACK, Vector3(s * 0.64, 1.17, -0.002), Vector3(1.12, 0.06, 0.39), 0.008)
	_b(k, ROST, Vector3(0, -1.17, 0.002), Vector3(2.4, 0.06, 0.386), 0.009)

	# Einlauftrichter, Laufwand und hintere Anschlusswulst in einem Profil.
	var frei := 1.08 / cos(PI / float(n))
	k.mat(LACK, 0.55, 0.52).push_dir(Vector3.ZERO, Z)
	k.lathe(PackedVector2Array([
		Vector2(1.145, -0.25),
		Vector2(1.155, -0.237),
		Vector2(1.155, -0.193),
		Vector2(1.139, -0.169),
		Vector2(1.139, 0.195),
		Vector2(1.125, 0.213),
		Vector2(frei, 0.213),
		Vector2(frei, -0.155),
		Vector2(1.091, -0.205),
		Vector2(1.111, -0.236),
		Vector2(1.115, -0.25),
		Vector2(1.145, -0.25)
	]), n, 32.0)
	k.pop()

	# Vier dreieckige Anschlussplatten mit abgefasten Aussenecken.
	var ecke := PackedVector2Array([
		Vector2(0.59, 1.175),
		Vector2(1.115, 1.175),
		Vector2(1.175, 1.115),
		Vector2(1.175, 0.59),
		Vector2(1.107, 0.59),
		Vector2(0.59, 1.107)
	])
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 90.0))
		k.mat(ROST if i == 2 else STAHL, 0.5, 0.68)
		k.push(Vector3(0, 0, -0.195)).extrude(ecke, 0.068, 0.008).pop()
		for q: Vector2 in [Vector2(1.077, 1.077), Vector2(0.761, 1.104), Vector2(1.104, 0.761)]:
			_bolzen(k, Vector3(q.x, q.y, -0.229), F, 0.031, ROST if i == 3 else BLANK)
		_b(k, ROST, Vector3(1.018, 1.018, 0.181), Vector3(0.235, 0.235, 0.044), 0.009)
		_bolzen(k, Vector3(1.018, 1.018, 0.203), Z, 0.038)
		k.pop()

	_b(k, STAHL, Vector3(0, 1.135, 0), Vector3(0.218, 0.056, 0.19), 0.008)
	_buchse(k, Vector3(0, 1.2, 0))

	# Geschweisster Dreistern auf der Austrittseite.
	# Die Stege beginnen erst hinter der Rotorebene.
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 120.0))
		_motorarm(k, i)
		k.pop()

	_motor(k)

	# Zuleitung am oberen Tragarm, mit zwei angegossenen Schellen.
	k.mat(GUMMI, 0.02, 0.85)
	k.tube(PackedVector3Array([
		Vector3(0.031, 1.132, 0.139),
		Vector3(0.043, 1.048, 0.183),
		Vector3(0.043, 0.91, 0.19),
		Vector3(0.046, 0.62, 0.188),
		Vector3(0.044, 0.36, 0.19),
		Vector3(0.052, 0.244, 0.191),
		Vector3(0.076, 0.159, 0.168)
	]), 0.019, 8)
	for y: float in [0.39, 0.87]:
		_b(k, ROST, Vector3(0.043, y, 0.181), Vector3(0.064, 0.043, 0.069), 0.005)


static func _motorarm(k: MeshKit, index: int) -> void:
	var steg := PackedVector2Array([
		Vector2(-0.094, 0.145),
		Vector2(0.094, 0.145),
		Vector2(0.065, 0.359),
		Vector2(0.054, 0.927),
		Vector2(0.105, 1.043),
		Vector2(0.105, 1.119),
		Vector2(-0.105, 1.119),
		Vector2(-0.105, 1.043),
		Vector2(-0.054, 0.927),
		Vector2(-0.065, 0.359)
	])
	k.mat(STAHL, 0.58, 0.61)
	k.push(Vector3(0, 0, 0.125)).extrude(steg, 0.103, 0.008).pop()
	_b(k, ROST if index == 1 else LACK, Vector3(-0.013, 0.635, 0.176), Vector3(0.049, 0.806, 0.045), 0.006)
	_b(k, ROST, Vector3(0, 1.082, 0.163), Vector3(0.252, 0.105, 0.082), 0.008)
	for s: float in [-1.0, 1.0]:
		_bolzen(k, Vector3(s * 0.084, 1.081, 0.204), Z, 0.023)


## Gussmotor mit vorderem Lagerschild, Kuehlrippen und hinterer Nabe.
## Alle Motorteile liegen zwischen z = 0.02 und z = 0.25.
static func _motor(k: MeshKit) -> void:
	_c(k, BLANK, Vector3(0, 0, 0.046), Z, 0.087, 0.052, 24, 0.005)
	_c(k, ROST, Vector3(0, 0, 0.076), Z, 0.214, 0.072, 28, 0.009)
	_c(k, STAHL, Vector3(0, 0, 0.146), Z, 0.182, 0.158, 28, 0.012)
	_c(k, LACK, Vector3(0, 0, 0.207), Z, 0.199, 0.054, 28, 0.008)
	_c(k, GUMMI, Vector3(0, 0, 0.223), Z, 0.108, 0.038, 20, 0.004)
	_c(k, BLANK, Vector3(0, 0, 0.23), Z, 0.073, 0.04, 12, 0.005)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 30.0))
		_b(k, ROST if i == 7 else STAHL, Vector3(0, 0.188, 0.149), Vector3(0.032, 0.053, 0.115), 0.004)
		k.pop()
	for i: int in range(6):
		var d := Vector2.from_angle(TAU * float(i) / 6.0 + PI / 6.0)
		_c(k, BLANK, Vector3(d.x * 0.149, d.y * 0.149, 0.232), Z, 0.017, 0.032, 6, 0.002)


# Rotor --------------------------------------------------------------------------

static func _rotor(k: MeshKit) -> void:
	# Die sechs Spitzen folgen demselben Laufkreis. Die Stuetzstellen
	# enthalten die vier Achsenrichtungen fuer das exakte Aussenmass.
	for i: int in range(6):
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 60.0))
		_blatt(k, i)
		k.pop()

	# Gegossene Nabe mit zwei Spannflanschen und Sechskantmutter.
	_c(k, STAHL, Vector3.ZERO, Z, 0.2, 0.142, 32, 0.01)
	_c(k, ROST, Vector3(0, 0, -0.063), Z, 0.18, 0.044, 28, 0.006)
	_c(k, LACK, Vector3(0, 0, 0.062), Z, 0.174, 0.05, 28, 0.006)
	_c(k, BLANK, Vector3(0, 0, -0.079), Z, 0.087, 0.042, 12, 0.005)
	_c(k, ROST, Vector3(0, 0, 0.078), Z, 0.094, 0.044, 6, 0.005)
	for i: int in range(6):
		var d := Vector2.from_angle(TAU * float(i) / 6.0 + PI / 12.0)
		_c(k, BLANK, Vector3(d.x * 0.136, d.y * 0.136, -0.081), Z, 0.019, 0.032, 6, 0.003)
		_c(k, BLANK, Vector3(d.x * 0.133, d.y * 0.133, 0.079), Z, 0.017, 0.034, 6, 0.003)


## Parametrische Mittelflaeche eines geschraenkten Schaufelblatts.
## t verlaeuft von der Blattwurzel zur Spitze, u quer zur Stroemung.
static func _blattpunkt(t: float, u: float, kaputt: bool) -> Vector3:
	var r := lerpf(0.164, 1.03, t)
	var schwung := t * t * (3.0 - 2.0 * t)
	var anfang := lerpf(-20.0, -5.0, schwung)
	var breite := lerpf(40.0, 35.0, t) + 4.0 * sin(PI * t)
	var winkel := deg_to_rad(anfang + u * breite)
	var steigung := lerpf(0.09, 0.041, t)
	var z := (u - 0.5) * steigung + 0.015 * sin(PI * u) * sin(PI * t)
	if kaputt:
		# Knick hinter der aufgenieteten Lasche. Die Spitze bleibt
		# innerhalb des Laufkreises und weicht zur Motorseite aus.
		var knick := maxf(0.0, (t - 0.7) / 0.3)
		winkel -= deg_to_rad(8.0) * knick * knick
		r -= 0.053 * knick * (0.35 + 0.65 * u)
		z += knick * (0.037 + 0.014 * u)
	return Vector3(cos(winkel) * r, sin(winkel) * r, z)


## Geschlossener Streifen mit getrennten Vorder-, Rueck- und Randflaechen.
## Die z-Dicke von 44 mm laesst auch an der steilen Wurzel genug Material.
static func _blatt(k: MeshKit, index: int) -> void:
	var kaputt := index == 2
	var nr := 10
	var nq := 7
	var reihe := nq + 1
	var lage := (nr + 1) * reihe
	var punkte := PackedVector3Array()
	var farben := PackedColorArray()
	var ind := PackedInt32Array()
	var grund := LACK if index == 4 else STAHL

	for s: float in [-1.0, 1.0]:
		for i: int in range(nr + 1):
			var t := float(i) / float(nr)
			for j: int in range(nq + 1):
				var u := float(j) / float(nq)
				var p := _blattpunkt(t, u, kaputt)
				p.z += s * 0.022
				punkte.push_back(p)
				var c := grund
				if j == 0:
					c = BLANK
				elif j == 1:
					c = grund.lerp(BLANK, 0.32)
				elif i <= 1:
					c = ROST
				elif kaputt and i >= 7 and j >= 4:
					c = ROST
				elif index == 5 and i >= 8 and j >= 5:
					c = grund.lerp(ROST, 0.75)
				farben.push_back(c)

	for i: int in range(nr):
		for j: int in range(nq):
			var a := i * reihe + j
			var b := a + reihe
			# -Z und +Z mit entgegengesetztem Umlaufsinn.
			ind.append_array([a, b, b + 1, a, b + 1, a + 1])
			ind.append_array([a + lage, a + 1 + lage, b + 1 + lage,
				a + lage, b + 1 + lage, b + lage])

	# Geschlossener Rand im positiven Umlaufsinn der XY-Kontur.
	var rand := PackedInt32Array()
	for i: int in range(nr + 1):
		rand.push_back(i * reihe)
	for j: int in range(1, nq + 1):
		rand.push_back(nr * reihe + j)
	for i: int in range(nr - 1, -1, -1):
		rand.push_back(i * reihe + nq)
	for j: int in range(nq - 1, 0, -1):
		rand.push_back(j)
	for i: int in range(rand.size()):
		var a := rand[i]
		var b := rand[(i + 1) % rand.size()]
		ind.append_array([a, a + lage, b + lage, a, b + lage, b])

	k.mat(grund, 0.68, 0.48)
	k.raw(punkte, ind, 35.0, farben)

	if kaputt:
		_flicken(k)


## Der Flicken folgt der Blattwoelbung und ueberbrueckt den Knick.
## Seine Unterseite greift 12 mm in das Blatt ein.
static func _flicken(k: MeshKit) -> void:
	var punkte := PackedVector3Array()
	var ind := PackedInt32Array()
	var nr := 4
	var nq := 4
	var reihe := nq + 1
	var lage := (nr + 1) * reihe
	for dz: float in [-0.044, -0.01]:
		for i: int in range(nr + 1):
			var t := 0.565 + 0.235 * float(i) / float(nr)
			for j: int in range(nq + 1):
				var u := 0.235 + 0.58 * float(j) / float(nq)
				var p := _blattpunkt(t, u, true)
				p.z += dz
				punkte.push_back(p)
	for i: int in range(nr):
		for j: int in range(nq):
			var a := i * reihe + j
			var b := a + reihe
			ind.append_array([a, b, b + 1, a, b + 1, a + 1])
			ind.append_array([a + lage, a + 1 + lage, b + 1 + lage,
				a + lage, b + 1 + lage, b + lage])
	var rand := PackedInt32Array()
	for i: int in range(nr + 1):
		rand.push_back(i * reihe)
	for j: int in range(1, nq + 1):
		rand.push_back(nr * reihe + j)
	for i: int in range(nr - 1, -1, -1):
		rand.push_back(i * reihe + nq)
	for j: int in range(nq - 1, 0, -1):
		rand.push_back(j)
	for i: int in range(rand.size()):
		var a := rand[i]
		var b := rand[(i + 1) % rand.size()]
		ind.append_array([a, a + lage, b + lage, a, b + lage, b])
	k.mat(ROST, 0.45, 0.78)
	k.raw(punkte, ind, 32.0)
	for t: float in [0.6, 0.69, 0.765]:
		for u: float in [0.32, 0.73]:
			var p := _blattpunkt(t, u, true)
			_c(k, BLANK, p + F * 0.038, Z, 0.016, 0.034, 8, 0.003)


# Schiebeschleuse ----------------------------------------------------------------

## Verschobene Fensterkontur fuer die durchbrochene Tuerplatte.
static func _fensterkontur(w: float, h: float, r: float) -> PackedVector2Array:
	var p := MeshKit.round_rect(w, h, r, 5)
	for i: int in range(p.size()):
		p[i] += Vector2(-0.028, 0.475)
	return p


static func _schott(k: MeshKit) -> void:
	# Durchgehende, 68 mm starke Panzerplatte mit echter Fensteroeffnung.
	var aussen := MeshKit.round_rect(0.826, 2.0, 0.034, 5)
	for i: int in range(aussen.size()):
		aussen[i] += Vector2(-0.017, 0)
	k.mat(STAHL, 0.52, 0.62)
	k.frame(aussen, _fensterkontur(0.364, 0.257, 0.066), 0.068)

	# Schliesskante mit Gummiprofil und durchgehendem Warnstreifen.
	_b(k, GUMMI, Vector3(0.405, 0, 0.001), Vector3(0.05, 1.984, 0.096), 0.009)
	_b(k, ORANGE, Vector3(0.352, 0, -0.035), Vector3(0.061, 1.946, 0.039), 0.005)
	_b(k, ORANGE, Vector3(0.351, 0, 0.034), Vector3(0.059, 1.948, 0.04), 0.005)
	for i: int in range(9):
		var y := -0.846 + float(i) * 0.211
		k.push(Vector3(0.352, y, -0.04), Vector3(0, 0, -25))
		_b(k, GUMMI, Vector3.ZERO, Vector3(0.053, 0.088, 0.04), 0.003)
		k.pop()

	# Seitlicher Zugholm und verstaerkte Enden.
	_b(k, ROST, Vector3(-0.387, -0.003, -0.028), Vector3(0.072, 1.915, 0.052), 0.007)
	_b(k, LACK, Vector3(-0.387, 0.004, 0.029), Vector3(0.07, 1.91, 0.049), 0.006)
	for s: float in [-1.0, 1.0]:
		_b(k, LACK, Vector3(-0.026, s * 0.943, -0.032), Vector3(0.738, 0.093, 0.05), 0.007)
		_b(k, ROST, Vector3(-0.025, s * 0.944, 0.031), Vector3(0.739, 0.091, 0.05), 0.007)

	# Gepresste Quersteifen mit schraeg auslaufenden Enden.
	for y: float in [-0.776, -0.577, 0.11, 0.79]:
		_schottrippe(k, y, -1.0, LACK if y > 0.0 else STAHL)
	for y: float in [-0.791, -0.48, -0.17, 0.135, 0.787]:
		_schottrippe(k, y, 1.0, ROST if y == -0.48 else STAHL)

	# Fensterdichtung, Glas und verschraubte Halterahmen.
	k.mat(GUMMI, 0.01, 0.9)
	k.frame(_fensterkontur(0.408, 0.301, 0.078),
		_fensterkontur(0.291, 0.184, 0.047), 0.086)
	k.mat(GLAS, 0.12, 0.38)
	k.push(Vector3(-0.028, 0.475, 0))
	k.extrude(MeshKit.round_rect(0.324, 0.217, 0.054, 5), 0.046, 0.006)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.mat(LACK if s < 0.0 else ROST, 0.5, 0.64)
		k.push(Vector3(0, 0, s * 0.037))
		k.frame(_fensterkontur(0.477, 0.369, 0.091),
			_fensterkontur(0.319, 0.212, 0.055), 0.036)
		k.pop()
		for x: float in [-0.215, 0.159]:
			for y: float in [0.354, 0.596]:
				_c(k, BLANK, Vector3(x, y, s * 0.044), Z, 0.014, 0.032, 6, 0.002)
		for y: float in [0.323, 0.627]:
			_c(k, ROST if s < 0.0 else BLANK, Vector3(-0.028, y, s * 0.044), Z, 0.014, 0.032, 6, 0.002)

	# Nummer als eingesetztes, geschlossenes Gusszeichen.
	_nummer_zwei(k)

	# Lauf- und Verriegelungspunkte am Zugholm.
	for y: float in [-0.845, -0.39, 0.025, 0.719, 0.861]:
		_c(k, BLANK, Vector3(-0.386, y, -0.043), Z, 0.018, 0.034, 6, 0.003)
		_c(k, ROST, Vector3(-0.386, y, 0.042), Z, 0.018, 0.034, 6, 0.003)

	# Rueckseitige diagonale Aussteifung des unteren Feldes.
	k.push(Vector3(-0.02, -0.475, 0.031), Vector3(0, 0, -30))
	_b(k, LACK, Vector3.ZERO, Vector3(0.075, 0.899, 0.046), 0.006)
	k.pop()


static func _schottrippe(k: MeshKit, y: float, seite: float, c: Color) -> void:
	var p := PackedVector2Array([
		Vector2(-0.366, -0.022),
		Vector2(-0.316, -0.047),
		Vector2(0.254, -0.047),
		Vector2(0.311, -0.023),
		Vector2(0.311, 0.023),
		Vector2(0.254, 0.047),
		Vector2(-0.316, 0.047),
		Vector2(-0.366, 0.022)
	])
	k.mat(c, 0.5, 0.61)
	k.push(Vector3(0, y, seite * 0.033))
	k.extrude(p, 0.044, 0.006)
	k.pop()
	for x: float in [-0.292, 0.238]:
		_c(k, BLANK, Vector3(x, y, seite * 0.044), Z, 0.015, 0.032, 6, 0.002)


## Von -Z lesbare Blockziffer mit angeschnittenen Ecken.
static func _nummer_zwei(k: MeshKit) -> void:
	var p := PackedVector2Array([
		Vector2(-0.132, 0.125),
		Vector2(-0.091, 0.172),
		Vector2(0.086, 0.172),
		Vector2(0.132, 0.126),
		Vector2(0.132, 0.025),
		Vector2(0.096, -0.014),
		Vector2(-0.066, -0.087),
		Vector2(-0.066, -0.111),
		Vector2(0.132, -0.111),
		Vector2(0.132, -0.172),
		Vector2(-0.132, -0.172),
		Vector2(-0.132, -0.056),
		Vector2(-0.096, -0.022),
		Vector2(0.066, 0.051),
		Vector2(0.066, 0.101),
		Vector2(0.055, 0.111),
		Vector2(-0.055, 0.111),
		Vector2(-0.066, 0.1),
		Vector2(-0.066, 0.063),
		Vector2(-0.132, 0.063)
	])
	k.mat(LACK, 0.32, 0.63)
	k.push(Vector3(-0.024, -0.224, -0.035), Vector3(0, 180, 0))
	k.extrude(p, 0.039, 0.003)
	k.pop()


# Schottrahmen -------------------------------------------------------------------

static func _schottrahmen(k: MeshKit) -> void:
	# Laibung. Die einander zugewandten Flaechen liegen exakt
	# bei x = +/-0.85 und y = +/-1.0.
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.95, 0, 0.004), Vector3(0.2, 2.224, 0.224), 0.009)

	_b(k, STAHL, Vector3(0, -1.075, 0), Vector3(2.074, 0.15, 0.244), 0.009)
	_b(k, STAHL, Vector3(0, 1.053, 0.004), Vector3(2.074, 0.106, 0.231), 0.007)

	# Seitliche Fuehrungswangen mit sichtbarem Gleitstahl.
	for s: float in [-1.0, 1.0]:
		_fuehrung(k, s)

	# Eingelassene Schwelle und erneuerte Laufleisten.
	_b(k, ROST, Vector3(0, -1.092, -0.113), Vector3(1.804, 0.093, 0.063), 0.006)
	_b(k, BLANK, Vector3(0, -1.03, -0.117), Vector3(1.774, 0.052, 0.059), 0.004)
	_b(k, LACK, Vector3(0, -1.062, 0.119), Vector3(1.809, 0.091, 0.059), 0.006)
	for x: float in [-0.76, -0.46, -0.16, 0.16, 0.46, 0.76]:
		_c(k, BLANK, Vector3(x, -1.098, -0.133), Z, 0.018, 0.034, 6, 0.003)

	# Obere Laufkatze. Der Spalt zwischen den Schienen bleibt sichtbar.
	_b(k, ROST, Vector3(-0.043, 1.074, -0.103), Vector3(1.94, 0.103, 0.072), 0.006)
	_b(k, BLANK, Vector3(-0.046, 1.024, -0.12), Vector3(1.924, 0.044, 0.06), 0.004)
	_b(k, LACK, Vector3(-0.039, 1.101, 0.115), Vector3(1.931, 0.071, 0.061), 0.006)
	_b(k, GUMMI, Vector3(-0.234, 1.066, -0.126), Vector3(1.228, 0.034, 0.039), 0.004)

	# Deckholm mit ausgespartem Platz fuer die Kabelkupplung.
	_b(k, LACK, Vector3(-0.264, 1.119, 0.003), Vector3(1.532, 0.062, 0.219), 0.006)
	_b(k, ROST, Vector3(0.864, 1.119, 0.002), Vector3(0.332, 0.062, 0.218), 0.006)

	# Getriebekasten mit Flansch und zugseitigem Deckel.
	_antrieb(k)
	_buchse(k, Vector3(0.6, 1.15, 0))

	# Lagerboecke der Schiene und Anschlagpuffer.
	for x: float in [-0.791, -0.355, 0.086]:
		_b(k, LACK, Vector3(x, 1.078, -0.11), Vector3(0.098, 0.119, 0.062), 0.007)
		_c(k, BLANK, Vector3(x, 1.08, -0.132), Z, 0.025, 0.036, 8, 0.003)
	_b(k, GUMMI, Vector3(-0.912, 1.065, -0.112), Vector3(0.103, 0.105, 0.069), 0.009)


static func _fuehrung(k: MeshKit, s: float) -> void:
	# Die aeussere Deckleiste fasst die innere Gleitbahn ein.
	_b(k, ROST, Vector3(s * 0.997, -0.007, -0.111), Vector3(0.086, 2.122, 0.063), 0.006)
	_b(k, BLANK, Vector3(s * 0.884, 0, -0.105), Vector3(0.06, 1.959, 0.061), 0.005)
	_b(k, GUMMI, Vector3(s * 0.928, -0.008, -0.108), Vector3(0.044, 1.925, 0.046), 0.005)
	_b(k, LACK, Vector3(s * 0.902, 0.002, 0.111), Vector3(0.093, 2.053, 0.063), 0.007)
	_b(k, ROST, Vector3(s * 1.002, 0.003, 0.112), Vector3(0.078, 2.106, 0.061), 0.005)

	# In die Wange eingelassene Fuehrungsschuhe.
	for y: float in [-0.827, -0.321, 0.287, 0.811]:
		_b(k, STAHL if y > 0.0 else ROST, Vector3(s * 0.95, y, -0.118), Vector3(0.161, 0.146, 0.064), 0.008)
		_c(k, BLANK, Vector3(s * 0.967, y, -0.132), Z, 0.029, 0.036, 12, 0.004)
		_c(k, GUMMI, Vector3(s * 0.967, y, -0.134), Z, 0.014, 0.031, 6, 0.002)
		_b(k, STAHL, Vector3(s * 0.952, y + 0.012, 0.116), Vector3(0.164, 0.118, 0.068), 0.006)
		for dy: float in [-0.029, 0.029]:
			_c(k, BLANK, Vector3(s * 0.983, y + 0.012 + dy, 0.132), Z, 0.015, 0.035, 6, 0.002)

	# Verschraubungen und Warnmarken an den Engstellen.
	for y: float in [-0.981, -0.603, -0.055, 0.566, 0.973]:
		_c(k, BLANK, Vector3(s * 0.996, y, -0.132), Z, 0.017, 0.035, 6, 0.002)
	for y: float in [-0.703, 0.683]:
		_b(k, ORANGE, Vector3(s * 0.883, y, -0.125), Vector3(0.056, 0.108, 0.044), 0.004)


static func _antrieb(k: MeshKit) -> void:
	# Flaches Winkelgetriebe mit abgesetztem Anschlussdom.
	_b(k, STAHL, Vector3(0.589, 1.066, -0.006), Vector3(0.546, 0.129, 0.247), 0.011)
	_b(k, ROST, Vector3(0.599, 1.076, 0), Vector3(0.217, 0.068, 0.187), 0.007)
	_b(k, LACK, Vector3(0.587, 1.071, -0.117), Vector3(0.501, 0.125, 0.064), 0.009)
	_b(k, ROST, Vector3(0.586, 1.073, 0.119), Vector3(0.497, 0.119, 0.062), 0.008)
	_c(k, STAHL, Vector3(0.429, 1.07, -0.127), Z, 0.057, 0.044, 20, 0.004)
	_c(k, BLANK, Vector3(0.429, 1.07, -0.132), Z, 0.029, 0.036, 8, 0.003)

	for i: int in range(5):
		var x := 0.525 + float(i) * 0.047
		_b(k, STAHL, Vector3(x, 1.071, -0.131), Vector3(0.032, 0.075, 0.038), 0.004)
	for x: float in [0.365, 0.804]:
		for y: float in [1.035, 1.106]:
			_c(k, BLANK, Vector3(x, y, -0.133), Z, 0.012, 0.034, 6, 0.002)
			_c(k, BLANK, Vector3(x, y, 0.132), Z, 0.012, 0.035, 6, 0.002)

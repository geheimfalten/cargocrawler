extends RefCounted

## Anbauten der Anselm Frey. Montage hinten (+Z), Sichtseite vorne (-Z).

const HELL := Color("a3a39a")
const DUNKEL := Color("4a5054")
const ORANGE := Color("c8743a")
const GELB := Color("d9b44a")
const STAHL := Color("777e80")
const KANTE := Color("bcc0b9")
const FUGE := Color("242a2e")
const GUMMI := Color("303639")
const GLAS := Color("182b34")
const WARM := Color("ffd092")
const LICHT := Color("d9f3ff")
const ROT := Color("ff513a")


static func ids() -> PackedStringArray:
	return [
		"bruecke", "bugplatte", "kantenpanzer", "radiator", "rohrfeld",
		"lukenfeld", "sensorturm", "triebwerksring", "dockingkragen",
		"namensschild"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"bruecke": _bruecke(k)
		"bugplatte": _bugplatte(k)
		"kantenpanzer": _kantenpanzer(k)
		"radiator": _radiator(k)
		"rohrfeld": _rohrfeld(k)
		"lukenfeld": _lukenfeld(k)
		"sensorturm": _sensorturm(k)
		"triebwerksring": _triebwerksring(k)
		"dockingkragen": _dockingkragen(k)
		"namensschild": _namensschild(k)
	return k.recenter()


# Gemeinsame Beschlaege

static func _blech(k: MeshKit, farbe: Color, pos: Vector3, mass: Vector3, fase: float) -> void:
	k.mat(farbe, 0.53, 0.59).box(mass, fase, pos)


static func _zylinder(k: MeshKit, farbe: Color, pos: Vector3, richtung: Vector3, radius: float, laenge: float, seiten: int, fase: float) -> void:
	k.mat(farbe, 0.69, 0.43)
	k.push_dir(pos, richtung).cyl(radius, laenge, seiten, fase).pop()


static func _leitung(k: MeshKit, farbe: Color, punkte: PackedVector3Array, radius: float, seiten: int = 8) -> void:
	k.mat(farbe, 0.67, 0.47).tube(punkte, radius, seiten)


static func _bolzen(k: MeshKit, pos: Vector3, radius: float) -> void:
	k.mat(STAHL, 0.82, 0.36).bolt(pos, Vector3.FORWARD, radius)


static func _aufdruck(k: MeshKit, beschriftung: String, pos: Vector3, hoehe: float, farbe: Color) -> void:
	k.mat(farbe, 0.08, 0.73)
	k.push(pos, Vector3(0, 180, 0)).label(beschriftung, hoehe).pop()


static func _warnband(k: MeshKit, pos: Vector3, breite: float, hoehe: float, anzahl: int) -> void:
	_blech(k, FUGE, pos, Vector3(breite, hoehe, 0.025), 0.008)
	var schritt := breite / float(anzahl)
	var versatz := minf(hoehe * 0.53, schritt * 0.42)
	var streifen := PackedVector2Array([
		Vector2(0, -hoehe * 0.45),
		Vector2(schritt * 0.48, -hoehe * 0.45),
		Vector2(schritt * 0.48 + versatz, hoehe * 0.45),
		Vector2(versatz, hoehe * 0.45)
	])
	k.mat(GELB, 0.19, 0.65)
	for i: int in range(anzahl):
		var x := -breite * 0.5 + schritt * (float(i) + 0.04)
		k.push(pos + Vector3(x, 0, -0.016)).extrude(streifen, 0.012, 0.002).pop()


static func _scheinwerfer(k: MeshKit, pos: Vector3, radius: float) -> void:
	k.push_dir(pos, Vector3.FORWARD)
	k.mat(DUNKEL, 0.68, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -radius * 0.42),
		Vector2(radius * 0.91, -radius * 0.42),
		Vector2(radius, -radius * 0.28),
		Vector2(radius, radius * 0.23),
		Vector2(radius * 0.88, radius * 0.36),
		Vector2(radius * 0.72, radius * 0.36),
		Vector2(radius * 0.66, radius * 0.22),
		Vector2(0, radius * 0.22)
	]), 16, 25.0)
	k.mat(LICHT, 0.09, 0.17, 0.93)
	k.push(Vector3(0, radius * 0.235, 0))
	k.ellipsoid(Vector3(radius * 0.68, radius * 0.095, radius * 0.68), 16, 5)
	k.pop()
	k.pop()


static func _antenne(k: MeshKit, pos: Vector3, hoehe: float, radius: float) -> void:
	k.push(pos)
	k.mat(DUNKEL, 0.72, 0.42)
	k.push(Vector3(0, hoehe * 0.115, 0))
	k.cyl(radius * 2.2, hoehe * 0.23, 10, radius * 0.28, radius * 1.45)
	k.pop()
	k.mat(STAHL, 0.83, 0.34)
	k.push(Vector3(0, hoehe * 0.575, 0))
	k.cyl(radius, hoehe * 0.85, 8, radius * 0.12, radius * 0.42)
	k.pop()
	_zylinder(k, ORANGE, Vector3(0, hoehe * 0.31, 0), Vector3.UP, radius * 1.28, radius * 1.7, 8, 0.008)
	k.pop()


# Bruecke

static func _fensterreihe(k: MeshKit, pos: Vector3, winkel: float, breite: float, anzahl: int, gruppe: int) -> void:
	k.push(pos, Vector3(0, winkel, 0))
	var teilung := breite / float(anzahl)
	_blech(k, FUGE, Vector3.ZERO, Vector3(breite, 1.09, 0.115), 0.045)
	for i: int in range(anzahl):
		var x := (float(i) - float(anzahl - 1) * 0.5) * teilung
		var beleuchtet := (i + gruppe * 3) % 7 == 2 or (gruppe == 0 and i == 6)
		var farbe := WARM if beleuchtet else GLAS
		var emission := 0.66 if beleuchtet else 0.025
		k.mat(farbe, 0.23, 0.19, emission)
		k.box(Vector3(teilung - 0.115, 0.85, 0.065), 0.028, Vector3(x, 0, -0.075))
		if i < anzahl - 1:
			_blech(k, STAHL, Vector3(x + teilung * 0.5, 0, -0.085), Vector3(0.085, 1.025, 0.105), 0.021)
	_blech(k, HELL, Vector3(0, 0.565, -0.045), Vector3(breite, 0.12, 0.27), 0.044)
	_blech(k, DUNKEL, Vector3(0, -0.56, -0.03), Vector3(breite, 0.105, 0.22), 0.037)
	k.pop()


static func _bruecke(k: MeshKit) -> void:
	# Die Grundrisse liegen in XZ. Die abgeschraegten Ecken tragen eigene Fenster.
	var rumpf := PackedVector2Array([
		Vector2(-5.65, 2.17), Vector2(5.65, 2.17),
		Vector2(5.65, -0.88), Vector2(4.37, -2.16),
		Vector2(-4.37, -2.16), Vector2(-5.65, -0.88)
	])
	var dach := PackedVector2Array([
		Vector2(-6, 2.5), Vector2(6, 2.5),
		Vector2(6, -0.94), Vector2(4.44, -2.5),
		Vector2(-4.44, -2.5), Vector2(-6, -0.94)
	])
	var sockel := PackedVector2Array([
		Vector2(-5.85, 2.48), Vector2(5.85, 2.48),
		Vector2(5.85, -0.81), Vector2(4.40, -2.26),
		Vector2(-4.40, -2.26), Vector2(-5.85, -0.81)
	])
	k.mat(DUNKEL, 0.61, 0.55)
	k.push(Vector3(0, -2.18, 0), Vector3(90, 0, 0)).extrude(sockel, 0.64, 0.15).pop()
	k.mat(HELL, 0.47, 0.62)
	k.push(Vector3(0, -1.35, 0), Vector3(90, 0, 0)).extrude(rumpf, 1.43, 0.22).pop()
	k.mat(GUMMI, 0.44, 0.49)
	k.push(Vector3(0, -0.05, 0), Vector3(90, 0, 0)).extrude(rumpf, 1.35, 0.095).pop()
	k.mat(HELL, 0.49, 0.61)
	k.push(Vector3(0, 0.77, 0), Vector3(90, 0, 0)).extrude(dach, 0.46, 0.11).pop()

	_fensterreihe(k, Vector3(0, -0.04, -2.16), 0, 8.70, 9, 0)
	for s: float in [-1.0, 1.0]:
		_fensterreihe(k, Vector3(s * 5.01, -0.04, -1.52), -s * 45.0, 1.76, 2, 1 if s < 0 else 2)
		_fensterreihe(k, Vector3(s * 5.65, -0.04, 0.63), -s * 90.0, 2.97, 3, 3 if s < 0 else 4)
		_blech(k, ORANGE, Vector3(s * 5.70, -1.32, 0.65), Vector3(0.15, 0.33, 2.61), 0.055)
		_blech(k, DUNKEL, Vector3(s * 4.77, 1.075, 0.64), Vector3(1.43, 0.23, 2.43), 0.085)
		for j: int in range(5):
			_blech(k, STAHL, Vector3(s * 4.77, 1.21, -0.17 + j * 0.41), Vector3(1.18, 0.10, 0.21), 0.035)

	for i: int in range(5):
		var x := (i - 2) * 1.70
		_blech(k, HELL, Vector3(x, -1.35, -2.183), Vector3(1.62, 1.005, 0.16), 0.075)
		_blech(k, DUNKEL, Vector3(x, -1.72, -2.275), Vector3(1.36, 0.083, 0.045), 0.016)
		_bolzen(k, Vector3(x - 0.61, -1.055, -2.263), 0.054)
		_bolzen(k, Vector3(x + 0.61, -1.055, -2.263), 0.054)

	_blech(k, ORANGE, Vector3(0, -1.37, -2.28), Vector3(2.07, 0.43, 0.065), 0.026)
	_aufdruck(k, "AF-80", Vector3(0, -1.37, -2.319), 0.29, FUGE)
	_blech(k, DUNKEL, Vector3(-1.32, 1.12, 0.51), Vector3(3.21, 0.33, 1.55), 0.12)
	_blech(k, HELL, Vector3(-1.32, 1.35, 0.51), Vector3(2.65, 0.24, 1.19), 0.085)
	_antenne(k, Vector3(-1.91, 1.44, 0.52), 1.06, 0.061)
	_antenne(k, Vector3(-0.77, 1.44, 0.52), 0.72, 0.047)
	_antenne(k, Vector3(3.31, 0.98, 1.34), 1.13, 0.059)
	_zylinder(k, DUNKEL, Vector3(1.87, 1.13, -0.50), Vector3.UP, 0.50, 0.29, 16, 0.06)
	k.mat(HELL, 0.34, 0.62)
	k.push(Vector3(1.87, 1.29, -0.50)).ellipsoid(Vector3(0.455, 0.42, 0.455), 16, 7).pop()


# Bugpanzerung

static func _bugplatte(k: MeshKit) -> void:
	var keil := PackedVector2Array([
		Vector2(-7, 1.98), Vector2(7, 1.98), # 2 cm hinter der Rueckplatte
		Vector2(7, 1.01), Vector2(6.51, 0.48),
		Vector2(1.12, -1.62), Vector2(-1.12, -1.62),
		Vector2(-6.51, 0.48), Vector2(-7, 1.01)
	])
	k.mat(DUNKEL, 0.73, 0.59)
	k.push(Vector3.ZERO, Vector3(90, 0, 0)).extrude(keil, 8.58, 0.27).pop()
	_blech(k, STAHL, Vector3(0, 0, 1.64), Vector3(13.71, 9, 0.72), 0.24)

	# Separat verschraubte Panzersegmente auf beiden schraegen Wangen.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.815, 0, -0.57), Vector3(0, -s * 21.284, 0))
		for j: int in range(3):
			var y := (j - 1) * 2.79
			_blech(k, HELL, Vector3(0, y, -0.065), Vector3(5.66, 2.70, 0.35), 0.145)
			_blech(k, STAHL, Vector3(s * 2.35, y, -0.245), Vector3(0.44, 2.39, 0.18), 0.075)
			for t: float in [-1.0, 1.0]:
				_bolzen(k, Vector3(s * 2.35, y + t * 0.86, -0.335), 0.099)
				_bolzen(k, Vector3(-s * 2.43, y + t * 0.96, -0.24), 0.073)
		_blech(k, ORANGE, Vector3(0, -1.40, -0.256), Vector3(5.31, 0.29, 0.095), 0.037)
		_blech(k, FUGE, Vector3(s * 0.39, 1.89, -0.265), Vector3(2.80, 1.15, 0.19), 0.09)
		for i: int in range(2):
			_scheinwerfer(k, Vector3(s * 0.39 + (i - 0.5) * 1.16, 1.89, -0.40), 0.45)
		_blech(k, DUNKEL, Vector3(s * 0.39, 2.49, -0.41), Vector3(3.01, 0.17, 0.45), 0.067)
		_blech(k, DUNKEL, Vector3(-s * 0.30, -2.87, -0.256), Vector3(3.13, 1.03, 0.10), 0.044)
		for i: int in range(6):
			_blech(k, STAHL, Vector3(-s * 0.30 + (i - 2.5) * 0.46, -2.87, -0.338), Vector3(0.22, 0.83, 0.15), 0.053)
		k.pop()

	# Durchgehender Rammbalken mit austauschbaren Stirnbacken.
	_blech(k, FUGE, Vector3(0, 0, -1.525), Vector3(2.30, 8.84, 0.58), 0.205)
	for i: int in range(4):
		var y := (i - 1.5) * 2.18
		_blech(k, STAHL, Vector3(0, y, -1.73), Vector3(1.87, 2.09, 0.54), 0.19)
		_blech(k, DUNKEL, Vector3(0, y, -1.952), Vector3(0.62, 1.74, 0.12), 0.052)
	for s: float in [-1.0, 1.0]:
		_blech(k, ORANGE, Vector3(s * 1.025, 0, -1.735), Vector3(0.18, 8.22, 0.22), 0.072)
	_warnband(k, Vector3(0, 3.22, -2.012), 1.34, 0.35, 5)


# Kantenschutz

static func _kantenpanzer(k: MeshKit) -> void:
	# Lokales X entspricht -Z, lokales Y bleibt vertikal.
	# Beide freien Schenkelenden liegen an den Montageebenen.
	var kern := PackedVector2Array([
		Vector2(-0.60, 0.24), Vector2(0.12, 0.24),
		Vector2(0.24, 0.12), Vector2(0.24, -0.60),
		Vector2(0.49, -0.60), Vector2(0.49, 0.12),
		Vector2(0.12, 0.49), Vector2(-0.60, 0.49)
	])
	var schale := PackedVector2Array([
		Vector2(-0.58, 0.38), Vector2(0.105, 0.38),
		Vector2(0.38, 0.105), Vector2(0.38, -0.58),
		Vector2(0.60, -0.58), Vector2(0.60, 0.15),
		Vector2(0.15, 0.60), Vector2(-0.58, 0.60)
	])
	k.mat(DUNKEL, 0.72, 0.54)
	k.push(Vector3.ZERO, Vector3(0, 90, 0)).extrude(kern, 6, 0.063).pop()
	for i: int in range(5):
		var x := (i - 2) * 1.19
		k.mat(ORANGE if i == 1 else HELL, 0.55, 0.59)
		k.push(Vector3(x, 0, 0), Vector3(0, 90, 0)).extrude(schale, 1.145, 0.057).pop()

		_blech(k, DUNKEL, Vector3(x, -0.245, -0.594), Vector3(0.82, 0.20, 0.035), 0.013)
		_blech(k, DUNKEL, Vector3(x, 0.594, 0.245), Vector3(0.82, 0.035, 0.20), 0.013)
		for s: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(x + s * 0.30, -0.245, -0.612), 0.042)
			k.mat(STAHL, 0.84, 0.35)
			k.bolt(Vector3(x + s * 0.30, 0.612, 0.245), Vector3.UP, 0.042)

		# Aufgesetzte Verschleissleiste auf der 45-Grad-Flaeche.
		k.push(Vector3(x, 0.378, -0.378), Vector3(45, 0, 0))
		_blech(k, STAHL, Vector3(0, 0, -0.013), Vector3(0.97, 0.43, 0.076), 0.032)
		if i == 0 or i == 4:
			_warnband(k, Vector3(0, 0, -0.052), 0.83, 0.23, 4)
		else:
			_blech(k, FUGE, Vector3(0, 0, -0.053), Vector3(0.61, 0.068, 0.020), 0.008)
		k.pop()


# Kuehlfluegel

static func _radiator(k: MeshKit) -> void:
	_blech(k, FUGE, Vector3(0, 0, 0.175), Vector3(4.68, 8.77, 0.15), 0.065)
	for s: float in [-1.0, 1.0]:
		_blech(k, DUNKEL, Vector3(s * 2.27, 0, 0.045), Vector3(0.46, 9, 0.405), 0.089)
		_blech(k, HELL, Vector3(0, s * 4.307, 0.025), Vector3(4.91, 0.386, 0.413), 0.091)
		_zylinder(k, STAHL, Vector3(s * 2.137, 0, -0.107), Vector3.UP, 0.135, 8.55, 12, 0.025)
		for j: int in range(5):
			var y := (j - 2) * 1.93
			_zylinder(k, ORANGE if j == 3 else DUNKEL, Vector3(s * 2.137, y, -0.107), Vector3.UP, 0.161, 0.17, 10, 0.019)
			_blech(k, HELL, Vector3(s * 2.356, y, -0.145), Vector3(0.245, 0.225, 0.142), 0.04)
		for y: float in [-4.30, 4.30]:
			_bolzen(k, Vector3(s * 2.30, y, -0.182), 0.065)

	# Querverteiler und abgesetzte Kassetten mit geneigten Lamellen.
	for i: int in range(4):
		var mitte := (i - 1.5) * 2.02
		_blech(k, GUMMI, Vector3(0, mitte, 0.055), Vector3(3.99, 1.93, 0.12), 0.047)
		for j: int in range(9):
			var y := mitte + (j - 4) * 0.203
			var farbe := STAHL if j == 0 or j == 8 else DUNKEL
			k.push(Vector3(0, y, -0.061), Vector3(-22, 0, 0))
			_blech(k, farbe, Vector3.ZERO, Vector3(4.015, 0.072, 0.302), 0.024)
			k.pop()
		for s: float in [-1.0, 1.0]:
			_blech(k, STAHL, Vector3(s * 0.97, mitte, -0.183), Vector3(0.078, 1.91, 0.078), 0.022)
		_blech(k, HELL, Vector3(0, mitte - 0.982, -0.076), Vector3(4.18, 0.098, 0.29), 0.033)

	for s: float in [-1.0, 1.0]:
		_leitung(k, STAHL, PackedVector3Array([
			Vector3(s * 2.137, 3.87, -0.106),
			Vector3(s * 2.137, 4.08, -0.106),
			Vector3(s * 1.99, 4.235, -0.106),
			Vector3(s * 1.67, 4.235, -0.106),
			Vector3(s * 1.48, 4.235, 0.075)
		]), 0.109, 10)
	_blech(k, ORANGE, Vector3(0, 4.303, -0.19), Vector3(1.49, 0.29, 0.071), 0.028)
	_aufdruck(k, "HX-4", Vector3(0, 4.303, -0.232), 0.195, FUGE)


# Leitungsfeld

static func _ventilrad(k: MeshKit, pos: Vector3, radius: float) -> void:
	k.push_dir(pos, Vector3.FORWARD)
	k.mat(ORANGE, 0.49, 0.51).torus(radius, radius * 0.135, 16, 6)
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		k.box(Vector3(radius * 1.90, radius * 0.13, radius * 0.15), radius * 0.032)
		k.pop()
	k.mat(STAHL, 0.84, 0.33).cyl(radius * 0.275, radius * 0.39, 6, 0.009)
	k.pop()


static func _rohrfeld(k: MeshKit) -> void:
	_blech(k, DUNKEL, Vector3(0, 0, 0.285), Vector3(8, 3, 0.23), 0.095)
	for x: float in [-3.65, -2.19, -0.73, 0.73, 2.19, 3.65]:
		_blech(k, STAHL, Vector3(x, 0, 0.135), Vector3(0.195, 2.82, 0.16), 0.047)
		for s: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(x, s * 1.30, 0.055), 0.046)

	for i: int in range(7):
		var y := (i - 3) * 0.357
		var radius := 0.122 if i == 1 or i == 5 else 0.076
		var farbe := STAHL
		if i == 1:
			farbe = ORANGE
		elif i == 4 or i == 6:
			farbe = HELL
		var z := 0.049 - radius
		var knick := 0.105 if i % 2 == 0 else -0.105
		_leitung(k, farbe, PackedVector3Array([
			Vector3(-3.87, y, 0.20),
			Vector3(-3.87, y, z + 0.08),
			Vector3(-3.76, y, z),
			Vector3(-1.53, y, z),
			Vector3(-1.34, y + knick, z - 0.056),
			Vector3(0.95, y + knick, z - 0.056),
			Vector3(1.14, y, z),
			Vector3(3.72, y, z),
			Vector3(3.86, y, z + 0.095),
			Vector3(3.86, y, 0.20)
		]), radius, 10)
		for x: float in [-2.84, 2.76]:
			_zylinder(k, GUMMI, Vector3(x, y, z), Vector3.RIGHT, radius * 1.24, 0.155, 8, 0.013)

	# Zwei Verteiler mit getrennten Deckeln und hochgefuehrten Abzweigen.
	for s: float in [-1.0, 1.0]:
		var x := s * 2.04
		var y := s * 0.46
		_blech(k, FUGE, Vector3(x, y, -0.06), Vector3(1.09, 1.26, 0.39), 0.092)
		_blech(k, HELL, Vector3(x, y, -0.255), Vector3(0.998, 1.17, 0.19), 0.072)
		_blech(k, DUNKEL, Vector3(x, y + 0.18, -0.351), Vector3(0.76, 0.39, 0.051), 0.021)
		for j: int in range(3):
			_blech(k, STAHL, Vector3(x, y + 0.075 + j * 0.104, -0.382), Vector3(0.58, 0.042, 0.026), 0.008)
		_aufdruck(k, "V2" if s > 0 else "V1", Vector3(x, y - 0.275, -0.356), 0.22, DUNKEL)
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(x + t * 0.37, y - 0.445, -0.35), 0.039)

		_leitung(k, HELL, PackedVector3Array([
			Vector3(x - s * 0.42, y + s * 0.13, -0.19),
			Vector3(x - s * 0.69, y + s * 0.13, -0.19),
			Vector3(x - s * 0.84, y, -0.19),
			Vector3(x - s * 0.84, -s * 1.04, -0.19),
			Vector3(x - s * 0.98, -s * 1.18, -0.19),
			Vector3(s * 0.44, -s * 1.18, -0.19)
		]), 0.071)

		var v := Vector3(s * 0.46, -s * 0.56, -0.17)
		_zylinder(k, DUNKEL, v, Vector3.UP, 0.195, 0.47, 10, 0.035)
		_zylinder(k, STAHL, v + Vector3(0, 0, -0.08), Vector3.FORWARD, 0.105, 0.23, 10, 0.019)
		_ventilrad(k, v + Vector3(0, 0, -0.19), 0.247)

	_leitung(k, ORANGE, PackedVector3Array([
		Vector3(-0.46, 0.76, -0.18),
		Vector3(-0.46, 1.12, -0.18),
		Vector3(-0.27, 1.29, -0.18),
		Vector3(0.95, 1.29, -0.18),
		Vector3(1.12, 1.16, -0.18),
		Vector3(1.12, 0.92, -0.18)
	]), 0.064, 8)


# Frachtluke

static func _hydraulik(k: MeshKit, pos: Vector3, laenge: float) -> void:
	k.push(pos)
	_zylinder(k, DUNKEL, Vector3(0, -laenge * 0.17, 0), Vector3.UP, 0.115, laenge * 0.65, 12, 0.025)
	_zylinder(k, STAHL, Vector3(0, laenge * 0.30, 0), Vector3.UP, 0.065, laenge * 0.40, 12, 0.012)
	_zylinder(k, ORANGE, Vector3(0, laenge * 0.135, 0), Vector3.UP, 0.128, 0.125, 12, 0.016)
	for s: float in [-1.0, 1.0]:
		_blech(k, HELL, Vector3(0, s * laenge * 0.49, 0.033), Vector3(0.31, 0.25, 0.225), 0.054)
		_zylinder(k, STAHL, Vector3(0, s * laenge * 0.49, -0.075), Vector3.FORWARD, 0.082, 0.115, 10, 0.015)
	k.pop()


static func _lukenfeld(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.65, 0.55)
	k.push(Vector3(0, 0, 0.133))
	k.extrude(MeshKit.round_rect(4, 4, 0.38, 2), 0.234, 0.073)
	k.pop()

	k.mat(HELL, 0.49, 0.59)
	k.push(Vector3(0, 0, 0.025))
	k.frame(MeshKit.round_rect(3.89, 3.89, 0.33, 2), MeshKit.round_rect(3.22, 3.38, 0.24, 2), 0.223)
	k.pop()
	k.mat(GUMMI, 0.18, 0.77)
	k.push(Vector3(0, 0, -0.018))
	k.frame(MeshKit.round_rect(3.24, 3.40, 0.25, 2), MeshKit.round_rect(3.06, 3.22, 0.18, 2), 0.172)
	k.pop()

	for s: float in [-1.0, 1.0]:
		_blech(k, HELL, Vector3(s * 0.772, 0, -0.031), Vector3(1.506, 3.18, 0.231), 0.084)
		_blech(k, STAHL, Vector3(s * 1.34, 0, -0.147), Vector3(0.20, 2.91, 0.109), 0.041)
		_blech(k, DUNKEL, Vector3(s * 0.092, 0, -0.149), Vector3(0.112, 3.015, 0.061), 0.022)
		for t: float in [-1.0, 1.0]:
			_blech(k, DUNKEL, Vector3(s * 0.746, t * 1.095, -0.148), Vector3(1.02, 0.194, 0.083), 0.033)
			_blech(k, STAHL, Vector3(s * 0.746, t * 1.095, -0.193), Vector3(0.69, 0.066, 0.044), 0.016)
			_bolzen(k, Vector3(s * 1.741, t * 1.703, -0.087), 0.066)
			_bolzen(k, Vector3(s * 1.27, t * 1.793, -0.087), 0.053)

		_hydraulik(k, Vector3(s * 1.738, 0, -0.117), 2.59)
		_warnband(k, Vector3(0, s * 1.801, -0.099), 2.21, 0.202, 9)

		_leitung(k, DUNKEL, PackedVector3Array([
			Vector3(s * 1.75, -1.23, -0.124),
			Vector3(s * 1.89, -1.11, -0.124),
			Vector3(s * 1.89, -0.66, -0.124),
			Vector3(s * 1.82, -0.53, -0.124)
		]), 0.029)

	# Getrennte Ziffern, damit die Mittelfuge der Luke frei bleibt.
	_aufdruck(k, "0", Vector3(0.665, 0.045, -0.155), 1.18, DUNKEL)
	_aufdruck(k, "3", Vector3(-0.665, 0.045, -0.155), 1.18, DUNKEL)
	_blech(k, ORANGE, Vector3(-0.66, -0.769, -0.152), Vector3(0.98, 0.19, 0.042), 0.017)
	_aufdruck(k, "CARGO", Vector3(-0.66, -0.769, -0.179), 0.14, FUGE)
	_blech(k, FUGE, Vector3(0.665, -0.765, -0.156), Vector3(0.62, 0.195, 0.067), 0.029)
	for i: int in range(3):
		k.mat(GELB if i == 2 else STAHL, 0.21, 0.33, 0.58 if i == 2 else 0.0)
		k.box(Vector3(0.105, 0.075, 0.036), 0.014, Vector3(0.495 + i * 0.17, -0.765, -0.196))


# Sensormast

static func _sensorturm(k: MeshKit) -> void:
	# Lokales +Y zeigt entlang der Mastachse nach vorne.
	k.push_dir(Vector3(0, 0, 3.5), Vector3.FORWARD)
	k.mat(DUNKEL, 0.69, 0.54)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(1.12, 0),
		Vector2(1.25, 0.12), Vector2(1.25, 0.34),
		Vector2(1.12, 0.47), Vector2(0.82, 0.47),
		Vector2(0.67, 0.73), Vector2(0.58, 0.83),
		Vector2(0, 0.83)
	]), 16, 24.0)

	k.mat(HELL, 0.54, 0.58)
	k.push(Vector3(0, 1.035, 0)).cyl(0.58, 0.79, 12, 0.085, 0.43).pop()
	_zylinder(k, ORANGE, Vector3(0, 1.39, 0), Vector3.UP, 0.484, 0.175, 12, 0.034)
	_zylinder(k, DUNKEL, Vector3(0, 3.13, 0), Vector3.UP, 0.283, 3.56, 12, 0.035)

	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_leitung(k, STAHL, PackedVector3Array([
			Vector3(0.96, 0.35, 0),
			Vector3(0.96, 0.58, 0),
			Vector3(0.39, 1.73, 0),
			Vector3(0.34, 2.19, 0),
			Vector3(0.34, 4.51, 0),
			Vector3(0.18, 4.89, 0)
		]), 0.071, 8)
		k.mat(KANTE, 0.79, 0.38).bolt(Vector3(1.043, 0.47, 0), Vector3.UP, 0.076)
		k.pop()

	for y: float in [1.89, 3.21, 4.51]:
		_zylinder(k, HELL, Vector3(0, y, 0), Vector3.UP, 0.441, 0.163, 12, 0.032)

	_blech(k, DUNKEL, Vector3(0, 4.72, 0), Vector3(1.21, 0.42, 0.85), 0.105)
	for s: float in [-1.0, 1.0]:
		_blech(k, HELL, Vector3(s * 0.49, 4.99, 0), Vector3(0.21, 0.72, 0.62), 0.072)
		_zylinder(k, STAHL, Vector3(s * 0.591, 5.16, 0), Vector3.RIGHT, 0.214, 0.119, 12, 0.025)
		_antenne(k, Vector3(s * 0.50, 4.99, 0.12), 1.55 if s > 0 else 1.15, 0.038)

	# Hohle Parabolschuessel mit umgelegtem Rand und zentralem Feed.
	k.push(Vector3(0, 5.05, 0))
	k.mat(HELL, 0.57, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.12), Vector2(0.23, -0.104),
		Vector2(0.47, -0.048), Vector2(0.70, 0.053),
		Vector2(0.92, 0.20), Vector2(1.12, 0.39),
		Vector2(1.21, 0.51), Vector2(1.21, 0.59),
		Vector2(1.155, 0.62), Vector2(1.08, 0.486),
		Vector2(0.89, 0.295), Vector2(0.67, 0.147),
		Vector2(0.45, 0.047), Vector2(0.22, -0.008),
		Vector2(0, -0.025)
	]), 24, 32.0)
	k.mat(DUNKEL, 0.64, 0.43)
	k.push(Vector3(0, 0.563, 0)).torus(1.197, 0.043, 24, 6).pop()
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, i * 120, 0))
		_leitung(k, STAHL, PackedVector3Array([
			Vector3(1.12, 0.51, 0),
			Vector3(1.02, 0.63, 0),
			Vector3(0.14, 1.13, 0)
		]), 0.031, 6)
		k.pop()
	_zylinder(k, DUNKEL, Vector3(0, 1.12, 0), Vector3.UP, 0.157, 0.37, 12, 0.031)
	_zylinder(k, ORANGE, Vector3(0, 1.31, 0), Vector3.UP, 0.183, 0.12, 12, 0.018)
	_zylinder(k, STAHL, Vector3(0, 1.58, 0), Vector3.UP, 0.048, 0.52, 8, 0.009)
	k.mat(ROT, 0.09, 0.22, 1.0)
	k.push(Vector3(0, 1.858, 0)).ellipsoid(Vector3(0.078, 0.092, 0.078), 10, 5).pop()
	k.pop()
	k.pop()


# Triebwerksverkleidung

static func _triebwerksring(k: MeshKit) -> void:
	# Alle Radien der achteckigen Konturen sind Umkreisradien.
	# Die lichte Weite zwischen zwei parallelen Innenflaechen ist 4.60 m.
	var innen := 2.30 / cos(PI / 8.0)
	var aussen := 3.50 / cos(PI / 8.0)
	var profil_a := MeshKit.ngon(aussen, 8, 22.5)
	var profil_i := MeshKit.ngon(innen, 8, 22.5)
	k.mat(DUNKEL, 0.74, 0.52)
	k.push(Vector3(0, 0, 0.28)).frame(profil_a, profil_i, 2.44).pop()

	k.mat(FUGE, 0.66, 0.59)
	k.push(Vector3(0, 0, -0.88))
	k.frame(MeshKit.ngon(3.37 / cos(PI / 8.0), 8, 22.5), profil_i, 0.56)
	k.pop()

	var panzer := PackedVector2Array([
		Vector2(-0.975, 2.405), Vector2(0.975, 2.405),
		Vector2(1.375, 3.405), Vector2(-1.375, 3.405)
	])
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, 0, i * 45))
		k.mat(HELL if i % 4 != 2 else STAHL, 0.57, 0.56)
		k.push(Vector3(0, 0, -1.07)).extrude(panzer, 0.65, 0.103).pop()

		# Gekapselte Kuehlregister zwischen den Eckverstaerkungen.
		_blech(k, FUGE, Vector3(0, 2.925, -1.39), Vector3(1.67, 0.67, 0.115), 0.052)
		for j: int in range(6):
			var x := (j - 2.5) * 0.253
			_blech(k, STAHL, Vector3(x, 2.925, -1.454), Vector3(0.115, 0.565, 0.092), 0.028)

		for s: float in [-1.0, 1.0]:
			_blech(k, DUNKEL, Vector3(s * 1.025, 3.025, -1.343), Vector3(0.205, 0.519, 0.201), 0.062)
			_bolzen(k, Vector3(s * 1.025, 3.108, -1.444), 0.052)

		_blech(k, ORANGE if i % 2 == 0 else DUNKEL, Vector3(0, 2.48, -1.398), Vector3(1.68, 0.108, 0.073), 0.029)
		_blech(k, STAHL, Vector3(0, 3.421, 0.14), Vector3(2.28, 0.145, 2.115), 0.063)

		if i % 2 == 0:
			_leitung(k, ORANGE, PackedVector3Array([
				Vector3(-0.91, 3.31, 1.21),
				Vector3(-0.91, 3.45, 1.05),
				Vector3(-0.91, 3.45, -0.43),
				Vector3(-0.76, 3.45, -0.62),
				Vector3(0.76, 3.45, -0.62),
				Vector3(0.91, 3.45, -0.43),
				Vector3(0.91, 3.45, 1.05),
				Vector3(0.91, 3.31, 1.21)
			]), 0.048, 8)
		k.pop()


# Andockstutzen

static func _dockingkragen(k: MeshKit) -> void:
	k.push_dir(Vector3(0, 0, 0.8), Vector3.FORWARD)
	k.mat(DUNKEL, 0.72, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(1.93, 0), Vector2(2, 0.075),
		Vector2(2, 0.23), Vector2(1.93, 0.31),
		Vector2(1.69, 0.31), Vector2(1.59, 0.43),
		Vector2(1.59, 0.99), Vector2(1.69, 1.10),
		Vector2(1.69, 1.28), Vector2(1.60, 1.37),
		Vector2(1.22, 1.37), Vector2(1.15, 1.29),
		Vector2(1.15, 0.16), Vector2(1.24, 0),
		Vector2(1.93, 0)
	]), 32, 26.0)

	k.mat(HELL, 0.55, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(1.57, 0.43), Vector2(1.655, 0.49),
		Vector2(1.655, 0.89), Vector2(1.59, 0.97),
		Vector2(1.55, 0.97), Vector2(1.55, 0.43),
		Vector2(1.57, 0.43)
	]), 32, 24.0)

	k.mat(GUMMI, 0.09, 0.82)
	k.push(Vector3(0, 1.37, 0)).torus(1.302, 0.075, 32, 8).pop()
	k.mat(STAHL, 0.83, 0.36)
	k.push(Vector3(0, 1.365, 0)).torus(1.548, 0.039, 32, 6).pop()

	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.mat(KANTE, 0.79, 0.38)
		k.bolt(Vector3(1.829, 0.31, 0), Vector3.UP, 0.064)
		if i % 3 != 0:
			_blech(k, STAHL, Vector3(1.645, 0.72, 0), Vector3(0.145, 0.665, 0.15), 0.041)
			_blech(k, ORANGE, Vector3(1.684, 0.73, 0), Vector3(0.098, 0.23, 0.172), 0.031)
		k.pop()

	var klaue := PackedVector2Array([
		Vector2(1.54, 0.61), Vector2(1.77, 0.49),
		Vector2(1.91, 0.59), Vector2(1.91, 1.32),
		Vector2(1.745, 1.60), Vector2(1.475, 1.60),
		Vector2(1.425, 1.50), Vector2(1.66, 1.24),
		Vector2(1.66, 0.87), Vector2(1.54, 0.83)
	])
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		k.mat(HELL, 0.58, 0.55).extrude(klaue, 0.425, 0.048)
		_zylinder(k, STAHL, Vector3(1.76, 0.73, 0), Vector3.BACK, 0.138, 0.53, 12, 0.021)
		_blech(k, GELB, Vector3(1.918, 1.118, 0), Vector3(0.038, 0.263, 0.359), 0.014)
		_blech(k, DUNKEL, Vector3(1.916, 0.934, 0), Vector3(0.035, 0.068, 0.365), 0.011)
		k.pop()
	k.pop()


# Erhabene Schiffsbeschriftung.
# Die Konturen sind in einem Raster von 10 x 16 Einheiten definiert.
# Schmale Stege in A und R bilden offene Schablonenschnitte.

static func _kontur(werte: Array[float]) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i: int in range(0, werte.size(), 2):
		p.push_back(Vector2(werte[i] * (2.0 / 15.0), werte[i + 1] * 0.15))
	return p


static func _buchstabe(zeichen: String) -> PackedVector2Array:
	match zeichen:
		"A":
			return _kontur([
				0.0, 0.0, 0.0, 13.8, 1.6, 16.0,
				4.55, 16.0, 4.55, 13.3, 3.0, 13.3,
				2.55, 12.7, 2.55, 7.0, 7.45, 7.0,
				7.45, 12.7, 7.0, 13.3, 5.45, 13.3,
				5.45, 16.0, 8.4, 16.0, 10.0, 13.8,
				10.0, 0.0, 7.45, 0.0, 7.45, 4.4,
				2.55, 4.4, 2.55, 0.0
			])
		"N":
			return _kontur([
				0.0, 0.0, 0.0, 16.0, 2.47, 16.0,
				7.49, 6.05, 7.49, 16.0, 10.0, 16.0,
				10.0, 0.0, 7.53, 0.0, 2.51, 9.95,
				2.51, 0.0
			])
		"S":
			return _kontur([
				0.0, 1.85, 0.0, 4.25, 2.65, 4.25,
				2.65, 3.17, 3.16, 2.63, 6.85, 2.63,
				7.35, 3.15, 7.35, 6.10, 6.89, 6.60,
				1.75, 6.60, 0.0, 8.40, 0.0, 14.15,
				1.80, 16.0, 8.20, 16.0, 10.0, 14.15,
				10.0, 11.80, 7.35, 11.80, 7.35, 12.86,
				6.86, 13.37, 3.14, 13.37, 2.65, 12.86,
				2.65, 9.76, 3.12, 9.26, 8.20, 9.26,
				10.0, 7.44, 10.0, 1.85, 8.20, 0.0,
				1.80, 0.0
			])
		"E":
			return _kontur([
				0.0, 0.0, 0.0, 16.0, 10.0, 16.0,
				10.0, 13.30, 2.70, 13.30, 2.70, 9.35,
				8.65, 9.35, 8.65, 6.70, 2.70, 6.70,
				2.70, 2.70, 10.0, 2.70, 10.0, 0.0
			])
		"L":
			return _kontur([
				0.0, 0.0, 0.0, 16.0, 2.75, 16.0,
				2.75, 2.76, 10.0, 2.76, 10.0, 0.0
			])
		"M":
			return _kontur([
				0.0, 0.0, 0.0, 16.0, 2.50, 16.0,
				5.0, 9.29, 7.50, 16.0, 10.0, 16.0,
				10.0, 0.0, 7.58, 0.0, 7.58, 9.03,
				5.78, 4.52, 4.22, 4.52, 2.42, 9.03,
				2.42, 0.0
			])
		"F":
			return _kontur([
				0.0, 0.0, 0.0, 16.0, 10.0, 16.0,
				10.0, 13.30, 2.70, 13.30, 2.70, 9.35,
				8.65, 9.35, 8.65, 6.70, 2.70, 6.70,
				2.70, 0.0
			])
		"R":
			return _kontur([
				0.0, 0.0, 0.0, 16.0, 8.10, 16.0,
				10.0, 14.10, 10.0, 8.58, 8.30, 6.79,
				6.65, 6.79, 10.0, 0.0, 7.02, 0.0,
				3.93, 6.79, 3.34, 6.79, 3.34, 9.36,
				6.82, 9.36, 7.35, 9.91, 7.35, 12.75,
				6.78, 13.33, 2.58, 13.33, 2.58, 0.0
			])
		"Y":
			return _kontur([
				0.0, 16.0, 2.77, 16.0, 5.0, 10.12,
				7.23, 16.0, 10.0, 16.0, 6.35, 7.03,
				6.35, 0.0, 3.65, 0.0, 3.65, 7.03
			])
	return PackedVector2Array()


static func _namensschild(k: MeshKit) -> void:
	var name := "ANSELMFREY"
	var schritt := 11.9
	var wortabstand := 2.9
	# Von -Z betrachtet muss die Leserichtung im Weltkoordinatensystem
	# umgekehrt werden. Die lokale Vorderseite der Lettern liegt bei +Z.
	k.push(Vector3(0, -1.2, 0), Vector3(0, 180, 0))
	for i: int in range(name.length()):
		var x := (float(i) * schritt + (wortabstand if i >= 6 else 0.0)) * (2.0 / 15.0) - 8.0
		var kontur := _buchstabe(name[i])
		k.push(Vector3(x, 0, 0))

		# Schmale dunkle Gussbasis und gefaste, hell lackierte Stirnflaeche.
		k.mat(DUNKEL, 0.72, 0.55)
		k.push(Vector3(0, 0, -0.034))
		k.extrude(kontur, 0.082, 0.019, 22.0)
		k.pop()
		k.mat(HELL, 0.52, 0.61)
		k.push(Vector3(0.012, 0.018, 0.035), Vector3.ZERO, Vector3(0.982, 0.985, 1.0))
		k.extrude(kontur, 0.080, 0.026, 22.0)
		k.pop()
		k.pop()
	k.pop()

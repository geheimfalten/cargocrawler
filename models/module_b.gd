extends RefCounted

## Bergbare Schiffsmodule und mechanische Schnittstellen.
## Flugrichtung -Z, Oberseite +Y.

static func ids() -> PackedStringArray:
	return [
		"cockpit",
		"navcomputer",
		"schwerkraftplatte",
		"bordcomputer",
		"schlauchkupplung",
		"kabelschelle",
		"halterung"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"cockpit": _cockpit(k)
		"navcomputer": _navcomputer(k)
		"schwerkraftplatte": _schwerkraftplatte(k)
		"bordcomputer": _bordcomputer(k)
		"schlauchkupplung": _schlauchkupplung(k)
		"kabelschelle": _kabelschelle(k)
		"halterung": _halterung(k)
	return k.recenter()


# Rechteckige Strebe zwischen zwei Anschlusspunkten.
static func _strebe(k: MeshKit, a: Vector3, b: Vector3, breite: float, tiefe: float, fase: float) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b) + 0.008, tiefe), fase)
	k.pop()


# Abgesetzte Buchse mit Isolator, Metallkragen und Kontaktstiften.
static func _buchse(k: MeshKit, pos: Vector3, normal: Vector3, r: float) -> void:
	k.push_dir(pos, normal)
	k.mat(Color("171e22"), 0.16, 0.75)
	k.push(Vector3(0, r * 0.12, 0)).cyl(r * 0.87, r * 0.30, 12, r * 0.04).pop()
	k.mat(Color("929a99"), 0.82, 0.34)
	k.lathe(PackedVector2Array([
		Vector2(r * 0.77, -r * 0.08),
		Vector2(r, -r * 0.08),
		Vector2(r, r * 0.25),
		Vector2(r * 0.91, r * 0.34),
		Vector2(r * 0.91, r * 0.59),
		Vector2(r * 0.82, r * 0.67),
		Vector2(r * 0.71, r * 0.67),
		Vector2(r * 0.71, r * 0.09),
		Vector2(r * 0.77, -r * 0.08)
	]), 12)
	k.mat(Color("c9a35d"), 0.78, 0.32)
	for i: int in 3:
		var v: Vector2 = Vector2.from_angle(TAU * i / 3.0) * r * 0.37
		k.push(Vector3(v.x, r * 0.37, v.y)).cyl(r * 0.10, r * 0.30, 6, 0.0).pop()
	k.pop()


# Instrument mit lokal nach +Z zeigender Anzeige.
static func _anzeige(k: MeshKit, w: float, h: float, typ: int) -> void:
	k.mat(Color("111a20"), 0.25, 0.57)
	k.box(Vector3(w, h, 0.032), 0.009)
	k.mat(Color("304648"), 0.30, 0.34, 0.12)
	k.box(Vector3(w * 0.88, h * 0.80, 0.009), 0.003, Vector3(0, 0, 0.017))
	k.mat(Color("72e4ce"), 0.06, 0.28, 0.88)
	if typ == 0:
		# Kuenstlicher Horizont mit unterbrochener Mittellinie.
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(w * 0.29, h * 0.029, 0.006), 0.0, Vector3(s * w * 0.23, 0, 0.025))
			for j: int in 2:
				k.box(Vector3(w * (0.25 - j * 0.07), h * 0.020, 0.006), 0.0, Vector3(0, s * h * (0.115 + j * 0.105), 0.025))
		k.mat(Color("ffb448"), 0.0, 0.30, 0.95)
		k.box(Vector3(w * 0.09, h * 0.048, 0.007), 0.001, Vector3(0, 0, 0.029))
	else:
		for j: int in 6:
			var f: float = 0.24 + 0.10 * float((j * 3 + typ) % 5)
			if j == 4:
				k.mat(Color("ffb34e"), 0.0, 0.32, 0.95)
			elif j == 5:
				k.mat(Color("72e4ce"), 0.0, 0.28, 0.88)
			k.box(Vector3(w * f, h * 0.045, 0.006), 0.0, Vector3(w * (-0.36 + f * 0.5), h * (0.28 - j * 0.11), 0.025))


static func _cockpit(k: MeshKit) -> void:
	# Abgestufte Bodenwanne mit eingezogener Nase.
	k.mat(Color("313d44"), 0.64, 0.54)
	k.push(Vector3(0, -0.705, 0), Vector3(90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.74, -1.20), Vector2(0.74, -1.20),
		Vector2(1.04, -0.82), Vector2(1.04, 0.94),
		Vector2(0.84, 1.20), Vector2(-0.84, 1.20),
		Vector2(-1.04, 0.94), Vector2(-1.04, -0.82)
	]), 0.19, 0.035)
	k.pop()
	k.mat(Color("566268"), 0.55, 0.53)
	k.box(Vector3(1.38, 0.065, 1.94), 0.024, Vector3(0, -0.595, 0))
	k.mat(Color("202a30"), 0.42, 0.68)
	k.box(Vector3(0.85, 0.035, 1.48), 0.012, Vector3(0, -0.553, -0.12))

	# Offenes Heckspant mit ausgesparten Schultern.
	k.mat(Color("84908e"), 0.48, 0.53)
	k.push(Vector3(0, 0.005, 1.105))
	k.frame(
		PackedVector2Array([
			Vector2(-1.00, -0.59), Vector2(1.00, -0.59),
			Vector2(1.00, 0.23), Vector2(0.67, 0.75),
			Vector2(-0.67, 0.75), Vector2(-1.00, 0.23)
		]),
		PackedVector2Array([
			Vector2(-0.85, -0.46), Vector2(0.85, -0.46),
			Vector2(0.85, 0.19), Vector2(0.59, 0.62),
			Vector2(-0.59, 0.62), Vector2(-0.85, 0.19)
		]), 0.15)
	k.pop()
	k.mat(Color("3e4c52"), 0.62, 0.50)
	k.box(Vector3(1.46, 0.13, 0.19), 0.025, Vector3(0, 0.735, 1.075))
	k.box(Vector3(1.77, 0.15, 0.16), 0.025, Vector3(0, -0.45, 1.10))

	for s: float in [-1.0, 1.0]:
		# Seitenschweller und gepanzerte Wangen.
		k.mat(Color("b1b8ae"), 0.37, 0.56)
		k.box(Vector3(0.24, 0.36, 1.73), 0.045, Vector3(s * 0.98, -0.445, 0.085))
		k.mat(Color("47555b"), 0.60, 0.51)
		k.box(Vector3(0.22, 0.095, 1.78), 0.023, Vector3(s * 0.975, -0.255, 0.075))
		k.mat(Color("d16a30"), 0.32, 0.53)
		k.box(Vector3(0.024, 0.135, 0.93), 0.009, Vector3(s * 1.088, -0.425, 0.15))
		k.mat(Color("253137"), 0.38, 0.65)
		k.box(Vector3(0.025, 0.20, 0.31), 0.008, Vector3(s * 1.087, -0.446, 0.675))

		# Freitragende Kanzel. Zwischen den Streben bleibt die Sicht frei.
		var fuss: Vector3 = Vector3(s * 0.76, -0.33, -1.075)
		var knick: Vector3 = Vector3(s * 0.685, 0.21, -0.935)
		var stirn: Vector3 = Vector3(s * 0.57, 0.685, -0.435)
		var dach: Vector3 = Vector3(s * 0.63, 0.725, 0.99)
		k.mat(Color("8d9c9b"), 0.61, 0.46)
		_strebe(k, fuss, knick, 0.105, 0.115, 0.018)
		_strebe(k, knick, stirn, 0.095, 0.105, 0.017)
		_strebe(k, stirn, dach, 0.105, 0.105, 0.019)
		_strebe(k, Vector3(s * 0.98, -0.26, 0.71), dach, 0.115, 0.12, 0.018)
		_strebe(k, Vector3(s * 0.98, -0.265, -0.70), fuss, 0.15, 0.15, 0.022)
		k.mat(Color("28353b"), 0.65, 0.49)
		k.box(Vector3(0.14, 0.15, 0.16), 0.025, knick)
		k.box(Vector3(0.145, 0.14, 0.17), 0.025, stirn)
		k.mat(Color("c66a30"), 0.36, 0.50)
		k.box(Vector3(0.126, 0.13, 0.19), 0.018, Vector3(s * 0.607, 0.707, 0.41))

		# Aussenliegende Verschraubungen und Bergegriffe.
		k.mat(Color("a5aeaa"), 0.84, 0.38)
		for z: float in [-0.625, 0.76]:
			k.bolt(Vector3(s * 1.095, -0.535, z), Vector3(s, 0, 0), 0.023)
		k.mat(Color("e18a3d"), 0.41, 0.46)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(s * 0.935, -0.225, 0.07),
			Vector3(s * 0.935, -0.115, 0.10),
			Vector3(s * 0.935, -0.105, 0.36),
			Vector3(s * 0.935, -0.225, 0.40)
		]), 3), 0.022, 8)

		# Fuehrungsschienen des Sitzes und Fussrasten.
		k.mat(Color("828d8b"), 0.76, 0.41)
		k.box(Vector3(0.075, 0.063, 1.02), 0.012, Vector3(s * 0.265, -0.53, 0.36))
		k.push(Vector3(s * 0.215, -0.432, -0.71), Vector3(-28, 0, 0))
		k.box(Vector3(0.235, 0.065, 0.29), 0.015)
		k.mat(Color("252c2e"), 0.06, 0.84)
		for j: int in 4:
			k.box(Vector3(0.195, 0.018, 0.024), 0.005, Vector3(0, 0.035, -0.09 + j * 0.06))
		k.pop()

	k.mat(Color("9ba7a4"), 0.57, 0.46)
	k.box(Vector3(1.22, 0.095, 0.115), 0.018, Vector3(0, 0.695, -0.435))
	k.mat(Color("344148"), 0.55, 0.52)
	k.box(Vector3(1.53, 0.15, 0.15), 0.022, Vector3(0, -0.325, -1.095))

	_pilotensitz(k)
	_flugkonsole(k)
	_steuerknueppel(k)

	# Unterseitige Anschlussschiene mit zwei Versorgungsbuchsen.
	k.mat(Color("536067"), 0.67, 0.49)
	k.box(Vector3(0.88, 0.075, 0.34), 0.021, Vector3(0, -0.751, 0.30))
	k.mat(Color("252e33"), 0.43, 0.65)
	k.box(Vector3(0.65, 0.22, 0.065), 0.015, Vector3(0, -0.45, 1.157))
	for x: float in [-0.185, 0.185]:
		_buchse(k, Vector3(x, -0.45, 1.177), Vector3.BACK, 0.033)


static func _pilotensitz(k: MeshKit) -> void:
	# Gefederter Sockel und breite Sitzschale.
	k.mat(Color("465259"), 0.70, 0.48)
	k.box(Vector3(0.55, 0.16, 0.54), 0.035, Vector3(0, -0.425, 0.39))
	k.mat(Color("76817f"), 0.54, 0.49)
	k.box(Vector3(0.72, 0.145, 0.70), 0.047, Vector3(0, -0.306, 0.36))
	k.mat(Color("273437"), 0.05, 0.84)
	k.box(Vector3(0.59, 0.135, 0.59), 0.055, Vector3(0, -0.211, 0.32))

	# Rueckenlehne mit Schulterausformung und getrennten Polstern.
	k.push(Vector3(0, 0.118, 0.665), Vector3(12, 0, 0))
	k.mat(Color("75817f"), 0.53, 0.50)
	k.extrude(PackedVector2Array([
		Vector2(-0.31, -0.42), Vector2(0.31, -0.42),
		Vector2(0.39, 0.15), Vector2(0.33, 0.30),
		Vector2(0.21, 0.36), Vector2(-0.21, 0.36),
		Vector2(-0.33, 0.30), Vector2(-0.39, 0.15)
	]), 0.125, 0.025)
	k.mat(Color("263337"), 0.04, 0.83)
	for j: int in 4:
		k.box(Vector3(0.51, 0.139, 0.113), 0.032, Vector3(0, -0.245 + j * 0.155, -0.085))
	k.mat(Color("344447"), 0.08, 0.78)
	k.box(Vector3(0.44, 0.215, 0.18), 0.056, Vector3(0, 0.422, -0.018))
	for s: float in [-1.0, 1.0]:
		k.mat(Color("364448"), 0.07, 0.78)
		k.box(Vector3(0.106, 0.56, 0.175), 0.037, Vector3(s * 0.30, -0.02, -0.087))
		k.mat(Color("ae5934"), 0.13, 0.72)
		k.push(Vector3(s * 0.158, 0.017, -0.151), Vector3(0, 0, -s * 7.0))
		k.box(Vector3(0.065, 0.56, 0.021), 0.007)
		k.mat(Color("a9afaa"), 0.78, 0.38)
		k.box(Vector3(0.085, 0.065, 0.030), 0.007, Vector3(0, -0.105, -0.014))
		k.pop()
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(Color("4c5a60"), 0.62, 0.47)
		k.box(Vector3(0.095, 0.265, 0.26), 0.019, Vector3(s * 0.375, -0.155, 0.397))
		k.mat(Color("293639"), 0.12, 0.75)
		k.box(Vector3(0.135, 0.079, 0.46), 0.025, Vector3(s * 0.375, -0.018, 0.34))
		k.mat(Color("a3adaa"), 0.80, 0.39)
		k.bolt(Vector3(s * 0.425, -0.171, 0.402), Vector3(s, 0, 0), 0.024)


static func _flugkonsole(k: MeshKit) -> void:
	# Konsole vor den Knien, Instrumente zum Piloten geneigt.
	k.mat(Color("3c4b50"), 0.58, 0.50)
	for s: float in [-1.0, 1.0]:
		_strebe(k, Vector3(s * 0.54, -0.60, -0.82), Vector3(s * 0.48, -0.10, -0.77), 0.125, 0.17, 0.017)
	k.push(Vector3(0, -0.048, -0.82), Vector3(-24, 0, 0))
	k.mat(Color("536269"), 0.50, 0.51)
	k.extrude(PackedVector2Array([
		Vector2(-0.63, -0.17), Vector2(0.63, -0.17),
		Vector2(0.69, -0.085), Vector2(0.60, 0.18),
		Vector2(0.27, 0.225), Vector2(-0.27, 0.225),
		Vector2(-0.60, 0.18), Vector2(-0.69, -0.085)
	]), 0.225, 0.022)
	k.mat(Color("1d292f"), 0.32, 0.63)
	k.box(Vector3(1.16, 0.295, 0.036), 0.013, Vector3(0, 0.024, 0.12))
	k.push(Vector3(0, 0.048, 0.15))
	_anzeige(k, 0.395, 0.225, 0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.39, 0.052, 0.15))
		_anzeige(k, 0.285, 0.195, 1)
		k.pop()
		for j: int in 4:
			k.mat(Color("83918d"), 0.42, 0.47)
			if j == 0:
				k.mat(Color("f1a344"), 0.10, 0.32, 0.82)
			elif j == 3:
				k.mat(Color("65c7bb"), 0.12, 0.30, 0.72)
			k.box(Vector3(0.049, 0.027, 0.024), 0.005, Vector3(s * (0.257 + j * 0.087), -0.087, 0.15))
	k.mat(Color("162126"), 0.22, 0.68)
	k.box(Vector3(0.57, 0.047, 0.25), 0.014, Vector3(0, 0.217, 0.043))
	k.mat(Color("d3d9ce"), 0.12, 0.57)
	k.push(Vector3(0, -0.105, 0.145)).label("F-07", 0.035).pop()
	k.pop()


static func _steuerknueppel(k: MeshKit) -> void:
	k.push(Vector3(0, -0.54, -0.235))
	k.mat(Color("647176"), 0.68, 0.43)
	k.cyl(0.115, 0.075, 16, 0.009)
	k.mat(Color("202a2d"), 0.06, 0.81)
	k.lathe(PackedVector2Array([
		Vector2(0.10, 0.025), Vector2(0.105, 0.050),
		Vector2(0.078, 0.064), Vector2(0.095, 0.079),
		Vector2(0.063, 0.095), Vector2(0.077, 0.110),
		Vector2(0.047, 0.129), Vector2(0.047, 0.143),
		Vector2(0.026, 0.143)
	]), 14)
	k.mat(Color("a3adaa"), 0.83, 0.34)
	k.tube(PackedVector3Array([
		Vector3(0, 0.11, 0), Vector3(0, 0.27, 0),
		Vector3(0, 0.34, 0.035), Vector3(0, 0.41, 0.065)
	]), 0.025, 10)
	k.mat(Color("273336"), 0.10, 0.71)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0, 0.333, 0.032), Vector3(0, 0.40, 0.066),
		Vector3(0, 0.48, 0.066), Vector3(0, 0.51, 0.035)
	]), 3), 0.043, 10)
	k.mat(Color("46565a"), 0.42, 0.51)
	k.box(Vector3(0.125, 0.072, 0.11), 0.023, Vector3(0, 0.51, 0.044))
	k.mat(Color("d64a32"), 0.20, 0.41)
	k.push(Vector3(0.026, 0.55, 0.047)).cyl(0.019, 0.022, 10, 0.003).pop()
	k.mat(Color("e4a344"), 0.32, 0.42)
	k.box(Vector3(0.023, 0.063, 0.025), 0.006, Vector3(0, 0.453, -0.005))
	k.pop()


static func _navcomputer(k: MeshKit) -> void:
	# Vektra NC-1, austauschbarer Navigationsrechner.
	k.mat(Color("35464e"), 0.64, 0.49)
	k.extrude(PackedVector2Array([
		Vector2(-0.215, -0.225), Vector2(0.215, -0.225),
		Vector2(0.25, -0.185), Vector2(0.25, 0.164),
		Vector2(0.189, 0.225), Vector2(-0.189, 0.225),
		Vector2(-0.25, 0.164), Vector2(-0.25, -0.185)
	]), 0.33, 0.012)
	k.mat(Color("287a83"), 0.40, 0.48)
	k.push(Vector3(0, 0, -0.163))
	k.extrude(PackedVector2Array([
		Vector2(-0.20, -0.209), Vector2(0.20, -0.209),
		Vector2(0.235, -0.172), Vector2(0.235, 0.158),
		Vector2(0.181, 0.210), Vector2(-0.181, 0.210),
		Vector2(-0.235, 0.158), Vector2(-0.235, -0.172)
	]), 0.038, 0.007)
	k.pop()
	k.mat(Color("1b2b31"), 0.28, 0.64)
	k.box(Vector3(0.372, 0.19, 0.018), 0.007, Vector3(0, 0.038, -0.185))
	k.mat(Color("142226"), 0.14, 0.37, 0.11)
	k.box(Vector3(0.229, 0.137, 0.009), 0.003, Vector3(0.046, 0.039, -0.195))

	# Kursvektor und Positionsmarken auf dem kleinen Navigationsfeld.
	k.mat(Color("75e4c5"), 0.05, 0.29, 0.92)
	k.tube(PackedVector3Array([
		Vector3(-0.047, -0.004, -0.201),
		Vector3(0.006, 0.033, -0.201),
		Vector3(0.066, 0.018, -0.201),
		Vector3(0.127, 0.081, -0.201)
	]), 0.0025, 6)
	for p: Vector2 in [Vector2(-0.047, -0.004), Vector2(0.006, 0.033), Vector2(0.066, 0.018), Vector2(0.127, 0.081)]:
		k.box(Vector3(0.011, 0.011, 0.004), 0.001, Vector3(p.x, p.y, -0.203))
	k.mat(Color("efae48"), 0.04, 0.29, 0.91)
	for j: int in 3:
		k.box(Vector3(0.045, 0.012, 0.008), 0.002, Vector3(-0.126, 0.078 - j * 0.038, -0.196))

	k.mat(Color("e1e4d7"), 0.08, 0.57)
	k.push(Vector3(0, 0.166, -0.183), Vector3(0, 180, 0)).label("VEKTRA NC-1", 0.030).pop()
	k.mat(Color("14262c"), 0.40, 0.61)
	for j: int in 5:
		k.box(Vector3(0.215, 0.011, 0.008), 0.002, Vector3(0.037, -0.091 - j * 0.019, -0.183))

	k.mat(Color("a3b2ac"), 0.80, 0.37)
	for x: float in [-0.204, 0.204]:
		for y: float in [-0.149, 0.138]:
			k.bolt(Vector3(x, y, -0.182), Vector3.FORWARD, 0.009)
	k.mat(Color("7f8e90"), 0.70, 0.43)
	for x: float in [-0.187, 0.187]:
		k.box(Vector3(0.035, 0.030, 0.249), 0.006, Vector3(x, 0.205, 0.012))
	k.mat(Color("19262b"), 0.33, 0.66)
	k.box(Vector3(0.391, 0.235, 0.022), 0.008, Vector3(0, -0.015, 0.166))
	for x: float in [-0.106, 0.106]:
		_buchse(k, Vector3(x, -0.010, 0.176), Vector3.BACK, 0.028)


static func _schwerkraftplatte(k: MeshKit) -> void:
	# Flache Traegerplatte, abgeschraegte Ecken und geschuetzte Unterseite.
	k.mat(Color("354148"), 0.69, 0.53)
	k.push(Vector3(0, -0.022, 0), Vector3(90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.67, -0.80), Vector2(0.67, -0.80),
		Vector2(0.80, -0.67), Vector2(0.80, 0.67),
		Vector2(0.67, 0.80), Vector2(-0.67, 0.80),
		Vector2(-0.80, 0.67), Vector2(-0.80, -0.67)
	]), 0.096, 0.016)
	k.pop()
	k.mat(Color("687678"), 0.59, 0.49)
	k.push(Vector3(0, 0.025, 0), Vector3(90, 0, 0))
	k.frame(
		PackedVector2Array([
			Vector2(-0.65, -0.774), Vector2(0.65, -0.774),
			Vector2(0.774, -0.65), Vector2(0.774, 0.65),
			Vector2(0.65, 0.774), Vector2(-0.65, 0.774),
			Vector2(-0.774, 0.65), Vector2(-0.774, -0.65)
		]),
		PackedVector2Array([
			Vector2(-0.61, -0.704), Vector2(0.61, -0.704),
			Vector2(0.704, -0.61), Vector2(0.704, 0.61),
			Vector2(0.61, 0.704), Vector2(-0.61, 0.704),
			Vector2(-0.704, 0.61), Vector2(-0.704, -0.61)
		]), 0.045)
	k.pop()

	# Dunkles Spulenbett und konzentrische Kupferwicklungen.
	k.mat(Color("17262b"), 0.34, 0.64)
	k.push(Vector3(0, 0.025, 0)).cyl(0.691, 0.024, 48, 0.006).pop()
	for r: float in [0.255, 0.337, 0.419, 0.501, 0.583, 0.652]:
		k.mat(Color("995732"), 0.81, 0.40)
		k.push(Vector3(0, 0.043, 0)).torus(r, 0.017, 48, 7).pop()
		k.mat(Color("d08b48"), 0.77, 0.34)
		k.push(Vector3(0, 0.046, 0)).torus(r - 0.024, 0.009, 48, 6).pop()

	# Zentraler Magnetkern mit isolierter Ringnut.
	k.mat(Color("879392"), 0.70, 0.40)
	k.lathe(PackedVector2Array([
		Vector2(0.0, 0.033), Vector2(0.205, 0.033),
		Vector2(0.205, 0.049), Vector2(0.187, 0.064),
		Vector2(0.158, 0.064), Vector2(0.150, 0.052),
		Vector2(0.0, 0.052)
	]), 32)
	k.mat(Color("27373c"), 0.44, 0.55)
	k.push(Vector3(0, 0.053, 0)).cyl(0.133, 0.026, 12, 0.006).pop()
	k.mat(Color("ffb13e"), 0.02, 0.28, 0.94)
	k.push(Vector3(0, 0.063, 0)).torus(0.099, 0.007, 24, 6).pop()
	k.mat(Color("c8cfc4"), 0.14, 0.55)
	k.push(Vector3(0, 0.070, 0), Vector3(-90, 0, 0)).label("G-4", 0.047).pop()

	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, i * 45.0, 0))
		k.mat(Color("536267"), 0.57, 0.52)
		k.box(Vector3(0.072, 0.029, 0.466), 0.009, Vector3(0, 0.052, 0.439))
		k.mat(Color("19272b"), 0.29, 0.64)
		k.box(Vector3(0.051, 0.015, 0.101), 0.005, Vector3(0, 0.061, 0.584))
		k.mat(Color("ffac32"), 0.03, 0.29, 1.0)
		for z: float in [0.558, 0.604]:
			k.push(Vector3(0, 0.066, z)).cyl(0.014, 0.008, 10, 0.002).pop()
		k.pop()

	for x: float in [-0.645, 0.645]:
		for z: float in [-0.645, 0.645]:
			k.mat(Color("bc713b"), 0.43, 0.50)
			k.box(Vector3(0.135, 0.028, 0.135), 0.012, Vector3(x, 0.039, z))
			k.mat(Color("a6afab"), 0.82, 0.37)
			k.bolt(Vector3(x, 0.049, z), Vector3.UP, 0.019)


static func _bordcomputer(k: MeshKit) -> void:
	# Lokale Bedienseite +Z, nach der Montage zum Bug (-Z) gerichtet.
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	k.mat(Color("46565c"), 0.62, 0.51)
	k.box(Vector3(0.61, 1.12, 0.325), 0.042, Vector3(0, -0.015, -0.0875))
	k.mat(Color("73817f"), 0.51, 0.53)
	k.box(Vector3(0.70, 0.115, 0.46), 0.022, Vector3(0, -0.5425, -0.005))
	k.mat(Color("2a373d"), 0.51, 0.58)
	k.box(Vector3(0.637, 0.075, 0.355), 0.018, Vector3(0, 0.5625, -0.0675))

	# Seitliche Schutzleisten mit eingezogenen Griffen.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("87938e"), 0.47, 0.52)
		k.box(Vector3(0.062, 0.945, 0.315), 0.020, Vector3(s * 0.311, 0.005, -0.066))
		k.mat(Color("246d74"), 0.39, 0.50)
		k.box(Vector3(0.066, 0.29, 0.325), 0.012, Vector3(s * 0.31, 0.296, -0.066))
		k.mat(Color("c5cec2"), 0.75, 0.39)
		for y: float in [-0.402, 0.415]:
			k.bolt(Vector3(s * 0.312, y, 0.092), Vector3.BACK, 0.012)
		k.mat(Color("273239"), 0.40, 0.63)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(s * 0.304, -0.36, 0.075),
			Vector3(s * 0.304, -0.33, 0.15),
			Vector3(s * 0.304, -0.14, 0.15),
			Vector3(s * 0.304, -0.11, 0.075)
		]), 3), 0.017, 8)

	# Geneigter Bildschirm mit dickem Stossrahmen.
	k.push(Vector3(0, 0.286, 0.083), Vector3(-13, 0, 0))
	k.mat(Color("26363d"), 0.44, 0.55)
	k.box(Vector3(0.59, 0.445, 0.135), 0.027)
	k.mat(Color("7f8c88"), 0.50, 0.47)
	k.push(Vector3(0, 0, 0.066))
	k.frame(MeshKit.round_rect(0.556, 0.410, 0.036, 3), MeshKit.round_rect(0.491, 0.336, 0.021, 3), 0.030)
	k.pop()
	k.mat(Color("101d22"), 0.17, 0.29, 0.09)
	k.box(Vector3(0.494, 0.341, 0.012), 0.005, Vector3(0, 0, 0.071))

	# Betriebsanzeige, Systemdiagramm und Messwertspalten.
	k.mat(Color("70dbc7"), 0.04, 0.27, 0.89)
	k.push(Vector3(-0.090, 0.127, 0.082)).label("SYS/04", 0.027).pop()
	k.box(Vector3(0.435, 0.005, 0.005), 0.0, Vector3(0, 0.096, 0.081))
	k.box(Vector3(0.004, 0.220, 0.005), 0.0, Vector3(0.045, -0.029, 0.081))
	for j: int in 7:
		var breite: float = 0.069 + 0.021 * float((j * 5 + 2) % 7)
		k.mat(Color("6bc9b7"), 0.04, 0.30, 0.78)
		if j == 5:
			k.mat(Color("f2aa43"), 0.02, 0.30, 0.95)
		k.box(Vector3(breite, 0.009, 0.005), 0.0, Vector3(-0.214 + breite * 0.5, 0.065 - j * 0.031, 0.081))
		k.box(Vector3(0.022, 0.009, 0.005), 0.0, Vector3(0.198, 0.065 - j * 0.031, 0.081))
	k.mat(Color("91e9cf"), 0.02, 0.28, 0.91)
	k.tube(PackedVector3Array([
		Vector3(0.065, -0.042, 0.083), Vector3(0.081, -0.042, 0.083),
		Vector3(0.097, 0.012, 0.083), Vector3(0.113, -0.081, 0.083),
		Vector3(0.13, 0.056, 0.083), Vector3(0.145, -0.035, 0.083),
		Vector3(0.164, -0.035, 0.083)
	]), 0.003, 6)
	k.mat(Color("f4aa43"), 0.03, 0.28, 0.98)
	for j: int in 3:
		k.box(Vector3(0.025, 0.013, 0.006), 0.002, Vector3(0.127 + j * 0.035, 0.127, 0.082))
	k.pop()

	# Auskragende Tastatur mit unterschiedlichen Funktionsgruppen.
	k.push(Vector3(0, -0.073, 0.141), Vector3(-14, 0, 0))
	k.mat(Color("263339"), 0.48, 0.56)
	k.box(Vector3(0.615, 0.064, 0.207), 0.014)
	k.mat(Color("657472"), 0.46, 0.51)
	k.box(Vector3(0.563, 0.018, 0.176), 0.006, Vector3(0, 0.034, 0))
	for row: int in 3:
		for col: int in 11:
			k.mat(Color("344348"), 0.19, 0.60)
			if col == 10:
				k.mat(Color("c97435"), 0.25, 0.52)
			elif row == 0 or col == 0:
				k.mat(Color("9ca9a2"), 0.26, 0.52)
			k.box(Vector3(0.041, 0.021, 0.033), 0.004, Vector3((col - 5) * 0.048, 0.05, -0.061 + row * 0.043))
	k.mat(Color("3c4c51"), 0.22, 0.59)
	k.box(Vector3(0.238, 0.021, 0.030), 0.004, Vector3(-0.01, 0.05, 0.065))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.091, 0.021, 0.030), 0.004, Vector3(s * 0.204, 0.05, 0.065))
	k.pop()

	# Wartungsklappe und separat eingefasste Anschlussleiste.
	k.mat(Color("667570"), 0.52, 0.51)
	k.box(Vector3(0.518, 0.289, 0.047), 0.014, Vector3(0, -0.318, 0.086))
	k.mat(Color("203037"), 0.42, 0.61)
	k.box(Vector3(0.465, 0.112, 0.022), 0.008, Vector3(0, -0.374, 0.116))
	for j: int in 4:
		_buchse(k, Vector3(-0.165 + j * 0.11, -0.374, 0.126), Vector3.BACK, 0.036)
	k.mat(Color("e0e2d4"), 0.09, 0.56)
	k.push(Vector3(0.101, -0.232, 0.115)).label("BC-12", 0.032).pop()
	k.mat(Color("253338"), 0.27, 0.67)
	for j: int in 4:
		k.box(Vector3(0.177, 0.009, 0.010), 0.002, Vector3(-0.12, -0.213 - j * 0.021, 0.111))
	k.pop()


static func _schlauchkupplung(k: MeshKit) -> void:
	# Durchgehender Kanal entlang X. Stecknippel links, Schiebehuelse rechts.
	k.push(Vector3.ZERO, Vector3(0, 0, -90))
	k.mat(Color("969f9e"), 0.84, 0.36)
	k.lathe(PackedVector2Array([
		Vector2(0.0140, -0.080), Vector2(0.0195, -0.080),
		Vector2(0.0220, -0.077), Vector2(0.0220, -0.068),
		Vector2(0.0190, -0.065), Vector2(0.0190, -0.058),
		Vector2(0.0230, -0.055), Vector2(0.0230, -0.046),
		Vector2(0.0195, -0.043), Vector2(0.0195, -0.034),
		Vector2(0.0270, -0.031), Vector2(0.0270, -0.018),
		Vector2(0.0240, -0.014), Vector2(0.0240, 0.043),
		Vector2(0.0290, 0.049), Vector2(0.0290, 0.074),
		Vector2(0.0260, 0.080), Vector2(0.0200, 0.080),
		Vector2(0.0180, 0.077), Vector2(0.0180, 0.050),
		Vector2(0.0140, 0.043), Vector2(0.0140, -0.080)
	]), 20)

	# Sechskant zum Gegenhalten, mit freier Bohrung.
	k.mat(Color("b49762"), 0.78, 0.41)
	k.push(Vector3(0, -0.021, 0), Vector3(90, 0, 0))
	k.frame(MeshKit.ngon(0.035, 6, 30.0), MeshKit.ngon(0.022, 6, 30.0), 0.020)
	k.pop()

	k.mat(Color("2a363a"), 0.13, 0.73)
	k.push(Vector3(0, -0.061, 0)).torus(0.0198, 0.0022, 20, 6).pop()
	k.push(Vector3(0, 0.066, 0)).torus(0.0292, 0.0020, 20, 6).pop()

	k.mat(Color("327e81"), 0.55, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0.0235, -0.008), Vector2(0.0320, -0.008),
		Vector2(0.0350, -0.004), Vector2(0.0350, 0.034),
		Vector2(0.0320, 0.040), Vector2(0.0280, 0.043),
		Vector2(0.0235, 0.043), Vector2(0.0235, -0.008)
	]), 20)
	k.mat(Color("40575a"), 0.46, 0.57)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30.0, 0))
		k.box(Vector3(0.006, 0.031, 0.0035), 0.001, Vector3(0, 0.015, 0.035))
		k.pop()
	k.mat(Color("dd8c3d"), 0.38, 0.48)
	k.push(Vector3(0, 0.049, 0)).torus(0.0295, 0.0025, 20, 6).pop()
	k.pop()


static func _kabelschelle(k: MeshKit) -> void:
	# Kabelachse X. Der freie Innenradius bleibt bei 35 mm.
	# Symmetrische Gesamthoehe erhaelt den Kabelmittelpunkt beim Rezentrieren.
	k.push(Vector3.ZERO, Vector3(0, 0, -90))
	k.mat(Color("283436"), 0.05, 0.82)
	k.lathe(PackedVector2Array([
		Vector2(0.0350, -0.0190), Vector2(0.0385, -0.0190),
		Vector2(0.0395, -0.0170), Vector2(0.0395, 0.0170),
		Vector2(0.0385, 0.0190), Vector2(0.0350, 0.0190),
		Vector2(0.0350, -0.0190)
	]), 28)
	k.mat(Color("879391"), 0.77, 0.40)
	k.lathe(PackedVector2Array([
		Vector2(0.0390, -0.0155), Vector2(0.0430, -0.0155),
		Vector2(0.0460, -0.0125), Vector2(0.0460, 0.0125),
		Vector2(0.0430, 0.0155), Vector2(0.0390, 0.0155),
		Vector2(0.0390, -0.0155)
	]), 28)
	k.pop()

	# Auflageflaeche unten bei Y = -0.046, Flanschbreite 0.14 m.
	k.mat(Color("69787a"), 0.71, 0.46)
	k.box(Vector3(0.045, 0.009, 0.14), 0.002, Vector3(0, -0.0415, 0))
	for s: float in [-1.0, 1.0]:
		k.mat(Color("879391"), 0.76, 0.42)
		_strebe(k, Vector3(0, -0.040, s * 0.049), Vector3(0, -0.018, s * 0.039), 0.030, 0.006, 0.0015)
		k.mat(Color("b0b9b3"), 0.84, 0.35)
		k.bolt(Vector3(0, -0.037, s * 0.059), Vector3.UP, 0.0065)

	# Farbmarkierung auf dem Scheitel des Buegels.
	k.mat(Color("d38035"), 0.37, 0.49)
	k.push(Vector3.ZERO, Vector3(0, 0, -90))
	k.push(Vector3.ZERO, Vector3(0, -164, 0))
	k.lathe(PackedVector2Array([
		Vector2(0.0452, -0.007),
		Vector2(0.0468, -0.007),
		Vector2(0.0468, 0.007),
		Vector2(0.0452, 0.007)
	]), 5, 38.0, 32.0)
	k.pop()
	k.pop()


static func _halterung(k: MeshKit) -> void:
	# Einteiliger orangefarbener Montagewinkel mit verstaerktem Innenradius.
	k.mat(Color("d96b26"), 0.43, 0.49)
	k.extrude(PackedVector2Array([
		Vector2(-0.070, -0.070),
		Vector2(0.064, -0.070),
		Vector2(0.070, -0.064),
		Vector2(0.070, -0.052),
		Vector2(-0.033, -0.052),
		Vector2(-0.043, -0.049),
		Vector2(-0.049, -0.043),
		Vector2(-0.052, -0.033),
		Vector2(-0.052, 0.070),
		Vector2(-0.064, 0.070),
		Vector2(-0.070, 0.064)
	]), 0.10, 0.0025)

	# Seitliche Knotenbleche lassen den Werkzeugzugang frei.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("b95221"), 0.47, 0.52)
		k.push(Vector3(0, 0, s * 0.041))
		k.extrude(PackedVector2Array([
			Vector2(-0.054, -0.054),
			Vector2(0.026, -0.054),
			Vector2(0.019, -0.042),
			Vector2(-0.042, 0.019),
			Vector2(-0.054, 0.026)
		]), 0.010, 0.0015)
		k.pop()

	# Zwei Schrauben auf senkrecht zueinander stehenden Montageflaechen.
	k.mat(Color("aeb6af"), 0.84, 0.35)
	k.bolt(Vector3(0.035, -0.052, 0), Vector3.UP, 0.012)
	k.bolt(Vector3(-0.052, 0.035, 0), Vector3.RIGHT, 0.012)

	# Kontrastmarkierung der mechanischen Schnittstelle.
	k.mat(Color("293236"), 0.24, 0.63)
	k.box(Vector3(0.003, 0.026, 0.074), 0.001, Vector3(-0.0695, 0.028, 0))
	k.mat(Color("ffe3a3"), 0.08, 0.53)
	k.push(Vector3(-0.0718, 0.028, 0), Vector3(0, -90, 0))
	k.label("IF-2", 0.016)
	k.pop()
	k.mat(Color("f5b04a"), 0.30, 0.48)
	for z: float in [-0.030, 0.030]:
		k.box(Vector3(0.015, 0.0025, 0.009), 0.0007, Vector3(0.053, -0.0515, z))

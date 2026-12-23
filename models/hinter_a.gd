extends RefCounted

# Die Konstruktion erfolgt in Millimetern, mit +Z zum Betrachter.
# Der zweite Durchgang setzt die exakten Aussenmasse und dreht nach -Z.
static func ids() -> PackedStringArray:
	return [
		"h_becher_brandt",
		"h_handschuh",
		"h_schweissbrille",
		"h_kalender",
		"h_modellkran",
		"h_fernglas",
		"h_kranschluessel",
		"h_stiefel",
		"h_radio",
		"h_loetkolben",
		"h_messgeraet",
		"h_sicherungsdose"
	]


static func build(id: String) -> MeshKit:
	var probe := MeshKit.new()
	var size := _make(probe, id)
	if size == Vector3.ZERO:
		return probe.recenter()
	var scale_factor := size / probe.aabb().size
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 180, 0), scale_factor)
	_make(k, id)
	k.pop()
	return k.recenter()


static func _make(k: MeshKit, id: String) -> Vector3:
	match id:
		"h_becher_brandt":
			_becher(k)
			return Vector3(0.09, 0.1, 0.12)
		"h_handschuh":
			_handschuh(k)
			return Vector3(0.16, 0.3, 0.07)
		"h_schweissbrille":
			_brille(k)
			return Vector3(0.18, 0.08, 0.1)
		"h_kalender":
			_kalender(k)
			return Vector3(0.2, 0.28, 0.03)
		"h_modellkran":
			_kran(k)
			return Vector3(0.22, 0.3, 0.12)
		"h_fernglas":
			_fernglas(k)
			return Vector3(0.17, 0.14, 0.07)
		"h_kranschluessel":
			_schluessel(k)
			return Vector3(0.08, 0.14, 0.02)
		"h_stiefel":
			_stiefel(k)
			return Vector3(0.2, 0.28, 0.3)
		"h_radio":
			_radio(k)
			return Vector3(0.26, 0.17, 0.12)
		"h_loetkolben":
			_loetkolben(k)
			return Vector3(0.2, 0.12, 0.09)
		"h_messgeraet":
			_messgeraet(k)
			return Vector3(0.13, 0.18, 0.07)
		"h_sicherungsdose":
			_dose(k)
			return Vector3(0.1, 0.05, 0.1)
	return Vector3.ZERO


static func _wire(k: MeshKit, points: PackedVector3Array, radius: float, sides: int = 6) -> void:
	k.tube(points, radius, sides)


static func _rod(k: MeshKit, a: Vector3, b: Vector3, radius: float, sides: int = 8) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(radius, a.distance_to(b), sides, 0.0)
	k.pop()


static func _disc(k: MeshKit, pos: Vector3, radius: float, depth: float, sides: int = 16, bevel: float = 0.5) -> void:
	k.push_dir(pos, Vector3.BACK)
	k.cyl(radius, depth, sides, bevel)
	k.pop()


static func _ring(k: MeshKit, pos: Vector3, radius: float, thickness: float, segments: int = 16, sides: int = 6) -> void:
	k.push_dir(pos, Vector3.BACK)
	k.torus(radius, thickness, segments, sides)
	k.pop()


static func _print(k: MeshKit, pos: Vector3, text: String, height: float) -> void:
	k.push(pos)
	k.label(text, height)
	k.pop()


static func _patch(k: MeshKit, pos: Vector3, width: float, height: float, angle: float = 0.0) -> void:
	k.push(pos, Vector3(0, 0, angle), Vector3(width, height, 1))
	k.extrude(PackedVector2Array([
		Vector2(-0.49, -0.12), Vector2(-0.32, -0.42),
		Vector2(0.08, -0.49), Vector2(0.21, -0.28),
		Vector2(0.47, -0.19), Vector2(0.39, 0.16),
		Vector2(0.13, 0.46), Vector2(-0.15, 0.31),
		Vector2(-0.31, 0.41), Vector2(-0.46, 0.16)
	]), 1.3, 0.0)
	k.pop()


# Zwei durchgehend verbundene Wandschalen mit derselben eingedrueckten Stelle.
static func _cup_point(angle: float, y: float, radius: float) -> Vector3:
	var d := wrapf(angle - 0.80, -PI, PI)
	var dent := 7.5 * exp(-d * d * 8.5 - pow((y - 39.0) / 17.0, 2.0))
	var r := radius - dent
	return Vector3(cos(angle) * r, y, sin(angle) * r)


static func _cup_wall(k: MeshKit, inner: bool) -> void:
	var levels := PackedFloat32Array([5, 14, 25, 35, 44, 54, 68, 84, 96])
	var previous := PackedInt32Array()
	for j: int in levels.size():
		var y := levels[j]
		var radius := 41.0 + y * 0.019
		if inner:
			radius -= 2.1
		var row := PackedInt32Array()
		for i: int in 29:
			var a := TAU * float(i) / 28.0
			var p := _cup_point(a, y, radius)
			var tangent := _cup_point(a + 0.01, y, radius) - _cup_point(a - 0.01, y, radius)
			var up := _cup_point(a, y + 0.2, radius + 0.0038) - _cup_point(a, y - 0.2, radius - 0.0038)
			var n := up.cross(tangent).normalized()
			if inner:
				n = -n
			row.push_back(k.vert(p, n))
		if j > 0:
			for i: int in 28:
				k.quad(previous[i], previous[i + 1], row[i + 1], row[i])
		previous = row


static func _becher(k: MeshKit) -> void:
	var enamel := Color("e3e0d6")
	var blue := Color("2f5f8f")
	k.mat(enamel, 0.12, 0.34)
	_cup_wall(k, false)
	k.mat(Color("d4cdbd"), 0.1, 0.48)
	_cup_wall(k, true)
	k.mat(enamel, 0.15, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(0, 2), Vector2(32, 2), Vector2(34, 0),
		Vector2(38, 0), Vector2(40, 1), Vector2(41.2, 5.2),
		Vector2(38.9, 6), Vector2(0, 6)
	]), 24)
	k.mat(blue, 0.22, 0.31)
	k.lathe(PackedVector2Array([
		Vector2(42.4, 91), Vector2(43.6, 92), Vector2(43.8, 95),
		Vector2(45, 96.5), Vector2(45, 98.4), Vector2(43.8, 100),
		Vector2(41.2, 100), Vector2(40, 98.4), Vector2(40.3, 94.5),
		Vector2(41.1, 93), Vector2(42.4, 91)
	]), 24)

	# Der Henkel sitzt leicht aus der Achse, damit die Ritzung frei bleibt.
	k.push(Vector3.ZERO, Vector3(0, 17, 0))
	k.mat(enamel, 0.14, 0.38)
	var handle := PackedVector3Array([
		Vector3(0, 80, -39), Vector3(0, 82, -54),
		Vector3(0, 76, -67), Vector3(0, 62, -72),
		Vector3(0, 43, -70), Vector3(0, 28, -60),
		Vector3(0, 24, -39)
	])
	k.tube(MeshKit.smooth_points(handle, 3), 5, 8)
	for y: float in [24.0, 80.0]:
		k.push(Vector3(0, y, -41))
		k.ellipsoid(Vector3(10, 8, 4), 10, 5)
		k.pop()
	k.pop()

	# Schwarzer, eingetrockneter Kaffee mit einem ungleich breiten Satzrand.
	k.mat(Color("211b17"), 0.0, 0.96)
	k.push(Vector3(0, 6.7, 0))
	k.cyl(38.7, 1.7, 24, 0.3)
	k.pop()
	k.mat(Color("443226"), 0.0, 0.92)
	k.lathe(PackedVector2Array([
		Vector2(38.6, 7.1), Vector2(39.1, 12.5),
		Vector2(38.2, 11.6), Vector2(36.8, 7.6)
	]), 24)
	k.mat(Color("302a24"), 0.1, 0.75)
	k.push(Vector3(-5, 0, 0), Vector3(0, -7, 0))
	_wire(k, PackedVector3Array([
		Vector3(-6, 41, 41.6), Vector3(-6, 64, 42.1),
		Vector3(1, 64, 42.3), Vector3(6, 61, 41.9),
		Vector3(6, 57, 41.8), Vector3(1, 53, 42.2),
		Vector3(-5, 53, 41.9)
	]), 0.85, 5)
	_wire(k, PackedVector3Array([
		Vector3(0, 53, 42.2), Vector3(7, 50, 41.8),
		Vector3(7, 45, 41.6), Vector3(2, 41, 42),
		Vector3(-6, 41, 41.6)
	]), 0.85, 5)
	k.pop()
	k.mat(Color("262729"), 0.65, 0.67)
	k.push(Vector3.ZERO, Vector3(0, -29, 0))
	_patch(k, Vector3(0, 87, 42.7), 9, 11, -18)
	_patch(k, Vector3(3, 94, 43.6), 7, 5, 12)
	k.pop()
	k.push(Vector3.ZERO, Vector3(0, 68, 0))
	_patch(k, Vector3(0, 19, 41.4), 6, 4, 24)
	k.pop()


static func _handschuh(k: MeshKit) -> void:
	var leather := Color("8a5a35")
	var seam := Color("3a2a20")
	k.mat(leather, 0.0, 0.89)
	k.extrude(PackedVector2Array([
		Vector2(-76, 0), Vector2(-36, 3), Vector2(20, 1),
		Vector2(65, 5), Vector2(56, 73), Vector2(45, 108),
		Vector2(-50, 111), Vector2(-65, 74)
	]), 48, 6)
	k.mat(Color("694127"), 0.0, 0.94)
	k.push(Vector3(-5, 5, 0), Vector3(0, 0, 2))
	k.box(Vector3(142, 11, 51), 3)
	k.pop()
	k.mat(seam, 0.0, 0.97)
	k.push(Vector3(-5, 0, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(123, 30, 12, 3), 2, 0.4)
	k.pop()

	k.mat(leather, 0.0, 0.86)
	k.push(Vector3(-6, 151, 0), Vector3(0, 0, -3))
	k.ellipsoid(Vector3(61, 74, 29), 16, 9)
	k.pop()
	k.mat(Color("76482b"), 0.0, 0.91)
	k.push(Vector3(-6, 102, 0))
	k.box(Vector3(107, 19, 53), 7)
	k.pop()

	var lengths := PackedFloat32Array([62, 83, 91, 79])
	var roots := PackedFloat32Array([-51, -24, 4, 32])
	var radii := PackedFloat32Array([13.2, 15, 15.4, 14.5])
	for i: int in 4:
		var x := roots[i]
		var length := lengths[i]
		var r := radii[i]
		var drift := (float(i) - 1.5) * 3.2
		var path := PackedVector3Array([
			Vector3(x * 0.91, 184, 0),
			Vector3(x, 202, 0),
			Vector3(x + drift * 0.4, 202 + length * 0.45, 3),
			Vector3(x + drift, 202 + length * 0.78, 10),
			Vector3(x + drift * 1.2, 202 + length * 0.94, 20),
			Vector3(x + drift * 1.2, 202 + length, 25)
		])
		k.mat(leather, 0.0, 0.88)
		k.tube(path, r, 9, true, PackedFloat32Array([
			r * 1.15, r * 1.08, r, r * 0.94, r * 0.76, r * 0.41
		]))
		k.mat(Color("674229"), 0.0, 0.94)
		_wire(k, PackedVector3Array([
			path[1] + Vector3(-r * 0.8, 0, r * 0.6),
			path[2] + Vector3(-r * 0.78, 0, r * 0.65),
			path[3] + Vector3(-r * 0.72, 0, r * 0.62),
			path[4] + Vector3(-r * 0.55, 0, r * 0.52)
		]), 1.25, 5)

	# Linker Handschuh, Handflaeche nach vorn.
	k.mat(leather, 0.0, 0.87)
	k.tube(PackedVector3Array([
		Vector3(22, 127, 6), Vector3(42, 145, 12),
		Vector3(58, 161, 17), Vector3(72, 182, 22),
		Vector3(78, 200, 28), Vector3(76, 207, 32)
	]), 18, 10, true, PackedFloat32Array([28, 25, 21, 18, 15, 8]))
	k.mat(seam, 0.0, 0.94)
	_wire(k, PackedVector3Array([
		Vector3(7, 125, 29), Vector3(21, 139, 34),
		Vector3(32, 156, 35), Vector3(46, 169, 34),
		Vector3(57, 178, 33)
	]), 1.8)
	k.mat(Color("ab8053"), 0.0, 0.89)
	for i: int in 11:
		var x := -57.0 + float(i) * 10.1
		_rod(k, Vector3(x, 94, 26.9), Vector3(x + 5.5, 96, 27.1), 0.95, 5)
	for i: int in 7:
		var y := 14.0 + float(i) * 10.0
		_rod(k, Vector3(-66 + y * 0.12, y, 24.7), Vector3(-65 + y * 0.12, y + 5, 24.7), 0.95, 5)

	k.mat(Color("5b3825"), 0.0, 0.96)
	_patch(k, Vector3(-23, 154, 28), 34, 37, 19)
	k.mat(Color("32251d"), 0.0, 0.99)
	_patch(k, Vector3(-25, 156, 29.1), 24, 27, -8)
	_patch(k, Vector3(-37, 172, 25), 9, 11, 34)
	_patch(k, Vector3(13, 55, 24.5), 19, 15, -16)
	k.mat(Color("201c19"), 0.0, 0.98)
	_patch(k, Vector3(12, 56, 25.6), 10, 9, 12)
	k.mat(Color("b5652f"), 0.0, 0.85)
	k.box(Vector3(21, 12, 2), 0.7, Vector3(41, 17, 25))
	k.mat(seam)
	_print(k, Vector3(41, 17, 26.7), "L", 8)


static func _brille(k: MeshKit) -> void:
	var rubber := Color("2f3235")
	var brass := Color("b5652f")
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(40 * s, 0, 0), Vector3(0, s * 5, 0))
		k.mat(rubber, 0.12, 0.74)
		k.push_dir(Vector3.ZERO, Vector3.BACK)
		k.lathe(PackedVector2Array([
			Vector2(28, -21), Vector2(34, -22), Vector2(38, -18),
			Vector2(36, -10), Vector2(35, 5), Vector2(36, 10),
			Vector2(35, 15), Vector2(29, 16), Vector2(28, 10),
			Vector2(27, -14), Vector2(28, -21)
		]), 20)
		k.pop()
		k.mat(Color("182724"), 0.32, 0.18)
		_disc(k, Vector3(0, 0, 12), 29.5, 4, 20, 0.8)
		k.mat(Color("414344"), 0.68, 0.47)
		_ring(k, Vector3(0, 0, 16), 32.5, 3.6, 20, 6)
		k.mat(brass, 0.65, 0.55)
		_ring(k, Vector3(0, 0, 14.7), 28.6, 1.15, 20, 5)
		for j: int in 12:
			k.push(Vector3.ZERO, Vector3(0, 0, j * 30))
			k.mat(Color("242729"), 0.4, 0.67)
			k.box(Vector3(3, 4, 7), 0.0, Vector3(0, 35, 13))
			k.pop()
		k.mat(Color("365048"), 0.3, 0.23)
		_wire(k, PackedVector3Array([
			Vector3(-19, 13, 14.65), Vector3(-13, 19, 14.65),
			Vector3(-5, 22, 14.65)
		]), 0.75, 4)
		k.pop()

		k.mat(Color("704832"), 0.0, 0.91)
		k.push(Vector3(s * 77, 0, -20), Vector3(0, s * 77, 0))
		k.extrude(PackedVector2Array([
			Vector2(-22, -27), Vector2(12, -30), Vector2(28, -15),
			Vector2(30, 16), Vector2(13, 29), Vector2(-22, 26)
		]), 5, 1.5)
		k.mat(brass, 0.65, 0.55)
		for y: float in [-18.0, 18.0]:
			_disc(k, Vector3(-8, y, 3.1), 3.3, 2, 8, 0.3)
		k.pop()

	k.mat(Color("72452b"), 0.1, 0.82)
	_wire(k, PackedVector3Array([
		Vector3(-11, 8, 1), Vector3(-6, 14, 4),
		Vector3(4, 13, 4), Vector3(11, 7, 1)
	]), 5, 8)
	k.mat(brass, 0.65, 0.56)
	for s: float in [-1.0, 1.0]:
		_disc(k, Vector3(9 * s, 9, 8), 3, 3, 8, 0.4)

	# Das Gummiband haengt hinter den Fassungen in einem flachen Bogen.
	k.mat(Color("272a29"), 0.0, 0.95)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(72 * s, -3, -54), Vector3(0, s * 39, 0))
		k.box(Vector3(8, 23, 49), 2.8)
		k.pop()
	k.push(Vector3(0, -5, -73), Vector3(0, 0, -4))
	k.box(Vector3(125, 24, 6), 2)
	k.mat(Color("77766a"), 0.0, 0.95)
	k.box(Vector3(98, 16, 1.5), 0.6, Vector3(0, 0, -3.4))
	k.mat(Color("232622"), 0.0, 0.94)
	k.push(Vector3(0, 0, -4.8), Vector3(0, 180, 0))
	k.label("NICHT LEIHEN", 8.4)
	k.pop()
	k.pop()


static func _kalender(k: MeshKit) -> void:
	var paper := Color("e6dcc0")
	var red := Color("c8443a")
	k.mat(Color("737570"), 0.68, 0.66)
	k.extrude(MeshKit.round_rect(200, 280, 9, 3), 4, 1.1)
	k.mat(Color("4a4b46"), 0.63, 0.7)
	_disc(k, Vector3(0, 122, 2.6), 7.5, 2.5, 12, 0.5)
	k.mat(Color("a7a397"), 0.73, 0.55)
	_ring(k, Vector3(0, 122, 4), 7, 1.5, 14, 5)

	k.mat(Color("b9a883"), 0.0, 0.94)
	k.box(Vector3(184, 222, 15), 2, Vector3(0, -13, 9.3))
	for i: int in 5:
		k.mat(Color("d4c49f") if i % 2 == 0 else Color("c6b58f"), 0.0, 0.95)
		k.box(Vector3(183 - i * 0.6, 218 - i * 0.8, 1.6), 0.35,
			Vector3(sin(float(i)) * 0.8, -14 + i * 0.55, 17.2 + i * 1.6))
	k.mat(paper, 0.0, 0.91)
	k.push(Vector3(0, 0, 25))
	k.extrude(PackedVector2Array([
		Vector2(-90, -120), Vector2(57, -120),
		Vector2(90, -87), Vector2(90, 94), Vector2(-90, 94)
	]), 1.8, 0.4)
	k.pop()

	# Ein noch an der Falz haengendes, zurueckgeschlagenes Papiereck.
	k.mat(Color("ae9e7a"), 0.0, 0.95)
	k.push(Vector3(0, 0, 26.4))
	k.extrude(PackedVector2Array([
		Vector2(56, -120), Vector2(90, -86), Vector2(54, -84)
	]), 1, 0.0)
	k.pop()
	k.mat(Color("f0e5c7"), 0.0, 0.88)
	k.push(Vector3(0, 0, 27.6))
	k.extrude(PackedVector2Array([
		Vector2(57, -119), Vector2(89, -87), Vector2(57, -87)
	]), 1.2, 0.2)
	k.pop()
	k.mat(Color("9a8b6a"), 0.0, 0.93)
	_rod(k, Vector3(57, -119, 28.3), Vector3(89, -87, 28.3), 0.65, 5)

	k.mat(red, 0.0, 0.72)
	k.box(Vector3(162, 3, 1.2), 0.0, Vector3(0, 55, 26.6))
	k.box(Vector3(162, 1.6, 1.2), 0.0, Vector3(0, -79, 26.6))
	# Eine breite, gedruckte Eins mit Fuss und eine schraeg geschnittene Sieben.
	k.push(Vector3(0, 0, 26.8))
	k.extrude(PackedVector2Array([
		Vector2(-66, 19), Vector2(-41, 40), Vector2(-24, 40),
		Vector2(-24, -45), Vector2(-9, -45), Vector2(-9, -58),
		Vector2(-64, -58), Vector2(-64, -45), Vector2(-45, -45),
		Vector2(-45, 16), Vector2(-58, 6)
	]), 1.2, 0.0)
	k.extrude(PackedVector2Array([
		Vector2(1, 40), Vector2(69, 40), Vector2(69, 24),
		Vector2(34, -58), Vector2(11, -58), Vector2(48, 22),
		Vector2(1, 22)
	]), 1.2, 0.0)
	k.pop()
	k.mat(Color("897953"), 0.0, 0.85)
	for i: int in 15:
		k.box(Vector3(5, 1.2, 1), 0.0, Vector3(-77 + i * 11, 77, 26.5))

	k.mat(Color("797b74"), 0.72, 0.5)
	k.push(Vector3(0, 94, 15))
	k.box(Vector3(192, 22, 26), 3)
	k.pop()
	k.mat(Color("a5a397"), 0.67, 0.5)
	k.box(Vector3(183, 4, 3), 1, Vector3(0, 85, 28.1))
	for x: float in [-77.0, 77.0]:
		k.mat(Color("555951"), 0.8, 0.57)
		_disc(k, Vector3(x, 96, 28.5), 5, 3, 10, 0.6)
		k.mat(Color("292d2a"), 0.45, 0.76)
		k.box(Vector3(6, 1.2, 1), 0.0, Vector3(x, 96, 30.3))


static func _kran(k: MeshKit) -> void:
	var steel := Color("a9a49a")
	var copper := Color("c27a4a")
	k.mat(Color("777a75"), 0.74, 0.64)
	k.box(Vector3(220, 8, 120), 2.3, Vector3(0, 4, 0))
	k.mat(steel, 0.76, 0.53)
	for z: float in [-54.0, 54.0]:
		k.box(Vector3(215, 8, 5), 1.5, Vector3(0, 9, z))
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var foot := Vector3(s * 92, 12, t * 43)
			var elbow := Vector3(s * 82, 133, t * 28)
			var top := Vector3(s * 77, 251, t * 17)
			if s > 0 and t > 0:
				elbow += Vector3(-9, 1, 7)
			k.mat(steel, 0.75, 0.52)
			_wire(k, PackedVector3Array([foot, elbow, top]), 3.7, 8)
			k.mat(Color("8e8d83"), 0.76, 0.64)
			k.box(Vector3(21, 8, 17), 1.5, foot)
			k.mat(copper, 0.74, 0.54)
			_wire(k, PackedVector3Array([
				foot + Vector3(0, 7, 0),
				Vector3(s * 84, 122, -t * 29),
				top
			]), 1.8, 5)
		k.mat(steel, 0.72, 0.56)
		_rod(k, Vector3(s * 82, 132, -30), Vector3(s * 82, 132, 30), 2.4, 6)
		_rod(k, Vector3(s * 77, 251, -22), Vector3(s * 77, 251, 22), 3.1, 6)

	for z: float in [-18.0, 18.0]:
		k.mat(steel, 0.78, 0.48)
		_rod(k, Vector3(-104, 251, z), Vector3(104, 251, z), 3.7, 8)
		_rod(k, Vector3(-100, 292, z), Vector3(100, 292, z), 3.1, 8)
		k.mat(copper, 0.75, 0.52)
		var zig := PackedVector3Array()
		for j: int in 9:
			zig.push_back(Vector3(-100 + j * 25, 251 if j % 2 == 0 else 292, z))
		_wire(k, zig, 2.2, 6)
	for x: float in [-100.0, 0.0, 100.0]:
		k.mat(steel, 0.76, 0.54)
		_rod(k, Vector3(x, 292, -18), Vector3(x, 292, 18), 2.8, 6)

	# Gebogener Draht an der Trommel dient gleichzeitig als Kurbel.
	k.mat(Color("626865"), 0.72, 0.55)
	k.box(Vector3(40, 12, 47), 2.5, Vector3(22, 247, 0))
	k.mat(copper, 0.76, 0.48)
	_disc(k, Vector3(22, 232, 0), 11, 35, 12, 1)
	k.mat(steel, 0.8, 0.48)
	for z: float in [-18.0, 18.0]:
		_disc(k, Vector3(22, 232, z), 14, 3, 12, 0.5)
	k.mat(copper, 0.76, 0.52)
	_wire(k, PackedVector3Array([
		Vector3(22, 232, 18), Vector3(22, 232, 32),
		Vector3(39, 229, 33), Vector3(40, 229, 47)
	]), 2.4, 6)
	k.mat(Color("684231"), 0.1, 0.83)
	_rod(k, Vector3(40, 229, 38), Vector3(40, 229, 51), 4, 8)

	k.mat(Color("4e4437"), 0.0, 0.95)
	_wire(k, PackedVector3Array([
		Vector3(30, 231, 2), Vector3(30, 196, 2),
		Vector3(28, 143, 4), Vector3(28, 119, 4)
	]), 1.05, 5)
	k.mat(Color("76746b"), 0.8, 0.57)
	_disc(k, Vector3(28, 115, 4), 7, 9, 10, 0.7)
	k.mat(copper, 0.75, 0.5)
	var hook := PackedVector3Array([
		Vector3(28, 112, 4), Vector3(27, 105, 4),
		Vector3(19, 98, 4), Vector3(19, 88, 4),
		Vector3(27, 83, 4), Vector3(36, 87, 4),
		Vector3(39, 95, 4)
	])
	k.tube(MeshKit.smooth_points(hook, 2), 2.7, 7)
	k.mat(Color("3f8fbf"), 0.28, 0.7)
	k.box(Vector3(32, 2, 13), 0.6, Vector3(-58, 8.7, 35))


static func _fernglas(k: MeshKit) -> void:
	var body := Color("3a3d40")
	var gold := Color("d9b44a")
	k.push(Vector3.ZERO, Vector3(12, 0, 0))
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 42, 0, 0))
		k.mat(body, 0.08, 0.83)
		k.lathe(PackedVector2Array([
			Vector2(0, -59), Vector2(18, -59), Vector2(22, -56),
			Vector2(22, -38), Vector2(25, -33), Vector2(28, -24),
			Vector2(30, 5), Vector2(32, 27), Vector2(32, 51),
			Vector2(33, 54), Vector2(33, 62), Vector2(29, 64),
			Vector2(26, 63), Vector2(26, 52), Vector2(0, 52)
		]), 18)
		k.mat(Color("202426"), 0.13, 0.7)
		k.push(Vector3(0, -56, 0))
		k.cyl(23, 14, 16, 2)
		k.pop()
		k.mat(Color("203537"), 0.37, 0.16)
		k.push(Vector3(0, 56, 0))
		k.cyl(26.5, 3, 18, 0.7)
		k.pop()
		k.mat(gold, 0.52, 0.51)
		k.push(Vector3(0, 44, 0))
		k.cyl(32.8, 3.5, 18, 0.6)
		k.pop()
		k.mat(Color("272b2e"), 0.1, 0.88)
		for j: int in 5:
			k.push(Vector3(0, -23 + j * 9, 0))
			k.cyl(30.4 + j * 0.45, 3.2, 16, 0.0)
			k.pop()
		if s < 0:
			k.mat(Color("98b4aa"), 0.24, 0.31)
			_wire(k, PackedVector3Array([
				Vector3(-21, 58.2, -13), Vector3(-11, 58.2, -9),
				Vector3(-5, 58.2, -1), Vector3(3, 58.2, 2),
				Vector3(4, 58.2, 10), Vector3(14, 58.2, 21)
			]), 0.85, 5)
			_wire(k, PackedVector3Array([
				Vector3(-5, 58.2, -1), Vector3(-13, 58.2, 6),
				Vector3(-17, 58.2, 16)
			]), 0.65, 5)
			_wire(k, PackedVector3Array([
				Vector3(3, 58.2, 2), Vector3(11, 58.2, -5),
				Vector3(23, 58.2, -7)
			]), 0.65, 5)
		k.pop()

	k.mat(Color("4e5353"), 0.6, 0.57)
	k.box(Vector3(59, 43, 26), 5, Vector3(0, -6, 0))
	k.mat(Color("25292b"), 0.2, 0.76)
	k.push(Vector3(0, 1, 0))
	k.cyl(15, 66, 14, 2)
	k.pop()
	k.mat(Color("636866"), 0.55, 0.5)
	k.push(Vector3(0, 8, 0))
	k.cyl(18, 23, 14, 1.5)
	k.pop()
	k.mat(gold, 0.45, 0.57)
	k.box(Vector3(3, 13, 2), 0.4, Vector3(0, 9, 18))

	# Zwei Gruppen aus vier senkrechten Kerben und einem Querstrich.
	k.mat(Color("777a70"), 0.18, 0.85)
	for group: int in 2:
		var x0 := -55.0 + group * 17.0
		for i: int in 4:
			var x := x0 + i * 3.2
			var z := sqrt(32.0 * 32.0 - pow(x + 42.0, 2.0))
			_rod(k, Vector3(x, 26, z + 0.55), Vector3(x + 0.7, 37, z + 0.55), 0.7, 4)
		var a := x0 - 0.5
		var b := x0 + 10.5
		_wire(k, PackedVector3Array([
			Vector3(a, 27, sqrt(1024.0 - pow(a + 42.0, 2.0)) + 1.1),
			Vector3((a + b) * 0.5, 32, sqrt(1024.0 - pow((a + b) * 0.5 + 42.0, 2.0)) + 1.1),
			Vector3(b, 36, sqrt(1024.0 - pow(b + 42.0, 2.0)) + 1.1)
		]), 0.75, 4)
	k.pop()

	k.mat(Color("302e27"), 0.0, 0.93)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(73 * s, -15, 0))
		k.box(Vector3(10, 18, 12), 2)
		k.pop()
	var strap := PackedVector3Array([
		Vector3(-74, -12, 1), Vector3(-82, -32, 3),
		Vector3(-80, -53, 2), Vector3(-52, -64, 0),
		Vector3(-14, -67, -4), Vector3(24, -68, -3),
		Vector3(62, -60, 2), Vector3(81, -41, 3),
		Vector3(74, -12, 1)
	])
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.45))
	k.tube(strap, 4.5, 6)
	k.pop()


static func _key(k: MeshKit, length: float, index: int) -> void:
	var brass := Color("b8a06a")
	var steel := Color("999b91")
	k.mat(brass if index % 2 == 0 else steel, 0.77, 0.55)
	var r := 10.5 + float(index % 3)
	if index == 1 or index == 4:
		k.frame(MeshKit.round_rect(22, 22, 5, 3), MeshKit.round_rect(11, 10, 3, 3), 3.8)
	else:
		k.frame(MeshKit.ngon(r, 16), MeshKit.ngon(5.5, 16), 3.8)
	var end := -length
	var notch := 2.5 + index * 0.6
	k.push(Vector3(0, 0, 0.2))
	k.extrude(PackedVector2Array([
		Vector2(-4.5, -8), Vector2(4.5, -8),
		Vector2(4.5, -15), Vector2(3.2, -18),
		Vector2(3.2, end + 21), Vector2(8.5, end + 21),
		Vector2(8.5, end + 16), Vector2(notch, end + 16),
		Vector2(notch, end + 12), Vector2(9, end + 12),
		Vector2(9, end + 7), Vector2(5.2, end + 7),
		Vector2(5.2, end + 3), Vector2(7.5, end + 3),
		Vector2(7.5, end), Vector2(-2, end),
		Vector2(-4.5, end + 4)
	]), 3.1, 0.45)
	k.pop()
	k.mat(Color("6e6146"), 0.54, 0.68)
	k.box(Vector3(1.3, length - 26, 1.2), 0.0, Vector3(-1.6, -length * 0.5 - 3, 1.9))
	if index == 2:
		k.mat(Color("d1bc83"), 0.81, 0.37)
		k.box(Vector3(2.2, 11, 1.3), 0.0, Vector3(-0.5, end + 7, 2.1))
	else:
		k.mat(Color("805035"), 0.28, 0.91)
		_patch(k, Vector3(0, -10, 2.2), 6, 4, index * 19.0)


static func _schluessel(k: MeshKit) -> void:
	var angles := PackedFloat32Array([-21, -11, 1, 13, 24])
	var lengths := PackedFloat32Array([75, 91, 106, 85, 67])
	for i: int in 5:
		var a := deg_to_rad(angles[i])
		k.push(Vector3(sin(a) * 17, 34 - cos(a) * 17, -6 + i * 2.7),
			Vector3(0, 0, angles[i]))
		_key(k, lengths[i], i)
		k.pop()

	k.mat(Color("a89872"), 0.83, 0.52)
	_ring(k, Vector3(0, 34, 0), 18, 2.3, 24, 7)
	k.mat(Color("795037"), 0.4, 0.84)
	k.push_dir(Vector3(0, 34, 0.4), Vector3.BACK)
	k.torus(18.5, 2.35, 6, 5, 73)
	k.pop()

	# Die Marke haengt vor den Schluesseln an einem eigenen kleinen Ring.
	k.mat(Color("9c9b8e"), 0.71, 0.61)
	_ring(k, Vector3(-12, 16, 6), 6, 1.4, 12, 5)
	k.push(Vector3(-15, -6, 7.4), Vector3(0, 0, -10))
	k.mat(Color("8e918c"), 0.76, 0.55)
	_disc(k, Vector3.ZERO, 19.5, 2.6, 20, 0.7)
	k.mat(Color("3f8fbf"), 0.37, 0.61)
	_disc(k, Vector3(0, 0, 1.4), 17.5, 1.5, 20, 0.3)
	k.mat(Color("d7d2b7"), 0.26, 0.59)
	_print(k, Vector3(0, -2, 2.9), "02", 13)
	k.mat(Color("464c48"), 0.55, 0.69)
	_disc(k, Vector3(0, 13, 2.3), 2.5, 1.3, 10, 0.2)
	k.mat(Color("875039"), 0.3, 0.91)
	_patch(k, Vector3(-11, -10, 2.5), 6, 4, -20)
	k.pop()


static func _boot(k: MeshKit, side: float) -> void:
	var brown := Color("3b2f27")
	var sole := Color("242321")
	var steel := Color("8a8580")
	var outline := PackedVector2Array([
		Vector2(-37, -137), Vector2(-45, -104), Vector2(-43, -49),
		Vector2(-40, 3), Vector2(-46, 53), Vector2(-46, 99),
		Vector2(-39, 128), Vector2(-22, 143), Vector2(7, 148),
		Vector2(29, 140), Vector2(43, 122), Vector2(47, 86),
		Vector2(43, 41), Vector2(37, -4), Vector2(40, -67),
		Vector2(40, -119), Vector2(29, -141), Vector2(-17, -145)
	])
	k.mat(sole, 0.06, 0.91)
	k.push(Vector3(0, 18, 0), Vector3(90, 0, 0))
	k.extrude(outline, 25, 3)
	k.pop()
	k.mat(Color("484945"), 0.56, 0.68)
	for z: float in [-105.0, 77.0]:
		k.push(Vector3(0, 6, z), Vector3(90, 0, 0))
		k.extrude(MeshKit.round_rect(73, 65, 12, 2), 10, 1.4)
		k.pop()
	k.mat(Color("252625"), 0.24, 0.87)
	for z: float in [-122.0, -101.0, -80.0, 48.0, 73.0, 98.0, 121.0]:
		k.box(Vector3(74, 5, 9), 0.0, Vector3(0, 2.5, z))
	k.mat(Color("686a64"), 0.71, 0.56)
	k.box(Vector3(63, 4, 27), 1.1, Vector3(0, 5, -5))

	k.mat(brown, 0.0, 0.86)
	k.push(Vector3(0, 54, 23), Vector3(0, side * 2, 0))
	k.ellipsoid(Vector3(44, 41, 115), 14, 7)
	k.pop()
	k.push(Vector3(0, 0, -64), Vector3.ZERO, Vector3(1, 1, 1.37))
	k.lathe(PackedVector2Array([
		Vector2(0, 25), Vector2(36, 25), Vector2(42, 44),
		Vector2(43, 79), Vector2(37, 118), Vector2(36, 167),
		Vector2(40, 220), Vector2(43, 254), Vector2(42, 268),
		Vector2(35, 268), Vector2(33, 239), Vector2(31, 188),
		Vector2(0, 183)
	]), 14)
	k.mat(Color("211d1a"), 0.0, 0.98)
	k.push(Vector3(0, 194, 0))
	k.cyl(31, 5, 12, 0.0)
	k.pop()
	k.mat(Color("544337"), 0.0, 0.89)
	k.push(Vector3(0, 264, 0))
	k.torus(39, 5, 14, 5)
	k.pop()
	k.pop()

	# Die freigelegte Kappe ist vorne abgerundet und hinten gerade abgeschnitten.
	k.mat(steel, 0.84, 0.43)
	k.push(Vector3(0, 39, 80), Vector3.ZERO, Vector3(1, 0.83, 1.45))
	k.ellipsoid(Vector3(44, 47, 46), 14, 7)
	k.pop()
	k.mat(Color("685443"), 0.0, 0.86)
	k.push(Vector3(0, 81, 50), Vector3(-29, 0, 0))
	k.box(Vector3(79, 13, 35), 4)
	k.pop()
	k.mat(Color("2e251f"), 0.0, 0.91)
	k.push(Vector3(0, 155, -6), Vector3(-12, 0, 0))
	k.box(Vector3(46, 142, 16), 6)
	k.pop()

	k.mat(Color("685846"), 0.0, 0.88)
	for i: int in 5:
		var y := 104.0 + i * 26.0
		var z := 15.0 - i * 5.0
		var sign_x := -1.0 if i % 2 == 0 else 1.0
		_wire(k, PackedVector3Array([
			Vector3(-24 * sign_x, y, z),
			Vector3(0, y + 10, z + 4),
			Vector3(24 * sign_x, y + 20, z - 4)
		]), 2.7, 5)
		k.mat(steel, 0.72, 0.56)
		for s: float in [-1.0, 1.0]:
			_disc(k, Vector3(23 * s, y, z - 1), 4.7, 3, 7, 0.0)
		k.mat(Color("685846"), 0.0, 0.88)

	k.mat(Color("756148"), 0.0, 0.92)
	_wire(k, PackedVector3Array([
		Vector3(22, 228, -8), Vector3(34, 216, 7),
		Vector3(40, 179, 17), Vector3(38, 134, 31),
		Vector3(31, 101, 57), Vector3(36, 87, 79)
	]), 2.5, 5)
	_wire(k, PackedVector3Array([
		Vector3(-22, 228, -8), Vector3(-35, 207, 6),
		Vector3(-38, 165, 16), Vector3(-31, 139, 30),
		Vector3(-39, 117, 36)
	]), 2.5, 5)
	k.mat(Color("59493c"), 0.0, 0.91)
	k.push(Vector3(0, 262, -119))
	k.frame(MeshKit.round_rect(22, 33, 5, 2), MeshKit.round_rect(11, 20, 3, 2), 6)
	k.pop()


static func _stiefel(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(51 * s, 0, -s * 2), Vector3(0, s * 1.5, 0))
		_boot(k, s)
		k.pop()


static func _radio(k: MeshKit) -> void:
	var wood := Color("7a5a3a")
	var gold := Color("d9b44a")
	var metal := Color("73756d")
	k.mat(wood, 0.0, 0.79)
	for x: float in [-123.0, 123.0]:
		k.box(Vector3(14, 139, 107), 3, Vector3(x, 74, 0))
	for y: float in [11.0, 137.0]:
		k.box(Vector3(235, 13, 105), 2.5, Vector3(0, y, 0))
	k.mat(Color("674a31"), 0.0, 0.86)
	k.box(Vector3(231, 116, 10), 2, Vector3(0, 74, 43))
	k.mat(Color("8c8167"), 0.47, 0.69)
	k.box(Vector3(223, 108, 4), 1.5, Vector3(0, 74, 49))

	k.mat(Color("302f2a"), 0.15, 0.87)
	_disc(k, Vector3(-53, 74, 52), 49, 5, 24, 1)
	k.mat(Color("48443a"), 0.13, 0.91)
	_disc(k, Vector3(-53, 74, 55), 41, 3, 20, 1)
	k.mat(Color("a18d60"), 0.67, 0.55)
	_ring(k, Vector3(-53, 74, 55), 46, 3, 24, 6)
	k.mat(Color("252825"), 0.13, 0.8)
	_disc(k, Vector3(-53, 74, 57), 15, 5, 16, 1)
	k.mat(Color("777460"), 0.56, 0.68)
	for i: int in 9:
		var y := (float(i) - 4.0) * 9.0
		var width := 2.0 * sqrt(42.0 * 42.0 - y * y)
		k.box(Vector3(width, 2.5, 3), 0.0, Vector3(-53, 74 + y, 60))

	k.mat(Color("35372f"), 0.3, 0.65)
	k.box(Vector3(90, 39, 6), 2, Vector3(57, 100, 53))
	k.mat(Color("c2b486"), 0.1, 0.65)
	k.box(Vector3(81, 28, 2), 0.7, Vector3(57, 100, 56.7))
	k.mat(Color("4a4638"), 0.15, 0.75)
	for i: int in 17:
		k.box(Vector3(1.2, 9 if i % 4 == 0 else 5, 1.2), 0.0,
			Vector3(21 + i * 4.5, 104, 58.3))
	_print(k, Vector3(57, 93, 58.4), "88-108", 6)
	k.mat(Color("a34732"), 0.2, 0.6)
	k.box(Vector3(2, 24, 1.2), 0.0, Vector3(67, 100, 59.4))
	for x: float in [34.0, 82.0]:
		k.mat(Color("36352d"), 0.22, 0.63)
		_disc(k, Vector3(x, 49, 56), 17, 12, 16, 1.5)
		k.mat(gold, 0.52, 0.54)
		_disc(k, Vector3(x, 49, 62.5), 13.5, 3, 16, 0.7)
		k.mat(Color("453d30"), 0.15, 0.83)
		k.push(Vector3(x, 49, 64.7), Vector3(0, 0, -34 if x < 50 else 23))
		k.box(Vector3(2.3, 10, 1.2), 0.0, Vector3(0, 6, 0))
		k.pop()

	# Rueckwand fehlt. Die Spulen sitzen auf einem handgeschnittenen Traeger.
	k.mat(Color("465747"), 0.12, 0.79)
	k.box(Vector3(199, 6, 72), 1.5, Vector3(0, 27, -5))
	k.mat(metal, 0.65, 0.58)
	k.box(Vector3(77, 68, 39), 4, Vector3(-59, 65, 15))
	k.mat(Color("292b27"), 0.15, 0.82)
	_disc(k, Vector3(-59, 66, -8), 27, 12, 16, 2)
	for x: float in [10.0, 55.0]:
		k.mat(Color("39382f"), 0.1, 0.85)
		k.push(Vector3(x, 57, -19))
		k.cyl(12, 52, 12, 1.4)
		k.pop()
		k.mat(Color("b36a3c"), 0.75, 0.45)
		var winding := PackedVector3Array()
		for i: int in 41:
			var a := TAU * float(i) / 8.0
			winding.push_back(Vector3(x + 13 * cos(a), 38 + i * 0.87, -19 + 13 * sin(a)))
		k.tube(winding, 1.8, 5)
	k.mat(Color("9d4432"), 0.05, 0.75)
	_wire(k, PackedVector3Array([
		Vector3(-61, 60, -14), Vector3(-47, 39, -33),
		Vector3(-18, 40, -39), Vector3(0, 65, -38),
		Vector3(10, 77, -25)
	]), 2.6, 6)
	k.mat(Color("292b28"), 0.0, 0.88)
	_wire(k, PackedVector3Array([
		Vector3(55, 76, -20), Vector3(79, 91, -34),
		Vector3(99, 65, -37), Vector3(87, 33, -18)
	]), 2.5, 6)
	k.mat(gold, 0.1, 0.72)
	_wire(k, PackedVector3Array([
		Vector3(-87, 32, -15), Vector3(-89, 90, -34),
		Vector3(-20, 112, -30), Vector3(38, 104, -25),
		Vector3(56, 81, -20)
	]), 1.9, 5)

	k.mat(metal, 0.8, 0.49)
	k.push(Vector3(-92, 145, -23))
	k.cyl(7, 10, 10, 1)
	k.pop()
	_wire(k, PackedVector3Array([
		Vector3(-92, 148, -23), Vector3(-83, 162, -24),
		Vector3(-22, 168, -24), Vector3(51, 166, -21),
		Vector3(99, 169, -18)
	]), 1.55, 6)
	k.mat(Color("33332e"), 0.0, 0.86)
	for x: float in [-102.0, 102.0]:
		k.box(Vector3(27, 8, 74), 2, Vector3(x, 4, 0))


static func _loetkolben(k: MeshKit) -> void:
	var red := Color("b0453a")
	var steel := Color("8a9196")
	k.mat(Color("555c5e"), 0.74, 0.63)
	k.box(Vector3(155, 12, 87), 4, Vector3(-8, 6, 0))
	k.mat(steel, 0.72, 0.51)
	k.box(Vector3(148, 4, 80), 1.7, Vector3(-8, 13, 0))
	k.mat(Color("444746"), 0.54, 0.77)
	k.push(Vector3(-52, 17, 17), Vector3(90, 0, 0))
	k.frame(MeshKit.round_rect(53, 40, 6, 3), MeshKit.round_rect(45, 32, 4, 3), 7)
	k.pop()
	k.mat(Color("978342"), 0.0, 0.97)
	k.box(Vector3(43, 8, 30), 3, Vector3(-52, 18, 17))
	k.mat(Color("4a402b"), 0.0, 0.99)
	k.push(Vector3(-52, 22.7, 17), Vector3(-90, 0, 0))
	_patch(k, Vector3.ZERO, 25, 15, -15)
	k.mat(Color("2e2b23"), 0.0, 0.98)
	_patch(k, Vector3(1, 0, 1.1), 13, 7, 7)
	k.pop()

	k.mat(Color("646c6f"), 0.75, 0.59)
	_wire(k, PackedVector3Array([
		Vector3(18, 15, -24), Vector3(23, 32, -24),
		Vector3(20, 51, -23), Vector3(10, 61, -20)
	]), 4.5, 8)
	k.box(Vector3(33, 7, 25), 2, Vector3(18, 17, -23))
	k.mat(steel, 0.8, 0.55)
	for x: float in [8.0, 28.0]:
		k.push(Vector3(x, 21, -23))
		k.cyl(3.5, 3, 6, 0.5)
		k.pop()

	# Die lokale Y-Achse verlaeuft von der Spitze zum Kabelauslass.
	var axis := Vector3(0.84, 0.54, 0).normalized()
	k.push_dir(Vector3(-4, 65, -13), axis)
	k.mat(Color("666c6d"), 0.79, 0.51)
	var coil := PackedVector3Array()
	for i: int in 73:
		var a := TAU * float(i) / 12.0
		var radius := 11.0 + float(i) * 0.12
		coil.push_back(Vector3(radius * cos(a), -43 + i * 0.96, radius * sin(a)))
	k.tube(coil, 2.45, 6)
	k.mat(Color("424747"), 0.64, 0.69)
	k.push(Vector3(0, -40, 0))
	k.torus(11.5, 2.5, 14, 5)
	k.pop()

	k.mat(Color("272a29"), 0.3, 0.87)
	k.push(Vector3(0, 15, 0))
	k.cyl(9, 50, 14, 1.2)
	k.pop()
	k.mat(steel, 0.84, 0.43)
	k.push(Vector3(0, -24, 0))
	k.cyl(6.5, 45, 14, 0.8)
	k.pop()
	k.mat(Color("353532"), 0.52, 0.79)
	for y: float in [-8.0, -14.0, -20.0]:
		k.push(Vector3(0, y, 0))
		k.cyl(7.4, 2.8, 12, 0.3)
		k.pop()
	k.mat(Color("b8c2c1"), 0.94, 0.24)
	k.lathe(PackedVector2Array([
		Vector2(0, -76), Vector2(1.3, -75), Vector2(3.9, -62),
		Vector2(4.7, -57), Vector2(4.7, -45), Vector2(0, -44)
	]), 14)
	k.mat(red, 0.05, 0.64)
	k.lathe(PackedVector2Array([
		Vector2(0, 18), Vector2(13, 18), Vector2(17, 21),
		Vector2(17, 26), Vector2(13.5, 29), Vector2(13, 40),
		Vector2(15, 75), Vector2(14, 88), Vector2(11, 92),
		Vector2(0, 92)
	]), 16)
	k.mat(Color("602e27"), 0.05, 0.83)
	for y: float in [39.0, 47.0, 55.0, 63.0]:
		k.push(Vector3(0, y, 0))
		k.cyl(14.5 + (y - 39) * 0.04, 2.5, 14, 0.0)
		k.pop()
	k.mat(Color("292b29"), 0.0, 0.88)
	k.push(Vector3(0, 95, 0))
	k.cyl(9, 15, 12, 1, 5)
	k.pop()
	k.pop()

	k.mat(Color("282b29"), 0.0, 0.89)
	var cable := PackedVector3Array([
		Vector3(81, 120, -13), Vector3(94, 115, -12),
		Vector3(99, 92, -9), Vector3(98, 52, 1),
		Vector3(88, 25, 19), Vector3(60, 18, 30),
		Vector3(27, 18, 31), Vector3(4, 19, 24),
		Vector3(-8, 19, 34), Vector3(-1, 18, 42)
	])
	k.tube(MeshKit.smooth_points(cable, 2), 3.4, 7)
	k.mat(Color("343632"), 0.0, 0.83)
	k.push(Vector3(2, 18, 40), Vector3(0, 27, 0))
	k.box(Vector3(21, 11, 11), 3)
	k.pop()


static func _messgeraet(k: MeshKit) -> void:
	var black := Color("2a2e30")
	var gold := Color("d9b44a")
	k.mat(black, 0.08, 0.57)
	k.extrude(MeshKit.round_rect(130, 176, 12, 4), 47, 4)
	k.mat(Color("424748"), 0.19, 0.59)
	k.push(Vector3(0, 0, 23))
	k.frame(MeshKit.round_rect(124, 169, 10, 3), MeshKit.round_rect(117, 162, 7, 3), 4)
	k.pop()
	k.mat(Color("171b1c"), 0.1, 0.73)
	k.push(Vector3(0, 41, 25))
	k.extrude(MeshKit.round_rect(111, 73, 9, 3), 6, 1.5)
	k.pop()
	k.mat(Color("d5ccb2"), 0.0, 0.79)
	k.push(Vector3(0, 41, 28.4))
	k.extrude(MeshKit.round_rect(101, 63, 5, 3), 2, 0.6)
	k.pop()

	var pivot := Vector3(0, 13, 30.2)
	k.mat(Color("45463c"), 0.0, 0.78)
	var arc := PackedVector3Array()
	for i: int in 25:
		var a := deg_to_rad(-52.0 + i * 104.0 / 24.0)
		var d := Vector3(sin(a), cos(a), 0)
		arc.push_back(pivot + d * 49)
		var tick := 7.0 if i % 4 == 0 else 3.5
		_rod(k, pivot + d * 49, pivot + d * (49 + tick), 0.58, 4)
	_wire(k, arc, 0.65, 4)
	for i: int in 4:
		var a := deg_to_rad(-51.0 + i * 34.0)
		var p := pivot + Vector3(sin(a), cos(a), 0) * 40
		_print(k, p + Vector3(0, 0, 0.5), str(i * 10), 5)
	_print(k, Vector3(0, 27, 30.3), "V", 8)
	k.mat(Color("a44732"), 0.38, 0.54)
	var needle := Vector3(-0.27, 0.963, 0)
	_wire(k, PackedVector3Array([
		pivot - needle * 4 + Vector3(0, 0, 1.4),
		pivot + needle * 54 + Vector3(0, 0, 1.4)
	]), 0.95, 5)
	k.mat(Color("625f50"), 0.65, 0.47)
	_disc(k, Vector3(0, 13, 32.5), 5.5, 3, 12, 0.6)

	k.mat(Color("181d1e"), 0.12, 0.62)
	_disc(k, Vector3(0, -27, 25), 27, 5, 20, 0.8)
	k.mat(Color("515450"), 0.35, 0.58)
	_disc(k, Vector3(0, -27, 30), 21, 8, 16, 1.5)
	k.mat(Color("202426"), 0.08, 0.6)
	k.push(Vector3(0, -27, 35), Vector3(0, 0, -36))
	k.box(Vector3(13, 39, 12), 3.5)
	k.mat(gold, 0.24, 0.57)
	k.box(Vector3(3, 14, 1.5), 0.3, Vector3(0, 10, 6.4))
	k.pop()
	k.mat(Color("b7b7a4"), 0.12, 0.71)
	for i: int in 11:
		var a := deg_to_rad(-126.0 + i * 25.2)
		var d := Vector3(sin(a), cos(a), 0)
		var p := Vector3(0, -27, 24.6)
		_rod(k, p + d * 29, p + d * 33, 0.8, 4)
	k.mat(gold, 0.12, 0.67)
	_print(k, Vector3(-42, -24, 24.4), "V", 7)
	_print(k, Vector3(42, -24, 24.4), "A", 7)

	for s: float in [-1.0, 1.0]:
		var color := Color("a6382e") if s > 0 else Color("181b1c")
		var x := s * 34
		k.mat(Color("777a70"), 0.71, 0.53)
		_disc(k, Vector3(x, -66, 25), 11, 5, 14, 0.6)
		k.mat(color, 0.0, 0.75)
		_disc(k, Vector3(x, -66, 32), 8, 13, 12, 1)
		var lead := PackedVector3Array([
			Vector3(x, -66, 38), Vector3(x + s * 5, -77, 43),
			Vector3(s * 49, -86, 44), Vector3(s * 58, -74, 40),
			Vector3(s * 60, -43, 34), Vector3(s * 60, -7, 32),
			Vector3(s * 58, 13, 31)
		])
		k.tube(MeshKit.smooth_points(lead, 2), 2.6, 6)
		k.mat(color, 0.0, 0.68)
		_rod(k, Vector3(s * 58, 10, 31), Vector3(s * 58, 48, 31), 4.2, 8)
		k.mat(Color("b0b4ab"), 0.84, 0.37)
		_rod(k, Vector3(s * 58, 48, 31), Vector3(s * 58, 68, 31), 1.3, 6)
	k.mat(Color("7f837b"), 0.69, 0.55)
	for x: float in [-51.0, 51.0]:
		_disc(k, Vector3(x, -73, 24.7), 3.3, 2, 8, 0.3)


static func _fuse(k: MeshKit, broken: bool) -> void:
	# Offene Glasroehre mit sichtbarem Draht und zwei vernickelten Kappen.
	k.mat(Color("92aaa5"), 0.29, 0.23)
	k.lathe(PackedVector2Array([
		Vector2(2.5, -10), Vector2(2.8, -9),
		Vector2(2.8, 9), Vector2(2.5, 10),
		Vector2(2.15, 9), Vector2(2.15, -9),
		Vector2(2.5, -10)
	]), 8, 38, 235)
	k.mat(Color("b0b4aa"), 0.82, 0.38)
	for y: float in [-11.0, 11.0]:
		k.push(Vector3(0, y, 0))
		k.cyl(3.25, 5.5, 8, 0.0)
		k.pop()
	k.mat(Color("624032") if broken else Color("b9955c"), 0.69, 0.53)
	if broken:
		_wire(k, PackedVector3Array([
			Vector3(0, -9, 0), Vector3(0.5, -4, 0),
			Vector3(-0.5, -1.5, 0)
		]), 0.45, 4)
		_wire(k, PackedVector3Array([
			Vector3(0, 9, 0), Vector3(0.1, 4, 0),
			Vector3(0.7, 1.8, 0)
		]), 0.45, 4)
	else:
		_wire(k, PackedVector3Array([
			Vector3(0, -9, 0), Vector3(0.65, 0, 0),
			Vector3(0, 9, 0)
		]), 0.45, 4)


static func _dose(k: MeshKit) -> void:
	var tin := Color("8b7f6a")
	var red := Color("b0453a")
	k.mat(tin, 0.69, 0.68)
	k.lathe(PackedVector2Array([
		Vector2(0, 1), Vector2(43, 1), Vector2(47, 0),
		Vector2(49, 2), Vector2(49, 20), Vector2(50, 22),
		Vector2(49, 24), Vector2(47, 24), Vector2(46, 22),
		Vector2(46, 5), Vector2(43, 4), Vector2(0, 4)
	]), 24)
	k.mat(Color("6c5a45"), 0.47, 0.82)
	k.push(Vector3(0, 4.5, 0))
	k.cyl(44, 1.6, 20, 0.0)
	k.pop()

	var positions := PackedVector3Array([
		Vector3(-29, 9, 13), Vector3(-12, 9, 18),
		Vector3(7, 9, 16), Vector3(25, 9, 13),
		Vector3(-26, 10, -12), Vector3(-7, 10, -10),
		Vector3(13, 10, -10), Vector3(26, 15, 0)
	])
	var angles := PackedFloat32Array([-12, 15, -6, 17, 18, -25, 8, 55])
	for i: int in 8:
		k.push(positions[i], Vector3(90, angles[i], 0))
		_fuse(k, i == 4)
		k.pop()

	# Der Deckel ruht mit der vorderen Lippe auf dem hinteren Dosenrand.
	k.push(Vector3(0, 32, -30), Vector3(24, 0, -7))
	k.mat(tin, 0.72, 0.63)
	k.lathe(PackedVector2Array([
		Vector2(47, -5), Vector2(49, -5), Vector2(50, -3),
		Vector2(50, 2), Vector2(48, 4), Vector2(43, 4),
		Vector2(41, 3), Vector2(0, 3), Vector2(0, 1),
		Vector2(46, 1), Vector2(47, -5)
	]), 24)
	k.mat(red, 0.36, 0.67)
	k.push(Vector3(0, 3.6, 0))
	k.torus(41.5, 1.3, 24, 5)
	k.pop()
	k.mat(Color("b6a786"), 0.14, 0.81)
	k.push(Vector3(0, 3.7, 0), Vector3(-90, 0, 0))
	k.extrude(MeshKit.round_rect(70, 32, 4, 2), 1.1, 0.25)
	k.mat(Color("71352d"), 0.0, 0.84)
	_print(k, Vector3(0, 6, 1.25), "BRAUCHEN", 7.5)
	_print(k, Vector3(0, -6, 1.25), "WIR NOCH", 7.5)
	k.pop()
	k.mat(Color("79452e"), 0.28, 0.93)
	k.push(Vector3(0, 4.6, 0), Vector3(-90, 0, 0))
	_patch(k, Vector3(-25, 29, 0), 13, 7, -31)
	_patch(k, Vector3(-31, 24, 0), 5, 6, 18)
	_patch(k, Vector3(32, -21, 0), 8, 5, 22)
	k.pop()
	k.pop()

	k.mat(red, 0.32, 0.72)
	k.lathe(PackedVector2Array([
		Vector2(48.9, 13), Vector2(49.7, 13),
		Vector2(49.7, 17), Vector2(48.9, 17)
	]), 24)
	k.mat(Color("75452e"), 0.32, 0.92)
	k.push(Vector3.ZERO, Vector3(0, -32, 0))
	_patch(k, Vector3(0, 10, 49.4), 11, 10, -12)
	k.pop()

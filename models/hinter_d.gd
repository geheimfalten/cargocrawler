extends RefCounted
## Persönliche Hinterlassenschaften 37–48.
## Lokale Werkstattmasse in mm, Ansicht von +Z.
## Beim Einsetzen nach -Z drehen und auf die Katalogmasse bringen.

static func ids() -> PackedStringArray:
	return [
		"h_stechkarten", "h_stempeluhr", "h_tischventilator",
		"h_seil", "h_feuerzeug", "h_aschenbecher",
		"h_buch_technik", "h_puppe", "h_tuerkeil",
		"h_zahnputz", "h_lampion", "h_marke"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var m := MeshKit.new()
	var size := Vector3.ZERO
	match id:
		"h_stechkarten":
			_stechkarten(m)
			size = Vector3(0.22, 0.32, 0.05)
		"h_stempeluhr":
			_stempeluhr(m)
			size = Vector3(0.28, 0.36, 0.2)
		"h_tischventilator":
			_tischventilator(m)
			size = Vector3(0.26, 0.34, 0.18)
		"h_seil":
			_seil(m)
			size = Vector3(0.3, 0.3, 0.1)
		"h_feuerzeug":
			_feuerzeug(m)
			size = Vector3(0.045, 0.07, 0.018)
		"h_aschenbecher":
			_aschenbecher(m)
			size = Vector3(0.13, 0.05, 0.13)
		"h_buch_technik":
			_buch_technik(m)
			size = Vector3(0.2, 0.27, 0.05)
		"h_puppe":
			_puppe(m)
			size = Vector3(0.14, 0.24, 0.1)
		"h_tuerkeil":
			_tuerkeil(m)
			size = Vector3(0.06, 0.05, 0.18)
		"h_zahnputz":
			_zahnputz(m)
			size = Vector3(0.09, 0.17, 0.09)
		"h_lampion":
			_lampion(m)
			size = Vector3(0.7, 0.12, 0.05)
		"h_marke":
			_marke(m)
			size = Vector3(0.04, 0.07, 0.006)
		_:
			return k.recenter()
	var scale_factor := size / m.aabb().size
	var basis := Basis(Vector3.UP, PI) * Basis.from_scale(scale_factor)
	k.add_kit(m, Transform3D(basis, Vector3.ZERO))
	return k.recenter()


static func _platte(k: MeshKit, pos: Vector3, w: float, h: float, depth: float, radius: float, bevel: float = 0.6) -> void:
	k.push(pos)
	k.extrude(MeshKit.round_rect(w, h, radius, 3), depth, bevel)
	k.pop()


static func _scheibe(k: MeshKit, pos: Vector3, radius: float, depth: float, sides: int = 16, bevel: float = 0.5) -> void:
	k.push(pos, Vector3(90, 0, 0))
	k.cyl(radius, depth, sides, bevel)
	k.pop()


static func _ring(k: MeshKit, pos: Vector3, radius: float, wire: float, segments: int = 20, sides: int = 6) -> void:
	k.push(pos, Vector3(90, 0, 0))
	k.torus(radius, wire, segments, sides)
	k.pop()


static func _druck(k: MeshKit, pos: Vector3, text: String, height: float, angle: float = 0.0) -> void:
	k.push(pos, Vector3(0, 0, angle))
	k.label(text, height)
	k.pop()


static func _oval(k: MeshKit, pos: Vector3, radii: Vector3, sides: int = 12, rings: int = 6) -> void:
	k.push(pos)
	k.ellipsoid(radii, sides, rings)
	k.pop()


static func _draht(k: MeshKit, points: PackedVector3Array, radius: float, sides: int = 6) -> void:
	k.tube(points, radius, sides)


# 37. Die sechste Tasche bleibt offen. Ihre dunkle Rückwand ist sichtbar.
static func _stechkarten(k: MeshKit) -> void:
	k.mat(Color("7e8487"), 0.58, 0.68)
	_platte(k, Vector3(0, 0, -19), 220, 320, 9, 9, 1.8)
	k.mat(Color("50595b"), 0.46, 0.78)
	k.box(Vector3(196, 283, 6), 1.2, Vector3(0, -4, -12))
	for s: float in [-1.0, 1.0]:
		k.mat(Color("929799"), 0.52, 0.63)
		k.box(Vector3(9, 296, 31), 1.8, Vector3(s * 101, -5, -2))
		k.mat(Color("454c4e"), 0.62, 0.68)
		for y: float in [-148.0, 148.0]:
			_scheibe(k, Vector3(s * 99, y, -13), 4, 3, 8, 0.4)
	k.mat(Color("343c3e"), 0.25, 0.81)
	k.box(Vector3(183, 15, 3), 0.6, Vector3(0, 144, -13))
	k.mat(Color("e6dcc0"), 0.0, 0.88)
	_druck(k, Vector3(0, 144, -10.8), "HBS / 04", 9)
	for i: int in 8:
		var y := 115.0 - i * 34.0
		k.mat(Color("343d40"), 0.22, 0.84)
		k.box(Vector3(181, 26, 8), 0.8, Vector3(0, y - 2, -6))
		if i != 5:
			var tilt := float((i * 3) % 5 - 2) * 0.65
			k.push(Vector3(2 + (i % 3) * 2, y + 1, 3), Vector3(-9, 0, tilt))
			k.mat(Color("e6dcc0") if i % 3 != 1 else Color("d8caab"), 0.0, 0.94)
			k.extrude(PackedVector2Array([
				Vector2(-76, -13), Vector2(76, -13),
				Vector2(76, 11), Vector2(70, 17), Vector2(-76, 17)
			]), 2.4, 0.35)
			k.mat(Color("8e8d79"), 0.0, 0.94)
			k.box(Vector3(92, 0.85, 0.7), 0.0, Vector3(-18, 5, 1.55))
			k.box(Vector3(1, 14, 0.7), 0.0, Vector3(-35, 8, 1.55))
			k.mat(Color("4a5656"), 0.0, 0.86)
			_druck(k, Vector3(-53, 10, 1.9), "0" + str(i + 1), 8)
			k.mat(Color("9d4940"), 0.0, 0.91)
			_druck(k, Vector3(43, 9, 1.95), "AUS", 8, -3)
			k.pop()
		k.mat(Color("7e8487"), 0.54, 0.69)
		k.push(Vector3(0, y - 11, 10), Vector3(-23, 0, 0))
		k.box(Vector3(193, 16, 5), 1.1)
		k.pop()
		k.mat(Color("a0a3a0"), 0.59, 0.58)
		k.box(Vector3(194, 3.5, 6), 0.8, Vector3(0, y - 4, 8))
		if i == 5:
			k.mat(Color("c8443a"), 0.15, 0.76)
			k.box(Vector3(15, 5, 2), 0.4, Vector3(-80, y - 11, 14))
			k.mat(Color("b4b1a0"), 0.0, 0.88)
			_druck(k, Vector3(0, y + 4, -1.3), "06", 11)
	k.mat(Color("666e70"), 0.58, 0.76)
	k.box(Vector3(211, 10, 39), 2, Vector3(0, -151, 0))


# 38. Der Minutenzeiger steht auf der Acht, der Stundenzeiger kurz vor sechs.
static func _stempeluhr(k: MeshKit) -> void:
	k.mat(Color("454b50"), 0.5, 0.73)
	_platte(k, Vector3(0, 0, -44), 237, 360, 93, 24, 6)
	k.mat(Color("5f666b"), 0.44, 0.63)
	_platte(k, Vector3(0, 1, 22), 241, 349, 94, 29, 8)
	k.mat(Color("333a3e"), 0.43, 0.68)
	_platte(k, Vector3(0, 0, 66), 224, 329, 10, 23, 2)
	k.mat(Color("71787b"), 0.45, 0.66)
	_platte(k, Vector3(0, 1, 72), 217, 321, 9, 21, 2)
	k.mat(Color("30383b"), 0.67, 0.46)
	_scheibe(k, Vector3(0, 53, 80), 95, 14, 28, 3)
	k.mat(Color("d4cdb0"), 0.0, 0.76)
	_scheibe(k, Vector3(0, 53, 87), 85, 5, 28, 0.8)
	k.mat(Color("9ca09c"), 0.78, 0.4)
	_ring(k, Vector3(0, 53, 89), 89, 4.5, 28, 6)
	k.push(Vector3(0, 53, 0))
	for i: int in 12:
		var a := -30.0 * i
		var d := Vector2(sin(deg_to_rad(-a)), cos(deg_to_rad(-a)))
		k.mat(Color("343a39"), 0.1, 0.75)
		k.push(Vector3(0, 0, 90.2), Vector3(0, 0, a))
		k.box(Vector3(3.2 if i % 3 == 0 else 2.1, 9, 1.2), 0.0, Vector3(0, 75, 0))
		k.pop()
		if i % 3 == 0:
			_druck(k, Vector3(d.x * 58, d.y * 58, 90.5), str(12 if i == 0 else i), 14)
	k.mat(Color("62665c"), 0.0, 0.83)
	_druck(k, Vector3(0, 27, 90.4), "HBS", 8)
	k.mat(Color("292f30"), 0.61, 0.44)
	for a: float in [-170.0, -240.0]:
		var length := 45.0 if a == -170.0 else 69.0
		var width := 5.0 if a == -170.0 else 3.2
		k.push(Vector3(0, 0, 92 if a == -170.0 else 95), Vector3(0, 0, a))
		k.extrude(PackedVector2Array([
			Vector2(-width, -10), Vector2(width, -10),
			Vector2(width * 0.65, length - 8), Vector2(0, length),
			Vector2(-width * 0.65, length - 8)
		]), 2, 0.35)
		k.pop()
	k.mat(Color("b79a52"), 0.71, 0.45)
	_scheibe(k, Vector3(0, 0, 97), 7, 5, 12, 1)
	k.pop()
	k.mat(Color("40484a"), 0.64, 0.55)
	_platte(k, Vector3(0, -79, 83), 191, 44, 20, 7, 2)
	k.mat(Color("191e20"), 0.15, 0.92)
	k.box(Vector3(163, 13, 4), 1.1, Vector3(0, -76, 94))
	k.mat(Color("a0a29b"), 0.77, 0.44)
	k.box(Vector3(180, 7, 16), 1.8, Vector3(0, -88, 98))
	k.mat(Color("d9b44a"), 0.32, 0.56)
	_platte(k, Vector3(-30, -129, 79), 105, 29, 5, 4, 0.8)
	k.mat(Color("373c3b"), 0.15, 0.68)
	_druck(k, Vector3(-30, -129, 82.3), "HBS", 17)
	k.mat(Color("343b3e"), 0.67, 0.56)
	_scheibe(k, Vector3(65, -129, 81), 15, 9, 14, 1.5)
	k.mat(Color("c8443a"), 0.27, 0.68)
	k.box(Vector3(17, 4, 3), 0.7, Vector3(65, -129, 87))
	k.mat(Color("303739"), 0.64, 0.56)
	k.push_dir(Vector3(126, -25, 16), Vector3.RIGHT)
	k.cyl(20, 25, 14, 2)
	k.pop()
	k.mat(Color("a2a4a0"), 0.76, 0.45)
	_draht(k, PackedVector3Array([
		Vector3(136, -25, 16), Vector3(143, -40, 23),
		Vector3(143, -87, 48), Vector3(141, -99, 68)
	]), 6, 8)
	k.mat(Color("d9b44a"), 0.25, 0.58)
	_oval(k, Vector3(141, -100, 72), Vector3(14, 15, 22), 12, 6)


# 39. Vier geschwungene Blechflügel hinter einem Drahtkorb.
static func _tischventilator(k: MeshKit) -> void:
	k.mat(Color("536c63"), 0.4, 0.72)
	k.push(Vector3(0, -147, -5), Vector3.ZERO, Vector3(1, 1, 0.85))
	k.lathe(PackedVector2Array([
		Vector2(0, -12), Vector2(79, -12), Vector2(87, -8),
		Vector2(89, -2), Vector2(85, 6), Vector2(72, 12),
		Vector2(38, 17), Vector2(0, 17)
	]), 20)
	k.pop()
	k.mat(Color("7fa08f"), 0.36, 0.58)
	k.push(Vector3(0, -137, -5), Vector3.ZERO, Vector3(1, 1, 0.85))
	k.cyl(82, 12, 20, 3, 69)
	k.pop()
	k.mat(Color("668578"), 0.41, 0.64)
	_draht(k, PackedVector3Array([
		Vector3(0, -133, -21), Vector3(0, -109, -33),
		Vector3(0, -78, -55), Vector3(0, -22, -58),
		Vector3(0, 23, -49)
	]), 17, 10)
	k.mat(Color("41514e"), 0.47, 0.73)
	_scheibe(k, Vector3(0, 51, -50), 48, 69, 16, 7)
	k.mat(Color("7fa08f"), 0.42, 0.61)
	_scheibe(k, Vector3(0, 51, -61), 43, 62, 16, 7)
	k.mat(Color("465c54"), 0.49, 0.66)
	for x: float in [-18.0, 0.0, 18.0]:
		k.box(Vector3(5, 35, 3), 0.8, Vector3(x, 51, -92))
	k.push(Vector3(0, 51, 13))
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, 90 * i + 13))
		k.push(Vector3(0, 0, 0), Vector3(0, -13, 0))
		k.mat(Color("7fa08f") if i != 2 else Color("769687"), 0.38, 0.6)
		k.extrude(PackedVector2Array([
			Vector2(-8, 12), Vector2(9, 10), Vector2(24, 27),
			Vector2(37, 51), Vector2(42, 79), Vector2(34, 100),
			Vector2(15, 111), Vector2(-7, 110), Vector2(-22, 101),
			Vector2(-28, 87), Vector2(-24, 72), Vector2(-11, 54),
			Vector2(-5, 35)
		]), 4, 0.9, 45)
		k.pop()
		k.pop()
	k.mat(Color("a9b0b5"), 0.74, 0.52)
	_ring(k, Vector3(0, 0, 0), 127, 3, 28, 6)
	_ring(k, Vector3(0, 0, 26), 104, 1.8, 24, 5)
	_ring(k, Vector3(0, 0, 38), 64, 1.8, 20, 5)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 0, 30 * i))
		_draht(k, PackedVector3Array([
			Vector3(0, 20, 43), Vector3(0, 64, 38),
			Vector3(0, 104, 26), Vector3(0, 127, 0),
			Vector3(0, 113, -22), Vector3(0, 43, -35)
		]), 1.65, 5)
		k.pop()
	k.mat(Color("56756b"), 0.44, 0.62)
	_scheibe(k, Vector3(0, 0, 20), 25, 49, 16, 4)
	k.mat(Color("a9b0b5"), 0.73, 0.46)
	_scheibe(k, Vector3(0, 0, 45), 21, 5, 16, 1)
	k.mat(Color("495c55"), 0.2, 0.75)
	_druck(k, Vector3(0, 0, 48.3), "HBS", 9)
	k.pop()
	k.mat(Color("33413e"), 0.24, 0.73)
	k.box(Vector3(53, 7, 25), 2, Vector3(0, -122, 39))
	k.mat(Color("d8d1b3"), 0.0, 0.8)
	k.push(Vector3(0, -117.8, 44), Vector3(-90, 0, 0))
	k.label("0 1 2 3", 6)
	k.pop()
	k.mat(Color("d9b44a"), 0.25, 0.53)
	_draht(k, PackedVector3Array([
		Vector3(13, -119, 33), Vector3(21, -103, 33)
	]), 3.8, 7)


# 40. Die letzte Bucht ist aus dem gebundenen, steifen Bund gerutscht.
static func _seil(k: MeshKit) -> void:
	for strand: int in 5:
		var path := PackedVector3Array()
		var height := 139.0 - (strand % 2) * 6.0
		var width := 110.0 - (strand % 2) * 7.0
		var z := (strand - 2) * 16.0
		for i: int in 29:
			var a := TAU * i / 28.0
			var x := width * cos(a) * (0.34 + 0.66 * absf(sin(a)))
			var y := height * sin(a)
			if strand == 4:
				x += 31.0 * pow(maxf(0.0, cos(a - 0.6)), 4.0)
				y -= 19.0 * pow(maxf(0.0, cos(a + 0.55)), 4.0)
			path.push_back(Vector3(x, y, z + 2.5 * sin(a * 3.0 + strand)))
		k.mat(Color("b8a47a") if strand % 2 == 0 else Color("a99670"), 0.02, 0.83)
		k.tube(path, 9.2, 7, false)
	k.mat(Color("9e8960"), 0.02, 0.87)
	for j: int in 4:
		var y := -15.0 + j * 10.0
		k.push(Vector3(0, y, 0), Vector3(0, 0, 3), Vector3(1.13, 1, 0.93))
		k.torus(43, 5.3, 14, 5)
		k.pop()
	k.mat(Color("b8a47a"), 0.02, 0.79)
	_draht(k, PackedVector3Array([
		Vector3(34, 7, 31), Vector3(48, -12, 40),
		Vector3(81, -33, 39), Vector3(119, -49, 26),
		Vector3(137, -75, 15), Vector3(130, -105, 11),
		Vector3(103, -119, 17), Vector3(75, -109, 27),
		Vector3(68, -87, 38)
	]), 8.6, 7)
	k.mat(Color("b0453a"), 0.0, 0.82)
	_draht(k, PackedVector3Array([
		Vector3(68, -91, 37), Vector3(61, -77, 43),
		Vector3(70, -66, 47), Vector3(85, -72, 45),
		Vector3(82, -88, 40), Vector3(65, -92, 35),
		Vector3(54, -80, 31), Vector3(53, -61, 33)
	]), 8.2, 7)
	k.mat(Color("3f8fbf"), 0.03, 0.79)
	k.push(Vector3(-5, 0, 44), Vector3(0, 0, 3))
	k.box(Vector3(13, 29, 3), 1.1)
	k.pop()


# 41. Offene Kappe, gelochter Windschutz und ein von Hand geschnittenes M.
static func _feuerzeug(k: MeshKit) -> void:
	k.mat(Color("a2a6a8"), 0.83, 0.43)
	_platte(k, Vector3(4, -12, 0), 33, 45, 18, 4, 1.5)
	k.mat(Color("737b7e"), 0.78, 0.52)
	_platte(k, Vector3(4, 8.7, 0), 32, 4, 16, 1.6, 0.55)
	k.mat(Color("b8913a"), 0.76, 0.46)
	k.box(Vector3(30, 1.7, 17), 0.4, Vector3(4, 6.2, 0))
	k.mat(Color("535a5c"), 0.71, 0.59)
	k.box(Vector3(18, 19, 10), 1.4, Vector3(0, 19.5, -0.5))
	k.mat(Color("a2a6a8"), 0.82, 0.41)
	for s: float in [-1.0, 1.0]:
		_platte(k, Vector3(0, 20, 5.5 * s), 19, 20, 1.6, 2.5, 0.35)
		k.mat(Color("343a3b"), 0.27, 0.8)
		for row: int in 2:
			for col: int in 3:
				_scheibe(k, Vector3(-5.4 + col * 5.4, 17.5 + row * 6.2, s * 6.55), 1.45, 0.7, 8, 0.0)
		k.mat(Color("a2a6a8"), 0.82, 0.41)
	k.mat(Color("343532"), 0.0, 0.97)
	_draht(k, PackedVector3Array([
		Vector3(-2, 27, 0), Vector3(-2, 31, 0), Vector3(-3.2, 32, 0.4)
	]), 1.4, 6)
	k.mat(Color("b8913a"), 0.79, 0.43)
	k.box(Vector3(7, 13, 7), 1, Vector3(13, 15, 0))
	k.mat(Color("565e61"), 0.86, 0.49)
	_scheibe(k, Vector3(13, 23, 0), 5.8, 9, 14, 0.6)
	k.mat(Color("929697"), 0.88, 0.39)
	for i: int in 10:
		k.push(Vector3(13, 23, 0), Vector3(0, 0, i * 36))
		k.box(Vector3(1.15, 1.4, 8.2), 0.0, Vector3(0, 5.7, 0))
		k.pop()
	k.mat(Color("b8913a"), 0.79, 0.4)
	_scheibe(k, Vector3(13, 23, 4.8), 2.1, 1.5, 10, 0.3)
	k.mat(Color("777f81"), 0.82, 0.47)
	_scheibe(k, Vector3(-12.2, 9, 0), 3.3, 17.5, 12, 0.5)
	k.push(Vector3(-12.2, 9, 0), Vector3(0, 0, 36))
	k.mat(Color("a2a6a8"), 0.83, 0.43)
	_platte(k, Vector3(5.5, 13, 0), 15, 26, 17, 3.2, 1.1)
	k.mat(Color("545c60"), 0.66, 0.62)
	k.box(Vector3(2.2, 19, 13), 0.6, Vector3(13, 12.5, 0))
	k.mat(Color("b8913a"), 0.71, 0.51)
	k.box(Vector3(1.8, 22, 15), 0.4, Vector3(12.1, 13, 0))
	k.pop()
	k.mat(Color("4a5152"), 0.63, 0.68)
	_draht(k, PackedVector3Array([
		Vector3(-4, -22, 9.25), Vector3(-3, -6, 9.25),
		Vector3(4, -16, 9.25), Vector3(11, -5, 9.25),
		Vector3(12, -22, 9.25)
	]), 0.65, 5)
	k.mat(Color("b8913a"), 0.74, 0.46)
	k.box(Vector3(18, 0.9, 0.8), 0.15, Vector3(4, -25, 9.2))


# 42. Der obere Kolbenrand besteht aus drei durchbrochenen Bögen.
static func _aschenbecher(k: MeshKit) -> void:
	k.mat(Color("8a9096"), 0.76, 0.56)
	k.lathe(PackedVector2Array([
		Vector2(0, -25), Vector2(57, -25), Vector2(62, -23),
		Vector2(64, -19), Vector2(64, -13), Vector2(60, -12),
		Vector2(60, -8), Vector2(64, -7), Vector2(64, -2),
		Vector2(60, -1), Vector2(60, 3), Vector2(64, 4),
		Vector2(64, 14), Vector2(55, 14), Vector2(54, -11),
		Vector2(51, -16), Vector2(44, -18), Vector2(0, -18)
	]), 24)
	k.mat(Color("6d665e"), 0.48, 0.77)
	for y: float in [-10.0, 1.0]:
		k.push(Vector3(0, y, 0))
		k.lathe(PackedVector2Array([
			Vector2(55, -1.5), Vector2(60.3, -1.5),
			Vector2(60.7, -1.1), Vector2(60.7, 1.1),
			Vector2(60.3, 1.5), Vector2(55, 1.5),
			Vector2(55, -1.5)
		]), 24)
		k.pop()
	k.mat(Color("8a9096"), 0.76, 0.55)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, i * 120 + 6, 0))
		k.lathe(PackedVector2Array([
			Vector2(64, 13.5), Vector2(65, 21), Vector2(63, 25),
			Vector2(57, 25), Vector2(55, 23), Vector2(55, 13.5)
		]), 9, 36, 108)
		for a: float in [0.0, 108.0]:
			k.push(Vector3.ZERO, Vector3(0, -a, 0))
			k.box(Vector3(9, 10.5, 1.5), 0.45, Vector3(60, 19, 0))
			k.pop()
		k.pop()
	k.mat(Color("6d665e"), 0.24, 0.94)
	k.push(Vector3(0, -17.5, 0))
	k.cyl(48, 2, 22, 0.4)
	k.pop()
	# Das abmontierte Verbotsschild liegt schräg auf dem Schalenboden.
	k.push(Vector3(-2, -15.5, 2), Vector3(-90, -17, 0))
	k.mat(Color("d5d0ba"), 0.31, 0.75)
	_platte(k, Vector3.ZERO, 71, 43, 3, 4, 0.6)
	k.mat(Color("9e4138"), 0.14, 0.78)
	_ring(k, Vector3(-15, 0, 2.4), 15, 1.9, 18, 5)
	k.mat(Color("414344"), 0.1, 0.8)
	k.box(Vector3(19, 3.2, 1.1), 0.2, Vector3(-15, -3, 2.1))
	_draht(k, PackedVector3Array([
		Vector3(-24, -1, 2.4), Vector3(-26, 3, 2.4),
		Vector3(-23, 6, 2.4), Vector3(-25, 9, 2.4)
	]), 0.8, 5)
	k.mat(Color("9e4138"), 0.12, 0.72)
	k.push(Vector3(-15, 0, 4), Vector3(0, 0, -45))
	k.box(Vector3(30, 3.5, 1.4), 0.25)
	k.pop()
	_druck(k, Vector3(16, 4, 2.2), "HBS", 8)
	_druck(k, Vector3(16, -7, 2.2), "04", 6)
	k.pop()


# 43. Das oft benutzte Kapitel ragt unter dem verformten Deckel hervor.
static func _buch_technik(k: MeshKit) -> void:
	k.mat(Color("2f5f8f"), 0.04, 0.78)
	_platte(k, Vector3(-5, 0, -22), 182, 270, 5, 5, 1.1)
	k.mat(Color("244b70"), 0.08, 0.78)
	k.box(Vector3(21, 269, 47), 4.5, Vector3(-87, 0, 0))
	for i: int in 6:
		var z := -16.8 + i * 6.4
		var offset := float((i * 5) % 4)
		k.mat(Color("d2c8a9") if i % 2 == 0 else Color("e1d8bd"), 0.0, 0.94)
		k.push(Vector3(3 + offset, -1 + offset, z), Vector3(0, 0, (i - 3) * 0.18))
		k.extrude(PackedVector2Array([
			Vector2(-78, -126), Vector2(66, -126),
			Vector2(79, -120), Vector2(81, -65),
			Vector2(79, -12), Vector2(81, 49),
			Vector2(78, 118), Vector2(70, 126), Vector2(-78, 126)
		]), 6, 0.55)
		k.pop()
	for i: int in 5:
		k.mat(Color("d9b44a") if i == 3 else Color("a6a58c"), 0.0, 0.87)
		_platte(k, Vector3(85, 91 - i * 41, -11 + i * 5), 20, 29, 2.8, 3, 0.4)
		k.mat(Color("434e4d"), 0.0, 0.85)
		_druck(k, Vector3(90, 91 - i * 41, -8.9 + i * 5), str(i + 1), 8)
	k.push(Vector3(11, -15, 18), Vector3(0, 0, -5))
	k.mat(Color("e6d9b5"), 0.0, 0.93)
	k.extrude(PackedVector2Array([
		Vector2(-68, -125), Vector2(57, -125), Vector2(76, -108),
		Vector2(76, 122), Vector2(-68, 122)
	]), 2.4, 0.35)
	k.mat(Color("b9a986"), 0.0, 0.96)
	k.push(Vector3(0, 0, 1.6))
	k.extrude(PackedVector2Array([
		Vector2(57, -125), Vector2(57, -106), Vector2(76, -108)
	]), 1.1, 0.15)
	k.pop()
	k.pop()
	k.mat(Color("2f5f8f"), 0.05, 0.75)
	k.push(Vector3(-7, 4, 22))
	k.extrude(PackedVector2Array([
		Vector2(-77, -130), Vector2(52, -130), Vector2(71, -111),
		Vector2(80, -77), Vector2(79, 45), Vector2(80, 118),
		Vector2(73, 130), Vector2(-77, 130)
	]), 5.5, 1.1)
	k.pop()
	k.mat(Color("d9b44a"), 0.05, 0.73)
	k.box(Vector3(132, 4, 1.2), 0.2, Vector3(-3, 91, 25.3))
	_druck(k, Vector3(-5, 63, 25.5), "HBS", 31)
	_druck(k, Vector3(-5, 27, 25.5), "SD-10", 22)
	k.mat(Color("b1bfbd"), 0.0, 0.82)
	_druck(k, Vector3(-5, -7, 25.5), "WARTUNG", 11)
	k.mat(Color("244a6a"), 0.11, 0.78)
	k.box(Vector3(4, 249, 3), 0.7, Vector3(-69, 4, 25))
	for y: float in [-81.0, 0.0, 81.0]:
		k.mat(Color("929a9c"), 0.81, 0.47)
		k.push(Vector3(-78, y, 0), Vector3(0, 0, 90), Vector3(1, 1, 1.32))
		k.torus(19, 2.4, 16, 6)
		k.pop()
	k.push(Vector3(19, -112, 28), Vector3(0, 0, -6))
	k.mat(Color("d9b44a"), 0.0, 0.84)
	_platte(k, Vector3.ZERO, 111, 23, 2.5, 2, 0.4)
	k.mat(Color("42433c"), 0.0, 0.82)
	_druck(k, Vector3(0, 0, 2), "NOTSTART", 12)
	k.pop()


# 44. Ungleiche Knöpfe, helle Kehle und ein mit groben Stichen gefasster Flicken.
static func _puppe(k: MeshKit) -> void:
	k.mat(Color("694329"), 0.0, 0.96)
	var tail := PackedVector3Array([
		Vector3(13, -57, -15), Vector3(31, -79, -23),
		Vector3(54, -91, -28), Vector3(70, -74, -26),
		Vector3(73, -45, -19), Vector3(68, -15, -13),
		Vector3(73, 6, -7), Vector3(82, 18, -4)
	])
	k.tube(MeshKit.smooth_points(tail, 2), 12, 8, true, PackedFloat32Array([
		10, 12, 14, 15, 16, 16, 16, 15, 15, 14, 13, 12, 10, 8, 5
	]))
	k.mat(Color("7a4e31"), 0.0, 0.97)
	_oval(k, Vector3(-6, -19, 0), Vector3(39, 68, 34), 16, 9)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(-6 + s * 24, -78, 8), Vector3(-12, 0, s * 12))
		_oval(k, Vector3.ZERO, Vector3(18, 31, 22), 10, 6)
		k.pop()
		k.push(Vector3(-6 + s * 35, 1, 12), Vector3(0, 0, s * 21))
		_oval(k, Vector3.ZERO, Vector3(13, 37, 15), 10, 6)
		k.pop()
		k.mat(Color("573923"), 0.0, 0.96)
		_oval(k, Vector3(-6 + s * 27, -96, 19), Vector3(17, 12, 18), 10, 5)
		k.mat(Color("7a4e31"), 0.0, 0.97)
	k.mat(Color("e6cfa6"), 0.0, 0.96)
	_oval(k, Vector3(-6, -8, 24), Vector3(28, 50, 14), 14, 7)
	k.push(Vector3(-8, 66, 1), Vector3(0, 0, -6))
	k.mat(Color("7a4e31"), 0.0, 0.96)
	_oval(k, Vector3.ZERO, Vector3(46, 40, 37), 16, 8)
	for s: float in [-1.0, 1.0]:
		k.mat(Color("684128"), 0.0, 0.98)
		_oval(k, Vector3(s * 31, 29, -1), Vector3(17, 19, 11), 10, 6)
		k.mat(Color("ba9675"), 0.0, 0.95)
		_oval(k, Vector3(s * 31, 30, 7), Vector3(10, 12, 5), 8, 5)
		k.mat(Color("4c3225"), 0.0, 0.96)
		_oval(k, Vector3(s * 20, 3, 29), Vector3(15, 12, 7), 10, 5)
		k.mat(Color("262725") if s < 0 else Color("37352d"), 0.08, 0.46)
		_scheibe(k, Vector3(s * 20, 4, 36), 6.5 if s < 0 else 7.4, 4, 12, 1)
		k.mat(Color("b7a487"), 0.0, 0.87)
		for q: float in [-1.0, 1.0]:
			k.push(Vector3(s * 20, 4, 38.4), Vector3(0, 0, q * 43))
			k.box(Vector3(6, 1.15, 1.1), 0.0)
			k.pop()
	k.mat(Color("e6cfa6"), 0.0, 0.97)
	_oval(k, Vector3(0, -13, 32), Vector3(23, 17, 18), 12, 6)
	k.mat(Color("342a23"), 0.0, 0.86)
	_oval(k, Vector3(0, -8, 48), Vector3(9, 6, 5), 10, 5)
	_draht(k, PackedVector3Array([
		Vector3(0, -12, 49), Vector3(0, -19, 48), Vector3(-5, -22, 46)
	]), 0.85, 5)
	k.pop()
	k.push(Vector3(-7, -21, 38), Vector3(0, 0, -12))
	k.mat(Color("a67d59"), 0.0, 0.98)
	_platte(k, Vector3.ZERO, 31, 33, 3.5, 5, 0.7)
	k.mat(Color("e6cfa6"), 0.0, 0.95)
	for s: float in [-1.0, 1.0]:
		for i: int in 4:
			k.push(Vector3(s * 13, -10 + i * 7, 2.1), Vector3(0, 0, s * 17))
			k.box(Vector3(6, 1.4, 1.2), 0.0)
			k.pop()
	k.mat(Color("7fd3d0"), 0.0, 0.94)
	for i: int in 3:
		k.box(Vector3(1.5, 6, 1.3), 0.0, Vector3(-7 + 7 * i, 14, 2.2))
	k.pop()


# 45. Das Profil enthält zwei eingedrückte Stellen unter der Türkante.
static func _tuerkeil(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	k.mat(Color("8a6a4a"), 0.0, 0.88)
	k.extrude(PackedVector2Array([
		Vector2(-90, -24), Vector2(85, -24), Vector2(90, -21),
		Vector2(90, 20), Vector2(84, 25), Vector2(65, 20),
		Vector2(54, 17), Vector2(46, 11), Vector2(37, 10),
		Vector2(31, 12), Vector2(13, 7), Vector2(8, 3),
		Vector2(-3, 1), Vector2(-9, 2), Vector2(-48, -9),
		Vector2(-84, -18), Vector2(-90, -20)
	]), 60, 1.8, 22)
	for s: float in [-1.0, 1.0]:
		k.mat(Color("65472f"), 0.0, 0.94)
		for i: int in 3:
			var y := -19.0 + i * 6.0
			var start := -71.0 + i * 24.0
			_draht(k, PackedVector3Array([
				Vector3(start, y, s * 30.15),
				Vector3(-12, y + 1, s * 30.15),
				Vector3(11, y + 2.6, s * 30.15),
				Vector3(33, y + 1.8, s * 30.15),
				Vector3(56, y + 3, s * 30.15),
				Vector3(80, y + 2, s * 30.15)
			]), 0.55, 5)
		k.mat(Color("a3835a"), 0.0, 0.9)
		_draht(k, PackedVector3Array([
			Vector3(24, 3, s * 30.2), Vector3(41, 2, s * 30.2),
			Vector3(58, 7, s * 30.2), Vector3(82, 12, s * 30.2)
		]), 0.7, 5)
	k.pop()
	k.mat(Color("65482f"), 0.0, 0.94)
	for z: float in [40.0, 44.0, 48.0]:
		k.push(Vector3(0, 10.8 + (z - 40) * 0.16, z), Vector3(-8, 0, 0))
		k.box(Vector3(55, 1.7, 2.2), 0.35)
		k.pop()
	k.mat(Color("3a2a20"), 0.0, 0.94)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, -1, 90.15), Vector3(0, 0, s * 39))
		k.box(Vector3(4.3, 34, 1.3), 0.5)
		k.pop()
	k.mat(Color("59402a"), 0.0, 0.92)
	_draht(k, PackedVector3Array([
		Vector3(-28, 15, 90.1), Vector3(-20, 11, 90.1),
		Vector3(-19, 7, 90.1), Vector3(-14, 2, 90.1)
	]), 0.8, 5)


# 46. Links liegen die Borsten auseinander, rechts stehen sie noch in Reihen.
static func _zahnputz(k: MeshKit) -> void:
	k.mat(Color("bfe3e8"), 0.03, 0.64)
	k.lathe(PackedVector2Array([
		Vector2(0, -83), Vector2(32, -83), Vector2(36, -81),
		Vector2(37, -74), Vector2(43, -5), Vector2(45, 0),
		Vector2(45, 4), Vector2(43, 6), Vector2(40, 6),
		Vector2(39, 3), Vector2(33, -73), Vector2(30, -77),
		Vector2(0, -77)
	]), 22)
	k.mat(Color("d6d2c8"), 0.0, 0.92)
	k.push(Vector3(0, 3.5, 0))
	k.torus(42.4, 2.1, 22, 6)
	k.pop()
	k.mat(Color("91b5b8"), 0.0, 0.77)
	k.push(Vector3(0, -68, 0))
	k.torus(37.4, 1.4, 20, 5)
	k.pop()
	k.mat(Color("c8443a"), 0.04, 0.7)
	k.push(Vector3(0, -20, 0))
	k.lathe(PackedVector2Array([
		Vector2(41.8, -3), Vector2(42.3, 3)
	]), 22)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 14, -4, -7), Vector3(0, 0, -s * 12))
		k.mat(Color("c8443a") if s < 0 else Color("e4e3d6"), 0.03, 0.65)
		k.lathe(PackedVector2Array([
			Vector2(0, -59), Vector2(5, -59), Vector2(6.5, -53),
			Vector2(6.5, 12), Vector2(5.5, 24), Vector2(3.5, 40),
			Vector2(3.5, 59), Vector2(0, 61)
		]), 10)
		k.mat(Color("e4e3d6") if s < 0 else Color("82b9c3"), 0.0, 0.7)
		_platte(k, Vector3(0, 68, 0), 12, 32, 6, 5, 0.9)
		k.mat(Color("c9bd99") if s < 0 else Color("f0ede0"), 0.0, 0.93)
		for row: int in 5:
			for col: int in 3:
				var x := (col - 1) * 3.3
				var y := 58.0 + row * 5.0
				var dx := x * 0.7 if s < 0 else 0.0
				var dy := float(row - 2) * 1.4 if s < 0 else 0.0
				var length := 9.0 + float((row + col) % 3) if s < 0 else 12.0
				_draht(k, PackedVector3Array([
					Vector3(x, y, 2.8), Vector3(x + dx, y + dy, length)
				]), 1.35, 5)
		k.mat(Color("91b6b5"), 0.0, 0.78)
		for j: int in 3:
			k.box(Vector3(8, 2, 2), 0.4, Vector3(0, 8 + j * 5, 5.7))
		k.pop()
	k.push(Vector3(1, 2, 19), Vector3(7, 0, 9))
	k.mat(Color("d6d2c8"), 0.04, 0.85)
	k.extrude(PackedVector2Array([
		Vector2(-11, -44), Vector2(12, -44), Vector2(14, -6),
		Vector2(10, 5), Vector2(13, 17), Vector2(11, 30),
		Vector2(5, 36), Vector2(-5, 36), Vector2(-11, 28),
		Vector2(-9, 16), Vector2(-14, 8)
	]), 12, 2)
	k.mat(Color("c8443a"), 0.02, 0.72)
	k.box(Vector3(23, 8, 13), 1.3, Vector3(0, 19, 0))
	k.mat(Color("ebe5cc"), 0.0, 0.87)
	k.push(Vector3(0, 39, 0))
	k.cyl(5.5, 9, 10, 0.7)
	k.pop()
	k.mat(Color("aea98e"), 0.0, 0.98)
	_oval(k, Vector3(1, 44, 1), Vector3(5, 3.5, 4), 8, 4)
	k.pop()


# 47. Die vier intakten Sicherungen tragen einen warmen, schmalen Glühfaden.
static func _lampion(k: MeshKit) -> void:
	var cable := PackedVector3Array()
	for i: int in 29:
		var x := -346.0 + 692.0 * i / 28.0
		var y := 53.0 - 57.0 * (1.0 - pow(x / 346.0, 2.0))
		cable.push_back(Vector3(x, y, 3.5 * sin(i * 0.48)))
	k.mat(Color("4b493c"), 0.19, 0.82)
	k.tube(cable, 3.5, 7)
	k.mat(Color("b8913a"), 0.69, 0.54)
	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(s * 339, 50, -1), Vector3(s, 0.3, 0))
		k.cyl(6, 18, 10, 1)
		k.pop()
	for i: int in 7:
		var x := (i - 3) * 96.0
		var y := 53.0 - 57.0 * (1.0 - pow(x / 346.0, 2.0))
		var z := 3.5 * sin((x + 346.0) * 28.0 / 692.0 * 0.48)
		var lit := i == 0 or i == 2 or i == 3 or i == 6
		var angle := float((i * 13) % 17 - 8)
		k.push(Vector3(x, y, z), Vector3(0, 0, angle))
		k.mat(Color("675939"), 0.46, 0.69)
		_draht(k, PackedVector3Array([
			Vector3(0, 2, 0), Vector3(0, -8, 2), Vector3(1, -14, 2)
		]), 3.4, 6)
		k.mat(Color("b8913a"), 0.73, 0.5)
		k.push(Vector3(1, -16, 2))
		k.cyl(10, 13, 12, 1.4, 8)
		k.pop()
		k.mat(Color("ffb545") if lit else Color("778382"), 0.12, 0.3, 0.47 if lit else 0.0)
		k.push(Vector3(1, -36, 2))
		k.cyl(8, 29, 12, 1.5)
		k.pop()
		k.mat(Color("b8913a") if lit else Color("80755a"), 0.76, 0.47)
		k.push(Vector3(1, -53, 2))
		k.cyl(9.5, 9, 12, 1.1)
		k.pop()
		k.mat(Color("ffe7a4") if lit else Color("3c4341"), 0.14, 0.38, 0.95 if lit else 0.0)
		if lit:
			_draht(k, PackedVector3Array([
				Vector3(1, -23, 10), Vector3(-2, -29, 10),
				Vector3(4, -34, 10), Vector3(-2, -40, 10),
				Vector3(1, -49, 10)
			]), 1.25, 5)
		else:
			_draht(k, PackedVector3Array([
				Vector3(1, -23, 10), Vector3(-2, -30, 10), Vector3(1, -34, 10)
			]), 0.95, 5)
			_draht(k, PackedVector3Array([
				Vector3(3, -39, 10), Vector3(0, -44, 10), Vector3(1, -49, 10)
			]), 0.95, 5)
		k.pop()


# 48. Dünnes geprägtes Blech mit durchgesteckter Kugelkette.
static func _marke(k: MeshKit) -> void:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var lip := PackedVector2Array()
	for i: int in 32:
		var a := TAU * i / 32.0
		var d := Vector2.from_angle(a)
		outer.push_back(Vector2(d.x * 20, d.y * 26 - 9))
		lip.push_back(Vector2(d.x * 18.5, d.y * 24.5 - 9))
		inner.push_back(Vector2(d.x * 2.8, d.y * 2.8 + 10))
	k.mat(Color("a2a6a8"), 0.89, 0.39)
	k.frame(outer, inner, 1.8)
	k.mat(Color("6b7175"), 0.82, 0.52)
	k.frame(outer, lip, 2.9)
	k.mat(Color("b4b7b7"), 0.91, 0.35)
	_ring(k, Vector3(0, 10, 0.8), 3.6, 0.8, 14, 5)
	# Die Neun hat einen geschlossenen Bauch und einen offenen Auslauf.
	k.mat(Color("6b7175"), 0.79, 0.48)
	k.push(Vector3(0, -5, 1.2), Vector3.ZERO, Vector3(1, 1.13, 1))
	k.frame(MeshKit.ngon(8.7, 20), MeshKit.ngon(5.2, 20), 1.2)
	k.pop()
	_draht(k, PackedVector3Array([
		Vector3(7, -5, 1.4), Vector3(7, -12, 1.4),
		Vector3(5.5, -18, 1.4), Vector3(2, -22, 1.4),
		Vector3(-3, -23, 1.4), Vector3(-6, -21, 1.4)
	]), 1.75, 7)
	k.mat(Color("c3c6c5"), 0.9, 0.35)
	_draht(k, PackedVector3Array([
		Vector3(-6, -4, 1.9), Vector3(-5, 0, 1.9),
		Vector3(-2, 2, 1.9), Vector3(2, 2, 1.9)
	]), 0.45, 5)
	var chain := PackedVector3Array([
		Vector3(0, 10, -1.8), Vector3(-4, 13, -2),
		Vector3(-8, 18, -1.6), Vector3(-10, 24, -0.8),
		Vector3(-9, 30, 0), Vector3(-5, 34, 0.8),
		Vector3(1, 35, 1.1), Vector3(7, 33, 1.5),
		Vector3(10, 28, 1.8), Vector3(9, 22, 2),
		Vector3(6, 17, 2), Vector3(3, 13, 2),
		Vector3(0, 10, 1.8), Vector3(0, 10, -1.8)
	])
	k.mat(Color("6b7175"), 0.84, 0.51)
	k.tube(chain, 0.6, 5, false)
	for i: int in 13:
		k.mat(Color("a2a6a8") if i % 3 != 0 else Color("898f91"), 0.87, 0.4)
		_oval(k, chain[i], Vector3(1.85, 1.85, 1.85), 8, 5)
	k.mat(Color("6b7175"), 0.82, 0.49)
	k.push_dir(Vector3(-9.5, 27, -0.4), Vector3(1, 6, 0.8))
	k.cyl(2.2, 6.8, 10, 0.6)
	k.pop()

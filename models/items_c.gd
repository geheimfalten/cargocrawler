extends RefCounted
## Mechanikschrott, Nr. 28 bis 40.
## Alle lokalen Konstruktionsmasse in Millimetern.

static func ids() -> PackedStringArray:
	return [
		"j_bolzen_rostig",
		"j_hydraulikdichtung",
		"j_huellenplatte",
		"j_servomotor",
		"j_kabelbaum",
		"j_zahnrad_kaputt",
		"j_feder_ermuedet",
		"j_kuehlrohr",
		"j_ventil",
		"j_kugellager",
		"j_scharnier",
		"j_lastkette",
		"j_bohrkopf"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"j_bolzen_rostig": _bolzen_rostig(k)
		"j_hydraulikdichtung": _hydraulikdichtung(k)
		"j_huellenplatte": _huellenplatte(k)
		"j_servomotor": _servomotor(k)
		"j_kabelbaum": _kabelbaum(k)
		"j_zahnrad_kaputt": _zahnrad_kaputt(k)
		"j_feder_ermuedet": _feder_ermuedet(k)
		"j_kuehlrohr": _kuehlrohr(k)
		"j_ventil": _ventil(k)
		"j_kugellager": _kugellager(k)
		"j_scharnier": _scharnier(k)
		"j_lastkette": _lastkette(k)
		"j_bohrkopf": _bohrkopf(k)
	k.pop()
	return k.recenter()


# Gemeinsame Drehteile und Befestigungen.

static func _ring(k: MeshKit, outer: float, inner: float, height: float, bevel: float, sides: int = 20) -> void:
	var h: float = height * 0.5
	var b: float = minf(bevel, minf(h * 0.8, (outer - inner) * 0.4))
	k.lathe(PackedVector2Array([
		Vector2(outer - b, -h),
		Vector2(outer, -h + b),
		Vector2(outer, h - b),
		Vector2(outer - b, h),
		Vector2(inner + b, h),
		Vector2(inner, h - b),
		Vector2(inner, -h + b),
		Vector2(inner + b, -h),
		Vector2(outer - b, -h)
	]), sides, 32.0)


static func _schraube(k: MeshKit, pos: Vector3, normal: Vector3, radius: float) -> void:
	k.bolt(pos - normal.normalized() * radius * 0.2, normal, radius)


static func _gewinde(k: MeshKit, radius: float, bottom: float, top: float, turns: float, wire: float, steps: int) -> void:
	var path := PackedVector3Array()
	for i: int in range(steps + 1):
		var f: float = float(i) / float(steps)
		var a: float = TAU * turns * f
		path.push_back(Vector3(cos(a) * radius, lerpf(bottom, top, f), sin(a) * radius))
	k.tube(path, wire, 5)


static func _bruchlinie(k: MeshKit, path: PackedVector3Array, radius: float) -> void:
	k.mat(Color("211f1d"), 0.05, 0.92)
	k.tube(path, radius, 5)


# 28. Drei verschieden lange, korrodierte HBS-Huellenbolzen.

static func _bolzen_rostig(k: MeshKit) -> void:
	_bolzen(k, Vector3(-23, 4, 3), Vector3(5, -12, -14), 76.0, 0)
	_bolzen(k, Vector3(2, -3, -9), Vector3(-9, 24, 8), 66.0, 1)
	_bolzen(k, Vector3(24, 0, 9), Vector3(11, -18, 19), 72.0, 2)


static func _bolzen(k: MeshKit, pos: Vector3, rot: Vector3, length: float, variant: int) -> void:
	k.push(pos, rot)
	var h: float = length * 0.5
	var steel := Color("8a8580")
	var oxide := Color("985131")
	if variant == 1:
		steel = Color("716861")
		oxide = Color("733e29")
	elif variant == 2:
		steel = Color("85776a")
		oxide = Color("a65b32")

	k.mat(steel, 0.82, 0.55)
	k.lathe(PackedVector2Array([
		Vector2(0, -h),
		Vector2(4.6, -h),
		Vector2(6.1, -h + 2.4),
		Vector2(6.1, h - 10),
		Vector2(7.1, h - 8),
		Vector2(7.1, h - 5),
		Vector2(0, h - 5)
	]), 12)

	k.mat(oxide, 0.29, 0.86)
	_gewinde(k, 6.05, -h + 3.0, -h + 31.0, 7.0, 0.95, 42)

	k.mat(Color("594335"), 0.46, 0.78)
	k.push(Vector3(0, h - 7.2, 0)).cyl(12.4, 3.3, 12, 0.65).pop()
	k.mat(steel, 0.73, 0.61)
	k.push(Vector3(0, h - 2.0, 0), Vector3(0, 13 + variant * 17, 0))
	k.cyl(11.5, 9.0, 6, 1.25)
	k.pop()

	k.mat(oxide, 0.32, 0.88)
	k.push(Vector3(0, h + 2.8, 0), Vector3(0, 23 * variant, 0))
	k.cyl(6.0, 1.0, 6, 0.15)
	k.pop()
	k.mat(Color("392d25"), 0.4, 0.75)
	k.push(Vector3(0, h + 3.9, 0), Vector3(-90, 0, 0)).label("8", 5.2).pop()
	k.pop()


# 29. Aufgesprungene Doppellippendichtung mit eingedruecktem Querschnitt.

static func _hydraulikdichtung(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(76, 0, -14), Vector3(1.0, 1.0, 0.91))
	var profile := PackedVector2Array([
		Vector2(45.0, -6.0),
		Vector2(48.5, -4.5),
		Vector2(49.0, 0.2),
		Vector2(47.8, 5.2),
		Vector2(45.4, 6.5),
		Vector2(43.7, 3.0),
		Vector2(40.0, 2.1),
		Vector2(38.1, 5.9),
		Vector2(36.3, 5.1),
		Vector2(35.6, -3.2),
		Vector2(37.8, -6.0),
		Vector2(45.0, -6.0)
	])
	k.mat(Color("3f3b38"), 0.03, 0.58)
	k.lathe(profile, 36, 45.0, 350.0)

	k.mat(Color("282522"), 0.0, 0.84)
	_profilende(k, profile, 0.0, false)
	_profilende(k, profile, 350.0, true)

	k.mat(Color("262825"), 0.04, 0.29)
	k.push(Vector3(0, 2.9, 0)).torus(42.0, 1.05, 32, 6, 350.0).pop()

	for angle: float in [32.0, 107.0, 193.0, 271.0, 326.0]:
		k.push(Vector3.ZERO, Vector3(0, -angle, 0))
		_bruchlinie(k, PackedVector3Array([
			Vector3(48.5, -1.7, -1.2),
			Vector3(49.0, 0.4, 0.2),
			Vector3(48.5, 2.5, -0.5),
			Vector3(47.4, 5.6, 1.1),
			Vector3(45.6, 6.6, 0.2),
			Vector3(44.6, 5.2, 1.8)
		]), 0.65)
		k.pop()
	k.pop()


static func _profilende(k: MeshKit, profile: PackedVector2Array, angle: float, end: bool) -> void:
	var poly := PackedVector2Array()
	for i: int in range(profile.size() - 1):
		poly.push_back(profile[i])
	var indices: PackedInt32Array = Geometry2D.triangulate_polygon(poly)
	var a: float = deg_to_rad(angle)
	var n := Vector3(-sin(a), 0, cos(a))
	if not end:
		n = -n
	var verts := PackedInt32Array()
	for q: Vector2 in poly:
		verts.push_back(k.vert(Vector3(q.x * cos(a), q.y, q.x * sin(a)), n, 0.55))
	for i: int in range(0, indices.size(), 3):
		k.tri(verts[indices[i]], verts[indices[i + 1]], verts[indices[i + 2]])


# 30. Geformtes Blech mit zwei echten Einschlagmulden und hochgezogener Ecke.

static func _blechhoehe(x: float, y: float) -> float:
	var d1: float = Vector2(x - 58.0, y + 34.0).length()
	var d2: float = Vector2(x + 95.0, y - 61.0).length()
	var z: float = -42.0 * exp(-pow(d1 / 48.0, 2.0))
	z += 7.0 * exp(-pow((d1 - 58.0) / 13.0, 2.0))
	z -= 21.0 * exp(-pow(d2 / 32.0, 2.0))
	z += 4.5 * exp(-pow((d2 - 41.0) / 10.0, 2.0))
	z += 31.0 * pow(clampf((x + y - 294.0) / 201.0, 0.0, 1.0), 2.0)
	z -= 13.0 * pow(clampf((-x - y - 330.0) / 165.0, 0.0, 1.0), 2.0)
	return z


static func _blechpunkt(i: int, j: int, nx: int, ny: int) -> Vector3:
	var x: float = -275.0 + 550.0 * float(i) / float(nx)
	var y: float = -220.0 + 440.0 * float(j) / float(ny)
	var cut: float = maxf(absf(x) + absf(y) - 466.0, 0.0)
	x -= signf(x) * cut * 0.5
	y -= signf(y) * cut * 0.5
	return Vector3(x, y, _blechhoehe(x, y))


static func _huellenplatte(k: MeshKit) -> void:
	const NX: int = 36
	const NY: int = 30
	var front := PackedInt32Array()
	var back := PackedInt32Array()
	var points := PackedVector3Array()

	for j: int in range(NY + 1):
		for i: int in range(NX + 1):
			var p: Vector3 = _blechpunkt(i, j, NX, NY)
			points.push_back(p)
			var dx: float = (_blechhoehe(p.x + 1.0, p.y) - _blechhoehe(p.x - 1.0, p.y)) * 0.5
			var dy: float = (_blechhoehe(p.x, p.y + 1.0) - _blechhoehe(p.x, p.y - 1.0)) * 0.5
			var n := Vector3(-dx, -dy, 1.0).normalized()
			var d1: float = Vector2(p.x - 58.0, p.y + 34.0).length()
			var d2: float = Vector2(p.x + 95.0, p.y - 61.0).length()
			var edge: float = 0.0
			if i == 0 or i == NX or j == 0 or j == NY:
				edge = 1.0

			k.mat(Color("7e8487"), 0.63, 0.57)
			if d1 < 32.0 or d2 < 21.0:
				k.mat(Color("505456"), 0.73, 0.74)
			elif (d1 > 40.0 and d1 < 62.0 and p.x > 45.0) or (d2 > 24.0 and d2 < 42.0 and p.y > 61.0):
				k.mat(Color("915438"), 0.32, 0.85)
			elif edge > 0.0 and (p.x < -210.0 or p.y < -200.0):
				k.mat(Color("82563e"), 0.46, 0.77)
			front.push_back(k.vert(p, n, edge))
			k.mat(Color("646d70"), 0.59, 0.65)
			back.push_back(k.vert(p - Vector3(0, 0, 6), -n, edge))

	for j: int in range(NY):
		for i: int in range(NX):
			var a: int = j * (NX + 1) + i
			var b: int = a + 1
			var c: int = b + NX + 1
			var d: int = a + NX + 1
			k.quad(front[a], front[b], front[c], front[d])
			k.quad(back[a], back[d], back[c], back[b])

	var border := PackedInt32Array()
	for i: int in range(NX):
		border.push_back(i)
	for j: int in range(NY):
		border.push_back(j * (NX + 1) + NX)
	for i: int in range(NX, 0, -1):
		border.push_back(NY * (NX + 1) + i)
	for j: int in range(NY, 0, -1):
		border.push_back(j * (NX + 1))

	k.mat(Color("686762"), 0.76, 0.62)
	for i: int in range(border.size()):
		var p: Vector3 = points[border[i]]
		var q: Vector3 = points[border[(i + 1) % border.size()]]
		var n: Vector3 = (q - p).cross(Vector3.BACK).normalized()
		var thick := Vector3(0, 0, 6)
		k.quad(k.vert(p, n, 1.0), k.vert(q, n, 1.0),
			k.vert(q - thick, n, 1.0), k.vert(p - thick, n, 1.0))

	# Verstaerkungen auf der Innenseite.
	k.mat(Color("505b60"), 0.72, 0.56)
	for x: float in [-207.0, 207.0]:
		k.box(Vector3(24, 305, 13), 3.5, Vector3(x, 0, -11.0))
		k.mat(Color("929a9a"), 0.74, 0.46)
		for y: float in [-131.0, 0.0, 131.0]:
			_schraube(k, Vector3(x, y, -17.5), Vector3.FORWARD, 6.0)
		k.mat(Color("505b60"), 0.72, 0.56)

	# Reste der HBS-Kennzeichnung.
	k.mat(Color("b86232"), 0.26, 0.64)
	k.box(Vector3(213, 37, 2.4), 1.0, Vector3(-102, 166, 0.7))
	k.mat(Color("e5d8bb"), 0.04, 0.79)
	k.push(Vector3(-104, 166, 2.6)).label("HBS 04-7", 18.0).pop()
	for x: float in [31.0, 51.0, 71.0]:
		k.mat(Color("c6753b"), 0.24, 0.67)
		k.push(Vector3(x, 166, 0.8), Vector3(0, 0, -24))
		k.box(Vector3(9, 36, 2.4), 0.7)
		k.pop()

	for x: float in [-245.0, 245.0]:
		for y: float in [-165.0, 0.0, 165.0]:
			var z: float = _blechhoehe(x, y)
			k.mat(Color("79452f"), 0.31, 0.86)
			k.push_dir(Vector3(x, y, z + 0.7), Vector3.BACK)
			k.cyl(13.5, 2.8, 14, 0.6)
			k.pop()
			k.mat(Color("514943"), 0.63, 0.69)
			_schraube(k, Vector3(x, y, z + 2.1), Vector3.BACK, 7.5)

	# Kreideschrift auf einem unverformten Bereich der Innenseite.
	k.mat(Color("dedbc9"), 0.0, 0.96)
	k.push(Vector3(0, -145, -7.0), Vector3(0, 180, -5))
	k.label("DANKE", 38.0)
	k.pop()


# 31. Vektra-Servomotor mit um genau 12 Grad abgeknickter Welle.

static func _servomotor(k: MeshKit) -> void:
	k.mat(Color("5f666b"), 0.69, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(0, -48), Vector2(26, -48),
		Vector2(31, -43), Vector2(33, -35),
		Vector2(33, 25), Vector2(30, 32),
		Vector2(0, 32)
	]), 20)

	k.mat(Color("353c41"), 0.51, 0.62)
	for y: float in [-33.0, -26.0, -19.0, -12.0, -5.0]:
		k.push(Vector3(0, y, 0)).cyl(35.5, 3.3, 20, 0.7).pop()

	k.mat(Color("327c83"), 0.35, 0.49)
	k.push(Vector3(0, 15, 0)).cyl(34.1, 9.0, 20, 0.8).pop()

	k.mat(Color("777f83"), 0.74, 0.45)
	k.push(Vector3(0, 33, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(78, 78, 9, 2), 8.0, 1.6)
	k.pop()

	k.mat(Color("343a3e"), 0.64, 0.57)
	for x: float in [-29.0, 29.0]:
		for z: float in [-29.0, 29.0]:
			k.push(Vector3(x, 37.5, z)).cyl(5.3, 1.6, 10, 0.3).pop()

	k.mat(Color("a0a5a4"), 0.84, 0.35)
	k.push(Vector3(0, 39, 0)).cyl(21.0, 6.5, 20, 1.2).pop()
	k.mat(Color("303537"), 0.26, 0.62)
	k.push(Vector3(0, 43, 0)).cyl(13.0, 3.0, 16, 0.7).pop()

	k.mat(Color("a6acae"), 0.89, 0.31)
	k.push(Vector3(0, 47, 0)).cyl(8.5, 8.0, 16, 0.6).pop()
	k.push(Vector3(0, 49, 0), Vector3(0, 0, -12))
	k.push(Vector3(0, 14, 0)).cyl(8.0, 30.0, 16, 0.9).pop()
	k.mat(Color("575e61"), 0.8, 0.45)
	k.box(Vector3(4.0, 19.0, 3.0), 0.5, Vector3(0, 16, 7.8))
	k.mat(Color("3c4243"), 0.65, 0.57)
	k.push(Vector3(0, 29.4, 0)).cyl(2.8, 1.0, 10, 0.2).pop()
	k.pop()

	# Seitlicher Anschluss mit freiliegenden Kontakten.
	k.mat(Color("30383d"), 0.23, 0.64)
	k.box(Vector3(39, 21, 17), 3.0, Vector3(0, -21, 36))
	k.mat(Color("20272a"), 0.08, 0.79)
	k.box(Vector3(30, 13, 4), 1.3, Vector3(0, -21, 45))
	k.mat(Color("b87c46"), 0.83, 0.38)
	for x: float in [-10.0, -3.3, 3.3, 10.0]:
		k.box(Vector3(2.5, 6, 4.5), 0.4, Vector3(x, -21, 48))
	k.mat(Color("d3dcda"), 0.1, 0.59)
	k.push(Vector3(0, 15, 34.8)).label("VEK", 6.3).pop()


# 32. Siebzehn isolierte Adern, zwei Binder und aufgerissene Kupferenden.

static func _kabelbaum(k: MeshKit) -> void:
	var colors: Array[Color] = [
		Color("a5342e"), Color("d19032"), Color("d5bd51"),
		Color("426c41"), Color("397e83"), Color("385e91"),
		Color("73517c"), Color("a96d83"), Color("ded9c8"),
		Color("3b3b3c"), Color("82543d"), Color("789a4d"),
		Color("b45531"), Color("617c99"), Color("87694d"),
		Color("c1c5b7"), Color("468d73")
	]
	for i: int in range(17):
		var a: float = TAU * float(i % 11) / 11.0
		var r: float = 10.3
		if i >= 11:
			a = TAU * float(i - 11) / 6.0 + 0.27
			r = 5.1
		var y: float = cos(a) * r
		var z: float = sin(a) * r
		var drift: float = sin(float(i) * 2.36)
		var spread: float = cos(float(i) * 1.77)
		var tip := Vector3(94.0 + 17.0 * drift, y * 2.3 + spread * 15.0, z * 2.5 + drift * 10.0)
		var path := PackedVector3Array([
			Vector3(-96, y - 3, z),
			Vector3(-70, y - 3, z),
			Vector3(-43, y + 3, z + 4),
			Vector3(-13, y + 10, z + 7),
			Vector3(17, y + 8, z + 5),
			Vector3(42, y - 2, z),
			Vector3(63, y * 1.55 + spread * 4.0, z * 1.6),
			tip
		])
		k.mat(colors[i], 0.04, 0.55)
		k.tube(path, 2.35, 6)

		var end_dir: Vector3 = (tip - path[6]).normalized()
		var length: float = 6.5 + float((i * 7) % 12)
		var copper_end: Vector3 = tip + end_dir * length + Vector3(0, drift * 3.0, spread * 2.0)
		k.mat(Color("b97543"), 0.86, 0.37)
		k.tube(PackedVector3Array([
			tip - end_dir,
			tip + end_dir * (length * 0.5),
			copper_end
		]), 1.25, 5)
		if i % 4 == 0:
			k.mat(Color("d49357"), 0.84, 0.42)
			k.tube(PackedVector3Array([
				tip,
				tip + end_dir * 5.0 + Vector3(0, 2, -1),
				copper_end + Vector3(-2, 5, -4)
			]), 0.6, 4)

	k.mat(Color("303438"), 0.12, 0.68)
	k.push_dir(Vector3(-69, -3, 0), Vector3.RIGHT)
	_ring(k, 15.5, 11.4, 8.0, 0.8, 14)
	k.pop()
	k.box(Vector3(9, 5.5, 7), 1.0, Vector3(-69, 11.5, 0))

	k.mat(Color("40484a"), 0.08, 0.62)
	k.push_dir(Vector3(16, 8, 5), Vector3(1, -0.2, -0.1))
	_ring(k, 15.3, 11.6, 7.0, 0.6, 14)
	k.pop()
	k.box(Vector3(8, 6, 6), 0.9, Vector3(16, 8, 19))

	k.mat(Color("41484c"), 0.18, 0.62)
	k.box(Vector3(30, 37, 34), 3.8, Vector3(-105, -3, 0))
	k.mat(Color("232a2d"), 0.14, 0.73)
	k.box(Vector3(6, 31, 28), 2.0, Vector3(-121, -3, 0))
	k.mat(Color("367e83"), 0.22, 0.48)
	k.box(Vector3(19, 5, 14), 1.2, Vector3(-105, 16, 0))
	k.mat(Color("a87944"), 0.81, 0.44)
	for y: float in [-11.0, -3.0, 5.0]:
		for z: float in [-8.0, 0.0, 8.0]:
			k.box(Vector3(4.5, 3.0, 3.0), 0.0, Vector3(-125, y, z))


# 33. Drei benachbarte Zaehne fehlen, der Steg ist angerissen.

static func _zahnrad_kaputt(k: MeshKit) -> void:
	const TEETH: int = 18
	var outer := MeshKit.gear_outline(57.0, 48.0, TEETH)
	var inner := PackedVector2Array()
	for i: int in range(outer.size()):
		var d: Vector2 = outer[i].normalized()
		if i >= 10 and i < 25:
			var broken: float = 46.5 + 1.8 * sin(float(i) * 1.72)
			if i == 12 or i == 23:
				broken += 3.4
			outer[i] = d * broken
		inner.push_back(d * 36.0)

	k.mat(Color("8a8580"), 0.82, 0.51)
	k.frame(outer, inner, 15.0)

	k.mat(Color("686765"), 0.78, 0.57)
	for i: int in range(6):
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 60.0 + 10.0))
		k.box(Vector3(26, 11, 10.5), 1.7, Vector3(26, 0, 0))
		k.pop()

	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.mat(Color("99948c"), 0.83, 0.44)
	_ring(k, 18.0, 9.5, 22.0, 1.2, 18)
	k.mat(Color("51514f"), 0.8, 0.57)
	k.push(Vector3(0, 8.0, 0))
	_ring(k, 21.0, 16.8, 3.5, 0.7, 18)
	k.pop()
	k.pop()

	k.mat(Color("454543"), 0.76, 0.59)
	k.box(Vector3(5.0, 4.2, 20.0), 0.45, Vector3(0, -9.0, 0))

	_bruchlinie(k, PackedVector3Array([
		Vector3(17, 42, 7.7),
		Vector3(19, 39, 7.8),
		Vector3(15, 37, 7.8),
		Vector3(16, 34, 7.8),
		Vector3(13, 33, 7.8)
	]), 0.85)
	_bruchlinie(k, PackedVector3Array([
		Vector3(16, 37, 7.8),
		Vector3(11, 39, 7.8),
		Vector3(9, 42, 7.8)
	]), 0.65)

	k.mat(Color("c2b9a2"), 0.48, 0.53)
	k.push(Vector3(-41, 0, 8.2), Vector3(0, 0, 90))
	k.label("18", 6.0)
	k.pop()


# 34. Zusammengesackte Feder mit schiefen, eng anliegenden Endwindungen.

static func _feder_ermuedet(k: MeshKit) -> void:
	const STEPS: int = 112
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i: int in range(STEPS + 1):
		var f: float = float(i) / float(STEPS)
		var a: float = TAU * 7.0 * f
		var y: float = -37.0 + 74.0 * f - 3.8 * sin(TAU * f)
		var offset: float = 10.0 * f * f - 4.0 * sin(PI * f)
		var r: float = 22.0 + 1.2 * sin(PI * f) + 0.65 * sin(3.0 * a + 0.3)
		var lean: float = 3.0 * f * cos(a + 0.6)
		path.push_back(Vector3(offset + r * cos(a), y + lean, r * sin(a)))
		radii.push_back(3.3 + 0.12 * sin(a * 2.0))

	k.mat(Color("8a8580"), 0.79, 0.56)
	k.tube(path, 3.3, 8, true, radii)

	# Korrosion an den zusammengedrueckten Windungen.
	for span: Vector2i in [Vector2i(1, 13), Vector2i(48, 54), Vector2i(95, 110)]:
		var patch := PackedVector3Array()
		var widths := PackedFloat32Array()
		for i: int in range(span.x, span.y + 1):
			patch.push_back(path[i])
			var f: float = float(i - span.x) / float(span.y - span.x)
			widths.push_back(3.15 + 0.95 * sin(PI * f))
		k.mat(Color("945032"), 0.3, 0.89)
		k.tube(patch, 3.8, 7, false, widths)


# 35. Hohles Kupferrohr. Die obere Wand ist in vier Laschen aufgeplatzt.

static func _kuehlrohr(k: MeshKit) -> void:
	k.mat(Color("b07a52"), 0.8, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(21, -113), Vector2(23, -111),
		Vector2(23, -96), Vector2(20, -91),
		Vector2(20, 47), Vector2(16.8, 47),
		Vector2(16.8, -109), Vector2(18, -113),
		Vector2(21, -113)
	]), 24)

	k.mat(Color("777e7d"), 0.75, 0.5)
	k.push(Vector3(0, -86, 0))
	_ring(k, 27.0, 19.2, 16.0, 1.8, 12)
	k.pop()

	k.mat(Color("3d4545"), 0.16, 0.76)
	k.push(Vector3(0, -73, 0)).torus(20.3, 2.2, 20, 6).pop()
	k.mat(Color("408b87"), 0.29, 0.52)
	k.push(Vector3(0, -50, 0))
	_ring(k, 21.4, 19.5, 16.0, 0.6, 20)
	k.pop()

	k.mat(Color("c28a60"), 0.76, 0.42)
	k.push(Vector3(0, 25, 0)).torus(20.2, 1.5, 20, 6).pop()

	for i: int in range(4):
		_rohrlasche(k, i)

	_bruchlinie(k, PackedVector3Array([
		Vector3(20.2, 47, 0),
		Vector3(19.9, 34, 2.5),
		Vector3(20.1, 29, -1.0),
		Vector3(19.9, 17, 2.0),
		Vector3(20.1, 8, 0)
	]), 0.85)


static func _rohrlasche(k: MeshKit, part: int) -> void:
	const ROWS: int = 5
	const COLS: int = 5
	var outer := PackedVector3Array()
	var inner := PackedVector3Array()
	var out_ids := PackedInt32Array()
	var in_ids := PackedInt32Array()
	var lengths: Array[float] = [62.0, 48.0, 69.0, 54.0]
	var bends: Array[float] = [28.0, 13.0, 37.0, 21.0]
	var start: float = float(part) * PI * 0.5

	for row: int in range(ROWS + 1):
		var f: float = float(row) / float(ROWS)
		for col: int in range(COLS + 1):
			var u: float = float(col) / float(COLS)
			var angle: float = start + PI * 0.5 * u
			angle += (0.5 - u) * 0.18 * f + 0.09 * f * sin(float(part) + f)
			var radial := Vector3(cos(angle), 0, sin(angle))
			var tear: float = sin(float(col * 5 + part * 3)) * 6.0 + 5.0 * sin(u * PI)
			var h: float = 47.0 + f * lengths[part] + tear * pow(f, 4.0)
			var radius: float = 20.0 + bends[part] * f * f + 1.8 * sin(PI * f) * sin(PI * u)
			var p: Vector3 = radial * radius + Vector3.UP * h
			var q: Vector3 = p - radial * 3.2
			var n: Vector3 = (radial - Vector3.UP * (2.0 * bends[part] * f / lengths[part])).normalized()
			outer.push_back(p)
			inner.push_back(q)
			var edge: float = 0.0
			if row == ROWS or col == 0 or col == COLS:
				edge = 1.0
			k.mat(Color("b07a52"), 0.78, 0.46)
			out_ids.push_back(k.vert(p, n, edge))
			k.mat(Color("76513c"), 0.68, 0.68)
			in_ids.push_back(k.vert(q, -n, edge))

	for row: int in range(ROWS):
		for col: int in range(COLS):
			var a: int = row * (COLS + 1) + col
			var b: int = a + 1
			var c: int = b + COLS + 1
			var d: int = a + COLS + 1
			k.quad(out_ids[a], out_ids[b], out_ids[c], out_ids[d])
			k.quad(in_ids[a], in_ids[d], in_ids[c], in_ids[b])

	k.mat(Color("d39a6f"), 0.83, 0.43)
	for col: int in range(COLS):
		var a: int = ROWS * (COLS + 1) + col
		_blechkante(k, outer[a], outer[a + 1], inner[a + 1], inner[a], Vector3.UP)
	for row: int in range(ROWS):
		for col: int in [0, COLS]:
			var a: int = row * (COLS + 1) + col
			var b: int = a + COLS + 1
			var angle: float = start + float(col) / float(COLS) * PI * 0.5
			var n := Vector3(-sin(angle), 0, cos(angle))
			if col == 0:
				n = -n
			_blechkante(k, outer[a], outer[b], inner[b], inner[a], n)


static func _blechkante(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	k.quad(k.vert(a, n, 1.0), k.vert(b, n, 1.0),
		k.vert(c, n, 1.0), k.vert(d, n, 1.0))


# 36. Festgefressenes Absperrventil mit offenem Durchgang und roter Handspindel.

static func _ventil(k: MeshKit) -> void:
	k.mat(Color("7e8487"), 0.71, 0.58)
	k.push(Vector3.ZERO, Vector3(0, 0, -90))
	k.lathe(PackedVector2Array([
		Vector2(22, -66), Vector2(29, -66),
		Vector2(31, -63), Vector2(31, -54),
		Vector2(28, -52), Vector2(19, -49),
		Vector2(19, -31), Vector2(27, -20),
		Vector2(32, -8), Vector2(32, 8),
		Vector2(27, 20), Vector2(19, 31),
		Vector2(19, 49), Vector2(28, 52),
		Vector2(31, 54), Vector2(31, 63),
		Vector2(29, 66), Vector2(15, 66),
		Vector2(15, -66), Vector2(22, -66)
	]), 20, 38.0)
	k.pop()

	k.mat(Color("80492f"), 0.37, 0.83)
	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(s * 49.0, 0, 0), Vector3.RIGHT)
		k.torus(20.1, 2.2, 16, 5)
		k.pop()
		k.mat(Color("554b42"), 0.57, 0.72)
		for i: int in range(4):
			var a: float = TAU * float(i) / 4.0 + PI * 0.25
			var p := Vector3(s * 66.0, cos(a) * 23.0, sin(a) * 23.0)
			k.push_dir(p, Vector3.RIGHT * s).cyl(3.4, 1.6, 8, 0.2).pop()
		k.mat(Color("80492f"), 0.37, 0.83)

	k.mat(Color("696e70"), 0.7, 0.56)
	k.push(Vector3(0, 32, 0)).cyl(19, 28, 16, 2.2, 15.0).pop()
	k.mat(Color("8f5132"), 0.34, 0.87)
	k.push(Vector3(0, 45, 0)).cyl(20, 9, 8, 1.2).pop()
	k.mat(Color("8d8270"), 0.83, 0.45)
	k.push(Vector3(0, 56, 0)).cyl(6, 20, 12, 0.6).pop()
	k.mat(Color("78402b"), 0.41, 0.81)
	_gewinde(k, 6.1, 50.0, 61.5, 3.0, 0.85, 24)

	k.mat(Color("a63d31"), 0.38, 0.61)
	k.push(Vector3(0, 69, 0))
	k.torus(39.0, 5.2, 24, 7)
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, float(i) * 120.0, 0))
		k.box(Vector3(34, 6.5, 8), 1.6, Vector3(21, 0, 0))
		k.pop()
	k.cyl(11.5, 11.0, 12, 1.0)
	k.pop()

	k.mat(Color("825035"), 0.43, 0.77)
	k.push(Vector3(0, 76, 0)).cyl(7.5, 5.0, 6, 0.8).pop()


# 37. Laufbahnen, unvollstaendiger Kaefig und herausgebrochener Aussenring.

static func _kugellager(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	var profile := PackedVector2Array([
		Vector2(47, -9),
		Vector2(49, -7),
		Vector2(49, 7),
		Vector2(47, 9),
		Vector2(39, 9),
		Vector2(38, 6),
		Vector2(40, 0),
		Vector2(38, -6),
		Vector2(39, -9),
		Vector2(47, -9)
	])
	k.mat(Color("8a8580"), 0.83, 0.48)
	k.lathe(profile, 27, 35.0, 309.0)
	k.mat(Color("79432c"), 0.35, 0.86)
	_profilende(k, profile, 0.0, false)
	_profilende(k, profile, 309.0, true)

	k.mat(Color("878b8b"), 0.86, 0.37)
	k.lathe(PackedVector2Array([
		Vector2(25.0, -9), Vector2(26.0, -6),
		Vector2(24.2, 0), Vector2(26.0, 6),
		Vector2(25.0, 9), Vector2(17, 9),
		Vector2(15.5, 7), Vector2(15.5, -7),
		Vector2(17, -9), Vector2(25.0, -9)
	]), 20, 36.0)

	for i: int in range(10):
		if i == 2 or i == 7 or i == 9:
			continue
		var a: float = TAU * (float(i) + 0.43) / 10.0
		var p := Vector3(cos(a) * 32.0, 0, sin(a) * 32.0)
		if i == 8:
			p += Vector3(2.2, 2.5, -1.4)
		k.mat(Color("b1b5b3"), 0.94, 0.27)
		if i == 1 or i == 6:
			k.mat(Color("8d593c"), 0.58, 0.68)
		k.push(p).sphere(7.9, 10, 6).pop()

	k.mat(Color("987244"), 0.72, 0.62)
	for y: float in [-5.0, 5.0]:
		k.push(Vector3(0, y, 0))
		k.torus(32.0, 1.35, 22, 5, 287.0)
		k.pop()
	for i: int in range(8):
		var a: float = TAU * float(i) / 10.0
		k.push(Vector3(cos(a) * 32.0, 0, sin(a) * 32.0), Vector3(0, -rad_to_deg(a), 0))
		k.box(Vector3(6, 11, 2.8), 0.6)
		k.pop()
	k.pop()


# 38. Drei Scharnierrollen, ausgeschlagener Stift und abgerissenes Blatt.

static func _scharnier(k: MeshKit) -> void:
	k.mat(Color("8a9096"), 0.74, 0.49)
	k.push(Vector3(0, 0, -5.5))
	k.extrude(PackedVector2Array([
		Vector2(-61, -49), Vector2(-54, -56),
		Vector2(-13, -56), Vector2(-5, -48),
		Vector2(-5, -20), Vector2(-15, -18),
		Vector2(-15, 18), Vector2(-5, 20),
		Vector2(-5, 48), Vector2(-13, 56),
		Vector2(-54, 56), Vector2(-61, 49)
	]), 7.5, 1.3)
	k.pop()

	k.mat(Color("70777c"), 0.71, 0.55)
	k.push(Vector3.ZERO, Vector3(0, -24, 0))
	k.push(Vector3(0, 0, -5.5))
	k.extrude(PackedVector2Array([
		Vector2(5, -17), Vector2(15, -19),
		Vector2(15, -52), Vector2(38, -53),
		Vector2(35, -42), Vector2(47, -35),
		Vector2(38, -22), Vector2(52, -12),
		Vector2(42, -3), Vector2(47, 9),
		Vector2(36, 15), Vector2(45, 27),
		Vector2(32, 36), Vector2(38, 50),
		Vector2(15, 52), Vector2(15, 19),
		Vector2(5, 17)
	]), 7.5, 0.85)
	k.pop()
	k.mat(Color("514f4c"), 0.58, 0.69)
	for y: float in [-28.0, 27.0]:
		k.push_dir(Vector3(26, y, -1.3), Vector3.BACK)
		k.cyl(6.3, 1.8, 12, 0.35)
		k.pop()
	k.pop()

	k.mat(Color("8a9096"), 0.76, 0.48)
	for y: float in [-36.5, 0.0, 36.5]:
		k.push(Vector3(0, y, 0))
		_ring(k, 12.5, 6.2, 34.0, 1.1, 16)
		k.pop()

	k.mat(Color("555e62"), 0.78, 0.49)
	k.push(Vector3(0, 3.5, 0)).cyl(6.0, 119.0, 14, 0.8).pop()
	k.mat(Color("a3a8a8"), 0.81, 0.43)
	k.push(Vector3(0, 63, 0)).cyl(10.0, 5.5, 14, 1.0).pop()
	k.mat(Color("373d40"), 0.51, 0.65)
	for y: float in [-18.2, 18.2]:
		k.push(Vector3(0, y, 0)).torus(9.2, 1.15, 14, 5).pop()

	k.mat(Color("616a6f"), 0.81, 0.48)
	for y: float in [-35.0, 35.0]:
		_schraube(k, Vector3(-39, y, -1.75), Vector3.BACK, 7.3)

	k.mat(Color("344850"), 0.37, 0.62)
	k.box(Vector3(31, 12, 1.8), 0.7, Vector3(-39, 0, -1.3))
	k.mat(Color("d2d7d4"), 0.08, 0.62)
	k.push(Vector3(-39, 0, 0.35)).label("OST", 7.0).pop()


# 39. Zwoelf geschlossene Kettenglieder und ein aufgezogenes dreizehntes.
# Die Kette liegt in einer U-Form, benachbarte Glieder stehen quer zueinander.

static func _lastkette(k: MeshKit) -> void:
	var centers := PackedVector3Array()
	for i: int in range(5):
		centers.push_back(Vector3(-48, 126.0 - float(i) * 36.0, 0))
	for i: int in range(1, 5):
		var a: float = PI + float(i) * PI * 0.25
		centers.push_back(Vector3(cos(a) * 48.0, -18.0 + sin(a) * 48.0, 0))
	for i: int in range(1, 5):
		centers.push_back(Vector3(48, -18.0 + float(i) * 36.0, 0))

	for i: int in range(centers.size()):
		var prev: Vector3 = centers[maxi(i - 1, 0)]
		var next: Vector3 = centers[mini(i + 1, centers.size() - 1)]
		var axis: Vector3 = (next - prev).normalized()
		var across := Vector3(axis.y, -axis.x, 0)
		var basis := Basis(across, axis, Vector3.BACK)
		k.push_x(Transform3D(basis, centers[i]))
		var twist: float = 9.0 * sin(float(i) * 1.7)
		if i % 2 == 1:
			twist += 90.0
		k.push(Vector3.ZERO, Vector3(0, twist, 0))
		_kettenglied(k, i)
		k.pop()
		k.pop()


static func _kettenglied(k: MeshKit, index: int) -> void:
	var colors: Array[Color] = [
		Color("8a8580"), Color("82543a"), Color("925032"),
		Color("76685c"), Color("75452e"), Color("9b603c")
	]
	var tone: Color = colors[index % colors.size()]
	k.mat(tone, 0.56, 0.72)
	var path := PackedVector3Array()
	const ARC: int = 6
	if index == 12:
		path.push_back(Vector3(20, 1, 6))
		path.push_back(Vector3(15, 10, 2))
		for i: int in range(1, ARC + 1):
			var a: float = PI * float(i) / float(ARC)
			path.push_back(Vector3(13 * cos(a), 11 + 13 * sin(a), 0))
		path.push_back(Vector3(-13, -11, 0))
		for i: int in range(1, ARC + 1):
			var a: float = PI + PI * float(i) / float(ARC)
			path.push_back(Vector3(13 * cos(a), -11 + 13 * sin(a), 0))
		path.push_back(Vector3(11, -7, -4))
		k.tube(path, 5.7, 6)
		k.mat(Color("b4a28a"), 0.8, 0.53)
		for end: int in [0, 1]:
			var p: Vector3 = path[0] if end == 0 else path[path.size() - 1]
			var q: Vector3 = path[1] if end == 0 else path[path.size() - 2]
			var d: Vector3 = (p - q).normalized()
			k.push_dir(p + d * 0.5, d).cyl(4.8, 1.6, 6, 0.2).pop()
	else:
		for i: int in range(ARC + 1):
			var a: float = PI * float(i) / float(ARC)
			path.push_back(Vector3(13 * cos(a), 11 + 13 * sin(a), 0))
		for i: int in range(ARC + 1):
			var a: float = PI + PI * float(i) / float(ARC)
			path.push_back(Vector3(13 * cos(a), -11 + 13 * sin(a), 0))
		path.push_back(path[0])
		k.tube(path, 5.7, 6, false)


# 40. Doppelgaengiger Bohrkopf mit abgeflachter, ausgebrochener Schneide.

static func _bohrkopf(k: MeshKit) -> void:
	k.mat(Color("777f84"), 0.82, 0.43)
	k.push(Vector3(0, -82, 0)).cyl(17.5, 66.0, 6, 1.7).pop()

	k.mat(Color("42494d"), 0.73, 0.56)
	k.push(Vector3(0, -109, 0)).cyl(15.7, 7.0, 12, 0.9).pop()
	k.mat(Color("8a9096"), 0.83, 0.4)
	k.push(Vector3(0, -52, 0)).cyl(24.0, 14.0, 18, 2.0).pop()

	k.mat(Color("bd823e"), 0.41, 0.55)
	k.push(Vector3(0, -49, 0))
	_ring(k, 24.8, 22.0, 5.0, 0.65, 18)
	k.pop()

	k.mat(Color("596267"), 0.78, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -47), Vector2(18, -47),
		Vector2(19, -38), Vector2(17, 76),
		Vector2(14, 94), Vector2(8, 103),
		Vector2(0, 103)
	]), 18)

	for i: int in range(2):
		_bohrspirale(k, float(i) * PI)

	k.mat(Color("92999a"), 0.85, 0.39)
	k.push(Vector3(0, 89, 0)).cyl(22, 14, 16, 1.6, 18.0).pop()

	# Zwei ungleich lange Hartmetallschneiden.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, 28, 0))
		var reach: float = 25.0 if s > 0.0 else 20.5
		k.mat(Color("a9aaa3"), 0.88, 0.42)
		k.extrude(PackedVector2Array([
			Vector2(s * 1.0, 91),
			Vector2(s * reach, 86),
			Vector2(s * reach, 94),
			Vector2(s * (reach - 5.0), 99),
			Vector2(s * 7.0, 105),
			Vector2(s * 1.0, 105)
		]), 10.0, 1.0)
		k.pop()

	k.mat(Color("6b6962"), 0.79, 0.57)
	k.push(Vector3(0, 104, 0)).cyl(7.5, 5.0, 10, 1.0, 5.8).pop()

	k.mat(Color("d2c9b0"), 0.33, 0.57)
	k.push(Vector3(0, -81, 15.9), Vector3(0, 0, 90))
	k.label("TKM", 8.0)
	k.pop()


static func _bohrspirale(k: MeshKit, phase: float) -> void:
	const STEPS: int = 37
	var ids_outer := PackedInt32Array()
	var ids_inner := PackedInt32Array()
	var ids_top := PackedInt32Array()
	var ids_bottom := PackedInt32Array()
	var first := PackedVector3Array()
	var last := PackedVector3Array()

	for i: int in range(STEPS + 1):
		var f: float = float(i) / float(STEPS)
		var a: float = phase + TAU * 1.93 * f
		var y: float = -42.0 + 133.0 * f
		var radius: float = 28.0 - 4.5 * pow(f, 5.0)
		var radial := Vector3(cos(a), 0, sin(a))
		var tangent := Vector3(-sin(a), 0, cos(a))
		var n_top: Vector3 = (Vector3.UP - tangent * 0.43).normalized()
		var p0: Vector3 = radial * 15.3 + Vector3.UP * (y - 7.3)
		var p1: Vector3 = radial * radius + Vector3.UP * (y - 3.2)
		var p2: Vector3 = radial * radius + Vector3.UP * (y + 3.2)
		var p3: Vector3 = radial * 15.3 + Vector3.UP * (y + 7.3)

		if i == 0:
			first = PackedVector3Array([p0, p1, p2, p3])
		if i == STEPS:
			last = PackedVector3Array([p0, p1, p2, p3])

		k.mat(Color("92989b"), 0.85, 0.38)
		ids_outer.push_back(k.vert(p1, radial, 0.8))
		ids_outer.push_back(k.vert(p2, radial, 1.0))
		k.mat(Color("555e63"), 0.76, 0.55)
		ids_inner.push_back(k.vert(p0, -radial))
		ids_inner.push_back(k.vert(p3, -radial))
		k.mat(Color("8a9096"), 0.84, 0.42)
		ids_top.push_back(k.vert(p2, n_top, 1.0))
		ids_top.push_back(k.vert(p3, n_top))
		k.mat(Color("687176"), 0.81, 0.51)
		ids_bottom.push_back(k.vert(p0, -n_top))
		ids_bottom.push_back(k.vert(p1, -n_top, 0.65))

	for i: int in range(STEPS):
		var a: int = i * 2
		for strip: PackedInt32Array in [ids_outer, ids_inner, ids_top, ids_bottom]:
			k.quad(strip[a], strip[a + 1], strip[a + 3], strip[a + 2])

	k.mat(Color("747d80"), 0.81, 0.46)
	var start_normal := Vector3(sin(phase), 0, -cos(phase))
	var end_angle: float = phase + TAU * 1.93
	var end_normal := Vector3(-sin(end_angle), 0, cos(end_angle))
	_blechkante(k, first[0], first[1], first[2], first[3], start_normal)
	_blechkante(k, last[0], last[1], last[2], last[3], end_normal)

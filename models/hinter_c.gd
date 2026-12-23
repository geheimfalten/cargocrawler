extends RefCounted
## Persönliche Hinterlassenschaften 25–36.
## Lokale Konstruktionsmaße in Millimetern, Ausgabe in Metern.

static func ids() -> PackedStringArray:
	return [
		"h_lehrvertrag",
		"h_sanitasche",
		"h_thermometer",
		"h_brieftasche",
		"h_pflanze",
		"h_schluessel_ohne",
		"h_foto_gruppe",
		"h_spieluhr",
		"h_notizzettel",
		"h_spind_namen",
		"h_thermoskanne",
		"h_helm_team"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"h_lehrvertrag": _lehrvertrag(k)
		"h_sanitasche": _sanitasche(k)
		"h_thermometer": _thermometer(k)
		"h_brieftasche": _brieftasche(k)
		"h_pflanze": _pflanze(k)
		"h_schluessel_ohne": _schluessel(k)
		"h_foto_gruppe": _foto_gruppe(k)
		"h_spieluhr": _spieluhr(k)
		"h_notizzettel": _notizzettel(k)
		"h_spind_namen": _spind_namen(k)
		"h_thermoskanne": _thermoskanne(k)
		"h_helm_team": _helm_team(k)
	k.pop()
	return k.recenter()


# Gemeinsame Druck- und Beschlagdetails. Die Vorderseite liegt bei -Z.

static func _text(k: MeshKit, s: String, h: float, p: Vector3) -> void:
	k.push(p, Vector3(0, 180, 0)).label(s, h).pop()


static func _strich(k: MeshKit, a: Vector2, b: Vector2, breite: float, z: float) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * breite * 0.5
	var v := Vector3.FORWARD
	k.quad(
		k.vert(Vector3(a.x + n.x, a.y + n.y, z), v),
		k.vert(Vector3(b.x + n.x, b.y + n.y, z), v),
		k.vert(Vector3(b.x - n.x, b.y - n.y, z), v),
		k.vert(Vector3(a.x - n.x, a.y - n.y, z), v)
	)


static func _linie(k: MeshKit, p: PackedVector2Array, breite: float, z: float) -> void:
	for i: int in range(p.size() - 1):
		_strich(k, p[i], p[i + 1], breite, z)


static func _scheibe(k: MeshKit, p: Vector3, r: float, tiefe: float, seiten: int = 16) -> void:
	k.push_dir(p, Vector3.FORWARD).cyl(r, tiefe, seiten, minf(0.55, tiefe * 0.24)).pop()


static func _ring(k: MeshKit, p: Vector3, r: float, draht: float, seiten: int = 20) -> void:
	k.push_dir(p, Vector3.FORWARD).torus(r, draht, seiten, 6).pop()


static func _platte(k: MeshKit, p: Vector3, w: float, h: float, d: float, r: float, fase: float) -> void:
	k.push(p).extrude(MeshKit.round_rect(w, h, r, 3), d, fase).pop()


static func _schlitz(k: MeshKit, p: Vector3, r: float, winkel: float) -> void:
	k.mat(Color("a8a9a3"), 0.82, 0.37)
	_scheibe(k, p, r, 1.8, 12)
	k.mat(Color("393c3b"), 0.52, 0.68)
	k.push(p + Vector3(0, 0, -1.5), Vector3(0, 0, winkel))
	_strich(k, Vector2(-r * 0.72, 0), Vector2(r * 0.72, 0), r * 0.32, 0)
	k.pop()


static func _ast(k: MeshKit, punkte: PackedVector3Array, radien: PackedFloat32Array) -> void:
	k.tube(punkte, 1.0, 7, true, radien)


# 25 — Unter der linken Linie steht ein Name. Die rechte blieb frei.

static func _lehrvertrag(k: MeshKit) -> void:
	k.mat(Color("594431"), 0.0, 0.85)
	_platte(k, Vector3(0, 0, 5), 235, 315, 10, 4, 1.5)

	k.mat(Color("8a6a4a"), 0.0, 0.64)
	k.frame(MeshKit.round_rect(240, 320, 5, 3), MeshKit.round_rect(207, 287, 2, 3), 20)
	k.mat(Color("ac8860"), 0.0, 0.58)
	k.push(Vector3(0, 0, -8.7))
	k.frame(MeshKit.round_rect(228, 308, 4, 3), MeshKit.round_rect(222, 302, 3, 3), 1.4)
	k.pop()
	k.mat(Color("503c2c"), 0.0, 0.78)
	k.push(Vector3(0, 0, -6.5))
	k.frame(MeshKit.round_rect(208, 288, 3, 3), MeshKit.round_rect(201, 281, 2, 3), 5)
	k.pop()

	k.mat(Color("e6dcc0"), 0.0, 0.91)
	k.box(Vector3(204, 284, 4), 0.6, Vector3(0, 0, -2))
	k.mat(Color("b7a577"), 0.0, 0.91)
	k.push(Vector3(0, 0, -4.6))
	k.frame(MeshKit.round_rect(186, 267, 3, 2), MeshKit.round_rect(183, 264, 2, 2), 0.5)
	k.pop()

	k.mat(Color("5b5141"), 0.0, 0.87)
	_text(k, "AUSBILDUNG", 12, Vector3(0, 110, -5))
	_text(k, "VERTRAG", 8, Vector3(0, 94, -5))
	_strich(k, Vector2(-76, 83), Vector2(76, 83), 1.5, -5)
	_text(k, "S. FALK", 7, Vector3(52, 68, -5))

	var laengen: Array[float] = [144, 151, 129, 146, 96, 149, 140, 152, 108, 146, 132, 82]
	for i: int in range(laengen.size()):
		var y := 51.0 - i * 7.0 - floorf(i / 5.0) * 5.0
		var l := laengen[i]
		var start := -76.0 + (5.0 if i == 0 or i == 5 else 0.0)
		k.mat(Color("80735a"), 0.0, 0.93)
		_strich(k, Vector2(start, y), Vector2(start + l * 0.42, y), 1.5, -5)
		_strich(k, Vector2(start + l * 0.45, y), Vector2(start + l, y), 1.5, -5)

	k.mat(Color("595044"), 0.0, 0.9)
	for x: float in [-43.0, 43.0]:
		_strich(k, Vector2(x - 33, -95), Vector2(x + 33, -95), 1.2, -5)
		_strich(k, Vector2(x - 25, -101), Vector2(x + 25, -101), 0.7, -5)
	k.mat(Color("405e62"), 0.0, 0.9)
	_linie(k, PackedVector2Array([
		Vector2(70, -89), Vector2(63, -78), Vector2(57, -84),
		Vector2(64, -91), Vector2(53, -89), Vector2(47, -77),
		Vector2(50, -92), Vector2(43, -86), Vector2(40, -90),
		Vector2(35, -82), Vector2(31, -88), Vector2(18, -87)
	]), 1.6, -5.3)

	k.mat(Color("9a5044"), 0.0, 0.9)
	k.push(Vector3(-49, -58, -5.6), Vector3(0, 0, -12))
	k.frame(MeshKit.ngon(19, 24), MeshKit.ngon(17.3, 24), 0.6)
	k.frame(MeshKit.ngon(14.8, 24), MeshKit.ngon(14, 24), 0.6)
	_text(k, "06", 8, Vector3(0, 0, -0.9))
	k.pop()

	# Splitterkante der gesprungenen Scheibe.
	var riss := PackedVector2Array([
		Vector2(-101, 111), Vector2(-84, 99), Vector2(-80, 83),
		Vector2(-64, 70), Vector2(-67, 55), Vector2(-44, 34),
		Vector2(-36, 16), Vector2(-23, 8)
	])
	k.mat(Color("77766a"), 0.05, 0.36)
	_linie(k, riss, 1.5, -7.5)
	_linie(k, PackedVector2Array([Vector2(-64, 70), Vector2(-43, 76), Vector2(-31, 69)]), 0.9, -7.5)
	_linie(k, PackedVector2Array([Vector2(-44, 34), Vector2(-63, 24), Vector2(-69, 7)]), 0.9, -7.5)
	k.mat(Color("f4edda"), 0.1, 0.24)
	k.push(Vector3(0.9, 0.4, -0.6))
	_linie(k, riss, 0.65, -7.5)
	k.pop()

	k.mat(Color("75604a"), 0.22, 0.68)
	k.box(Vector3(46, 8, 2), 0.7, Vector3(0, 129, 8.5))
	k.mat(Color("7fd3d0"), 0.0, 0.8)
	k.box(Vector3(13, 5, 1), 0.3, Vector3(0, 129, 9.5))


# 26 — Das schmale, beschriftete Fach zwischen den Rollen ist leer.

static func _sanitasche(k: MeshKit) -> void:
	k.mat(Color("aaa99f"), 0.0, 0.92)
	_platte(k, Vector3(0, -25, 0), 340, 190, 160, 30, 12)
	k.mat(Color("d6d2c8"), 0.0, 0.94)
	_platte(k, Vector3(0, -24, -5), 334, 184, 146, 28, 10)

	# Dunkle Öffnung und zurückgeschlagener Deckel.
	k.mat(Color("454b48"), 0.0, 0.99)
	k.box(Vector3(294, 10, 112), 4, Vector3(0, 68, 0))
	k.mat(Color("bdbbb0"), 0.0, 0.94)
	k.push(Vector3(0, 86, 54), Vector3(-23, 0, 0))
	_platte(k, Vector3.ZERO, 314, 54, 18, 19, 5)
	k.mat(Color("797d74"), 0.0, 0.9)
	k.box(Vector3(276, 5, 4), 1.5, Vector3(0, 16, -9))
	k.pop()

	for i: int in 4:
		var x := -116.0 + i * 54.0
		k.mat(Color("e5dfca"), 0.0, 0.99)
		k.push(Vector3(x, 80, -12))
		k.lathe(PackedVector2Array([
			Vector2(8, -16), Vector2(22, -16), Vector2(23, 12),
			Vector2(21, 15), Vector2(8, 15), Vector2(7, 13), Vector2(8, -16)
		]), 12)
		k.mat(Color("b9b29f"), 0.0, 0.96)
		k.push(Vector3(0, 15.6, 0)).torus(15, 0.8, 12, 4).pop()
		k.pop()

	k.mat(Color("666c64"), 0.0, 0.96)
	k.push(Vector3(105, 78, -8), Vector3(90, 0, 0))
	k.frame(MeshKit.round_rect(70, 56, 9, 2), MeshKit.round_rect(61, 47, 6, 2), 13)
	k.pop()
	k.mat(Color("303632"), 0.0, 0.99)
	k.box(Vector3(58, 2, 44), 0.5, Vector3(105, 74, -8))
	k.mat(Color("c8443a"), 0.0, 0.84)
	_text(k, "SCHMERZ", 7, Vector3(105, 48, -79.5))

	# Gurt aus flachem Gewebe mit angenähten Enden.
	k.mat(Color("646c64"), 0.0, 0.94)
	k.push(Vector3(0, 0, 15), Vector3.ZERO, Vector3(1, 1, 0.48))
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-156, 20, 0), Vector3(-158, 76, 0),
		Vector3(-115, 108, 0), Vector3(-43, 111, 0),
		Vector3(49, 108, 0), Vector3(126, 91, 0), Vector3(156, 25, 0)
	]), 2), 7, 6)
	k.pop()
	k.mat(Color("797f75"), 0.0, 0.95)
	_platte(k, Vector3(-29, 111, 15), 106, 18, 13, 7, 3)

	k.mat(Color("e1ded4"), 0.0, 0.95)
	_platte(k, Vector3(0, -32, -76), 178, 132, 8, 18, 3)
	k.mat(Color("c8443a"), 0.0, 0.82)
	k.push(Vector3(0, -25, -79))
	k.extrude(PackedVector2Array([
		Vector2(-15, 44), Vector2(15, 44), Vector2(15, 15),
		Vector2(44, 15), Vector2(44, -15), Vector2(15, -15),
		Vector2(15, -44), Vector2(-15, -44), Vector2(-15, -15),
		Vector2(-44, -15), Vector2(-44, 15), Vector2(-15, 15)
	]), 2, 0.6)
	k.pop()

	for x: float in [-119.0, 119.0]:
		k.mat(Color("737b72"), 0.0, 0.94)
		k.box(Vector3(25, 137, 5), 1.5, Vector3(x, -19, -76.5))
		k.mat(Color("484e4b"), 0.4, 0.65)
		k.push(Vector3(x, -12, -78))
		k.frame(MeshKit.round_rect(39, 36, 6, 2), MeshKit.round_rect(29, 26, 3, 2), 4)
		k.pop()
		k.mat(Color("979b90"), 0.6, 0.53)
		k.box(Vector3(5, 24, 3), 0.8, Vector3(x, -9, -78.5))
		k.mat(Color("a9ada0"), 0.0, 0.95)
		for y: float in [-79.0, 37.0]:
			_strich(k, Vector2(x - 9, y), Vector2(x + 9, y), 1.1, -79.7)


# 27 — Offenes Etui mit eingelassener Mulde und handschriftlicher 41.

static func _thermometer(k: MeshKit) -> void:
	k.mat(Color("9aa0a3"), 0.72, 0.48)
	k.push(Vector3(0, -9, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(160, 50, 10, 4), 12, 2)
	k.pop()
	k.mat(Color("555e61"), 0.16, 0.83)
	k.push(Vector3(0, -2.7, -1), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(150, 42, 8, 3), 2, 0.6)
	k.pop()

	# Deckel, nach hinten aufgeklappt.
	k.mat(Color("9aa0a3"), 0.68, 0.49)
	_platte(k, Vector3(0, 4, 21), 158, 22, 6, 7, 1.4)
	k.mat(Color("c0c3c0"), 0.57, 0.55)
	_platte(k, Vector3(0, 4, 17.7), 145, 16, 1.2, 5, 0.4)
	k.mat(Color("5c6466"), 0.68, 0.55)
	for x: float in [-51.0, 51.0]:
		k.push_dir(Vector3(x, -3, 20), Vector3.RIGHT).cyl(4, 24, 10, 0.6).pop()

	# Die Glasröhre trägt eine helle Reflexkante und eine rote Kapillare.
	k.mat(Color("cbdad6"), 0.08, 0.19)
	k.push_dir(Vector3(4, 2, -6), Vector3.RIGHT)
	k.lathe(PackedVector2Array([
		Vector2(0, -68), Vector2(3.2, -68), Vector2(4, -65),
		Vector2(4, 59), Vector2(3.6, 64), Vector2(2, 66), Vector2(0, 67)
	]), 12)
	k.pop()
	k.mat(Color("a8b7b7"), 0.72, 0.22)
	k.push(Vector3(-64, 2, -6)).ellipsoid(Vector3(9, 4.2, 4.2), 12, 6).pop()
	k.mat(Color("c8443a"), 0.05, 0.31)
	k.tube(PackedVector3Array([Vector3(-61, 3, -9.9), Vector3(32, 3, -9.9)]), 0.85, 6)
	k.push(Vector3(-60, 3, -9.7)).ellipsoid(Vector3(4, 1.6, 1.3), 8, 4).pop()
	k.mat(Color("f1f3e8"), 0.0, 0.19)
	k.tube(PackedVector3Array([Vector3(-53, 5.9, -7), Vector3(60, 5.9, -7)]), 0.35, 5)

	k.mat(Color("343f42"), 0.0, 0.66)
	for i: int in 31:
		var x := -40.0 + i * 3.2
		var l := 2.7 if i % 5 == 0 else 1.4
		_strich(k, Vector2(x, 0.7), Vector2(x, 0.7 + l), 0.45, -10.6)
	for i: int in 4:
		var x := -39.0 + i * 24.0
		_text(k, str(35 + i * 2), 3.8, Vector3(x, 9, 16.4))

	k.mat(Color("7e3932"), 0.0, 0.88)
	_linie(k, PackedVector2Array([
		Vector2(62, 10), Vector2(67, 2), Vector2(57, 2)
	]), 1.2, 16.2)
	_strich(k, Vector2(59, 9), Vector2(60, -1), 1.2, 16.2)
	_linie(k, PackedVector2Array([
		Vector2(54, 7), Vector2(50, 10), Vector2(51, -1)
	]), 1.3, 16.2)

	k.mat(Color("828b8c"), 0.64, 0.44)
	for x: float in [-48.0, 46.0]:
		k.push(Vector3(x, 0, -6), Vector3(0, 0, 90))
		k.torus(5.1, 0.8, 12, 5, 180)
		k.pop()
	k.mat(Color("737c7e"), 0.72, 0.5)
	k.box(Vector3(24, 6, 4), 1, Vector3(0, -8, -23))


# 28 — Unterschiedlich vergilbte Umschläge, sämtlich unentwertet.

static func _brieftasche(k: MeshKit) -> void:
	var papier: Array[Color] = [
		Color("c1b292"), Color("d7c9a8"), Color("efe3c6"),
		Color("cfc2a1"), Color("e1d3b4"), Color("d6c6a9"),
		Color("e6dcc0")
	]
	for i: int in 7:
		var y := -23.0 + i * 7.0
		var w := 180.0 if i == 2 else 174.0 - float(i % 3) * 2.0
		var h := 130.0 if i == 2 else 124.0 - float(i % 2) * 3.0
		var x := 0.0 if i == 2 else float(i % 3 - 1) * 2.0
		var z := 0.0 if i == 2 else float(i % 2) * 3.0 - 1.5
		k.push(Vector3(x, y, z), Vector3(90, 0, 0))
		k.mat(papier[i], 0.0, 0.96)
		k.extrude(PackedVector2Array([
			Vector2(-w * 0.5, -h * 0.5),
			Vector2(w * 0.5 - 10, -h * 0.5),
			Vector2(w * 0.5, -h * 0.5 + 10),
			Vector2(w * 0.5, h * 0.5),
			Vector2(-w * 0.5 + 5, h * 0.5),
			Vector2(-w * 0.5, h * 0.5 - 5)
		]), 6.6, 0.65)
		k.mat(Color("a99a7c"), 0.0, 0.95)
		_strich(k, Vector2(-w * 0.5 + 5, 5), Vector2(-w * 0.5 + 37, 5), 1.2, -3.9)
		k.pop()

	k.push(Vector3(-2, 19, -1.5), Vector3(90, 0, 0))
	k.mat(Color("b6a887"), 0.0, 0.93)
	_linie(k, PackedVector2Array([
		Vector2(84, -50), Vector2(73, -50), Vector2(73, -60)
	]), 1.3, -4)
	k.mat(Color("f1e5c7"), 0.0, 0.96)
	k.push(Vector3(0, 0, -4.1))
	k.extrude(PackedVector2Array([
		Vector2(72, -59), Vector2(83, -48), Vector2(72, -48)
	]), 1, 0.2)
	k.pop()

	# Gezähnter Markenrand mit kleinem Sternbild.
	k.mat(Color("f5ebd2"), 0.0, 0.95)
	k.box(Vector3(29, 33, 1.3), 0.4, Vector3(-63, 37, -4))
	k.mat(Color("3f6fa8"), 0.0, 0.84)
	k.box(Vector3(25, 29, 1), 0.3, Vector3(-63, 37, -5.1))
	k.mat(Color("dce0d4"), 0.0, 0.91)
	for i: int in 7:
		for s: float in [-1.0, 1.0]:
			_strich(k, Vector2(-63 + s * 12, 25 + i * 4), Vector2(-63 + s * 14, 25 + i * 4), 1.3, -6)
	_linie(k, PackedVector2Array([
		Vector2(-72, 33), Vector2(-66, 42), Vector2(-61, 37), Vector2(-55, 46)
	]), 0.9, -6.2)
	_text(k, "8", 5, Vector3(-57, 28, -6.3))

	k.mat(Color("525a61"), 0.0, 0.91)
	_text(k, "MOREAU", 6, Vector3(33, -15, -4.3))
	for i: int in 3:
		var y := -23.0 - i * 6.0
		_strich(k, Vector2(8, y), Vector2(58 - i * 4, y + 0.8), 1.1, -4.3)
	k.pop()

	k.mat(Color("8a7753"), 0.0, 0.96)
	k.tube(PackedVector3Array([
		Vector3(-86, 21, 0), Vector3(-88, 17, 0),
		Vector3(-88, -24, 0), Vector3(-85, -28, 0),
		Vector3(85, -28, 0), Vector3(88, -24, 0),
		Vector3(88, 17, 0), Vector3(84, 24, 0),
		Vector3(-82, 24, 0), Vector3(-86, 21, 0)
	]), 2, 7, false)
	k.mat(Color("a28b60"), 0.0, 0.95)
	k.tube(PackedVector3Array([
		Vector3(0, 24, -60), Vector3(0, 19, -63),
		Vector3(0, -24, -63), Vector3(0, -28, -59),
		Vector3(0, -28, 59), Vector3(0, -24, 63),
		Vector3(0, 19, 63), Vector3(0, 25, 58),
		Vector3(0, 26, 5), Vector3(0, 25, -55), Vector3(0, 24, -60)
	]), 2, 7, false)
	k.push(Vector3(0, 26, 0), Vector3(0, 28, 0))
	k.torus(5.5, 2, 12, 6)
	k.pop()
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(3, 26, 2), Vector3(11, 28, 8), Vector3(20, 27, 4),
		Vector3(14, 26, -3), Vector3(3, 27, -1), Vector3(-17, 25, -13)
	]), 2), 1.8, 6)
	k.tube(PackedVector3Array([
		Vector3(-3, 26, 1), Vector3(-14, 26, 8), Vector3(-24, 24, 7)
	]), 1.6, 6)


# 29 — Gerippte Vorratsdose mit rissiger Erde und einem letzten Blatt.

static func _pflanze(k: MeshKit) -> void:
	k.mat(Color("8a5a3f"), 0.45, 0.78)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(73, 0), Vector2(77, 3),
		Vector2(77, 9), Vector2(75, 12), Vector2(75, 101),
		Vector2(78, 105), Vector2(78, 111), Vector2(73, 111),
		Vector2(72, 105), Vector2(72, 8), Vector2(0, 8)
	]), 24)
	k.mat(Color("6d665e"), 0.68, 0.59)
	for y: float in [4.0, 109.0]:
		k.push(Vector3(0, y, 0)).torus(77, 3, 24, 6).pop()
	k.mat(Color("a57553"), 0.42, 0.72)
	for y: float in [21.0, 31.0, 77.0, 87.0, 97.0]:
		k.push(Vector3(0, y, 0)).torus(75, 1.6, 20, 5).pop()

	# Rest eines alten Papieretiketts.
	k.mat(Color("b39b74"), 0.0, 0.94)
	k.push(Vector3(0, 0, 0), Vector3(0, 53, 0))
	k.lathe(PackedVector2Array([Vector2(75.8, 37), Vector2(75.8, 70)]), 12, 38, 74)
	k.pop()

	k.mat(Color("514236"), 0.0, 1.0)
	k.push(Vector3(0, 98, 0)).cyl(71.8, 9, 24, 1.3).pop()
	k.mat(Color("76604a"), 0.0, 1.0)
	for i: int in 8:
		var t := TAU * i / 8.0
		var r := 35.0 + float(i % 3) * 9.0
		k.push(Vector3(cos(t) * r, 102, sin(t) * r))
		k.ellipsoid(Vector3(10 + i % 3, 3.5, 7), 7, 4)
		k.pop()
	k.mat(Color("302a24"), 0.0, 1.0)
	k.push(Vector3(0, 103.2, 0), Vector3(90, 0, 0))
	_linie(k, PackedVector2Array([
		Vector2(-61, -8), Vector2(-37, -14), Vector2(-24, 1),
		Vector2(-6, -4), Vector2(15, 9), Vector2(23, 33), Vector2(36, 49)
	]), 2, 0)
	_linie(k, PackedVector2Array([Vector2(15, 9), Vector2(32, 3), Vector2(51, 10)]), 1.5, 0)
	k.pop()

	k.mat(Color("70563b"), 0.0, 0.95)
	_ast(k, PackedVector3Array([
		Vector3(-5, 99, 2), Vector3(-8, 128, 1), Vector3(2, 159, 4),
		Vector3(-4, 191, 6), Vector3(11, 212, 4), Vector3(8, 242, 0),
		Vector3(20, 263, -3), Vector3(18, 280, -3)
	]), PackedFloat32Array([6, 5.5, 4.7, 4.1, 3.3, 2.5, 1.6, 0.1]))
	k.mat(Color("806548"), 0.0, 0.95)
	_ast(k, PackedVector3Array([
		Vector3(0, 155, 4), Vector3(-23, 176, 1), Vector3(-46, 183, -5),
		Vector3(-58, 201, -7), Vector3(-61, 220, -8)
	]), PackedFloat32Array([3.8, 3, 2.1, 1.4, 0.25]))
	_ast(k, PackedVector3Array([
		Vector3(-45, 183, -5), Vector3(-61, 180, 1), Vector3(-73, 188, 3)
	]), PackedFloat32Array([1.9, 1.2, 0.2]))
	_ast(k, PackedVector3Array([
		Vector3(10, 211, 4), Vector3(34, 218, 1), Vector3(48, 233, 3),
		Vector3(54, 251, 2)
	]), PackedFloat32Array([2.9, 2.2, 1.4, 0.2]))
	_ast(k, PackedVector3Array([
		Vector3(8, 241, 0), Vector3(-13, 251, 6), Vector3(-23, 266, 9)
	]), PackedFloat32Array([2.2, 1.3, 0.2]))
	_ast(k, PackedVector3Array([
		Vector3(-6, 130, 1), Vector3(16, 147, 23), Vector3(33, 153, 32),
		Vector3(43, 149, 38)
	]), PackedFloat32Array([3, 2.2, 1.2, 0.2]))

	k.mat(Color("687747"), 0.0, 0.82)
	k.tube(PackedVector3Array([Vector3(34, 218, 1), Vector3(44, 215, -5)]), 1.2, 6)
	var blatt := PackedVector3Array([
		Vector3(43, 215, -5), Vector3(51, 222, -8),
		Vector3(64, 220, -11), Vector3(75, 209, -15),
		Vector3(62, 203, -13), Vector3(49, 206, -9),
		Vector3(58, 213, -15)
	])
	for i: int in 6:
		var j := (i + 1) % 6
		k.mat(Color("779451") if i < 3 else Color("56783e"), 0.0, 0.78)
		k.tri(k.vert(blatt[i], Vector3.FORWARD), k.vert(blatt[j], Vector3.FORWARD), k.vert(blatt[6], Vector3.FORWARD))
		k.mat(Color("79905b"), 0.0, 0.88)
		k.tri(k.vert(blatt[i], Vector3.BACK), k.vert(blatt[j], Vector3.BACK), k.vert(blatt[6], Vector3.BACK))
	k.mat(Color("a4b67a"), 0.0, 0.81)
	k.tube(PackedVector3Array([blatt[0], blatt[6], blatt[3]]), 0.55, 5)


# 30 — Blank geriebenes Messing, zwei verschiedene Bartprofile.

static func _schluessel(k: MeshKit) -> void:
	k.mat(Color("b8913a"), 0.92, 0.19)
	k.push(Vector3(0, 27, 0))
	k.frame(MeshKit.round_rect(40, 30, 13, 5), MeshKit.round_rect(29, 19, 8, 5), 6)
	k.pop()
	k.mat(Color("e0bd68"), 0.94, 0.16)
	k.push(Vector3(0, 27, -3.35))
	k.frame(MeshKit.round_rect(36, 26, 11, 4), MeshKit.round_rect(34, 24, 10, 4), 0.7)
	k.pop()

	k.mat(Color("b8913a"), 0.94, 0.18)
	k.lathe(PackedVector2Array([
		Vector2(0, -45), Vector2(2.6, -45), Vector2(3.8, -43),
		Vector2(3.8, -15), Vector2(4.5, -13), Vector2(4.5, -10),
		Vector2(3.8, -8), Vector2(3.8, 8), Vector2(5, 10),
		Vector2(5, 14), Vector2(4, 16), Vector2(0, 16)
	]), 16)
	k.mat(Color("dfbb65"), 0.93, 0.17)
	for y: float in [-12.0, 11.0]:
		k.push(Vector3(0, y, 0)).torus(4.4, 0.6, 16, 6).pop()

	k.mat(Color("c9a04a"), 0.94, 0.18)
	k.extrude(PackedVector2Array([
		Vector2(2, -18), Vector2(15, -18), Vector2(15, -23),
		Vector2(11, -23), Vector2(11, -28), Vector2(17, -28),
		Vector2(17, -34), Vector2(13, -34), Vector2(13, -38),
		Vector2(16, -38), Vector2(16, -42), Vector2(2, -42)
	]), 5.2, 0.65)
	k.mat(Color("b8913a"), 0.94, 0.21)
	k.extrude(PackedVector2Array([
		Vector2(-2, -18), Vector2(-12, -18), Vector2(-12, -21),
		Vector2(-17, -21), Vector2(-17, -27), Vector2(-10, -27),
		Vector2(-10, -32), Vector2(-15, -32), Vector2(-15, -36),
		Vector2(-11, -36), Vector2(-11, -42), Vector2(-2, -42)
	]), 5.2, 0.65)

	# Kurzer Knoten mit zwei aufgefaserten Enden.
	k.mat(Color("6b7175"), 0.0, 0.96)
	k.push(Vector3(8, 39, 0), Vector3(0, 0, 90))
	k.torus(3.6, 1.1, 12, 6)
	k.pop()
	k.tube(PackedVector3Array([
		Vector3(8, 39, -3.4), Vector3(11, 42, -3.4), Vector3(16, 44, -2)
	]), 1, 6)
	k.mat(Color("9da19c"), 0.0, 0.98)
	for i: int in 3:
		k.tube(PackedVector3Array([
			Vector3(15, 43.5, -2), Vector3(16 + i, 44.6 - i, -2 + i * 0.7)
		]), 0.35, 5)


# 31 — Die Figuren sind als flache, leicht erhabene Fotoflächen aufgebaut.

static func _foto_gruppe(k: MeshKit) -> void:
	k.mat(Color("3a3d40"), 0.72, 0.53)
	k.frame(MeshKit.round_rect(260, 190, 8, 4), MeshKit.round_rect(244, 174, 4, 4), 15)
	k.mat(Color("55595a"), 0.54, 0.67)
	_platte(k, Vector3(0, 0, 3), 247, 177, 8, 5, 1.5)
	k.mat(Color("c9b78a"), 0.0, 0.91)
	k.box(Vector3(245, 175, 2), 0.4, Vector3(0, 0, -1.5))
	k.mat(Color("77766a"), 0.0, 0.89)
	k.box(Vector3(229, 155, 1), 0.3, Vector3(0, 3, -3))

	k.mat(Color("4a5050"), 0.0, 0.88)
	_scheibe(k, Vector3(0, 12, -3.8), 66, 0.8, 24)
	k.mat(Color("aba282"), 0.0, 0.86)
	k.push(Vector3(0, 12, -4.5))
	k.frame(MeshKit.ngon(65, 24), MeshKit.ngon(58, 24), 0.6)
	k.pop()
	k.mat(Color("656862"), 0.0, 0.88)
	_strich(k, Vector2(0, 69), Vector2(0, -44), 2.5, -4.9)
	for i: int in 8:
		var a := TAU * i / 8.0
		var p := Vector2(cos(a), sin(a))
		_strich(k, Vector2(0, 12) + p * 59, Vector2(0, 12) + p * 64, 2.8, -5)

	var stoff: Array[Color] = [
		Color("635f52"), Color("93856c"), Color("777b70"),
		Color("524e45"), Color("8b816b"), Color("656963"),
		Color("918370"), Color("4e5554"), Color("716350")
	]
	for i: int in 9:
		var hinten := i < 5
		var x := -84.0 + i * 42.0 if hinten else -63.0 + (i - 5) * 42.0
		var y := 21.0 + float(i % 3) * 3 if hinten else -18.0 + float(i % 2) * 4
		var z := -5.2 if hinten else -6.3
		k.push(Vector3(x, y, z))
		k.mat(stoff[i], 0.0, 0.93)
		k.extrude(PackedVector2Array([
			Vector2(-18, -38), Vector2(-17, -16), Vector2(-12, -10),
			Vector2(-6, -8), Vector2(6, -8), Vector2(13, -11),
			Vector2(17, -17), Vector2(18, -38)
		]), 0.6, 0.0)
		k.mat(Color("c9b78a") if i % 3 != 1 else Color("b49c78"), 0.0, 0.91)
		k.push(Vector3(0, 1, -0.45))
		k.extrude(PackedVector2Array([
			Vector2(-8, 7), Vector2(-5, 11), Vector2(3, 11),
			Vector2(8, 7), Vector2(8, -2), Vector2(4, -8),
			Vector2(-3, -8), Vector2(-8, -3)
		]), 0.5, 0.0)
		k.pop()
		k.mat(Color("4a4942") if i % 2 == 0 else Color("625a49"), 0.0, 0.88)
		k.push(Vector3(0, 0, -0.8))
		k.extrude(PackedVector2Array([
			Vector2(-9, 4), Vector2(-8, 10), Vector2(-3, 14),
			Vector2(5, 13), Vector2(9, 9), Vector2(9, 3),
			Vector2(5, 7), Vector2(-4, 8)
		]), 0.25, 0.0)
		k.pop()
		k.mat(Color("b4a78a"), 0.0, 0.94)
		_linie(k, PackedVector2Array([
			Vector2(-7, -10), Vector2(0, -17), Vector2(7, -10)
		]), 1.5, -1)
		_strich(k, Vector2(0, -17), Vector2(0, -35), 0.9, -1)
		if i != 2:
			k.mat(Color("615744"), 0.0, 0.88)
			_strich(k, Vector2(-5, 2), Vector2(-2, 2), 1.1, -1.1)
			_strich(k, Vector2(2, 2), Vector2(5, 2), 1.1, -1.1)
		else:
			k.mat(Color("e1d0a6"), 0.0, 0.99)
			for j: int in 6:
				_strich(k, Vector2(-10 + j * 2, 9), Vector2(-3 + j * 2, -7), 2.2, -1.3)
			k.mat(Color("3f403b"), 0.0, 0.98)
			_strich(k, Vector2(-9, -4), Vector2(8, 7), 2.2, -1.9)
			_strich(k, Vector2(-6, -8), Vector2(10, 3), 1.4, -1.9)
		k.pop()

	k.mat(Color("635e4e"), 0.0, 0.9)
	_text(k, "TEAM", 5, Vector3(0, -80, -3.2))
	k.mat(Color("797b77"), 0.67, 0.55)
	for x: float in [-100.0, 100.0]:
		k.box(Vector3(14, 9, 2), 0.6, Vector3(x, 80, 6.5))


# 32 — Sieben Kammzungen. Die letzte liegt schief auf einem Stift.

static func _spieluhr(k: MeshKit) -> void:
	k.mat(Color("7a3a34"), 0.0, 0.63)
	_platte(k, Vector3(0, -34, 0), 90, 12, 90, 5, 2.2)
	k.mat(Color("4c3029"), 0.0, 0.79)
	k.box(Vector3(82, 3, 82), 1, Vector3(0, -28, 0))
	k.mat(Color("b8a06a"), 0.78, 0.42)
	k.box(Vector3(72, 3, 68), 1, Vector3(-5, -25, -2))

	# Aufgestellter Holzdeckel mit Messingeinfassung.
	k.mat(Color("7a3a34"), 0.0, 0.69)
	_platte(k, Vector3(0, 6, 40), 88, 68, 10, 5, 1.5)
	k.mat(Color("a7834e"), 0.74, 0.47)
	k.push(Vector3(0, 6, 34.6))
	k.frame(MeshKit.round_rect(79, 59, 5, 3), MeshKit.round_rect(75, 55, 4, 3), 1.2)
	k.pop()
	k.mat(Color("51322b"), 0.0, 0.81)
	_platte(k, Vector3(0, 6, 34), 71, 51, 1.5, 5, 0.5)
	k.mat(Color("cbb57d"), 0.77, 0.4)
	_ring(k, Vector3(0, 11, 32.5), 10, 0.8, 16)
	for i: int in 6:
		var a := TAU * i / 6.0
		_strich(k, Vector2(0, 11) + Vector2.from_angle(a) * 3, Vector2(0, 11) + Vector2.from_angle(a) * 8, 1, 31.5)

	for x: float in [-30.0, 20.0]:
		k.mat(Color("967c48"), 0.8, 0.5)
		k.box(Vector3(5, 23, 22), 1.5, Vector3(x, -13, 3))
		k.mat(Color("d3b878"), 0.84, 0.34)
		k.push_dir(Vector3(x, -2, 3), Vector3.RIGHT).cyl(7, 6, 12, 0.7).pop()

	k.mat(Color("b8a06a"), 0.86, 0.35)
	k.push_dir(Vector3(-5, -2, 3), Vector3.RIGHT)
	k.lathe(PackedVector2Array([
		Vector2(0, -23), Vector2(12, -23), Vector2(14, -21),
		Vector2(14, 21), Vector2(12, 23), Vector2(0, 23)
	]), 20)
	k.pop()
	k.mat(Color("e0c88c"), 0.88, 0.29)
	for i: int in 7:
		for j: int in 3:
			var a := 0.29 + float((i * 3 + j * 5) % 13) * 0.42
			var n := Vector3(0, cos(a), sin(a))
			var p := Vector3(-23 + i * 6, -2, 3) + n * 14
			k.push_dir(p, n).cyl(0.85, 3, 6, 0.0).pop()

	k.mat(Color("746b54"), 0.79, 0.48)
	k.box(Vector3(47, 6, 8), 1, Vector3(-5, -16, -29))
	for i: int in 7:
		var x := -23.0 + i * 6.0
		k.mat(Color("b8b8a6"), 0.86, 0.38)
		if i == 6:
			k.tube(PackedVector3Array([
				Vector3(x, -13, -28), Vector3(x, -9, -20),
				Vector3(x - 2, -5, -14), Vector3(x - 3, -3, -11)
			]), 1.45, 6)
		else:
			k.push(Vector3(x, -10, -20), Vector3(-20, 0, 0))
			k.box(Vector3(3.4, 1.3, 18 + i * 0.5), 0.35)
			k.pop()

	k.mat(Color("b8a06a"), 0.81, 0.39)
	k.push_dir(Vector3(29, -2, 3), Vector3.RIGHT).cyl(2.6, 20, 10, 0.5).pop()
	k.tube(PackedVector3Array([
		Vector3(36, -2, 3), Vector3(38, -2, 3),
		Vector3(38, 13, -4), Vector3(38, 15, -7)
	]), 2, 8)
	k.mat(Color("64382d"), 0.0, 0.54)
	k.push_dir(Vector3(40, 15, -7), Vector3.RIGHT).cyl(4, 10, 12, 1.2).pop()
	k.mat(Color("d2b579"), 0.81, 0.35)
	for x: float in [-24.0, 14.0]:
		k.push_dir(Vector3(x, -23, 32), Vector3.RIGHT).cyl(3.2, 16, 10, 0.6).pop()


# 33 — Vier erledigte Kästchen, die letzte Zeile ist unberührt.

static func _notizzettel(k: MeshKit) -> void:
	k.mat(Color("777d7c"), 0.65, 0.65)
	_platte(k, Vector3(0, 0, 3.5), 120, 150, 3, 7, 0.8)
	k.mat(Color("515959"), 0.65, 0.72)
	k.push(Vector3(0, 0, 1.5))
	k.frame(MeshKit.round_rect(114, 144, 6, 3), MeshKit.round_rect(110, 140, 5, 3), 1)
	k.pop()

	k.mat(Color("e6cfa6"), 0.0, 0.96)
	k.push(Vector3(0, -3, 0.6))
	k.extrude(PackedVector2Array([
		Vector2(-50, 65), Vector2(49, 62), Vector2(52, -47),
		Vector2(39, -65), Vector2(8, -63), Vector2(-46, -66),
		Vector2(-51, -30)
	]), 1.4, 0.35)
	k.pop()
	k.mat(Color("bba47c"), 0.0, 0.97)
	k.push(Vector3(0, -3, -0.7))
	k.extrude(PackedVector2Array([
		Vector2(39, -64), Vector2(51, -47), Vector2(37, -48)
	]), 0.8, 0.2)
	k.pop()

	k.mat(Color("6e614b"), 0.0, 0.93)
	for i: int in 5:
		var y := 31.0 - i * 19.0
		var x := 24.0 + float(i % 2) * 0.9
		_linie(k, PackedVector2Array([
			Vector2(x - 7, y + 7), Vector2(x + 7, y + 6.5),
			Vector2(x + 6.5, y - 7), Vector2(x - 7, y - 6),
			Vector2(x - 7, y + 7)
		]), 1.4, -0.9)
		_strich(k, Vector2(8, y + 2), Vector2(-26 - i % 3 * 4, y + 2.5), 1.3, -0.9)
		_strich(k, Vector2(8, y - 2), Vector2(-17 - i % 2 * 8, y - 2.5), 0.8, -0.9)
		if i < 4:
			k.mat(Color("465955"), 0.0, 0.92)
			_linie(k, PackedVector2Array([
				Vector2(x + 6, y + 1), Vector2(x + 1, y - 5),
				Vector2(x - 10 - i % 2 * 2, y + 10)
			]), 2.2, -1.6)
			k.mat(Color("6e614b"), 0.0, 0.93)

	k.mat(Color("5b5050"), 0.47, 0.68)
	_scheibe(k, Vector3(-4, 55, -1.2), 14, 2, 20)
	k.mat(Color("c8443a"), 0.12, 0.54)
	_scheibe(k, Vector3(-4, 55, -3.3), 13.5, 3.4, 24)
	k.mat(Color("dc6753"), 0.1, 0.49)
	_ring(k, Vector3(-4, 55, -4.3), 10.5, 0.65, 20)


# 34 — Nur der Anfang des Namens blieb lesbar.

static func _spind_namen(k: MeshKit) -> void:
	k.mat(Color("8a9196"), 0.77, 0.53)
	_platte(k, Vector3(0, 0, 1), 200, 70, 8, 8, 1.6)
	k.mat(Color("6b7175"), 0.72, 0.67)
	k.push(Vector3(0, 0, -3.3))
	k.frame(MeshKit.round_rect(192, 62, 6, 3), MeshKit.round_rect(188, 58, 5, 3), 0.8)
	k.pop()
	k.mat(Color("a0a4a4"), 0.58, 0.6)
	_platte(k, Vector3(0, 0, -3.2), 144, 42, 1.2, 4, 0.4)

	k.mat(Color("30383b"), 0.12, 0.77)
	_text(k, "AN", 24, Vector3(43, 0, -4.4))

	# Einzelne stehengebliebene Reste der weiteren Buchstaben.
	k.mat(Color("555d60"), 0.14, 0.79)
	for i: int in 5:
		var x := 14.0 - i * 15.0
		_strich(k, Vector2(x, -11), Vector2(x + 0.6, -5 + i % 3), 2.8, -4.4)
		_strich(k, Vector2(x - 3, 10), Vector2(x + 5, 10), 2.1, -4.4)
		if i % 2 == 0:
			_strich(k, Vector2(x - 4, 1), Vector2(x + 3, 1), 2.5, -4.4)

	# Dunkle Kerben und aufgeworfene blanke Späne.
	for i: int in 13:
		var x := 23.0 - i * 6.9
		var a := Vector2(x + 4, 13 - i % 4)
		var b := Vector2(x - 3, 2 + i % 3)
		var c := Vector2(x - 8 - i % 2 * 3, -12 + i % 5)
		k.mat(Color("42494b"), 0.44, 0.83)
		_linie(k, PackedVector2Array([a, b, c]), 2.7 + float(i % 3) * 0.4, -4.7)
		k.mat(Color("c3c6bf"), 0.88, 0.36)
		var offset := Vector2(1.7, -0.2)
		_linie(k, PackedVector2Array([a + offset, b + offset, c + offset]), 0.85, -5)

	k.mat(Color("485052"), 0.48, 0.8)
	_linie(k, PackedVector2Array([
		Vector2(23, -8), Vector2(4, -4), Vector2(-14, -7),
		Vector2(-32, -3), Vector2(-63, -6)
	]), 1.6, -4.95)
	for x: float in [-86.0, 86.0]:
		k.mat(Color("51585a"), 0.68, 0.68)
		_scheibe(k, Vector3(x, 0, -3.4), 7, 1.2, 16)
		_schlitz(k, Vector3(x, 0, -3.5), 5.4, 32 if x < 0 else -21)


# 35 — Unregelmäßig eingedrückter Mantel. Der Henkel bleibt innerhalb
# der äußeren Breite, der Schraubbecher ist das breiteste Drehteil.

static func _thermoskanne(k: MeshKit) -> void:
	k.mat(Color("4f6a4a"), 0.44, 0.53)
	var hoehen: Array[float] = [10, 16, 28, 65, 92, 112, 132, 151, 170, 190, 220, 232, 241]
	var radien: Array[float] = [42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 43, 35]
	var ringe: Array[PackedInt32Array] = []
	var seiten := 24
	for j: int in range(hoehen.size()):
		var reihe := PackedInt32Array()
		for i: int in range(seiten):
			var a := TAU * i / seiten
			var y := hoehen[j]
			var da := wrapf(a + PI * 0.5 - 0.25, -PI, PI)
			var dr := da / 0.58
			var dy := (y - 132.0) / 42.0
			var f := maxf(0.0, 1.0 - dr * dr - dy * dy)
			var r := radien[j] - 11.0 * f * f
			var p := Vector3(cos(a) * r, y, sin(a) * r)
			var tangent := Vector3(-sin(a), 0, cos(a))
			var n := Vector3(cos(a), 0, sin(a))
			n -= tangent * (44.0 * dr * f / (0.58 * r))
			n.y = -44.0 * dy * f / 42.0
			if j == 0:
				n.y = -0.5
			elif j >= 11:
				n.y = 0.6
			reihe.push_back(k.vert(p, n.normalized()))
		ringe.push_back(reihe)
	for j: int in range(ringe.size() - 1):
		for i: int in range(seiten):
			var b := (i + 1) % seiten
			k.quad(ringe[j][i], ringe[j][b], ringe[j + 1][b], ringe[j + 1][i])

	k.mat(Color("a9b0b5"), 0.81, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(42, 0), Vector2(47, 3),
		Vector2(48, 7), Vector2(48, 15), Vector2(46, 18),
		Vector2(43, 18), Vector2(43, 9), Vector2(0, 9)
	]), 24)
	k.mat(Color("333b35"), 0.13, 0.84)
	k.push(Vector3(0, 3, 0)).torus(43, 2.8, 24, 6).pop()
	k.mat(Color("a9b0b5"), 0.82, 0.37)
	k.lathe(PackedVector2Array([
		Vector2(0, 235), Vector2(38, 235), Vector2(40, 239),
		Vector2(40, 247), Vector2(36, 251), Vector2(34, 257),
		Vector2(0, 257)
	]), 24)
	k.mat(Color("343f37"), 0.07, 0.8)
	k.push(Vector3(0, 249, 0)).cyl(42, 6, 24, 1).pop()

	# Umgedrehter Trinkbecher, zwei umlaufende schmale Sicken.
	k.mat(Color("4f6a4a"), 0.44, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0, 251), Vector2(47, 251), Vector2(50, 255),
		Vector2(50, 262), Vector2(48, 266), Vector2(46, 301),
		Vector2(43, 307), Vector2(39, 310), Vector2(0, 310)
	]), 24)
	k.mat(Color("a9b0b5"), 0.84, 0.34)
	k.push(Vector3(0, 255, 0)).torus(48.4, 1.6, 24, 6).pop()
	k.push(Vector3(0, 302, 0)).torus(45, 1.4, 24, 6).pop()

	# Flach angelegter Klapphenkel an der Rückseite.
	k.mat(Color("939e9c"), 0.78, 0.44)
	for y: float in [70.0, 206.0]:
		k.box(Vector3(37, 17, 9), 2, Vector3(0, y, 44))
		k.push_dir(Vector3(0, y, 46), Vector3.RIGHT).cyl(4, 41, 12, 0.7).pop()
	k.mat(Color("354b38"), 0.2, 0.67)
	k.push(Vector3(0, 0, 45), Vector3.ZERO, Vector3(1, 1, 0.55))
	k.tube(PackedVector3Array([
		Vector3(-15, 70, 0), Vector3(-24, 79, -4),
		Vector3(-25, 96, -6), Vector3(-25, 183, -6),
		Vector3(-23, 197, -4), Vector3(-15, 206, 0)
	]), 6.5, 8)
	k.pop()
	k.mat(Color("3f8fbf"), 0.08, 0.71)
	k.push(Vector3(0, 200, -46.5))
	k.extrude(MeshKit.round_rect(22, 9, 3, 2), 1.4, 0.4)
	k.pop()
	k.mat(Color("d6d5bd"), 0.0, 0.76)
	_text(k, "02", 5, Vector3(0, 200, -47.8))


# 36 — Offene, elliptische Helmschale mit Innenkante und Seitenmarken.

static func _helm_team(k: MeshKit) -> void:
	# Y = 0 am tiefsten Punkt des Riemens.
	k.mat(Color("d9b44a"), 0.12, 0.57)
	k.push(Vector3(0, 0, 9), Vector3.ZERO, Vector3(1, 1, 1.12))
	k.lathe(PackedVector2Array([
		Vector2(108, 54), Vector2(110, 60), Vector2(109, 77),
		Vector2(105, 98), Vector2(97, 119), Vector2(84, 137),
		Vector2(65, 151), Vector2(39, 159), Vector2(15, 162),
		Vector2(0, 162), Vector2(0, 156), Vector2(15, 156),
		Vector2(38, 153), Vector2(62, 145), Vector2(79, 131),
		Vector2(91, 115), Vector2(100, 95), Vector2(104, 75),
		Vector2(103, 56), Vector2(108, 54)
	]), 28, 48)
	k.pop()

	# Der vordere Schirm ist länger als der Nackenschutz.
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	for i: int in 32:
		var t := TAU * i / 32.0
		var s := sin(t)
		var z := s * (159.0 if s < 0.0 else 141.0)
		aussen.push_back(Vector2(cos(t) * 120, z))
		innen.push_back(Vector2(cos(t) * 101, s * 113))
	k.mat(Color("c6a03d"), 0.13, 0.61)
	k.push(Vector3(0, 55, 9), Vector3(90, 0, 0))
	k.frame(aussen, innen, 7)
	k.pop()
	k.mat(Color("edc65b"), 0.12, 0.54)
	var rand := PackedVector3Array()
	for i: int in 33:
		var t := TAU * i / 32.0
		var s := sin(t)
		var z := s * (156.5 if s < 0.0 else 138.5)
		rand.push_back(Vector3(cos(t) * 117.5, 56, z + 9))
	k.tube(rand, 2.4, 6, false)

	# Drei längs gepresste Versteifungsrippen.
	for x: float in [-34.0, 0.0, 34.0]:
		var ab := absf(x) / 34.0
		k.mat(Color("e6c059"), 0.13, 0.55)
		var weg := PackedVector3Array([
			Vector3(x, 91 - ab * 4, -105 + ab * 8),
			Vector3(x, 119 - ab * 6, -91 + ab * 8),
			Vector3(x, 144 - ab * 7, -61 + ab * 5),
			Vector3(x, 159 - ab * 7, -27),
			Vector3(x, 164 - ab * 7, 9),
			Vector3(x, 159 - ab * 7, 45),
			Vector3(x, 143 - ab * 7, 79 - ab * 5),
			Vector3(x, 115 - ab * 5, 108 - ab * 8)
		])
		k.tube(weg, 6 if x == 0 else 5, 8)

	k.mat(Color("2f3235"), 0.13, 0.82)
	k.push(Vector3(0, 52, 9), Vector3.ZERO, Vector3(1, 1, 1.12))
	k.torus(99, 4, 24, 6)
	k.pop()

	# Der weiche Riemen liegt leicht schief im Helm.
	k.mat(Color("3d4140"), 0.0, 0.96)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 1.6))
	k.tube(PackedVector3Array([
		Vector3(-100, 61, 1), Vector3(-91, 42, -3),
		Vector3(-71, 24, -9), Vector3(-43, 10, -15),
		Vector3(-13, 5, -19), Vector3(17, 5, -18),
		Vector3(49, 15, -13), Vector3(77, 34, -6),
		Vector3(99, 60, 1)
	]), 5, 8)
	k.pop()
	k.mat(Color("6b7066"), 0.55, 0.57)
	k.push(Vector3(30, 10, -26), Vector3(0, 0, 15))
	k.frame(MeshKit.round_rect(29, 17, 4, 2), MeshKit.round_rect(21, 10, 2, 2), 5)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(Color("666a62"), 0.69, 0.57)
		k.push_dir(Vector3(s * 108, 66, 10), Vector3(s, 0, 0))
		k.cyl(6, 5, 12, 0.8)
		k.pop()

	# Neunzehn getrennte Pinselstriche auf der gekrümmten linken Seite.
	# Größere Lücken nach jedem fünften Strich.
	k.mat(Color("2f3235"), 0.0, 0.91)
	for i: int in 19:
		var t := -0.64 + i * 0.061 + floorf(i / 5.0) * 0.055
		var y0 := 77.0 + float(i % 3) * 1.4
		var y1 := 97.0 + float((i * 3) % 5)
		if i == 18:
			y0 = 70
			y1 = 109
		var pfad := PackedVector3Array()
		for j: int in 4:
			var f := j / 3.0
			var y := lerpf(y0, y1, f)
			var r := 110.0
			if y <= 77:
				r = 110.0 - (y - 60.0) / 17.0
			elif y <= 98:
				r = 109.0 - (y - 77.0) * 4.0 / 21.0
			else:
				r = 105.0 - (y - 98.0) * 8.0 / 21.0
			var a := t + f * 0.018 + sin(i * 2.7 + j) * 0.004
			pfad.push_back(Vector3(-cos(a) * (r + 0.9), y, 9 + sin(a) * (r + 0.9) * 1.12))
		k.tube(pfad, 1.35 if i < 18 else 1.8, 5)

	k.mat(Color("8b9367"), 0.0, 0.79)
	k.push(Vector3(0, 73, -113), Vector3(-5, 0, 0))
	k.extrude(MeshKit.round_rect(35, 13, 4, 2), 2, 0.5)
	k.pop()
	k.mat(Color("393c37"), 0.0, 0.85)
	_text(k, "05", 8, Vector3(0, 73, -115))

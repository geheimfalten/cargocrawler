extends RefCounted
## Elektronikschrott, Nr. 15 bis 27.
## Lokale Modellmasse in Millimetern, Umrechnung beim Aufbau.

static func ids() -> PackedStringArray:
	return [
		"j_sicherung_durch",
		"j_platine_defekt",
		"j_antenne",
		"j_visier",
		"j_kuehlkoerper",
		"j_steuerchip",
		"j_display",
		"j_sensor",
		"j_lautsprecher",
		"j_funkmodul",
		"j_netzteil",
		"j_kameralinse",
		"j_datenkabel"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 180, 0), Vector3.ONE * 0.001)
	match id:
		"j_sicherung_durch": _sicherung(k)
		"j_platine_defekt": _platine(k)
		"j_antenne": _antenne(k)
		"j_visier": _visier(k)
		"j_kuehlkoerper": _kuehlkoerper(k)
		"j_steuerchip": _steuerchip(k)
		"j_display": _display(k)
		"j_sensor": _sensor(k)
		"j_lautsprecher": _lautsprecher(k)
		"j_funkmodul": _funkmodul(k)
		"j_netzteil": _netzteil(k)
		"j_kameralinse": _kameralinse(k)
		"j_datenkabel": _datenkabel(k)
	k.pop()
	return k.recenter()


static func _druck(k: MeshKit, p: Vector3, text: String, h: float, farbe: Color) -> void:
	k.mat(farbe, 0.02, 0.72).push(p).label(text, h).pop()


static func _scheibe(k: MeshKit, p: Vector3, r: float, tiefe: float, seiten: int = 12) -> void:
	k.push_dir(p, Vector3.BACK).cyl(r, tiefe, seiten, 0.0).pop()


static func _ring(k: MeshKit, p: Vector3, r: float, dicke: float, seg: int = 18) -> void:
	k.push_dir(p, Vector3.BACK).torus(r, dicke, seg, 6).pop()


static func _schrauben(k: MeshKit, x: float, y: float, z: float, r: float) -> void:
	k.mat(Color("a2a7a5"), 0.85, 0.39)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_scheibe(k, Vector3(sx * x, sy * y, z + 0.45), r, 1.3, 10)
			k.mat(Color("252a2c"), 0.45, 0.65)
			k.push(Vector3(sx * x, sy * y, z + 1.35), Vector3(0, 0, sx * sy * 24))
			k.box(Vector3(r * 1.35, 0.8, 0.7), 0.0)
			k.pop()
			k.mat(Color("a2a7a5"), 0.85, 0.39)


static func _brand(k: MeshKit, p: Vector3, breite: float, hoehe: float) -> void:
	var rand := PackedVector2Array()
	var kern := PackedVector2Array()
	for i: int in 13:
		var w := TAU * float(i) / 13.0
		var d := Vector2(cos(w) * breite, sin(w) * hoehe)
		rand.push_back(d * (0.86 + 0.14 * sin(5.0 * w + 0.4)))
		kern.push_back(d * (0.61 + 0.12 * cos(4.0 * w)))
	k.push(p)
	k.mat(Color("573825"), 0.08, 0.91).extrude(rand, 1.2, 0.0)
	k.mat(Color("191715"), 0.03, 0.97).push(Vector3(0, 0, 0.7))
	k.extrude(kern, 1.2, 0.0).pop()
	k.pop()


static func _ader(k: MeshKit, punkte: PackedVector3Array, r: float, farbe: Color) -> void:
	k.mat(farbe, 0.03, 0.65).tube(punkte, r, 6)
	var ende := punkte[punkte.size() - 1]
	var richtung := (ende - punkte[punkte.size() - 2]).normalized()
	k.mat(Color("c77b46"), 0.86, 0.38)
	k.tube(PackedVector3Array([ende - richtung * 0.7, ende + richtung * 4.5]), r * 0.56, 6)


static func _sicherung(k: MeshKit) -> void:
	# Patronensicherung mit verkohltem Keramikkern und offenem Sichtfenster.
	k.mat(Color("3a3530"), 0.08, 0.86)
	k.cyl(8.5, 43, 16, 1.0)
	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(0, s * 19, 0), Vector3.UP * s)
		k.mat(Color("a99980"), 0.83, 0.41)
		k.lathe(PackedVector2Array([
			Vector2(0, -4), Vector2(9.0, -4), Vector2(10, -3),
			Vector2(10, 5), Vector2(9.2, 6), Vector2(6.6, 6),
			Vector2(6.6, 7.5), Vector2(0, 7.5)
		]), 16)
		k.mat(Color("71503a"), 0.78, 0.48)
		k.push(Vector3(0, -1.5, 0)).torus(9.9, 0.65, 16, 5).pop()
		k.mat(Color("ba7745"), 0.87, 0.35)
		k.push(Vector3(0, 10, 0)).cyl(4.2, 6, 12, 0.6).pop()
		k.pop()
	k.mat(Color("171614"), 0.02, 0.96)
	k.push(Vector3(0, 0, 8.0)).extrude(MeshKit.round_rect(10, 26, 3, 2), 2.2, 0.5).pop()
	k.mat(Color("776552"), 0.46, 0.58)
	k.push(Vector3(0, 0, 9.0))
	k.frame(MeshKit.round_rect(11, 27, 3, 2), MeshKit.round_rect(8, 24, 2, 2), 1.5)
	k.pop()
	k.mat(Color("bb7541"), 0.86, 0.4)
	k.tube(PackedVector3Array([
		Vector3(0, -12, 9.4), Vector3(0, -7, 9.8),
		Vector3(-1.6, -4, 10), Vector3(-1.1, -2.7, 10.4)
	]), 0.85, 7)
	k.tube(PackedVector3Array([
		Vector3(0, 12, 9.4), Vector3(0, 8, 9.8),
		Vector3(1.7, 5, 10), Vector3(1.2, 3, 10.5)
	]), 0.85, 7)
	k.mat(Color("231b17"), 0.3, 0.84)
	k.push(Vector3(-1.1, -2.7, 10.4)).sphere(1.6, 8, 5).pop()
	k.push(Vector3(1.2, 3, 10.5)).sphere(1.35, 8, 5).pop()
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	k.mat(Color("b59760"), 0.12, 0.63)
	k.box(Vector3(9, 23, 1.6), 0.6, Vector3(0, 0, 8))
	k.push(Vector3(0, 0, 9.4), Vector3(0, 0, 90))
	k.mat(Color("302a24")).label("AS-16A", 3.8).pop()
	k.pop()


static func _platine(k: MeshKit) -> void:
	var umriss := PackedVector2Array([
		Vector2(-105, -43), Vector2(-98, -50), Vector2(-66, -50),
		Vector2(-66, -56), Vector2(15, -56), Vector2(15, -50),
		Vector2(93, -50), Vector2(105, -38), Vector2(105, 42),
		Vector2(97, 50), Vector2(-95, 50), Vector2(-105, 40)
	])
	k.mat(Color("3e6b4a"), 0.12, 0.58).extrude(umriss, 3.6, 0.65)
	# Vergoldete Kontaktzunge und Leiterbahnen auf beiden Seiten.
	k.mat(Color("c7a355"), 0.82, 0.37)
	for i: int in 13:
		var x := -62.0 + i * 6.0
		k.box(Vector3(4, 13, 4.8), 0.0, Vector3(x, -49, 0))
	for seite: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, 90.0 * (1.0 - seite), 0))
		k.mat(Color("73935e"), 0.37, 0.48)
		for i: int in 7:
			var x := -59.0 + 6.0 * i
			var y := -32.0 + 3.0 * i
			k.tube(PackedVector3Array([
				Vector3(x, -42, 2), Vector3(x, y, 2),
				Vector3(x + 10, y + 10, 2), Vector3(x + 10, 22, 2)
			]), 0.65, 4)
		k.pop()
	for x: float in [-94.0, 94.0]:
		for y: float in [-38.0, 38.0]:
			k.mat(Color("b9a673"), 0.78, 0.44)
			_scheibe(k, Vector3(x, y, 0), 5.2, 5, 12)
			k.mat(Color("182821"), 0.1, 0.85)
			_scheibe(k, Vector3(x, y, 0), 2.9, 6.2, 10)
	# Hauptbaustein mit zwei Reihen Anschlussbeinchen.
	k.mat(Color("252b2e"), 0.15, 0.59)
	k.box(Vector3(43, 35, 8), 2, Vector3(-39, 13, 6))
	k.mat(Color("a7a9a0"), 0.8, 0.43)
	for s: float in [-1.0, 1.0]:
		for i: int in 7:
			k.box(Vector3(8, 2.3, 3), 0.0, Vector3(-39 + s * 23, 1 + i * 4, 3.3))
	_druck(k, Vector3(-39, 16, 10.6), "VEKTRA", 5.5, Color("c2c6af"))
	_druck(k, Vector3(-39, 7, 10.6), "VC-08", 3.5, Color("89928a"))
	# Drei unbestueckte Loetplaetze.
	for i: int in 3:
		var x := 10.0 + 23.0 * i
		k.mat(Color("a4afa0"), 0.82, 0.35)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(5, 8, 1.5), 0.0, Vector3(x + s * 6, -30, 2.3))
		k.mat(Color("b0c6a0"), 0.04, 0.7)
		k.box(Vector3(17, 1, 1.2), 0.0, Vector3(x, -36, 2.1))
	_brand(k, Vector3(37, 12, 2.0), 33, 25)
	for i: int in 2:
		k.push(Vector3(26 + i * 21, 12 - i * 5, 5), Vector3(0, 0, -13 + i * 31))
		k.mat(Color("29221e"), 0.12, 0.9).ellipsoid(Vector3(12, 9, 5), 10, 5)
		k.mat(Color("574332"), 0.32, 0.72)
		k.box(Vector3(13, 6, 5), 1.7, Vector3(1, 2, 3))
		k.pop()
	k.mat(Color("343f40"), 0.38, 0.5)
	_scheibe(k, Vector3(77, 14, 11), 9, 19, 12)
	k.mat(Color("b4b8af"), 0.75, 0.4)
	_scheibe(k, Vector3(77, 14, 21), 7.5, 2, 12)
	k.mat(Color("66d9ac"), 0.0, 0.32, 0.7)
	_scheibe(k, Vector3(77, -9, 4), 2.5, 5, 8)
	_druck(k, Vector3(-78, 26, 2.4), "R4", 6, Color("d2d7b6"))


static func _antenne(k: MeshKit) -> void:
	k.mat(Color("626c71"), 0.78, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -20), Vector2(14, -20), Vector2(14, -15),
		Vector2(24, -15), Vector2(27, -12), Vector2(27, -4),
		Vector2(24, -2), Vector2(17, -2), Vector2(15, 5),
		Vector2(15, 18), Vector2(11, 22), Vector2(0, 22)
	]), 18)
	k.mat(Color("c18a4d"), 0.86, 0.36)
	k.push(Vector3(0, -25, 0)).cyl(9, 12, 12, 0.8).pop()
	k.mat(Color("282e31"), 0.05, 0.76)
	k.push(Vector3(0, 30, 0)).cyl(11.5, 24, 14, 2, 8).pop()
	for i: int in 4:
		k.push(Vector3(0, 23 + i * 5, 0)).torus(11.5 - i * 0.8, 1.6, 14, 5).pop()
	k.mat(Color("d28b39"), 0.36, 0.48)
	k.push(Vector3(0, 10, 0)).cyl(15.8, 6, 16, 0.6).pop()
	k.mat(Color("9aa0a5"), 0.84, 0.32)
	var stab := PackedVector3Array([
		Vector3(0, 39, 0), Vector3(1, 77, 0), Vector3(2, 106, 1),
		Vector3(4, 112, 2), Vector3(12, 119, 3), Vector3(40, 136, 8),
		Vector3(48, 143, 9), Vector3(52, 154, 9), Vector3(60, 184, 6)
	])
	k.tube(stab, 4.5, 12, true, PackedFloat32Array([6, 5.4, 5, 4.8, 4.5, 4.3, 4, 4, 3.8]))
	var spitze := Vector3(79, 252, -1)
	var fuss := Vector3(60, 184, 6)
	var achse := (spitze - fuss).normalized()
	k.mat(Color("535d63"), 0.75, 0.41)
	k.push_dir(fuss, achse).cyl(5.4, 12, 12, 0.8).pop()
	k.mat(Color("b3babd"), 0.88, 0.28)
	k.tube(PackedVector3Array([fuss, spitze]), 2.7, 10)
	k.mat(Color("333b40"), 0.08, 0.65)
	k.push_dir(spitze, achse).cyl(5, 15, 12, 2).pop()
	k.mat(Color("d78b36"), 0.2, 0.48)
	k.push(spitze + achse * 6).sphere(4.7, 10, 6).pop()
	k.mat(Color("a3a9a9"), 0.82, 0.39)
	for i: int in 3:
		var w := TAU * float(i) / 3.0
		k.bolt(Vector3(cos(w) * 21, -2.2, sin(w) * 21), Vector3.UP, 2.5)


static func _visierpunkt(winkel: float, y: float, radius: float) -> Vector3:
	var w := deg_to_rad(winkel)
	return Vector3(sin(w) * radius, y, cos(w) * radius)


static func _visierriss(k: MeshKit, pfad: PackedVector2Array, r: float) -> void:
	var punkte := PackedVector3Array()
	for i: int in pfad.size() - 1:
		var a := pfad[i]
		var b := pfad[i + 1]
		for j: int in 3:
			var q := a.lerp(b, float(j) / 3.0)
			punkte.push_back(_visierpunkt(q.x, q.y, 128.6))
	var ende := pfad[pfad.size() - 1]
	punkte.push_back(_visierpunkt(ende.x, ende.y, 128.6))
	k.mat(Color("101d23"), 0.16, 0.55).tube(punkte, r, 5)


static func _visier(k: MeshKit) -> void:
	# Gebogene, beidseitig geschlossene Scheibe mit umlaufender Dichtung.
	k.push(Vector3.ZERO, Vector3(0, -24, 0))
	k.mat(Color("395765"), 0.41, 0.17)
	k.lathe(PackedVector2Array([
		Vector2(124, -46), Vector2(128, -46), Vector2(128, 46),
		Vector2(124, 46), Vector2(124, -46)
	]), 32, 35, 132)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 46 * s, 0))
		k.mat(Color("232c30"), 0.08, 0.73)
		k.lathe(PackedVector2Array([
			Vector2(122, -6), Vector2(130, -6), Vector2(130, 6),
			Vector2(122, 6), Vector2(122, -6)
		]), 28, 35, 132)
		k.mat(Color("6b7175"), 0.67, 0.43)
		k.lathe(PackedVector2Array([
			Vector2(120, -4), Vector2(131, -4), Vector2(133, -2),
			Vector2(133, 3), Vector2(130, 5), Vector2(120, 5),
			Vector2(120, -4)
		]), 28, 35, 132)
		k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(_visierpunkt(66 * s, 0, 126), Vector3(0, 66 * s, 0))
		k.mat(Color("30383b"), 0.12, 0.72).box(Vector3(13, 104, 13), 3)
		k.mat(Color("6b7175"), 0.65, 0.42)
		k.box(Vector3(18, 82, 16), 3, Vector3(s * 5, 3, 0))
		k.push(Vector3(s * 11, 4, 0))
		_scheibe(k, Vector3(0, 0, 1), 18, 18, 16)
		k.mat(Color("242b2e"), 0.25, 0.58)
		_scheibe(k, Vector3(0, 0, 10), 12, 3, 16)
		k.mat(Color("a4afb1"), 0.83, 0.35)
		_scheibe(k, Vector3(0, 0, 12), 6, 3, 8)
		k.pop()
		k.pop()
	_visierriss(k, PackedVector2Array([
		Vector2(-31, 41), Vector2(-24, 29), Vector2(-25, 23),
		Vector2(-9, 11), Vector2(-11, 6), Vector2(3, -2),
		Vector2(6, -12), Vector2(19, -20), Vector2(17, -27),
		Vector2(32, -41)
	]), 1.05)
	_visierriss(k, PackedVector2Array([
		Vector2(-9, 11), Vector2(0, 18), Vector2(5, 16),
		Vector2(14, 25), Vector2(19, 26)
	]), 0.68)
	_visierriss(k, PackedVector2Array([
		Vector2(3, -2), Vector2(-7, -9), Vector2(-12, -8),
		Vector2(-21, -20), Vector2(-29, -23)
	]), 0.65)
	k.mat(Color("d3a24b"), 0.32, 0.47)
	k.box(Vector3(31, 6, 3), 0.8, Vector3(0, 46, 132.5))
	_druck(k, Vector3(0, 46, 134.6), "LUMEN", 4, Color("272d2e"))


static func _kuehlkoerper(k: MeshKit) -> void:
	k.mat(Color("8a9196"), 0.82, 0.39)
	k.box(Vector3(108, 11, 92), 2.5)
	k.mat(Color("af7048"), 0.86, 0.38)
	k.box(Vector3(72, 5, 71), 1.5, Vector3(0, -7, 0))
	k.mat(Color("39322e"), 0.18, 0.9)
	k.box(Vector3(47, 1.8, 45), 0.7, Vector3(2, -10, -3))
	var farben: Array[Color] = [
		Color("8a9196"), Color("818b94"), Color("65788e"),
		Color("405e83"), Color("344766"), Color("373c50"),
		Color("343c55"), Color("3c5276"), Color("526f8b"),
		Color("718294"), Color("8a9196")
	]
	for i: int in 11:
		var x := (i - 5) * 8.2
		var hoehe := 39.0
		var knick := 0.0
		if i == 4:
			hoehe = 34.0
			knick = -3.2
		elif i == 5:
			hoehe = 30.0
			knick = 3.0
		elif i == 6:
			hoehe = 36.0
			knick = 2.5
		k.mat(farben[i], 0.81, 0.42)
		k.push(Vector3(x, 4, 0))
		k.extrude(PackedVector2Array([
			Vector2(-1.9, 0), Vector2(1.9, 0),
			Vector2(1.5, hoehe * 0.56), Vector2(knick + 1.4, hoehe - 1),
			Vector2(knick + 0.5, hoehe), Vector2(knick - 1.4, hoehe),
			Vector2(-1.5, hoehe * 0.56)
		]), 85, 0.55)
		k.pop()
	# Zwei U-foermige Kupferwaermerohre durch das Lamellenpaket.
	for z: float in [-22.0, 22.0]:
		k.mat(Color("a56642"), 0.88, 0.34)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(-32, 0, z), Vector3(-48, 2, z), Vector3(-51, 10, z),
			Vector3(-48, 19, z), Vector3(-38, 22, z), Vector3(38, 22, z),
			Vector3(48, 19, z), Vector3(51, 10, z), Vector3(48, 2, z),
			Vector3(32, 0, z)
		]), 3), 3.3, 8)
	for x: float in [-49.0, 49.0]:
		for z: float in [-37.0, 37.0]:
			k.mat(Color("41494d"), 0.7, 0.5)
			k.push(Vector3(x, 5.8, z)).cyl(3.5, 1.5, 10, 0.0).pop()
	k.push(Vector3(0, 0, 46.3))
	_brand(k, Vector3(0, 0, 0), 17, 4.5)
	k.pop()
	_druck(k, Vector3(-34, 0, 46.6), "AS-9", 5, Color("30383b"))


static func _steuerchip(k: MeshKit) -> void:
	var paket := PackedVector2Array([
		Vector2(-23, -18), Vector2(-18, -23), Vector2(20, -23),
		Vector2(23, -20), Vector2(23, 17), Vector2(19, 21),
		Vector2(15, 20), Vector2(13, 23), Vector2(-20, 23),
		Vector2(-23, 20)
	])
	k.mat(Color("2a2e30"), 0.13, 0.64).extrude(paket, 8, 1.5)
	k.mat(Color("41474a"), 0.26, 0.51)
	k.box(Vector3(34, 33, 3), 1.3, Vector3(0, 0, 4.5))
	# Flache Gullwing-Anschluesse mit einem abgerissenen Bein.
	for seite: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, seite * 90))
		for i: int in 8:
			var x := -17.5 + 5.0 * i
			if seite == 0 and i == 6:
				k.mat(Color("644432"), 0.65, 0.66)
				k.box(Vector3(2.6, 4, 1.6), 0.0, Vector3(x, 24, 0))
				continue
			k.mat(Color("b7b2a1"), 0.86, 0.36)
			if seite == 0 and i >= 5:
				k.mat(Color("77533a"), 0.71, 0.59)
			k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
			k.extrude(PackedVector2Array([
				Vector2(-0.8, 22), Vector2(0.8, 22), Vector2(0.8, 26),
				Vector2(5.4, 28), Vector2(5.4, 32), Vector2(4, 32),
				Vector2(4, 29), Vector2(-0.8, 27)
			]), 2.5, 0.0)
			k.pop()
		k.pop()
	k.mat(Color("c2b58a"), 0.58, 0.45)
	_scheibe(k, Vector3(-17, -17, 4.3), 2.1, 1.3, 10)
	_druck(k, Vector3(-3, 5, 6.6), "VEKTRA", 4.7, Color("c2c9bc"))
	k.mat(Color("696b63"), 0.47, 0.72)
	k.push(Vector3(0, -6, 6.2), Vector3(0, 0, -6))
	k.extrude(PackedVector2Array([
		Vector2(-13, -2), Vector2(-7, -3), Vector2(1, -2),
		Vector2(12, -3), Vector2(14, 1), Vector2(5, 3),
		Vector2(-4, 2), Vector2(-12, 3)
	]), 1.2, 0.0)
	k.pop()
	_brand(k, Vector3(12, 12, 6.25), 7, 7)
	k.mat(Color("171818"), 0.09, 0.93)
	k.push(Vector3(17, 18, 4.5)).ellipsoid(Vector3(5, 4, 3), 9, 5).pop()
	k.mat(Color("886442"), 0.77, 0.51)
	k.box(Vector3(22, 22, 1.8), 0.6, Vector3(0, 0, -4.4))


static func _display(k: MeshKit) -> void:
	k.mat(Color("5f666b"), 0.61, 0.46)
	k.extrude(MeshKit.round_rect(228, 119, 10, 3), 19, 3)
	k.mat(Color("30373a"), 0.29, 0.62)
	k.push(Vector3(0, 2, 10))
	k.frame(MeshKit.round_rect(220, 111, 8, 3), MeshKit.round_rect(199, 91, 5, 3), 6)
	k.pop()
	k.mat(Color("152329"), 0.39, 0.16)
	k.push(Vector3(0, 2, 10.2)).extrude(MeshKit.round_rect(200, 92, 5, 3), 3.8, 1.2).pop()
	# Schwaches, dauerhaft eingebranntes Begruessungsbild ohne Emission.
	_druck(k, Vector3(0, 10, 12.75), "WILLKOMMEN", 12, Color("34464a"))
	_druck(k, Vector3(0, -7, 12.75), "AN BORD", 10, Color("304247"))
	k.mat(Color("283b40"), 0.23, 0.33)
	k.box(Vector3(109, 1.2, 1.2), 0.0, Vector3(0, -19, 12.2))
	k.mat(Color("a57940"), 0.45, 0.53)
	k.box(Vector3(35, 5, 2), 0.7, Vector3(-75, -49, 13.4))
	_druck(k, Vector3(-75, -49, 15), "LUMEN", 4, Color("222b2e"))
	_schrauben(k, 105, 49, 13, 2.5)
	k.mat(Color("20272a"), 0.17, 0.65)
	for i: int in 3:
		_scheibe(k, Vector3(70 + 9 * i, -49, 13.6), 2.4, 1.5, 10)
	k.mat(Color("41494e"), 0.62, 0.5)
	k.box(Vector3(157, 76, 11), 3, Vector3(0, 0, -13))
	k.mat(Color("22292d"), 0.2, 0.69)
	for i: int in 8:
		k.box(Vector3(3.5, 37, 2), 0.6, Vector3(-62 + i * 7, 3, -18.6))
	k.mat(Color("b6b5a5"), 0.09, 0.72)
	k.box(Vector3(57, 26, 1.6), 0.5, Vector3(36, 4, -18.8))
	k.push(Vector3(36, 4, -20.2), Vector3(0, 180, 0))
	k.mat(Color("393d3b")).label("LM-210", 7).pop()
	# Abgerissene flexible Leiterfolie am unteren Gehaeuserand.
	k.mat(Color("ae7134"), 0.42, 0.49)
	k.push(Vector3(31, -59, -9), Vector3(17, 0, -5))
	k.extrude(PackedVector2Array([
		Vector2(-17, 14), Vector2(17, 14), Vector2(17, -15),
		Vector2(8, -14), Vector2(5, -19), Vector2(-2, -16),
		Vector2(-8, -20), Vector2(-17, -17)
	]), 1.6, 0.2)
	k.mat(Color("d5ab60"), 0.8, 0.36)
	for i: int in 7:
		k.box(Vector3(1.5, 19, 1.1), 0.0, Vector3(-13 + i * 4, -3, 0.9))
	k.pop()


static func _sensor(k: MeshKit) -> void:
	# Flacher Wandhalter mit schwenkbarer Sensorkapsel.
	k.mat(Color("4a5054"), 0.55, 0.52)
	k.extrude(MeshKit.round_rect(88, 96, 13, 3), 10, 2.5)
	_schrauben(k, 34, 37, 5, 3.1)
	k.mat(Color("333b3e"), 0.18, 0.71)
	k.box(Vector3(50, 64, 17), 5, Vector3(0, 0, 11))
	k.push(Vector3(0, 3, 25), Vector3(-12, 0, -7))
	k.mat(Color("8a9196"), 0.48, 0.45)
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0, -14), Vector2(28, -14), Vector2(36, -8),
		Vector2(39, 1), Vector2(39, 14), Vector2(35, 20),
		Vector2(29, 22), Vector2(0, 22)
	]), 20)
	k.pop()
	k.mat(Color("4a5054"), 0.23, 0.61)
	_ring(k, Vector3(0, 0, 22), 29, 3.2, 20)
	k.mat(Color("9ca6a2"), 0.07, 0.44)
	k.push_dir(Vector3(0, 0, 21), Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(27, 0), Vector2(26, 6),
		Vector2(23, 10), Vector2(18, 13), Vector2(12, 15),
		Vector2(5, 16), Vector2(0, 16)
	]), 16, 12)
	k.pop()
	k.mat(Color("788583"), 0.1, 0.55)
	_ring(k, Vector3(0, 0, 31), 22.8, 0.85, 16)
	_ring(k, Vector3(0, 0, 35), 14, 0.85, 16)
	# Getruebter, teilweise eingebrochener Fresnelbereich.
	k.mat(Color("515e5c"), 0.04, 0.82)
	k.push(Vector3(6, -4, 36.7), Vector3(0, 0, -21))
	k.extrude(PackedVector2Array([
		Vector2(-7, -4), Vector2(-4, -8), Vector2(4, -6),
		Vector2(9, 0), Vector2(5, 6), Vector2(0, 4),
		Vector2(-5, 7)
	]), 1.8, 0.3)
	k.pop()
	k.pop()
	k.mat(Color("292f32"), 0.13, 0.61)
	k.box(Vector3(39, 9, 4), 1, Vector3(0, -40, 6))
	_druck(k, Vector3(-4, -40, 8.6), "VEKTRA", 4.5, Color("b4bcb5"))
	k.mat(Color("693b34"), 0.05, 0.28)
	_scheibe(k, Vector3(14, -40, 8.5), 2.1, 2, 10)
	k.mat(Color("ab7945"), 0.74, 0.46)
	for i: int in 4:
		k.box(Vector3(5, 13, 2), 0.4, Vector3(-12 + i * 8, -19, -5.5))


static func _lautsprecher(k: MeshKit) -> void:
	k.mat(Color("5f666b"), 0.72, 0.45)
	k.frame(MeshKit.round_rect(112, 112, 15, 3), MeshKit.ngon(47, 16, 0), 6)
	_schrauben(k, 45, 45, 3, 3.5)
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	# Offener Blechkorb hinter der Membran.
	k.mat(Color("4a5358"), 0.71, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0, -37), Vector2(25, -37), Vector2(29, -31),
		Vector2(29, -24), Vector2(23, -21), Vector2(0, -21)
	]), 16)
	for i: int in 6:
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		k.push(Vector3(36, -12, 0), Vector3(0, 0, -39))
		k.box(Vector3(4, 32, 10), 1.2)
		k.pop()
		k.pop()
	k.mat(Color("242a2c"), 0.04, 0.8)
	k.lathe(PackedVector2Array([
		Vector2(0, -18), Vector2(13, -18), Vector2(39, -2),
		Vector2(43, 2), Vector2(41, 4), Vector2(37, 1),
		Vector2(13, -13), Vector2(0, -13)
	]), 24)
	k.mat(Color("191d1f"), 0.03, 0.72)
	k.push(Vector3(0, 3, 0)).torus(43, 4.5, 24, 8).pop()
	k.mat(Color("394144"), 0.24, 0.53)
	k.push(Vector3(0, -12, 0)).ellipsoid(Vector3(15, 10, 15), 16, 7).pop()
	k.mat(Color("ab7246"), 0.83, 0.39)
	k.push(Vector3(0, -26, 0)).torus(29, 1.2, 16, 5).pop()
	k.pop()
	k.mat(Color("111617"), 0.02, 0.95)
	k.tube(PackedVector3Array([
		Vector3(12, 8, -11), Vector3(18, 11, -7.5),
		Vector3(19, 16, -5.5), Vector3(27, 15, -2),
		Vector3(31, 19, 1)
	]), 1.3, 5)
	# Anschlussfahnen und lose Litze.
	k.mat(Color("a47a4c"), 0.82, 0.4)
	for x: float in [-7.0, 7.0]:
		k.box(Vector3(7, 17, 2.5), 0.6, Vector3(x, -31, -28))
	_ader(k, PackedVector3Array([
		Vector3(-7, -37, -28), Vector3(-11, -45, -32),
		Vector3(-24, -47, -38), Vector3(-31, -40, -42)
	]), 1.7, Color("995044"))


static func _funkmodul(k: MeshKit) -> void:
	var umriss := PackedVector2Array([
		Vector2(-47, -46), Vector2(-39, -54), Vector2(39, -54),
		Vector2(47, -46), Vector2(47, 44), Vector2(38, 53),
		Vector2(-38, 53), Vector2(-47, 44)
	])
	k.mat(Color("7a8076"), 0.51, 0.49).extrude(umriss, 35, 3)
	k.mat(Color("4a5054"), 0.34, 0.59)
	k.push(Vector3(0, 0, 17.5)).extrude(MeshKit.round_rect(85, 98, 7, 2), 5, 1.5).pop()
	k.mat(Color("737b70"), 0.43, 0.54)
	k.box(Vector3(76, 85, 4), 1.8, Vector3(0, 1, 20))
	_schrauben(k, 36, 43, 20, 2.7)
	k.mat(Color("222a2b"), 0.24, 0.6)
	k.box(Vector3(63, 24, 4), 1.5, Vector3(0, 23, 23))
	k.mat(Color("293b37"), 0.3, 0.23)
	k.box(Vector3(54, 15, 2), 0.8, Vector3(0, 23, 25.3))
	_druck(k, Vector3(-3, 23, 26.9), "SOS", 8, Color("526259"))
	k.mat(Color("98533b"), 0.12, 0.48)
	_scheibe(k, Vector3(20, 23, 26.6), 2.2, 1.6, 10)
	k.mat(Color("303839"), 0.25, 0.65)
	for i: int in 6:
		k.box(Vector3(36, 2.6, 2.5), 0.9, Vector3(-12, 4 - i * 5, 22.8))
	k.mat(Color("33393a"), 0.3, 0.56)
	_scheibe(k, Vector3(22, -9, 26), 11, 10, 16)
	k.mat(Color("bba06a"), 0.42, 0.48)
	k.push(Vector3(22, -9, 31.5), Vector3(0, 0, -35))
	k.box(Vector3(2, 8, 1.6), 0.4, Vector3(0, 4, 0)).pop()
	k.mat(Color("c28b40"), 0.34, 0.57)
	k.box(Vector3(49, 10, 2), 0.5, Vector3(-5, -33, 22.4))
	_druck(k, Vector3(-5, -33, 24), "VEKTRA R7", 5, Color("272e2e"))
	# Abgebrochene Antennenbuchse links, Kanalwaehler rechts.
	k.mat(Color("a18d67"), 0.81, 0.42)
	k.push(Vector3(-25, 56, 0))
	k.lathe(PackedVector2Array([
		Vector2(5, -5), Vector2(10, -5), Vector2(10, 4),
		Vector2(8, 5), Vector2(8, 12), Vector2(5, 12),
		Vector2(5, -5)
	]), 12)
	k.pop()
	k.mat(Color("272d2e"), 0.06, 0.7)
	k.push(Vector3(-25, 58, 0)).cyl(4.8, 9, 10, 0.0).pop()
	k.mat(Color("bf8148"), 0.86, 0.4)
	k.tube(PackedVector3Array([
		Vector3(-25, 62, 0), Vector3(-25, 68, 0), Vector3(-21, 72, 1)
	]), 1.5, 7)
	k.mat(Color("373e3e"), 0.18, 0.63)
	k.push(Vector3(23, 59, 0)).cyl(11, 16, 12, 1.5).pop()
	k.mat(Color("4a5054"), 0.41, 0.57)
	k.box(Vector3(48, 69, 7), 2, Vector3(0, -5, -20))
	k.mat(Color("ad9361"), 0.79, 0.43)
	for i: int in 5:
		k.box(Vector3(5, 11, 2), 0.4, Vector3(-16 + i * 8, -30, -23.8))


static func _netzteil(k: MeshKit) -> void:
	# Getrennte Gehaeuseschalen mit aufgewoelbter Oberseite.
	k.mat(Color("343a3e"), 0.14, 0.69)
	k.extrude(MeshKit.round_rect(174, 87, 12, 3), 35, 4)
	k.mat(Color("202628"), 0.05, 0.81)
	k.push(Vector3(0, 0, 17))
	k.extrude(MeshKit.round_rect(171, 84, 10, 3), 6, 1.3).pop()
	k.mat(Color("4a5054"), 0.19, 0.57)
	k.push(Vector3(0, 0, 22))
	k.extrude(MeshKit.round_rect(175, 88, 12, 3), 10, 3).pop()
	# Ueber mehrere Querschnitte gewoelbte Kunststoffhaut.
	var reihen: Array[PackedInt32Array] = []
	for j: int in 9:
		var v := -1.0 + float(j) / 4.0
		var reihe := PackedInt32Array()
		for i: int in 13:
			var u := -1.0 + float(i) / 6.0
			var a := 1.0 - u * u
			var b := 1.0 - v * v
			var z := 26.4 + 19.0 * a * b
			var n := Vector3(38.0 * u * b / 79.0, 38.0 * v * a / 36.0, 1).normalized()
			reihe.push_back(k.vert(Vector3(79 * u, 36 * v, z), n))
		reihen.push_back(reihe)
	for j: int in 8:
		for i: int in 12:
			k.quad(reihen[j][i], reihen[j][i + 1], reihen[j + 1][i + 1], reihen[j + 1][i])
	# Aufgesprungene Laengsnaht, innen kupferfarbene Wicklung.
	k.mat(Color("15191a"), 0.05, 0.88)
	k.box(Vector3(86, 5, 8), 1.7, Vector3(8, -43, 16))
	k.mat(Color("9e6038"), 0.79, 0.48)
	for i: int in 7:
		k.box(Vector3(3.5, 4, 5), 0.8, Vector3(-14 + i * 7, -44, 16))
	# Netzanschluss mit versenkten Stiften.
	k.push(Vector3(-87, 0, 0), Vector3(0, -90, 0))
	k.mat(Color("23292b"), 0.08, 0.7)
	k.box(Vector3(32, 48, 8), 3)
	k.mat(Color("14191a"), 0.02, 0.84)
	k.box(Vector3(24, 38, 3), 1, Vector3(0, 0, 4))
	k.mat(Color("a7a99e"), 0.84, 0.38)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(4, 5, 8), 0.5, Vector3(-3, s * 10, 8))
	k.pop()
	# Zugentlastung und abgeschnittenes Ausgangskabel.
	k.push_dir(Vector3(94, 0, 0), Vector3.RIGHT)
	k.mat(Color("292e31"), 0.06, 0.76)
	k.cyl(12, 22, 14, 1.5, 8)
	for i: int in 3:
		k.push(Vector3(0, -3 + i * 5, 0)).torus(10 - i, 1.5, 12, 5).pop()
	k.pop()
	k.mat(Color("343a3d"), 0.04, 0.71)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(103, 0, 0), Vector3(121, -2, 0),
		Vector3(138, -14, 3), Vector3(144, -29, 8)
	]), 3), 5.7, 10)
	_ader(k, PackedVector3Array([
		Vector3(142, -27, 8), Vector3(146, -37, 10), Vector3(151, -43, 13)
	]), 2.1, Color("a74e39"))
	_ader(k, PackedVector3Array([
		Vector3(145, -27, 7), Vector3(142, -39, 5), Vector3(139, -45, 4)
	]), 2.0, Color("20292d"))
	k.push(Vector3(0, 0, -18), Vector3(0, 180, 0))
	k.mat(Color("bab8a9"), 0.05, 0.72)
	k.box(Vector3(111, 51, 1.8), 0.7)
	_druck(k, Vector3(0, 12, 1.5), "ASTERION", 8, Color("343a3b"))
	_druck(k, Vector3(0, -2, 1.5), "48V / 12A", 6, Color("434945"))
	k.mat(Color("c48333"), 0.1, 0.61)
	k.box(Vector3(104, 9, 1.3), 0.0, Vector3(0, -17, 1.1))
	_druck(k, Vector3(0, -17, 2.4), "! HV !", 5, Color("282b29"))
	k.pop()


static func _kameralinse(k: MeshKit) -> void:
	# Durchgehender Schusskanal durch Fassung und optisches Glas.
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.mat(Color("5f666b"), 0.81, 0.38)
	k.lathe(PackedVector2Array([
		Vector2(20, -30), Vector2(28, -30), Vector2(30, -28),
		Vector2(30, -20), Vector2(36, -18), Vector2(38, -15),
		Vector2(38, 11), Vector2(36, 14), Vector2(34, 14),
		Vector2(34, 23), Vector2(32, 26), Vector2(28, 26),
		Vector2(28, 17), Vector2(25, 12), Vector2(20, -30)
	]), 20)
	k.mat(Color("242b2e"), 0.26, 0.63)
	k.lathe(PackedVector2Array([
		Vector2(37, -13), Vector2(40, -13), Vector2(40, 8),
		Vector2(37, 8), Vector2(37, -13)
	]), 20)
	for i: int in 20:
		k.push(Vector3.ZERO, Vector3(0, i * 18, 0))
		k.box(Vector3(2.5, 18, 3.5), 0.0, Vector3(40, -2.5, 0))
		k.pop()
	k.mat(Color("ba8b48"), 0.74, 0.4)
	k.push(Vector3(0, 17, 0)).torus(34.1, 1.3, 20, 5).pop()
	k.mat(Color("244553"), 0.52, 0.13)
	k.lathe(PackedVector2Array([
		Vector2(6.5, 11), Vector2(28.5, 11), Vector2(28.5, 19),
		Vector2(23, 21), Vector2(15, 22.5), Vector2(8, 23),
		Vector2(6.5, 21), Vector2(6.5, 11)
	]), 20)
	k.mat(Color("91aeb2"), 0.37, 0.29)
	k.lathe(PackedVector2Array([
		Vector2(6.2, 11), Vector2(7.1, 11), Vector2(7.1, 21),
		Vector2(8.4, 23.5), Vector2(6.2, 22), Vector2(6.2, 11)
	]), 12)
	k.mat(Color("242c30"), 0.42, 0.55)
	k.lathe(PackedVector2Array([
		Vector2(7, -24), Vector2(21, -24), Vector2(23, -14),
		Vector2(8, -14), Vector2(7, -24)
	]), 16)
	k.pop()
	k.mat(Color("101e24"), 0.26, 0.48)
	for i: int in 6:
		var a := float(i) * 60.0 + 9.0
		var laenge := 24.0 if i % 2 == 0 else 19.0
		k.push(Vector3.ZERO, Vector3(0, 0, a))
		k.tube(PackedVector3Array([
			Vector3(7, 0, 23.5), Vector3(11, 1.6, 23.4),
			Vector3(15, -0.5, 23.1), Vector3(laenge, 2, 22.4 - (laenge - 19.0) * 0.25)
		]), 0.75, 5)
		k.pop()
	k.mat(Color("c9c4a8"), 0.15, 0.62)
	k.push(Vector3(0, 30.5, 26.6)).label("LUMEN", 3.5).pop()


static func _datenkabel(k: MeshKit) -> void:
	# Offener Ueberhandknoten mit raeumlich getrennten Kreuzungen.
	var p := PackedVector3Array([
		Vector3(-79, -40, 2), Vector3(-59, -38, 3),
		Vector3(-37, -23, 7), Vector3(-12, -3, 13),
		Vector3(15, 19, 16), Vector3(33, 37, 11),
		Vector3(29, 53, 2), Vector3(9, 59, -8),
		Vector3(-16, 50, -13), Vector3(-34, 31, -11),
		Vector3(-33, 9, -5), Vector3(-16, -10, 0),
		Vector3(10, -24, 7), Vector3(33, -24, 13),
		Vector3(45, -9, 10), Vector3(39, 9, 0),
		Vector3(20, 16, -9), Vector3(0, 9, -15),
		Vector3(-5, -9, -17), Vector3(6, -30, -11),
		Vector3(28, -43, -4), Vector3(52, -45, 2),
		Vector3(69, -36, 5)
	])
	k.mat(Color("3a3d40"), 0.05, 0.66)
	k.tube(MeshKit.smooth_points(p, 3), 4.8, 8)
	# Verriegelnder Datenstecker mit metallischer Huelse.
	k.push(Vector3(-84, -40, 2), Vector3(0, -90, 0))
	k.mat(Color("262d31"), 0.13, 0.67)
	k.box(Vector3(24, 17, 26), 3)
	k.mat(Color("536065"), 0.38, 0.49)
	k.box(Vector3(25, 18, 8), 1.5, Vector3(0, 0, 8))
	k.mat(Color("b0ada0"), 0.83, 0.34)
	k.push(Vector3(0, 0, 19))
	k.frame(MeshKit.round_rect(20, 12, 2.5, 2), MeshKit.round_rect(16, 8, 1.5, 2), 16)
	k.pop()
	k.mat(Color("22282b"), 0.08, 0.7)
	k.box(Vector3(15, 3.5, 13), 0.6, Vector3(0, -1, 19))
	k.mat(Color("cda657"), 0.85, 0.34)
	for i: int in 5:
		k.box(Vector3(1.6, 1.2, 8), 0.0, Vector3(-5.6 + i * 2.8, 1, 22))
	k.mat(Color("bf8139"), 0.21, 0.54)
	k.box(Vector3(9, 3, 17), 1, Vector3(0, 9, 1))
	k.mat(Color("24292c"), 0.04, 0.71)
	k.push_dir(Vector3(0, 0, -16), Vector3.FORWARD)
	k.cyl(8, 13, 10, 1, 5.5)
	for i: int in 3:
		k.push(Vector3(0, -3 + i * 4, 0)).torus(7.2 - i * 0.6, 1, 10, 5).pop()
	k.pop()
	k.pop()
	# Aufgeschmolzene Isolierung und freiliegende Litzen.
	var ende := Vector3(69, -36, 5)
	k.mat(Color("211d1a"), 0.04, 0.95)
	k.push_dir(ende, Vector3(1, 0.6, 0.2))
	k.lathe(PackedVector2Array([
		Vector2(0, -7), Vector2(5.2, -7), Vector2(6.5, -3),
		Vector2(5.7, 1), Vector2(7, 4), Vector2(4.5, 7),
		Vector2(0, 7)
	]), 10)
	k.pop()
	_ader(k, PackedVector3Array([
		Vector3(72, -34, 5), Vector3(80, -27, 8),
		Vector3(86, -26, 11), Vector3(90, -21, 12)
	]), 1.65, Color("9c4b35"))
	_ader(k, PackedVector3Array([
		Vector3(72, -34, 4), Vector3(80, -33, 2),
		Vector3(87, -35, 1), Vector3(92, -32, 0)
	]), 1.55, Color("66858b"))
	_ader(k, PackedVector3Array([
		Vector3(71, -32, 6), Vector3(75, -23, 4),
		Vector3(74, -17, 1), Vector3(78, -13, -2)
	]), 1.45, Color("b4a785"))
	k.mat(Color("7c583c"), 0.76, 0.54)
	k.tube(PackedVector3Array([
		Vector3(72, -35, 7), Vector3(78, -37, 11),
		Vector3(83, -35, 14), Vector3(85, -30, 13)
	]), 0.9, 6)

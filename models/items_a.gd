extends RefCounted

## Persoenliche Fundstuecke, Nr. 1 bis 14.
## Die lokalen Modellmasse sind in Millimetern angegeben.
## Die gemeinsame Transformation setzt sie in Meter um und richtet
## die beschriftete Vorderseite nach -Z aus.

static func ids() -> PackedStringArray:
	return PackedStringArray([
		"j_datenstick",
		"j_holorahmen",
		"j_abzeichen",
		"j_kaffeebecher",
		"j_ration_verkohlt",
		"j_zugangskarte",
		"j_kartenspiel",
		"j_kopfhoerer",
		"j_datapad",
		"j_plueschtier",
		"j_lesebrille",
		"j_tabakdose",
		"j_feldflasche",
		"j_fotoausdruck"
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 180, 0), Vector3.ONE * 0.001)
	match id:
		"j_datenstick": _datenstick(k)
		"j_holorahmen": _holorahmen(k)
		"j_abzeichen": _abzeichen(k)
		"j_kaffeebecher": _kaffeebecher(k)
		"j_ration_verkohlt": _ration_verkohlt(k)
		"j_zugangskarte": _zugangskarte(k)
		"j_kartenspiel": _kartenspiel(k)
		"j_kopfhoerer": _kopfhoerer(k)
		"j_datapad": _datapad(k)
		"j_plueschtier": _plueschtier(k)
		"j_lesebrille": _lesebrille(k)
		"j_tabakdose": _tabakdose(k)
		"j_feldflasche": _feldflasche(k)
		"j_fotoausdruck": _fotoausdruck(k)
	k.pop()
	return k.recenter()


# Gemeinsame Details -----------------------------------------------------------

static func _platte(k: MeshKit, pos: Vector3, w: float, h: float, d: float, r: float, b: float = 0.35, seg: int = 3) -> void:
	k.push(pos)
	k.extrude(MeshKit.round_rect(w, h, r, seg), d, b)
	k.pop()


static func _schrift(k: MeshKit, pos: Vector3, text: String, h: float, winkel: float = 0.0) -> void:
	k.push(pos, Vector3(0, 0, winkel))
	k.label(text, h)
	k.pop()


static func _scheibe(k: MeshKit, pos: Vector3, r: float, d: float, seg: int = 16, b: float = 0.25) -> void:
	k.push_dir(pos, Vector3.BACK)
	k.cyl(r, d, seg, b)
	k.pop()


static func _ring(k: MeshKit, pos: Vector3, r: float, draht: float, seg: int = 20, seiten: int = 6) -> void:
	k.push(pos, Vector3(90, 0, 0))
	k.torus(r, draht, seg, seiten)
	k.pop()


static func _oval(k: MeshKit, pos: Vector3, radien: Vector3, seg: int = 12, ringe: int = 7) -> void:
	k.push(pos)
	k.ellipsoid(radien, seg, ringe)
	k.pop()


static func _linie(k: MeshKit, punkte: PackedVector3Array, radius: float, seiten: int = 6) -> void:
	k.tube(punkte, radius, seiten)


static func _bogen(k: MeshKit, punkte: PackedVector3Array, radius: float, seiten: int = 8, sub: int = 3) -> void:
	k.tube(MeshKit.smooth_points(punkte, sub), radius, seiten)


# Einseitiger Aufdruck auf einer XY-Flaeche.
static func _druck(k: MeshKit, poly: PackedVector2Array, z: float) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	var vi := PackedInt32Array()
	for p: Vector2 in poly:
		vi.push_back(k.vert(Vector3(p.x, p.y, z), Vector3.BACK))
	for i: int in range(0, idx.size(), 3):
		k.tri(vi[idx[i]], vi[idx[i + 1]], vi[idx[i + 2]])


static func _farbfeld(k: MeshKit, x: float, y: float, z: float, w: float, h: float) -> void:
	var a := w * 0.5
	var b := h * 0.5
	_druck(k, PackedVector2Array([
		Vector2(x - a, y - b), Vector2(x + a, y - b),
		Vector2(x + a, y + b), Vector2(x - a, y + b)
	]), z)


static func _fleck(k: MeshKit, pos: Vector3, rx: float, ry: float, phase: float = 0.0) -> void:
	var poly := PackedVector2Array()
	for i: int in 15:
		var a := TAU * float(i) / 15.0
		var f := 1.0 + 0.15 * sin(3.0 * a + phase) + 0.09 * cos(7.0 * a - phase)
		poly.push_back(Vector2(pos.x + cos(a) * rx * f, pos.y + sin(a) * ry * f))
	_druck(k, poly, pos.z)


static func _riss(k: MeshKit, punkte: PackedVector2Array, z: float, breite: float) -> void:
	var links := PackedInt32Array()
	var rechts := PackedInt32Array()
	for i: int in punkte.size():
		var a: Vector2 = punkte[maxi(0, i - 1)]
		var b: Vector2 = punkte[mini(punkte.size() - 1, i + 1)]
		var dir := (b - a).normalized()
		var f := 1.0 - 0.75 * float(i) / float(punkte.size() - 1)
		var versatz := Vector2(-dir.y, dir.x) * breite * f
		var l: Vector2 = punkte[i] + versatz
		var r: Vector2 = punkte[i] - versatz
		links.push_back(k.vert(Vector3(l.x, l.y, z), Vector3.BACK))
		rechts.push_back(k.vert(Vector3(r.x, r.y, z), Vector3.BACK))
	for i: int in punkte.size() - 1:
		k.quad(links[i], rechts[i], rechts[i + 1], links[i + 1])


static func _schraube(k: MeshKit, pos: Vector3, radius: float = 1.8) -> void:
	k.mat(Color("42494d"), 0.75, 0.47)
	_scheibe(k, pos, radius, 1.1, 10, 0.2)
	k.mat(Color("191e21"), 0.35, 0.8)
	k.push(pos + Vector3(0, 0, 1.1), Vector3(0, 0, 32))
	_farbfeld(k, 0, 0, 0, radius * 1.35, radius * 0.34)
	k.pop()


# 01 | Vektra-Datenstick ------------------------------------------------------

static func _datenstick(k: MeshKit) -> void:
	# Druckgussgehaeuse mit schmaler umlaufender Trennfuge.
	k.mat(Color("343b40"), 0.25, 0.7)
	_platte(k, Vector3(0, -3, 0), 25, 53, 10, 5, 1.3)
	k.mat(Color("7f8a93"), 0.55, 0.46)
	for s: float in [-1.0, 1.0]:
		_platte(k, Vector3(0, -3, s * 3.2), 25.8, 52, 4.7, 5, 1.1)

	# Stecker mit hohler Metallhuelse, Kontaktzunge und Rastfenstern.
	k.mat(Color("4a5054"), 0.22, 0.66)
	k.box(Vector3(21, 7, 10.8), 1.4, Vector3(0, 23, 0))
	k.mat(Color("b4b9b8"), 0.9, 0.31)
	k.push(Vector3(0, 32, 0), Vector3(90, 0, 0))
	k.frame(MeshKit.round_rect(16, 7.8, 1.2, 2), MeshKit.round_rect(14.4, 6.2, 0.6, 2), 15)
	k.pop()
	k.mat(Color("29343a"), 0.1, 0.72)
	k.box(Vector3(13.9, 13.6, 2.4), 0.35, Vector3(0, 31.7, -1.65))
	k.mat(Color("cb9a45"), 0.87, 0.31)
	for x: float in [-4.8, -1.6, 1.6, 4.8]:
		k.box(Vector3(1.65, 8.5, 0.8), 0.15, Vector3(x, 33.4, -0.15))
	k.mat(Color("30383b"), 0.3, 0.75)
	for x: float in [-4.3, 4.3]:
		_farbfeld(k, x, 33.5, 4.5, 3.4, 3.2)

	# Oese am Ende und griffige querlaufende Rippen.
	k.mat(Color("4a5054"), 0.4, 0.58)
	k.push(Vector3(0, -31, 0))
	k.frame(MeshKit.round_rect(19, 13, 5, 3), MeshKit.round_rect(11, 6.5, 2.8, 3), 6.8)
	k.pop()
	for y: float in [-23.0, -19.5, -16.0]:
		k.box(Vector3(18, 1.6, 1.8), 0.5, Vector3(0, y, 5.7))
		k.box(Vector3(18, 1.6, 1.8), 0.5, Vector3(0, y, -5.7))

	# Schief aufgeklebter handbeschrifteter Streifen.
	k.push(Vector3(0, 1, 5.9), Vector3(0, 0, -4))
	k.mat(Color("d4c9a8"), 0.0, 0.9)
	k.extrude(PackedVector2Array([
		Vector2(-10, -11), Vector2(9.8, -10.5), Vector2(10.2, 9.5),
		Vector2(8, 11), Vector2(-9.8, 10.3)
	]), 0.9, 0.15)
	k.mat(Color("30363a"), 0.0, 0.87)
	_schrift(k, Vector3(0, 4, 1.05), "NICHT", 3.55)
	_schrift(k, Vector3(0, -3, 1.05), "LOESCHEN", 2.65)
	k.pop()
	k.mat(Color("40535a"), 0.15, 0.4)
	_platte(k, Vector3(0, 16.5, 5.9), 8, 2.7, 1.3, 1.1)
	k.mat(Color("b7c3c6"), 0.3, 0.58)
	k.push(Vector3(0, 0, -6.2), Vector3(0, 180, 0))
	_schrift(k, Vector3.ZERO, "VEKTRA", 3.6)
	k.pop()


# 02 | Zerbrochener Holo-Bilderrahmen ----------------------------------------

static func _holorahmen(k: MeshKit) -> void:
	# Rueckwand, entkoppeltes Display und Aluminiumrahmen.
	k.mat(Color("454c52"), 0.32, 0.63)
	_platte(k, Vector3(0, 0, -5), 207, 165, 15, 13, 3)
	k.mat(Color("8d9196"), 0.7, 0.39)
	k.push(Vector3(0, 0, 2))
	k.frame(MeshKit.round_rect(214, 172, 14), MeshKit.round_rect(188, 144, 6), 13)
	k.pop()
	k.mat(Color("242f36"), 0.3, 0.5)
	k.push(Vector3(0, 0, 4))
	k.frame(MeshKit.round_rect(190, 146, 7), MeshKit.round_rect(181, 137, 4), 6)
	k.pop()
	k.mat(Color("254c5c"), 0.24, 0.23, 0.12)
	_platte(k, Vector3(0, 0, 2.7), 184, 140, 3.6, 5, 0.55)

	# Im unterbrochenen Hologramm stehen zwei Personen am Meer.
	k.mat(Color("558e99"), 0.05, 0.39, 0.23)
	_farbfeld(k, 0, 27, 5.1, 176, 76)
	k.mat(Color("c3d6b3"), 0.0, 0.45, 0.48)
	k.push(Vector3(-48, 34, 5.7))
	_druck(k, MeshKit.ngon(15, 22), 0)
	k.pop()
	k.mat(Color("327789"), 0.05, 0.35, 0.28)
	_farbfeld(k, 0, -23, 5.75, 176, 48)
	k.mat(Color("87bfbd"), 0.0, 0.45, 0.35)
	for i: int in 8:
		var x := -69.0 + float((i * 37) % 133)
		var y := -5.0 - float(i) * 5.2
		_farbfeld(k, x, y, 6.35, 16.0 + float(i % 3) * 5.0, 1.3)
	k.mat(Color("a19c82"), 0.0, 0.7, 0.1)
	_druck(k, PackedVector2Array([
		Vector2(-88, -65), Vector2(88, -65), Vector2(88, -36),
		Vector2(43, -40), Vector2(6, -45), Vector2(-34, -42),
		Vector2(-88, -54)
	]), 6.4)
	k.mat(Color("18313f"), 0.05, 0.75)
	for s: float in [-1.0, 1.0]:
		var x := s * 12.5 + 6.0
		var h := 1.0 if s < 0.0 else 0.88
		k.push(Vector3(x, -49, 7.05), Vector3.ZERO, Vector3(h, h, 1))
		_druck(k, PackedVector2Array([
			Vector2(-9, 0), Vector2(-4, 0), Vector2(0, 21),
			Vector2(5, 0), Vector2(10, 0), Vector2(7, 26),
			Vector2(10, 40), Vector2(7, 48), Vector2(-5, 49),
			Vector2(-10, 42), Vector2(-7, 23)
		]), 0)
		k.push(Vector3(0, 55, 0))
		_druck(k, MeshKit.ngon(6.7, 12), 0)
		k.pop()
		k.pop()
	k.mat(Color("203e49"), 0.0, 0.65)
	_linie(k, PackedVector3Array([
		Vector3(-13, -7, 7.7), Vector3(-2, -16, 7.7),
		Vector3(6, -20, 7.7), Vector3(14, -11, 7.7)
	]), 2.1, 5)

	# Ausgefallene Zeilen und verzweigter Bruch vom rechten Rand.
	k.mat(Color("81d6d5"), 0.0, 0.3, 0.65)
	_farbfeld(k, -35, 17, 7.8, 104, 1.1)
	_farbfeld(k, 52, -27, 7.8, 69, 1.6)
	k.mat(Color("173343"), 0.05, 0.49)
	_farbfeld(k, 24, 22, 8.0, 128, 2.3)
	_farbfeld(k, -52, -31, 8.0, 71, 2.2)
	k.mat(Color("10191e"), 0.15, 0.72)
	_riss(k, PackedVector2Array([
		Vector2(88, 52), Vector2(68, 45), Vector2(58, 28),
		Vector2(42, 23), Vector2(47, 11), Vector2(24, -4),
		Vector2(27, -16), Vector2(-4, -32), Vector2(-16, -64)
	]), 8.7, 1.8)
	_riss(k, PackedVector2Array([
		Vector2(43, 23), Vector2(27, 33), Vector2(24, 47),
		Vector2(8, 54), Vector2(4, 67)
	]), 8.8, 1.15)
	_riss(k, PackedVector2Array([
		Vector2(25, -4), Vector2(42, -7), Vector2(56, -23),
		Vector2(72, -21), Vector2(89, -34)
	]), 8.8, 1.25)
	k.mat(Color("bfdee0"), 0.32, 0.26, 0.28)
	_riss(k, PackedVector2Array([
		Vector2(88, 55), Vector2(67, 47), Vector2(56, 30),
		Vector2(40, 24), Vector2(45, 11)
	]), 9.35, 0.65)

	# Bedienelemente und aufklappbarer Standfuss.
	k.mat(Color("303b40"), 0.45, 0.56)
	_schrift(k, Vector3(0, -79, 9.2), "LUMEN", 5.4)
	for x: float in [-86.0, -76.0, -66.0]:
		_scheibe(k, Vector3(x, -79, 8.8), 2.3, 1.8, 10)
	k.mat(Color("87d9d2"), 0.05, 0.28, 0.8)
	_scheibe(k, Vector3(81, -79, 9), 1.9, 1.9, 10)
	k.mat(Color("666e72"), 0.52, 0.53)
	k.push(Vector3(0, 17, -15), Vector3(18, 0, 0))
	_platte(k, Vector3(0, -48, 0), 62, 100, 5, 6, 1.2)
	k.pop()
	k.mat(Color("363e42"), 0.4, 0.65)
	k.push(Vector3(0, 18, -15), Vector3(0, 0, 90))
	k.cyl(5, 72, 12, 0.8)
	k.pop()


# 03 | Ostrava-Raumfahrerabzeichen -------------------------------------------

static func _abzeichen(k: MeshKit) -> void:
	# Gestanzte, dreistufige Fluegel.
	k.mat(Color("a2a6a8"), 0.83, 0.39)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(s, 1, 1))
		k.extrude(PackedVector2Array([
			Vector2(8, -12), Vector2(26, -9), Vector2(32, -4),
			Vector2(24, -4), Vector2(37, 0), Vector2(41, 5),
			Vector2(30, 5), Vector2(44, 10), Vector2(47, 17),
			Vector2(12, 12)
		]), 3.5, 0.65)
		k.mat(Color("737c80"), 0.73, 0.52)
		for i: int in 3:
			var y := 10.5 - float(i) * 7.0
			var x := 40.0 - float(i) * 5.0
			_linie(k, PackedVector3Array([
				Vector3(14, y - 3.5, 2.1), Vector3(x, y + 1, 2.1)
			]), 0.65, 5)
		k.mat(Color("a2a6a8"), 0.83, 0.39)
		k.pop()

	k.mat(Color("b8913a"), 0.87, 0.38)
	_scheibe(k, Vector3(0, 0, 1.2), 21, 5.5, 24, 1)
	k.mat(Color("38484e"), 0.45, 0.47)
	_scheibe(k, Vector3(0, 0, 4), 17.7, 1.6, 24)
	k.mat(Color("d0ab58"), 0.82, 0.35)
	_ring(k, Vector3(0, 0, 5.1), 18.4, 1.0, 24)
	k.mat(Color("c9ced0"), 0.75, 0.35)
	_schrift(k, Vector3(0, 3, 5.5), "7", 17)
	_schrift(k, Vector3(0, -10, 5.5), "JAHRE", 3.8)

	# Umlaufbahn mit kleinem Satelliten.
	k.mat(Color("b8913a"), 0.8, 0.38)
	k.push(Vector3(0, 2, 6.2), Vector3(0, 0, -23), Vector3(1, 0.39, 1))
	_ring(k, Vector3.ZERO, 15, 0.85, 20, 5)
	k.pop()
	_scheibe(k, Vector3(12.5, -3.4, 6.5), 2.0, 1.6, 10)

	# Unteres Schriftband mit ausgepraegten Spitzen.
	k.mat(Color("a2a6a8"), 0.76, 0.43)
	k.push(Vector3(0, -20, 3))
	k.extrude(PackedVector2Array([
		Vector2(-30, -5), Vector2(-26, 0), Vector2(-30, 5),
		Vector2(-15, 4), Vector2(0, 2), Vector2(15, 4),
		Vector2(30, 5), Vector2(26, 0), Vector2(30, -5),
		Vector2(0, -8)
	]), 2.7, 0.45)
	k.pop()
	k.mat(Color("394349"), 0.5, 0.6)
	_schrift(k, Vector3(0, -22, 5.0), "UNFALLFREI", 4.1)

	# Sicherheitsnadel auf der Rueckseite.
	k.mat(Color("858c8c"), 0.89, 0.34)
	for x: float in [-23.0, 23.0]:
		k.box(Vector3(5, 7, 5), 0.8, Vector3(x, 3, -3.4))
	_linie(k, PackedVector3Array([
		Vector3(-23, 3, -5), Vector3(-21, 5, -7),
		Vector3(22, 5, -7), Vector3(23, 3, -5)
	]), 0.85)


# 04 | Nutripak-Synthkaffeebecher --------------------------------------------

static func _kaffeebecher(k: MeshKit) -> void:
	# Duennwandiger konischer Becher, innen vollstaendig ausgeformt.
	k.mat(Color("9a8f84"), 0.03, 0.74)
	k.lathe(PackedVector2Array([
		Vector2(0, -51), Vector2(24, -51), Vector2(25, -54),
		Vector2(28, -54), Vector2(29, -51), Vector2(30, -38),
		Vector2(36, 31), Vector2(38, 49), Vector2(39.5, 51),
		Vector2(39, 53), Vector2(37.2, 54), Vector2(35.9, 52),
		Vector2(35.8, 49), Vector2(27.1, -45), Vector2(25, -48),
		Vector2(0, -48)
	]), 20)

	k.mat(Color("c0b4a1"), 0.03, 0.61)
	k.push(Vector3(0, 52, 0))
	k.torus(37.9, 2.2, 20, 6)
	k.pop()

	# Isolierende Manschette mit festen Pressrillen.
	k.mat(Color("66564a"), 0.0, 0.88)
	k.lathe(PackedVector2Array([
		Vector2(31, -27), Vector2(33.1, -27), Vector2(33.6, -25),
		Vector2(37.4, 19), Vector2(37.6, 22), Vector2(35, 22),
		Vector2(31, -27)
	]), 20)
	k.mat(Color("b47b44"), 0.04, 0.72)
	for y: float in [-23.0, 17.0]:
		var r := 35.6 + y * 0.086
		k.push(Vector3(0, y, 0))
		k.torus(r, 1.0, 20, 5)
		k.pop()

	# Aufdruck folgt in einzelnen Zeichen dem Kegelumfang.
	k.mat(Color("e3d2ad"), 0.0, 0.78)
	var marke := "NUTRIPAK"
	for i: int in marke.length():
		var a := (float(i) - 3.5) * 9.3
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		k.push(Vector3(0, 5, 36.9), Vector3(5, 0, 0))
		k.label(marke.substr(i, 1), 6.2)
		k.pop()
		k.pop()
	k.mat(Color("c9aa7a"), 0.0, 0.73)
	k.push(Vector3(0, -9, 35.8), Vector3(5, 0, 0))
	k.label("SYNTH", 4.3)
	k.pop()

	# Getrockneter dunkler Bodensatz mit unregelmaessigem Rand.
	k.mat(Color("39251b"), 0.03, 0.52)
	k.push(Vector3(0, -47.2, 0), Vector3(-90, 0, 0))
	_fleck(k, Vector3.ZERO, 22, 20, 1.4)
	k.pop()
	k.mat(Color("58402c"), 0.04, 0.43)
	k.push(Vector3(0, -46.6, 0))
	k.torus(22.5, 1.35, 18, 5)
	k.pop()
	k.mat(Color("251b15"), 0.02, 0.42)
	_oval(k, Vector3(7, -45.8, -4), Vector3(8, 2.4, 5.5), 10, 5)


# 05 | Verkohlte Nutripak-Ration ---------------------------------------------

static func _ration_verkohlt(k: MeshKit) -> void:
	# Verformter Folienbeutel mit einer ausgebrannten Ecke.
	var umriss := PackedVector2Array([
		Vector2(-46, -62), Vector2(43, -62), Vector2(47, -58),
		Vector2(45, 17), Vector2(42, 26), Vector2(44, 32),
		Vector2(35, 35), Vector2(32, 44), Vector2(24, 42),
		Vector2(19, 50), Vector2(10, 53), Vector2(8, 62),
		Vector2(-47, 62), Vector2(-44, 50), Vector2(-48, 38),
		Vector2(-46, -42), Vector2(-48, -54)
	])
	k.mat(Color("6d665e"), 0.28, 0.71)
	k.extrude(umriss, 8, 1.4)

	# Aufgewoelbter Inhalt unter der Folie.
	k.mat(Color("777066"), 0.19, 0.71)
	_platte(k, Vector3(-2, -7, 1.5), 83, 88, 24, 12, 5.5)
	k.mat(Color("514b43"), 0.22, 0.72)
	_platte(k, Vector3(-2, -8, -6), 80, 84, 15, 11, 4)

	# Verschweisste, geriffelte Enden.
	k.mat(Color("8a8173"), 0.36, 0.63)
	for i: int in 4:
		var y := 52.0 + float(i) * 2.6
		k.box(Vector3(51, 1.4, 2), 0.35, Vector3(-18, y, 4.3))
		k.box(Vector3(85, 1.4, 2), 0.35, Vector3(-1, -y, 4.3))
	k.mat(Color("a89570"), 0.05, 0.76)
	_platte(k, Vector3(-5, -13, 13.8), 60, 53, 1.3, 3, 0.25)
	k.mat(Color("473b30"), 0.0, 0.83)
	_schrift(k, Vector3(-5, 5, 15.05), "NUTRIPAK", 6.3)
	_farbfeld(k, -5, -2, 15.05, 53, 1.5)
	_schrift(k, Vector3(-6, -12, 15.05), "R-08", 8.5)
	_schrift(k, Vector3(-5, -25, 15.05), "BEDINGT", 4.5)
	_schrift(k, Vector3(-5, -33, 15.05), "200 G", 3.6)

	# Hitzeverfaerbung, verkohlte Kruste und eingerollte Folienkante.
	k.mat(Color("633c27"), 0.08, 0.88)
	_fleck(k, Vector3(18, 17, 15.7), 18, 16, 1)
	k.mat(Color("30251e"), 0.07, 0.94)
	_fleck(k, Vector3(22, 20, 16.35), 15, 13, 2.2)
	k.mat(Color("1d1b19"), 0.02, 0.97)
	_fleck(k, Vector3(24, 22, 17), 10, 9, 0.8)
	_fleck(k, Vector3(-4, 22, 14.2), 5, 4, 2)
	_fleck(k, Vector3(16, -3, 15.8), 3.7, 4, 0.4)
	k.mat(Color("382b22"), 0.12, 0.91)
	_linie(k, PackedVector3Array([
		Vector3(44, 24, 3), Vector3(41, 32, 6),
		Vector3(34, 35, 8), Vector3(30, 42, 5),
		Vector3(23, 41, 4), Vector3(17, 50, 6),
		Vector3(9, 53, 3), Vector3(7, 61, 2)
	]), 2.3, 7)
	k.mat(Color("29231e"), 0.04, 0.95)
	for i: int in 5:
		var a := float(i) * 0.96
		_oval(k, Vector3(27 + cos(a) * 7, 26 + sin(a) * 7, 14.8),
			Vector3(4.5, 3.8, 3.5), 7, 4)


# 06 | Zugangskarte fuer Ebene 4 ---------------------------------------------

static func _zugangskarte(k: MeshKit) -> void:
	k.mat(Color("8a96a0"), 0.1, 0.54)
	_platte(k, Vector3.ZERO, 86, 54, 2.4, 4, 0.4)
	k.mat(Color("35444f"), 0.1, 0.59)
	_farbfeld(k, 0, 16.5, 1.8, 82, 13)
	k.mat(Color("d3dcdb"), 0.0, 0.68)
	_schrift(k, Vector3(-20, 16.5, 2.4), "VEKTRA", 5.8)
	k.mat(Color("c37b40"), 0.05, 0.59)
	_farbfeld(k, 29, 16.5, 2.4, 18, 10)
	k.mat(Color("efdfba"), 0.0, 0.75)
	_schrift(k, Vector3(29, 16.5, 3.0), "4", 7.5)

	# Segmentierter Kontaktchip mit isolierenden Stegen.
	k.mat(Color("655433"), 0.58, 0.48)
	_platte(k, Vector3(-27, -3, 1.55), 18, 16, 1.2, 2, 0.2)
	k.mat(Color("c8a556"), 0.84, 0.33)
	for s: float in [-1.0, 1.0]:
		for i: int in 3:
			var y := -8.0 + float(i) * 5.0
			_platte(k, Vector3(-27 + s * 5.5, y, 2.45), 5.8, 4.2, 0.8, 0.7, 0.12, 1)
	k.mat(Color("ddbb6b"), 0.79, 0.36)
	_platte(k, Vector3(-27, -3, 2.45), 4, 10, 0.8, 1, 0.15, 2)

	k.mat(Color("25343e"), 0.0, 0.74)
	_schrift(k, Vector3(12, 3, 1.85), "EBENE 4", 5.2)
	_schrift(k, Vector3(12, -5, 1.85), "LAGER B", 4.6)
	for i: int in 19:
		var w := 0.6 + float((i * 7) % 3) * 0.45
		_farbfeld(k, -35 + float(i) * 2.35, -19, 1.85, w, 7)
	k.mat(Color("a64637"), 0.0, 0.78)
	k.push(Vector3(24, -17, 2.5), Vector3(0, 0, -8))
	k.frame(MeshKit.round_rect(30, 10, 1.5, 2), MeshKit.round_rect(28, 8, 0.7, 2), 0.6)
	_schrift(k, Vector3(0, 0, 0.5), "EXPIRED", 4.1)
	k.pop()

	k.push(Vector3(0, 0, -1.85), Vector3(0, 180, 0))
	k.mat(Color("30353a"), 0.18, 0.47)
	_farbfeld(k, 0, 11, 0, 85, 12)
	k.mat(Color("d6d8d0"), 0.0, 0.72)
	_farbfeld(k, 0, -6, 0, 70, 9)
	k.mat(Color("46545c"), 0.05, 0.68)
	_schrift(k, Vector3(0, -6, 0.65), "04-B / 7719", 4)
	k.pop()


# 07 | Fleckiges Kartenspiel --------------------------------------------------

static func _karo(k: MeshKit, pos: Vector3, r: float) -> void:
	_druck(k, PackedVector2Array([
		Vector2(pos.x, pos.y + r * 1.35),
		Vector2(pos.x + r, pos.y),
		Vector2(pos.x, pos.y - r * 1.35),
		Vector2(pos.x - r, pos.y)
	]), pos.z)


static func _kartenspiel(k: MeshKit) -> void:
	# Mehrere leicht gegeneinander verschobene Kartenpakete.
	for i: int in 6:
		var x := sin(float(i) * 2.1) * 1.5
		var y := cos(float(i) * 1.3) * 1.1
		var a := sin(float(i) * 1.7) * 3.2
		k.push(Vector3(x, y, -7.5 + float(i) * 2.7), Vector3(0, 0, a))
		if i % 2 == 0:
			k.mat(Color("b8ad91"), 0.0, 0.81)
		else:
			k.mat(Color("d0c4a4"), 0.0, 0.76)
		k.extrude(MeshKit.round_rect(62, 88, 4, 2), 2.45, 0.25)
		k.pop()

	# Rueckseite mit zweifarbigem geometrischem Muster.
	k.push(Vector3(0, 1.1, -9.35), Vector3(0, 180, 0))
	k.mat(Color("374f5b"), 0.0, 0.7)
	_druck(k, MeshKit.round_rect(55, 81, 3, 3), 0)
	k.mat(Color("b7b69a"), 0.0, 0.76)
	k.push(Vector3(0, 0, 0.6))
	k.frame(MeshKit.round_rect(51, 77, 3, 2), MeshKit.round_rect(48, 74, 2, 2), 0.4)
	k.pop()
	for x: float in [-15.0, 0.0, 15.0]:
		for y: float in [-24.0, 0.0, 24.0]:
			_karo(k, Vector3(x, y, 0.65), 5.5)
	k.pop()

	# Herausgerutschte zweite Karte.
	k.push(Vector3(-5, 3, 8.2), Vector3(0, 0, 12))
	k.mat(Color("d8caa7"), 0.0, 0.76)
	k.extrude(MeshKit.round_rect(62, 88, 4, 3), 1.1, 0.2)
	k.mat(Color("28333a"), 0.0, 0.75)
	_schrift(k, Vector3(-24, 35, 1.15), "K", 7)
	_schrift(k, Vector3(24, -35, 1.15), "K", 7, 180)
	k.pop()

	# Oben liegt die Karo-Sieben.
	k.push(Vector3(2, 0, 10), Vector3(0, 0, -5))
	k.mat(Color("e1d4b5"), 0.0, 0.73)
	k.extrude(MeshKit.round_rect(62, 88, 4, 3), 1.2, 0.25)
	k.mat(Color("b1976f"), 0.0, 0.87)
	_fleck(k, Vector3(14, 25, 1.2), 10, 8, 1.7)
	_fleck(k, Vector3(21, 15, 1.2), 3.7, 5, 0.1)
	_fleck(k, Vector3(-18, -29, 1.2), 6, 3, 2.3)
	k.mat(Color("963f36"), 0.0, 0.75)
	for s: float in [-1.0, 1.0]:
		_schrift(k, Vector3(-24 * s, 35 * s, 1.85), "7", 7.5, 0 if s > 0 else 180)
		_karo(k, Vector3(-24 * s, 26.5 * s, 1.85), 2.5)
		for y: float in [-25.0, 0.0, 25.0]:
			_karo(k, Vector3(s * 11, y, 1.85), 5.8)
	_karo(k, Vector3(0, 13, 1.85), 5.8)
	k.pop()


# 08 | Defekte Vektra-Kopfhoerer ---------------------------------------------

static func _kopfhoerer(k: MeshKit) -> void:
	# Federnder Metallbuegel mit separater gepolsterter Unterseite.
	var buegel := PackedVector3Array([
		Vector3(-73, 0, 0), Vector3(-78, 40, 0),
		Vector3(-67, 78, 0), Vector3(-40, 100, 0),
		Vector3(0, 108, 0), Vector3(40, 100, 0),
		Vector3(67, 78, 0), Vector3(78, 40, 0),
		Vector3(73, 0, 0)
	])
	k.mat(Color("5f666b"), 0.52, 0.49)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 2.1))
	_bogen(k, buegel, 5.2, 8, 3)
	k.pop()
	k.mat(Color("30363a"), 0.04, 0.89)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 1.6))
	_bogen(k, PackedVector3Array([
		Vector3(-62, 70, 0), Vector3(-46, 86, 0),
		Vector3(-22, 96, 0), Vector3(0, 99, 0),
		Vector3(22, 96, 0), Vector3(46, 86, 0),
		Vector3(62, 70, 0)
	]), 7.2, 8, 2)
	k.pop()

	for s: float in [-1.0, 1.0]:
		# Teleskopgelenk und versetzte Muschel.
		k.mat(Color("889095"), 0.79, 0.38)
		k.box(Vector3(6, 38, 12), 1.2, Vector3(s * 73, 9, 0))
		k.mat(Color("3a4247"), 0.25, 0.64)
		k.box(Vector3(13, 19, 19), 3, Vector3(s * 74, 18, 0))
		k.mat(Color("a9ada9"), 0.72, 0.43)
		_scheibe(k, Vector3(s * 74, 18, 9.6), 3.7, 2.1, 10)

		var schief := 13.0 if s < 0.0 else -5.0
		k.push(Vector3(s * 68, -21, 0), Vector3(0, 0, schief))
		k.push(Vector3.ZERO, Vector3(0, 0, -90 * s), Vector3(1.16, 1, 0.9))
		k.mat(Color("5f666b"), 0.3, 0.54)
		k.lathe(PackedVector2Array([
			Vector2(0, -8), Vector2(29, -8), Vector2(34, -4),
			Vector2(35, 3), Vector2(32, 12), Vector2(24, 17),
			Vector2(16, 19), Vector2(0, 19)
		]), 16)
		k.mat(Color("242a2e"), 0.08, 0.87)
		k.push(Vector3(0, -10, 0))
		k.torus(26, 8.5, 16, 7)
		k.pop()
		k.mat(Color("30373a"), 0.05, 0.91)
		k.push(Vector3(0, -9, 0))
		k.cyl(20, 3, 14, 0.4)
		k.pop()
		k.mat(Color("899398"), 0.7, 0.42)
		k.push(Vector3(0, 13.7, 0))
		k.torus(26.5, 1.2, 16, 5)
		k.pop()
		k.mat(Color("333b40"), 0.32, 0.58)
		k.push(Vector3(0, 19, 0))
		k.cyl(16, 2.4, 16, 0.4)
		k.pop()
		k.mat(Color("b6bfc0"), 0.28, 0.56)
		k.push(Vector3(0, 20.8, 0), Vector3(-90, 0, 0))
		k.label("V", 13)
		k.pop()
		k.pop()
		k.pop()

	# Abgerissenes Kabel an der linken Muschel.
	k.mat(Color("252c30"), 0.06, 0.84)
	_bogen(k, PackedVector3Array([
		Vector3(-73, -55, 4), Vector3(-78, -70, 5),
		Vector3(-69, -85, 11), Vector3(-47, -90, 18),
		Vector3(-37, -103, 20)
	]), 2.9, 7, 3)
	k.mat(Color("41494e"), 0.12, 0.72)
	k.push_dir(Vector3(-74, -58, 4), Vector3(-4, -15, 1))
	k.cyl(5.5, 16, 10, 1.1, 3.7)
	k.pop()
	k.mat(Color("a24c3b"), 0.05, 0.75)
	_linie(k, PackedVector3Array([
		Vector3(-37, -102, 20), Vector3(-35, -110, 22),
		Vector3(-29, -114, 25)
	]), 1.15)
	k.mat(Color("628495"), 0.05, 0.7)
	_linie(k, PackedVector3Array([
		Vector3(-38, -102, 19), Vector3(-41, -108, 16),
		Vector3(-40, -117, 18)
	]), 1.1)
	k.mat(Color("b87944"), 0.86, 0.38)
	_linie(k, PackedVector3Array([
		Vector3(-29, -114, 25), Vector3(-25, -117, 24)
	]), 0.65, 5)
	_linie(k, PackedVector3Array([
		Vector3(-40, -117, 18), Vector3(-42, -121, 17)
	]), 0.65, 5)


# 09 | Vektra-Datapad mit gesprungenem Glas ----------------------------------

static func _datapad(k: MeshKit) -> void:
	k.mat(Color("343b40"), 0.22, 0.67)
	_platte(k, Vector3.ZERO, 119, 205, 15, 13, 3.1)
	k.mat(Color("6f777c"), 0.56, 0.48)
	_platte(k, Vector3(0, 0, -4.7), 117, 202, 9, 12, 2.5)
	k.push(Vector3(0, 0, 5.5))
	k.frame(MeshKit.round_rect(120, 206, 12), MeshKit.round_rect(105, 179, 6), 6.5)
	k.pop()

	k.mat(Color("1d282e"), 0.28, 0.32)
	_platte(k, Vector3(0, 0, 6.5), 107, 182, 4.5, 7, 0.8)
	k.mat(Color("223b42"), 0.14, 0.25, 0.08)
	_druck(k, MeshKit.round_rect(99, 172, 4, 3), 9.4)

	# Eckprotektoren aus schwarzem Elastomer.
	k.mat(Color("394147"), 0.07, 0.78)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.push(Vector3(sx * 52, sy * 94, 0), Vector3.ZERO, Vector3(sx, sy, 1))
			k.extrude(PackedVector2Array([
				Vector2(-12, 4), Vector2(1, 4), Vector2(4, 1),
				Vector2(4, -12), Vector2(10, -12), Vector2(10, 3),
				Vector2(4, 10), Vector2(-12, 10)
			]), 19, 1.4)
			k.pop()

	# Eingefrorene Notizanwendung mit zwei unvollstaendigen Eintraegen.
	k.mat(Color("48737a"), 0.0, 0.45, 0.2)
	_farbfeld(k, 0, 73, 10.0, 95, 18)
	k.mat(Color("a4d5cc"), 0.0, 0.4, 0.48)
	_schrift(k, Vector3(-18, 73, 10.6), "NOTIZEN", 7.3)
	for i: int in 3:
		_farbfeld(k, 32 + float(i) * 4.5, 71 + float(i), 10.6, 2.5, 4 + float(i) * 2)
	k.mat(Color("86b7af"), 0.0, 0.43, 0.35)
	_schrift(k, Vector3(-7, 49, 10.1), "EINKAUF", 7)
	k.mat(Color("527b7b"), 0.0, 0.49, 0.23)
	for i: int in 4:
		var y := 31.0 - float(i) * 13.0
		k.push(Vector3(-36, y, 10.15))
		k.frame(MeshKit.round_rect(6, 6, 1, 1), MeshKit.round_rect(4, 4, 0.5, 1), 0.45)
		k.pop()
		_farbfeld(k, -3 + float(i % 2) * 4, y, 10.2, 43 + float((i * 11) % 18), 2.5)
	k.mat(Color("3a5b60"), 0.0, 0.48, 0.17)
	_farbfeld(k, 0, -23, 10.15, 88, 1.6)
	k.mat(Color("729c99"), 0.0, 0.5, 0.27)
	_schrift(k, Vector3(-5, -38, 10.1), "TESTAMENT", 6.2)
	_farbfeld(k, -8, -53, 10.1, 62, 2.3)
	_farbfeld(k, -18, -63, 10.1, 42, 2.3)

	# Einschlag am linken Rand mit langen, sich verzweigenden Spruengen.
	k.mat(Color("10191c"), 0.18, 0.62)
	_fleck(k, Vector3(-36, 24, 10.95), 5.8, 7.4, 1.4)
	_riss(k, PackedVector2Array([
		Vector2(-51, 33), Vector2(-36, 24), Vector2(-25, 8),
		Vector2(-12, 5), Vector2(-7, -12), Vector2(14, -24),
		Vector2(10, -36), Vector2(31, -55), Vector2(37, -84)
	]), 11.6, 1.7)
	_riss(k, PackedVector2Array([
		Vector2(-36, 24), Vector2(-21, 38), Vector2(-22, 52),
		Vector2(-5, 66), Vector2(7, 65), Vector2(23, 87)
	]), 11.6, 1.3)
	_riss(k, PackedVector2Array([
		Vector2(-36, 24), Vector2(-12, 25), Vector2(1, 17),
		Vector2(22, 26), Vector2(34, 17), Vector2(50, 18)
	]), 11.6, 1.15)
	_riss(k, PackedVector2Array([
		Vector2(-7, -12), Vector2(-18, -22), Vector2(-17, -37),
		Vector2(-36, -52), Vector2(-48, -76)
	]), 11.6, 0.9)
	k.mat(Color("9bc0c2"), 0.27, 0.32, 0.12)
	_riss(k, PackedVector2Array([
		Vector2(-49, 35), Vector2(-35, 26), Vector2(-23, 10),
		Vector2(-10, 7), Vector2(-5, -11), Vector2(15, -23)
	]), 12.2, 0.56)

	# Kamera, Hersteller, seitliche Wippe und Wartungsdeckel.
	k.mat(Color("20282b"), 0.38, 0.35)
	_scheibe(k, Vector3(0, 96, 9), 3.5, 1.8, 12)
	k.mat(Color("618999"), 0.3, 0.19)
	_scheibe(k, Vector3(0, 96, 10.1), 1.8, 1.1, 10)
	k.mat(Color("c7cdca"), 0.35, 0.53)
	_schrift(k, Vector3(0, -96, 9.4), "VEKTRA", 5.6)
	k.mat(Color("939a9b"), 0.65, 0.44)
	k.box(Vector3(4, 29, 6), 1, Vector3(60, 42, 0))
	k.mat(Color("465056"), 0.45, 0.6)
	_platte(k, Vector3(0, -32, -9.4), 90, 106, 2.4, 7, 0.5)
	k.push(Vector3(0, -32, -10.8), Vector3(0, 180, 0))
	for x: float in [-38.0, 38.0]:
		for y: float in [-45.0, 45.0]:
			_schraube(k, Vector3(x, y, 0), 1.65)
	k.pop()


# 10 | Brocki, das Stationsmaskottchen ---------------------------------------

static func _plueschtier(k: MeshKit) -> void:
	# Unregelmaessige, weich gefuellte Asteroidenform.
	k.mat(Color("9c8f86"), 0.0, 0.98)
	_oval(k, Vector3(0, 3, 0), Vector3(83, 74, 65), 16, 10)
	_oval(k, Vector3(-45, 34, -6), Vector3(39, 39, 43), 10, 6)
	_oval(k, Vector3(34, 50, -9), Vector3(39, 32, 40), 10, 6)
	_oval(k, Vector3(54, -13, -3), Vector3(36, 42, 42), 10, 6)
	k.mat(Color("897d76"), 0.0, 0.99)
	_oval(k, Vector3(-41, -35, -19), Vector3(41, 37, 39), 10, 6)

	# Stoffkrater mit eingenaehten dunkleren Mulden.
	k.mat(Color("786b64"), 0.0, 0.97)
	_oval(k, Vector3(-43, 42, 40), Vector3(17, 12, 6), 10, 5)
	_oval(k, Vector3(41, 40, 40), Vector3(11, 8, 5), 9, 5)
	k.mat(Color("b1a096"), 0.0, 0.97)
	k.push(Vector3(-43, 42, 42), Vector3(-12, -20, -18), Vector3(1, 0.7, 1))
	_ring(k, Vector3.ZERO, 15, 3, 12, 5)
	k.pop()
	k.push(Vector3(41, 40, 42), Vector3(-15, 22, 12), Vector3(1, 0.73, 1))
	_ring(k, Vector3.ZERO, 10, 2.5, 10, 5)
	k.pop()

	# Knopfaugen, helle Stickpunkte und aufgesticktes Laecheln.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("413936"), 0.03, 0.69)
		_oval(k, Vector3(s * 24, 11, 61), Vector3(9, 12, 5), 10, 6)
		k.mat(Color("ded2b7"), 0.0, 0.82)
		_oval(k, Vector3(s * 24 - 2, 15, 65.5), Vector3(2.6, 3.2, 1.9), 7, 4)
		k.mat(Color("ab7566"), 0.0, 0.98)
		_oval(k, Vector3(s * 40, -6, 55), Vector3(10, 5, 3), 9, 4)
	k.mat(Color("483b35"), 0.0, 0.96)
	_bogen(k, PackedVector3Array([
		Vector3(-19, -13, 62), Vector3(-10, -21, 62),
		Vector3(1, -23, 62), Vector3(13, -20, 60),
		Vector3(20, -12, 61)
	]), 2.3, 6, 2)

	# Zwei kurze Stoffarme und unterschiedlich sitzende Fuesse.
	k.mat(Color("8b7e75"), 0.0, 0.99)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 80, -13, 5), Vector3(0, 0, s * 31))
		k.ellipsoid(Vector3(17, 34, 20), 10, 6)
		k.pop()
		k.push(Vector3(s * 34, -67, 19), Vector3(10, s * 15, s * 8))
		k.ellipsoid(Vector3(25, 20, 32), 10, 6)
		k.pop()

	# Abgesetzte Bauchplakette und herausstehendes Webetikett.
	k.mat(Color("53666a"), 0.0, 0.93)
	k.push(Vector3(0, -43, 51), Vector3(28, 0, -6))
	k.extrude(MeshKit.round_rect(52, 18, 7, 3), 3, 0.6)
	k.mat(Color("ddc694"), 0.0, 0.93)
	_schrift(k, Vector3(0, 0, 2.2), "BROCKI", 7.5)
	k.pop()
	k.mat(Color("c5b79e"), 0.0, 0.94)
	k.push(Vector3(77, -43, -8), Vector3(0, 15, -21))
	k.box(Vector3(33, 14, 2), 0.4)
	k.mat(Color("655c54"), 0.0, 0.87)
	_schrift(k, Vector3(3, 0, 1.6), "OSTRAVA", 4)
	k.pop()

	# Sichtbare Naht entlang der Stirn.
	k.mat(Color("6e6058"), 0.0, 0.98)
	for i: int in 7:
		var a := -0.68 + float(i) * 0.21
		var x := 71.0 * sin(a)
		var y := 62.0 * cos(a) + 5.0
		_linie(k, PackedVector3Array([
			Vector3(x - 2, y - 2, 35), Vector3(x + 2, y + 2, 35)
		]), 1.0, 5)


# 11 | Lumen-Lesebrille ------------------------------------------------------

static func _lesebrille(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 34, 0, 0), Vector3(0, s * 5, s * 2))
		k.mat(Color("414e53"), 0.62, 0.4)
		k.frame(MeshKit.round_rect(58, 39, 12, 4), MeshKit.round_rect(52, 33, 9, 4), 5)
		k.mat(Color("9bb2b8"), 0.17, 0.19)
		k.extrude(MeshKit.round_rect(53, 34, 9.5, 4), 2.7, 0.55)
		k.mat(Color("c6d9d9"), 0.18, 0.21, 0.05)
		_druck(k, PackedVector2Array([
			Vector2(-21, 6), Vector2(-16, 13), Vector2(-6, 14),
			Vector2(-14, 8), Vector2(-19, 1)
		]), 2.0)

		if s < 0.0:
			k.mat(Color("3d555d"), 0.2, 0.46)
			_riss(k, PackedVector2Array([
				Vector2(-25, 7), Vector2(-16, 4), Vector2(-11, 0),
				Vector2(-5, 1), Vector2(2, -6), Vector2(12, -8),
				Vector2(19, -14)
			]), 2.65, 0.95)
			_riss(k, PackedVector2Array([
				Vector2(-11, 0), Vector2(-6, 9), Vector2(4, 15)
			]), 2.65, 0.65)
			_riss(k, PackedVector2Array([
				Vector2(2, -6), Vector2(8, -2), Vector2(12, 5),
				Vector2(23, 8)
			]), 2.65, 0.55)
			k.mat(Color("d7e3df"), 0.17, 0.22)
			_riss(k, PackedVector2Array([
				Vector2(-24, 8), Vector2(-16, 5), Vector2(-11, 1),
				Vector2(-5, 2), Vector2(2, -5)
			]), 3.25, 0.36)
		k.pop()

		# Scharnier mit Schraube und nach hinten gebogenem Buegel.
		k.mat(Color("7d898c"), 0.78, 0.38)
		k.box(Vector3(9, 8, 8), 1, Vector3(s * 64, 8, -3))
		k.push(Vector3(s * 66, 8, -5))
		k.cyl(2.8, 11, 10, 0.45)
		k.pop()
		k.mat(Color("39474d"), 0.42, 0.48)
		_bogen(k, PackedVector3Array([
			Vector3(s * 66, 8, -5), Vector3(s * 69, 8, -28),
			Vector3(s * 71, 6, -71), Vector3(s * 70, 3, -100),
			Vector3(s * 65, -5, -117), Vector3(s * 61, -20, -130)
		]), 2.6, 7, 3)
		k.mat(Color("293338"), 0.05, 0.76)
		_bogen(k, PackedVector3Array([
			Vector3(s * 70, 3, -98), Vector3(s * 66, -4, -115),
			Vector3(s * 61, -20, -130), Vector3(s * 59, -23, -134)
		]), 3.6, 7, 2)
		k.mat(Color("b7ada0"), 0.08, 0.54)
		k.push(Vector3(s * 8, -4, -5), Vector3(0, 0, s * 19))
		k.ellipsoid(Vector3(3.3, 7, 3.5), 9, 5)
		k.pop()

	k.mat(Color("59676b"), 0.75, 0.38)
	_bogen(k, PackedVector3Array([
		Vector3(-10, 6, 2), Vector3(-5, 10, 3),
		Vector3(0, 11, 3), Vector3(5, 10, 3), Vector3(10, 6, 2)
	]), 2.7, 7, 2)
	k.mat(Color("b69355"), 0.73, 0.42)
	_linie(k, PackedVector3Array([
		Vector3(-7, 9, 5), Vector3(0, 12, 5), Vector3(7, 9, 5)
	]), 0.9, 5)


# 12 | Kautabakdose mit Funkfrequenz -----------------------------------------

static func _tabakdose(k: MeshKit) -> void:
	# Hohle Blechdose mit eingerolltem Rand.
	k.mat(Color("8b7f6a"), 0.72, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -12), Vector2(32, -12), Vector2(36, -11),
		Vector2(38, -8), Vector2(38, 7), Vector2(39, 9),
		Vector2(39, 11), Vector2(37, 12), Vector2(35.8, 10),
		Vector2(35.8, -6), Vector2(33, -9), Vector2(0, -9)
	]), 20)
	k.mat(Color("b1a58d"), 0.78, 0.42)
	k.push(Vector3(0, 10, 0))
	k.torus(37.5, 1.5, 20, 6)
	k.pop()
	k.mat(Color("5b5143"), 0.39, 0.69)
	k.push(Vector3(0, -4, 0))
	k.torus(38.1, 0.8, 20, 5)
	k.pop()

	# Zurueckgeschobener Deckel mit gepresstem Zierring.
	k.push(Vector3(0, 17, -39), Vector3(-18, 0, 0))
	k.mat(Color("8b7f6a"), 0.68, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(38.5, -5), Vector2(40, -5), Vector2(40, 2),
		Vector2(38, 4), Vector2(34, 4), Vector2(32, 3),
		Vector2(0, 3), Vector2(0, 1.2), Vector2(37, 1.2),
		Vector2(38.5, 0), Vector2(38.5, -5)
	]), 20)
	k.mat(Color("b9a47d"), 0.74, 0.42)
	k.push(Vector3(0, 4, 0))
	k.torus(34, 1.15, 20, 5)
	k.pop()
	k.mat(Color("4d493b"), 0.22, 0.75)
	k.push(Vector3(0, 3.65, 0), Vector3(-90, 0, 0))
	_druck(k, MeshKit.ngon(29, 20), 0)
	k.mat(Color("c4ae7d"), 0.22, 0.66)
	_schrift(k, Vector3(0, 5, 0.65), "KAU", 12)
	_schrift(k, Vector3(0, -9, 0.65), "TABAK", 7.5)
	k.pop()
	k.pop()

	# Gefalteter Zettel im Dosenboden.
	k.push(Vector3(0, -5, 7), Vector3(-90, 0, -13))
	k.mat(Color("d5c7a2"), 0.0, 0.92)
	k.extrude(PackedVector2Array([
		Vector2(-25, -12), Vector2(24, -12), Vector2(25, 9),
		Vector2(18, 13), Vector2(-24, 12)
	]), 1.4, 0.2)
	k.mat(Color("a89a7b"), 0.0, 0.93)
	_farbfeld(k, -12, 0, 1.3, 1.1, 21)
	k.mat(Color("454b4a"), 0.0, 0.87)
	_schrift(k, Vector3(3, 3, 1.95), "143.70", 5.8, -3)
	_schrift(k, Vector3(9, -5, 1.95), "MHZ", 4.2)
	k.pop()

	# Vereinzelte dunkle Tabakreste.
	k.mat(Color("483526"), 0.02, 0.93)
	for i: int in 6:
		var a := float(i) * 1.06
		_oval(k, Vector3(cos(a) * 30, -7.7, sin(a) * 29), Vector3(2.7, 1.2, 1.7), 6, 4)


# 13 | Verbeulte Ostrava-Feldflasche -----------------------------------------

static func _flaschenkorpus(k: MeshKit) -> void:
	# Elliptische Querschnitte mit lokaler Einbeulung an der Vorderseite.
	var profil := PackedVector2Array([
		Vector2(39, -72), Vector2(47, -69), Vector2(53, -61),
		Vector2(55, -45), Vector2(55, -20), Vector2(55, 0),
		Vector2(55, 17), Vector2(54, 34), Vector2(50, 47),
		Vector2(40, 57), Vector2(25, 64), Vector2(17, 67)
	])
	var punkte := PackedVector3Array()
	var indices := PackedInt32Array()
	var n := 20
	for j: int in profil.size():
		var r: float = profil[j].x
		var y: float = profil[j].y
		for i: int in n:
			var a := TAU * float(i) / float(n)
			var x := cos(a) * r
			var z := sin(a) * r * 0.61
			var dx := (x - 22.0) / 23.0
			var dy := (y - 4.0) / 26.0
			if z > 0.0:
				z -= 15.0 * exp(-(dx * dx + dy * dy) * 1.6)
			var dx2 := (x + 31.0) / 18.0
			var dy2 := (y + 41.0) / 19.0
			if z < 0.0:
				z += 8.0 * exp(-(dx2 * dx2 + dy2 * dy2) * 2.0)
			punkte.push_back(Vector3(x, y, z))
	for j: int in profil.size() - 1:
		for i: int in n:
			var a := j * n + i
			var b := j * n + (i + 1) % n
			var c := b + n
			var d := a + n
			indices.append_array(PackedInt32Array([a, b, c, a, c, d]))
	var unten := punkte.size()
	punkte.push_back(Vector3(0, -72, 0))
	var oben := punkte.size()
	punkte.push_back(Vector3(0, 67, 0))
	var letzte := (profil.size() - 1) * n
	for i: int in n:
		var naechster := (i + 1) % n
		indices.append_array(PackedInt32Array([
			unten, naechster, i,
			oben, letzte + i, letzte + naechster
		]))
	k.raw(punkte, indices, 43.0)


static func _feldflasche(k: MeshKit) -> void:
	k.mat(Color("7a7f72"), 0.55, 0.6)
	_flaschenkorpus(k)

	# Geboerdelte Seitennaht mit einer rostigen undichten Stelle.
	k.mat(Color("62695e"), 0.67, 0.58)
	for s: float in [-1.0, 1.0]:
		_bogen(k, PackedVector3Array([
			Vector3(s * 17, 66, 0), Vector3(s * 39, 58, 0),
			Vector3(s * 53, 42, 0), Vector3(s * 55, 16, 0),
			Vector3(s * 55, -35, 0), Vector3(s * 52, -60, 0),
			Vector3(s * 43, -71, 0), Vector3(s * 26, -72, 0)
		]), 1.9, 6, 2)
	k.mat(Color("94512f"), 0.22, 0.85)
	_bogen(k, PackedVector3Array([
		Vector3(-55, -18, 1), Vector3(-56, -27, 2),
		Vector3(-55, -36, 1), Vector3(-53, -48, 2)
	]), 2.65, 6, 2)
	k.mat(Color("633c29"), 0.17, 0.93)
	_oval(k, Vector3(-55, -31, 2), Vector3(3.2, 6, 4), 9, 5)
	k.mat(Color("302e26"), 0.18, 0.79)
	_linie(k, PackedVector3Array([
		Vector3(-57.5, -26, 3), Vector3(-58, -31, 4),
		Vector3(-56.5, -35, 4)
	]), 1.1, 5)

	# Hals, Dichtung und gerippter Schraubverschluss.
	k.mat(Color("a3a597"), 0.8, 0.42)
	k.push(Vector3(0, 73, 0))
	k.cyl(16, 21, 16, 1.1)
	k.pop()
	k.mat(Color("383e38"), 0.1, 0.78)
	k.push(Vector3(0, 73, 0))
	k.torus(16, 2.2, 16, 6)
	k.pop()
	k.mat(Color("4d574d"), 0.27, 0.65)
	k.push(Vector3(0, 86, 0))
	k.cyl(20, 20, 16, 2.6)
	k.pop()
	k.mat(Color("687165"), 0.31, 0.6)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 30, 0))
		k.box(Vector3(3, 14, 2.6), 0.6, Vector3(0, 86, 19.5))
		k.pop()
	k.mat(Color("899184"), 0.51, 0.47)
	k.push(Vector3(0, 96, 0))
	k.cyl(13, 1.8, 16, 0.4)
	k.pop()

	# Am Hals befestigter Sicherungsriemen.
	k.mat(Color("514d40"), 0.03, 0.88)
	_bogen(k, PackedVector3Array([
		Vector3(16, 86, 0), Vector3(30, 88, -2),
		Vector3(36, 78, -5), Vector3(31, 65, -6),
		Vector3(19, 59, -5), Vector3(14, 70, -3)
	]), 3.4, 7, 3)

	# Typenschild unterhalb der Delle.
	k.push(Vector3(0, -40, 33.2), Vector3(0, 0, -2))
	k.mat(Color("596156"), 0.36, 0.7)
	k.extrude(MeshKit.round_rect(51, 24, 5, 3), 2.6, 0.5)
	k.mat(Color("c2bda0"), 0.12, 0.72)
	_schrift(k, Vector3(0, 4, 2), "OSTRAVA", 6.1)
	_schrift(k, Vector3(0, -5, 2), "0.75 L", 4.3)
	k.pop()


# 14 | Vergilbter Foto-Ausdruck ----------------------------------------------

static func _fotoausdruck(k: MeshKit) -> void:
	# Papiertraeger mit abgestossener oberer rechter Ecke.
	k.mat(Color("d8c8a2"), 0.0, 0.86)
	k.extrude(PackedVector2Array([
		Vector2(-48, -56), Vector2(47, -56), Vector2(48, -54),
		Vector2(48, 45), Vector2(38, 56), Vector2(-47, 56),
		Vector2(-48, 54)
	]), 1.2, 0.18)

	# Verblasste Aufnahme einer Station ueber einem Planeten.
	k.mat(Color("626e70"), 0.0, 0.43)
	_druck(k, PackedVector2Array([
		Vector2(-42, -39), Vector2(42, -39), Vector2(42, 42),
		Vector2(35, 49), Vector2(-42, 49)
	]), 1.2)
	k.mat(Color("d3bc89"), 0.0, 0.54)
	k.push(Vector3(-23, 29, 1.85))
	_druck(k, MeshKit.ngon(10.5, 18), 0)
	k.pop()
	k.mat(Color("a99d7b"), 0.0, 0.65)
	_druck(k, PackedVector2Array([
		Vector2(-42, -39), Vector2(42, -39), Vector2(42, -10),
		Vector2(32, -5), Vector2(17, 0), Vector2(0, 2),
		Vector2(-16, 0), Vector2(-31, -5), Vector2(-42, -12)
	]), 1.85)
	k.mat(Color("c7b68f"), 0.0, 0.62)
	_druck(k, PackedVector2Array([
		Vector2(-42, -13), Vector2(-30, -6), Vector2(-16, -1),
		Vector2(0, 1), Vector2(17, -1), Vector2(31, -6),
		Vector2(42, -11), Vector2(42, -14), Vector2(30, -9),
		Vector2(16, -4), Vector2(0, -2), Vector2(-16, -4),
		Vector2(-30, -9), Vector2(-42, -16)
	]), 2.5)
	k.mat(Color("817c65"), 0.0, 0.68)
	_fleck(k, Vector3(-20, -24, 2.5), 13, 7, 1.7)
	_fleck(k, Vector3(22, -18, 2.5), 15, 8, 0.5)

	# Silhouette der Orbitalstation mit Solarfluegeln und Speichen.
	k.push(Vector3(9, 20, 3.15), Vector3(0, 0, -17))
	k.mat(Color("3f4948"), 0.0, 0.63)
	_farbfeld(k, 0, 0, 0, 55, 3)
	_farbfeld(k, 0, 0, 0.6, 7, 29)
	for s: float in [-1.0, 1.0]:
		_farbfeld(k, s * 20, 0, 0.65, 14, 13)
		k.mat(Color("77817a"), 0.0, 0.6)
		for j: int in 3:
			_farbfeld(k, s * 20, -4 + float(j) * 4, 1.25, 12, 0.8)
		k.mat(Color("3f4948"), 0.0, 0.63)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.65, 1))
	k.push(Vector3(0, 0, 1.3))
	k.frame(MeshKit.ngon(13, 20), MeshKit.ngon(10, 20), 0.4)
	k.pop()
	k.pop()
	k.mat(Color("d7bc82"), 0.0, 0.54)
	_farbfeld(k, 0, 0, 2, 4, 5)
	k.pop()

	# Chemische Verfaerbung im weissen Rand und umgeknickte Ecke.
	k.mat(Color("bfa77d"), 0.0, 0.91)
	_fleck(k, Vector3(-31, -48, 1.25), 9, 3.7, 1.2)
	_fleck(k, Vector3(21, -48, 1.25), 5, 2.9, 0.8)
	k.mat(Color("b9a37e"), 0.0, 0.86)
	k.push(Vector3(38, 45, 1.2), Vector3(-14, 16, 0))
	k.extrude(PackedVector2Array([
		Vector2(0, 10), Vector2(10, 0), Vector2(0, 0)
	]), 0.9, 0.1)
	k.pop()

	# Auf der Rueckseite steht eine persoenliche Widmung.
	k.push(Vector3(0, 0, -1.25), Vector3(0, 180, 0))
	k.mat(Color("bca981"), 0.0, 0.94)
	_fleck(k, Vector3(-31, 40, 0), 10, 7, 2.2)
	_fleck(k, Vector3(31, -42, 0), 8, 4, 0.4)
	k.mat(Color("56554a"), 0.0, 0.87)
	_schrift(k, Vector3(-9, 17, 0.65), "FUER MO.", 6.4, -6)
	_schrift(k, Vector3(0, 0, 0.65), "KOMM HEIL", 6.6, -5)
	_schrift(k, Vector3(7, -16, 0.65), "HEIM.", 7.4, -6)
	_riss(k, PackedVector2Array([
		Vector2(-14, -25), Vector2(-4, -26),
		Vector2(9, -27), Vector2(25, -26)
	]), 0.65, 0.68)
	k.pop()

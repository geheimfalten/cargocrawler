extends RefCounted

const STAHL := Color("52758b")
const BLAU := Color("365365")
const EISEN := Color("39454b")
const BLANK := Color("aab1ab")
const CREME := Color("e1d9bf")
const KERAMIK := Color("eee5ce")
const GRUEN := Color("245b48")
const GRUEN_DUNKEL := Color("194436")
const GUMMI := Color("20282a")
const SCHWARZ := Color("11191c")
const MESSING := Color("b49760")
const KUPFER := Color("a66b48")
const ORANGE := Color("e67a2e")
const FLICKEN := Color("91856b")
const F := Vector3.FORWARD
const U := Vector3.UP
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return ["au_duesenpatrone", "au_schneidkopf"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	# Die Baugruppen sind in Millimetern bemasst.
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"au_duesenpatrone":
			_duesenpatrone(k)
		"au_schneidkopf":
			_schneidkopf(k)
	k.pop()
	return k.recenter()


static func _blech(k: MeshKit, farbe: Color, p: Vector3, groesse: Vector3, fase: float = 1.5) -> void:
	k.mat(farbe, 0.38, 0.53).box(groesse, fase, p)


static func _rund(k: MeshKit, farbe: Color, p: Vector3, achse: Vector3, r: float, h: float, n: int = 16, fase: float = 1.0) -> void:
	k.mat(farbe, 0.62, 0.43).push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _schrift(k: MeshKit, p: Vector3, text: String, h: float, farbe: Color = CREME) -> void:
	k.mat(farbe, 0.04, 0.68).push(p, Vector3(0, 180, 0))
	k.label(text, h)
	k.pop()


# Zwei Flaschen mit getrennten Standringen und gemeinsamem Druckverteiler.
# Aussenmasse 300 x 340 x 200 mm.
static func _duesenpatrone(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 77.0, 0, 0))
		_flasche(k, s)
		k.pop()

	# Zwei durchgehende Spannbaender um beide Flaschen.
	for y: float in [55.0, 181.0]:
		_schelle(k, y)

	# Rueckseitige Schlitten fuer die Aufnahme am Rucksack.
	for s: float in [-1.0, 1.0]:
		var x: float = s * 58.0
		_blech(k, BLAU, Vector3(x, 118, 75), Vector3(27, 159, 24), 3.0)
		_blech(k, STAHL, Vector3(x, 118, 90), Vector3(35, 145, 20), 3.0)
		_blech(k, EISEN, Vector3(x, 118, 99), Vector3(12, 118, 2), 0.6)
		for y: float in [55.0, 181.0]:
			_blech(k, BLANK, Vector3(x, y, 95), Vector3(31, 12, 9), 1.2)

	# Querleitung, Ventilsitze und mittlerer Verteilerblock.
	_rund(k, BLANK, Vector3(0, 260, 0), X, 10.5, 158, 12, 1.0)
	for s: float in [-1.0, 1.0]:
		_rund(k, MESSING, Vector3(s * 77.0, 256, 0), U, 20, 22, 8, 1.5)
		_rund(k, EISEN, Vector3(s * 77.0, 270, 0), U, 16, 10, 12, 1.0)
		_rund(k, BLANK, Vector3(s * 49.0, 260, 0), X, 14, 12, 8, 1.0)
	_blech(k, BLAU, Vector3(0, 257, -8), Vector3(56, 38, 44), 5.0)
	_rund(k, EISEN, Vector3(0, 261, -36), F, 17, 26, 12, 1.5)
	_manometer(k)

	# Seitlich versetzte Schnellkupplung mit innenliegendem Ventil.
	_blech(k, EISEN, Vector3(77, 253, -27), Vector3(32, 29, 46), 4.0)
	k.push_dir(Vector3(77, 253, -44), F)
	k.mat(MESSING, 0.78, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(17, 0), Vector2(19, 2),
		Vector2(19, 12), Vector2(14, 15), Vector2(14, 31),
		Vector2(16, 33), Vector2(16, 42), Vector2(13, 45),
		Vector2(10, 45), Vector2(10, 30), Vector2(0, 30)
	]), 14)
	k.mat(STAHL, 0.58, 0.42)
	k.push(Vector3(0, 22, 0)).cyl(20, 17, 12, 1.5).pop()
	k.mat(ORANGE, 0.23, 0.57)
	k.push(Vector3(0, 25, 0)).cyl(20.8, 4, 12, 0.5).pop()
	k.mat(SCHWARZ, 0.12, 0.73)
	k.push(Vector3(0, 35, 0)).cyl(9.8, 5, 12, 0.0).pop()
	k.mat(BLANK, 0.78, 0.35)
	k.push(Vector3(0, 39, 0)).cyl(4.5, 6, 8, 0.6).pop()
	k.pop()

	# Der Buegel ist hinter den Ventilen angeschlagen.
	for s: float in [-1.0, 1.0]:
		_blech(k, STAHL, Vector3(s * 111.0, 226, 31), Vector3(24, 50, 25), 3.5)
		_rund(k, BLANK, Vector3(s * 111.0, 240, 16), F, 7, 9, 6, 0.8)
	k.mat(STAHL, 0.58, 0.43)
	k.tube(PackedVector3Array([
		Vector3(-111, 235, 31), Vector3(-111, 301, 31),
		Vector3(-108, 313, 31), Vector3(-100, 322, 31),
		Vector3(-88, 326, 31), Vector3(88, 326, 31),
		Vector3(100, 322, 31), Vector3(108, 313, 31),
		Vector3(111, 301, 31), Vector3(111, 235, 31)
	]), 9, 10)
	k.mat(GUMMI, 0.05, 0.78)
	k.push_dir(Vector3(0, 326, 31), X).cyl(14, 126, 16, 2.0).pop()
	for x: float in [-58.0, 58.0]:
		_rund(k, EISEN, Vector3(x, 326, 31), X, 14, 5, 16, 0.6)
	# Reparaturwicklung am rechten Griffende.
	k.mat(FLICKEN, 0.03, 0.84)
	k.push_dir(Vector3(38, 326, 31), X).cyl(14, 19, 16, 0.5).pop()


static func _flasche(k: MeshKit, seite: float) -> void:
	k.mat(GRUEN if seite < 0.0 else GRUEN_DUNKEL, 0.31, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0, 5), Vector2(46, 5), Vector2(57, 8),
		Vector2(64, 15), Vector2(68, 27), Vector2(68, 199),
		Vector2(67, 206), Vector2(64, 211), Vector2(0, 211)
	]), 20, 42.0)

	# Aufgesetzter, gewoelbter Schulterbereich mit schmaler Lackkante.
	k.mat(CREME, 0.24, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(65, 201), Vector2(68.5, 201), Vector2(68.5, 207),
		Vector2(66, 216), Vector2(60, 225), Vector2(50, 233),
		Vector2(36, 239), Vector2(23, 242), Vector2(21, 247),
		Vector2(0, 247)
	]), 20, 44.0)
	_rund(k, EISEN, Vector3(0, 246, 0), U, 24, 7, 12, 1.0)

	# Flacher Gummifuss mit eingezogenem Boden.
	k.mat(GUMMI, 0.06, 0.79)
	k.lathe(PackedVector2Array([
		Vector2(48, 0), Vector2(63, 0), Vector2(69, 5),
		Vector2(70, 18), Vector2(68, 24), Vector2(63, 24),
		Vector2(61, 13), Vector2(48, 9), Vector2(48, 0)
	]), 16, 32.0)

	if seite < 0.0:
		_blech(k, CREME, Vector3(0, 124, -66), Vector3(66, 43, 7), 2.0)
		_schrift(k, Vector3(0, 129, -70.3), "DR-2", 12, GRUEN_DUNKEL)
		_blech(k, GRUEN_DUNKEL, Vector3(0, 114, -70.4), Vector3(45, 2, 1.4), 0.0)
	else:
		# Ausgetauschtes Typenschild mit zwei ungleichen Haltern.
		_blech(k, EISEN, Vector3(0, 121, -66), Vector3(61, 55, 7), 2.5)
		_blech(k, FLICKEN, Vector3(0, 121, -70), Vector3(51, 43, 3), 1.0)
		_schrift(k, Vector3(0, 126, -72.3), "O2", 15)
		_blech(k, ORANGE, Vector3(0, 108, -72), Vector3(31, 4, 1.5), 0.0)
		for x: float in [-23.0, 23.0]:
			_rund(k, BLANK, Vector3(x, 143, -71), F, 3, 3, 6, 0.0)


static func _schelle(k: MeshKit, y: float) -> void:
	# Die geraden Abschnitte verbinden die beiden Halbkreise tangential.
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.mat(EISEN, 0.67, 0.46)
	k.frame(
		MeshKit.round_rect(300, 146, 73, 5),
		MeshKit.round_rect(286, 132, 66, 5),
		19
	)
	k.pop()
	_blech(k, STAHL, Vector3(0, y, -75), Vector3(65, 24, 12), 2.5)
	_blech(k, BLANK, Vector3(0, y, -82), Vector3(34, 14, 5), 1.0)
	_blech(k, GUMMI, Vector3(0, y, -85), Vector3(15, 5, 2), 0.5)
	for x: float in [-24.0, 24.0]:
		_rund(k, BLANK, Vector3(x, y, -82), F, 4.5, 4, 6, 0.5)


static func _manometer(k: MeshKit) -> void:
	# Die Zifferblattseite bleibt in der lokalen XY-Ebene.
	k.push(Vector3(0, 264, -68))
	_rund(k, EISEN, Vector3(0, 0, 7), F, 34, 29, 20, 3.0)
	_rund(k, CREME, Vector3(0, 0, -9), F, 29, 5, 20, 0.7)
	k.mat(BLANK, 0.79, 0.33)
	k.push_dir(Vector3(0, 0, -10), F)
	k.lathe(PackedVector2Array([
		Vector2(28, -5), Vector2(34, -5), Vector2(36, -2),
		Vector2(36, 4), Vector2(33, 7), Vector2(29, 7),
		Vector2(27, 5), Vector2(27, 0), Vector2(28, -5)
	]), 20)
	k.pop()

	for i: int in 13:
		var winkel: float = -120.0 + float(i) * 20.0
		var lang: bool = i % 3 == 0
		var laenge: float = 6.0 if lang else 3.5
		k.push(Vector3(0, 0, -12.5), Vector3(0, 0, winkel))
		k.mat(ORANGE if i >= 10 else EISEN, 0.05, 0.65)
		k.box(Vector3(1.7 if lang else 1.1, laenge, 1.0), 0.0, Vector3(0, 24.0 - laenge * 0.5, 0))
		k.pop()

	_schrift(k, Vector3(0, -12, -12.7), "BAR", 4.5, EISEN)
	k.push(Vector3(0, 0, -14.5), Vector3(0, 0, -39))
	k.mat(ORANGE, 0.27, 0.46)
	k.extrude(PackedVector2Array([
		Vector2(-2, -6), Vector2(2, -6),
		Vector2(1.1, 13), Vector2(0, 22), Vector2(-1.1, 13)
	]), 1.5, 0.0)
	k.pop()
	_rund(k, EISEN, Vector3(0, 0, -17), F, 4.5, 5, 10, 0.6)
	k.pop()

	# Unterer Druckabgang als Stirnanschluss des Verteilers.
	_rund(k, BLAU, Vector3(0, 215, -62), F, 15, 48, 12, 1.5)
	_rund(k, MESSING, Vector3(0, 215, -88), F, 17, 14, 8, 1.0)
	_rund(k, SCHWARZ, Vector3(0, 215, -96), F, 11, 8, 12, 0.6)


# Offene Schale mit liegendem Brenner und dahinter aufgewickelter Leitung.
# Aussenmasse 360 x 220 x 180 mm.
static func _schneidkopf(k: MeshKit) -> void:
	_schale(k)
	_kabel(k)

	# Zwei unterschiedlich hohe Formbacken halten den Brenner.
	for x: float in [-100.0, 57.0]:
		var hoehe: float = 49.0 if x < 0.0 else 61.0
		_blech(k, EISEN, Vector3(x, 19.0 + hoehe * 0.5, -27), Vector3(32, hoehe, 76), 4.0)
		for s: float in [-1.0, 1.0]:
			_blech(k, GUMMI, Vector3(x, hoehe + 16.0, -27.0 + s * 29.0), Vector3(34, 21, 15), 3.0)

	# Die lokale Y-Achse des Drehprofils zeigt zur Duese nach +X.
	k.push_dir(Vector3(0, 104, -27), X)
	_brenner(k)
	k.pop()

	# Abgewinkelter Anschluss oberhalb des hinteren Brennergehaeuses.
	_blech(k, GRUEN, Vector3(-105, 149, -27), Vector3(65, 57, 60), 8.0)
	_blech(k, BLAU, Vector3(-105, 171, -27), Vector3(68, 17, 64), 3.0)
	_rund(k, EISEN, Vector3(-105, 186, -27), U, 24, 21, 12, 2.0)
	_rund(k, MESSING, Vector3(-105, 198, -27), U, 21, 13, 8, 1.5)
	_rund(k, STAHL, Vector3(-105, 210, -27), U, 25, 20, 16, 2.5)
	_rund(k, EISEN, Vector3(-105, 194, 0), Vector3.BACK, 15, 35, 12, 1.5)
	_rund(k, BLANK, Vector3(-105, 194, 18), Vector3.BACK, 13, 12, 10, 1.0)
	_blech(k, CREME, Vector3(-105, 149, -57), Vector3(46, 21, 3), 1.0)
	_schrift(k, Vector3(-105, 149, -59.3), "P-7", 10, BLAU)


static func _schale(k: MeshKit) -> void:
	# Durchgehender Boden mit ebener Standflaeche.
	k.push(Vector3(0, 7, 0), Vector3(90, 0, 0))
	k.mat(BLAU, 0.42, 0.56)
	k.extrude(MeshKit.round_rect(360, 180, 16, 3), 14, 2.0)
	k.pop()

	k.push(Vector3(0, 28, 0), Vector3(90, 0, 0))
	k.mat(STAHL, 0.41, 0.51)
	k.frame(
		MeshKit.round_rect(360, 180, 16, 3),
		MeshKit.round_rect(346, 166, 9, 3),
		34
	)
	k.pop()

	# Umgelegter Rand und dunkle, austauschbare Einlage.
	k.push(Vector3(0, 45, 0), Vector3(90, 0, 0))
	k.mat(BLANK, 0.64, 0.47)
	k.frame(
		MeshKit.round_rect(358, 178, 15, 3),
		MeshKit.round_rect(340, 160, 6, 3),
		5
	)
	k.pop()
	k.push(Vector3(0, 17, 0), Vector3(90, 0, 0))
	k.mat(GUMMI, 0.04, 0.83)
	k.extrude(MeshKit.round_rect(344, 164, 10, 2), 7, 1.5)
	k.pop()

	# Eingelassene Kennzeichnung und aufgenietete Reparaturlasche.
	_blech(k, CREME, Vector3(-74, 29, -89), Vector3(99, 22, 2), 0.6)
	_schrift(k, Vector3(-74, 29, -90.8), "ARC-7", 12, BLAU)
	_blech(k, FLICKEN, Vector3(112, 28, -89), Vector3(54, 25, 2), 0.7)
	for x: float in [93.0, 131.0]:
		_rund(k, EISEN, Vector3(x, 28, -89), F, 3, 2, 6, 0.0)
	_blech(k, ORANGE, Vector3(112, 28, -89.5), Vector3(17, 6, 1), 0.0)


static func _brenner(k: MeshKit) -> void:
	# Hinteres Gehaeuse mit abgesetzter Verschlusskappe.
	k.mat(GRUEN, 0.35, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0, -150), Vector2(29, -150), Vector2(36, -145),
		Vector2(40, -135), Vector2(40, -76), Vector2(37, -66),
		Vector2(31, -59), Vector2(27, -54), Vector2(0, -54)
	]), 20, 40.0)
	_rund(k, EISEN, Vector3(0, -148, 0), U, 35, 15, 16, 2.0)
	_rund(k, BLANK, Vector3(0, -157, 0), U, 24, 6, 12, 1.0)
	_rund(k, GUMMI, Vector3(0, -161, 0), U, 16, 4, 12, 0.5)
	_rund(k, STAHL, Vector3(0, -78, 0), U, 42, 15, 16, 1.8)
	_rund(k, CREME, Vector3(0, -87, 0), U, 40.7, 5, 16, 0.6)

	# Durchgehender Waermeleiter und freiliegender langer Hals.
	k.mat(EISEN, 0.72, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -63), Vector2(29, -63), Vector2(32, -58),
		Vector2(32, -49), Vector2(24, -43), Vector2(24, 23),
		Vector2(21, 33), Vector2(21, 85), Vector2(18, 93),
		Vector2(0, 93)
	]), 16, 36.0)

	# Sechs einzeln gedrehte Kuehlrippen mit sichtbarem Zwischenraum.
	for i: int in 6:
		var y: float = -43.0 + float(i) * 11.0
		var r: float = 39.0 - float(i) * 1.7
		k.mat(BLANK if i != 3 else STAHL, 0.76, 0.41)
		k.push(Vector3(0, y, 0))
		k.lathe(PackedVector2Array([
			Vector2(23, -3), Vector2(r - 2.0, -3),
			Vector2(r, -1.5), Vector2(r, 1.5),
			Vector2(r - 2.0, 3), Vector2(23, 3)
		]), 14, 25.0)
		k.pop()

	_rund(k, KUPFER, Vector3(0, 30, 0), U, 25, 9, 16, 1.0)
	_rund(k, BLANK, Vector3(0, 56, 0), U, 22.5, 39, 16, 1.2)
	_rund(k, GUMMI, Vector3(0, 76, 0), U, 24, 6, 16, 0.6)

	# Stahlblauer Fokusring, abgestuft und mit axialen Griffleisten.
	k.mat(STAHL, 0.55, 0.42)
	k.lathe(PackedVector2Array([
		Vector2(19, 76), Vector2(28, 76), Vector2(33, 81),
		Vector2(33, 99), Vector2(30, 104), Vector2(25, 108),
		Vector2(18, 108), Vector2(18, 76), Vector2(19, 76)
	]), 20, 33.0)
	for i: int in 10:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 36.0, 0))
		k.mat(BLAU, 0.55, 0.48)
		k.box(Vector3(5, 15, 3), 0.0, Vector3(0, 90, 33.5))
		k.pop()
	_rund(k, ORANGE, Vector3(0, 102, 0), U, 31.5, 3, 20, 0.5)

	# Keramikisolator mit vertiefter Oeffnung und Kupferduese.
	k.mat(KERAMIK, 0.05, 0.34)
	k.lathe(PackedVector2Array([
		Vector2(17, 103), Vector2(25, 105), Vector2(26, 111),
		Vector2(25, 117), Vector2(21, 122), Vector2(17, 139),
		Vector2(15, 144), Vector2(10, 144), Vector2(9, 139),
		Vector2(9, 115), Vector2(17, 103)
	]), 18, 39.0)
	k.mat(KUPFER, 0.81, 0.37)
	k.lathe(PackedVector2Array([
		Vector2(0, 129), Vector2(9.5, 129), Vector2(9.5, 144),
		Vector2(8, 150), Vector2(5, 154), Vector2(3.5, 154),
		Vector2(3.5, 146), Vector2(0, 146)
	]), 14, 34.0)
	_rund(k, SCHWARZ, Vector3(0, 147, 0), U, 3.4, 2, 10, 0.0)


static func _kabel(k: MeshKit) -> void:
	# Die beiden Windungen sind eine einzige Leitung mit axialem Versatz.
	var weg := PackedVector3Array([
		Vector3(-105, 194, 19), Vector3(-105, 194, 32),
		Vector3(-97, 193, 42), Vector3(-78, 190, 47),
		Vector3(-44, 188, 48), Vector3(-10, 188, 48)
	])
	for i: int in 41:
		var a: float = TAU * float(i) / 20.0
		weg.push_back(Vector3(
			25.0 + 78.0 * sin(a),
			110.0 + 78.0 * cos(a),
			48.0 + float(i) * 0.4
		))
	weg.push_back(Vector3(54, 187, 65))
	weg.push_back(Vector3(87, 181, 65))
	weg.push_back(Vector3(113, 166, 63))
	weg.push_back(Vector3(128, 145, 59))
	weg.push_back(Vector3(132, 126, 55))
	k.mat(GUMMI, 0.06, 0.74)
	k.tube(weg, 6.5, 7)

	# Textilband haelt die Windungen am unteren Scheitel zusammen.
	_blech(k, FLICKEN, Vector3(25, 33, 54), Vector3(22, 20, 34), 3.0)
	_blech(k, EISEN, Vector3(25, 34, 36), Vector3(13, 10, 4), 1.0)

	# Zugentlastung und haengender zweipoliger Stecker.
	k.push_dir(Vector3(132, 128, 55), Vector3.DOWN)
	k.mat(EISEN, 0.22, 0.63)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(7, 0), Vector2(10, 8),
		Vector2(10, 20), Vector2(14, 25), Vector2(14, 29),
		Vector2(0, 29)
	]), 12)
	for y: float in [8.0, 14.0, 20.0]:
		_rund(k, GUMMI, Vector3(0, y, 0), U, 11.5, 3, 10, 0.4)
	_rund(k, GRUEN, Vector3(0, 39, 0), U, 17, 28, 12, 2.0)
	_rund(k, BLANK, Vector3(0, 53, 0), U, 18, 8, 12, 1.0)
	_rund(k, SCHWARZ, Vector3(0, 59, 0), U, 14, 6, 12, 0.6)
	for s: float in [-1.0, 1.0]:
		_rund(k, MESSING, Vector3(s * 6.0, 67, 0), U, 2.8, 13, 8, 0.5)
	k.pop()

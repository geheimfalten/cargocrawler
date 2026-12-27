extends RefCounted

## Alle Baumaße innerhalb der Modellfunktionen in Millimetern.
## Die gemeinsame Transformation in build() setzt sie in Meter um.
## Vorderseite -Z, Wandanschluss Z=0, Standfläche bzw. Decke Y=0.

const STAHL := Color("808b8c")
const ALU := Color("afb8b5")
const EISEN := Color("424e50")
const GUMMI := Color("222b2c")
const SCHWARZ := Color("121b1d")
const KERAMIK := Color("d5d0b6")
const KUPFER := Color("b76b42")
const MESSING := Color("b79348")
const PAPIER := Color("e1d3a6")
const TINTE := Color("343d43")
const ROT := Color("ac4033")
const GELB := Color("d99a32")
const GRUEN := Color("74edb9")
const AMBER := Color("ffb649")
const ROSA := Color("ff7897")
const VIOLETT := Color("b49aff")
const BLAU := Color("82d9ff")
const GLAS := Color("0b1413")


static func ids() -> PackedStringArray:
	return [
		"jr_pegel", "jr_lot", "jr_fach", "jr_sortierer",
		"jr_dirigent", "jr_applaus", "jr_schicht", "jr_bohrkern",
		"jr_wetter", "jr_sonne", "jr_sicherung", "jr_leuchte"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"jr_pegel": _pegel(k)
		"jr_lot": _lot(k)
		"jr_fach": _fach(k)
		"jr_sortierer": _sortierer(k)
		"jr_dirigent": _dirigent(k)
		"jr_applaus": _applaus(k)
		"jr_schicht": _schicht(k)
		"jr_bohrkern": _bohrkern(k)
		"jr_wetter": _wetter(k)
		"jr_sonne": _sonne(k)
		"jr_sicherung": _sicherung(k)
		"jr_leuchte": _leuchte(k)
	k.pop()
	return k


## Mittelpunkt des Textes, nutzbare Glasfläche und X-Neigung.
## Die Glasfront selbst liegt jeweils zwei Millimeter dahinter.
static func schirm(id: String) -> Array:
	match id:
		"jr_pegel":
			return [Vector3(0, 1.257, -0.212), Vector2(0.400, 0.264), 0.0]
		"jr_lot":
			return [Vector3(-0.057, 0.077, -0.242), Vector2(0.432, 0.284), 0.0]
		"jr_fach":
			return [Vector3(-0.025, 0.066, -0.242), Vector2(0.424, 0.274), 0.0]
		"jr_sortierer":
			return [Vector3(0, 0.955, -0.202), Vector2(0.536, 0.254), 10.0]
		"jr_dirigent":
			return [Vector3(-0.088, 1.095, -0.222), Vector2(0.560, 0.306), 0.0]
		"jr_applaus":
			return [Vector3(0, 0.034, -0.247), Vector2(0.444, 0.256), 0.0]
		"jr_schicht":
			return [Vector3(0, 1.093, -0.042), Vector2(0.426, 0.252), 0.0]
		"jr_bohrkern":
			return [Vector3(-0.076, 0.174, -0.272), Vector2(0.384, 0.262), 0.0]
		"jr_wetter":
			return [Vector3(0.038, 0.019, -0.247), Vector2(0.370, 0.238), 0.0]
		"jr_sonne":
			return [Vector3(0, 0.085, -0.172), Vector2(0.324, 0.206), 0.0]
	return []


# ---------------------------------------------------------------------------
# Gemeinsame Bauteile
# ---------------------------------------------------------------------------

static func _blech(k: MeshKit, c: Color, p: Vector3, s: Vector3, b: float = 4.0) -> void:
	k.mat(c, 0.48, 0.53).box(s, b, p)


static func _gummi(k: MeshKit, p: Vector3, s: Vector3, b: float = 3.0) -> void:
	k.mat(GUMMI, 0.06, 0.82).box(s, b, p)


static func _stift(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n: int = 12) -> void:
	k.mat(c, 0.67, 0.39).push_dir(p, achse)
	k.cyl(r, h, n, minf(1.8, h * 0.12)).pop()


static func _draht(k: MeshKit, c: Color, punkte: PackedVector3Array, r: float, n: int = 8) -> void:
	k.mat(c, 0.18, 0.54).tube(punkte, r, n)


static func _schrauben(k: MeshKit, x: float, y: float, z: float, w: float, h: float, r: float = 8.0) -> void:
	k.mat(STAHL, 0.82, 0.38)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.bolt(Vector3(x + sx * w * 0.5, y + sy * h * 0.5, z + r * 0.22), Vector3.FORWARD, r)


static func _druck(k: MeshKit, text: String, p: Vector3, h: float, c: Color = KERAMIK) -> void:
	k.mat(c, 0.02, 0.76)
	k.push(p, Vector3(0, 180, 0)).label(text, h).pop()


static func _schild(k: MeshKit, text: String, p: Vector3, w: float, h: float, grund: Color = EISEN, schrift: Color = KERAMIK) -> void:
	_blech(k, grund, p + Vector3(0, 0, -4), Vector3(w, h, 12), 2)
	_druck(k, text, p + Vector3(0, 0, -10.8), minf(h * 0.52, w / maxf(1.0, text.length() * 0.94)), schrift)


static func _zettel(k: MeshKit, p: Vector3, text: String, winkel: float = -6.0) -> void:
	k.push(p, Vector3(0, 0, winkel))
	k.mat(PAPIER, 0.0, 0.91).box(Vector3(112, 73, 10), 1.5, Vector3(0, 0, -3))
	_druck(k, text, Vector3(0, 8, -8.8), 15, TINTE)
	# Die zweite Zeile ist eine unregelmäßige Bleistiftunterstreichung.
	k.mat(TINTE, 0.0, 0.85)
	k.tube(PackedVector3Array([
		Vector3(-39, -14, -8), Vector3(-12, -16, -8),
		Vector3(14, -13, -8), Vector3(38, -15, -8)
	]), 1.6, 5)
	k.push(Vector3(-12, 34, -8), Vector3(0, 0, 5))
	k.mat(Color("b4a57b"), 0.0, 0.84).box(Vector3(54, 18, 10), 1).pop()
	k.pop()


static func _lampe(k: MeshKit, p: Vector3, c: Color, r: float = 10.0) -> void:
	_stift(k, GUMMI, p + Vector3(0, 0, -5), Vector3.FORWARD, r + 4, 15, 10)
	k.mat(c, 0.08, 0.24, 0.78)
	k.push_dir(p + Vector3(0, 0, -14), Vector3.FORWARD)
	k.cyl(r, 10, 10, 2).pop()


static func _knopf(k: MeshKit, p: Vector3, c: Color, r: float = 23.0, winkel: float = 0.0) -> void:
	_stift(k, EISEN, p + Vector3(0, 0, -5), Vector3.FORWARD, r + 5, 16)
	_stift(k, c, p + Vector3(0, 0, -20), Vector3.FORWARD, r, 26, 12)
	k.push(p + Vector3(0, 0, -33), Vector3(0, 0, winkel))
	_blech(k, KERAMIK, Vector3(0, r * 0.38, -1), Vector3(5, r * 0.77, 10), 1)
	k.pop()


static func _rahmen(k: MeshKit, p: Vector3, w: float, h: float, rand: float, tiefe: float, c: Color, radius: float = 23.0) -> void:
	k.mat(c, 0.53, 0.46).push(p)
	k.frame(
		MeshKit.round_rect(w, h, radius, 3),
		MeshKit.round_rect(w - rand * 2, h - rand * 2, maxf(4.0, radius - rand * 0.65), 3),
		tiefe
	).pop()


## p liegt auf der Glasfront. Der Rahmen ragt nur außerhalb der Textfläche vor.
static func _monitor(k: MeshKit, p: Vector3, w: float, h: float, c: Color, neigung: float = 0.0) -> void:
	k.push(p, Vector3(neigung, 0, 0))
	_blech(k, c, Vector3(0, 0, 39), Vector3(w + 82, h + 82, 64), 16)
	_rahmen(k, Vector3(0, 0, 11), w + 62, h + 62, 24, 34, GUMMI, 27)
	k.mat(GLAS, 0.0, 0.15, 0.0)
	k.box(Vector3(w + 20, h + 20, 20), 5, Vector3(0, 0, 10))
	_schrauben(k, 0, 0, -6, w + 36, h + 36, 5.5)
	k.pop()


## Aufliegende Rückplatte und vier echte Seitenwände mit freiem Innenraum.
## Die vordere Bezugsebene liegt bei -t.
static func _wanne(k: MeshKit, w: float, h: float, t: float, c: Color) -> void:
	_blech(k, EISEN, Vector3(0, 0, -13), Vector3(w, h, 26), 6)
	for s: float in [-1.0, 1.0]:
		_blech(k, c, Vector3(s * (w * 0.5 - 15), 0, -(t + 16) * 0.5), Vector3(30, h - 8, t - 16), 5)
		_blech(k, c, Vector3(0, s * (h * 0.5 - 15), -(t + 18) * 0.5), Vector3(w - 42, 30, t - 18), 5)


static func _front(k: MeshKit, w: float, h: float, t: float, c: Color) -> void:
	_blech(k, c, Vector3(0, 0, -t + 3), Vector3(w - 8, h - 8, 24), 7)
	_schrauben(k, 0, 0, -t - 9, w - 52, h - 52, 8)


static func _lueftung(k: MeshKit, p: Vector3, w: float, anzahl: int, abstand: float = 19.0) -> void:
	_gummi(k, p + Vector3(0, 0, -3), Vector3(w + 18, anzahl * abstand + 10, 12))
	for i: int in range(anzahl):
		var y: float = (i - (anzahl - 1) * 0.5) * abstand
		k.push(p + Vector3(0, y, -10), Vector3(-22, 0, 0))
		_blech(k, STAHL, Vector3.ZERO, Vector3(w, 10, 18), 2)
		k.pop()


static func _flicken(k: MeshKit, p: Vector3, w: float, h: float, winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_blech(k, Color("889487"), Vector3(0, 0, -4), Vector3(w, h, 14), 3)
	_schrauben(k, 0, 0, -11, w - 24, h - 24, 5)
	k.pop()


static func _fuesse(k: MeshKit, w: float, d: float, h: float = 45.0) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var p := Vector3(x * (w * 0.5 - 58), h * 0.5, z * (d * 0.5 - 53))
			_gummi(k, p, Vector3(94, h, 84), 9)
			_blech(k, STAHL, p + Vector3(0, h * 0.5, 0), Vector3(104, 18, 92), 4)


static func _skala(k: MeshKit, p: Vector3, r: float, winkel: float, licht: Color) -> void:
	_stift(k, EISEN, p + Vector3(0, 0, -7), Vector3.FORWARD, r, 22, 18)
	k.mat(KERAMIK, 0.04, 0.6)
	k.push_dir(p + Vector3(0, 0, -20), Vector3.FORWARD).cyl(r - 8, 12, 18, 2).pop()
	for i: int in range(9):
		var a: float = -116.0 + i * 29.0
		k.push(p + Vector3(0, 0, -26), Vector3(0, 0, a))
		_blech(k, ROT if i >= 7 else TINTE, Vector3(0, r - 20, -1), Vector3(4, 11 if i % 2 == 0 else 7, 10), 0)
		k.pop()
	k.push(p + Vector3(0, 0, -29), Vector3(0, 0, winkel))
	k.mat(licht, 0.14, 0.35, 0.67)
	k.box(Vector3(5, r * 0.78, 10), 1, Vector3(0, r * 0.30, -2))
	k.pop()
	_stift(k, MESSING, p + Vector3(0, 0, -35), Vector3.FORWARD, 9, 15, 8)


# ---------------------------------------------------------------------------
# Tanker
# ---------------------------------------------------------------------------

## Der Sockel trägt eine hohle Säule mit Frontplatte.
## Die Pegelrohre stecken zwischen paarigen Fassungen, das Rad sitzt auf der Nabe.
static func _pegel(k: MeshKit) -> void:
	var lack := Color("39766e")
	var hell := Color("6c9681")
	_fuesse(k, 830, 490)
	_blech(k, EISEN, Vector3(0, 72, 0), Vector3(860, 70, 520), 15)
	_blech(k, lack, Vector3(0, 130, 12), Vector3(778, 74, 430), 13)
	# Säule mit offenem Innenraum und tragenden Querholmen.
	_blech(k, EISEN, Vector3(0, 845, 181), Vector3(694, 1400, 34), 7)
	for s: float in [-1.0, 1.0]:
		_blech(k, lack, Vector3(334 * s, 848, 19), Vector3(42, 1410, 350), 8)
	for y: float in [185.0, 797.0, 1510.0]:
		_blech(k, STAHL, Vector3(0, y, 13), Vector3(660, 45, 332), 6)
	_blech(k, lack, Vector3(0, 839, -139), Vector3(668, 1392, 34), 8)
	_blech(k, hell, Vector3(0, 1570, 12), Vector3(758, 160, 410), 20)
	_schild(k, "PA-118", Vector3(0, 1580, -193), 207, 54)
	_monitor(k, Vector3(0, 1257, -210), 400, 264, EISEN)
	for s: float in [-1.0, 1.0]:
		var x: float = s * 306
		for y: float in [928.0, 1445.0]:
			_blech(k, MESSING, Vector3(x, y, -181), Vector3(83, 51, 84), 7)
			_stift(k, EISEN, Vector3(x, y, -205), Vector3.UP, 32, 63, 12)
		# Hohle Schaugläser mit geschlossener Wandung.
		k.mat(Color("549b91"), 0.12, 0.21)
		k.push(Vector3(x, 1186, -205))
		k.lathe(PackedVector2Array([
			Vector2(23, -240), Vector2(23, 240),
			Vector2(16, 240), Vector2(16, -240), Vector2(23, -240)
		]), 12).pop()
		var stand: float = 1101 if s < 0 else 1322
		_stift(k, MESSING, Vector3(x, stand, -205), Vector3.UP, 28, 29, 12)
		_blech(k, KERAMIK, Vector3(x + s * 47, 1184, -171), Vector3(31, 456, 37), 3)
		for i: int in range(11):
			var yy: float = 986 + i * 39 + (9 if s > 0 else 0)
			_blech(k, TINTE, Vector3(x + s * 47, yy, -191), Vector3(22 if i % 2 == 0 else 12, 4, 10), 0)
	_schild(k, "EBBE-FLUT", Vector3(0, 1010, -156), 236, 48, EISEN)
	_lampe(k, Vector3(-190, 1010, -156), GRUEN, 12)
	_lampe(k, Vector3(190, 1010, -156), AMBER, 12)
	# Handrad mit geschlossener Felge und vier einzelnen Speichen.
	_stift(k, STAHL, Vector3(0, 637, -181), Vector3.FORWARD, 71, 68, 16)
	_stift(k, MESSING, Vector3(0, 637, -222), Vector3.FORWARD, 43, 61, 12)
	k.push(Vector3(0, 637, -237), Vector3(90, 0, 0))
	k.mat(Color("a44635"), 0.43, 0.52).torus(173, 17, 24, 8)
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_blech(k, ROT, Vector3(99, 0, 0), Vector3(146, 21, 24), 5)
		k.pop()
	k.pop()
	_lueftung(k, Vector3(0, 300, -156), 322, 6)
	_flicken(k, Vector3(-248, 414, -156), 122, 91, -8)
	_zettel(k, Vector3(235, 752, -156), "MOND", 8)
	for y: float in [212.0, 854.0, 1490.0]:
		_schrauben(k, 0, y, -156, 610, 42, 7)


## Die Wanne trägt den Schirm und die auskragende Haube.
## Das Lot hängt an einem durchgehenden Draht, die Papierrolle auf zwei Wangen.
static func _lot(k: MeshKit) -> void:
	var lack := Color("416267")
	_wanne(k, 740, 690, 181, lack)
	_front(k, 740, 690, 181, lack)
	_monitor(k, Vector3(-57, 77, -240), 432, 284, Color("344749"))
	_blech(k, EISEN, Vector3(-40, 287, -243), Vector3(606, 28, 154), 5)
	for s: float in [-1.0, 1.0]:
		_blech(k, EISEN, Vector3(-40 + s * 291, 198, -236), Vector3(24, 185, 133), 5)
	_schild(k, "LOT-8", Vector3(-183, -140, -190), 167, 47)
	_lampe(k, Vector3(-55, -142, -190), GRUEN)
	_lampe(k, Vector3(-14, -142, -190), AMBER)
	_knopf(k, Vector3(190, -200, -190), MESSING, 33, 38)
	# Papierrolle und schräg herausgelaufener Streifen.
	for x: float in [-273.0, 43.0]:
		_blech(k, STAHL, Vector3(x, -235, -226), Vector3(24, 94, 92), 6)
	_stift(k, EISEN, Vector3(-115, -235, -252), Vector3.RIGHT, 15, 335)
	k.mat(PAPIER, 0.0, 0.85).push_dir(Vector3(-115, -235, -252), Vector3.RIGHT)
	k.lathe(PackedVector2Array([
		Vector2(41, -139), Vector2(41, 139), Vector2(12, 139),
		Vector2(12, -139), Vector2(41, -139)
	]), 16).pop()
	k.push(Vector3(-111, -278, -284), Vector3(-8, 0, -3))
	k.mat(PAPIER, 0.0, 0.89).box(Vector3(227, 89, 11), 2)
	_druck(k, "008-008", Vector3(0, -14, -6.2), 17, TINTE)
	k.pop()
	# Seitenarm und mechanisches Tiefenlot.
	_blech(k, MESSING, Vector3(306, 218, -232), Vector3(66, 45, 112), 6)
	_stift(k, STAHL, Vector3(306, 214, -276), Vector3.FORWARD, 25, 30)
	_draht(k, MESSING, PackedVector3Array([
		Vector3(306, 213, -280), Vector3(305, 83, -280),
		Vector3(313, -24, -276), Vector3(309, -106, -273)
	]), 6)
	k.mat(MESSING, 0.78, 0.32).push(Vector3(309, -142, -273))
	k.lathe(PackedVector2Array([
		Vector2(0, -72), Vector2(10, -63), Vector2(34, 2),
		Vector2(34, 20), Vector2(14, 42), Vector2(0, 42)
	]), 14).pop()
	_flicken(k, Vector3(192, -290, -190), 131, 46, 4)
	_zettel(k, Vector3(102, -130, -190), "UFER", -4)


# ---------------------------------------------------------------------------
# Containerträger
# ---------------------------------------------------------------------------

## Die drei versetzten Rahmen greifen aufeinander und in die Frontplatte.
## Der Etikettenspender besitzt einen offenen Schlitz zwischen zwei Backen.
static func _fach(k: MeshKit) -> void:
	var lack := Color("bb8130")
	_wanne(k, 780, 700, 171, lack)
	_front(k, 780, 700, 171, Color("a86e27"))
	_rahmen(k, Vector3(-10, 57, -186), 659, 475, 27, 38, EISEN, 28)
	_rahmen(k, Vector3(-19, 62, -204), 610, 431, 25, 37, GELB, 26)
	_rahmen(k, Vector3(-25, 66, -222), 564, 392, 24, 35, Color("82602d"), 23)
	_monitor(k, Vector3(-25, 66, -240), 424, 274, Color("d3a34d"))
	# Ungewöhnlich tiefes, nochmals gerahmtes Einschubfach.
	_blech(k, EISEN, Vector3(-116, -235, -205), Vector3(404, 112, 68), 9)
	_gummi(k, Vector3(-116, -229, -242), Vector3(356, 45, 15))
	for y: float in [-254.0, -205.0]:
		_blech(k, ALU, Vector3(-116, y, -260), Vector3(367, 20, 56), 4)
	k.push(Vector3(-164, -244, -276), Vector3(-13, 0, -3))
	k.mat(PAPIER, 0.0, 0.85).box(Vector3(177, 64, 10), 1)
	_druck(k, "004-004", Vector3(0, -5, -5.8), 17, TINTE)
	k.pop()
	_blech(k, GELB, Vector3(224, -224, -197), Vector3(183, 120, 45), 8)
	_gummi(k, Vector3(224, -215, -222), Vector3(116, 22, 15))
	_rahmen(k, Vector3(224, -215, -233), 138, 49, 12, 24, STAHL, 13)
	_druck(k, "0-0", Vector3(224, -264, -220.3), 15, SCHWARZ)
	_lampe(k, Vector3(344, 134, -180), AMBER, 11)
	_lampe(k, Vector3(344, 82, -180), GRUEN, 11)
	_lampe(k, Vector3(344, 30, -180), AMBER, 11)
	_knopf(k, Vector3(342, -62, -180), ROT, 21, -32)
	_schild(k, "FACH-12", Vector3(0, 316, -180), 176, 40)
	_flicken(k, Vector3(276, 300, -180), 124, 54, -5)
	_schrauben(k, -10, 57, -205, 624, 439, 6)


## Der Schrank ist eine hohle, verstreifte Hülle.
## Jeder Schub sitzt zwischen seitlichen Schienen, der offene besitzt einen Boden.
static func _sortierer(k: MeshKit) -> void:
	var lack := Color("315b70")
	var hell := Color("527e8b")
	_fuesse(k, 925, 463, 42)
	_blech(k, EISEN, Vector3(0, 65, 0), Vector3(940, 62, 480), 12)
	_blech(k, lack, Vector3(0, 603, 202), Vector3(898, 1070, 36), 7)
	for s: float in [-1.0, 1.0]:
		_blech(k, lack, Vector3(s * 433, 609, 12), Vector3(42, 1078, 408), 8)
	for y: float in [103.0, 311.0, 519.0, 727.0]:
		_blech(k, EISEN, Vector3(0, y, 11), Vector3(854, 32, 397), 5)
	_blech(k, STAHL, Vector3(-39, 412, 6), Vector3(32, 643, 389), 4)
	# Oberes Bediengehäuse mit zurückgeneigter Front.
	_blech(k, lack, Vector3(0, 942, 48), Vector3(877, 431, 300), 22)
	_blech(k, hell, Vector3(0, 1155, 21), Vector3(904, 50, 397), 12)
	k.push(Vector3(0, 955, -200), Vector3(10, 0, 0))
	_blech(k, hell, Vector3(0, 0, 81), Vector3(842, 378, 85), 11)
	_monitor(k, Vector3.ZERO, 536, 254, EISEN)
	for x: float in [-365.0, 365.0]:
		_lampe(k, Vector3(x, 92, 38.5), GRUEN if x < 0 else AMBER, 13)
		_knopf(k, Vector3(x, 8, 38.5), GELB, 24, x * 0.12)
	k.pop()
	for row: int in range(3):
		for col: int in range(2):
			var x: float = -232 if col == 0 else 194
			var w: float = 359 if col == 0 else 436
			var y: float = 207 + row * 208
			var offen: bool = row == 1 and col == 1
			var z: float = -224 if offen else -181
			# Schubkastenboden und Wangen greifen bis zur hinteren Führung.
			_blech(k, STAHL, Vector3(x, y - 78, (z + 177) * 0.5), Vector3(w - 16, 22, 177 - z), 3)
			for s: float in [-1.0, 1.0]:
				_blech(k, EISEN, Vector3(x + s * (w * 0.5 - 15), y, (z + 180) * 0.5), Vector3(23, 163, 180 - z), 3)
			_blech(k, hell if row != 1 else lack, Vector3(x, y, z + 15), Vector3(w, 180, 30), 7)
			if offen:
				_rahmen(k, Vector3(x, y, z - 3), 329, 138, 23, 23, MESSING, 15)
				_blech(k, lack, Vector3(x, y, z - 8), Vector3(272, 88, 22), 6)
				_blech(k, ALU, Vector3(x, y, z - 17), Vector3(111, 21, 15), 3)
			else:
				_blech(k, EISEN, Vector3(x, y + 24, z - 9), Vector3(144, 32, 30), 5)
				_blech(k, ALU, Vector3(x, y + 18, z - 24), Vector3(162, 20, 23), 4)
				_schild(k, "F-0" + str(row * 2 + col + 1), Vector3(x, y - 37, z), 125, 36, KERAMIK, TINTE)
	_schild(k, "LAGER-0", Vector3(0, 1154, -177.5), 170, 35)


# ---------------------------------------------------------------------------
# Bergungsschiff
# ---------------------------------------------------------------------------

## Zwei Wangen, Rückwand und Querträger bilden das offene Windengestell.
## Die Saiten stecken oben und unten in separaten gemeinsamen Klemmbalken.
static func _dirigent(k: MeshKit) -> void:
	var lack := Color("42665d")
	var rotbraun := Color("89483b")
	_fuesse(k, 990, 552, 53)
	_blech(k, EISEN, Vector3(0, 86, 0), Vector3(1020, 80, 580), 15)
	_blech(k, lack, Vector3(0, 673, 215), Vector3(942, 1130, 43), 9)
	for x: float in [-450.0, 285.0, 451.0]:
		_blech(k, lack, Vector3(x, 692, 34), Vector3(46, 1170, 405), 9)
	for y: float in [151.0, 610.0, 838.0, 1285.0]:
		_blech(k, STAHL, Vector3(0, y, 18), Vector3(925, 49, 405), 7)
	_blech(k, lack, Vector3(-84, 392, -161), Vector3(765, 493, 39), 7)
	_lueftung(k, Vector3(-118, 350, -180.5), 409, 8, 23)
	_flicken(k, Vector3(-369, 521, -180.5), 119, 90, 7)
	_schild(k, "W-14", Vector3(138, 515, -180.5), 156, 51)
	_blech(k, rotbraun, Vector3(-85, 1096, -119), Vector3(763, 466, 115), 18)
	_blech(k, EISEN, Vector3(0, 1336, 9), Vector3(959, 68, 459), 13)
	_monitor(k, Vector3(-88, 1095, -220), 560, 306, Color("33433e"))
	# Das Bedienbord trägt die Hebelböcke direkt.
	_blech(k, lack, Vector3(-87, 690, -194), Vector3(765, 179, 173), 16)
	_blech(k, ALU, Vector3(-87, 779, -187), Vector3(746, 22, 181), 6)
	for i: int in range(7):
		var x: float = -394 + i * 101
		var h: float = 81 + ((i * 43) % 93)
		_blech(k, GUMMI, Vector3(x, 789, -212), Vector3(65, 25, 94), 6)
		_stift(k, STAHL, Vector3(x, 808, -211), Vector3.RIGHT, 19, 69, 10)
		var sommet := Vector3(x + (i % 3 - 1) * 9, 805 + h, -230 - (i % 2) * 20)
		_draht(k, STAHL, PackedVector3Array([Vector3(x, 808, -211), sommet]), 9)
		_stift(k, ROT if i == 3 else GUMMI, sommet, Vector3.RIGHT, 18, 60, 10)
		_lampe(k, Vector3(x, 692, -280.5), ROSA if i == 3 else AMBER, 8)
	# Drei Saiten in der offenen rechten Nische.
	for y: float in [250.0, 1167.0]:
		_blech(k, MESSING, Vector3(369, y, -144), Vector3(174, 53, 77), 6)
	for i: int in range(3):
		var x: float = 318 + 51 * i
		_draht(k, KUPFER, PackedVector3Array([
			Vector3(x, 243, -172), Vector3(x + i * 2, 694, -179),
			Vector3(x, 1175, -172)
		]), 5.5)
		_stift(k, STAHL, Vector3(x, 1168, -186), Vector3.FORWARD, 14, 29, 8)
	_zettel(k, Vector3(367, 1277, -184.5), "ES", -5)
	_schrauben(k, -84, 392, -180.5, 692, 413, 8)


## Die Zeiger sitzen auf Instrumentenscheiben, die beiden Relais auf
## getrennten Lagerböcken der gemeinsamen Trägerplatte.
static func _applaus(k: MeshKit) -> void:
	var lack := Color("884c3f")
	_wanne(k, 880, 640, 184, lack)
	_front(k, 880, 640, 184, lack)
	_monitor(k, Vector3(0, 34, -245), 444, 256, Color("283337"))
	_blech(k, SCHWARZ, Vector3(0, 222, -246), Vector3(570, 29, 128), 6)
	for s: float in [-1.0, 1.0]:
		_blech(k, SCHWARZ, Vector3(s * 273, 146, -241), Vector3(24, 151, 110), 4)
		_skala(k, Vector3(s * 353, 106, -193), 66, -72 if s < 0 else 81, ROSA)
		_lampe(k, Vector3(s * 346, -11, -193), AMBER, 12)
		_knopf(k, Vector3(s * 348, -94, -193), KERAMIK, 27, 34 * s)
	_schild(k, "SAAL-2", Vector3(0, 278, -193), 194, 47)
	# Zwei gegenüberliegende, leicht asymmetrische Relaiszungen.
	_blech(k, EISEN, Vector3(0, -221, -207), Vector3(556, 129, 42), 8)
	for s: float in [-1.0, 1.0]:
		_blech(k, MESSING, Vector3(s * 206, -226, -241), Vector3(68, 90, 60), 8)
		_stift(k, STAHL, Vector3(s * 205, -220, -268), Vector3.UP, 17, 118, 10)
		k.push(Vector3(s * 205, -220, -267), Vector3(0, s * 8, 0))
		_blech(k, KUPFER, Vector3(-s * 83, 0, 0), Vector3(179, 32, 20), 4)
		_blech(k, ALU, Vector3(-s * 158, 0, -5), Vector3(56, 90, 25), 7)
		k.pop()
		_stift(k, KERAMIK, Vector3(s * 237, -221, -274), Vector3.FORWARD, 15, 28, 10)
	_druck(k, "1-2-3", Vector3(0, -286, -193.8), 17)
	_zettel(k, Vector3(-343, -232, -193), "NOCH", -8)
	_flicken(k, Vector3(344, -238, -193), 112, 79, 10)


# ---------------------------------------------------------------------------
# Geologieschiff
# ---------------------------------------------------------------------------

## Die Waage steht auf einem breiten Unterbau mit angeschlossenem Hals.
## Der Teller ist ein gedrehter Hohlkörper auf einem zentralen Laststempel.
static func _schicht(k: MeshKit) -> void:
	var lack := Color("bfbaa1")
	var sockel := Color("536967")
	_fuesse(k, 740, 600, 46)
	_blech(k, sockel, Vector3(0, 86, 0), Vector3(760, 96, 620), 20)
	_blech(k, lack, Vector3(0, 231, 0), Vector3(711, 226, 566), 23)
	_blech(k, EISEN, Vector3(0, 351, -14), Vector3(673, 40, 551), 9)
	# Hinterer Instrumentenhals mit eigener aufgesetzter Kabelschiene.
	_blech(k, sockel, Vector3(0, 711, 205), Vector3(176, 801, 134), 17)
	_blech(k, ALU, Vector3(0, 679, 136), Vector3(103, 634, 26), 5)
	for y: float in [468.0, 727.0, 933.0]:
		_blech(k, EISEN, Vector3(0, y, 132), Vector3(176, 31, 42), 5)
	_blech(k, lack, Vector3(0, 1097, 103), Vector3(575, 426, 221), 26)
	_monitor(k, Vector3(0, 1093, -40), 426, 252, sockel)
	_schild(k, "FUND-L7", Vector3(0, 1281, -7.5), 171, 39)
	_lampe(k, Vector3(-217, 922, -7.5), VIOLETT, 9)
	_lampe(k, Vector3(217, 922, -7.5), GRUEN, 9)
	# Kraftaufnehmer und abgesetzte Tellerkante.
	_stift(k, STAHL, Vector3(0, 405, -72), Vector3.UP, 93, 88, 16)
	_stift(k, MESSING, Vector3(0, 460, -72), Vector3.UP, 60, 57, 14)
	k.mat(ALU, 0.74, 0.32).push(Vector3(0, 486, -72))
	k.lathe(PackedVector2Array([
		Vector2(0, -13), Vector2(134, -13), Vector2(205, 2),
		Vector2(227, 38), Vector2(227, 53), Vector2(214, 53),
		Vector2(196, 19), Vector2(125, 4), Vector2(0, 4)
	]), 24).pop()
	# Schräg durch die Verkleidung tretendes, abgestuftes Sediment.
	k.push(Vector3(-32, 239, -280), Vector3(0, 0, 8))
	for i: int in range(3):
		var c: Color = [Color("71647a"), Color("a397ad"), Color("675973")][i]
		var y: float = i * 17 - 17
		k.mat(c, 0.08, 0.86).push(Vector3(0, y, -i * 4))
		k.extrude(PackedVector2Array([
			Vector2(-290, -9), Vector2(-191, -13), Vector2(-68, -8),
			Vector2(55, -12), Vector2(180, -10), Vector2(304, -5),
			Vector2(296, 10), Vector2(139, 7), Vector2(20, 12),
			Vector2(-105, 8), Vector2(-251, 13)
		]), 29, 1.5).pop()
	k.pop()
	_knopf(k, Vector3(-251, 166, -283), EISEN, 25, -25)
	_knopf(k, Vector3(250, 169, -283), ROT, 24, 53)
	_schild(k, "TARA", Vector3(0, 162, -283), 117, 36, sockel)
	_schrauben(k, 0, 233, -283, 645, 155, 8)
	_zettel(k, Vector3(161, 299, -283), "MORGEN", 3)


## Die Walze sitzt in zwei aus der Wanne ragenden Lagerwangen.
## Das Neigungsmessgerät besitzt einen am Gehäuse befestigten Skalenfortsatz.
static func _bohrkern(k: MeshKit) -> void:
	var lack := Color("596b5f")
	_wanne(k, 720, 940, 208, lack)
	_front(k, 720, 940, 208, lack)
	_monitor(k, Vector3(-76, 174, -270), 384, 262, Color("373f43"))
	_schild(k, "KERN-12", Vector3(-74, 399, -217), 215, 54)
	_lampe(k, Vector3(240, 368, -217), VIOLETT, 13)
	_lampe(k, Vector3(291, 368, -217), AMBER, 13)
	# Offene Trommel mit umlaufenden Schichtringen.
	for y: float in [-37.0, 285.0]:
		_blech(k, STAHL, Vector3(242, y, -263), Vector3(154, 34, 119), 6)
		_stift(k, MESSING, Vector3(242, y, -289), Vector3.UP, 35, 55, 12)
	_stift(k, EISEN, Vector3(242, 123, -289), Vector3.UP, 28, 330, 12)
	k.mat(Color("91839b"), 0.2, 0.72).push(Vector3(242, 124, -289))
	k.lathe(PackedVector2Array([
		Vector2(61, -142), Vector2(61, 142),
		Vector2(24, 142), Vector2(24, -142), Vector2(61, -142)
	]), 16).pop()
	for i: int in range(6):
		var y: float = 10 + i * 44
		k.mat(MESSING if i == 2 else STAHL, 0.58, 0.47)
		k.push(Vector3(242, y, -289))
		k.lathe(PackedVector2Array([
			Vector2(68, -7), Vector2(68, 7), Vector2(55, 7),
			Vector2(55, -7), Vector2(68, -7)
		]), 14).pop()
	# Neigungsskala und der über den Rand hinaus fortgesetzte Maßstab.
	_skala(k, Vector3(-125, -211, -217), 138, -89, VIOLETT)
	_blech(k, KERAMIK, Vector3(95, -205, -230), Vector3(244, 47, 29), 4)
	for i: int in range(9):
		_blech(k, TINTE, Vector3(15 + i * 23, -205, -245), Vector3(5, 15 if i % 2 else 28, 10), 0)
	_schild(k, "90-180", Vector3(125, -263, -217), 147, 38)
	_knopf(k, Vector3(266, -194, -217), GELB, 31, 82)
	_lueftung(k, Vector3(80, -375, -217), 219, 4)
	_flicken(k, Vector3(-233, -397, -217), 135, 62, -5)
	_zettel(k, Vector3(254, -343, -217), "OBEN", 15)


# ---------------------------------------------------------------------------
# Vermessungsboot
# ---------------------------------------------------------------------------

## Das Schalenkreuz läuft auf dem seitlichen Lagerarm.
## Schalen und Windfahne sind geschlossene Körper an durchgehenden Achsen.
static func _wetter(k: MeshKit) -> void:
	var lack := Color("547484")
	# Die asymmetrische Wanne lässt links Platz für den Windmesser.
	k.push(Vector3(52, -45, 0))
	_wanne(k, 686, 670, 184, lack)
	_front(k, 686, 670, 184, lack)
	k.pop()
	_monitor(k, Vector3(38, 19, -245), 370, 238, Color("354852"))
	_schild(k, "ORT-7", Vector3(41, 234, -193), 158, 41)
	_skala(k, Vector3(189, -258, -193), 81, -49, BLAU)
	# Verzweigter Sprung auf der Barometerscheibe.
	_draht(k, Color("394b55"), PackedVector3Array([
		Vector3(137, -223, -219), Vector3(154, -242, -220),
		Vector3(149, -256, -220), Vector3(170, -282, -220)
	]), 2.2, 5)
	_draht(k, Color("394b55"), PackedVector3Array([
		Vector3(154, -242, -220), Vector3(172, -236, -220),
		Vector3(179, -219, -219)
	]), 2, 5)
	_knopf(k, Vector3(-188, -239, -193), KERAMIK, 28, 28)
	_lampe(k, Vector3(-93, -223, -193), BLAU, 11)
	_lampe(k, Vector3(-48, -223, -193), AMBER, 11)
	_schild(k, "WIND", Vector3(-146, -305, -193), 123, 40)
	_zettel(k, Vector3(34, -295, -193), "HILDE", -7)
	# Lagerarm an der linken Gehäusewand.
	_blech(k, EISEN, Vector3(-287, -103, -242), Vector3(121, 55, 123), 7)
	_stift(k, MESSING, Vector3(-320, -93, -263), Vector3.UP, 25, 86, 12)
	_stift(k, ALU, Vector3(-320, 15, -263), Vector3.UP, 10, 205, 10)
	_stift(k, EISEN, Vector3(-320, 107, -263), Vector3.UP, 20, 33, 12)
	for i: int in range(3):
		k.push(Vector3(-320, 107, -263), Vector3(0, i * 120 + 13, 0))
		_stift(k, STAHL, Vector3(32, 0, 0), Vector3.RIGHT, 6, 62, 8)
		k.push(Vector3(55, 0, 0), Vector3(90, 0, 0))
		k.mat(ALU, 0.5, 0.42)
		k.lathe(PackedVector2Array([
			Vector2(0, -21), Vector2(13, -18), Vector2(23, -8),
			Vector2(27, 9), Vector2(27, 16), Vector2(20, 16),
			Vector2(17, -4), Vector2(8, -12), Vector2(0, -13)
		]), 10).pop()
		k.pop()
	# Wetterfahne auf dem Dach.
	_stift(k, STAHL, Vector3(67, 317, -100), Vector3.UP, 10, 84, 10)
	_stift(k, MESSING, Vector3(67, 291, -100), Vector3.UP, 25, 26, 12)
	k.push(Vector3(67, 350, -100))
	k.mat(Color("b9723c"), 0.49, 0.51)
	k.extrude(PackedVector2Array([
		Vector2(-104, -5), Vector2(-81, -26), Vector2(-81, -8),
		Vector2(54, -8), Vector2(83, -26), Vector2(103, -26),
		Vector2(90, 0), Vector2(103, 26), Vector2(83, 26),
		Vector2(54, 8), Vector2(-81, 8), Vector2(-81, 26)
	]), 12, 1).pop()
	_flicken(k, Vector3(313, 137, -193), 99, 117, 4)


## Das Uhrwerk sitzt auf der Frontplatte, die Stifte greifen radial in
## den Walzenkranz und bleiben auch nach einem Schnitt einzeln nachvollziehbar.
static func _sonne(k: MeshKit) -> void:
	var lack := Color("bdb28c")
	_wanne(k, 550, 580, 112, lack)
	_front(k, 550, 580, 112, lack)
	_monitor(k, Vector3(0, 85, -170), 324, 206, Color("716e57"))
	_schild(k, "TAG-11", Vector3(0, 253, -121), 155, 38, EISEN)
	# Mechanischer Tagesring unter dem Bildschirm.
	var mitte := Vector3(-61, -166, -121)
	_stift(k, EISEN, mitte + Vector3(0, 0, -13), Vector3.FORWARD, 94, 37, 20)
	_stift(k, MESSING, mitte + Vector3(0, 0, -37), Vector3.FORWARD, 77, 38, 20)
	_stift(k, KERAMIK, mitte + Vector3(0, 0, -54), Vector3.FORWARD, 55, 20, 16)
	for i: int in range(18):
		var a: float = i * 20.0
		var laenge: float = 23 + ((i * 17) % 29)
		k.push(mitte + Vector3(0, 0, -36), Vector3(0, 0, a))
		_blech(k, GELB if i != 12 else ROT, Vector3(0, 68 + laenge * 0.5, 0), Vector3(12, laenge, 19), 2)
		k.pop()
	k.push(mitte + Vector3(0, 0, -63), Vector3(0, 0, -38))
	k.mat(AMBER, 0.17, 0.34, 0.69)
	k.box(Vector3(7, 64, 10), 1, Vector3(0, 21, -2))
	k.pop()
	_stift(k, EISEN, mitte + Vector3(0, 0, -72), Vector3.FORWARD, 13, 19, 10)
	_druck(k, "11", mitte + Vector3(17, -21, -64.8), 13, TINTE)
	_knopf(k, Vector3(146, -153, -121), Color("9b5836"), 34, -21)
	_lampe(k, Vector3(112, -84, -121), AMBER, 10)
	_lampe(k, Vector3(159, -84, -121), GRUEN, 10)
	_schild(k, "MIN", Vector3(145, -214, -121), 92, 33)
	# Vorstehender, verbogener Aufziehhebel.
	_stift(k, EISEN, Vector3(146, -153, -176), Vector3.FORWARD, 13, 60, 10)
	_draht(k, MESSING, PackedVector3Array([
		Vector3(146, -153, -200), Vector3(173, -163, -204),
		Vector3(201, -171, -199)
	]), 7)
	_stift(k, GUMMI, Vector3(201, -171, -204), Vector3.FORWARD, 12, 32, 10)
	_zettel(k, Vector3(-200, -150, -121), "KRESSE", -8)
	_flicken(k, Vector3(225, 168, -121), 66, 113, -4)


# ---------------------------------------------------------------------------
# Beschädigte Elektrik
# ---------------------------------------------------------------------------

## Die Verteilerwanne ist offen. Isolatoren und Sicherungen sitzen auf
## der Rückplatte, die schräg stehende Tür hängt am rechten Scharnierholm.
static func _sicherung(k: MeshKit) -> void:
	var lack := Color("596e67")
	var brand := Color("332e29")
	_wanne(k, 580, 720, 128, lack)
	# Innere Montageplatte auf Abstandhaltern.
	for x: float in [-208.0, 208.0]:
		for y: float in [-273.0, 273.0]:
			_stift(k, STAHL, Vector3(x, y, -39), Vector3.FORWARD, 19, 46, 10)
	_blech(k, Color("716d5b"), Vector3(0, 0, -60), Vector3(475, 612, 24), 6)
	_schrauben(k, 0, 0, -72, 416, 546, 9)
	# Zwei leitende Schienen hinter den Porzellansockeln.
	for y: float in [-148.0, 147.0]:
		_blech(k, KUPFER, Vector3(-27, y, -81), Vector3(373, 32, 28), 4)
	for i: int in range(4):
		var x: float = -177 + i * 99
		for s: float in [-1.0, 1.0]:
			var y: float = s * 134
			var c: Color = brand if i == 2 else KERAMIK
			_blech(k, c, Vector3(x, y, -107), Vector3(73, 75, 58), 10)
			_stift(k, MESSING, Vector3(x, y, -135), Vector3.FORWARD, 21, 27, 10)
			_stift(k, STAHL, Vector3(x, y, -150), Vector3.FORWARD, 10, 16, 6)
		if i != 2:
			_stift(k, Color("a8b5a2"), Vector3(x, 0, -117), Vector3.UP, 24, 219, 12)
			for y: float in [-87.0, 87.0]:
				_stift(k, KUPFER, Vector3(x, y, -117), Vector3.UP, 29, 35, 12)
		else:
			# Getrennte Enden der herausgebrannten Sicherung.
			_draht(k, KUPFER, PackedVector3Array([
				Vector3(x, -129, -122), Vector3(x - 7, -78, -153),
				Vector3(x + 13, -47, -161), Vector3(x + 4, -28, -171)
			]), 8)
			_draht(k, Color("633f2e"), PackedVector3Array([
				Vector3(x, 126, -121), Vector3(x + 15, 84, -142),
				Vector3(x - 14, 55, -158)
			]), 9)
	_blech(k, brand, Vector3(-17, 232, -84), Vector3(379, 71, 35), 7)
	for i: int in range(5):
		_lampe(k, Vector3(-166 + i * 72, 232, -101.5), AMBER if i == 1 else ROT, 9)
	_schild(k, "HV-4", Vector3(-93, -236, -72), 161, 45, SCHWARZ)
	# Untere herausgerissene Leitung bleibt am Klemmblock hängen.
	_blech(k, EISEN, Vector3(106, -237, -94), Vector3(147, 69, 57), 6)
	for i: int in range(3):
		var x: float = 66 + i * 39
		var c: Color = [Color("ae4937"), Color("486f8e"), Color("c29b47")][i]
		_draht(k, c, PackedVector3Array([
			Vector3(x, -236, -114), Vector3(x, -268, -145),
			Vector3(x + 8, -298, -162), Vector3(x - 3, -319, -181)
		]), 8)
		_draht(k, KUPFER, PackedVector3Array([
			Vector3(x - 3, -315, -178), Vector3(x + 4, -335, -192)
		]), 5)
	# Schmale, nach vorn aufgesprungene Wartungstür.
	_blech(k, EISEN, Vector3(264, 0, -132), Vector3(36, 615, 45), 6)
	for y: float in [-226.0, 219.0]:
		_stift(k, MESSING, Vector3(262, y, -156), Vector3.UP, 18, 85, 12)
	k.push(Vector3(262, -3, -158), Vector3(0, -22, -2))
	_blech(k, lack, Vector3(-93, 0, 0), Vector3(195, 583, 24), 7)
	_rahmen(k, Vector3(-93, 0, -11), 171, 558, 15, 20, STAHL, 14)
	_schild(k, "AUS", Vector3(-93, 182, -12), 105, 43, ROT)
	_lueftung(k, Vector3(-93, -139, -12), 98, 5)
	_stift(k, EISEN, Vector3(-157, 4, -20), Vector3.FORWARD, 16, 25, 10)
	k.pop()


## Die Deckenplatte trägt zwei ungleich lange Aufhängungen.
## Der gekippte Lampenkörper besitzt einen offenen Reflektor, zwei Röhren,
## einen verbogenen Schutzkorb und eine seitlich freigelegte Drossel.
static func _leuchte(k: MeshKit) -> void:
	var lack := Color("697779")
	var emaille := Color("c6cbbb")
	_blech(k, EISEN, Vector3(0, -15, 0), Vector3(980, 30, 390), 8)
	_blech(k, lack, Vector3(0, -36, 0), Vector3(924, 28, 335), 6)
	for x: float in [-425.0, 425.0]:
		for z: float in [-139.0, 139.0]:
			k.mat(STAHL, 0.75, 0.39)
			k.bolt(Vector3(x, -48, z), Vector3.DOWN, 10)
	# Eine Seite ist aus der Halterung gesackt.
	for s: float in [-1.0, 1.0]:
		var x: float = s * 371
		var h: float = 68 if s < 0 else 120
		_blech(k, STAHL, Vector3(x, -40 - h * 0.5, 0), Vector3(48, h, 240), 6)
		_stift(k, EISEN, Vector3(x, -37 - h, 0), Vector3.BACK, 19, 278, 10)
	# Geführte Zuleitung zwischen Montageplatte und abgesacktem Ende.
	_draht(k, Color("9d4c38"), PackedVector3Array([
		Vector3(194, -42, 81), Vector3(207, -82, 99),
		Vector3(244, -106, 104), Vector3(290, -123, 78),
		Vector3(314, -150, 73)
	]), 8)
	_draht(k, Color("b49542"), PackedVector3Array([
		Vector3(147, -42, 79), Vector3(150, -78, 112),
		Vector3(185, -112, 126), Vector3(218, -142, 100)
	]), 7)
	k.push(Vector3(0, -132, 0), Vector3(0, 0, -4))
	# Reflektorrücken und geschlossene Seitenbleche.
	_blech(k, lack, Vector3(0, 13, 0), Vector3(886, 35, 305), 8)
	_blech(k, emaille, Vector3(-62, -5, 0), Vector3(736, 18, 269), 4)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(-37, -27, s * 141), Vector3(-s * 18, 0, 0))
		_blech(k, emaille, Vector3.ZERO, Vector3(796, 80, 17), 3)
		k.pop()
	for x: float in [-404.0, 263.0]:
		_blech(k, EISEN, Vector3(x, -32, 0), Vector3(41, 78, 276), 7)
		for z: float in [-65.0, 65.0]:
			_stift(k, KERAMIK, Vector3(x, -44, z), Vector3.RIGHT, 24, 63, 12)
	# Zwei alte Röhren, nur eine mit schwachem Restlicht.
	for z: float in [-65.0, 65.0]:
		k.mat(Color("d4e4de") if z < 0 else Color("8c9996"), 0.06, 0.29, 0.64 if z < 0 else 0.0)
		k.push_dir(Vector3(-70, -44, z), Vector3.RIGHT)
		k.lathe(PackedVector2Array([
			Vector2(18, -315), Vector2(18, 315), Vector2(12, 315),
			Vector2(12, -315), Vector2(18, -315)
		]), 12).pop()
	# Zwei Bruchstücke des Streuglases mit unregelmäßiger, offener Fuge.
	k.push(Vector3(0, -76, 0), Vector3(90, 0, 0))
	k.mat(Color("a9bdbb"), 0.04, 0.28)
	k.extrude(PackedVector2Array([
		Vector2(-412, -131), Vector2(-84, -131), Vector2(-61, -83),
		Vector2(-112, -29), Vector2(-72, 8), Vector2(-126, 54),
		Vector2(-101, 131), Vector2(-412, 131)
	]), 13, 1.5)
	k.mat(Color("91a6a7"), 0.05, 0.32)
	k.extrude(PackedVector2Array([
		Vector2(-57, -131), Vector2(271, -131), Vector2(271, 131),
		Vector2(-73, 131), Vector2(-98, 59), Vector2(-42, 9),
		Vector2(-83, -30), Vector2(-32, -80)
	]), 13, 1.5)
	k.pop()
	# Schutzkorb mit einer nach außen gebogenen Strebe.
	for z: float in [-142.0, 142.0]:
		_stift(k, STAHL, Vector3(-65, -71, z), Vector3.RIGHT, 8, 744, 8)
	for i: int in range(6):
		var x: float = -373 + i * 119
		var knick: float = 21 if i == 3 else 0
		_draht(k, STAHL, PackedVector3Array([
			Vector3(x, -67, -141), Vector3(x, -89, -125),
			Vector3(x + knick, -94 - knick, -26),
			Vector3(x + knick * 0.6, -93 - knick * 0.5, 79),
			Vector3(x, -84, 128), Vector3(x, -67, 141)
		]), 6, 7)
	# Drosselkern mit einzeln sichtbaren Kupferwicklungen.
	_blech(k, EISEN, Vector3(361, -28, 0), Vector3(116, 65, 201), 7)
	_stift(k, Color("45413b"), Vector3(362, -54, 0), Vector3.BACK, 32, 174, 12)
	for i: int in range(7):
		k.mat(KUPFER, 0.74, 0.38)
		k.push(Vector3(362, -54, -66 + i * 22), Vector3(90, 0, 0))
		k.torus(33, 6, 12, 6).pop()
	_blech(k, MESSING, Vector3(414, -33, -95), Vector3(33, 49, 39), 4)
	k.push(Vector3(364, -22, -153), Vector3(0, 0, 0))
	_schild(k, "L-24", Vector3.ZERO, 111, 33, EISEN)
	k.pop()
	k.pop()

extends RefCounted

## Frachtschiff-Innenausbau. Alle Konstruktionsmasse in Millimetern.
## Die fertigen Baugruppen werden auf ihr exaktes Einbaumass gebracht.

const CREME := Color("c9c4a8")
const HELL := Color("ded8bc")
const GRUEN := Color("536b5d")
const DUNKELGRUEN := Color("354d43")
const STAHL := Color("777e79")
const EISEN := Color("414a49")
const ALU := Color("a4a69a")
const GUMMI := Color("202625")
const SCHWARZ := Color("121a19")
const OCKER := Color("c18b35")
const GELB := Color("e2ad42")
const ROT := Color("ad3e2d")
const LEDER := Color("634b39")
const LEDER_DUNKEL := Color("45362d")
const BAND := Color("929789")
const STOFF := Color("798273")
const GLAS := Color("194937")
const PHOSPHOR := Color("79dc91")


static func ids() -> PackedStringArray:
	return [
		"s_pilotensitz", "s_steuerpult", "s_ueberkopf",
		"s_seitenpult", "s_armsteuerung", "s_staunetz",
		"s_notkoje", "s_bordlampe", "s_schalttafel",
		"s_schottrahmen"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ONE
	match id:
		"s_pilotensitz":
			_pilotensitz(k)
			mass = Vector3(0.75, 1.3, 0.85)
		"s_steuerpult":
			_steuerpult(k)
			mass = Vector3(1.7, 0.95, 0.6)
		"s_ueberkopf":
			_ueberkopf(k)
			mass = Vector3(1.3, 0.24, 0.6)
		"s_seitenpult":
			_seitenpult(k)
			mass = Vector3(0.45, 0.9, 1.2)
		"s_armsteuerung":
			_armsteuerung(k)
			mass = Vector3(0.65, 1.2, 0.5)
		"s_staunetz":
			_staunetz(k)
			mass = Vector3(1.2, 0.9, 0.26)
		"s_notkoje":
			_notkoje(k)
			mass = Vector3(1.9, 0.42, 0.7)
		"s_bordlampe":
			_bordlampe(k)
			mass = Vector3(0.3, 0.2, 0.3)
		"s_schalttafel":
			_schalttafel(k)
			mass = Vector3(0.7, 1.0, 0.22)
		"s_schottrahmen":
			_schottrahmen(k)
			mass = Vector3(1.7, 2.1, 0.3)
		_:
			return k
	var fertig := MeshKit.new()
	var faktor := mass / k.aabb().size
	fertig.add_kit(k, Transform3D(Basis.from_scale(faktor), Vector3.ZERO))
	return fertig.recenter()


# Gemeinsame Beschlaege und Bedienelemente

static func _kasten(k: MeshKit, farbe: Color, p: Vector3, groesse: Vector3, fase: float = 4.0, metall: float = 0.32) -> void:
	k.mat(farbe, metall, 0.64).box(groesse, fase, p)


static func _zylinder(k: MeshKit, farbe: Color, p: Vector3, achse: Vector3, r: float, h: float, n: int = 12, fase: float = 1.5, metall: float = 0.5) -> void:
	k.mat(farbe, metall, 0.52).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _rohr(k: MeshKit, farbe: Color, punkte: PackedVector3Array, r: float, n: int = 6, metall: float = 0.4) -> void:
	k.mat(farbe, metall, 0.64).tube(punkte, r, n)


static func _schraube(k: MeshKit, p: Vector3, richtung: Vector3, r: float = 6.0) -> void:
	k.mat(ALU, 0.75, 0.45).push_dir(p + richtung.normalized() * 1.5, richtung).cyl(r, 6, 6, 0.0).pop()


static func _platte(k: MeshKit, farbe: Color, p: Vector3, w: float, h: float, d: float, radius: float, fase: float = 2.0) -> void:
	k.mat(farbe, 0.32, 0.62).push(p).extrude(MeshKit.round_rect(w, h, radius, 2), d, fase).pop()


static func _rahmen(k: MeshKit, farbe: Color, p: Vector3, w: float, h: float, rand: float, d: float, radius: float) -> void:
	k.mat(farbe, 0.43, 0.57).push(p).frame(
		MeshKit.round_rect(w, h, radius, 2),
		MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, maxf(radius - rand, 2.0), 2),
		d
	).pop()


static func _steg(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, breite: float, tiefe: float, fase: float = 1.0) -> void:
	var v := b - a
	k.mat(farbe, 0.32, 0.61).push_dir((a + b) * 0.5, v).box(Vector3(breite, v.length() + 2.0, tiefe), fase).pop()


static func _griff(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, versatz: Vector3, r: float) -> void:
	var d := (b - a).normalized()
	var p := PackedVector3Array([
		a, a + versatz * 0.73, a + versatz + d * r * 1.8,
		b + versatz - d * r * 1.8, b + versatz * 0.73, b
	])
	_rohr(k, farbe, p, r, 8, 0.55)


## Lokale Bedienrichtung +Y.
static func _kipper(k: MeshKit, p: Vector3, winkel: float, farbe: Color = CREME) -> void:
	k.push(p)
	_zylinder(k, EISEN, Vector3(0, 3, 0), Vector3.UP, 13, 9, 8, 0.0)
	_zylinder(k, ALU, Vector3(0, 8, 0), Vector3.UP, 9, 7, 6, 0.0)
	k.push(Vector3(0, 9, 0), Vector3(winkel, 0, 0))
	_zylinder(k, STAHL, Vector3(0, 12, 0), Vector3.UP, 3.8, 28, 6, 0.0)
	_zylinder(k, farbe, Vector3(0, 26, 0), Vector3.UP, 6.2, 15, 8, 1.0, 0.12)
	k.pop()
	k.pop()


static func _regler(k: MeshKit, p: Vector3, r: float, winkel: float) -> void:
	k.push(p, Vector3(0, winkel, 0))
	_zylinder(k, ALU, Vector3(0, 2, 0), Vector3.UP, r + 5.0, 7, 12, 0.0)
	k.mat(GUMMI, 0.05, 0.76).lathe(PackedVector2Array([
		Vector2(0, 4), Vector2(r, 4), Vector2(r, 10),
		Vector2(r * 0.86, 13), Vector2(r * 0.86, 30),
		Vector2(r * 0.73, 34), Vector2(0, 34)
	]), 12)
	_kasten(k, CREME, Vector3(0, 34, -r * 0.43), Vector3(4, 4, r * 0.65), 0.7, 0.05)
	for i: int in range(6):
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		_kasten(k, EISEN, Vector3(0, 21, r * 0.84), Vector3(4, 17, 4), 0.0)
		k.pop()
	k.pop()


static func _lampe(k: MeshKit, p: Vector3, farbe: Color, r: float, staerke: float) -> void:
	k.push(p)
	_zylinder(k, EISEN, Vector3(0, 3, 0), Vector3.UP, r + 5.0, 10, 12, 1.0)
	_zylinder(k, ALU, Vector3(0, 8, 0), Vector3.UP, r + 2.0, 6, 12, 0.0)
	k.mat(farbe, 0.05, 0.24, staerke).push(Vector3(0, 10, 0)).ellipsoid(Vector3(r, r * 0.8, r), 12, 5).pop()
	k.pop()


## Lokale Bedienrichtung +Z, Zeiger und Teilstriche sind massive Einlagen.
static func _instrument(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p)
	_zylinder(k, GUMMI, Vector3(0, 0, 7), Vector3.BACK, 65, 22, 16, 3.0)
	_zylinder(k, CREME, Vector3(0, 0, 18), Vector3.BACK, 54, 7, 16, 1.0)
	k.mat(STAHL, 0.68, 0.39).push_dir(Vector3(0, 0, 23), Vector3.BACK).torus(56, 4, 16, 5).pop()
	for i: int in range(11):
		k.push(Vector3.ZERO, Vector3(0, 0, -125.0 + i * 25.0))
		var farbe := ROT if i >= 9 else EISEN
		_kasten(k, farbe, Vector3(0, 42, 22), Vector3(3.5, 11 if i % 2 == 0 else 7, 4), 0.0)
		k.pop()
	k.push(Vector3.ZERO, Vector3(0, 0, winkel))
	_kasten(k, ROT, Vector3(0, 14, 25), Vector3(5, 56, 6), 0.8)
	k.pop()
	_zylinder(k, EISEN, Vector3(0, 0, 26), Vector3.BACK, 8, 12, 8, 1.0)
	k.pop()


## Roehrenbildschirm mit gestuftem Gehaeuse und gewoelbtem Glas.
static func _bildschirm(k: MeshKit, p: Vector3, variante: int) -> void:
	k.push(p)
	_platte(k, GRUEN, Vector3(0, 0, 6), 364, 262, 50, 29, 6)
	_rahmen(k, GUMMI, Vector3(0, 8, 35), 332, 218, 24, 37, 32)
	_platte(k, SCHWARZ, Vector3(0, 8, 35), 293, 180, 22, 29, 3)
	k.mat(GLAS, 0.1, 0.22, 0.38).push(Vector3(0, 8, 44)).extrude(MeshKit.round_rect(276, 164, 29, 3), 15, 5).pop()
	_kasten(k, EISEN, Vector3(0, 128, 45), Vector3(343, 13, 60), 4)
	k.mat(PHOSPHOR, 0.0, 0.38, 0.78)
	if variante == 0:
		k.box(Vector3(207, 3, 6), 0.0, Vector3(0, 8, 52))
		k.box(Vector3(3, 116, 5), 0.0, Vector3(0, 8, 53))
		for s: float in [-1, 1]:
			k.box(Vector3(28, 4, 6), 0.0, Vector3(s * 44, 26, 52))
			k.box(Vector3(4, 18, 6), 0.0, Vector3(s * 58, 18, 52))
			k.box(Vector3(28, 4, 6), 0.0, Vector3(s * 44, -10, 52))
	else:
		k.tube(PackedVector3Array([
			Vector3(-109, 0, 52), Vector3(-79, 0, 52),
			Vector3(-65, 24, 52), Vector3(-48, -24, 52),
			Vector3(-30, 42, 52), Vector3(-12, -9, 52),
			Vector3(13, 8, 52), Vector3(42, 8, 52),
			Vector3(58, 31, 52), Vector3(72, 0, 52),
			Vector3(107, 0, 52)
		]), 3.0, 5)
		for i: int in range(5):
			k.box(Vector3(16, 4, 5), 0.0, Vector3(-89 + i * 27, -42, 52))
	for x: float in [-149, 149]:
		_schraube(k, Vector3(x, -110, 30), Vector3.BACK, 5)
	_zylinder(k, GUMMI, Vector3(112, -108, 36), Vector3.BACK, 10, 15, 8, 1)
	k.pop()


## Faltenbalg, gekroepfter Schaft, Handballenauflage und Daumentaste.
static func _steuerknueppel(k: MeshKit, p: Vector3, gross: bool, seite: float) -> void:
	var f := 1.0 if gross else 0.66
	k.push(p, Vector3.ZERO, Vector3.ONE * f)
	_zylinder(k, EISEN, Vector3(0, 5, 0), Vector3.UP, 57, 16, 14, 3)
	k.mat(GUMMI, 0.04, 0.79).lathe(PackedVector2Array([
		Vector2(0, 10), Vector2(50, 10), Vector2(51, 17),
		Vector2(36, 24), Vector2(43, 31), Vector2(29, 39),
		Vector2(34, 46), Vector2(20, 54), Vector2(23, 60),
		Vector2(12, 67), Vector2(0, 67)
	]), 12)
	k.push(Vector3(0, 53, 0), Vector3(-9, 0, -seite * 5.0))
	_zylinder(k, ALU, Vector3(0, 28, 0), Vector3.UP, 11, 65, 10, 2)
	k.mat(GUMMI, 0.04, 0.72).lathe(PackedVector2Array([
		Vector2(0, 45), Vector2(29, 45), Vector2(34, 52),
		Vector2(30, 60), Vector2(22, 67), Vector2(20, 103),
		Vector2(25, 133), Vector2(29, 142), Vector2(28, 157),
		Vector2(20, 165), Vector2(0, 165)
	]), 12)
	_kasten(k, EISEN, Vector3(-seite * 12, 148, -5), Vector3(47, 34, 47), 11)
	_zylinder(k, ROT if seite > 0 else OCKER, Vector3(-seite * 19, 165, -6), Vector3.UP, 11, 10, 10, 2, 0.12)
	_kasten(k, OCKER, Vector3(0, 129, -25), Vector3(22, 27, 12), 4)
	k.pop()
	k.pop()


# Fahrersitz

static func _pilotensitz(k: MeshKit) -> void:
	_platte_boden(k, GRUEN, Vector3(0, 18, 26), 480, 470, 36, 48)
	_zylinder(k, EISEN, Vector3(0, 53, 26), Vector3.UP, 156, 52, 16, 5)
	_zylinder(k, STAHL, Vector3(0, 194, 26), Vector3.UP, 74, 265, 16, 4)
	_zylinder(k, GUMMI, Vector3(0, 113, 26), Vector3.UP, 94, 95, 16, 5)
	var feder := PackedVector3Array()
	for i: int in range(81):
		var a := TAU * float(i) / 16.0
		feder.push_back(Vector3(109 * cos(a), 79 + i * 2.75, 26 + 109 * sin(a)))
	_rohr(k, OCKER, feder, 12, 7, 0.57)
	_zylinder(k, EISEN, Vector3(0, 312, 26), Vector3.UP, 148, 32, 16, 4)
	_kasten(k, STAHL, Vector3(0, 332, 26), Vector3(346, 24, 76), 3)
	for x: float in [-188, 188]:
		for z: float in [-152, 204]:
			_schraube(k, Vector3(x, 36, z), Vector3.UP, 13)
		_kasten(k, STAHL, Vector3(x, 352, 8), Vector3(47, 61, 514), 8)
		_kasten(k, GUMMI, Vector3(x, 359, -9), Vector3(51, 21, 457), 4)
	_kasten(k, DUNKELGRUEN, Vector3(0, 398, 10), Vector3(556, 69, 590), 22)
	_kasten(k, LEDER_DUNKEL, Vector3(0, 459, -20), Vector3(536, 109, 557), 43, 0.03)
	for i: int in range(4):
		_kasten(k, LEDER, Vector3(0, 508, -219 + i * 124), Vector3(419, 58, 135), 24, 0.02)
	for s: float in [-1, 1]:
		_kasten(k, LEDER_DUNKEL, Vector3(s * 234, 509, -13), Vector3(86, 107, 529), 34, 0.03)
		_kasten(k, GRUEN, Vector3(s * 275, 548, 152), Vector3(39, 298, 112), 12)
		_zylinder(k, STAHL, Vector3(s * 294, 493, 154), Vector3.RIGHT, 48, 32, 12, 4)
		_zylinder(k, EISEN, Vector3(s * 313, 493, 154), Vector3.RIGHT, 20, 13, 8, 1)
		_kasten(k, EISEN, Vector3(s * 309, 678, -66), Vector3(104, 60, 491), 17)
		_kasten(k, GUMMI, Vector3(s * 309, 714, 0), Vector3(112, 52, 321), 20, 0.03)
		_kasten(k, GRUEN, Vector3(s * 309, 707, -245), Vector3(132, 66, 161), 16)
		_steuerknueppel(k, Vector3(s * 309, 739, -251), false, s)
		_rohr(k, GUMMI, PackedVector3Array([
			Vector3(s * 292, 660, -212), Vector3(s * 287, 621, -165),
			Vector3(s * 286, 592, -23), Vector3(s * 278, 540, 75),
			Vector3(s * 255, 430, 107)
		]), 10, 7, 0.04)
	k.push(Vector3(0, 477, 201), Vector3(11, 0, 0))
	_platte(k, DUNKELGRUEN, Vector3(0, 298, 49), 529, 665, 99, 69, 12)
	_platte(k, LEDER_DUNKEL, Vector3(0, 303, -7), 502, 630, 114, 75, 19)
	for i: int in range(5):
		_kasten(k, LEDER, Vector3(0, 89 + i * 104, -61), Vector3(369, 110, 65), 29, 0.02)
	for s: float in [-1, 1]:
		_kasten(k, LEDER_DUNKEL, Vector3(s * 206, 300, -56), Vector3(92, 566, 111), 38, 0.03)
		_kasten(k, GRUEN, Vector3(s * 158, 300, 103), Vector3(46, 534, 37), 9)
		for y: float in [69, 525]:
			_schraube(k, Vector3(s * 158, y, 122), Vector3.BACK, 10)
		_zylinder(k, ALU, Vector3(s * 103, 649, 20), Vector3.UP, 15, 195, 10, 2)
	_kasten(k, LEDER_DUNKEL, Vector3(0, 727, 1), Vector3(377, 174, 166), 49, 0.03)
	_kasten(k, LEDER, Vector3(0, 730, -67), Vector3(320, 138, 64), 29, 0.02)
	_rohr(k, SCHWARZ, PackedVector3Array([
		Vector3(-136, 499, -94), Vector3(-101, 479, -94),
		Vector3(-111, 461, -94), Vector3(-72, 445, -94),
		Vector3(-89, 428, -94)
	]), 4, 5, 0.0)
	k.push(Vector3(-97, 470, -96), Vector3(0, 0, -17))
	_kasten(k, BAND, Vector3.ZERO, Vector3(143, 39, 9), 2, 0.15)
	k.pop()
	k.push(Vector3(116, 300, -95), Vector3(0, 0, 12))
	_kasten(k, Color("8c7657"), Vector3.ZERO, Vector3(105, 139, 10), 4, 0.02)
	for s: float in [-1, 1]:
		for j: int in range(5):
			_kasten(k, CREME, Vector3(s * 44, -49 + j * 24, -5), Vector3(5, 11, 4), 0.0, 0.0)
	k.pop()
	k.pop()
	k.push(Vector3(-81, 538, -154), Vector3(0, -13, 0))
	_kasten(k, BAND, Vector3.ZERO, Vector3(64, 10, 205), 3, 0.13)
	k.pop()
	_rohr(k, OCKER, PackedVector3Array([
		Vector3(-203, 361, -170), Vector3(-239, 342, -207),
		Vector3(-251, 339, -302), Vector3(-211, 340, -334)
	]), 9, 7)
	_kasten(k, GUMMI, Vector3(-202, 340, -334), Vector3(74, 29, 33), 10, 0.04)


static func _platte_boden(k: MeshKit, farbe: Color, p: Vector3, w: float, tiefe: float, h: float, r: float) -> void:
	k.push(p, Vector3(90, 0, 0))
	_platte(k, farbe, Vector3.ZERO, w, tiefe, h, r, minf(5.0, h * 0.25))
	k.pop()


# Frontpult, Bedienseite +Z

static func _steuerpult(k: MeshKit) -> void:
	_kasten(k, EISEN, Vector3(0, 36, -56), Vector3(1540, 72, 414), 15)
	_kasten(k, GRUEN, Vector3(0, 300, -126), Vector3(1460, 506, 248), 23)
	_kasten(k, DUNKELGRUEN, Vector3(0, 311, -252), Vector3(1357, 426, 29), 8)
	for x: float in [-532, 0, 532]:
		_kasten(k, GRUEN, Vector3(x, 318, -269), Vector3(362, 354, 20), 8)
		for y: float in [179, 455]:
			_schraube(k, Vector3(x - 142, y, -279), Vector3.FORWARD, 8)
			_schraube(k, Vector3(x + 142, y, -279), Vector3.FORWARD, 8)
	for s: float in [-1, 1]:
		_kasten(k, CREME, Vector3(s * 721, 302, -26), Vector3(173, 531, 390), 23)
		_kasten(k, DUNKELGRUEN, Vector3(s * 721, 296, 167), Vector3(134, 405, 20), 7)
		for j: int in range(5):
			_kasten(k, GUMMI, Vector3(s * 721, 215 + j * 31, 179), Vector3(98, 12, 10), 2)
		_griff(k, STAHL, Vector3(s * 770, 402, 171), Vector3(s * 670, 402, 171), Vector3(0, 0, 36), 8)
	_kasten(k, CREME, Vector3(0, 562, -10), Vector3(1700, 141, 556), 24)
	_kasten(k, GUMMI, Vector3(0, 550, 265), Vector3(1642, 63, 43), 15, 0.05)
	_kasten(k, DUNKELGRUEN, Vector3(0, 625, -135), Vector3(1630, 167, 280), 20)
	k.push(Vector3(0, 739, -68), Vector3(-27, 0, 0))
	_platte(k, CREME, Vector3.ZERO, 1670, 376, 103, 38, 10)
	_platte(k, EISEN, Vector3(0, 0, 52), 1594, 329, 15, 21, 3)
	_bildschirm(k, Vector3(-558, 5, 62), 0)
	_bildschirm(k, Vector3(-158, 5, 62), 1)
	_platte(k, GRUEN, Vector3(397, 12, 63), 688, 286, 22, 16, 3)
	for j: int in range(3):
		_instrument(k, Vector3(202 + j * 177, 52, 75), -54 + j * 53)
	for j: int in range(7):
		_kasten(k, OCKER if j == 5 else CREME, Vector3(151 + j * 77, -78, 76), Vector3(48, 19, 8), 2)
	for x: float in [-785, 785]:
		for y: float in [-143, 143]:
			_schraube(k, Vector3(x, y, 60), Vector3.BACK, 8)
	k.pop()
	k.push(Vector3(0, 640, 165), Vector3(8, 0, 0))
	_kasten(k, GRUEN, Vector3.ZERO, Vector3(1573, 32, 204), 9)
	for reihe: int in range(2):
		for j: int in range(7):
			var x := -690.0 + j * 87.0
			var z := -39.0 + reihe * 85.0
			_kasten(k, GUMMI, Vector3(x, 17, z), Vector3(58, 5, 55), 2)
			_kipper(k, Vector3(x, 20, z), 28.0 if (j + reihe) % 3 == 0 else -25.0, ROT if j == 0 else CREME)
	for j: int in range(4):
		_kasten(k, OCKER if j == 2 else CREME, Vector3(1 + j * 72, 21, 0), Vector3(52, 17, 67), 6)
	for s: float in [-1, 1]:
		var x := 492.0 + s * 84.0
		_kasten(k, EISEN, Vector3(x, 27, 0), Vector3(135, 32, 168), 10)
		_kasten(k, SCHWARZ, Vector3(x, 44, 0), Vector3(29, 8, 136), 3)
		k.push(Vector3(x, 39, 0), Vector3(17.0 + s * 11.0, 0, 0))
		_kasten(k, ALU, Vector3(0, 61, 0), Vector3(21, 132, 15), 4)
		_zylinder(k, OCKER, Vector3(0, 126, 0), Vector3.RIGHT, 26, 127, 12, 4)
		_zylinder(k, GUMMI, Vector3(0, 126, 0), Vector3.RIGHT, 27, 86, 12, 3, 0.04)
		k.pop()
		for j: int in range(5):
			_kasten(k, CREME, Vector3(x + 39, 44, -54 + j * 27), Vector3(21, 5, 4), 0.0)
	k.pop()


# Deckenkonsole

static func _ueberkopf(k: MeshKit) -> void:
	_kasten(k, EISEN, Vector3(0, 105, 0), Vector3(1246, 30, 558), 8)
	_kasten(k, CREME, Vector3(0, 65, -12), Vector3(1300, 86, 576), 20)
	for x: float in [-542, 542]:
		_kasten(k, GRUEN, Vector3(x, 109, 0), Vector3(74, 22, 600), 6)
		for z: float in [-235, 235]:
			_schraube(k, Vector3(x, 120, z), Vector3.UP, 10)
	# Die lokale Y-Achse weist nach unten und zum Fahrer.
	k.push(Vector3(0, 7, 0), Vector3(168, 0, 0))
	_kasten(k, DUNKELGRUEN, Vector3(0, -14, 0), Vector3(1250, 109, 502), 16)
	_kasten(k, EISEN, Vector3(0, 38, 0), Vector3(1210, 22, 458), 7)
	for gruppe: int in range(3):
		var x := -394.0 + gruppe * 394.0
		_kasten(k, GRUEN if gruppe != 1 else CREME, Vector3(x, 51, 29), Vector3(367, 17, 274), 6)
		for s: float in [-1, 1]:
			for z: float in [-78, 135]:
				_schraube(k, Vector3(x + s * 157, 60, z), Vector3.UP, 6)
		for j: int in range(4):
			var sx := x - 123.0 + j * 82.0
			_kasten(k, GUMMI, Vector3(sx, 61, 31), Vector3(55, 7, 140), 3)
			_kipper(k, Vector3(sx, 66, 33), 27.0 if (j + gruppe) % 3 != 0 else -29.0, ROT if gruppe == 2 and j == 3 else CREME)
			_kasten(k, GELB if j == 0 else ALU, Vector3(sx, 65, -25), Vector3(27, 5, 10), 1)
			_kasten(k, EISEN, Vector3(sx, 65, 82), Vector3(26, 5, 8), 1)
		for j: int in range(5):
			var bx := x - 164.0 + j * 82.0
			var schief := 12.0 if gruppe == 0 and j == 1 else 0.0
			_rohr(k, OCKER if gruppe == 2 else STAHL, PackedVector3Array([
				Vector3(bx, 56, -28), Vector3(bx, 99, -28),
				Vector3(bx + schief, 112, -14), Vector3(bx + schief, 112, 78),
				Vector3(bx, 99, 92), Vector3(bx, 56, 92)
			]), 6.0, 7, 0.63)
	_kasten(k, GUMMI, Vector3(0, 51, -163), Vector3(797, 17, 97), 8)
	for j: int in range(4):
		var x := -282.0 + j * 188.0
		_kasten(k, STAHL, Vector3(x, 61, -163), Vector3(152, 12, 74), 6)
		_lampe(k, Vector3(x, 68, -163), ROT if j < 2 else GELB, 25, 0.93 if j == 1 or j == 3 else 0.19)
	for s: float in [-1, 1]:
		for j: int in range(4):
			_kasten(k, SCHWARZ, Vector3(s * 494, 51, -192 + j * 20), Vector3(120, 10, 9), 2)
	k.pop()
	for s: float in [-1, 1]:
		_kasten(k, OCKER, Vector3(s * 637, 50, 146), Vector3(26, 75, 176), 7)
		_schraube(k, Vector3(s * 650, 55, 107), Vector3(s, 0, 0), 8)
		_schraube(k, Vector3(s * 650, 55, 191), Vector3(s, 0, 0), 8)


# Seitenkonsole

static func _seitenpult(k: MeshKit) -> void:
	_kasten(k, DUNKELGRUEN, Vector3(185, 423, 0), Vector3(60, 846, 1200), 12)
	_kasten(k, EISEN, Vector3(10, 44, 0), Vector3(371, 88, 1100), 15)
	_kasten(k, GRUEN, Vector3(24, 360, 0), Vector3(365, 622, 1110), 24)
	_kasten(k, CREME, Vector3(-158, 359, 0), Vector3(34, 562, 1066), 11)
	for j: int in range(3):
		var z := -348.0 + j * 348.0
		_kasten(k, EISEN, Vector3(-177, 360, z), Vector3(14, 495, 322), 5)
		_kasten(k, GRUEN if j == 1 else CREME, Vector3(-187, 360, z), Vector3(19, 474, 304), 8)
		_griff(k, STAHL, Vector3(-195, 505, z - 58), Vector3(-195, 505, z + 58), Vector3(-36, 0, 0), 8)
		for y: float in [158, 558]:
			_schraube(k, Vector3(-197, y, z - 124), Vector3.LEFT, 6)
			_schraube(k, Vector3(-197, y, z + 124), Vector3.LEFT, 6)
		if j == 0:
			for i: int in range(5):
				_kasten(k, EISEN, Vector3(-199, 215 + i * 28, z), Vector3(12, 11, 221), 3)
	for z: float in [-520, 520]:
		_kasten(k, STAHL, Vector3(216, 418, z), Vector3(18, 735, 73), 5)
		for y: float in [112, 717]:
			_schraube(k, Vector3(225, y, z), Vector3.RIGHT, 12)
	k.push(Vector3(-6, 682, 0), Vector3(0, 0, 12))
	_kasten(k, CREME, Vector3.ZERO, Vector3(411, 100, 1170), 18)
	_kasten(k, GUMMI, Vector3(-191, 47, 0), Vector3(35, 29, 1106), 9, 0.05)
	_kasten(k, DUNKELGRUEN, Vector3(0, 50, -365), Vector3(339, 17, 385), 7)
	for j: int in range(3):
		for i: int in range(2):
			var x := -70.0 + i * 141.0
			var z := -482.0 + j * 112.0
			_regler(k, Vector3(x, 60, z), 25.0 if j < 2 else 32.0, j * 53.0 - i * 71.0)
			for t: int in range(3):
				k.push(Vector3(x, 61, z), Vector3(0, -60 + t * 60, 0))
				_kasten(k, OCKER if t == 2 else CREME, Vector3(0, 0, -42), Vector3(5, 5, 11), 0.0)
				k.pop()
	# Klemmbrett mit zwei versetzten Blaettern und Federklammer.
	k.push(Vector3(-6, 58, 60), Vector3(0, -5, 0))
	_kasten(k, Color("8e6942"), Vector3.ZERO, Vector3(290, 19, 373), 8, 0.03)
	_kasten(k, Color("bdb89a"), Vector3(4, 10, 5), Vector3(254, 7, 333), 2, 0.0)
	k.push(Vector3(-2, 15, 3), Vector3(0, 3, 0))
	_kasten(k, HELL, Vector3.ZERO, Vector3(245, 6, 325), 2, 0.0)
	k.pop()
	_kasten(k, STAHL, Vector3(0, 24, -148), Vector3(122, 18, 48), 5)
	_zylinder(k, ALU, Vector3(0, 35, -164), Vector3.RIGHT, 9, 136, 10, 1)
	_griff(k, EISEN, Vector3(-43, 28, -146), Vector3(43, 28, -146), Vector3(0, 25, 19), 4)
	_kasten(k, OCKER, Vector3(119, 22, 42), Vector3(11, 13, 142), 4, 0.1)
	k.pop()
	k.pop()
	# Die Flasche sitzt senkrecht in einer angeschraubten Bodenschale.
	_kasten(k, GRUEN, Vector3(14, 738, 421), Vector3(286, 44, 278), 13)
	_zylinder(k, EISEN, Vector3(6, 761, 419), Vector3.UP, 100, 27, 16, 4)
	k.push(Vector3(6, 762, 419))
	k.mat(Color("9a5537"), 0.35, 0.58).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(67, 0), Vector2(74, 8),
		Vector2(74, 124), Vector2(70, 140), Vector2(53, 153),
		Vector2(48, 166), Vector2(0, 166)
	]), 16)
	_zylinder(k, ALU, Vector3(0, 18, 0), Vector3.UP, 76, 19, 16, 2)
	_zylinder(k, ALU, Vector3(0, 140, 0), Vector3.UP, 71, 16, 16, 2)
	_zylinder(k, GUMMI, Vector3(0, 174, 0), Vector3.UP, 55, 43, 16, 5, 0.05)
	_zylinder(k, CREME, Vector3(0, 192, 0), Vector3.UP, 48, 13, 16, 2)
	_griff(k, GUMMI, Vector3(-62, 42, 0), Vector3(-62, 129, 0), Vector3(-51, 0, 0), 10)
	k.mat(STAHL, 0.7, 0.54).push(Vector3(0, 74, 0)).torus(79, 8, 16, 6).pop()
	_kasten(k, STAHL, Vector3(84, 40, 0), Vector3(18, 86, 42), 4)
	k.pop()


# Greifarm-Bedienstand

static func _armsteuerung(k: MeshKit) -> void:
	_platte_boden(k, EISEN, Vector3(0, 20, 0), 554, 452, 40, 49)
	_platte_boden(k, GRUEN, Vector3(0, 61, 17), 435, 351, 66, 41)
	for x: float in [-225, 225]:
		for z: float in [-170, 170]:
			_schraube(k, Vector3(x, 40, z), Vector3.UP, 13)
	_platte(k, GRUEN, Vector3(0, 392, 51), 336, 659, 264, 44, 14)
	_kasten(k, EISEN, Vector3(0, 385, -84), Vector3(273, 514, 22), 9)
	_kasten(k, DUNKELGRUEN, Vector3(0, 385, -98), Vector3(245, 488, 18), 6)
	for x: float in [-101, 101]:
		for y: float in [166, 604]:
			_schraube(k, Vector3(x, y, -107), Vector3.FORWARD, 7)
	for j: int in range(6):
		_kasten(k, GUMMI, Vector3(0, 211 + j * 31, -109), Vector3(174, 13, 12), 3)
	_kasten(k, CREME, Vector3(0, 494, -110), Vector3(218, 104, 13), 5)
	k.push(Vector3(0, 493, -118), Vector3(0, 180, 0))
	_arm_schrift(k)
	k.pop()
	for s: float in [-1, 1]:
		_kasten(k, STAHL, Vector3(s * 151, 386, 175), Vector3(35, 536, 33), 7)
		_rohr(k, GUMMI, PackedVector3Array([
			Vector3(s * 96, 164, 179), Vector3(s * 110, 243, 210),
			Vector3(s * 104, 514, 208), Vector3(s * 158, 633, 188),
			Vector3(s * 210, 698, 119)
		]), 13, 8, 0.05)
	_kasten(k, DUNKELGRUEN, Vector3(0, 701, 5), Vector3(555, 140, 397), 25)
	_kasten(k, CREME, Vector3(0, 782, -12), Vector3(650, 80, 460), 22)
	_kasten(k, EISEN, Vector3(0, 821, -33), Vector3(608, 22, 382), 8)
	for s: float in [-1, 1]:
		_kasten(k, GRUEN, Vector3(s * 204, 837, -89), Vector3(167, 22, 216), 8)
		_steuerknueppel(k, Vector3(s * 204, 848, -103), true, s)
		for z: float in [-166, -11]:
			_schraube(k, Vector3(s * 267, 848, z), Vector3.UP, 6)
		_kasten(k, OCKER, Vector3(s * 275, 787, -227), Vector3(56, 55, 35), 8)
	_kasten(k, GRUEN, Vector3(0, 945, 117), Vector3(368, 341, 167), 34)
	k.push(Vector3(0, 1006, 57), Vector3(16, 0, 0))
	_zylinder(k, DUNKELGRUEN, Vector3(0, 0, 8), Vector3.FORWARD, 190, 142, 20, 12)
	_zylinder(k, GUMMI, Vector3(0, 0, -63), Vector3.FORWARD, 171, 49, 20, 6)
	_zylinder(k, STAHL, Vector3(0, 0, -85), Vector3.FORWARD, 152, 19, 20, 3)
	k.mat(GLAS, 0.13, 0.21, 0.57).push_dir(Vector3(0, 0, -96), Vector3.FORWARD).cyl(141, 17, 20, 6).pop()
	k.mat(PHOSPHOR, 0.0, 0.32, 0.84)
	for r: float in [51, 103]:
		k.push_dir(Vector3(0, 0, -105), Vector3.FORWARD).torus(r, 2.6, 20, 5).pop()
	k.box(Vector3(235, 4, 6), 0.0, Vector3(0, 0, -106))
	k.box(Vector3(4, 235, 6), 0.0, Vector3(0, 0, -107))
	k.tube(PackedVector3Array([
		Vector3(0, 0, -107), Vector3(-65, 35, -107),
		Vector3(-82, 71, -107)
	]), 4, 6)
	k.push(Vector3(-82, 71, -107)).sphere(8, 8, 4).pop()
	for j: int in range(8):
		var a := TAU * j / 8.0
		_schraube(k, Vector3(cos(a) * 161, sin(a) * 161, -87), Vector3.FORWARD, 6)
	k.pop()
	_zylinder(k, GELB, Vector3(0, 842, -149), Vector3.UP, 64, 24, 16, 4)
	_zylinder(k, EISEN, Vector3(0, 862, -149), Vector3.UP, 32, 27, 12, 2)
	k.mat(ROT, 0.12, 0.44).push(Vector3(0, 871, -149)).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(31, 0), Vector2(51, 10),
		Vector2(53, 27), Vector2(45, 35), Vector2(0, 35)
	]), 16).pop()
	_lampe(k, Vector3(-79, 832, -39), GELB, 13, 0.7)
	_lampe(k, Vector3(79, 832, -39), PHOSPHOR, 13, 0.65)


static func _arm_schrift(k: MeshKit) -> void:
	# Erhabene, gegossene Buchstaben auf dem Typenschild.
	var linien := PackedVector2Array([
		Vector2(-94, -31), Vector2(-72, 31),
		Vector2(-72, 31), Vector2(-50, -31),
		Vector2(-86, -7), Vector2(-58, -7),
		Vector2(-31, -31), Vector2(-31, 31),
		Vector2(-31, 31), Vector2(0, 31),
		Vector2(0, 31), Vector2(10, 22),
		Vector2(10, 22), Vector2(10, 6),
		Vector2(10, 6), Vector2(0, -2),
		Vector2(0, -2), Vector2(-31, -2),
		Vector2(-10, -2), Vector2(13, -31),
		Vector2(35, -31), Vector2(35, 31),
		Vector2(35, 31), Vector2(61, -5),
		Vector2(61, -5), Vector2(87, 31),
		Vector2(87, 31), Vector2(87, -31)
	])
	for i: int in range(0, linien.size(), 2):
		var a := linien[i]
		var b := linien[i + 1]
		var mitte := (a + b) * 0.5
		k.push(Vector3(mitte.x, mitte.y, 1), Vector3(0, 0, rad_to_deg((b - a).angle())))
		_kasten(k, DUNKELGRUEN, Vector3.ZERO, Vector3(a.distance_to(b) + 6, 9, 6), 1)
		k.pop()


# Gepaecknetz

static func _staunetz(k: MeshKit) -> void:
	_rahmen(k, STAHL, Vector3(0, 0, 88), 1200, 900, 45, 66, 60)
	_rahmen(k, DUNKELGRUEN, Vector3(0, 0, 111), 1152, 852, 29, 38, 42)
	_kasten(k, GRUEN, Vector3(0, -408, 5), Vector3(1150, 73, 214), 13)
	for s: float in [-1, 1]:
		_kasten(k, EISEN, Vector3(s * 561, -14, 1), Vector3(51, 789, 194), 13)
		for y: float in [-351, 0, 351]:
			_kasten(k, STAHL, Vector3(s * 562, y, -89), Vector3(61, 71, 34), 7)
			_schraube(k, Vector3(s * 562, y, -106), Vector3.FORWARD, 11)
			_schraube(k, Vector3(s * 562, y, 130), Vector3.BACK, 10)
	_rohr(k, EISEN, PackedVector3Array([
		Vector3(-560, 390, 85), Vector3(-560, 406, -58),
		Vector3(-531, 408, -94), Vector3(531, 408, -94),
		Vector3(560, 406, -58), Vector3(560, 390, 85)
	]), 18, 8)
	# Mehrfach gefaltete Wolldecke.
	for i: int in range(5):
		var farbe := STOFF if i % 2 == 0 else Color("697566")
		_kasten(k, farbe, Vector3(-225 + (i % 3) * 8, -311 + i * 104, 5), Vector3(572 - i * 9, 125, 178), 40, 0.01)
		_kasten(k, Color("aaa17a"), Vector3(-379 + i * 4, -312 + i * 104, -84), Vector3(39, 79, 12), 5, 0.0)
		_kasten(k, Color("49584c"), Vector3(-326 + i * 4, -312 + i * 104, -85), Vector3(12, 78, 13), 3, 0.0)
	_kasten(k, Color("85765a"), Vector3(-236, 226, 11), Vector3(514, 116, 167), 41, 0.03)
	for j: int in range(3):
		var x := 153.0 + j * 145.0
		var h := 194.0 if j != 1 else 235.0
		k.push(Vector3(x, -375, 4))
		_zylinder(k, ALU, Vector3(0, h * 0.5, 0), Vector3.UP, 68, h, 14, 4)
		_zylinder(k, OCKER if j == 0 else ROT if j == 1 else CREME, Vector3(0, h * 0.5, 0), Vector3.UP, 70, h * 0.69, 14, 1, 0.08)
		for y: float in [7.0, h - 7.0]:
			_zylinder(k, STAHL, Vector3(0, y, 0), Vector3.UP, 72, 13, 14, 2)
		_zylinder(k, EISEN, Vector3(0, h + 1, 0), Vector3.UP, 53, 5, 14, 0)
		_kasten(k, ALU, Vector3(0, h + 5, 12), Vector3(19, 8, 42), 3)
		k.pop()
	# Werkzeugtasche, Maulschluessel und Schraubendreher.
	_kasten(k, LEDER_DUNKEL, Vector3(306, -64, 18), Vector3(403, 203, 146), 20, 0.05)
	_kasten(k, LEDER, Vector3(306, -33, -56), Vector3(388, 95, 25), 10, 0.03)
	for x: float in [199, 396]:
		_kasten(k, OCKER, Vector3(x, -47, -70), Vector3(30, 119, 15), 4)
	k.push(Vector3(225, 8, 0), Vector3(0, 0, 12))
	_kasten(k, STAHL, Vector3(0, 121, 0), Vector3(44, 285, 35), 9)
	_kasten(k, ALU, Vector3(0, 247, 0), Vector3(96, 58, 42), 11)
	for s: float in [-1, 1]:
		_kasten(k, STAHL, Vector3(s * 39, 284, 0), Vector3(27, 67, 40), 6)
	k.pop()
	k.push(Vector3(372, 15, 0), Vector3(0, 0, -13))
	_zylinder(k, ALU, Vector3(0, 86, 0), Vector3.UP, 10, 216, 8, 1)
	_zylinder(k, ROT, Vector3(0, 229, 0), Vector3.UP, 35, 148, 12, 7, 0.07)
	_zylinder(k, GUMMI, Vector3(0, 174, 0), Vector3.UP, 37, 23, 12, 3, 0.05)
	k.pop()
	# Zwei diagonal geflochtene Seilfamilien, an den Raendern abgefangen.
	for s: float in [-1, 1]:
		for i: int in range(-7, 8):
			var b := float(i) * 126.0
			var x0 := maxf(-554.0, -398.0 - b)
			var x1 := minf(554.0, 398.0 - b)
			if x1 - x0 < 16.0:
				continue
			var seil := PackedVector3Array()
			for j: int in range(7):
				var t := float(j) / 6.0
				var x := lerpf(x0, x1, t)
				var y := (x + b) * s
				var z := -96.0 - sin(t * PI) * 22.0 + s * 4.0
				seil.push_back(Vector3(x, y, z))
			_rohr(k, Color("817a59") if s > 0 else Color("a19a70"), seil, 7, 6, 0.0)
	for j: int in range(9):
		var x := -512.0 + j * 128.0
		_rohr(k, OCKER, PackedVector3Array([
			Vector3(x, 370, -97), Vector3(x - 12, 403, -113),
			Vector3(x, 427, -94), Vector3(x + 14, 405, -76),
			Vector3(x, 380, -94)
		]), 6, 6, 0.09)
	_kasten(k, LEDER, Vector3(-159, -22, -124), Vector3(46, 69, 17), 5, 0.04)
	_schraube(k, Vector3(-159, -21, -133), Vector3.FORWARD, 7)


# Klappkoje

static func _notkoje(k: MeshKit) -> void:
	_kasten(k, EISEN, Vector3(0, 40, 280), Vector3(1860, 80, 123), 12)
	_kasten(k, GRUEN, Vector3(0, 65, 0), Vector3(1880, 93, 659), 24)
	_kasten(k, DUNKELGRUEN, Vector3(0, 24, 0), Vector3(1765, 38, 561), 13)
	for x: float in [-817, -412, 0, 412, 817]:
		_kasten(k, STAHL, Vector3(x, 18, -4), Vector3(47, 36, 581), 7)
		for z: float in [-247, 247]:
			_schraube(k, Vector3(x, 0, z), Vector3.DOWN, 10)
	for s: float in [-1, 1]:
		_kasten(k, CREME, Vector3(s * 925, 103, 0), Vector3(50, 147, 670), 13)
		_kasten(k, STAHL, Vector3(s * 770, 132, 311), Vector3(184, 231, 53), 10)
		_zylinder(k, EISEN, Vector3(s * 770, 119, 296), Vector3.RIGHT, 51, 229, 14, 4)
		_zylinder(k, ALU, Vector3(s * 770, 119, 296), Vector3.RIGHT, 28, 252, 12, 3)
		for y: float in [61, 212]:
			_schraube(k, Vector3(s * 770, y, 338), Vector3.BACK, 12)
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(s * 887, 83, -239), Vector3(s * 901, 115, -178),
			Vector3(s * 904, 220, 207), Vector3(s * 861, 240, 304)
		]), 13, 8, 0.65)
		_zylinder(k, EISEN, Vector3(s * 895, 109, -211), Vector3.RIGHT, 25, 62, 10, 2)
	_kasten(k, CREME, Vector3(0, 110, -321), Vector3(1825, 85, 49), 13)
	_kasten(k, GUMMI, Vector3(0, 151, -323), Vector3(1775, 26, 42), 10, 0.04)
	_kasten(k, Color("aaa38a"), Vector3(0, 157, 0), Vector3(1800, 124, 609), 42, 0.01)
	_kasten(k, Color("77775f"), Vector3(0, 207, 0), Vector3(1760, 60, 584), 23, 0.02)
	# Kopfkissen und aufgeklappter Kragen.
	k.push(Vector3(-689, 260, 16), Vector3(0, -5, 1))
	_kasten(k, Color("b7b59c"), Vector3.ZERO, Vector3(391, 119, 500), 50, 0.0)
	_kasten(k, Color("c8c4a8"), Vector3(0, 39, 0), Vector3(330, 68, 444), 30, 0.0)
	_kasten(k, STOFF, Vector3(-139, 12, 0), Vector3(42, 111, 486), 16, 0.0)
	k.pop()
	_kasten(k, DUNKELGRUEN, Vector3(172, 245, -7), Vector3(1405, 106, 550), 42, 0.03)
	for i: int in range(9):
		var x := -440.0 + i * 151.0
		var hoehe := 117.0 + 14.0 * sin(i * 1.41)
		var tiefe := 526.0 - maxf(0.0, i - 5.0) * 28.0
		var farbe := Color("69785e") if i % 3 != 1 else Color("718169")
		k.push(Vector3(x, 286 + 8 * sin(i * 1.2), -8 + 7 * cos(i * 1.5)), Vector3(0, 0, 2 * sin(i)))
		_kasten(k, farbe, Vector3.ZERO, Vector3(164, hoehe, tiefe), 45, 0.01)
		k.pop()
	k.push(Vector3(-450, 331, 4), Vector3(0, 0, -9))
	_kasten(k, Color("9b8862"), Vector3.ZERO, Vector3(176, 77, 518), 30, 0.0)
	_kasten(k, Color("c0ab7c"), Vector3(-25, 26, 0), Vector3(106, 43, 463), 19, 0.0)
	k.pop()
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(-505, 295, -255), Vector3(-345, 306, -269),
		Vector3(-55, 307, -273), Vector3(249, 304, -268),
		Vector3(566, 292, -243), Vector3(758, 274, -203),
		Vector3(820, 260, -144)
	]), 8, 7, 0.06)
	_kasten(k, ALU, Vector3(-342, 309, -276), Vector3(48, 21, 21), 4)
	# Breite Haltegurte mit Umlenkung und Klemmschloss.
	for x: float in [-223, 527]:
		_kasten(k, Color("a57938"), Vector3(x, 357, -2), Vector3(77, 18, 536), 6, 0.02)
		for s: float in [-1, 1]:
			k.push(Vector3(x, 258, s * 280), Vector3(-s * 11, 0, 0))
			_kasten(k, Color("9a7138"), Vector3.ZERO, Vector3(77, 215, 20), 6, 0.02)
			k.pop()
			_kasten(k, EISEN, Vector3(x, 155, s * 302), Vector3(96, 51, 42), 6)
		_kasten(k, STAHL, Vector3(x, 366, -101), Vector3(99, 27, 102), 7)
		_kasten(k, EISEN, Vector3(x, 380, -101), Vector3(78, 13, 64), 4)
		_kasten(k, OCKER, Vector3(x, 390, -112), Vector3(61, 16, 30), 4)
		_zylinder(k, ALU, Vector3(x, 381, -69), Vector3.RIGHT, 8, 104, 8, 1)
	k.push(Vector3(303, 348, 71), Vector3(0, 15, 0))
	_kasten(k, Color("8e927e"), Vector3.ZERO, Vector3(115, 13, 126), 5, 0.01)
	for s: float in [-1, 1]:
		for j: int in range(5):
			_kasten(k, CREME, Vector3(s * 48, 7, -44 + j * 22), Vector3(5, 5, 12), 0.0, 0.0)
	k.pop()


# Vergitterte Deckenleuchte

static func _bordlampe(k: MeshKit) -> void:
	_zylinder(k, EISEN, Vector3(0, 84, 0), Vector3.UP, 140, 32, 20, 5)
	k.mat(CREME, 0.45, 0.58).lathe(PackedVector2Array([
		Vector2(0, 21), Vector2(117, 21), Vector2(129, 28),
		Vector2(135, 48), Vector2(149, 56), Vector2(150, 73),
		Vector2(142, 82), Vector2(0, 82)
	]), 20)
	_zylinder(k, GUMMI, Vector3(0, 22, 0), Vector3.UP, 123, 15, 20, 2, 0.05)
	_zylinder(k, STAHL, Vector3(0, 11, 0), Vector3.UP, 128, 18, 20, 3)
	k.mat(Color("ffdfaa"), 0.03, 0.26, 0.95).lathe(PackedVector2Array([
		Vector2(0, -88), Vector2(45, -86), Vector2(77, -77),
		Vector2(98, -59), Vector2(108, -35), Vector2(111, 4),
		Vector2(106, 15), Vector2(0, 15)
	]), 20)
	for j: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, j * 45, 0))
		_rohr(k, DUNKELGRUEN, PackedVector3Array([
			Vector3(122, 18, 0), Vector3(125, -17, 0),
			Vector3(114, -56, 0), Vector3(91, -81, 0),
			Vector3(54, -96, 0), Vector3(19, -99, 0)
		]), 6.5, 7, 0.65)
		_kasten(k, GRUEN, Vector3(124, 20, 0), Vector3(25, 37, 23), 4)
		k.pop()
	for y: float in [-37, -73]:
		var r := 121.0 if y == -37 else 99.0
		k.mat(GRUEN, 0.6, 0.51).push(Vector3(0, y, 0)).torus(r, 5.5, 20, 6).pop()
	_zylinder(k, GRUEN, Vector3(0, -99, 0), Vector3.UP, 28, 14, 12, 3)
	_schraube(k, Vector3(0, -106, 0), Vector3.DOWN, 8)
	for j: int in range(4):
		var a := PI * 0.25 + j * PI * 0.5
		_schraube(k, Vector3(134 * cos(a), 56, 134 * sin(a)), Vector3.DOWN, 8)
		_schraube(k, Vector3(104 * cos(a), 100, 104 * sin(a)), Vector3.UP, 7)
	_kasten(k, OCKER, Vector3(0, 60, 139), Vector3(73, 31, 22), 5)
	_kasten(k, EISEN, Vector3(0, 61, 149), Vector3(38, 13, 7), 2)


# Sicherungskasten

static func _schalttafel(k: MeshKit) -> void:
	_platte(k, DUNKELGRUEN, Vector3(0, 0, 78), 700, 1000, 64, 31, 7)
	_rahmen(k, GRUEN, Vector3(0, 0, 25), 686, 983, 47, 139, 27)
	_rahmen(k, GUMMI, Vector3(0, 0, -43), 646, 942, 15, 23, 20)
	_kasten(k, EISEN, Vector3(0, 100, 37), Vector3(582, 664, 25), 8)
	for x: float in [-275, 275]:
		_kasten(k, STAHL, Vector3(x, 83, 16), Vector3(28, 697, 34), 5)
		for y: float in [-235, 399]:
			_schraube(k, Vector3(x, y, -2), Vector3.FORWARD, 8)
	for reihe: int in range(3):
		var y := 331.0 - reihe * 167.0
		_kasten(k, ALU, Vector3(0, y, 5), Vector3(542, 83, 34), 4)
		_kasten(k, GUMMI, Vector3(0, y - 53, 5), Vector3(507, 18, 28), 3)
		for j: int in range(7):
			var x := -219.0 + j * 73.0
			var defekt := reihe == 1 and j == 4
			if defekt:
				_kasten(k, SCHWARZ, Vector3(x, y, -14), Vector3(61, 99, 28), 4)
				for s: float in [-1, 1]:
					_kasten(k, Color("aa7542"), Vector3(x, y + s * 27, -33), Vector3(25, 17, 23), 2)
				continue
			_kasten(k, CREME if j != 6 else Color("a6a18b"), Vector3(x, y, -21), Vector3(65, 112, 65), 5)
			_kasten(k, EISEN, Vector3(x, y + 6, -55), Vector3(44, 56, 13), 3)
			var aus := (j + reihe * 2) % 5 == 0
			k.push(Vector3(x, y + (-9 if aus else 17), -66), Vector3(22 if aus else -22, 0, 0))
			_kasten(k, ROT if aus else GUMMI, Vector3.ZERO, Vector3(36, 25, 26), 4)
			k.pop()
			_kasten(k, OCKER if j % 3 == 0 else GRUEN, Vector3(x, y - 39, -55), Vector3(31, 10, 7), 0.0)
	# Freiliegende Klemmleiste und verschieden lange Kabelboegen.
	_kasten(k, DUNKELGRUEN, Vector3(0, -151, 15), Vector3(546, 77, 41), 7)
	var farben: Array[Color] = [
		ROT, OCKER, GUMMI, Color("567984"),
		CREME, Color("8b5135"), DUNKELGRUEN, GUMMI
	]
	for j: int in range(12):
		var x := -242.0 + j * 44.0
		_kasten(k, Color("a99c77"), Vector3(x, -147, -17), Vector3(37, 60, 43), 4)
		_schraube(k, Vector3(x, -142, -39), Vector3.FORWARD, 7)
		var ziel := -205.0 + float((j * 5) % 12) * 37.0
		var z := -53.0 - (j % 4) * 12.0
		var tief := -316.0 - (j % 3) * 43.0
		_rohr(k, farben[j % farben.size()], PackedVector3Array([
			Vector3(x, -163, -21), Vector3(x, -206, z),
			Vector3(x + sin(j * 2.0) * 41, -252, z - 5),
			Vector3(lerpf(x, ziel, 0.42), tief, z - 11),
			Vector3(ziel, tief - 16, z), Vector3(ziel, -402, -13),
			Vector3(ziel, -434, 20)
		]), 6.5, 6, 0.03)
	_kasten(k, EISEN, Vector3(0, -427, 10), Vector3(507, 52, 75), 6)
	for j: int in range(5):
		_zylinder(k, GUMMI, Vector3(-200 + j * 100, -430, -30), Vector3.FORWARD, 28, 23, 10, 2, 0.04)
	_rohr(k, ROT, PackedVector3Array([
		Vector3(72, 183, -37), Vector3(96, 201, -77),
		Vector3(140, 149, -95), Vector3(141, 70, -99),
		Vector3(116, 15, -90), Vector3(87, -29, -85)
	]), 7.5, 7, 0.04)
	_rohr(k, Color("c28c52"), PackedVector3Array([
		Vector3(87, -28, -85), Vector3(81, -42, -83),
		Vector3(88, -54, -79)
	]), 4, 6, 0.8)
	# Schmale, nach links aufgeschlagene Wartungsklappe.
	for y: float in [-320, 0, 320]:
		_kasten(k, STAHL, Vector3(-316, y, -49), Vector3(58, 114, 34), 6)
		_zylinder(k, ALU, Vector3(-319, y, -66), Vector3.UP, 15, 139, 10, 2)
	k.push(Vector3(-320, 0, -68), Vector3(0, 79, 0))
	_kasten(k, GRUEN, Vector3(80, 0, 0), Vector3(163, 903, 28), 9)
	_kasten(k, CREME, Vector3(82, 0, -15), Vector3(133, 851, 14), 5)
	_kasten(k, DUNKELGRUEN, Vector3(80, 0, 15), Vector3(104, 778, 16), 5)
	for y: float in [-357, 357]:
		_kasten(k, STAHL, Vector3(80, y, 23), Vector3(125, 28, 15), 4)
		_schraube(k, Vector3(111, y, 31), Vector3.BACK, 7)
	_griff(k, EISEN, Vector3(119, -66, -22), Vector3(119, 66, -22), Vector3(0, 0, -35), 8)
	k.pop()
	for x: float in [-293, 293]:
		_kasten(k, STAHL, Vector3(x, 0, 108), Vector3(61, 889, 19), 5)
		for y: float in [-402, 402]:
			_schraube(k, Vector3(x, y, 118), Vector3.BACK, 10)


# Stahl-Schottrahmen. Die lichte Kontur bleibt exakt 1400 x 1800 mm.

static func _schottrahmen(k: MeshKit) -> void:
	# Aussenmass und Tiefenanschlaege sind zugleich die Einbaureferenz.
	var aussen := MeshKit.round_rect(1700, 2100, 95, 4)
	var innen := MeshKit.round_rect(1460, 1860, 28, 4)
	k.mat(GRUEN, 0.56, 0.58).frame(aussen, innen, 238)
	k.mat(STAHL, 0.72, 0.48).push(Vector3(0, 0, 119)).frame(
		MeshKit.round_rect(1680, 2080, 85, 4),
		MeshKit.round_rect(1450, 1850, 24, 4), 62
	).pop()
	k.mat(CREME, 0.46, 0.61).push(Vector3(0, 0, -115)).frame(
		MeshKit.round_rect(1688, 2088, 90, 4),
		MeshKit.round_rect(1454, 1854, 25, 4), 48
	).pop()
	# Die Innenkante ist eckig, damit auch die Ecken der Oeffnung frei sind.
	var dicht_aussen := PackedVector2Array([
		Vector2(741, 941), Vector2(-741, 941),
		Vector2(-741, -941), Vector2(741, -941)
	])
	var dicht_innen := PackedVector2Array([
		Vector2(700, 900), Vector2(-700, 900),
		Vector2(-700, -900), Vector2(700, -900)
	])
	k.mat(GUMMI, 0.04, 0.81).frame(dicht_aussen, dicht_innen, 204)
	for s: float in [-1, 1]:
		_kasten(k, SCHWARZ, Vector3(s * 716, 0, -105), Vector3(32, 1818, 36), 9, 0.04)
		_kasten(k, SCHWARZ, Vector3(0, s * 916, -105), Vector3(1420, 32, 36), 9, 0.04)
		_kasten(k, DUNKELGRUEN, Vector3(s * 813, 0, 14), Vector3(70, 1864, 209), 12)
		_kasten(k, EISEN, Vector3(s * 805, 0, 132), Vector3(72, 1850, 28), 7)
		_kasten(k, EISEN, Vector3(0, s * 1007, 132), Vector3(1459, 71, 28), 7)
		for y: float in [-803, -485, -161, 161, 485, 803]:
			_schraube(k, Vector3(s * 803, y, 146), Vector3.BACK, 10)
		for x: float in [-620, -310, 0, 310, 620]:
			_schraube(k, Vector3(x, s * 1008, 146), Vector3.BACK, 10)
		# Auswechselbare Warnleisten.
		_kasten(k, GELB, Vector3(s * 759, 0, -140), Vector3(54, 1730, 14), 4)
		for j: int in range(12):
			var y := -792.0 + j * 144.0
			k.push(Vector3(s * 759, y, -146))
			k.mat(GUMMI, 0.15, 0.68).extrude(PackedVector2Array([
				Vector2(-26, -48 + 14 * s), Vector2(26, -48 - 14 * s),
				Vector2(26, 17 - 14 * s), Vector2(-26, 17 + 14 * s)
			]), 8, 1)
			k.pop()
		_kasten(k, GELB, Vector3(0, s * 958, -140), Vector3(1390, 55, 14), 4)
		for j: int in range(10):
			k.push(Vector3(-621 + j * 138, s * 958, -146))
			k.mat(GUMMI, 0.13, 0.67).extrude(PackedVector2Array([
				Vector2(-47 - 15 * s, -26), Vector2(16 - 15 * s, -26),
				Vector2(16 + 15 * s, 26), Vector2(-47 + 15 * s, 26)
			]), 8, 1)
			k.pop()
		# Mechanische Verriegelung mit Fuehrungsbloecken.
		for y: float in [-606, 0, 606]:
			_kasten(k, EISEN, Vector3(s * 809, y, -85), Vector3(77, 196, 103), 11)
			_kasten(k, STAHL, Vector3(s * 811, y, -129), Vector3(69, 159, 36), 6)
			_zylinder(k, ALU, Vector3(s * 786, y, -109), Vector3.RIGHT, 24, 129, 12, 3)
			_zylinder(k, DUNKELGRUEN, Vector3(s * 808, y, -109), Vector3.RIGHT, 32, 53, 12, 3)
			for dy: float in [-59, 59]:
				_schraube(k, Vector3(s * 810, y + dy, -147), Vector3.FORWARD, 7)
			_kasten(k, OCKER, Vector3(s * 807, y + 5, -143), Vector3(43, 34, 14), 3)
		for sy: float in [-1, 1]:
			k.push(Vector3(s * 777, sy * 972, -128))
			_kasten(k, GRUEN, Vector3.ZERO, Vector3(104, 108, 37), 13)
			_schraube(k, Vector3(0, 0, -18), Vector3.FORWARD, 11)
			k.pop()
	# Abgesetzte Schwellenschiene und versenkte Auftritte.
	_kasten(k, STAHL, Vector3(0, -1008, -121), Vector3(1376, 62, 44), 8)
	for j: int in range(14):
		_kasten(k, EISEN, Vector3(-624 + j * 96, -1008, -144), Vector3(61, 30, 12), 3)

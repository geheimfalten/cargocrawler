extends RefCounted

## Bruchstücke und Rückstände der zurückgekehrten Industrieschiffe.
## Lokale Baumaße in Millimetern, Ausgabe in Metern.
## Wand +Z bis 10 mm im Blech, Boden +Y, Decke -Y.
## Außenstücke haben einen 150 mm tiefen Wurzelkörper.

const STAHL := Color("778487")
const ALU := Color("a5afad")
const BLECH := Color("657477")
const DUNKEL := Color("283337")
const TIEFE := Color("111b20")
const RUSS := Color("252829")
const KUPFER := Color("ba7148")
const MESSING := Color("b18c49")
const DAEMMUNG := Color("96856a")
const KALT := Color("cfe6e6")
const SALZ := Color("e1e9d9")
const SALZHELL := Color("f1f0da")
const SALZGRUEN := Color("a8d7c3")
const SCHLICK := Color("456457")
const FLUT := Color("46ffca")
const FALZ := Color("ffb331")
const OCKER := Color("b97b31")
const FRACHT := Color("416779")
const KLANG := Color("ff719e")
const ROSSMETALL := Color("ad6b77")
const GESTEIN := Color("796e84")
const MINERAL := Color("b19aff")
const WOLKE := Color("dce9ec")
const EIS := Color("a8d7e8")
const WETTER := Color("82d9ff")


static func ids() -> PackedStringArray:
	return [
		"jb_paneel", "jb_rollblech", "jb_bodenbruch",
		"jb_haarriss", "jb_sternriss", "jb_kabelbaum",
		"jb_kabelabriss", "jb_belag", "jb_staubbett",
		"jb_pegelrand", "jb_salzriff", "jb_falte",
		"jb_schachtel", "jb_klangbogen", "jb_gabelkranz",
		"jb_schichtbuch", "jb_schichtkeil", "jb_glaswolke",
		"jb_glasblitz", "jb_wetterring"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"jb_paneel": _paneel(k)
		"jb_rollblech": _rollblech(k)
		"jb_bodenbruch": _bodenbruch(k)
		"jb_haarriss": _haarriss(k)
		"jb_sternriss": _sternriss(k)
		"jb_kabelbaum": _kabelbaum(k)
		"jb_kabelabriss": _kabelabriss(k)
		"jb_belag": _belag(k)
		"jb_staubbett": _staubbett(k)
		"jb_pegelrand": _pegelrand(k)
		"jb_salzriff": _salzriff(k)
		"jb_falte": _falte(k)
		"jb_schachtel": _schachtel(k)
		"jb_klangbogen": _klangbogen(k)
		"jb_gabelkranz": _gabelkranz(k)
		"jb_schichtbuch": _schichtbuch(k)
		"jb_schichtkeil": _schichtkeil(k)
		"jb_glaswolke": _glaswolke(k)
		"jb_glasblitz": _glasblitz(k)
		"jb_wetterring": _wetterring(k)
	k.pop()
	return k


# ---------------------------------------------------------------------------
# Geschlossene Grundkörper
# ---------------------------------------------------------------------------

static func _zufall(wert: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = wert
	return rng


static func _kasten(k: MeshKit, c: Color, p: Vector3, s: Vector3, b: float = 3.0) -> void:
	k.mat(c, 0.51, 0.56).box(s, b, p)


static func _stange(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, n: int = 8) -> void:
	k.mat(c, 0.61, 0.44)
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, minf(1.7, r * 0.15)).pop()


static func _leitung(k: MeshKit, c: Color, p: PackedVector3Array, r: float, n: int = 8) -> void:
	k.mat(c, 0.12, 0.63).tube(p, r, n)


static func _licht(k: MeshKit, c: Color, p: PackedVector3Array, r: float, staerke: float = 0.65) -> void:
	k.mat(c, 0.08, 0.31, staerke).tube(p, r, 6)


static func _niete(k: MeshKit, p: Vector3, dir: Vector3, r: float = 11.0) -> void:
	k.mat(STAHL, 0.79, 0.42)
	k.push_dir(p, dir).cyl(r * 1.32, 12, 10, 1.5).pop()
	k.push_dir(p + dir.normalized() * 7, dir).cyl(r, 13, 6, 1.5).pop()


static func _korn(k: MeshKit, c: Color, p: Vector3, rad: Vector3, seiten: int = 8, ringe: int = 5) -> void:
	k.mat(c, 0.07, 0.84).push(p).ellipsoid(rad, seiten, ringe).pop()


static func _glas(k: MeshKit, c: Color, p: Vector3, rad: Vector3, seiten: int = 10, ringe: int = 6) -> void:
	k.mat(c, 0.12, 0.17).push(p).ellipsoid(rad, seiten, ringe).pop()


static func _umriss(rng: RandomNumberGenerator, rx: float, ry: float, anzahl: int, unruhe: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i: int in range(anzahl):
		var a: float = TAU * float(i) / float(anzahl)
		var f: float = rng.randf_range(1.0 - unruhe, 1.0)
		if i % maxi(1, anzahl / 4) == 0:
			f = 1.0
		p.push_back(Vector2(cos(a) * rx * f, sin(a) * ry * f))
	return p


static func _platte(k: MeshKit, c: Color, p: PackedVector2Array, z: float, d: float, b: float = 2.0) -> void:
	k.mat(c, 0.4, 0.61).push(Vector3(0, 0, z))
	k.extrude(p, d, b).pop()


static func _flach(k: MeshKit, c: Color, p: PackedVector2Array, y: float, d: float, b: float = 2.0) -> void:
	k.mat(c, 0.16, 0.76)
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.extrude(p, d, b).pop()


## Ein geschlossenes Blech mit beliebig geknickter Mittelfläche.
## Jede Station enthält die beiden Ränder des Blechs.
## Die Dickenrichtung ist für alle Stationen gleich.
static func _band(k: MeshKit, links: PackedVector3Array, rechts: PackedVector3Array, dicke: Vector3) -> void:
	var m: int = links.size()
	if m < 2:
		return
	var punkte := PackedVector3Array()
	var index := PackedInt32Array()
	for i: int in range(m):
		punkte.push_back(links[i] - dicke * 0.5)
		punkte.push_back(rechts[i] - dicke * 0.5)
		punkte.push_back(rechts[i] + dicke * 0.5)
		punkte.push_back(links[i] + dicke * 0.5)
	var richtung: float = (rechts[0] - links[0]).cross(dicke).dot(links[1] - links[0])
	var drehen: bool = richtung < 0.0
	for i: int in range(m - 1):
		for j: int in range(4):
			var a: int = i * 4 + j
			var b: int = i * 4 + (j + 1) % 4
			_index_quad(index, a, b, b + 4, a + 4, drehen)
	_index_quad(index, 3, 2, 1, 0, drehen)
	var e: int = (m - 1) * 4
	_index_quad(index, e, e + 1, e + 2, e + 3, drehen)
	# raw() erwartet im Uhrzeigersinn umlaufende Außenflächen.
	for i: int in range(0, index.size(), 3):
		var t: int = index[i + 1]
		index[i + 1] = index[i + 2]
		index[i + 2] = t
	k.raw(punkte, index, 22.0)


static func _index_quad(a: PackedInt32Array, i: int, j: int, l: int, m: int, drehen: bool) -> void:
	if drehen:
		a.append_array([i, l, j, i, m, l])
	else:
		a.append_array([i, j, l, i, l, m])


## Gezackter Streifen in der Wandebene mit veränderlicher Breite.
static func _spur(k: MeshKit, p: PackedVector2Array, breiten: PackedFloat32Array, z: float, d: float, c: Color, leuchten: float = 0.0) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for i: int in range(p.size()):
		var t: Vector2 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		var n := Vector2(-t.y, t.x) * breiten[i] * 0.5
		a.push_back(Vector3(p[i].x - n.x, p[i].y - n.y, z))
		b.push_back(Vector3(p[i].x + n.x, p[i].y + n.y, z))
	k.mat(c, 0.13, 0.71 if leuchten == 0.0 else 0.28, leuchten)
	_band(k, a, b, Vector3(0, 0, d))


static func _breiten(n: int, anfang: float, ende: float) -> PackedFloat32Array:
	var a := PackedFloat32Array()
	for i: int in range(n):
		a.push_back(lerpf(anfang, ende, float(i) / float(maxi(1, n - 1))))
	return a


static func _riss(k: MeshKit, p: PackedVector2Array, w: float, licht: bool = false) -> void:
	_spur(k, p, _breiten(p.size(), w, w * 0.26), 0, 20, Color("495455"))
	_spur(k, p, _breiten(p.size(), w * 0.62, w * 0.16), -10, 13, TIEFE)
	if licht:
		var q := PackedVector2Array()
		for i: int in range(1, p.size() - 1):
			q.push_back(p[i])
		if q.size() >= 2:
			_spur(k, q, _breiten(q.size(), 4.5, 2.0), -16, 8, KALT, 0.53)


## Geschlossener, unterschiedlich hoher Schichtkörper zwischen zwei
## korrespondierenden, in der XZ-Ebene umlaufenden Polygonzügen.
static func _scholle(k: MeshKit, unten: PackedVector3Array, oben: PackedVector3Array) -> void:
	var n: int = unten.size()
	var p := PackedVector3Array()
	var ix := PackedInt32Array()
	var cu := Vector3.ZERO
	var co := Vector3.ZERO
	for i: int in range(n):
		p.push_back(unten[i])
		p.push_back(oben[i])
		cu += unten[i]
		co += oben[i]
	p.push_back(cu / float(n))
	p.push_back(co / float(n))
	for i: int in range(n):
		var j: int = (i + 1) % n
		var a: int = 2 * i
		var b: int = 2 * j
		ix.append_array([a, b, b + 1, a, b + 1, a + 1])
		ix.append_array([2 * n, b, a])
		ix.append_array([2 * n + 1, a + 1, b + 1])
	k.raw(p, ix, 18.0)


## Unregelmäßiger Sockel, dessen unterste Fläche genau bei -150 liegt.
static func _wurzel(k: MeshKit, rng: RandomNumberGenerator, rx: float, rz: float, oben: float, c: Color) -> void:
	var rand := _umriss(rng, rx, rz, 32, 0.15)
	var u := PackedVector3Array()
	var o := PackedVector3Array()
	for v: Vector2 in rand:
		u.push_back(Vector3(v.x * 0.91, -150, v.y * 0.91))
		o.push_back(Vector3(v.x, oben + rng.randf_range(-18, 18), v.y))
	k.mat(c, 0.23, 0.64)
	_scholle(k, u, o)


# ---------------------------------------------------------------------------
# Allgemeiner Bruch
# ---------------------------------------------------------------------------

## Die durchgehende dunkle Rückhaut trägt Dämmung, Rippen und Blechreste.
## Die Laschen sind geknickte, massive Bänder mit echten Stirnflächen.
static func _paneel(k: MeshKit) -> void:
	var rng := _zufall(24031)
	var aussen := PackedVector2Array([
		Vector2(-670, -486), Vector2(-581, -560), Vector2(-242, -539),
		Vector2(-177, -507), Vector2(158, -546), Vector2(573, -532),
		Vector2(665, -442), Vector2(650, -210), Vector2(618, -155),
		Vector2(670, 174), Vector2(645, 481), Vector2(554, 550),
		Vector2(231, 537), Vector2(183, 510), Vector2(-105, 560),
		Vector2(-587, 539), Vector2(-659, 457), Vector2(-631, 92)
	])
	_platte(k, TIEFE, aussen, -5, 30, 3)
	for x: float in [-386.0, -117.0, 216.0, 473.0]:
		_kasten(k, DUNKEL, Vector3(x, 6, -38), Vector3(48, 957, 52), 5)
		_kasten(k, STAHL, Vector3(x, 11, -63), Vector3(80, 939, 17), 3)
	for i: int in range(9):
		var x: float = -408 + i * 98
		var y: float = x * 0.47 + rng.randf_range(-68, 68)
		_korn(k, DAEMMUNG, Vector3(x, y, -28), Vector3(81, 115, 29), 8, 5)
	var oben := PackedVector2Array([
		Vector2(-650, -361), Vector2(-556, -304), Vector2(-471, -310),
		Vector2(-390, -208), Vector2(-316, -241), Vector2(-193, -89),
		Vector2(-117, -105), Vector2(-31, 32), Vector2(76, 8),
		Vector2(144, 148), Vector2(250, 154), Vector2(291, 232),
		Vector2(414, 225), Vector2(511, 350), Vector2(641, 386),
		Vector2(636, 473), Vector2(552, 546), Vector2(188, 517),
		Vector2(-109, 554), Vector2(-581, 532), Vector2(-650, 453)
	])
	var unten := PackedVector2Array([
		Vector2(-656, -476), Vector2(-568, -550), Vector2(-164, -505),
		Vector2(141, -539), Vector2(565, -521), Vector2(660, -437),
		Vector2(627, -153), Vector2(663, 158), Vector2(640, 283),
		Vector2(486, 232), Vector2(433, 136), Vector2(308, 148),
		Vector2(225, 21), Vector2(100, 8), Vector2(29, -77),
		Vector2(-90, -101), Vector2(-166, -202), Vector2(-294, -205),
		Vector2(-356, -322), Vector2(-515, -354), Vector2(-638, -436)
	])
	_platte(k, Color("788587"), oben, -70, 32, 4)
	_platte(k, Color("667679"), unten, -72, 32, 4)
	# Drei aufgebogene Risslippen.
	for i: int in range(3):
		var x: float = -345 + i * 319
		var y: float = x * 0.56 + 62
		var s: float = -1.0 if i == 1 else 1.0
		var l := PackedVector3Array()
		var r := PackedVector3Array()
		for j: int in range(6):
			var f: float = j / 5.0
			var z: float = -73 - f * f * (174 if i == 1 else 140)
			var yy: float = y + s * (108 - f * 206)
			l.push_back(Vector3(x - 118 + f * 38, yy - 43, z))
			r.push_back(Vector3(x + 99 - f * 46, yy + 66, z - 7))
		k.mat(ALU if i == 1 else BLECH, 0.66, 0.46)
		_band(k, l, r, Vector3(0, 0, 23))
		_stange(k, ALU, l[4], r[4], 6, 7)
	for s: float in [-1.0, 1.0]:
		for i: int in range(5):
			var x: float = -530 + 257 * i
			_niete(k, Vector3(x, s * 455, -85), Vector3.FORWARD, 10)
	_licht(k, KALT, PackedVector3Array([
		Vector3(-110, -84, -56), Vector3(-84, -73, -60),
		Vector3(-52, -64, -53)
	]), 5, 0.51)


## Der Blechstreifen läuft über mehrere Knicke in eine abgerissene Rolle.
## Die erste Windung steckt über die ganze Breite in der verbliebenen Platte.
static func _rollblech(k: MeshKit) -> void:
	var rng := _zufall(51267)
	var rand := PackedVector2Array([
		Vector2(-580, -376), Vector2(-479, -430), Vector2(-83, -417),
		Vector2(136, -386), Vector2(459, -426), Vector2(572, -356),
		Vector2(547, -160), Vector2(580, 112), Vector2(548, 386),
		Vector2(438, 430), Vector2(18, 404), Vector2(-316, 423),
		Vector2(-558, 379), Vector2(-543, 95)
	])
	_platte(k, TIEFE, rand, -6, 32, 3)
	for y: float in [-310.0, -126.0, 71.0, 267.0]:
		_kasten(k, BLECH, Vector3(0, y, -42), Vector3(1050, 46, 58), 6)
		_kasten(k, ALU, Vector3(2, y, -69), Vector3(1010, 72, 16), 3)
	for i: int in range(8):
		var y: float = rng.randf_range(-288, 290)
		var x: float = rng.randf_range(-370, 340)
		_korn(k, DAEMMUNG, Vector3(x, y, -29), Vector3(99, 69, 30), 8, 4)
	_platte(k, Color("778587"), PackedVector2Array([
		Vector2(-565, -368), Vector2(-474, -419), Vector2(-98, -410),
		Vector2(-193, -328), Vector2(-101, -263), Vector2(-175, -177),
		Vector2(-94, -89), Vector2(-178, -10), Vector2(-137, 83),
		Vector2(-221, 175), Vector2(-151, 238), Vector2(-259, 331),
		Vector2(-228, 408), Vector2(-539, 373)
	]), -77, 29, 3)
	# Geschlossener Querschnitt der aufgerollten Haut.
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for i: int in range(17):
		var t: float = i / 16.0
		var winkel: float = t * 4.22
		var radius: float = 163 - 26 * t
		var x: float = -194 + 328 * t + sin(winkel) * radius
		var z: float = -79 - (1.0 - cos(winkel)) * radius
		a.push_back(Vector3(x, -349 + rng.randf_range(-25, 16), z))
		b.push_back(Vector3(x + 38, 349 + rng.randf_range(-16, 27), z - 4))
	# Eine Folge ineinandergreifender, geschlossener Faltsegmente.
	for i: int in range(a.size() - 1):
		var achse: Vector3 = ((a[i + 1] - a[i]) + (b[i + 1] - b[i])).normalized()
		var n: Vector3 = achse.cross(Vector3.UP).normalized() * 19
		var l := PackedVector3Array([a[i] - achse * 5, a[i + 1] + achse * 5])
		var r := PackedVector3Array([b[i] - achse * 5, b[i + 1] + achse * 5])
		k.mat(Color("879294"), 0.63, 0.47)
		_band(k, l, r, n)
	_stange(k, ALU, a[16], b[16], 11, 9)
	for y: float in [-326.0, -194.0, -62.0, 70.0, 202.0, 334.0]:
		_niete(k, Vector3(-461, y, -90), Vector3.FORWARD, 11)
	for y: float in [-310.0, 71.0, 267.0]:
		_stange(k, KUPFER, Vector3(427, y, -69), Vector3(455, y + 11, -110), 9, 8)


## Die Grundschicht verbindet beide Platten, die sichtbaren Dämmrippen
## und die aus der Fuge gestauchten Blechnasen.
static func _bodenbruch(k: MeshKit) -> void:
	var rng := _zufall(82468)
	var rand := PackedVector2Array([
		Vector2(-735, -442), Vector2(-631, -515), Vector2(-114, -491),
		Vector2(191, -505), Vector2(665, -477), Vector2(732, -366),
		Vector2(715, 143), Vector2(735, 452), Vector2(576, 508),
		Vector2(81, 481), Vector2(-171, 515), Vector2(-672, 476),
		Vector2(-716, 208)
	])
	_flach(k, DUNKEL, rand, 14, 28, 4)
	for i: int in range(12):
		var z: float = -420 + i * 76
		var x: float = sin(i * 1.6) * 52
		_kasten(k, DAEMMUNG, Vector3(x, 35, z), Vector3(339, 40, 43), 6)
	var links := PackedVector2Array([
		Vector2(-726, -436), Vector2(-628, -506), Vector2(-131, -482),
		Vector2(-87, -384), Vector2(-139, -287), Vector2(-61, -178),
		Vector2(-98, -101), Vector2(-36, -4), Vector2(-113, 101),
		Vector2(-54, 185), Vector2(-136, 291), Vector2(-77, 392),
		Vector2(-164, 504), Vector2(-665, 469), Vector2(-712, 208)
	])
	var rechts := PackedVector2Array([
		Vector2(14, -488), Vector2(176, -499), Vector2(661, -470),
		Vector2(725, -365), Vector2(704, 142), Vector2(725, 447),
		Vector2(570, 499), Vector2(73, 470), Vector2(31, 380),
		Vector2(72, 295), Vector2(19, 186), Vector2(101, 90),
		Vector2(44, -15), Vector2(89, -107), Vector2(12, -195),
		Vector2(59, -292), Vector2(11, -379)
	])
	_flach(k, Color("697778"), links, 47, 49, 5)
	_flach(k, Color("5e706f"), rechts, 55, 62, 5)
	for i: int in range(5):
		var z: float = -325 + i * 161
		var s: float = -1.0 if i % 2 == 0 else 1.0
		var l := PackedVector3Array()
		var r := PackedVector3Array()
		for j: int in range(4):
			var x: float = s * (175 - j * 48)
			var y: float = 62 + j * 16
			l.push_back(Vector3(x, y, z - 41 + rng.randf_range(-8, 8)))
			r.push_back(Vector3(x, y + 4, z + 49 + rng.randf_range(-8, 8)))
		k.mat(ALU, 0.61, 0.52)
		_band(k, l, r, Vector3(0, 19, 0))
	for x: float in [-596.0, 591.0]:
		for z: float in [-385.0, -130.0, 128.0, 385.0]:
			_niete(k, Vector3(x, 70 if x < 0 else 85, z), Vector3.UP, 11)
	_licht(k, KALT, PackedVector3Array([
		Vector3(13, 51, -64), Vector3(-7, 51, -44),
		Vector3(13, 52, -21)
	]), 4.8, 0.5)


## Sämtliche Nebenäste beginnen in der durchgehenden Hauptader.
static func _haarriss(k: MeshKit) -> void:
	var rng := _zufall(37159)
	var haupt := PackedVector2Array([
		Vector2(-906, -166), Vector2(-808, -135), Vector2(-744, -154),
		Vector2(-629, -74), Vector2(-542, -113), Vector2(-473, -22),
		Vector2(-381, -37), Vector2(-291, 31), Vector2(-178, -19),
		Vector2(-83, 46), Vector2(17, 7), Vector2(103, 70),
		Vector2(195, 59), Vector2(262, 127), Vector2(371, 84),
		Vector2(442, 159), Vector2(566, 125), Vector2(649, 196),
		Vector2(735, 164), Vector2(810, 211), Vector2(906, 185)
	])
	_riss(k, haupt, 45, true)
	for i: int in range(2, 19, 2):
		var p := PackedVector2Array([haupt[i]])
		var s: float = -1.0 if (i / 2) % 2 == 0 else 1.0
		var ziel: float = rng.randf_range(135, 250) * s
		if i == 4:
			ziel = -246
		if i == 14:
			ziel = 276
		var start: Vector2 = haupt[i]
		for j: int in range(1, 6):
			var f: float = j / 5.0
			var x: float = start.x + 98 * f + rng.randf_range(-23, 23)
			var y: float = clampf(start.y + ziel * f, -361, 361)
			p.push_back(Vector2(x, y))
		_riss(k, p, 19, i == 8)
		var q := PackedVector2Array([p[2]])
		for j: int in range(1, 4):
			q.push_back(p[2] + Vector2(-j * 26, s * (j * 13 + rng.randf_range(-7, 7))))
		_riss(k, q, 10)
	# Abgehobene, sehr schmale Lippen zu beiden Seiten einzelner Knicke.
	for i: int in [3, 7, 11, 15, 17]:
		var v: Vector2 = haupt[i]
		var q := PackedVector2Array([
			v + Vector2(-34, -6), v + Vector2(7, 3),
			v + Vector2(36, 16), v + Vector2(8, 12)
		])
		_platte(k, STAHL, q, -18, 13, 0.6)


## Der Einschlag bildet einen gezackten Krater mit eingebetteten Splittern.
static func _sternriss(k: MeshKit) -> void:
	var rng := _zufall(99431)
	var rand := _umriss(rng, 149, 129, 24, 0.29)
	_platte(k, Color("434e50"), rand, -7, 34, 2)
	_platte(k, TIEFE, _umriss(rng, 102, 91, 20, 0.24), -24, 21, 2)
	var ziele: Array[Vector2] = [
		Vector2(451, 33), Vector2(312, 311), Vector2(28, 416),
		Vector2(-288, 327), Vector2(-451, -61),
		Vector2(-172, -416), Vector2(279, -319)
	]
	for i: int in range(7):
		var ziel: Vector2 = ziele[i]
		var tangente: Vector2 = ziel.normalized()
		var normal := Vector2(-tangente.y, tangente.x)
		var p := PackedVector2Array()
		for j: int in range(7):
			var f: float = j / 6.0
			var versatz: float = rng.randf_range(-25, 25) if j > 0 and j < 6 else 0.0
			p.push_back(ziel * f + normal * versatz)
		_riss(k, p, rng.randf_range(26, 42), i == 1 or i == 5)
		var q := PackedVector2Array([
			p[3], p[3] + normal * 39 + tangente * 23,
			p[3] + normal * 54 + tangente * 54,
			p[3] + normal * 89 + tangente * 73
		])
		_riss(k, q, 13)
		var l := PackedVector3Array()
		var r := PackedVector3Array()
		for j: int in range(4):
			var v: Vector2 = tangente * (125 - j * 27)
			var span: float = 27 - j * 5
			var a: Vector2 = v - normal * span
			var b: Vector2 = v + normal * span
			l.push_back(Vector3(a.x, a.y, -16 - j * 16))
			r.push_back(Vector3(b.x, b.y, -13 - j * 17))
		k.mat(ALU if i % 2 == 0 else BLECH, 0.63, 0.51)
		_band(k, l, r, Vector3(0, 0, 17))
	_licht(k, KALT, PackedVector3Array([
		Vector3(-31, 12, -32), Vector3(-8, -8, -35),
		Vector3(19, -5, -34), Vector3(31, 16, -33)
	]), 6, 0.56)


## Die Schiene verbindet beide Endhalter und die beschädigte mittlere
## Schelle. Jede Leitung steckt mindestens in der linken Klemmleiste.
static func _kabelbaum(k: MeshKit) -> void:
	var rng := _zufall(62811)
	var farben: Array[Color] = [
		Color("a84336"), Color("c39a42"), Color("355f80"),
		Color("242e33"), Color("558377"), Color("b7b3a0")
	]
	_kasten(k, DUNKEL, Vector3(0, -15, 0), Vector3(1230, 30, 380), 7)
	_kasten(k, BLECH, Vector3(-31, -42, 0), Vector3(1130, 39, 316), 6)
	for x: float in [-509.0, 486.0]:
		_kasten(k, STAHL, Vector3(x, -76, 0), Vector3(85, 60, 349), 8)
		for z: float in [-149.0, 149.0]:
			_niete(k, Vector3(x, -104, z), Vector3.DOWN, 10)
	_kasten(k, DUNKEL, Vector3(-113, -82, 0), Vector3(87, 67, 315), 5)
	for i: int in range(6):
		var z: float = -125 + i * 50
		var r: float = 12 if i == 3 else 10
		var y: float = -382 - i * 32
		var p := PackedVector3Array([
			Vector3(-525, -74, z),
			Vector3(-470, -126, z),
			Vector3(-354, -166 - i * 7, z + 3),
			Vector3(-245, -155 - i * 6, z - 5),
			Vector3(-132, -97, z),
			Vector3(-68, -164, z + 3),
			Vector3(32 + i * 8, y + 113, z + 7),
			Vector3(139 + i * 9, y, z - 5)
		])
		if i == 0 or i == 5:
			p.push_back(Vector3(267, y + 25, z))
			p.push_back(Vector3(389, -228, z - 5))
			p.push_back(Vector3(489, -77, z))
		else:
			p.push_back(Vector3(178 + i * 11, y - 51, z + 12))
		_leitung(k, farben[i], MeshKit.smooth_points(p, 3), r)
		if i != 0 and i != 5:
			var ende: Vector3 = p[p.size() - 1]
			var drahtende := ende + Vector3(33, -27 - i * 4, rng.randf_range(-9, 9))
			_leitung(k, KUPFER, PackedVector3Array([ende - Vector3(4, -4, 0), drahtende]), 6, 7)
			for j: int in range(3):
				_leitung(k, KUPFER, PackedVector3Array([
					drahtende - Vector3(3, -3, 0),
					drahtende + Vector3(13 + j * 4, -10, j * 5 - 5),
					drahtende + Vector3(23 + j * 5, -22 - j * 6, j * 9 - 8)
				]), 2.5, 5)
	# Abgeknickte äußere Schellenhälften.
	for s: float in [-1.0, 1.0]:
		_leitung(k, ALU, PackedVector3Array([
			Vector3(-114, -89, s * 140),
			Vector3(-113, -131, s * 147),
			Vector3(-96, -171, s * 137),
			Vector3(-66, -188, s * 117)
		]), 9)
	# Kurzer geplatzter Schutzschlauch am festen Ende.
	k.push_dir(Vector3(-491, -91, 25), Vector3(1, -0.75, 0))
	k.mat(GUMMI_FARBE(), 0.08, 0.82)
	k.lathe(PackedVector2Array([
		Vector2(23, -39), Vector2(23, 39), Vector2(14, 39),
		Vector2(14, -39), Vector2(23, -39)
	]), 12).pop()


static func GUMMI_FARBE() -> Color:
	return Color("252e2f")


## Die abgerissenen Stränge bleiben über die rückwärtige Kabelrinne verbunden.
static func _kabelabriss(k: MeshKit) -> void:
	var rng := _zufall(98101)
	var farben: Array[Color] = [
		Color("a43e32"), Color("315a76"), Color("b68b37"), Color("38423d")
	]
	var rand := PackedVector2Array([
		Vector2(-540, -114), Vector2(-477, -137), Vector2(-75, -122),
		Vector2(11, -105), Vector2(119, -136), Vector2(527, -115),
		Vector2(540, 80), Vector2(451, 120), Vector2(18, 106),
		Vector2(-86, 128), Vector2(-482, 109)
	])
	_platte(k, DUNKEL, rand, -3, 26, 3)
	for s: float in [-1.0, 1.0]:
		_kasten(k, STAHL, Vector3(s * 425, 0, -32), Vector3(127, 231, 54), 7)
		_kasten(k, BLECH, Vector3(s * 291, 0, -35), Vector3(45, 205, 59), 5)
		for y: float in [-92.0, 92.0]:
			_niete(k, Vector3(s * 426, y, -57), Vector3.FORWARD, 9)
		for i: int in range(4):
			var y: float = -66 + i * 44
			var endy: float = y + s * (84 + i * 13)
			var x: float = s * (62 + i * 9)
			var p := PackedVector3Array([
				Vector3(s * 487, y, -51),
				Vector3(s * 380, y, -72),
				Vector3(s * 290, y, -57),
				Vector3(s * 201, y + s * 16, -83),
				Vector3(s * 139, endy * 0.71, -106),
				Vector3(x, endy, -116)
			])
			_leitung(k, farben[i], MeshKit.smooth_points(p, 3), 13)
			var fin: Vector3 = p[p.size() - 1]
			var axe := Vector3(-s, s * 0.37, -0.15).normalized()
			_stange(k, RUSS, fin - axe * 14, fin + axe * 10, 15, 9)
			var kupferende: Vector3 = fin + axe * 34
			_leitung(k, KUPFER, PackedVector3Array([fin + axe * 5, kupferende]), 7)
			for j: int in range(3):
				var v := Vector3(-s * rng.randf_range(15, 31), rng.randf_range(-9, 11), -j * 5)
				_leitung(k, KUPFER, PackedVector3Array([
					kupferende - axe * 4, kupferende + v * 0.48,
					kupferende + v + Vector3(0, s * j * 2, -3)
				]), 2.6, 5)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Color("43494a"), Vector3(s * 297, 0, -72), Vector3(29, 179, 28), 4)


## Gemeinsame dünne Grundhaut, darauf überlappende mineralische Inseln.
static func _belag(k: MeshKit) -> void:
	var rng := _zufall(71583)
	var rand := _umriss(rng, 835, 570, 60, 0.21)
	k.mat(Color("535a50"), 0.04, 0.94)
	k.push(Vector3(0, 0, 5)).extrude(rand, 10, 0.7).pop()
	var farben: Array[Color] = [
		Color("62695c"), Color("4a5249"), Color("737061"),
		Color("565f54"), Color("676959")
	]
	for i: int in range(21):
		var a: float = rng.randf_range(0, TAU)
		var f: float = sqrt(rng.randf()) * 0.70
		var x: float = cos(a) * 835 * f
		var y: float = sin(a) * 570 * f
		var rx: float = rng.randf_range(54, 173)
		var ry: float = rng.randf_range(28, 102)
		var poly := _umriss(rng, rx, ry, 12, 0.31)
		k.mat(farben[i % 5], 0.03, 0.91)
		k.push(Vector3(x, y, 1.3 + i * 0.075), Vector3(0, 0, rng.randf_range(-35, 35)))
		k.extrude(poly, 10, 0.5).pop()
	for i: int in range(8):
		var x: float = -481 + i * 133
		var y: float = rng.randf_range(-103, 170)
		var p := PackedVector2Array([
			Vector2(x, y + 99), Vector2(x + 6, y + 26),
			Vector2(x - 11, y - 54), Vector2(x - 3, y - 119),
			Vector2(x - 17, y - 186)
		])
		_spur(k, p, _breiten(5, 26, 5), 1.1 + i * 0.05, 10, Color("444d43"))
	for i: int in range(11):
		var a: float = rng.randf_range(0, TAU)
		var r: float = rng.randf_range(0.39, 0.69)
		var p := Vector3(cos(a) * 835 * r, sin(a) * 570 * r, 0)
		_korn(k, Color("7a7867"), p, Vector3(rng.randf_range(9, 26), rng.randf_range(8, 17), 4), 6, 4)


## Die flache Staubkruste ist ein zusammenhängender Körper.
## Die gekräuselten Rippen und die eingesunkenen Splitter greifen hinein.
static func _staubbett(k: MeshKit) -> void:
	var rng := _zufall(88817)
	var rand := _umriss(rng, 755, 560, 56, 0.19)
	_flach(k, Color("5c6058"), rand, 6, 12, 1)
	for i: int in range(13):
		var z: float = -383 + i * 63
		var breite: float = 615 * sqrt(maxf(0.15, 1.0 - pow(z / 510.0, 2)))
		var p := PackedVector3Array()
		var rad := PackedFloat32Array()
		for j: int in range(12):
			var f: float = j / 11.0
			var x: float = lerpf(-breite, breite, f)
			var zz: float = z + sin(f * 7.2 + i * 0.37) * 24 + rng.randf_range(-6, 6)
			p.push_back(Vector3(x, 11 + rng.randf_range(-1, 2), zz))
			rad.push_back(5 + sin(f * PI) * rng.randf_range(6, 12))
		k.mat(Color("777567") if i % 3 else Color("696c60"), 0.02, 0.94)
		k.tube(p, 10, 7, true, rad)
	for i: int in range(19):
		var a: float = rng.randf_range(0, TAU)
		var f: float = rng.randf_range(0.18, 0.73)
		var x: float = cos(a) * 755 * f
		var z: float = sin(a) * 560 * f
		k.push(Vector3(x, 14, z), Vector3(0, rng.randf_range(0, 180), 0))
		var poly := _umriss(rng, rng.randf_range(12, 39), rng.randf_range(8, 21), 7, 0.32)
		var h: float = 31 if i == 0 else rng.randf_range(12, 25)
		k.mat(STAHL if i % 4 == 0 else Color("89816c"), 0.23, 0.78)
		k.push(Vector3(0, (h - 12) * 0.5, 0), Vector3(90, 0, 0))
		k.extrude(poly, h, 1).pop().pop()


# ---------------------------------------------------------------------------
# Tanker – Salz und Gezeiten
# ---------------------------------------------------------------------------

## Mehrere unterschiedlich hohe Säume sitzen auf derselben Schlickhaut.
## Die dünnen Salzfächer entspringen jeweils einem gemeinsamen Kristallfuß.
static func _pegelrand(k: MeshKit) -> void:
	var rng := _zufall(41733)
	var rand := PackedVector2Array()
	var oben := PackedVector2Array()
	var unten := PackedVector2Array()
	for i: int in range(37):
		var x: float = -1140 + i * 2280.0 / 36.0
		var mitte: float = sin(i * 0.33) * 19 + cos(i * 0.71) * 9
		var yo: float = mitte + rng.randf_range(84, 150)
		var yu: float = mitte - rng.randf_range(92, 151)
		oben.push_back(Vector2(x, yo))
		unten.push_back(Vector2(x, yu))
		rand.push_back(Vector2(x, yo))
	for i: int in range(36, -1, -1):
		rand.push_back(unten[i])
	_platte(k, SCHLICK, rand, -3, 26, 2)
	for j: int in range(4):
		var p := PackedVector3Array()
		var rad := PackedFloat32Array()
		for i: int in range(37):
			var x: float = -1124 + i * 2248.0 / 36.0
			var y: float = -68 + j * 45 + sin(i * 0.33) * 19 + cos(i * 0.71) * 9
			p.push_back(Vector3(x, y + rng.randf_range(-5, 5), -16 - j * 1.4))
			rad.push_back(rng.randf_range(8, 13))
		k.mat(SALZ if j % 2 else SALZGRUEN, 0.08, 0.19)
		k.tube(p, 10, 7, true, rad)
	for i: int in range(7):
		var x: float = -932 + i * 308 + rng.randf_range(-39, 39)
		var y: float = -33 + sin(i * 1.93) * 35
		_glas(k, SALZGRUEN, Vector3(x, y, -23), Vector3(40, 29, 22), 8, 4)
		for j: int in range(5):
			var a: float = -54 + j * 27
			k.push(Vector3(x, y, -27), Vector3(0, 0, a))
			var h: float = rng.randf_range(52, 94)
			k.mat(SALZHELL if j % 2 else SALZ, 0.09, 0.18)
			k.push(Vector3(0, h * 0.42, -12), Vector3(-22, 0, 0))
			k.extrude(PackedVector2Array([
				Vector2(-7, -h * 0.5), Vector2(8, -h * 0.5),
				Vector2(15, h * 0.28), Vector2(5, h * 0.5),
				Vector2(-12, h * 0.39)
			]), 13, 1.5).pop().pop()
	for i: int in range(5):
		var x: float = -807 + i * 393
		var y: float = sin((x + 1124) / 62.44 * 0.33) * 19
		_licht(k, FLUT, PackedVector3Array([
			Vector3(x - 55, y, -15), Vector3(x - 12, y + 6, -17),
			Vector3(x + 17, y - 3, -16), Vector3(x + 61, y, -15)
		]), 4.5, 0.63)


## Drei unvollständige, gestaffelte Salzterrassen mit gemeinsamem Riffkern.
## Ihre Querschnitte sind geschlossen, die Kehlen folgen den inneren Kanten.
static func _salzriff(k: MeshKit) -> void:
	var rng := _zufall(72517)
	_wurzel(k, rng, 2620, 1530, 243, Color("789a86"))
	# Der mittlere Kalkstock trägt alle drei auskragenden Saumriffe.
	var u := PackedVector3Array()
	var o := PackedVector3Array()
	for i: int in range(36):
		var a: float = TAU * i / 36.0
		var f: float = rng.randf_range(0.84, 1.0)
		u.push_back(Vector3(cos(a) * 2260 * f, 100, sin(a) * 1280 * f))
		o.push_back(Vector3(cos(a) * 1320 * f, 1550 + rng.randf_range(-130, 120), sin(a) * 728 * f))
	k.mat(SALZGRUEN, 0.12, 0.23)
	_scholle(k, u, o)
	for j: int in range(3):
		var rx: float = 2840 - j * 472
		var rz: float = 1730 - j * 277
		var basis: float = 253 + j * 560
		var start: float = -2.94 + j * 0.32
		var umfang: float = 5.16 - j * 0.21
		var kehle := PackedVector3Array()
		var lippe := PackedVector3Array()
		for i: int in range(38):
			var t: float = i / 37.0
			var a: float = start + umfang * t
			var f: float = 0.975 + 0.018 * sin(a * 7 + j)
			var y: float = basis + 112 * sin(a * 2.0 + j) + 35 * cos(a * 9)
			kehle.push_back(Vector3(cos(a) * rx * f * 0.71, y + 71, sin(a) * rz * f * 0.71))
			lippe.push_back(Vector3(cos(a) * rx * f, y + 163, sin(a) * rz * f))
		for i: int in range(37):
			var a: Vector3 = lippe[i]
			var b: Vector3 = lippe[i + 1]
			var ia: Vector3 = kehle[i]
			var ib: Vector3 = kehle[i + 1]
			var t: Vector3 = (b - a).normalized() * 14
			var l := PackedVector3Array([ia - t, ib + t])
			var r := PackedVector3Array([a - t, b + t])
			k.mat(SALZ if (i + j) % 4 else SALZHELL, 0.1, 0.19)
			_band(k, l, r, Vector3(0, 168, 0))
		k.mat(SALZHELL, 0.08, 0.16).tube(lippe, 57, 8)
		_licht(k, FLUT, kehle, 26, 0.73)
		for i: int in range(1, 37, 3):
			var p: Vector3 = lippe[i]
			var h: float = rng.randf_range(140, 324)
			var inclinaison := Vector3(rng.randf_range(-0.25, 0.25), 1, rng.randf_range(-0.21, 0.21)).normalized()
			k.mat(SALZGRUEN if i % 2 else SALZHELL, 0.1, 0.15)
			k.push_dir(p + inclinaison * (h * 0.5 - 35), inclinaison)
			k.lathe(PackedVector2Array([
				Vector2(0, -h * 0.5), Vector2(72, -h * 0.5),
				Vector2(87, h * 0.14), Vector2(47, h * 0.4),
				Vector2(19, h * 0.5), Vector2(0, h * 0.5)
			]), 7).pop()
	# Hochstehender gebrochener Fächer am inneren Riff.
	for i: int in range(7):
		var x: float = -480 + i * 154
		var h: float = 382 + 154 * sin(i * PI / 6.0)
		k.push(Vector3(x, 1508, 12), Vector3(0, 0, (3 - i) * 7))
		k.mat(SALZHELL if i % 2 else SALZGRUEN, 0.1, 0.17)
		k.extrude(PackedVector2Array([
			Vector2(-66, -84), Vector2(79, -84),
			Vector2(109, h * 0.76), Vector2(51, h),
			Vector2(-33, h * 0.95), Vector2(-100, h * 0.70)
		]), 177, 6).pop()


# ---------------------------------------------------------------------------
# Containerträger – gefaltete Frachträume
# ---------------------------------------------------------------------------

## Ein geknickter, geschlossener Frachtrahmen mit ausgesparter Mitte.
static func _frachtrahmen(k: MeshKit, w: float, h: float, rand: float, tiefe: float, c: Color) -> void:
	var a := PackedVector2Array([
		Vector2(-w * 0.50, -h * 0.42), Vector2(-w * 0.41, -h * 0.50),
		Vector2(w * 0.44, -h * 0.48), Vector2(w * 0.50, -h * 0.37),
		Vector2(w * 0.48, h * 0.43), Vector2(w * 0.37, h * 0.50),
		Vector2(-w * 0.42, h * 0.48), Vector2(-w * 0.49, h * 0.35)
	])
	var b := PackedVector2Array()
	for v: Vector2 in a:
		b.push_back(Vector2(v.x * (1.0 - 2.0 * rand / w), v.y * (1.0 - 2.0 * rand / h)))
	k.mat(c, 0.58, 0.43).frame(a, b, tiefe)


## Die zurückspringenden Frachtrahmen greifen über Ecklaschen ineinander.
static func _falte(k: MeshKit) -> void:
	var rng := _zufall(63194)
	var rand := PackedVector2Array([
		Vector2(-470, -313), Vector2(-378, -415), Vector2(308, -393),
		Vector2(453, -297), Vector2(470, 307), Vector2(359, 415),
		Vector2(-392, 380), Vector2(-455, 271)
	])
	_platte(k, Color("34464c"), rand, -5, 30, 3)
	for i: int in range(5):
		var f: float = pow(0.735, i)
		var w: float = 892 * f
		var h: float = 770 * f
		var z: float = -32 - i * 36
		var x: float = i * 17
		var y: float = i * 5
		k.push(Vector3(x, y, z), Vector3(0, 0, i * 2.8 - 3))
		_frachtrahmen(k, w, h, 50 * f + 12, 55, OCKER if i % 2 == 0 else FRACHT)
		var a := PackedVector3Array([
			Vector3(-w * 0.445, -h * 0.36, -23),
			Vector3(-w * 0.375, -h * 0.441, -23),
			Vector3(w * 0.40, -h * 0.422, -23)
		])
		_licht(k, FALZ, a, 4.5 + f * 2, 0.68)
		# Eine wiederholte Verriegelung mit kleinerem Maßstab.
		var ecke := Vector3(w * 0.423, h * 0.334, -25)
		_kasten(k, STAHL, ecke, Vector3(67 * f + 12, 110 * f + 12, 25), 3)
		_stange(k, MESSING, ecke + Vector3(0, -39 * f, -11), ecke + Vector3(0, 41 * f, -11), 7 * f + 3, 8)
		_kasten(k, ALU, ecke + Vector3(-13 * f, 0, -17), Vector3(35 * f + 10, 11, 12), 2)
		k.pop()
		if i > 0:
			var vor: float = pow(0.735, i - 1)
			for s: float in [-1.0, 1.0]:
				var p := Vector3((i - 1) * 17, s * 350 * vor, z + 36)
				var q := Vector3(x, y + s * 350 * f, z)
				_stange(k, Color("9b7840"), p, q, 17 * f + 7, 8)
	for i: int in range(7):
		var y: float = -240 + i * 77
		_kasten(k, Color("54676a"), Vector3(-357 + rng.randf_range(-5, 5), y, -21), Vector3(137, 19, 24), 3)


## Die Schachtel hat offene Türdurchgänge statt massiver dunkler Flächen.
## Eckholme und gefaltete Seitenwände verbinden alle Maßstabsebenen.
static func _schachtel(k: MeshKit) -> void:
	var rng := _zufall(51309)
	_wurzel(k, rng, 2150, 1520, 238, Color("4b5553"))
	var farben: Array[Color] = [
		Color("876137"), Color("47717e"), Color("b47736"),
		Color("537a78"), Color("b69350")
	]
	var zentren: Array[Vector3] = []
	var breiten: Array[float] = []
	var hoehen: Array[float] = []
	for i: int in range(5):
		var f: float = pow(0.756, i)
		var w: float = 4480 * f
		var h: float = 3800 * f
		var p := Vector3(i * 125 - 43, 1970 - i * 128, -1320 + i * 646)
		zentren.push_back(p)
		breiten.push_back(w)
		hoehen.push_back(h)
		k.push(p)
		_frachtrahmen(k, w, h, 162 * f + 54, 246, farben[i])
		# Mehrfach umgelegte Falzkante in der geöffneten Tür.
		var kante := PackedVector3Array([
			Vector3(-w * 0.458, -h * 0.36, -111),
			Vector3(-w * 0.38, -h * 0.451, -111),
			Vector3(w * 0.406, -h * 0.434, -111),
			Vector3(w * 0.456, -h * 0.331, -111),
			Vector3(w * 0.44, h * 0.389, -111)
		])
		_licht(k, FALZ, kante, 15 + f * 9, 0.75)
		for s: float in [-1.0, 1.0]:
			var x: float = s * (w * 0.475 - 44 * f)
			_stange(k, STAHL, Vector3(x, -h * 0.32, -122), Vector3(x, h * 0.29, -122), 23 * f + 12, 10)
			for sy: float in [-1.0, 1.0]:
				_kasten(k, ALU, Vector3(x, sy * h * 0.247, -126), Vector3(96 * f + 26, 73 * f + 22, 76), 7)
				_niete(k, Vector3(x, sy * h * 0.247, -162), Vector3.FORWARD, 13)
			_kasten(k, GELB_FARBE(), Vector3(x - s * 46 * f, -h * 0.06, -155), Vector3(166 * f + 38, 43 * f + 13, 54), 5)
		k.pop()
	# Vier gefaltete Seitenflächen mit freien Durchblicken.
	for i: int in range(4):
		var a: Vector3 = zentren[i]
		var b: Vector3 = zentren[i + 1]
		for s: float in [-1.0, 1.0]:
			var l := PackedVector3Array()
			var r := PackedVector3Array()
			for j: int in range(5):
				var t: float = j / 4.0
				var p: Vector3 = a.lerp(b, t)
				var w: float = lerpf(breiten[i], breiten[i + 1], t)
				var h: float = lerpf(hoehen[i], hoehen[i + 1], t)
				var x: float = p.x + s * (w * 0.463 + (43 if j % 2 else 0))
				l.push_back(Vector3(x, p.y - h * 0.327, p.z))
				r.push_back(Vector3(x, p.y + h * 0.315, p.z))
			k.mat(farben[(i + 1) % 5], 0.52, 0.51)
			_band(k, l, r, Vector3(76, 0, 0))
			for sy: float in [-1.0, 1.0]:
				var pa := a + Vector3(s * breiten[i] * 0.435, sy * hoehen[i] * 0.373, 0)
				var pb := b + Vector3(s * breiten[i + 1] * 0.435, sy * hoehen[i + 1] * 0.373, 0)
				_stange(k, OCKER, pa, pb, 58, 8)
	# Die äußerste Schwelle ist bis in den Wurzelkörper abgestützt.
	for x: float in [-1420.0, -480.0, 480.0, 1420.0]:
		_kasten(k, EISEN_FARBE(), Vector3(x, 171, -1178), Vector3(224, 370, 394), 16)
	# Unregelmäßig aufgerissene obere Containerhaut.
	for i: int in range(9):
		var x: float = -1400 + i * 345
		var h: float = rng.randf_range(105, 204)
		k.push(Vector3(x, 3745, -1290), Vector3(0, 0, rng.randf_range(-9, 9)))
		k.mat(farben[i % 5], 0.54, 0.54)
		k.extrude(PackedVector2Array([
			Vector2(-122, -127), Vector2(127, -117), Vector2(109, h * 0.63),
			Vector2(24, h), Vector2(-47, h * 0.68), Vector2(-111, h * 0.8)
		]), 139, 5).pop()


static func GELB_FARBE() -> Color:
	return Color("c08c39")


static func EISEN_FARBE() -> Color:
	return Color("414d50")


# ---------------------------------------------------------------------------
# Bergungsschiff – eingefangener Akkord
# ---------------------------------------------------------------------------

## Die fünf frei auslaufenden Bögen stecken in einer gemeinsamen
## angeschlagenen Grundplatte. Quersaiten verbinden benachbarte Bögen.
static func _klangbogen(k: MeshKit) -> void:
	var rng := _zufall(91763)
	var rand := PackedVector2Array([
		Vector2(-780, -441), Vector2(-701, -571), Vector2(-399, -595),
		Vector2(-215, -549), Vector2(-39, -578), Vector2(191, -513),
		Vector2(464, -552), Vector2(709, -482), Vector2(778, -371),
		Vector2(711, -229), Vector2(328, -239), Vector2(-5, -271),
		Vector2(-357, -228), Vector2(-668, -244)
	])
	_platte(k, Color("553f46"), rand, -9, 38, 4)
	_kasten(k, DUNKEL, Vector3(-14, -392, -49), Vector3(1349, 164, 69), 11)
	var boegen: Array[PackedVector3Array] = []
	for i: int in range(5):
		var x: float = -595 + i * 240
		var h: float = 866 - i * 106
		var ausladung: float = 327 - i * 40
		var p := PackedVector3Array()
		var rad := PackedFloat32Array()
		for j: int in range(22):
			var t: float = j / 21.0
			var xx: float = x + sin(t * PI * 0.94) * (129 + i * 8) + t * 137
			var yy: float = -355 + h * sin(t * 1.88)
			var zz: float = -70 - ausladung * sin(t * PI * 0.79)
			p.push_back(Vector3(xx, yy, zz))
			rad.push_back(24 - t * 12 + sin(t * PI) * 5)
		boegen.push_back(p)
		k.mat(ROSSMETALL if i % 2 == 0 else Color("99606d"), 0.79, 0.32)
		k.tube(p, 20, 10, true, rad)
		_kasten(k, KUPFER, Vector3(x, -357, -75), Vector3(95, 119, 70), 10)
		_niete(k, Vector3(x, -383, -108), Vector3.FORWARD, 13)
		# Der eingeschnürte Endbeschlag hat mehrere gedrehte Durchmesser.
		var ende: Vector3 = p[21]
		var dir: Vector3 = (ende - p[20]).normalized()
		k.mat(MESSING, 0.77, 0.35).push_dir(ende, dir)
		k.lathe(PackedVector2Array([
			Vector2(0, -30), Vector2(18, -30), Vector2(19, -13),
			Vector2(11, -6), Vector2(11, 13), Vector2(21, 19),
			Vector2(20, 34), Vector2(0, 34)
		]), 10).pop()
		var kerbe := PackedVector3Array()
		for j: int in range(3, 10):
			kerbe.push_back(p[j] + Vector3(0, 0, 20))
		_licht(k, KLANG, kerbe, 5, 0.57)
	for i: int in range(4):
		var a: PackedVector3Array = boegen[i]
		var b: PackedVector3Array = boegen[i + 1]
		for j: int in [7, 12, 17]:
			var mitte: Vector3 = a[j].lerp(b[j], 0.5)
			mitte.y += rng.randf_range(-6, 6)
			k.mat(Color("ca9b9f"), 0.81, 0.29)
			k.tube(PackedVector3Array([a[j], mitte, b[j]]), 3.5, 6)
	# Abgebrochene sechste Aufnahme.
	_stange(k, ROSSMETALL, Vector3(598, -371, -63), Vector3(660, -270, -157), 22, 10)
	_stange(k, ALU, Vector3(654, -279, -148), Vector3(674, -254, -169), 13, 9)


## Die Gabeln verzweigen sich aus einem gemeinsamen metallischen Rücken.
## Jede Gabel hat einen massiven Schaft und einen geschlossenen U-Bogen.
static func _gabelkranz(k: MeshKit) -> void:
	var rng := _zufall(45103)
	_wurzel(k, rng, 1890, 1120, 291, Color("654951"))
	var ruecken := PackedVector3Array()
	for i: int in range(17):
		var t: float = i / 16.0
		ruecken.push_back(Vector3(-1580 + 3160 * t, 239 + 277 * sin(t * PI), 91 * sin(t * 5)))
	k.mat(Color("835866"), 0.72, 0.42).tube(ruecken, 194, 12)
	for i: int in range(7):
		var f: float = (i - 3) / 3.0
		var x: float = f * 1375
		var y: float = 324 + 151 * (1.0 - absf(f))
		var z: float = sin(i * 2.33) * 83
		var h: float = 2990 - absf(f) * 950 + rng.randf_range(-95, 75)
		var winkel: float = -f * 22
		var tiefe: float = rng.randf_range(-13, 13)
		k.push(Vector3(x, y, z), Vector3(tiefe, 0, winkel))
		var stamm: float = h * 0.34
		var halbe: float = rng.randf_range(147, 195)
		# Gedrehter, eingeschnürter Wurzelstock.
		k.mat(Color("9e6875"), 0.78, 0.35)
		k.lathe(PackedVector2Array([
			Vector2(0, -155), Vector2(141, -155), Vector2(152, 15),
			Vector2(96, 216), Vector2(72, stamm - 164),
			Vector2(106, stamm - 43), Vector2(103, stamm + 58),
			Vector2(0, stamm + 58)
		]), 13)
		var p := PackedVector3Array()
		var rad := PackedFloat32Array()
		for j: int in range(9):
			var t: float = j / 8.0
			p.push_back(Vector3(-halbe - sin(t * PI) * 21, lerpf(h, stamm + halbe, t), -26 * sin(t * PI)))
			rad.push_back(47 + t * 21)
		for j: int in range(1, 13):
			var a: float = PI + PI * j / 12.0
			p.push_back(Vector3(cos(a) * halbe, stamm + halbe + sin(a) * halbe, 0))
			rad.push_back(69)
		for j: int in range(1, 9):
			var t: float = j / 8.0
			p.push_back(Vector3(halbe + sin(t * PI) * 23, lerpf(stamm + halbe, h - 53 * (i % 3), t), 25 * sin(t * PI)))
			rad.push_back(68 - t * 21)
		k.mat(ROSSMETALL if i % 2 else Color("ad7a80"), 0.82, 0.31)
		k.tube(p, 62, 12, true, rad)
		var kehle := PackedVector3Array()
		for j: int in range(9, 20):
			var q: Vector3 = p[j]
			q.z -= 61
			kehle.push_back(q)
		_licht(k, KLANG, kehle, 12, 0.79)
		for s: float in [-1.0, 1.0]:
			var ende: Vector3 = p[0] if s < 0 else p[p.size() - 1]
			k.mat(MESSING, 0.72, 0.38)
			k.push(ende + Vector3(0, -34, 0))
			k.lathe(PackedVector2Array([
				Vector2(0, -72), Vector2(56, -72), Vector2(61, -39),
				Vector2(48, -12), Vector2(53, 12), Vector2(49, 62),
				Vector2(0, 62)
			]), 12).pop()
		# Umlaufender Spannring und drei Verriegelungsstifte.
		k.mat(KUPFER, 0.78, 0.34)
		k.push(Vector3(0, 164, 0)).torus(111, 22, 16, 7).pop()
		for j: int in range(3):
			var a: float = TAU * j / 3.0
			var n := Vector3(cos(a), 0, sin(a))
			_stange(k, ALU, n * 79 + Vector3(0, 171, 0), n * 137 + Vector3(0, 171, 0), 17, 8)
		k.pop()
	# Seitlich herausgerissene Resonanzspäne am Fuß des Kranzes.
	for i: int in range(12):
		var a: float = TAU * i / 12.0
		var p := Vector3(cos(a) * 1420, 114, sin(a) * 820)
		var q := p + Vector3(cos(a) * 315, rng.randf_range(228, 651), sin(a) * 325)
		_stange(k, ROSSMETALL, p, q, 41, 8)


# ---------------------------------------------------------------------------
# Geologieschiff – vorausgeeilte Sedimente
# ---------------------------------------------------------------------------

## Die Seiten des Schichtbuchs stecken mit ihren Wurzeln im selben Block.
## Die obere Scholle trägt einen mineralischen Negativabdruck des Teesiebs.
static func _schichtbuch(k: MeshKit) -> void:
	var rng := _zufall(37103)
	var farben: Array[Color] = [
		Color("645b70"), Color("877b92"), Color("a094a6"),
		Color("74677d"), Color("93899c")
	]
	var basis := _umriss(rng, 595, 430, 28, 0.14)
	_flach(k, Color("5f566b"), basis, 47, 94, 4)
	# Gestauchter Buchrücken.
	_kasten(k, GESTEIN, Vector3(-382, 118, 0), Vector3(246, 145, 643), 17)
	for i: int in range(7):
		var winkel: float = 3 + i * 5.1
		var laenge: float = 918 - i * 28
		var tiefe: float = 674 - i * 23
		var y: float = 83 + i * 13
		var poly := PackedVector2Array([
			Vector2(-51, -tiefe * 0.38), Vector2(71, -tiefe * 0.48),
			Vector2(laenge * 0.46, -tiefe * 0.45),
			Vector2(laenge * 0.71, -tiefe * 0.51),
			Vector2(laenge * 0.89, -tiefe * 0.39),
			Vector2(laenge, -tiefe * 0.19),
			Vector2(laenge * 0.96, tiefe * 0.05),
			Vector2(laenge * 0.99, tiefe * 0.28),
			Vector2(laenge * 0.88, tiefe * 0.48),
			Vector2(laenge * 0.45, tiefe * 0.43),
			Vector2(laenge * 0.23, tiefe * 0.49),
			Vector2(-43, tiefe * 0.35)
		])
		k.push(Vector3(-417, y, 0), Vector3(0, 0, winkel))
		_flach(k, farben[i % 5], poly, 0, 29 + i, 3)
		# Kleine kristalline Spalten am vorderen Schichtrand.
		var p := PackedVector3Array()
		for j: int in range(6):
			var x: float = 107 + j * laenge * 0.129
			p.push_back(Vector3(x, -12, -tiefe * (0.413 + sin(j * 1.6) * 0.016)))
		_licht(k, MINERAL, p, 6, 0.56 + i * 0.035)
		for j: int in range(3):
			var x: float = rng.randf_range(125, laenge * 0.74)
			var z: float = rng.randf_range(-tiefe * 0.31, tiefe * 0.31)
			_korn(k, farben[(i + 2) % 5], Vector3(x, 13, z), Vector3(30, 12, 18), 6, 4)
		if i == 6:
			_siebabdruck(k, Vector3(382, 18, 24))
		k.pop()
	# Abgeplatzte Schollen vor dem aufgeschlagenen Block.
	for i: int in range(7):
		var x: float = -260 + i * 101
		var z: float = 285 + sin(i * 2) * 43
		k.push(Vector3(x, 85, z), Vector3(0, i * 23, 0))
		var split := _umriss(rng, 75, 46, 8, 0.32)
		_flach(k, farben[i % 5], split, 7, 37, 2)
		k.pop()


static func _siebabdruck(k: MeshKit, p: Vector3) -> void:
	k.push(p, Vector3(0, -14, 0))
	k.mat(Color("51475e"), 0.13, 0.76)
	k.push(Vector3(0, 0, 0)).cyl(115, 14, 20, 3).pop()
	k.mat(Color("a59aac"), 0.2, 0.63)
	k.push(Vector3(0, 7, 0)).torus(108, 8, 22, 6).pop()
	# Das Gitter liegt als flaches Relief im dunklen Abdruck.
	for i: int in range(-3, 4):
		var d: float = i * 26
		var l: float = sqrt(98 * 98 - d * d)
		_stange(k, GESTEIN, Vector3(-l, 7, d), Vector3(l, 7, d), 3.5, 5)
		_stange(k, Color("82768f"), Vector3(d, 9, -l), Vector3(d, 9, l), 3.5, 5)
	k.mat(Color("594f64"), 0.15, 0.7)
	k.tube(PackedVector3Array([
		Vector3(99, 4, 0), Vector3(168, 4, 0),
		Vector3(207, 4, 13), Vector3(265, 4, 11)
	]), 11, 8)
	k.pop()


## Eine Reihe übereinandergreifender, schräg abgelagerter Schichten.
## Die Nieten sind als eigene versteinert wirkende Körper im Deckgestein verankert.
static func _schichtkeil(k: MeshKit) -> void:
	var rng := _zufall(83521)
	_wurzel(k, rng, 1730, 2050, 242, Color("524b5c"))
	var farben: Array[Color] = [
		Color("645a70"), Color("8c8096"), Color("75697d"),
		Color("a49aab"), Color("6b6278"), Color("84738c")
	]
	var umriss := _umriss(rng, 1840, 2140, 40, 0.13)
	var letzte_oben := PackedVector3Array()
	for j: int in range(11):
		var u := PackedVector3Array()
		var o := PackedVector3Array()
		var f: float = 1.0 - j * 0.049
		var mitte_x: float = -j * 29
		var mitte_z: float = j * 31
		var basis: float = 119 + j * 190
		var kehle := PackedVector3Array()
		for i: int in range(umriss.size()):
			var v: Vector2 = umriss[i]
			var unruhe: float = rng.randf_range(-0.024, 0.024)
			var x: float = v.x * (f + unruhe) + mitte_x
			var z: float = v.y * (f + unruhe) + mitte_z
			var neigung: float = 0.12 * x - 0.095 * z
			var tiefe: float = maxf(34, basis + neigung - 38)
			var hoch: float = maxf(145, basis + neigung + 211 + rng.randf_range(-17, 17))
			u.push_back(Vector3(x * 0.992, tiefe, z * 0.992))
			o.push_back(Vector3(x, hoch, z))
			if i >= 20 and i <= 36:
				kehle.push_back(Vector3(x * 0.991, tiefe + 14, z * 0.991))
		k.mat(farben[j % 6], 0.17, 0.78)
		_scholle(k, u, o)
		letzte_oben = o
		if j % 2 == 1:
			_licht(k, MINERAL, kehle, 21, 0.74)
		# Herausgebrochene, unterschiedlich breite Stufen.
		for i: int in range(3):
			var idx: int = (j * 7 + i * 11) % umriss.size()
			var a: Vector3 = u[idx]
			var b: Vector3 = o[idx]
			var p: Vector3 = a.lerp(b, 0.54)
			_korn(k, farben[(j + 2) % 6], p, Vector3(126, 75, 132), 7, 4)
	# Sichtbare Minerallinsen in den vorderen Bruchstufen.
	for i: int in range(9):
		var j: int = 1 + i % 7
		var f: float = 1.0 - j * 0.049
		var a: float = 3.79 + i * 0.22
		var x: float = cos(a) * 1730 * f - j * 29
		var z: float = sin(a) * 2000 * f + j * 31
		var y: float = 119 + j * 190 + x * 0.12 - z * 0.095 + 82
		k.mat(Color("9483bd"), 0.18, 0.24)
		k.push(Vector3(x, y, z), Vector3(0, -i * 13, 7))
		k.ellipsoid(Vector3(212, 77, 152), 10, 6).pop()
	# Gebrochener Deckgrat auf der letzten Scholle.
	var grat := PackedVector3Array()
	for i: int in range(9):
		var x: float = -925 + i * 155
		var z: float = 221 + sin(i * 1.12) * 88
		var y: float = 2215 + 0.12 * x - 0.095 * z
		grat.push_back(Vector3(x, y, z))
	k.mat(Color("978ba0"), 0.23, 0.65).tube(grat, 97, 9)
	for i: int in range(9):
		var p: Vector3 = grat[i]
		var h: float = 103 + rng.randf_range(-18, 31)
		_stange(k, Color("76717f"), p + Vector3(0, 26, 0), p + Vector3(0, h, 0), 46, 10)
		k.mat(Color("aba1aa"), 0.24, 0.67)
		k.push(p + Vector3(0, h, 0))
		k.lathe(PackedVector2Array([
			Vector2(0, -20), Vector2(65, -20), Vector2(68, 5),
			Vector2(51, 27), Vector2(0, 33)
		]), 10).pop()
	# Spitz auslaufende Verwerfung am hohen Ende.
	for i: int in range(5):
		var p: Vector3 = letzte_oben[34 + i]
		var h: float = 235 + 65 * sin(i * PI / 4)
		k.push(p + Vector3(-25, -46, 33), Vector3(0, i * 21, -11))
		k.mat(farben[i], 0.13, 0.76)
		k.extrude(PackedVector2Array([
			Vector2(-87, -79), Vector2(109, -83), Vector2(88, h * 0.67),
			Vector2(31, h), Vector2(-67, h * 0.69)
		]), 174, 4).pop()


# ---------------------------------------------------------------------------
# Vermessungsboot – Glaswetter
# ---------------------------------------------------------------------------

## Eine echte geschlossene Hohlkugel mit getrennter Außen- und Innenhaut.
## Beide Profile enden auf der Drehachse.
static func _hohlperle(k: MeshKit, p: Vector3, r: float, wand: float, c: Color, seiten: int = 10, ringe: int = 6) -> void:
	var profil := PackedVector2Array()
	var innen: float = maxf(2.0, r - wand)
	for i: int in range(ringe + 1):
		var a: float = -PI * 0.5 + PI * i / ringe
		var radius: float = 0.0 if i == 0 or i == ringe else cos(a) * r
		profil.push_back(Vector2(radius, sin(a) * r))
	for i: int in range(ringe, -1, -1):
		var a: float = -PI * 0.5 + PI * i / ringe
		var radius: float = 0.0 if i == 0 or i == ringe else cos(a) * innen
		profil.push_back(Vector2(radius, sin(a) * innen))
	k.mat(c, 0.09, 0.14)
	k.push(p).lathe(profil, seiten, 49).pop()


## Die Wolke hängt über eine flache Glaskruste an der Decke.
## Jede Perle überlappt eine benachbarte Kugelwand oder eine Tropfenspur.
static func _glaswolke(k: MeshKit) -> void:
	var rng := _zufall(71627)
	var rand := _umriss(rng, 208, 164, 24, 0.22)
	k.mat(EIS, 0.11, 0.2)
	k.push(Vector3(0, -12, 0), Vector3(90, 0, 0))
	k.extrude(rand, 24, 2).pop()
	var farben: Array[Color] = [WOLKE, EIS, Color("c3dfe9"), Color("e4edf0")]
	var zentren: Array[Vector3] = [
		Vector3(-117, -77, -20), Vector3(3, -87, -37),
		Vector3(120, -91, 9), Vector3(-36, -77, 85),
		Vector3(83, -79, 102), Vector3(-162, -94, 82),
		Vector3(-197, -134, -52), Vector3(-86, -169, -85),
		Vector3(39, -171, -102), Vector3(155, -148, -86),
		Vector3(208, -145, 33), Vector3(-112, -174, 49),
		Vector3(16, -184, 32), Vector3(118, -193, 47),
		Vector3(-3, -240, -33)
	]
	var radien: Array[float] = [
		91, 102, 93, 93, 99, 79, 88, 85,
		97, 83, 77, 90, 96, 81, 69
	]
	for i: int in range(zentren.size()):
		_hohlperle(k, zentren[i], radien[i], 9, farben[i % 4], 9, 5)
	# Feine gläserne Niederschlagsschnüre mit unterschiedlich großen Tropfen.
	for i: int in range(5):
		var idx: int = [6, 7, 14, 13, 10][i]
		var p: Vector3 = zentren[idx]
		var ende := Vector3(p.x + rng.randf_range(-13, 13), -322 - (i % 3) * 22, p.z + 7)
		var start := p + Vector3(0, -radien[idx] + 8, 0)
		k.mat(EIS, 0.09, 0.16)
		k.tube(PackedVector3Array([
			start, start.lerp(ende, 0.57) + Vector3(3, 0, -2), ende
		]), 5.5, 7)
		_glas(k, WOLKE, ende, Vector3(15, 20 if i != 2 else 24, 15), 8, 5)
	# Der schmale Lichtrand liegt zwischen zwei zusammengeschmolzenen Perlen.
	_licht(k, WETTER, PackedVector3Array([
		Vector3(-58, -122, -97), Vector3(-41, -129, -110),
		Vector3(-25, -134, -109), Vector3(-12, -140, -113)
	]), 5.5, 0.58)


## Die Äste sind facettierte, geschlossene Glaskörper mit einem
## schmalen Lichtkern an der rückwärtigen Bruchkante.
static func _glasast(k: MeshKit, punkte: PackedVector3Array, anfang: float, ende: float, c: Color, licht: bool) -> void:
	var rad := PackedFloat32Array()
	for i: int in range(punkte.size()):
		rad.push_back(lerpf(anfang, ende, float(i) / float(punkte.size() - 1)))
	k.mat(c, 0.11, 0.13)
	k.tube(punkte, anfang, 7, true, rad)
	if licht:
		var q := PackedVector3Array()
		for i: int in range(punkte.size()):
			q.push_back(punkte[i] + Vector3(rad[i] * 0.62, 0, rad[i] * 0.58))
		_licht(k, WETTER, q, 3.3, 0.63)


static func _glasblitz(k: MeshKit) -> void:
	var rng := _zufall(56119)
	var haupt := PackedVector3Array([
		Vector3(-252, 402, -23), Vector3(-168, 310, -43),
		Vector3(-193, 250, -71), Vector3(-64, 190, -91),
		Vector3(-87, 111, -115), Vector3(21, 52, -130),
		Vector3(-8, -32, -143), Vector3(105, -75, -128),
		Vector3(69, -174, -93), Vector3(174, -235, -76),
		Vector3(134, -312, -51), Vector3(248, -406, -22)
	])
	# Angeschmolzene Füße mit gezacktem Außenumriss.
	for i: int in [0, 11]:
		var p: Vector3 = haupt[i]
		var poly := _umriss(rng, 58, 36, 14, 0.28)
		k.mat(EIS, 0.09, 0.16)
		k.push(Vector3(p.x, p.y, -13)).extrude(poly, 46, 2).pop()
	_glasast(k, haupt, 24, 16, EIS, true)
	var ziele: Array[Vector3] = [
		Vector3(-333, 159, -38), Vector3(143, 369, -37),
		Vector3(323, 233, -61), Vector3(-327, -110, -49),
		Vector3(330, -49, -32), Vector3(-173, -341, -42),
		Vector3(317, -316, -53)
	]
	var anschluss: Array[int] = [2, 3, 5, 6, 7, 8, 9]
	for i: int in range(ziele.size()):
		var a: Vector3 = haupt[anschluss[i]]
		var b: Vector3 = ziele[i]
		var p := PackedVector3Array([a])
		for j: int in range(1, 5):
			var f: float = j / 5.0
			var v: Vector3 = a.lerp(b, f)
			v.x += rng.randf_range(-25, 25)
			v.y += rng.randf_range(-19, 19)
			v.z += rng.randf_range(-10, 10)
			p.push_back(v)
		p.push_back(b)
		_glasast(k, p, 14, 6, WOLKE if i % 2 else EIS, i == 1 or i == 4)
		var zweig := PackedVector3Array([
			p[2], p[2] + Vector3(-29, 24, -6),
			p[2] + Vector3(-35, 54, 5), p[2] + Vector3(-67, 69, 7)
		])
		_glasast(k, zweig, 8, 4, EIS, false)
		_glas(k, WOLKE, p[3], Vector3(15, 18, 13), 7, 4)
	for i: int in range(1, 11):
		var v: Vector3 = haupt[i]
		_glas(k, Color("d8edf2"), v + Vector3(9, 0, -7), Vector3(14, 18, 14), 8, 5)


## Offene, schraubenförmige Wolkenwalze.
## Ein gemeinsamer Glaskamm trägt die großen Hohlkugeln.
## Kleine Perlen schließen sich entlang der äußeren Windkante an.
static func _wetterring(k: MeshKit) -> void:
	var rng := _zufall(61427)
	_wurzel(k, rng, 827, 537, 174, Color("91b9cc"))
	var p := PackedVector3Array()
	var r := PackedFloat32Array()
	var farben: Array[Color] = [
		WOLKE, Color("b6d6e5"), Color("d5e7ee"), EIS, Color("e5eef0")
	]
	for i: int in range(31):
		var t: float = i / 30.0
		var a: float = -2.68 + t * 5.57
		var x: float = sin(a) * (1000 - 129 * t)
		var y: float = 924 + cos(a) * (703 - 89 * t)
		var z: float = -278 + t * 559 + sin(a * 2.0) * 77
		p.push_back(Vector3(x, y, z))
		r.push_back(91 + 19 * sin(t * PI))
	k.mat(Color("a5ccde"), 0.11, 0.18)
	k.tube(p, 98, 10, true, r)
	# Zwei glasige Stützen verbinden die unteren Spiralenden mit dem Rumpf.
	for idx: int in [0, 1, 29, 30]:
		var q: Vector3 = p[idx]
		var unten := Vector3(q.x * 0.83, 83, q.z * 0.81)
		k.mat(EIS, 0.09, 0.19)
		k.tube(PackedVector3Array([
			unten, unten.lerp(q, 0.5) + Vector3(0, 0, 29), q
		]), 103, 9)
	for i: int in range(31):
		var q: Vector3 = p[i]
		var radius: float = rng.randf_range(123, 194)
		if i == 15:
			radius = 213
		var versatz := Vector3(
			rng.randf_range(-28, 28),
			rng.randf_range(-22, 22),
			rng.randf_range(-43, 43)
		)
		_hohlperle(k, q + versatz, radius, 19, farben[i % 5], 10, 6)
		if i % 2 == 0:
			var n := Vector3(q.x, q.y - 924, 0).normalized()
			var klein: float = rng.randf_range(54, 96)
			var kontakt: Vector3 = q + versatz + n * (radius + klein - 28)
			kontakt.z += rng.randf_range(-24, 24)
			_hohlperle(k, kontakt, klein, 12, farben[(i + 2) % 5], 8, 5)
	# Eine unvollständige zweite Windung legt sich schräg um das Auge.
	var innen := PackedVector3Array()
	for i: int in range(15):
		var f: float = i / 14.0
		var a: float = -1.69 + f * 3.68
		var q := Vector3(sin(a) * 723, 929 + cos(a) * 469, -347 + f * 561)
		innen.push_back(q)
	k.mat(Color("c3e1ec"), 0.1, 0.16)
	k.tube(innen, 67, 9)
	for i: int in [0, 4, 8, 12, 14]:
		var q: Vector3 = innen[i]
		var nahe: int = 0
		var abstand: float = INF
		for j: int in range(p.size()):
			var d: float = q.distance_squared_to(p[j])
			if d < abstand:
				abstand = d
				nahe = j
		k.mat(EIS, 0.11, 0.16)
		k.tube(PackedVector3Array([q, q.lerp(p[nahe], 0.5), p[nahe]]), 52, 8)
		_hohlperle(k, q, 101, 14, WOLKE, 9, 5)
	# Leuchtende Rückstände in der Kehle zwischen den beiden Windungen.
	var kehle := PackedVector3Array()
	for i: int in range(3, 12):
		kehle.push_back(innen[i] + Vector3(0, -17, 57))
	_licht(k, WETTER, kehle, 13, 0.67)
	# Ausgezogene Tropfenspur am offenen, dem Heck zugewandten Ende.
	var ende: Vector3 = p[30]
	var schweif := PackedVector3Array([
		ende, ende + Vector3(-117, 41, 77),
		ende + Vector3(-244, 77, 153),
		ende + Vector3(-369, 51, 235),
		ende + Vector3(-473, 19, 311)
	])
	k.mat(EIS, 0.09, 0.14)
	k.tube(schweif, 19, 8, true, PackedFloat32Array([41, 33, 25, 16, 9]))
	for i: int in range(1, schweif.size()):
		var rad: float = 74 - i * 12
		_hohlperle(k, schweif[i], rad, 9, farben[i], 8, 5)

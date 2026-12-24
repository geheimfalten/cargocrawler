extends RefCounted

const GRUEN := Color("426653")
const HELLGRUEN := Color("69836a")
const DUNKELGRUEN := Color("293f38")
const OCKER := Color("ca882c")
const GELB := Color("e5ad39")
const ROT := Color("a13e2d")
const ROST := Color("874c33")
const STAHL := Color("929b99")
const EISEN := Color("515c60")
const GUSS := Color("354145")
const GUMMI := Color("1c2223")
const SCHWARZ := Color("171c1e")
const ELFENBEIN := Color("d9d4b8")
const MESSING := Color("ac8347")
const HOLZ := Color("967044")
const HOLZ_HELL := Color("b18b5c")


static func ids() -> PackedStringArray:
	return [
		"l_spant",
		"l_klemme",
		"l_zurrschiene",
		"l_winde",
		"l_lukenrahmen",
		"l_lukenklappe",
		"l_ladung",
		"m_rohrwand",
		"m_pumpe",
		"m_werkzeugwand"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"l_spant": _spant(k)
		"l_klemme": _klemme(k)
		"l_zurrschiene": _zurrschiene(k)
		"l_winde": _winde(k)
		"l_lukenrahmen": _lukenrahmen(k)
		"l_lukenklappe": _lukenklappe(k)
		"l_ladung": _ladung(k)
		"m_rohrwand": _rohrwand(k)
		"m_pumpe": _pumpe(k)
		"m_werkzeugwand": _werkzeugwand(k)
	return k.recenter()


# Gemeinsame Beschlaege und Profile.

static func _zylinder(k: MeshKit, p: Vector3, achse: Vector3, r: float,
		laenge: float, seiten: int = 16, fase: float = 0.002) -> void:
	k.push_dir(p, achse).cyl(r, laenge, seiten, fase).pop()


static func _ring(k: MeshKit, p: Vector3, achse: Vector3, aussen: float,
		innen: float, laenge: float, seiten: int = 16) -> void:
	var h := laenge * 0.5
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(aussen, -h), Vector2(aussen, h),
		Vector2(innen, h), Vector2(innen, -h),
		Vector2(aussen, -h)
	]), seiten)
	k.pop()


static func _stange(k: MeshKit, a: Vector3, b: Vector3, r: float,
		seiten: int = 10) -> void:
	_zylinder(k, (a + b) * 0.5, b - a, r, a.distance_to(b), seiten, r * 0.12)


static func _holm(k: MeshKit, a: Vector3, b: Vector3, breite: float,
		tiefe: float, fase: float = 0.003) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b), tiefe), fase)
	k.pop()


static func _rahmen(k: MeshKit, a: Vector2, i: Vector2, ra: float,
		ri: float, tiefe: float, seg: int = 3) -> void:
	k.frame(MeshKit.round_rect(a.x, a.y, ra, seg),
		MeshKit.round_rect(i.x, i.y, ri, seg), tiefe)


static func _deckrahmen(k: MeshKit, y: float, a: Vector2, i: Vector2,
		ra: float, ri: float, dicke: float) -> void:
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	_rahmen(k, a, i, ra, ri, dicke, 4)
	k.pop()


static func _niet(k: MeshKit, p: Vector3, n: Vector3, r: float) -> void:
	k.push_dir(p, n)
	k.lathe(PackedVector2Array([
		Vector2(0, -r * 0.25), Vector2(r, -r * 0.25),
		Vector2(r, r * 0.25), Vector2(r * 0.73, r * 0.66),
		Vector2(0, r * 0.81)
	]), 8)
	k.pop()


static func _bolzenkreis(k: MeshKit, p: Vector3, achse: Vector3,
		kreis: float, r: float, anzahl: int) -> void:
	k.push_dir(p, achse)
	for j: int in range(anzahl):
		var a := TAU * j / anzahl
		_zylinder(k, Vector3(cos(a) * kreis, r * 0.24, sin(a) * kreis),
			Vector3.UP, r, r * 1.15, 6, 0.0)
	k.pop()


static func _warnband(k: MeshKit, breite: float, hoehe: float,
		dicke: float, anzahl: int) -> void:
	# Lokale XY-Ebene, Sichtseite -Z.
	k.mat(SCHWARZ, 0.22, 0.72)
	k.box(Vector3(breite, hoehe, dicke), minf(0.004, dicke * 0.2))
	var teilung := breite / anzahl
	var versatz := minf(hoehe * 0.65, teilung * 0.34)
	var w := teilung * 0.46
	var h := hoehe * 0.44
	k.mat(GELB, 0.25, 0.52)
	for j: int in range(anzahl):
		var x := -breite * 0.5 + teilung * (j + 0.5)
		k.push(Vector3(x, 0, -dicke * 0.5 - 0.0015))
		k.extrude(PackedVector2Array([
			Vector2(-w * 0.5 - versatz * 0.5, -h),
			Vector2(w * 0.5 - versatz * 0.5, -h),
			Vector2(w * 0.5 + versatz * 0.5, h),
			Vector2(-w * 0.5 + versatz * 0.5, h)
		]), 0.007, 0.0007)
		k.pop()


static func _griff(k: MeshKit, breite: float, hoehe: float, r: float,
		farbe: Color) -> void:
	# Zwei Fuesse in der XZ-Ebene, Buegel nach +Y.
	var x := breite * 0.5
	var b := minf(hoehe * 0.48, breite * 0.16)
	k.mat(farbe, 0.62, 0.42)
	k.tube(PackedVector3Array([
		Vector3(-x, -0.006, 0),
		Vector3(-x, hoehe - b, 0),
		Vector3(-x + b * 0.3, hoehe - b * 0.3, 0),
		Vector3(-x + b, hoehe, 0),
		Vector3(x - b, hoehe, 0),
		Vector3(x - b * 0.3, hoehe - b * 0.3, 0),
		Vector3(x, hoehe - b, 0),
		Vector3(x, -0.006, 0)
	]), r, 10)
	k.mat(EISEN, 0.75, 0.43)
	for s: float in [-1.0, 1.0]:
		_zylinder(k, Vector3(s * x, 0.002, 0), Vector3.UP,
			r * 1.85, 0.014, 12, 0.0015)


static func _rohr(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, wand: float, laenge: float, seiten: int = 16) -> void:
	var h := laenge * 0.5
	var b := minf(wand * 0.24, 0.004)
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(r - b, -h), Vector2(r, -h + b),
		Vector2(r, h - b), Vector2(r - b, h),
		Vector2(r - wand, h), Vector2(r - wand, -h),
		Vector2(r - b, -h)
	]), seiten)
	k.pop()


# Durchbrochenes Blech. Jede Zelle besitzt Vorder- und Rueckseite
# sowie eine durchgehende Lochwand. Nur der Aussenrand wird geschlossen.

static func _lochblech(k: MeshKit, breite: float, hoehe: float,
		tiefe: float, nx: int, ny: int, rx: float, ry: float) -> void:
	var dx := breite / nx
	var dy := hoehe / ny
	var hz := tiefe * 0.5
	var ecken := PackedVector2Array([
		Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1),
		Vector2(-1, 0), Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1)
	])
	for ix: int in range(nx):
		for iy: int in range(ny):
			var c := Vector2(-breite * 0.5 + (ix + 0.5) * dx,
				-hoehe * 0.5 + (iy + 0.5) * dy)
			for j: int in range(8):
				var u := ecken[j]
				var v := ecken[(j + 1) % 8]
				var a := c + u * Vector2(dx, dy) * 0.5
				var b := c + v * Vector2(dx, dy) * 0.5
				var f := c + u.normalized() * Vector2(rx, ry)
				var g := c + v.normalized() * Vector2(rx, ry)
				for s: float in [-1.0, 1.0]:
					var n := Vector3(0, 0, s)
					var z := s * hz
					k.quad(k.vert(Vector3(a.x, a.y, z), n),
						k.vert(Vector3(b.x, b.y, z), n),
						k.vert(Vector3(g.x, g.y, z), n, 0.5),
						k.vert(Vector3(f.x, f.y, z), n, 0.5))
				var innen := Vector3(f.y - g.y, g.x - f.x, 0).normalized()
				k.quad(k.vert(Vector3(f.x, f.y, -hz), innen),
					k.vert(Vector3(g.x, g.y, -hz), innen),
					k.vert(Vector3(g.x, g.y, hz), innen),
					k.vert(Vector3(f.x, f.y, hz), innen))
				var rand := (ix == 0 and u.x == -1.0 and v.x == -1.0) \
					or (ix == nx - 1 and u.x == 1.0 and v.x == 1.0) \
					or (iy == 0 and u.y == -1.0 and v.y == -1.0) \
					or (iy == ny - 1 and u.y == 1.0 and v.y == 1.0)
				if rand:
					var aussen := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
					k.quad(k.vert(Vector3(a.x, a.y, -hz), aussen),
						k.vert(Vector3(b.x, b.y, -hz), aussen),
						k.vert(Vector3(b.x, b.y, hz), aussen),
						k.vert(Vector3(a.x, a.y, hz), aussen))


# Laderaumspant mit genieteten Deckgurten und vier versenkten Augen.

static func _spant(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.55, 0.65)
	k.push(Vector3(0, 0, 0.016))
	_rahmen(k, Vector2(3.54, 2.84), Vector2(3.28, 2.58),
		0.115, 0.038, 0.174, 4)
	k.pop()

	k.mat(GRUEN, 0.48, 0.57)
	k.push(Vector3(0, 0, 0.095))
	_rahmen(k, Vector2(3.6, 2.9), Vector2(3.22, 2.52),
		0.13, 0.012, 0.05, 4)
	k.pop()
	k.push(Vector3(0, 0, -0.065))
	_rahmen(k, Vector2(3.6, 2.9), Vector2(3.22, 2.52),
		0.13, 0.012, 0.044, 4)
	k.pop()

	k.mat(EISEN, 0.72, 0.45)
	k.push(Vector3(0, 0, 0.004))
	_rahmen(k, Vector2(3.278, 2.578), Vector2(3.212, 2.512),
		0.039, 0.006, 0.19, 3)
	k.pop()

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.mat(HELLGRUEN, 0.46, 0.54)
			k.push(Vector3(s * 1.695, t * 1.345, -0.09),
				Vector3.ZERO, Vector3(s, t, 1))
			k.extrude(PackedVector2Array([
				Vector2(-0.175, 0.067), Vector2(0.032, 0.067),
				Vector2(0.067, 0.032), Vector2(0.067, -0.175),
				Vector2(-0.027, -0.175), Vector2(-0.027, -0.045),
				Vector2(-0.045, -0.027), Vector2(-0.175, -0.027)
			]), 0.024, 0.005)
			k.pop()
			k.mat(STAHL, 0.8, 0.37)
			for q: Vector2 in [Vector2(1.71, 1.34), Vector2(1.59, 1.37),
					Vector2(1.72, 1.24)]:
				_niet(k, Vector3(s * q.x, t * q.y, -0.101),
					Vector3.FORWARD, 0.015)

		k.mat(EISEN, 0.68, 0.5)
		for j: int in range(17):
			var x := -1.44 + j * 0.18
			_niet(k, Vector3(x, s * 1.404, -0.086), Vector3.FORWARD, 0.012)
			_niet(k, Vector3(x, s * 1.357, 0.118), Vector3.BACK, 0.011)
		for j: int in range(13):
			var y := -1.08 + j * 0.18
			_niet(k, Vector3(s * 1.75, y, -0.086), Vector3.FORWARD, 0.012)
			_niet(k, Vector3(s * 1.67, y, -0.086), Vector3.FORWARD, 0.011)
			_niet(k, Vector3(s * 1.71, y, 0.118), Vector3.BACK, 0.011)

		for x: float in [-0.91, 0.91]:
			k.mat(ROST, 0.53, 0.69)
			k.box(Vector3(0.22, 0.127, 0.021), 0.007,
				Vector3(x, s * 1.339, -0.092))
			k.mat(OCKER, 0.5, 0.52)
			k.push(Vector3(x, s * 1.339, -0.105))
			_rahmen(k, Vector2(0.157, 0.112), Vector2(0.092, 0.053),
				0.046, 0.024, 0.03, 3)
			k.pop()
			k.mat(STAHL, 0.78, 0.4)
			for t: float in [-1.0, 1.0]:
				_niet(k, Vector3(x + t * 0.09, s * 1.339, -0.101),
					Vector3.FORWARD, 0.012)

		k.push(Vector3(s * 1.707, -0.55, -0.091), Vector3(0, 0, 90))
		_warnband(k, 0.62, 0.112, 0.014, 6)
		k.pop()


# Drehverschluss mit geschmiedetem Kopf und gekroepftem Handhebel.

static func _klemme(k: MeshKit) -> void:
	k.mat(GUSS, 0.65, 0.55)
	k.push(Vector3(0, -0.158, 0), Vector3(90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.25, -0.19), Vector2(-0.19, -0.25),
		Vector2(0.19, -0.25), Vector2(0.25, -0.19),
		Vector2(0.25, 0.19), Vector2(0.19, 0.25),
		Vector2(-0.19, 0.25), Vector2(-0.25, 0.19)
	]), 0.064, 0.008)
	k.pop()

	k.mat(STAHL, 0.82, 0.34)
	for x: float in [-0.189, 0.189]:
		for z: float in [-0.189, 0.189]:
			k.bolt(Vector3(x, -0.128, z), Vector3.UP, 0.019)

	var mitte := Vector3(-0.046, 0, 0.026)
	k.push(mitte)
	k.mat(OCKER, 0.45, 0.57)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.139), Vector2(0.15, -0.139),
		Vector2(0.154, -0.116), Vector2(0.148, -0.102),
		Vector2(0.124, -0.097), Vector2(0.102, -0.037),
		Vector2(0.102, -0.019), Vector2(0.092, -0.012),
		Vector2(0, -0.012)
	]), 20)

	k.mat(ROST, 0.64, 0.6)
	_zylinder(k, Vector3(0, -0.009, 0), Vector3.UP, 0.096, 0.025, 20)
	k.mat(STAHL, 0.84, 0.32)
	_zylinder(k, Vector3(0, 0.046, 0), Vector3.UP, 0.062, 0.117, 20)
	k.mat(GUSS, 0.76, 0.46)
	_zylinder(k, Vector3(0, 0.025, 0), Vector3.UP, 0.081, 0.032, 16)

	k.mat(GELB, 0.44, 0.53)
	k.push(Vector3(0, 0.131, 0), Vector3(0, -27, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.146, -0.025), Vector2(-0.134, 0.012),
		Vector2(-0.083, 0.059), Vector2(0.092, 0.059),
		Vector2(0.141, 0.015), Vector2(0.146, -0.021),
		Vector2(0.127, -0.039), Vector2(-0.125, -0.039)
	]), 0.128, 0.012)
	k.mat(EISEN, 0.8, 0.4)
	k.box(Vector3(0.195, 0.018, 0.134), 0.004,
		Vector3(0, -0.035, 0))
	k.pop()

	k.mat(STAHL, 0.76, 0.4)
	_bolzenkreis(k, Vector3(0, -0.101, 0), Vector3.UP, 0.133, 0.01, 6)
	k.pop()

	k.mat(OCKER, 0.48, 0.56)
	k.tube(PackedVector3Array([
		Vector3(-0.025, 0.025, 0.016),
		Vector3(0.057, 0.025, -0.026),
		Vector3(0.102, 0.047, -0.068),
		Vector3(0.139, 0.052, -0.111),
		Vector3(0.219, 0.052, -0.207)
	]), 0.015, 12)
	k.mat(GUMMI, 0.05, 0.83)
	var a := Vector3(0.135, 0.052, -0.106)
	var b := Vector3(0.221, 0.052, -0.21)
	_stange(k, a, b, 0.024, 14)
	var d := (b - a).normalized()
	k.mat(GUSS, 0.65, 0.5)
	for f: float in [0.08, 0.92]:
		_zylinder(k, a.lerp(b, f), d, 0.027, 0.009, 14, 0.0015)
	k.mat(ROT, 0.4, 0.57)
	k.box(Vector3(0.046, 0.089, 0.051), 0.006,
		Vector3(0.131, -0.087, -0.023))
	k.mat(STAHL, 0.78, 0.36)
	_zylinder(k, Vector3(0.131, -0.042, -0.023), Vector3.UP,
		0.015, 0.025, 10)


# Federkarabiner auf der Vorderseite der Lochschiene.

static func _karabiner(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	k.mat(STAHL, 0.85, 0.32)
	k.tube(PackedVector3Array([
		Vector3(0.049, 0.018, 0), Vector3(0.045, 0.035, 0),
		Vector3(0.03, 0.045, 0), Vector3(-0.03, 0.045, 0),
		Vector3(-0.049, 0.036, 0), Vector3(-0.057, 0.019, 0),
		Vector3(-0.057, -0.017, 0), Vector3(-0.045, -0.037, 0),
		Vector3(-0.026, -0.044, 0), Vector3(0.026, -0.034, 0),
		Vector3(0.042, -0.025, 0)
	]), 0.008, 8)
	k.mat(OCKER, 0.62, 0.46)
	_stange(k, Vector3(0.04, -0.029, 0), Vector3(0.05, 0.024, 0),
		0.0085, 10)
	k.mat(EISEN, 0.72, 0.45)
	_stange(k, Vector3(0.043, -0.013, 0), Vector3(0.048, 0.012, 0),
		0.012, 10)
	_zylinder(k, Vector3(0.041, -0.025, 0), Vector3.BACK,
		0.008, 0.023, 8, 0.001)
	k.pop()


static func _zurrschiene(k: MeshKit) -> void:
	k.mat(EISEN, 0.75, 0.49)
	k.push(Vector3(0, 0, 0.027))
	_lochblech(k, 2.2, 0.102, 0.032, 22, 1, 0.032, 0.023)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.55, 0.55)
		k.box(Vector3(2.2, 0.025, 0.054), 0.004,
			Vector3(0, s * 0.0575, 0.023))
		k.mat(STAHL, 0.8, 0.37)
		k.box(Vector3(2.174, 0.009, 0.016), 0.002,
			Vector3(0, s * 0.048, 0.002))
		for j: int in range(6):
			_niet(k, Vector3(-1.025 + j * 0.41, s * 0.058, -0.003),
				Vector3.FORWARD, 0.008)

	for x: float in [-0.75, 0.65]:
		k.mat(ROST, 0.62, 0.62)
		_zylinder(k, Vector3(x, 0, 0.008), Vector3.BACK,
			0.027, 0.037, 12)
		k.mat(EISEN, 0.8, 0.4)
		k.push(Vector3(x, 0, -0.013), Vector3(0, 0, 90))
		k.torus(0.021, 0.006, 12, 6)
		k.pop()
		_karabiner(k, Vector3(x + 0.047, -0.003, -0.029),
			-8.0 if x < 0 else 9.0)

	k.mat(ROST, 0.53, 0.6)
	k.box(Vector3(0.15, 0.096, 0.022), 0.005,
		Vector3(-0.145, 0, 0.005))
	k.mat(GUMMI, 0.06, 0.86)
	_zylinder(k, Vector3(-0.145, 0, -0.016), Vector3.BACK,
		0.058, 0.045, 24)
	k.mat(OCKER, 0.12, 0.78)
	_ring(k, Vector3(-0.145, 0, -0.027), Vector3.BACK,
		0.061, 0.016, 0.038, 24)
	for j: int in range(5):
		var r := 0.021 + j * 0.008
		k.mat(ROST if j % 2 == 0 else GELB, 0.12, 0.81)
		k.push_dir(Vector3(-0.145, 0, -0.0465), Vector3.BACK)
		k.torus(r, 0.002, 20, 5)
		k.pop()
	k.mat(STAHL, 0.7, 0.43)
	_ring(k, Vector3(-0.145, 0, -0.026), Vector3.BACK,
		0.018, 0.009, 0.047, 12)
	k.mat(OCKER, 0.1, 0.8)
	k.box(Vector3(0.242, 0.036, 0.01), 0.002,
		Vector3(0.009, -0.033, -0.035))
	k.mat(EISEN, 0.75, 0.43)
	k.push(Vector3(0.125, -0.033, -0.038))
	_rahmen(k, Vector2(0.072, 0.06), Vector2(0.05, 0.035),
		0.009, 0.005, 0.024, 2)
	k.pop()
	k.box(Vector3(0.012, 0.05, 0.016), 0.002,
		Vector3(0.125, -0.033, -0.04))


# Horizontale Schleppwinde mit offenem Trommelraum.

static func _winde(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.55, 0.61)
	k.box(Vector3(0.9, 0.061, 0.75), 0.012, Vector3(0, -0.3195, 0))
	k.mat(GRUEN, 0.52, 0.55)
	for z: float in [-0.273, 0.273]:
		k.box(Vector3(0.842, 0.067, 0.092), 0.007,
			Vector3(0, -0.263, z))
		for x: float in [-0.373, 0.373]:
			k.mat(STAHL, 0.74, 0.45)
			k.bolt(Vector3(x, -0.231, z), Vector3.UP, 0.017)
		k.mat(GRUEN, 0.52, 0.55)

	var axe := Vector3.RIGHT
	var y := 0.012
	for x: float in [-0.293, 0.245]:
		k.mat(GRUEN, 0.5, 0.56)
		k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
		k.extrude(PackedVector2Array([
			Vector2(-0.308, -0.265), Vector2(0.308, -0.265),
			Vector2(0.287, -0.196), Vector2(0.125, 0.079),
			Vector2(0.074, 0.123), Vector2(-0.074, 0.123),
			Vector2(-0.125, 0.079), Vector2(-0.287, -0.196)
		]), 0.052, 0.009)
		k.pop()
		k.mat(HELLGRUEN, 0.42, 0.54)
		for s: float in [-1.0, 1.0]:
			_holm(k, Vector3(x, -0.238, s * 0.253),
				Vector3(x, 0.026, s * 0.057), 0.068, 0.044, 0.005)
		k.mat(GUSS, 0.75, 0.45)
		_zylinder(k, Vector3(x, y, 0), axe, 0.104, 0.087, 20, 0.005)

	k.mat(STAHL, 0.8, 0.36)
	_zylinder(k, Vector3(-0.005, y, 0), axe, 0.061, 0.733, 20)
	k.mat(ROST, 0.7, 0.57)
	_zylinder(k, Vector3(-0.024, y, 0), axe, 0.164, 0.435, 24, 0.006)

	for x: float in [-0.239, 0.191]:
		k.mat(OCKER, 0.46, 0.53)
		_zylinder(k, Vector3(x, y, 0), axe, 0.261, 0.03, 28, 0.005)
		k.mat(EISEN, 0.8, 0.4)
		_ring(k, Vector3(x, y, 0), axe, 0.265, 0.241, 0.035, 28)

	k.mat(Color("687274"), 0.79, 0.48)
	var seil := PackedVector3Array()
	var windungen := 16
	var schritte := windungen * 16
	for j: int in range(schritte + 1):
		var f := float(j) / schritte
		var a := f * windungen * TAU
		seil.push_back(Vector3(-0.211 + f * 0.374,
			y + cos(a) * 0.183, sin(a) * 0.183))
	k.tube(seil, 0.012, 6)
	k.mat(EISEN, 0.77, 0.48)
	k.tube(PackedVector3Array([
		Vector3(0.163, y + 0.183, 0),
		Vector3(0.164, 0.195, -0.085),
		Vector3(0.151, 0.176, -0.19),
		Vector3(0.132, 0.117, -0.277),
		Vector3(0.125, 0.055, -0.341)
	]), 0.012, 8)

	# Planetengetriebe und verschraubter Stirndeckel.
	k.mat(DUNKELGRUEN, 0.55, 0.58)
	k.push_dir(Vector3(0.34, y, 0), axe)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.073), Vector2(0.158, -0.073),
		Vector2(0.169, -0.059), Vector2(0.169, -0.03),
		Vector2(0.151, -0.018), Vector2(0.144, 0.062),
		Vector2(0.132, 0.075), Vector2(0, 0.075)
	]), 24)
	k.pop()
	k.mat(GRUEN, 0.5, 0.53)
	_zylinder(k, Vector3(0.418, y, 0), axe, 0.14, 0.02, 24)
	k.mat(STAHL, 0.81, 0.36)
	_bolzenkreis(k, Vector3(0.427, y, 0), axe, 0.114, 0.012, 8)
	_zylinder(k, Vector3(0.429, y, 0), axe, 0.055, 0.025, 16)
	k.mat(MESSING, 0.72, 0.4)
	_zylinder(k, Vector3(0.341, 0.178, 0), Vector3.UP, 0.026, 0.034, 8)

	# Bandbremse links.
	k.mat(GUSS, 0.7, 0.5)
	_zylinder(k, Vector3(-0.358, y, 0), axe, 0.148, 0.067, 24)
	k.mat(ROST, 0.53, 0.62)
	_ring(k, Vector3(-0.358, y, 0), axe, 0.163, 0.145, 0.052, 24)
	k.mat(STAHL, 0.8, 0.38)
	_zylinder(k, Vector3(-0.399, y, 0), axe, 0.065, 0.033, 16)
	_bolzenkreis(k, Vector3(-0.414, y, 0), Vector3.LEFT, 0.043, 0.008, 5)
	k.mat(ROT, 0.45, 0.56)
	_stange(k, Vector3(-0.357, 0.11, -0.107),
		Vector3(-0.357, 0.321, -0.258), 0.018, 12)
	k.mat(GUMMI, 0.06, 0.8)
	_zylinder(k, Vector3(-0.357, 0.323, -0.258), axe, 0.027, 0.157, 16)
	k.mat(STAHL, 0.8, 0.4)
	_zylinder(k, Vector3(-0.358, 0.11, -0.107), axe, 0.031, 0.081, 12)

	# Seilfuehrung auf zwei kurzen Konsolen.
	for x: float in [-0.193, 0.193]:
		k.mat(GRUEN, 0.5, 0.55)
		k.box(Vector3(0.041, 0.34, 0.046), 0.006,
			Vector3(x, -0.106, -0.329))
	k.mat(STAHL, 0.83, 0.34)
	_zylinder(k, Vector3(0, 0.04, -0.329), axe, 0.025, 0.439, 16)


# S coaming und Dichtung sind durchgehende, geschlossene Ringprofile.

static func _lukenrahmen(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.55, 0.61)
	_deckrahmen(k, -0.135, Vector2(2.7, 2.5), Vector2(2.23, 2.03),
		0.15, 0.015, 0.07)
	k.mat(GRUEN, 0.5, 0.55)
	_deckrahmen(k, -0.042, Vector2(2.548, 2.348), Vector2(2.222, 2.022),
		0.113, 0.011, 0.196)
	k.mat(EISEN, 0.75, 0.43)
	_deckrahmen(k, -0.02, Vector2(2.26, 2.06), Vector2(2.2, 2.0),
		0.034, 0.001, 0.222)
	k.mat(HELLGRUEN, 0.46, 0.57)
	_deckrahmen(k, 0.062, Vector2(2.62, 2.42), Vector2(2.232, 2.032),
		0.135, 0.016, 0.06)
	k.mat(GUMMI, 0.05, 0.84)
	_deckrahmen(k, 0.099, Vector2(2.347, 2.147), Vector2(2.244, 2.044),
		0.069, 0.019, 0.035)
	k.mat(Color("343a37"), 0.1, 0.73)
	_deckrahmen(k, 0.116, Vector2(2.314, 2.114), Vector2(2.276, 2.076),
		0.052, 0.032, 0.015)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.094, s * 1.155), Vector3(90, 0, 0))
		_warnband(k, 2.17, 0.093, 0.016, 16)
		k.pop()
		k.push(Vector3(s * 1.254, 0.094, 0), Vector3(90, 90, 0))
		_warnband(k, 1.98, 0.087, 0.016, 15)
		k.pop()

		k.mat(EISEN, 0.74, 0.46)
		for j: int in range(7):
			var x := -1.08 + j * 0.36
			_niet(k, Vector3(x, -0.102, s * 1.212), Vector3.UP, 0.016)
			_niet(k, Vector3(x, -0.168, s * 1.172), Vector3.DOWN, 0.014)
		for j: int in range(6):
			var z := -0.93 + j * 0.372
			_niet(k, Vector3(s * 1.312, -0.102, z), Vector3.UP, 0.016)

		for x: float in [-0.78, 0.0, 0.78]:
			k.push(Vector3(x, 0, s * 1.118),
				Vector3(0, 180 if s < 0 else 0, 0))
			_knebel(k, -13.0 if x == 0.0 and s > 0 else 0.0)
			k.pop()

		for t: float in [-1.0, 1.0]:
			k.mat(ROST, 0.62, 0.62)
			k.push(Vector3(s * 1.243, -0.048, t * 0.755),
				Vector3(0, 0, 0 if s > 0 else 180))
			k.extrude(PackedVector2Array([
				Vector2(-0.036, -0.068), Vector2(0.074, -0.068),
				Vector2(0.074, -0.041), Vector2(0.018, 0.085),
				Vector2(-0.036, 0.085)
			]), 0.035, 0.004)
			k.pop()


static func _knebel(k: MeshKit, winkel: float) -> void:
	k.mat(GUSS, 0.68, 0.49)
	_zylinder(k, Vector3(0, 0.102, 0), Vector3.UP, 0.059, 0.035, 16)
	k.mat(STAHL, 0.82, 0.35)
	_zylinder(k, Vector3(0, 0.129, 0), Vector3.UP, 0.026, 0.063, 12)
	k.push(Vector3(0, 0.14, 0), Vector3(0, winkel, 0))
	k.mat(OCKER, 0.5, 0.51)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.12, -0.026), Vector2(-0.09, -0.037),
		Vector2(0.076, -0.037), Vector2(0.126, -0.018),
		Vector2(0.126, 0.018), Vector2(0.076, 0.037),
		Vector2(-0.09, 0.037), Vector2(-0.12, 0.026)
	]), 0.035, 0.005)
	k.pop()
	k.mat(GUMMI, 0.08, 0.78)
	k.box(Vector3(0.067, 0.042, 0.055), 0.007, Vector3(-0.093, 0, 0))
	k.pop()
	k.mat(STAHL, 0.8, 0.36)
	_zylinder(k, Vector3(0, 0.161, 0), Vector3.UP, 0.026, 0.018, 6, 0.002)


# Geschlossene, lokal eingedrueckte Deckhaut.
# Der obere und untere Rand teilen sich dieselben Rasterpunkte.

static func _deckhaut(k: MeshKit) -> void:
	var nx := 32
	var nz := 16
	var punkte := PackedVector3Array()
	var index := PackedInt32Array()
	var reihe := nx + 1
	var ebene := reihe * (nz + 1)
	for seite: int in range(2):
		for j: int in range(nz + 1):
			for i: int in range(nx + 1):
				var x := -1.3 + 2.6 * i / nx
				var z := -0.58 + 1.12 * j / nz
				var u := (x - 0.335) / 0.262
				var v := (z + 0.163 + (x - 0.335) * 0.24) / 0.171
				var q := u * u + v * v
				var druck := -0.041 * exp(-q * 1.6)
				druck += 0.005 * exp(-pow(q - 1.2, 2.0) * 3.0)
				var y := 0.021 + druck
				if seite == 1:
					y = -0.021 + druck * 0.55
				punkte.push_back(Vector3(x, y, z))
	for j: int in range(nz):
		for i: int in range(nx):
			var a := j * reihe + i
			var b := a + 1
			var c := a + reihe + 1
			var d := a + reihe
			index.append_array([a, b, c, a, c, d])
			index.append_array([a + ebene, c + ebene, b + ebene,
				a + ebene, d + ebene, c + ebene])
	for i: int in range(nx):
		var a := i
		var b := i + 1
		index.append_array([a, a + ebene, b + ebene, a, b + ebene, b])
		a += nz * reihe
		b += nz * reihe
		index.append_array([a, b, b + ebene, a, b + ebene, a + ebene])
	for j: int in range(nz):
		var a := j * reihe
		var b := a + reihe
		index.append_array([a, b, b + ebene, a, b + ebene, a + ebene])
		a += nx
		b += nx
		index.append_array([a, a + ebene, b + ebene, a, b + ebene, b])
	k.raw(punkte, index, 48.0)


static func _lukenklappe(k: MeshKit) -> void:
	k.mat(GRUEN, 0.48, 0.57)
	_deckhaut(k)
	k.mat(DUNKELGRUEN, 0.59, 0.6)
	_deckrahmen(k, -0.043, Vector2(2.57, 1.102), Vector2(2.41, 0.942),
		0.058, 0.025, 0.065)

	k.mat(HELLGRUEN, 0.5, 0.56)
	for x: float in [-1.02, -0.68, -0.34, 0.0, 0.34, 0.68, 1.02]:
		k.push(Vector3(x, 0, -0.02), Vector3(0, 90, 0))
		k.extrude(PackedVector2Array([
			Vector2(-0.511, -0.016), Vector2(0.511, -0.016),
			Vector2(0.511, -0.05), Vector2(0.434, -0.089),
			Vector2(-0.434, -0.089), Vector2(-0.511, -0.05)
		]), 0.034, 0.004)
		k.pop()
		k.mat(EISEN, 0.7, 0.45)
		k.box(Vector3(0.068, 0.017, 0.84), 0.003,
			Vector3(x, -0.0915, -0.02))
		k.mat(HELLGRUEN, 0.5, 0.56)

	k.mat(GUSS, 0.65, 0.5)
	k.box(Vector3(2.58, 0.063, 0.053), 0.006, Vector3(0, -0.009, -0.5735))
	k.push(Vector3(0, -0.008, -0.59))
	_warnband(k, 2.32, 0.042, 0.012, 18)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(OCKER, 0.46, 0.55)
		k.box(Vector3(0.384, 0.018, 0.124), 0.006,
			Vector3(s * 0.792, 0.026, -0.351))
		k.push(Vector3(s * 0.792, 0.033, -0.351))
		_griff(k, 0.257, 0.052, 0.015, STAHL)
		k.mat(GUMMI, 0.04, 0.8)
		_zylinder(k, Vector3(0, 0.052, 0), Vector3.RIGHT,
			0.015, 0.154, 12, 0.002)
		k.pop()
		k.mat(EISEN, 0.72, 0.43)
		for t: float in [-1.0, 1.0]:
			_niet(k, Vector3(s * 0.792 + t * 0.17, 0.034, -0.351),
				Vector3.UP, 0.012)
		for j: int in range(8):
			_niet(k, Vector3(s * 1.248, 0.02, -0.473 + j * 0.132),
				Vector3.UP, 0.012)

	# Drei Scharnierbaender mit durchgesteckten Achsen an +Z.
	for x: float in [-0.94, 0.0, 0.94]:
		k.mat(OCKER, 0.48, 0.55)
		k.box(Vector3(0.236, 0.024, 0.242), 0.006,
			Vector3(x, 0.026, 0.435))
		k.mat(GUSS, 0.72, 0.48)
		_zylinder(k, Vector3(x, 0.022, 0.563), Vector3.RIGHT,
			0.037, 0.275, 16)
		k.mat(STAHL, 0.84, 0.33)
		_zylinder(k, Vector3(x, 0.022, 0.563), Vector3.RIGHT,
			0.019, 0.326, 16)
		for s: float in [-1.0, 1.0]:
			k.mat(ROST, 0.6, 0.6)
			_ring(k, Vector3(x + s * 0.103, 0.022, 0.563), Vector3.RIGHT,
				0.037, 0.018, 0.045, 16)
			k.mat(STAHL, 0.78, 0.37)
			k.bolt(Vector3(x + s * 0.075, 0.036, 0.37),
				Vector3.UP, 0.013)

	k.mat(HELLGRUEN, 0.43, 0.6)
	k.box(Vector3(2.318, 0.014, 0.042), 0.004, Vector3(0, 0.024, 0.243))


# Mischladung auf einer mehrfach ausgebesserten Transportpalette.

static func _ladung(k: MeshKit) -> void:
	k.mat(HOLZ, 0.02, 0.85)
	for x: float in [-0.635, 0.0, 0.635]:
		k.box(Vector3(0.166, 0.052, 1.1), 0.006,
			Vector3(x, -0.524, 0))
		for z: float in [-0.451, 0.0, 0.451]:
			k.box(Vector3(0.153, 0.106, 0.158), 0.008,
				Vector3(x, -0.455, z))

	for j: int in range(7):
		k.mat(HOLZ_HELL if j % 3 != 1 else HOLZ, 0.02, 0.82)
		var z := -0.475 + j * 0.158
		k.box(Vector3(1.5, 0.045, 0.143), 0.005,
			Vector3(0, -0.386, z))
		k.mat(EISEN, 0.65, 0.6)
		for x: float in [-0.637, 0.637]:
			_niet(k, Vector3(x, -0.365, z), Vector3.UP, 0.009)

	# Verschieden starke und leicht gegeneinander versetzte Platten.
	for j: int in range(5):
		var farbe := EISEN
		if j == 1 or j == 4:
			farbe = STAHL
		elif j == 3:
			farbe = ROST
		k.mat(farbe, 0.78, 0.47)
		k.box(Vector3(1.416 - j * 0.009, 0.041, 0.966 - j * 0.008),
			0.004, Vector3(0.009 * (j % 2), -0.344 + j * 0.04, 0.005))

	# Zwei Auflager fuer die Rohrpyramide.
	for x: float in [-0.478, 0.478]:
		k.mat(HOLZ, 0.02, 0.83)
		k.box(Vector3(0.113, 0.058, 0.435), 0.005,
			Vector3(x, -0.139, -0.239))
		for z: float in [-0.444, -0.035]:
			k.box(Vector3(0.114, 0.099, 0.046), 0.005,
				Vector3(x, -0.099, z))

	for j: int in range(3):
		var y := -0.014 if j < 2 else 0.151
		var z := -0.336 + j * 0.193 if j < 2 else -0.2395
		k.mat(ROST if j == 1 else EISEN, 0.7, 0.56)
		_rohr(k, Vector3(-0.012 + j * 0.009, y, z), Vector3.RIGHT,
			0.097, 0.014, 1.405 - j * 0.025, 20)
		k.mat(STAHL, 0.83, 0.36)
		for s: float in [-1.0, 1.0]:
			var ende := -0.012 + j * 0.009 + s * (1.405 - j * 0.025) * 0.5
			_ring(k, Vector3(ende - s * 0.012, y, z), Vector3.RIGHT,
				0.1, 0.082, 0.024, 20)

	# Transportkiste hinter dem Rohrbuendel.
	var mitte := Vector3(0.012, 0.177, 0.245)
	k.push(mitte)
	k.mat(DUNKELGRUEN, 0.35, 0.68)
	k.box(Vector3(1.207, 0.674, 0.43), 0.018)
	k.mat(GRUEN, 0.4, 0.62)
	for s: float in [-1.0, 1.0]:
		for j: int in range(5):
			k.box(Vector3(0.218, 0.568, 0.024), 0.005,
				Vector3(-0.456 + j * 0.228, 0, s * 0.215))
		k.mat(HELLGRUEN, 0.43, 0.56)
		for x: float in [-0.583, 0.583]:
			k.box(Vector3(0.069, 0.687, 0.058), 0.006,
				Vector3(x, 0, s * 0.204))
		k.mat(GRUEN, 0.4, 0.62)
	k.mat(OCKER, 0.45, 0.57)
	k.box(Vector3(1.251, 0.056, 0.48), 0.008, Vector3(0, 0.332, 0))
	k.mat(GUSS, 0.67, 0.48)
	for x: float in [-0.58, 0.58]:
		for y: float in [-0.293, 0.293]:
			for z: float in [-0.211, 0.211]:
				k.box(Vector3(0.102, 0.088, 0.064), 0.006,
					Vector3(x, y, z))
	k.mat(STAHL, 0.78, 0.4)
	for x: float in [-0.25, 0.25]:
		k.box(Vector3(0.062, 0.115, 0.028), 0.004,
			Vector3(x, 0.272, -0.236))
		_zylinder(k, Vector3(x, 0.256, -0.251), Vector3.RIGHT,
			0.012, 0.078, 10)
	k.pop()

	# Geschlossene, flache Gurtprofile quer zur Palette.
	for x: float in [-0.421, 0.421]:
		k.mat(OCKER, 0.08, 0.78)
		k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
		var aussen := PackedVector2Array([
			Vector2(-0.502, -0.42), Vector2(-0.502, 0.49),
			Vector2(-0.479, 0.55), Vector2(-0.002, 0.55),
			Vector2(0.018, 0.529), Vector2(0.172, 0.25),
			Vector2(0.263, 0.25), Vector2(0.422, 0.084),
			Vector2(0.504, -0.192), Vector2(0.504, -0.42)
		])
		var innen := PackedVector2Array([
			Vector2(-0.487, -0.405), Vector2(-0.487, 0.487),
			Vector2(-0.469, 0.535), Vector2(-0.009, 0.535),
			Vector2(0.005, 0.519), Vector2(0.162, 0.235),
			Vector2(0.257, 0.235), Vector2(0.409, 0.076),
			Vector2(0.489, -0.194), Vector2(0.489, -0.405)
		])
		k.frame(aussen, innen, 0.064)
		k.pop()
		k.mat(GUSS, 0.74, 0.47)
		k.box(Vector3(0.104, 0.135, 0.052), 0.007,
			Vector3(x, -0.256, -0.492))
		k.mat(STAHL, 0.8, 0.38)
		_zylinder(k, Vector3(x, -0.224, -0.517), Vector3.RIGHT,
			0.016, 0.12, 12)
		k.mat(ROT, 0.5, 0.56)
		k.box(Vector3(0.062, 0.08, 0.019), 0.004,
			Vector3(x, -0.27, -0.523))


# Rohrwand mit zwei getrennten Steigleitungen und einer Querleitung.

static func _ventilrad(k: MeshKit, p: Vector3, radius: float,
		farbe: Color) -> void:
	k.push_dir(p, Vector3.FORWARD)
	k.mat(farbe, 0.47, 0.5)
	k.torus(radius, 0.014, 20, 8)
	for j: int in range(5):
		var a := TAU * j / 5.0
		_stange(k, Vector3(0, -0.011, 0),
			Vector3(cos(a) * radius, 0, sin(a) * radius), 0.009, 8)
	k.mat(GUSS, 0.75, 0.45)
	k.cyl(0.036, 0.036, 12)
	k.mat(STAHL, 0.8, 0.37)
	_zylinder(k, Vector3(0, 0.019, 0), Vector3.UP, 0.017, 0.017, 6)
	k.pop()


static func _manometer(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p)
	k.mat(GUSS, 0.68, 0.47)
	_zylinder(k, Vector3(0, 0, 0.014), Vector3.BACK, 0.102, 0.068, 24, 0.005)
	k.mat(MESSING, 0.76, 0.4)
	_ring(k, Vector3(0, 0, -0.02), Vector3.BACK, 0.104, 0.084, 0.023, 24)
	k.mat(ELFENBEIN, 0.12, 0.54)
	_zylinder(k, Vector3(0, 0, -0.019), Vector3.BACK, 0.085, 0.013, 24)
	for j: int in range(13):
		var a := deg_to_rad(-125.0 + j * 250.0 / 12.0)
		k.mat(ROT if j > 9 else SCHWARZ, 0.2, 0.62)
		k.push(Vector3(sin(a) * 0.068, cos(a) * 0.068, -0.028),
			Vector3(0, 0, -rad_to_deg(a)))
		k.box(Vector3(0.0045, 0.016 if j % 3 == 0 else 0.009, 0.006),
			0.0)
		k.pop()
	k.mat(ROT, 0.4, 0.53)
	k.push(Vector3(0, 0, -0.032), Vector3(0, 0, winkel))
	k.extrude(PackedVector2Array([
		Vector2(-0.006, -0.019), Vector2(0.006, -0.019),
		Vector2(0.002, 0.059), Vector2(-0.002, 0.059)
	]), 0.006, 0.0005)
	k.pop()
	k.mat(GUSS, 0.75, 0.45)
	_zylinder(k, Vector3(0, 0, -0.034), Vector3.BACK, 0.011, 0.012, 10)
	k.pop()


static func _rohrwand(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.48, 0.64)
	k.box(Vector3(1.9, 1.8, 0.045), 0.012, Vector3(0, 0, 0.1875))
	k.mat(GRUEN, 0.48, 0.58)
	k.push(Vector3(0, 0, 0.153))
	_rahmen(k, Vector2(1.89, 1.79), Vector2(1.758, 1.658),
		0.052, 0.02, 0.043, 3)
	k.pop()
	for x: float in [-0.865, -0.275, 0.315, 0.865]:
		k.mat(HELLGRUEN, 0.46, 0.55)
		k.box(Vector3(0.047, 1.694, 0.048), 0.005, Vector3(x, 0, 0.146))
		k.mat(EISEN, 0.7, 0.5)
		for y: float in [-0.816, 0.816]:
			k.bolt(Vector3(x, y, 0.124), Vector3.FORWARD, 0.015)

	for s: float in [-1.0, 1.0]:
		var x := s * 0.537
		var y := -0.144 if s < 0.0 else 0.07
		var farbe := GRUEN if s < 0.0 else OCKER
		k.mat(farbe, 0.5, 0.56)
		_rohr(k, Vector3(x, 0, 0.029), Vector3.UP, 0.093, 0.015, 1.8, 20)
		for h: float in [-0.765, 0.765]:
			k.mat(EISEN, 0.75, 0.47)
			k.box(Vector3(0.286, 0.068, 0.061), 0.006, Vector3(x, h, 0.12))
			_ring(k, Vector3(x, h, 0.029), Vector3.UP, 0.108, 0.09, 0.057, 16)
			k.mat(STAHL, 0.79, 0.4)
			for t: float in [-1.0, 1.0]:
				_zylinder(k, Vector3(x + t * 0.125, h, 0.077),
					Vector3.BACK, 0.015, 0.041, 6)
		k.mat(ROST, 0.6, 0.61)
		for t: float in [-1.0, 1.0]:
			_ring(k, Vector3(x, y + t * 0.158, 0.029),
				Vector3.UP, 0.127, 0.089, 0.039, 16)
			k.mat(STAHL, 0.75, 0.42)
			_bolzenkreis(k, Vector3(x, y + t * 0.175, 0.029),
				Vector3.UP * t, 0.109, 0.009, 6)
			k.mat(ROST, 0.6, 0.61)

		k.mat(farbe, 0.51, 0.56)
		k.push(Vector3(x, y, 0.029))
		k.ellipsoid(Vector3(0.137, 0.16, 0.126), 16, 8)
		k.pop()
		k.mat(GUSS, 0.68, 0.49)
		_zylinder(k, Vector3(x, y, -0.096), Vector3.BACK,
			0.071, 0.097, 16, 0.004)
		k.mat(STAHL, 0.84, 0.35)
		_zylinder(k, Vector3(x, y, -0.151), Vector3.BACK,
			0.022, 0.073, 12)
		_ventilrad(k, Vector3(x, y, -0.1825), 0.144,
			ROT if s < 0.0 else GRUEN)

		var gx := x - s * 0.208
		var gy := 0.476 if s < 0.0 else 0.555
		k.mat(MESSING, 0.72, 0.43)
		k.tube(PackedVector3Array([
			Vector3(x, gy - 0.123, 0.025),
			Vector3(gx + s * 0.046, gy - 0.123, 0.025),
			Vector3(gx, gy - 0.106, 0.004),
			Vector3(gx, gy - 0.083, -0.078),
			Vector3(gx, gy, -0.102)
		]), 0.019, 10)
		_manometer(k, Vector3(gx, gy, -0.124),
			39.0 if s < 0.0 else -66.0)

	k.mat(ROST, 0.63, 0.6)
	k.tube(PackedVector3Array([
		Vector3(-0.54, -0.56, 0.029), Vector3(-0.21, -0.56, 0.029),
		Vector3(-0.147, -0.546, 0.024), Vector3(-0.111, -0.505, 0.014),
		Vector3(-0.098, -0.44, 0.005), Vector3(-0.098, 0.136, 0.005),
		Vector3(-0.079, 0.19, 0.005), Vector3(-0.031, 0.224, 0.009),
		Vector3(0.039, 0.235, 0.018), Vector3(0.537, 0.235, 0.029)
	]), 0.054, 14)
	k.mat(STAHL, 0.75, 0.44)
	for h: float in [-0.361, -0.284]:
		_ring(k, Vector3(-0.098, h, 0.005), Vector3.UP,
			0.075, 0.052, 0.034, 16)
	k.mat(GUSS, 0.65, 0.54)
	k.box(Vector3(0.178, 0.048, 0.118), 0.006,
		Vector3(-0.098, -0.321, 0.104))


# Treibstoffpumpe mit geripptem Elektromotor und zwei offenen Stutzen.

static func _pumpenflansch(k: MeshKit, p: Vector3, achse: Vector3,
		r: float) -> void:
	k.push_dir(p, achse)
	k.mat(GRUEN, 0.55, 0.53)
	_rohr(k, Vector3(0, -0.061, 0), Vector3.UP, r * 0.72, 0.015, 0.14, 16)
	k.mat(EISEN, 0.78, 0.43)
	_ring(k, Vector3.ZERO, Vector3.UP, r, r * 0.54, 0.033, 20)
	k.mat(STAHL, 0.83, 0.35)
	_ring(k, Vector3(0, 0.018, 0), Vector3.UP,
		r * 0.71, r * 0.54, 0.011, 20)
	_bolzenkreis(k, Vector3(0, 0.015, 0), Vector3.UP,
		r * 0.846, 0.01, 6)
	k.pop()


static func _pumpe(k: MeshKit) -> void:
	k.mat(GUSS, 0.69, 0.52)
	k.box(Vector3(0.8, 0.055, 0.7), 0.01, Vector3(0, -0.4225, 0))
	k.mat(GRUEN, 0.5, 0.58)
	for x: float in [-0.281, 0.281]:
		k.box(Vector3(0.079, 0.276, 0.51), 0.009,
			Vector3(x, -0.268, 0))
		k.mat(DUNKELGRUEN, 0.54, 0.6)
		k.push(Vector3(x, -0.269, 0), Vector3(0, 90, 0))
		_rahmen(k, Vector2(0.55, 0.26), Vector2(0.338, 0.136),
			0.037, 0.022, 0.092, 3)
		k.pop()
		k.mat(STAHL, 0.8, 0.4)
		for z: float in [-0.281, 0.281]:
			k.bolt(Vector3(x, -0.396, z), Vector3.UP, 0.018)
		k.mat(GRUEN, 0.5, 0.58)

	k.mat(HELLGRUEN, 0.46, 0.56)
	k.box(Vector3(0.734, 0.055, 0.54), 0.007, Vector3(0, -0.128, 0))
	k.mat(GUMMI, 0.06, 0.82)
	for x: float in [-0.222, 0.222]:
		for z: float in [-0.145, 0.145]:
			_zylinder(k, Vector3(x, -0.091, z), Vector3.UP, 0.038, 0.031, 12)

	var y := 0.112
	var axe := Vector3.RIGHT
	k.mat(DUNKELGRUEN, 0.54, 0.58)
	k.box(Vector3(0.286, 0.092, 0.352), 0.012, Vector3(0.181, -0.043, 0))
	k.mat(GRUEN, 0.5, 0.53)
	k.push_dir(Vector3(0.183, y, 0), axe)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.159), Vector2(0.145, -0.159),
		Vector2(0.16, -0.142), Vector2(0.16, 0.106),
		Vector2(0.151, 0.124), Vector2(0.137, 0.145),
		Vector2(0.119, 0.161), Vector2(0, 0.161)
	]), 24)
	k.pop()
	k.mat(HELLGRUEN, 0.48, 0.55)
	for j: int in range(14):
		var a := j * 360.0 / 14.0
		k.push(Vector3(0.172, y, 0), Vector3(a, 0, 0))
		k.box(Vector3(0.226, 0.031, 0.014), 0.003, Vector3(0, 0.166, 0))
		k.pop()

	k.mat(GUSS, 0.71, 0.49)
	_zylinder(k, Vector3(0.346, y, 0), axe, 0.132, 0.05, 24, 0.006)
	k.mat(EISEN, 0.74, 0.44)
	for j: int in range(8):
		var a := TAU * j / 8.0
		k.push(Vector3(0.372, y, 0), Vector3(rad_to_deg(a), 0, 0))
		k.box(Vector3(0.012, 0.078, 0.016), 0.002, Vector3(0, 0.076, 0))
		k.pop()
	k.mat(STAHL, 0.82, 0.36)
	_zylinder(k, Vector3(0.379, y, 0), axe, 0.034, 0.025, 16)

	k.mat(OCKER, 0.43, 0.56)
	k.box(Vector3(0.154, 0.099, 0.179), 0.009,
		Vector3(0.167, 0.292, -0.045))
	k.mat(GUSS, 0.67, 0.52)
	k.box(Vector3(0.166, 0.022, 0.191), 0.005,
		Vector3(0.167, 0.344, -0.045))
	k.mat(MESSING, 0.75, 0.39)
	_zylinder(k, Vector3(0.167, 0.294, -0.148), Vector3.BACK, 0.028, 0.045, 8)
	k.mat(GUMMI, 0.05, 0.82)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.167, 0.294, -0.159), Vector3(0.165, 0.265, -0.229),
		Vector3(0.223, 0.115, -0.247), Vector3(0.277, -0.057, -0.232),
		Vector3(0.278, -0.116, -0.198)
	]), 3), 0.013, 8)

	# Elastische Kupplung und Spiralgehaeuse.
	k.mat(STAHL, 0.81, 0.37)
	_zylinder(k, Vector3(-0.025, y, 0), axe, 0.063, 0.149, 16)
	k.mat(GUMMI, 0.07, 0.8)
	_zylinder(k, Vector3(-0.021, y, 0), axe, 0.085, 0.048, 16)
	k.mat(GRUEN, 0.52, 0.55)
	k.box(Vector3(0.214, 0.086, 0.336), 0.008, Vector3(-0.205, -0.048, 0))
	k.push_dir(Vector3(-0.187, y, 0), axe)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.116), Vector2(0.124, -0.116),
		Vector2(0.155, -0.103), Vector2(0.184, -0.071),
		Vector2(0.197, -0.024), Vector2(0.197, 0.038),
		Vector2(0.181, 0.071), Vector2(0.138, 0.101),
		Vector2(0.086, 0.115), Vector2(0, 0.115)
	]), 24)
	k.pop()
	k.mat(ROST, 0.63, 0.59)
	_ring(k, Vector3(-0.225, y, 0), axe, 0.208, 0.179, 0.035, 24)
	k.mat(STAHL, 0.8, 0.39)
	_bolzenkreis(k, Vector3(-0.242, y, 0), Vector3.LEFT, 0.19, 0.011, 8)

	_pumpenflansch(k, Vector3(-0.3765, y, 0), Vector3.LEFT, 0.111)
	_pumpenflansch(k, Vector3(-0.184, 0.4265, -0.053), Vector3.UP, 0.106)
	k.mat(GRUEN, 0.5, 0.55)
	_zylinder(k, Vector3(-0.184, 0.286, -0.053), Vector3.UP,
		0.078, 0.128, 16)
	k.mat(MESSING, 0.76, 0.41)
	_zylinder(k, Vector3(-0.18, 0.097, -0.203), Vector3.BACK, 0.033, 0.047, 8)
	k.mat(ROT, 0.48, 0.57)
	_zylinder(k, Vector3(-0.18, 0.097, -0.229), Vector3.BACK, 0.022, 0.022, 6)


# Werkzeugwand. Die Schattenkontur des dritten Schluessels bleibt leer.

static func _schluessel(k: MeshKit, laenge: float, farbe: Color) -> void:
	k.mat(farbe, 0.8, 0.39)
	k.push(Vector3(0, laenge * 0.5 - 0.046, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.018, -0.063), Vector2(-0.047, -0.035),
		Vector2(-0.056, 0.004), Vector2(-0.038, 0.043),
		Vector2(-0.024, 0.047), Vector2(-0.024, 0.006),
		Vector2(0, -0.008), Vector2(0.025, 0.006),
		Vector2(0.025, 0.042), Vector2(0.039, 0.035),
		Vector2(0.055, -0.002), Vector2(0.042, -0.037),
		Vector2(0.018, -0.063)
	]), 0.022, 0.0025)
	k.pop()
	k.box(Vector3(0.034, laenge - 0.117, 0.018), 0.003,
		Vector3(0, -0.017, 0))
	k.push(Vector3(0, -laenge * 0.5 + 0.032, 0))
	k.frame(MeshKit.ngon(0.037, 12, 15), MeshKit.ngon(0.02, 12, 15), 0.023)
	k.pop()
	k.mat(EISEN, 0.7, 0.47)
	k.box(Vector3(0.016, laenge * 0.41, 0.006), 0.001,
		Vector3(0, -0.018, -0.009))


static func _kette(k: MeshKit, a: Vector3, b: Vector3, durchhang: float,
		anzahl: int) -> void:
	var punkte := PackedVector3Array()
	for j: int in range(anzahl + 1):
		var t := float(j) / anzahl
		var p := a.lerp(b, t)
		p.y -= durchhang * 4.0 * t * (1.0 - t)
		p.z -= 0.017 * sin(t * PI)
		punkte.push_back(p)
	k.mat(EISEN, 0.77, 0.46)
	for j: int in range(anzahl):
		var p := punkte[j]
		var q := punkte[j + 1]
		var l := p.distance_to(q)
		k.push_dir((p + q) * 0.5, q - p)
		k.push(Vector3.ZERO, Vector3(0, 90 if j % 2 == 0 else 0, 0))
		_rahmen(k, Vector2(0.018, l + 0.012),
			Vector2(0.009, l + 0.003), 0.008, 0.004, 0.005, 1)
		k.pop()
		k.pop()


static func _werkzeugwand(k: MeshKit) -> void:
	k.mat(GRUEN, 0.47, 0.61)
	k.push(Vector3(0, 0, 0.06))
	_lochblech(k, 1.126, 0.918, 0.026, 9, 7, 0.013, 0.013)
	k.pop()
	k.mat(DUNKELGRUEN, 0.53, 0.6)
	k.push(Vector3(0, 0, 0.066))
	_rahmen(k, Vector2(1.2, 1.0), Vector2(1.094, 0.89),
		0.041, 0.016, 0.068, 3)
	k.pop()
	k.mat(HELLGRUEN, 0.49, 0.55)
	for y: float in [-0.397, 0.397]:
		k.box(Vector3(1.145, 0.046, 0.034), 0.004,
			Vector3(0, y, 0.079))
	for x: float in [-0.565, 0.565]:
		for y: float in [-0.46, 0.46]:
			k.mat(STAHL, 0.8, 0.39)
			k.bolt(Vector3(x, y, 0.035), Vector3.FORWARD, 0.014)

	# Werkzeugaufnahmen mit abgewinkelten, geschlossenen Stahlhaken.
	for x: float in [-0.411, -0.146, 0.126, 0.392]:
		k.mat(OCKER, 0.47, 0.56)
		k.box(Vector3(0.151, 0.062, 0.029), 0.004,
			Vector3(x, 0.291, 0.036))
		k.mat(STAHL, 0.8, 0.4)
		for s: float in [-1.0, 1.0]:
			k.tube(PackedVector3Array([
				Vector3(x + s * 0.033, 0.291, 0.044),
				Vector3(x + s * 0.033, 0.291, -0.034),
				Vector3(x + s * 0.033, 0.299, -0.046),
				Vector3(x + s * 0.033, 0.323, -0.046)
			]), 0.007, 8)

	k.push(Vector3(-0.411, 0.084, -0.021), Vector3(0, 0, -4))
	_schluessel(k, 0.505, STAHL)
	k.pop()

	# Schlosserhammer mit Holzstiel und gummiertem Griffende.
	k.mat(HOLZ_HELL, 0.03, 0.76)
	k.push(Vector3(-0.146, 0.067, -0.022), Vector3(0, 0, 3))
	k.box(Vector3(0.038, 0.494, 0.035), 0.007)
	k.mat(GUMMI, 0.05, 0.84)
	k.box(Vector3(0.047, 0.176, 0.044), 0.009, Vector3(0, -0.172, 0))
	k.mat(OCKER, 0.36, 0.62)
	k.box(Vector3(0.049, 0.021, 0.046), 0.004, Vector3(0, -0.095, 0))
	k.mat(GUSS, 0.78, 0.43)
	k.push(Vector3(0, 0.245, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.094, -0.031), Vector2(-0.038, -0.034),
		Vector2(0.033, -0.034), Vector2(0.097, -0.013),
		Vector2(0.097, 0.014), Vector2(0.033, 0.034),
		Vector2(-0.094, 0.031)
	]), 0.061, 0.004)
	k.pop()
	k.mat(STAHL, 0.84, 0.34)
	k.box(Vector3(0.019, 0.064, 0.062), 0.003, Vector3(-0.093, 0.245, 0))
	k.pop()

	# Leere Kontur aus aufgesetztem, duennem Markierungsprofil.
	k.mat(ELFENBEIN, 0.12, 0.7)
	k.push(Vector3(0.126, 0.069, 0.044))
	k.tube(PackedVector3Array([
		Vector3(-0.021, 0.246, 0), Vector3(-0.048, 0.23, 0),
		Vector3(-0.058, 0.193, 0), Vector3(-0.044, 0.161, 0),
		Vector3(-0.02, 0.143, 0), Vector3(-0.02, -0.167, 0),
		Vector3(-0.04, -0.19, 0), Vector3(-0.04, -0.224, 0),
		Vector3(-0.025, -0.245, 0), Vector3(0.025, -0.245, 0),
		Vector3(0.04, -0.224, 0), Vector3(0.04, -0.19, 0),
		Vector3(0.02, -0.167, 0), Vector3(0.02, 0.143, 0),
		Vector3(0.044, 0.161, 0), Vector3(0.058, 0.193, 0),
		Vector3(0.048, 0.23, 0), Vector3(0.021, 0.246, 0),
		Vector3(0.021, 0.201, 0), Vector3(0, 0.187, 0),
		Vector3(-0.021, 0.201, 0), Vector3(-0.021, 0.246, 0)
	]), 0.005, 6)
	k.pop()

	# Kombizange mit zwei getrennten, gekreuzten Schenkeln.
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.78, 0.4)
		k.push(Vector3(0.392, 0.173, -0.02 + s * 0.009),
			Vector3.ZERO, Vector3(s, 1, 1))
		k.extrude(PackedVector2Array([
			Vector2(-0.015, -0.035), Vector2(0.024, -0.104),
			Vector2(0.046, -0.112), Vector2(0.05, -0.093),
			Vector2(0.014, -0.013), Vector2(0.031, 0.038),
			Vector2(0.021, 0.144), Vector2(0.003, 0.157),
			Vector2(-0.007, 0.072), Vector2(-0.025, 0.027)
		]), 0.021, 0.002)
		k.mat(ROT, 0.12, 0.74)
		k.tube(PackedVector3Array([
			Vector3(0.035, -0.089, 0), Vector3(0.057, -0.147, 0),
			Vector3(0.062, -0.215, 0), Vector3(0.048, -0.289, 0)
		]), 0.017, 10)
		k.pop()
	k.mat(GUSS, 0.75, 0.45)
	_zylinder(k, Vector3(0.392, 0.17, -0.023), Vector3.BACK,
		0.023, 0.06, 12)

	# Zwei Verlustsicherungen mit wechselnder Gliedorientierung.
	k.mat(OCKER, 0.53, 0.58)
	for x: float in [-0.286, 0.523]:
		k.box(Vector3(0.055, 0.054, 0.075), 0.005,
			Vector3(x, -0.244, 0.012))
		k.mat(STAHL, 0.77, 0.4)
		_zylinder(k, Vector3(x, -0.244, -0.027), Vector3.BACK,
			0.014, 0.027, 10)
		k.mat(OCKER, 0.53, 0.58)
	_kette(k, Vector3(-0.397, -0.136, -0.029),
		Vector3(-0.286, -0.244, -0.032), 0.136, 10)
	_kette(k, Vector3(0.438, -0.104, -0.033),
		Vector3(0.523, -0.244, -0.032), 0.127, 10)

	# Auffangrinne mit hochgezogenen Enden.
	k.mat(DUNKELGRUEN, 0.56, 0.59)
	k.box(Vector3(1.11, 0.023, 0.151), 0.004,
		Vector3(0, -0.427, -0.0235))
	k.mat(OCKER, 0.48, 0.57)
	k.box(Vector3(1.11, 0.056, 0.017), 0.003,
		Vector3(0, -0.408, -0.0915))
	for x: float in [-0.546, 0.546]:
		k.box(Vector3(0.018, 0.062, 0.145), 0.003,
			Vector3(x, -0.407, -0.024))

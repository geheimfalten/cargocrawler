extends RefCounted

## Außenbauteile einer zivilen Reiseyacht.
## Konstruktionsmaße in Millimetern, Ausgabe in Metern.
## Ursprung mittig auf der rückwärtigen Montageebene bei Z = 0.
## Vorderseite -Z, oben +Y.
## Verkleidungen, Spanten und Beschläge sind getrennte Körper.
## Statisch ausgearbeitet, ohne ausgeführten Modellcheck.

const WEISS := Color("f4f4f0")
const ELFEN := Color("e8e4d8")
const GRAU := Color("c9ced0")
const CHROM := Color("d9dde0")
const GOLD := Color("c9a45a")
const GLAS := Color("a5c8cc")
const FUGE := Color("2a2f33")
const TITAN := Color("839096")
const GUMMI := Color("323b40")
const CYAN := Color("75e9ef")
const LICHT := Color("fff3d4")
const ROT := Color("ee514d")
const GRUEN := Color("58e3ae")
const LINSE := Color("49777f")
const KERAMIK := Color("dce5e4")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_fluegel_breit",
		"lx_heckflosse",
		"lx_turbine_flach",
		"lx_ftl_ring",
		"lx_antenne_gross",
		"lx_sensorleiste",
		"lx_scheinwerferarray",
		"lx_zusatztank_extern",
		"lx_landebein",
		"lx_einstiegsrampe",
		"lx_luke_rund",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"lx_fluegel_breit":
			_fluegel(k)
		"lx_heckflosse":
			_heckflosse(k)
		"lx_turbine_flach":
			_turbine(k)
		"lx_ftl_ring":
			_sprungring(k)
		"lx_antenne_gross":
			_antenne(k)
		"lx_sensorleiste":
			_sensorleiste(k)
		"lx_scheinwerferarray":
			_scheinwerfer(k)
		"lx_zusatztank_extern":
			_tank(k)
		"lx_landebein":
			_landebein(k)
		"lx_einstiegsrampe":
			_rampe(k)
		"lx_luke_rund":
			_luke(k)
		_:
			push_error("Unbekanntes Yachtteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [WEISS, ELFEN, GRAU, KERAMIK]:
		k.mat(c, 0.16, 0.29)
	elif c in [CHROM, GOLD, TITAN]:
		k.mat(c, 0.84, 0.23)
	elif c in [GLAS, LINSE]:
		k.mat(c, 0.26, 0.12)
	elif c in [CYAN, LICHT, ROT, GRUEN]:
		k.mat(c, 0.06, 0.18, 1.0)
	elif c == GUMMI:
		k.mat(c, 0.02, 0.72)
	else:
		k.mat(c, 0.27, 0.43)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase := 0.0, rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, c: Color, n := 16, fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 8
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length(), c, n)


static func _steg(
	k: MeshKit, a: Vector3, b: Vector3,
	w: float, t: float, c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_stoff(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(Vector3(w, d.length(), t))
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color, n := 24, m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _profil(
	k: MeshKit, p: Vector3, achse: Vector3,
	profil: PackedVector2Array, c: Color, n := 24
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.lathe(profil, n, 38.0)
	k.pop()


static func _huelse(
	k: MeshKit, p: Vector3, achse: Vector3,
	ra: float, ri: float, h: float, c: Color, n := 20
) -> void:
	var t := h * 0.5
	_profil(k, p, achse, PackedVector2Array([
		Vector2(ra, -t),
		Vector2(ra, t),
		Vector2(ri, t),
		Vector2(ri, -t),
		Vector2(ra, -t),
	]), c, n)


static func _rohr(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 12
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_huelse(k, (a + b) * 0.5, d, r, r - 5, d.length(), c, n)


static func _zug(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color, n := 8
) -> void:
	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var d := (b - a).normalized()
		if i > 0:
			a -= d * r * 0.65
		if i < punkte.size() - 2:
			b += d * r * 0.65
		_stab(k, a, b, r, c, n)


static func _schraube(
	k: MeshKit, p: Vector3, n: Vector3, r := 8.0
) -> void:
	_rad(k, p, n, r * 1.3, 5, TITAN, 10)
	_rad(k, p + n.normalized() * 3, n, r, 7, CHROM, 8, 1)


## Geschlossenes Blech mit eigener Innenfläche und vier Randflächen.
static func _blech(
	k: MeshKit, punkte: PackedVector3Array,
	normal: Vector3, dicke: float, c: Color
) -> void:
	if punkte.size() < 3:
		return

	var n := normal.normalized()
	var p := punkte.duplicate()
	if (p[1] - p[0]).cross(p[2] - p[0]).dot(n) > 0.0:
		p.reverse()

	var innen := PackedVector3Array()
	for q: Vector3 in p:
		innen.push_back(q - n * dicke)

	_stoff(k, c)

	for i: int in range(1, p.size() - 1):
		k.tri(
			k.vert(p[0], n),
			k.vert(p[i], n),
			k.vert(p[i + 1], n)
		)
		k.tri(
			k.vert(innen[0], -n),
			k.vert(innen[i + 1], -n),
			k.vert(innen[i], -n)
		)

	for i: int in p.size():
		var j := (i + 1) % p.size()
		var rand := n.cross(p[j] - p[i]).normalized()
		k.quad(
			k.vert(p[i], rand, 0.5),
			k.vert(innen[i], rand, 0.5),
			k.vert(innen[j], rand, 0.5),
			k.vert(p[j], rand, 0.5)
		)


static func _platte(
	k: MeshKit, a: Vector3, b: Vector3,
	c: Vector3, d: Vector3, normal: Vector3,
	farbe: Color, dicke := 10.0
) -> void:
	_blech(k, PackedVector3Array([a, b, c, d]),
		normal, dicke, farbe)


static func _haut(
	k: MeshKit, a: Vector3, b: Vector3,
	c: Vector3, d: Vector3, richtung: Vector3,
	farbe: Color, dicke := 10.0
) -> void:
	var n := (b - a).cross(d - a).normalized()
	if n.dot(richtung) < 0:
		n = -n
	_platte(k, a, b, c, d, n, farbe, dicke)


static func _rahmen(
	k: MeshKit, p: Vector3, w: float, h: float,
	t: float, rand: float, radius: float, c: Color
) -> void:
	_stoff(k, c)
	k.push(p)
	k.frame(
		MeshKit.round_rect(w, h, radius, 4),
		MeshKit.round_rect(w - rand * 2, h - rand * 2,
			maxf(1, radius - rand), 4),
		t
	)
	k.pop()


# ---------------------------------------------------------------------------
# Pfeilflügel
# ---------------------------------------------------------------------------

static func _profilpunkt(
	s: float, t: float, u: float, oben: float
) -> Vector3:
	var x := s * 6960.0 * t
	var vorne := lerpf(-5000, -1800, t)
	var hinten := lerpf(-22, -390, t)
	var z := lerpf(vorne, hinten, u)
	var dicke := lerpf(231, 65, t)
	var form := sqrt(maxf(0, sin(PI * pow(u, 0.72))))
	var y := oben * (15.0 + (dicke - 15.0) * form)
	return Vector3(x, y, z)


static func _fluegel(k: MeshKit) -> void:
	var uwerte: Array[float] = [
		0.0, 0.014, 0.045, 0.10, 0.19,
		0.32, 0.48, 0.64, 0.79, 0.90, 1.0,
	]

	for s: float in [-1.0, 1.0]:
		for i: int in 10:
			var ta := float(i) / 10.0
			var tb := float(i + 1) / 10.0

			for j: int in range(uwerte.size() - 1):
				var ua := uwerte[j]
				var ub := uwerte[j + 1]

				for o: float in [-1.0, 1.0]:
					var a := _profilpunkt(s, ta, ua, o)
					var b := _profilpunkt(s, tb, ua, o)
					var c := _profilpunkt(s, tb, ub, o)
					var d := _profilpunkt(s, ta, ub, o)

					var farbe := WEISS if o > 0 else ELFEN

					if j >= 8 and i in [3, 4, 5, 6, 7, 8]:
						farbe = GRAU if o < 0 else ELFEN

					if j == 0:
						farbe = CHROM

					_haut(k, a, b, c, d, Y * o, farbe)

					if j == 8:
						_stab(k, a, b, 7, FUGE, 6)

					if j == 2 and o > 0:
						_stab(k, a - Y * 2, b - Y * 2, 6, GOLD, 6)

			for u: float in [0.0, 1.0]:
				var a := _profilpunkt(s, ta, u, 1)
				var b := _profilpunkt(s, tb, u, 1)
				var c := _profilpunkt(s, tb, u, -1)
				var d := _profilpunkt(s, ta, u, -1)

				_haut(k, a, b, c, d,
					V if u == 0 else Z,
					CHROM if u == 0 else GRAU)

			# Profilspanten und auswechselbare Klappenlager.
			for j: int in range(uwerte.size() - 1):
				var ua := uwerte[j]
				var ub := uwerte[j + 1]
				var t := tb

				var a := _profilpunkt(s, t, ua, 1)
				var b := _profilpunkt(s, t, ub, 1)
				var c := _profilpunkt(s, t, ub, -1)
				var d := _profilpunkt(s, t, ua, -1)

				_platte(k, a, b, c, d, X * s,
					WEISS if i == 9 else TITAN, 12)

			if i in [2, 4, 6, 8]:
				var p := _profilpunkt(s, tb, 0.79, -1)
				_rad(k, p + Y * 14, X, 27, 177, TITAN, 10)
				_rad(k, p + Y * 14, X, 18, 205, GOLD, 10)

		# Längsholme laufen durch sämtliche Rippen.
		for u: float in [0.22, 0.55, 0.77]:
			for i: int in 10:
				var a := float(i) / 10.0
				var b := float(i + 1) / 10.0

				var pa := _profilpunkt(s, a, u, 1)
				var pb := _profilpunkt(s, b, u, 1)
				var pc := _profilpunkt(s, b, u, -1)
				var pd := _profilpunkt(s, a, u, -1)

				_haut(k, pa, pb, pc, pd, Z, GRAU, 12)

		var licht := ROT if s < 0 else GRUEN

		_b(k, Vector3(s * 6968, 0, -1120),
			Vector3(64, 112, 486), WEISS, 15)
		_b(k, Vector3(s * 6986, 0, -1190),
			Vector3(28, 79, 274), licht, 10)
		_b(k, Vector3(s * 6970, 0, -862),
			Vector3(54, 92, 83), CHROM, 8)

	# Mittige Wurzelverkleidung.
	for o: float in [-1.0, 1.0]:
		_b(k, Vector3(0, o * 244, -1560),
			Vector3(980, 12, 2580), ELFEN, 4)

		for x: float in [-475.0, 475.0]:
			_b(k, Vector3(x, o * 186, -1560),
				Vector3(18, 128, 2580), GRAU)

	for x: float in [-475.0, 0.0, 475.0]:
		_b(k, Vector3(x, 0, -138),
			Vector3(24, 475, 276), TITAN)

	_b(k, Vector3(0, 0, -6),
		Vector3(985, 493, 12), WEISS, 4)


# ---------------------------------------------------------------------------
# Heckflosse
# ---------------------------------------------------------------------------

static func _finnenpunkt(
	t: float, u: float, s: float
) -> Vector3:
	var y := -1300.0 + t * 2550.0
	var vorne := lerpf(-3200, -1170, t)
	var hinten := lerpf(-36, -92, t)
	var x := s * (12 + lerpf(158, 36, t) *
		sqrt(maxf(0, sin(PI * pow(u, 0.76)))))
	return Vector3(x, y, lerpf(vorne, hinten, u))


static func _heckflosse(k: MeshKit) -> void:
	var uwerte: Array[float] = [
		0.0, 0.025, 0.08, 0.18, 0.33,
		0.53, 0.73, 0.83, 1.0,
	]

	for i: int in 9:
		var ta := float(i) / 9.0
		var tb := float(i + 1) / 9.0

		for j: int in range(uwerte.size() - 1):
			var ua := uwerte[j]
			var ub := uwerte[j + 1]

			for s: float in [-1.0, 1.0]:
				var a := _finnenpunkt(ta, ua, s)
				var b := _finnenpunkt(tb, ua, s)
				var c := _finnenpunkt(tb, ub, s)
				var d := _finnenpunkt(ta, ub, s)

				_haut(k, a, b, c, d, X * s,
					ELFEN if j >= 6 else WEISS)

				if j == 6:
					_stab(k, a, b, 7, FUGE, 6)

				if j == 2:
					_stab(k, a, b, 5, GOLD, 6)

			_platte(k,
				_finnenpunkt(tb, ua, -1),
				_finnenpunkt(tb, ub, -1),
				_finnenpunkt(tb, ub, 1),
				_finnenpunkt(tb, ua, 1),
				Y, WEISS if i == 8 else TITAN, 12)

		for u: float in [0.0, 1.0]:
			_haut(k,
				_finnenpunkt(ta, u, -1),
				_finnenpunkt(tb, u, -1),
				_finnenpunkt(tb, u, 1),
				_finnenpunkt(ta, u, 1),
				V if u == 0 else Z, CHROM)

		if i in [1, 4, 7]:
			var p := _finnenpunkt(tb, 0.73, 1)
			p.x = 0
			_rad(k, p, Y, 37, 143, TITAN, 10)
			_rad(k, p, Y, 23, 167, GOLD, 10)

	for j: int in range(uwerte.size() - 1):
		_platte(k,
			_finnenpunkt(0, uwerte[j], -1),
			_finnenpunkt(0, uwerte[j + 1], -1),
			_finnenpunkt(0, uwerte[j + 1], 1),
			_finnenpunkt(0, uwerte[j], 1),
			-Y, GRAU, 12)

	_b(k, Vector3(0, -1294, -1550),
		Vector3(350, 12, 3100), ELFEN, 4)
	_b(k, Vector3(0, -1194, -18),
		Vector3(310, 212, 36), GRAU, 5)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 156, -1289, -2880),
			Vector3(s * 156, -1289, -220), 8, GOLD, 7)

	_b(k, Vector3(0, 1253, -667),
		Vector3(103, 53, 634), CHROM, 10)
	_b(k, Vector3(0, 1282, -667),
		Vector3(81, 36, 473), LICHT, 12)


# ---------------------------------------------------------------------------
# Flache Turbine
# ---------------------------------------------------------------------------

static func _turbinenpunkt(
	a: float, z: float, w: float, h: float
) -> Vector3:
	var x := cos(a)
	var y := sin(a)
	return Vector3(
		signf(x) * pow(absf(x), 0.62) * w,
		signf(y) * pow(absf(y), 0.76) * h,
		z
	)


static func _turbine(k: MeshKit) -> void:
	var stationen: Array = [
		[-4000.0, 1390.0, 355.0],
		[-3920.0, 1500.0, 432.0],
		[-3680.0, 1575.0, 477.0],
		[-3100.0, 1600.0, 500.0],
		[-2100.0, 1595.0, 495.0],
		[-1200.0, 1500.0, 452.0],
		[-410.0, 1330.0, 363.0],
		[-120.0, 1280.0, 327.0],
	]

	const N := 28

	for i: int in range(stationen.size() - 1):
		var a: Array = stationen[i]
		var b: Array = stationen[i + 1]

		for j: int in N:
			var u := TAU * float(j) / N
			var v := TAU * float(j + 1) / N
			var p := _turbinenpunkt(u, a[0], a[1], a[2])
			var q := _turbinenpunkt(v, a[0], a[1], a[2])
			var r := _turbinenpunkt(v, b[0], b[1], b[2])
			var t := _turbinenpunkt(u, b[0], b[1], b[2])
			var normal := Vector3(cos(u), sin(u), 0)

			_haut(k, p, q, r, t, normal,
				ELFEN if j >= N / 2 else WEISS)

			if i in [1, 4]:
				_stab(k, p, q, 6, FUGE, 6)

			if j in [0, 14]:
				_stab(k, p, t, 7, GOLD, 6)

			# Schmale, nach innen ragende Spanten.
			var innen_p := Vector3(p.x * 0.92, p.y * 0.81, p.z)
			var innen_q := Vector3(q.x * 0.92, q.y * 0.81, q.z)

			_platte(k, p, q, innen_q, innen_p, V,
				CHROM if i == 0 else TITAN, 12)

	# Ansaugschlitz mit einzelnen Leitschaufeln.
	_rahmen(k, Vector3(0, 0, -3970),
		2780, 710, 60, 59, 270, CHROM)

	for i: int in 17:
		var x := -1170.0 + i * 146.25
		var h := 575.0 - 165.0 * pow(absf(x) / 1170.0, 4)
		_b(k, Vector3(x, 0, -3870),
			Vector3(16, h, 220), TITAN, 2,
			Vector3(0, 17, 0))

	_b(k, Vector3(0, 0, -3840),
		Vector3(2770, 31, 74), FUGE, 3)

	# Zwei sichtbare, flach eingelassene Schaufelräder.
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 675, 0, -3440)

		_huelse(k, p, Z, 405, 381, 165, TITAN, 24)
		_rad(k, p, Z, 108, 225, CHROM, 16, 5)
		_rad(k, p + V * 118, Z, 78, 35, GOLD, 14, 4)

		for i: int in 14:
			var a := TAU * float(i) / 14.0
			var d := Vector3(cos(a), sin(a), 0)
			var t := Vector3(-sin(a), cos(a), 0)

			_platte(k,
				p + d * 87 - t * 21 - Z * 48,
				p + d * 376 + t * 13 + Z * 41,
				p + d * 375 + t * 75 + Z * 31,
				p + d * 90 + t * 18 - Z * 53,
				V, GRAU, 9)

		for t: float in [-1.0, 1.0]:
			_stab(k, p + X * t * 360,
				p + X * t * 840, 34, EISEN_FARBE(), 8)

		_stab(k, p + Y * 362,
			p + Y * 456, 33, TITAN, 8)
		_stab(k, p - Y * 362,
			p - Y * 456, 33, TITAN, 8)

	# Zwei getrennte Auslasskanäle und verstellbare Schubklappen.
	for s: float in [-1.0, 1.0]:
		var x := s * 623

		_rahmen(k, Vector3(x, 0, -143),
			1230, 595, 212, 39, 132, TITAN)
		_rahmen(k, Vector3(x, 0, -31),
			1220, 577, 62, 31, 124, CHROM)

		for y: float in [-211.0, 211.0]:
			_b(k, Vector3(x, y, -181),
				Vector3(1064, 23, 332), GRAU, 3,
				Vector3(signf(y) * 12, 0, 0))
			_rad(k, Vector3(x, y, -289),
				X, 23, 1150, TITAN, 10)

		for j: int in 5:
			_b(k, Vector3(x, -138 + j * 69, -326),
				Vector3(1120, 15, 112), FUGE, 2)

	_b(k, Vector3(0, 0, -167),
		Vector3(64, 612, 291), WEISS, 8)


static func EISEN_FARBE() -> Color:
	return TITAN


# ---------------------------------------------------------------------------
# Kompakter Sprungring
# ---------------------------------------------------------------------------

static func _sprungring(k: MeshKit) -> void:
	var p := Vector3(0, 0, -500)

	# Tragende Ringe mit freien, durchgehenden Innenöffnungen.
	for z: float in [-915.0, -85.0]:
		_huelse(k, Vector3(0, 0, z), Z,
			1741, 1350, 65, TITAN, 40)

	_huelse(k, p, Z, 1790, 1780, 848, WEISS, 48)
	_huelse(k, p, Z, 1372, 1362, 851, GRAU, 40)

	for i: int in 24:
		var a := TAU * float(i) / 24.0
		var b := TAU * float(i + 1) / 24.0
		var u := Vector3(cos(a), sin(a), 0)
		var v := Vector3(cos(b), sin(b), 0)

		for z: float in [-1000.0, 0.0]:
			var n := V if z < 0 else Z
			var farbe := WEISS if i % 4 != 2 else ELFEN

			_platte(k,
				u * 1800 + Z * z,
				v * 1800 + Z * z,
				v * 1510 + Z * z,
				u * 1510 + Z * z,
				n, farbe, 10)

			_platte(k,
				u * 1514 + Z * z,
				v * 1514 + Z * z,
				v * 1380 + Z * z,
				u * 1380 + Z * z,
				n, GRAU, 10)

			_stab(k, u * 1390 + Z * (z - n.z * 5),
				u * 1790 + Z * (z - n.z * 5), 7, FUGE, 6)

		# Radialspanten stellen die Verbindung der Deckschalen her.
		_platte(k,
			u * 1380 + Z * -993,
			u * 1786 + Z * -993,
			u * 1786 + Z * -7,
			u * 1380 + Z * -7,
			Vector3(-u.y, u.x, 0), TITAN, 12)

		var mitte := (u + v).normalized()
		var richtung := Vector3(-mitte.y, mitte.x, 0)

		if i % 3 == 0:
			_stab(k, mitte * 1366 + Z * -489,
				mitte * 1730 + Z * -489, 71, GRAU, 10)

			for j: int in 5:
				_huelse(k,
					mitte * (1411 + j * 62) + Z * -489,
					mitte, 101, 67, 45, GOLD, 12)

			_stab(k, mitte * 1371 + Z * -786,
				mitte * 1432 + Z * -489, 33, CHROM, 8)

		if i == 16:
			_b(k, mitte * 1652 + Z * -984,
				Vector3(226, 318, 24), ELFEN, 5,
				Vector3(0, 0, rad_to_deg(a) + 7.5))

			_stab(k, mitte * 1648 + richtung * 79 + Z * -991,
				mitte * 1648 - richtung * 79 + Z * -991,
				9, GOLD, 8)

	for z: float in [-760.0, -500.0, -240.0]:
		_huelse(k, Vector3(0, 0, z),
			Z, 1369, 1330, 94, CYAN, 40)

	for z: float in [-960.0, -40.0]:
		_huelse(k, Vector3(0, 0, z),
			Z, 1798, 1730, 80, CHROM, 48)
		_huelse(k, Vector3(0, 0, z),
			Z, 1395, 1340, 80, GOLD, 40)


# ---------------------------------------------------------------------------
# Parabolantenne
# ---------------------------------------------------------------------------

static func _antenne(k: MeshKit) -> void:
	var fuss := Vector3(0, -1500, -900)

	_rad(k, fuss + Y * 33, Y, 540, 66, GRAU, 24, 7)
	_huelse(k, fuss + Y * 119, Y,
		475, 451, 129, WEISS, 24)

	_profil(k, fuss, Y, PackedVector2Array([
		Vector2(480, 98),
		Vector2(480, 162),
		Vector2(450, 231),
		Vector2(393, 307),
		Vector2(304, 371),
		Vector2(196, 408),
		Vector2(138, 412),
		Vector2(138, 400),
		Vector2(193, 396),
		Vector2(298, 359),
		Vector2(384, 296),
		Vector2(439, 225),
		Vector2(468, 159),
		Vector2(468, 98),
		Vector2(480, 98),
	]), ELFEN, 24)

	_rad(k, fuss + Y * 420, Y, 152, 108, TITAN, 16)
	_rohr(k, fuss + Y * 439, fuss + Y * 1820,
		114, WEISS, 16)

	for i: int in 3:
		var a := TAU * float(i) / 3.0
		var d := Vector3(cos(a), 0, sin(a))

		_b(k, fuss + d * 700 + Y * 31,
			Vector3(263, 62, 238), ELFEN, 8)
		_rohr(k, fuss + d * 700 + Y * 44,
			fuss + d * 66 + Y * 940, 47, CHROM, 10)

		_stab(k, fuss + d * 463 + Y * 42,
			fuss + d * 708 + Y * 42, 42, TITAN)

	_rad(k, Vector3(0, 300, -900), X,
		232, 520, GRAU, 16, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 232, 98, -763),
			Vector3(66, 499, 337), WEISS, 15)
		_rad(k, Vector3(s * 268, 300, -900),
			X, 125, 68, CHROM, 16, 4)
		_rad(k, Vector3(s * 306, 300, -900),
			X, 62, 31, GOLD, 12, 3)

	var mitte := Vector3(0, 300, -530)
	var profil := PackedVector2Array()

	for i: int in 13:
		var r := 80.0 + float(i) * 1120.0 / 12.0
		profil.push_back(Vector2(r, -430 * pow(r / 1200.0, 2)))

	for i: int in range(12, -1, -1):
		var r := 80.0 + float(i) * 1120.0 / 12.0
		profil.push_back(Vector2(r, -430 * pow(r / 1200.0, 2) + 10))

	profil.push_back(profil[0])
	_profil(k, mitte, Z, profil, WEISS, 32)

	_huelse(k, mitte + V * 425,
		Z, 1200, 1172, 36, GOLD, 32)

	_rad(k, mitte + Z * 5, Z,
		113, 127, TITAN, 16, 4)
	_rad(k, Vector3(0, 300, -668),
		Z, 160, 303, GRAU, 16, 4)

	# Radiale Versteifungen auf der Rückseite der Schale.
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var d := Vector3(cos(a), sin(a), 0)

		var linie := PackedVector3Array()
		for j: int in 7:
			var r := 91.0 + j * 182.0
			linie.push_back(mitte + d * r +
				Z * (15 - 430 * pow(r / 1200.0, 2)))
		_zug(k, linie, 15, GRAU, 6)

		if i % 2 == 0:
			_stab(k, mitte + d * 1160 + V * 399,
				Vector3(0, 300, -2160), 16, CHROM, 8)

	_rad(k, Vector3(0, 300, -2190), Z,
		96, 263, TITAN, 16, 5)
	_rad(k, Vector3(0, 300, -2352), Z,
		127, 96, ELFEN, 16, 4)
	_rad(k, Vector3(0, 300, -2394), Z,
		71, 12, LINSE, 16)

	_b(k, Vector3(0, -1450, -241),
		Vector3(525, 100, 482), GRAU, 5)
	_b(k, Vector3(0, -1420, -474),
		Vector3(243, 146, 269), TITAN, 4)


# ---------------------------------------------------------------------------
# Sensoren und Scheinwerfer
# ---------------------------------------------------------------------------

static func _leiste(
	k: MeshKit, w: float, h: float, t: float
) -> void:
	_b(k, Vector3(0, 0, -6),
		Vector3(w, h, 12), GRAU, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, s * (h * 0.5 - 6), -t * 0.5),
			Vector3(w, 12, t), WEISS, 4)
		_b(k, Vector3(s * (w * 0.5 - 6), 0, -t * 0.5),
			Vector3(12, h - 12, t), ELFEN, 4)

		_b(k, Vector3(0, s * (h * 0.5 - 24), -t + 8),
			Vector3(w - 18, 18, 25), CHROM, 3)

	for i: int in 7:
		var x := lerpf(-w * 0.45, w * 0.45, float(i) / 6.0)
		_b(k, Vector3(x, 0, -t * 0.5),
			Vector3(12, h - 15, t - 8), TITAN)

	_b(k, Vector3(0, 0, -t + 5),
		Vector3(w - 20, h - 20, 10), ELFEN)


static func _sensorleiste(k: MeshKit) -> void:
	_leiste(k, 3000, 500, 300)

	for i: int in 3:
		var x := -920.0 + i * 920.0

		_rad(k, Vector3(x, 0, -334),
			Z, 213, 91, GRAU, 20, 6)
		_huelse(k, Vector3(x, 0, -412),
			Z, 192, 162, 115, CHROM, 20)
		_ring(k, Vector3(x, 0, -464),
			Z, 177, 11, GOLD, 20, 6)

		if i == 0:
			_rad(k, Vector3(x, 0, -460),
				Z, 164, 23, LINSE, 24, 6)
			_rad(k, Vector3(x, 0, -476),
				Z, 128, 12, GLAS, 20, 4)
			_ring(k, Vector3(x, 0, -484),
				Z, 81, 6, CYAN, 18, 5)

		elif i == 1:
			_rad(k, Vector3(x, 0, -455),
				Z, 165, 34, FUGE, 20)
			_b(k, Vector3(x, 0, -474),
				Vector3(261, 29, 12), CYAN, 4)

			for y: float in [-68.0, 68.0]:
				_b(k, Vector3(x, y, -476),
					Vector3(237, 61, 14), TITAN, 4)

		else:
			_rad(k, Vector3(x, 0, -453),
				Z, 165, 29, KERAMIK, 20)
			for j: int in 8:
				var a := TAU * float(j) / 8.0
				var p := Vector3(x + cos(a) * 105,
					sin(a) * 105, -478)
				_rad(k, p, Z, 30, 42, GOLD, 10)
				_rad(k, p + V * 22, Z, 21, 12, LINSE, 10)

			_rad(k, Vector3(x, 0, -490),
				Z, 51, 65, TITAN, 12)

	for s: float in [-1.0, 1.0]:
		for y: float in [-106.0, 106.0]:
			var x := s * 1325
			_rad(k, Vector3(x, y, -324),
				Z, 39, 76, TITAN, 10)
			_rad(k, Vector3(x, y, -464),
				Z, 17, 246, CHROM, 10)
			_rad(k, Vector3(x, y, -585),
				Z, 23, 30, KERAMIK, 10)

	_huelse(k, Vector3(426, -115, -342),
		Z, 68, 43, 107, GUMMI, 12)
	_stab(k, Vector3(426, -115, -378),
		Vector3(575, -115, -378), 35, GUMMI)
	_b(k, Vector3(575, -115, -338),
		Vector3(88, 98, 96), TITAN, 4)


static func _scheinwerfer(k: MeshKit) -> void:
	_leiste(k, 2400, 500, 276)

	for i: int in 7:
		var x := -990.0 + i * 330.0
		var p := Vector3(x, 0, -345)

		_rad(k, Vector3(x, 0, -303), Z,
			157, 71, GRAU, 18, 4)

		_profil(k, p, Z, PackedVector2Array([
			Vector2(47, 28),
			Vector2(89, 0),
			Vector2(132, -76),
			Vector2(150, -126),
			Vector2(150, -142),
			Vector2(139, -142),
			Vector2(139, -126),
			Vector2(121, -81),
			Vector2(81, -7),
			Vector2(39, 21),
			Vector2(47, 28),
		]), CHROM, 18)

		_rad(k, p + Z * 5, Z, 48, 62, LICHT, 14, 4)
		_huelse(k, Vector3(x, 0, -476),
			Z, 157, 135, 47, WEISS, 20)
		_rad(k, Vector3(x, 0, -491),
			Z, 140, 4, GLAS, 20)
		_ring(k, Vector3(x, 0, -492),
			Z, 147, 7, GOLD, 20, 5)

		for s: float in [-1.0, 1.0]:
			_schraube(k, Vector3(x, s * 188, -276), V, 8)

	_b(k, Vector3(0, -207, -331),
		Vector3(246, 74, 124), TITAN, 5)
	_huelse(k, Vector3(0, -207, -404),
		Z, 38, 22, 45, GUMMI, 12)


# ---------------------------------------------------------------------------
# Externer Tank
# ---------------------------------------------------------------------------

static func _tank(k: MeshKit) -> void:
	const R := 690.0
	const HALB := 1560.0
	var p := Vector3(0, 0, -2250)

	# Walzenmantel aus fünf einzelnen Hohlzylindern.
	for i: int in 5:
		var z := -HALB + (i + 0.5) * 624.0

		_huelse(k, p + Z * z, Z,
			R, R - 10, 624, WEISS if i % 2 == 0 else ELFEN, 28)

		if i < 4:
			_huelse(k, p + Z * (z + 312), Z,
				R + 3, R - 22, 25, GRAU, 28)

	for s: float in [-1.0, 1.0]:
		var profil := PackedVector2Array()

		for i: int in 11:
			var a := PI * 0.5 * float(i) / 10.0
			profil.push_back(Vector2(
				maxf(0, R * cos(a)),
				R * sin(a)
			))

		for i: int in range(10, -1, -1):
			var a := PI * 0.5 * float(i) / 10.0
			profil.push_back(Vector2(
				maxf(0, (R - 10) * cos(a)),
				(R - 10) * sin(a)
			))

		profil.push_back(profil[0])

		_profil(k, p + Z * s * HALB, Z * s,
			profil, WEISS, 28)

		_huelse(k, p + Z * s * HALB,
			Z, 696, 674, 32, CHROM, 28)

		var mitte := p + Z * s * 1050

		_huelse(k, mitte, Z, 723, 686, 143, GRAU, 28)
		_huelse(k, mitte, Z, 729, 718, 29, GOLD, 28)

		for dx: float in [-1.0, 1.0]:
			_b(k, mitte + Vector3(dx * 214, 658, 0),
				Vector3(152, 145, 203), ELFEN, 8)
			_rad(k, mitte + Vector3(dx * 214, 710, 0),
				X, 40, 184, CHROM, 12, 3)

		_b(k, mitte + Y * 732,
			Vector3(579, 36, 245), TITAN, 4)

		_stab(k, mitte + Vector3(-183, 703, 0),
			mitte + Vector3(183, 703, 0), 22, GOLD)

	# Anschlussventil innerhalb des Durchmessers der Tragbeschläge.
	_rad(k, p + X * 694, X, 96, 77, CHROM, 16)
	_rad(k, p + X * 735, X, 73, 30, GOLD, 12)
	_rad(k, p + X * 748, X, 44, 4, FUGE, 12)

	# Geschütztes Schauglas längs der Steuerbordseite.
	_b(k, p + Vector3(-695, 0, 0),
		Vector3(36, 141, 1480), TITAN, 5)
	_b(k, p + Vector3(-717, 0, 0),
		Vector3(12, 104, 1396), LINSE, 3)
	_b(k, p + Vector3(-725, 0, -215),
		Vector3(6, 68, 945), CYAN)
	_b(k, p + Vector3(-730, 0, 0),
		Vector3(4, 111, 1410), GLAS)

	for i: int in 11:
		_b(k, p + Vector3(-735, 34, -645 + i * 129),
			Vector3(8, 42 if i % 5 == 0 else 24, 8), CHROM)


# ---------------------------------------------------------------------------
# Fahrwerk, Rampe und Luke
# ---------------------------------------------------------------------------

static func _landebein(k: MeshKit) -> void:
	_b(k, Vector3(0, 662, -71),
		Vector3(559, 276, 142), GRAU, 10)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 187, 554, -204),
			Vector3(58, 353, 253), WEISS, 9)
		_rad(k, Vector3(s * 187, 420, -281),
			X, 104, 91, TITAN, 14, 4)
		_rad(k, Vector3(s * 238, 420, -281),
			X, 59, 29, GOLD, 12)

	_rad(k, Vector3(0, 420, -281), X,
		57, 501, CHROM, 14)

	var a := Vector3(0, 419, -281)
	var b := Vector3(0, -663, -521)
	var d := (b - a).normalized()

	_huelse(k, a.lerp(b, 0.29), d,
		116, 95, 663, WEISS, 16)
	_rad(k, a.lerp(b, 0.74), d,
		88, 590, CHROM, 16, 3)

	for t: float in [0.08, 0.53, 0.57]:
		_huelse(k, a.lerp(b, t), d,
			129, 83, 68, TITAN, 16)

	for i: int in 8:
		_ring(k, a.lerp(b, 0.61 + i * 0.033),
			d, 93, 10, GUMMI, 14, 5)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 171, 453, -220),
			Vector3(s * 119, -107, -554),
			28, TITAN, 10)
		_stab(k, Vector3(s * 119, -107, -554),
			Vector3(s * 56, -553, -491),
			24, CHROM, 10)
		_rad(k, Vector3(s * 119, -107, -554),
			X, 45, 80, GOLD, 10)

	_rad(k, Vector3(0, -664, -521),
		X, 85, 299, TITAN, 12)
	_rad(k, Vector3(0, -735, -521),
		Y, 267, 72, GRAU, 20, 9)
	_rad(k, Vector3(0, -782, -521),
		Y, 279, 36, GUMMI, 20, 4)

	# Verkleidungsklappe mit separatem Rand und Scharnier.
	_b(k, Vector3(0, 41, -105),
		Vector3(600, 1020, 12), WEISS, 4)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 287, 41, -124),
			Vector3(20, 1015, 48), ELFEN, 3)
		_rad(k, Vector3(s * 235, 540, -115),
			X, 25, 115, CHROM, 10)


static func _rampe(k: MeshKit) -> void:
	for i: int in 6:
		var z := -200.0 - i * 400

		_b(k, Vector3(0, -88, z),
			Vector3(1360, 12, 400), WEISS)
		_b(k, Vector3(0, -76, z),
			Vector3(1240, 14, 394), GUMMI, 2)

		for j: int in 5:
			_b(k, Vector3(0, -67, z - 155 + j * 77),
				Vector3(1190, 8, 19), TITAN, 2)

		_b(k, Vector3(0, -121, z),
			Vector3(1340, 58, 61), GRAU, 2)

	for s: float in [-1.0, 1.0]:
		var x := s * 662

		_b(k, Vector3(x, -102, -1200),
			Vector3(76, 96, 2400), ELFEN, 5)

		_rohr(k, Vector3(x, 129, -2240),
			Vector3(x, 129, -153), 21, CHROM, 10)

		for z: float in [-2240.0, -1520.0, -827.0, -153.0]:
			_stab(k, Vector3(x, -92, z),
				Vector3(x, 129, z), 18, CHROM)
			_rad(k, Vector3(x, -42, z), Y,
				30, 45, GOLD, 10)

		_b(k, Vector3(s * 608, -62, -1200),
			Vector3(15, 12, 2360), GOLD)

	for i: int in 7:
		_rad(k, Vector3(-552 + i * 184, -93, -46),
			X, 46, 179,
			TITAN if i % 2 == 0 else CHROM, 12)

	_rad(k, Vector3(0, -93, -46), X, 24, 1350, GOLD, 12)


static func _luke(k: MeshKit) -> void:
	var p := Vector3(0, 0, -600)

	_huelse(k, p - Y * 80, Y, 600, 490, 140, WEISS, 32)
	_huelse(k, p - Y * 19, Y, 559, 480, 51, CHROM, 32)
	_ring(k, p - Y * 18, Y, 492, 17, GUMMI, 32, 6)

	_rad(k, p + Y * 5, Y, 503, 12, ELFEN, 32, 3)
	_rad(k, p - Y * 85, Y, 502, 12, GRAU, 32, 3)

	for i: int in 8:
		var a := TAU * float(i) / 8
		var d := Vector3(cos(a), 0, sin(a))
		_steg(k, p - Y * 41, p + d * 494 - Y * 41,
			26, 89, TITAN)
		_schraube(k, p + d * 565 - Y * 10, Y, 10)

	_rad(k, p + Y * 58, Y, 70, 113, CHROM, 16)
	_ring(k, p + Y * 129, Y, 247, 21, GOLD, 24, 7)

	for i: int in 5:
		var a := TAU * float(i) / 5
		var d := Vector3(cos(a), 0, sin(a))
		_stab(k, p + Y * 99,
			p + Y * 129 + d * 247, 17, CHROM)

	for x: float in [-167.0, 167.0]:
		_rad(k, p + Vector3(x, 14, 485),
			X, 41, 207, TITAN, 12, 3)
		_b(k, p + Vector3(x, 12, 427),
			Vector3(151, 53, 147), WEISS, 4)

extends RefCounted

## Innenausbau der zivilen Reiseyacht.
## Ursprung Mitte Standfläche, Bedienseite -Z, oben +Y.
## Konstruktionsmaße in Millimetern, Ausgabe in Metern.
## Möbel besitzen einzelne Wände, Böden, Rückwände und Beschläge.
## Polster sind geschlossene, abgerundete Körper.
## Statisch ausgearbeitet, ohne ausgeführten Modellcheck.

const WEISS := Color("f4f4f0")
const ELFEN := Color("e8e4d8")
const GRAU := Color("c9ced0")
const CHROM := Color("d9dde0")
const GOLD := Color("c9a45a")
const GLAS := Color("a5c8cc")
const SPIEGEL := Color("b9d1d5")
const FUGE := Color("2a2f33")
const TITAN := Color("839096")
const GUMMI := Color("323b40")
const SAND := Color("d8c9ad")
const BLAU := Color("6f8794")
const POLSTER := Color("e6dcc8")
const LEDER := Color("c7b394")
const HOLZ := Color("b98a5a")
const HOLZHELL := Color("cca579")
const HOLZDUNKEL := Color("936b47")
const STEIN := Color("e1e2dd")
const BILD := Color("172b35")
const LED := Color("77c9ea")
const CYAN := Color("85e2dc")
const LICHT := Color("fff1d2")
const BLATT := Color("52866a")
const BLATTHELL := Color("79a17a")
const BLATTDUNKEL := Color("356451")
const ERDE := Color("58493c")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_schiebetuer",
		"lx_gitterglaswand",
		"lx_pilotensitz_luxus",
		"lx_cockpitpult_breit",
		"lx_cockpitfront_glas",
		"lx_kuechenzeile_lux",
		"lx_bett_doppel",
		"lx_schrank_einbau",
		"lx_sofa_salon",
		"lx_tisch_rund",
		"lx_pflanzkasten",
		"lx_bad_modul",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"lx_schiebetuer":
			_schiebetuer(k)
		"lx_gitterglaswand":
			_gitterglaswand(k)
		"lx_pilotensitz_luxus":
			_pilotensitz(k)
		"lx_cockpitpult_breit":
			_cockpitpult(k)
		"lx_cockpitfront_glas":
			_cockpitfront(k)
		"lx_kuechenzeile_lux":
			_kueche(k)
		"lx_bett_doppel":
			_bett(k)
		"lx_schrank_einbau":
			_schrank(k)
		"lx_sofa_salon":
			_sofa(k)
		"lx_tisch_rund":
			_tisch(k)
		"lx_pflanzkasten":
			_pflanzkasten(k)
		"lx_bad_modul":
			_bad(k)
		_:
			push_error("Unbekannter Yachtausbau: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstoffe und gemeinsame Bauteile
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [WEISS, ELFEN, GRAU]:
		k.mat(c, 0.15, 0.30)
	elif c in [CHROM, GOLD, TITAN]:
		k.mat(c, 0.84, 0.22)
	elif c == GLAS:
		k.mat(c, 0.23, 0.13)
	elif c == SPIEGEL:
		k.mat(c, 0.94, 0.08)
	elif c in [HOLZ, HOLZHELL, HOLZDUNKEL]:
		k.mat(c, 0.025, 0.43)
	elif c in [SAND, BLAU, POLSTER]:
		k.mat(c, 0.01, 0.84)
	elif c == LEDER:
		k.mat(c, 0.03, 0.52)
	elif c == STEIN:
		k.mat(c, 0.07, 0.31)
	elif c == BILD:
		k.mat(c, 0.19, 0.21)
	elif c in [LED, CYAN]:
		k.mat(c, 0.04, 0.22, 0.42)
	elif c == LICHT:
		k.mat(c, 0.04, 0.19, 0.8)
	elif c in [BLATT, BLATTHELL, BLATTDUNKEL]:
		k.mat(c, 0.01, 0.61)
	else:
		k.mat(c, 0.05, 0.70)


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
	r: float, draht: float, c: Color, n := 20, m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _profil(
	k: MeshKit, p: Vector3, achse: Vector3,
	profil: PackedVector2Array, c: Color, n := 20
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.lathe(profil, n, 38.0)
	k.pop()


static func _huelse(
	k: MeshKit, p: Vector3, achse: Vector3,
	ra: float, ri: float, h: float, c: Color, n := 16
) -> void:
	var t := h * 0.5
	_profil(k, p, achse, PackedVector2Array([
		Vector2(ra, -t),
		Vector2(ra, t),
		Vector2(ri, t),
		Vector2(ri, -t),
		Vector2(ra, -t),
	]), c, n)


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


static func _blech(
	k: MeshKit, punkte: PackedVector3Array,
	normal: Vector3, dicke: float, c: Color
) -> void:
	if punkte.size() < 3:
		return

	var n := normal.normalized()
	var p := punkte.duplicate()

	if (p[1] - p[0]).cross(p[2] - p[0]).dot(n) > 0:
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


## Offener Möbelkorpus aus fünf Wänden.
static func _korpus(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, dicke := 12.0
) -> void:
	var x := (mass.x - dicke) * 0.5
	var y := (mass.y - dicke) * 0.5
	var z := (mass.z - dicke) * 0.5
	var innen_x := mass.x - 2.0 * dicke
	var innen_y := mass.y - 2.0 * dicke

	for s: float in [-1.0, 1.0]:
		_b(k, p + Vector3(s * x, 0, 0),
			Vector3(dicke, mass.y, mass.z), c, 2)
		_b(k, p + Vector3(0, s * y, 0),
			Vector3(innen_x, dicke, mass.z), c, 2)

	_b(k, p + Vector3(0, 0, z),
		Vector3(innen_x, innen_y, dicke), c, 1)


static func _griff(
	k: MeshKit, p: Vector3, laenge: float,
	senkrecht := true, c := GOLD
) -> void:
	var d := Y if senkrecht else X
	var h := laenge * 0.5

	for s: float in [-1.0, 1.0]:
		_stab(k, p + d * s * h + Z * 4,
			p + d * s * h + V * 24, 8, c, 8)

	_stab(k, p - d * h + V * 22,
		p + d * h + V * 22, 10, c, 10)


static func _schirm(
	k: MeshKit, p: Vector3, w: float, h: float, muster: int
) -> void:
	_b(k, p, Vector3(w, h, 26), FUGE, 8)
	_b(k, p + V * 14,
		Vector3(w - 24, h - 22, 6), BILD, 2)

	var rand := w * 0.43
	var oben := h * 0.34

	_b(k, p + Vector3(0, oben, -19),
		Vector3(w * 0.83, 4, 5), LED)

	for i: int in 5:
		var y := oben - (i + 1) * h * 0.119
		var laenge := w * (0.25 + float((i * 13 + muster * 7) % 29) * 0.011)

		_b(k, p + Vector3(-rand + laenge * 0.5, y, -19),
			Vector3(laenge, 5, 5),
			CYAN if i % 2 == 0 else LED)

		_b(k, p + Vector3(w * 0.32, y, -19),
			Vector3(w * (0.11 + 0.015 * i), 4, 5), LED)


static func _polster(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, radius: float
) -> void:
	_b(k, p, mass, c, radius)

	var x := mass.x * 0.5 - radius * 0.65
	var z := mass.z * 0.5 - radius * 0.65
	var y := mass.y * 0.5 - radius * 0.27
	var naht := LEDER if c != BLAU else TITAN

	for s: float in [-1.0, 1.0]:
		_stab(k, p + Vector3(-x, y, s * z),
			p + Vector3(x, y, s * z), 4, naht, 6)
		_stab(k, p + Vector3(s * x, y, -z),
			p + Vector3(s * x, y, z), 4, naht, 6)


# ---------------------------------------------------------------------------
# Schiebetür und Gitterglaswand
# ---------------------------------------------------------------------------

static func _schiebetuer(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 618, 1150, 0),
			Vector3(64, 2300, 200), WEISS, 7)

		_b(k, Vector3(s * 583, 1120, -75),
			Vector3(15, 2180, 31), GOLD, 2)

		_b(k, Vector3(0, 28, s * 60),
			Vector3(1240, 56, 53), GRAU, 3)

		_b(k, Vector3(0, 2158, s * 55),
			Vector3(1240, 61, 61), TITAN, 3)

		var x := s * 298
		var z := s * 24

		_rahmen(k, Vector3(x, 1100, z),
			600, 2120, 44, 39, 58, CHROM)

		_b(k, Vector3(x, 1100, z),
			Vector3(534, 2054, 4), GLAS)

		for t: float in [-1.0, 1.0]:
			_b(k, Vector3(x + t * 270, 1100, z - 18),
				Vector3(13, 2056, 16), ELFEN, 2)

		_b(k, Vector3(x, 1010, z - 6),
			Vector3(537, 21, 12), GOLD, 2)

		_griff(k, Vector3(s * 39, 1090, z - 21), 313)

		for dx: float in [-211.0, 211.0]:
			_rad(k, Vector3(x + dx, 2163, z),
				Z, 32, 49, GUMMI, 12)

	_korpus(k, Vector3(0, 2232, 0),
		Vector3(1230, 136, 184), WEISS)

	_b(k, Vector3(0, 2232, -90),
		Vector3(1210, 124, 17), ELFEN, 4)

	_b(k, Vector3(0, 2225, -98),
		Vector3(504, 31, 4), FUGE)
	_b(k, Vector3(0, 2225, -99),
		Vector3(414, 10, 2), LED)

	_b(k, Vector3(0, 12, 0),
		Vector3(1300, 24, 200), GRAU, 3)


static func _gitterglaswand(k: MeshKit) -> void:
	# Aussenmass 3000 x 2400 x 150 mm.
	# Durchgehender Sockel, zwei Pfosten und ein Kopfprofil.
	_b(k, Vector3(0, 72, 0),
		Vector3(3000, 144, 150), ELFEN, 5)

	_b(k, Vector3(0, 2370, 0),
		Vector3(3000, 60, 150), WEISS, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1470, 1242, 0),
			Vector3(60, 2196, 150), WEISS, 4)

	# Messingleiste im unteren Feld.
	_b(k, Vector3(0, 154, -55),
		Vector3(2880, 20, 26), GOLD, 2)

	# Grobes Metallgitter. Die Kassetten bestimmen das Raster.
	# 96 mm horizontal, 109.8 mm vertikal.
	for i: int in range(1, 30):
		var x: float = -1440.0 + i * 96.0
		_b(k, Vector3(x, 1242, -24),
			Vector3(16, 2196, 12), TITAN)

	for i: int in range(1, 20):
		var y: float = 144.0 + i * 109.8
		_b(k, Vector3(0, y, -12),
			Vector3(2880, 16, 12), GRAU)

	# Ein zusammenhaengendes Glasfeld schliesst am Gitter an.
	_b(k, Vector3(0, 1242, -2),
		Vector3(2880, 2196, 8), GLAS)

	# Vertikale Kassettenprofile, Z 2 bis 24.
	for i: int in 5:
		var x := -960.0 + i * 480.0
		_b(k, Vector3(x, 1242, 13),
			Vector3(16, 2196, 22), WEISS, 2)

	# Horizontalprofile zwischen den senkrechten Profilen.
	for j: int in 4:
		var y := 144.0 + (j + 1) * 439.2
		for i: int in 6:
			var x0 := -1440.0 + i * 480.0
			var x1 := x0 + 480.0
			if i > 0:
				x0 += 8.0
			if i < 5:
				x1 -= 8.0

			_b(k, Vector3((x0 + x1) * 0.5, y, 13),
				Vector3(x1 - x0, 16, 22), ELFEN, 2)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1432, 1252, -50),
			Vector3(16, 2176, 28), GOLD, 2)


# ---------------------------------------------------------------------------
# Pilotensitz und Cockpit
# ---------------------------------------------------------------------------

static func _pilotensitz(k: MeshKit) -> void:
	_rad(k, Vector3(0, 22, 0), Y,
		310, 44, GRAU, 24, 7)
	_rad(k, Vector3(0, 54, 0), Y,
		242, 34, CHROM, 20, 4)

	_huelse(k, Vector3(0, 174, 0), Y,
		113, 96, 231, ELFEN, 16)
	_rad(k, Vector3(0, 230, 0), Y,
		93, 167, TITAN, 16)

	_ring(k, Vector3(0, 278, 0), Y,
		111, 12, GOLD, 18, 6)
	_rad(k, Vector3(0, 311, 0), Y,
		221, 73, GRAU, 18, 5)

	_b(k, Vector3(0, 349, -17),
		Vector3(676, 56, 717), WEISS, 15)

	_polster(k, Vector3(0, 426, -70),
		Vector3(627, 142, 744), LEDER, 42)

	# Schalenlehne mit getrennten Seitenwangen.
	k.push(Vector3(0, 782, 288), Vector3(8, 0, 0))

	_b(k, Vector3(0, 0, 69),
		Vector3(616, 730, 24), WEISS, 9)
	_b(k, Vector3(0, 0, 4),
		Vector3(559, 711, 124), POLSTER, 39)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 257, -12, -34),
			Vector3(103, 665, 125), LEDER, 29)
		_stab(k, Vector3(s * 218, -281, -62),
			Vector3(s * 218, 278, -62), 5, SAND, 6)

	_b(k, Vector3(0, -154, -55),
		Vector3(401, 155, 65), LEDER, 24)

	k.pop()

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 129, 1122, 329),
			Y, 16, 219, CHROM, 10)

		_b(k, Vector3(s * 340, 512, 38),
			Vector3(78, 304, 181), ELFEN, 12)
		_b(k, Vector3(s * 346, 654, -47),
			Vector3(108, 86, 524), LEDER, 22)

		_b(k, Vector3(s * 346, 692, -201),
			Vector3(99, 27, 171), FUGE, 5)

		for i: int in 3:
			_rad(k, Vector3(s * 346, 709, -249 + i * 48),
				Y, 12, 13, LED if i == 0 else GOLD, 10)

	_b(k, Vector3(0, 1205, 333),
		Vector3(469, 190, 182), LEDER, 37)
	_b(k, Vector3(0, 1209, 249),
		Vector3(376, 122, 44), POLSTER, 18)


static func _joystick(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_rad(k, Vector3(0, 12, 0), Y,
		79, 34, TITAN, 14, 3)

	for i: int in 4:
		_rad(k, Vector3(0, 34 + i * 13, 0),
			Y, 66 - i * 9, 17, GUMMI, 12, 2)

	_stab(k, Vector3(0, 56, 0),
		Vector3(0, 157, -26), 22, CHROM)

	_b(k, Vector3(0, 163, -27),
		Vector3(78, 124, 81), GUMMI, 19,
		Vector3(-12, 0, 0))
	_rad(k, Vector3(0, 219, -43),
		Y, 18, 16, GOLD, 10)

	k.pop()


static func _cockpitpult(k: MeshKit) -> void:
	# Zwei hohle Konsolen lassen in der Mitte Beinfreiheit.
	for s: float in [-1.0, 1.0]:
		var x := s * 1370

		_b(k, Vector3(x, 24, 93),
			Vector3(703, 48, 734), GRAU, 7)
		_korpus(k, Vector3(x, 351.5, 103),
			Vector3(603, 607, 631), ELFEN)

		_b(k, Vector3(x, 350, -220.5),
			Vector3(593, 592, 16), WEISS, 3)

		for i: int in 3:
			_b(k, Vector3(x, 145 + i * 86, -235.5),
				Vector3(365, 16, 14), TITAN, 2)

		_griff(k, Vector3(x + s * 199, 470, -228.5), 194)

	_b(k, Vector3(0, 674, 104),
		Vector3(3480, 38, 735), GRAU, 8)

	# Der vordere Abschluss besteht aus drei eigenen Profilen.
	# Keine auf die Tischhaut gelegte Holz- oder Goldfolie.
	_b(k, Vector3(0, 738.75, 5),
		Vector3(3600, 91.5, 962), ELFEN, 12)

	_b(k, Vector3(0, 728, -488),
		Vector3(3600, 70, 24), HOLZ, 4)
	_b(k, Vector3(0, 768, -488),
		Vector3(3600, 10, 24), GOLD, 2)
	_b(k, Vector3(0, 778.75, -488),
		Vector3(3600, 11.5, 24), ELFEN, 2)

	# Bildschirmband mit eingedrehten äußeren Segmenten.
	for i: int in 6:
		var x := -1425.0 + i * 570
		var a: float = signf(x) * (8.0 if absf(x) > 1000 else 2.0)
		var z: float = 299.0 - absf(x) * 0.061

		k.push(Vector3(x, 930, z), Vector3(0, a, 0))

		_b(k, Vector3(0, 12.25, 30),
			Vector3(548, 315.5, 52), WEISS, 7)
		_schirm(k, Vector3(0, 10, -9), 532, 280, i)
		_b(k, Vector3(0, -138, -3),
			Vector3(502, 12, 14), GOLD, 2)

		k.pop()

	for s: float in [-1.0, 1.0]:
		_joystick(k, Vector3(s * 851, 789.5, -297))

		for i: int in 8:
			var x: float = s * (195.0 + i * 148.0)
			_b(k, Vector3(x, 793, -75),
				Vector3(112, 17, 104), FUGE, 3)
			_b(k, Vector3(x, 813, -79),
				Vector3(63, 23, 58), CHROM, 4)
			_b(k, Vector3(x, 828.5, -92),
				Vector3(42, 8, 12), LED)

		_rad(k, Vector3(s * 1466, 815, -286),
			Y, 64, 61, CHROM, 14, 3)
		_rad(k, Vector3(s * 1466, 853, -286),
			Y, 56, 15, GOLD, 14)

	_b(k, Vector3(0, 818.5, -287),
		Vector3(502, 68, 243), TITAN, 12)
	_b(k, Vector3(0, 858.5, -287),
		Vector3(449, 12, 198), BILD, 3)

	for i: int in 5:
		_b(k, Vector3(-140 + i * 70, 868.5, -283),
			Vector3(12, 8, 142), CYAN)


static func _frontpunkt(t: float, y: float) -> Vector3:
	var x := 2475.0 * t
	var z := -276.0 + 529.0 * t * t
	return Vector3(x, y, z)


static func _cockpitfront(k: MeshKit) -> void:
	const N := 16

	for i: int in N:
		var u := -1.0 + 2.0 * float(i) / N
		var v := -1.0 + 2.0 * float(i + 1) / N
		var a := _frontpunkt(u, 87)
		var b := _frontpunkt(v, 87)
		var c := _frontpunkt(v, 2320)
		var d := _frontpunkt(u, 2320)
		var n := (b - a).cross(Y).normalized()

		if n.z > 0:
			n = -n

		_blech(k, PackedVector3Array([a, b, c, d]), n, 4, GLAS)

		for y: float in [46.0, 2350.0]:
			var p := _frontpunkt(u, y)
			var q := _frontpunkt(v, y)
			_steg(k, p - X * 5, q + X * 5,
				91, 83, WEISS)

		if i % 2 == 0:
			_b(k, _frontpunkt(u, 1200),
				Vector3(32, 2390, 38), CHROM, 4)
		else:
			_b(k, _frontpunkt(u, 1200),
				Vector3(13, 2330, 17), TITAN, 2)

		# Sonnenblende aus einzelnen Blechsegmenten.
		var oben_a := _frontpunkt(u, 2390)
		var oben_b := _frontpunkt(v, 2390)

		_blech(k, PackedVector3Array([
			oben_a + Z * 33,
			oben_b + Z * 33,
			oben_b + V * 19 - Y * 48,
			oben_a + V * 19 - Y * 48,
		]), Y, 10, ELFEN)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 2475, 1200, 253),
			Vector3(50, 2400, 94), WEISS, 7)

		var a := _frontpunkt(s * 0.48, 126)
		var b := _frontpunkt(s * 0.26, 1300)

		_rad(k, a + V * 14, Z,
			58, 71, TITAN, 12, 3)
		_stab(k, a + V * 36, b + V * 20,
			15, CHROM, 8)
		_stab(k, b + V * 20 - Y * 359,
			b + V * 20 + Y * 359,
			17, GUMMI, 8)

	_b(k, Vector3(0, 1200, -280),
		Vector3(48, 2400, 40), WEISS, 5)


# ---------------------------------------------------------------------------
# Küche
# ---------------------------------------------------------------------------

static func _glasbecher(k: MeshKit, p: Vector3) -> void:
	_profil(k, p, Y, PackedVector2Array([
		Vector2(0, 0),
		Vector2(28, 0),
		Vector2(33, 6),
		Vector2(36, 105),
		Vector2(33, 105),
		Vector2(29, 9),
		Vector2(0, 9),
		Vector2(0, 0),
	]), GLAS, 14)


static func _armatur(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_rad(k, Vector3(0, 11, 0), Y,
		32, 29, CHROM, 12, 3)

	_zug(k, PackedVector3Array([
		Vector3(0, 15, 0),
		Vector3(0, 127, 0),
		Vector3(0, 159, -13),
		Vector3(0, 177, -39),
		Vector3(0, 179, -103),
		Vector3(0, 162, -134),
		Vector3(0, 129, -145),
	]), 14, CHROM, 10)

	_rad(k, Vector3(0, 126, -145), Y,
		18, 27, GOLD, 10)

	_stab(k, Vector3(0, 43, 0),
		Vector3(69, 63, 0), 10, GOLD)

	k.pop()


static func _kueche(k: MeshKit) -> void:
	_b(k, Vector3(0, 32, 26),
		Vector3(2910, 64, 600), HOLZDUNKEL, 6)

	var breiten: Array[float] = [720.0, 820.0, 850.0, 610.0]
	var links: float = -1500.0

	for i: int in 4:
		var w: float = breiten[i]
		var x: float = links + w * 0.5

		if i == 2:
			# Offener Spuelenschrank. Das Becken liegt vollstaendig
			# zwischen den beiden Seitenwaenden.
			for s: float in [-1.0, 1.0]:
				_b(k, Vector3(x + s * (w * 0.5 - 6), 367.5, 0),
					Vector3(12, 607, 668), ELFEN, 2)

			_b(k, Vector3(x, 70, 0),
				Vector3(w - 24, 12, 668), GRAU, 2)
			_b(k, Vector3(x, 373.5, 328),
				Vector3(w - 24, 595, 12), ELFEN, 2)
		else:
			_korpus(k, Vector3(x, 367.5, 0),
				Vector3(w, 607, 668), ELFEN)

		if i == 0:
			_b(k, Vector3(x, 366, -342),
				Vector3(w - 12, 594, 16), GRAU, 4)
			_griff(k, Vector3(x + 271, 397, -347), 297)

			for j: int in 3:
				_b(k, Vector3(x, 123 + j * 86, -356),
					Vector3(431, 16, 12), FUGE, 2)

		elif i == 1:
			for j: int in 3:
				var y: float = 163.0 + j * 201
				_b(k, Vector3(x, y, -342),
					Vector3(w - 12, 190, 16), WEISS, 4)
				_b(k, Vector3(x, y + 67, -357),
					Vector3(w - 95, 16, 14), GOLD, 2)

		else:
			_b(k, Vector3(x, 366, -342),
				Vector3(w - 12, 594, 16), HOLZ, 4)
			_b(k, Vector3(x, 620, -357),
				Vector3(w - 90, 20, 14), GOLD, 2)

		links += w

	# Arbeitsplatte mit echtem Ausschnitt für das Spülbecken.
	_b(k, Vector3(-653, 695, 0),
		Vector3(1694, 48, 700), STEIN, 6)
	_b(k, Vector3(1157, 695, 0),
		Vector3(686, 48, 700), STEIN, 6)

	_b(k, Vector3(504, 695, -279),
		Vector3(620, 48, 142), STEIN, 4)
	_b(k, Vector3(504, 695, 247),
		Vector3(620, 48, 206), STEIN, 4)

	# Aussenbreite 620, Tiefe 352. Die Beckenwaende enden
	# im gemeinsamen Ausschnitt der Arbeitsplatte.
	_b(k, Vector3(504, 536, -32),
		Vector3(620, 12, 352), CHROM, 2)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(504 + s * 304, 630.5, -32),
			Vector3(12, 177, 352), CHROM, 2)
		_b(k, Vector3(504, 630.5, -32 + s * 170),
			Vector3(596, 177, 12), CHROM, 2)

	_rad(k, Vector3(504, 548, -32), Y,
		42, 12, TITAN, 14)

	_armatur(k, Vector3(504, 716, 180))

	# Flächenbündiges Induktionsfeld.
	_b(k, Vector3(-365, 726, -28),
		Vector3(740, 14, 515), BILD, 5)

	for x: float in [-550.0, -180.0]:
		for z: float in [-126.0, 91.0]:
			_ring(k, Vector3(x, 738, z),
				Y, 91, 5, TITAN, 24, 8)

	for i: int in 5:
		_b(k, Vector3(-487 + i * 61, 737, -250),
			Vector3(27, 8, 12), LED, 2)

	# Niedrige, offene Oberschränke entlang der Rückwand.
	for x: float in [-1125.0, 1125.0]:
		_korpus(k, Vector3(x, 859.5, 213),
			Vector3(750, 281, 274), WEISS)
		_b(k, Vector3(x, 848, 207),
			Vector3(726, 12, 262), HOLZ)

		for i: int in 5:
			_glasbecher(k, Vector3(x - 250 + i * 125, 731, 163))

		for i: int in 4:
			_glasbecher(k, Vector3(x - 198 + i * 132, 854, 161))

		_b(k, Vector3(x, 994, 68),
			Vector3(719, 12, 16), GOLD, 2)

	_b(k, Vector3(0, 797.5, 339),
		Vector3(1500, 157, 22), ELFEN, 3)
	_b(k, Vector3(0, 847, 320),
		Vector3(1260, 16, 16), LICHT, 2)


# ---------------------------------------------------------------------------
# Schlafbereich und Stauraum
# ---------------------------------------------------------------------------

static func _bett(k: MeshKit) -> void:
	_b(k, Vector3(0, 54, 0),
		Vector3(1520, 108, 1580), HOLZDUNKEL, 14)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 794, 142, 0),
			Vector3(32, 196, 1780), HOLZ, 5)
		_b(k, Vector3(0, 142, s * 873),
			Vector3(1580, 196, 32), HOLZ, 5)

	for i: int in 12:
		var z := -785.0 + i * 143
		_b(k, Vector3(0, 205, z),
			Vector3(1590, 25, 116), HOLZHELL, 3)

	_polster(k, Vector3(0, 318, -17),
		Vector3(1610, 220, 1712), POLSTER, 37)

	_b(k, Vector3(0, 355, 859),
		Vector3(2100, 690, 82), HOLZ, 14)
	_b(k, Vector3(0, 477, 808),
		Vector3(1630, 427, 61), BLAU, 21)

	for s: float in [-1.0, 1.0]:
		_polster(k, Vector3(s * 387, 489, 529),
			Vector3(694, 147, 406), ELFEN, 49)

		var x := s * 930

		_korpus(k, Vector3(x, 227, 564),
			Vector3(240, 418, 548), HOLZ)

		_b(k, Vector3(x, 235, 286),
			Vector3(228, 323, 18), ELFEN, 4)
		_b(k, Vector3(x, 342, 273),
			Vector3(129, 16, 19), GOLD, 2)
		_b(k, Vector3(x, 445, 565),
			Vector3(240, 28, 549), STEIN, 5)

		_rad(k, Vector3(x, 465, 683),
			Y, 59, 22, GOLD, 12)
		_rad(k, Vector3(x, 522, 683),
			Y, 14, 107, CHROM, 10)
		_rad(k, Vector3(x, 593, 683),
			Y, 85, 90, LICHT, 16, 8)

	# Gefaltete Decke mit getrennten Überwürfen.
	_b(k, Vector3(0, 441, -258),
		Vector3(1611, 48, 1192), SAND, 18)
	_b(k, Vector3(0, 479, -555),
		Vector3(1597, 49, 540), BLAU, 18)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 803, 366, -258),
			Vector3(27, 182, 1170), SAND, 8)
		_b(k, Vector3(s * 798, 402, -555),
			Vector3(29, 164, 526), BLAU, 8)

	for z: float in [-793.0, -747.0]:
		_b(k, Vector3(0, 504, z),
			Vector3(1530, 7, 13), POLSTER, 2)


static func _schrank(k: MeshKit) -> void:
	_korpus(k, Vector3(0, 1100, 0),
		Vector3(1400, 2200, 600), ELFEN)

	for y: float in [32.0, 2168.0]:
		_b(k, Vector3(0, y, -252),
			Vector3(1390, 61, 96), TITAN, 4)

		for z: float in [-274.0, -230.0]:
			_b(k, Vector3(0, y, z),
				Vector3(1380, 72, 14), CHROM, 2)

	for s: float in [-1.0, 1.0]:
		var x := s * 337
		var z := -246.0 + s * 22.0

		_b(k, Vector3(x, 1100, z),
			Vector3(695, 2115, 24),
			HOLZ if s < 0 else WEISS, 5)

		_b(k, Vector3(x, 1100, z - 14),
			Vector3(668, 2085, 8),
			HOLZHELL if s < 0 else SPIEGEL, 2)

		_b(k, Vector3(s * 42, 1100, z - 24),
			Vector3(28, 2087, 22), GOLD, 3)

		_b(k, Vector3(s * 664, 1100, z - 19),
			Vector3(29, 2100, 18), CHROM, 2)

		for y: float in [72.0, 2128.0]:
			_rad(k, Vector3(x, y, z),
				Z, 26, 44, GUMMI, 10)

	for y: float in [450.0, 995.0, 1570.0]:
		_b(k, Vector3(0, y, 35),
			Vector3(1381, 16, 517), HOLZHELL, 2)

	_b(k, Vector3(0, 1098, 40),
		Vector3(16, 2179, 507), ELFEN, 2)


# ---------------------------------------------------------------------------
# Salon
# ---------------------------------------------------------------------------

static func _sofa(k: MeshKit) -> void:
	for x: float in [-1030.0, 0.0, 1030.0]:
		for z: float in [-319.0, 319.0]:
			_rad(k, Vector3(x, 66, z),
				Y, 43, 132, HOLZ, 12, 4)
			_rad(k, Vector3(x, 12, z),
				Y, 46, 24, GOLD, 12, 2)

	_b(k, Vector3(0, 154, 0),
		Vector3(2330, 82, 842), HOLZ, 19)

	_b(k, Vector3(0, 204, 0),
		Vector3(2350, 62, 859), SAND, 19)

	for i: int in 3:
		var x := -733.0 + i * 733
		_polster(k, Vector3(x, 304, -63),
			Vector3(723, 171, 737), POLSTER, 46)

		_b(k, Vector3(x, 548, 327),
			Vector3(731, 498, 213), SAND, 52,
			Vector3(5, 0, 0))

		_b(k, Vector3(x, 532, 177),
			Vector3(534, 310, 153),
			BLAU if i != 1 else ELFEN, 41,
			Vector3(-8, 0, -6 + i * 6))

		_stab(k, Vector3(x - 211, 647, 118),
			Vector3(x + 211, 647, 118),
			4, LEDER, 6)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1132, 395, 0),
			Vector3(136, 449, 875), SAND, 38)
		_b(k, Vector3(s * 1132, 603, -9),
			Vector3(136, 51, 808), HOLZHELL, 16)

	_b(k, Vector3(0, 563, 420),
		Vector3(2220, 380, 52), HOLZ, 12)


static func _tisch(k: MeshKit) -> void:
	_rad(k, Vector3(0, 19, 0), Y,
		268, 38, GRAU, 28, 7)
	_rad(k, Vector3(0, 42, 0), Y,
		211, 17, GOLD, 24, 3)

	_profil(k, Vector3.ZERO, Y, PackedVector2Array([
		Vector2(168, 45),
		Vector2(128, 86),
		Vector2(78, 151),
		Vector2(63, 245),
		Vector2(63, 423),
		Vector2(81, 480),
		Vector2(161, 524),
		Vector2(161, 536),
		Vector2(78, 496),
		Vector2(51, 428),
		Vector2(51, 245),
		Vector2(66, 145),
		Vector2(116, 79),
		Vector2(156, 45),
		Vector2(168, 45),
	]), WEISS, 24)

	_rad(k, Vector3(0, 537, 0), Y,
		269, 33, TITAN, 24, 5)
	_rad(k, Vector3(0, 573, 0), Y,
		500, 49, HOLZ, 36, 9)
	_rad(k, Vector3(0, 598, 0), Y,
		488, 13, STEIN, 36, 4)

	_ring(k, Vector3(0, 574, 0),
		Y, 493, 7, GOLD, 36, 6)

	# Hohle Vase mit geschlossenem Boden und offenem Hals.
	_profil(k, Vector3(0, 602, 0), Y, PackedVector2Array([
		Vector2(0, 0),
		Vector2(49, 0),
		Vector2(65, 16),
		Vector2(76, 43),
		Vector2(75, 69),
		Vector2(56, 94),
		Vector2(32, 112),
		Vector2(28, 148),
		Vector2(21, 148),
		Vector2(25, 107),
		Vector2(50, 89),
		Vector2(68, 65),
		Vector2(69, 42),
		Vector2(59, 21),
		Vector2(45, 8),
		Vector2(0, 8),
		Vector2(0, 0),
	]), GLAS, 20)

	_ring(k, Vector3(0, 738, 0), Y,
		27, 3, GOLD, 18, 5)


# ---------------------------------------------------------------------------
# Pflanzkasten mit einzeln schneidbaren Blättern
# ---------------------------------------------------------------------------

static func _blatt(
	k: MeshKit, a: Vector3, b: Vector3,
	breite: float, farbe: Color
) -> void:
	var d := b - a
	var quer := d.cross(Y)

	if quer.length_squared() < 0.001:
		quer = X

	quer = quer.normalized()
	var n := quer.cross(d).normalized()
	var mitte := a.lerp(b, 0.52) + Y * 23
	var links := mitte - quer * breite
	var rechts := mitte + quer * breite

	_blech(k, PackedVector3Array([
		a, links, b, rechts
	]), n, 4, farbe)

	_stab(k, a, mitte, 3.5, BLATTDUNKEL, 5)
	_stab(k, mitte, b, 2.5, BLATTDUNKEL, 5)


static func _pflanzkasten(k: MeshKit) -> void:
	_b(k, Vector3(0, 28, 0),
		Vector3(1090, 56, 320), HOLZ, 9)

	_b(k, Vector3(0, 62, 0),
		Vector3(1180, 20, 380), GRAU, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 594, 193, 0),
			Vector3(12, 277, 400), WEISS, 3)
		_b(k, Vector3(0, 193, s * 194),
			Vector3(1190, 277, 12), ELFEN, 3)

	for x: float in [-194.0, 194.0]:
		_b(k, Vector3(x, 193, 0),
			Vector3(12, 269, 384), GRAU, 2)

	_b(k, Vector3(0, 285, 0),
		Vector3(1182, 42, 382), ERDE, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, 329, s * 187),
			Vector3(1198, 19, 25), GOLD, 3)
		_b(k, Vector3(s * 587, 329, 0),
			Vector3(25, 19, 381), GOLD, 3)

	for j: int in 3:
		var x := -379.0 + j * 379.0
		var oben := 804.0 if j != 1 else 900.0
		var fuss := Vector3(x, 291, 0)

		_stab(k, fuss, Vector3(x, oben - 83, 0),
			10, BLATTDUNKEL, 8)

		for i: int in 11:
			var a := TAU * float(i) / 11.0 + float(j) * 0.71
			var t := float(i) / 10.0
			var h := 363.0 + t * (oben - 491.0)
			var weit := 158.0 - t * 65.0
			var anfang := Vector3(x, h, 0)

			var ende := Vector3(
				x + cos(a) * weit,
				minf(oben, h + 130 + float(i % 3) * 26),
				sin(a) * weit * 0.75
			)

			var c := BLATT
			if i % 3 == 0:
				c = BLATTHELL
			elif i % 3 == 1:
				c = BLATTDUNKEL

			_blatt(k, anfang, ende, 32 + i % 3 * 7, c)

		_blatt(k, Vector3(x, oben - 119, 0),
			Vector3(x + 19, oben, 16), 28, BLATTHELL)


# ---------------------------------------------------------------------------
# Nasszelle
# ---------------------------------------------------------------------------

static func _waschtisch(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_korpus(k, Vector3(0, 344, 0),
		Vector3(680, 683, 447), ELFEN)

	_b(k, Vector3(0, 356, -225),
		Vector3(659, 618, 18), HOLZ, 4)
	_griff(k, Vector3(0, 558, -231), 235, false)

	_b(k, Vector3(0, 701, 0),
		Vector3(706, 42, 479), STEIN, 7)

	# Aufgesetztes Waschbecken mit eigener Innenschale.
	_profil(k, Vector3(0, 717, -31), Y, PackedVector2Array([
		Vector2(0, 0),
		Vector2(116, 0),
		Vector2(169, 32),
		Vector2(191, 70),
		Vector2(195, 115),
		Vector2(182, 115),
		Vector2(178, 76),
		Vector2(157, 43),
		Vector2(108, 13),
		Vector2(0, 13),
		Vector2(0, 0),
	]), WEISS, 24)

	_rad(k, Vector3(0, 732, -31), Y,
		28, 7, CHROM, 14)

	_armatur(k, Vector3(0, 719, 168))

	_rahmen(k, Vector3(0, 1354, 211),
		619, 830, 34, 24, 51, CHROM)
	_b(k, Vector3(0, 1354, 208),
		Vector3(584, 794, 8), SPIEGEL, 3)

	_b(k, Vector3(0, 1783, 188),
		Vector3(611, 57, 81), WEISS, 5)
	_b(k, Vector3(0, 1756, 161),
		Vector3(552, 11, 24), LICHT, 2)

	k.pop()


static func _wc(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_rad(k, Vector3(0, 30, 0), Y,
		175, 60, GRAU, 18, 5)

	_profil(k, Vector3.ZERO, Y, PackedVector2Array([
		Vector2(0, 46),
		Vector2(149, 46),
		Vector2(140, 152),
		Vector2(160, 228),
		Vector2(207, 308),
		Vector2(221, 382),
		Vector2(212, 407),
		Vector2(170, 407),
		Vector2(155, 369),
		Vector2(143, 315),
		Vector2(85, 253),
		Vector2(0, 241),
		Vector2(0, 46),
	]), WEISS, 24)

	_huelse(k, Vector3(0, 419, 0),
		Y, 223, 157, 30, ELFEN, 24)
	_rad(k, Vector3(0, 442, 0),
		Y, 220, 24, WEISS, 24, 4)

	_b(k, Vector3(0, 371, 198),
		Vector3(444, 681, 155), ELFEN, 21)
	_b(k, Vector3(0, 700, 198),
		Vector3(457, 43, 168), WEISS, 8)
	_rad(k, Vector3(0, 722, 198),
		Y, 33, 10, CHROM, 12)

	k.pop()


static func _bad(k: MeshKit) -> void:
	# Wandfelder zwischen den tragenden Eckprofilen.
	_b(k, Vector3(0, 9, 0),
		Vector3(1600, 18, 1600), GRAU, 4)
	_b(k, Vector3(0, 2194, 0),
		Vector3(1600, 12, 1600), WEISS, 3)

	const Y0 := 18.0
	const Y1 := 2188.0
	const MITTE := (Y0 + Y1) * 0.5
	const HOEHE := Y1 - Y0

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 788, MITTE, 0),
			Vector3(12, HOEHE, 1498), ELFEN, 2)

		for z: float in [-775.0, 775.0]:
			_b(k, Vector3(s * 774, MITTE, z),
				Vector3(52, HOEHE, 52), CHROM, 4)

	_b(k, Vector3(0, MITTE, 788),
		Vector3(1496, HOEHE, 12), WEISS, 2)

	for x: float in [-406.0, 0.0, 406.0]:
		_b(k, Vector3(x, MITTE, 770),
			Vector3(28, HOEHE, 24), GRAU, 2)

	# Festes Wandfeld und Tuerrahmen teilen sich die Frontbreite.
	_b(k, Vector3(-439, MITTE, -788),
		Vector3(618, HOEHE, 12), WEISS, 2)

	_b(k, Vector3(-105, MITTE, -779),
		Vector3(50, HOEHE, 52), ELFEN, 4)

	_rahmen(k, Vector3(334, MITTE, -775),
		828, HOEHE, 40, 42, 52, CHROM)
	_b(k, Vector3(334, MITTE, -775),
		Vector3(752, HOEHE - 76, 8), GLAS)

	_griff(k, Vector3(21, 1080, -775), 338)

	for y: float in [390.0, 1750.0]:
		_rad(k, Vector3(726, y, -780),
			Y, 22, 152, GOLD, 10)

	# Waschtisch links hinten.
	_waschtisch(k, Vector3(-406, 18, 544))

	# WC links vorn mit Montage an der Seitenwand.
	k.push(Vector3(-479, 18, -284), Vector3(0, -90, 0))
	_wc(k, Vector3.ZERO)
	k.pop()

	# Duschwanne mit Edelstahlablauf.
	_b(k, Vector3(410, 38, 364),
		Vector3(737, 48, 786), STEIN, 7)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(410 + s * 351, 78, 364),
			Vector3(35, 65, 786), WEISS, 4)
		_b(k, Vector3(410, 78, 364 + s * 376),
			Vector3(735, 65, 35), WEISS, 4)

	_rad(k, Vector3(556, 63, 466),
		Y, 56, 8, TITAN, 14)

	for i: int in 5:
		_b(k, Vector3(520 + i * 18, 68, 466),
			Vector3(7, 4, 61), FUGE)

	# Duschtrennwand und Tür aus 4-mm-Glas.
	_b(k, Vector3(52, 1045, 364),
		Vector3(4, 1942, 747), GLAS)
	_b(k, Vector3(410, 1045, -10),
		Vector3(722, 1942, 4), GLAS)

	for x: float in [50.0, 770.0]:
		_b(k, Vector3(x, 1045, -10),
			Vector3(31, 1980, 31), CHROM, 3)

	for y: float in [98.0, 2016.0]:
		_b(k, Vector3(410, y, -10),
			Vector3(751, 32, 31), CHROM, 3)
		_b(k, Vector3(52, y, 364),
			Vector3(31, 32, 783), CHROM, 3)

	_griff(k, Vector3(179, 1052, -12), 235, true, CHROM)

	# Thermostat, Steigrohr und Regenbrause.
	_rad(k, Vector3(437, 1038, 749),
		Z, 91, 76, CHROM, 14, 4)
	_rad(k, Vector3(437, 1038, 704),
		Z, 45, 34, GOLD, 12)

	_zug(k, PackedVector3Array([
		Vector3(437, 1045, 737),
		Vector3(437, 1780, 737),
		Vector3(437, 1920, 721),
		Vector3(437, 1980, 657),
		Vector3(437, 1980, 448),
		Vector3(437, 1930, 448),
	]), 17, CHROM, 10)

	_rad(k, Vector3(437, 1915, 448),
		Y, 141, 37, CHROM, 20, 5)
	_rad(k, Vector3(437, 1895, 448),
		Y, 124, 12, GRAU, 18)

	for i: int in 12:
		var a := TAU * float(i) / 12
		_rad(k, Vector3(437 + cos(a) * 83, 1889,
			448 + sin(a) * 83), Y, 5, 7, TITAN, 6)

	# Bündige Deckenbeleuchtung.
	_b(k, Vector3(0, 2175, -262),
		Vector3(998, 34, 194), ELFEN, 6)
	_b(k, Vector3(0, 2156, -262),
		Vector3(922, 12, 138), LICHT, 4)

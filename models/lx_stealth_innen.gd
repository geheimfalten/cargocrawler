extends RefCounted

## NACHTSCHWALBE – Innenausbau.
## Helle, bündige Stahlverkleidungen mit schmalen Schattenfugen.
## Leder und Holz setzen warme Akzente zwischen Glas und Metall.
## Instrumente, Lichtleiter und Beschläge sind eigene Körper.
## Maße der Bauhilfen in Millimetern, Ausgabe in Metern.
## Ursprung Mitte Standfläche, Bedienseite -Z, Rücken +Z.

const PERL := Color("f4f4f0")
const ELFEN := Color("e8e4d8")
const GRAU := Color("c9ced0")
const CHROM := Color("d9dde0")
const GOLD := Color("c9a45a")
const TITAN := Color("89959c")
const FUGE := Color("2a2f33")
const GRAPHIT := Color("39454e")
const GUMMI := Color("222a30")
const GLAS := Color("a5c8cc")
const GLASRAND := Color("79a3ae")
const SPIEGEL := Color("b9cccf")
const BILD := Color("112431")
const BILD2 := Color("193747")
const BLAU := Color("4a9fd8")
const CYAN := Color("83ecf5")
const LICHT := Color("d9f6ff")
const GRUEN := Color("8edac0")
const HOLZ := Color("b98a5a")
const HOLZHELL := Color("d0aa78")
const HOLZDUNKEL := Color("8c6444")
const LEDER := Color("d8c9ad")
const LEDERHELL := Color("e8ddc8")
const LEDERDUNKEL := Color("b2a288")
const TEXTIL := Color("6f8794")
const TEXTILHELL := Color("91a8b3")
const TEXTILDUNKEL := Color("4f6675")
const NAHT := Color("f0e5ce")
const GURT := Color("354957")
const KERAMIK := Color("dfe5e5")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_st_cockpitpult",
		"lx_st_pilotensitz",
		"lx_st_cockpitfront",
		"lx_st_hud_scheibe",
		"lx_st_gitterfront",
		"lx_st_flurwand",
		"lx_st_schiebetuer",
		"lx_st_bett",
		"lx_st_kleiderwand",
		"lx_st_klima_innen",
		"lx_st_lebenserhaltung_schrank",
		"lx_st_sofa_lounge",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"lx_st_cockpitpult":
			_pult(k)
		"lx_st_pilotensitz":
			_sitz(k)
		"lx_st_cockpitfront":
			_front(k)
		"lx_st_hud_scheibe":
			_hud(k)
		"lx_st_gitterfront":
			_gitterfront(k)
		"lx_st_flurwand":
			_flurwand(k)
		"lx_st_schiebetuer":
			_tuer(k)
		"lx_st_bett":
			_bett(k)
		"lx_st_kleiderwand":
			_kleiderwand(k)
		"lx_st_klima_innen":
			_klima(k)
		"lx_st_lebenserhaltung_schrank":
			_technik(k)
		"lx_st_sofa_lounge":
			_sofa(k)
		_:
			push_error("Unbekanntes Innenmodul der Nachtschwalbe: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [PERL, ELFEN, GRAU]:
		k.mat(c, 0.13, 0.30)
	elif c in [CHROM, GOLD, TITAN]:
		k.mat(c, 0.84, 0.24)
	elif c == SPIEGEL:
		k.mat(c, 0.94, 0.075)
	elif c in [GLAS, GLASRAND]:
		k.mat(c, 0.18, 0.12)
	elif c in [LEDER, LEDERHELL, LEDERDUNKEL]:
		k.mat(c, 0.025, 0.51)
	elif c in [TEXTIL, TEXTILHELL, TEXTILDUNKEL, NAHT, GURT]:
		k.mat(c, 0.015, 0.88)
	elif c in [HOLZ, HOLZHELL, HOLZDUNKEL]:
		k.mat(c, 0.04, 0.43)
	elif c in [BLAU, CYAN, LICHT, GRUEN, BILD, BILD2]:
		k.mat(c, 0.09, 0.17)
	elif c == KERAMIK:
		k.mat(c, 0.06, 0.77)
	else:
		k.mat(c, 0.13, 0.65)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase := 0.0, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, h: float, c: Color, n := 16, fase := 0.0
) -> void:
	_mat(k, c)
	k.push_dir(p, d.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 8
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + 5, c, n)


static func _ring(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, draht: float, c: Color,
	n := 24, seiten := 6
) -> void:
	_mat(k, c)
	k.push_dir(p, d.normalized())
	k.torus(r, draht, n, seiten)
	k.pop()


static func _rohr(
	k: MeshKit, p: Vector3, d: Vector3, r: float,
	h: float, wand: float, c: Color, n := 20
) -> void:
	var ri := r - wand
	var t := h * 0.5
	_mat(k, c)
	k.push_dir(p, d.normalized())
	k.lathe(PackedVector2Array([
		Vector2(ri, -t), Vector2(r, -t),
		Vector2(r, t), Vector2(ri, t),
		Vector2(ri, -t),
	]), n)
	k.pop()


static func _leitung(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color, n := 7
) -> void:
	_mat(k, c)
	k.tube(punkte, r, n, true)


static func _schrift(
	k: MeshKit, text: String, p: Vector3,
	h: float, c: Color, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.label(text, h)
	k.pop()


static func _verschluss(k: MeshKit, p: Vector3, d: Vector3, r := 11.0) -> void:
	_rad(k, p, d, r, 8, TITAN, 12)
	_rad(k, p + d.normalized() * 4, d, r * 0.6, 7, CHROM, 6)


static func _kasten(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, vorne := true, oben := true
) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z
	var dicke := minf(10.0, minf(w, minf(h, t)) * 0.24)
	var innen_w := w - 2.0 * dicke
	var innen_h := h - dicke
	var mitte_y := dicke * 0.5

	if oben:
		innen_h -= dicke
		mitte_y = 0.0

	k.push(p)

	# Seiten durchgehend. Boden und Deckel dazwischen.
	for s: float in [-1.0, 1.0]:
		_b(k, X * s * (w - dicke) * 0.5,
			Vector3(dicke, h, t), c)

	_b(k, -Y * (h - dicke) * 0.5,
		Vector3(innen_w, dicke, t), GRAU)

	if oben:
		_b(k, Y * (h - dicke) * 0.5,
			Vector3(innen_w, dicke, t), c)

	# Vorder- und Rueckwand fuellen die verbleibende lichte Flaeche.
	_b(k, Vector3(0, mitte_y, (t - dicke) * 0.5),
		Vector3(innen_w, innen_h, dicke), c)

	if vorne:
		_b(k, Vector3(0, mitte_y, -(t - dicke) * 0.5),
			Vector3(innen_w, innen_h, dicke), c)

	k.pop()


static func _rahmen(
	k: MeshKit, p: Vector3, w: float, h: float,
	t: float, rand: float, c: Color
) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, p + X * s * (w - rand) * 0.5,
			Vector3(rand, h, t), c)
		_b(k, p + Y * s * (h - rand) * 0.5,
			Vector3(w - rand * 2 + 12, rand, t - 2), c)


static func _segment(
	k: MeshKit, a: Vector3, b: Vector3,
	h: float, t: float, c: Color
) -> void:
	var d := b - a
	var ex := d.normalized()
	var ey := Y
	var ez := ex.cross(ey).normalized()
	_mat(k, c)
	k.push_x(Transform3D(Basis(ex, ey, ez), (a + b) * 0.5))
	k.box(Vector3(d.length() + 3, h, t))
	k.pop()


static func _gurt(
	k: MeshKit, a: Vector3, b: Vector3,
	breite: float, dicke: float, c: Color
) -> void:
	var ey := (b - a).normalized()
	var ex := ey.cross(Z).normalized()
	if ex.length_squared() < 0.01:
		ex = X
	var ez := ex.cross(ey).normalized()
	_mat(k, c)
	k.push_x(Transform3D(Basis(ex, ey, ez), (a + b) * 0.5))
	k.box(Vector3(breite, a.distance_to(b) + 6, dicke))
	k.pop()


static func _lichtleiste(
	k: MeshKit, p: Vector3, w: float, c := BLAU
) -> void:
	_b(k, p, Vector3(w, 21, 13), FUGE, 3)
	_b(k, p - Z * 10, Vector3(w - 14, 8, 7), c, 2)


static func _bild(
	k: MeshKit, p: Vector3, w: float, h: float, art: int
) -> void:
	k.push(p)
	_b(k, Vector3(0, 0, 2), Vector3(w, h, 14), GRAPHIT, 4)
	_b(k, Vector3(0, 0, -8), Vector3(w - 14, h - 14, 6), BILD, 2)

	var links := -w * 0.41
	var oben := h * 0.36

	_b(k, Vector3(0, oben, -14),
		Vector3(w * 0.84, 4, 6), CYAN)

	if art % 3 == 0:
		for i: int in 5:
			var laenge := w * (0.25 + float((i * 7 + art) % 11) * 0.042)
			var y := h * (0.19 - i * 0.12)
			_b(k, Vector3(links + laenge * 0.5, y, -14),
				Vector3(laenge, 4, 6), LICHT if i == 1 else BLAU)
			_rad(k, Vector3(w * 0.36, y, -14), Z,
				4, 6, GRUEN if i < 3 else CYAN, 7)
	elif art % 3 == 1:
		var r := minf(w, h) * 0.28
		_ring(k, Vector3(0, -h * 0.055, -14), Z, r, 3, CYAN, 24, 8)
		_ring(k, Vector3(0, -h * 0.055, -14), Z, r * 0.55, 3, BLAU, 20, 8)
		_b(k, Vector3(0, -h * 0.055, -14),
			Vector3(w * 0.75, 4, 6), LICHT)

		for s: float in [-1.0, 1.0]:
			var l := h * 0.33 - 2.0
			_b(k, Vector3(0, -h * 0.055 + s * (2.0 + l * 0.5), -14),
				Vector3(4, l, 6), LICHT)

		for i: int in 4:
			var a := i * 1.7 + 0.37
			_rad(k, Vector3(cos(a) * r * 0.72,
				sin(a) * r * 0.72 - h * 0.055, -14),
				Z, 4, 6, GRUEN, 6)
	else:
		var linie := PackedVector3Array()
		for i: int in 25:
			var f := float(i) / 24.0
			linie.push_back(Vector3(
				(f - 0.5) * w * 0.82,
				(sin(f * 9.0) * 0.18 + sin(f * 17.0) * 0.07) * h,
				-14
			))
		_leitung(k, linie, 3.0, CYAN, 8)
		for i: int in 6:
			_b(k, Vector3(links + i * w * 0.14, -h * 0.34, -14),
				Vector3(w * 0.092, 4, 6), BLAU)
	k.pop()


# ---------------------------------------------------------------------------
# Gebogenes Cockpitpult
# ---------------------------------------------------------------------------

static func _pultpunkt(x: float, y: float, versatz := 0.0) -> Vector3:
	var f := x / 2100.0
	return Vector3(x, y, 144.0 - f * f * 339.0 + versatz)


static func _lx_pultprofil(
	x: float,
	profil: PackedVector2Array
) -> PackedVector3Array:
	var p := _pultpunkt(x, 738)
	var steigung := -678.0 * x / (2100.0 * 2100.0)
	var n := Vector3(-steigung, 0, 1).normalized()
	var out := PackedVector3Array()

	for q: Vector2 in profil:
		var v := p + Y * q.y + n * q.x

		# Montagehuelle des urspruenglichen Pults.
		if absf(x) > 2094.0:
			if q.x >= 254.0:
				v.x = signf(x) * 2172.0
			if q.x <= -385.0:
				v.z = -563.0

		out.push_back(v)

	return out


static func _lx_pulthaut(k: MeshKit) -> void:
	# Querschnitt in Tiefe und Hoehe relativ zur Pultkurve.
	var profil := PackedVector2Array([
		Vector2(-380, -81),
		Vector2(254.5, -81),
		Vector2(254.5, -4),
		Vector2(193, -4),
		Vector2(193, 414),
		Vector2(213.5, 414),
		Vector2(213.5, 454),
		Vector2(150.5, 454),
		Vector2(150.5, 414),
		Vector2(164, 414),
		Vector2(164, 43),
		Vector2(154, 43),
		Vector2(154, 29),
		Vector2(164, 29),
		Vector2(164, -4),
		Vector2(-380, -4),
		Vector2(-380, -25),
		Vector2(-386, -25),
		Vector2(-386, -35),
		Vector2(-380, -35)
	])

	var farben: Array[Color] = [
		GRAU, TITAN, ELFEN, GRAU, GRAU,
		PERL, PERL, PERL, PERL, BILD,
		TITAN, BLAU, TITAN, GRAPHIT, ELFEN,
		HOLZ, GOLD, GOLD, GOLD, HOLZ
	]

	var vorher := _lx_pultprofil(-2095.0, profil)
	var idx := Geometry2D.triangulate_polygon(profil)
	var anfang := vorher.duplicate()

	for i: int in 24:
		var x1 := -2095.0 + float(i + 1) * 4190.0 / 24.0
		var nachher := _lx_pultprofil(x1, profil)

		for j: int in profil.size():
			var j1 := (j + 1) % profil.size()
			var a := vorher[j]
			var b := nachher[j]
			var c := nachher[j1]
			var d := vorher[j1]

			var n := (c - a).cross(d - b).normalized()
			var quer := (b - a).normalized()
			var tief := quer.cross(Y).normalized()
			var delta := profil[j1] - profil[j]
			var aus := tief * delta.y - Y * delta.x

			if n.dot(aus) < 0.0:
				n = -n

			_mat(k, farben[j])
			k.quad(
				k.vert(a, n),
				k.vert(b, n),
				k.vert(c, n),
				k.vert(d, n)
			)

		# Anzeigen auf der gemeinsamen Ebene des jeweiligen Bildfelds.
		var links := vorher[10]
		var rechts := nachher[10]
		var laenge := links.distance_to(rechts)
		var u := (rechts - links).normalized()
		var z := u.cross(Y).normalized()
		var mitte := (links + rechts) * 0.5

		k.push_x(Transform3D(Basis(u, Y, z), mitte))

		for j: int in 3:
			var y := 69.0 + j * 94.0 + 27.0 * sin(i * 0.56 + j)
			var w := laenge * (0.53 + 0.20 * sin(i * 1.4 + j))
			var x := -laenge * 0.39 + w * 0.5

			_b(k, Vector3(x, y, -3),
				Vector3(w, 5, 6),
				CYAN if j == 1 else BLAU)

		if i % 4 == 1:
			_ring(k, Vector3(0, 207, -4), Z, 54, 4, LICHT, 20, 6)
			_b(k, Vector3(0, 207, -3),
				Vector3(92, 5, 6), CYAN)
			_b(k, Vector3(0, 182, -3),
				Vector3(5, 45, 6), CYAN)
			_b(k, Vector3(0, 232, -3),
				Vector3(5, 45, 6), CYAN)

		k.pop()
		vorher = nachher

	# Nur die beiden aeusseren Stirnflaechen verschliessen.
	for s: float in [-1.0, 1.0]:
		var feld := anfang if s < 0.0 else vorher
		var n := Vector3(s, 0, -0.322 * s * s).normalized()

		_mat(k, ELFEN)
		for j: int in range(0, idx.size(), 3):
			k.tri(
				k.vert(feld[idx[j]], n),
				k.vert(feld[idx[j + 1]], n),
				k.vert(feld[idx[j + 2]], n)
			)


static func _pult(k: MeshKit) -> void:
	# Zwei zurückgesetzte Tragsäulen mit freiem Fußraum.
	for s: float in [-1.0, 1.0]:
		var x := s * 1460
		_b(k, Vector3(x, 32, 132),
			Vector3(657, 64, 766), GRAU, 20)
		_kasten(k, Vector3(x, 376, 165),
			Vector3(476, 677, 554), PERL)
		_b(k, Vector3(x, 573, 165),
			Vector3(525, 91, 612), FUGE, 17)
		_b(k, Vector3(x, 653, 141),
			Vector3(672, 146, 699), ELFEN, 32)
		_lichtleiste(k, Vector3(x, 114, -116), 370)
		for i: int in 7:
			_b(k, Vector3(x, 243 + i * 30, -115),
				Vector3(311, 8, 12), TITAN)

	# Tragende Traverse.
	_b(k, Vector3(0, 656, 267),
		Vector3(3820, 108, 219), GRAPHIT, 16)

	# Gemeinsame Gehrungspunkte der gebogenen Tischhaut.
	# Ein umlaufendes Profil ersetzt die ueberlappenden Segmentkaesten.
	_lx_pulthaut(k)

	# Drei leicht geneigte Touchflächen.
	for i: int in 3:
		var x := -875.0 + i * 875.0
		var p := _pultpunkt(x, 751, -113)
		k.push(p, Vector3(-73, 0, 0))
		_bild(k, Vector3.ZERO, 517, 277, i)
		k.pop()

	# Sidesticks und taktile Einstellräder.
	for s: float in [-1.0, 1.0]:
		var p := _pultpunkt(s * 1580, 724, -139)
		k.push(p)
		_rad(k, Y * 24, Y, 100, 54, GRAPHIT, 20, 8)
		for j: int in 4:
			_rad(k, Y * (54 + j * 15), Y,
				76 - j * 9, 19, GUMMI, 14)
		_stab(k, Vector3(0, 90, 0), Vector3(s * 25, 224, -17),
			22, TITAN)
		_b(k, Vector3(s * 26, 245, -21),
			Vector3(71, 136, 71), GRAPHIT, 21,
			Vector3(-11, 0, -s * 8))
		_rad(k, Vector3(s * 26, 290, -57), Z, 16, 18, BLAU, 12)
		_b(k, Vector3(s * 26, 314, -16),
			Vector3(37, 15, 36), GOLD, 5)
		k.pop()

		for j: int in 4:
			var x := s * (846 + j * 129)
			var q := _pultpunkt(x, 739, -299)
			_rad(k, q + Y * 12, Y, 43, 31, FUGE, 18)
			_rad(k, q + Y * 32, Y, 36, 25, CHROM, 18, 4)
			_ring(k, q + Y * 44, Y, 28, 4, GOLD, 16, 5)
			_b(k, q + Vector3(0, 46, -19), Vector3(5, 5, 18), BLAU)


# ---------------------------------------------------------------------------
# Pilotensitz
# ---------------------------------------------------------------------------

static func _sitz(k: MeshKit) -> void:
	_rad(k, Vector3(0, 34, 36), Y, 319, 68, GRAU, 28, 12)
	_rad(k, Vector3(0, 82, 36), Y, 271, 44, GRAPHIT, 24)
	_ring(k, Vector3(0, 98, 36), Y, 254, 10, BLAU, 28, 5)
	_rad(k, Vector3(0, 190, 36), Y, 111, 205, CHROM, 20)
	_rad(k, Vector3(0, 287, 36), Y, 176, 67, FUGE, 20, 8)
	_b(k, Vector3(0, 331, 13), Vector3(680, 104, 752), PERL, 41)

	# Sitzfläche und seitliche Schalenwangen.
	_b(k, Vector3(0, 422, -27), Vector3(565, 142, 738), LEDER, 57)
	_b(k, Vector3(0, 466, -68), Vector3(466, 67, 596), LEDERHELL, 29)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 293, 471, -32),
			Vector3(110, 169, 737), LEDERDUNKEL, 42)
		_stab(k, Vector3(s * 265, 516, -328),
			Vector3(s * 265, 516, 231), 5, NAHT, 6)

	# Rückenschale in drei unterschiedlich geneigten Abschnitten.
	k.push(Vector3(0, 788, 301), Vector3(10, 0, 0))
	_b(k, Vector3(0, 0, 64), Vector3(640, 788, 83), PERL, 32)
	_b(k, Vector3(0, 0, -5), Vector3(536, 737, 123), LEDER, 46)
	for i: int in 5:
		_b(k, Vector3(0, -263 + i * 130, -70),
			Vector3(418, 121, 59), LEDERHELL, 24)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 258, 0, -61),
			Vector3(105, 688, 158), LEDERDUNKEL, 40)
		_stab(k, Vector3(s * 221, -297, -106),
			Vector3(s * 221, 316, -106), 5, NAHT, 6)
	k.pop()

	# Kopfstütze mit seitlichen Schallflügeln und rückwärtigem Display.
	_b(k, Vector3(0, 1185, 333), Vector3(510, 230, 207), LEDER, 58)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 227, 1192, 254),
			Vector3(83, 201, 202), PERL, 33)
		_b(k, Vector3(s * 203, 1192, 216),
			Vector3(49, 158, 128), LEDERDUNKEL, 19)
	k.push(Vector3(0, 1192, 438), Vector3(0, 180, 0))
	_bild(k, Vector3.ZERO, 331, 141, 2)
	k.pop()

	# Armlehnen und Bedienelemente.
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 316, 348, 188),
			Vector3(s * 365, 626, 111), 35, TITAN)
		_b(k, Vector3(s * 358, 641, -47),
			Vector3(134, 108, 593), GRAU, 32)
		_b(k, Vector3(s * 358, 694, -12),
			Vector3(123, 48, 441), LEDER, 21)
		_b(k, Vector3(s * 358, 701, -268),
			Vector3(117, 29, 133), BILD, 8)
		for i: int in 3:
			_b(k, Vector3(s * 358, 717, -311 + i * 40),
				Vector3(73, 5, 15), CYAN if i == 0 else BLAU)
		_rad(k, Vector3(s * 358, 718, -171), Y, 29, 24, GOLD, 14)

	# Vier Schulter- und Beckengurte mit zentralem Schloss.
	for s: float in [-1.0, 1.0]:
		_gurt(k, Vector3(s * 198, 1115, 231),
			Vector3(s * 139, 813, 157), 55, 12, GURT)
		_gurt(k, Vector3(s * 139, 813, 157),
			Vector3(s * 36, 527, -51), 55, 12, GURT)
		_gurt(k, Vector3(s * 278, 489, 21),
			Vector3(s * 35, 527, -51), 49, 13, GURT)
		_b(k, Vector3(s * 144, 830, 155),
			Vector3(78, 64, 21), CHROM, 8)
	_rad(k, Vector3(0, 527, -55), Z, 58, 34, GRAPHIT, 16)
	_rad(k, Vector3(0, 527, -76), Z, 37, 17, GOLD, 12)


# ---------------------------------------------------------------------------
# Panoramafenster und HUD
# ---------------------------------------------------------------------------

static func _frontpunkt(x: float, y: float) -> Vector3:
	var f := x / 3000.0
	return Vector3(x, y, -391.0 + 752.0 * f * f)


static func _front(k: MeshKit) -> void:
	for i: int in 36:
		var x0 := -2980.0 + i * 5960.0 / 36.0
		var x1 := -2980.0 + (i + 1) * 5960.0 / 36.0
		var a := _frontpunkt(x0, 1200)
		var b := _frontpunkt(x1, 1200)

		_segment(k, a, b, 2308, 4, GLAS)

		for y: float in [46.0, 2354.0]:
			_segment(k, _frontpunkt(x0, y),
				_frontpunkt(x1, y), 92, 56, PERL)
		for y: float in [103.0, 2297.0]:
			_segment(k, _frontpunkt(x0, y),
				_frontpunkt(x1, y), 19, 29, CHROM)

		if i % 3 == 0:
			_stab(k, _frontpunkt(x0, 60), _frontpunkt(x0, 2340),
				17, TITAN, 8)
		else:
			_stab(k, _frontpunkt(x0, 65), _frontpunkt(x0, 2335),
				6, GLASRAND, 6)

		if i in [0, 35]:
			var x := x0 if i == 0 else x1
			_b(k, _frontpunkt(x, 1200),
				Vector3(40, 2400, 79), GRAU, 8)

		# Feine, bündige Heizleiter über die mittleren Scheiben.
		for y: float in [522.0, 1200.0, 1878.0]:
			_segment(k, _frontpunkt(x0, y),
				_frontpunkt(x1, y), 5, 9, GLASRAND)

	# HUD-Projektoren folgen der gewölbten Oberkante.
	for i: int in 12:
		var x0 := -2690.0 + float(i) * 448.3333
		var x1 := x0 + 448.3333
		var a := _frontpunkt(x0, 2243)
		var b := _frontpunkt(x1, 2243)
		_segment(k, a + Z * 29, b + Z * 29, 107, 83, GRAPHIT)
		_segment(k, a - Y * 42 + Z * 63,
			b - Y * 42 + Z * 63, 16, 19, BLAU)

		var p := (a + b) * 0.5 + Vector3(0, -53, 38)
		_rad(k, p, Y, 27, 19, CHROM, 12)
		_rad(k, p - Y * 12, Y, 20, 10, CYAN, 12)


static func _hud(k: MeshKit) -> void:
	_b(k, Vector3(0, 29, 0), Vector3(1600, 58, 100), ELFEN, 10)
	_b(k, Vector3(0, 58, 0), Vector3(1550, 24, 62), FUGE, 5)
	_b(k, Vector3(0, 474, 0), Vector3(1544, 837, 4), GLAS)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 773, 476, 0),
			Vector3(19, 842, 23), CHROM)
		_b(k, Vector3(s * 738, 104, 0),
			Vector3(111, 115, 77), TITAN, 9)
		_verschluss(k, Vector3(s * 738, 110, -41), -Z)

	_b(k, Vector3(0, 893, 0), Vector3(1556, 14, 18), GRAU)
	_lichtleiste(k, Vector3(0, 43, -42), 1330)

	# Aufgedampfte Anzeigegeometrie.
	for r: float in [89.0, 161.0]:
		_ring(k, Vector3(0, 481, -3), Z, r, 2.5, CYAN, 40, 5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 313, 481, -3),
			Vector3(388, 4, 4), LICHT)
		_b(k, Vector3(0, 481 + s * 150, -3),
			Vector3(4, 177, 4), LICHT)

		for i: int in 13:
			var y := 238.0 + i * 39.0
			var w := 64.0 if i % 3 == 0 else 31.0
			_b(k, Vector3(s * (578 + w * 0.5), y, -3),
				Vector3(w, 4, 4), BLAU)

		for i: int in 5:
			_b(k, Vector3(s * 309, 293 + i * 89, -3),
				Vector3(105 + i * 11, 3, 4), CYAN)

	for i: int in 29:
		var x := -560.0 + i * 40.0
		_b(k, Vector3(x, 785, -3),
			Vector3(3, 34 if i % 4 == 0 else 16, 4), LICHT)

	_schrift(k, "N 042", Vector3(0, 839, -5), 34, CYAN)
	_schrift(k, "V 018", Vector3(-482, 157, -5), 32, BLAU)
	_schrift(k, "A 000", Vector3(482, 157, -5), 32, BLAU)


# ---------------------------------------------------------------------------
# Metallgitter, Flurwände und Schiebetür
# ---------------------------------------------------------------------------

static func _gitter(
	k: MeshKit, p: Vector3, w: float, h: float,
	raster: float, dicke: float
) -> void:
	var nx := floori(w / raster)
	var ny := floori(h / raster)

	for i: int in range(nx + 1):
		var x := (float(i) - nx * 0.5) * raster
		_b(k, p + Vector3(x, 0, -2),
			Vector3(dicke, h + 8, 8), TITAN)

	for i: int in range(ny + 1):
		var y := (float(i) - ny * 0.5) * raster
		_b(k, p + Vector3(0, y, 2),
			Vector3(w + 8, dicke, 8), CHROM)


static func _gitterfront(k: MeshKit) -> void:
	# Tragender Aussenrahmen. Die Tiefe beruecksichtigt
	# die bisherigen Modellgrenzen von -80 bis +76 mm.
	const RAND := 54.0
	const SOCKEL := 150.0
	const OBEN := 2346.0
	const BREITE := 2892.0
	const HOEHE := OBEN - SOCKEL
	const MITTE := (SOCKEL + OBEN) * 0.5

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1473, 1200, 1),
			Vector3(RAND, 2400, 150), PERL, 3)

	_b(k, Vector3(0, 2373, 1),
		Vector3(BREITE, RAND, 150), PERL, 3)
	_b(k, Vector3(0, 75, 5),
		Vector3(BREITE, SOCKEL, 142), ELFEN, 5)

	# Sechs Gitterfelder je Scheibenkassette.
	# Raster 96.4 x 99.82 mm, beide Stabrichtungen 16 mm.
	for i: int in range(1, 30):
		var x: float = BREITE * (float(i) / 30.0 - 0.5)
		_b(k, Vector3(x, MITTE, -28),
			Vector3(16, HOEHE, 8), TITAN)

	for i: int in range(1, 22):
		var y: float = SOCKEL + HOEHE * float(i) / 22.0
		_b(k, Vector3(0, y, -20),
			Vector3(BREITE, 16, 8), GRAU)

	# Umlaufender Abstandhalter zur Glasscheibe.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1436, MITTE, -5),
			Vector3(20, HOEHE, 22), GRAPHIT)

	_b(k, Vector3(0, SOCKEL + 10, -5),
		Vector3(BREITE - 40, 20, 22), GRAPHIT)
	_b(k, Vector3(0, OBEN - 10, -5),
		Vector3(BREITE - 40, 20, 22), GRAPHIT)

	# Eine durchgehende 8-mm-Scheibe, Z 6 .. 14.
	_b(k, Vector3(0, MITTE, 10),
		Vector3(BREITE, HOEHE, 8), GLAS)

	# Schlanke Pfosten auf der Rueckseite des Glases.
	for i: int in range(1, 5):
		var x := -BREITE * 0.5 + float(i) * BREITE / 5.0
		_b(k, Vector3(x, MITTE, 25),
			Vector3(15, HOEHE, 22), GRAU, 2)

	# Der Diffusor steht als eigener Koerper auf dem Sockel.
	_b(k, Vector3(0, 105, -70),
		Vector3(2770, 21, 8), FUGE, 2)
	_b(k, Vector3(0, 105, -77),
		Vector3(2756, 9, 6), BLAU, 1)

	for x: float in [-1380.0, -690.0, 0.0, 690.0, 1380.0]:
		_rad(k, Vector3(x, 37, -70), -Z, 9, 8, TITAN, 12)
		_rad(k, Vector3(x, 37, -77), -Z, 5.4, 6, CHROM, 6)


static func _flurwand(k: MeshKit) -> void:
	_b(k, Vector3(0, 1200, 55), Vector3(3000, 2400, 10), GRAU)
	for x: float in [-1470.0, -750.0, 0.0, 750.0, 1470.0]:
		_b(k, Vector3(x, 1200, 5),
			Vector3(48, 2390, 104), TITAN)

	for y: float in [42.0, 308.0, 1160.0, 2060.0, 2354.0]:
		_b(k, Vector3(0, y, 6),
			Vector3(2990, 47, 97), GRAU)

	# Die Servicetür ersetzt das mittlere Feld der dritten Bahn.
	for i: int in 4:
		var x := -1125.0 + i * 750.0
		for j: int in 3:
			var unten: float = [94.0, 320.0, 2075.0][j]
			var oben: float = [298.0, 2044.0, 2340.0][j]
			if i == 2 and j == 1:
				continue
			_b(k, Vector3(x, (unten + oben) * 0.5, -47),
				Vector3(740, oben - unten, 12),
				PERL if (i + j) % 3 else ELFEN)

	_rahmen(k, Vector3(375, 1182, -44),
		742, 1724, 27, 31, FUGE)
	_b(k, Vector3(375, 1182, -47),
		Vector3(687, 1670, 12), KERAMIK)

	for y: float in [509.0, 1182.0, 1855.0]:
		_rad(k, Vector3(43, y, -33), Y, 14, 115, CHROM, 10)
	for y: float in [650.0, 1705.0]:
		_verschluss(k, Vector3(676, y, -56), -Z, 15)

	_b(k, Vector3(643, 1170, -54), Vector3(43, 277, 12), GRAPHIT, 5)
	_b(k, Vector3(640, 1170, -58), Vector3(13, 231, 4), GOLD)
	_schrift(k, "S 04", Vector3(371, 1870, -55), 42, TITAN)

	_lichtleiste(k, Vector3(0, 2059, -51), 2955)
	_b(k, Vector3(0, 48, -21), Vector3(3000, 96, 78), GRAU)
	_b(k, Vector3(0, 43, -57), Vector3(2900, 12, 6), BLAU)
	_b(k, Vector3(0, 2371, -21), Vector3(3000, 58, 78), ELFEN)


static func _tuer(k: MeshKit) -> void:
	# Feste Zarge mit zwei oberen Laufprofilen.
	_rahmen(k, Vector3(0, 1150, 0), 1100, 2300, 150, 53, PERL)
	for z: float in [-42.0, 42.0]:
		_b(k, Vector3(0, 2194, z), Vector3(1020, 35, 31), TITAN)
		_b(k, Vector3(0, 54, z), Vector3(1021, 19, 27), GRAPHIT)

	_kasten(k, Vector3(0, 2230, 0), Vector3(1040, 128, 138), GRAU)

	# Einzelnes Türblatt.
	_rahmen(k, Vector3(0, 1115, 0), 996, 2118, 52, 37, CHROM)
	_b(k, Vector3(0, 1115, 12), Vector3(935, 2058, 4), GLAS)
	_gitter(k, Vector3(0, 1115, -5), 930, 2040, 30, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 487, 1115, -30),
			Vector3(16, 2116, 11), BLAU)
		_b(k, Vector3(s * 513, 1120, -46),
			Vector3(14, 2101, 40), FUGE)
		for y: float in [110.0, 2130.0]:
			_rad(k, Vector3(s * 403, y, 0), Z,
				32, 74, TITAN, 12)
			_rad(k, Vector3(s * 403, y, -38), Z,
				13, 9, GOLD, 8)

	_lichtleiste(k, Vector3(0, 2176, -62), 990)
	_lichtleiste(k, Vector3(0, 76, -62), 990)

	_b(k, Vector3(0, 2240, -68), Vector3(418, 68, 13), FUGE, 5)
	for i: int in 5:
		_rad(k, Vector3(-144 + i * 72, 2240, -73),
			Z, 15, 4, CYAN if i == 2 else LINSE_FARBE(), 12)

	_b(k, Vector3(447, 1120, -36), Vector3(81, 268, 27), GRAPHIT, 7)
	_b(k, Vector3(447, 1120, -51), Vector3(43, 193, 9), GLASRAND)
	_b(k, Vector3(447, 1158, -56), Vector3(17, 80, 5), CYAN)


static func LINSE_FARBE() -> Color:
	return Color("34546b")


# ---------------------------------------------------------------------------
# Schlafbereich
# ---------------------------------------------------------------------------

static func _bett(k: MeshKit) -> void:
	# Der Sockel liegt weit hinter der sichtbaren Außenkante.
	_kasten(k, Vector3(-100, 81, 0),
		Vector3(1380, 162, 1370), GRAPHIT)
	_b(k, Vector3(-100, 157, 0),
		Vector3(1510, 44, 1490), GRAU, 16)
	_b(k, Vector3(-100, 184, 0),
		Vector3(1690, 26, 1660), BLAU, 10)

	# Umlaufender Bettrahmen mit dünner Holzauflage.
	# Holzrahmen um einen entsprechend schmaleren Bettkasten.
	# Aussenkanten X -1090 bis 890, Z -946 bis 946.
	_kasten(k, Vector3(-100, 229, 0),
		Vector3(1916, 87, 1828), ELFEN)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(-100 + s * 974, 242, 0),
			Vector3(32, 92, 1828), HOLZ, 8)
		_b(k, Vector3(-100, 242, s * 930),
			Vector3(1980, 92, 32), HOLZHELL, 8)

	_b(k, Vector3(-100, 327, -18),
		Vector3(1907, 153, 1756), LEDERHELL, 61)
	_b(k, Vector3(-100, 404, -21),
		Vector3(1844, 28, 1680), NAHT, 12)

	# Kopfteil und zurückgesetzte Leseleuchten.
	_b(k, Vector3(-100, 399, 881),
		Vector3(1980, 402, 138), ELFEN, 39)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(-100 + s * 472, 441, 808),
			Vector3(925, 273, 89), LEDER, 34)
		_b(k, Vector3(-100 + s * 472, 489, 539),
			Vector3(716, 172, 391), LEDERHELL, 74,
			Vector3(-8, 0, s * 3))
		_stab(k, Vector3(-100 + s * 472 - 280, 518, 363),
			Vector3(-100 + s * 472 + 280, 518, 363), 5, NAHT)

	_lichtleiste(k, Vector3(-100, 573, 800), 1790, LICHT)

	# Gefaltete Decke mit mehreren gegeneinander versetzten Lagen.
	_b(k, Vector3(-100, 441, -330),
		Vector3(1835, 68, 1078), TEXTIL, 30)
	_b(k, Vector3(-100, 483, 73),
		Vector3(1820, 63, 279), TEXTILHELL, 29)
	_b(k, Vector3(-100, 465, -798),
		Vector3(1816, 51, 169), TEXTILDUNKEL, 22)

	for i: int in 12:
		var x := -933.0 + float(i) * 151.0
		_b(k, Vector3(x, 479, -388),
			Vector3(7, 8, 620), TEXTILHELL, 2)

	# Eingebauter schmaler Nachttisch.
	_kasten(k, Vector3(995, 289, 609),
		Vector3(210, 380, 646), PERL, false)
	_b(k, Vector3(995, 496, 609),
		Vector3(210, 34, 658), HOLZ, 9)
	_b(k, Vector3(995, 311, 280),
		Vector3(190, 274, 12), GRAU)
	_b(k, Vector3(995, 393, 268),
		Vector3(125, 14, 12), GOLD)
	_rad(k, Vector3(994, 517, 641), Y, 73, 17, GRAPHIT, 16)
	_ring(k, Vector3(994, 527, 641), Y, 57, 5, BLAU, 18, 5)


static func _kleiderwand(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 1150, 0),
		Vector3(2000, 2300, 600), PERL, false)

	_b(k, Vector3(0, 89, -238), Vector3(1975, 178, 97), GRAU)
	_b(k, Vector3(0, 2221, -240), Vector3(1970, 141, 98), ELFEN)

	for x: float in [-960.0, 0.0, 960.0]:
		_b(k, Vector3(x, 1160, 0), Vector3(23, 2050, 566), TITAN)

	for y: float in [157.0, 2158.0]:
		_b(k, Vector3(0, y, -258), Vector3(1950, 47, 75), GRAPHIT)
		for z: float in [-276.0, -243.0]:
			_b(k, Vector3(0, y, z), Vector3(1924, 21, 17), CHROM)

	for s: float in [-1.0, 1.0]:
		var x := s * 477
		var z := -275.0 if s < 0 else -245.0
		_rahmen(k, Vector3(x, 1159, z), 972, 1996, 28, 29, GRAU)
		_b(k, Vector3(x, 1159, z),
			Vector3(930, 1954, 10), SPIEGEL)
		_b(k, Vector3(x, 1159, z + 10),
			Vector3(942, 1970, 10), ELFEN)
		_b(k, Vector3(x - s * 433, 1160, z - 15),
			Vector3(38, 1850, 18), GOLD, 7)
		_b(k, Vector3(x + s * 449, 1160, z - 15),
			Vector3(14, 1917, 10), BLAU)
		for y: float in [226.0, 2092.0]:
			_verschluss(k, Vector3(x - s * 434, y, z - 24), -Z)

	_lichtleiste(k, Vector3(0, 2194, -291), 1870, LICHT)
	_lichtleiste(k, Vector3(0, 102, -290), 1840)
	_b(k, Vector3(0, 2252, -292),
		Vector3(167, 39, 12), FUGE, 5)
	_rad(k, Vector3(0, 2252, -298), Z, 13, 4, CYAN, 12)


# ---------------------------------------------------------------------------
# Deckenklima
# ---------------------------------------------------------------------------

static func _klima(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 200, 0),
		Vector3(1000, 400, 600), ELFEN, false)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 462, 201, -242),
			Vector3(76, 385, 116), PERL, 16)
		_b(k, Vector3(s * 423, 209, -232),
			Vector3(14, 287, 89), TITAN)

	_b(k, Vector3(0, 208, -129),
		Vector3(887, 291, 12), GRAPHIT)

	# Luftauslass mit zwei gegeneinander gerichteten Lamellengruppen.
	for i: int in 10:
		var y := 91.0 + i * 26
		_b(k, Vector3(0, y, -220),
			Vector3(873, 9, 136), GRAU, 2,
			Vector3(-17 + i * 2.4, 0, 0))

	for i: int in 9:
		_b(k, Vector3(-404 + i * 101, 208, -176),
			Vector3(9, 275, 73), TITAN)

	_b(k, Vector3(0, 354, -244), Vector3(905, 76, 100), PERL, 16)
	_b(k, Vector3(0, 41, -247), Vector3(915, 72, 97), GRAU, 12)
	_lichtleiste(k, Vector3(-107, 354, -292), 563)

	_rad(k, Vector3(347, 354, -289), Z, 30, 18, GRAPHIT, 16)
	_rad(k, Vector3(347, 354, -298), Z, 19, 4, GLAS, 14)

	# Filter und Leitungen im rückwärtigen Gehäuse.
	for i: int in 18:
		_b(k, Vector3(-408 + i * 48, 190, 82),
			Vector3(9, 330, 340), GRAU)
	for y: float in [76.0, 190.0, 304.0]:
		_rad(k, Vector3(0, y, 141), X, 19, 979, TITAN, 10)

	for s: float in [-1.0, 1.0]:
		for z: float in [-179.0, 179.0]:
			_verschluss(k, Vector3(s * 453, 392, z), Y, 12)


# ---------------------------------------------------------------------------
# Technikschrank
# ---------------------------------------------------------------------------

static func _technik(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 1000, 0),
		Vector3(1200, 2000, 600), PERL, false)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 549, 1000, -237),
			Vector3(78, 1980, 118), GRAU, 12)
		_b(k, Vector3(s * 497, 1000, -249),
			Vector3(21, 1910, 63), TITAN)

	for y: float in [76.0, 563.0, 1280.0, 1641.0, 1940.0]:
		_b(k, Vector3(0, y, 0), Vector3(1150, 29, 549), GRAU)
		_b(k, Vector3(0, y, -259), Vector3(1090, 50, 62), TITAN)

	# Filterkartuschen im unteren Fach.
	for i: int in 4:
		var x := -366.0 + float(i) * 244.0
		_rad(k, Vector3(x, 321, 17), Y, 88, 422, ELFEN, 18, 11)
		for y: float in [115.0, 519.0]:
			_rad(k, Vector3(x, y, 17), Y, 100, 50, GRAPHIT, 16)
			_ring(k, Vector3(x, y, 17), Y, 100, 8, CHROM, 18, 5)
		_b(k, Vector3(x, 315, -70), Vector3(79, 226, 11), PERL)
		_b(k, Vector3(x, 315, -78), Vector3(19, 171, 7), BLAU)

	# Zwei gläserne Aufbereitungssäulen.
	for s: float in [-1.0, 1.0]:
		var x := s * 239
		_rohr(k, Vector3(x, 922, 29), Y, 151, 597, 4, GLAS, 24)
		_rad(k, Vector3(x, 860, 29), Y, 93, 466, GLASRAND, 18)
		for y: float in [624.0, 1213.0]:
			_rad(k, Vector3(x, y, 29), Y, 171, 60, GRAU, 20)
			_ring(k, Vector3(x, y, 29), Y, 164, 12, GOLD, 20, 6)
		for i: int in 9:
			_b(k, Vector3(x, 704 + i * 52, -123),
				Vector3(69 if i % 4 == 0 else 37, 5, 6), CHROM)

	# Rückwärtige Sammelleitungen.
	for i: int in 3:
		var x := -447.0 + i * 447.0
		_stab(k, Vector3(x, 107, 216),
			Vector3(x, 1587, 216), 22, TITAN, 10)
		for y: float in [300.0, 679.0, 1147.0, 1462.0]:
			_rohr(k, Vector3(x, y, 216), Y, 30, 31, 13, GOLD, 12)

	for y: float in [593.0, 1246.0]:
		_stab(k, Vector3(-459, y, 112),
			Vector3(459, y, 112), 21, CHROM, 10)

	# Drei Handventile mit Markierungen.
	for i: int in 3:
		var x := -319.0 + i * 319.0
		var p := Vector3(x, 1460, -174)
		_rad(k, Vector3(x, 1460, 5), Z, 43, 395, TITAN, 12)
		_rad(k, p, Z, 51, 89, GOLD, 12)
		_ring(k, p - Z * 54, Z, 101, 12, CHROM, 20, 6)
		for j: int in 3:
			var a := TAU * float(j) / 3.0
			_stab(k, p - Z * 54,
				p + Vector3(cos(a) * 101, sin(a) * 101, -54),
				9, GOLD, 6)
		_rad(k, p - Z * 65, Z, 22, 24, BLAU, 10)

	# Außenliegende Glasscheibe mit schmalem Türrahmen.
	_rahmen(k, Vector3(0, 672, -264), 1030, 1229, 43, 29, CHROM)
	_b(k, Vector3(0, 672, -258), Vector3(984, 1192, 4), GLAS)
	for y: float in [200.0, 682.0, 1111.0]:
		_rad(k, Vector3(-501, y, -267), Y, 20, 110, TITAN, 12)

	_b(k, Vector3(0, 1794, -238), Vector3(1080, 301, 91), ELFEN, 13)
	_bild(k, Vector3(-237, 1794, -284), 474, 223, 2)
	_bild(k, Vector3(249, 1794, -284), 437, 223, 0)
	_lichtleiste(k, Vector3(0, 1956, -278), 983)
	_schrift(k, "O2      CO2      H2O",
		Vector3(0, 1601, -288), 42, GRAPHIT)


# ---------------------------------------------------------------------------
# Lounge
# ---------------------------------------------------------------------------

static func _sofa(k: MeshKit) -> void:
	# Zurückgesetzter Sockel und durchgehende Holzschale.
	_kasten(k, Vector3(0, 92, 54),
		Vector3(2150, 184, 710), GRAPHIT)
	_b(k, Vector3(0, 177, 32),
		Vector3(2360, 36, 805), TITAN, 12)
	_b(k, Vector3(0, 203, 28),
		Vector3(2480, 37, 890), BLAU, 13)

	# Der Kasten endet an der Innenseite der Armlehnen.
	_kasten(k, Vector3(0, 253, 8),
		Vector3(2364, 91, 954), ELFEN)

	# Frontleiste mit eigener, sechs Millimeter starker Einlage.
	_b(k, Vector3(0, 261, -481.5),
		Vector3(2364, 76, 25), HOLZ, 5)
	_b(k, Vector3(0, 286, -497),
		Vector3(2320, 12, 6), GOLD, 2)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1232, 369.25, 0),
			Vector3(100, 324.5, 990), PERL, 29)
		_b(k, Vector3(s * 1240, 562, -8),
			Vector3(120, 61, 930), LEDER, 26)
		_b(k, Vector3(s * 1291, 402, 35),
			Vector3(18, 176, 708), HOLZ, 5)

	# Rückwand und einzelne Polster.
	_b(k, Vector3(0, 516, 401),
		Vector3(2430, 537, 141), GRAU, 47, Vector3(6, 0, 0))

	for i: int in 3:
		var x := -783.0 + float(i) * 783.0
		_b(k, Vector3(x, 364, -71),
			Vector3(774, 150, 798),
			LEDER if i != 1 else LEDERHELL, 57)
		_b(k, Vector3(x, 588, 273),
			Vector3(769, 398, 180),
			TEXTIL if i != 1 else TEXTILHELL, 65,
			Vector3(9, 0, 0))

		# Umlaufende Keder der Sitzflächen.
		_stab(k, Vector3(x - 323, 394, -456),
			Vector3(x + 323, 394, -456), 5, NAHT, 6)
		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(x + s * 365, 398, -389),
				Vector3(x + s * 365, 398, 211), 5, NAHT, 6)

		# Naehte in den lokalen Achsen des geneigten Polsters.
		k.push(Vector3(x, 588, 273), Vector3(9, 0, 0))
		for j: int in 5:
			_b(k, Vector3(-246 + j * 123, 0, -94),
				Vector3(6, 250, 8), TEXTILDUNKEL, 2)
		k.pop()

	# Kleine Kissen und integrierte Lesestreifen.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 957, 532, 54),
			Vector3(329, 269, 166), LEDERHELL, 64,
			Vector3(14, s * 12, s * 11))
		_b(k, Vector3(s * 1160, 693, 318),
			Vector3(38, 151, 42), CHROM, 9)
		_b(k, Vector3(s * 1160, 693, 291),
			Vector3(19, 123, 15), LICHT, 5)

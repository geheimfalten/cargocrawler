extends RefCounted

## Gerüstbau, nachgerüstete Werkzeuge und Werftbeleuchtung.
## Werkstattmaße in Millimetern, Schnittstelle in Metern.
## Ursprung jeweils Mitte Standfläche. Bedienseite -Z.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b58034")
const ROT := Color("a13b2e")
const GELB := Color("e0b324")
const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("c0c9ca")
const EISEN := Color("505b60")
const DUNKEL := Color("343f45")
const NAHT := Color("818783")
const MESSING := Color("b89050")
const KUPFER := Color("b9784a")
const GUMMI := Color("252a2d")
const SCHLAUCH := Color("30383b")
const KABEL := Color("454e50")
const KABELROT := Color("92382d")
const PORZELLAN := Color("ded9c5")
const CREME := Color("e7dfc5")
const PAPIER := Color("dfd3ad")
const BAND := Color("ada386")
const HOLZ := Color("946843")
const GLAS := Color("9eaca5")
const GLASHELL := Color("d3c9a9")
const LINSE := Color("bb8537")
const BILD := Color("142426")
const LICHT := Color("ffd98a")
const GRUEN := Color("83d59b")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_geruest_feld",
		"ut_geruest_ecke",
		"ut_geruest_leiter",
		"ut_geruest_konsole",
		"ut_geruest_dach",
		"ut_geruest_haken",
		"ut_strebe_gitter",
		"ut_strebe_kreuz",
		"ut_strebe_stuetze",
		"ut_anbau_werkzeugbrett",
		"ut_anbau_winde",
		"ut_anbau_schraubstock",
		"ut_anbau_kabeltrommel",
		"ut_anbau_schlauchhalter",
		"ut_lampe_klemm",
		"ut_lampe_kaefig",
		"ut_lampe_gitter",
		"ut_lampe_magnet",
		"ut_lampe_rundum",
		"ut_lampe_kette",
		"ut_lampe_strahler",
		"ut_lampe_kaputt",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_geruest_feld":
			_geruest_feld(k)
		"ut_geruest_ecke":
			_geruest_ecke(k)
		"ut_geruest_leiter":
			_geruest_leiter(k)
		"ut_geruest_konsole":
			_geruest_konsole(k)
		"ut_geruest_dach":
			_geruest_dach(k)
		"ut_geruest_haken":
			_geruest_haken(k)
		"ut_strebe_gitter":
			_strebe_gitter(k)
		"ut_strebe_kreuz":
			_strebe_kreuz(k)
		"ut_strebe_stuetze":
			_strebe_stuetze(k)
		"ut_anbau_werkzeugbrett":
			_werkzeugbrett(k)
		"ut_anbau_winde":
			_winde(k)
		"ut_anbau_schraubstock":
			_schraubstock(k)
		"ut_anbau_kabeltrommel":
			_kabeltrommel(k)
		"ut_anbau_schlauchhalter":
			_schlauchhalter(k)
		"ut_lampe_klemm":
			_lampe_klemm(k)
		"ut_lampe_kaefig":
			_lampe_kaefig(k)
		"ut_lampe_gitter":
			_lampe_gitter(k)
		"ut_lampe_magnet":
			_lampe_magnet(k)
		"ut_lampe_rundum":
			_lampe_rundum(k)
		"ut_lampe_kette":
			_lampe_kette(k)
		"ut_lampe_strahler":
			_lampe_strahler(k)
		"ut_lampe_kaputt":
			_lampe_kaputt(k)
		_:
			push_error("Unbekanntes Werftteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen und Werkstattbeschläge
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, KABEL, KABELROT, SCHWARZ]:
		k.mat(c, 0.04, 0.78)
	elif c in [GLAS, GLASHELL, LINSE]:
		k.mat(c, 0.18, 0.19)
	elif c == LICHT:
		k.mat(c, 0.04, 0.25, 1.2)
	elif c == GRUEN:
		k.mat(c, 0.05, 0.35, 0.4)
	elif c == PORZELLAN:
		k.mat(c, 0.04, 0.31)
	else:
		k.mat(c, 0.08, 0.69)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, fase := 0.0, rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, c: Color,
	n := 12, fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 8
) -> void:
	_rad(k, (a + b) * 0.5, b - a, r, a.distance_to(b), c, n)


static func _holm(
	k: MeshKit, a: Vector3, b: Vector3,
	w: float, t: float, c: Color, fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), t), fase)
	k.pop()


static func _rohr(
	k: MeshKit, a: Vector3, b: Vector3,
	r := 24.0, wand := 6.0,
	c := STAHL, n := 10
) -> void:
	var l := a.distance_to(b)
	var innen := r - wand
	_stoff(k, c)
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, l),
		Vector2(innen, l),
		Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color,
	n := 14, m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _schlauch(
	k: MeshKit, p: PackedVector3Array,
	r: float, c := SCHLAUCH, sub := 2, n := 7
) -> void:
	_stoff(k, c)
	k.tube(MeshKit.smooth_points(p, sub), r, n, true)


static func _profil(
	k: MeshKit, p: Vector3, poly: PackedVector2Array,
	t: float, c: Color, rot := Vector3.ZERO,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(poly, t, fase)
	k.pop()


static func _rahmen(
	k: MeshKit, p: Vector3,
	aussen: Vector2, innen: Vector2,
	t: float, c: Color, rot := Vector3.ZERO,
	r := 12.0, seg := 2
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.frame(
		MeshKit.round_rect(aussen.x, aussen.y, r, seg),
		MeshKit.round_rect(innen.x, innen.y, r * 0.55, seg),
		t
	)
	k.pop()


static func _schraube(
	k: MeshKit, p: Vector3, n: Vector3, r := 12.0
) -> void:
	_rad(k, p + n * r * 0.12, n, r, r * 0.96, STAHL, 6)


## Druckstriche als geschlossene Körper aus dem Zeichensatz von MeshKit.
static func _druck(
	k: MeshKit, p: Vector3, text: String,
	h: float, c: Color, rot := Vector3.ZERO
) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var punkte: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, rot)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stoff(k, c)

	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var d := (b - a).abs()
		k.box(Vector3(d.x * 0.96, d.y, 6), 0.0, (a + b) * 0.5)

	k.pop()
	k.pop()


static func _schild(
	k: MeshKit, p: Vector3, text: String,
	h: float, rot := Vector3.ZERO,
	grund := SCHWARZ, tinte := CREME
) -> void:
	var w := float(text.length() * 6 - 1) * h / 7.0
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w + h * 0.67, h * 1.53, 12), grund)
	_druck(k, Vector3(0, 0, -6), text, h, tinte)
	k.pop()


static func _zettel(
	k: MeshKit, p: Vector3, nummer: String,
	rot := Vector3.ZERO
) -> void:
	k.push(p, rot)

	_b(k, Vector3.ZERO, Vector3(104, 132, 9), PAPIER)
	_b(k, Vector3(-16, 61, -4),
		Vector3(73, 18, 9), BAND, 0.0, Vector3(0, 0, -7))
	_b(k, Vector3(24, -59, -4),
		Vector3(46, 17, 9), BAND, 0.0, Vector3(0, 0, 8))
	_druck(k, Vector3(0, 25, -5), nummer, 26, SCHWARZ,
		Vector3(0, 0, -4))

	for i: int in 3:
		_b(k, Vector3(-4, -8 - i * 13, -5),
			Vector3(72 - i * 8, 4, 7), EISEN)
	k.pop()


static func _warnband(
	k: MeshKit, p: Vector3, w: float, h: float,
	zahl: int, rot := Vector3.ZERO
) -> void:
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w, h, 12), GELB)
	var teil := w / float(zahl)
	var schraeg := minf(h * 0.52, teil * 0.30)

	for i: int in zahl:
		_profil(k, Vector3(-w * 0.5 + teil * i, 0, -6),
			PackedVector2Array([
				Vector2(0, -h * 0.46),
				Vector2(teil * 0.45, -h * 0.46),
				Vector2(teil * 0.45 + schraeg, h * 0.46),
				Vector2(schraeg, h * 0.46),
			]), 8, SCHWARZ)
	k.pop()


static func _naht(
	k: MeshKit, a: Vector3, b: Vector3,
	r := 8.0, zahl := 9
) -> void:
	var punkte := PackedVector3Array()
	var radien := PackedFloat32Array()
	var basis := MeshKit.basis_y(b - a)

	for i: int in zahl + 1:
		var t := float(i) / float(zahl)
		var q := a.lerp(b, t)
		q += basis.x * sin(i * 2.71) * r * 0.16
		punkte.push_back(q)
		radien.push_back(r * (1.0 + 0.14 * sin(i * 3.48)))

	k.mat(NAHT, 0.8, 0.4)
	k.tube(punkte, r, 6, true, radien)


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float,
	c: Color, rot := Vector3.ZERO
) -> void:
	var poly := PackedVector2Array([
		Vector2(-w * 0.49, -h * 0.43),
		Vector2(w * 0.31, -h * 0.50),
		Vector2(w * 0.50, -h * 0.26),
		Vector2(w * 0.47, h * 0.46),
		Vector2(-w * 0.34, h * 0.50),
		Vector2(-w * 0.50, h * 0.22),
	])

	k.push(p, rot)
	_profil(k, Vector3.ZERO, poly, 14, c)

	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_naht(k, Vector3(a.x, a.y, -4),
			Vector3(b.x, b.y, -4), 7, 3)

	k.pop()


## Gebogenes Hohlrohr. Äußere und innere Wand werden getrennt
## aufgebaut und an den beiden Enden durch Ringflächen geschlossen.
static func _bogenrohr(
	k: MeshKit, p: PackedVector3Array,
	r: float, wand: float, c: Color, n := 8
) -> void:
	if p.size() < 2:
		return

	_stoff(k, c)

	var aussen: Array[PackedInt32Array] = []
	var innen: Array[PackedInt32Array] = []
	var punkte_a: Array[PackedVector3Array] = []
	var punkte_i: Array[PackedVector3Array] = []
	var seite := MeshKit.basis_y((p[1] - p[0]).normalized()).x

	for j: int in p.size():
		var tangente := (
			p[mini(j + 1, p.size() - 1)] - p[maxi(j - 1, 0)]
		).normalized()

		seite = (seite - tangente * seite.dot(tangente)).normalized()
		var quer := tangente.cross(seite)
		var va := PackedInt32Array()
		var vi := PackedInt32Array()
		var pa := PackedVector3Array()
		var pi := PackedVector3Array()

		for i: int in n:
			var a := TAU * float(i) / float(n)
			var normal := seite * cos(a) + quer * sin(a)
			var qa := p[j] + normal * r
			var qi := p[j] + normal * (r - wand)

			va.push_back(k.vert(qa, normal))
			vi.push_back(k.vert(qi, -normal))
			pa.push_back(qa)
			pi.push_back(qi)

		aussen.push_back(va)
		innen.push_back(vi)
		punkte_a.push_back(pa)
		punkte_i.push_back(pi)

	for j: int in p.size() - 1:
		for i: int in n:
			var q := (i + 1) % n
			k.quad(aussen[j][i], aussen[j][q],
				aussen[j + 1][q], aussen[j + 1][i])
			k.quad(innen[j][i], innen[j + 1][i],
				innen[j + 1][q], innen[j][q])

	for j: int in [0, p.size() - 1]:
		var normal := (p[0] - p[1]).normalized()
		if j > 0:
			normal = (p[j] - p[j - 1]).normalized()

		for i: int in n:
			var q := (i + 1) % n
			k.quad(
				k.vert(punkte_a[j][i], normal, 1.0),
				k.vert(punkte_a[j][q], normal, 1.0),
				k.vert(punkte_i[j][q], normal, 1.0),
				k.vert(punkte_i[j][i], normal, 1.0)
			)


# ---------------------------------------------------------------------------
# Gerüstkupplungen, Ständer und Rost
# ---------------------------------------------------------------------------

static func _schelle(
	k: MeshKit, p: Vector3, achse: Vector3,
	c := EISEN
) -> void:
	var n := achse.normalized()
	_rohr(k, p - n * 31, p + n * 31, 35, 16, c, 10)


static func _kupplung(
	k: MeshKit, p: Vector3,
	a: Vector3, b: Vector3, c := BRAUN
) -> void:
	_schelle(k, p, a, c)
	_schelle(k, p, b, EISEN)

	var n := a.normalized().cross(b.normalized())
	if n.length_squared() < 0.001:
		n = Vector3.FORWARD
	n = n.normalized()

	_rad(k, p + n * 31, n, 17, 25, STAHL, 6)


static func _fuss(k: MeshKit, x: float, z: float) -> void:
	_b(k, Vector3(x, 8, z),
		Vector3(120, 16, 120), EISEN, 3)
	_rohr(k, Vector3(x, 9, z), Vector3(x, 99, z),
		38, 19, BRAUN, 10)
	_rad(k, Vector3(x, 83, z), Vector3.UP,
		44, 21, STAHL, 8)

	for d: float in [-1.0, 1.0]:
		_schraube(k, Vector3(x + d * 42, 16, z - d * 42),
			Vector3.UP, 9)


static func _rostboden(
	k: MeshKit, w: float, t: float, y: float,
	anzahl: int
) -> void:
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(0, y, d * (t * 0.5 - 13)),
			Vector3(w, 45, 26), GRUND)
		_b(k, Vector3(d * (w * 0.5 - 13), y, 0),
			Vector3(26, 45, t - 12), EISEN)

	for i: int in anzahl:
		var x := lerpf(-w * 0.5 + 28, w * 0.5 - 28,
			float(i) / float(anzahl - 1))
		_b(k, Vector3(x, y + 3, 0),
			Vector3(13, 36, t - 21),
			ROST if i % 11 == 3 else STAHL)

	for i: int in 9:
		var z := lerpf(-t * 0.5 + 34, t * 0.5 - 34, i / 8.0)
		_b(k, Vector3(0, y + 13, z),
			Vector3(w - 18, 14, 11), EISEN)


static func _diagonale(
	k: MeshKit, a: Vector3, b: Vector3,
	c: Color, verbogen := false
) -> void:
	var n := (b - a).normalized()

	if verbogen:
		var m := (a + b) * 0.5 + Vector3(17, -31, 12)
		_rohr(k, a, m + n * 12, 24, 6, c, 8)
		_rohr(k, m - n * 12, b, 24, 6, c, 8)
		_schelle(k, m, n, ROST)
	else:
		_rohr(k, a, b, 24, 6, c, 8)

	_kupplung(k, a, Vector3.UP, n)
	_kupplung(k, b, Vector3.UP, n)


# ---------------------------------------------------------------------------
# Gerüstfeld
# ---------------------------------------------------------------------------

static func _geruest_feld(k: MeshKit) -> void:
	for x: float in [-1440, 1440]:
		for z: float in [-540, 540]:
			_fuss(k, x, z)
			_rohr(k, Vector3(x, 46, z),
				Vector3(x, 2000, z), 24, 6,
				ROST if x < 0 and z > 0 else STAHL)

			_schelle(k, Vector3(x, 1954, z),
				Vector3.UP, LACK)

		_rohr(k, Vector3(x, 849, -559),
			Vector3(x, 849, 559), 24, 6, BRAUN)

		for z: float in [-540, 540]:
			_kupplung(k, Vector3(x, 849, z),
				Vector3.UP, Vector3.BACK)

	# Riegel reichen bis zur Anschlussfläche des nächsten Felds.
	for z: float in [-540, 540]:
		_rohr(k, Vector3(-1500, 885, z),
			Vector3(1500, 885, z), 24, 6, EISEN, 10)

		for x: float in [-1440, 1440]:
			_kupplung(k, Vector3(x, 885, z),
				Vector3.UP, Vector3.RIGHT, LACK)

	_diagonale(k, Vector3(-1440, 152, 540),
		Vector3(1440, 1834, 540), STAHL)
	_diagonale(k, Vector3(1440, 184, -540),
		Vector3(-1440, 817, -540), BRAUN, true)

	# Einzelne Roststäbe und zusätzliche Unterzüge.
	for x: float in [-935, 0, 935]:
		_rohr(k, Vector3(x, 881, -552),
			Vector3(x, 881, 552), 24, 6, STAHL, 8)
		for z: float in [-540, 540]:
			_kupplung(k, Vector3(x, 882, z),
				Vector3.RIGHT, Vector3.BACK)

	_rostboden(k, 2924, 1112, 921, 43)

	# Geländer nur an der hinteren Längsseite.
	for y: float in [1398, 1932]:
		_rohr(k, Vector3(-1500, y, 540),
			Vector3(1500, y, 540), 24, 6,
			OCHER_COLOR() if y > 1500 else STAHL)

		for x: float in [-1440, 0, 1440]:
			_kupplung(k, Vector3(x, y, 540),
				Vector3.UP, Vector3.RIGHT)

	_rohr(k, Vector3(0, 895, 540),
		Vector3(0, 1960, 540), 24, 6, LACK)

	_b(k, Vector3(0, 1026, 545),
		Vector3(2880, 181, 14), BRAUN)
	_b(k, Vector3(0, 1112, 545),
		Vector3(2891, 19, 34), ROST)

	_flicken(k, Vector3(-918, 1030, 537),
		235, 116, GRUND)
	_schild(k, Vector3(848, 1022, 537), "HBS-03", 44)


static func OCHER_COLOR() -> Color:
	return OCKER


# ---------------------------------------------------------------------------
# Eckfeld
# ---------------------------------------------------------------------------

static func _geruest_ecke(k: MeshKit) -> void:
	for x: float in [-540, 540]:
		for z: float in [-540, 540]:
			_fuss(k, x, z)
			_rohr(k, Vector3(x, 52, z),
				Vector3(x, 2000, z), 24, 6, BRAUN)
			_schelle(k, Vector3(x, 1955, z), Vector3.UP, STAHL)

	for d: float in [-1.0, 1.0]:
		_rohr(k, Vector3(-600, 864, d * 540),
			Vector3(600, 864, d * 540), 24, 6, EISEN)
		_rohr(k, Vector3(d * 540, 889, -600),
			Vector3(d * 540, 889, 600), 24, 6, STAHL)

		for x: float in [-540, 540]:
			_kupplung(k, Vector3(x, 866, d * 540),
				Vector3.UP, Vector3.RIGHT, LACK)
			_schelle(k, Vector3(x, 889, d * 540),
				Vector3.BACK, EISEN)

	_rostboden(k, 1106, 1106, 920, 19)

	# Winkelgeländer.
	for y: float in [1380, 1935]:
		_bogenrohr(k, PackedVector3Array([
			Vector3(-558, y, 540),
			Vector3(427, y, 540),
			Vector3(495, y, 515),
			Vector3(533, y, 463),
			Vector3(540, y, 410),
			Vector3(540, y, -558),
		]), 24, 6, OCKER)

		for q: Vector3 in [
			Vector3(-540, y, 540),
			Vector3(540, y, 540),
			Vector3(540, y, -540),
		]:
			_schelle(k, q, Vector3.UP, EISEN)

		_kupplung(k, Vector3(488, y, 510),
			Vector3.RIGHT, Vector3(1, 0, -1), LACK)
		_holm(k, Vector3(485, y, 506),
			Vector3(540, y, 540), 43, 42, BRAUN)

	_diagonale(k, Vector3(-540, 151, 540),
		Vector3(540, 813, 540), ROST)
	_diagonale(k, Vector3(540, 160, -540),
		Vector3(540, 821, 540), STAHL)

	# Seitlich aufgesetzte Leiter.
	for z: float in [-223, 223]:
		_rohr(k, Vector3(-535, 95, z),
			Vector3(-535, 1950, z), 24, 6, STAHL)
		for y: float in [162, 892, 1871]:
			_rohr(k, Vector3(-540, y, -550),
				Vector3(-540, y, 550), 24, 6, BRAUN, 8)
			_kupplung(k, Vector3(-535, y, z),
				Vector3.UP, Vector3.BACK)

	for i: int in 7:
		var y := 216.0 + i * 259.0
		_rohr(k, Vector3(-535, y, -234),
			Vector3(-535, y, 234), 18, 5,
			ROST if i == 2 else STAHL, 8)

	_b(k, Vector3(0, 1019, 541),
		Vector3(1064, 161, 15), GRUND)
	_warnband(k, Vector3(0, 1019, 533), 780, 76, 11)


# ---------------------------------------------------------------------------
# Leiter mit Rückenbügeln
# ---------------------------------------------------------------------------

static func _geruest_leiter(k: MeshKit) -> void:
	for d: float in [-1.0, 1.0]:
		var x := d * 218.0

		if d < 0:
			_bogenrohr(k, PackedVector3Array([
				Vector3(x, 0, 144),
				Vector3(x, 682, 144),
				Vector3(x + 16, 914, 131),
				Vector3(x + 7, 1119, 137),
				Vector3(x, 1298, 144),
				Vector3(x, 2400, 144),
			]), 24, 6, ROST, 10)
		else:
			_rohr(k, Vector3(x, 0, 144),
				Vector3(x, 2400, 144), 24, 6, STAHL, 10)

		_b(k, Vector3(x, 32, 144),
			Vector3(64, 64, 62), GUMMI, 5)

		for y: float in [123, 2277]:
			_rohr(k, Vector3(x, y - 45, 144),
				Vector3(x, y + 45, 144), 31, 13, LACK, 10)

	for i: int in 9:
		var y := 145.0 + i * 264.0
		var c := STAHL
		if i == 2 or i == 7:
			c = ROST
		elif i == 4:
			c = LACK

		_rohr(k, Vector3(-228, y, 139),
			Vector3(228, y, 144), 19, 5, c, 8)

		for d: float in [-1.0, 1.0]:
			_rad(k, Vector3(d * 198, y, 143),
				Vector3.RIGHT, 26, 43, EISEN, 8)

	# Vier gebogene Rückenbügel, einzeln an den Holmen angeschraubt.
	for i: int in 4:
		var y := 614.0 + i * 534.0
		_bogenrohr(k, PackedVector3Array([
			Vector3(-218, y, 152),
			Vector3(-225, y, 15),
			Vector3(-202, y, -76),
			Vector3(-138, y, -135),
			Vector3(-56, y, -159),
			Vector3(56, y, -159),
			Vector3(138, y, -135),
			Vector3(202, y, -76),
			Vector3(225, y, 15),
			Vector3(218, y, 152),
		]), 16, 5, BRAUN if i == 1 else EISEN, 8)

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(d * 218, y, 124),
				Vector3(61, 58, 66), LACK, 4)
			_schraube(k, Vector3(d * 218, y, 94),
				Vector3.FORWARD, 12)

	for x: float in [-138, 0, 138]:
		var z := -157.0 if x == 0 else -135.0
		_stab(k, Vector3(x, 594, z),
			Vector3(x, 2240, z), 10, STAHL, 6)

	_b(k, Vector3(215, 1365, 144),
		Vector3(49, 159, 58), BRAUN, 4)
	_druck(k, Vector3(215, 1365, 114),
		"9", 37, CREME)


# ---------------------------------------------------------------------------
# Wandkonsole
# ---------------------------------------------------------------------------

static func _geruest_konsole(k: MeshKit) -> void:
	_b(k, Vector3(0, 250, 393),
		Vector3(600, 500, 14), GRUND)

	for x: float in [-224, 224]:
		_b(k, Vector3(x, 248, 369),
			Vector3(103, 467, 44), EISEN, 5)

		for y: float in [54, 446]:
			_schraube(k, Vector3(x, y, 347),
				Vector3.FORWARD, 24)

		_rohr(k, Vector3(x, 421, 373),
			Vector3(x, 421, -372), 24, 6, STAHL)
		_rohr(k, Vector3(x, 68, 362),
			Vector3(x, 416, -315), 24, 6, BRAUN)

		_kupplung(k, Vector3(x, 421, -311),
			Vector3.BACK, Vector3(0, 348, -677), LACK)

		_b(k, Vector3(x, 78, 340),
			Vector3(89, 105, 75), ROST, 5)
		_b(k, Vector3(x, 420, 341),
			Vector3(96, 93, 82), BRAUN, 5)

		_naht(k, Vector3(x - 43, 120, 350),
			Vector3(x + 43, 120, 350), 8, 5)

	_rohr(k, Vector3(-276, 421, -353),
		Vector3(276, 421, -353), 24, 6, EISEN)

	for x: float in [-224, 224]:
		_schelle(k, Vector3(x, 421, -353), Vector3.RIGHT, LACK)

		# Aufgesetzter U-Bügel mit zwei Muttern.
		_bogenrohr(k, PackedVector3Array([
			Vector3(x - 33, 387, -353),
			Vector3(x - 33, 463, -353),
			Vector3(x - 21, 485, -353),
			Vector3(x + 21, 485, -353),
			Vector3(x + 33, 463, -353),
			Vector3(x + 33, 387, -353),
		]), 10, 4, STAHL, 8)

		for d: float in [-1.0, 1.0]:
			_rad(k, Vector3(x + d * 33, 394, -353),
				Vector3.UP, 15, 23, MESSING, 6)

	_b(k, Vector3(0, 421, -380),
		Vector3(336, 85, 40), BRAUN, 5)
	_warnband(k, Vector3(0, 422, -390), 303, 52, 6)

	_flicken(k, Vector3(31, 247, 386),
		209, 147, ROST)


# ---------------------------------------------------------------------------
# Schutzdach
# Einzelne gewellte Blechbahnen und darunter ein grobes Drahtnetz.
# ---------------------------------------------------------------------------

static func _geruest_dach(k: MeshKit) -> void:
	for x: float in [-1080, 1080]:
		_rohr(k, Vector3(x, 32, -638),
			Vector3(x, 32, 638), 24, 6, EISEN)

		_rohr(k, Vector3(x, 35, -617),
			Vector3(x, 323, -199), 24, 6, LACK)
		_rohr(k, Vector3(x, 35, 617),
			Vector3(x, 323, 199), 24, 6, BRAUN)

		_b(k, Vector3(x, 10, 0),
			Vector3(125, 20, 1310), EISEN, 4)

		for z: float in [-598, 598]:
			_schelle(k, Vector3(x, 38, z), Vector3.BACK, BRAUN)

		_b(k, Vector3(x, 321, 0),
			Vector3(82, 54, 1354), EISEN, 4)

	for z: float in [-642, -205, 205, 642]:
		_b(k, Vector3(0, 332, z),
			Vector3(2990, 40, 54), ROST, 4)

	# Trapezprofil jeder Blechbahn als geschlossener Querschnitt.
	for i: int in 15:
		var x := -1400.0 + i * 200.0
		var versatz := -8.0 if i == 4 else 0.0
		var poly := PackedVector2Array([
			Vector2(-100, 342),
			Vector2(-68, 342),
			Vector2(-42, 388 + versatz),
			Vector2(42, 388 + versatz),
			Vector2(68, 342),
			Vector2(100, 342),
			Vector2(100, 354),
			Vector2(75, 354),
			Vector2(49, 400 + versatz),
			Vector2(-49, 400 + versatz),
			Vector2(-75, 354),
			Vector2(-100, 354),
		])

		_profil(k, Vector3(x, 0, 0), poly, 1400,
			ROST if i == 4 or i == 11 else BRAUN)

	# Netzrahmen und einzeln verschweißte Maschen.
	for d: float in [-1.0, 1.0]:
		_stab(k, Vector3(-1457, 243, d * 625),
			Vector3(1457, 243, d * 625), 13, EISEN)
		_stab(k, Vector3(d * 1445, 243, -631),
			Vector3(d * 1445, 243, 631), 13, EISEN)

		for x: float in [-1418, -1080, 1080, 1418]:
			_stab(k, Vector3(x, 235, d * 625),
				Vector3(x, 340, d * 636), 11, STAHL, 6)

	for i: int in 24:
		var x := -1380.0 + i * 120.0
		_stab(k, Vector3(x, 242, -633),
			Vector3(x, 242, 633), 5, STAHL, 6)

	for i: int in 10:
		var z := -558.0 + i * 124.0
		_stab(k, Vector3(-1453, 247, z),
			Vector3(1453, 247, z), 5, EISEN, 6)

	_b(k, Vector3(0, 321, -663),
		Vector3(955, 89, 39), GRUND, 4)
	_warnband(k, Vector3(0, 321, -684), 889, 56, 14)


# ---------------------------------------------------------------------------
# Kabelhaken
# ---------------------------------------------------------------------------

static func _geruest_haken(k: MeshKit) -> void:
	_rohr(k, Vector3(-150, 252, 46),
		Vector3(150, 252, 46), 40, 18, EISEN, 12)

	for x: float in [-83, 83]:
		_rohr(k, Vector3(x - 28, 252, 46),
			Vector3(x + 28, 252, 46), 48, 25, LACK, 12)
		_b(k, Vector3(x, 218, 48),
			Vector3(48, 79, 63), BRAUN, 5)
		_schraube(k, Vector3(x, 217, 17),
			Vector3.FORWARD, 14)

	_b(k, Vector3(0, 202, 44),
		Vector3(212, 53, 62), GRUND, 5)

	_bogenrohr(k, PackedVector3Array([
		Vector3(0, 226, 47),
		Vector3(0, 131, 47),
		Vector3(0, 65, 36),
		Vector3(0, 28, 12),
		Vector3(0, 22, -36),
		Vector3(0, 46, -70),
		Vector3(0, 89, -78),
		Vector3(0, 126, -75),
	]), 22, 7, OCKER, 10)

	_rad(k, Vector3(0, 126, -75),
		Vector3.UP, 25, 26, GUMMI, 10)

	_b(k, Vector3(0, 252, 82),
		Vector3(91, 59, 36), BRAUN, 4)
	_naht(k, Vector3(-40, 189, 26),
		Vector3(40, 189, 26), 8, 5)


# ---------------------------------------------------------------------------
# Gitterträger
# ---------------------------------------------------------------------------

static func _strebe_gitter(k: MeshKit) -> void:
	for x: float in [-253, 253]:
		for y: float in [47, 553]:
			_rohr(k, Vector3(x, y, -1965),
				Vector3(x, y, 1965), 30, 7, BRAUN, 12)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(0, 300, d * 1952),
			Vector3(600, 600, 36), EISEN, 5)

		for x: float in [-235, 235]:
			for y: float in [65, 535]:
				_rad(k, Vector3(x, y, d * 1979),
					Vector3.BACK, 26, 42, STAHL, 6)
				_rohr(k, Vector3(x, y, d * 1887),
					Vector3(x, y, d * 1950),
					43, 22, ROST, 10)

	# Acht Felder mit versetztem Diagonalverlauf.
	for i: int in 8:
		var z0 := -1936.0 + i * 484.0
		var z1 := z0 + 484.0
		var unten := 47.0 if i % 2 == 0 else 553.0
		var oben := 600.0 - unten

		for d: float in [-1.0, 1.0]:
			var a := Vector3(d * 253, unten, z0)
			var b := Vector3(d * 253, oben, z1)
			var n := (b - a).normalized()

			if i == 3 and d < 0:
				var m := (a + b) * 0.5 + Vector3(24, -19, 8)
				_rohr(k, a - n * 9, m + n * 11, 24, 6, ROST, 8)
				_rohr(k, m - n * 11, b + n * 9, 24, 6, ROST, 8)
				_schelle(k, m, n, EISEN)
			else:
				_rohr(k, a - n * 9, b + n * 9,
					24, 6, LACK if i % 3 == 0 else STAHL, 8)

			var y := 47.0 if d < 0 else 553.0
			var x0 := -253.0 if i % 2 == 0 else 253.0
			_rohr(k, Vector3(x0, y, z0),
				Vector3(-x0, y, z1), 24, 6, EISEN, 8)

	for i: int in 9:
		var z := -1936.0 + i * 484.0

		for x: float in [-253, 253]:
			_rohr(k, Vector3(x, 31, z),
				Vector3(x, 569, z), 20, 5, BRAUN, 8)

		for y: float in [47, 553]:
			_rohr(k, Vector3(-263, y, z),
				Vector3(263, y, z), 20, 5, ROST, 8)

	# Knotenbleche und nachgeschweißte Reparatur.
	for z: float in [-968, 0, 968]:
		_b(k, Vector3(-277, 300, z),
			Vector3(23, 547, 73), GRUND)
		_naht(k, Vector3(-285, 78, z - 28),
			Vector3(-285, 522, z - 28), 6, 9)

	_b(k, Vector3(253, 300, 0),
		Vector3(31, 164, 408), BRAUN)
	_schild(k, Vector3(271, 300, 0),
		"HBS-4", 61, Vector3(0, -90, 0))


# ---------------------------------------------------------------------------
# Kreuzverband mit zwei Spannschlössern
# ---------------------------------------------------------------------------

static func _spannschloss(
	k: MeshKit, p: Vector3, achse: Vector3
) -> void:
	k.push_dir(p, achse)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 37, 0, 0),
			Vector3(16, 234, 44), EISEN, 4)
		_rad(k, Vector3(0, d * 112, 0),
			Vector3.UP, 47, 41, MESSING, 8)
		_rad(k, Vector3(0, d * 139, 0),
			Vector3.UP, 32, 26, STAHL, 6)

		for j: int in 4:
			_rohr(k, Vector3(0, d * (153 + j * 13), 0),
				Vector3(0, d * (161 + j * 13), 0),
				24, 10, DUNKEL, 8)

	k.pop()


static func _strebe_kreuz(k: MeshKit) -> void:
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var x := sx * 894.0
			var y := 1000.0 + sy * 894.0

			_b(k, Vector3(x, y, 0),
				Vector3(212, 212, 34), GRUND, 7)

			for d: float in [-1.0, 1.0]:
				_b(k, Vector3(x, y, d * 73),
					Vector3(103, 147, 131), BRAUN, 7)
				_rad(k, Vector3(x, y, d * 137),
					Vector3.BACK, 47, 26, STAHL, 8)

			for dx: float in [-73, 73]:
				_schraube(k, Vector3(x + dx, y, -17),
					Vector3.FORWARD, 14)

	for i: int in 2:
		var z := -54.0 if i == 0 else 54.0
		var a := Vector3(-894, 106 if i == 0 else 1894, z)
		var b := Vector3(894, 1894 if i == 0 else 106, z)
		var n := (b - a).normalized()
		var m := a.lerp(b, 0.36 if i == 0 else 0.64)

		_stab(k, a, m - n * 105, 18, STAHL, 10)
		_stab(k, m + n * 105, b, 18, EISEN, 10)
		_spannschloss(k, m, n)

		for p: Vector3 in [a, b]:
			_ring(k, p, Vector3.BACK, 48, 17, EISEN, 12, 6)
			_rad(k, p, Vector3.BACK, 29, 103, OCKER, 10)

	# Kreuzung mit Distanzstück zwischen beiden Verbänden.
	_b(k, Vector3(0, 1000, 0),
		Vector3(139, 139, 113), BRAUN, 8, Vector3(0, 0, 45))
	_rad(k, Vector3(0, 1000, 0),
		Vector3.BACK, 33, 169, STAHL, 8)
	_b(k, Vector3(0, 1000, -85),
		Vector3(86, 86, 14), GRUND, 3,
		Vector3(0, 0, 45))


# ---------------------------------------------------------------------------
# Teleskopstütze
# ---------------------------------------------------------------------------

static func _strebe_stuetze(k: MeshKit) -> void:
	_b(k, Vector3(0, 17, 0),
		Vector3(400, 34, 400), EISEN, 6)

	_rad(k, Vector3(0, 64, 0),
		Vector3.UP, 144, 78, GRUND, 16, 5)

	_rohr(k, Vector3(0, 82, 0), Vector3(0, 1040, 0),
		93, 13, LACK, 16)

	_rohr(k, Vector3(0, 938, 0), Vector3(0, 1567, 0),
		73, 11, STAHL, 16)

	_rohr(k, Vector3(0, 978, 0), Vector3(0, 1085, 0),
		119, 53, BRAUN, 16)
	_rohr(k, Vector3(0, 1075, 0), Vector3(0, 1103, 0),
		93, 27, GUMMI, 14)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 90 * i, 0))
		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(77, 29),
			Vector2(176, 29),
			Vector2(91, 264),
			Vector2(77, 264),
		]), 17, BRAUN)
		_naht(k, Vector3(85, 41, -7),
			Vector3(85, 239, -7), 7, 5)
		k.pop()

	# Arretierung und herausstehender Sicherungsbolzen.
	_rad(k, Vector3(0, 1023, 0),
		Vector3.RIGHT, 28, 328, EISEN, 10)
	_ring(k, Vector3(157, 994, 0),
		Vector3.BACK, 35, 8, MESSING, 10, 5)

	# Grobe Spindel mit durchgehender Schraubenlinie.
	_rad(k, Vector3(0, 1712, 0),
		Vector3.UP, 51, 434, EISEN, 14)

	var spirale := PackedVector3Array()
	for i: int in 121:
		var a := TAU * 12.0 * float(i) / 120.0
		spirale.push_back(Vector3(
			54 * cos(a), 1551 + 3.0 * i, 54 * sin(a)
		))

	k.mat(STAHL, 0.8, 0.4)
	k.tube(spirale, 8, 6, true)

	_rad(k, Vector3(0, 1547, 0),
		Vector3.UP, 101, 83, MESSING, 8, 4)

	_stab(k, Vector3(-179, 1550, 0),
		Vector3(179, 1550, 0), 16, STAHL, 8)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 153, 1550, 0),
			Vector3.RIGHT, 24, 66, GUMMI, 8)

	_rad(k, Vector3(0, 1931, 0),
		Vector3.UP, 124, 77, BRAUN, 16, 5)
	_b(k, Vector3(0, 1980, 0),
		Vector3(332, 40, 332), STAHL, 6)

	for x: float in [-149, 149]:
		for z: float in [-149, 149]:
			_schraube(k, Vector3(x, 34, z), Vector3.UP, 17)

	_b(k, Vector3(0, 471, -86),
		Vector3(127, 198, 29), GRUND, 4)
	_zettel(k, Vector3(0, 474, -102), "28",
		Vector3(0, 0, -5))


# ---------------------------------------------------------------------------
# Werkzeugbrett
# Zehn Silhouetten. Die letzten drei Plätze bleiben leer.
# Die Lochwand besteht aus einzelnen, miteinander verbundenen Lochstreifen.
# ---------------------------------------------------------------------------

static func _werkzeugbrett(k: MeshKit) -> void:
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 678, 500, 59),
			Vector3(44, 1000, 82), BRAUN, 5)
		_b(k, Vector3(0, 500 + d * 478, 59),
			Vector3(1376, 44, 82), LACK, 5)

		for y: float in [80, 920]:
			_schraube(k, Vector3(d * 678, y, 18),
				Vector3.FORWARD, 13)

	# Gelochte Trägerfläche aus schmalen Blechstreifen.
	for i: int in 23:
		var x := -638.0 + i * 58.0
		_b(k, Vector3(x, 500, 61),
			Vector3(44, 940, 12),
			ROST if i == 4 else GRUND)

	for i: int in 17:
		var y := 45.0 + i * 57.0
		_b(k, Vector3(0, y, 56),
			Vector3(1332, 43, 12), BRAUN)

	for i: int in 10:
		var x := -520.0 + (i % 5) * 260.0
		var y := 708.0 if i < 5 else 282.0

		k.push(Vector3(x, y, 49))
		_werkzeug_umriss(k, i)

		if i < 7:
			_werkzeug(k, i)

		k.pop()

	# Abgeklebte Bestandsnummer und Reparatur am rechten Rahmen.
	_zettel(k, Vector3(531, 475, 45), "17",
		Vector3(0, 0, -7))
	_flicken(k, Vector3(675, 345, 17),
		39, 191, GRUND)
	_schild(k, Vector3(0, 975, 17), "HBS-10", 35)


static func _werkzeug_umriss(k: MeshKit, i: int) -> void:
	match i:
		0, 7:
			_profil(k, Vector3.ZERO, PackedVector2Array([
				Vector2(-24, -156),
				Vector2(24, -156),
				Vector2(19, 67),
				Vector2(64, 105),
				Vector2(52, 164),
				Vector2(24, 153),
				Vector2(19, 113),
				Vector2(-19, 113),
				Vector2(-24, 153),
				Vector2(-52, 164),
				Vector2(-64, 105),
				Vector2(-19, 67),
			]), 14, SCHWARZ)
		1:
			_b(k, Vector3(0, -19, 0),
				Vector3(43, 282, 14), SCHWARZ)
			_b(k, Vector3(0, 116, 0),
				Vector3(193, 72, 14), SCHWARZ)
		2:
			for d: float in [-1.0, 1.0]:
				_b(k, Vector3(d * 24, -45, 0),
					Vector3(34, 248, 14), SCHWARZ,
					0.0, Vector3(0, 0, d * 13))
				_b(k, Vector3(d * 19, 95, 0),
					Vector3(38, 125, 14), SCHWARZ,
					0.0, Vector3(0, 0, -d * 14))
		3:
			_b(k, Vector3.ZERO, Vector3(158, 266, 14), SCHWARZ, 5)
		4:
			_rad(k, Vector3.ZERO, Vector3.BACK,
				107, 14, SCHWARZ, 16)
		5:
			_b(k, Vector3(0, -38, 0),
				Vector3(87, 190, 14), SCHWARZ)
			_b(k, Vector3(0, 99, 0),
				Vector3(29, 141, 14), SCHWARZ)
		6, 8:
			_b(k, Vector3(0, -43, 0),
				Vector3(59, 229, 14), SCHWARZ)
			_b(k, Vector3(0, 99, 0),
				Vector3(18, 139, 14), SCHWARZ)
		9:
			_ring(k, Vector3(0, 60, 0),
				Vector3.BACK, 65, 14, SCHWARZ, 12, 5)
			_b(k, Vector3(0, -65, 0),
				Vector3(32, 157, 14), SCHWARZ)

	# Zwei Haltestifte pro Platz.
	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 39, 38, -18),
			Vector3.FORWARD, 8, 56, MESSING, 6)
		_b(k, Vector3(d * 39, 45, -43),
			Vector3(15, 29, 13), EISEN)


static func _werkzeug(k: MeshKit, i: int) -> void:
	match i:
		0:
			_profil(k, Vector3(0, 0, -15), PackedVector2Array([
				Vector2(-15, -146),
				Vector2(15, -146),
				Vector2(14, 73),
				Vector2(55, 110),
				Vector2(43, 153),
				Vector2(29, 145),
				Vector2(23, 105),
				Vector2(-23, 105),
				Vector2(-29, 145),
				Vector2(-43, 153),
				Vector2(-55, 110),
				Vector2(-14, 73),
			]), 25, STAHL, Vector3.ZERO, 3)
			_ring(k, Vector3(0, -133, -22),
				Vector3.BACK, 18, 8, EISEN, 10, 5)
		1:
			_b(k, Vector3(0, -19, -20),
				Vector3(31, 271, 41), HOLZ, 5)
			_b(k, Vector3(0, 116, -27),
				Vector3(178, 59, 61), EISEN, 5)
			_b(k, Vector3(0, -101, -23),
				Vector3(39, 86, 45), BAND, 4)
			_rad(k, Vector3(82, 116, -27),
				Vector3.RIGHT, 31, 27, STAHL, 8)
		2:
			for d: float in [-1.0, 1.0]:
				_stab(k, Vector3(d * 53, -149, -24),
					Vector3(-d * 12, 58, -24), 13, ROT)
				_stab(k, Vector3(-d * 9, 49, -25),
					Vector3(d * 26, 144, -25), 14, STAHL)
			_rad(k, Vector3(0, 46, -27),
				Vector3.BACK, 30, 47, EISEN, 12)
			_rad(k, Vector3(0, 46, -51),
				Vector3.BACK, 12, 15, ALU, 8)
		3:
			_b(k, Vector3(0, 0, -34),
				Vector3(141, 249, 62), OCKER, 9)
			_b(k, Vector3(0, 51, -66),
				Vector3(113, 79, 14), BILD)
			for j: int in 3:
				_b(k, Vector3(-12, 74 - j * 19, -74),
					Vector3(67 - j * 12, 6, 8), GRUEN)
			_rad(k, Vector3(0, -54, -75),
				Vector3.FORWARD, 36, 31, SCHWARZ, 12)
			_b(k, Vector3(0, -40, -91),
				Vector3(6, 29, 8), CREME)
		4:
			_rad(k, Vector3(0, 0, -35),
				Vector3.BACK, 48, 73, EISEN, 12)
			for z: float in [-10, -70]:
				_rad(k, Vector3(0, 0, z),
					Vector3.BACK, 99, 14, GRUND, 16)
			for j: int in 3:
				_ring(k, Vector3(0, 0, -21 - j * 18),
					Vector3.BACK, 66, 19, KABELROT, 12, 5)
			_rad(k, Vector3(0, 0, -89),
				Vector3.FORWARD, 29, 43, STAHL, 10)
		5:
			_rad(k, Vector3(0, -42, -41),
				Vector3.UP, 39, 164, LACK, 12, 4)
			_rad(k, Vector3(0, 41, -41),
				Vector3.UP, 32, 47, EISEN, 10)
			_stab(k, Vector3(0, 52, -41),
				Vector3(0, 162, -41), 12, STAHL)
			_b(k, Vector3(0, -124, -38),
				Vector3(83, 33, 68), GUMMI, 4)
		6:
			_rad(k, Vector3(0, -45, -30),
				Vector3.UP, 26, 212, BRAUN, 10, 3)
			_rad(k, Vector3(0, 58, -30),
				Vector3.UP, 22, 34, PORZELLAN, 8)
			_stab(k, Vector3(0, 62, -30),
				Vector3(0, 157, -30), 8, KUPFER)
			_schlauch(k, PackedVector3Array([
				Vector3(0, -135, -30),
				Vector3(-43, -163, -33),
				Vector3(-82, -121, -43),
				Vector3(-74, 15, -32),
				Vector3(-39, 41, -26),
			]), 7, GUMMI)

	# Montagebrücke liegt hinter dem jeweiligen Werkzeug.
	_b(k, Vector3(0, 38, -11),
		Vector3(104, 26, 29), EISEN)


# ---------------------------------------------------------------------------
# Handwinde
# ---------------------------------------------------------------------------

static func _winde(k: MeshKit) -> void:
	_b(k, Vector3(0, 22, 0),
		Vector3(700, 44, 800), EISEN, 7)

	for x: float in [-244, 244]:
		_profil(k, Vector3(x, 0, 0), PackedVector2Array([
			Vector2(-332, 34),
			Vector2(339, 34),
			Vector2(307, 116),
			Vector2(165, 443),
			Vector2(86, 528),
			Vector2(-78, 528),
			Vector2(-169, 435),
			Vector2(-307, 121),
		]), 26, LACK, Vector3(0, 90, 0), 5)

		_b(k, Vector3(x, 61, 0),
			Vector3(95, 48, 681), BRAUN, 5)

		for z: float in [-292, 292]:
			_schraube(k, Vector3(x, 85, z), Vector3.UP, 21)

		_naht(k, Vector3(x, 77, -241),
			Vector3(x, 77, 241), 11, 11)

	# Trommel, Achse und Seilwicklung.
	_rad(k, Vector3(0, 335, 0),
		Vector3.RIGHT, 47, 586, STAHL, 14)
	_rohr(k, Vector3(-207, 335, 0),
		Vector3(207, 335, 0), 123, 21, BRAUN, 18)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 205, 335, 0),
			Vector3.RIGHT, 226, 29, GRUND, 20, 5)
		_rad(k, Vector3(d * 266, 335, 0),
			Vector3.RIGHT, 82, 49, EISEN, 12)

	for j: int in 2:
		for i: int in 12:
			_ring(k, Vector3(-172 + i * 31, 335, 0),
				Vector3.RIGHT, 135 + j * 29, 17,
				STAHL if j == 0 else EISEN, 14, 5)

	# Seitliches Zahnrad.
	k.push(Vector3(-286, 335, 0), Vector3(0, 90, 0))
	k.mat(STAHL, 0.8, 0.4)
	k.extrude(MeshKit.gear_outline(159, 137, 16), 27, 0.0)
	k.pop()

	# Kurbel und Holzgriff.
	_b(k, Vector3(289, 411, -58),
		Vector3(29, 229, 39), OCKER, 4,
		Vector3(-36, 0, 0))
	_rad(k, Vector3(312, 500, -123),
		Vector3.RIGHT, 28, 76, HOLZ, 10)

	# Seilführung.
	for x: float in [-119, 119]:
		_b(k, Vector3(x, 113, -297),
			Vector3(37, 165, 94), BRAUN, 5)

	_rad(k, Vector3(0, 158, -305),
		Vector3.RIGHT, 37, 287, STEEL_COLOR(), 12)

	_schlauch(k, PackedVector3Array([
		Vector3(34, 212, -116),
		Vector3(33, 189, -194),
		Vector3(17, 191, -306),
		Vector3(0, 161, -365),
		Vector3(-27, 95, -372),
	]), 14, KABEL)

	_ring(k, Vector3(-27, 76, -363),
		Vector3.BACK, 39, 12, STAHL, 12, 5)

	_b(k, Vector3(0, 63, 225),
		Vector3(372, 52, 191), GRUND, 5)
	_schild(k, Vector3(0, 63, 129), "HBS-8", 34)

	# Schutzbügel über dem Zahnrad.
	_bogenrohr(k, PackedVector3Array([
		Vector3(-261, 375, -144),
		Vector3(-268, 519, -116),
		Vector3(-268, 583, -45),
		Vector3(-268, 583, 52),
		Vector3(-264, 511, 128),
		Vector3(-252, 361, 154),
	]), 17, 5, OCKER, 8)


static func STEEL_COLOR() -> Color:
	return STAHL


# ---------------------------------------------------------------------------
# Schraubstock
# ---------------------------------------------------------------------------

static func _schraubstock(k: MeshKit) -> void:
	# Wandseitige Klemmplatte.
	_b(k, Vector3(0, 104, 190),
		Vector3(400, 208, 20), EISEN, 4)
	_b(k, Vector3(0, 48, 28),
		Vector3(338, 42, 336), BRAUN, 6)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 139, 22, 81),
			Vector3(46, 44, 218), STAHL, 4)
		_schraube(k, Vector3(d * 164, 164, 180),
			Vector3.FORWARD, 17)

		_profil(k, Vector3(d * 123, 0, 0), PackedVector2Array([
			Vector2(-184, 55),
			Vector2(95, 55),
			Vector2(-164, 182),
			Vector2(-184, 182),
		]), 18, GRUND, Vector3(0, 90, 0))

	_rad(k, Vector3(0, 94, 31),
		Vector3.UP, 133, 71, EISEN, 16, 5)
	_rad(k, Vector3(0, 132, 31),
		Vector3.UP, 119, 32, LACK, 16)

	_b(k, Vector3(0, 187, 14),
		Vector3(181, 122, 275), ROST, 13)

	# Feste und bewegliche Backe mit getrennten Wechselplatten.
	for d: float in [-1.0, 1.0]:
		var z := 20.0 + d * 79.0
		_b(k, Vector3(0, 262, z),
			Vector3(196, 146, 78), LACK, 9)
		_b(k, Vector3(0, 317, z),
			Vector3(265, 66, 90), EISEN, 5)
		_b(k, Vector3(0, 322, z - d * 44),
			Vector3(251, 54, 14), STAHL)

		for i: int in 8:
			_b(k, Vector3(-105 + i * 30, 322, z - d * 49),
				Vector3(8, 48, 8), DUNKEL, 0.0,
				Vector3(0, 0, 13))

	_rad(k, Vector3(0, 194, -126),
		Vector3.FORWARD, 45, 74, EISEN, 12, 4)
	_rad(k, Vector3(0, 194, -161),
		Vector3.FORWARD, 30, 43, MESSING, 10)

	_stab(k, Vector3(-142, 165, -176),
		Vector3(142, 223, -176), 11, STAHL)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 142, 194 + d * 29, -176),
			Vector3(1, 0.2, 0), 24, 29, EISEN, 10)

	_flicken(k, Vector3(-92, 181, 20),
		119, 66, BRAUN, Vector3(0, 90, 0))


# ---------------------------------------------------------------------------
# Kabeltrommel auf Wandhalter
# ---------------------------------------------------------------------------

static func _kabeltrommel(k: MeshKit) -> void:
	_b(k, Vector3(0, 400, 237),
		Vector3(591, 779, 26), GRUND, 6)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 241, 400, 209),
			Vector3(61, 785, 66), BRAUN, 5)

		for y: float in [72, 703]:
			_schraube(k, Vector3(d * 241, y, 177),
				Vector3.FORWARD, 19)

		_holm(k, Vector3(d * 249, 62, 207),
			Vector3(0, 400, 131), 53, 55, EISEN, 4)

	_rad(k, Vector3(0, 400, 42),
		Vector3.BACK, 63, 384, STAHL, 16)

	_rohr(k, Vector3(0, 400, -116),
		Vector3(0, 400, 130), 168, 22, BRAUN, 22)

	for d: float in [-1.0, 1.0]:
		var z := 7.0 + d * 137.0
		_rohr(k, Vector3(0, 400, z - 14),
			Vector3(0, 400, z + 14),
			400, 48, LACK if d < 0 else ROST, 28)

		_rad(k, Vector3(0, 400, z),
			Vector3.BACK, 103, 49, EISEN, 14)

		for i: int in 8:
			k.push(Vector3(0, 400, z), Vector3(0, 0, i * 45))
			_b(k, Vector3(0, 227.5, 0),
				Vector3(62, 265, 16), GRUND, 3)
			_schraube(k, Vector3(0, 373, -14),
				Vector3.FORWARD, 13)
			k.pop()

	# Drei Lagen mit einzeln schneidbaren Kabelschlaufen.
	for j: int in 3:
		for i: int in 6:
			var c := SCHLAUCH if j < 2 else KABEL
			_ring(k, Vector3(0, 400, -99 + i * 42),
				Vector3.BACK, 184 + j * 50, 26, c, 18, 6)

	_rad(k, Vector3(0, 400, -161),
		Vector3.FORWARD, 61, 59, MESSING, 12)
	_b(k, Vector3(92, 433, -187),
		Vector3(225, 42, 27), LACK, 4,
		Vector3(0, 0, 20))
	_rad(k, Vector3(191, 468, -214),
		Vector3.FORWARD, 29, 72, GUMMI, 10)

	# Ausgefranstes Ende mit nachträglicher Bandage.
	_schlauch(k, PackedVector3Array([
		Vector3(-202, 197, -53),
		Vector3(-266, 144, -74),
		Vector3(-316, 122, -114),
		Vector3(-291, 75, -157),
		Vector3(-196, 53, -171),
	]), 21)

	_rad(k, Vector3(-207, 55, -170),
		Vector3.RIGHT, 28, 89, BAND, 8)
	_rad(k, Vector3(-157, 55, -170),
		Vector3.RIGHT, 32, 62, EISEN, 10)
	_rohr(k, Vector3(-139, 55, -170),
		Vector3(-95, 55, -170), 28, 10, MESSING, 10)

	_b(k, Vector3(0, 400, -158),
		Vector3(189, 71, 22), BRAUN, 4)
	k.push(Vector3(0, 397, -175), Vector3.ZERO, Vector3(1, 1, 2))
	_schild(k, Vector3.ZERO, "TKM", 36)
	k.pop()


# ---------------------------------------------------------------------------
# Schlauchhalter
# ---------------------------------------------------------------------------

static func _schlauchhalter(k: MeshKit) -> void:
	_b(k, Vector3(0, 321, 143),
		Vector3(400, 558, 14), BRAUN, 5)

	for x: float in [-143, 143]:
		for y: float in [92, 549]:
			_schraube(k, Vector3(x, y, 135),
				Vector3.FORWARD, 16)

		_b(k, Vector3(x, 441, 113),
			Vector3(54, 151, 67), GRUND, 5)

		_bogenrohr(k, PackedVector3Array([
			Vector3(x, 459, 127),
			Vector3(x, 458, 12),
			Vector3(x, 443, -81),
			Vector3(x, 464, -116),
			Vector3(x, 532, -121),
		]), 19, 6, STAHL, 8)

		_rad(k, Vector3(x, 522, -121),
			Vector3.UP, 24, 37, GUMMI, 8)

	_stab(k, Vector3(-161, 452, -46),
		Vector3(161, 452, -46), 23, EISEN, 10)

	# Vier unterschiedlich durchhängende Schlaufen.
	for i: int in 4:
		var z := 63.0 - i * 38.0
		var y := 240.0 + i * 3.0
		var r := 132.0 + i * 4.0

		var p := PackedVector3Array([
			Vector3(-97, 459, z),
			Vector3(-r, 425, z),
			Vector3(-r - 12, 319, z),
			Vector3(-r - 4, 145, z),
			Vector3(-99, 67, z),
			Vector3(-25, 39 + i * 4, z),
			Vector3(72, 57, z),
			Vector3(r, 124, z),
			Vector3(r + 7, y, z),
			Vector3(r, 383, z),
			Vector3(105, 455, z),
			Vector3(26, 478, z),
			Vector3(-97, 459, z),
		])

		_bogenrohr(k, MeshKit.smooth_points(p, 2),
			18, 6, SCHLAUCH if i != 2 else GUMMI, 8)

	_b(k, Vector3(-142, 305, 8),
		Vector3(57, 34, 159), BAND, 3)

	# Auslauf mit Messingkupplung.
	_schlauch(k, PackedVector3Array([
		Vector3(114, 432, -53),
		Vector3(157, 355, -87),
		Vector3(140, 191, -106),
		Vector3(112, 77, -107),
	]), 17)
	_rad(k, Vector3(112, 53, -107),
		Vector3.UP, 28, 75, MESSING, 10)
	_rohr(k, Vector3(112, 0, -107),
		Vector3(112, 29, -107), 25, 8, EISEN, 10)

	_flicken(k, Vector3(13, 534, 136), 142, 79, ROST)


# ---------------------------------------------------------------------------
# Lampen
# Glas und Leuchtflächen sind getrennte Körper.
# Der Leuchtstoff sitzt an einer Fassung oder unmittelbar auf dem Glas.
# ---------------------------------------------------------------------------

## Dünnwandiger, oben geschlossener Glasdom.
## Die Öffnung liegt am Fuß des lokalen +Y-Profils.
static func _glasdom(
	k: MeshKit, p: Vector3, r: float, h: float,
	c := GLAS, wand := 3.5, n := 12
) -> void:
	var profil := PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, h * 0.63),
		Vector2(r * 0.92, h * 0.82),
		Vector2(r * 0.68, h * 0.95),
		Vector2(r * 0.38, h),
		Vector2(0, h),
		Vector2(0, h - wand),
		Vector2(r * 0.36, h - wand),
		Vector2(r * 0.65, h * 0.95 - wand),
		Vector2(r * 0.92 - wand, h * 0.82),
		Vector2(r - wand, h * 0.63),
		Vector2(r - wand, 0),
		Vector2(r, 0),
	])

	_stoff(k, c)
	k.push(p)
	k.lathe(profil, n, 42.0)
	k.pop()


static func _lichtkugel(
	k: MeshKit, p: Vector3, r: Vector3,
	n := 10, m := 6
) -> void:
	k.mat(LICHT, 0.04, 0.25, 1.2)
	k.push(p)
	k.ellipsoid(r, n, m)
	k.pop()


static func _lampenkabel(
	k: MeshKit, p: PackedVector3Array, r := 5.0
) -> void:
	_schlauch(k, p, r, GUMMI, 2, 6)


static func _korb(
	k: MeshKit, y0: float, y1: float,
	r: float, zahl: int, draht := 4.0
) -> void:
	for y: float in [y0, y1]:
		_ring(k, Vector3(0, y, 0), Vector3.UP,
			r, draht, EISEN, 12, 5)

	for i: int in zahl:
		var a := TAU * float(i) / float(zahl)
		var x := r * cos(a)
		var z := r * sin(a)
		_stab(k, Vector3(x, y0 - 3, z),
			Vector3(x, y1 + 3, z), draht, STAHL, 6)


# ---------------------------------------------------------------------------
# Klemmlampe
# ---------------------------------------------------------------------------

static func _lampe_klemm(k: MeshKit) -> void:
	# Geöffnete Federklemme.
	_b(k, Vector3(0, 13, 33),
		Vector3(220, 26, 162), BRAUN, 5)
	_b(k, Vector3(0, 57, 92),
		Vector3(135, 95, 38), EISEN, 5)
	_b(k, Vector3(0, 96, 33),
		Vector3(173, 21, 159), LACK, 4)

	_rad(k, Vector3(0, 54, -12),
		Vector3.UP, 14, 77, STAHL, 8)
	_rad(k, Vector3(0, 34, -12),
		Vector3.UP, 32, 17, GUMMI, 10)

	# Schwanenhals mit separaten Biegeringen.
	_schlauch(k, PackedVector3Array([
		Vector3(0, 86, 66),
		Vector3(0, 153, 103),
		Vector3(0, 228, 87),
		Vector3(0, 260, 49),
		Vector3(0, 247, -2),
	]), 13, EISEN, 3, 8)

	for i: int in 5:
		_rad(k, Vector3(0, 115 + i * 17, 87 + i * 3),
			Vector3(0, 1, 0.2), 17, 9, STAHL, 8)

	# Schirm nach vorn.
	k.push(Vector3(0, 209, 46), Vector3(-90, 0, 0))
	_rad(k, Vector3(0, 18, 0),
		Vector3.UP, 39, 66, BRAUN, 12)

	k.mat(LACK, 0.1, 0.72)
	k.lathe(PackedVector2Array([
		Vector2(37, 34),
		Vector2(54, 54),
		Vector2(83, 117),
		Vector2(87, 145),
		Vector2(78, 145),
		Vector2(74, 119),
		Vector2(46, 58),
		Vector2(29, 36),
		Vector2(37, 34),
	]), 16)

	_rad(k, Vector3(0, 57, 0),
		Vector3.UP, 28, 39, PORZELLAN, 10)
	_glasdom(k, Vector3(0, 64, 0), 30, 75, GLASHELL, 3, 10)
	_lichtkugel(k, Vector3(0, 132, 0), Vector3(27, 18, 27))

	_ring(k, Vector3(0, 145, 0), Vector3.UP,
		86, 5, EISEN, 16, 5)

	for i: int in 4:
		var a := i * PI * 0.5
		_stab(k, Vector3(84 * cos(a), 144, 84 * sin(a)),
			Vector3(15 * cos(a), 171, 15 * sin(a)),
			3, STAHL, 6)
	_ring(k, Vector3(0, 171, 0), Vector3.UP,
		15, 5, STAHL, 8, 4)
	k.pop()

	_lampenkabel(k, PackedVector3Array([
		Vector3(-26, 214, 59),
		Vector3(-48, 192, 106),
		Vector3(-52, 140, 124),
		Vector3(-42, 81, 103),
		Vector3(-30, 31, 72),
	]), 5)

	_b(k, Vector3(-42, 150, 111),
		Vector3(34, 14, 32), BAND, 2)


# ---------------------------------------------------------------------------
# Handlampe mit Schutzkäfig
# ---------------------------------------------------------------------------

static func _lampe_kaefig(k: MeshKit) -> void:
	_rad(k, Vector3(0, 19, 0),
		Vector3.UP, 90, 38, GUMMI, 16, 4)
	_rad(k, Vector3(0, 48, 0),
		Vector3.UP, 69, 33, LACK, 12, 3)
	_rad(k, Vector3(0, 66, 0),
		Vector3.UP, 45, 29, PORZELLAN, 12)

	_glasdom(k, Vector3(0, 65, 0), 53, 151, GLASHELL, 4, 12)
	_rohr(k, Vector3(0, 72, 0), Vector3(0, 177, 0),
		55, 5, LICHT, 12)

	_korb(k, 49, 221, 68, 8, 4)
	_ring(k, Vector3(0, 136, 0),
		Vector3.UP, 68, 4, STAHL, 12, 5)

	_rad(k, Vector3(0, 226, 0),
		Vector3.UP, 73, 20, BRAUN, 14)
	_rad(k, Vector3(0, 243, 0),
		Vector3.UP, 29, 24, EISEN, 10)

	# Offener Haken.
	k.mat(MESSING, 0.8, 0.4)
	k.tube(PackedVector3Array([
		Vector3(0, 242, 0),
		Vector3(0, 266, 0),
		Vector3(-19, 279, 0),
		Vector3(-22, 297, 0),
		Vector3(-12, 310, 0),
		Vector3(8, 313, 0),
		Vector3(21, 303, 0),
		Vector3(22, 286, 0),
	]), 7, 7, true)

	_lampenkabel(k, PackedVector3Array([
		Vector3(44, 45, 0),
		Vector3(69, 56, 24),
		Vector3(79, 79, 19),
		Vector3(68, 117, 5),
	]), 5)


# ---------------------------------------------------------------------------
# Flache Gitterleuchte
# ---------------------------------------------------------------------------

static func _lampe_gitter(k: MeshKit) -> void:
	_b(k, Vector3(0, 165, 0),
		Vector3(300, 30, 140), BRAUN, 5)
	_b(k, Vector3(0, 141, 0),
		Vector3(272, 27, 122), EISEN, 4)

	# Glasschale aus fünf dünnen geschlossenen Scheiben.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 115, 89, 0),
			Vector3(4, 87, 91), GLAS)
		_b(k, Vector3(0, 89, d * 44),
			Vector3(232, 87, 4), GLASHELL)

	_b(k, Vector3(0, 47, 0),
		Vector3(232, 4, 91), GLASHELL)

	# Lichtfläche auf der Unterseite.
	_b(k, Vector3(0, 45, 0),
		Vector3(212, 5, 73), LICHT)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 123, 91, 0),
			Vector3(21, 104, 103), LACK, 3)
		_stab(k, Vector3(-137, 13, d * 55),
			Vector3(137, 13, d * 55), 5, EISEN, 6)

	for i: int in 7:
		var x := -123.0 + i * 41.0
		k.mat(STAHL, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(x, 141, -54),
			Vector3(x, 33, -55),
			Vector3(x, 4, -39),
			Vector3(x, 4, 39),
			Vector3(x, 33, 55),
			Vector3(x, 141, 54),
		]), 4, 6, true)

	_lampenkabel(k, PackedVector3Array([
		Vector3(-115, 152, 30),
		Vector3(-139, 130, 23),
		Vector3(-139, 87, -7),
		Vector3(-123, 74, -25),
	]), 5)

	_b(k, Vector3(0, 147, -61),
		Vector3(83, 19, 15), GRUND)


# ---------------------------------------------------------------------------
# Magnetische Arbeitsleuchte
# ---------------------------------------------------------------------------

static func _lampe_magnet(k: MeshKit) -> void:
	_rad(k, Vector3(0, 12, 0),
		Vector3.UP, 100, 24, EISEN, 20, 4)
	_rohr(k, Vector3(0, 14, 0), Vector3(0, 36, 0),
		91, 27, GUMMI, 16)
	_rad(k, Vector3(0, 34, 0),
		Vector3.UP, 72, 24, LACK, 16)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 68, 62, 0),
			Vector3(16, 75, 33), BRAUN, 3)
		_rad(k, Vector3(d * 67, 76, 0),
			Vector3.RIGHT, 17, 32, STAHL, 8)

	_rad(k, Vector3(0, 75, 3),
		Vector3.BACK, 45, 92, GRUND, 14, 3)
	_stab(k, Vector3(-70, 76, 0),
		Vector3(70, 76, 0), 10, EISEN)

	_rohr(k, Vector3(0, 75, -34),
		Vector3(0, 75, -72), 43, 12, MESSING, 12)

	_rad(k, Vector3(0, 75, -63),
		Vector3.FORWARD, 34, 4, GLAS, 14)
	_rad(k, Vector3(0, 75, -66),
		Vector3.FORWARD, 29, 6, LICHT, 14)

	for y: float in [59, 75, 91]:
		_stab(k, Vector3(-35, y, -73),
			Vector3(35, y, -73), 3, STAHL, 6)

	_lampenkabel(k, PackedVector3Array([
		Vector3(0, 75, 41),
		Vector3(20, 81, 70),
		Vector3(40, 52, 80),
		Vector3(43, 27, 52),
	]), 5)


# ---------------------------------------------------------------------------
# Rundumleuchte
# ---------------------------------------------------------------------------

static func _lampe_rundum(k: MeshKit) -> void:
	_rad(k, Vector3(0, 20, 0),
		Vector3.UP, 140, 40, EISEN, 20, 5)
	_rad(k, Vector3(0, 53, 0),
		Vector3.UP, 125, 42, BRAUN, 18, 4)

	_rohr(k, Vector3(0, 64, 0), Vector3(0, 93, 0),
		131, 22, SCHWARZ, 20)

	_glasdom(k, Vector3(0, 75, 0), 112, 211, LINSE, 4, 16)

	# Drehspiegel und Lampenhalter innerhalb der Haube.
	_rad(k, Vector3(0, 105, 0),
		Vector3.UP, 72, 70, DUNKEL, 12)
	_stab(k, Vector3(0, 123, 0),
		Vector3(0, 216, 0), 13, MESSING)
	_b(k, Vector3(21, 189, 12),
		Vector3(103, 87, 9), ALU, 2, Vector3(0, -26, 13))
	_lichtkugel(k, Vector3(0, 196, -11),
		Vector3(27, 46, 27), 10, 6)

	# Leuchtende Fresnelbänder an der Außenhaut.
	for i: int in 4:
		var y := 103.0 + i * 29.0
		_rohr(k, Vector3(0, y, 0), Vector3(0, y + 12, 0),
			116, 8, LICHT, 16)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90 + 45, 0))
		k.mat(STAHL, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(120, 71, 0),
			Vector3(121, 203, 0),
			Vector3(104, 252, 0),
			Vector3(55, 286, 0),
			Vector3(0, 294, 0),
		]), 6, 6, true)
		k.pop()

	_rad(k, Vector3(0, 291, 0),
		Vector3.UP, 34, 18, EISEN, 10)
	_ring(k, Vector3(0, 207, 0),
		Vector3.UP, 119, 5, EISEN, 16, 5)

	_lampenkabel(k, PackedVector3Array([
		Vector3(73, 50, 42),
		Vector3(105, 60, 53),
		Vector3(117, 36, 52),
		Vector3(97, 19, 44),
	]), 6)


# ---------------------------------------------------------------------------
# Lichterkette
# Sechs eigenständige Fassungen an einem durchgehenden Kabel.
# ---------------------------------------------------------------------------

static func _lampe_kette(k: MeshKit) -> void:
	# Separate Kabelstücke greifen in die Abzweigmuffen.
	for i: int in 7:
		var x0 := -745.0 if i == 0 else -625.0 + (i - 1) * 250.0
		var x1 := 745.0 if i == 6 else -625.0 + i * 250.0
		var y0 := 87.0 if i == 0 else 77.0
		var y1 := 87.0 if i == 6 else 77.0

		k.mat(GUMMI, 0.03, 0.8)
		k.tube(PackedVector3Array([
			Vector3(x0, y0, 0),
			Vector3(lerpf(x0, x1, 0.5), 66, 0),
			Vector3(x1, y1, 0),
		]), 5, 6, true)

	for i: int in 6:
		var x := -625.0 + i * 250.0
		var c := ROST if i == 2 else BRAUN

		_rad(k, Vector3(x, 76, 0),
			Vector3.RIGHT, 12, 41, GUMMI, 8)
		_rad(k, Vector3(x, 61, 0),
			Vector3.UP, 19, 29, c, 8)

		k.push(Vector3(x, 52, 0), Vector3(180, 0, 0))
		_glasdom(k, Vector3.ZERO, 20, 46, GLASHELL, 3, 8)
		k.pop()

		_rad(k, Vector3(x, 21, 0),
			Vector3.UP, 21, 20, LICHT, 8)

		# Schutzbügel als zwei getrennte Drähte.
		for d: float in [-1.0, 1.0]:
			k.mat(EISEN, 0.8, 0.4)
			k.tube(PackedVector3Array([
				Vector3(x + d * 14, 59, 0),
				Vector3(x + d * 26, 38, 0),
				Vector3(x + d * 19, 10, 0),
				Vector3(x, 3, 0),
			]), 3, 5, true)

		_ring(k, Vector3(x, 84, 0),
			Vector3.BACK, 12, 4, MESSING, 8, 4)

	for d: float in [-1.0, 1.0]:
		_rad(k, Vector3(d * 724, 86, 0),
			Vector3.RIGHT, 14, 52, BRAUN, 8)

		k.mat(STAHL, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(d * 720, 87, 0),
			Vector3(d * 720, 81, d * 29),
			Vector3(d * 698, 74, d * 45),
			Vector3(d * 682, 65, d * 31),
			Vector3(d * 685, 64, d * 14),
		]), 5, 6, true)


# ---------------------------------------------------------------------------
# Tragbarer Arbeitsstrahler
# ---------------------------------------------------------------------------

static func _lampe_strahler(k: MeshKit) -> void:
	# Drei gespreizte Beine mit breiten Gummifüßen.
	var beine: Array[Vector3] = [
		Vector3(-177, 12, -112),
		Vector3(177, 12, -112),
		Vector3(0, 12, 126),
	]

	for i: int in beine.size():
		var p := beine[i]
		_b(k, p, Vector3(46, 24, 48), GUMMI, 4)
		_stab(k, p, Vector3(0, 142, 8),
			12, STAHL if i != 1 else ROST)

	_rad(k, Vector3(0, 131, 8),
		Vector3.UP, 31, 55, EISEN, 10)

	_b(k, Vector3(0, 155, 6),
		Vector3(343, 27, 38), BRAUN, 4)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 158, 211, 6),
			Vector3(23, 133, 38), LACK, 4)
		_rad(k, Vector3(d * 164, 243, 6),
			Vector3.RIGHT, 26, 55, STAHL, 10)

	# Rückwand und einzelne Seiten des Reflektors.
	_b(k, Vector3(0, 247, 65),
		Vector3(283, 179, 14), EISEN, 5)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 139, 246, 5),
			Vector3(13, 178, 137), GRUND, 3)
		_b(k, Vector3(0, 246 + d * 85, 5),
			Vector3(280, 13, 131), LACK, 3)

	_rahmen(k, Vector3(0, 246, -59),
		Vector2(304, 195), Vector2(260, 148),
		22, BRAUN, Vector3.ZERO, 12, 2)

	_b(k, Vector3(0, 246, -62),
		Vector3(270, 156, 4), GLASHELL)
	_b(k, Vector3(0, 246, -65),
		Vector3(249, 136, 5), LICHT)

	for i: int in 6:
		var x := -115.0 + i * 46.0
		_stab(k, Vector3(x, 159, -76),
			Vector3(x, 336, -76), 4, STAHL, 6)

	for y: float in [175, 247, 318]:
		_stab(k, Vector3(-145, y, -74),
			Vector3(145, y, -74), 4, EISEN, 6)

	# Gebogener Tragegriff.
	k.mat(GUMMI, 0.05, 0.78)
	k.tube(PackedVector3Array([
		Vector3(-72, 313, 57),
		Vector3(-65, 343, 57),
		Vector3(65, 343, 57),
		Vector3(72, 313, 57),
	]), 7, 8, true)

	_lampenkabel(k, PackedVector3Array([
		Vector3(91, 224, 63),
		Vector3(117, 190, 90),
		Vector3(74, 128, 108),
		Vector3(13, 45, 118),
		Vector3(0, 19, 124),
	]), 6)


# ---------------------------------------------------------------------------
# Beschädigte Käfiglampe
# Leere Fassung, verbogene Schutzdrähte und abgerissenes Kabel.
# ---------------------------------------------------------------------------

static func _lampe_kaputt(k: MeshKit) -> void:
	_rad(k, Vector3(0, 21, 0),
		Vector3.UP, 100, 42, EISEN, 16, 4)
	_rad(k, Vector3(0, 47, 0),
		Vector3.UP, 82, 32, ROST, 14)

	_rohr(k, Vector3(0, 49, 0), Vector3(0, 108, 0),
		43, 13, PORZELLAN, 12)
	_rohr(k, Vector3(0, 79, 0), Vector3(0, 114, 0),
		33, 7, MESSING, 12)
	_rad(k, Vector3(0, 62, 0),
		Vector3.UP, 29, 12, SCHWARZ, 10)
	_rad(k, Vector3(0, 72, 0),
		Vector3.UP, 9, 14, KUPFER, 8)

	_ring(k, Vector3(0, 54, 0),
		Vector3.UP, 76, 6, EISEN, 14, 5)

	for i: int in 7:
		var a := TAU * float(i) / 8.0
		var x := 76.0 * cos(a)
		var z := 76.0 * sin(a)
		var h := 246.0
		var knick := Vector3.ZERO

		if i == 1:
			h = 159.0
			knick = Vector3(14, 0, -23)
		elif i == 3:
			h = 209.0
			knick = Vector3(22, 0, 11)
		elif i == 5:
			h = 189.0
			knick = Vector3(-12, 0, 20)

		k.mat(EISEN, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(x, 48, z),
			Vector3(x, 106, z),
			Vector3(x, h * 0.76, z) + knick,
			Vector3(x * 0.81, h, z * 0.81) + knick,
		]), 5, 6, true)

	# Verbliebene obere Käfighälfte.
	var bogen := PackedVector3Array()
	for i: int in 10:
		var a := -0.07 + float(i) * 0.44
		bogen.push_back(Vector3(62 * cos(a),
			244 + sin(i * 1.7) * 4, 62 * sin(a)))

	k.mat(ROST, 0.1, 0.72)
	k.tube(bogen, 6, 6, true)

	# Verbogener Haken am verbliebenen Draht.
	k.mat(STAHL, 0.8, 0.4)
	k.tube(PackedVector3Array([
		Vector3(62, 238, 0),
		Vector3(57, 265, 0),
		Vector3(37, 289, 2),
		Vector3(18, 294, 5),
		Vector3(8, 280, 4),
	]), 6, 6, true)

	# Das Kabel hängt außen an einer abgerissenen Zugentlastung.
	_rad(k, Vector3(-58, 43, 0),
		Vector3.LEFT, 21, 49, GUMMI, 8)

	_lampenkabel(k, PackedVector3Array([
		Vector3(-66, 43, 0),
		Vector3(-87, 70, 3),
		Vector3(-78, 123, 16),
		Vector3(-83, 162, 29),
		Vector3(-68, 201, 40),
		Vector3(-53, 178, 47),
		Vector3(-47, 117, 44),
	]), 7)

	for d: float in [-1.0, 1.0]:
		_stab(k, Vector3(-47, 124, 44),
			Vector3(-47 + d * 7, 92, 44 + d * 5),
			3, KUPFER, 6)

	_b(k, Vector3(-82, 112, 12),
		Vector3(19, 18, 23), BAND, 2)

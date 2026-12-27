extends RefCounted

## Kleine Arbeitsboote der Werft, Außenmodelle.
## Ursprung Mitte Rumpfunterkante, Bug -Z, Heck +Z.
## Maße intern in Millimetern. Außenhaut 10 mm, Fensterglas 4 mm.
## Alle Einbauten werden unmittelbar in diesem Baukasten erzeugt.
## Die Außenmaße beziehen sich auf das Boot einschließlich Anbauten.
## Statisch ausgearbeitet, ohne ausgeführten Modellcheck.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b88136")
const ROT := Color("a53e30")
const GELB := Color("e0b324")
const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const NAHT := Color("777b78")
const GUMMI := Color("252a2c")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")
const CREME := Color("ded6b9")
const BAND := Color("bd9653")
const GLAS := Color("34535d")
const GLASHELL := Color("486973")
const GLASDUNKEL := Color("263f49")
const BLAU := Color("42677d")
const LICHT := Color("ffd98a")
const SIGNAL := Color("ff9c36")
const GRUEN := Color("69dab0")
const SEIL := Color("777875")
const HOLZ := Color("986b43")
const DUESE := Color("20292e")

const HAUT := [
	Color("a9562b"),
	Color("b8652f"),
	Color("8f4a2a"),
	Color("8c5a38"),
	Color("c27b3a"),
	Color("7d4a30"),
	Color("a65a32"),
	Color("ba6230"),
	Color("9c522c"),
	Color("aa6738"),
	Color("87442b"),
	Color("b76d36"),
]

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_boot_packesel",
		"ut_boot_karren",
		"ut_boot_flickkahn",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_boot_packesel":
			_packesel(k)
		"ut_boot_karren":
			_karren(k)
		"ut_boot_flickkahn":
			_flickkahn(k)
		_:
			push_error("Unbekanntes Arbeitsboot: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundkörper, Werkstoffe und Beschriftung
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in HAUT or c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER, SEIL]:
		k.mat(c, 0.8, 0.4)
	elif c in [GLAS, GLASHELL, GLASDUNKEL]:
		k.mat(c, 0.24, 0.15)
	elif c in [GUMMI, SCHWARZ, DUESE]:
		k.mat(c, 0.04, 0.81)
	elif c == LICHT:
		k.mat(c, 0.05, 0.24, 1.2)
	elif c == SIGNAL:
		k.mat(c, 0.04, 0.26, 1.05)
	elif c == GRUEN:
		k.mat(c, 0.03, 0.23, 0.75)
	else:
		k.mat(c, 0.06, 0.76)


static func _lack(i: int) -> Color:
	return HAUT[posmod(i, HAUT.size())]


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase := 0.0,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n := 12,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color,
	n := 8
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length(), c, n)


static func _steg(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	w: float,
	t: float,
	c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_stoff(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(Vector3(w, d.length(), t))
	k.pop()


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	draht: float,
	c: Color,
	n := 16,
	m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _huelse(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	ra: float,
	ri: float,
	h: float,
	c: Color,
	n := 16
) -> void:
	var t := h * 0.5
	var profil := PackedVector2Array([
		Vector2(ra, -t),
		Vector2(ra, t),
		Vector2(ri, t),
		Vector2(ri, -t),
		Vector2(ra, -t),
	])
	_stoff(k, c)
	k.push_dir(p, achse)
	k.lathe(profil, n, 35.0)
	k.pop()


static func _rohr(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color,
	n := 12
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_huelse(k, (a + b) * 0.5, d, r, r - 5, d.length(), c, n)


static func _leitung(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 7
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


static func _bolzen(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r := 14.0,
	c := STAHL
) -> void:
	var d := normal.normalized()
	_rad(k, p + d * 1.0, d, r * 1.35, 8, EISEN, 10)
	_rad(k, p + d * 8.0, d, r, 15, c, 6, 1.0)


static func _naht(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r := 7.0
) -> void:
	_stab(k, a, b, r, NAHT, 6)


## Ein konvexes Blech mit eigener Vorderseite, Rückseite und Rand.
## Die Außenrichtung bestimmt die Lage der Innenfläche.
static func _blech(
	k: MeshKit,
	punkte: PackedVector3Array,
	aussen: Vector3,
	dicke: float,
	c: Color
) -> void:
	if punkte.size() < 3:
		return

	var n := aussen.normalized()
	var p := punkte.duplicate()
	var kreuz := (p[1] - p[0]).cross(p[2] - p[0])

	if kreuz.dot(n) > 0.0:
		p.reverse()

	_stoff(k, c)

	var hinten := PackedVector3Array()
	for q: Vector3 in p:
		hinten.push_back(q - n * dicke)

	for i: int in range(1, p.size() - 1):
		k.tri(
			k.vert(p[0], n),
			k.vert(p[i], n),
			k.vert(p[i + 1], n)
		)
		k.tri(
			k.vert(hinten[0], -n),
			k.vert(hinten[i + 1], -n),
			k.vert(hinten[i], -n)
		)

	for i: int in p.size():
		var j := (i + 1) % p.size()
		var rand := n.cross(p[j] - p[i]).normalized()
		k.quad(
			k.vert(p[i], rand, 0.5),
			k.vert(hinten[i], rand, 0.5),
			k.vert(hinten[j], rand, 0.5),
			k.vert(p[j], rand, 0.5)
		)


static func _platte(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	aussen: Vector3,
	farbe: Color,
	dicke := 10.0
) -> void:
	_blech(k, PackedVector3Array([a, b, c, d]),
		aussen, dicke, farbe)


static func _schrift(
	k: MeshKit,
	p: Vector3,
	text: String,
	hoehe: float,
	c: Color
) -> void:
	var vorlage := MeshKit.new()
	vorlage.label(text, hoehe)
	var v: PackedVector3Array = vorlage.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, Vector3(0, 180, 0))
	for i: int in range(0, v.size() - 3, 4):
		var lo := v[i]
		var hi := v[i]
		for j: int in range(1, 4):
			lo = lo.min(v[i + j])
			hi = hi.max(v[i + j])
		_b(k, (lo + hi) * 0.5,
			Vector3(hi.x - lo.x, hi.y - lo.y, 4), c)
	k.pop()


static func _schild(
	k: MeshKit,
	p: Vector3,
	text: String,
	w: float,
	h: float
) -> void:
	_b(k, p, Vector3(w, h, 12), DUNKEL, 2)
	var schrift := minf(h * 0.65,
		w / maxf(1.0, float(text.length()) * 0.95))
	_schrift(k, p + V * 6.5, text, schrift, CREME)

	for s: float in [-1.0, 1.0]:
		_rad(k, p + Vector3(s * (w * 0.5 - 14), 0, -7),
			Z, 5, 6, STAHL, 6)


static func _warnung(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	zahl: int
) -> void:
	_b(k, p, Vector3(w, h, 12), GELB, 1)
	var schritt := w / float(zahl)
	for i: int in zahl:
		var x := -w * 0.5 + schritt * (float(i) + 0.5)
		var versatz := minf(h * 0.24, schritt * 0.22)
		var breit := schritt * 0.21
		_platte(k,
			p + Vector3(x - breit - versatz, -h * 0.47, -9),
			p + Vector3(x + breit - versatz, -h * 0.47, -9),
			p + Vector3(x + breit + versatz, h * 0.47, -9),
			p + Vector3(x - breit + versatz, h * 0.47, -9),
			V, SCHWARZ, 5)


static func _flicken(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	farbe: Color,
	winkel := -5.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))

	var x := w * 0.5
	var y := h * 0.5

	_blech(k, PackedVector3Array([
		Vector3(-x, -y, -8),
		Vector3(x * 0.78, -y, -8),
		Vector3(x, -y * 0.65, -8),
		Vector3(x, y, -8),
		Vector3(-x, y, -8),
	]), V, 14, farbe)

	_naht(k, Vector3(-x, -y, -7),
		Vector3(x * 0.78, -y, -7))
	_naht(k, Vector3(-x, y, -7),
		Vector3(x, y, -7))
	_naht(k, Vector3(-x, -y, -7),
		Vector3(-x, y, -7))
	_naht(k, Vector3(x, -y * 0.65, -7),
		Vector3(x, y, -7))
	_naht(k, Vector3(x * 0.78, -y, -7),
		Vector3(x, -y * 0.65, -7))

	k.pop()


# ---------------------------------------------------------------------------
# Rumpfsektionen
# ---------------------------------------------------------------------------

## Stationen als [s vom Heck, Halbbreite, halbe Höhe, Fase, Höhenversatz].
## Index 0 ist die obere Backbordschräge, 1 das Dach, 2 die Steuerbordschräge.
static func _querschnitt(
	station: Array,
	halb: float,
	mitte_y: float
) -> PackedVector3Array:
	var z := halb - float(station[0])
	var w := float(station[1])
	var h := float(station[2])
	var f := float(station[3])
	var y := mitte_y + float(station[4])

	return PackedVector3Array([
		Vector3(-w, y + h - f, z),
		Vector3(-w + f, y + h, z),
		Vector3(w - f, y + h, z),
		Vector3(w, y + h - f, z),
		Vector3(w, y - h + f, z),
		Vector3(w - f, y - h, z),
		Vector3(-w + f, y - h, z),
		Vector3(-w, y - h + f, z),
	])


static func _station(
	stationen: Array,
	s: float
) -> Array:
	for i: int in range(stationen.size() - 1):
		var a: Array = stationen[i]
		var b: Array = stationen[i + 1]
		if s >= float(a[0]) and s <= float(b[0]):
			var t := inverse_lerp(float(a[0]), float(b[0]), s)
			var q: Array = [s]
			for j: int in range(1, 5):
				q.push_back(lerpf(float(a[j]), float(b[j]), t))
			return q

	return stationen[-1]


static func _normal(
	a: Vector3,
	b: Vector3,
	c: Vector3,
	mitte: Vector3
) -> Vector3:
	var n := (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - mitte) < 0.0:
		n = -n
	return n


static func _spant(
	k: MeshKit,
	q: PackedVector3Array,
	offen: bool,
	index: int
) -> void:
	var mitte := Vector3.ZERO
	for p: Vector3 in q:
		mitte += p
	mitte /= 8.0

	for i: int in 8:
		if offen and i in [0, 1, 2]:
			continue

		var a := q[i]
		var b := q[(i + 1) % 8]
		var innen := (mitte - (a + b) * 0.5).normalized()
		var d := (b - a).normalized()

		var u := a + innen * 4 - d * 12
		var v := b + innen * 4 + d * 12

		_platte(k,
			u + Z * 23,
			v + Z * 23,
			v + innen * 113 + Z * 23,
			u + innen * 113 + Z * 23,
			Z, GRUND if index % 3 == 0 else EISEN, 46)

		_steg(k, u + innen * 96, v + innen * 96,
			30, 65, BRAUN)


static func _rumpf(
	k: MeshKit,
	stationen: Array,
	felder: Array,
	halb: float,
	mitte_y: float,
	deck_a: float,
	deck_b: float,
	glas_ab: float,
	nummer: int
) -> void:
	for j: int in range(felder.size() - 1):
		var sa := float(felder[j])
		var sb := float(felder[j + 1])

		var a := _querschnitt(_station(stationen, sa), halb, mitte_y)
		var b := _querschnitt(_station(stationen, sb), halb, mitte_y)

		var offen := sa >= deck_a and sb <= deck_b
		var kabinenglas := sa >= glas_ab

		var mitte := Vector3(0, mitte_y, halb - (sa + sb) * 0.5)

		for i: int in 8:
			if offen and i in [0, 1, 2]:
				continue

			var ii := (i + 1) % 8
			var p := a[i]
			var q := a[ii]
			var r := b[ii]
			var t := b[i]
			var n := _normal(p, q, t, mitte)

			var farbe := _lack(j * 7 + i * 5 + nummer)
			var fenster := kabinenglas and i in [0, 1, 2]

			if fenster:
				farbe = GLASHELL if i == 1 else GLAS

			var dicke := 4.0 if fenster else 10.0

			_platte(k, p, q, r, t, n, farbe, dicke)

			# Längskanten liegen unmittelbar auf der Blechfuge.
			_stab(k, p - n * 4, t - n * 4,
				20 if fenster else 13,
				DUNKEL if fenster else BRAUN, 7)

			if fenster:
				_steg(k, p, q, 42, 48, EISEN)
				_steg(k, t, r, 43, 48, EISEN)
				_steg(k, q, r, 43, 46, DUNKEL)

				if i == 1:
					for f: float in [0.33, 0.67]:
						_steg(k, p.lerp(q, f), t.lerp(r, f),
							45, 50, EISEN)
			else:
				_naht(k, p + n * 2, q + n * 2, 8)

				if (i + j + nummer) % 3 == 0:
					_naht(k, p.lerp(q, 0.48) + n * 2,
						t.lerp(r, 0.48) + n * 2, 6)

			if i in [3, 7] and not kabinenglas:
				var xsign := 1.0 if i == 3 else -1.0
				var flach := absf(p.x - t.x) < 1.0

				if flach:
					var mx := p.x
					var my := (p.y + q.y) * 0.5
					var mz := (p.z + t.z) * 0.5
					var breite := absf(p.z - t.z)
					var hoehe := absf(p.y - q.y)
					var ry := -90.0 * xsign

					k.push(Vector3(mx, my, mz), Vector3(0, ry, 0))

					# Reparaturblech und sichtbare Werftschrauben.
					if breite > 950 and hoehe > 700:
						var pw := minf(610.0, breite * 0.36)
						var ph := minf(380.0, hoehe * 0.29)
						var px := breite * 0.20
						var py := -hoehe * 0.17

						if (j + i) % 2 == 0:
							px = -px

						_flicken(k, Vector3(px, py, -3),
							pw, ph, _lack(j * 3 + i + 2),
							float((j * 7 + i) % 13) - 6.0)

						for sx: float in [-1.0, 1.0]:
							for sy: float in [-1.0, 1.0]:
								_bolzen(k, Vector3(
									sx * (breite * 0.5 - 72),
									sy * (hoehe * 0.5 - 75), 0
								), V, 12)

						if j % 3 == 1:
							_b(k, Vector3(0, hoehe * 0.28, -5),
								Vector3(breite * 0.58, 38, 14), GRUND)

					k.pop()

		_spant(k, a, offen and sa > deck_a, j)

	var ende := _querschnitt(stationen[-1], halb, mitte_y)
	_spant(k, ende, false, felder.size())

	# Heck- und Bugabschluss bestehen aus mehreren geschlossenen Blechen.
	var heck := _querschnitt(stationen[0], halb, mitte_y)
	_abschluss(k, heck, Z, false, nummer)
	_abschluss(k, ende, V, true, nummer)

	# Querwände an beiden Stirnseiten des offenen Laderaums.
	for s: float in [deck_a, deck_b]:
		var q := _querschnitt(_station(stationen, s), halb, mitte_y)
		var richtung := V if s == deck_a else Z
		_schott(k, q, richtung, nummer)


static func _abschluss(
	k: MeshKit,
	q: PackedVector3Array,
	n: Vector3,
	bug: bool,
	nummer: int
) -> void:
	var o := Vector3.ZERO
	for p: Vector3 in q:
		o += p
	o /= 8.0

	if not bug:
		for i: int in 8:
			_blech(k, PackedVector3Array([
				o, q[i], q[(i + 1) % 8]
			]), n, 10, _lack(i * 3 + nummer))
			_naht(k, o + n * 2, q[i] + n * 2, 7)
		return

	var w := absf(q[3].x)
	var y0 := q[5].y
	var y1 := q[1].y
	var z := q[0].z
	var tief := q[4].y
	var hoch := q[3].y

	_platte(k, q[4], q[5], q[6], q[7],
		n, BRAUN)

	_platte(k, q[0], q[1], q[2], q[3],
		n, _lack(nummer + 2))

	var unter := tief + (hoch - tief) * 0.22
	var ober := hoch - 65.0

	_b(k, Vector3(0, (tief + unter) * 0.5, z + 5),
		Vector3(w * 2, unter - tief, 10), GRUND)

	_b(k, Vector3(0, (hoch + ober) * 0.5, z + 5),
		Vector3(w * 2, hoch - ober, 10), LACK)

	var glasw := w - 134.0

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w - 65), (unter + ober) * 0.5, z + 5),
			Vector3(130, ober - unter + 12, 10), BRAUN)

	for i: int in 3:
		var x := (float(i) - 1.0) * (glasw * 2.0 / 3.0)
		_b(k, Vector3(x, (unter + ober) * 0.5, z + 3),
			Vector3(glasw * 2.0 / 3.0 + 8, ober - unter + 8, 4),
			GLASHELL if i == 1 else GLAS)

	for i: int in 4:
		var x := -glasw + float(i) * glasw * 2.0 / 3.0
		_b(k, Vector3(x, (unter + ober) * 0.5, z - 8),
			Vector3(54, ober - unter + 74, 65), EISEN, 3)

	for y: float in [unter, ober]:
		_b(k, Vector3(0, y, z - 9),
			Vector3(glasw * 2 + 95, 55, 66), DUNKEL, 3)

	# Anstoßkante und Regenblech.
	_b(k, Vector3(0, ober + 47, z - 36),
		Vector3(glasw * 2 + 150, 18, 123), LACK, 2,
		Vector3(-8, 0, 0))

	_warnung(k, Vector3(0, (y0 + tief) * 0.5, z - 4),
		minf(1850, w * 1.45), 102, 14)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * w * 0.62, y0 + 100, z - 16),
			Vector3(510, 86, 54), GUMMI, 12)

		_b(k, Vector3(s * w * 0.78, y1 - 135, z - 12),
			Vector3(220, 100, 38), EISEN, 4)
		_b(k, Vector3(s * w * 0.78, y1 - 135, z - 36),
			Vector3(176, 67, 16), LICHT, 3)


static func _schott(
	k: MeshKit,
	q: PackedVector3Array,
	n: Vector3,
	nummer: int
) -> void:
	var o := Vector3.ZERO
	for p: Vector3 in q:
		o += p
	o /= 8.0

	for i: int in 8:
		_blech(k, PackedVector3Array([
			o, q[i], q[(i + 1) % 8]
		]), n, 10, _lack(i * 5 + nummer + 3))

	var z := o.z + n.z * 11.0
	var w := absf(q[3].x)

	for i: int in range(-3, 4):
		var x := float(i) * w * 0.235
		_b(k, Vector3(x, o.y, z),
			Vector3(64, (q[3].y - q[4].y) + 1050, 44),
			EISEN)

	for y: float in [o.y - 710, o.y + 690]:
		_b(k, Vector3(0, y, z),
			Vector3(w * 1.83, 68, 51), BRAUN)


# ---------------------------------------------------------------------------
# Offenes Lastdeck und Container
# ---------------------------------------------------------------------------

static func _deck(
	k: MeshKit,
	w: float,
	za: float,
	zb: float,
	y: float,
	oberkante: float
) -> void:
	var mitte := (za + zb) * 0.5
	var lang := absf(zb - za)
	var n := maxi(3, ceili(lang / 1100.0))
	var feld := lang / float(n)

	for i: int in n:
		var z := minf(za, zb) + (float(i) + 0.5) * feld

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * w * 0.5, y - 5, z),
				Vector3(w, 10, feld), _lack(i * 3 + int(s) + 4))

		_b(k, Vector3(0, y - 61, z - feld * 0.5),
			Vector3(w * 2 + 10, 124, 72), EISEN, 2)

		for x: float in [-1650.0, 0.0, 1650.0]:
			_bolzen(k, Vector3(x, y, z - feld * 0.5 + 32),
				Y, 11)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w - 75), y - 85, mitte),
			Vector3(145, 180, lang + 30), BRAUN, 3)

		_b(k, Vector3(s * (w - 60), oberkante - 25, mitte),
			Vector3(140, 62, lang + 20), GRUND, 3)

		_rohr(k, Vector3(s * (w - 72), oberkante, za),
			Vector3(s * (w - 72), oberkante, zb),
			36, EISEN, 10)

		for i: int in range(n + 1):
			var z := minf(za, zb) + float(i) * feld
			_b(k, Vector3(s * (w - 52), (y + oberkante) * 0.5, z),
				Vector3(91, oberkante - y + 20, 83),
				BRAUN if i % 2 == 0 else ROST, 2)

			_b(k, Vector3(s * (w - 99), y + 77, z),
				Vector3(190, 155, 18), GRUND, 2)

		# Schutzleitungen an der Innenseite der Bordwand.
		for j: int in 2:
			var x := s * (w - 146 - j * 57)
			var h := y + 182.0 + j * 62.0
			_stab(k, Vector3(x, h, za),
				Vector3(x, h, zb), 22, GUMMI, 8)

			for i: int in range(n + 1):
				var z := minf(za, zb) + float(i) * feld
				_b(k, Vector3(s * (w - 136), h, z),
					Vector3(192, 65, 32), EISEN, 2)


static func _rahmen(
	k: MeshKit,
	y: float,
	z: float,
	lang: float,
	leer: bool
) -> void:
	var h := lang * 0.5

	for s: float in [-1.0, 1.0]:
		var x := s * 1340.0

		_b(k, Vector3(x, y + 91, z),
			Vector3(122, 194, lang + 130), BRAUN, 4)
		_b(k, Vector3(x, y + 189, z),
			Vector3(164, 24, lang + 112), LACK, 2)

		for t: float in [-1.0, 1.0]:
			var p := Vector3(x, y + 156, z + t * (h - 45))

			_b(k, p, Vector3(253, 320, 270), GRUND, 6)
			_b(k, p + Vector3(-s * 58, 142, 0),
				Vector3(151, 59, 184), EISEN, 3)

			_rad(k, p + Vector3(-s * 80, 196, 0),
				Y, 37, 109, MESSING, 10, 2)

			_b(k, p + Vector3(-s * 80, 248, 0),
				Vector3(107, 30, 56), STAHL, 5,
				Vector3(0, 18 * t, 0))

			_stab(k, p + Vector3(s * 105, 36, 0),
				p + Vector3(s * 180, 90, t * 119),
				15, STAHL)
			_stab(k, p + Vector3(s * 170, 82, t * 105),
				p + Vector3(s * 207, 110, t * 163),
				22, GUMMI)

			for dx: float in [-82.0, 82.0]:
				_bolzen(k, p + Vector3(dx, 160, -86),
					Y, 13)

		var anzahl := 7 if lang > 4000 else 4
		for i: int in anzahl:
			var qz := z - h + 280 + float(i) * (lang - 560) / float(anzahl - 1)
			_b(k, Vector3(x, y + 237, qz),
				Vector3(153, 85, 270), GUMMI, 7)
			_b(k, Vector3(x, y + 282, qz),
				Vector3(148, 14, 242), EISEN, 2)

	var anzahl_quer := 5 if lang > 4000 else 3
	for i: int in anzahl_quer:
		var qz := z - h + float(i) * lang / float(anzahl_quer - 1)
		_b(k, Vector3(0, y + 77, qz),
			Vector3(2690, 162, 123), GRUND, 3)
		_b(k, Vector3(0, y + 161, qz),
			Vector3(2660, 14, 160), STAHL)

		for x: float in [-1120.0, 1120.0]:
			_bolzen(k, Vector3(x, y + 168, qz), Y, 14)

	if leer:
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(0, y + 185, z + s * h),
				Vector3(1920, 56, 114), GELB, 2)
			for i: int in 12:
				_b(k, Vector3(-880 + i * 160, y + 213, z + s * h),
					Vector3(73, 7, 101), SCHWARZ, 0,
					Vector3(0, 22, 0))


static func _container(
	k: MeshKit,
	y: float,
	z: float,
	lang: float,
	anzahl_gurte: int,
	nummer: String
) -> void:
	var h := lang * 0.5
	var w := 1300.0
	var hoch := 2600.0
	var n := 30 if lang > 4000 else 15

	# Boden und Dach, getrennte Blechfelder.
	for i: int in 5:
		var qz := z - h + (float(i) + 0.5) * lang / 5.0
		_b(k, Vector3(0, y + 5, qz),
			Vector3(2590, 10, lang / 5), BRAUN)
		_b(k, Vector3(0, y + hoch - 5, qz),
			Vector3(2590, 10, lang / 5),
			_lack(i * 3 + 1))

	for i: int in n:
		var qz := z - h + (float(i) + 0.5) * lang / float(n)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 1250, y + 1300, qz),
				Vector3(10, 2510, lang / float(n)),
				LACK if i % 7 != 3 else _lack(i))

			# Gefaltete Rippe aus Rücken und zwei Schenkeln.
			_b(k, Vector3(s * 1272, y + 1300, qz - 32),
				Vector3(47, 2480, 10), LACK)
			_b(k, Vector3(s * 1272, y + 1300, qz + 32),
				Vector3(47, 2480, 10), LACK)
			_b(k, Vector3(s * 1295, y + 1300, qz),
				Vector3(10, 2480, 68),
				_lack(1 + i % 2 * 6))

		_b(k, Vector3(0, y + 2594, qz),
			Vector3(2440, 24, 41), OCKER, 2)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var p := Vector3(s * 1250, y, z + t * (h - 50))

			_b(k, p + Y * 1300,
				Vector3(100, 2600, 100), GRUND, 4)

			for dy: float in [65.0, 2535.0]:
				_b(k, p + Y * dy,
					Vector3(125, 130, 125), EISEN, 5)
				_rad(k, p + Vector3(s * 62, dy, 0),
					X, 25, 12, DUNKEL, 10)

		for dy: float in [47.0, 2553.0]:
			_b(k, Vector3(s * 1254, y + dy, z),
				Vector3(92, 94, lang), BRAUN, 3)

		# Türbleche an beiden Stirnseiten.
		for t: float in [-1.0, 1.0]:
			var qz := z + t * (h - 7)
			_b(k, Vector3(s * 620, y + 1300, qz),
				Vector3(1240, 2520, 14), _lack(1 + int(s) + int(t)))

			for j: int in 5:
				_b(k, Vector3(s * (180 + j * 217), y + 1300, qz + t * 11),
					Vector3(71, 2200, 27), LACK, 2)

			var x := s * 377
			_stab(k, Vector3(x, y + 83, qz + t * 35),
				Vector3(x, y + 2517, qz + t * 35),
				21, STAHL, 10)

			for dy: float in [245.0, 1230.0, 2350.0]:
				_b(k, Vector3(x, y + dy, qz + t * 21),
					Vector3(119, 69, 63), EISEN, 3)

			_stab(k, Vector3(x, y + 1010, qz + t * 35),
				Vector3(x + s * 285, y + 1010, qz + t * 64),
				18, STAHL)

		# Herstellerfeld und Reparaturblech auf dem Wellblech.
		k.push(Vector3(s * w, y + 1550, z),
			Vector3(0, -s * 90, 0))
		_b(k, Vector3(0, 0, 9),
			Vector3(1030, 410, 47), GRUND, 3)
		_schild(k, Vector3(0, 0, -17), nummer, 962, 260)
		_flicken(k, Vector3(h * 0.54, -790, 0),
			425, 296, ROST, 5)
		k.pop()

	for i: int in anzahl_gurte:
		var qz := z + lerpf(-h + 760, h - 760,
			float(i) / float(anzahl_gurte - 1))
		if anzahl_gurte == 2:
			qz = z + (-1000.0 if i == 0 else 1000.0)
		_gurt(k, y, qz, i)


static func _gurt(k: MeshKit, y: float, z: float, index: int) -> void:
	var c := BAND if index % 2 == 0 else OCKER

	for s: float in [-1.0, 1.0]:
		var x := s * 1315.0

		_b(k, Vector3(x, y + 1300, z),
			Vector3(8, 2570, 68), c)

		_b(k, Vector3(s * 1296, y + 2588, z),
			Vector3(59, 8, 68), c, 0,
			Vector3(0, 0, -s * 43))

		_b(k, Vector3(x, y + 105, z),
			Vector3(27, 207, 80), BRAUN, 3)

		_ring(k, Vector3(s * 1340, y + 22, z),
			Z, 46, 12, STAHL, 12, 6)

		_leitung(k, PackedVector3Array([
			Vector3(s * 1340, y + 22, z),
			Vector3(s * 1400, y - 52, z),
			Vector3(s * 1400, y - 120, z),
			Vector3(s * 1340, y - 145, z),
			Vector3(s * 1310, y - 115, z),
		]), 12, EISEN)

	_b(k, Vector3(0, y + 2610, z),
		Vector3(2570, 8, 68), c)

	# Ratsche mit Seitenwangen und offenem Hebel.
	_b(k, Vector3(85, y + 2624, z),
		Vector3(274, 27, 116), EISEN, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(85, y + 2660, z + s * 49),
			Vector3(259, 84, 13), BRAUN, 2)

	_rad(k, Vector3(21, y + 2673, z),
		Z, 40, 134, STAHL, 12)
	_rad(k, Vector3(154, y + 2661, z),
		Z, 32, 132, MESSING, 10)

	_steg(k, Vector3(21, y + 2673, z),
		Vector3(301, y + 2746, z), 37, 51, STAHL)
	_b(k, Vector3(287, y + 2744, z),
		Vector3(98, 42, 98), GUMMI, 5)

	_b(k, Vector3(-230, y + 2631, z),
		Vector3(374, 7, 60), c, 0, Vector3(0, 0, -4))

	for j: int in 5:
		_stab(k, Vector3(-406, y + 2643, z - 24 + j * 12),
			Vector3(-447 - j * 8, y + 2641 - j * 3, z - 23 + j * 12),
			4.0, BAND, 5)


static func _loser_gurt(
	k: MeshKit,
	p: Vector3,
	s: float
) -> void:
	k.push(p)

	_b(k, Vector3.ZERO, Vector3(100, 118, 155), EISEN, 4)
	_ring(k, Vector3(s * 52, 4, 0), Z,
		44, 13, STAHL, 12, 6)

	_b(k, Vector3(s * 110, -64, 0),
		Vector3(160, 88, 110), BRAUN, 4)
	_rad(k, Vector3(s * 151, -61, 0),
		Z, 35, 144, MESSING, 10)

	var punkte := PackedVector3Array([
		Vector3(s * 137, -54, 0),
		Vector3(s * 240, -113, 0),
		Vector3(s * 289, -178, 0),
		Vector3(s * 423, -212, 0),
		Vector3(s * 686, -220, 0),
		Vector3(s * 828, -211, 0),
		Vector3(s * 929, -143, 0),
		Vector3(s * 879, -103, 0),
		Vector3(s * 749, -154, 0),
	])

	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var d := (b - a).normalized()
		var n := Vector3(-d.y, d.x, 0)

		_platte(k, a - d * 5 - Z * 31, b + d * 5 - Z * 31,
			b + d * 5 + Z * 31, a - d * 5 + Z * 31,
			n, BAND, 7)

	_ring(k, punkte[-1], Z, 34, 10, EISEN, 12, 6)
	k.pop()


# ---------------------------------------------------------------------------
# Antrieb, Landekrallen und Außenbeleuchtung
# ---------------------------------------------------------------------------

static func _triebwerk(
	k: MeshKit,
	p: Vector3,
	r: float
) -> void:
	k.push(p)

	_rad(k, Vector3(0, 0, 105), Z, r * 1.09,
		240, GRUND, 20, 14)
	_rad(k, Vector3(0, 0, 270), Z, r,
		130, EISEN, 20, 8)
	_rad(k, Vector3(0, 0, 366), Z, r * 0.90,
		94, DUNKEL, 20, 6)

	# Offene, doppelwandig sichtbare Austrittsglocke.
	var profil := PackedVector2Array([
		Vector2(r * 0.68, -315),
		Vector2(r * 0.78, -208),
		Vector2(r * 0.94, 40),
		Vector2(r * 1.04, 270),
		Vector2(r * 1.04, 315),
		Vector2(r * 0.97, 315),
		Vector2(r * 0.97, 270),
		Vector2(r * 0.88, 40),
		Vector2(r * 0.72, -208),
		Vector2(r * 0.62, -315),
		Vector2(r * 0.68, -315),
	])

	_stoff(k, STAHL)
	k.push_dir(Vector3(0, 0, 698), Z)
	k.lathe(profil, 24, 35)
	k.pop()

	_rad(k, Vector3(0, 0, 422), Z,
		r * 0.69, 50, DUESE, 20)

	for i: int in 3:
		_ring(k, Vector3(0, 0, 451 + i * 7), Z,
			r * (0.25 + float(i) * 0.16), 15,
			DUNKEL if i != 1 else KUPFER, 18, 6)

	_huelse(k, Vector3(0, 0, 1000),
		Z, r * 1.07, r * 0.96, 50, EISEN, 24)

	for i: int in 12:
		var a := PI * 2.0 * float(i) / 12.0
		var u := Vector3(cos(a), sin(a), 0)

		_stab(k, u * (r * 0.88) + Z * 239,
			u * (r * 0.86) + Z * 651,
			26, BRAUN if i % 3 == 0 else EISEN, 8)

		_bolzen(k, u * (r * 0.99) + Z * 225,
			Z, 18)

	for s: float in [-1.0, 1.0]:
		_leitung(k, PackedVector3Array([
			Vector3(s * r * 0.87, 0, 114),
			Vector3(s * r * 1.13, 0, 254),
			Vector3(s * r * 1.12, -105, 461),
			Vector3(s * r * 0.82, -145, 607),
		]), 30, KUPFER)

	k.pop()


static func _heck(
	k: MeshKit,
	halb: float,
	mitte_y: float,
	abstand: float,
	r: float,
	name_: String
) -> void:
	for s: float in [-1.0, 1.0]:
		_triebwerk(k, Vector3(s * abstand, mitte_y, halb - 15), r)

	k.push(Vector3(0, mitte_y, halb), Vector3(0, 180, 0))

	_b(k, Vector3(0, -360, -79),
		Vector3(660, 480, 170), BRAUN, 14)
	_b(k, Vector3(0, -387, -192),
		Vector3(490, 260, 74), EISEN, 8)
	_rad(k, Vector3(0, -407, -264),
		X, 77, 530, STAHL, 12, 5)

	_leitung(k, PackedVector3Array([
		Vector3(0, -400, -255),
		Vector3(0, -392, -460),
		Vector3(0, -494, -607),
		Vector3(0, -639, -600),
		Vector3(0, -720, -478),
		Vector3(0, -644, -370),
	]), 58, EISEN, 10)

	_stab(k, Vector3(0, -604, -372),
		Vector3(0, -402, -420), 17, GELB)

	_schild(k, Vector3(0, 736, -5), name_, 1560, 250)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 375, 221, -58),
			Vector3(225, 399, 122), GRUND, 5)
		for j: int in 7:
			_b(k, Vector3(s * 375, 73 + j * 49, -126),
				Vector3(172, 20, 36), DUNKEL, 2,
				Vector3(-16, 0, 0))

	k.pop()


static func _steuerduese(
	k: MeshKit,
	p: Vector3,
	s: float
) -> void:
	k.push(p, Vector3(0, -s * 90, 0))

	_b(k, Vector3(0, 0, 38),
		Vector3(536, 438, 98), GRUND, 12)

	_huelse(k, Vector3(0, 0, -16),
		Z, 174, 134, 83, STAHL, 14)
	_rad(k, Vector3(0, 0, -7),
		Z, 137, 32, DUESE, 14)
	_ring(k, Vector3(0, 0, -32), Z,
		100, 13, DUNKEL, 14, 5)

	for x: float in [-209.0, 209.0]:
		for y: float in [-161.0, 161.0]:
			_bolzen(k, Vector3(x, y, -11), V, 13)

	k.pop()


static func _kralle(
	k: MeshKit,
	p: Vector3,
	s: float,
	tiefe: float
) -> void:
	k.push(p)

	_b(k, Vector3(-s * 130, 182, 0),
		Vector3(390, 424, 490), GRUND, 14)
	_rad(k, Vector3(0, 69, 0), Z,
		121, 522, EISEN, 14, 6)

	for z: float in [-192.0, 192.0]:
		_steg(k, Vector3(0, 106, z),
			Vector3(s * 139, -tiefe + 79, z),
			112, 93, BRAUN)

		_stab(k, Vector3(-s * 212, 187, z),
			Vector3(s * 104, -tiefe + 100, z),
			37, STAHL, 10)

		_rad(k, Vector3(s * 139, -tiefe + 77, z),
			Z, 62, 151, MESSING, 10)

	_b(k, Vector3(s * 139, -tiefe + 43, 0),
		Vector3(348, 71, 675), EISEN, 12)

	for z: float in [-238.0, 0.0, 238.0]:
		_b(k, Vector3(s * 139, -tiefe + 12, z),
			Vector3(331, 24, 132), GUMMI, 4)

	for z: float in [-315.0, 315.0]:
		_b(k, Vector3(s * 139, -tiefe + 95, z),
			Vector3(341, 136, 36), LACK, 4,
			Vector3(13 * signf(z), 0, 0))

	k.pop()


static func _strahler(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_rad(k, Vector3(0, 20, 0), Y, 147, 54, GRUND, 12, 3)
	_rad(k, Vector3(0, 69, 0), Y, 65, 54, STAHL, 10)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 142, 149, 0),
			Vector3(23, 203, 65), OCKER, 3)
		_stab(k, Vector3(0, 85, 0),
			Vector3(s * 142, 85, 0), 19, EISEN)
		_rad(k, Vector3(s * 144, 198, 0),
			X, 34, 65, STAHL, 10)

	_b(k, Vector3(0, 202, 0),
		Vector3(277, 190, 201), BRAUN, 15)
	_b(k, Vector3(0, 202, -107),
		Vector3(253, 164, 26), DUNKEL, 5)
	_b(k, Vector3(0, 202, -125),
		Vector3(222, 131, 12), LICHT, 3)

	for i: int in 5:
		_stab(k, Vector3(-102 + i * 51, 117, -134),
			Vector3(-102 + i * 51, 287, -134),
			6, STAHL, 6)

	_b(k, Vector3(0, 300, -51),
		Vector3(305, 15, 194), LACK, 2)

	k.pop()


static func _rundum(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_rad(k, Vector3(0, 25, 0), Y, 137, 61, GRUND, 14, 3)
	_rad(k, Vector3(0, 71, 0), Y, 112, 41, EISEN, 14)
	_rad(k, Vector3(0, 163, 0), Y, 93, 154, SIGNAL, 16, 9)
	_rad(k, Vector3(0, 244, 0), Y, 105, 25, BRAUN, 14, 3)

	for i: int in 6:
		var a := PI * 2.0 * float(i) / 6.0
		var d := Vector3(cos(a), 0, sin(a)) * 101
		_stab(k, d + Y * 74, d + Y * 246, 7, STAHL, 6)

	k.pop()


static func _antenne(
	k: MeshKit,
	p: Vector3,
	hoehe: float
) -> void:
	k.push(p)

	_rad(k, Vector3(0, 24, 0), Y, 91, 60, GRUND, 10)
	_rad(k, Vector3(0, 71, 0), Y, 54, 56, GUMMI, 10)
	_stab(k, Vector3(0, 82, 0),
		Vector3(21, hoehe - 12, 0), 11, STAHL)
	_rad(k, Vector3(21, hoehe - 14, 0), Y,
		16, 28, ROT, 8)

	k.pop()


# ---------------------------------------------------------------------------
# Aufbau auf dem Dach
# ---------------------------------------------------------------------------

static func _winde(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_b(k, Vector3(0, 28, 0),
		Vector3(850, 68, 620), GRUND, 7)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 313, 151, 0),
			Vector3(46, 230, 450), LACK, 5)

		_rad(k, Vector3(s * 271, 198, 0),
			X, 169, 31, EISEN, 16, 3)
		_rad(k, Vector3(s * 354, 198, 0),
			X, 65, 115, MESSING, 12)

		for z: float in [-235.0, 235.0]:
			_bolzen(k, Vector3(s * 355, 62, z), Y, 14)

	_rad(k, Vector3(0, 198, 0),
		X, 112, 560, DUNKEL, 16)

	for i: int in 13:
		_ring(k, Vector3(-228 + i * 38, 198, 0),
			X, 125, 20, SEIL, 14, 5)

	_stab(k, Vector3(395, 198, 0),
		Vector3(395, 298, 125), 18, STAHL)
	_stab(k, Vector3(385, 298, 125),
		Vector3(516, 298, 125), 27, GUMMI)

	_leitung(k, PackedVector3Array([
		Vector3(-209, 195, -127),
		Vector3(-209, 117, -294),
		Vector3(-209, 53, -415),
		Vector3(-109, 20, -501),
	]), 16, SEIL)

	k.pop()


static func _radar(k: MeshKit, p: Vector3) -> void:
	k.push(p, Vector3(0, 35, 0))

	_rad(k, Vector3(0, 22, 0), Y, 146, 60, GRUND, 14)
	_rad(k, Vector3(0, 92, 0), Y, 78, 105, EISEN, 12)
	_rad(k, Vector3(0, 151, 0), Y, 109, 41, STAHL, 12)

	_b(k, Vector3(0, 198, 0),
		Vector3(293, 72, 152), OCKER, 6)
	_b(k, Vector3(0, 248, 0),
		Vector3(1060, 97, 133), CREME, 12)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 515, 248, 0),
			Vector3(46, 109, 145), ROST, 4)
		_stab(k, Vector3(0, 172, 0),
			Vector3(s * 371, 242, 0), 15, STAHL)

	_b(k, Vector3(0, 253, -71),
		Vector3(665, 41, 15), DUNKEL, 2)
	_b(k, Vector3(0, 254, -80),
		Vector3(413, 12, 5), GRUEN)

	k.pop()


static func _kettenzug(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_b(k, Vector3(0, 24, 0),
		Vector3(530, 62, 376), GRUND, 6)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 181, 139, 0),
			Vector3(41, 238, 290), BRAUN, 5)

	_rad(k, Vector3(0, 164, 0),
		X, 143, 347, LACK, 16, 6)
	_rad(k, Vector3(0, 164, 0),
		X, 65, 454, STAHL, 12, 2)

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 204, 164, 0),
			X, 106, 28, EISEN, 12)
		_rad(k, Vector3(s * 226, 164, 0),
			X, 44, 29, MESSING, 8)

	# Handkette in zwei Bahnen über den Gehäuserand.
	for j: int in 2:
		var x := -82.0 + j * 164.0
		for i: int in 11:
			var z := 113.0 + i * 46.0
			var y := 128.0 - minf(98.0, float(i) * 23.0)
			var achse := X if i % 2 == 0 else Y
			_ring(k, Vector3(x, y, z), achse,
				25, 7, EISEN, 10, 5)

	_leitung(k, PackedVector3Array([
		Vector3(-82, 30, 573),
		Vector3(-81, 31, 647),
		Vector3(-31, 32, 690),
		Vector3(33, 32, 689),
		Vector3(82, 31, 644),
		Vector3(82, 30, 573),
	]), 12, STAHL)

	_ring(k, Vector3(0, 279, 0), Z,
		55, 16, STAHL, 14, 6)

	_leitung(k, PackedVector3Array([
		Vector3(0, 134, -127),
		Vector3(0, 75, -269),
		Vector3(0, 32, -351),
		Vector3(69, 30, -394),
		Vector3(125, 30, -342),
		Vector3(109, 31, -281),
	]), 22, STAHL)

	k.pop()


# ---------------------------------------------------------------------------
# Seitenkästen, Werkzeug und Ersatzteile
# ---------------------------------------------------------------------------

static func _werkzeugbrett(
	k: MeshKit,
	p: Vector3,
	ry: float,
	variante: int
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 17),
		Vector3(1480, 1050, 48), GRUND, 6)
	_b(k, Vector3(0, 0, -10),
		Vector3(1400, 978, 12), OCKER, 2)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 707, 0, -23),
			Vector3(50, 1030, 53), BRAUN, 3)
		_b(k, Vector3(0, s * 497, -22),
			Vector3(1440, 47, 50), EISEN, 3)

		for y: float in [-450.0, 0.0, 450.0]:
			_bolzen(k, Vector3(s * 710, y, -49), V, 11)

	for i: int in 6:
		var x := -545.0 + i * 216.0
		var laenge := 407.0 + float((i * 71) % 180)

		_b(k, Vector3(x, 49, -20),
			Vector3(61, laenge + 55, 12), BRAUN, 2)
		_b(k, Vector3(x, -49, -36),
			Vector3(100, 43, 45), EISEN, 3)
		_b(k, Vector3(x, 154, -36),
			Vector3(100, 43, 45), EISEN, 3)

		if (i + variante) % 5 == 3:
			continue

		if i % 3 == 0:
			_b(k, Vector3(x, 29, -59),
				Vector3(39, laenge, 26), STAHL, 4)

			for s: float in [-1.0, 1.0]:
				_stab(k, Vector3(x, 29 + laenge * 0.45, -59),
					Vector3(x + s * 44, 29 + laenge * 0.55, -59),
					17, STAHL)
				_stab(k, Vector3(x + s * 44, 29 + laenge * 0.53, -59),
					Vector3(x + s * 44, 29 + laenge * 0.64, -59),
					16, STAHL)

			_huelse(k, Vector3(x, 29 - laenge * 0.5, -59),
				Z, 39, 20, 27, STAHL, 12)

		elif i % 3 == 1:
			_stab(k, Vector3(x, -219, -59),
				Vector3(x, 238, -59), 24, HOLZ, 9)
			_b(k, Vector3(x, 238, -59),
				Vector3(179, 78, 73), EISEN, 6)
			_rad(k, Vector3(x, -130, -59),
				Y, 29, 152, GUMMI, 10)

		else:
			for s: float in [-1.0, 1.0]:
				_stab(k, Vector3(x + s * 49, -214, -57),
					Vector3(x - s * 20, 197, -57),
					16, STAHL)
				_stab(k, Vector3(x + s * 49, -214, -57),
					Vector3(x + s * 25, -57, -57),
					22, ROT)
			_rad(k, Vector3(x, 86, -57), Z,
				32, 47, MESSING, 10)

	_schild(k, Vector3(-410, 411, -25),
		"HBS-7" if variante == 0 else "TKM-12", 387, 95)
	_warnung(k, Vector3(420, -409, -25), 434, 74, 7)

	k.pop()


static func _ersatzrack(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 205),
		Vector3(2140, 1050, 34), GRUND, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1000, 0, 97),
			Vector3(80, 1110, 250), BRAUN, 3)
		_b(k, Vector3(0, s * 487, 99),
			Vector3(2070, 68, 261), EISEN, 3)

	for y: float in [-344.0, -142.0]:
		_rohr(k, Vector3(-944, y, 92),
			Vector3(928, y, 92), 78, ROST, 12)

		for x: float in [-740.0, 680.0]:
			_huelse(k, Vector3(x, y, 92),
				X, 88, 75, 58, STAHL, 12)
			_b(k, Vector3(x, y, 174),
				Vector3(68, 145, 83), GRUND, 2)

	for i: int in 3:
		_b(k, Vector3(-611 + i * 31, 207, 124 - i * 25),
			Vector3(601, 412, 27), _lack(i * 4),
			2, Vector3(0, 0, -3 + i * 3))

	_b(k, Vector3(4, 209, 101),
		Vector3(410, 442, 218), BRAUN, 5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(4, 209 + s * 183, -12),
			Vector3(424, 57, 27), STAHL, 2)

	_rad(k, Vector3(562, 201, 88), Z,
		214, 219, ROST, 16, 5)
	_huelse(k, Vector3(562, 201, -21),
		Z, 187, 105, 46, EISEN, 18)
	_huelse(k, Vector3(562, 201, -42),
		Z, 111, 73, 42, STAHL, 16)

	for x: float in [-803.0, -353.0, 270.0, 809.0]:
		_b(k, Vector3(x, 0, -40),
			Vector3(53, 1014, 13), BAND)
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(x, s * 487, 50),
				Vector3(53, 18, 187), BAND)
		_b(k, Vector3(x, 31, -55),
			Vector3(87, 141, 29), EISEN, 3)
		_rad(k, Vector3(x, 31, -76),
			X, 24, 106, MESSING, 8)

	k.pop()


static func _kabeltrommel(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 193),
		Vector3(830, 840, 63), GRUND, 6)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 315, -87, 89),
			Vector3(55, 670, 230), BRAUN, 4)
		_bolzen(k, Vector3(s * 315, -353, -26), V, 18)

	_rad(k, Vector3(0, 0, 81), Z, 217, 240, DUNKEL, 16)

	for z: float in [-39.0, 170.0]:
		_huelse(k, Vector3(0, 0, z), Z,
			368, 280, 28, LACK, 20)

		for i: int in 6:
			var a := PI * 2 * float(i) / 6.0
			var d := Vector3(cos(a), sin(a), 0)
			_steg(k, Vector3(0, 0, z),
				d * 339 + Z * z, 41, 27, BRAUN)

	for i: int in 6:
		_ring(k, Vector3(0, 0, -12 + i * 32),
			Z, 245, 19, GUMMI, 20, 6)

	_rad(k, Vector3(0, 0, -54), Z,
		89, 84, STAHL, 12, 3)
	_stab(k, Vector3(0, 0, -77),
		Vector3(165, 162, -77), 19, EISEN)
	_rad(k, Vector3(165, 162, -100),
		Z, 29, 83, GUMMI, 10)

	_leitung(k, PackedVector3Array([
		Vector3(-220, -117, 38),
		Vector3(-301, -319, 38),
		Vector3(-256, -453, 42),
		Vector3(-92, -540, 69),
		Vector3(111, -505, 88),
		Vector3(255, -373, 111),
	]), 19, GUMMI)

	k.pop()


static func _gasrack(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 177),
		Vector3(1010, 1440, 44), GRUND, 5)
	_b(k, Vector3(0, -675, 74),
		Vector3(1030, 63, 326), BRAUN, 4)

	for s: float in [-1.0, 1.0]:
		var x := s * 229
		var c := ROT if s < 0 else BLAU

		_rad(k, Vector3(x, -149, 40), Y,
			155, 1010, c, 16, 20)
		_rad(k, Vector3(x, 363, 40), Y,
			139, 87, c, 16, 22)
		_rad(k, Vector3(x, 432, 40), Y,
			78, 80, c, 12, 12)

		_rad(k, Vector3(x, 499, 40), Y,
			40, 107, MESSING, 10)
		_rad(k, Vector3(x, 555, 40), Y,
			74, 27, ROT, 10, 3)

		_huelse(k, Vector3(x, 513, 40), Y,
			106, 95, 197, EISEN, 12)

		_rad(k, Vector3(x, 462, -56), Z,
			55, 96, MESSING, 12)
		_rad(k, Vector3(x, 462, -110), Z,
			47, 19, CREME, 12, 2)
		_stab(k, Vector3(x, 462, -120),
			Vector3(x + 24, 491, -120), 4, SCHWARZ, 6)

		_b(k, Vector3(s * 464, -12, 62),
			Vector3(48, 1320, 276), BRAUN, 3)

		for y: float in [-407.0, 174.0]:
			_b(k, Vector3(x, y, 158),
				Vector3(337, 66, 104), EISEN, 3)

	for y: float in [-370.0, 175.0]:
		for i: int in 18:
			var x := -438.0 + i * 51.5
			var d := Z if i % 2 == 0 else Y
			_ring(k, Vector3(x, y - sin(float(i) * PI / 17) * 51,
				-120), d, 29, 8, STAHL, 10, 5)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 443, y, -47),
				Vector3(73, 82, 190), GRUND, 2)

	_leitung(k, PackedVector3Array([
		Vector3(-229, 460, -80),
		Vector3(-400, 391, -103),
		Vector3(-511, 131, -78),
		Vector3(-510, -427, -66),
		Vector3(-383, -623, -56),
		Vector3(-124, -650, -39),
	]), 19, GUMMI)

	k.pop()


# ---------------------------------------------------------------------------
# Gelenkarme
# ---------------------------------------------------------------------------

static func _armglied(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	breite: float,
	farbe: Color
) -> void:
	var d := b - a
	var seitlich := Vector3(-d.y, d.x, 0).normalized()

	for s: float in [-1.0, 1.0]:
		var versatz := Z * s * 63
		_steg(k, a + versatz, b + versatz,
			breite, 32, farbe)
		_steg(k, a + versatz + seitlich * breite * 0.37,
			b + versatz + seitlich * breite * 0.37,
			26, 39, GRUND)

	_steg(k, a.lerp(b, 0.12), a.lerp(b, 0.88),
		breite * 0.65, 112, EISEN)

	for p: Vector3 in [a, b]:
		_rad(k, p, Z, breite * 0.68, 183, BRAUN, 12, 4)
		_rad(k, p, Z, breite * 0.39, 209, STAHL, 12, 3)
		_rad(k, p, Z, breite * 0.20, 230, MESSING, 8)

	var u := a.lerp(b, 0.12) - seitlich * breite * 0.46
	var v := a.lerp(b, 0.88) - seitlich * breite * 0.46

	_stab(k, u, u.lerp(v, 0.63), 37, DUNKEL, 10)
	_stab(k, u.lerp(v, 0.57), v, 23, STAHL, 10)

	for t: float in [0.14, 0.83]:
		_stab(k, a.lerp(b, t), a.lerp(b, t) - seitlich * breite * 0.52,
			23, EISEN)


static func _greifarm(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 128),
		Vector3(750, 885, 103), GRUND, 7)
	_rad(k, Vector3(0, 0, 62), Z,
		308, 81, BRAUN, 16, 6)
	_rad(k, Vector3(0, 0, 7), Z,
		221, 88, STAHL, 16, 4)

	for i: int in 8:
		var a := PI * 2.0 * float(i) / 8.0
		_bolzen(k, Vector3(cos(a) * 267, sin(a) * 267, 21),
			V, 17)

	var a := Vector3(0, 0, -18)
	var b := Vector3(517, 695, -18)
	var c := Vector3(1069, 171, -18)

	_armglied(k, a, b, 175, LACK)
	_armglied(k, b, c, 146, OCKER)

	_leitung(k, PackedVector3Array([
		Vector3(-128, 111, -54),
		Vector3(7, 410, -118),
		Vector3(353, 767, -119),
		Vector3(561, 822, -116),
		Vector3(783, 741, -117),
		Vector3(1020, 326, -112),
		Vector3(1069, 171, -95),
	]), 22, GUMMI)

	_b(k, c + Vector3(74, -33, 0),
		Vector3(208, 221, 177), ROST, 9)

	for s: float in [-1.0, 1.0]:
		var u := c + Vector3(112, s * 83, 0)
		var v := c + Vector3(300, s * 249, 0)
		var w := c + Vector3(501, s * 141, 0)

		_steg(k, u, v, 93, 121, LACK)
		_steg(k, v, w, 83, 119, EISEN)
		_rad(k, u, Z, 57, 178, STAHL, 10)
		_b(k, w, Vector3(111, 103, 148), GUMMI, 6)

	k.pop()


static func _schweissarm(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	# Die Schiene verläuft parallel zum Lastdeck.
	_b(k, Vector3(0, 0, 90),
		Vector3(3650, 238, 135), BRAUN, 5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, s * 104, 13),
			Vector3(3650, 39, 86), STAHL, 2)

	for i: int in 7:
		var x := -1730 + i * 577
		_b(k, Vector3(x, 0, 146),
			Vector3(108, 390, 101), GRUND, 3)
		for y: float in [-151.0, 151.0]:
			_bolzen(k, Vector3(x, y, 95), V, 14)

	_b(k, Vector3(-201, 0, -38),
		Vector3(687, 340, 122), LACK, 7)

	for x: float in [-431.0, 29.0]:
		for y: float in [-107.0, 107.0]:
			_rad(k, Vector3(x, y, -7), Z,
				69, 147, EISEN, 12, 3)
			_rad(k, Vector3(x, y, -88), Z,
				29, 29, MESSING, 8)

	var a := Vector3(-201, -80, -123)
	var b := Vector3(-862, -643, -123)
	var c := Vector3(36, -1074, -123)

	_armglied(k, a, b, 169, LACK)
	_armglied(k, b, c, 139, BRAUN)

	_leitung(k, PackedVector3Array([
		Vector3(1670, 27, 17),
		Vector3(1130, 17, -45),
		Vector3(607, -120, -87),
		Vector3(116, -229, -133),
		Vector3(-218, -90, -186),
		Vector3(-637, -295, -215),
		Vector3(-968, -579, -225),
		Vector3(-989, -771, -225),
		Vector3(-354, -1060, -220),
		Vector3(50, -1071, -186),
	]), 31, GUMMI)

	_rad(k, c + Vector3(0, -108, 0),
		Y, 105, 248, EISEN, 12, 4)
	_rad(k, c + Vector3(0, -250, 0),
		Y, 75, 67, MESSING, 12)
	_rad(k, c + Vector3(0, -349, 0),
		Y, 43, 153, KUPFER, 12)
	_huelse(k, c + Vector3(0, -428, 0),
		Y, 44, 28, 43, STAHL, 12)

	_warnung(k, Vector3(-201, 12, -103), 528, 95, 8)

	k.pop()


# ---------------------------------------------------------------------------
# Wartungsflächen und Maschinenverkleidungen
# ---------------------------------------------------------------------------

static func _luefter(
	k: MeshKit,
	p: Vector3,
	ry: float,
	w: float,
	h: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 10),
		Vector3(w, h, 34), GRUND, 5)
	_b(k, Vector3(0, 0, -11),
		Vector3(w - 76, h - 75, 23), DUESE, 3)

	for i: int in 10:
		var y := -h * 0.39 + float(i) * h * 0.78 / 9.0
		_b(k, Vector3(0, y, -28),
			Vector3(w - 93, 20, 63), EISEN, 1,
			Vector3(-19, 0, 0))

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w * 0.5 - 22), 0, -15),
			Vector3(37, h - 8, 55), BRAUN, 2)

		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * (w * 0.5 - 24),
				t * (h * 0.5 - 42), -41), V, 10)

	k.pop()


static func _wartung(
	k: MeshKit,
	p: Vector3,
	ry: float,
	text: String
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 4),
		Vector3(1290, 910, 28), GRUND, 5)
	_b(k, Vector3(0, 0, -17),
		Vector3(1190, 824, 24), LACK, 4)

	_flicken(k, Vector3(-247, -126, -32),
		397, 264, BRAUN, -7)

	for s: float in [-1.0, 1.0]:
		for y: float in [-291.0, 291.0]:
			_rad(k, Vector3(s * 574, y, -36),
				Y, 30, 169, EISEN, 10)
			_b(k, Vector3(s * 529, y, -31),
				Vector3(124, 76, 35), EISEN, 2)

	_b(k, Vector3(328, 0, -50),
		Vector3(69, 218, 59), EISEN, 3)

	for y: float in [-83.0, 83.0]:
		_stab(k, Vector3(328, y, -61),
			Vector3(328, y, -109), 15, STAHL)
	_stab(k, Vector3(328, -87, -109),
		Vector3(328, 87, -109), 16, STAHL)

	_schild(k, Vector3(-149, 255, -34), text, 622, 120)
	_warnung(k, Vector3(0, -354, -33), 885, 63, 11)

	k.pop()


static func _bordleitungen(
	k: MeshKit,
	w: float,
	y: float,
	za: float,
	zb: float,
	s: float
) -> void:
	var lang := absf(za - zb)
	var anzahl := maxi(3, ceili(lang / 1050.0))

	for j: int in 3:
		var h := y + j * 71
		var x := s * (w + 35)
		var c := GUMMI
		if j == 1:
			c = KUPFER

		_stab(k, Vector3(x, h, za),
			Vector3(x, h, zb), 23, c, 8)

	for i: int in range(anzahl + 1):
		var z := lerpf(za, zb, float(i) / float(anzahl))
		_b(k, Vector3(s * (w + 24), y + 71, z),
			Vector3(76, 246, 59),
			ROST if i % 4 == 2 else EISEN, 3)

		for dy: float in [-32.0, 174.0]:
			_bolzen(k, Vector3(s * (w + 62), y + dy, z),
				X * s, 9)

	var repair := lerpf(za, zb, 0.43)
	for j: int in 5:
		_rad(k, Vector3(s * (w + 35), y, repair + j * 33),
			Z, 29, 35, SCHWARZ if j != 2 else OCKER, 10)


static func _dachdetails(
	k: MeshKit,
	y: float,
	z: float,
	w: float,
	lang: float
) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * w * 0.71, y + 17, z),
			Vector3(106, 46, lang), BRAUN, 3)

		for i: int in 5:
			var pz := z - lang * 0.45 + float(i) * lang * 0.225
			_b(k, Vector3(s * w * 0.71, y + 40, pz),
				Vector3(149, 24, 97), EISEN, 2)
			_bolzen(k, Vector3(s * w * 0.71, y + 52, pz),
				Y, 12)

	_rad(k, Vector3(0, y + 19, z), Y,
		420, 49, GRUND, 20, 5)
	_rad(k, Vector3(0, y + 54, z), Y,
		374, 44, BRAUN, 20, 4)
	_ring(k, Vector3(0, y + 76, z),
		Y, 336, 17, GUMMI, 20, 6)

	for i: int in 8:
		var a := PI * 2 * float(i) / 8.0
		_bolzen(k, Vector3(cos(a) * 389, y + 44, z + sin(a) * 389),
			Y, 13)

	_rad(k, Vector3(0, y + 113, z), Y,
		40, 81, STAHL, 10)
	_ring(k, Vector3(0, y + 153, z),
		Y, 174, 16, ROT, 18, 6)

	for i: int in 4:
		var a := PI * 0.5 * float(i)
		_stab(k, Vector3(0, y + 153, z),
			Vector3(cos(a) * 174, y + 153, z + sin(a) * 174),
			13, EISEN, 7)


static func _klemmlampe(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 20),
		Vector3(162, 147, 76), ROST, 4)
	_rad(k, Vector3(0, 0, -25),
		Z, 39, 43, MESSING, 10)

	_leitung(k, PackedVector3Array([
		Vector3(0, 0, -25),
		Vector3(0, 105, -81),
		Vector3(0, 235, -97),
		Vector3(0, 299, -154),
		Vector3(0, 278, -204),
	]), 18, EISEN)

	_rad(k, Vector3(0, 247, -204),
		Y, 56, 95, BRAUN, 12)
	_rad(k, Vector3(0, 183, -204),
		Y, 102, 47, LACK, 12, 5)
	_rad(k, Vector3(0, 149, -204),
		Y, 74, 37, LICHT, 12, 4)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 84, 186, -204),
			Vector3(s * 84, 93, -204), 7, STAHL, 6)
	_stab(k, Vector3(-89, 96, -204),
		Vector3(89, 96, -204), 7, STAHL, 6)

	k.pop()


# ---------------------------------------------------------------------------
# Packesel
# ---------------------------------------------------------------------------

static func _packesel(k: MeshKit) -> void:
	const HALB := 11000.0
	const MITTE := 2100.0
	const BREITE := 3200.0
	const DECK := 670.0

	var stationen: Array = [
		[0.0, 2400.0, 1700.0, 800.0, 0.0],
		[1600.0, 3200.0, 2100.0, 1000.0, 0.0],
		[17500.0, 3200.0, 2100.0, 1000.0, 0.0],
		[20000.0, 2600.0, 1700.0, 900.0, -200.0],
		[22000.0, 1800.0, 1200.0, 600.0, -300.0],
	]

	var felder: Array = [
		0.0, 1600.0, 3200.0, 4800.0,
		6200.0, 7600.0, 9100.0, 10600.0,
		12000.0, 13400.0, 14800.0, 16200.0,
		17500.0, 18750.0, 20000.0, 22000.0,
	]

	_rumpf(k, stationen, felder, HALB, MITTE,
		4800, 13400, 17500, 1)

	_deck(k, 3150, HALB - 4800, HALB - 13400,
		DECK, 3200)

	_rahmen(k, DECK, HALB - 9100, 6000, false)
	_container(k, DECK + 285, HALB - 9100,
		6000, 4, "KALVARI-42")

	_heck(k, HALB, MITTE, 1440, 588, "PACKESEL")

	for s: float in [-1.0, 1.0]:
		for sl: float in [6000.0, 12200.0]:
			_kralle(k, Vector3(s * 2470, 0, HALB - sl),
				s, 300)

		for sl: float in [2600.0, 17000.0]:
			_steuerduese(k,
				Vector3(s * 3235, 2770, HALB - sl), s)

		_luefter(k, Vector3(s * BREITE, 1980, HALB - 2660),
			-s * 90, 1370, 730)

		_bordleitungen(k, BREITE, 1100,
			HALB - 1840, HALB - 17200, s)

		# Abgesetzte Scheuerleisten an den unteren Bordkanten.
		_b(k, Vector3(s * 3219, 1447, HALB - 9520),
			Vector3(72, 114, 14800), GUMMI, 5)

		for j: int in 11:
			var z := HALB - 2200 - j * 1420
			_b(k, Vector3(s * 3226, 1447, z),
				Vector3(98, 149, 78), BRAUN, 3)

	# Das Rack ist in die seitliche Decköffnung eingelassen.
	_ersatzrack(k, Vector3(-3215, 2050, HALB - 9000), 90)
	_werkzeugbrett(k, Vector3(3195, 2230, HALB - 15600), -90, 0)

	_wartung(k, Vector3(-3195, 2210, HALB - 15400),
		90, "HBS-24")

	_dachdetails(k, 4200, HALB - 3290, 2200, 2430)

	# Niedrige Gerätefundamente auf dem Kabinendach.
	_b(k, Vector3(0, 4188, HALB - 14100),
		Vector3(1040, 81, 850), BRAUN, 5)
	_winde(k, Vector3(0, 4220, HALB - 14100))

	_b(k, Vector3(1750, 4196, HALB - 15400),
		Vector3(461, 65, 471), GRUND, 3)
	_radar(k, Vector3(1750, 4218, HALB - 15400))

	_strahler(k, Vector3(-1500, 4194, HALB - 17000))
	_rundum(k, Vector3(1410, 4195, HALB - 17120))
	_antenne(k, Vector3(-1880, 4194, HALB - 14800), 304)

	# Bugseitige Laufkante, auf das schräge Dach aufgesetzt.
	_b(k, Vector3(0, 4185, HALB - 17455),
		Vector3(4290, 65, 104), BRAUN, 3)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3200, 2860, HALB - 14100),
			Vector3(0, -90 * s, 0))
		_warnung(k, Vector3(0, 0, -5), 1040, 142, 9)
		k.pop()


# ---------------------------------------------------------------------------
# Karren
# ---------------------------------------------------------------------------

static func _karren(k: MeshKit) -> void:
	const HALB := 7000.0
	const MITTE := 1900.0
	const BREITE := 2900.0
	const DECK := 570.0

	var stationen: Array = [
		[0.0, 2200.0, 1600.0, 800.0, 0.0],
		[1400.0, 2900.0, 1900.0, 900.0, 0.0],
		[10500.0, 2900.0, 1900.0, 900.0, 0.0],
		[12600.0, 2400.0, 1600.0, 800.0, -200.0],
		[14000.0, 1700.0, 1100.0, 500.0, -300.0],
	]

	var felder: Array = [
		0.0, 1400.0, 2600.0, 3800.0,
		4800.0, 5900.0, 7000.0, 8000.0,
		9200.0, 10500.0, 11550.0, 12600.0, 14000.0,
	]

	_rumpf(k, stationen, felder, HALB, MITTE,
		3800, 8000, 10500, 4)

	_deck(k, 2850, HALB - 3800, HALB - 8000,
		DECK, 2900)

	_rahmen(k, DECK, HALB - 5900, 3000, false)
	_container(k, DECK + 285, HALB - 5900,
		3000, 2, "TKM-17")

	_heck(k, HALB, MITTE, 1250, 527, "KARREN")

	for s: float in [-1.0, 1.0]:
		for sl: float in [2800.0, 7850.0]:
			_kralle(k, Vector3(s * 2100, 0, HALB - sl),
				s, 200)

		_steuerduese(k, Vector3(s * 2930, 2460, HALB - 2090), s)
		_steuerduese(k, Vector3(s * 2930, 2510, HALB - 10100), s)

		_luefter(k, Vector3(s * BREITE, 1760, HALB - 2580),
			-s * 90, 1070, 720)

		_bordleitungen(k, BREITE, 1000,
			HALB - 1620, HALB - 10250, s)

		_b(k, Vector3(s * 2917, 1360, HALB - 5830),
			Vector3(68, 122, 8230), GUMMI, 5)

		for i: int in 7:
			_b(k, Vector3(s * 2926, 1360, HALB - 1930 - i * 1300),
				Vector3(98, 155, 86), GRUND, 3)

	# Backbordarm und Steuerbordtrommel sitzen in flachen Einbaunischen.
	_greifarm(k, Vector3(-2740, 1920, HALB - 8890), 90)
	_kabeltrommel(k, Vector3(2830, 2100, HALB - 6820), -90)

	_wartung(k, Vector3(2895, 2120, HALB - 9080),
		-90, "VEKTRA-3")

	_dachdetails(k, 3800, HALB - 2570, 1980, 1930)
	_kettenzug(k, Vector3(-1370, 3790, HALB - 9290))
	_rundum(k, Vector3(1170, 3795, HALB - 10050))
	_strahler(k, Vector3(-458, 3792, HALB - 10200))
	_antenne(k, Vector3(1560, 3790, HALB - 8680), 210)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * BREITE, 2670, HALB - 7270),
			Vector3(0, -s * 90, 0))
		_warnung(k, Vector3(0, 0, -4), 892, 133, 8)
		k.pop()

	# Kurzer, kräftiger Bugschutz.
	_b(k, Vector3(0, 855, -6958),
		Vector3(2370, 131, 136), GUMMI, 12)

	for x: float in [-950.0, 950.0]:
		_b(k, Vector3(x, 875, -6940),
			Vector3(188, 227, 151), BRAUN, 5)


# ---------------------------------------------------------------------------
# Flickkahn
# ---------------------------------------------------------------------------

static func _flickkahn(k: MeshKit) -> void:
	const HALB := 7500.0
	const MITTE := 2000.0
	const BREITE := 3050.0
	const DECK := 630.0

	var stationen: Array = [
		[0.0, 2290.0, 1590.0, 760.0, 0.0],
		[1500.0, 3050.0, 2000.0, 930.0, 0.0],
		[11200.0, 3050.0, 2000.0, 930.0, 0.0],
		[13400.0, 2490.0, 1660.0, 830.0, -180.0],
		[15000.0, 1750.0, 1160.0, 550.0, -290.0],
	]

	var felder: Array = [
		0.0, 1500.0, 2850.0, 4200.0,
		5300.0, 6400.0, 7500.0, 8600.0,
		9900.0, 11200.0, 12300.0, 13400.0, 15000.0,
	]

	_rumpf(k, stationen, felder, HALB, MITTE,
		4200, 8600, 11200, 7)

	_deck(k, 3000, HALB - 4200, HALB - 8600,
		DECK, 3070)

	_rahmen(k, DECK, HALB - 6400, 3000, true)
	_heck(k, HALB, MITTE, 1330, 554, "FLICKKAHN")

	for s: float in [-1.0, 1.0]:
		for sl: float in [3300.0, 8200.0]:
			_kralle(k, Vector3(s * 2280, 0, HALB - sl),
				s, 230)

		_steuerduese(k, Vector3(s * 3080, 2600, HALB - 2260), s)
		_steuerduese(k, Vector3(s * 3080, 2600, HALB - 10800), s)

		_luefter(k, Vector3(s * BREITE, 1810, HALB - 2560),
			-s * 90, 1180, 720)

		_bordleitungen(k, BREITE, 1040,
			HALB - 1740, HALB - 10700, s)

		_b(k, Vector3(s * 3070, 1370, HALB - 6220),
			Vector3(70, 111, 8960), GUMMI, 5)

		for i: int in 8:
			_b(k, Vector3(s * 3079, 1370,
				HALB - 1800 - i * 1240),
				Vector3(95, 151, 81), GRUND, 3)

		# Zwei lose Gurte je Seite, auf das Ladeblech gefallen.
		for sl: float in [5480.0, 7310.0]:
			_loser_gurt(k,
				Vector3(s * 1350, DECK + 220, HALB - sl), s)

	# Schweißarm an der inneren Backbordschiene.
	_schweissarm(k, Vector3(-2800, 2700, HALB - 6400), 90)

	# Schienenkonsolen verbinden den Wagen mit der Bordwand.
	for i: int in 5:
		var z := HALB - 4730 - i * 830

		_b(k, Vector3(-2890, 2680, z),
			Vector3(340, 287, 107), GRUND, 3)

		_stab(k, Vector3(-3000, 2290, z),
			Vector3(-2740, 2680, z), 37, EISEN, 10)

		_bolzen(k, Vector3(-2720, 2690, z), X, 17)

	# An der gegenüberliegenden Bordwand sitzt das Gasflaschenrack.
	_gasrack(k, Vector3(2840, 1740, HALB - 5980), -90)

	_werkzeugbrett(k,
		Vector3(-3040, 2160, HALB - 9580), 90, 1)
	_werkzeugbrett(k,
		Vector3(3040, 2150, HALB - 9580), -90, 0)

	# Flach montierte Zusatzkästen an den Laderaumwänden.
	_wartung(k, Vector3(3045, 2120, HALB - 7670),
		-90, "HBS-19")
	_wartung(k, Vector3(-3045, 2040, HALB - 5140),
		90, "TKM-04")

	# Klemmlampen mit eigenen Konsolen.
	for s: float in [-1.0, 1.0]:
		for sl: float in [4620.0, 8190.0]:
			var p := Vector3(s * 2810, 2920, HALB - sl)
			_b(k, Vector3(s * 2910, 2920, HALB - sl),
				Vector3(302, 151, 164), BRAUN, 4)
			_klemmlampe(k, p, 90 * s)

	_dachdetails(k, 4000, HALB - 2850, 2090, 2020)
	_rundum(k, Vector3(1030, 3995, HALB - 9800))
	_strahler(k, Vector3(-1420, 3990, HALB - 10770))
	_antenne(k, Vector3(1580, 3990, HALB - 9220), 178)

	# Abgeschweißte Reparaturbleche über dem Maschinenraum.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 978, 4003, HALB - 3450),
			Vector3(817, 16, 612), ROST, 2,
			Vector3(0, 7 * s, 0))

		for d: float in [-1.0, 1.0]:
			_naht(k,
				Vector3(s * 978 - 360, 4012, HALB - 3450 + d * 268),
				Vector3(s * 978 + 360, 4012, HALB - 3450 + d * 268),
				8)

	# Markierung der freizuhaltenden Ladefläche.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 1840, DECK + 5, HALB - 6400),
			Vector3(90, 0, 90))
		_warnung(k, Vector3.ZERO, 2580, 143, 19)
		k.pop()

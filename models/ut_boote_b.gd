extends RefCounted

## Kleine Arbeitsboote der Werft, zweite Baureihe.
## Außenmodelle ohne Kabineneinrichtung. Der offene Fahrstand des
## Schleppers gehört zum außen montierten Arbeitsgerät.
## Maße intern in Millimetern, Ausgabe in Metern.
## Ursprung Mitte Rumpfunterkante, Bug -Z, Heck +Z, oben +Y.
## Rumpfhaut 10 mm, Fensterglas 4 mm, Rohrwand 5 mm.
## Statisch ausgearbeitet, ohne ausgeführten Modellcheck.
## Die Schleppersektionen sind nach den angegebenen Außenmaßen entworfen.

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
const BILD := Color("122124")
const LICHT := Color("ffd98a")
const SIGNAL := Color("ff9c36")
const GRUEN := Color("69dab0")
const SEIL := Color("777875")
const HOLZ := Color("986b43")
const DUESE := Color("20292e")
const BLAU := Color("42677d")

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
	Color("9d6039"),
	Color("a84f29"),
	Color("945035"),
	Color("b5723e"),
]

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_boot_greifer",
		"ut_boot_geruest",
		"ut_boot_schlepper",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_boot_greifer":
			_greifer(k)
		"ut_boot_geruest":
			_geruest(k)
		"ut_boot_schlepper":
			_schlepper(k)
		_:
			push_error("Unbekanntes Arbeitsboot: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundkörper und Werkstoffe
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in HAUT or c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER, SEIL]:
		k.mat(c, 0.8, 0.4)
	elif c in [GLAS, GLASHELL, GLASDUNKEL]:
		k.mat(c, 0.24, 0.15)
	elif c in [SCHWARZ, GUMMI, DUESE]:
		k.mat(c, 0.05, 0.81)
	elif c == LICHT:
		k.mat(c, 0.06, 0.23, 1.2)
	elif c == SIGNAL:
		k.mat(c, 0.05, 0.26, 1.05)
	elif c == GRUEN:
		k.mat(c, 0.05, 0.27, 0.47)
	elif c == BILD:
		k.mat(c, 0.14, 0.21)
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
	breite: float,
	tiefe: float,
	c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_stoff(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(Vector3(breite, d.length(), tiefe))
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
	n := 12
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
	n := 10
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_huelse(k, (a + b) * 0.5, d, r, r - 5.0, d.length(), c, n)


static func _rohrzug(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 10
) -> void:
	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var d := (b - a).normalized()
		if i > 0:
			a -= d * 12.0
		if i < punkte.size() - 2:
			b += d * 12.0
		_rohr(k, a, b, r, c, n)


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
	_rad(k, p + d, d, r * 1.34, 8, EISEN, 10)
	_rad(k, p + d * 8, d, r, 15, c, 6, 1)


static func _naht(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r := 7.0
) -> void:
	_stab(k, a, b, r, NAHT, 6)


static func _schelle(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	c := ROST,
	breite := 55.0
) -> void:
	_huelse(k, p, achse, r + 10, r - 2, breite, c, 10)
	_ring(k, p + achse.normalized() * (breite * 0.5 - 2),
		achse, r + 4, 5, NAHT, 10, 5)


## Geschlossener, konvexer Blechkörper.
## Die Rückseite liegt um die angegebene Dicke nach innen versetzt.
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

	var hinten := PackedVector3Array()
	for q: Vector3 in p:
		hinten.push_back(q - n * dicke)

	_stoff(k, c)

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
	c: Color,
	winkel := -5.0
) -> void:
	k.push(p, Vector3(0, 0, winkel))

	var x := w * 0.5
	var y := h * 0.5

	var punkte := PackedVector3Array([
		Vector3(-x, -y, -8),
		Vector3(x * 0.74, -y, -8),
		Vector3(x, -y * 0.62, -8),
		Vector3(x, y, -8),
		Vector3(-x, y, -8),
	])

	_blech(k, punkte, V, 14, c)

	for i: int in punkte.size():
		_naht(k, punkte[i], punkte[(i + 1) % punkte.size()], 6)

	k.pop()


# ---------------------------------------------------------------------------
# Außenhaut, Spanten und Öffnungen
# ---------------------------------------------------------------------------

## Stationen als [Abstand vom Heck, Halbbreite, halbe Höhe, Fase, Versatz Y].
static func _station(stationen: Array, s: float) -> Array:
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


static func _normal(
	a: Vector3,
	b: Vector3,
	c: Vector3,
	mitte: Vector3
) -> Vector3:
	var n := (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - mitte) < 0:
		n = -n
	return n


static func _spant(
	k: MeshKit,
	q: PackedVector3Array,
	offen: bool,
	index: int
) -> void:
	var o := Vector3.ZERO
	for p: Vector3 in q:
		o += p
	o /= 8.0

	for i: int in 8:
		if offen and i in [0, 1, 2]:
			continue

		var a := q[i]
		var b := q[(i + 1) % 8]
		var d := (b - a).normalized()
		var innen := (o - (a + b) * 0.5).normalized()
		var u := a + innen * 4 - d * 13
		var v := b + innen * 4 + d * 13

		_platte(k,
			u + Z * 20,
			v + Z * 20,
			v + innen * 126 + Z * 20,
			u + innen * 126 + Z * 20,
			Z, GRUND if index % 3 == 0 else EISEN, 40)

		_steg(k, u + innen * 106, v + innen * 106,
			36, 76, BRAUN)


static func _hautfeld(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	mitte: Vector3,
	farbe: Color,
	fenster: bool,
	index: int
) -> void:
	var n := _normal(a, b, d, mitte)

	if fenster:
		_platte(k, a, b, c, d, n, farbe, 4)

		_steg(k, a, b, 48, 62, EISEN)
		_steg(k, d, c, 48, 62, EISEN)
		_steg(k, a, d, 54, 59, DUNKEL)
		_steg(k, b, c, 54, 59, DUNKEL)

		if a.distance_to(b) > 2100:
			for t: float in [0.33, 0.67]:
				_steg(k, a.lerp(b, t), d.lerp(c, t),
					47, 57, EISEN)
		return

	_platte(k, a, b, c, d, n, farbe, 10)

	_naht(k, a + n * 2, b + n * 2, 8)
	_stab(k, a - n * 3, d - n * 3, 15, BRAUN, 7)

	if index % 3 == 1:
		_naht(k, a.lerp(b, 0.53) + n * 2,
			d.lerp(c, 0.53) + n * 2, 6)

	if a.distance_to(b) > 850 and a.distance_to(d) > 850:
		for t: float in [0.14, 0.86]:
			var p := a.lerp(b, t).lerp(d.lerp(c, t), 0.08)
			_rad(k, p + n * 3, n, 15, 13, STAHL, 6)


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
		var offen := deck_b > deck_a and sa >= deck_a and sb <= deck_b
		var mitte := Vector3(0, mitte_y, halb - (sa + sb) * 0.5)

		for i: int in 8:
			if offen and i in [0, 1, 2]:
				continue

			var ii := (i + 1) % 8
			var fenster := sa >= glas_ab and i in [0, 1, 2]
			var farbe := _lack(j * 7 + i * 5 + nummer)

			if fenster:
				farbe = GLASHELL if i == 1 else GLAS

			_hautfeld(k, a[i], a[ii], b[ii], b[i],
				mitte, farbe, fenster, i + j + nummer)

			if i in [3, 7] and absf(a[i].x - b[i].x) < 1:
				var s := 1.0 if i == 3 else -1.0
				var w := sb - sa
				var h := absf(a[i].y - a[ii].y)
				var p := (a[i] + a[ii] + b[i] + b[ii]) * 0.25

				k.push(p, Vector3(0, -s * 90, 0))

				if w > 970 and h > 740:
					var px := w * 0.17 * (-1 if j % 2 == 0 else 1)
					var py := h * -0.18

					_flicken(k, Vector3(px, py, -3),
						minf(614, w * 0.41),
						minf(365, h * 0.34),
						_lack(j * 3 + i + 2),
						float((j * 7 + i) % 13) - 6)

					for sx: float in [-1.0, 1.0]:
						for sy: float in [-1.0, 1.0]:
							_bolzen(k, Vector3(
								sx * (w * 0.5 - 75),
								sy * (h * 0.5 - 84), 0
							), V, 12)

					if j % 3 == 0:
						_b(k, Vector3(0, h * 0.29, -5),
							Vector3(w * 0.67, 45, 16), GRUND)

				k.pop()

		_spant(k, a, offen and sa > deck_a, j)

	var heck := _querschnitt(stationen[0], halb, mitte_y)
	var bug := _querschnitt(stationen[-1], halb, mitte_y)

	_spant(k, bug, false, felder.size())
	_schott(k, heck, Z, nummer, false)
	_bugfenster(k, bug)

	if deck_b > deck_a:
		var qa := _querschnitt(_station(stationen, deck_a), halb, mitte_y)
		var qb := _querschnitt(_station(stationen, deck_b), halb, mitte_y)
		_schott(k, qa, V, nummer + 2, true)
		_schott(k, qb, Z, nummer + 4, true)


static func _schott(
	k: MeshKit,
	q: PackedVector3Array,
	n: Vector3,
	nummer: int,
	stege: bool
) -> void:
	var o := Vector3.ZERO
	for p: Vector3 in q:
		o += p
	o /= 8.0

	for i: int in 8:
		_blech(k, PackedVector3Array([
			o, q[i], q[(i + 1) % 8]
		]), n, 10, _lack(i * 3 + nummer))
		_naht(k, o + n * 2, q[i] + n * 2, 7)

	if not stege:
		return

	var w := absf(q[3].x)
	var z := o.z + n.z * 12

	for i: int in range(-3, 4):
		var x := float(i) * w * 0.23
		_b(k, Vector3(x, o.y, z),
			Vector3(64, (q[3].y - q[4].y) + 990, 49), EISEN)

	for y: float in [o.y - 690, o.y + 675]:
		_b(k, Vector3(0, y, z),
			Vector3(w * 1.83, 68, 51), BRAUN)


static func _bugfenster(k: MeshKit, q: PackedVector3Array) -> void:
	var w := absf(q[3].x)
	var z := q[0].z
	var tief := q[4].y
	var hoch := q[3].y
	var unten := tief + (hoch - tief) * 0.18
	var oben := hoch - 64
	var glasw := w - 134

	_platte(k, q[4], q[5], q[6], q[7], V, BRAUN)
	_platte(k, q[0], q[1], q[2], q[3], V, OCKER)

	_b(k, Vector3(0, (tief + unten) * 0.5, z + 5),
		Vector3(w * 2, unten - tief, 10), GRUND)
	_b(k, Vector3(0, (hoch + oben) * 0.5, z + 5),
		Vector3(w * 2, hoch - oben, 10), LACK)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w - 65), (unten + oben) * 0.5, z + 5),
			Vector3(130, oben - unten + 10, 10), BRAUN)

	for i: int in 3:
		var x := (float(i) - 1.0) * glasw * 2.0 / 3.0
		_b(k, Vector3(x, (unten + oben) * 0.5, z + 3),
			Vector3(glasw * 2.0 / 3.0 + 8, oben - unten + 8, 4),
			GLASHELL if i == 1 else GLAS)

	for i: int in 4:
		var x := -glasw + float(i) * glasw * 2.0 / 3.0
		_b(k, Vector3(x, (unten + oben) * 0.5, z - 8),
			Vector3(58, oben - unten + 74, 65), EISEN, 3)

	for y: float in [unten, oben]:
		_b(k, Vector3(0, y, z - 9),
			Vector3(glasw * 2 + 95, 55, 66), DUNKEL, 3)

	_b(k, Vector3(0, oben + 47, z - 35),
		Vector3(glasw * 2 + 146, 18, 123), LACK, 2,
		Vector3(-8, 0, 0))

	_warnung(k, Vector3(0, (q[5].y + tief) * 0.5, z - 4),
		minf(1850, w * 1.45), 102, 14)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * w * 0.57, q[5].y + 122, z - 16),
			Vector3(490, 101, 64), GUMMI, 12)

		_b(k, Vector3(s * w * 0.59, q[1].y - 138, z - 12),
			Vector3(226, 103, 39), EISEN, 4)
		_b(k, Vector3(s * w * 0.59, q[1].y - 138, z - 37),
			Vector3(181, 71, 16), LICHT, 3)

		# Scheibenwischer mit getrenntem Wischerblatt.
		var a := Vector3(s * glasw * 0.29, unten + 15, z - 34)
		var b := Vector3(s * glasw * 0.48, oben - 130, z - 35)

		_rad(k, a, Z, 34, 44, EISEN, 10)
		_stab(k, a, b, 11, STAHL, 7)
		_stab(k, b - X * 217, b + X * 217, 14, GUMMI, 7)


# ---------------------------------------------------------------------------
# Antrieb, Schleppgeschirr, Landekrallen
# ---------------------------------------------------------------------------

static func _triebwerk(
	k: MeshKit,
	p: Vector3,
	r: float,
	laenge: float
) -> void:
	k.push(p)

	_rad(k, Vector3(0, 0, laenge * 0.11), Z,
		r * 1.09, laenge * 0.25, GRUND, 18, 12)
	_rad(k, Vector3(0, 0, laenge * 0.27), Z,
		r, laenge * 0.13, EISEN, 18, 7)

	var profil := PackedVector2Array([
		Vector2(r * 0.67, laenge * 0.30),
		Vector2(r * 0.75, laenge * 0.45),
		Vector2(r * 0.94, laenge * 0.76),
		Vector2(r * 1.03, laenge * 0.95),
		Vector2(r * 1.03, laenge - 10),
		Vector2(r * 0.96, laenge - 10),
		Vector2(r * 0.96, laenge * 0.95),
		Vector2(r * 0.87, laenge * 0.76),
		Vector2(r * 0.68, laenge * 0.45),
		Vector2(r * 0.60, laenge * 0.30),
		Vector2(r * 0.67, laenge * 0.30),
	])

	_stoff(k, STAHL)
	k.push_dir(Vector3.ZERO, Z)
	k.lathe(profil, 24, 35)
	k.pop()

	_rad(k, Vector3(0, 0, laenge * 0.343), Z,
		r * 0.70, 50, DUESE, 18)

	for i: int in 3:
		_ring(k, Vector3(0, 0, laenge * 0.36 + i * 8),
			Z, r * (0.25 + float(i) * 0.16), 16,
			KUPFER if i == 1 else DUNKEL, 18, 6)

	_huelse(k, Vector3(0, 0, laenge - 25),
		Z, r * 1.075, r * 0.95, 50, EISEN, 24)

	for i: int in 12:
		var a := PI * 2.0 * float(i) / 12.0
		var d := Vector3(cos(a), sin(a), 0)

		_stab(k, d * r * 0.90 + Z * laenge * 0.24,
			d * r * 0.87 + Z * laenge * 0.67,
			26, BRAUN if i % 3 == 0 else EISEN, 8)

		_bolzen(k, d * r * 0.99 + Z * laenge * 0.225,
			Z, 17)

	for s: float in [-1.0, 1.0]:
		_leitung(k, PackedVector3Array([
			Vector3(s * r * 0.87, 0, laenge * 0.11),
			Vector3(s * r * 1.13, 0, laenge * 0.25),
			Vector3(s * r * 1.11, -105, laenge * 0.47),
			Vector3(s * r * 0.82, -145, laenge * 0.61),
		]), 28, KUPFER)

	k.pop()


static func _haken(k: MeshKit, p: Vector3, reichweite: float) -> void:
	k.push(p)

	_b(k, Vector3(0, 0, 53),
		Vector3(1010, 689, 130), GRUND, 12)
	_b(k, Vector3(0, 0, 133),
		Vector3(783, 474, 72), BRAUN, 7)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 235, 0, 228),
			Vector3(73, 421, 257), LACK, 5)
		_rad(k, Vector3(s * 241, 0, 287),
			X, 138, 106, EISEN, 14, 4)

		for y: float in [-243.0, 0.0, 243.0]:
			_bolzen(k, Vector3(s * 431, y, 118), Z, 19)

	_rad(k, Vector3(0, 0, 287), X,
		76, 655, STAHL, 14, 4)

	var h := reichweite - 89.0
	_leitung(k, PackedVector3Array([
		Vector3(0, 0, 287),
		Vector3(0, -9, h * 0.57),
		Vector3(0, -138, h * 0.83),
		Vector3(0, -332, h),
		Vector3(0, -531, h * 0.94),
		Vector3(0, -613, h * 0.76),
		Vector3(0, -538, h * 0.58),
		Vector3(0, -395, h * 0.54),
	]), 80, EISEN, 12)

	_stab(k, Vector3(0, -392, h * 0.54),
		Vector3(0, -22, h * 0.60), 21, GELB)

	_rad(k, Vector3(0, -26, h * 0.60),
		X, 36, 198, MESSING, 10)

	for i: int in 8:
		_ring(k, Vector3(-72 + i * 20, -26, h * 0.60),
			X, 39, 7, STAHL, 10, 5)

	for i: int in 9:
		var t := float(i) / 8.0
		var q := Vector3(310 - 128 * t,
			-60 - sin(t * PI) * 239,
			280 + 219 * t)
		_ring(k, q, X if i % 2 == 0 else Z,
			37, 10, SEIL, 10, 5)

	_stab(k, Vector3(183, -58, 489),
		Vector3(0, -52, 489), 18, STAHL)

	k.pop()


static func _steuerduese(
	k: MeshKit,
	p: Vector3,
	s: float
) -> void:
	k.push(p, Vector3(0, -s * 90, 0))

	_b(k, Vector3(0, 0, 21),
		Vector3(557, 452, 95), GRUND, 8)
	_huelse(k, Vector3(0, 0, -53),
		Z, 175, 134, 94, STAHL, 14)
	_rad(k, Vector3(0, 0, -26),
		Z, 137, 32, DUESE, 14)
	_ring(k, Vector3(0, 0, -52), Z,
		100, 13, DUNKEL, 14, 5)

	for x: float in [-217.0, 217.0]:
		for y: float in [-161.0, 161.0]:
			_bolzen(k, Vector3(x, y, -26), V, 14)

	k.pop()


static func _kralle(
	k: MeshKit,
	p: Vector3,
	s: float,
	tiefe: float
) -> void:
	k.push(p)

	_b(k, Vector3(-s * 124, 112, 0),
		Vector3(390, 282, 490), GRUND, 9)
	_rad(k, Vector3(0, 65, 0), Z,
		121, 522, EISEN, 14, 5)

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


# ---------------------------------------------------------------------------
# Außenbeleuchtung und Bordtechnik
# ---------------------------------------------------------------------------

static func _strahler(k: MeshKit, p: Vector3, ry := 0.0) -> void:
	k.push(p, Vector3(0, ry, 0))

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
		Vector3(27, hoehe - 12, 0), 12, STAHL)
	_rad(k, Vector3(27, hoehe - 14, 0), Y,
		17, 28, ROT, 8)
	k.pop()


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


static func _bordleitungen(
	k: MeshKit,
	w: float,
	y: float,
	za: float,
	zb: float,
	s: float
) -> void:
	var anzahl := maxi(3, ceili(absf(za - zb) / 1120.0))

	for j: int in 3:
		var h := y + j * 69
		var x := s * (w + 35)
		var c := KUPFER if j == 1 else GUMMI
		_stab(k, Vector3(x, h, za),
			Vector3(x, h, zb), 22, c, 8)

	for i: int in range(anzahl + 1):
		var z := lerpf(za, zb, float(i) / float(anzahl))

		_b(k, Vector3(s * (w + 24), y + 69, z),
			Vector3(76, 246, 59),
			ROST if i % 4 == 2 else EISEN, 3)

		for dy: float in [-32.0, 174.0]:
			_bolzen(k, Vector3(s * (w + 62), y + dy, z),
				X * s, 9)

	var repair := lerpf(za, zb, 0.43)
	for j: int in 5:
		_rad(k, Vector3(s * (w + 35), y, repair + j * 33),
			Z, 29, 35, SCHWARZ if j != 2 else OCKER, 10)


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


static func _winde(k: MeshKit, p: Vector3, ry := 0.0) -> void:
	k.push(p, Vector3(0, ry, 0))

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

	_rad(k, Vector3(0, 198, 0), X,
		112, 560, DUNKEL, 16)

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


# ---------------------------------------------------------------------------
# Greifer: Dacharm
# ---------------------------------------------------------------------------

static func _arm_sockel(k: MeshKit) -> void:
	_rad(k, Vector3(0, 40, 0), Y,
		635, 100, GRUND, 24, 8)
	_rad(k, Vector3(0, 115, 0), Y,
		565, 78, EISEN, 24, 4)
	_huelse(k, Vector3(0, 184, 0),
		Y, 527, 400, 86, STAHL, 24)
	_rad(k, Vector3(0, 239, 0), Y,
		503, 71, BRAUN, 20, 5)

	for i: int in 16:
		var a := PI * 2.0 * float(i) / 16.0
		var d := Vector3(cos(a), 0, sin(a))
		_bolzen(k, d * 586 + Y * 90, Y, 21)

		if i % 2 == 0:
			_b(k, d * 476 + Y * 284,
				Vector3(106, 71, 79), OCKER, 3,
				Vector3(0, -rad_to_deg(a), 0))

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 294, 479, 0),
			Vector3(116, 454, 556), LACK, 14)

		_rad(k, Vector3(s * 294, 682, 0),
			X, 282, 116, LACK, 16, 6)
		_rad(k, Vector3(s * 361, 682, 0),
			X, 188, 54, EISEN, 16, 3)
		_rad(k, Vector3(s * 397, 682, 0),
			X, 102, 38, STAHL, 12, 3)

		_steg(k, Vector3(s * 297, 271, 309),
			Vector3(s * 297, 666, 90), 106, 89, GRUND)

		_b(k, Vector3(s * 295, 440, -281),
			Vector3(114, 226, 19), ROST, 2)

	_rad(k, Vector3(0, 682, 0), X,
		100, 780, MESSING, 14, 3)

	_b(k, Vector3(0, 344, 366),
		Vector3(460, 249, 159), BRAUN, 7)
	_ring(k, Vector3(0, 355, 429), Z,
		58, 18, STAHL, 12, 6)


static func _arm_ober(k: MeshKit) -> void:
	# Geschweißter Kastenholm mit vier getrennten Wänden.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 211, 1660, 0),
			Vector3(18, 1990, 420), LACK, 3)
		_b(k, Vector3(0, 1660, s * 202),
			Vector3(412, 1990, 18), _lack(3 + int(s)), 3)

		_b(k, Vector3(s * 213, 1640, -187),
			Vector3(47, 1890, 58), GRUND, 3)

		for y: float in [781.0, 1270.0, 1810.0, 2330.0, 2590.0]:
			_b(k, Vector3(s * 218, y, 0),
				Vector3(49, 73, 450), BRAUN, 2)
			_bolzen(k, Vector3(s * 242, y, -145), X * s, 17)
			_bolzen(k, Vector3(s * 242, y, 145), X * s, 17)

	_rad(k, Vector3(0, 682, 0), X,
		209, 456, GRUND, 16, 5)

	for y: float in [856.0, 1570.0, 2240.0, 2601.0]:
		_b(k, Vector3(0, y, 0),
			Vector3(424, 25, 409), EISEN, 2)

	_b(k, Vector3(0, 2563, 0),
		Vector3(510, 213, 528), BRAUN, 10)
	_rad(k, Vector3(0, 2660, 0), Y,
		267, 101, EISEN, 16, 5)

	# Seitlich angeflanschte Hydraulikzylinder.
	for s: float in [-1.0, 1.0]:
		var x := s * 333

		_rad(k, Vector3(x, 1315, 93), Y,
			79, 1060, DUNKEL, 12, 5)
		_rad(k, Vector3(x, 2040, 93), Y,
			49, 481, STAHL, 12, 3)

		for y: float in [854.0, 1770.0, 2262.0]:
			_b(k, Vector3(s * 277, y, 93),
				Vector3(195, 91, 139), GRUND, 4)
			_rad(k, Vector3(x, y, 93),
				Y, 91, 62, BRAUN, 12)

		_leitung(k, PackedVector3Array([
			Vector3(s * 133, 345, 420),
			Vector3(s * 317, 501, 417),
			Vector3(s * 437, 722, 332),
			Vector3(s * 450, 1160, 200),
			Vector3(s * 410, 1594, 165),
			Vector3(s * 333, 1710, 96),
		]), 26, GUMMI)

		_leitung(k, PackedVector3Array([
			Vector3(s * 139, 508, 390),
			Vector3(s * 263, 891, 332),
			Vector3(s * 251, 1650, 259),
			Vector3(s * 248, 2290, 245),
			Vector3(s * 204, 2550, 151),
		]), 18, KUPFER)

	_flicken(k, Vector3(0, 1864, -214),
		320, 455, ROST, -4)
	_schild(k, Vector3(0, 1160, -216),
		"HBS-8", 350, 110)
	_warnung(k, Vector3(0, 2410, -216),
		366, 142, 5)


static func _arm_teleskop(k: MeshKit) -> void:
	_huelse(k, Vector3(0, 3020, 0),
		Y, 207, 183, 726, LACK, 16)
	_huelse(k, Vector3(0, 3565, 0),
		Y, 181, 163, 542, STAHL, 16)
	_huelse(k, Vector3(0, 3970, 0),
		Y, 156, 138, 408, DUNKEL, 16)

	for q: Array in [
		[2673.0, 238.0, 175.0, 95.0, GRUND],
		[3320.0, 234.0, 174.0, 125.0, EISEN],
		[3790.0, 197.0, 150.0, 106.0, BRAUN],
		[4149.0, 184.0, 130.0, 97.0, STAHL],
	]:
		_huelse(k, Vector3(0, q[0], 0),
			Y, q[1], q[2], q[3], q[4], 16)

	for i: int in 8:
		var a := PI * 2.0 * float(i) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		_bolzen(k, d * 207 + Y * 3382, Y, 12)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 159, 2710, 131),
			Vector3(s * 159, 3308, 131), 19, STAHL, 8)

		_leitung(k, PackedVector3Array([
			Vector3(s * 175, 2560, 171),
			Vector3(s * 258, 2840, 195),
			Vector3(s * 271, 3130, 186),
			Vector3(s * 200, 3330, 123),
		]), 22, GUMMI)


static func _arm_kralle(k: MeshKit) -> void:
	_rad(k, Vector3(0, 4182, 0), Y,
		164, 107, EISEN, 16, 3)
	_rad(k, Vector3(0, 4245, 0), Y,
		256, 91, GRUND, 16, 4)
	_rad(k, Vector3(0, 4315, 0), Y,
		304, 92, LACK, 16, 5)
	_rad(k, Vector3(0, 4391, 0), Y,
		202, 90, DUNKEL, 16, 4)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))

		var a := Vector3(0, 4342, -242)
		var b := Vector3(0, 4490, -502)
		var c := Vector3(0, 4273, -707)
		var d := Vector3(0, 4051, -751)
		var e := Vector3(0, 3950, -607)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 80, 4357, -227),
				Vector3(34, 172, 191), BRAUN, 4)

		_rad(k, a, X, 86, 229, STAHL, 12, 3)
		_rad(k, a, X, 41, 254, MESSING, 10)

		_steg(k, a, b, 133, 152, OCKER)
		_steg(k, b, c, 121, 132, LACK)
		_steg(k, c, d, 107, 124, GRUND)
		_steg(k, d, e, 89, 99, EISEN)

		_rad(k, b, X, 60, 170, BRAUN, 12, 3)
		_rad(k, c, X, 64, 158, STAHL, 12, 3)
		_rad(k, d, X, 52, 139, EISEN, 10)

		_stab(k, Vector3(0, 4305, -168),
			Vector3(0, 4375, -493), 49, DUNKEL, 10)
		_stab(k, Vector3(0, 4363, -442),
			Vector3(0, 4290, -666), 27, STAHL, 10)

		_b(k, e, Vector3(125, 61, 154), GUMMI, 5,
			Vector3(-21, 0, 0))

		_b(k, Vector3(0, 4135, -723),
			Vector3(130, 73, 77), GELB, 3)

		k.pop()

	_rad(k, Vector3(0, 4461, 0), Y,
		137, 72, STAHL, 12, 4)
	_rad(k, Vector3(0, 4521, 0), Y,
		81, 58, GRUND, 12, 3)


static func _dacharm(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_arm_sockel(k)
	_arm_ober(k)
	_arm_teleskop(k)
	_arm_kralle(k)
	k.pop()


# ---------------------------------------------------------------------------
# Containerrahmen und vier Hängestützen
# ---------------------------------------------------------------------------

static func _zurrrahmen(
	k: MeshKit,
	p: Vector3,
	lang: float,
	haengend: bool
) -> void:
	k.push(p)

	var h := lang * 0.5
	var n := 5 if lang > 4000 else 3

	for s: float in [-1.0, 1.0]:
		var x := s * 1360

		_b(k, Vector3(x, 86, 0),
			Vector3(133, 172, lang + 164), BRAUN, 3)
		_b(k, Vector3(x, 172, 0),
			Vector3(179, 24, lang + 158), LACK, 2)

		for t: float in [-1.0, 1.0]:
			var q := Vector3(x, 143, t * (h - 51))

			_b(k, q, Vector3(280, 286, 286), GRUND, 5)
			_b(k, q + Vector3(-s * 41, 132, 0),
				Vector3(188, 53, 201), EISEN, 3)

			_rad(k, q + Vector3(-s * 75, 181, 0),
				Y, 39, 104, MESSING, 10)

			_b(k, q + Vector3(-s * 75, 225, 0),
				Vector3(119, 30, 62), STAHL, 3,
				Vector3(0, t * 24, 0))

			_stab(k, q + Vector3(s * 118, 0, 0),
				q + Vector3(s * 200, 102, t * 143),
				18, STAHL, 8)
			_stab(k, q + Vector3(s * 180, 82, t * 122),
				q + Vector3(s * 227, 125, t * 177),
				25, GUMMI, 8)

			if haengend:
				var sx := s * 1500
				var sz := t * 2800

				_b(k, Vector3(sx, 178, sz),
					Vector3(355, 149, 375), BRAUN, 4)

				_rohr(k, Vector3(sx, 207, sz),
					Vector3(sx, 927, sz), 104, LACK, 14)

				_huelse(k, Vector3(sx, 722, sz),
					Y, 113, 99, 290, STAHL, 14)

				_b(k, Vector3(sx, 919, sz),
					Vector3(436, 84, 438), GRUND, 4)

				for dx: float in [-153.0, 153.0]:
					for dz: float in [-153.0, 153.0]:
						_bolzen(k, Vector3(sx + dx, 877, sz + dz),
							-Y, 17)

				_stab(k, Vector3(sx, 292, sz),
					Vector3(sx + s * 306, 930, sz + t * 214),
					52, BRAUN, 10)

				_b(k, Vector3(sx + s * 285, 924, sz + t * 205),
					Vector3(213, 75, 226), EISEN, 3)

				_schelle(k, Vector3(sx, 423, sz),
					Y, 104, ROST, 71)

		for i: int in range(n + 2):
			var z := lerpf(-h + 260, h - 260,
				float(i) / float(n + 1))
			_b(k, Vector3(x, 215, z),
				Vector3(168, 79, 241), GUMMI, 4)
			_b(k, Vector3(x, 256, z),
				Vector3(159, 13, 230), STAHL, 2)

	for i: int in n:
		var z := lerpf(-h, h, float(i) / float(n - 1))
		_b(k, Vector3(0, 78, z),
			Vector3(2740, 156, 124), GRUND, 3)
		_b(k, Vector3(0, 155, z),
			Vector3(2730, 15, 169), EISEN)

		for x: float in [-1130.0, 1130.0]:
			_bolzen(k, Vector3(x, 162, z), Y, 14)

	if haengend:
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(0, 81, s * (h + 64)),
				Vector3(0, 180 if s > 0 else 0, 0))
			_warnung(k, Vector3.ZERO, 2100, 115, 17)
			k.pop()

	k.pop()


static func _ersatzrack(
	k: MeshKit,
	p: Vector3,
	ry: float
) -> void:
	k.push(p, Vector3(0, ry, 0))

	_b(k, Vector3(0, 0, 151),
		Vector3(2140, 1050, 34), GRUND, 4)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1000, 0, 50),
			Vector3(80, 1110, 236), BRAUN, 3)
		_b(k, Vector3(0, s * 487, 50),
			Vector3(2070, 68, 236), EISEN, 3)

	for y: float in [-344.0, -142.0]:
		_rohr(k, Vector3(-944, y, 46),
			Vector3(928, y, 46), 78, ROST, 12)

		for x: float in [-740.0, 680.0]:
			_huelse(k, Vector3(x, y, 46),
				X, 88, 75, 58, STAHL, 12)
			_b(k, Vector3(x, y, 126),
				Vector3(68, 145, 83), GRUND, 2)

	for i: int in 3:
		_b(k, Vector3(-611 + i * 31, 207, 82 - i * 25),
			Vector3(601, 412, 27), _lack(i * 4),
			2, Vector3(0, 0, -3 + i * 3))

	_b(k, Vector3(4, 209, 50),
		Vector3(410, 442, 218), BRAUN, 5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(4, 209 + s * 183, -66),
			Vector3(424, 57, 27), STAHL, 2)

	_rad(k, Vector3(562, 201, 40), Z,
		214, 219, ROST, 16, 5)
	_huelse(k, Vector3(562, 201, -71),
		Z, 187, 105, 46, EISEN, 18)
	_huelse(k, Vector3(562, 201, -91),
		Z, 111, 73, 42, STAHL, 16)

	for x: float in [-803.0, -353.0, 270.0, 809.0]:
		_b(k, Vector3(x, 0, -87),
			Vector3(53, 1014, 13), BAND)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(x, s * 487, 0),
				Vector3(53, 18, 187), BAND)

		_b(k, Vector3(x, 31, -102),
			Vector3(87, 141, 29), EISEN, 3)
		_rad(k, Vector3(x, 31, -121),
			X, 24, 106, MESSING, 8)

	k.pop()


# ---------------------------------------------------------------------------
# Boot 1: Greifer
# ---------------------------------------------------------------------------

static func _greifer(k: MeshKit) -> void:
	const HALB := 9000.0
	const MITTE := 2000.0
	const BREITE := 3300.0

	var stationen: Array = [
		[0.0, 2500.0, 1700.0, 800.0, 0.0],
		[1600.0, 3300.0, 2000.0, 1000.0, 0.0],
		[14000.0, 3300.0, 2000.0, 1000.0, 0.0],
		[16600.0, 2600.0, 1600.0, 800.0, -200.0],
		[18000.0, 1800.0, 1100.0, 600.0, -300.0],
	]

	var felder: Array = [
		0.0, 1600.0, 3100.0, 4600.0,
		6100.0, 7600.0, 9100.0, 10600.0,
		12100.0, 13600.0, 14000.0, 15300.0,
		16600.0, 18000.0,
	]

	_rumpf(k, stationen, felder, HALB, MITTE,
		0, 0, 14000, 3)

	for s: float in [-1.0, 1.0]:
		_triebwerk(k, Vector3(s * 1510, 2050, HALB),
			611, 1900)

		_luefter(k, Vector3(s * BREITE, 1960, HALB - 2770),
			-s * 90, 1550, 730)

		_bordleitungen(k, BREITE, 1150,
			HALB - 1810, HALB - 13700, s)

		for sl: float in [2600.0, 13400.0]:
			_steuerduese(k,
				Vector3(s * 3330, 2630, HALB - sl), s)

		for sl: float in [3600.0, 13500.0]:
			_kralle(k, Vector3(s * 2240, 0, HALB - sl),
				s, 300)

		_b(k, Vector3(s * 3320, 1505, HALB - 7790),
			Vector3(74, 127, 11400), GUMMI, 5)

		for i: int in 9:
			_b(k, Vector3(s * 3330, 1505, HALB - 2180 - i * 1400),
				Vector3(104, 151, 91), BRAUN, 3)

		k.push(Vector3(s * BREITE, 2670, HALB - 10450),
			Vector3(0, -s * 90, 0))
		_warnung(k, Vector3(0, 0, -5), 1480, 132, 12)
		k.pop()

	_haken(k, Vector3(0, 1650, HALB), 1070)

	k.push(Vector3(0, 2870, HALB), Vector3(0, 180, 0))
	_schild(k, Vector3(0, 0, -4), "GREIFER", 1640, 256)
	k.pop()

	# Leerer, nach unten zugänglicher Zurrrahmen.
	_zurrrahmen(k, Vector3(0, -950, HALB - 8000), 6000, true)

	# Druckplatten unter dem exzentrisch montierten Arm.
	_b(k, Vector3(-1200, 3990, HALB - 7400),
		Vector3(1650, 39, 1750), GRUND, 4)

	for x: float in [-1780.0, -620.0]:
		_b(k, Vector3(x, 4004, HALB - 7400),
			Vector3(132, 49, 2260), BRAUN, 3)
		for dz: float in [-952.0, 952.0]:
			_bolzen(k, Vector3(x, 4028, HALB - 7400 + dz),
				Y, 21)

	_dacharm(k, Vector3(-1200, 4000, HALB - 7400))

	# Außen liegende Hydraulikleitungen vom Mast zum Maschinenraum.
	for i: int in 3:
		var x := -895.0 + float(i) * 101.0
		_leitung(k, PackedVector3Array([
			Vector3(-1210 + i * 95, 4190, HALB - 6910),
			Vector3(x, 4080, HALB - 6400),
			Vector3(x, 4044, HALB - 5200),
			Vector3(x, 4044, HALB - 3560),
			Vector3(x + 190, 4000, HALB - 3300),
		]), 29, GUMMI if i != 1 else KUPFER)

	for sl: float in [3700.0, 4800.0, 5900.0]:
		_b(k, Vector3(-794, 4029, HALB - sl),
			Vector3(405, 86, 75), EISEN, 3)
		for x: float in [-965.0, -625.0]:
			_bolzen(k, Vector3(x, 4072, HALB - sl), Y, 12)

	_ersatzrack(k, Vector3(3360, 2080, HALB - 8000), -90)
	_wartung(k, Vector3(-3297, 2130, HALB - 6770),
		90, "HBS-36")
	_wartung(k, Vector3(3297, 2040, HALB - 11900),
		-90, "TKM-17")

	_b(k, Vector3(1880, 3997, HALB - 12400),
		Vector3(1080, 54, 808), BRAUN, 4)
	_winde(k, Vector3(1830, 4012, HALB - 12400), 90)

	_rundum(k, Vector3(-1910, 3995, HALB - 3000))
	_strahler(k, Vector3(0, 3992, HALB - 13700))
	_antenne(k, Vector3(1650, 3990, HALB - 4410), 1140)

	# Leiter an der Backbordseite des Armsockels.
	for z: float in [875.0, 1475.0]:
		_rohr(k, Vector3(-3365, 1050, z),
			Vector3(-3365, 3160, z), 31, OCKER)

		for y: float in [1250.0, 2110.0, 2870.0]:
			_b(k, Vector3(-3325, y, z),
				Vector3(113, 84, 75), GRUND, 2)

	for i: int in 8:
		var y := 1150.0 + i * 272
		_stab(k, Vector3(-3365, y, 877),
			Vector3(-3365, y, 1473), 24, STAHL, 8)

	# Seilabweiser um die oberen Leiterenden.
	for z: float in [875.0, 1475.0]:
		_rohrzug(k, PackedVector3Array([
			Vector3(-3365, 3050, z),
			Vector3(-3460, 3190, z),
			Vector3(-3460, 3340, z),
			Vector3(-3270, 3435, z),
			Vector3(-2980, 3300, z),
		]), 40, LACK, 10)


# ---------------------------------------------------------------------------
# Gerüstkahn: Ladeboden, Instrumentencontainer und Gitter
# ---------------------------------------------------------------------------

static func _ladeboden(
	k: MeshKit,
	w: float,
	za: float,
	zb: float,
	y: float
) -> void:
	var lang := absf(zb - za)
	var z0 := minf(za, zb)
	var n := ceili(lang / 950.0)
	var feld := lang / float(n)

	for i: int in n:
		var z := z0 + (float(i) + 0.5) * feld

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * w * 0.5, y - 5, z),
				Vector3(w, 10, feld),
				_lack(i * 3 + int(s) + 4))

		_b(k, Vector3(0, y - 65, z - feld * 0.5),
			Vector3(w * 2 + 15, 135, 85), EISEN, 2)

		for x: float in [-2000.0, 0.0, 2000.0]:
			_bolzen(k, Vector3(x, y, z - feld * 0.5 + 36),
				Y, 12)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w - 118), y - 78, (za + zb) * 0.5),
			Vector3(145, 180, lang + 35), BRAUN, 3)

		for i: int in range(n + 1):
			var z := z0 + i * feld
			_b(k, Vector3(s * (w - 86), y + 95, z),
				Vector3(181, 210, 89), GRUND, 2)


static func _instrumentencontainer(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	const W := 1300.0
	const H := 2600.0
	const T := 1500.0

	# Boden und Dach in jeweils vier einzelnen Platten.
	for i: int in 4:
		var z := -1125.0 + i * 750.0
		_b(k, Vector3(0, 5, z),
			Vector3(2590, 10, 750), BRAUN)
		_b(k, Vector3(0, H - 5, z),
			Vector3(2590, 10, 750), _lack(i * 3 + 1))

	for i: int in 13:
		var z := -1380.0 + i * 230
		_b(k, Vector3(0, H - 3, z),
			Vector3(2450, 27, 45), OCKER, 2)

	for s: float in [-1.0, 1.0]:
		var x := s * 1250

		for t: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 1300, t * 1450),
				Vector3(100, 2600, 100), GRUND, 4)

			for y: float in [65.0, 2535.0]:
				_b(k, Vector3(x, y, t * 1450),
					Vector3(125, 130, 125), EISEN, 5)
				_rad(k, Vector3(x + s * 62, y, t * 1450),
					X, 25, 12, DUNKEL, 10)

		for y: float in [47.0, 2553.0]:
			_b(k, Vector3(s * 1254, y, 0),
				Vector3(92, 94, 3000), BRAUN, 3)

		# Seitenhaut mit ausgespartem, dreiteiligem Sichtstreifen.
		_b(k, Vector3(x, 475, 0),
			Vector3(10, 950, 2900), LACK)
		_b(k, Vector3(x, 2230, 0),
			Vector3(10, 740, 2900), _lack(6 + int(s)))

		for t: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 1405, t * 1320),
				Vector3(10, 920, 260), BRAUN)

		for i: int in 3:
			var z := -790.0 + i * 790
			_b(k, Vector3(x, 1405, z),
				Vector3(4, 926, 796), GLASDUNKEL if i == 1 else GLAS)

		for z: float in [-1185.0, -395.0, 395.0, 1185.0]:
			_b(k, Vector3(s * 1265, 1405, z),
				Vector3(72, 981, 62), EISEN, 3)

		for y: float in [945.0, 1865.0]:
			_b(k, Vector3(s * 1265, y, 0),
				Vector3(72, 61, 2450), DUNKEL, 3)

		for i: int in 14:
			var z := -1365.0 + i * 210
			for y: float in [487.0, 2214.0]:
				var hoehe := 824.0 if y < 1000 else 614.0
				_b(k, Vector3(s * 1272, y, z),
					Vector3(49, hoehe, 33), _lack(i + 1))

		# Stirnseiten mit schweren Blechrahmen und Servicetüren.
		k.push(Vector3(0, 0, s * T),
			Vector3(0, 180 if s > 0 else 0, 0))

		for t: float in [-1.0, 1.0]:
			_b(k, Vector3(t * 622, 1300, 5),
				Vector3(1244, 2520, 10), _lack(2 + int(t) + int(s)))

			for j: int in 5:
				_b(k, Vector3(t * (172 + j * 218), 1300, -10),
					Vector3(63, 2180, 29), LACK, 2)

			_stab(k, Vector3(t * 357, 127, -45),
				Vector3(t * 357, 2473, -45), 21, STAHL, 10)

			for y: float in [251.0, 1230.0, 2320.0]:
				_b(k, Vector3(t * 357, y, -29),
					Vector3(119, 73, 77), EISEN, 3)

			_stab(k, Vector3(t * 357, 1100, -45),
				Vector3(t * 657, 1100, -68), 17, STAHL)

		_b(k, Vector3(0, 2117, -46),
			Vector3(1070, 388, 78), GRUND, 4)
		_schild(k, Vector3(0, 2117, -89), "VEKTRA-6", 970, 215)
		_warnung(k, Vector3(0, 261, -34), 1907, 133, 15)

		k.pop()

	# Vier schmale Gurte mit Ratschen über dem Container.
	for i: int in 4:
		var z := -1185.0 + i * 790

		_b(k, Vector3(0, 2617, z),
			Vector3(2650, 9, 64), BAND)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 1320, 1300, z),
				Vector3(9, 2634, 64), BAND)

			_b(k, Vector3(s * 1320, 89, z),
				Vector3(62, 212, 91), BRAUN, 2)
			_ring(k, Vector3(s * 1340, 9, z),
				Z, 43, 12, STAHL, 12, 6)

		_b(k, Vector3(74, 2632, z),
			Vector3(247, 30, 109), EISEN, 3)
		_rad(k, Vector3(19, 2665, z),
			Z, 36, 129, MESSING, 10)
		_steg(k, Vector3(19, 2665, z),
			Vector3(236, 2736, z), 37, 47, STAHL)
		_b(k, Vector3(228, 2731, z),
			Vector3(94, 42, 94), GUMMI, 4)

	k.pop()


static func _geruestseite(k: MeshKit, s: float) -> void:
	var x := s * 2580.0
	var innen := s * 1930.0
	var aussen := s * 2950.0

	# Vier Stationen bilden drei getrennte, diagonal ausgesteifte Felder.
	var zwerte: Array[float] = [-1850.0, 50.0, 1950.0, 3850.0]

	for z: float in zwerte:
		for dx: float in [innen, aussen]:
			_b(k, Vector3(dx, 592, z),
				Vector3(245, 42, 240), GRUND, 4)
			_rohr(k, Vector3(dx, 586, z),
				Vector3(dx, 3910, z), 41, LACK, 10)

			for y: float in [705.0, 2060.0, 3650.0]:
				_schelle(k, Vector3(dx, y, z), Y, 41,
					ROST if y == 2060 else EISEN, 61)

			for dz: float in [-79.0, 79.0]:
				_bolzen(k, Vector3(dx, 613, z + dz), Y, 12)

		for y: float in [671.0, 2025.0, 3650.0, 3890.0]:
			_rohr(k, Vector3(innen, y, z),
				Vector3(aussen, y, z), 34, BRAUN, 9)

		_rohr(k, Vector3(innen, 696, z),
			Vector3(aussen, 2019, z), 31, OCKER, 8)

	for i: int in 3:
		var za := zwerte[i]
		var zb := zwerte[i + 1]
		var z := (za + zb) * 0.5

		for dx: float in [innen, aussen]:
			for y: float in [696.0, 2060.0, 3650.0, 3890.0]:
				_rohr(k, Vector3(dx, y, za),
					Vector3(dx, y, zb), 35, BRAUN, 8)

		_rohr(k, Vector3(aussen, 723, za),
			Vector3(aussen, 2035, zb), 30, LACK, 8)
		_rohr(k, Vector3(aussen, 2035, za),
			Vector3(aussen, 723, zb), 30, OCKER, 8)

		_rohr(k, Vector3(aussen, 2080, za),
			Vector3(aussen, 3635, zb), 30, ROST, 8)
		_rohr(k, Vector3(aussen, 3635, za),
			Vector3(aussen, 2080, zb), 30, BRAUN, 8)

		_b(k, Vector3(aussen, 1380, z),
			Vector3(101, 171, 183), GRUND, 3)
		_bolzen(k, Vector3(aussen + s * 52, 1380, z),
			X * s, 22)

		# Offener Gitterrost als Wartungssteg.
		for j: int in 9:
			var px := lerpf(innen, aussen, float(j) / 8.0)
			_b(k, Vector3(px, 2090, z),
				Vector3(20, 35, 1915), EISEN)

		for j: int in 13:
			var pz := za + 45 + j * 150
			_b(k, Vector3((innen + aussen) * 0.5, 2110, pz),
				Vector3(1030, 16, 22), STAHL)

		# Dachrost und aufgesetzte Blechränder.
		for j: int in 8:
			var px := lerpf(innen, aussen, float(j) / 7.0)
			_b(k, Vector3(px, 3914, z),
				Vector3(23, 38, 1910), BRAUN)

		for j: int in 12:
			var pz := za + 70 + j * 160
			_b(k, Vector3((innen + aussen) * 0.5, 3935, pz),
				Vector3(1040, 16, 24), EISEN)

		if i == 1:
			_b(k, Vector3(x, 3951, z),
				Vector3(626, 18, 1450), ROST, 2)

	# Eine krumme, nachträglich eingesetzte Geländerstrebe.
	_rohrzug(k, PackedVector3Array([
		Vector3(aussen, 2870, -1850),
		Vector3(aussen, 2870, 50),
		Vector3(aussen - s * 39, 2810, 970),
		Vector3(aussen, 2870, 1950),
		Vector3(aussen, 2870, 3850),
	]), 31, OCKER, 8)

	for z: float in zwerte:
		_schelle(k, Vector3(aussen, 2870, z), Y, 41,
			ROST, 52)


static func _dachgitter(k: MeshKit) -> void:
	for z: float in [-1850.0, 50.0, 1950.0, 3850.0]:
		_rohr(k, Vector3(-2950, 3890, z),
			Vector3(2950, 3890, z), 42, LACK, 10)

	for x: float in [-1770.0, -900.0, 0.0, 900.0, 1770.0]:
		_rohr(k, Vector3(x, 3890, -1850),
			Vector3(x, 3890, 3850), 33, EISEN, 8)

	for i: int in 21:
		var x := -1830.0 + i * 183
		_stab(k, Vector3(x, 3925, -1850),
			Vector3(x, 3925, 3850), 10, EISEN, 6)

	for i: int in 32:
		var z := -1790.0 + i * 180
		_stab(k, Vector3(-1940, 3938, z),
			Vector3(1940, 3938, z), 10, STAHL, 6)

	# Ein Blechflicken ersetzt einen Teil des Dachrosts.
	_b(k, Vector3(-884, 3948, 2184),
		Vector3(861, 14, 620), GRUND, 2,
		Vector3(0, 5, 0))

	_naht(k, Vector3(-1268, 3953, 1920),
		Vector3(-531, 3953, 1857), 7)


static func _leiter(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	for s: float in [-1.0, 1.0]:
		var x := s * 217
		_rohr(k, Vector3(x, 0, 0),
			Vector3(x, 3320, 0), 33, LACK, 10)

		for y: float in [140.0, 1630.0, 3250.0]:
			_b(k, Vector3(x, y, 85),
				Vector3(78, 115, 184), BRAUN, 3)
			_schelle(k, Vector3(x, y, 0),
				Y, 33, ROST, 46)

	for i: int in 12:
		var y := 162.0 + i * 274
		_stab(k, Vector3(-217, y, 0),
			Vector3(217, y, 0), 25,
			STAHL if i == 5 else EISEN, 8)

	for y: float in [2530.0, 3120.0]:
		_rohrzug(k, PackedVector3Array([
			Vector3(-215, y, 0),
			Vector3(-291, y, -164),
			Vector3(-226, y, -371),
			Vector3(226, y, -371),
			Vector3(291, y, -164),
			Vector3(215, y, 0),
		]), 30, OCKER, 8)

	k.pop()


static func _trommel(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_b(k, Vector3(0, 25, 0),
		Vector3(804, 62, 675), GRUND, 5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 284, 217, 0),
			Vector3(64, 401, 348), BRAUN, 4)
		_rad(k, Vector3(s * 227, 292, 0),
			X, 278, 38, LACK, 16, 4)
		_rad(k, Vector3(s * 320, 292, 0),
			X, 76, 114, STAHL, 12)

	_rad(k, Vector3(0, 292, 0),
		X, 168, 487, EISEN, 16)

	for i: int in 10:
		_ring(k, Vector3(-180 + i * 40, 292, 0),
			X, 191, 23, GUMMI, 16, 6)

	_stab(k, Vector3(362, 292, 0),
		Vector3(362, 403, 161), 18, EISEN)
	_rad(k, Vector3(400, 403, 161),
		X, 27, 108, GUMMI, 10)

	_leitung(k, PackedVector3Array([
		Vector3(143, 226, -177),
		Vector3(162, 107, -308),
		Vector3(17, 45, -438),
		Vector3(-229, 22, -398),
		Vector3(-329, 15, -261),
	]), 21, GUMMI)

	k.pop()


static func _monitorarm(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_b(k, Vector3(0, 0, 0),
		Vector3(266, 327, 104), GRUND, 4)
	_rad(k, Vector3(0, 0, -88), Y,
		95, 251, EISEN, 12, 3)

	_steg(k, Vector3(0, 0, -88),
		Vector3(-321, 83, -419), 88, 94, LACK)
	_rad(k, Vector3(-321, 83, -419),
		Y, 78, 159, BRAUN, 12, 3)
	_steg(k, Vector3(-321, 83, -419),
		Vector3(-128, 178, -696), 71, 77, EISEN)

	_leitung(k, PackedVector3Array([
		Vector3(22, -111, -21),
		Vector3(-165, -145, -212),
		Vector3(-353, -47, -417),
		Vector3(-241, 21, -621),
		Vector3(-128, 125, -693),
	]), 18, GUMMI)

	_b(k, Vector3(-128, 178, -757),
		Vector3(630, 448, 247), BRAUN, 18)
	_b(k, Vector3(-128, 178, -893),
		Vector3(663, 475, 52), LACK, 8)
	_b(k, Vector3(-128, 201, -923),
		Vector3(546, 327, 14), BILD, 4)

	for i: int in 7:
		var w := 208.0 + float((i * 73) % 244)
		_b(k, Vector3(-373 + w * 0.5, 316 - i * 37, -932),
			Vector3(w, 7, 6), GRUEN)

	for i: int in 5:
		_rad(k, Vector3(-340 + i * 92, -7, -923),
			Z, 15, 22, MESSING if i == 4 else EISEN, 8)

	k.pop()


# ---------------------------------------------------------------------------
# Boot 2: Gerüstkahn
# ---------------------------------------------------------------------------

static func _geruest(k: MeshKit) -> void:
	const HALB := 6000.0
	const MITTE := 1900.0
	const BREITE := 3100.0
	const DECK := 570.0

	var stationen: Array = [
		[0.0, 2400.0, 1600.0, 800.0, 0.0],
		[1600.0, 3100.0, 1900.0, 900.0, 0.0],
		[8400.0, 3100.0, 1900.0, 900.0, 0.0],
		[10400.0, 2500.0, 1500.0, 800.0, -200.0],
		[12000.0, 1700.0, 1100.0, 500.0, -300.0],
	]

	var felder: Array = [
		0.0, 1600.0, 1800.0, 3100.0,
		4400.0, 5800.0, 7200.0, 8200.0,
		8400.0, 9400.0, 10400.0, 12000.0,
	]

	_rumpf(k, stationen, felder, HALB, MITTE,
		1800, 8200, 8400, 6)

	_ladeboden(k, 3000, 4200, -2200, DECK)
	_zurrrahmen(k, Vector3(0, DECK, 1000), 3000, false)
	_instrumentencontainer(k, Vector3(0, DECK + 260, 1000))

	for s: float in [-1.0, 1.0]:
		_triebwerk(k, Vector3(s * 1250, 1820, HALB),
			537, 1400)

		_geruestseite(k, s)

		_steuerduese(k, Vector3(s * 3100, 2310, HALB - 2130), s)
		_steuerduese(k, Vector3(s * 3100, 2280, HALB - 7930), s)

		_bordleitungen(k, BREITE, 1040,
			HALB - 1840, HALB - 8030, s)

		for sl: float in [2600.0, 7540.0]:
			_kralle(k, Vector3(s * 2110, 0, HALB - sl),
				s, 300)

		# Rohrabschluss der offenen Bordkante.
		_rohr(k, Vector3(s * 3070, 2840, -2180),
			Vector3(s * 3070, 2840, 4180), 51, BRAUN, 10)

		for i: int in 5:
			var z := -2050.0 + i * 1510
			_b(k, Vector3(s * 3010, 2840, z),
				Vector3(200, 119, 94), GRUND, 3)

		k.push(Vector3(s * 3100, 2100, 1220),
			Vector3(0, -s * 90, 0))
		_warnung(k, Vector3(0, 0, -4), 1120, 125, 10)
		k.pop()

	_dachgitter(k)

	_leiter(k, Vector3(2250, 580, -2015))

	# Montagepodeste der beiden Handaggregate.
	_b(k, Vector3(2490, 3650, 2600),
		Vector3(1070, 46, 829), BRAUN, 4)
	_b(k, Vector3(-2490, 3300, -1500),
		Vector3(1050, 44, 874), GRUND, 4)

	for x: float in [-2900.0, -2070.0]:
		_stab(k, Vector3(x, 3300, -1210),
			Vector3(x, 3650, -1850), 35, STAHL, 8)
		_stab(k, Vector3(x, 3300, -1810),
			Vector3(x, 3650, -1850), 35, BRAUN, 8)

	for x: float in [2050.0, 2920.0]:
		_stab(k, Vector3(x, 3650, 2350),
			Vector3(x, 3890, 1950), 34, EISEN, 8)

	_winde(k, Vector3(2460, 3665, 2600), 0)
	_trommel(k, Vector3(-2480, 3314, -1500))

	# Vier Arbeitsleuchten mit eigenen, verschraubten Konsolen.
	for q: Vector3 in [
		Vector3(-2580, 3990, 3850),
		Vector3(2580, 3990, -1850),
		Vector3(-2580, 3990, 50),
		Vector3(2580, 3990, 1950),
	]:
		_b(k, q - Y * 31,
			Vector3(452, 66, 375), GRUND, 3)
		_strahler(k, q, 32.0 if q.x < 0 else -32.0)

	_monitorarm(k, Vector3(-1940, 2700, -1850))

	# Halteplatte des Monitorarms am senkrechten Rohr.
	_b(k, Vector3(-1930, 2700, -1821),
		Vector3(216, 412, 118), BRAUN, 3)

	_b(k, Vector3(0, 3790, -2290),
		Vector3(470, 76, 370), EISEN, 3)
	_rundum(k, Vector3(0, 3815, -2290))

	_antenne(k, Vector3(1460, 3790, -2260), 510)

	_haken(k, Vector3(0, 1630, HALB), 813)

	k.push(Vector3(0, 2730, HALB), Vector3(0, 180, 0))
	_schild(k, Vector3(0, 0, -4), "GERUEST", 1510, 238)
	k.pop()


# ---------------------------------------------------------------------------
# Schlepper: offenes achteckiges Tragwerk
# ---------------------------------------------------------------------------

static func _skelett(k: MeshKit) -> void:
	var stationen: Array = [
		[0.0, 1950.0, 860.0, 425.0, 0.0],
		[1100.0, 2440.0, 920.0, 460.0, 0.0],
		[10100.0, 2440.0, 920.0, 460.0, 0.0],
		[12400.0, 2140.0, 880.0, 450.0, 50.0],
		[14000.0, 1420.0, 710.0, 330.0, 70.0],
	]

	var felder: Array = [
		0.0, 1100.0, 2400.0, 3700.0,
		5000.0, 6300.0, 7600.0, 8900.0,
		10100.0, 11250.0, 12400.0, 14000.0,
	]

	var quer: Array[PackedVector3Array] = []

	for i: int in felder.size():
		var s := float(felder[i])
		var q := _querschnitt(_station(stationen, s), 7000, 920)
		quer.push_back(q)

		# Offene Ringrahmen aus acht Einzelprofilen.
		for j: int in 8:
			var a := q[j]
			var b := q[(j + 1) % 8]
			var mitte := Vector3(0, 920, a.z)
			var innen := (mitte - (a + b) * 0.5).normalized()
			var d := (b - a).normalized()

			var u := a + innen * 15 - d * 12
			var v := b + innen * 15 + d * 12

			_platte(k,
				u + Z * 31, v + Z * 31,
				v + innen * 148 + Z * 31,
				u + innen * 148 + Z * 31,
				Z, _lack(i + j * 3), 62)

			_steg(k, u + innen * 118, v + innen * 118,
				43, 100, EISEN)

		# Breite untere Querträger verbinden die beiden Kielholme.
		var keel_y := q[5].y
		var w := absf(q[5].x)

		_b(k, Vector3(0, keel_y + 84, q[5].z),
			Vector3(w * 2 + 45, 168, 135), BRAUN, 3)

		for x: float in [-950.0, 950.0]:
			_b(k, Vector3(x, keel_y + 117, q[5].z),
				Vector3(181, 229, 158), GRUND, 3)

	for i: int in range(quer.size() - 1):
		var a := quer[i]
		var b := quer[i + 1]
		var z := (a[0].z + b[0].z) * 0.5
		var o := Vector3(0, 920, z)

		for j: int in 8:
			var u := a[j]
			var v := b[j]
			var farbe := _lack(i * 5 + j * 3)

			var innen_a := (Vector3(0, 920, u.z) - u).normalized()
			var innen_b := (Vector3(0, 920, v.z) - v).normalized()

			_rohr(k, u + innen_a * 60,
				v + innen_b * 60, 58, farbe, 10)

			# Ein zweiter, dünner Blechgurt ist seitlich angeschweißt.
			var j2 := (j + 1) % 8
			var a2 := a[j2]
			var b2 := b[j2]
			var n := _normal(u, a2, v, o)

			var fu := minf(0.25, 155.0 / u.distance_to(a2))
			var fv := minf(0.25, 155.0 / v.distance_to(b2))

			_platte(k, u, u.lerp(a2, fu), v.lerp(b2, fv), v,
				n, farbe)

			# Nur Bug, Heck, Kiel und einzelne Reparaturfelder sind beplankt.
			var deckt := i == 0 or i >= 9 or j == 5
			if j in [3, 7] and i in [1, 4, 7]:
				deckt = true
			if j in [4, 6] and i % 3 == 1:
				deckt = true

			if deckt:
				_platte(k, u.lerp(a2, fu), a2, b2, v.lerp(b2, fv),
					n, _lack(i * 7 + j + 2))

				_naht(k, u.lerp(a2, fu) + n * 2,
					v.lerp(b2, fv) + n * 2, 8)

			elif j in [3, 7]:
				_rohr(k, u + innen_a * 53,
					b2 + (Vector3(0, 920, b2.z) - b2).normalized() * 53,
					39, BRAUN, 8)

				if i % 2 == 0:
					_rohr(k, a2 + (Vector3(0, 920, a2.z) - a2).normalized() * 53,
						v + innen_b * 53, 33, OCKER, 8)

		for s: float in [-1.0, 1.0]:
			var y0 := a[5].y + 116
			var y1 := b[5].y + 116

			_steg(k, Vector3(s * 950, y0, a[5].z),
				Vector3(s * 950, y1, b[5].z),
				146, 173, GRUND)

			# Durchlaufende Kabel und Leitungen in den offenen Feldern.
			for j: int in 2:
				var x := s * (1190 + j * 90)
				var h := 269.0 + j * 63

				_stab(k, Vector3(x, y0 + h, a[5].z),
					Vector3(x, y1 + h, b[5].z), 26,
					GUMMI if j == 0 else KUPFER, 8)

			_b(k, Vector3(s * 1179, y0 + 163, a[5].z),
				Vector3(362, 374, 85), BRAUN, 3)

	_schott(k, quer[0], Z, 1, false)
	_schott(k, quer[-1], V, 6, false)


# ---------------------------------------------------------------------------
# Leere Containerwiege
# ---------------------------------------------------------------------------

static func _wiege(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	for s: float in [-1.0, 1.0]:
		var x := s * 1140

		_rohr(k, Vector3(x, 91, -3000),
			Vector3(x, 91, 3000), 60, BRAUN, 12)

		_b(k, Vector3(x, 140, 0),
			Vector3(174, 28, 5990), LACK, 3)

		for t: float in [-1.0, 1.0]:
			var z := t * 2860

			_b(k, Vector3(s * 1255, 166, z),
				Vector3(281, 315, 232), GRUND, 4)
			_b(k, Vector3(s * 1285, 361, z),
				Vector3(92, 252, 206), LACK, 3,
				Vector3(0, 0, -s * 19))

			_rad(k, Vector3(s * 1340, 211, z),
				X, 38, 152, MESSING, 10, 2)

			_b(k, Vector3(s * 1255, 322, z),
				Vector3(161, 41, 243), GUMMI, 3)

			_stab(k, Vector3(s * 1391, 211, z),
				Vector3(s * 1505, 348, z + t * 119),
				19, STAHL)
			_stab(k, Vector3(s * 1491, 332, z + t * 101),
				Vector3(s * 1539, 389, z + t * 156),
				26, GUMMI)

		for i: int in 6:
			var z := -2670.0 + i * 1068
			_schelle(k, Vector3(x, 91, z),
				Z, 60, ROST if i == 3 else EISEN, 65)

	for i: int in 5:
		var z := -2800.0 + i * 1400

		_rohrzug(k, PackedVector3Array([
			Vector3(-1370, 320, z),
			Vector3(-1310, 150, z),
			Vector3(-1090, 80, z),
			Vector3(1090, 80, z),
			Vector3(1310, 150, z),
			Vector3(1370, 320, z),
		]), 48, _lack(i * 3), 10)

		_b(k, Vector3(0, 39, z),
			Vector3(2590, 84, 153), BRAUN, 3)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 1090, 177, z),
				Vector3(319, 57, 248), GUMMI, 3)
			_b(k, Vector3(s * 1090, 121, z),
				Vector3(301, 80, 239), EISEN, 3)

			_bolzen(k, Vector3(s * 1180, 205, z - 75), Y, 14)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 89, s * 2876),
			Vector3(0, 180 if s > 0 else 0, 0))
		_warnung(k, Vector3.ZERO, 1940, 126, 16)
		k.pop()

	k.pop()


static func _gurt_lose(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p)

	_b(k, Vector3.ZERO,
		Vector3(123, 123, 196), GRUND, 3)
	_ring(k, Vector3(s * 60, 8, 0),
		Z, 52, 14, STAHL, 12, 6)

	_b(k, Vector3(s * 112, -45, 0),
		Vector3(157, 77, 117), BRAUN, 3)
	_rad(k, Vector3(s * 154, -45, 0),
		Z, 39, 148, MESSING, 10)

	var punkte := PackedVector3Array([
		Vector3(s * 129, -50, 0),
		Vector3(s * 205, -120, 0),
		Vector3(s * 232, -278, 0),
		Vector3(s * 248, -542, 0),
		Vector3(s * 299, -835, 0),
		Vector3(s * 361, -1008, 0),
		Vector3(s * 469, -1132, 0),
		Vector3(s * 582, -1128, 0),
		Vector3(s * 674, -1036, 0),
		Vector3(s * 643, -831, 0),
		Vector3(s * 540, -594, 0),
		Vector3(s * 494, -399, 0),
	])

	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var d := (b - a).normalized()
		var n := Vector3(-d.y, d.x, 0)

		_platte(k, a - d * 7 - Z * 34,
			b + d * 7 - Z * 34,
			b + d * 7 + Z * 34,
			a - d * 7 + Z * 34,
			n, BAND, 7)

	_ring(k, punkte[-1], Z, 43, 12, STAHL, 12, 6)

	_stab(k, Vector3(s * 117, -32, 0),
		Vector3(s * 225, 70, 0), 19, STAHL)
	_rad(k, Vector3(s * 225, 70, 0),
		Z, 22, 130, GUMMI, 8)

	k.pop()


# ---------------------------------------------------------------------------
# Offener Fahrstand
# ---------------------------------------------------------------------------

static func _fahrstand(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_b(k, Vector3(0, 19, 0),
		Vector3(1720, 49, 1900), BRAUN, 5)

	for s: float in [-1.0, 1.0]:
		var x := s * 759

		_rohrzug(k, PackedVector3Array([
			Vector3(x, 35, 820),
			Vector3(x, 1780, 820),
			Vector3(x, 1940, 658),
			Vector3(x, 1940, -587),
			Vector3(x, 1780, -786),
			Vector3(x, 696, -821),
			Vector3(x, 35, -821),
		]), 47, LACK, 10)

		for z: float in [-821.0, 820.0]:
			_b(k, Vector3(x, 69, z),
				Vector3(174, 104, 174), GRUND, 3)

			for dx: float in [-51.0, 51.0]:
				_bolzen(k, Vector3(x + dx, 121, z), Y, 12)

		_rohr(k, Vector3(x, 403, -813),
			Vector3(x, 403, 816), 34, BRAUN)
		_rohr(k, Vector3(x, 448, 812),
			Vector3(x, 1560, 104), 35, OCKER)

		_b(k, Vector3(x, 229, 0),
			Vector3(20, 373, 1570), _lack(4 + int(s)))

		_b(k, Vector3(x, 636, 561),
			Vector3(69, 75, 582), EISEN, 3)

		_schelle(k, Vector3(x, 1325, 820),
			Y, 47, ROST, 68)

	for z: float in [-586.0, 0.0, 658.0]:
		_rohr(k, Vector3(-759, 1940, z),
			Vector3(759, 1940, z), 42, BRAUN, 10)

	for i: int in 13:
		var x := -690.0 + i * 115
		_stab(k, Vector3(x, 1968, -615),
			Vector3(x, 1968, 683), 12, EISEN, 6)

	for i: int in 12:
		var z := -571.0 + i * 109
		_stab(k, Vector3(-759, 1982, z),
			Vector3(759, 1982, z), 10, STAHL, 6)

	# Windabweiser und einzelne Drähte der Frontscheibe.
	_b(k, Vector3(0, 364, -814),
		Vector3(1510, 643, 14), LACK, 2)
	_b(k, Vector3(0, 706, -824),
		Vector3(1566, 73, 92), GRUND, 3)

	_rohr(k, Vector3(-751, 1745, -789),
		Vector3(751, 1745, -789), 34, EISEN)

	for i: int in 15:
		var x := -705.0 + i * 100
		_stab(k, Vector3(x, 713, -818),
			Vector3(x, 1747, -789), 6, EISEN, 5)

	for i: int in 11:
		var t := float(i) / 10.0
		var y := lerpf(745, 1728, t)
		var z := lerpf(-814, -789, t)
		_stab(k, Vector3(-751, y, z),
			Vector3(751, y, z), 6, STAHL, 5)

	_warnung(k, Vector3(0, 575, -824), 1260, 113, 11)
	_schild(k, Vector3(0, 256, -824), "TKM-5", 671, 164)

	# Außen montierte Sitzschale mit fünf Gurtteilen.
	_rad(k, Vector3(0, 216, 133), Y,
		139, 362, EISEN, 14, 5)
	_rad(k, Vector3(0, 61, 133), Y,
		253, 54, GRUND, 16, 3)
	_b(k, Vector3(0, 421, 128),
		Vector3(673, 103, 677), BRAUN, 12)
	_b(k, Vector3(0, 491, 128),
		Vector3(628, 105, 617), GUMMI, 26)

	_b(k, Vector3(0, 852, 414),
		Vector3(681, 867, 108), GRUND, 14,
		Vector3(9, 0, 0))
	_b(k, Vector3(0, 865, 341),
		Vector3(626, 806, 104), GUMMI, 24,
		Vector3(9, 0, 0))

	_b(k, Vector3(0, 1328, 484),
		Vector3(445, 217, 158), GUMMI, 23)

	for s: float in [-1.0, 1.0]:
		_steg(k, Vector3(s * 207, 1215, 342),
			Vector3(s * 65, 642, 208), 62, 26, BAND)
		_steg(k, Vector3(s * 307, 540, 97),
			Vector3(s * 65, 642, 208), 61, 26, BAND)

		_b(k, Vector3(s * 355, 661, 146),
			Vector3(88, 70, 394), GUMMI, 8)
		_b(k, Vector3(s * 355, 557, 236),
			Vector3(56, 205, 64), EISEN, 3)

	_steg(k, Vector3(0, 508, -147),
		Vector3(0, 640, 210), 59, 24, BAND)
	_rad(k, Vector3(0, 634, 195),
		Z, 86, 70, EISEN, 12, 3)
	_rad(k, Vector3(0, 634, 153),
		Z, 51, 25, ROT, 10)

	# Klappbares Schaltpult mit Steuerhörnern.
	_stab(k, Vector3(-746, 777, -495),
		Vector3(746, 777, -495), 41, EISEN, 10)

	_b(k, Vector3(0, 828, -490),
		Vector3(1040, 157, 356), BRAUN, 9,
		Vector3(-13, 0, 0))

	for i: int in 9:
		var x := -401.0 + i * 100
		_rad(k, Vector3(x, 917, -448), Y,
			21, 45, EISEN, 8)
		_rad(k, Vector3(x, 945, -448), Y,
			17, 19, ROT if i == 0 else GELB, 8)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 398, 875, -388),
			Vector3(s * 408, 1131, -308), 23, STAHL)
		_stab(k, Vector3(s * 403, 1030, -339),
			Vector3(s * 410, 1154, -301), 34, GUMMI)

	_b(k, Vector3(0, 988, -570),
		Vector3(404, 215, 83), DUNKEL, 5)
	_b(k, Vector3(0, 990, -523),
		Vector3(345, 168, 14), BILD, 3)

	for i: int in 4:
		_b(k, Vector3(-30, 1040 - i * 35, -513),
			Vector3(228 - i * 21, 8, 6), GRUEN)

	k.pop()


# ---------------------------------------------------------------------------
# Werkzeug für das offene Boot
# ---------------------------------------------------------------------------

static func _werkzeugkiste(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_b(k, Vector3(0, 16, 0),
		Vector3(1200, 32, 600), GRUND, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 587, 262, 0),
			Vector3(26, 502, 595), LACK, 3)
		_b(k, Vector3(0, 262, s * 287),
			Vector3(1168, 502, 26), _lack(4 + int(s)), 3)

		_b(k, Vector3(s * 574, 486, 0),
			Vector3(61, 59, 606), EISEN, 3)

		_stab(k, Vector3(s * 594, 227, -120),
			Vector3(s * 649, 227, -120), 16, STAHL)
		_stab(k, Vector3(s * 594, 227, 120),
			Vector3(s * 649, 227, 120), 16, STAHL)
		_stab(k, Vector3(s * 649, 227, -120),
			Vector3(s * 649, 227, 120), 18, GUMMI)

	_b(k, Vector3(0, 260, 0),
		Vector3(1160, 18, 565), BRAUN)
	_b(k, Vector3(0, 127, -311),
		Vector3(1071, 196, 39), ROST, 3)
	_b(k, Vector3(0, 132, -341),
		Vector3(366, 39, 42), STAHL, 3)

	_b(k, Vector3(0, 510, 0),
		Vector3(1200, 28, 607), LACK, 3)
	_b(k, Vector3(0, 535, 0),
		Vector3(1074, 36, 448), BRAUN, 3)

	for x: float in [-428.0, 428.0]:
		_rad(k, Vector3(x, 502, 288),
			X, 27, 175, STAHL, 10)
		_b(k, Vector3(x, 443, -303),
			Vector3(79, 161, 41), MESSING, 3)

	_flicken(k, Vector3(-279, 341, -301),
		310, 134, GRUND, -4)
	_schild(k, Vector3(231, 356, -304),
		"HBS-9", 399, 123)

	_warnung(k, Vector3(0, 487, -307),
		706, 52, 9)

	k.pop()


static func _werkzeugbrett(
	k: MeshKit,
	p: Vector3,
	ry: float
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

		for y: float in [-49.0, 154.0]:
			_b(k, Vector3(x, y, -36),
				Vector3(100, 43, 45), EISEN, 3)

		if i == 3:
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

			_rad(k, Vector3(x, 86, -57),
				Z, 32, 47, MESSING, 10)

	_schild(k, Vector3(-410, 411, -25),
		"HBS-7", 387, 95)
	_warnung(k, Vector3(420, -409, -25), 434, 74, 7)

	k.pop()


# ---------------------------------------------------------------------------
# Boot 3: Schlepper
# ---------------------------------------------------------------------------

static func _schlepper(k: MeshKit) -> void:
	const HALB := 7000.0

	_skelett(k)

	# Zwei kleine Antriebsglocken am offenen Heckrahmen.
	for s: float in [-1.0, 1.0]:
		_triebwerk(k, Vector3(s * 1190, 937, HALB),
			479, 900)

		_luefter(k, Vector3(s * 2440, 940, 5270),
			-s * 90, 1030, 570)

		for z: float in [4780.0, -2440.0]:
			_b(k, Vector3(s * 2460, 978, z),
				Vector3(226, 556, 721), GRUND, 5)
			_steuerduese(k, Vector3(s * 2600, 978, z), s)

		for z: float in [4450.0, -2650.0]:
			_kralle(k, Vector3(s * 1790, 0, z), s, 300)

		# Leitungen unter dem seitlichen Scheuerschutz.
		for j: int in 3:
			_stab(k, Vector3(s * 2367, 594 + j * 72, 5785),
				Vector3(s * 2367, 594 + j * 72, -3030),
				25, KUPFER if j == 1 else GUMMI, 8)

		for j: int in 8:
			var z := 5780.0 - j * 1230.0
			_b(k, Vector3(s * 2372, 666, z),
				Vector3(141, 261, 79), BRAUN, 3)

			_stab(k, Vector3(s * 2372, 602, z),
				Vector3(s * 2070, 244, z),
				35, EISEN, 8)

		_b(k, Vector3(s * 2465, 1207, 1290),
			Vector3(88, 145, 8480), GUMMI, 6)

		for j: int in 7:
			var z := 5300.0 - j * 1310
			_b(k, Vector3(s * 2423, 1207, z),
				Vector3(194, 187, 104), GRUND, 3)

	# Frei sichtbare, leere Wiege hinter dem Fahrstand.
	for i: int in 6:
		var z := 5300.0 - i * 1200
		_b(k, Vector3(0, 1790, z),
			Vector3(4150, 127, 195), BRAUN, 3)

		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(s * 1950, 1770, z),
				Vector3(s * 2110, 1310, z),
				48, ROST, 10)
			_bolzen(k, Vector3(s * 1280, 1853, z), Y, 17)

	_wiege(k, Vector3(0, 1840, 2300))

	for s: float in [-1.0, 1.0]:
		for z: float in [4240.0, 280.0]:
			_gurt_lose(k, Vector3(s * 1310, 2040, z), s)

	# Heckbock mit Schutzplatte und verstärkten Anlenkungen.
	_b(k, Vector3(0, 974, 7005),
		Vector3(1200, 947, 51), BRAUN, 5)

	_haken(k, Vector3(0, 1040, 7020), 852)

	k.push(Vector3(0, 1564, 7000), Vector3(0, 180, 0))
	_b(k, Vector3(0, 0, -9),
		Vector3(1850, 291, 35), GRUND, 4)
	_schild(k, Vector3(0, 0, -29),
		"SCHLEPPER", 1730, 225)
	k.pop()

	# Erhöhter Bugsteg mit schmalem Zugang zum offenen Fahrstand.
	for z: float in [-5320.0, -4340.0, -3360.0]:
		_b(k, Vector3(0, 1830, z),
			Vector3(3340, 119, 157), GRUND, 3)

		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(s * 1560, 1820, z),
				Vector3(s * 1210, 1280, z), 58, EISEN, 10)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 740, 2020, -4380),
			Vector3(140, 357, 2310), BRAUN, 5)

		for z: float in [-5290.0, -3420.0]:
			_b(k, Vector3(s * 740, 2050, z),
				Vector3(242, 438, 147), GRUND, 3)
			_bolzen(k, Vector3(s * 740, 2269, z), Y, 16)

	_b(k, Vector3(0, 2191, -4380),
		Vector3(2120, 36, 2330), EISEN, 3)

	_fahrstand(k, Vector3(0, 2200, -4380))

	# Seitlicher Werkzeugsteg und Werkzeugkiste.
	_b(k, Vector3(1530, 1894, -2680),
		Vector3(1570, 42, 1050), BRAUN, 4)

	for z: float in [-3050.0, -2310.0]:
		_stab(k, Vector3(2070, 1885, z),
			Vector3(2220, 1210, z), 44, EISEN, 8)
		_b(k, Vector3(1180, 1837, z),
			Vector3(250, 133, 135), GRUND, 3)

	_werkzeugkiste(k, Vector3(1480, 1908, -2680))

	# Werkzeugbrett außen an der Backbordseite.
	_b(k, Vector3(-2370, 1350, -1870),
		Vector3(174, 1240, 1710), BRAUN, 4)

	for z: float in [-2500.0, -1240.0]:
		_stab(k, Vector3(-2320, 1770, z),
			Vector3(-1740, 1810, z), 38, EISEN, 8)

	_werkzeugbrett(k, Vector3(-2470, 1380, -1870), 90)

	# Sichtbare Schleppwinde auf dem hinteren Querträger.
	_b(k, Vector3(0, 1807, 6080),
		Vector3(1310, 142, 925), GRUND, 5)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 515, 1810, 6060),
			Vector3(s * 795, 1260, 6300), 53, BRAUN, 10)

	_winde(k, Vector3(0, 1867, 6080), 180)

	# Schutzbügel der Winde.
	_rohrzug(k, PackedVector3Array([
		Vector3(-690, 1840, 6360),
		Vector3(-690, 2290, 6360),
		Vector3(-545, 2420, 6360),
		Vector3(545, 2420, 6360),
		Vector3(690, 2290, 6360),
		Vector3(690, 1840, 6360),
	]), 38, OCKER, 10)

	# Leuchten der offenen Kanzel.
	_b(k, Vector3(-665, 4150, -3860),
		Vector3(346, 91, 342), GRUND, 3)
	_b(k, Vector3(665, 4150, -3860),
		Vector3(346, 91, 342), BRAUN, 3)

	# Seitlich am Käfig befestigte, tiefer gesetzte Arbeitslampen.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 815, 3890, -4910),
			Vector3(260, 66, 278), GRUND, 4)
		_stab(k, Vector3(s * 750, 3920, -4910),
			Vector3(s * 750, 4090, -4950), 36, BRAUN)
		_strahler(k, Vector3(s * 816, 3908, -4910),
			-s * 22)

	_b(k, Vector3(0, 3993, -3745),
		Vector3(380, 69, 279), BRAUN, 3)
	_stab(k, Vector3(0, 3983, -3745),
		Vector3(0, 4135, -3722), 33, EISEN)
	_rundum(k, Vector3(0, 4015, -3745))

	_antenne(k, Vector3(-665, 4185, -3860), 115)

	# Handläufe des seitlichen Zugangs.
	for s: float in [-1.0, 1.0]:
		_rohrzug(k, PackedVector3Array([
			Vector3(s * 1450, 1810, -5150),
			Vector3(s * 1450, 2350, -5150),
			Vector3(s * 1450, 2470, -4990),
			Vector3(s * 1450, 2470, -3590),
			Vector3(s * 1450, 2350, -3430),
			Vector3(s * 1450, 1810, -3430),
		]), 33, OCKER, 9)

		for z: float in [-5150.0, -3430.0]:
			_b(k, Vector3(s * 1450, 1840, z),
				Vector3(185, 87, 185), GRUND, 3)
			_schelle(k, Vector3(s * 1450, 1930, z),
				Y, 33, ROST, 54)

	# Verschraubter Rammschutz am kurzen Bug.
	_b(k, Vector3(0, 919, -7018),
		Vector3(2420, 190, 76), GUMMI, 12)

	for x: float in [-1010.0, -510.0, 510.0, 1010.0]:
		_b(k, Vector3(x, 922, -7035),
			Vector3(127, 262, 91), BRAUN, 4)
		_bolzen(k, Vector3(x, 922, -7080), V, 18)

	_warnung(k, Vector3(0, 1300, -7005), 1820, 129, 15)

extends RefCounted

## ASTERION — ZIVILE RAUMFAHRT
## Gegründet 2174 in den Orbitalwerften von Nereis.
##
## Leitidee:
## Ein Raumschiff soll sich so selbstverständlich bewegen lassen
## wie ein Segelboot und so angenehm bewohnen wie ein gutes Haus.
##
## Werbespruch: „Die Entfernung gehört Ihnen.“
##
## Designsprache in sechs Stichworten:
## Perlweiß · Facetten · Wabenhaut · Lichtfugen · Glasgitter · Linsenantrieb
##
## Modellfamilie der Nachtschwalbe:
## A11  Mauersegler       — persönlicher Expresskurier
## A36  Sommerwind        — Familien-Reisegleiter
## A28  Lastenschwalbe    — ziviler Containertransporter
## R15  Rotkehlchen       — Rennsegler der offenen Regattaklasse
##
## Alle Maße in Metern. +Y oben, Bug nach -Z.
## Ursprung jeweils mittig an der Rumpfunterkante.
## Außenmodelle mit getrennten Schalen, Profilen und Beschlägen.
## Die endgültigen Dreieckszahlen und MeshKit-Aufrufe sind im
## Projekt zu prüfen. Dieses Skript wurde nicht ausgeführt.


# ---------------------------------------------------------------------------
# Farb- und Materialfamilie
# ---------------------------------------------------------------------------

const PERL := Color("f4f4f0")
const ELFEN := Color("e8e4d8")
const NEBEL := Color("e6e9e9")
const HELL := Color("c9ced0")
const SILBER := Color("b8c2c8")
const CHROM := Color("d9dde0")
const GOLD := Color("c9a45a")
const TITAN := Color("73818b")
const GRAPHIT := Color("39454e")
const FUGE := Color("2a2f33")
const SCHWARZ := Color("182027")
const KERAMIK := Color("626e77")
const GLAS := Color("a5c8cc")
const GLAS_BLAU := Color("779da9")
const GLAS_DUNKEL := Color("416571")
const LICHT := Color("4a9fd8")
const CYAN := Color("62e4ed")
const EIS := Color("bdefff")
const ROT := Color("c8402e")
const ROTHELL := Color("e86450")
const GUMMI := Color("242c32")
const KUPFER := Color("b68a62")
const BAND := Color("566b7a")
const HOLZ := Color("b98a5a")
const ABS_A := Color("e4e8e8")
const ABS_B := Color("e9eceb")
const ABS_C := Color("dfe5e6")
const ABS_D := Color("edf0ee")

const BLECH := 0.010
const GLASDICKE := 0.004
const SEITEN := [-1.0, 1.0]


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_boot_kurier",
		"lx_boot_gleiter",
		"lx_boot_lastenschwalbe",
		"lx_boot_regatta",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"lx_boot_kurier":
			_kurier(k)
		"lx_boot_gleiter":
			_gleiter(k)
		"lx_boot_lastenschwalbe":
			_lastenschwalbe(k)
		"lx_boot_regatta":
			_regatta(k)
		_:
			push_error("Unbekanntes ASTERION-Modell: " + id)

	return k


# ---------------------------------------------------------------------------
# Gemeinsame geometrische Grundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [CHROM, GOLD, TITAN, SILBER, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GLAS, GLAS_BLAU, GLAS_DUNKEL]:
		k.mat(c, 0.18, 0.12)
	elif c in [LICHT, CYAN, EIS, ROTHELL]:
		k.mat(c, 0.04, 0.15)
	elif c in [ABS_A, ABS_B, ABS_C, ABS_D]:
		k.mat(c, 0.04, 0.86)
	elif c in [GUMMI, FUGE, SCHWARZ, BAND]:
		k.mat(c, 0.04, 0.79)
	elif c in [KERAMIK, GRAPHIT]:
		k.mat(c, 0.23, 0.65)
	elif c == HOLZ:
		k.mat(c, 0.04, 0.54)
	elif c == ROT:
		k.mat(c, 0.14, 0.35)
	else:
		k.mat(c, 0.13, 0.39)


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
	n := 16,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse.normalized())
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

	if d.length_squared() < 0.0000001:
		return

	_rad(k, (a + b) * 0.5, d, r, d.length() + 0.010, c, n)


static func _profilstab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	h: float,
	t: float,
	c: Color,
	ref := Vector3.UP
) -> void:
	var d := b - a

	if d.length_squared() < 0.0000001:
		return

	var x := d.normalized()
	var z := x.cross(ref)

	if z.length_squared() < 0.00001:
		z = x.cross(Vector3.BACK)

	if z.length_squared() < 0.00001:
		z = x.cross(Vector3.RIGHT)

	z = z.normalized()
	var y := z.cross(x).normalized()

	_stoff(k, c)
	k.push_x(Transform3D(Basis(x, y, z), (a + b) * 0.5))
	k.box(Vector3(d.length() + 0.010, h, t), 0.0)
	k.pop()


static func _dreieck(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	dicke: float,
	farbe: Color
) -> void:
	var ab := b - a
	var ac := c - a
	var n := ab.cross(ac)

	if ab.length_squared() < 0.00000001:
		return

	if n.length_squared() < 0.0000000001:
		return

	var x := ab.normalized()
	var z := n.normalized()
	var y := z.cross(x).normalized()

	var poly := PackedVector2Array([
		Vector2.ZERO,
		Vector2(ab.length(), 0.0),
		Vector2(ac.dot(x), ac.dot(y)),
	])

	_stoff(k, farbe)
	k.push_x(Transform3D(Basis(x, y, z), a))
	k.extrude(poly, dicke, 0.0)
	k.pop()


static func _haut(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	farbe: Color,
	dicke := BLECH
) -> void:
	_dreieck(k, a, b, c, dicke, farbe)
	_dreieck(k, a, c, d, dicke, farbe)


static func _rand(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	r: float,
	farbe: Color
) -> void:
	_stab(k, a, b, r, farbe, 6)
	_stab(k, b, c, r, farbe, 6)
	_stab(k, c, d, r, farbe, 6)
	_stab(k, d, a, r, farbe, 6)


static func _ellipse(
	k: MeshKit,
	mitte: Vector3,
	u: Vector3,
	v: Vector3,
	rx: float,
	ry: float,
	r: float,
	c: Color,
	n := 32
) -> void:
	for i: int in n:
		var a := TAU * float(i) / float(n)
		var b := TAU * float(i + 1) / float(n)

		var p := mitte + u * (cos(a) * rx) + v * (sin(a) * ry)
		var q := mitte + u * (cos(b) * rx) + v * (sin(b) * ry)

		_stab(k, p, q, r, c, 6)


static func _farbe(i: int) -> Color:
	var pal: Array[Color] = [
		PERL, NEBEL, PERL, ELFEN, NEBEL, PERL, PERL, HELL,
	]
	return pal[posmod(i, pal.size())]


static func _absorber(i: int) -> Color:
	var pal: Array[Color] = [
		ABS_A, ABS_B, ABS_A, ABS_C,
		ABS_B, ABS_D, ABS_A, ABS_B,
	]
	return pal[posmod(i, pal.size())]


## Eine flache, geschlossene Absorberfliese.
static func _wabe(
	k: MeshKit,
	p: Vector3,
	u: Vector3,
	v: Vector3,
	r: float,
	farbe: Color
) -> void:
	var x := u.normalized()
	var n := v.cross(x).normalized()

	if n.y < 0.0:
		n = -n

	var y := n.cross(x).normalized()
	var poly := PackedVector2Array()

	for i: int in 6:
		var a := TAU * float(i) / 6.0
		poly.push_back(Vector2(cos(a), sin(a)) * r)

	_stoff(k, farbe)
	k.push_x(Transform3D(Basis(x, y, n), p + n * 0.006))
	k.extrude(poly, 0.012, 0.0)
	k.pop()


# ---------------------------------------------------------------------------
# Rumpfbaukasten
#
# Stationen enthalten:
# z, Halbbreite, Unterkante, Dachhöhe, relative Dachbreite.
# Die Kontur hat zwölf Kanten mit getrennten Schulterfacetten.
# ---------------------------------------------------------------------------

static func _schnitt(plan: Array, z: float) -> Array:
	if z <= float(plan[0][0]):
		return plan[0]

	for i: int in range(plan.size() - 1):
		var a: Array = plan[i]
		var b: Array = plan[i + 1]

		if z > float(b[0]):
			continue

		var t := inverse_lerp(float(a[0]), float(b[0]), z)
		var erg: Array = []

		for j: int in a.size():
			erg.push_back(lerpf(float(a[j]), float(b[j]), t))

		return erg

	return plan[-1]


static func _querschnitt(
	plan: Array,
	z: float,
	x0: float
) -> PackedVector3Array:
	var q := _schnitt(plan, z)

	var w := float(q[1])
	var y := float(q[2])
	var h := float(q[3]) - y
	var d := w * float(q[4])

	return PackedVector3Array([
		Vector3(x0, y + h, z),
		Vector3(x0 + d, y + h, z),
		Vector3(x0 + w * 0.91, y + h * 0.82, z),
		Vector3(x0 + w, y + h * 0.69, z),
		Vector3(x0 + w, y + h * 0.29, z),
		Vector3(x0 + w * 0.69, y, z),
		Vector3(x0, y, z),
		Vector3(x0 - w * 0.69, y, z),
		Vector3(x0 - w, y + h * 0.29, z),
		Vector3(x0 - w, y + h * 0.69, z),
		Vector3(x0 - w * 0.91, y + h * 0.82, z),
		Vector3(x0 - d, y + h, z),
	])


static func _rumpf(
	k: MeshKit,
	plan: Array,
	x0: float,
	akzent: Color,
	glasfelder: Array,
	fensterfelder: Array
) -> void:
	for i: int in range(plan.size() - 1):
		var za := float(plan[i][0])
		var zb := float(plan[i + 1][0])
		var a := _querschnitt(plan, za, x0)
		var b := _querschnitt(plan, zb, x0)

		for j: int in 12:
			var m := (j + 1) % 12

			if i in glasfelder and j in [0, 11]:
				continue

			if i in fensterfelder and j in [3, 8]:
				continue

			var farbe := _farbe(i * 5 + j * 3)

			if j in [4, 5, 6, 7]:
				farbe = HELL if (i + j) % 3 == 0 else NEBEL

			if j in [0, 11]:
				farbe = SILBER

			_haut(k, a[j], a[m], b[m], b[j], farbe)

		# Längsträger entlang der Schulter.
		for j: int in [2, 3, 4, 8, 9, 10]:
			_stab(k, a[j], b[j], 0.018, TITAN, 6)

		# Lichtlinien laufen exakt entlang der oberen Knickkante.
		for j: int in [2, 10]:
			var hoch := Vector3.UP * 0.012
			_stab(k, a[j] + hoch, b[j] + hoch, 0.011, akzent, 8)

		if i in fensterfelder:
			for s: float in SEITEN:
				_seitenglas(k, plan, x0, s, za, zb, akzent)

	# Spanten bleiben über die gesamte Rumpflänge erhalten.
	for i: int in range(1, plan.size()):
		var z := float(plan[i][0])
		var rand := _querschnitt(plan, z, x0)
		var mitte := Vector3(x0, (rand[0].y + rand[6].y) * 0.5, z)

		for j: int in 12:
			var m := (j + 1) % 12
			var a := rand[j].move_toward(mitte, 0.018)
			var b := rand[m].move_toward(mitte, 0.018)

			_profilstab(k, a, b, 0.047, 0.036, SILBER, Vector3.BACK)

	# Bug- und Heckschotten.
	for index: int in [0, plan.size() - 1]:
		var z := float(plan[index][0])
		var rand := _querschnitt(plan, z, x0)
		var mitte := Vector3(x0, (rand[0].y + rand[6].y) * 0.5, z)

		for j: int in 12:
			_dreieck(
				k, mitte, rand[j], rand[(j + 1) % 12],
				BLECH, PERL if index == 0 else GRAPHIT
			)


static func _seitenglas(
	k: MeshKit,
	plan: Array,
	x0: float,
	s: float,
	za: float,
	zb: float,
	akzent: Color
) -> void:
	var j := 3 if s > 0.0 else 9
	var m := 4 if s > 0.0 else 8

	var a := _querschnitt(plan, za, x0)
	var b := _querschnitt(plan, zb, x0)

	var unten_a := a[m]
	var unten_b := b[m]
	var oben_a := a[j]
	var oben_b := b[j]

	var fuss_a := unten_a.lerp(oben_a, 0.19)
	var fuss_b := unten_b.lerp(oben_b, 0.19)
	var kopf_a := unten_a.lerp(oben_a, 0.91)
	var kopf_b := unten_b.lerp(oben_b, 0.91)

	_haut(k, unten_a, unten_b, fuss_b, fuss_a, PERL)
	_haut(k, kopf_a, kopf_b, oben_b, oben_a, NEBEL)

	var anzahl := maxi(4, ceili((zb - za) / 0.38))

	for i: int in anzahl:
		var u := float(i) / float(anzahl)
		var v := float(i + 1) / float(anzahl)

		var p := fuss_a.lerp(fuss_b, u)
		var q := fuss_a.lerp(fuss_b, v)
		var r := kopf_a.lerp(kopf_b, v)
		var t := kopf_a.lerp(kopf_b, u)

		_haut(k, p, q, r, t,
			GLAS_DUNKEL if i % 4 == 0 else GLAS_BLAU,
			GLASDICKE)

		_stab(k, p, t, 0.006 if i % 3 else 0.015, TITAN, 6)

	for i: int in 4:
		var t := float(i) / 3.0
		_stab(
			k, fuss_a.lerp(kopf_a, t), fuss_b.lerp(kopf_b, t),
			0.015 if i in [0, 3] else 0.005, CHROM, 6
		)

	_stab(k, fuss_b, kopf_b, 0.015, TITAN, 6)

	var versatz := Vector3(s * 0.008, -0.010, 0)
	_stab(k, fuss_a + versatz, fuss_b + versatz, 0.008, akzent, 6)


# ---------------------------------------------------------------------------
# Hauben und Panoramadächer
# ---------------------------------------------------------------------------

static func _glaspunkt(
	plan: Array,
	x0: float,
	za: float,
	zb: float,
	z: float,
	u: float,
	woelbung: float
) -> Vector3:
	var q := _schnitt(plan, z)
	var breite := float(q[1]) * float(q[4])
	var dach := float(q[3])
	var t := clampf(inverse_lerp(za, zb, z), 0.0, 1.0)

	var bogen := sin(PI * t) * (1.0 - u * u)
	return Vector3(x0 + breite * u, dach + woelbung * bogen, z)


static func _haube(
	k: MeshKit,
	plan: Array,
	x0: float,
	za: float,
	zb: float,
	woelbung: float,
	nx: int,
	nz: int,
	akzent: Color
) -> void:
	for j: int in nz:
		var z0 := lerpf(za, zb, float(j) / float(nz))
		var z1 := lerpf(za, zb, float(j + 1) / float(nz))

		for i: int in nx:
			var u0 := lerpf(-1.0, 1.0, float(i) / float(nx))
			var u1 := lerpf(-1.0, 1.0, float(i + 1) / float(nx))

			var a := _glaspunkt(plan, x0, za, zb, z0, u0, woelbung)
			var b := _glaspunkt(plan, x0, za, zb, z0, u1, woelbung)
			var c := _glaspunkt(plan, x0, za, zb, z1, u1, woelbung)
			var d := _glaspunkt(plan, x0, za, zb, z1, u0, woelbung)

			var farbe := GLAS_BLAU

			if i == 0 or i == nx - 1 or j == 0:
				farbe = GLAS_DUNKEL
			elif absf((u0 + u1) * 0.5) < 0.34:
				farbe = GLAS

			_haut(k, a, b, c, d, farbe, GLASDICKE)

			var r := 0.013 if i % 4 == 0 else 0.0045
			_stab(k, a, d, r, TITAN, 6)

			if j % 2 == 0:
				_stab(k, a, b, 0.0055, CHROM, 6)

			if j == nz - 1:
				_stab(k, d, c, 0.022, CHROM, 8)

			if j == 0:
				_stab(k, a, b, 0.022, PERL, 8)

			if i == nx - 1:
				_stab(k, b, c, 0.018, CHROM, 8)

		for s: float in SEITEN:
			var a := _glaspunkt(plan, x0, za, zb, z0, s, woelbung)
			var b := _glaspunkt(plan, x0, za, zb, z1, s, woelbung)

			_stab(k, a, b, 0.025, PERL)
			_stab(k, a + Vector3.UP * 0.019,
				b + Vector3.UP * 0.019, 0.009, akzent)


static func _dachwaben(
	k: MeshKit,
	plan: Array,
	x0: float,
	za: float,
	zb: float,
	r: float,
	max_breite: float
) -> void:
	var dx := 1.5 * r
	var dz := sqrt(3.0) * r
	var spalten := floori(max_breite / dx)
	var reihen := floori((zb - za) / dz)

	for i: int in range(-spalten, spalten + 1):
		var x := float(i) * dx
		var versatz := dz * 0.5 if posmod(i, 2) else 0.0

		for j: int in reihen:
			var z := za + r + float(j) * dz + versatz

			if z + r > zb:
				continue

			var q := _schnitt(plan, z)
			var w := float(q[1]) * float(q[4])

			if absf(x) + r > w - 0.035:
				continue

			var a := _schnitt(plan, z - 0.012)
			var b := _schnitt(plan, z + 0.012)
			var tangent := Vector3(0, float(b[3]) - float(a[3]), 0.024)

			_wabe(
				k, Vector3(x0 + x, float(q[3]), z),
				Vector3.RIGHT, tangent, r - 0.004,
				_absorber(i * 13 + j * 17)
			)


# ---------------------------------------------------------------------------
# Flügel mit beliebiger Pfeilung
#
# Jede Station enthält:
# Betrag von x, vordere z-Kante, hintere z-Kante,
# mittlere Höhe und maximale Profildicke.
# ---------------------------------------------------------------------------

static func _fluegelwert(plan: Array, x: float) -> Array:
	var ax := absf(x)

	if ax <= float(plan[0][0]):
		return plan[0]

	for i: int in range(plan.size() - 1):
		var a: Array = plan[i]
		var b: Array = plan[i + 1]

		if ax > float(b[0]):
			continue

		var t := inverse_lerp(float(a[0]), float(b[0]), ax)
		var q: Array = []

		for j: int in a.size():
			q.push_back(lerpf(float(a[j]), float(b[j]), t))

		return q

	return plan[-1]


static func _fp(
	plan: Array,
	x: float,
	t: float,
	oben: bool
) -> Vector3:
	var q := _fluegelwert(plan, x)
	var z := lerpf(float(q[1]), float(q[2]), t)
	var y := float(q[3])
	var dicke := float(q[4])

	var f := 0.0

	if t < 0.12:
		f = lerpf(0.10, 0.80, t / 0.12)
	elif t < 0.31:
		f = lerpf(0.80, 1.0, (t - 0.12) / 0.19)
	elif t < 0.72:
		f = lerpf(1.0, 0.62, (t - 0.31) / 0.41)
	else:
		f = lerpf(0.62, 0.10, (t - 0.72) / 0.28)

	return Vector3(x, y + dicke * f * (0.58 if oben else -0.42), z)


static func _fxyz(plan: Array, x: float, z: float) -> Vector3:
	var q := _fluegelwert(plan, x)
	var t := inverse_lerp(float(q[1]), float(q[2]), z)
	return _fp(plan, x, clampf(t, 0.0, 1.0), true)


static func _fluegel(
	k: MeshKit,
	plan: Array,
	s: float,
	akzent: Color,
	raster: float,
	rennen := false
) -> void:
	var stationen: Array[float] = []

	for i: int in range(plan.size() - 1):
		var a := float(plan[i][0])
		var b := float(plan[i + 1][0])

		for j: int in 3:
			stationen.push_back(lerpf(a, b, float(j) / 3.0))

	stationen.push_back(float(plan[-1][0]))

	var rippen: Array[float] = [
		0.0, 0.045, 0.12, 0.22, 0.31,
		0.51, 0.72, 0.82, 0.91, 1.0,
	]

	for i: int in range(stationen.size() - 1):
		var x0 := s * stationen[i]
		var x1 := s * stationen[i + 1]

		for j: int in range(rippen.size() - 1):
			var t0 := rippen[j]
			var t1 := rippen[j + 1]

			for oben: bool in [true, false]:
				var a := _fp(plan, x0, t0, oben)
				var b := _fp(plan, x1, t0, oben)
				var c := _fp(plan, x1, t1, oben)
				var d := _fp(plan, x0, t1, oben)

				var farbe := _farbe(i * 11 + j * 7)

				if oben and j >= 2 and j <= 5:
					farbe = SILBER

				if j == 0:
					farbe = ROT if rennen else PERL

				if j >= 7:
					farbe = NEBEL if i % 3 else HELL

				if rennen and j == 6:
					farbe = ROT

				_haut(k, a, b, c, d, farbe)

		var va := _fp(plan, x0, 0.0, true)
		var vb := _fp(plan, x1, 0.0, true)
		var ua := _fp(plan, x0, 0.0, false)
		var ub := _fp(plan, x1, 0.0, false)

		_haut(k, va, vb, ub, ua, CHROM)
		_stab(k, va, vb, 0.015, akzent, 8)

		var ha := _fp(plan, x0, 1.0, true)
		var hb := _fp(plan, x1, 1.0, true)
		var la := _fp(plan, x0, 1.0, false)
		var lb := _fp(plan, x1, 1.0, false)

		_haut(k, ha, hb, lb, la, TITAN)

		var qa := _fp(plan, x0, 0.82, true)
		var qb := _fp(plan, x1, 0.82, true)

		_stab(k, qa, qb, 0.012, FUGE, 6)

		if i % 3 == 0:
			_stab(k, qa, ha, 0.010, TITAN, 6)

		if i % 2 == 0 and not rennen:
			var spitze := (ha + hb) * 0.5 + Vector3.BACK * 0.115
			_dreieck(k, ha, hb, spitze, 0.011, NEBEL)

	# Abschluss am äußeren Flügelende.
	var ende := s * float(plan[-1][0])

	for j: int in range(rippen.size() - 1):
		var t0 := rippen[j]
		var t1 := rippen[j + 1]

		_haut(
			k,
			_fp(plan, ende, t0, true),
			_fp(plan, ende, t1, true),
			_fp(plan, ende, t1, false),
			_fp(plan, ende, t0, false),
			ROT if rennen else PERL
		)

	# Holme und Rippen.
	for t: float in [0.12, 0.31, 0.72, 0.82]:
		for i: int in range(plan.size() - 1):
			var x0 := s * float(plan[i][0])
			var x1 := s * float(plan[i + 1][0])

			_haut(
				k,
				_fp(plan, x0, t, true),
				_fp(plan, x1, t, true),
				_fp(plan, x1, t, false),
				_fp(plan, x0, t, false),
				TITAN, 0.012
			)

	for i: int in range(1, plan.size() - 1):
		var x := s * float(plan[i][0])

		for j: int in range(rippen.size() - 1):
			var t0 := rippen[j]
			var t1 := rippen[j + 1]

			_haut(
				k,
				_fp(plan, x, t0, true),
				_fp(plan, x, t1, true),
				_fp(plan, x, t1, false),
				_fp(plan, x, t0, false),
				SILBER, 0.010
			)

	_fluegelwaben(k, plan, s, raster)


static func _fluegelwaben(
	k: MeshKit,
	plan: Array,
	s: float,
	r: float
) -> void:
	var x0 := float(plan[0][0]) + r * 1.35
	var x1 := float(plan[-1][0]) - r * 1.40
	var dx := r * 1.5
	var dz := sqrt(3.0) * r

	var anzahl := maxi(0, floori((x1 - x0) / dx))

	for i: int in anzahl:
		var x := s * (x0 + float(i) * dx)
		var q := _fluegelwert(plan, x)
		var za := float(q[1])
		var zb := float(q[2])
		var l := zb - za

		var offset := dz * 0.5 if i % 2 else 0.0
		var anfang := ceilf(za / dz) * dz + offset
		var reihen := maxi(0, ceili(l / dz))

		for j: int in reihen:
			var z := anfang + float(j) * dz
			var t := (z - za) / l

			if t < 0.17 or t > 0.675:
				continue

			if z - za < r * 2.0 or zb - z < r * 2.0:
				continue

			var p := _fxyz(plan, x, z)
			var u := _fxyz(plan, x + 0.01, z) - _fxyz(plan, x - 0.01, z)
			var v := _fxyz(plan, x, z + 0.01) - _fxyz(plan, x, z - 0.01)

			_wabe(k, p, u, v, r - 0.005, _absorber(i * 17 + j * 11))


# ---------------------------------------------------------------------------
# Integrierte Flachtriebwerke
# ---------------------------------------------------------------------------

static func _motorprofil(
	mitte: Vector3,
	breite: float,
	hoehe: float,
	laenge: float,
	t: float
) -> PackedVector3Array:
	var faktor := 1.0
	var auf := 1.0

	if t < 0.25:
		faktor = lerpf(0.42, 1.0, t / 0.25)
		auf = lerpf(0.18, 1.0, t / 0.25)
	elif t > 0.64:
		faktor = lerpf(1.0, 0.86, (t - 0.64) / 0.36)
		auf = lerpf(1.0, 0.57, (t - 0.64) / 0.36)

	var w := breite * 0.5 * faktor
	var h := hoehe * auf
	var p := mitte + Vector3.BACK * (laenge * t)

	return PackedVector3Array([
		p + Vector3(-w * 0.75, 0, 0),
		p + Vector3(-w, h * 0.21, 0),
		p + Vector3(-w * 0.94, h * 0.74, 0),
		p + Vector3(-w * 0.69, h, 0),
		p + Vector3(w * 0.69, h, 0),
		p + Vector3(w * 0.94, h * 0.74, 0),
		p + Vector3(w, h * 0.21, 0),
		p + Vector3(w * 0.75, 0, 0),
	])


static func _triebwerk(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	l: float,
	akzent: Color,
	nummer: int
) -> void:
	var stationen: Array[float] = [
		0.0, 0.12, 0.25, 0.38, 0.50,
		0.64, 0.78, 0.90, 1.0,
	]

	for i: int in range(stationen.size() - 1):
		var a := _motorprofil(p, w, h, l, stationen[i])
		var b := _motorprofil(p, w, h, l, stationen[i + 1])

		for j: int in 8:
			var m := (j + 1) % 8

			if j == 3 and i in [2, 3]:
				continue

			var farbe := PERL if j in [2, 3, 4] else NEBEL

			if j == 7:
				farbe = TITAN
			if i >= 6:
				farbe = KERAMIK if j in [0, 6, 7] else HELL

			_haut(k, a[j], a[m], b[m], b[j], farbe, 0.011)

		for j: int in [2, 5]:
			_stab(k, a[j], b[j], 0.014, SILBER, 6)

			if i >= 4:
				_stab(k, a[j] + Vector3.UP * 0.010,
					b[j] + Vector3.UP * 0.010, 0.008, akzent, 6)

		if i in [1, 4, 6, 7]:
			for j: int in 8:
				if j == 3 and i == 4:
					continue
				_stab(k, a[j], a[(j + 1) % 8], 0.017, TITAN, 6)

	# Bugkappe der Gondel.
	var kappe := _motorprofil(p, w, h, l, 0.0)
	var kern := p + Vector3.UP * h * 0.09

	for i: int in 8:
		_dreieck(k, kern, kappe[i], kappe[(i + 1) % 8], BLECH, NEBEL)

	# Geschwungener oberer Ansaugkanal.
	var weg: Array[Vector2] = [
		Vector2(0.25, 1.00),
		Vector2(0.29, 0.91),
		Vector2(0.34, 0.69),
		Vector2(0.39, 0.48),
		Vector2(0.44, 0.40),
		Vector2(0.50, 0.43),
		Vector2(0.58, 0.56),
	]

	var halb := w * 0.345

	for i: int in range(weg.size() - 1):
		var a := p + Vector3(0, h * weg[i].y, l * weg[i].x)
		var b := p + Vector3(0, h * weg[i + 1].y, l * weg[i + 1].x)

		_haut(
			k, a - Vector3.RIGHT * halb, a + Vector3.RIGHT * halb,
			b + Vector3.RIGHT * halb, b - Vector3.RIGHT * halb,
			GRAPHIT
		)

		for s: float in SEITEN:
			var a0 := a + Vector3.RIGHT * halb * s
			var b0 := b + Vector3.RIGHT * halb * s
			var a1 := Vector3(a0.x, p.y + h, a0.z)
			var b1 := Vector3(b0.x, p.y + h, b0.z)

			_haut(k, a0, b0, b1, a1, TITAN)

	for i: int in 12:
		var t := lerpf(0.27, 0.49, float(i) / 11.0)

		_b(
			k, p + Vector3(0, h - 0.036, l * t),
			Vector3(w * 0.70, 0.012, minf(0.105, l * 0.021)),
			TITAN if i % 3 else SILBER,
			0.0, Vector3(-27, 0, 0)
		)

	_b(k, p + Vector3(0, h, l * 0.25),
		Vector3(w * 0.72, 0.036, 0.055), CHROM, 0.007)

	# Vier eigenständige Klappen am Düsenaustritt.
	var ende := p + Vector3.BACK * l
	var duese_h := h * 0.44
	var duese_w := w * 0.73
	var klappe := minf(0.42, l * 0.094)

	for s: float in SEITEN:
		_b(
			k, ende + Vector3(s * duese_w * 0.5, h * 0.285, klappe * 0.38),
			Vector3(0.030, duese_h + 0.035, klappe * 0.82),
			GRAPHIT
		)

	for i: int in 11:
		var x := lerpf(-0.47, 0.47, float(i) / 10.0) * duese_w
		_b(
			k, ende + Vector3(x, h * 0.285, 0.015),
			Vector3(0.012, duese_h, 0.090),
			TITAN, 0.0, Vector3(0, 12, 0)
		)

	for iy: int in 2:
		for ix: int in 2:
			var sx := -1.0 if ix == 0 else 1.0
			var sy := -1.0 if iy == 0 else 1.0

			var lager := ende + Vector3(
				sx * duese_w * 0.25,
				h * 0.285 + sy * duese_h * 0.5,
				0
			)

			var winkel := -sy * (5.0 + float((nummer + ix * 3 + iy) % 5))

			_rad(k, lager, Vector3.RIGHT,
				0.027, duese_w * 0.49, CHROM, 10)

			k.push(lager, Vector3(winkel, 0, 0))

			_b(k, Vector3(0, 0, klappe * 0.5),
				Vector3(duese_w * 0.48, 0.012, klappe), KERAMIK)

			for j: int in 4:
				var x := duese_w * (-0.18 + float(j) * 0.12)
				_b(
					k, Vector3(x, sy * 0.012, klappe * 0.47),
					Vector3(0.014, 0.022, klappe * 0.88), TITAN
				)

			_b(k, Vector3(0, 0, klappe - 0.008),
				Vector3(duese_w * 0.48, 0.024, 0.018), CHROM)

			k.pop()

	# Keramikfelder über der heißen Zone.
	for i: int in 7:
		for j: int in 3:
			var t := 0.80 + float(j) * 0.064
			var q := _motorprofil(p, w, h, l, t)
			var r := _motorprofil(p, w, h, l, t + 0.059)

			var u0 := 0.035 + float(i) * 0.134
			var u1 := u0 + 0.124
			var auf := Vector3.UP * 0.008

			_haut(
				k,
				q[3].lerp(q[4], u0) + auf,
				q[3].lerp(q[4], u1) + auf,
				r[3].lerp(r[4], u1) + auf,
				r[3].lerp(r[4], u0) + auf,
				KERAMIK if (i + j) % 3 else TITAN,
				0.011
			)


# ---------------------------------------------------------------------------
# Kompakter FTL-Linsenring
# ---------------------------------------------------------------------------

static func _ftl(
	k: MeshKit,
	p: Vector3,
	rx: float,
	ry: float,
	tiefe: float
) -> void:
	const N := 32

	var vorn := Vector3.FORWARD * tiefe * 0.32
	var hinten := Vector3.BACK * tiefe * 0.80

	for i: int in N:
		var a := TAU * float(i) / float(N)
		var b := TAU * float(i + 1) / float(N)

		var va := Vector3(cos(a) * rx, sin(a) * ry, 0)
		var vb := Vector3(cos(b) * rx, sin(b) * ry, 0)

		var a0 := p + va
		var b0 := p + vb
		var a1 := p + va * 0.82
		var b1 := p + vb * 0.82

		_haut(k, a0 + hinten, b0 + hinten, b1 + hinten, a1 + hinten,
			PERL if i % 5 else ELFEN)
		_haut(k, a0 + vorn, b0 + vorn, b0 + hinten, a0 + hinten, SILBER)
		_haut(k, a1 + vorn, b1 + vorn, b1 + hinten, a1 + hinten, TITAN)
		_haut(k, a0 + vorn, b0 + vorn, b1 + vorn, a1 + vorn, GRAPHIT)

		if i % 4 == 0:
			_stab(k, a0 + hinten, a1 + hinten, 0.014, GOLD, 6)

	_ellipse(k, p + hinten, Vector3.RIGHT, Vector3.UP,
		rx * 0.91, ry * 0.91, 0.013, CYAN, N)

	# Die beiden Spulen haben entgegengesetzte Wicklungsrichtungen.
	for j: int in 2:
		var f := 0.73 - float(j) * 0.15
		var richtung := 1.0 if j == 0 else -1.0
		var m := p + Vector3.BACK * tiefe * (0.22 + float(j) * 0.26)

		_ellipse(k, m, Vector3.RIGHT, Vector3.UP,
			rx * f, ry * f, 0.027, GRAPHIT, 28)

		for i: int in 24:
			var a := TAU * float(i) / 24.0
			var b := a + richtung * 0.070

			var u := m + Vector3(
				cos(a) * (rx * f - 0.030),
				sin(a) * (ry * f - 0.022),
				-0.023
			)
			var v := m + Vector3(
				cos(b) * (rx * f + 0.030),
				sin(b) * (ry * f + 0.022),
				0.023
			)

			_stab(k, u, v, 0.010, GOLD if i % 4 else KUPFER, 6)

	# Haltearme und Kristallkäfig.
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var d := Vector3(cos(a) * rx, sin(a) * ry, 0)

		_stab(
			k, p + d * 0.86 + Vector3.BACK * tiefe * 0.20,
			p + d * 0.41 + Vector3.BACK * tiefe * 0.48,
			0.020, CHROM
		)

	var spitze := p + Vector3.BACK * tiefe
	var basis := p + Vector3.FORWARD * tiefe * 0.16

	for i: int in 16:
		var a := TAU * float(i) / 16.0
		var b := TAU * float(i + 1) / 16.0

		var u := p + Vector3(
			cos(a) * rx * 0.43, sin(a) * ry * 0.43, tiefe * 0.48
		)
		var v := p + Vector3(
			cos(b) * rx * 0.43, sin(b) * ry * 0.43, tiefe * 0.48
		)

		_dreieck(k, u, v, spitze, 0.009, CYAN if i % 3 else EIS)
		_dreieck(k, v, u, basis, 0.009, GLAS_BLAU)

	_ellipse(k, p + Vector3.BACK * tiefe * 0.48,
		Vector3.RIGHT, Vector3.UP, rx * 0.43, ry * 0.43,
		0.014, CHROM, 24)


# ---------------------------------------------------------------------------
# Zusatztank in Schalenbauweise
# ---------------------------------------------------------------------------

static func _tankpunkt(
	p: Vector3,
	rx: float,
	ry: float,
	l: float,
	a: float,
	t: float
) -> Vector3:
	var f := sqrt(maxf(0.0, 1.0 - t * t))

	return p + Vector3(
		rx * f * cos(a),
		ry * f * sin(a),
		l * 0.5 * t
	)


static func _tank(
	k: MeshKit,
	p: Vector3,
	rx: float,
	ry: float,
	l: float,
	anschluss_y: float
) -> void:
	const N := 16
	const M := 10

	for i: int in M:
		var t0 := sin(lerpf(-PI * 0.5, PI * 0.5, float(i) / float(M)))
		var t1 := sin(lerpf(-PI * 0.5, PI * 0.5, float(i + 1) / float(M)))

		for j: int in N:
			var a := TAU * float(j) / float(N)
			var b := TAU * float(j + 1) / float(N)

			var u := _tankpunkt(p, rx, ry, l, a, t0)
			var v := _tankpunkt(p, rx, ry, l, b, t0)
			var w := _tankpunkt(p, rx, ry, l, b, t1)
			var q := _tankpunkt(p, rx, ry, l, a, t1)

			_haut(k, u, v, w, q, PERL if j % 4 else NEBEL)

	for t: float in [-0.60, 0.0, 0.60]:
		var f := sqrt(1.0 - t * t)
		var m := p + Vector3.BACK * l * 0.5 * t

		_ellipse(k, m, Vector3.RIGHT, Vector3.UP,
			rx * f, ry * f, 0.019, TITAN, 20)

		for s: float in SEITEN:
			var a := m + Vector3(s * rx * f * 0.74, ry * f * 0.67, 0)
			var b := Vector3(a.x, anschluss_y, a.z)

			_profilstab(k, a, b, 0.075, 0.048, CHROM, Vector3.BACK)
			_b(k, b, Vector3(0.13, 0.065, 0.15), NEBEL, 0.010)
			_rad(k, b + Vector3.DOWN * 0.030,
				Vector3.UP, 0.027, 0.035, GOLD, 10)

	for i: int in 10:
		var t0 := -0.50 + float(i) * 0.10
		var t1 := t0 + 0.10

		var a := _tankpunkt(p, rx, ry, l, PI + 0.33, t0)
		var b := _tankpunkt(p, rx, ry, l, PI + 0.33, t1)

		_stab(k, a, b, 0.016, GRAPHIT, 6)
		_stab(k, a + Vector3.LEFT * 0.010,
			b + Vector3.LEFT * 0.010,
			0.008, CYAN if i < 7 else GLAS_DUNKEL, 6)


# ---------------------------------------------------------------------------
# Bündige Luke, Fahrwerk und kleine optische Baugruppen
# ---------------------------------------------------------------------------

static func _luke(
	k: MeshKit,
	p: Vector3,
	s: float,
	r: float,
	akzent: Color
) -> void:
	var aus := Vector3.RIGHT * s

	_rad(k, p, aus, r, 0.024, FUGE, 32)
	_rad(k, p + aus * 0.012, aus, r * 0.93, 0.012, PERL, 32)

	_ellipse(k, p + aus * 0.017,
		Vector3.BACK, Vector3.UP, r * 0.967, r * 0.967,
		0.016, CHROM, 32)

	_ellipse(k, p + aus * 0.020,
		Vector3.BACK, Vector3.UP, r * 0.80, r * 0.80,
		0.007, akzent, 28)

	var feld := p + aus * 0.026 + Vector3.BACK * r * 0.55

	_b(k, feld, Vector3(0.020, r * 0.47, r * 0.18), GRAPHIT, 0.004)

	for i: int in 3:
		_b(k, feld + aus * 0.011 + Vector3.UP * (float(i) - 1.0) * 0.036,
			Vector3(0.008, 0.009, r * 0.115), CYAN)

	for i: int in 6:
		var a := TAU * float(i) / 6.0
		var q := p + aus * 0.021 + Vector3(0, sin(a), cos(a)) * r * 0.90
		_rad(k, q, aus, 0.015, 0.020, TITAN, 8)


static func _fahrwerksklappe(
	k: MeshKit,
	p: Vector3,
	w: float,
	l: float
) -> void:
	_b(k, p, Vector3(w, 0.012, l), GRAPHIT)

	for s: float in SEITEN:
		var q := p + Vector3(s * w * 0.25, -0.008, 0)

		_b(k, q, Vector3(w * 0.48, 0.012, l - 0.025), NEBEL)

		for t: float in SEITEN:
			_rad(k, q + Vector3(s * w * 0.15, -0.008, t * l * 0.38),
				Vector3.UP, 0.018, 0.018, TITAN, 8)


static func _optik(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float
) -> void:
	_rad(k, p, achse, r, 0.047, GRAPHIT, 16)
	_rad(k, p + achse * 0.021, achse, r * 0.82, 0.014, CHROM, 16)
	_rad(k, p + achse * 0.030, achse, r * 0.69, 0.009, GLAS, 16)
	_rad(k, p + achse * 0.036, achse, r * 0.39, 0.008, EIS, 12)


# ---------------------------------------------------------------------------
# A11 MAUERSEGLER
#
# Kurzer, kräftiger Deltaflügel. Die Haube steht weit vorn.
# Der einzelne Antrieb bildet einen erhöhten Rücken.
# Der kleine Frachtbug ist von oben zugänglich.
# ---------------------------------------------------------------------------

static func _kurier(k: MeshKit) -> void:
	var rumpf: Array = [
		[-6.00, 0.045, 0.65, 0.76, 0.45],
		[-5.48, 0.340, 0.43, 0.91, 0.56],
		[-4.70, 0.680, 0.24, 1.06, 0.65],
		[-3.85, 0.960, 0.12, 1.22, 0.68],
		[-3.20, 1.120, 0.05, 1.32, 0.69],
		[-2.00, 1.340, 0.00, 1.43, 0.70],
		[-0.80, 1.470, 0.00, 1.45, 0.71],
		[0.30, 1.520, 0.00, 1.42, 0.72],
		[1.70, 1.560, 0.00, 1.34, 0.71],
		[3.25, 1.490, 0.04, 1.22, 0.70],
		[4.60, 1.280, 0.11, 1.08, 0.67],
		[5.00, 1.120, 0.16, 1.02, 0.64],
	]

	var fluegel: Array = [
		[0.86, -3.76, 4.93, 0.65, 0.62],
		[1.46, -2.40, 5.12, 0.65, 0.51],
		[2.15, -0.98, 5.29, 0.60, 0.36],
		[3.10, 1.00, 5.04, 0.55, 0.24],
		[3.96, 2.84, 4.78, 0.53, 0.13],
		[4.495, 3.94, 4.58, 0.56, 0.055],
	]

	_rumpf(k, rumpf, 0.0, LICHT, [4, 5, 6], [])

	_haube(k, rumpf, 0.0, -3.20, 0.30, 0.49, 12, 12, LICHT)

	for s: float in SEITEN:
		_fluegel(k, fluegel, s, LICHT, 0.156)

		_fahrwerksklappe(k, Vector3(s * 0.72, 0.002, 0.60),
			0.36, 1.12)

		# Kleine Endscheiben als sportliche Winglets.
		var a := Vector3(s * 4.29, 0.54, 3.52)
		var b := Vector3(s * 4.44, 0.85, 4.13)
		var c := Vector3(s * 4.48, 0.91, 4.54)
		var d := Vector3(s * 4.39, 0.54, 4.61)

		_haut(k, a, b, c, d, PERL, 0.012)
		_stab(k, a, b, 0.012, LICHT)
		_stab(k, b, c, 0.012, LICHT)

	# Die Gondel sitzt über dem mittigen FTL-Ring.
	_triebwerk(k, Vector3(0, 1.015, 0.38),
		2.18, 0.86, 5.20, LICHT, 0)

	_ftl(k, Vector3(0, 0.555, 5.02), 0.92, 0.345, 0.48)

	_tank(k, Vector3(0, -0.190, 1.08),
		0.43, 0.265, 3.52, 0.035)

	# Frachttür im Bug mit eingelassenem umlaufendem Rahmen.
	var a := Vector3(-0.355, 1.066, -4.70)
	var b := Vector3(0.355, 1.066, -4.70)
	var c := Vector3(0.635, 1.302, -3.32)
	var d := Vector3(-0.635, 1.302, -3.32)

	_haut(k, a, b, c, d, ELFEN, 0.012)
	_rand(k, a, b, c, d, 0.013, FUGE)

	for s: float in SEITEN:
		var p := Vector3(s * 0.47, 1.272, -3.50)
		_rad(k, p, Vector3.UP, 0.038, 0.025, CHROM, 12)

		_b(k, p + Vector3.UP * 0.013,
			Vector3(0.044, 0.012, 0.012), GOLD)

	for i: int in 5:
		var x := -0.26 + float(i) * 0.13
		_optik(k, Vector3(x, 0.93, -5.38), Vector3.UP, 0.051)

	_luke(k, Vector3(-1.512, 0.773, 0.22), -1.0, 0.31, LICHT)

	# Durchgehende seitliche Zierfugen.
	for s: float in SEITEN:
		for i: int in range(3, 9):
			var a0 := _querschnitt(rumpf, float(rumpf[i][0]), 0.0)
			var b0 := _querschnitt(rumpf, float(rumpf[i + 1][0]), 0.0)
			var j := 4 if s > 0.0 else 8
			_stab(k, a0[j], b0[j], 0.011, GOLD, 6)


# ---------------------------------------------------------------------------
# A36 SOMMERWIND
#
# Breiter Reisegleiter mit drei getrennten Antriebsachsen.
# Das lange Salonfenster und die beiden Tankspindeln bestimmen
# die Silhouette. Das Sonnendeck liegt auf dem hinteren Rücken.
# ---------------------------------------------------------------------------

static func _gleiter(k: MeshKit) -> void:
	var rumpf: Array = [
		[-19.00, 0.090, 1.02, 1.25, 0.48],
		[-17.85, 0.770, 0.64, 1.62, 0.58],
		[-16.10, 1.690, 0.34, 2.06, 0.64],
		[-14.00, 2.620, 0.16, 2.55, 0.69],
		[-12.00, 3.420, 0.05, 2.98, 0.71],
		[-10.00, 3.930, 0.00, 3.20, 0.73],
		[-8.00, 4.280, 0.00, 3.32, 0.74],
		[-5.00, 4.500, 0.00, 3.37, 0.75],
		[-2.00, 4.610, 0.00, 3.39, 0.76],
		[1.00, 4.650, 0.00, 3.39, 0.76],
		[4.00, 4.620, 0.00, 3.35, 0.75],
		[7.00, 4.500, 0.00, 3.22, 0.74],
		[9.00, 4.320, 0.04, 2.96, 0.73],
		[11.00, 4.040, 0.11, 2.64, 0.72],
		[13.00, 3.670, 0.19, 2.38, 0.70],
		[15.00, 3.220, 0.28, 2.13, 0.69],
		[17.00, 2.760, 0.38, 1.91, 0.67],
	]

	var fluegel: Array = [
		[2.70, -12.40, 16.25, 1.34, 1.49],
		[4.15, -9.90, 16.80, 1.31, 1.13],
		[5.65, -6.80, 17.12, 1.25, 0.85],
		[7.10, -3.15, 16.42, 1.19, 0.62],
		[8.55, 0.35, 15.05, 1.14, 0.43],
		[9.88, 3.92, 13.94, 1.11, 0.28],
		[10.64, 6.12, 13.27, 1.10, 0.15],
	]

	_rumpf(
		k, rumpf, 0.0, LICHT,
		[3, 4, 6, 7, 8, 9, 10],
		[5, 6, 7, 8, 9, 10, 11, 12]
	)

	_haube(k, rumpf, 0.0, -14.00, -10.00,
		0.32, 16, 10, LICHT)

	_haube(k, rumpf, 0.0, -8.00, 7.00,
		0.59, 20, 24, LICHT)

	_dachwaben(k, rumpf, 0.0, -9.95, -8.06, 0.195, 3.0)

	for s: float in SEITEN:
		_fluegel(k, fluegel, s, LICHT, 0.275)

		_triebwerk(k, Vector3(s * 6.06, 1.29, 6.68),
			3.05, 1.16, 11.86, LICHT, 1 if s < 0.0 else 2)

		# Tankspindeln als Endkörper der Tragflächen.
		_tank(k, Vector3(s * 10.35, 1.10, 9.91),
			0.625, 0.54, 8.05, 1.25)

		for z: float in [7.60, 9.90, 12.20]:
			var a := _fxyz(fluegel, s * 9.52, z)
			var b := Vector3(s * 10.24, 1.18, z)

			_profilstab(k, a, b, 0.115, 0.28, NEBEL)

		for z: float in [-6.0, 5.50]:
			_fahrwerksklappe(k, Vector3(s * 2.20, 0.002, z),
				0.70, 1.95)

		# Goldene Salonlinie unter den Fensterfeldern.
		for i: int in range(5, 12):
			var a := _querschnitt(rumpf, float(rumpf[i][0]), 0.0)
			var b := _querschnitt(rumpf, float(rumpf[i + 1][0]), 0.0)
			var j := 4 if s > 0.0 else 8
			_stab(k, a[j], b[j], 0.017, GOLD)

	_triebwerk(k, Vector3(0, 1.48, 12.05),
		3.08, 1.05, 6.52, LICHT, 0)

	_ftl(k, Vector3(0, 0.995, 17.05),
		2.21, 0.545, 0.90)

	_sonnendeck(k, rumpf)
	_reiserampe(k)

	# Gestaffelte Bugoptik.
	for i: int in 9:
		var x := -0.80 + float(i) * 0.20
		_optik(k, Vector3(x, 2.115, -15.85),
			Vector3.UP, 0.078)

	# Schlanke Antennen über den hinteren Schulterfeldern.
	for s: float in SEITEN:
		var p := Vector3(s * 2.18, 2.95, 9.0)
		var q := Vector3(s * 2.18, 3.53, 10.15)
		var r := Vector3(s * 2.18, 2.69, 10.70)

		_dreieck(k, p, q, r, 0.012, PERL)
		_stab(k, p, q, 0.017, LICHT)
		_stab(k, q, r, 0.014, CHROM)


static func _sonnendeck(k: MeshKit, plan: Array) -> void:
	const Y := 3.235
	const ZA := 7.12
	const ZB := 11.64
	const W := 2.24

	# Unterzüge folgen dem abfallenden Dach.
	for i: int in 6:
		var z := lerpf(ZA, ZB, float(i) / 5.0)
		var q := _schnitt(plan, z)
		var y := float(q[3])

		for s: float in SEITEN:
			var x := s * 1.98

			_profilstab(
				k, Vector3(x, y - 0.025, z),
				Vector3(x, Y, z),
				0.095, 0.082, CHROM, Vector3.BACK
			)

		_b(k, Vector3(0, Y - 0.035, z),
			Vector3(4.49, 0.075, 0.078), TITAN, 0.009)

	# Einzelne Teakleisten.
	for i: int in 32:
		var x := -2.17 + float(i) * 0.140

		_b(k, Vector3(x, Y + 0.008, (ZA + ZB) * 0.5),
			Vector3(0.134, 0.025, ZB - ZA + 0.04),
			HOLZ, 0.004)

	for s: float in SEITEN:
		var x := s * W

		_b(k, Vector3(x, Y, (ZA + ZB) * 0.5),
			Vector3(0.078, 0.09, ZB - ZA + 0.08), PERL, 0.012)

		for i: int in 7:
			var z := lerpf(ZA, ZB, float(i) / 6.0)
			_stab(k, Vector3(x, Y, z), Vector3(x, 4.01, z),
				0.022, CHROM, 10)

		for y: float in [3.47, 3.73, 4.01]:
			_stab(k, Vector3(x, y, ZA), Vector3(x, y, ZB),
				0.026 if y > 4.0 else 0.009, CHROM, 8)

		_stab(k, Vector3(x, Y - 0.015, ZA),
			Vector3(x, Y - 0.015, ZB), 0.011, LICHT)

	# Heckgeländer mit mittigem Durchlass.
	for s: float in SEITEN:
		for y: float in [3.47, 3.73, 4.01]:
			_stab(k, Vector3(s * W, y, ZB),
				Vector3(s * 0.56, y, ZB),
				0.026 if y > 4.0 else 0.009, CHROM)

		_stab(k, Vector3(s * 0.56, Y, ZB),
			Vector3(s * 0.56, 4.01, ZB), 0.025, CHROM)

	# Zwei flache, eingelassene Deckszugänge.
	for s: float in SEITEN:
		var x := s * 1.20
		_b(k, Vector3(x, Y + 0.025, 8.05),
			Vector3(0.76, 0.014, 1.05), HELL, 0.005)

		_b(k, Vector3(x, Y + 0.034, 8.05),
			Vector3(0.69, 0.010, 0.98), NEBEL)


static func _reiserampe(k: MeshKit) -> void:
	_luke(k, Vector3(4.654, 1.79, 1.00), 1.0, 0.61, LICHT)

	var a := Vector3(4.62, 1.17, 0.18)
	var b := Vector3(4.62, 1.17, 1.82)
	var c := Vector3(5.88, 0.025, 1.82)
	var d := Vector3(5.88, 0.025, 0.18)

	_haut(k, a, b, c, d, PERL, 0.014)
	_rand(k, a, b, c, d, 0.037, TITAN)

	for i: int in 12:
		var t := 0.045 + float(i) * 0.083
		var p := a.lerp(d, t)
		var q := b.lerp(c, t)

		_profilstab(k, p, q, 0.026, 0.070, GUMMI)

	for z: float in [0.18, 1.82]:
		var p := Vector3(4.62, 1.17, z)
		var q := Vector3(5.88, 0.025, z)

		for t: float in [0.0, 0.5, 1.0]:
			var m := p.lerp(q, t)
			_stab(k, m, m + Vector3.UP * 0.61, 0.018, CHROM)

		_stab(k, p + Vector3.UP * 0.61,
			q + Vector3.UP * 0.61, 0.024, CHROM)

		_stab(k, p + Vector3.UP * 0.020,
			q + Vector3.UP * 0.020, 0.011, LICHT)

	for z: float in [0.40, 1.0, 1.60]:
		_rad(k, Vector3(4.62, 1.17, z),
			Vector3.BACK, 0.052, 0.24, TITAN, 12)


# ---------------------------------------------------------------------------
# A28 LASTENSCHWALBE
#
# Zwei lange Seitenrümpfe flankieren eine offene Containerbucht.
# Bugbrücke und achtere Maschinenbrücke verbinden beide Rümpfe.
# Vier Triebwerke, ausgefahrenes Fahrwerk, Ladekran.
# ---------------------------------------------------------------------------

static func _lastenschwalbe(k: MeshKit) -> void:
	var seitenschiff: Array = [
		[-14.10, 0.090, 0.88, 1.14, 0.48],
		[-12.80, 0.660, 0.43, 1.66, 0.61],
		[-11.00, 1.030, 0.16, 2.06, 0.68],
		[-8.00, 1.300, 0.00, 2.45, 0.70],
		[-5.00, 1.390, 0.00, 2.56, 0.72],
		[-2.00, 1.410, 0.00, 2.60, 0.72],
		[1.00, 1.410, 0.00, 2.60, 0.72],
		[4.00, 1.410, 0.00, 2.57, 0.72],
		[7.00, 1.380, 0.00, 2.50, 0.71],
		[10.00, 1.320, 0.08, 2.31, 0.70],
		[12.00, 1.180, 0.20, 2.04, 0.67],
		[13.00, 1.060, 0.27, 1.83, 0.65],
	]

	var bug: Array = [
		[-15.00, 0.065, 1.02, 1.19, 0.48],
		[-13.50, 0.71, 0.71, 1.72, 0.61],
		[-12.00, 1.24, 0.49, 2.15, 0.66],
		[-10.50, 1.52, 0.40, 2.42, 0.69],
		[-8.50, 1.72, 0.38, 2.61, 0.72],
		[-6.35, 2.18, 0.35, 2.48, 0.72],
		[-5.30, 2.23, 0.34, 2.20, 0.70],
	]

	var fluegel: Array = [
		[3.55, -8.40, 12.60, 1.05, 1.02],
		[4.65, -6.50, 12.91, 1.01, 0.87],
		[5.90, -3.50, 13.33, 0.98, 0.65],
		[7.10, 0.30, 13.52, 0.94, 0.47],
		[8.20, 3.80, 12.45, 0.94, 0.28],
		[8.995, 6.70, 11.62, 0.98, 0.115],
	]

	_rumpf(k, bug, 0.0, LICHT, [2, 3], [])
	_haube(k, bug, 0.0, -12.0, -8.50, 0.36, 12, 12, LICHT)

	for s: float in SEITEN:
		_rumpf(k, seitenschiff, s * 3.35, LICHT, [], [2, 3])

		_dachwaben(k, seitenschiff, s * 3.35,
			-7.85, 6.80, 0.212, 0.93)

		_fluegel(k, fluegel, s, LICHT, 0.265)

		_triebwerk(k, Vector3(s * 3.35, 1.63, 7.28),
			2.05, 0.92, 7.25, LICHT, 0 if s < 0.0 else 1)

		_triebwerk(k, Vector3(s * 6.05, 1.03, 5.48),
			2.14, 1.01, 8.63, LICHT, 2 if s < 0.0 else 3)

		_tank(k, Vector3(s * 3.35, -0.16, 1.30),
			0.66, 0.29, 5.32, 0.055)

		for z: float in [-6.50, 6.40]:
			_landebein(k, Vector3(s * 3.66, 0.10, z), s)

		# Verbindungen zwischen Mittelbug und Seitenrümpfen.
		for z: float in [-10.30, -8.10, -6.02]:
			var q := _schnitt(bug, z)
			var innen := float(q[1]) * s
			var aussen := 3.35 * s

			_b(k, Vector3((innen + aussen) * 0.5, 1.17, z),
				Vector3(absf(aussen - innen) + 0.30, 0.17, 0.25),
				TITAN, 0.018)

		_haut(
			k,
			Vector3(s * 1.38, 1.92, -10.50),
			Vector3(s * 3.35, 2.08, -10.50),
			Vector3(s * 3.35, 2.46, -5.60),
			Vector3(s * 1.92, 2.24, -5.60),
			PERL
		)

		_haut(
			k,
			Vector3(s * 1.38, 0.59, -10.50),
			Vector3(s * 3.35, 0.32, -10.50),
			Vector3(s * 3.35, 0.19, -5.60),
			Vector3(s * 1.92, 0.46, -5.60),
			HELL
		)

	# Achtere Verbindungsbrücke mit mittiger Sprunglinse.
	var heck: Array = [
		[5.20, 2.28, 0.38, 1.87, 0.76],
		[7.00, 2.65, 0.23, 2.12, 0.74],
		[9.50, 2.84, 0.21, 2.15, 0.73],
		[11.80, 2.54, 0.29, 1.98, 0.71],
		[13.00, 2.24, 0.38, 1.75, 0.68],
	]

	_rumpf(k, heck, 0.0, LICHT, [], [])
	_dachwaben(k, heck, 0.0, 5.32, 12.80, 0.210, 1.56)
	_ftl(k, Vector3(0, 1.07, 13.05), 1.74, 0.55, 0.78)

	_frachtbucht(k)
	_container(k)
	_kran(k)

	_luke(k, Vector3(-4.765, 1.36, -1.10), -1.0, 0.45, LICHT)


static func _frachtbucht(k: MeshKit) -> void:
	# Offene Rahmenkonstruktion. Zwischen den Querträgern bleibt Luft.
	for s: float in SEITEN:
		var x := s * 1.47

		_b(k, Vector3(x, 0.49, 0),
			Vector3(0.145, 0.18, 7.84), PERL, 0.015)

		_b(k, Vector3(x, 0.395, 0),
			Vector3(0.210, 0.030, 7.82), SILBER)

		_b(k, Vector3(x, 0.585, 0),
			Vector3(0.190, 0.028, 7.82), CHROM)

		for z: float in [-3.65, -2.35, -0.80, 0.80, 2.35, 3.65]:
			_b(k, Vector3(s * 1.82, 0.49, z),
				Vector3(0.98, 0.145, 0.14), TITAN, 0.012)

			_profilstab(
				k, Vector3(s * 1.48, 0.42, z),
				Vector3(s * 2.18, 0.96, z),
				0.090, 0.105, NEBEL
			)

		for z: float in [-2.90, 2.90]:
			_b(k, Vector3(x, 0.73, z),
				Vector3(0.18, 0.34, 0.21), PERL, 0.018)

			_rad(k, Vector3(s * 1.37, 0.80, z),
				Vector3.RIGHT, 0.053, 0.25, GOLD, 12)

			_b(k, Vector3(s * 1.53, 0.84, z),
				Vector3(0.055, 0.10, 0.25), GRAPHIT, 0.008)

	for z: float in [-3.10, -1.55, 0.0, 1.55, 3.10]:
		_b(k, Vector3(0, 0.52, z),
			Vector3(3.03, 0.155, 0.160), NEBEL, 0.012)

		for s: float in SEITEN:
			_b(k, Vector3(s * 1.12, 0.606, z),
				Vector3(0.29, 0.040, 0.15), GUMMI, 0.008)

	for s: float in SEITEN:
		_stab(k, Vector3(s * 1.56, 0.56, -3.79),
			Vector3(s * 1.56, 0.56, 3.79), 0.012, LICHT)


static func _container(k: MeshKit) -> void:
	# Eigenständiger, hohler Sechs-Meter-Container.
	const Y0 := 0.618
	const Y1 := 3.218
	const W := 1.30
	const L := 3.00

	var mitte := (Y0 + Y1) * 0.5

	_b(k, Vector3(0, Y0, 0),
		Vector3(2.60, 0.012, 6.00), TITAN)
	_b(k, Vector3(0, Y1, 0),
		Vector3(2.60, 0.012, 6.00), NEBEL)

	for s: float in SEITEN:
		_b(k, Vector3(s * W, mitte, 0),
			Vector3(0.012, 2.60, 6.00), HELL)

		for i: int in 30:
			var z := -2.90 + float(i) * 0.20

			_b(k, Vector3(s * 1.318, mitte, z),
				Vector3(0.042, 2.47, 0.063), NEBEL, 0.006)

		for y: float in [Y0, Y1]:
			_b(k, Vector3(s * W, y, 0),
				Vector3(0.085, 0.085, 6.00), PERL, 0.010)

		for z: float in [-L, L]:
			_b(k, Vector3(s * W, mitte, z),
				Vector3(0.095, 2.65, 0.095), CHROM, 0.011)

	for z: float in [-L, L]:
		for s: float in SEITEN:
			_b(k, Vector3(s * 0.647, mitte, z),
				Vector3(1.284, 2.57, 0.012), ELFEN)

			for j: int in 2:
				var x := s * (0.27 + float(j) * 0.77)
				_rad(k, Vector3(x, mitte, z + signf(z) * 0.027),
					Vector3.UP, 0.022, 2.48, TITAN, 10)

				for y: float in [0.83, 1.86, 2.98]:
					_b(k, Vector3(x, y, z + signf(z) * 0.025),
						Vector3(0.12, 0.060, 0.067), CHROM, 0.006)

		for y: float in [Y0, Y1]:
			_b(k, Vector3(0, y, z),
				Vector3(2.65, 0.086, 0.086), PERL, 0.009)

	# Vier separate Spanngurte mit Ratschen und seitlichen Haken.
	for z: float in [-2.35, -0.80, 0.80, 2.35]:
		_b(k, Vector3(0, 3.266, z),
			Vector3(2.76, 0.012, 0.078), BAND)

		for s: float in SEITEN:
			var x := s * 1.374

			_b(k, Vector3(x, 1.934, z),
				Vector3(0.012, 2.679, 0.078), BAND)

			_rad(k, Vector3(x, 3.258, z),
				Vector3.BACK, 0.026, 0.088, TITAN, 10)

			_stab(k, Vector3(x, 0.64, z),
				Vector3(s * 1.48, 0.53, z), 0.023, CHROM)

			_b(k, Vector3(s * 1.396, 1.12, z),
				Vector3(0.067, 0.205, 0.13), TITAN, 0.012)

			_rad(k, Vector3(s * 1.432, 1.13, z),
				Vector3.BACK, 0.043, 0.155, GOLD, 12)

			_stab(k, Vector3(s * 1.438, 1.13, z),
				Vector3(s * 1.480, 1.31, z), 0.021, CHROM)

	# Lange Kennlinie für die ASTERION-Frachtserie.
	for s: float in SEITEN:
		_b(k, Vector3(s * 1.340, 2.81, 0),
			Vector3(0.014, 0.075, 5.86), LICHT)


static func _landebein(k: MeshKit, p: Vector3, s: float) -> void:
	var knie := p + Vector3(s * 0.29, -0.48, 0.24)
	var fuss := Vector3(p.x + s * 0.54, -0.825, p.z + 0.21)

	_b(k, p, Vector3(0.49, 0.23, 0.67), NEBEL, 0.035)

	_rad(k, p, Vector3.RIGHT, 0.115, 0.62, TITAN, 16)

	_stab(k, p, knie, 0.108, CHROM, 12)
	_stab(k, knie, fuss, 0.083, TITAN, 12)

	_rad(k, knie, Vector3.BACK, 0.135, 0.28, SILBER, 16)

	for t: float in SEITEN:
		_stab(
			k, p + Vector3(0, 0, t * 0.27),
			knie + Vector3(0, 0, t * 0.10),
			0.036, TITAN
		)

	_stab(k, p + Vector3(-s * 0.20, 0.02, 0.24),
		fuss + Vector3(0, 0.09, 0.12), 0.036, CHROM)

	_rad(k, fuss, Vector3.UP, 0.29, 0.11, TITAN, 20, 0.013)
	_rad(k, fuss + Vector3.DOWN * 0.055,
		Vector3.UP, 0.31, 0.040, GUMMI, 20)

	for i: int in 6:
		var a := TAU * float(i) / 6.0
		var q := fuss + Vector3(cos(a) * 0.20, 0.055, sin(a) * 0.20)
		_rad(k, q, Vector3.UP, 0.023, 0.030, CHROM, 8)


static func _kran(k: MeshKit) -> void:
	var sockel := Vector3(-3.35, 2.52, 3.65)
	var achse := Vector3(-3.35, 3.05, 3.65)
	var knie := Vector3(-2.20, 3.91, 3.15)
	var kopf := Vector3(0.23, 4.08, 2.36)

	_rad(k, sockel, Vector3.UP, 0.48, 0.19, GRAPHIT, 24)
	_rad(k, sockel + Vector3.UP * 0.11,
		Vector3.UP, 0.43, 0.12, PERL, 24)

	_rad(k, sockel + Vector3.UP * 0.22,
		Vector3.UP, 0.32, 0.32, TITAN, 20)

	_b(k, Vector3(-3.35, 2.92, 3.65),
		Vector3(0.52, 0.46, 0.55), NEBEL, 0.045)

	_rad(k, achse, Vector3.BACK, 0.15, 0.66, CHROM, 16)

	for s: float in SEITEN:
		var dz := Vector3.BACK * s * 0.13

		_profilstab(k, achse + dz, knie + dz,
			0.175, 0.072, PERL)

		_profilstab(k, knie + dz, kopf + dz,
			0.145, 0.060, NEBEL)

		_stab(k, achse + dz, knie + dz,
			0.036, TITAN)

		_stab(k, knie + dz + Vector3.UP * 0.07,
			kopf + dz + Vector3.UP * 0.07, 0.011, LICHT)

	for i: int in 7:
		var t := float(i) / 6.0
		var m := knie.lerp(kopf, t)

		_stab(k, m - Vector3.BACK * 0.15,
			m + Vector3.BACK * 0.15, 0.024, CHROM)

	_rad(k, knie, Vector3.BACK, 0.145, 0.41, TITAN, 16)
	_rad(k, kopf, Vector3.BACK, 0.115, 0.34, GOLD, 16)

	_stab(k, achse + Vector3.DOWN * 0.19,
		knie + Vector3(-0.34, -0.24, 0),
		0.051, TITAN, 10)

	_stab(k, knie + Vector3(-0.34, -0.24, 0),
		kopf + Vector3(-1.15, -0.11, 0.34),
		0.033, CHROM, 10)

	# Kurzes Seil mit offenem Haken über dem Container.
	var h := Vector3(kopf.x, 3.58, kopf.z)

	_stab(k, kopf, h, 0.011, GRAPHIT, 8)
	_rad(k, h, Vector3.UP, 0.046, 0.11, CHROM, 12)

	var vorige := h - Vector3.UP * 0.045

	for i: int in range(1, 10):
		var a := float(i) * PI * 1.45 / 9.0
		var p := h + Vector3(
			0.084 * (1.0 - cos(a)),
			-0.045 - 0.084 * sin(a),
			0
		)

		_stab(k, vorige, p, 0.018, TITAN, 8)
		vorige = p


# ---------------------------------------------------------------------------
# R15 ROTKEHLCHEN
#
# Extrem schlanker Rennrumpf mit langen, dünnen Tragflächen.
# Die roten Streifen laufen bis in die Flügelspitzen.
# Zwei kleine Antriebe und eine einzelne Heckflosse.
# Kein externer Tank.
# ---------------------------------------------------------------------------

static func _regatta(k: MeshKit) -> void:
	var rumpf: Array = [
		[-8.00, 0.035, 0.49, 0.55, 0.45],
		[-7.20, 0.205, 0.31, 0.69, 0.55],
		[-6.00, 0.370, 0.16, 0.84, 0.59],
		[-4.60, 0.535, 0.065, 0.985, 0.65],
		[-3.50, 0.670, 0.00, 1.075, 0.67],
		[-2.10, 0.760, 0.00, 1.120, 0.69],
		[-0.70, 0.815, 0.00, 1.110, 0.70],
		[0.40, 0.845, 0.00, 1.015, 0.69],
		[2.00, 0.830, 0.00, 0.960, 0.67],
		[4.00, 0.750, 0.06, 0.910, 0.65],
		[5.70, 0.670, 0.11, 0.845, 0.64],
		[7.00, 0.570, 0.15, 0.780, 0.62],
	]

	var fluegel: Array = [
		[0.46, -3.80, 6.42, 0.435, 0.44],
		[1.10, -3.02, 6.54, 0.430, 0.36],
		[2.00, -1.78, 6.46, 0.410, 0.28],
		[3.20, -0.43, 5.90, 0.385, 0.20],
		[4.70, 1.15, 5.53, 0.380, 0.14],
		[5.90, 2.40, 5.19, 0.415, 0.095],
		[6.995, 3.64, 4.93, 0.475, 0.052],
	]

	_rumpf(k, rumpf, 0.0, ROT, [4, 5, 6], [])

	_haube(k, rumpf, 0.0, -3.50, 0.40,
		0.345, 12, 14, ROT)

	_dachwaben(k, rumpf, 0.0, 0.55, 4.60, 0.111, 0.48)

	for s: float in SEITEN:
		_fluegel(k, fluegel, s, ROT, 0.167, true)

		_triebwerk(k, Vector3(s * 1.36, 0.435, 2.22),
			1.13, 0.53, 5.35, ROT, 0 if s < 0.0 else 1)

		_fahrwerksklappe(k, Vector3(s * 0.385, 0.002, 0.87),
			0.24, 0.94)

		# Weiße Einfassung neben den roten Rennstreifen.
		for i: int in range(fluegel.size() - 1):
			var x0 := s * float(fluegel[i][0])
			var x1 := s * float(fluegel[i + 1][0])

			for t: float in [0.055, 0.705]:
				var a := _fp(fluegel, x0, t, true)
				var b := _fp(fluegel, x1, t, true)
				_stab(k, a, b, 0.014, PERL, 6)

		# Vordere Zierlinie am schlanken Rumpf.
		for i: int in range(1, 5):
			var a := _querschnitt(rumpf, float(rumpf[i][0]), 0.0)
			var b := _querschnitt(rumpf, float(rumpf[i + 1][0]), 0.0)
			var j := 1 if s > 0.0 else 11

			_stab(k, a[j], b[j], 0.019, ROT, 8)

		# Zwei kurze Steuerflächen an den Flügelenden.
		var x := s * 6.82
		var a := _fp(fluegel, x, 0.30, true)
		var b := _fp(fluegel, x, 0.92, true)
		var c := b + Vector3(s * 0.09, 0.16, 0.01)
		var d := a + Vector3(s * 0.09, 0.055, 0.14)

		_haut(k, a, b, c, d, ROT, 0.010)
		_stab(k, d, c, 0.011, PERL)

	_ftl(k, Vector3(0, 0.464, 7.025), 0.515, 0.245, 0.47)

	_rennflosse(k)

	# Kleine, bündige Zugangsklappe hinter der Haube.
	_luke(k, Vector3(-0.84, 0.48, 0.90), -1.0, 0.188, ROT)

	# Schlanke optische Bugstreifen.
	for s: float in SEITEN:
		_stab(k, Vector3(s * 0.035, 0.555, -7.98),
			Vector3(s * 0.20, 0.675, -7.20),
			0.012, ROTHELL)


static func _rennflosse(k: MeshKit) -> void:
	var a := Vector3(0, 0.89, 3.76)
	var b := Vector3(0, 1.75, 5.62)
	var c := Vector3(0, 1.89, 6.47)
	var d := Vector3(0, 0.76, 6.93)

	for s: float in SEITEN:
		var a0 := a + Vector3.RIGHT * s * 0.064
		var b0 := b + Vector3.RIGHT * s * 0.026
		var c0 := c + Vector3.RIGHT * s * 0.019
		var d0 := d + Vector3.RIGHT * s * 0.051

		var u := a0.lerp(b0, 0.68)
		var v := d0.lerp(c0, 0.68)

		_haut(k, a0, u, v, d0, PERL)
		_haut(k, u, b0, c0, v, ROT)

		_stab(k, u, v, 0.014, CHROM)
		_stab(k, a0.lerp(d0, 0.72),
			b0.lerp(c0, 0.72), 0.010, FUGE)

	_haut(k, a - Vector3.RIGHT * 0.064,
		a + Vector3.RIGHT * 0.064,
		b + Vector3.RIGHT * 0.026,
		b - Vector3.RIGHT * 0.026, CHROM)

	_haut(k, b - Vector3.RIGHT * 0.026,
		b + Vector3.RIGHT * 0.026,
		c + Vector3.RIGHT * 0.019,
		c - Vector3.RIGHT * 0.019, ROT)

	_haut(k, c - Vector3.RIGHT * 0.019,
		c + Vector3.RIGHT * 0.019,
		d + Vector3.RIGHT * 0.051,
		d - Vector3.RIGHT * 0.051, TITAN)

	_stab(k, a, b, 0.016, ROTHELL)
	_stab(k, b, c, 0.016, ROTHELL)

	# Kleine Wimpelstange mit verspanntem, gefaltetem Stoff.
	var mast := Vector3(0, 1.975, 6.30)
	var fuss := Vector3(0, 1.79, 6.30)

	_stab(k, fuss, mast, 0.016, CHROM, 10)

	var p0 := mast
	var p1 := Vector3(0.032, 1.953, 6.51)
	var p2 := Vector3(-0.018, 1.917, 6.75)
	var p3 := Vector3(0.014, 1.875, 7.08)

	var q0 := Vector3(0, 1.805, 6.30)
	var q1 := Vector3(0.032, 1.826, 6.51)
	var q2 := Vector3(-0.018, 1.851, 6.75)

	_haut(k, p0, p1, q1, q0, ROT, 0.008)
	_haut(k, p1, p2, q2, q1, PERL, 0.008)
	_dreieck(k, p2, p3, q2, 0.008, ROT)

	_rad(k, mast, Vector3.UP, 0.022, 0.035, GOLD, 10)

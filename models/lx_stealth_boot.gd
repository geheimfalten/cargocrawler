extends RefCounted

## NACHTSCHWALBE
## Ziviles Reiseflugschiff mit integriertem Deltaflügel.
## Spannweite 17 m, Gesamtlänge 24 m, Gesamthöhe 3,2 m.
## Ursprung an der Rumpfunterkante, Flugrichtung -Z.
##
## Die Außenhaut besteht aus einzelnen geschlossenen Blechsegmenten.
## Dreieckige Zuschnitte folgen den wechselnden Rumpfquerschnitten.
## Flügel, Gondeln, Verglasung und Tank haben getrennte Innenräume.
## Die Absorberfliesen sitzen auf einer dunklen Trägerschale.
##
## Die vollständige MeshKit-Implementierung lag dem Auftrag nicht bei.
## Die verwendeten Baukastenaufrufe und das Dreiecksbudget sind
## deshalb vor dem Import noch im Projekt zu prüfen.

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
const GLAS_DUNKEL := Color("47717e")
const GLAS_BLAU := Color("779da9")
const LICHT := Color("4a9fd8")
const CYAN := Color("62e4ed")
const EIS := Color("bdefff")
const GUMMI := Color("242c32")
const KUPFER := Color("b68a62")
const ABSORBER_A := Color("e4e8e8")
const ABSORBER_B := Color("e9eceb")
const ABSORBER_C := Color("dfe5e6")
const ABSORBER_D := Color("edf0ee")

const BLECH := 0.010
const SCHEIBE := 0.004
const SEITEN := [-1.0, 1.0]

# z, Halbbreite, Unterkante, Schulter unten, Schulter oben,
# Dachhöhe, relative Breite der unteren und oberen Dachkante.
const SPANTEN := [
	[-12.00, 0.080, 0.830, 0.875, 0.925, 0.970, 0.48, 0.44],
	[-11.55, 0.430, 0.660, 0.790, 1.010, 1.130, 0.62, 0.48],
	[-10.70, 0.910, 0.450, 0.690, 1.120, 1.340, 0.66, 0.58],
	[-9.60, 1.440, 0.280, 0.580, 1.250, 1.570, 0.70, 0.64],
	[-8.40, 1.940, 0.160, 0.490, 1.390, 1.850, 0.72, 0.68],
	[-7.10, 2.330, 0.080, 0.440, 1.490, 2.120, 0.74, 0.70],
	[-5.80, 2.590, 0.030, 0.410, 1.550, 2.310, 0.76, 0.72],
	[-4.20, 2.750, 0.000, 0.400, 1.570, 2.380, 0.78, 0.74],
	[-2.00, 2.820, 0.000, 0.400, 1.570, 2.400, 0.78, 0.75],
	[0.00, 2.850, 0.000, 0.400, 1.570, 2.390, 0.78, 0.75],
	[2.00, 2.850, 0.000, 0.400, 1.560, 2.340, 0.78, 0.75],
	[4.00, 2.800, 0.020, 0.410, 1.520, 2.240, 0.78, 0.74],
	[6.00, 2.680, 0.060, 0.430, 1.460, 2.080, 0.77, 0.73],
	[8.00, 2.500, 0.120, 0.470, 1.390, 1.890, 0.76, 0.71],
	[9.60, 2.270, 0.190, 0.510, 1.320, 1.730, 0.74, 0.69],
	[10.80, 2.000, 0.270, 0.550, 1.260, 1.580, 0.72, 0.68],
	[11.55, 1.780, 0.340, 0.580, 1.220, 1.480, 0.70, 0.68],
]


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_boot_stealth",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"lx_boot_stealth":
			_rumpf(k)
			_cockpit(k)
			_kabinenband(k)
			_ruecken(k)

			for s: float in SEITEN:
				_fluegel(k, s)
				_triebwerk(k, s)
				_leitwerk(k, s)
				_waermetauscher(k, s)
				_fahrwerk(k, s)

			_ftl(k)
			_zusatztank(k)
			_einstieg(k)
			_bugdetails(k)
			_sensoren(k)

		_:
			push_error("Unbekanntes Nachtschwalben-Modell: " + id)

	return k


# ---------------------------------------------------------------------------
# Materialien und geometrische Grundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [CHROM, GOLD, TITAN, SILBER, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GLAS, GLAS_BLAU, GLAS_DUNKEL]:
		k.mat(c, 0.20, 0.12)
	elif c in [LICHT, CYAN, EIS]:
		k.mat(c, 0.05, 0.16)
	elif c in [ABSORBER_A, ABSORBER_B, ABSORBER_C, ABSORBER_D]:
		k.mat(c, 0.04, 0.86)
	elif c in [FUGE, SCHWARZ, GUMMI]:
		k.mat(c, 0.04, 0.78)
	elif c in [KERAMIK, GRAPHIT]:
		k.mat(c, 0.24, 0.66)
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

	_rad(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, n)


static func _leiste(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	breite: float,
	tiefe: float,
	c: Color,
	referenz := Vector3.UP
) -> void:
	var d := b - a
	if d.length_squared() < 0.0000001:
		return

	var x := d.normalized()
	var z := x.cross(referenz)

	if z.length_squared() < 0.00001:
		z = x.cross(Vector3.BACK)

	if z.length_squared() < 0.00001:
		z = x.cross(Vector3.RIGHT)

	z = z.normalized()
	var y := z.cross(x).normalized()

	_stoff(k, c)
	k.push_x(Transform3D(Basis(x, y, z), (a + b) * 0.5))
	k.box(Vector3(d.length() + 0.010, breite, tiefe), 0.0)
	k.pop()


## Geschlossener dreieckiger Blechzuschnitt.
## Das lokale Zuschnittpolygon liegt in XY, die Dicke entlang Z.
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
	var normal := ab.cross(ac)

	if ab.length_squared() < 0.00000001:
		return
	if normal.length_squared() < 0.0000000001:
		return

	var x := ab.normalized()
	var z := normal.normalized()
	var y := z.cross(x).normalized()

	var profil := PackedVector2Array([
		Vector2.ZERO,
		Vector2(ab.length(), 0.0),
		Vector2(ac.dot(x), ac.dot(y)),
	])

	_stoff(k, farbe)
	k.push_x(Transform3D(Basis(x, y, z), a))
	k.extrude(profil, dicke, 0.0)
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
	# Zwei eigenständige Zuschnitte auch bei verwundenen Flächen.
	_dreieck(k, a, b, c, dicke, farbe)
	_dreieck(k, a, c, d, dicke, farbe)


static func _polygon(
	k: MeshKit,
	punkte: PackedVector2Array,
	dicke: float,
	farbe: Color,
	xf: Transform3D
) -> void:
	_stoff(k, farbe)
	k.push_x(xf)
	k.extrude(punkte, dicke, 0.0)
	k.pop()


static func _ring(
	k: MeshKit,
	mitte: Vector3,
	u: Vector3,
	v: Vector3,
	radius: float,
	staerke: float,
	farbe: Color,
	n := 32
) -> void:
	for i: int in n:
		var a := TAU * float(i) / float(n)
		var b := TAU * float(i + 1) / float(n)

		var p := mitte + (u * cos(a) + v * sin(a)) * radius
		var q := mitte + (u * cos(b) + v * sin(b)) * radius
		_stab(k, p, q, staerke, farbe, 8)


static func _ellipse(
	k: MeshKit,
	mitte: Vector3,
	u: Vector3,
	v: Vector3,
	ra: float,
	rb: float,
	staerke: float,
	farbe: Color,
	n := 36
) -> void:
	for i: int in n:
		var a := TAU * float(i) / float(n)
		var b := TAU * float(i + 1) / float(n)

		var p := mitte + u * (cos(a) * ra) + v * (sin(a) * rb)
		var q := mitte + u * (cos(b) * ra) + v * (sin(b) * rb)
		_stab(k, p, q, staerke, farbe, 8)


static func _farbe(i: int) -> Color:
	var farben: Array[Color] = [
		PERL, NEBEL, PERL, ELFEN, NEBEL, PERL, HELL, PERL,
	]
	return farben[posmod(i, farben.size())]


static func _fliesenfarbe(i: int) -> Color:
	var farben: Array[Color] = [
		ABSORBER_A, ABSORBER_B, ABSORBER_A,
		ABSORBER_C, ABSORBER_B, ABSORBER_D,
		ABSORBER_A, ABSORBER_B,
	]
	return farben[posmod(i, farben.size())]


# ---------------------------------------------------------------------------
# Rumpfquerschnitte
# ---------------------------------------------------------------------------

static func _schnitt(z: float) -> Array:
	if z <= float(SPANTEN[0][0]):
		return SPANTEN[0]

	for i: int in range(SPANTEN.size() - 1):
		var a: Array = SPANTEN[i]
		var b: Array = SPANTEN[i + 1]

		if z > float(b[0]):
			continue

		var t := inverse_lerp(float(a[0]), float(b[0]), z)
		var ergebnis: Array = []

		for j: int in a.size():
			ergebnis.push_back(lerpf(float(a[j]), float(b[j]), t))

		return ergebnis

	return SPANTEN[-1]


static func _profil(z: float) -> PackedVector3Array:
	var q := _schnitt(z)
	var w := float(q[1])
	var boden := float(q[2])
	var unten := float(q[3])
	var oben := float(q[4])
	var dach := float(q[5])
	var wb := w * float(q[6])
	var wd := w * float(q[7])

	var zwischen := lerpf(oben, dach, 0.71)
	var mitte := lerpf(oben, dach, 0.96)

	return PackedVector3Array([
		Vector3(0, dach, z),
		Vector3(wd * 0.60, mitte, z),
		Vector3(wd, zwischen, z),
		Vector3(w, oben, z),
		Vector3(w, unten, z),
		Vector3(wb, boden, z),
		Vector3(0, boden, z),
		Vector3(-wb, boden, z),
		Vector3(-w, unten, z),
		Vector3(-w, oben, z),
		Vector3(-wd, zwischen, z),
		Vector3(-wd * 0.60, mitte, z),
	])


static func _dachpunkt(x: float, z: float) -> Vector3:
	var p := _profil(z)
	var ax := absf(x)

	for i: int in 3:
		if ax <= p[i + 1].x:
			var t := inverse_lerp(p[i].x, p[i + 1].x, ax)
			return Vector3(x, lerpf(p[i].y, p[i + 1].y, t), z)

	return Vector3(x, p[3].y, z)


static func _seite(s: float, y: float, z: float) -> Vector3:
	var q := _schnitt(z)
	return Vector3(s * float(q[1]), y, z)


static func _rumpf(k: MeshKit) -> void:
	for i: int in range(SPANTEN.size() - 1):
		var za := float(SPANTEN[i][0])
		var zb := float(SPANTEN[i + 1][0])
		var a := _profil(za)
		var b := _profil(zb)

		for j: int in 12:
			var m := (j + 1) % 12

			# Die Cockpitverglasung ersetzt die obere Beplankung.
			if i >= 3 and i <= 5 and j in [0, 1, 10, 11]:
				continue

			# In diesen Feldern sitzen die Kabinenscheiben.
			if i >= 7 and i <= 10 and j in [3, 8]:
				continue

			var farbe := _farbe(i * 5 + j * 3)

			if j in [4, 5, 6, 7]:
				farbe = HELL if (i + j) % 3 == 0 else NEBEL

			if j in [0, 11] and i >= 7 and i <= 12:
				farbe = SILBER

			_haut(k, a[j], a[m], b[m], b[j], farbe)

		# Längsprofile entlang der Schulter und des Kiels.
		for j: int in [2, 3, 4, 5, 7, 8, 9, 10]:
			var p := a[j]
			var q := b[j]
			var innen_a := Vector3(-signf(p.x) * 0.015, 0.0, 0.0)
			var innen_b := Vector3(-signf(q.x) * 0.015, 0.0, 0.0)

			if j in [5, 7]:
				innen_a.y = 0.025
				innen_b.y = 0.025

			_leiste(
				k, p + innen_a, q + innen_b,
				0.035, 0.035, TITAN
			)

	# Spanten aus getrennten Profilstücken.
	for i: int in range(1, SPANTEN.size()):
		var z := float(SPANTEN[i][0])
		var p := _profil(z)
		var mitte := Vector3(0, (p[0].y + p[6].y) * 0.5, z)

		for j: int in 12:
			var m := (j + 1) % 12
			var a := p[j].move_toward(mitte, 0.024)
			var b := p[m].move_toward(mitte, 0.024)
			_leiste(k, a, b, 0.063, 0.034, SILBER, Vector3.BACK)

	# Bugabschluss und Maschinenraumabschluss.
	for z: float in [-12.0, 11.55]:
		var rand := _profil(z)
		var kern := Vector3(0, (rand[0].y + rand[6].y) * 0.5, z)

		for j: int in 12:
			var m := (j + 1) % 12
			var c := PERL if z < 0.0 else GRAPHIT
			_dreieck(k, kern, rand[j], rand[m], BLECH, c)

	# Schmale, zurückhaltende Lichtfugen entlang der Schultern.
	for s: float in SEITEN:
		for i: int in range(2, 15):
			var a := _profil(float(SPANTEN[i][0]))
			var b := _profil(float(SPANTEN[i + 1][0]))
			var j := 3 if s > 0.0 else 9
			var versatz := Vector3(s * 0.009, 0.006, 0)

			_stab(k, a[j] + versatz, b[j] + versatz, 0.016, FUGE)
			_stab(
				k, a[j] + versatz * 1.8,
				b[j] + versatz * 1.8,
				0.010, LICHT
			)


# ---------------------------------------------------------------------------
# Cockpit und seitliches Glasband
# ---------------------------------------------------------------------------

static func _cockpitpunkt(u: float, z: float) -> Vector3:
	var rand := _profil(z)
	var x := rand[2].x * u
	var p := _dachpunkt(x, z)

	var laenge := clampf((z + 9.60) / 3.80, 0.0, 1.0)
	var woelbung := sin(laenge * PI) * (1.0 - u * u) * 0.105
	p.y += woelbung

	return p


static func _cockpit(k: MeshKit) -> void:
	const NX := 16
	const NZ := 12

	for j: int in NZ:
		var za := lerpf(-9.60, -5.80, float(j) / float(NZ))
		var zb := lerpf(-9.60, -5.80, float(j + 1) / float(NZ))

		for i: int in NX:
			var ua := lerpf(-1.0, 1.0, float(i) / float(NX))
			var ub := lerpf(-1.0, 1.0, float(i + 1) / float(NX))

			var a := _cockpitpunkt(ua, za)
			var b := _cockpitpunkt(ub, za)
			var c := _cockpitpunkt(ub, zb)
			var d := _cockpitpunkt(ua, zb)

			var farbe := GLAS_BLAU
			if i in [0, 15] or j in [0, 11]:
				farbe = GLAS_DUNKEL
			elif i in [6, 7, 8, 9]:
				farbe = GLAS

			_haut(k, a, b, c, d, farbe, SCHEIBE)

	# Längsstreben des Panoramagitters.
	for i: int in range(NX + 1):
		var u := lerpf(-1.0, 1.0, float(i) / float(NX))
		var breit := 0.014 if i % 4 == 0 else 0.0055
		var farbe := CHROM if i % 4 == 0 else TITAN

		for j: int in NZ:
			var za := lerpf(-9.60, -5.80, float(j) / float(NZ))
			var zb := lerpf(-9.60, -5.80, float(j + 1) / float(NZ))
			_stab(
				k,
				_cockpitpunkt(u, za),
				_cockpitpunkt(u, zb),
				breit, farbe, 6
			)

	# Querstreben und obere Sonnenblende.
	for j: int in range(0, NZ + 1, 2):
		var z := lerpf(-9.60, -5.80, float(j) / float(NZ))
		var r := 0.019 if j in [0, NZ] else 0.005

		for i: int in NX:
			var ua := lerpf(-1.0, 1.0, float(i) / float(NX))
			var ub := lerpf(-1.0, 1.0, float(i + 1) / float(NX))

			_stab(
				k, _cockpitpunkt(ua, z), _cockpitpunkt(ub, z),
				r, TITAN, 6
			)

	for s: float in SEITEN:
		for j: int in NZ:
			var za := lerpf(-9.60, -5.80, float(j) / float(NZ))
			var zb := lerpf(-9.60, -5.80, float(j + 1) / float(NZ))
			var a := _cockpitpunkt(s, za)
			var b := _cockpitpunkt(s, zb)

			_stab(k, a, b, 0.032, PERL)
			_stab(k, a + Vector3.UP * 0.024, b + Vector3.UP * 0.024,
				0.010, LICHT)

	for i: int in NX:
		var u0 := lerpf(-1.0, 1.0, float(i) / float(NX))
		var u1 := lerpf(-1.0, 1.0, float(i + 1) / float(NX))

		_haut(
			k,
			_cockpitpunkt(u0, -6.00) + Vector3.UP * 0.012,
			_cockpitpunkt(u1, -6.00) + Vector3.UP * 0.012,
			_cockpitpunkt(u1, -5.80),
			_cockpitpunkt(u0, -5.80),
			GRAPHIT, 0.008
		)


static func _kabinenband(k: MeshKit) -> void:
	for s: float in SEITEN:
		for i: int in range(7, 11):
			var za := float(SPANTEN[i][0])
			var zb := float(SPANTEN[i + 1][0])
			var qa := _schnitt(za)
			var qb := _schnitt(zb)

			var unten_a := float(qa[3])
			var unten_b := float(qb[3])
			var oben_a := float(qa[4])
			var oben_b := float(qb[4])

			var fuss := 0.835
			var kopf := 1.420

			# Geschlossene Brüstung und schmale obere Einfassung.
			_haut(
				k,
				_seite(s, unten_a, za), _seite(s, fuss, za),
				_seite(s, fuss, zb), _seite(s, unten_b, zb),
				NEBEL
			)

			_haut(
				k,
				_seite(s, kopf, za), _seite(s, oben_a, za),
				_seite(s, oben_b, zb), _seite(s, kopf, zb),
				PERL
			)

			# Das achtere Feld an Steuerbord trägt die Einstiegsluke.
			if s > 0.0 and i == 10:
				_haut(
					k,
					_seite(s, fuss, za), _seite(s, kopf, za),
					_seite(s, kopf, zb), _seite(s, fuss, zb),
					ELFEN
				)
				continue

			for j: int in 6:
				var z0 := lerpf(za, zb, float(j) / 6.0)
				var z1 := lerpf(za, zb, float(j + 1) / 6.0)

				_haut(
					k,
					_seite(s, fuss, z0),
					_seite(s, kopf, z0),
					_seite(s, kopf, z1),
					_seite(s, fuss, z1),
					GLAS_BLAU if j % 3 else GLAS_DUNKEL,
					SCHEIBE
				)

				var r := 0.014 if j == 0 else 0.006
				_stab(
					k, _seite(s, fuss, z0), _seite(s, kopf, z0),
					r, TITAN, 6
				)

			for y: float in [fuss, 1.030, 1.225, kopf]:
				var r := 0.018 if y == fuss or y == kopf else 0.005
				_stab(
					k, _seite(s, y, za), _seite(s, y, zb),
					r, CHROM, 6
				)

			_stab(
				k, _seite(s, fuss, zb), _seite(s, kopf, zb),
				0.014, TITAN, 8
			)

			var lux := Vector3(s * 0.012, -0.024, 0)
			_stab(
				k, _seite(s, fuss, za) + lux,
				_seite(s, fuss, zb) + lux,
				0.009, LICHT
			)


# ---------------------------------------------------------------------------
# Dach und Absorberraster
# ---------------------------------------------------------------------------

static func _hex(
	k: MeshKit,
	p: Vector3,
	x: Vector3,
	z: Vector3,
	r: float,
	c: Color
) -> void:
	var u := x.normalized()
	var n := z.cross(u).normalized()
	var v := n.cross(u).normalized()

	if n.y < 0.0:
		n = -n
		v = -v

	var poly := PackedVector2Array()

	for i: int in 6:
		var a := TAU * float(i) / 6.0
		poly.push_back(Vector2(cos(a), sin(a)) * r)

	_polygon(
		k, poly, 0.012, c,
		Transform3D(Basis(u, v, n), p + n * 0.006)
	)


static func _ruecken(k: MeshKit) -> void:
	# Die Felder sitzen zwischen den tragenden Dachprofilen.
	var radius := 0.145
	var dz := sqrt(3.0) * radius
	var dx := 1.5 * radius

	for i: int in range(-8, 9):
		var x := float(i) * dx
		var versatz := dz * 0.5 if posmod(i, 2) == 1 else 0.0

		for j: int in 57:
			var z := -5.45 + float(j) * dz + versatz
			var q := _profil(z)

			if absf(x) + radius > q[2].x - 0.07:
				continue

			# Freier Rückenstreifen für Wartung und Sensoren.
			if absf(x) < 0.25 and z > 5.00:
				continue

			if absf(x) < 0.86 and z > -4.20 and z < -2.80:
				continue

			var p := _dachpunkt(x, z)
			var u := _dachpunkt(x + 0.015, z) - _dachpunkt(x - 0.015, z)
			var v := _dachpunkt(x, z + 0.015) - _dachpunkt(x, z - 0.015)

			_hex(k, p, u, v, radius - 0.004, _fliesenfarbe(i * 31 + j * 7))

	for s: float in SEITEN:
		for i: int in range(6, 15):
			var za := float(SPANTEN[i][0])
			var zb := float(SPANTEN[i + 1][0])
			var a := _profil(za)
			var b := _profil(zb)
			var j := 2 if s > 0.0 else 10

			_stab(k, a[j], b[j], 0.023, CHROM)
			_stab(
				k, a[j] + Vector3.UP * 0.016,
				b[j] + Vector3.UP * 0.016,
				0.011, LICHT
			)

	# Flache Wartungsfelder entlang der Mittellinie.
	for i: int in 5:
		var za := 5.10 + float(i) * 1.12
		var zb := za + 1.09

		var a := _dachpunkt(-0.19, za)
		var b := _dachpunkt(0.19, za)
		var c := _dachpunkt(0.19, zb)
		var d := _dachpunkt(-0.19, zb)

		_haut(k, a, b, c, d, PERL, 0.012)
		_stab(k, a, b, 0.009, FUGE, 6)

		for s: float in SEITEN:
			var p := _dachpunkt(s * 0.135, za + 0.12)
			_rad(k, p, Vector3.UP, 0.024, 0.019, TITAN, 8)


# ---------------------------------------------------------------------------
# Deltaflügel
# ---------------------------------------------------------------------------

## Der Flügel beginnt innerhalb der Rumpfschulter.
## Sechs Spannweitenstationen bilden das dünne, geknickte Profil.

const FLUEGEL_X := [1.65, 2.65, 3.70, 5.10, 6.55, 7.65, 8.50]
const FLUEGEL_VORN := [-7.40, -5.20, -2.70, 0.50, 3.90, 6.55, 8.65]
const FLUEGEL_HINTEN := [10.80, 11.15, 11.48, 11.64, 11.43, 11.16, 10.74]
const FLUEGEL_HOEHE := [1.04, 0.98, 0.91, 0.83, 0.78, 0.74, 0.71]
const FLUEGEL_DICKE := [0.98, 0.76, 0.58, 0.40, 0.26, 0.15, 0.065]


static func _wert(x: float, werte: Array) -> float:
	var ax := absf(x)

	for i: int in range(FLUEGEL_X.size() - 1):
		var a := float(FLUEGEL_X[i])
		var b := float(FLUEGEL_X[i + 1])

		if ax <= b:
			var t := clampf(inverse_lerp(a, b, ax), 0.0, 1.0)
			return lerpf(float(werte[i]), float(werte[i + 1]), t)

	return float(werte[-1])


static func _vorn(x: float) -> float:
	return _wert(x, FLUEGEL_VORN)


static func _hinten(x: float) -> float:
	return _wert(x, FLUEGEL_HINTEN)


static func _fluegelpunkt(x: float, t: float, oben: bool) -> Vector3:
	var z := lerpf(_vorn(x), _hinten(x), t)
	var y := _wert(x, FLUEGEL_HOEHE)
	var dicke := _wert(x, FLUEGEL_DICKE)

	var profil := 0.0

	if t < 0.13:
		profil = lerpf(0.055, 0.84, t / 0.13)
	elif t < 0.34:
		profil = lerpf(0.84, 1.0, (t - 0.13) / 0.21)
	elif t < 0.70:
		profil = lerpf(1.0, 0.66, (t - 0.34) / 0.36)
	else:
		profil = lerpf(0.66, 0.085, (t - 0.70) / 0.30)

	var anteil := 0.62 if oben else -0.38
	return Vector3(x, y + anteil * dicke * profil, z)


static func _fluegel_xyz(x: float, z: float) -> Vector3:
	var t := inverse_lerp(_vorn(x), _hinten(x), z)
	return _fluegelpunkt(x, clampf(t, 0.0, 1.0), true)


static func _fluegel(k: MeshKit, s: float) -> void:
	var stationen: Array[float] = []

	for i: int in range(FLUEGEL_X.size() - 1):
		var a := float(FLUEGEL_X[i])
		var b := float(FLUEGEL_X[i + 1])

		for j: int in 3:
			stationen.push_back(lerpf(a, b, float(j) / 3.0))

	stationen.push_back(8.50)

	var rippen: Array[float] = [
		0.0, 0.045, 0.13, 0.24, 0.34,
		0.49, 0.60, 0.70, 0.82, 0.90, 1.0,
	]

	for i: int in range(stationen.size() - 1):
		var x0 := s * stationen[i]
		var x1 := s * stationen[i + 1]

		for j: int in range(rippen.size() - 1):
			var t0 := rippen[j]
			var t1 := rippen[j + 1]

			for oben: bool in [true, false]:
				var a := _fluegelpunkt(x0, t0, oben)
				var b := _fluegelpunkt(x1, t0, oben)
				var c := _fluegelpunkt(x1, t1, oben)
				var d := _fluegelpunkt(x0, t1, oben)

				var farbe := _farbe(i * 7 + j * 3)

				if oben and j >= 2 and j <= 7:
					farbe = SILBER
				if j == 0:
					farbe = PERL
				if j >= 8:
					farbe = HELL if i % 3 == 0 else NEBEL

				_haut(k, a, b, c, d, farbe)

		# Vorderkante, Lichtleiter und schmale Trennfuge.
		var va := _fluegelpunkt(x0, 0.0, true)
		var vb := _fluegelpunkt(x1, 0.0, true)
		var ua := _fluegelpunkt(x0, 0.0, false)
		var ub := _fluegelpunkt(x1, 0.0, false)

		_haut(k, va, vb, ub, ua, CHROM)
		_stab(k, va, vb, 0.016, LICHT, 8)

		var ha := _fluegelpunkt(x0, 1.0, true)
		var hb := _fluegelpunkt(x1, 1.0, true)
		var la := _fluegelpunkt(x0, 1.0, false)
		var lb := _fluegelpunkt(x1, 1.0, false)

		_haut(k, ha, hb, lb, la, TITAN)

		# Getrennte Ruder mit zurückspringender Sägezahnkante.
		if i >= 4:
			var a := _fluegelpunkt(x0, 0.82, true)
			var b := _fluegelpunkt(x1, 0.82, true)
			_stab(k, a, b, 0.013, FUGE, 6)

			if i % 2 == 0:
				var m := (ha + hb) * 0.5 + Vector3(0, -0.008, 0.16)
				_dreieck(k, ha, hb, m, 0.012, NEBEL)
				_stab(k, ha, m, 0.009, TITAN, 6)
				_stab(k, m, hb, 0.009, TITAN, 6)

	# Äußere Abschlussrippe.
	for j: int in range(rippen.size() - 1):
		var t0 := rippen[j]
		var t1 := rippen[j + 1]
		var x := s * 8.495

		_haut(
			k,
			_fluegelpunkt(x, t0, true),
			_fluegelpunkt(x, t1, true),
			_fluegelpunkt(x, t1, false),
			_fluegelpunkt(x, t0, false),
			ELFEN
		)

	# Holme und Rippen unter der Außenhaut.
	for t: float in [0.13, 0.34, 0.70, 0.82]:
		for i: int in range(FLUEGEL_X.size() - 1):
			var x0 := s * float(FLUEGEL_X[i])
			var x1 := s * float(FLUEGEL_X[i + 1])

			_haut(
				k,
				_fluegelpunkt(x0, t, true),
				_fluegelpunkt(x1, t, true),
				_fluegelpunkt(x1, t, false),
				_fluegelpunkt(x0, t, false),
				TITAN, 0.012
			)

	for i: int in [1, 2, 3, 4, 5]:
		var x := s * float(FLUEGEL_X[i])

		for j: int in range(rippen.size() - 1):
			var t0 := rippen[j]
			var t1 := rippen[j + 1]
			_haut(
				k,
				_fluegelpunkt(x, t0, true),
				_fluegelpunkt(x, t1, true),
				_fluegelpunkt(x, t1, false),
				_fluegelpunkt(x, t0, false),
				SILBER, 0.009
			)

	_fluegelraster(k, s)
	_fluegelwurzel(k, s)


static func _fluegelraster(k: MeshKit, s: float) -> void:
	const R := 0.177

	var dx := R * 1.5
	var dz := sqrt(3.0) * R

	for i: int in 21:
		var ax := 2.98 + dx * float(i)
		var x := s * ax
		var start := _vorn(x)
		var ende := _hinten(x)
		var l := ende - start

		var versatz := dz * 0.5 if i % 2 else 0.0

		for j: int in 52:
			var z := -4.0 + dz * float(j) + versatz
			var t := (z - start) / l

			if t < 0.15 or t > 0.78:
				continue
			if ax > 8.22:
				continue
			if ax > 3.12 and ax < 5.22 and z > 3.00:
				continue

			var p := _fluegel_xyz(x, z)
			var u := _fluegel_xyz(x + 0.012, z) - _fluegel_xyz(x - 0.012, z)
			var v := _fluegel_xyz(x, z + 0.012) - _fluegel_xyz(x, z - 0.012)

			_hex(k, p, u, v, R - 0.005, _fliesenfarbe(i * 19 + j * 7))

	# Blaues Band vor den Klappenscharnieren.
	for i: int in range(1, FLUEGEL_X.size() - 1):
		var x0 := s * float(FLUEGEL_X[i])
		var x1 := s * float(FLUEGEL_X[i + 1])

		var a := _fluegelpunkt(x0, 0.80, true)
		var b := _fluegelpunkt(x1, 0.80, true)

		_stab(k, a, b, 0.015, GRAPHIT)
		_stab(k, a + Vector3.UP * 0.011, b + Vector3.UP * 0.011,
			0.008, LICHT)


static func _fluegelwurzel(k: MeshKit, s: float) -> void:
	# Übergangsbleche zwischen Rumpfschulter und Tragfläche.
	var zwerte: Array[float] = [
		-4.20, -3.30, -2.00, 0.00, 2.00, 4.00,
		6.00, 8.00, 9.60, 10.60,
	]

	for i: int in range(zwerte.size() - 1):
		var z0 := zwerte[i]
		var z1 := zwerte[i + 1]
		var q0 := _schnitt(z0)
		var q1 := _schnitt(z1)

		var x0 := float(q0[1])
		var x1 := float(q1[1])

		var a := Vector3(s * (x0 - 0.05), float(q0[4]) - 0.015, z0)
		var b := Vector3(s * (x1 - 0.05), float(q1[4]) - 0.015, z1)

		var xa := minf(x0 + 0.76, 2.68 + (z0 + 5.2) * 0.40)
		var xb := minf(x1 + 0.76, 2.68 + (z1 + 5.2) * 0.40)

		var c := _fluegel_xyz(s * xb, z1)
		var d := _fluegel_xyz(s * xa, z0)

		var ma := a.lerp(d, 0.47) + Vector3.UP * 0.055
		var mb := b.lerp(c, 0.47) + Vector3.UP * 0.055

		_haut(k, a, b, mb, ma, PERL)
		_haut(k, ma, mb, c, d, NEBEL)
		_stab(k, ma, mb, 0.012, SILBER, 6)


# ---------------------------------------------------------------------------
# Integrierte Triebwerksgondeln
# ---------------------------------------------------------------------------

## Querschnitt der Gondel, relativ zu ihrer Längsachse.
## z, halbe Breite, Bodenhöhe, Dachhöhe.

const GONDEL := [
	[2.80, 0.28, 0.945, 1.120],
	[3.35, 0.70, 0.895, 1.330],
	[4.10, 0.91, 0.850, 1.515],
	[5.10, 1.02, 0.800, 1.625],
	[6.45, 1.08, 0.755, 1.695],
	[7.85, 1.09, 0.710, 1.665],
	[9.20, 1.06, 0.675, 1.515],
	[10.55, 1.00, 0.650, 1.335],
	[11.35, 0.94, 0.640, 1.205],
]


static func _gondelprofil(s: float, i: int) -> PackedVector3Array:
	var q: Array = GONDEL[i]
	var z := float(q[0])
	var w := float(q[1])
	var y0 := float(q[2])
	var y1 := float(q[3])
	var x := s * 4.16

	return PackedVector3Array([
		Vector3(x - w * 0.72, y0, z),
		Vector3(x - w, lerpf(y0, y1, 0.24), z),
		Vector3(x - w * 0.94, lerpf(y0, y1, 0.73), z),
		Vector3(x - w * 0.70, y1, z),
		Vector3(x + w * 0.70, y1, z),
		Vector3(x + w * 0.94, lerpf(y0, y1, 0.73), z),
		Vector3(x + w, lerpf(y0, y1, 0.24), z),
		Vector3(x + w * 0.72, y0, z),
	])


static func _triebwerk(k: MeshKit, s: float) -> void:
	var x := s * 4.16

	for i: int in range(GONDEL.size() - 1):
		var a := _gondelprofil(s, i)
		var b := _gondelprofil(s, i + 1)

		for j: int in 8:
			var m := (j + 1) % 8

			# Offener Schlitz über dem geschwungenen Ansaugkanal.
			if j == 3 and i in [2, 3]:
				continue

			var c := PERL if j in [2, 3, 4] else NEBEL

			if i >= 6 and j in [0, 6, 7]:
				c = KERAMIK
			elif j == 7:
				c = TITAN

			_haut(k, a[j], a[m], b[m], b[j], c, 0.011)

		for j: int in [1, 2, 5, 6]:
			_stab(k, a[j], b[j], 0.017, SILBER, 8)

		if i >= 4:
			for j: int in [2, 5]:
				_stab(
					k, a[j] + Vector3.UP * 0.010,
					b[j] + Vector3.UP * 0.010,
					0.009, LICHT, 8
				)

	# Geschlossene Vorderkappe.
	var kappe := _gondelprofil(s, 0)
	var p := Vector3(x, 1.025, 2.80)

	for j: int in 8:
		_dreieck(k, p, kappe[j], kappe[(j + 1) % 8], BLECH, NEBEL)

	# Rippen der Verkleidung mit freiem Kanalquerschnitt.
	for i: int in [1, 2, 4, 5, 6, 7, 8]:
		var prof := _gondelprofil(s, i)

		for j: int in 8:
			if j == 3 and i in [2, 4]:
				continue
			_stab(k, prof[j], prof[(j + 1) % 8], 0.023, TITAN, 6)

	_einlass(k, s)
	_schubduese(k, s)

	# Wartungsdeckel mit versenkten Schnellverschlüssen.
	var a := _gondelprofil(s, 5)
	var b := _gondelprofil(s, 6)
	var a0 := a[3].lerp(a[4], 0.18)
	var a1 := a[3].lerp(a[4], 0.82)
	var b0 := b[3].lerp(b[4], 0.18)
	var b1 := b[3].lerp(b[4], 0.82)

	var auf := Vector3.UP * 0.009
	_haut(k, a0 + auf, a1 + auf, b1 + auf, b0 + auf, ELFEN, 0.012)

	for e: Array in [[a0, a1], [a1, b1], [b1, b0], [b0, a0]]:
		_stab(k, e[0] + auf, e[1] + auf, 0.009, FUGE, 6)

	for punkt: Vector3 in [a0, a1, b0, b1]:
		_rad(k, punkt + auf, Vector3.UP, 0.029, 0.025, CHROM, 10)


static func _einlass(k: MeshKit, s: float) -> void:
	var x := s * 4.16

	# S-förmig abgesenkter Kanalboden.
	var weg: Array[Vector3] = [
		Vector3(x, 1.515, 4.10),
		Vector3(x, 1.490, 4.36),
		Vector3(x, 1.400, 4.70),
		Vector3(x, 1.245, 5.05),
		Vector3(x, 1.110, 5.45),
		Vector3(x, 1.050, 5.90),
		Vector3(x, 1.065, 6.35),
		Vector3(x, 1.150, 6.85),
		Vector3(x, 1.180, 7.25),
	]

	for i: int in range(weg.size() - 1):
		var a := weg[i]
		var b := weg[i + 1]

		var wa := 0.637 + minf(float(i) * 0.020, 0.105)
		var wb := 0.637 + minf(float(i + 1) * 0.020, 0.105)

		_haut(
			k,
			a - Vector3.RIGHT * wa,
			a + Vector3.RIGHT * wa,
			b + Vector3.RIGHT * wb,
			b - Vector3.RIGHT * wb,
			GRAPHIT, 0.010
		)

		for seite: float in SEITEN:
			var oben_a := Vector3(
				x + seite * wa,
				lerpf(1.515, 1.695, clampf((a.z - 4.10) / 2.35, 0, 1)),
				a.z
			)
			var oben_b := Vector3(
				x + seite * wb,
				lerpf(1.515, 1.695, clampf((b.z - 4.10) / 2.35, 0, 1)),
				b.z
			)

			_haut(
				k,
				a + Vector3.RIGHT * seite * wa,
				b + Vector3.RIGHT * seite * wb,
				oben_b, oben_a,
				TITAN
			)

			_stab(k, oben_a, oben_b, 0.019, CHROM, 8)

	# Schmale Leitlamellen im offenen Ansaugfeld.
	for i: int in 11:
		var t := float(i) / 10.0
		var z := lerpf(4.38, 6.20, t)
		var y := lerpf(1.532, 1.665, t)
		var w := lerpf(1.34, 1.52, t)

		_b(
			k, Vector3(x, y - 0.036, z),
			Vector3(w, 0.012, 0.100),
			TITAN if i % 3 else SILBER,
			0.0, Vector3(-23.0, 0, 0)
		)

	# Einlauflippe und schmale Beleuchtung.
	_b(k, Vector3(x, 1.515, 4.10),
		Vector3(1.32, 0.044, 0.068), PERL, 0.010)
	_b(k, Vector3(x, 1.529, 4.071),
		Vector3(1.24, 0.014, 0.018), LICHT, 0.003)


static func _schubduese(k: MeshKit, s: float) -> void:
	var x := s * 4.16

	# Rechteckige, offene Düsenkehle.
	for seite: float in SEITEN:
		_b(
			k, Vector3(x + seite * 0.845, 0.935, 11.56),
			Vector3(0.045, 0.48, 0.52), GRAPHIT, 0.006
		)

	for y: float in [0.705, 1.165]:
		_b(k, Vector3(x, y, 11.53),
			Vector3(1.72, 0.025, 0.46), KERAMIK, 0.004)

	# Tief liegendes Leitraster.
	for i: int in 13:
		var xx := x - 0.78 + float(i) * 0.13
		_b(
			k, Vector3(xx, 0.935, 11.36),
			Vector3(0.014, 0.46, 0.13),
			TITAN, 0.0, Vector3(0, s * 9.0, 0)
		)

	# Vier voneinander getrennte Schubvektorklappen.
	for reihe: int in 2:
		for spalte: int in 2:
			var sx := -1.0 if spalte == 0 else 1.0
			var sy := -1.0 if reihe == 0 else 1.0
			var winkel := -sy * (6.0 + float(spalte) * 2.0 + s * 0.8)
			var y := 0.935 + sy * 0.218
			var xx := x + sx * 0.421

			var lager := Vector3(xx, y, 11.47)
			_rad(k, lager, Vector3.RIGHT, 0.036, 0.83, CHROM, 12)

			k.push(lager, Vector3(winkel, 0, 0))

			_b(k, Vector3(0, 0, 0.255),
				Vector3(0.818, 0.012, 0.510), KERAMIK)
			_b(k, Vector3(0, sy * 0.009, 0.247),
				Vector3(0.79, 0.012, 0.443), TITAN)

			for j: int in 5:
				_b(
					k, Vector3(-0.32 + float(j) * 0.16, sy * 0.020, 0.235),
					Vector3(0.018, 0.025, 0.44), GRAPHIT
				)

			_b(k, Vector3(0, 0, 0.501),
				Vector3(0.818, 0.024, 0.018), CHROM)
			k.pop()

	# Keramikfelder über der heißen Zone.
	for i: int in 10:
		var xx := x - 0.81 + float(i) * 0.18
		for j: int in 3:
			var z := 10.65 + float(j) * 0.23
			var y := 1.335 - (z - 10.55) * 0.1625

			_b(
				k, Vector3(xx, y + 0.008, z),
				Vector3(0.171, 0.012, 0.221),
				KERAMIK if (i + j) % 3 else TITAN,
				0.0, Vector3(9.23, 0, 0)
			)


# ---------------------------------------------------------------------------
# V-Leitwerk
# ---------------------------------------------------------------------------

static func _leitwerk(k: MeshKit, s: float) -> void:
	# Die äußere Neigung ist bereits in den Eckpunkten enthalten.
	var basis := Vector3(s * 2.30, 1.22, 7.38)
	var spitze := Vector3(s * 3.47, 2.624, 10.49)

	var vorn: Array[Vector3] = [
		basis,
		Vector3(s * 2.51, 1.55, 8.01),
		Vector3(s * 2.80, 1.91, 8.78),
		Vector3(s * 3.14, 2.30, 9.64),
		spitze,
	]

	var hinten: Array[Vector3] = [
		Vector3(s * 2.25, 1.18, 11.19),
		Vector3(s * 2.48, 1.55, 11.32),
		Vector3(s * 2.80, 1.91, 11.47),
		Vector3(s * 3.14, 2.30, 11.60),
		Vector3(s * 3.47, 2.624, 11.70),
	]

	for i: int in range(vorn.size() - 1):
		var sta := lerpf(0.097, 0.018, float(i) / 4.0)
		var stb := lerpf(0.097, 0.018, float(i + 1) / 4.0)

		for seite: float in SEITEN:
			var a := vorn[i] + Vector3.RIGHT * sta * seite
			var b := vorn[i + 1] + Vector3.RIGHT * stb * seite
			var c := hinten[i + 1] + Vector3.RIGHT * stb * seite
			var d := hinten[i] + Vector3.RIGHT * sta * seite

			var e := a.lerp(d, 0.72)
			var f := b.lerp(c, 0.72)

			_haut(k, a, b, f, e, PERL)
			_haut(k, e, f, c, d, NEBEL)

			_stab(k, e, f, 0.010, FUGE, 6)

			if seite == s:
				var p := a.lerp(d, 0.18)
				var q := b.lerp(c, 0.18)
				_stab(k, p, q, 0.013, LICHT, 8)

		_haut(
			k,
			vorn[i] - Vector3.RIGHT * sta,
			vorn[i] + Vector3.RIGHT * sta,
			vorn[i + 1] + Vector3.RIGHT * stb,
			vorn[i + 1] - Vector3.RIGHT * stb,
			CHROM
		)

		_haut(
			k,
			hinten[i] - Vector3.RIGHT * sta,
			hinten[i] + Vector3.RIGHT * sta,
			hinten[i + 1] + Vector3.RIGHT * stb,
			hinten[i + 1] - Vector3.RIGHT * stb,
			HELL
		)

		_stab(k, vorn[i], vorn[i + 1], 0.016, LICHT, 8)

	_haut(
		k,
		spitze - Vector3.RIGHT * 0.018,
		spitze + Vector3.RIGHT * 0.018,
		hinten[-1] + Vector3.RIGHT * 0.018,
		hinten[-1] - Vector3.RIGHT * 0.018,
		CHROM
	)

	# Anschlussbleche der Leitwerkswurzel.
	for i: int in 5:
		var z := 7.52 + float(i) * 0.72
		var x := s * (2.27 - float(i) * 0.008)

		_leiste(
			k, Vector3(x, 1.25, z),
			Vector3(x - s * 0.29, 1.47, z),
			0.080, 0.18, NEBEL
		)


# ---------------------------------------------------------------------------
# Ulterianischer Sprungantrieb
# ---------------------------------------------------------------------------

static func _ftl(k: MeshKit) -> void:
	var mitte := Vector3(0, 0.965, 11.69)
	const N := 48

	# Das flache Linsengehäuse bleibt in der Mitte offen.
	for i: int in N:
		var a := TAU * float(i) / float(N)
		var b := TAU * float(i + 1) / float(N)

		var va := Vector3(cos(a), sin(a), 0)
		var vb := Vector3(cos(b), sin(b), 0)

		var a0 := mitte + va * Vector3(1.55, 0.615, 0)
		var b0 := mitte + vb * Vector3(1.55, 0.615, 0)
		var a1 := mitte + va * Vector3(1.36, 0.525, 0)
		var b1 := mitte + vb * Vector3(1.36, 0.525, 0)

		var front := Vector3.BACK * 0.215
		var rueck := Vector3.FORWARD * 0.170

		_haut(k, a0 + front, b0 + front, b1 + front, a1 + front,
			PERL if i % 6 else ELFEN)
		_haut(k, a0 + rueck, b0 + rueck, b0 + front, a0 + front, SILBER)
		_haut(k, a1 + rueck, b1 + rueck, b1 + front, a1 + front, TITAN)
		_haut(k, a0 + rueck, b0 + rueck, b1 + rueck, a1 + rueck, GRAPHIT)

		if i % 4 == 0:
			_leiste(
				k, a0 + Vector3.BACK * 0.222,
				a1 + Vector3.BACK * 0.222,
				0.021, 0.028, GOLD, Vector3.BACK
			)

	_ellipse(k, mitte + Vector3.BACK * 0.223,
		Vector3.RIGHT, Vector3.UP, 1.43, 0.558, 0.017, LICHT, 48)

	# Zwei axial versetzte, gegenläufig gewickelte Spulen.
	for j: int in 2:
		var richtung := 1.0 if j == 0 else -1.0
		var z := 11.715 + float(j) * 0.107
		var rx := 1.205 - float(j) * 0.175
		var ry := 0.458 - float(j) * 0.070
		var zentrum := Vector3(0, 0.965, z)

		_ellipse(k, zentrum, Vector3.RIGHT, Vector3.UP,
			rx, ry, 0.043, GRAPHIT, 44)

		for i: int in 32:
			var a := TAU * float(i) / 32.0
			var b := a + richtung * 0.044

			var p := zentrum + Vector3(
				cos(a) * (rx - 0.046),
				sin(a) * (ry - 0.046), -0.038
			)
			var q := zentrum + Vector3(
				cos(b) * (rx + 0.046),
				sin(b) * (ry + 0.046), 0.038
			)

			_stab(k, p, q, 0.013, GOLD if i % 4 == 0 else KUPFER, 6)

		_ellipse(k, zentrum + Vector3.BACK * 0.038,
			Vector3.RIGHT, Vector3.UP, rx, ry, 0.011, CYAN, 44)

	# Käfig und Haltestege.
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var d := Vector3(cos(a), sin(a), 0)

		var aussen := mitte + d * Vector3(1.39, 0.54, 0)
		var innen := mitte + d * Vector3(0.63, 0.245, 0)

		_leiste(
			k, aussen + Vector3.BACK * 0.03,
			innen + Vector3.BACK * 0.13,
			0.045, 0.035, CHROM, Vector3.BACK
		)

		_stab(
			k, innen + Vector3.BACK * 0.13,
			innen + Vector3.FORWARD * 0.12,
			0.020, TITAN
		)

	# Geschliffener, linsenförmiger Kristallkern.
	var spitze := Vector3(0, 0.965, 11.992)
	var wurzel := Vector3(0, 0.965, 11.535)

	for i: int in 16:
		var a := TAU * float(i) / 16.0
		var b := TAU * float(i + 1) / 16.0

		var p := Vector3(0.65 * cos(a), 0.965 + 0.25 * sin(a), 11.80)
		var q := Vector3(0.65 * cos(b), 0.965 + 0.25 * sin(b), 11.80)

		_dreieck(k, p, q, spitze, 0.009, CYAN if i % 3 else EIS)
		_dreieck(k, q, p, wurzel, 0.009, GLAS_BLAU)

	_ellipse(k, Vector3(0, 0.965, 11.80),
		Vector3.RIGHT, Vector3.UP, 0.65, 0.25, 0.018, CHROM, 32)

	# Kühlrippen an den beiden seitlichen Befestigungen.
	for s: float in SEITEN:
		for i: int in 8:
			var y := 0.71 + float(i) * 0.069
			_b(k, Vector3(s * 1.545, y, 11.59),
				Vector3(0.27, 0.012, 0.29), TITAN)


# ---------------------------------------------------------------------------
# Linsenförmiger Zusatztank unter dem Kiel
# ---------------------------------------------------------------------------

static func _tankpunkt(a: float, t: float) -> Vector3:
	var z := 2.75 + 3.10 * t
	var profil := sqrt(maxf(0.0, 1.0 - t * t))

	return Vector3(
		0.79 * profil * cos(a),
		-0.205 + 0.335 * profil * sin(a),
		z
	)


static func _zusatztank(k: MeshKit) -> void:
	const N := 24
	const M := 16

	# Schmale Längsbleche folgen der Linsenwölbung.
	for i: int in M:
		var t0 := sin(lerpf(-PI * 0.5, PI * 0.5, float(i) / float(M)))
		var t1 := sin(lerpf(-PI * 0.5, PI * 0.5, float(i + 1) / float(M)))

		for j: int in N:
			var a := TAU * float(j) / float(N)
			var b := TAU * float(j + 1) / float(N)

			var p := _tankpunkt(a, t0)
			var q := _tankpunkt(b, t0)
			var r := _tankpunkt(b, t1)
			var u := _tankpunkt(a, t1)

			var farbe := NEBEL if j % 4 else PERL
			if j >= 14 and j <= 20:
				farbe = HELL if j % 2 else NEBEL

			_haut(k, p, q, r, u, farbe, 0.010)

	# Drei tragende Bügel mit Schnellverschlüssen.
	for t: float in [-0.62, 0.0, 0.62]:
		var f := sqrt(1.0 - t * t)
		var z := 2.75 + 3.10 * t
		var mitte := Vector3(0, -0.205, z)

		for i: int in 16:
			var a := PI + PI * float(i) / 16.0
			var b := PI + PI * float(i + 1) / 16.0

			var p := mitte + Vector3(cos(a) * 0.79 * f, sin(a) * 0.335 * f, 0)
			var q := mitte + Vector3(cos(b) * 0.79 * f, sin(b) * 0.335 * f, 0)

			_leiste(k, p, q, 0.088, 0.023, TITAN, Vector3.BACK)

		for s: float in SEITEN:
			var x := s * 0.79 * f
			var fuss := Vector3(x, -0.205, z)
			var oben := Vector3(x, 0.055, z)

			_leiste(k, fuss, oben, 0.092, 0.038, CHROM, Vector3.BACK)
			_b(k, Vector3(x, -0.026, z),
				Vector3(0.16, 0.080, 0.17), HELL, 0.012)
			_rad(k, Vector3(x, -0.072, z),
				Vector3.UP, 0.039, 0.032, GOLD, 12)

	# Füllstandsstreifen an der linken Flanke.
	for i: int in 12:
		var t0 := -0.54 + float(i) * 0.09
		var t1 := t0 + 0.09
		var p := _tankpunkt(PI + 0.38, t0)
		var q := _tankpunkt(PI + 0.38, t1)

		_stab(k, p, q, 0.023, GRAPHIT)
		_stab(k, p + Vector3.LEFT * 0.016,
			q + Vector3.LEFT * 0.016,
			0.011, CYAN if i < 8 else GLAS_DUNKEL)

	# Anschlussstutzen und zwei parallele Förderleitungen.
	for s: float in SEITEN:
		var x := s * 0.22
		_rad(k, Vector3(x, -0.045, 5.23),
			Vector3.UP, 0.080, 0.23, CHROM, 16)

		_rad(k, Vector3(x, -0.130, 5.23),
			Vector3.UP, 0.103, 0.035, TITAN, 16)

		_stab(k, Vector3(x, -0.10, 5.23),
			Vector3(x, 0.10, 5.67), 0.030, TITAN)


# ---------------------------------------------------------------------------
# Seitenluke und eingeklappte Rampe
# ---------------------------------------------------------------------------

static func _einstieg(k: MeshKit) -> void:
	var z := 2.98
	var q := _schnitt(z)
	var x := float(q[1])
	var mitte := Vector3(x + 0.012, 1.005, z)

	# Flacher Außenring, Dichtung und bündiges Türblatt.
	_rad(k, mitte, Vector3.RIGHT, 0.545, 0.025, FUGE, 48)
	_rad(k, mitte + Vector3.RIGHT * 0.011,
		Vector3.RIGHT, 0.511, 0.013, PERL, 48)

	_ring(k, mitte + Vector3.RIGHT * 0.019,
		Vector3.BACK, Vector3.UP, 0.530, 0.019, CHROM, 44)

	_ring(k, mitte + Vector3.RIGHT * 0.022,
		Vector3.BACK, Vector3.UP, 0.474, 0.008, TITAN, 40)

	# Dezentrale Anzeige und Berührungsfeld.
	_b(k, mitte + Vector3(0.027, 0.012, 0.301),
		Vector3(0.020, 0.245, 0.112), GRAPHIT, 0.006)

	for i: int in 4:
		_b(k, mitte + Vector3(0.039, 0.079 - float(i) * 0.045, 0.301),
			Vector3(0.008, 0.010, 0.071),
			CYAN if i == 0 else LICHT)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var p := mitte + Vector3(0.025, sin(a) * 0.505, cos(a) * 0.505)
		_rad(k, p, Vector3.RIGHT, 0.017, 0.020, TITAN, 8)

	# Die Rampe liegt flach an der unteren Rumpffacette.
	var a := Vector3(2.825, 0.464, 2.27)
	var b := Vector3(2.825, 0.464, 3.69)
	var c := Vector3(2.185, 0.035, 3.69)
	var d := Vector3(2.185, 0.035, 2.27)

	_haut(k, a, b, c, d, PERL, 0.012)

	for e: Array in [[a, b], [b, c], [c, d], [d, a]]:
		_stab(k, e[0], e[1], 0.016, TITAN, 8)

	for i: int in 7:
		var t := 0.10 + float(i) * 0.13
		var p := a.lerp(d, t)
		var r := b.lerp(c, t)
		_stab(k, p, r, 0.010, SILBER, 6)

	for t: float in [0.18, 0.50, 0.82]:
		_rad(k, a.lerp(b, t), Vector3.BACK, 0.042, 0.21, CHROM, 12)

	_stab(k, a + Vector3.RIGHT * 0.011,
		b + Vector3.RIGHT * 0.011, 0.010, LICHT)


# ---------------------------------------------------------------------------
# Klima-Wärmetauscher
# ---------------------------------------------------------------------------

static func _waermetauscher(k: MeshKit, s: float) -> void:
	var za := 5.00
	var zb := 7.35
	var y0 := 0.72
	var y1 := 1.30
	var versatz := Vector3(s * 0.016, 0, 0)

	var a := _seite(s, y0, za) + versatz
	var b := _seite(s, y1, za) + versatz
	var c := _seite(s, y1, zb) + versatz
	var d := _seite(s, y0, zb) + versatz

	_haut(k, a, b, c, d, SCHWARZ, 0.012)

	for e: Array in [[a, b], [b, c], [c, d], [d, a]]:
		_stab(k, e[0], e[1], 0.026, PERL, 8)

	for i: int in 27:
		var t := (float(i) + 0.5) / 27.0
		var z := lerpf(za, zb, t)
		var p := _seite(s, y0, z) + versatz * 1.4
		var q := _seite(s, y1, z + 0.054) + versatz * 1.4

		_leiste(k, p, q, 0.025, 0.043,
			TITAN if i % 4 else SILBER, Vector3.BACK)

	for i: int in 5:
		var y := lerpf(y0, y1, float(i + 1) / 6.0)
		var p := _seite(s, y, za) + versatz * 2.4
		var q := _seite(s, y, zb) + versatz * 2.4

		_stab(k, p, q, 0.008, CHROM, 6)

	for z: float in [5.10, 7.25]:
		var p := _seite(s, y1, z) + versatz * 1.6
		_rad(k, p, Vector3.RIGHT, 0.031, 0.047, GOLD, 10)


# ---------------------------------------------------------------------------
# Eingefahrenes Fahrwerk
# ---------------------------------------------------------------------------

static func _fahrwerk(k: MeshKit, s: float) -> void:
	for z: float in [-4.25, 6.85]:
		var q := _schnitt(z)
		var y := float(q[2])
		var x := s * (1.38 if z < 0.0 else 1.51)

		# Innenliegende Schwenklager und Federbein.
		_rad(k, Vector3(x, y + 0.12, z - 0.57),
			Vector3.RIGHT, 0.093, 0.48, TITAN, 16)

		_stab(
			k, Vector3(x, y + 0.12, z - 0.57),
			Vector3(x, y + 0.13, z + 0.42),
			0.065, CHROM, 12
		)

		_rad(k, Vector3(x, y + 0.10, z + 0.42),
			Vector3.UP, 0.205, 0.086, GUMMI, 20)

		# Versenkte Klappenkontur und zwei getrennte Türhälften.
		var za := z - 0.79
		var zb := z + 0.79
		var ya := float(_schnitt(za)[2])
		var yb := float(_schnitt(zb)[2])

		for j: int in 2:
			var xa := x - 0.325 + float(j) * 0.330
			var xb := xa + 0.320
			var a := Vector3(xa, ya - 0.008, za)
			var b := Vector3(xb, ya - 0.008, za)
			var c := Vector3(xb, yb - 0.008, zb)
			var d := Vector3(xa, yb - 0.008, zb)

			_haut(k, a, b, c, d, NEBEL if j == 0 else PERL, 0.012)

			for e: Array in [[a, b], [b, c], [c, d], [d, a]]:
				_stab(k, e[0], e[1], 0.008, FUGE, 6)

			for t: float in [0.14, 0.86]:
				var p := a.lerp(d, t) + Vector3.RIGHT * 0.047
				_rad(k, p, Vector3.UP, 0.020, 0.020, SILBER, 8)


# ---------------------------------------------------------------------------
# Bug, Lichtleiter und Sensoren
# ---------------------------------------------------------------------------

static func _bugdetails(k: MeshKit) -> void:
	# Die schmale Nase trägt zwei symmetrische Lichtbänder.
	for s: float in SEITEN:
		for i: int in range(1, 4):
			var a := _profil(float(SPANTEN[i][0]))
			var b := _profil(float(SPANTEN[i + 1][0]))
			var j := 2 if s > 0.0 else 10

			_stab(k, a[j], b[j], 0.016, CHROM)
			_stab(
				k,
				a[j] + Vector3.UP * 0.012,
				b[j] + Vector3.UP * 0.012,
				0.010, LICHT
			)

	# Flächenbündige optische Felder unter der Cockpitkante.
	for i: int in 7:
		var x := -0.75 + float(i) * 0.25
		var p := _dachpunkt(x, -10.12)
		var q := _dachpunkt(x, -9.83)
		var d := (q - p).normalized()
		var normal := d.cross(Vector3.RIGHT).normalized()

		if normal.y < 0.0:
			normal = -normal

		var mitte := (p + q) * 0.5

		_rad(k, mitte, normal, 0.092, 0.036, GRAPHIT, 16)
		_rad(k, mitte + normal * 0.017,
			normal, 0.073, 0.012, GLAS, 16)
		_rad(k, mitte + normal * 0.024,
			normal, 0.047, 0.008, EIS, 16)

	# Untere Navigationsoptik.
	for s: float in SEITEN:
		var p := Vector3(s * 0.45, 0.454, -10.70)
		_rad(k, p, Vector3.UP, 0.085, 0.042, TITAN, 12)
		_rad(k, p - Vector3.UP * 0.022,
			Vector3.UP, 0.062, 0.012, GLAS_DUNKEL, 12)


static func _sensoren(k: MeshKit) -> void:
	# Flacher Sensorrücken unmittelbar hinter dem Cockpit.
	var za := -4.12
	var zb := -2.91
	var breite := 0.74

	var a := _dachpunkt(-breite, za)
	var b := _dachpunkt(breite, za)
	var c := _dachpunkt(breite, zb)
	var d := _dachpunkt(-breite, zb)

	var aa := a + Vector3.UP * 0.067
	var bb := b + Vector3.UP * 0.067
	var cc := c + Vector3.UP * 0.095
	var dd := d + Vector3.UP * 0.095

	_haut(k, a, b, bb, aa, GLAS_DUNKEL, SCHEIBE)
	_haut(k, b, c, cc, bb, NEBEL)
	_haut(k, c, d, dd, cc, PERL)
	_haut(k, d, a, aa, dd, NEBEL)
	_haut(k, aa, bb, cc, dd, PERL)

	for e: Array in [[aa, bb], [bb, cc], [cc, dd], [dd, aa]]:
		_stab(k, e[0], e[1], 0.012, CHROM, 6)

	# Drei unterschiedliche optische Baugruppen.
	for i: int in 3:
		var x := -0.42 + float(i) * 0.42
		var p := _dachpunkt(x, za) + Vector3(0, 0.034, -0.006)

		if i == 1:
			_b(k, p, Vector3(0.25, 0.046, 0.039), GRAPHIT, 0.005)
			_b(k, p + Vector3.FORWARD * 0.020,
				Vector3(0.21, 0.012, 0.010), CYAN)
		else:
			_rad(k, p, Vector3.BACK, 0.042, 0.050, TITAN, 16)
			_rad(k, p + Vector3.FORWARD * 0.026,
				Vector3.BACK, 0.032, 0.012,
				GLAS if i == 0 else GLAS_BLAU, 16)

	# Zwei flache, facettierte Kommunikationsantennen.
	for s: float in SEITEN:
		var p := _dachpunkt(s * 0.93, 1.20)
		var q := _dachpunkt(s * 0.93, 2.45)
		var a0 := p + Vector3.LEFT * 0.045
		var a1 := p + Vector3.RIGHT * 0.045
		var b0 := q + Vector3.LEFT * 0.045
		var b1 := q + Vector3.RIGHT * 0.045
		var spitze := q + Vector3(0, 0.155, -0.18)

		_dreieck(k, a0, b0, spitze, 0.009, PERL)
		_dreieck(k, a1, spitze, b1, 0.009, NEBEL)
		_dreieck(k, a0, spitze, a1, 0.009, CHROM)
		_dreieck(k, b0, b1, spitze, 0.009, HELL)
		_haut(k, a0, a1, b1, b0, TITAN)

		_stab(k, p, spitze, 0.009, LICHT, 6)

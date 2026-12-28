extends RefCounted

## Acht räumliche Entwurfsskizzen für kleine Arbeitsboote.
## Meter, +Y oben, -Z Bug, -X Backbord.
## Die offenen Fassungen behalten sämtliche Bezugspunkte.

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const STAHL := Color("77858b")
const EISEN := Color("384349")
const GRAPHIT := Color("222a32")
const REIFEN := Color("172025")
const ALU := Color("bfcbcc")
const CHROM := Color("d9e3e1")
const KUPFER := Color("bd7446")
const MESSING := Color("cda25d")
const HOLZ := Color("98633d")
const SEGEL := Color("ded1aa")
const LEDER := Color("704432")
const FENSTER := Color("224957")
const GLAS := Color("477b84")
const BILD := Color("101e27")
const KABEL := Color("20232c")
const DATEN := Color("37949c")
const STROM := Color("d85c34")
const ROHR := Color("c79854")
const VENTIL := Color("b82e29")
const WARM := Color("ffdba0")
const KALT := Color("a5eaff")
const GRUEN := Color("8aefb1")
const ROT := Color("ff5348")
const WEISS := Color("f0eee3")
const OCKER := Color("dda42b")


# ---------------------------------------------------------------------------
# Katalog
# ---------------------------------------------------------------------------

static func ids() -> PackedStringArray:
	return PackedStringArray([
		"kz_karren_a",
		"kz_karren_b",
		"kz_flickkahn_a",
		"kz_flickkahn_b",
		"kz_greifer_a",
		"kz_greifer_b",
		"kz_geruestkahn_a",
		"kz_geruestkahn_b",
	])


static func texte() -> Dictionary:
	return {
		"kz_karren_a": [
			"Stelze",
			"HBS Schwerlastwerke",
			"Zwei hohe Portale fahren über die Ladung und heben sie zwischen getrennte Maschinenkufen."
		],
		"kz_karren_b": [
			"Bonbon",
			"Ostrava Hausgeräte und Transport",
			"Ein flacher Lieferschlitten mit quer eingeschobener Fracht, Panoramakanzel und herausziehbarer Heckmaschine."
		],
		"kz_flickkahn_a": [
			"Nahtfalter",
			"Senda Orbitaltechnik",
			"Zwei gebogene Werkzeugflügel umschließen die Schadstelle. Der Schweißer sitzt genau zwischen ihren Spitzen."
		],
		"kz_flickkahn_b": [
			"Nähstube",
			"Neri & Töchter",
			"Eine schwimmende Werkstatt öffnet ihre gesamte Breitseite. Werkzeug und Maschinen hängen an einer gemeinsamen Laufschiene."
		],
		"kz_greifer_a": [
			"Kieferbruch",
			"Bruch & Söhne Bergegesellschaft",
			"Ein versetzter Baggerarm reißt Wrackstücke los. Die niedrige Seitenkabine schaut unter dem Ausleger hindurch."
		],
		"kz_greifer_b": [
			"Sehne",
			"Vektra, Baureihe 9",
			"Ein geschwungener Unterkiefer trägt eine vierblättrige Präzisionskralle. Der Pilot schwebt über dem Greifpunkt."
		],
		"kz_geruestkahn_a": [
			"Lot 17",
			"Nordlicht Vermessungsbau",
			"Ein schiefer, begehbarer Messturm mit drei Arbeitsbühnen, ausladenden Stützarmen und freistehendem Peilkopf."
		],
		"kz_geruestkahn_b": [
			"Sonnenuhr",
			"Meridian Instrumentenmanufaktur",
			"Ein offener Messring umschließt den Prüfling. Kleine Arbeitskörbe fahren zwischen den optischen Messstationen."
		],
	}


static func build(id: String, offen: bool = false) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"kz_karren_a":
			_stelze(k, offen)
		"kz_karren_b":
			_bonbon(k, offen)
		"kz_flickkahn_a":
			_nahtfalter(k, offen)
		"kz_flickkahn_b":
			_naehstube(k, offen)
		"kz_greifer_a":
			_kieferbruch(k, offen)
		"kz_greifer_b":
			_sehne(k, offen)
		"kz_geruestkahn_a":
			_lot(k, offen)
		"kz_geruestkahn_b":
			_sonnenuhr(k, offen)
		_:
			push_error("Unbekannte Bootsskizze: " + id)

	return k


# ---------------------------------------------------------------------------
# Zeichenwerkzeuge
# ---------------------------------------------------------------------------

static func v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func _mat(k: MeshKit, c: Color, e: float = 0.0) -> void:
	if e > 0.0:
		k.mat(c, 0.10, 0.19, e)
	elif c in [STAHL, EISEN, ALU, CHROM, KUPFER, MESSING, ROHR]:
		k.mat(c, 0.79, 0.35)
	elif c in [KABEL, REIFEN, LEDER, SEGEL, HOLZ]:
		k.mat(c, 0.025, 0.79)
	elif c in [FENSTER, GLAS, BILD]:
		k.mat(c, 0.27, 0.15, 0.32)
	else:
		k.mat(c, 0.29, 0.49)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase: float = 0.025, rot: Vector3 = Vector3.ZERO,
	e: float = 0.0
) -> void:
	_mat(k, c, e)
	k.push(p, rot).box(mass, fase).pop()


static func _ei(
	k: MeshKit, p: Vector3, radien: Vector3, c: Color,
	e: float = 0.0, rot: Vector3 = Vector3.ZERO
) -> void:
	_mat(k, c, e)
	k.push(p, rot).ellipsoid(radien, 24, 14).pop()


static func _rad(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, h: float, c: Color,
	n: int = 16, e: float = 0.0, r2: float = -1.0
) -> void:
	_mat(k, c, e)
	k.push_dir(p, d).cyl(r, h, n, minf(0.018, r * 0.10), r2).pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n: int = 10
) -> void:
	var d := b - a
	if d.length_squared() < 0.000001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, n)


static func _holm(
	k: MeshKit, a: Vector3, b: Vector3,
	breite: float, tiefe: float, c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.000001:
		return
	_mat(k, c)
	k.push_dir((a + b) * 0.5, d)
	k.box(v(breite, d.length() + 0.018, tiefe), 0.024)
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, draht: float, c: Color,
	e: float = 0.0, n: int = 32
) -> void:
	_mat(k, c, e)
	k.push_dir(p, d).torus(r, draht, n, 8).pop()


static func _schlauch(
	k: MeshKit, punkte: Array, r: float, c: Color,
	e: float = 0.0, sub: int = 5
) -> void:
	var weg := MeshKit.smooth_points(PackedVector3Array(punkte), sub)
	_mat(k, c, e)
	k.tube(weg, r, 8, true)


static func _grundriss(
	k: MeshKit, y: float, punkte: Array,
	dicke: float, c: Color, fase: float = 0.025
) -> void:
	_mat(k, c)
	k.push(Y * y, v(90, 0, 0))
	k.extrude(PackedVector2Array(punkte), dicke, fase)
	k.pop()


static func _seitenriss(
	k: MeshKit, x: float, punkte: Array,
	dicke: float, c: Color, fase: float = 0.025
) -> void:
	# Die Punkte beschreiben Z und Y.
	_mat(k, c)
	k.push(X * x, v(0, -90, 0))
	k.extrude(PackedVector2Array(punkte), dicke, fase)
	k.pop()


static func _haut(
	k: MeshKit, a: Vector3, b: Vector3,
	c: Vector3, d: Vector3, farbe: Color,
	e: float = 0.0, dicke: float = 0.055
) -> void:
	var n := (b - a).cross(d - a).normalized()
	if n.length_squared() < 0.5:
		return

	var p := PackedVector3Array([a, b, c, d])
	var t := n * dicke * 0.5
	_mat(k, farbe, e)

	for s: float in [-1.0, 1.0]:
		var normal := n * s
		k.quad(
			k.vert(a + t * s, normal),
			k.vert(b + t * s, normal),
			k.vert(c + t * s, normal),
			k.vert(d + t * s, normal)
		)

	for i: int in 4:
		var j := (i + 1) % 4
		var rand := (p[j] - p[i]).cross(n).normalized()
		k.quad(
			k.vert(p[i] - t, rand, 0.5),
			k.vert(p[j] - t, rand, 0.5),
			k.vert(p[j] + t, rand, 0.5),
			k.vert(p[i] + t, rand, 0.5)
		)


static func _schrift(
	k: MeshKit, p: Vector3, rot: Vector3,
	text: String, hoehe: float, c: Color
) -> void:
	_mat(k, c)
	k.push(p, rot).label(text, hoehe).pop()


static func _lampe(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float = 0.13, c: Color = WARM
) -> void:
	var n := d.normalized()
	_rad(k, p, n, r * 1.24, r * 1.55, GRAPHIT, 12)
	_rad(k, p + n * r * 0.79, n, r, r * 0.18, c, 16, 2.4)
	_ring(k, p + n * r * 0.85, n, r * 1.05, r * 0.09, ALU)


static func _leiter(
	k: MeshKit, a: Vector3, b: Vector3,
	quer: Vector3, breite: float, c: Color
) -> void:
	var halb := quer.normalized() * breite * 0.5
	for s: float in [-1.0, 1.0]:
		_stab(k, a + halb * s, b + halb * s, 0.039, c)
	var anzahl := maxi(2, roundi(a.distance_to(b) / 0.30))
	for i: int in range(1, anzahl):
		var p := a.lerp(b, float(i) / float(anzahl))
		_stab(k, p - halb, p + halb, 0.027, ALU)


static func _gelaender(
	k: MeshKit, a: Vector3, b: Vector3, c: Color,
	hoehe: float = 0.94
) -> void:
	var anzahl := maxi(1, ceili(a.distance_to(b) / 1.28))
	for i: int in range(anzahl + 1):
		var p := a.lerp(b, float(i) / float(anzahl))
		_stab(k, p, p + Y * hoehe, 0.034, c)
	for h: float in [0.46, 1.0]:
		_stab(k, a + Y * hoehe * h, b + Y * hoehe * h, 0.032, c)


static func _haspel(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, breite: float, c: Color, seil: Color
) -> void:
	k.push_dir(p, d)
	_rad(k, Vector3.ZERO, Y, r * 0.47, breite, EISEN, 20)
	for s: float in [-1.0, 1.0]:
		_rad(k, Y * s * breite * 0.48, Y, r, 0.063, c, 20)
		_rad(k, Y * s * breite * 0.55, Y, r * 0.25, 0.12, STAHL, 12)
	var n := maxi(4, roundi(breite / 0.064))
	for i: int in n:
		var y := (float(i) / float(n - 1) - 0.5) * breite * 0.77
		_ring(k, Y * y, Y, r * 0.73, 0.038, seil, 0.0, 20)
	k.pop()


static func _fachwerk(
	k: MeshKit, a: Vector3, b: Vector3,
	versatz: Vector3, n: int, r: float, c: Color
) -> void:
	_stab(k, a, b, r, c)
	_stab(k, a + versatz, b + versatz, r, c)
	for i: int in n:
		var p := a.lerp(b, float(i) / float(n))
		var q := a.lerp(b, float(i + 1) / float(n))
		if i % 2 == 0:
			_stab(k, p, q + versatz, r * 0.62, c)
		else:
			_stab(k, p + versatz, q, r * 0.62, c)


# ---------------------------------------------------------------------------
# Mensch und Arbeitsplätze
# ---------------------------------------------------------------------------

static func _figur(
	k: MeshKit, fuss: Vector3, winkel: float = 0.0,
	anzug: Color = OCKER
) -> void:
	# Die Helmoberkante liegt genau 1,75 m über der Standfläche.
	k.push(fuss, v(0, winkel, 0))

	for s: float in [-1.0, 1.0]:
		var x := s * 0.125
		var z := s * 0.052
		_b(k, v(x, 0.076, z - 0.043), v(0.19, 0.152, 0.31),
			REIFEN, 0.038)
		_stab(k, v(x, 0.13, z), v(x, 0.53, z), 0.089, GRAPHIT)
		_stab(k, v(x, 0.52, z), v(x * 0.82, 0.91, 0),
			0.108, anzug)
		_ei(k, v(x, 0.50, z - 0.055), v(0.097, 0.105, 0.072), ALU)

	_ei(k, v(0, 0.94, 0), v(0.244, 0.184, 0.165), GRAPHIT)
	_rad(k, v(0, 1.195, 0), Y, 0.206, 0.46, anzug, 12, 0.0, 0.252)

	_b(k, v(0, 1.205, 0.178), v(0.345, 0.39, 0.15),
		STAHL, 0.049)
	_b(k, v(0, 1.292, -0.212), v(0.26, 0.13, 0.058),
		WEISS, 0.015)

	for s: float in [-1.0, 1.0]:
		var a := v(0.236 * s, 1.333, 0)
		var b := v(0.31 * s, 1.095, -0.053)
		var c := v(0.318 * s, 0.897, -0.16)
		_ei(k, a, v(0.111, 0.115, 0.118), anzug)
		_stab(k, a, b, 0.083, anzug)
		_stab(k, b, c, 0.077, WEISS)
		_ei(k, c, v(0.08, 0.103, 0.077), REIFEN)

	_rad(k, Y * 1.441, Y, 0.172, 0.087, ALU)
	_ei(k, Y * 1.58, v(0.173, 0.17, 0.184), WEISS)
	_ei(k, v(0, 1.587, -0.102), v(0.15, 0.106, 0.114),
		FENSTER, 0.25)

	k.pop()


static func _sitz(
	k: MeshKit, p: Vector3, winkel: float,
	c: Color, schale: Color = STAHL
) -> void:
	k.push(p, v(0, winkel, 0))
	_rad(k, Y * 0.058, Y, 0.325, 0.116, schale)
	_rad(k, Y * 0.283, Y, 0.118, 0.36, EISEN)
	_b(k, Y * 0.493, v(0.68, 0.155, 0.65), schale, 0.056)
	_b(k, v(0, 0.59, -0.024), v(0.604, 0.135, 0.578), c, 0.061)
	_b(k, v(0, 0.935, 0.29), v(0.666, 0.84, 0.154),
		schale, 0.068, v(9, 0, 0))
	_b(k, v(0, 0.963, 0.208), v(0.574, 0.664, 0.108),
		c, 0.044, v(9, 0, 0))
	_b(k, v(0, 1.377, 0.36), v(0.406, 0.202, 0.182), c, 0.062)
	for s: float in [-1.0, 1.0]:
		_b(k, v(s * 0.35, 0.751, 0), v(0.083, 0.093, 0.468),
			schale, 0.027)
		_stab(k, v(s * 0.322, 0.51, 0.16),
			v(s * 0.35, 0.75, 0.16), 0.044, EISEN)
	k.pop()


static func _pult(
	k: MeshKit, p: Vector3, winkel: float,
	w: float, c: Color, licht: Color = KALT
) -> void:
	k.push(p, v(0, winkel, 0))

	for s: float in [-1.0, 1.0]:
		_b(k, v(s * w * 0.36, 0.415, 0),
			v(0.146, 0.83, 0.355), EISEN, 0.023)

	_b(k, Y * 0.851, v(w, 0.215, 0.575), c, 0.058)
	_b(k, v(0, 1.068, -0.153), v(w * 0.91, 0.412, 0.164),
		GRAPHIT, 0.036, v(-16, 0, 0))

	for i: int in 3:
		var x := (i - 1) * w * 0.287
		_b(k, v(x, 1.078, -0.061), v(w * 0.26, 0.296, 0.028),
			BILD, 0.011, v(-16, 0, 0))
		for j: int in 4:
			var y := 0.995 + j * 0.051
			_b(k, v(x, y, -0.018 - (y - 1.078) * 0.287),
				v(w * (0.10 + 0.025 * ((j + i) % 4)), 0.014, 0.012),
				licht, 0.002, v(-16, 0, 0), 0.86)

	for i: int in 7:
		var x := (i - 3) * w * 0.105
		_rad(k, v(x, 0.978, 0.17), Y, 0.039, 0.056,
			ROT if i == 0 else ALU, 8)

	_stab(k, v(w * 0.41, 0.928, 0.15),
		v(w * 0.41, 1.117, 0.24), 0.025, CHROM)
	_ei(k, v(w * 0.41, 1.117, 0.24), v(0.049, 0.084, 0.051), REIFEN)

	k.pop()


static func _schrank(
	k: MeshKit, p: Vector3, winkel: float,
	c: Color, h: float = 1.55
) -> void:
	k.push(p, v(0, winkel, 0))
	_b(k, Y * h * 0.5, v(0.72, h, 0.51), c, 0.055)

	for i: int in 5:
		var y := h * (0.13 + i * 0.182)
		_b(k, v(0, y, 0.269), v(0.627, h * 0.151, 0.069),
			GRAPHIT, 0.016)
		_b(k, v(-0.104, y, 0.31), v(0.306, 0.042, 0.028),
			STAHL, 0.008)
		for j: int in 3:
			_rad(k, v(0.115 + j * 0.067, y, 0.316),
				Z, 0.018, 0.024, GRUEN if i != 3 else WARM, 8, 1.1)

	k.pop()


static func _werkbank(
	k: MeshKit, p: Vector3, winkel: float,
	w: float, c: Color
) -> void:
	k.push(p, v(0, winkel, 0))

	for s: float in [-1.0, 1.0]:
		_b(k, v(s * w * 0.414, 0.425, 0),
			v(0.14, 0.85, 0.62), c)
	_b(k, Y * 0.877, v(w, 0.104, 0.79), HOLZ, 0.026)

	_b(k, v(0, 1.435, -0.357), v(w * 0.96, 1.04, 0.078),
		c, 0.031)

	for i: int in 8:
		var x := (float(i) - 3.5) * w * 0.108
		var h := 0.25 + float(i % 3) * 0.083
		_stab(k, v(x, 1.686, -0.289), v(x, 1.686 - h, -0.289),
			0.026, ALU)
		_ring(k, v(x, 1.722, -0.289), Z, 0.052, 0.017, STAHL, 0.0, 12)
		_rad(k, v(x, 1.66 - h, -0.289), Y,
			0.042, 0.156, VENTIL if i % 3 else OCKER)

	_b(k, v(-w * 0.23, 1.018, 0.081),
		v(0.432, 0.186, 0.315), GRAPHIT, 0.03)
	_stab(k, v(-w * 0.23, 1.10, 0.081),
		v(-w * 0.23, 1.266, 0.081), 0.047, STAHL)

	_b(k, v(w * 0.28, 1.076, 0.037), v(0.337, 0.298, 0.363),
		EISEN, 0.041)
	_b(k, v(w * 0.28, 1.096, 0.229), v(0.248, 0.097, 0.026),
		KALT, 0.008, Vector3.ZERO, 0.79)

	k.pop()


# ---------------------------------------------------------------------------
# Maschinen und verfolgbar verlegte Leitungen
# ---------------------------------------------------------------------------

static func _tank(
	k: MeshKit, p: Vector3, r: float, l: float,
	c: Color, d: Vector3 = Vector3.BACK
) -> void:
	k.push_dir(p, d)
	_mat(k, c)

	var h := l * 0.5
	var a := minf(r * 0.72, h * 0.47)

	k.lathe(PackedVector2Array([
		Vector2(0, -h),
		Vector2(r * 0.37, -h + a * 0.06),
		Vector2(r * 0.77, -h + a * 0.28),
		Vector2(r * 0.96, -h + a * 0.69),
		Vector2(r, -h + a),
		Vector2(r, h - a),
		Vector2(r * 0.96, h - a * 0.69),
		Vector2(r * 0.77, h - a * 0.28),
		Vector2(r * 0.37, h - a * 0.06),
		Vector2(0, h),
	]), 24, 48.0)

	for s: float in [-1.0, 1.0]:
		_rad(k, Y * s * h * 0.54, Y, r + 0.025, 0.095, EISEN, 24)
		_rad(k, Y * s * h, Y, r * 0.24, 0.145, STAHL, 12)
		_rad(k, Y * s * (h + 0.088), Y, r * 0.17, 0.076, ROHR, 12)

	k.pop()


static func _motor(
	k: MeshKit, start: Vector3, r: float, l: float,
	c: Color, licht: Color = KALT
) -> void:
	k.push_dir(start, Z)

	_mat(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(r * 0.69, 0),
		Vector2(r * 0.83, l * 0.10),
		Vector2(r * 0.86, l * 0.22),
		Vector2(r * 0.66, l * 0.49),
		Vector2(r * 0.71, l * 0.63),
		Vector2(r, l * 0.93),
		Vector2(r * 0.99, l),
		Vector2(r * 0.83, l),
		Vector2(r * 0.52, l * 0.68),
		Vector2(r * 0.42, l * 0.57),
		Vector2(0, l * 0.57),
	]), 28)

	_rad(k, Y * l * 0.23, Y, r * 0.896, l * 0.104, EISEN, 24)
	_ring(k, Y * l * 0.478, Y, r * 0.69, r * 0.044, ALU)
	_ring(k, Y * l * 0.944, Y, r * 0.992, r * 0.041, STAHL)
	_rad(k, Y * l * 0.594, Y, r * 0.425, 0.051, licht, 24, 3.2)
	_ring(k, Y * l * 0.759, Y, r * 0.591, r * 0.027, licht, 1.7)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var d := v(cos(a), 0, sin(a))
		_stab(k, d * r * 0.69 + Y * l * 0.53,
			d * r * 0.946 + Y * l * 0.91, r * 0.027, STAHL)

	k.pop()


static func _pumpe(
	k: MeshKit, p: Vector3, d: Vector3,
	c: Color = STAHL
) -> void:
	k.push_dir(p, d)

	_rad(k, Vector3.ZERO, Y, 0.189, 0.40, c, 16)
	for s: float in [-1.0, 1.0]:
		_rad(k, Y * s * 0.203, Y, 0.216, 0.062, EISEN, 16)
		_rad(k, Y * s * 0.255, Y, 0.105, 0.105, ROHR, 12)
	_rad(k, X * 0.223, X, 0.138, 0.326, GRAPHIT, 12)
	_rad(k, X * 0.389, X, 0.112, 0.045, ALU, 12)
	_b(k, v(0.24, 0.04, 0.126), v(0.143, 0.148, 0.09), c)
	_rad(k, v(0.24, 0.04, 0.179), Z, 0.034, 0.029, GRUEN, 10, 1.3)

	k.pop()


static func _ventil(
	k: MeshKit, p: Vector3, d: Vector3,
	radachse: Vector3 = Vector3.UP
) -> void:
	_rad(k, p, d, 0.128, 0.258, MESSING, 12)
	_stab(k, p, p + radachse * 0.238, 0.038, STAHL)
	var q := p + radachse * 0.25
	_ring(k, q, radachse, 0.139, 0.026, VENTIL, 0.0, 16)
	var basis := MeshKit.basis_y(radachse)
	for i: int in 3:
		var a := TAU * float(i) / 3.0
		_stab(k, q, q + basis * v(cos(a), 0, sin(a)) * 0.137,
			0.015, VENTIL)


static func _rohr(
	k: MeshKit, punkte: Array,
	r: float = 0.071, c: Color = ROHR
) -> void:
	# Gerade Rohrstücke mit kurzen, definierten Biegeradien.
	var p := PackedVector3Array(punkte)
	var bogen := PackedVector3Array()
	bogen.push_back(p[0])

	for i: int in range(1, p.size() - 1):
		var a := p[i - 1]
		var b := p[i]
		var d := p[i + 1]
		var radius := minf(0.23,
			minf(a.distance_to(b), b.distance_to(d)) * 0.31)
		var an := b.move_toward(a, radius)
		var ab := b.move_toward(d, radius)

		for j: int in 5:
			var t := float(j) * 0.25
			bogen.push_back(an.lerp(b, t).lerp(b.lerp(ab, t), t))

	bogen.push_back(p[-1])

	_mat(k, c)
	k.tube(bogen, r, 10, true)

	for i: int in [0, p.size() - 1]:
		var j := 1 if i == 0 else p.size() - 2
		var d := (p[j] - p[i]).normalized()
		_rad(k, p[i] + d * 0.07, d, r * 1.52, 0.096, STAHL, 12)


static func _kabelbaum(
	k: MeshKit, punkte: Array, r: float = 0.039
) -> void:
	_schlauch(k, punkte, r * 1.28, KABEL)
	var neben: Array = []

	for i: int in punkte.size():
		var p: Vector3 = punkte[i]
		var links: Vector3 = punkte[maxi(0, i - 1)]
		var rechts: Vector3 = punkte[mini(punkte.size() - 1, i + 1)]
		var d := (rechts - links).normalized()
		var seitlich := d.cross(Y)

		if seitlich.length_squared() < 0.01:
			seitlich = d.cross(Z)

		neben.push_back(p + seitlich.normalized() * r * 1.74)

		if i > 0 and i < punkte.size() - 1:
			_rad(k, p, d, r * 1.56, 0.067, ALU, 10)

	_schlauch(k, neben, r * 0.52, DATEN)


static func _halbcontainer(k: MeshKit, p: Vector3, c: Color) -> void:
	# Gemeinsames Frachtstück beider Karren.
	# Breite 2,44 m, Höhe 2,54 m, Länge 3,04 m.
	k.push(p)

	_b(k, Y * 1.27, v(2.314, 2.423, 2.91), c, 0.041)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_b(k, v(s * 1.144, 1.27, t * 1.445),
				v(0.142, 2.52, 0.143), c.darkened(0.24), 0.018)
			for y: float in [0.082, 2.458]:
				_b(k, v(s * 1.13, y, t * 1.43),
					v(0.18, 0.164, 0.18), STAHL, 0.014)

		for y: float in [0.111, 2.429]:
			_b(k, v(s * 1.167, y, 0), v(0.092, 0.14, 2.79),
				c.darkened(0.17), 0.012)

		for i: int in 11:
			var z := -1.247 + float(i) * 0.2494
			_b(k, v(s * 1.167, 1.269, z),
				v(0.071, 2.213, 0.104), c.lightened(0.06), 0.016)

		_b(k, v(s * 0.573, 1.273, -1.466),
			v(1.075, 2.255, 0.064), c.lightened(0.08), 0.022)
		_stab(k, v(s * 0.366, 0.251, -1.511),
			v(s * 0.366, 2.292, -1.511), 0.026, ALU)

	for i: int in 8:
		_b(k, v(-0.966 + float(i) * 0.276, 2.495, 0),
			v(0.112, 0.053, 2.741), c.lightened(0.10), 0.012)

	_schrift(k, v(-0.62, 1.82, -1.503), v(0, 180, 0),
		"42-B", 0.178, WEISS)

	k.pop()


# ---------------------------------------------------------------------------
# 01 | STELZE
# HBS, erste automatisierte Umschlaghäfen.
# Zwei komplette Maschinenkufen, darüber der fahrende Portalkran.
# ---------------------------------------------------------------------------

static func _stelze(k: MeshKit, offen: bool) -> void:
	const GELB := Color("edaf19")
	const ALT := Color("b87a16")
	const SCHWARZ := Color("292b28")
	const LADUNG := Color("436873")

	k.push(v(0, -0.83, 0))

	# Die untere Mitte bleibt über die gesamte Länge frei.
	for s: float in [-1.0, 1.0]:
		var x := s * 2.47

		_seitenriss(k, x, [
			Vector2(-6.48, -1.50), Vector2(-5.73, -2.01),
			Vector2(4.62, -2.01), Vector2(5.12, -1.58),
			Vector2(5.12, -0.65), Vector2(-5.64, -0.65),
			Vector2(-6.48, -0.97),
		], 1.12, GELB, 0.055)

		_b(k, v(x, -2.06, -0.49), v(0.99, 0.16, 10.83),
			SCHWARZ, 0.044)

		_b(k, v(x + s * 0.58, -1.32, -0.51),
			v(0.11, 0.42, 10.13), EISEN)

		for i: int in 7:
			var z := -4.92 + i * 1.52
			_b(k, v(x + s * 0.655, -1.30, z),
				v(0.085, 0.285, 0.83),
				ALT if i == 3 else GELB, 0.017)

		_tank(k, v(x, -0.18, 2.89), 0.419, 3.03, SCHWARZ)
		_motor(k, v(x, -1.28, 4.93), 0.797, 1.95, EISEN, KALT)

		_rohr(k, [
			v(x, -0.18, 4.41), v(x, -0.18, 4.83),
			v(x, -1.28, 4.83), v(x, -1.28, 5.09)
		])
		_pumpe(k, v(x, -0.72, 4.83), Y, GELB)
		_ventil(k, v(x, -0.18, 4.65), Z)

		_kabelbaum(k, [
			v(s * 1.86, 0.46, -3.64),
			v(x, 0.12, -2.91), v(x + s * 0.34, -0.44, 0.70),
			v(x + s * 0.42, -0.48, 3.51),
			v(x, -0.72, 4.83), v(x, -1.17, 5.19)
		])

		_lampe(k, v(x, -1.13, -6.47), V, 0.203)
		_lampe(k, v(x + s * 0.55, -0.84, 4.55),
			X * s, 0.097, ROT if s < 0 else GRUEN)

	# Portalfüße stehen deutlich weiter auseinander als die Fracht.
	for z: float in [-1.48, 1.48]:
		for s: float in [-1.0, 1.0]:
			var a := v(s * 2.47, -0.68, z)
			var b := v(s * 1.94, 3.91, z)
			_holm(k, a, b, 0.42, 0.49, GELB)
			_holm(k, a + V * 0.79, b - Y * 1.20,
				0.129, 0.145, SCHWARZ)

			_rad(k, a + Y * 0.14, Y, 0.379, 0.33, EISEN, 8)
			_rad(k, b, Z, 0.296, 0.68, ALT, 12)

			# Nachträglich mit schwarzem Gummi belegte Stoßflächen.
			for i: int in 4:
				var p := a.lerp(b, 0.18 + i * 0.14)
				_b(k, p + X * s * 0.218,
					v(0.074, 0.238, 0.423), SCHWARZ, 0.016,
					v(0, 0, s * 6.6))

		_b(k, v(0, 3.92, z), v(4.39, 0.43, 0.55), GELB, 0.058)
		_b(k, v(0, 3.662, z), v(3.84, 0.119, 0.42), EISEN)

		for s: float in [-1.0, 1.0]:
			_haspel(k, v(s * 1.126, 3.533, z),
				X, 0.251, 0.34, SCHWARZ, STAHL)
			_stab(k, v(s * 1.124, 3.35, z),
				v(s * 1.124, 2.18, z), 0.039, STAHL)

		_b(k, v(0, 2.181, z), v(2.67, 0.178, 0.225), ALT)
		_lampe(k, v(0, 3.59, z), -Y, 0.121)

	for s: float in [-1.0, 1.0]:
		_fachwerk(k, v(s * 1.93, 3.85, -3.61),
			v(s * 1.93, 3.85, 1.51), Y * 0.43, 7, 0.066, ALT)

	_b(k, v(0, 2.14, 0), v(0.298, 0.159, 3.12), EISEN)
	_halbcontainer(k, v(0, -0.489, 0), LADUNG)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_b(k, v(s * 1.13, 2.098, t * 1.43),
				v(0.194, 0.156, 0.196), SCHWARZ, 0.019)

	# Breite, nach vorn geneigte Führerbrücke.
	_b(k, v(0, 0.32, -4.636), v(5.74, 0.32, 2.98), GELB, 0.095)

	for s: float in [-1.0, 1.0]:
		_holm(k, v(s * 2.47, -0.66, -4.52),
			v(s * 2.47, 0.24, -4.52), 0.57, 0.68, EISEN)
		_stab(k, v(s * 2.71, 0.41, -6.02),
			v(s * 2.61, 2.71, -6.39), 0.091, SCHWARZ)

	_b(k, v(0, 1.51, -3.222), v(5.45, 2.14, 0.16), ALT)
	_b(k, v(0, 0.833, -6.043), v(5.40, 0.754, 0.18), GELB)

	if not offen:
		_b(k, v(0, 2.75, -4.774), v(5.88, 0.238, 3.47), GELB, 0.088)
		_b(k, v(-2.744, 1.545, -5.393),
			v(0.147, 2.11, 1.335), ALT)
		_b(k, v(-2.826, 1.788, -5.41),
			v(0.044, 1.04, 1.072), FENSTER, 0.02, Vector3.ZERO, 0.51)

	_b(k, v(2.742, 1.541, -4.63), v(0.154, 2.14, 2.73), GELB)
	_b(k, v(2.83, 1.85, -4.786),
		v(0.042, 1.18, 2.03), GLAS, 0.014, Vector3.ZERO, 0.44)

	for i: int in 4:
		var x := -2.67 + i * 1.335
		_haut(k, v(x, 1.205, -6.12), v(x + 1.315, 1.205, -6.12),
			v(x + 1.315, 2.649, -6.386), v(x, 2.649, -6.386),
			FENSTER, 0.42)

		_stab(k, v(x, 1.16, -6.12), v(x, 2.71, -6.39),
			0.037, SCHWARZ)

	_pult(k, v(0.51, 0.48, -5.50), 0, 2.46, SCHWARZ, WARM)
	_sitz(k, v(0.49, 0.48, -4.534), 0, LEDER)
	_schrank(k, v(2.156, 0.48, -3.682), 180, EISEN, 1.63)

	_b(k, v(-1.466, 0.732, -5.19), v(0.94, 0.50, 0.71), EISEN)
	_b(k, v(-1.466, 1.014, -5.19), v(0.91, 0.10, 0.68), LEDER)

	_kabelbaum(k, [
		v(0.41, 1.23, -5.55), v(1.76, 0.77, -5.64),
		v(2.28, 0.587, -4.99), v(2.14, 0.997, -3.72),
		v(1.86, 0.46, -3.64), v(-1.86, 0.46, -3.64)
	])

	_b(k, v(-3.265, 0.402, -3.912), v(0.994, 0.153, 1.375), EISEN)
	_leiter(k, v(-3.68, -1.99, -3.92),
		v(-3.44, 0.48, -3.92), Z, 0.67, GELB)
	_figur(k, v(-3.12, 0.479, -3.89), -90, WEISS)

	_schrift(k, v(0, 0.859, -6.138), v(0, 180, 0),
		"HBS  62", 0.33, SCHWARZ)

	k.pop()


# ---------------------------------------------------------------------------
# 02 | BONBON
# Ostrava, ziviler Lieferdienst der inneren Habitate.
# Die Fracht wird seitlich wie eine Schublade eingeschoben.
# ---------------------------------------------------------------------------

static func _bonbon(k: MeshKit, offen: bool) -> void:
	const MINT := Color("60c6b3")
	const DUNKEL := Color("246966")
	const SAHNE := Color("f4e8c9")
	const APRIKOSE := Color("ef865b")
	const FRACHT := Color("b97053")

	k.push(v(0, -0.85, 0))

	# Schwungvoller, flacher Boden mit durchlaufender Stoßleiste.
	var kontur: Array = [
		Vector2(0, -6.49), Vector2(1.63, -6.01),
		Vector2(2.75, -4.65), Vector2(3.26, -2.37),
		Vector2(3.30, 2.55), Vector2(2.58, 4.23),
		Vector2(1.39, 5.07), Vector2(-1.39, 5.07),
		Vector2(-2.58, 4.23), Vector2(-3.30, 2.55),
		Vector2(-3.26, -2.37), Vector2(-2.75, -4.65),
		Vector2(-1.63, -6.01),
	]

	_grundriss(k, -0.285, kontur, 0.53, MINT, 0.11)
	_ei(k, v(0, -0.55, -0.46), v(2.97, 0.62, 5.30), DUNKEL)

	var saum: Array = []
	for punkt: Vector2 in kontur:
		saum.push_back(v(punkt.x, -0.123, punkt.y))
	saum.push_back(saum[0])
	_schlauch(k, saum, 0.105, SAHNE, 0.0, 3)

	# Radkastenartige Seitenverkleidungen.
	for s: float in [-1.0, 1.0]:
		_ei(k, v(s * 2.724, 0.298, -2.564),
			v(0.692, 0.816, 2.295), MINT)

		_ei(k, v(s * 2.716, 0.555, -3.71),
			v(0.549, 0.499, 0.97), SAHNE)
		_lampe(k, v(s * 2.654, 0.522, -4.585), V, 0.219, WARM)

		_schlauch(k, [
			v(s * 2.6, 0.804, -4.051),
			v(s * 3.21, 0.561, -3.173),
			v(s * 3.32, 0.365, -2.234),
			v(s * 3.06, 0.266, -1.089)
		], 0.045, CHROM)

	# Tragende Kabinenwanne mit ovalem Grundriss.
	_ei(k, v(0, 0.017, -3.614), v(2.274, 0.449, 2.387), SAHNE)
	_rad(k, v(0, 0.385, -3.595), Y, 1.0, 0.13, DUNKEL, 32)
	_b(k, v(0, 0.406, -3.55),
		v(3.327, 0.117, 3.071), DUNKEL, 0.051)

	# Die gewölbte Kanzel verjüngt sich nach oben.
	var n := 28
	for i: int in n:
		var a := TAU * float(i) / n
		var b := TAU * float(i + 1) / n
		var m := (a + b) * 0.5

		if sin(m) < -0.79 and absf(cos(m)) < 0.33:
			continue
		if offen and sin(m) < -0.05:
			continue

		var p := v(sin(a) * 2.115, 0.40, -3.60 - cos(a) * 2.066)
		var q := v(sin(b) * 2.115, 0.40, -3.60 - cos(b) * 2.066)
		var r := v(sin(b) * 2.185, 1.079, -3.60 - cos(b) * 2.10)
		var t := v(sin(a) * 2.185, 1.079, -3.60 - cos(a) * 2.10)

		_haut(k, p, q, r, t, SAHNE, 0.0, 0.084)

		var oben_a := v(sin(a) * 1.571, 2.47, -3.37 - cos(a) * 1.526)
		var oben_b := v(sin(b) * 1.571, 2.47, -3.37 - cos(b) * 1.526)

		_haut(k, t, r, oben_b, oben_a,
			GLAS if cos(m) > -0.48 else MINT,
			0.54 if cos(m) > -0.48 else 0.0)

		if i % 4 == 0:
			_stab(k, t, oben_a, 0.052, SAHNE)

	if not offen:
		_ei(k, v(0, 2.463, -3.37), v(1.644, 0.441, 1.619), MINT)
		_ei(k, v(0, 2.792, -3.41), v(0.979, 0.142, 0.977), SAHNE)
		_stab(k, v(0.981, 2.673, -3.22),
			v(1.224, 3.57, -2.92), 0.023, CHROM)
		_ei(k, v(1.224, 3.57, -2.92), v(0.068, 0.068, 0.068), ROT, 1.2)

	# Ein Fahrersitz und eine gebogene Beifahrerbank.
	_sitz(k, v(0.47, 0.464, -3.644), 0, APRIKOSE, SAHNE)
	_pult(k, v(0.415, 0.464, -4.67), 0, 1.74, MINT, GRUEN)

	_b(k, v(-0.819, 0.722, -2.923),
		v(1.16, 0.48, 0.625), SAHNE, 0.104)
	_b(k, v(-0.819, 1.001, -2.923),
		v(1.096, 0.122, 0.596), APRIKOSE, 0.055)
	_b(k, v(-0.819, 1.245, -2.634),
		v(1.101, 0.548, 0.138), APRIKOSE, 0.061)

	_schrank(k, v(1.385, 0.465, -2.702), -90, SAHNE, 1.29)

	# Flache Rollenbahn quer zur Flugrichtung.
	for i: int in 8:
		var z := -0.704 + float(i) * 0.333
		_rad(k, v(0, 0.142, z), X, 0.108, 5.806,
			ALU if i % 2 else STAHL, 12)

	k.push(v(0.133, 0.247, 0.47), v(0, 90, 0))
	_halbcontainer(k, Vector3.ZERO, FRACHT)
	k.pop()

	for z: float in [-0.898, 1.846]:
		_b(k, v(0, 0.258, z), v(6.345, 0.353, 0.171), DUNKEL, 0.043)
		for x: float in [-2.56, 2.56]:
			_rad(k, v(x, 0.502, z), Y, 0.18, 0.226, APRIKOSE, 12)
			_ring(k, v(x, 0.645, z), Z, 0.139, 0.032, CHROM)

	for x: float in [-1.04, 1.27]:
		_schlauch(k, [
			v(x, 0.317, -0.936), v(x, 1.924, -0.843),
			v(x, 2.846, -0.728), v(x, 2.907, 0.452),
			v(x, 2.838, 1.657), v(x, 1.524, 1.819),
			v(x, 0.317, 1.859)
		], 0.055, SEGEL)

	# Die Maschine sitzt auf zwei blanken Auszugsschienen.
	for s: float in [-1.0, 1.0]:
		_stab(k, v(s * 1.031, 0.154, 2.05),
			v(s * 1.031, 0.154, 5.362), 0.081, CHROM)
		_tank(k, v(s * 1.884, 0.677, 3.133), 0.541, 2.099, SAHNE)
		_rohr(k, [
			v(s * 1.884, 0.677, 4.197),
			v(s * 1.884, 0.677, 4.56),
			v(s * 0.652, 0.677, 4.56),
			v(s * 0.652, 0.677, 4.909)
		], 0.071, KUPFER)
		_ventil(k, v(s * 1.395, 0.677, 4.56), X)

	_b(k, v(0, 0.657, 3.421), v(2.213, 1.112, 2.397), MINT, 0.199)
	_motor(k, v(0, 0.667, 4.58), 1.127, 2.009, SAHNE, WARM)
	_pumpe(k, v(0, 1.354, 4.247), X, APRIKOSE)

	_kabelbaum(k, [
		v(0.425, 1.24, -4.68), v(1.55, 0.718, -3.536),
		v(1.39, 0.604, -2.70), v(2.63, 0.178, -1.362),
		v(2.82, 0.132, 1.531), v(2.294, 0.27, 2.481),
		v(0.737, 1.459, 3.906), v(0, 1.354, 4.247),
		v(0.647, 0.753, 4.89)
	])

	# Vom Fahrer angeschraubte Einkaufstasche und ausklappbarer Tritt.
	_b(k, v(-2.49, 0.387, -3.603),
		v(1.08, 0.147, 1.247), SAHNE, 0.062)
	_b(k, v(-3.134, 0.158, -3.603),
		v(0.527, 0.117, 1.127), APRIKOSE, 0.046)
	_figur(k, v(-2.533, 0.46, -3.48), -90, APRIKOSE)

	_b(k, v(-1.413, 0.709, -2.313),
		v(0.404, 0.486, 0.297), HOLZ, 0.045)
	_ring(k, v(-1.413, 0.971, -2.313), Z, 0.13, 0.026, LEDER)

	k.pop()


# ---------------------------------------------------------------------------
# 03 | NAHTFALTER
# Senda, Rettungs- und Reparaturdienst.
# Die Maschine fliegt mit geöffneten Werkzeugflügeln an die Havarie.
# ---------------------------------------------------------------------------

static func _nahtfalter(k: MeshKit, offen: bool) -> void:
	const PORZELLAN := Color("e9eeeb")
	const KARMIN := Color("c82c3d")
	const NACHT := Color("26313e")
	const LASER := Color("67fff0")

	k.push(v(0, -0.81, 0))

	# Der hintere Rumpf läuft wie ein gefalteter Papierkörper aus.
	_grundriss(k, -0.16, [
		Vector2(-1.37, -3.24), Vector2(1.37, -3.24),
		Vector2(2.86, 0.57), Vector2(3.99, 3.37),
		Vector2(2.67, 5.26), Vector2(0, 6.27),
		Vector2(-2.67, 5.26), Vector2(-3.99, 3.37),
		Vector2(-2.86, 0.57)
	], 0.39, NACHT, 0.06)

	for s: float in [-1.0, 1.0]:
		# Großes Drehgelenk und innen hohler, gebogener Werkzeugflügel.
		var wurzel := v(s * 2.646, 0.421, 1.341)
		_rad(k, wurzel, Y, 0.744, 1.268, KARMIN, 12)
		_rad(k, wurzel + Y * 0.664, Y, 0.563, 0.117, NACHT, 16)
		_ring(k, wurzel + Y * 0.733, Y, 0.425, 0.039, LASER, 1.4)

		var weg: Array = [
			wurzel, v(s * 3.81, 0.49, -0.64),
			v(s * 4.43, 0.39, -2.95),
			v(s * 4.08, 0.19, -5.37),
			v(s * 3.06, 0.024, -7.09),
			v(s * 1.97, -0.113, -7.69)
		]
		_schlauch(k, weg, 0.241, NACHT)

		for i: int in range(weg.size() - 1):
			var a: Vector3 = weg[i]
			var b: Vector3 = weg[i + 1]
			var d := (b - a).normalized()
			var seitlich := d.cross(Y).normalized()
			var breite := 0.671 - i * 0.075

			_haut(k, a - seitlich * breite + Y * 0.21,
				a + seitlich * breite + Y * 0.21,
				b + seitlich * breite * 0.86 + Y * 0.21,
				b - seitlich * breite * 0.86 + Y * 0.21,
				KARMIN if i == 2 else PORZELLAN, 0.0, 0.139)

			_stab(k, a + seitlich * breite,
				b + seitlich * breite * 0.86, 0.088, KARMIN)

			_rad(k, a, Y, 0.279, 0.672, STAHL, 12)

		var kabel: Array = []
		for punkt: Vector3 in weg:
			kabel.push_back(punkt - X * s * 0.279 - Y * 0.094)
		_kabelbaum(k, kabel, 0.046)

		# Gelenkige Brenner zeigen zur gemeinsamen Arbeitsstelle.
		var kopf: Vector3 = weg[-1]
		_rad(k, kopf, Y, 0.369, 0.704, KARMIN, 12)
		_stab(k, kopf, kopf - X * s * 0.676 - Y * 0.119,
			0.154, STAHL)
		_rad(k, kopf - X * s * 0.769 - Y * 0.119,
			-X * s, 0.233, 0.44, PORZELLAN, 12, 0.0, 0.118)
		_rad(k, kopf - X * s * 1.052 - Y * 0.119,
			X, 0.066, 0.231, LASER, 12, 2.65)

		_lampe(k, kopf + Y * 0.311, -X * s, 0.118, KALT)

		# Auswechselbare Gasflaschen mit eigener Schlauchführung.
		for j: int in 3:
			var x := s * (1.69 + j * 0.493)
			_tank(k, v(x, 0.573, 3.823),
				0.218, 1.793, KARMIN if j == 0 else ALU)
			_schlauch(k, [
				v(x, 0.573, 2.895),
				v(x, 0.911, 2.451),
				wurzel + Y * 0.324
			], 0.042, STROM)

		# Maschinen laufen getrennt von den Schweißgasleitungen.
		_tank(k, v(s * 1.43, -0.627, 2.446), 0.478, 3.74, STAHL)
		_motor(k, v(s * 1.43, -0.514, 5.07), 0.831, 2.24, NACHT, LASER)

		_rohr(k, [
			v(s * 1.43, -0.627, 4.34),
			v(s * 1.43, -0.627, 4.746),
			v(s * 1.43, -0.514, 5.16)
		])
		_pumpe(k, v(s * 1.43, -0.613, 4.723), Z, KARMIN)

		_kabelbaum(k, [
			v(s * 0.777, 0.799, -1.528),
			v(s * 1.461, 0.302, 0.05),
			wurzel, v(s * 2.417, -0.362, 2.926),
			v(s * 1.43, -0.613, 4.723),
			v(s * 1.43, -0.514, 5.24)
		])

	# Keilförmiger Arbeitsplatz, tief zwischen den beiden Flügeln.
	_grundriss(k, 0.019, [
		Vector2(0, -4.966), Vector2(1.68, -2.387),
		Vector2(1.891, 1.715), Vector2(-1.891, 1.715),
		Vector2(-1.68, -2.387)
	], 0.221, PORZELLAN)

	for s: float in [-1.0, 1.0]:
		var a := v(0, 0.176, -4.891)
		var b := v(s * 1.69, 0.176, -2.389)
		var c := v(s * 1.431, 2.291, -1.931)
		var d := v(0, 2.197, -3.491)

		if not offen or s > 0.0:
			_haut(k, a, b, c, d, FENSTER, 0.64, 0.07)
			_stab(k, b, c, 0.072, KARMIN)

		_stab(k, a, b, 0.111, PORZELLAN)
		_stab(k, a, d, 0.063 if s > 0.0 else 0.044, NACHT)

		if s > 0.0:
			_haut(k, b, v(s * 1.883, 0.156, 1.63),
				v(s * 1.48, 2.47, 1.374), c, PORZELLAN, 0.0, 0.13)
		elif not offen:
			_haut(k, b, v(-1.74, 0.16, -0.91),
				v(-1.462, 2.35, -0.632), c, KARMIN)

	_b(k, v(0, 1.227, 1.581), v(3.575, 2.281, 0.18), PORZELLAN)

	if not offen:
		for s: float in [-1.0, 1.0]:
			_haut(k, v(0, 2.197, -3.491),
				v(s * 1.431, 2.291, -1.931),
				v(s * 1.48, 2.47, 1.374),
				v(0, 3.048, 1.71), PORZELLAN, 0.0, 0.107)
		_stab(k, v(0, 2.197, -3.491),
			v(0, 3.048, 1.71), 0.095, KARMIN)

	# Sitz vorn, Lötplatz und Schweißstromrichter dahinter.
	_sitz(k, v(0, 0.13, -1.585), 0, KARMIN, PORZELLAN)
	_pult(k, v(0, 0.13, -2.69), 0, 1.51, PORZELLAN, LASER)
	_werkbank(k, v(0.708, 0.13, 1.015), 0, 1.422, NACHT)
	_schrank(k, v(-0.664, 0.13, 1.161), 180, KARMIN, 1.856)

	_kabelbaum(k, [
		v(-0.63, 1.335, 1.187), v(-1.395, 0.607, 0.94),
		v(-1.266, 0.289, -0.931), v(-0.777, 0.799, -1.528),
		v(0, 0.941, -2.699), v(0.777, 0.799, -1.528)
	])

	_b(k, v(-2.048, 0.063, -0.076),
		v(1.271, 0.132, 1.497), KARMIN, 0.044)
	_figur(k, v(-2.135, 0.129, -0.161), -90, PORZELLAN)

	_schrift(k, v(0, 1.682, 1.676), Vector3.ZERO, "SENDA 03", 0.269, KARMIN)

	k.pop()


# ---------------------------------------------------------------------------
# 04 | NÄHSTUBE
# Neri & Töchter, ehemalige Kesselschmiede.
# Längsmaschine, seitliche Werkstatt, Handräder und Laufkatze.
# ---------------------------------------------------------------------------

static func _naehstube(k: MeshKit, offen: bool) -> void:
	const GRUENLACK := Color("174d43")
	const HELL := Color("47796a")
	const WEIN := Color("823d43")
	const TUCH := Color("d6bd8b")
	const PATINA := Color("57857c")

	k.push(v(0, -1.10, 0))

	# Schiffsrücken mit schmalem, bauchigem Kiel.
	_ei(k, v(0.42, -0.191, 0), v(1.93, 1.095, 7.684), GRUENLACK)

	_grundriss(k, 0.231, [
		Vector2(-1.64, -6.44), Vector2(-0.52, -7.43),
		Vector2(1.268, -7.017), Vector2(2.203, -5.358),
		Vector2(2.203, 5.733), Vector2(1.293, 6.971),
		Vector2(-1.641, 6.402),
	], 0.299, HOLZ, 0.064)

	# Sichtbare Querspanten der alten Kesselschmiede.
	for i: int in 10:
		var z := -5.763 + float(i) * 1.25
		var r := sqrt(maxf(0.0, 1.0 - z * z / 59.05))
		_schlauch(k, [
			v(-1.52 * r + 0.42, 0.28, z),
			v(-1.43 * r + 0.42, -0.805, z),
			v(0.42, -1.276 * r, z),
			v(1.986 * r + 0.42, -0.601, z),
			v(1.892 * r + 0.42, 0.288, z)
		], 0.067, KUPFER)

	# Hintere Maschinenbank an Steuerbord.
	_b(k, v(2.082, 1.69, 0.046),
		v(0.165, 2.729, 11.46), HELL, 0.052)

	for i: int in 5:
		var z := -3.449 + i * 1.695
		_ring(k, v(2.199, 1.935, z), X, 0.401, 0.071, MESSING)
		_rad(k, v(2.201, 1.935, z), X, 0.372, 0.067, GLAS, 24, 0.58)

	# Gewölbter Wagenkasten mit eingezogenen Enden.
	if not offen:
		for i: int in 12:
			var z := -6.006 + float(i) * 1.033
			_schlauch(k, [
				v(-1.497, 2.823, z), v(-1.257, 3.299, z),
				v(-0.349, 3.717, z), v(0.67, 3.763, z),
				v(1.681, 3.381, z), v(2.096, 2.842, z)
			], 0.078, MESSING)

		for j: int in 10:
			var a := PI * float(j) / 10.0
			var b := PI * float(j + 1) / 10.0
			var x0 := 0.306 + cos(a) * 1.839
			var x1 := 0.306 + cos(b) * 1.839
			var y0 := 2.776 + sin(a) * 0.941
			var y1 := 2.776 + sin(b) * 0.941
			_haut(k, v(x0, y0, -6.064), v(x1, y1, -6.064),
				v(x1, y1, 5.933), v(x0, y0, 5.933),
				PATINA if j == 3 else GRUENLACK, 0.0, 0.086)

		# Eine einzelne stehengebliebene Schiebetür am Heck.
		_b(k, v(-1.509, 1.574, 4.846),
			v(0.132, 2.44, 2.106), WEIN)
		_ring(k, v(-1.607, 1.897, 4.981), X, 0.38, 0.065, MESSING)
		_rad(k, v(-1.605, 1.897, 4.981), X, 0.349, 0.054, FENSTER, 24, 0.44)

	# Das gesamte Werkstattdeck klappt nach Backbord herunter.
	_b(k, v(-2.69, 0.286, -0.363),
		v(2.317, 0.181, 8.783), HELL, 0.063)

	for i: int in 15:
		var z := -4.42 + i * 0.58
		_b(k, v(-2.713, 0.39, z), v(2.119, 0.049, 0.532),
			HOLZ if i % 3 else TUCH, 0.012)

	for z: float in [-4.513, -1.668, 1.176, 3.788]:
		_stab(k, v(-1.367, -0.645, z),
			v(-3.598, 0.206, z), 0.074, MESSING)
		_rad(k, v(-1.588, 0.324, z), Z, 0.116, 0.344, STAHL, 12)
		_stab(k, v(-1.517, 0.36, z),
			v(-1.517, 2.947, z), 0.068, GRUENLACK)

	# Besatzungsumbau aus einem alten Marktstand.
	if not offen:
		for i: int in 14:
			var z0 := -4.696 + i * 0.625
			var z1 := z0 + 0.609
			var c := WEIN if i % 2 == 0 else TUCH
			_haut(k, v(-1.484, 2.958, z0),
				v(-3.938, 2.667, z0), v(-3.938, 2.667, z1),
				v(-1.484, 2.958, z1), c, 0.0, 0.035)
			_ei(k, v(-3.928, 2.539, (z0 + z1) * 0.5),
				v(0.052, 0.204, 0.302), c)

	# Vollständig zugängliche Laufschiene und schwere Laufkatze.
	_stab(k, v(-1.706, 2.687, -5.36),
		v(-1.706, 2.687, 4.62), 0.098, STAHL)

	for z: float in [-4.51, -1.67, 1.17, 3.79]:
		_stab(k, v(-1.51, 2.91, z),
			v(-1.71, 2.69, z), 0.053, MESSING)

	_b(k, v(-1.704, 2.497, 0.836),
		v(0.562, 0.332, 0.821), WEIN, 0.053)
	_haspel(k, v(-1.704, 2.224, 0.836),
		Z, 0.27, 0.59, MESSING, REIFEN)

	_stab(k, v(-1.704, 2.098, 0.836),
		v(-2.521, 1.418, 0.836), 0.027, STAHL)
	_ring(k, v(-2.537, 1.315, 0.836), Z, 0.139, 0.035, MESSING)

	# Ausfahrender Scherenarm mit handgeführter Lötzange.
	for j: int in 3:
		var x := -1.605 - j * 0.912
		_stab(k, v(x, 1.25, -2.57), v(x - 0.95, 2.07, -2.57), 0.062, HELL)
		_stab(k, v(x, 2.07, -2.48), v(x - 0.95, 1.25, -2.48), 0.062, MESSING)
		_rad(k, v(x - 0.475, 1.66, -2.526), Z, 0.108, 0.265, STAHL, 12)

	_stab(k, v(-4.37, 1.25, -2.53), v(-4.37, 2.07, -2.53),
		0.083, EISEN)
	_rad(k, v(-4.635, 1.659, -2.53), -X, 0.154, 0.552, KUPFER, 12, 0.0, 0.048)
	_lampe(k, v(-4.511, 1.968, -2.53), -X, 0.089, WARM)

	_schlauch(k, [
		v(1.69, 1.087, -2.488), v(0.766, 0.76, -2.01),
		v(-0.526, 0.756, -2.62), v(-1.57, 1.387, -2.55),
		v(-2.593, 1.012, -2.526), v(-3.51, 1.178, -2.53),
		v(-4.411, 1.611, -2.53)
	], 0.056, WEIN)

	# Von der Werkbank aus wird auch geflogen.
	_pult(k, v(0.436, 0.381, -5.766), 0, 1.87, HELL, WARM)
	_sitz(k, v(0.404, 0.381, -4.724), 0, LEDER, MESSING)
	_werkbank(k, v(1.571, 0.381, -1.424), -90, 3.166, GRUENLACK)
	_werkbank(k, v(1.571, 0.381, 1.888), -90, 2.942, HELL)
	_schrank(k, v(1.553, 0.381, 4.183), -90, WEIN, 1.987)

	# Bugverglasung mit Messingstegen.
	for i: int in 4:
		var x := -1.478 + i * 0.886
		_b(k, v(x + 0.426, 1.917, -6.012),
			v(0.826, 1.487, 0.067), FENSTER, 0.025, Vector3.ZERO, 0.51)
		_stab(k, v(x, 0.39, -6.011), v(x, 2.903, -6.011), 0.055, MESSING)
	_b(k, v(0.26, 0.754, -6.008), v(3.598, 0.786, 0.167), GRUENLACK)

	# Alte Doppelkessel am Heck und außen liegende Dampfrohre.
	for s: float in [-1.0, 1.0]:
		var x := 0.296 + s * 0.781
		_tank(k, v(x, 1.207, 5.424), 0.627, 2.04, KUPFER, Y)
		_motor(k, v(x, 0.239, 6.138), 0.746, 2.086, PATINA, WARM)

		_rohr(k, [
			v(x, 2.241, 5.424), v(x, 2.644, 5.424),
			v(x, 2.644, 6.426), v(x, 0.247, 6.426)
		], 0.084, KUPFER)
		_pumpe(k, v(x, 1.328, 6.426), Y, MESSING)
		_ventil(k, v(x, 2.056, 6.426), Y, Z)

		_kabelbaum(k, [
			v(1.57, 1.532, 4.188), v(1.291, 2.43, 4.66),
			v(x, 2.312, 5.718), v(x, 1.328, 6.426),
			v(x, 0.339, 6.27)
		])

	_kabelbaum(k, [
		v(0.438, 1.166, -5.65), v(1.744, 0.533, -4.62),
		v(1.762, 0.564, -2.49), v(1.737, 0.537, 1.81),
		v(1.57, 1.532, 4.188)
	])

	_figur(k, v(-3.17, 0.415, 2.601), -85, WEIN)
	_lampe(k, v(-1.621, 2.615, 3.525), -X, 0.171)
	_lampe(k, v(-1.621, 2.615, -4.133), -X, 0.171)

	k.pop()


# ---------------------------------------------------------------------------
# 05 | KIEFERBRUCH
# Ein ehemaliger Steinbruchbagger mit zwei nachgerüsteten Schubaggregaten.
# ---------------------------------------------------------------------------

static func _kieferbruch(k: MeshKit, offen: bool) -> void:
	const ZIEGEL := Color("a64127")
	const KOBALT := Color("315984")
	const STAUB := Color("c49458")
	const DUNKEL := Color("34312d")
	const FETT := Color("242924")

	k.push(v(0, -1.77, 0.55))

	# Flacher asymmetrischer Unterwagen.
	_grundriss(k, -0.314, [
		Vector2(-3.29, -4.83), Vector2(-1.87, -5.76),
		Vector2(1.14, -4.621), Vector2(3.05, -2.197),
		Vector2(3.371, 3.638), Vector2(2.525, 5.693),
		Vector2(-2.419, 5.693), Vector2(-3.291, 3.89)
	], 0.644, DUNKEL, 0.105)

	for s: float in [-1.0, 1.0]:
		var x := s * 2.129
		_b(k, v(x, -0.776, 1.231), v(1.346, 0.655, 8.284),
			ZIEGEL, 0.135)
		_motor(k, v(x, -0.381, 5.129), 1.003, 2.617,
			KOBALT if s < 0 else EISEN, WARM)

		_tank(k, v(x, 0.733, 3.631), 0.639, 2.843, STAHL)
		_rohr(k, [
			v(x, 0.733, 5.058), v(x, 0.733, 5.432),
			v(x, -0.381, 5.432)
		], 0.09)
		_pumpe(k, v(x, 0.24, 5.432), Y, ZIEGEL)
		_ventil(k, v(x, 0.753, 5.271), Z)

		for i: int in 5:
			_b(k, v(x + s * 0.713, -0.731, -1.937 + i * 1.553),
				v(0.154, 0.363, 1.016), STAUB if i == 1 else EISEN,
				0.042)

	# Alte, deutlich überdimensionierte Gegengewichte.
	for i: int in 4:
		var y := 0.258 + float(i) * 0.476
		_b(k, v(0.068, y, 4.089), v(2.494, 0.439, 2.722),
			ZIEGEL if i != 2 else KOBALT, 0.109)
		for x: float in [-0.71, 0.71]:
			_rad(k, v(x, y, 5.479), Z, 0.118, 0.094, DUNKEL, 8)

	_schrift(k, v(0, 1.693, 5.459), Vector3.ZERO,
		"8.5 T", 0.325, SEGEL)

	# Drehscheibe rechts neben der Kabine.
	var fuss := v(1.337, 0.47, 0.011)
	_rad(k, fuss, Y, 1.573, 0.963, ZIEGEL, 20)
	_ring(k, fuss + Y * 0.489, Y, 1.421, 0.112, FETT)
	_rad(k, fuss + Y * 0.669, Y, 1.285, 0.39, KOBALT, 20)

	for i: int in 16:
		var a := TAU * float(i) / 16.0
		_rad(k, fuss + v(cos(a) * 1.308, 0.54, sin(a) * 1.308),
			Y, 0.057, 0.105, ALU, 6)

	var schulter := v(1.337, 1.823, -0.377)
	var ellbogen := v(1.337, 5.708, -3.932)
	var hand := v(1.337, 3.724, -8.018)

	# Seitlich ausgeschnittene Gusswangen ergeben die Bagger-Silhouette.
	for s: float in [-1.0, 1.0]:
		var x := 1.337 + s * 0.444
		_seitenriss(k, x, [
			Vector2(0.524, 1.074), Vector2(-0.912, 1.119),
			Vector2(-2.822, 3.213), Vector2(-4.611, 5.443),
			Vector2(-4.166, 6.185), Vector2(-3.266, 5.979),
			Vector2(-1.376, 4.118), Vector2(0.264, 2.448)
		], 0.266, ZIEGEL, 0.046)

		_seitenriss(k, x, [
			Vector2(-3.915, 5.131), Vector2(-5.199, 4.435),
			Vector2(-8.175, 3.368), Vector2(-8.424, 3.892),
			Vector2(-6.331, 5.031), Vector2(-4.065, 6.083)
		], 0.212, KOBALT, 0.036)

		var a := v(x, 1.403, 0.711)
		var b := v(x, 4.445, -2.755)
		var mitte := a.lerp(b, 0.60)
		_stab(k, a, mitte, 0.151, STAUB)
		_stab(k, mitte, b, 0.086, CHROM)

		var u := v(x, 4.614, -2.691)
		var t := v(x, 5.041, -5.525)
		_stab(k, u, u.lerp(t, 0.61), 0.126, ZIEGEL)
		_stab(k, u.lerp(t, 0.61), t, 0.073, CHROM)

	for p: Vector3 in [schulter, ellbogen, hand]:
		_rad(k, p, X, 0.434, 1.405, DUNKEL, 16)
		for s: float in [-1.0, 1.0]:
			_rad(k, p + X * s * 0.727, X, 0.327, 0.108, STAHL, 12)
			_rad(k, p + X * s * 0.799, X, 0.155, 0.059, STAUB, 8)

	# An den Gelenken hängen die Hydraulikschläuche frei durch.
	for i: int in 3:
		var x := 1.192 + i * 0.144
		_schlauch(k, [
			v(x, 1.138, 0.576), v(x, 2.616, 0.282),
			v(x, 4.737, -2.009), v(x, 6.236, -3.837),
			v(x, 5.631, -5.527), v(x, 4.604, -7.207),
			v(x, 3.611, -8.111)
		], 0.048, KABEL if i < 2 else STROM)

	# Geöffnete Schrottzange mit auswechselbaren Zähnen.
	_rad(k, hand - Y * 0.498, Y, 0.569, 0.672, ZIEGEL, 12)

	for s: float in [-1.0, 1.0]:
		var a := hand + v(s * 0.324, -0.716, 0)
		var b := hand + v(s * 1.309, -1.427, -0.171)
		var c := hand + v(s * 1.439, -2.47, -0.448)
		var d := hand + v(s * 0.647, -3.186, -0.582)

		_holm(k, a, b, 0.395, 0.683, ZIEGEL)
		_holm(k, b, c, 0.361, 0.629, ZIEGEL)
		_holm(k, c, d, 0.304, 0.543, DUNKEL)

		_rad(k, b, Z, 0.268, 0.879, STAHL, 12)
		_rad(k, a, Z, 0.276, 0.803, STAUB, 12)

		for j: int in 3:
			var z := (j - 1) * 0.279
			_rad(k, d + v(-s * 0.147, -0.069, z),
				v(-s, -0.47, 0), 0.119, 0.429, STAHL, 8, 0.0, 0.032)

		_stab(k, hand + v(s * 0.19, -0.617, 0.27),
			b + Z * 0.238, 0.092, CHROM)

	# Die Kabine ist als eigener Seitenwagen angesetzt.
	_b(k, v(-1.796, 0.165, -1.863),
		v(2.868, 0.32, 5.533), KOBALT, 0.083)

	_b(k, v(-1.795, 1.494, 0.811),
		v(2.745, 2.474, 0.177), ZIEGEL)
	_b(k, v(-0.441, 1.495, -1.878),
		v(0.161, 2.409, 5.159), DUNKEL)

	_b(k, v(-0.526, 1.72, -2.611),
		v(0.035, 1.266, 2.618), GLAS, 0.011, Vector3.ZERO, 0.43)

	_haut(k, v(-3.202, 0.31, -4.521), v(-0.403, 0.31, -4.521),
		v(-0.403, 1.032, -4.862), v(-3.202, 1.032, -4.862), ZIEGEL)
	_haut(k, v(-3.202, 1.032, -4.862), v(-0.403, 1.032, -4.862),
		v(-0.403, 2.626, -4.419), v(-3.202, 2.626, -4.419), FENSTER, 0.48)

	if not offen:
		_b(k, v(-1.801, 2.712, -1.902),
			v(3.077, 0.227, 5.63), KOBALT, 0.079)
		_b(k, v(-3.151, 1.441, -3.197),
			v(0.145, 2.296, 2.559), ZIEGEL)
		_b(k, v(-3.237, 1.745, -3.263),
			v(0.04, 1.247, 2.054), FENSTER, 0.015, Vector3.ZERO, 0.51)
		_b(k, v(-3.151, 1.456, 0.348),
			v(0.145, 2.292, 0.791), DUNKEL)

	_sitz(k, v(-1.81, 0.325, -2.782), -21, LEDER, KOBALT)
	_pult(k, v(-1.481, 0.325, -3.822), -12, 1.63, DUNKEL, WARM)
	_schrank(k, v(-0.962, 0.325, 0.39), 180, KOBALT, 1.923)
	_werkbank(k, v(-2.385, 0.325, 0.367), 0, 1.245, ZIEGEL)

	_kabelbaum(k, [
		v(-1.469, 1.239, -3.813), v(-0.692, 0.457, -2.761),
		v(-0.741, 0.477, -0.568), v(-0.962, 1.427, 0.39),
		v(0.012, 0.799, 0.93), fuss + Y * 0.75
	])

	for s: float in [-1.0, 1.0]:
		_kabelbaum(k, [
			v(-0.962, 1.427, 0.39), v(s * 1.677, 0.124, 1.708),
			v(s * 2.82, 0.204, 3.647), v(s * 2.129, 0.24, 5.432)
		])

	_b(k, v(-3.649, 0.255, -0.999),
		v(1.013, 0.14, 1.631), STAHL)
	_figur(k, v(-3.604, 0.325, -0.912), -90, STAUB)

	_lampe(k, v(-3.017, 2.378, -4.597), V, 0.15)
	_lampe(k, v(1.337, 5.897, -4.239), v(0, -0.66, -1), 0.22)

	k.pop()


# ---------------------------------------------------------------------------
# 06 | SEHNE
# Vektra, Präzisionsbergung empfindlicher Satelliten und optischer Geräte.
# Ein langer, elastisch gelagerter Arm läuft unter der Maschine.
# ---------------------------------------------------------------------------

static func _sehne(k: MeshKit, offen: bool) -> void:
	const SCHIEFER := Color("27273e")
	const FLIEDER := Color("8974be")
	const PERLMUTT := Color("c4bed9")
	const UV := Color("a58aff")
	const EIS := Color("8df0ff")
	const INNEN := Color("655d83")

	k.push(v(0, 0.44, 0.47))

	# Schlanker, hochkant stehender Maschinenkörper.
	_ei(k, v(0, 0.366, 2.784), v(1.264, 2.097, 4.546), SCHIEFER)
	_ei(k, v(0, 0.46, 3.294), v(1.289, 1.687, 3.817), FLIEDER)

	# Zwei hochgezogene, dünne Schubflossen.
	for s: float in [-1.0, 1.0]:
		var a := v(s * 0.77, 0.292, 0.29)
		var b := v(s * 2.398, 1.993, 2.835)
		var c := v(s * 2.839, 3.162, 6.63)
		var d := v(s * 0.627, 1.344, 5.061)

		_haut(k, a, b, c, d, PERLMUTT, 0.0, 0.142)
		_haut(k, a - Y * 0.22, b - Y * 0.22,
			c - Y * 0.22, d - Y * 0.22, SCHIEFER, 0.0, 0.125)

		_schlauch(k, [a, b, c], 0.079, FLIEDER)
		_schlauch(k, [a + Y * 0.083, b + Y * 0.083, c + Y * 0.083],
			0.024, UV, 1.36)

		# Motoren hängen in zwei offenen Aufnahmeringen.
		var m := v(s * 1.671, 1.24, 5.474)
		_stab(k, v(s * 0.73, 0.68, 4.179), m, 0.249, PERLMUTT)
		_ring(k, m + Z * 0.366, Z, 0.792, 0.105, FLIEDER)
		_motor(k, m, 0.816, 2.337, SCHIEFER, UV)

		_tank(k, v(s * 0.938, 0.096, 2.857), 0.444, 3.903, PERLMUTT)
		_rohr(k, [
			v(s * 0.938, 0.096, 4.811),
			v(s * 0.938, 0.096, 5.187),
			v(s * 1.671, 0.096, 5.187),
			v(s * 1.671, 1.24, 5.187), m
		], 0.063, ALU)

		_pumpe(k, v(s * 1.671, 0.633, 5.187), Y, FLIEDER)
		_ventil(k, v(s * 1.292, 0.096, 5.187), X)

		_kabelbaum(k, [
			v(0, 0.457, -0.413),
			v(s * 0.882, 0.763, 0.183),
			v(s * 1.266, 0.658, 2.971),
			v(s * 1.671, 0.633, 5.187), m
		], 0.031)

	# Abgesetzte Pilotenkapsel mit einem schmalen Verbindungshals.
	_rad(k, v(0, 0.82, -0.612), Z, 0.878, 2.14, SCHIEFER, 24)
	_ring(k, v(0, 0.82, -1.204), Z, 0.912, 0.086, UV, 0.91)

	_ei(k, v(0, -0.138, -2.639), v(1.667, 0.739, 2.296), PERLMUTT)
	_b(k, v(0, 0.294, -2.689), v(2.58, 0.143, 3.208), INNEN, 0.068)

	# Die Kanzel ist aus einem schräg geschnittenen Eikörper abgeleitet.
	for i: int in 32:
		var a := TAU * float(i) / 32.0
		var b := TAU * float(i + 1) / 32.0
		var m := (a + b) * 0.5

		if sin(m) < -0.78 and absf(cos(m)) < 0.39:
			continue
		if offen and sin(m) < 0.0:
			continue

		var p := v(sin(a) * 1.58, 0.296, -2.631 - cos(a) * 2.141)
		var q := v(sin(b) * 1.58, 0.296, -2.631 - cos(b) * 2.141)
		var r := v(sin(b) * 1.538, 1.422, -2.631 - cos(b) * 2.036)
		var t := v(sin(a) * 1.538, 1.422, -2.631 - cos(a) * 2.036)

		_haut(k, p, q, r, t, SCHIEFER, 0.0, 0.074)

		var u := v(sin(a) * 0.948, 2.555, -2.154 - cos(a) * 1.415)
		var w := v(sin(b) * 0.948, 2.555, -2.154 - cos(b) * 1.415)

		_haut(k, t, r, w, u, Color("433f72"), 0.72, 0.04)
		if i % 8 == 0:
			_stab(k, t, u, 0.038, PERLMUTT)

	if not offen:
		_ei(k, v(0, 2.51, -2.158), v(1.027, 0.466, 1.51), PERLMUTT)
		_schlauch(k, [
			v(0, 2.849, -3.041), v(0, 2.991, -2.029),
			v(0, 2.867, -1.267), v(0, 2.381, -0.351)
		], 0.051, UV, 1.38)

	# Der Bediener sitzt auf einer gefederten, nahezu liegenden Schale.
	_sitz(k, v(0, 0.366, -2.501), 0, FLIEDER, PERLMUTT)
	_pult(k, v(0, 0.366, -3.547), 0, 1.556, INNEN, EIS)

	for s: float in [-1.0, 1.0]:
		_schlauch(k, [
			v(s * 0.427, 0.46, -2.211),
			v(s * 0.863, 1.012, -2.667),
			v(s * 0.912, 1.231, -3.216),
			v(s * 0.639, 1.22, -3.594)
		], 0.047, ALU)
		_ei(k, v(s * 0.873, 1.184, -2.996),
			v(0.131, 0.107, 0.207), EIS, 0.69)

	_schrank(k, v(0.786, 0.365, -1.442), -90, PERLMUTT, 1.236)

	# Großer Unterarm. Die Krümmung gibt der Kanzel freie Sicht.
	var ruecken: Array = [
		v(0, -0.896, 3.402), v(0, -1.802, 2.284),
		v(0, -2.826, 0.186), v(0, -3.257, -2.583),
		v(0, -2.964, -4.946), v(0, -2.084, -6.735),
		v(0, -0.998, -7.554)
	]

	_schlauch(k, ruecken, 0.361, SCHIEFER)

	for s: float in [-1.0, 1.0]:
		var band: Array = []
		var licht: Array = []
		for p: Vector3 in ruecken:
			band.push_back(p + X * s * 0.315 - Y * 0.105)
			licht.push_back(p + X * s * 0.407 + Y * 0.038)

		_schlauch(k, band, 0.151, PERLMUTT)
		_schlauch(k, licht, 0.036, UV, 1.44)

	for i: int in range(1, ruecken.size() - 1):
		var p: Vector3 = ruecken[i]
		var d: Vector3 = ruecken[i + 1] - ruecken[i - 1]
		_rad(k, p, d, 0.489, 0.228, FLIEDER, 16)
		_ring(k, p, d, 0.491, 0.032, ALU)

	_kabelbaum(k, [
		v(0, 1.263, -3.539), v(0.819, 0.496, -2.386),
		v(0, 0.457, -0.413), v(0, -0.933, 2.819),
		v(0, -1.956, 1.782), v(0, -2.858, -0.135),
		v(0, -3.018, -2.757), v(0, -2.537, -5.131),
		v(0, -0.998, -7.554)
	], 0.047)

	# Vier wie Blütenblätter geöffnete Greiffinger.
	var hand := v(0, -0.998, -7.554)
	_ei(k, hand, v(0.677, 0.677, 0.731), SCHIEFER)
	_ring(k, hand + V * 0.47, Z, 0.59, 0.106, FLIEDER)
	_rad(k, hand + V * 0.615, V, 0.348, 0.213, EIS, 20, 1.96)

	for i: int in 4:
		var a := PI * 0.25 + i * PI * 0.5
		var d := v(cos(a), sin(a), 0)
		var t := v(-sin(a), cos(a), 0)

		var p := hand + d * 0.47 + V * 0.276
		var q := hand + d * 1.364 + V * 0.922
		var r := hand + d * 1.455 + V * 1.941
		var u := hand + d * 0.873 + V * 2.697

		_schlauch(k, [p, q, r, u], 0.158, PERLMUTT)
		_schlauch(k, [p - d * 0.115, q - d * 0.164,
			r - d * 0.164, u - d * 0.083], 0.061, UV, 1.04)

		_rad(k, q, t, 0.208, 0.399, FLIEDER, 12)
		_rad(k, u, -d, 0.164, 0.281, SCHIEFER, 12, 0.0, 0.061)
		_ei(k, u - d * 0.139, v(0.079, 0.079, 0.106), EIS, 1.4)

	# Aus der Kapsel schwenkt ein schmaler Einstieg.
	_b(k, v(-1.932, 0.298, -2.688),
		v(1.146, 0.133, 1.287), PERLMUTT, 0.061)
	_figur(k, v(-1.979, 0.365, -2.669), -90, FLIEDER)

	k.pop()


# ---------------------------------------------------------------------------
# 07 | LOT 17
# Nordlicht, Wartung großer Brücken und Antennenfelder.
# Das Schiff trägt eine begehbare Hochbaustelle.
# ---------------------------------------------------------------------------

static func _lot(k: MeshKit, offen: bool) -> void:
	const BLAU := Color("254ca0")
	const HIMMEL := Color("6c9ac4")
	const ZITRONE := Color("e6da28")
	const NACHT := Color("202f48")
	const ZINK := Color("acb8b8")

	k.push(v(0, -3.85, 0))

	# Zwei lange, getrennte Schwimmkörper, dazwischen freie Sicht.
	for s: float in [-1.0, 1.0]:
		var x := s * 2.448

		_seitenriss(k, x, [
			Vector2(-6.92, 0.227), Vector2(-5.747, -0.603),
			Vector2(4.819, -0.603), Vector2(5.453, -0.176),
			Vector2(5.453, 0.741), Vector2(-5.932, 0.741)
		], 1.201, BLAU, 0.071)

		_b(k, v(x, -0.639, -0.437), v(1.091, 0.141, 10.488), NACHT)
		_b(k, v(x, 0.774, -0.197), v(1.269, 0.136, 10.961), ZINK)

		_motor(k, v(x, 0.078, 5.117), 0.789, 2.262, NACHT, KALT)
		_tank(k, v(x, 1.236, 3.244), 0.423, 3.313, HIMMEL)

		_rohr(k, [
			v(x, 1.236, 4.918), v(x, 1.236, 5.244),
			v(x, 0.078, 5.244)
		])
		_pumpe(k, v(x, 0.684, 5.244), Y, BLAU)
		_ventil(k, v(x, 1.236, 5.104), Z)

		_lampe(k, v(x, 0.326, -6.771), V, 0.159)

	# Drei Querbrücken, die vorderste trägt die Führerkabine.
	for z: float in [-4.342, -0.612, 3.154]:
		_b(k, v(0, 0.527, z), v(4.871, 0.459, 0.669), BLAU)
		_fachwerk(k, v(-2.38, 0.049, z),
			v(2.38, 0.049, z), Y * 0.319, 8, 0.061, ZINK)

	# Niedrige, seitlich versetzte Keilkanzel.
	_grundriss(k, 0.862, [
		Vector2(-1.808, -6.08), Vector2(0.783, -6.08),
		Vector2(1.569, -4.918), Vector2(1.569, -2.311),
		Vector2(-1.808, -2.311)
	], 0.214, BLAU)

	_b(k, v(-0.134, 1.996, -2.393),
		v(3.344, 2.115, 0.162), HIMMEL)
	_b(k, v(1.485, 1.956, -3.821),
		v(0.155, 2.029, 2.81), BLAU)

	_haut(k, v(-1.793, 0.964, -6.049), v(0.81, 0.964, -6.049),
		v(0.81, 1.429, -6.129), v(-1.793, 1.429, -6.129), ZITRONE)
	_haut(k, v(-1.793, 1.429, -6.129), v(0.81, 1.429, -6.129),
		v(1.421, 3.016, -5.152), v(-1.793, 3.016, -5.152), FENSTER, 0.59)

	_haut(k, v(0.81, 1.429, -6.129), v(1.491, 1.429, -4.896),
		v(1.491, 3.016, -4.896), v(1.421, 3.016, -5.152), GLAS, 0.49)

	if not offen:
		_b(k, v(-0.155, 3.106, -3.826),
			v(3.676, 0.204, 3.145), ZITRONE, 0.062)
		_b(k, v(-1.751, 1.983, -5.127),
			v(0.126, 2.022, 1.699), BLAU)
		_b(k, v(-1.833, 2.131, -5.016),
			v(0.046, 1.143, 1.268), GLAS, 0.012, Vector3.ZERO, 0.56)

	_sitz(k, v(-0.263, 0.969, -4.163), 0, NACHT, ZINK)
	_pult(k, v(-0.35, 0.969, -5.184), 0, 1.927, BLAU, KALT)
	_schrank(k, v(0.915, 0.969, -2.787), 180, ZINK, 1.83)
	_b(k, v(-1.031, 1.341, -2.811), v(1.272, 0.742, 0.602), NACHT)

	# Aufklappbarer Kartentisch mit festgeschraubtem Messfernrohr.
	_b(k, v(-1.023, 1.758, -2.86),
		v(1.389, 0.079, 0.739), ZITRONE)
	_rad(k, v(-1.069, 1.937, -2.873), Y, 0.072, 0.33, STAHL)
	_rad(k, v(-1.069, 2.114, -2.873), Z, 0.111, 0.468, NACHT)

	_b(k, v(-2.221, 0.887, -3.433),
		v(1.122, 0.164, 1.469), ZINK)
	_figur(k, v(-2.284, 0.969, -3.467), -90, ZITRONE)

	# Der Turm neigt sich nach Steuerbord, damit die Bühnen frei auskragen.
	var ebenen: Array[Vector3] = [
		v(0, 0.826, 1.13),
		v(0.486, 3.941, 1.47),
		v(0.986, 6.705, 1.81),
		v(1.553, 9.412, 2.15)
	]

	var breite: Array[float] = [2.361, 1.773, 1.314, 0.781]
	var tiefe: Array[float] = [1.761, 1.579, 1.237, 0.801]

	for j: int in 3:
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var a := ebenen[j] + v(sx * breite[j], 0, sz * tiefe[j])
				var b := ebenen[j + 1] + v(
					sx * breite[j + 1], 0, sz * tiefe[j + 1])
				var q := ebenen[j + 1] + v(
					-sx * breite[j + 1], 0, sz * tiefe[j + 1])
				var r := ebenen[j + 1] + v(
					sx * breite[j + 1], 0, -sz * tiefe[j + 1])

				_stab(k, a, b, 0.104, BLAU)
				_stab(k, a, q, 0.045, ZINK)
				_stab(k, a, r, 0.041, HIMMEL)
				_rad(k, b, Y, 0.151, 0.206, ZITRONE, 8)

		var mitte := ebenen[j + 1]
		var w := breite[j + 1] + 1.141
		var t := tiefe[j + 1] + 0.574

		_b(k, mitte, v(w * 2.0, 0.177, t * 2.0),
			ZITRONE if j == 1 else HIMMEL, 0.043)

		_b(k, mitte - Y * 0.139,
			v(w * 1.96, 0.119, t * 1.93), NACHT, 0.023)

		for s: float in [-1.0, 1.0]:
			_gelaender(k, mitte + v(-w + 0.07, 0.087, s * (t - 0.07)),
				mitte + v(w - 0.07, 0.087, s * (t - 0.07)), BLAU)
			_lampe(k, mitte + v(s * (w - 0.09), 0.128, -t),
				v(s * 0.43, -0.31, -1), 0.139, KALT)

		_gelaender(k, mitte + v(w - 0.065, 0.087, -t + 0.07),
			mitte + v(w - 0.065, 0.087, t - 0.07), BLAU)

		var fuss := ebenen[j] + v(-breite[j] - 0.43, 0, -0.34)
		var kopf := mitte + v(-w + 0.44, 0.128, -0.34)
		_leiter(k, fuss, kopf, Z, 0.649, ZITRONE)

	# Die offene Winde fährt Ersatzteile bis zur Turmspitze.
	_haspel(k, v(-2.029, 1.435, 1.143), X, 0.581, 0.733, BLAU, STAHL)
	_stab(k, v(-2.029, 1.472, 1.143),
		v(-1.437, 9.893, 1.982), 0.026, REIFEN)
	_stab(k, v(1.45, 9.47, 2.04),
		v(-1.437, 9.893, 1.982), 0.098, ZITRONE)
	_rad(k, v(-1.437, 9.893, 1.982), Z, 0.224, 0.146, STAHL)

	# Freistehender, kardanischer Peilkopf.
	var kopf := ebenen[3] + Y * 0.982
	_rad(k, kopf - Y * 0.446, Y, 0.238, 0.947, BLAU)
	_ring(k, kopf, X, 0.524, 0.087, ZITRONE)
	_ring(k, kopf, Z, 0.409, 0.064, STAHL)
	_rad(k, kopf, v(0, 0.32, -1), 0.207, 0.846, NACHT)
	_lampe(k, kopf + v(0, 0.146, -0.438), V, 0.153, KALT)

	# Eine krumme, nachträglich verlegte Hauptleitung.
	_kabelbaum(k, [
		v(-0.313, 1.802, -5.173), v(0.897, 1.518, -2.784),
		v(1.857, 0.864, -1.612), v(2.353, 1.062, -0.591),
		v(2.318, 3.974, -0.105), v(2.262, 6.734, 0.593),
		v(2.329, 9.403, 1.338), kopf
	], 0.046)

	for s: float in [-1.0, 1.0]:
		_kabelbaum(k, [
			v(0.897, 1.518, -2.784), v(s * 2.18, 0.906, -1.65),
			v(s * 2.84, 0.878, 2.443), v(s * 2.448, 0.684, 5.244)
		])

	k.pop()


# ---------------------------------------------------------------------------
# 08 | SONNENUHR
# Meridian, zivile Präzisionsvermessung.
# Der freie Innenkreis ist der eigentliche Arbeitsraum.
# ---------------------------------------------------------------------------

static func _sonnenuhr(k: MeshKit, offen: bool) -> void:
	const ROSÉ := Color("cc8179")
	const EMAILLE := Color("f0dbba")
	const BRONZE := Color("a96d45")
	const PFLAUME := Color("59394d")
	const SAMT := Color("875065")
	const HONIG := Color("ffb763")
	const OPAL := Color("8de2d2")

	k.push(v(0, -0.88, 0))

	# Zwei konzentrische, begehbare Schienen statt eines Längsrumpfs.
	_ring(k, Vector3.ZERO, Y, 6.591, 0.164, BRONZE, 0.0, 72)
	_ring(k, Y * 0.021, Y, 5.388, 0.129, PFLAUME, 0.0, 72)
	_ring(k, Y * 0.316, Y, 6.596, 0.052, ALU, 0.0, 72)

	for i: int in 36:
		var a := TAU * float(i) / 36.0
		var b := TAU * float(i + 1) / 36.0
		var d := v(cos(a), 0, sin(a))
		var q := v(cos(b), 0, sin(b))

		_stab(k, d * 5.351, d * 6.657, 0.067, BRONZE)

		# Die wechselnden Segmente bilden eine ablesbare Winkelskala.
		var p0 := d.lerp(q, 0.025)
		var p1 := d.lerp(q, 0.975)
		_haut(k, p0 * 5.423 + Y * 0.137,
			p1 * 5.423 + Y * 0.137,
			p1 * 6.543 + Y * 0.137,
			p0 * 6.543 + Y * 0.137,
			EMAILLE if i % 3 else ROSÉ, 0.0, 0.122)

		if i % 3 == 0:
			_stab(k, d * 5.41 + Y * 0.22,
				d * 6.08 + Y * 0.22, 0.033, PFLAUME)

		if i % 6 == 0:
			_rad(k, d * 6.56 + Y * 0.388,
				Y, 0.116, 0.521, BRONZE, 12)
			_ei(k, d * 6.56 + Y * 0.694,
				v(0.114, 0.132, 0.114), HONIG, 1.47)

	# Sechs unterschiedliche Messstationen schauen zum freien Zentrum.
	for i: int in 6:
		var a := TAU * float(i) / 6.0 + 0.048
		var d := v(cos(a), 0, sin(a))
		var t := v(-sin(a), 0, cos(a))
		var p := d * 5.927 + Y * 0.211

		_rad(k, p + Y * 0.173, Y, 0.395, 0.346, PFLAUME, 16)
		_rad(k, p + Y * 0.514, Y, 0.143, 0.42, BRONZE, 16)

		var optik := p + Y * (0.958 + 0.157 * (i % 3))
		_ring(k, optik, t, 0.372, 0.066, MESSING)

		_rad(k, optik, -d, 0.268, 0.971,
			EMAILLE if i % 2 else SAMT, 20, 0.0, 0.328)
		_rad(k, optik - d * 0.499, d,
			0.283, 0.047, OPAL, 24, 1.044)
		_ring(k, optik - d * 0.511, d, 0.319, 0.048, BRONZE)
		_ring(k, optik + d * 0.338, d, 0.282, 0.032, STAHL)

		_schlauch(k, [
			p + d * 0.43, p + d * 0.521 + Y * 0.279,
			optik + d * 0.593 - Y * 0.147, optik + d * 0.419
		], 0.037, KABEL)

	# Oberer Meridianbogen. Seine Mitte bleibt optisch frei.
	var bogen: Array = []
	var innenbogen: Array = []

	for i: int in 25:
		var a := PI * float(i) / 24.0
		bogen.push_back(v(cos(a) * 6.18, 0.249 + sin(a) * 4.702, 1.08))
		innenbogen.push_back(v(cos(a) * 5.748, 0.249 + sin(a) * 4.218, 1.08))

	_schlauch(k, bogen, 0.096, BRONZE, 0.0, 2)
	_schlauch(k, innenbogen, 0.061, EMAILLE, 0.0, 2)

	for i: int in range(0, 25, 2):
		var p: Vector3 = bogen[i]
		var q: Vector3 = innenbogen[i]
		_stab(k, p, q, 0.032, MESSING)

	var zenit: Vector3 = innenbogen[12]
	_ring(k, zenit, Z, 0.329, 0.074, PFLAUME)
	_lampe(k, zenit - Y * 0.169, -Y, 0.202, OPAL)

	# Zwei außen angehängte Arbeitskörbe, verschieden weit ausgefahren.
	for i: int in 2:
		var a := 0.64 if i == 0 else 3.63
		var d := v(cos(a), 0, sin(a))
		var t := v(-sin(a), 0, cos(a))
		var start := d * 6.586 + Y * 0.36
		var ende := d * (8.103 if i == 0 else 7.584) + Y * 0.107

		_stab(k, start, ende, 0.129, BRONZE)
		_stab(k, start + Y * 0.369, ende + Y * 0.253, 0.057, CHROM)
		_rad(k, ende, Y, 0.781, 0.17, SAMT, 16)
		_ring(k, ende + Y * 0.98, Y, 0.747, 0.041, EMAILLE)

		for j: int in 6:
			var b := TAU * float(j) / 6.0
			var p := ende + v(cos(b), 0, sin(b)) * 0.747
			_stab(k, p, p + Y * 0.98, 0.026, BRONZE)

		_haspel(k, ende + t * 0.406 + Y * 0.398,
			t, 0.236, 0.34, EMAILLE, KABEL)
		_schlauch(k, [start, start + d * 0.56 - Y * 0.411,
			ende - d * 0.224 - Y * 0.394,
			ende + t * 0.406 + Y * 0.398], 0.039, KABEL)

	# Der Pilot bewohnt die vordere Verdickung des Rings.
	var mitte := v(0, 0.362, -6.211)
	_ei(k, mitte - Y * 0.356, v(2.417, 0.731, 1.778), PFLAUME)
	_b(k, mitte, v(3.907, 0.179, 2.831), EMAILLE, 0.081)

	for i: int in 24:
		var a := TAU * float(i) / 24.0
		var b := TAU * float(i + 1) / 24.0
		var m := (a + b) * 0.5

		if sin(m) < -0.78 and absf(cos(m)) < 0.44:
			continue
		if offen and sin(m) < 0.0:
			continue

		var p := mitte + v(sin(a) * 2.152, 0, -cos(a) * 1.571)
		var q := mitte + v(sin(b) * 2.152, 0, -cos(b) * 1.571)
		var r := mitte + v(sin(b) * 2.031, 0.891, -cos(b) * 1.469)
		var t := mitte + v(sin(a) * 2.031, 0.891, -cos(a) * 1.469)
		var u := mitte + v(sin(a) * 1.495, 2.223, -cos(a) * 1.084)
		var w := mitte + v(sin(b) * 1.495, 2.223, -cos(b) * 1.084)

		_haut(k, p, q, r, t, ROSÉ, 0.0, 0.096)
		_haut(k, t, r, w, u, Color("476a6b"), 0.58, 0.048)

		if i % 3 == 0:
			_stab(k, t, u, 0.054, BRONZE)

	if not offen:
		_ei(k, mitte + Y * 2.192, v(1.566, 0.398, 1.172), EMAILLE)
		_ring(k, mitte + Y * 2.538, Y, 0.361, 0.052, BRONZE)
		_rad(k, mitte + Y * 2.588, Y, 0.291, 0.196, OPAL, 20, 0.86)

	# Der Sitz ist zum Messkreis gedreht.
	_sitz(k, v(0.353, 0.452, -6.479), 180, SAMT, MESSING)
	_pult(k, v(0.353, 0.452, -5.473), 180, 1.916, PFLAUME, OPAL)
	_schrank(k, v(1.391, 0.452, -6.541), -90, ROSÉ, 1.472)

	_b(k, v(-1.053, 0.812, -6.816),
		v(0.908, 0.723, 0.491), HOLZ, 0.065)
	_rad(k, v(-1.053, 1.205, -6.816), Y, 0.34, 0.081, MESSING, 24)
	_ring(k, v(-1.053, 1.419, -6.816), Z, 0.218, 0.023, BRONZE)
	_ring(k, v(-1.053, 1.419, -6.816), X, 0.184, 0.019, MESSING)

	# Zwei getrennte Maschinenhäuser am hinteren Ring.
	for s: float in [-1.0, 1.0]:
		var x := s * 2.019
		var p := v(x, -0.313, 5.632)

		_ei(k, p, v(1.206, 0.887, 1.933), PFLAUME)
		_tank(k, p + X * s * 0.691 + Y * 0.54,
			0.427, 2.492, ROSÉ)
		_motor(k, v(x, -0.335, 6.731), 0.827, 1.961, BRONZE, HONIG)

		_rohr(k, [
			v(x + s * 0.691, 0.227, 6.889),
			v(x + s * 0.691, 0.227, 7.064),
			v(x, 0.227, 7.064), v(x, -0.335, 7.064)
		], 0.066, KUPFER)
		_pumpe(k, v(x + s * 0.337, 0.227, 7.064), X, EMAILLE)
		_ventil(k, v(x, -0.065, 7.064), Y, Z)

		# Kabel und Daten folgen getrennt den beiden Ringhälften.
		var weg: Array = [
			v(0.353, 1.316, -5.473),
			v(s * 1.213, 0.495, -5.816)
		]
		for i: int in 19:
			var a := -PI * 0.5 + PI * float(i) / 18.0
			weg.push_back(v(s * cos(a) * 5.713,
				-0.119, sin(a) * 5.713))
		weg.push_back(v(x, -0.216, 5.917))
		weg.push_back(v(x + s * 0.337, 0.227, 7.064))
		weg.push_back(v(x, -0.335, 7.064))
		_kabelbaum(k, weg, 0.036)

	_b(k, v(-2.414, 0.364, -6.159),
		v(1.266, 0.176, 1.427), BRONZE, 0.073)
	_figur(k, v(-2.424, 0.452, -6.128), -90, EMAILLE)

	_schrift(k, v(0, 0.849, -7.797), v(0, 180, 0),
		"MERIDIAN", 0.204, EMAILLE)

	k.pop()

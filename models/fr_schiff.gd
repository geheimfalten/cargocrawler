extends RefCounted

##                         DIE MORGENPOST
##                   Ein Schiff für lange Sonntage
##
## Name:       Morgenpost
## Typ:        Reisendes Postamt, Teesalon und Aussichtsschiff
## Erbauer:    Geschwister Sora und Emil Venn, Freie Werft Pelagien
## Baujahr:    2191
## Maße:       22,40 × 10,80 × 30,00 m einschließlich Sonnensegel
## Besatzung:  Zwei, dazu acht Gäste und gelegentlich eine Katze
##
## Die Geschwister Venn bauten die Morgenpost aus dem aufgegebenen
## Entwurf eines interplanetaren Segelrennboots.
## Als die letzte regelmäßige Postlinie der äußeren Siedlungen
## eingestellt wurde, übernahmen sie die Strecke und richteten
## zwischen den alten Navigationsständen einen Teesalon ein.
## Heute kennt man das Schiff an seinem geflickten goldenen Segel
## und daran, dass ein Brief persönlich übergeben wird.
##
## Gestaltung:
## Tiefes Petrol, warmes Porzellan und Aprikosengold.
## Die Silhouette folgt einem Mantarochen, dessen Flügelspitzen
## sich nach oben rollen. Der gläserne Wintergarten sitzt in der
## Mitte des Rückens. Hinter ihm entfaltet sich ein asymmetrisches
## Sonnensegel aus einzeln verspannten Bahnen.
##
## Die Außenhaut wird als zusammenhängendes parametrisches Loft
## mit analytisch angenäherten Normalen aufgebaut. Die seitlichen
## Triebwerkskörper entstehen unmittelbar im Flügelprofil.
##
## MeshKit besitzt ein gemeinsames Material ohne eigenen
## Transparenzkanal. Die großen Sichtflächen werden deshalb aus
## Metallrahmen, schmalen Glassäumen und Reflexstreifen aufgebaut.
## Die freien Sichtfelder lassen den eingerichteten Innenraum sehen.
##
## fr_salon verwendet dieselbe Einrichtung wie fr_boot.
## Die offene Schnittansicht hat keine Decke und keine Vorderwand.
##
## Alle Koordinaten in Metern. +Y oben, Bug nach -Z.
## Keine externen Modelle oder zusätzlichen Ressourcen.


# ===========================================================================
# Palette
# ===========================================================================

const PORZELLAN := Color("eee9d9")
const MILCH := Color("f6f0df")
const KALK := Color("d9d4c2")
const SAND := Color("cabda2")
const ELFEN := Color("e4dbc3")

const PETROL := Color("17494d")
const PETROL_HELL := Color("286366")
const PETROL_TIEF := Color("103338")
const SEE := Color("30777a")
const GRUENSPAN := Color("548a80")
const NACHT := Color("10252c")
const TINTE := Color("0d1b23")

const APRIKOSE := Color("e69655")
const MANDARINE := Color("d47743")
const KORALLE := Color("c9634b")
const HONIG := Color("e9b86b")
const SAFRAN := Color("d99a43")
const ROT := Color("a5473d")

const MESSING := Color("c59b57")
const GOLD := Color("e1bc77")
const KUPFER := Color("a96e49")
const BRONZE := Color("896342")
const CHROM := Color("c3d1cf")
const ALU := Color("a5b4b1")
const STAHL := Color("627778")
const EISEN := Color("384d52")
const GRAPHIT := Color("29363a")
const FUGE := Color("17282b")
const GUMMI := Color("202a2d")

const EICHE := Color("b18a5e")
const EICHE_HELL := Color("c69c6c")
const EICHE_DUNKEL := Color("90623f")
const NUSS := Color("70452e")
const KIRSCH := Color("995939")

const SAMT := Color("28696a")
const SAMT_HELL := Color("397e7b")
const LEINEN := Color("e0cba7")
const ZIMT := Color("b96043")
const TEPPICH := Color("a74e3f")
const WOLLE := Color("edd9b7")
const STOFF_BLAU := Color("506e7e")

const GLAS := Color("83b9bd")
const GLASHELL := Color("b4d8d6")
const GLASDUNKEL := Color("325967")
const REFLEX := Color("9ccac8")

const LICHT := Color("ffcb83")
const LICHTHELL := Color("ffe6b4")
const LICHTKALT := Color("8edadd")
const LICHTROT := Color("ff7054")
const LICHTGRUEN := Color("9cdbac")
const GLUT := Color("f3a767")

const BLATT := Color("447c50")
const BLATT_HELL := Color("82a95e")
const BLATT_DUNKEL := Color("245744")
const BLATT_BLAU := Color("3c8471")
const STAMM := Color("785239")
const ERDE := Color("493426")
const BLUETE := Color("efa966")
const BLUETE_ROT := Color("dd715d")

const SEGEL_A := Color("d6a354")
const SEGEL_B := Color("e1b467")
const SEGEL_C := Color("bb8047")
const SEGEL_D := Color("edd098")
const SEGEL_NAHT := Color("725438")

const PAPIER := Color("eee1bf")
const DRUCK := Color("35494a")

const SEITEN := [-1.0, 1.0]

const SCHIFF_MASS := Vector3(22.40, 10.80, 30.00)
const SALON_MASS := Vector3(6.00, 3.00, 5.00)

const SALON_Y := 1.27
const SALON_Z := -2.30

const LOFT_Z := 132
const LOFT_X := 88


# ===========================================================================
# Öffentliche Schnittstelle
# ===========================================================================

static func ids() -> PackedStringArray:
	return PackedStringArray([
		"fr_boot",
		"fr_salon",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"fr_boot":
			_morgenpost(k)
			return _einpassen(k, SCHIFF_MASS)

		"fr_salon":
			_salon(k, true)
			return _einpassen(k, SALON_MASS)

		_:
			push_error("Unbekanntes Modell der Freien Werft: " + id)

	return k


## Die endgültige Außenkontur bestimmt die Skalierung.
## Der Ursprung bleibt mittig auf der untersten Ebene.
static func _einpassen(k: MeshKit, ziel: Vector3) -> MeshKit:
	var box := k.aabb()

	if box.size.x <= 0.0 or box.size.y <= 0.0 or box.size.z <= 0.0:
		return k

	var faktor := ziel / box.size
	var mitte := Vector3(
		box.get_center().x,
		box.position.y,
		box.get_center().z
	)

	var basis := Basis.from_scale(faktor)
	var xf := Transform3D(basis, -(basis * mitte))
	var ausgabe := MeshKit.new()

	ausgabe.add_kit(k, xf)

	if ausgabe.tri_count() > 300000:
		push_warning(
			"Morgenpost: Dreiecksbudget überschritten (%d)." %
			ausgabe.tri_count()
		)

	return ausgabe


# ===========================================================================
# Materialien und Werkzeuge
# ===========================================================================

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [MESSING, GOLD, KUPFER, BRONZE]:
		k.mat(c, 0.84, 0.29)
	elif c in [CHROM, ALU]:
		k.mat(c, 0.87, 0.24)
	elif c in [STAHL, EISEN, GRAPHIT]:
		k.mat(c, 0.73, 0.43)
	elif c in [PORZELLAN, MILCH, KALK, SAND, ELFEN]:
		k.mat(c, 0.16, 0.34)
	elif c in [PETROL, PETROL_HELL, PETROL_TIEF, SEE, GRUENSPAN]:
		k.mat(c, 0.28, 0.38)
	elif c in [GLAS, GLASHELL, GLASDUNKEL, REFLEX]:
		k.mat(c, 0.31, 0.11, 0.045)
	elif c in [LICHT, LICHTHELL]:
		k.mat(c, 0.02, 0.23, 2.45)
	elif c in [LICHTKALT, LICHTROT, LICHTGRUEN]:
		k.mat(c, 0.02, 0.22, 1.95)
	elif c == GLUT:
		k.mat(c, 0.08, 0.32, 1.15)
	elif c in [SEGEL_A, SEGEL_B, SEGEL_C, SEGEL_D]:
		k.mat(c, 0.49, 0.36, 0.13)
	elif c in [EICHE, EICHE_HELL, EICHE_DUNKEL, NUSS, KIRSCH]:
		k.mat(c, 0.03, 0.46)
	elif c in [SAMT, SAMT_HELL, LEINEN, ZIMT, WOLLE, STOFF_BLAU, TEPPICH]:
		k.mat(c, 0.0, 0.88)
	elif c in [BLATT, BLATT_HELL, BLATT_DUNKEL, BLATT_BLAU]:
		k.mat(c, 0.02, 0.56)
	elif c in [FUGE, GUMMI, NACHT, TINTE]:
		k.mat(c, 0.08, 0.73)
	else:
		k.mat(c, 0.08, 0.56)


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase := 0.004,
	rot := Vector3.ZERO
) -> void:
	_mat(k, c)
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
	n := 20,
	fase := 0.003,
	oben := -1.0
) -> void:
	_mat(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase, oben)
	k.pop()


static func _ei(
	k: MeshKit,
	p: Vector3,
	r: Vector3,
	c: Color,
	n := 20,
	m := 12,
	rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.ellipsoid(r, n, m)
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

	if d.length_squared() < 0.00000001:
		return

	_rad(k, (a + b) * 0.5, d, r, d.length(), c, n, 0.0)


static func _rohr(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 8,
	sub := 1
) -> void:
	if punkte.size() < 2:
		return

	_mat(k, c)

	if sub > 1:
		k.tube(MeshKit.smooth_points(punkte, sub), r, n, true)
	else:
		k.tube(punkte, r, n, true)


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	d: float,
	c: Color,
	n := 32,
	m := 8
) -> void:
	_mat(k, c)
	k.push_dir(p, achse)
	k.torus(r, d, n, m)
	k.pop()


static func _oval(
	k: MeshKit,
	p: Vector3,
	u: Vector3,
	v: Vector3,
	rx: float,
	ry: float,
	d: float,
	c: Color,
	n := 40
) -> void:
	var weg := PackedVector3Array()

	for i: int in range(n + 1):
		var a := TAU * float(i) / float(n)
		weg.push_back(p + u * cos(a) * rx + v * sin(a) * ry)

	_rohr(k, weg, d, c, 8)


static func _text(
	k: MeshKit,
	p: Vector3,
	rot: Vector3,
	inhalte: String,
	h: float,
	c: Color
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.label(inhalte, h)
	k.pop()


static func _flaeche(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3,
	farbe: Color,
	beidseitig := true
) -> void:
	var n := (b - a).cross(d - a)

	if n.length_squared() < 0.0000000001:
		n = (c - a).cross(d - b)

	if n.length_squared() < 0.0000000001:
		return

	n = n.normalized()

	_mat(k, farbe)

	k.quad(
		k.vert(a, n),
		k.vert(b, n),
		k.vert(c, n),
		k.vert(d, n)
	)

	if beidseitig:
		k.quad(
			k.vert(d, -n),
			k.vert(c, -n),
			k.vert(b, -n),
			k.vert(a, -n)
		)


static func _dreieck(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	farbe: Color
) -> void:
	var n := (b - a).cross(c - a)

	if n.length_squared() < 0.000000001:
		return

	n = n.normalized()
	_mat(k, farbe)

	k.tri(k.vert(a, n), k.vert(b, n), k.vert(c, n))
	k.tri(k.vert(c, -n), k.vert(b, -n), k.vert(a, -n))


static func _brett(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	h: float,
	t: float,
	c: Color,
	ref := Vector3.UP
) -> void:
	var d := b - a

	if d.length_squared() < 0.00000001:
		return

	var x := d.normalized()
	var z := x.cross(ref)

	if z.length_squared() < 0.000001:
		z = x.cross(Vector3.BACK)

	if z.length_squared() < 0.000001:
		z = x.cross(Vector3.RIGHT)

	z = z.normalized()
	var y := z.cross(x).normalized()

	_mat(k, c)
	k.push_x(Transform3D(Basis(x, y, z), (a + b) * 0.5))
	k.box(Vector3(d.length(), h, t), minf(h, t) * 0.16)
	k.pop()


static func _rahmen(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	r: float,
	rand: float,
	tiefe: float,
	c: Color,
	rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.frame(
		MeshKit.round_rect(w, h, r, 6),
		MeshKit.round_rect(
			w - rand * 2.0,
			h - rand * 2.0,
			maxf(0.002, r - rand),
			6
		),
		tiefe
	)
	k.pop()


static func _verlauf(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _glocke(x: float, mitte: float, breite: float) -> float:
	var t := (x - mitte) / breite
	return exp(-t * t)


# ===========================================================================
# Gesamtmodell
# ===========================================================================

static func _morgenpost(k: MeshKit) -> void:
	_loft(k)
	_fluegelkanten(k)
	_hautdetails(k)
	_bugfries(k)
	_heck(k)

	for s: float in SEITEN:
		_triebwerk(k, s)
		_fluegelfinger(k, s)
		_bullaugen(k, s)
		_fender(k, s)
		_lackgeschichte(k, s)

	_cockpit(k)
	_cockpitglas(k)

	# Dieselben Möbel und Oberflächen wie in der Schnittansicht.
	k.push(Vector3(0, SALON_Y, SALON_Z))
	_salon(k, false)
	k.pop()

	_wintergarten(k)
	_postschalter(k)
	_segel(k)
	_bauch(k)
	_antennen(k)


# ===========================================================================
# Loft der Morgenpost
#
# Der Querschnitt wird über die normierte Spannweite u aufgebaut.
# u = 0 liegt auf dem Rücken, u = +/-1 an der Flügelspitze.
# Eine gemeinsame Höhenfunktion beschreibt Rücken, Flügelwurzel,
# Muskeln der Antriebsgondeln und hochgezogene Außenkanten.
# ===========================================================================

const KONTUR := [
	[-15.00, 0.085, 1.48, 0.10],
	[-14.60, 0.73, 1.49, 0.34],
	[-13.50, 1.55, 1.50, 0.69],
	[-12.00, 2.28, 1.55, 1.01],
	[-10.50, 2.94, 1.62, 1.28],
	[-9.00, 3.44, 1.69, 1.47],
	[-7.00, 4.27, 1.75, 1.63],
	[-5.00, 5.21, 1.78, 1.75],
	[-3.00, 6.27, 1.80, 1.80],
	[-1.00, 7.59, 1.80, 1.80],
	[1.00, 8.95, 1.78, 1.77],
	[3.00, 10.19, 1.72, 1.66],
	[5.00, 10.98, 1.64, 1.52],
	[6.50, 11.14, 1.58, 1.39],
	[7.80, 10.82, 1.51, 1.27],
	[9.00, 9.91, 1.46, 1.17],
	[10.20, 8.53, 1.40, 1.05],
	[11.40, 6.98, 1.36, 0.93],
	[12.50, 5.43, 1.32, 0.81],
	[13.50, 3.50, 1.29, 0.67],
	[14.30, 2.10, 1.28, 0.52],
	[15.00, 0.81, 1.28, 0.31],
]


static func _kurve(z: float, spalte: int) -> float:
	if z <= float(KONTUR[0][0]):
		return float(KONTUR[0][spalte])

	if z >= float(KONTUR[-1][0]):
		return float(KONTUR[-1][spalte])

	for i: int in range(KONTUR.size() - 1):
		var a: Array = KONTUR[i]
		var b: Array = KONTUR[i + 1]

		if z > float(b[0]):
			continue

		var vor: Array = KONTUR[maxi(i - 1, 0)]
		var nach: Array = KONTUR[mini(i + 2, KONTUR.size() - 1)]

		var t := inverse_lerp(float(a[0]), float(b[0]), z)
		var t2 := t * t
		var t3 := t2 * t
		var l := float(b[0]) - float(a[0])

		var ma := (
			(float(b[spalte]) - float(vor[spalte])) /
			(float(b[0]) - float(vor[0]))
		)

		var mb := (
			(float(nach[spalte]) - float(a[spalte])) /
			(float(nach[0]) - float(a[0]))
		)

		return (
			(2.0 * t3 - 3.0 * t2 + 1.0) * float(a[spalte])
			+ (t3 - 2.0 * t2 + t) * ma * l
			+ (-2.0 * t3 + 3.0 * t2) * float(b[spalte])
			+ (t3 - t2) * mb * l
		)

	return float(KONTUR[-1][spalte])


static func _breite(z: float) -> float:
	return _kurve(z, 1)


static func _motorx(z: float) -> float:
	return 5.10 + 0.54 * _verlauf(2.0, 9.0, z)


static func _punkt(u: float, z: float, oben: bool) -> Vector3:
	var w := _breite(z)
	var x := u * w
	var ax := absf(x)
	var f := absf(u)

	var mitte := _kurve(z, 2)
	var dicke := _kurve(z, 3)

	var zentral := 1.0 / (1.0 + pow(ax / 3.72, 3.8))
	var rand := sqrt(maxf(0.0, 1.0 - f * f))

	var flach := 0.135 + 0.865 * zentral
	var mantel := dicke * flach * rand

	var fluegel := _verlauf(-7.0, 1.5, z)
	var rueck := 1.0 - _verlauf(10.0, 14.0, z)

	var aufschwung := (
		pow(f, 5.6) * fluegel * rueck
		* (0.50 + 0.93 * _glocke(z, 6.1, 2.9))
	)

	var senke := -0.39 * _glocke(ax, 4.20, 2.50) * fluegel

	var motor := (
		_glocke(ax, _motorx(z), 1.20)
		* _verlauf(-0.2, 4.2, z)
		* (1.0 - _verlauf(10.4, 12.9, z))
		* rand
	)

	var ruecken := (
		_glocke(ax, 0.0, 2.20)
		* _glocke(z, 5.0, 4.70)
		* 0.39
	)

	var y := mitte + aufschwung + senke

	if oben:
		y += mantel + motor * 0.98 + ruecken
	else:
		y -= mantel + motor * 0.41

	return Vector3(x, y, z)


static func _oben(x: float, z: float) -> Vector3:
	return _punkt(clampf(x / _breite(z), -1.0, 1.0), z, true)


static func _unten(x: float, z: float) -> Vector3:
	return _punkt(clampf(x / _breite(z), -1.0, 1.0), z, false)


static func _normal(u: float, z: float, oben: bool) -> Vector3:
	var a := _punkt(maxf(-1.0, u - 0.001), z, oben)
	var b := _punkt(minf(1.0, u + 0.001), z, oben)

	var c := _punkt(u, maxf(-15.0, z - 0.012), oben)
	var d := _punkt(u, minf(15.0, z + 0.012), oben)

	var n := (d - c).cross(b - a).normalized()

	if n.length_squared() < 0.01:
		n = Vector3.UP

	if n.y < 0.0:
		n = -n

	return n if oben else -n


static func _ausschnitt(x: float, z: float) -> bool:
	var ax := absf(x)

	# Offene Sicht in den Salon.
	if z > -4.92 and z < 0.37 and ax < 3.08:
		return true

	# Cockpithaube.
	var f := (z + 9.16) / 2.53
	if f * f + pow(ax / 2.12, 2.0) < 1.0:
		return true

	return false


static func _hautfarbe(u: float, z: float, oben: bool) -> Color:
	var a := absf(u)
	var x := a * _breite(z)

	if not oben:
		if a > 0.89:
			return PETROL
		if x < 1.36:
			return PETROL_TIEF
		return PETROL_HELL

	if a > 0.962:
		return MESSING

	if a > 0.916:
		return PETROL

	if a > 0.87:
		return APRIKOSE

	if z < -8.0 and a < 0.37:
		return PETROL

	if z > 1.0 and z < 11.4:
		if absf(x - _motorx(z)) < 0.84:
			return PETROL

	if x < 0.60 and z > 0.40:
		return PETROL_HELL

	if a > 0.72:
		return ELFEN

	return PORZELLAN


static func _loft(k: MeshKit) -> void:
	for oben: bool in [true, false]:
		var vorige := PackedInt32Array()

		for j: int in range(LOFT_Z + 1):
			var z := lerpf(-15.0, 15.0, float(j) / float(LOFT_Z))
			var reihe := PackedInt32Array()

			for i: int in range(LOFT_X + 1):
				var u := lerpf(-1.0, 1.0, float(i) / float(LOFT_X))
				var p := _punkt(u, z, oben)
				var n := _normal(u, z, oben)

				_mat(k, _hautfarbe(u, z, oben))
				reihe.push_back(k.vert(p, n))

			if j > 0:
				var zm := z - 15.0 / float(LOFT_Z)

				for i: int in LOFT_X:
					var u := lerpf(-1.0, 1.0, (float(i) + 0.5) / float(LOFT_X))

					if oben and _ausschnitt(u * _breite(zm), zm):
						continue

					k.quad(
						vorige[i],
						vorige[i + 1],
						reihe[i + 1],
						reihe[i]
					)

			vorige = reihe

	# Endflächen an der Nase und dem kurzen Zentralheck.
	for z: float in [-15.0, 15.0]:
		for i: int in LOFT_X:
			var u := lerpf(-1.0, 1.0, float(i) / float(LOFT_X))
			var v := lerpf(-1.0, 1.0, float(i + 1) / float(LOFT_X))

			_flaeche(
				k,
				_punkt(u, z, true),
				_punkt(v, z, true),
				_punkt(v, z, false),
				_punkt(u, z, false),
				MESSING if z < 0.0 else PETROL_TIEF
			)


# ===========================================================================
# Flügelkanten, keramische Platten und Reparaturen
# ===========================================================================

static func _fluegelkanten(k: MeshKit) -> void:
	for s: float in SEITEN:
		var rand := PackedVector3Array()
		var licht := PackedVector3Array()
		var saum := PackedVector3Array()
		var unterzug := PackedVector3Array()

		for i: int in 121:
			var z := lerpf(-14.86, 14.84, float(i) / 120.0)

			rand.push_back(_punkt(s, z, true))
			licht.push_back(_punkt(s * 0.958, z, true) + Vector3.UP * 0.009)
			saum.push_back(_punkt(s * 0.864, z, true) + Vector3.UP * 0.009)
			unterzug.push_back(_punkt(s * 0.92, z, false))

		_rohr(k, rand, 0.038, MESSING, 10)
		_rohr(k, licht, 0.014, LICHT, 8)
		_rohr(k, saum, 0.016, GOLD, 8)
		_rohr(k, unterzug, 0.021, GRUENSPAN, 8)

		# Geschwungene Aufteilung der äußeren Steuerflächen.
		for i: int in 7:
			var z0 := 4.50 + float(i) * 0.86
			var weg := PackedVector3Array()

			for j: int in 17:
				var t := float(j) / 16.0
				var u := s * lerpf(0.61, 0.974, t)
				var z := z0 + 1.18 * t + sin(t * PI) * 0.16

				weg.push_back(_punkt(u, z, true) + Vector3.UP * 0.011)

			_rohr(k, weg, 0.009, FUGE, 6)


static func _hautdetails(k: MeshKit) -> void:
	for s: float in SEITEN:
		# Längsfugen mit unterschiedlichen Materialanschlüssen.
		for j: int in 4:
			var weg := PackedVector3Array()

			for i: int in 65:
				var z := lerpf(-10.2, 12.6, float(i) / 64.0)
				var u := s * (0.48 + float(j) * 0.085)

				if _ausschnitt(u * _breite(z), z):
					if weg.size() > 1:
						_rohr(k, weg, 0.009, SILBERFARBE(), 6)
					weg = PackedVector3Array()
					continue

				weg.push_back(_punkt(u, z, true) + Vector3.UP * 0.009)

			if weg.size() > 1:
				_rohr(k, weg, 0.009, SILBERFARBE(), 6)

		# Keramikfelder aus leicht gegeneinander versetzten Bahnen.
		for j: int in 13:
			var z0 := -1.20 + float(j) * 0.83
			var z1 := z0 + 0.795

			for i: int in 5:
				var u0 := 0.665 + float(i) * 0.043
				var u1 := u0 + 0.040
				var versatz := 0.18 if i % 2 else 0.0

				var a := _punkt(s * u0, z0 + versatz, true)
				var b := _punkt(s * u1, z0 + versatz, true)
				var c := _punkt(s * u1, z1 + versatz, true)
				var d := _punkt(s * u0, z1 + versatz, true)

				var farbe := ELFEN

				if (i + 2 * j) % 5 == 0:
					farbe = MILCH
				elif (i * 3 + j) % 7 == 0:
					farbe = KALK

				var hoch := Vector3.UP * 0.012

				_flaeche(k, a + hoch, b + hoch, c + hoch, d + hoch,
					farbe, false)

	# Kielnaht.
	var kiel := PackedVector3Array()

	for i: int in 81:
		var z := lerpf(-14.50, 14.60, float(i) / 80.0)
		kiel.push_back(_unten(0, z) + Vector3.DOWN * 0.008)

	_rohr(k, kiel, 0.024, BRONZE, 8)


static func SILBERFARBE() -> Color:
	return ALU


static func _lackgeschichte(k: MeshKit, s: float) -> void:
	# Ausgetauschtes Porzellanfeld und handgezogene Messingklammern.
	var z0 := 3.10 if s < 0.0 else 6.62
	var u0 := 0.736 if s < 0.0 else 0.788

	var ecken := PackedVector3Array([
		_punkt(s * u0, z0, true),
		_punkt(s * (u0 + 0.096), z0 + 0.13, true),
		_punkt(s * (u0 + 0.091), z0 + 1.04, true),
		_punkt(s * (u0 - 0.006), z0 + 0.88, true),
	])

	for i: int in ecken.size():
		ecken[i] += Vector3.UP * 0.032

	_flaeche(k, ecken[0], ecken[1], ecken[2], ecken[3],
		KALK if s < 0.0 else GRUENSPAN)

	for i: int in 4:
		var a := ecken[i]
		var b := ecken[(i + 1) % 4]

		_stab(k, a, b, 0.012, BRONZE, 6)

		for j: int in 5:
			var p := a.lerp(b, (float(j) + 0.5) / 5.0)

			_mat(k, MESSING)
			k.bolt(p, Vector3.UP, 0.012)

	# Dünne, unterschiedlich lange Spuren früherer Lackschäden.
	for i: int in 23:
		var z := z0 - 0.42 + float(i) * 0.083
		var u := s * (u0 - 0.048 + sin(float(i) * 2.37) * 0.014)

		var a := _punkt(u, z, true) + Vector3.UP * 0.016
		var b := _punkt(u + s * 0.009, z + 0.080 + 0.023 * float(i % 4), true)
		b += Vector3.UP * 0.016

		_stab(k, a, b, 0.0035, STAHL if i % 3 else KUPFER, 5)


# ===========================================================================
# Bugfries und Namenszug
# ===========================================================================

static func _bugfries(k: MeshKit) -> void:
	# Zwei Messingzweige wachsen aus dem kleinen Nasenstück.
	for s: float in SEITEN:
		var ast := PackedVector3Array()

		for i: int in 42:
			var t := float(i) / 41.0
			var z := lerpf(-14.65, -10.10, t)
			var u := s * (0.15 + 0.47 * t + 0.048 * sin(t * TAU))

			ast.push_back(_punkt(u, z, true) + Vector3.UP * 0.027)

		_rohr(k, ast, 0.022, GOLD, 8)

		for i: int in 11:
			var t := (float(i) + 1.0) / 12.0
			var z := lerpf(-14.65, -10.10, t)
			var u := s * (0.15 + 0.47 * t + 0.048 * sin(t * TAU))

			var a := _punkt(u, z, true) + Vector3.UP * 0.031
			var b := _punkt(u + s * 0.085, z + 0.23, true)
			b += Vector3.UP * 0.035

			var m := (a + b) * 0.5 + Vector3.UP * 0.030
			var seitlich := Vector3(s * 0.045, 0, -0.025)

			_dreieck(k, a, m + seitlich, b, GOLD)
			_dreieck(k, a, b, m - seitlich, MESSING)
			_stab(k, a, b, 0.006, KUPFER, 6)

	# Briefsiegel aus Messing und rot emailliertem Metall.
	var p := _oben(0, -13.27) + Vector3.UP * 0.030

	_rad(k, p, Vector3.UP, 0.205, 0.042, MESSING, 32)
	_rad(k, p + Vector3.UP * 0.025, Vector3.UP, 0.164, 0.018, ROT, 32)
	_ring(k, p + Vector3.UP * 0.037, Vector3.UP, 0.137, 0.009, GOLD)

	_text(k, p + Vector3.UP * 0.041,
		Vector3(-90, 0, 0), "V", 0.175, GOLD)

	# Zwei seitliche, emaillierte Namensschilder.
	for s: float in SEITEN:
		var z := -6.00
		var p0 := _punkt(s * 0.90, z, true)
		var n := _normal(s * 0.90, z, true)
		var x := Vector3.BACK * -s
		var y := n.cross(x).normalized()
		x = y.cross(n).normalized()

		k.push_x(Transform3D(Basis(x, y, n), p0 + n * 0.048))

		_mat(k, PETROL_TIEF)
		k.extrude(MeshKit.round_rect(2.68, 0.43, 0.16, 8), 0.046, 0.008)

		_rahmen(k, Vector3(0, 0, 0.026), 2.65, 0.405,
			0.15, 0.019, 0.012, GOLD)

		_text(k, Vector3(0, 0.025, 0.034),
			Vector3.ZERO, "MORGENPOST", 0.217, MILCH)

		_text(k, Vector3(0, -0.128, 0.034),
			Vector3.ZERO, "PELAGIEN - 2191", 0.045, HONIG)

		k.pop()


# ===========================================================================
# Flügeltriebwerke und federartige Enden
# ===========================================================================

static func _triebwerk(k: MeshKit, s: float) -> void:
	var x := s * 5.56
	var y := 1.43
	var p := Vector3(x, y, 10.90)

	# Ovale Düsentrichter mit sechs konzentrischen Übergängen.
	var profile: Array[Vector3] = [
		Vector3(1.09, 0.59, -1.25),
		Vector3(1.17, 0.61, -0.87),
		Vector3(1.12, 0.55, -0.42),
		Vector3(1.05, 0.49, 0.00),
		Vector3(0.94, 0.42, 0.21),
		Vector3(0.81, 0.34, 0.36),
	]

	for j: int in range(profile.size() - 1):
		var a := profile[j]
		var b := profile[j + 1]

		for i: int in 32:
			var t0 := TAU * float(i) / 32.0
			var t1 := TAU * float(i + 1) / 32.0

			var a0 := p + Vector3(cos(t0) * a.x, sin(t0) * a.y, a.z)
			var a1 := p + Vector3(cos(t1) * a.x, sin(t1) * a.y, a.z)
			var b0 := p + Vector3(cos(t0) * b.x, sin(t0) * b.y, b.z)
			var b1 := p + Vector3(cos(t1) * b.x, sin(t1) * b.y, b.z)

			var farbe := PETROL

			if j == 2:
				farbe = MESSING
			elif j == 3:
				farbe = EISEN
			elif j == 4:
				farbe = KUPFER if i % 4 == 0 else GRAPHIT

			_flaeche(k, a0, a1, b1, b0, farbe)

	_oval(k, p + Vector3.BACK * 0.36,
		Vector3.RIGHT, Vector3.UP, 0.81, 0.34, 0.027, CHROM, 40)

	_oval(k, p + Vector3.BACK * 0.31,
		Vector3.RIGHT, Vector3.UP, 0.72, 0.275, 0.023, LICHTKALT, 40)

	_ei(k, p + Vector3.BACK * 0.12,
		Vector3(0.79, 0.33, 0.15), TINTE, 32, 14)

	# Fächerförmige Steuerlamellen.
	for i: int in 13:
		var t := float(i) / 12.0
		var xx := lerpf(-0.685, 0.685, t)
		var h := 0.51 * sqrt(maxf(0.0, 1.0 - pow(xx / 0.79, 2.0)))

		_b(k, p + Vector3(xx, 0, 0.33),
			Vector3(0.020, h, 0.16), TITANFARBE(),
			0.003, Vector3(0, -13.0 + t * 26.0, 0))

	# Einlass auf der Oberseite.
	var weg_l := PackedVector3Array()
	var weg_r := PackedVector3Array()

	for i: int in 21:
		var t := float(i) / 20.0
		var z := 2.30 + t * 3.85
		var mx := s * _motorx(z)
		var w := 0.08 + 0.67 * sin(PI * t)

		weg_l.push_back(_oben(mx - w, z) + Vector3.UP * 0.045)
		weg_r.push_back(_oben(mx + w, z) + Vector3.UP * 0.045)

		if i > 0:
			_flaeche(k, weg_l[i - 1], weg_r[i - 1],
				weg_r[i], weg_l[i], NACHT)

			if i % 2 == 0:
				_stab(k, weg_l[i], weg_r[i], 0.025, STAHL)

	_rohr(k, weg_l, 0.025, MESSING)
	_rohr(k, weg_r, 0.025, MESSING)

	# Zu Wartungszwecken von Hand nummerierte Felder.
	for i: int in 5:
		var z := 6.45 + float(i) * 0.55
		var mx := s * _motorx(z)
		var a := _oben(mx - 0.56, z)
		var b := _oben(mx + 0.56, z)

		_stab(k, a + Vector3.UP * 0.022,
			b + Vector3.UP * 0.022, 0.013, CHROM, 6)


static func TITANFARBE() -> Color:
	return STAHL


static func _fluegelfinger(k: MeshKit, s: float) -> void:
	# Fünf unterschiedlich lange, nach hinten eingerollte Federn.
	for i: int in 5:
		var t := float(i) / 4.0
		var z := 6.40 + t * 2.90
		var u := s * (0.98 - 0.12 * t)
		var a := _punkt(u, z, true)
		var laenge := 1.54 - t * 0.50

		var weg := PackedVector3Array([
			a,
			a + Vector3(s * 0.075, 0.13, 0.28),
			a + Vector3(s * 0.12, 0.26, laenge * 0.67),
			a + Vector3(-s * 0.06, 0.19, laenge),
		])

		var punkte := MeshKit.smooth_points(weg, 5)
		var radien := PackedFloat32Array()

		for j: int in punkte.size():
			var f := float(j) / float(punkte.size() - 1)
			radien.push_back(lerpf(0.095, 0.014, f))

		_mat(k, MESSING if i == 0 else PETROL_HELL)
		k.tube(punkte, 0.05, 10, true, radien)

		_ei(k, punkte[-1], Vector3(0.035, 0.035, 0.064),
			LICHTROT if s < 0.0 else LICHTGRUEN, 12, 7)


# ===========================================================================
# Heck mit einer mechanischen, blütenartigen Sprunglinse
# ===========================================================================

static func _heck(k: MeshKit) -> void:
	var p := Vector3(0, 1.30, 14.42)

	_oval(k, p, Vector3.RIGHT, Vector3.UP,
		1.60, 0.63, 0.105, PETROL_TIEF, 48)

	_oval(k, p + Vector3.BACK * 0.085,
		Vector3.RIGHT, Vector3.UP,
		1.56, 0.59, 0.045, MESSING, 48)

	_oval(k, p + Vector3.BACK * 0.13,
		Vector3.RIGHT, Vector3.UP,
		1.37, 0.49, 0.019, LICHTKALT, 48)

	for i: int in 24:
		var a := TAU * float(i) / 24.0
		var b := TAU * float(i + 1) / 24.0

		var u := p + Vector3(cos(a) * 1.45, sin(a) * 0.55, 0.06)
		var v := p + Vector3(cos(b) * 1.45, sin(b) * 0.55, 0.06)
		var spitze := p + Vector3(
			cos(a + 0.32) * 0.54,
			sin(a + 0.32) * 0.22,
			0.36
		)

		_dreieck(k, u, v, spitze,
			BRONZE if i % 3 else MESSING)

		_stab(k, u, spitze, 0.010, GOLD, 6)

	_ei(k, p + Vector3.BACK * 0.30,
		Vector3(0.65, 0.25, 0.22), LICHTKALT, 32, 16)

	_oval(k, p + Vector3.BACK * 0.42,
		Vector3.RIGHT, Vector3.UP,
		0.56, 0.20, 0.018, CHROM, 32)

	# Kleine Messingglocke unter dem Heck.
	var glocke := Vector3(0, 0.73, 13.95)

	_mat(k, MESSING)
	k.push(glocke)
	k.lathe(PackedVector2Array([
		Vector2(0.17, -0.15),
		Vector2(0.15, -0.12),
		Vector2(0.105, -0.025),
		Vector2(0.08, 0.08),
		Vector2(0.045, 0.13),
		Vector2(0.0, 0.14),
	]), 28, 55.0)
	k.pop()

	_stab(k, glocke + Vector3.UP * 0.12,
		glocke + Vector3.UP * 0.36, 0.023, BRONZE)

	_ei(k, glocke + Vector3.DOWN * 0.135,
		Vector3(0.035, 0.049, 0.035), KUPFER, 12, 8)


# ===========================================================================
# Bullaugen, Fender und Postschalter
# ===========================================================================

static func _bullaugen(k: MeshKit, s: float) -> void:
	for i: int in 10:
		var z := -7.02 + float(i) * 1.39
		var u := s * (0.79 - 0.065 * sin(float(i) * 0.42))
		var p := _punkt(u, z, true)
		var n := _normal(u, z, true)

		var r := 0.165 if i % 3 else 0.215

		_rad(k, p + n * 0.020, n, r + 0.055, 0.060, PETROL_TIEF, 24)
		_ring(k, p + n * 0.056, n, r + 0.022, 0.026, MESSING)
		_rad(k, p + n * 0.053, n, r, 0.018,
			LICHT if i % 4 else GLASDUNKEL, 24)

		var basis := MeshKit.basis_y(n)

		for sx: float in SEITEN:
			var q := p + n * 0.067 + basis.x * sx * r * 0.42

			_stab(k, q - basis.z * r * 0.87,
				q + basis.z * r * 0.87, 0.009, BRONZE, 6)

		for j: int in 6:
			var a := TAU * float(j) / 6.0
			var q := p + n * 0.062
			q += (basis.x * cos(a) + basis.z * sin(a)) * (r + 0.034)

			_mat(k, GOLD)
			k.bolt(q, n, 0.009)


static func _fender(k: MeshKit, s: float) -> void:
	# Geflochtene Stoßfänger aus dunkelgrünem Tauwerk.
	for i: int in 3:
		var z := 0.85 + float(i) * 2.03
		var p := _punkt(s * 0.972, z, true)

		var weg := PackedVector3Array([
			p + Vector3(-s * 0.13, 0.02, -0.27),
			p + Vector3(s * 0.09, -0.08, -0.15),
			p + Vector3(s * 0.14, -0.27, 0.07),
			p + Vector3(-s * 0.08, -0.16, 0.28),
		])

		_rohr(k, weg, 0.056, GUMMI, 12, 5)

		for j: int in 3:
			var q := weg[1].lerp(weg[2], float(j + 1) / 4.0)
			_ring(k, q, weg[2] - weg[1], 0.057, 0.008,
				LEINEN if j != 1 else KUPFER, 14, 6)


static func _postschalter(k: MeshKit) -> void:
	var u := -0.685
	var z := 1.50
	var p := _punkt(u, z, true)
	var n := _normal(u, z, true)

	var x := Vector3.BACK
	var y := n.cross(x).normalized()
	x = y.cross(n).normalized()

	k.push_x(Transform3D(Basis(x, y, n), p + n * 0.075))

	_mat(k, PETROL)
	k.extrude(MeshKit.round_rect(1.85, 1.14, 0.27, 8), 0.13, 0.015)

	_rahmen(k, Vector3(0, 0, 0.078),
		1.82, 1.11, 0.26, 0.047, 0.035, MESSING)

	_b(k, Vector3(0, 0.055, 0.085),
		Vector3(1.31, 0.16, 0.035), NACHT, 0.012)

	_b(k, Vector3(0, 0.126, 0.116),
		Vector3(1.37, 0.038, 0.092), GOLD, 0.008)

	_text(k, Vector3(0, 0.313, 0.093),
		Vector3.ZERO, "POST", 0.19, MILCH)

	_text(k, Vector3(0, -0.20, 0.093),
		Vector3.ZERO, "BRIEFE / KARTEN", 0.057, HONIG)

	# Ein halb eingesteckter, versiegelter Umschlag.
	_b(k, Vector3(0.19, 0.005, 0.178),
		Vector3(0.39, 0.012, 0.23),
		PAPIER, 0.002, Vector3(8, -9, 0))

	_rad(k, Vector3(0.19, 0.026, 0.212),
		Vector3.UP, 0.031, 0.012, ROT, 16)

	for i: int in 3:
		var q := Vector3(-0.63 + float(i) * 0.20, -0.373, 0.088)

		_b(k, q, Vector3(0.145, 0.115, 0.009),
			APRIKOSE if i == 0 else ELFEN, 0.003)

		_text(k, q + Vector3.BACK * 0.006,
			Vector3.ZERO, str(7 + i), 0.073, PETROL_TIEF)

	k.pop()


# ===========================================================================
# Cockpit
# ===========================================================================

static func _cockpit(k: MeshKit) -> void:
	k.push(Vector3(0, 1.33, -9.05))

	# Eingelassener Holzfußboden.
	for i: int in 17:
		var x := -1.60 + float(i) * 0.20
		var l := 3.83 - absf(x) * 0.64

		_b(k, Vector3(x, 0.025, 0.0),
			Vector3(0.196, 0.05, l),
			EICHE if i % 3 else EICHE_HELL, 0.002)

	# Geschwungener Instrumententisch.
	for i: int in 18:
		var t0 := lerpf(-1.0, 1.0, float(i) / 18.0)
		var t1 := lerpf(-1.0, 1.0, float(i + 1) / 18.0)

		var a := Vector3(t0 * 1.61, 0.77, -1.10 + t0 * t0 * 0.39)
		var b := Vector3(t1 * 1.61, 0.77, -1.10 + t1 * t1 * 0.39)

		_brett(k, a, b, 0.13, 0.50, NUSS)

		_stab(k, a + Vector3(0, 0.065, 0.23),
			b + Vector3(0, 0.065, 0.23), 0.014, MESSING)

		if i % 4 == 0:
			_stab(k, a, Vector3(a.x, 0.04, a.z),
				0.043, STAHL, 10)

	for i: int in 5:
		var t := float(i - 2) / 2.0
		var x := t * 1.18
		var z := -1.08 + t * t * 0.28

		k.push(Vector3(x, 1.04, z), Vector3(-17, -t * 18.0, 0))

		_b(k, Vector3.ZERO, Vector3(0.51, 0.35, 0.082),
			PETROL_TIEF, 0.027)

		_b(k, Vector3(0, 0, 0.044), Vector3(0.46, 0.30, 0.012),
			TINTE, 0.005)

		_rahmen(k, Vector3(0, 0, 0.052),
			0.47, 0.31, 0.031, 0.009, 0.008, MESSING)

		if i == 2:
			_oval(k, Vector3(0, 0, 0.061),
				Vector3.RIGHT, Vector3.UP,
				0.11, 0.11, 0.004, LICHTKALT, 24)

			_stab(k, Vector3(-0.16, 0, 0.061),
				Vector3(0.16, 0, 0.061), 0.003, LICHTKALT, 6)

			_stab(k, Vector3(0, -0.13, 0.061),
				Vector3(0, 0.13, 0.061), 0.003, LICHTKALT, 6)

			_rad(k, Vector3(0.042, 0.02, 0.065),
				Vector3.BACK, 0.013, 0.007, LICHT, 10)
		else:
			var graph := PackedVector3Array()

			for j: int in 22:
				var f := float(j) / 21.0

				graph.push_back(Vector3(
					-0.19 + f * 0.38,
					0.038 * sin(f * 9.0 + float(i)) + 0.035,
					0.061
				))

			_rohr(k, graph, 0.004, LICHTKALT, 5)

			for j: int in 3:
				_b(k, Vector3(-0.075, -0.047 - float(j) * 0.025, 0.060),
					Vector3(0.22 - float(j) * 0.033, 0.006, 0.005),
					LICHT if j == 0 else LICHTGRUEN, 0.0)

		k.pop()

	# Mechanischer Kursgeber mit Speichenrad.
	_ring(k, Vector3(0, 0.91, -0.54),
		Vector3.BACK, 0.226, 0.021, NUSS, 32, 10)

	for i: int in 6:
		var a := TAU * float(i) / 6.0

		_stab(k, Vector3(0, 0.91, -0.54),
			Vector3(cos(a) * 0.22, 0.91 + sin(a) * 0.22, -0.54),
			0.012, MESSING)

	_rad(k, Vector3(0, 0.91, -0.67),
		Vector3.BACK, 0.048, 0.28, MESSING, 16)

	for s: float in SEITEN:
		_pilotensitz(k, Vector3(s * 0.69, 0.06, 0.46))

		for j: int in 5:
			var x := s * (0.55 + float(j) * 0.15)
			var z := -0.80 + 0.12 * absf(x)

			_rad(k, Vector3(x, 0.87, z), Vector3.UP,
				0.029, 0.052, GOLD, 10)

			_rad(k, Vector3(x, 0.90, z), Vector3.UP,
				0.017, 0.012, LICHT if j % 3 else LICHTGRUEN, 10)

	# Persönliche Gegenstände am Navigationsplatz.
	_tasse(k, Vector3(1.34, 0.845, -0.75), PORZELLAN)

	_b(k, Vector3(-1.24, 0.852, -0.69),
		Vector3(0.29, 0.025, 0.20), KIRSCH, 0.008,
		Vector3(0, -17, 0))

	k.pop()


static func _pilotensitz(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	_rad(k, Vector3(0, 0.045, 0), Vector3.UP,
		0.29, 0.09, STAHL, 24)

	_rad(k, Vector3(0, 0.21, 0), Vector3.UP,
		0.088, 0.31, CHROM, 16)

	_b(k, Vector3(0, 0.40, 0), Vector3(0.65, 0.16, 0.69),
		NUSS, 0.065)

	_b(k, Vector3(0, 0.49, -0.015), Vector3(0.62, 0.15, 0.62),
		SAMT_HELL, 0.070)

	_b(k, Vector3(0, 0.84, 0.275), Vector3(0.64, 0.84, 0.185),
		SAMT, 0.080, Vector3(10, 0, 0))

	_ei(k, Vector3(0, 1.27, 0.37),
		Vector3(0.265, 0.155, 0.12), SAMT_HELL, 18, 10)

	for s: float in SEITEN:
		_stab(k, Vector3(s * 0.31, 0.38, 0.10),
			Vector3(s * 0.34, 0.68, 0.09), 0.024, MESSING)

		_b(k, Vector3(s * 0.34, 0.69, 0.025),
			Vector3(0.088, 0.075, 0.48), NUSS, 0.030)

		var gurt := PackedVector3Array([
			Vector3(s * 0.20, 1.12, 0.16),
			Vector3(s * 0.16, 0.85, 0.10),
			Vector3(s * 0.10, 0.56, -0.08),
			Vector3(s * 0.055, 0.55, -0.24),
		])

		_rohr(k, gurt, 0.019, LEINEN, 6, 3)

	k.pop()


static func _cockpitbogen(a: float, h: float) -> Vector3:
	var f := cos(h)
	var x := 2.20 * cos(a) * f
	var z := -9.16 + 2.63 * sin(a) * f
	var basis := _oben(x, z)

	return Vector3(x, basis.y + sin(h) * 1.13 + 0.045, z)


static func _cockpitglas(k: MeshKit) -> void:
	for i: int in 16:
		var a := TAU * float(i) / 16.0
		var weg := PackedVector3Array()

		for j: int in 17:
			var h := PI * 0.5 * float(j) / 16.0
			weg.push_back(_cockpitbogen(a, h))

		_rohr(k, weg, 0.023 if i % 4 else 0.043,
			MESSING if i % 4 == 0 else STAHL, 8)

	for j: int in 4:
		var h := float(j) * 0.35
		var weg := PackedVector3Array()

		for i: int in 65:
			var a := TAU * float(i) / 64.0
			weg.push_back(_cockpitbogen(a, h))

		_rohr(k, weg, 0.036 if j == 0 else 0.009,
			MESSING if j == 0 else CHROM, 8)

	# Reflexe folgen der Krümmung der Haube.
	for i: int in 16:
		var a := TAU * float(i) / 16.0

		for j: int in 10:
			var h0 := float(j) * 0.137
			var h1 := h0 + 0.137
			var breite := 0.018 if i % 4 else 0.034

			_flaeche(
				k,
				_cockpitbogen(a, h0),
				_cockpitbogen(a + breite, h0),
				_cockpitbogen(a + breite, h1),
				_cockpitbogen(a, h1),
				REFLEX
			)

	_rad(k, _cockpitbogen(0, PI * 0.5),
		Vector3.UP, 0.135, 0.060, MESSING, 24)


# ===========================================================================
# Wintergarten über dem Salon
# ===========================================================================

static func _gartenpunkt(a: float, h: float) -> Vector3:
	var f := cos(h)
	var x := 3.22 * cos(a) * f
	var z := SALON_Z + 2.78 * sin(a) * f
	var y := SALON_Y + 2.86 + sin(h) * 1.11

	return Vector3(x, y, z)


static func _wintergarten(k: MeshKit) -> void:
	var mitte := Vector3(0, SALON_Y + 2.86, SALON_Z)

	# Durchgehender Sockelring der Glaskuppel.
	_oval(k, mitte, Vector3.RIGHT, Vector3.BACK,
		3.22, 2.78, 0.073, PETROL, 64)

	_oval(k, mitte + Vector3.UP * 0.046,
		Vector3.RIGHT, Vector3.BACK,
		3.22, 2.78, 0.026, GOLD, 64)

	_oval(k, mitte - Vector3.UP * 0.053,
		Vector3.RIGHT, Vector3.BACK,
		3.22, 2.78, 0.015, LICHT, 64)

	for i: int in 24:
		var a := TAU * float(i) / 24.0
		var weg := PackedVector3Array()

		for j: int in 17:
			var h := PI * 0.5 * float(j) / 16.0
			weg.push_back(_gartenpunkt(a, h))

		_rohr(k, weg, 0.029 if i % 3 == 0 else 0.012,
			MESSING if i % 3 == 0 else CHROM, 8)

		# Rahmen von der Außenhaut bis zum Kuppelrand.
		var oben := _gartenpunkt(a, 0.0)
		var unten := _oben(oben.x, oben.z)
		unten.y -= 0.07

		_stab(k, unten, oben, 0.039 if i % 3 == 0 else 0.015,
			PETROL if i % 3 == 0 else MESSING)

		# Glassäume an den Kuppelstreben.
		for j: int in 9:
			var h0 := float(j) * 0.15
			var h1 := h0 + 0.15
			var w := 0.018 if i % 3 else 0.029

			_flaeche(
				k,
				_gartenpunkt(a, h0),
				_gartenpunkt(a + w, h0),
				_gartenpunkt(a + w, h1),
				_gartenpunkt(a, h1),
				GLASHELL if j > 5 else GLAS
			)

	for h: float in [0.27, 0.61, 0.98, 1.31]:
		var weg := PackedVector3Array()

		for i: int in 65:
			weg.push_back(_gartenpunkt(TAU * float(i) / 64.0, h))

		_rohr(k, weg, 0.011, CHROM, 6)

	# Rosette mit zwölf Blütenblättern am Scheitel.
	var spitze := _gartenpunkt(0, PI * 0.5)

	_rad(k, spitze, Vector3.UP, 0.29, 0.075, MESSING, 32)
	_rad(k, spitze + Vector3.UP * 0.042,
		Vector3.UP, 0.19, 0.025, LICHT, 24)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		var d := Vector3(cos(a), 0, sin(a))

		_ei(k, spitze + d * 0.32 - Vector3.UP * 0.016,
			Vector3(0.17, 0.024, 0.059), GOLD,
			12, 6, Vector3(0, -rad_to_deg(a), 0))

	# Zwei kleine Bögen aus Leuchtgewebe.
	for s: float in SEITEN:
		var weg := PackedVector3Array()

		for i: int in 25:
			var t := float(i) / 24.0
			var a := PI * t

			weg.push_back(Vector3(
				s * (2.12 + 0.26 * sin(a)),
				4.05 + 0.54 * sin(a),
				SALON_Z - 1.55 + 3.10 * t
			))

		_rohr(k, weg, 0.017, LICHT, 8)


# ===========================================================================
# Sonnensegel
#
# Einseitiges, sichelförmiges Segel. Seine Vorderkante lehnt sich
# über die Steuerbordseite. Die hintere Ecke läuft in einen weit
# auskragenden, gebogenen Baum aus.
# ===========================================================================

static func _segelpunkt(u: float, v: float) -> Vector3:
	var fuss := Vector3(-1.02, 3.53, 2.15)
	var kopf := Vector3(1.82, 10.66, 6.88)
	var ende := Vector3(-7.53, 3.12, 10.09)

	var luv := fuss.lerp(kopf, v)
	luv.x += 0.64 * sin(v * PI)
	luv.z -= 0.69 * sin(v * PI)

	var lee := ende.lerp(kopf, v)
	lee.x -= 0.74 * sin(v * PI)
	lee.y += 0.56 * sin(v * PI)
	lee.z += 0.91 * sin(v * PI)

	var p := luv.lerp(lee, u)
	var bauch := sin(u * PI) * sin(v * PI * 0.92)

	p.z += 1.19 * bauch
	p.y += 0.17 * bauch

	# Kleine Falten entlang der gespannten Bahnen.
	p.z += 0.025 * sin(u * PI * 24.0) * sin(v * PI)
	p.x += 0.035 * sin(v * PI * 8.0) * sin(u * PI)

	return p


static func _segel(k: MeshKit) -> void:
	const BAHNEN := 12
	const HOEHE := 32

	var fuss := _segelpunkt(0.0, 0.0)
	var kopf := _segelpunkt(0.0, 1.0)
	var ende := _segelpunkt(1.0, 0.0)

	var sockel := _oben(fuss.x, fuss.z)

	_rad(k, sockel, Vector3.UP, 0.51, 0.19, PETROL_TIEF, 32)
	_rad(k, sockel + Vector3.UP * 0.105,
		Vector3.UP, 0.43, 0.09, MESSING, 32)

	_stab(k, sockel, fuss, 0.139, EISEN, 16)

	var mast := PackedVector3Array()
	var achter := PackedVector3Array()
	var baum := PackedVector3Array()

	for i: int in 49:
		var t := float(i) / 48.0
		mast.push_back(_segelpunkt(0, t))
		achter.push_back(_segelpunkt(1, t))
		baum.push_back(_segelpunkt(t, 0))

	_rohr(k, mast, 0.074, BRONZE, 12)
	_rohr(k, achter, 0.026, SEGEL_NAHT, 8)
	_rohr(k, baum, 0.065, MESSING, 12)

	# Einzeln schimmernde Bahnen.
	for i: int in BAHNEN:
		var u0 := float(i) / float(BAHNEN)
		var u1 := float(i + 1) / float(BAHNEN)

		var farben: Array[Color] = [
			SEGEL_A, SEGEL_B, SEGEL_A, SEGEL_C,
			SEGEL_B, SEGEL_D, SEGEL_A, SEGEL_B,
			SEGEL_C, SEGEL_A, SEGEL_B, SEGEL_A,
		]

		for j: int in HOEHE:
			var v0 := float(j) / float(HOEHE)
			var v1 := float(j + 1) / float(HOEHE)

			var farbe := farben[i]

			if j % 9 == 0:
				farbe = SEGEL_C
			if i == 7 and j >= 11 and j <= 15:
				farbe = ELFEN
			if i == 8 and j >= 11 and j <= 13:
				farbe = ELFEN

			_flaeche(
				k,
				_segelpunkt(u0, v0),
				_segelpunkt(u1, v0),
				_segelpunkt(u1, v1),
				_segelpunkt(u0, v1),
				farbe
			)

		var naht := PackedVector3Array()

		for j: int in range(HOEHE + 1):
			naht.push_back(_segelpunkt(u0, float(j) / float(HOEHE)))

		_rohr(k, naht, 0.009, SEGEL_NAHT, 6)

	# Feine Leiterbahnen in der Solarfolie.
	for i: int in 35:
		var u := float(i + 1) / 36.0
		var leiter := PackedVector3Array()

		for j: int in 25:
			var v := 0.025 + float(j) * 0.038
			leiter.push_back(_segelpunkt(u, v) + Vector3.BACK * 0.006)

		_rohr(k, leiter, 0.0035, GOLD, 5)

	for j: int in 9:
		var v := 0.085 + float(j) * 0.105
		var quer := PackedVector3Array()

		for i: int in 37:
			quer.push_back(_segelpunkt(float(i) / 36.0, v))

		_rohr(k, quer, 0.006, KUPFER, 6)

	# Reparatur mit groben Kreuzstichen.
	for i: int in 14:
		var t := float(i) / 14.0
		var v := lerpf(11.0 / 32.0, 16.0 / 32.0, t)
		var u := 7.0 / 12.0

		var a := _segelpunkt(u - 0.009, v)
		var b := _segelpunkt(u + 0.009, v + 0.007)

		_stab(k, a + Vector3.BACK * 0.012,
			b + Vector3.BACK * 0.012, 0.007, NUSS, 6)

	# Holz- und Messingblöcke der Takelage.
	for i: int in 8:
		var t := 0.08 + float(i) * 0.115
		var p := _segelpunkt(t, 0.0)

		_ring(k, p, Vector3.BACK, 0.093, 0.015, GOLD, 16, 6)

		_stab(k, p, p + Vector3.DOWN * 0.15, 0.010, LEINEN)
		_ei(k, p + Vector3.DOWN * 0.16,
			Vector3(0.045, 0.065, 0.037), NUSS, 10, 6)

	# Abspannseile zu drei unabhängigen Anschlagpunkten.
	var anker: Array[Vector3] = [
		_oben(3.50, 2.10),
		_oben(4.05, 9.35),
		_oben(-2.20, 11.20),
	]

	for i: int in anker.size():
		var a := anker[i]
		var b := kopf if i != 2 else ende
		var m := a.lerp(b, 0.50) + Vector3(0, -0.095, 0.08)

		_rohr(k, PackedVector3Array([a, m, b]),
			0.012, LEINEN, 6, 5)

		_rad(k, a, Vector3.UP, 0.095, 0.095, MESSING, 16)
		_ring(k, a + Vector3.UP * 0.080,
			Vector3.BACK, 0.072, 0.016, BRONZE, 16, 6)

		var u := a.lerp(b, 0.06)
		var v := a.lerp(b, 0.105)
		_stab(k, u, v, 0.024, CHROM, 10)

	# Kleine Leuchtboje an der Mastspitze.
	_ei(k, kopf, Vector3(0.10, 0.14, 0.10), LICHT, 16, 10)
	_ring(k, kopf, Vector3.UP, 0.115, 0.012, GOLD, 20, 6)

	# Abgespannter Ausleger der Segelwinde.
	var winde := _oben(-4.65, 6.32)

	_rad(k, winde, Vector3.UP, 0.29, 0.21, PETROL, 24)
	_rad(k, winde + Vector3.UP * 0.19,
		Vector3.UP, 0.20, 0.22, MESSING, 20)

	for j: int in 6:
		_ring(k, winde + Vector3.UP * (0.10 + float(j) * 0.029),
			Vector3.UP, 0.204, 0.013, LEINEN, 20, 6)

	_stab(k, winde + Vector3.UP * 0.20,
		ende, 0.014, LEINEN)


# ===========================================================================
# Bauch und Antennen
# ===========================================================================

static func _bauch(k: MeshKit) -> void:
	for s: float in SEITEN:
		var weg := PackedVector3Array()

		for i: int in 65:
			var z := lerpf(-10.4, 11.7, float(i) / 64.0)
			var x := s * minf(1.90, _breite(z) * 0.60)
			weg.push_back(_unten(x, z))

		_rohr(k, weg, 0.049, BRONZE, 10)

		# Eingezogene Landeschuhe in der Bauchverkleidung.
		for z: float in [-6.25, 6.80]:
			var p := _unten(s * 1.84, z)
			var n := _normal(s * 1.84 / _breite(z), z, false)

			_ei(k, p, Vector3(0.36, 0.095, 0.92),
				PETROL_TIEF, 20, 10)

			_ei(k, p + n * 0.045, Vector3(0.31, 0.075, 0.78),
				GRUENSPAN, 20, 10)

			for j: int in 5:
				var q := p + Vector3(0, -0.105, -0.48 + float(j) * 0.24)
				_stab(k, q - Vector3.RIGHT * 0.22,
					q + Vector3.RIGHT * 0.22, 0.012, GUMMI, 6)

	# Unterseitige Wartungsluke.
	var p := _unten(0, 3.80)

	_rad(k, p, Vector3.UP, 0.77, 0.045, PETROL_TIEF, 32)
	_rad(k, p + Vector3.DOWN * 0.023,
		Vector3.UP, 0.66, 0.035, PETROL_HELL, 32)

	_ring(k, p + Vector3.DOWN * 0.039,
		Vector3.UP, 0.685, 0.030, MESSING, 40, 8)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		var q := p + Vector3(cos(a) * 0.59, -0.046, sin(a) * 0.59)
		_mat(k, CHROM)
		k.bolt(q, Vector3.DOWN, 0.018)


static func _antennen(k: MeshKit) -> void:
	# Kleine Empfangsschüssel, leicht zum Segel geneigt.
	var p := _oben(2.58, 5.42)
	var m := p + Vector3(0.06, 0.56, 0.13)

	_stab(k, p, m, 0.055, MESSING, 12)
	_rad(k, p, Vector3.UP, 0.17, 0.105, PETROL, 20)

	k.push(m, Vector3(-31, 0, -17))

	_mat(k, PORZELLAN)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.075),
		Vector2(0.10, -0.070),
		Vector2(0.20, -0.054),
		Vector2(0.30, -0.020),
		Vector2(0.40, 0.025),
		Vector2(0.50, 0.083),
		Vector2(0.57, 0.140),
	]), 36, 70.0)

	_ring(k, Vector3(0, 0.14, 0), Vector3.UP,
		0.57, 0.016, MESSING, 36, 8)

	for i: int in 3:
		var a := TAU * float(i) / 3.0
		_stab(k, Vector3(cos(a) * 0.55, 0.12, sin(a) * 0.55),
			Vector3(0, 0.40, 0), 0.012, CHROM, 6)

	_ei(k, Vector3(0, 0.40, 0),
		Vector3(0.065, 0.095, 0.065), PETROL, 14, 8)

	k.pop()

	# Paar alter, ungleich langer Funkfühler.
	for s: float in SEITEN:
		var a := _oben(s * 1.61, 9.90)
		var b := a + Vector3(s * 0.27, 0.70 + s * 0.11, 0.68)

		_rad(k, a, Vector3.UP, 0.105, 0.12, MESSING, 16)
		_stab(k, a, b, 0.018, CHROM)
		_ei(k, b, Vector3.ONE * 0.043, LICHT, 10, 6)


# ===========================================================================
# SALON
#
# Offene Schnittansicht mit einer Fensterwand hinten, einer
# Bibliothekswand links und einer niedrigen Brüstung rechts.
# Ein Teetisch bildet die Mitte. Das große Fenster bleibt frei.
# ===========================================================================

static func _salon(k: MeshKit, schnitt: bool) -> void:
	_salonboden(k)

	if schnitt:
		_fensterwand(k)
		_bibliothekswand(k)
	else:
		_innenbruestung(k)

	_teppich(k)
	_sofa(k)
	_teetisch(k)
	_lesesessel(k)
	_teewagen(k)

	_stehlampe(k, Vector3(-2.41, 0.095, 1.71), 1.91)
	_stehlampe(k, Vector3(2.43, 0.095, 1.72), 1.65)

	_pflanze(k, Vector3(-2.39, 0.092, -1.55), 1.48, 1)
	_pflanze(k, Vector3(2.36, 0.092, 1.04), 1.86, 2)
	_pflanze(k, Vector3(-2.33, 0.092, 1.05), 1.15, 3)

	_briefkorb(k, Vector3(1.42, 0.095, 1.83))

	if schnitt:
		_deckenkranz(k)
		_salonschild(k)
	else:
		_haengelampe(k, Vector3(0, 3.42, -0.11), 0.93)


static func _salonboden(k: MeshKit) -> void:
	_b(k, Vector3(0, 0.025, 0),
		Vector3(6.00, 0.050, 5.00), PETROL_TIEF, 0.012)

	# Versetzte Dielen mit schmalen Fugen.
	for i: int in 30:
		var x := -2.90 + float(i) * 0.20
		var start := -2.47
		var versatz := float(i % 3) * 0.53
		var ende := -2.47 + 1.56 - versatz

		var n := 0

		while start < 2.46:
			ende = minf(ende, 2.47)

			if ende - start > 0.025:
				var c := EICHE

				if (i * 7 + n * 3) % 5 == 0:
					c = EICHE_HELL
				elif (i + n * 2) % 7 == 0:
					c = EICHE_DUNKEL

				_b(k, Vector3(x, 0.069, (start + ende) * 0.5),
					Vector3(0.196, 0.038, ende - start - 0.005),
					c, 0.002)

				# Zwei feine Adern im Holz.
				for j: int in 2:
					var xx := x - 0.050 + float(j) * 0.093
					var z0 := start + 0.031
					var z1 := ende - 0.031

					if z1 > z0:
						var weg := PackedVector3Array()

						for m: int in 5:
							var t := float(m) / 4.0
							weg.push_back(Vector3(
								xx + sin(float(i + m + n)) * 0.006,
								0.0884,
								lerpf(z0, z1, t)
							))

						_rohr(k, weg, 0.0009, EICHE_DUNKEL, 4)

			start = ende
			ende = start + 1.56
			n += 1

	for s: float in SEITEN:
		_b(k, Vector3(s * 2.954, 0.077, 0),
			Vector3(0.078, 0.040, 4.97), NUSS, 0.006)

		_b(k, Vector3(0, 0.077, s * 2.46),
			Vector3(5.95, 0.040, 0.071), NUSS, 0.006)

		_b(k, Vector3(s * 2.907, 0.092, 0),
			Vector3(0.012, 0.010, 4.92), MESSING, 0.002)


static func _fensterwand(k: MeshKit) -> void:
	# Der obere Bogen und die Brüstung halten die Panoramaöffnung.
	_b(k, Vector3(0, 0.345, 2.415),
		Vector3(6.0, 0.53, 0.17), PETROL, 0.025)

	_b(k, Vector3(0, 0.625, 2.375),
		Vector3(5.96, 0.080, 0.235), NUSS, 0.023)

	_b(k, Vector3(0, 2.855, 2.416),
		Vector3(6.00, 0.29, 0.16), PORZELLAN, 0.028)

	for s: float in SEITEN:
		_b(k, Vector3(s * 2.86, 1.63, 2.414),
			Vector3(0.28, 2.74, 0.17), PORZELLAN, 0.035)

	_rahmen(k, Vector3(0, 1.68, 2.384),
		5.68, 2.29, 0.41, 0.090, 0.115, PETROL_TIEF)

	_rahmen(k, Vector3(0, 1.68, 2.319),
		5.56, 2.17, 0.35, 0.025, 0.023, MESSING)

	for i: int in 8:
		var x := -2.45 + float(i) * 0.70

		_stab(k, Vector3(x, 0.64, 2.375),
			Vector3(x, 2.71, 2.375),
			0.021 if i % 2 else 0.012, STAHL)

	# Schmale, eingefärbte Glassäume.
	for s: float in SEITEN:
		_b(k, Vector3(s * 2.62, 1.67, 2.391),
			Vector3(0.145, 1.82, 0.004), GLASDUNKEL, 0.0)

	for i: int in 8:
		var x := -2.45 + float(i) * 0.70

		_flaeche(
			k,
			Vector3(x, 0.70, 2.390),
			Vector3(x + 0.019, 0.70, 2.390),
			Vector3(x + 0.052, 2.65, 2.390),
			Vector3(x + 0.015, 2.65, 2.390),
			REFLEX
		)

	# Leuchtgewebe im oberen Fensterbogen.
	_b(k, Vector3(0, 2.740, 2.315),
		Vector3(5.12, 0.018, 0.036), LICHT, 0.004)

	# Vergoldete kleine Sternkarte auf der Brüstung.
	for i: int in 22:
		var x := -2.57 + float(i) * 0.245
		var y := 0.345 + 0.087 * sin(float(i) * 1.33)

		_rad(k, Vector3(x, y, 2.325),
			Vector3.FORWARD, 0.013 if i % 5 else 0.023,
			0.016, GOLD, 10)

		if i > 0:
			var xp := x - 0.245
			var yp := 0.345 + 0.087 * sin(float(i - 1) * 1.33)

			_stab(k, Vector3(xp, yp, 2.321),
				Vector3(x, y, 2.321), 0.003, BRONZE, 5)


static func _bibliothekswand(k: MeshKit) -> void:
	_b(k, Vector3(-2.955, 1.50, 0),
		Vector3(0.090, 3.00, 5.00), ELFEN, 0.012)

	for i: int in 10:
		var z := -2.235 + float(i) * 0.495

		_b(k, Vector3(-2.902, 1.52, z),
			Vector3(0.023, 2.85, 0.483),
			PORZELLAN if i % 3 else ELFEN, 0.007)

	for y: float in [0.15, 0.76, 2.76]:
		_b(k, Vector3(-2.864, y, 0),
			Vector3(0.081, 0.073, 4.98), NUSS, 0.009)

	_b(k, Vector3(-2.846, 2.678, 0),
		Vector3(0.032, 0.018, 4.90), LICHT, 0.003)

	# Zwei Bücherregale mit unterschiedlich hohen Buchrücken.
	for fach: int in 2:
		var z0 := -1.75 + float(fach) * 2.00

		for y: float in [0.96, 1.38, 1.80, 2.22]:
			_b(k, Vector3(-2.696, y, z0 + 0.68),
				Vector3(0.42, 0.045, 1.43), EICHE_DUNKEL, 0.007)

			_b(k, Vector3(-2.487, y - 0.012, z0 + 0.68),
				Vector3(0.022, 0.046, 1.44), MESSING, 0.004)

		for z: float in [z0 - 0.02, z0 + 1.38]:
			_b(k, Vector3(-2.70, 1.59, z),
				Vector3(0.39, 1.31, 0.041), NUSS, 0.006)

		for reihe: int in 3:
			var y := 0.985 + float(reihe) * 0.42
			var farben: Array[Color] = [
				PETROL, ZIMT, NUSS, LEINEN,
				SEE, ROT, STOFF_BLAU, EICHE,
			]

			for j: int in 17:
				if fach == 1 and reihe == 1 and j >= 10:
					continue

				var z := z0 + 0.055 + float(j) * 0.077
				var h := 0.21 + 0.025 * float((j * 3 + reihe * 2) % 6)
				var c := farben[(j + reihe * 3 + fach * 5) % farben.size()]

				_b(k, Vector3(-2.638, y + h * 0.5, z),
					Vector3(0.245, h, 0.068), c, 0.006)

				_b(k, Vector3(-2.512, y + h * 0.72, z),
					Vector3(0.009, 0.020, 0.052), GOLD, 0.001)

				if j % 3 == 0:
					_b(k, Vector3(-2.512, y + h * 0.27, z),
						Vector3(0.009, 0.009, 0.052), PAPIER, 0.001)

			# Messingstange gegen herausdriftende Bücher.
			_stab(k, Vector3(-2.472, y + 0.10, z0),
				Vector3(-2.472, y + 0.10, z0 + 1.38),
				0.009, MESSING)

	# Kleines Modell eines alten Segelbootes im freien Fach.
	var p := Vector3(-2.65, 1.49, 1.30)

	_ei(k, p, Vector3(0.090, 0.05, 0.22), KIRSCH, 16, 8)
	_stab(k, p, p + Vector3.UP * 0.25, 0.006, MESSING, 6)

	_dreieck(k,
		p + Vector3(0, 0.055, -0.15),
		p + Vector3(0, 0.235, 0),
		p + Vector3(0, 0.055, 0),
		LEINEN)


static func _innenbruestung(k: MeshKit) -> void:
	# Niedrige Brüstungen lassen die Sicht durch die Kuppel frei.
	for s: float in SEITEN:
		_b(k, Vector3(s * 2.91, 0.38, 0),
			Vector3(0.14, 0.60, 4.87), PETROL, 0.028)

		_b(k, Vector3(s * 2.91, 0.705, 0),
			Vector3(0.19, 0.070, 4.90), EICHE_DUNKEL, 0.020)

		_stab(k, Vector3(s * 2.81, 0.625, -2.35),
			Vector3(s * 2.81, 0.625, 2.35), 0.012, LICHT)

	for z: float in [-2.42, 2.42]:
		_b(k, Vector3(0, 0.33, z),
			Vector3(5.80, 0.48, 0.12), PETROL, 0.025)

		_b(k, Vector3(0, 0.585, z),
			Vector3(5.85, 0.065, 0.18), NUSS, 0.017)


static func _deckenkranz(k: MeshKit) -> void:
	# Zwei schmale Deckenbögen deuten den fehlenden Raumabschluss an.
	for z: float in [-1.73, 1.73]:
		var weg := PackedVector3Array()

		for i: int in 33:
			var t := float(i) / 32.0
			var x := -2.925 + t * 5.85
			var y := 2.75 + sin(PI * t) * 0.19

			weg.push_back(Vector3(x, y, z))

		_rohr(k, weg, 0.043, NUSS, 10)

		var lux := PackedVector3Array()

		for p: Vector3 in weg:
			lux.push_back(p + Vector3.DOWN * 0.032)

		_rohr(k, lux, 0.010, LICHT, 6)

		_stab(k, Vector3(2.925, 0.08, z),
			Vector3(2.925, 2.75, z), 0.032, MESSING, 10)

	_stab(k, Vector3(0, 2.94, -1.73),
		Vector3(0, 2.94, 1.73), 0.024, MESSING)

	_haengelampe(k, Vector3(0, 2.94, -0.11), 0.63)


static func _salonschild(k: MeshKit) -> void:
	_b(k, Vector3(-2.864, 2.487, -0.18),
		Vector3(0.036, 0.25, 1.72), PETROL_TIEF, 0.012)

	_text(k, Vector3(-2.843, 2.495, -0.18),
		Vector3(0, 90, 0), "MORGENPOST", 0.142, GOLD)

	_text(k, Vector3(-2.843, 2.398, -0.18),
		Vector3(0, 90, 0), "TEE UND BRIEFE", 0.036, ELFEN)


# ===========================================================================
# Handgewebter Teppich mit Kompassrose
# ===========================================================================

static func _teppich(k: MeshKit) -> void:
	var p := Vector3(0, 0.101, -0.16)

	_rad(k, p, Vector3.UP, 1.53, 0.022, TEPPICH, 64, 0.004)

	for i: int in 5:
		var r := 1.19 + float(i) * 0.070

		_ring(k, p + Vector3.UP * 0.011,
			Vector3.UP, r, 0.008,
			WOLLE if i % 2 else SAFRAN, 64, 6)

	for i: int in 24:
		var a := TAU * float(i) / 24.0
		var b := TAU * float(i + 1) / 24.0

		var d0 := Vector3(cos(a), 0, sin(a))
		var d1 := Vector3(cos(b), 0, sin(b))
		var dm := Vector3(cos((a + b) * 0.5), 0, sin((a + b) * 0.5))
		var haut := p + Vector3.UP * 0.012

		_dreieck(k, haut + d0 * 1.15,
			haut + d1 * 1.15, haut + dm * 1.31,
			LEINEN if i % 2 else PETROL)

	for i: int in 16:
		var a := TAU * float(i) / 16.0
		var d := Vector3(cos(a), 0, sin(a))
		var q := Vector3(-sin(a), 0, cos(a))
		var m := p + Vector3.UP * 0.013
		var lang := 1.07 if i % 2 == 0 else 0.70

		_dreieck(k, m, m + d * lang,
			m + d * 0.34 + q * 0.088, HONIG)

		_dreieck(k, m, m + d * lang,
			m + d * 0.34 - q * 0.088, PETROL_TIEF)

	# Kurze Fransen aus einzelnen Wollfäden.
	for i: int in 120:
		var a := TAU * float(i) / 120.0
		var d := Vector3(cos(a), 0, sin(a))
		var m := p + d * 1.51
		var ende := p + d * (1.56 + float(i % 4) * 0.008)

		_stab(k, m, ende, 0.0035, WOLLE, 5)


# ===========================================================================
# Gebogenes Sofa
# ===========================================================================

static func _sofapunkt(a: float, r: float, y: float) -> Vector3:
	return Vector3(sin(a) * r, y, cos(a) * r - 0.26)


static func _sofa(k: MeshKit) -> void:
	# Die Sitzbank folgt einem Kreisbogen von 116 Grad.
	const WINKEL := 1.012

	for i: int in 24:
		var a := lerpf(-WINKEL, WINKEL, float(i) / 24.0)
		var b := lerpf(-WINKEL, WINKEL, float(i + 1) / 24.0)

		_brett(k, _sofapunkt(a, 1.68, 0.285),
			_sofapunkt(b, 1.68, 0.285), 0.22, 0.69, NUSS)

		_brett(k, _sofapunkt(a, 2.00, 0.635),
			_sofapunkt(b, 2.00, 0.635), 0.66, 0.115, EICHE_DUNKEL)

		if i % 4 == 0:
			var p := _sofapunkt(a, 1.73, 0.18)
			_rad(k, p, Vector3.UP, 0.049, 0.175, MESSING, 12)

	var leiste := PackedVector3Array()
	var saum := PackedVector3Array()

	for i: int in 49:
		var a := lerpf(-WINKEL, WINKEL, float(i) / 48.0)
		leiste.push_back(_sofapunkt(a, 1.327, 0.337))
		saum.push_back(_sofapunkt(a, 2.015, 0.965))

	_rohr(k, leiste, 0.014, GOLD, 8)
	_rohr(k, saum, 0.020, MESSING, 8)

	for i: int in 7:
		var a := lerpf(-0.89, 0.89, float(i) / 6.0)
		var p := _sofapunkt(a, 1.665, 0.461)

		k.push(p, Vector3(0, rad_to_deg(a), 0))

		_b(k, Vector3.ZERO, Vector3(0.516, 0.183, 0.714),
			SAMT if i % 3 else SAMT_HELL, 0.076)

		_b(k, Vector3(0, 0.29, 0.301),
			Vector3(0.561, 0.604, 0.202),
			SAMT_HELL if i % 2 else SAMT, 0.093,
			Vector3(8, 0, 0))

		# Eingezogene Polsterknöpfe.
		for sx: float in SEITEN:
			_ei(k, Vector3(sx * 0.122, 0.30, 0.196),
				Vector3(0.019, 0.019, 0.010), PETROL_TIEF, 10, 6)

		var paspel := PackedVector3Array([
			Vector3(-0.23, 0.052, 0.26),
			Vector3(-0.25, 0.052, -0.27),
			Vector3(-0.19, 0.052, -0.34),
			Vector3(0.19, 0.052, -0.34),
			Vector3(0.25, 0.052, -0.27),
			Vector3(0.23, 0.052, 0.26),
		])

		_rohr(k, paspel, 0.006, LEINEN, 6, 3)
		k.pop()

	# Lose Kissen mit Nähten und unterschiedlichen Stoffen.
	for i: int in 4:
		var a := [-0.81, -0.38, 0.37, 0.83]
		var winkel := float(a[i])
		var p := _sofapunkt(winkel, 1.665, 0.754)
		var farben: Array[Color] = [ZIMT, LEINEN, SAFRAN, STOFF_BLAU]

		k.push(p, Vector3(
			-12.0, rad_to_deg(winkel), -9.0 + float(i) * 6.0
		))

		_b(k, Vector3.ZERO, Vector3(0.407, 0.395, 0.166),
			farben[i], 0.078)

		_rahmen(k, Vector3(0, 0, -0.077),
			0.339, 0.331, 0.069, 0.009, 0.007, WOLLE)

		k.pop()

	# Eine über die Armlehne gefaltete Decke.
	for i: int in 9:
		var a := -0.95 + float(i) * 0.022
		var farbe := WOLLE if i % 3 else ZIMT

		var weg := PackedVector3Array([
			_sofapunkt(a, 1.93, 0.85),
			_sofapunkt(a, 1.81, 0.63),
			_sofapunkt(a, 1.54, 0.57),
			_sofapunkt(a, 1.32, 0.47),
			_sofapunkt(a, 1.29, 0.22),
		])

		_rohr(k, weg, 0.023, farbe, 8, 4)


# ===========================================================================
# Teetisch, Geschirr und persönliche Gegenstände
# ===========================================================================

static func _teetisch(k: MeshKit) -> void:
	var p := Vector3(0, 0.114, -0.15)

	k.push(p)

	_rad(k, Vector3(0, 0.039, 0),
		Vector3.UP, 0.315, 0.078, MESSING, 32, 0.014)

	_mat(k, NUSS)
	k.lathe(PackedVector2Array([
		Vector2(0.24, 0.065),
		Vector2(0.21, 0.088),
		Vector2(0.14, 0.125),
		Vector2(0.085, 0.21),
		Vector2(0.073, 0.35),
		Vector2(0.115, 0.43),
		Vector2(0.235, 0.49),
	]), 32, 62.0)

	_ring(k, Vector3(0, 0.18, 0),
		Vector3.UP, 0.105, 0.012, GOLD)

	_rad(k, Vector3(0, 0.505, 0),
		Vector3.UP, 0.715, 0.064, EICHE_DUNKEL, 48, 0.018)

	_rad(k, Vector3(0, 0.542, 0),
		Vector3.UP, 0.675, 0.015, EICHE_HELL, 48, 0.004)

	_ring(k, Vector3(0, 0.546, 0),
		Vector3.UP, 0.676, 0.011, MESSING, 48)

	# Intarsien aus dunklen und hellen Holzsegmenten.
	for i: int in 16:
		var a := TAU * float(i) / 16.0
		var b := TAU * float(i + 1) / 16.0
		var m := Vector3(0, 0.5505, 0)

		_dreieck(k, m,
			m + Vector3(cos(a), 0, sin(a)) * 0.58,
			m + Vector3(cos(b), 0, sin(b)) * 0.58,
			EICHE if i % 2 else EICHE_HELL)

	# Teekanne.
	var q := Vector3(-0.19, 0.555, 0.10)

	_ei(k, q + Vector3.UP * 0.115,
		Vector3(0.145, 0.121, 0.128), PORZELLAN, 24, 14)

	_rad(k, q + Vector3.UP * 0.218,
		Vector3.UP, 0.085, 0.024, PETROL, 20)

	_ei(k, q + Vector3.UP * 0.244,
		Vector3(0.028, 0.024, 0.028), GOLD, 12, 7)

	_rohr(k, PackedVector3Array([
		q + Vector3(-0.10, 0.155, 0),
		q + Vector3(-0.20, 0.17, 0),
		q + Vector3(-0.215, 0.08, 0),
		q + Vector3(-0.10, 0.055, 0),
	]), 0.015, MESSING, 8, 5)

	_rohr(k, PackedVector3Array([
		q + Vector3(0.09, 0.085, 0),
		q + Vector3(0.17, 0.12, 0),
		q + Vector3(0.21, 0.20, 0),
		q + Vector3(0.25, 0.205, 0),
	]), 0.022, PORZELLAN, 10, 4)

	_tasse(k, Vector3(0.265, 0.556, 0.19), PETROL)
	_tasse(k, Vector3(-0.21, 0.556, -0.29), ELFEN)

	# Drei Kekse.
	_rad(k, Vector3(0.245, 0.562, -0.24),
		Vector3.UP, 0.138, 0.017, MILCH, 24)

	for i: int in 3:
		var a := TAU * float(i) / 3.0
		var m := Vector3(0.245 + 0.058 * cos(a), 0.581, -0.24 + 0.058 * sin(a))

		_rad(k, m, Vector3.UP, 0.044, 0.021, HONIG, 12, 0.004)

		for j: int in 3:
			var t := TAU * float(j) / 3.0
			_rad(k, m + Vector3(0.022 * cos(t), 0.011, 0.022 * sin(t)),
				Vector3.UP, 0.005, 0.004, NUSS, 6)

	# Zwei Briefe mit einer roten Marke.
	_b(k, Vector3(0.026, 0.558, -0.405),
		Vector3(0.235, 0.006, 0.132), PAPIER, 0.001,
		Vector3(0, 14, 0))

	_b(k, Vector3(0.042, 0.566, -0.391),
		Vector3(0.225, 0.006, 0.128), MILCH, 0.001,
		Vector3(0, -7, 0))

	_b(k, Vector3(0.121, 0.571, -0.420),
		Vector3(0.036, 0.003, 0.031), ROT, 0.0)

	k.pop()


static func _tasse(k: MeshKit, p: Vector3, farbe: Color) -> void:
	k.push(p)

	_rad(k, Vector3(0, 0.008, 0),
		Vector3.UP, 0.093, 0.016, PORZELLAN, 24, 0.004)

	_mat(k, farbe)
	k.lathe(PackedVector2Array([
		Vector2(0.0, 0.015),
		Vector2(0.038, 0.015),
		Vector2(0.051, 0.028),
		Vector2(0.058, 0.071),
		Vector2(0.061, 0.111),
		Vector2(0.055, 0.111),
		Vector2(0.051, 0.073),
		Vector2(0.044, 0.031),
		Vector2(0.0, 0.025),
	]), 20, 45.0)

	_rad(k, Vector3(0, 0.090, 0),
		Vector3.UP, 0.053, 0.003, NUSS, 20, 0.0)

	_ring(k, Vector3(0, 0.111, 0),
		Vector3.UP, 0.058, 0.003, GOLD, 24, 6)

	_oval(k, Vector3(0.063, 0.067, 0),
		Vector3.RIGHT, Vector3.UP,
		0.034, 0.035, 0.006, farbe, 16)

	k.pop()


static func _lesesessel(k: MeshKit) -> void:
	k.push(Vector3(1.89, 0.10, -0.79), Vector3(0, 53, 0))

	_rad(k, Vector3(0, 0.06, 0),
		Vector3.UP, 0.36, 0.09, NUSS, 28, 0.012)

	_rad(k, Vector3(0, 0.19, 0),
		Vector3.UP, 0.085, 0.22, MESSING, 16)

	_b(k, Vector3(0, 0.36, 0),
		Vector3(0.79, 0.22, 0.74), ZIMT, 0.106)

	_b(k, Vector3(0, 0.685, 0.29),
		Vector3(0.79, 0.75, 0.23), ZIMT, 0.105,
		Vector3(14, 0, 0))

	for s: float in SEITEN:
		var weg := PackedVector3Array([
			Vector3(s * 0.37, 0.32, -0.24),
			Vector3(s * 0.41, 0.57, -0.27),
			Vector3(s * 0.40, 0.62, 0.18),
			Vector3(s * 0.35, 0.71, 0.33),
		])

		_rohr(k, weg, 0.045, NUSS, 10, 4)

	_b(k, Vector3(0, 0.625, 0.080),
		Vector3(0.47, 0.35, 0.16), WOLLE, 0.076,
		Vector3(-11, 0, 8))

	# Aufgeschlagenes Buch.
	for s: float in SEITEN:
		_b(k, Vector3(s * 0.091, 0.505, -0.15),
			Vector3(0.185, 0.026, 0.25), KIRSCH, 0.003,
			Vector3(0, 0, s * 12.0))

		_b(k, Vector3(s * 0.09, 0.522, -0.15),
			Vector3(0.178, 0.014, 0.24), PAPIER, 0.002,
			Vector3(0, 0, s * 12.0))

	k.pop()


static func _teewagen(k: MeshKit) -> void:
	k.push(Vector3(-1.87, 0.09, -0.48), Vector3(0, -13, 0))

	for y: float in [0.17, 0.66]:
		_b(k, Vector3(0, y, 0),
			Vector3(0.68, 0.045, 0.46), EICHE_DUNKEL, 0.012)

		for s: float in SEITEN:
			_b(k, Vector3(0, y + 0.026, s * 0.22),
				Vector3(0.68, 0.035, 0.018), MESSING, 0.003)

	for sx: float in SEITEN:
		for sz: float in SEITEN:
			var p := Vector3(sx * 0.30, 0, sz * 0.19)

			_stab(k, p + Vector3.UP * 0.056,
				p + Vector3.UP * 0.73, 0.016, MESSING)

			_rad(k, p + Vector3.UP * 0.061,
				Vector3.RIGHT, 0.060, 0.036, GUMMI, 14)

	for i: int in 4:
		var x := -0.225 + float(i) * 0.15
		var farben: Array[Color] = [PETROL, ROT, HONIG, MILCH]

		_rad(k, Vector3(x, 0.302, 0),
			Vector3.UP, 0.063, 0.218, farben[i], 16)

		_rad(k, Vector3(x, 0.414, 0),
			Vector3.UP, 0.066, 0.023, MESSING, 16)

		_b(k, Vector3(x, 0.31, -0.062),
			Vector3(0.070, 0.062, 0.008), PAPIER, 0.002)

	_tasse(k, Vector3(-0.15, 0.688, 0), MILCH)
	_tasse(k, Vector3(0.08, 0.688, -0.05), PETROL)

	_rohr(k, PackedVector3Array([
		Vector3(-0.30, 0.67, 0.19),
		Vector3(-0.35, 0.82, 0.19),
		Vector3(0.35, 0.82, 0.19),
		Vector3(0.30, 0.67, 0.19),
	]), 0.016, MESSING, 8, 4)

	k.pop()


# ===========================================================================
# Lampen aus gefaltetem Leuchtgewebe
# ===========================================================================

static func _schirm(
	k: MeshKit,
	p: Vector3,
	r: float,
	h: float,
	n: int
) -> void:
	k.push(p)

	for i: int in n:
		var a := TAU * float(i) / float(n)
		var b := TAU * float(i + 1) / float(n)

		var r0 := r * (1.0 if i % 2 == 0 else 0.90)
		var r1 := r * (1.0 if (i + 1) % 2 == 0 else 0.90)

		var a0 := Vector3(cos(a) * r0, -h * 0.5, sin(a) * r0)
		var b0 := Vector3(cos(b) * r1, -h * 0.5, sin(b) * r1)
		var a1 := Vector3(cos(a) * r0 * 0.63, h * 0.5, sin(a) * r0 * 0.63)
		var b1 := Vector3(cos(b) * r1 * 0.63, h * 0.5, sin(b) * r1 * 0.63)

		_flaeche(k, a0, b0, b1, a1,
			GLUT if i % 2 else LICHTHELL)

		if i % 6 == 0:
			_stab(k, a0, a1, 0.004, MESSING, 5)

	_ring(k, Vector3.DOWN * h * 0.5,
		Vector3.UP, r * 0.95, 0.010, GOLD, n, 6)

	_ring(k, Vector3.UP * h * 0.5,
		Vector3.UP, r * 0.60, 0.009, GOLD, n, 6)

	_ei(k, Vector3.ZERO, Vector3.ONE * r * 0.34,
		LICHTHELL, 14, 8)

	k.pop()


static func _stehlampe(k: MeshKit, p: Vector3, h: float) -> void:
	k.push(p)

	_rad(k, Vector3(0, 0.034, 0),
		Vector3.UP, 0.165, 0.065, BRONZE, 24, 0.009)

	_rad(k, Vector3(0, 0.076, 0),
		Vector3.UP, 0.115, 0.038, MESSING, 20)

	_stab(k, Vector3(0, 0.07, 0),
		Vector3(0, h - 0.10, 0), 0.018, MESSING, 10)

	for t: float in [0.18, 0.53, 0.85]:
		_rad(k, Vector3(0, h * t, 0),
			Vector3.UP, 0.029, 0.044, NUSS, 14)

	_schirm(k, Vector3(0, h - 0.13, 0), 0.25, 0.34, 32)

	_stab(k, Vector3(0.081, h - 0.24, 0),
		Vector3(0.081, h - 0.47, 0), 0.003, GOLD, 5)

	_ei(k, Vector3(0.081, h - 0.48, 0),
		Vector3(0.012, 0.020, 0.012), MESSING, 10, 6)

	k.pop()


static func _haengelampe(k: MeshKit, p: Vector3, l: float) -> void:
	_rad(k, p, Vector3.UP, 0.097, 0.043, MESSING, 20)

	for i: int in 3:
		var a := TAU * float(i) / 3.0
		var d := Vector3(cos(a), 0, sin(a))

		_stab(k, p + d * 0.071,
			p + d * 0.185 + Vector3.DOWN * l,
			0.005, BRONZE, 6)

	_schirm(k, p - Vector3.UP * (l + 0.12), 0.36, 0.32, 48)


# ===========================================================================
# Pflanzen mit gebogenen Blättern
# ===========================================================================

static func _blatt(
	k: MeshKit,
	a: Vector3,
	d: Vector3,
	breite: float,
	farbe: Color,
	biegung: float
) -> void:
	var richtung := d.normalized()
	var quer := richtung.cross(Vector3.UP)

	if quer.length_squared() < 0.0001:
		quer = Vector3.RIGHT

	quer = quer.normalized()

	var links := PackedVector3Array()
	var mitte := PackedVector3Array()
	var rechts := PackedVector3Array()

	for i: int in 9:
		var t := float(i) / 8.0
		var w := sin(PI * t) * breite
		var m := a + d * t

		m.y += sin(PI * t) * biegung
		m.y -= t * t * breite * 0.33

		links.push_back(m - quer * w)
		mitte.push_back(m + Vector3.UP * w * 0.26)
		rechts.push_back(m + quer * w)

		if i > 0:
			_flaeche(k, links[i - 1], mitte[i - 1],
				mitte[i], links[i], farbe)

			_flaeche(k, mitte[i - 1], rechts[i - 1],
				rechts[i], mitte[i],
				BLATT_HELL if farbe == BLATT else farbe)

	_rohr(k, mitte, 0.0025, BLATT_HELL, 5)


static func _pflanze(
	k: MeshKit,
	p: Vector3,
	h: float,
	sorte: int
) -> void:
	k.push(p)

	var r := 0.205 if h > 1.5 else 0.17

	_mat(k, PETROL if sorte == 1 else KIRSCH)
	k.lathe(PackedVector2Array([
		Vector2(0.0, 0.00),
		Vector2(r * 0.65, 0.00),
		Vector2(r * 0.76, 0.055),
		Vector2(r, 0.31),
		Vector2(r * 1.04, 0.345),
		Vector2(r * 1.04, 0.375),
		Vector2(r * 0.90, 0.375),
		Vector2(r * 0.86, 0.325),
		Vector2(r * 0.64, 0.07),
		Vector2(0.0, 0.07),
	]), 28, 45.0)

	_rad(k, Vector3(0, 0.335, 0),
		Vector3.UP, r * 0.88, 0.028, ERDE, 24)

	_ring(k, Vector3(0, 0.35, 0),
		Vector3.UP, r * 1.025, 0.009, MESSING, 28, 6)

	for i: int in 5:
		var a := TAU * float(i) / 5.0 + float(sorte)
		var d := Vector3(cos(a), 0, sin(a))
		var lang := (h - 0.35) * (0.68 + float(i % 3) * 0.15)

		var a0 := d * 0.055 + Vector3.UP * 0.34
		var a1 := d * 0.070 + Vector3.UP * (0.34 + lang * 0.38)
		var a2 := d * 0.135 + Vector3.UP * (0.34 + lang * 0.76)
		var a3 := d * 0.18 + Vector3.UP * (0.34 + lang)

		var zweig := PackedVector3Array([a0, a1, a2, a3])
		_rohr(k, zweig, 0.009, STAMM, 7, 4)

		for j: int in 5:
			var t := 0.27 + float(j) * 0.17
			var start := a0.lerp(a3, t)
			var winkel := a + float(j) * 2.39
			var richtung := Vector3(cos(winkel), 0, sin(winkel))

			var breite := 0.047 + float((i + j) % 3) * 0.013
			var farben: Array[Color] = [
				BLATT, BLATT_HELL, BLATT_DUNKEL, BLATT_BLAU,
			]

			var laenge := 0.19 + float((i * 3 + j) % 4) * 0.036

			_blatt(k, start,
				richtung * laenge + Vector3.UP * (0.11 - t * 0.06),
				breite, farben[(i + j + sorte) % 4], 0.075)

		if (i + sorte) % 2 == 0:
			for j: int in 6:
				var winkel := TAU * float(j) / 6.0
				var q := a3 + Vector3(cos(winkel), 0, sin(winkel)) * 0.031

				_ei(k, q, Vector3(0.027, 0.011, 0.017),
					BLUETE if sorte != 2 else BLUETE_ROT,
					8, 5, Vector3(0, -rad_to_deg(winkel), 0))

			_ei(k, a3 + Vector3.UP * 0.009,
				Vector3.ONE * 0.017, HONIG, 8, 5)

	k.pop()


# ===========================================================================
# Briefkorb und Postsendungen
# ===========================================================================

static func _briefkorb(k: MeshKit, p: Vector3) -> void:
	k.push(p, Vector3(0, -14, 0))

	_b(k, Vector3(0, 0.022, 0),
		Vector3(0.67, 0.044, 0.47), EICHE_DUNKEL, 0.009)

	# Geflochtene Seiten des Korbes.
	for i: int in 8:
		var y := 0.055 + float(i) * 0.036

		for s: float in SEITEN:
			var lang := PackedVector3Array()
			var kurz := PackedVector3Array()

			for j: int in 19:
				var t := float(j) / 18.0
				var f := 0.009 if (i + j) % 2 else -0.009

				lang.push_back(Vector3(
					lerpf(-0.33, 0.33, t), y, s * (0.225 + f)
				))

				kurz.push_back(Vector3(
					s * (0.325 + f), y, lerpf(-0.23, 0.23, t)
				))

			_rohr(k, lang, 0.012, EICHE_HELL, 6)
			_rohr(k, kurz, 0.012, EICHE, 6)

	for s: float in SEITEN:
		for t: float in SEITEN:
			_stab(k, Vector3(s * 0.325, 0.02, t * 0.225),
				Vector3(s * 0.325, 0.34, t * 0.225),
				0.023, NUSS)

	# Luftpost, Karten und ein mit Bindfaden verschnürtes Päckchen.
	for i: int in 9:
		var x := -0.245 + float(i) * 0.060
		var h := 0.31 + float(i % 4) * 0.027

		_b(k, Vector3(x, h * 0.5 + 0.052, 0),
			Vector3(0.036, h, 0.35),
			PAPIER if i % 3 else ELFEN, 0.003,
			Vector3(0, 0, float(i - 4) * 1.8))

		_b(k, Vector3(x, h + 0.05, 0.11),
			Vector3(0.039, 0.027, 0.049),
			ROT if i % 2 else SEE, 0.002)

	_b(k, Vector3(0.08, 0.432, -0.04),
		Vector3(0.37, 0.105, 0.23), SAND, 0.009)

	for s: float in SEITEN:
		_b(k, Vector3(0.08 + s * 0.09, 0.487, -0.04),
			Vector3(0.009, 0.006, 0.238), LEINEN, 0.001)

	_b(k, Vector3(0.08, 0.489, -0.04),
		Vector3(0.376, 0.006, 0.009), LEINEN, 0.001)

	_b(k, Vector3(0.11, 0.493, -0.095),
		Vector3(0.112, 0.004, 0.063), PAPIER, 0.001)

	k.pop()

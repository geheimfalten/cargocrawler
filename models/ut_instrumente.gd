extends RefCounted

## Instrumente, Leitstände und kleine Mannschaftseinbauten.
## Werkstattmaße in Millimetern, Schnittstelle in Metern.
## Ursprung jeweils Mitte Standfläche. Bedienseite -Z, Montagefläche +Z.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const ROT := Color("a13b2e")
const OCKER := Color("b58034")
const GELB := Color("e0b324")
const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("c0c9ca")
const EISEN := Color("505b60")
const DUNKEL := Color("343f45")
const NAHT := Color("818783")
const MESSING := Color("b89050")
const KUPFER := Color("b9784a")
const PATINA := Color("638277")
const GUMMI := Color("252a2d")
const SCHLAUCH := Color("30383b")
const KABEL := Color("575f60")
const KABELROT := Color("903b30")
const KABELBLAU := Color("38647a")
const PORZELLAN := Color("ded9c5")
const CREME := Color("e7dfc5")
const PAPIER := Color("dfd3ad")
const BAND := Color("ada386")
const HOLZ := Color("946843")
const POLSTER := Color("675344")
const STOFF := Color("878574")
const DECKE := Color("647670")
const GLAS := Color("536967")
const GLASALT := Color("77765c")
const BILD := Color("142522")
const BILDALT := Color("242e26")
const FETT := Color("3c4940")
const RISS := Color("0d1516")
const GRUEN := Color("3ad98a")
const LEDROT := Color("f04434")
const LEDGELB := Color("efc555")
const LEDGRUEN := Color("67eb96")
const WASSER := Color("438d96")
const OEL := Color("b88a39")
const SOLE := Color("679481")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_monitorwand",
		"ut_monitor_arm",
		"ut_monitor_klappe",
		"ut_skalenwand",
		"ut_pult_utility",
		"ut_kanzel_mini",
		"ut_kanzel_mini_tuer",
		"ut_ruheplatz",
		"ut_funktisch",
		"ut_servicepaneel",
		"ut_pegelturm",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"ut_monitorwand":
			_monitorwand(k)
		"ut_monitor_arm":
			_monitor_arm(k)
		"ut_monitor_klappe":
			_monitor_klappe(k)
		"ut_skalenwand":
			_skalenwand(k)
		"ut_pult_utility":
			_pult_utility(k)
		"ut_kanzel_mini":
			_kanzel_mini(k)
		"ut_kanzel_mini_tuer":
			_kanzel_mini_tuer(k)
		"ut_ruheplatz":
			_ruheplatz(k)
		"ut_funktisch":
			_funktisch(k)
		"ut_servicepaneel":
			_servicepaneel(k)
		"ut_pegelturm":
			_pegelturm(k)
		_:
			push_error("Unbekanntes Werftinstrument: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen und Oberflächen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, ROT, OCKER, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER, PATINA]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, KABEL, KABELROT, KABELBLAU, SCHWARZ]:
		k.mat(c, 0.04, 0.78)
	elif c in [GLAS, GLASALT]:
		k.mat(c, 0.16, 0.36)
	elif c in [BILD, BILDALT]:
		k.mat(c, 0.15, 0.29)
	elif c == GRUEN:
		k.mat(c, 0.05, 0.34, 0.35)
	elif c in [LEDROT, LEDGELB, LEDGRUEN]:
		k.mat(c, 0.06, 0.26, 0.72)
	elif c == PORZELLAN:
		k.mat(c, 0.04, 0.31)
	elif c in [STOFF, POLSTER, DECKE]:
		k.mat(c, 0.0, 0.92)
	elif c in [WASSER, OEL, SOLE]:
		k.mat(c, 0.08, 0.24)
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
	r: float, wand: float, c: Color, n := 12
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


static func _oval(
	k: MeshKit, p: Vector3, r: Vector3,
	c: Color, n := 10, m := 6,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.ellipsoid(r, n, m)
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
	k: MeshKit, p: Vector3, n: Vector3, r := 10.0
) -> void:
	_rad(k, p + n * r * 0.12, n, r, r * 0.96, STAHL, 6)


## Ein Blechgehäuse mit einzeln schneidbaren Wänden.
static func _kasten(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, vorne := true, hinten := true
) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z

	k.push(p)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * (w * 0.5 - 6), 0, 0),
			Vector3(12, h, t), c)
		_b(k, Vector3(0, d * (h * 0.5 - 6), 0),
			Vector3(w - 12, 12, t - 8), c)

	if hinten:
		_b(k, Vector3(0, 0, t * 0.5 - 6),
			Vector3(w - 12, h - 12, 12), c)
	if vorne:
		_b(k, Vector3(0, 0, -t * 0.5 + 6),
			Vector3(w - 12, h - 12, 12), c)

	k.pop()


## Die einzelnen Druckstriche von label() werden geschlossen extrudiert.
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
		k.box(Vector3(d.x * 0.96, d.y, 5), 0.0, (a + b) * 0.5)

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
			Vector3(72 - i * 8, 4, 7), EISEN,
			0.0, Vector3(0, 0, i - 1))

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


# ---------------------------------------------------------------------------
# Instrumente und Bedienung
# ---------------------------------------------------------------------------

static func _knopf(
	k: MeshKit, p: Vector3, r: float,
	winkel := 0.0, c := SCHWARZ
) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_rad(k, Vector3(0, 0, -3), Vector3.FORWARD,
		r * 1.18, 13, EISEN, 10)
	_rad(k, Vector3(0, 0, -r * 0.47 - 4),
		Vector3.FORWARD, r, r * 0.95, c, 12, 2)
	_b(k, Vector3(0, r * 0.38, -r * 0.94 - 4),
		Vector3(maxf(3.0, r * 0.15), r * 0.76, 6), CREME)
	k.pop()


static func _kipper(
	k: MeshKit, p: Vector3, an: bool,
	r := 18.0
) -> void:
	_rad(k, p, Vector3.FORWARD, r, 22, EISEN, 8)
	var ende := p + Vector3(0, r * (1.15 if an else -1.15), -r * 1.77)
	_stab(k, p, ende, r * 0.31, STAHL, 6)
	_rad(k, ende, Vector3.RIGHT, r * 0.52, r * 1.34,
		ROT if an else SCHWARZ, 8)


static func _lampe(k: MeshKit, p: Vector3, c: Color, r := 13.0) -> void:
	_rad(k, p, Vector3.FORWARD, r * 1.36, 16, SCHWARZ, 10)
	_rad(k, p + Vector3(0, 0, -10),
		Vector3.FORWARD, r, 15, c, 10, 2)


static func _anzeige(
	k: MeshKit, p: Vector3, r: float,
	winkel: float, nummer: String, klein := false
) -> void:
	k.push(p)

	_rad(k, Vector3.ZERO, Vector3.FORWARD,
		r, 22, DUNKEL, 16)
	_rad(k, Vector3(0, 0, -12), Vector3.FORWARD,
		r * 0.88, 12, CREME, 16)

	# Vier Millimeter starke, matte Instrumentenscheibe.
	_rad(k, Vector3(0, 0, -18), Vector3.FORWARD,
		r * 0.865, 4, GLASALT, 16)

	_rohr(k, Vector3(0, 0, -6), Vector3(0, 0, -27),
		r * 0.98, r * 0.15, MESSING, 16)

	var zahl := 7 if klein else 11
	for i: int in zahl:
		var a := -68.0 + 136.0 * float(i) / float(zahl - 1)
		k.push(Vector3(0, -r * 0.13, -21), Vector3(0, 0, a))
		_b(k, Vector3(0, r * 0.694, 0),
			Vector3(maxf(2.5, r * 0.041),
				r * (0.17 if i % 2 == 0 else 0.095), 6),
			ROT if i > zahl - 3 else CREME)
		k.pop()

	k.push(Vector3(0, -r * 0.13, -23), Vector3(0, 0, winkel))
	_b(k, Vector3(0, r * 0.28, 0),
		Vector3(maxf(3.0, r * 0.052), r * 0.76, 8), ROT)
	k.pop()

	_rad(k, Vector3(0, -r * 0.13, -25),
		Vector3.FORWARD, r * 0.093, 12, EISEN, 8)

	_druck(k, Vector3(0, -r * 0.485, -21),
		nummer, r * 0.23, CREME)

	k.pop()


static func _pegel(
	k: MeshKit, p: Vector3, h: float,
	stand: float, c := PORZELLAN
) -> void:
	k.push(p)

	_b(k, Vector3.ZERO, Vector3(61, h, 15), EISEN, 3)
	_b(k, Vector3(0, 0, -8),
		Vector3(13, h - 27, 11), SCHWARZ)

	for i: int in 6:
		_b(k, Vector3(20, (float(i) / 5.0 - 0.5) * (h - 35), -8),
			Vector3(13 if i % 2 == 0 else 8, 3, 7), CREME)

	var y := (stand - 0.5) * (h - 38)
	_b(k, Vector3(0, y, -16),
		Vector3(53, 27, 25), c, 4)
	_b(k, Vector3(0, y, -28),
		Vector3(34, 5, 6), SCHWARZ)

	k.pop()


static func _luefter(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p)

	_rad(k, Vector3.ZERO, Vector3.BACK,
		r, 26, SCHWARZ, 16)
	_rohr(k, Vector3(0, 0, -8), Vector3(0, 0, -29),
		r, r * 0.14, EISEN, 16)

	for i: int in 5:
		k.push(Vector3(0, 0, -17), Vector3(0, 0, i * 72))
		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(-r * 0.11, r * 0.10),
			Vector2(r * 0.12, r * 0.12),
			Vector2(r * 0.32, r * 0.71),
			Vector2(-r * 0.07, r * 0.80),
		]), 9, STAHL)
		k.pop()

	_rad(k, Vector3(0, 0, -21), Vector3.BACK,
		r * 0.24, 19, DUNKEL, 10)

	for i: int in 5:
		var x := r * (i - 2) * 0.33
		var y := sqrt(maxf(0.0, r * r - x * x))
		_stab(k, Vector3(x, -y, -29),
			Vector3(x, y, -29), 3.5, EISEN, 6)

	k.pop()


# ---------------------------------------------------------------------------
# Bildschirme
# Das lokale z = 0 bezeichnet die Vorderseite der Bildfläche.
# ---------------------------------------------------------------------------

static func _riss(k: MeshKit, w: float, h: float) -> void:
	var p := PackedVector3Array([
		Vector3(w * 0.485, h * 0.46, -3),
		Vector3(w * 0.371, h * 0.332, -3),
		Vector3(w * 0.397, h * 0.273, -3),
		Vector3(w * 0.286, h * 0.155, -3),
		Vector3(w * 0.31, h * 0.067, -3),
		Vector3(w * 0.183, -h * 0.121, -3),
	])

	k.mat(RISS, 0.05, 0.91)
	k.tube(p, 3.6, 5, true)

	k.tube(PackedVector3Array([
		p[2],
		Vector3(w * 0.302, h * 0.291, -3),
		Vector3(w * 0.208, h * 0.253, -3),
		Vector3(w * 0.159, h * 0.301, -3),
	]), 2.6, 5, true)

	k.tube(PackedVector3Array([
		p[4],
		Vector3(w * 0.408, -h * 0.019, -3),
		Vector3(w * 0.417, -h * 0.161, -3),
	]), 2.4, 5, true)


static func _finger(k: MeshKit, p: Vector3, winkel: float) -> void:
	for i: int in 3:
		_oval(k, p + Vector3(i * 11, -i * 3, 0),
			Vector3(7, 15 - i, 2.7), FETT, 8, 4,
			Vector3(0, 0, winkel + i * 7))


static func _bild(
	k: MeshKit, p: Vector3,
	w: float, h: float, art: int
) -> void:
	k.push(p)

	_b(k, Vector3(0, 0, 8),
		Vector3(w + 12, h + 12, 16),
		BILDALT if art == 0 or art == 3 else BILD)

	# Geschlossene, matt vergilbte Glasauflage.
	_b(k, Vector3(0, 0, 1),
		Vector3(w, h, 4),
		BILDALT if art == 0 or art == 3 else BILD)

	if art == 4 or art == 5:
		if art == 5:
			for i: int in 9:
				_b(k, Vector3((i - 4) * w * 0.10, 0, -2),
					Vector3(2.6, h * 0.89, 5), GRUEN)
			for i: int in 7:
				_b(k, Vector3(0, (i - 3) * h * 0.132, -2.3),
					Vector3(w * 0.9, 2.6, 5), GRUEN)
		else:
			_b(k, Vector3(0, 0, -2),
				Vector3(w * 0.93, 3, 5), GRUEN)
			_b(k, Vector3(0, 0, -2),
				Vector3(3, h * 0.91, 5), GRUEN)

		var linie := PackedVector3Array()
		for i: int in 33:
			var u := float(i) / 32.0
			var y := sin(u * TAU * 2.65) * h * 0.233
			y += sin(u * TAU * 5.3) * h * 0.046
			if art == 5:
				y = sin(u * TAU * 1.4) * h * 0.29
			linie.push_back(Vector3((u - 0.5) * w * 0.90, y, -4))

		k.mat(GRUEN, 0.05, 0.34, 0.35)
		k.tube(linie, 3.8, 5, true)

	elif art == 3:
		# Konzentrische Zielskala der Lupenröhre.
		for i: int in 3:
			_ring(k, Vector3(0, 0, -2), Vector3.BACK,
				h * (0.105 + i * 0.108), 3, GRUEN, 16, 4)
		_b(k, Vector3.ZERO, Vector3(w * 0.74, 4, 7), GRUEN)
		_b(k, Vector3.ZERO, Vector3(4, h * 0.78, 7), GRUEN)

	else:
		var zahl := 5 if art == 0 else 7
		for i: int in zahl:
			var l := w * (0.27 + 0.073 * ((i * 3 + art) % 7))
			var y := h * 0.34 - i * h * 0.103

			_b(k, Vector3(-w * 0.425 + l * 0.5, y, -2),
				Vector3(l, maxf(4.0, h * 0.019), 6), GRUEN)

			if i % 2 == 0:
				_b(k, Vector3(w * 0.365, y, -2),
					Vector3(w * 0.095, maxf(4.0, h * 0.019), 6), GRUEN)

	if art == 2:
		_riss(k, w, h)

	if art == 0 or art == 2:
		_finger(k, Vector3(-w * 0.31, -h * 0.28, -2), -21)

	k.pop()


## Kompakte Röhre mit hohlem Mantel und hinten verjüngtem Glaskolben.
static func _roehre(
	k: MeshKit, p: Vector3,
	w: float, h: float, t: float,
	art: int, c: Color
) -> void:
	k.push(p)

	var bw := w * 0.735
	var bh := h * 0.72
	var bx := -w * 0.067
	var by := h * 0.055

	_kasten(k, Vector3(0, 0, t * 0.5),
		Vector3(w, h, t), c, false, false)

	_rahmen(k, Vector3(0, 0, 12),
		Vector2(w, h), Vector2(w - 54, h - 54),
		36, DUNKEL, Vector3.ZERO, 24, 2)

	_b(k, Vector3(0, 0, 27),
		Vector3(w - 27, h - 27, 14), c)

	_rahmen(k, Vector3(bx, by, 5),
		Vector2(bw + 41, bh + 41),
		Vector2(bw, bh), 38, SCHWARZ,
		Vector3.ZERO, 31, 2)

	_bild(k, Vector3(bx, by, 1), bw, bh, art)

	# Kolben als dünnwandige Schale mit verengtem Hals.
	k.push(Vector3(bx, by, 31), Vector3(90, 0, 0),
		Vector3(bw / bh, 1, 1))
	var r := bh * 0.46
	k.mat(GLASALT, 0.18, 0.36)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, t * 0.16),
		Vector2(r * 0.82, t * 0.38),
		Vector2(r * 0.26, t * 0.67),
		Vector2(r * 0.21, t * 0.78),
		Vector2(r * 0.21 - 4, t * 0.78),
		Vector2(r * 0.26 - 4, t * 0.67),
		Vector2(r * 0.82 - 4, t * 0.38),
		Vector2(r - 4, t * 0.16),
		Vector2(r - 4, 0),
		Vector2(r, 0),
	]), 12, 34.0)
	k.pop()

	_rad(k, Vector3(bx, by, 31 + t * 0.775),
		Vector3.BACK, bh * 0.128, 45, EISEN, 10)

	for j: int in 2:
		_knopf(k, Vector3(w * 0.403,
			h * (0.217 - j * 0.187), 17),
			minf(32.0, w * 0.05), -31 + j * 48)

	for i: int in 5:
		_b(k, Vector3(w * 0.401, -h * 0.146 - i * 15, 17),
			Vector3(w * 0.106, 7, 13), SCHWARZ)

	_lampe(k, Vector3(w * 0.402, -h * 0.366, 15),
		LEDGRUEN if art != 0 else LEDGELB, 10)

	for i: int in 6:
		_b(k, Vector3(-w * 0.325 + i * w * 0.105,
			-h * 0.421, 16),
			Vector3(w * 0.071, 16, 14), DUNKEL)

	k.pop()


static func _flach(
	k: MeshKit, p: Vector3, w: float, h: float,
	art: int, c: Color
) -> void:
	k.push(p)

	_kasten(k, Vector3(0, 0, 38),
		Vector3(w, h, 76), c, false, true)

	_rahmen(k, Vector3(0, 0, 8),
		Vector2(w, h), Vector2(w - 52, h - 65),
		28, DUNKEL, Vector3.ZERO, 15, 2)

	_bild(k, Vector3(0, 6, 3), w - 45, h - 49, art)

	_b(k, Vector3(0, -h * 0.5 + 17, 5),
		Vector3(w - 37, 28, 23), c)

	for i: int in 4:
		_b(k, Vector3(w * 0.30 + i * 20,
			-h * 0.5 + 16, -7),
			Vector3(13, 9, 10), SCHWARZ)

	k.pop()


# ---------------------------------------------------------------------------
# Monitorwand
# ---------------------------------------------------------------------------

static func _monitorwand(k: MeshKit) -> void:
	# Geschraubte Winkelprofile der Wandhalterung.
	for x: float in [-1170, -390, 390, 1170]:
		_b(k, Vector3(x, 900, 317),
			Vector3(60, 1800, 66), EISEN, 4)
		_b(k, Vector3(x, 900, 131),
			Vector3(23, 1786, 399), BRAUN)
		_b(k, Vector3(x, 900, -61),
			Vector3(58, 1790, 28), GRUND)

	for y: float in [32, 900, 1768]:
		_b(k, Vector3(0, y, 309),
			Vector3(2400, 64, 82), BRAUN, 4)
		_b(k, Vector3(0, y, 42),
			Vector3(2389, 32, 561), EISEN)
		_b(k, Vector3(0, y, -229),
			Vector3(2394, 64, 36), LACK, 4)

	# Sechs verschiedene Chassis auf eigenen Tragwinkeln.
	for i: int in 6:
		var x := -780.0 + float(i % 3) * 780.0
		var y := 470.0 if i < 3 else 1338.0
		var boden := 58.0 if i < 3 else 926.0
		var h: float = [476.0, 628.0, 531.0, 577.0, 561.0, 604.0][i]
		var w: float = [588.0, 722.0, 708.0, 663.0, 681.0, 715.0][i]
		var z: float = [-250.0, -292.0, -246.0, -259.0, -257.0, -278.0][i]

		for d: float in [-1.0, 1.0]:
			var px := x + d * w * 0.35
			var oben := y - h * 0.5 + 23.0

			_b(k, Vector3(px, (boden + oben) * 0.5, 19),
				Vector3(62, oben - boden + 24, 454), BRAUN)

			_b(k, Vector3(px, oben - 17, -8),
				Vector3(92, 23, 487), STAHL)

		match i:
			0:
				_roehre(k, Vector3(x, y, z), w, h, 471, 0, BRAUN)
				_zettel(k, Vector3(x + 135, y - 213, z - 7),
					"09", Vector3(0, 0, -7))
			1:
				_roehre(k, Vector3(x, y, z), w, h, 558, 1, LACK)
				_schild(k, Vector3(x - 139, y - 266, z + 8),
					"HBS", 38)
			2:
				_flach(k, Vector3(x, y, z), w, h, 2, GRUND)
				_b(k, Vector3(x, y, 14),
					Vector3(117, 312, 392), EISEN)
				_flicken(k, Vector3(x + 242, y - 244, z - 5),
					147, 42, STAHL)
			3:
				_roehre(k, Vector3(x, y, z), w, h, 509, 3, ROST)
				# Vorgeschraubte Lupe mit dickem gefasstem Rand.
				_rohr(k, Vector3(x - 44, y + 31, z + 8),
					Vector3(x - 44, y + 31, -340),
					186, 23, MESSING, 20)
				_rad(k, Vector3(x - 44, y + 31, -337),
					Vector3.FORWARD, 169, 4, GLAS, 20)
				for d: float in [-1.0, 1.0]:
					_b(k, Vector3(x - 44 + d * 189, y + 31, -305),
						Vector3(35, 54, 90), STAHL, 4)
			4:
				_roehre(k, Vector3(x, y, z), w, h, 507, 4, OCKER)
			5:
				_roehre(k, Vector3(x, y, z), w, h, 530, 5, GRUND)

	# Abluft und eigener Kabelbaum hinter den Röhren.
	for x: float in [-780, 0, 780]:
		_b(k, Vector3(x, 851, 253),
			Vector3(322, 92, 104), DUNKEL)
		_luefter(k, Vector3(x, 853, 199), 63)

		for i: int in 3:
			var dx := -36.0 + i * 36.0
			_schlauch(k, PackedVector3Array([
				Vector3(x + dx, 1237, 255),
				Vector3(x + dx + 54, 1073, 292),
				Vector3(x + dx + 81, 887, 307),
				Vector3(x + dx + 36, 683, 278),
				Vector3(x + dx, 498, 227),
			]), 11, KABELROT if i == 1 else SCHLAUCH, 2, 6)

		_b(k, Vector3(x + 79, 888, 300),
			Vector3(127, 29, 48), BAND)

	_warnband(k, Vector3(-758, 31, -245), 591, 37, 9)
	_schild(k, Vector3(738, 1768, -247), "VEKTRA", 39)


# ---------------------------------------------------------------------------
# Gelenkmonitor
# ---------------------------------------------------------------------------

static func _monitor_arm(k: MeshKit) -> void:
	_b(k, Vector3(0, 350, 384),
		Vector3(342, 615, 32), GRUND, 7)

	for x: float in [-128, 128]:
		for y: float in [102, 598]:
			_schraube(k, Vector3(x, y, 369),
				Vector3.FORWARD, 19)

	_b(k, Vector3(0, 346, 317),
		Vector3(184, 274, 122), BRAUN, 9)
	_rad(k, Vector3(0, 350, 265),
		Vector3.UP, 87, 332, EISEN, 16, 6)

	for y: float in [222, 478]:
		_rohr(k, Vector3(0, y - 25, 265),
			Vector3(0, y + 25, 265), 103, 27, STAHL, 16)

	# Abgewinkelter Parallelogrammarm.
	for y: float in [264, 436]:
		_holm(k, Vector3(0, y, 265),
			Vector3(-209, y + 18, 127),
			65, 66, LACK, 6)
		_holm(k, Vector3(-209, y + 18, 127),
			Vector3(34, y, 23),
			65, 66, BRAUN, 6)

	_rad(k, Vector3(-209, 368, 127),
		Vector3.UP, 64, 274, EISEN, 12)
	_rad(k, Vector3(34, 350, 23),
		Vector3.UP, 76, 279, STAHL, 14)

	_b(k, Vector3(0, 349, 32),
		Vector3(322, 305, 83), GRUND, 8)

	_roehre(k, Vector3(0, 350, -362),
		700, 568, 426, 0, LACK)

	# Geschweißte obere und untere Schutzleisten.
	for y: float in [33, 667]:
		_b(k, Vector3(0, y, -122),
			Vector3(652, 66, 395), BRAUN, 8)
		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(d * 293, y + (26 if y < 100 else -26), -113),
				Vector3(61, 93, 206), EISEN, 5)

	for i: int in 3:
		var y := 294.0 + i * 36.0
		_schlauch(k, PackedVector3Array([
			Vector3(116, y, 373),
			Vector3(221, y - 24, 302),
			Vector3(267, y - 101, 218),
			Vector3(210, y - 133, 87),
			Vector3(104, y - 102, 49),
		]), 13, KABELBLAU if i == 1 else GUMMI)

	_b(k, Vector3(265, 228, 213),
		Vector3(47, 134, 45), BAND, 3)

	# Offene Wartungsblende an der Unterseite.
	_b(k, Vector3(-103, 67, -270),
		Vector3(269, 14, 238), GRUND, 0.0, Vector3(-12, 0, 0))
	_rad(k, Vector3(-103, 74, -165),
		Vector3.RIGHT, 17, 286, STAHL, 8)

	_b(k, Vector3(-185, 90, -383),
		Vector3(151, 44, 34), EISEN, 4)
	_zettel(k, Vector3(-183, 142, -368),
		"21", Vector3(0, 0, -8))
	_schild(k, Vector3(171, 33, -319),
		"TKM", 33)


# ---------------------------------------------------------------------------
# Klappschirm
# ---------------------------------------------------------------------------

static func _monitor_klappe(k: MeshKit) -> void:
	# Unterteil mit offenem Kabelraum.
	_b(k, Vector3(0, 16, 0),
		Vector3(600, 32, 500), EISEN, 6)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 285, 89, 0),
			Vector3(30, 147, 478), BRAUN, 5)
		_b(k, Vector3(0, 77, d * 230),
			Vector3(565, 108, 20), LACK, 4)

	for x: float in [-209, 209]:
		_b(k, Vector3(x, 73, 0),
			Vector3(39, 101, 451), EISEN)

	_b(k, Vector3(0, 116, -121),
		Vector3(537, 15, 209), GRUND)

	# Hochgestellter Deckel mit geschütztem Flachbild.
	for x: float in [-247, 247]:
		_rad(k, Vector3(x, 135, 71),
			Vector3.RIGHT, 41, 98, STAHL, 12)
		_b(k, Vector3(x, 164, 77),
			Vector3(75, 120, 65), BRAUN, 6)

	k.push(Vector3(0, 314, 75), Vector3(9, 0, 0))
	_kasten(k, Vector3(0, 0, 36),
		Vector3(558, 351, 74), GRUND, false, true)
	_flach(k, Vector3(0, 0, -13), 523, 314, 2, OCKER)
	k.pop()

	_b(k, Vector3(0, 485, 134),
		Vector3(573, 30, 45), BRAUN, 5)

	# Aufsteller und Sicherungsstangen.
	for d: float in [-1.0, 1.0]:
		_stab(k, Vector3(d * 269, 92, -114),
			Vector3(d * 268, 303, 88), 11, ALU)
		_rad(k, Vector3(d * 269, 111, -96),
			Vector3.RIGHT, 25, 44, EISEN, 8)

	for i: int in 4:
		_knopf(k, Vector3(-165 + i * 110, 82, -231),
			23, -35 + i * 29)

	for i: int in 3:
		var x := 61.0 + i * 27.0
		_schlauch(k, PackedVector3Array([
			Vector3(x, 48, 202),
			Vector3(x + 21, 86, 163),
			Vector3(x + 24, 158, 170),
			Vector3(x, 217, 134),
		]), 9, KABELROT if i == 0 else SCHLAUCH)

	_b(k, Vector3(105, 121, 165),
		Vector3(102, 19, 34), BAND)

	_warnband(k, Vector3(0, 31, -238), 385, 29, 8)
	_schild(k, Vector3(-166, 487, 108), "HBS", 19)


# ---------------------------------------------------------------------------
# Zwölf analoge Messstellen
# ---------------------------------------------------------------------------

static func _skalenwand(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 500, 35),
		Vector3(2000, 1000, 230), BRAUN, false, true)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 969, 500, -66),
			Vector3(62, 1000, 79), GRUND, 5)

	for y: float in [31, 343, 970]:
		_b(k, Vector3(0, y, -66),
			Vector3(1951, 59, 75), ROST, 5)

	# Jede Messstelle besitzt eine eigene abnehmbare Frontplatte.
	for i: int in 12:
		var spalte := i % 6
		var x := -790.0 + spalte * 316.0
		var y := 797.0 if i < 6 else 503.0
		var r: float = [
			115, 93, 109, 124, 101, 116,
			91, 119, 105, 90, 115, 99,
		][i]

		var c := LACK if i % 4 == 0 else BRAUN
		if i == 8:
			c = GRUND

		_b(k, Vector3(x, y, -76),
			Vector3(310, 285, 14), c)

		_b(k, Vector3(x, y, -28),
			Vector3(83, 171, 103), EISEN)

		# Rückwärtige Tragleisten schließen die Einzelplatten an.
		_b(k, Vector3(x, y, 61),
			Vector3(55, 279, 166), EISEN)

		_anzeige(k, Vector3(x, y, -89), r,
			-55 + ((i * 29 + 7) % 109), str(i + 1), true)

		for d: float in [-1.0, 1.0]:
			_schraube(k, Vector3(x + d * 137, y + 122, -83),
				Vector3.FORWARD, 8)

	# Untere Schalterleiste.
	_b(k, Vector3(0, 180, -81),
		Vector3(1916, 277, 23), GRUND, 5)

	for i: int in 12:
		var x := -869.0 + i * 158.0
		var farbe: Color = [LEDROT, LEDGRUEN, LEDGELB][i % 3]

		_kipper(k, Vector3(x, 151, -102), i % 3 != 0, 19)
		_lampe(k, Vector3(x, 251, -99), farbe, 16)

		_b(k, Vector3(x, 80, -95),
			Vector3(81, 19, 13), CREME)

		if i % 3 == 2:
			_b(k, Vector3(x - 77, 185, -98),
				Vector3(9, 211, 15), EISEN)

	# Der hervorstehende Schaltgriff bildet die vordere Maßgrenze.
	_rad(k, Vector3(-869, 151, -136),
		Vector3.FORWARD, 21, 28, ROT, 10)

	_schild(k, Vector3(0, 970, -106), "VEKTRA", 34)
	_flicken(k, Vector3(-966, 701, -105), 48, 197, STAHL)


# ---------------------------------------------------------------------------
# Utility-Pult
# ---------------------------------------------------------------------------

static func _pult_utility(k: MeshKit) -> void:
	_b(k, Vector3(0, 35, 0),
		Vector3(1800, 70, 1000), EISEN, 9)

	for d: float in [-1.0, 1.0]:
		_kasten(k, Vector3(d * 625, 366, 77),
			Vector3(425, 633, 673), BRAUN)
		_b(k, Vector3(d * 625, 355, -262),
			Vector3(387, 527, 18), GRUND, 5)

		for i: int in 6:
			_b(k, Vector3(d * 625, 179 + i * 33, -274),
				Vector3(294, 13, 23), SCHWARZ, 0.0,
				Vector3(-14, 0, 0))

		for y: float in [141, 548]:
			_rad(k, Vector3(d * 809, y, -269),
				Vector3.UP, 16, 96, STAHL, 8)

		_b(k, Vector3(d * 492, 458, -282),
			Vector3(32, 119, 39), EISEN, 4)

	_b(k, Vector3(0, 578, 219),
		Vector3(1300, 162, 181), ROST, 7)
	_b(k, Vector3(0, 644, 0),
		Vector3(1756, 64, 872), LACK, 8)

	# Schräges Instrumentenfeld.
	k.push(Vector3(0, 776, -105), Vector3(59, 0, 0))

	_b(k, Vector3.ZERO, Vector3(1660, 651, 34), BRAUN, 8)
	_b(k, Vector3(0, 0, -17),
		Vector3(1608, 604, 14), GRUND)

	for x: float in [-527, -302]:
		_anzeige(k, Vector3(x, 149, -29), 98,
			-33 if x < -400 else 24,
			"4" if x < -400 else "8")

	for i: int in 7:
		_pegel(k, Vector3(-702 + i * 87, -115, -29),
			248, float((i * 27 + 11) % 95) / 100.0)

	for i: int in 5:
		_kipper(k, Vector3(12 + i * 103, -159, -28),
			i % 2 == 0, 21)
		_lampe(k, Vector3(12 + i * 103, -57, -29),
			LEDGRUEN if i < 3 else LEDGELB, 15)

	# Sprechtaste und perforierter Lautsprecher.
	_b(k, Vector3(131, 135, -27),
		Vector3(244, 177, 19), DUNKEL, 5)

	for i: int in 5:
		_b(k, Vector3(131, 91 + i * 23, -39),
			Vector3(187, 9, 15), SCHWARZ)

	_b(k, Vector3(360, 134, -36),
		Vector3(131, 115, 44), EISEN, 7)
	_b(k, Vector3(360, 134, -64),
		Vector3(103, 86, 25), PORZELLAN, 5)

	# Notaus unter einem eigenen hochstehenden Schutzbügel.
	_rad(k, Vector3(641, 45, -35),
		Vector3.FORWARD, 91, 34, GELB, 16)
	_rad(k, Vector3(641, 45, -62),
		Vector3.FORWARD, 53, 47, EISEN, 12)
	_rad(k, Vector3(641, 45, -99),
		Vector3.FORWARD, 72, 44, ROT, 14, 6)

	k.mat(STAHL, 0.8, 0.4)
	k.tube(PackedVector3Array([
		Vector3(548, 45, -19),
		Vector3(548, 45, -118),
		Vector3(577, 45, -143),
		Vector3(705, 45, -143),
		Vector3(734, 45, -118),
		Vector3(734, 45, -19),
	]), 12, 8, true)

	_schild(k, Vector3(624, -191, -30), "HBS-7", 37)
	k.pop()

	# Seitliche Abschlusswangen tragen den schrägen Tisch.
	for d: float in [-1.0, 1.0]:
		_profil(k, Vector3(d * 815, 0, 0),
			PackedVector2Array([
				Vector2(-386, 631),
				Vector2(414, 631),
				Vector2(388, 701),
				Vector2(-167, 954),
				Vector2(-365, 929),
			]), 36, LACK, Vector3(0, 90, 0), 5)

	# Flachschirm mit Schwenkfuß auf der hinteren Ablage.
	_rad(k, Vector3(0, 706, 331),
		Vector3.UP, 123, 92, EISEN, 16)
	_rohr(k, Vector3(0, 708, 331), Vector3(0, 1047, 331),
		54, 11, STAHL, 12)
	_rad(k, Vector3(0, 1038, 319),
		Vector3.RIGHT, 61, 261, BRAUN, 12)
	_b(k, Vector3(0, 1033, 283),
		Vector3(289, 113, 96), EISEN, 5)
	_flach(k, Vector3(0, 1040, 178), 582, 320, 1, LACK)

	for i: int in 3:
		var x := -34.0 + i * 34.0
		_schlauch(k, PackedVector3Array([
			Vector3(x, 1026, 283),
			Vector3(x + 68, 974, 388),
			Vector3(x + 72, 793, 414),
			Vector3(x, 649, 384),
		]), 12, KABELROT if i == 1 else SCHLAUCH)

	_b(k, Vector3(68, 817, 410),
		Vector3(124, 29, 57), BAND)
	_warnband(k, Vector3(0, 644, -438), 765, 42, 13)
	_zettel(k, Vector3(-632, 459, -273), "31", Vector3(0, 0, 5))


# ---------------------------------------------------------------------------
# Kleine persönliche Gegenstände
# ---------------------------------------------------------------------------

static func _foto(k: MeshKit, p: Vector3, rot := Vector3.ZERO) -> void:
	k.push(p, rot)

	_b(k, Vector3.ZERO, Vector3(139, 171, 9), CREME)
	_b(k, Vector3(0, 8, -5),
		Vector3(119, 132, 7), KABELBLAU)

	# Kleine verblasste Aufnahme einer Küste mit zwei Silhouetten.
	_b(k, Vector3(0, -27, -8),
		Vector3(117, 58, 6), PATINA)

	_rad(k, Vector3(32, 46, -9),
		Vector3.FORWARD, 14, 7, PAPIER, 10)

	for d: float in [-1.0, 1.0]:
		var x := d * 17.0
		_rad(k, Vector3(x, 12, -12),
			Vector3.FORWARD, 10, 7, HOLZ, 8)
		_b(k, Vector3(x, -12, -12),
			Vector3(22, 38, 8),
			GRUND if d < 0 else OCKER, 3)

	_b(k, Vector3(-23, 79, -4),
		Vector3(70, 19, 9), BAND, 0.0, Vector3(0, 0, -8))
	_b(k, Vector3(43, -78, -4),
		Vector3(46, 17, 9), BAND, 0.0, Vector3(0, 0, 9))

	k.pop()


static func _becher(k: MeshKit, p: Vector3, c := PORZELLAN) -> void:
	k.push(p)

	_stoff(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(36, 0),
		Vector2(41, 6),
		Vector2(45, 98),
		Vector2(44, 105),
		Vector2(37, 105),
		Vector2(34, 11),
		Vector2(0, 11),
	]), 16)

	_ring(k, Vector3(43, 53, 0),
		Vector3.BACK, 28, 8, c, 12, 6)
	_ring(k, Vector3(0, 101, 0),
		Vector3.UP, 41, 4, MESSING, 16, 5)

	k.pop()


static func _sitz(k: MeshKit, p: Vector3) -> void:
	k.push(p)

	# Gelenkbock und Klappmechanik.
	_b(k, Vector3(0, 188, 144),
		Vector3(138, 376, 153), EISEN, 8)
	_rad(k, Vector3(0, 347, 127),
		Vector3.RIGHT, 43, 493, STAHL, 12)

	for d: float in [-1.0, 1.0]:
		_holm(k, Vector3(d * 177, 153, 172),
			Vector3(d * 177, 351, -157),
			34, 37, BRAUN, 4)
		_b(k, Vector3(d * 177, 151, 170),
			Vector3(259, 44, 65), EISEN)

	_b(k, Vector3(0, 356, -17),
		Vector3(487, 33, 497), GRUND, 7)
	_b(k, Vector3(0, 407, -21),
		Vector3(474, 84, 488), POLSTER, 27)

	_b(k, Vector3(0, 671, 189),
		Vector3(463, 589, 44), BRAUN, 8)
	_b(k, Vector3(0, 686, 149),
		Vector3(433, 548, 71), POLSTER, 24)

	_b(k, Vector3(0, 965, 137),
		Vector3(284, 115, 101), GUMMI, 26)

	# Geflickte Polsternaht.
	_b(k, Vector3(-104, 666, 111),
		Vector3(94, 146, 12), BAND,
		0.0, Vector3(0, 0, -11))

	# Gurte laufen über die Rücklehne auf den Sitz.
	for d: float in [-1.0, 1.0]:
		_holm(k, Vector3(d * 139, 917, 123),
			Vector3(d * 66, 476, 103),
			47, 13, SCHWARZ)

		_holm(k, Vector3(d * 72, 481, 105),
			Vector3(d * 55, 442, -74),
			43, 14, SCHWARZ)

		_b(k, Vector3(d * 132, 920, 134),
			Vector3(61, 47, 52), STAHL, 4)

	_b(k, Vector3(0, 451, -76),
		Vector3(151, 36, 72), EISEN, 6)
	_b(k, Vector3(0, 474, -76),
		Vector3(61, 21, 48), ROT, 4)

	k.pop()


# ---------------------------------------------------------------------------
# Kleinstkanzel
# Innenraum mit freier hinterer Einstiegsluke.
# ---------------------------------------------------------------------------

static func _kanzel_mini(k: MeshKit) -> void:
	# Boden und Dach als dünne Tafeln auf separaten Profilen.
	_b(k, Vector3(0, 32, 0),
		Vector3(1600, 64, 1800), EISEN, 8)
	_b(k, Vector3(0, 1793, 0),
		Vector3(1600, 14, 1800), BRAUN)

	for x: float in [-760, 760]:
		for z: float in [-860, 860]:
			_b(k, Vector3(x, 900, z),
				Vector3(80, 1766, 80), LACK, 7)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 757, 1738, 0),
			Vector3(86, 111, 1772), GRUND, 8)
		_b(k, Vector3(0, 1738, d * 857),
			Vector3(1531, 110, 86), BRAUN, 6)

		_b(k, Vector3(d * 752, 569, 0),
			Vector3(95, 98, 1761), BRAUN, 6)

		# Seitliches Knieblech.
		_b(k, Vector3(d * 783, 304, 0),
			Vector3(14, 512, 1710), GRUND)

		# Seitenscheiben mit schweren Fensterrahmen.
		k.push(Vector3(d * 751, 1146, 0), Vector3(0, 90, 0))
		_rahmen(k, Vector3.ZERO,
			Vector2(1701, 1126), Vector2(1571, 1004),
			82, LACK, Vector3.ZERO, 41, 3)

		for sz: float in [-1.0, 1.0]:
			_b(k, Vector3(sz * 393, 0, 0),
				Vector3(801, 1023, 4), GLAS)

		_b(k, Vector3.ZERO,
			Vector3(67, 1061, 67), BRAUN, 5)
		k.pop()

	# Frontwand und Frontscheiben.
	_b(k, Vector3(0, 340, -882),
		Vector3(1516, 599, 14), GRUND)

	_rahmen(k, Vector3(0, 1143, -853),
		Vector2(1518, 1137), Vector2(1384, 1012),
		84, BRAUN, Vector3.ZERO, 36, 3)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 347, 1143, -856),
			Vector3(710, 1030, 4), GLAS)
	_b(k, Vector3(0, 1143, -854),
		Vector3(69, 1076, 78), LACK, 6)

	# Rückrahmen. Freie Öffnung 800 x 1400 mm.
	# Unterkante 100, Oberkante 1500.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 581, 800, 860),
			Vector3(362, 1510, 14), BRAUN)
		_b(k, Vector3(d * 431, 800, 857),
			Vector3(62, 1462, 86), LACK, 5)
		_b(k, Vector3(d * 598, 793, 877),
			Vector3(62, 1445, 46), GRUND)

	_b(k, Vector3(0, 75, 855),
		Vector3(1521, 50, 90), EISEN)
	_b(k, Vector3(0, 1620, 856),
		Vector3(1520, 240, 14), GRUND)
	_b(k, Vector3(0, 1535, 856),
		Vector3(988, 70, 88), LACK, 5)

	_warnband(k, Vector3(0, 1534, 895),
		748, 39, 12, Vector3(0, 180, 0))

	# Instrumentenpult an der Stirnwand, Bedienseite zum Sitz.
	k.push(Vector3(0, 0, -721), Vector3(0, 180, 0))

	_kasten(k, Vector3(0, 335, 36),
		Vector3(1361, 563, 234), BRAUN)

	_b(k, Vector3(0, 617, -45),
		Vector3(1390, 134, 307), LACK, 11)

	for i: int in 3:
		_anzeige(k, Vector3(-493 + i * 226, 489, -86),
			84, -34 + i * 37, str(i + 1), true)

	_flach(k, Vector3(361, 482, -97),
		415, 221, 1, GRUND)

	for i: int in 7:
		_kipper(k, Vector3(-561 + i * 98, 617, -199),
			i % 3 != 1, 15)

	for i: int in 4:
		_lampe(k, Vector3(197 + i * 116, 615, -201),
			LEDGRUEN if i < 3 else LEDROT, 14)

	_rad(k, Vector3(567, 296, -91),
		Vector3.FORWARD, 57, 34, GELB, 12)
	_rad(k, Vector3(567, 296, -118),
		Vector3.FORWARD, 37, 38, ROT, 10)

	k.pop()

	_sitz(k, Vector3(0, 55, 83))

	# Kabelkanal, zwei nachgerüstete Schläuche und ihre Binder.
	for i: int in 4:
		var x := -704.0 + i * 26.0
		_schlauch(k, PackedVector3Array([
			Vector3(x, 489, -748),
			Vector3(x, 366, -553),
			Vector3(x, 235, -133),
			Vector3(x, 209, 310),
			Vector3(x, 368, 636),
			Vector3(x, 569, 766),
		]), 11, KABELROT if i == 0 else SCHLAUCH)

	for z: float in [-441, 263, 651]:
		_b(k, Vector3(-674, 245 if z < 600 else 409, z),
			Vector3(225, 49, 56), BAND, 4)

	# Innere Seitenablage mit Foto und Becher.
	_b(k, Vector3(650, 504, 187),
		Vector3(276, 28, 399), EISEN, 4)
	_b(k, Vector3(721, 364, 189),
		Vector3(133, 292, 61), BRAUN)

	_becher(k, Vector3(606, 512, 178))
	_ring(k, Vector3(606, 552, 178),
		Vector3.UP, 51, 8, STAHL, 14, 5)
	_b(k, Vector3(658, 540, 178),
		Vector3(40, 65, 19), EISEN)

	_b(k, Vector3(710, 716, 444),
		Vector3(42, 268, 209), GRUND)
	_b(k, Vector3(735, 642, 444),
		Vector3(79, 169, 89), EISEN)

	_foto(k, Vector3(687, 720, 444),
		Vector3(0, 90, -5))

	# Außenseitige Reparaturen.
	_flicken(k, Vector3(-786, 295, -287),
		311, 216, ROST, Vector3(0, 90, 0))
	_schild(k, Vector3(0, 316, -889), "OSTRAVA", 74)

	# Fußrost.
	for i: int in 9:
		_b(k, Vector3(-382 + i * 95, 66, -291),
			Vector3(42, 16, 344), STAHL)


# ---------------------------------------------------------------------------
# Separate Einstiegsluke
# ---------------------------------------------------------------------------

static func _kanzel_mini_tuer(k: MeshKit) -> void:
	# Seitenprofile und untere Türfüllung.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 375, 700, 31),
			Vector3(50, 1400, 58), BRAUN, 5)
		_b(k, Vector3(0, 700 + d * 674, 31),
			Vector3(765, 52, 58), GRUND, 5)

	_b(k, Vector3(0, 390, 30),
		Vector3(728, 723, 14), LACK)

	# Fenster mit echter Öffnung im Blech.
	_rahmen(k, Vector3(0, 1050, 30),
		Vector2(731, 646), Vector2(492, 418),
		14, LACK, Vector3.ZERO, 44, 3)

	_rahmen(k, Vector3(0, 1050, 11),
		Vector2(563, 485), Vector2(473, 397),
		49, EISEN, Vector3.ZERO, 39, 3)

	_b(k, Vector3(0, 1050, 13),
		Vector3(493, 417, 4), GLAS)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 128, 1050, -12),
			Vector3(17, 441, 21), STAHL, 3)

	# Dichtung entlang aller vier Kanten.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 351, 700, 2),
			Vector3(23, 1318, 22), GUMMI, 4)
		_b(k, Vector3(0, 700 + d * 652, 2),
			Vector3(714, 23, 22), GUMMI, 4)

	# Handrad mit vier Speichen und zentralem Lager.
	_rad(k, Vector3(0, 463, 9),
		Vector3.FORWARD, 109, 51, GRUND, 16)
	_rad(k, Vector3(0, 463, -24),
		Vector3.FORWARD, 49, 52, STAHL, 12)
	_ring(k, Vector3(0, 463, -45),
		Vector3.BACK, 182, 15, OCKER, 24, 6)

	for i: int in 4:
		var a := TAU * float(i) / 4.0
		_stab(k, Vector3(0, 463, -41),
			Vector3(183 * cos(a), 463 + 183 * sin(a), -45),
			11, EISEN)

	for y: float in [207, 700, 1193]:
		_rad(k, Vector3(-372, y, 8),
			Vector3.UP, 27, 147, STAHL, 10)
		_b(k, Vector3(-336, y, 9),
			Vector3(83, 96, 42), EISEN, 4)

	for y: float in [268, 663]:
		_b(k, Vector3(301, y, 6),
			Vector3(111, 68, 46), EISEN, 4)
		_rad(k, Vector3(303, y, -21),
			Vector3.FORWARD, 23, 32, MESSING, 8)

	_flicken(k, Vector3(-244, 215, 22),
		151, 139, GRUND)
	_warnband(k, Vector3(0, 93, 21), 581, 59, 10)
	_schild(k, Vector3(0, 1330, 21), "TKM-2", 40)


# ---------------------------------------------------------------------------
# Schlafnische
# ---------------------------------------------------------------------------

static func _ruheplatz(k: MeshKit) -> void:
	# Leichter Kojenrahmen und Wandseite.
	_b(k, Vector3(0, 350, 393),
		Vector3(1800, 700, 14), BRAUN)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 884, 350, 0),
			Vector3(32, 700, 800), GRUND, 5)
		_b(k, Vector3(0, 30, d * 370),
			Vector3(1782, 60, 60), EISEN, 5)
		_b(k, Vector3(0, 674, d * 370),
			Vector3(1782, 52, 58), BRAUN, 4)

	for i: int in 9:
		_b(k, Vector3(-804 + i * 201, 52, 0),
			Vector3(47, 36, 751), STAHL)

	_b(k, Vector3(-129, 83, 0),
		Vector3(1498, 35, 733), EISEN)
	_b(k, Vector3(-123, 136, 0),
		Vector3(1490, 92, 713), STOFF, 31)

	# Zusammengelegte Decke und schief eingeklemmtes Kissen.
	_b(k, Vector3(-231, 195, 33),
		Vector3(1034, 61, 591), DECKE, 23)
	_b(k, Vector3(-693, 235, 0),
		Vector3(316, 116, 569), CREME, 38,
		Vector3(0, 4, -5))

	for i: int in 4:
		_b(k, Vector3(-529 + i * 221, 222, 44),
			Vector3(37, 14, 525), STOFF, 5,
			Vector3(0, 2 - i, 0))

	# Zwei Haltegurte über der Matratze.
	for x: float in [-415, 123]:
		_b(k, Vector3(x, 225, 0),
			Vector3(58, 16, 721), GUMMI, 4)
		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 153, d * 350),
				Vector3(57, 149, 23), SCHWARZ, 3)
		_b(k, Vector3(x, 235, -169),
			Vector3(79, 24, 88), STAHL, 4)
		_b(k, Vector3(x, 247, -169),
			Vector3(47, 12, 62), BRAUN)

	# Offener Stiefelspind am rechten Ende.
	_kasten(k, Vector3(742, 351, 8),
		Vector3(301, 646, 741), ROST, false, true)
	_b(k, Vector3(741, 346, 7),
		Vector3(286, 19, 713), STAHL)

	for i: int in 2:
		var x := 684.0 + i * 117.0
		_b(k, Vector3(x, 102, -126),
			Vector3(103, 102, 305), GUMMI, 17)
		_b(k, Vector3(x, 207, -54),
			Vector3(99, 222, 126), POLSTER, 14)
		_b(k, Vector3(x, 293, -55),
			Vector3(109, 37, 139), SCHWARZ, 4)

		for j: int in 4:
			_b(k, Vector3(x, 162 + j * 27, -117),
				Vector3(77, 7, 14), BAND, 0.0,
				Vector3(0, 0, -8 + j * 5))

	# Haltenetz mit einzelnen Schnüren und Randseil.
	for y: float in [185, 575]:
		_stab(k, Vector3(-881, y, -373),
			Vector3(607, y, -373), 11, SCHLAUCH, 8)

	for i: int in 13:
		var x := -830.0 + i * 113.0
		_stab(k, Vector3(x, 178, -374),
			Vector3(x + 57, 582, -374), 5, BAND, 6)
		_stab(k, Vector3(x, 582, -371),
			Vector3(x + 57, 178, -371), 5, STOFF, 6)

	for i: int in 4:
		_stab(k, Vector3(-886, 241 + i * 92, -373),
			Vector3(607, 241 + i * 92, -373), 5, SCHLAUCH, 6)

	for x: float in [-880, 601]:
		_stab(k, Vector3(x, 74, -371),
			Vector3(x, 671, -371), 11, EISEN)

	# Wäscheleine und einzelne Holzklammern.
	_stab(k, Vector3(-878, 619, 121),
		Vector3(604, 619, 121), 5, BAND, 6)

	for i: int in 5:
		var x := -681.0 + i * 212.0
		var a := -9.0 + i * 4.0
		_b(k, Vector3(x, 597, 119),
			Vector3(15, 66, 13), HOLZ, 2, Vector3(0, 0, a))
		_b(k, Vector3(x + 9, 597, 128),
			Vector3(14, 62, 13), HOLZ, 2, Vector3(0, 0, a + 8))
		_rad(k, Vector3(x + 4, 606, 122),
			Vector3.BACK, 9, 28, STAHL, 6)

	_foto(k, Vector3(-674, 457, 385), Vector3(0, 0, -6))
	_schild(k, Vector3(737, 644, -367), "12", 39)


# ---------------------------------------------------------------------------
# Funktisch
# ---------------------------------------------------------------------------

static func _funktisch(k: MeshKit) -> void:
	# Faltkonsole mit Wandgelenken.
	_b(k, Vector3(0, 494, 337),
		Vector3(1200, 988, 26), GRUND, 5)

	for d: float in [-1.0, 1.0]:
		var x := d * 489.0
		_b(k, Vector3(x, 320, 306),
			Vector3(63, 603, 65), BRAUN, 5)
		_stab(k, Vector3(x, 111, 302),
			Vector3(x, 591, -235), 23, STAHL)
		_rad(k, Vector3(x, 117, 298),
			Vector3.RIGHT, 48, 113, EISEN, 12)
		_rad(k, Vector3(x, 585, -224),
			Vector3.RIGHT, 41, 103, EISEN, 10)
		_b(k, Vector3(x, 584, 20),
			Vector3(76, 65, 593), GRUND, 5)

	_rad(k, Vector3(0, 615, 284),
		Vector3.RIGHT, 43, 1128, STAHL, 16)
	_b(k, Vector3(0, 632, -7),
		Vector3(1190, 43, 686), HOLZ, 6)
	_b(k, Vector3(0, 624, -333),
		Vector3(1200, 66, 34), EISEN, 4)

	# Funkgerät mit zweigeteilter Front.
	_kasten(k, Vector3(-209, 815, 121),
		Vector3(666, 333, 334), BRAUN, true, false)
	_b(k, Vector3(-209, 818, -47),
		Vector3(641, 297, 18), DUNKEL, 4)
	_b(k, Vector3(-249, 868, -59),
		Vector3(298, 104, 12), BILD)

	for i: int in 4:
		_b(k, Vector3(-278, 901 - i * 21, -66),
			Vector3(169 - i * 23, 6, 8), GRUEN)

	_knopf(k, Vector3(12, 862, -58), 52, 38)
	_anzeige(k, Vector3(-463, 867, -61), 49, -22, "6", true)

	for i: int in 6:
		_knopf(k, Vector3(-459 + i * 97, 741, -59),
			24, -34 + i * 17)
		_lampe(k, Vector3(-459 + i * 97, 789, -60),
			LEDGRUEN if i != 4 else LEDGELB, 8)

	for i: int in 7:
		_b(k, Vector3(-219, 978, 12 + i * 31),
			Vector3(444, 13, 14), EISEN)

	# Seitliche Haltegriffe.
	for x: float in [-511, 92]:
		k.mat(STAHL, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(x, 706, -51),
			Vector3(x, 713, -102),
			Vector3(x, 913, -102),
			Vector3(x, 921, -51),
		]), 12, 7, true)

	# Aufgelegte Karte mit Faltkanten und eingetragenem Kurs.
	k.push(Vector3(-202, 656, -202), Vector3(0, -5, 0))
	_b(k, Vector3.ZERO, Vector3(493, 8, 217), PAPIER)

	for i: int in 5:
		_b(k, Vector3(-188 + i * 94, 4, 0),
			Vector3(3, 5, 204), BAND)
	for i: int in 3:
		_b(k, Vector3(0, 4, -64 + i * 64),
			Vector3(477, 5, 3), BAND)

	k.mat(KABELBLAU, 0.04, 0.76)
	k.tube(PackedVector3Array([
		Vector3(-207, 6, -69),
		Vector3(-117, 6, -42),
		Vector3(-61, 6, 48),
		Vector3(56, 6, 51),
		Vector3(121, 6, 13),
		Vector3(203, 6, 61),
	]), 3, 5, true)

	for x: float in [-117, 56, 203]:
		_rad(k, Vector3(x, 7, 35),
			Vector3.UP, 9, 8, ROT, 8)
	k.pop()

	# Kopfhörer auf dem seitlichen Haken.
	_stab(k, Vector3(243, 940, 326),
		Vector3(243, 940, 107), 12, STAHL)
	_stab(k, Vector3(243, 933, 114),
		Vector3(243, 978, 114), 12, STAHL)

	k.mat(GUMMI, 0.05, 0.77)
	k.tube(PackedVector3Array([
		Vector3(144, 792, 130),
		Vector3(145, 903, 130),
		Vector3(173, 964, 130),
		Vector3(219, 987, 130),
		Vector3(268, 987, 130),
		Vector3(312, 960, 130),
		Vector3(339, 899, 130),
		Vector3(340, 790, 130),
	]), 13, 8, true)

	for x: float in [144, 340]:
		_rad(k, Vector3(x, 786, 130),
			Vector3.RIGHT, 73, 51, SCHWARZ, 14, 5)
		_rad(k, Vector3(x, 786, 130),
			Vector3.RIGHT, 55, 76, POLSTER, 12, 4)

	_schlauch(k, PackedVector3Array([
		Vector3(145, 748, 128),
		Vector3(107, 683, 64),
		Vector3(70, 684, -21),
		Vector3(31, 730, -57),
	]), 7, SCHLAUCH)

	_becher(k, Vector3(446, 649, -149), CREME)

	_zettel(k, Vector3(450, 842, 323),
		"81", Vector3(0, 0, 7))
	_zettel(k, Vector3(181, 657, -204),
		"5", Vector3(90, 13, 0))

	_schild(k, Vector3(-216, 675, -55), "TKM", 27)


# ---------------------------------------------------------------------------
# Offenes Servicepaneel
# ---------------------------------------------------------------------------

static func _servicepaneel(k: MeshKit) -> void:
	# Die offene Tür liegt seitlich neben dem Korpus.
	# Dadurch bleiben auch die Scharniere im vorgegebenen Außenmaß.
	_kasten(k, Vector3(125, 700, 39),
		Vector3(750, 1400, 172), BRAUN, false, true)

	_b(k, Vector3(125, 700, 103),
		Vector3(699, 1344, 24), GRUND)

	for x: float in [-197, 447]:
		_b(k, Vector3(x, 700, 53),
			Vector3(41, 1312, 111), EISEN, 4)

	for y: float in [101, 403, 714, 1022, 1302]:
		_b(k, Vector3(125, y, 32),
			Vector3(672, 57, 79), STAHL, 4)

	# Sicherungsreihe mit keramischen Patronen.
	for i: int in 5:
		var x := -119.0 + i * 120.0

		_b(k, Vector3(x, 1146, 38),
			Vector3(91, 236, 107), DUNKEL, 6)

		for y: float in [1069, 1223]:
			_b(k, Vector3(x, y, -18),
				Vector3(76, 49, 46), MESSING, 4)
			_rad(k, Vector3(x, y, -42),
				Vector3.FORWARD, 15, 23, STAHL, 6)

		if i != 3:
			_rad(k, Vector3(x, 1146, -31),
				Vector3.UP, 27, 145, PORZELLAN, 12, 3)
			for y: float in [1085, 1207]:
				_rad(k, Vector3(x, y, -31),
					Vector3.UP, 31, 29, KUPFER, 10)

	# Drei größere Schütze.
	for i: int in 3:
		var x := -69.0 + 195.0 * i
		_kasten(k, Vector3(x, 852, 14),
			Vector3(171, 261, 147), DUNKEL)

		_b(k, Vector3(x, 849, -64),
			Vector3(137, 173, 18), SCHWARZ, 5)
		_b(k, Vector3(x, 863, -77),
			Vector3(77, 91, 23), GRUND, 4)

		for j: int in 3:
			var px := x - 47 + j * 47
			for y: float in [753, 953]:
				_rad(k, Vector3(px, y, -64),
					Vector3.FORWARD, 15, 27, MESSING, 8)
				_schraube(k, Vector3(px, y, -76),
					Vector3.FORWARD, 8)

		_lampe(k, Vector3(x, 808, -75),
			LEDGRUEN if i == 0 else SCHWARZ, 9)

	# Klemmleisten und einzeln geführte Adern.
	for i: int in 10:
		var x := -143.0 + i * 59.0
		var farbe: Color = [KABELROT, KABELBLAU, SCHLAUCH, KABEL][i % 4]

		_b(k, Vector3(x, 538, 6),
			Vector3(49, 139, 72),
			PORZELLAN if i % 3 != 2 else OCKER, 3)

		for y: float in [501, 575]:
			_rad(k, Vector3(x, y, -34),
				Vector3.FORWARD, 14, 19, MESSING, 8)

		_schlauch(k, PackedVector3Array([
			Vector3(x, 570, -25),
			Vector3(x - 8, 632, -44),
			Vector3(x + 17, 692, -62),
			Vector3(x + 9, 753, -55),
		]), 8, farbe)

		_schlauch(k, PackedVector3Array([
			Vector3(x, 497, -21),
			Vector3(x + 8, 394, -39),
			Vector3(x + 26, 295, -36),
			Vector3(x + 12, 129, 21),
		]), 8, farbe)

	for i: int in 3:
		var x := -85.0 + i * 177.0
		_b(k, Vector3(x, 330, -36),
			Vector3(157, 26, 39), BAND, 3)
		_b(k, Vector3(x, 668, -53),
			Vector3(159, 25, 41), BAND, 3)

	# Unteres Lüfterblech.
	_b(k, Vector3(104, 202, 20),
		Vector3(539, 172, 49), ROST, 4)

	for x: float in [-23, 226]:
		_luefter(k, Vector3(x, 202, -12), 72)

	# Gefaltete Türblätter mit echtem Scharnier.
	for y: float in [186, 711, 1214]:
		_rad(k, Vector3(-249, y, -39),
			Vector3.UP, 29, 143, STAHL, 10)
		_b(k, Vector3(-260, y, -34),
			Vector3(83, 87, 32), BRAUN, 4)

	_b(k, Vector3(-333, 700, -47),
		Vector3(177, 1380, 14), GRUND)
	_b(k, Vector3(-406, 700, -32),
		Vector3(24, 1384, 49), LACK)

	# Nach außen umgelegtes zweites Türblatt.
	_b(k, Vector3(-451, 700, 23),
		Vector3(14, 1362, 182), ROST, 0.0,
		Vector3(0, -24, 0))

	_b(k, Vector3(-419, 700, -45),
		Vector3(53, 1360, 46), EISEN, 4)

	for y: float in [53, 1347]:
		_b(k, Vector3(-370, y, -46),
			Vector3(260, 38, 28), BRAUN, 4)

	_b(k, Vector3(-352, 650, -71),
		Vector3(33, 263, 46), EISEN, 5)
	_b(k, Vector3(-352, 650, -106),
		Vector3(44, 196, 38), GUMMI, 5)

	_zettel(k, Vector3(-333, 1064, -55),
		"14", Vector3(0, 0, -8))
	_flicken(k, Vector3(-329, 289, -55), 132, 163, STAHL)
	_schild(k, Vector3(110, 1301, -8), "HBS-4", 38)


# ---------------------------------------------------------------------------
# Flüssigkeits-Pegelturm
# Vier unabhängige Glasrohre mit Metallköpfen und Ablasshähnen.
# ---------------------------------------------------------------------------

static func _pegelturm(k: MeshKit) -> void:
	_rad(k, Vector3(0, 31, 0),
		Vector3.UP, 250, 62, EISEN, 24, 6)
	_rad(k, Vector3(0, 82, 0),
		Vector3.UP, 213, 59, BRAUN, 20, 5)

	# Hohle tragende Mittelsäule.
	_rohr(k, Vector3(0, 98, 0),
		Vector3(0, 1912, 0), 97, 14, GRUND, 16)

	_rad(k, Vector3(0, 172, 0),
		Vector3.UP, 197, 104, LACK, 20, 6)
	_rad(k, Vector3(0, 1861, 0),
		Vector3.UP, 198, 102, ROST, 20, 5)
	_rad(k, Vector3(0, 1933, 0),
		Vector3.UP, 216, 61, EISEN, 20, 5)
	_rad(k, Vector3(0, 1974, 0),
		Vector3.UP, 171, 52, BRAUN, 20, 4)

	var farben: Array[Color] = [WASSER, OEL, SOLE, KABELROT]
	var staende: Array[float] = [0.76, 0.43, 0.88, 0.22]

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 45 + i * 90, 0))

		var z := -157.0

		# 4-mm-Glaswand mit echten offenen Stirnringen.
		_rohr(k, Vector3(0, 267, z),
			Vector3(0, 1759, z), 48, 4, GLAS, 16)

		# Die farbige Flüssigkeit reicht bis zum unteren Metallkopf.
		var fuellhoehe := 1444.0 * staende[i]
		_rad(k, Vector3(0, 284 + fuellhoehe * 0.5, z),
			Vector3.UP, 43, fuellhoehe + 22,
			farben[i], 16)

		# Sichtbarer Farbstreifen auf der Vorderseite der matten Röhre.
		_b(k, Vector3(0, 284 + fuellhoehe * 0.5, z - 46),
			Vector3(41, fuellhoehe, 9), farben[i])

		_rad(k, Vector3(0, 284 + fuellhoehe, z),
			Vector3.UP, 47, 13, CREME, 16)

		for y: float in [248, 1771]:
			_rad(k, Vector3(0, y, z),
				Vector3.UP, 61, 83, MESSING, 14, 4)
			_rohr(k, Vector3(0, y - 17, z),
				Vector3(0, y + 17, z),
				68, 15, EISEN, 14)

			_b(k, Vector3(0, y, -99),
				Vector3(78, 51, 122), BRAUN, 5)

		# Hinterlegte Skala, leicht seitlich versetzt.
		_b(k, Vector3(54, 1010, z - 14),
			Vector3(49, 1464, 14), CREME)

		for j: int in 21:
			var y := 305.0 + j * 69.0
			var w := 37.0 if j % 5 == 0 else 21.0
			_b(k, Vector3(47 + w * 0.3, y, z - 22),
				Vector3(w, 6, 8), SCHWARZ)

		for j: int in 3:
			var y := 347.0 + j * 619.0
			_druck(k, Vector3(61, y, z - 23),
				str(j * 5), 21, SCHWARZ)

		# Zwischenhalter, jeder greift in Rohr und Mittelsäule.
		for y: float in [651, 1355]:
			_rohr(k, Vector3(0, y - 17, z),
				Vector3(0, y + 17, z), 56, 14, STAHL, 14)
			_b(k, Vector3(0, y, -101),
				Vector3(42, 28, 107), EISEN)
			_b(k, Vector3(48, y, z - 7),
				Vector3(48, 31, 32), BRAUN)

		# Ablasshahn und kurzes offenes Ablaufrohr.
		_rad(k, Vector3(0, 212, -195),
			Vector3.FORWARD, 28, 78, MESSING, 10)
		_rad(k, Vector3(0, 212, -225),
			Vector3.RIGHT, 19, 69, EISEN, 8)
		_b(k, Vector3(0, 228, -226),
			Vector3(79, 15, 21), ROT, 3,
			Vector3(0, 0, -12 + i * 9))
		_rohr(k, Vector3(0, 213, -220),
			Vector3(0, 133, -220), 19, 6, MESSING, 10)

		k.pop()

	# Schutzstangen zwischen den Messstellen.
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))

		_rohr(k, Vector3(0, 147, -206),
			Vector3(0, 1917, -206), 16, 5, STAHL, 8)

		for y: float in [180, 1853]:
			_b(k, Vector3(0, y, -191),
				Vector3(51, 51, 65), GRUND, 5)

		k.pop()

	_b(k, Vector3(0, 1121, -151),
		Vector3(145, 215, 124), BRAUN, 7)
	_zettel(k, Vector3(0, 1121, -214),
		"46", Vector3(0, 0, -5))

	_b(k, Vector3(0, 1877, -195),
		Vector3(194, 66, 35), EISEN, 4)
	_schild(k, Vector3(0, 1877, -213), "TKM", 38)

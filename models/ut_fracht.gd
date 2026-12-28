extends RefCounted

## Frachttechnik der Werft.
## Modellierung in Metern, Ursprung jeweils Mitte Standfläche.
## Containerlänge entlang X, Stirnseiten bei +/-X.
## Bleche, Beschläge und Schweißraupen sind getrennte geschlossene Körper.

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
const SCHLAUCH := Color("30383b")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")
const CREME := Color("ded6b9")
const PAPIER := Color("e3dbc1")
const BAND := Color("b6ac8b")
const HOLZ := Color("986b43")
const HOLZHELL := Color("b58a57")
const HOLZDUNKEL := Color("705034")
const FOLIE := Color("c4ccca")
const FOLIENRAND := Color("e0e5df")
const PLANE := Color("827253")
const PLANEFALTE := Color("6b5b43")
const GLAS := Color("48656a")
const BILD := Color("122124")
const GRUEN := Color("80d995")
const FELD := Color("74d9cc")
const WEISS := Color("fff0c8")
const BLAU := Color("42677d")


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_container_werkstatt",
		"ut_container_instrumente",
		"ut_container_offen",
		"ut_container_halb",
		"ut_stasebox",
		"ut_stasecontainer",
		"ut_palette_folie",
		"ut_fassbuendel",
		"ut_kistenstapel",
		"ut_verpackungsstation",
		"ut_frachtgabel",
		"ut_zurrrahmen",
		"ut_zurrrahmen_halb",
		"ut_lukendeckel_fracht",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"ut_container_werkstatt":
			_werkstatt(k)
		"ut_container_instrumente":
			_instrumente(k)
		"ut_container_offen":
			_offen(k)
		"ut_container_halb":
			_halb(k)
		"ut_stasebox":
			_stasebox(k)
		"ut_stasecontainer":
			_stasecontainer(k)
		"ut_palette_folie":
			_palette_folie(k)
		"ut_fassbuendel":
			_fassbuendel(k)
		"ut_kistenstapel":
			_kistenstapel(k)
		"ut_verpackungsstation":
			_verpackungsstation(k)
		"ut_frachtgabel":
			_frachtgabel(k)
		"ut_zurrrahmen":
			_zurrrahmen(k)
		"ut_zurrrahmen_halb":
			_zurrrahmen_halb(k)
		"ut_lukendeckel_fracht":
			_lukendeckel(k)
		_:
			push_error("Unbekanntes Frachtteil: " + id)
	return k


# ---------------------------------------------------------------------------
# Werkstattgrundformen
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ]:
		k.mat(c, 0.05, 0.78)
	elif c in [FOLIE, FOLIENRAND]:
		k.mat(c, 0.05, 0.26)
	elif c == GLAS:
		k.mat(c, 0.22, 0.17)
	else:
		k.mat(c, 0.08, 0.72)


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
	r: float, wand: float, c: Color, n := 10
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
	]), n, 28.0)
	k.pop()


static func _schlauch(
	k: MeshKit, p: PackedVector3Array,
	r: float, c := SCHLAUCH, sub := 2
) -> void:
	_stoff(k, c)
	k.tube(MeshKit.smooth_points(p, sub), r, 7, true)


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color,
	n := 14, m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _kugel(
	k: MeshKit, p: Vector3, r: float,
	c: Color, n := 12, m := 7
) -> void:
	_stoff(k, c)
	k.push(p)
	k.sphere(r, n, m)
	k.pop()


static func _profil(
	k: MeshKit, p: Vector3, umriss: PackedVector2Array,
	t: float, c: Color, rot := Vector3.ZERO, fase := 0.0
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(umriss, t, fase)
	k.pop()


static func _rahmen(
	k: MeshKit, p: Vector3,
	aussen: Vector2, innen: Vector2,
	t: float, c: Color, rot := Vector3.ZERO,
	r := 0.018, seg := 2
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.frame(
		MeshKit.round_rect(aussen.x, aussen.y, r, seg),
		MeshKit.round_rect(innen.x, innen.y, r * 0.65, seg),
		t
	)
	k.pop()


static func _schraube(
	k: MeshKit, p: Vector3,
	n: Vector3, r := 0.014
) -> void:
	_rad(k, p + n * r * 0.15, n, r, r * 0.86, STAHL, 6)


## label() liefert die Kontur der einzelnen Druckstriche.
## Jeder Strich wird als geschlossener, eingelassener Körper übernommen.
static func _druck(
	k: MeshKit, p: Vector3, text: String,
	h: float, c: Color, rot := Vector3.ZERO
) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var v: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, rot)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stoff(k, c)
	for i: int in range(0, v.size(), 4):
		var a := v[i]
		var b := v[i + 2]
		var d := (b - a).abs()
		k.box(Vector3(d.x * 0.96, d.y, 0.008), 0.0,
			(a + b) * 0.5)
	k.pop()
	k.pop()


static func _schild(
	k: MeshKit, p: Vector3, text: String,
	h: float, rot := Vector3.ZERO,
	grund := SCHWARZ, tinte := CREME
) -> void:
	var w := float(text.length() * 6 - 1) * h / 7.0
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w + h * 0.7, h * 1.55, 0.012), grund)
	_druck(k, Vector3(0, 0, -0.006), text, h, tinte)
	k.pop()


static func _zettel(
	k: MeshKit, p: Vector3, nummer: String,
	rot := Vector3.ZERO
) -> void:
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(0.167, 0.203, 0.009), PAPIER)

	_b(k, Vector3(-0.027, 0.096, -0.004),
		Vector3(0.099, 0.029, 0.009), BAND, 0.0, Vector3(0, 0, -7))
	_b(k, Vector3(0.056, -0.094, -0.004),
		Vector3(0.063, 0.024, 0.009), BAND, 0.0, Vector3(0, 0, 8))

	_druck(k, Vector3(0, 0.049, -0.005), nummer, 0.033, SCHWARZ,
		Vector3(0, 0, -3))

	for i: int in 4:
		_b(k, Vector3(-0.008, 0.002 - i * 0.018, -0.005),
			Vector3(0.121 - 0.013 * (i % 3), 0.004, 0.007),
			EISEN, 0.0, Vector3(0, 0, i % 2))
	k.pop()


static func _warnband(
	k: MeshKit, p: Vector3, w: float, h: float,
	zahl: int, rot := Vector3.ZERO
) -> void:
	k.push(p, rot)
	_b(k, Vector3.ZERO, Vector3(w, h, 0.012), GELB)
	var teil := w / float(zahl)
	var schraeg := minf(h * 0.55, teil * 0.31)

	for i: int in zahl:
		_profil(k, Vector3(-w * 0.5 + teil * i, 0, -0.006),
			PackedVector2Array([
				Vector2(0, -h * 0.46),
				Vector2(teil * 0.44, -h * 0.46),
				Vector2(teil * 0.44 + schraeg, h * 0.46),
				Vector2(schraeg, h * 0.46),
			]), 0.009, SCHWARZ)
	k.pop()


## Eine leicht unruhige, vollständig geschlossene Schweißraupe.
static func _naht(
	k: MeshKit, a: Vector3, b: Vector3,
	r := 0.011, zahl := 9
) -> void:
	var punkte := PackedVector3Array()
	var radien := PackedFloat32Array()

	for i: int in zahl + 1:
		var t := float(i) / float(zahl)
		var p := a.lerp(b, t)
		p.z += sin(float(i) * 2.71) * r * 0.17
		punkte.push_back(p)
		radien.push_back(r * (1.0 + 0.12 * sin(i * 3.63)))

	k.mat(NAHT, 0.8, 0.4)
	k.tube(punkte, r, 6, true, radien)


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float,
	c: Color, rot := Vector3.ZERO
) -> void:
	k.push(p, rot)

	var poly := PackedVector2Array([
		Vector2(-w * 0.50, -h * 0.46),
		Vector2(w * 0.30, -h * 0.50),
		Vector2(w * 0.50, -h * 0.27),
		Vector2(w * 0.47, h * 0.46),
		Vector2(-w * 0.36, h * 0.50),
		Vector2(-w * 0.50, h * 0.23),
	])

	_profil(k, Vector3.ZERO, poly, 0.014, c)

	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_naht(k, Vector3(a.x, a.y, -0.005),
			Vector3(b.x, b.y, -0.005), 0.009, 3)

	k.pop()


# ---------------------------------------------------------------------------
# Gemeinsames Containerskelett
# ---------------------------------------------------------------------------

## Der Eckguss hat einen echten, länglichen Durchbruch entlang Y.
static func _eckguss(k: MeshKit, p: Vector3) -> void:
	k.push(p, Vector3(90, 0, 0))
	k.mat(EISEN, 0.8, 0.4)
	k.frame(
		MeshKit.round_rect(0.18, 0.16, 0.022, 2),
		MeshKit.round_rect(0.102, 0.055, 0.024, 2),
		0.15
	)
	k.pop()


static func _skelett(
	k: MeshKit, laenge: float, hoehe: float,
	c: Color, ecken_oben := true
) -> void:
	var x := laenge * 0.5
	var z := 1.30

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var px := sx * (x - 0.09)
			var pz := sz * (z - 0.08)

			_eckguss(k, Vector3(px, 0.075, pz))

			if ecken_oben:
				_eckguss(k, Vector3(px, hoehe - 0.075, pz))

			var oben := hoehe - 0.133 if ecken_oben else hoehe
			_b(k, Vector3(px, (oben + 0.13) * 0.5, pz),
				Vector3(0.121, oben - 0.13, 0.122), c, 0.009)

			_b(k, Vector3(px - sx * 0.064, (oben + 0.14) * 0.5,
				pz - sz * 0.022),
				Vector3(0.029, oben - 0.14, 0.105), GRUND)

	for sz: float in [-1.0, 1.0]:
		for y: float in [0.105, hoehe - 0.105]:
			_b(k, Vector3(0, y, sz * 1.226),
				Vector3(laenge - 0.294, 0.133, 0.118), c, 0.008)

	for sx: float in [-1.0, 1.0]:
		for y: float in [0.107, hoehe - 0.105]:
			_b(k, Vector3(sx * (x - 0.092), y, 0),
				Vector3(0.134, 0.134, 2.335), c, 0.008)

	# Einzelne tragende Bodenquerträger.
	var anzahl := maxi(3, ceili(laenge / 0.72))
	for i: int in anzahl:
		var px := -x + 0.24 + (laenge - 0.48) * float(i) / float(anzahl - 1)
		_b(k, Vector3(px, 0.089, 0),
			Vector3(0.088, 0.106, 2.38), EISEN)

	# Drei Bodenplatten mit 12 mm Fuge auf den Quertraegern.
	for i: int in 3:
		_b(k, Vector3(0, 0.149, (i - 1) * 0.783),
			Vector3(laenge - 0.318, 0.014, 0.771),
			STAHL if i == 1 else EISEN, 0.002)


static func _dach(k: MeshKit, laenge: float, hoehe: float, c: Color) -> void:
	var x := laenge * 0.5
	var zahl := maxi(3, ceili(laenge / 0.85))

	for i: int in zahl:
		var px := -x + 0.20 + (laenge - 0.40) * float(i) / float(zahl - 1)
		_b(k, Vector3(px, hoehe - 0.093, 0),
			Vector3(0.073, 0.09, 2.39), EISEN)

	for i: int in 3:
		_b(k, Vector3(0, hoehe - 0.041,
			(i - 1) * 0.79),
			Vector3(laenge - 0.318, 0.014, 0.778), c, 0.002)


## Gewellte Wände aus Blechtafeln mit einzelnen aufgesetzten Sicken.
static func _seitenwand(
	k: MeshKit, laenge: float, hoehe: float,
	seite: float, c: Color, rippen := 14
) -> void:
	var breite := laenge - 0.27
	var h := hoehe - 0.27
	var z := seite * 1.212

	for i: int in 3:
		_b(k, Vector3(
			-breite / 3.0 + i * breite / 3.0,
			hoehe * 0.5, z),
			Vector3(breite / 3.0 - 0.012, h, 0.014), c, 0.002)

	for i: int in rippen:
		var x := -breite * 0.5 + (i + 0.5) * breite / float(rippen)
		var farbe := ROST if i == 2 or i == rippen - 2 else c

		if i == 3:
			_holm(k, Vector3(x, 0.15, z + seite * 0.018),
				Vector3(x + 0.022, hoehe * 0.46, z + seite * 0.033),
				0.069, 0.045, farbe)
			_holm(k, Vector3(x + 0.022, hoehe * 0.45, z + seite * 0.033),
				Vector3(x, hoehe - 0.15, z + seite * 0.018),
				0.069, 0.045, farbe)
		else:
			_b(k, Vector3(x, hoehe * 0.5, z + seite * 0.018),
				Vector3(0.071, h, 0.045), farbe, 0.004)


static func _stirnwand(
	k: MeshKit, x: float, hoehe: float,
	c: Color, tuer := false
) -> void:
	var d := signf(x)
	k.push(Vector3(x - d * 0.09, 0, 0),
		Vector3(0, -90.0 * d, 0))

	if tuer:
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 0.58, hoehe * 0.5, 0),
				Vector3(1.151, hoehe - 0.256, 0.014), c)

			for y: float in [0.25, hoehe * 0.5, hoehe - 0.25]:
				_b(k, Vector3(s * 0.58, y, -0.015),
					Vector3(1.15, 0.068, 0.04), GRUND)

			for x0: float in [0.21, 0.91]:
				_stab(k, Vector3(s * x0, 0.189, -0.045),
					Vector3(s * x0, hoehe - 0.189, -0.045),
					0.023, STAHL)

				for y: float in [0.26, hoehe * 0.5, hoehe - 0.26]:
					_b(k, Vector3(s * x0, y, -0.03),
						Vector3(0.085, 0.063, 0.055), EISEN)

			_b(k, Vector3(s * 0.365, 0.76, -0.057),
				Vector3(0.35, 0.045, 0.035), STAHL,
				0.005, Vector3(0, 0, 5.0 * s))

		_b(k, Vector3(0, hoehe * 0.5, 0.017),
			Vector3(0.066, hoehe - 0.28, 0.038), GUMMI)
	else:
		_b(k, Vector3(0, hoehe * 0.5, 0),
			Vector3(2.36, hoehe - 0.27, 0.014), c)

		for i: int in 7:
			_b(k, Vector3(-0.945 + i * 0.315, hoehe * 0.5, -0.017),
				Vector3(0.086, hoehe - 0.27, 0.043), c)

	k.pop()


static func _riffelboden(k: MeshKit, x0: float, x1: float) -> void:
	for i: int in 18:
		var x := lerpf(x0, x1, float(i) / 17.0)
		for j: int in 4:
			_b(k, Vector3(x, 0.151, -0.87 + j * 0.39),
				Vector3(0.109, 0.009, 0.026), STAHL, 0.0,
				Vector3(0, 34.0 if (i + j) % 2 == 0 else -34.0, 0))


static func _deckenlampe(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_b(k, Vector3(0, 0.025, 0),
		Vector3(1.07, 0.071, 0.238), EISEN, 0.008)

	k.mat(WEISS, 0.08, 0.34, 0.72)
	k.box(Vector3(0.961, 0.055, 0.18), 0.012,
		Vector3(0, -0.023, 0))

	for z: float in [-0.102, 0.102]:
		_stab(k, Vector3(-0.53, -0.067, z),
			Vector3(0.53, -0.067, z), 0.009, DUNKEL, 6)

	for i: int in 8:
		var x := -0.49 + i * 0.14
		k.mat(EISEN, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(x, 0.014, -0.102),
			Vector3(x, -0.067, -0.102),
			Vector3(x, -0.067, 0.102),
			Vector3(x, 0.014, 0.102),
		]), 0.009, 6, true)
	k.pop()


# ---------------------------------------------------------------------------
# Werkstattcontainer
# Die offene Längsklappe ist unter dem Dach und am Boden eingefaltet.
# Auch die Stirnseite bei -X bleibt als Zugang offen.
# ---------------------------------------------------------------------------

static func _werkstatt(k: MeshKit) -> void:
	_skelett(k, 6.0, 2.6, LACK)
	_dach(k, 6.0, 2.6, BRAUN)
	_seitenwand(k, 6.0, 2.6, 1.0, LACK, 13)
	_stirnwand(k, 3.0, 2.6, BRAUN)

	_riffelboden(k, -2.57, 2.57)

	# Zweiteilige, nach innen geklappte Front.
	# Beide Blätter bleiben vollständig innerhalb des Containermaßes.
	for oben: int in 2:
		var y := 2.385 if oben == 1 else 0.208
		var winkel := -6.0 if oben == 1 else 3.0

		k.push(Vector3(0, y, -1.177), Vector3(winkel, 0, 0))
		_b(k, Vector3(0, 0, 0.541),
			Vector3(5.62, 0.014, 1.104), LACK)

		for i: int in 8:
			var x := -2.72 + i * 0.777
			_b(k, Vector3(x, -0.012 if oben == 1 else 0.012, 0.535),
				Vector3(0.055, 0.039, 1.09), BRAUN)

		_b(k, Vector3(0, 0, 1.065),
			Vector3(5.65, 0.061, 0.061), GRUND, 0.005)
		k.pop()

		for i: int in 8:
			var x := -2.625 + i * 0.75
			_rad(k, Vector3(x, y, -1.185),
				Vector3.RIGHT, 0.044, 0.34, STAHL, 8)
			_b(k, Vector3(x, y + (0.042 if oben == 1 else -0.042), -1.196),
				Vector3(0.24, 0.107, 0.047), EISEN)

	for x: float in [-2.714, 2.714]:
		_stab(k, Vector3(x, 1.823, -1.215),
			Vector3(x, 2.469, -0.345), 0.021, STAHL)
		_stab(k, Vector3(x, 1.823, -1.215),
			Vector3(x, 2.167, -0.752), 0.035, DUNKEL)

	# Arbeitstisch, Unterzüge und Schubladen.
	for x: float in [-2.43, -1.19, 0.23, 1.12]:
		for z: float in [0.418, 1.078]:
			_b(k, Vector3(x, 0.597, z),
				Vector3(0.072, 0.918, 0.072), EISEN, 0.004)

	_b(k, Vector3(-0.65, 1.04, 0.764),
		Vector3(3.83, 0.078, 0.842), STAHL, 0.009)
	_b(k, Vector3(-0.65, 0.963, 0.421),
		Vector3(3.77, 0.105, 0.084), BRAUN)

	for i: int in 3:
		var y := 0.355 + i * 0.203
		_b(k, Vector3(-1.81, y, 0.76),
			Vector3(1.18, 0.19, 0.63), GRUND, 0.005)
		_b(k, Vector3(-1.81, y, 0.438),
			Vector3(1.165, 0.18, 0.023), LACK)
		_b(k, Vector3(-1.81, y, 0.414),
			Vector3(0.247, 0.031, 0.038), STAHL, 0.004)

	_b(k, Vector3(-1.81, 0.246, 0.75),
		Vector3(1.27, 0.066, 0.741), EISEN)

	# Werkzeugwand mit ausgesägten Schlüsselsilhouetten.
	_b(k, Vector3(-0.65, 1.666, 1.184),
		Vector3(3.67, 1.104, 0.06), BRAUN, 0.009)

	for i: int in 7:
		var x := -2.105 + i * 0.465
		var y := 1.723 + 0.071 * (i % 2)
		k.push(Vector3(x, y, 1.151),
			Vector3(0, 0, -13.0 + i * 3.5))
		_profil(k, Vector3.ZERO, PackedVector2Array([
			Vector2(-0.048, -0.241),
			Vector2(0.048, -0.241),
			Vector2(0.031, 0.106),
			Vector2(0.093, 0.166),
			Vector2(0.079, 0.243),
			Vector2(0.037, 0.227),
			Vector2(0.031, 0.173),
			Vector2(-0.031, 0.173),
			Vector2(-0.037, 0.227),
			Vector2(-0.079, 0.243),
			Vector2(-0.093, 0.166),
			Vector2(-0.031, 0.106),
		]), 0.014, SCHWARZ)

		if i == 1 or i == 4:
			_b(k, Vector3(0, -0.057, -0.014),
				Vector3(0.043, 0.331, 0.037), STAHL, 0.004)
			_rad(k, Vector3(0, 0.122, -0.015),
				Vector3.FORWARD, 0.068, 0.036, EISEN, 8)
		k.pop()

	# Schraubstock.
	_rad(k, Vector3(0.65, 1.095, 0.57), Vector3.UP,
		0.158, 0.052, EISEN, 12)
	_b(k, Vector3(0.65, 1.174, 0.57),
		Vector3(0.276, 0.135, 0.197), BLAU, 0.011)
	for x: float in [0.544, 0.753]:
		_b(k, Vector3(x, 1.251, 0.568),
			Vector3(0.069, 0.094, 0.216), STAHL, 0.006)
	_stab(k, Vector3(0.694, 1.163, 0.57),
		Vector3(0.952, 1.163, 0.57), 0.029, STAHL)
	_stab(k, Vector3(0.934, 1.063, 0.57),
		Vector3(0.934, 1.27, 0.57), 0.012, EISEN)

	# Zwei Gasflaschen mit gemeinsamer Wandhalterung.
	_b(k, Vector3(1.987, 0.199, 0.86),
		Vector3(1.182, 0.106, 0.695), DUNKEL, 0.009)

	for i: int in 2:
		var x := 1.716 + 0.518 * i
		k.push(Vector3(x, 0.236, 0.846))
		_stoff(k, ROT if i == 0 else OCKER)
		k.lathe(PackedVector2Array([
			Vector2(0, 0),
			Vector2(0.156, 0),
			Vector2(0.19, 0.054),
			Vector2(0.19, 1.102),
			Vector2(0.169, 1.184),
			Vector2(0.094, 1.256),
			Vector2(0.058, 1.277),
			Vector2(0.046, 1.277),
			Vector2(0.081, 1.24),
			Vector2(0.155, 1.17),
			Vector2(0.176, 1.10),
			Vector2(0.176, 0.062),
			Vector2(0.147, 0.015),
			Vector2(0, 0.015),
		]), 14)
		_rad(k, Vector3(0, 1.302, 0), Vector3.UP,
			0.061, 0.087, MESSING, 10)
		_ring(k, Vector3(0, 1.35, 0), Vector3.UP,
			0.068, 0.012, ROT, 10, 5)
		_stab(k, Vector3(-0.074, 1.345, 0),
			Vector3(0.074, 1.345, 0), 0.011, STAHL, 6)

		for y: float in [0.35, 0.893]:
			_rohr(k, Vector3(0, y, 0), Vector3(0, y + 0.055, 0),
				0.202, 0.021, EISEN, 12)
			_b(k, Vector3(0, y + 0.027, 0.265),
				Vector3(0.125, 0.06, 0.219), EISEN)
		k.pop()

	_schlauch(k, PackedVector3Array([
		Vector3(1.716, 1.54, 0.846),
		Vector3(1.49, 1.57, 0.682),
		Vector3(1.363, 1.29, 0.477),
		Vector3(1.257, 1.055, 0.544),
	]), 0.019)

	_deckenlampe(k, Vector3(-0.35, 2.441, 0.385))
	_flicken(k, Vector3(1.24, 1.52, 1.221),
		0.635, 0.48, GRUND, Vector3(0, 180, 0))
	_flicken(k, Vector3(1.934, 0.725, 1.221),
		0.476, 0.303, STAHL, Vector3(0, 180, 0))
	_schild(k, Vector3(-1.87, 2.493, -1.287), "HBS-07", 0.068)


# ---------------------------------------------------------------------------
# Messstand
# ---------------------------------------------------------------------------

static func _monitor(
	k: MeshKit, p: Vector3,
	w: float, h: float, phase: int
) -> void:
	k.push(p)
	_b(k, Vector3.ZERO, Vector3(w, h, 0.14), DUNKEL, 0.012)
	_b(k, Vector3(0, 0, -0.071),
		Vector3(w - 0.058, h - 0.055, 0.014), BILD)

	k.mat(GRUEN, 0.08, 0.4, 0.4)
	for i: int in 5:
		var l := (w - 0.112) * (0.36 + 0.11 * ((i + phase) % 6))
		k.box(Vector3(l, 0.009, 0.014), 0.0,
			Vector3(-w * 0.5 + 0.056 + l * 0.5,
				h * 0.29 - i * h * 0.137, -0.080))

	for i: int in 3:
		_rad(k, Vector3(w * 0.5 - 0.115 + i * 0.034,
			-h * 0.5 + 0.015, -0.076),
			Vector3.FORWARD, 0.01, 0.019,
			MESSING if i == phase % 3 else STAHL, 6)
	k.pop()


static func _instrumente(k: MeshKit) -> void:
	_skelett(k, 6.0, 2.6, BRAUN)
	_dach(k, 6.0, 2.6, GRUND)
	_seitenwand(k, 6.0, 2.6, 1.0, BRAUN, 12)
	_seitenwand(k, 6.0, 2.6, -1.0, GRUND, 12)
	_stirnwand(k, 3.0, 2.6, ROST)

	# Die Stirnseite bei -X bleibt offen.
	_warnband(k, Vector3(-2.951, 2.49, 0),
		2.14, 0.078, 18, Vector3(0, 90, 0))

	for d: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, d * 1.18),
			Vector3(0, 0 if d > 0 else 180, 0))

		for x: float in [-2.37, -0.79, 0.79, 2.37]:
			_b(k, Vector3(x, 1.278, -0.054),
				Vector3(0.068, 2.28, 0.144), EISEN, 0.004)

		for y: float in [0.56, 1.026, 1.602, 2.166]:
			_b(k, Vector3(0, y, -0.237),
				Vector3(4.935, 0.046, 0.474), STAHL, 0.003)
			_b(k, Vector3(0, y + 0.025, -0.49),
				Vector3(4.95, 0.077, 0.032), OCKER, 0.003)

		for i: int in 3:
			var x := -1.58 + 1.58 * i
			_monitor(k, Vector3(x, 1.32, -0.392),
				1.332, 0.52, i + (1 if d > 0 else 0))

			_b(k, Vector3(x, 1.884, -0.260),
				Vector3(1.314, 0.494, 0.378), BRAUN, 0.008)
			_b(k, Vector3(x, 1.884, -0.460),
				Vector3(1.275, 0.472, 0.030), DUNKEL, 0.004)

			for j: int in 3:
				var px := x - 0.416 + 0.416 * j
				_rad(k, Vector3(px, 1.968, -0.478),
					Vector3.FORWARD, 0.126, 0.026, SCHWARZ, 12)
				_rad(k, Vector3(px, 1.968, -0.491),
					Vector3.FORWARD, 0.108, 0.012, BILD, 12)

				k.mat(GRUEN, 0.05, 0.4, 0.4)
				k.push(Vector3(px, 1.965, -0.499),
					Vector3(0, 0, -48 + 23 * ((i + j) % 5)))
				k.box(Vector3(0.009, 0.083, 0.008), 0.0,
					Vector3(0, 0.035, 0))
				k.pop()

				_rad(k, Vector3(px, 1.77, -0.49),
					Vector3.FORWARD, 0.04, 0.048, STAHL, 8)

			_b(k, Vector3(x, 0.793, -0.254),
				Vector3(1.32, 0.396, 0.398), GRUND, 0.009)

			for j: int in 4:
				_b(k, Vector3(x, 0.702 + j * 0.057, -0.459),
					Vector3(1.091, 0.019, 0.024), SCHWARZ, 0.003)

		k.pop()

	# Klappsitz am geschlossenen Ende.
	_b(k, Vector3(2.831, 0.905, 0),
		Vector3(0.153, 0.96, 0.644), EISEN, 0.008)
	_b(k, Vector3(2.741, 1.046, 0),
		Vector3(0.076, 0.59, 0.574), GUMMI, 0.022)
	_b(k, Vector3(2.503, 0.65, 0),
		Vector3(0.583, 0.119, 0.603), GUMMI, 0.027)
	_rad(k, Vector3(2.748, 0.61, 0),
		Vector3.BACK, 0.061, 0.701, STAHL, 10)
	for z: float in [-0.264, 0.264]:
		_stab(k, Vector3(2.815, 0.334, z),
			Vector3(2.326, 0.62, z), 0.022, STAHL)

	# Außen eingelassene Lüftungskassetten.
	for x: float in [-1.74, 1.61]:
		_b(k, Vector3(x, 1.66, -1.248),
			Vector3(0.917, 0.628, 0.052), EISEN, 0.008)
		for j: int in 8:
			_b(k, Vector3(x, 1.433 + j * 0.066, -1.280),
				Vector3(0.826, 0.027, 0.028), STAHL, 0.0,
				Vector3(-18, 0, 0))

	# Geschraubte Kabeldurchführungen mit außenliegender Schlaufe.
	_b(k, Vector3(0, 0.818, -1.235),
		Vector3(0.73, 0.36, 0.052), DUNKEL)
	for x: float in [-0.226, 0.0, 0.226]:
		_rohr(k, Vector3(x, 0.82, -1.247),
			Vector3(x, 0.82, -1.296),
			0.078, 0.022, MESSING, 12)
		_rad(k, Vector3(x, 0.82, -1.268),
			Vector3.FORWARD, 0.06, 0.032, GUMMI, 10)

	_zettel(k, Vector3(0.076, 1.669, -1.226),
		"42", Vector3(0, 0, -7))
	_deckenlampe(k, Vector3(1.16, 2.44, 0))
	_schild(k, Vector3(0, 2.493, -1.287), "TKM-42", 0.065)


# ---------------------------------------------------------------------------
# Offene Mulde
# Teilweise abgerissene Plane aus gelochten, geschlossenen Stoffbahnen.
# ---------------------------------------------------------------------------

static func _offen(k: MeshKit) -> void:
	_skelett(k, 6.0, 1.6, ROST)
	_seitenwand(k, 6.0, 1.6, -1.0, BRAUN, 13)
	_seitenwand(k, 6.0, 1.6, 1.0, ROST, 13)
	_stirnwand(k, -3.0, 1.6, GRUND)
	_stirnwand(k, 3.0, 1.6, BRAUN, true)

	# Geflickter, fleckiger Muldenboden.
	for i: int in 9:
		var x := -2.48 + 0.612 * i
		var z := -0.69 + 0.46 * (i % 4)
		_b(k, Vector3(x, 0.15, z),
			Vector3(0.53, 0.012, 0.71), ROST if i % 2 == 0 else BRAUN,
			0.0, Vector3(0, -4.0 + i, 0))

	for i: int in 5:
		var x := -2.57 + 1.285 * i
		var knick := 0.09 if i == 3 else 0.0

		k.mat(STAHL, 0.8, 0.4)
		k.tube(PackedVector3Array([
			Vector3(x, 1.388, -1.215),
			Vector3(x, 1.513, -1.103),
			Vector3(x, 1.565, -0.57),
			Vector3(x + knick, 1.565 - knick, 0.06),
			Vector3(x, 1.558, 0.656),
			Vector3(x, 1.503, 1.112),
			Vector3(x, 1.387, 1.215),
		]), 0.026, 8, true)

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 1.416, d * 1.21),
				Vector3(0.116, 0.135, 0.084), EISEN)

	# Über den linken Spriegeln gespannte Restbahnen.
	for i: int in 3:
		var z := -0.695 + i * 0.686
		k.push(Vector3(-1.416, 1.571 - i * 0.001, z),
			Vector3(90, 0, 0))
		k.mat(PLANE, 0.03, 0.91)
		k.frame(
			MeshKit.round_rect(2.652, 0.70, 0.038, 3),
			MeshKit.round_rect(0.14 + 0.09 * i,
				0.085 + 0.04 * i, 0.032, 3),
			0.01
		)
		k.pop()

	# Gezackte, abgerissene Kante mit herunterhängendem Zipfel.
	_profil(k, Vector3(-0.11, 1.28, -0.39),
		PackedVector2Array([
			Vector2(-0.17, 0.292),
			Vector2(0.20, 0.285),
			Vector2(0.161, 0.08),
			Vector2(0.09, 0.132),
			Vector2(0.11, -0.18),
			Vector2(0.016, -0.105),
			Vector2(-0.04, -0.292),
			Vector2(-0.087, 0.026),
			Vector2(-0.151, -0.04),
		]), 0.012, PLANEFALTE, Vector3(0, 26, 0))

	for i: int in 4:
		_b(k, Vector3(-1.414, 1.575, -1.034 + i * 0.686),
			Vector3(2.661, 0.011, 0.027), PLANEFALTE)

	for d: float in [-1.0, 1.0]:
		for i: int in 6:
			var x := -2.49 + i * 0.996
			_b(k, Vector3(x, 0.343, d * 1.182),
				Vector3(0.128, 0.102, 0.069), EISEN)
			_ring(k, Vector3(x, 0.352, d * 1.121),
				Vector3.RIGHT, 0.069, 0.014, STAHL, 10, 5)

	_flicken(k, Vector3(-0.62, 0.75, -1.22),
		0.545, 0.407, GRUND)
	_schild(k, Vector3(1.93, 1.49, -1.285), "HBS-3", 0.055)


# ---------------------------------------------------------------------------
# Versiegelter Halbcontainer
# ---------------------------------------------------------------------------

static func _halb(k: MeshKit) -> void:
	_skelett(k, 3.0, 2.6, GRUND, false)
	_dach(k, 3.0, 2.6, BRAUN)
	_seitenwand(k, 3.0, 2.6, -1.0, LACK, 7)
	_stirnwand(k, -1.5, 2.6, ROST, true)
	_stirnwand(k, 1.5, 2.6, BRAUN)

	# Verschweißte Rückseite, kein zweiter Deckel dahinter.
	_b(k, Vector3(0, 1.3, 1.212),
		Vector3(2.754, 2.337, 0.014), GRUND)

	for x: float in [-1.335, 1.335]:
		_naht(k, Vector3(x, 0.158, 1.232),
			Vector3(x, 2.442, 1.232), 0.027, 24)
	for y: float in [0.158, 2.442]:
		_naht(k, Vector3(-1.34, y, 1.232),
			Vector3(1.34, y, 1.232), 0.027, 28)

	for i: int in 5:
		var x := -1.004 + i * 0.502
		_b(k, Vector3(x, 1.301, 1.224),
			Vector3(0.073, 2.295, 0.039), BRAUN, 0.004)

	_holm(k, Vector3(-1.317, 0.211, 1.25),
		Vector3(-0.055, 1.317, 1.25), 0.065, 0.041, EISEN)
	_holm(k, Vector3(-0.071, 1.309, 1.25),
		Vector3(1.32, 2.388, 1.25), 0.065, 0.041, EISEN)

	_flicken(k, Vector3(0.746, 1.783, 1.221),
		0.606, 0.391, ROST, Vector3(0, 180, 0))
	_flicken(k, Vector3(-0.665, 0.766, -1.221),
		0.458, 0.349, STAHL)

	# Angeschweißte Abdeckkappen anstelle oberer Twistlock-Güsse.
	for x: float in [-1.41, 1.41]:
		for z: float in [-1.22, 1.22]:
			_b(k, Vector3(x, 2.579, z),
				Vector3(0.174, 0.042, 0.152), ROST, 0.005)

	_warnband(k, Vector3(0, 2.493, -1.286), 2.26, 0.085, 19)
	_schild(k, Vector3(0.429, 1.312, -1.221), "KALVARI", 0.095)
	_zettel(k, Vector3(-0.892, 1.753, -1.221),
		"08", Vector3(0, 0, 8))


# ---------------------------------------------------------------------------
# Stasezelle
# Der zentrale Würfel reicht von -0.6 bis +0.6 in X/Z und 0.2 bis 1.4 in Y.
# ---------------------------------------------------------------------------

static func _stasebox(k: MeshKit) -> void:
	var a := 0.704

	# Zwölf offene Stahlrohre mit realer Innenwand.
	for x: float in [-a, a]:
		for z: float in [-a, a]:
			_rohr(k, Vector3(x, 0.085, z),
				Vector3(x, 1.515, z), 0.053, 0.009, LACK, 10)

	for y: float in [0.096, 1.504]:
		for d: float in [-1.0, 1.0]:
			_rohr(k, Vector3(-0.711, y, d * a),
				Vector3(0.711, y, d * a), 0.052, 0.009, BRAUN)
			_rohr(k, Vector3(d * a, y, -0.711),
				Vector3(d * a, y, 0.711), 0.052, 0.009, EISEN)

	for x: float in [-a, a]:
		for z: float in [-a, a]:
			for y: float in [0.096, 1.504]:
				var p := Vector3(x, y, z)
				_kugel(k, p, 0.096, DUNKEL, 12, 6)
				_ring(k, p, Vector3.UP, 0.086, 0.01, MESSING, 12, 5)

				var innen := Vector3(-x, 0.8 - y, -z).normalized()
				k.mat(FELD, 0.15, 0.23, 0.4)
				k.push_dir(p + innen * 0.085, innen)
				k.cyl(0.037, 0.024, 8, 0.0)
				k.pop()

	# Bedienplatte an der linken vorderen Säule.
	_b(k, Vector3(-0.688, 0.829, -0.729),
		Vector3(0.154, 0.486, 0.116), BRAUN, 0.012)
	_b(k, Vector3(-0.685, 0.911, -0.786),
		Vector3(0.129, 0.188, 0.018), BILD)

	for i: int in 3:
		k.mat(FELD, 0.12, 0.35, 0.4)
		k.box(Vector3(0.085 - 0.013 * i, 0.012, 0.008),
			0.0, Vector3(-0.69, 0.955 - i * 0.044, -0.795))

	for y: float in [0.705, 0.769]:
		_rad(k, Vector3(-0.686, y, -0.787),
			Vector3.FORWARD, 0.021, 0.026,
			ROT if y < 0.73 else MESSING, 8)

	_b(k, Vector3(0.255, 0.112, -0.739),
		Vector3(0.391, 0.108, 0.061), EISEN, 0.005)
	_schild(k, Vector3(0.255, 0.112, -0.771),
		"TKM-16", 0.052)

	# Anschlussleitung bleibt vor dem freien Innenraum.
	_schlauch(k, PackedVector3Array([
		Vector3(-0.692, 0.624, -0.724),
		Vector3(-0.677, 0.512, -0.748),
		Vector3(-0.558, 0.29, -0.762),
		Vector3(-0.332, 0.168, -0.748),
		Vector3(-0.228, 0.105, -0.705),
	]), 0.019)

	_rad(k, Vector3(-0.226, 0.112, -0.729),
		Vector3.FORWARD, 0.047, 0.083, MESSING, 10)
	_rohr(k, Vector3(-0.226, 0.112, -0.754),
		Vector3(-0.226, 0.112, -0.797), 0.039, 0.009, GUMMI)


# ---------------------------------------------------------------------------
# Stasecontainer
# Der Wartungsgang liegt vor den Spulenverteilern an der Fensterseite.
# ---------------------------------------------------------------------------

static func _stasecontainer(k: MeshKit) -> void:
	_skelett(k, 6.0, 2.6, GRUND)
	_dach(k, 6.0, 2.6, ROST)
	_stirnwand(k, 3.0, 2.6, BRAUN)

	# Frontklappe an der Stirnseite -X.
	k.push(Vector3(-2.905, 0, 0), Vector3(0, 90, 0))
	_b(k, Vector3(0, 1.3, 0),
		Vector3(2.355, 2.34, 0.014), LACK)

	for x: float in [-0.99, -0.49, 0.0, 0.49, 0.99]:
		_b(k, Vector3(x, 1.3, -0.021),
			Vector3(0.071, 2.315, 0.051), BRAUN, 0.004)

	for i: int in 3:
		var y := 0.49 + i * 0.812
		_b(k, Vector3(0, y, -0.028),
			Vector3(2.309, 0.104, 0.069), EISEN, 0.006)
		_rad(k, Vector3(0.734, y, -0.066),
			Vector3.FORWARD, 0.075, 0.047, MESSING, 10)
		_b(k, Vector3(0.85, y, -0.078),
			Vector3(0.442, 0.045, 0.029), STAHL, 0.004,
			Vector3(0, 0, 8 if i == 1 else 0))
	k.pop()

	# Die äußeren Spulen sitzen in der zurückgesetzten Wand.
	_b(k, Vector3(0, 1.30, 1.046),
		Vector3(5.76, 2.361, 0.014), BRAUN)

	for x: float in [-2.814, 2.814]:
		_b(k, Vector3(x, 1.3, 1.134),
			Vector3(0.106, 2.382, 0.217), GRUND)

	for y: float in [0.21, 1.30, 2.39]:
		_b(k, Vector3(0, y, 1.124),
			Vector3(5.734, 0.092, 0.183), EISEN)

	for i: int in 8:
		var x := -2.45 + 0.7 * i
		for j: int in 2:
			var y := 0.775 + j * 1.04
			var p := Vector3(x, y, 1.112)
			_rad(k, p, Vector3.BACK, 0.233, 0.157, DUNKEL, 12)
			_rohr(k, Vector3(x, y, 1.147),
				Vector3(x, y, 1.261),
				0.261, 0.045, KUPFER, 12)
			_rohr(k, Vector3(x, y, 1.238),
				Vector3(x, y, 1.289),
				0.273, 0.031, MESSING, 12)

			k.mat(FELD, 0.16, 0.28, 0.36)
			k.push_dir(Vector3(x, y, 1.193), Vector3.BACK)
			k.cyl(0.119, 0.024, 10, 0.0)
			k.pop()

		_b(k, Vector3(x, 1.294, 1.171),
			Vector3(0.112, 1.027, 0.068), GRUND)

	# Sichtfenster mit durchgehendem Ausschnitt und 4-mm-Glasschale.
	_rahmen(k, Vector3(0, 1.30, -1.204),
		Vector2(5.74, 2.348), Vector2(4.822, 1.308),
		0.014, BRAUN, Vector3.ZERO, 0.065, 3)
	_rahmen(k, Vector3(0, 1.30, -1.224),
		Vector2(4.99, 1.472), Vector2(4.756, 1.26),
		0.055, EISEN, Vector3.ZERO, 0.052, 3)

	for i: int in 4:
		var x := -1.80 + 1.2 * i
		_b(k, Vector3(x, 1.301, -1.218),
			Vector3(1.213, 1.303, 0.004), GLAS)

	for i: int in 5:
		_b(k, Vector3(-2.4 + i * 1.2, 1.3, -1.228),
			Vector3(0.059, 1.347, 0.066), LACK, 0.005)

	# Laufrost und Handlauf des Wartungsgangs.
	for z: float in [-0.991, -0.39]:
		_b(k, Vector3(0, 0.22, z),
			Vector3(5.661, 0.153, 0.073), EISEN)

	for i: int in 28:
		_b(k, Vector3(-2.715 + i * 0.201, 0.293, -0.693),
			Vector3(0.144, 0.028, 0.711), STAHL)

	for i: int in 6:
		var x := -2.625 + i * 1.05
		_stab(k, Vector3(x, 0.22, -0.39),
			Vector3(x, 1.18, -0.39), 0.022, OCKER)
	_stab(k, Vector3(-2.658, 1.165, -0.39),
		Vector3(2.658, 1.165, -0.39), 0.032, GELB)

	_warnband(k, Vector3(0, 0.427, -1.215), 4.65, 0.114, 24)
	_schild(k, Vector3(-1.735, 2.234, -1.215), "VEKTRA", 0.11)


# ---------------------------------------------------------------------------
# Paletten und Kisten
# ---------------------------------------------------------------------------

static func _palette(k: MeshKit, w: float, t: float) -> void:
	for i: int in 3:
		var x := (i - 1) * (w * 0.5 - 0.078)
		_b(k, Vector3(x, 0.013, 0),
			Vector3(0.156, 0.026, t), HOLZDUNKEL, 0.003)

		for j: int in 3:
			var z := (j - 1) * (t * 0.5 - 0.073)
			_b(k, Vector3(x, 0.065, z),
				Vector3(0.143, 0.094, 0.146),
				HOLZ if (i + j) % 2 == 0 else HOLZHELL, 0.003)

		_b(k, Vector3(x, 0.117, 0),
			Vector3(0.144, 0.029, t - 0.012), HOLZ)

	var zahl := maxi(5, ceili(t / 0.15))
	var schritt := t / float(zahl)
	for i: int in zahl:
		var z := -t * 0.5 + schritt * (i + 0.5)
		_b(k, Vector3(0, 0.139, z),
			Vector3(w, 0.029, schritt - 0.013),
			HOLZHELL if i % 3 == 0 else HOLZ, 0.002)


## Sechs dünne Wände, Eckleisten und zwei Deckelbänder.
static func _kiste(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, offen := false, holz := false
) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z
	var rand := HOLZDUNKEL if holz else EISEN

	k.push(p)
	_b(k, Vector3(0, 0.008, 0), Vector3(w, 0.016, t), c)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * (w * 0.5 - 0.007), h * 0.5, 0),
			Vector3(0.014, h - 0.009, t - 0.008), c)

		if offen and d < 0.0:
			_profil(k, Vector3(0, 0, -t * 0.5 + 0.007),
				PackedVector2Array([
					Vector2(-w * 0.493, 0.006),
					Vector2(w * 0.493, 0.006),
					Vector2(w * 0.493, h * 0.97),
					Vector2(w * 0.26, h * 0.89),
					Vector2(w * 0.18, h * 0.52),
					Vector2(w * 0.075, h * 0.67),
					Vector2(-w * 0.03, h * 0.29),
					Vector2(-w * 0.23, h * 0.45),
					Vector2(-w * 0.32, h * 0.94),
					Vector2(-w * 0.493, h * 0.97),
				]), 0.014, c)
		else:
			_b(k, Vector3(0, h * 0.5, d * (t * 0.5 - 0.007)),
				Vector3(w - 0.012, h - 0.009, 0.014), c)

		for z: float in [-1.0, 1.0]:
			_b(k, Vector3(d * (w * 0.5 - 0.021),
				h * 0.5, z * (t * 0.5 - 0.019)),
				Vector3(0.047, h, 0.043), rand)

	if not offen:
		_b(k, Vector3(0, h - 0.008, 0),
			Vector3(w - 0.003, 0.016, t - 0.003), c)
	else:
		_b(k, Vector3(-w * 0.341, h - 0.009, 0),
			Vector3(w * 0.314, 0.018, t - 0.006), c)
		_b(k, Vector3(w * 0.344, h - 0.042, 0.01),
			Vector3(w * 0.312, 0.018, t - 0.034), c,
			0.0, Vector3(0, 0, 13))

	for d: float in [-1.0, 1.0]:
		var y := 0.049 if d < 0 else h - 0.049
		if not offen or d < 0.0:
			_b(k, Vector3(0, y, -t * 0.5 - 0.002),
				Vector3(w - 0.012, 0.051, 0.017), rand)
		_b(k, Vector3(0, y, t * 0.5 + 0.002),
			Vector3(w - 0.012, 0.051, 0.017), rand)

	if holz:
		for i: int in 3:
			_b(k, Vector3(-w * 0.25 + i * w * 0.25, h * 0.5,
				t * 0.5 + 0.001),
				Vector3(0.013, h - 0.09, 0.014), HOLZDUNKEL)

	k.pop()


## Umlaufendes Band in einer YZ-Ebene.
static func _gurt(
	k: MeshKit, x: float, unten: float, oben: float,
	z0: float, z1: float, breite: float, c: Color
) -> void:
	for z: float in [z0, z1]:
		_b(k, Vector3(x, (unten + oben) * 0.5, z),
			Vector3(breite, oben - unten + 0.009, 0.012), c)

	for y: float in [unten, oben]:
		_b(k, Vector3(x, y, (z0 + z1) * 0.5),
			Vector3(breite, 0.012, z1 - z0 + 0.012), c)


static func _ratsche(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_b(k, Vector3.ZERO, Vector3(0.119, 0.144, 0.027), EISEN, 0.004)

	for x: float in [-0.049, 0.049]:
		_b(k, Vector3(x, 0, -0.025),
			Vector3(0.018, 0.122, 0.044), STAHL, 0.002)

	_rad(k, Vector3(0, -0.029, -0.035),
		Vector3.RIGHT, 0.024, 0.133, MESSING, 8)

	_b(k, Vector3(0, 0.025, -0.048),
		Vector3(0.084, 0.082, 0.016), GELB, 0.002,
		Vector3(-12, 0, 0))
	k.pop()


static func _palette_folie(k: MeshKit) -> void:
	_palette(k, 1.2, 0.8)

	for i: int in 3:
		_kiste(k, Vector3(0, 0.147 + i * 0.41, 0),
			Vector3(1.118, 0.417, 0.712),
			HOLZ if i == 1 else HOLZHELL, false, true)

	# Einzelne Folienbahnen mit 4 mm Wandstärke.
	# Verjüngungen und Falten wechseln von Bahn zu Bahn.
	for i: int in 7:
		var y := 0.241 + 0.171 * i
		var dx := 0.002 * (i % 3)
		var dz := 0.002 * ((i + 1) % 3)
		var w := 1.133 + dx
		var t := 0.738 + dz

		k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
		k.mat(FOLIE if i % 2 == 0 else FOLIENRAND, 0.04, 0.25)
		k.frame(
			MeshKit.round_rect(w, t, 0.019, 2),
			MeshKit.round_rect(w - 0.008, t - 0.008, 0.015, 2),
			0.184
		)
		k.pop()

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(0, y + 0.044, d * (t * 0.5 - 0.001)),
				Vector3(1.099, 0.012, 0.009), FOLIENRAND,
				0.0, Vector3(0, 0, -1.7 + 0.54 * i))

	# Untergelegte Kantenschoner verbinden Folie und Kisten.
	for x: float in [-0.537, 0.537]:
		for z: float in [-0.351, 0.351]:
			_b(k, Vector3(x, 0.763, z),
				Vector3(0.047, 1.222, 0.036), BAND)

	_b(k, Vector3(0, 1.378, 0),
		Vector3(1.126, 0.009, 0.737), FOLIE)

	for x: float in [-0.345, 0.345]:
		_gurt(k, x, 0.077, 1.394, -0.376, 0.376, 0.039, SCHWARZ)
		_b(k, Vector3(x, 1.384, 0),
			Vector3(0.046, 0.022, 0.735), BAND)
		_b(k, Vector3(x, 0.791, -0.383),
			Vector3(0.061, 0.079, 0.017), STAHL)

	_zettel(k, Vector3(0.08, 1.02, -0.376),
		"37", Vector3(0, 0, -5))


# ---------------------------------------------------------------------------
# Fasspalette
# ---------------------------------------------------------------------------

static func _fass(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)
	_stoff(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.277, 0),
		Vector2(0.298, 0.026),
		Vector2(0.299, 0.116),
		Vector2(0.305, 0.236),
		Vector2(0.308, 0.681),
		Vector2(0.299, 0.89),
		Vector2(0.296, 1.004),
		Vector2(0.274, 1.026),
		Vector2(0, 1.026),
		Vector2(0, 1.014),
		Vector2(0.267, 1.014),
		Vector2(0.284, 0.997),
		Vector2(0.287, 0.89),
		Vector2(0.296, 0.681),
		Vector2(0.293, 0.236),
		Vector2(0.287, 0.116),
		Vector2(0.286, 0.033),
		Vector2(0.269, 0.012),
		Vector2(0, 0.012),
	]), 16)

	for y: float in [0.041, 0.325, 0.72, 0.994]:
		var r := 0.317 if y > 0.1 and y < 0.9 else 0.308
		_rohr(k, Vector3(0, y - 0.018, 0),
			Vector3(0, y + 0.018, 0),
			r, 0.021, EISEN if y < 0.1 or y > 0.9 else c, 16)

	_rad(k, Vector3(0.135, 1.031, 0.081),
		Vector3.UP, 0.054, 0.025, STAHL, 10)
	_rad(k, Vector3(0.135, 1.041, 0.081),
		Vector3.UP, 0.033, 0.018, MESSING, 6)

	if c == BLAU:
		# Ausgebesserter Streifen am alten blauen Fass.
		_b(k, Vector3(0, 0.54, -0.302),
			Vector3(0.171, 0.203, 0.017), ROST, 0.003)
		_b(k, Vector3(0.032, 0.633, -0.309),
			Vector3(0.127, 0.029, 0.015), STAHL)

	k.pop()


static func _fassbuendel(k: MeshKit) -> void:
	_palette(k, 1.4, 1.4)

	var farben: Array[Color] = [ROT, BLAU, BRAUN, GRUND]
	for i: int in 4:
		var x := -0.326 if i % 2 == 0 else 0.326
		var z := -0.326 if i < 2 else 0.326
		_fass(k, Vector3(x, 0.15, z), farben[i])

	# Umlaufender Gurt mit überstehenden Eckschonern.
	for y: float in [0.488, 0.867]:
		k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
		k.mat(SCHWARZ, 0.09, 0.72)
		k.frame(
			MeshKit.round_rect(1.295, 1.295, 0.32, 4),
			MeshKit.round_rect(1.269, 1.269, 0.307, 4),
			0.068
		)
		k.pop()

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(d * 0.326, y, -0.638),
				Vector3(0.081, 0.098, 0.025), BRAUN)

	_ratsche(k, Vector3(-0.326, 0.866, -0.65))
	_ratsche(k, Vector3(0.326, 0.488, -0.65))

	# Zwei senkrechte Spanngurte schließen die Palette mit ein.
	for x: float in [-0.326, 0.326]:
		_gurt(k, x, 0.113, 1.194, -0.644, 0.644, 0.043, OCKER)
		_b(k, Vector3(x, 1.181, 0),
			Vector3(0.069, 0.026, 1.207), BAND)

	_zettel(k, Vector3(-0.31, 0.659, -0.641),
		"12", Vector3(0, 0, 4))


# ---------------------------------------------------------------------------
# Gestapelte Kisten
# ---------------------------------------------------------------------------

static func _kistenstapel(k: MeshKit) -> void:
	# Zwei breite Holzkisten tragen die drei oberen Behälter.
	_kiste(k, Vector3(-0.397, 0, 0),
		Vector3(0.785, 0.684, 0.936), HOLZ, false, true)
	_kiste(k, Vector3(0.397, 0, 0),
		Vector3(0.785, 0.684, 0.936), HOLZHELL, false, true)

	_kiste(k, Vector3(-0.418, 0.676, 0.015),
		Vector3(0.747, 0.555, 0.896), BRAUN)
	_kiste(k, Vector3(0.374, 0.676, -0.018),
		Vector3(0.815, 0.555, 0.876), GRUND)

	_kiste(k, Vector3(0.008, 1.223, 0.016),
		Vector3(1.475, 0.577, 0.851), HOLZHELL, true, true)

	# Herausgebrochene Bretter liegen schief über dem Kistenrand.
	_b(k, Vector3(-0.067, 1.586, -0.352),
		Vector3(0.562, 0.064, 0.063), HOLZDUNKEL, 0.003,
		Vector3(0, -8, 16))
	_b(k, Vector3(0.329, 1.608, -0.259),
		Vector3(0.406, 0.076, 0.065), HOLZ, 0.003,
		Vector3(-13, 19, -24))

	# Gebündelte Ersatzrohre im aufgebrochenen Behälter.
	for i: int in 4:
		_rohr(k, Vector3(-0.596, 1.326, -0.239 + i * 0.153),
			Vector3(0.596, 1.326, -0.239 + i * 0.153),
			0.076, 0.011, STAHL, 10)
		_b(k, Vector3(0, 1.259, -0.239 + i * 0.153),
			Vector3(0.992, 0.052, 0.076), HOLZDUNKEL)

	for x: float in [-0.559, 0.555]:
		_gurt(k, x, 0.033, 1.792, -0.477, 0.477, 0.045, SCHWARZ)
		_b(k, Vector3(x, 1.503, -0.438),
			Vector3(0.064, 0.549, 0.085), BAND)
		_b(k, Vector3(x, 1.49, 0.457),
			Vector3(0.066, 0.562, 0.055), BAND)
		_b(k, Vector3(x, 0.957, 0.448),
			Vector3(0.066, 0.554, 0.07), BAND)

	_ratsche(k, Vector3(-0.559, 0.412, -0.48))
	_zettel(k, Vector3(0.332, 0.968, -0.467),
		"51", Vector3(0, 0, -6))
	_schild(k, Vector3(-0.363, 0.901, -0.444),
		"TKM", 0.058)


# ---------------------------------------------------------------------------
# Verpackungsstation
# Freier Drehteller, Schlittenmast und mehrteiliger Umreifungsbogen.
# ---------------------------------------------------------------------------

static func _schutzgitter(
	k: MeshKit, p: Vector3, w: float, h: float,
	rot := Vector3.ZERO
) -> void:
	k.push(p, rot)

	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * (w * 0.5 - 0.018), h * 0.5, 0),
			Vector3(0.036, h, 0.036), GELB, 0.004)
		_b(k, Vector3(0, h * (0.5 + 0.47 * d), 0),
			Vector3(w, 0.04, 0.041), GELB, 0.004)

	var zahl := maxi(4, ceili(w / 0.085))
	for i: int in zahl - 1:
		var x := -w * 0.5 + w * float(i + 1) / float(zahl)
		_stab(k, Vector3(x, 0.014, 0),
			Vector3(x, h - 0.014, 0), 0.007, EISEN, 6)

	for j: int in 4:
		var y := h * float(j + 1) / 5.0
		_stab(k, Vector3(-w * 0.5 + 0.01, y, 0.007),
			Vector3(w * 0.5 - 0.01, y, 0.007),
			0.007, STAHL, 6)
	k.pop()


static func _verpackungsstation(k: MeshKit) -> void:
	# Grundrahmen und vier Füße.
	for x: float in [-0.985, 0.985]:
		for z: float in [-0.689, 0.689]:
			_b(k, Vector3(x, 0.045, z),
				Vector3(0.23, 0.09, 0.222), DUNKEL, 0.008)

	for z: float in [-0.666, 0.666]:
		_b(k, Vector3(0, 0.122, z),
			Vector3(2.12, 0.143, 0.118), BRAUN, 0.01)

	for x: float in [-0.965, -0.313, 0.369, 0.965]:
		_b(k, Vector3(x, 0.122, 0),
			Vector3(0.125, 0.127, 1.39), EISEN, 0.006)

	_b(k, Vector3(0, 0.186, 0),
		Vector3(2.122, 0.014, 1.456), GRUND)

	# Drehteller mit aufgesetztem Zahnkranz.
	_rad(k, Vector3(0, 0.221, -0.015),
		Vector3.UP, 0.58, 0.081, DUNKEL, 28, 0.006)
	_rohr(k, Vector3(0, 0.218, -0.015),
		Vector3(0, 0.279, -0.015), 0.656, 0.092, STAHL, 32)
	_rad(k, Vector3(0, 0.287, -0.015),
		Vector3.UP, 0.7, 0.036, EISEN, 36, 0.005)

	for i: int in 24:
		k.push(Vector3(0, 0, -0.015), Vector3(0, i * 15, 0))
		_b(k, Vector3(0, 0.246, 0.661),
			Vector3(0.065, 0.041, 0.045), STAHL)
		k.pop()

	# Geschweißter Folienmast.
	for z: float in [0.205, 0.475]:
		_b(k, Vector3(-0.923, 1.055, z),
			Vector3(0.106, 1.77, 0.083), LACK, 0.009)

	for y: float in [0.319, 1.865]:
		_b(k, Vector3(-0.922, y, 0.34),
			Vector3(0.138, 0.105, 0.361), BRAUN, 0.007)

	_stab(k, Vector3(-0.91, 0.303, 0.336),
		Vector3(-0.91, 1.896, 0.336), 0.026, STAHL)

	_b(k, Vector3(-0.918, 1.087, 0.278),
		Vector3(0.188, 0.493, 0.468), GRUND, 0.012)

	for y: float in [0.683, 1.49]:
		_b(k, Vector3(-0.919, y, 0.045),
			Vector3(0.187, 0.073, 0.46), EISEN, 0.005)
		_b(k, Vector3(-0.919, (y + 1.087) * 0.5, 0.213),
			Vector3(0.129, absf(y - 1.087) + 0.04, 0.068), BRAUN)

	_stab(k, Vector3(-0.916, 0.661, -0.113),
		Vector3(-0.916, 1.513, -0.113), 0.036, STAHL)

	_rohr(k, Vector3(-0.916, 0.727, -0.113),
		Vector3(-0.916, 1.449, -0.113),
		0.141, 0.114, FOLIE, 22)

	for i: int in 5:
		var y := 0.765 + i * 0.157
		_rohr(k, Vector3(-0.916, y, -0.113),
			Vector3(-0.916, y + 0.021, -0.113),
			0.145, 0.011, FOLIENRAND, 18)

	# Umreifungsbogen mit freier Durchfahrt über dem Teller.
	for x: float in [-0.768, 0.768]:
		_b(k, Vector3(x, 1.065, 0.584),
			Vector3(0.096, 1.813, 0.119), LACK, 0.009)
		_b(k, Vector3(x, 1.074, 0.522),
			Vector3(0.041, 1.7, 0.023), STAHL)
		_b(k, Vector3(x, 1.896, 0.585),
			Vector3(0.151, 0.142, 0.142), EISEN, 0.009)

	_b(k, Vector3(0, 1.935, 0.584),
		Vector3(1.63, 0.13, 0.121), LACK, 0.009)
	_b(k, Vector3(0, 1.874, 0.519),
		Vector3(1.51, 0.042, 0.027), STAHL)

	_warnband(k, Vector3(0, 1.935, 0.517), 1.406, 0.067, 14)

	# Bedienkasten auf dem rechten Ausleger.
	_b(k, Vector3(0.916, 0.876, -0.115),
		Vector3(0.293, 1.401, 0.48), BRAUN, 0.015)
	_b(k, Vector3(0.914, 1.349, -0.385),
		Vector3(0.335, 0.437, 0.107), LACK, 0.012)
	_b(k, Vector3(0.914, 1.403, -0.44),
		Vector3(0.262, 0.147, 0.018), BILD)

	for i: int in 3:
		k.mat(GRUEN, 0.06, 0.4, 0.4)
		k.box(Vector3(0.174 - 0.032 * i, 0.012, 0.009),
			0.0, Vector3(0.898, 1.44 - i * 0.038, -0.449))

	_rad(k, Vector3(0.856, 1.222, -0.453),
		Vector3.FORWARD, 0.065, 0.044, GELB, 14)
	_rad(k, Vector3(0.856, 1.222, -0.489),
		Vector3.FORWARD, 0.044, 0.047, ROT, 12, 0.004)
	_rad(k, Vector3(1.0, 1.222, -0.452),
		Vector3.FORWARD, 0.037, 0.042, SCHWARZ, 10)

	# Offene Wartungsklappe und sichtbare Leitungen.
	_b(k, Vector3(0.915, 0.712, -0.358),
		Vector3(0.254, 0.518, 0.014), SCHWARZ)

	for i: int in 3:
		var x := 0.842 + i * 0.069
		_schlauch(k, PackedVector3Array([
			Vector3(x, 0.945, -0.353),
			Vector3(x + 0.016, 0.83, -0.406),
			Vector3(x - 0.013, 0.636, -0.416),
			Vector3(x, 0.49, -0.354),
		]), 0.012, KUPFER if i == 1 else SCHLAUCH)

	_stab(k, Vector3(1.044, 0.434, -0.364),
		Vector3(1.044, 0.99, -0.364), 0.025, STAHL)

	k.push(Vector3(1.044, 0.712, -0.364), Vector3(0, -83, 0))
	_b(k, Vector3(-0.139, 0, 0),
		Vector3(0.291, 0.537, 0.014), GRUND)
	_b(k, Vector3(-0.237, 0.007, -0.009),
		Vector3(0.041, 0.158, 0.031), STAHL)
	k.pop()

	_schutzgitter(k, Vector3(-0.951, 0.178, -0.471),
		0.431, 0.744, Vector3(0, 90, 0))
	_schutzgitter(k, Vector3(0.941, 0.173, 0.396),
		0.532, 0.754, Vector3(0, 90, 0))

	_schild(k, Vector3(0.916, 1.052, -0.357), "HBS-9", 0.049)


# ---------------------------------------------------------------------------
# Frachtgabel
# Zwei geschlossene, nach vorne verjüngte Zinken auf geteiltem Querträger.
# ---------------------------------------------------------------------------

static func _frachtgabel(k: MeshKit) -> void:
	for x: float in [-0.456, 0.456]:
		# Umriss in Z/Y, Dicke entlang X.
		_profil(k, Vector3(x, 0, 0), PackedVector2Array([
			Vector2(-0.60, 0.0),
			Vector2(0.465, 0.0),
			Vector2(0.515, 0.043),
			Vector2(0.515, 0.746),
			Vector2(0.421, 0.746),
			Vector2(0.405, 0.147),
			Vector2(0.34, 0.105),
			Vector2(-0.526, 0.052),
			Vector2(-0.60, 0.027),
		]), 0.172, STAHL, Vector3(0, -90, 0), 0.006)

		_b(k, Vector3(x, 0.42, 0.419),
			Vector3(0.189, 0.57, 0.063), GRUND, 0.012)

		_b(k, Vector3(x, 0.106, 0.299),
			Vector3(0.19, 0.046, 0.238), BRAUN, 0.006)

		# Verstärkung am Zinkenknie.
		_profil(k, Vector3(x, 0, 0), PackedVector2Array([
			Vector2(0.169, 0.083),
			Vector2(0.444, 0.083),
			Vector2(0.445, 0.409),
			Vector2(0.396, 0.405),
		]), 0.071, EISEN, Vector3(0, -90, 0))

	for y: float in [0.234, 0.661]:
		_b(k, Vector3(0, y, 0.48),
			Vector3(1.6, 0.135, 0.135), LACK, 0.012)
		_b(k, Vector3(0, y, 0.405),
			Vector3(1.544, 0.068, 0.035), EISEN)

	# Ebene Montageplatte bei z = +0.6.
	_b(k, Vector3(0, 0.456, 0.567),
		Vector3(0.719, 0.696, 0.066), EISEN, 0.008)
	_b(k, Vector3(0, 0.456, 0.52),
		Vector3(0.637, 0.604, 0.041), BRAUN)

	for x: float in [-0.249, 0.249]:
		for y: float in [0.205, 0.707]:
			_schraube(k, Vector3(x, y, 0.491),
				Vector3.FORWARD, 0.027)

	# Klauen für die unteren Container-Eckbeschläge.
	for d: float in [-1.0, 1.0]:
		var x := d * 0.694
		_rad(k, Vector3(x, 0.716, 0.422),
			Vector3.RIGHT, 0.085, 0.151, DUNKEL, 12)

		k.mat(OCKER, 0.1, 0.72)
		k.tube(PackedVector3Array([
			Vector3(x, 0.667, 0.437),
			Vector3(x, 0.805, 0.402),
			Vector3(x, 0.868, 0.318),
			Vector3(x, 0.868, 0.181),
			Vector3(x, 0.814, 0.137),
			Vector3(x, 0.74, 0.143),
		]), 0.032, 8, true)

		_b(k, Vector3(x, 0.741, 0.145),
			Vector3(0.101, 0.074, 0.074), STAHL, 0.009)

		_stab(k, Vector3(d * 0.26, 0.374, 0.424),
			Vector3(d * 0.591, 0.633, 0.421),
			0.046, EISEN)
		_stab(k, Vector3(d * 0.53, 0.586, 0.421),
			Vector3(x, 0.72, 0.422), 0.026, ALU)

		for j: int in 2:
			var y := 0.432 + j * 0.058
			_schlauch(k, PackedVector3Array([
				Vector3(d * 0.231, y, 0.528),
				Vector3(d * 0.286, y - 0.041, 0.351),
				Vector3(d * 0.383, y - 0.098, 0.291),
				Vector3(d * 0.523, y - 0.016, 0.321),
				Vector3(d * 0.59, 0.643, 0.421),
			]), 0.014, GUMMI if j == 0 else SCHLAUCH)

		_b(k, Vector3(d * 0.384, 0.361, 0.295),
			Vector3(0.059, 0.119, 0.043), BAND)

	_warnband(k, Vector3(0, 0.665, 0.386), 0.659, 0.067, 7)
	_schild(k, Vector3(0, 0.231, 0.386), "TKM-8", 0.057)


# ---------------------------------------------------------------------------
# Verzurrgestelle
# ---------------------------------------------------------------------------

static func _twistlock(k: MeshKit, p: Vector3, kurz: bool) -> void:
	k.push(p)

	_b(k, Vector3(0, 0.096, 0),
		Vector3(0.285, 0.192, 0.256), BRAUN, 0.012)

	_b(k, Vector3(0, 0.196, 0),
		Vector3(0.29, 0.045, 0.268), STAHL, 0.006)

	_rad(k, Vector3(0, 0.241, 0),
		Vector3.UP, 0.101, 0.081, EISEN, 12, 0.005)
	_rad(k, Vector3(0, 0.322, 0),
		Vector3.UP, 0.048, 0.107, STAHL, 10)
	_b(k, Vector3(0, 0.388, 0),
		Vector3(0.169, 0.071, 0.077), OCKER, 0.009,
		Vector3(0, 16 if kurz else 43, 0))

	for x: float in [-0.105, 0.105]:
		for z: float in [-0.092, 0.092]:
			_schraube(k, Vector3(x, 0.218, z), Vector3.UP, 0.015)

	k.pop()


static func _zurrgrund(k: MeshKit, laenge: float, kurz: bool) -> void:
	var x := laenge * 0.5
	var e := x - 0.15

	for d: float in [-1.0, 1.0]:
		# Zusammengesetzte Doppel-T-Längsholme.
		_b(k, Vector3(0, 0.061, d * 1.253),
			Vector3(laenge, 0.034, 0.194), EISEN, 0.005)
		_b(k, Vector3(0, 0.146, d * 1.253),
			Vector3(laenge - 0.052, 0.153, 0.023), GRUND)
		_b(k, Vector3(0, 0.225, d * 1.253),
			Vector3(laenge - 0.032, 0.029, 0.176),
			ROST if kurz else LACK, 0.004)

		_b(k, Vector3(d * (x - 0.102), 0.123, 0),
			Vector3(0.153, 0.138, 2.501), BRAUN, 0.009)

		for sz: float in [-1.0, 1.0]:
			_twistlock(k, Vector3(d * e, 0, sz * 1.212), kurz)

	var zahl := 4 if kurz else 7
	for i: int in zahl:
		var px := lerpf(-x + 0.278, x - 0.278,
			float(i) / float(zahl - 1))
		_b(k, Vector3(px, 0.121, 0),
			Vector3(0.091, 0.138, 2.499), EISEN, 0.005)

		for d: float in [-1.0, 1.0]:
			_b(k, Vector3(px, 0.034, d * 1.08),
				Vector3(0.242, 0.068, 0.336), DUNKEL, 0.005)

			for dx: float in [-0.078, 0.078]:
				_schraube(k, Vector3(px + dx, 0.068, d * 1.046),
					Vector3.UP, 0.019)

	for i: int in zahl - 1:
		var x0 := lerpf(-x + 0.278, x - 0.278,
			float(i) / float(zahl - 1))
		var x1 := lerpf(-x + 0.278, x - 0.278,
			float(i + 1) / float(zahl - 1))
		var d := 1.0 if i % 2 == 0 else -1.0

		if i == 1:
			var mitte := Vector3((x0 + x1) * 0.5 + 0.05, 0.112, 0.03)
			_holm(k, Vector3(x0, 0.135, -d * 1.2),
				mitte, 0.059, 0.061, BRAUN)
			_holm(k, mitte - Vector3(0.008, 0, 0),
				Vector3(x1, 0.135, d * 1.2),
				0.059, 0.061, BRAUN)
		else:
			_holm(k, Vector3(x0, 0.135, -d * 1.2),
				Vector3(x1, 0.135, d * 1.2),
				0.059, 0.061, STAHL)


static func _zurrrahmen(k: MeshKit) -> void:
	_zurrgrund(k, 6.2, false)

	# Schwenkriegel mit massiven Augen und abgesicherten Drehzapfen.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * 2.724
			var z := sz * 1.22

			_b(k, Vector3(x, 0.289, z),
				Vector3(0.205, 0.176, 0.119), LACK, 0.009)
			_rad(k, Vector3(x, 0.352, z),
				Vector3.BACK, 0.072, 0.163, STAHL, 12)
			_holm(k, Vector3(x, 0.352, z),
				Vector3(x - sx * 0.36, 0.446, z),
				0.076, 0.056, OCKER, 0.005)
			_b(k, Vector3(x - sx * 0.36, 0.446, z),
				Vector3(0.111, 0.108, 0.092), EISEN, 0.008)

			_ring(k, Vector3(x - sx * 0.19, 0.388, z + sz * 0.042),
				Vector3.BACK, 0.048, 0.011, MESSING, 10, 5)

	_warnband(k, Vector3(0, 0.15, -1.27), 1.25, 0.092, 11)
	_schild(k, Vector3(-1.371, 0.151, -1.27), "HBS-20", 0.063)


static func _zurrrahmen_halb(k: MeshKit) -> void:
	_zurrgrund(k, 3.2, true)

	# Kniehebel mit Gegenlager, Zugstange und Gummigriff.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * 1.085
			var z := sz * 1.215
			_b(k, Vector3(x, 0.266, z),
				Vector3(0.195, 0.122, 0.122), ROST, 0.007)
			_rad(k, Vector3(x, 0.322, z),
				Vector3.BACK, 0.052, 0.158, STAHL, 10)

			var knie := Vector3(x - sx * 0.145, 0.396, z)
			_holm(k, Vector3(x, 0.322, z),
				knie, 0.057, 0.051, GELB, 0.004)
			_rad(k, knie, Vector3.BACK, 0.044, 0.114, EISEN, 10)

			_stab(k, knie, Vector3(sx * 1.426, 0.261, z),
				0.019, STAHL)
			_stab(k, knie, Vector3(x - sx * 0.408, 0.47, z),
				0.022, OCKER)
			_stab(k, Vector3(x - sx * 0.31, 0.442, z),
				Vector3(x - sx * 0.467, 0.47, z),
				0.03, GUMMI)

	# Mittiger Queranschlag kennzeichnet den kurzen Rahmen.
	_b(k, Vector3(0, 0.212, 0),
		Vector3(0.185, 0.111, 2.411), GRUND, 0.009)
	_warnband(k, Vector3(0, 0.278, 0),
		2.24, 0.107, 18, Vector3(90, 90, 0))

	_schild(k, Vector3(0, 0.147, -1.27), "TKM-10", 0.058)


# ---------------------------------------------------------------------------
# Schiebelukendeckel
# Geschlossene, dreieckig unterteilte Deckhaut mit tief eingedrücktem Feld.
# Ein separates Trägerrost fängt die verformten Platten auf.
# ---------------------------------------------------------------------------

static func _dellenhoehe(x: float, z: float) -> float:
	var a := Vector2((x - 0.34) / 0.65, (z + 0.19) / 0.55)
	var b := Vector2((x + 0.87) / 0.34, (z - 0.57) / 0.38)
	return (
		0.235
		- 0.095 * exp(-a.length_squared() * 1.66)
		- 0.055 * exp(-b.length_squared() * 2.1)
		+ 0.006 * sin(x * 8.0 + z * 5.0)
	)


static func _dellenblech(
	k: MeshKit, x0: float, x1: float,
	z0: float, z1: float, c: Color
) -> void:
	var nx := 5
	var nz := 6
	var reihe := nx + 1
	var ebene := (nx + 1) * (nz + 1)
	var p := PackedVector3Array()
	var ix := PackedInt32Array()

	for lage: int in 2:
		for j: int in nz + 1:
			for i: int in nx + 1:
				var x := lerpf(x0, x1, float(i) / nx)
				var z := lerpf(z0, z1, float(j) / nz)
				var y := _dellenhoehe(x, z) - float(lage) * 0.014
				p.push_back(Vector3(x, y, z))

	for j: int in nz:
		for i: int in nx:
			var a := j * reihe + i
			var b := a + 1
			var d := a + reihe
			var e := d + 1
			ix.append_array(PackedInt32Array([
				a, b, d, b, e, d,
				a + ebene, d + ebene, b + ebene,
				b + ebene, d + ebene, e + ebene,
			]))

	for i: int in nx:
		var a := i
		var b := a + 1
		var d := nz * reihe + i
		var e := d + 1
		ix.append_array(PackedInt32Array([
			a, a + ebene, b,
			b, a + ebene, b + ebene,
			d, e, d + ebene,
			e, e + ebene, d + ebene,
		]))

	for j: int in nz:
		var a := j * reihe
		var b := a + reihe
		var d := a + nx
		var e := d + reihe
		ix.append_array(PackedInt32Array([
			a, b, a + ebene,
			b, b + ebene, a + ebene,
			d, d + ebene, e,
			e, d + ebene, e + ebene,
		]))

	_stoff(k, c)
	k.raw(p, ix, 23.0)


static func _lukendeckel(k: MeshKit) -> void:
	# Tragender Umfang und Querstege.
	for d: float in [-1.0, 1.0]:
		_b(k, Vector3(d * 1.435, 0.144, 0),
			Vector3(0.13, 0.185, 2.305), BRAUN, 0.009)
		_b(k, Vector3(0, 0.143, d * 1.113),
			Vector3(2.896, 0.177, 0.113), ROST, 0.008)

		_b(k, Vector3(d * 1.426, 0.242, 0),
			Vector3(0.128, 0.041, 2.296), EISEN, 0.004)

	for i: int in 7:
		var x := -1.287 + 0.429 * i
		_b(k, Vector3(x, 0.11, 0),
			Vector3(0.072, 0.118, 2.194), DUNKEL)

		# Kurze angeschweißte Auflager passen sich den Dellen an.
		for j: int in 5:
			var z := -0.976 + 0.488 * j
			var oben := _dellenhoehe(x, z) - 0.003
			_b(k, Vector3(x, (oben + 0.137) * 0.5, z),
				Vector3(0.086, oben - 0.137, 0.139), EISEN)

	for i: int in 3:
		var x0 := -1.39 + 0.926 * i
		_dellenblech(k, x0, x0 + 0.936, -1.079, 1.079,
			GRUND if i == 1 else LACK)

	# Naht entlang der tatsächlich verformten Plattenstöße.
	for x: float in [-0.459, 0.467]:
		var p := PackedVector3Array()
		for j: int in 13:
			var z := lerpf(-1.064, 1.064, float(j) / 12.0)
			p.push_back(Vector3(x, _dellenhoehe(x, z) - 0.002, z))
		k.mat(NAHT, 0.8, 0.4)
		k.tube(p, 0.013, 6, true)

	# Zahnstange an der vorderen Deckelkante.
	_b(k, Vector3(0, 0.108, -1.157),
		Vector3(2.691, 0.084, 0.057), EISEN, 0.005)

	for i: int in 34:
		var x := -1.285 + i * 0.078
		_b(k, Vector3(x, 0.124, -1.181),
			Vector3(0.039, 0.074, 0.038), STAHL, 0.003)

	# Laufrollen und separate Achslaschen.
	for x: float in [-1.115, 1.115]:
		for z: float in [-0.914, 0.914]:
			_rad(k, Vector3(x, 0.077, z),
				Vector3.BACK, 0.077, 0.094, EISEN, 14, 0.004)
			_rad(k, Vector3(x, 0.077, z),
				Vector3.BACK, 0.033, 0.163, STAHL, 10)

			for d: float in [-1.0, 1.0]:
				_b(k, Vector3(x, 0.116, z + d * 0.068),
					Vector3(0.113, 0.145, 0.026), BRAUN)
			_b(k, Vector3(x, 0.177, z),
				Vector3(0.306, 0.041, 0.184), EISEN)

	# Eingelassene Zugöse auf der unbeschädigten Seite.
	_b(k, Vector3(-1.184, 0.231, -0.475),
		Vector3(0.353, 0.037, 0.316), EISEN, 0.006)
	_ring(k, Vector3(-1.184, 0.27, -0.475),
		Vector3.UP, 0.115, 0.03, MESSING, 18, 8)

	for x: float in [-1.294, -1.074]:
		_b(k, Vector3(x, 0.256, -0.475),
			Vector3(0.065, 0.068, 0.092), STAHL, 0.006)

	# Aufgesetzter Reparaturstreifen am hinteren Holme.
	_b(k, Vector3(0.824, 0.235, 1.108),
		Vector3(0.614, 0.033, 0.139), GRUND, 0.004)
	_naht(k, Vector3(0.531, 0.248, 1.054),
		Vector3(1.111, 0.248, 1.054), 0.009, 12)

	_warnband(k, Vector3(0, 0.244, -1.107),
		2.542, 0.079, 22, Vector3(90, 0, 0))
	_schild(k, Vector3(-0.868, 0.245, 1.111),
		"HBS-31", 0.052, Vector3(90, 0, 0))

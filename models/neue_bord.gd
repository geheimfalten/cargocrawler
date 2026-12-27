extends RefCounted

## Bordgeräte, Werkstattausrüstung und bewegliche Einzelteile.
## Modellierung in Millimetern, Ausgabe in Metern.
## Alle Ursprünge bleiben in ihren mechanischen Einbaukoordinaten.
## +Y oben, Bedienseite -Z, Montagefläche normalerweise +Z.

const STAHL := Color("77848a")
const EISEN := Color("465158")
const GRAPHIT := Color("303b43")
const SCHWARZ := Color("171e22")
const GUMMI := Color("252a2d")
const ALU := Color("abb8bb")
const CHROM := Color("c9d2d2")
const TITAN := Color("858b91")
const MESSING := Color("b79956")
const KUPFER := Color("b36d45")
const EMAIL := Color("e4dfcd")
const WEISS := Color("eee9db")
const GELB := Color("e1bb39")
const ROT := Color("af3930")
const ROST := Color("984d37")
const BLAU := Color("315b78")
const BLAUHELL := Color("58849b")
const PETROL := Color("376f70")
const TUERKIS := Color("58bdb1")
const OLIV := Color("606b54")
const OLIVHELL := Color("858d74")
const PORZELLAN := Color("eee9d9")
const OCHSENBLUT := Color("773934")
const VIOLETT := Color("62566e")
const GRUEN := Color("70d898")
const GLAS := Color("a3d8d5")
const LICHT := Color("a5f2df")
const PAPIER := Color("d9cea7")
const TINTE := Color("394657")
const STOFF := Color("81949a")
const POLSTER := Color("405465")
const KLEBEBAND := Color("a6a8a0")


static func ids() -> PackedStringArray:
	return [
		"nm_magnetgreifer",
		"nm_teiledrucker",
		"nm_druckkopf",
		"nm_sortierer",
		"nm_sortierklappe",
		"nm_co2filter",
		"nm_co2patrone",
		"nm_sauerstofferzeuger",
		"nm_loeschanlage",
		"nm_zuggeraet",
		"nm_drohnenbucht",
		"nm_flickdrohne",
		"nm_zeitschaltuhr",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"nm_magnetgreifer": _magnetgreifer(k)
		"nm_teiledrucker": _teiledrucker(k)
		"nm_druckkopf": _druckkopf(k)
		"nm_sortierer": _sortierer(k)
		"nm_sortierklappe": _sortierklappe(k)
		"nm_co2filter": _co2filter(k)
		"nm_co2patrone": _co2patrone(k)
		"nm_sauerstofferzeuger": _sauerstofferzeuger(k)
		"nm_loeschanlage": _loeschanlage(k)
		"nm_zuggeraet": _zuggeraet(k)
		"nm_drohnenbucht": _drohnenbucht(k)
		"nm_flickdrohne": _flickdrohne(k)
		"nm_zeitschaltuhr": _zeitschaltuhr(k)
		_:
			push_error("Unbekanntes Bordgerät: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Beschläge
# ---------------------------------------------------------------------------

static func _box(k: MeshKit, p: Vector3, mass: Vector3,
		fase: float = 3.0, drehung: Vector3 = Vector3.ZERO) -> void:
	k.push(p, drehung)
	k.box(mass, fase)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, h: float, n: int = 12, fase: float = 2.0) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(k: MeshKit, a: Vector3, b: Vector3,
		r: float, n: int = 10, fase: float = 1.0) -> void:
	_scheibe(k, (a + b) * 0.5, b - a, r, a.distance_to(b), n, fase)


static func _holm(k: MeshKit, a: Vector3, b: Vector3,
		w: float, d: float, fase: float = 3.0) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), d), fase)
	k.pop()


static func _rohr(k: MeshKit, a: Vector3, b: Vector3,
		r: float, innen: float, n: int = 12) -> void:
	var l := a.distance_to(b)
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0), Vector2(r, l),
		Vector2(innen, l), Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _ring(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, draht: float, n: int = 16, seiten: int = 6) -> void:
	k.push_dir(p, achse)
	k.torus(r, draht, n, seiten)
	k.pop()


static func _kugel(k: MeshKit, p: Vector3, r: float,
		n: int = 10, m: int = 6) -> void:
	k.push(p)
	k.sphere(r, n, m)
	k.pop()


static func _oval(k: MeshKit, p: Vector3, r: Vector3,
		n: int = 14, m: int = 8) -> void:
	k.push(p)
	k.ellipsoid(r, n, m)
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3, n: Vector3,
		r: float = 9.0) -> void:
	k.mat(CHROM, 0.85, 0.36)
	k.bolt(p - n.normalized() * r * 0.26, n, r)


static func _schraube(k: MeshKit, p: Vector3, r: float = 7.0) -> void:
	k.mat(ALU, 0.83, 0.39)
	_scheibe(k, p, Vector3.FORWARD, r, 5, 8, 0.0)
	k.mat(SCHWARZ, 0.48, 0.54)
	_box(k, p + Vector3(0, 0, -2.6),
		Vector3(r * 1.30, r * 0.24, 2.5), 0.0)


static func _schlauch(k: MeshKit, punkte: PackedVector3Array,
		r: float, farbe: Color = GUMMI, n: int = 8) -> void:
	k.mat(farbe, 0.12, 0.70)
	k.tube(MeshKit.smooth_points(punkte, 3), r, n)

	var ende := punkte.size() - 1
	for i: int in [0, ende]:
		var j := 1 if i == 0 else ende - 1
		var d := (punkte[j] - punkte[i]).normalized()
		k.mat(STAHL, 0.78, 0.39)
		_stab(k, punkte[i] - d * r * 0.4,
			punkte[i] + d * r * 1.8, r * 1.4, 8, 1.0)


## Geschlossene erhabene Zeichen nach den Rechtecken von MeshKit.label().
## Der Schildträger zeigt nach -Z.
static func _schild(k: MeshKit, p: Vector3, text: String,
		h: float, grund: Color = SCHWARZ, tinte: Color = WEISS) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var punkte: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]
	var w := float(text.length() * 6 - 1) * h / 7.0
	var dicke := maxf(3.0, h * 0.16)

	k.push(p, Vector3(0, 180, 0))
	k.mat(grund, 0.38, 0.51)
	k.box(Vector3(w + h * 0.55, h * 1.50, dicke), dicke * 0.22)

	k.mat(tinte, 0.21, 0.51)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var mitte := (a + b) * 0.5
		var mass := (b - a).abs()
		mitte.z = dicke * 0.5
		k.box(Vector3(mass.x * 0.96, mass.y, 1.8), 0.0, mitte)
	k.pop()


static func _lampe(k: MeshKit, p: Vector3, r: float,
		farbe: Color, leuchten: float = 0.55) -> void:
	k.mat(GRAPHIT, 0.74, 0.43)
	_scheibe(k, p, Vector3.FORWARD, r * 1.32, 9, 12, 1.0)
	k.mat(farbe, 0.18, 0.27, leuchten)
	_scheibe(k, p + Vector3(0, 0, -5),
		Vector3.FORWARD, r, 7, 12, 1.0)


static func _knopf(k: MeshKit, p: Vector3, r: float,
		winkel: float = 0.0) -> void:
	k.push(p, Vector3(0, 0, winkel))
	k.mat(STAHL, 0.76, 0.39)
	_scheibe(k, Vector3(0, 0, -3), Vector3.FORWARD,
		r * 1.17, 10, 12, 1)
	k.mat(SCHWARZ, 0.26, 0.67)
	_scheibe(k, Vector3(0, 0, -13), Vector3.FORWARD,
		r, 16, 12, 2)
	k.mat(WEISS, 0.22, 0.54)
	_box(k, Vector3(0, r * 0.40, -21),
		Vector3(3, r * 0.66, 2.5), 0)
	k.pop()


static func _instrument(k: MeshKit, p: Vector3,
		r: float, winkel: float) -> void:
	k.push(p)
	k.mat(GRAPHIT, 0.74, 0.46)
	_scheibe(k, Vector3(0, 0, -9), Vector3.FORWARD, r, 25, 16, 3)

	k.mat(EMAIL, 0.14, 0.48)
	_scheibe(k, Vector3(0, 0, -22), Vector3.FORWARD,
		r * 0.84, 7, 16, 1)

	k.mat(CHROM, 0.87, 0.31)
	_ring(k, Vector3(0, 0, -22), Vector3.FORWARD,
		r * 0.90, r * 0.068, 18, 6)

	for i: int in 11:
		k.push(Vector3(0, 0, -26), Vector3(0, 0, -110 + i * 22))
		k.mat(ROT if i > 8 else SCHWARZ, 0.24, 0.48)
		_box(k, Vector3(0, r * 0.67, 0),
			Vector3(2.4, r * 0.14, 2.2), 0)
		k.pop()

	k.push(Vector3(0, 0, -27), Vector3(0, 0, winkel))
	k.mat(ROT, 0.34, 0.44)
	_box(k, Vector3(0, r * 0.25, 0),
		Vector3(3, r * 0.79, 4), 0)
	k.pop()

	k.mat(EISEN, 0.73, 0.39)
	_scheibe(k, Vector3(0, 0, -29), Vector3.FORWARD,
		r * 0.105, 7, 8, 1)
	k.pop()


## Die Stirnfläche des gelben Rings liegt genau auf der oberen Maßgrenze.
static func _kabel(k: MeshKit, y: float, durchmesser: float = 120.0) -> void:
	var f := durchmesser / 120.0
	k.push(Vector3(0, y, 50), Vector3.ZERO, Vector3.ONE * f)

	k.mat(GRAPHIT, 0.74, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -80), Vector2(53, -80),
		Vector2(58, -73), Vector2(58, -55),
		Vector2(50, -49), Vector2(50, -11),
		Vector2(38, -11), Vector2(38, -49),
		Vector2(0, -49),
	]), 16, 25.0)

	k.mat(GELB, 0.29, 0.52)
	_rohr(k, Vector3(0, -21, 0), Vector3.ZERO, 60, 37, 16)

	k.mat(MESSING, 0.82, 0.36)
	for x: float in [-14, 14]:
		for z: float in [-14, 14]:
			_scheibe(k, Vector3(x, -35, z), Vector3.UP, 4.5, 32, 6, 0)

	k.pop()


static func _flansch(k: MeshKit, x: float, y: float) -> void:
	k.push(Vector3(x, y, 50))

	k.mat(STAHL, 0.82, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(70, 0), Vector2(70, 26),
		Vector2(49, 31), Vector2(42, 40),
		Vector2(42, 122), Vector2(30, 122),
		Vector2(30, 0), Vector2(70, 0),
	]), 16, 24.0)

	k.mat(GUMMI, 0.06, 0.72)
	_rohr(k, Vector3(0, 23, 0), Vector3(0, 33, 0), 63, 46, 16)

	k.mat(ALU, 0.82, 0.4)
	for i: int in 4:
		var a := PI * 0.25 + float(i) * PI * 0.5
		_scheibe(k, Vector3(56 * cos(a), 28, 56 * sin(a)),
			Vector3.UP, 8, 13, 6, 0)

	k.pop()


## Offener rechteckiger Trichter mit Innenhaut und geschlossenen Rändern.
## Die beiden horizontalen Querschnitte dürfen gegeneinander versetzt sein.
static func _trichter(k: MeshKit, unten: Vector3, oben: Vector3,
		klein: Vector2, gross: Vector2, wand: float) -> void:
	var p := PackedVector3Array()

	for ebene: int in 4:
		var hoch := ebene == 1 or ebene == 2
		var innen := ebene >= 2
		var mass := (gross if hoch else klein) * 0.5
		var mitte := oben if hoch else unten
		if innen:
			mass -= Vector2.ONE * wand

		for d: Vector2 in [
			Vector2(-1, -1), Vector2(1, -1),
			Vector2(1, 1), Vector2(-1, 1),
		]:
			p.push_back(mitte + Vector3(mass.x * d.x, 0, mass.y * d.y))

	for ebene: int in 4:
		var weiter := (ebene + 1) % 4
		for i: int in 4:
			var j := (i + 1) % 4
			var a := p[ebene * 4 + i]
			var b := p[ebene * 4 + j]
			var c := p[weiter * 4 + j]
			var d := p[weiter * 4 + i]
			var n := (d - a).cross(b - a).normalized()
			k.quad(k.vert(a, n), k.vert(b, n), k.vert(c, n), k.vert(d, n))


# ---------------------------------------------------------------------------
# Lasthebemagnet
# Vier angeschlagene Ketten laufen zum gemeinsamen Kranflansch.
# Die schweren Polschuhe schließen die Unterseite bündig ab.
# ---------------------------------------------------------------------------

static func _magnetgreifer(k: MeshKit) -> void:
	k.mat(GRAPHIT, 0.83, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(0, -650), Vector2(452, -650),
		Vector2(475, -637), Vector2(475, -569),
		Vector2(456, -548), Vector2(398, -548),
		Vector2(379, -530), Vector2(0, -530),
	]), 32, 26.0)

	k.mat(OCHSENBLUT, 0.54, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(0, -554), Vector2(397, -554),
		Vector2(416, -533), Vector2(416, -478),
		Vector2(383, -431), Vector2(309, -404),
		Vector2(0, -404),
	]), 24, 28.0)

	k.mat(STAHL, 0.84, 0.39)
	_rohr(k, Vector3(0, -580, 0), Vector3(0, -553, 0),
		469, 447, 32)

	# Hochkant stehende Kühlrippen.
	for i: int in 20:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 18.0, 0))
		k.mat(ROST if i % 5 == 0 else OCHSENBLUT, 0.61, 0.48)
		k.extrude(PackedVector2Array([
			Vector2(365, -548), Vector2(447, -548),
			Vector2(447, -514), Vector2(413, -452),
			Vector2(348, -426), Vector2(334, -454),
		]), 16, 3)
		k.pop()

	k.mat(EISEN, 0.81, 0.43)
	_scheibe(k, Vector3(0, -401, 0), Vector3.UP, 238, 30, 24, 4)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_bolzen(k, Vector3(207 * cos(a), -386, 207 * sin(a)),
			Vector3.UP, 13)

	# Flanschmitte ist die obere Anschlussebene.
	k.mat(TITAN, 0.82, 0.38)
	_scheibe(k, Vector3(0, -24, 0), Vector3.UP, 150, 48, 24, 5)
	k.mat(GRAPHIT, 0.78, 0.43)
	_scheibe(k, Vector3(0, -60, 0), Vector3.UP, 110, 39, 20, 5)

	for i: int in 4:
		var a := PI * 0.25 + float(i) * PI * 0.5
		var radial := Vector3(cos(a), 0, sin(a))
		var unten := radial * 292 + Vector3.DOWN * 416
		var oben := radial * 82 + Vector3.DOWN * 59

		k.mat(STAHL, 0.83, 0.41)
		_box(k, unten, Vector3(60, 52, 60), 8)
		_box(k, oben, Vector3(44, 44, 44), 5)

		_kette(k, unten, oben)

	# Anschlusskasten mit Leitung in den Spulenkörper.
	k.mat(OCHSENBLUT, 0.49, 0.53)
	_box(k, Vector3(0, -418, -301), Vector3(184, 107, 130), 12)
	_schild(k, Vector3(0, -418, -367), "HBS", 34)

	_schlauch(k, PackedVector3Array([
		Vector3(74, -384, -307),
		Vector3(121, -332, -278),
		Vector3(125, -337, -180),
		Vector3(82, -394, -142),
	]), 12)


static func _kette(k: MeshKit, a: Vector3, b: Vector3) -> void:
	var l := a.distance_to(b)
	k.push_dir(a, b - a)

	# Benachbarte Glieder greifen an ihren gerundeten Enden ineinander.
	var schritt := l / 8.0
	for i: int in 9:
		k.push(Vector3(0, i * schritt, 0),
			Vector3(0, 90.0 if i % 2 == 0 else 0.0, 0))
		k.mat(STAHL if i % 2 == 0 else EISEN, 0.82, 0.4)

		k.frame(
			MeshKit.round_rect(43, schritt + 25, 20, 2),
			MeshKit.round_rect(21, schritt + 3, 10, 2),
			13
		)
		k.pop()

	k.pop()


# ---------------------------------------------------------------------------
# Teiledrucker
# Kammer x = -400 bis 400, y = -200 bis 400, z = -420 bis 180.
# Schienenachse entlang X bei y = 360 und z = -120.
# ---------------------------------------------------------------------------

static func _teiledrucker(k: MeshKit) -> void:
	k.mat(BLAU, 0.51, 0.53)
	_box(k, Vector3(0, -535, 0), Vector3(1300, 530, 950), 18)

	# Deckplatte und tatsächliche Baukammer.
	k.mat(EISEN, 0.78, 0.46)
	_box(k, Vector3(0, -236, 0), Vector3(1270, 82, 930), 8)

	k.mat(BLAUHELL, 0.49, 0.52)
	_box(k, Vector3(0, 109, 327.5), Vector3(1300, 638, 295), 11)

	for d: float in [-1, 1]:
		k.mat(BLAU, 0.54, 0.51)
		_box(k, Vector3(d * 526, 105, -58),
			Vector3(252, 630, 719), 11)

		k.mat(ALU, 0.80, 0.36)
		_box(k, Vector3(d * 410, 92, -400),
			Vector3(29, 609, 46), 4)

	k.mat(BLAU, 0.53, 0.52)
	_box(k, Vector3(0, 446, 6), Vector3(1300, 92, 925), 11)

	# Versteifungsrücken und Kabelzuführung des oberen Antriebs.
	k.mat(GRAPHIT, 0.66, 0.46)
	_box(k, Vector3(43, 592, 185), Vector3(442, 218, 303), 12)
	k.mat(BLAUHELL, 0.47, 0.51)
	_box(k, Vector3(43, 704, 185), Vector3(458, 59, 318), 7)

	# Die runde Schiene bleibt ohne Druckkopf.
	k.mat(CHROM, 0.92, 0.28)
	_stab(k, Vector3(-432, 360, -120),
		Vector3(432, 360, -120), 17, 16, 2)

	for d: float in [-1, 1]:
		k.mat(GRAPHIT, 0.76, 0.44)
		_scheibe(k, Vector3(d * 395, 360, -120),
			Vector3.RIGHT, 32, 38, 12, 3)

	# Gerillte Bauplatte.
	k.mat(TITAN, 0.82, 0.39)
	_box(k, Vector3(0, -192, -119), Vector3(763, 22, 552), 4)

	k.mat(GRAPHIT, 0.75, 0.5)
	for i: int in 9:
		_box(k, Vector3(-320 + i * 80, -180, -118),
			Vector3(7, 4, 510), 0)

	_pumpenrad(k)

	# Schrotttrichter links oben, mit freier Öffnung.
	k.mat(STAHL, 0.78, 0.46)
	_trichter(k, Vector3(-423, 493, 39), Vector3(-423, 727, 39),
		Vector2(186, 218), Vector2(413, 568), 15)

	k.mat(BLAUHELL, 0.51, 0.5)
	k.push(Vector3(-423, 724, 39), Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(429, 584, 20, 3),
		MeshKit.round_rect(378, 532, 13, 3), 28)
	k.pop()

	k.mat(EISEN, 0.78, 0.43)
	_box(k, Vector3(-423, 501, 39), Vector3(210, 34, 242), 4)

	# Zwei Drahtrollen auf den oberen Lagerböcken.
	for i: int in 2:
		var x := 352.0 + i * 183.0
		k.mat(BLAU, 0.52, 0.52)
		_box(k, Vector3(x, 555, 81), Vector3(64, 151, 92), 6)

		k.mat(STAHL, 0.82, 0.4)
		_stab(k, Vector3(x, 614, 110), Vector3(x, 614, -140), 19)
		_drahtrolle(k, Vector3(x, 614, -42), 76, 148, KUPFER)

	# Wartungsklappen an der unteren Maschine.
	for x: float in [-316, 161]:
		k.mat(BLAUHELL, 0.52, 0.52)
		_box(k, Vector3(x, -525, -465), Vector3(418, 374, 18), 6)
		k.mat(EISEN, 0.73, 0.46)
		_box(k, Vector3(x, -396, -472), Vector3(146, 26, 6), 2)

		for i: int in 7:
			k.mat(GRAPHIT, 0.60, 0.57)
			_box(k, Vector3(x, -489 - i * 25, -473),
				Vector3(302, 8, 4), 0)

	# Bedienpult am rechten Kammerrahmen.
	k.mat(GRAPHIT, 0.65, 0.45)
	_box(k, Vector3(523, 115, -437), Vector3(188, 469, 54), 9)

	k.mat(SCHWARZ, 0.31, 0.33)
	_box(k, Vector3(523, 232, -463), Vector3(154, 111, 12), 4)

	k.mat(LICHT, 0.15, 0.29, 0.47)
	for i: int in 4:
		var w := 101.0 - i * 17.0
		_box(k, Vector3(466 + w * 0.5, 261 - i * 18, -470),
			Vector3(w, 6, 3), 0)

	_knopf(k, Vector3(521, 73, -454), 39, -28)
	_lampe(k, Vector3(479, -24, -463), 10, GRUEN)
	_lampe(k, Vector3(558, -24, -463), 10, ROT, 0.08)
	_schild(k, Vector3(521, 327, -465), "VEKTRA", 24)

	_kabel(k, 800)


static func _drahtrolle(k: MeshKit, p: Vector3, r: float,
		breite: float, farbe: Color) -> void:
	k.push(p, Vector3(90, 0, 0))

	k.mat(GRAPHIT, 0.73, 0.47)
	_scheibe(k, Vector3.ZERO, Vector3.UP, r * 0.52, breite, 12, 2)

	for d: float in [-1, 1]:
		k.mat(ALU, 0.80, 0.38)
		_scheibe(k, Vector3(0, d * (breite * 0.5 - 4), 0),
			Vector3.UP, r, 10, 14, 2)

	k.mat(farbe, 0.79, 0.35)
	_rohr(k, Vector3(0, -breite * 0.5 + 6, 0),
		Vector3(0, breite * 0.5 - 6, 0), r * 0.81, r * 0.49, 14)

	for i: int in 5:
		var y := (float(i) - 2.0) * (breite - 24.0) / 5.0
		_ring(k, Vector3(0, y, 0), Vector3.UP,
			r * 0.80, r * 0.046, 12, 5)

	k.pop()


static func _pumpenrad(k: MeshKit) -> void:
	k.push(Vector3(-64, -178, -125))

	k.mat(ALU, 0.82, 0.38)
	_scheibe(k, Vector3(0, 9, 0), Vector3.UP, 172, 24, 24, 3)
	_rohr(k, Vector3(0, 16, 0), Vector3(0, 95, 0),
		43, 22, 16)

	# Drei volle Schaufeln, danach abnehmende Schichthöhen.
	for i: int in 7:
		var h := 72.0 if i < 3 else 65.0 - (i - 3) * 14.0
		k.push(Vector3.ZERO, Vector3(0, i * 45.0, 0))
		k.push(Vector3(0, 18 + h * 0.5, 0), Vector3(90, 0, 0))
		k.mat(TITAN, 0.76, 0.41)
		k.extrude(PackedVector2Array([
			Vector2(35, -7), Vector2(77, -6),
			Vector2(113, 9), Vector2(151, 43),
			Vector2(145, 57), Vector2(105, 24),
			Vector2(73, 10), Vector2(35, 7),
		]), h, 2)
		k.pop()
		k.pop()

	k.pop()


static func _druckkopf(k: MeshKit) -> void:
	# Die Achse verläuft durch die freie Bohrung des Schlittens.
	k.mat(GRAPHIT, 0.77, 0.43)
	_rohr(k, Vector3(-80, 0, 0), Vector3(80, 0, 0), 40, 18.5, 16)

	k.mat(BLAUHELL, 0.51, 0.54)
	_box(k, Vector3(0, -68, 0), Vector3(145, 76, 160), 8)

	k.mat(EISEN, 0.76, 0.44)
	for i: int in 4:
		_box(k, Vector3(0, -52 - i * 15, -78),
			Vector3(116, 5, 4), 0)

	k.mat(KUPFER, 0.83, 0.35)
	_scheibe(k, Vector3(0, -119, 0), Vector3.UP, 39, 37, 12, 3)

	k.mat(MESSING, 0.84, 0.34)
	k.push(Vector3(0, -164, 0))
	k.cyl(9, 72, 12, 1.5, 31)
	k.pop()

	k.mat(SCHWARZ, 0.65, 0.46)
	_scheibe(k, Vector3(0, -196, 0), Vector3.UP, 5, 8, 8, 0)

	k.mat(ALU, 0.85, 0.38)
	for x: float in [-63, 63]:
		_scheibe(k, Vector3(x, -67, 0), Vector3.RIGHT,
			30, 27, 10, 2)

	_lampe(k, Vector3(42, -91, -76), 6, GRUEN)


# ---------------------------------------------------------------------------
# Erzsortierer
# Offener Trichter, geführte Rutsche und drei getrennte Auslaufkanäle.
# Die Klappenachse liegt bei x = 50 und y = 50 entlang Z.
# ---------------------------------------------------------------------------

static func _sortierer(k: MeshKit) -> void:
	k.mat(OLIV, 0.56, 0.53)
	_box(k, Vector3(0, -28, 440), Vector3(1800, 1110, 70), 12)

	for d: float in [-1, 1]:
		k.mat(EISEN, 0.78, 0.46)
		_box(k, Vector3(d * 863, -72, 176),
			Vector3(74, 1018, 521), 9)
		_box(k, Vector3(d * 863, -601, 35),
			Vector3(74, 98, 791), 8)

	k.mat(OLIVHELL, 0.53, 0.55)
	_box(k, Vector3(0, 549, 224), Vector3(1760, 70, 448), 9)

	# Einlauftrichter links.
	k.mat(STAHL, 0.79, 0.44)
	_trichter(k, Vector3(-514, 276, -32), Vector3(-585, 561, -32),
		Vector2(274, 423), Vector2(587, 747), 19)

	k.mat(OLIVHELL, 0.55, 0.51)
	k.push(Vector3(-585, 562, -32), Vector3(90, 0, 0))
	k.frame(MeshKit.round_rect(618, 782, 27, 3),
		MeshKit.round_rect(552, 716, 15, 3), 36)
	k.pop()

	# Vom Trichter zur freien Klappe.
	k.mat(ALU, 0.79, 0.41)
	_box(k, Vector3(-333, 174, -32),
		Vector3(542, 32, 554), 5, Vector3(0, 0, -22))

	for z: float in [-305, 241]:
		k.mat(OLIV, 0.59, 0.51)
		_box(k, Vector3(-322, 219, z),
			Vector3(550, 108, 24), 4, Vector3(0, 0, -22))

	# Lager hinter dem Klappenraum, ohne durchgehende Welle.
	k.mat(GRAPHIT, 0.77, 0.43)
	_stab(k, Vector3(50, 50, 305), Vector3(50, 50, 420), 71, 16)
	k.mat(CHROM, 0.87, 0.33)
	_rohr(k, Vector3(50, 50, 294),
		Vector3(50, 50, 326), 51, 21, 16)

	# Sensorbrücke über dem Ende der Rutsche.
	k.mat(PETROL, 0.56, 0.49)
	for z: float in [-320, 290]:
		_box(k, Vector3(-156, 316, z),
			Vector3(77, 348, 58), 7)

	_box(k, Vector3(-156, 472, -15), Vector3(90, 67, 668), 7)

	k.mat(GRAPHIT, 0.73, 0.47)
	_box(k, Vector3(-156, 391, -15), Vector3(77, 104, 173), 7)
	k.mat(TUERKIS, 0.19, 0.25, 0.51)
	_box(k, Vector3(-156, 339, -15), Vector3(56, 12, 139), 3)

	# Ausläufe mit offenen Vorderseiten und separaten Böden.
	var farben: Array[Color] = [STAHL, ROST, TUERKIS]

	for i: int in 3:
		var x := -530.0 + i * 530.0
		k.mat(GRAPHIT, 0.76, 0.48)
		_box(k, Vector3(x, -455, 8), Vector3(489, 40, 880), 5)

		for d: float in [-1, 1]:
			k.mat(OLIV, 0.55, 0.53)
			_box(k, Vector3(x + d * 226, -333, 8),
				Vector3(36, 269, 862), 5)

		k.mat(farben[i], 0.52, 0.5)
		k.push(Vector3(x, -333, -449))
		k.frame(
			MeshKit.round_rect(494, 294, 28, 3),
			MeshKit.round_rect(410, 214, 17, 3),
			52
		)
		k.pop()

		k.mat(STAHL, 0.79, 0.43)
		_box(k, Vector3(x, -510, 338), Vector3(470, 128, 132), 7)

		_schild(k, Vector3(x, -455, -474),
			["STEIN", "EISEN", "KRISTALL"][i], 24)

	k.mat(OLIVHELL, 0.56, 0.51)
	_box(k, Vector3(0, -566, 350), Vector3(1730, 73, 166), 7)

	# Auswertebox mit getrennten Leuchten.
	k.mat(OLIVHELL, 0.5, 0.53)
	_box(k, Vector3(659, 301, 195), Vector3(322, 363, 484), 12)
	k.mat(GRAPHIT, 0.64, 0.49)
	_box(k, Vector3(659, 302, -53), Vector3(270, 308, 25), 6)

	_schild(k, Vector3(659, 400, -67), "KALVARI", 34)
	for i: int in 3:
		_lampe(k, Vector3(578 + i * 81, 313, -67), 16, farben[i], 0.41)

	_knopf(k, Vector3(659, 218, -66), 41, 24)
	_kabel(k, 650)


static func _sortierklappe(k: MeshKit) -> void:
	k.mat(TITAN, 0.81, 0.41)
	_box(k, Vector3(216, 0, 0), Vector3(408, 22, 588), 4)

	k.mat(EISEN, 0.82, 0.4)
	_rohr(k, Vector3(25, 0, -300), Vector3(25, 0, 300),
		25, 13, 16)

	k.mat(ALU, 0.83, 0.38)
	for z: float in [-255, -86, 86, 255]:
		_box(k, Vector3(213, -14, z), Vector3(356, 18, 24), 3)

	k.mat(ROST, 0.55, 0.51)
	_box(k, Vector3(407, 0, 0), Vector3(26, 35, 596), 4)


# ---------------------------------------------------------------------------
# Kohlendioxidfilter
# Die Kartuschen stehen senkrecht. Beide Aufnahmeprismen sind nach vorn offen.
# Der rechte Schacht enthält weder eine Attrappe noch einen unsichtbaren Kern.
# ---------------------------------------------------------------------------

static func _co2filter(k: MeshKit) -> void:
	k.mat(EMAIL, 0.39, 0.55)
	_box(k, Vector3(0, -33, 196), Vector3(900, 1234, 58), 12)

	for d: float in [-1, 1]:
		k.mat(Color("bfc7b3"), 0.43, 0.55)
		_box(k, Vector3(d * 419, -35, 9), Vector3(62, 1207, 359), 8)

	k.mat(EMAIL, 0.42, 0.53)
	_box(k, Vector3(0, 548, 17), Vector3(886, 72, 382), 8)
	_box(k, Vector3(0, -594, 7), Vector3(877, 112, 390), 8)

	# Oberes Lamellengitter mit dunklem Luftkasten.
	k.mat(GRAPHIT, 0.61, 0.5)
	_box(k, Vector3(0, 322, 110), Vector3(779, 421, 131), 8)

	for i: int in 10:
		var y := 144.0 + float(i) * 37.0
		k.mat(Color("a0b7ad") if i % 3 != 0 else ALU, 0.63, 0.44)
		_box(k, Vector3(0, y, -37),
			Vector3(787, 15, 218), 2, Vector3(7, 0, 0))

	k.mat(PETROL, 0.51, 0.49)
	_box(k, Vector3(0, 99, 2), Vector3(825, 66, 369), 6)

	# Karten und Patronen sitzen vor der Rückwand auf zwei getrennten Prismen.
	for d: float in [-1, 1]:
		var x := d * 200.0

		k.mat(GRAPHIT, 0.67, 0.48)
		_box(k, Vector3(x, -202, 136), Vector3(292, 488, 77), 7)

		for seite: float in [-1, 1]:
			k.mat(STAHL, 0.74, 0.43)
			_box(k, Vector3(x + seite * 105, -200, 66),
				Vector3(32, 437, 128), 4,
				Vector3(0, seite * 27, 0))

			k.mat(EMAIL, 0.40, 0.51)
			_box(k, Vector3(x + seite * 146, -198, -38),
				Vector3(31, 492, 294), 5)

		k.mat(PETROL, 0.53, 0.49)
		_box(k, Vector3(x, -452, -2), Vector3(318, 61, 338), 7)
		_box(k, Vector3(x, 43, -2), Vector3(318, 46, 337), 6)

		k.mat(GUMMI, 0.08, 0.73)
		_ring(k, Vector3(x, -420, -50), Vector3.UP, 93, 10, 18, 6)

		k.mat(ALU, 0.81, 0.39)
		_box(k, Vector3(x, -495, 82), Vector3(241, 97, 193), 7)

	# Die eingesetzte Patrone steht mit dem Griff zur Bedienseite.
	k.push(Vector3(-200, -200, -50))
	_co2patrone(k)
	k.pop()

	k.mat(GRAPHIT, 0.71, 0.47)
	_box(k, Vector3(0, -582, -193), Vector3(580, 75, 29), 5)
	_schild(k, Vector3(-134, -582, -209), "OSTRAVA", 30)
	_lampe(k, Vector3(122, -582, -209), 12, GRUEN)
	_lampe(k, Vector3(189, -582, -209), 12, ROT, 0.12)

	# Papierzettel mit zwei Fünfergruppen und drei weiteren Strichen.
	k.push(Vector3(284, 347, -184), Vector3(0, 0, -6))
	k.mat(PAPIER, 0.0, 0.87)
	_box(k, Vector3.ZERO, Vector3(151, 167, 10), 2)
	k.mat(KLEBEBAND, 0.15, 0.66)
	_box(k, Vector3(-6, 74, -6), Vector3(92, 25, 5), 1,
		Vector3(0, 0, 7))
	k.mat(TINTE, 0.06, 0.77)

	for gruppe: int in 3:
		var y := 40.0 - gruppe * 45.0
		var zahl := 3 if gruppe == 2 else 4

		for i: int in zahl:
			_box(k, Vector3(-43 + i * 23, y, -5.7),
				Vector3(3.3, 29 + (i % 2) * 4, 2.5), 0,
				Vector3(0, 0, -6 + i * 3))

		if gruppe < 2:
			_box(k, Vector3(-9, y, -6.1), Vector3(91, 3.6, 2.6),
				0, Vector3(0, 0, 19))

	k.pop()

	# Klemme durch den Zettel bis in die Lamelle.
	k.mat(STAHL, 0.79, 0.46)
	_box(k, Vector3(277, 420, -164), Vector3(65, 18, 78), 3)

	_kabel(k, 650)


static func _co2patrone(k: MeshKit) -> void:
	k.mat(Color("899a87"), 0.46, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -210), Vector2(69, -210),
		Vector2(79, -200), Vector2(79, -178),
		Vector2(74, -166), Vector2(74, 134),
		Vector2(80, 145), Vector2(80, 163),
		Vector2(68, 176), Vector2(0, 176),
	]), 16, 28.0)

	k.mat(GRAPHIT, 0.64, 0.47)
	for y: float in [-174, 135]:
		_scheibe(k, Vector3(0, y, 0), Vector3.UP, 85, 19, 16, 2)

	k.mat(TUERKIS, 0.26, 0.39, 0.13)
	_scheibe(k, Vector3(0, 103, 0), Vector3.UP, 77, 27, 16, 2)

	k.mat(ALU, 0.76, 0.42)
	for i: int in 6:
		_scheibe(k, Vector3(0, -135 + i * 38, 0),
			Vector3.UP, 76, 8, 12, 1)

	k.mat(SCHWARZ, 0.35, 0.62)
	_box(k, Vector3(0, 187, 0), Vector3(124, 46, 29), 6)

	k.mat(EMAIL, 0.20, 0.48)
	_box(k, Vector3(0, 205, -13), Vector3(48, 7, 5), 1)


# ---------------------------------------------------------------------------
# Elektrolysegerät
# Vier helle Elektrolysezellen zwischen den beiden Sammelleitungen.
# Die Blasen sitzen erhaben an der undurchsichtigen Modelloberfläche.
# ---------------------------------------------------------------------------

static func _sauerstofferzeuger(k: MeshKit) -> void:
	k.mat(Color("487e87"), 0.49, 0.51)
	_box(k, Vector3(0, 0, 267), Vector3(1000, 1366, 66), 12)

	for d: float in [-1, 1]:
		k.mat(PETROL, 0.54, 0.5)
		_box(k, Vector3(d * 465, 0, 25),
			Vector3(70, 1337, 492), 9)

	k.mat(Color("67999b"), 0.47, 0.53)
	_box(k, Vector3(0, 629, 17), Vector3(985, 110, 511), 10)
	_box(k, Vector3(0, -619, 12), Vector3(985, 123, 521), 10)

	# Vier geschlossene Röhren mit Metallköpfen.
	for i: int in 4:
		var x := -312.0 + float(i) * 208.0
		k.push(Vector3(x, -48, -22))

		k.mat(GLAS if i % 2 == 0 else Color("8fc9ca"), 0.19, 0.19, 0.055)
		k.lathe(PackedVector2Array([
			Vector2(0, -405), Vector2(67, -405),
			Vector2(79, -390), Vector2(79, 349),
			Vector2(69, 366), Vector2(0, 366),
		]), 16, 34.0)

		for y: float in [-403, 362]:
			k.mat(ALU, 0.85, 0.34)
			_scheibe(k, Vector3(0, y, 0), Vector3.UP, 91, 63, 16, 5)
			k.mat(GRAPHIT, 0.67, 0.47)
			_scheibe(k, Vector3(0, y + (31 if y < 0 else -31), 0),
				Vector3.UP, 83, 12, 16, 1)

		k.mat(STAHL, 0.82, 0.39)
		_stab(k, Vector3(0, -426, 0), Vector3(0, -506, 0), 29)
		_stab(k, Vector3(0, 385, 0), Vector3(0, 464, 0), 29)

		# Ungleichmäßige Blasenketten.
		k.mat(Color("d4f1e9"), 0.11, 0.24, 0.09)
		for j: int in 7:
			var a := 0.47 * sin(float(i * 7 + j * 3))
			var r := 5.0 + float((j * 7 + i * 3) % 8)
			var y := -309.0 + float(j) * 94.0 + float(i % 2) * 19.0
			_kugel(k, Vector3(77 * sin(a), y, -77 * cos(a)), r, 7, 4)

		k.pop()

	# Sammelrohre mit Rohrschellen und den beiden tiefsten Flanschen.
	for y: float in [-544, 406]:
		k.mat(CHROM, 0.87, 0.33)
		_stab(k, Vector3(-437, y, -22), Vector3(437, y, -22), 36, 14, 3)

		for x: float in [-312, -104, 104, 312]:
			k.mat(PETROL, 0.54, 0.49)
			_scheibe(k, Vector3(x, y, -22), Vector3.RIGHT,
				43, 28, 12, 2)

			k.mat(STAHL, 0.77, 0.44)
			_box(k, Vector3(x, y, 116), Vector3(36, 39, 264), 4)

	for d: float in [-1, 1]:
		_flansch(k, d * 300, -750)

		k.mat(ALU, 0.85, 0.35)
		k.tube(PackedVector3Array([
			Vector3(d * 300, -636, 50),
			Vector3(d * 300, -592, 50),
			Vector3(d * 300, -558, 22),
			Vector3(d * 300, -544, -22),
		]), 32, 10)

	# Druckmesser und Anzeigeblock.
	k.mat(PETROL, 0.48, 0.53)
	_box(k, Vector3(0, 509, 12), Vector3(430, 180, 492), 11)
	k.mat(GRAPHIT, 0.68, 0.46)
	_box(k, Vector3(0, 514, -242), Vector3(389, 146, 31), 6)
	_instrument(k, Vector3(-102, 514, -257), 66, -33)

	_schild(k, Vector3(82, 548, -259), "ASTERION", 22)
	_lampe(k, Vector3(44, 487, -258), 12, GRUEN)
	_lampe(k, Vector3(114, 487, -258), 12, TUERKIS)

	k.mat(STAHL, 0.79, 0.41)
	_scheibe(k, Vector3(165, 479, -276),
		Vector3.FORWARD, 16, 48, 10, 2)

	_kabel(k, 750)


# ---------------------------------------------------------------------------
# Löschanlage
# Die Aufhängung endet an der ebenen Deckenfläche y = 275.
# Drei offene Sprühkelche liegen mit ihren Rändern bei y = -275.
# ---------------------------------------------------------------------------

static func _loeschanlage(k: MeshKit) -> void:
	k.mat(EISEN, 0.78, 0.46)
	_box(k, Vector3(0, 253, 0), Vector3(1100, 44, 450), 6)

	for x: float in [-321, 321]:
		k.mat(STAHL, 0.81, 0.4)
		_box(k, Vector3(x, 181, 44), Vector3(68, 116, 217), 6)

	# Druckflasche mit profilierter Innenwand.
	k.push(Vector3(-32, 63, 17), Vector3(0, 0, -90))
	k.mat(ROT, 0.52, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -443), Vector2(56, -438),
		Vector2(107, -417), Vector2(142, -382),
		Vector2(154, -335), Vector2(154, 317),
		Vector2(139, 365), Vector2(106, 393),
		Vector2(52, 409), Vector2(40, 420),
		Vector2(40, 447), Vector2(25, 447),
		Vector2(25, 413), Vector2(49, 398),
		Vector2(99, 382), Vector2(128, 354),
		Vector2(142, 314), Vector2(142, -331),
		Vector2(131, -375), Vector2(100, -406),
		Vector2(51, -426), Vector2(0, -431),
	]), 20, 36.0)

	for x: float in [-289, 353]:
		k.mat(GRAPHIT, 0.76, 0.44)
		_rohr(k, Vector3(0, x - 19, 0), Vector3(0, x + 19, 0),
			162, 150, 20)

	k.pop()

	k.mat(EMAIL, 0.36, 0.52)
	_box(k, Vector3(-48, 61, -135), Vector3(271, 88, 17), 5)
	_schild(k, Vector3(-48, 61, -145), "HBS-F", 38, EMAIL, OCHSENBLUT)

	# Ventil, Auslösehebel und rote Plombe.
	k.mat(MESSING, 0.79, 0.36)
	_scheibe(k, Vector3(437, 63, 17), Vector3.RIGHT, 54, 74, 12, 4)
	_box(k, Vector3(464, 62, -45), Vector3(77, 83, 122), 7)

	k.mat(EISEN, 0.83, 0.4)
	_stab(k, Vector3(467, 64, -94), Vector3(467, 64, -155), 18)

	k.mat(OCHSENBLUT, 0.49, 0.52)
	_holm(k, Vector3(472, 61, -146),
		Vector3(343, -29, -172), 26, 35)

	k.mat(GELB, 0.29, 0.52)
	_scheibe(k, Vector3(351, -23, -174), Vector3.FORWARD, 23, 25, 10, 2)

	k.mat(CHROM, 0.86, 0.36)
	k.tube(PackedVector3Array([
		Vector3(471, 40, -136),
		Vector3(452, -12, -173),
		Vector3(412, -31, -186),
		Vector3(369, -21, -178),
	]), 3.5, 6)

	k.mat(ROT, 0.23, 0.55)
	_scheibe(k, Vector3(425, -26, -184), Vector3.FORWARD, 13, 12, 10, 1)

	# Verteilung vom Ventil zum horizontalen Sprührohr.
	k.mat(ALU, 0.81, 0.37)
	k.tube(PackedVector3Array([
		Vector3(465, 51, 2),
		Vector3(490, 10, 2),
		Vector3(490, -111, 2),
		Vector3(461, -145, 2),
		Vector3(416, -145, 2),
	]), 24, 10)

	_stab(k, Vector3(-464, -145, 2),
		Vector3(442, -145, 2), 25, 14, 2)

	for x: float in [-350, 0, 350]:
		k.mat(STAHL, 0.80, 0.4)
		_stab(k, Vector3(x, -152, 2), Vector3(x, -220, 2), 23)

		k.mat(MESSING, 0.81, 0.38)
		k.push(Vector3(x, -275, 2))
		k.lathe(PackedVector2Array([
			Vector2(57, 0), Vector2(57, 11),
			Vector2(29, 51), Vector2(29, 68),
			Vector2(17, 68), Vector2(17, 46),
			Vector2(44, 6), Vector2(44, 0),
			Vector2(57, 0),
		]), 14, 28.0)
		k.pop()

		k.mat(EISEN, 0.76, 0.43)
		_box(k, Vector3(x, -112, 8), Vector3(30, 77, 37), 3)


# ---------------------------------------------------------------------------
# Trainingsgerät
# Die Fußplatte verbindet die Bodenholme.
# Beide Zylinder sind an den oberen und unteren Querträgern angeschlagen.
# ---------------------------------------------------------------------------

static func _zuggeraet(k: MeshKit) -> void:
	for d: float in [-1, 1]:
		var x := d * 484.0

		k.mat(GRAPHIT, 0.77, 0.47)
		_box(k, Vector3(x, 33, 0), Vector3(132, 66, 1300), 10)

		k.mat(TITAN, 0.79, 0.4)
		_stab(k, Vector3(x, 45, 468),
			Vector3(x, 1844, 468), 45, 14, 4)

		_stab(k, Vector3(x, 60, -362),
			Vector3(x, 742, 468), 28, 12, 3)

		k.mat(BLAU, 0.50, 0.53)
		for y: float in [108, 785, 1743]:
			_scheibe(k, Vector3(x, y, 468),
				Vector3.UP, 57, 75, 12, 4)

	k.mat(EISEN, 0.79, 0.44)
	for y: float in [114, 744, 1354]:
		_stab(k, Vector3(-498, y, 468),
			Vector3(498, y, 468), 34, 14, 3)

	k.mat(STAHL, 0.82, 0.38)
	_stab(k, Vector3(-528, 1852, 468),
		Vector3(528, 1852, 468), 48, 16, 4)

	# Geriffelte Fußplatte mit zwei fest verschraubten Schlaufen.
	k.mat(BLAU, 0.49, 0.53)
	_box(k, Vector3(0, 85, -226), Vector3(958, 79, 681), 12)

	k.mat(GUMMI, 0.05, 0.82)
	_box(k, Vector3(0, 128, -242), Vector3(807, 21, 565), 6)

	for i: int in 12:
		k.mat(Color("485359"), 0.23, 0.69)
		_box(k, Vector3(0, 140, -493 + i * 45),
			Vector3(775, 9, 15), 2)

	for d: float in [-1, 1]:
		var x := d * 195.0

		k.mat(GUMMI, 0.07, 0.77)
		k.tube(PackedVector3Array([
			Vector3(x - 109, 127, -270),
			Vector3(x - 104, 214, -270),
			Vector3(x - 77, 252, -270),
			Vector3(x + 77, 252, -270),
			Vector3(x + 104, 214, -270),
			Vector3(x + 109, 127, -270),
		]), 19, 8)

		for sx: float in [-109, 109]:
			k.mat(ALU, 0.81, 0.4)
			_box(k, Vector3(x + sx, 143, -270),
				Vector3(51, 34, 68), 5)

	# Sitz- und Rückenpolster.
	k.mat(EISEN, 0.76, 0.47)
	_box(k, Vector3(0, 753, 427), Vector3(588, 1032, 94), 11)

	k.mat(POLSTER, 0.06, 0.79)
	_box(k, Vector3(0, 787, 342), Vector3(557, 927, 103), 39)
	_box(k, Vector3(0, 1325, 367), Vector3(415, 183, 142), 37)

	# Zwei schief übereinander geklebte Reparaturstreifen.
	k.mat(KLEBEBAND, 0.15, 0.64)
	_box(k, Vector3(-68, 872, 290), Vector3(320, 57, 9),
		2, Vector3(0, 0, -13))
	_box(k, Vector3(-58, 904, 285), Vector3(296, 49, 8),
		2, Vector3(0, 0, 8))

	# Seilzüge mit Kolbenstangen und Umlenkrollen.
	for d: float in [-1, 1]:
		var x := d * 386.0

		k.mat(STAHL, 0.82, 0.39)
		_box(k, Vector3(x, 343, 402), Vector3(139, 67, 151), 7)
		_box(k, Vector3(x, 1635, 404), Vector3(151, 62, 165), 7)

		k.mat(Color("6f8998"), 0.70, 0.42)
		_scheibe(k, Vector3(x, 771, 336), Vector3.UP, 63, 864, 16, 6)

		k.mat(GRAPHIT, 0.75, 0.48)
		for y: float in [370, 1175]:
			_scheibe(k, Vector3(x, y, 336), Vector3.UP, 71, 56, 14, 4)

		k.mat(CHROM, 0.92, 0.28)
		_stab(k, Vector3(x, 1190, 336),
			Vector3(x, 1496, 336), 20, 12, 2)

		k.mat(EISEN, 0.79, 0.42)
		_scheibe(k, Vector3(x, 1602, 305),
			Vector3.RIGHT, 82, 42, 16, 4)

		k.mat(MESSING, 0.76, 0.41)
		_scheibe(k, Vector3(x, 1602, 305),
			Vector3.RIGHT, 24, 63, 10, 2)

		k.mat(SCHWARZ, 0.09, 0.76)
		k.tube(PackedVector3Array([
			Vector3(x, 1486, 336),
			Vector3(x, 1550, 371),
			Vector3(x, 1614, 382),
			Vector3(x, 1670, 345),
			Vector3(x, 1681, 298),
			Vector3(x, 1666, 246),
			Vector3(x, 1610, 217),
			Vector3(x, 1241, -44),
			Vector3(x, 1040, -172),
		]), 9, 8)

		k.mat(STAHL, 0.81, 0.39)
		k.tube(PackedVector3Array([
			Vector3(x, 1048, -171),
			Vector3(x - 74, 965, -214),
			Vector3(x - 74, 915, -214),
			Vector3(x + 74, 915, -214),
			Vector3(x + 74, 965, -214),
			Vector3(x, 1048, -171),
		]), 11, 8)

		k.mat(GUMMI, 0.06, 0.81)
		_scheibe(k, Vector3(x, 915, -214),
			Vector3.RIGHT, 21, 131, 12, 3)

	# Handtuch mit ungleichen Enden über dem mittleren Querholm.
	k.mat(STOFF, 0.01, 0.91)
	k.push(Vector3(-121, 0, 0), Vector3(0, -90, 0))
	k.extrude(PackedVector2Array([
		Vector2(391, 1383),
		Vector2(404, 1406),
		Vector2(435, 1427),
		Vector2(492, 1427),
		Vector2(518, 1410),
		Vector2(531, 1388),
		Vector2(548, 1074),
		Vector2(531, 1053),
		Vector2(516, 1379),
		Vector2(497, 1404),
		Vector2(446, 1409),
		Vector2(422, 1393),
		Vector2(403, 1373),
		Vector2(372, 1122),
		Vector2(350, 1114),
	]), 192, 4)
	k.pop()

	k.mat(EMAIL, 0.03, 0.82)
	_box(k, Vector3(-121, 1150, 367),
		Vector3(194, 19, 13), 2, Vector3(7, 0, 0))

	_schild(k, Vector3(0, 85, -568), "ASTERION", 31)


# ---------------------------------------------------------------------------
# Drohnenbucht
# Lichter Schacht x = -320 bis 320, y = -160 bis 260.
# Seitliche Führungen und Ladekontakte liegen außerhalb des Einfahrwegs.
# ---------------------------------------------------------------------------

static func _drohnenbucht(k: MeshKit) -> void:
	k.mat(VIOLETT, 0.50, 0.53)
	_box(k, Vector3(0, -33, 341), Vector3(1100, 718, 68), 12)

	for d: float in [-1, 1]:
		k.mat(VIOLETT, 0.53, 0.50)
		_box(k, Vector3(d * 434, 32, -4),
			Vector3(228, 536, 669), 12)

		k.mat(ALU, 0.81, 0.4)
		_box(k, Vector3(d * 330, 45, -32),
			Vector3(20, 421, 574), 3)

		k.mat(GRAPHIT, 0.74, 0.44)
		_box(k, Vector3(d * 441, 30, -337),
			Vector3(181, 456, 33), 6)

		for i: int in 5:
			k.mat(STAHL, 0.82, 0.4)
			_box(k, Vector3(d * 441, 78 + i * 28, -355),
				Vector3(133, 11, 12), 2)

		_lampe(k, Vector3(d * 440, -61, -355), 14,
			GRUEN if d < 0 else TUERKIS)

		_schraube(k, Vector3(d * 440, -157, -355), 10)

	k.mat(Color("786b82"), 0.49, 0.52)
	_box(k, Vector3(0, 298, 4), Vector3(1100, 76, 659), 9)
	_box(k, Vector3(0, -198, 8), Vector3(1100, 76, 694), 9)

	# Führungen auf dem Boden, bündig mit der Unterkante des Schachts.
	for x: float in [-242, 242]:
		k.mat(CHROM, 0.87, 0.34)
		_box(k, Vector3(x, -167, -15), Vector3(39, 14, 621), 3)

	# Die Kontakte stehen an der Rückwand, hinter dem freien Schacht.
	k.mat(GRAPHIT, 0.73, 0.45)
	_box(k, Vector3(0, 19, 281), Vector3(372, 201, 60), 8)

	for x: float in [-126, -42, 42, 126]:
		k.mat(MESSING, 0.83, 0.34)
		_scheibe(k, Vector3(x, 19, 241),
			Vector3.FORWARD, 24, 38, 12, 3)
		k.mat(CHROM, 0.89, 0.31)
		_scheibe(k, Vector3(x, 19, 218),
			Vector3.FORWARD, 13, 25, 10, 2)

	# Hochgestellte Klappe als flacher Wetterschutz.
	k.mat(STAHL, 0.77, 0.44)
	_stab(k, Vector3(-502, 310, -310),
		Vector3(502, 310, -310), 24, 14, 2)

	k.mat(Color("8a8096"), 0.55, 0.48)
	_box(k, Vector3(0, 333, -167),
		Vector3(785, 30, 404), 6, Vector3(-5, 0, 0))

	for d: float in [-1, 1]:
		k.mat(ALU, 0.82, 0.39)
		_stab(k, Vector3(d * 384, 225, -317),
			Vector3(d * 384, 343, -89), 13, 10, 2)

	# Untere Ablage mit Drahtrollen und Schlauchkupplungen.
	k.mat(EISEN, 0.77, 0.45)
	_box(k, Vector3(0, -402, 0), Vector3(1090, 46, 750), 7)

	for d: float in [-1, 1]:
		k.mat(VIOLETT, 0.56, 0.52)
		_box(k, Vector3(d * 519, -316, 0), Vector3(62, 194, 693), 7)

	k.mat(GRAPHIT, 0.73, 0.47)
	_box(k, Vector3(0, -370, -353), Vector3(1047, 62, 40), 5)

	for i: int in 3:
		var x := -357.0 + i * 141.0
		k.mat(STAHL, 0.81, 0.42)
		_stab(k, Vector3(x, -309, -292),
			Vector3(x, -309, 320), 18, 10, 2)
		_drahtrolle(k, Vector3(x, -309, -184), 63, 94, KUPFER)

	for i: int in 3:
		var x := 111.0 + i * 119.0
		k.mat(MESSING, 0.78, 0.39)
		_rohr(k, Vector3(x, -338, -298),
			Vector3(x, -338, -30), 43, 29, 12)
		k.mat(STAHL, 0.82, 0.4)
		_rohr(k, Vector3(x, -338, -273),
			Vector3(x, -338, -240), 49, 39, 10)

	_schild(k, Vector3(0, -370, -373), "VEKTRA", 32)
	_kabel(k, 425)


# ---------------------------------------------------------------------------
# Flickdrohne
# Das optische Auge und die beiden Werkzeuge bestimmen die Vorderseite.
# Vier quer gerichtete Mikrodüsen sitzen an den Ecken des Gehäuses.
# ---------------------------------------------------------------------------

static func _flickdrohne(k: MeshKit) -> void:
	# Asymmetrischer Blechkörper mit eingedrückter rechter Ecke.
	k.mat(Color("739a9b"), 0.57, 0.49)
	k.push(Vector3(0, -5, 3))
	k.extrude(PackedVector2Array([
		Vector2(-210, -72),
		Vector2(-167, -121),
		Vector2(126, -121),
		Vector2(184, -105),
		Vector2(213, -63),
		Vector2(206, 29),
		Vector2(176, 67),
		Vector2(134, 97),
		Vector2(-149, 97),
		Vector2(-204, 59),
	]), 330, 17)
	k.pop()

	k.mat(EMAIL, 0.46, 0.51)
	_box(k, Vector3(-8, -4, -144), Vector3(349, 179, 61), 26)

	k.mat(GRAPHIT, 0.72, 0.41)
	_scheibe(k, Vector3(-15, 14, -179),
		Vector3.FORWARD, 91, 51, 20, 6)

	k.mat(ALU, 0.83, 0.35)
	_ring(k, Vector3(-15, 14, -205), Vector3.FORWARD, 77, 10, 20, 6)

	k.mat(Color("173b49"), 0.34, 0.18)
	_oval(k, Vector3(-15, 14, -206), Vector3(71, 71, 36), 18, 9)

	k.mat(LICHT, 0.15, 0.19, 0.66)
	_oval(k, Vector3(-15, 14, -235), Vector3(41, 41, 15), 16, 8)

	k.mat(SCHWARZ, 0.32, 0.25)
	_oval(k, Vector3(-15, 14, -247), Vector3(16, 27, 7), 12, 7)

	k.mat(WEISS, 0.08, 0.19, 0.73)
	_kugel(k, Vector3(-24, 29, -252), 8, 8, 5)

	# Kleine Wangenbleche und die geflickte Ecke.
	k.mat(PETROL, 0.53, 0.52)
	for d: float in [-1, 1]:
		_box(k, Vector3(d * 145, -39, -176),
			Vector3(55, 39, 17), 6)
		_lampe(k, Vector3(d * 145, -39, -185), 8,
			GRUEN if d < 0 else Color("e8bd59"), 0.35)

	k.mat(ALU, 0.76, 0.45)
	_box(k, Vector3(144, 48, -172), Vector3(67, 45, 12),
		3, Vector3(0, 0, -17))
	_schraube(k, Vector3(126, 54, -179), 5)
	_schraube(k, Vector3(162, 42, -179), 5)

	# Seitliche Düsen mit offenen Austrittskelchen.
	for d: float in [-1, 1]:
		for z: float in [-83, 105]:
			k.push_dir(Vector3(d * 185, -2, z), Vector3(d, 0, 0))

			k.mat(GRAPHIT, 0.78, 0.41)
			_scheibe(k, Vector3(0, 21, 0), Vector3.UP,
				39, 58, 12, 3)

			k.mat(MESSING, 0.78, 0.39)
			_scheibe(k, Vector3(0, 51, 0), Vector3.UP,
				29, 22, 12, 2)

			k.mat(TITAN, 0.84, 0.36)
			k.lathe(PackedVector2Array([
				Vector2(20, 57), Vector2(24, 69),
				Vector2(39, 91), Vector2(39, 95),
				Vector2(32, 95), Vector2(16, 70),
				Vector2(13, 57), Vector2(20, 57),
			]), 12, 25.0)
			k.pop()

	# Werkzeugarme unter dem Gesicht.
	for d: float in [-1, 1]:
		k.mat(GRAPHIT, 0.74, 0.46)
		_scheibe(k, Vector3(d * 165, -99, -92),
			Vector3.RIGHT, 42, 61, 12, 4)

		k.mat(EMAIL, 0.49, 0.5)
		_holm(k, Vector3(d * 165, -104, -98),
			Vector3(d * 207, -132, -195), 37, 39, 6)

		k.mat(STAHL, 0.83, 0.37)
		_scheibe(k, Vector3(d * 207, -130, -197),
			Vector3.RIGHT, 25, 45, 12, 3)

	# Klemme links.
	k.mat(EISEN, 0.78, 0.43)
	for d: float in [-1, 1]:
		_holm(k, Vector3(-207 + d * 13, -130, -206),
			Vector3(-207 + d * 22, -142, -244), 12, 16, 2)
		_box(k, Vector3(-207 + d * 18, -144, -250),
			Vector3(19, 17, 20), 2)

	# Lötspitze rechts.
	k.mat(KUPFER, 0.84, 0.33)
	k.push_dir(Vector3(207, -130, -226), Vector3.FORWARD)
	k.cyl(17, 60, 10, 1, 4)
	k.pop()

	# Drahtspule und Träger auf dem Rücken.
	k.mat(GRAPHIT, 0.76, 0.46)
	_box(k, Vector3(0, 69, 155), Vector3(178, 90, 104), 9)
	_stab(k, Vector3(0, 101, 125),
		Vector3(0, 101, 256), 15, 10, 1)

	_drahtrolle(k, Vector3(0, 101, 207), 59, 104, KUPFER)

	_schlauch(k, PackedVector3Array([
		Vector3(51, 103, 201),
		Vector3(121, 111, 181),
		Vector3(163, 71, 114),
		Vector3(183, 6, 71),
	]), 6, GUMMI)

	k.mat(GUMMI, 0.13, 0.71)
	for d: float in [-1, 1]:
		_box(k, Vector3(d * 105, -139, 65),
			Vector3(91, 42, 135), 9)

	_schild(k, Vector3(102, -75, -176), "HBS", 15)


# ---------------------------------------------------------------------------
# Mechanische Zeitschaltuhr
# Die Steckreiter sitzen auf dem Umfang der Zeitscheibe.
# Die kleinere Kabelbuchse hat 70 mm Außendurchmesser.
# ---------------------------------------------------------------------------

static func _zeitschaltuhr(k: MeshKit) -> void:
	k.mat(Color("b7bd9e"), 0.43, 0.54)
	_box(k, Vector3(0, -19, 28), Vector3(400, 462, 104), 14)

	k.mat(EISEN, 0.74, 0.46)
	_box(k, Vector3(0, -21, -24), Vector3(368, 427, 29), 8)

	k.mat(EMAIL, 0.37, 0.52)
	_box(k, Vector3(0, -22, -39), Vector3(349, 405, 15), 6)

	k.push(Vector3(0, 21, -46))

	k.mat(GRAPHIT, 0.75, 0.42)
	_scheibe(k, Vector3(0, 0, -5), Vector3.FORWARD,
		160, 18, 32, 3)

	k.mat(ALU, 0.84, 0.35)
	_rohr(k, Vector3(0, 0, -12), Vector3(0, 0, -22),
		150, 121, 32)

	k.mat(PORZELLAN, 0.16, 0.41)
	_scheibe(k, Vector3(0, 0, -16),
		Vector3.FORWARD, 122, 12, 32, 2)

	# 48 Halbstundenreiter, einzelne Gruppen vorgeschoben.
	for i: int in 48:
		var a := float(i) * 7.5
		var gesetzt := (
			(i >= 11 and i <= 16)
			or (i >= 26 and i <= 32)
			or i == 41
		)

		k.push(Vector3.ZERO, Vector3(0, 0, a))
		k.mat(OCHSENBLUT if gesetzt else STAHL, 0.63, 0.44)
		_box(k, Vector3(0, 141 if gesetzt else 135, -24),
			Vector3(11, 24, 10), 1.3)

		k.mat(SCHWARZ, 0.24, 0.48)
		_box(k, Vector3(0, 112, -22),
			Vector3(2.8 if i % 2 == 0 else 1.8,
				14 if i % 2 == 0 else 8, 2.5), 0)
		k.pop()

	# Vier Hauptmarken bleiben auch aus Abstand lesbar.
	for i: int in 4:
		var a := PI * 0.5 * float(i)
		var p := Vector3(-sin(a) * 87, cos(a) * 87, -22.5)
		_schild(k, p, ["0", "6", "12", "18"][i], 17,
			PORZELLAN, SCHWARZ)

	k.mat(GRAPHIT, 0.73, 0.4)
	_scheibe(k, Vector3(0, 0, -23), Vector3.FORWARD, 19, 10, 16, 2)

	k.push(Vector3(0, 0, -28), Vector3(0, 0, -57))
	k.mat(ROT, 0.48, 0.42)
	k.extrude(PackedVector2Array([
		Vector2(-5, -24), Vector2(5, -24),
		Vector2(3, 88), Vector2(0, 104),
		Vector2(-3, 88),
	]), 5, 0.5)
	k.pop()

	k.mat(MESSING, 0.81, 0.36)
	_scheibe(k, Vector3(0, 0, -30),
		Vector3.FORWARD, 11, 8, 12, 1)

	k.pop()

	# Untere Bedienzeile.
	_schild(k, Vector3(-59, -184, -48), "OSTRAVA", 21)
	_lampe(k, Vector3(73, -184, -49), 13, GRUEN, 0.60)
	_lampe(k, Vector3(123, -184, -49), 13, ROT, 0.12)

	for x: float in [-181, 181]:
		for y: float in [-229, 187]:
			_schraube(k, Vector3(x, y, -24), 8)

	_kabel(k, 250, 70)

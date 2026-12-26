extends RefCounted

## Eigenbau – aus ausrangierten Haushaltsgeräten und Werkstattresten.
## Die Einbaulage wird ausschließlich durch die Modulnorm bestimmt.

const N := preload("res://models/norm.gd")

const EISEN := Color("41494b")
const STAHL := Color("677478")
const BLECH := Color("a6aaa2")
const BLANK := Color("c2c3b6")
const GRUND := Color("838582")
const ROT := Color("a94c40")
const DUNKELROT := Color("793e35")
const GELB := Color("d2a536")
const TUERKIS := Color("358e89")
const BLAU := Color("376c99")
const BLAU2 := Color("315575")
const GUMMI := Color("222627")
const TEER := Color("343333")
const KUPFER := Color("b56e43")
const MESSING := Color("b49555")
const HOLZ := Color("a78458")
const KANTE := Color("795c40")
const BAND := Color("d8cfaa")
const TINTE := Color("222422")
const GLAS := Color("82aaa0")
const KERAMIK := Color("d4cfb9")
const HALT := Color("ea7a26")
const NAHT := Color("777973")
const U := Vector3.UP
const F := Vector3.FORWARD
const Z := Vector3.BACK
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return [
		"eb_pumpe",
		"eb_akkubank",
		"eb_verteiler",
		"eb_tank",
		"eb_wasseraufbereiter",
		"eb_flutlicht",
		"eb_funkgeraet",
		"eb_steuerduese",
		"eb_pflanzregal"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"eb_pumpe": _pumpe(k)
		"eb_akkubank": _akkubank(k)
		"eb_verteiler": _verteiler(k)
		"eb_tank": _tank(k)
		"eb_wasseraufbereiter": _wasseraufbereiter(k)
		"eb_flutlicht": _flutlicht(k)
		"eb_funkgeraet": _funkgeraet(k)
		"eb_steuerduese": _steuerduese(k)
		"eb_pflanzregal": _pflanzregal(k)
	return k


# ---------------------------------------------------------------------------
# Werkstattteile
# ---------------------------------------------------------------------------

static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3,
		fase := 0.005, metall := 0.42, rau := 0.62) -> void:
	k.mat(c, metall, rau).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3,
		r: float, h: float, n := 12, fase := 0.003,
		metall := 0.53) -> void:
	k.mat(c, metall, 0.51).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _rohr(k: MeshKit, c: Color, a: Vector3, b: Vector3,
		r: float, n := 10, metall := 0.45) -> void:
	var d := b - a
	k.mat(c, metall, 0.58).push_dir((a + b) * 0.5, d)
	k.cyl(r, d.length(), n, 0.002).pop()


static func _steg(k: MeshKit, c: Color, a: Vector3, b: Vector3,
		w: float, t: float) -> void:
	var d := b - a
	k.push_dir((a + b) * 0.5, d)
	_b(k, c, Vector3.ZERO, Vector3(w, d.length(), t), 0.003)
	k.pop()


static func _schlauch(k: MeshKit, c: Color, punkte: PackedVector3Array,
		r: float, n := 8, sub := 3) -> void:
	k.mat(c, 0.06, 0.76).tube(MeshKit.smooth_points(punkte, sub), r, n)


static func _schraube(k: MeshKit, p: Vector3, normal: Vector3,
		r := 0.014, c := BLANK) -> void:
	# Eingelassener Kopf mit ausreichend tiefem Schaft.
	_c(k, c, p - normal * 0.003, normal, r, 0.024, 6, 0.0015, 0.78)


static func _schelle(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, breite := 0.027) -> void:
	k.push_dir(p, achse)
	_c(k, BLANK, Vector3.ZERO, U, r + 0.008, breite, 12, 0.002, 0.84)
	_b(k, STAHL, Vector3(r + 0.003, 0, 0),
		Vector3(0.026, breite + 0.009, 0.032), 0.003)
	k.pop()


static func _winkel(k: MeshKit, p: Vector3, h: float,
		s: float, c := EISEN, w := 0.078) -> void:
	# Die zwei Schenkel überlappen sich in der Kehle.
	_b(k, c, p, Vector3(w, h, 0.028), 0.003)
	_b(k, c, p + Vector3(s * (w * 0.5 - 0.014), 0, -w * 0.35),
		Vector3(0.028, h - 0.006, w), 0.003)


static func _schrift(k: MeshKit, p: Vector3, text: String,
		h: float, c := TINTE) -> void:
	# Das Schriftbild des Kits als eingelassene, geschlossene Farbstreifen.
	# Dadurch bleiben auch nach einem Schnitt keine einseitigen Glyphen übrig.
	var druck := MeshKit.new()
	druck.label(text, h)
	k.push(p, Vector3(0, 180, 0))
	k.mat(c, 0.0, 0.81)
	for i: int in range(0, druck._v.size(), 4):
		var a: Vector3 = druck._v[i]
		var b: Vector3 = druck._v[i + 2]
		var mitte := (a + b) * 0.5
		mitte.z = -0.009
		k.box(Vector3(b.x - a.x + 0.00015, b.y - a.y, 0.020),
			0.0, mitte)
	k.pop()


static func _zettel(k: MeshKit, p: Vector3, text: String,
		h: float, winkel := -5.0, c := BAND) -> void:
	var w := (text.length() * 6.0 - 1.0) * h / 7.0 + 0.033
	k.push(p, Vector3(0, 0, winkel))
	_b(k, c, Vector3.ZERO, Vector3(w, h + 0.026, 0.023),
		0.002, 0.04, 0.85)
	_schrift(k, Vector3(0, 0, -0.0115), text, h)
	k.pop()


static func _glas(k: MeshKit, p: Vector3, r: float, h: float,
		deckel: Color) -> void:
	k.push(p)
	k.mat(GLAS, 0.13, 0.19).lathe(PackedVector2Array([
		Vector2(0, -h * 0.5),
		Vector2(r * 0.81, -h * 0.5),
		Vector2(r, -h * 0.42),
		Vector2(r, h * 0.28),
		Vector2(r * 0.81, h * 0.39),
		Vector2(r * 0.81, h * 0.48),
		Vector2(0, h * 0.48)
	]), 14)
	_c(k, deckel, Vector3(0, h * 0.46, 0), U,
		r * 0.91, 0.038, 14, 0.003)
	_c(k, Color("537c72"), Vector3(0, -h * 0.36, 0), U,
		r + 0.004, 0.026, 14, 0.002, 0.12)
	k.pop()


static func _instrument(k: MeshKit, p: Vector3, r: float,
		neigung: float, zeiger: float) -> void:
	k.push(p, Vector3(0, 0, neigung))
	_c(k, TEER, Vector3.ZERO, F, r, 0.076, 18, 0.006)
	_c(k, BLANK, Vector3(0, 0, -0.034), F,
		r * 0.92, 0.03, 18, 0.003)
	_c(k, KERAMIK, Vector3(0, 0, -0.047), F,
		r * 0.81, 0.024, 18, 0.002, 0.08)
	for i: int in 9:
		var a := -65.0 + i * 16.25
		k.push(Vector3(0, 0, -0.052), Vector3(0, 0, a))
		_b(k, ROT if i >= 7 else TINTE,
			Vector3(0, r * 0.63, 0),
			Vector3(0.009, r * 0.19, 0.021), 0.0, 0.05)
		k.pop()
	k.push(Vector3(0, -r * 0.18, -0.057), Vector3(0, 0, zeiger))
	_b(k, ROT, Vector3(0, r * 0.37, 0),
		Vector3(0.012, r * 0.81, 0.023), 0.001)
	k.pop()
	_c(k, EISEN, Vector3(0, -r * 0.18, -0.062),
		F, r * 0.115, 0.025, 8, 0.001)
	k.pop()


# ---------------------------------------------------------------------------
# Waschmaschinenpumpe mit außenliegendem Riementrieb
# ---------------------------------------------------------------------------

static func _pumpe(k: MeshKit) -> void:
	N.anschluesse(k, "pumpe")
	N.halter(k, "pumpe", HALT)

	# Zwei aus Winkeleisen geschweißte Kufen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.464, -0.555, 0),
			Vector3(0.075, 0.057, 0.89))
		_b(k, GRUND, Vector3(s * 0.488, -0.511, 0),
			Vector3(0.028, 0.111, 0.866), 0.003)
		_b(k, STAHL, Vector3(0, -0.514, s * 0.323),
			Vector3(0.972, 0.063, 0.067))
		_b(k, NAHT, Vector3(s * 0.444, -0.481, -0.323),
			Vector3(0.069, 0.022, 0.084), 0.006)
		_schraube(k, Vector3(s * 0.463, -0.476, 0.323), U, 0.018)

	# Zwei Riegel tragen Gehäuse und Motorwiege.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(0, -0.516, s * 0.13), Vector3(0.95, 0.06, 0.08), 0.004)

	# Gussgehäuse, Schraubdeckel und gegenüberliegende Motorwiege.
	_b(k, DUNKELROT, Vector3(-0.233, -0.376, 0),
		Vector3(0.29, 0.264, 0.422), 0.017)
	_c(k, GRUND, Vector3(-0.235, -0.106, -0.012),
		F, 0.246, 0.347, 20, 0.018)
	_c(k, ROT, Vector3(-0.235, -0.106, -0.186),
		F, 0.224, 0.069, 20, 0.008)
	_c(k, BLECH, Vector3(-0.235, -0.106, -0.228),
		F, 0.092, 0.054, 14)
	for i: int in 6:
		var a := TAU * i / 6.0
		_schraube(k, Vector3(-0.235 + cos(a) * 0.187,
			-0.106 + sin(a) * 0.187, -0.219), F,
			0.014 if i != 2 else 0.019, BLANK if i != 2 else MESSING)

	# Querverbindung zum rechten Druckstutzen.
	_c(k, STAHL, Vector3(-0.434, 0, 0), X, 0.084, 0.153, 14)
	_schlauch(k, DUNKELROT, PackedVector3Array([
		Vector3(-0.22, 0.013, 0.102),
		Vector3(-0.105, 0.103, 0.206),
		Vector3(0.188, 0.106, 0.224),
		Vector3(0.352, 0.017, 0.123),
		Vector3(0.415, 0, 0),
		Vector3(0.492, 0, 0)
	]), 0.061, 10)
	_schelle(k, Vector3(0.429, 0, 0), X, 0.062)
	_schelle(k, Vector3(-0.432, 0, 0), X, 0.084)

	_b(k, GELB, Vector3(0.222, -0.365, -0.003),
		Vector3(0.252, 0.266, 0.39), 0.015)
	_c(k, TUERKIS, Vector3(0.219, -0.158, -0.005),
		F, 0.16, 0.413, 16, 0.013)
	_c(k, EISEN, Vector3(0.219, -0.158, 0.186),
		Z, 0.171, 0.079, 16, 0.011)
	_c(k, BLECH, Vector3(0.219, -0.158, -0.211),
		F, 0.139, 0.068, 14, 0.009)
	for i: int in 6:
		var a := TAU * i / 6.0
		k.push(Vector3(0.219, -0.158, 0.027),
			Vector3(0, 0, rad_to_deg(a)))
		_b(k, STAHL, Vector3(0, 0.156, 0),
			Vector3(0.027, 0.029, 0.242), 0.003)
		k.pop()

	# Zwei unterschiedlich große Scheiben mit durchgehendem Riemen.
	var links := Vector3(-0.235, -0.106, -0.326)
	var rechts := Vector3(0.219, -0.158, -0.326)
	for i: int in 2:
		var p := links if i == 0 else rechts
		var r := 0.147 if i == 0 else 0.083
		_c(k, EISEN, p + Z * 0.065, F, 0.043, 0.175, 10)
		_c(k, STAHL if i == 0 else GELB, p, F,
			r, 0.069, 18, 0.004)
		for s: float in [-1.0, 1.0]:
			_c(k, BLECH, p + Z * (s * 0.032), F,
				r + 0.009, 0.023, 18, 0.002)
		_c(k, EISEN, p + F * 0.044, F, 0.046, 0.04, 10)
		_schraube(k, p + F * 0.062, F, 0.024, MESSING)

	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var delta := Vector2(rechts.x - links.x, rechts.y - links.y)
	var phi := delta.angle()
	var alpha := acos(0.064 / delta.length())
	for i: int in 13:
		var a := phi + alpha + (TAU - 2.0 * alpha) * i / 12.0
		var v := Vector2.from_angle(a)
		outer.append(Vector2(links.x, links.y) + v * 0.166)
		inner.append(Vector2(links.x, links.y) + v * 0.141)
	for i: int in 11:
		var a := phi - alpha + 2.0 * alpha * i / 10.0
		var v := Vector2.from_angle(a)
		outer.append(Vector2(rechts.x, rechts.y) + v * 0.102)
		inner.append(Vector2(rechts.x, rechts.y) + v * 0.077)
	k.mat(GUMMI, 0.02, 0.86).push(Vector3(0, 0, -0.326))
	k.frame(outer, inner, 0.039).pop()

	# Schauglas am Abzweig mit handbeschriftetem Deckelträger.
	_c(k, MESSING, Vector3(-0.262, 0.131, 0.018),
		U, 0.065, 0.132, 12)
	_glas(k, Vector3(-0.262, 0.281, 0.018), 0.107, 0.22, ROT)
	_b(k, EISEN, Vector3(-0.262, 0.187, -0.067),
		Vector3(0.195, 0.067, 0.051))
	_zettel(k, Vector3(-0.262, 0.188, -0.094), "AUF", 0.032, 4)

	_b(k, GRUND, Vector3(0, 0.265, 0.203),
		Vector3(0.188, 0.17, 0.16), 0.012)
	_b(k, EISEN, Vector3(0, 0.183, 0.25),
		Vector3(0.108, 0.188, 0.063))
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0.061, 0.246, 0.196),
		Vector3(0.161, 0.237, 0.33),
		Vector3(0.332, 0.115, 0.328),
		Vector3(0.315, -0.122, 0.19)
	]), 0.021)
	_zettel(k, Vector3(0.209, -0.399, -0.202),
		"HEISS", 0.032, -5)


# ---------------------------------------------------------------------------
# Akkubank – freier Einschubbereich zwischen den vier Winkelprofilen
# ---------------------------------------------------------------------------

static func _akkubank(k: MeshKit) -> void:
	N.anschluesse(k, "akkubank")

	# Rückwand beginnt bei z = 0.191.
	_b(k, HOLZ, Vector3(0, 0.007, 0.217),
		Vector3(2.48, 1.815, 0.052), 0.008, 0.0, 0.83)
	for x: float in [-1.2, -0.4, 0.4, 1.2]:
		var s := -1.0 if x < 0 else 1.0
		_winkel(k, Vector3(x, 0, -0.276), 1.824, s,
			EISEN if x != 0.4 else GRUND, 0.086)
		_winkel(k, Vector3(x, 0, 0.253), 1.817, s, STAHL, 0.083)
		for y: float in [-0.873, -0.176, 0.477, 0.846]:
			_b(k, STAHL, Vector3(x, y, -0.017),
				Vector3(0.064, 0.052, 0.577))
			_schraube(k, Vector3(x, y, -0.291),
				F, 0.016 if y > 0 else 0.021)

	for y: float in [-0.881, -0.175, 0.476, 0.854]:
		_b(k, HOLZ, Vector3(0, y, -0.012),
			Vector3(2.48, 0.061, 0.565), 0.005, 0.0, 0.85)
		_b(k, KANTE, Vector3(0, y - 0.006, -0.291),
			Vector3(2.507, 0.044, 0.033), 0.003, 0.0, 0.8)

	# Rückseitige Stromschienen an der Sperrholzplatte.
	for y: float in [-0.59, -0.345, 0.642]:
		_b(k, KUPFER, Vector3(0, y, 0.253),
			Vector3(2.4, 0.061, 0.044), 0.005, 0.84)
		for x: float in [-1.14, -0.4, 0.4, 1.14]:
			_schraube(k, Vector3(x, y, 0.273), Z, 0.021, MESSING)

	# Untere Reihe fest eingebauter Starterbatterien.
	for i: int in 3:
		var x := (i - 1) * 0.8
		var farbe := TEER
		if i == 1:
			farbe = BLAU2
		elif i == 2:
			farbe = EISEN
		_b(k, farbe, Vector3(x, -0.572, -0.019),
			Vector3(0.675, 0.574, 0.455), 0.024, 0.08, 0.73)
		_b(k, ROT if i == 1 else GUMMI,
			Vector3(x, -0.308, -0.019),
			Vector3(0.691, 0.083, 0.47), 0.012, 0.08)
		for j: int in 5:
			_b(k, STAHL if i == 2 else GUMMI,
				Vector3(x - 0.256 + j * 0.128, -0.57, -0.249),
				Vector3(0.034, 0.414, 0.029), 0.004, 0.12)
		for s: float in [-1.0, 1.0]:
			_c(k, ROT if s < 0 else BLECH,
				Vector3(x + s * 0.218, -0.251, -0.115),
				U, 0.054, 0.069, 10)
			_b(k, KUPFER, Vector3(x + s * 0.218, -0.225, 0.05),
				Vector3(0.057, 0.032, 0.388), 0.003, 0.79)
			_schraube(k, Vector3(x + s * 0.218, -0.211, -0.115),
				U, 0.022, MESSING)

		# Spanngurt läuft über die Stirnseite und unter den Boden.
		var gx := x - 0.116 if i != 1 else x + 0.085
		_b(k, GELB if i != 2 else TUERKIS,
			Vector3(gx, -0.568, -0.269),
			Vector3(0.084, 0.618, 0.033), 0.004, 0.04)
		_b(k, BLECH, Vector3(gx, -0.517, -0.289),
			Vector3(0.117, 0.104, 0.036), 0.006)
		_b(k, EISEN, Vector3(gx, -0.518, -0.307),
			Vector3(0.079, 0.039, 0.024), 0.003)
		_zettel(k, Vector3(x + 0.172, -0.666, -0.257),
			"12V", 0.046, 4.0 if i == 1 else -5.0)

	# Ausschließlich seitliche Führungen. Die drei lichten Volumen bleiben frei.
	for x: float in [-0.8, 0.0, 0.8]:
		for s: float in [-1.0, 1.0]:
			_b(k, BLECH, Vector3(x + s * 0.363, 0.15, -0.031),
				Vector3(0.04, 0.582, 0.489), 0.004)
			_b(k, TUERKIS if s < 0 else GELB,
				Vector3(x + s * 0.361, -0.071, -0.278),
				Vector3(0.039, 0.099, 0.036), 0.003)
		_b(k, EISEN, Vector3(x, 0.15, 0.206),
			Vector3(0.415, 0.338, 0.039), 0.008)
		for s: float in [-1.0, 1.0]:
			_b(k, KUPFER, Vector3(x + s * 0.113, 0.15, 0.196),
				Vector3(0.067, 0.192, 0.026), 0.003, 0.8)

	# Instrumentenbrett aus einem ausgebauten Armaturenbrett.
	_b(k, GRUND, Vector3(-0.563, 0.656, -0.066),
		Vector3(1.191, 0.319, 0.343), 0.016)
	_b(k, GELB, Vector3(-0.562, 0.658, -0.232),
		Vector3(1.164, 0.288, 0.045), 0.008)
	_instrument(k, Vector3(-0.823, 0.66, -0.266), 0.135, -5, 26)
	_zettel(k, Vector3(-0.354, 0.662, -0.258), "OK 3/7", 0.052, 4)
	_b(k, TUERKIS, Vector3(0.4, 0.684, 0.019),
		Vector3(0.326, 0.309, 0.316), 0.019)
	_b(k, EISEN, Vector3(0.4, 0.802, 0.003),
		Vector3(0.202, 0.109, 0.193), 0.009)
	_schlauch(k, ROT, PackedVector3Array([
		Vector3(0.497, 0.657, -0.091),
		Vector3(0.712, 0.71, -0.172),
		Vector3(1.035, 0.614, -0.128),
		Vector3(1.104, 0.503, 0.145)
	]), 0.027)
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0.512, 0.605, -0.086),
		Vector3(0.773, 0.558, -0.19),
		Vector3(1.135, 0.585, -0.049),
		Vector3(1.159, 0.662, 0.235)
	]), 0.024)
	for x: float in [-1.212, 1.212]:
		for y: float in [-0.851, 0.832]:
			_b(k, STAHL, Vector3(x, y, 0.267),
				Vector3(0.133, 0.128, 0.093), 0.009)
			_schraube(k, Vector3(x, y, 0.309), Z, 0.033)


# ---------------------------------------------------------------------------
# Offene Sicherungskiste
# ---------------------------------------------------------------------------

static func _verteiler(k: MeshKit) -> void:
	N.anschluesse(k, "verteiler")
	# Die hintere Außenebene liegt vor dem nominellen Montagepunkt.
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "verteiler", HALT)
	k.pop()

	_b(k, HOLZ, Vector3(0, 0, 0.096),
		Vector3(0.741, 1.03, 0.054), 0.008, 0.01, 0.84)
	for s: float in [-1.0, 1.0]:
		_b(k, KANTE, Vector3(s * 0.354, -0.006, 0.021),
			Vector3(0.047, 1.034, 0.176), 0.005, 0.0)
		_b(k, GRUND, Vector3(0, s * 0.497, 0.043),
			Vector3(0.721, 0.058, 0.142))
		_b(k, BLECH, Vector3(s * 0.333, -0.005, -0.063),
			Vector3(0.051, 1.006, 0.029), 0.004)

	_b(k, EISEN, Vector3(0, 0.136, 0.039),
		Vector3(0.665, 0.291, 0.08), 0.009)
	_b(k, STAHL, Vector3(0, -0.164, 0.04),
		Vector3(0.682, 0.122, 0.076), 0.004)

	for i: int in 4:
		var x := -0.252 + 0.168 * i
		var farbe := ROT
		match i:
			1: farbe = GELB
			2: farbe = TUERKIS
			3: farbe = BLAU
		_schlauch(k, farbe, PackedVector3Array([
			Vector3(x, 0.499, 0.055),
			Vector3(x, 0.39, 0.018),
			Vector3(x + 0.034, 0.321, -0.014),
			Vector3(x, 0.221, -0.018)
		]), 0.014, 7, 2)
		_schlauch(k, GUMMI if i != 2 else ROT, PackedVector3Array([
			Vector3(x, -0.487, 0.04),
			Vector3(x - 0.028, -0.37, 0.028),
			Vector3(x + 0.027, -0.295, -0.014),
			Vector3(x, -0.171, -0.018)
		]), 0.015, 7, 2)

		# Porzellanfassung mit geriffelter Schraubkappe.
		_c(k, KERAMIK, Vector3(x, 0.144, -0.014),
			F, 0.075, 0.071, 12, 0.005, 0.06)
		_c(k, farbe, Vector3(x, 0.144, -0.061),
			F, 0.061, 0.052, 10, 0.005, 0.15)
		_c(k, KERAMIK, Vector3(x, 0.144, -0.089),
			F, 0.043, 0.026, 12, 0.003, 0.05)
		_c(k, MESSING, Vector3(x, 0.144, -0.102),
			F, 0.018, 0.022, 8, 0.002)
		for j: int in 5:
			k.push(Vector3(x, 0.144, -0.063),
				Vector3(0, 0, j * 72))
			_b(k, farbe, Vector3(0, 0.057, 0),
				Vector3(0.02, 0.022, 0.041), 0.002, 0.12)
			k.pop()

		_schlauch(k, farbe, PackedVector3Array([
			Vector3(x, 0.09, -0.023),
			Vector3(x - 0.032, 0.019, -0.035),
			Vector3(x + 0.022, -0.064, -0.026),
			Vector3(x, -0.142, -0.024)
		]), 0.012, 7, 2)
		_b(k, KERAMIK, Vector3(x, -0.162, -0.023),
			Vector3(0.125, 0.091, 0.072), 0.008, 0.03)
		for s: float in [-1.0, 1.0]:
			_schraube(k, Vector3(x + s * 0.031, -0.16, -0.059),
				F, 0.018, MESSING)
			_b(k, TINTE, Vector3(x + s * 0.031, -0.16, -0.063),
				Vector3(0.023, 0.006, 0.022), 0.0)

	# Ausgebauter Lichtschalter.
	_b(k, KERAMIK, Vector3(-0.199, -0.348, 0.004),
		Vector3(0.218, 0.201, 0.149), 0.014, 0.04)
	_b(k, TEER, Vector3(-0.199, -0.345, -0.069),
		Vector3(0.157, 0.162, 0.034), 0.007, 0.09)
	k.push(Vector3(-0.199, -0.343, -0.088), Vector3(-8, 0, 0))
	_b(k, KERAMIK, Vector3.ZERO,
		Vector3(0.127, 0.138, 0.051), 0.009, 0.04)
	_b(k, ROT, Vector3(0, 0.037, -0.022),
		Vector3(0.046, 0.021, 0.022), 0.003)
	k.pop()

	# Nur noch rechts angeschlagene, schief abgesackte Abdeckung.
	_b(k, EISEN, Vector3(0.31, -0.339, -0.059),
		Vector3(0.066, 0.231, 0.088), 0.005)
	_c(k, MESSING, Vector3(0.299, -0.339, -0.099),
		U, 0.028, 0.243, 10)
	k.push(Vector3(0.145, -0.352, -0.103), Vector3(0, -5, 6))
	_b(k, TUERKIS, Vector3.ZERO, Vector3(0.333, 0.212, 0.032), 0.006)
	_b(k, BLECH, Vector3(-0.128, -0.019, -0.014),
		Vector3(0.04, 0.078, 0.03), 0.004)
	_zettel(k, Vector3(0.016, 0.027, -0.02), "NICHT ZU", 0.026, -4)
	k.pop()


# ---------------------------------------------------------------------------
# Drei zusammengeschweißte Fässer im Käfig
# ---------------------------------------------------------------------------

static func _tank(k: MeshKit) -> void:
	N.anschluesse(k, "tank")
	N.halter(k, "tank", HALT)

	for i: int in 3:
		var z := (i - 1) * 1.289
		var farbe := ROT
		if i == 1:
			farbe = GRUND
		elif i == 2:
			farbe = DUNKELROT
		k.push_dir(Vector3(0, 0, z), Z)
		k.mat(farbe, 0.47, 0.66).lathe(PackedVector2Array([
			Vector2(0, -0.654),
			Vector2(0.713, -0.654),
			Vector2(0.774, -0.625),
			Vector2(0.803, -0.573),
			Vector2(0.808, -0.42),
			Vector2(0.819, 0.035),
			Vector2(0.806, 0.482),
			Vector2(0.789, 0.605),
			Vector2(0.739, 0.654),
			Vector2(0, 0.654)
		]), 28)
		for s: float in [-1.0, 1.0]:
			_c(k, BLECH if i == 1 else STAHL,
				Vector3(0, s * 0.427, 0), U,
				0.84, 0.083, 28, 0.009)
		k.pop()

	# Dicke unregelmäßig aufgetragene Schweißraupen an beiden Stößen.
	for z: float in [-0.6445, 0.6445]:
		_c(k, EISEN, Vector3(0, 0, z), Z, 0.827, 0.132, 28, 0.009)
		for s: float in [-1.0, 1.0]:
			k.mat(NAHT, 0.73, 0.48).push_dir(
				Vector3(0, 0, z + s * 0.05), Z)
			k.torus(0.82, 0.027, 28, 6).pop()
		for j: int in 12:
			var a := TAU * j / 12.0
			k.push(Vector3(0.824 * cos(a), 0.824 * sin(a), z),
				Vector3(0, 0, rad_to_deg(a)))
			_b(k, NAHT, Vector3.ZERO,
				Vector3(0.046, 0.091, 0.119), 0.013, 0.72)
			k.pop()

	# Stirndeckel und kräftige übergreifende Flanschaufnahme.
	_c(k, GRUND, Vector3(0, 0, -1.95), F, 0.737, 0.087, 28, 0.014)
	_c(k, DUNKELROT, Vector3(0, 0, -1.996), F, 0.56, 0.044, 24, 0.009)
	_c(k, EISEN, Vector3(0, 0, -2.024), F, 0.204, 0.082, 18, 0.007)
	_c(k, BLECH, Vector3(0, 0, 1.95), Z, 0.738, 0.089, 28, 0.014)
	_c(k, ROT, Vector3(0, 0, 1.996), Z, 0.586, 0.051, 24, 0.01)
	for i: int in 10:
		var a := TAU * i / 10.0
		_schraube(k, Vector3(cos(a) * 0.646, sin(a) * 0.646, -1.992),
			F, 0.029 if i != 4 else 0.036)

	# Vier Längsholme mit Querjochen, direkt unter den Laschen.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(sx * 0.684, sy * 0.684, 0),
				Vector3(0.101, 0.101, 3.94), 0.009)
			_b(k, STAHL, Vector3(sx * 0.731, sy * 0.641, 0.012),
				Vector3(0.034, 0.148, 3.867), 0.004)
			for z: float in [-1.05, 1.29]:
				_b(k, GRUND, Vector3(sx * 0.681, sy * 0.681, z),
					Vector3(0.164, 0.164, 0.136), 0.009)
				_steg(k, STAHL,
					Vector3(sx * 0.7, sy * 0.7, z),
					Vector3(sx * 0.494, sy * 0.494, z),
					0.089, 0.107)

	for z: float in [-1.05, 1.29]:
		for s: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(0, s * 0.716, z),
				Vector3(1.45, 0.079, 0.085))
			_b(k, EISEN, Vector3(s * 0.716, 0, z),
				Vector3(0.079, 1.45, 0.085))
			_b(k, GELB, Vector3(s * 0.83, 0, z),
				Vector3(0.104, 0.21, 0.143), 0.011)
			_schraube(k, Vector3(s * 0.875, 0, z), X * s, 0.034)

	# Verschieden zugeschnittene, tangential verschraubte Flickbleche.
	for i: int in 4:
		var a := [14.0, 147.0, 240.0, 318.0]
		var zwerte := [-1.39, -0.15, 0.29, 1.57]
		var winkel: float = a[i]
		var z: float = zwerte[i]
		k.push(Vector3(0, 0, z), Vector3(0, 0, winkel))
		k.push(Vector3(0.806, 0, 0), Vector3(5, 0, 0))
		_b(k, TUERKIS if i == 1 else BLECH, Vector3.ZERO,
			Vector3(0.081, 0.286, 0.389), 0.011)
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_schraube(k, Vector3(0.039, sy * 0.107, sz * 0.151),
					X, 0.023, MESSING if sy == sz else EISEN)
		k.pop()
		k.pop()

	# Einfüllstutzen mit außenliegendem Peilstab und umgebogenem Griff.
	_c(k, STAHL, Vector3(-0.257, 0.822, -1.432),
		U, 0.096, 0.26, 14, 0.009)
	_c(k, GELB, Vector3(-0.257, 0.953, -1.432),
		U, 0.119, 0.064, 10, 0.007)
	_c(k, BLANK, Vector3(-0.257, 0.984, -1.432),
		U, 0.025, 0.115, 8)
	_schlauch(k, ROT, PackedVector3Array([
		Vector3(-0.257, 1.018, -1.432),
		Vector3(-0.325, 1.036, -1.432),
		Vector3(-0.345, 0.997, -1.432),
		Vector3(-0.303, 0.964, -1.432)
	]), 0.018, 8, 2)

	# Handgeschriebene Betriebsnotiz auf dem Stirndeckel.
	_b(k, GELB, Vector3(0.076, 0.357, -2.018),
		Vector3(0.565, 0.154, 0.038), 0.006)
	_zettel(k, Vector3(0.076, 0.357, -2.039), "NICHT ZU", 0.067, -4)


# ---------------------------------------------------------------------------
# Wasseraufbereiter
# ---------------------------------------------------------------------------

static func _fass(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)
	k.mat(c, 0.04, 0.56).lathe(PackedVector2Array([
		Vector2(0, -0.471),
		Vector2(0.243, -0.471),
		Vector2(0.279, -0.445),
		Vector2(0.294, -0.354),
		Vector2(0.297, 0.301),
		Vector2(0.28, 0.392),
		Vector2(0.247, 0.429),
		Vector2(0.234, 0.449),
		Vector2(0, 0.449)
	]), 18)
	for y: float in [-0.295, 0.231]:
		_c(k, BLAU2, Vector3(0, y, 0), U,
			0.309, 0.051, 18, 0.006, 0.05)
	_c(k, EISEN, Vector3(0, 0.438, 0), U, 0.263, 0.049, 18, 0.006)
	_c(k, c, Vector3(0, 0.465, 0), U, 0.226, 0.032, 16, 0.004, 0.05)
	_c(k, KERAMIK, Vector3(0.114, 0.489, 0), U,
		0.054, 0.04, 10, 0.004, 0.05)
	k.pop()


static func _wasseraufbereiter(k: MeshKit) -> void:
	N.anschluesse(k, "wasseraufbereiter")
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "wasseraufbereiter", HALT)
	k.pop()

	for s: float in [-1.0, 1.0]:
		_winkel(k, Vector3(s * 0.616, 0, 0.398),
			2.018, s, EISEN, 0.092)
		_winkel(k, Vector3(s * 0.683, -0.266, -0.285),
			1.504, s, STAHL, 0.069)
		for y: float in [-0.931, -0.6, 0.438, 0.888]:
			_b(k, GRUND, Vector3(s * 0.629, y, 0.055),
				Vector3(0.094, 0.057, 0.731))
		_b(k, EISEN, Vector3(s * 0.614, 0, 0.346),
			Vector3(0.089, 1.885, 0.102))
		_steg(k, STAHL, Vector3(s * 0.615, -0.927, 0.36),
			Vector3(s * 0.664, -0.588, -0.282), 0.047, 0.045)

	for y: float in [-0.934, -0.602, 0.441]:
		_b(k, STAHL, Vector3(0, y, 0.026),
			Vector3(1.391, 0.055, 0.697), 0.007)
		_b(k, EISEN, Vector3(0, y - 0.017, -0.305),
			Vector3(1.42, 0.074, 0.043), 0.005)
	_b(k, EISEN, Vector3(0, 0.899, 0.357),
		Vector3(1.309, 0.078, 0.112))

	_fass(k, Vector3(-0.328, -0.115, 0.033), BLAU)
	_fass(k, Vector3(0.328, -0.115, 0.033), BLAU2)

	# Vorderer Querbügel und zwei örtlich mit Klebeband reparierte Haltegurtstücke.
	_b(k, BLECH, Vector3(0, -0.137, -0.27),
		Vector3(1.376, 0.074, 0.042), 0.004)
	_b(k, TUERKIS, Vector3(-0.444, -0.135, -0.288),
		Vector3(0.151, 0.088, 0.032), 0.004, 0.04)
	_b(k, BAND, Vector3(0.207, -0.139, -0.288),
		Vector3(0.121, 0.087, 0.03), 0.002, 0.03)
	_zettel(k, Vector3(-0.306, -0.136, -0.295), "ROH", 0.034, 4)
	_zettel(k, Vector3(0.392, -0.136, -0.295), "REIN", 0.034, -5)

	# Messingbögen führen die getrennten Wasserwege an die Normflansche.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.548, -0.926, -0.212),
			Vector3(0.19, 0.161, 0.139), 0.013)
		_schlauch(k, GUMMI if s < 0 else TUERKIS,
			PackedVector3Array([
				Vector3(s * 0.548, -0.926, -0.284),
				Vector3(s * 0.548, -0.926, -0.145),
				Vector3(s * 0.475, -0.828, -0.074),
				Vector3(s * 0.436, -0.681, -0.043),
				Vector3(s * 0.433, -0.518, -0.04)
			]), 0.045, 9)
		_schelle(k, Vector3(s * 0.548, -0.926, -0.18), Z, 0.046)
		_schelle(k, Vector3(s * 0.433, -0.647, -0.043), U, 0.046)

	# Filterkopf und gerippter Gartenfilter.
	_b(k, TUERKIS, Vector3(0.108, 0.814, 0.089),
		Vector3(0.391, 0.137, 0.192), 0.019)
	_b(k, STAHL, Vector3(0.107, 0.833, 0.26),
		Vector3(0.22, 0.103, 0.251), 0.007)
	_c(k, GLAS, Vector3(0.114, 0.617, 0.059),
		U, 0.119, 0.313, 16, 0.019, 0.12)
	_c(k, EISEN, Vector3(0.114, 0.755, 0.059),
		U, 0.143, 0.072, 14, 0.008)
	for i: int in 7:
		k.push(Vector3(0.114, 0.614, 0.059), Vector3(0, i * 360.0 / 7.0, 0))
		_b(k, BLAU2, Vector3(0.115, 0, 0),
			Vector3(0.025, 0.213, 0.025), 0.004, 0.07)
		k.pop()
	_c(k, MESSING, Vector3(0.114, 0.478, 0.059),
		U, 0.064, 0.063, 10)

	# Trichter mit zurücklaufendem Innenprofil auf dem linken Fass.
	_c(k, MESSING, Vector3(-0.384, 0.451, 0.032),
		U, 0.059, 0.239, 12)
	k.push(Vector3(-0.384, 0.643, 0.032), Vector3(0, 0, -5))
	k.mat(GELB, 0.14, 0.54).lathe(PackedVector2Array([
		Vector2(0.049, -0.137),
		Vector2(0.058, -0.058),
		Vector2(0.19, 0.121),
		Vector2(0.197, 0.15),
		Vector2(0.165, 0.15),
		Vector2(0.16, 0.129),
		Vector2(0.031, -0.051),
		Vector2(0.025, -0.137),
		Vector2(0.049, -0.137)
	]), 16)
	k.pop()

	_glas(k, Vector3(0.485, 0.583, -0.091), 0.112, 0.265, ROT)
	_schlauch(k, TUERKIS, PackedVector3Array([
		Vector3(-0.213, 0.359, 0.032),
		Vector3(-0.188, 0.552, -0.125),
		Vector3(-0.147, 0.806, -0.127),
		Vector3(-0.082, 0.814, 0.059)
	]), 0.032, 8)
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0.271, 0.813, 0.063),
		Vector3(0.43, 0.827, -0.03),
		Vector3(0.491, 0.761, -0.089),
		Vector3(0.485, 0.687, -0.091)
	]), 0.029, 8)
	_schelle(k, Vector3(0.485, 0.729, -0.091), U, 0.03)
	_b(k, GRUND, Vector3(0, 0.938, 0.1),
		Vector3(0.177, 0.154, 0.163), 0.012)
	_b(k, STAHL, Vector3(0, 0.922, 0.243),
		Vector3(0.105, 0.063, 0.224))
	_zettel(k, Vector3(0.105, 0.815, -0.011), "OK", 0.04, 6)


# ---------------------------------------------------------------------------
# Doppel-Flutlicht
# ---------------------------------------------------------------------------

static func _scheinwerfer(k: MeshKit, p: Vector3, c: Color,
		neigung: float) -> void:
	k.push(p, Vector3(neigung, 0, 0))
	k.push_dir(Vector3.ZERO, F)
	k.mat(c, 0.54, 0.51).lathe(PackedVector2Array([
		Vector2(0, -0.238),
		Vector2(0.074, -0.238),
		Vector2(0.127, -0.197),
		Vector2(0.189, -0.112),
		Vector2(0.225, 0.018),
		Vector2(0.231, 0.089),
		Vector2(0.207, 0.099),
		Vector2(0.187, 0.047),
		Vector2(0.149, -0.049),
		Vector2(0.081, -0.118),
		Vector2(0, -0.132)
	]), 22)
	k.mat(BLANK, 0.89, 0.17).lathe(PackedVector2Array([
		Vector2(0, -0.128),
		Vector2(0.087, -0.113),
		Vector2(0.161, -0.039),
		Vector2(0.202, 0.059),
		Vector2(0.209, 0.103),
		Vector2(0.181, 0.103),
		Vector2(0.173, 0.072),
		Vector2(0.134, -0.019),
		Vector2(0.07, -0.083),
		Vector2(0, -0.098)
	]), 20)
	k.pop()
	_c(k, GUMMI, Vector3(0, 0, -0.098), F,
		0.227, 0.043, 22, 0.005)
	k.mat(Color("ffedb9"), 0.12, 0.22, 0.9)
	k.push_dir(Vector3(0, 0, -0.122), F)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.024),
		Vector2(0.195, -0.024),
		Vector2(0.201, 0.001),
		Vector2(0.18, 0.022),
		Vector2(0.11, 0.038),
		Vector2(0, 0.045)
	]), 24).pop()
	k.mat(BLANK, 0.81, 0.31).push_dir(Vector3(0, 0, -0.122), F)
	k.torus(0.211, 0.018, 24, 6).pop()
	for i: int in 5:
		var a := TAU * i / 5.0
		_schraube(k, Vector3(cos(a) * 0.214, sin(a) * 0.214, -0.133),
			F, 0.012, EISEN)
	# Klammern des alten Scheinwerferrings.
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.219, 0, -0.073),
			Vector3(0.028, 0.069, 0.117), 0.004)
	_c(k, EISEN, Vector3(0, 0, 0.236), Z, 0.082, 0.072, 12)
	k.pop()


static func _flutlicht(k: MeshKit) -> void:
	N.anschluesse(k, "flutlicht")
	N.halter(k, "flutlicht", HALT)

	# Flaches, kreuzversteiftes Fußgestell.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.414, -0.809, 0),
			Vector3(0.091, 0.074, 0.546), 0.009)
		_b(k, GRUND, Vector3(0, -0.786, s * 0.169),
			Vector3(0.895, 0.056, 0.073))
		for t: float in [-1.0, 1.0]:
			_rohr(k, STAHL, Vector3(s * 0.414, -0.808, t * 0.18),
				Vector3(s * 0.032, -0.268, t * 0.025), 0.038, 10)
			_c(k, GUMMI, Vector3(s * 0.414, -0.842, t * 0.205),
				U, 0.06, 0.048, 10, 0.005, 0.02)
	_b(k, EISEN, Vector3(0, -0.749, 0),
		Vector3(0.188, 0.12, 0.394), 0.012)

	_c(k, STAHL, Vector3(0, -0.32, 0), U, 0.073, 0.928, 14, 0.006)
	_c(k, BLECH, Vector3(0, 0.153, 0), U, 0.053, 0.621, 14, 0.004)
	for y: float in [-0.274, 0.067, 0.323]:
		_c(k, GELB if y > 0 else EISEN, Vector3(0, y, 0),
			U, 0.095, 0.081, 12, 0.006)
		_c(k, EISEN, Vector3(0.086, y, 0), X, 0.025, 0.111, 8)
		_b(k, ROT, Vector3(0.136, y, 0),
			Vector3(0.038, 0.093, 0.03), 0.005)

	# Traverse und zwei einzeln verstellbare Autobeleuchtungen.
	_b(k, GELB, Vector3(0, 0.362, 0.027),
		Vector3(1.054, 0.09, 0.116), 0.009)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.265, 0.432, 0.054),
			Vector3(0.138, 0.191, 0.102), 0.009)
		_c(k, EISEN, Vector3(s * 0.265, 0.472, 0.067),
			X, 0.048, 0.246, 10)
		_scheinwerfer(k, Vector3(s * 0.265, 0.597, -0.047),
			ROT if s < 0 else TUERKIS, -4.0 if s < 0 else 5.0)
		_schlauch(k, GUMMI, PackedVector3Array([
			Vector3(s * 0.265, 0.6, 0.183),
			Vector3(s * 0.268, 0.468, 0.271),
			Vector3(s * 0.118, 0.342, 0.226),
			Vector3(0, 0.301, 0.045)
		]), 0.021, 8)

	# Umgedrehte Backform mit umgelegtem Rand und seitlichen Wangen.
	k.push(Vector3(0, 0.829, -0.045), Vector3(-5, 0, 0))
	_b(k, BLECH, Vector3.ZERO, Vector3(1.12, 0.038, 0.538),
		0.009, 0.72)
	_b(k, STAHL, Vector3(0, -0.041, 0.245),
		Vector3(1.107, 0.107, 0.044), 0.006)
	_b(k, BLANK, Vector3(0, -0.016, -0.26),
		Vector3(1.14, 0.052, 0.037), 0.008)
	for s: float in [-1.0, 1.0]:
		_b(k, GRUND, Vector3(s * 0.543, -0.071, 0),
			Vector3(0.039, 0.17, 0.515), 0.008)
		_b(k, EISEN, Vector3(s * 0.48, -0.1, 0.043),
			Vector3(0.124, 0.047, 0.079), 0.004)
		_schraube(k, Vector3(s * 0.539, -0.085, -0.081),
			s * X, 0.019)
	k.pop()
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0, -0.762, 0.024),
		Vector3(-0.088, -0.586, 0.096),
		Vector3(-0.094, -0.291, 0.069),
		Vector3(-0.067, 0.009, 0.098),
		Vector3(0, 0.333, 0.058)
	]), 0.018, 8)
	_b(k, GRUND, Vector3(0, -0.075, -0.072),
		Vector3(0.239, 0.137, 0.048), 0.009)
	_zettel(k, Vector3(0, -0.076, -0.098), "HEISS", 0.039, 5)


# ---------------------------------------------------------------------------
# Funkwerkstatt im offenen Metallregal
# ---------------------------------------------------------------------------

static func _platine(k: MeshKit, p: Vector3, farbe: Color,
		winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_b(k, farbe, Vector3.ZERO, Vector3(0.398, 0.277, 0.033),
		0.004, 0.14)
	for i: int in 4:
		var x := -0.137 + i * 0.088
		_b(k, KUPFER, Vector3(x, 0.006, -0.014),
			Vector3(0.022, 0.214, 0.023), 0.0, 0.75)
		_b(k, TEER, Vector3(x, 0.032, -0.036),
			Vector3(0.063, 0.092, 0.047), 0.003, 0.07)
		for s: float in [-1.0, 1.0]:
			_b(k, BLANK, Vector3(x + s * 0.027, -0.019, -0.035),
				Vector3(0.015, 0.033, 0.024), 0.001)
	for i: int in 3:
		_c(k, GELB if i == 1 else BLAU,
			Vector3(-0.114 + i * 0.112, -0.088, -0.047),
			F, 0.028, 0.08, 8, 0.003, 0.08)
	for s: float in [-1.0, 1.0]:
		_schraube(k, Vector3(s * 0.178, 0.117, -0.017), F, 0.012)
	k.pop()


static func _funkgeraet(k: MeshKit) -> void:
	N.anschluesse(k, "funkgeraet")
	k.push(Vector3(0, 0, -0.031))
	N.halter(k, "funkgeraet", HALT)
	k.pop()

	for s: float in [-1.0, 1.0]:
		_winkel(k, Vector3(s * 0.514, 0, 0.325), 1.598, s, EISEN)
		_winkel(k, Vector3(s * 0.548, -0.008, -0.237), 1.566, s, GRUND)
		for y: float in [-0.766, -0.336, 0.068, 0.728]:
			_b(k, STAHL, Vector3(s * 0.524, y, 0.035),
				Vector3(0.082, 0.058, 0.592))
			_schraube(k, Vector3(s * 0.546, y, -0.253),
				F, 0.017, MESSING)
	for y: float in [-0.767, -0.334, 0.069, 0.741]:
		_b(k, STAHL, Vector3(0, y, 0.037),
			Vector3(1.127, 0.049, 0.578), 0.006)
		_b(k, EISEN, Vector3(0, y - 0.014, -0.239),
			Vector3(1.131, 0.056, 0.043), 0.004)
	_steg(k, GRUND, Vector3(-0.514, -0.75, 0.304),
		Vector3(0.514, 0.733, 0.304), 0.053, 0.039)
	_steg(k, EISEN, Vector3(0.514, -0.75, 0.321),
		Vector3(-0.514, 0.733, 0.321), 0.053, 0.039)

	# Unteres Chassis mit ausgebauter Front.
	_b(k, GRUND, Vector3(-0.056, -0.554, 0.049),
		Vector3(0.87, 0.353, 0.421), 0.017)
	_b(k, EISEN, Vector3(-0.058, -0.541, -0.162),
		Vector3(0.887, 0.311, 0.056), 0.009)
	_instrument(k, Vector3(-0.305, -0.535, -0.205), 0.119, -4, -27)
	_c(k, GUMMI, Vector3(0.098, -0.538, -0.218),
		F, 0.121, 0.089, 16, 0.009, 0.06)
	_c(k, BLECH, Vector3(0.098, -0.538, -0.261),
		F, 0.092, 0.037, 16, 0.005)
	_b(k, TINTE, Vector3(0.098, -0.484, -0.279),
		Vector3(0.015, 0.065, 0.021), 0.002)
	for i: int in 3:
		_c(k, ROT if i == 1 else GELB,
			Vector3(0.29, -0.638 + i * 0.094, -0.211),
			F, 0.033, 0.067, 10, 0.004)
	_zettel(k, Vector3(-0.097, -0.679, -0.194), "AM", 0.033, 6)

	# Zwei freiliegende, über Blechlaschen gefasste Platinen.
	_b(k, GRUND, Vector3(0, -0.134, 0.023),
		Vector3(0.988, 0.382, 0.087), 0.009)
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.234, -0.129, -0.034),
			Vector3(0.317, 0.206, 0.063), 0.006)
		_platine(k, Vector3(s * 0.234, -0.131, -0.074),
			Color("426c51") if s < 0 else Color("697642"), s * 4.0)
	_schlauch(k, ROT, PackedVector3Array([
		Vector3(-0.331, -0.226, -0.102),
		Vector3(-0.178, -0.269, -0.205),
		Vector3(0.063, -0.221, -0.217),
		Vector3(0.167, -0.054, -0.102)
	]), 0.012, 7)
	_schlauch(k, GELB, PackedVector3Array([
		Vector3(-0.246, -0.053, -0.093),
		Vector3(-0.123, 0.008, -0.18),
		Vector3(0.175, 0.004, -0.167),
		Vector3(0.332, -0.188, -0.096)
	]), 0.012, 7)

	# Flasche als Spulenkörper, echte durchgehende Schraubenlinie.
	k.push(Vector3(-0.221, 0.099, 0.045))
	k.mat(GLAS, 0.12, 0.22).lathe(PackedVector2Array([
		Vector2(0, -0.015), Vector2(0.101, -0.015),
		Vector2(0.127, 0.014), Vector2(0.127, 0.328),
		Vector2(0.108, 0.37), Vector2(0.052, 0.423),
		Vector2(0.052, 0.512), Vector2(0, 0.512)
	]), 16)
	_c(k, ROT, Vector3(0, 0.508, 0), U, 0.065, 0.049, 12)
	var spule := PackedVector3Array()
	spule.append(Vector3(0.056, 0.018, -0.077))
	for i: int in 91:
		var a := TAU * i / 10.0
		spule.append(Vector3(cos(a) * 0.133, 0.038 + i * 0.0032,
			sin(a) * 0.133))
	spule.append(Vector3(0.055, 0.375, 0.01))
	k.mat(KUPFER, 0.84, 0.33).tube(spule, 0.0115, 6)
	k.pop()

	# Kleines Netzteil hinter dem Hörer.
	_b(k, TUERKIS, Vector3(0.254, 0.367, 0.167),
		Vector3(0.397, 0.534, 0.259), 0.015)
	for i: int in 5:
		_b(k, EISEN, Vector3(0.143 + i * 0.052, 0.415, 0.038),
			Vector3(0.026, 0.284, 0.033), 0.003)
	_zettel(k, Vector3(0.253, 0.2, 0.032), "OK 3/7", 0.039, -6)

	# Telefonhörer mit zwei unterschiedlich großen Muscheln.
	_b(k, MESSING, Vector3(0.292, 0.469, -0.043),
		Vector3(0.221, 0.054, 0.211), 0.007)
	_schlauch(k, TEER, PackedVector3Array([
		Vector3(0.233, 0.548, -0.172),
		Vector3(0.21, 0.47, -0.197),
		Vector3(0.239, 0.322, -0.209),
		Vector3(0.308, 0.225, -0.18)
	]), 0.047, 10)
	_c(k, GUMMI, Vector3(0.23, 0.549, -0.17), F,
		0.088, 0.142, 14, 0.013, 0.05)
	_c(k, EISEN, Vector3(0.309, 0.226, -0.17), F,
		0.101, 0.132, 14, 0.013)
	_c(k, BLECH, Vector3(0.309, 0.226, -0.234), F,
		0.076, 0.027, 12)
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0.332, 0.212, -0.179),
		Vector3(0.436, 0.126, -0.178),
		Vector3(0.456, -0.111, -0.169),
		Vector3(0.387, -0.272, -0.156),
		Vector3(0.313, -0.403, -0.135)
	]), 0.014, 7)

	# Kopfhörer am seitlichen Haken.
	_rohr(k, MESSING, Vector3(-0.545, 0.54, -0.225),
		Vector3(-0.455, 0.54, -0.316), 0.023, 8)
	_schlauch(k, EISEN, PackedVector3Array([
		Vector3(-0.577, 0.224, -0.267),
		Vector3(-0.594, 0.413, -0.266),
		Vector3(-0.531, 0.531, -0.277),
		Vector3(-0.436, 0.536, -0.285),
		Vector3(-0.37, 0.431, -0.272),
		Vector3(-0.369, 0.25, -0.268)
	]), 0.022, 8)
	for x: float in [-0.565, -0.377]:
		_c(k, GUMMI, Vector3(x, 0.237, -0.263),
			F, 0.072, 0.103, 12, 0.009, 0.03)
		_c(k, ROT, Vector3(x, 0.237, -0.315),
			F, 0.055, 0.035, 12, 0.005)

	for s: float in [-1.0, 1.0]:
		_b(k, GRUND, Vector3(s * 0.35, 0.734, 0.1),
			Vector3(0.161, 0.095, 0.164), 0.009)


# ---------------------------------------------------------------------------
# Steuerdüse mit segmentierter, innen offener Glocke
# ---------------------------------------------------------------------------

static func _steuerduese(k: MeshKit) -> void:
	N.anschluesse(k, "steuerduese")
	N.halter(k, "steuerduese", HALT)

	# Gekürzter Feuerlöscher, mit dem Ventilhals nach vorne.
	k.push_dir(Vector3.ZERO, Z)
	k.mat(ROT, 0.48, 0.57).lathe(PackedVector2Array([
		Vector2(0, -0.537),
		Vector2(0.078, -0.537),
		Vector2(0.096, -0.493),
		Vector2(0.166, -0.457),
		Vector2(0.203, -0.397),
		Vector2(0.212, -0.319),
		Vector2(0.212, -0.036),
		Vector2(0.189, 0.026),
		Vector2(0.124, 0.081),
		Vector2(0.116, 0.138),
		Vector2(0, 0.138)
	]), 20)
	k.pop()
	_c(k, MESSING, Vector3(0, 0, -0.517), Z,
		0.114, 0.075, 12, 0.006)
	_c(k, EISEN, Vector3(0, 0, 0.109), Z,
		0.151, 0.112, 16, 0.007)

	# Flacher geschweißter Montagerahmen mit diagonal angesetzten Laschen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.321, 0, -0.247),
			Vector3(0.067, 0.671, 0.065), 0.005)
		_b(k, GRUND, Vector3(0, s * 0.302, -0.249),
			Vector3(0.692, 0.068, 0.071), 0.006)
		for t: float in [-1.0, 1.0]:
			_steg(k, STAHL, Vector3(s * 0.324, t * 0.303, -0.25),
				Vector3(s * 0.13, t * 0.115, -0.25), 0.063, 0.059)
			_b(k, NAHT, Vector3(s * 0.29, t * 0.274, -0.275),
				Vector3(0.076, 0.063, 0.029), 0.008)

	for z: float in [-0.382, -0.084]:
		_c(k, BLECH, Vector3(0, 0, z), Z,
			0.228, 0.048, 20, 0.004, 0.81)
		_b(k, STAHL, Vector3(-0.219, 0.027, z),
			Vector3(0.057, 0.068, 0.073), 0.006)
		_schraube(k, Vector3(-0.244, 0.027, z), -X, 0.018)

	# Geflochtener Drahtkorb zwischen den Schellen.
	for i: int in 8:
		for s: float in [-1.0, 1.0]:
			var draht := PackedVector3Array()
			for j: int in 9:
				var a := TAU * i / 8.0 + s * j * 0.111
				var r := 0.217 if s < 0 else 0.221
				draht.append(Vector3(cos(a) * r, sin(a) * r,
					-0.382 + j * 0.03725))
			k.mat(STAHL if s < 0 else BLECH, 0.74, 0.53)
			k.tube(draht, 0.0105, 5)

	# Seitlich angesetzter Magnetventilblock.
	_b(k, TUERKIS, Vector3(0.263, 0, -0.348),
		Vector3(0.176, 0.149, 0.153), 0.012)
	_b(k, EISEN, Vector3(0.261, 0, -0.274),
		Vector3(0.14, 0.163, 0.056), 0.005)
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0.25, 0.055, -0.363),
		Vector3(0.25, 0.177, -0.421),
		Vector3(0.128, 0.194, -0.47),
		Vector3(0.047, 0.072, -0.496)
	]), 0.018, 8)
	_zettel(k, Vector3(0.26, 0, -0.427), "AUF", 0.029, -5)

	# Durchgehende tragende Glockenwand. Minimale radiale Stärke 0.041.
	k.push_dir(Vector3.ZERO, Z)
	k.mat(EISEN, 0.72, 0.51).lathe(PackedVector2Array([
		Vector2(0.123, 0.103),
		Vector2(0.151, 0.155),
		Vector2(0.175, 0.243),
		Vector2(0.234, 0.363),
		Vector2(0.324, 0.501),
		Vector2(0.401, 0.589),
		Vector2(0.403, 0.624),
		Vector2(0.355, 0.624),
		Vector2(0.352, 0.603),
		Vector2(0.277, 0.516),
		Vector2(0.188, 0.385),
		Vector2(0.13, 0.26),
		Vector2(0.106, 0.171),
		Vector2(0.079, 0.103),
		Vector2(0.123, 0.103)
	]), 24)
	k.pop()

	# Geschlossene Blechsegmente mit vier Längskanten pro Querschnitt.
	var radien := PackedFloat32Array([0.148, 0.179, 0.238, 0.329, 0.405])
	var tiefen := PackedFloat32Array([0.15, 0.244, 0.364, 0.502, 0.594])
	for i: int in 12:
		var punkte := PackedVector3Array()
		var dreiecke := PackedInt32Array()
		var a0 := TAU * i / 12.0 - 0.009
		var a1 := TAU * (i + 1) / 12.0 + 0.009
		for j: int in 5:
			var r := radien[j]
			var z := tiefen[j]
			var r_aussen := r + 0.012 + (0.004 if i % 3 == 1 else 0.0)
			var r_innen := r - 0.018
			punkte.append(Vector3(cos(a0) * r_aussen, sin(a0) * r_aussen, z))
			punkte.append(Vector3(cos(a1) * r_aussen, sin(a1) * r_aussen, z))
			punkte.append(Vector3(cos(a1) * r_innen, sin(a1) * r_innen, z))
			punkte.append(Vector3(cos(a0) * r_innen, sin(a0) * r_innen, z))
		for j: int in 4:
			for q: int in 4:
				var a := j * 4 + q
				var b := j * 4 + (q + 1) % 4
				dreiecke.append_array(PackedInt32Array([
					a, b + 4, b, a, a + 4, b + 4
				]))
		dreiecke.append_array(PackedInt32Array([
			0, 1, 2, 0, 2, 3,
			16, 18, 17, 16, 19, 18
		]))
		var farbe := STAHL
		if i % 4 == 0:
			farbe = GRUND
		elif i % 4 == 1:
			farbe = BLECH
		elif i % 4 == 2:
			farbe = Color("79695d")
		k.mat(farbe, 0.72, 0.54).raw(punkte, dreiecke, 25.0)

		var raupe := PackedVector3Array()
		for j: int in 5:
			var r := radien[j] + 0.01
			raupe.append(Vector3(cos(a0) * r, sin(a0) * r, tiefen[j]))
		k.mat(NAHT, 0.78, 0.44).tube(raupe, 0.013, 6)

	k.mat(BLANK, 0.8, 0.43).push_dir(Vector3(0, 0, 0.604), Z)
	k.torus(0.396, 0.023, 24, 6).pop()
	k.mat(STAHL, 0.7, 0.55).push_dir(Vector3(0, 0, 0.207), Z)
	k.torus(0.166, 0.019, 20, 6).pop()


# ---------------------------------------------------------------------------
# Pflanzregal mit Kanisterhälften und Rettungsfolie
# ---------------------------------------------------------------------------

static func _blatt(k: MeshKit, p: Vector3, richtung: Vector3,
		laenge: float, breite: float, c: Color) -> void:
	k.push_dir(p, richtung)
	k.mat(c, 0.01, 0.72).extrude(PackedVector2Array([
		Vector2(-0.012, -0.014),
		Vector2(-breite * 0.73, laenge * 0.23),
		Vector2(-breite, laenge * 0.53),
		Vector2(-breite * 0.55, laenge * 0.8),
		Vector2(0.004, laenge),
		Vector2(breite * 0.72, laenge * 0.72),
		Vector2(breite * 0.89, laenge * 0.38),
		Vector2(0.012, -0.014)
	]), 0.023, 0.0)
	k.pop()


static func _pflanze(k: MeshKit, p: Vector3, typ: int) -> void:
	var gruen := Color("49793a")
	var hell := Color("84a94d")
	if typ % 3 == 1:
		gruen = Color("326d46")
		hell = Color("669a54")
	elif typ % 3 == 2:
		gruen = Color("65813d")
		hell = Color("a1ae54")

	k.push(p, Vector3(0, 0, -5 if typ % 2 == 0 else 6))
	_rohr(k, gruen, Vector3(0, -0.025, 0),
		Vector3(0.008, 0.187, 0), 0.014, 6, 0.01)
	_blatt(k, Vector3(0, 0.032, 0),
		Vector3(-0.82, 0.53, -0.26), 0.178, 0.052, gruen)
	_blatt(k, Vector3(0, 0.061, 0),
		Vector3(0.85, 0.6, 0.17), 0.166, 0.051, hell)
	_blatt(k, Vector3(0.004, 0.103, 0),
		Vector3(-0.48, 0.84, 0.39), 0.158, 0.043, hell)
	_blatt(k, Vector3(0.006, 0.123, 0),
		Vector3(0.4, 0.91, -0.34), 0.164, 0.043, gruen)
	_blatt(k, Vector3(0.008, 0.157, 0),
		Vector3(-0.087, 1, -0.29), 0.143, 0.037, hell)
	k.pop()


static func _kanister(k: MeshKit, p: Vector3, c: Color, typ: int) -> void:
	k.push(p)
	# Gesägte Kanisterhälfte, Boden und vier echte Wandstücke.
	_b(k, c, Vector3(0, 0.023, 0),
		Vector3(0.523, 0.052, 0.366), 0.012, 0.03)
	for s: float in [-1.0, 1.0]:
		_b(k, c, Vector3(s * 0.245, 0.106, 0),
			Vector3(0.037, 0.203, 0.362), 0.008, 0.03)
		_b(k, c, Vector3(0, 0.1025, s * 0.165),
			Vector3(0.494, 0.204, 0.037), 0.007, 0.03)
		_b(k, c, Vector3(s * 0.15, 0.112, -0.181),
			Vector3(0.039, 0.146, 0.026), 0.005, 0.03)
	_b(k, Color("473729"), Vector3(0, 0.106, 0),
		Vector3(0.477, 0.141, 0.325), 0.015, 0.0, 0.96)
	for i: int in 3:
		var x := -0.166 + i * 0.14
		var z := -0.069 if i % 2 == 0 else 0.069
		k.mat(Color("5a4530"), 0.0, 0.96).push(Vector3(x, 0.171, z))
		k.ellipsoid(Vector3(0.059, 0.025, 0.041), 6, 3).pop()

	# Abgeschnittener Ausguss mit Schraubverschluss an der Schmalseite.
	_c(k, c, Vector3(0.195, 0.121, -0.182), F,
		0.044, 0.053, 9, 0.005, 0.04)
	_c(k, ROT if typ % 2 == 0 else GELB,
		Vector3(0.195, 0.121, -0.206), F,
		0.048, 0.032, 9, 0.003, 0.03)
	_b(k, BAND, Vector3(-0.057, 0.105, -0.184),
		Vector3(0.197, 0.061, 0.026), 0.003, 0.02)
	_schrift(k, Vector3(-0.057, 0.105, -0.197),
		str(typ + 1), 0.034)
	_pflanze(k, Vector3(-0.025, 0.169, 0.011), typ)
	k.pop()


static func _pflanzregal(k: MeshKit) -> void:
	N.anschluesse(k, "pflanzregal")
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "pflanzregal", HALT)
	k.pop()

	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.964, 0, 0.247),
			Vector3(0.091, 2.168, 0.028), 0.003)
		_b(k, EISEN, Vector3(s * 0.9915, 0, 0.21515),
			Vector3(0.028, 2.162, 0.091), 0.003)
		_b(k, GRUND, Vector3(s * 1.018, -0.019, -0.19),
			Vector3(0.074, 2.104, 0.028), 0.003)
		_b(k, GRUND, Vector3(s * 1.037, -0.019, -0.2159),
			Vector3(0.028, 2.098, 0.074), 0.003)
		for y: float in [-1.021, -0.351, 0.319, 0.995]:
			_b(k, STAHL, Vector3(s * 0.982, y, 0.025),
				Vector3(0.094, 0.058, 0.461), 0.004)
			_schraube(k, Vector3(s * 1.018, y, -0.205),
				F, 0.017, BLANK if y < 0 else MESSING)

	for y: float in [-1.021, -0.351, 0.319, 0.995]:
		_b(k, STAHL, Vector3(0, y, 0.018),
			Vector3(2.079, 0.049, 0.452), 0.006)
		_b(k, EISEN, Vector3(0, y - 0.016, -0.2),
			Vector3(2.102, 0.063, 0.034), 0.004)

	# Überlappend gefaltete Folienstreifen mit wechselnder Reflexion.
	for i: int in 12:
		var x := -0.902 + i * 0.164
		var winkel := -6.0 if i % 2 == 0 else 6.0
		k.push(Vector3(x, -0.01, 0.213), Vector3(0, winkel, 0))
		_b(k, Color("c6b577") if i % 3 != 1 else Color("a99d71"),
			Vector3.ZERO, Vector3(0.184, 2.054, 0.027),
			0.003, 0.85, 0.32)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_b(k, BAND, Vector3(s * 0.926, 0, 0.193),
			Vector3(0.071, 2.063, 0.031), 0.003, 0.03)
		for y: float in [-0.815, -0.158, 0.613]:
			_b(k, BLECH, Vector3(s * 0.928, y, 0.176),
				Vector3(0.082, 0.04, 0.029), 0.003)

	# Neun Pflanzgefäße aus unterschiedlich gefärbten Kanistern.
	for reihe: int in 3:
		var y := -1.002 + reihe * 0.67
		for spalte: int in 3:
			var x := (spalte - 1) * 0.632
			var typ := reihe * 3 + spalte
			var farbe := KERAMIK
			match typ:
				0, 7: farbe = TUERKIS
				1, 5: farbe = GELB
				2: farbe = ROT
				3, 8: farbe = BLAU2
				4: farbe = GRUND
			_kanister(k, Vector3(x, y, 0.009), farbe, typ)

	# Tropfleitung auf der Rückseite, mit einzelnen Abgängen ins Erdreich.
	_c(k, TUERKIS, Vector3(-0.9, 0.017, 0.1),
		U, 0.035, 2.068, 10, 0.003, 0.07)
	for reihe: int in 3:
		var y := -0.721 + reihe * 0.67
		_rohr(k, GUMMI, Vector3(-0.917, y, 0.133),
			Vector3(0.839, y, 0.133), 0.021, 8, 0.04)
		_b(k, GELB, Vector3(-0.9, y, 0.116),
			Vector3(0.077, 0.07, 0.076), 0.006)
		for spalte: int in 3:
			var x := (spalte - 1) * 0.632 + 0.103
			_schlauch(k, GUMMI, PackedVector3Array([
				Vector3(x, y, 0.133),
				Vector3(x, y - 0.032, 0.074),
				Vector3(x - 0.023, y - 0.071, 0.033),
				Vector3(x - 0.023, y - 0.134, 0.033)
			]), 0.011, 6, 2)
			_c(k, GELB, Vector3(x, y, 0.133), X,
				0.029, 0.042, 8, 0.002, 0.06)

	# Lichterkette unter den drei oberen Böden.
	for reihe: int in 3:
		var y := -0.383 + reihe * 0.67
		var kabel := PackedVector3Array()
		for i: int in 13:
			var x := -0.978 + i * 0.163
			var durchhang := 0.023 if i % 2 == 1 else 0.0
			kabel.append(Vector3(x, y - durchhang, -0.139))
		k.mat(GUMMI, 0.02, 0.82).tube(kabel, 0.012, 6)
		for i: int in 6:
			var x := -0.815 + i * 0.326
			_c(k, EISEN, Vector3(x, y - 0.035, -0.139),
				U, 0.025, 0.046, 8, 0.002)
			k.mat(Color("ffe4a0") if i % 3 != 0 else Color("d5ecbb"),
				0.06, 0.29, 0.68)
			k.push(Vector3(x, y - 0.068, -0.139))
			k.ellipsoid(Vector3(0.029, 0.038, 0.029), 6, 4).pop()

	# Kabelkanal und Einspeisung unter dem obersten Winkel.
	_b(k, GRUND, Vector3(0.6, 0.991, 0.1),
		Vector3(0.183, 0.139, 0.151), 0.009)
	_b(k, EISEN, Vector3(0.949, 0.305, -0.14),
		Vector3(0.05, 1.417, 0.055), 0.004)
	_schlauch(k, GUMMI, PackedVector3Array([
		Vector3(0.6, 0.984, 0.069),
		Vector3(0.716, 0.952, -0.066),
		Vector3(0.91, 0.939, -0.136),
		Vector3(0.949, 0.879, -0.14)
	]), 0.016, 7)
	_b(k, TUERKIS, Vector3(-0.9, 1.001, 0.1),
		Vector3(0.139, 0.112, 0.134), 0.009)
	_zettel(k, Vector3(-0.379, 0.98, -0.219), "OK 3/7", 0.039, -4)

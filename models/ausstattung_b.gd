extends RefCounted
## Anselm Frey – Bordtechnik, Frachtraum und Schottbeschlaege.

const STAHL := Color("899397")
const GUSS := Color("48545a")
const GRAPHIT := Color("273137")
const GUMMI := Color("171e22")
const ELFENBEIN := Color("d9d5bd")
const GELB := Color("e6ad36")
const ROT := Color("b34632")
const PETROL := Color("36777a")
const MESSING := Color("b68a47")


static func ids() -> PackedStringArray:
	return [
		"frachtcontainer",
		"lampe_lang",
		"warnlampe",
		"lueftung",
		"rohrbuendel",
		"schaltkasten",
		"griffstange",
		"schott_rahmen",
		"luke_rahmen",
		"hangartor_segment"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"frachtcontainer": _frachtcontainer(k)
		"lampe_lang": _lampe_lang(k)
		"warnlampe": _warnlampe(k)
		"lueftung": _lueftung(k)
		"rohrbuendel": _rohrbuendel(k)
		"schaltkasten": _schaltkasten(k)
		"griffstange": _griffstange(k)
		"schott_rahmen": _schott_rahmen(k)
		"luke_rahmen": _luke_rahmen(k)
		"hangartor_segment": _hangartor_segment(k)
	return k.recenter()


# Gemeinsame Beschlaege und Markierungen.

static func _schrift(k: MeshKit, pos: Vector3, text: String, hoehe: float, farbe: Color) -> void:
	k.mat(farbe, 0.05, 0.72)
	k.push(pos, Vector3(0, 180, 0)).label(text, hoehe).pop()


static func _bolzen(k: MeshKit, pos: Vector3, radius: float) -> void:
	k.mat(STAHL, 0.82, 0.38).bolt(pos, Vector3.FORWARD, radius)


static func _scheibe(k: MeshKit, pos: Vector3, radius: float, tiefe: float, seiten: int) -> void:
	k.push_dir(pos, Vector3.FORWARD)
	k.cyl(radius, tiefe, seiten, minf(tiefe * 0.18, radius * 0.12))
	k.pop()


static func _riss(k: MeshKit, punkte: PackedVector3Array, radius: float) -> void:
	k.mat(Color("11171a"), 0.0, 0.94)
	k.tube(punkte, radius, 4, true)


static func _warnband(k: MeshKit, breite: float, hoehe: float, anzahl: int, tiefe: float) -> void:
	k.mat(GRAPHIT, 0.28, 0.65)
	k.box(Vector3(breite, hoehe, tiefe), 0.001)
	var schritt := breite / float(anzahl)
	var versatz := minf(hoehe * 0.65, schritt * 0.42)
	var halb := hoehe * 0.44
	var streifen := PackedVector2Array([
		Vector2(-schritt * 0.22 - versatz * 0.5, -halb),
		Vector2(schritt * 0.22 - versatz * 0.5, -halb),
		Vector2(schritt * 0.22 + versatz * 0.5, halb),
		Vector2(-schritt * 0.22 + versatz * 0.5, halb)
	])
	k.mat(GELB, 0.12, 0.62)
	for i: int in range(anzahl):
		var x := (float(i) + 0.5) * schritt - breite * 0.5
		k.push(Vector3(x, 0, -tiefe * 0.5 - 0.0025))
		k.extrude(streifen, 0.005, 0.0)
		k.pop()


# ISO-aehnlicher Kurzcontainer mit trapezfoermigen Sicken.

static func _sicken(k: MeshKit, anzahl: int, breite: float, laenge: float, hoehe: float) -> void:
	var teilung := breite / float(anzahl)
	var profil := PackedVector2Array([
		Vector2(-teilung * 0.41, -0.006),
		Vector2(teilung * 0.41, -0.006),
		Vector2(teilung * 0.25, hoehe),
		Vector2(-teilung * 0.25, hoehe)
	])
	for i: int in range(anzahl):
		var x := -breite * 0.5 + (float(i) + 0.5) * teilung
		k.push(Vector3(x, 0, 0))
		k.extrude(profil, laenge, 0.005)
		k.pop()


static func _frachtcontainer(k: MeshKit) -> void:
	var lack := Color("396b76")
	var rippen := Color("487f88")
	var rahmen := Color("31545e")

	# Dicht verschweisster Innenkoerper.
	k.mat(lack, 0.48, 0.61)
	k.box(Vector3(2.256, 1.074, 1.068), 0.018)

	# Dach, Boden und rueckwaertige Sicken.
	k.mat(rippen, 0.46, 0.57)
	k.push(Vector3(0, 0.535, 0))
	_sicken(k, 14, 2.19, 1.046, 0.039)
	k.pop()
	k.push(Vector3(0, -0.535, 0), Vector3(180, 0, 0))
	_sicken(k, 8, 2.17, 1.038, 0.031)
	k.pop()
	k.push(Vector3(0, 0, 0.534), Vector3(90, 0, 0))
	_sicken(k, 14, 2.19, 1.038, 0.037)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(rippen, 0.46, 0.57)
		k.push(Vector3(s * 1.128, 0, 0), Vector3(90, s * 90, 0))
		_sicken(k, 6, 1.01, 1.028, 0.038)
		k.pop()

	# Laengstraeger und Eckpfosten.
	for sy: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.mat(rahmen, 0.62, 0.51)
			k.box(Vector3(2.32, 0.086, 0.083), 0.011,
				Vector3(0, sy * 0.551, sz * 0.551))
		for sx: float in [-1.0, 1.0]:
			k.mat(rahmen, 0.62, 0.51)
			k.box(Vector3(0.083, 0.085, 1.088), 0.01,
				Vector3(sx * 1.15, sy * 0.55, 0))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.mat(rahmen, 0.68, 0.48)
			k.box(Vector3(0.085, 1.105, 0.084), 0.011,
				Vector3(sx * 1.15, 0, sz * 0.55))
			for sy: float in [-1.0, 1.0]:
				k.mat(Color("727e7e"), 0.76, 0.46)
				k.box(Vector3(0.128, 0.112, 0.128), 0.016,
					Vector3(sx * 1.136, sy * 0.544, sz * 0.536))
				k.mat(GUMMI, 0.15, 0.83)
				k.box(Vector3(0.057, 0.025, 0.009), 0.0,
					Vector3(sx * 1.136, sy * 0.544, sz * 0.597))

	# Zwei getrennte Tueren mit Mittelnaht und aufgesetzten Sicken.
	k.mat(GUMMI, 0.12, 0.8)
	k.box(Vector3(2.196, 1.026, 0.014), 0.003, Vector3(0, 0, -0.536))
	for s: float in [-1.0, 1.0]:
		k.mat(lack, 0.5, 0.6)
		k.box(Vector3(1.075, 1.004, 0.02), 0.008,
			Vector3(s * 0.548, 0, -0.546))
		k.mat(rippen, 0.5, 0.55)
		k.push(Vector3(s * 0.605, 0, -0.555), Vector3(-90, 0, 0))
		_sicken(k, 5, 0.82, 0.93, 0.017)
		k.pop()

		# Drehstangen, Lagerboecke und Verriegelungshebel.
		var x := s * 0.119
		k.mat(STAHL, 0.78, 0.44)
		k.push(Vector3(x, 0, -0.574)).cyl(0.014, 1.025, 10, 0.002).pop()
		for y: float in [-0.445, -0.135, 0.135, 0.445]:
			k.mat(GUSS, 0.72, 0.46)
			k.box(Vector3(0.082, 0.047, 0.039), 0.006,
				Vector3(x, y, -0.573))
		for y: float in [-0.32, 0.32]:
			k.mat(STAHL, 0.66, 0.48)
			k.box(Vector3(0.117, 0.053, 0.034), 0.005,
				Vector3(s * 1.047, y, -0.571))
			k.mat(GUSS, 0.65, 0.5)
			k.push(Vector3(s * 1.09, y, -0.578))
			k.cyl(0.019, 0.087, 8, 0.002)
			k.pop()
		k.mat(GELB, 0.38, 0.53)
		k.push(Vector3(x, -0.225, -0.585), Vector3(0, 0, s * 5.0))
		k.box(Vector3(0.251, 0.033, 0.021), 0.006,
			Vector3(s * 0.107, 0, 0))
		k.pop()
		k.mat(GRAPHIT, 0.55, 0.6)
		k.box(Vector3(0.042, 0.079, 0.028), 0.004,
			Vector3(s * 0.302, -0.21, -0.582))

	# Nummernschild und Gefahrgutmarkierung.
	k.mat(ELFENBEIN, 0.15, 0.65)
	k.box(Vector3(0.698, 0.18, 0.014), 0.005,
		Vector3(0.625, 0.306, -0.575))
	_schrift(k, Vector3(0.625, 0.315, -0.587), "AF-7316", 0.094, GRAPHIT)
	k.push(Vector3(-0.608, -0.337, -0.576))
	_warnband(k, 0.59, 0.067, 6, 0.01)
	k.pop()
	k.mat(Color("24434b"), 0.45, 0.69)
	k.box(Vector3(0.47, 0.127, 0.014), 0.004,
		Vector3(-0.633, 0.318, -0.575))
	_schrift(k, Vector3(-0.633, 0.318, -0.587), "22G1", 0.076, ELFENBEIN)


# Deckenleuchte mit getrennten Lichtkammern und ausgefallenem Segment.

static func _lampe_lang(k: MeshKit) -> void:
	k.mat(GUSS, 0.62, 0.48)
	k.box(Vector3(1.178, 0.043, 0.154), 0.011,
		Vector3(0, 0.0165, 0))
	k.mat(GRAPHIT, 0.38, 0.65)
	k.box(Vector3(1.115, 0.022, 0.137), 0.006,
		Vector3(0, -0.008, 0))

	# Zwei Montagefuesse mit ebener Anschlagflaeche.
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.72, 0.43)
		k.box(Vector3(0.132, 0.017, 0.123), 0.004,
			Vector3(s * 0.401, 0.0415, 0))
		k.mat(PETROL, 0.42, 0.54)
		k.box(Vector3(0.059, 0.076, 0.16), 0.011,
			Vector3(s * 0.5705, 0, 0))
		k.mat(GUMMI, 0.08, 0.77)
		k.box(Vector3(0.012, 0.066, 0.15), 0.003,
			Vector3(s * 0.536, -0.002, 0))
		_bolzen(k, Vector3(s * 0.572, 0.006, -0.08), 0.006)

	# Laengs laufende Schutzlippen.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("738084"), 0.64, 0.46)
		k.box(Vector3(1.071, 0.037, 0.012), 0.003,
			Vector3(0, -0.022, s * 0.068))

	for i: int in range(6):
		var x := (float(i) - 2.5) * 0.174
		var ausgefallen := i == 4
		var diffusor := Color("617477") if ausgefallen else Color("bce6e3")
		var licht := 0.0 if ausgefallen else 0.83
		k.mat(diffusor, 0.02, 0.25, licht)
		k.box(Vector3(0.168, 0.035, 0.113), 0.012,
			Vector3(x, -0.0325, 0))
		if i < 5:
			k.mat(GUSS, 0.62, 0.48)
			k.box(Vector3(0.008, 0.029, 0.125), 0.002,
				Vector3(x + 0.087, -0.029, 0))
		if not ausgefallen:
			for z: float in [-0.026, 0.026]:
				k.mat(Color("e5fff4"), 0.0, 0.22, 1.0)
				k.box(Vector3(0.146, 0.003, 0.012), 0.001,
					Vector3(x, -0.049, z))

	# Riss im dunklen Diffusor.
	_riss(k, PackedVector3Array([
		Vector3(0.206, -0.0505, -0.039),
		Vector3(0.232, -0.0505, -0.012),
		Vector3(0.226, -0.0505, 0.004),
		Vector3(0.269, -0.0505, 0.017),
		Vector3(0.281, -0.0505, 0.042)
	]), 0.0017)

	k.mat(GRAPHIT, 0.25, 0.65)
	k.box(Vector3(0.182, 0.027, 0.006), 0.002,
		Vector3(-0.329, 0.015, -0.077))
	_schrift(k, Vector3(-0.329, 0.015, -0.084), "LUX-6", 0.018, ELFENBEIN)
	k.mat(Color("a8efb5"), 0.0, 0.26, 0.68)
	_scheibe(k, Vector3(0.493, 0.014, -0.078), 0.005, 0.008, 10)


# Rundum-Warnlicht mit gerippter Fresnellinse und Stahlkorb.

static func _warnlampe(k: MeshKit) -> void:
	k.mat(GUSS, 0.72, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.09),
		Vector2(0.073, -0.09),
		Vector2(0.079, -0.085),
		Vector2(0.079, -0.076),
		Vector2(0.068, -0.071),
		Vector2(0.063, -0.052),
		Vector2(0.063, -0.044),
		Vector2(0, -0.044)
	]), 20)

	k.mat(GELB, 0.36, 0.54)
	k.push(Vector3(0, -0.056, 0)).cyl(0.065, 0.012, 20, 0.002).pop()
	k.mat(GUMMI, 0.1, 0.7)
	k.push(Vector3(0, -0.042, 0)).torus(0.052, 0.005, 20, 6).pop()

	k.mat(Color("ff761c"), 0.04, 0.23, 0.95)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.044),
		Vector2(0.048, -0.044),
		Vector2(0.052, -0.037),
		Vector2(0.052, 0.033),
		Vector2(0.049, 0.047),
		Vector2(0.042, 0.058),
		Vector2(0.031, 0.066),
		Vector2(0.016, 0.071),
		Vector2(0, 0.073)
	]), 20, 47.0)
	k.mat(Color("ffad3f"), 0.0, 0.21, 1.0)
	for y: float in [-0.029, -0.013, 0.003, 0.019, 0.035]:
		k.push(Vector3(0, y, 0)).torus(0.0515, 0.0021, 20, 5).pop()

	k.mat(Color("667478"), 0.78, 0.41)
	for y: float in [-0.035, 0.026]:
		k.push(Vector3(0, y, 0)).torus(0.061, 0.0037, 20, 6).pop()
	for i: int in range(6):
		var knick := 0.007 if i == 4 else 0.0
		k.push(Vector3.ZERO, Vector3(0, float(i) * 60.0, 0))
		k.tube(PackedVector3Array([
			Vector3(0.062, -0.049, 0),
			Vector3(0.062, -0.021, 0),
			Vector3(0.062 + knick, 0.012, knick),
			Vector3(0.061, 0.039, 0),
			Vector3(0.054, 0.059, 0),
			Vector3(0.038, 0.075, 0),
			Vector3(0.016, 0.083, 0)
		]), 0.0035, 6)
		k.pop()
	k.mat(GUSS, 0.68, 0.45)
	k.push(Vector3(0, 0.084, 0)).cyl(0.021, 0.012, 14, 0.002).pop()

	for i: int in range(3):
		var a := TAU * float(i) / 3.0
		k.mat(STAHL, 0.82, 0.39)
		k.bolt(Vector3(cos(a) * 0.071, -0.075, sin(a) * 0.071),
			Vector3.UP, 0.004)


# Quadratischer Luefterkasten mit freiem Ringkanal.

static func _lueftung(k: MeshKit) -> void:
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	for i: int in range(40):
		var a := TAU * float(i) / 40.0
		var d := Vector2.from_angle(a)
		aussen.push_back(d * (0.4 / maxf(absf(d.x), absf(d.y))))
		innen.push_back(d * 0.341)

	k.mat(Color("61757b"), 0.55, 0.54)
	k.push(Vector3(0, 0, 0.008)).frame(aussen, innen, 0.104).pop()

	k.mat(GRAPHIT, 0.54, 0.59)
	k.push_dir(Vector3(0, 0, 0.008), Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(0.348, -0.05),
		Vector2(0.348, 0.05),
		Vector2(0.339, 0.058),
		Vector2(0.321, 0.058),
		Vector2(0.315, 0.051),
		Vector2(0.315, -0.05),
		Vector2(0.348, -0.05)
	]), 32)
	k.pop()

	# Dunkler Kanalabschluss und rueckseitige Motorstreben.
	k.mat(Color("111a1e"), 0.12, 0.88)
	_scheibe(k, Vector3(0, 0, 0.054), 0.32, 0.009, 32)
	for i: int in range(4):
		k.mat(GUSS, 0.58, 0.56)
		k.push(Vector3(0, 0, 0.035), Vector3(0, 0, float(i) * 90.0 + 45.0))
		k.box(Vector3(0.275, 0.025, 0.021), 0.004,
			Vector3(0.181, 0, 0))
		k.pop()

	# Gebogene Schaufeln, eine davon abgebrochen.
	for i: int in range(7):
		var blatt := PackedVector2Array([
			Vector2(0.064, -0.025),
			Vector2(0.143, -0.057),
			Vector2(0.226, -0.05),
			Vector2(0.286, -0.006),
			Vector2(0.296, 0.036),
			Vector2(0.275, 0.086),
			Vector2(0.233, 0.076),
			Vector2(0.169, 0.035),
			Vector2(0.103, 0.028),
			Vector2(0.068, 0.035)
		])
		if i == 2:
			blatt = PackedVector2Array([
				Vector2(0.064, -0.025),
				Vector2(0.143, -0.057),
				Vector2(0.201, -0.048),
				Vector2(0.187, -0.016),
				Vector2(0.208, -0.004),
				Vector2(0.167, 0.035),
				Vector2(0.103, 0.028),
				Vector2(0.068, 0.035)
			])
		k.mat(Color("77878a"), 0.69, 0.46)
		k.push(Vector3(0, 0, 0.003), Vector3(0, 0, float(i) * 360.0 / 7.0))
		k.push(Vector3.ZERO, Vector3(13, 0, 0))
		k.extrude(blatt, 0.012, 0.003)
		k.pop()
		k.pop()

	k.mat(GUSS, 0.69, 0.45)
	_scheibe(k, Vector3(0, 0, 0.008), 0.096, 0.068, 20)
	k.mat(PETROL, 0.42, 0.51)
	_scheibe(k, Vector3(0, 0, -0.026), 0.073, 0.014, 20)
	_bolzen(k, Vector3(0, 0, -0.033), 0.015)

	# Schutzgitter mit einer eingedrueckten Lamelle.
	k.mat(STAHL, 0.74, 0.42)
	for i: int in range(-6, 7):
		var y := float(i) * 0.049
		var w := sqrt(0.329 * 0.329 - y * y)
		if i == -2:
			k.tube(PackedVector3Array([
				Vector3(-w, y, -0.052),
				Vector3(-0.135, y, -0.052),
				Vector3(-0.048, y + 0.019, -0.04),
				Vector3(0.052, y + 0.004, -0.045),
				Vector3(w, y, -0.052)
			]), 0.006, 6)
		else:
			k.box(Vector3(w * 2.0, 0.012, 0.013), 0.0025,
				Vector3(0, y, -0.052))
	for x: float in [-0.166, 0.166]:
		k.mat(GUSS, 0.72, 0.44)
		k.box(Vector3(0.015, 0.569, 0.012), 0.003,
			Vector3(x, 0, -0.042))

	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(sx * 0.357, sy * 0.357, -0.044), 0.012)
	k.mat(GRAPHIT, 0.23, 0.67)
	k.box(Vector3(0.176, 0.04, 0.007), 0.002,
		Vector3(0, -0.371, -0.047))
	_schrift(k, Vector3(0, -0.371, -0.052), "V-08", 0.027, ELFENBEIN)


# Vier parallele Medienleitungen mit offenen Flanschenden.

static func _rohrflansch(k: MeshKit, x: float, y: float, richtung: float, r: float) -> void:
	k.push_dir(Vector3(x, y, 0), Vector3(richtung, 0, 0))
	k.mat(STAHL, 0.79, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(r - 0.007, -0.057),
		Vector2(r + 0.006, -0.057),
		Vector2(r + 0.013, -0.037),
		Vector2(r + 0.029, -0.031),
		Vector2(r + 0.029, -0.005),
		Vector2(r + 0.024, 0),
		Vector2(r - 0.007, 0),
		Vector2(r - 0.007, -0.057)
	]), 14)
	k.mat(GUMMI, 0.05, 0.77)
	k.push(Vector3(0, 0.0007, 0))
	k.lathe(PackedVector2Array([
		Vector2(r + 0.008, -0.002),
		Vector2(r + 0.008, 0.003),
		Vector2(r - 0.005, 0.003),
		Vector2(r - 0.005, -0.002),
		Vector2(r + 0.008, -0.002)
	]), 12)
	k.pop()
	k.mat(GRAPHIT, 0.52, 0.61)
	for i: int in range(4):
		var a := float(i) * PI * 0.5 + PI * 0.25
		var p := Vector3(cos(a) * (r + 0.018), 0.001, sin(a) * (r + 0.018))
		k.push(p).cyl(0.0055, 0.004, 6, 0.0).pop()
	k.pop()


static func _rohrbuendel(k: MeshKit) -> void:
	var farben: Array[Color] = [
		Color("497679"), Color("a45a39"), Color("7d8988"), Color("52626a")
	]
	var radien: Array[float] = [0.048, 0.041, 0.052, 0.038]
	for i: int in range(4):
		var y := (1.5 - float(i)) * 0.171
		var r := radien[i]
		k.mat(farben[i], 0.58, 0.55)
		k.push_dir(Vector3(0, y, 0), Vector3.RIGHT)
		k.lathe(PackedVector2Array([
			Vector2(r, -0.957),
			Vector2(r, 0.957),
			Vector2(r - 0.007, 0.957),
			Vector2(r - 0.007, -0.957),
			Vector2(r, -0.957)
		]), 14)
		k.pop()

		for s: float in [-1.0, 1.0]:
			_rohrflansch(k, s * 0.9963, y, s, r)
			k.mat(GELB if i != 1 else ELFENBEIN, 0.17, 0.62)
			k.push_dir(Vector3(s * 0.777, y, 0), Vector3.RIGHT)
			k.cyl(r + 0.0028, 0.032, 12, 0.001)
			k.pop()

	# An der Wand verschraubte Tragschienen und geteilte Rohrschellen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.576
		k.mat(GUSS, 0.72, 0.47)
		k.box(Vector3(0.103, 0.715, 0.035), 0.007,
			Vector3(x, 0, 0.085))
		k.mat(GRAPHIT, 0.54, 0.61)
		k.box(Vector3(0.068, 0.66, 0.028), 0.004,
			Vector3(x, 0, 0.059))
		for i: int in range(4):
			var y := (1.5 - float(i)) * 0.171
			var r := radien[i]
			k.mat(Color("8e9997"), 0.77, 0.41)
			k.push_dir(Vector3(x, y, 0), Vector3.RIGHT)
			k.lathe(PackedVector2Array([
				Vector2(r + 0.008, -0.025),
				Vector2(r + 0.008, 0.025),
				Vector2(r - 0.002, 0.025),
				Vector2(r - 0.002, -0.025),
				Vector2(r + 0.008, -0.025)
			]), 12)
			k.pop()
			k.mat(GUSS, 0.66, 0.5)
			k.box(Vector3(0.05, 0.025, 0.059), 0.003,
				Vector3(x, y, 0.042))
		for y: float in [-0.332, 0.332]:
			_bolzen(k, Vector3(x, y, 0.0675), 0.009)


# Offener Verteiler mit ausgeschwenkter linker Servicetuer.

static func _schaltkasten(k: MeshKit) -> void:
	var emaille := Color("788986")
	k.mat(emaille, 0.45, 0.59)
	k.box(Vector3(0.6, 0.8, 0.025), 0.009,
		Vector3(0, 0, 0.1125))
	k.mat(GRAPHIT, 0.48, 0.61)
	k.box(Vector3(0.562, 0.762, 0.014), 0.004,
		Vector3(0, 0, 0.095))

	for s: float in [-1.0, 1.0]:
		k.mat(emaille, 0.45, 0.58)
		k.box(Vector3(0.023, 0.783, 0.113), 0.005,
			Vector3(s * 0.2885, 0, 0.0535))
		k.box(Vector3(0.57, 0.023, 0.113), 0.005,
			Vector3(0, s * 0.3885, 0.0535))

	k.mat(GUMMI, 0.08, 0.78)
	k.push(Vector3(0, 0, -0.002))
	k.frame(MeshKit.round_rect(0.583, 0.783, 0.016, 3),
		MeshKit.round_rect(0.555, 0.755, 0.009, 3), 0.012)
	k.pop()

	# Obere und untere Hutschiene.
	for y: float in [-0.071, 0.19]:
		k.mat(STAHL, 0.75, 0.42)
		k.box(Vector3(0.498, 0.055, 0.028), 0.004,
			Vector3(0, y, 0.072))
		k.mat(GUSS, 0.67, 0.53)
		k.box(Vector3(0.484, 0.017, 0.013), 0.002,
			Vector3(0, y, 0.055))

	# Porzellansicherungen mit einzelnen farbigen Kippschaltern.
	for i: int in range(5):
		var x := -0.194 + float(i) * 0.097
		k.mat(Color("c5c6b7"), 0.09, 0.65)
		k.box(Vector3(0.083, 0.153, 0.073), 0.006,
			Vector3(x, 0.19, 0.033))
		k.mat(GRAPHIT, 0.18, 0.62)
		k.box(Vector3(0.056, 0.063, 0.011), 0.003,
			Vector3(x, 0.188, -0.006))
		var schalter := ROT if i == 3 else PETROL
		k.mat(schalter, 0.22, 0.51)
		var winkel := -24.0 if i == 3 else 24.0
		k.push(Vector3(x, 0.188, -0.016), Vector3(winkel, 0, 0))
		k.box(Vector3(0.046, 0.032, 0.022), 0.004)
		k.pop()
		k.mat(MESSING, 0.74, 0.39)
		_scheibe(k, Vector3(x, 0.247, -0.005), 0.009, 0.007, 8)
		k.mat(GRAPHIT, 0.2, 0.67)
		k.box(Vector3(0.041, 0.008, 0.004), 0.0,
			Vector3(x, 0.134, -0.005))

	# Klemmleiste und Relais.
	k.mat(Color("435965"), 0.35, 0.56)
	k.box(Vector3(0.231, 0.134, 0.069), 0.007,
		Vector3(0.121, -0.071, 0.033))
	k.mat(GRAPHIT, 0.23, 0.63)
	k.box(Vector3(0.195, 0.087, 0.01), 0.003,
		Vector3(0.121, -0.071, -0.005))
	_schrift(k, Vector3(0.121, -0.058, -0.012), "K-24", 0.031, ELFENBEIN)
	for i: int in range(3):
		var x := 0.062 + float(i) * 0.058
		k.mat(Color("db9437") if i == 0 else Color("33433d"), 0.1, 0.35,
			0.27 if i == 0 else 0.0)
		_scheibe(k, Vector3(x, -0.096, -0.012), 0.008, 0.007, 8)

	for i: int in range(4):
		var x := -0.219 + float(i) * 0.052
		k.mat(Color("b3ad93"), 0.11, 0.71)
		k.box(Vector3(0.046, 0.108, 0.06), 0.004,
			Vector3(x, -0.074, 0.038))
		k.mat(MESSING, 0.72, 0.43)
		_scheibe(k, Vector3(x, -0.07, 0.005), 0.012, 0.009, 8)

	var kabel: Array[Color] = [
		Color("c94e36"), Color("d8ae36"), Color("41948a"),
		Color("426ba0"), Color("b59d7c")
	]
	for i: int in range(5):
		var x := -0.194 + float(i) * 0.097
		var ziel := -0.219 + float(i) * 0.052
		var z := 0.024 - float(i) * 0.008
		k.mat(kabel[i], 0.04, 0.53)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(x, 0.123, 0.027),
			Vector3(x, 0.085, z),
			Vector3(x - 0.026, 0.06, z - 0.008),
			Vector3(ziel, 0.024, z),
			Vector3(ziel, -0.025, 0.029)
		]), 3), 0.0055, 6)

		# Adern zum unteren Kabeldurchlass, eine frei abgerissen.
		var ende := Vector3(0.085 + float(i) * 0.017, -0.326, 0.049)
		if i == 1:
			ende = Vector3(-0.119, -0.281, -0.036)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(ziel, -0.119, 0.031),
			Vector3(ziel, -0.166, z),
			Vector3(ziel + 0.033, -0.212, z - 0.012),
			Vector3(ende.x - 0.018, -0.254, ende.z - 0.005),
			ende
		]), 3), 0.0055, 6)
		if i == 1:
			k.mat(Color("c18451"), 0.8, 0.4)
			k.tube(PackedVector3Array([
				ende, ende + Vector3(0.003, -0.018, -0.004)
			]), 0.003, 6)

	k.mat(GUMMI, 0.11, 0.73)
	k.box(Vector3(0.159, 0.045, 0.067), 0.009,
		Vector3(0.119, -0.335, 0.052))

	# Schmale, um das linke Band ausgeschwenkte Sicherungstuer.
	for y: float in [-0.283, 0.283]:
		k.mat(STAHL, 0.77, 0.4)
		k.push(Vector3(-0.285, y, -0.01))
		k.cyl(0.014, 0.093, 10, 0.002)
		k.pop()

	k.push(Vector3(-0.285, 0, -0.01), Vector3(0, 30, 0))
	k.mat(Color("65817d"), 0.5, 0.55)
	k.box(Vector3(0.209, 0.748, 0.018), 0.007,
		Vector3(0.1045, 0, 0))
	k.mat(GUSS, 0.51, 0.57)
	k.box(Vector3(0.017, 0.728, 0.022), 0.003,
		Vector3(0.197, 0, 0.006))
	k.mat(GELB, 0.17, 0.61)
	k.box(Vector3(0.145, 0.106, 0.005), 0.002,
		Vector3(0.104, 0.216, -0.011))
	_schrift(k, Vector3(0.104, 0.229, -0.015), "440", 0.039, GRAPHIT)
	_schrift(k, Vector3(0.104, 0.191, -0.015), "V", 0.023, GRAPHIT)
	k.mat(GRAPHIT, 0.54, 0.5)
	_scheibe(k, Vector3(0.169, 0, -0.014), 0.018, 0.012, 12)
	k.mat(STAHL, 0.75, 0.4)
	k.box(Vector3(0.014, 0.062, 0.013), 0.003,
		Vector3(0.169, -0.021, -0.022))
	k.pop()


# Wandgriff mit gebogenem Stahlkern und geriffelter Elastomerhuelse.

static func _griffstange(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.mat(Color("667479"), 0.74, 0.44)
		k.push(Vector3(s * 0.254, 0, 0.059))
		k.extrude(MeshKit.round_rect(0.092, 0.143, 0.022, 4), 0.021, 0.004)
		k.pop()
		k.mat(GRAPHIT, 0.52, 0.58)
		_scheibe(k, Vector3(s * 0.254, 0, 0.039), 0.033, 0.025, 16)
		k.mat(GELB, 0.36, 0.52)
		_scheibe(k, Vector3(s * 0.254, 0, 0.024), 0.028, 0.014, 16)
		for y: float in [-0.049, 0.049]:
			_bolzen(k, Vector3(s * 0.254, y, 0.0485), 0.007)

	var achse := PackedVector3Array([
		Vector3(-0.254, 0, 0.041),
		Vector3(-0.254, 0, -0.015),
		Vector3(-0.25, 0, -0.035),
		Vector3(-0.239, 0, -0.052),
		Vector3(-0.222, 0, -0.063),
		Vector3(-0.202, 0, -0.067),
		Vector3(0.202, 0, -0.067),
		Vector3(0.222, 0, -0.063),
		Vector3(0.239, 0, -0.052),
		Vector3(0.25, 0, -0.035),
		Vector3(0.254, 0, -0.015),
		Vector3(0.254, 0, 0.041)
	])
	k.mat(STAHL, 0.81, 0.38)
	k.tube(achse, 0.019, 12)

	k.push_dir(Vector3(0, 0, -0.067), Vector3.RIGHT)
	k.mat(Color("27383b"), 0.06, 0.76)
	k.lathe(PackedVector2Array([
		Vector2(0.018, -0.177),
		Vector2(0.023, -0.177),
		Vector2(0.027, -0.169),
		Vector2(0.025, -0.153),
		Vector2(0.024, 0.153),
		Vector2(0.027, 0.169),
		Vector2(0.023, 0.177),
		Vector2(0.018, 0.177),
		Vector2(0.018, -0.177)
	]), 16)
	for i: int in range(-7, 8):
		if i == 4:
			continue
		k.mat(Color("35494a"), 0.08, 0.69)
		k.push(Vector3(0, float(i) * 0.019, 0))
		k.torus(0.0244, 0.0018, 12, 5)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.38, 0.5)
		k.push(Vector3(0, s * 0.183, 0))
		k.cyl(0.023, 0.012, 14, 0.002)
		k.pop()
	k.pop()


# Druckschott mit durchgehender lichter Oeffnung und abgestuften Falzen.

static func _schottlage(k: MeshKit, aussen: float, innen: float, z: float, tiefe: float) -> void:
	k.push(Vector3(0, 0, z))
	k.frame(
		MeshKit.round_rect(1.6 + aussen * 2.0, 2.0 + aussen * 2.0, 0.23 + aussen, 8),
		MeshKit.round_rect(1.6 + innen * 2.0, 2.0 + innen * 2.0, 0.23 + innen, 8),
		tiefe
	)
	k.pop()


static func _schott_rahmen(k: MeshKit) -> void:
	k.mat(Color("4a5d64"), 0.64, 0.53)
	_schottlage(k, 0.195, 0.022, 0.015, 0.262)
	k.mat(STAHL, 0.78, 0.42)
	_schottlage(k, 0.044, 0.0, 0.006, 0.252)
	k.mat(GUMMI, 0.08, 0.75)
	_schottlage(k, 0.063, 0.034, -0.116, 0.031)
	k.mat(Color("819194"), 0.7, 0.46)
	_schottlage(k, 0.179, 0.067, -0.121, 0.026)
	k.mat(GRAPHIT, 0.58, 0.58)
	_schottlage(k, 0.19, 0.163, 0.138, 0.024)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, s * 1.113, -0.138))
		_warnband(k, 1.106, 0.077, 10, 0.012)
		k.pop()
		k.push(Vector3(s * 0.913, 0, -0.138), Vector3(0, 0, 90))
		_warnband(k, 1.415, 0.077, 13, 0.012)
		k.pop()

		# Anschlagkloetze und Schlossaufnahmen.
		for y: float in [-0.59, 0.59]:
			k.mat(GUSS, 0.76, 0.43)
			k.box(Vector3(0.079, 0.159, 0.046), 0.009,
				Vector3(s * 0.953, y, -0.118))
			k.mat(GRAPHIT, 0.54, 0.63)
			k.box(Vector3(0.039, 0.083, 0.012), 0.004,
				Vector3(s * 0.953, y, -0.141))
		for y: float in [-0.791, -0.365, 0.365, 0.791]:
			_bolzen(k, Vector3(s * 0.974, y, -0.12), 0.013)
		for x: float in [-0.62, 0.62]:
			_bolzen(k, Vector3(x, s * 1.158, -0.134), 0.012)

	k.mat(GRAPHIT, 0.42, 0.57)
	k.box(Vector3(0.347, 0.084, 0.012), 0.004,
		Vector3(0, 1.115, -0.144))
	_schrift(k, Vector3(0, 1.115, -0.155), "AF-03", 0.059, ELFENBEIN)

	# Kleine Zustandsanzeige, nur noch eine Diode aktiv.
	k.mat(GRAPHIT, 0.45, 0.57)
	k.box(Vector3(0.116, 0.204, 0.024), 0.007,
		Vector3(0.916, 0.016, -0.134))
	for i: int in range(2):
		var y := -0.025 + float(i) * 0.082
		k.mat(Color("d46432") if i == 0 else Color("25403b"),
			0.1, 0.29, 0.46 if i == 0 else 0.0)
		_scheibe(k, Vector3(0.916, y, -0.147), 0.022, 0.009, 12)


# Runder Mannlochkragen mit acht radialen Spannklauen.

static func _luke_rahmen(k: MeshKit) -> void:
	# Der Innenradius ist auf die Apothemweite des 48-Ecks korrigiert.
	var licht := 0.475 / cos(PI / 48.0)
	k.push_dir(Vector3.ZERO, Vector3.FORWARD)
	k.mat(Color("627378"), 0.71, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0.609, -0.1),
		Vector2(0.627, -0.086),
		Vector2(0.627, -0.058),
		Vector2(0.594, -0.042),
		Vector2(0.594, 0.023),
		Vector2(0.62, 0.037),
		Vector2(0.62, 0.062),
		Vector2(0.608, 0.071),
		Vector2(0.503, 0.071),
		Vector2(0.491, 0.06),
		Vector2(licht, 0.045),
		Vector2(licht, -0.087),
		Vector2(0.49, -0.1),
		Vector2(0.609, -0.1)
	]), 48, 35.0)
	k.mat(GUMMI, 0.09, 0.77)
	k.push(Vector3(0, 0.071, 0)).torus(0.512, 0.008, 40, 6).pop()
	k.mat(STAHL, 0.8, 0.39)
	k.push(Vector3(0, 0.07, 0)).torus(0.601, 0.005, 40, 6).pop()
	k.pop()

	var klaue := PackedVector2Array([
		Vector2(-0.052, -0.026),
		Vector2(0.024, -0.034),
		Vector2(0.05, -0.023),
		Vector2(0.058, -0.008),
		Vector2(0.058, 0.015),
		Vector2(0.038, 0.029),
		Vector2(-0.04, 0.029),
		Vector2(-0.057, 0.013)
	])
	for i: int in range(8):
		var winkel := float(i) * 45.0
		k.push(Vector3.ZERO, Vector3(0, 0, winkel))
		k.mat(GUSS, 0.74, 0.46)
		k.box(Vector3(0.103, 0.091, 0.023), 0.007,
			Vector3(0.565, 0, -0.07))
		var verdreht := 36.0 if i == 5 else -7.0
		k.mat(ROT if i == 5 else GELB, 0.43, 0.52)
		k.push(Vector3(0.566, 0, -0.084), Vector3(0, 0, verdreht))
		k.extrude(klaue, 0.022, 0.004)
		k.pop()
		k.mat(STAHL, 0.82, 0.38)
		_scheibe(k, Vector3(0.581, 0, -0.094), 0.015, 0.012, 8)
		k.mat(GRAPHIT, 0.55, 0.58)
		k.box(Vector3(0.018, 0.004, 0.003), 0.0,
			Vector3(0.581, 0, -0.1005))
		k.pop()

	for i: int in range(8):
		var a := (float(i) + 0.5) * PI * 0.25
		_bolzen(k, Vector3(cos(a) * 0.565, sin(a) * 0.565, -0.071), 0.012)


# Hangartor – gepresste Panzerkassetten auf einem umlaufenden Stahlrahmen.

static func _torkassette(k: MeshKit, defekt: bool) -> void:
	var kontur := PackedVector2Array([
		Vector2(-0.428, -0.303),
		Vector2(-0.36, -0.371),
		Vector2(0.354, -0.371),
		Vector2(0.428, -0.297),
		Vector2(0.428, 0.297),
		Vector2(0.354, 0.371),
		Vector2(-0.36, 0.371),
		Vector2(-0.428, 0.303)
	])
	var innen := PackedVector2Array([
		Vector2(-0.375, -0.276),
		Vector2(-0.332, -0.319),
		Vector2(0.326, -0.319),
		Vector2(0.375, -0.27),
		Vector2(0.375, 0.27),
		Vector2(0.326, 0.319),
		Vector2(-0.332, 0.319),
		Vector2(-0.375, 0.276)
	])
	k.mat(Color("344850"), 0.63, 0.59)
	k.extrude(kontur, 0.047, 0.009)
	k.mat(Color("718489"), 0.57, 0.51)
	k.push(Vector3(0, 0, -0.026))
	k.frame(kontur, innen, 0.021)
	k.pop()
	k.mat(Color("506970"), 0.56, 0.59)
	k.push(Vector3(0, 0, -0.022))
	k.extrude(innen, 0.014, 0.005)
	k.pop()

	# Eingepresste Versteifungsrippen mit abgeflachten Enden.
	var rippe := PackedVector2Array([
		Vector2(-0.309, -0.017),
		Vector2(-0.276, -0.033),
		Vector2(0.276, -0.033),
		Vector2(0.309, -0.017),
		Vector2(0.309, 0.017),
		Vector2(0.276, 0.033),
		Vector2(-0.276, 0.033),
		Vector2(-0.309, 0.017)
	])
	for i: int in range(3):
		if defekt and i == 1:
			continue
		var y := (float(i) - 1.0) * 0.161
		k.mat(Color("627b80"), 0.58, 0.52)
		k.push(Vector3(0, y, -0.034))
		k.extrude(rippe, 0.019, 0.005)
		k.pop()

	if defekt:
		k.mat(Color("1d292e"), 0.52, 0.75)
		k.push(Vector3(0, 0, -0.032))
		k.extrude(PackedVector2Array([
			Vector2(-0.305, -0.041),
			Vector2(-0.153, -0.063),
			Vector2(-0.063, -0.034),
			Vector2(0.044, -0.092),
			Vector2(0.191, -0.03),
			Vector2(0.302, -0.021),
			Vector2(0.211, 0.028),
			Vector2(0.062, 0.049),
			Vector2(-0.086, 0.024),
			Vector2(-0.238, 0.055)
		]), 0.009, 0.002)
		k.pop()
		_riss(k, PackedVector3Array([
			Vector3(0.044, -0.073, -0.035),
			Vector3(0.088, -0.111, -0.035),
			Vector3(0.074, -0.143, -0.046),
			Vector3(0.143, -0.204, -0.035),
			Vector3(0.139, -0.232, -0.035),
			Vector3(0.216, -0.306, -0.035)
		]), 0.005)


static func _hangartor_segment(k: MeshKit) -> void:
	k.mat(Color("36464d"), 0.66, 0.57)
	k.box(Vector3(3.964, 1.944, 0.15), 0.025,
		Vector3(0, 0, 0.029))
	k.mat(GRAPHIT, 0.52, 0.64)
	k.box(Vector3(3.874, 1.824, 0.02), 0.007,
		Vector3(0, 0, -0.049))

	for sy: float in [-1.0, 1.0]:
		k.mat(Color("617277"), 0.71, 0.48)
		k.box(Vector3(3.97, 0.115, 0.218), 0.017,
			Vector3(0, sy * 0.9425, 0.002))
		k.mat(GRAPHIT, 0.49, 0.63)
		k.box(Vector3(3.77, 0.025, 0.024), 0.004,
			Vector3(0, sy * 0.872, -0.081))
		for i: int in range(4):
			var x := (float(i) - 1.5) * 0.932
			k.push(Vector3(x, sy * 0.438, -0.068))
			_torkassette(k, i == 2 and sy < 0.0)
			k.pop()

	for sx: float in [-1.0, 1.0]:
		k.mat(Color("53656b"), 0.69, 0.5)
		k.box(Vector3(0.118, 1.932, 0.23), 0.016,
			Vector3(sx * 1.941, 0, 0.01))
		for y: float in [-0.706, 0.0, 0.706]:
			k.mat(GUSS, 0.73, 0.46)
			k.box(Vector3(0.112, 0.195, 0.037), 0.008,
				Vector3(sx * 1.934, y, -0.102))
			_bolzen(k, Vector3(sx * 1.934, y, -0.12), 0.012)

	for x: float in [-0.932, 0.0, 0.932]:
		k.mat(Color("77898a"), 0.69, 0.46)
		k.box(Vector3(0.05, 1.731, 0.061), 0.008,
			Vector3(x, 0, -0.078))
		k.mat(GRAPHIT, 0.55, 0.56)
		k.box(Vector3(0.012, 1.68, 0.01), 0.002,
			Vector3(x, 0, -0.11))

	k.mat(GUSS, 0.69, 0.52)
	k.box(Vector3(3.76, 0.074, 0.063), 0.009,
		Vector3(0, 0, -0.078))
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 1.059, -0.944, -0.111))
		_warnband(k, 1.572, 0.075, 12, 0.012)
		k.pop()

	# Aufgesetzte Sektionsnummer und seitliche Positionslichter.
	k.mat(Color("21353c"), 0.48, 0.59)
	k.box(Vector3(0.633, 0.246, 0.022), 0.008,
		Vector3(-1.398, 0.443, -0.113))
	_schrift(k, Vector3(-1.398, 0.443, -0.129), "H-04", 0.151, ELFENBEIN)

	for s: float in [-1.0, 1.0]:
		k.mat(GRAPHIT, 0.45, 0.61)
		k.box(Vector3(0.069, 0.223, 0.019), 0.005,
			Vector3(s * 1.938, 0.361, -0.11))
		k.mat(Color("eb7738") if s < 0.0 else Color("673e31"),
			0.04, 0.32, 0.58 if s < 0.0 else 0.0)
		k.box(Vector3(0.042, 0.173, 0.009), 0.004,
			Vector3(s * 1.938, 0.361, -0.121))

	# Rueckseitige Lastverteilung und eingelassene Fuehrungsprofile.
	for y: float in [-0.68, 0.0, 0.68]:
		k.mat(Color("54666b"), 0.68, 0.51)
		k.box(Vector3(3.744, 0.093, 0.029), 0.006,
			Vector3(0, y, 0.1105))
	for x: float in [-1.398, -0.466, 0.466, 1.398]:
		k.mat(GUSS, 0.65, 0.56)
		k.box(Vector3(0.073, 1.707, 0.023), 0.005,
			Vector3(x, 0, 0.108))

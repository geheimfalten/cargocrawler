extends RefCounted

## Bediengeräte und Ausstattung der Abbaustation.
## Alle Maße in Metern, +Y oben, Bedienseite -Z.
## Bildflächen, Drehachsen und Flaschenplätze bleiben in Einbaukoordinaten.

const OLIV := Color("3c4a35")
const OLIVHELL := Color("607155")
const OLIVDUNKEL := Color("283328")
const GELB := Color("d39b2a")
const MESSGELB := Color("d8b13a")
const OCKER := Color("a96d20")
const GRUEN := Color("65766b")
const CREME := Color("e1ddc8")
const EMAIL := Color("eee9d9")
const STAHL := Color("697579")
const DUNKEL := Color("354147")
const SCHWARZ := Color("191f21")
const GUMMI := Color("24292a")
const CHROM := Color("bcc9cc")
const MESSING := Color("b18b52")
const KUPFER := Color("ad7047")
const ROT := Color("b9422b")
const WEISS := Color("e6dfc7")
const BLAU := Color("2f6f9f")
const KABEL := Color("848c89")
const GLAS := Color("142426")
const BILD := Color("111b20")
const LICHT := Color("91e5c4")
const ORANGE := Color("e68936")
const FELS := Color("514e49")


static func ids() -> PackedStringArray:
	return [
		"fk_funkgeraet",
		"fk_knopf",
		"fk_hoerer",
		"sm_messgeraet",
		"o2_flasche",
		"o2_fueller",
		"o2_wagen",
		"tv_roehre",
		"tv_flach",
		"sc_karte_blau",
		"sc_karte_gelb",
		"sc_karte_rot",
		"sc_leser",
		"sc_tresortuer",
		"ab_probenregal",
		"ab_schild_ablauf",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"fk_funkgeraet": _fk_funkgeraet(k)
		"fk_knopf": _fk_knopf(k)
		"fk_hoerer": _fk_hoerer(k)
		"sm_messgeraet": _sm_messgeraet(k)
		"o2_flasche": _o2_flasche(k)
		"o2_fueller": _o2_fueller(k)
		"o2_wagen": _o2_wagen(k)
		"tv_roehre": _tv_roehre(k)
		"tv_flach": _tv_flach(k)
		"sc_karte_blau": _sc_karte_blau(k)
		"sc_karte_gelb": _sc_karte_gelb(k)
		"sc_karte_rot": _sc_karte_rot(k)
		"sc_leser": _sc_leser(k)
		"sc_tresortuer": _sc_tresortuer(k)
		"ab_probenregal": _ab_probenregal(k)
		"ab_schild_ablauf": _ab_schild_ablauf(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Beschläge und Bedienung
# ---------------------------------------------------------------------------

static func _stab(k: MeshKit, a: Vector3, b: Vector3,
		r: float, n: int = 10, fase: float = 0.002) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, fase)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, h: float, n: int = 12, fase: float = 0.002) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _rohr(k: MeshKit, a: Vector3, b: Vector3,
		r: float, wand: float, n: int = 10) -> void:
	var l := a.distance_to(b)
	var innen := r - wand
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, l),
		Vector2(innen, l),
		Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _holm(k: MeshKit, a: Vector3, b: Vector3,
		w: float, d: float, fase: float = 0.004) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), d), fase)
	k.pop()


static func _oval(k: MeshKit, p: Vector3, r: Vector3,
		n: int = 12, m: int = 7) -> void:
	k.push(p)
	k.ellipsoid(r, n, m)
	k.pop()


static func _ring(k: MeshKit, p: Vector3, n: Vector3,
		r: float, w: float, seg: int = 18, seiten: int = 6) -> void:
	k.push_dir(p, n)
	k.torus(r, w, seg, seiten)
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3, n: Vector3,
		r: float = 0.010) -> void:
	k.mat(CHROM, 0.85, 0.35)
	k.bolt(p - n.normalized() * r * 0.24, n, r)


static func _schraube(k: MeshKit, p: Vector3,
		r: float = 0.006) -> void:
	k.mat(STAHL, 0.79, 0.39)
	_scheibe(k, p, Vector3.FORWARD, r, r * 0.68, 8, 0.0)
	k.mat(SCHWARZ, 0.58, 0.51)
	k.box(Vector3(r * 1.27, r * 0.22, r * 0.24), 0.0,
		p + Vector3(0, 0, -r * 0.34))


static func _schlauch(k: MeshKit, p: PackedVector3Array,
		r: float, farbe: Color = KABEL, sub: int = 3) -> void:
	k.mat(farbe, 0.08, 0.73)
	k.tube(MeshKit.smooth_points(p, sub), r, 8, true)

	var ende := p.size() - 1
	for i: int in [0, ende]:
		var j := 1 if i == 0 else ende - 1
		var d := (p[j] - p[i]).normalized()
		k.mat(DUNKEL, 0.69, 0.48)
		_stab(k, p[i] - d * r * 0.52,
			p[i] + d * r * 2.7, r * 1.55, 8, 0.001)
		k.mat(CHROM, 0.82, 0.35)
		_stab(k, p[i] + d * r * 1.81,
			p[i] + d * r * 2.96, r * 1.62, 8, 0.001)


## Geschlossene erhabene Schrift nach dem Zeichensatz von MeshKit.
## Der Ursprung liegt in der Mitte des Schildträgers, Sichtseite -Z.
static func _schild(k: MeshKit, p: Vector3, text: String,
		h: float, grund: Color = SCHWARZ, tinte: Color = WEISS) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)

	var w := float(text.length() * 6 - 1) * h / 7.0
	var d := maxf(0.0024, h * 0.14)
	var rand := h * 0.24

	k.push(p, Vector3(0, 180, 0))
	k.mat(grund, 0.37, 0.53)
	k.box(Vector3(w + rand * 2.0, h + rand * 2.0, d),
		minf(0.002, d * 0.24))

	var punkte: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]
	var hoch := maxf(0.0012, h * 0.045)
	k.mat(tinte, 0.20, 0.53)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var mass := (b - a).abs()
		var mitte := (a + b) * 0.5
		mitte.z = d * 0.5
		k.box(Vector3(mass.x * 0.97, mass.y, hoch), 0.0, mitte)
	k.pop()


## Freie Bildfläche. p bezeichnet die exakte vordere Ebene des Glases.
static func _bildfeld(k: MeshKit, p: Vector3, w: float, h: float,
		farbe: Color = BILD, emission: float = 0.025,
		dicke: float = 0.012) -> void:
	k.mat(farbe, 0.27, 0.23, emission)
	k.box(Vector3(w, h, dicke), 0.0,
		p + Vector3(0, 0, dicke * 0.5))


static func _blende(k: MeshKit, p: Vector3, w: float, h: float,
		rand: float, dicke: float, farbe: Color = SCHWARZ) -> void:
	var r := minf(rand * 0.48, minf(w, h) * 0.08)
	k.mat(farbe, 0.62, 0.45)
	k.push(p)
	k.frame(
		MeshKit.round_rect(w + rand * 2.0, h + rand * 2.0,
			r + rand * 0.65, 3),
		MeshKit.round_rect(w, h, r, 3),
		dicke
	)
	k.pop()


static func _buchse(k: MeshKit, p: Vector3,
		r: float, farbe: Color = CHROM) -> void:
	k.mat(DUNKEL, 0.73, 0.46)
	_scheibe(k, p + Vector3(0, 0, -r * 0.15),
		Vector3.FORWARD, r * 1.19, r * 0.54, 6, 0.0)

	k.mat(farbe, 0.80, 0.36)
	k.push_dir(p, Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(r, r * 0.31),
		Vector2(r, r * 0.92),
		Vector2(r * 0.68, r * 0.92),
		Vector2(r * 0.68, r * 0.31),
		Vector2(r, r * 0.31),
	]), 10, 25.0)
	k.pop()


static func _drehschalter(k: MeshKit, p: Vector3, r: float,
		winkel: float = 0.0) -> void:
	k.push(p, Vector3(0, 0, winkel))
	k.mat(STAHL, 0.79, 0.41)
	_scheibe(k, Vector3(0, 0, -r * 0.12), Vector3.FORWARD,
		r * 1.18, r * 0.39, 12, 0.001)

	k.mat(SCHWARZ, 0.31, 0.68)
	_scheibe(k, Vector3(0, 0, -r * 0.62), Vector3.FORWARD,
		r, r * 0.79, 12, r * 0.094)

	k.mat(WEISS, 0.20, 0.47)
	k.box(Vector3(r * 0.15, r * 0.71, r * 0.09), 0.0,
		Vector3(0, r * 0.38, -r))
	k.pop()


static func _instrument(k: MeshKit, p: Vector3,
		r: float, winkel: float) -> void:
	k.push(p)
	k.mat(SCHWARZ, 0.69, 0.49)
	_scheibe(k, Vector3(0, 0, -0.009), Vector3.FORWARD,
		r, 0.026, 16, 0.003)

	k.mat(CREME, 0.18, 0.46)
	_scheibe(k, Vector3(0, 0, -0.023), Vector3.FORWARD,
		r * 0.84, 0.008, 16, 0.001)

	for i: int in 7:
		var a := -65.0 + i * 21.666667
		k.push(Vector3(0, -r * 0.18, -0.028), Vector3(0, 0, a))
		k.mat(ROT if i > 4 else SCHWARZ, 0.18, 0.49)
		k.box(Vector3(r * 0.038, r * 0.13, 0.003),
			0.0, Vector3(0, r * 0.72, 0))
		k.pop()

	k.push(Vector3(0, -r * 0.18, -0.030), Vector3(0, 0, winkel))
	k.mat(ROT, 0.32, 0.44)
	k.box(Vector3(r * 0.046, r * 0.76, 0.006),
		0.0, Vector3(0, r * 0.306, 0))
	k.pop()

	k.mat(DUNKEL, 0.72, 0.42)
	_scheibe(k, Vector3(0, -r * 0.18, -0.033),
		Vector3.FORWARD, r * 0.085, 0.009, 8, 0.001)
	k.pop()


static func _taste(k: MeshKit, p: Vector3, w: float,
		h: float, farbe: Color) -> void:
	k.mat(SCHWARZ, 0.35, 0.62)
	k.box(Vector3(w, h, 0.012), 0.002, p)
	k.mat(farbe, 0.27, 0.51)
	k.box(Vector3(w * 0.78, h * 0.76, 0.009),
		0.002, p + Vector3(0, 0, -0.008))


static func _warnband(k: MeshKit, p: Vector3,
		w: float, h: float, zahl: int) -> void:
	k.mat(GELB, 0.44, 0.54)
	k.box(Vector3(w, h, 0.012), 0.002, p)
	var teil := w / float(zahl)
	var schraeg := minf(h * 0.55, teil * 0.27)
	for i: int in zahl:
		var x := -w * 0.5 + float(i) * teil
		k.mat(SCHWARZ, 0.34, 0.59)
		k.push(p + Vector3(x, 0, -0.006))
		k.extrude(PackedVector2Array([
			Vector2(0, -h * 0.47),
			Vector2(teil * 0.45, -h * 0.47),
			Vector2(teil * 0.45 + schraeg, h * 0.47),
			Vector2(schraeg, h * 0.47),
		]), 0.004, 0.0)
		k.pop()


# ---------------------------------------------------------------------------
# Funkgerät
# Drei eigenständige Transportgehäuse auf durchgehenden Kufen.
# Die offenen Fronten werden von den eingeschobenen Geräten geschlossen.
# ---------------------------------------------------------------------------

static func _fk_funkgeraet(k: MeshKit) -> void:
	for x: float in [-0.544, 0.544]:
		k.mat(DUNKEL, 0.76, 0.49)
		k.box(Vector3(0.148, 0.060, 0.82), 0.009,
			Vector3(x, 0.030, 0.022))

	for i: int in 3:
		var y := 0.318 + i * 0.508
		_funkkiste(k, y, i)

	# Die Gurte verlaufen über den Stapel und durch die Kufen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.576
		k.mat(OLIVDUNKEL, 0.09, 0.81)
		k.box(Vector3(0.054, 1.487, 0.022), 0.004,
			Vector3(x, 0.838, 0.439))
		k.box(Vector3(0.054, 0.025, 0.853), 0.004,
			Vector3(x, 1.5875, 0.017))
		k.box(Vector3(0.054, 1.532, 0.022), 0.004,
			Vector3(x, 0.821, -0.379))

		k.mat(STAHL, 0.78, 0.40)
		k.push(Vector3(x, 0.545, -0.395))
		k.frame(
			MeshKit.round_rect(0.088, 0.117, 0.012, 2),
			MeshKit.round_rect(0.054, 0.078, 0.008, 2),
			0.025
		)
		k.pop()
		k.box(Vector3(0.091, 0.017, 0.029), 0.003,
			Vector3(x, 0.545, -0.4))

	# Frequenzfenster und Anschlag des getrennt drehbaren Knopfs.
	k.mat(OLIVDUNKEL, 0.63, 0.46)
	k.box(Vector3(0.513, 0.190, 0.091), 0.012,
		Vector3(0, 0.86, -0.399))
	_blende(k, Vector3(0, 0.86, -0.444),
		0.422, 0.122, 0.024, 0.018, SCHWARZ)
	_bildfeld(k, Vector3(0, 0.86, -0.452),
		0.42, 0.12, Color("102b25"), 0.12, 0.014)

	k.mat(DUNKEL, 0.75, 0.44)
	_scheibe(k, Vector3(0.42, 0.86, -0.399),
		Vector3.FORWARD, 0.109, 0.092, 20, 0.006)
	k.mat(CHROM, 0.84, 0.35)
	_scheibe(k, Vector3(0.42, 0.86, -0.441),
		Vector3.FORWARD, 0.094, 0.018, 20, 0.003)

	# Skala außerhalb des Drehknopfs.
	for i: int in 13:
		var a := deg_to_rad(-135.0 + i * 22.5)
		var d := Vector3(sin(a), cos(a), 0)
		k.mat(WEISS, 0.23, 0.51)
		k.push(Vector3(0.42, 0.86, -0.446) + d * 0.099,
			Vector3(0, 0, -rad_to_deg(a)))
		k.box(Vector3(0.0035, 0.013 if i % 3 == 0 else 0.008,
			0.004), 0.0)
		k.pop()

	# Graue Patchleitungen zwischen den drei Geräteeinschüben.
	_schlauch(k, PackedVector3Array([
		Vector3(-0.467, 1.309, -0.393),
		Vector3(-0.495, 1.266, -0.435),
		Vector3(-0.533, 1.132, -0.434),
		Vector3(-0.512, 0.998, -0.431),
		Vector3(-0.467, 0.801, -0.393),
	]), 0.013, KABEL, 3)

	_schlauch(k, PackedVector3Array([
		Vector3(-0.375, 0.801, -0.393),
		Vector3(-0.328, 0.727, -0.43),
		Vector3(-0.309, 0.572, -0.436),
		Vector3(-0.354, 0.438, -0.43),
		Vector3(-0.375, 0.293, -0.393),
	]), 0.014, Color("a7aaa0"), 3)

	_schlauch(k, PackedVector3Array([
		Vector3(0.454, 1.247, -0.397),
		Vector3(0.512, 1.192, -0.425),
		Vector3(0.526, 1.125, -0.428),
		Vector3(0.464, 1.061, -0.43),
		Vector3(0.296, 1.030, -0.421),
		Vector3(0.253, 0.983, -0.386),
	]), 0.011, KABEL, 3)

	_schlauch(k, PackedVector3Array([
		Vector3(-0.467, 0.293, -0.393),
		Vector3(-0.506, 0.197, -0.428),
		Vector3(-0.312, 0.145, -0.436),
		Vector3(-0.084, 0.16, -0.429),
		Vector3(0.044, 0.236, -0.39),
	]), 0.012, Color("677575"), 3)


static func _funkkiste(k: MeshKit, y: float, nr: int) -> void:
	# Korpus aus Deckel, Boden, Rücken und zwei Seitenwänden.
	k.mat(OLIV, 0.49, 0.60)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(1.448, 0.055, 0.812), 0.009,
			Vector3(0, y + s * 0.2295, 0.033))
		k.box(Vector3(0.057, 0.423, 0.806), 0.008,
			Vector3(s * 0.695, y, 0.033))

	k.box(Vector3(1.375, 0.435, 0.049), 0.008,
		Vector3(0, y, 0.4145))

	# Eingelassene Stirnplatte mit vorstehendem Schutzrand.
	k.mat(OLIVDUNKEL, 0.61, 0.51)
	k.box(Vector3(1.362, 0.424, 0.047), 0.007,
		Vector3(0, y, -0.3315))
	k.mat(OLIVHELL, 0.53, 0.54)
	k.push(Vector3(0, y, -0.355))
	k.frame(
		MeshKit.round_rect(1.405, 0.468, 0.034, 2),
		MeshKit.round_rect(1.279, 0.366, 0.019, 2),
		0.046
	)
	k.pop()

	# Die seitlichen Sicken und Griffmulden ragen nur bis x = +/-0,75.
	for s: float in [-1.0, 1.0]:
		k.mat(OLIVHELL, 0.51, 0.54)
		for z: float in [-0.273, 0.316]:
			k.box(Vector3(0.044, 0.438, 0.075), 0.008,
				Vector3(s * 0.728, y, z))

		k.push(Vector3(s * 0.728, y, 0.026),
			Vector3(0, s * 90.0, 0))
		k.mat(SCHWARZ, 0.39, 0.63)
		k.box(Vector3(0.297, 0.164, 0.015), 0.005)
		k.mat(OLIVHELL, 0.55, 0.55)
		k.push(Vector3(0, 0, 0.008))
		k.frame(
			MeshKit.round_rect(0.326, 0.183, 0.021, 2),
			MeshKit.round_rect(0.251, 0.116, 0.014, 2),
			0.021
		)
		k.pop()

		k.mat(STAHL, 0.76, 0.47)
		_stab(k, Vector3(-0.132, 0, 0.010),
			Vector3(0.132, 0, 0.010), 0.012, 8, 0.001)
		k.pop()

		# Vordere Tragegriffe.
		k.mat(STAHL, 0.77, 0.44)
		var x := s * 0.638
		k.tube(PackedVector3Array([
			Vector3(x, y - 0.131, -0.352),
			Vector3(x, y - 0.131, -0.411),
			Vector3(x, y - 0.108, -0.429),
			Vector3(x, y + 0.108, -0.429),
			Vector3(x, y + 0.131, -0.411),
			Vector3(x, y + 0.131, -0.352),
		]), 0.014, 7, true)

	# Vier Buchsen links.
	for row: int in 2:
		for col: int in 2:
			_buchse(k, Vector3(-0.467 + col * 0.092,
				y - 0.025 + row * 0.102, -0.354),
				0.032, CHROM if col == 0 else MESSING)

	_schild(k, Vector3(-0.419, y - 0.122, -0.359),
		"HBS-" + str(31 + nr), 0.031, GELB, SCHWARZ)

	if nr == 1:
		_buchse(k, Vector3(0.253, 0.983, -0.354), 0.025)
		for i: int in 4:
			_taste(k, Vector3(-0.174 + i * 0.081, y - 0.127, -0.36),
				0.054, 0.036, ROT if i == 3 else OLIVHELL)
	else:
		_instrument(k, Vector3(-0.157, y + 0.026, -0.355),
			0.096, 27.0 if nr == 0 else -31.0)
		_instrument(k, Vector3(0.077, y + 0.026, -0.355),
			0.096, -19.0 if nr == 0 else 36.0)

		for i: int in 3:
			_drehschalter(k, Vector3(0.255 + i * 0.10,
				y + 0.061, -0.354), 0.035, -47.0 + i * 37.0)

		for i: int in 3:
			_buchse(k, Vector3(0.254 + i * 0.10,
				y - 0.087, -0.354), 0.027)

		if nr == 0:
			_buchse(k, Vector3(0.044, 0.236, -0.354), 0.027)

		_schild(k, Vector3(-0.056, y - 0.119, -0.359),
			"HF" if nr == 2 else "NETZ", 0.027, WEISS, SCHWARZ)

	for s: float in [-1.0, 1.0]:
		_schraube(k, Vector3(s * 0.532, y + 0.153, -0.36), 0.009)
		_schraube(k, Vector3(s * 0.532, y - 0.153, -0.36), 0.009)


## Drehknopf mit außermittiger, tatsächlich vertiefter Griffmulde.
static func _fk_knopf(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.74, 0.43)
	_scheibe(k, Vector3(0, 0, -0.016),
		Vector3.FORWARD, 0.073, 0.032, 24, 0.004)

	k.mat(GUMMI, 0.16, 0.69)
	_scheibe(k, Vector3(0, 0, -0.044),
		Vector3.FORWARD, 0.076, 0.039, 24, 0.005)

	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	for i: int in 24:
		var a := TAU * i / 24.0
		var d := Vector2(cos(a), sin(a))
		aussen.push_back(d * 0.075)
		innen.push_back(Vector2(0.031, -0.026) + d * 0.019)

	k.mat(SCHWARZ, 0.43, 0.55)
	k.push(Vector3(0, 0, -0.074))
	k.frame(aussen, innen, 0.028)
	k.pop()

	k.mat(DUNKEL, 0.60, 0.48)
	_scheibe(k, Vector3(0.031, -0.026, -0.064),
		Vector3.FORWARD, 0.019, 0.008, 16, 0.001)

	for i: int in 24:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 15.0))
		k.mat(GUMMI, 0.10, 0.76)
		k.box(Vector3(0.008, 0.010, 0.044), 0.0015,
			Vector3(0, 0.075, -0.052))
		k.pop()

	k.mat(WEISS, 0.24, 0.46)
	k.box(Vector3(0.006, 0.032, 0.004), 0.001,
		Vector3(0, 0.051, -0.088))


static func _fk_hoerer(k: MeshKit) -> void:
	k.mat(OLIV, 0.38, 0.59)
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.021, -0.119),
		Vector2(0.022, -0.119),
		Vector2(0.044, -0.083),
		Vector2(0.027, -0.046),
		Vector2(0.022, 0.048),
		Vector2(0.044, 0.088),
		Vector2(0.026, 0.118),
		Vector2(-0.022, 0.118),
		Vector2(-0.028, 0.083),
		Vector2(-0.009, 0.042),
		Vector2(-0.009, -0.046),
		Vector2(-0.029, -0.081),
	]), 0.052, 0.005)
	k.pop()

	for s: float in [-1.0, 1.0]:
		var y := s * 0.089
		k.mat(GUMMI, 0.10, 0.76)
		_scheibe(k, Vector3(0, y, -0.003),
			Vector3.FORWARD, 0.041, 0.069, 16, 0.005)
		k.mat(OLIVHELL, 0.41, 0.55)
		_scheibe(k, Vector3(0, y, -0.036),
			Vector3.FORWARD, 0.037, 0.013, 16, 0.002)
		k.mat(SCHWARZ, 0.51, 0.58)
		_ring(k, Vector3(0, y, -0.043),
			Vector3.BACK, 0.030, 0.006, 16, 6)

		for i: int in 5:
			k.mat(OLIVDUNKEL, 0.38, 0.58)
			k.box(Vector3(0.031 - absf(i - 2) * 0.004,
				0.0026, 0.003), 0.0005,
				Vector3(0, y + (i - 2) * 0.006, -0.043))

	k.mat(SCHWARZ, 0.25, 0.70)
	k.box(Vector3(0.017, 0.079, 0.028), 0.004,
		Vector3(-0.029, 0, 0.004))
	k.mat(ROT, 0.32, 0.49)
	k.box(Vector3(0.012, 0.057, 0.021), 0.003,
		Vector3(-0.039, 0, 0.004))

	k.mat(STAHL, 0.76, 0.44)
	_scheibe(k, Vector3(0, -0.108, 0.034),
		Vector3.BACK, 0.013, 0.032, 8, 0.002)


# ---------------------------------------------------------------------------
# Tragbarer Strahlungsmesser
# ---------------------------------------------------------------------------

static func _sm_messgeraet(k: MeshKit) -> void:
	# Pistolengriff mit eingelegten Gummifeldern.
	k.mat(MESSGELB, 0.43, 0.53)
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.027, -0.151),
		Vector2(0.033, -0.151),
		Vector2(0.025, -0.116),
		Vector2(0.016, 0.027),
		Vector2(-0.028, 0.047),
		Vector2(-0.033, 0.008),
		Vector2(-0.018, -0.045),
	]), 0.068, 0.006)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.07, 0.83)
		k.box(Vector3(0.012, 0.119, 0.043), 0.004,
			Vector3(s * 0.034, -0.071, 0.001))
		for i: int in 6:
			k.mat(DUNKEL, 0.19, 0.72)
			k.box(Vector3(0.005, 0.005, 0.032), 0.001,
				Vector3(s * 0.040, -0.106 + i * 0.014, 0.001))

	k.mat(GUMMI, 0.08, 0.79)
	k.box(Vector3(0.081, 0.023, 0.071), 0.005,
		Vector3(0, -0.1585, 0.003))

	k.mat(MESSGELB, 0.39, 0.52)
	k.box(Vector3(0.158, 0.134, 0.079), 0.013,
		Vector3(0, 0.057, 0))

	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.mat(GUMMI, 0.09, 0.79)
			k.box(Vector3(0.025, 0.031, 0.09), 0.006,
				Vector3(sx * 0.0725, 0.057 + sy * 0.056, 0))

	# Zählrohr an der Stirnseite.
	k.mat(DUNKEL, 0.75, 0.46)
	_stab(k, Vector3(-0.052, 0.091, -0.032),
		Vector3(0.052, 0.091, -0.032), 0.013, 10, 0.001)
	for i: int in 6:
		k.mat(CHROM, 0.81, 0.37)
		k.box(Vector3(0.004, 0.020, 0.009), 0.001,
			Vector3(-0.041 + i * 0.0164, 0.091, -0.040))

	# Projektorfläche exakt bei y = 0,13.
	k.mat(SCHWARZ, 0.62, 0.45)
	_scheibe(k, Vector3(0, 0.120, -0.020),
		Vector3.UP, 0.024, 0.014, 16, 0.002)
	k.mat(GLAS, 0.32, 0.16, 0.20)
	_scheibe(k, Vector3(0, 0.127, -0.020),
		Vector3.UP, 0.018, 0.006, 16, 0.001)

	k.mat(LICHT, 0.21, 0.22, 0.62)
	_ring(k, Vector3(0, 0.127, -0.020),
		Vector3.UP, 0.0205, 0.0025, 16, 5)

	_bildfeld(k, Vector3(-0.018, 0.039, -0.043),
		0.078, 0.042, GLAS, 0.09, 0.006)

	for i: int in 4:
		k.mat(LICHT, 0.17, 0.30, 0.53)
		k.box(Vector3(0.007, 0.011 + i * 0.005, 0.002), 0.0,
			Vector3(-0.043 + i * 0.014, 0.035, -0.0435))

	k.mat(ROT, 0.35, 0.49)
	_scheibe(k, Vector3(0.047, 0.034, -0.040),
		Vector3.FORWARD, 0.012, 0.009, 10, 0.001)

	k.mat(SCHWARZ, 0.42, 0.63)
	k.box(Vector3(0.048, 0.022, 0.018), 0.004,
		Vector3(0, -0.023, -0.029))


# ---------------------------------------------------------------------------
# Sauerstoffversorgung
# ---------------------------------------------------------------------------

## Geschlossene Druckflasche mit einer 8-mm-Innenhaut.
## Der Profilverlauf umfasst Boden, Mantel, Schulter und Flaschenhals.
static func _o2_flasche(k: MeshKit) -> void:
	k.mat(BLAU, 0.49, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.354),
		Vector2(0.064, -0.354),
		Vector2(0.084, -0.345),
		Vector2(0.096, -0.325),
		Vector2(0.10, -0.295),
		Vector2(0.10, 0.182),
		Vector2(0.097, 0.204),
		Vector2(0.088, 0.226),
		Vector2(0.071, 0.244),
		Vector2(0.048, 0.255),
		Vector2(0.027, 0.261),
		Vector2(0.027, 0.279),
		Vector2(0.019, 0.279),
		Vector2(0.019, 0.255),
		Vector2(0.045, 0.247),
		Vector2(0.066, 0.237),
		Vector2(0.081, 0.221),
		Vector2(0.089, 0.201),
		Vector2(0.092, 0.181),
		Vector2(0.092, -0.294),
		Vector2(0.088, -0.322),
		Vector2(0.078, -0.338),
		Vector2(0.062, -0.346),
		Vector2(0, -0.346),
	]), 20, 48.0)

	# Weiße Schulter als dünne, geschlossene Lackmanschette.
	k.mat(EMAIL, 0.36, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.10, 0.162),
		Vector2(0.10, 0.184),
		Vector2(0.099, 0.205),
		Vector2(0.090, 0.227),
		Vector2(0.073, 0.246),
		Vector2(0.049, 0.257),
		Vector2(0.028, 0.264),
		Vector2(0.025, 0.258),
		Vector2(0.046, 0.252),
		Vector2(0.069, 0.241),
		Vector2(0.085, 0.224),
		Vector2(0.094, 0.203),
		Vector2(0.097, 0.181),
		Vector2(0.097, 0.162),
		Vector2(0.10, 0.162),
	]), 20, 44.0)

	k.mat(DUNKEL, 0.74, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0.099, -0.36),
		Vector2(0.099, -0.314),
		Vector2(0.089, -0.314),
		Vector2(0.089, -0.36),
		Vector2(0.099, -0.36),
	]), 20, 24.0)

	k.mat(MESSING, 0.79, 0.40)
	_scheibe(k, Vector3(0, 0.277, 0), Vector3.UP,
		0.029, 0.037, 12, 0.002)
	k.box(Vector3(0.055, 0.039, 0.048), 0.005,
		Vector3(0, 0.297, 0))

	_stab(k, Vector3(0, 0.306, 0),
		Vector3(0, 0.331, 0), 0.009, 8, 0.001)

	# Handrad mit drei Armen.
	k.mat(BLAU, 0.52, 0.46)
	_ring(k, Vector3(0, 0.329, 0), Vector3.UP, 0.042, 0.007, 16, 6)

	for i: int in 3:
		var a := TAU * i / 3.0
		_stab(k, Vector3(0, 0.329, 0),
			Vector3(cos(a) * 0.042, 0.329, sin(a) * 0.042),
			0.005, 6, 0.0007)

	k.mat(MESSING, 0.76, 0.40)
	_stab(k, Vector3(0.018, 0.296, 0),
		Vector3(0.059, 0.296, 0), 0.013, 8, 0.001)
	_scheibe(k, Vector3(0.056, 0.296, 0), Vector3.RIGHT,
		0.018, 0.022, 6, 0.001)

	# Druckmesser und Schutzkorb.
	k.mat(STAHL, 0.78, 0.42)
	_stab(k, Vector3(-0.013, 0.291, -0.014),
		Vector3(-0.042, 0.29, -0.033), 0.010, 8, 0.001)
	_instrument(k, Vector3(-0.043, 0.29, -0.031), 0.027, -24.0)

	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.75, 0.47)
		k.tube(PackedVector3Array([
			Vector3(s * 0.071, 0.235, -0.023),
			Vector3(s * 0.079, 0.267, -0.019),
			Vector3(s * 0.079, 0.339, -0.006),
			Vector3(s * 0.064, 0.352, 0.011),
			Vector3(s * 0.037, 0.352, 0.043),
			Vector3(0, 0.352, 0.050),
		]), 0.008, 7, true)

	_schild(k, Vector3(0, 0.085, -0.099),
		"O2", 0.029, EMAIL, BLAU)


## Die beiden Flaschenplätze bleiben zwischen y = 0,39 und 1,11 frei.
## Jeweils zwei Prismenflächen stützen die Flasche von hinten.
static func _o2_fueller(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.78, 0.47)
	k.box(Vector3(1.30, 0.102, 0.592), 0.017,
		Vector3(0, 0.051, 0.004))

	k.mat(GRUEN, 0.62, 0.52)
	k.box(Vector3(1.238, 1.585, 0.096), 0.016,
		Vector3(0, 0.895, 0.252))

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.78, 0.45)
		k.box(Vector3(0.066, 1.591, 0.442), 0.009,
			Vector3(s * 0.614, 0.886, 0.051))

	k.mat(GELB, 0.47, 0.56)
	k.box(Vector3(1.298, 0.112, 0.590), 0.016,
		Vector3(0, 1.644, 0.003))

	# Kompressor auf dem unteren Maschinenbett.
	k.mat(GRUEN, 0.65, 0.50)
	k.box(Vector3(1.172, 0.206, 0.447), 0.014,
		Vector3(0, 0.197, -0.012))

	k.mat(DUNKEL, 0.75, 0.46)
	k.box(Vector3(1.166, 0.064, 0.546), 0.010,
		Vector3(0, 0.326, -0.002))

	k.mat(STAHL, 0.79, 0.42)
	_stab(k, Vector3(-0.474, 0.206, -0.218),
		Vector3(0.147, 0.206, -0.218), 0.079, 16, 0.006)

	for i: int in 8:
		k.mat(DUNKEL, 0.78, 0.43)
		_scheibe(k, Vector3(-0.402 + i * 0.061, 0.206, -0.218),
			Vector3.RIGHT, 0.086, 0.017, 12, 0.002)

	_warnband(k, Vector3(-0.13, 0.327, -0.276),
		0.835, 0.043, 12)

	# Offene Flaschenfächer.
	for x: float in [-0.30, 0.05]:
		_flaschenfach(k, x)

	# Trennschienen reichen nur bis an die Seiten der Plätze.
	for x: float in [-0.506, -0.125, 0.249]:
		k.mat(GELB, 0.50, 0.54)
		k.box(Vector3(0.041, 0.870, 0.20), 0.007,
			Vector3(x, 0.779, 0.109))

	# Anzeigenleiste und zwei exakt definierte Bildschirmflächen.
	k.mat(GRUEN, 0.59, 0.51)
	k.box(Vector3(0.835, 0.346, 0.51), 0.019,
		Vector3(-0.129, 1.422, -0.021))

	k.mat(DUNKEL, 0.76, 0.44)
	k.box(Vector3(0.786, 0.284, 0.029), 0.008,
		Vector3(-0.126, 1.416, -0.281))

	for x: float in [-0.30, 0.05]:
		_blende(k, Vector3(x, 1.42, -0.294),
			0.202, 0.082, 0.013, 0.018)
		_bildfeld(k, Vector3(x, 1.42, -0.302),
			0.20, 0.08, GLAS, 0.045, 0.012)

		_taste(k, Vector3(x - 0.068, 1.321, -0.297),
			0.049, 0.035, OLIVHELL)
		_taste(k, Vector3(x, 1.321, -0.297),
			0.049, 0.035, ROT)

		k.mat(LICHT, 0.23, 0.34, 0.45)
		_scheibe(k, Vector3(x + 0.072, 1.321, -0.299),
			Vector3.FORWARD, 0.013, 0.012, 10, 0.001)

	# Seitlicher Schaltkasten.
	k.mat(GELB, 0.48, 0.55)
	k.box(Vector3(0.307, 1.192, 0.479), 0.018,
		Vector3(0.427, 0.968, -0.006))
	k.mat(GRUEN, 0.62, 0.50)
	k.box(Vector3(0.266, 1.143, 0.032), 0.009,
		Vector3(0.427, 0.969, -0.257))

	_instrument(k, Vector3(0.427, 1.358, -0.271), 0.087, 31.0)
	_drehschalter(k, Vector3(0.427, 1.127, -0.272), 0.049, -27.0)

	k.mat(ROT, 0.39, 0.46)
	_scheibe(k, Vector3(0.427, 0.953, -0.284),
		Vector3.FORWARD, 0.045, 0.039, 14, 0.004)

	for i: int in 8:
		k.mat(OLIVDUNKEL, 0.54, 0.56)
		k.box(Vector3(0.188, 0.012, 0.017), 0.002,
			Vector3(0.427, 0.515 + i * 0.037, -0.277))

	_schild(k, Vector3(0.427, 0.841, -0.276),
		"HBS", 0.049, WEISS, SCHWARZ)

	# Versorgungsschlauch hinter den beiden Flaschen.
	_schlauch(k, PackedVector3Array([
		Vector3(0.31, 0.451, 0.128),
		Vector3(0.204, 0.439, 0.146),
		Vector3(-0.02, 0.511, 0.152),
		Vector3(-0.181, 0.879, 0.153),
		Vector3(-0.23, 1.168, 0.155),
		Vector3(-0.30, 1.262, 0.15),
	]), 0.018, GUMMI, 3)


static func _flaschenfach(k: MeshKit, x: float) -> void:
	# Auflagefläche exakt auf Höhe des Flaschenbodens.
	k.mat(STAHL, 0.78, 0.45)
	k.box(Vector3(0.284, 0.045, 0.335), 0.008,
		Vector3(x, 0.3675, -0.108))

	k.mat(GUMMI, 0.09, 0.75)
	k.push(Vector3(x, 0.381, -0.14), Vector3(90, 0, 0))
	k.frame(MeshKit.ngon(0.137, 20),
		MeshKit.ngon(0.108, 20), 0.026)
	k.pop()

	# Prisma im Rücken, mit radialem Freiraum von mindestens 103 mm.
	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.63, 0.50)
		k.push(Vector3(x + s * 0.077, 0.756, -0.033),
			Vector3(0, -s * 35.0, 0))
		k.box(Vector3(0.112, 0.63, 0.031), 0.005)
		k.pop()

		k.mat(DUNKEL, 0.73, 0.48)
		for y: float in [0.507, 0.977]:
			k.box(Vector3(0.069, 0.052, 0.23), 0.006,
				Vector3(x + s * 0.093, y, 0.101))

	# Spannhebel auf der rechten Seite des leeren Fachs.
	k.mat(DUNKEL, 0.76, 0.46)
	k.box(Vector3(0.041, 0.187, 0.227), 0.007,
		Vector3(x + 0.143, 0.737, -0.059))

	k.mat(STAHL, 0.78, 0.41)
	_scheibe(k, Vector3(x + 0.143, 0.743, -0.174),
		Vector3.FORWARD, 0.028, 0.033, 12, 0.003)
	_stab(k, Vector3(x + 0.143, 0.743, -0.182),
		Vector3(x + 0.143, 0.865, -0.243), 0.012, 8)

	k.mat(GELB, 0.44, 0.55)
	_stab(k, Vector3(x + 0.143, 0.833, -0.227),
		Vector3(x + 0.143, 0.904, -0.263), 0.020, 10, 0.003)

	# Schlauchkupplung oberhalb des Schutzkorbs.
	_schlauch(k, PackedVector3Array([
		Vector3(x + 0.063, 1.267, 0.048),
		Vector3(x + 0.073, 1.211, -0.025),
		Vector3(x + 0.021, 1.206, -0.119),
		Vector3(x, 1.174, -0.14),
	]), 0.014, GUMMI, 3)

	k.mat(MESSING, 0.79, 0.40)
	_scheibe(k, Vector3(x, 1.151, -0.14),
		Vector3.UP, 0.029, 0.053, 12, 0.003)
	k.mat(CHROM, 0.85, 0.32)
	_rohr(k, Vector3(x, 1.12, -0.14),
		Vector3(x, 1.145, -0.14), 0.025, 0.007, 12)


static func _o2_wagen(k: MeshKit) -> void:
	k.mat(GRUEN, 0.65, 0.51)
	k.box(Vector3(0.513, 0.045, 0.405), 0.008,
		Vector3(0, 0.079, -0.041))

	k.mat(DUNKEL, 0.78, 0.46)
	_stab(k, Vector3(-0.276, 0.095, 0.145),
		Vector3(0.276, 0.095, 0.145), 0.023, 10)

	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.08, 0.82)
		_scheibe(k, Vector3(s * 0.266, 0.095, 0.145),
			Vector3.RIGHT, 0.095, 0.068, 20, 0.008)
		k.mat(STAHL, 0.79, 0.43)
		_scheibe(k, Vector3(s * 0.286, 0.095, 0.145),
			Vector3.RIGHT, 0.059, 0.027, 14, 0.004)
		k.mat(MESSING, 0.77, 0.41)
		_scheibe(k, Vector3(s * 0.291, 0.095, 0.145),
			Vector3.RIGHT, 0.022, 0.018, 6, 0.002)

		k.mat(GRUEN, 0.67, 0.50)
		_rohr(k, Vector3(s * 0.233, 0.082, 0.134),
			Vector3(s * 0.233, 0.946, 0.184), 0.022, 0.007, 10)

		k.mat(GUMMI, 0.08, 0.77)
		_stab(k, Vector3(s * 0.233, 0.893, 0.181),
			Vector3(s * 0.233, 0.971, 0.184), 0.028, 10)

		k.mat(DUNKEL, 0.76, 0.47)
		k.box(Vector3(0.074, 0.064, 0.079), 0.007,
			Vector3(s * 0.195, 0.032, -0.193))

	# Quergriffe und Trennsteg.
	k.mat(GRUEN, 0.68, 0.49)
	_stab(k, Vector3(-0.239, 0.975, 0.184),
		Vector3(0.239, 0.975, 0.184), 0.025, 12)

	for y: float in [0.30, 0.70]:
		var z := 0.134 + (y - 0.082) * 0.058
		k.mat(STAHL, 0.79, 0.45)
		_stab(k, Vector3(-0.239, y, z),
			Vector3(0.239, y, z), 0.021, 10)
		k.mat(GELB, 0.49, 0.55)
		k.box(Vector3(0.487, 0.041, 0.057), 0.007,
			Vector3(0, y, z - 0.026))

	k.mat(DUNKEL, 0.74, 0.47)
	_stab(k, Vector3(0, 0.092, 0.094),
		Vector3(0, 0.717, 0.122), 0.016, 10)

	for x: float in [-0.124, 0.124]:
		k.mat(GUMMI, 0.09, 0.72)
		k.push(Vector3(x, 0.109, -0.025), Vector3(90, 0, 0))
		k.frame(MeshKit.ngon(0.119, 16),
			MeshKit.ngon(0.104, 16), 0.023)
		k.pop()

	# Offene Sicherungsgurte hängen an den beiden Außenseiten.
	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.08, 0.76)
		_holm(k, Vector3(s * 0.229, 0.69, 0.138),
			Vector3(s * 0.244, 0.45, 0.011),
			0.033, 0.012, 0.003)
		k.mat(CHROM, 0.81, 0.39)
		k.box(Vector3(0.041, 0.043, 0.021), 0.004,
			Vector3(s * 0.244, 0.457, 0.014))


# ---------------------------------------------------------------------------
# Bildschirme
# ---------------------------------------------------------------------------

static func _tv_roehre(k: MeshKit) -> void:
	# Abgestufter Kasten mit schmaler werdendem Röhrenrücken.
	k.mat(GRUEN, 0.56, 0.54)
	k.box(Vector3(0.95, 0.641, 0.372), 0.036,
		Vector3(0, -0.019, -0.126))

	k.mat(DUNKEL, 0.65, 0.50)
	k.box(Vector3(0.817, 0.548, 0.184), 0.032,
		Vector3(-0.042, -0.02, 0.13))

	k.mat(GRUEN, 0.59, 0.53)
	k.box(Vector3(0.632, 0.445, 0.092), 0.025,
		Vector3(-0.057, -0.019, 0.244))

	# Schwarze Bildfläche in der exakt festgelegten Ebene.
	k.mat(SCHWARZ, 0.47, 0.55)
	k.box(Vector3(0.676, 0.524, 0.03), 0.012,
		Vector3(-0.1, 0.04, -0.312))

	_blende(k, Vector3(-0.1, 0.04, -0.331),
		0.602, 0.452, 0.036, 0.038, DUNKEL)
	_bildfeld(k, Vector3(-0.1, 0.04, -0.33),
		0.60, 0.45, Color("172326"), 0.018, 0.014)

	# Schmale Bedieneinheit rechts.
	k.mat(OLIVDUNKEL, 0.64, 0.49)
	k.box(Vector3(0.182, 0.528, 0.034), 0.008,
		Vector3(0.347, 0.037, -0.313))

	for y: float in [0.177, 0.052]:
		_drehschalter(k, Vector3(0.346, y, -0.327),
			0.043, 36.0 if y > 0.1 else -24.0)

	for j: int in 6:
		k.mat(SCHWARZ, 0.28, 0.65)
		k.box(Vector3(0.128, 0.008, 0.012), 0.001,
			Vector3(0.346, -0.042 - j * 0.022, -0.332))

	_taste(k, Vector3(0.346, -0.194, -0.331),
		0.095, 0.034, ROT)

	# Unterer Lautsprecher.
	k.mat(DUNKEL, 0.73, 0.47)
	k.box(Vector3(0.665, 0.082, 0.029), 0.005,
		Vector3(-0.1, -0.268, -0.321))

	for i: int in 21:
		k.mat(SCHWARZ, 0.22, 0.73)
		k.box(Vector3(0.013, 0.052, 0.009), 0.001,
			Vector3(-0.398 + i * 0.0298, -0.268, -0.337))

	# Seitliche Lüftungslamellen.
	for s: float in [-1.0, 1.0]:
		for i: int in 8:
			k.mat(DUNKEL, 0.69, 0.51)
			k.box(Vector3(0.018, 0.012, 0.196), 0.002,
				Vector3(s * 0.468, 0.172 - i * 0.04, -0.083))

	# Wandhalter mit zwei Gelenkarmen.
	k.mat(STAHL, 0.79, 0.45)
	k.box(Vector3(0.527, 0.397, 0.045), 0.009,
		Vector3(0, -0.061, 0.3275))

	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.77, 0.46)
		_holm(k, Vector3(s * 0.207, -0.164, 0.318),
			Vector3(s * 0.296, -0.12, 0.171),
			0.061, 0.063, 0.007)
		_scheibe(k, Vector3(s * 0.303, -0.123, 0.185),
			Vector3.RIGHT, 0.051, 0.083, 12, 0.005)

		for y: float in [-0.21, 0.079]:
			_bolzen(k, Vector3(s * 0.209, y, 0.305),
				Vector3.FORWARD, 0.016)

	# Schief reparierte Zimmerantenne.
	k.mat(DUNKEL, 0.73, 0.47)
	k.box(Vector3(0.213, 0.047, 0.145), 0.009,
		Vector3(-0.066, 0.312, 0.014))

	k.mat(CHROM, 0.84, 0.34)
	_stab(k, Vector3(-0.105, 0.326, 0.014),
		Vector3(-0.339, 0.392, 0.082), 0.007, 8, 0.001)
	_stab(k, Vector3(-0.028, 0.327, 0.014),
		Vector3(0.133, 0.363, -0.027), 0.008, 8, 0.001)
	_stab(k, Vector3(0.13, 0.362, -0.027),
		Vector3(0.322, 0.302, -0.088), 0.006, 8, 0.001)

	k.mat(OCKER, 0.13, 0.76)
	_stab(k, Vector3(0.103, 0.357, -0.022),
		Vector3(0.157, 0.354, -0.035), 0.014, 8, 0.002)

	for p: Vector3 in [
		Vector3(-0.339, 0.392, 0.082),
		Vector3(0.322, 0.302, -0.088),
	]:
		k.mat(GUMMI, 0.12, 0.72)
		_oval(k, p, Vector3(0.009, 0.008, 0.009), 8, 5)


static func _tv_flach(k: MeshKit) -> void:
	# Rückwand und umlaufende Versteifung des Leitstandschirms.
	k.mat(DUNKEL, 0.72, 0.46)
	k.box(Vector3(1.478, 0.928, 0.066), 0.017,
		Vector3(0, 0, 0.013))

	k.mat(STAHL, 0.78, 0.43)
	k.box(Vector3(0.865, 0.548, 0.029), 0.009,
		Vector3(0, -0.017, 0.0455))

	for s: float in [-1.0, 1.0]:
		for y: float in [-0.216, 0.182]:
			k.mat(SCHWARZ, 0.70, 0.46)
			_scheibe(k, Vector3(s * 0.354, y, 0.05),
				Vector3.BACK, 0.029, 0.02, 12, 0.002)

	# Bildträger mit ebener Vorderseite bei z = -0,056.
	k.mat(SCHWARZ, 0.53, 0.53)
	k.box(Vector3(1.409, 0.811, 0.038), 0.008,
		Vector3(0, 0.03, -0.035))
	_bildfeld(k, Vector3(0, 0.03, -0.056),
		1.36, 0.765, BILD, 0.018, 0.012)

	_blende(k, Vector3(0, 0.03, -0.036),
		1.364, 0.769, 0.049, 0.048, SCHWARZ)

	k.mat(GRUEN, 0.62, 0.49)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.039, 0.912, 0.081), 0.006,
			Vector3(s * 0.7305, 0, -0.007))
	k.box(Vector3(1.477, 0.055, 0.087), 0.007,
		Vector3(0, 0.4475, -0.005))
	k.box(Vector3(1.478, 0.109, 0.090), 0.009,
		Vector3(0, -0.4205, -0.007))

	# Untere Tastenleiste.
	for i: int in 7:
		_taste(k, Vector3(0.238 + i * 0.058, -0.417, -0.05),
			0.039, 0.027, GRUEN if i < 6 else ROT)

	k.mat(LICHT, 0.16, 0.24, 0.60)
	_scheibe(k, Vector3(0.669, -0.417, -0.054),
		Vector3.FORWARD, 0.011, 0.011, 10, 0.001)

	_schild(k, Vector3(-0.564, -0.418, -0.054),
		"TKM-12", 0.036, DUNKEL, WEISS)

	# Gesprungene obere rechte Gehäuseecke.
	k.mat(GUMMI, 0.16, 0.62)
	k.tube(PackedVector3Array([
		Vector3(0.742, 0.452, -0.049),
		Vector3(0.719, 0.443, -0.052),
		Vector3(0.729, 0.421, -0.054),
		Vector3(0.698, 0.408, -0.056),
		Vector3(0.711, 0.385, -0.056),
		Vector3(0.694, 0.364, -0.056),
	]), 0.004, 6, true)

	k.tube(PackedVector3Array([
		Vector3(0.719, 0.443, -0.052),
		Vector3(0.684, 0.448, -0.051),
		Vector3(0.657, 0.431, -0.052),
	]), 0.003, 6, true)

	# Wärmeabgabe auf der Rückseite.
	for s: float in [-1.0, 1.0]:
		for i: int in 10:
			k.mat(STAHL, 0.77, 0.43)
			k.box(Vector3(0.157, 0.013, 0.017), 0.002,
				Vector3(s * 0.577, -0.22 + i * 0.049, 0.049))


# ---------------------------------------------------------------------------
# Sicherheitskarten
# Die Karte selbst ist ein durchbrochener, geschlossener Flachkörper.
# Alle Druckelemente bleiben innerhalb der Gesamtdicke von 4 mm.
# ---------------------------------------------------------------------------

static func _sc_karte_blau(k: MeshKit) -> void:
	_karte(k, Color("356f9e"), 1)


static func _sc_karte_gelb(k: MeshKit) -> void:
	_karte(k, Color("d2a332"), 2)


static func _sc_karte_rot(k: MeshKit) -> void:
	_karte(k, Color("ad4434"), 3)


static func _karte(k: MeshKit, farbe: Color, stufe: int) -> void:
	var loch := Vector2(-0.034, 0.018)
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()

	# Strahlen vom Lochmittelpunkt zu den Außenkanten.
	# Zusätzliche Eckrichtungen erhalten die rechteckige Silhouette.
	var winkel: Array[float] = []
	for i: int in 24:
		winkel.push_back(TAU * i / 24.0)

	for x: float in [-0.043, 0.043]:
		for y: float in [-0.027, 0.027]:
			var a := atan2(y - loch.y, x - loch.x)
			if a < 0:
				a += TAU
			winkel.push_back(a)
	winkel.sort()

	for a: float in winkel:
		var d := Vector2(cos(a), sin(a))
		var tx := INF
		var ty := INF
		if absf(d.x) > 0.00001:
			tx = ((0.043 if d.x > 0 else -0.043) - loch.x) / d.x
		if absf(d.y) > 0.00001:
			ty = ((0.027 if d.y > 0 else -0.027) - loch.y) / d.y
		aussen.push_back(loch + d * minf(tx, ty))
		innen.push_back(loch + d * 0.0032)

	k.mat(farbe, 0.12, 0.46)
	k.frame(aussen, innen, 0.0028)

	# Magnetstreifen hinten unten.
	k.mat(Color("302a28"), 0.21, 0.37)
	k.box(Vector3(0.083, 0.010, 0.0008), 0.0,
		Vector3(0, -0.014, 0.0016))

	k.mat(WEISS, 0.12, 0.54)
	k.box(Vector3(0.051, 0.003, 0.0006), 0.0,
		Vector3(0.009, 0.008, 0.0016))

	# Lichtbildfeld mit industrieller Ausweissilhouette.
	k.mat(CREME, 0.15, 0.44)
	k.box(Vector3(0.023, 0.027, 0.0006), 0.0,
		Vector3(-0.024, -0.004, -0.0015))

	k.mat(DUNKEL, 0.19, 0.54)
	_scheibe(k, Vector3(-0.024, 0.0005, -0.0018),
		Vector3.FORWARD, 0.0045, 0.0004, 10, 0.0)
	k.box(Vector3(0.015, 0.007, 0.0004), 0.0,
		Vector3(-0.024, -0.010, -0.0018))

	# Stufenmarken und lesbare kurze Kennzeichnung.
	k.mat(WEISS if stufe != 2 else SCHWARZ, 0.12, 0.47)
	for i: int in stufe:
		k.box(Vector3(0.0043, 0.017, 0.0008), 0.0,
			Vector3(-0.005 + i * 0.007, 0.008, -0.0016))

	for i: int in 6:
		var w := 0.026 - float((i * 3 + stufe) % 4) * 0.003
		k.box(Vector3(w, 0.0013, 0.0007), 0.0,
			Vector3(0.010, -0.003 - i * 0.0027, -0.0016))

	_kartenziffer(k, stufe)

	# Die gelbe Karte trägt einen alten Prüfstreifen.
	if stufe == 2:
		k.mat(Color("baba9b"), 0.09, 0.60)
		k.box(Vector3(0.047, 0.003, 0.0007), 0.0,
			Vector3(0.011, -0.022, -0.0016))

	# Die rote Karte wurde am Rand mit zwei Metallklammern geflickt.
	if stufe == 3:
		for y: float in [-0.019, 0.019]:
			k.mat(CHROM, 0.67, 0.44)
			k.box(Vector3(0.006, 0.0022, 0.0008), 0.0,
				Vector3(0.039, y, -0.0016))

		k.mat(Color("532e2b"), 0.12, 0.62)
		k.push(Vector3(0.033, 0.022, -0.0016), Vector3(0, 0, 23))
		k.box(Vector3(0.011, 0.0011, 0.0007), 0.0)
		k.pop()

	# Kontakte und kleiner rückseitiger Seriencode.
	k.mat(MESSING, 0.73, 0.37)
	for i: int in 4:
		k.box(Vector3(0.0038, 0.006, 0.0008), 0.0,
			Vector3(-0.032 + i * 0.005, 0.017, 0.0016))

	k.mat(OLIVDUNKEL, 0.17, 0.48)
	for i: int in 9:
		k.box(Vector3(0.0009 + (i % 3) * 0.0004,
			0.006, 0.0007), 0.0,
			Vector3(0.009 + i * 0.0028, -0.001, 0.0016))


static func _kartenziffer(k: MeshKit, stufe: int) -> void:
	var schrift := MeshKit.new()
	schrift.label(str(stufe), 0.017)
	var p: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]
	k.mat(WEISS if stufe != 2 else SCHWARZ, 0.15, 0.43)
	for i: int in range(0, p.size(), 4):
		var a := p[i]
		var b := p[i + 2]
		var d := (b - a).abs()
		var m := (a + b) * 0.5
		k.box(Vector3(d.x * 0.98, d.y, 0.0008), 0.0,
			Vector3(0.030 - m.x, 0.007 + m.y, -0.0016))


# ---------------------------------------------------------------------------
# Kartenleser, Schlitz von x = 0,032 bis 0,038.
# Die gemeinsame Rückwand endet vorn exakt bei z = -0,01.
# ---------------------------------------------------------------------------

static func _sc_leser(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.68, 0.49)
	k.box(Vector3(0.16, 0.34, 0.060), 0.006,
		Vector3(0, 0, 0.020))

	# Beide Backen sind über die gesamte Höhe voneinander getrennt.
	k.mat(GRUEN, 0.56, 0.51)
	k.box(Vector3(0.112, 0.34, 0.044), 0.004,
		Vector3(-0.024, 0, -0.027))
	k.mat(SCHWARZ, 0.53, 0.56)
	k.box(Vector3(0.042, 0.34, 0.044), 0.004,
		Vector3(0.059, 0, -0.027))

	# Helle Führungsbleche bleiben jeweils auf ihrer Schlitzseite.
	k.mat(CHROM, 0.82, 0.35)
	k.box(Vector3(0.005, 0.327, 0.027), 0.0008,
		Vector3(0.0295, 0, -0.034))
	k.box(Vector3(0.005, 0.327, 0.027), 0.0008,
		Vector3(0.0405, 0, -0.034))

	# Zwei freie Leuchtflächen.
	for y: float in [0.11, 0.08]:
		_blende(k, Vector3(-0.035, y, -0.049),
			0.0305, 0.0185, 0.003, 0.005, SCHWARZ)
		_bildfeld(k, Vector3(-0.035, y, -0.052),
			0.030, 0.018, GLAS, 0.035, 0.005)

	# Zwölf kurze Tasten unter den beiden Anzeigen.
	for row: int in 4:
		for col: int in 3:
			var x := -0.057 + 0.023 * col
			var y := 0.033 - row * 0.027
			var farbe := STAHL
			if row == 3 and col == 0:
				farbe = ROT
			elif row == 3 and col == 2:
				farbe = OLIVHELL

			k.mat(SCHWARZ, 0.32, 0.64)
			k.box(Vector3(0.020, 0.022, 0.005), 0.001,
				Vector3(x, y, -0.048))
			k.mat(farbe, 0.26, 0.51)
			k.box(Vector3(0.016, 0.017, 0.005), 0.001,
				Vector3(x, y, -0.051))

	# Gelber Pfeil auf der rechten Schlitzbacke.
	k.mat(GELB, 0.37, 0.49)
	k.push(Vector3(0.059, -0.009, -0.049))
	k.extrude(PackedVector2Array([
		Vector2(-0.004, 0.053),
		Vector2(0.004, 0.053),
		Vector2(0.004, -0.028),
		Vector2(0.012, -0.028),
		Vector2(0, -0.052),
		Vector2(-0.012, -0.028),
		Vector2(-0.004, -0.028),
	]), 0.004, 0.0005)
	k.pop()

	for y: float in [-0.145, 0.145]:
		_schraube(k, Vector3(-0.062, y, -0.049), 0.005)
		_schraube(k, Vector3(0.059, y, -0.049), 0.005)

	_schild(k, Vector3(-0.029, -0.112, -0.049),
		"HBS", 0.015)


# ---------------------------------------------------------------------------
# Erzlager
# Das Türblatt hat ein entlang Z durchgehendes Bullauge.
# Der Metallrahmen und die Warnleisten greifen in das Türblatt ein.
# ---------------------------------------------------------------------------

static func _sc_tresortuer(k: MeshKit) -> void:
	var mitte := Vector2(0, 0.363)
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	var winkel: Array[float] = []

	for i: int in 40:
		winkel.push_back(TAU * i / 40.0)

	for x: float in [-0.75, 0.75]:
		for y: float in [-1.0, 1.0]:
			var a := atan2(y - mitte.y, x)
			if a < 0:
				a += TAU
			winkel.push_back(a)
	winkel.sort()

	for a: float in winkel:
		var d := Vector2(cos(a), sin(a))
		var tx := INF
		var ty := INF
		if absf(d.x) > 0.00001:
			tx = 0.75 / absf(d.x)
		if absf(d.y) > 0.00001:
			ty = ((1.0 if d.y > 0 else -1.0) - mitte.y) / d.y
		aussen.push_back(mitte + d * minf(tx, ty))
		innen.push_back(mitte + d * 0.241)

	k.mat(GRUEN, 0.66, 0.51)
	k.frame(aussen, innen, 0.106)

	for s: float in [-1.0, 1.0]:
		# Eingefasstes Bullauge.
		k.mat(DUNKEL, 0.77, 0.44)
		k.push(Vector3(0, mitte.y, s * 0.053))
		k.frame(MeshKit.ngon(0.312, 32),
			MeshKit.ngon(0.229, 32), 0.031)
		k.pop()

		k.mat(CHROM, 0.82, 0.35)
		_ring(k, Vector3(0, mitte.y, s * 0.058),
			Vector3.BACK, 0.247, 0.012, 32, 6)

		for i: int in 8:
			var a := TAU * i / 8.0
			k.mat(STAHL, 0.81, 0.40)
			_scheibe(k, Vector3(0.282 * cos(a),
				mitte.y + 0.282 * sin(a), s * 0.064),
				Vector3.BACK, 0.015, 0.012, 6, 0.001)

		# Horizontalsteifen beidseitig.
		for y: float in [-0.741, -0.374, 0.799]:
			k.mat(STAHL, 0.74, 0.48)
			k.box(Vector3(1.302, 0.074, 0.022), 0.005,
				Vector3(0, y, s * 0.056))

		for x: float in [-0.59, 0.59]:
			k.mat(DUNKEL, 0.75, 0.47)
			k.box(Vector3(0.055, 1.70, 0.023), 0.005,
				Vector3(x, 0, s * 0.055))

	# Warnleisten in Leserichtung der Vorderseite.
	for s: float in [-1.0, 1.0]:
		_warnband(k, Vector3(0, s * 0.934, -0.057),
			1.48, 0.121, 13)

		k.push(Vector3(s * 0.689, 0, -0.057),
			Vector3(0, 0, 90))
		_warnband(k, Vector3.ZERO, 1.738, 0.11, 16)
		k.pop()

	k.mat(DUNKEL, 0.75, 0.46)
	k.box(Vector3(0.813, 0.181, 0.024), 0.008,
		Vector3(0, -0.138, -0.053))
	_schild(k, Vector3(0, -0.138, -0.064),
		"ERZLAGER", 0.088, DUNKEL, WEISS)

	# Führungsschuhe und Riegelkästen.
	for x: float in [-0.462, 0.462]:
		for y: float in [-0.577, 0.716]:
			k.mat(OLIVDUNKEL, 0.72, 0.48)
			k.box(Vector3(0.144, 0.109, 0.028), 0.006,
				Vector3(x, y, -0.055))
			for dx: float in [-0.044, 0.044]:
				_schraube(k, Vector3(x + dx, y, -0.065), 0.011)


# ---------------------------------------------------------------------------
# Probenregal
# Die Bohrkerne liegen in paarweise abgestützten Aufnahmen.
# Jeder Kern berührt seine Halteschalen.
# ---------------------------------------------------------------------------

static func _ab_probenregal(k: MeshKit) -> void:
	k.mat(GRUEN, 0.62, 0.52)
	k.box(Vector3(1.40, 1.30, 0.045), 0.008,
		Vector3(0, 0, 0.1525))

	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.76, 0.47)
		k.box(Vector3(0.049, 1.286, 0.310), 0.007,
			Vector3(s * 0.673, 0, 0.003))
		for y: float in [-0.571, 0.571]:
			_schraube(k, Vector3(s * 0.673, y, -0.153), 0.012)

	for j: int in 4:
		var y := -0.616 + j * 0.308
		k.mat(STAHL, 0.75, 0.48)
		k.box(Vector3(1.337, 0.035, 0.317), 0.005,
			Vector3(0, y, -0.002))

		k.mat(GELB, 0.48, 0.55)
		k.box(Vector3(1.325, 0.065, 0.026), 0.004,
			Vector3(0, y + 0.005, -0.157))

		for i: int in 2:
			var x := -0.322 + i * 0.645
			_bohrkern(k, Vector3(x, y + 0.105, -0.029),
				j * 2 + i)

			var nummer := str(j * 2 + i + 1)
			_schild(k, Vector3(x, y + 0.005, -0.171),
				"P-0" + nummer, 0.034, CREME, SCHWARZ)

	# Oberer Lichtschutz und Inventarleiste.
	k.mat(GRUEN, 0.64, 0.51)
	k.box(Vector3(1.348, 0.051, 0.309), 0.007,
		Vector3(0, 0.622, -0.002))
	k.mat(DUNKEL, 0.73, 0.46)
	k.box(Vector3(1.302, 0.076, 0.033), 0.006,
		Vector3(0, 0.593, -0.141))

	_schild(k, Vector3(0, 0.591, -0.160),
		"BOHRKERNE", 0.041, DUNKEL, WEISS)


static func _bohrkern(k: MeshKit, p: Vector3, nr: int) -> void:
	var farben: Array[Color] = [
		Color("7d4933"), Color("989e94"),
		Color("849fac"), Color("417d72"),
		Color("343c32"), Color("82573f"),
		Color("716c65"), Color("a48458"),
	]
	var farbe := farben[nr]
	var r := 0.057 + float(nr % 3) * 0.004

	k.push(p)

	# Zwei durchbrochene Auflageböcke.
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.73, 0.47)
		k.box(Vector3(0.063, 0.049, 0.169), 0.005,
			Vector3(s * 0.175, -0.068, 0))

		for d: float in [-1.0, 1.0]:
			k.mat(STAHL, 0.76, 0.46)
			k.push(Vector3(s * 0.175, -0.044, d * 0.052),
				Vector3(-d * 31.0, 0, 0))
			k.box(Vector3(0.052, 0.073, 0.019), 0.003)
			k.pop()

	# Gebrochene Stirnflächen und wechselnde Mineralbänder.
	k.mat(FELS.lerp(farbe, 0.29), 0.24, 0.78)
	k.push_dir(Vector3.ZERO, Vector3.RIGHT)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.259),
		Vector2(r * 0.71, -0.259),
		Vector2(r, -0.238),
		Vector2(r, 0.223),
		Vector2(r * 0.89, 0.25),
		Vector2(r * 0.47, 0.258),
		Vector2(0, 0.258),
	]), 12, 22.0)
	k.pop()

	for i: int in 3:
		var x := -0.142 + i * 0.132 + 0.009 * (nr % 3)
		k.mat(farbe, 0.55 if nr % 2 else 0.31, 0.58)
		_scheibe(k, Vector3(x, 0, 0), Vector3.RIGHT,
			r + 0.0025, 0.021 + i * 0.009, 12, 0.001)

	k.mat(CREME, 0.25, 0.53)
	_scheibe(k, Vector3(0.209, 0, 0), Vector3.RIGHT,
		r + 0.003, 0.021, 12, 0.001)
	k.pop()


# ---------------------------------------------------------------------------
# Emailleschild mit vier erhabenen Bildzeichen.
# Alle Bildzeichen sind geschlossene Körper auf einer gemeinsamen Platte.
# ---------------------------------------------------------------------------

static func _ab_schild_ablauf(k: MeshKit) -> void:
	k.mat(EMAIL, 0.27, 0.35)
	k.push(Vector3(0, 0, 0.003))
	k.extrude(MeshKit.round_rect(0.90, 0.60, 0.031, 4),
		0.024, 0.004)
	k.pop()

	k.mat(OLIVDUNKEL, 0.43, 0.47)
	k.push(Vector3(0, 0, -0.009))
	k.frame(
		MeshKit.round_rect(0.871, 0.571, 0.025, 3),
		MeshKit.round_rect(0.847, 0.547, 0.019, 3),
		0.006
	)
	k.pop()

	for x: float in [-0.406, 0.406]:
		for y: float in [-0.256, 0.256]:
			_schraube(k, Vector3(x, y, -0.010), 0.009)

	_schild(k, Vector3(0, 0.197, -0.009),
		"FOERDERWEG", 0.054, OLIVDUNKEL, EMAIL)

	# Bohrer.
	k.push(Vector3(-0.305, -0.027, -0.009))
	k.mat(OLIVDUNKEL, 0.35, 0.46)
	k.box(Vector3(0.105, 0.059, 0.007), 0.003,
		Vector3(0, 0.084, 0))
	k.box(Vector3(0.031, 0.147, 0.007), 0.002,
		Vector3(0, -0.011, 0))

	for i: int in 4:
		k.push(Vector3(0, 0.037 - i * 0.033, -0.001),
			Vector3(0, 0, -21))
		k.box(Vector3(0.082, 0.014, 0.007), 0.002)
		k.pop()

	k.extrude(PackedVector2Array([
		Vector2(-0.034, -0.076),
		Vector2(0.034, -0.076),
		Vector2(0, -0.127),
	]), 0.007, 0.001)
	k.pop()

	# Pfeil.
	k.mat(OCKER, 0.37, 0.45)
	k.push(Vector3(-0.111, -0.027, -0.009))
	k.extrude(PackedVector2Array([
		Vector2(-0.075, -0.017),
		Vector2(0.012, -0.017),
		Vector2(0.012, -0.051),
		Vector2(0.079, 0),
		Vector2(0.012, 0.051),
		Vector2(0.012, 0.017),
		Vector2(-0.075, 0.017),
	]), 0.008, 0.001)
	k.pop()

	# Traktorstrahlring mit vier Emittern.
	k.push(Vector3(0.093, -0.027, -0.009))
	k.mat(OLIVDUNKEL, 0.35, 0.46)
	k.frame(MeshKit.ngon(0.091, 24),
		MeshKit.ngon(0.068, 24), 0.008)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		k.mat(OCKER, 0.37, 0.45)
		k.box(Vector3(0.035, 0.027, 0.009), 0.002,
			Vector3(0, 0.067, -0.001))
		k.pop()
	k.pop()

	# Sammelkorb mit Gitter.
	k.push(Vector3(0.305, -0.027, -0.009))
	k.mat(OLIVDUNKEL, 0.35, 0.46)
	k.frame(
		PackedVector2Array([
			Vector2(-0.091, 0.078),
			Vector2(-0.064, -0.092),
			Vector2(0.064, -0.092),
			Vector2(0.091, 0.078),
		]),
		PackedVector2Array([
			Vector2(-0.070, 0.06),
			Vector2(-0.048, -0.073),
			Vector2(0.048, -0.073),
			Vector2(0.070, 0.06),
		]), 0.008
	)

	for i: int in range(-2, 3):
		k.box(Vector3(0.008, 0.153, 0.007), 0.001,
			Vector3(i * 0.022, -0.006, 0))

	for i: int in 3:
		k.box(Vector3(0.132, 0.009, 0.008), 0.001,
			Vector3(0, -0.045 + i * 0.039, 0))

	k.box(Vector3(0.194, 0.016, 0.008), 0.002,
		Vector3(0, 0.081, 0))
	k.pop()

	# Kurze Bezeichnungen unter den Bildzeichen.
	_schild(k, Vector3(-0.305, -0.204, -0.009),
		"BOHREN", 0.027, EMAIL, OLIVDUNKEL)
	_schild(k, Vector3(0.093, -0.204, -0.009),
		"RING", 0.027, EMAIL, OLIVDUNKEL)
	_schild(k, Vector3(0.305, -0.204, -0.009),
		"KORB", 0.027, EMAIL, OLIVDUNKEL)

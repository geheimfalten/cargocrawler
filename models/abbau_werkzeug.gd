extends RefCounted

## Bergbaugeräte der HBS-Baureihe.
## Alle Ursprünge liegen auf den mechanischen Bezugspunkten.
## +Y oben, -Z Arbeitsrichtung der Handgeräte.

const GELB := Color("d39b2a")
const OCKER := Color("a96d20")
const GRUEN := Color("65766b")
const HELL := Color("a2afa0")
const STAHL := Color("697579")
const DUNKEL := Color("354147")
const SCHWARZ := Color("191f21")
const GUMMI := Color("202527")
const CHROM := Color("bcc9cc")
const SCHNEIDE := Color("d0d5ce")
const MESSING := Color("b18b52")
const ROT := Color("b9422b")
const WEISS := Color("e6dfc7")
const LICHT := Color("ffe6aa")
const ANZEIGE := Color("77d9b2")
const FELS := Color("514e49")
const ROST := Color("a64d30")
const NICKEL := Color("b5bdb4")
const EIS := Color("90c8e3")
const KRISTALL := Color("32c7b9")
const PECH := Color("222a25")
const STRAHL := Color("87c955")


static func ids() -> PackedStringArray:
	return [
		"ab_lafette",
		"ab_bohrgestaenge",
		"ab_arm_sockel",
		"ab_arm_ober",
		"ab_arm_unter",
		"ab_arm_hand",
		"ab_walze",
		"ab_armpult",
		"ab_handbohrer",
		"ab_brechhammer",
		"ab_spreizkeil",
		"ab_felsanker",
		"ab_schuttschild",
		"ab_erz_eisen",
		"ab_erz_nickel",
		"ab_erz_eis",
		"ab_erz_kristall",
		"ab_erz_strahl",
		"ab_ader",
		"ab_bohrloch",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"ab_lafette": _lafette(k)
		"ab_bohrgestaenge": _bohrgestaenge(k)
		"ab_arm_sockel": _arm_sockel(k)
		"ab_arm_ober": _arm_ober(k)
		"ab_arm_unter": _arm_unter(k)
		"ab_arm_hand": _arm_hand(k)
		"ab_walze": _walze(k)
		"ab_armpult": _armpult(k)
		"ab_handbohrer": _handbohrer(k)
		"ab_brechhammer": _brechhammer(k)
		"ab_spreizkeil": _spreizkeil(k)
		"ab_felsanker": _felsanker(k)
		"ab_schuttschild": _schuttschild(k)
		"ab_erz_eisen": _erz_eisen(k)
		"ab_erz_nickel": _erz_nickel(k)
		"ab_erz_eis": _erz_eis(k)
		"ab_erz_kristall": _erz_kristall(k)
		"ab_erz_strahl": _erz_strahl(k)
		"ab_ader": _ader(k)
		"ab_bohrloch": _bohrloch(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Beschläge
# ---------------------------------------------------------------------------

static func _stab(k: MeshKit, a: Vector3, b: Vector3, r: float,
		n: int = 12, fase: float = 0.003) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, fase)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, h: float, n: int = 16, fase: float = 0.003) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _holm(k: MeshKit, a: Vector3, b: Vector3,
		breite: float, tiefe: float, fase: float = 0.009) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b), tiefe), fase)
	k.pop()


static func _wange(k: MeshKit, x: float, umriss: PackedVector2Array,
		dicke: float, fase: float = 0.009) -> void:
	k.push(Vector3(x, 0, 0), Vector3(0, -90, 0))
	k.extrude(umriss, dicke, fase)
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3, n: Vector3,
		r: float = 0.014) -> void:
	k.mat(CHROM, 0.85, 0.34)
	k.bolt(p - n.normalized() * r * 0.24, n, r)


static func _schlauch(k: MeshKit, p: PackedVector3Array,
		r: float, sub: int = 3) -> void:
	k.mat(GUMMI, 0.07, 0.84)
	k.tube(MeshKit.smooth_points(p, sub), r, 8, true)

	var ende := p.size() - 1
	for i: int in [0, ende]:
		var j := 1 if i == 0 else ende - 1
		var d := (p[j] - p[i]).normalized()
		k.mat(MESSING, 0.76, 0.42)
		_stab(k, p[i] - d * r * 0.45,
			p[i] + d * r * 2.4, r * 1.48, 6, 0.002)


## Das Typenschild hat geschlossene, erhabene Buchstaben.
## Die Rechtecke stammen unmittelbar aus MeshKit.label().
static func _schild(k: MeshKit, text: String, h: float) -> void:
	var vorlage := MeshKit.new()
	vorlage.label(text, h)

	var breite := float(text.length() * 6 - 1) * h / 7.0
	var rand := h * 0.23
	var dicke := maxf(0.010, h * 0.14)

	k.mat(SCHWARZ, 0.46, 0.58)
	k.box(Vector3(breite + rand * 2.0, h + rand * 2.0, dicke),
		minf(0.004, dicke * 0.25))

	var punkte: PackedVector3Array = vorlage.felder()[Mesh.ARRAY_VERTEX]
	k.mat(WEISS, 0.18, 0.54)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var d := (b - a).abs()
		var p := (a + b) * 0.5
		p.z = dicke * 0.5
		k.box(Vector3(d.x * 0.965, d.y, 0.006), 0.0, p)


static func _lagerdeckel(k: MeshKit, p: Vector3,
		n: Vector3, r: float) -> void:
	k.push_dir(p, n)

	k.mat(SCHWARZ, 0.77, 0.46)
	_scheibe(k, Vector3(0, r * 0.055, 0), Vector3.UP,
		r, r * 0.21, 16, r * 0.035)

	k.mat(STAHL, 0.83, 0.36)
	_scheibe(k, Vector3(0, r * 0.19, 0), Vector3.UP,
		r * 0.77, r * 0.15, 16, r * 0.025)

	k.mat(DUNKEL, 0.75, 0.44)
	_scheibe(k, Vector3(0, r * 0.275, 0), Vector3.UP,
		r * 0.48, r * 0.085, 12, 0.0)

	k.mat(CHROM, 0.88, 0.31)
	_scheibe(k, Vector3(0, r * 0.35, 0), Vector3.UP,
		r * 0.33, r * 0.145, 6, r * 0.018)

	k.mat(GELB, 0.42, 0.58)
	k.box(Vector3(r * 0.10, r * 0.075, r * 0.18),
		0.001, Vector3(0, r * 0.267, r * 0.60))
	k.pop()


static func _auge(k: MeshKit, breite: float, r: float) -> void:
	k.mat(SCHWARZ, 0.76, 0.46)
	_scheibe(k, Vector3.ZERO, Vector3.RIGHT,
		r, breite - 0.024, 20, 0.009)

	for s: float in [-1.0, 1.0]:
		var n := Vector3(s, 0, 0)
		k.mat(STAHL, 0.83, 0.34)
		_scheibe(k, n * (breite * 0.5 - 0.010), n,
			r * 0.82, 0.020, 16, 0.003)
		k.mat(DUNKEL, 0.78, 0.42)
		_scheibe(k, n * (breite * 0.5 - 0.006), n,
			r * 0.48, 0.010, 12, 0.001)


static func _gabellager(k: MeshKit, y: float, innen: float,
		aussen: float, r: float) -> void:
	for s: float in [-1.0, 1.0]:
		var n := Vector3(s, 0, 0)
		k.mat(DUNKEL, 0.80, 0.43)
		_scheibe(k, Vector3(s * (innen + aussen) * 0.5, y, 0),
			n, r, aussen - innen, 20, 0.007)
		_lagerdeckel(k, Vector3(s * aussen, y, 0), n, r * 0.81)


## Kolben, Verschraubungen und Rücklauf sitzen an beiden Lagerböcken.
static func _hydraulik(k: MeshKit, a: Vector3, b: Vector3,
		r: float) -> void:
	var l := a.distance_to(b)
	var hub := l * 0.61
	k.push_dir(a, b - a)

	k.mat(GRUEN, 0.58, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(0, r * 0.30),
		Vector2(r * 0.72, r * 0.30),
		Vector2(r, r * 0.92),
		Vector2(r, hub - r * 0.41),
		Vector2(r * 0.91, hub),
		Vector2(0, hub),
	]), 14)

	for y: float in [r * 1.12, hub - r * 0.51]:
		k.mat(DUNKEL, 0.78, 0.42)
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			r * 1.09, r * 0.37, 14, 0.004)

	k.mat(MESSING, 0.78, 0.40)
	_scheibe(k, Vector3(0, hub, 0), Vector3.UP,
		r * 0.85, r * 0.28, 12, 0.003)

	k.mat(CHROM, 0.94, 0.20)
	_stab(k, Vector3(0, hub + r * 0.08, 0),
		Vector3(0, l - r * 0.30, 0), r * 0.52, 14, 0.003)

	for y: float in [0.0, l]:
		k.mat(SCHWARZ, 0.72, 0.48)
		_scheibe(k, Vector3(0, y, 0), Vector3.RIGHT,
			r * 0.84, r * 2.46, 12, 0.004)
		for s: float in [-1.0, 1.0]:
			k.mat(CHROM, 0.86, 0.35)
			_scheibe(k, Vector3(s * r * 1.24, y, 0),
				Vector3.RIGHT, r * 0.43, r * 0.19, 6, 0.002)

	var y1 := r * 1.75
	var y2 := hub - r * 1.43
	k.mat(MESSING, 0.76, 0.44)
	for y: float in [y1, y2]:
		_stab(k, Vector3(0, y, r * 0.88),
			Vector3(0, y, r * 1.29), r * 0.23, 6, 0.002)

	k.mat(STAHL, 0.83, 0.37)
	_stab(k, Vector3(0, y1, r * 1.24),
		Vector3(0, y2, r * 1.24), r * 0.12, 8, 0.001)
	k.pop()


static func _schirm(k: MeshKit, p: Vector3, w: float, h: float) -> void:
	k.push(p)
	k.mat(SCHWARZ, 0.53, 0.53)
	k.box(Vector3(w, h, 0.036), 0.009)
	k.mat(Color("18312b"), 0.27, 0.29, 0.08)
	k.box(Vector3(w * 0.86, h * 0.77, 0.012),
		0.003, Vector3(0, 0, -0.020))

	k.mat(ANZEIGE, 0.12, 0.32, 0.66)
	for i: int in 5:
		var b := w * (0.09 + float((i * 3 + 2) % 5) * 0.045)
		k.box(Vector3(b, h * 0.045, 0.004), 0.0,
			Vector3(-w * 0.33 + b * 0.5,
				h * (0.24 - i * 0.12), -0.027))
	k.box(Vector3(w * 0.27, h * 0.037, 0.004),
		0.0, Vector3(w * 0.20, h * 0.20, -0.027))
	k.box(Vector3(w * 0.19, h * 0.037, 0.004),
		0.0, Vector3(w * 0.16, h * 0.045, -0.027))
	k.pop()


static func _hebel(k: MeshKit, p: Vector3, richtung: Vector3,
		l: float, r: float) -> void:
	k.push_dir(p, richtung)
	k.mat(SCHWARZ, 0.30, 0.72)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.012),
		Vector2(r * 1.9, -0.012),
		Vector2(r * 1.9, 0.010),
		Vector2(r * 1.5, l * 0.19),
		Vector2(r, l * 0.27),
		Vector2(0, l * 0.27),
	]), 10)
	k.mat(CHROM, 0.86, 0.32)
	_stab(k, Vector3(0, l * 0.22, 0),
		Vector3(0, l * 0.81, 0), r * 0.47, 8, 0.001)
	k.mat(GUMMI, 0.08, 0.80)
	_stab(k, Vector3(0, l * 0.66, 0),
		Vector3(0, l, 0), r, 10, 0.004)
	k.mat(GELB, 0.41, 0.56)
	_scheibe(k, Vector3(0, l, 0), Vector3.UP,
		r * 0.87, 0.009, 10, 0.002)
	k.pop()


# ---------------------------------------------------------------------------
# Bohrlafette
# Freier Zylinder um Y mit Radius 0.375.
# Die beiden Mastprofile tragen den Kopf und den Schlauchhaspelbock.
# ---------------------------------------------------------------------------

static func _lafette(k: MeshKit) -> void:
	# Geschlossener Grundrahmen mit zentraler Durchfahrt.
	k.mat(DUNKEL, 0.77, 0.48)
	k.push(Vector3(0, 0.25, 0), Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(1.46, 1.46, 0.18, 3),
		MeshKit.round_rect(0.90, 0.90, 0.16, 3),
		0.23
	)
	k.pop()

	k.mat(GELB, 0.53, 0.55)
	k.push(Vector3(0, 0.377, 0), Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(1.37, 1.37, 0.15, 3),
		MeshKit.round_rect(0.94, 0.94, 0.17, 3),
		0.048
	)
	k.pop()

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var fuss := Vector3(sx * 1.08, 0.07, sz * 1.08)
			var knoten := Vector3(sx * 0.57, 0.29, sz * 0.57)

			k.mat(STAHL, 0.79, 0.47)
			k.box(Vector3(0.44, 0.14, 0.44), 0.026, fuss)

			k.mat(GELB, 0.48, 0.56)
			_holm(k, knoten,
				Vector3(fuss.x, 0.13, fuss.z), 0.22, 0.19, 0.017)

			k.mat(DUNKEL, 0.78, 0.52)
			_stab(k, Vector3(fuss.x, -0.35, fuss.z),
				Vector3(fuss.x, 0.19, fuss.z), 0.071, 10, 0.006)
			k.mat(CHROM, 0.85, 0.38)
			_scheibe(k, Vector3(fuss.x, 0.20, fuss.z),
				Vector3.UP, 0.098, 0.076, 6, 0.005)

			for dx: float in [-0.145, 0.145]:
				_bolzen(k, fuss + Vector3(dx, 0.070, 0), Vector3.UP, 0.022)

	# Mast mit zwei getrennten Führungsschienen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.56
		k.mat(GRUEN, 0.58, 0.54)
		k.box(Vector3(0.19, 3.34, 0.26), 0.017,
			Vector3(x, 2.01, 0.35))

		k.mat(CHROM, 0.91, 0.29)
		k.box(Vector3(0.121, 3.24, 0.045), 0.007,
			Vector3(x, 2.035, 0.204))

		k.mat(DUNKEL, 0.77, 0.45)
		k.box(Vector3(0.068, 3.18, 0.044), 0.005,
			Vector3(x + s * 0.096, 2.025, 0.33))

		for j: int in 5:
			var y := 0.65 + float(j) * 0.68
			k.mat(GELB, 0.49, 0.55)
			k.box(Vector3(0.237, 0.095, 0.17), 0.008,
				Vector3(x, y, 0.438))
			_bolzen(k, Vector3(x + s * 0.1185, y, 0.438),
				Vector3(s, 0, 0), 0.017)

		k.mat(OCHER_COLOR(), 0.52, 0.57)
		_holm(k, Vector3(x, 0.79, 0.425),
			Vector3(s * 0.61, 0.34, 0.64), 0.11, 0.12)

	# Rückenriegel liegen vollständig hinter der freien Bohrachse.
	for y: float in [0.68, 1.71, 2.74, 3.59]:
		k.mat(GRUEN, 0.65, 0.51)
		k.box(Vector3(1.25, 0.135, 0.115), 0.012,
			Vector3(0, y, 0.51))

	for i: int in 3:
		var y := 0.71 + float(i) * 1.025
		var s := 1.0 if i % 2 == 0 else -1.0
		k.mat(STAHL, 0.74, 0.46)
		_holm(k, Vector3(-s * 0.54, y, 0.525),
			Vector3(s * 0.54, y + 0.98, 0.525), 0.088, 0.067)

	k.mat(GELB, 0.50, 0.54)
	k.box(Vector3(1.39, 0.22, 0.29), 0.026,
		Vector3(0, 3.74, 0.555))
	k.mat(SCHWARZ, 0.74, 0.48)
	k.box(Vector3(0.76, 0.143, 0.027), 0.006,
		Vector3(0, 3.745, 0.401))

	k.push(Vector3(0, 3.745, 0.386), Vector3(0, 180, 0))
	_schild(k, "HBS-24", 0.085)
	k.pop()

	# Trommel auf der Rückseite, Achse X.
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.74, 0.48)
		_holm(k, Vector3(s * 0.43, 0.68, 0.52),
			Vector3(s * 0.43, 0.98, 0.951), 0.09, 0.095)
		_holm(k, Vector3(s * 0.43, 1.71, 0.52),
			Vector3(s * 0.43, 0.98, 0.951), 0.09, 0.095)

	k.mat(STAHL, 0.78, 0.46)
	_stab(k, Vector3(-0.49, 0.98, 0.95),
		Vector3(0.49, 0.98, 0.95), 0.11, 14)

	k.mat(GRUEN, 0.63, 0.53)
	_scheibe(k, Vector3(0, 0.98, 0.95),
		Vector3.RIGHT, 0.218, 0.77, 16, 0.008)

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.49, 0.58)
		_scheibe(k, Vector3(s * 0.372, 0.98, 0.95),
			Vector3.RIGHT, 0.337, 0.055, 20, 0.007)
		_lagerdeckel(k, Vector3(s * 0.49, 0.98, 0.95),
			Vector3(s, 0, 0), 0.105)

	k.mat(GUMMI, 0.06, 0.83)
	for i: int in 8:
		k.push_dir(Vector3(-0.294 + i * 0.084, 0.98, 0.95),
			Vector3.RIGHT)
		k.torus(0.251, 0.043, 16, 6)
		k.pop()

	_schlauch(k, PackedVector3Array([
		Vector3(0.30, 1.20, 1.065),
		Vector3(0.48, 1.43, 1.09),
		Vector3(0.72, 1.70, 0.74),
		Vector3(0.70, 2.33, 0.51),
		Vector3(0.66, 2.74, 0.44),
	]), 0.035)

	# Bedienkasten auf der Backbordseite.
	k.mat(DUNKEL, 0.75, 0.47)
	_holm(k, Vector3(-0.57, 1.17, 0.35),
		Vector3(-0.94, 1.17, -0.065), 0.13, 0.14)
	_holm(k, Vector3(-0.57, 1.61, 0.35),
		Vector3(-0.94, 1.52, -0.065), 0.105, 0.12)

	k.mat(GELB, 0.45, 0.56)
	k.box(Vector3(0.60, 0.72, 0.37), 0.032,
		Vector3(-0.985, 1.38, -0.15))
	k.mat(GRUEN, 0.57, 0.52)
	k.box(Vector3(0.54, 0.645, 0.045), 0.012,
		Vector3(-0.985, 1.38, -0.35))

	_schirm(k, Vector3(-0.985, 1.515, -0.385), 0.39, 0.20)

	for s: float in [-1.0, 1.0]:
		_hebel(k, Vector3(-0.985 + s * 0.118, 1.205, -0.37),
			Vector3(s * 0.13, 0.30, -1.0), 0.187, 0.029)

	_schlauch(k, PackedVector3Array([
		Vector3(-0.99, 1.06, -0.14),
		Vector3(-1.04, 0.80, -0.07),
		Vector3(-0.88, 0.58, 0.19),
		Vector3(-0.60, 0.40, 0.34),
	]), 0.022)


static func OCHER_COLOR() -> Color:
	return OCKER


# ---------------------------------------------------------------------------
# Bohrgestänge
# Die Schnecke ist ein geschlossenes, schraubenförmiges Stahlband.
# ---------------------------------------------------------------------------

static func _flaeche(k: MeshKit, a: Vector3, b: Vector3,
		c: Vector3, d: Vector3, aussen: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(aussen) < 0.0:
		n = -n
	k.quad(k.vert(a, n, 0.5), k.vert(b, n, 0.5),
		k.vert(c, n, 0.5), k.vert(d, n, 0.5))


static func _schnecke(k: MeshKit, innen: float, aussen: float,
		y0: float, y1: float, windungen: float,
		dicke: float, schritte: int) -> void:
	var alt := PackedVector3Array()

	for i: int in range(schritte + 1):
		var t := float(i) / float(schritte)
		var a := TAU * windungen * t
		var radial := Vector3(cos(a), 0, sin(a))
		var tangente := Vector3(-sin(a), 0, cos(a))
		var p := Vector3(0, lerpf(y0, y1, t), 0)
		var h := Vector3.UP * dicke * 0.5
		var ring := PackedVector3Array([
			p + radial * innen - h,
			p + radial * aussen - h,
			p + radial * aussen + h,
			p + radial * innen + h,
		])

		if i == 0:
			_flaeche(k, ring[0], ring[1], ring[2], ring[3], -tangente)
		else:
			_flaeche(k, alt[0], alt[1], ring[1], ring[0], Vector3.DOWN)
			_flaeche(k, alt[1], alt[2], ring[2], ring[1], radial)
			_flaeche(k, alt[2], alt[3], ring[3], ring[2], Vector3.UP)
			_flaeche(k, alt[3], alt[0], ring[0], ring[3], -radial)

		if i == schritte:
			_flaeche(k, ring[0], ring[1], ring[2], ring[3], tangente)
		alt = ring


static func _bohrgestaenge(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.80, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.10),
		Vector2(0.13, 0.10),
		Vector2(0.25, 0.24),
		Vector2(0.27, 0.34),
		Vector2(0.23, 0.40),
		Vector2(0.145, 0.46),
		Vector2(0.145, 2.36),
		Vector2(0.20, 2.41),
		Vector2(0, 2.41),
	]), 20)

	# Drei schräg stehende Rollen mit getrennten Zahnreihen.
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, 120.0 * i, 0))
		k.mat(STAHL, 0.82, 0.39)
		_stab(k, Vector3(0.055, 0.245, 0),
			Vector3(0.248, 0.142, 0), 0.083, 12, 0.005)

		k.push_dir(Vector3(0.172, 0.147, 0),
			Vector3(0.89, -0.45, 0))
		k.mat(CHROM, 0.85, 0.34)
		k.lathe(PackedVector2Array([
			Vector2(0, -0.122),
			Vector2(0.071, -0.122),
			Vector2(0.111, -0.012),
			Vector2(0.121, 0.069),
			Vector2(0.084, 0.092),
			Vector2(0, 0.092),
		]), 12)

		for j: int in 8:
			var a := TAU * j / 8.0
			var n := Vector3(cos(a), 0, sin(a))
			k.mat(SCHNEIDE, 0.91, 0.32)
			k.push_dir(n * 0.116 + Vector3(0, -0.008, 0), n)
			k.cyl(0.027, 0.047, 6, 0.002, 0.018)
			k.pop()
		k.pop()
		k.pop()

	# Zentraler Vorbrecher definiert die Meißelspitze.
	k.mat(SCHNEIDE, 0.91, 0.29)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.018, 0.008),
		Vector2(0.076, 0.114),
		Vector2(0.076, 0.18),
		Vector2(0, 0.18),
	]), 10)

	k.mat(STAHL, 0.82, 0.41)
	_schnecke(k, 0.135, 0.35, 0.415, 2.31, 4.0, 0.046, 112)

	for y: float in [0.43, 2.32]:
		k.mat(OCHER_COLOR(), 0.64, 0.49)
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			0.184, 0.073, 16, 0.005)

	k.mat(GRUEN, 0.61, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0, 2.345),
		Vector2(0.19, 2.345),
		Vector2(0.273, 2.405),
		Vector2(0.29, 2.46),
		Vector2(0.29, 2.86),
		Vector2(0.25, 2.94),
		Vector2(0.215, 2.965),
		Vector2(0, 2.965),
	]), 20)

	for y: float in [2.46, 2.85]:
		k.mat(GELB, 0.50, 0.54)
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			0.328, 0.072, 20, 0.009)

	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30.0, 0))
		k.mat(DUNKEL, 0.75, 0.48)
		k.box(Vector3(0.043, 0.333, 0.052), 0.005,
			Vector3(0, 2.655, 0.307))
		k.pop()

	k.mat(SCHWARZ, 0.77, 0.42)
	_scheibe(k, Vector3(0, 2.976, 0), Vector3.UP,
		0.196, 0.048, 20, 0.005)


# ---------------------------------------------------------------------------
# Fräsarm
# Die Gabelmaße beziehen sich auf die einander zugewandten Innenflächen.
# ---------------------------------------------------------------------------

static func _arm_sockel(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.79, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.678, 0),
		Vector2(0.70, 0.018),
		Vector2(0.70, 0.081),
		Vector2(0.679, 0.104),
		Vector2(0.57, 0.104),
		Vector2(0.54, 0.151),
		Vector2(0, 0.151),
	]), 24)

	for i: int in 12:
		var a := TAU * i / 12.0
		_bolzen(k, Vector3(cos(a) * 0.628, 0.104,
			sin(a) * 0.628), Vector3.UP, 0.024)

	k.mat(SCHWARZ, 0.78, 0.43)
	k.push(Vector3(0, 0.176, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.gear_outline(0.625, 0.563, 32),
		0.094, 0.004, 12.0)
	k.pop()

	k.mat(STAHL, 0.83, 0.34)
	_scheibe(k, Vector3(0, 0.231, 0), Vector3.UP,
		0.556, 0.041, 24, 0.005)

	k.mat(GELB, 0.47, 0.54)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.242),
		Vector2(0.545, 0.242),
		Vector2(0.56, 0.266),
		Vector2(0.56, 0.301),
		Vector2(0.494, 0.366),
		Vector2(0.47, 0.377),
		Vector2(0, 0.377),
	]), 24)

	var profil := PackedVector2Array([
		Vector2(-0.325, 0.343),
		Vector2(-0.302, 0.461),
		Vector2(-0.205, 0.79),
		Vector2(-0.146, 0.917),
		Vector2(-0.07, 0.967),
		Vector2(0.08, 0.967),
		Vector2(0.169, 0.89),
		Vector2(0.222, 0.68),
		Vector2(0.319, 0.397),
		Vector2(0.309, 0.343),
	])

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.48, 0.54)
		_wange(k, s * 0.295, profil, 0.15, 0.014)

		k.mat(OCHER_COLOR(), 0.55, 0.58)
		_wange(k, s * 0.374, PackedVector2Array([
			Vector2(-0.26, 0.38),
			Vector2(-0.19, 0.60),
			Vector2(-0.105, 0.70),
			Vector2(-0.127, 0.43),
		]), 0.027, 0.005)

		for z: float in [-0.16, 0.16]:
			k.mat(GRUEN, 0.62, 0.49)
			k.push(Vector3(0, 0, z))
			k.extrude(PackedVector2Array([
				Vector2(s * 0.351, 0.355),
				Vector2(s * 0.455, 0.355),
				Vector2(s * 0.443, 0.407),
				Vector2(s * 0.351, 0.59),
			]), 0.053, 0.005)
			k.pop()

	_gabellager(k, 0.8, 0.22, 0.389, 0.174)

	k.mat(GRUEN, 0.60, 0.53)
	k.box(Vector3(0.30, 0.12, 0.13), 0.012,
		Vector3(0, 0.385, 0.35))

	for s: float in [-1.0, 1.0]:
		_schlauch(k, PackedVector3Array([
			Vector3(s * 0.09, 0.40, 0.40),
			Vector3(s * 0.14, 0.48, 0.45),
			Vector3(s * 0.25, 0.58, 0.34),
			Vector3(s * 0.30, 0.57, 0.24),
		]), 0.017)


static func _arm_ober(k: MeshKit) -> void:
	_armtraeger(k, 3.0, 0.42, 0.38, 1.0, true)


static func _arm_unter(k: MeshKit) -> void:
	_armtraeger(k, 2.7, 0.34, 0.32, -1.0, false)


## Zwei gefensterte Wangen, durchgehende Gurte und Querschotte.
static func _armtraeger(k: MeshKit, l: float, unten: float,
		breite: float, seite: float, gabel: bool) -> void:
	var r := 0.198 if gabel else 0.164
	var z := 0.181 if gabel else 0.151
	var ende := l - (0.46 if gabel else 0.32)
	var beginn := 0.42
	var feld := (ende - beginn) / 3.0

	_auge(k, unten, r)

	k.mat(GELB, 0.48, 0.55)
	_wange(k, 0.0, PackedVector2Array([
		Vector2(-r * 0.83, -0.025),
		Vector2(-r, 0.15),
		Vector2(-z - 0.042, 0.36),
		Vector2(-z - 0.03, 0.49),
		Vector2(z + 0.03, 0.49),
		Vector2(z + 0.042, 0.35),
		Vector2(r, 0.12),
		Vector2(r * 0.82, -0.025),
	]), breite - 0.027, 0.017)

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.47, 0.55)
		k.box(Vector3(breite, ende - beginn + 0.15, 0.075),
			0.012, Vector3(0, (beginn + ende) * 0.5, s * z))

		k.mat(OCHER_COLOR(), 0.53, 0.57)
		k.box(Vector3(breite * 0.69, ende - beginn - 0.06, 0.023),
			0.005, Vector3(0, (beginn + ende) * 0.5, s * (z + 0.04)))

		for j: int in 3:
			var y := beginn + (float(j) + 0.5) * feld
			var aussen := MeshKit.round_rect(
				z * 2.04, feld + 0.023, 0.042, 2)
			var innen := MeshKit.round_rect(
				z * 1.27, feld - 0.17, 0.066, 2)

			k.mat(GELB, 0.47, 0.55)
			k.push(Vector3(s * (breite * 0.5 - 0.028), y, 0),
				Vector3(0, -90, 0))
			k.frame(aussen, innen, 0.055)
			k.pop()

			k.mat(DUNKEL, 0.74, 0.47)
			k.push(Vector3(s * (breite * 0.5 + 0.003), y, 0),
				Vector3(0, -90, 0))
			k.frame(
				MeshKit.round_rect(z * 1.27 + 0.037,
					feld - 0.134, 0.077, 2),
				MeshKit.round_rect(z * 1.27 - 0.006,
					feld - 0.176, 0.062, 2),
				0.017
			)
			k.pop()

	for j: int in 4:
		k.mat(GRUEN, 0.67, 0.50)
		k.box(Vector3(breite - 0.044, 0.063, z * 1.91),
			0.008, Vector3(0, beginn + j * feld, 0))

	# Schild auf dem freien Gurt.
	var winkel := 180.0 if seite > 0 else 0.0
	k.push(Vector3(0, l * 0.48, -seite * (z + 0.056)),
		Vector3(0, winkel, 90))
	_schild(k, "HBS-7" if gabel else "TKM-3", 0.091)
	k.pop()

	# Die Hydraulik liegt am Oberarm hinten, am Unterarm vorn.
	var a := Vector3(0, 0.43, seite * (z + 0.19))
	var b := Vector3(0, ende - 0.04, seite * (z + 0.145))
	var rr := 0.095 if gabel else 0.079

	for p: Vector3 in [a, b]:
		k.mat(DUNKEL, 0.77, 0.46)
		_holm(k, Vector3(0, p.y, seite * z),
			p, rr * 1.75, rr * 1.18, 0.009)
		k.mat(GELB, 0.50, 0.56)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.043, rr * 1.80, rr * 1.38),
				0.007, p + Vector3(s * rr * 1.02, 0, 0))

	_hydraulik(k, a, b, rr)

	for s: float in [-1.0, 1.0]:
		var x := s * (breite * 0.5 - 0.046)
		_schlauch(k, PackedVector3Array([
			Vector3(x, 0.32, seite * z),
			Vector3(x, 0.49, seite * (z + 0.078)),
			Vector3(x, 0.83, seite * (z + 0.072)),
			Vector3(x, 1.37, seite * (z + 0.064)),
			Vector3(x, ende - 0.22, seite * (z + 0.067)),
			Vector3(x, ende, seite * z),
		]), 0.016, 2)

		for y: float in [0.80, 1.38, ende - 0.24]:
			k.mat(STAHL, 0.76, 0.42)
			k.box(Vector3(0.052, 0.046, 0.066), 0.005,
				Vector3(x, y, seite * (z + 0.058)))

	if gabel:
		_obergabel(k)
	else:
		_unterflansch(k)


static func _obergabel(k: MeshKit) -> void:
	k.mat(GELB, 0.47, 0.55)
	k.box(Vector3(0.417, 0.231, 0.433), 0.024,
		Vector3(0, 2.555, 0))

	var umriss := PackedVector2Array([
		Vector2(-0.20, 2.48),
		Vector2(-0.212, 2.65),
		Vector2(-0.163, 3.02),
		Vector2(-0.113, 3.12),
		Vector2(-0.055, 3.153),
		Vector2(0.061, 3.153),
		Vector2(0.136, 3.094),
		Vector2(0.174, 2.98),
		Vector2(0.212, 2.66),
		Vector2(0.20, 2.48),
	])

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.47, 0.55)
		_wange(k, s * 0.233, umriss, 0.106, 0.011)
		k.mat(GRUEN, 0.60, 0.51)
		_wange(k, s * 0.287, PackedVector2Array([
			Vector2(-0.15, 2.55),
			Vector2(-0.123, 2.811),
			Vector2(-0.04, 2.882),
			Vector2(0.08, 2.57),
		]), 0.024, 0.004)
		_bolzen(k, Vector3(s * 0.299, 2.65, -0.067),
			Vector3(s, 0, 0), 0.014)

	_gabellager(k, 3.0, 0.18, 0.302, 0.149)


static func _unterflansch(k: MeshKit) -> void:
	k.mat(GELB, 0.47, 0.55)
	k.lathe(PackedVector2Array([
		Vector2(0, 2.30),
		Vector2(0.165, 2.30),
		Vector2(0.198, 2.39),
		Vector2(0.191, 2.48),
		Vector2(0.123, 2.584),
		Vector2(0.123, 2.65),
		Vector2(0, 2.65),
	]), 16)

	k.mat(SCHWARZ, 0.78, 0.45)
	_scheibe(k, Vector3(0, 2.615, 0), Vector3.UP,
		0.139, 0.056, 16, 0.004)
	k.mat(CHROM, 0.87, 0.33)
	_scheibe(k, Vector3(0, 2.669, 0), Vector3.UP,
		0.15, 0.062, 20, 0.005)

	for i: int in 8:
		var a := TAU * i / 8.0
		k.mat(DUNKEL, 0.78, 0.39)
		_scheibe(k, Vector3(0.119 * cos(a), 2.638,
			0.119 * sin(a)), Vector3.UP, 0.014, 0.026, 6, 0.002)


# ---------------------------------------------------------------------------
# Fräshand, Flansch bei y = 0, Walzenachse bei y = 0.72.
# Die Haube ist ein geschlossenes, gebogenes Blech mit offenen Stirnseiten.
# ---------------------------------------------------------------------------

static func _arm_hand(k: MeshKit) -> void:
	k.mat(CHROM, 0.87, 0.33)
	_scheibe(k, Vector3(0, 0.028, 0), Vector3.UP,
		0.15, 0.056, 20, 0.005)

	k.mat(DUNKEL, 0.77, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.045),
		Vector2(0.122, 0.045),
		Vector2(0.135, 0.09),
		Vector2(0.185, 0.151),
		Vector2(0.185, 0.183),
		Vector2(0, 0.183),
	]), 16)

	k.mat(GELB, 0.49, 0.56)
	k.box(Vector3(0.914, 0.178, 0.313), 0.026,
		Vector3(0, 0.214, 0))

	k.mat(GRUEN, 0.59, 0.52)
	k.box(Vector3(0.625, 0.105, 0.043), 0.009,
		Vector3(0, 0.212, -0.166))

	k.push(Vector3(0, 0.215, -0.191), Vector3(0, 180, 0))
	_schild(k, "HBS", 0.061)
	k.pop()

	var profil := PackedVector2Array([
		Vector2(-0.14, 0.173),
		Vector2(-0.162, 0.281),
		Vector2(-0.117, 0.666),
		Vector2(-0.102, 0.783),
		Vector2(-0.055, 0.828),
		Vector2(0.065, 0.828),
		Vector2(0.136, 0.735),
		Vector2(0.192, 0.42),
		Vector2(0.153, 0.19),
	])

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.49, 0.56)
		_wange(k, s * 0.421, profil, 0.102, 0.012)
		k.mat(OCHER_COLOR(), 0.53, 0.57)
		_wange(k, s * 0.473, PackedVector2Array([
			Vector2(-0.106, 0.24),
			Vector2(-0.067, 0.59),
			Vector2(0.023, 0.646),
			Vector2(0.119, 0.283),
		]), 0.026, 0.005)

		for y: float in [0.306, 0.512]:
			_bolzen(k, Vector3(s * 0.486, y, 0.003),
				Vector3(s, 0, 0), 0.015)

	_gabellager(k, 0.72, 0.37, 0.488, 0.117)

	# Halbkreis auf der +Z-Seite mit 35 mm Luft zur Walze.
	var haube := PackedVector2Array()
	for i: int in range(17):
		var a := -PI * 0.5 + PI * i / 16.0
		haube.push_back(Vector2(0.385 * cos(a), 0.72 + 0.385 * sin(a)))
	for i: int in range(16, -1, -1):
		var a := -PI * 0.5 + PI * i / 16.0
		haube.push_back(Vector2(0.345 * cos(a), 0.72 + 0.345 * sin(a)))

	k.mat(GRUEN, 0.60, 0.53)
	_wange(k, 0.0, haube, 0.888, 0.004)

	# Verstärkungsrippen über der Haube.
	for x: float in [-0.365, 0.0, 0.365]:
		var rippe := PackedVector2Array()
		for i: int in range(13):
			var a := -PI * 0.5 + PI * i / 12.0
			rippe.push_back(Vector2(0.409 * cos(a),
				0.72 + 0.409 * sin(a)))
		for i: int in range(12, -1, -1):
			var a := -PI * 0.5 + PI * i / 12.0
			rippe.push_back(Vector2(0.377 * cos(a),
				0.72 + 0.377 * sin(a)))
		k.mat(STAHL, 0.75, 0.46)
		_wange(k, x, rippe, 0.036, 0.003)

	# Arbeitsleuchte am oberen Haubenrand.
	k.mat(SCHWARZ, 0.67, 0.50)
	k.box(Vector3(0.282, 0.104, 0.137), 0.013,
		Vector3(0, 1.104, 0.047))
	k.mat(CHROM, 0.79, 0.35)
	k.box(Vector3(0.247, 0.079, 0.024), 0.005,
		Vector3(0, 1.104, -0.026))
	k.mat(LICHT, 0.16, 0.23, 0.92)
	k.box(Vector3(0.222, 0.057, 0.015), 0.004,
		Vector3(0, 1.104, -0.041))

	_schlauch(k, PackedVector3Array([
		Vector3(-0.10, 0.215, 0.145),
		Vector3(-0.26, 0.245, 0.224),
		Vector3(-0.40, 0.405, 0.236),
		Vector3(-0.445, 0.58, 0.16),
		Vector3(-0.445, 0.69, 0.085),
	]), 0.018)


# ---------------------------------------------------------------------------
# Fräswalze
# Die axial versetzten Zahnträger bilden gegenläufige Schraubenlinien.
# ---------------------------------------------------------------------------

static func _walze(k: MeshKit) -> void:
	k.push_dir(Vector3.ZERO, Vector3.RIGHT)
	k.mat(DUNKEL, 0.80, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.35),
		Vector2(0.088, -0.35),
		Vector2(0.104, -0.334),
		Vector2(0.104, -0.304),
		Vector2(0.192, -0.304),
		Vector2(0.209, -0.285),
		Vector2(0.209, 0.285),
		Vector2(0.192, 0.304),
		Vector2(0.104, 0.304),
		Vector2(0.104, 0.334),
		Vector2(0.088, 0.35),
		Vector2(0, 0.35),
	]), 20)

	for s: float in [-1.0, 1.0]:
		k.mat(OCHER_COLOR(), 0.65, 0.51)
		_scheibe(k, Vector3(0, 0.289 * s, 0),
			Vector3.UP, 0.221, 0.031, 18, 0.004)
	k.pop()

	for j: int in 7:
		var x := -0.265 + float(j) * 0.088333333
		var phase := float(absi(j - 3)) * PI / 8.0
		for i: int in 4:
			var a := TAU * i / 4.0 + phase
			var radial := Vector3(0, cos(a), sin(a))
			var tangente := Vector3(0, -sin(a), cos(a))
			var p := Vector3(x, 0, 0)

			k.mat(STAHL, 0.78, 0.43)
			k.push_dir(p + radial * 0.222, radial)
			k.cyl(0.042, 0.058, 7, 0.002, 0.034)
			k.pop()

			k.mat(SCHNEIDE, 0.92, 0.26)
			var d := (radial + tangente * 0.12).normalized()
			k.push_dir(p + radial * 0.272, d)
			k.cyl(0.027, 0.076, 7, 0.001, 0.006)
			k.pop()


# ---------------------------------------------------------------------------
# Freistehendes Fräspult
# ---------------------------------------------------------------------------

static func _armpult(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.77, 0.48)
	k.box(Vector3(0.73, 0.085, 0.54), 0.019,
		Vector3(0, 0.0425, 0))

	for x: float in [-0.303, 0.303]:
		for z: float in [-0.205, 0.205]:
			_bolzen(k, Vector3(x, 0.085, z), Vector3.UP, 0.017)

	k.mat(GRUEN, 0.57, 0.54)
	_wange(k, 0, PackedVector2Array([
		Vector2(-0.172, 0.069),
		Vector2(-0.172, 0.215),
		Vector2(-0.108, 0.575),
		Vector2(-0.209, 0.738),
		Vector2(0.208, 0.738),
		Vector2(0.166, 0.572),
		Vector2(0.207, 0.069),
	]), 0.49, 0.019)

	k.mat(DUNKEL, 0.74, 0.49)
	k.box(Vector3(0.412, 0.39, 0.036), 0.009,
		Vector3(0, 0.357, -0.164))
	k.mat(GRUEN, 0.60, 0.52)
	k.box(Vector3(0.375, 0.348, 0.022), 0.007,
		Vector3(0, 0.357, -0.188))

	for i: int in 5:
		k.mat(SCHWARZ, 0.63, 0.52)
		k.box(Vector3(0.264, 0.014, 0.013), 0.002,
			Vector3(0, 0.249 + i * 0.033, -0.202))

	k.mat(GELB, 0.48, 0.55)
	k.box(Vector3(0.80, 0.138, 0.60), 0.025,
		Vector3(0, 0.763, 0))

	k.mat(DUNKEL, 0.65, 0.48)
	k.box(Vector3(0.752, 0.026, 0.548), 0.008,
		Vector3(0, 0.838, 0))

	k.mat(GRUEN, 0.61, 0.54)
	k.box(Vector3(0.468, 0.286, 0.156), 0.022,
		Vector3(0, 0.975, 0.173))
	_schirm(k, Vector3(0, 0.985, 0.084), 0.402, 0.202)

	k.mat(SCHWARZ, 0.61, 0.53)
	k.box(Vector3(0.48, 0.043, 0.222), 0.011,
		Vector3(0, 1.1285, 0.149))

	for s: float in [-1.0, 1.0]:
		_hebel(k, Vector3(s * 0.257, 0.848, -0.128),
			Vector3(s * 0.10, 1, -0.17), 0.239, 0.037)
		for j: int in 3:
			k.mat(ANZEIGE if j == 0 else HELL, 0.25, 0.42,
				0.40 if j == 0 else 0.0)
			_scheibe(k, Vector3(s * 0.321, 0.856, 0.017 + j * 0.061),
				Vector3.UP, 0.017, 0.019, 8, 0.002)

	k.mat(GELB, 0.49, 0.53)
	_scheibe(k, Vector3(0, 0.857, -0.16),
		Vector3.UP, 0.069, 0.022, 16)
	k.mat(SCHWARZ, 0.54, 0.60)
	_scheibe(k, Vector3(0, 0.883, -0.16),
		Vector3.UP, 0.034, 0.048, 12)
	k.mat(ROT, 0.38, 0.46)
	_scheibe(k, Vector3(0, 0.915, -0.16),
		Vector3.UP, 0.057, 0.038, 14, 0.006)

	k.push(Vector3(0, 0.762, -0.304), Vector3(0, 180, 0))
	_schild(k, "HBS-7", 0.062)
	k.pop()


# ---------------------------------------------------------------------------
# Handgeräte
# Die Griffe liegen symmetrisch um den jeweiligen lokalen Ursprung.
# ---------------------------------------------------------------------------

static func _handbohrer(k: MeshKit) -> void:
	# Motorgehäuse und Bohrfutter entlang -Z.
	k.mat(GELB, 0.47, 0.55)
	k.push_dir(Vector3.ZERO, Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.264),
		Vector2(0.083, -0.264),
		Vector2(0.112, -0.214),
		Vector2(0.112, 0.105),
		Vector2(0.092, 0.196),
		Vector2(0.073, 0.231),
		Vector2(0, 0.231),
	]), 16)
	k.pop()

	k.mat(DUNKEL, 0.78, 0.43)
	for z: float in [-0.19, 0.198]:
		_scheibe(k, Vector3(0, 0, z), Vector3.BACK,
			0.116, 0.041, 14, 0.004)

	k.mat(STAHL, 0.82, 0.37)
	_stab(k, Vector3(0, 0, -0.215),
		Vector3(0, 0, -0.324), 0.064, 12, 0.005)
	k.mat(SCHWARZ, 0.75, 0.45)
	_scheibe(k, Vector3(0, 0, -0.304),
		Vector3.BACK, 0.071, 0.047, 12, 0.004)

	k.mat(CHROM, 0.88, 0.32)
	_stab(k, Vector3(0, 0, -0.313),
		Vector3(0, 0, -0.744), 0.022, 10, 0.002)

	k.push_dir(Vector3.ZERO, Vector3.FORWARD)
	k.mat(STAHL, 0.83, 0.38)
	_schnecke(k, 0.018, 0.039, 0.332, 0.732, 3.0, 0.012, 36)
	k.mat(SCHNEIDE, 0.93, 0.24)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.725),
		Vector2(0.032, 0.725),
		Vector2(0.043, 0.751),
		Vector2(0.018, 0.789),
		Vector2(0, 0.8),
	]), 10)
	k.pop()

	# Druckflasche mit eingezogenen Schultern, geschlossener Innenhaut.
	k.mat(GRUEN, 0.64, 0.51)
	k.push_dir(Vector3(0, 0.15, 0.105), Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.205),
		Vector2(0.032, -0.205),
		Vector2(0.053, -0.177),
		Vector2(0.060, -0.145),
		Vector2(0.060, 0.175),
		Vector2(0.052, 0.211),
		Vector2(0.023, 0.229),
		Vector2(0.023, 0.245),
		Vector2(0.013, 0.245),
		Vector2(0.013, 0.220),
		Vector2(0.043, 0.202),
		Vector2(0.050, 0.169),
		Vector2(0.050, -0.140),
		Vector2(0.042, -0.170),
		Vector2(0.025, -0.193),
		Vector2(0, -0.193),
	]), 12)
	k.pop()

	for z: float in [-0.022, 0.222]:
		k.mat(DUNKEL, 0.76, 0.48)
		k.box(Vector3(0.10, 0.077, 0.035), 0.005,
			Vector3(0, 0.116, z))

	# Breiter, durchgehender Zweipfotengriff.
	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.58, 0.54)
		_holm(k, Vector3(s * 0.075, -0.045, -0.12),
			Vector3(s * 0.156, -0.181, -0.08),
			0.04, 0.044, 0.005)
		_holm(k, Vector3(s * 0.075, -0.044, 0.155),
			Vector3(s * 0.156, -0.181, 0.119),
			0.04, 0.044, 0.005)
		k.mat(GUMMI, 0.07, 0.82)
		_stab(k, Vector3(s * 0.156, -0.186, -0.095),
			Vector3(s * 0.156, -0.186, 0.134), 0.024, 10, 0.003)

	_schlauch(k, PackedVector3Array([
		Vector3(0, 0.153, 0.325),
		Vector3(0.086, 0.135, 0.30),
		Vector3(0.122, 0.063, 0.229),
		Vector3(0.098, 0.031, 0.164),
	]), 0.009, 2)

	k.push(Vector3(-0.112, 0, 0.018), Vector3(0, -90, 0))
	_schild(k, "TKM", 0.041)
	k.pop()


static func _brechhammer(k: MeshKit) -> void:
	k.mat(GRUEN, 0.60, 0.53)
	k.push_dir(Vector3.ZERO, Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.249),
		Vector2(0.082, -0.249),
		Vector2(0.116, -0.184),
		Vector2(0.116, 0.127),
		Vector2(0.101, 0.19),
		Vector2(0.071, 0.261),
		Vector2(0, 0.261),
	]), 14)
	k.pop()

	k.mat(GELB, 0.47, 0.55)
	k.box(Vector3(0.254, 0.192, 0.282), 0.025,
		Vector3(0, 0, 0.002))

	for z: float in [-0.162, 0.166]:
		k.mat(SCHWARZ, 0.71, 0.51)
		_scheibe(k, Vector3(0, 0, z),
			Vector3.BACK, 0.124, 0.035, 14, 0.004)

	for i: int in 4:
		k.mat(STAHL, 0.77, 0.45)
		_scheibe(k, Vector3(0, 0, -0.235 - i * 0.026),
			Vector3.BACK, 0.078 - i * 0.003, 0.032, 12, 0.003)

	k.mat(CHROM, 0.88, 0.32)
	_stab(k, Vector3(0, 0, -0.304),
		Vector3(0, 0, -0.622), 0.034, 6, 0.002)

	k.mat(SCHNEIDE, 0.92, 0.28)
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.031, 0.592),
		Vector2(0.031, 0.592),
		Vector2(0.047, 0.721),
		Vector2(0, 0.75),
		Vector2(-0.047, 0.721),
	]), 0.043, 0.002)
	k.pop()

	# Zwei gegenüberliegende, gummierte Bügel.
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.73, 0.48)
		_holm(k, Vector3(0, s * 0.09, -0.076),
			Vector3(0, s * 0.211, -0.042), 0.055, 0.058, 0.006)
		_holm(k, Vector3(0, s * 0.082, 0.185),
			Vector3(0, s * 0.211, 0.167), 0.055, 0.058, 0.006)
		k.mat(GUMMI, 0.08, 0.81)
		_stab(k, Vector3(0, s * 0.218, -0.064),
			Vector3(0, s * 0.218, 0.19), 0.032, 10, 0.004)

	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.73, 0.46)
		_scheibe(k, Vector3(s * 0.142, 0, 0.025),
			Vector3.RIGHT, 0.066, 0.056, 12, 0.005)

	k.mat(MESSING, 0.78, 0.41)
	_stab(k, Vector3(0, 0, 0.235),
		Vector3(0, 0, 0.30), 0.044, 8, 0.003)

	k.push(Vector3(0, 0.1, 0.004), Vector3(-90, 0, 0))
	_schild(k, "HBS", 0.045)
	k.pop()


static func _spreizkeil(k: MeshKit) -> void:
	# Zweiteiliger Keilschuh mit mittlerem Treibkeil.
	k.mat(STAHL, 0.84, 0.39)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(-90, 0, 0))
		k.extrude(PackedVector2Array([
			Vector2(s * 0.015, 0.074),
			Vector2(s * 0.093, 0.074),
			Vector2(s * 0.085, 0.212),
			Vector2(s * 0.021, 0.416),
			Vector2(s * 0.009, 0.416),
		]), 0.116, 0.004)
		k.pop()

	k.mat(SCHNEIDE, 0.91, 0.27)
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.034, 0.081),
		Vector2(0.034, 0.081),
		Vector2(0.016, 0.416),
		Vector2(0, 0.45),
		Vector2(-0.016, 0.416),
	]), 0.088, 0.002)
	k.pop()

	k.mat(GELB, 0.48, 0.55)
	_stab(k, Vector3(0, 0, -0.102),
		Vector3(0, 0, 0.26), 0.106, 14, 0.009)

	for z: float in [-0.083, 0.235]:
		k.mat(DUNKEL, 0.77, 0.45)
		_scheibe(k, Vector3(0, 0, z), Vector3.BACK,
			0.119, 0.054, 14, 0.004)

	k.mat(GRUEN, 0.59, 0.55)
	k.box(Vector3(0.30, 0.087, 0.125), 0.012,
		Vector3(0, -0.077, 0.171))

	k.mat(MESSING, 0.80, 0.39)
	_stab(k, Vector3(0, 0, 0.249),
		Vector3(0, 0, 0.35), 0.042, 8, 0.003)

	k.mat(DUNKEL, 0.75, 0.47)
	_scheibe(k, Vector3(0, 0.104, -0.022),
		Vector3.RIGHT, 0.038, 0.136, 12, 0.003)
	_holm(k, Vector3(0, 0.104, -0.022),
		Vector3(0, 0.128, 0.274), 0.026, 0.023, 0.003)

	k.mat(GUMMI, 0.09, 0.80)
	_stab(k, Vector3(0, 0.121, 0.166),
		Vector3(0, 0.128, 0.322), 0.022, 10, 0.003)

	k.mat(STAHL, 0.78, 0.44)
	_scheibe(k, Vector3(0, -0.129, 0.171),
		Vector3.UP, 0.051, 0.042, 8, 0.003)

	k.push(Vector3(-0.107, 0, 0.078), Vector3(0, -90, 0))
	_schild(k, "TKM", 0.036)
	k.pop()


static func _felsanker(k: MeshKit) -> void:
	k.mat(STAHL, 0.83, 0.40)
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.35),
		Vector2(0.012, -0.332),
		Vector2(0.021, -0.30),
		Vector2(0.021, 0.147),
		Vector2(0.032, 0.17),
		Vector2(0.032, 0.207),
		Vector2(0, 0.207),
	]), 10)
	k.pop()

	for i: int in 7:
		var z := -0.265 + float(i) * 0.058
		k.mat(DUNKEL, 0.78, 0.46)
		_scheibe(k, Vector3(0, 0, z), Vector3.BACK,
			0.027, 0.016, 8, 0.0015)

	k.mat(GELB, 0.52, 0.57)
	_scheibe(k, Vector3(0, 0, 0.151),
		Vector3.BACK, 0.08, 0.024, 16, 0.003)
	k.mat(CHROM, 0.86, 0.34)
	_scheibe(k, Vector3(0, 0, 0.18),
		Vector3.BACK, 0.049, 0.045, 6, 0.003)

	# Geschmiedete, tatsächlich durchbrochene Öse.
	k.mat(STAHL, 0.84, 0.39)
	k.push(Vector3(0, 0, 0.27))
	k.torus(0.059, 0.021, 18, 7)
	k.pop()

	k.mat(DUNKEL, 0.76, 0.45)
	_stab(k, Vector3(0, 0, 0.187),
		Vector3(0, 0, 0.226), 0.035, 10, 0.003)


# ---------------------------------------------------------------------------
# Schuttschild
# Die Kettenglieder sind geschlossene Lochkörper. Die überlappenden
# Stege halten die Ketten auch nach einem Schnitt am jeweiligen Rest.
# ---------------------------------------------------------------------------

static func _schuttschild(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.77, 0.48)
		k.box(Vector3(0.32, 0.071, 0.25), 0.011,
			Vector3(s * 1.02, 0.0355, 0))
		k.mat(GELB, 0.49, 0.56)
		k.box(Vector3(0.105, 1.131, 0.13), 0.012,
			Vector3(s * 1.138, 0.6045, 0))

		for z: float in [-0.073, 0.073]:
			k.mat(STAHL, 0.75, 0.47)
			k.push(Vector3(0, 0, z))
			k.extrude(PackedVector2Array([
				Vector2(s * 0.91, 0.059),
				Vector2(s * 1.15, 0.059),
				Vector2(s * 1.15, 0.32),
				Vector2(s * 1.09, 0.31),
			]), 0.031, 0.004)
			k.pop()

	k.mat(GELB, 0.48, 0.54)
	k.box(Vector3(2.4, 0.119, 0.152), 0.015,
		Vector3(0, 1.1405, 0))
	k.mat(GRUEN, 0.62, 0.50)
	k.box(Vector3(2.274, 0.073, 0.102), 0.009,
		Vector3(0, 0.147, 0))

	# Zehn Stränge mit jeweils sechs wechselnd ausgerichteten Gliedern.
	for i: int in 10:
		var x := -0.972 + float(i) * 0.216
		k.mat(DUNKEL, 0.77, 0.48)
		k.box(Vector3(0.115, 0.095, 0.082), 0.007,
			Vector3(x, 1.064, 0))

		for j: int in 6:
			var y := 0.996 - j * 0.151
			var winkel := 0.0 if j % 2 == 0 else 55.0
			k.mat(STAHL if (i + j) % 3 else DUNKEL, 0.78, 0.49)
			k.push(Vector3(x, y, 0), Vector3(0, winkel, 0))
			k.frame(
				MeshKit.round_rect(0.148, 0.204, 0.057, 2),
				MeshKit.round_rect(0.088, 0.144, 0.030, 2),
				0.038
			)
			k.pop()

		# Kleine verbindende Querstifte an den Gliedstößen.
		for j: int in 5:
			k.mat(DUNKEL, 0.77, 0.48)
			k.box(Vector3(0.063, 0.037, 0.046), 0.0,
				Vector3(x, 0.9205 - j * 0.151, 0))

	for s: float in [-1.0, 1.0]:
		for y: float in [0.38, 0.77, 1.14]:
			_bolzen(k, Vector3(s * 1.138, y,
				-0.076 if y > 1.1 else -0.065),
				Vector3.FORWARD, 0.017)

	k.push(Vector3(0, 1.14, -0.080), Vector3(0, 180, 0))
	_schild(k, "HBS", 0.066)
	k.pop()


# ---------------------------------------------------------------------------
# Mineralien
# Geschlossene, gebrochene Körper mit gemeinsamen Kanten.
# Farbbänder folgen den Bruchflächen. Die Kristalle wachsen aus dem Kern.
# ---------------------------------------------------------------------------

static func _erz_eisen(k: MeshKit) -> void:
	_erz(k, 1703, ROST, 0)


static func _erz_nickel(k: MeshKit) -> void:
	_erz(k, 2711, NICKEL, 1)


static func _erz_eis(k: MeshKit) -> void:
	_erz(k, 3719, EIS, 2)


static func _erz_kristall(k: MeshKit) -> void:
	_erz(k, 4721, KRISTALL, 3)


static func _erz_strahl(k: MeshKit) -> void:
	_erz(k, 5737, PECH, 4)


## Geschlossenes Dreieck mit vorgegebener Außenrichtung.
static func _bruchtri(k: MeshKit, a: Vector3, b: Vector3,
		c: Vector3, richtung: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(richtung) < 0.0:
		n = -n
	k.tri(k.vert(a, n, 0.37), k.vert(b, n, 0.37),
		k.vert(c, n, 0.37))


static func _erz(k: MeshKit, samen: int, mineral: Color,
		art: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = samen

	var n := 16
	var ringzahl := 8
	var p := PackedVector3Array()
	var mass := Vector3(0.225, 0.19, 0.21)

	if art == 3:
		mass = Vector3(0.217, 0.145, 0.20)

	p.push_back(Vector3(-0.018, -mass.y, 0.011))

	for j: int in range(1, ringzahl):
		var f := PI * float(j) / ringzahl
		var phase := rng.randf_range(-0.095, 0.095)
		for i: int in n:
			var a := TAU * i / n + phase
			var rho := rng.randf_range(0.82, 1.075)
			var d := Vector3(
				sin(f) * cos(a) * rho,
				-cos(f) * rng.randf_range(0.91, 1.02),
				sin(f) * sin(a) * rho
			)

			d.x += d.y * 0.075
			d.z -= d.y * 0.065

			var coupe := d.dot(Vector3(0.77, 0.23, 0.59))
			if coupe > 0.80:
				d *= 0.80 / coupe

			p.push_back(d * mass)

	var oben := p.size()
	p.push_back(Vector3(0.015, mass.y, -0.012))

	var idx := PackedInt32Array()
	for i: int in n:
		var j := (i + 1) % n
		idx.append_array(PackedInt32Array([0, 1 + i, 1 + j]))

		for r: int in range(ringzahl - 2):
			var a := 1 + r * n + i
			var b := 1 + r * n + j
			var c := a + n
			var d := b + n
			if (i + r) % 2 == 0:
				idx.append_array(PackedInt32Array([a, b, d, a, d, c]))
			else:
				idx.append_array(PackedInt32Array([a, b, c, b, d, c]))

		var ende := 1 + (ringzahl - 2) * n
		idx.append_array(PackedInt32Array([ende + i, ende + j, oben]))

	for t: int in range(0, idx.size(), 3):
		var a := p[idx[t]]
		var b := p[idx[t + 1]]
		var c := p[idx[t + 2]]
		var m := (a + b + c) / 3.0
		var ader := absf(m.y - m.x * 0.38 + m.z * 0.18
			+ 0.024 * sin(m.z * 31.0 + art))

		var hell := rng.randf_range(0.82, 1.14)
		if ader < 0.048:
			var farbe := mineral
			var metall := 0.74
			var rau := 0.42
			var glanz := 0.0
			if art == 0:
				metall = 0.48
				rau = 0.68
			elif art == 2:
				metall = 0.17
				rau = 0.24
			elif art == 3:
				metall = 0.25
				rau = 0.26
				glanz = 0.12
			elif art == 4:
				metall = 0.52
				rau = 0.38
				if ader < 0.014 or t % 21 == 0:
					farbe = STRAHL
					glanz = 0.32

			k.mat(Color(farbe.r * hell, farbe.g * hell,
				farbe.b * hell), metall, rau, glanz)
		else:
			k.mat(Color(FELS.r * hell, FELS.g * hell,
				FELS.b * hell), 0.19, 0.84)

		_bruchtri(k, a, b, c, m)

	if art == 3:
		_kristalle(k, rng)
	elif art == 2:
		_eisbruch(k)


static func _kristalle(k: MeshKit, rng: RandomNumberGenerator) -> void:
	for i: int in 7:
		var a := TAU * i / 7.0
		var r := 0.061 if i > 0 else 0.0
		var p := Vector3(cos(a) * r, 0.054, sin(a) * r)
		var d := Vector3(cos(a) * 0.29, 1, sin(a) * 0.29).normalized()
		var l := rng.randf_range(0.115, 0.171)
		var w := rng.randf_range(0.020, 0.033)

		k.push_dir(p, d)
		k.mat(KRISTALL.lerp(Color("99ede1"), float(i % 3) * 0.18),
			0.24, 0.23, 0.15)
		k.lathe(PackedVector2Array([
			Vector2(0, 0),
			Vector2(w, 0),
			Vector2(w, l * 0.72),
			Vector2(w * 0.73, l * 0.85),
			Vector2(0, l),
		]), 6, 8.0)
		k.pop()


static func _eisbruch(k: MeshKit) -> void:
	for i: int in 3:
		var x := -0.074 + i * 0.061
		k.mat(EIS.lerp(Color("d9eff5"), i * 0.18),
			0.12, 0.22, 0.035)
		k.push(Vector3(x, 0.103, -0.049),
			Vector3(8, i * 23.0, -12.0 + i * 9.0))
		k.extrude(PackedVector2Array([
			Vector2(-0.046, -0.048),
			Vector2(0.036, -0.043),
			Vector2(0.048, 0.015),
			Vector2(0.014, 0.062),
			Vector2(-0.033, 0.046),
		]), 0.092, 0.002)
		k.pop()


# ---------------------------------------------------------------------------
# Aufgesetzte Erzader
# Ein geschlossener Gesteinsrücken, Unterseite bei y = -0.15.
# Metallische Bruchflächen bilden verzweigte, durchgehende Bänder.
# ---------------------------------------------------------------------------

static func _ader(k: MeshKit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 198607

	var n := 40
	var anzahl := 6
	var ringe: Array[PackedVector3Array] = []
	var radien := PackedFloat32Array()

	for i: int in n:
		var a := TAU * i / n
		var r := rng.randf_range(0.84, 1.0)
		if i % 10 == 0:
			r = 1.0
		radien.push_back(r)

	for j: int in range(anzahl):
		var ring := PackedVector3Array()
		var f := 1.0 - float(j) / float(anzahl)
		for i: int in n:
			var a := TAU * i / n
			var r := radien[i] * f
			var x := 1.10 * cos(a) * r
			var z := 0.80 * sin(a) * r
			var y := -0.054 + 0.23 * (1.0 - f * f)
			y += rng.randf_range(-0.035, 0.024)
			if j == 0:
				y = rng.randf_range(-0.115, -0.044)
			ring.push_back(Vector3(x, minf(y, 0.194), z))
		ringe.push_back(ring)

	for j: int in range(anzahl - 1):
		for i: int in n:
			var i2 := (i + 1) % n
			var a := ringe[j][i]
			var b := ringe[j][i2]
			var c := ringe[j + 1][i2]
			var d := ringe[j + 1][i]
			_aderfarbe(k, (a + b + c) / 3.0, rng)
			_bruchtri(k, a, b, c, Vector3.UP)
			_aderfarbe(k, (a + c + d) / 3.0, rng)
			_bruchtri(k, a, c, d, Vector3.UP)

	var mitte := Vector3(0.015, 0.20, -0.018)

	for i: int in n:
		var i2 := (i + 1) % n
		var a := ringe[anzahl - 1][i]
		var b := ringe[anzahl - 1][i2]
		_aderfarbe(k, (a + b + mitte) / 3.0, rng)
		_bruchtri(k, a, b, mitte, Vector3.UP)

		var rand_a := ringe[0][i]
		var rand_b := ringe[0][i2]
		var boden_a := Vector3(rand_a.x, -0.15, rand_a.z)
		var boden_b := Vector3(rand_b.x, -0.15, rand_b.z)

		k.mat(FELS.darkened(0.19), 0.21, 0.85)
		_flaeche(k, rand_a, rand_b, boden_b, boden_a,
			Vector3(rand_a.x, 0, rand_a.z))
		_bruchtri(k, boden_a, boden_b,
			Vector3(0, -0.15, 0), Vector3.DOWN)

	# Herausgebrochene Metallrippen sitzen tief im Gestein.
	for i: int in 17:
		var x := -0.79 + float(i) * 0.097
		var z := 0.17 * sin(x * 5.0) + 0.11 * x
		var y := 0.135 - 0.19 * x * x
		k.mat(NICKEL.lerp(MESSING, float(i % 4) * 0.17), 0.82, 0.35)
		k.push(Vector3(x, y - 0.048, z),
			Vector3(0, 15.0 * sin(x * 6.0), 0))
		k.extrude(PackedVector2Array([
			Vector2(-0.067, -0.085),
			Vector2(0.062, -0.085),
			Vector2(0.071, 0.042),
			Vector2(0.016, 0.082),
			Vector2(-0.053, 0.065),
		]), 0.085, 0.004)
		k.pop()


static func _aderfarbe(k: MeshKit, p: Vector3,
		rng: RandomNumberGenerator) -> void:
	var haupt := absf(p.z - 0.17 * sin(p.x * 5.0) - 0.11 * p.x)
	var zweig := absf(p.z + 0.55 * p.x - 0.18)
	var hell := rng.randf_range(0.82, 1.15)
	if haupt < 0.105 or (zweig < 0.055 and p.x > -0.22):
		var farbe := NICKEL.lerp(MESSING, rng.randf_range(0.08, 0.65))
		k.mat(Color(farbe.r * hell, farbe.g * hell,
			farbe.b * hell), 0.82, 0.37)
	else:
		k.mat(Color(FELS.r * hell, FELS.g * hell,
			FELS.b * hell), 0.19, 0.85)


# ---------------------------------------------------------------------------
# Bohrloch
# Durchgehend offener Ring mit Innenwand, Außenwand und Unterseite.
# Die losgebrochenen Schollen stecken im zusammenhängenden Kraterrand.
# ---------------------------------------------------------------------------

static func _bohrloch(k: MeshKit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 81173

	var n := 36
	var innen := PackedVector3Array()
	var grat := PackedVector3Array()
	var aussen := PackedVector3Array()
	var unten_i := PackedVector3Array()
	var unten_a := PackedVector3Array()

	for i: int in n:
		var a := TAU * i / n
		var d := Vector3(cos(a), 0, sin(a))

		# Der kleinste eingeschriebene Radius bleibt über 0.40.
		var ri := rng.randf_range(0.403, 0.423)
		var ra := rng.randf_range(0.577, 0.65)
		if i % 9 == 0:
			ra = 0.65

		innen.push_back(d * ri + Vector3.UP * rng.randf_range(0.115, 0.19))
		grat.push_back(d * rng.randf_range(0.47, 0.51)
			+ Vector3.UP * rng.randf_range(0.166, 0.239))
		aussen.push_back(d * ra + Vector3.UP * rng.randf_range(0.025, 0.081))
		unten_i.push_back(d * ri)
		unten_a.push_back(d * ra)

	for i: int in n:
		var j := (i + 1) % n
		var a := TAU * (float(i) + 0.5) / n
		var d := Vector3(cos(a), 0, sin(a))

		k.mat(FELS.darkened(0.39), 0.24, 0.84)
		_flaeche(k, unten_i[i], unten_i[j],
			innen[j], innen[i], -d)

		k.mat(FELS.lightened(rng.randf_range(0.015, 0.18)),
			0.22, 0.82)
		_bruchtri(k, innen[i], innen[j], grat[j], Vector3.UP)
		_bruchtri(k, innen[i], grat[j], grat[i], Vector3.UP)

		k.mat(FELS.lerp(STAHL, rng.randf_range(0.04, 0.32)),
			0.27, 0.81)
		_bruchtri(k, grat[i], grat[j], aussen[i], Vector3.UP)
		_bruchtri(k, grat[j], aussen[j], aussen[i], Vector3.UP)

		k.mat(FELS.darkened(0.12), 0.18, 0.88)
		_flaeche(k, aussen[i], aussen[j], unten_a[j], unten_a[i], d)
		_flaeche(k, unten_i[i], unten_a[i],
			unten_a[j], unten_i[j], Vector3.DOWN)

	# Radial ausgerichtete, kantige Schuttstücke.
	for i: int in 23:
		var a := TAU * i / 23.0
		var radius := rng.randf_range(0.49, 0.535)
		var h := 0.30 if i == 0 else rng.randf_range(0.205, 0.285)
		var breite := rng.randf_range(0.075, 0.129)
		var tiefe := rng.randf_range(0.082, 0.126)

		k.push(Vector3(radius * cos(a), 0, radius * sin(a)),
			Vector3(0, -rad_to_deg(a), 0))

		k.mat(FELS.lightened(rng.randf_range(0.025, 0.20)),
			0.24, 0.81)
		k.extrude(PackedVector2Array([
			Vector2(-breite * 0.5, 0.092),
			Vector2(breite * 0.45, 0.087),
			Vector2(breite * 0.52, h * 0.69),
			Vector2(breite * 0.19, h),
			Vector2(-breite * 0.31, h * 0.86),
		]), tiefe, 0.003)

		k.pop()

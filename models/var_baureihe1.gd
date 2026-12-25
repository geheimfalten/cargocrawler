extends RefCounted
## Baureihe 1 — ASTERION / VEKTRA

const N := preload("res://models/norm.gd")

const LACK := Color("2f4a3c")
const DUNKEL := Color("20352c")
const MESSING := Color("a07c3c")
const GOLD := Color("c3a265")
const KUPFER := Color("8f5a3a")
const DRAHT := Color("b47449")
const BAKELIT := Color("3a2820")
const CREME := Color("d8d2bd")
const PORZELLAN := Color("e4dfce")
const EISEN := Color("414643")
const SCHWARZ := Color("171b19")
const GLAS := Color("23413d")
const GLUT := Color("ffb653")
const ROT := Color("872f27")
const HALTER := Color("ea7a26")

const U := Vector3.UP
const F := Vector3.FORWARD
const X := Vector3.RIGHT
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return [
		"g1_reaktor",
		"g1_akkubank",
		"g1_verteiler",
		"g1_triebwerk",
		"g1_steuercomputer",
		"g1_funkgeraet",
		"g1_druckregler",
		"g1_schwerkraftplatte"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"g1_reaktor": _reaktor(k)
		"g1_akkubank": _akkubank(k)
		"g1_verteiler": _verteiler(k)
		"g1_triebwerk": _triebwerk(k)
		"g1_steuercomputer": _steuercomputer(k)
		"g1_funkgeraet": _funkgeraet(k)
		"g1_druckregler": _druckregler(k)
		"g1_schwerkraftplatte": _schwerkraftplatte(k)
	return k


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase := 0.006) -> void:
	var metall := 0.68
	var rau := 0.43
	if c == LACK or c == DUNKEL:
		metall = 0.38
		rau = 0.52
	elif c == BAKELIT or c == SCHWARZ or c == CREME or c == PORZELLAN:
		metall = 0.05
		rau = 0.36
	k.mat(c, metall, rau).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n := 16, fase := 0.003) -> void:
	var metall := 0.72
	var rau := 0.4
	if c == CREME or c == PORZELLAN or c == BAKELIT or c == SCHWARZ:
		metall = 0.04
		rau = 0.32
	elif c == LACK or c == DUNKEL:
		metall = 0.38
		rau = 0.5
	k.mat(c, metall, rau).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _schrift(k: MeshKit, p: Vector3, text: String, h: float, farbe := CREME) -> void:
	k.mat(farbe, 0.05, 0.62).push(p, Vector3(0, 180, 0)).label(text, h).pop()


static func _schild(k: MeshKit, p: Vector3, breite: float, text: String, h: float) -> void:
	_b(k, MESSING, p, Vector3(breite, h * 1.85, 0.024), 0.004)
	_schrift(k, p + F * 0.0128, text, h, SCHWARZ)


static func _niet(k: MeshKit, p: Vector3, achse: Vector3, r := 0.014) -> void:
	k.mat(GOLD, 0.72, 0.38).push_dir(p, achse)
	k.ellipsoid(Vector3(r, r * 0.74, r), 7, 4)
	k.pop()


static func _rahmen(k: MeshKit, p: Vector3, aussen: Vector2, innen: Vector2, radius: float, tiefe: float, farbe: Color) -> void:
	var ra := minf(radius, minf(aussen.x, aussen.y) * 0.46)
	var ri := minf(radius * 0.52, minf(innen.x, innen.y) * 0.46)
	k.mat(farbe, 0.69, 0.4).push(p)
	k.frame(MeshKit.round_rect(aussen.x, aussen.y, ra, 3),
		MeshKit.round_rect(innen.x, innen.y, ri, 3), tiefe)
	k.pop()


## Die Normlaschen reichen bei einigen Einbauplaetzen ueber die Blechkante.
## Nur deren aeussere Materialzugabe innerhalb des Einbauraums stauchen.
static func _laschen(k: MeshKit, art: String, grenze: Vector3) -> void:
	var start := k._v.size()
	N.halter(k, art, HALTER)
	for i in range(start, k._v.size()):
		var p := k._v[i]
		for a in 3:
			var lim := grenze[a]
			var betrag := absf(p[a])
			var beginn := lim - 0.018
			if betrag > beginn:
				var maximal := lim
				match art:
					"verteiler":
						if a == 2:
							maximal = 0.185
					"steuercomputer":
						if a == 2:
							maximal = 0.365
					"funkgeraet":
						if a == 2:
							maximal = 0.405
					"schwerkraftplatte":
						if a == 0:
							maximal = 0.844
				if maximal > lim:
					p[a] = signf(p[a]) * (beginn + (betrag - beginn) * 0.018 / (maximal - beginn))
		k._v[i] = p


## Frontales Drehspulinstrument. Ursprung auf der tragenden Blechflaeche.
static func _uhr(k: MeshKit, p: Vector3, r: float, winkel: float, einheit: String) -> void:
	k.push(p)
	_c(k, BAKELIT, Vector3(0, 0, -0.014), F, r, 0.044, 24, 0.006)
	_c(k, MESSING, Vector3(0, 0, -0.034), F, r * 0.93, 0.031, 24, 0.004)
	_c(k, CREME, Vector3(0, 0, -0.046), F, r * 0.807, 0.022, 24, 0.002)
	k.mat(GOLD, 0.76, 0.3).push_dir(Vector3(0, 0, -0.05), F)
	k.torus(r * 0.854, r * 0.057, 24, 6)
	k.pop()
	for i in 13:
		var w := deg_to_rad(-108.0 + i * 18.0)
		var laenge := r * (0.155 if i % 3 == 0 else 0.085)
		var abstand := r * 0.716 - laenge * 0.5
		k.push(Vector3(0, 0, -0.0505), Vector3(0, 0, rad_to_deg(w)))
		_b(k, ROT if i >= 11 else SCHWARZ, Vector3(0, abstand, 0),
			Vector3(r * 0.033, laenge, 0.021), 0.0)
		k.pop()
	k.push(Vector3(0, -r * 0.15, -0.054), Vector3(0, 0, winkel))
	_b(k, ROT, Vector3(0, r * 0.252, 0), Vector3(r * 0.047, r * 0.785, 0.022), 0.0)
	k.pop()
	_c(k, MESSING, Vector3(0, -r * 0.15, -0.059), F, r * 0.099, 0.023, 10, 0.001)
	_schrift(k, Vector3(0, -r * 0.46, -0.0578), einheit, r * 0.18, SCHWARZ)
	k.pop()


static func _knopf(k: MeshKit, p: Vector3, r: float, winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_c(k, MESSING, Vector3(0, 0, -0.009), F, r * 1.16, 0.03, 16, 0.003)
	k.mat(BAKELIT, 0.05, 0.32).push(Vector3(0, 0, -0.037))
	k.extrude(MeshKit.gear_outline(r, r * 0.89, 10), 0.044, 0.003)
	k.pop()
	_b(k, CREME, Vector3(0, r * 0.43, -0.052), Vector3(0.012, r * 0.68, 0.022), 0.001)
	k.pop()


## Porzellankoerper mit eingezogenen Taillen und zwei Schirmen.
static func _isolator(k: MeshKit, p: Vector3, achse: Vector3, r: float, h: float) -> void:
	k.push_dir(p, achse)
	k.mat(PORZELLAN, 0.02, 0.23)
	k.lathe(PackedVector2Array([
		Vector2(0, -h * 0.5),
		Vector2(r * 0.61, -h * 0.5),
		Vector2(r * 0.65, -h * 0.3),
		Vector2(r, -h * 0.235),
		Vector2(r, -h * 0.105),
		Vector2(r * 0.61, -h * 0.045),
		Vector2(r * 0.61, h * 0.075),
		Vector2(r * 0.96, h * 0.14),
		Vector2(r * 0.96, h * 0.265),
		Vector2(r * 0.58, h * 0.34),
		Vector2(r * 0.55, h * 0.5),
		Vector2(0, h * 0.5)
	]), 12)
	k.pop()


## Roehre mit dunklem Sockel, warmem Kolben und aufgesetzter Anodenkappe.
static func _roehre(k: MeshKit, p: Vector3, r: float, h: float, hell: float) -> void:
	k.push(p)
	_c(k, BAKELIT, Vector3(0, h * 0.105, 0), U, r * 1.09, h * 0.25, 12, 0.003)
	_c(k, MESSING, Vector3(0, h * 0.215, 0), U, r * 1.04, h * 0.115, 12, 0.002)
	k.mat(Color("b96d37"), 0.12, 0.18, hell)
	k.lathe(PackedVector2Array([
		Vector2(0, h * 0.225),
		Vector2(r * 0.77, h * 0.225),
		Vector2(r * 0.81, h * 0.32),
		Vector2(r, h * 0.42),
		Vector2(r, h * 0.78),
		Vector2(r * 0.93, h * 0.86),
		Vector2(r * 0.68, h * 0.93),
		Vector2(r * 0.25, h * 0.96),
		Vector2(0, h * 0.96)
	]), 12, 45.0)
	_c(k, EISEN, Vector3(0, h * 0.955, 0), U, r * 0.38, h * 0.09, 10, 0.002)
	k.mat(GLUT, 0.05, 0.24, minf(1.0, hell + 0.22))
	k.box(Vector3(r * 0.26, h * 0.31, 0.021), 0.003, Vector3(0, h * 0.59, -r * 0.94))
	k.pop()


static func _spirale(k: MeshKit, p: Vector3, achse: Vector3, radius: float, hoehe: float, windungen: int, dicke: float, seg := 16) -> void:
	var weg := PackedVector3Array()
	var anzahl := windungen * seg
	for i in anzahl + 1:
		var t := float(i) / anzahl
		var w := t * TAU * windungen
		weg.push_back(Vector3(cos(w) * radius, (t - 0.5) * hoehe, sin(w) * radius))
	k.mat(DRAHT, 0.8, 0.32).push_dir(p, achse)
	k.tube(weg, dicke, 6, true)
	k.pop()


# -----------------------------------------------------------------------------
# ASTERION BR 1-01 — stehender Kessel mit sechs Schaugläsern
# -----------------------------------------------------------------------------

static func _reaktor(k: MeshKit) -> void:
	k.mat(LACK, 0.43, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.087),
		Vector2(0.19, -1.087),
		Vector2(0.26, -1.048),
		Vector2(0.43, -0.998),
		Vector2(0.565, -0.922),
		Vector2(0.622, -0.79),
		Vector2(0.649, -0.57),
		Vector2(0.682, -0.38),
		Vector2(0.692, -0.23),
		Vector2(0.692, 0.25),
		Vector2(0.674, 0.42),
		Vector2(0.638, 0.61),
		Vector2(0.612, 0.8),
		Vector2(0.564, 0.915),
		Vector2(0.424, 0.997),
		Vector2(0.255, 1.048),
		Vector2(0.19, 1.087),
		Vector2(0, 1.087)
	]), 32, 46.0)

	for s: float in [-1.0, 1.0]:
		_c(k, DUNKEL, Vector3(0, s * 0.925, 0), U, 0.714, 0.115, 28, 0.016)
		_c(k, MESSING, Vector3(0, s * 0.965, 0), U, 0.731, 0.043, 28, 0.006)
		_c(k, KUPFER, Vector3(0, s * 0.338, 0), U, 0.707, 0.079, 28, 0.006)
		_c(k, MESSING, Vector3(0, s * 0.365, 0), U, 0.719, 0.031, 28, 0.004)
		_c(k, MESSING, Vector3(0, s * 1.066, 0), U, 0.226, 0.072, 20, 0.008)
		for j in 3:
			var y := s * (0.493 + 0.092 * j)
			var r := 0.671 - 0.012 * j
			k.mat(DRAHT, 0.8, 0.33).push(Vector3(0, y, 0))
			k.torus(r, 0.041, 24, 6)
			k.pop()
		for i in 12:
			var a := TAU * (i + 0.5) / 12.0
			var d := Vector3(cos(a), 0, sin(a))
			_niet(k, d * 0.704 + U * s * 0.326, d, 0.021)

	for i in 6:
		k.push(Vector3.ZERO, Vector3(0, 60.0 * i, 0))
		_c(k, BAKELIT, Vector3(0, 0, -0.681), F, 0.205, 0.094, 20, 0.008)
		_c(k, MESSING, Vector3(0, 0, -0.724), F, 0.186, 0.052, 20, 0.005)
		k.mat(GLUT, 0.1, 0.19, 0.8).push_dir(Vector3(0, 0, -0.748), F)
		k.cyl(0.14, 0.031, 20, 0.004)
		k.pop()
		k.mat(GOLD, 0.76, 0.32).push_dir(Vector3(0, 0, -0.752), F)
		k.torus(0.151, 0.017, 20, 6)
		k.pop()
		for j in 4:
			var w := TAU * j / 4.0 + PI * 0.25
			_niet(k, Vector3(cos(w) * 0.17, sin(w) * 0.17, -0.749), F, 0.012)
		k.pop()

	for i in 6:
		k.push(Vector3.ZERO, Vector3(0, 30.0 + i * 60.0, 0))
		_c(k, EISEN, Vector3(0, 0, -0.703), U, 0.029, 1.952, 10, 0.003)
		for s: float in [-1.0, 1.0]:
			_c(k, GOLD, Vector3(0, s * 0.988, -0.682), U, 0.048, 0.072, 6, 0.004)
		k.pop()

	_b(k, DUNKEL, Vector3(0, -0.803, -0.625), Vector3(0.57, 0.145, 0.103), 0.022)
	_schild(k, Vector3(0, -0.803, -0.681), 0.505, "ASTERION BR 1-01", 0.031)
	N.anschluesse(k, "reaktor", 0.12, "alt")
	N.halter(k, "reaktor", HALTER)


# -----------------------------------------------------------------------------
# ASTERION BR 1-02 — dreifacher Akkuschrank
# -----------------------------------------------------------------------------

static func _akkubank(k: MeshKit) -> void:
	# Durchgehende Rueckschale. Freie Einschubtiefe bis z = 0.198.
	_b(k, LACK, Vector3(0, -0.018, 0.272), Vector3(2.49, 1.722, 0.148), 0.035)
	_b(k, DUNKEL, Vector3(0, -0.864, 0), Vector3(2.59, 0.164, 0.68), 0.024)
	_b(k, MESSING, Vector3(0, -0.807, -0.012), Vector3(2.56, 0.044, 0.677), 0.006)
	_b(k, LACK, Vector3(0, -0.485, 0.04), Vector3(2.46, 0.69, 0.48), 0.032)
	_b(k, DUNKEL, Vector3(0, -0.155, 0.012), Vector3(2.48, 0.046, 0.61), 0.006)
	_b(k, LACK, Vector3(0, 0.506, 0.015), Vector3(2.48, 0.144, 0.61), 0.018)
	_b(k, MESSING, Vector3(0, 0.563, 0), Vector3(2.54, 0.043, 0.646), 0.007)

	for s: float in [-1.0, 1.0]:
		_b(k, LACK, Vector3(s * 1.207, -0.048, 0.006), Vector3(0.142, 1.636, 0.635), 0.026)
		_b(k, MESSING, Vector3(s * 1.236, -0.071, -0.309), Vector3(0.048, 1.48, 0.047), 0.008)
		for j in 7:
			_niet(k, Vector3(s * 1.236, -0.703 + j * 0.208, -0.332), F, 0.014)

	for x: float in [-0.4, 0.4]:
		_b(k, DUNKEL, Vector3(x, 0.15, 0.015), Vector3(0.116, 0.615, 0.59), 0.012)
		_b(k, KUPFER, Vector3(x, 0.15, -0.278), Vector3(0.051, 0.603, 0.044), 0.006)

	for x: float in [-0.8, 0.0, 0.8]:
		_rahmen(k, Vector3(x, 0.15, -0.286),
			Vector2(0.771, 0.651), Vector2(0.678, 0.578), 0.017, 0.057, MESSING)
		_b(k, SCHWARZ, Vector3(x, 0.15, 0.214), Vector3(0.696, 0.587, 0.052), 0.009)
		for s: float in [-1.0, 1.0]:
			_b(k, KUPFER, Vector3(x + s * 0.255, 0.15, 0.201),
				Vector3(0.052, 0.433, 0.035), 0.005)
			for t: float in [-1.0, 1.0]:
				_niet(k, Vector3(x + s * 0.36, 0.15 + t * 0.305, -0.312), F, 0.012)

	# Hochgezogener Traeger der Stromschienen.
	_b(k, DUNKEL, Vector3(0, 0.698, 0.19), Vector3(2.32, 0.32, 0.223), 0.025)
	_b(k, LACK, Vector3(0, 0.822, 0.103), Vector3(2.38, 0.087, 0.395), 0.014)
	for x: float in [-1.02, -0.62, -0.2, 0.2, 0.62, 1.02]:
		_isolator(k, Vector3(x, 0.681, -0.16), U, 0.09, 0.216)
		_c(k, MESSING, Vector3(x, 0.791, -0.16), U, 0.048, 0.063, 8, 0.004)
		_b(k, EISEN, Vector3(x, 0.593, -0.055), Vector3(0.13, 0.073, 0.273), 0.008)
	_b(k, DRAHT, Vector3(0, 0.772, -0.185), Vector3(2.22, 0.053, 0.064), 0.008)
	_b(k, KUPFER, Vector3(0, 0.708, -0.233), Vector3(2.22, 0.04, 0.048), 0.006)
	for s: float in [-1.0, 1.0]:
		_b(k, KUPFER, Vector3(s * 1.08, 0.703, -0.212), Vector3(0.055, 0.19, 0.072), 0.008)

	_b(k, BAKELIT, Vector3(0, -0.486, -0.217), Vector3(2.266, 0.556, 0.105), 0.027)
	for s: float in [-1.0, 1.0]:
		_uhr(k, Vector3(s * 0.666, -0.475, -0.267), 0.225, s * 31.0 - 8.0, "V")
		_knopf(k, Vector3(s * 0.229, -0.549, -0.267), 0.071, s * 35.0)
	_schild(k, Vector3(0, -0.33, -0.275), 0.645, "ASTERION BR 1-02", 0.039)
	for j in 4:
		_b(k, DUNKEL, Vector3(0, -0.465 - 0.044 * j, -0.275),
			Vector3(0.23, 0.022, 0.03), 0.004)
	N.anschluesse(k, "akkubank", 0.12, "alt")


# -----------------------------------------------------------------------------
# ASTERION BR 1-03 — offene Messerschalttafel
# -----------------------------------------------------------------------------

static func _messer(k: MeshKit, p: Vector3, neigung: float) -> void:
	k.push(p)
	_b(k, MESSING, Vector3(0, -0.059, -0.012), Vector3(0.071, 0.042, 0.047), 0.005)
	_b(k, MESSING, Vector3(0, 0.059, -0.012), Vector3(0.067, 0.044, 0.046), 0.005)
	for s: float in [-1.0, 1.0]:
		_b(k, DRAHT, Vector3(s * 0.021, 0.059, -0.039), Vector3(0.018, 0.048, 0.038), 0.003)
	_c(k, EISEN, Vector3(0, -0.059, -0.04), X, 0.017, 0.086, 8, 0.002)
	k.push(Vector3(0, -0.059, -0.04), Vector3(neigung, 0, 0))
	_b(k, GOLD, Vector3(0, 0.065, 0), Vector3(0.031, 0.151, 0.021), 0.003)
	_c(k, BAKELIT, Vector3(0, 0.14, 0), X, 0.022, 0.093, 10, 0.003)
	k.pop()
	k.pop()


static func _verteiler(k: MeshKit) -> void:
	_b(k, LACK, Vector3(0, 0, 0.084), Vector3(0.766, 1.01, 0.118), 0.024)
	_b(k, BAKELIT, Vector3(0, 0, 0.014), Vector3(0.727, 0.953, 0.076), 0.019)
	_rahmen(k, Vector3(0, 0, -0.016), Vector2(0.75, 0.973),
		Vector2(0.68, 0.9), 0.048, 0.034, MESSING)
	for s: float in [-1.0, 1.0]:
		_b(k, DUNKEL, Vector3(0, s * 0.476, 0.063), Vector3(0.762, 0.067, 0.151), 0.01)
		for x: float in [-0.319, 0.319]:
			_niet(k, Vector3(x, s * 0.42, -0.025), F, 0.013)

	for i in 3:
		var x := (i - 1) * 0.206
		_messer(k, Vector3(x, 0.104, -0.023), -22.0 - 3.0 * i)
		_messer(k, Vector3(x, -0.114, -0.023), -26.0 + 4.0 * i)

	for i in 4:
		var x := -0.252 + 0.168 * i
		_isolator(k, Vector3(x, -0.326, -0.056), U, 0.043, 0.149)
		for s: float in [-1.0, 1.0]:
			_b(k, MESSING, Vector3(x, -0.326 + s * 0.069, -0.04),
				Vector3(0.08, 0.035, 0.069), 0.004)
			_c(k, KUPFER, Vector3(x, -0.326 + s * 0.066, -0.068), U, 0.034, 0.035, 10, 0.002)

	_uhr(k, Vector3(0, 0.326, -0.023), 0.106, -29.0, "A")
	_schild(k, Vector3(-0.219, 0.338, -0.032), 0.212, "ASTERION", 0.026)
	_schild(k, Vector3(0.219, 0.338, -0.032), 0.204, "BR 1-03", 0.028)
	for s: float in [-1.0, 1.0]:
		for j in 3:
			_b(k, KUPFER, Vector3(s * 0.222, 0.246 + j * 0.023, -0.027),
				Vector3(0.137, 0.011, 0.022), 0.002)
	N.anschluesse(k, "verteiler", 0.12, "alt")
	_laschen(k, "verteiler", Vector3(0.4, 0.6, 0.15))


# -----------------------------------------------------------------------------
# ASTERION BR 1-04 — langgezogene kupferne Expansionsglocke
# -----------------------------------------------------------------------------

static func _triebwerk(k: MeshKit) -> void:
	# Lokales Y liegt entlang der Schubachse +Z.
	k.push_dir(Vector3.ZERO, Z)
	k.mat(KUPFER, 0.76, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.476, -0.725),
		Vector2(0.486, -0.59),
		Vector2(0.431, -0.386),
		Vector2(0.405, -0.221),
		Vector2(0.429, -0.035),
		Vector2(0.49, 0.166),
		Vector2(0.603, 0.414),
		Vector2(0.752, 0.685),
		Vector2(0.914, 0.974),
		Vector2(1.052, 1.25),
		Vector2(1.148, 1.49),
		Vector2(1.214, 1.699),
		Vector2(1.231, 1.773),
		Vector2(1.222, 1.799),
		Vector2(1.146, 1.799),
		Vector2(1.134, 1.711),
		Vector2(1.067, 1.513),
		Vector2(0.973, 1.276),
		Vector2(0.836, 1.008),
		Vector2(0.673, 0.72),
		Vector2(0.523, 0.445),
		Vector2(0.409, 0.19),
		Vector2(0.349, -0.021),
		Vector2(0.326, -0.22),
		Vector2(0.354, -0.409),
		Vector2(0.405, -0.602),
		Vector2(0.398, -0.725),
		Vector2(0.476, -0.725)
	]), 36, 42.0)

	# Geschlossene, aufgeschrumpfte Nahtbaender.
	var naehte: Array[Vector3] = [
		Vector3(0.453, -0.37, 0.028),
		Vector3(0.453, 0.0, 0.027),
		Vector3(0.598, 0.375, 0.031),
		Vector3(0.786, 0.72, 0.033),
		Vector3(0.978, 1.068, 0.035),
		Vector3(1.131, 1.401, 0.037),
		Vector3(1.229, 1.724, 0.042)
	]
	for j in naehte.size():
		var q := naehte[j]
		k.mat(MESSING if j == 6 or j == 0 else DRAHT, 0.76, 0.37)
		k.push(Vector3(0, q.y, 0)).torus(q.x, q.z, 32, 6).pop()
		if j == 2 or j == 4 or j == 6:
			for i in 16:
				var w := TAU * (i + 0.5 * (j % 3)) / 16.0
				var d := Vector3(cos(w), 0, sin(w))
				_niet(k, d * (q.x + q.z * 0.79) + U * q.y, d, 0.018)

	# Dunkler Hals und Brennkammer.
	_c(k, EISEN, Vector3(0, -0.908, 0), U, 0.461, 0.501, 28, 0.027)
	_c(k, DUNKEL, Vector3(0, -1.224, 0), U, 0.526, 0.569, 28, 0.035)
	_c(k, MESSING, Vector3(0, -0.741, 0), U, 0.511, 0.087, 24, 0.009)
	_c(k, MESSING, Vector3(0, -1.427, 0), U, 0.591, 0.101, 24, 0.012)
	_spirale(k, Vector3(0, -1.064, 0), U, 0.551, 0.592, 6, 0.046, 20)
	for i in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90.0 + 45.0, 0))
		_b(k, EISEN, Vector3(0, -1.094, -0.551), Vector3(0.074, 0.759, 0.124), 0.013)
		_c(k, MESSING, Vector3(0, -1.156, -0.645), U, 0.093, 0.435, 14, 0.007)
		_isolator(k, Vector3(0, -0.954, -0.645), U, 0.112, 0.228)
		for j in 3:
			_c(k, KUPFER, Vector3(0, -1.289 + j * 0.072, -0.645),
				U, 0.108, 0.039, 12, 0.003)
		k.pop()
	k.pop()

	# Gussstern, Aufhaengungen und Verteiler auf der Einspritzseite.
	_c(k, LACK, Vector3(0, 0, -1.54), Z, 0.808, 0.236, 24, 0.026)
	_c(k, MESSING, Vector3(0, 0, -1.64), Z, 0.842, 0.082, 24, 0.01)
	_c(k, BAKELIT, Vector3(0, 0, -1.679), Z, 0.488, 0.072, 24, 0.009)
	_c(k, MESSING, Vector3(0, 0, -1.712), Z, 0.273, 0.062, 20, 0.008)

	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_b(k, LACK, Vector3(sx * 0.568, sy * 0.568, -1.597),
				Vector3(0.278, 0.278, 0.255), 0.034)
			_b(k, MESSING, Vector3(sx * 0.624, sy * 0.624, -1.681),
				Vector3(0.181, 0.181, 0.07), 0.014)

	for i in 8:
		var a := TAU * i / 8.0
		var d := Vector3(cos(a), sin(a), 0)
		var t := Vector3(-sin(a), cos(a), 0)
		k.mat(DRAHT, 0.78, 0.35)
		k.tube(PackedVector3Array([
			d * 0.225 + F * 1.724,
			d * 0.343 + F * 1.746,
			d * 0.506 + t * 0.053 + F * 1.719,
			d * 0.621 + t * 0.064 + F * 1.646
		]), 0.025, 7)
		_c(k, GOLD, d * 0.696 + F * 1.678, F, 0.039, 0.055, 6, 0.003)

	_b(k, LACK, Vector3(0.739, 0, -1.625), Vector3(0.244, 0.278, 0.137), 0.026)
	_b(k, BAKELIT, Vector3(-0.42, -0.42, -1.653), Vector3(0.197, 0.183, 0.102), 0.016)
	_schild(k, Vector3(0, 0, -1.748), 0.458, "ASTERION BR 1-04", 0.029)
	N.anschluesse(k, "triebwerk", 0.12, "alt")
	N.halter(k, "triebwerk", HALTER)


# -----------------------------------------------------------------------------
# VEKTRA BR 1-05 — Roehrenrechner mit Lochstreifeneinzug
# -----------------------------------------------------------------------------

static func _steuercomputer(k: MeshKit) -> void:
	_b(k, DUNKEL, Vector3(0, -0.903, 0.004), Vector3(1.176, 0.112, 0.669), 0.022)
	_b(k, MESSING, Vector3(0, -0.865, -0.002), Vector3(1.158, 0.038, 0.657), 0.006)
	_b(k, LACK, Vector3(0, -0.474, 0.084), Vector3(1.102, 0.831, 0.481), 0.034)
	_b(k, LACK, Vector3(0, 0.402, 0.168), Vector3(1.108, 0.94, 0.318), 0.044)
	_b(k, DUNKEL, Vector3(0, 0.847, 0.144), Vector3(1.171, 0.096, 0.371), 0.024)
	_b(k, MESSING, Vector3(0, 0.811, 0.128), Vector3(1.139, 0.032, 0.371), 0.005)

	for s: float in [-1.0, 1.0]:
		_b(k, DUNKEL, Vector3(s * 0.535, -0.023, 0.154), Vector3(0.105, 1.713, 0.35), 0.024)
		_b(k, MESSING, Vector3(s * 0.562, -0.018, -0.013), Vector3(0.035, 1.56, 0.038), 0.006)
		for j in 6:
			_niet(k, Vector3(s * 0.562, -0.693 + 0.275 * j, -0.031), F, 0.012)

	# Glasvorderseite exakt bei z = -0.036. Keine Schrift auf dem Glas.
	_b(k, BAKELIT, Vector3(-0.22, 0.49, 0.011), Vector3(0.652, 0.497, 0.072), 0.031)
	k.mat(Color("0d2b20"), 0.09, 0.14, 0.065)
	k.box(Vector3(0.53, 0.37, 0.032), 0.0, Vector3(-0.22, 0.49, -0.02))
	_rahmen(k, Vector3(-0.22, 0.49, -0.023), Vector2(0.639, 0.48),
		Vector2(0.544, 0.384), 0.049, 0.051, MESSING)
	_rahmen(k, Vector3(-0.22, 0.49, -0.037), Vector2(0.587, 0.426),
		Vector2(0.542, 0.382), 0.018, 0.033, BAKELIT)

	# Rechte Bedienleiste mit zwei Stufenschaltern und Kontrollinstrument.
	_b(k, BAKELIT, Vector3(0.328, 0.492, 0.001), Vector3(0.364, 0.53, 0.064), 0.022)
	_uhr(k, Vector3(0.327, 0.603, -0.03), 0.12, 28.0, "V")
	_knopf(k, Vector3(0.246, 0.355, -0.03), 0.056, -38.0)
	_knopf(k, Vector3(0.414, 0.355, -0.03), 0.056, 51.0)
	_schild(k, Vector3(-0.216, 0.767, -0.001), 0.502, "VEKTRA BR 1-05", 0.034)

	# Offene Roehrenbank zwischen Schirm und Pult.
	_b(k, SCHWARZ, Vector3(0, 0.09, 0.012), Vector3(1.015, 0.258, 0.064), 0.014)
	_b(k, BAKELIT, Vector3(0, -0.027, -0.046), Vector3(1.053, 0.054, 0.185), 0.011)
	for i in 7:
		_roehre(k, Vector3(-0.426 + i * 0.142, -0.008, -0.066),
			0.045, 0.198, 0.39 + 0.09 * (i % 3))
	_b(k, MESSING, Vector3(0, 0.199, -0.028), Vector3(1.064, 0.034, 0.111), 0.006)

	# Angestelltes Schreibmaschinenpult.
	k.push(Vector3(0, -0.197, -0.132), Vector3(-21, 0, 0))
	_b(k, LACK, Vector3.ZERO, Vector3(1.136, 0.129, 0.369), 0.025)
	_b(k, BAKELIT, Vector3(0, 0.057, -0.004), Vector3(1.034, 0.051, 0.332), 0.013)
	for row in 3:
		for col in 10:
			var x := -0.434 + col * 0.094 + row * 0.012
			var z := -0.102 + row * 0.097
			_c(k, MESSING, Vector3(x, 0.093, z), U, 0.033, 0.041, 10, 0.0)
			_c(k, CREME if col < 8 else BAKELIT, Vector3(x, 0.113, z),
				U, 0.03, 0.023, 10, 0.0)
	k.pop()

	# Lochstreifenleser und Wartungstuer.
	_b(k, BAKELIT, Vector3(-0.217, -0.576, -0.164), Vector3(0.584, 0.392, 0.09), 0.022)
	_b(k, MESSING, Vector3(-0.217, -0.47, -0.22), Vector3(0.501, 0.078, 0.065), 0.011)
	_b(k, SCHWARZ, Vector3(-0.217, -0.469, -0.25), Vector3(0.413, 0.033, 0.026), 0.005)
	_b(k, CREME, Vector3(-0.217, -0.592, -0.248), Vector3(0.264, 0.24, 0.026), 0.004)
	for row in 6:
		for col in 5:
			if (row * 3 + col * 5 + row * col) % 7 < 4:
				_c(k, SCHWARZ, Vector3(-0.305 + col * 0.044, -0.504 - row * 0.035, -0.256),
					F, 0.009, 0.021, 7, 0.0)
	for s: float in [-1.0, 1.0]:
		_c(k, KUPFER, Vector3(-0.217 + s * 0.21, -0.486, -0.252), F, 0.041, 0.044, 12, 0.003)

	_b(k, DUNKEL, Vector3(0.303, -0.578, -0.161), Vector3(0.364, 0.427, 0.057), 0.015)
	for j in 6:
		_b(k, BAKELIT, Vector3(0.305, -0.47 - j * 0.044, -0.191),
			Vector3(0.277, 0.022, 0.03), 0.004)
	_knopf(k, Vector3(0.31, -0.757, -0.19), 0.041, 25.0)
	N.anschluesse(k, "steuercomputer", 0.12, "alt")
	_laschen(k, "steuercomputer", Vector3(0.6, 0.96, 0.345))


# -----------------------------------------------------------------------------
# VEKTRA BR 1-06 — Funkerstation mit Horn und Variometer
# -----------------------------------------------------------------------------

static func _funkgeraet(k: MeshKit) -> void:
	_b(k, DUNKEL, Vector3(0, -0.81, 0), Vector3(1.285, 0.125, 0.728), 0.024)
	_b(k, MESSING, Vector3(0, -0.769, -0.005), Vector3(1.258, 0.039, 0.715), 0.006)
	_b(k, LACK, Vector3(0, -0.045, 0.146), Vector3(1.203, 1.483, 0.424), 0.045)
	_b(k, DUNKEL, Vector3(0, 0.71, 0.119), Vector3(1.243, 0.151, 0.48), 0.027)
	_b(k, MESSING, Vector3(0, 0.665, 0.1), Vector3(1.222, 0.041, 0.48), 0.006)
	_b(k, BAKELIT, Vector3(0, 0.056, -0.062), Vector3(1.13, 1.157, 0.079), 0.027)
	_rahmen(k, Vector3(0, 0.051, -0.092), Vector2(1.166, 1.185),
		Vector2(1.086, 1.104), 0.057, 0.033, MESSING)

	for s: float in [-1.0, 1.0]:
		_b(k, DUNKEL, Vector3(s * 0.577, -0.045, 0.151), Vector3(0.094, 1.479, 0.414), 0.021)
		for j in 6:
			_niet(k, Vector3(s * 0.56, -0.453 + j * 0.198, -0.105), F, 0.014)

	# Grosses Abstimmrad mit Stationsskala und exzentrischem Fingergriff.
	_uhr(k, Vector3(-0.263, 0.334, -0.1), 0.268, -47.0, "KC")
	_c(k, BAKELIT, Vector3(-0.263, 0.299, -0.178), F, 0.112, 0.063, 24, 0.009)
	k.mat(MESSING, 0.74, 0.36).push_dir(Vector3(-0.263, 0.299, -0.207), F)
	k.torus(0.091, 0.014, 24, 6).pop()
	_c(k, GOLD, Vector3(-0.263, 0.299, -0.207), F, 0.034, 0.033, 12, 0.004)
	_c(k, BAKELIT, Vector3(-0.201, 0.345, -0.232), F, 0.024, 0.073, 12, 0.004)

	# Hohler Trichterlautsprecher mit umgelegtem Messingrand.
	k.push_dir(Vector3(0.292, 0.373, -0.087), F)
	k.mat(MESSING, 0.71, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(0.074, -0.038),
		Vector2(0.082, 0.056),
		Vector2(0.11, 0.115),
		Vector2(0.161, 0.166),
		Vector2(0.228, 0.212),
		Vector2(0.256, 0.226),
		Vector2(0.266, 0.246),
		Vector2(0.259, 0.263),
		Vector2(0.232, 0.263),
		Vector2(0.222, 0.243),
		Vector2(0.142, 0.194),
		Vector2(0.082, 0.139),
		Vector2(0.053, 0.067),
		Vector2(0.047, -0.038),
		Vector2(0.074, -0.038)
	]), 28, 44.0)
	k.mat(GOLD, 0.78, 0.31).push(Vector3(0, 0.249, 0)).torus(0.25, 0.018, 28, 7).pop()
	_c(k, SCHWARZ, Vector3(0, 0.025, 0), U, 0.059, 0.061, 16, 0.004)
	k.pop()

	# Variometerspule, waagerechte Achse.
	_b(k, DUNKEL, Vector3(-0.267, -0.134, -0.116), Vector3(0.501, 0.309, 0.076), 0.012)
	_c(k, BAKELIT, Vector3(-0.267, -0.134, -0.183), X, 0.096, 0.406, 18, 0.007)
	_spirale(k, Vector3(-0.267, -0.134, -0.183), X, 0.103, 0.354, 10, 0.015, 14)
	for s: float in [-1.0, 1.0]:
		_c(k, MESSING, Vector3(-0.267 + s * 0.209, -0.134, -0.183), X, 0.125, 0.044, 18, 0.005)
		_b(k, EISEN, Vector3(-0.267 + s * 0.209, -0.138, -0.131),
			Vector3(0.055, 0.26, 0.097), 0.008)

	# Roehrenfenster mit oberer und unterer Schutzleiste.
	_b(k, SCHWARZ, Vector3(0.272, -0.105, -0.108), Vector3(0.452, 0.335, 0.045), 0.013)
	_b(k, BAKELIT, Vector3(0.272, -0.247, -0.159), Vector3(0.475, 0.057, 0.167), 0.009)
	for i in 3:
		_roehre(k, Vector3(0.126 + 0.146 * i, -0.229, -0.169), 0.049, 0.25, 0.48 + 0.1 * i)
	_rahmen(k, Vector3(0.272, -0.105, -0.19), Vector2(0.502, 0.35),
		Vector2(0.447, 0.296), 0.032, 0.037, MESSING)
	for s: float in [-1.0, 1.0]:
		_b(k, MESSING, Vector3(0.272 + s * 0.233, -0.106, -0.145),
			Vector3(0.035, 0.337, 0.105), 0.004)

	_knopf(k, Vector3(-0.425, -0.405, -0.1), 0.065, -53.0)
	_knopf(k, Vector3(-0.222, -0.405, -0.1), 0.065, 16.0)
	_schild(k, Vector3(0.237, -0.393, -0.105), 0.49, "VEKTRA BR 1-06", 0.033)

	# Schwere Schreibplatte mit Morsetaste.
	_b(k, LACK, Vector3(0, -0.632, -0.13), Vector3(1.211, 0.158, 0.451), 0.029)
	_b(k, BAKELIT, Vector3(0.196, -0.548, -0.232), Vector3(0.565, 0.05, 0.245), 0.011)
	_b(k, MESSING, Vector3(0.035, -0.495, -0.223), Vector3(0.077, 0.103, 0.147), 0.009)
	_c(k, EISEN, Vector3(0.035, -0.46, -0.234), Z, 0.031, 0.197, 12, 0.003)
	k.push(Vector3(0.035, -0.46, -0.234), Vector3(0, 0, 5))
	_b(k, GOLD, Vector3(0.142, 0, 0), Vector3(0.384, 0.034, 0.061), 0.005)
	_c(k, BAKELIT, Vector3(0.305, 0.026, 0), U, 0.068, 0.065, 18, 0.009)
	k.pop()
	_c(k, MESSING, Vector3(0.302, -0.504, -0.234), U, 0.03, 0.055, 10, 0.003)
	for j in 4:
		_b(k, BAKELIT, Vector3(-0.355, -0.625, -0.35), Vector3(0.024 + j * 0.001, 0.045, 0.026), 0.003)
		if j < 3:
			_b(k, MESSING, Vector3(-0.495 + j * 0.096, -0.625, -0.349),
				Vector3(0.052, 0.038, 0.029), 0.004)
	N.anschluesse(k, "funkgeraet", 0.12, "alt")
	_laschen(k, "funkgeraet", Vector3(0.65, 0.875, 0.375))


# -----------------------------------------------------------------------------
# ASTERION BR 1-07 — mechanischer Gewichtsregler
# -----------------------------------------------------------------------------

static func _druckregler(k: MeshKit) -> void:
	_b(k, DUNKEL, Vector3(0, -0.321, 0), Vector3(0.507, 0.087, 0.459), 0.017)
	_b(k, MESSING, Vector3(0, -0.29, 0), Vector3(0.484, 0.038, 0.434), 0.006)
	_b(k, LACK, Vector3(0, -0.226, 0), Vector3(0.312, 0.165, 0.291), 0.023)

	_c(k, KUPFER, Vector3(0, -0.096, 0), X, 0.091, 0.714, 20, 0.008)
	for s: float in [-1.0, 1.0]:
		_c(k, MESSING, Vector3(s * 0.274, -0.096, 0), X, 0.131, 0.065, 18, 0.009)
		_c(k, GOLD, Vector3(s * 0.302, -0.096, 0), X, 0.115, 0.032, 18, 0.004)
		for j in 6:
			var a := TAU * j / 6.0
			_c(k, EISEN, Vector3(s * 0.311, -0.096 + cos(a) * 0.103, sin(a) * 0.103),
				X, 0.015, 0.033, 6, 0.002)

	# Geformte Membrankammer.
	k.mat(MESSING, 0.72, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.237),
		Vector2(0.119, -0.237),
		Vector2(0.15, -0.203),
		Vector2(0.167, -0.154),
		Vector2(0.17, -0.066),
		Vector2(0.19, -0.015),
		Vector2(0.213, 0.012),
		Vector2(0.213, 0.049),
		Vector2(0.177, 0.067),
		Vector2(0.143, 0.107),
		Vector2(0.104, 0.134),
		Vector2(0.074, 0.146),
		Vector2(0, 0.146)
	]), 24, 42.0)
	_c(k, DUNKEL, Vector3(0, 0.021, 0), U, 0.224, 0.036, 24, 0.004)
	k.mat(GOLD, 0.77, 0.32).push(Vector3(0, 0.047, 0)).torus(0.203, 0.015, 24, 6).pop()
	for i in 10:
		var w := TAU * i / 10.0
		_c(k, EISEN, Vector3(cos(w) * 0.185, 0.057, sin(w) * 0.185), U, 0.017, 0.053, 6, 0.002)

	_c(k, BAKELIT, Vector3(0, 0.151, 0), U, 0.075, 0.063, 16, 0.005)
	_c(k, GOLD, Vector3(0, 0.19, 0), U, 0.032, 0.105, 14, 0.003)
	_b(k, MESSING, Vector3(-0.12, 0.161, 0), Vector3(0.053, 0.22, 0.088), 0.009)
	_c(k, EISEN, Vector3(-0.12, 0.248, 0), Z, 0.038, 0.137, 12, 0.004)
	k.push(Vector3(-0.12, 0.248, 0), Vector3(0, 0, -6.0))
	_b(k, GOLD, Vector3(0.126, 0, 0), Vector3(0.615, 0.039, 0.05), 0.007)
	_c(k, BAKELIT, Vector3(0.347, 0, 0), X, 0.082, 0.107, 18, 0.008)
	_c(k, MESSING, Vector3(0.351, 0, 0), X, 0.087, 0.029, 18, 0.003)
	k.mat(BAKELIT, 0.08, 0.27).push(Vector3(-0.177, 0, 0)).sphere(0.051, 14, 8).pop()
	k.pop()

	# Seitlich gefasstes Schauglas mit Fluessigkeitssaeule.
	for y: float in [-0.13, 0.106]:
		_b(k, MESSING, Vector3(0.119, y, -0.148), Vector3(0.087, 0.057, 0.143), 0.008)
		_c(k, GOLD, Vector3(0.12, y, -0.198), U, 0.043, 0.053, 12, 0.004)
	k.mat(GLAS, 0.1, 0.13, 0.12).push(Vector3(0.12, -0.012, -0.198))
	k.cyl(0.031, 0.229, 14, 0.004).pop()
	k.mat(Color("d69a4c"), 0.1, 0.2, 0.32)
	k.box(Vector3(0.025, 0.136, 0.023), 0.004, Vector3(0.12, -0.051, -0.223))
	for j in 6:
		_b(k, CREME, Vector3(0.153, -0.087 + j * 0.032, -0.212),
			Vector3(0.033, 0.008, 0.022), 0.0)
	_b(k, EISEN, Vector3(0.163, -0.007, -0.194), Vector3(0.023, 0.244, 0.036), 0.003)

	_b(k, DUNKEL, Vector3(-0.082, -0.106, -0.154), Vector3(0.205, 0.182, 0.089), 0.015)
	_uhr(k, Vector3(-0.082, -0.103, -0.172), 0.083, 32.0, "P")
	_schild(k, Vector3(0, -0.315, -0.229), 0.381, "ASTERION BR 1-07", 0.024)
	N.anschluesse(k, "druckregler", 0.12, "alt")
	N.halter(k, "druckregler", HALTER)


# -----------------------------------------------------------------------------
# ASTERION BR 1-08 — flache Induktionsplatte mit vier Sichtfeldern
# -----------------------------------------------------------------------------

static func _schwerkraftplatte(k: MeshKit) -> void:
	# Gusssockel mit abgesetzter, abgerundeter Aussenkontur.
	k.mat(DUNKEL, 0.47, 0.52).push(Vector3(0, -0.038, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(1.564, 1.588, 0.128, 5), 0.062, 0.009)
	k.pop()

	k.mat(MESSING, 0.75, 0.39).push(Vector3(0, 0.009, 0), Vector3(90, 0, 0))
	k.frame(MeshKit.round_rect(1.592, 1.594, 0.128, 5),
		MeshKit.round_rect(1.397, 1.399, 0.089, 5), 0.081)
	k.pop()

	# Die dunklen Glasbetten liegen unter der sichtbaren Wicklung.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := Vector3(sx * 0.356, -0.006, sz * 0.356)
			k.mat(GLAS, 0.13, 0.12, 0.095).push(p, Vector3(90, 0, 0))
			k.extrude(MeshKit.round_rect(0.662, 0.662, 0.089, 4), 0.034, 0.005)
			k.pop()

	# Konzentrische, dicke Kupferwicklungen.
	for j in 7:
		var r := 0.195 + 0.073 * j
		k.mat(DRAHT if j % 3 else KUPFER, 0.81, 0.31)
		k.push(Vector3(0, 0.019, 0)).torus(r, 0.029, 36, 7).pop()

	# Tragkreuz und vier einzelne Messingfassungen.
	_b(k, LACK, Vector3.ZERO, Vector3(1.47, 0.101, 0.087), 0.009)
	_b(k, LACK, Vector3(0, 0.002, 0), Vector3(0.087, 0.105, 1.47), 0.009)
	_b(k, MESSING, Vector3(0, 0.046, 0), Vector3(1.415, 0.028, 0.036), 0.004)
	_b(k, MESSING, Vector3(0, 0.047, 0), Vector3(0.036, 0.028, 1.415), 0.004)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.push(Vector3(sx * 0.363, 0.033, sz * 0.363), Vector3(90, 0, 0))
			_rahmen(k, Vector3.ZERO, Vector2(0.711, 0.711),
				Vector2(0.631, 0.631), 0.092, 0.048, MESSING)
			k.pop()
			# Emaillierte Eckbeschlaege der Glasfelder.
			_c(k, LACK, Vector3(sx * 0.611, 0.027, sz * 0.611), U, 0.077, 0.061, 12, 0.005)
			_c(k, GOLD, Vector3(sx * 0.611, 0.053, sz * 0.611), U, 0.035, 0.026, 6, 0.003)

	# Zentraler Magnettopf mit eingelegtem Ziermedaillon.
	_c(k, BAKELIT, Vector3(0, 0.01, 0), U, 0.18, 0.094, 24, 0.007)
	_c(k, MESSING, Vector3(0, 0.044, 0), U, 0.157, 0.044, 24, 0.005)
	_c(k, LACK, Vector3(0, 0.049, 0), U, 0.127, 0.038, 24, 0.004)
	k.mat(GOLD, 0.74, 0.33).push(Vector3(0, 0.055, 0)).torus(0.103, 0.012, 24, 6).pop()
	_c(k, MESSING, Vector3(0, 0.055, 0), U, 0.054, 0.027, 8, 0.003)

	# Einlass auf der rechten Seite und angeschraubte Randsegmente.
	_b(k, LACK, Vector3(0.698, -0.002, 0), Vector3(0.102, 0.117, 0.247), 0.012)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_b(k, DUNKEL, Vector3(s * 0.749, 0, t * 0.6),
				Vector3(0.095, 0.092, 0.185), 0.009)
		for j in 9:
			var q := -0.64 + 0.16 * j
			_niet(k, Vector3(q, 0.049, s * 0.749), U, 0.018)
			if absf(q) > 0.12:
				_niet(k, Vector3(s * 0.748, 0.049, q), U, 0.018)

	# Oberseitige Fabrikplakette.
	k.push(Vector3(0, 0.051, -0.747), Vector3(90, 0, 0))
	_b(k, BAKELIT, Vector3.ZERO, Vector3(0.541, 0.077, 0.029), 0.005)
	_schrift(k, Vector3(0, 0, -0.0153), "ASTERION BR 1-08", 0.033, CREME)
	k.pop()
	N.anschluesse(k, "schwerkraftplatte", 0.12, "alt")
	_laschen(k, "schwerkraftplatte", Vector3(0.8, 0.07, 0.8))

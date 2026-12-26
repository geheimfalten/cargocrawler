extends RefCounted

const STAHL := Color("5d7480")
const KANTE := Color("394c56")
const BLECH := Color("a6b5ad")
const CREME := Color("d8d3bc")
const GRUEN := Color("477466")
const GUMMI := Color("22292a")
const SCHWARZ := Color("151d20")
const METALL := Color("a4a8a0")
const MESSING := Color("b69a57")
const ORANGE := Color("ea7a26")
const OCKER := Color("bc963e")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const BLAU := Color("2f7fb5")
const DATEN := Color("3f4a50")
const GLAS := Color("163d32")
const PHOSPHOR := Color("83ef9c")
const LED := Color("69df8c")
const AMBER := Color("ffcb58")
const ALARM := Color("f44332")
const LEDER := Color("594b40")
const FLICKEN := Color("8c7153")


static func ids() -> PackedStringArray:
	return [
		"f_bruecke_pult",
		"f_kommandosessel",
		"f_kartentisch",
		"f_reaktorpult",
		"f_ladepult",
		"f_luftpult",
		"f_netzpult",
		"f_rechner",
		"f_schott",
		"f_wartungsluke",
		"f_anzeige",
		"f_deckenlampe",
		"f_notlampe"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"f_bruecke_pult":
			_bruecke(k)
		"f_kommandosessel":
			_sessel(k)
		"f_kartentisch":
			_kartentisch(k)
		"f_reaktorpult":
			_reaktor(k)
		"f_ladepult":
			_ladepult(k)
		"f_luftpult":
			_luftpult(k)
		"f_netzpult":
			_netzpult(k)
		"f_rechner":
			_rechner(k)
		"f_schott":
			_schott(k)
		"f_wartungsluke":
			_luke(k)
		"f_anzeige":
			_anzeige(k)
		"f_deckenlampe":
			_deckenlampe(k)
		"f_notlampe":
			_notlampe(k)
	return k.recenter()


# Bedienbaugruppen werden lokal von +Z betrachtet.
static func _kasten(k: MeshKit, c: Color, p: Vector3, size: Vector3, b: float = 0.006) -> void:
	k.mat(c, 0.32, 0.53).box(size, b, p)


static func _rund(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, r: float) -> void:
	k.mat(c, 0.28, 0.52).push(p)
	k.extrude(MeshKit.round_rect(w, h, r, 3), d, minf(0.005, r * 0.24))
	k.pop()


static func _scheibe(k: MeshKit, c: Color, p: Vector3, r: float, d: float, n: int = 16, glow: float = 0.0) -> void:
	k.mat(c, 0.32, 0.38, glow).push_dir(p, Vector3.BACK)
	k.cyl(r, d, n, minf(0.003, d * 0.18))
	k.pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, r: float, dicke: float, n: int = 20) -> void:
	k.mat(c, 0.56, 0.38).push_dir(p, Vector3.BACK)
	k.torus(r, dicke, n, 6)
	k.pop()


static func _rohr(k: MeshKit, c: Color, punkte: PackedVector3Array, r: float, n: int = 8) -> void:
	k.mat(c, 0.32, 0.52).tube(punkte, r, n)


static func _stange(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, n: int = 10) -> void:
	k.mat(c, 0.58, 0.42).push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, minf(0.002, r * 0.2))
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3, normal: Vector3, r: float = 0.012) -> void:
	# Die Unterlegscheibe sitzt etwas in der Montageflaeche.
	k.mat(METALL, 0.78, 0.42).bolt(p - normal * (r * 0.22), normal, r)


static func _schrift(k: MeshKit, wort: String, p: Vector3, h: float, c: Color, glow: float = 0.0) -> void:
	# Geschlossene Drucksegmente aus der Schrift des Baukastens.
	var px := h / 7.0
	var breite := float(wort.length() * 6 - 1)
	k.mat(c, 0.08, 0.56, glow).push(p)
	for i: int in wort.length():
		var code: String = MeshKit.FONT.get(wort[i].to_upper(), "")
		if code.is_empty():
			continue
		for x: int in 5:
			var bits := code.substr(x * 2, 2).hex_to_int()
			var y := 0
			while y < 7:
				if (bits & (1 << y)) == 0:
					y += 1
					continue
				var ende := y
				while ende < 6 and (bits & (1 << (ende + 1))) != 0:
					ende += 1
				var mitte_x := (float(i * 6 + x) + 0.5 - breite * 0.5) * px
				var mitte_y := (3.0 - float(y + ende) * 0.5) * px
				k.box(Vector3(px * 0.985, px * float(ende - y + 1), 0.0024), 0.0, Vector3(mitte_x, mitte_y, 0.0004))
				y = ende + 1
	k.pop()


static func _licht(k: MeshKit, p: Vector3, c: Color, r: float = 0.016, an: bool = true) -> void:
	_scheibe(k, GUMMI, p + Vector3(0, 0, 0.004), r * 1.36, 0.014, 10)
	k.mat(c, 0.08, 0.24, 0.9 if an else 0.04)
	k.push(p + Vector3(0, 0, 0.010)).ellipsoid(Vector3(r, r, r * 0.65), 10, 5).pop()


static func _taste(k: MeshKit, p: Vector3, c: Color, r: float) -> void:
	_scheibe(k, GUMMI, p + Vector3(0, 0, 0.011), r * 1.31, 0.028, 16)
	_scheibe(k, METALL, p + Vector3(0, 0, 0.025), r * 1.14, 0.012, 16)
	_scheibe(k, c, p + Vector3(0, 0, 0.039), r, 0.025, 16, 0.23)


static func _regler(k: MeshKit, p: Vector3, r: float, winkel: float) -> void:
	_scheibe(k, KANTE, p + Vector3(0, 0, 0.007), r * 1.26, 0.020, 16)
	_scheibe(k, GUMMI, p + Vector3(0, 0, 0.033), r, 0.052, 16)
	k.push(p + Vector3(0, 0, 0.054), Vector3(0, 0, winkel))
	_kasten(k, METALL, Vector3(0, 0, 0.005), Vector3(r * 0.58, r * 1.76, 0.022), 0.005)
	_kasten(k, CREME, Vector3(0, r * 0.55, 0.017), Vector3(r * 0.15, r * 0.5, 0.006), 0.001)
	k.pop()


static func _kippschalter(k: MeshKit, p: Vector3, oben: bool) -> void:
	_scheibe(k, METALL, p + Vector3(0, 0, 0.006), 0.016, 0.016, 8)
	var ende := p + Vector3(0, 0.017 if oben else -0.017, 0.042)
	_rohr(k, GUMMI, PackedVector3Array([p + Vector3(0, 0, 0.010), ende]), 0.007, 6)
	k.mat(CREME, 0.2, 0.5).push(ende).sphere(0.010, 8, 4).pop()


static func _schlitze(k: MeshKit, p: Vector3, breite: float, anzahl: int, abstand: float) -> void:
	for i: int in anzahl:
		var y := (float(i) - float(anzahl - 1) * 0.5) * abstand
		_kasten(k, KANTE, p + Vector3(0, y, 0), Vector3(breite, 0.012, 0.008), 0.002)


static func _griff(k: MeshKit, p: Vector3, breite: float, tiefe: float, r: float, c: Color = METALL) -> void:
	var a := breite * 0.5
	_rohr(k, c, PackedVector3Array([
		p + Vector3(-a, 0, -0.008),
		p + Vector3(-a, 0, tiefe * 0.65),
		p + Vector3(-a + tiefe * 0.3, 0, tiefe),
		p + Vector3(a - tiefe * 0.3, 0, tiefe),
		p + Vector3(a, 0, tiefe * 0.65),
		p + Vector3(a, 0, -0.008)
	]), r, 8)


static func _riss(k: MeshKit, p: Vector3, laenge: float) -> void:
	_rohr(k, SCHWARZ, PackedVector3Array([
		p,
		p + Vector3(laenge * 0.26, -laenge * 0.15, 0),
		p + Vector3(laenge * 0.38, -laenge * 0.09, 0),
		p + Vector3(laenge * 0.62, -laenge * 0.35, 0),
		p + Vector3(laenge * 0.74, -laenge * 0.31, 0),
		p + Vector3(laenge, -laenge * 0.57, 0)
	]), 0.0022, 5)


static func _monitor(k: MeshKit, p: Vector3, w: float, h: float) -> void:
	k.push(p)
	_rund(k, CREME, Vector3.ZERO, w, h, 0.12, 0.034)
	_rund(k, GUMMI, Vector3(0, 0.007, 0.060), w - 0.046, h - 0.044, 0.036, 0.031)
	k.mat(GLAS, 0.15, 0.18, 0.25).push(Vector3(0, 0.007, 0.079))
	k.extrude(MeshKit.round_rect(w - 0.078, h - 0.077, 0.026, 3), 0.018, 0.004)
	k.pop()
	k.mat(PHOSPHOR, 0.0, 0.35, 0.85)
	for i: int in 5:
		var x := float(i - 2) * w * 0.113
		k.box(Vector3(0.0025, h * 0.47, 0.003), 0.0, Vector3(x, 0.007, 0.088))
	for j: int in 3:
		k.box(Vector3(w * 0.65, 0.0025, 0.003), 0.0, Vector3(0, 0.007 + float(j - 1) * h * 0.17, 0.088))
	k.tube(PackedVector3Array([
		Vector3(-w * 0.31, -0.019, 0.090),
		Vector3(-w * 0.19, -0.016, 0.090),
		Vector3(-w * 0.12, 0.021, 0.090),
		Vector3(-w * 0.025, 0.010, 0.090),
		Vector3(w * 0.045, 0.048, 0.090),
		Vector3(w * 0.14, -0.006, 0.090),
		Vector3(w * 0.29, 0.015, 0.090)
	]), 0.0036, 6)
	k.pop()


static func _steuerhorn(k: MeshKit, x: float) -> void:
	var mitte := Vector3(x, 0.785, 0.319)
	_stange(k, KANTE, Vector3(x, 0.690, 0.162), mitte, 0.041, 12)
	_scheibe(k, GUMMI, mitte, 0.067, 0.068, 14)
	_scheibe(k, STAHL, mitte + Vector3(0, 0, 0.035), 0.045, 0.022, 12)
	for s: float in [-1.0, 1.0]:
		var fuss := mitte + Vector3(s * 0.171, -0.042, 0.022)
		_rohr(k, STAHL, PackedVector3Array([
			mitte,
			mitte + Vector3(s * 0.095, -0.047, 0.01),
			fuss,
			fuss + Vector3(s * 0.019, 0.037, 0.007)
		]), 0.021, 8)
		var oben := fuss + Vector3(s * 0.014, 0.153, 0.025)
		_stange(k, GUMMI, fuss + Vector3(0, 0.015, 0), oben, 0.029, 10)
		k.mat(ROT if s > 0 else OCKER, 0.2, 0.4)
		k.push(oben).sphere(0.019, 8, 4).pop()


static func _bruecke(k: MeshKit) -> void:
	# Zwei offene Knieraeume und ein durchgehender Instrumententraeger.
	_kasten(k, STAHL, Vector3(0, 0.625, 0), Vector3(3.2, 0.145, 0.9), 0.026)
	_kasten(k, BLECH, Vector3(0, 0.718, -0.015), Vector3(3.15, 0.065, 0.846), 0.014)
	_kasten(k, KANTE, Vector3(0, 0.635, 0.432), Vector3(3.13, 0.073, 0.036), 0.012)
	_kasten(k, GRUEN, Vector3(0, 0.371, -0.345), Vector3(3.09, 0.56, 0.17), 0.022)
	for x: float in [-1.425, 0.0, 1.425]:
		_kasten(k, KANTE, Vector3(x, 0.045, -0.015), Vector3(0.33, 0.09, 0.79), 0.018)
		_kasten(k, STAHL, Vector3(x, 0.318, -0.034), Vector3(0.282, 0.53, 0.69), 0.025)
		_kasten(k, BLECH, Vector3(x, 0.33, 0.314), Vector3(0.237, 0.426, 0.034), 0.009)
		_schlitze(k, Vector3(x, 0.215, 0.333), 0.171, 4, 0.026)
		_griff(k, Vector3(x, 0.461, 0.330), 0.12, 0.033, 0.009)
	_kasten(k, STAHL, Vector3(0, 0.86, -0.318), Vector3(3.12, 0.292, 0.257), 0.029)
	_kasten(k, CREME, Vector3(0, 1.022, -0.303), Vector3(3.14, 0.056, 0.281), 0.014)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.795
		_monitor(k, Vector3(x, 0.891, -0.163), 0.494, 0.274)
		_steuerhorn(k, x)
		_kasten(k, KANTE, Vector3(s * 1.207, 0.757, 0.074), Vector3(0.288, 0.047, 0.424), 0.013)
		for j: int in 3:
			var xx := s * 1.207 + float(j - 1) * 0.078
			_kasten(k, SCHWARZ, Vector3(xx, 0.781, 0.074), Vector3(0.034, 0.009, 0.298), 0.003)
			var griff := Vector3(xx, 0.909 - j * 0.011, 0.033 + j * 0.061)
			_stange(k, METALL, Vector3(xx, 0.775, 0.111), griff, 0.011, 8)
			_kasten(k, OCKER if j == 2 else GUMMI, griff, Vector3(0.067, 0.047, 0.055), 0.012)
		for j: int in 4:
			_licht(k, Vector3(s * (0.32 + j * 0.047), 0.911, -0.188), LED if j != 2 else AMBER, 0.012, j != 3)
		k.push(Vector3(s * 0.337, 0.754, 0.114), Vector3(-90, 0, 0))
		_kasten(k, GRUEN, Vector3.ZERO, Vector3(0.282, 0.333, 0.034), 0.009)
		for i: int in 4:
			for j: int in 2:
				_kippschalter(k, Vector3((i - 1.5) * 0.059, (j - 0.5) * 0.128, 0.017), (i + j) % 3 != 1)
		k.pop()
	k.mat(KANTE, 0.55, 0.4).push(Vector3(0, 0.781, -0.072)).cyl(0.15, 0.075, 20, 0.009, 0.128).pop()
	k.mat(GLAS, 0.18, 0.17, 0.18).push(Vector3(0, 0.860, -0.072)).sphere(0.121, 20, 10).pop()
	k.mat(MESSING, 0.7, 0.36).push(Vector3(0, 0.865, -0.072)).torus(0.122, 0.009, 24, 6).pop()
	k.mat(CREME, 0.2, 0.45).push(Vector3(0, 0.860, -0.072), Vector3(0, 23, 0))
	k.push_dir(Vector3.ZERO, Vector3.RIGHT).torus(0.121, 0.004, 20, 5).pop()
	k.pop()
	_riss(k, Vector3(-1.50, 0.428, 0.332), 0.105)


static func _sessel(k: MeshKit) -> void:
	# Lager, Faltenbalg und Schlitten der Drehsaeule.
	_kasten(k, KANTE, Vector3(0, 0.025, 0), Vector3(0.68, 0.05, 0.76), 0.018)
	k.mat(STAHL, 0.67, 0.44).lathe(PackedVector2Array([
		Vector2(0, 0.035), Vector2(0.285, 0.035),
		Vector2(0.285, 0.071), Vector2(0.242, 0.092),
		Vector2(0.158, 0.115), Vector2(0.137, 0.161),
		Vector2(0.137, 0.351), Vector2(0.215, 0.38),
		Vector2(0.215, 0.423), Vector2(0, 0.423)
	]), 20)
	for i: int in 5:
		k.mat(GUMMI, 0.03, 0.8).push(Vector3(0, 0.159 + i * 0.038, 0))
		k.torus(0.143, 0.019, 18, 6).pop()
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * 0.29, 0.05, t * 0.325), Vector3.UP, 0.017)
		_kasten(k, METALL, Vector3(s * 0.169, 0.41, -0.012), Vector3(0.075, 0.064, 0.63), 0.01)
	_kasten(k, GRUEN, Vector3(0, 0.465, -0.012), Vector3(0.674, 0.091, 0.73), 0.027)
	_kasten(k, GUMMI, Vector3(0, 0.525, -0.046), Vector3(0.654, 0.092, 0.753), 0.032)
	_kasten(k, LEDER, Vector3(0, 0.584, -0.08), Vector3(0.609, 0.138, 0.79), 0.054)
	for s: float in [-1.0, 1.0]:
		_kasten(k, LEDER, Vector3(s * 0.263, 0.634, -0.059), Vector3(0.107, 0.142, 0.666), 0.041)
		_kasten(k, STAHL, Vector3(s * 0.34, 0.653, 0.109), Vector3(0.064, 0.373, 0.145), 0.018)
		_kasten(k, KANTE, Vector3(s * 0.352, 0.814, -0.037), Vector3(0.114, 0.062, 0.556), 0.018)
		_kasten(k, LEDER, Vector3(s * 0.355, 0.856, -0.036), Vector3(0.14, 0.078, 0.537), 0.028)
		_stange(k, METALL, Vector3(s * 0.291, 0.49, 0.235), Vector3(s * 0.291, 1.238, 0.39), 0.027, 12)
		_stange(k, GUMMI, Vector3(s * 0.325, 0.583, 0.236), Vector3(s * 0.386, 0.583, 0.236), 0.058, 14)
	_kasten(k, STAHL, Vector3(0, 0.963, 0.394), Vector3(0.612, 0.707, 0.162), 0.045)
	k.push(Vector3(0, 0.962, 0.286), Vector3(8, 0, 0))
	_kasten(k, GUMMI, Vector3.ZERO, Vector3(0.631, 0.71, 0.143), 0.052)
	for j: int in 3:
		_kasten(k, LEDER, Vector3(0, -0.214 + j * 0.217, -0.076), Vector3(0.535, 0.208, 0.123), 0.043)
	for s: float in [-1.0, 1.0]:
		_kasten(k, LEDER, Vector3(s * 0.264, 0, -0.089), Vector3(0.103, 0.628, 0.158), 0.042)
	k.push(Vector3(-0.109, 0.018, -0.139), Vector3(0, 0, -9))
	_kasten(k, FLICKEN, Vector3.ZERO, Vector3(0.166, 0.126, 0.015), 0.006)
	for i: int in 7:
		for s: float in [-1.0, 1.0]:
			_kasten(k, CREME, Vector3((i - 3) * 0.021, s * 0.049, -0.008), Vector3(0.012, 0.003, 0.003), 0.0)
	k.pop()
	k.pop()
	_kasten(k, KANTE, Vector3(0, 1.315, 0.339), Vector3(0.288, 0.182, 0.091), 0.017)
	_kasten(k, LEDER, Vector3(0, 1.355, 0.275), Vector3(0.467, 0.19, 0.208), 0.06)
	k.push(Vector3(0.351, 0.892, -0.23), Vector3(-90, 0, 0))
	_kasten(k, GRUEN, Vector3.ZERO, Vector3(0.145, 0.202, 0.075), 0.014)
	_kippschalter(k, Vector3(-0.033, 0.031, 0.037), true)
	_licht(k, Vector3(0.033, 0.031, 0.037), AMBER, 0.012)
	_taste(k, Vector3(0, -0.045, 0.037), ROT, 0.019)
	k.pop()
	_rohr(k, DATEN, PackedVector3Array([
		Vector3(0.356, 0.862, -0.278), Vector3(0.394, 0.815, -0.317),
		Vector3(0.394, 0.687, -0.299), Vector3(0.361, 0.552, -0.151),
		Vector3(0.295, 0.48, -0.081)
	]), 0.012)


static func _becher(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)
	k.mat(ORANGE, 0.45, 0.45).cyl(0.087, 0.031, 16, 0.005)
	k.mat(GUMMI, 0.03, 0.72).push(Vector3(0, 0.036, 0)).torus(0.068, 0.012, 18, 6).pop()
	k.mat(c, 0.15, 0.32).lathe(PackedVector2Array([
		Vector2(0, 0.011), Vector2(0.051, 0.011),
		Vector2(0.057, 0.021), Vector2(0.064, 0.138),
		Vector2(0.066, 0.145), Vector2(0.057, 0.145),
		Vector2(0.055, 0.136), Vector2(0.048, 0.025),
		Vector2(0, 0.025)
	]), 18)
	k.mat(KANTE, 0.2, 0.36).push(Vector3(0, 0.141, 0)).torus(0.061, 0.004, 18, 6).pop()
	_rohr(k, c, PackedVector3Array([
		Vector3(0.058, 0.118, 0), Vector3(0.092, 0.116, 0),
		Vector3(0.104, 0.097, 0), Vector3(0.102, 0.067, 0),
		Vector3(0.083, 0.049, 0), Vector3(0.055, 0.049, 0)
	]), 0.009)
	k.pop()


static func _kartentisch(k: MeshKit) -> void:
	_kasten(k, KANTE, Vector3(0, 0.035, 0), Vector3(1.32, 0.07, 0.82), 0.022)
	for s: float in [-1.0, 1.0]:
		_kasten(k, STAHL, Vector3(s * 0.501, 0.398, 0), Vector3(0.18, 0.694, 0.714), 0.034)
		_kasten(k, BLECH, Vector3(s * 0.501, 0.412, 0), Vector3(0.206, 0.553, 0.617), 0.018)
		for t: float in [-1.0, 1.0]:
			_kasten(k, ORANGE, Vector3(s * 0.501, 0.691, t * 0.303), Vector3(0.253, 0.099, 0.154), 0.014)
			_bolzen(k, Vector3(s * 0.585, 0.07, t * 0.356), Vector3.UP, 0.015)
	_kasten(k, GRUEN, Vector3(0, 0.417, 0), Vector3(1.0, 0.378, 0.222), 0.026)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.42, s * 0.112), Vector3(0, 90 - s * 90, 0))
		_schlitze(k, Vector3.ZERO, 0.514, 6, 0.033)
		k.pop()
	_kasten(k, STAHL, Vector3(0, 0.763, 0), Vector3(1.8, 0.126, 1.2), 0.032)
	_kasten(k, CREME, Vector3(0, 0.818, 0), Vector3(1.768, 0.074, 1.165), 0.018)
	k.push(Vector3(0, 0.842, 0), Vector3(-90, 0, 0))
	k.mat(GUMMI, 0.05, 0.7).frame(MeshKit.round_rect(1.526, 0.954, 0.076, 4), MeshKit.round_rect(1.459, 0.887, 0.051, 4), 0.04)
	k.mat(Color("386f68"), 0.12, 0.17, 0.56).push(Vector3(0, 0, 0.002))
	k.extrude(MeshKit.round_rect(1.472, 0.901, 0.055, 4), 0.035, 0.006).pop()
	k.mat(Color("78b9a2"), 0.08, 0.32, 0.48)
	for i: int in 15:
		k.box(Vector3(0.0022, 0.831, 0.004), 0.0, Vector3((i - 7) * 0.095, 0, 0.020))
	for j: int in 9:
		k.box(Vector3(1.395, 0.0022, 0.004), 0.0, Vector3(0, (j - 4) * 0.095, 0.020))
	for j: int in 3:
		k.push(Vector3(-0.13, 0.028, 0.022), Vector3(0, 0, 19 + j * 11), Vector3(1, 0.56, 1))
		k.mat(PHOSPHOR, 0.03, 0.31, 0.8).push_dir(Vector3.ZERO, Vector3.BACK)
		k.torus(0.162 + j * 0.119, 0.004, 30, 5).pop()
		k.pop()
	var route := PackedVector3Array([
		Vector3(-0.646, -0.246, 0.022), Vector3(-0.53, -0.156, 0.022),
		Vector3(-0.297, -0.12, 0.022), Vector3(-0.062, 0.072, 0.022),
		Vector3(0.215, 0.125, 0.022), Vector3(0.354, 0.248, 0.022),
		Vector3(0.643, 0.272, 0.022)
	])
	k.mat(AMBER, 0.05, 0.3, 0.75).tube(route, 0.005, 6)
	for pt: Vector3 in route:
		_scheibe(k, AMBER, pt, 0.013, 0.008, 10, 0.7)
	k.push(Vector3(0.127, -0.218, 0.034), Vector3(0, 0, -13))
	_kasten(k, MESSING, Vector3.ZERO, Vector3(0.876, 0.063, 0.031), 0.005)
	for i: int in 41:
		var lang := 0.029 if i % 5 == 0 else 0.015
		_kasten(k, KANTE, Vector3((i - 20) * 0.020, 0.029 - lang * 0.5, 0.016), Vector3(0.0025, lang, 0.003), 0.0)
	k.pop()
	k.pop()
	_becher(k, Vector3(-0.763, 0.855, -0.479), CREME)
	k.push(Vector3(0.763, 0.855, 0.479), Vector3(0, 180, 0))
	_becher(k, Vector3.ZERO, GRUEN)
	k.pop()
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * 0.837, 0.855, t * 0.343), Vector3.UP, 0.012)


# Gemeinsames Untergestell der drei Maschinenstaende.
static func _stand(k: MeshKit, w: float, h: float, d: float, c: Color) -> void:
	_kasten(k, KANTE, Vector3(0, 0.045, 0), Vector3(w, 0.09, d), 0.019)
	_kasten(k, STAHL, Vector3(0, 0.415, -0.042), Vector3(w - 0.072, 0.708, d - 0.115), 0.024)
	var front := d * 0.5 - 0.0995
	_kasten(k, c, Vector3(0, 0.414, front), Vector3(w - 0.151, 0.577, 0.042), 0.013)
	_kasten(k, KANTE, Vector3(0, 0.443, front + 0.023), Vector3(0.009, 0.491, 0.009), 0.002)
	for s: float in [-1.0, 1.0]:
		_griff(k, Vector3(s * 0.103, 0.591, front + 0.021), 0.117, 0.036, 0.009)
		_schlitze(k, Vector3(s * w * 0.24, 0.249, front + 0.022), w * 0.292, 5, 0.026)
		var versatz: float = 0.004 if is_equal_approx(w, 1.8) else 0.0
		_kasten(k, STAHL, Vector3(s * (w * 0.5 - 0.05 - versatz), (h + 0.68 - versatz) * 0.5, -d * 0.5 + 0.085 + versatz), Vector3(0.10, h - 0.68 - versatz, 0.17), 0.015)
		for y: float in [0.163, 0.659]:
			_bolzen(k, Vector3(s * (w * 0.5 - 0.111), y, front + 0.021), Vector3.BACK, 0.011)
	_kasten(k, STAHL, Vector3(0, 0.785, 0), Vector3(w, 0.123, d), 0.019)
	_kasten(k, CREME, Vector3(0, 0.851, 0.018), Vector3(w - 0.044, 0.049, d - 0.06), 0.012)
	var kuerzung: float = 0.008 if is_equal_approx(w, 1.8) else 0.0
	_kasten(k, GRUEN, Vector3(0, (h + 0.81 - kuerzung) * 0.5, -d * 0.5 + 0.118), Vector3(w - 0.105, h - 0.81 - kuerzung, 0.218), 0.018)
	_kasten(k, KANTE, Vector3(0, h - 0.023, -d * 0.5 + 0.137), Vector3(w - 0.028, 0.046, 0.274), 0.011)


static func _instrument(k: MeshKit, p: Vector3, r: float, winkel: float) -> void:
	k.push(p)
	_scheibe(k, GUMMI, Vector3(0, 0, 0.014), r, 0.039, 28)
	_scheibe(k, CREME, Vector3(0, 0, 0.036), r * 0.91, 0.019, 28)
	_ring(k, METALL, Vector3(0, 0, 0.045), r * 0.923, r * 0.055, 28)
	for i: int in 25:
		var a := -120.0 + i * 10.0
		var lang := r * (0.165 if i % 4 == 0 else 0.086)
		k.push(Vector3.ZERO, Vector3(0, 0, a))
		_kasten(k, ROT if i < 5 else KANTE, Vector3(0, r * 0.81 - lang * 0.5, 0.046), Vector3(r * 0.032, lang, 0.004), 0.0)
		k.pop()
	k.push(Vector3.ZERO, Vector3(0, 0, winkel))
	k.mat(ROT, 0.3, 0.38).push(Vector3(0, 0, 0.049))
	k.extrude(PackedVector2Array([
		Vector2(-r * 0.047, -r * 0.189),
		Vector2(r * 0.047, -r * 0.189),
		Vector2(r * 0.013, r * 0.746),
		Vector2(-r * 0.013, r * 0.746)
	]), 0.009, 0.001).pop()
	k.pop()
	_scheibe(k, KANTE, Vector3(0, 0, 0.056), r * 0.12, 0.019, 12)
	_schrift(k, "MW", Vector3(0, -r * 0.42, 0.045), r * 0.17, KANTE)
	k.pop()


static func _reaktor(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stand(k, 1.8, 1.4, 0.8, BLECH)
	k.push(Vector3(0, 1.103, -0.115), Vector3(-19, 0, 0))
	_kasten(k, STAHL, Vector3.ZERO, Vector3(1.714, 0.545, 0.155), 0.022)
	_kasten(k, CREME, Vector3(0, 0, 0.079), Vector3(1.643, 0.491, 0.038), 0.012)
	_instrument(k, Vector3(-0.399, 0.003, 0.098), 0.214, -37)
	_kasten(k, GRUEN, Vector3(0.341, 0.157, 0.102), Vector3(0.686, 0.116, 0.032), 0.009)
	_schrift(k, "REAKTOR", Vector3(0.341, 0.157, 0.118), 0.072, CREME)
	for i: int in 2:
		var x := 0.069 + i * 0.166
		_scheibe(k, KANTE, Vector3(x, -0.054, 0.111), 0.059, 0.03, 16)
		_scheibe(k, METALL, Vector3(x, -0.054, 0.131), 0.041, 0.023, 16)
		k.push(Vector3(x, -0.054, 0.143), Vector3(0, 0, 27 if i == 0 else -35))
		_kasten(k, SCHWARZ, Vector3.ZERO, Vector3(0.012, 0.052, 0.008), 0.002)
		_kasten(k, MESSING, Vector3(0, 0, 0.027), Vector3(0.009, 0.024, 0.064), 0.002)
		_kasten(k, GUMMI, Vector3(0, 0, 0.064), Vector3(0.024, 0.071, 0.034), 0.006)
		k.pop()
		_licht(k, Vector3(x, 0.047, 0.098), LED if i == 0 else AMBER, 0.017)
	_kasten(k, OCKER, Vector3(0.554, -0.064, 0.106), Vector3(0.244, 0.237, 0.032), 0.012)
	_taste(k, Vector3(0.554, -0.081, 0.122), ALARM, 0.067)
	for s: float in [-1.0, 1.0]:
		_kasten(k, ORANGE, Vector3(0.554 + s * 0.105, -0.068, 0.16), Vector3(0.032, 0.198, 0.099), 0.007)
	_stange(k, METALL, Vector3(0.429, 0.036, 0.175), Vector3(0.679, 0.036, 0.175), 0.017, 12)
	k.push(Vector3(0.554, 0.036, 0.175), Vector3(-68, 0, 0))
	_kasten(k, ORANGE, Vector3(0, -0.101, 0), Vector3(0.224, 0.212, 0.032), 0.008)
	_kasten(k, GUMMI, Vector3(0, -0.183, 0.016), Vector3(0.131, 0.019, 0.008), 0.002)
	k.pop()
	_riss(k, Vector3(-0.795, 0.158, 0.099), 0.137)
	k.pop()
	k.push(Vector3(-0.323, 0.875, 0.227), Vector3(-90, 0, 0))
	_kasten(k, GRUEN, Vector3.ZERO, Vector3(0.837, 0.188, 0.034), 0.009)
	for i: int in 7:
		_kippschalter(k, Vector3((i - 3) * 0.106, 0, 0.017), i % 3 != 0)
	k.pop()
	k.pop()


static func _ladepult(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stand(k, 1.0, 1.35, 0.6, GRUEN)
	_kasten(k, BLECH, Vector3(0, 1.095, -0.088), Vector3(0.846, 0.416, 0.087), 0.02)
	_kasten(k, KANTE, Vector3(0, 1.215, -0.041), Vector3(0.519, 0.126, 0.031), 0.008)
	_schrift(k, "TOR", Vector3(0, 1.215, -0.0255), 0.086, CREME)
	for s: float in [-1.0, 1.0]:
		_taste(k, Vector3(s * 0.159, 1.029, -0.045), Color("45975d") if s < 0 else ROT, 0.081)
		_licht(k, Vector3(s * 0.337, 1.206, -0.045), LED if s < 0 else ALARM, 0.026, s < 0)
		_kasten(k, KANTE, Vector3(s * 0.317, 0.877, 0.105), Vector3(0.212, 0.045, 0.278), 0.014)
		k.mat(GUMMI, 0.05, 0.78).push(Vector3(s * 0.317, 0.917, 0.114))
		k.cyl(0.078, 0.064, 16, 0.007, 0.044).pop()
		for j: int in 3:
			k.mat(GUMMI, 0.03, 0.72).push(Vector3(s * 0.317, 0.906 + j * 0.018, 0.114))
			k.torus(0.073 - j * 0.010, 0.009, 16, 6).pop()
		var oben := Vector3(s * 0.343, 1.163, 0.132 + s * 0.052)
		_stange(k, METALL, Vector3(s * 0.317, 0.934, 0.114), oben, 0.016, 12)
		_stange(k, GUMMI, oben - Vector3(0, 0.039, 0), oben + Vector3(0, 0.068, 0), 0.039, 14)
		k.mat(OCKER if s > 0 else GRUEN, 0.23, 0.37).push(oben + Vector3(0, 0.069, 0))
		k.cyl(0.033, 0.021, 14, 0.005).pop()
		_kasten(k, ORANGE, Vector3(s * 0.461, 0.801, 0.231), Vector3(0.056, 0.105, 0.116), 0.009)
	k.push(Vector3(0, 0.874, 0.135), Vector3(-90, 0, 0))
	_kasten(k, STAHL, Vector3.ZERO, Vector3(0.302, 0.204, 0.035), 0.008)
	_regler(k, Vector3(-0.072, 0, 0.017), 0.043, 38)
	_kippschalter(k, Vector3(0.069, 0, 0.017), false)
	k.pop()
	_riss(k, Vector3(-0.365, 0.491, 0.222), 0.152)
	k.pop()


static func _luftpult(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_stand(k, 1.2, 1.4, 0.6, BLECH)
	_kasten(k, CREME, Vector3(0, 1.102, -0.083), Vector3(1.082, 0.477, 0.108), 0.021)
	_kasten(k, GRUEN, Vector3(0.326, 1.236, -0.025), Vector3(0.349, 0.122, 0.035), 0.008)
	_schrift(k, "LUFT", Vector3(0.326, 1.236, -0.0075), 0.071, CREME)
	var pegel: Array[float] = [0.218, 0.164, 0.254, 0.094]
	for i: int in 4:
		var x := -0.444 + i * 0.148
		_kasten(k, KANTE, Vector3(x, 1.109, -0.022), Vector3(0.119, 0.392, 0.035), 0.012)
		_stange(k, Color("487b7e"), Vector3(x, 0.961, 0.026), Vector3(x, 1.258, 0.026), 0.035, 14)
		k.mat(Color("79d9cc") if i != 3 else AMBER, 0.05, 0.2, 0.57)
		k.push(Vector3(x, 0.961 + pegel[i] * 0.5, 0.036))
		k.cyl(0.034, pegel[i], 14, 0.003).pop()
		for y: float in [0.949, 1.267]:
			_kasten(k, STAHL, Vector3(x, y, 0.007), Vector3(0.102, 0.044, 0.085), 0.007)
			k.mat(MESSING, 0.7, 0.41).push(Vector3(x, y, 0.026))
			k.cyl(0.047, 0.039, 14, 0.004).pop()
		for j: int in 7:
			_kasten(k, CREME, Vector3(x + 0.043, 0.991 + j * 0.039, 0.002), Vector3(0.026 if j % 3 == 0 else 0.016, 0.004, 0.009), 0.0)
		_rohr(k, BLAU, PackedVector3Array([
			Vector3(x, 0.949, 0.026), Vector3(x, 0.903, 0.026),
			Vector3(x, 0.885, 0.054), Vector3(x, 0.856, 0.064)
		]), 0.014)
	for i: int in 2:
		var x := 0.223 + i * 0.204
		_regler(k, Vector3(x, 1.057, -0.029), 0.068, -43 + i * 73)
		_licht(k, Vector3(x, 0.944, -0.029), LED if i == 0 else AMBER, 0.017)
		for j: int in 7:
			k.push(Vector3(x, 1.057, -0.028), Vector3(0, 0, -90 + j * 30))
			_kasten(k, KANTE, Vector3(0, 0.096, 0), Vector3(0.005, 0.014, 0.005), 0.0)
			k.pop()
	k.push(Vector3(0.092, 0.874, 0.171), Vector3(-90, 0, 0))
	_kasten(k, GRUEN, Vector3.ZERO, Vector3(0.776, 0.161, 0.034), 0.007)
	for i: int in 6:
		_kippschalter(k, Vector3((i - 2.5) * 0.111, 0, 0.017), i != 3)
	k.pop()
	k.pop()


static func _netzpult(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_kasten(k, KANTE, Vector3(0, 0.048, 0), Vector3(2.4, 0.096, 0.8), 0.023)
	_kasten(k, STAHL, Vector3(0, 0.441, -0.083), Vector3(2.31, 0.744, 0.593), 0.027)
	for i: int in 4:
		var x := (i - 1.5) * 0.556
		_kasten(k, BLECH if i != 2 else CREME, Vector3(x, 0.439, 0.219), Vector3(0.54, 0.614, 0.046), 0.012)
		_schlitze(k, Vector3(x, 0.268, 0.243), 0.36, 5, 0.027)
		_griff(k, Vector3(x, 0.637, 0.24), 0.178, 0.046, 0.011)
	_kasten(k, GRUEN, Vector3(0, 0.845, 0), Vector3(2.4, 0.158, 0.8), 0.022)
	_kasten(k, CREME, Vector3(0, 0.924, 0.052), Vector3(2.349, 0.059, 0.676), 0.014)
	_kasten(k, STAHL, Vector3(0, 1.431, -0.258), Vector3(2.4, 1.138, 0.284), 0.032)
	_kasten(k, KANTE, Vector3(0, 1.465, -0.114), Vector3(2.288, 0.976, 0.061), 0.014)
	_kasten(k, Color("263c3a"), Vector3(0, 1.463, -0.079), Vector3(2.211, 0.902, 0.037), 0.009)
	var kontur := PackedVector3Array([
		Vector3(-1.013, 1.319, -0.060), Vector3(-0.934, 1.213, -0.060),
		Vector3(-0.682, 1.171, -0.060), Vector3(0.71, 1.171, -0.060),
		Vector3(0.963, 1.303, -0.060), Vector3(1.047, 1.433, -0.060),
		Vector3(0.943, 1.619, -0.060), Vector3(0.745, 1.752, -0.060),
		Vector3(-0.724, 1.752, -0.060), Vector3(-0.973, 1.629, -0.060),
		Vector3(-1.013, 1.319, -0.060)
	])
	_rohr(k, BLECH, kontur, 0.008, 6)
	var farben: Array[Color] = [GELB, ROT, BLAU]
	for j: int in 3:
		var y := 1.327 + j * 0.134
		var c := farben[j]
		var pfad := PackedVector3Array()
		for i: int in 7:
			var x := -0.876 + i * 0.292
			var yy := y + (0.044 if (i + j) % 3 == 0 else 0.0)
			if i > 0:
				pfad.push_back(Vector3(x - 0.084, pfad[pfad.size() - 1].y, -0.055))
				pfad.push_back(Vector3(x - 0.084, yy, -0.055))
			pfad.push_back(Vector3(x, yy, -0.055))
			if i % 2 == j % 2 or i == 6:
				_licht(k, Vector3(x, yy, -0.053), c, 0.021, not (i == 4 and j == 0))
				var dy := 0.078 if j == 2 else -0.068
				_rohr(k, c, PackedVector3Array([
					Vector3(x, yy, -0.058),
					Vector3(x, yy + dy, -0.058),
					Vector3(x + 0.065, yy + dy, -0.058)
				]), 0.007, 6)
				_kasten(k, c, Vector3(x + 0.067, yy + dy, -0.057), Vector3(0.034, 0.026, 0.013), 0.003)
		_rohr(k, c, pfad, 0.011, 8)
		_kasten(k, c, Vector3(-0.927 + j * 0.279, 1.842, -0.058), Vector3(0.222, 0.039, 0.016), 0.004)
	_schrift(k, "NETZ", Vector3(0.844, 1.833, -0.0605), 0.063, CREME)
	for s: float in [-1.0, 1.0]:
		for y: float in [1.046, 1.883]:
			_bolzen(k, Vector3(s * 1.125, y, -0.084), Vector3.BACK, 0.015)
		k.push(Vector3(s * 0.704, 0.954, 0.167), Vector3(-90, 0, 0))
		_kasten(k, STAHL, Vector3.ZERO, Vector3(0.779, 0.341, 0.038), 0.012)
		for i: int in 6:
			_kippschalter(k, Vector3((i - 2.5) * 0.112, -0.048, 0.019), i % 3 != 0)
			_licht(k, Vector3((i - 2.5) * 0.112, 0.069, 0.019), LED if i < 4 else AMBER, 0.012, i != 2)
		k.pop()
	k.push(Vector3(0, 0.954, 0.163), Vector3(-90, 0, 0))
	_regler(k, Vector3(-0.119, 0, 0), 0.073, 31)
	_regler(k, Vector3(0.119, 0, 0), 0.073, -19)
	k.pop()
	k.pop()


static func _spule(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.push(p, Vector3(0, 0, winkel))
	_scheibe(k, KANTE, Vector3(0, 0, 0.013), 0.151, 0.036, 24)
	_scheibe(k, Color("594332"), Vector3(0, 0, 0.037), 0.131, 0.035, 24)
	k.mat(METALL, 0.76, 0.37).push(Vector3(0, 0, 0.057))
	k.frame(MeshKit.ngon(0.153, 24), MeshKit.ngon(0.127, 24), 0.032).pop()
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 120))
		_kasten(k, METALL, Vector3(0, 0.079, 0.058), Vector3(0.047, 0.127, 0.032), 0.006)
		k.pop()
	_scheibe(k, GRUEN, Vector3(0, 0, 0.066), 0.052, 0.038, 16)
	_scheibe(k, METALL, Vector3(0, 0, 0.087), 0.023, 0.018, 8)
	k.pop()


static func _rechner(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_kasten(k, KANTE, Vector3(0, 0.055, -0.116), Vector3(0.9, 0.11, 0.568), 0.018)
	_kasten(k, STAHL, Vector3(0, 1.165, -0.139), Vector3(0.883, 2.195, 0.522), 0.023)
	_kasten(k, CREME, Vector3(0, 2.255, -0.11), Vector3(0.9, 0.09, 0.58), 0.016)
	for s: float in [-1.0, 1.0]:
		_kasten(k, KANTE, Vector3(s * 0.409, 1.165, 0.118), Vector3(0.073, 2.137, 0.118), 0.011)
		for j: int in 8:
			_bolzen(k, Vector3(s * 0.409, 0.217 + j * 0.276, 0.177), Vector3.BACK, 0.011)
	_kasten(k, GUMMI, Vector3(0, 1.167, 0.123), Vector3(0.754, 2.078, 0.047), 0.007)
	for i: int in 6:
		var y := 0.245 + i * 0.222
		var auszug := 0.201 if i == 3 else 0.0
		if i == 3:
			_kasten(k, STAHL, Vector3(0, y - 0.026, 0.23), Vector3(0.694, 0.136, 0.258), 0.011)
			for s: float in [-1.0, 1.0]:
				_kasten(k, METALL, Vector3(s * 0.34, y, 0.236), Vector3(0.033, 0.145, 0.244), 0.006)
			for j: int in 6:
				_kasten(k, GRUEN, Vector3((j - 2.5) * 0.099, y + 0.049, 0.237), Vector3(0.079, 0.038, 0.172), 0.004)
				_kasten(k, SCHWARZ, Vector3((j - 2.5) * 0.099, y + 0.074, 0.241), Vector3(0.041, 0.019, 0.086), 0.003)
		var z := 0.16 + auszug
		_kasten(k, BLECH if i % 3 != 1 else CREME, Vector3(0, y, z), Vector3(0.726, 0.207, 0.055), 0.009)
		_kasten(k, KANTE, Vector3(-0.113, y + 0.019, z + 0.028), Vector3(0.413, 0.097, 0.014), 0.004)
		for j: int in 7:
			var an := (i * 3 + j) % 5 != 0
			k.mat(LED if j < 5 else AMBER, 0.08, 0.27, 0.85 if an else 0.03)
			k.box(Vector3(0.027, 0.022, 0.011), 0.002, Vector3(-0.277 + j * 0.054, y + 0.022, z + 0.037))
		if i != 3:
			_griff(k, Vector3(0.237, y, z + 0.027), 0.146, 0.046, 0.011)
		else:
			_kasten(k, GUMMI, Vector3(0.237, y, 0.392), Vector3(0.158, 0.045, 0.016), 0.005)
	_kasten(k, GRUEN, Vector3(0, 1.768, 0.155), Vector3(0.732, 0.524, 0.066), 0.013)
	_spule(k, Vector3(-0.18, 1.818, 0.188), 17)
	_spule(k, Vector3(0.18, 1.818, 0.188), -26)
	_rohr(k, Color("624839"), PackedVector3Array([
		Vector3(-0.296, 1.765, 0.226), Vector3(-0.256, 1.619, 0.226),
		Vector3(-0.192, 1.572, 0.226), Vector3(0.176, 1.572, 0.226),
		Vector3(0.25, 1.62, 0.226), Vector3(0.294, 1.765, 0.226)
	]), 0.007, 6)
	for x: float in [-0.245, 0.245]:
		_scheibe(k, METALL, Vector3(x, 1.616, 0.211), 0.032, 0.055, 12)
	_kasten(k, KANTE, Vector3(0, 1.571, 0.206), Vector3(0.169, 0.068, 0.052), 0.007)
	_kasten(k, CREME, Vector3(0, 2.117, 0.155), Vector3(0.732, 0.148, 0.065), 0.011)
	_schrift(k, "R-08", Vector3(-0.208, 2.118, 0.1875), 0.058, KANTE)
	_schlitze(k, Vector3(0.136, 2.118, 0.189), 0.335, 4, 0.023)
	k.pop()


static func _rechteck(w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(w * 0.5, h * 0.5),
		Vector2(-w * 0.5, h * 0.5),
		Vector2(-w * 0.5, -h * 0.5),
		Vector2(w * 0.5, -h * 0.5)
	])


static func _rahmen(k: MeshKit, c: Color, w: float, h: float, iw: float, ih: float, z: float, tiefe: float) -> void:
	k.mat(c, 0.45, 0.5).push(Vector3(0, 0, z))
	k.frame(_rechteck(w, h), _rechteck(iw, ih), tiefe)
	k.pop()


static func _schott(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	# Lichte Weite bleibt auch an Dichtung und Blattkanten erhalten.
	_rahmen(k, STAHL, 2.0, 2.4, 1.746, 2.134, 0, 0.326)
	_rahmen(k, KANTE, 1.936, 2.336, 1.671, 2.071, 0, 0.35)
	_rahmen(k, GUMMI, 1.704, 2.104, 1.6, 2.0, 0, 0.174)
	_rahmen(k, METALL, 1.747, 2.147, 1.642, 2.042, -0.123, 0.086)
	_rahmen(k, METALL, 1.747, 2.147, 1.642, 2.042, 0.123, 0.086)
	for s: float in [-1.0, 1.0]:
		_kasten(k, BLECH, Vector3(s * 0.874, 0, 0), Vector3(0.142, 2.018, 0.106), 0.012)
		_kasten(k, GRUEN, Vector3(s * 0.824, 0, 0.054), Vector3(0.042, 1.987, 0.037), 0.006)
		for t: float in [-1.0, 1.0]:
			_kasten(k, BLECH, Vector3(s * 0.93, 0, t * 0.171), Vector3(0.116, 2.087, 0.058), 0.011)
			_kasten(k, CREME, Vector3(0, s * 1.128, t * 0.17), Vector3(1.774, 0.124, 0.054), 0.012)
			for j: int in 5:
				_bolzen(k, Vector3(s * 0.929, (j - 2) * 0.462, t * 0.198), Vector3(0, 0, t), 0.009)
		for y: float in [-0.838, -0.454, 0.454, 0.838]:
			_kasten(k, ORANGE, Vector3(s * 0.847, y, 0.163), Vector3(0.046, 0.147, 0.038), 0.005)
		for j: int in 3:
			_kasten(k, KANTE, Vector3(s * 0.934, 0.667 + j * 0.083, 0.191), Vector3(0.068, 0.017, 0.017), 0.003)
	_kasten(k, KANTE, Vector3(0, 1.108, 0.178), Vector3(0.484, 0.125, 0.039), 0.009)
	for i: int in 3:
		# Flache, eingelassene Signalglaeser.
		_scheibe(k, LED if i == 1 else Color("78443b"), Vector3((i - 1) * 0.118, 1.108, 0.192), 0.032, 0.016, 16, 0.88 if i == 1 else 0.04)
	_kasten(k, KANTE, Vector3(0.908, -0.106, 0.176), Vector3(0.139, 0.362, 0.046), 0.013)
	_scheibe(k, ORANGE, Vector3(0.905, -0.016, 0.184), 0.052, 0.032, 16)
	k.push(Vector3(0.905, -0.016, 0.183), Vector3(0, 0, -9))
	_kasten(k, ORANGE, Vector3(0, -0.103, 0), Vector3(0.039, 0.225, 0.034), 0.009)
	_kasten(k, GUMMI, Vector3(0, -0.19, 0), Vector3(0.055, 0.073, 0.034), 0.007)
	k.pop()
	k.pop()


static func _luke(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_rahmen(k, STAHL, 1.3, 1.3, 1.104, 1.104, 0, 0.324)
	_rahmen(k, KANTE, 1.256, 1.256, 1.061, 1.061, 0, 0.358)
	_rahmen(k, GUMMI, 1.089, 1.089, 1.0, 1.0, 0, 0.246)
	for s: float in [-1.0, 1.0]:
		_rahmen(k, ORANGE, 1.113, 1.113, 1.021, 1.021, s * 0.145, 0.067)
		_rahmen(k, BLECH, 1.282, 1.282, 1.109, 1.109, s * 0.174, 0.052)
		for t: float in [-1.0, 1.0]:
			_kasten(k, STAHL, Vector3(s * 0.589, t * 0.589, 0.17), Vector3(0.119, 0.119, 0.058), 0.014)
			_kasten(k, STAHL, Vector3(s * 0.589, t * 0.589, -0.17), Vector3(0.119, 0.119, 0.058), 0.014)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90))
		for s: float in [-1.0, 1.0]:
			var x := s * 0.398
			_scheibe(k, KANTE, Vector3(x, 0.592, 0.185), 0.043, 0.03, 16)
			_scheibe(k, METALL, Vector3(x, 0.592, 0.187), 0.030, 0.026, 6)
			_scheibe(k, GUMMI, Vector3(x, 0.592, 0.196), 0.012, 0.008, 6)
		for j: int in 3:
			_kasten(k, KANTE, Vector3((j - 1) * 0.066, 0.588, -0.194), Vector3(0.036, 0.011, 0.012), 0.002)
		k.pop()
	# Eingelassene Beschriftungsleiste auf der oberen Traverse.
	_kasten(k, KANTE, Vector3(0, 0.59, 0.178), Vector3(0.596, 0.096, 0.04), 0.008)
	_schrift(k, "WARTUNG", Vector3(0, 0.59, 0.198), 0.059, CREME)
	for s: float in [-1.0, 1.0]:
		_kasten(k, GRUEN, Vector3(s * 0.59, 0, 0.167), Vector3(0.102, 0.316, 0.062), 0.012)
		for j: int in 4:
			_kasten(k, KANTE, Vector3(s * 0.59, (j - 1.5) * 0.053, 0.195), Vector3(0.069, 0.018, 0.009), 0.002)
	k.pop()


static func _anzeige(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_rund(k, STAHL, Vector3(0, 0, -0.017), 1.2, 0.8, 0.086, 0.056)
	_rund(k, KANTE, Vector3(0, 0, 0.019), 1.145, 0.752, 0.046, 0.042)
	_rund(k, GUMMI, Vector3(-0.02, 0.026, 0.031), 1.044, 0.619, 0.041, 0.038)
	k.mat(GLAS, 0.12, 0.17, 0.32).push(Vector3(-0.02, 0.026, 0.039))
	k.extrude(MeshKit.round_rect(0.989, 0.566, 0.035, 4), 0.032, 0.005).pop()
	_schrift(k, "STATUS", Vector3(-0.288, 0.226, 0.055), 0.055, PHOSPHOR, 0.92)
	_schrift(k, "08", Vector3(0.345, 0.226, 0.055), 0.055, PHOSPHOR, 0.92)
	k.mat(PHOSPHOR, 0.05, 0.3, 0.82)
	k.box(Vector3(0.867, 0.005, 0.004), 0.0, Vector3(-0.021, 0.164, 0.055))
	for i: int in 5:
		var y := 0.107 - i * 0.069
		var n := 12 - (i * 3) % 8
		k.box(Vector3(0.073, 0.016, 0.005), 0.0, Vector3(-0.414, y, 0.055))
		for j: int in 14:
			k.mat(PHOSPHOR if j < n else Color("2d624a"), 0.03, 0.26, 0.85 if j < n else 0.19)
			k.box(Vector3(0.034, 0.034, 0.005), 0.0, Vector3(-0.312 + j * 0.045, y, 0.055))
		k.mat(PHOSPHOR, 0.02, 0.3, 0.81)
		k.box(Vector3(0.062, 0.007, 0.005), 0.0, Vector3(0.37, y, 0.055))
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * 0.553, t * 0.344, 0.041), Vector3.BACK, 0.012)
	for i: int in 4:
		_scheibe(k, GUMMI, Vector3(0.193 + i * 0.077, -0.332, 0.045), 0.025, 0.03, 12)
	_schlitze(k, Vector3(-0.298, -0.33, 0.043), 0.284, 3, 0.018)
	_riss(k, Vector3(0.26, 0.155, 0.056), 0.163)
	k.pop()


static func _deckenlampe(k: MeshKit) -> void:
	# Montageebene y = 0.08, Unterkante der Gitterstaebe y = -0.08.
	_kasten(k, STAHL, Vector3(0, 0.056, 0), Vector3(1.4, 0.048, 0.36), 0.012)
	_kasten(k, CREME, Vector3(0, 0.033, 0), Vector3(1.334, 0.036, 0.327), 0.009)
	for s: float in [-1.0, 1.0]:
		_kasten(k, KANTE, Vector3(0, 0.009, s * 0.159), Vector3(1.37, 0.079, 0.038), 0.008)
		_kasten(k, BLECH, Vector3(s * 0.649, -0.003, 0), Vector3(0.077, 0.119, 0.338), 0.013)
		for t: float in [-1.0, 1.0]:
			_stange(k, GUMMI, Vector3(s * 0.564, -0.018, t * 0.068), Vector3(s * 0.637, -0.018, t * 0.068), 0.039, 14)
			_stange(k, METALL, Vector3(s * 0.552, -0.018, t * 0.068), Vector3(s * 0.578, -0.018, t * 0.068), 0.033, 14)
			_bolzen(k, Vector3(s * 0.649, -0.061, t * 0.125), Vector3.DOWN, 0.011)
		k.mat(Color("e5f6df") if s > 0 else Color("d5e9db"), 0.02, 0.19, 1.0 if s > 0 else 0.81)
		k.push_dir(Vector3(0, -0.018, s * 0.068), Vector3.RIGHT)
		k.cyl(0.029, 1.129, 16, 0.004).pop()
	for i: int in 11:
		var x := (i - 5) * 0.116
		var verschiebung := 0.016 if i == 8 else 0.0
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(x, 0.012, -0.155),
			Vector3(x, -0.046, -0.155),
			Vector3(x, -0.072, -0.127),
			Vector3(x + verschiebung, -0.072, 0.013),
			Vector3(x, -0.072, 0.127),
			Vector3(x, -0.046, 0.155),
			Vector3(x, 0.012, 0.155)
		]), 0.008, 8)
	for z: float in [-0.117, 0.0, 0.117]:
		_rohr(k, METALL, PackedVector3Array([
			Vector3(-0.657, -0.047, z),
			Vector3(-0.612, -0.065, z),
			Vector3(0.612, -0.065, z),
			Vector3(0.657, -0.047, z)
		]), 0.006, 8)


static func _notlampe(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	_rund(k, STAHL, Vector3(0, 0, -0.074), 0.3, 0.2, 0.052, 0.026)
	_rund(k, GUMMI, Vector3(0, 0, -0.046), 0.265, 0.17, 0.036, 0.026)
	_rund(k, GRUEN, Vector3(0, 0, -0.027), 0.248, 0.153, 0.035, 0.021)
	# Gerippte rote Pressglaslinse zwischen den beiden Fassungen.
	k.mat(Color("e12d24"), 0.08, 0.18, 0.91)
	k.push_dir(Vector3(0, 0, 0.023), Vector3.RIGHT)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.105), Vector2(0.037, -0.105),
		Vector2(0.05, -0.091), Vector2(0.055, -0.075),
		Vector2(0.055, 0.075), Vector2(0.05, 0.091),
		Vector2(0.037, 0.105), Vector2(0, 0.105)
	]), 20)
	k.pop()
	for i: int in 7:
		k.mat(Color("ff4937"), 0.04, 0.23, 0.96)
		k.push_dir(Vector3((i - 3) * 0.022, 0, 0.023), Vector3.RIGHT)
		k.torus(0.054, 0.003, 16, 5).pop()
	for s: float in [-1.0, 1.0]:
		_stange(k, KANTE, Vector3(s * 0.094, 0, 0.022), Vector3(s * 0.121, 0, 0.022), 0.058, 16)
		_kasten(k, STAHL, Vector3(s * 0.116, 0, 0), Vector3(0.035, 0.133, 0.068), 0.009)
		for t: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * 0.128, t * 0.076, -0.048), Vector3.BACK, 0.009)
			_kasten(k, ORANGE, Vector3(s * 0.111, t * 0.067, -0.009), Vector3(0.036, 0.031, 0.043), 0.005)
	for i: int in 5:
		var x := (i - 2) * 0.053
		_rohr(k, METALL, PackedVector3Array([
			Vector3(x, -0.07, -0.031),
			Vector3(x, -0.077, 0.033),
			Vector3(x, -0.061, 0.074),
			Vector3(x, -0.036, 0.093),
			Vector3(x, 0.036, 0.093),
			Vector3(x, 0.061, 0.074),
			Vector3(x, 0.077, 0.033),
			Vector3(x, 0.07, -0.031)
		]), 0.007, 8)
	for s: float in [-1.0, 1.0]:
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(-0.126, s * 0.033, 0.013),
			Vector3(-0.122, s * 0.033, 0.071),
			Vector3(-0.107, s * 0.033, 0.087),
			Vector3(0.107, s * 0.033, 0.087),
			Vector3(0.122, s * 0.033, 0.071),
			Vector3(0.126, s * 0.033, 0.013)
		]), 0.006, 8)
	k.pop()

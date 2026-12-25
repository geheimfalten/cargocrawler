extends RefCounted

const CREME := Color("d8d2c2")
const GRAU := Color("a3a39a")
const STAHL := Color("5d7480")
const ROST := Color("7a5038")
const ORANGE := Color("ea7a26")
const OCKER := Color("b89554")
const GUMMI := Color("292e30")
const STAUB := Color("958776")
const EISEN := Color("43535a")
const ALU := Color("b7bcb5")
const GLAS := Color("385762")
const ERZ := Color("77695a")
const EIS := Color("91cddd")
const WARM := Color("ffdb91")
const CYAN := Color("61e5d7")
const U := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return [
		"mt_landeplatz", "mt_bohrturm", "mt_foerderband", "mt_silo",
		"mt_brecher", "mt_solarfeld", "mt_funkmast", "mt_kriecher",
		"mt_reaktor", "mt_tank", "mt_leuchte", "mt_eisbohrer",
		"mt_bruecke", "mt_kunstsonne", "mt_strebe", "mt_haengehaus"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ZERO
	match id:
		"mt_landeplatz":
			mass = Vector3(12, 1.2, 12)
			_landeplatz(k)
		"mt_bohrturm":
			mass = Vector3(5, 11, 5)
			_bohrturm(k)
		"mt_foerderband":
			mass = Vector3(1.6, 3.6, 9)
			_foerderband(k)
		"mt_silo":
			mass = Vector3(3.6, 7, 3.6)
			_silo(k)
		"mt_brecher":
			mass = Vector3(4, 3.6, 4.4)
			_brecher(k)
		"mt_solarfeld":
			mass = Vector3(7, 2.6, 4)
			_solarfeld(k)
		"mt_funkmast":
			mass = Vector3(3, 9, 3)
			_funkmast(k)
		"mt_kriecher":
			mass = Vector3(3.2, 2.8, 5.2)
			_kriecher(k)
		"mt_reaktor":
			mass = Vector3(3.4, 3, 3.4)
			_reaktor(k)
		"mt_tank":
			mass = Vector3(2.4, 2.8, 5)
			_tank(k)
		"mt_leuchte":
			mass = Vector3(0.7, 3.4, 0.7)
			_leuchte(k)
		"mt_eisbohrer":
			mass = Vector3(4.4, 8, 4.4)
			_eisbohrer(k)
		"mt_bruecke":
			mass = Vector3(2, 1.8, 12)
			_bruecke(k)
		"mt_kunstsonne":
			mass = Vector3(4.4, 4.4, 4.4)
			_kunstsonne(k)
		"mt_strebe":
			mass = Vector3(0.9, 0.9, 14)
			_strebe(k)
		"mt_haengehaus":
			mass = Vector3(4.6, 5, 4.6)
			_haengehaus(k)
	if mass != Vector3.ZERO:
		var bounds := k.aabb()
		var scale_v := mass / bounds.size
		var xf := Transform3D(Basis.from_scale(scale_v), -bounds.get_center() * scale_v)
		var fertig := MeshKit.new()
		fertig.add_kit(k, xf)
		k = fertig
	return k.recenter()


# Gemeinsame Bauteile. Die lokalen Bauhöhen beginnen an der Sockelunterkante.

static func _b(k: MeshKit, p: Vector3, size: Vector3, c: Color, bevel: float = 0.014) -> void:
	k.mat(c, 0.42, 0.68).box(size, bevel, p)


static func _c(k: MeshKit, p: Vector3, r: float, h: float, c: Color, n: int = 16, bevel: float = 0.008) -> void:
	k.mat(c, 0.55, 0.58).push(p).cyl(r, h, n, bevel).pop()


static func _achse(k: MeshKit, p: Vector3, d: Vector3, r: float, h: float, c: Color, n: int = 16) -> void:
	k.mat(c, 0.58, 0.56).push_dir(p, d).cyl(r, h, n, 0.008).pop()


static func _stab(k: MeshKit, a: Vector3, b: Vector3, r: float, c: Color, n: int = 8) -> void:
	k.mat(c, 0.53, 0.63).tube(PackedVector3Array([a, b]), r, n)


static func _holm(k: MeshKit, a: Vector3, b: Vector3, width: float, depth: float, c: Color) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	_b(k, Vector3.ZERO, Vector3(width, a.distance_to(b) + 0.025, depth), c, 0.009)
	k.pop()


static func _kabel(k: MeshKit, punkte: PackedVector3Array, r: float, c: Color = GUMMI) -> void:
	k.mat(c, 0.08, 0.81).tube(MeshKit.smooth_points(punkte, 3), r, 8)


static func _ring(k: MeshKit, p: Vector3, d: Vector3, r: float, draht: float, c: Color, n: int = 24) -> void:
	k.mat(c, 0.55, 0.55).push_dir(p, d).torus(r, draht, n, 6).pop()


static func _licht(k: MeshKit, p: Vector3, d: Vector3, r: float, h: float, c: Color, emission: float) -> void:
	k.mat(c, 0.12, 0.28, emission).push_dir(p, d).cyl(r, h, 12, 0.012).pop()


static func _fuss(k: MeshKit, p: Vector3, w: float, t: float) -> void:
	_b(k, p + U * 0.13, Vector3(w, 0.26, t), STAUB, 0.035)
	_b(k, p + U * 0.31, Vector3(w * 0.84, 0.15, t * 0.84), ROST, 0.018)
	_b(k, p + U * 0.405, Vector3(w * 0.69, 0.09, t * 0.69), STAHL, 0.012)


static func _flansch(k: MeshKit, p: Vector3, d: Vector3, r: float, c: Color, anzahl: int = 6) -> void:
	k.push_dir(p, d)
	_c(k, Vector3.ZERO, r, 0.105, c, 20)
	_c(k, U * 0.06, r * 0.62, 0.075, EISEN, 16)
	for i: int in range(anzahl):
		var a := TAU * i / anzahl
		var q := Vector3(cos(a), 0, sin(a)) * r * 0.79
		_c(k, q + U * 0.073, 0.033, 0.065, ALU, 6, 0.003)
	k.pop()


static func _leiter(k: MeshKit, p: Vector3, h: float, w: float) -> void:
	for s: float in [-1.0, 1.0]:
		var a := p + X * s * w * 0.5
		_stab(k, a, a + U * h, 0.043, STAHL)
		for f: float in [0.08, 0.5, 0.92]:
			var q := a + U * h * f
			_stab(k, q, q - Z * 0.23, 0.038, ROST)
	var count := maxi(2, int(h / 0.29))
	for i: int in range(count):
		var q := p + U * (0.13 + (h - 0.26) * i / (count - 1))
		_stab(k, q - X * w * 0.5, q + X * w * 0.5, 0.035, ALU)


static func _stein(k: MeshKit, p: Vector3, size: Vector3, seed_i: int) -> void:
	var farbe := ERZ
	if seed_i % 3 == 1:
		farbe = Color("8c8070")
	elif seed_i % 3 == 2:
		farbe = Color("625e55")
	k.mat(farbe, 0.09, 0.93)
	k.push(p, Vector3(0, seed_i * 47, 0), size)
	k.extrude(PackedVector2Array([
		Vector2(-0.49, -0.31), Vector2(-0.31, -0.5),
		Vector2(0.32, -0.45), Vector2(0.5, -0.09),
		Vector2(0.28, 0.36), Vector2(-0.11, 0.5),
		Vector2(-0.44, 0.21)
	]), 0.84, 0.09)
	k.pop()


static func _kasten(k: MeshKit, p: Vector3, w: float, h: float, t: float) -> void:
	_b(k, p, Vector3(w, h, t), STAHL, 0.03)
	var front := p + Z * (t * 0.5)
	_b(k, front, Vector3(w * 0.91, h * 0.89, 0.08), CREME)
	for i: int in range(4):
		_b(k, front + Vector3(-w * 0.1, h * (0.22 - i * 0.115), 0.045),
			Vector3(w * 0.47, 0.053, 0.06), EISEN, 0.007)
	_b(k, front + Vector3(w * 0.32, 0, 0.06), Vector3(0.075, h * 0.32, 0.09), OCKER)


static func _mast(k: MeshKit, y0: float, y1: float, unten: float, oben: float, felder: int, r: float) -> void:
	for i: int in range(felder + 1):
		var f := float(i) / felder
		var y := lerpf(y0, y1, f)
		var w := lerpf(unten, oben, f)
		for j: int in range(4):
			k.push(Vector3.ZERO, Vector3(0, j * 90, 0))
			_stab(k, Vector3(-w, y, w), Vector3(w, y, w), r * 0.78, STAHL)
			if i < felder:
				var f2 := float(i + 1) / felder
				var y2 := lerpf(y0, y1, f2)
				var w2 := lerpf(unten, oben, f2)
				var s := 1.0 if (i + j) % 2 == 0 else -1.0
				_stab(k, Vector3(w, y, w), Vector3(w2, y2, w2), r, STAHL)
				_stab(k, Vector3(s * w, y, w), Vector3(-s * w2, y2, w2),
					maxf(0.034, r * 0.58), GRAU if i % 3 != 1 else ROST)
			k.pop()


# Achteckiger Landeplatz mit durchbrochenem Randrost und eingelassener Rampe.

static func _landeplatz(k: MeshKit) -> void:
	var r := 6.0 / cos(PI / 8.0)
	k.push(Vector3(0, 0.69, 0), Vector3(90, 0, 0))
	k.mat(STAHL, 0.62, 0.72).extrude(MeshKit.ngon(r, 8, 22.5), 0.24, 0.035)
	k.pop()
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, i * 45, 0))
		_fuss(k, Vector3(0, 0, 4.79), 1.16, 0.94)
		_b(k, Vector3(0, 0.51, 4.79), Vector3(0.74, 0.34, 0.57), STAHL)
		_b(k, Vector3(0, 0.57, 3.0), Vector3(0.24, 0.21, 5.57), EISEN)
		_b(k, Vector3(0, 0.83, 5.85), Vector3(4.78, 0.17, 0.27), ROST)
		_b(k, Vector3(0, 0.842, 5.08), Vector3(4.12, 0.13, 0.14), STAHL)
		for j: int in range(19):
			var x := (j - 9) * 0.222
			_b(k, Vector3(x, 0.844, 5.46), Vector3(0.083, 0.12, 0.72), GRAU, 0.0)
		for s: float in [-1.0, 1.0]:
			var p := Vector3(s * 1.88, 0.95, 5.78)
			_c(k, p, 0.145, 0.15, EISEN, 12)
			_licht(k, p + U * 0.135, U, 0.104, 0.23, WARM, 0.72)
		if i != 4:
			_b(k, Vector3(0, 0.935, 5.82), Vector3(1.08, 0.075, 0.21), OCKER)
		k.pop()
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, i * 45, 0))
		k.push(Vector3(0, 0.841, 0), Vector3(90, 0, 0))
		k.mat(GRAU if i % 3 else Color("93958e"), 0.39, 0.83)
		k.extrude(PackedVector2Array([
			Vector2(-0.85, 2.1), Vector2(0.85, 2.1),
			Vector2(2.04, 5.0), Vector2(-2.04, 5.0)
		]), 0.092, 0.012)
		k.pop()
		k.pop()
	_c(k, Vector3(0, 0.85, 0), 2.29, 0.105, Color("69685f"), 32)
	_c(k, Vector3(0, 0.874, 0), 1.73, 0.077, Color("55544e"), 28)
	_c(k, Vector3(0, 0.887, 0), 1.06, 0.072, Color("444641"), 24)
	for i: int in range(36):
		var a := TAU * i / 36
		if i != 5 and i != 19 and i != 27 and i != 28:
			k.push(Vector3.ZERO, Vector3(0, rad_to_deg(a), 0))
			_b(k, Vector3(0, 0.883, 3.64), Vector3(0.616, 0.056, 0.154),
				Color("c1bba6") if i % 4 else Color("aca995"), 0.006)
			k.pop()
	for i: int in range(11):
		k.push(Vector3.ZERO, Vector3(0, i * 32.7, 0))
		var l := 0.44 + 0.12 * (i % 5)
		_b(k, Vector3(0, 0.89, 1.76 + l * 0.27),
			Vector3(0.13 + 0.038 * (i % 3), 0.066, l), Color("626059"), 0.017)
		k.pop()
	k.push(Vector3(0, 0.65, -4.67), Vector3(-12.2, 0, 0))
	_b(k, Vector3.ZERO, Vector3(2.33, 0.18, 2.63), STAHL, 0.028)
	for i: int in range(12):
		_b(k, Vector3(0, 0.098, -1.19 + i * 0.217), Vector3(2.13, 0.065, 0.09), ALU, 0.008)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.11, 0.13, 0), Vector3(0.12, 0.17, 2.62), ORANGE)
	k.pop()


# Bohranlage mit offenem Spülbecken, Arbeitsbühne und Hubantrieb.

static func _bohrturm(k: MeshKit) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var p := Vector3(x * 1.97, 0, z * 1.97)
			_fuss(k, p, 1.06, 1.06)
			_stab(k, p + U * 0.41, Vector3(x * 1.42, 2.04, z * 1.42), 0.135, STAHL)
		_b(k, Vector3(x * 1.96, 0.47, 0), Vector3(0.21, 0.22, 4.07), EISEN)
		_b(k, Vector3(0, 0.46, x * 1.96), Vector3(4.06, 0.2, 0.23), STAHL)
	_mast(k, 2.0, 9.77, 1.43, 0.53, 6, 0.105)
	_b(k, Vector3(0, 0.45, 0.17), Vector3(3.65, 0.17, 3.53), ROST)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.76, 0.73, 0.17), Vector3(0.15, 0.58, 3.52), GRAU)
		_b(k, Vector3(0, 0.73, 0.17 + s * 1.69), Vector3(3.53, 0.58, 0.15), GRAU)
	_b(k, Vector3(0, 0.62, 0.17), Vector3(3.42, 0.26, 3.31), Color("806e52"), 0.04)
	_ring(k, Vector3(0, 0.739, 0), U, 0.53, 0.063, Color("928064"))
	k.push(Vector3(0, 1.91, 0), Vector3(90, 0, 0))
	k.mat(STAHL, 0.55, 0.68).frame(MeshKit.round_rect(4.75, 4.54, 0.22),
		MeshKit.round_rect(1.17, 1.17, 0.15), 0.19)
	k.pop()
	for s: float in [-1.0, 1.0]:
		for i: int in range(11):
			_b(k, Vector3(s * 1.44, 2.006, -2.03 + i * 0.404),
				Vector3(1.55, 0.065, 0.12), GRAU, 0.004)
		for z: float in [-2.14, 0.0, 2.14]:
			_stab(k, Vector3(s * 2.25, 1.93, z), Vector3(s * 2.25, 2.86, z), 0.046, STAHL)
		for y: float in [2.41, 2.84]:
			_stab(k, Vector3(s * 2.25, y, -2.14), Vector3(s * 2.25, y, 2.14), 0.041, OCKER)
			_stab(k, Vector3(-2.25, y, s * 2.14), Vector3(2.25, y, s * 2.14), 0.041, STAHL)
	_b(k, Vector3(0, 9.78, 0), Vector3(1.67, 0.25, 1.67), ORANGE, 0.034)
	_c(k, Vector3(0, 10.29, 0), 0.67, 0.93, CREME, 24, 0.05)
	for i: int in range(5):
		_c(k, Vector3(0, 10.01 + i * 0.15, 0), 0.717, 0.071, STAHL, 20)
	_c(k, Vector3(0, 10.84, 0), 0.48, 0.32, GRAU, 20, 0.045)
	_c(k, Vector3(0, 4.99, 0), 0.158, 9.98, ALU, 16)
	for i: int in range(7):
		_c(k, Vector3(0, 0.91 + i * 1.33, 0), 0.218, 0.18, EISEN, 12)
	_c(k, Vector3(0, 1.36, 0), 0.33, 0.44, OCKER, 16)
	_ring(k, Vector3(0, 1.46, 0), U, 0.34, 0.052, ROST)
	_kasten(k, Vector3(-1.48, 2.43, 1.65), 0.92, 0.87, 0.54)
	_kabel(k, PackedVector3Array([
		Vector3(-1.48, 2.55, 1.48), Vector3(-1.68, 3.12, 1.22),
		Vector3(-1.24, 5.27, 1.05), Vector3(-0.92, 7.61, 0.79),
		Vector3(-0.73, 9.49, 0.55), Vector3(-0.48, 10.27, 0.31)
	]), 0.067)
	_leiter(k, Vector3(0, 0.21, 2.4), 2.56, 0.64)


# Geneigter Gurt mit Rücklauf, Laufrollen und Schutzbügeln.

static func _foerderband(k: MeshKit) -> void:
	var winkel := -rad_to_deg(atan2(2.94, 8.46))
	var laenge := Vector2(8.46, 2.94).length()
	for i: int in range(4):
		var z := -3.84 + i * 2.56
		var y := 0.46 + (z + 4.23) * 2.94 / 8.46
		for s: float in [-1.0, 1.0]:
			var x := s * 0.607
			_fuss(k, Vector3(x, 0, z), 0.38, 0.55)
			_b(k, Vector3(x, (y + 0.28) * 0.5, z), Vector3(0.13, y - 0.24, 0.15), STAHL)
			if i > 0:
				_stab(k, Vector3(x, 0.41, z - 2.56), Vector3(x, y - 0.15, z), 0.055, GRAU)
		_stab(k, Vector3(-0.63, 0.39, z), Vector3(0.63, 0.39, z), 0.068, ROST)
	k.push(Vector3(0, 1.89, 0), Vector3(winkel, 0, 0))
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 0.63, -0.065, 0), Vector3(0.133, 0.27, laenge), STAHL, 0.022)
		_b(k, Vector3(s * 0.59, 0.129, 0), Vector3(0.087, 0.19, laenge - 0.28), GRAU)
		_achse(k, Vector3(0, 0, s * laenge * 0.5), X, 0.192, 1.44, EISEN)
		_achse(k, Vector3(0, 0, s * laenge * 0.5), X, 0.119, 1.59, OCKER, 12)
	_b(k, Vector3(0, 0.126, 0), Vector3(1.13, 0.119, laenge), GUMMI, 0.018)
	_b(k, Vector3(0, -0.134, 0), Vector3(1.09, 0.103, laenge), GUMMI, 0.012)
	for i: int in range(13):
		var z := -4.05 + i * 0.675
		_achse(k, Vector3(0, -0.036, z), X, 0.103, 1.38, ROST if i % 4 == 0 else ALU, 10)
		_b(k, Vector3(0, 0.201, z), Vector3(1.06, 0.084, 0.087), Color("454948"), 0.009)
	for i: int in range(5):
		var z := -3.78 + i * 1.77
		k.mat(OCKER, 0.51, 0.64).tube(PackedVector3Array([
			Vector3(-0.67, -0.08, z), Vector3(-0.72, 0.35, z),
			Vector3(-0.61, 0.52, z), Vector3(-0.49, 0.56, z),
			Vector3(0.49, 0.56, z), Vector3(0.61, 0.52, z),
			Vector3(0.72, 0.35, z), Vector3(0.67, -0.08, z)
		]), 0.043, 8)
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 0.68, 0.02, z), Vector3(0.16, 0.22, 0.17), ORANGE)
	for i: int in range(17):
		var x := sin(i * 2.37) * 0.32
		var z := -3.9 + i * 0.454
		var h := 0.14 + 0.041 * (i % 4)
		_stein(k, Vector3(x, 0.176 + h * 0.41, z),
			Vector3(0.22 + 0.052 * (i % 4), h, 0.29 + 0.043 * (i % 3)), i)
	k.pop()


# Segmentierter Silomantel. An der Vorderseite fehlen mehrere Mantelstücke.

static func _silo(k: MeshKit) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var p := Vector3(x * 1.32, 0, z * 1.32)
			_fuss(k, p, 0.96, 0.96)
			_b(k, p + U * 1.813, Vector3(0.235, 2.89, 0.235), STAHL, 0.023)
			_b(k, p + U * 2.94, Vector3(0.41, 0.39, 0.41), ORANGE)
		_stab(k, Vector3(-1.32, 0.49, x * 1.32), Vector3(1.32, 2.92, x * 1.32), 0.075, ROST)
		_stab(k, Vector3(x * 1.32, 0.49, 1.32), Vector3(x * 1.32, 2.92, -1.32), 0.076, STAHL)
		_b(k, Vector3(0, 2.98, x * 1.32), Vector3(2.87, 0.24, 0.24), STAHL)
		_b(k, Vector3(x * 1.32, 2.98, 0), Vector3(0.24, 0.24, 2.87), STAHL)
	k.mat(GRAU, 0.47, 0.69).lathe(PackedVector2Array([
		Vector2(0.34, 1.09), Vector2(0.42, 1.25), Vector2(1.55, 2.85),
		Vector2(1.61, 3.09), Vector2(1.46, 3.09), Vector2(1.41, 2.92),
		Vector2(0.28, 1.32), Vector2(0.21, 1.09), Vector2(0.34, 1.09)
	]), 28)
	_flansch(k, Vector3(0, 1.09, 0), -U, 0.46, ROST)
	_b(k, Vector3(0.24, 0.95, 0), Vector3(1.19, 0.19, 0.69), EISEN)
	_b(k, Vector3(0.78, 0.95, 0), Vector3(0.21, 0.29, 0.82), ORANGE)
	var breite := 2.0 * 1.53 * tan(PI / 24.0) + 0.016
	for i: int in range(24):
		k.push(Vector3.ZERO, Vector3(0, i * 15, 0))
		var farbe := CREME if i % 5 else Color("c2beaf")
		if i == 0 or i == 1 or i == 23:
			var unten := 3.68 + 0.15 * (i % 3)
			var oben := 5.51 - 0.19 * (i % 3)
			_b(k, Vector3(0, (unten + 3.0) * 0.5, 1.53), Vector3(breite, unten - 3.0, 0.16), farbe)
			_b(k, Vector3(0, (oben + 6.48) * 0.5, 1.53), Vector3(breite, 6.48 - oben, 0.16), farbe)
			k.push(Vector3(0, unten - 0.03, 1.53), Vector3(19 + i % 3 * 9, 0, 0))
			k.mat(ROST, 0.46, 0.8).extrude(PackedVector2Array([
				Vector2(-0.2, -0.08), Vector2(0.2, -0.08), Vector2(0.2, 0.38),
				Vector2(0.095, 0.28), Vector2(0.016, 0.55), Vector2(-0.12, 0.22),
				Vector2(-0.2, 0.36)
			]), 0.13, 0.012)
			k.pop()
			k.push(Vector3(0, oben + 0.04, 1.53), Vector3(-24, 0, 0))
			k.mat(GRAU, 0.48, 0.74).extrude(PackedVector2Array([
				Vector2(-0.2, 0.09), Vector2(-0.2, -0.32), Vector2(-0.07, -0.16),
				Vector2(0.08, -0.49), Vector2(0.2, -0.28), Vector2(0.2, 0.09)
			]), 0.13, 0.009)
			k.pop()
		elif i == 5:
			_b(k, Vector3(0, 4.74, 1.53), Vector3(breite, 3.48, 0.15), GLAS)
			_b(k, Vector3(0, 4.02, 1.595), Vector3(breite * 0.62, 1.72, 0.061), OCKER)
			for j: int in range(10):
				_b(k, Vector3(0.092, 3.27 + j * 0.31, 1.62), Vector3(0.19, 0.055, 0.07), ALU, 0.005)
		else:
			_b(k, Vector3(0, 4.74, 1.53), Vector3(breite, 3.48, 0.16), farbe, 0.012)
		k.pop()
	for y: float in [3.04, 3.51, 5.85, 6.45]:
		_ring(k, Vector3(0, y, 0), U, 1.59, 0.079, STAHL if y != 3.51 else ROST, 32)
	_c(k, Vector3(0, 3.54, 0), 1.446, 1.04, ERZ, 24)
	k.mat(CREME, 0.44, 0.69).push(Vector3(0, 6.65, 0)).cyl(1.64, 0.41, 28, 0.027, 0.56).pop()
	_c(k, Vector3(0, 6.91, 0), 0.49, 0.18, EISEN, 20)
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	_leiter(k, Vector3(0, 0.32, 1.759), 6.36, 0.55)
	k.pop()


# Offener Brecher mit gegeneinander versetzten Zahnkränzen.

static func _brecher(k: MeshKit) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_fuss(k, Vector3(x * 1.41, 0, z * 1.48), 0.77, 0.85)
			_b(k, Vector3(x * 1.41, 0.94, z * 1.48), Vector3(0.26, 1.23, 0.25), STAHL)
		_b(k, Vector3(x * 1.42, 1.39, 0), Vector3(0.29, 0.26, 3.48), STAHL)
		_b(k, Vector3(0, 0.45, x * 1.48), Vector3(3.01, 0.21, 0.23), ROST)
		_b(k, Vector3(x * 1.27, 1.87, 0), Vector3(0.21, 1.01, 2.81), GRAU, 0.026)
		_b(k, Vector3(0, 1.86, x * 1.27), Vector3(2.55, 0.93, 0.19), CREME)
		k.push(Vector3(x * 1.44, 2.86, 0), Vector3(0, 0, -x * 19.8))
		_b(k, Vector3.ZERO, Vector3(0.17, 1.34, 3.1), CREME, 0.021)
		_b(k, Vector3(0, 0.61, 0), Vector3(0.24, 0.14, 3.37), ORANGE)
		k.pop()
		k.push(Vector3(0, 2.86, x * 1.46), Vector3(x * 21, 0, 0))
		k.mat(GRAU, 0.48, 0.71).extrude(PackedVector2Array([
			Vector2(-1.27, -0.67), Vector2(1.27, -0.67),
			Vector2(1.72, 0.67), Vector2(-1.72, 0.67)
		]), 0.17, 0.018)
		_b(k, Vector3(0, 0.61, 0), Vector3(3.53, 0.15, 0.25), OCKER)
		k.pop()
	for s: float in [-1.0, 1.0]:
		var z := s * 0.554
		_achse(k, Vector3(0, 1.986, z), X, 0.414, 2.54, EISEN, 20)
		_achse(k, Vector3(0, 1.986, z), X, 0.17, 3.34, STAHL)
		for i: int in range(6):
			var x := -1.025 + i * 0.389 + s * 0.048
			k.push(Vector3(x, 1.986, z), Vector3(i * 13 + s * 8, 90, 0))
			k.mat(ALU if i % 3 else ROST, 0.67, 0.62)
			k.extrude(MeshKit.gear_outline(0.589, 0.432, 10), 0.27, 0.0)
			k.pop()
		for side: float in [-1.0, 1.0]:
			_achse(k, Vector3(side * 1.418, 1.986, z), X, 0.287, 0.18, OCKER, 12)
	var rad := Vector3(1.774, 1.864, -0.554)
	_achse(k, rad, X, 0.259, 0.45, ROST)
	_ring(k, rad, X, 0.853, 0.132, STAHL, 32)
	_ring(k, rad + X * 0.082, X, 0.85, 0.068, GUMMI, 32)
	for i: int in range(8):
		var a := i * TAU / 8
		_stab(k, rad, rad + Vector3(0, cos(a), sin(a)) * 0.85, 0.084, GRAU)
	_flansch(k, rad + X * 0.156, X, 0.258, OCKER)
	k.push(Vector3(0, 0.992, 1.09), Vector3(15, 0, 0))
	_b(k, Vector3.ZERO, Vector3(2.24, 0.15, 2.26), EISEN)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.07, 0.17, 0), Vector3(0.13, 0.41, 2.24), ROST)
	_b(k, Vector3(0, 0.016, 1.069), Vector3(2.24, 0.18, 0.14), ORANGE)
	for i: int in range(7):
		_stein(k, Vector3(0.71 * sin(i * 4.1), 0.141, -0.74 + i * 0.239),
			Vector3(0.29, 0.19, 0.27), i)
	k.pop()


# Zwei unabhängige Reihen. Die gebrochene Tafel hat eine offene Ecke.

static func _solartafel(k: MeshKit, defekt: bool, index: int) -> void:
	var dunkel := Color("30495e")
	if defekt:
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.mat(EISEN, 0.48, 0.68).extrude(PackedVector2Array([
			Vector2(-1.059, -1.05), Vector2(1.059, -1.05),
			Vector2(1.059, 0.12), Vector2(0.62, 0.29),
			Vector2(0.74, 0.5), Vector2(0.31, 0.69),
			Vector2(0.24, 1.05), Vector2(-1.059, 1.05)
		]), 0.119, 0.012)
		k.pop()
	else:
		_b(k, Vector3.ZERO, Vector3(2.118, 0.119, 2.1), EISEN)
	for s: float in [-1.0, 1.0]:
		if defekt and s > 0:
			_b(k, Vector3(1.04, 0.025, -0.49), Vector3(0.098, 0.165, 1.17), ALU)
			_b(k, Vector3(-0.413, 0.025, 1.045), Vector3(1.34, 0.165, 0.096), ALU)
		else:
			_b(k, Vector3(s * 1.04, 0.025, 0), Vector3(0.098, 0.165, 2.17), ALU)
			_b(k, Vector3(0, 0.025, s * 1.045), Vector3(2.16, 0.165, 0.096), ALU)
	for i: int in range(5):
		for j: int in range(5):
			if defekt and ((i == 4 and j >= 2) or (i == 3 and j >= 3)):
				continue
			var p := Vector3((i - 2) * 0.393, 0.068, (j - 2) * 0.394)
			var c := dunkel if (i + j + index) % 4 else Color("3c5669")
			_b(k, p, Vector3(0.375, 0.063, 0.374), c, 0.0)
	for i: int in range(4):
		var l := 1.985
		if defekt and i >= 2:
			l = 1.16 if i == 3 else 1.52
		_b(k, Vector3((i - 1.5) * 0.393, 0.058, (l - 1.985) * 0.5),
			Vector3(0.059, 0.062, l), Color("7e96a0"), 0.0)
	if defekt:
		k.mat(ROST, 0.43, 0.75).tube(PackedVector3Array([
			Vector3(1.04, 0.02, 0.055), Vector3(0.82, -0.094, 0.22),
			Vector3(0.69, -0.21, 0.38), Vector3(0.77, -0.34, 0.65)
		]), 0.049, 8)
		k.mat(GUMMI, 0.08, 0.84).tube(PackedVector3Array([
			Vector3(0.66, 0.092, 0.28), Vector3(0.32, 0.106, 0.11),
			Vector3(0.19, 0.103, 0.2), Vector3(-0.16, 0.101, -0.14),
			Vector3(-0.32, 0.101, -0.1)
		]), 0.033, 6)


static func _solarfeld(k: MeshKit) -> void:
	for row: int in range(2):
		var z := -1.02 + row * 2.04
		var y := 1.74 + row * 0.12
		_b(k, Vector3(0, 0.315, z), Vector3(6.76, 0.19, 0.23), STAHL)
		_achse(k, Vector3(0, y - 0.135, z), X, 0.111, 6.94, STAHL, 12)
		for i: int in range(3):
			var x := (i - 1) * 2.305
			_fuss(k, Vector3(x, 0, z), 0.75, 0.96)
			_b(k, Vector3(x, (y + 0.24) * 0.5, z), Vector3(0.162, y - 0.26, 0.19), GRAU)
			for s: float in [-1.0, 1.0]:
				_stab(k, Vector3(x, 0.46, z), Vector3(x + s * 0.67, y - 0.13, z), 0.052, STAHL)
			k.push(Vector3(x, y, z), Vector3(-34, 0, 0))
			_b(k, Vector3(0, -0.104, 0), Vector3(0.22, 0.19, 1.84), STAHL)
			_b(k, Vector3(0, -0.167, 0), Vector3(0.42, 0.22, 0.42), ORANGE)
			_solartafel(k, row == 1 and i == 2, row * 3 + i)
			k.pop()
		_kabel(k, PackedVector3Array([
			Vector3(-2.32, y - 0.15, z), Vector3(-1.31, y - 0.49, z),
			Vector3(0, y - 0.17, z), Vector3(1.19, y - 0.39, z),
			Vector3(2.29, y - 0.14, z)
		]), 0.039)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 2.31, 0.36, 0), Vector3(0.17, 0.17, 2.3), ROST)
	_kasten(k, Vector3(-2.31, 0.78, 1.331), 0.87, 0.75, 0.47)
	_kabel(k, PackedVector3Array([
		Vector3(-2.28, 1.0, 1.33), Vector3(-2.02, 1.31, 1.21),
		Vector3(-2.21, 1.73, 1.02)
	]), 0.052)


# Parabolspiegel mit geschlossenem Rückmantel und dreibeinigem Empfangskopf.

static func _schuessel(k: MeshKit, p: Vector3, d: Vector3, r: float) -> void:
	k.push_dir(p, d)
	k.mat(CREME, 0.49, 0.53).lathe(PackedVector2Array([
		Vector2(0, -0.12), Vector2(r * 0.27, -0.105),
		Vector2(r * 0.56, -0.046), Vector2(r * 0.8, 0.058),
		Vector2(r, 0.19), Vector2(r, 0.28),
		Vector2(r * 0.79, 0.154), Vector2(r * 0.53, 0.057),
		Vector2(r * 0.23, -0.01), Vector2(0, -0.024)
	]), 24)
	_ring(k, U * 0.226, U, r - 0.018, 0.043, STAHL)
	_c(k, -U * 0.139, r * 0.31, 0.19, ROST, 12)
	for i: int in range(3):
		var a := TAU * i / 3
		_stab(k, Vector3(cos(a) * r * 0.86, 0.164, sin(a) * r * 0.86),
			U * 0.604, 0.034, ALU)
	_c(k, U * 0.604, 0.111, 0.24, OCKER, 12)
	_c(k, U * 0.716, 0.076, 0.104, GUMMI, 12)
	k.pop()


static func _funkmast(k: MeshKit) -> void:
	_fuss(k, Vector3.ZERO, 1.57, 1.57)
	_mast(k, 0.39, 7.43, 0.579, 0.253, 7, 0.074)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var p := Vector3(x * 1.276, 0, z * 1.276)
			_fuss(k, p, 0.448, 0.448)
			var a := p + U * 0.37
			var b := Vector3(x * 0.33, 5.96, z * 0.33)
			_stab(k, a, b, 0.038, ALU)
			_stab(k, a.lerp(b, 0.055), a.lerp(b, 0.145), 0.071, OCKER)
			_stab(k, a, Vector3(x * 0.57, 0.41, z * 0.57), 0.064, STAHL)
	_achse(k, Vector3(0.41, 3.84, 0), X, 0.118, 0.93, STAHL)
	_schuessel(k, Vector3(0.767, 3.87, 0), Vector3(1, 0.33, 0.16), 0.79)
	_achse(k, Vector3(-0.421, 6.12, -0.17), X, 0.106, 0.92, STAHL)
	_schuessel(k, Vector3(-0.76, 6.14, -0.17), Vector3(-1, 0.19, -0.25), 0.677)
	_c(k, Vector3(0, 7.431, 0), 0.411, 0.18, ORANGE, 12)
	_c(k, Vector3(0, 8.021, 0), 0.095, 1.22, ALU, 12)
	for j: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 90 * j, 0))
		_stab(k, Vector3(0, 7.61, 0), Vector3(0, 7.27, 0.52), 0.036, ALU)
		_stab(k, Vector3(0, 7.81, 0), Vector3(0, 7.81, 0.23), 0.037, STAHL)
		_stab(k, Vector3(0, 7.72, 0.23), Vector3(0, 8.49, 0.23), 0.042, CREME)
		k.pop()
	_c(k, Vector3(0, 8.66, 0), 0.19, 0.18, EISEN, 12)
	_licht(k, Vector3(0, 8.842, 0), U, 0.142, 0.316, Color("ff7449"), 0.98)
	_ring(k, Vector3(0, 8.81, 0), U, 0.152, 0.034, ROST, 16)
	_kasten(k, Vector3(0, 0.95, 0.59), 0.85, 1.03, 0.39)
	_kabel(k, PackedVector3Array([
		Vector3(0, 1.27, 0.56), Vector3(0.27, 2.34, 0.43),
		Vector3(0.36, 3.78, 0.38), Vector3(0.19, 5.17, 0.32),
		Vector3(-0.28, 6.11, 0.21), Vector3(-0.17, 7.42, 0.14)
	]), 0.046)


# Drahtgitterräder mit gekreuzten Stegen und offenen Laufflächen.

static func _rad(k: MeshKit, p: Vector3, s: float) -> void:
	k.push_dir(p, X * s)
	for y: float in [-0.168, 0.168]:
		_ring(k, U * y, U, 0.501, 0.044, EISEN, 16)
		_ring(k, U * y, U, 0.307, 0.035, STAHL, 12)
	_c(k, Vector3.ZERO, 0.158, 0.394, OCKER, 12)
	_c(k, U * 0.207, 0.105, 0.078, EISEN, 10)
	for i: int in range(12):
		var a := TAU * i / 12
		var b := a + PI / 6
		var v := Vector3(cos(a), 0, sin(a))
		var w := Vector3(cos(b), 0, sin(b))
		_stab(k, v * 0.5 - U * 0.17, w * 0.5 + U * 0.17, 0.032, ALU, 6)
		_stab(k, w * 0.5 - U * 0.17, v * 0.5 + U * 0.17, 0.032, GRAU, 6)
		if i % 2 == 0:
			_stab(k, v * 0.09 + U * 0.12, w * 0.501 + U * 0.168, 0.035, STAHL, 6)
			_stab(k, v * 0.09 - U * 0.12, w * 0.501 - U * 0.168, 0.035, ROST, 6)
	k.pop()


static func _sitz(k: MeshKit, p: Vector3) -> void:
	_b(k, p + U * 0.145, Vector3(0.35, 0.29, 0.36), STAHL)
	_b(k, p + U * 0.31, Vector3(0.552, 0.17, 0.56), Color("79694c"), 0.056)
	k.push(p + Vector3(0, 0.593, 0.224), Vector3(10, 0, 0))
	_b(k, Vector3.ZERO, Vector3(0.536, 0.65, 0.154), GUMMI, 0.039)
	_b(k, Vector3(0, 0.018, -0.061), Vector3(0.452, 0.536, 0.095), Color("8b805e"), 0.034)
	k.pop()


static func _kriecher(k: MeshKit) -> void:
	_b(k, Vector3(0, 0.652, 0), Vector3(1.95, 0.32, 4.65), EISEN, 0.067)
	_b(k, Vector3(0, 0.866, 0), Vector3(2.35, 0.18, 5.01), STAHL, 0.033)
	for z: float in [-1.78, 0.0, 1.78]:
		_achse(k, Vector3(0, 0.55, z), X, 0.101, 2.79, EISEN, 10)
		for s: float in [-1.0, 1.0]:
			_rad(k, Vector3(s * 1.345, 0.55, z), s)
			_stab(k, Vector3(s * 0.89, 0.81, z - 0.36), Vector3(s * 1.235, 0.55, z), 0.082, OCKER)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.058, 0.98, -1.29), Vector3(0.15, 0.18, 2.48), GRAU)
		_b(k, Vector3(s * 1.065, 1.77, -2.379), Vector3(0.144, 1.58, 0.15), CREME)
		_b(k, Vector3(s * 1.065, 1.77, -0.177), Vector3(0.144, 1.58, 0.15), CREME)
		_b(k, Vector3(s * 1.072, 1.305, -2.127), Vector3(0.149, 0.75, 0.57), CREME)
		_b(k, Vector3(s * 1.07, 2.084, -2.127), Vector3(0.13, 0.82, 0.57), GLAS)
		_sitz(k, Vector3(s * 0.49, 0.94, -0.953))
	_b(k, Vector3(0, 1.368, -2.392), Vector3(2.16, 0.82, 0.16), CREME, 0.028)
	_b(k, Vector3(0, 2.101, -2.395), Vector3(2.09, 0.77, 0.125), GLAS, 0.024)
	_b(k, Vector3(0, 2.091, -2.457), Vector3(0.107, 0.84, 0.108), STAHL)
	_b(k, Vector3(0, 1.744, -0.167), Vector3(2.23, 1.61, 0.15), GRAU)
	_b(k, Vector3(0, 2.564, -1.28), Vector3(2.34, 0.17, 2.51), CREME, 0.045)
	_b(k, Vector3(-1.063, 1.343, -1.023), Vector3(0.15, 0.79, 1.69), CREME)
	_b(k, Vector3(-1.063, 2.11, -1.023), Vector3(0.13, 0.79, 1.69), GLAS)
	_b(k, Vector3(0, 1.488, -2.174), Vector3(1.91, 0.243, 0.413), EISEN, 0.036)
	_ring(k, Vector3(-0.49, 1.602, -1.925), Vector3(0, 0.53, 1), 0.201, 0.035, GUMMI, 16)
	_stab(k, Vector3(-0.49, 1.398, -2.2), Vector3(-0.49, 1.602, -1.925), 0.051, STAHL)
	_stab(k, Vector3(-0.682, 1.602, -1.925), Vector3(-0.298, 1.602, -1.925), 0.033, ALU)
	# Die Tür ist um die hintere senkrechte Achse nach außen und hinten ausgeschwenkt.
	k.push(Vector3(1.083, 1.735, -0.245), Vector3(0, -166, 0))
	_b(k, Vector3(0, -0.373, -0.767), Vector3(0.147, 0.774, 1.545), CREME)
	_b(k, Vector3(0, 0.359, -0.767), Vector3(0.125, 0.721, 1.50), GLAS)
	for z: float in [-0.046, -1.493]:
		_b(k, Vector3(0, 0.354, z), Vector3(0.152, 0.806, 0.099), STAHL)
	_b(k, Vector3(0, 0.726, -0.767), Vector3(0.15, 0.109, 1.55), CREME)
	_b(k, Vector3(-0.084, -0.172, -1.203), Vector3(0.105, 0.092, 0.299), OCKER)
	k.pop()
	for y: float in [1.223, 2.205]:
		_c(k, Vector3(1.11, y, -0.228), 0.092, 0.206, ROST, 10)
	_b(k, Vector3(1.209, 0.791, -0.902), Vector3(0.466, 0.119, 1.067), OCKER)
	for s: float in [-1.0, 1.0]:
		_licht(k, Vector3(s * 0.784, 1.23, -2.483), -Z, 0.129, 0.119, WARM, 0.58)
		_b(k, Vector3(s * 1.023, 1.127, 1.174), Vector3(0.162, 0.418, 2.498), GRAU)
	_b(k, Vector3(0, 1.103, 2.439), Vector3(2.24, 0.376, 0.152), CREME)
	_b(k, Vector3(0, 0.819, 2.51), Vector3(2.328, 0.223, 0.18), ROST)
	for i: int in range(7):
		_b(k, Vector3((i - 3) * 0.277, 0.95, 1.157), Vector3(0.147, 0.073, 2.27), GRAU, 0.0)
	_c(k, Vector3(-0.68, 1.212, 0.524), 0.29, 0.51, OCKER, 12)
	_c(k, Vector3(-0.68, 1.558, 0.524), 0.182, 0.552, STAHL, 12)
	_holm(k, Vector3(-0.68, 1.731, 0.524), Vector3(-0.56, 2.62, 1.18), 0.235, 0.218, ORANGE)
	_holm(k, Vector3(-0.56, 2.62, 1.18), Vector3(-0.24, 2.359, 2.273), 0.19, 0.182, OCKER)
	_stab(k, Vector3(-0.65, 1.437, 0.62), Vector3(-0.5, 2.383, 1.5), 0.07, ALU)
	_achse(k, Vector3(-0.56, 2.62, 1.18), X, 0.18, 0.37, STAHL, 12)
	_stab(k, Vector3(-0.24, 2.359, 2.273), Vector3(-0.24, 1.756, 2.273), 0.034, GUMMI)
	_ring(k, Vector3(-0.24, 1.69, 2.273), X, 0.108, 0.038, ROST, 12)


# Abschirmung mit acht radialen Kühlrippen.

static func _reaktor(k: MeshKit) -> void:
	_c(k, Vector3(0, 0.178, 0), 1.7, 0.356, STAUB, 32, 0.047)
	_c(k, Vector3(0, 0.417, 0), 1.576, 0.206, STAHL, 32)
	_c(k, Vector3(0, 0.662, 0), 1.295, 0.398, EISEN, 28)
	k.mat(CREME, 0.43, 0.64).lathe(PackedVector2Array([
		Vector2(0, 0.71), Vector2(1.19, 0.71), Vector2(1.34, 0.87),
		Vector2(1.34, 1.24), Vector2(1.26, 1.39), Vector2(1.26, 1.99),
		Vector2(1.22, 2.27), Vector2(1.07, 2.54), Vector2(0.83, 2.75),
		Vector2(0.51, 2.87), Vector2(0, 2.87)
	]), 32)
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, i * 45, 0))
		k.push(Vector3(0, 0, 0), Vector3(0, -90, 0))
		k.mat(STAHL if i != 5 else ROST, 0.65, 0.59)
		k.extrude(PackedVector2Array([
			Vector2(1.11, 0.56), Vector2(1.59, 0.56),
			Vector2(1.647, 0.72), Vector2(1.647, 1.34),
			Vector2(1.537, 1.51), Vector2(1.537, 2.172),
			Vector2(1.36, 2.456), Vector2(1.057, 2.612),
			Vector2(0.894, 2.593), Vector2(1.11, 2.184)
		]), 0.159, 0.021)
		k.pop()
		_b(k, Vector3(0, 0.609, 1.451), Vector3(0.327, 0.183, 0.384), OCKER)
		_b(k, Vector3(0, 1.767, 1.483), Vector3(0.185, 0.422, 0.135), GRAU)
		_c(k, Vector3(0, 0.535, 1.521), 0.088, 0.133, ALU, 6)
		k.pop()
	_ring(k, Vector3(0, 1.334, 0), U, 1.312, 0.092, EISEN, 36)
	k.mat(CYAN, 0.13, 0.25, 0.95).push(Vector3(0, 1.44, 0)).torus(1.307, 0.077, 40, 8).pop()
	_ring(k, Vector3(0, 1.546, 0), U, 1.282, 0.064, ALU, 32)
	_ring(k, Vector3(0, 2.625, 0), U, 0.965, 0.06, GRAU, 32)
	_flansch(k, Vector3(0, 2.895, 0), U, 0.521, STAHL, 8)
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 22.5 + i * 45, 0))
		_achse(k, Vector3(0, 0.966, 1.346), Z, 0.207, 0.292, EISEN)
		_flansch(k, Vector3(0, 0.966, 1.481), Z, 0.25, OCKER, 4)
		_kabel(k, PackedVector3Array([
			Vector3(0, 0.966, 1.53), Vector3(0, 0.856, 1.632),
			Vector3(0.096, 0.613, 1.606), Vector3(0.24, 0.44, 1.436)
		]), 0.069)
		k.pop()


# Druckbehälter mit eingedrücktem Mantel und gewölbten Endkappen.

static func _tankmantel(k: MeshKit) -> void:
	var punkte := PackedVector3Array()
	var idx := PackedInt32Array()
	var n := 28
	var profil := PackedVector2Array([
		Vector2(0.13, -2.443), Vector2(0.46, -2.375),
		Vector2(0.765, -2.231), Vector2(0.938, -2.041),
		Vector2(1.006, -1.823), Vector2(1.006, -1.41),
		Vector2(1.006, -1.03), Vector2(1.006, -0.72),
		Vector2(1.006, -0.39), Vector2(1.006, 0.03),
		Vector2(1.006, 0.41), Vector2(1.006, 0.73),
		Vector2(1.006, 1.07), Vector2(1.006, 1.44),
		Vector2(1.006, 1.823), Vector2(0.938, 2.041),
		Vector2(0.765, 2.231), Vector2(0.46, 2.375),
		Vector2(0.13, 2.443)
	])
	for j: int in range(profil.size()):
		for i: int in range(n):
			var a := TAU * i / n
			var z := profil[j].y
			var d1 := pow((z + 0.7) / 0.47, 2.0) + pow((a - 0.45) / 0.36, 2.0)
			var d2 := pow((z - 0.72) / 0.54, 2.0) + pow((a - 2.7) / 0.42, 2.0)
			var r := profil[j].x - 0.183 * exp(-d1) - 0.137 * exp(-d2)
			punkte.push_back(Vector3(r * cos(a), 1.49 + r * sin(a), z))
	for j: int in range(profil.size() - 1):
		for i: int in range(n):
			var a := j * n + i
			var b := j * n + (i + 1) % n
			idx.append_array(PackedInt32Array([a, a + n, b + n, a, b + n, b]))
	var vorne := punkte.size()
	punkte.push_back(Vector3(0, 1.49, -2.458))
	var hinten := punkte.size()
	punkte.push_back(Vector3(0, 1.49, 2.458))
	var letzte := (profil.size() - 1) * n
	for i: int in range(n):
		var j := (i + 1) % n
		idx.append_array(PackedInt32Array([vorne, i, j, hinten, letzte + j, letzte + i]))
	k.mat(CREME, 0.49, 0.61).raw(punkte, idx, 46.0)


static func _tank(k: MeshKit) -> void:
	_tankmantel(k)
	for s: float in [-1.0, 1.0]:
		var z := s * 1.375
		_fuss(k, Vector3(0, 0, z), 2.4, 0.66)
		k.push(Vector3(0, 0, z))
		k.mat(STAHL, 0.57, 0.63).extrude(PackedVector2Array([
			Vector2(-1.122, 0.345), Vector2(1.122, 0.345),
			Vector2(1.08, 1.252), Vector2(0.941, 1.252),
			Vector2(0.798, 0.902), Vector2(0.506, 0.637),
			Vector2(0.22, 0.522), Vector2(-0.22, 0.522),
			Vector2(-0.506, 0.637), Vector2(-0.798, 0.902),
			Vector2(-0.941, 1.252), Vector2(-1.08, 1.252)
		]), 0.346, 0.022)
		k.pop()
		_ring(k, Vector3(0, 1.49, z), Z, 1.012, 0.071, STAHL, 32)
		_ring(k, Vector3(0, 1.49, s * 1.817), Z, 1.004, 0.051, GRAU, 32)
		for x: float in [-1.0, 1.0]:
			_b(k, Vector3(x * 1.014, 1.114, z), Vector3(0.209, 0.262, 0.296), ORANGE)
			_achse(k, Vector3(x * 1.111, 1.126, z), X, 0.075, 0.114, EISEN, 6)
	_b(k, Vector3(-0.83, 0.393, 0), Vector3(0.178, 0.15, 3.232), ROST)
	_b(k, Vector3(0.83, 0.393, 0), Vector3(0.178, 0.15, 3.232), STAHL)
	_flansch(k, Vector3(0, 1.49, 2.407), Z, 0.347, STAHL, 8)
	_flansch(k, Vector3(0, 1.49, -2.407), -Z, 0.257, ROST)
	_c(k, Vector3(0, 2.507, 0.202), 0.229, 0.23, STAHL)
	_flansch(k, Vector3(0, 2.591, 0.202), U, 0.298, GRAU)
	_c(k, Vector3(0, 2.696, 0.202), 0.077, 0.203, ROST, 12)
	_ring(k, Vector3(0, 2.756, 0.202), U, 0.234, 0.044, OCKER, 20)
	for i: int in range(3):
		k.push(Vector3(0, 2.753, 0.202), Vector3(0, i * 60, 0))
		_b(k, Vector3.ZERO, Vector3(0.471, 0.067, 0.068), OCKER, 0.007)
		k.pop()
	_achse(k, Vector3(0.349, 2.471, -0.365), Z, 0.162, 0.126, EISEN)
	_achse(k, Vector3(0.349, 2.471, -0.43), Z, 0.132, 0.061, CREME)
	_stab(k, Vector3(0.349, 2.471, -0.456), Vector3(0.283, 2.541, -0.456), 0.031, ROST)
	_kabel(k, PackedVector3Array([
		Vector3(0.349, 2.447, -0.318), Vector3(0.412, 2.305, -0.12),
		Vector3(0.31, 2.417, 0.178), Vector3(0, 2.531, 0.202)
	]), 0.049, STAHL)


# Autarke Arbeitsleuchte mit Reflektor, Schutzkäfig und kleiner Solarzelle.

static func _leuchte(k: MeshKit) -> void:
	_fuss(k, Vector3.ZERO, 0.65, 0.65)
	_c(k, Vector3(0, 0.484, 0), 0.237, 0.253, STAHL, 16)
	_flansch(k, Vector3(0, 0.578, 0), U, 0.264, ROST, 6)
	_c(k, Vector3(0, 1.607, 0), 0.091, 2.117, GRAU, 16)
	_c(k, Vector3(0, 0.968, 0), 0.127, 0.649, CREME, 16)
	for y: float in [0.698, 1.237, 1.326, 2.311, 2.504]:
		_c(k, Vector3(0, y, 0), 0.146 if y < 1.4 else 0.127, 0.089, STAHL, 14)
	_b(k, Vector3(0, 1.074, 0.137), Vector3(0.246, 0.361, 0.166), OCKER, 0.025)
	_b(k, Vector3(0, 1.071, 0.219), Vector3(0.176, 0.271, 0.064), EISEN)
	_licht(k, Vector3(0, 1.13, 0.254), Z, 0.048, 0.065, CYAN, 0.48)
	_kabel(k, PackedVector3Array([
		Vector3(0, 0.97, 0.192), Vector3(0.083, 0.815, 0.233),
		Vector3(0.241, 0.591, 0.164), Vector3(0.255, 0.417, -0.014),
		Vector3(0.149, 0.388, -0.194), Vector3(-0.057, 0.395, -0.234),
		Vector3(-0.173, 0.456, -0.117), Vector3(-0.127, 0.542, 0.038)
	]), 0.037)
	_c(k, Vector3(0, 2.787, 0), 0.103, 0.693, EISEN, 16)
	k.mat(CREME, 0.48, 0.58).lathe(PackedVector2Array([
		Vector2(0.278, 2.565), Vector2(0.331, 2.565),
		Vector2(0.331, 2.651), Vector2(0.245, 2.842),
		Vector2(0.143, 2.932), Vector2(0.081, 2.932),
		Vector2(0.081, 2.829), Vector2(0.189, 2.763),
		Vector2(0.278, 2.616), Vector2(0.278, 2.565)
	]), 24)
	k.mat(WARM, 0.0, 0.24, 0.94).push(Vector3(0, 2.595, 0)).ellipsoid(Vector3(0.247, 0.151, 0.247), 20, 10).pop()
	_ring(k, Vector3(0, 2.557, 0), U, 0.302, 0.036, STAHL, 24)
	_ring(k, Vector3(0, 2.464, 0), U, 0.217, 0.032, GRAU, 20)
	for i: int in range(6):
		var a := TAU * i / 6
		var v := Vector3(cos(a), 0, sin(a))
		_stab(k, v * 0.301 + U * 2.591, v * 0.209 + U * 2.455, 0.031, STAHL)
	for i: int in range(3):
		_c(k, Vector3(0, 2.933 + i * 0.068, 0), 0.17, 0.056, STAHL, 16)
	_b(k, Vector3(0, 3.108, 0), Vector3(0.246, 0.167, 0.201), ORANGE)
	k.push(Vector3(0, 3.231, 0), Vector3(-17, 0, 0))
	_b(k, Vector3.ZERO, Vector3(0.7, 0.091, 0.636), ALU)
	_b(k, Vector3(0, 0.042, 0), Vector3(0.624, 0.071, 0.567), GLAS, 0.009)
	for i: int in range(3):
		for j: int in range(3):
			_b(k, Vector3((i - 1) * 0.195, 0.075, (j - 1) * 0.175),
				Vector3(0.177, 0.055, 0.157), Color("304b64"), 0.005)
	k.pop()


# Dreibein mit beheiztem Kernrohr und Probenmagazin.

static func _eisbohrer(k: MeshKit) -> void:
	var beine: Array[Vector3] = [
		Vector3(-1.79, 0, 1.72), Vector3(1.79, 0, 1.72), Vector3(0, 0, -1.79)
	]
	for i: int in range(3):
		var p := beine[i]
		var oben := Vector3(p.x * 0.18, 7.104, p.z * 0.18)
		_fuss(k, p, 0.82, 0.82)
		var a := p + U * 0.352
		_stab(k, a, oben, 0.144, STAHL, 12)
		_stab(k, a, a.lerp(oben, 0.342), 0.192, CREME, 12)
		for f: float in [0.075, 0.333, 0.61, 0.91]:
			_achse(k, a.lerp(oben, f), oben - a, 0.212 if f < 0.4 else 0.173, 0.157, OCKER, 12)
		var b := beine[(i + 1) % 3] + U * 0.379
		_stab(k, a, b, 0.076, ROST)
		_stab(k, a.lerp(oben, 0.235), Vector3(0, 1.514, 0), 0.071, GRAU)
	_c(k, Vector3(0, 7.095, 0), 0.622, 0.327, ORANGE, 20)
	_c(k, Vector3(0, 7.529, 0), 0.527, 0.678, CREME, 24, 0.035)
	for i: int in range(4):
		_c(k, Vector3(0, 7.284 + i * 0.144, 0), 0.56, 0.073, STAHL, 20)
	_c(k, Vector3(0, 7.903, 0), 0.336, 0.194, EISEN, 16)
	_c(k, Vector3(0, 4.469, 0), 0.147, 5.283, ALU, 16)
	for y: float in [2.6, 3.893, 5.292, 6.713]:
		_c(k, Vector3(0, y, 0), 0.199, 0.196, ROST, 12)
	k.mat(STAHL, 0.66, 0.52).lathe(PackedVector2Array([
		Vector2(0.309, 0), Vector2(0.345, 0.148),
		Vector2(0.345, 2.179), Vector2(0.273, 2.361),
		Vector2(0.117, 2.361), Vector2(0.117, 2.21),
		Vector2(0.207, 2.057), Vector2(0.207, 0),
		Vector2(0.309, 0)
	]), 24)
	_flansch(k, Vector3(0, 1.521, 0), U, 0.447, GRAU)
	for j: int in range(2):
		var spirale := PackedVector3Array()
		for i: int in range(73):
			var a := TAU * 4.5 * i / 72 + PI * j
			spirale.push_back(Vector3(0.361 * cos(a), 0.249 + i * 0.024, 0.361 * sin(a)))
		k.mat(Color("b87643"), 0.65, 0.46, 0.12).tube(spirale, 0.046, 7)
	for i: int in range(9):
		k.push(Vector3.ZERO, Vector3(0, i * 40, 0))
		_b(k, Vector3(0, 0.097, 0.287), Vector3(0.133, 0.194, 0.137), ALU)
		k.pop()
	_b(k, Vector3(0, 0.543, 1.753), Vector3(3.23, 0.21, 0.712), STAHL)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.382, 1.066, 1.753), Vector3(0.14, 1.14, 0.62), GRAU)
		_b(k, Vector3(0, 1.153, 1.753 + s * 0.211), Vector3(2.83, 0.113, 0.099), OCKER)
	for i: int in range(6):
		var x := (i - 2.5) * 0.415
		var h := 0.962 + (i % 3) * 0.174
		_c(k, Vector3(x, 0.691, 1.763), 0.186, 0.194, EISEN, 12)
		k.mat(EIS if i % 2 else Color("acdce5"), 0.04, 0.34, 0.095)
		k.push(Vector3(x, 0.699 + h * 0.5, 1.763)).cyl(0.164, h, 12, 0.029, 0.151).pop()
		_c(k, Vector3(x, 0.869 + 0.091 * (i % 3), 1.763), 0.169, 0.071, Color("769fad"), 12)
	_kabel(k, PackedVector3Array([
		Vector3(0.305, 1.826, 0), Vector3(0.914, 1.817, 0.721),
		Vector3(1.443, 2.147, 1.326), Vector3(1.097, 3.926, 0.954),
		Vector3(0.735, 5.572, 0.647), Vector3(0.441, 7.303, 0.271)
	]), 0.063)


# Schmaler Fachwerksteg. Die lose Platte hängt an der linken Längsschiene.

static func _bruecke(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 0.868
		_b(k, Vector3(x, 0.139, 0), Vector3(0.174, 0.179, 11.93), STAHL)
		_b(k, Vector3(x, 0.667, 0), Vector3(0.199, 0.178, 11.994), GRAU)
		_b(k, Vector3(x, 0.785, 0), Vector3(0.154, 0.119, 11.961), OCKER)
		for i: int in range(13):
			var z := -5.91 + i * 0.985
			_stab(k, Vector3(x, 0.134, z), Vector3(x, 0.705, z), 0.058, STAHL)
			if i < 12:
				var y0 := 0.141 if i % 2 == 0 else 0.665
				var y1 := 0.665 if i % 2 == 0 else 0.141
				_stab(k, Vector3(x, y0, z), Vector3(x, y1, z + 0.985), 0.052, ROST if i % 5 == 0 else STAHL)
			if i % 2 == 0:
				_stab(k, Vector3(x, 0.695, z), Vector3(x, 1.748, z), 0.051, STAHL)
				_b(k, Vector3(x, 0.868, z), Vector3(0.198, 0.219, 0.2), ORANGE)
		for y: float in [1.249, 1.747]:
			_stab(k, Vector3(x, y, -5.918), Vector3(x, y, 5.918), 0.053, GRAU if y < 1.5 else STAHL)
	for i: int in range(13):
		var z := -5.91 + i * 0.985
		_b(k, Vector3(0, 0.573, z), Vector3(1.825, 0.16, 0.136), STAHL, 0.009)
		if i < 12:
			if i == 6:
				k.push(Vector3(-0.795, 0.71, z + 0.48), Vector3(0, -4, -22))
				_b(k, Vector3(0.75, 0, 0), Vector3(1.54, 0.121, 0.883), ROST, 0.015)
				for j: int in range(5):
					_b(k, Vector3(0.75, 0.061, (j - 2) * 0.157), Vector3(1.42, 0.067, 0.081), GRAU, 0.004)
				k.pop()
			else:
				for j: int in range(7):
					_b(k, Vector3(0, 0.689, z + 0.083 + j * 0.137),
						Vector3(1.708, 0.105, 0.079), GRAU if j % 3 else ALU, 0.0)
				for j: int in range(7):
					_b(k, Vector3((j - 3) * 0.219, 0.648, z + 0.492),
						Vector3(0.069, 0.106, 0.991), EISEN, 0.0)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(0, 0.096, s * 5.748), Vector3(2.0, 0.192, 0.503), STAUB, 0.025)
		for x: float in [-0.86, 0.86]:
			_b(k, Vector3(x, 0.351, s * 5.748), Vector3(0.233, 0.463, 0.341), STAHL)
			_licht(k, Vector3(x, 1.579, s * 5.926), Z * s, 0.078, 0.113, WARM, 0.54)


# Leuchtkörper im dreiachsigen Ringkäfig.

static func _kunstsonne(k: MeshKit) -> void:
	k.mat(Color("ffda86"), 0.02, 0.23, 1.0).sphere(1.565, 36, 22)
	var achsen: Array[Vector3] = [X, U, Z]
	for j: int in range(3):
		var d := achsen[j]
		k.push_dir(Vector3.ZERO, d)
		k.mat(STAHL, 0.68, 0.42).lathe(PackedVector2Array([
			Vector2(1.768, -0.118), Vector2(1.918, -0.118),
			Vector2(1.954, -0.078), Vector2(1.954, 0.078),
			Vector2(1.918, 0.118), Vector2(1.768, 0.118),
			Vector2(1.733, 0.077), Vector2(1.733, -0.077),
			Vector2(1.768, -0.118)
		]), 40)
		for s: float in [-1.0, 1.0]:
			_ring(k, U * s * 0.1, U, 1.883, 0.042, OCKER if j == 1 else ALU, 36)
		for i: int in range(8):
			var a := 22.5 + i * 45
			k.push(Vector3.ZERO, Vector3(0, a, 0))
			_b(k, Vector3(0, 0, 1.847), Vector3(0.16, 0.291, 0.254), GRAU, 0.018)
			_b(k, Vector3(0, 0, 1.957), Vector3(0.097, 0.181, 0.081), OCKER, 0.012)
			k.pop()
		k.pop()
		for s: float in [-1.0, 1.0]:
			var v := d * s
			_achse(k, v * 1.677, v, 0.182, 0.427, OCKER, 16)
			_achse(k, v * 1.922, v, 0.267, 0.275, EISEN, 16)
			_flansch(k, v * 2.087, v, 0.365, CREME, 6)
			_licht(k, v * 2.163, v, 0.153, 0.074, WARM, 0.79)


# Viergurtträger mit innenliegendem Kabelbaum.

static func _strebe(k: MeshKit) -> void:
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			_b(k, Vector3(x * 0.321, y * 0.321, 0), Vector3(0.121, 0.121, 13.824), STAHL, 0.016)
	for i: int in range(15):
		var z := -6.838 + i * 0.977
		for j: int in range(4):
			k.push(Vector3.ZERO, Vector3(0, 0, j * 90))
			_stab(k, Vector3(-0.32, 0.32, z), Vector3(0.32, 0.32, z), 0.042, GRAU)
			if i < 14:
				var s := 1.0 if (i + j) % 2 else -1.0
				_stab(k, Vector3(s * 0.321, 0.321, z), Vector3(-s * 0.321, 0.321, z + 0.977),
					0.044, ROST if (i + j * 2) % 9 == 0 else STAHL)
			k.pop()
		if i % 3 == 1:
			_b(k, Vector3(0, -0.127, z), Vector3(0.704, 0.092, 0.129), OCKER)
			_b(k, Vector3(0, 0.027, z), Vector3(0.424, 0.297, 0.101), EISEN)
	for j: int in range(3):
		var punkte := PackedVector3Array()
		for i: int in range(29):
			var z := -6.91 + i * 13.82 / 28.0
			var a := 0.674 * i + j * TAU / 3
			punkte.push_back(Vector3(0.096 * cos(a), 0.039 + 0.088 * sin(a) - 0.054 * absf(sin(i * PI / 6)), z))
		var c := GUMMI if j < 2 else Color("997145")
		k.mat(c, 0.15, 0.78).tube(punkte, 0.059, 7)
	for s: float in [-1.0, 1.0]:
		var z := s * 6.891
		_b(k, Vector3(0, 0, z), Vector3(0.9, 0.9, 0.158), CREME, 0.026)
		_b(k, Vector3(0, 0, z - s * 0.112), Vector3(0.814, 0.814, 0.139), STAHL)
		_achse(k, Vector3(0, 0, s * 6.954), Z, 0.231, 0.092, EISEN, 16)
		for x: float in [-1.0, 1.0]:
			for y: float in [-1.0, 1.0]:
				_achse(k, Vector3(x * 0.309, y * 0.309, s * 6.965), Z, 0.068, 0.07, ROST, 6)
				_b(k, Vector3(x * 0.328, y * 0.328, s * 6.62),
					Vector3(0.172, 0.172, 0.346), OCKER)


# Pflanzen mit dickwandigen Töpfen und geschlossenen, gefalteten Blattkörpern.

static func _pflanze(k: MeshKit, p: Vector3, variante: int) -> void:
	k.push(p)
	k.mat(ROST if variante == 0 else OCKER, 0.19, 0.84)
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.155, 0), Vector2(0.214, 0.269),
		Vector2(0.239, 0.282), Vector2(0.239, 0.359),
		Vector2(0.169, 0.359), Vector2(0.155, 0.277),
		Vector2(0.105, 0.075), Vector2(0, 0.075)
	]), 14)
	_c(k, Vector3(0, 0.267, 0), 0.159, 0.102, Color("5b4938"), 12)
	for i: int in range(7):
		var h := 0.285 + 0.066 * ((i + variante) % 4)
		k.push(Vector3(0, 0.292, 0), Vector3(0, i * 137 + variante * 31, 0))
		k.mat(Color("77865a") if i % 2 else Color("96a36b"), 0.03, 0.81)
		k.extrude(PackedVector2Array([
			Vector2(-0.034, 0), Vector2(0.034, 0),
			Vector2(0.131, h * 0.45), Vector2(0.298, h * 0.77),
			Vector2(0.323, h), Vector2(0.17, h * 0.92),
			Vector2(0.054, h * 0.64)
		]), 0.073, 0.009)
		k.pop()
	k.pop()


static func _fenster(k: MeshKit, p: Vector3, w: float, h: float) -> void:
	k.push(p)
	k.mat(STAHL, 0.52, 0.56).frame(
		MeshKit.round_rect(w, h, 0.103, 3),
		MeshKit.round_rect(w - 0.17, h - 0.17, 0.049, 3), 0.185)
	_b(k, Vector3.ZERO, Vector3(w - 0.12, h - 0.12, 0.128), GLAS, 0.025)
	_b(k, Vector3(0, 0, 0.067), Vector3(0.081, h - 0.065, 0.08), GRAU)
	k.pop()


static func _haengehaus(k: MeshKit) -> void:
	# Sockel und unterer Hohlraum.
	_b(k, Vector3(0, 0.16, -0.265), Vector3(4.6, 0.32, 4.07), STAUB, 0.045)
	_b(k, Vector3(0, 0.356, -0.265), Vector3(4.47, 0.155, 3.98), STAHL, 0.023)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 2.124, 1.407, -0.291), Vector3(0.174, 2.051, 3.89), GRAU)
		_b(k, Vector3(s * 1.484, 1.379, -2.144), Vector3(1.424, 1.996, 0.167), CREME)
		_b(k, Vector3(s * 0.838, 1.316, -2.213), Vector3(0.142, 1.839, 0.155), STAHL)
		for z: float in [-2.127, 1.548]:
			_b(k, Vector3(s * 2.108, 2.585, z), Vector3(0.222, 4.411, 0.221), STAHL, 0.024)
		# Vertikale Wellblechsicken.
		for i: int in range(15):
			var z := -1.982 + i * 0.245
			_b(k, Vector3(s * 2.21, 1.395, z), Vector3(0.092, 1.934, 0.106),
				GRAU if i % 4 else Color("918f83"), 0.012)
	_b(k, Vector3(0, 2.251, -2.144), Vector3(1.63, 0.255, 0.175), CREME)
	_b(k, Vector3(0, 2.207, -2.218), Vector3(1.813, 0.149, 0.152), OCKER)
	_b(k, Vector3(0, 1.393, 1.551), Vector3(4.29, 2.013, 0.174), GRAU)
	for i: int in range(10):
		_b(k, Vector3(0, 0.487 + i * 0.19, 1.637), Vector3(4.157, 0.107, 0.086),
			Color("99978a") if i % 3 else GRAU, 0.008)
	# Zwischendecke aus vier Platten um eine lichte Öffnung von einem Meter.
	_b(k, Vector3(-0.6175, 2.406, -0.29), Vector3(3.085, 0.176, 3.89), STAHL)
	_b(k, Vector3(2.0425, 2.406, -0.29), Vector3(0.235, 0.176, 3.89), STAHL)
	_b(k, Vector3(1.425, 2.406, -1.1175), Vector3(1.02, 0.176, 2.235), GRAU)
	_b(k, Vector3(1.425, 2.406, 1.3275), Vector3(1.02, 0.176, 0.655), GRAU)
	_leiter(k, Vector3(1.411, 0.415, 0.165), 2.539, 0.646)
	_b(k, Vector3(1.417, 2.457, -0.046), Vector3(1.087, 0.114, 0.098), OCKER)
	_b(k, Vector3(0.871, 2.46, 0.506), Vector3(0.111, 0.112, 1.109), OCKER)
	# Obergeschoss mit eingesetzten Fenstern und Tür zum Balkon.
	for s: float in [-1.0, 1.0]:
		var x := s * 2.116
		_b(k, Vector3(x, 2.977, -0.29), Vector3(0.168, 1.008, 3.877), CREME)
		_b(k, Vector3(x, 4.453, -0.29), Vector3(0.168, 0.606, 3.877), CREME)
		for z: float in [-1.693, 1.113]:
			_b(k, Vector3(x, 3.81, z), Vector3(0.17, 0.756, 1.089), CREME)
		k.push(Vector3(x, 3.809, -0.29), Vector3(0, s * 90, 0))
		_fenster(k, Vector3.ZERO, 1.773, 0.799)
		k.pop()
		for i: int in range(5):
			_b(k, Vector3(s * 2.2, 2.614 + i * 0.188, -0.29),
				Vector3(0.092, 0.17, 3.682), Color("ae906c") if i % 2 else Color("b69a77"), 0.009)
		_b(k, Vector3(s * 1.405, 3.588, 1.555), Vector3(1.521, 2.264, 0.172), CREME)
		_b(k, Vector3(s * 0.702, 3.452, 1.633), Vector3(0.119, 1.991, 0.132), STAHL)
		for i: int in range(10):
			_b(k, Vector3(s * 1.433, 2.633 + i * 0.2, 1.645),
				Vector3(1.337, 0.183, 0.081), Color("b0936a") if i % 3 else Color("9d805c"), 0.008)
	_b(k, Vector3(0, 4.574, 1.555), Vector3(1.397, 0.323, 0.175), OCKER)
	_b(k, Vector3(0, 2.958, -2.144), Vector3(4.29, 0.985, 0.172), GRAU)
	_b(k, Vector3(0, 4.481, -2.144), Vector3(4.29, 0.551, 0.172), GRAU)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.662, 3.825, -2.144), Vector3(1.025, 0.837, 0.176), CREME)
	_fenster(k, Vector3(0, 3.827, -2.144), 2.36, 0.859)
	# Auskragender Balkon mit durchgehendem Handlauf.
	_b(k, Vector3(0, 2.39, 1.898), Vector3(4.511, 0.177, 0.804), STAHL)
	for i: int in range(12):
		_b(k, Vector3((i - 5.5) * 0.365, 2.482, 1.938),
			Vector3(0.344, 0.083, 0.695), Color("a78966") if i % 2 else Color("b49875"), 0.009)
	for i: int in range(7):
		var x := (i - 3) * 0.71
		_stab(k, Vector3(x, 2.439, 2.227), Vector3(x, 3.382, 2.227), 0.047, STAHL)
	for y: float in [2.936, 3.38]:
		_stab(k, Vector3(-2.14, y, 2.227), Vector3(2.14, y, 2.227), 0.048, GRAU)
		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(s * 2.13, y, 1.563), Vector3(s * 2.13, y, 2.227), 0.048, STAHL)
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 1.87, 1.626, 1.561), Vector3(s * 1.87, 2.389, 2.201), 0.077, ROST)
	_pflanze(k, Vector3(-1.468, 2.512, 1.927), 0)
	_pflanze(k, Vector3(1.495, 2.512, 1.927), 1)
	_pflanze(k, Vector3(-1.645, 0.428, -1.528), 1)
	# Dachhaut und Randabschluss.
	_b(k, Vector3(0, 4.802, -0.288), Vector3(4.576, 0.189, 4.017), STAHL, 0.028)
	for i: int in range(15):
		_b(k, Vector3((i - 7) * 0.299, 4.912, -0.288),
			Vector3(0.323, 0.123, 3.991), GRAU if i % 4 else CREME, 0.019)
		_b(k, Vector3((i - 7) * 0.299, 4.965, -0.288),
			Vector3(0.092, 0.07, 3.978), ALU, 0.009)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 2.226, 4.825, -0.288), Vector3(0.138, 0.232, 4.004), ROST)
	_licht(k, Vector3(0, 2.305, -2.239), -Z, 0.106, 0.118, WARM, 0.63)

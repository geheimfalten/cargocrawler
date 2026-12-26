extends RefCounted

# KREUZ / industrieller Frachtberger
# Breiter, flacher Rumpf mit vier schwenkbaren Fangflaechen.
# Die vorderen Backen tragen gepanzerte Lamellen,
# die hinteren Backen offene Fuehrungen und Zugseile.

const PANZER := Color("a9ada5")
const HELL := Color("d0cfc0")
const GRAU := Color("65747a")
const STAHL := Color("879397")
const DUNKEL := Color("34434a")
const RAHMEN := Color("26333b")
const SCHWARZ := Color("111c22")
const GUMMI := Color("242c2e")
const ORANGE := Color("d57832")
const GELB := Color("e9ab40")
const ROT := Color("ab4735")
const PETROL := Color("32686c")
const KUPFER := Color("a87545")
const SILBER := Color("bec6c4")
const LICHT := Color("86e1d5")


static func ids() -> PackedStringArray:
	return ["kreuz", "kreuz_ausleger"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"kreuz":
			_kreuz(k)
		"kreuz_ausleger":
			_kreuz_ausleger(k)
	return k.recenter()


static func _kreuz(k: MeshKit) -> void:
	_rumpf(k)
	_deck(k)
	_bug(k)
	_heck(k)
	_unterseite(k)

	_armposition(k, Vector3(-0.585, 0.015, -0.61), 138.0, 0)
	_armposition(k, Vector3(0.585, 0.015, -0.61), 42.0, 1)
	_armposition(k, Vector3(-0.585, 0.015, 0.61), -138.0, 2)
	_armposition(k, Vector3(0.585, 0.015, 0.61), -42.0, 3)

	_seilzug(k)


static func _kreuz_ausleger(k: MeshKit) -> void:
	_arm(k, 0)


static func _platte(k: MeshKit, umriss: PackedVector2Array, y: float, dicke: float, fase: float) -> void:
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.extrude(umriss, dicke, fase)
	k.pop()


static func _rohr(k: MeshKit, a: Vector3, b: Vector3, radius: float, seiten: int = 10) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(radius, a.distance_to(b), seiten, 0.005)
	k.pop()


static func _rumpf(k: MeshKit) -> void:
	# Durchgehender, geschweisster Kiel.
	var kiel := PackedVector2Array([
		Vector2(-0.22, -1.42),
		Vector2(-0.49, -1.15),
		Vector2(-0.58, -0.87),
		Vector2(-0.68, -0.63),
		Vector2(-0.51, -0.25),
		Vector2(-0.49, 0.26),
		Vector2(-0.65, 0.66),
		Vector2(-0.49, 1.06),
		Vector2(-0.32, 1.31),
		Vector2(0.32, 1.31),
		Vector2(0.49, 1.06),
		Vector2(0.65, 0.66),
		Vector2(0.49, 0.26),
		Vector2(0.51, -0.25),
		Vector2(0.68, -0.63),
		Vector2(0.58, -0.87),
		Vector2(0.49, -1.15),
		Vector2(0.22, -1.42)
	])
	k.mat(RAHMEN, 0.72, 0.48)
	_platte(k, kiel, -0.065, 0.48, 0.052)

	# Oberer Rahmen mit breiteren Schultern.
	k.mat(GRAU, 0.63, 0.49)
	_platte(k, PackedVector2Array([
		Vector2(-0.19, -1.365),
		Vector2(-0.43, -1.125),
		Vector2(-0.54, -0.79),
		Vector2(-0.75, -0.54),
		Vector2(-0.61, -0.21),
		Vector2(-0.565, 0.19),
		Vector2(-0.72, 0.52),
		Vector2(-0.52, 0.91),
		Vector2(-0.30, 1.18),
		Vector2(0.30, 1.18),
		Vector2(0.52, 0.91),
		Vector2(0.72, 0.52),
		Vector2(0.565, 0.19),
		Vector2(0.61, -0.21),
		Vector2(0.75, -0.54),
		Vector2(0.54, -0.79),
		Vector2(0.43, -1.125),
		Vector2(0.19, -1.365)
	]), 0.157, 0.145, 0.028)

	for z: float in [-0.61, 0.61]:
		k.mat(DUNKEL, 0.74, 0.43)
		k.box(Vector3(1.38, 0.39, 0.34), 0.048, Vector3(0, -0.008, z))
		k.mat(STAHL, 0.76, 0.4)
		k.box(Vector3(1.08, 0.066, 0.255), 0.014, Vector3(0, 0.213, z))

	# Seitlich sichtbare Wartungskanaele.
	for s: float in [-1.0, 1.0]:
		k.mat(SCHWARZ, 0.26, 0.73)
		k.box(Vector3(0.105, 0.24, 0.615), 0.018, Vector3(s * 0.506, -0.028, 0))
		k.mat(STAHL, 0.79, 0.39)
		_rohr(k, Vector3(s * 0.56, 0.045, -0.295),
			Vector3(s * 0.56, 0.045, 0.295), 0.034, 9)
		k.mat(KUPFER, 0.76, 0.47)
		_rohr(k, Vector3(s * 0.553, -0.079, -0.31),
			Vector3(s * 0.553, -0.079, 0.31), 0.023, 8)
		for z: float in [-0.19, 0.19]:
			k.mat(GRAU, 0.69, 0.44)
			k.box(Vector3(0.084, 0.23, 0.046), 0.009,
				Vector3(s * 0.555, -0.018, z))


static func _deck(k: MeshKit) -> void:
	# Asymmetrisch geschnittene Deckbleche.
	k.mat(PANZER, 0.42, 0.55)
	_platte(k, PackedVector2Array([
		Vector2(-0.17, -1.29),
		Vector2(-0.405, -1.035),
		Vector2(-0.49, -0.735),
		Vector2(-0.615, -0.515),
		Vector2(-0.48, -0.215),
		Vector2(-0.235, -0.12),
		Vector2(0.04, -0.27),
		Vector2(0.215, -0.835),
		Vector2(0.145, -1.185)
	]), 0.267, 0.098, 0.017)

	k.mat(HELL, 0.36, 0.54)
	_platte(k, PackedVector2Array([
		Vector2(0.173, -1.245),
		Vector2(0.41, -1.025),
		Vector2(0.515, -0.74),
		Vector2(0.632, -0.54),
		Vector2(0.487, -0.205),
		Vector2(0.255, -0.095),
		Vector2(0.058, -0.267),
		Vector2(0.238, -0.839)
	]), 0.265, 0.092, 0.016)

	k.mat(PANZER, 0.46, 0.53)
	_platte(k, PackedVector2Array([
		Vector2(-0.49, -0.172),
		Vector2(-0.23, -0.09),
		Vector2(-0.005, -0.216),
		Vector2(0.25, -0.065),
		Vector2(0.487, -0.153),
		Vector2(0.475, 0.195),
		Vector2(0.598, 0.492),
		Vector2(0.417, 0.725),
		Vector2(0.12, 0.81),
		Vector2(-0.18, 0.715),
		Vector2(-0.42, 0.756),
		Vector2(-0.59, 0.494),
		Vector2(-0.47, 0.19)
	]), 0.269, 0.111, 0.019)

	# Abgesetzte Serviceklappe mit umlaufender Dichtung.
	k.mat(GUMMI, 0.12, 0.8)
	k.box(Vector3(0.625, 0.044, 0.635), 0.019, Vector3(-0.015, 0.327, 0.163))
	k.mat(PETROL, 0.42, 0.5)
	k.box(Vector3(0.595, 0.055, 0.60), 0.022, Vector3(-0.015, 0.355, 0.163))

	k.mat(HELL, 0.23, 0.65)
	k.push(Vector3(-0.015, 0.383, 0.112), Vector3(-90, 0, 0))
	k.label("KX-4", 0.135)
	k.pop()
	k.mat(GELB, 0.32, 0.54)
	k.push(Vector3(-0.015, 0.383, 0.265), Vector3(-90, 0, 0))
	k.label("BERGER", 0.064)
	k.pop()

	for x: float in [-0.265, 0.235]:
		for z: float in [-0.085, 0.407]:
			k.mat(SILBER, 0.82, 0.34)
			k.bolt(Vector3(x, 0.378, z), Vector3.UP, 0.017)

	# Breiter, versenkter Kuehlereinlass.
	k.mat(SCHWARZ, 0.28, 0.74)
	k.box(Vector3(0.57, 0.065, 0.335), 0.018, Vector3(0, 0.275, 0.945))
	for j: int in range(6):
		k.mat(GRAU, 0.68, 0.48)
		k.push(Vector3(0, 0.318, 0.817 + j * 0.051), Vector3(-26, 0, 0))
		k.box(Vector3(0.495, 0.026, 0.036), 0.005)
		k.pop()

	# Schutzbuegel um die empfindlichen Deckanschluesse.
	k.mat(STAHL, 0.78, 0.4)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.285, 0.29, 0.685),
		Vector3(-0.285, 0.485, 0.685),
		Vector3(-0.20, 0.55, 0.685),
		Vector3(0.20, 0.55, 0.685),
		Vector3(0.285, 0.485, 0.685),
		Vector3(0.285, 0.29, 0.685)
	]), 2), 0.022, 7)


static func _bug(k: MeshKit) -> void:
	k.mat(ORANGE, 0.45, 0.49)
	_platte(k, PackedVector2Array([
		Vector2(-0.335, -1.185),
		Vector2(-0.265, -1.435),
		Vector2(-0.155, -1.535),
		Vector2(0.155, -1.535),
		Vector2(0.265, -1.435),
		Vector2(0.335, -1.185)
	]), -0.026, 0.37, 0.037)

	k.mat(DUNKEL, 0.7, 0.43)
	k.box(Vector3(0.455, 0.265, 0.135), 0.026, Vector3(0, -0.023, -1.485))

	# Zwei unterschiedlich grosse optische Sensoren.
	for s: float in [-1.0, 1.0]:
		var radius := 0.092 if s < 0.0 else 0.067
		k.push_dir(Vector3(s * 0.105, -0.015, -1.551), Vector3.FORWARD)
		k.mat(STAHL, 0.8, 0.35)
		k.lathe(PackedVector2Array([
			Vector2(radius * 0.83, -0.024),
			Vector2(radius, -0.01),
			Vector2(radius, 0.037),
			Vector2(radius * 0.88, 0.05),
			Vector2(radius * 0.72, 0.05),
			Vector2(radius * 0.70, 0.014),
			Vector2(radius * 0.83, -0.024)
		]), 12)
		k.mat(SCHWARZ, 0.43, 0.23)
		k.push(Vector3(0, 0.009, 0)).cyl(radius * 0.75, 0.024, 12, 0.002).pop()
		k.mat(Color("387a80"), 0.47, 0.16, 0.23)
		k.push(Vector3(0, 0.023, 0))
		k.ellipsoid(Vector3(radius * 0.59, 0.012, radius * 0.59), 12, 5)
		k.pop()
		k.pop()

	k.mat(SCHWARZ, 0.21, 0.68)
	k.box(Vector3(0.345, 0.04, 0.125), 0.011, Vector3(0, 0.17, -1.367))
	k.mat(LICHT, 0.14, 0.24, 0.9)
	k.box(Vector3(0.275, 0.024, 0.058), 0.007, Vector3(0, 0.194, -1.382))


static func _heck(k: MeshKit) -> void:
	k.mat(GRAU, 0.66, 0.47)
	k.box(Vector3(0.765, 0.39, 0.37), 0.045, Vector3(0, -0.042, 1.172))

	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(s * 0.19, -0.04, 1.315), Vector3.BACK)
		k.mat(STAHL, 0.82, 0.4)
		k.lathe(PackedVector2Array([
			Vector2(0.145, -0.09),
			Vector2(0.159, -0.025),
			Vector2(0.159, 0.019),
			Vector2(0.119, 0.064),
			Vector2(0.151, 0.184),
			Vector2(0.151, 0.202),
			Vector2(0.129, 0.202),
			Vector2(0.092, 0.073),
			Vector2(0.084, 0.025),
			Vector2(0.145, -0.09)
		]), 14)
		k.mat(KUPFER, 0.8, 0.43)
		k.push(Vector3(0, 0.015, 0)).cyl(0.165, 0.036, 14, 0.004).pop()
		k.mat(SCHWARZ, 0.49, 0.66)
		k.push(Vector3(0, 0.046, 0)).cyl(0.097, 0.026, 14, 0.003).pop()
		k.pop()

		k.mat(ROT, 0.24, 0.34, 0.63)
		k.box(Vector3(0.075, 0.046, 0.032), 0.008,
			Vector3(s * 0.315, 0.129, 1.36))


static func _unterseite(k: MeshKit) -> void:
	k.mat(GRAU, 0.65, 0.52)
	_platte(k, PackedVector2Array([
		Vector2(-0.21, -1.0285),
		Vector2(-0.39, -0.75),
		Vector2(-0.355, 0.715),
		Vector2(-0.245, 0.972),
		Vector2(0.245, 0.972),
		Vector2(0.355, 0.715),
		Vector2(0.39, -0.75),
		Vector2(0.21, -1.0285)
	]), -0.322, 0.105, 0.023)

	k.mat(GUMMI, 0.06, 0.87)
	k.box(Vector3(0.545, 0.135, 1.36), 0.034, Vector3(0, -0.413, -0.025))
	for j: int in range(6):
		k.mat(DUNKEL, 0.21, 0.79)
		k.box(Vector3(0.51, 0.044, 0.105), 0.012,
			Vector3(0, -0.484, -0.55 + j * 0.21))

	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.46, 0.54)
		k.box(Vector3(0.064, 0.115, 1.15), 0.013,
			Vector3(s * 0.302, -0.382, 0))


static func _armposition(k: MeshKit, pos: Vector3, winkel: float, typ: int) -> void:
	k.push(pos, Vector3(0, winkel, 0))

	# Feststehende Gabel am Quertraeger.
	k.mat(DUNKEL, 0.72, 0.46)
	k.box(Vector3(0.49, 0.315, 0.47), 0.039, Vector3(-0.218, -0.025, 0))

	for s: float in [-1.0, 1.0]:
		k.mat(GRAU, 0.68, 0.48)
		k.push(Vector3(0, 0, s * 0.275))
		k.extrude(PackedVector2Array([
			Vector2(-0.385, -0.16),
			Vector2(-0.382, 0.125),
			Vector2(-0.115, 0.198),
			Vector2(0.06, 0.188),
			Vector2(0.156, 0.08),
			Vector2(0.149, -0.09),
			Vector2(0.038, -0.179),
			Vector2(-0.16, -0.197)
		]), 0.067, 0.012)
		k.pop()

	_arm(k, typ)
	k.pop()


static func _arm(k: MeshKit, typ: int) -> void:
	var breite := 0.79
	var laenge := 1.0
	var farbe := PANZER
	var senkung := 0.0

	match typ:
		0:
			breite = 0.79
			farbe = PANZER
			senkung = 0.025
		1:
			breite = 0.735
			laenge = 0.982
			farbe = HELL
			senkung = 0.085
		2:
			breite = 0.68
			laenge = 0.955
			farbe = GRAU
			senkung = -0.015
		3:
			breite = 0.805
			farbe = PANZER
			senkung = 0.125

	_gelenk(k, typ)

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(laenge, 1.0, 1.0))
	_armkern(k, farbe)
	_fluegel(k, breite, farbe, senkung, typ)
	_zylinder(k, typ)
	_fangbacke(k, breite, senkung, typ)
	k.pop()


static func _gelenk(k: MeshKit, typ: int) -> void:
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.mat(DUNKEL, 0.73, 0.44)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.248),
		Vector2(0.174, -0.248),
		Vector2(0.206, -0.226),
		Vector2(0.218, -0.184),
		Vector2(0.218, 0.184),
		Vector2(0.206, 0.226),
		Vector2(0.174, 0.248),
		Vector2(0, 0.248)
	]), 14)

	k.mat(ORANGE if typ != 2 else PETROL, 0.48, 0.47)
	k.cyl(0.224, 0.29, 14, 0.009)

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.81, 0.4)
		k.push(Vector3(0, s * 0.273, 0)).cyl(0.152, 0.113, 12, 0.009).pop()
		k.mat(GUMMI, 0.18, 0.72)
		k.push(Vector3(0, s * 0.331, 0)).cyl(0.113, 0.022, 12, 0.003).pop()
		k.mat(SILBER, 0.84, 0.34)
		k.push(Vector3(0, s * 0.35, 0)).cyl(0.079, 0.039, 6, 0.005).pop()
		k.mat(RAHMEN, 0.76, 0.45)
		k.push(Vector3(0, s * 0.372, 0)).cyl(0.032, 0.014, 6, 0.002).pop()
	k.pop()


static func _armkern(k: MeshKit, farbe: Color) -> void:
	k.mat(RAHMEN, 0.72, 0.48)
	k.extrude(PackedVector2Array([
		Vector2(0.035, -0.145),
		Vector2(0.255, -0.186),
		Vector2(0.75, -0.192),
		Vector2(1.245, -0.275),
		Vector2(1.365, -0.215),
		Vector2(1.255, 0.115),
		Vector2(0.775, 0.145),
		Vector2(0.235, 0.156),
		Vector2(0.07, 0.165)
	]), 0.385, 0.024)

	for s: float in [-1.0, 1.0]:
		k.mat(farbe, 0.48, 0.52)
		k.push(Vector3(0, 0, s * 0.197))
		k.extrude(PackedVector2Array([
			Vector2(0.148, -0.102),
			Vector2(0.31, -0.156),
			Vector2(0.721, -0.163),
			Vector2(1.026, -0.21),
			Vector2(1.145, -0.125),
			Vector2(1.045, 0.082),
			Vector2(0.41, 0.112),
			Vector2(0.218, 0.085)
		]), 0.057, 0.012)
		k.pop()

		k.mat(DUNKEL, 0.67, 0.5)
		k.box(Vector3(0.385, 0.075, 0.018), 0.006,
			Vector3(0.538, -0.027, s * 0.231))

	k.mat(GRAU, 0.71, 0.47)
	_rohr(k, Vector3(0.195, -0.138, 0),
		Vector3(0.72, -0.243, 0), 0.086, 10)
	k.mat(SILBER, 0.86, 0.32)
	_rohr(k, Vector3(0.69, -0.237, 0),
		Vector3(1.276, -0.355, 0), 0.047, 9)


# Querschnitte der gekanteten Trichterschale.
static func _ring(x: float, y: float, w: float, h: float, winkel: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	var mitte := Vector3(x, y, 0)
	var hoch := Vector3(sin(winkel), cos(winkel), 0)
	var e := minf(w * 0.26, h * 0.48)

	for q: Vector2 in [
		Vector2(-w + e, h),
		Vector2(w - e, h),
		Vector2(w, h - e),
		Vector2(w, -h + e),
		Vector2(w - e, -h),
		Vector2(-w + e, -h),
		Vector2(-w, -h + e),
		Vector2(-w, h - e)
	]:
		p.push_back(mitte + Vector3.BACK * q.x + hoch * q.y)
	return p


## Von a nach b nach vorn gezogen zeigt die Haut nach aussen, nach hinten gezogen ins Innere.
static func _haut(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, abrieb: float = 0.0) -> void:
	for i: int in range(8):
		var j := (i + 1) % 8
		var p := a[i]
		var q := a[j]
		var r := b[j]
		var s := b[i]
		var n := (q - p).cross(s - p).normalized()
		k.quad(k.vert(p, n, abrieb), k.vert(q, n, abrieb),
			k.vert(r, n, abrieb), k.vert(s, n, abrieb))


static func _rand(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, n: Vector3) -> void:
	for i: int in range(8):
		var j := (i + 1) % 8
		k.quad(k.vert(a[i], n, 1.0), k.vert(a[j], n, 1.0),
			k.vert(b[j], n, 1.0), k.vert(b[i], n, 1.0))


static func _abschluss(k: MeshKit, ring: PackedVector3Array, mitte: Vector3, n: Vector3) -> void:
	var c := k.vert(mitte, n)
	for i: int in range(8):
		var j := (i + 1) % 8
		k.tri(c, k.vert(ring[i], n), k.vert(ring[j], n))


static func _fluegel(k: MeshKit, w: float, farbe: Color, senkung: float, typ: int) -> void:
	var winkel := 0.68
	var n := Vector3(cos(winkel), -sin(winkel), 0)
	var vorn := Vector3(1.755, -0.42 - senkung, 0)

	var a := _ring(0.49, -0.018, 0.225, 0.155, 0.0)
	var b := _ring(0.735, -0.02, 0.265, 0.176, 0.035)
	var c := _ring(1.005, -0.035, w * 0.51, 0.205, 0.095)
	var d := _ring(1.275, -0.085 - senkung * 0.27, w * 0.765, 0.245, 0.235)
	var e := _ring(1.515, -0.218 - senkung * 0.63, w * 0.926, 0.294, 0.465)
	var f := _ring(1.687, -0.365 - senkung * 0.92, w * 0.988, 0.346, winkel)
	var g := _ring(vorn.x, vorn.y, w, 0.355, winkel)

	k.mat(GRAU, 0.65, 0.47)
	_abschluss(k, a, Vector3(0.49, -0.018, 0), Vector3.LEFT)
	_haut(k, a, b)
	k.mat(farbe, 0.43, 0.53)
	_haut(k, b, c)
	_haut(k, c, d)
	k.mat(farbe.darkened(0.055), 0.46, 0.52)
	_haut(k, d, e)
	_haut(k, e, f)

	k.mat(STAHL, 0.8, 0.38)
	_haut(k, f, g, 0.85)

	var ig := _ring(vorn.x, vorn.y, w - 0.064, 0.296, winkel)
	var iff := _ring(1.668, -0.35 - senkung * 0.92, w - 0.088, 0.273, winkel)
	var ie := _ring(1.49, -0.205 - senkung * 0.63, w * 0.811, 0.216, 0.465)
	var id := _ring(1.26, -0.078 - senkung * 0.27, w * 0.655, 0.164, 0.235)

	k.mat(SILBER, 0.79, 0.4)
	_rand(k, g, ig, n)
	k.mat(GUMMI, 0.13, 0.82)
	_haut(k, ig, iff)
	k.mat(DUNKEL, 0.57, 0.62)
	_haut(k, iff, ie)
	k.mat(SCHWARZ, 0.3, 0.81)
	_haut(k, ie, id)
	_abschluss(k, id, Vector3(1.26, -0.078 - senkung * 0.27, 0),
		Vector3(cos(0.235), -sin(0.235), 0))

	_deckblech(k, w, farbe, senkung, typ)

	for s: float in [-1.0, 1.0]:
		k.mat(GRAU, 0.73, 0.43)
		k.tube(PackedVector3Array([
			Vector3(0.68, 0.149, s * 0.177),
			Vector3(1.032, 0.176, s * w * 0.358),
			Vector3(1.338, 0.159 - senkung * 0.27, s * w * 0.585),
			Vector3(1.654, 0.053 - senkung * 0.63, s * w * 0.74),
			Vector3(1.911, -0.092 - senkung * 0.92, s * w * 0.80)
		]), 0.028, 7)

	# Unterschiedliche Einsaetze fuer starre und empfindliche Fracht.
	if typ == 3:
		_offenes_maul(k, vorn, winkel, w)
	else:
		_lamellen(k, vorn, winkel, w, typ)


static func _deckblech(k: MeshKit, w: float, farbe: Color, senkung: float, typ: int) -> void:
	# Das gefaltete obere Blech bildet die breite Silhouette der Skizze.
	var a := Vector3(0.811, 0.164, -0.195)
	var b := Vector3(0.811, 0.164, 0.195)
	var c := Vector3(1.306, 0.177 - senkung * 0.27, w * 0.56)
	var d := Vector3(1.306, 0.177 - senkung * 0.27, -w * 0.56)
	var e := Vector3(1.603, 0.087 - senkung * 0.63, w * 0.685)
	var f := Vector3(1.603, 0.087 - senkung * 0.63, -w * 0.685)

	k.mat(farbe.lightened(0.065), 0.43, 0.52)
	_blechfeld(k, a, b, c, d)
	k.mat(farbe, 0.44, 0.52)
	_blechfeld(k, d, c, e, f)

	# Diagonale Wartungsfuge.
	k.mat(DUNKEL, 0.64, 0.48)
	k.tube(PackedVector3Array([
		Vector3(1.046, 0.181 - senkung * 0.13, -w * 0.34),
		Vector3(1.293, 0.189 - senkung * 0.27, w * 0.49)
	]), 0.008, 5)

	var winkel := -17.5 - senkung * 48.0
	var blech_y: float = lerpf(d.y, f.y, (1.456 - d.x) / (f.x - d.x))
	var schild_y: float = 0.155 - senkung * 0.445 - 0.0095 / cos(deg_to_rad(winkel))
	k.mat(RAHMEN, 0.37, 0.55)
	for seite: float in [-1.0, 1.0]:
		k.box(Vector3(0.012, schild_y - blech_y + 0.006, 0.048), 0.001,
			Vector3(1.456, (blech_y + schild_y) * 0.5, seite * w * 0.32))
	k.push(Vector3(1.456, 0.155 - senkung * 0.445, 0), Vector3(0, 0, winkel))
	k.mat(ORANGE if typ != 2 else GELB, 0.39, 0.51)
	k.box(Vector3(0.125, 0.019, w * 1.02), 0.005)
	k.mat(RAHMEN, 0.37, 0.55)
	for j: int in range(3):
		k.push(Vector3(0, 0.013, (j - 1) * 0.159), Vector3(0, -32, 0))
		k.box(Vector3(0.119, 0.008, 0.057), 0.002)
		k.pop()
	k.pop()


static func _blechfeld(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var n := (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = -n
	k.quad(k.vert(a, n, 0.5), k.vert(b, n, 0.5),
		k.vert(c, n, 0.5), k.vert(d, n, 0.5))
	# Unterseite und Kanten: ein Blech ohne Dicke liesse sich nicht sauber zerschneiden.
	var t := n * -0.006
	k.quad(k.vert(a + t, -n, 0.5), k.vert(b + t, -n, 0.5),
		k.vert(c + t, -n, 0.5), k.vert(d + t, -n, 0.5))
	var mitte := (a + b + c + d) * 0.25
	for e: Array in [[a, b], [b, c], [c, d], [d, a]]:
		var s: Vector3 = (e[1] - e[0] as Vector3).cross(n).normalized()
		if s.dot((e[0] + e[1]) * 0.5 - mitte) < 0.0:
			s = -s
		k.quad(k.vert(e[0], s, 0.5), k.vert(e[1], s, 0.5),
			k.vert(e[1] + t, s, 0.5), k.vert(e[0] + t, s, 0.5))


static func _lamellen(k: MeshKit, vorn: Vector3, winkel: float, w: float, typ: int) -> void:
	var n := Vector3(cos(winkel), -sin(winkel), 0)
	k.push(vorn - n * 0.095, Vector3(0, 0, -rad_to_deg(winkel)))

	k.mat(RAHMEN, 0.62, 0.53)
	k.box(Vector3(0.118, 0.518, (w - 0.083) * 2.0), 0.032)

	var anzahl := 7 if typ == 0 else 6
	var nutz := (w - 0.115) * 2.0
	var schritt := nutz / float(anzahl)

	for j: int in range(anzahl):
		var z := -nutz * 0.5 + (j + 0.5) * schritt
		var kontakt := GUMMI
		if typ == 2:
			kontakt = DUNKEL
		k.mat(kontakt, 0.12, 0.82)
		k.box(Vector3(0.095, 0.438, schritt - 0.018), 0.016,
			Vector3(0.065, 0, z))
		k.mat(GRAU if typ == 0 else STAHL, 0.57, 0.53)
		k.box(Vector3(0.032, 0.305, schritt - 0.055), 0.009,
			Vector3(0.118, -0.014, z))

	k.mat(SILBER, 0.8, 0.39)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.075, 0.037, nutz + 0.039), 0.008,
			Vector3(0.067, s * 0.238, 0))

	k.pop()


static func _offenes_maul(k: MeshKit, vorn: Vector3, winkel: float, w: float) -> void:
	var n := Vector3(cos(winkel), -sin(winkel), 0)
	k.push(vorn - n * 0.193, Vector3(0, 0, -rad_to_deg(winkel)))

	for s: float in [-1.0, 1.0]:
		k.mat(GRAU, 0.73, 0.48)
		k.box(Vector3(0.255, 0.075, 0.105), 0.012,
			Vector3(-0.018, -0.164, s * (w - 0.205)))
		k.mat(KUPFER, 0.78, 0.43)
		k.push_dir(Vector3(0.115, -0.164, s * (w - 0.205)), Vector3.RIGHT)
		k.cyl(0.044, 0.043, 8, 0.004)
		k.pop()

	# Rueckwaertige Halterung im leeren Greiferschacht.
	k.mat(DUNKEL, 0.65, 0.58)
	for seite: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, seite * 0.28))
		k.extrude(PackedVector2Array([
			Vector2(-0.4585, 0.007),
			Vector2(-0.2295, 0.007),
			Vector2(-0.2295, 0.043),
			Vector2(-0.4756, 0.043)
		]), 0.046, 0.001)
		k.pop()
	k.box(Vector3(0.105, 0.064, w * 1.035), 0.012,
		Vector3(-0.18, 0.025, 0))
	k.mat(ROT, 0.32, 0.45, 0.38)
	k.box(Vector3(0.018, 0.027, 0.105), 0.004,
		Vector3(-0.122, 0.025, 0))
	k.pop()


static func _zylinder(k: MeshKit, typ: int) -> void:
	var a := Vector3(0.087, 0.22, -0.061)
	var b := Vector3(1.11, 0.244, -0.061)
	var d := (b - a).normalized()

	k.mat(DUNKEL, 0.68, 0.48)
	k.box(Vector3(0.145, 0.161, 0.18), 0.016, Vector3(0.142, 0.184, -0.061))
	k.box(Vector3(0.142, 0.14, 0.165), 0.015, Vector3(1.075, 0.201, -0.061))

	k.mat(SILBER, 0.9, 0.24)
	_rohr(k, a, b, 0.041, 10)
	k.mat(GRAU, 0.73, 0.43)
	_rohr(k, a, a + d * 0.603, 0.078, 12)
	k.mat(KUPFER, 0.8, 0.36)
	_rohr(k, a + d * 0.559, a + d * 0.625, 0.086, 10)

	k.mat(GUMMI, 0.1, 0.74)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.025, 0.158, 0.117),
		Vector3(0.015, 0.295, 0.157),
		Vector3(0.151, 0.343, 0.175),
		Vector3(0.335, 0.265, 0.15),
		Vector3(0.574, 0.21, 0.143),
		Vector3(0.82, 0.192, 0.152),
		Vector3(1.03, 0.166, 0.161)
	]), 2), 0.021, 7)

	k.mat(ROT if typ == 3 else KUPFER, 0.65, 0.46)
	k.push_dir(Vector3(0.576, 0.212, 0.143), Vector3(1, -0.15, 0))
	k.cyl(0.033, 0.066, 8, 0.004)
	k.pop()


static func _fangbacke(k: MeshKit, w: float, senkung: float, typ: int) -> void:
	for s: float in [-1.0, 1.0]:
		var z := s * (w - 0.19)
		var versatz := 0.0
		if typ == 3 and s > 0.0:
			versatz = 0.072

		k.push(Vector3(0, -senkung, z))

		# Gebogener Lastfinger mit nach innen gerichteter Spitze.
		k.mat(DUNKEL, 0.72, 0.46)
		k.extrude(PackedVector2Array([
			Vector2(1.283, -0.347),
			Vector2(1.49, -0.414),
			Vector2(1.625, -0.613),
			Vector2(1.591, -0.786),
			Vector2(1.475, -0.954 + versatz),
			Vector2(1.275, -1.052 + versatz),
			Vector2(1.078, -1.041 + versatz),
			Vector2(1.023, -0.965 + versatz),
			Vector2(1.275, -0.896 + versatz),
			Vector2(1.407, -0.79),
			Vector2(1.44, -0.668),
			Vector2(1.347, -0.531)
		]), 0.137, 0.015)

		k.mat(STAHL, 0.83, 0.38)
		k.push_dir(Vector3(1.485, -0.626, 0), Vector3.BACK)
		k.cyl(0.086, 0.178, 10, 0.008)
		k.pop()

		k.mat(GUMMI, 0.07, 0.87)
		k.push(Vector3(1.229, -0.918 + versatz, 0), Vector3(0, 0, 13))
		k.box(Vector3(0.248, 0.062, 0.151), 0.011)
		k.pop()

		k.mat(GELB if typ != 3 else ROT, 0.42, 0.51)
		k.push(Vector3(1.081, -0.987 + versatz, 0), Vector3(0, 0, 12))
		k.box(Vector3(0.087, 0.093, 0.153), 0.012)
		k.pop()
		k.pop()


static func _seilzug(k: MeshKit) -> void:
	# Externe Leine zwischen den beiden linken Gelenken.
	var a := Vector3(-0.819, 0.268, -0.35)
	var b := Vector3(-0.819, 0.268, 0.35)

	for p: Vector3 in [a, b]:
		k.mat(GRAU, 0.73, 0.46)
		k.push(Vector3(p.x, 0.169, p.z))
		k.cyl(0.056, 0.192, 10, 0.007)
		k.pop()
		k.mat(KUPFER, 0.79, 0.4)
		k.push_dir(p, Vector3.RIGHT)
		k.torus(0.046, 0.014, 12, 6)
		k.pop()

	k.mat(Color("ad976b"), 0.36, 0.68)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		a,
		Vector3(-0.852, 0.285, -0.285),
		Vector3(-0.919, 0.227, -0.146),
		Vector3(-0.944, 0.184, 0.017),
		Vector3(-0.912, 0.229, 0.162),
		Vector3(-0.853, 0.285, 0.287),
		b
	]), 3), 0.015, 7)

	k.mat(ORANGE, 0.49, 0.49)
	k.push_dir(Vector3(-0.941, 0.19, 0.014), Vector3(0.025, 0.01, 1))
	k.cyl(0.027, 0.105, 8, 0.004)
	k.pop()

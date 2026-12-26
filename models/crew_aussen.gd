extends RefCounted

const GRUEN := Color("596b55")
const HELLGRUEN := Color("78866a")
const DUNKELGRUEN := Color("35483e")
const CREME := Color("c9be9e")
const ELFENBEIN := Color("ded3b3")
const WEINROT := Color("783c3b")
const ROTBRAUN := Color("61372e")
const ROST := Color("985737")
const STAHL := Color("737d7c")
const ZINK := Color("99a19b")
const EISEN := Color("424c4d")
const DUNKEL := Color("252e2e")
const GUMMI := Color("191e1e")
const GELB := Color("d49b32")
const MESSING := Color("ae8850")
const CHROM := Color("b1bcb9")


static func ids() -> PackedStringArray:
	return [
		"c_eckbeschlag",
		"c_lamellen",
		"c_dachkasten_a",
		"c_dachkasten_b",
		"c_strebe",
		"c_felsanker",
		"c_kabelkasten",
		"c_antennenreihe",
		"c_erker",
		"c_fenster",
		"c_strahler",
		"c_schild"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ZERO
	match id:
		"c_eckbeschlag":
			_eckbeschlag(k)
			mass = Vector3(0.34, 0.34, 0.34)
		"c_lamellen":
			_lamellen(k)
			mass = Vector3(1.3, 0.9, 0.12)
		"c_dachkasten_a":
			_dachkasten_a(k)
			mass = Vector3(1.5, 0.7, 1.0)
		"c_dachkasten_b":
			_dachkasten_b(k)
			mass = Vector3(1.9, 0.55, 0.9)
		"c_strebe":
			_strebe(k)
			mass = Vector3(0.4, 4.0, 0.4)
		"c_felsanker":
			_felsanker(k)
			mass = Vector3(1.4, 1.4, 0.9)
		"c_kabelkasten":
			_kabelkasten(k)
			mass = Vector3(1.1, 1.1, 0.7)
		"c_antennenreihe":
			_antennenreihe(k)
			mass = Vector3(3.0, 1.7, 0.3)
		"c_erker":
			_erker(k)
			mass = Vector3(2.0, 1.7, 0.9)
		"c_fenster":
			_fenster(k)
			mass = Vector3(1.5, 1.0, 0.22)
		"c_strahler":
			_strahler(k)
			mass = Vector3(0.5, 0.6, 0.5)
		"c_schild":
			_schild(k)
			mass = Vector3(1.8, 0.5, 0.06)
	if mass != Vector3.ZERO:
		var groesse := k.aabb().size
		var fertig := MeshKit.new()
		fertig.add_kit(k, Transform3D(Basis.from_scale(mass / groesse), Vector3.ZERO))
		k = fertig
	return k.recenter()


# Gemeinsame Beschlaege und Profile.

static func _rahmen(k: MeshKit, w: float, h: float, r: float, rand: float, tiefe: float, z: float, seg: int = 4) -> void:
	var a := MeshKit.round_rect(w, h, r, seg)
	var b := MeshKit.round_rect(w - 2.0 * rand, h - 2.0 * rand, maxf(0.006, r - rand), seg)
	k.push(Vector3(0, 0, z)).frame(a, b, tiefe).pop()


static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3, r: float, h: float, n: int = 16, fase: float = 0.003) -> void:
	k.push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _ring(k: MeshKit, p: Vector3, achse: Vector3, aussen: float, innen: float, h: float, n: int = 20) -> void:
	var b := minf(0.006, minf(h * 0.22, (aussen - innen) * 0.3))
	var d := h * 0.5
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(aussen - b, -d),
		Vector2(aussen, -d + b),
		Vector2(aussen, d - b),
		Vector2(aussen - b, d),
		Vector2(innen + b, d),
		Vector2(innen, d - b),
		Vector2(innen, -d + b),
		Vector2(innen + b, -d),
		Vector2(aussen - b, -d)
	]), n)
	k.pop()


static func _schrift(k: MeshKit, wort: String, p: Vector3, hoch: float) -> void:
	k.push(p, Vector3(0, 180, 0)).label(wort, hoch).pop()


static func _griff(k: MeshKit, p: Vector3, breite: float, ausladung: float, radius: float) -> void:
	var w := breite * 0.5
	var d := ausladung
	var kurve := PackedVector3Array([
		Vector3(-w, 0, 0),
		Vector3(-w, 0, -d * 0.68),
		Vector3(-w + d * 0.32, 0, -d),
		Vector3(w - d * 0.32, 0, -d),
		Vector3(w, 0, -d * 0.68),
		Vector3(w, 0, 0)
	])
	k.push(p).tube(MeshKit.smooth_points(kurve, 2), radius, 8).pop()


static func _fahne(k: MeshKit, p: Vector3, breite: float, laenge: float) -> void:
	var w := breite
	var h := laenge
	k.mat(ROST, 0.22, 0.91)
	k.push(p)
	k.extrude(PackedVector2Array([
		Vector2(-w, 0),
		Vector2(w, 0),
		Vector2(w * 0.54, -h * 0.21),
		Vector2(w * 0.37, -h * 0.19),
		Vector2(w * 0.23, -h * 0.69),
		Vector2(-w * 0.06, -h),
		Vector2(-w * 0.19, -h * 0.43),
		Vector2(-w * 0.62, -h * 0.52)
	]), 0.0016, 0.0)
	k.pop()


# Hohler Eckguss mit drei zueinander senkrechten Twistlock-Aufnahmen.

static func _gussseite(k: MeshKit, quer: bool) -> void:
	var w := 0.167 if quer else 0.085
	var h := 0.085 if quer else 0.167
	var aussen := MeshKit.round_rect(0.336, 0.336, 0.026, 6)
	var loch := MeshKit.round_rect(w, h, 0.041, 6)
	k.mat(GRUEN, 0.59, 0.65)
	k.push(Vector3(0, 0, -0.151)).frame(aussen, loch, 0.038).pop()
	k.mat(EISEN, 0.78, 0.56)
	k.push(Vector3(0, 0, -0.171))
	k.frame(
		MeshKit.round_rect(w + 0.024, h + 0.024, 0.053, 6),
		MeshKit.round_rect(w - 0.004, h - 0.004, 0.039, 6),
		0.006
	)
	k.pop()
	k.mat(DUNKELGRUEN, 0.49, 0.78)
	k.push(Vector3(0, 0, -0.126))
	k.frame(
		MeshKit.round_rect(w + 0.042, h + 0.042, 0.061, 5),
		MeshKit.round_rect(w + 0.002, h + 0.002, 0.042, 5),
		0.019
	)
	k.pop()


static func _eckbeschlag(k: MeshKit) -> void:
	_gussseite(k, false)
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	_gussseite(k, false)
	k.pop()
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	_gussseite(k, true)
	k.pop()
	k.mat(DUNKELGRUEN, 0.58, 0.72)
	k.box(Vector3(0.035, 0.326, 0.326), 0.012, Vector3(-0.151, 0, 0))
	k.box(Vector3(0.327, 0.035, 0.321), 0.012, Vector3(0, -0.151, 0))
	k.box(Vector3(0.323, 0.323, 0.035), 0.012, Vector3(0, 0, 0.151))
	k.mat(GRUEN, 0.64, 0.61)
	for x: float in [-0.149, 0.149]:
		for z: float in [-0.149, 0.149]:
			k.box(Vector3(0.036, 0.306, 0.036), 0.011, Vector3(x, 0, z))
	for z: float in [-0.148, 0.148]:
		k.box(Vector3(0.302, 0.036, 0.036), 0.011, Vector3(0, 0.148, z))
	k.mat(HELLGRUEN, 0.52, 0.69)
	_schrift(k, "8", Vector3(-0.111, -0.111, -0.1715), 0.032)


# Gefaltete Lamellen. Die Knicke verlaufen quer durch das ganze Blechprofil.

static func _lamelle(k: MeshKit, y: float, schaden: int) -> void:
	var xs := PackedFloat32Array([-0.577, -0.31, -0.105, 0.025, 0.18, 0.38, 0.577])
	var profil := PackedVector2Array([
		Vector2(0.035, 0.033),
		Vector2(0.027, 0.036),
		Vector2(-0.026, -0.028),
		Vector2(-0.038, -0.031),
		Vector2(-0.038, -0.041),
		Vector2(-0.020, -0.039)
	])
	var punkte := PackedVector3Array()
	var dreiecke := PackedInt32Array()
	var m := profil.size()
	for i in xs.size():
		var dy := 0.0
		var dz := 0.0
		if schaden == 1:
			dy = PackedFloat32Array([0, 0.003, -0.026, -0.051, -0.014, 0, 0])[i]
			dz = PackedFloat32Array([0, 0, -0.009, -0.020, -0.009, 0, 0])[i]
		elif schaden == 2:
			dy = PackedFloat32Array([0, 0, 0.003, 0.009, 0.042, 0.015, 0])[i]
			dz = PackedFloat32Array([0, 0, 0, -0.008, -0.019, -0.013, 0])[i]
		for q: Vector2 in profil:
			punkte.push_back(Vector3(xs[i], y + q.x + dy, q.y + dz))
		if i > 0:
			for j in m:
				var a := (i - 1) * m + j
				var b := (i - 1) * m + (j + 1) % m
				dreiecke.append_array(PackedInt32Array([a, b + m, b, a, a + m, b + m]))
	var ende := (xs.size() - 1) * m
	for j in range(1, m - 1):
		dreiecke.append_array(PackedInt32Array([0, j, j + 1, ende, ende + j + 1, ende + j]))
	k.raw(punkte, dreiecke, 24.0)


static func _lamellen(k: MeshKit) -> void:
	k.mat(GUMMI, 0.04, 0.92)
	k.box(Vector3(1.236, 0.836, 0.012), 0.005, Vector3(0, 0, 0.054))
	k.mat(DUNKELGRUEN, 0.47, 0.78)
	_rahmen(k, 1.264, 0.864, 0.044, 0.060, 0.086, 0.011)
	k.mat(HELLGRUEN, 0.42, 0.63)
	_rahmen(k, 1.3, 0.9, 0.038, 0.072, 0.039, -0.023)
	k.mat(GRUEN, 0.56, 0.61)
	_rahmen(k, 1.174, 0.774, 0.023, 0.015, 0.018, -0.043, 3)
	for i in 9:
		var schaden := 0
		if i == 3:
			schaden = 1
		elif i == 4:
			schaden = 2
		k.mat(HELLGRUEN if i % 3 != 1 else GRUEN, 0.46, 0.66)
		_lamelle(k, -0.324 + 0.081 * i, schaden)
	k.mat(STAHL, 0.8, 0.48)
	for s: float in [-1, 1]:
		for x: float in [-0.603, -0.303, 0.0, 0.303, 0.603]:
			k.bolt(Vector3(x, s * 0.413, -0.043), Vector3.FORWARD, 0.011)
		for y: float in [-0.205, 0.0, 0.205]:
			k.bolt(Vector3(s * 0.613, y, -0.043), Vector3.FORWARD, 0.011)
	_fahne(k, Vector3(-0.613, 0.204, -0.045), 0.009, 0.103)
	_fahne(k, Vector3(0.612, -0.205, -0.045), 0.007, 0.077)


# Auf dem Dach verschraubte Gummilager mit Stahlkufen.

static func _kufen(k: MeshKit, abstand: float, laenge: float) -> void:
	for s: float in [-1, 1]:
		var x := abstand * s
		k.mat(EISEN, 0.70, 0.68)
		k.box(Vector3(0.137, 0.032, laenge), 0.008, Vector3(x, 0.016, 0))
		k.mat(GUMMI, 0.03, 0.88)
		for t: float in [-1, 1]:
			k.box(Vector3(0.110, 0.050, 0.144), 0.010, Vector3(x, 0.052, t * (laenge * 0.5 - 0.145)))
			k.mat(STAHL, 0.75, 0.49)
			k.bolt(Vector3(x, 0.032, t * (laenge * 0.5 - 0.041)), Vector3.UP, 0.017)
			k.mat(GUMMI, 0.03, 0.88)


static func _dachkasten_a(k: MeshKit) -> void:
	_kufen(k, 0.549, 1.0)
	k.mat(DUNKELGRUEN, 0.48, 0.72)
	k.box(Vector3(1.466, 0.082, 0.928), 0.018, Vector3(0, 0.111, 0))
	k.mat(CREME, 0.35, 0.71)
	k.box(Vector3(1.438, 0.438, 0.897), 0.035, Vector3(0, 0.346, 0))
	k.mat(GRUEN, 0.49, 0.67)
	k.box(Vector3(1.5, 0.060, 0.952), 0.016, Vector3(0, 0.571, 0))
	k.mat(EISEN, 0.52, 0.75)
	k.box(Vector3(0.913, 0.316, 0.021), 0.009, Vector3(-0.205, 0.349, -0.451))
	for i in 14:
		k.mat(STAHL if i % 4 != 0 else ZINK, 0.65, 0.63)
		k.box(Vector3(0.031, 0.293, 0.028), 0.006, Vector3(-0.621 + i * 0.064, 0.349, -0.467))
	k.mat(WEINROT, 0.41, 0.68)
	k.box(Vector3(0.345, 0.343, 0.029), 0.014, Vector3(0.467, 0.350, -0.454))
	k.mat(ELFENBEIN, 0.16, 0.70)
	_schrift(k, "AC-4", Vector3(0.467, 0.402, -0.474), 0.060)
	k.mat(EISEN, 0.77, 0.54)
	_griff(k, Vector3(0.467, 0.273, -0.464), 0.153, 0.035, 0.011)
	for x: float in [0.327, 0.607]:
		for y: float in [0.207, 0.493]:
			k.bolt(Vector3(x, y, -0.469), Vector3.FORWARD, 0.010)
	_fahne(k, Vector3(0.605, 0.484, -0.471), 0.008, 0.102)
	# Der dunkle Luftschacht liegt unter den einzelnen, angestellten Schaufeln.
	k.push(Vector3(-0.191, 0, 0))
	k.mat(GUMMI, 0.03, 0.95)
	_scheibe(k, Vector3(0, 0.606, 0), Vector3.UP, 0.412, 0.014, 32, 0.002)
	k.mat(STAHL, 0.68, 0.59)
	_ring(k, Vector3(0, 0.628, 0), Vector3.UP, 0.424, 0.384, 0.057, 28)
	for i in 7:
		k.push(Vector3(0, 0.631, 0), Vector3(0, i * 360.0 / 7.0, 0))
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.mat(ZINK if i % 2 == 0 else STAHL, 0.68, 0.55)
		k.extrude(PackedVector2Array([
			Vector2(0.047, -0.023),
			Vector2(0.179, -0.068),
			Vector2(0.303, -0.072),
			Vector2(0.364, -0.019),
			Vector2(0.347, 0.063),
			Vector2(0.244, 0.094),
			Vector2(0.151, 0.073),
			Vector2(0.050, 0.032)
		]), 0.016, 0.004)
		k.pop()
		k.pop()
	k.mat(DUNKELGRUEN, 0.55, 0.56)
	_scheibe(k, Vector3(0, 0.643, 0), Vector3.UP, 0.104, 0.058, 20, 0.012)
	k.mat(MESSING, 0.78, 0.46)
	_scheibe(k, Vector3(0, 0.675, 0), Vector3.UP, 0.040, 0.017, 8, 0.002)
	k.mat(EISEN, 0.77, 0.56)
	for r: float in [0.135, 0.216, 0.297, 0.378]:
		k.push(Vector3(0, 0.682, 0)).torus(r, 0.0065, 24, 5).pop()
	for i in 6:
		k.push(Vector3(0, 0.694, 0), Vector3(0, i * 30.0, 0))
		k.box(Vector3(0.818, 0.012, 0.013), 0.0)
		k.pop()
	k.pop()
	k.mat(DUNKELGRUEN, 0.51, 0.66)
	for i in 5:
		k.box(Vector3(0.032, 0.027, 0.666), 0.006, Vector3(0.347 + i * 0.068, 0.613, 0))


static func _dachkasten_b(k: MeshKit) -> void:
	_kufen(k, 0.641, 0.9)
	k.mat(EISEN, 0.65, 0.65)
	k.box(Vector3(1.692, 0.078, 0.834), 0.015, Vector3(-0.073, 0.109, 0))
	k.mat(WEINROT, 0.44, 0.69)
	k.box(Vector3(1.632, 0.324, 0.766), 0.038, Vector3(-0.073, 0.291, 0))
	k.mat(GUMMI, 0.03, 0.89)
	k.box(Vector3(1.670, 0.030, 0.802), 0.012, Vector3(-0.073, 0.445, 0))
	k.mat(CREME, 0.39, 0.72)
	k.box(Vector3(1.710, 0.070, 0.846), 0.019, Vector3(-0.073, 0.486, 0))
	for s: float in [-1, 1]:
		k.mat(DUNKEL, 0.58, 0.78)
		k.box(Vector3(1.184, 0.237, 0.030), 0.012, Vector3(-0.164, 0.291, s * 0.389))
		for i in 19:
			k.mat(STAHL if i % 5 != 0 else ZINK, 0.69, 0.60)
			k.box(Vector3(0.022, 0.251, 0.061), 0.006, Vector3(-0.712 + i * 0.061, 0.289, s * 0.407))
		k.mat(DUNKELGRUEN, 0.52, 0.65)
		k.box(Vector3(0.067, 0.370, 0.819), 0.011, Vector3(-0.073 + s * 0.696, 0.315, 0))
		k.mat(STAHL, 0.72, 0.54)
		for z: float in [-0.320, 0.320]:
			k.bolt(Vector3(-0.073 + s * 0.696, 0.521, z), Vector3.UP, 0.015)
	k.mat(DUNKELGRUEN, 0.50, 0.65)
	for i in 5:
		k.box(Vector3(1.142, 0.029, 0.033), 0.007, Vector3(-0.145, 0.5355, -0.262 + i * 0.131))
	k.mat(GELB, 0.36, 0.67)
	k.box(Vector3(0.144, 0.142, 0.017), 0.006, Vector3(0.519, 0.295, -0.389))
	k.mat(DUNKEL, 0.25, 0.74)
	_schrift(k, "!", Vector3(0.519, 0.295, -0.402), 0.097)
	k.mat(EISEN, 0.79, 0.52)
	_scheibe(k, Vector3(0.761, 0.275, -0.081), Vector3.RIGHT, 0.127, 0.073, 16, 0.009)
	k.mat(MESSING, 0.76, 0.55)
	_scheibe(k, Vector3(0.809, 0.275, -0.081), Vector3.RIGHT, 0.095, 0.063, 8, 0.006)
	k.mat(GUMMI, 0.04, 0.82)
	var kabel := PackedVector3Array([
		Vector3(0.827, 0.275, -0.081),
		Vector3(0.875, 0.275, -0.081),
		Vector3(0.906, 0.255, -0.049),
		Vector3(0.912, 0.198, 0.012),
		Vector3(0.906, 0.120, 0.110),
		Vector3(0.892, 0.055, 0.237)
	])
	k.tube(MeshKit.smooth_points(kabel, 3), 0.038, 10)
	k.mat(STAHL, 0.73, 0.55)
	_scheibe(k, Vector3(0.893, 0.065, 0.219), Vector3(0, -0.5, 1), 0.047, 0.035, 12, 0.003)
	k.mat(ROTBRAUN, 0.46, 0.81)
	_schrift(k, "B-48", Vector3(-0.073, 0.485, -0.428), 0.044)


# Laststrebe mit festem Zylinder, blankem Kolben und zwei Querbolzen.

static func _strebenkopf(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.61, 0.63)
	_scheibe(k, Vector3(0, 1.680, 0), Vector3.UP, 0.141, 0.158, 16, 0.012)
	for s: float in [-1, 1]:
		k.push(Vector3(s * 0.099, 1.824, 0), Vector3(0, 90, 0))
		k.mat(GRUEN, 0.56, 0.65)
		k.extrude(PackedVector2Array([
			Vector2(-0.133, -0.151),
			Vector2(0.133, -0.151),
			Vector2(0.144, 0.011),
			Vector2(0.118, 0.094),
			Vector2(0.065, 0.151),
			Vector2(-0.065, 0.151),
			Vector2(-0.118, 0.094),
			Vector2(-0.144, 0.011)
		]), 0.064, 0.010)
		k.pop()
	k.mat(STAHL, 0.80, 0.46)
	_scheibe(k, Vector3(0, 1.863, 0), Vector3.RIGHT, 0.091, 0.350, 16, 0.007)
	k.mat(EISEN, 0.76, 0.55)
	_ring(k, Vector3(0, 1.863, 0), Vector3.RIGHT, 0.137, 0.093, 0.124, 16)
	for s: float in [-1, 1]:
		k.mat(MESSING, 0.73, 0.54)
		_scheibe(k, Vector3(s * 0.151, 1.863, 0), Vector3.RIGHT, 0.110, 0.029, 16, 0.004)
		k.mat(EISEN, 0.79, 0.50)
		_scheibe(k, Vector3(s * 0.182, 1.863, 0), Vector3.RIGHT, 0.069, 0.036, 6, 0.005)


static func _strebe(k: MeshKit) -> void:
	k.mat(GRUEN, 0.56, 0.62)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.681),
		Vector2(0.131, -1.681),
		Vector2(0.158, -1.627),
		Vector2(0.162, -1.535),
		Vector2(0.146, -1.492),
		Vector2(0.146, 0.326),
		Vector2(0.163, 0.358),
		Vector2(0.163, 0.467),
		Vector2(0.129, 0.502),
		Vector2(0, 0.502)
	]), 20)
	k.mat(CHROM, 0.91, 0.26)
	_scheibe(k, Vector3(0, 1.062, 0), Vector3.UP, 0.096, 1.196, 20, 0.008)
	k.mat(EISEN, 0.74, 0.56)
	for y: float in [-1.492, -0.941, 0.287, 0.452]:
		_scheibe(k, Vector3(0, y, 0), Vector3.UP, 0.170, 0.061, 20, 0.009)
	k.mat(GUMMI, 0.04, 0.81)
	_scheibe(k, Vector3(0, 0.516, 0), Vector3.UP, 0.126, 0.043, 20, 0.005)
	k.mat(GELB, 0.48, 0.64)
	for y: float in [-1.293, -1.171, 0.134]:
		_scheibe(k, Vector3(0, y, 0), Vector3.UP, 0.149, 0.058, 20, 0.003)
	k.mat(WEINROT, 0.45, 0.66)
	_scheibe(k, Vector3(0, 1.527, 0), Vector3.UP, 0.116, 0.125, 16, 0.009)
	# Bypassleitung und zwei verpresste Winkelanschluesse.
	k.mat(MESSING, 0.78, 0.51)
	for y: float in [-1.408, 0.211]:
		_scheibe(k, Vector3(0, y, 0.153), Vector3.BACK, 0.036, 0.070, 8, 0.004)
	k.mat(GUMMI, 0.06, 0.83)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0, -1.408, 0.167),
		Vector3(0, -1.376, 0.184),
		Vector3(0, -1.250, 0.185),
		Vector3(0, -0.510, 0.182),
		Vector3(0, 0.113, 0.185),
		Vector3(0, 0.184, 0.182),
		Vector3(0, 0.211, 0.165)
	]), 3), 0.015, 8)
	k.mat(STAHL, 0.77, 0.51)
	for y: float in [-0.943, -0.290]:
		k.box(Vector3(0.065, 0.037, 0.052), 0.008, Vector3(0, y, 0.174))
	_strebenkopf(k)
	k.push(Vector3.ZERO, Vector3(180, 0, 0))
	_strebenkopf(k)
	k.pop()


# Drei radial angeordnete Gelenkarme. Lokales X zeigt von der Nabe weg,
# lokales Z in den Fels. Die Fangzaehne sind keilfoermig geschmiedet.

static func _klaue(k: MeshKit, winkel: float, versatz: float) -> void:
	k.push(Vector3.ZERO, Vector3(0, 0, winkel))
	k.push(Vector3(0, 0, versatz), Vector3(90, 0, 0))
	k.mat(GELB, 0.49, 0.70)
	k.extrude(PackedVector2Array([
		Vector2(0.108, -0.149),
		Vector2(0.195, -0.208),
		Vector2(0.328, -0.199),
		Vector2(0.531, -0.101),
		Vector2(0.642, 0.004),
		Vector2(0.692, 0.139),
		Vector2(0.645, 0.209),
		Vector2(0.558, 0.191),
		Vector2(0.501, 0.088),
		Vector2(0.380, 0.004),
		Vector2(0.209, -0.047),
		Vector2(0.128, -0.061)
	]), 0.142, 0.015)
	k.mat(ROTBRAUN, 0.69, 0.70)
	k.extrude(PackedVector2Array([
		Vector2(0.552, 0.108),
		Vector2(0.674, 0.122),
		Vector2(0.678, 0.259),
		Vector2(0.615, 0.369),
		Vector2(0.508, 0.473),
		Vector2(0.529, 0.326),
		Vector2(0.559, 0.244),
		Vector2(0.514, 0.218)
	]), 0.116, 0.009)
	k.mat(STAHL, 0.82, 0.48)
	k.extrude(PackedVector2Array([
		Vector2(0.559, 0.318),
		Vector2(0.618, 0.352),
		Vector2(0.508, 0.481),
		Vector2(0.515, 0.409)
	]), 0.078, 0.004)
	for s: float in [-1, 1]:
		k.mat(WEINROT, 0.51, 0.68)
		k.push(Vector3(0, 0, s * 0.074))
		k.extrude(PackedVector2Array([
			Vector2(0.247, -0.154),
			Vector2(0.330, -0.145),
			Vector2(0.504, -0.061),
			Vector2(0.559, 0.008),
			Vector2(0.531, 0.035),
			Vector2(0.391, -0.044),
			Vector2(0.251, -0.087)
		]), 0.012, 0.003)
		k.pop()
	k.pop()
	for p: Vector3 in [Vector3(0.199, 0, -0.129 + versatz), Vector3(0.604, 0, 0.153 + versatz)]:
		k.mat(EISEN, 0.77, 0.53)
		_scheibe(k, p, Vector3.UP, 0.082, 0.196, 14, 0.007)
		for s: float in [-1, 1]:
			k.mat(ZINK, 0.76, 0.52)
			_scheibe(k, p + Vector3(0, s * 0.104, 0), Vector3.UP, 0.050, 0.026, 6, 0.004)
	k.mat(CHROM, 0.86, 0.35)
	var a := Vector3(0.163, 0, 0.061)
	var b := Vector3(0.503, 0, 0.122 + versatz)
	_scheibe(k, (a + b) * 0.5, b - a, 0.028, a.distance_to(b), 10, 0.003)
	k.mat(DUNKELGRUEN, 0.58, 0.65)
	_scheibe(k, a.lerp(b, 0.29), b - a, 0.047, a.distance_to(b) * 0.62, 12, 0.005)
	k.pop()


static func _felsanker(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.62, 0.67)
	_scheibe(k, Vector3(0, 0, -0.067), Vector3.BACK, 0.254, 0.218, 12, 0.019)
	k.mat(EISEN, 0.77, 0.55)
	_scheibe(k, Vector3(0, 0, 0.056), Vector3.BACK, 0.211, 0.065, 16, 0.009)
	k.mat(WEINROT, 0.48, 0.71)
	_scheibe(k, Vector3(0, 0, -0.188), Vector3.BACK, 0.216, 0.051, 16, 0.008)
	_klaue(k, 90.0, 0.0)
	_klaue(k, 210.0, -0.016)
	_klaue(k, 330.0, 0.012)
	# Freies Auge in der YZ-Ebene fuer den Bolzen der Stuetzstrebe.
	k.mat(GRUEN, 0.61, 0.65)
	k.box(Vector3(0.129, 0.216, 0.130), 0.026, Vector3(0, 0, -0.236))
	k.mat(GELB, 0.54, 0.61)
	_ring(k, Vector3(0, 0, -0.300), Vector3.RIGHT, 0.144, 0.078, 0.132, 20)
	k.mat(STAHL, 0.83, 0.46)
	_ring(k, Vector3(0, 0, -0.300), Vector3.RIGHT, 0.082, 0.063, 0.153, 16)
	k.mat(ZINK, 0.74, 0.54)
	for i in 3:
		var d := Vector2.from_angle(deg_to_rad(30.0 + i * 120.0)) * 0.174
		k.bolt(Vector3(d.x, d.y, -0.215), Vector3.FORWARD, 0.019)


static func _stutzen(k: MeshKit, y: float, laenge: float) -> void:
	k.push(Vector3(0.321, y, 0.008), Vector3(0, 0, -90))
	k.mat(EISEN, 0.74, 0.60)
	_scheibe(k, Vector3(0, 0.028, 0), Vector3.UP, 0.126, 0.063, 16, 0.008)
	k.mat(MESSING, 0.73, 0.57)
	_scheibe(k, Vector3(0, 0.078, 0), Vector3.UP, 0.106, 0.058, 8, 0.005)
	k.mat(GUMMI, 0.04, 0.84)
	k.lathe(PackedVector2Array([
		Vector2(0.083, 0.093),
		Vector2(0.090, 0.115),
		Vector2(0.078, 0.149),
		Vector2(0.073, laenge),
		Vector2(0.048, laenge),
		Vector2(0.048, 0.093),
		Vector2(0.083, 0.093)
	]), 14)
	k.mat(DUNKEL, 0.53, 0.75)
	_scheibe(k, Vector3(0, laenge - 0.025, 0), Vector3.UP, 0.049, 0.008, 12, 0.001)
	k.mat(STAHL, 0.78, 0.51)
	_scheibe(k, Vector3(0, 0.137, 0), Vector3.UP, 0.085, 0.021, 14, 0.003)
	k.pop()


static func _kabelkasten(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.50, 0.73)
	k.box(Vector3(0.893, 1.100, 0.108), 0.035, Vector3(-0.105, 0, 0.296))
	k.mat(GRUEN, 0.46, 0.68)
	k.box(Vector3(0.858, 1.018, 0.489), 0.055, Vector3(-0.105, 0, 0.018))
	k.mat(GUMMI, 0.03, 0.92)
	k.box(Vector3(0.827, 0.986, 0.030), 0.014, Vector3(-0.105, 0, -0.225))
	k.mat(CREME, 0.37, 0.72)
	k.box(Vector3(0.854, 1.006, 0.062), 0.025, Vector3(-0.105, 0, -0.254))
	k.push(Vector3(-0.105, 0.045, 0))
	k.mat(WEINROT, 0.48, 0.65)
	_ring(k, Vector3(0, 0, -0.298), Vector3.BACK, 0.355, 0.273, 0.054, 28)
	k.mat(GUMMI, 0.04, 0.83)
	_ring(k, Vector3(0, 0, -0.313), Vector3.BACK, 0.279, 0.248, 0.045, 24)
	k.mat(Color("32494a"), 0.44, 0.23)
	_scheibe(k, Vector3(0, 0, -0.305), Vector3.BACK, 0.253, 0.032, 28, 0.008)
	k.mat(Color("58716b"), 0.52, 0.26)
	k.push(Vector3(0, 0, -0.319)).ellipsoid(Vector3(0.243, 0.243, 0.030), 24, 8).pop()
	k.mat(STAHL, 0.79, 0.48)
	for i in 10:
		var d := Vector2.from_angle(i * TAU / 10.0) * 0.316
		k.bolt(Vector3(d.x, d.y, -0.321), Vector3.FORWARD, 0.014)
	k.pop()
	k.mat(EISEN, 0.67, 0.60)
	for x: float in [-0.475, 0.265]:
		for y: float in [-0.444, 0.444]:
			k.bolt(Vector3(x, y, -0.281), Vector3.FORWARD, 0.015)
	k.mat(DUNKELGRUEN, 0.42, 0.70)
	k.box(Vector3(0.444, 0.091, 0.014), 0.006, Vector3(-0.105, -0.399, -0.289))
	k.mat(ELFENBEIN, 0.10, 0.71)
	_schrift(k, "J-03", Vector3(-0.105, -0.399, -0.2965), 0.053)
	_stutzen(k, 0.314, 0.214)
	_stutzen(k, 0.0, 0.229)
	_stutzen(k, -0.314, 0.199)
	_fahne(k, Vector3(-0.474, 0.438, -0.2853), 0.012, 0.179)
	_fahne(k, Vector3(0.265, -0.024, -0.2853), 0.009, 0.156)


# Acht getrennte Peitschen mit konischen Schaeften und gewickelten Federfuessen.

static func _antenne(k: MeshKit, x: float, hoch: float, neigung: float, seitlich: float, nummer: int) -> void:
	k.push(Vector3(x, 0.119, 0))
	k.mat(EISEN, 0.73, 0.61)
	_scheibe(k, Vector3(0, 0.022, 0), Vector3.UP, 0.073, 0.045, 8, 0.004)
	k.mat(GUMMI, 0.05, 0.87)
	_scheibe(k, Vector3(0, 0.063, 0), Vector3.UP, 0.051, 0.056, 10, 0.005)
	k.mat(DUNKEL, 0.55, 0.69)
	_scheibe(k, Vector3(0, 0.130, 0), Vector3.UP, 0.024, 0.118, 8, 0.0)
	var feder := PackedVector3Array()
	for i in 25:
		var t := float(i) / 24.0
		var a := t * TAU * 4.0
		feder.push_back(Vector3(0.036 * cos(a), 0.078 + 0.112 * t, 0.036 * sin(a)))
	k.mat(STAHL, 0.81, 0.48)
	k.tube(feder, 0.008, 5)
	k.mat(MESSING if nummer % 3 == 0 else ZINK, 0.74, 0.52)
	_scheibe(k, Vector3(0, 0.195, 0), Vector3.UP, 0.041, 0.034, 8, 0.003)
	var h := hoch - 0.119
	var p := PackedVector3Array([
		Vector3(0, 0.203, 0),
		Vector3(neigung * 0.08, 0.319, seitlich * 0.1),
		Vector3(neigung * 0.42, h * 0.61, seitlich * 0.5),
		Vector3(neigung * 0.80, h * 0.84, seitlich * 0.8),
		Vector3(neigung, h, seitlich)
	])
	k.mat(DUNKELGRUEN if nummer % 2 == 0 else EISEN, 0.65, 0.58)
	k.tube(p, 0.012, 7, true, PackedFloat32Array([0.020, 0.016, 0.011, 0.0075, 0.005]))
	k.mat(WEINROT if nummer % 3 != 1 else GELB, 0.34, 0.63)
	_scheibe(k, p[2], p[3] - p[1], 0.014, 0.037, 7, 0.0)
	k.pop()


static func _antennenreihe(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.58, 0.71)
	k.box(Vector3(3.0, 0.070, 0.188), 0.013, Vector3(0, 0.084, 0))
	k.mat(HELLGRUEN, 0.46, 0.64)
	k.box(Vector3(2.974, 0.027, 0.219), 0.007, Vector3(0, 0.113, 0))
	k.mat(EISEN, 0.68, 0.65)
	for x: float in [-1.344, 0.0, 1.344]:
		k.box(Vector3(0.182, 0.064, 0.300), 0.009, Vector3(x, 0.032, 0))
	var hoehen := PackedFloat32Array([0.876, 1.116, 1.364, 1.700, 1.448, 1.611, 1.206, 0.997])
	var winkel := PackedFloat32Array([-0.084, -0.041, 0.067, 0.155, 0.094, 0.204, 0.134, 0.104])
	var tiefen := PackedFloat32Array([0.021, -0.028, 0.042, -0.023, 0.051, 0.016, -0.038, 0.039])
	for i in 8:
		_antenne(k, -1.302 + i * 0.372, hoehen[i], winkel[i], tiefen[i], i)


# Kanzel aus sechs Facetten und drei Fensterreihen.
# Die untere Reihe zieht sich zum Boden hin ein.
# Alle Felder und die gesamte Anschlussseite bleiben durchgaengig offen.

static func _erkerfeld(k: MeshKit, a: Vector3, b: Vector3, h: float, farbe: Color, neigung: float) -> void:
	var u := (b - a).normalized()
	var v := Vector3.UP
	var n := u.cross(v).normalized()
	var mitte := (a + b) * 0.5
	var basis := Basis(u, v, n)
	k.push_x(Transform3D(basis, mitte))
	k.push(Vector3.ZERO, Vector3(neigung, 0, 0))
	var w := a.distance_to(b) + 0.009
	var r := minf(0.079, minf(w, h) * 0.22)
	k.mat(farbe, 0.53, 0.70)
	_rahmen(k, w, h, r, 0.036, 0.060, 0.0, 3)
	k.mat(ROTBRAUN, 0.65, 0.76)
	_rahmen(k, w - 0.054, h - 0.054, r - 0.024, 0.012, 0.024, -0.026, 2)
	k.pop()
	k.pop()


static func _erker(k: MeshKit) -> void:
	var pfad := PackedVector3Array([
		Vector3(-0.969, 0, 0.416),
		Vector3(-0.969, 0, -0.030),
		Vector3(-0.653, 0, -0.415),
		Vector3(0, 0, -0.415),
		Vector3(0.653, 0, -0.415),
		Vector3(0.969, 0, -0.030),
		Vector3(0.969, 0, 0.416)
	])
	for i in 6:
		var a := pfad[i]
		var b := pfad[i + 1]
		var normal := (b - a).normalized().cross(Vector3.UP).normalized()
		var farbe := CREME if i == 1 or i == 4 else WEINROT
		_erkerfeld(k, a + Vector3.UP * 0.667, b + Vector3.UP * 0.667, 0.366, farbe, 0.0)
		_erkerfeld(k, a + Vector3.UP * 0.032, b + Vector3.UP * 0.032, 0.922, CREME, 0.0)
		var unten := Vector3.DOWN * 0.632 + normal * 0.041
		_erkerfeld(k, a + unten, b + unten, 0.429, WEINROT, -11.0)
		# Durchgehende Kantprofile schliessen die Facetten an den Knicken.
		var richtung := (b - a).normalized()
		var basis := Basis(richtung, Vector3.UP, normal)
		k.push_x(Transform3D(basis, (a + b) * 0.5))
		k.mat(ROTBRAUN, 0.66, 0.73)
		k.box(Vector3(a.distance_to(b) + 0.021, 0.042, 0.084), 0.007, Vector3(0, 0.827, 0))
		k.mat(WEINROT, 0.54, 0.69)
		k.box(Vector3(a.distance_to(b) + 0.018, 0.043, 0.070), 0.006, Vector3(0, -0.823, 0.078))
		k.pop()
	for i in 7:
		var p := pfad[i]
		k.mat(ROTBRAUN if i % 2 == 0 else WEINROT, 0.62, 0.71)
		k.box(Vector3(0.054, 1.287, 0.054), 0.010, p + Vector3.UP * 0.205)
		var ziel := Vector3(p.x * 0.923, -0.827, p.z + 0.074 * (0.416 - p.z) / 0.831)
		var start := p + Vector3.DOWN * 0.423
		k.mat(WEINROT, 0.60, 0.70)
		k.push_dir((start + ziel) * 0.5, ziel - start)
		k.box(Vector3(0.050, start.distance_to(ziel) + 0.025, 0.050), 0.007)
		k.pop()


# Fenster mit zweistufiger Dichtung und nach oben geschwenktem Wetterschutz.

static func _fenster(k: MeshKit) -> void:
	k.mat(DUNKELGRUEN, 0.55, 0.68)
	_rahmen(k, 1.500, 1.000, 0.152, 0.111, 0.082, 0.069, 6)
	k.mat(CREME, 0.38, 0.70)
	_rahmen(k, 1.475, 0.975, 0.141, 0.095, 0.049, 0.012, 6)
	k.mat(GUMMI, 0.04, 0.87)
	_rahmen(k, 1.312, 0.812, 0.079, 0.034, 0.078, 0.009, 6)
	k.mat(STAHL, 0.74, 0.55)
	_rahmen(k, 1.271, 0.771, 0.064, 0.014, 0.032, -0.028, 5)
	k.mat(EISEN, 0.78, 0.52)
	for s: float in [-1, 1]:
		for x: float in [-0.589, -0.353, -0.118, 0.118, 0.353, 0.589]:
			k.bolt(Vector3(x, s * 0.438, -0.014), Vector3.FORWARD, 0.013)
		for y: float in [-0.324, -0.108, 0.108, 0.324]:
			k.bolt(Vector3(s * 0.686, y, -0.014), Vector3.FORWARD, 0.013)
	for s: float in [-1, 1]:
		k.mat(WEINROT, 0.50, 0.69)
		k.box(Vector3(0.142, 0.061, 0.055), 0.009, Vector3(s * 0.465, 0.446, -0.032))
		k.mat(STAHL, 0.78, 0.49)
		_scheibe(k, Vector3(s * 0.465, 0.456, -0.057), Vector3.RIGHT, 0.026, 0.173, 12, 0.004)
		k.mat(EISEN, 0.73, 0.58)
		var a := Vector3(s * 0.658, 0.283, -0.026)
		var b := Vector3(s * 0.658, 0.444, -0.104)
		_scheibe(k, (a + b) * 0.5, b - a, 0.009, a.distance_to(b), 8, 0.001)
	k.push(Vector3(0, 0.451, -0.075), Vector3(-12, 0, 0))
	k.mat(GRUEN, 0.48, 0.67)
	k.box(Vector3(1.433, 0.027, 0.112), 0.009)
	k.mat(HELLGRUEN, 0.47, 0.66)
	k.box(Vector3(1.448, 0.044, 0.018), 0.006, Vector3(0, -0.009, -0.052))
	k.mat(DUNKELGRUEN, 0.49, 0.70)
	for x: float in [-0.571, -0.286, 0.0, 0.286, 0.571]:
		k.box(Vector3(0.030, 0.013, 0.093), 0.004, Vector3(x, 0.016, 0))
	k.pop()
	_fahne(k, Vector3(-0.688, 0.318, -0.017), 0.012, 0.129)
	_fahne(k, Vector3(0.685, 0.100, -0.017), 0.009, 0.085)


# Runder Arbeitsscheinwerfer mit tiefgezogenem Gehaeuse und Schutzbuegel.

static func _strahler(k: MeshKit) -> void:
	k.mat(EISEN, 0.73, 0.63)
	k.box(Vector3(0.330, 0.040, 0.239), 0.012, Vector3(0, -0.280, 0.085))
	k.mat(STAHL, 0.78, 0.50)
	for x: float in [-0.125, 0.125]:
		for z: float in [0.007, 0.163]:
			k.bolt(Vector3(x, -0.260, z), Vector3.UP, 0.012)
	k.mat(DUNKELGRUEN, 0.58, 0.66)
	_scheibe(k, Vector3(0, -0.233, 0.085), Vector3.UP, 0.087, 0.062, 16, 0.007)
	k.mat(GELB, 0.49, 0.66)
	k.box(Vector3(0.460, 0.040, 0.086), 0.010, Vector3(0, -0.189, 0.049))
	for s: float in [-1, 1]:
		k.push(Vector3(s * 0.216, 0, 0), Vector3(0, 90, 0))
		k.mat(GELB, 0.48, 0.67)
		k.extrude(PackedVector2Array([
			Vector2(-0.092, -0.202),
			Vector2(-0.008, -0.202),
			Vector2(0.022, 0.071),
			Vector2(0.012, 0.109),
			Vector2(-0.035, 0.130),
			Vector2(-0.075, 0.108)
		]), 0.029, 0.006)
		k.pop()
		k.mat(EISEN, 0.77, 0.55)
		_scheibe(k, Vector3(s * 0.214, 0.079, 0.031), Vector3.RIGHT, 0.048, 0.054, 16, 0.005)
		k.mat(ZINK, 0.76, 0.53)
		_scheibe(k, Vector3(s * 0.240, 0.079, 0.031), Vector3.RIGHT, 0.031, 0.020, 6, 0.003)
	k.push(Vector3(0, 0.081, 0), Vector3(-90, 0, 0))
	k.mat(GRUEN, 0.52, 0.65)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.234),
		Vector2(0.083, -0.234),
		Vector2(0.112, -0.218),
		Vector2(0.153, -0.164),
		Vector2(0.182, -0.097),
		Vector2(0.198, -0.031),
		Vector2(0.198, 0.151),
		Vector2(0.207, 0.168),
		Vector2(0.204, 0.191),
		Vector2(0.171, 0.191),
		Vector2(0.164, 0.138),
		Vector2(0.0, 0.138)
	]), 28)
	k.mat(EISEN, 0.71, 0.61)
	for y: float in [-0.130, -0.089, -0.048]:
		var r := 0.188 + (y + 0.130) * 0.225
		_scheibe(k, Vector3(0, y, 0), Vector3.UP, r, 0.015, 24, 0.003)
	k.mat(WEINROT, 0.52, 0.66)
	_ring(k, Vector3(0, 0.190, 0), Vector3.UP, 0.218, 0.168, 0.046, 28)
	k.mat(GUMMI, 0.04, 0.86)
	_ring(k, Vector3(0, 0.207, 0), Vector3.UP, 0.173, 0.157, 0.022, 24)
	k.mat(Color("ffd18a"), 0.11, 0.22, 0.91)
	k.push(Vector3(0, 0.202, 0)).ellipsoid(Vector3(0.160, 0.036, 0.160), 28, 10).pop()
	k.mat(Color("ffe4ac"), 0.12, 0.28, 0.75)
	for r: float in [0.063, 0.112, 0.142]:
		var haut := 0.202 + 0.036 * sqrt(1.0 - pow(r / 0.160, 2.0))
		k.push(Vector3(0, haut, 0)).torus(r, 0.0025, 24, 5).pop()
	k.mat(STAHL, 0.81, 0.46)
	for i in 6:
		var d := Vector2.from_angle(i * TAU / 6.0) * 0.194
		k.bolt(Vector3(d.x, 0.214, d.y), Vector3.UP, 0.010)
	k.pop()


# Emailliertes Nummernschild mit ausgebrochenen Stellen an der Deckschicht.

static func _schild(k: MeshKit) -> void:
	k.mat(ROTBRAUN, 0.68, 0.76)
	k.push(Vector3(0, 0, 0.010))
	k.extrude(MeshKit.round_rect(1.8, 0.5, 0.058, 6), 0.040, 0.008)
	k.pop()
	k.mat(WEINROT, 0.42, 0.62)
	k.push(Vector3(0, 0, -0.011))
	k.extrude(PackedVector2Array([
		Vector2(-0.887, -0.181),
		Vector2(-0.876, -0.209),
		Vector2(-0.850, -0.233),
		Vector2(-0.813, -0.239),
		Vector2(-0.664, -0.239),
		Vector2(-0.651, -0.222),
		Vector2(-0.629, -0.229),
		Vector2(-0.611, -0.215),
		Vector2(-0.584, -0.239),
		Vector2(0.207, -0.239),
		Vector2(0.231, -0.226),
		Vector2(0.252, -0.236),
		Vector2(0.814, -0.239),
		Vector2(0.851, -0.227),
		Vector2(0.878, -0.203),
		Vector2(0.888, -0.172),
		Vector2(0.888, 0.078),
		Vector2(0.868, 0.098),
		Vector2(0.876, 0.120),
		Vector2(0.866, 0.135),
		Vector2(0.888, 0.154),
		Vector2(0.882, 0.191),
		Vector2(0.861, 0.221),
		Vector2(0.824, 0.239),
		Vector2(0.624, 0.239),
		Vector2(0.604, 0.219),
		Vector2(0.590, 0.227),
		Vector2(0.561, 0.214),
		Vector2(0.544, 0.239),
		Vector2(-0.821, 0.239),
		Vector2(-0.854, 0.226),
		Vector2(-0.879, 0.201),
		Vector2(-0.887, 0.164),
		Vector2(-0.887, -0.041),
		Vector2(-0.870, -0.054),
		Vector2(-0.874, -0.077),
		Vector2(-0.887, -0.085)
	]), 0.016, 0.002)
	k.pop()
	k.mat(ELFENBEIN, 0.17, 0.54)
	_rahmen(k, 1.693, 0.403, 0.047, 0.010, 0.006, -0.020, 6)
	k.mat(ELFENBEIN, 0.13, 0.53)
	_schrift(k, "CREW 1-8", Vector3(0, 0, -0.025), 0.213)
	for x: float in [-0.795, 0.795]:
		for y: float in [-0.147, 0.147]:
			k.mat(EISEN, 0.81, 0.55)
			_scheibe(k, Vector3(x, y, -0.022), Vector3.FORWARD, 0.026, 0.008, 12, 0.001)
			k.mat(ZINK, 0.79, 0.48)
			_scheibe(k, Vector3(x, y, -0.027), Vector3.FORWARD, 0.017, 0.006, 6, 0.001)
	k.mat(ROST, 0.27, 0.86)
	_fahne(k, Vector3(-0.795, 0.130, -0.024), 0.009, 0.112)
	_fahne(k, Vector3(0.794, 0.129, -0.024), 0.007, 0.064)

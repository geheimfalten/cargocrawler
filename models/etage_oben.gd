extends RefCounted

const GRUEN := Color("516455")
const HELLGRUEN := Color("75816a")
const OLIV := Color("484f36")
const DUNKELGRUEN := Color("303e35")
const CREME := Color("d3c9ac")
const ELFENBEIN := Color("e1d9bf")
const WEINROT := Color("813d39")
const ROT := Color("ad4234")
const GELB := Color("d8a43c")
const STAHL := Color("89928e")
const ALU := Color("b0b4a9")
const EISEN := Color("414a49")
const GUMMI := Color("222728")
const SCHWARZ := Color("141a1b")
const ROST := Color("87492e")
const BRAUN := Color("694b36")
const PAPIER := Color("d9cea7")
const GLAS := Color("344b47")
const PHOSPHOR := Color("79b686")
const WARM := Color("ffe4ac")
const TUCH := Color("a99b78")
const BLAU := Color("405b61")
const SPIEGEL := Color("9eafaa")
const FLECK := Color("738480")
const POLSTER := Color("53635d")
const NAHT := Color("8b927c")


static func ids() -> PackedStringArray:
	return [
		"o_leiter", "o_waschplatz", "o_dusche", "o_toilette",
		"o_waschmaschine", "o_vorratsregal", "o_sofa",
		"o_kistentisch", "o_kicker", "o_fernrohr"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ONE
	match id:
		"o_leiter":
			_leiter(k)
			mass = Vector3(0.62, 2.7, 0.22)
		"o_waschplatz":
			_waschplatz(k)
			mass = Vector3(1.5, 1.9, 0.5)
		"o_dusche":
			_dusche(k)
			mass = Vector3(0.95, 2.15, 0.95)
		"o_toilette":
			_toilette(k)
			mass = Vector3(0.6, 1.0, 0.75)
		"o_waschmaschine":
			_waschmaschine(k)
			mass = Vector3(0.7, 0.95, 0.7)
		"o_vorratsregal":
			_vorratsregal(k)
			mass = Vector3(1.8, 2.0, 0.5)
		"o_sofa":
			_sofa(k)
			mass = Vector3(2.0, 0.85, 0.9)
		"o_kistentisch":
			_kistentisch(k)
			mass = Vector3(1.1, 0.42, 0.65)
		"o_kicker":
			_kicker(k)
			mass = Vector3(1.4, 0.92, 0.8)
		"o_fernrohr":
			_fernrohr(k)
			mass = Vector3(0.8, 1.4, 1.2)
		_:
			return k.recenter()
	# Beschlaege, Griffe und offene Tueren zaehlen zum Aussenmass.
	var fertig := MeshKit.new()
	var faktor: Vector3 = mass / k.aabb().size
	fertig.add_kit(k, Transform3D(Basis.from_scale(faktor), Vector3.ZERO))
	return fertig.recenter()


# Gemeinsame Beschlaege und geschlossene Formteile.

static func _blech(k: MeshKit, farbe: Color, pos: Vector3, groesse: Vector3, fase := 0.005) -> void:
	k.mat(farbe, 0.38, 0.54).box(groesse, fase, pos)


static func _stab(k: MeshKit, farbe: Color, a: Vector3, b: Vector3, r: float, seiten := 10) -> void:
	k.mat(farbe, 0.68, 0.4).push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), seiten, minf(0.002, r * 0.18)).pop()


static func _rohr(k: MeshKit, farbe: Color, punkte: PackedVector3Array, r: float, metall := 0.55) -> void:
	k.mat(farbe, metall, 0.48).tube(MeshKit.smooth_points(punkte, 3), r, 8, true)


static func _scheibe(k: MeshKit, farbe: Color, pos: Vector3, achse: Vector3, r: float, h: float, seiten := 16) -> void:
	k.mat(farbe, 0.58, 0.42).push_dir(pos, achse).cyl(r, h, seiten, minf(0.003, h * 0.2)).pop()


static func _ring(k: MeshKit, farbe: Color, pos: Vector3, achse: Vector3, aussen: float, innen: float, dicke: float, seg := 20) -> void:
	var h := dicke * 0.5
	var b := minf(0.004, minf(dicke * 0.22, (aussen - innen) * 0.28))
	k.mat(farbe, 0.48, 0.46).push_dir(pos, achse)
	k.lathe(PackedVector2Array([
		Vector2(innen, -h), Vector2(aussen - b, -h),
		Vector2(aussen, -h + b), Vector2(aussen, h - b),
		Vector2(aussen - b, h), Vector2(innen + b, h),
		Vector2(innen, h - b), Vector2(innen, -h)
	]), seg).pop()


static func _griff(k: MeshKit, pos: Vector3, breite: float, tiefe: float, r: float, farbe: Color) -> void:
	var w := breite * 0.5
	k.push(pos)
	_rohr(k, farbe, PackedVector3Array([
		Vector3(-w, 0, 0.006), Vector3(-w, 0, -tiefe * 0.65),
		Vector3(-w + r * 1.8, 0, -tiefe),
		Vector3(w - r * 1.8, 0, -tiefe),
		Vector3(w, 0, -tiefe * 0.65), Vector3(w, 0, 0.006)
	]), r)
	k.pop()


static func _schrauben(k: MeshKit, pos: Vector3, breite: float, hoehe: float, r := 0.008) -> void:
	k.mat(ALU, 0.8, 0.37)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.bolt(pos + Vector3(sx * breite * 0.5, sy * hoehe * 0.5, 0), Vector3.FORWARD, r)


static func _rahmen(k: MeshKit, farbe: Color, pos: Vector3, w: float, h: float, rand: float, tiefe: float, radius: float) -> void:
	k.mat(farbe, 0.46, 0.49).push(pos)
	k.frame(
		MeshKit.round_rect(w, h, radius, 3),
		MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, maxf(0.004, radius - rand), 3),
		tiefe
	).pop()


static func _platte(k: MeshKit, farbe: Color, pos: Vector3, w: float, h: float, dicke: float, radius: float) -> void:
	k.mat(farbe, 0.32, 0.57).push(pos)
	k.extrude(MeshKit.round_rect(w, h, radius, 3), dicke, minf(0.004, dicke * 0.2)).pop()


# Leiter mit gedoppelten Wandlaschen und zwei improvisierten Griffwicklungen.

static func _leiter(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 0.272
		_blech(k, GRUEN, Vector3(x, 1.35, -0.069), Vector3(0.064, 2.7, 0.082), 0.012)
		_blech(k, HELLGRUEN, Vector3(x, 1.35, -0.11), Vector3(0.032, 2.57, 0.009), 0.003)
		for y: float in [0.038, 2.662]:
			_blech(k, GELB, Vector3(x, y, -0.069), Vector3(0.071, 0.076, 0.088), 0.01)
		for y: float in [0.20, 1.35, 2.50]:
			_blech(k, EISEN, Vector3(x, y, 0.012), Vector3(0.045, 0.074, 0.158), 0.008)
			_blech(k, STAHL, Vector3(x, y, 0.088), Vector3(0.076, 0.152, 0.018), 0.005)
			k.mat(ALU, 0.8, 0.4)
			for dy: float in [-0.052, 0.052]:
				k.bolt(Vector3(x, y + dy, 0.08), Vector3.FORWARD, 0.009)
	for i: int in range(8):
		var y := 0.235 + i * 0.318
		_stab(k, STAHL, Vector3(-0.264, y, -0.074), Vector3(0.264, y, -0.074), 0.023, 12)
		for s: float in [-1.0, 1.0]:
			_scheibe(k, EISEN, Vector3(s * 0.23, y, -0.074), Vector3.RIGHT, 0.031, 0.033, 10)
		if i == 2 or i == 6:
			var stoff := TUCH if i == 2 else WEINROT
			k.push(Vector3(-0.044 if i == 2 else 0.042, y, -0.074))
			k.mat(stoff, 0.0, 0.97).push_dir(Vector3.ZERO, Vector3.RIGHT).cyl(0.027, 0.286, 12, 0.004).pop()
			for j: int in range(7):
				k.push(Vector3(-0.12 + j * 0.04, 0, 0), Vector3(0, 8, 83))
				k.mat(stoff.lightened(0.075 if j % 2 == 0 else 0.025), 0.0, 0.96)
				k.cyl(0.029, 0.034, 10, 0.002).pop()
			k.push(Vector3(0.126, -0.041, -0.012), Vector3(-16, 0, -13))
			k.mat(stoff, 0.0, 0.96).extrude(PackedVector2Array([
				Vector2(-0.017, 0.032), Vector2(0.017, 0.032),
				Vector2(0.012, -0.04), Vector2(0.002, -0.031),
				Vector2(-0.012, -0.046)
			]), 0.008, 0.001).pop()
			k.pop()
		else:
			k.mat(GUMMI, 0.05, 0.88)
			k.push_dir(Vector3(0, y, -0.074), Vector3.RIGHT).cyl(0.026, 0.35, 12, 0.003).pop()
			for j: int in range(5):
				_blech(k, EISEN, Vector3(-0.14 + j * 0.07, y + 0.025, -0.074), Vector3(0.012, 0.006, 0.021), 0.002)


# Geschlossene Blechschale mit eingezogenem Boden und umgelegtem Rand.

static func _becken(k: MeshKit, farbe: Color) -> void:
	k.mat(farbe, 0.74, 0.32)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.154), Vector2(0.112, -0.154),
		Vector2(0.155, -0.138), Vector2(0.195, -0.105),
		Vector2(0.226, -0.031), Vector2(0.232, -0.008),
		Vector2(0.249, -0.007), Vector2(0.252, 0.006),
		Vector2(0.242, 0.014), Vector2(0.22, 0.012),
		Vector2(0.212, -0.025), Vector2(0.182, -0.095),
		Vector2(0.144, -0.125), Vector2(0.105, -0.138),
		Vector2(0, -0.138)
	]), 24)
	_scheibe(k, EISEN, Vector3(0, -0.133, 0), Vector3.UP, 0.046, 0.012)
	_scheibe(k, SCHWARZ, Vector3(0, -0.125, 0), Vector3.UP, 0.028, 0.008, 12)
	for i: int in range(3):
		_blech(k, ALU, Vector3((i - 1) * 0.012, -0.12, 0), Vector3(0.004, 0.004, 0.044), 0.001)


static func _waschplatz(k: MeshKit) -> void:
	_blech(k, GRUEN, Vector3(0, 0.95, 0.216), Vector3(1.5, 1.9, 0.047), 0.018)
	for x: float in [-0.69, 0.0, 0.69]:
		_blech(k, EISEN, Vector3(x, 0.95, 0.235), Vector3(0.048, 1.83, 0.03), 0.006)
	_blech(k, CREME, Vector3(0, 0.39, 0.108), Vector3(1.39, 0.71, 0.19), 0.024)
	_blech(k, DUNKELGRUEN, Vector3(0, 0.075, 0.09), Vector3(1.42, 0.105, 0.225), 0.012)
	_blech(k, EISEN, Vector3(0, 0.772, 0.108), Vector3(1.48, 0.125, 0.19), 0.012)
	_blech(k, CREME, Vector3(0, 0.893, 0.148), Vector3(1.46, 0.145, 0.102), 0.012)
	_blech(k, HELLGRUEN, Vector3(0, 1.837, 0.139), Vector3(1.48, 0.112, 0.164), 0.016)
	_blech(k, GUMMI, Vector3(0, 1.781, 0.101), Vector3(1.32, 0.028, 0.078), 0.007)
	k.mat(WARM, 0.06, 0.37, 0.13).box(Vector3(1.23, 0.019, 0.048), 0.005, Vector3(0, 1.765, 0.095))
	for s: float in [-1.0, 1.0]:
		var x := s * 0.35
		_platte(k, HELLGRUEN, Vector3(x, 0.405, 0.008), 0.646, 0.579, 0.029, 0.035)
		_rahmen(k, EISEN, Vector3(x, 0.405, -0.007), 0.59, 0.521, 0.013, 0.012, 0.031)
		_griff(k, Vector3(x, 0.604, -0.006), 0.142, 0.033, 0.009, ALU)
		_platte(k, GUMMI, Vector3(x, 1.383, 0.178), 0.658, 0.759, 0.043, 0.044)
		k.mat(SPIEGEL, 0.88, 0.19).push(Vector3(x, 1.383, 0.153))
		k.extrude(MeshKit.round_rect(0.623, 0.726, 0.033, 4), 0.014, 0.003).pop()
		_rahmen(k, ALU, Vector3(x, 1.383, 0.145), 0.659, 0.76, 0.021, 0.025, 0.04)
		# Entsilberte Inseln an den unteren Spiegelkanten.
		for j: int in range(4):
			var px := x + s * (0.255 - j * 0.047)
			var py := 1.068 + 0.017 * float((j * 3 + 1) % 4)
			k.push(Vector3(px, py, 0.144), Vector3(0, 0, 17.0 * j))
			k.mat(FLECK if j % 2 == 0 else STAHL, 0.45, 0.76)
			k.extrude(PackedVector2Array([
				Vector2(-0.025, -0.007), Vector2(-0.015, 0.012),
				Vector2(-0.004, 0.009), Vector2(0.004, 0.024),
				Vector2(0.022, 0.014), Vector2(0.026, -0.005),
				Vector2(0.007, -0.017)
			]), 0.006, 0.0008).pop()
		k.push(Vector3(x, 0.816, -0.051), Vector3.ZERO, Vector3(1.16, 1, 0.79))
		_becken(k, ALU)
		k.pop()
		_stab(k, STAHL, Vector3(x, 0.669, -0.051), Vector3(x, 0.542, -0.051), 0.036)
		_rohr(k, EISEN, PackedVector3Array([
			Vector3(x, 0.58, -0.051), Vector3(x, 0.517, -0.051),
			Vector3(x, 0.49, -0.025), Vector3(x, 0.49, 0.059)
		]), 0.028)
		# Die Rueckhaube umschliesst die Absaugung und bleibt vorn offen.
		k.push(Vector3(x, 0.824, 0.078))
		k.mat(CREME, 0.36, 0.47).extrude(PackedVector2Array([
			Vector2(-0.283, -0.028), Vector2(-0.283, 0.122),
			Vector2(-0.238, 0.205), Vector2(-0.151, 0.251),
			Vector2(0.151, 0.251), Vector2(0.238, 0.205),
			Vector2(0.283, 0.122), Vector2(0.283, -0.028),
			Vector2(0.253, -0.028), Vector2(0.253, 0.113),
			Vector2(0.214, 0.179), Vector2(0.141, 0.221),
			Vector2(-0.141, 0.221), Vector2(-0.214, 0.179),
			Vector2(-0.253, 0.113), Vector2(-0.253, -0.028)
		]), 0.214, 0.005).pop()
		_blech(k, EISEN, Vector3(x, 1.038, -0.011), Vector3(0.248, 0.022, 0.062), 0.005)
		for j: int in range(5):
			_blech(k, SCHWARZ, Vector3(x - 0.084 + j * 0.042, 1.027, -0.014), Vector3(0.019, 0.009, 0.04), 0.002)
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(x, 0.904, 0.118), Vector3(x, 0.915, 0.03),
			Vector3(x, 0.932, -0.027), Vector3(x, 0.898, -0.058)
		]), 0.013)
		_scheibe(k, BLAU if s < 0 else ROT, Vector3(x + 0.116, 0.888, 0.09), Vector3.FORWARD, 0.026, 0.04, 12)
		for q: float in [-1.0, 1.0]:
			_rohr(k, ALU, PackedVector3Array([
				Vector3(x + q * 0.152, 0.746, 0.08),
				Vector3(x + q * 0.152, 0.696, -0.037),
				Vector3(x + q * 0.152, 0.728, -0.154)
			]), 0.013)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.715
		_blech(k, EISEN, Vector3(x, 1.224, 0.172), Vector3(0.056, 0.114, 0.026), 0.007)
		_rohr(k, ALU, PackedVector3Array([
			Vector3(x, 1.223, 0.172), Vector3(x, 1.189, 0.115),
			Vector3(x, 1.197, 0.083), Vector3(x, 1.234, 0.076)
		]), 0.011)


# Faltiger Vorhang aus einzeln geschlossenen, aneinanderliegenden Bahnen.

static func _vorhang(k: MeshKit) -> void:
	var laengen: Array[float] = [1.73, 1.76, 1.72, 1.745, 1.68, 1.66, 1.51, 1.57, 1.29, 1.38, 1.03, 0.96, 0.58, 0.67, 0.31]
	for i: int in range(14):
		var x0 := -0.403 + i * 0.033
		var x1 := x0 + 0.033
		var z0 := -0.379 + (0.024 if i % 2 == 0 else -0.024)
		var z1 := -0.379 + (-0.024 if i % 2 == 0 else 0.024)
		var a := Vector3(x0, 2.014, z0)
		var b := Vector3(x1, 2.014, z1)
		var c := Vector3(x1 + 0.014 * sin(i + 1.0), 2.014 - laengen[i + 1], z1 + 0.022 * sin((i + 1) * 0.7))
		var d := Vector3(x0 + 0.014 * sin(float(i)), 2.014 - laengen[i], z0 + 0.022 * sin(i * 0.7))
		var off := Vector3(0, 0, 0.007)
		var punkte := PackedVector3Array([a, b, c, d, a + off, b + off, c + off, d + off])
		var flaechen := PackedInt32Array([
			0, 2, 1, 0, 3, 2, 4, 5, 6, 4, 6, 7,
			0, 1, 5, 0, 5, 4, 1, 2, 6, 1, 6, 5,
			2, 3, 7, 2, 7, 6, 3, 0, 4, 3, 4, 7
		])
		k.mat(CREME if i % 3 != 0 else TUCH, 0.04, 0.89).raw(punkte, flaechen, 24.0)
		var dir := b - a
		k.push((a + b) * 0.5 + Vector3(0, -0.063, 0.002), Vector3(0, -rad_to_deg(atan2(dir.z, dir.x)), 0))
		k.mat(GRUEN, 0.0, 0.89).box(Vector3(dir.length() + 0.003, 0.073, 0.014), 0.002).pop()
	for i: int in range(8):
		var x := -0.403 + i * 0.066
		k.mat(ALU, 0.7, 0.37).push(Vector3(x, 2.038, -0.366), Vector3(0, 0, 90))
		k.torus(0.036, 0.005, 12, 5).pop()
		_blech(k, GRUEN, Vector3(x, 2.005, -0.361), Vector3(0.022, 0.041, 0.018), 0.004)
	# Die letzten beiden Aufhaenger tragen nur noch Fetzen.
	for x: float in [0.208, 0.354]:
		k.mat(STAHL, 0.65, 0.42).push(Vector3(x, 2.038, -0.366), Vector3(0, 0, 90))
		k.torus(0.036, 0.005, 12, 5).pop()
		k.push(Vector3(x, 1.985, -0.363))
		k.mat(TUCH, 0.0, 0.94).extrude(PackedVector2Array([
			Vector2(-0.025, 0.029), Vector2(0.022, 0.029),
			Vector2(0.015, -0.073), Vector2(-0.002, -0.039),
			Vector2(-0.019, -0.061)
		]), 0.012, 0.002).pop()


static func _dusche(k: MeshKit) -> void:
	_blech(k, EISEN, Vector3(0, 0.056, 0), Vector3(0.95, 0.112, 0.95), 0.024)
	_blech(k, STAHL, Vector3(0, 0.118, 0), Vector3(0.869, 0.035, 0.867), 0.012)
	k.push(Vector3(0, 0.144, 0), Vector3(90, 0, 0))
	_rahmen(k, CREME, Vector3.ZERO, 0.941, 0.941, 0.055, 0.077, 0.063)
	k.pop()
	for i: int in range(9):
		var x := -0.32 + i * 0.08
		for s: float in [-1.0, 1.0]:
			_blech(k, GUMMI, Vector3(x, 0.139, s * 0.233), Vector3(0.026, 0.012, 0.315), 0.005)
	_scheibe(k, EISEN, Vector3(0, 0.139, 0), Vector3.UP, 0.078, 0.015)
	for i: int in range(5):
		_blech(k, ALU, Vector3((i - 2) * 0.024, 0.148, 0), Vector3(0.009, 0.008, 0.101), 0.002)
	_blech(k, CREME, Vector3(0, 1.105, 0.439), Vector3(0.928, 2.01, 0.063), 0.018)
	for s: float in [-1.0, 1.0]:
		_blech(k, CREME, Vector3(s * 0.443, 1.107, 0.014), Vector3(0.057, 2.014, 0.866), 0.012)
		for z: float in [-0.414, 0.415]:
			_blech(k, GRUEN, Vector3(s * 0.439, 1.107, z), Vector3(0.071, 2.046, 0.074), 0.012)
		for y: float in [0.282, 1.813]:
			_blech(k, HELLGRUEN, Vector3(s * 0.47, y, 0.013), Vector3(0.01, 0.059, 0.805), 0.004)
		_blech(k, ALU, Vector3(s * 0.405, 1.07, 0.175), Vector3(0.028, 1.633, 0.034), 0.006)
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(s * 0.426, 1.163, 0.162),
			Vector3(s * 0.356, 1.163, 0.132),
			Vector3(s * 0.353, 1.163, -0.113),
			Vector3(s * 0.425, 1.163, -0.139)
		]), 0.018)
	_blech(k, GRUEN, Vector3(0, 2.105, 0.007), Vector3(0.95, 0.09, 0.936), 0.018)
	_blech(k, EISEN, Vector3(0, 2.053, 0.05), Vector3(0.795, 0.033, 0.686), 0.012)
	_stab(k, ALU, Vector3(-0.441, 2.067, -0.366), Vector3(0.441, 2.067, -0.366), 0.014, 12)
	_blech(k, HELLGRUEN, Vector3(0, 1.28, 0.39), Vector3(0.296, 1.385, 0.065), 0.022)
	_platte(k, EISEN, Vector3(0, 1.094, 0.348), 0.258, 0.215, 0.036, 0.029)
	for s: float in [-1.0, 1.0]:
		_scheibe(k, ALU, Vector3(s * 0.063, 1.113, 0.318), Vector3.FORWARD, 0.044, 0.046, 12)
		_scheibe(k, ROT if s > 0 else BLAU, Vector3(s * 0.063, 1.113, 0.293), Vector3.FORWARD, 0.027, 0.012, 12)
	_rohr(k, STAHL, PackedVector3Array([
		Vector3(0, 1.175, 0.365), Vector3(0, 1.768, 0.321),
		Vector3(0, 1.893, 0.265), Vector3(0, 1.925, 0.058),
		Vector3(0, 1.883, -0.011)
	]), 0.018)
	k.push(Vector3(0, 1.862, -0.014), Vector3(-12, 0, 0))
	k.mat(ALU, 0.75, 0.36).cyl(0.112, 0.064, 20, 0.005, 0.043)
	_scheibe(k, GUMMI, Vector3(0, -0.032, 0), Vector3.UP, 0.097, 0.012, 20)
	for i: int in range(10):
		var a := TAU * i / 10.0
		_scheibe(k, STAHL, Vector3(cos(a) * 0.067, -0.039, sin(a) * 0.067), Vector3.UP, 0.008, 0.009, 6)
	k.pop()
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(0.085, 1.018, 0.342), Vector3(0.165, 0.686, 0.294),
		Vector3(0.287, 0.509, 0.273), Vector3(0.351, 0.648, 0.285),
		Vector3(0.327, 1.285, 0.299), Vector3(0.297, 1.424, 0.33)
	]), 0.015, 0.05)
	_blech(k, EISEN, Vector3(0.299, 1.427, 0.37), Vector3(0.063, 0.139, 0.087), 0.012)
	_stab(k, ALU, Vector3(0.297, 1.41, 0.321), Vector3(0.273, 1.57, 0.267), 0.026)
	for x: float in [-0.308, 0.308]:
		_blech(k, EISEN, Vector3(x, 1.11, 0.469), Vector3(0.048, 1.888, 0.012), 0.004)
	_vorhang(k)


static func _toilette(k: MeshKit) -> void:
	_blech(k, DUNKELGRUEN, Vector3(0, 0.055, 0.012), Vector3(0.557, 0.11, 0.67), 0.024)
	_blech(k, GRUEN, Vector3(0, 0.49, 0.269), Vector3(0.545, 0.925, 0.199), 0.033)
	_blech(k, CREME, Vector3(0, 0.883, 0.252), Vector3(0.558, 0.212, 0.225), 0.027)
	_platte(k, EISEN, Vector3(0, 0.872, 0.133), 0.422, 0.129, 0.026, 0.024)
	_scheibe(k, ROT, Vector3(-0.135, 0.875, 0.106), Vector3.FORWARD, 0.036, 0.035, 12)
	_scheibe(k, GELB, Vector3(-0.044, 0.875, 0.108), Vector3.FORWARD, 0.025, 0.03, 12)
	_blech(k, GUMMI, Vector3(0.098, 0.874, 0.114), Vector3(0.141, 0.055, 0.018), 0.005)
	k.mat(PHOSPHOR, 0.1, 0.4, 0.16).box(Vector3(0.067, 0.012, 0.007), 0.002, Vector3(0.082, 0.874, 0.102))
	k.push(Vector3(0, 0, -0.064), Vector3.ZERO, Vector3(1, 1, 1.22))
	k.mat(CREME, 0.35, 0.42).lathe(PackedVector2Array([
		Vector2(0, 0.082), Vector2(0.173, 0.082),
		Vector2(0.189, 0.11), Vector2(0.161, 0.204),
		Vector2(0.167, 0.285), Vector2(0.219, 0.388),
		Vector2(0.237, 0.422), Vector2(0.237, 0.451),
		Vector2(0.219, 0.465), Vector2(0.175, 0.465),
		Vector2(0.17, 0.435), Vector2(0.142, 0.385),
		Vector2(0.091, 0.322), Vector2(0.068, 0.275),
		Vector2(0, 0.275)
	]), 24)
	_ring(k, GUMMI, Vector3(0, 0.478, 0), Vector3.UP, 0.233, 0.157, 0.045, 28)
	_ring(k, STAHL, Vector3(0, 0.291, 0), Vector3.UP, 0.079, 0.049, 0.028, 16)
	_scheibe(k, SCHWARZ, Vector3(0, 0.284, 0), Vector3.UP, 0.056, 0.017, 16)
	k.pop()
	for s: float in [-1.0, 1.0]:
		var x := s * 0.263
		_blech(k, STAHL, Vector3(x, 0.615, 0.17), Vector3(0.052, 0.218, 0.102), 0.012)
		_scheibe(k, EISEN, Vector3(x, 0.66, 0.126), Vector3.RIGHT, 0.055, 0.061, 12)
		_rohr(k, ALU, PackedVector3Array([
			Vector3(x, 0.66, 0.148), Vector3(x, 0.698, 0.073),
			Vector3(x, 0.694, -0.187), Vector3(x, 0.668, -0.267),
			Vector3(x, 0.603, -0.274), Vector3(x, 0.577, -0.211),
			Vector3(x, 0.574, 0.142)
		]), 0.017)
		_stab(k, GUMMI, Vector3(x, 0.697, 0.024), Vector3(x, 0.694, -0.18), 0.023, 12)
		_blech(k, EISEN, Vector3(s * 0.183, 0.116, -0.291), Vector3(0.143, 0.052, 0.15), 0.012)
		for j: int in range(3):
			_blech(k, GUMMI, Vector3(s * 0.183, 0.144, -0.335 + j * 0.042), Vector3(0.126, 0.013, 0.018), 0.004)
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(0.123, 0.724, 0.183), Vector3(0.208, 0.676, 0.063),
		Vector3(0.229, 0.461, 0.01), Vector3(0.257, 0.292, -0.126),
		Vector3(0.244, 0.194, -0.232), Vector3(0.183, 0.211, -0.32),
		Vector3(0.149, 0.347, -0.319), Vector3(0.149, 0.402, -0.272)
	]), 0.021, 0.02)
	_stab(k, GELB, Vector3(0.149, 0.359, -0.309), Vector3(0.149, 0.435, -0.26), 0.032)
	_blech(k, EISEN, Vector3(0.146, 0.399, -0.252), Vector3(0.088, 0.067, 0.063), 0.012)
	_platte(k, HELLGRUEN, Vector3(0, 0.443, 0.368), 0.451, 0.64, 0.018, 0.027)
	for j: int in range(5):
		_blech(k, EISEN, Vector3(0, 0.258 + j * 0.042, 0.381), Vector3(0.32, 0.018, 0.017), 0.004)
	_scheibe(k, STAHL, Vector3(-0.111, 0.63, 0.382), Vector3.BACK, 0.059, 0.037)
	_scheibe(k, GUMMI, Vector3(-0.111, 0.63, 0.402), Vector3.BACK, 0.041, 0.015)


static func _waschmaschine(k: MeshKit) -> void:
	# Die Front ist ein echter Rahmen. Dahinter liegt die offene Trommel.
	_blech(k, EISEN, Vector3(0, 0.088, 0.096), Vector3(0.676, 0.113, 0.474), 0.016)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.091, 0.286]:
			_scheibe(k, GUMMI, Vector3(s * 0.272, 0.029, z), Vector3.UP, 0.041, 0.058, 10)
		_blech(k, CREME, Vector3(s * 0.327, 0.511, 0.096), Vector3(0.046, 0.827, 0.482), 0.01)
		_blech(k, HELLGRUEN, Vector3(s * 0.348, 0.492, 0.092), Vector3(0.013, 0.689, 0.348), 0.005)
		for z: float in [-0.054, 0.226]:
			_blech(k, GRUEN, Vector3(s * 0.354, 0.496, z), Vector3(0.012, 0.596, 0.026), 0.004)
	_blech(k, GRUEN, Vector3(0, 0.51, 0.316), Vector3(0.655, 0.812, 0.041), 0.012)
	_blech(k, CREME, Vector3(0, 0.917, 0.092), Vector3(0.7, 0.066, 0.5), 0.014)
	_blech(k, GRUEN, Vector3(0, 0.819, 0.087), Vector3(0.67, 0.153, 0.477), 0.012)
	k.push(Vector3(0, 0.437, -0.136))
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	for i: int in range(32):
		var a := TAU * i / 32.0
		var d := Vector2.from_angle(a)
		var f := minf(0.329 / maxf(absf(d.x), 0.0001), 0.312 / maxf(absf(d.y), 0.0001))
		aussen.push_back(d * f)
		innen.push_back(d * 0.208)
	k.mat(CREME, 0.39, 0.49).frame(aussen, innen, 0.041)
	k.pop()
	k.push_dir(Vector3(0, 0.437, -0.137), Vector3.BACK)
	k.mat(STAHL, 0.79, 0.34).lathe(PackedVector2Array([
		Vector2(0.201, 0), Vector2(0.224, 0),
		Vector2(0.248, 0.069), Vector2(0.248, 0.343),
		Vector2(0.229, 0.384), Vector2(0, 0.384),
		Vector2(0, 0.364), Vector2(0.216, 0.364),
		Vector2(0.229, 0.341), Vector2(0.229, 0.078),
		Vector2(0.197, 0.024), Vector2(0.201, 0)
	]), 24)
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 120 * i, 0))
		_blech(k, ALU, Vector3(0.218, 0.212, 0), Vector3(0.036, 0.237, 0.047), 0.012)
		for j: int in range(4):
			_blech(k, EISEN, Vector3(0.199, 0.137 + j * 0.049, 0), Vector3(0.007, 0.016, 0.021), 0.002)
		k.pop()
	_scheibe(k, EISEN, Vector3(0, 0.36, 0), Vector3.UP, 0.075, 0.023, 16)
	_scheibe(k, ALU, Vector3(0, 0.342, 0), Vector3.UP, 0.041, 0.024, 10)
	k.pop()
	_ring(k, EISEN, Vector3(0, 0.437, -0.158), Vector3.FORWARD, 0.255, 0.199, 0.036, 28)
	_ring(k, GUMMI, Vector3(0, 0.437, -0.179), Vector3.FORWARD, 0.222, 0.183, 0.038, 28)
	_blech(k, STAHL, Vector3(-0.246, 0.437, -0.187), Vector3(0.082, 0.187, 0.071), 0.012)
	_stab(k, EISEN, Vector3(-0.249, 0.321, -0.212), Vector3(-0.249, 0.553, -0.212), 0.025)
	k.push(Vector3(-0.249, 0.437, -0.212), Vector3(0, 40, 0))
	_blech(k, ALU, Vector3(0.032, 0, 0), Vector3(0.097, 0.126, 0.042), 0.009)
	_ring(k, GRUEN, Vector3(0.242, 0, 0), Vector3.FORWARD, 0.248, 0.181, 0.054, 28)
	_ring(k, ALU, Vector3(0.242, 0, -0.029), Vector3.FORWARD, 0.224, 0.17, 0.024, 28)
	k.mat(GLAS, 0.44, 0.16).push_dir(Vector3(0.242, 0, 0), Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.023), Vector2(0.148, -0.023),
		Vector2(0.183, -0.016), Vector2(0.186, 0.009),
		Vector2(0.149, 0.052), Vector2(0.125, 0.065),
		Vector2(0, 0.065)
	]), 24).pop()
	_blech(k, GUMMI, Vector3(0.455, 0, -0.044), Vector3(0.05, 0.163, 0.055), 0.016)
	_blech(k, GELB, Vector3(0.455, 0.045, -0.073), Vector3(0.032, 0.026, 0.014), 0.004)
	k.pop()
	_platte(k, EISEN, Vector3(0, 0.82, -0.159), 0.641, 0.128, 0.026, 0.018)
	_platte(k, CREME, Vector3(-0.19, 0.82, -0.176), 0.217, 0.096, 0.023, 0.012)
	_griff(k, Vector3(-0.19, 0.822, -0.186), 0.127, 0.024, 0.008, EISEN)
	_scheibe(k, STAHL, Vector3(0.02, 0.821, -0.188), Vector3.FORWARD, 0.049, 0.047, 16)
	_blech(k, GUMMI, Vector3(0.02, 0.845, -0.214), Vector3(0.009, 0.033, 0.01), 0.002)
	_blech(k, SCHWARZ, Vector3(0.153, 0.826, -0.175), Vector3(0.129, 0.062, 0.019), 0.006)
	for j: int in range(3):
		k.mat(PHOSPHOR, 0.05, 0.35, 0.15).box(Vector3(0.018, 0.025, 0.006), 0.002, Vector3(0.114 + j * 0.036, 0.826, -0.187))
	_scheibe(k, ROT, Vector3(0.266, 0.821, -0.183), Vector3.FORWARD, 0.029, 0.032, 12)
	for j: int in range(6):
		_blech(k, GUMMI, Vector3(-0.196 + j * 0.052, 0.087, -0.146), Vector3(0.033, 0.046, 0.016), 0.004)
	_platte(k, HELLGRUEN, Vector3(0, 0.49, 0.34), 0.561, 0.644, 0.025, 0.035)
	for j: int in range(5):
		_blech(k, EISEN, Vector3(0, 0.335 + j * 0.043, 0.356), Vector3(0.361, 0.02, 0.021), 0.005)
	for x: float in [-0.18, 0.18]:
		_scheibe(k, STAHL, Vector3(x, 0.725, 0.363), Vector3.BACK, 0.038, 0.05, 12)
		_scheibe(k, GUMMI, Vector3(x, 0.725, 0.391), Vector3.BACK, 0.024, 0.017, 10)


# Vorratsbehaelter mit Falzdeckeln, Trageoeffnungen und gerafften Saecken.

static func _dose(k: MeshKit, pos: Vector3, farbe: Color, h: float) -> void:
	k.push(pos)
	k.mat(STAHL, 0.75, 0.42).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.066, 0),
		Vector2(0.07, 0.006), Vector2(0.066, 0.013),
		Vector2(0.066, h - 0.013), Vector2(0.07, h - 0.007),
		Vector2(0.07, h), Vector2(0.061, h),
		Vector2(0.058, h - 0.005), Vector2(0, h - 0.005)
	]), 12)
	k.mat(farbe, 0.12, 0.79).push(Vector3(0, h * 0.5, 0)).cyl(0.0675, h * 0.69, 12, 0.001).pop()
	_blech(k, PAPIER, Vector3(0, h * 0.52, -0.066), Vector3(0.067, h * 0.31, 0.007), 0.002)
	_blech(k, EISEN, Vector3(-0.008, h * 0.54, -0.07), Vector3(0.035, 0.009, 0.004), 0.001)
	k.pop()


static func _kanister(k: MeshKit, pos: Vector3, farbe: Color) -> void:
	k.push(pos)
	_blech(k, farbe, Vector3(0, 0.135, 0), Vector3(0.238, 0.27, 0.27), 0.026)
	_blech(k, farbe, Vector3(0, 0.259, 0), Vector3(0.206, 0.058, 0.24), 0.018)
	_rahmen(k, farbe, Vector3(-0.031, 0.308, 0), 0.143, 0.092, 0.022, 0.071, 0.031)
	_scheibe(k, GUMMI, Vector3(0.071, 0.289, -0.064), Vector3.UP, 0.035, 0.029, 10)
	_scheibe(k, GELB, Vector3(0.071, 0.307, -0.064), Vector3.UP, 0.036, 0.025, 10)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.136, -0.135), Vector3(0, 0, s * 42))
		_blech(k, farbe.lightened(0.065), Vector3.ZERO, Vector3(0.026, 0.226, 0.015), 0.004)
		k.pop()
		_blech(k, EISEN, Vector3(0, 0.135 + s * 0.105, 0.131), Vector3(0.176, 0.024, 0.016), 0.004)
	_blech(k, PAPIER, Vector3(0, 0.138, -0.146), Vector3(0.089, 0.061, 0.01), 0.003)
	k.pop()


static func _sack(k: MeshKit, pos: Vector3, farbe: Color, winkel: float) -> void:
	k.push(pos, Vector3(0, winkel, 0), Vector3(1.09, 1, 0.83))
	k.mat(farbe, 0.0, 0.98).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.123, 0),
		Vector2(0.15, 0.028), Vector2(0.162, 0.092),
		Vector2(0.145, 0.179), Vector2(0.151, 0.225),
		Vector2(0.114, 0.286), Vector2(0.065, 0.309),
		Vector2(0.047, 0.335), Vector2(0.069, 0.369),
		Vector2(0.038, 0.38), Vector2(0, 0.369)
	]), 12, 49.0)
	_scheibe(k, WEINROT, Vector3(0, 0.333, 0), Vector3.UP, 0.054, 0.019, 10)
	k.mat(BRAUN, 0.0, 0.95).tube(PackedVector3Array([
		Vector3(0, 0.012, -0.12), Vector3(0, 0.089, -0.162),
		Vector3(0.009, 0.179, -0.145), Vector3(0.012, 0.225, -0.151),
		Vector3(0, 0.286, -0.114), Vector3(0, 0.33, -0.049)
	]), 0.0045, 6)
	k.pop()


static func _vorratsregal(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			var x := s * 0.866
			var z := q * 0.213
			_blech(k, GRUEN, Vector3(x, 1, z), Vector3(0.058, 2, 0.055), 0.009)
			_blech(k, HELLGRUEN, Vector3(x - s * 0.029, 1, z), Vector3(0.016, 1.941, 0.079), 0.004)
			_blech(k, EISEN, Vector3(x, 0.027, z), Vector3(0.068, 0.054, 0.073), 0.007)
			if q < 0:
				for j: int in range(11):
					_blech(k, DUNKELGRUEN, Vector3(x, 0.151 + j * 0.166, -0.242), Vector3(0.017, 0.036, 0.008), 0.003)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 1.011, 0.222 + s * 0.007), Vector3(0, 0, s * 42.5))
		_blech(k, EISEN, Vector3.ZERO, Vector3(0.041, 2.47, 0.016), 0.004)
		k.pop()
	_scheibe(k, ALU, Vector3(0, 1.011, 0.238), Vector3.BACK, 0.043, 0.021, 10)
	for y: float in [0.088, 0.552, 1.016, 1.48, 1.944]:
		_blech(k, STAHL, Vector3(0, y, 0), Vector3(1.744, 0.039, 0.445), 0.007)
		for q: float in [-1.0, 1.0]:
			_blech(k, GRUEN, Vector3(0, y - 0.012, q * 0.21), Vector3(1.762, 0.064, 0.032), 0.005)
		_blech(k, GELB, Vector3(-0.671, y - 0.012, -0.23), Vector3(0.192, 0.039, 0.012), 0.003)
		for s: float in [-1.0, 1.0]:
			_blech(k, EISEN, Vector3(s * 0.847, y, 0), Vector3(0.043, 0.06, 0.444), 0.005)
	for i: int in range(3):
		_kanister(k, Vector3(-0.67 + i * 0.268, 0.106, -0.021), OLIV if i != 1 else HELLGRUEN)
	_sack(k, Vector3(0.51, 0.106, 0.008), TUCH, -12)
	_sack(k, Vector3(-0.616, 0.57, 0.015), PAPIER, 17)
	_sack(k, Vector3(-0.255, 0.57, -0.007), TUCH, -9)
	for i: int in range(4):
		_dose(k, Vector3(0.174 + i * 0.15, 0.57, -0.08), WEINROT if i < 2 else GRUEN, 0.202)
	for i: int in range(3):
		_dose(k, Vector3(-0.701 + i * 0.15, 1.034, 0.055), BLAU if i == 1 else OLIV, 0.224)
	_kanister(k, Vector3(0.59, 1.034, 0.018), WEINROT)
	_sack(k, Vector3(0.202, 1.498, 0.006), TUCH, 8)
	_sack(k, Vector3(0.591, 1.498, -0.003), PAPIER, -14)
	for i: int in range(4):
		var y := 0.298 + i * 0.464
		if i == 2:
			# Ein aus der Schnalle gerissener Gurt haengt schraeg herunter.
			k.push(Vector3(-0.438, y - 0.086, -0.235), Vector3(0, 0, -12))
			k.mat(BRAUN, 0.0, 0.94).box(Vector3(0.89, 0.047, 0.012), 0.004).pop()
			_blech(k, STAHL, Vector3(-0.005, y - 0.179, -0.235), Vector3(0.066, 0.063, 0.024), 0.005)
			k.push(Vector3(0.742, y - 0.07, -0.235), Vector3(0, 0, 32))
			k.mat(BRAUN, 0.0, 0.94).box(Vector3(0.292, 0.047, 0.012), 0.004).pop()
		else:
			k.mat(BRAUN if i != 1 else WEINROT, 0.0, 0.94)
			k.box(Vector3(1.728, 0.052, 0.014), 0.004, Vector3(0, y, -0.234))
			_rahmen(k, ALU, Vector3(-0.184 + i * 0.112, y, -0.24), 0.106, 0.079, 0.013, 0.02, 0.017)
			_blech(k, EISEN, Vector3(-0.184 + i * 0.112, y, -0.246), Vector3(0.022, 0.068, 0.015), 0.004)


# Polster aus seitlich extrudierten Profilen und durchhaengenden Sitzflaechen.

static func _sitz(k: MeshKit, x: float, farbe: Color, senke: float) -> void:
	k.push(Vector3(x, 0, 0))
	_blech(k, EISEN, Vector3(0, 0.215, 0.018), Vector3(0.581, 0.095, 0.668), 0.019)
	k.push(Vector3(0, 0, -0.087))
	k.mat(farbe, 0.0, 0.91).extrude(PackedVector2Array([
		Vector2(-0.286, 0.263), Vector2(-0.287, 0.352),
		Vector2(-0.262, 0.402), Vector2(-0.207, 0.419),
		Vector2(-0.106, 0.403 - senke * 0.55),
		Vector2(0.018, 0.396 - senke),
		Vector2(0.157, 0.409 - senke * 0.45),
		Vector2(0.237, 0.419), Vector2(0.28, 0.388),
		Vector2(0.288, 0.284), Vector2(0.253, 0.248),
		Vector2(-0.247, 0.244)
	]), 0.655, 0.017, 48.0)
	k.pop()
	k.mat(NAHT, 0.0, 0.97).tube(PackedVector3Array([
		Vector3(-0.273, 0.36, -0.414), Vector3(-0.232, 0.394, -0.415),
		Vector3(-0.126, 0.389 - senke * 0.5, -0.415),
		Vector3(0, 0.381 - senke, -0.415),
		Vector3(0.158, 0.393 - senke * 0.45, -0.415),
		Vector3(0.233, 0.397, -0.415), Vector3(0.275, 0.365, -0.414)
	]), 0.004, 6)
	k.push(Vector3(0, 0.56, 0.289), Vector3(13, 0, 0))
	_platte(k, EISEN, Vector3(0, 0.012, 0.082), 0.586, 0.548, 0.069, 0.052)
	k.mat(farbe, 0.0, 0.93).push(Vector3(0, 0.018, 0))
	k.extrude(MeshKit.round_rect(0.562, 0.516, 0.083, 4), 0.161, 0.029, 42.0).pop()
	for s: float in [-1.0, 1.0]:
		k.mat(farbe.lightened(0.05), 0.0, 0.92)
		k.push(Vector3(s * 0.218, 0.012, -0.075))
		k.extrude(MeshKit.round_rect(0.091, 0.436, 0.042, 3), 0.064, 0.015).pop()
		_blech(k, GRUEN, Vector3(s * 0.221, -0.022, 0.117), Vector3(0.036, 0.383, 0.019), 0.006)
	for j: int in range(3):
		k.mat(DUNKELGRUEN, 0.0, 0.92).box(Vector3(0.335, 0.009, 0.012), 0.003, Vector3(0, -0.116 + j * 0.088, -0.081))
	k.mat(farbe.lightened(0.08), 0.0, 0.88).push(Vector3(0, 0.202, -0.078))
	k.extrude(MeshKit.round_rect(0.349, 0.139, 0.044, 3), 0.071, 0.017).pop()
	_platte(k, GRUEN, Vector3(0, 0.028, 0.122), 0.353, 0.223, 0.018, 0.024)
	_griff(k, Vector3.ZERO, 0.001, 0.001, 0.0006, EISEN)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_scheibe(k, STAHL, Vector3(s * 0.276, 0.294, 0.203), Vector3.RIGHT, 0.053, 0.032, 12)
	k.pop()


static func _decke(k: MeshKit, x: float, farbe: Color, breite: float) -> void:
	# Profil von der Ruecklehne ueber die Sitzkante bis zum losen Saum.
	k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
	k.mat(farbe, 0.0, 0.98).extrude(PackedVector2Array([
		Vector2(-0.326, 0.821), Vector2(-0.212, 0.839),
		Vector2(-0.148, 0.794), Vector2(-0.114, 0.623),
		Vector2(-0.074, 0.444), Vector2(-0.015, 0.413),
		Vector2(0.201, 0.395), Vector2(0.366, 0.42),
		Vector2(0.425, 0.398), Vector2(0.449, 0.315),
		Vector2(0.442, 0.172), Vector2(0.429, 0.142),
		Vector2(0.413, 0.151), Vector2(0.42, 0.302),
		Vector2(0.397, 0.372), Vector2(0.357, 0.389),
		Vector2(0.195, 0.366), Vector2(-0.023, 0.384),
		Vector2(-0.105, 0.418), Vector2(-0.145, 0.61),
		Vector2(-0.179, 0.776), Vector2(-0.22, 0.807),
		Vector2(-0.319, 0.791)
	]), breite, 0.006, 48.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		var dx := x + s * (breite * 0.5 - 0.029)
		k.mat(TUCH, 0.0, 0.97).tube(PackedVector3Array([
			Vector3(dx, 0.827, 0.287), Vector3(dx, 0.84, 0.213),
			Vector3(dx, 0.797, 0.147), Vector3(dx, 0.621, 0.11),
			Vector3(dx, 0.446, 0.069), Vector3(dx, 0.415, 0.009),
			Vector3(dx, 0.398, -0.2), Vector3(dx, 0.423, -0.365),
			Vector3(dx, 0.4, -0.427), Vector3(dx, 0.313, -0.451),
			Vector3(dx, 0.172, -0.445)
		]), 0.005, 6)
	for i: int in range(7):
		var dx := x - breite * 0.42 + i * breite * 0.14
		k.mat(farbe, 0.0, 0.99).tube(PackedVector3Array([
			Vector3(dx, 0.164, -0.433),
			Vector3(dx + 0.004, 0.134, -0.436),
			Vector3(dx - 0.004, 0.109 + 0.009 * (i % 3), -0.43)
		]), 0.005, 5)


static func _sofa(k: MeshKit) -> void:
	for z: float in [-0.256, 0.25]:
		_blech(k, GRUEN, Vector3(0, 0.164, z), Vector3(1.928, 0.085, 0.075), 0.012)
		for x: float in [-0.809, 0.809]:
			_blech(k, EISEN, Vector3(x, 0.083, z), Vector3(0.101, 0.166, 0.121), 0.014)
			_blech(k, GUMMI, Vector3(x, 0.017, z), Vector3(0.136, 0.034, 0.158), 0.008)
	_sitz(k, -0.606, POLSTER, 0.028)
	_sitz(k, 0, DUNKELGRUEN, 0.069)
	_sitz(k, 0.606, POLSTER, 0.041)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.945
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(x, 0.151, -0.252), Vector3(x, 0.435, -0.297),
			Vector3(x, 0.527, -0.243), Vector3(x, 0.527, 0.194),
			Vector3(x, 0.431, 0.257), Vector3(x, 0.151, 0.25)
		]), 0.026)
		k.mat(GUMMI, 0.03, 0.8).box(Vector3(0.11, 0.068, 0.514), 0.022, Vector3(x, 0.536, -0.024))
		_blech(k, GELB, Vector3(x, 0.527, -0.283), Vector3(0.075, 0.032, 0.013), 0.005)
	_decke(k, -0.622, WEINROT, 0.405)
	# Verbliebene Beckengurte zwischen den umgebauten Sitzen.
	for x: float in [-0.307, 0.305]:
		k.push(Vector3(x, 0.403, -0.038), Vector3(0, 17, 0))
		k.mat(BRAUN, 0.0, 0.93).box(Vector3(0.047, 0.017, 0.34), 0.005)
		_blech(k, ALU, Vector3(0, 0.005, -0.156), Vector3(0.071, 0.031, 0.071), 0.006)
		_blech(k, ROT, Vector3(0, 0.023, -0.156), Vector3(0.046, 0.012, 0.039), 0.003)
		k.pop()


static func _transportkiste(k: MeshKit, x: float, farbe: Color) -> void:
	k.push(Vector3(x, 0, 0))
	_blech(k, farbe, Vector3(0, 0.181, 0), Vector3(0.508, 0.324, 0.573), 0.029)
	_blech(k, DUNKELGRUEN, Vector3(0, 0.302, 0), Vector3(0.521, 0.027, 0.585), 0.008)
	_blech(k, farbe.lightened(0.09), Vector3(0, 0.337, 0), Vector3(0.527, 0.062, 0.593), 0.014)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_blech(k, EISEN, Vector3(sx * 0.232, 0.049, sz * 0.261), Vector3(0.065, 0.098, 0.078), 0.012)
			_blech(k, STAHL, Vector3(sx * 0.232, 0.323, sz * 0.267), Vector3(0.067, 0.091, 0.071), 0.008)
			_blech(k, farbe.lightened(0.11), Vector3(sx * 0.204, 0.183, sz * 0.286), Vector3(0.033, 0.215, 0.018), 0.005)
		_blech(k, EISEN, Vector3(sx * 0.253, 0.182, 0), Vector3(0.016, 0.151, 0.273), 0.006)
		k.push(Vector3(sx * 0.263, 0.197, 0), Vector3(0, -sx * 90, 0))
		_griff(k, Vector3.ZERO, 0.164, 0.031, 0.011, STAHL)
		k.pop()
	for sz: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, sz * 0.286), Vector3(0, 180 if sz > 0 else 0, 0))
		_rahmen(k, farbe.lightened(0.12), Vector3(0, 0.174, -0.005), 0.338, 0.177, 0.015, 0.018, 0.024)
		for sx: float in [-1.0, 1.0]:
			_blech(k, EISEN, Vector3(sx * 0.138, 0.286, -0.014), Vector3(0.06, 0.106, 0.026), 0.006)
			_blech(k, ALU, Vector3(sx * 0.138, 0.281, -0.033), Vector3(0.036, 0.062, 0.021), 0.005)
			_stab(k, STAHL, Vector3(sx * 0.138 - 0.023, 0.311, -0.039), Vector3(sx * 0.138 + 0.023, 0.311, -0.039), 0.007, 8)
		_blech(k, PAPIER, Vector3(-0.025, 0.172, -0.011), Vector3(0.183, 0.081, 0.017), 0.004)
		for j: int in range(3):
			_blech(k, EISEN, Vector3(-0.054 + 0.012 * j, 0.19 - j * 0.018, -0.022), Vector3(0.089 - j * 0.011, 0.007, 0.006), 0.001)
		k.pop()
	k.pop()


static func _kistentisch(k: MeshKit) -> void:
	_transportkiste(k, -0.269, GRUEN)
	_transportkiste(k, 0.269, OLIV)
	_blech(k, EISEN, Vector3(0, 0.371, 0), Vector3(1.077, 0.027, 0.626), 0.009)
	_blech(k, CREME, Vector3(0, 0.398, 0), Vector3(1.1, 0.044, 0.65), 0.014)
	for z: float in [-0.313, 0.313]:
		_blech(k, ALU, Vector3(0, 0.398, z), Vector3(1.086, 0.039, 0.027), 0.007)
	for x: float in [-0.487, 0.487]:
		for z: float in [-0.26, 0.26]:
			k.mat(STAHL, 0.78, 0.37).bolt(Vector3(x, 0.417, z), Vector3.UP, 0.011)
	# Zwei flache eingelassene Halteringe fuer Becher in Mikroschwerkraft.
	for x: float in [-0.365, 0.342]:
		_ring(k, GUMMI, Vector3(x, 0.422, 0.159), Vector3.UP, 0.065, 0.052, 0.012, 16)


# Der Kicker benutzt acht querliegende Stangen. Die Spieler bestehen aus
# Sechskantkoepfen, eingeklemmten Muttern und flachgeschlagenen Fuessen.

static func _kickerfigur(k: MeshKit, pos: Vector3, farbe: Color, winkel: float) -> void:
	k.push(pos, Vector3(0, 0, winkel))
	k.mat(STAHL, 0.8, 0.42).tube(PackedVector3Array([
		Vector3(0, -0.075, 0), Vector3(0, 0.054, 0)
	]), 0.012, 6)
	k.mat(farbe, 0.3, 0.53).push(Vector3(0, 0.051, 0)).cyl(0.026, 0.023, 6, 0.002).pop()
	k.mat(farbe, 0.4, 0.51).push(Vector3(0, -0.013, 0)).cyl(0.025, 0.043, 6, 0.002).pop()
	_blech(k, EISEN, Vector3(0, -0.068, 0), Vector3(0.029, 0.035, 0.044), 0.004)
	k.pop()


static func _kicker(k: MeshKit) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * 0.56
			var z := sz * 0.223
			k.push(Vector3(x, 0.359, z), Vector3(sz * 4, 0, -sx * 5))
			_blech(k, GRUEN, Vector3.ZERO, Vector3(0.083, 0.721, 0.076), 0.009)
			_blech(k, EISEN, Vector3(0, -0.326, 0), Vector3(0.104, 0.073, 0.095), 0.011)
			_blech(k, STAHL, Vector3(0, 0.28, 0), Vector3(0.098, 0.135, 0.089), 0.009)
			k.pop()
		_blech(k, EISEN, Vector3(sx * 0.558, 0.255, 0), Vector3(0.058, 0.068, 0.522), 0.007)
	_blech(k, GRUEN, Vector3(0, 0.268, 0), Vector3(1.151, 0.048, 0.062), 0.007)
	_blech(k, EISEN, Vector3(0, 0.648, 0), Vector3(1.388, 0.115, 0.576), 0.017)
	_blech(k, DUNKELGRUEN, Vector3(0, 0.714, 0), Vector3(1.314, 0.039, 0.533), 0.006)
	_blech(k, CREME, Vector3(0, 0.735, 0), Vector3(0.009, 0.006, 0.51), 0.001)
	_ring(k, CREME, Vector3(0, 0.736, 0), Vector3.UP, 0.109, 0.101, 0.006, 20)
	for sx: float in [-1.0, 1.0]:
		_blech(k, CREME, Vector3(sx * 0.493, 0.735, 0), Vector3(0.009, 0.006, 0.32), 0.001)
		for sz: float in [-1.0, 1.0]:
			_blech(k, CREME, Vector3(sx * 0.566, 0.735, sz * 0.16), Vector3(0.15, 0.006, 0.009), 0.001)
			_blech(k, GRUEN, Vector3(sx * 0.665, 0.797, sz * 0.189), Vector3(0.07, 0.209, 0.199), 0.011)
		_blech(k, ALU, Vector3(sx * 0.665, 0.878, 0), Vector3(0.071, 0.047, 0.57), 0.007)
		_blech(k, SCHWARZ, Vector3(sx * 0.685, 0.774, 0), Vector3(0.028, 0.144, 0.195), 0.006)
		_blech(k, EISEN, Vector3(sx * 0.666, 0.685, 0), Vector3(0.063, 0.044, 0.224), 0.008)
		_stab(k, STAHL, Vector3(sx * 0.657, 0.92, -0.158), Vector3(sx * 0.657, 0.92, 0.158), 0.007, 8)
		for sz: float in [-1.0, 1.0]:
			_blech(k, EISEN, Vector3(sx * 0.657, 0.907, sz * 0.155), Vector3(0.035, 0.046, 0.019), 0.004)
		for j: int in range(5):
			_scheibe(k, ROT if sx < 0 else GELB, Vector3(sx * 0.657, 0.92, -0.116 + j * 0.039, ), Vector3.BACK, 0.016, 0.024, 8)
	for s: float in [-1.0, 1.0]:
		_blech(k, GRUEN, Vector3(0, 0.786, s * 0.275), Vector3(1.337, 0.224, 0.04), 0.009)
		_blech(k, ALU, Vector3(0, 0.895, s * 0.275), Vector3(1.354, 0.023, 0.051), 0.006)
		_blech(k, GELB if s < 0 else WEINROT, Vector3(0, 0.692, s * 0.296), Vector3(1.245, 0.037, 0.013), 0.003)
		_blech(k, GUMMI, Vector3(0.374 * s, 0.642, s * 0.294), Vector3(0.211, 0.069, 0.024), 0.009)
		_blech(k, ALU, Vector3(0.374 * s, 0.61, s * 0.309), Vector3(0.23, 0.021, 0.055), 0.004)
	var anzahl: Array[int] = [1, 2, 3, 5, 5, 3, 2, 1]
	var team: Array[int] = [-1, -1, 1, -1, 1, -1, 1, 1]
	var winkel: Array[float] = [0, -12, 9, -5, 19, -14, 6, 0]
	for i: int in range(8):
		var x := -0.546 + i * 0.156
		var s := float(team[i])
		var farbe := ROT if s < 0 else GELB
		k.mat(ALU, 0.82, 0.32).tube(PackedVector3Array([
			Vector3(x, 0.826, -0.322), Vector3(x, 0.826, 0.322)
		]), 0.009, 8)
		for q: float in [-1.0, 1.0]:
			k.mat(EISEN, 0.5, 0.48).tube(PackedVector3Array([
				Vector3(x, 0.826, q * 0.254), Vector3(x, 0.826, q * 0.31)
			]), 0.023, 8)
		k.mat(GUMMI, 0.04, 0.85).push_dir(Vector3(x, 0.826, s * 0.353), Vector3.BACK)
		k.cyl(0.024, 0.094, 10, 0.004).pop()
		_scheibe(k, farbe, Vector3(x, 0.826, s * 0.393), Vector3.BACK, 0.025, 0.014, 8)
		var n := anzahl[i]
		var abstand := 0.4 / float(n) if n > 1 else 0.0
		for j: int in range(n):
			var z := (j - (n - 1) * 0.5) * abstand
			_kickerfigur(k, Vector3(x, 0.826, z), farbe, winkel[i])
	k.mat(ELFENBEIN, 0.0, 0.78).push(Vector3(0.113, 0.755, -0.128)).sphere(0.022, 12, 7).pop()


# Schweres Fernrohr. Lokales +Y des Tubus zeigt in Beobachtungsrichtung -Z.

static func _fernrohr(k: MeshKit) -> void:
	k.mat(GRUEN, 0.58, 0.48).lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.308, 0),
		Vector2(0.327, 0.015), Vector2(0.327, 0.051),
		Vector2(0.306, 0.068), Vector2(0.217, 0.068),
		Vector2(0.176, 0.114), Vector2(0.131, 0.162),
		Vector2(0.131, 0.226), Vector2(0, 0.226)
	]), 24)
	for i: int in range(8):
		var a := TAU * i / 8.0
		k.mat(ALU, 0.79, 0.39).bolt(Vector3(cos(a) * 0.271, 0.066, sin(a) * 0.271), Vector3.UP, 0.016)
	_scheibe(k, EISEN, Vector3(0, 0.208, 0), Vector3.UP, 0.158, 0.084, 20)
	_scheibe(k, STAHL, Vector3(0, 0.456, 0), Vector3.UP, 0.108, 0.478, 20)
	for i: int in range(6):
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		_blech(k, GRUEN, Vector3(0, 0.436, 0.107), Vector3(0.036, 0.353, 0.023), 0.006)
		k.pop()
	_scheibe(k, DUNKELGRUEN, Vector3(0, 0.664, 0), Vector3.UP, 0.152, 0.121, 20)
	_scheibe(k, GELB, Vector3(0, 0.712, 0), Vector3.UP, 0.158, 0.024, 20)
	_scheibe(k, EISEN, Vector3(0, 0.757, 0), Vector3.UP, 0.211, 0.072, 24)
	_scheibe(k, GRUEN, Vector3(0, 0.807, 0), Vector3.UP, 0.218, 0.061, 24)
	_blech(k, GRUEN, Vector3(0, 0.843, 0), Vector3(0.591, 0.103, 0.231), 0.022)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.268
		k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
		k.mat(GRUEN, 0.53, 0.49).extrude(PackedVector2Array([
			Vector2(-0.119, 0.814), Vector2(0.119, 0.814),
			Vector2(0.138, 1.075), Vector2(0.119, 1.17),
			Vector2(0.073, 1.218), Vector2(-0.073, 1.218),
			Vector2(-0.122, 1.172), Vector2(-0.138, 1.08)
		]), 0.073, 0.012).pop()
		_scheibe(k, EISEN, Vector3(s * 0.27, 1.103, 0), Vector3.RIGHT, 0.102, 0.145, 20)
		_scheibe(k, STAHL, Vector3(s * 0.339, 1.103, 0), Vector3.RIGHT, 0.077, 0.037, 16)
		_scheibe(k, GRUEN, Vector3(s * 0.358, 1.103, 0), Vector3.RIGHT, 0.055, 0.029, 12)
		k.mat(ALU, 0.8, 0.34).bolt(Vector3(s * 0.372, 1.103, 0), Vector3(s, 0, 0), 0.022)
		_blech(k, HELLGRUEN, Vector3(s * 0.303, 0.933, 0), Vector3(0.021, 0.148, 0.117), 0.007)
	# Feststellrad am rechten Lager.
	k.push_dir(Vector3(0.386, 1.103, 0), Vector3.RIGHT)
	k.mat(WEINROT, 0.3, 0.57).torus(0.091, 0.012, 20, 6)
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 60 * i, 0))
		_blech(k, WEINROT, Vector3.ZERO, Vector3(0.181, 0.015, 0.018), 0.004)
		k.pop()
	k.pop()
	k.push(Vector3(0, 1.103, 0), Vector3(-90, 0, 0))
	k.mat(CREME, 0.45, 0.46).lathe(PackedVector2Array([
		Vector2(0, -0.382), Vector2(0.104, -0.382),
		Vector2(0.131, -0.354), Vector2(0.161, -0.267),
		Vector2(0.174, -0.215), Vector2(0.174, 0.245),
		Vector2(0.185, 0.296), Vector2(0.196, 0.321),
		Vector2(0.196, 0.433), Vector2(0.185, 0.455),
		Vector2(0.163, 0.455), Vector2(0.151, 0.42),
		Vector2(0, 0.42)
	]), 28)
	for y: float in [-0.214, 0.194]:
		_ring(k, GRUEN, Vector3(0, y, 0), Vector3.UP, 0.195, 0.168, 0.073, 24)
		for s: float in [-1.0, 1.0]:
			_blech(k, EISEN, Vector3(s * 0.185, y, 0), Vector3(0.054, 0.087, 0.073), 0.009)
			k.mat(ALU, 0.78, 0.38).bolt(Vector3(s * 0.211, y, 0), Vector3(s, 0, 0), 0.012)
	for s: float in [-1.0, 1.0]:
		_blech(k, EISEN, Vector3(s * 0.196, -0.009, 0), Vector3(0.028, 0.45, 0.066), 0.006)
		_scheibe(k, STAHL, Vector3(s * 0.217, 0, 0), Vector3.RIGHT, 0.074, 0.061, 16)
	# Gegenlichtblende mit innenliegendem Objektiv und abgesetzter Fassung.
	_ring(k, DUNKELGRUEN, Vector3(0, 0.474, 0), Vector3.UP, 0.211, 0.176, 0.185, 28)
	_ring(k, EISEN, Vector3(0, 0.562, 0), Vector3.UP, 0.219, 0.173, 0.033, 28)
	k.mat(GLAS, 0.62, 0.13).push(Vector3(0, 0.446, 0)).ellipsoid(Vector3(0.179, 0.031, 0.179), 24, 8).pop()
	_ring(k, GUMMI, Vector3(0, 0.463, 0), Vector3.UP, 0.181, 0.157, 0.027, 24)
	# Fokussiertrieb und abgestufte Augenmuschel.
	_scheibe(k, EISEN, Vector3(0, -0.387, 0), Vector3.UP, 0.115, 0.069, 20)
	_scheibe(k, STAHL, Vector3(0, -0.439, 0), Vector3.UP, 0.077, 0.106, 20)
	_scheibe(k, GUMMI, Vector3(0, -0.483, 0), Vector3.UP, 0.087, 0.063, 20)
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		_blech(k, EISEN, Vector3(0, -0.482, 0.086), Vector3(0.012, 0.053, 0.009), 0.002)
		k.pop()
	_scheibe(k, ALU, Vector3(0, -0.534, 0), Vector3.UP, 0.061, 0.064, 16)
	k.mat(GUMMI, 0.03, 0.87).lathe(PackedVector2Array([
		Vector2(0.039, -0.62), Vector2(0.066, -0.62),
		Vector2(0.075, -0.61), Vector2(0.071, -0.592),
		Vector2(0.059, -0.574), Vector2(0.059, -0.553),
		Vector2(0.044, -0.548), Vector2(0.038, -0.564),
		Vector2(0.039, -0.62)
	]), 20)
	_scheibe(k, GLAS, Vector3(0, -0.57, 0), Vector3.UP, 0.043, 0.018, 16)
	# Abgegriffener, unregelmaessig zusammengedrueckter Gummiwulst.
	k.mat(Color("514e43"), 0.05, 0.91).tube(PackedVector3Array([
		Vector3(-0.058, -0.619, 0.01),
		Vector3(-0.05, -0.621, 0.029),
		Vector3(-0.029, -0.622, 0.049),
		Vector3(0.001, -0.621, 0.057),
		Vector3(0.028, -0.619, 0.05)
	]), 0.006, 7)
	_scheibe(k, EISEN, Vector3(0.116, -0.347, 0), Vector3.RIGHT, 0.041, 0.107, 12)
	_scheibe(k, GELB, Vector3(0.172, -0.347, 0), Vector3.RIGHT, 0.048, 0.034, 12)
	# Aufgesetzter kleiner Sucher mit zwei Montageboecken.
	for y: float in [-0.113, 0.132]:
		_blech(k, GRUEN, Vector3(0, y, 0.207), Vector3(0.059, 0.048, 0.09), 0.007)
	_scheibe(k, EISEN, Vector3(0, 0.012, 0.25), Vector3.UP, 0.037, 0.381, 14)
	_scheibe(k, STAHL, Vector3(0, 0.198, 0.25), Vector3.UP, 0.044, 0.041, 14)
	_scheibe(k, GLAS, Vector3(0, 0.218, 0.25), Vector3.UP, 0.035, 0.009, 14)
	_scheibe(k, GUMMI, Vector3(0, -0.182, 0.25), Vector3.UP, 0.041, 0.051, 14)
	k.pop()
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(-0.19, 1.082, 0.193), Vector3(-0.227, 0.94, 0.239),
		Vector3(-0.199, 0.799, 0.27), Vector3(-0.117, 0.672, 0.217),
		Vector3(-0.087, 0.615, 0.101)
	]), 0.012, 0.03)

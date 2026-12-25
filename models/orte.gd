extends RefCounted

const STAHL := Color("5d7480")
const DUNKEL := Color("35454c")
const GRUEN := Color("87988a")
const HELLGRUEN := Color("a2afa0")
const CREME := Color("d4cbb0")
const ROST := Color("905039")
const ROST_DUNKEL := Color("693d30")
const ORANGE := Color("ea7a26")
const GUMMI := Color("202729")
const METALL := Color("9ba5a4")
const GLAS := Color("294750")
const SCHWEFEL := Color("c9ac43")
const EIS := Color("a7ced3")


static func ids() -> PackedStringArray:
	return [
		"od_ringschuerfer",
		"od_eisfaenger",
		"od_schwefelturm",
		"od_spiegel",
		"od_relais",
		"od_boje"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ZERO
	match id:
		"od_ringschuerfer":
			_ringschuerfer(k)
			mass = Vector3(12.0, 6.0, 9.0)
		"od_eisfaenger":
			_eisfaenger(k)
			mass = Vector3(14.0, 10.0, 4.0)
		"od_schwefelturm":
			_schwefelturm(k)
			mass = Vector3(6.0, 16.0, 6.0)
		"od_spiegel":
			_spiegel(k)
			mass = Vector3(16.0, 16.0, 3.0)
		"od_relais":
			_relais(k)
			mass = Vector3(7.0, 9.0, 7.0)
		"od_boje":
			_boje(k)
			mass = Vector3(1.4, 2.2, 1.4)
	if mass != Vector3.ZERO:
		var fertig := MeshKit.new()
		var faktor := mass / k.aabb().size
		fertig.add_kit(k, Transform3D(Basis.from_scale(faktor), Vector3.ZERO))
		k = fertig
	return k.recenter()


# Gemeinsame Bauteile

static func _stab(k: MeshKit, a: Vector3, b: Vector3, r: float, seiten: int = 8) -> void:
	k.tube(PackedVector3Array([a, b]), r, seiten)


static func _traeger(k: MeshKit, a: Vector3, b: Vector3, w: float, d: float) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b) + 0.04, d), minf(w, d) * 0.12)
	k.pop()


static func _ring(k: MeshKit, innen: float, aussen: float, h: float, n: int = 20) -> void:
	var y := h * 0.5
	var b := minf(0.025, minf(h, aussen - innen) * 0.18)
	k.lathe(PackedVector2Array([
		Vector2(aussen - b, -y),
		Vector2(aussen, -y + b),
		Vector2(aussen, y - b),
		Vector2(aussen - b, y),
		Vector2(innen, y),
		Vector2(innen, -y),
		Vector2(aussen - b, -y)
	]), n, 28.0)


static func _rahmen(k: MeshKit, w: float, h: float, rand: float, tiefe: float) -> void:
	k.frame(
		MeshKit.round_rect(w, h, rand * 1.35, 3),
		MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, rand * 0.35, 3),
		tiefe
	)


static func _fenster(k: MeshKit, p: Vector3, w: float, h: float) -> void:
	k.push(p)
	k.mat(GUMMI, 0.12, 0.76)
	_rahmen(k, w, h, 0.085, 0.125)
	k.mat(GLAS, 0.55, 0.19)
	k.push(Vector3(0, 0, 0.008))
	k.extrude(MeshKit.round_rect(w - 0.13, h - 0.13, 0.065, 3), 0.095, 0.012)
	k.pop()
	k.mat(METALL, 0.78, 0.35)
	k.box(Vector3(w - 0.13, 0.065, 0.08), 0.012, Vector3(0, h * 0.5 - 0.055, -0.045))
	k.pop()


static func _kabine(k: MeshKit, w: float, h: float, d: float) -> void:
	k.mat(GRUEN, 0.44, 0.61)
	k.box(Vector3(w, h, d), 0.16)
	k.mat(CREME, 0.36, 0.6)
	k.box(Vector3(w + 0.14, 0.18, d + 0.18), 0.045, Vector3(0, h * 0.5, -0.035))
	k.mat(DUNKEL, 0.7, 0.55)
	k.box(Vector3(w + 0.08, 0.2, d + 0.08), 0.045, Vector3(0, -h * 0.5 + 0.04, 0))
	for s: float in [-1.0, 1.0]:
		_fenster(k, Vector3(s * w * 0.225, h * 0.115, -d * 0.5 - 0.02), w * 0.41, h * 0.48)
		k.push(Vector3(s * (w * 0.5 + 0.02), h * 0.115, -d * 0.075), Vector3(0, -90.0 * s, 0))
		_fenster(k, Vector3.ZERO, d * 0.62, h * 0.46)
		k.pop()
	k.mat(STAHL, 0.65, 0.53)
	k.box(Vector3(w * 0.48, h * 0.79, 0.105), 0.035, Vector3(0, -h * 0.045, d * 0.5 + 0.018))
	k.mat(GUMMI, 0.15, 0.8)
	for i: int in range(4):
		k.box(Vector3(w * 0.3, 0.065, 0.075), 0.01, Vector3(0, h * 0.19 - i * 0.105, d * 0.5 + 0.066))
	k.mat(ORANGE, 0.45, 0.56)
	k.tube(PackedVector3Array([
		Vector3(w * 0.16, -h * 0.12, d * 0.5 + 0.04),
		Vector3(w * 0.16, -h * 0.12, d * 0.5 + 0.2),
		Vector3(w * 0.16, -h * 0.3, d * 0.5 + 0.2),
		Vector3(w * 0.16, -h * 0.3, d * 0.5 + 0.04)
	]), 0.04, 8)


static func _gittermast(k: MeshKit, unten: float, oben: float, r0: float, r1: float, felder: int) -> void:
	k.mat(STAHL, 0.72, 0.53)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_stab(k, Vector3(sx * r0, unten, sz * r0), Vector3(sx * r1, oben, sz * r1), 0.115, 10)
	for j: int in range(felder + 1):
		var f := float(j) / float(felder)
		var y := lerpf(unten, oben, f)
		var r := lerpf(r0, r1, f)
		k.mat(DUNKEL if j % 3 == 0 else STAHL, 0.7, 0.55)
		for s: float in [-1.0, 1.0]:
			_stab(k, Vector3(-r, y, s * r), Vector3(r, y, s * r), 0.085)
			_stab(k, Vector3(s * r, y, -r), Vector3(s * r, y, r), 0.085)
		if j == felder:
			continue
		var f2 := float(j + 1) / float(felder)
		var y2 := lerpf(unten, oben, f2)
		var r2 := lerpf(r0, r1, f2)
		var wechsel := 1.0 if j % 2 == 0 else -1.0
		for s: float in [-1.0, 1.0]:
			k.mat(ROST if j == 1 and s < 0.0 else STAHL, 0.66, 0.62)
			_stab(k, Vector3(-wechsel * r, y, s * r), Vector3(wechsel * r2, y2, s * r2), 0.065)
			_stab(k, Vector3(s * r, y, wechsel * r), Vector3(s * r2, y2, -wechsel * r2), 0.065)


# Schürfkahn

static func _bunker(k: MeshKit, seite: float) -> void:
	k.mat(GRUEN if seite < 0.0 else HELLGRUEN, 0.48, 0.63)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.65),
		Vector2(0.72, -1.65),
		Vector2(0.85, -1.53),
		Vector2(1.58, -0.75),
		Vector2(1.72, -0.52),
		Vector2(1.72, 1.0),
		Vector2(1.64, 1.12),
		Vector2(1.48, 1.12),
		Vector2(1.48, -0.43),
		Vector2(0.71, -1.3),
		Vector2(0, -1.3)
	]), 16, 25.0)
	k.mat(DUNKEL, 0.78, 0.5)
	k.push(Vector3(0, 1.09, 0))
	_ring(k, 1.44, 1.81, 0.19, 16)
	k.pop()
	k.mat(ROST, 0.52, 0.75)
	k.push(Vector3(0, -0.48, 0))
	_ring(k, 1.64, 1.79, 0.17, 16)
	k.pop()
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, i * 45.0, 0))
		k.mat(STAHL, 0.68, 0.55)
		k.box(Vector3(0.135, 1.62, 0.15), 0.025, Vector3(0, 0.29, 1.715))
		k.mat(ORANGE if i == 0 or i == 4 else DUNKEL, 0.56, 0.56)
		k.box(Vector3(0.27, 0.27, 0.19), 0.025, Vector3(0, 0.9, 1.735))
		k.pop()
	k.mat(GUMMI, 0.1, 0.85)
	k.push(Vector3(0, -1.59, 0)).cyl(0.79, 0.25, 16, 0.035).pop()


static func _ringschuerfer(k: MeshKit) -> void:
	# Durchgehender Kiel und begehbare Maschinenplattform.
	k.mat(DUNKEL, 0.72, 0.58)
	k.box(Vector3(9.4, 0.64, 6.45), 0.17, Vector3(0, -1.57, 0.93))
	k.mat(GRUEN, 0.53, 0.62)
	k.box(Vector3(10.3, 0.39, 5.85), 0.12, Vector3(0, -1.2, 1.22))
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.67, 0.56)
		k.box(Vector3(0.49, 0.82, 7.24), 0.08, Vector3(s * 4.66, -1.43, 0.47))
		k.mat(GUMMI, 0.16, 0.8)
		k.box(Vector3(0.62, 0.31, 5.5), 0.1, Vector3(s * 4.66, -1.92, 0.92))
		k.mat(ROST, 0.5, 0.72)
		_traeger(k, Vector3(s * 4.55, -1.2, -1.55), Vector3(s * 5.67, -1.28, -3.72), 0.39, 0.46)
		k.push(Vector3(s * 5.45, -1.15, -3.14), Vector3(0, 90, 0))
		k.mat(GRUEN, 0.49, 0.64)
		k.extrude(PackedVector2Array([
			Vector2(-1.6, -0.73), Vector2(0.99, -0.73),
			Vector2(1.29, -0.39), Vector2(1.29, 0.42),
			Vector2(0.91, 0.83), Vector2(-0.49, 0.83),
			Vector2(-1.6, 0.18)
		]), 0.49, 0.055)
		k.pop()
		k.mat(ORANGE, 0.55, 0.53)
		_traeger(k, Vector3(s * 5.46, -0.36, -4.08), Vector3(s * 5.46, -0.36, -2.72), 0.19, 0.57)
		k.push_dir(Vector3(s * 5.66, -1.12, -3.51), Vector3(s, 0, 0))
		k.mat(DUNKEL, 0.74, 0.49).cyl(0.59, 0.44, 16, 0.045)
		k.mat(ORANGE, 0.55, 0.58)
		k.push(Vector3(0, 0.22, 0)).cyl(0.4, 0.15, 12, 0.025).pop()
		k.mat(METALL, 0.82, 0.42)
		k.push(Vector3(0, 0.31, 0)).cyl(0.21, 0.12, 8, 0.018).pop()
		k.pop()

	# Versetzt montierte Zahnkränze auf einer gemeinsamen Welle.
	k.push(Vector3(0, -1.12, -3.51), Vector3(0, 0, 90))
	k.mat(DUNKEL, 0.78, 0.55).cyl(0.58, 11.15, 20, 0.055)
	for i: int in range(13):
		var x := -4.92 + i * 0.82
		k.push(Vector3(0, x, 0), Vector3(0, i * 13.0, 0))
		k.mat(ROST if i == 3 or i == 10 else METALL, 0.75, 0.53)
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.extrude(MeshKit.gear_outline(0.98, 0.69, 7), 0.32, 0.025)
		k.pop()
		k.mat(ROST_DUNKEL, 0.53, 0.74)
		k.push(Vector3(0, 0.19, 0)).cyl(0.66, 0.115, 12, 0.015).pop()
		k.pop()
	k.pop()

	# Grobsieb vor dem steil ansteigenden Förderband.
	k.mat(STAHL, 0.76, 0.55)
	for i: int in range(25):
		var x := -4.8 + i * 0.4
		_stab(k, Vector3(x, -0.96, -2.96), Vector3(x * 0.65, -0.65, -1.28), 0.073)
	for z: float in [-2.75, -2.04, -1.38]:
		var f := (z + 2.96) / 1.68
		var w := lerpf(4.95, 3.25, f)
		k.mat(DUNKEL, 0.72, 0.58)
		_stab(k, Vector3(-w, -0.99 + f * 0.31, z), Vector3(w, -0.99 + f * 0.31, z), 0.115)
	k.push(Vector3(0, -0.03, -0.03), Vector3(-23, 0, 0))
	k.mat(DUNKEL, 0.68, 0.58)
	k.box(Vector3(3.62, 0.48, 4.22), 0.09)
	k.mat(GUMMI, 0.12, 0.83)
	k.box(Vector3(3.18, 0.21, 4.26), 0.07, Vector3(0, 0.24, 0))
	for i: int in range(11):
		k.mat(ROST if i == 7 else STAHL, 0.64, 0.61)
		k.box(Vector3(3.05, 0.14, 0.115), 0.022, Vector3(0, 0.37, -1.92 + i * 0.38))
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.53, 0.59)
		k.box(Vector3(0.16, 0.35, 4.2), 0.035, Vector3(s * 1.72, 0.24, 0))
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.49, 0.37, 2.13))
		_bunker(k, s)
		k.pop()
		k.mat(STAHL, 0.7, 0.53)
		for z: float in [1.01, 3.25]:
			_traeger(k, Vector3(s * 4.68, -1.28, z), Vector3(s * 4.57, 0.35, z), 0.22, 0.22)
		k.mat(CREME, 0.38, 0.62)
		_traeger(k, Vector3(s * 1.14, 0.8, 1.59), Vector3(s * 2.48, 1.56, 1.79), 0.38, 0.64)
	k.mat(STAHL, 0.72, 0.56)
	k.box(Vector3(2.42, 2.98, 1.33), 0.12, Vector3(0, 0.31, 3.21))
	k.mat(DUNKEL, 0.68, 0.53)
	k.box(Vector3(3.38, 0.28, 2.52), 0.06, Vector3(0, 1.72, 2.96))
	k.push(Vector3(0, 2.57, 2.92))
	_kabine(k, 2.83, 1.52, 2.05)
	k.pop()
	k.mat(ORANGE, 0.51, 0.59)
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 1.54, 1.78, 1.86), Vector3(s * 1.54, 2.31, 1.86), 0.055)
		_stab(k, Vector3(s * 1.54, 2.31, 1.86), Vector3(s * 1.54, 2.31, 3.88), 0.055)
		_stab(k, Vector3(s * 1.54, 2.31, 3.88), Vector3(s * 1.54, 1.78, 3.88), 0.055)


# Eisfänger

static func _netzpunkt(x: float, y: float) -> Vector3:
	var z := 0.84 * (1.0 - x * x) * (1.0 - y * y)
	return Vector3(x * 1.99, y * 4.24, z)


static func _fangnetz(k: MeshKit, nr: int) -> void:
	k.mat(STAHL, 0.73, 0.52)
	_rahmen(k, 4.34, 8.86, 0.24, 0.44)
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.73, 0.57)
		k.box(Vector3(0.24, 8.1, 0.34), 0.04, Vector3(s * 2.04, 0, 0.17))
		for t: float in [-1.0, 1.0]:
			k.mat(ORANGE, 0.49, 0.6)
			k.box(Vector3(0.47, 0.51, 0.56), 0.07, Vector3(s * 1.98, t * 4.18, 0))
			k.mat(METALL, 0.75, 0.48)
			k.push_dir(Vector3(s * 1.98, t * 4.18, -0.29), Vector3.FORWARD)
			k.cyl(0.125, 0.13, 8, 0.016)
			k.pop()
	for i: int in range(1, 8):
		var x := -1.0 + i * 0.25
		var pfad := PackedVector3Array()
		for j: int in range(13):
			var y := -1.0 + float(j) / 6.0
			pfad.push_back(_netzpunkt(x, y))
		k.mat(ROST if nr == 0 and i == 2 else STAHL, 0.67, 0.58)
		k.tube(pfad, 0.056, 6)
	for j: int in range(1, 12):
		var y := -1.0 + float(j) / 6.0
		var pfad := PackedVector3Array()
		for i: int in range(9):
			var x := -1.0 + i * 0.25
			pfad.push_back(_netzpunkt(x, y) + Vector3(0, 0, -0.045))
		k.mat(METALL if j % 3 == 0 else STAHL, 0.69, 0.57)
		k.tube(pfad, 0.052, 6)
	for y: float in [-0.5, 0.5]:
		for x: float in [-0.5, 0.5]:
			k.mat(DUNKEL, 0.65, 0.62)
			k.box(Vector3(0.22, 0.22, 0.21), 0.028, _netzpunkt(x, y))


static func _eisbrocken(k: MeshKit) -> void:
	var punkte := PackedVector3Array()
	var indizes := PackedInt32Array()
	var farben := PackedColorArray()
	var umfang := 9
	var hoehen: Array[float] = [-1.5, -0.79, 0.38, 1.24]
	var radien: Array[float] = [0.56, 1.24, 1.34, 0.82]
	for j: int in range(4):
		for i: int in range(umfang):
			var a := TAU * float(i) / float(umfang) + j * 0.17
			var r := radien[j] * (1.0 + 0.13 * sin(i * 5.7 + j * 2.9))
			punkte.push_back(Vector3(
				cos(a) * r + 0.12 * j,
				hoehen[j] + 0.15 * sin(i * 3.1 + j),
				sin(a) * r * 0.79
			))
			farben.push_back(EIS.lerp(Color("e0e6d9"), 0.22 + 0.2 * sin(a * 2.0 + j)))
	for j: int in range(3):
		for i: int in range(umfang):
			var a := j * umfang + i
			var b := j * umfang + (i + 1) % umfang
			var c := a + umfang
			var d := b + umfang
			indizes.append_array(PackedInt32Array([a, b, d, a, d, c]))
	var unten := punkte.size()
	punkte.push_back(Vector3(-0.15, -1.83, 0.1))
	farben.push_back(Color("82aebc"))
	var oben := punkte.size()
	punkte.push_back(Vector3(0.46, 1.72, -0.2))
	farben.push_back(Color("d4e5e2"))
	for i: int in range(umfang):
		var j := (i + 1) % umfang
		indizes.append_array(PackedInt32Array([unten, j, i, oben, 27 + i, 27 + j]))
	k.mat(EIS, 0.12, 0.32)
	k.raw(punkte, indizes, 12.0, farben)


static func _eisfaenger(k: MeshKit) -> void:
	for i: int in range(3):
		k.push(Vector3((i - 1) * 4.47, 0, 0))
		_fangnetz(k, i)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.52, 0.61)
		k.box(Vector3(13.78, 0.38, 0.65), 0.07, Vector3(0, s * 4.56, 0.05))
		k.mat(STAHL, 0.73, 0.55)
		_stab(k, Vector3(-6.77, s * 4.83, 0.3), Vector3(6.77, s * 4.83, 0.3), 0.13, 10)
		for x: float in [-6.48, -2.23, 2.23, 6.48]:
			k.mat(DUNKEL, 0.7, 0.54)
			k.box(Vector3(0.34, 0.79, 0.72), 0.055, Vector3(x, s * 4.55, 0.13))
	for s: float in [-1.0, 1.0]:
		k.mat(GRUEN, 0.55, 0.58)
		k.box(Vector3(0.35, 9.18, 0.53), 0.055, Vector3(s * 2.235, 0, 0.13))
		k.mat(STAHL, 0.71, 0.55)
		_stab(k, Vector3(s * 2.23, -3.48, 0.14), Vector3(s * 0.72, -1.65, -0.69), 0.13, 10)
		_stab(k, Vector3(s * 2.23, 3.48, 0.14), Vector3(s * 0.72, 1.65, -0.69), 0.13, 10)
	k.push(Vector3(-4.42, -1.66, 0.02), Vector3(-12, 19, -21))
	_eisbrocken(k)
	k.pop()

	# Schmelztank mit isoliertem Mantel, Bändern und Ablauf.
	k.push(Vector3(0, -0.18, -0.79))
	k.mat(CREME, 0.39, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(0, -2.35), Vector2(0.46, -2.35),
		Vector2(0.6, -2.2), Vector2(0.92, -1.91),
		Vector2(1.1, -1.56), Vector2(1.1, 1.48),
		Vector2(1.04, 1.7), Vector2(0.82, 1.98),
		Vector2(0.48, 2.14), Vector2(0, 2.14)
	]), 20, 42.0)
	for y: float in [-1.38, 0.0, 1.38]:
		k.mat(STAHL, 0.76, 0.48)
		k.push(Vector3(0, y, 0))
		_ring(k, 1.04, 1.19, 0.2, 20)
		k.pop()
		for s: float in [-1.0, 1.0]:
			k.mat(ORANGE, 0.55, 0.55)
			k.box(Vector3(0.28, 0.34, 0.24), 0.035, Vector3(s * 1.1, y, -0.29))
	k.mat(DUNKEL, 0.72, 0.55)
	k.push(Vector3(0, 2.18, 0)).cyl(0.56, 0.27, 16, 0.035).pop()
	k.mat(GRUEN, 0.51, 0.61)
	k.push(Vector3(0, 2.36, 0)).cyl(0.67, 0.16, 16, 0.035).pop()
	k.mat(ROST, 0.56, 0.69)
	k.push(Vector3(0, -2.44, 0)).cyl(0.37, 0.34, 12, 0.035).pop()
	k.mat(DUNKEL, 0.72, 0.55)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0, -2.53, 0),
		Vector3(0, -2.97, 0),
		Vector3(0.25, -3.35, 0.12),
		Vector3(1.28, -3.59, 0.44),
		Vector3(2.24, -3.59, 0.92)
	]), 3), 0.16, 10)
	k.pop()
	k.mat(STAHL, 0.72, 0.53)
	k.box(Vector3(3.42, 0.24, 1.84), 0.045, Vector3(0, 2.42, -0.28))
	for s: float in [-1.0, 1.0]:
		_traeger(k, Vector3(s * 1.58, 2.42, 0.18), Vector3(s * 2.24, 2.01, 0.1), 0.21, 0.19)
	k.mat(GRUEN, 0.5, 0.58)
	k.box(Vector3(1.55, 0.68, 0.85), 0.1, Vector3(0, 2.81, -0.18))
	k.mat(GUMMI, 0.12, 0.79)
	for i: int in range(5):
		k.box(Vector3(0.13, 0.43, 0.09), 0.017, Vector3(-0.48 + i * 0.24, 2.83, -0.615))


# Schwefelpumpstation

static func _hitzeschild(k: MeshKit, r: float) -> void:
	k.mat(CREME, 0.62, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(r * 0.42, -0.34),
		Vector2(r * 0.61, -0.31),
		Vector2(r * 0.87, -0.12),
		Vector2(r, 0.11),
		Vector2(r, 0.25),
		Vector2(r * 0.94, 0.25),
		Vector2(r * 0.84, 0.065),
		Vector2(r * 0.59, -0.11),
		Vector2(r * 0.42, -0.13),
		Vector2(r * 0.42, -0.34)
	]), 28, 30.0)
	k.mat(ROST_DUNKEL, 0.61, 0.71)
	k.push(Vector3(0, 0.2, 0))
	_ring(k, r - 0.15, r + 0.055, 0.16, 28)
	k.pop()
	k.mat(STAHL, 0.73, 0.55)
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, i * 45.0, 0))
		_stab(k, Vector3(0, -0.34, 0.72), Vector3(0, -0.24, r * 0.64), 0.105)
		_stab(k, Vector3(0, -0.24, r * 0.64), Vector3(0, 0.045, r * 0.96), 0.08)
		k.pop()


static func _schwefelturm(k: MeshKit) -> void:
	_gittermast(k, -7.33, 5.81, 1.34, 0.88, 8)
	k.mat(DUNKEL, 0.73, 0.59)
	k.box(Vector3(3.69, 0.38, 3.69), 0.08, Vector3(0, -7.43, 0))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.mat(ROST, 0.57, 0.71)
			k.push(Vector3(sx * 1.39, -7.72, sz * 1.39))
			k.cyl(0.48, 0.41, 12, 0.055, 0.34)
			k.pop()
	k.mat(GRUEN, 0.51, 0.62)
	k.push(Vector3(0, -6.31, 0)).cyl(1.15, 1.92, 16, 0.12).pop()
	for y: float in [-7.04, -5.63]:
		k.mat(DUNKEL, 0.75, 0.53)
		k.push(Vector3(0, y, 0))
		_ring(k, 1.08, 1.28, 0.23, 16)
		k.pop()

	# Förderleitung und Rücklauf durch die Schildöffnungen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.48
		var r := 0.32 if s < 0.0 else 0.23
		k.mat(ROST if s < 0.0 else GRUEN, 0.52, 0.67)
		_stab(k, Vector3(x, -5.93, 0.04), Vector3(x, 5.97, 0.04), r, 14)
		for j: int in range(7):
			var y := -5.05 + j * 1.72
			k.mat(DUNKEL, 0.7, 0.57)
			k.push(Vector3(x, y, 0.04)).cyl(r + 0.115, 0.17, 12, 0.025).pop()
			k.mat(SCHWEFEL, 0.13, 0.88)
			k.push(Vector3(x, y - 0.2, 0.04))
			k.lathe(PackedVector2Array([
				Vector2(r - 0.025, -0.23),
				Vector2(r + 0.055, -0.15),
				Vector2(r + 0.083, 0.025),
				Vector2(r + 0.07, 0.14),
				Vector2(r - 0.025, 0.14),
				Vector2(r - 0.025, -0.23)
			]), 10, 22.0)
			k.pop()
			if (j + int(s + 1.0)) % 3 == 0:
				k.push(Vector3(x + s * r * 0.64, y - 0.37, -r * 0.63))
				k.ellipsoid(Vector3(0.15, 0.3, 0.14), 7, 4)
				k.pop()
	for j: int in range(3):
		k.push(Vector3(0, -4.65 + j * 2.87, 0))
		_hitzeschild(k, 2.94 - j * 0.23)
		k.pop()

	# Außenliegende Steigleitung mit schwerem geknicktem Bogen.
	k.mat(ROST, 0.56, 0.69)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.32, -6.48, -0.8),
		Vector3(0.41, -6.48, -1.6),
		Vector3(0.41, -6.1, -1.94),
		Vector3(0.41, -4.1, -1.94),
		Vector3(0.41, 3.57, -1.94),
		Vector3(0.41, 4.03, -1.71),
		Vector3(0.41, 4.03, -0.67)
	]), 3), 0.17, 10)
	for y: float in [-5.71, -3.38, -0.64, 2.29, 3.61]:
		k.mat(ORANGE, 0.49, 0.58)
		k.push(Vector3(0.41, y, -1.94)).cyl(0.25, 0.19, 12, 0.02).pop()
		k.mat(STAHL, 0.7, 0.56)
		_traeger(k, Vector3(0.41, y, -1.94), Vector3(0.41, y, -0.02), 0.135, 0.15)
	k.mat(STAHL, 0.73, 0.55)
	k.box(Vector3(3.87, 0.32, 3.56), 0.075, Vector3(0, 5.72, 0))
	k.mat(ORANGE, 0.5, 0.58)
	k.box(Vector3(3.83, 0.13, 0.17), 0.025, Vector3(0, 5.76, -1.79))
	k.push(Vector3(-0.18, 6.72, 0.17))
	_kabine(k, 2.77, 1.82, 2.38)
	k.pop()
	k.mat(DUNKEL, 0.75, 0.51)
	k.push(Vector3(0.55, 7.73, 0.61)).cyl(0.48, 0.27, 16, 0.035).pop()
	k.mat(CREME, 0.43, 0.59)
	k.push(Vector3(0.55, 7.91, 0.61)).cyl(0.53, 0.14, 16, 0.025).pop()


# Sonnenspiegel

static func _spiegelfeld(k: MeshKit, q: int, r: int) -> void:
	var fehlt := (q == -2 and r == 1) or (q == 1 and r == 1) or (q == 0 and r == -1)
	var bruch := q == 1 and r == -1
	var aussen := MeshKit.ngon(1.505, 6)
	var innen := MeshKit.ngon(1.345, 6)
	k.mat(DUNKEL if fehlt else STAHL, 0.77, 0.48)
	k.frame(aussen, innen, 0.26)
	k.mat(ROST if fehlt else METALL, 0.72, 0.52)
	k.push(Vector3(0, 0, 0.125))
	k.frame(MeshKit.ngon(1.45, 6), MeshKit.ngon(1.26, 6), 0.13)
	k.pop()
	if fehlt:
		k.mat(ROST, 0.61, 0.68)
		_stab(k, Vector3(-1.39, 0, 0.09), Vector3(-0.78, 0.17, 0.34), 0.075)
		_stab(k, Vector3(1.39, 0, 0.09), Vector3(0.92, -0.13, 0.17), 0.075)
	else:
		k.mat(GUMMI, 0.13, 0.74)
		k.push(Vector3(0, 0, -0.03)).extrude(MeshKit.ngon(1.385, 6), 0.16, 0.018).pop()
		var farbe := Color("b8ced1")
		if (q - r) % 3 == 0:
			farbe = Color("d4dfd9")
		elif (q + r) % 2 == 0:
			farbe = Color("91b2c0")
		k.mat(farbe, 0.91, 0.14)
		k.push(Vector3(0, 0, -0.145))
		if bruch:
			k.extrude(PackedVector2Array([
				Vector2(-1.332, 0), Vector2(-0.666, -1.153),
				Vector2(0.19, -1.153), Vector2(-0.035, -0.61),
				Vector2(0.18, -0.27), Vector2(-0.14, 0.13),
				Vector2(0.09, 0.56), Vector2(-0.27, 1.153),
				Vector2(-0.666, 1.153)
			]), 0.13, 0.012)
			k.mat(Color("859da5"), 0.85, 0.22)
			k.extrude(PackedVector2Array([
				Vector2(0.28, -1.153), Vector2(0.666, -1.153),
				Vector2(1.332, 0), Vector2(0.99, 0.59),
				Vector2(0.63, 0.46), Vector2(0.32, 0.82),
				Vector2(0.21, 0.59), Vector2(-0.025, 0.15),
				Vector2(0.28, -0.26), Vector2(0.065, -0.62)
			]), 0.115, 0.012)
		else:
			k.extrude(MeshKit.ngon(1.332, 6), 0.13, 0.018)
		k.pop()
	for i: int in range(3):
		k.push(Vector3.ZERO, Vector3(0, 0, i * 120.0 + 30.0))
		k.mat(ORANGE if fehlt and i == 1 else DUNKEL, 0.68, 0.54)
		k.box(Vector3(0.24, 0.19, 0.33), 0.025, Vector3(1.21, 0, -0.07))
		k.pop()


static func _spiegel(k: MeshKit) -> void:
	var raster := 1.51
	k.mat(STAHL, 0.76, 0.52)
	k.push(Vector3(0, 0, 0.12))
	k.frame(MeshKit.ngon(8.0, 6), MeshKit.ngon(7.51, 6), 0.66)
	k.pop()
	k.mat(CREME, 0.53, 0.55)
	k.push(Vector3(0, 0, -0.19))
	k.frame(MeshKit.ngon(7.93, 6), MeshKit.ngon(7.68, 6), 0.15)
	k.pop()
	for q: int in range(-2, 3):
		for r: int in range(-2, 3):
			if absi(q + r) > 2:
				continue
			var x := 1.5 * raster * q
			var y := sqrt(3.0) * raster * (r + q * 0.5)
			k.push(Vector3(x, y, 0))
			_spiegelfeld(k, q, r)
			k.pop()
			# Jeder Feldrahmen ist mit dem hinteren Tragwerk verschraubt.
			for i: int in range(3):
				var a := deg_to_rad(30.0 + i * 120.0)
				var p := Vector3(x + cos(a) * 1.27, y + sin(a) * 1.27, 0.14)
				k.mat(STAHL, 0.73, 0.51)
				_stab(k, p, Vector3(x, y, 0.49), 0.068)
			if q != 0 or r != 0:
				var ziel := Vector3.ZERO
				var best := INF
				for dq: int in range(-1, 2):
					for dr: int in range(-1, 2):
						if absi(dq + dr) > 1 or (dq == 0 and dr == 0):
							continue
						var nx := 1.5 * raster * (q + dq)
						var ny := sqrt(3.0) * raster * (r + dr + (q + dq) * 0.5)
						var dist := nx * nx + ny * ny
						if dist < best:
							best = dist
							ziel = Vector3(nx, ny, 0.49)
				k.mat(DUNKEL, 0.74, 0.54)
				_stab(k, Vector3(x, y, 0.49), ziel, 0.105)
	for i: int in range(6):
		k.push(Vector3.ZERO, Vector3(0, 0, i * 60.0))
		k.mat(STAHL, 0.78, 0.49)
		_traeger(k, Vector3(0.55, 0, 1.61), Vector3(7.72, 0, 0.24), 0.23, 0.27)
		_stab(k, Vector3(0.79, 0, 0.48), Vector3(7.72, 0, 0.27), 0.105)
		for j: int in range(4):
			var x := 1.22 + j * 1.44
			var z := 1.61 - (x - 0.55) * 1.37 / 7.17
			k.mat(ROST if i == 4 and j == 2 else STAHL, 0.69, 0.58)
			_stab(k, Vector3(x, 0, z), Vector3(x + 1.25, 0, 0.46 - x * 0.025), 0.072)
		k.mat(ORANGE, 0.52, 0.54)
		k.box(Vector3(0.54, 0.52, 0.75), 0.075, Vector3(7.59, 0, 0.11))
		k.mat(DUNKEL, 0.73, 0.56)
		k.push_dir(Vector3(7.59, 0, 0.5), Vector3.BACK)
		k.cyl(0.17, 0.17, 10, 0.02)
		k.pop()
		k.pop()
	k.push_dir(Vector3(0, 0, 1.16), Vector3.BACK)
	k.mat(GRUEN, 0.58, 0.55)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.84), Vector2(1.17, -0.84),
		Vector2(1.32, -0.68), Vector2(1.32, -0.48),
		Vector2(0.94, -0.21), Vector2(0.94, 0.67),
		Vector2(0.75, 0.86), Vector2(0, 0.86)
	]), 20, 32.0)
	k.mat(DUNKEL, 0.78, 0.48)
	k.push(Vector3(0, 0.69, 0))
	_ring(k, 0.68, 1.05, 0.22, 20)
	k.pop()
	k.mat(METALL, 0.81, 0.38)
	k.push(Vector3(0, 1.02, 0)).cyl(0.59, 0.41, 16, 0.055).pop()
	k.mat(GUMMI, 0.14, 0.79)
	k.push(Vector3(0, 1.22, 0)).cyl(0.45, 0.13, 16, 0.025).pop()
	k.pop()


# Funkrelais

static func _batterie(k: MeshKit, nr: int) -> void:
	k.mat(GRUEN if nr != 2 else CREME, 0.47, 0.62)
	k.box(Vector3(1.17, 1.42, 0.82), 0.105)
	k.mat(DUNKEL, 0.7, 0.55)
	for y: float in [-0.58, 0.58]:
		k.box(Vector3(1.25, 0.15, 0.91), 0.025, Vector3(0, y, 0))
	k.mat(GUMMI, 0.13, 0.79)
	k.box(Vector3(0.91, 0.73, 0.09), 0.035, Vector3(0, 0, -0.409))
	for i: int in range(5):
		k.mat(STAHL, 0.68, 0.57)
		k.box(Vector3(0.78, 0.067, 0.105), 0.012, Vector3(0, 0.25 - i * 0.125, -0.455))
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE if s > 0.0 else ROST, 0.53, 0.58)
		k.push(Vector3(s * 0.31, 0.75, 0))
		k.cyl(0.113, 0.21, 10, 0.018)
		k.pop()


static func _relais(k: MeshKit) -> void:
	_gittermast(k, -4.06, 1.63, 0.95, 0.57, 5)
	k.mat(DUNKEL, 0.73, 0.56)
	k.box(Vector3(3.52, 0.36, 3.52), 0.08, Vector3(0, -4.09, 0))
	k.mat(GRUEN, 0.54, 0.6)
	k.box(Vector3(3.12, 0.24, 3.12), 0.055, Vector3(0, -3.86, 0))
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		k.push(Vector3(0, -3.09, -1.16))
		_batterie(k, i)
		k.pop()
		k.mat(GUMMI, 0.13, 0.81)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(0.31, -2.33, -1.16),
			Vector3(0.31, -2.06, -1.16),
			Vector3(0.23, -1.89, -0.94),
			Vector3(0.05, -1.86, -0.66)
		]), 3), 0.061, 8)
		k.pop()
	k.mat(STAHL, 0.74, 0.51)
	k.box(Vector3(1.44, 0.26, 1.44), 0.055, Vector3(0, 1.48, 0))
	k.mat(ROST, 0.57, 0.69)
	k.push(Vector3(0, 1.73, 0))
	_ring(k, 0.42, 0.87, 0.35, 20)
	k.pop()

	# Offener Parabolspiegel mit dickem Rand und freiem Zentraldurchlass.
	k.push(Vector3(0, 1.86, 0), Vector3(-13, 0, 7))
	k.mat(CREME, 0.64, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0.51, -0.16),
		Vector2(0.98, -0.095),
		Vector2(1.55, 0.05),
		Vector2(2.13, 0.29),
		Vector2(2.72, 0.64),
		Vector2(3.22, 1.03),
		Vector2(3.47, 1.28),
		Vector2(3.47, 1.48),
		Vector2(3.34, 1.48),
		Vector2(3.1, 1.22),
		Vector2(2.61, 0.83),
		Vector2(2.05, 0.5),
		Vector2(1.49, 0.26),
		Vector2(0.95, 0.12),
		Vector2(0.51, 0.06),
		Vector2(0.51, -0.16)
	]), 36, 35.0)
	k.mat(STAHL, 0.74, 0.51)
	k.push(Vector3(0, 1.4, 0))
	_ring(k, 3.31, 3.53, 0.22, 36)
	k.pop()
	k.mat(DUNKEL, 0.76, 0.53)
	k.push(Vector3(0, -0.025, 0))
	_ring(k, 0.44, 0.65, 0.32, 20)
	k.pop()
	for i: int in range(12):
		k.push(Vector3.ZERO, Vector3(0, i * 30.0, 0))
		k.mat(ROST if i == 7 else STAHL, 0.71, 0.56)
		k.tube(PackedVector3Array([
			Vector3(0, -0.16, 0.58),
			Vector3(0, -0.05, 1.29),
			Vector3(0, 0.19, 1.97),
			Vector3(0, 0.55, 2.64),
			Vector3(0, 1.04, 3.26),
			Vector3(0, 1.35, 3.45)
		]), 0.085, 7)
		if i % 4 == 0:
			k.mat(ORANGE, 0.53, 0.57)
			k.box(Vector3(0.36, 0.32, 0.4), 0.045, Vector3(0, 1.39, 3.33))
			k.mat(STAHL, 0.75, 0.5)
			_stab(k, Vector3(0, 1.48, 3.29), Vector3(0, 2.69, 0.16), 0.067, 8)
		k.pop()
	k.mat(DUNKEL, 0.75, 0.5)
	k.push(Vector3(0, 2.69, 0)).cyl(0.29, 0.51, 16, 0.035).pop()
	k.mat(CREME, 0.49, 0.56)
	k.push(Vector3(0, 2.44, 0)).cyl(0.43, 0.34, 16, 0.025, 0.24).pop()
	k.mat(GUMMI, 0.12, 0.8)
	k.push(Vector3(0, 2.27, 0)).cyl(0.33, 0.08, 16, 0.012).pop()
	k.pop()

	# Verformter Seitenausleger mit herabhängender Antenne.
	k.mat(STAHL, 0.74, 0.53)
	var gelenk := Vector3(2.32, 0.15, -0.26)
	var ende := Vector3(2.93, -1.52, -0.63)
	_traeger(k, Vector3(0.61, 0.1, -0.43), gelenk, 0.19, 0.22)
	_traeger(k, Vector3(0.71, -1.11, -0.45), gelenk, 0.14, 0.18)
	k.mat(ORANGE, 0.49, 0.6)
	k.push_dir(gelenk, Vector3.BACK).cyl(0.24, 0.39, 12, 0.025).pop()
	k.mat(ROST, 0.53, 0.72)
	_traeger(k, gelenk, ende, 0.17, 0.19)
	k.mat(DUNKEL, 0.71, 0.56)
	_stab(k, ende + Vector3(-0.42, 0.12, 0), ende + Vector3(0.42, -0.12, 0), 0.095)
	for j: int in range(4):
		var p := ende + Vector3(-0.33 + j * 0.22, 0.095 - j * 0.063, 0)
		k.mat(METALL, 0.72, 0.5)
		_stab(k, p + Vector3(0, 0, -0.47), p + Vector3(0, 0, 0.47), 0.045)
	k.mat(GUMMI, 0.12, 0.82)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.64, 0.12, -0.48), Vector3(1.45, -0.27, -0.52),
		Vector3(2.23, -0.14, -0.46), Vector3(2.35, -1.3, -0.66),
		ende
	]), 3), 0.049, 8)


# Wegboje

static func _solarstreifen(k: MeshKit, nr: int) -> void:
	k.mat(DUNKEL, 0.7, 0.51)
	k.box(Vector3(0.335, 0.73, 0.085), 0.018)
	k.mat(Color("263e50") if nr != 5 else Color("354954"), 0.58, 0.26)
	for j: int in range(4):
		k.box(Vector3(0.274, 0.144, 0.06), 0.009, Vector3(0, -0.258 + j * 0.172, -0.041))
	k.mat(METALL, 0.74, 0.41)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.061, 0.7, 0.068), 0.011, Vector3(s * 0.15, 0, -0.035))
	k.mat(ROST if nr == 5 else STAHL, 0.65, 0.57)
	for y: float in [-0.346, 0.346]:
		k.box(Vector3(0.33, 0.061, 0.077), 0.012, Vector3(0, y, -0.038))


static func _boje(k: MeshKit) -> void:
	k.mat(GRUEN, 0.48, 0.59)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.91), Vector2(0.22, -0.91),
		Vector2(0.29, -0.85), Vector2(0.31, -0.74),
		Vector2(0.43, -0.64), Vector2(0.49, -0.49),
		Vector2(0.49, 0.42), Vector2(0.46, 0.54),
		Vector2(0.34, 0.68), Vector2(0.29, 0.71),
		Vector2(0, 0.71)
	]), 24, 35.0)
	for y: float in [-0.49, 0.43]:
		k.mat(GUMMI, 0.12, 0.81)
		k.push(Vector3(0, y, 0))
		_ring(k, 0.44, 0.565, 0.135, 24)
		k.pop()
		k.mat(ORANGE, 0.48, 0.56)
		k.push(Vector3(0, y + 0.018, 0))
		_ring(k, 0.535, 0.594, 0.078, 24)
		k.pop()
	for i: int in range(8):
		k.push(Vector3.ZERO, Vector3(0, i * 45.0, 0))
		k.push(Vector3(0, -0.03, -0.487))
		_solarstreifen(k, i)
		k.pop()
		k.pop()

	# Schutzbügel mit eingelassenen, massiven Fußstücken.
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90.0 + 22.5, 0))
		for y: float in [-0.53, 0.48]:
			k.mat(ROST if i == 2 and y < 0.0 else STAHL, 0.71, 0.57)
			k.box(Vector3(0.165, 0.17, 0.2), 0.032, Vector3(0, y, -0.525))
			k.mat(METALL, 0.78, 0.4)
			k.push_dir(Vector3(0, y, -0.625), Vector3.FORWARD)
			k.cyl(0.062, 0.077, 6, 0.009)
			k.pop()
		k.mat(CREME if i != 2 else ROST, 0.56, 0.59)
		var versatz := 0.045 if i == 2 else 0.0
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(0, -0.53, -0.54),
			Vector3(0, -0.5, -0.635),
			Vector3(0, -0.39, -0.693),
			Vector3(versatz, 0.29, -0.693 + versatz),
			Vector3(0, 0.42, -0.649),
			Vector3(0, 0.48, -0.54)
		]), 3), 0.041, 8)
		k.pop()

	# Unterer Anschluss mit Gummipuffer und eingelassener Buchse.
	k.mat(DUNKEL, 0.76, 0.5)
	k.push(Vector3(0, -0.81, 0)).cyl(0.346, 0.18, 20, 0.025).pop()
	k.mat(GUMMI, 0.14, 0.82)
	k.push(Vector3(0, -0.94, 0))
	_ring(k, 0.16, 0.307, 0.18, 20)
	k.pop()
	k.mat(METALL, 0.82, 0.42)
	k.push(Vector3(0, -0.934, 0)).cyl(0.17, 0.115, 16, 0.016).pop()
	k.mat(ROST_DUNKEL, 0.57, 0.7)
	k.push(Vector3(0, -1.0, 0)).cyl(0.104, 0.071, 8, 0.011).pop()

	# Warnlicht unter einem Käfig aus vier Streben.
	k.mat(STAHL, 0.73, 0.49)
	k.push(Vector3(0, 0.67, 0)).cyl(0.36, 0.155, 20, 0.023).pop()
	k.mat(GUMMI, 0.16, 0.78)
	k.push(Vector3(0, 0.756, 0)).cyl(0.285, 0.095, 20, 0.015).pop()
	k.mat(Color("df4933"), 0.18, 0.25, 0.72)
	k.push(Vector3(0, 0.77, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, 0), Vector2(0.205, 0),
		Vector2(0.226, 0.045), Vector2(0.226, 0.187),
		Vector2(0.21, 0.235), Vector2(0.166, 0.279),
		Vector2(0.1, 0.306), Vector2(0, 0.315)
	]), 24, 42.0)
	k.pop()
	k.mat(ORANGE, 0.5, 0.55)
	k.push(Vector3(0, 0.79, 0))
	_ring(k, 0.212, 0.29, 0.078, 20)
	k.pop()
	k.mat(DUNKEL, 0.74, 0.49)
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		k.tube(PackedVector3Array([
			Vector3(0, 0.7, -0.286),
			Vector3(0, 0.96, -0.286),
			Vector3(0, 1.065, -0.226),
			Vector3(0, 1.105, -0.117)
		]), 0.034, 8)
		k.pop()
	k.mat(CREME, 0.57, 0.53)
	k.push(Vector3(0, 1.108, 0)).cyl(0.158, 0.078, 16, 0.014).pop()

extends RefCounted

const CREME := Color("d9d4bb")
const HELL := Color("afc0b5")
const STAHL := Color("5d7480")
const EISEN := Color("394852")
const SILBER := Color("a6ada8")
const GUMMI := Color("202729")
const GRUEN := Color("437365")
const OCKER := Color("b48b39")
const ORANGE := Color("ea7a26")
const STROM := Color("d9a92e")
const TREIB := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const KUPFER := Color("b87343")
const LICHT := Color("a2ed92")
const GLAS := Color("21463f")
const U := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"f_reaktor", "f_tank_gross",
		"f_halter_63", "f_halter_96", "f_halter_160",
		"f_pumpe", "f_ventil", "f_verteiler",
		"f_akkubank", "f_steckplatz", "f_waermetauscher",
		"f_luftaufbereiter", "f_wasseraufbereiter", "f_pflanzregal"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"f_reaktor": _reaktor(k)
		"f_tank_gross": _tank_gross(k)
		"f_halter_63": _halter_63(k)
		"f_halter_96": _halter_96(k)
		"f_halter_160": _halter_160(k)
		"f_pumpe": _pumpe(k)
		"f_ventil": _ventil(k)
		"f_verteiler": _verteiler(k)
		"f_akkubank": _akkubank(k)
		"f_steckplatz": _steckplatz(k)
		"f_waermetauscher": _waermetauscher(k)
		"f_luftaufbereiter": _luftaufbereiter(k)
		"f_wasseraufbereiter": _wasseraufbereiter(k)
		"f_pflanzregal": _pflanzregal(k)
	return k.recenter()


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.008) -> void:
	k.mat(c, 0.38, 0.56).box(size, bevel, p)


static func _c(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, h: float, n := 16, bevel := 0.005) -> void:
	k.mat(c, 0.55, 0.46).push_dir(p, axis).cyl(r, h, n, bevel).pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, wire: float, n := 24) -> void:
	k.mat(c, 0.48, 0.45).push_dir(p, axis).torus(r, wire, n, 8).pop()


static func _pipe(k: MeshKit, c: Color, pts: PackedVector3Array, r: float, n := 10) -> void:
	k.mat(c, 0.22, 0.57).tube(pts, r, n)


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, r: float) -> void:
	k.mat(SILBER, 0.82, 0.36).bolt(p - axis * r * 0.25, axis, r)


static func _lamp(k: MeshKit, p: Vector3, r: float, c := LICHT) -> void:
	_c(k, GUMMI, p, F, r * 1.38, 0.036, 12, 0.003)
	k.mat(c, 0.08, 0.24, 0.92).push(p + F * 0.015)
	k.ellipsoid(Vector3(r, r, r * 0.65), 12, 6).pop()


# Geschlossene Schriftstege nach dem Raster von MeshKit.FONT.
# Die Stege sitzen im Schild und ragen 5 mm aus seiner Vorderseite.
static func _schrift(k: MeshKit, p: Vector3, word: String, height: float, c: Color) -> void:
	var px := height / 7.0
	var width := float(word.length() * 6 - 1)
	k.mat(c, 0.18, 0.65)
	for i: int in word.length():
		var code: String = MeshKit.FONT.get(word[i].to_upper(), "")
		if code.is_empty():
			continue
		for col: int in 5:
			var bits := code.substr(col * 2, 2).hex_to_int()
			var row := 0
			while row < 7:
				if (bits & (1 << row)) == 0:
					row += 1
					continue
				var last := row
				while last < 6 and (bits & (1 << (last + 1))) != 0:
					last += 1
				var x := (width * 0.5 - float(i * 6 + col) - 0.5) * px
				var y := (3.0 - float(row + last) * 0.5) * px
				k.box(Vector3(px * 0.965, float(last - row + 1) * px, 0.03), 0.0, p + Vector3(x, y, 0.010))
				row = last + 1


static func _flansch(k: MeshKit, p: Vector3, axis: Vector3, r: float, c: Color, count := 6) -> void:
	k.push_dir(p, axis)
	_c(k, EISEN, Vector3.ZERO, U, r, r * 0.31, 20, r * 0.035)
	_c(k, c, U * r * 0.15, U, r * 0.72, r * 0.17, 20, r * 0.025)
	_c(k, GUMMI, U * r * 0.23, U, r * 0.52, r * 0.09, 16, r * 0.018)
	for i: int in count:
		var a := TAU * float(i) / float(count)
		_bolt(k, Vector3(cos(a) * r * 0.84, r * 0.155, sin(a) * r * 0.84), U, r * 0.084)
	k.pop()


static func _rad(k: MeshKit, p: Vector3, axis: Vector3, r: float, c: Color) -> void:
	k.push_dir(p, axis)
	_ring(k, c, Vector3.ZERO, U, r * 0.88, r * 0.12, 24)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
		_b(k, c, Vector3.ZERO, Vector3(r * 1.77, r * 0.14, r * 0.14), r * 0.025)
		k.pop()
	_c(k, SILBER, Vector3.ZERO, U, r * 0.25, r * 0.32, 12, 0.004)
	_c(k, EISEN, U * r * 0.17, U, r * 0.15, r * 0.12, 6, 0.002)
	k.pop()


static func _uhr(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p)
	_c(k, EISEN, Vector3.ZERO, F, r, r * 0.60, 24, 0.008)
	_c(k, CREME, F * r * 0.30, F, r * 0.85, 0.032, 24, 0.003)
	_ring(k, SILBER, F * r * 0.34, F, r * 0.91, r * 0.064, 24)
	for i: int in 11:
		var angle := -125.0 + float(i) * 25.0
		k.push(Vector3(0, 0, -r * 0.30 - 0.010), Vector3(0, 0, angle))
		var ink := TREIB if i < 3 else EISEN
		_b(k, ink, Vector3(0, r * 0.68, 0), Vector3(r * 0.041, r * 0.16, 0.03), 0.0)
		k.pop()
	k.push(Vector3(0, 0, -r * 0.30 - 0.016), Vector3(0, 0, -38))
	_b(k, TREIB, Vector3(0, r * 0.26, 0), Vector3(r * 0.063, r * 0.73, 0.03), 0.001)
	k.pop()
	_c(k, EISEN, F * (r * 0.30 + 0.023), F, r * 0.115, 0.033, 10, 0.002)
	k.pop()


static func _reaktor(k: MeshKit) -> void:
	# Durchgehender Kern mit taillierten Enden.
	k.mat(Color("46e3db"), 0.18, 0.27, 0.94)
	k.lathe(PackedVector2Array([
		Vector2(0, -2.72), Vector2(0.69, -2.72),
		Vector2(0.88, -2.47), Vector2(0.98, -2.17),
		Vector2(0.98, 2.17), Vector2(0.88, 2.47),
		Vector2(0.69, 2.72), Vector2(0, 2.72)
	]), 32)
	for y: float in [-1.94, -0.62, 0.62, 1.94]:
		_c(k, EISEN, U * y, U, 1.055, 0.095, 28, 0.016)
		_c(k, SILBER, U * (y + 0.046), U, 1.069, 0.036, 28, 0.006)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		_b(k, STAHL, Vector3(0, 0, 1.19), Vector3(0.15, 5.57, 0.24), 0.032)
		_b(k, EISEN, Vector3(0, 0, 1.315), Vector3(0.078, 4.93, 0.042), 0.009)
		for s: float in [-1.0, 1.0]:
			_b(k, SILBER, Vector3(0, s * 2.27, 1.22), Vector3(0.23, 0.20, 0.30), 0.024)
		k.pop()
	for s: float in [-1.0, 1.0]:
		# Zwei gekapselte Ringspulen mit sichtbaren Kupferwicklungen.
		var y := s * 1.43
		_ring(k, EISEN, U * y, U, 1.38, 0.225, 32)
		for d: float in [-0.125, 0.0, 0.125]:
			_ring(k, KUPFER, U * (y + d), U, 1.58, 0.073, 32)
		for i: int in 8:
			k.push(Vector3.ZERO, Vector3(0, i * 45, 0))
			_b(k, STAHL, Vector3(0, y, 1.46), Vector3(0.15, 0.55, 0.48), 0.032)
			k.pop()
		_c(k, EISEN, U * s * 2.69, U, 1.43, 0.39, 32, 0.055)
		_c(k, HELL, U * s * 2.91, U, 1.58, 0.22, 32, 0.042)
		_c(k, STAHL, U * s * 3.13, U, 1.36, 0.27, 28, 0.036)
		_c(k, GUMMI, U * s * 3.30, U, 1.22, 0.13, 28, 0.018)
		_c(k, EISEN, U * s * 3.53, U, 1.08, 0.45, 24, 0.035)
		_c(k, STAHL, U * s * 3.71, U, 1.33, 0.18, 28, 0.027)
		_ring(k, OCKER, U * s * 2.98, U, 1.565, 0.048, 32)
		for i: int in 4:
			k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
			_b(k, STAHL, Vector3(0, s * 3.61, 1.42), Vector3(0.78, 0.38, 0.96), 0.074)
			_b(k, EISEN, Vector3(0, s * 3.36, 1.31), Vector3(0.53, 0.59, 0.52), 0.06)
			_b(k, ORANGE, Vector3(0, s * 3.52, 1.827), Vector3(0.59, 0.13, 0.085), 0.015)
			for a: float in [-1.0, 1.0]:
				_bolt(k, Vector3(a * 0.25, s * 3.42, 1.68), -U * s, 0.052)
			k.pop()
	for s: float in [-1.0, 1.0]:
		var color := STROM if s < 0.0 else WASSER
		for a: float in [-1.0, 1.0]:
			k.push(Vector3.ZERO, Vector3(0, 90.0 * s + 25.0 * a, 0))
			_pipe(k, color, PackedVector3Array([
				Vector3(0, -2.66, 1.19), Vector3(0, -2.66, 1.54),
				Vector3(0, -2.77, 1.68), Vector3(0, -3.32, 1.68)
			]), 0.102, 12)
			_c(k, EISEN, Vector3(0, -3.26, 1.68), U, 0.153, 0.11, 12)
			_c(k, color, Vector3(0, -3.36, 1.68), U, 0.127, 0.15, 12)
			k.pop()


static func _tank_gross(k: MeshKit) -> void:
	k.push_dir(Vector3.ZERO, Z)
	k.mat(CREME, 0.32, 0.62)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.96), Vector2(0.32, -1.96),
		Vector2(0.57, -1.89), Vector2(0.79, -1.76),
		Vector2(0.96, -1.56), Vector2(1.05, -1.34),
		Vector2(1.066, -1.18), Vector2(1.066, 1.49),
		Vector2(1.03, 1.72), Vector2(0.91, 1.95),
		Vector2(0.72, 2.12), Vector2(0.48, 2.23),
		Vector2(0.23, 2.29), Vector2(0, 2.30)
	]), 32)
	for y: float in [-1.13, 1.39]:
		_c(k, GUMMI, U * y, U, 1.105, 0.29, 32, 0.028)
		_c(k, OCKER, U * y, U, 1.15, 0.21, 32, 0.024)
		for d: float in [-0.13, 0.13]:
			_c(k, STAHL, U * (y + d), U, 1.119, 0.046, 32, 0.008)
		for i: int in 8:
			k.push(Vector3.ZERO, Vector3(0, 22.5 + i * 45.0, 0))
			_b(k, EISEN, Vector3(0, y, 1.139), Vector3(0.18, 0.225, 0.044), 0.008)
			_bolt(k, Vector3(0, y, 1.161), Z, 0.026)
			k.pop()
	for y: float in [-1.48, 1.77]:
		_ring(k, SILBER, U * y, U, 0.984, 0.035, 32)
	k.pop()
	_c(k, STAHL, Vector3(0, 0, -1.953), F, 0.40, 0.145, 24, 0.022)
	_c(k, OCKER, Vector3(0, 0, -2.047), F, 0.286, 0.13, 20, 0.012)
	_c(k, TREIB, Vector3(0, 0, -2.175), F, 0.163, 0.25, 20, 0.012)
	_flansch(k, Vector3(0, 0, -2.218), F, 0.242, TREIB, 8)
	_c(k, GUMMI, Vector3(0, 0, -2.286), F, 0.11, 0.024, 20, 0.003)
	_c(k, EISEN, Vector3(0, 0.29, -2.055), U, 0.072, 0.34)
	_rad(k, Vector3(0, 0.47, -2.055), U, 0.19, TREIB)
	# Seitlich ablesbare, gepanzerte Pegelanzeige.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, s * 90.0, 0))
		_b(k, STAHL, Vector3(0.09, 0, -1.055), Vector3(1.67, 0.38, 0.115), 0.035)
		_b(k, GUMMI, Vector3(0.09, -0.076, -1.111), Vector3(1.46, 0.121, 0.048), 0.014)
		_b(k, GLAS, Vector3(0.09, -0.076, -1.132), Vector3(1.38, 0.075, 0.032), 0.008)
		k.mat(Color("84d9a5"), 0.12, 0.25, 0.55)
		k.box(Vector3(0.85, 0.043, 0.032), 0.005, Vector3(-0.15, -0.076, -1.141))
		_schrift(k, Vector3(0.09, 0.078, -1.1125), "TREIBSTOFF", 0.113, CREME)
		for i: int in 11:
			_b(k, SILBER, Vector3(-0.56 + i * 0.13, -0.138, -1.118), Vector3(0.012, 0.035, 0.03), 0.0)
		k.pop()


static func _halter_63(k: MeshKit) -> void:
	_halter(k, 0.63, 2)


static func _halter_96(k: MeshKit) -> void:
	_halter(k, 0.96, 4)


static func _halter_160(k: MeshKit) -> void:
	_halter(k, 1.60, 7)


static func _halter(k: MeshKit, h: float, folds: int) -> void:
	var lo := -h * 0.5
	var hi := h * 0.5
	var barrel_bottom := lo + 0.135
	var barrel_top := lo + h * 0.57
	var pivot := hi - 0.157
	_b(k, ORANGE, Vector3(0, lo + 0.0375, 0), Vector3(0.74, 0.075, 0.74), 0.018)
	_b(k, ORANGE, Vector3(0, hi - 0.034, 0), Vector3(0.62, 0.068, 0.62), 0.015)
	for x: float in [-0.285, 0.285]:
		for z: float in [-0.285, 0.285]:
			_bolt(k, Vector3(x, lo + 0.075, z), U, 0.041)
	_c(k, EISEN, U * (lo + 0.095), U, 0.242, 0.066, 20, 0.012)
	_c(k, ORANGE, U * (lo + 0.131), U, 0.218, 0.074, 20, 0.011)
	_c(k, ORANGE, U * ((barrel_bottom + barrel_top) * 0.5), U, 0.199, barrel_top - barrel_bottom, 24, 0.018)
	_c(k, EISEN, U * (barrel_top - 0.012), U, 0.208, 0.054, 24, 0.008)
	_c(k, SILBER, U * ((barrel_top + pivot) * 0.5), U, 0.112, pivot - barrel_top + 0.065, 20, 0.008)
	var span := maxf(0.035, pivot - barrel_top - 0.045)
	for i: int in folds:
		var y := barrel_top + 0.019 + span * float(i) / float(folds)
		_c(k, GUMMI, U * y, U, 0.142, minf(0.045, span / float(folds) * 0.84), 16, 0.006)
	_c(k, ORANGE, U * pivot, Z, 0.105, 0.291, 20, 0.012)
	for s: float in [-1.0, 1.0]:
		_b(k, ORANGE, Vector3(0, hi - 0.116, s * 0.154), Vector3(0.24, 0.161, 0.075), 0.023)
		_c(k, EISEN, Vector3(0, pivot, s * 0.15), Z, 0.104, 0.091, 16, 0.009)
		_c(k, SILBER, Vector3(0, pivot, s * 0.201), Z, 0.068, 0.047, 12, 0.006)
		_c(k, GUMMI, Vector3(0, pivot, s * 0.224), Z, 0.044, 0.014, 12, 0.002)
		_c(k, SILBER, Vector3(0, pivot, s * 0.232), Z, 0.032, 0.018, 6, 0.003)
		_b(k, ORANGE, Vector3(s * 0.183, lo + 0.111, 0), Vector3(0.12, 0.092, 0.09), 0.012)
	_c(k, OCKER, U * (barrel_bottom + 0.039), U, 0.204, 0.037, 20, 0.005)


static func _pumpe(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.586, 0), Vector3(1.13, 0.128, 1.0), 0.032)
	for x: float in [-0.44, 0.44]:
		for z: float in [-0.395, 0.395]:
			_bolt(k, Vector3(x, -0.522, z), U, 0.037)
	for s: float in [-1.0, 1.0]:
		_b(k, GRUEN, Vector3(s * 0.22, -0.364, 0.03), Vector3(0.133, 0.36, 0.56), 0.025)
		_b(k, EISEN, Vector3(s * 0.22, -0.491, 0.03), Vector3(0.23, 0.075, 0.67), 0.014)
	# Spiralgehäuse vorn, Motor und Lüfterhaube hinten.
	_c(k, GRUEN, Vector3(0, 0, -0.142), Z, 0.34, 0.355, 28, 0.033)
	_c(k, EISEN, Vector3(0, 0, -0.323), Z, 0.319, 0.052, 24, 0.009)
	_c(k, GRUEN, Vector3(0, 0, -0.365), Z, 0.282, 0.084, 24, 0.019)
	_c(k, STAHL, Vector3(0, 0, -0.411), Z, 0.141, 0.068, 20, 0.016)
	_c(k, SILBER, Vector3(0, 0, -0.451), Z, 0.081, 0.045, 12, 0.008)
	for i: int in 8:
		var a := TAU * i / 8.0
		_bolt(k, Vector3(cos(a) * 0.244, sin(a) * 0.244, -0.407), F, 0.019)
	for s: float in [-1.0, 1.0]:
		_c(k, TREIB, Vector3(s * 0.42, 0, 0), X, 0.132, 0.36, 20, 0.009)
		_flansch(k, Vector3(s * 0.531, 0, 0), X * s, 0.204, TREIB)
		_c(k, GUMMI, Vector3(s * 0.59, 0, 0), X, 0.094, 0.018, 16, 0.002)
	_c(k, EISEN, Vector3(0, 0.012, 0.222), Z, 0.239, 0.441, 24, 0.021)
	for i: int in 16:
		k.push(Vector3(0, 0.012, 0.22), Vector3(0, 0, i * 22.5))
		_b(k, GRUEN, Vector3(0, 0.249, 0), Vector3(0.035, 0.076, 0.34), 0.007)
		k.pop()
	_c(k, GRUEN, Vector3(0, 0.012, 0.426), Z, 0.281, 0.138, 24, 0.026)
	for i: int in 7:
		_b(k, EISEN, Vector3((i - 3) * 0.055, 0.012, 0.482), Vector3(0.027, 0.255, 0.034), 0.006)
	_b(k, GRUEN, Vector3(0, 0.319, 0.203), Vector3(0.35, 0.17, 0.28), 0.024)
	_b(k, HELL, Vector3(0, 0.413, 0.203), Vector3(0.37, 0.049, 0.30), 0.009)
	_pipe(k, STROM, PackedVector3Array([
		Vector3(0.13, 0.33, 0.2), Vector3(0.34, 0.33, 0.2),
		Vector3(0.399, 0.269, 0.2), Vector3(0.399, -0.48, 0.2),
		Vector3(0.35, -0.55, 0.2)
	]), 0.029)
	_c(k, KUPFER, Vector3(-0.09, 0.359, -0.177), U, 0.038, 0.213, 12)
	_c(k, EISEN, Vector3(-0.09, 0.395, -0.177), U, 0.064, 0.065, 6)
	_uhr(k, Vector3(-0.09, 0.51, -0.191), 0.14)


static func _ventil(k: MeshKit) -> void:
	_c(k, TREIB, Vector3.ZERO, Z, 0.16, 0.47, 24, 0.004)
	for s: float in [-1.0, 1.0]:
		var z := s * 0.192
		_c(k, EISEN, Vector3(0, 0, z), Z, 0.30, 0.072, 28, 0.009)
		_c(k, TREIB, Vector3(0, 0, s * 0.230), Z, 0.227, 0.034, 24, 0.005)
		_c(k, GUMMI, Vector3(0, 0, s * 0.243), Z, 0.137, 0.014, 20, 0.002)
		for i: int in 8:
			var a := TAU * (float(i) + 0.5) / 8.0
			_bolt(k, Vector3(cos(a) * 0.257, sin(a) * 0.257, s * 0.228), Z * s, 0.018)
	_c(k, TREIB, Vector3.ZERO, Z, 0.193, 0.263, 24, 0.025)
	_c(k, EISEN, Vector3(0.159, 0, 0), X, 0.116, 0.143, 16, 0.012)
	_c(k, OCKER, Vector3(0.218, 0, 0), X, 0.091, 0.051, 8, 0.006)
	_c(k, SILBER, Vector3(0.246, 0, 0), X, 0.041, 0.085, 12, 0.003)
	_rad(k, Vector3(0.267, 0, 0), X, 0.142, TREIB)
	_c(k, SILBER, Vector3(0.289, 0, 0), X, 0.025, 0.022, 6, 0.002)


static func _verteiler(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.052, 0.102), Vector3(0.80, 1.096, 0.096), 0.024)
	_b(k, EISEN, Vector3(0, -0.058, 0.046), Vector3(0.70, 0.98, 0.049), 0.014)
	for s: float in [-1.0, 1.0]:
		_b(k, HELL, Vector3(s * 0.371, -0.052, 0.04), Vector3(0.058, 1.055, 0.161), 0.012)
		_b(k, CREME, Vector3(0, -0.052 + s * 0.51, 0.032), Vector3(0.744, 0.062, 0.156), 0.011)
		_b(k, STROM, Vector3(s * 0.252, -0.035, 0.009), Vector3(0.054, 0.862, 0.057), 0.009)
		for y: float in [-0.391, 0.319]:
			_b(k, GUMMI, Vector3(s * 0.252, y, 0.015), Vector3(0.102, 0.068, 0.069), 0.007)
			_bolt(k, Vector3(s * 0.252, y, -0.02), F, 0.014)
	for i: int in 3:
		var y := 0.239 - i * 0.238
		_b(k, SILBER, Vector3(0, y, 0.005), Vector3(0.48, 0.069, 0.047), 0.005)
		for s: float in [-1.0, 1.0]:
			var x := s * 0.118
			_b(k, GUMMI, Vector3(x, y, -0.017), Vector3(0.183, 0.20, 0.066), 0.014)
			_b(k, CREME, Vector3(x, y, -0.048), Vector3(0.149, 0.172, 0.063), 0.012)
			_b(k, GRUEN, Vector3(x, y - 0.027, -0.083), Vector3(0.091, 0.067, 0.041), 0.008)
			_lamp(k, Vector3(x, y + 0.048, -0.081), 0.016)
			_b(k, STROM, Vector3(s * 0.207, y + 0.045, -0.007), Vector3(0.096, 0.031, 0.036), 0.004)
	for i: int in 4:
		var x := -0.252 + i * 0.168
		_c(k, EISEN, Vector3(x, 0.489, 0.055), U, 0.055, 0.081, 8)
		_c(k, GUMMI, Vector3(x, 0.536, 0.055), U, 0.046, 0.056, 12)
		_c(k, STROM, Vector3(x, 0.566, 0.055), U, 0.029, 0.068, 12, 0.003)
	# Untere Schutzklappe, nach vorn ausgeschwenkt.
	_c(k, EISEN, Vector3(0, -0.52, -0.032), X, 0.033, 0.676, 12)
	k.push(Vector3(0, -0.52, -0.032), Vector3(-26, 0, 0))
	_b(k, HELL, Vector3(0, 0.111, 0), Vector3(0.68, 0.222, 0.044), 0.011)
	_b(k, ORANGE, Vector3(0, 0.195, -0.018), Vector3(0.60, 0.032, 0.032), 0.005)
	_b(k, EISEN, Vector3(0, 0.114, -0.022), Vector3(0.26, 0.087, 0.035), 0.006)
	_schrift(k, Vector3(0, 0.114, -0.0395), "440V", 0.051, CREME)
	k.pop()
	# Anschlag der geöffneten Klappe.
	_b(k, GUMMI, Vector3(0, -0.344, -0.132), Vector3(0.145, 0.041, 0.036), 0.006)


static func _akkubank(k: MeshKit) -> void:
	# Freiraum je Fach: x = Mitte +/- 0.35, y = -0.15 bis 0.45,
	# z = -0.30 bis 0.20. Kontakte liegen vollständig dahinter.
	_b(k, STAHL, Vector3(0, 0, 0.304), Vector3(2.6, 1.9, 0.092), 0.025)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 1.255, 0, -0.034), Vector3(0.09, 1.684, 0.584), 0.014)
		_b(k, HELL, Vector3(0, s * 0.896, -0.043), Vector3(2.60, 0.108, 0.602), 0.014)
		_b(k, EISEN, Vector3(s * 1.251, 0, -0.333), Vector3(0.068, 1.648, 0.034), 0.006)
	for x: float in [-1.18, -0.4, 0.4, 1.18]:
		var breite: float = 0.060 if absf(x) > 1.0 else 0.081
		_b(k, STAHL, Vector3(x, 0.15, -0.031), Vector3(breite, 0.612, 0.578), 0.008)
		_b(k, ORANGE, Vector3(x, 0.15, -0.330), Vector3(0.054, 0.600, 0.038), 0.006)
		for y: float in [-0.136, 0.436]:
			_bolt(k, Vector3(x, y, -0.349), F, 0.014)
	for y: float in [-0.198, 0.498]:
		_b(k, HELL, Vector3(0, y, -0.033), Vector3(2.42, 0.084, 0.582), 0.010)
		_b(k, EISEN, Vector3(0, y, -0.3305), Vector3(2.39, 0.052, 0.033), 0.006)
	for x: float in [-0.8, 0.0, 0.8]:
		_b(k, EISEN, Vector3(x, 0.15, 0.254), Vector3(0.688, 0.568, 0.055), 0.022)
		_b(k, GUMMI, Vector3(x, 0.15, 0.244), Vector3(0.49, 0.23, 0.052), 0.018)
		for j: int in 5:
			_b(k, KUPFER, Vector3(x + (j - 2) * 0.082, 0.15, 0.225), Vector3(0.045, 0.143, 0.04), 0.007)
		for s: float in [-1.0, 1.0]:
			_b(k, SILBER, Vector3(x + s * 0.285, 0.15, 0.241), Vector3(0.032, 0.39, 0.048), 0.006)
		_b(k, CREME, Vector3(x, 0.691, -0.031), Vector3(0.776, 0.302, 0.578), 0.018)
		_b(k, EISEN, Vector3(x, 0.69, -0.326), Vector3(0.54, 0.162, 0.032), 0.008)
		for j: int in 4:
			_b(k, STAHL, Vector3(x, 0.636 + j * 0.036, -0.344), Vector3(0.465, 0.017, 0.020), 0.003)
		_b(k, GRUEN, Vector3(x, -0.637, -0.025), Vector3(0.755, 0.399, 0.566), 0.016)
		_b(k, GUMMI, Vector3(x, -0.633, -0.3135), Vector3(0.49, 0.198, 0.031), 0.009)
		_b(k, GLAS, Vector3(x, -0.633, -0.330), Vector3(0.434, 0.142, 0.022), 0.006)
		for j: int in 8:
			var lit := j < 5
			k.mat(LICHT if lit else Color("56715d"), 0.1, 0.31, 0.76 if lit else 0.0)
			k.box(Vector3(0.033, 0.077, 0.03), 0.004, Vector3(x - 0.168 + j * 0.048, -0.633, -0.338))
	_b(k, EISEN, Vector3(0, -0.338, -0.024), Vector3(2.420, 0.187, 0.564), 0.015)
	_b(k, STROM, Vector3(0, -0.335, -0.317), Vector3(2.374, 0.093, 0.042), 0.008)
	for x: float in [-1.1, -0.4, 0.4, 1.1]:
		_b(k, GUMMI, Vector3(x, -0.335, -0.3245), Vector3(0.074, 0.156, 0.049), 0.007)


static func _steckplatz(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.085, 0), Vector3(0.9, 0.08, 0.6), 0.017)
	_b(k, EISEN, Vector3(0, -0.036, 0), Vector3(0.746, 0.06, 0.492), 0.014)
	_b(k, GUMMI, Vector3(0, -0.005, 0), Vector3(0.544, 0.042, 0.384), 0.011)
	for x: float in [-0.392, 0.392]:
		for z: float in [-0.241, 0.241]:
			_bolt(k, Vector3(x, -0.045, z), U, 0.026)
	for s: float in [-1.0, 1.0]:
		_b(k, HELL, Vector3(0, 0.013, s * 0.171), Vector3(0.49, 0.058, 0.058), 0.009)
		_b(k, STAHL, Vector3(s * 0.319, 0.006, 0), Vector3(0.113, 0.095, 0.35), 0.012)
		_c(k, EISEN, Vector3(s * 0.336, 0.042, 0), Z, 0.052, 0.389, 16, 0.006)
		k.push(Vector3(s * 0.336, 0.042, 0), Vector3(0, 0, -s * 24))
		_b(k, ORANGE, Vector3(0, 0.033, 0), Vector3(0.067, 0.098, 0.317), 0.012)
		_b(k, GUMMI, Vector3(-s * 0.03, 0.052, 0), Vector3(0.033, 0.047, 0.27), 0.006)
		k.pop()
		for a: float in [-1.0, 1.0]:
			_c(k, SILBER, Vector3(s * 0.336, 0.042, a * 0.198), Z, 0.033, 0.032, 6, 0.004)
		_b(k, ORANGE, Vector3(s * 0.365, 0.105, 0), Vector3(0.061, 0.04, 0.24), 0.007)
	for i: int in 6:
		for s: float in [-1.0, 1.0]:
			var x := (i - 2.5) * 0.072
			_b(k, OCKER, Vector3(x, 0.023, s * 0.073), Vector3(0.047, 0.04, 0.091), 0.006)
			_b(k, KUPFER, Vector3(x, 0.043, s * 0.073), Vector3(0.034, 0.032, 0.066), 0.005)
	_b(k, STROM, Vector3(0, -0.043, -0.259), Vector3(0.44, 0.038, 0.065), 0.006)


static func _rahmen(k: MeshKit, w: float, h: float, d: float, t: float) -> void:
	_b(k, STAHL, Vector3(0, 0, d * 0.5 - 0.04), Vector3(w, h, 0.08), 0.018)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * (w - t) * 0.5, 0, -0.012), Vector3(t, h - 0.028, d - 0.024), 0.017)
		_b(k, HELL, Vector3(0, s * (h - t) * 0.5, -0.009), Vector3(w - 0.024, t, d - 0.018), 0.016)
		for a: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(s * (w * 0.5 - t * 0.6), a * (h * 0.5 - t * 0.6), -d * 0.5 + 0.026), Vector3(t * 1.05, t * 1.05, 0.052), 0.009)


static func _waermetauscher(k: MeshKit) -> void:
	_rahmen(k, 1.8, 2.2, 0.8, 0.105)
	_b(k, EISEN, Vector3(0, 0, 0.247), Vector3(1.62, 1.99, 0.2), 0.024)
	# Ein durchgehender Mäander mit acht gerundeten Umlenkungen.
	var path := PackedVector3Array()
	path.push_back(Vector3(-0.672, -0.872, -0.274))
	path.push_back(Vector3(-0.672, -0.872, -0.03))
	for i: int in 9:
		var y := -0.872 + i * 0.218
		var s := 1.0 if i % 2 == 0 else -1.0
		path.push_back(Vector3(s * 0.623, y, -0.03))
		if i < 8:
			for j: int in range(1, 7):
				var a := PI * j / 6.0
				path.push_back(Vector3(s * (0.623 + 0.109 * sin(a)), y + 0.109 * (1.0 - cos(a)), -0.03))
	path.push_back(Vector3(0.672, 0.872, -0.03))
	path.push_back(Vector3(0.672, 0.872, -0.274))
	_pipe(k, Color("a16e48"), path, 0.064, 12)
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 0.672, s * 0.872, -0.252)
		_c(k, WASSER, p, Z, 0.088, 0.238, 16, 0.008)
		_flansch(k, Vector3(p.x, p.y, -0.351), F, 0.13, WASSER)
		_b(k, STAHL, Vector3(s * 0.535, 0, 0.063), Vector3(0.081, 1.965, 0.227), 0.012)
		_b(k, EISEN, Vector3(s * 0.558, 0, -0.162), Vector3(0.064, 1.974, 0.098), 0.009)
	for i: int in 23:
		var y := -0.913 + i * 0.083
		k.push(Vector3(0, y, -0.187), Vector3(-19, 0, 0))
		_b(k, HELL if i % 5 != 0 else SILBER, Vector3.ZERO, Vector3(1.121, 0.032, 0.203), 0.006)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.569, 0, -0.286), Vector3(0.068, 1.975, 0.076), 0.012)
		for y: float in [-0.74, 0.0, 0.74]:
			_bolt(k, Vector3(s * 0.569, y, -0.324), F, 0.019)
	_b(k, EISEN, Vector3(0, 1.033, -0.372), Vector3(0.45, 0.098, 0.046), 0.009)
	_schrift(k, Vector3(0, 1.033, -0.395), "WT-09", 0.059, CREME)


static func _luftaufbereiter(k: MeshKit) -> void:
	# Oberer Anschlussraum bleibt über dem eigentlichen Lüfterkasten frei.
	_b(k, STAHL, Vector3(0, -0.088, 0.493), Vector3(1.8, 2.424, 0.114), 0.025)
	_b(k, HELL, Vector3(0, -0.137, 0.119), Vector3(1.73, 2.29, 0.774), 0.053)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.847, -0.142, -0.012), Vector3(0.106, 2.295, 0.984), 0.021)
		_b(k, EISEN, Vector3(s * 0.847, -0.121, -0.49), Vector3(0.069, 2.117, 0.053), 0.009)
		_c(k, WASSER, Vector3(s * 0.48, 1.108, 0.125), U, 0.174, 0.384, 20, 0.013)
		_c(k, EISEN, Vector3(s * 0.48, 1.088, 0.125), U, 0.225, 0.099, 20, 0.012)
		_c(k, SILBER, Vector3(s * 0.48, 1.239, 0.125), U, 0.201, 0.064, 20, 0.009)
		_c(k, GUMMI, Vector3(s * 0.48, 1.285, 0.125), U, 0.126, 0.026, 20, 0.003)
	var hub := Vector3(0, 0.293, -0.275)
	_c(k, EISEN, hub, Z, 0.731, 0.165, 32, 0.028)
	_c(k, GUMMI, Vector3(0, 0.293, -0.355), Z, 0.651, 0.053, 32, 0.011)
	_ring(k, STAHL, Vector3(0, 0.293, -0.395), Z, 0.686, 0.059, 32)
	# Gewölbte, schräg gestellte Lüfterschaufeln.
	for i: int in 9:
		k.push(Vector3(0, 0.293, -0.405), Vector3(0, 0, i * 40))
		k.push(Vector3.ZERO, Vector3(0, -11, 0))
		k.mat(GRUEN if i % 3 != 0 else Color("568476"), 0.43, 0.49)
		k.extrude(PackedVector2Array([
			Vector2(-0.046, 0.113), Vector2(0.051, 0.102),
			Vector2(0.154, 0.349), Vector2(0.186, 0.551),
			Vector2(0.115, 0.596), Vector2(-0.041, 0.602),
			Vector2(-0.101, 0.562), Vector2(-0.048, 0.345)
		]), 0.042, 0.008)
		k.pop().pop()
	_c(k, STAHL, Vector3(0, 0.293, -0.421), Z, 0.162, 0.176, 20, 0.017)
	_c(k, SILBER, Vector3(0, 0.293, -0.503), Z, 0.102, 0.061, 16, 0.009)
	_c(k, EISEN, Vector3(0, 0.293, -0.529), Z, 0.058, 0.036, 6, 0.004)
	for r: float in [0.217, 0.328, 0.44, 0.552, 0.664]:
		_ring(k, SILBER, Vector3(0, 0.293, -0.496), Z, r, 0.016, 32)
	for i: int in 6:
		k.push(Vector3(0, 0.293, -0.513), Vector3(0, 0, i * 30))
		_b(k, STAHL, Vector3.ZERO, Vector3(0.036, 1.414, 0.035), 0.006)
		k.pop()
	for s: float in [-1.0, 1.0]:
		var x := s * 0.389
		_b(k, EISEN, Vector3(x, -0.846, -0.322), Vector3(0.745, 0.708, 0.225), 0.03)
		_b(k, CREME, Vector3(x, -0.846, -0.425), Vector3(0.70, 0.654, 0.097), 0.019)
		_b(k, GUMMI, Vector3(x, -0.811, -0.467), Vector3(0.58, 0.441, 0.044), 0.009)
		for i: int in 10:
			_b(k, HELL, Vector3(x - 0.2475 + i * 0.055, -0.811, -0.491), Vector3(0.031, 0.412, 0.055), 0.006)
		_pipe(k, EISEN, PackedVector3Array([
			Vector3(x - 0.135, -1.105, -0.455),
			Vector3(x - 0.135, -1.105, -0.532),
			Vector3(x + 0.135, -1.105, -0.532),
			Vector3(x + 0.135, -1.105, -0.455)
		]), 0.018, 8)
		_lamp(k, Vector3(x + 0.267, -1.107, -0.479), 0.019)
	_b(k, STAHL, Vector3(0, -1.251, -0.008), Vector3(1.74, 0.098, 1.008), 0.019)


static func _wasseraufbereiter(k: MeshKit) -> void:
	_rahmen(k, 1.5, 2.2, 0.9, 0.09)
	_b(k, HELL, Vector3(0, 0, 0.295), Vector3(1.328, 1.985, 0.164), 0.023)
	for y: float in [-0.74, 0.74]:
		_b(k, STAHL, Vector3(0, y, 0.103), Vector3(1.35, 0.17, 0.267), 0.026)
		_c(k, WASSER, Vector3(0, y, -0.027), X, 0.067, 1.32, 16, 0.009)
	for i: int in 3:
		var x := (i - 1) * 0.424
		var shell := CREME if i != 1 else GRUEN
		k.push(Vector3(x, 0, -0.085))
		k.mat(shell, 0.33, 0.53)
		k.lathe(PackedVector2Array([
			Vector2(0, -0.735), Vector2(0.092, -0.735),
			Vector2(0.145, -0.682), Vector2(0.174, -0.575),
			Vector2(0.174, 0.56), Vector2(0.151, 0.648),
			Vector2(0.098, 0.728), Vector2(0, 0.728)
		]), 20)
		for s: float in [-1.0, 1.0]:
			_c(k, EISEN, U * s * 0.557, U, 0.19, 0.095, 20, 0.011)
			_c(k, OCKER, U * s * 0.534, U, 0.195, 0.041, 20, 0.006)
			_c(k, WASSER, U * s * 0.732, U, 0.081, 0.18, 16, 0.009)
			_c(k, SILBER, U * s * 0.698, U, 0.109, 0.058, 12, 0.005)
			_b(k, STAHL, Vector3(0, s * 0.462, 0.194), Vector3(0.229, 0.087, 0.263), 0.013)
		_b(k, EISEN, Vector3(0, 0.025, -0.167), Vector3(0.157, 0.737, 0.064), 0.018)
		_b(k, GLAS, Vector3(0, 0.025, -0.199), Vector3(0.092, 0.637, 0.043), 0.013)
		var level := 0.448 - i * 0.091
		k.mat(Color("64b7b0"), 0.13, 0.21, 0.38)
		k.box(Vector3(0.053, level, 0.033), 0.007, Vector3(0, -0.274 + level * 0.5, -0.213))
		for j: int in 8:
			_b(k, CREME, Vector3(0.051, -0.246 + j * 0.077, -0.213), Vector3(0.032, 0.009, 0.031), 0.0)
		_c(k, EISEN, Vector3(0, -0.743, -0.127), Z, 0.053, 0.29, 12)
		_rad(k, Vector3(0, -0.743, -0.301), F, 0.111, WASSER)
		k.pop()
	_b(k, GRUEN, Vector3(0, 0.902, 0.037), Vector3(1.29, 0.207, 0.475), 0.024)
	_b(k, EISEN, Vector3(-0.227, 0.901, -0.202), Vector3(0.632, 0.145, 0.047), 0.009)
	_schrift(k, Vector3(-0.227, 0.901, -0.2255), "H2O-3", 0.083, CREME)
	for i: int in 3:
		_lamp(k, Vector3(0.197 + i * 0.134, 0.905, -0.208), 0.032)
	for s: float in [-1.0, 1.0]:
		_pipe(k, WASSER, PackedVector3Array([
			Vector3(s * 0.424, -0.788, -0.085),
			Vector3(s * 0.424, -0.926, -0.085),
			Vector3(s * 0.548, -0.926, -0.085),
			Vector3(s * 0.548, -0.926, -0.341)
		]), 0.058)
		_flansch(k, Vector3(s * 0.548, -0.926, -0.365), F, 0.095, WASSER, 4)


static func _blatt(k: MeshKit, p: Vector3, yaw: float, tilt: float, length: float, width: float, c: Color) -> void:
	# Geschlossenes, keilförmig gewölbtes Blatt mit Mittelrippe.
	k.push(p, Vector3(0, yaw, 0))
	k.push(Vector3.ZERO, Vector3(tilt, 0, 0))
	var pts := PackedVector3Array([
		Vector3(0, 0, 0),
		Vector3(-width, length * 0.46, 0),
		Vector3(-width * 0.71, length * 0.82, -0.009),
		Vector3(0, length, -0.024),
		Vector3(width * 0.71, length * 0.82, -0.009),
		Vector3(width, length * 0.46, 0),
		Vector3(0, length * 0.55, 0.026),
		Vector3(0, length * 0.55, -0.019)
	])
	var idx := PackedInt32Array()
	for i: int in 6:
		var j := (i + 1) % 6
		idx.append_array(PackedInt32Array([6, i, j, 7, j, i]))
	k.mat(c, 0.0, 0.84).raw(pts, idx, 34.0)
	k.pop().pop()


static func _pflanze(k: MeshKit, p: Vector3, kind: int, seed: int, dry: bool) -> void:
	k.push(p)
	var stem := Color("52753d") if not dry else Color("80603c")
	var base := Color("80a64b")
	var tip := Color("a0bd61")
	var height := 0.09
	if kind == 1:
		base = Color("3e7745")
		tip = Color("63934d")
		height = 0.34
	elif kind == 2:
		base = Color("38765a")
		tip = Color("62a66b")
		height = 0.215
	if dry:
		base = Color("8c6739")
		tip = Color("b99a5c")
		height = 0.108
	_pipe(k, stem, PackedVector3Array([
		Vector3(0, -0.025, 0), Vector3(0, height * 0.47, 0),
		Vector3(0.016, height, 0.008)
	]), 0.012, 6)
	var count := 9 if kind == 0 else 7
	for j: int in count:
		var yaw := float(j) * 137.5 + seed * 31.0
		var t := float(j) / float(count)
		var tilt := 67.0 - t * 49.0
		var length := 0.166 + 0.027 * sin(seed + j * 2.3)
		var width := 0.063
		var y := 0.012 + t * height * 0.71
		if kind == 1:
			width = 0.043
			length = 0.133
			tilt = 51.0 + 17.0 * sin(j * 1.7)
		elif kind == 2:
			width = 0.037
			length = 0.117
			tilt = 38.0 + 19.0 * sin(j * 1.9)
		if dry:
			tilt = 78.0 + 25.0 * sin(j * 2.1)
			length *= 0.72
			width *= 0.59
		var color := base if j % 3 != 0 else tip
		_blatt(k, Vector3(maxf(0.0, t - 0.55) * 0.025, y, 0), yaw, tilt, length, width, color)
	if kind == 1 and not dry:
		for j: int in 3:
			var a := deg_to_rad(seed * 47.0 + j * 120.0)
			var fruit := Vector3(cos(a) * 0.082, 0.15 + j * 0.052, sin(a) * 0.082)
			_pipe(k, stem, PackedVector3Array([
				Vector3(0.006, fruit.y + 0.046, 0),
				fruit + Vector3(0, 0.041, 0), fruit
			]), 0.008, 6)
			var red := Color("c74e33") if j != 2 else Color("dc793b")
			k.mat(red, 0.02, 0.48).push(fruit).ellipsoid(Vector3(0.047, 0.044, 0.047), 10, 6).pop()
			_c(k, stem, fruit + U * 0.039, U, 0.023, 0.013, 6, 0.002)
	k.pop()


static func _pflanzregal(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, 0, 0.27), Vector3(2.2, 2.3, 0.06), 0.014)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 1.052, 0, 0), Vector3(0.096, 2.3, 0.6), 0.018)
		_b(k, HELL, Vector3(s * 1.052, 0, -0.271), Vector3(0.073, 2.211, 0.051), 0.009)
		_c(k, WASSER, Vector3(s * 0.958, -0.023, 0.121), U, 0.031, 2.176, 10, 0.004)
	for i: int in 4:
		var y := -1.106 + i * 0.737
		_b(k, HELL, Vector3(0, y, 0.002), Vector3(2.109, 0.088, 0.59), 0.015)
		_b(k, STAHL, Vector3(0, y, -0.267), Vector3(2.05, 0.067, 0.065), 0.009)
	for row: int in 3:
		var y := -1.106 + row * 0.737
		var light_y := y + 0.634
		_b(k, EISEN, Vector3(0, light_y + 0.022, 0.013), Vector3(1.93, 0.069, 0.303), 0.012)
		for z: float in [-0.091, 0.097]:
			k.mat(Color("e5f4ce"), 0.05, 0.28, 0.94)
			k.push_dir(Vector3(0, light_y - 0.021, z), X).cyl(0.026, 1.798, 12, 0.004).pop()
			for s: float in [-1.0, 1.0]:
				_c(k, GUMMI, Vector3(s * 0.905, light_y - 0.015, z), X, 0.041, 0.079, 12, 0.005)
		for col: int in 3:
			var x := (col - 1) * 0.634
			var dry := row == 2 and col == 2
			var tray := OCKER if dry else GRUEN
			_b(k, tray, Vector3(x, y + 0.102, -0.014), Vector3(0.607, 0.143, 0.464), 0.021)
			_b(k, EISEN, Vector3(x, y + 0.162, -0.014), Vector3(0.617, 0.056, 0.48), 0.009)
			_b(k, Color("564637") if not dry else Color("80654a"), Vector3(x, y + 0.179, -0.014), Vector3(0.565, 0.049, 0.419), 0.014)
			_b(k, CREME, Vector3(x, y + 0.105, -0.244), Vector3(0.201, 0.064, 0.036), 0.005)
			_b(k, OCKER if dry else HELL, Vector3(x - 0.059, y + 0.105, -0.253), Vector3(0.042, 0.039, 0.03), 0.003)
			for j: int in 3:
				var px := x + (j - 1) * 0.174
				var pz := -0.071 if j != 1 else 0.063
				_pflanze(k, Vector3(px, y + 0.196, pz), row, row * 10 + col * 3 + j, dry)
		for s: float in [-1.0, 1.0]:
			_pipe(k, WASSER, PackedVector3Array([
				Vector3(s * 0.958, y + 0.363, 0.121),
				Vector3(s * 0.958, y + 0.325, -0.042),
				Vector3(s * 0.955, y + 0.251, -0.141),
				Vector3(s * 0.913, y + 0.174, -0.141)
			]), 0.022, 8)
			_c(k, SILBER, Vector3(s * 0.958, y + 0.363, 0.121), U, 0.046, 0.057, 10, 0.005)
			_b(k, STAHL, Vector3(s * 0.982, y + 0.36, 0.16), Vector3(0.082, 0.064, 0.174), 0.008)

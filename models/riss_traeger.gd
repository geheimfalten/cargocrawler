extends RefCounted

const STAHL := Color("5d7480")
const KANTE := Color("84969a")
const EISEN := Color("394951")
const METALL := Color("a4aca8")
const CREME := Color("dfd9c3")
const HELL := Color("b4c2b5")
const GRUEN := Color("487360")
const ORANGE := Color("ea7a26")
const OCKER := Color("bc903d")
const GUMMI := Color("202629")
const RUSS := Color("292b2d")
const STROM := Color("d9a92e")
const TREIBSTOFF := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const SCHIRM := Color("83e6a1")


static func ids() -> PackedStringArray:
	return [
		"ct_container_rot",
		"ct_container_gelb",
		"ct_container_blau",
		"ct_container_kuehl",
		"ct_klammer",
		"ct_rangierkran",
		"ct_triebwerk",
		"ct_steuerduese",
		"ct_ladeplan",
		"ct_scheinwerfer"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"ct_container_rot": _container_rot(k)
		"ct_container_gelb": _container_gelb(k)
		"ct_container_blau": _container_blau(k)
		"ct_container_kuehl": _container_kuehl(k)
		"ct_klammer": _klammer(k)
		"ct_rangierkran": _rangierkran(k)
		"ct_triebwerk": _triebwerk(k)
		"ct_steuerduese": _steuerduese(k)
		"ct_ladeplan": _ladeplan(k)
		"ct_scheinwerfer": _scheinwerfer(k)
	return k.recenter()


# Gemeinsame Beschlaege und Leitungen.

static func _zyl(k: MeshKit, p: Vector3, d: Vector3, r: float, h: float, n: int, b: float) -> void:
	k.push_dir(p, d).cyl(r, h, n, b).pop()


static func _rohr(k: MeshKit, a: Vector3, b: Vector3, r: float, n: int = 8) -> void:
	k.tube(PackedVector3Array([a, b]), r, n)


static func _strebe(k: MeshKit, a: Vector3, b: Vector3, w: float, t: float) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), t), minf(w, t) * 0.13)
	k.pop()


static func _ring(k: MeshKit, ri: float, ra: float, y0: float, y1: float, n: int) -> void:
	k.lathe(PackedVector2Array([
		Vector2(ri, y0),
		Vector2(ra, y0),
		Vector2(ra, y1),
		Vector2(ri, y1),
		Vector2(ri, y0)
	]), n, 25.0)


static func _schrauben_vorn(k: MeshKit, x: float, y: float, z: float, r: float) -> void:
	k.mat(METALL, 0.82, 0.39)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.bolt(Vector3(x * sx, y * sy, z), Vector3.FORWARD, r)


# Massive Siebensegment-Ziffern bleiben auch nach einem Schnitt geschlossen.
# Lokale Vorderseite -Z.

static func _nummer(k: MeshKit, nummer: String, hoehe: float, tiefe: float) -> void:
	const MASKEN := [63, 6, 91, 79, 102, 109, 125, 7, 127, 111]
	var schritt := hoehe * 0.72
	var dicke := hoehe * 0.105
	var breite := hoehe * 0.53
	var laenge := hoehe * 0.39
	for i: int in nummer.length():
		var maske: int = MASKEN[nummer.substr(i, 1).to_int()]
		var x := (float(nummer.length() - 1) * 0.5 - i) * schritt
		for j: int in 7:
			if (maske & (1 << j)) == 0:
				continue
			var p := Vector3(x, 0, 0)
			var groesse := Vector3(breite, dicke, tiefe)
			match j:
				0:
					p.y = hoehe * 0.45
				1, 2:
					p.x -= breite * 0.5
					p.y = hoehe * (0.225 if j == 1 else -0.225)
					groesse = Vector3(dicke, laenge, tiefe)
				3:
					p.y = -hoehe * 0.45
				4, 5:
					p.x += breite * 0.5
					p.y = hoehe * (-0.225 if j == 4 else 0.225)
					groesse = Vector3(dicke, laenge, tiefe)
				6:
					p.y = 0.0
			k.box(groesse, 0.0, p)


#Containerfamilie. Die Seitenwaende bestehen aus einem gefalteten,
#geschlossenen Blechquerschnitt mit lokal eingedrueckten Sicken.

static func _container_rot(k: MeshKit) -> void:
	_container(k, Color("a74d40"), Color("723a34"), "2714", 0)


static func _container_gelb(k: MeshKit) -> void:
	_container(k, Color("c9a344"), Color("8c682c"), "5082", 1)


static func _container_blau(k: MeshKit) -> void:
	_container(k, Color("42758b"), Color("305365"), "9361", 2)


static func _container_kuehl(k: MeshKit) -> void:
	_container(k, Color("dedfd4"), Color("899e9b"), "0648", 3)


static func _wellwand(k: MeshKit, seite: float, variante: int) -> void:
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()
	var anzahl := 19 if variante != 3 else 14
	var schritt := 5.60 / anzahl
	var beule := 4 + variante * 3
	if seite < 0.0:
		beule = anzahl - 4 - variante
	for i: int in anzahl:
		var z := -2.80 + i * schritt
		var druck := 0.0
		if i == beule:
			druck = 0.072 if variante != 3 else 0.025
		elif absi(i - beule) == 1:
			druck = 0.026
		var tief := 1.174 - druck * 0.48
		var hoch := 1.241 - druck
		if variante == 3:
			tief = 1.196 - druck * 0.4
			hoch = 1.232 - druck
		var versatz := 0.045 if i == beule else 0.0
		for q: Vector2 in [
			Vector2(0.0, tief),
			Vector2(0.19 + versatz, tief),
			Vector2(0.34 + versatz, hoch),
			Vector2(0.78, hoch),
			Vector2(0.93, tief)
		]:
			var u := z + q.x * schritt
			aussen.push_back(Vector2(u, q.y))
			innen.push_back(Vector2(u, q.y - 0.050))
	aussen.push_back(Vector2(2.80, 1.174 if variante != 3 else 1.196))
	innen.push_back(Vector2(2.80, 1.124 if variante != 3 else 1.146))
	innen.reverse()
	aussen.append_array(innen)
	var achsen := Basis(Vector3.BACK, Vector3.RIGHT * seite, Vector3.UP * seite)
	k.push_x(Transform3D(achsen, Vector3.ZERO))
	k.extrude(aussen, 2.306, 0.0, 18.0)
	k.pop()


static func _eckbeschlag(k: MeshKit, sx: float, sy: float, sz: float) -> void:
	var p := Vector3(sx * 1.194, sy * 1.194, sz * 2.888)
	k.mat(KANTE, 0.72, 0.51)
	k.push(p)
	k.frame(
		MeshKit.round_rect(0.212, 0.212, 0.029, 2),
		MeshKit.round_rect(0.082, 0.130, 0.032, 2),
		0.224
	)
	k.pop()
	# Eingelassene Rueckwand der Beschlagtasche.
	k.mat(EISEN, 0.65, 0.66)
	k.box(Vector3(0.126, 0.166, 0.046), 0.007, p - Vector3(0, 0, sz * 0.073))


static func _container(k: MeshKit, lack: Color, dunkel: Color, nummer: String, variante: int) -> void:
	var kuehl := variante == 3
	# Boden mit querliegenden Lasttraegern und durchgehendes Dach.
	k.mat(dunkel, 0.44, 0.66)
	k.box(Vector3(2.342, 0.106, 5.71), 0.013, Vector3(0, -1.148, 0))
	k.mat(lack, 0.36, 0.62)
	k.box(Vector3(2.354, 0.074, 5.69), 0.012, Vector3(0, 1.148, 0))
	for i: int in 13:
		var z := -2.58 + i * 0.43
		k.mat(lack, 0.4, 0.64)
		k.box(Vector3(2.31, 0.066, 0.172), 0.023, Vector3(0, 1.211, z))
		k.mat(STAHL, 0.62, 0.59)
		k.box(Vector3(2.35, 0.090, 0.112), 0.011, Vector3(0, -1.225, z))
	for sx: float in [-1.0, 1.0]:
		k.mat(lack, 0.38, 0.63)
		_wellwand(k, sx, variante)
		for sy: float in [-1.0, 1.0]:
			k.mat(dunkel, 0.53, 0.58)
			k.box(Vector3(0.161, 0.157, 5.69), 0.018, Vector3(sx * 1.181, sy * 1.184, 0))
			k.mat(lack, 0.44, 0.57)
			k.box(Vector3(0.064, 0.126, 5.59), 0.009, Vector3(sx * 1.244, sy * 1.190, 0))
			for sz: float in [-1.0, 1.0]:
				_eckbeschlag(k, sx, sy, sz)
		for sz: float in [-1.0, 1.0]:
			k.mat(dunkel, 0.55, 0.57)
			k.box(Vector3(0.176, 2.30, 0.182), 0.017, Vector3(sx * 1.184, 0, sz * 2.842))
			k.mat(lack, 0.4, 0.59)
			k.box(Vector3(0.057, 2.22, 0.136), 0.008, Vector3(sx * 1.248, 0, sz * 2.844))
		# Seitliche Identifikation auf einer verschweissten Tafel.
		var schild_z := 1.78 if variante != 1 else -1.62
		k.push(Vector3(sx * 1.248, 0.616, schild_z), Vector3(0, -sx * 90.0, 0))
		k.mat(EISEN, 0.48, 0.54)
		k.box(Vector3(1.19, 0.433, 0.072), 0.015)
		k.mat(CREME, 0.17, 0.57)
		k.push(Vector3(0, 0.012, -0.043)).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 1))
		_nummer(k, nummer, 0.326, 0.032)
		k.pop().pop()
		k.pop()
		# Gabeltaschen im unteren Laengstraeger.
		for z: float in [-0.86, 0.86]:
			k.mat(GUMMI, 0.15, 0.83)
			k.box(Vector3(0.042, 0.085, 0.315), 0.006, Vector3(sx * 1.267, -1.185, z))
	for sz: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.mat(dunkel, 0.51, 0.59)
			k.box(Vector3(2.29, 0.158, 0.155), 0.015, Vector3(0, sy * 1.181, sz * 2.846))
	# Hintere Stirnwand.
	k.mat(lack, 0.4, 0.62)
	k.box(Vector3(2.29, 2.31, 0.091), 0.012, Vector3(0, 0, 2.809))
	for i: int in 8:
		k.box(Vector3(0.159, 2.19, 0.092), 0.024, Vector3(-0.967 + i * 0.276, 0, 2.883))
	if kuehl:
		_kuehlaggregat(k, nummer)
	else:
		_fluegeltueren(k, lack, dunkel, nummer, variante)


static func _fluegeltueren(k: MeshKit, lack: Color, dunkel: Color, nummer: String, variante: int) -> void:
	k.mat(GUMMI, 0.08, 0.83)
	k.box(Vector3(2.296, 2.30, 0.068), 0.013, Vector3(0, 0, -2.773))
	for s: float in [-1.0, 1.0]:
		var x := s * 0.556
		k.mat(lack, 0.39, 0.61)
		k.box(Vector3(1.082, 2.19, 0.095), 0.015, Vector3(x, 0, -2.817))
		for j: int in 5:
			var y := -0.857 + j * 0.422
			k.mat(dunkel, 0.42, 0.65)
			k.box(Vector3(0.964, 0.126, 0.064), 0.020, Vector3(x, y, -2.865))
		k.mat(KANTE, 0.71, 0.48)
		for y: float in [-0.841, 0.0, 0.841]:
			k.box(Vector3(0.237, 0.096, 0.062), 0.011, Vector3(s * 1.044, y, -2.886))
			_zyl(k, Vector3(s * 1.123, y, -2.918), Vector3.UP, 0.038, 0.154, 8, 0.004)
		for dx: float in [0.254, 0.819]:
			var barre := s * dx
			k.mat(METALL, 0.77, 0.41)
			_zyl(k, Vector3(barre, 0, -2.925), Vector3.UP, 0.025, 2.264, 10, 0.003)
			for y: float in [-1.067, -0.396, 0.411, 1.067]:
				k.mat(STAHL, 0.62, 0.51)
				k.box(Vector3(0.102, 0.086, 0.092), 0.011, Vector3(barre, y, -2.908))
			var griff_y := -0.315 if dx < 0.5 else -0.518
			k.mat(KANTE, 0.74, 0.42)
			k.box(Vector3(0.267, 0.052, 0.041), 0.009, Vector3(barre - s * 0.092, griff_y, -2.951))
			k.mat(GUMMI, 0.06, 0.83)
			k.box(Vector3(0.117, 0.063, 0.046), 0.012, Vector3(barre - s * 0.165, griff_y, -2.963))
	# Nummer und Pruefplakette zwischen den Verriegelungsstangen.
	k.mat(EISEN, 0.44, 0.56)
	k.box(Vector3(0.463, 0.263, 0.054), 0.008, Vector3(-0.534, 0.659, -2.876))
	k.mat(CREME, 0.15, 0.58)
	k.push(Vector3(-0.534, 0.659, -2.908))
	_nummer(k, nummer, 0.143, 0.030)
	k.pop()
	k.mat(OCKER if variante != 1 else STAHL, 0.38, 0.61)
	k.box(Vector3(0.282, 0.211, 0.052), 0.007, Vector3(0.538, 0.233, -2.882))
	k.mat(EISEN, 0.35, 0.68)
	for i: int in 3:
		k.box(Vector3(0.196 - 0.031 * i, 0.019, 0.030), 0.0, Vector3(0.538, 0.277 - i * 0.046, -2.908))


static func _kuehlaggregat(k: MeshKit, nummer: String) -> void:
	k.mat(EISEN, 0.54, 0.57)
	k.box(Vector3(2.307, 2.308, 0.152), 0.026, Vector3(0, 0, -2.744))
	k.mat(HELL, 0.35, 0.58)
	k.box(Vector3(2.124, 2.086, 0.127), 0.040, Vector3(0, 0, -2.827))
	k.mat(CREME, 0.38, 0.59)
	k.box(Vector3(2.048, 1.026, 0.093), 0.031, Vector3(0, 0.482, -2.879))
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.502, 0.478, -2.925))
		k.mat(GUMMI, 0.15, 0.78)
		_zyl(k, Vector3(0, 0, -0.003), Vector3.FORWARD, 0.416, 0.044, 24, 0.005)
		k.mat(STAHL, 0.71, 0.45)
		k.push_dir(Vector3.ZERO, Vector3.FORWARD)
		_ring(k, 0.374, 0.433, -0.009, 0.055, 24)
		k.pop()
		k.mat(KANTE, 0.67, 0.42)
		for i: int in 7:
			k.push(Vector3(0, 0, -0.031), Vector3(0, 0, i * 360.0 / 7.0))
			k.extrude(PackedVector2Array([
				Vector2(-0.044, 0.061),
				Vector2(0.035, 0.061),
				Vector2(0.115, 0.275),
				Vector2(0.084, 0.343),
				Vector2(-0.035, 0.346),
				Vector2(-0.067, 0.207)
			]), 0.034, 0.004)
			k.pop()
		k.mat(METALL, 0.68, 0.44)
		_zyl(k, Vector3(0, 0, -0.034), Vector3.FORWARD, 0.101, 0.068, 16, 0.008)
		k.mat(EISEN, 0.75, 0.48)
		for i: int in 3:
			k.push(Vector3(0, 0, -0.055), Vector3(0, 0, i * 60.0))
			k.box(Vector3(0.809, 0.026, 0.030), 0.004)
			k.pop()
		k.pop()
	# Lamellen des Waermetauschers.
	k.mat(DATEN, 0.53, 0.6)
	k.box(Vector3(1.248, 0.828, 0.084), 0.014, Vector3(0.340, -0.538, -2.896))
	k.mat(KANTE, 0.64, 0.49)
	for i: int in 9:
		k.push(Vector3(0.340, -0.870 + i * 0.083, -2.946), Vector3(-16, 0, 0))
		k.box(Vector3(1.182, 0.044, 0.075), 0.006)
		k.pop()
	k.mat(GRUEN, 0.4, 0.55)
	k.box(Vector3(0.585, 0.858, 0.109), 0.024, Vector3(-0.648, -0.538, -2.896))
	k.mat(GUMMI, 0.18, 0.74)
	k.box(Vector3(0.446, 0.215, 0.048), 0.011, Vector3(-0.648, -0.294, -2.952))
	k.mat(SCHIRM, 0.12, 0.28, 0.72)
	k.box(Vector3(0.369, 0.141, 0.033), 0.012, Vector3(-0.648, -0.294, -2.974))
	k.mat(EISEN, 0.3, 0.51)
	k.push(Vector3(-0.648, -0.294, -2.984))
	_nummer(k, "18", 0.091, 0.030)
	k.pop()
	k.mat(CREME, 0.3, 0.57)
	k.push(Vector3(-0.648, -0.551, -2.951))
	_nummer(k, nummer, 0.129, 0.030)
	k.pop()
	for i: int in 3:
		k.mat(WASSER if i == 0 else (STROM if i == 1 else DATEN), 0.25, 0.59)
		_zyl(k, Vector3(-0.796 + i * 0.148, -0.794, -2.956), Vector3.FORWARD, 0.046, 0.070, 10, 0.005)


# Zwei nach innen greifende, geschmiedete Haken auf einer gemeinsamen Welle.

static func _klammer(k: MeshKit) -> void:
	k.mat(STAHL, 0.64, 0.51)
	k.box(Vector3(1.4, 0.076, 0.6), 0.021, Vector3(0, -0.212, 0))
	k.mat(ORANGE, 0.47, 0.56)
	k.box(Vector3(1.255, 0.092, 0.477), 0.024, Vector3(0, -0.145, 0))
	k.mat(EISEN, 0.72, 0.48)
	k.box(Vector3(1.047, 0.059, 0.323), 0.012, Vector3(0, -0.085, 0))
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.224, 0.224]:
			k.mat(METALL, 0.82, 0.38)
			k.bolt(Vector3(s * 0.630, -0.175, z), Vector3.UP, 0.033)
		k.push(Vector3(s * 0.403, 0, 0), Vector3.ZERO, Vector3(s, 1, 1))
		k.mat(ORANGE, 0.47, 0.52)
		for z: float in [-0.151, 0.151]:
			k.push(Vector3(0, 0, z))
			k.extrude(PackedVector2Array([
				Vector2(-0.139, -0.125),
				Vector2(0.154, -0.125),
				Vector2(0.125, 0.034),
				Vector2(0.058, 0.105),
				Vector2(-0.054, 0.105),
				Vector2(-0.124, 0.021)
			]), 0.078, 0.009)
			k.pop()
		k.mat(ORANGE, 0.52, 0.47)
		k.extrude(PackedVector2Array([
			Vector2(-0.099, -0.069),
			Vector2(0.079, -0.075),
			Vector2(0.124, 0.025),
			Vector2(0.124, 0.174),
			Vector2(0.057, 0.250),
			Vector2(-0.181, 0.250),
			Vector2(-0.235, 0.204),
			Vector2(-0.235, 0.125),
			Vector2(-0.167, 0.125),
			Vector2(-0.136, 0.157),
			Vector2(-0.024, 0.157),
			Vector2(0.003, 0.120),
			Vector2(-0.017, 0.055)
		]), 0.239, 0.012)
		k.mat(EISEN, 0.81, 0.43)
		_zyl(k, Vector3(0, 0.008, 0), Vector3.BACK, 0.065, 0.440, 16, 0.005)
		for z: float in [-0.222, 0.222]:
			k.mat(KANTE, 0.8, 0.4)
			_zyl(k, Vector3(0, 0.008, z), Vector3.BACK, 0.080, 0.042, 16, 0.005)
			k.mat(EISEN, 0.84, 0.39)
			_zyl(k, Vector3(0, 0.008, z * 1.112), Vector3.BACK, 0.044, 0.032, 6, 0.003)
		k.mat(METALL, 0.83, 0.39)
		k.box(Vector3(0.137, 0.033, 0.194), 0.005, Vector3(-0.093, 0.153, 0))
		k.pop()
	k.mat(GRUEN, 0.51, 0.51)
	k.box(Vector3(0.300, 0.117, 0.356), 0.022, Vector3(0, -0.050, 0))
	k.mat(GUMMI, 0.16, 0.75)
	k.box(Vector3(0.178, 0.053, 0.047), 0.009, Vector3(0, -0.045, -0.181))
	k.mat(SCHIRM, 0.1, 0.35, 0.69)
	k.box(Vector3(0.113, 0.032, 0.033), 0.006, Vector3(0, -0.045, -0.201))
	k.mat(STROM, 0.24, 0.58)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.072, -0.083, 0.153),
		Vector3(-0.125, -0.042, 0.217),
		Vector3(-0.228, -0.059, 0.231),
		Vector3(-0.311, -0.106, 0.168)
	]), 3), 0.017, 8)


# Schienenportal mit zwei Fahrwerken, aufgesetzter Laufkatze und abgesenktem Spreader.

static func _rangierkran(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 2.027
		k.mat(STAHL, 0.6, 0.53)
		k.box(Vector3(0.449, 0.176, 2.0), 0.033, Vector3(x, -1.112, 0))
		k.mat(EISEN, 0.68, 0.57)
		k.box(Vector3(0.355, 0.184, 1.832), 0.022, Vector3(x, -0.998, 0))
		for sz: float in [-1.0, 1.0]:
			var z := sz * 0.715
			k.mat(GUMMI, 0.12, 0.79)
			_zyl(k, Vector3(x, -1.032, z), Vector3.RIGHT, 0.156, 0.443, 16, 0.010)
			k.mat(KANTE, 0.73, 0.43)
			_zyl(k, Vector3(x + s * 0.217, -1.032, z), Vector3.RIGHT, 0.109, 0.061, 12, 0.007)
			k.mat(EISEN, 0.78, 0.41)
			_zyl(k, Vector3(x + s * 0.248, -1.032, z), Vector3.RIGHT, 0.053, 0.045, 8, 0.004)
			var a := Vector3(x, -0.974, sz * 0.722)
			var b := Vector3(s * 1.893, 0.784, sz * 0.397)
			k.mat(CREME, 0.43, 0.58)
			_strebe(k, a, b, 0.205, 0.220)
			k.mat(STAHL, 0.57, 0.54)
			_strebe(k, Vector3(x, -0.847, sz * 0.692), Vector3(s * 1.91, 0.631, -sz * 0.343), 0.085, 0.089)
			k.mat(ORANGE, 0.48, 0.53)
			k.box(Vector3(0.352, 0.198, 0.348), 0.026, Vector3(x, -0.884, sz * 0.708))
			k.mat(KANTE, 0.72, 0.45)
			k.bolt(Vector3(x + s * 0.171, -0.884, sz * 0.708), Vector3(s, 0, 0), 0.039)
		k.mat(STAHL, 0.6, 0.54)
		k.box(Vector3(0.258, 0.18, 1.177), 0.017, Vector3(s * 1.895, 0.715, 0))
		k.mat(ORANGE, 0.45, 0.51)
		k.box(Vector3(0.164, 0.338, 1.107), 0.016, Vector3(s * 2.218, 0.894, 0))
	# Zwei geschweisste I-Traeger.
	for sz: float in [-1.0, 1.0]:
		var z := sz * 0.397
		k.mat(STAHL, 0.62, 0.54)
		k.box(Vector3(4.44, 0.272, 0.100), 0.011, Vector3(0, 0.891, z))
		for y: float in [0.754, 1.028]:
			k.mat(KANTE, 0.61, 0.5)
			k.box(Vector3(4.479, 0.073, 0.245), 0.011, Vector3(0, y, z))
		k.mat(CREME, 0.41, 0.58)
		for i: int in 11:
			k.box(Vector3(0.062, 0.237, 0.182), 0.006, Vector3(-2.01 + i * 0.402, 0.890, z))
	# Fest verlegter Stromstrang am hinteren Haupttraeger.
	k.mat(STROM, 0.25, 0.59)
	_rohr(k, Vector3(-2.158, 0.886, 0.467), Vector3(2.158, 0.886, 0.467), 0.027, 10)
	# Laufkatze mit Motor, Trommel und Kopfplatten.
	var mitte := 0.214
	k.push(Vector3(mitte, 0, 0))
	k.mat(GRUEN, 0.48, 0.55)
	k.box(Vector3(1.365, 0.145, 1.168), 0.023, Vector3(0, 1.1275, 0))
	k.mat(EISEN, 0.64, 0.52)
	k.box(Vector3(1.276, 0.134, 1.107), 0.016, Vector3(0, 0.687, 0))
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.47, 0.53)
		k.box(Vector3(0.171, 0.441, 0.168), 0.015, Vector3(s * 0.562, 0.882, -0.551))
		k.box(Vector3(0.171, 0.441, 0.168), 0.015, Vector3(s * 0.562, 0.882, 0.551))
		k.mat(STAHL, 0.62, 0.49)
		_zyl(k, Vector3(s * 0.520, 0.624, 0), Vector3.RIGHT, 0.174, 0.112, 16, 0.009)
	k.mat(METALL, 0.77, 0.43)
	_zyl(k, Vector3(0, 0.623, 0), Vector3.RIGHT, 0.121, 1.059, 20, 0.008)
	k.mat(DATEN, 0.52, 0.64)
	for i: int in 9:
		_zyl(k, Vector3(-0.405 + i * 0.102, 0.623, 0), Vector3.RIGHT, 0.137, 0.057, 12, 0.003)
	k.mat(GRUEN, 0.43, 0.55)
	k.box(Vector3(0.545, 0.281, 0.279), 0.029, Vector3(-0.061, 0.854, -0.573))
	k.mat(GUMMI, 0.09, 0.79)
	k.box(Vector3(0.353, 0.146, 0.044), 0.009, Vector3(-0.061, 0.854, -0.716))
	k.mat(SCHIRM, 0.13, 0.31, 0.55)
	k.box(Vector3(0.261, 0.073, 0.035), 0.007, Vector3(-0.061, 0.854, -0.744))
	# Vier unabhaengige, leicht gespreizte Tragseile.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var oben := Vector3(sx * 0.519, 0.666, sz * 0.431)
			var unten := Vector3(sx * 1.185, -0.628, sz * 0.621)
			k.mat(METALL, 0.82, 0.43)
			_rohr(k, oben, unten, 0.021, 8)
			k.mat(EISEN, 0.72, 0.46)
			_zyl(k, oben, Vector3.RIGHT, 0.083, 0.114, 12, 0.006)
			k.mat(ORANGE, 0.48, 0.51)
			_zyl(k, unten, Vector3.BACK, 0.092, 0.137, 12, 0.007)
			k.mat(STAHL, 0.61, 0.53)
			k.box(Vector3(0.191, 0.162, 0.164), 0.016, Vector3(sx * 1.185, -0.698, sz * 0.621))
			k.mat(ORANGE, 0.48, 0.52)
			k.box(Vector3(0.215, 0.178, 0.210), 0.018, Vector3(sx * 1.209, -0.859, sz * 0.621))
			k.mat(EISEN, 0.78, 0.46)
			_zyl(k, Vector3(sx * 1.209, -0.965, sz * 0.621), Vector3.UP, 0.061, 0.109, 8, 0.005)
			k.box(Vector3(0.151, 0.058, 0.079), 0.009, Vector3(sx * 1.209, -1.021, sz * 0.621))
	for s: float in [-1.0, 1.0]:
		k.mat(OCKER, 0.49, 0.55)
		k.box(Vector3(2.602, 0.148, 0.143), 0.014, Vector3(0, -0.748, s * 0.621))
		k.box(Vector3(0.160, 0.157, 1.321), 0.014, Vector3(s * 1.177, -0.747, 0))
		k.mat(STAHL, 0.55, 0.52)
		_strebe(k, Vector3(s * 1.12, -0.752, -0.58), Vector3(s * 0.283, -0.752, 0.58), 0.084, 0.088)
	k.mat(EISEN, 0.61, 0.5)
	k.box(Vector3(0.465, 0.153, 1.272), 0.019, Vector3(0, -0.748, 0))
	k.pop()


# Hohle Duesenglocke. Alle Drehprofile liegen lokal entlang Y.
# Die Transformation richtet die Austrittsoeffnung nach +Z.

static func _triebwerk(k: MeshKit) -> void:
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	# Offener Montageflansch und abgestufte Brennkammer.
	k.mat(STAHL, 0.75, 0.46)
	_ring(k, 0.432, 1.054, -2.0, -1.823, 32)
	k.mat(KANTE, 0.79, 0.4)
	_ring(k, 0.724, 0.937, -1.848, -1.727, 28)
	k.mat(EISEN, 0.73, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(0.428, -1.930),
		Vector2(0.704, -1.930),
		Vector2(0.777, -1.773),
		Vector2(0.777, -1.254),
		Vector2(0.708, -1.055),
		Vector2(0.584, -0.864),
		Vector2(0.537, -0.673),
		Vector2(0.430, -0.673),
		Vector2(0.458, -0.913),
		Vector2(0.551, -1.138),
		Vector2(0.591, -1.323),
		Vector2(0.591, -1.739),
		Vector2(0.428, -1.810),
		Vector2(0.428, -1.930)
	]), 32, 34.0)
	# Durchgehende Glockenwand mit parallel gefuehrter Innenseite.
	k.mat(Color("69777b"), 0.78, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0.526, -0.803),
		Vector2(0.553, -0.620),
		Vector2(0.604, -0.401),
		Vector2(0.713, -0.154),
		Vector2(0.864, 0.131),
		Vector2(1.045, 0.464),
		Vector2(1.192, 0.779),
		Vector2(1.308, 1.086),
		Vector2(1.393, 1.401),
		Vector2(1.443, 1.704),
		Vector2(1.458, 1.907),
		Vector2(1.355, 1.907),
		Vector2(1.341, 1.720),
		Vector2(1.292, 1.427),
		Vector2(1.209, 1.118),
		Vector2(1.094, 0.814),
		Vector2(0.951, 0.506),
		Vector2(0.772, 0.174),
		Vector2(0.619, -0.112),
		Vector2(0.508, -0.367),
		Vector2(0.452, -0.597),
		Vector2(0.422, -0.803),
		Vector2(0.526, -0.803)
	]), 40, 35.0)
	# Russgeschwaerzter, umgelegter Austrittsrand.
	k.mat(RUSS, 0.48, 0.86)
	k.lathe(PackedVector2Array([
		Vector2(1.408, 1.728),
		Vector2(1.470, 1.728),
		Vector2(1.500, 1.774),
		Vector2(1.500, 1.961),
		Vector2(1.464, 2.000),
		Vector2(1.344, 2.000),
		Vector2(1.323, 1.965),
		Vector2(1.323, 1.814),
		Vector2(1.369, 1.776),
		Vector2(1.408, 1.728)
	]), 40, 26.0)
	k.mat(Color("4a4b49"), 0.71, 0.62)
	_ring(k, 1.439, 1.483, 1.686, 1.756, 40)
	# Verstaerkungsringe an Hals und Kammer.
	k.mat(KANTE, 0.8, 0.43)
	_ring(k, 0.504, 0.631, -0.771, -0.632, 28)
	_ring(k, 0.741, 0.837, -1.598, -1.489, 28)
	_ring(k, 0.734, 0.842, -1.309, -1.204, 28)
	k.mat(Color("80684d"), 0.73, 0.53)
	_ring(k, 0.673, 0.772, -0.202, -0.126, 32)
	_ring(k, 1.019, 1.108, 0.452, 0.524, 32)
	# Laengsrippen folgen exakt der Kontur der Glocke.
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30.0, 0))
		k.mat(Color("9a7850"), 0.68, 0.52)
		k.tube(PackedVector3Array([
			Vector3(0.574, -0.651, 0),
			Vector3(0.623, -0.399, 0),
			Vector3(0.731, -0.151, 0),
			Vector3(0.882, 0.129, 0),
			Vector3(1.061, 0.461, 0),
			Vector3(1.210, 0.779, 0),
			Vector3(1.325, 1.085, 0),
			Vector3(1.411, 1.402, 0),
			Vector3(1.460, 1.727, 0)
		]), 0.029, 7)
		k.pop()
	k.mat(METALL, 0.83, 0.42)
	for i: int in 12:
		var d := Vector2.from_angle(TAU * i / 12.0) * 0.939
		k.bolt(Vector3(d.x, -1.829, d.y), Vector3.UP, 0.043)
	# Ringverteiler mit abzweigender Treibstoffleitung.
	k.mat(TREIBSTOFF, 0.4, 0.54)
	k.push(Vector3(0, -1.391, 0)).torus(0.816, 0.065, 28, 8).pop()
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.796, -1.391, 0),
		Vector3(1.011, -1.391, 0),
		Vector3(1.131, -1.514, 0),
		Vector3(1.131, -1.788, 0),
		Vector3(1.024, -1.899, 0),
		Vector3(0.899, -1.899, 0)
	]), 3), 0.080, 10)
	k.mat(KANTE, 0.75, 0.42)
	_zyl(k, Vector3(1.131, -1.638, 0), Vector3.UP, 0.110, 0.123, 12, 0.008)
	k.mat(ORANGE, 0.44, 0.54)
	k.box(Vector3(0.383, 0.101, 0.173), 0.013, Vector3(0.962, -1.653, 0))
	k.pop()


# Vier kleine, offene Lageduesen mit einer gemeinsamen Versorgungsplatte.

static func _steuerduese(k: MeshKit) -> void:
	k.mat(STAHL, 0.6, 0.54)
	k.box(Vector3(1.0, 0.110, 0.807), 0.026, Vector3(0, -0.395, 0.0965))
	k.mat(EISEN, 0.64, 0.53)
	k.box(Vector3(0.905, 0.712, 0.532), 0.048, Vector3(0, 0.005, 0.206))
	k.mat(HELL, 0.4, 0.59)
	k.box(Vector3(0.942, 0.741, 0.342), 0.041, Vector3(0, 0.069, 0.067))
	k.mat(KANTE, 0.62, 0.47)
	k.box(Vector3(0.912, 0.075, 0.470), 0.015, Vector3(0, 0.4125, 0.142))
	k.mat(STAHL, 0.69, 0.47)
	k.box(Vector3(0.923, 0.749, 0.090), 0.023, Vector3(0, 0.039, -0.122))
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector3(sx * 0.222, 0.041 + sy * 0.183, -0.156)
			k.push_dir(p, Vector3.FORWARD)
			k.mat(EISEN, 0.73, 0.52)
			_ring(k, 0.067, 0.162, -0.015, 0.077, 16)
			k.mat(METALL, 0.78, 0.43)
			k.lathe(PackedVector2Array([
				Vector2(0.105, 0.048),
				Vector2(0.109, 0.105),
				Vector2(0.107, 0.149),
				Vector2(0.132, 0.208),
				Vector2(0.166, 0.270),
				Vector2(0.181, 0.325),
				Vector2(0.137, 0.325),
				Vector2(0.125, 0.280),
				Vector2(0.092, 0.222),
				Vector2(0.067, 0.159),
				Vector2(0.065, 0.048),
				Vector2(0.105, 0.048)
			]), 16, 32.0)
			k.mat(RUSS, 0.5, 0.79)
			_ring(k, 0.132, 0.186, 0.300, 0.344, 16)
			k.mat(OCKER, 0.6, 0.5)
			_ring(k, 0.097, 0.126, 0.090, 0.131, 16)
			k.pop()
		k.mat(TREIBSTOFF, 0.36, 0.58)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(sx * 0.250, -0.289, 0.417),
			Vector3(sx * 0.363, -0.235, 0.427),
			Vector3(sx * 0.380, 0.047, 0.425),
			Vector3(sx * 0.365, 0.243, 0.421),
			Vector3(sx * 0.273, 0.283, 0.353)
		]), 3), 0.027, 8)
		k.mat(METALL, 0.77, 0.44)
		for z: float in [-0.226, 0.400]:
			k.bolt(Vector3(sx * 0.442, -0.345, z), Vector3.UP, 0.026)
	k.mat(GRUEN, 0.46, 0.54)
	k.box(Vector3(0.328, 0.388, 0.111), 0.022, Vector3(0, 0.035, 0.425))
	k.mat(DATEN, 0.33, 0.64)
	for y: float in [-0.065, 0.024, 0.113]:
		k.box(Vector3(0.247, 0.036, 0.042), 0.004, Vector3(0, y, 0.469))


# Stauplan mit zwei Ladebaenken, zentralem Rueckgrat und farbigen Steckkarten.

static func _ladeplan(k: MeshKit) -> void:
	k.mat(STAHL, 0.53, 0.54)
	k.box(Vector3(1.8, 1.2, 0.065), 0.021, Vector3(0, 0, 0.0275))
	k.mat(CREME, 0.25, 0.65)
	k.box(Vector3(1.725, 1.125, 0.041), 0.014, Vector3(0, 0, 0.0035))
	k.mat(EISEN, 0.5, 0.54)
	k.push(Vector3(0, 0, -0.015))
	k.frame(
		MeshKit.round_rect(1.758, 1.157, 0.044, 3),
		MeshKit.round_rect(1.673, 1.072, 0.025, 3),
		0.061
	)
	k.pop()
	k.mat(Color("34484a"), 0.28, 0.64)
	k.box(Vector3(1.578, 0.773, 0.038), 0.011, Vector3(0, -0.016, -0.021))
	k.mat(KANTE, 0.56, 0.51)
	k.box(Vector3(1.483, 0.066, 0.032), 0.005, Vector3(0, -0.016, -0.039))
	var farben: Array[Color] = [
		Color("a74d40"),
		Color("c9a344"),
		Color("42758b"),
		Color("d6ded1"),
		Color("54816a"),
		Color("637379")
	]
	var plan := PackedInt32Array([
		0, 0, 2, 1, 1, 3, 4, 2, 5, 3,
		2, 1, 2, 0, 5, 3, 4, 4, 0, 1,
		4, 4, 1, 3, 0, 2, 2, 5, 1, 0,
		3, 0, 5, 3, 1, 1, 2, 0, 4, 4
	])
	for reihe: int in 4:
		var y := 0.253 - reihe * 0.153
		if reihe >= 2:
			y -= 0.079
		for spalte: int in 10:
			var x := 0.667 - spalte * 0.148
			var index := plan[reihe * 10 + spalte]
			k.mat(farben[index], 0.21, 0.57)
			if index == 5:
				k.push(Vector3(x, y, -0.040))
				k.frame(
					MeshKit.round_rect(0.132, 0.129, 0.010, 1),
					MeshKit.round_rect(0.086, 0.083, 0.007, 1),
					0.032
				)
				k.pop()
			else:
				k.box(Vector3(0.132, 0.129, 0.036), 0.006, Vector3(x, y, -0.042))
	# Legendenleiste mit Farbfeldern und kurzen Indexstrichen.
	for i: int in 5:
		var x := 0.665 - i * 0.282
		k.mat(farben[i], 0.23, 0.58)
		k.box(Vector3(0.090, 0.071, 0.036), 0.006, Vector3(x, -0.469, -0.030))
		k.mat(EISEN, 0.35, 0.6)
		for j: int in 2:
			k.box(Vector3(0.112 - j * 0.025, 0.013, 0.030), 0.0, Vector3(x - 0.129, -0.456 - j * 0.029, -0.029))
	# Kopfleiste, Decknummer und vereinfachte Schiffssilhouette.
	k.mat(GRUEN, 0.39, 0.54)
	k.box(Vector3(0.373, 0.115, 0.037), 0.009, Vector3(-0.567, 0.447, -0.029))
	k.mat(CREME, 0.12, 0.61)
	k.push(Vector3(-0.567, 0.447, -0.045))
	_nummer(k, "04", 0.086, 0.030)
	k.pop()
	k.mat(STAHL, 0.48, 0.51)
	k.box(Vector3(0.852, 0.042, 0.033), 0.005, Vector3(0.198, 0.445, -0.029))
	k.box(Vector3(0.120, 0.106, 0.036), 0.009, Vector3(-0.218, 0.445, -0.031))
	k.push(Vector3(0.655, 0.445, -0.030))
	k.extrude(PackedVector2Array([
		Vector2(-0.065, -0.052),
		Vector2(0.022, -0.052),
		Vector2(0.093, -0.021),
		Vector2(0.093, 0.021),
		Vector2(0.022, 0.052),
		Vector2(-0.065, 0.052)
	]), 0.035, 0.004)
	k.pop()
	_schrauben_vorn(k, 0.850, 0.551, -0.041, 0.014)


# Zwei einzeln eingefasste Reflektoren im schwenkbaren Montagebuegel.

static func _scheinwerfer(k: MeshKit) -> void:
	k.mat(STAHL, 0.66, 0.5)
	k.box(Vector3(0.702, 0.076, 0.441), 0.020, Vector3(0, -0.362, 0.047))
	k.mat(EISEN, 0.68, 0.51)
	_zyl(k, Vector3(0, -0.301, 0.050), Vector3.UP, 0.174, 0.089, 20, 0.009)
	k.mat(KANTE, 0.7, 0.45)
	_zyl(k, Vector3(0, -0.258, 0.050), Vector3.UP, 0.129, 0.067, 20, 0.007)
	k.mat(ORANGE, 0.46, 0.54)
	k.box(Vector3(0.767, 0.080, 0.162), 0.015, Vector3(0, -0.214, 0.050))
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.46, 0.52)
		k.box(Vector3(0.058, 0.457, 0.162), 0.014, Vector3(s * 0.354, -0.013, 0.050))
		k.mat(EISEN, 0.73, 0.44)
		_zyl(k, Vector3(s * 0.353, 0.180, 0.050), Vector3.RIGHT, 0.086, 0.094, 16, 0.007)
		k.mat(METALL, 0.8, 0.4)
		_zyl(k, Vector3(s * 0.381, 0.180, 0.050), Vector3.RIGHT, 0.046, 0.037, 8, 0.004)
		for z: float in [-0.104, 0.193]:
			k.bolt(Vector3(s * 0.273, -0.327, z), Vector3.UP, 0.024)
	# Geteiltes Gehaeuse mit Kuehlrippen auf der Rueckseite.
	k.mat(HELL, 0.41, 0.56)
	k.box(Vector3(0.671, 0.402, 0.382), 0.045, Vector3(0, 0.180, 0.026))
	k.mat(STAHL, 0.61, 0.51)
	k.box(Vector3(0.635, 0.341, 0.100), 0.021, Vector3(0, 0.178, 0.229))
	k.mat(EISEN, 0.64, 0.53)
	for i: int in 8:
		k.box(Vector3(0.032, 0.251, 0.060), 0.006, Vector3(-0.2625 + i * 0.075, 0.180, 0.270))
	k.mat(CREME, 0.36, 0.58)
	k.box(Vector3(0.679, 0.046, 0.389), 0.010, Vector3(0, 0.377, -0.054))
	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(s * 0.167, 0.177, -0.139), Vector3.FORWARD)
		k.mat(GUMMI, 0.13, 0.76)
		_ring(k, 0.119, 0.161, -0.017, 0.071, 20)
		k.mat(KANTE, 0.79, 0.39)
		k.lathe(PackedVector2Array([
			Vector2(0.104, 0.012),
			Vector2(0.154, 0.012),
			Vector2(0.164, 0.087),
			Vector2(0.164, 0.142),
			Vector2(0.151, 0.161),
			Vector2(0.128, 0.161),
			Vector2(0.122, 0.134),
			Vector2(0.122, 0.089),
			Vector2(0.104, 0.012)
		]), 20, 27.0)
		k.mat(Color("eef4dd"), 0.13, 0.23, 0.92)
		k.lathe(PackedVector2Array([
			Vector2(0, 0.038),
			Vector2(0.119, 0.038),
			Vector2(0.131, 0.082),
			Vector2(0.129, 0.120),
			Vector2(0.102, 0.138),
			Vector2(0.059, 0.148),
			Vector2(0, 0.152)
		]), 20, 36.0)
		k.mat(Color("fff7d9"), 0.08, 0.19, 1.0)
		k.push(Vector3(0, 0.140, 0)).cyl(0.048, 0.035, 16, 0.007).pop()
		k.pop()
	k.mat(STROM, 0.22, 0.59)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.116, -0.289, 0.094),
		Vector3(0.168, -0.234, 0.181),
		Vector3(0.198, -0.112, 0.253),
		Vector3(0.181, -0.018, 0.240),
		Vector3(0.151, 0.047, 0.204)
	]), 3), 0.017, 8)

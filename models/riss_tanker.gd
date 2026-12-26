extends RefCounted

const CREME := Color("d9d3b9")
const HELL := Color("a8b8ac")
const STAHL := Color("5d7480")
const GRUEN := Color("436858")
const DUNKEL := Color("34464b")
const EISEN := Color("79858a")
const BLANK := Color("abb3af")
const GUMMI := Color("202729")
const ORANGE := Color("ea7a26")
const OCKER := Color("ba8b39")
const ROT := Color("c03a30")
const GELB := Color("d9a92e")
const BLAU := Color("2f7fb5")
const DATEN := Color("3f4a50")
const GLAS := Color("183e32")
const LICHT := Color("92e6a3")
const RUSS := Color("292b2c")


static func ids() -> PackedStringArray:
	return [
		"tk_kugeltank",
		"tk_ladearm",
		"tk_kuppler",
		"tk_triebwerk",
		"tk_pumpstand",
		"tk_steuerstand",
		"tk_schlauchtrommel",
		"tk_steg"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"tk_kugeltank": _kugeltank(k)
		"tk_ladearm": _ladearm(k)
		"tk_kuppler": _kuppler(k)
		"tk_triebwerk": _triebwerk(k)
		"tk_pumpstand": _pumpstand(k)
		"tk_steuerstand": _steuerstand(k)
		"tk_schlauchtrommel": _schlauchtrommel(k)
		"tk_steg": _steg(k)
	return k.recenter()


# Gemeinsame geschlossene Drehteile und Leitungen.

static func _zyl(k: MeshKit, p: Vector3, achse: Vector3, r: float, h: float, n: int = 16, fase: float = 0.005) -> void:
	k.push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _stab(k: MeshKit, a: Vector3, b: Vector3, r: float, n: int = 8) -> void:
	k.push_dir((a + b) * 0.5, b - a).cyl(r, a.distance_to(b), n, 0.0).pop()


static func _rohr(k: MeshKit, punkte: PackedVector3Array, r: float, n: int = 10, sub: int = 3) -> void:
	k.tube(MeshKit.smooth_points(punkte, sub), r, n, true)


static func _ring(k: MeshKit, p: Vector3, achse: Vector3, aussen: float, innen: float, tiefe: float, n: int = 24) -> void:
	var h := tiefe * 0.5
	k.push_dir(p, achse).lathe(PackedVector2Array([
		Vector2(innen, -h),
		Vector2(aussen, -h),
		Vector2(aussen, h),
		Vector2(innen, h),
		Vector2(innen, -h)
	]), n, 15.0).pop()


static func _wulst(k: MeshKit, p: Vector3, achse: Vector3, r: float, dicke: float, n: int = 24) -> void:
	k.push_dir(p, achse).torus(r, dicke, n, 6).pop()


static func _platte(k: MeshKit, p: Vector3, breite: float, hoehe: float, tiefe: float, radius: float) -> void:
	k.push(p).extrude(MeshKit.round_rect(breite, hoehe, radius, 3), tiefe, 0.006).pop()


# Die Schrift besteht aus in die Unterlage eingelassenen, massiven Stegen.
# Lokale Vorderseite ist -Z. Die Buchstaben werden aus Sicht des Spielers gelesen.

static func _schrift(k: MeshKit, wort: String, hoehe: float, p: Vector3, tiefe: float = 0.032) -> void:
	var px := hoehe / 7.0
	var breite := wort.length() * 6 - 1
	for i: int in range(wort.length()):
		var muster: String = MeshKit.FONT.get(wort[i].to_upper(), "")
		if muster.is_empty():
			continue
		for x: int in range(5):
			var bits := muster.substr(x * 2, 2).hex_to_int()
			var y := 0
			while y < 7:
				if (bits & (1 << y)) == 0:
					y += 1
					continue
				var ende := y
				while ende < 6 and (bits & (1 << (ende + 1))) != 0:
					ende += 1
				var cx := (float(breite) * 0.5 - float(i * 6 + x) - 0.5) * px
				var cy := (3.0 - float(y + ende) * 0.5) * px
				k.box(Vector3(px * 1.015, float(ende - y + 1) * px, tiefe), 0.0, p + Vector3(cx, cy, 0))
				y = ende + 1


static func _schraubkreis(k: MeshKit, p: Vector3, achse: Vector3, radius: float, anzahl: int, groesse: float) -> void:
	k.push_dir(p, achse)
	for i: int in range(anzahl):
		var a := TAU * float(i) / float(anzahl)
		_zyl(k, Vector3(cos(a) * radius, 0, sin(a) * radius), Vector3.UP, groesse, groesse * 1.1, 6, 0.002)
	k.pop()


static func _handrad(k: MeshKit, p: Vector3, r: float, farbe: Color) -> void:
	k.push(p, Vector3(-90, 0, 0))
	k.mat(farbe, 0.38, 0.56).torus(r, 0.019, 20, 6)
	for i: int in range(3):
		var a := TAU * float(i) / 3.0
		_stab(k, Vector3.ZERO, Vector3(cos(a) * r, 0, sin(a) * r), 0.016, 6)
	k.mat(EISEN, 0.8, 0.38).cyl(0.042, 0.065, 12, 0.004)
	k.mat(BLANK, 0.8, 0.32)
	_zyl(k, Vector3(0, 0.035, 0), Vector3.UP, 0.025, 0.028, 6, 0.002)
	k.pop()


# Rundinstrument mit versenktem Glas, Skalenstrichen und Zeiger.
# Der Bezugspunkt liegt auf der Vorderseite des tragenden Gehaeuses.

static func _anzeige(k: MeshKit, p: Vector3, r: float, winkel: float, leuchtend: bool) -> void:
	k.push(p)
	k.mat(DUNKEL, 0.65, 0.45)
	_zyl(k, Vector3(0, 0, -0.025), Vector3.FORWARD, r, 0.09, 20, 0.007)
	k.mat(BLANK, 0.8, 0.31)
	_ring(k, Vector3(0, 0, -0.069), Vector3.FORWARD, r * 0.98, r * 0.81, 0.046, 20)
	if leuchtend:
		k.mat(GLAS, 0.15, 0.24, 0.12)
	else:
		k.mat(CREME, 0.1, 0.49)
	_zyl(k, Vector3(0, 0, -0.065), Vector3.FORWARD, r * 0.835, 0.034, 20, 0.002)
	for i: int in range(11):
		var a := deg_to_rad(-125.0 + float(i) * 25.0)
		var d := Vector3(sin(a), cos(a), 0)
		var lang := 0.19 if i % 5 == 0 else 0.11
		if i >= 9:
			k.mat(ORANGE, 0.15, 0.6)
		elif leuchtend:
			k.mat(LICHT, 0.1, 0.4, 0.65)
		else:
			k.mat(DUNKEL, 0.25, 0.6)
		k.push(d * (r * (0.735 - lang * 0.5)) + Vector3(0, 0, -0.070), Vector3(0, 0, -rad_to_deg(a)))
		k.box(Vector3(r * 0.055, r * lang, 0.032), 0.0)
		k.pop()
	var nadel := Vector3(sin(deg_to_rad(winkel)), cos(deg_to_rad(winkel)), 0)
	k.mat(LICHT if leuchtend else ROT, 0.2, 0.43, 0.5 if leuchtend else 0.0)
	k.push(nadel * (r * 0.24) + Vector3(0, 0, -0.075), Vector3(0, 0, -winkel))
	k.box(Vector3(r * 0.065, r * 0.77, 0.032), 0.001)
	k.pop()
	k.mat(EISEN, 0.75, 0.35)
	_zyl(k, Vector3(0, 0, -0.083), Vector3.FORWARD, r * 0.115, 0.035, 10, 0.002)
	k.pop()


# Druckbehaelter mit umlaufender Arbeitsbuehne.

static func _kugeltank(k: MeshKit) -> void:
	var radius := 3.59
	k.mat(CREME, 0.32, 0.64).sphere(radius, 40, 24)

	# Die Naehte liegen auf den Breitenkreisen der Kugel.
	k.mat(Color("929d91"), 0.65, 0.48)
	for grad: float in [-60.0, -30.0, 30.0, 60.0]:
		var a := deg_to_rad(grad)
		_wulst(k, Vector3(0, radius * sin(a), 0), Vector3.UP, radius * cos(a) - 0.009, 0.034, 40)

	# Zwei durchgehende meridionale Schweissraupen.
	for a: float in [45.0, 135.0]:
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		_wulst(k, Vector3.ZERO, Vector3.RIGHT, 3.574, 0.032, 40)
		k.pop()

	k.mat(GRUEN, 0.43, 0.59)
	_ring(k, Vector3(0, -0.08, 0), Vector3.UP, 3.635, 3.51, 0.32, 40)
	k.mat(STAHL, 0.68, 0.48)
	_ring(k, Vector3(0, -0.105, 0), Vector3.UP, 4.1, 3.545, 0.13, 40)
	k.mat(OCKER, 0.45, 0.55)
	_ring(k, Vector3(0, -0.018, 0), Vector3.UP, 4.085, 4.015, 0.062, 40)

	for i: int in range(20):
		k.push(Vector3.ZERO, Vector3(0, float(i) * 18.0, 0))
		k.mat(STAHL, 0.63, 0.5)
		_stab(k, Vector3(3.43, -0.72, 0), Vector3(4.005, -0.115, 0), 0.065, 8)
		k.box(Vector3(0.49, 0.042, 0.075), 0.0, Vector3(3.79, -0.033, 0))
		k.mat(ORANGE if i % 5 == 0 else STAHL, 0.54, 0.5)
		_stab(k, Vector3(4.015, -0.105, 0), Vector3(4.015, 0.765, 0), 0.039, 8)
		k.pop()

	k.mat(STAHL, 0.65, 0.46)
	_wulst(k, Vector3(0, 0.365, 0), Vector3.UP, 4.015, 0.035, 40)
	k.mat(HELL, 0.5, 0.5)
	_wulst(k, Vector3(0, 0.755, 0), Vector3.UP, 4.015, 0.043, 40)

	# Mannloch, Flansch, Deckel und aufgeschweisster Buegel.
	k.mat(GRUEN, 0.52, 0.54)
	_zyl(k, Vector3(0, 3.59, 0), Vector3.UP, 0.62, 0.34, 24, 0.02)
	k.mat(EISEN, 0.77, 0.42)
	_zyl(k, Vector3(0, 3.755, 0), Vector3.UP, 0.72, 0.105, 24, 0.012)
	k.mat(GUMMI, 0.1, 0.84)
	_zyl(k, Vector3(0, 3.815, 0), Vector3.UP, 0.61, 0.055, 24, 0.004)
	k.mat(HELL, 0.5, 0.52)
	_zyl(k, Vector3(0, 3.86, 0), Vector3.UP, 0.585, 0.105, 24, 0.018)
	k.mat(BLANK, 0.8, 0.35)
	_schraubkreis(k, Vector3(0, 3.811, 0), Vector3.UP, 0.659, 10, 0.041)
	k.mat(ORANGE, 0.48, 0.51)
	k.tube(PackedVector3Array([
		Vector3(-0.25, 3.88, 0),
		Vector3(-0.25, 4.02, 0),
		Vector3(-0.19, 4.06, 0),
		Vector3(0.19, 4.06, 0),
		Vector3(0.25, 4.02, 0),
		Vector3(0.25, 3.88, 0)
	]), 0.04, 8)

	# Tief liegender roter Entnahmestutzen mit offener Muendung.
	k.mat(ROT, 0.5, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(0.265, -4.1),
		Vector2(0.48, -4.1),
		Vector2(0.48, -3.985),
		Vector2(0.345, -3.96),
		Vector2(0.345, -3.73),
		Vector2(0.53, -3.6),
		Vector2(0.53, -3.45),
		Vector2(0.265, -3.45),
		Vector2(0.265, -4.1)
	]), 24)
	k.mat(BLANK, 0.8, 0.38)
	_ring(k, Vector3(0, -3.82, 0), Vector3.UP, 0.382, 0.324, 0.075, 24)

	# Tangentiale Schilder mit tiefen, in die Kugel greifenden Sockeln.
	k.push(Vector3.ZERO, Vector3(-24, 0, 0))
	k.mat(GRUEN, 0.42, 0.61)
	_platte(k, Vector3(0, 0, -3.53), 1.75, 1.025, 0.325, 0.12)
	k.mat(CREME, 0.25, 0.58)
	_schrift(k, "H2", 0.76, Vector3(0, 0, -3.682), 0.046)
	k.pop()

	# Seitlicher Messstreifen, einzelne Markierungen folgen der Kruemmung.
	k.push(Vector3.ZERO, Vector3(0, 63, 0))
	for i: int in range(17):
		var grad := -48.0 + float(i) * 6.0
		k.push(Vector3.ZERO, Vector3(grad, 0, 0))
		k.mat(DUNKEL, 0.48, 0.54)
		k.box(Vector3(0.27, 0.394, 0.09), 0.0, Vector3(0, 0, -3.585))
		k.mat(ORANGE if i == 16 or i == 0 else CREME, 0.25, 0.56)
		var breite := 0.215 if i % 4 == 0 else 0.115
		k.box(Vector3(breite, 0.045, 0.04), 0.0, Vector3((0.215 - breite) * 0.5, 0, -3.62))
		k.pop()
	k.pop()


# Flach abgelegter, zweiteiliger Treibstoffarm.

static func _ladearm(k: MeshKit) -> void:
	k.mat(STAHL, 0.67, 0.49)
	k.box(Vector3(1.2, 0.14, 1.37), 0.028, Vector3(0, -0.73, 2.755))
	k.mat(GRUEN, 0.47, 0.58)
	_zyl(k, Vector3(0, -0.57, 2.72), Vector3.UP, 0.515, 0.24, 24, 0.017)
	k.mat(EISEN, 0.81, 0.39)
	_zyl(k, Vector3(0, -0.425, 2.72), Vector3.UP, 0.46, 0.095, 24, 0.009)
	k.mat(BLANK, 0.76, 0.4)
	_schraubkreis(k, Vector3(0, -0.372, 2.72), Vector3.UP, 0.402, 10, 0.034)

	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.48, 0.54)
		k.box(Vector3(0.105, 0.54, 0.62), 0.026, Vector3(s * 0.315, -0.18, 2.72))
		k.mat(STAHL, 0.66, 0.47)
		k.box(Vector3(0.135, 0.27, 4.74), 0.023, Vector3(s * 0.235, -0.095, 0.485))
		k.mat(HELL, 0.43, 0.59)
		k.box(Vector3(0.105, 0.22, 4.37), 0.018, Vector3(s * 0.19, 0.405, 0.195))

	# Geschlossene Querstege zwischen den Wangen.
	for z: float in [-1.48, -0.25, 0.98, 2.18]:
		k.mat(DUNKEL, 0.66, 0.48)
		k.box(Vector3(0.53, 0.12, 0.13), 0.012, Vector3(0, -0.13, z))
		k.mat(OCKER, 0.48, 0.55)
		k.box(Vector3(0.47, 0.072, 0.095), 0.009, Vector3(0, 0.405, z))

	# Beide quer durchgesteckten Gelenkachsen.
	for p: Vector3 in [Vector3(0, -0.055, 2.72), Vector3(0, 0.145, -1.84)]:
		k.mat(DUNKEL, 0.78, 0.43)
		_zyl(k, p, Vector3.RIGHT, 0.265, 0.77, 20, 0.015)
		for s: float in [-1.0, 1.0]:
			k.mat(ORANGE, 0.49, 0.52)
			_zyl(k, p + Vector3(s * 0.385, 0, 0), Vector3.RIGHT, 0.235, 0.09, 18, 0.009)
			k.mat(BLANK, 0.83, 0.34)
			_zyl(k, p + Vector3(s * 0.445, 0, 0), Vector3.RIGHT, 0.125, 0.082, 12, 0.006)
			k.mat(DUNKEL, 0.73, 0.42)
			_zyl(k, p + Vector3(s * 0.49, 0, 0), Vector3.RIGHT, 0.078, 0.035, 6, 0.003)

	# Versetzte Laschen am Faltgelenk.
	for s: float in [-1.0, 1.0]:
		k.mat(HELL, 0.5, 0.54)
		_stab(k, Vector3(s * 0.19, 0.405, -1.59), Vector3(s * 0.19, 0.145, -1.84), 0.107, 10)
		k.mat(STAHL, 0.65, 0.48)
		_stab(k, Vector3(s * 0.235, -0.1, -1.61), Vector3(s * 0.235, 0.145, -1.84), 0.105, 10)

	# Hydraulikzylinder und blanke Kolbenstange.
	k.mat(GRUEN, 0.57, 0.51)
	_stab(k, Vector3(0, 0.03, 2.52), Vector3(0, 0.215, 0.7), 0.108, 14)
	k.mat(BLANK, 0.87, 0.28)
	_stab(k, Vector3(0, 0.205, 0.8), Vector3(0, 0.38, -1.03), 0.058, 12)
	k.mat(ORANGE, 0.5, 0.5)
	_zyl(k, Vector3(0, 0.373, -1.03), Vector3.RIGHT, 0.095, 0.48, 12, 0.006)

	# Flexible Schleifen aussen an den Gelenken.
	for s: float in [-1.0, 1.0]:
		k.mat(ROT, 0.18, 0.69)
		_rohr(k, PackedVector3Array([
			Vector3(s * 0.22, -0.46, 2.95),
			Vector3(s * 0.43, -0.36, 3.19),
			Vector3(s * 0.49, 0.13, 3.21),
			Vector3(s * 0.43, 0.49, 2.83),
			Vector3(s * 0.34, 0.61, 2.24),
			Vector3(s * 0.34, 0.615, 0.2),
			Vector3(s * 0.34, 0.59, -1.42),
			Vector3(s * 0.47, 0.45, -1.91),
			Vector3(s * 0.48, 0.07, -2.135),
			Vector3(s * 0.34, -0.13, -2.36),
			Vector3(s * 0.15, -0.13, -2.83)
		]), 0.067, 10, 3)
		for z: float in [-1.12, 0.28, 1.7]:
			k.mat(ORANGE, 0.5, 0.49)
			k.box(Vector3(0.235, 0.245, 0.082), 0.012, Vector3(s * 0.29, 0.53, z))
			k.mat(EISEN, 0.8, 0.4)
			_zyl(k, Vector3(s * 0.34, 0.61, z), Vector3.BACK, 0.084, 0.09, 12, 0.004)

	# Stauklemme am vorderen Dachauflager.
	k.mat(STAHL, 0.68, 0.49)
	k.box(Vector3(0.98, 0.12, 0.57), 0.018, Vector3(0, -0.74, -2.49))
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.52, 0.5)
		k.box(Vector3(0.115, 0.55, 0.31), 0.018, Vector3(s * 0.305, -0.45, -2.49))
	k.mat(GRUEN, 0.58, 0.5)
	_zyl(k, Vector3(0, -0.145, -2.48), Vector3.BACK, 0.272, 1.19, 20, 0.018)
	k.mat(ROT, 0.46, 0.52)
	_ring(k, Vector3(0, -0.145, -3.13), Vector3.BACK, 0.325, 0.175, 0.37, 24)
	k.mat(BLANK, 0.82, 0.35)
	_ring(k, Vector3(0, -0.145, -3.37), Vector3.BACK, 0.39, 0.19, 0.26, 24)
	k.mat(GUMMI, 0.1, 0.83)
	_ring(k, Vector3(0, -0.145, -3.458), Vector3.BACK, 0.29, 0.165, 0.07, 24)
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.5, 0.5)
		k.box(Vector3(0.13, 0.17, 0.325), 0.024, Vector3(s * 0.36, -0.145, -3.235))

	# Oberer Anschlag bestimmt die Transporthoehe.
	k.mat(ORANGE, 0.49, 0.53)
	k.box(Vector3(0.53, 0.12, 0.12), 0.014, Vector3(0, 0.74, 2.05))
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.64, 0.48)
		k.box(Vector3(0.07, 0.32, 0.105), 0.009, Vector3(s * 0.205, 0.59, 2.05))
	k.mat(ORANGE, 0.5, 0.5)
	k.box(Vector3(0.84, 0.16, 0.13), 0.018, Vector3(0, -0.59, 3.435))


# Durchgaengig offener Uebergabering mit vier Spannbacken.

static func _kuppler(k: MeshKit) -> void:
	k.mat(STAHL, 0.68, 0.48)
	k.push(Vector3(0, 0, 0.418))
	k.frame(MeshKit.round_rect(1.6, 1.6, 0.24, 5), MeshKit.ngon(0.385, 24, 0.0), 0.164)
	k.pop()

	k.mat(GRUEN, 0.53, 0.55)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(0.355, -0.305),
		Vector2(0.55, -0.305),
		Vector2(0.585, -0.265),
		Vector2(0.585, -0.15),
		Vector2(0.49, -0.105),
		Vector2(0.49, 0.195),
		Vector2(0.665, 0.295),
		Vector2(0.665, 0.385),
		Vector2(0.355, 0.385),
		Vector2(0.355, -0.305)
	]), 32, 27.0)
	k.pop()

	k.mat(EISEN, 0.81, 0.4)
	_ring(k, Vector3(0, 0, -0.325), Vector3.BACK, 0.57, 0.33, 0.105, 32)
	k.mat(GUMMI, 0.11, 0.84)
	_ring(k, Vector3(0, 0, -0.374), Vector3.BACK, 0.435, 0.324, 0.062, 32)
	k.mat(BLANK, 0.84, 0.31)
	_wulst(k, Vector3(0, 0, -0.355), Vector3.BACK, 0.505, 0.027, 32)
	_schraubkreis(k, Vector3(0, 0, 0.326), Vector3.FORWARD, 0.604, 12, 0.034)

	for x: float in [-0.625, 0.625]:
		for y: float in [-0.625, 0.625]:
			k.mat(DUNKEL, 0.65, 0.46)
			_zyl(k, Vector3(x, y, 0.325), Vector3.BACK, 0.091, 0.05, 12, 0.004)
			k.mat(BLANK, 0.8, 0.35)
			_zyl(k, Vector3(x, y, 0.292), Vector3.BACK, 0.055, 0.058, 6, 0.004)

	# Radial angeordnete Klauen mit separaten Lagerbolzen.
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 90.0 + 45.0))
		k.mat(STAHL, 0.7, 0.47)
		k.box(Vector3(0.22, 0.21, 0.475), 0.024, Vector3(0, 0.605, 0.084))
		k.mat(DUNKEL, 0.76, 0.42)
		_zyl(k, Vector3(0, 0.617, -0.115), Vector3.RIGHT, 0.113, 0.295, 16, 0.009)
		k.mat(ORANGE, 0.51, 0.51)
		k.push(Vector3(0, 0, 0), Vector3(0, 90, 0))
		k.extrude(PackedVector2Array([
			Vector2(0.025, 0.555),
			Vector2(0.09, 0.715),
			Vector2(0.365, 0.695),
			Vector2(0.5, 0.57),
			Vector2(0.5, 0.445),
			Vector2(0.403, 0.445),
			Vector2(0.355, 0.55),
			Vector2(0.17, 0.55)
		]), 0.145, 0.012)
		k.pop()
		for s: float in [-1.0, 1.0]:
			k.mat(BLANK, 0.84, 0.34)
			_zyl(k, Vector3(s * 0.15, 0.617, -0.115), Vector3.RIGHT, 0.068, 0.045, 6, 0.004)
		k.pop()

	# Schutzdeckel um die seitliche Hochachse aufgeklappt.
	k.mat(STAHL, 0.68, 0.47)
	k.box(Vector3(0.22, 0.46, 0.18), 0.016, Vector3(0.645, 0, 0.295))
	k.mat(ORANGE, 0.55, 0.5)
	_zyl(k, Vector3(0.698, 0, 0.265), Vector3.UP, 0.084, 0.71, 16, 0.008)
	for s: float in [-1.0, 1.0]:
		k.mat(BLANK, 0.83, 0.36)
		_zyl(k, Vector3(0.698, s * 0.335, 0.265), Vector3.UP, 0.096, 0.068, 16, 0.005)
	k.mat(HELL, 0.46, 0.58)
	_zyl(k, Vector3(0.686, 0, -0.077), Vector3.RIGHT, 0.37, 0.095, 24, 0.012)
	k.mat(GUMMI, 0.1, 0.8)
	_wulst(k, Vector3(0.632, 0, -0.077), Vector3.RIGHT, 0.295, 0.028, 24)
	k.mat(GRUEN, 0.54, 0.56)
	_zyl(k, Vector3(0.74, 0, -0.077), Vector3.RIGHT, 0.285, 0.055, 20, 0.008)
	k.mat(OCKER, 0.46, 0.53)
	k.box(Vector3(0.055, 0.08, 0.42), 0.009, Vector3(0.768, 0, -0.077))


# Duese mit geschlossenem Wandquerschnitt und durchgehend freiem Hals.

static func _triebwerk(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	# Lokales Y entspricht dem Schubstrahl nach +Z.
	k.mat(Color("747d7d"), 0.83, 0.47)
	k.lathe(PackedVector2Array([
		Vector2(0.255, -1.8),
		Vector2(0.92, -1.8),
		Vector2(0.92, -1.65),
		Vector2(0.64, -1.59),
		Vector2(0.64, -1.34),
		Vector2(0.72, -1.23),
		Vector2(0.72, -0.98),
		Vector2(0.595, -0.82),
		Vector2(0.435, -0.625),
		Vector2(0.392, -0.475),
		Vector2(0.408, -0.345),
		Vector2(0.49, -0.17),
		Vector2(0.655, 0.075),
		Vector2(0.858, 0.415),
		Vector2(1.034, 0.805),
		Vector2(1.164, 1.21),
		Vector2(1.245, 1.565),
		Vector2(1.27, 1.76),
		Vector2(1.165, 1.76),
		Vector2(1.14, 1.575),
		Vector2(1.062, 1.24),
		Vector2(0.937, 0.85),
		Vector2(0.767, 0.465),
		Vector2(0.57, 0.13),
		Vector2(0.405, -0.114),
		Vector2(0.315, -0.305),
		Vector2(0.293, -0.47),
		Vector2(0.335, -0.65),
		Vector2(0.477, -0.86),
		Vector2(0.535, -1.035),
		Vector2(0.535, -1.24),
		Vector2(0.47, -1.365),
		Vector2(0.255, -1.49),
		Vector2(0.255, -1.8)
	]), 32, 34.0)

	k.mat(RUSS, 0.42, 0.88)
	k.lathe(PackedVector2Array([
		Vector2(1.139, 1.54),
		Vector2(1.249, 1.54),
		Vector2(1.3, 1.665),
		Vector2(1.3, 1.775),
		Vector2(1.277, 1.8),
		Vector2(1.15, 1.8),
		Vector2(1.142, 1.735),
		Vector2(1.139, 1.54)
	]), 32, 25.0)

	# Versteifungsringe und einzelne aufgesetzte Kuehlrippen.
	k.mat(Color("4c595c"), 0.79, 0.55)
	_wulst(k, Vector3(0, 0.415, 0), Vector3.UP, 0.853, 0.045, 32)
	_wulst(k, Vector3(0, 0.805, 0), Vector3.UP, 1.031, 0.047, 32)
	_wulst(k, Vector3(0, 1.21, 0), Vector3.UP, 1.161, 0.046, 32)
	for i: int in range(16):
		k.push(Vector3.ZERO, Vector3(0, float(i) * 22.5, 0))
		k.mat(Color("89918c"), 0.79, 0.46)
		k.tube(PackedVector3Array([
			Vector3(0.401, -0.35, 0),
			Vector3(0.481, -0.17, 0),
			Vector3(0.65, 0.075, 0),
			Vector3(0.85, 0.415, 0),
			Vector3(1.029, 0.805, 0),
			Vector3(1.158, 1.21, 0),
			Vector3(1.235, 1.555, 0)
		]), 0.026, 6)
		k.pop()

	# Brennkammermantel und Montageflansch.
	k.mat(GRUEN, 0.6, 0.53)
	_ring(k, Vector3(0, -1.163, 0), Vector3.UP, 0.754, 0.675, 0.335, 28)
	k.mat(STAHL, 0.75, 0.46)
	_ring(k, Vector3(0, -1.714, 0), Vector3.UP, 1.02, 0.62, 0.166, 32)
	k.mat(BLANK, 0.86, 0.34)
	_schraubkreis(k, Vector3(0, -1.623, 0), Vector3.UP, 0.887, 16, 0.048)
	k.mat(OCKER, 0.65, 0.47)
	_wulst(k, Vector3(0, -0.94, 0), Vector3.UP, 0.694, 0.058, 28)
	k.mat(EISEN, 0.82, 0.39)
	_wulst(k, Vector3(0, -0.465, 0), Vector3.UP, 0.39, 0.049, 24)

	# Seitliche Speiseleitung, Pumpengehaeuse und verschraubte Rohrschellen.
	k.mat(ROT, 0.5, 0.51)
	_rohr(k, PackedVector3Array([
		Vector3(0.77, -1.72, 0),
		Vector3(0.955, -1.48, 0),
		Vector3(0.985, -1.055, 0),
		Vector3(0.925, -0.765, 0),
		Vector3(0.72, -0.59, 0),
		Vector3(0.393, -0.535, 0)
	]), 0.096, 12, 3)
	k.mat(STAHL, 0.71, 0.44)
	_zyl(k, Vector3(0.913, -1.17, 0), Vector3.BACK, 0.211, 0.42, 18, 0.016)
	k.mat(HELL, 0.54, 0.51)
	_zyl(k, Vector3(0.913, -1.17, 0.211), Vector3.BACK, 0.172, 0.075, 16, 0.009)
	k.mat(BLANK, 0.8, 0.36)
	_zyl(k, Vector3(0.913, -1.17, 0.253), Vector3.BACK, 0.075, 0.05, 8, 0.004)
	for y: float in [-1.46, -0.89]:
		k.mat(ORANGE, 0.52, 0.5)
		_zyl(k, Vector3(0.96, y, 0), Vector3.UP, 0.123, 0.076, 14, 0.005)
		k.mat(STAHL, 0.7, 0.48)
		_stab(k, Vector3(0.58, y, 0), Vector3(0.96, y, 0), 0.054, 8)

	# Gegenueberliegende Halter mit blauer Kuehlleitung.
	k.mat(BLAU, 0.41, 0.55)
	_rohr(k, PackedVector3Array([
		Vector3(-0.72, -1.715, 0.22),
		Vector3(-0.87, -1.37, 0.22),
		Vector3(-0.85, -0.97, 0.22),
		Vector3(-0.56, -0.78, 0.18),
		Vector3(-0.41, -0.56, 0.09)
	]), 0.052, 10, 3)
	k.mat(ORANGE, 0.52, 0.51)
	_stab(k, Vector3(-0.69, -1.18, 0.18), Vector3(-0.88, -1.18, 0.22), 0.078, 8)
	k.pop()


# Duplex-Pumpensatz auf einem gemeinsamen geschweissten Gestell.

static func _pumpstand(k: MeshKit) -> void:
	k.mat(STAHL, 0.69, 0.48)
	for y: float in [-0.83, 0.83]:
		k.box(Vector3(2.4, 0.14, 0.17), 0.018, Vector3(0, y, 0.415))
	for x: float in [-1.13, 0.0, 1.13]:
		k.box(Vector3(0.14, 1.68, 0.15), 0.015, Vector3(x, 0, 0.416))
	for x: float in [-1.075, 1.075]:
		k.box(Vector3(0.17, 0.135, 0.91), 0.014, Vector3(x, -0.83, 0.035))
	k.box(Vector3(2.3, 0.13, 0.14), 0.012, Vector3(0, -0.83, -0.344))

	k.mat(ROT, 0.48, 0.54)
	_stab(k, Vector3(-1.18, -0.585, 0.19), Vector3(1.18, -0.585, 0.19), 0.094, 16)
	_stab(k, Vector3(-1.18, 0.545, 0.245), Vector3(1.18, 0.545, 0.245), 0.082, 16)

	for s: float in [-1.0, 1.0]:
		var x := s * 0.565
		k.mat(ORANGE, 0.51, 0.52)
		k.box(Vector3(0.67, 0.115, 0.61), 0.016, Vector3(x, -0.698, 0.026))
		for dx: float in [-0.215, 0.215]:
			k.mat(STAHL, 0.68, 0.5)
			k.box(Vector3(0.11, 0.3, 0.36), 0.012, Vector3(x + dx, -0.565, 0.01))

		# Laengsrippen auf dem Motor und geteiltes Pumpengehaeuse.
		k.mat(GRUEN if s < 0.0 else HELL, 0.48, 0.58)
		_zyl(k, Vector3(x, -0.25, 0.135), Vector3.BACK, 0.297, 0.56, 20, 0.018)
		for i: int in range(12):
			var a := TAU * float(i) / 12.0
			k.push(Vector3(x, -0.25, 0.145), Vector3(0, 0, rad_to_deg(a)))
			k.mat(GRUEN if s < 0.0 else HELL, 0.55, 0.54)
			k.box(Vector3(0.041, 0.075, 0.406), 0.006, Vector3(0, 0.302, 0))
			k.pop()
		k.mat(DUNKEL, 0.7, 0.48)
		_zyl(k, Vector3(x, -0.25, -0.102), Vector3.BACK, 0.343, 0.125, 20, 0.012)
		k.mat(STAHL, 0.65, 0.5)
		_zyl(k, Vector3(x, -0.25, -0.185), Vector3.BACK, 0.316, 0.14, 20, 0.018)
		k.mat(HELL, 0.49, 0.55)
		_zyl(k, Vector3(x, -0.25, -0.258), Vector3.BACK, 0.24, 0.078, 20, 0.012)
		k.mat(BLANK, 0.82, 0.36)
		_schraubkreis(k, Vector3(x, -0.25, -0.26), Vector3.FORWARD, 0.279, 8, 0.022)
		k.mat(DUNKEL, 0.75, 0.45)
		_zyl(k, Vector3(x, -0.25, -0.317), Vector3.BACK, 0.105, 0.12, 14, 0.009)

		k.mat(ROT, 0.46, 0.55)
		_rohr(k, PackedVector3Array([
			Vector3(x, -0.585, 0.19),
			Vector3(x + s * 0.35, -0.55, 0.15),
			Vector3(x + s * 0.38, -0.32, -0.025),
			Vector3(x + s * 0.27, -0.22, -0.16)
		]), 0.065, 10, 3)
		_rohr(k, PackedVector3Array([
			Vector3(x, -0.035, -0.16),
			Vector3(x, 0.13, -0.16),
			Vector3(x, 0.3, -0.125),
			Vector3(x, 0.49, 0.03),
			Vector3(x, 0.545, 0.245)
		]), 0.073, 10, 3)

		k.mat(OCKER, 0.65, 0.46)
		_zyl(k, Vector3(x, 0.166, -0.141), Vector3.UP, 0.125, 0.18, 14, 0.012)
		k.mat(EISEN, 0.79, 0.38)
		_zyl(k, Vector3(x, 0.166, -0.292), Vector3.BACK, 0.048, 0.31, 12, 0.005)
		_handrad(k, Vector3(x, 0.166, -0.451), 0.164, ROT if s < 0.0 else OCKER)

		# Manometer mit eigenem Messrohr.
		k.mat(BLANK, 0.8, 0.36)
		_rohr(k, PackedVector3Array([
			Vector3(x, 0.37, -0.07),
			Vector3(x, 0.51, -0.13),
			Vector3(x, 0.61, -0.175)
		]), 0.034, 8, 2)
		_anzeige(k, Vector3(x, 0.636, -0.17), 0.181, 47.0 if s < 0.0 else -63.0, false)

		k.mat(EISEN, 0.78, 0.4)
		for y: float in [-0.585, 0.545]:
			_zyl(k, Vector3(s * 1.085, y, 0.19 if y < 0.0 else 0.245), Vector3.RIGHT, 0.124, 0.085, 14, 0.007)

	# Abzweigdose und gemeinsame Stromzufuhr.
	k.mat(DUNKEL, 0.56, 0.55)
	k.box(Vector3(0.235, 0.38, 0.2), 0.022, Vector3(0, 0.23, 0.285))
	k.mat(GELB, 0.18, 0.64)
	for s: float in [-1.0, 1.0]:
		_rohr(k, PackedVector3Array([
			Vector3(s * 0.08, 0.155, 0.224),
			Vector3(s * 0.225, 0.09, 0.195),
			Vector3(s * 0.284, -0.095, 0.15),
			Vector3(s * 0.365, -0.18, 0.12)
		]), 0.024, 8, 3)


# Bedienpult mit drei analogen gruenen Roehreninstrumenten.

static func _steuerstand(k: MeshKit) -> void:
	k.mat(STAHL, 0.65, 0.49)
	_platte(k, Vector3(0, 0, 0.285), 1.6, 1.4, 0.13, 0.105)
	k.mat(HELL, 0.45, 0.59)
	_platte(k, Vector3(0, 0.105, 0.085), 1.49, 1.105, 0.36, 0.085)
	k.mat(DUNKEL, 0.57, 0.49)
	_platte(k, Vector3(0, 0.197, -0.104), 1.405, 0.77, 0.073, 0.059)
	k.mat(GRUEN, 0.48, 0.55)
	_platte(k, Vector3(0, 0.195, -0.141), 1.352, 0.718, 0.045, 0.046)

	k.mat(CREME, 0.3, 0.55)
	_schrift(k, "TANK", 0.145, Vector3(0, 0.436, -0.154))
	for i: int in range(3):
		var x := float(i - 1) * 0.437
		var winkel := -54.0 + float(i) * 62.0
		_anzeige(k, Vector3(x, 0.123, -0.16), 0.186, winkel, true)
		k.mat(GUMMI, 0.1, 0.78)
		_zyl(k, Vector3(x, -0.106, -0.171), Vector3.BACK, 0.036, 0.058, 12, 0.003)
		k.mat(LICHT if i != 2 else OCKER, 0.12, 0.32, 0.76 if i != 2 else 0.25)
		_zyl(k, Vector3(x, -0.106, -0.207), Vector3.BACK, 0.025, 0.04, 12, 0.005)

	# Unten vorspringende Hebelbank.
	k.mat(GRUEN, 0.51, 0.56)
	_platte(k, Vector3(0, -0.36, 0.006), 1.455, 0.385, 0.435, 0.058)
	k.mat(EISEN, 0.7, 0.46)
	_platte(k, Vector3(0, -0.357, -0.21), 1.36, 0.312, 0.052, 0.034)

	for i: int in range(3):
		var x := float(i - 1) * 0.435
		k.mat(GUMMI, 0.1, 0.8)
		_platte(k, Vector3(x, -0.36, -0.231), 0.115, 0.24, 0.042, 0.04)
		k.mat(DUNKEL, 0.68, 0.45)
		_zyl(k, Vector3(x, -0.38, -0.253), Vector3.RIGHT, 0.058, 0.18, 12, 0.005)
		var dy := 0.102 if i != 1 else -0.092
		var ende := Vector3(x, -0.38 + dy, -0.311)
		k.mat(BLANK, 0.85, 0.34)
		_stab(k, Vector3(x, -0.38, -0.247), ende, 0.022, 10)
		k.mat(ROT if i != 1 else OCKER, 0.33, 0.54)
		_zyl(k, ende, Vector3.RIGHT, 0.039, 0.163, 12, 0.007)
		k.mat(CREME, 0.3, 0.58)
		for j: int in range(5):
			k.box(Vector3(0.043 if j % 2 == 0 else 0.027, 0.009, 0.032), 0.0, Vector3(x + 0.12, -0.455 + float(j) * 0.047, -0.226))

	# Halteohren und abgesenkte Anschlussleiste.
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.5, 0.53)
		k.box(Vector3(0.108, 0.255, 0.207), 0.016, Vector3(s * 0.737, -0.535, 0.184))
		k.mat(BLANK, 0.83, 0.35)
		for y: float in [-0.604, 0.604]:
			_zyl(k, Vector3(s * 0.709, y, 0.203), Vector3.BACK, 0.032, 0.079, 6, 0.003)

	k.mat(DUNKEL, 0.62, 0.47)
	k.box(Vector3(0.915, 0.145, 0.227), 0.015, Vector3(0, -0.612, 0.15))
	for i: int in range(3):
		var x := float(i - 1) * 0.275
		k.mat(EISEN, 0.77, 0.4)
		_zyl(k, Vector3(x, -0.61, 0.03), Vector3.BACK, 0.06, 0.09, 8, 0.004)
		k.mat(GELB if i == 0 else DATEN, 0.17, 0.68)
		_rohr(k, PackedVector3Array([
			Vector3(x, -0.61, 0.01),
			Vector3(x, -0.61, -0.061),
			Vector3(x + 0.058, -0.55, -0.107),
			Vector3(x + 0.058, -0.484, -0.118)
		]), 0.022, 8, 3)


# Schlauchtrommel mit einzeln erkennbaren Windungen und Fuehrungsrollen.

static func _schlauchtrommel(k: MeshKit) -> void:
	var mitte := Vector3(0, 0.058, 0)
	k.mat(STAHL, 0.67, 0.48)
	k.box(Vector3(1.6, 0.145, 1.2), 0.022, Vector3(0, -0.8275, 0))
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.64, 0.5)
		k.box(Vector3(0.175, 0.116, 1.125), 0.012, Vector3(s * 0.65, -0.738, 0))
		k.mat(STAHL, 0.68, 0.47)
		for z: float in [-0.476, 0.476]:
			_stab(k, Vector3(s * 0.66, -0.76, z), Vector3(s * 0.065, 0.058, z), 0.069, 10)

	# Hohlachse und Wickelkern.
	k.mat(EISEN, 0.78, 0.4)
	_ring(k, mitte, Vector3.BACK, 0.343, 0.112, 0.773, 24)
	k.mat(DUNKEL, 0.76, 0.43)
	_ring(k, mitte, Vector3.BACK, 0.158, 0.085, 1.15, 20)

	for s: float in [-1.0, 1.0]:
		var z := s * 0.37
		k.mat(GRUEN if s > 0.0 else HELL, 0.5, 0.55)
		_ring(k, Vector3(0, 0.058, z), Vector3.BACK, 0.75, 0.598, 0.08, 32)
		_ring(k, Vector3(0, 0.058, z), Vector3.BACK, 0.285, 0.124, 0.102, 24)
		for i: int in range(8):
			var a := float(i) * 45.0
			k.push(Vector3(0, 0.058, z), Vector3(0, 0, a))
			k.box(Vector3(0.093, 0.46, 0.066), 0.008, Vector3(0, 0.433, 0))
			k.pop()
		k.mat(STAHL, 0.7, 0.45)
		_wulst(k, Vector3(0, 0.058, z), Vector3.BACK, 0.722, 0.031, 32)
		k.mat(ORANGE, 0.53, 0.5)
		_ring(k, Vector3(0, 0.058, s * 0.474), Vector3.BACK, 0.22, 0.107, 0.135, 20)
		k.mat(BLANK, 0.82, 0.35)
		_schraubkreis(k, Vector3(0, 0.058, s * 0.543), Vector3.BACK * s, 0.175, 6, 0.027)

	# Zwei fortlaufende, gegenlaeufige Wickellagen.
	var schlauch := PackedVector3Array()
	var schritte := 120
	for i: int in range(schritte + 1):
		var f := float(i) / float(schritte)
		var a := TAU * 5.0 * f
		schlauch.push_back(Vector3(0.398 * cos(a), 0.058 + 0.398 * sin(a), -0.265 + 0.53 * f))
	for i: int in range(1, 13):
		var f := float(i) / 12.0
		var a := PI * f
		var r := 0.398 + 0.109 * f
		schlauch.push_back(Vector3(r * cos(a), 0.058 + r * sin(a), 0.265))
	for i: int in range(1, schritte + 1):
		var f := float(i) / float(schritte)
		var a := PI + TAU * 5.0 * f
		schlauch.push_back(Vector3(0.507 * cos(a), 0.058 + 0.507 * sin(a), 0.265 - 0.53 * f))
	schlauch.push_back(Vector3(-0.51, -0.12, -0.265))
	schlauch.push_back(Vector3(-0.45, -0.33, -0.265))
	schlauch.push_back(Vector3(-0.295, -0.503, -0.265))
	schlauch.push_back(Vector3(-0.095, -0.56, -0.265))
	schlauch.push_back(Vector3(0.165, -0.56, -0.265))
	schlauch.push_back(Vector3(0.39, -0.56, -0.265))
	k.mat(ROT, 0.13, 0.68)
	k.tube(schlauch, 0.057, 8, true)

	# Auslauf mit zugentlasteter Messingkupplung.
	k.mat(GUMMI, 0.12, 0.8)
	_zyl(k, Vector3(0.395, -0.56, -0.265), Vector3.RIGHT, 0.082, 0.19, 14, 0.006)
	k.mat(OCKER, 0.72, 0.41)
	_ring(k, Vector3(0.561, -0.56, -0.265), Vector3.RIGHT, 0.098, 0.043, 0.19, 12)
	k.mat(BLANK, 0.84, 0.35)
	_ring(k, Vector3(0.677, -0.56, -0.265), Vector3.RIGHT, 0.113, 0.05, 0.082, 16)

	# Obere Fuehrungsbruecke.
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.67, 0.49)
		_stab(k, Vector3(s * 0.69, -0.765, 0.475), Vector3(s * 0.69, 0.829, 0.475), 0.052, 10)
		k.mat(ORANGE, 0.5, 0.52)
		k.box(Vector3(0.15, 0.16, 0.19), 0.015, Vector3(s * 0.69, 0.82, 0.455))
	k.mat(HELL, 0.5, 0.54)
	_zyl(k, Vector3(0, 0.829, 0.455), Vector3.RIGHT, 0.061, 1.38, 16, 0.006)


# Durchsichtiger Gitterrost, Laengstraeger und beidseitige Rohrgelaender.

static func _steg(k: MeshKit) -> void:
	k.mat(STAHL, 0.72, 0.48)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.117, 0.156, 4.0), 0.012, Vector3(s * 0.5415, -0.472, 0))
		k.mat(DUNKEL, 0.67, 0.53)
		k.box(Vector3(0.148, 0.041, 3.98), 0.005, Vector3(s * 0.522, -0.5255, 0))
		k.mat(STAHL, 0.72, 0.48)

	for z: float in [-1.9375, -1.0, 0.0, 1.0, 1.9375]:
		k.mat(STAHL, 0.7, 0.49)
		k.box(Vector3(1.115, 0.105, 0.117), 0.008, Vector3(0, -0.462, z))

	# Tragstaebe und eingeschweisste Querriegel mit echten offenen Feldern.
	k.mat(EISEN, 0.77, 0.48)
	for i: int in range(13):
		var x := -0.474 + float(i) * 0.079
		k.box(Vector3(0.031, 0.07, 3.94), 0.0, Vector3(x, -0.393, 0))
	k.mat(Color("879994"), 0.68, 0.53)
	for i: int in range(39):
		var z := -1.9 + float(i) * 0.1
		k.box(Vector3(1.035, 0.042, 0.032), 0.0, Vector3(0, -0.371, z))

	# Anschraubplatten und Pfosten.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.543
		for i: int in range(5):
			var z := -1.92 + float(i) * 0.96
			k.mat(ORANGE if i == 0 or i == 4 else STAHL, 0.6, 0.51)
			k.box(Vector3(0.113, 0.225, 0.145), 0.01, Vector3(x, -0.362, z))
			k.mat(BLANK, 0.81, 0.38)
			_zyl(k, Vector3(x - s * 0.057, -0.328, z), Vector3.RIGHT, 0.024, 0.036, 6, 0.002)
			k.mat(STAHL, 0.66, 0.49)
			var oben := Vector3(x, 0.51, z)
			if s > 0.0 and i == 2:
				oben = Vector3(x - 0.104, 0.466, z + 0.073)
				k.tube(PackedVector3Array([
					Vector3(x, -0.37, z),
					Vector3(x, 0.055, z),
					Vector3(x - 0.062, 0.265, z + 0.02),
					oben
				]), 0.035, 8)
			else:
				_stab(k, Vector3(x, -0.375, z), oben, 0.035, 10)

		# Der rechte Handlauf hat eine eingedrueckte Stelle.
		k.mat(HELL, 0.55, 0.54)
		if s > 0.0:
			k.tube(PackedVector3Array([
				Vector3(x, 0.51, -1.97),
				Vector3(x, 0.51, -0.96),
				Vector3(x - 0.018, 0.502, -0.47),
				Vector3(x - 0.104, 0.466, 0.073),
				Vector3(x - 0.045, 0.487, 0.39),
				Vector3(x, 0.51, 0.96),
				Vector3(x, 0.51, 1.97)
			]), 0.04, 12)
		else:
			_stab(k, Vector3(x, 0.51, -1.97), Vector3(x, 0.51, 1.97), 0.04, 12)

		k.mat(STAHL, 0.68, 0.48)
		if s > 0.0:
			k.tube(PackedVector3Array([
				Vector3(x, 0.09, -1.92),
				Vector3(x, 0.09, -0.96),
				Vector3(x - 0.014, 0.09, 0),
				Vector3(x, 0.09, 0.96),
				Vector3(x, 0.09, 1.92)
			]), 0.028, 8)
		else:
			_stab(k, Vector3(x, 0.09, -1.92), Vector3(x, 0.09, 1.92), 0.028, 8)

		# Fussleisten mit unterbrochenen Warnmarkierungen.
		k.mat(HELL, 0.48, 0.57)
		k.box(Vector3(0.045, 0.149, 3.96), 0.005, Vector3(s * 0.494, -0.305, 0))
		for i: int in range(8):
			var z := -1.75 + float(i) * 0.5
			k.mat(ORANGE, 0.43, 0.57)
			k.box(Vector3(0.044, 0.062, 0.235), 0.003, Vector3(s * 0.484, -0.257, z))

		for z: float in [-1.92, 1.92]:
			k.mat(ORANGE, 0.51, 0.5)
			_zyl(k, Vector3(x, 0.39, z), Vector3.UP, 0.047, 0.144, 12, 0.004)
			k.mat(GUMMI, 0.12, 0.77)
			_zyl(k, Vector3(x, 0.51, z), Vector3.BACK, 0.041, 0.142, 12, 0.004)

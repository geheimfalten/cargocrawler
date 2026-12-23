extends RefCounted
## Persönliche Hinterlassenschaften 13–24.
## Die Werkmaße der Einzelteile sind in Millimetern angegeben.

static func ids() -> PackedStringArray:
	return [
		"h_kochmuetze", "h_gewuerzdose", "h_kochbuch", "h_kelle",
		"h_zuendkasten", "h_gehoerschutz", "h_schachbrett", "h_steinprobe",
		"h_walkman", "h_turnbeutel", "h_comic", "h_taschenlampe"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var probe := MeshKit.new()
	var size := _draw(probe, id)
	if size == Vector3.ZERO:
		return k
	var extent := probe.aabb().size
	k.push(Vector3.ZERO, Vector3.ZERO, size / extent)
	_draw(k, id)
	k.pop()
	return k.recenter()


static func _draw(k: MeshKit, id: String) -> Vector3:
	match id:
		"h_kochmuetze":
			_kochmuetze(k)
			return Vector3(0.24, 0.2, 0.24)
		"h_gewuerzdose":
			_gewuerzdose(k)
			return Vector3(0.28, 0.12, 0.08)
		"h_kochbuch":
			_kochbuch(k)
			return Vector3(0.15, 0.21, 0.035)
		"h_kelle":
			_kelle(k)
			return Vector3(0.1, 0.42, 0.09)
		"h_zuendkasten":
			_zuendkasten(k)
			return Vector3(0.24, 0.2, 0.16)
		"h_gehoerschutz":
			_gehoerschutz(k)
			return Vector3(0.19, 0.21, 0.1)
		"h_schachbrett":
			_schachbrett(k)
			return Vector3(0.26, 0.05, 0.26)
		"h_steinprobe":
			_steinprobe(k)
			return Vector3(0.12, 0.09, 0.1)
		"h_walkman":
			_walkman(k)
			return Vector3(0.1, 0.14, 0.035)
		"h_turnbeutel":
			_turnbeutel(k)
			return Vector3(0.3, 0.4, 0.16)
		"h_comic":
			_comic(k)
			return Vector3(0.17, 0.25, 0.008)
		"h_taschenlampe":
			_taschenlampe(k)
			return Vector3(0.06, 0.19, 0.07)
	return Vector3.ZERO


# Gemeinsame Beschriftungen, Blechteile und Nähte.

static func _schrift(k: MeshKit, wort: String, h: float, p: Vector3, farbe: Color, winkel := 0.0) -> void:
	k.mat(farbe, 0.0, 0.84)
	k.push(p, Vector3(0, 180, winkel)).label(wort, h).pop()


static func _platte(k: MeshKit, p: Vector3, w: float, h: float, d: float, r: float, b := 0.5) -> void:
	k.push(p)
	k.extrude(MeshKit.round_rect(w, h, r, 2), d, b)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, r: float, d: float, n := 12, b := 0.4) -> void:
	k.push_dir(p, Vector3.FORWARD).cyl(r, d, n, b).pop()


static func _linie(k: MeshKit, punkte: PackedVector3Array, r: float, n := 5) -> void:
	k.tube(punkte, r, n)


static func _bogen(k: MeshKit, punkte: PackedVector3Array, r: float, n := 6, sub := 3) -> void:
	k.tube(MeshKit.smooth_points(punkte, sub), r, n)


static func _stiche(k: MeshKit, a: Vector3, b: Vector3, zahl: int, r := 0.65) -> void:
	for i: int in range(zahl):
		var u := (float(i) + 0.12) / zahl
		var v := (float(i) + 0.76) / zahl
		_linie(k, PackedVector3Array([a.lerp(b, u), a.lerp(b, v)]), r, 4)


static func _oval(k: MeshKit, p: Vector3, radien: Vector3, seiten := 12, ringe := 6) -> void:
	k.push(p).ellipsoid(radien, seiten, ringe).pop()


static func _rahmen(k: MeshKit, p: Vector3, w: float, h: float, r: float, rand: float, d: float) -> void:
	k.push(p)
	k.frame(
		MeshKit.round_rect(w, h, r, 3),
		MeshKit.round_rect(w - 2.0 * rand, h - 2.0 * rand, maxf(0.5, r - rand), 3),
		d
	)
	k.pop()


# Stoffkörper mit versetzten Querschnitten und unregelmäßigen Längsfalten.
# Pro Querschnitt stehen X-Radius, Höhe, Z-Radius und Faltentiefe.

static func _stoffpunkt(profil: Vector4, winkel: float, index: int, falten: int, versatz: Vector2) -> Vector3:
	var t := winkel
	var phase := 0.21 * index
	var f := sin(t * falten + phase) * 0.72
	f += sin(t * (falten - 3) - phase * 0.7) * 0.28
	var r := 1.0 + profil.w * f
	return Vector3(
		versatz.x + profil.x * cos(t) * r,
		profil.y + profil.w * 19.0 * sin(t * 3.0 + phase),
		versatz.y + profil.z * sin(t) * r
	)


static func _stoff(k: MeshKit, profile: Array[Vector4], mitte: Array[Vector2], seiten: int, falten: int) -> void:
	var punkte := PackedVector3Array()
	var indizes := PackedInt32Array()
	for j: int in range(profile.size()):
		for i: int in range(seiten):
			var t := TAU * i / seiten
			punkte.push_back(_stoffpunkt(profile[j], t, j, falten, mitte[j]))
	for j: int in range(profile.size() - 1):
		for i: int in range(seiten):
			var a := j * seiten + i
			var b := j * seiten + (i + 1) % seiten
			indizes.append_array(PackedInt32Array([
				a, b, b + seiten, a, b + seiten, a + seiten
			]))
	var unten := punkte.size()
	punkte.push_back(Vector3(mitte[0].x, profile[0].y, mitte[0].y))
	var oben := punkte.size()
	var last := profile.size() - 1
	punkte.push_back(Vector3(mitte[last].x, profile[last].y, mitte[last].y))
	for i: int in range(seiten):
		var next := (i + 1) % seiten
		indizes.append_array(PackedInt32Array([
			unten, next, i,
			oben, last * seiten + i, last * seiten + next
		]))
	k.raw(punkte, indizes, 66.0)


# 13 — Der alte Name sitzt im Saum, unter den beiden Reparaturen.

static func _kochmuetze(k: MeshKit) -> void:
	var leinen := Color("ddd8ca")
	var saum := Color("c4beae")
	var rot := Color("c8443a")
	var garn := Color("eadbc0")
	var profile: Array[Vector4] = [
		Vector4(86, 39, 86, 0.015),
		Vector4(91, 52, 90, 0.035),
		Vector4(103, 65, 103, 0.065),
		Vector4(112, 90, 111, 0.073),
		Vector4(112, 124, 112, 0.069),
		Vector4(108, 151, 110, 0.061),
		Vector4(98, 174, 101, 0.052),
		Vector4(77, 188, 81, 0.039),
		Vector4(46, 195, 50, 0.025),
		Vector4(15, 197, 15, 0.012)
	]
	var mitte: Array[Vector2] = [
		Vector2.ZERO, Vector2.ZERO, Vector2(1, 0), Vector2(2, 1),
		Vector2(2, 2), Vector2(-1, 3), Vector2(-4, 5),
		Vector2(-7, 5), Vector2(-9, 4), Vector2(-10, 3)
	]
	k.mat(leinen, 0.0, 0.97)
	_stoff(k, profile, mitte, 40, 10)
	k.mat(saum, 0.0, 0.94)
	k.lathe(PackedVector2Array([
		Vector2(82, 0), Vector2(87, 0), Vector2(90, 3),
		Vector2(90, 46), Vector2(92, 50), Vector2(88, 53),
		Vector2(83, 49), Vector2(82, 5), Vector2(82, 0)
	]), 32)
	k.mat(leinen, 0.0, 0.96)
	for y: float in [5.0, 46.0]:
		k.push(Vector3(0, y, 0)).torus(89.5, 1.5, 32, 5).pop()
	k.mat(Color("b4ad9c"), 0.0, 0.95)
	_linie(k, PackedVector3Array([
		Vector3(0, 5, 90), Vector3(0.5, 27, 90.5), Vector3(0, 47, 90)
	]), 1.1)
	# Die Flicken folgen der Rundung des Bundes.
	for j: int in range(2):
		var winkel := -0.75 if j == 0 else 0.65
		var y := 27.0 if j == 0 else 24.0
		var halb := 0.215 if j == 0 else 0.17
		var hoch := 14.0 if j == 0 else 11.0
		var rand_oben := PackedVector3Array()
		var rand_unten := PackedVector3Array()
		k.mat(rot, 0.0, 0.96)
		for i: int in range(7):
			var a := winkel - halb + 2.0 * halb * i / 6.0
			var n := Vector3(sin(a), 0, -cos(a))
			var dy := (float(i) - 3.0) * (0.65 if j == 0 else -0.5)
			rand_oben.push_back(n * 91.7 + Vector3.UP * (y + hoch + dy))
			rand_unten.push_back(n * 91.7 + Vector3.UP * (y - hoch + dy))
		for i: int in range(6):
			var n0 := Vector3(rand_oben[i].x, 0, rand_oben[i].z).normalized()
			var n1 := Vector3(rand_oben[i + 1].x, 0, rand_oben[i + 1].z).normalized()
			k.quad(
				k.vert(rand_unten[i], n0), k.vert(rand_unten[i + 1], n1),
				k.vert(rand_oben[i + 1], n1), k.vert(rand_oben[i], n0)
			)
		k.mat(garn, 0.0, 0.98)
		for i: int in range(6):
			var a := winkel - halb + 2.0 * halb * (i + 0.5) / 6.0
			var aus := Vector3(sin(a), 0, -cos(a)) * 0.75
			_stiche(k, rand_oben[i] + aus, rand_oben[i + 1] + aus, 1, 0.64)
			_stiche(k, rand_unten[i] + aus, rand_unten[i + 1] + aus, 1, 0.64)
		for i: int in [0, 6]:
			var aus := Vector3(rand_oben[i].x, 0, rand_oben[i].z).normalized() * 0.75
			_stiche(k, rand_unten[i] + aus, rand_oben[i] + aus, 4, 0.64)
	# Einzelne Buchstaben liegen tangential auf dem runden Saum.
	var name := "E. HAAS"
	for i: int in range(name.length()):
		var a := (3.0 - i) * 0.076
		k.push(Vector3(sin(a) * 91.2, 23, -cos(a) * 91.2), Vector3(0, -rad_to_deg(a), 0))
		_schrift(k, name.substr(i, 1), 8.3, Vector3.ZERO, Color("73514a"))
		k.pop()


# 14 — Drei geschlossene Dosen und ein offener Rest getrockneter Kräuter.

static func _gewuerzdose(k: MeshKit) -> void:
	var blech := Color("9aa0a3")
	var draht := Color("676e70")
	var gruen := Color("4f8a4a")
	var namen: Array[String] = ["SALZ", "PFEF.", "KUMM.", "DILL"]
	k.mat(draht, 0.72, 0.62)
	for z: float in [-35.0, 35.0]:
		_linie(k, PackedVector3Array([
			Vector3(-136, 8, z), Vector3(-136, 49, z),
			Vector3(136, 49, z), Vector3(136, 8, z)
		]), 2.7, 7)
		_linie(k, PackedVector3Array([
			Vector3(-136, 10, z), Vector3(136, 10, z)
		]), 2.7, 7)
	for x: float in [-136.0, -68.0, 0.0, 68.0, 136.0]:
		_linie(k, PackedVector3Array([
			Vector3(x, 49, -35), Vector3(x, 7, -35),
			Vector3(x, 5, -29), Vector3(x, 5, 29),
			Vector3(x, 7, 35), Vector3(x, 49, 35)
		]), 2.4, 6)
	for z: float in [-19.0, 19.0]:
		_linie(k, PackedVector3Array([Vector3(-136, 7, z), Vector3(136, 7, z)]), 2.2, 6)
	for i: int in range(4):
		var x := -102.0 + 68.0 * i
		k.push(Vector3(x, 10, 0))
		k.mat(blech, 0.68, 0.64)
		k.lathe(PackedVector2Array([
			Vector2(0, 0), Vector2(27, 0), Vector2(29, 2),
			Vector2(29, 91), Vector2(30, 94), Vector2(29, 96),
			Vector2(26.5, 96), Vector2(26.5, 4), Vector2(0, 4)
		]), 16)
		k.mat(Color("727b7d"), 0.68, 0.66)
		k.push(Vector3(0, 5, 0)).torus(29, 1.2, 16, 4).pop()
		if i < 3:
			k.mat(Color("858e91"), 0.64, 0.65)
			k.push(Vector3(0, 99, 0)).cyl(31, 12, 16, 1.5).pop()
			k.mat(blech, 0.68, 0.56)
			k.push(Vector3(0, 105, 0)).cyl(24, 1.5, 16, 0.3).pop()
		else:
			k.mat(Color("464c43"), 0.12, 0.95)
			k.push(Vector3(0, 6, 0)).cyl(26, 2, 16, 0.0).pop()
			k.mat(gruen, 0.0, 0.97)
			for j: int in range(7):
				var t := j * 2.4
				var r := 7.0 + (j % 3) * 6.0
				k.push(Vector3(cos(t) * r, 8, sin(t) * r), Vector3(0, j * 37, 0))
				k.box(Vector3(8, 1.6, 2.4), 0.0)
				k.pop()
			k.mat(Color("83945c"), 0.0, 0.96)
			_linie(k, PackedVector3Array([
				Vector3(-9, 92, -25), Vector3(-7, 96, -28), Vector3(-3, 94, -29.8)
			]), 1.0, 4)
		k.mat(Color("d9d1b6"), 0.0, 0.93)
		k.push(Vector3(0, 65, -28.7), Vector3(0, 0, -2.0 + i * 1.2))
		_platte(k, Vector3.ZERO, 44, 27, 2, 2.5, 0.35)
		k.mat(gruen, 0.0, 0.9)
		k.box(Vector3(36, 2, 0.8), 0.0, Vector3(0, -8, -1.7))
		_schrift(k, namen[i], 8.5, Vector3(0, 2, -1.8), Color("41483a"), 2.0 - i)
		k.pop()
		k.pop()


# 15 — Dicke, wellige Papierlagen zwischen zwei Leineneinbänden.

static func _kochbuch(k: MeshKit) -> void:
	var einband := Color("7a3a34")
	var papier := Color("e6dcc0")
	var dunkel := Color("512c2b")
	for i: int in range(6):
		var z := -10.5 + i * 4.2
		var versatz := sin(i * 2.2) * 1.6
		k.mat(papier.lerp(Color("bcae8c"), 0.10 + 0.07 * (i % 3)), 0.0, 0.95)
		k.push(Vector3(0, 0, z))
		k.extrude(PackedVector2Array([
			Vector2(-63, -96), Vector2(54, -96 + versatz),
			Vector2(68, -94), Vector2(70 + versatz, -63),
			Vector2(68, -27), Vector2(70, 13 + versatz),
			Vector2(68 + versatz, 55), Vector2(69, 92),
			Vector2(58, 96), Vector2(-63, 96)
		]), 4.05, 0.45)
		k.pop()
	k.mat(einband, 0.0, 0.85)
	for z: float in [-14.0, 14.0]:
		_platte(k, Vector3(0, 0, z), 148, 202, 4, 5, 1.1)
	k.mat(dunkel, 0.0, 0.84)
	k.push(Vector3(-68, 0, 0))
	k.extrude(MeshKit.round_rect(16, 202, 6, 3), 33, 3)
	k.pop()
	k.mat(Color("955347"), 0.0, 0.86)
	for y: float in [-78.0, -65.0, 65.0, 78.0]:
		k.box(Vector3(17, 4, 34), 1.4, Vector3(-68, y, 0))
	k.mat(Color("b28c65"), 0.05, 0.78)
	_rahmen(k, Vector3(6, 2, -16.7), 112, 174, 6, 1.8, 1.0)
	k.mat(papier, 0.0, 0.95)
	_platte(k, Vector3(7, 35, -17.5), 99, 66, 2, 4, 0.5)
	_schrift(k, "REZEPTE", 12, Vector3(7, 50, -19.2), dunkel)
	_schrift(k, "FUER", 8.5, Vector3(22, 25, -19.2), Color("665040"))
	_schrift(k, "8", 17, Vector3(-7, 25, -19.2), Color("524336"))
	k.mat(Color("65332b"), 0.0, 0.9)
	_linie(k, PackedVector3Array([
		Vector3(-17, 34, -20.1), Vector3(-10, 28, -20.3),
		Vector3(-3, 24, -20.1), Vector3(4, 16, -20.2)
	]), 1.2, 5)
	# Eingezogene Fettflecken auf dem Leinen und am Papierschild.
	k.mat(Color("63352d"), 0.0, 0.53)
	_oval(k, Vector3(32, -53, -16.4), Vector3(17, 12, 0.9), 12, 4)
	_oval(k, Vector3(44, -44, -16.45), Vector3(9, 7, 0.85), 10, 4)
	_oval(k, Vector3(-24, -71, -16.4), Vector3(6, 5, 0.8), 8, 4)
	k.mat(Color("c6ae7d"), 0.0, 0.64)
	_oval(k, Vector3(44, 13, -18.6), Vector3(8, 6, 0.8), 10, 4)
	# Der Kabelbinder ist zwischen zwei Lagen eingeklemmt.
	k.mat(Color("57645d"), 0.0, 0.72)
	k.box(Vector3(7, 45, 1.6), 0.45, Vector3(36, 84, 1.8))
	k.box(Vector3(11, 8, 6), 1.0, Vector3(36, 106, 1.8))
	k.mat(Color("303b36"), 0.0, 0.83)
	k.box(Vector3(6, 2.5, 0.9), 0.0, Vector3(36, 106, -1.65))
	for j: int in range(4):
		k.box(Vector3(5, 0.9, 0.7), 0.0, Vector3(36, 96 + j * 2, 0.65))


# 16 — Die Schale ist an einer Seite eingedrückt.

static func _kelle(k: MeshKit) -> void:
	var stahl := Color("a9b0b5")
	var seiten := 24
	var punkte := PackedVector3Array()
	var indizes := PackedInt32Array()
	var profil := PackedVector2Array([
		Vector2(2, 35), Vector2(14, 33), Vector2(29, 26),
		Vector2(41, 12), Vector2(48, -5), Vector2(50, -14),
		Vector2(49, -17), Vector2(46.5, -16), Vector2(45, -6),
		Vector2(38, 10), Vector2(27, 23), Vector2(13, 30), Vector2(2, 32)
	])
	for j: int in range(profil.size()):
		for i: int in range(seiten):
			var t := TAU * i / seiten
			var druck := maxf(0.0, cos(t - 0.53))
			druck = pow(druck, 18.0) * smoothstep(22.0, 48.0, profil[j].x)
			var r := profil[j].x - 9.0 * druck
			punkte.push_back(Vector3(
				r * cos(t), r * sin(t), profil[j].y + 6.0 * druck
			))
	for j: int in range(profil.size() - 1):
		for i: int in range(seiten):
			var a := j * seiten + i
			var b := j * seiten + (i + 1) % seiten
			indizes.append_array(PackedInt32Array([
				a, b + seiten, b, a, a + seiten, b + seiten
			]))
	for i: int in range(seiten):
		var a := (profil.size() - 1) * seiten + i
		var b := (profil.size() - 1) * seiten + (i + 1) % seiten
		indizes.append_array(PackedInt32Array([i, (i + 1) % seiten, b, i, b, a]))
	k.mat(stahl, 0.82, 0.36)
	k.raw(punkte, indizes, 49.0)
	k.mat(Color("929b9f"), 0.8, 0.42)
	_scheibe(k, Vector3(0, 0, 33.5), 3, 3.5, 12, 0.5)
	k.mat(stahl, 0.8, 0.41)
	k.push(Vector3(0, 0, 3))
	k.extrude(PackedVector2Array([
		Vector2(-14, 28), Vector2(14, 28), Vector2(13, 52),
		Vector2(8, 83), Vector2(7, 242), Vector2(9, 258),
		Vector2(-9, 258), Vector2(-7, 242), Vector2(-8, 83),
		Vector2(-13, 52)
	]), 5, 1.7)
	k.pop()
	k.mat(Color("818b91"), 0.8, 0.48)
	for y: float in [38.0, 54.0]:
		_scheibe(k, Vector3(0, y, -0.2), 3.6, 2.8, 10, 0.6)
	k.mat(stahl, 0.78, 0.43)
	k.box(Vector3(12, 105, 6), 2.0, Vector3(1, 294, 5))
	_bogen(k, PackedVector3Array([
		Vector3(1, 333, 5), Vector3(1, 354, 4),
		Vector3(1, 364, 12), Vector3(1, 365, 27),
		Vector3(1, 356, 37), Vector3(1, 340, 38)
	]), 4.5, 8, 3)
	k.mat(Color("343b3c"), 0.0, 0.83)
	_platte(k, Vector3(0.5, 250, 4), 22, 61, 13, 5, 2)
	for i: int in range(8):
		var y := 225.0 + 7.0 * i
		k.mat(Color("464e4d") if i % 2 == 0 else Color("3c4443"), 0.0, 0.78)
		k.push(Vector3(0.5, y, 4), Vector3(0, 0, -7))
		k.box(Vector3(23, 8.0, 14.5), 1.2)
		k.pop()
	k.mat(Color("555e59"), 0.0, 0.8)
	k.push(Vector3(8, 276, -4), Vector3(12, 0, -24))
	k.box(Vector3(7, 14, 1.8), 0.6)
	k.pop()


# 17 — Verriegelter Blechkasten mit plombierbarer Lasche.

static func _zuendkasten(k: MeshKit) -> void:
	var rot := Color("b0453a")
	var gelb := Color("d9b44a")
	var eisen := Color("737b7c")
	var schwarz := Color("303537")
	k.mat(rot, 0.48, 0.62)
	k.box(Vector3(230, 126, 141), 6, Vector3(0, 66, 0))
	k.mat(Color("78332e"), 0.48, 0.7)
	k.box(Vector3(234, 7, 145), 2, Vector3(0, 127, 0))
	k.mat(rot, 0.48, 0.59)
	k.box(Vector3(240, 24, 150), 5, Vector3(0, 140, 0))
	for x: float in [-98.0, 98.0]:
		for z: float in [-55.0, 55.0]:
			k.mat(schwarz, 0.0, 0.88)
			k.box(Vector3(25, 9, 24), 2.5, Vector3(x, 3, z))
	# Führung und eingeschobener T-Stößel.
	k.mat(eisen, 0.73, 0.5)
	k.push(Vector3(0, 154, 0)).cyl(27, 8, 16, 1.4).pop()
	k.mat(schwarz, 0.28, 0.62)
	k.push(Vector3(0, 161, 0)).cyl(17, 11, 16, 1.5).pop()
	k.mat(Color("a0a5a1"), 0.78, 0.42)
	k.push(Vector3(0, 174, 0)).cyl(10, 25, 14, 1.0).pop()
	k.mat(schwarz, 0.1, 0.72)
	k.push_dir(Vector3(0, 190, 0), Vector3.RIGHT).cyl(12, 128, 16, 3).pop()
	for s: float in [-1.0, 1.0]:
		k.mat(eisen, 0.69, 0.5)
		k.push_dir(Vector3(s * 61, 190, 0), Vector3.RIGHT).cyl(12.5, 6, 12, 1.0).pop()
		# Isolierte Anschlussklemmen.
		k.mat(schwarz, 0.0, 0.78)
		k.push(Vector3(s * 86, 158, -35)).cyl(12, 15, 12, 1.3).pop()
		k.mat(Color("ae9257"), 0.72, 0.56)
		k.push(Vector3(s * 86, 168, -35)).cyl(8, 12, 8, 1.0).pop()
		k.mat(gelb if s < 0 else Color("4c5352"), 0.15, 0.65)
		k.push(Vector3(s * 86, 176, -35)).cyl(10, 8, 10, 1.0).pop()
		k.mat(eisen, 0.68, 0.57)
		k.box(Vector3(30, 17, 9), 2.0, Vector3(s * 75, 129, 74))
		k.push_dir(Vector3(s * 75, 128, 79), Vector3.RIGHT).cyl(5, 33, 10, 0.8).pop()
	# Schräg gestanzte Warnbinde.
	k.mat(schwarz, 0.14, 0.76)
	k.box(Vector3(215, 27, 2), 0.6, Vector3(0, 42, -71.2))
	k.mat(gelb, 0.16, 0.72)
	for i: int in range(8):
		var x := -96.0 + i * 26.0
		k.push(Vector3(x, 42, -72.8))
		k.extrude(PackedVector2Array([
			Vector2(-6, -12), Vector2(6, -12),
			Vector2(17, 12), Vector2(5, 12)
		]), 1.0, 0.0)
		k.pop()
	k.mat(Color("d0c3a0"), 0.18, 0.8)
	_platte(k, Vector3(65, 91, -71.7), 65, 28, 2, 2, 0.4)
	_schrift(k, "Z-04", 11, Vector3(65, 91, -73.3), schwarz)
	k.mat(eisen, 0.74, 0.54)
	_platte(k, Vector3(0, 119, -76), 29, 44, 8, 4, 1.0)
	k.box(Vector3(21, 9, 18), 1.8, Vector3(0, 108, -81))
	k.mat(Color("b9bab0"), 0.82, 0.4)
	_bogen(k, PackedVector3Array([
		Vector3(-11, 85, -85), Vector3(-11, 105, -85),
		Vector3(-8, 113, -85), Vector3(0, 116, -85),
		Vector3(9, 112, -85), Vector3(11, 105, -85),
		Vector3(11, 85, -85)
	]), 3.3, 7, 2)
	k.mat(Color("ae8a44"), 0.71, 0.57)
	_platte(k, Vector3(0, 79, -85), 37, 29, 15, 4, 1.8)
	k.mat(schwarz, 0.4, 0.7)
	_scheibe(k, Vector3(0, 82, -93), 3.3, 1.6, 10, 0.2)
	k.box(Vector3(3.2, 7, 1.2), 0.3, Vector3(0, 77, -93.4))


# 18 — Unter dem großen, verblichenen Aufkleber steht ein älterer vor.

static func _gehoerschutz(k: MeshKit) -> void:
	var gelb := Color("d9b44a")
	var gummi := Color("3a3d40")
	var metall := Color("90999b")
	for z: float in [-12.0, 12.0]:
		k.mat(metall, 0.78, 0.45)
		_bogen(k, PackedVector3Array([
			Vector3(-76, 80, z), Vector3(-81, 120, z),
			Vector3(-71, 165, z), Vector3(-45, 195, z),
			Vector3(0, 205, z), Vector3(45, 195, z),
			Vector3(71, 165, z), Vector3(81, 120, z),
			Vector3(76, 80, z)
		]), 2.5, 6, 3)
	k.mat(gummi, 0.0, 0.82)
	_bogen(k, PackedVector3Array([
		Vector3(-60, 181, 0), Vector3(-38, 196, 0),
		Vector3(0, 202, 0), Vector3(38, 196, 0),
		Vector3(60, 181, 0)
	]), 9.0, 8, 3)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 64, 56, 0), Vector3(0, 0, s * 9))
		k.mat(gummi, 0.0, 0.93)
		k.push(Vector3(-s * 18, 0, 0), Vector3(0, 90, 0))
		_rahmen(k, Vector3.ZERO, 88, 108, 37, 15, 23)
		k.pop()
		k.mat(Color("535658"), 0.0, 0.82)
		k.push(Vector3(-s * 6, 0, 0), Vector3(0, 90, 0))
		_platte(k, Vector3.ZERO, 92, 107, 12, 35, 3)
		k.pop()
		k.mat(gelb, 0.12, 0.67)
		k.push(Vector3(s * 10, 0, 0), Vector3(0, 90, 0))
		_platte(k, Vector3.ZERO, 91, 103, 30, 35, 8)
		k.pop()
		k.mat(Color("ac8937"), 0.15, 0.73)
		k.push(Vector3(s * 24, 0, 0), Vector3(0, 90, 0))
		_platte(k, Vector3.ZERO, 73, 85, 7, 27, 2)
		k.pop()
		k.mat(gummi, 0.0, 0.75)
		_platte(k, Vector3(s * 12, 48, 0), 26, 32, 34, 6, 2)
		k.mat(metall, 0.76, 0.5)
		_scheibe(k, Vector3(s * 12, 43, -18), 6, 4, 12, 0.8)
		if s < 0:
			k.push(Vector3(s * 10, 0, -45.8), Vector3(0, 0, -8))
			k.mat(Color("8b9367"), 0.0, 0.91)
			_platte(k, Vector3(-2, -3, 0), 26, 36, 1.6, 3, 0.3)
			k.mat(Color("c7c1a8"), 0.0, 0.95)
			_platte(k, Vector3(2, 2, -1.4), 25, 33, 1.5, 3, 0.3)
			_schrift(k, "A5", 9, Vector3(2, 3, -2.8), Color("666c60"))
			k.mat(Color("94705b"), 0.0, 0.92)
			k.box(Vector3(17, 2, 0.8), 0.0, Vector3(2, -6, -2.8))
			k.pop()
		else:
			k.mat(Color("b7c1b6"), 0.0, 0.91)
			_scheibe(k, Vector3(10, 12, -46.1), 11, 1.8, 14, 0.4)
			_schrift(k, "7", 10, Vector3(10, 12, -47.7), Color("637e80"))
			k.mat(Color("b87561"), 0.0, 0.94)
			_platte(k, Vector3(10, -14, -46.2), 21, 13, 1.8, 3, 0.35)
			_schrift(k, "D", 7, Vector3(10, -14, -47.8), Color("dfd1af"))
		k.mat(Color("252a2c"), 0.0, 0.95)
		_linie(k, PackedVector3Array([
			Vector3(-s * 17, -4, -44.4), Vector3(-s * 20, -9, -44.8),
			Vector3(-s * 16, -15, -44.6), Vector3(-s * 19, -21, -44.0)
		]), 0.9, 4)
		k.pop()


# 19 — Neun gedrechselte Figuren und eine echte Sechskantmutter.

static func _figur(k: MeshKit, art: int, hell: bool, x: int, z: int) -> void:
	var holz := Color("e6cfa6") if hell else Color("382a25")
	var p := Vector3((x - 3.5) * 29.0, 15, (z - 3.5) * 29.0)
	k.push(p)
	k.mat(Color("414344"), 0.56, 0.62)
	k.push(Vector3(0, 1.4, 0)).cyl(9.3, 2.8, 10, 0.0).pop()
	if art == 3:
		k.mat(Color("a0a29b"), 0.83, 0.46)
		k.push(Vector3(0, 9, 0), Vector3(90, 0, 12))
		k.frame(MeshKit.ngon(13, 6, 30), MeshKit.ngon(6.6, 6, 30), 13)
		k.pop()
		k.mat(Color("707673"), 0.76, 0.59)
		k.push(Vector3(0, 14.9, 0)).torus(7.5, 1.1, 12, 4).pop()
	else:
		var h := 18.0 if art == 0 else 25.0
		k.mat(holz, 0.03, 0.55)
		k.lathe(PackedVector2Array([
			Vector2(0, 2.7), Vector2(10.5, 2.7), Vector2(11, 5),
			Vector2(8.5, 7), Vector2(5.5, 9), Vector2(4, h - 3),
			Vector2(7, h - 1), Vector2(7, h + 1), Vector2(0, h + 1)
		]), 8)
		if art == 0:
			_oval(k, Vector3(0, h + 4, 0), Vector3(5.7, 5.7, 5.7), 8, 4)
		elif art == 1:
			k.push(Vector3(0, h + 3, 0)).cyl(5, 6, 8, 0.7, 7).pop()
			k.box(Vector3(2.6, 8, 2.6), 0.3, Vector3(0, h + 9, 0))
			k.box(Vector3(7, 2.5, 2.5), 0.3, Vector3(0, h + 10, 0))
		else:
			k.push(Vector3(0, h + 4, 0)).cyl(7, 9, 8, 1.0, 2).pop()
	k.pop()


static func _schachbrett(k: MeshKit) -> void:
	var holz := Color("5a4030")
	var hell := Color("e6cfa6")
	k.mat(holz, 0.02, 0.72)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(129, 13, 260), 3, Vector3(s * 65.5, 6.5, 0))
	k.mat(Color("392c26"), 0.05, 0.79)
	k.box(Vector3(2, 10, 248), 0.3, Vector3(0, 6, 0))
	# Dünne, einzeln eingelegte Spielfelder.
	for x: int in range(8):
		for z: int in range(8):
			var farbe := hell if (x + z) % 2 == 0 else holz
			k.mat(farbe, 0.02, 0.63)
			var cx := (x - 3.5) * 29.0
			var cz := (z - 3.5) * 29.0
			var a := Vector3(cx - 14.4, 14.5, cz - 14.4)
			var b := Vector3(cx + 14.4, 14.5, cz - 14.4)
			var c := Vector3(cx + 14.4, 14.5, cz + 14.4)
			var d := Vector3(cx - 14.4, 14.5, cz + 14.4)
			k.quad(k.vert(a, Vector3.UP), k.vert(b, Vector3.UP),
				k.vert(c, Vector3.UP), k.vert(d, Vector3.UP))
	k.mat(Color("967553"), 0.04, 0.64)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(9, 4, 250), 1.0, Vector3(s * 122, 14, 0))
		k.box(Vector3(234, 4, 9), 1.0, Vector3(0, 14, s * 122))
		k.mat(Color("a38b5d"), 0.71, 0.58)
		k.push_dir(Vector3(0, 7, s * 95), Vector3.BACK).cyl(4, 27, 10, 0.6).pop()
		k.mat(Color("967553"), 0.04, 0.64)
	_figur(k, 1, true, 6, 1)
	_figur(k, 0, true, 5, 2)
	_figur(k, 0, true, 1, 3)
	_figur(k, 2, true, 3, 4)
	_figur(k, 3, true, 0, 0)
	_figur(k, 1, false, 4, 6)
	_figur(k, 0, false, 2, 5)
	_figur(k, 0, false, 6, 5)
	_figur(k, 0, false, 7, 4)
	_figur(k, 2, false, 1, 6)
	# Ein verschiebbarer dunkler Zuganzeiger am vorderen Rand.
	k.mat(Color("292422"), 0.12, 0.56)
	k.push(Vector3(72, 17, -122)).cyl(4, 3.4, 10, 0.65).pop()
	k.mat(Color("b9a17c"), 0.05, 0.7)
	k.box(Vector3(25, 1, 1.5), 0.0, Vector3(84, 16.6, -122))


# 20 — Flächige Bruchstücke mit einer durchlaufenden mineralischen Ader.

static func _steinprobe(k: MeshKit) -> void:
	var stein := Color("6e625c")
	var ader := Color("7fd3d0")
	var ringe: Array[PackedVector3Array] = [
		PackedVector3Array([
			Vector3(-40, 10, -27), Vector3(-13, 8, -41),
			Vector3(25, 8, -35), Vector3(47, 10, -12),
			Vector3(40, 9, 24), Vector3(14, 8, 38),
			Vector3(-24, 10, 35), Vector3(-45, 9, 12)
		]),
		PackedVector3Array([
			Vector3(-57, 34, -23), Vector3(-24, 31, -49),
			Vector3(29, 37, -40), Vector3(59, 33, -10),
			Vector3(48, 41, 32), Vector3(10, 35, 48),
			Vector3(-33, 27, 40), Vector3(-59, 30, 11)
		]),
		PackedVector3Array([
			Vector3(-45, 61, -28), Vector3(-18, 72, -43),
			Vector3(18, 64, -39), Vector3(45, 63, -7),
			Vector3(38, 68, 25), Vector3(6, 65, 39),
			Vector3(-29, 58, 31), Vector3(-52, 53, 6)
		]),
		PackedVector3Array([
			Vector3(-29, 76, -17), Vector3(-10, 87, -21),
			Vector3(11, 84, -19), Vector3(27, 79, -1),
			Vector3(20, 86, 16), Vector3(2, 89, 22),
			Vector3(-19, 81, 15), Vector3(-33, 74, 2)
		])
	]
	var punkte := PackedVector3Array()
	var indices := PackedInt32Array()
	var farben := PackedColorArray()
	for j: int in range(ringe.size()):
		for i: int in range(8):
			punkte.push_back(ringe[j][i])
			var ton := 0.08 + 0.13 * sin(i * 2.7 + j * 1.3)
			farben.push_back(stein.lerp(Color("a39889"), ton + 0.1 * j))
	for j: int in range(3):
		for i: int in range(8):
			var a := 8 * j + i
			var b := 8 * j + (i + 1) % 8
			indices.append_array(PackedInt32Array([a, b, b + 8, a, b + 8, a + 8]))
	punkte.push_back(Vector3(0, 7, 0))
	punkte.push_back(Vector3(-3, 90, 1))
	farben.push_back(Color("514b47"))
	farben.push_back(Color("a39487"))
	for i: int in range(8):
		var b := (i + 1) % 8
		indices.append_array(PackedInt32Array([32, b, i, 33, 24 + i, 24 + b]))
	k.mat(stein, 0.08, 0.97)
	k.raw(punkte, indices, 13.0, farben)
	# Die Ader liegt auf den tatsächlichen Kanten und Flächen des Bruchs.
	k.mat(ader, 0.18, 0.51)
	_linie(k, PackedVector3Array([
		Vector3(-41, 10, -28), Vector3(-49, 22, -27),
		Vector3(-58, 34, -24), Vector3(-42, 33, -37),
		Vector3(-25, 32, -50), Vector3(-21, 52, -47),
		Vector3(-19, 73, -44), Vector3(-11, 88, -22),
		Vector3(-3, 91, 1), Vector3(3, 90, 22),
		Vector3(7, 66, 40), Vector3(11, 36, 49)
	]), 2.7, 6)
	k.mat(Color("a1d9ca"), 0.15, 0.55)
	_linie(k, PackedVector3Array([
		Vector3(-23, 46, -48), Vector3(-9, 45, -46),
		Vector3(4, 44, -44), Vector3(15, 39, -43)
	]), 1.1, 5)
	k.mat(Color("5b9e9c"), 0.2, 0.63)
	_linie(k, PackedVector3Array([
		Vector3(-19, 73, -44), Vector3(-32, 68, -37),
		Vector3(-46, 62, -29), Vector3(-53, 54, 6)
	]), 1.55, 5)
	# Gefalzter Blechständer mit zwei aufgebogenen Haltefingern.
	k.mat(Color("838b89"), 0.68, 0.62)
	k.box(Vector3(105, 5, 82), 1.5, Vector3(0, 3, 0))
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 44, 13, 5), Vector3(0, 0, -s * 17))
		k.box(Vector3(5, 23, 49), 1.1)
		k.pop()
		k.mat(Color("676e6c"), 0.68, 0.66)
		k.box(Vector3(16, 5, 64), 1, Vector3(s * 34, 6, 0))
		k.mat(Color("838b89"), 0.68, 0.62)
	k.push(Vector3(9, 24, -44), Vector3(-8, -8, -4))
	k.mat(Color("d8cfb4"), 0.0, 0.92)
	_platte(k, Vector3.ZERO, 67, 24, 2.2, 2, 0.4)
	_schrift(k, "VON UNTEN", 7.8, Vector3(0, 0, -1.8), Color("4b4c43"), -2)
	k.pop()


# 21 — Die Spulen sind unterschiedlich voll, Seite B liegt im Fenster.

static func _walkman(k: MeshKit) -> void:
	var tuerkis := Color("7fd3d0")
	var orange := Color("d0632f")
	var dunkel := Color("333c40")
	var silber := Color("a6b0ad")
	k.mat(dunkel, 0.12, 0.76)
	_platte(k, Vector3(0, 0, 1), 96, 119, 26, 8, 3)
	k.mat(tuerkis, 0.18, 0.63)
	_platte(k, Vector3(0, 0, -8), 97, 118, 12, 7, 2.5)
	k.mat(Color("4a8585"), 0.15, 0.7)
	_rahmen(k, Vector3(0, 8, -14.5), 87, 81, 6, 2.0, 1.6)
	k.mat(Color("263337"), 0.16, 0.39)
	_platte(k, Vector3(0, 15, -15.1), 76, 45, 2.4, 5, 0.65)
	k.mat(Color("63716f"), 0.28, 0.54)
	_rahmen(k, Vector3(0, 15, -16.4), 76, 45, 5, 2.3, 1.6)
	k.mat(Color("b9b9a3"), 0.0, 0.78)
	_platte(k, Vector3(0, 15, -16.7), 68, 35, 1.3, 3, 0.3)
	for s: float in [-1.0, 1.0]:
		var x := s * 18
		k.mat(Color("4a342c"), 0.06, 0.64)
		_scheibe(k, Vector3(x, 16, -17.7), 12.5 if s < 0 else 9.2, 1.3, 16, 0.2)
		k.mat(Color("d7d2bc"), 0.12, 0.64)
		_scheibe(k, Vector3(x, 16, -18.4), 6.7, 1.5, 12, 0.3)
		k.mat(dunkel, 0.12, 0.68)
		_scheibe(k, Vector3(x, 16, -19.2), 3.4, 1.0, 6, 0.0)
		for j: int in range(3):
			var t := TAU * j / 3.0
			k.push(Vector3(x + cos(t) * 5, 16 + sin(t) * 5, -19.5), Vector3(0, 0, rad_to_deg(t)))
			k.box(Vector3(2.3, 1.4, 0.8), 0.0)
			k.pop()
	k.mat(Color("494f48"), 0.0, 0.8)
	k.box(Vector3(15, 6, 1), 0.2, Vector3(0, 17, -17.8))
	_schrift(k, "B", 8.0, Vector3(0, 6, -18.3), Color("363c36"))
	k.mat(orange, 0.0, 0.71)
	k.box(Vector3(68, 3, 1.2), 0.3, Vector3(0, -16, -15))
	_schrift(k, "STEREO", 6.5, Vector3(13, -25, -15.1), dunkel)
	# Tastensatz und gerändeltes Lautstärkerad.
	for i: int in range(5):
		k.mat(orange if i == 1 else dunkel, 0.09, 0.67)
		k.box(Vector3(13, 8, 15), 1.3, Vector3(-31 + i * 15, 62, 0))
		k.mat(silber, 0.32, 0.57)
		k.box(Vector3(6, 1.3, 1), 0.0, Vector3(-31 + i * 15, 62, -8))
	k.mat(dunkel, 0.16, 0.62)
	k.push_dir(Vector3(48, 24, 0), Vector3.RIGHT).cyl(10, 5, 16, 0.7).pop()
	k.mat(silber, 0.63, 0.5)
	k.box(Vector3(31, 73, 5), 2, Vector3(0, -1, 15))
	k.mat(dunkel, 0.15, 0.73)
	k.box(Vector3(24, 53, 3), 1, Vector3(0, -3, 18))
	# Dünner Federstahlbügel, vor dem Gerät zusammengelegt.
	k.mat(silber, 0.78, 0.45)
	_bogen(k, PackedVector3Array([
		Vector3(-37, -38, -20), Vector3(-46, -15, -20),
		Vector3(-46, 19, -20), Vector3(-36, 48, -20),
		Vector3(-18, 65, -20), Vector3(1, 69, -20),
		Vector3(24, 61, -20), Vector3(43, 35, -20),
		Vector3(46, 0, -20), Vector3(36, -37, -20)
	]), 1.4, 6, 2)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(31 * s, -40 + s * 2, -21), Vector3(0, 0, s * 14))
		k.mat(dunkel, 0.19, 0.69)
		_scheibe(k, Vector3(0, 0, 0), 15, 5, 14, 1.1)
		k.mat(orange, 0.0, 0.96)
		k.push_dir(Vector3(0, 0, -3.2), Vector3.FORWARD)
		k.torus(11, 4.8, 16, 7)
		k.pop()
		k.mat(Color("9a4f2c"), 0.0, 0.98)
		_scheibe(k, Vector3(0, 0, -4), 7.5, 2.5, 12, 0.7)
		k.pop()
	k.mat(Color("414b49"), 0.0, 0.83)
	_bogen(k, PackedVector3Array([
		Vector3(-30, -52, -21), Vector3(-20, -65, -15),
		Vector3(10, -68, -9), Vector3(37, -61, -5),
		Vector3(46, -42, 3), Vector3(47, 6, 5),
		Vector3(42, 52, 5), Vector3(37, 62, 4)
	]), 1.2, 5, 2)


# 22 — Der lose Stoff fällt über einer kleinen, schweren Füllung zusammen.

static func _turnbeutel(k: MeshKit) -> void:
	var blau := Color("3f8fbf")
	var natur := Color("d6d2c8")
	var profile: Array[Vector4] = [
		Vector4(86, 3, 51, 0.025),
		Vector4(122, 13, 68, 0.039),
		Vector4(140, 43, 75, 0.041),
		Vector4(141, 91, 75, 0.043),
		Vector4(134, 143, 71, 0.049),
		Vector4(126, 192, 65, 0.063),
		Vector4(109, 232, 57, 0.094),
		Vector4(84, 270, 44, 0.13),
		Vector4(59, 294, 30, 0.17),
		Vector4(44, 308, 23, 0.20),
		Vector4(49, 319, 26, 0.23),
		Vector4(54, 330, 29, 0.24)
	]
	var mitte: Array[Vector2] = [
		Vector2(0, 0), Vector2(-1, 0), Vector2(-3, 1),
		Vector2(-2, 2), Vector2(1, 1), Vector2(4, 1),
		Vector2(7, 2), Vector2(10, 3), Vector2(12, 4),
		Vector2(13, 4), Vector2(12, 4), Vector2(10, 4)
	]
	k.mat(blau, 0.0, 0.97)
	_stoff(k, profile, mitte, 36, 9)
	k.mat(Color("337aa6"), 0.0, 0.97)
	_bogen(k, PackedVector3Array([
		Vector3(-117, 18, -32), Vector3(-137, 65, -20),
		Vector3(-132, 124, -13), Vector3(-120, 179, -14),
		Vector3(-96, 231, -11), Vector3(-66, 267, -7),
		Vector3(-30, 306, -4)
	]), 2.1, 5, 2)
	_bogen(k, PackedVector3Array([
		Vector3(113, 15, -32), Vector3(139, 65, -20),
		Vector3(133, 129, -17), Vector3(124, 184, -12),
		Vector3(111, 229, -9), Vector3(84, 267, -8),
		Vector3(55, 306, -4)
	]), 2.1, 5, 2)
	# Abgesetzte, geraffte Öffnung.
	k.mat(Color("2f7094"), 0.0, 0.95)
	_oval(k, Vector3(10, 330, 4), Vector3(43, 3, 20), 18, 4)
	k.mat(natur, 0.0, 0.95)
	k.push(Vector3(13, 307, 4), Vector3.ZERO, Vector3(1, 1, 0.56))
	k.torus(51, 4.8, 28, 6)
	k.pop()
	for s: float in [-1.0, 1.0]:
		var x := 13.0 + s * 46.0
		k.mat(natur, 0.0, 0.97)
		_bogen(k, PackedVector3Array([
			Vector3(x, 307, -7), Vector3(x + s * 15, 331, -11),
			Vector3(x + s * 8, 365, -5), Vector3(16 + s * 24, 390, 1),
			Vector3(13, 395, 4), Vector3(13 - s * 24, 388, 8),
			Vector3(13 - s * 50, 354, 9), Vector3(13 - s * 46, 310, 7)
		]), 3.8, 6, 2)
		_oval(k, Vector3(x, 308, -8), Vector3(7, 8, 6), 8, 4)
		k.mat(Color("aca99b"), 0.0, 0.92)
		_linie(k, PackedVector3Array([
			Vector3(x, 306, -9), Vector3(x + s * 11, 287, -17),
			Vector3(x + s * 8, 268, -23)
		]), 3.1, 6)
	# Aufgenähter Stern, die Spitzen sind einzeln festgesteppt.
	var stern := PackedVector2Array()
	for i: int in range(10):
		var t := PI * 0.5 + TAU * i / 10.0
		var r := 50.0 if i % 2 == 0 else 22.0
		stern.push_back(Vector2(cos(t), sin(t)) * r)
	k.push(Vector3(-4, 130, -74), Vector3(-5, 0, -7))
	k.mat(natur, 0.0, 0.98)
	k.extrude(stern, 5, 0.8)
	k.mat(Color("a1a99e"), 0.0, 0.98)
	for i: int in range(10):
		var a := stern[i] * 0.91
		var b := stern[(i + 1) % 10] * 0.91
		_stiche(k, Vector3(a.x, a.y, -3.2), Vector3(b.x, b.y, -3.2), 4, 0.7)
	k.pop()
	k.mat(Color("6aa2bf"), 0.0, 0.96)
	_bogen(k, PackedVector3Array([
		Vector3(-97, 31, -52), Vector3(-62, 20, -65),
		Vector3(-8, 16, -69), Vector3(51, 20, -65), Vector3(98, 29, -51)
	]), 1.7, 5, 2)


# 23 — Die letzte Geschichte endet auf einem nachgezeichneten Blatt.

static func _rakete(k: MeshKit, p: Vector3, massstab: float, bunt: bool) -> void:
	var papier := Color("ead9af") if bunt else Color("9b927d")
	var rot := Color("ab4932") if bunt else Color("756e60")
	var blau := Color("3f8fbf") if bunt else Color("837a67")
	k.push(p, Vector3(0, 0, -22), Vector3.ONE * massstab)
	k.mat(rot, 0.0, 0.88)
	for s: float in [-1.0, 1.0]:
		k.extrude(PackedVector2Array([
			Vector2(s * 7, -13), Vector2(s * 23, -31),
			Vector2(s * 20, -6), Vector2(s * 9, 5)
		]), 0.65, 0.0)
	k.mat(papier, 0.0, 0.91)
	k.push(Vector3(0, 0, -0.7))
	k.extrude(PackedVector2Array([
		Vector2(-9, -22), Vector2(9, -22), Vector2(13, 0),
		Vector2(11, 18), Vector2(6, 31), Vector2(0, 40),
		Vector2(-6, 31), Vector2(-11, 18), Vector2(-13, 0)
	]), 0.7, 0.0)
	k.pop()
	k.mat(rot, 0.0, 0.9)
	k.push(Vector3(0, 0, -1.4))
	k.extrude(PackedVector2Array([
		Vector2(-10, 19), Vector2(10, 19), Vector2(0, 40)
	]), 0.65, 0.0)
	k.pop()
	k.mat(blau, 0.0, 0.78)
	_scheibe(k, Vector3(0, 6, -1.7), 7, 0.7, 12, 0.0)
	k.mat(Color("e6bb68") if bunt else Color("b9a989"), 0.0, 0.89)
	k.push(Vector3(0, 0, -0.5))
	k.extrude(PackedVector2Array([
		Vector2(-7, -23), Vector2(7, -23), Vector2(3, -37),
		Vector2(0, -46), Vector2(-4, -34)
	]), 0.65, 0.0)
	k.pop()
	k.pop()


static func _comic(k: MeshKit) -> void:
	var orange := Color("d0632f")
	var blau := Color("3f8fbf")
	var papier := Color("dfd0ad")
	var tinte := Color("323e4a")
	# Mehrere ungleich weit herausstehende Papierlagen.
	for i: int in range(4):
		var a := float(i)
		k.mat(papier.lerp(Color("b6a887"), 0.12 * i), 0.0, 0.97)
		k.push(Vector3(0, 0, -1.35 + a * 0.9))
		k.extrude(PackedVector2Array([
			Vector2(-80, -118), Vector2(57 + a, -119),
			Vector2(75 + a, -115), Vector2(80 + a, -87),
			Vector2(79, -43 + a), Vector2(82, -11),
			Vector2(79 + a, 33), Vector2(81, 78 + a),
			Vector2(76, 117), Vector2(-80, 119)
		]), 0.82, 0.0)
		k.pop()
	# Eine lose, schräg herausgerutschte Seite.
	k.mat(Color("e9debf"), 0.0, 0.97)
	k.push(Vector3(3, -3, 2.0), Vector3(0, 0, -3))
	k.extrude(PackedVector2Array([
		Vector2(-77, -119), Vector2(70, -119), Vector2(80, -113),
		Vector2(81, -70), Vector2(79, -20), Vector2(82, 36),
		Vector2(78, 114), Vector2(-77, 119)
	]), 0.75, 0.0)
	k.pop()
	k.mat(orange, 0.0, 0.83)
	k.push(Vector3(0, 0, -2.2))
	k.extrude(PackedVector2Array([
		Vector2(-82, -120), Vector2(60, -120), Vector2(80, -101),
		Vector2(81, -63), Vector2(78, -57), Vector2(81, -51),
		Vector2(81, 84), Vector2(78, 92), Vector2(80, 120),
		Vector2(-82, 120)
	]), 0.9, 0.0)
	k.pop()
	k.mat(blau, 0.0, 0.86)
	k.push(Vector3(0, -10, -3.1))
	k.extrude(PackedVector2Array([
		Vector2(-72, -78), Vector2(-30, -94), Vector2(70, -67),
		Vector2(73, 42), Vector2(42, 76), Vector2(-69, 66)
	]), 0.75, 0.0)
	k.pop()
	k.mat(Color("e2bc72"), 0.0, 0.9)
	_scheibe(k, Vector3(26, -30, -3.9), 30, 0.7, 18, 0.0)
	k.mat(Color("c88547"), 0.0, 0.89)
	_oval(k, Vector3(37, -24, -4.4), Vector3(8, 5, 0.45), 10, 4)
	_oval(k, Vector3(18, -45, -4.4), Vector3(5, 4, 0.45), 8, 4)
	_schrift(k, "ORBIT", 26, Vector3(3, 91, -3.4), Color("f0dfab"), -2)
	_schrift(k, "17", 10, Vector3(-62, 111, -3.4), tinte)
	_rakete(k, Vector3(-13, 1, -4.0), 1.5, true)
	k.mat(Color("f0dfb8"), 0.0, 0.87)
	for i: int in range(9):
		var x := -58.0 + (i * 37) % 119
		var y := -68.0 + (i * 53) % 127
		if absf(x + 13.0) > 27.0:
			k.box(Vector3(3.4, 1, 0.7), 0.0, Vector3(x, y, -4.3))
			k.box(Vector3(1, 3.4, 0.7), 0.0, Vector3(x, y, -4.4))
	# Abgeknickte, helle Ecke und zwei alte Drahtklammern.
	k.mat(Color("d6bf95"), 0.0, 0.95)
	k.push(Vector3(0, 0, -3.2))
	k.extrude(PackedVector2Array([
		Vector2(60, -119), Vector2(79, -100), Vector2(59, -99)
	]), 0.8, 0.0)
	k.pop()
	k.mat(Color("8c8372"), 0.64, 0.69)
	for y: float in [-66.0, 66.0]:
		_linie(k, PackedVector3Array([
			Vector3(-78, y - 6, -3.3), Vector3(-81, y - 6, -3.5),
			Vector3(-82, y + 6, -3.5), Vector3(-78, y + 6, -3.3)
		]), 0.6, 5)
	# Rückseite des losen Blattes mit drei ungleich gezeichneten Panels.
	k.push(Vector3(1, -3, 2.8), Vector3(0, 180, 0))
	k.mat(Color("817c6c"), 0.0, 0.97)
	for j: int in range(3):
		var y := 72.0 - 72.0 * j
		_linie(k, PackedVector3Array([
			Vector3(-63, y - 30, -0.5), Vector3(-64, y + 29, -0.5),
			Vector3(62, y + 30, -0.5), Vector3(64, y - 28, -0.5),
			Vector3(-63, y - 30, -0.5)
		]), 0.65, 4)
	_rakete(k, Vector3(-23, 70, -0.8), 0.53, false)
	_rakete(k, Vector3(24, -2, -0.8), 0.42, false)
	k.mat(Color("797568"), 0.0, 0.97)
	_linie(k, PackedVector3Array([
		Vector3(-58, -82, -0.7), Vector3(-41, -74, -0.7),
		Vector3(-24, -72, -0.7), Vector3(-5, -75, -0.7),
		Vector3(19, -70, -0.7), Vector3(55, -78, -0.7)
	]), 0.7, 4)
	_schrift(k, "ENDE", 10, Vector3(2, -60, -1.0), Color("777265"), 3)
	k.pop()


# 24 — Ein schwaches, warmes Licht hinter dem geriffelten Schutzring.

static func _taschenlampe(k: MeshKit) -> void:
	var oliv := Color("6b7a55")
	var licht := Color("ffd890")
	var dunkel := Color("374338")
	var rand := Color("4e5e45")
	var metall := Color("8c9587")
	k.mat(oliv, 0.08, 0.72)
	k.lathe(PackedVector2Array([
		Vector2(0, 4), Vector2(22, 4), Vector2(25, 8),
		Vector2(25, 31), Vector2(23, 35), Vector2(23, 119),
		Vector2(25, 124), Vector2(25, 139), Vector2(22, 145),
		Vector2(0, 145)
	]), 20)
	k.mat(dunkel, 0.08, 0.79)
	k.push(Vector3(0, 10, 0)).cyl(27, 20, 20, 2.2).pop()
	k.mat(rand, 0.05, 0.76)
	for y: float in [6.0, 13.0, 24.0, 118.0, 126.0]:
		k.push(Vector3(0, y, 0)).torus(25, 1.65, 20, 5).pop()
	# Breite, längs laufende Griffstege.
	for i: int in range(12):
		var t := TAU * i / 12.0
		k.mat(Color("63734e"), 0.06, 0.77)
		k.push(Vector3.ZERO, Vector3(0, rad_to_deg(t), 0))
		k.box(Vector3(4.5, 76, 3.0), 1.2, Vector3(0, 74, -23))
		k.pop()
	k.mat(oliv, 0.09, 0.69)
	_platte(k, Vector3(0, 153, 0), 55, 64, 49, 16, 6)
	k.push_dir(Vector3(0, 157, -13), Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(0, -12), Vector2(24, -12), Vector2(27, -8),
		Vector2(29, 7), Vector2(30, 19), Vector2(28, 23),
		Vector2(23, 23), Vector2(21, 19), Vector2(0, 19)
	]), 20)
	k.pop()
	k.mat(dunkel, 0.1, 0.71)
	k.push_dir(Vector3(0, 157, -34), Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(23, -5), Vector2(29, -5), Vector2(30, -3),
		Vector2(30, 5), Vector2(28, 7), Vector2(22, 7),
		Vector2(21, 5), Vector2(21, -3), Vector2(23, -5)
	]), 20)
	k.pop()
	k.mat(Color("c6b790"), 0.68, 0.4)
	k.push_dir(Vector3(0, 157, -37), Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(5, -3), Vector2(21.5, 1), Vector2(21.5, 3),
		Vector2(19, 3), Vector2(5, -1), Vector2(5, -3)
	]), 16)
	k.pop()
	k.mat(licht, 0.06, 0.3, 0.23)
	_oval(k, Vector3(0, 157, -39.5), Vector3(20.8, 20.8, 3.3), 20, 8)
	k.mat(Color("ffe7b9"), 0.02, 0.24, 0.37)
	_oval(k, Vector3(0, 157, -42), Vector3(6.5, 6.5, 1.6), 12, 5)
	k.mat(rand, 0.04, 0.78)
	_platte(k, Vector3(0, 105, -25), 19, 30, 5, 4, 1.2)
	k.mat(dunkel, 0.04, 0.8)
	_platte(k, Vector3(0, 110, -28), 14, 15, 4, 3, 0.8)
	k.mat(Color("98a187"), 0.1, 0.72)
	for y: float in [107.0, 111.0, 115.0]:
		k.box(Vector3(10, 1.2, 1.0), 0.0, Vector3(0, y, -30.4))
	# Federnder Gürtelclip mit zurückgebogenem Ende.
	k.mat(metall, 0.72, 0.53)
	k.push(Vector3(0, 0, 0), Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-22, 142), Vector2(-30, 145), Vector2(-35, 140),
		Vector2(-35, 72), Vector2(-32, 66), Vector2(-29, 65),
		Vector2(-29, 70), Vector2(-32, 75), Vector2(-32, 138),
		Vector2(-29, 141), Vector2(-23, 138)
	]), 15, 0.7)
	k.pop()
	k.mat(Color("596456"), 0.52, 0.66)
	k.push_dir(Vector3(0, 136, 32), Vector3.BACK).cyl(4, 5, 10, 0.6).pop()
	k.mat(Color("d1c9a6"), 0.0, 0.86)
	_platte(k, Vector3(0, 40, -25), 26, 12, 1.6, 2, 0.3)
	_schrift(k, "11", 7, Vector3(0, 40, -26.5), Color("4d5949"))

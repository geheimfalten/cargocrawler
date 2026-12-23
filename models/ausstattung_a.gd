extends RefCounted
## Anselm Frey – Wohnbereich, Messe und technische Ausstattung.

static func ids() -> PackedStringArray:
	return ["koje", "spind", "kombuese", "tisch", "stuhl", "konsole", "regal", "werkbank"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"koje": _koje(k)
		"spind": _spind(k)
		"kombuese": _kombuese(k)
		"tisch": _tisch(k)
		"stuhl": _stuhl(k)
		"konsole": _konsole(k)
		"regal": _regal(k)
		"werkbank": _werkbank(k)
	return k.recenter()


# Gemeinsame Ausstattung der Frey.

static func _stahl(k: MeshKit) -> void:
	k.mat(Color("879294"), 0.81, 0.39)


static func _rahmen(k: MeshKit) -> void:
	k.mat(Color("39484d"), 0.64, 0.53)


static func _lack(k: MeshKit) -> void:
	k.mat(Color("b9b8a8"), 0.32, 0.61)


static func _dunkel(k: MeshKit) -> void:
	k.mat(Color("192326"), 0.24, 0.76)


static func _orange(k: MeshKit) -> void:
	k.mat(Color("d16a2e"), 0.32, 0.53)


static func _schrift(k: MeshKit, txt: String, h: float, p: Vector3) -> void:
	k.push(p, Vector3(0, 180, 0)).label(txt, h).pop()


static func _rohr(k: MeshKit, a: Vector3, b: Vector3, r: float, sides: int = 8) -> void:
	k.tube(PackedVector3Array([a, b]), r, sides)


static func _griff(k: MeshKit, p: Vector3, breite: float, ausladung: float, r: float) -> void:
	var w: float = breite * 0.5
	var b: float = minf(ausladung * 0.42, breite * 0.16)
	k.push(p)
	k.tube(PackedVector3Array([
		Vector3(-w, 0, 0),
		Vector3(-w, 0, -ausladung + b),
		Vector3(-w + b * 0.3, 0, -ausladung + b * 0.3),
		Vector3(-w + b, 0, -ausladung),
		Vector3(w - b, 0, -ausladung),
		Vector3(w - b * 0.3, 0, -ausladung + b * 0.3),
		Vector3(w, 0, -ausladung + b),
		Vector3(w, 0, 0)
	]), r, 8)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, r: float, tiefe: float, sides: int = 12) -> void:
	k.push_dir(p, Vector3.FORWARD).cyl(r, tiefe, sides, 0.0015).pop()


static func _schild(k: MeshKit, p: Vector3, breite: float, hoehe: float, txt: String) -> void:
	_rahmen(k)
	k.box(Vector3(breite, hoehe, 0.009), 0.003, p)
	k.mat(Color("e5dfc6"), 0.06, 0.65)
	_schrift(k, txt, hoehe * 0.53, p + Vector3(0, 0, -0.0055))


static func _schlitz(k: MeshKit, p: Vector3, breite: float) -> void:
	_dunkel(k)
	k.box(Vector3(breite, 0.015, 0.008), 0.002, p)
	k.mat(Color("778487"), 0.52, 0.54)
	k.push(p + Vector3(0, 0.009, -0.005), Vector3(-26, 0, 0))
	k.box(Vector3(breite + 0.008, 0.006, 0.019), 0.0015)
	k.pop()


# Zwei gekreuzte Scharen von Leinen mit einem gemeinsamen Durchhang.
# Die gerissene Leine endet frei vor der Bespannung.
static func _netz(k: MeshKit, mitte: Vector3, w: float, h: float, spalten: int, reihen: int, r: float, riss: int) -> void:
	k.push(mitte)
	var dx: float = w / float(spalten)
	var dy: float = h / float(reihen)
	for richtung: int in [-1, 1]:
		for i: int in range(-reihen, spalten + 1):
			var pfad := PackedVector3Array()
			for j: int in range(reihen + 1):
				var u: int = i + j
				if u < 0 or u > spalten:
					continue
				var x: float = (float(u) * dx - w * 0.5) * float(richtung)
				var y: float = float(j) * dy - h * 0.5
				var bauch: float = sin(PI * float(u) / float(spalten)) * sin(PI * float(j) / float(reihen))
				var z: float = -0.016 * bauch + float(richtung) * r * 0.65
				if richtung == 1 and i == riss and j == reihen - 1:
					pfad.push_back(Vector3(x - dx * 0.28, y - dy * 0.36, z - 0.018))
					break
				pfad.push_back(Vector3(x, y, z))
			if pfad.size() >= 2:
				k.tube(pfad, r, 5)
	k.pop()


static func _koje(k: MeshKit) -> void:
	# Druckgeformte Nischenschale mit eingefasster Liegewanne.
	_rahmen(k)
	k.box(Vector3(2.1, 0.105, 0.9), 0.021, Vector3(0, 0.0525, 0))
	k.box(Vector3(2.1, 0.068, 0.9), 0.017, Vector3(0, 0.966, 0))
	k.box(Vector3(2.032, 0.87, 0.047), 0.009, Vector3(0, 0.519, 0.4265))
	for s: float in [-1.0, 1.0]:
		_lack(k)
		k.box(Vector3(0.062, 0.858, 0.878), 0.016, Vector3(s * 1.019, 0.519, 0.003))
		_rahmen(k)
		k.box(Vector3(0.074, 0.856, 0.048), 0.009, Vector3(s * 1.01, 0.516, -0.417))
		_orange(k)
		k.box(Vector3(0.057, 0.111, 0.012), 0.004, Vector3(s * 1.01, 0.797, -0.442))
		_stahl(k)
		for y: float in [0.163, 0.887]:
			k.bolt(Vector3(s * 1.01, y, -0.441), Vector3.FORWARD, 0.009)

	k.mat(Color("747f7b"), 0.12, 0.8)
	for i: int in 5:
		k.box(Vector3(0.378, 0.748, 0.027), 0.013, Vector3(-0.78 + i * 0.39, 0.536, 0.397))
	_lack(k)
	k.box(Vector3(1.97, 0.055, 0.032), 0.008, Vector3(0, 0.936, -0.422))
	_schild(k, Vector3(-0.716, 0.937, -0.441), 0.35, 0.046, "AF / B-17")

	# Matratze, eingefasste Polstersegmente und verrutschtes Kopfkissen.
	k.mat(Color("354b50"), 0.02, 0.93)
	k.box(Vector3(1.964, 0.125, 0.76), 0.049, Vector3(0, 0.162, -0.004))
	k.mat(Color("657b79"), 0.0, 0.94)
	for i: int in 6:
		k.box(Vector3(0.319, 0.063, 0.748), 0.029, Vector3(-0.806 + i * 0.322, 0.223, -0.005))
	k.mat(Color("bcb7a1"), 0.0, 0.96)
	k.push(Vector3(-0.73, 0.291, 0.015), Vector3(-4, -7, 5))
	k.ellipsoid(Vector3(0.223, 0.084, 0.315), 16, 8)
	k.pop()

	# Steppdecke mit ungleich hoch aufgeworfenen Kammern.
	k.mat(Color("325d64"), 0.0, 0.92)
	k.push(Vector3(0.292, 0.269, -0.017), Vector3(0, -2, 0))
	k.box(Vector3(1.293, 0.058, 0.692), 0.027)
	for i: int in 7:
		var x: float = -0.546 + i * 0.182
		var hub: float = 0.009 * sin(float(i) * 2.3)
		k.mat(Color("49797c") if i % 2 == 0 else Color("447275"), 0.0, 0.95)
		k.push(Vector3(x, 0.035 + hub, 0), Vector3(float(i % 3) - 1.0, 0, 0))
		k.ellipsoid(Vector3(0.104, 0.048, 0.343), 12, 6)
		k.pop()
	k.mat(Color("b4864a"), 0.02, 0.86)
	k.box(Vector3(0.048, 0.083, 0.69), 0.019, Vector3(-0.593, 0.028, 0))
	k.pop()

	# Lesearm mit Gelenk und tief sitzendem Reflektor.
	_rahmen(k)
	k.box(Vector3(0.145, 0.154, 0.05), 0.019, Vector3(-0.778, 0.754, 0.369))
	_stahl(k)
	_scheibe(k, Vector3(-0.778, 0.754, 0.334), 0.043, 0.029)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.778, 0.754, 0.323),
		Vector3(-0.784, 0.794, 0.221),
		Vector3(-0.731, 0.805, 0.126),
		Vector3(-0.686, 0.761, 0.091)
	]), 3), 0.013, 8)
	k.push_dir(Vector3(-0.674, 0.728, 0.075), Vector3(-0.31, 1, 0.36))
	_orange(k)
	k.lathe(PackedVector2Array([
		Vector2(0.061, -0.043), Vector2(0.065, -0.036),
		Vector2(0.041, 0.031), Vector2(0.029, 0.044),
		Vector2(0, 0.044)
	]), 16)
	k.mat(Color("d6c38c"), 0.08, 0.41, 0.13)
	k.push(Vector3(0, -0.041, 0)).cyl(0.054, 0.008, 16, 0.002).pop()
	k.pop()

	# Rueckhaltenetz und entriegelter orangefarbener Verschluss.
	k.mat(Color("b4a47b"), 0.0, 0.91)
	_netz(k, Vector3(0, 0.337, -0.407), 1.96, 0.386, 15, 3, 0.0034, 5)
	k.mat(Color("293a3c"), 0.05, 0.87)
	for y: float in [0.144, 0.53]:
		_rohr(k, Vector3(-0.991, y, -0.407), Vector3(0.991, y, -0.407), 0.009)
	_orange(k)
	k.push(Vector3(0.531, 0.516, -0.421), Vector3(0, 0, -12))
	k.frame(MeshKit.round_rect(0.091, 0.061, 0.011, 2), MeshKit.round_rect(0.059, 0.034, 0.006, 2), 0.017)
	k.pop()


static func _spind(k: MeshKit) -> void:
	_rahmen(k)
	k.box(Vector3(0.6, 1.9, 0.414), 0.021, Vector3(0, 0.95, 0.043))
	_dunkel(k)
	k.box(Vector3(0.566, 1.827, 0.026), 0.011, Vector3(0, 0.953, -0.164))
	_lack(k)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.027, 1.848, 0.053), 0.006, Vector3(s * 0.285, 0.95, -0.177))
	for y: float in [0.038, 1.862]:
		k.box(Vector3(0.555, 0.054, 0.047), 0.007, Vector3(0, y, -0.178))

	# Die Tuer ist im unteren Drittel nach aussen geknickt.
	k.mat(Color("738d8d"), 0.37, 0.58)
	k.push(Vector3(0, 0, 0), Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(0.181, 0.079), Vector2(0.207, 0.079),
		Vector2(0.229, 0.392), Vector2(0.215, 0.632),
		Vector2(0.206, 0.813), Vector2(0.206, 1.823),
		Vector2(0.179, 1.823), Vector2(0.179, 0.812),
		Vector2(0.188, 0.63), Vector2(0.202, 0.392)
	]), 0.526, 0.004)
	k.pop()

	# Eingepresste Felder und farbig abgesetzte Inventarnummer.
	k.mat(Color("597474"), 0.34, 0.63)
	k.box(Vector3(0.454, 0.541, 0.009), 0.004, Vector3(0, 1.126, -0.207))
	k.mat(Color("789493"), 0.31, 0.6)
	k.box(Vector3(0.427, 0.511, 0.008), 0.003, Vector3(0, 1.128, -0.213))
	_orange(k)
	k.box(Vector3(0.452, 0.161, 0.011), 0.004, Vector3(0, 1.702, -0.208))
	k.mat(Color("efe1ba"), 0.02, 0.68)
	_schrift(k, "B-17", 0.103, Vector3(0, 1.705, -0.215))
	_schild(k, Vector3(0.032, 1.267, -0.221), 0.251, 0.057, "A. FREY")

	for i: int in 5:
		_schlitz(k, Vector3(0, 1.453 + i * 0.032, -0.208), 0.351)
	k.push(Vector3(0, 0.193, -0.215), Vector3(-4, 0, 0))
	for i: int in 4:
		_schlitz(k, Vector3(0, i * 0.032, -0.002), 0.328)
	k.pop()

	# Scharnierbaender mit sichtbaren Achsen.
	for y: float in [0.286, 0.952, 1.636]:
		_rahmen(k)
		k.box(Vector3(0.079, 0.098, 0.019), 0.005, Vector3(0.244, y, -0.208 if y > 0.5 else -0.224))
		_stahl(k)
		k.push(Vector3(0.272, y, -0.222 if y > 0.5 else -0.232))
		k.cyl(0.012, 0.125, 10, 0.002)
		k.pop()
		for d: float in [-0.032, 0.032]:
			_scheibe(k, Vector3(0.224, y + d, -0.22 if y > 0.5 else -0.236), 0.006, 0.005, 8)

	# Versenkte Falle und kurzer, schief haengender Knebel.
	_dunkel(k)
	k.push(Vector3(-0.183, 1.018, -0.221))
	k.extrude(MeshKit.round_rect(0.112, 0.232, 0.024, 3), 0.013, 0.003)
	k.pop()
	_stahl(k)
	_scheibe(k, Vector3(-0.183, 1.079, -0.231), 0.027, 0.016)
	_dunkel(k)
	k.box(Vector3(0.005, 0.024, 0.004), 0.001, Vector3(-0.183, 1.079, -0.241))
	_orange(k)
	k.push(Vector3(-0.183, 0.987, -0.235), Vector3(0, 0, -11))
	k.box(Vector3(0.032, 0.105, 0.03), 0.009)
	k.pop()
	_stahl(k)
	for x: float in [-0.267, 0.267]:
		for y: float in [0.035, 1.865]:
			k.bolt(Vector3(x, y, -0.202), Vector3.FORWARD, 0.008)


static func _kombuese(k: MeshKit) -> void:
	# Unterschrank, Sockel und rueckwaertiger Versorgungsschacht.
	_rahmen(k)
	k.box(Vector3(1.74, 0.113, 0.501), 0.012, Vector3(0, 0.0565, 0.036))
	k.box(Vector3(1.792, 0.77, 0.532), 0.015, Vector3(0, 0.484, 0.022))
	k.box(Vector3(1.8, 1.147, 0.086), 0.013, Vector3(0, 1.4265, 0.257))
	for s: float in [-1.0, 1.0]:
		_lack(k)
		k.box(Vector3(0.055, 1.11, 0.51), 0.011, Vector3(s * 0.8725, 1.44, 0.019))

	for i: int in 3:
		var x: float = -0.584 + i * 0.584
		_lack(k)
		k.box(Vector3(0.567, 0.706, 0.031), 0.011, Vector3(x, 0.485, -0.248))
		_rahmen(k)
		k.box(Vector3(0.429, 0.045, 0.014), 0.004, Vector3(x, 0.749, -0.267))
		_stahl(k)
		_griff(k, Vector3(x, 0.748, -0.271), 0.243, 0.021, 0.007)
		for j: int in 3:
			_schlitz(k, Vector3(x, 0.185 + j * 0.032, -0.266), 0.342)

	# Arbeitsplatte aus getrennten Wangen mit echter Beckenoeffnung.
	_stahl(k)
	k.box(Vector3(0.198, 0.058, 0.587), 0.009, Vector3(-0.801, 0.887, 0.001))
	k.box(Vector3(1.077, 0.058, 0.587), 0.009, Vector3(0.3615, 0.887, 0.001))
	k.box(Vector3(0.54, 0.058, 0.103), 0.006, Vector3(-0.44, 0.887, -0.241))
	k.box(Vector3(0.54, 0.058, 0.13), 0.006, Vector3(-0.44, 0.887, 0.229))
	k.mat(Color("58686a"), 0.85, 0.43)
	k.push(Vector3(-0.44, 0.91, -0.013), Vector3(-90, 0, 0))
	k.frame(MeshKit.round_rect(0.585, 0.415, 0.06, 3), MeshKit.round_rect(0.493, 0.327, 0.048, 3), 0.024)
	k.pop()
	# Dunkler Boden knapp unter der Einfassung.
	k.mat(Color("344649"), 0.72, 0.59)
	k.push(Vector3(-0.44, 0.874, -0.013), Vector3(-90, 0, 0))
	k.extrude(MeshKit.round_rect(0.51, 0.35, 0.046, 3), 0.012, 0.004)
	k.pop()
	_stahl(k)
	k.push(Vector3(-0.44, 0.882, -0.013)).cyl(0.047, 0.006, 16, 0.001).pop()
	_dunkel(k)
	k.push(Vector3(-0.44, 0.886, -0.013)).cyl(0.032, 0.004, 12, 0.001).pop()

	_stahl(k)
	k.push(Vector3(-0.44, 0.944, 0.188)).cyl(0.036, 0.064, 14, 0.004).pop()
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.44, 0.956, 0.188),
		Vector3(-0.44, 1.11, 0.188),
		Vector3(-0.44, 1.159, 0.146),
		Vector3(-0.44, 1.154, 0.019),
		Vector3(-0.44, 1.105, -0.008)
	]), 3), 0.014, 10)
	_rahmen(k)
	k.push(Vector3(-0.44, 1.097, -0.008)).cyl(0.021, 0.032, 12, 0.003).pop()
	_orange(k)
	k.box(Vector3(0.087, 0.018, 0.024), 0.005, Vector3(-0.382, 0.973, 0.188))

	# Zwei Warmhaltefaecher mit getoenten Sichtfenstern.
	_rahmen(k)
	k.box(Vector3(0.918, 0.716, 0.463), 0.016, Vector3(-0.389, 1.632, 0.004))
	for i: int in 2:
		var y: float = 1.46 + i * 0.345
		_lack(k)
		k.box(Vector3(0.881, 0.325, 0.033), 0.012, Vector3(-0.389, y, -0.232))
		_dunkel(k)
		k.push(Vector3(-0.46, y + 0.02, -0.251))
		k.extrude(MeshKit.round_rect(0.633, 0.189, 0.034, 3), 0.014, 0.004)
		k.pop()
		k.mat(Color("354e50"), 0.54, 0.24)
		k.box(Vector3(0.586, 0.145, 0.008), 0.003, Vector3(-0.46, y + 0.02, -0.259))
		_stahl(k)
		_griff(k, Vector3(-0.46, y - 0.109, -0.246), 0.405, 0.039, 0.009)
		_rahmen(k)
		_scheibe(k, Vector3(-0.038, y + 0.037, -0.259), 0.044, 0.027)
		_orange(k)
		k.push(Vector3(-0.038, y + 0.037, -0.276), Vector3(0, 0, 32 + i * 40))
		k.box(Vector3(0.009, 0.048, 0.009), 0.002)
		k.pop()
		k.mat(Color("9a4c30"), 0.17, 0.47)
		_scheibe(k, Vector3(-0.038, y - 0.067, -0.253), 0.013, 0.011, 10)

	# Portionsautomat mit Ausgabeschacht und verbogener Ablage.
	k.mat(Color("376e70"), 0.38, 0.55)
	k.box(Vector3(0.759, 0.98, 0.45), 0.022, Vector3(0.46, 1.498, 0.016))
	_orange(k)
	k.box(Vector3(0.718, 0.148, 0.024), 0.009, Vector3(0.46, 1.882, -0.216))
	k.mat(Color("f0e2bd"), 0.02, 0.6)
	_schrift(k, "NUTRIPAK", 0.093, Vector3(0.46, 1.883, -0.23))
	_rahmen(k)
	k.box(Vector3(0.612, 0.396, 0.019), 0.008, Vector3(0.46, 1.343, -0.217))
	_dunkel(k)
	k.box(Vector3(0.543, 0.317, 0.012), 0.005, Vector3(0.46, 1.345, -0.229))
	_stahl(k)
	k.box(Vector3(0.48, 0.037, 0.039), 0.006, Vector3(0.46, 1.462, -0.247))
	k.push(Vector3(0.46, 1.169, -0.249), Vector3(5, 0, -2))
	k.box(Vector3(0.608, 0.026, 0.093), 0.006)
	k.pop()
	for i: int in 4:
		var x: float = 0.212 + i * 0.165
		_rahmen(k)
		k.box(Vector3(0.125, 0.091, 0.026), 0.007, Vector3(x, 1.673, -0.221))
		k.mat(Color("d49b4c") if i == 2 else Color("8ba69a"), 0.21, 0.48)
		k.box(Vector3(0.084, 0.039, 0.012), 0.004, Vector3(x, 1.673, -0.238))


static func _tisch(k: MeshKit) -> void:
	# Zwei am Deck verschraubte T-Fuesse mit dreieckigen Knotenblechen.
	for s: float in [-1.0, 1.0]:
		var x: float = s * 0.472
		_rahmen(k)
		k.box(Vector3(0.156, 0.046, 0.682), 0.014, Vector3(x, 0.023, 0))
		k.box(Vector3(0.097, 0.595, 0.126), 0.012, Vector3(x, 0.332, 0))
		k.box(Vector3(0.132, 0.06, 0.644), 0.009, Vector3(x, 0.637, 0))
		for z: float in [-0.267, 0.267]:
			_stahl(k)
			for dx: float in [-0.048, 0.048]:
				k.bolt(Vector3(x + dx, 0.046, z), Vector3.UP, 0.011)
		for d: float in [-1.0, 1.0]:
			k.mat(Color("607277"), 0.63, 0.49)
			k.push(Vector3(x, 0, 0), Vector3(0, 90, 0))
			k.extrude(PackedVector2Array([
				Vector2(d * 0.042, 0.043), Vector2(d * 0.274, 0.043),
				Vector2(d * 0.274, 0.078), Vector2(d * 0.083, 0.258),
				Vector2(d * 0.042, 0.258)
			]), 0.045, 0.005)
			k.pop()
		_orange(k)
		k.box(Vector3(0.103, 0.067, 0.132), 0.006, Vector3(x, 0.472, 0))

	_rahmen(k)
	k.box(Vector3(0.904, 0.079, 0.083), 0.009, Vector3(0, 0.36, 0))
	k.box(Vector3(1.38, 0.064, 0.778), 0.019, Vector3(0, 0.684, 0))
	_lack(k)
	k.push(Vector3(0, 0.72, 0), Vector3(-90, 0, 0))
	k.extrude(MeshKit.round_rect(1.4, 0.8, 0.064, 4), 0.043, 0.009)
	k.pop()

	# Magnetleisten mit isolierten Segmenten und Polmarkierungen.
	for s: float in [-1.0, 1.0]:
		var z: float = s * 0.254
		_rahmen(k)
		k.box(Vector3(1.21, 0.012, 0.075), 0.004, Vector3(0, 0.744, z))
		for i: int in 8:
			var x: float = -0.518 + i * 0.148
			k.mat(Color("566364") if i != 5 else Color("252f32"), 0.79, 0.38)
			k.box(Vector3(0.133, 0.005, 0.049), 0.002, Vector3(x, 0.749, z))
		_orange(k)
		for x: float in [-0.585, 0.585]:
			k.box(Vector3(0.014, 0.005, 0.059), 0.001, Vector3(x, 0.749, z))

	# Haltebuegel unter den beiden langen Kanten.
	for s: float in [-1.0, 1.0]:
		for x: float in [-0.335, 0.335]:
			_stahl(k)
			k.push(Vector3(x, 0.664, s * 0.324), Vector3(-90, 0, 0))
			_griff(k, Vector3.ZERO, 0.294, 0.115, 0.012)
			k.pop()
			_orange(k)
			_rohr(k, Vector3(x - 0.089, 0.549, s * 0.324), Vector3(x + 0.089, 0.549, s * 0.324), 0.016, 10)

	_schild(k, Vector3(-0.413, 0.682, -0.39), 0.296, 0.044, "AF / MESS-2")
	# Aus der Klemme gerissene Erdungsschlaufe.
	k.mat(Color("525c50"), 0.09, 0.82)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.514, 0.604, -0.116),
		Vector3(0.571, 0.521, -0.152),
		Vector3(0.591, 0.463, -0.086),
		Vector3(0.564, 0.49, -0.028)
	]), 3), 0.006, 7)


static func _stuhl(k: MeshKit) -> void:
	# Seitlich gekantete Sitzschale auf zwei Rohrkufen.
	for s: float in [-1.0, 1.0]:
		var x: float = s * 0.196
		_stahl(k)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(x, 0.399, -0.156),
			Vector3(x, 0.33, -0.185),
			Vector3(x, 0.072, -0.218),
			Vector3(x, 0.027, -0.18),
			Vector3(x, 0.027, 0.171),
			Vector3(x, 0.065, 0.201),
			Vector3(x, 0.375, 0.166),
			Vector3(x, 0.489, 0.175),
			Vector3(x, 0.814, 0.221)
		]), 3), 0.016, 10)
		_rahmen(k)
		for z: float in [-0.151, 0.145]:
			k.box(Vector3(0.068, 0.041, 0.106), 0.01, Vector3(x, 0.0205, z))
			_stahl(k)
			k.bolt(Vector3(x, 0.041, z), Vector3.UP, 0.009)
			_rahmen(k)
		k.box(Vector3(0.042, 0.076, 0.359), 0.009, Vector3(x, 0.388, -0.013))
		_orange(k)
		k.push_dir(Vector3(x + s * 0.022, 0.398, 0.118), Vector3(s, 0, 0))
		k.cyl(0.026, 0.018, 12, 0.003)
		k.pop()

	_rahmen(k)
	_rohr(k, Vector3(-0.196, 0.325, -0.172), Vector3(0.196, 0.325, -0.172), 0.013)
	_rohr(k, Vector3(-0.196, 0.178, 0.19), Vector3(0.196, 0.178, 0.19), 0.012)
	k.push(Vector3(0, 0.414, -0.025), Vector3(-90, 0, 0))
	k.extrude(MeshKit.round_rect(0.5, 0.45, 0.07, 4), 0.046, 0.008)
	k.pop()

	k.mat(Color("43676a"), 0.03, 0.91)
	k.box(Vector3(0.46, 0.071, 0.414), 0.033, Vector3(0, 0.458, -0.025))
	k.mat(Color("547b7a"), 0.0, 0.94)
	for i: int in 4:
		k.push(Vector3(-0.159 + i * 0.106, 0.485, -0.025))
		k.ellipsoid(Vector3(0.061, 0.021, 0.192), 12, 6)
		k.pop()

	# Geneigte Rueckenlehne mit offenem Tragegriff.
	k.push(Vector3(0, 0.709, 0.184), Vector3(8, 0, 0))
	_rahmen(k)
	k.push(Vector3(0, 0.127, 0))
	k.frame(MeshKit.round_rect(0.466, 0.126, 0.037, 4), MeshKit.round_rect(0.237, 0.052, 0.022, 4), 0.043)
	k.pop()
	k.box(Vector3(0.464, 0.247, 0.048), 0.021, Vector3(0, -0.039, 0))
	k.mat(Color("456c70"), 0.02, 0.93)
	k.box(Vector3(0.428, 0.227, 0.059), 0.027, Vector3(0, -0.043, -0.033))
	k.mat(Color("668986"), 0.0, 0.92)
	for x: float in [-0.127, 0, 0.127]:
		k.box(Vector3(0.113, 0.189, 0.024), 0.011, Vector3(x, -0.043, -0.061))
	_orange(k)
	k.box(Vector3(0.105, 0.026, 0.009), 0.003, Vector3(0, 0.172, -0.023))
	k.pop()

	# Lose Gurtzunge und abgerissener Beckengurt.
	k.mat(Color("292f2e"), 0.02, 0.95)
	k.tube(PackedVector3Array([
		Vector3(-0.218, 0.427, 0.116),
		Vector3(-0.224, 0.487, 0.085),
		Vector3(-0.176, 0.514, 0.039),
		Vector3(-0.106, 0.509, -0.006)
	]), 0.012, 6)
	_stahl(k)
	k.push(Vector3(-0.092, 0.511, -0.018), Vector3(-89, -29, 0))
	k.frame(MeshKit.round_rect(0.056, 0.071, 0.009, 2), MeshKit.round_rect(0.029, 0.038, 0.005, 2), 0.008)
	k.pop()
	_orange(k)
	k.push(Vector3(0.207, 0.485, 0.082), Vector3(0, 0, -17))
	k.box(Vector3(0.043, 0.077, 0.048), 0.009)
	k.pop()


static func _konsole(k: MeshKit) -> void:
	# Zurueckgesetzter Sockel und seitliche Traeger.
	_rahmen(k)
	k.box(Vector3(1.12, 0.076, 0.608), 0.014, Vector3(0, 0.038, 0.028))
	k.box(Vector3(1.019, 0.588, 0.43), 0.019, Vector3(0, 0.351, 0.09))
	_dunkel(k)
	k.box(Vector3(0.898, 0.455, 0.022), 0.009, Vector3(0, 0.349, -0.129))
	k.mat(Color("52676b"), 0.49, 0.58)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.43, 0.43, 0.024), 0.008, Vector3(s * 0.224, 0.349, -0.144))
		_stahl(k)
		for y: float in [0.17, 0.529]:
			k.bolt(Vector3(s * 0.398, y, -0.156), Vector3.FORWARD, 0.009)
		_rahmen(k)
		k.push(Vector3(s * 0.559, 0, 0), Vector3(0, 90, 0))
		k.extrude(PackedVector2Array([
			Vector2(-0.323, 0.073), Vector2(0.171, 0.073),
			Vector2(0.177, 0.479), Vector2(0.341, 0.645),
			Vector2(0.341, 0.774), Vector2(-0.31, 1.045),
			Vector2(-0.339, 1.025)
		]), 0.082, 0.009)
		k.pop()
		_orange(k)
		k.box(Vector3(0.065, 0.085, 0.026), 0.005, Vector3(s * 0.559, 0.689, -0.337))
		k.mat(Color("52676b"), 0.49, 0.58)

	for i: int in 4:
		_schlitz(k, Vector3(-0.226, 0.213 + i * 0.038, -0.158), 0.277)
	_schild(k, Vector3(0.213, 0.398, -0.159), 0.327, 0.066, "AF / CARGO")

	# Keilfoermiger Pultkoerper.
	_rahmen(k)
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.324, 0.584), Vector2(0.334, 0.584),
		Vector2(0.334, 0.747), Vector2(-0.324, 1.019)
	]), 1.067, 0.009)
	k.pop()

	# Bedienelemente in der lokalen Ebene des geneigten Pultes.
	k.push(Vector3(0, 0.887, -0.001), Vector3(-22.5, 0, 0))
	k.mat(Color("74898b"), 0.48, 0.48)
	k.box(Vector3(1.083, 0.045, 0.699), 0.011)
	_dunkel(k)
	k.box(Vector3(1.023, 0.014, 0.608), 0.006, Vector3(0, 0.025, 0.013))

	# Zwei getrennte Anzeigen, die rechte nur noch teilweise aktiv.
	for i: int in 2:
		var x: float = -0.252 + i * 0.504
		_rahmen(k)
		k.box(Vector3(0.477, 0.029, 0.314), 0.011, Vector3(x, 0.04, 0.128))
		k.mat(Color("10282d") if i == 0 else Color("192b2d"), 0.43, 0.21)
		k.box(Vector3(0.435, 0.012, 0.265), 0.005, Vector3(x, 0.055, 0.128))
		k.mat(Color("63d6bc") if i == 0 else Color("c48c40"), 0.02, 0.34, 0.74 if i == 0 else 0.31)
		for j: int in 5:
			var breite: float = 0.059 + 0.019 * float((j * 3 + i) % 5)
			k.box(Vector3(breite, 0.002, 0.007), 0.0, Vector3(x - 0.184 + breite * 0.5, 0.062, 0.208 - j * 0.036))
		for j: int in 7:
			var hoehe: float = 0.032 + 0.016 * float((j * 5 + i * 2) % 7)
			if i == 1 and j > 3:
				continue
			k.box(Vector3(0.016, 0.002, hoehe), 0.0, Vector3(x + 0.025 + j * 0.024, 0.062, 0.041 + hoehe * 0.5))
		k.box(Vector3(0.388, 0.002, 0.004), 0.0, Vector3(x, 0.062, 0.239))

	# Bruch im rechten Deckglas.
	k.mat(Color("081416"), 0.15, 0.52)
	k.tube(PackedVector3Array([
		Vector3(0.458, 0.064, 0.243), Vector3(0.385, 0.064, 0.169),
		Vector3(0.398, 0.064, 0.142), Vector3(0.337, 0.064, 0.103),
		Vector3(0.314, 0.064, 0.027)
	]), 0.0022, 5)
	_rohr(k, Vector3(0.385, 0.064, 0.169), Vector3(0.302, 0.064, 0.184), 0.0016, 5)

	# Kippschalter mit Sockeln und farbigen Schutzkappen.
	for i: int in 6:
		var x: float = -0.438 + i * 0.101
		_stahl(k)
		k.push(Vector3(x, 0.041, -0.14)).cyl(0.024, 0.018, 10, 0.002).pop()
		var hebel: Vector3 = Vector3(0, 0.049, -0.022 if i % 3 == 0 else 0.022)
		_rohr(k, Vector3(x, 0.046, -0.14), Vector3(x, 0.046, -0.14) + hebel, 0.006, 7)
		k.mat(Color("ce6734") if i == 1 else Color("c4c6b8"), 0.14, 0.51)
		k.push_dir(Vector3(x, 0.046, -0.14) + hebel, hebel)
		k.cyl(0.011, 0.027, 8, 0.002)
		k.pop()
		k.mat(Color("65c6a7") if i < 3 else Color("533e30"), 0.05, 0.4, 0.49 if i < 3 else 0.0)
		k.box(Vector3(0.032, 0.009, 0.013), 0.003, Vector3(x, 0.036, -0.222))

	# Zwei Drehgeber mit Zeigermarke.
	for i: int in 2:
		var x: float = 0.228 + i * 0.169
		_stahl(k)
		k.push(Vector3(x, 0.041, -0.153)).cyl(0.061, 0.018, 16, 0.003).pop()
		_rahmen(k)
		k.push(Vector3(x, 0.069, -0.153)).cyl(0.046, 0.048, 16, 0.005).pop()
		_orange(k)
		k.push(Vector3(x, 0.094, -0.153), Vector3(0, 38 + i * 91, 0))
		k.box(Vector3(0.007, 0.004, 0.033), 0.001, Vector3(0, 0, -0.021))
		k.pop()
	k.pop()

	_rahmen(k)
	k.box(Vector3(1.175, 0.069, 0.069), 0.012, Vector3(0, 1.0655, 0.3155))
	_orange(k)
	k.box(Vector3(0.225, 0.024, 0.009), 0.003, Vector3(-0.382, 1.069, 0.278))


static func _regal(k: MeshKit) -> void:
	# Offenes Lastregal mit vier Eckpfosten.
	for s: float in [-1.0, 1.0]:
		for d: float in [-1.0, 1.0]:
			var x: float = s * 0.766
			var z: float = d * 0.21
			_rahmen(k)
			k.box(Vector3(0.068, 2.0, 0.063), 0.008, Vector3(x, 1, z))
			_stahl(k)
			k.box(Vector3(0.08, 0.049, 0.078), 0.007, Vector3(s * 0.76, 0.027, z))
			_orange(k)
			k.box(Vector3(0.073, 0.094, 0.069), 0.005, Vector3(s * 0.763, 1.847, z))

	for i: int in 5:
		var y: float = 0.066 + i * 0.474
		k.mat(Color("6f8585"), 0.51, 0.56)
		k.box(Vector3(1.511, 0.041, 0.419), 0.007, Vector3(0, y, 0))
		_rahmen(k)
		for d: float in [-1.0, 1.0]:
			k.box(Vector3(1.524, 0.063, 0.038), 0.005, Vector3(0, y - 0.006, d * 0.207))
		_stahl(k)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.047, 0.06, 0.424), 0.004, Vector3(s * 0.732, y - 0.007, 0))
			_scheibe(k, Vector3(s * 0.763, y, -0.244), 0.011, 0.009, 8)
		if i < 4:
			_orange(k)
			k.box(Vector3(0.139, 0.038, 0.009), 0.003, Vector3(-0.613, y - 0.005, -0.229))
			_dunkel(k)
			_schrift(k, "R-" + str(i + 1), 0.023, Vector3(-0.613, y - 0.005, -0.235))

	# Gekreuzte Flachstreben am Ruecken.
	_stahl(k)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 1.012, 0.222 + s * 0.007), Vector3(0, 0, s * 38.6))
		k.box(Vector3(0.039, 2.373, 0.011), 0.003)
		k.pop()
	_rahmen(k)
	k.push_dir(Vector3(0, 1.012, 0.239), Vector3.BACK)
	k.cyl(0.036, 0.019, 12, 0.003)
	k.pop()

	# Drei bespannte Felder und ein aufgerissenes unteres Fach.
	for i: int in 4:
		var y: float = 0.298 + i * 0.474
		k.mat(Color("b5a579") if i % 2 == 0 else Color("9b9878"), 0.01, 0.92)
		_netz(k, Vector3(0, y, -0.214), 1.45, 0.393, 10, 3, 0.0037, 3 if i == 0 else 30)
		k.mat(Color("354849"), 0.08, 0.83)
		for dy: float in [-0.1965, 0.1965]:
			_rohr(k, Vector3(-0.741, y + dy, -0.214), Vector3(0.741, y + dy, -0.214), 0.008, 7)
		for s: float in [-1.0, 1.0]:
			_orange(k)
			k.box(Vector3(0.043, 0.068, 0.022), 0.005, Vector3(s * 0.724, y + 0.169, -0.226))

	# Ausgehaengter Spannverschluss.
	k.mat(Color("a3956b"), 0.0, 0.91)
	k.tube(PackedVector3Array([
		Vector3(-0.727, 0.501, -0.214), Vector3(-0.656, 0.417, -0.224),
		Vector3(-0.599, 0.389, -0.232), Vector3(-0.548, 0.326, -0.231)
	]), 0.007, 6)
	_stahl(k)
	k.push(Vector3(-0.541, 0.305, -0.232), Vector3(0, 0, 27))
	k.frame(MeshKit.round_rect(0.066, 0.083, 0.012, 2), MeshKit.round_rect(0.04, 0.054, 0.007, 2), 0.014)
	k.pop()


static func _werkbank(k: MeshKit) -> void:
	# Werkbank mit Schubladenblock und offener Fussseite.
	_rahmen(k)
	for x: float in [-0.811, 0.811]:
		for z: float in [-0.27, 0.27]:
			k.box(Vector3(0.076, 0.699, 0.076), 0.008, Vector3(x, 0.355, z))
			k.box(Vector3(0.115, 0.036, 0.119), 0.006, Vector3(x, 0.018, z))
		k.box(Vector3(0.092, 0.079, 0.596), 0.008, Vector3(x, 0.652, 0))
	k.box(Vector3(1.62, 0.072, 0.062), 0.008, Vector3(0, 0.156, 0.269))
	k.box(Vector3(1.73, 0.061, 0.633), 0.009, Vector3(0, 0.674, 0))
	k.mat(Color("7f8a84"), 0.72, 0.45)
	k.box(Vector3(1.8, 0.065, 0.7), 0.012, Vector3(0, 0.7245, 0))
	_orange(k)
	k.box(Vector3(1.729, 0.034, 0.012), 0.004, Vector3(0, 0.716, -0.344))

	_rahmen(k)
	k.box(Vector3(0.647, 0.531, 0.582), 0.014, Vector3(-0.46, 0.387, -0.008))
	for i: int in 3:
		var y: float = 0.222 + i * 0.164
		var z: float = -0.306 if i != 1 else -0.32
		k.mat(Color("467173"), 0.4, 0.58)
		k.box(Vector3(0.605, 0.149, 0.026), 0.007, Vector3(-0.46, y, z))
		_rahmen(k)
		k.box(Vector3(0.35, 0.041, 0.012), 0.003, Vector3(-0.46, y + 0.021, z - 0.015))
		_stahl(k)
		k.box(Vector3(0.316, 0.017, 0.021), 0.004, Vector3(-0.46, y + 0.031, z - 0.021))
		_orange(k)
		k.box(Vector3(0.071, 0.032, 0.008), 0.002, Vector3(-0.698, y - 0.029, z - 0.016))
		_dunkel(k)
		_schrift(k, "0" + str(i + 1), 0.021, Vector3(-0.698, y - 0.029, z - 0.021))

	# Lochwand mit versenkten, achteckigen Bohrungsdarstellungen.
	_rahmen(k)
	k.box(Vector3(1.748, 0.25, 0.041), 0.007, Vector3(0, 0.875, 0.322))
	k.mat(Color("718182"), 0.58, 0.52)
	k.box(Vector3(1.663, 0.203, 0.012), 0.005, Vector3(0, 0.873, 0.298))
	_dunkel(k)
	for j: int in 3:
		for i: int in 25:
			var x: float = -0.768 + i * 0.064
			var y: float = 0.811 + j * 0.063
			var c: Vector3 = Vector3(x, y, 0.2905)
			var start: int = k.vert(c, Vector3.FORWARD)
			for a: int in 8:
				var t: float = TAU * float(a) / 8.0
				k.vert(c + Vector3(cos(t) * 0.009, sin(t) * 0.009, 0), Vector3.FORWARD)
			for a: int in 8:
				k.tri(start, start + 1 + a, start + 1 + (a + 1) % 8)
	_stahl(k)
	for x: float in [-0.64, -0.384, 0.256, 0.64]:
		k.tube(PackedVector3Array([
			Vector3(x, 0.937, 0.302), Vector3(x, 0.937, 0.249),
			Vector3(x, 0.924, 0.232), Vector3(x, 0.888, 0.232),
			Vector3(x, 0.882, 0.208), Vector3(x, 0.899, 0.197)
		]), 0.006, 7)

	# Drehbarer Schraubstock mit offenem Maul.
	k.push(Vector3(0.488, 0.757, -0.128), Vector3(0, -9, 0))
	_rahmen(k)
	k.push(Vector3(0, 0.016, 0)).cyl(0.149, 0.032, 20, 0.005).pop()
	k.mat(Color("a74d2b"), 0.44, 0.56)
	k.push(Vector3(0, 0.046, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, -0.018), Vector2(0.124, -0.018),
		Vector2(0.13, -0.01), Vector2(0.13, 0.006),
		Vector2(0.097, 0.033), Vector2(0, 0.033)
	]), 16)
	k.pop()
	_stahl(k)
	for a: int in 3:
		var t: float = TAU * float(a) / 3.0
		k.bolt(Vector3(cos(t) * 0.132, 0.032, sin(t) * 0.132), Vector3.UP, 0.009)

	k.mat(Color("b8562d"), 0.39, 0.57)
	k.box(Vector3(0.25, 0.091, 0.137), 0.018, Vector3(-0.017, 0.111, 0))
	k.box(Vector3(0.087, 0.124, 0.155), 0.012, Vector3(-0.091, 0.153, 0))
	k.box(Vector3(0.081, 0.111, 0.155), 0.011, Vector3(0.088, 0.158, 0))
	_stahl(k)
	k.box(Vector3(0.287, 0.042, 0.063), 0.005, Vector3(0.036, 0.116, 0))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.038, 0.049, 0.184), 0.004, Vector3(s * 0.056, 0.216, 0))
		_dunkel(k)
		k.box(Vector3(0.006, 0.035, 0.164), 0.001, Vector3(s * 0.035, 0.217, 0))
		_stahl(k)

	k.push_dir(Vector3(0.177, 0.116, 0), Vector3.RIGHT)
	k.cyl(0.035, 0.077, 14, 0.004)
	k.pop()
	_rahmen(k)
	k.push_dir(Vector3(0.219, 0.116, 0), Vector3.RIGHT)
	k.cyl(0.039, 0.024, 12, 0.004)
	k.pop()
	_stahl(k)
	var achse: Vector3 = Vector3(0, 0.82, 0.572).normalized()
	var nabe: Vector3 = Vector3(0.219, 0.116, 0)
	_rohr(k, nabe - achse * 0.112, nabe + achse * 0.127, 0.008, 10)
	for d: float in [-0.112, 0.127]:
		k.push(nabe + achse * d).sphere(0.014, 10, 6).pop()
	k.pop()

	# Abgeknickte, offen endende Versorgungsleitung.
	k.mat(Color("2e4140"), 0.12, 0.82)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(0.794, 0.636, 0.216),
		Vector3(0.709, 0.544, 0.202),
		Vector3(0.679, 0.356, 0.164),
		Vector3(0.584, 0.306, 0.096),
		Vector3(0.523, 0.347, 0.072)
	]), 3), 0.012, 8)
	_orange(k)
	k.push_dir(Vector3(0.52, 0.35, 0.071), Vector3(-0.061, 0.041, -0.024))
	k.cyl(0.019, 0.035, 10, 0.003)
	k.pop()

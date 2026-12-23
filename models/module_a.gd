extends RefCounted

## Bergbare Schiffsmodule. Alle Masse in Metern.
## HBS: orange lackierter Maschinenbau, dunkler Stahl und Kupfer.
## Asterion: helle Keramikpanzerung, Petrol und tuerkises Licht.

static func ids() -> PackedStringArray:
	return ["schubduese", "tank", "batteriekern", "reaktor"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"schubduese": _schubduese(k)
		"tank": _tank(k)
		"batteriekern": _batteriekern(k)
		"reaktor": _reaktor(k)
	return k.recenter()


# --------------------------------------------------------------------------
# Gemeinsame Bauteile
# --------------------------------------------------------------------------

## Geschlossener, beidseitig gefaster Ring um die lokale Y-Achse.
static func _ring(k: MeshKit, y: float, ri: float, ra: float, h: float, b: float, sides: int = 32) -> void:
	var lo: float = y - h * 0.5
	var hi: float = y + h * 0.5
	var f: float = minf(b, minf(h * 0.4, (ra - ri) * 0.4))
	k.lathe(PackedVector2Array([
		Vector2(ri + f, lo),
		Vector2(ra - f, lo),
		Vector2(ra, lo + f),
		Vector2(ra, hi - f),
		Vector2(ra - f, hi),
		Vector2(ri + f, hi),
		Vector2(ri, hi - f),
		Vector2(ri, lo + f),
		Vector2(ri + f, lo)
	]), sides, 24.0)


## Einfaches schmales Band fuer Dichtungen und umlaufende Markierungen.
static func _band(k: MeshKit, y: float, ri: float, ra: float, h: float, sides: int = 32) -> void:
	var lo: float = y - h * 0.5
	var hi: float = y + h * 0.5
	k.lathe(PackedVector2Array([
		Vector2(ri, lo),
		Vector2(ra, lo),
		Vector2(ra, hi),
		Vector2(ri, hi),
		Vector2(ri, lo)
	]), sides, 15.0)


static func _bolzenkreis(k: MeshKit, y: float, r: float, count: int, radius: float, sign_y: float, offset: float = 0.0) -> void:
	for i: int in count:
		var a: float = TAU * float(i) / float(count) + deg_to_rad(offset)
		k.bolt(Vector3(cos(a) * r, y, sin(a) * r), Vector3(0, sign_y, 0), radius)


## Zylinder zwischen zwei Punkten, etwa fuer Rohrverschraubungen.
static func _huelse(k: MeshKit, a: Vector3, b: Vector3, r: float, sides: int = 12, bevel: float = 0.002) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), sides, bevel)
	k.pop()


## Herstellerplakette mit zwei versenkten Befestigungen, lesbar von +Z.
static func _schild(k: MeshKit, pos: Vector3, w: float, h: float, text: String, text_h: float, grund: Color, schrift: Color) -> void:
	k.push(pos)
	k.mat(grund, 0.35, 0.48)
	k.box(Vector3(w, h, 0.012), 0.003)
	k.mat(schrift, 0.08, 0.62)
	k.push(Vector3(0, 0, 0.011)).label(text, text_h).pop()
	k.mat(Color("a2a6a3"), 0.8, 0.35)
	for s: float in [-1.0, 1.0]:
		k.push_dir(Vector3(s * (w * 0.5 - 0.012), 0, 0.007), Vector3.BACK)
		k.cyl(0.0045, 0.004, 8, 0.0007)
		k.pop()
	k.pop()


## Asterion-Steckbuchse. Die lokale +Z-Achse weist aus dem Gehaeuse.
static func _buchse(k: MeshKit, pos: Vector3, mark: Color, pins: int) -> void:
	k.push(pos, Vector3(90, 0, 0))
	k.mat(Color("151f26"), 0.25, 0.66)
	k.push(Vector3(0, 0.004, 0)).cyl(0.051, 0.014, 20, 0.003).pop()
	k.mat(Color("83918e"), 0.82, 0.32)
	_ring(k, 0.016, 0.035, 0.046, 0.024, 0.0025, 20)
	k.mat(mark, 0.3, 0.4)
	_band(k, 0.022, 0.045, 0.048, 0.006, 20)
	k.mat(Color("0b1218"), 0.08, 0.76)
	k.push(Vector3(0, 0.012, 0)).cyl(0.0345, 0.008, 20, 0.001).pop()
	k.mat(Color("c8a05b"), 0.85, 0.29)
	for i: int in pins:
		var a: float = TAU * float(i) / float(pins) + PI * 0.5
		k.push(Vector3(cos(a) * 0.018, 0.020, sin(a) * 0.018))
		k.cyl(0.0048, 0.014, 8, 0.0008)
		k.pop()
	k.mat(Color("454e50"), 0.7, 0.39)
	k.box(Vector3(0.011, 0.012, 0.009), 0.001, Vector3(0, 0.021, -0.033))
	k.pop()


# --------------------------------------------------------------------------
# HBS SD-10
# Die lokale Y-Achse der Drehteile liegt entlang der Schubachse +Z.
# --------------------------------------------------------------------------

static func _schubduese(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	# Anschlussplatte mit abgestuftem Einlass und Befestigungsflansch.
	k.mat(Color("535d61"), 0.79, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.626),
		Vector2(0.135, -0.626),
		Vector2(0.155, -0.650),
		Vector2(0.291, -0.650),
		Vector2(0.305, -0.636),
		Vector2(0.305, -0.583),
		Vector2(0.292, -0.570),
		Vector2(0.235, -0.570),
		Vector2(0.219, -0.540),
		Vector2(0.219, -0.491),
		Vector2(0, -0.491)
	]), 32, 27.0)
	k.mat(Color("1d262b"), 0.48, 0.61)
	k.push(Vector3(0, -0.628, 0)).cyl(0.128, 0.012, 24, 0.003).pop()
	k.mat(Color("a0a6a2"), 0.85, 0.32)
	_ring(k, -0.632, 0.091, 0.116, 0.016, 0.003, 24)
	k.mat(Color("1b2225"), 0.35, 0.72)
	_band(k, -0.598, 0.302, 0.311, 0.013)
	k.mat(Color("a3a9a7"), 0.83, 0.3)
	_bolzenkreis(k, -0.570, 0.270, 10, 0.012, 1.0, 18.0)

	# Brennkammer mit verjuengtem Hals.
	k.mat(Color("374349"), 0.76, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.552),
		Vector2(0.208, -0.552),
		Vector2(0.238, -0.510),
		Vector2(0.247, -0.468),
		Vector2(0.247, -0.282),
		Vector2(0.237, -0.244),
		Vector2(0.194, -0.170),
		Vector2(0.162, -0.116),
		Vector2(0.149, -0.059),
		Vector2(0.148, 0.008),
		Vector2(0, 0.008)
	]), 32, 42.0)
	k.mat(Color("c46b32"), 0.43, 0.48)
	_ring(k, -0.481, 0.232, 0.265, 0.051, 0.006)
	_ring(k, -0.251, 0.226, 0.258, 0.046, 0.005)
	k.mat(Color("89908d"), 0.82, 0.37)
	_band(k, -0.439, 0.243, 0.253, 0.013)
	_band(k, -0.294, 0.243, 0.253, 0.013)

	# Hohler, mehrstufiger Kardanring mit vier gegenueberliegenden Zapfen.
	k.mat(Color("667177"), 0.77, 0.4)
	_ring(k, -0.348, 0.344, 0.407, 0.103, 0.011, 36)
	k.mat(Color("222c32"), 0.55, 0.55)
	_band(k, -0.348, 0.403, 0.414, 0.035, 36)
	k.mat(Color("d27736"), 0.44, 0.46)
	_band(k, -0.376, 0.404, 0.413, 0.012, 36)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		k.mat(Color("465158"), 0.8, 0.4)
		_huelse(k, Vector3(0.233, -0.348, 0), Vector3(0.425, -0.348, 0), 0.061, 16, 0.006)
		k.mat(Color("a6aaa2"), 0.84, 0.31)
		_huelse(k, Vector3(0.414, -0.348, 0), Vector3(0.443, -0.348, 0), 0.072, 16, 0.005)
		k.mat(Color("273136"), 0.72, 0.49)
		_huelse(k, Vector3(0.439, -0.348, 0), Vector3(0.450, -0.348, 0), 0.039, 8, 0.002)
		k.mat(Color("bf6933"), 0.42, 0.51)
		k.box(Vector3(0.068, 0.117, 0.081), 0.008, Vector3(0.361, -0.431, 0))
		k.pop()

	# Duesenglocke mit eigenstaendiger Innenwand und verrundetem Austritt.
	k.mat(Color("636b6d"), 0.82, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(0.139, -0.046),
		Vector2(0.157, -0.046),
		Vector2(0.162, 0.008),
		Vector2(0.174, 0.067),
		Vector2(0.197, 0.126),
		Vector2(0.236, 0.202),
		Vector2(0.282, 0.287),
		Vector2(0.327, 0.381),
		Vector2(0.363, 0.477),
		Vector2(0.390, 0.567),
		Vector2(0.404, 0.625),
		Vector2(0.405, 0.640),
		Vector2(0.395, 0.650),
		Vector2(0.382, 0.650),
		Vector2(0.377, 0.638)
	]), 40, 42.0)
	k.mat(Color("292d30"), 0.55, 0.68)
	k.lathe(PackedVector2Array([
		Vector2(0.377, 0.638),
		Vector2(0.366, 0.580),
		Vector2(0.339, 0.485),
		Vector2(0.305, 0.392),
		Vector2(0.260, 0.296),
		Vector2(0.215, 0.211),
		Vector2(0.175, 0.136),
		Vector2(0.149, 0.072),
		Vector2(0.137, 0.009),
		Vector2(0.139, -0.046)
	]), 40, 46.0)
	k.mat(Color("10171b"), 0.28, 0.8)
	k.push(Vector3(0, 0.012, 0)).cyl(0.136, 0.012, 32, 0.002).pop()
	k.mat(Color("80513b"), 0.77, 0.45)
	k.push(Vector3(0, 0.040, 0)).torus(0.143, 0.009, 32, 6).pop()
	k.mat(Color("a6a69c"), 0.83, 0.35)
	_ring(k, 0.606, 0.390, 0.416, 0.031, 0.005, 40)
	k.mat(Color("3e474b"), 0.72, 0.49)
	_band(k, 0.403, 0.329, 0.349, 0.030, 40)

	# Acht einzeln gebogene Ruecklaufrohre zwischen Sammler und Glocke.
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 22.5 + i * 45.0, 0))
		var pipe: PackedVector3Array = PackedVector3Array([
			Vector3(0.234, -0.480, 0),
			Vector3(0.287, -0.472, 0),
			Vector3(0.302, -0.434, 0),
			Vector3(0.303, -0.304, 0),
			Vector3(0.294, -0.245, 0),
			Vector3(0.246, -0.169, 0),
			Vector3(0.207, -0.080, 0),
			Vector3(0.203, 0.020, 0),
			Vector3(0.227, 0.120, 0),
			Vector3(0.275, 0.219, 0),
			Vector3(0.319, 0.310, 0),
			Vector3(0.345, 0.390, 0)
		])
		k.mat(Color("a66745"), 0.82, 0.38)
		k.tube(MeshKit.smooth_points(pipe, 2), 0.013, 8)
		k.mat(Color("a0a49c"), 0.83, 0.32)
		_huelse(k, Vector3(0.303, -0.425, 0), Vector3(0.303, -0.395, 0), 0.021, 10)
		_huelse(k, Vector3(0.202, -0.014, 0), Vector3(0.204, 0.015, 0), 0.020, 10)
		k.pop()

	# Thermische Manschette und schmale Herstellerplatte.
	k.mat(Color("a16a47"), 0.77, 0.4)
	_ring(k, -0.055, 0.144, 0.183, 0.050, 0.006, 28)
	k.mat(Color("414b50"), 0.74, 0.46)
	k.box(Vector3(0.249, 0.095, 0.041), 0.008, Vector3(0, -0.148, 0.205))
	_schild(k, Vector3(0, -0.148, 0.229), 0.238, 0.081, "HBS SD-10", 0.025, Color("d57a38"), Color("212a2e"))
	k.pop()


# --------------------------------------------------------------------------
# Liegender Drucktank mit geschweissten Boeden und Handabsperrventil.
# --------------------------------------------------------------------------

static func _tank(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	# Gewoelbte Tankboeden und zylindrischer Mantel.
	k.mat(Color("a5aca4"), 0.4, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.811),
		Vector2(0.120, -0.811),
		Vector2(0.205, -0.794),
		Vector2(0.286, -0.765),
		Vector2(0.357, -0.719),
		Vector2(0.408, -0.664),
		Vector2(0.440, -0.604),
		Vector2(0.455, -0.542),
		Vector2(0.458, -0.490),
		Vector2(0.458, 0.634),
		Vector2(0.452, 0.700),
		Vector2(0.432, 0.766),
		Vector2(0.397, 0.827),
		Vector2(0.345, 0.883),
		Vector2(0.279, 0.927),
		Vector2(0.202, 0.960),
		Vector2(0.119, 0.979),
		Vector2(0, 0.987)
	]), 40, 45.0)

	# Schweissnaehte an den Uebergaengen.
	k.mat(Color("697678"), 0.74, 0.46)
	for y: float in [-0.495, 0.630]:
		k.push(Vector3(0, y, 0)).torus(0.455, 0.009, 40, 6).pop()

	# Gummierte Spannbaender mit durchlaufender Metallauflage.
	for y: float in [-0.366, 0.508]:
		k.mat(Color("263236"), 0.18, 0.73)
		_band(k, y, 0.450, 0.471, 0.125, 40)
		k.mat(Color("56656a"), 0.79, 0.38)
		_ring(k, y, 0.465, 0.486, 0.094, 0.005, 40)
		k.mat(Color("9fa6a1"), 0.82, 0.34)
		for s: float in [-1.0, 1.0]:
			_band(k, y + s * 0.032, 0.481, 0.492, 0.012, 40)

		# Gegenueberliegende Spannschloesser mit Querbolzen.
		for a: float in [0.0, 180.0]:
			k.push(Vector3.ZERO, Vector3(0, a, 0))
			k.mat(Color("37464c"), 0.75, 0.44)
			k.box(Vector3(0.158, 0.145, 0.039), 0.009, Vector3(0, y, 0.474))
			k.mat(Color("808c8d"), 0.82, 0.36)
			for x: float in [-0.054, 0.054]:
				k.box(Vector3(0.027, 0.116, 0.030), 0.005, Vector3(x, y, 0.485))
			k.mat(Color("b2b5ae"), 0.84, 0.3)
			_huelse(k, Vector3(-0.078, y, 0.482), Vector3(0.078, y, 0.482), 0.014, 10)
			k.mat(Color("d59032"), 0.47, 0.5)
			k.box(Vector3(0.066, 0.035, 0.014), 0.003, Vector3(0, y, 0.491))
			k.pop()

	# Umlaufende Gefahrkennzeichnung mit schraegen schwarzen Segmenten.
	k.mat(Color("df9a32"), 0.29, 0.52)
	_band(k, -0.144, 0.454, 0.465, 0.145, 40)
	k.mat(Color("293236"), 0.25, 0.65)
	for i: int in 20:
		var a0: float = TAU * float(i) / 20.0
		var ids_strip: PackedInt32Array = PackedInt32Array()
		for j: int in 4:
			var u: float = float(j) / 3.0
			var a: float = a0 + u * 0.145
			var n0: Vector3 = Vector3(cos(a), 0, sin(a))
			var n1: Vector3 = Vector3(cos(a + 0.119), 0, sin(a + 0.119))
			ids_strip.push_back(k.vert(n0 * 0.471 + Vector3(0, -0.213, 0), n0))
			ids_strip.push_back(k.vert(n1 * 0.471 + Vector3(0, -0.075, 0), n1))
		for j: int in 3:
			var q: int = j * 2
			k.quad(ids_strip[q], ids_strip[q + 2], ids_strip[q + 3], ids_strip[q + 1])
	k.mat(Color("cb8028"), 0.39, 0.53)
	_band(k, 0.365, 0.454, 0.465, 0.031, 40)

	# Ventilblock auf dem vorderen Boden.
	k.mat(Color("526166"), 0.78, 0.41)
	k.push(Vector3(0, -0.820, 0)).cyl(0.147, 0.064, 24, 0.008).pop()
	k.mat(Color("a0a9a5"), 0.82, 0.32)
	_bolzenkreis(k, -0.852, 0.116, 6, 0.010, -1.0, 30.0)
	k.mat(Color("967443"), 0.8, 0.39)
	k.push(Vector3(0, -0.879, 0)).cyl(0.073, 0.083, 8, 0.006).pop()
	k.mat(Color("404d50"), 0.78, 0.44)
	k.push(Vector3(0, -0.931, 0)).cyl(0.040, 0.079, 16, 0.004).pop()
	k.mat(Color("aaae9f"), 0.83, 0.35)
	k.push(Vector3(0, -0.961, 0)).cyl(0.023, 0.057, 12, 0.003).pop()

	# Rotes Handrad mit drei Speichen und zentraler Sechskantmutter.
	k.mat(Color("b84534"), 0.42, 0.47)
	k.push(Vector3(0, -0.978, 0))
	k.torus(0.143, 0.017, 32, 8)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, i * 120.0, 0))
		k.box(Vector3(0.133, 0.019, 0.024), 0.005, Vector3(0.076, 0, 0))
		k.pop()
	k.cyl(0.037, 0.030, 16, 0.004)
	k.pop()
	k.mat(Color("c1bba8"), 0.85, 0.29)
	k.push(Vector3(0, -0.993, 0)).cyl(0.021, 0.014, 6, 0.002).pop()

	# Seitlicher Fuellstutzen mit gekapseltem Schnellverschluss.
	k.mat(Color("a37c46"), 0.82, 0.36)
	_huelse(k, Vector3(0.035, -0.883, 0), Vector3(0.184, -0.883, 0), 0.037, 16, 0.004)
	k.mat(Color("555f61"), 0.76, 0.42)
	_huelse(k, Vector3(0.150, -0.883, 0), Vector3(0.205, -0.883, 0), 0.052, 12, 0.005)
	k.mat(Color("c57832"), 0.4, 0.48)
	_huelse(k, Vector3(0.198, -0.883, 0), Vector3(0.226, -0.883, 0), 0.046, 12, 0.004)

	# Schauglas mit geschuetzter, segmentierter Fuellstandsanzeige.
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.mat(Color("3a484d"), 0.66, 0.47)
	k.box(Vector3(0.138, 0.363, 0.048), 0.012, Vector3(0, 0.143, 0.456))
	k.mat(Color("758388"), 0.8, 0.37)
	k.push(Vector3(0, 0.143, 0.482))
	k.frame(MeshKit.round_rect(0.116, 0.339, 0.018, 3), MeshKit.round_rect(0.085, 0.306, 0.011, 3), 0.018)
	k.pop()
	k.mat(Color("12272c"), 0.22, 0.29)
	k.box(Vector3(0.085, 0.306, 0.015), 0.004, Vector3(0, 0.143, 0.481))
	for i: int in 10:
		var y: float = 0.014 + i * 0.0285
		if i < 6:
			k.mat(Color("64d1c0"), 0.15, 0.29, 0.59)
		else:
			k.mat(Color("334d50"), 0.25, 0.42, 0.04)
		k.box(Vector3(0.043, 0.020, 0.006), 0.0015, Vector3(-0.009, y, 0.491))
		k.mat(Color("c5cec5"), 0.29, 0.48)
		k.box(Vector3(0.012 if i % 3 == 0 else 0.007, 0.004, 0.005), 0.0008, Vector3(0.027, y, 0.491))
	k.pop()

	# Kennzeichnung auf der gegenueberliegenden Mantelseite.
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	k.mat(Color("57666a"), 0.63, 0.48)
	k.box(Vector3(0.269, 0.139, 0.036), 0.008, Vector3(0, 0.145, 0.446))
	_schild(k, Vector3(0, 0.145, 0.468), 0.252, 0.116, "HBS T-20", 0.029, Color("d0cfc0"), Color("263338"))
	k.pop()

	# Hinterer Blindstopfen.
	k.mat(Color("59676b"), 0.75, 0.42)
	k.push(Vector3(0, 0.980, 0)).cyl(0.097, 0.029, 20, 0.005).pop()
	k.mat(Color("939b96"), 0.82, 0.34)
	k.push(Vector3(0, 0.993, 0)).cyl(0.052, 0.014, 8, 0.002).pop()
	k.pop()


# --------------------------------------------------------------------------
# Asterion B-1
# --------------------------------------------------------------------------

static func _batteriekern(k: MeshKit) -> void:
	# Druckgehaeuse mit abgeschnittenen Ecken.
	var hull: PackedVector2Array = PackedVector2Array([
		Vector2(-0.260, -0.197),
		Vector2(-0.221, -0.236),
		Vector2(0.221, -0.236),
		Vector2(0.260, -0.197),
		Vector2(0.260, 0.122),
		Vector2(0.222, 0.160),
		Vector2(-0.222, 0.160),
		Vector2(-0.260, 0.122)
	])
	k.mat(Color("34474e"), 0.67, 0.43)
	k.extrude(hull, 0.330, 0.011, 22.0)

	# Geteilte Keramikschalen mit dunkler umlaufender Trennfuge.
	var cover: PackedVector2Array = PackedVector2Array([
		Vector2(-0.248, -0.187),
		Vector2(-0.216, -0.220),
		Vector2(0.216, -0.220),
		Vector2(0.248, -0.187),
		Vector2(0.248, 0.114),
		Vector2(0.215, 0.147),
		Vector2(-0.215, 0.147),
		Vector2(-0.248, 0.114)
	])
	for a: float in [0.0, 180.0]:
		k.push(Vector3.ZERO, Vector3(0, a, 0))
		k.mat(Color("17292f"), 0.28, 0.68)
		k.push(Vector3(0, 0, 0.164)).extrude(cover, 0.012, 0.003).pop()
		k.mat(Color("b4bdb8"), 0.37, 0.48)
		k.push(Vector3(0, 0, 0.171)).extrude(cover, 0.017, 0.005).pop()

		# Eingelassene Lichtleiste mit abgesetzten Endkappen.
		k.mat(Color("24373e"), 0.57, 0.42)
		k.box(Vector3(0.418, 0.043, 0.012), 0.005, Vector3(0, 0.094, 0.181))
		k.mat(Color("57e3d3"), 0.1, 0.25, 0.95)
		k.box(Vector3(0.379, 0.014, 0.006), 0.002, Vector3(0, 0.094, 0.189))
		k.mat(Color("79908e"), 0.73, 0.38)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.013, 0.032, 0.009), 0.002, Vector3(s * 0.198, 0.094, 0.188))

		# Vier versenkte Verschraubungen.
		k.mat(Color("667676"), 0.81, 0.35)
		for x: float in [-0.217, 0.217]:
			for y: float in [-0.169, 0.055]:
				k.bolt(Vector3(x, y, 0.1795), Vector3.BACK, 0.007)
		k.pop()

	# Seitliche Waermetauscher mit einzelnen freistehenden Rippen.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("23363d"), 0.72, 0.49)
		k.box(Vector3(0.032, 0.299, 0.294), 0.007, Vector3(s * 0.260, -0.037, 0))
		for i: int in 9:
			var z: float = (i - 4) * 0.033
			k.mat(Color("61777a"), 0.81, 0.37)
			k.box(Vector3(0.043, 0.276, 0.012), 0.003, Vector3(s * 0.2785, -0.037, z))
		k.mat(Color("1a454c"), 0.52, 0.46)
		for y: float in [-0.178, 0.104]:
			k.box(Vector3(0.038, 0.022, 0.302), 0.005, Vector3(s * 0.278, y, 0))

	# Stossfeste untere Eckschuhe.
	k.mat(Color("233238"), 0.31, 0.68)
	for x: float in [-0.186, 0.186]:
		k.box(Vector3(0.119, 0.036, 0.350), 0.008, Vector3(x, -0.232, 0))
		k.mat(Color("52676a"), 0.65, 0.45)
		k.box(Vector3(0.086, 0.012, 0.284), 0.003, Vector3(x, -0.242, 0))
		k.mat(Color("233238"), 0.31, 0.68)

	# Zwei Rohrgriffe mit separaten Gummigriffen und Lagerboecken.
	for x: float in [-0.185, 0.185]:
		for z: float in [-0.112, 0.112]:
			k.mat(Color("52686b"), 0.74, 0.4)
			k.box(Vector3(0.067, 0.037, 0.060), 0.007, Vector3(x, 0.162, z))
			k.mat(Color("26383c"), 0.3, 0.65)
			k.push(Vector3(x, 0.181, z)).cyl(0.022, 0.014, 12, 0.003).pop()
		var handle: PackedVector3Array = PackedVector3Array([
			Vector3(x, 0.171, -0.112),
			Vector3(x, 0.206, -0.112),
			Vector3(x, 0.227, -0.099),
			Vector3(x, 0.232, -0.077),
			Vector3(x, 0.232, 0.077),
			Vector3(x, 0.227, 0.099),
			Vector3(x, 0.206, 0.112),
			Vector3(x, 0.171, 0.112)
		])
		k.mat(Color("889693"), 0.83, 0.32)
		k.tube(MeshKit.smooth_points(handle, 3), 0.012, 10)
		k.mat(Color("20353b"), 0.17, 0.7)
		_huelse(k, Vector3(x, 0.232, -0.073), Vector3(x, 0.232, 0.073), 0.018, 16, 0.003)
		k.mat(Color("4a8585"), 0.43, 0.45)
		for z: float in [-0.061, 0.061]:
			_huelse(k, Vector3(x, 0.232, z - 0.004), Vector3(x, 0.232, z + 0.004), 0.0187, 12, 0.001)

	# Anschlussfeld auf der Vorderseite.
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	k.mat(Color("23373e"), 0.54, 0.47)
	k.box(Vector3(0.334, 0.137, 0.016), 0.008, Vector3(0, -0.091, 0.180))
	_buchse(k, Vector3(-0.085, -0.091, 0.172), Color("37bcb3"), 3)
	_buchse(k, Vector3(0.085, -0.091, 0.172), Color("d39340"), 4)
	k.mat(Color("819491"), 0.78, 0.36)
	k.box(Vector3(0.008, 0.097, 0.009), 0.002, Vector3(0, -0.091, 0.190))
	k.mat(Color("1f424a"), 0.43, 0.51)
	k.push(Vector3(0, 0.030, 0.181)).label("ASTERION B-1", 0.028).pop()
	k.mat(Color("46d8ca"), 0.12, 0.3, 0.82)
	for i: int in 3:
		k.box(Vector3(0.016, 0.006, 0.005), 0.001, Vector3(-0.021 + i * 0.021, -0.187, 0.182))
	k.pop()

	# Rueckseitige Serviceklappe mit gerahmtem Diagnosefeld.
	k.mat(Color("425b61"), 0.61, 0.42)
	k.push(Vector3(0, -0.063, 0.183))
	k.frame(MeshKit.round_rect(0.365, 0.201, 0.020, 3), MeshKit.round_rect(0.339, 0.175, 0.012, 3), 0.012)
	k.pop()
	k.mat(Color("24606a"), 0.5, 0.44)
	k.box(Vector3(0.322, 0.157, 0.010), 0.004, Vector3(0, -0.063, 0.181))
	k.mat(Color("d0d9d2"), 0.13, 0.55)
	k.push(Vector3(0, -0.030, 0.188)).label("B-1", 0.043).pop()
	k.mat(Color("142e35"), 0.39, 0.53)
	for i: int in 7:
		k.box(Vector3(0.026, 0.031, 0.005), 0.001, Vector3((i - 3) * 0.039, -0.102, 0.188))


# --------------------------------------------------------------------------
# Asterion KR-0
# Vertikale Kernkammer, umlaufender Schutzkaefig und zwei Kuehlkraegen.
# --------------------------------------------------------------------------

static func _reaktor(k: MeshKit) -> void:
	# Innere Leuchtsaeule mit eingezogenen Enden.
	k.mat(Color("2aa79f"), 0.24, 0.31, 0.68)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.870),
		Vector2(0.286, -0.870),
		Vector2(0.320, -0.800),
		Vector2(0.342, -0.712),
		Vector2(0.350, -0.568),
		Vector2(0.350, 0.568),
		Vector2(0.342, 0.712),
		Vector2(0.320, 0.800),
		Vector2(0.286, 0.870),
		Vector2(0, 0.870)
	]), 32, 44.0)

	# Helle axiale Lichtleiter. Dazwischen bleibt der dunklere Kern sichtbar.
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30.0, 0))
		k.mat(Color("7bf5e2"), 0.07, 0.22, 1.0)
		k.box(Vector3(0.049, 1.271, 0.022), 0.009, Vector3(0, 0, 0.349))
		k.pop()

	# Feldspulen und ihre dunklen Trennfugen.
	for y: float in [-0.563, -0.292, 0.0, 0.292, 0.563]:
		k.mat(Color("25434a"), 0.74, 0.4)
		_band(k, y, 0.340, 0.389, 0.052, 32)
		k.mat(Color("78dfd0"), 0.22, 0.29, 0.81)
		_band(k, y, 0.385, 0.397, 0.013, 32)

	# Spiegelbildliche obere und untere Druckkoepfe.
	for s: float in [-1.0, 1.0]:
		var flip: float = 0.0 if s > 0.0 else 180.0
		k.push(Vector3.ZERO, Vector3(flip, 0, 0))
		k.mat(Color("40545b"), 0.73, 0.42)
		k.lathe(PackedVector2Array([
			Vector2(0, 0.667),
			Vector2(0.352, 0.667),
			Vector2(0.422, 0.694),
			Vector2(0.466, 0.741),
			Vector2(0.487, 0.808),
			Vector2(0.557, 0.839),
			Vector2(0.568, 0.876),
			Vector2(0.568, 1.001),
			Vector2(0.550, 1.050),
			Vector2(0.493, 1.104),
			Vector2(0.395, 1.149),
			Vector2(0.332, 1.159),
			Vector2(0, 1.159)
		]), 32, 35.0)

		# Keramische Schulter und blaugruene Isoliermanschette.
		k.mat(Color("aab8b4"), 0.38, 0.48)
		_ring(k, 0.766, 0.418, 0.589, 0.117, 0.014, 32)
		k.mat(Color("21636b"), 0.55, 0.44)
		_band(k, 0.761, 0.582, 0.602, 0.038, 32)
		k.mat(Color("55dfd0"), 0.16, 0.26, 0.9)
		_band(k, 0.706, 0.454, 0.532, 0.016, 32)

		# Dreilagiger Kuehlkragen mit abgestuften Lamellen.
		k.mat(Color("263b42"), 0.72, 0.46)
		_band(k, 0.922, 0.553, 0.637, 0.196, 32)
		for i: int in 3:
			var y: float = 0.855 + i * 0.068
			var r: float = 0.764 if i == 1 else 0.726
			k.mat(Color("6b8082"), 0.81, 0.37)
			_band(k, y, 0.627, r, 0.033, 36)
		k.mat(Color("a8b5ae"), 0.55, 0.42)
		_ring(k, 1.047, 0.483, 0.632, 0.065, 0.009, 32)

		# Stirnseitige Wartungsaufnahme mit sichtbarem Schraubenkranz.
		k.mat(Color("263a40"), 0.66, 0.48)
		k.push(Vector3(0, 1.155, 0)).cyl(0.333, 0.052, 28, 0.008).pop()
		k.mat(Color("798b8c"), 0.8, 0.34)
		_ring(k, 1.172, 0.206, 0.313, 0.041, 0.006, 28)
		k.mat(Color("17292f"), 0.43, 0.6)
		k.push(Vector3(0, 1.181, 0)).cyl(0.201, 0.023, 24, 0.004).pop()
		k.mat(Color("a1aaa2"), 0.82, 0.34)
		_bolzenkreis(k, 1.1925, 0.260, 6, 0.007, 1.0, 30.0)
		k.mat(Color("3a8b8b"), 0.49, 0.43)
		_band(k, 1.192, 0.127, 0.163, 0.016, 24)
		k.pop()

	# Zwoelf tragende Kaefigstreben mit breiten Befestigungsschuhen.
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 15.0 + i * 30.0, 0))
		k.mat(Color("536a70"), 0.75, 0.4)
		k.box(Vector3(0.066, 1.498, 0.071), 0.010, Vector3(0, 0, 0.533))
		k.mat(Color("a7b6b2"), 0.41, 0.46)
		k.box(Vector3(0.039, 1.265, 0.023), 0.005, Vector3(0, 0, 0.571))
		for s: float in [-1.0, 1.0]:
			k.mat(Color("314951"), 0.71, 0.45)
			k.box(Vector3(0.108, 0.135, 0.100), 0.012, Vector3(0, s * 0.674, 0.547))
		k.pop()

	# Zwei umlaufende Schutzreifen verbinden die senkrechten Streben.
	k.mat(Color("40585e"), 0.74, 0.4)
	for y: float in [-0.380, 0.380]:
		_band(k, y, 0.553, 0.608, 0.061, 36)
		k.mat(Color("839795"), 0.77, 0.35)
		_band(k, y, 0.603, 0.616, 0.019, 36)
		k.mat(Color("40585e"), 0.74, 0.4)

	# Vier druckfeste Kuehlmittelleitungen ausserhalb des Schutzkaefigs.
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		var pipe: PackedVector3Array = PackedVector3Array([
			Vector3(0, -0.911, 0.595),
			Vector3(0, -0.880, 0.695),
			Vector3(0, -0.796, 0.733),
			Vector3(0, -0.661, 0.733),
			Vector3(0, -0.487, 0.712),
			Vector3(0, 0.487, 0.712),
			Vector3(0, 0.661, 0.733),
			Vector3(0, 0.796, 0.733),
			Vector3(0, 0.880, 0.695),
			Vector3(0, 0.911, 0.595)
		])
		k.mat(Color("20373e"), 0.44, 0.57)
		k.tube(MeshKit.smooth_points(pipe, 3), 0.058, 12)
		for s: float in [-1.0, 1.0]:
			k.mat(Color("839493"), 0.82, 0.33)
			k.push(Vector3(0, s * 0.684, 0.733)).cyl(0.067, 0.091, 16, 0.006).pop()
			k.mat(Color("2d8485"), 0.46, 0.44)
			k.push(Vector3(0, s * 0.684, 0.733)).cyl(0.071, 0.033, 16, 0.003).pop()
			k.mat(Color("5b7175"), 0.76, 0.41)
			k.box(Vector3(0.091, 0.075, 0.154), 0.009, Vector3(0, s * 0.380, 0.648))
			k.mat(Color("a1ada7"), 0.78, 0.36)
			k.push(Vector3(0, s * 0.380, 0.712)).cyl(0.066, 0.046, 16, 0.004).pop()
		k.pop()

	# Typenschild zwischen zwei Leitungen, am oberen Schutzreifen befestigt.
	k.push(Vector3.ZERO, Vector3(0, 45, 0))
	k.mat(Color("30484e"), 0.67, 0.43)
	k.box(Vector3(0.393, 0.169, 0.072), 0.013, Vector3(0, 0.380, 0.606))
	_schild(k, Vector3(0, 0.380, 0.646), 0.367, 0.135, "ASTERION KR-0", 0.028, Color("b8c6bf"), Color("1b454c"))
	k.mat(Color("51e4d3"), 0.14, 0.25, 0.92)
	k.box(Vector3(0.241, 0.009, 0.008), 0.002, Vector3(0, 0.334, 0.655))
	k.pop()

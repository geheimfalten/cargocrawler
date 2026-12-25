extends RefCounted

## Verkaufseinrichtung fuer offene Haendlerschiffe.
## Vorderseite -Z, Montageflaechen +Z beziehungsweise +Y.

const STAHL := Color("637780")
const EISEN := Color("37474c")
const BLANK := Color("acb5ae")
const BLECH := Color("899991")
const CREME := Color("e2d6b7")
const GRUEN := Color("326454")
const HELLGRUEN := Color("668c72")
const ROT := Color("ae4934")
const SENF := Color("d3a13b")
const GELB := Color("e6b638")
const ORANGE := Color("e4772d")
const GUMMI := Color("252d2c")
const DUNKEL := Color("192324")
const GLAS := Color("142d30")
const SEIL := Color("b9ad89")
const FLICKEN := Color("897052")
const LICHT := Color("ffdda0")

const F := Vector3.FORWARD
const B := Vector3.BACK
const U := Vector3.UP
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return [
		"hl_regal",
		"hl_korb",
		"hl_vitrine",
		"hl_sockel",
		"hl_hakenwand",
		"hl_preisschild",
		"hl_haengeschiene",
		"hl_netzwand"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"hl_regal":
			_regal(k)
		"hl_korb":
			_korb(k)
		"hl_vitrine":
			_vitrine(k)
		"hl_sockel":
			_sockel(k)
		"hl_hakenwand":
			_hakenwand(k)
		"hl_preisschild":
			_preisschild(k)
		"hl_haengeschiene":
			_haengeschiene(k)
		"hl_netzwand":
			_netzwand(k)
	return k.recenter()


# Gemeinsame Beschlaege und Halbzeuge.

static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase := 0.004) -> void:
	k.mat(c, 0.38, 0.55).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n := 12, fase := 0.002) -> void:
	k.mat(c, 0.62, 0.43).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _stab(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, n := 8) -> void:
	k.mat(c, 0.64, 0.43).tube(PackedVector3Array([a, b]), r, n)


static func _schnur(k: MeshKit, c: Color, a: Vector3, b: Vector3, r: float, n := 6) -> void:
	k.mat(c, 0.02, 0.83).tube(PackedVector3Array([a, b]), r, n)


static func _schrift(k: MeshKit, wort: String, p: Vector3, h: float, c := CREME) -> void:
	k.mat(c, 0.02, 0.71).push(p, Vector3(0, 180, 0)).label(wort, h).pop()


static func _schraube(k: MeshKit, p: Vector3, achse: Vector3, r := 0.009) -> void:
	k.mat(BLANK, 0.79, 0.38).bolt(p, achse, r)


static func _rund(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, r: float) -> void:
	k.mat(c, 0.35, 0.52).push(p)
	k.extrude(MeshKit.round_rect(w, h, r, 3), d, minf(d * 0.2, 0.003))
	k.pop()


static func _rahmen(k: MeshKit, c: Color, p: Vector3, w: float, h: float, rand: float, d: float, r: float) -> void:
	k.mat(c, 0.51, 0.49).push(p)
	k.frame(
		MeshKit.round_rect(w, h, r, 3),
		MeshKit.round_rect(w - rand * 2.0, h - rand * 2.0, maxf(0.002, r - rand), 3),
		d
	)
	k.pop()


## Durchbrochenes Blech mit rechteckigen Stanzungen.
## Die Stege teilen sich ihre Kanten. Innenwaende gibt es nur in den Loechern.
static func _lochblech(k: MeshKit, c: Color, w: float, h: float, d: float, nx: int, ny: int, lw: float, lh: float) -> void:
	var dx := w / float(nx)
	var dy := h / float(ny)
	var z := d * 0.5
	k.mat(c, 0.52, 0.57)
	for j: int in ny:
		var y := -h * 0.5 + (j + 0.5) * dy
		var ya := y - lh * 0.5
		var yb := y + lh * 0.5
		var unten := -h * 0.5 if j == 0 else y - dy + lh * 0.5
		_blechfeld(k, -w * 0.5, w * 0.5, unten, ya, z)
		for i: int in nx:
			var x := -w * 0.5 + (i + 0.5) * dx
			var xa := x - lw * 0.5
			var xb := x + lw * 0.5
			var links := -w * 0.5 if i == 0 else x - dx + lw * 0.5
			_blechfeld(k, links, xa, ya, yb, z)
			_wand(k, Vector2(xa, ya), Vector2(xa, yb), z, X)
			_wand(k, Vector2(xb, ya), Vector2(xb, yb), z, -X)
			_wand(k, Vector2(xa, ya), Vector2(xb, ya), z, U)
			_wand(k, Vector2(xa, yb), Vector2(xb, yb), z, -U)
			if i == nx - 1:
				_blechfeld(k, xb, w * 0.5, ya, yb, z)
		if j == ny - 1:
			_blechfeld(k, -w * 0.5, w * 0.5, yb, h * 0.5, z)
	_wand(k, Vector2(-w * 0.5, -h * 0.5), Vector2(-w * 0.5, h * 0.5), z, -X)
	_wand(k, Vector2(w * 0.5, -h * 0.5), Vector2(w * 0.5, h * 0.5), z, X)
	_wand(k, Vector2(-w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5), z, -U)
	_wand(k, Vector2(-w * 0.5, h * 0.5), Vector2(w * 0.5, h * 0.5), z, U)


static func _blechfeld(k: MeshKit, xa: float, xb: float, ya: float, yb: float, z: float) -> void:
	for s: float in [-1.0, 1.0]:
		var n := Vector3(0, 0, s)
		k.quad(
			k.vert(Vector3(xa, ya, z * s), n),
			k.vert(Vector3(xb, ya, z * s), n),
			k.vert(Vector3(xb, yb, z * s), n),
			k.vert(Vector3(xa, yb, z * s), n)
		)


static func _wand(k: MeshKit, a: Vector2, b: Vector2, z: float, n: Vector3) -> void:
	k.quad(
		k.vert(Vector3(a.x, a.y, -z), n, 0.45),
		k.vert(Vector3(b.x, b.y, -z), n, 0.45),
		k.vert(Vector3(b.x, b.y, z), n, 0.45),
		k.vert(Vector3(a.x, a.y, z), n, 0.45)
	)


## Einschubleiste mit zwei umgebogenen Lippen und austauschbaren Papierkarten.
static func _preisleiste(k: MeshKit, breite: float, nummer: int) -> void:
	_b(k, EISEN, Vector3.ZERO, Vector3(breite, 0.028, 0.014), 0.002)
	for s: float in [-1.0, 1.0]:
		_b(k, BLANK, Vector3(0, s * 0.012, -0.008), Vector3(breite, 0.004, 0.006), 0.001)
	for i: int in 3:
		var x := (i - 1) * breite * 0.295
		var papier := CREME if (i + nummer) % 4 != 0 else SENF
		_b(k, papier, Vector3(x, 0, -0.008), Vector3(0.174, 0.019, 0.003), 0.0007)
		_b(k, GRUEN, Vector3(x - 0.072, 0, -0.0105), Vector3(0.017, 0.014, 0.002), 0.0005)
		_schrift(k, "%02d-%d" % [nummer, i + 1], Vector3(x, 0, -0.0104), 0.012, DUNKEL)


# -------------------------------------------------------------------------------
# Vier offene Verkaufsebenen. Oberseiten bei 0.03, 0.56, 1.09 und 1.62 m.
# -------------------------------------------------------------------------------

static func _regal(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 1.17
		for z: float in [-0.263, 0.263]:
			_b(k, GRUEN, Vector3(x, 1.1, z), Vector3(0.06, 2.2, 0.074), 0.007)
			_b(k, EISEN, Vector3(x, 0.036, z), Vector3(0.059, 0.072, 0.073), 0.004)
		# Gefalzte Seitenwangen mit echten Durchbruechen.
		k.push(Vector3(s * 1.182, 1.075, 0), Vector3(0, 90, 0))
		_lochblech(k, BLECH, 0.47, 2.09, 0.016, 4, 17, 0.045, 0.071)
		k.pop()
		for y: float in [0.09, 1.08, 2.09]:
			_b(k, STAHL, Vector3(s * 1.191, y, 0), Vector3(0.018, 0.038, 0.497), 0.003)
		for y: float in [0.055, 2.145]:
			_schraube(k, Vector3(x, y, -0.298), F, 0.009)

	for i: int in 4:
		var y := 0.03 + i * 0.53
		_b(k, BLECH, Vector3(0, y - 0.015, 0.007), Vector3(2.31, 0.03, 0.55), 0.004)
		_b(k, EISEN, Vector3(0, y - 0.016, 0.279), Vector3(2.31, 0.026, 0.022), 0.003)
		k.push(Vector3(0, y - 0.015, -0.274))
		_preisleiste(k, 2.284, i + 1)
		k.pop()

		for j: int in 2:
			var sy := y + (j + 1) * 0.12
			_schnur(k, ROT, Vector3(-1.152, sy, -0.279), Vector3(1.152, sy, -0.279), 0.011, 10)
			for s: float in [-1.0, 1.0]:
				_b(k, EISEN, Vector3(s * 1.137, sy, -0.274), Vector3(0.044, 0.038, 0.037), 0.005)
				_c(k, BLANK, Vector3(s * 1.105, sy, -0.279), X, 0.015, 0.042, 10, 0.0015)
				_c(k, SENF if j == 1 else GUMMI, Vector3(s * 1.078, sy, -0.279), X, 0.0125, 0.014, 8, 0.001)

	# Unterkante des Kopfriegels bei 2.12 m.
	_b(k, GRUEN, Vector3(0, 2.16, -0.251), Vector3(2.31, 0.08, 0.052), 0.006)
	_b(k, STAHL, Vector3(0, 2.16, 0.257), Vector3(2.31, 0.08, 0.053), 0.005)
	_rund(k, SENF, Vector3(0, 2.16, -0.281), 0.65, 0.078, 0.018, 0.013)
	_schrift(k, "WAREN", Vector3(0, 2.16, -0.295), 0.055, DUNKEL)
	for s: float in [-1.0, 1.0]:
		_b(k, CREME, Vector3(s * 0.72, 2.16, -0.281), Vector3(0.68, 0.012, 0.009), 0.002)
		_schraube(k, Vector3(s * 0.298, 2.16, -0.29), F, 0.006)

	# Eine ausgebesserte Seilverbindung.
	for i: int in 4:
		_c(k, FLICKEN if i != 2 else CREME, Vector3(-0.74 + i * 0.011, 0.8, -0.279), X, 0.0135, 0.01, 8, 0.001)


# -------------------------------------------------------------------------------
# Drahtkorb mit zur Rueckseite aufgefalteter Netzhaelfte.
# -------------------------------------------------------------------------------

static func _korb(k: MeshKit) -> void:
	# Durchgehende U-Drähte bilden Waende und Boden.
	for i: int in 13:
		var x := -0.36 + i * 0.06
		k.mat(BLANK, 0.73, 0.42).tube(PackedVector3Array([
			Vector3(x, 0.472, -0.284),
			Vector3(x, 0.044, -0.284),
			Vector3(x, 0.015, -0.255),
			Vector3(x, 0.015, 0.255),
			Vector3(x, 0.044, 0.284),
			Vector3(x, 0.472, 0.284)
		]), 0.005, 6)

	for i: int in 10:
		var z := -0.252 + i * 0.056
		k.mat(BLECH, 0.71, 0.45).tube(PackedVector3Array([
			Vector3(-0.384, 0.472, z),
			Vector3(-0.384, 0.048, z),
			Vector3(-0.355, 0.024, z),
			Vector3(0.355, 0.024, z),
			Vector3(0.384, 0.048, z),
			Vector3(0.384, 0.472, z)
		]), 0.005, 6)

	for i: int in 7:
		var y := 0.048 + i * 0.069
		var farbe := STAHL if i != 5 else GRUEN
		for s: float in [-1.0, 1.0]:
			_stab(k, farbe, Vector3(-0.388, y, s * 0.29), Vector3(0.388, y, s * 0.29), 0.0055, 6)
			_stab(k, farbe, Vector3(s * 0.39, y, -0.29), Vector3(s * 0.39, y, 0.29), 0.0055, 6)

	for s: float in [-1.0, 1.0]:
		_stab(k, GRUEN, Vector3(-0.388, 0.47, s * 0.288), Vector3(0.388, 0.47, s * 0.288), 0.012, 8)
		_stab(k, GRUEN, Vector3(s * 0.388, 0.47, -0.288), Vector3(s * 0.388, 0.47, 0.288), 0.012, 8)
		for t: float in [-1.0, 1.0]:
			_b(k, GUMMI, Vector3(s * 0.374, 0.015, t * 0.272), Vector3(0.046, 0.03, 0.05), 0.008)
			_stab(k, STAHL, Vector3(s * 0.386, 0.025, t * 0.286), Vector3(s * 0.386, 0.47, t * 0.286), 0.008, 8)

	# Untere Netzlage und die leicht gewellte, umgeschlagene Lage.
	for i: int in 13:
		var x := -0.36 + i * 0.06
		k.mat(SEIL, 0.0, 0.86).tube(PackedVector3Array([
			Vector3(x, 0.475, 0.288),
			Vector3(x, 0.466, 0.15),
			Vector3(x, 0.474, 0.018),
			Vector3(x, 0.483, -0.004),
			Vector3(x, 0.494, 0.018),
			Vector3(x, 0.49 + 0.004 * sin(i * 1.7), 0.146),
			Vector3(x, 0.501, 0.265)
		]), 0.004, 6)

	for j: int in 5:
		var z := 0.02 + j * 0.06
		_schnur(k, SEIL, Vector3(-0.386, 0.471, z), Vector3(0.386, 0.471, z), 0.004, 6)
		_schnur(k, SEIL, Vector3(-0.386, 0.495, z), Vector3(0.386, 0.495, z), 0.004, 6)

	_schnur(k, ROT, Vector3(-0.388, 0.484, -0.004), Vector3(0.388, 0.484, -0.004), 0.009, 8)
	_schnur(k, ROT, Vector3(-0.388, 0.5, 0.264), Vector3(0.388, 0.5, 0.264), 0.008, 8)

	for s: float in [-1.0, 1.0]:
		_b(k, SENF, Vector3(s * 0.384, 0.484, 0.007), Vector3(0.028, 0.034, 0.055), 0.004)
		_b(k, FLICKEN, Vector3(s * 0.384, 0.487, 0.253), Vector3(0.028, 0.045, 0.042), 0.004)
		_b(k, STAHL, Vector3(s * 0.382, 0.461, -0.104), Vector3(0.031, 0.057, 0.051), 0.005)
		_c(k, SENF, Vector3(s * 0.39, 0.468, -0.104), X, 0.019, 0.02, 12, 0.002)

	# Schwenkbuegel mit dickem, geripptem Griff.
	k.mat(BLANK, 0.77, 0.36).tube(PackedVector3Array([
		Vector3(-0.39, 0.468, -0.104),
		Vector3(-0.37, 0.516, -0.104),
		Vector3(-0.31, 0.562, -0.104),
		Vector3(-0.22, 0.584, -0.104),
		Vector3(0.22, 0.584, -0.104),
		Vector3(0.31, 0.562, -0.104),
		Vector3(0.37, 0.516, -0.104),
		Vector3(0.39, 0.468, -0.104)
	]), 0.009, 8)
	_c(k, GUMMI, Vector3(0, 0.584, -0.104), X, 0.016, 0.27, 12, 0.003)
	for s: float in [-1.0, 1.0]:
		_c(k, SENF, Vector3(s * 0.137, 0.584, -0.104), X, 0.0155, 0.012, 12, 0.001)
	for i: int in 8:
		_c(k, EISEN, Vector3(-0.105 + i * 0.03, 0.584, -0.104), X, 0.016, 0.005, 12, 0.0007)

	_b(k, GRUEN, Vector3(-0.18, 0.366, -0.293), Vector3(0.256, 0.074, 0.014), 0.005)
	_schrift(k, "RESTE", Vector3(-0.18, 0.366, -0.301), 0.033)


# -------------------------------------------------------------------------------
# Offene Vitrine ohne Scheiben und ohne Rueckwand.
# -------------------------------------------------------------------------------

static func _vitrine(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var p := Vector3(s * 0.671, 0.55, t * 0.271)
			_b(k, STAHL, p, Vector3(0.058, 1.1, 0.058), 0.007)
			_b(k, EISEN, Vector3(p.x, 0.037, p.z), Vector3(0.057, 0.074, 0.057), 0.005)
		for y: float in [0.054, 0.551, 1.069]:
			_b(k, GRUEN, Vector3(s * 0.67, y, 0), Vector3(0.054, 0.06, 0.51), 0.005)
		for y: float in [0.057, 0.551, 1.069]:
			_schraube(k, Vector3(s * 0.671, y, -0.298), F, 0.009)

	for i: int in 2:
		var y := 0.082 + i * 0.497
		_b(k, BLECH, Vector3(0, y - 0.021, 0), Vector3(1.31, 0.042, 0.555), 0.006)
		_b(k, CREME, Vector3(0, y - 0.004, 0), Vector3(1.266, 0.012, 0.508), 0.003)
		_b(k, GRUEN, Vector3(0, y - 0.026, 0.268), Vector3(1.306, 0.052, 0.037), 0.004)
		k.push(Vector3(0, y - 0.022, -0.281))
		_preisleiste(k, 1.296, i + 5)
		k.pop()
		# Kleiner Anschlag an der hinteren Kante.
		_stab(k, BLANK, Vector3(-0.65, y + 0.028, 0.256), Vector3(0.65, y + 0.028, 0.256), 0.009)
		for s: float in [-1.0, 1.0]:
			_stab(k, STAHL, Vector3(s * 0.61, y, 0.256), Vector3(s * 0.61, y + 0.03, 0.256), 0.01)

	for s: float in [-1.0, 1.0]:
		_b(k, GRUEN, Vector3(0, 1.069, s * 0.27), Vector3(1.318, 0.062, 0.054), 0.006)
	_b(k, SENF, Vector3(0, 1.069, -0.295), Vector3(0.52, 0.046, 0.01), 0.003)
	_schrift(k, "AUSLAGE", Vector3(0, 1.069, -0.301), 0.029, DUNKEL)

	# Warmweisse Leiste mit Reflektor und segmentiertem Diffusor.
	_b(k, EISEN, Vector3(0, 1.035, -0.232), Vector3(1.242, 0.038, 0.085), 0.006)
	_b(k, BLANK, Vector3(0, 1.018, -0.222), Vector3(1.205, 0.015, 0.062), 0.003)
	for i: int in 6:
		k.mat(LICHT, 0.04, 0.32, 0.86)
		k.box(Vector3(0.19, 0.015, 0.042), 0.004, Vector3(-0.4975 + i * 0.199, 1.008, -0.222))
	for s: float in [-1.0, 1.0]:
		_b(k, SENF, Vector3(s * 0.612, 1.026, -0.23), Vector3(0.033, 0.049, 0.086), 0.004)

	# Zwei Paare verschiebbarer Spannbacken auf eingelassenen Schienen.
	for z: float in [-0.145, 0.145]:
		_b(k, EISEN, Vector3(0, 0.584, z), Vector3(1.13, 0.012, 0.045), 0.003)
		_b(k, BLANK, Vector3(0, 0.59, z), Vector3(1.092, 0.005, 0.016), 0.001)
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.436, 0.591, z), Vector3(0, 90.0 * (1.0 - s), 0))
			_klemmbacke(k)
			k.pop()

	# Zuleitung am hinteren Pfosten.
	k.mat(GUMMI, 0.01, 0.76).tube(PackedVector3Array([
		Vector3(0.599, 1.03, -0.23),
		Vector3(0.64, 1.034, -0.177),
		Vector3(0.64, 1.034, 0.216),
		Vector3(0.64, 1.0, 0.244),
		Vector3(0.64, 0.602, 0.244),
		Vector3(0.616, 0.565, 0.244)
	]), 0.008, 8)
	for y: float in [0.694, 0.925]:
		_b(k, FLICKEN, Vector3(0.643, y, 0.247), Vector3(0.027, 0.02, 0.03), 0.003)


static func _klemmbacke(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, 0.012, 0), Vector3(0.119, 0.029, 0.077), 0.005)
	_b(k, SENF, Vector3(-0.031, 0.052, 0), Vector3(0.044, 0.091, 0.071), 0.006)
	_b(k, GUMMI, Vector3(-0.056, 0.061, 0), Vector3(0.014, 0.068, 0.065), 0.003)
	_c(k, BLANK, Vector3(0.014, 0.047, 0), X, 0.012, 0.078, 10, 0.001)
	_c(k, ROT, Vector3(0.058, 0.047, 0), X, 0.024, 0.023, 12, 0.003)
	_c(k, EISEN, Vector3(0.07, 0.047, 0), X, 0.01, 0.006, 6, 0.001)


# -------------------------------------------------------------------------------
# Vorfuehrsockel. Die Anschlussflaeche liegt bei Z = 0.70 m.
# -------------------------------------------------------------------------------

static func _achteck(halb: float, ecke: float) -> PackedVector2Array:
	var a := halb - ecke
	return PackedVector2Array([
		Vector2(-a, -halb), Vector2(a, -halb),
		Vector2(halb, -a), Vector2(halb, a),
		Vector2(a, halb), Vector2(-a, halb),
		Vector2(-halb, a), Vector2(-halb, -a)
	])


static func _platte8(k: MeshKit, c: Color, y: float, halb: float, ecke: float, d: float, fase: float) -> void:
	k.mat(c, 0.5, 0.53).push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.extrude(_achteck(halb, ecke), d, fase)
	k.pop()


static func _sockel(k: MeshKit) -> void:
	_platte8(k, EISEN, 0.052, 0.75, 0.205, 0.104, 0.012)
	_platte8(k, GELB, 0.127, 0.744, 0.201, 0.052, 0.005)
	_platte8(k, STAHL, 0.175, 0.725, 0.194, 0.056, 0.008)
	_platte8(k, GRUEN, 0.201, 0.647, 0.167, 0.018, 0.005)

	# Schraeg geschnittene schwarze Warnfelder auf allen acht Seiten.
	var umriss := _achteck(0.744, 0.201)
	for i: int in 8:
		var a := umriss[i]
		var b := umriss[(i + 1) % 8]
		var richtung := (b - a).normalized()
		var mitte := (a + b) * 0.5
		var norm := Vector2(richtung.y, -richtung.x)
		var laenge := a.distance_to(b)
		var anzahl := 7 if i % 2 == 0 else 2
		var schritt := laenge / float(anzahl)
		for j: int in anzahl:
			var p := mitte + richtung * ((j + 0.5) * schritt - laenge * 0.5) + norm * 0.0045
			var versatz := richtung * 0.013
			var halb := richtung * schritt * 0.236
			var n := Vector3(norm.x, 0, norm.y)
			var p0 := p - halb - versatz
			var p1 := p + halb - versatz
			var p2 := p + halb + versatz
			var p3 := p - halb + versatz
			k.mat(DUNKEL, 0.03, 0.72)
			k.quad(
				k.vert(Vector3(p0.x, 0.107, p0.y), n),
				k.vert(Vector3(p1.x, 0.107, p1.y), n),
				k.vert(Vector3(p2.x, 0.147, p2.y), n),
				k.vert(Vector3(p3.x, 0.147, p3.y), n)
			)

	# Gummiauflagen und vier radiale Spannschlitten.
	for s: float in [-1.0, 1.0]:
		_b(k, GUMMI, Vector3(s * 0.247, 0.215, 0), Vector3(0.128, 0.015, 0.815), 0.006)
		for t: float in [-1.0, 1.0]:
			var winkel := rad_to_deg(atan2(-t, s))
			k.push(Vector3(s * 0.494, 0.211, t * 0.494), Vector3(0, winkel, 0))
			_spannklaue(k)
			k.pop()

	for i: int in 8:
		var a := (i + 0.5) * PI / 4.0
		_schraube(k, Vector3(cos(a) * 0.704, 0.203, sin(a) * 0.704), U, 0.015)

	# Anschlusskasten ueber dem hinteren Plattenrand.
	_b(k, EISEN, Vector3(0, 0.253, 0.626), Vector3(0.268, 0.145, 0.148), 0.014)
	_b(k, STAHL, Vector3(0, 0.325, 0.624), Vector3(0.243, 0.019, 0.13), 0.005)
	_c(k, EISEN, Vector3(0, 0.275, 0.705), B, 0.062, 0.02, 8, 0.003)
	_c(k, GELB, Vector3(0, 0.275, 0.723), B, 0.05, 0.026, 20, 0.002)
	k.mat(BLANK, 0.78, 0.37).push_dir(Vector3(0, 0.275, 0.73), B)
	k.lathe(PackedVector2Array([
		Vector2(0.041, -0.007), Vector2(0.041, 0.016),
		Vector2(0.038, 0.02), Vector2(0.029, 0.02),
		Vector2(0.026, 0.016), Vector2(0.026, -0.007),
		Vector2(0.041, -0.007)
	]), 20)
	k.pop()
	_c(k, DUNKEL, Vector3(0, 0.275, 0.731), B, 0.026, 0.007, 16, 0.001)
	for s: float in [-1.0, 1.0]:
		_schraube(k, Vector3(s * 0.102, 0.275, 0.698), B, 0.009)

	# Niedriges, geneigtes Schild auf zwei angeschweissten Laschen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.147, 0.232, -0.617), Vector3(0.034, 0.118, 0.059), 0.005)
	k.push(Vector3(0, 0.289, -0.637), Vector3(29, 0, 0))
	_rund(k, EISEN, Vector3.ZERO, 0.436, 0.162, 0.033, 0.02)
	_rund(k, CREME, Vector3(0, 0, -0.019), 0.405, 0.133, 0.009, 0.012)
	_b(k, ROT, Vector3(0, 0.045, -0.025), Vector3(0.377, 0.021, 0.004), 0.001)
	_schrift(k, "VORFUEHRUNG", Vector3(0, 0.045, -0.028), 0.015)
	_schrift(k, "480.-", Vector3(0, -0.014, -0.028), 0.069, EISEN)
	k.pop()


static func _spannklaue(k: MeshKit) -> void:
	_b(k, EISEN, Vector3(-0.028, 0.013, 0), Vector3(0.338, 0.032, 0.146), 0.006)
	_b(k, BLANK, Vector3(-0.028, 0.032, 0), Vector3(0.31, 0.014, 0.063), 0.003)
	_b(k, STAHL, Vector3(0.043, 0.058, 0), Vector3(0.159, 0.056, 0.137), 0.007)
	k.mat(ORANGE, 0.36, 0.52).push(Vector3(0, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.027, 0.055), Vector2(0.093, 0.055),
		Vector2(0.094, 0.143), Vector2(0.062, 0.283),
		Vector2(0.029, 0.339), Vector2(-0.098, 0.339),
		Vector2(-0.131, 0.312), Vector2(-0.131, 0.267),
		Vector2(-0.038, 0.267), Vector2(-0.017, 0.234),
		Vector2(0.004, 0.136)
	]), 0.09, 0.007)
	k.pop()
	_b(k, GUMMI, Vector3(-0.089, 0.263, 0), Vector3(0.083, 0.018, 0.087), 0.004)
	_c(k, EISEN, Vector3(0.035, 0.104, 0), B, 0.036, 0.113, 12, 0.003)
	for s: float in [-1.0, 1.0]:
		_c(k, BLANK, Vector3(0.035, 0.104, s * 0.059), B, 0.024, 0.012, 6, 0.002)
	_c(k, BLANK, Vector3(-0.102, 0.05, 0), X, 0.017, 0.136, 10, 0.002)
	_c(k, SENF, Vector3(-0.17, 0.05, 0), X, 0.029, 0.028, 10, 0.003)


# -------------------------------------------------------------------------------
# Lochwand mit echten Stanzungen, lackierten Werkzeugkonturen und leeren Haltern.
# -------------------------------------------------------------------------------

static func _hakenwand(k: MeshKit) -> void:
	# 15 x 13 Durchbrueche. Rueckseitige Versteifungen halten Abstand zur Wand.
	k.push(Vector3(0, 0, 0.039))
	_lochblech(k, HELLGRUEN, 1.92, 1.69, 0.018, 15, 13, 0.022, 0.032)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_b(k, GRUEN, Vector3(s * 0.972, 0, 0.059), Vector3(0.056, 1.8, 0.082), 0.007)
		_b(k, GRUEN, Vector3(0, s * 0.87, 0.059), Vector3(1.91, 0.06, 0.082), 0.006)
		_b(k, EISEN, Vector3(s * 0.582, 0, 0.074), Vector3(0.048, 1.705, 0.052), 0.004)
		for t: float in [-1.0, 1.0]:
			_schraube(k, Vector3(s * 0.972, t * 0.858, 0.018), F, 0.013)

	# Konturen jeweils zwischen den Lochreihen.
	for i: int in 4:
		var x := -0.705 + i * 0.47
		k.push(Vector3(x, -0.362, 0.025))
		if i % 2 == 0:
			_umriss_schluessel(k)
		else:
			_umriss_zange(k)
		k.pop()

	# Zwei Reihen zu sechs offenen, nach oben gebogenen Haken.
	for j: int in 2:
		for i: int in 6:
			var x := -0.768 + i * 0.3072
			var y := 0.65 - j * 0.39
			k.push(Vector3(x, y, 0.029))
			_wandhaken(k, SENF if (i + j) % 4 == 0 else BLANK)
			k.pop()

	for i: int in 4:
		var x := -0.705 + i * 0.47
		for j: int in 2:
			var y := -0.242 - j * 0.228
			k.push(Vector3(x, y, 0.028))
			_werkzeugklammer(k, ROT if i == 2 and j == 0 else STAHL)
			k.pop()

	_b(k, SENF, Vector3(-0.669, 0.865, 0.012), Vector3(0.414, 0.049, 0.017), 0.004)
	_schrift(k, "WERKZEUG", Vector3(-0.669, 0.865, 0.002), 0.029, DUNKEL)
	_b(k, CREME, Vector3(0.742, -0.865, 0.012), Vector3(0.272, 0.045, 0.017), 0.003)
	_schrift(k, "FACH 03", Vector3(0.742, -0.865, 0.002), 0.025, GRUEN)


static func _wandhaken(k: MeshKit, farbe: Color) -> void:
	_b(k, EISEN, Vector3(0, 0, -0.008), Vector3(0.084, 0.104, 0.024), 0.005)
	_b(k, farbe, Vector3(0, 0.019, -0.021), Vector3(0.054, 0.046, 0.013), 0.003)
	k.mat(BLANK, 0.73, 0.4).tube(PackedVector3Array([
		Vector3(0, 0.02, -0.018),
		Vector3(0, 0.007, -0.043),
		Vector3(0, -0.018, -0.081),
		Vector3(0, -0.018, -0.103),
		Vector3(0, -0.007, -0.116),
		Vector3(0, 0.027, -0.119)
	]), 0.009, 7)
	_c(k, farbe, Vector3(0, 0.028, -0.119), U, 0.01, 0.025, 8, 0.0015)


static func _werkzeugklammer(k: MeshKit, farbe: Color) -> void:
	_b(k, EISEN, Vector3(0, 0, -0.009), Vector3(0.137, 0.047, 0.025), 0.004)
	for s: float in [-1.0, 1.0]:
		k.mat(farbe, 0.56, 0.48).tube(PackedVector3Array([
			Vector3(s * 0.05, 0, -0.015),
			Vector3(s * 0.054, 0, -0.049),
			Vector3(s * 0.046, 0, -0.073),
			Vector3(s * 0.029, 0, -0.086),
			Vector3(s * 0.027, 0, -0.101),
			Vector3(s * 0.041, 0, -0.113)
		]), 0.008, 6)
		_c(k, GUMMI, Vector3(s * 0.033, 0, -0.107), Vector3(s, 0, -1), 0.0105, 0.026, 8, 0.001)


## Flache Farbstriche in der Vorderflaeche.
static func _kontur(k: MeshKit, punkte: PackedVector2Array, breite: float) -> void:
	k.mat(CREME, 0.0, 0.81)
	for i: int in range(punkte.size() - 1):
		var a := punkte[i]
		var b := punkte[i + 1]
		var richtung := (b - a).normalized()
		var n := Vector2(-richtung.y, richtung.x) * breite * 0.5
		var start := a - richtung * 0.001
		var ende := b + richtung * 0.001
		k.quad(
			k.vert(Vector3(start.x + n.x, start.y + n.y, 0), F),
			k.vert(Vector3(ende.x + n.x, ende.y + n.y, 0), F),
			k.vert(Vector3(ende.x - n.x, ende.y - n.y, 0), F),
			k.vert(Vector3(start.x - n.x, start.y - n.y, 0), F)
		)


static func _umriss_schluessel(k: MeshKit) -> void:
	_kontur(k, PackedVector2Array([
		Vector2(-0.031, -0.235), Vector2(-0.051, -0.263),
		Vector2(-0.055, -0.298), Vector2(-0.034, -0.333),
		Vector2(0.0, -0.347), Vector2(0.034, -0.333),
		Vector2(0.055, -0.298), Vector2(0.051, -0.263),
		Vector2(0.031, -0.235), Vector2(0.031, 0.151),
		Vector2(0.089, 0.2), Vector2(0.1, 0.253),
		Vector2(0.076, 0.306), Vector2(0.044, 0.328),
		Vector2(0.044, 0.246), Vector2(0.001, 0.222),
		Vector2(-0.044, 0.246), Vector2(-0.044, 0.328),
		Vector2(-0.076, 0.306), Vector2(-0.1, 0.253),
		Vector2(-0.089, 0.2), Vector2(-0.031, 0.151),
		Vector2(-0.031, -0.235)
	]), 0.009)
	var loch := PackedVector2Array()
	for i: int in 9:
		loch.push_back(Vector2.from_angle(i * PI / 4.0) * 0.025 + Vector2(0, -0.293))
	_kontur(k, loch, 0.006)


static func _umriss_zange(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_kontur(k, PackedVector2Array([
			Vector2(s * 0.012, 0.303), Vector2(s * 0.052, 0.271),
			Vector2(s * 0.078, 0.177), Vector2(s * 0.055, 0.108),
			Vector2(s * 0.032, 0.072), Vector2(s * 0.072, -0.071),
			Vector2(s * 0.117, -0.27), Vector2(s * 0.106, -0.307),
			Vector2(s * 0.07, -0.312), Vector2(s * 0.048, -0.282),
			Vector2(s * 0.009, -0.054), Vector2(-s * 0.021, 0.064),
			Vector2(-s * 0.023, 0.121), Vector2(s * 0.019, 0.19),
			Vector2(s * 0.012, 0.303)
		]), 0.008)


# -------------------------------------------------------------------------------
# Nicht leuchtendes Preisschild mit geneigtem Glas und Federklammer.
# -------------------------------------------------------------------------------

static func _preisschild(k: MeshKit) -> void:
	_rund(k, EISEN, Vector3(0, 0, 0.008), 0.36, 0.26, 0.046, 0.024)
	_rund(k, GRUEN, Vector3(0, 0, -0.014), 0.354, 0.252, 0.014, 0.021)

	# Unterfuetterung in Keilform. Die schwarze Scheibe bleibt vollkommen leer.
	k.push(Vector3(0, 0.022, -0.031), Vector3(8, 0, 0))
	_rund(k, EISEN, Vector3.ZERO, 0.319, 0.194, 0.024, 0.017)
	_rahmen(k, BLANK, Vector3(0, 0, -0.012), 0.303, 0.182, 0.009, 0.008, 0.012)
	_rahmen(k, GUMMI, Vector3(0, 0, -0.015), 0.289, 0.169, 0.0045, 0.006, 0.008)
	k.mat(GLAS, 0.13, 0.16, 0.0).push(Vector3(0, 0, -0.0155))
	k.extrude(MeshKit.round_rect(0.28, 0.16, 0.005, 4), 0.007, 0.001)
	k.pop()
	k.pop()

	# Zwei mechanische Tasten mit Schutzkragen.
	for i: int in 2:
		var x := 0.062 + i * 0.064
		_rund(k, GUMMI, Vector3(x, -0.099, -0.024), 0.054, 0.039, 0.012, 0.007)
		_rund(k, SENF if i == 0 else CREME, Vector3(x, -0.098, -0.032), 0.043, 0.028, 0.011, 0.006)
		_b(k, EISEN, Vector3(x, -0.098, -0.0385), Vector3(0.018, 0.003, 0.002), 0.0005)
		if i == 1:
			_b(k, EISEN, Vector3(x, -0.098, -0.039), Vector3(0.003, 0.016, 0.002), 0.0005)

	_b(k, CREME, Vector3(-0.078, -0.098, -0.023), Vector3(0.124, 0.026, 0.006), 0.002)
	_schrift(k, "P-07", Vector3(-0.078, -0.098, -0.027), 0.015, EISEN)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_schraube(k, Vector3(s * 0.164, t * 0.111, -0.02), F, 0.0045)

	# Rueckseitige Federklammer mit offenem Maul.
	_b(k, STAHL, Vector3(0, 0.025, 0.035), Vector3(0.154, 0.15, 0.014), 0.005)
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.063, 0.047, 0.045), Vector3(0.018, 0.043, 0.028), 0.003)
	_c(k, BLANK, Vector3(0, 0.048, 0.049), X, 0.011, 0.164, 12, 0.002)
	_b(k, SENF, Vector3(0, -0.001, 0.054), Vector3(0.112, 0.126, 0.012), 0.005)
	_b(k, GUMMI, Vector3(0, -0.055, 0.045), Vector3(0.107, 0.021, 0.012), 0.003)
	for i: int in 5:
		_b(k, EISEN, Vector3(-0.04 + i * 0.02, 0.018, 0.059), Vector3(0.006, 0.038, 0.002), 0.0005)


# -------------------------------------------------------------------------------
# Deckenschiene mit sechs kurzen, abwechselnd orientierten Gliederketten.
# -------------------------------------------------------------------------------

static func _haengeschiene(k: MeshKit) -> void:
	_b(k, GRUEN, Vector3(0, 0.423, 0), Vector3(3.0, 0.082, 0.145), 0.009)
	_b(k, EISEN, Vector3(0, 0.382, 0), Vector3(2.968, 0.026, 0.126), 0.004)
	for s: float in [-1.0, 1.0]:
		_b(k, BLANK, Vector3(0, 0.374, s * 0.049), Vector3(2.95, 0.024, 0.028), 0.004)
		_b(k, SENF, Vector3(s * 1.473, 0.419, 0), Vector3(0.054, 0.094, 0.158), 0.006)
		_schraube(k, Vector3(s * 1.469, 0.419, -0.077), F, 0.011)

	for i: int in 4:
		var x := -1.32 + i * 0.88
		_b(k, STAHL, Vector3(x, 0.478, 0), Vector3(0.252, 0.044, 0.3), 0.006)
		_b(k, EISEN, Vector3(x, 0.458, 0), Vector3(0.154, 0.038, 0.2), 0.005)
		for s: float in [-1.0, 1.0]:
			_schraube(k, Vector3(x, 0.458, s * 0.119), -U, 0.012)

	for i: int in 6:
		var x := -1.225 + i * 0.49
		k.push(Vector3(x, 0, 0))
		_b(k, STAHL, Vector3(0, 0.367, 0), Vector3(0.137, 0.038, 0.109), 0.007)
		_b(k, ROT if i == 4 else SENF, Vector3(0, 0.34, 0), Vector3(0.084, 0.037, 0.068), 0.005)
		_c(k, BLANK, Vector3(0, 0.331, 0), B, 0.015, 0.086, 10, 0.002)

		for j: int in 4:
			var y := 0.306 - j * 0.044
			var winkel := 90.0 if j % 2 == 0 else 0.0
			k.push(Vector3(0, y, 0), Vector3(0, winkel, 0))
			_kettenglied(k, BLANK if j != 2 or i != 4 else ROT)
			k.pop()

		k.push(Vector3.ZERO, Vector3(0, -12.0 + (i % 3) * 12.0, 0))
		_haengehaken(k, ROT if i == 4 else SENF)
		k.pop()
		k.pop()

	_b(k, CREME, Vector3(-0.98, 0.425, -0.074), Vector3(0.38, 0.05, 0.008), 0.003)
	_schrift(k, "MAX 60 KG", Vector3(-0.98, 0.425, -0.079), 0.026, EISEN)


static func _kettenglied(k: MeshKit, farbe: Color) -> void:
	var p := PackedVector3Array()
	for i: int in 6:
		var a := PI * i / 5.0
		p.push_back(Vector3(cos(a) * 0.015, 0.015 + sin(a) * 0.015, 0))
	for i: int in 6:
		var a := PI + PI * i / 5.0
		p.push_back(Vector3(cos(a) * 0.015, -0.015 + sin(a) * 0.015, 0))
	p.push_back(p[0])
	k.mat(farbe, 0.79, 0.38).tube(p, 0.005, 6, false)


static func _haengehaken(k: MeshKit, farbe: Color) -> void:
	k.mat(BLANK, 0.76, 0.39).push_dir(Vector3(0, 0.139, 0), B)
	k.torus(0.021, 0.007, 12, 6)
	k.pop()
	_c(k, EISEN, Vector3(0, 0.11, 0), U, 0.014, 0.032, 10, 0.002)
	k.mat(BLANK, 0.77, 0.39).tube(PackedVector3Array([
		Vector3(0, 0.11, 0),
		Vector3(-0.012, 0.085, 0),
		Vector3(-0.031, 0.063, 0),
		Vector3(-0.038, 0.042, 0),
		Vector3(-0.031, 0.023, 0),
		Vector3(-0.016, 0.012, 0),
		Vector3(0.016, 0.012, 0),
		Vector3(0.031, 0.023, 0),
		Vector3(0.041, 0.042, 0),
		Vector3(0.042, 0.066, 0)
	]), 0.01, 8)
	_c(k, farbe, Vector3(0.042, 0.066, 0), U, 0.012, 0.028, 8, 0.002)
	# Die untere Auflage bestimmt die Gesamthoehe.
	_c(k, EISEN, Vector3(0, 0.012, 0), X, 0.012, 0.033, 8, 0.001)


# -------------------------------------------------------------------------------
# Netzrahmen mit 20-cm-Maschen, Befestigungslaschen und vier Karabinern.
# -------------------------------------------------------------------------------

static func _netzwand(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, GRUEN, Vector3(s * 1.163, 0, -0.049), Vector3(0.074, 2.0, 0.096), 0.009)
		_b(k, GRUEN, Vector3(0, s * 0.963, -0.049), Vector3(2.27, 0.074, 0.096), 0.009)
		_stab(k, BLANK, Vector3(s * 1.114, -0.93, -0.087), Vector3(s * 1.114, 0.93, -0.087), 0.014, 10)
		_stab(k, BLANK, Vector3(-1.12, s * 0.914, -0.087), Vector3(1.12, s * 0.914, -0.087), 0.014, 10)

		for t: float in [-1.0, 1.0]:
			var p := Vector3(s * 1.155, t * 0.931, 0)
			# Tiefe Abstandshalter lassen den Raum hinter dem Netz frei.
			_b(k, STAHL, Vector3(p.x, p.y, 0.069), Vector3(0.082, 0.116, 0.184), 0.008)
			_b(k, EISEN, Vector3(p.x, p.y, 0.158), Vector3(0.09, 0.134, 0.034), 0.005)
			_b(k, SENF, Vector3(p.x, p.y, -0.1), Vector3(0.085, 0.098, 0.018), 0.005)
			_schraube(k, Vector3(p.x, p.y, -0.107), F, 0.012)

	# Durchgehende Kettfaeden. Der Tiefenwechsel zeigt die Webrichtung.
	for i: int in 12:
		var x := -1.1 + i * 0.2
		var p := PackedVector3Array()
		p.push_back(Vector3(x, -0.924, -0.087))
		for j: int in 10:
			var y := -0.9 + j * 0.2
			var z := -0.087 + (0.008 if (i + j) % 2 == 0 else -0.008)
			p.push_back(Vector3(x, y, z))
		p.push_back(Vector3(x, 0.924, -0.087))
		k.mat(SEIL if i != 8 else FLICKEN, 0.0, 0.87).tube(p, 0.0085, 6)

	for j: int in 10:
		var y := -0.9 + j * 0.2
		var p := PackedVector3Array()
		p.push_back(Vector3(-1.124, y, -0.087))
		for i: int in 12:
			var x := -1.1 + i * 0.2
			var z := -0.087 + (0.008 if (i + j) % 2 != 0 else -0.008)
			p.push_back(Vector3(x, y, z))
		p.push_back(Vector3(1.124, y, -0.087))
		k.mat(SEIL if j != 3 else HELLGRUEN, 0.0, 0.87).tube(p, 0.0085, 6)

	# Umgelegte Seilenden mit Presshuelsen.
	for s: float in [-1.0, 1.0]:
		for i: int in 12:
			var x := -1.1 + i * 0.2
			_c(k, ROT if i % 4 == 0 else GUMMI, Vector3(x, s * 0.905, -0.087), U, 0.0125, 0.034, 6, 0.0)
		for j: int in 10:
			var y := -0.9 + j * 0.2
			_c(k, SENF if j % 3 == 0 else GUMMI, Vector3(s * 1.107, y, -0.087), X, 0.0125, 0.035, 6, 0.0)

	# Geflickte Kreuzung mit Wicklungen und kurzem Sicherungsende.
	for i: int in 4:
		_c(k, ROT, Vector3(0.5, -0.326 + i * 0.017, -0.087), U, 0.015, 0.012, 8, 0.001)
	_schnur(k, ROT, Vector3(0.5, -0.3, -0.09), Vector3(0.568, -0.3, -0.087), 0.011, 7)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var x := s * 1.13
			var y := t * 0.599
			_b(k, EISEN, Vector3(x, y, -0.095), Vector3(0.082, 0.082, 0.044), 0.007)
			_c(k, BLANK, Vector3(x, y, -0.117), B, 0.027, 0.031, 12, 0.003)
			k.push(Vector3(x - s * 0.044, y - 0.035, -0.144), Vector3(0, 0, s * 31.0))
			_karabiner(k, SENF if s == t else ROT)
			k.pop()

	_b(k, CREME, Vector3(0.719, 0.96, -0.1), Vector3(0.341, 0.047, 0.012), 0.003)
	_schrift(k, "NETZ 12", Vector3(0.719, 0.96, -0.107), 0.026, EISEN)


static func _karabiner(k: MeshKit, farbe: Color) -> void:
	# Geschmiedeter D-Buegel mit separatem Schnapper und Schraubhülse.
	k.mat(BLANK, 0.81, 0.34).tube(PackedVector3Array([
		Vector3(0.034, 0.038, 0),
		Vector3(0.028, 0.057, 0),
		Vector3(0.012, 0.069, 0),
		Vector3(-0.009, 0.07, 0),
		Vector3(-0.027, 0.06, 0),
		Vector3(-0.037, 0.04, 0),
		Vector3(-0.039, -0.035, 0),
		Vector3(-0.03, -0.057, 0),
		Vector3(-0.011, -0.068, 0),
		Vector3(0.011, -0.065, 0),
		Vector3(0.026, -0.052, 0),
		Vector3(0.031, -0.035, 0)
	]), 0.01, 8)
	var a := Vector3(0.031, -0.04, 0)
	var b := Vector3(0.034, 0.044, 0)
	_stab(k, EISEN, a, b, 0.008, 8)
	_c(k, farbe, a.lerp(b, 0.55), b - a, 0.014, 0.045, 10, 0.002)
	_c(k, BLANK, a, B, 0.014, 0.029, 10, 0.002)
	_c(k, EISEN, a + F * 0.016, B, 0.007, 0.005, 6, 0.001)
	# Rueckseitige Oese zum Haltestift am Rahmen.
	k.mat(farbe, 0.54, 0.48).push_dir(Vector3(0, 0.06, 0.013), B)
	k.torus(0.019, 0.006, 12, 6)
	k.pop()
	_c(k, farbe, Vector3(0.033, 0.006, -0.015), B, 0.01, 0.032, 8, 0.001)

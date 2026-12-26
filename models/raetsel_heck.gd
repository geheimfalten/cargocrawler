extends RefCounted

# Heck, Lüfterschacht, Pumpenraum und Frachtraum.
# Meter. +Y oben, -Z Vorderseite, +Z Rücken.
# Der Shell-Lesebefehl für data/masse.json wurde durch die Richtlinie blockiert.
# Das Batteriekernmaß und der erneute Bestandsabgleich sind daher ungeprüft.
# Das Kernfach hat eine vorläufige Aufnahme mit federnden Kontakten.
# MeshKit-Schnittstelle gemäß den bereits gelesenen Quellen aus Auftrag 1.
# Keine Ausführung von tools/check.ps1. Geometrie und Dreieckszahlen ungetestet.

const STAHL := Color("5d7480")
const EISEN := Color("394852")
const DUNKEL := Color("28343a")
const SILBER := Color("a6afae")
const BLANK := Color("c3c6bf")
const HUELLE := Color("a3a39a")
const CREME := Color("dedbc4")
const EMAIL := Color("e8e5d5")
const ROST := Color("7a5038")
const OXID := Color("593d30")
const GUMMI := Color("1d2528")
const ORANGE := Color("ea7a26")
const GELB := Color("d9a92e")
const ROT := Color("bb4338")
const WEIN := Color("873c36")
const KUPFER := Color("af7147")
const MESSING := Color("c49b4f")
const GRUEN := Color("527b6b")
const BLAU := Color("446c82")
const GLAS := Color("557b80")
const TAUWERK := Color("a78b59")
const TINTE := Color("293437")
const RUSS := Color("302e2a")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"rr_schacht",
		"rr_schacht_mund",
		"rr_schachtgitter",
		"rr_huellplatte",
		"rr_rohrleck",
		"rr_klemmtuer",
		"rr_klemmzarge",
		"rr_brandfleck",
		"rr_feuerschild",
		"rr_kranschiene",
		"rr_laufkatze",
		"rr_krangreifer",
		"rr_kranpult",
		"rr_kernfach",
		"rr_containerkufe",
		"rr_schwereschild",
		"rr_ladungsnetz"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"rr_schacht": _schacht(k)
		"rr_schacht_mund": _schacht_mund(k)
		"rr_schachtgitter": _schachtgitter(k)
		"rr_huellplatte": _huellplatte(k)
		"rr_rohrleck": _rohrleck(k)
		"rr_klemmtuer": _klemmtuer(k)
		"rr_klemmzarge": _klemmzarge(k)
		"rr_brandfleck": _brandfleck(k)
		"rr_feuerschild": _feuerschild(k)
		"rr_kranschiene": _kranschiene(k)
		"rr_laufkatze": _laufkatze(k)
		"rr_krangreifer": _krangreifer(k)
		"rr_kranpult": _kranpult(k)
		"rr_kernfach": _kernfach(k)
		"rr_containerkufe": _containerkufe(k)
		"rr_schwereschild": _schwereschild(k)
		"rr_ladungsnetz": _ladungsnetz(k)
	return k.recenter()


# Gemeinsame Bauteile ------------------------------------------------------------

static func _mat(k: MeshKit, col: Color) -> void:
	if col == GUMMI or col == TAUWERK:
		k.mat(col, 0.02, 0.89)
	elif col == SILBER or col == BLANK:
		k.mat(col, 0.84, 0.35)
	elif col == ROST or col == OXID:
		k.mat(col, 0.32, 0.86)
	elif col == MESSING or col == KUPFER:
		k.mat(col, 0.78, 0.43)
	elif col == CREME or col == EMAIL:
		k.mat(col, 0.18, 0.52)
	elif col == GLAS:
		k.mat(col, 0.17, 0.27)
	else:
		k.mat(col, 0.49, 0.58)


static func _b(k: MeshKit, col: Color, p: Vector3, size: Vector3, bevel := 0.005) -> void:
	_mat(k, col)
	k.box(size, bevel, p)


static func _c(k: MeshKit, col: Color, p: Vector3, axis: Vector3, r: float, h: float, sides := 12, bevel := 0.003) -> void:
	_mat(k, col)
	k.push_dir(p, axis).cyl(r, h, sides, bevel).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, r := 0.012, col := SILBER) -> void:
	_mat(k, col)
	k.bolt(p - axis.normalized() * r * 0.19, axis, r)


static func _stab(k: MeshKit, col: Color, a: Vector3, b: Vector3, radius: float, sides := 10) -> void:
	var v := b - a
	if v.length_squared() < 0.00000001:
		return
	_c(k, col, (a + b) * 0.5, v, radius, v.length(), sides, minf(radius * 0.13, 0.004))


static func _holm(k: MeshKit, col: Color, a: Vector3, b: Vector3, width: float, depth: float, bevel := 0.004) -> void:
	var v := b - a
	if v.length_squared() < 0.00000001:
		return
	var angle := rad_to_deg(atan2(-v.x, v.y))
	k.push((a + b) * 0.5, Vector3(0, 0, angle))
	_b(k, col, Vector3.ZERO, Vector3(width, v.length(), depth), bevel)
	k.pop()


static func _rohr(k: MeshKit, col: Color, path: PackedVector3Array, radius: float, sides := 8, sub := 3) -> void:
	_mat(k, col)
	k.tube(MeshKit.smooth_points(path, sub), radius, sides)


static func _text(k: MeshKit, col: Color, p: Vector3, text: String, height: float) -> void:
	k.mat(col, 0.04, 0.73)
	k.push(p, Vector3(0, 180, 0)).label(text, height).pop()


static func _frame(k: MeshKit, col: Color, p: Vector3, w: float, h: float, iw: float, ih: float, depth: float, radius := 0.025) -> void:
	_mat(k, col)
	k.push(p)
	k.frame(MeshKit.round_rect(w, h, radius, 3),
		MeshKit.round_rect(iw, ih, minf(radius * 0.5, minf(iw, ih) * 0.2), 3), depth)
	k.pop()


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.000000000001:
		n = hint
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge),
		k.vert(c, n, edge), k.vert(d, n, edge))


static func _triangle(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, hint: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 0.000000000001:
		return
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.tri(k.vert(a, n), k.vert(b, n), k.vert(c, n))


# Zwei gleich aufgeteilte Oberflächen mit geschlossenen Randstreifen.
static func _haut(k: MeshKit, front: PackedVector3Array, back: PackedVector3Array, cols: int, rows: int, paint: Color, reverse: Color) -> void:
	for j: int in range(rows - 1):
		for i: int in range(cols - 1):
			var a := j * cols + i
			var b := a + 1
			var c := b + cols
			var d := a + cols
			var hint := front[a] + front[b] + front[c] + front[d]
			hint -= back[a] + back[b] + back[c] + back[d]
			_mat(k, paint)
			_face(k, front[a], front[b], front[c], front[d], hint)
			_mat(k, reverse)
			_face(k, back[a], back[d], back[c], back[b], -hint)

	for i: int in range(cols - 1):
		var last := (rows - 1) * cols + i
		_mat(k, EISEN)
		_face(k, front[i], back[i], back[i + 1], front[i + 1],
			front[i] - front[i + cols], 0.6)
		_mat(k, BLANK)
		_face(k, front[last], front[last + 1], back[last + 1], back[last],
			front[last] - front[last - cols], 0.9)

	for j: int in range(rows - 1):
		for side: int in range(2):
			var i := 0 if side == 0 else cols - 1
			var offset := 1 if side == 0 else -1
			var a := j * cols + i
			var b := a + cols
			var hint := front[a] + front[b] - front[a + offset] - front[b + offset]
			_mat(k, SILBER)
			_face(k, front[a], front[b], back[b], back[a], hint, 0.7)


static func _warnband(k: MeshKit, p: Vector3, length: float, width: float, count: int, angle := 0.0) -> void:
	k.push(p, Vector3(0, 0, angle))
	_b(k, GUMMI, Vector3.ZERO, Vector3(length, width, 0.012), 0.003)
	var step := length / float(count)
	for i: int in range(count):
		var x := -length * 0.5 + (i + 0.5) * step
		var h := width * 0.44
		var poly := PackedVector2Array([
			Vector2(-step * 0.41, -h),
			Vector2(0.01 * step, -h),
			Vector2(step * 0.41, h),
			Vector2(-0.01 * step, h)
		])
		k.mat(GELB, 0.22, 0.62)
		k.push(Vector3(x, 0, -0.007)).extrude(poly, 0.004, 0.0008).pop()
	k.pop()


# Raum 1. Lüftungsschacht --------------------------------------------------------

# Gebördelter Blechquerschnitt. Die innere Fläche bleibt bei mindestens 0.8 m.
static func _schachtwand(k: MeshKit, index: int) -> void:
	var inner := PackedVector3Array()
	var outer := PackedVector3Array()
	var profile := PackedVector2Array([
		Vector2(-0.946, 0.809),
		Vector2(-0.91, 0.809),
		Vector2(-0.887, 0.825),
		Vector2(-0.855, 0.841),
		Vector2(-0.831, 0.841)
	])
	for i: int in range(9):
		var z := -0.81 + i * 0.18
		profile.push_back(Vector2(z, 0.837))
		profile.push_back(Vector2(z + 0.031, 0.806))
		profile.push_back(Vector2(z + 0.116, 0.806))
		profile.push_back(Vector2(z + 0.15, 0.837))
	profile.push_back(Vector2(0.831, 0.841))
	profile.push_back(Vector2(0.855, 0.841))
	profile.push_back(Vector2(0.887, 0.825))
	profile.push_back(Vector2(0.91, 0.809))
	profile.push_back(Vector2(0.946, 0.809))

	var cols := 5
	for j: int in range(profile.size()):
		var h := profile[j].y
		var z := profile[j].x
		for i: int in range(cols):
			var u := float(i) / float(cols - 1)
			var x := lerpf(-0.844, 0.844, u)
			var bow := 0.005 * sin(PI * u) * sin(PI * (z + 0.95) / 1.9)
			inner.push_back(Vector3(x, h + bow, z))
			outer.push_back(Vector3(x, h + bow + 0.017, z))

	_haut(k, inner, outer, cols, profile.size(),
		Color("abb0a8") if index != 2 else HUELLE, STAHL)

	# Längsfalze und außen angeschweißte Steifen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.832, 0.835, 0),
			Vector3(0.058, 0.064, 1.894), 0.007)
		_b(k, SILBER, Vector3(s * 0.818, 0.815, 0),
			Vector3(0.034, 0.024, 1.886), 0.004)

	for z: float in [-0.535, 0.535]:
		_b(k, STAHL, Vector3(0, 0.873, z), Vector3(1.71, 0.039, 0.063), 0.006)
		for s: float in [-1.0, 1.0]:
			_c(k, SILBER, Vector3(s * 0.748, 0.896, z), Y, 0.015, 0.021, 6, 0.002)


static func _schachtflansch(k: MeshKit, s: float) -> void:
	_frame(k, STAHL, Vector3(0, 0, s * 0.966), 1.9, 1.9, 1.6, 1.6, 0.068, 0.042)
	_frame(k, EISEN, Vector3(0, 0, s * 0.914), 1.814, 1.814, 1.612, 1.612, 0.042, 0.03)
	for side: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		for x: float in [-0.627, -0.21, 0.21, 0.627]:
			_c(k, SILBER, Vector3(x, 0.881, s * 0.925), Z,
				0.022, 0.033, 6, 0.002)
		k.pop()


static func _schacht(k: MeshKit) -> void:
	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		_schachtwand(k, i)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_schachtflansch(k, s)


# Quadratischer Trichter mit tatsächlicher Wandstärke und offenen Stirnseiten.
static func _trichterring(k: MeshKit, a: float, za: float, b: float, zb: float, thickness: float, col: Color) -> void:
	for side: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		var p := Vector3(-a, a, za)
		var q := Vector3(a, a, za)
		var r := Vector3(b, b, zb)
		var t := Vector3(-b, b, zb)
		var po := Vector3(-a - thickness, a + thickness, za)
		var qo := Vector3(a + thickness, a + thickness, za)
		var ro := Vector3(b + thickness, b + thickness, zb)
		var to := Vector3(-b - thickness, b + thickness, zb)
		_mat(k, col)
		_face(k, p, q, r, t, -Y)
		_mat(k, STAHL)
		_face(k, po, to, ro, qo, Y)
		_mat(k, SILBER)
		_face(k, p, po, qo, q, F, 0.7)
		_face(k, t, r, ro, to, Z, 0.7)
		k.pop()


static func _schacht_mund(k: MeshKit) -> void:
	_trichterring(k, 1.045, -0.193, 1.014, -0.149, 0.031, HUELLE)
	_trichterring(k, 1.014, -0.149, 0.833, 0.104, 0.031, HUELLE)
	_trichterring(k, 0.833, 0.104, 0.8, 0.157, 0.032, SILBER)
	_trichterring(k, 0.8, 0.157, 0.8, 0.221, 0.035, STAHL)

	_frame(k, EISEN, Vector3(0, 0, -0.191), 2.3, 2.3, 2.083, 2.083, 0.063, 0.046)
	_frame(k, HUELLE, Vector3(0, 0, -0.214), 2.266, 2.266, 2.072, 2.072, 0.04, 0.037)
	_frame(k, STAHL, Vector3(0, 0, 0.215), 1.9, 1.9, 1.6, 1.6, 0.07, 0.042)
	_frame(k, EISEN, Vector3(0, 0, 0.169), 1.822, 1.822, 1.608, 1.608, 0.036, 0.028)

	for side: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		for i: int in range(6):
			var x := -0.914 + i * 0.3656
			_bolt(k, Vector3(x, 1.085, -0.234), F, 0.018,
				ROST if side == 2 and i == 4 else SILBER)
		for x: float in [-0.722, 0.0, 0.722]:
			var rib := PackedVector2Array([
				Vector2(0.846, 0.162),
				Vector2(0.914, 0.162),
				Vector2(1.077, -0.147),
				Vector2(1.064, -0.17),
				Vector2(0.846, 0.111)
			])
			k.push_x(Transform3D(Basis(Y, Z, X), Vector3(x, 0, 0)))
			k.mat(STAHL, 0.58, 0.54).extrude(rib, 0.028, 0.003)
			k.pop()
		k.pop()

	k.push(Vector3(0, -1.087, -0.234))
	_b(k, ORANGE, Vector3.ZERO, Vector3(0.45, 0.041, 0.013), 0.003)
	k.pop()


# Schutzgitter -------------------------------------------------------------------

static func _gitterpunkt(x: float, y: float, layer: float) -> Vector3:
	var t := clampf((x + y - 0.927) / 0.61, 0.0, 1.0)
	var bend := t * t * (3.0 - 2.0 * t)
	return Vector3(x - 0.063 * bend, y - 0.035 * bend,
		layer - 0.071 * bend)


static func _gitterstab(k: MeshKit, value: float, vertical: bool, index: int) -> void:
	var path := PackedVector3Array()
	var finish := 0.794
	if index >= 11:
		finish -= 0.036 * float(index - 10)
	if index == 13:
		finish -= 0.075
	for j: int in range(9):
		var t := float(j) / 8.0
		var along := lerpf(-0.802, finish, t)
		var x := value if vertical else along
		var y := along if vertical else value
		var layer := -0.003 if vertical else 0.017
		path.push_back(_gitterpunkt(x, y, layer))
	k.mat(SILBER if index % 4 != 0 else STAHL, 0.69, 0.46)
	k.tube(path, 0.009, 7)
	if index >= 11:
		var end := path[path.size() - 1]
		var d := (end - path[path.size() - 2]).normalized()
		_c(k, ROST, end - d * 0.012, d, 0.012, 0.029, 7, 0.001)


static func _schachtgitter(k: MeshKit) -> void:
	# Zwei Rahmenseiten sind vollständig erhalten.
	_b(k, EISEN, Vector3(-0.818, 0, 0.021), Vector3(0.064, 1.7, 0.076), 0.009)
	_b(k, EISEN, Vector3(0, -0.818, 0.02), Vector3(1.7, 0.064, 0.078), 0.009)
	_b(k, STAHL, Vector3(-0.161, 0.818, 0.021), Vector3(1.378, 0.064, 0.076), 0.009)
	_b(k, STAHL, Vector3(0.818, -0.161, 0.021), Vector3(0.064, 1.378, 0.076), 0.009)

	for i: int in range(14):
		var v := -0.736 + i * 0.11323
		_gitterstab(k, v, true, i)
		_gitterstab(k, v, false, i)

	# Aufgebogene, voneinander getrennte Enden der beiden oberen Holme.
	for side: int in range(2):
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for j: int in range(8):
			var t := float(j) / 7.0
			for i: int in range(3):
				var u := float(i) / 2.0
				var x := 0.488 + 0.294 * t
				var y := 0.784 + 0.062 * u - 0.064 * t * t
				if j == 7:
					x -= 0.037 * float((i + side) % 3)
				var p := Vector3(x, y, 0.015 - 0.064 * t * t)
				if side == 1:
					p = Vector3(p.y, p.x, p.z + 0.01)
				a.push_back(p - Z * 0.011)
				b.push_back(p + Z * 0.011)
		_haut(k, a, b, 3, 8, STAHL, EISEN)

	for p: Vector2 in [Vector2(-0.815, -0.815), Vector2(-0.815, 0.815),
			Vector2(0.815, -0.815), Vector2(-0.815, 0), Vector2(0, -0.815)]:
		_bolt(k, Vector3(p.x, p.y, -0.019), F, 0.016)


# Lose Hüllenplatte --------------------------------------------------------------

static func _huellplatte(k: MeshKit) -> void:
	var poly := PackedVector2Array([
		Vector2(-0.6, -0.311), Vector2(-0.571, -0.341),
		Vector2(-0.556, -0.421), Vector2(-0.469, -0.45),
		Vector2(0.393, -0.45), Vector2(0.434, -0.403),
		Vector2(0.481, -0.432), Vector2(0.548, -0.343),
		Vector2(0.6, -0.315), Vector2(0.6, 0.359),
		Vector2(0.532, 0.45), Vector2(-0.381, 0.45),
		Vector2(-0.409, 0.405), Vector2(-0.471, 0.437),
		Vector2(-0.483, 0.368), Vector2(-0.542, 0.395),
		Vector2(-0.553, 0.327), Vector2(-0.6, 0.298)
	])
	k.mat(HUELLE, 0.67, 0.57).extrude(poly, 0.038, 0.006, 22.0)

	for y: float in [-0.287, 0.285]:
		_b(k, STAHL, Vector3(0, y, 0.021), Vector3(1.035, 0.087, 0.038), 0.009)
		_b(k, SILBER, Vector3(0, y, 0.034), Vector3(0.924, 0.033, 0.012), 0.003)
		for x: float in [-0.444, 0.444]:
			_c(k, EISEN, Vector3(x, y, 0.031), Z, 0.024, 0.018, 8, 0.002)

	# Gelber Lastaufdruck bleibt bei drehender Platte gut erkennbar.
	_b(k, GELB, Vector3(-0.026, 0.063, -0.023), Vector3(0.574, 0.218, 0.015), 0.006)
	_text(k, TINTE, Vector3(-0.026, 0.063, -0.034), "14 KG", 0.118)

	# Blank gegriffene Mulden neben den abgerissenen Schraubensitzen.
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.437, -0.012, -0.021),
			Vector3(0.114, 0.317, 0.013), 0.006)
		_frame(k, SILBER, Vector3(s * 0.437, -0.012, -0.029),
			0.104, 0.3, 0.063, 0.248, 0.019, 0.026)
		for i: int in range(4):
			var y := -0.103 + 0.06 * i
			_b(k, BLANK, Vector3(s * 0.437, y, -0.031),
				Vector3(0.062, 0.013, 0.012), 0.004)

	for p: Vector2 in [Vector2(-0.492, -0.335), Vector2(-0.49, 0.282),
			Vector2(0.487, 0.337), Vector2(0.479, -0.306)]:
		_c(k, ROST, Vector3(p.x, p.y, -0.021), F, 0.037, 0.012, 12, 0.002)
		_c(k, DUNKEL, Vector3(p.x, p.y, -0.028), F, 0.018, 0.009, 10, 0.001)

	var tear := PackedVector3Array([
		Vector3(-0.471, 0.426, -0.024),
		Vector3(-0.449, 0.366, -0.024),
		Vector3(-0.408, 0.349, -0.024),
		Vector3(-0.422, 0.311, -0.024),
		Vector3(-0.355, 0.279, -0.024)
	])
	k.mat(OXID, 0.34, 0.85).tube(tear, 0.006, 6)


# Raum 2. Gerissenes T-Stück -----------------------------------------------------

static func _rohrflansch(k: MeshKit, p: Vector3, axis: Vector3) -> void:
	k.push_dir(p, axis)
	k.mat(WEIN, 0.55, 0.59)
	k.lathe(PackedVector2Array([
		Vector2(0.062, -0.047), Vector2(0.077, -0.047),
		Vector2(0.085, -0.032), Vector2(0.115, -0.022),
		Vector2(0.122, -0.017), Vector2(0.122, 0.016),
		Vector2(0.116, 0.023), Vector2(0.074, 0.023),
		Vector2(0.062, 0.017), Vector2(0.062, -0.047)
	]), 20)
	k.mat(GUMMI, 0.02, 0.89)
	k.push(Vector3(0, 0.024, 0)).torus(0.076, 0.005, 20, 6).pop()
	for i: int in range(6):
		var a := TAU * float(i) / 6.0
		_c(k, SILBER, Vector3(cos(a) * 0.098, 0.024, sin(a) * 0.098),
			Y, 0.012, 0.022, 6, 0.002)
	k.pop()


static func _rohrleck(k: MeshKit) -> void:
	# Freier Rohrdurchmesser außen 140 mm.
	k.push_dir(Vector3.ZERO, X)
	k.mat(ROT, 0.46, 0.54)
	k.lathe(PackedVector2Array([
		Vector2(0.059, -0.6), Vector2(0.07, -0.6),
		Vector2(0.07, 0.6), Vector2(0.059, 0.6),
		Vector2(0.059, -0.6)
	]), 20)
	k.pop()

	k.mat(ROT, 0.47, 0.56)
	k.lathe(PackedVector2Array([
		Vector2(0.058, 0.021), Vector2(0.082, 0.021),
		Vector2(0.083, 0.085), Vector2(0.07, 0.111),
		Vector2(0.07, 0.478), Vector2(0.058, 0.478),
		Vector2(0.058, 0.021)
	]), 20)

	_rohrflansch(k, Vector3(-0.561, 0, 0), -X)
	_rohrflansch(k, Vector3(0.561, 0, 0), X)
	_rohrflansch(k, Vector3(0, 0.439, 0), Y)

	# Schweißraupe am Sattel, mit ausgebrochener Stelle zur Vorderseite.
	var weld := PackedVector3Array()
	for i: int in range(27):
		var a := -1.09 + 5.32 * float(i) / 26.0
		var x := 0.081 * cos(a)
		var z := 0.081 * sin(a)
		var y := sqrt(maxf(0.0, 0.073 * 0.073 - z * z)) + 0.012
		weld.push_back(Vector3(x, y + 0.002 * sin(i * 3.8), z))
	k.mat(ROST, 0.43, 0.8).tube(weld, 0.009, 7)

	# Offener dunkler Spalt mit zwei gegeneinander verschobenen Lippen.
	var slit := PackedVector2Array([
		Vector2(-0.069, 0.047), Vector2(-0.051, 0.061),
		Vector2(-0.031, 0.054), Vector2(-0.011, 0.083),
		Vector2(0.013, 0.065), Vector2(0.039, 0.078),
		Vector2(0.066, 0.043), Vector2(0.028, 0.045),
		Vector2(0.006, 0.032), Vector2(-0.014, 0.051),
		Vector2(-0.038, 0.039)
	])
	k.mat(GUMMI, 0.03, 0.94)
	k.push(Vector3(0, 0, -0.082)).extrude(slit, 0.014, 0.001).pop()

	var upper := PackedVector3Array([
		Vector3(-0.069, 0.048, -0.079), Vector3(-0.051, 0.064, -0.089),
		Vector3(-0.031, 0.056, -0.092), Vector3(-0.011, 0.086, -0.103),
		Vector3(0.013, 0.069, -0.096), Vector3(0.039, 0.08, -0.09),
		Vector3(0.066, 0.044, -0.078)
	])
	k.mat(BLANK, 0.82, 0.45).tube(upper, 0.005, 7)
	var lower := PackedVector3Array([
		Vector3(-0.063, 0.043, -0.077), Vector3(-0.039, 0.036, -0.091),
		Vector3(-0.014, 0.046, -0.093), Vector3(0.006, 0.028, -0.099),
		Vector3(0.028, 0.04, -0.09), Vector3(0.061, 0.039, -0.077)
	])
	k.mat(OXID, 0.52, 0.71).tube(lower, 0.006, 7)

	# Alter Flicken mit zwei Spannbändern auf der linken Rohrhälfte.
	k.push_dir(Vector3(-0.258, 0, 0), X)
	k.mat(STAHL, 0.61, 0.62)
	k.lathe(PackedVector2Array([
		Vector2(0.069, -0.123), Vector2(0.077, -0.123),
		Vector2(0.079, -0.113), Vector2(0.079, 0.113),
		Vector2(0.077, 0.123), Vector2(0.069, 0.123),
		Vector2(0.069, -0.123)
	]), 18)
	k.pop()
	for x: float in [-0.345, -0.171]:
		_c(k, SILBER, Vector3(x, 0, 0), X, 0.086, 0.027, 16, 0.003)
		_b(k, EISEN, Vector3(x, 0.039, -0.077), Vector3(0.047, 0.048, 0.042), 0.005)
		_bolt(k, Vector3(x, 0.039, -0.098), F, 0.011)

	_b(k, ROST, Vector3(-0.259, 0, -0.079), Vector3(0.115, 0.062, 0.017), 0.004)
	_text(k, CREME, Vector3(-0.259, 0, -0.09), "02", 0.034)

	# Hintere Montageplatte und Rohrschellen ergeben die Einbautiefe.
	for x: float in [-0.454, 0.454]:
		_b(k, STAHL, Vector3(x, 0, 0.119), Vector3(0.094, 0.17, 0.16), 0.008)
		_b(k, EISEN, Vector3(x, 0, 0.273), Vector3(0.128, 0.193, 0.048), 0.008)
		_b(k, STAHL, Vector3(x, 0, 0.225), Vector3(0.062, 0.083, 0.117), 0.005)
		for s: float in [-1.0, 1.0]:
			_bolt(k, Vector3(x, s * 0.066, 0.249), F, 0.012)


# Verklemmtes Schott -------------------------------------------------------------

static func _tuerkontur(w: float, h: float, radius: float, center: Vector2) -> PackedVector2Array:
	var p := MeshKit.round_rect(w, h, radius, 5)
	for i: int in range(p.size()):
		p[i] += center
	return p


static func _tuerknick(k: MeshKit) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var cols := 15
	var rows := 8
	for j: int in range(rows):
		var t := float(j) / float(rows - 1)
		for i: int in range(cols):
			var u := float(i) / float(cols - 1)
			var x := lerpf(-0.715, 0.715, u)
			var damage := smoothstep(0.46, 0.97, u)
			var bend := smoothstep(0.27, 0.93, t)
			var y := -0.563 - 0.437 * t + 0.098 * bend * damage
			var z := -0.041 + 0.071 * damage * bend
			z -= 0.021 * damage * sin(t * PI)
			x -= 0.048 * bend * damage
			var p := Vector3(x, y, z)
			front.push_back(p)
			back.push_back(p + Z * 0.041)
	_haut(k, front, back, cols, rows, STAHL, EISEN)


static func _klemmtuer(k: MeshKit) -> void:
	# Der obere Abschnitt hat eine echte Fensteröffnung.
	var outer := _tuerkontur(1.432, 1.588, 0.045, Vector2(0, 0.192))
	var window := _tuerkontur(0.646, 0.427, 0.09, Vector2(-0.025, 0.509))
	k.mat(HUELLE, 0.53, 0.58).frame(outer, window, 0.081)
	_tuerknick(k)

	# Gummidichtung, Glas und verschraubter Fensterrahmen.
	k.mat(GUMMI, 0.02, 0.88)
	k.frame(_tuerkontur(0.688, 0.47, 0.101, Vector2(-0.025, 0.509)),
		_tuerkontur(0.577, 0.361, 0.066, Vector2(-0.025, 0.509)), 0.101)
	k.mat(GLAS, 0.19, 0.24)
	k.extrude(_tuerkontur(0.603, 0.389, 0.076, Vector2(-0.025, 0.509)), 0.032, 0.005)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 0.049))
		k.mat(STAHL, 0.61, 0.52)
		k.frame(_tuerkontur(0.744, 0.518, 0.105, Vector2(-0.025, 0.509)),
			_tuerkontur(0.606, 0.389, 0.079, Vector2(-0.025, 0.509)), 0.028)
		k.pop()
		for x: float in [-0.344, 0.294]:
			for y: float in [0.319, 0.699]:
				_c(k, SILBER, Vector3(x, y, s * 0.064), Z, 0.014, 0.021, 6, 0.002)

	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.718, 0.201, 0),
			Vector3(0.064, 1.598, 0.111), 0.009)
		_b(k, ORANGE, Vector3(s * 0.671, 0.205, -0.044),
			Vector3(0.033, 1.523, 0.021), 0.004)
		for y: float in [-0.398, 0.094, 0.793]:
			_b(k, STAHL, Vector3(s * 0.61, y, -0.048),
				Vector3(0.192, 0.088, 0.041), 0.008)
			_b(k, SILBER, Vector3(s * 0.67, y, -0.061),
				Vector3(0.152, 0.036, 0.032), 0.004)
			_c(k, EISEN, Vector3(s * 0.554, y, -0.061), Z,
				0.027, 0.036, 10, 0.003)
			_c(k, BLANK, Vector3(s * 0.554, y, -0.074), Z,
				0.012, 0.012, 6, 0.001)

	_b(k, STAHL, Vector3(0, 0.959, 0), Vector3(1.442, 0.082, 0.105), 0.009)
	for y: float in [-0.456, -0.312, 0.143]:
		_b(k, Color("8c948c"), Vector3(0, y, -0.042),
			Vector3(1.055, 0.063, 0.034), 0.012)
		_b(k, EISEN, Vector3(0, y - 0.013, 0.043),
			Vector3(1.193, 0.048, 0.032), 0.006)

	# Mechanischer Türgriff und versetzter Schließzylinder.
	_b(k, EISEN, Vector3(0.404, -0.062, -0.048),
		Vector3(0.114, 0.206, 0.032), 0.012)
	_c(k, SILBER, Vector3(0.405, -0.022, -0.062), F, 0.039, 0.032, 14)
	_holm(k, SILBER, Vector3(0.408, -0.021, -0.07),
		Vector3(0.216, -0.067, -0.07), 0.031, 0.02, 0.005)
	_holm(k, GUMMI, Vector3(0.342, -0.037, -0.071),
		Vector3(0.212, -0.068, -0.071), 0.037, 0.018, 0.005)
	_c(k, MESSING, Vector3(0.404, -0.123, -0.066), F, 0.021, 0.021, 12, 0.002)

	# Geknickte Schutzleiste und Riss im unteren Drittel.
	_holm(k, STAHL, Vector3(-0.684, -0.939, -0.043),
		Vector3(0.207, -0.94, -0.043), 0.073, 0.037, 0.006)
	_holm(k, ROST, Vector3(0.202, -0.94, -0.046),
		Vector3(0.648, -0.858, -0.046), 0.068, 0.033, 0.006)
	var crack := PackedVector3Array([
		Vector3(0.204, -0.959, -0.061),
		Vector3(0.259, -0.877, -0.055),
		Vector3(0.233, -0.831, -0.05),
		Vector3(0.308, -0.786, -0.05),
		Vector3(0.287, -0.746, -0.048),
		Vector3(0.374, -0.687, -0.047)
	])
	k.mat(OXID, 0.25, 0.86).tube(crack, 0.008, 6)
	_b(k, WEIN, Vector3(-0.266, -0.084, -0.045), Vector3(0.339, 0.123, 0.017), 0.006)
	_text(k, CREME, Vector3(-0.266, -0.084, -0.058), "P-03", 0.067)


static func _klemmzarge(k: MeshKit) -> void:
	# Exakte lichte Öffnung 1.5 x 2.0 m.
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.85, 0, 0),
			Vector3(0.2, 2.3, 0.36), 0.014)
		_b(k, EISEN, Vector3(s * 0.802, 0, -0.145),
			Vector3(0.092, 2.113, 0.069), 0.007)
		_b(k, SILBER, Vector3(s * 0.767, 0, 0.098),
			Vector3(0.034, 2.0, 0.126), 0.005)
		_b(k, GUMMI, Vector3(s * 0.771, 0, -0.052),
			Vector3(0.039, 2.0, 0.093), 0.005)
		_warnband(k, Vector3(s * 0.895, 0, -0.17), 2.069, 0.084, 13, 90.0)

		for y: float in [-0.398, 0.094, 0.793]:
			_b(k, EISEN, Vector3(s * 0.792, y, -0.126),
				Vector3(0.082, 0.14, 0.098), 0.006)
			_b(k, GUMMI, Vector3(s * 0.786, y, -0.174),
				Vector3(0.048, 0.066, 0.012), 0.003)

		for y: float in [-1.067, -0.704, -0.135, 0.461, 1.067]:
			_c(k, SILBER, Vector3(s * 0.827, y, -0.166), Z,
				0.017, 0.027, 6, 0.002)

	_b(k, STAHL, Vector3(0, 1.075, 0), Vector3(1.53, 0.15, 0.354), 0.008)
	_b(k, EISEN, Vector3(0, -1.075, 0), Vector3(1.53, 0.15, 0.354), 0.008)

	for s: float in [-1.0, 1.0]:
		_warnband(k, Vector3(0, s * 1.074, -0.169), 1.473, 0.092, 10)
		_b(k, SILBER, Vector3(0, s * 1.023, 0.094),
			Vector3(1.498, 0.046, 0.13), 0.005)
		for x: float in [-0.711, -0.37, 0.37, 0.711]:
			_c(k, SILBER, Vector3(x, s * 1.112, 0.168), Z,
				0.017, 0.023, 6, 0.002)

	# Die obere Führung hat eine rostige Ersatzlasche.
	_b(k, ROST, Vector3(-0.403, 1.069, 0.16),
		Vector3(0.269, 0.121, 0.039), 0.006)
	for x: float in [-0.496, -0.31]:
		_c(k, BLANK, Vector3(x, 1.07, 0.17), Z, 0.018, 0.02, 6, 0.002)


# Brandfleck ---------------------------------------------------------------------

static func _brandfleck(k: MeshKit) -> void:
	# Unregelmäßige, flache Rußschichten mit einem ausgebrannten Zentrum.
	# Keine deckungsgleichen übereinanderliegenden Scheiben.
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var cols := 72
	var rows := 7
	var lo := Vector2(10, 10)
	var hi := Vector2(-10, -10)
	var edge := PackedVector2Array()

	for i: int in range(cols):
		var a := TAU * float(i) / float(cols)
		var r := 0.86 + 0.083 * sin(3.0 * a + 0.47)
		r += 0.071 * sin(7.0 * a) + 0.044 * cos(13.0 * a + 0.8)
		r += 0.068 * sin(i * 13.41)
		var p := Vector2(cos(a) * r, sin(a) * r)
		p.x += p.y * 0.19
		if p.y > 0.0:
			p.y *= 1.19
		edge.push_back(p)
		lo = lo.min(p)
		hi = hi.max(p)

	var center := Vector2(-0.088, -0.145)
	for j: int in range(rows):
		var t := float(j + 1) / float(rows)
		for i: int in range(cols):
			var e := ((edge[i] - lo) / (hi - lo) - Vector2.ONE * 0.5) * Vector2(1.6, 1.2)
			var p := center.lerp(e, t)
			var z := -0.009 + 0.008 * t
			z += 0.00065 * sin(4.17 * i + j * 2.3)
			points.push_back(Vector3(p.x, p.y, z))
			var col := RUSS
			if j == 0:
				col = Color("594339")
			elif j == 1:
				col = Color("382f28")
			elif j == 2:
				col = Color("252624")
			elif j == 3:
				col = Color("33332e")
			elif j == 4:
				col = Color("494740")
			elif j == 5:
				col = Color("625e50")
			else:
				col = Color("827969")
			colors.push_back(col.lerp(Color("5b4938"), 0.12 + 0.1 * sin(i * 2.07)))

	var center_index := points.size()
	points.push_back(Vector3(center.x, center.y, -0.01))
	colors.push_back(Color("675044"))
	var indices := PackedInt32Array()
	for i: int in range(cols):
		var next := (i + 1) % cols
		indices.append_array([center_index, i, next])
		for j: int in range(rows - 1):
			var a := j * cols + i
			var b := j * cols + next
			var c := b + cols
			var d := a + cols
			indices.append_array([a, d, c, a, c, b])

	k.mat(RUSS, 0.01, 0.97).raw(points, indices, 36.0, colors)

	var bottom := Vector3(center.x, center.y, 0.01)
	for i: int in range(cols):
		var a := points[(rows - 1) * cols + i]
		var b := points[(rows - 1) * cols + (i + 1) % cols]
		var c := Vector3(b.x, b.y, 0.01)
		var d := Vector3(a.x, a.y, 0.01)
		k.mat(Color("716b5d"), 0.01, 0.94)
		_face(k, a, b, c, d, Vector3(a.x, a.y, 0))
		_triangle(k, bottom, d, c, Z)


# Warnschilder -------------------------------------------------------------------

static func _schildbasis(k: MeshKit, col: Color) -> void:
	_b(k, EISEN, Vector3(0, 0, 0.005), Vector3(0.7, 0.5, 0.02), 0.008)
	_b(k, col, Vector3(0, 0, -0.004), Vector3(0.678, 0.478, 0.009), 0.004)
	for x: float in [-0.318, 0.318]:
		for y: float in [-0.217, 0.217]:
			_c(k, SILBER, Vector3(x, y, -0.009), F, 0.012, 0.012, 8, 0.001)


static func _zeichen(k: MeshKit, col: Color, poly: PackedVector2Array, z: float) -> void:
	k.mat(col, 0.04, 0.73)
	k.push(Vector3(0, 0, z)).extrude(poly, 0.0018, 0.0).pop()


static func _strich(k: MeshKit, col: Color, a: Vector2, b: Vector2, width: float, z: float) -> void:
	_holm(k, col, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), width, 0.0018, 0.0)


static func _schriftzug(k: MeshKit, points: PackedVector2Array, index: int) -> void:
	for i: int in range(points.size() - 1):
		var a := points[i]
		var b := points[i + 1]
		var p := Vector2(a.x * 0.009 + a.y * 0.0009, a.y * 0.011)
		var q := Vector2(b.x * 0.009 + b.y * 0.0009, b.y * 0.011)
		_strich(k, TINTE, p, q, 0.0042 + 0.0003 * sin(i + index), 0.002)


static func _auch_du(k: MeshKit) -> void:
	var text := "AUCH DU"
	for i: int in range(text.length()):
		var x := -0.168 + i * 0.05
		k.push(Vector3(x, 0.002 * sin(i * 3.8), 0), Vector3(0, 0, 3.3 * sin(i * 4.12)))
		match text[i]:
			"A":
				_schriftzug(k, PackedVector2Array([
					Vector2(0, 0), Vector2(1.9, 4), Vector2(4, 0)]), i)
				_schriftzug(k, PackedVector2Array([
					Vector2(0.8, 1.5), Vector2(3.3, 1.7)]), i)
			"U":
				_schriftzug(k, PackedVector2Array([
					Vector2(0, 4), Vector2(0.1, 0.9), Vector2(0.8, 0.1),
					Vector2(3, 0), Vector2(4, 0.8), Vector2(4, 4)]), i)
			"C":
				_schriftzug(k, PackedVector2Array([
					Vector2(4, 3.5), Vector2(2.6, 4), Vector2(0.7, 3.7),
					Vector2(0, 2.1), Vector2(0.6, 0.4), Vector2(2.7, 0),
					Vector2(4, 0.6)]), i)
			"H":
				_schriftzug(k, PackedVector2Array([Vector2(0, 4), Vector2(0, 0)]), i)
				_schriftzug(k, PackedVector2Array([Vector2(4, 4), Vector2(4, 0)]), i)
				_schriftzug(k, PackedVector2Array([Vector2(0, 2.1), Vector2(4, 1.9)]), i)
			"D":
				_schriftzug(k, PackedVector2Array([
					Vector2(0, 0), Vector2(0, 4), Vector2(2.6, 4),
					Vector2(4, 3.1), Vector2(4, 0.9), Vector2(2.7, 0),
					Vector2(0, 0)]), i)
		k.pop()


static func _feuerschild(k: MeshKit) -> void:
	_schildbasis(k, EMAIL)
	k.push(Vector3(0, 0.049, -0.009), Vector3(0, 180, 0))

	# Flammensymbol mit ausgesparter, heller Innenflamme.
	var flame := PackedVector2Array([
		Vector2(-0.026, -0.106), Vector2(-0.076, -0.081),
		Vector2(-0.097, -0.034), Vector2(-0.086, 0.016),
		Vector2(-0.052, 0.063), Vector2(-0.05, 0.019),
		Vector2(-0.023, 0.033), Vector2(-0.01, 0.111),
		Vector2(-0.033, 0.148), Vector2(0.025, 0.119),
		Vector2(0.061, 0.069), Vector2(0.067, 0.017),
		Vector2(0.098, 0.052), Vector2(0.102, -0.009),
		Vector2(0.085, -0.065), Vector2(0.048, -0.1)
	])
	_zeichen(k, TINTE, flame, 0.001)
	_zeichen(k, EMAIL, PackedVector2Array([
		Vector2(-0.029, -0.087), Vector2(-0.043, -0.051),
		Vector2(-0.014, -0.017), Vector2(0.002, 0.035),
		Vector2(0.032, -0.011), Vector2(0.044, -0.059),
		Vector2(0.021, -0.09)
	]), 0.0024)
	k.mat(ROT, 0.05, 0.62)
	k.push(Vector3(0, 0, 0.003))
	k.frame(MeshKit.ngon(0.177, 36), MeshKit.ngon(0.153, 36), 0.002)
	k.pop()
	_strich(k, ROT, Vector2(-0.119, 0.119), Vector2(0.119, -0.119), 0.026, 0.0046)
	k.pop()

	k.push(Vector3(0, -0.199, -0.011), Vector3(0, 180, -2.0))
	_auch_du(k)
	k.pop()


static func _schwereschild(k: MeshKit) -> void:
	_schildbasis(k, GELB)
	k.push(Vector3(0, 0, -0.009), Vector3(0, 180, 0))
	var arrow := PackedVector2Array([
		Vector2(-0.208, 0.162), Vector2(-0.139, 0.162),
		Vector2(-0.139, -0.043), Vector2(-0.081, -0.043),
		Vector2(-0.174, -0.166), Vector2(-0.267, -0.043),
		Vector2(-0.208, -0.043)
	])
	_zeichen(k, TINTE, arrow, 0.002)
	_c(k, TINTE, Vector3(0.132, -0.066, 0.002), Z, 0.036, 0.003, 14, 0.0)
	_strich(k, TINTE, Vector2(0.106, -0.026), Vector2(0.057, 0.06), 0.033, 0.002)
	_strich(k, TINTE, Vector2(0.103, -0.017), Vector2(0.039, -0.061), 0.021, 0.002)
	_strich(k, TINTE, Vector2(0.039, -0.061), Vector2(0.004, -0.109), 0.021, 0.002)
	_strich(k, TINTE, Vector2(0.108, -0.014), Vector2(0.188, 0.025), 0.021, 0.002)
	_strich(k, TINTE, Vector2(0.188, 0.025), Vector2(0.235, -0.009), 0.021, 0.002)
	_strich(k, TINTE, Vector2(0.057, 0.058), Vector2(0.008, 0.111), 0.026, 0.002)
	_strich(k, TINTE, Vector2(0.008, 0.111), Vector2(0.022, 0.179), 0.026, 0.002)
	_strich(k, TINTE, Vector2(0.057, 0.058), Vector2(0.124, 0.095), 0.026, 0.002)
	_strich(k, TINTE, Vector2(0.124, 0.095), Vector2(0.207, 0.124), 0.026, 0.002)
	for x: float in [0.155, 0.197, 0.239]:
		_strich(k, WEIN, Vector2(x, 0.168), Vector2(x + 0.011, 0.086), 0.006, 0.003)
	_strich(k, TINTE, Vector2(-0.265, -0.191), Vector2(0.267, -0.191), 0.016, 0.002)
	k.pop()


# Raum 3. Kranschiene ------------------------------------------------------------

# Durchgehendes Profil. Die Stirnflächen liegen bei x = +/-2 m.
# Laufebene auf dem unteren Flansch bei y = -0.113 m.
# Die beiden Rollenspuren liegen bei z = +/-0.156 m.
static func _kranschiene(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.1465, 0), Vector3(4.0, 0.067, 0.5), 0.0)
	_b(k, EISEN, Vector3(0, -0.033, 0), Vector3(4.0, 0.182, 0.054), 0.0)
	_b(k, STAHL, Vector3(0, 0.05, 0), Vector3(4.0, 0.047, 0.306), 0.0)

	for s: float in [-1.0, 1.0]:
		_b(k, SILBER, Vector3(0, -0.112, s * 0.156),
			Vector3(4.0, 0.012, 0.103), 0.0)
		_b(k, ORANGE, Vector3(0, -0.141, s * 0.247),
			Vector3(4.0, 0.027, 0.006), 0.0)

	for x: float in [-1.18, 1.18]:
		_b(k, EISEN, Vector3(x, 0.122, 0),
			Vector3(0.266, 0.116, 0.37), 0.009)
		_b(k, STAHL, Vector3(x, 0.157, 0),
			Vector3(0.415, 0.046, 0.475), 0.009)
		for s: float in [-1.0, 1.0]:
			_b(k, ORANGE, Vector3(x + s * 0.104, 0.099, 0),
				Vector3(0.057, 0.075, 0.398), 0.006)
			for t: float in [-1.0, 1.0]:
				_bolt(k, Vector3(x + s * 0.157, 0.134, t * 0.172), -Y, 0.018)
				_bolt(k, Vector3(x + s * 0.081, 0.098, t * 0.191), Z * t, 0.014)

	for i: int in range(8):
		var x := -1.79 + i * 0.5114
		for s: float in [-1.0, 1.0]:
			var triangle := PackedVector2Array([
				Vector2(-0.024, -0.112), Vector2(0.135, -0.112),
				Vector2(0.135, -0.085), Vector2(0.042, 0.02),
				Vector2(-0.024, 0.02)
			])
			k.push_x(Transform3D(Basis(Z * s, Y, -X * s), Vector3(x, 0, 0)))
			k.mat(STAHL, 0.61, 0.6).extrude(triangle, 0.022, 0.003)
			k.pop()

	for s: float in [-1.0, 1.0]:
		for x: float in [-1.84, 1.84]:
			_b(k, ROST, Vector3(x, -0.031, s * 0.032),
				Vector3(0.219, 0.124, 0.025), 0.005)
			for dx: float in [-0.065, 0.065]:
				_bolt(k, Vector3(x + dx, -0.031, s * 0.046), Z * s, 0.014)


# Laufkatze ----------------------------------------------------------------------

static func _kranrolle(k: MeshKit, x: float, side: float) -> void:
	var p := Vector3(x, 0.34, side * 0.156)
	k.push_dir(p, Z * side)
	k.mat(EISEN, 0.78, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(0.026, -0.063), Vector2(0.101, -0.063),
		Vector2(0.108, -0.057), Vector2(0.108, -0.044),
		Vector2(0.095, -0.036), Vector2(0.095, 0.038),
		Vector2(0.105, 0.046), Vector2(0.105, 0.058),
		Vector2(0.098, 0.064), Vector2(0.026, 0.064),
		Vector2(0.026, -0.063)
	]), 20)
	k.pop()
	_c(k, SILBER, Vector3(x, 0.34, side * 0.285), Z, 0.032, 0.327, 12, 0.004)
	_c(k, ORANGE, Vector3(x, 0.34, side * 0.397), Z, 0.069, 0.064, 14, 0.005)
	_c(k, EISEN, Vector3(x, 0.34, side * 0.434), Z, 0.028, 0.026, 6, 0.003)


static func _seiltrommel(k: MeshKit) -> void:
	var p := Vector3(-0.103, -0.193, 0)
	_c(k, EISEN, p, X, 0.147, 0.568, 20, 0.006)
	for s: float in [-1.0, 1.0]:
		_c(k, ORANGE, p + X * s * 0.275, X, 0.195, 0.029, 20, 0.004)
		_c(k, STAHL, p + X * s * 0.299, X, 0.084, 0.048, 14, 0.004)
		_c(k, SILBER, p + X * s * 0.33, X, 0.039, 0.045, 12, 0.003)

	var wire := PackedVector3Array()
	for i: int in range(241):
		var t := float(i) / 240.0
		var a := TAU * 15.0 * t
		wire.push_back(p + Vector3(lerpf(-0.244, 0.244, t),
			0.157 * cos(a), 0.157 * sin(a)))
	k.mat(Color("4a5353"), 0.75, 0.5).tube(wire, 0.014, 5)

	_b(k, EISEN, Vector3(-0.103, -0.384, -0.122),
		Vector3(0.412, 0.054, 0.083), 0.008)
	for x: float in [-0.223, 0.017]:
		_c(k, SILBER, Vector3(x, -0.401, -0.124), Z, 0.049, 0.107, 12, 0.004)


static func _laufkatze(k: MeshKit) -> void:
	# Montage zur Schiene mit vertikalem Mittelpunktversatz von -0.351 m.
	# Obere Rollen greifen beidseits des Steges über den unteren Flansch.
	_b(k, ORANGE, Vector3(0, 0.015, 0), Vector3(1.3, 0.154, 1.1), 0.034)
	_b(k, EISEN, Vector3(0, 0.098, 0), Vector3(1.196, 0.055, 0.953), 0.012)

	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(0, 0.229, s * 0.378),
			Vector3(1.127, 0.283, 0.047), 0.012)
		_b(k, ORANGE, Vector3(0, 0.177, s * 0.409),
			Vector3(1.164, 0.091, 0.041), 0.009)
		for x: float in [-0.431, 0.431]:
			_kranrolle(k, x, s)
			_b(k, EISEN, Vector3(x, 0.268, s * 0.391),
				Vector3(0.216, 0.233, 0.046), 0.012)
			for dx: float in [-0.072, 0.072]:
				_c(k, SILBER, Vector3(x + dx, 0.223, s * 0.423),
					Z, 0.014, 0.027, 6, 0.002)

		for x: float in [-0.521, -0.229, 0.229, 0.521]:
			_bolt(k, Vector3(x, 0.015, s * 0.54), Z * s, 0.017)
		for x: float in [-0.527, 0.527]:
			_b(k, GUMMI, Vector3(x, 0.017, s * 0.501),
				Vector3(0.137, 0.131, 0.091), 0.013)

	_seiltrommel(k)

	# Seitlich angeflanschter Hubmotor mit Rippen und Anschlusskasten.
	var motor := Vector3(0.414, -0.193, 0)
	_c(k, BLAU, motor, X, 0.146, 0.341, 18, 0.008)
	for i: int in range(11):
		var a := TAU * float(i) / 11.0
		k.push(motor, Vector3(rad_to_deg(a), 0, 0))
		_b(k, STAHL, Vector3(0, 0.146, 0), Vector3(0.267, 0.023, 0.019), 0.004)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_c(k, STAHL, motor + X * s * 0.151, X, 0.161, 0.037, 16, 0.004)
	_c(k, EISEN, motor + X * 0.177, X, 0.092, 0.027, 14, 0.004)
	_b(k, BLAU, Vector3(0.419, -0.144, -0.149),
		Vector3(0.194, 0.106, 0.089), 0.012)
	_rohr(k, GUMMI, PackedVector3Array([
		Vector3(0.478, -0.131, -0.189),
		Vector3(0.532, -0.125, -0.244),
		Vector3(0.522, -0.045, -0.312),
		Vector3(0.329, 0.018, -0.423)
	]), 0.013, 7, 3)

	_warnband(k, Vector3(-0.074, 0.003, -0.545), 0.688, 0.078, 7)
	_b(k, EISEN, Vector3(-0.42, -0.121, 0.212),
		Vector3(0.168, 0.15, 0.231), 0.015)
	_text(k, CREME, Vector3(-0.059, 0.006, 0.555), "K-3", 0.047)


# Greifspinne --------------------------------------------------------------------

static func _greiffinger(k: MeshKit, index: int) -> void:
	# Lokales +X weist vom Aufhängepunkt nach außen.
	var profile := PackedVector2Array([
		Vector2(0.172, 0.226), Vector2(0.293, 0.231),
		Vector2(0.439, 0.139), Vector2(0.608, -0.052),
		Vector2(0.755, -0.278), Vector2(0.8, -0.436),
		Vector2(0.772, -0.573), Vector2(0.685, -0.644),
		Vector2(0.584, -0.65), Vector2(0.619, -0.599),
		Vector2(0.667, -0.547), Vector2(0.688, -0.443),
		Vector2(0.654, -0.326), Vector2(0.509, -0.125),
		Vector2(0.361, 0.038), Vector2(0.242, 0.111),
		Vector2(0.172, 0.103)
	])
	k.mat(STAHL, 0.65, 0.52).extrude(profile, 0.133, 0.012, 28.0)

	var stripe := PackedVector2Array([
		Vector2(0.276, 0.187), Vector2(0.389, 0.119),
		Vector2(0.563, -0.079), Vector2(0.709, -0.303),
		Vector2(0.736, -0.418), Vector2(0.708, -0.42),
		Vector2(0.677, -0.316), Vector2(0.533, -0.101),
		Vector2(0.37, 0.082), Vector2(0.266, 0.148)
	])
	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE if index != 2 else ROST, 0.38, 0.61)
		k.push(Vector3(0, 0, s * 0.066)).extrude(stripe, 0.014, 0.002).pop()

	_c(k, EISEN, Vector3(0.231, 0.164, 0), Z, 0.093, 0.186, 16, 0.008)
	_c(k, SILBER, Vector3(0.231, 0.164, 0), Z, 0.053, 0.211, 14, 0.004)
	_c(k, EISEN, Vector3(0.231, 0.164, 0), Z, 0.025, 0.229, 6, 0.003)

	# Hydraulikzylinder und blanke Kolbenstange.
	var a := Vector3(0.162, 0.374, 0)
	var b := Vector3(0.545, -0.058, 0)
	var mid := a.lerp(b, 0.63)
	_stab(k, ORANGE, a, mid, 0.048, 12)
	_stab(k, BLANK, a.lerp(b, 0.56), b, 0.026, 12)
	_c(k, EISEN, mid, b - a, 0.053, 0.034, 12, 0.003)
	for p: Vector3 in [a, b]:
		_c(k, STAHL, p, Z, 0.054, 0.16, 12, 0.004)
		_c(k, SILBER, p, Z, 0.024, 0.18, 8, 0.002)

	# Gezahnter, auswechselbarer Backenschuh.
	for i: int in range(4):
		var p := Vector3(0.646 + 0.018 * i, -0.604 + 0.015 * i, 0)
		k.push(p, Vector3(0, 0, -29))
		_b(k, BLANK if i != 2 else ROST, Vector3.ZERO,
			Vector3(0.031, 0.031, 0.155), 0.004)
		k.pop()


static func _krangreifer(k: MeshKit) -> void:
	k.mat(ORANGE, 0.48, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.092), Vector2(0.202, 0.092),
		Vector2(0.248, 0.133), Vector2(0.251, 0.257),
		Vector2(0.208, 0.33), Vector2(0.139, 0.386),
		Vector2(0.094, 0.421), Vector2(0, 0.421)
	]), 20)
	_c(k, EISEN, Vector3(0, 0.247, 0), Y, 0.261, 0.047, 20, 0.006)
	_c(k, SILBER, Vector3(0, 0.41, 0), Y, 0.096, 0.088, 16, 0.006)
	_c(k, STAHL, Vector3(0, 0.461, 0), Y, 0.119, 0.047, 16, 0.005)
	k.mat(EISEN, 0.72, 0.48)
	k.push_dir(Vector3(0, 0.541, 0), Z).torus(0.083, 0.026, 20, 8).pop()

	for i: int in range(4):
		k.push(Vector3.ZERO, Vector3(0, i * 90.0, 0))
		_greiffinger(k, i)
		k.pop()

	for i: int in range(8):
		var a := TAU * float(i) / 8.0 + PI * 0.125
		_bolt(k, Vector3(cos(a) * 0.172, 0.105, sin(a) * 0.172), -Y, 0.015)


# Kranpult -----------------------------------------------------------------------

static func _kreuzhebel(k: MeshKit, p: Vector3, side: float) -> void:
	k.push(p)
	_b(k, EISEN, Vector3.ZERO, Vector3(0.228, 0.026, 0.222), 0.012)
	_c(k, STAHL, Vector3(0, 0.019, 0), Y, 0.094, 0.028, 16)
	k.mat(GUMMI, 0.02, 0.89)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.027), Vector2(0.081, 0.027),
		Vector2(0.086, 0.036), Vector2(0.059, 0.044),
		Vector2(0.074, 0.053), Vector2(0.047, 0.063),
		Vector2(0.059, 0.071), Vector2(0.034, 0.083),
		Vector2(0.039, 0.091), Vector2(0.025, 0.106),
		Vector2(0, 0.106)
	]), 14)
	var a := Vector3(0, 0.083, 0)
	var b := Vector3(side * 0.024, 0.204, -0.019)
	_stab(k, SILBER, a, b, 0.013, 10)
	_c(k, GUMMI, b, b - a, 0.032, 0.089, 12, 0.008)
	_c(k, ORANGE, b + (b - a).normalized() * 0.043,
		b - a, 0.023, 0.016, 10, 0.003)
	for s: float in [-1.0, 1.0]:
		_b(k, CREME, Vector3(s * 0.095, 0.015, 0), Vector3(0.018, 0.005, 0.005), 0.0)
		_b(k, CREME, Vector3(0, 0.015, s * 0.093), Vector3(0.005, 0.005, 0.018), 0.0)
	k.pop()


static func _kranpult(k: MeshKit) -> void:
	_b(k, EISEN, Vector3(0, -0.613, 0), Vector3(0.79, 0.074, 0.591), 0.018)
	_b(k, STAHL, Vector3(0, -0.57, 0), Vector3(0.653, 0.056, 0.476), 0.012)
	_b(k, GRUEN, Vector3(0, -0.206, 0.023), Vector3(0.49, 0.751, 0.375), 0.031)
	_b(k, EISEN, Vector3(0, -0.209, -0.17), Vector3(0.389, 0.566, 0.032), 0.012)
	_b(k, STAHL, Vector3(0, -0.203, -0.188), Vector3(0.354, 0.525, 0.023), 0.008)

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_bolt(k, Vector3(sx * 0.331, -0.576, sz * 0.225), Y, 0.019)
		for y: float in [-0.424, 0.017]:
			_bolt(k, Vector3(sx * 0.145, y, -0.201), F, 0.011)

	for i: int in range(5):
		_b(k, DUNKEL, Vector3(0, -0.385 + i * 0.034, -0.201),
			Vector3(0.235, 0.014, 0.009), 0.002)

	_b(k, ORANGE, Vector3(0, 0.138, 0), Vector3(1.1, 0.137, 0.7), 0.032)
	_b(k, EISEN, Vector3(0, 0.209, 0), Vector3(1.064, 0.037, 0.662), 0.013)
	_b(k, STAHL, Vector3(0, 0.229, -0.036), Vector3(1.018, 0.024, 0.548), 0.007)

	for s: float in [-1.0, 1.0]:
		_kreuzhebel(k, Vector3(s * 0.331, 0.236, -0.078), s)
		var x := s * 0.094
		_c(k, EISEN, Vector3(x, 0.247, -0.063), Y, 0.057, 0.026, 14)
		_c(k, GRUEN if s > 0.0 else ORANGE, Vector3(x, 0.264, -0.063),
			Y, 0.043, 0.033, 14, 0.005)
		_b(k, CREME, Vector3(x, 0.245, -0.173), Vector3(0.16, 0.012, 0.054), 0.004)
		k.mat(TINTE, 0.02, 0.73)
		k.push(Vector3(x, 0.253, -0.173), Vector3(-90, 180, 0))
		k.label("HEBEN" if s > 0.0 else "SENKEN", 0.026)
		k.pop()

	# Nach hinten geneigte, stromlose Anzeige.
	k.push(Vector3(0, 0.428, 0.201), Vector3(-12, 0, 0))
	_b(k, GRUEN, Vector3.ZERO, Vector3(0.688, 0.394, 0.171), 0.023)
	_frame(k, EISEN, Vector3(0, 0.018, -0.087),
		0.612, 0.288, 0.538, 0.219, 0.038, 0.024)
	_b(k, Color("192d2e"), Vector3(0, 0.018, -0.092),
		Vector3(0.56, 0.242, 0.017), 0.008)
	for x: float in [-0.288, 0.288]:
		for y: float in [-0.108, 0.141]:
			_c(k, SILBER, Vector3(x, y, -0.105), Z, 0.01, 0.014, 6, 0.001)
	_text(k, CREME, Vector3(0, -0.149, -0.092), "HBS K-3", 0.033)
	k.pop()

	_c(k, GELB, Vector3(-0.459, 0.245, 0.188), Y, 0.058, 0.024, 14)
	_c(k, ROT, Vector3(-0.459, 0.279, 0.188), Y, 0.044, 0.061, 14, 0.006)


# Leeres Batteriefach ------------------------------------------------------------

static func _kernfach(k: MeshKit) -> void:
	# Vorläufige lichte Aufnahme 0.62 x 0.62 x 0.40 m.
	# Die Kontaktfedern stehen im leeren Zustand nach innen vor.
	var iw := 0.62
	var ih := 0.62
	var cy := -0.045

	_b(k, EISEN, Vector3(0, 0, 0.216), Vector3(0.8, 0.9, 0.068), 0.016)
	_b(k, DUNKEL, Vector3(0, cy, 0.174), Vector3(0.689, 0.703, 0.034), 0.011)

	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.355, 0, -0.008),
			Vector3(0.09, 0.875, 0.462), 0.014)
		_b(k, ORANGE, Vector3(s * 0.363, cy, -0.228),
			Vector3(0.046, 0.679, 0.034), 0.006)
		_b(k, GUMMI, Vector3(s * (iw * 0.5 + 0.006), cy, -0.026),
			Vector3(0.012, ih - 0.055, 0.354), 0.003)
		_b(k, SILBER, Vector3(s * 0.335, cy, -0.235),
			Vector3(0.021, 0.636, 0.026), 0.004)

		for y: float in [-0.389, 0.384]:
			_bolt(k, Vector3(s * 0.354, y, -0.239), F, 0.014)

		for y: float in [-0.185, 0.088]:
			var path := PackedVector3Array([
				Vector3(s * 0.315, y - 0.069, 0.072),
				Vector3(s * 0.299, y - 0.041, 0.043),
				Vector3(s * 0.292, y, 0.016),
				Vector3(s * 0.304, y + 0.046, -0.012),
				Vector3(s * 0.314, y + 0.068, -0.025)
			])
			k.mat(MESSING, 0.78, 0.42).tube(path, 0.009, 7)

	_b(k, STAHL, Vector3(0, -0.4025, -0.004),
		Vector3(0.718, 0.095, 0.46), 0.012)
	_b(k, GRUEN, Vector3(0, 0.3575, -0.004),
		Vector3(0.718, 0.185, 0.46), 0.012)
	_b(k, GUMMI, Vector3(0, -0.35, -0.041),
		Vector3(0.602, 0.012, 0.361), 0.004)

	# Anschlussblock mit getrennten, berührungsgeschützten Polen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.146
		_b(k, GUMMI, Vector3(x, cy, 0.143), Vector3(0.188, 0.263, 0.057), 0.014)
		_c(k, ROT if s < 0.0 else BLAU, Vector3(x, cy, 0.111),
			F, 0.075, 0.039, 16, 0.005)
		_c(k, MESSING, Vector3(x, cy, 0.091), F, 0.049, 0.036, 14, 0.004)
		_c(k, KUPFER, Vector3(x, cy, 0.066), F, 0.026, 0.032, 12, 0.003)
		_b(k, CREME, Vector3(x, cy + 0.103, 0.109), Vector3(0.055, 0.008, 0.009), 0.001)
		if s < 0.0:
			_b(k, CREME, Vector3(x, cy + 0.103, 0.106), Vector3(0.008, 0.055, 0.009), 0.001)

	# Leermeldung
	_b(k, EISEN, Vector3(0, 0.355, -0.233), Vector3(0.532, 0.105, 0.029), 0.008)
	_text(k, CREME, Vector3(0.047, 0.355, -0.25), "AKKU", 0.052)
	_c(k, GUMMI, Vector3(-0.193, 0.355, -0.238), F, 0.037, 0.022, 14)
	k.mat(Color("ec4936"), 0.02, 0.25, 0.85)
	k.push_dir(Vector3(-0.193, 0.355, -0.246), F).cyl(0.027, 0.008, 14, 0.002).pop()


# Containerkufe ------------------------------------------------------------------

static func _zurroese(k: MeshKit, x: float, side: float) -> void:
	var z := side * 0.119
	_b(k, EISEN, Vector3(x, -0.014, z), Vector3(0.193, 0.16, 0.034), 0.009)
	k.mat(SILBER, 0.75, 0.44)
	k.push(Vector3(x, -0.031, side * 0.135), Vector3(90, 0, 0))
	k.torus(0.063, 0.014, 16, 6).pop()
	_c(k, ROST, Vector3(x, 0.029, side * 0.132), X, 0.018, 0.156, 10, 0.002)
	for s: float in [-1.0, 1.0]:
		_c(k, BLANK, Vector3(x + s * 0.068, 0.027, side * 0.134),
			Z, 0.012, 0.029, 6, 0.002)


static func _containerkufe(k: MeshKit) -> void:
	# Oberseite bei +0.225, Boden bei -0.225.
	var profile := PackedVector2Array([
		Vector2(-1.2, 0.137), Vector2(-1.144, 0.204),
		Vector2(1.146, 0.204), Vector2(1.2, 0.132),
		Vector2(1.2, -0.112), Vector2(1.083, -0.205),
		Vector2(-1.079, -0.205), Vector2(-1.2, -0.109)
	])
	k.mat(STAHL, 0.62, 0.57).extrude(profile, 0.112, 0.009)
	_b(k, EISEN, Vector3(0, 0.195, 0), Vector3(2.335, 0.06, 0.3), 0.007)
	_b(k, EISEN, Vector3(0, -0.195, 0), Vector3(2.192, 0.06, 0.268), 0.009)
	_b(k, SILBER, Vector3(0, -0.209, 0), Vector3(2.127, 0.03, 0.28), 0.005)

	for i: int in range(7):
		var x := -0.973 + i * 0.3243
		_b(k, STAHL, Vector3(x, 0, 0), Vector3(0.043, 0.348, 0.252), 0.005)
		for s: float in [-1.0, 1.0]:
			_c(k, SILBER, Vector3(x, 0.124, s * 0.12), Z, 0.014, 0.028, 6, 0.002)

	for s: float in [-1.0, 1.0]:
		for x: float in [-0.809, 0.809]:
			_zurroese(k, x, s)
		for x: float in [-1.078, 1.078]:
			_b(k, ORANGE, Vector3(x, 0.131, s * 0.08),
				Vector3(0.147, 0.059, 0.067), 0.006)
			_bolt(k, Vector3(x, 0.13, s * 0.114), Z * s, 0.015)

	_b(k, ROST, Vector3(0, 0, -0.061), Vector3(0.263, 0.163, 0.022), 0.006)
	_text(k, CREME, Vector3(0, 0, -0.075), "45", 0.091)


# Zerrissenes Ladungsnetz --------------------------------------------------------

static func _netzpunkt(i: int, j: int) -> Vector3:
	var x := -1.022 + float(i) * 0.2044
	var y := -0.802 + float(j) * 0.2005
	var u := float(i) / 10.0
	var v := float(j) / 8.0
	var sag := sin(PI * u) * sin(PI * v)
	var dx := x - 0.291
	var dy := y + 0.038
	var r := sqrt(dx * dx + dy * dy)
	var tear := exp(-7.0 * r * r)
	x += 0.039 * sag * sin(j * 1.47) + 0.062 * tear * signf(dx)
	y -= 0.054 * sag + 0.035 * tear
	var z := 0.029 * sin(PI * u) * sin(PI * v)
	z += 0.008 * sin(i * 3.37 + j * 1.62)
	return Vector3(x, y, z)


static func _netzloch(i: int, j: int) -> bool:
	return (i == 6 and j >= 3 and j <= 5) or (i == 7 and j >= 3 and j <= 4)


static func _netzseil(k: MeshKit, a: Vector3, b: Vector3, col: Color, salt: int) -> void:
	var mid := (a + b) * 0.5
	mid.y -= 0.006 + 0.004 * sin(salt * 2.37)
	mid.z += 0.004 * cos(salt * 1.19)
	k.mat(col, 0.015, 0.91)
	k.tube(PackedVector3Array([a, mid, b]), 0.009, 6, false)


static func _fransen(k: MeshKit, start: Vector3, direction: Vector3, salt: int) -> void:
	var d := direction.normalized()
	var tip := start + d * (0.057 + 0.039 * absf(sin(salt * 1.43)))
	tip.y -= 0.041
	tip.z += 0.011 * sin(salt * 2.77)
	_rohr(k, TAUWERK, PackedVector3Array([
		start,
		start.lerp(tip, 0.48) + Vector3(0, 0.008, 0.004),
		tip
	]), 0.009, 6, 2)
	for i: int in range(3):
		var end := tip + d * (0.022 + 0.009 * i)
		end.x += 0.009 * sin(i * 2.1 + salt)
		end.y -= 0.012 * i
		end.z += 0.005 * (i - 1)
		k.mat(Color("c3a979"), 0.0, 0.94)
		k.tube(PackedVector3Array([tip, end]), 0.0024, 5)


static func _netzhaken(k: MeshKit, p: Vector3, angle: float) -> void:
	k.push(p, Vector3(0, 0, angle))
	_b(k, EISEN, Vector3(0, 0.041, 0.009), Vector3(0.081, 0.069, 0.047), 0.007)
	_c(k, SILBER, Vector3(0, 0.048, -0.015), F, 0.016, 0.032, 8, 0.002)
	var hook := PackedVector3Array([
		Vector3(0, 0.05, -0.017),
		Vector3(0, 0.009, -0.026),
		Vector3(-0.012, -0.018, -0.03),
		Vector3(-0.039, -0.024, -0.026),
		Vector3(-0.054, -0.011, -0.015),
		Vector3(-0.051, 0.015, -0.009)
	])
	_rohr(k, ROST, hook, 0.011, 7, 3)
	k.pop()


static func _ladungsnetz(k: MeshKit) -> void:
	# Verknotete Maschen. Im Riss fehlen die jeweiligen Verbindungen wirklich.
	for j: int in range(9):
		for i: int in range(11):
			if _netzloch(i, j):
				continue
			var p := _netzpunkt(i, j)
			if i < 10:
				var right := _netzpunkt(i + 1, j)
				if _netzloch(i + 1, j):
					_fransen(k, p, right - p, i + j * 11)
				else:
					_netzseil(k, p, right, TAUWERK, i + 13 * j)
			if j < 8:
				var up := _netzpunkt(i, j + 1)
				if _netzloch(i, j + 1):
					_fransen(k, p, up - p, i * 19 + j)
				else:
					_netzseil(k, p, up, Color("92784f"), i * 17 + j)
			if i > 0 and _netzloch(i - 1, j):
				_fransen(k, p, _netzpunkt(i - 1, j) - p, i * 5 + j)
			if j > 0 and _netzloch(i, j - 1):
				_fransen(k, p, _netzpunkt(i, j - 1) - p, i * 3 + j)

			k.mat(TAUWERK, 0.01, 0.91)
			k.push(p, Vector3(0, 0, 32.0 + 13.0 * sin(i + j)))
			k.ellipsoid(Vector3(0.018, 0.014, 0.013), 6, 4).pop()

	# Umlaufendes stärkeres Seil und vier obere Anschlaghaken.
	for j: int in [0, 8]:
		var row := PackedVector3Array()
		for i: int in range(11):
			row.push_back(_netzpunkt(i, j))
		k.mat(Color("786141"), 0.02, 0.92).tube(row, 0.016, 7)

	for i: int in [0, 10]:
		var column := PackedVector3Array()
		for j: int in range(9):
			column.push_back(_netzpunkt(i, j))
		k.mat(Color("786141"), 0.02, 0.92).tube(column, 0.016, 7)

	for i: int in [0, 3, 7, 10]:
		var p := _netzpunkt(i, 8)
		_netzhaken(k, Vector3(p.x, 0.824, 0), 0.0)
		_stab(k, TAUWERK, p, Vector3(p.x, 0.838, -0.016), 0.011, 6)

	for i: int in [0, 10]:
		var p := _netzpunkt(i, 0)
		_netzhaken(k, Vector3(p.x, -0.824, 0), 180.0)
		_stab(k, TAUWERK, p, Vector3(p.x, -0.845, -0.016), 0.011, 6)

	# Kurzer orangefarbener Reparaturgurt, der noch zwei Maschen hält.
	var a := _netzpunkt(4, 2)
	var b := _netzpunkt(5, 3)
	_holm(k, ORANGE, a - Z * 0.016, b - Z * 0.016, 0.035, 0.014, 0.003)
	_b(k, EISEN, (a + b) * 0.5 - Z * 0.026,
		Vector3(0.049, 0.054, 0.019), 0.004)

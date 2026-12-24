extends RefCounted

const HUELLE := Color("a3a39a")
const GRAU := Color("8d8f89")
const STAHL := Color("5d7480")
const EISEN := Color("394852")
const DUNKEL := Color("303b40")
const ROST := Color("7a5038")
const OXID := Color("593d30")
const BLANK := Color("c3c6bf")
const SILBER := Color("9da6a5")
const GUMMI := Color("191e20")
const ORANGE := Color("ea7a26")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"wr_kupplung",
		"wr_traegerende_a",
		"wr_traegerende_b",
		"wr_spantbruch",
		"wr_blechfetzen_a",
		"wr_blechfetzen_b",
		"wr_blechfetzen_c"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"wr_kupplung": _kupplung(k)
		"wr_traegerende_a": _traegerende_a(k)
		"wr_traegerende_b": _traegerende_b(k)
		"wr_spantbruch": _spantbruch(k)
		"wr_blechfetzen_a": _blechfetzen_a(k)
		"wr_blechfetzen_b": _blechfetzen_b(k)
		"wr_blechfetzen_c": _blechfetzen_c(k)
	return k.recenter()


static func _box(k: MeshKit, c: Color, p: Vector3, size: Vector3, b := 0.006) -> void:
	k.mat(c, 0.48, 0.61).box(size, b, p)


static func _cyl(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, h: float, sides := 12, b := 0.003) -> void:
	k.mat(c, 0.65, 0.48).push_dir(p, axis).cyl(r, h, sides, b).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, r: float) -> void:
	k.mat(SILBER, 0.84, 0.37).bolt(p - axis * r * 0.29, axis, r)


static func _face(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.000000000001:
		n = hint
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge), k.vert(d, n, edge))


# Zwei gleich aufgeteilte Oberflächen mit geschlossenen Randstreifen.
# Die erste Lage liegt jeweils auf der Seite der angegebenen Normalen.
static func _haut(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array, cols: int, rows: int, paint: Color, inside: Color, seed: int, closed := false) -> void:
	var spans := cols if closed else cols - 1
	for j: int in rows - 1:
		for i: int in spans:
			var ni := (i + 1) % cols
			var q := j * cols + i
			var r := j * cols + ni
			var s := r + cols
			var t := q + cols
			var normal := (a[q] - b[q]) + (a[r] - b[r]) + (a[s] - b[s]) + (a[t] - b[t])
			var outer := paint
			var inner := inside
			if j == rows - 2:
				if (i * 13 + seed) % 7 < 2:
					outer = ROST
				if (i * 7 + seed) % 5 == 1:
					inner = OXID
			elif j == rows - 3 and (i * 17 + seed) % 13 == 3:
				outer = ROST
			k.mat(outer, 0.46, 0.62)
			_face(k, a[q], a[r], a[s], a[t], normal)
			k.mat(inner, 0.51, 0.66)
			_face(k, b[q], b[t], b[s], b[r], -normal)
	for i: int in spans:
		var ni := (i + 1) % cols
		var last := (rows - 1) * cols
		var f0 := i + last
		var f1 := ni + last
		var start_hint := (a[i] + a[ni]) - (a[i + cols] + a[ni + cols])
		var end_hint := (a[f0] + a[f1]) - (a[f0 - cols] + a[f1 - cols])
		k.mat(EISEN, 0.65, 0.49)
		_face(k, a[i], b[i], b[ni], a[ni], start_hint, 0.55)
		var fresh := (i * 11 + seed) % 9
		if fresh == 0 or fresh == 4:
			k.mat(ROST, 0.29, 0.86)
		elif fresh == 3:
			k.mat(SILBER, 0.84, 0.42)
		else:
			k.mat(BLANK, 0.91, 0.31)
		_face(k, a[f0], a[f1], b[f1], b[f0], end_hint, 1.0)
	if closed:
		return
	for j: int in rows - 1:
		for side: int in 2:
			var i := 0 if side == 0 else cols - 1
			var offset := 1 if side == 0 else -1
			var q := j * cols + i
			var r := q + cols
			var hint := a[q] + a[r] - a[q + offset] - a[r + offset]
			var edge_color := EISEN
			if j == rows - 2:
				edge_color = BLANK
			elif (j * 7 + side + seed) % 9 < 2:
				edge_color = ROST
			k.mat(edge_color, 0.62, 0.56)
			_face(k, a[q], a[r], b[r], b[q], hint, 0.65)


static func _achteck(half: float, cut: float) -> PackedVector2Array:
	var a := half - cut
	return PackedVector2Array([
		Vector2(half, a), Vector2(a, half),
		Vector2(-a, half), Vector2(-half, a),
		Vector2(-half, -a), Vector2(-a, -half),
		Vector2(a, -half), Vector2(half, -a)
	])


# Acht Punkte auch am rechtwinkligen Innenrand.
# Die zusätzlichen Punkte unterteilen die geraden Seiten.
static func _innen(half: float, step: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(half, half), Vector2(half - step, half),
		Vector2(-half, half), Vector2(-half, half - step),
		Vector2(-half, -half), Vector2(-half + step, -half),
		Vector2(half, -half), Vector2(half, -half + step)
	])


static func _kupplung(k: MeshKit) -> void:
	var outer := _achteck(1.748, 0.225)
	var bore := _innen(1.45, 0.063)
	# Die Dichtung sitzt unter den beiden Flanschschultern.
	k.mat(GUMMI, 0.04, 0.91)
	k.frame(_achteck(1.704, 0.207), _innen(1.466, 0.052), 0.144)
	k.mat(Color("292e2d"), 0.08, 0.83)
	k.frame(_achteck(1.722, 0.211), _innen(1.655, 0.039), 0.046)
	for sign_z: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, sign_z * 0.131))
		k.mat(STAHL, 0.55, 0.55).frame(outer, bore, 0.15)
		k.pop()
		k.push(Vector3(0, 0, sign_z * 0.202))
		k.mat(GRAU if sign_z < 0.0 else HUELLE, 0.48, 0.61)
		k.frame(_achteck(1.709, 0.213), _innen(1.473, 0.057), 0.036)
		k.pop()
		k.push(Vector3(0, 0, sign_z * 0.215))
		k.mat(EISEN, 0.72, 0.46)
		k.frame(_achteck(1.545, 0.066), _innen(1.464, 0.041), 0.034)
		k.pop()
	for side: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		# Zwei Spannklauen je Seite, mit durchlaufender Zugspindel.
		for sx: float in [-1.0, 1.0]:
			var x := sx * 0.875
			_box(k, EISEN, Vector3(x, 1.748, 0), Vector3(0.247, 0.085, 0.336), 0.015)
			_box(k, ORANGE, Vector3(x, 1.758, 0), Vector3(0.152, 0.084, 0.394), 0.015)
			_box(k, DUNKEL, Vector3(x, 1.785, 0), Vector3(0.064, 0.03, 0.225), 0.006)
			for sz: float in [-1.0, 1.0]:
				var claw := PackedVector2Array([
					Vector2(-0.109, 1.747), Vector2(-0.102, 1.641),
					Vector2(-0.057, 1.577), Vector2(0.057, 1.577),
					Vector2(0.102, 1.641), Vector2(0.109, 1.747),
					Vector2(0.071, 1.791), Vector2(-0.071, 1.791)
				])
				k.push(Vector3(x, 0, sz * 0.205))
				k.mat(ORANGE, 0.37, 0.62).extrude(claw, 0.061, 0.008)
				k.pop()
				_cyl(k, EISEN, Vector3(x, 1.654, sz * 0.232), Z, 0.057, 0.022, 12, 0.003)
				_cyl(k, SILBER, Vector3(x, 1.654, sz * 0.239), Z, 0.039, 0.022, 6, 0.003)
			_cyl(k, OXID if side == 2 and sx < 0.0 else SILBER, Vector3(x, 1.767, 0), X, 0.036, 0.277, 10, 0.003)
		for sz: float in [-1.0, 1.0]:
			# Eingelassene Warnkante mit schrägen, massiven Farbstegen.
			_box(k, DUNKEL, Vector3(0, 1.628, sz * 0.216), Vector3(0.849, 0.107, 0.033), 0.006)
			for j: int in 5:
				if side == 1 and j == 3 and sz < 0.0:
					continue
				var x := (j - 2) * 0.154
				k.push(Vector3(x, 1.628, sz * 0.222))
				k.mat(ORANGE, 0.26, 0.68)
				k.extrude(PackedVector2Array([
					Vector2(-0.065, -0.046), Vector2(0.006, -0.046),
					Vector2(0.065, 0.046), Vector2(-0.006, 0.046)
				]), 0.033, 0.002)
				k.pop()
			for sx: float in [-1.0, 1.0]:
				for xx: float in [0.555, 1.266]:
					var p := Vector3(sx * xx, 1.604, sz * 0.22)
					if xx > 1.0 and ((side == 1 and sx > 0.0) or (side == 3 and sx < 0.0)):
						_cyl(k, ROST, p - Z * sz * 0.005, Z, 0.061, 0.032, 10, 0.003)
					_bolt(k, p + Z * sz * 0.003, Z * sz, 0.031)
		# Laschen auf den abgeschrägten Ecken.
		k.push(Vector3(1.622, 1.622, 0), Vector3(0, 0, -45))
		_box(k, ROST if side == 2 else STAHL, Vector3.ZERO, Vector3(0.213, 0.071, 0.35), 0.011)
		_box(k, EISEN, Vector3(0, 0.024, 0), Vector3(0.105, 0.052, 0.165), 0.008)
		k.pop()
		k.pop()


# Kantiges Hohlprofil mit vier kleinen Längsfasen.
# Die Zwischenpunkte liefern voneinander unabhängige Bruchzähne.
static func _profil(hx: float, hy: float, bevel: float) -> PackedVector2Array:
	var corners := PackedVector2Array([
		Vector2(hx, hy - bevel), Vector2(hx - bevel, hy),
		Vector2(-hx + bevel, hy), Vector2(-hx, hy - bevel),
		Vector2(-hx, -hy + bevel), Vector2(-hx + bevel, -hy),
		Vector2(hx - bevel, -hy), Vector2(hx, -hy + bevel)
	])
	var result := PackedVector2Array()
	for i: int in 8:
		var a := corners[i]
		var b := corners[(i + 1) % 8]
		result.push_back(a)
		if i % 2 == 1:
			for u: float in [0.19, 0.39, 0.57, 0.81]:
				result.push_back(a.lerp(b, u))
	return result


static func _traeger(k: MeshKit, short_piece: bool) -> void:
	var outer := _profil(0.10, 0.11, 0.012)
	var inner := _profil(0.065, 0.075, 0.007)
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var rows := 19
	var half := 0.8 if short_piece else 1.1
	var teeth := PackedFloat32Array([
		0.113, 0.125, 0.064, 0.174, 0.028, 0.092,
		0.155, 0.141, 0.055, 0.0, 0.123, 0.079,
		0.193, 0.17, 0.102, 0.036, 0.145, 0.075,
		0.121, 0.137, 0.052, 0.166, 0.082, 0.025
	])
	for j: int in rows:
		var t := float(j) / float(rows - 1)
		var bend := clampf((t - 0.28) / 0.72, 0.0, 1.0)
		var center := Vector2.ZERO
		var angle := 0.0
		if short_piece:
			var knee := smoothstep(0.36, 0.64, t)
			var tail := smoothstep(0.62, 0.94, t)
			center = Vector2(-0.19 * knee - 0.10 * tail, -0.065 * knee - 0.135 * tail)
			angle = deg_to_rad(54.0 * knee + 36.0 * tail)
		else:
			var curve := bend * bend * (2.0 - bend)
			center = Vector2(0.25, 0.24) * curve
		for i: int in outer.size():
			var off := teeth[(i + (7 if short_piece else 0)) % teeth.size()]
			var z := half - (2.0 * half - 0.24) * t
			if j == rows - 1:
				z = -half + off
			elif j == rows - 2:
				z = -half + 0.245 + off * 0.23
			var po := outer[i].rotated(angle) + center
			var pi := inner[i].rotated(angle) + center
			a.push_back(Vector3(po.x, po.y, z))
			b.push_back(Vector3(pi.x, pi.y, z))
	_haut(k, a, b, outer.size(), rows, STAHL, DUNKEL, 6 if short_piece else 2, true)


# Geschlossene dreieckige Anschlussrippen.
# Ihre Außenkanten bilden das Gegenmaß zur verbogenen Trägerspitze.
static func _anschluss(k: MeshKit, short_piece: bool) -> void:
	var s := 1.0 if short_piece else -1.0
	var hx := 0.4 if short_piece else 0.35
	var hy := 0.3 if short_piece else 0.35
	var half := 0.8 if short_piece else 1.1
	var z := half - 0.245
	_box(k, EISEN, Vector3(0, 0, z), Vector3(0.245, 0.258, 0.121), 0.012)
	_box(k, STAHL, Vector3(0, 0, z + 0.051), Vector3(0.264, 0.277, 0.039), 0.006)
	var rib_x := PackedVector2Array([
		Vector2(0.079, half - 0.144),
		Vector2(hx, half - 0.144),
		Vector2(hx, half - 0.214),
		Vector2(0.155, half - 0.416),
		Vector2(0.079, half - 0.435)
	])
	var rib_y := PackedVector2Array([
		Vector2(0.092, half - 0.159),
		Vector2(hy, half - 0.159),
		Vector2(hy, half - 0.226),
		Vector2(0.155, half - 0.398),
		Vector2(0.092, half - 0.408)
	])
	# Lokales XY wird in die XZ- bzw. YZ-Ebene gelegt.
	k.push_x(Transform3D(Basis(X * s, Z, -Y * s), Vector3(0, 0.012, 0)))
	k.mat(STAHL, 0.55, 0.56).extrude(rib_x, 0.052, 0.006)
	k.pop()
	k.push_x(Transform3D(Basis(Y * s, Z, X * s), Vector3(-0.014, 0, 0)))
	k.mat(GRAU, 0.48, 0.62).extrude(rib_y, 0.046, 0.005)
	k.pop()
	_box(k, STAHL, Vector3(s * (hx - 0.046), 0.012, half - 0.171), Vector3(0.092, 0.144, 0.058), 0.007)
	_box(k, STAHL, Vector3(-0.014, s * (hy - 0.044), half - 0.186), Vector3(0.138, 0.088, 0.061), 0.007)
	_bolt(k, Vector3(s * (hx - 0.048), 0.012, half - 0.143), Z, 0.024)
	_bolt(k, Vector3(-0.014, s * (hy - 0.045), half - 0.156), Z, 0.023)
	for d: float in [-1.0, 1.0]:
		_bolt(k, Vector3(d * 0.122, -s * 0.046, z), X * d, 0.019)
	# Rostige Schweißnaht am Ansatz der Anschlussrippe.
	k.mat(ROST, 0.31, 0.81)
	k.tube(PackedVector3Array([
		Vector3(s * 0.103, 0.037, half - 0.363),
		Vector3(s * 0.108, 0.036, half - 0.332),
		Vector3(s * 0.115, 0.035, half - 0.294),
		Vector3(s * 0.146, 0.035, half - 0.265)
	]), 0.009, 7)


static func _traegerende_a(k: MeshKit) -> void:
	_traeger(k, false)
	_anschluss(k, false)
	# Noch gerade sitzende Verbindungsmanschette.
	_box(k, EISEN, Vector3(0, 0, 0.632), Vector3(0.223, 0.244, 0.075), 0.009)
	_box(k, GRAU, Vector3(0, 0, 0.638), Vector3(0.235, 0.255, 0.039), 0.006)
	for s: float in [-1.0, 1.0]:
		_bolt(k, Vector3(s * 0.116, 0, 0.638), X * s, 0.017)


static func _traegerende_b(k: MeshKit) -> void:
	_traeger(k, true)
	_anschluss(k, true)
	# Abgelöster Deckstreifen, am geraden Abschnitt noch verschraubt.
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var path := PackedVector3Array([
		Vector3(0.094, -0.019, 0.382),
		Vector3(0.102, -0.022, 0.292),
		Vector3(0.117, -0.027, 0.197),
		Vector3(0.142, -0.042, 0.106),
		Vector3(0.163, -0.067, 0.016),
		Vector3(0.174, -0.106, -0.076),
		Vector3(0.171, -0.158, -0.159),
		Vector3(0.15, -0.213, -0.229),
		Vector3(0.119, -0.243, -0.278)
	])
	for j: int in path.size():
		var u := float(j) / float(path.size() - 1)
		var width := Vector3(0, cos(u * 0.87), -sin(u * 0.87))
		var normal := Vector3(cos(u * 0.63), -sin(u * 0.63) * sin(u * 0.87), -sin(u * 0.63) * cos(u * 0.87))
		for i: int in 7:
			var v := float(i) / 6.0 - 0.5
			var p := path[j] + width * v * (0.117 - 0.035 * u)
			if j == path.size() - 1:
				p.z += 0.011 * float((i * 5 + 2) % 4)
			a.push_back(p + normal * 0.017)
			b.push_back(p - normal * 0.017)
	_haut(k, a, b, 7, path.size(), GRAU, EISEN, 3)
	_bolt(k, Vector3(0.113, -0.019, 0.35), X, 0.018)
	_bolt(k, Vector3(0.117, -0.02, 0.295), X, 0.016)


# Der Steg und die beiden Gurte folgen derselben Biegelinie.
# An der Bruchstelle erhalten alle drei eigene Abrisskonturen.
static func _spantteil(k: MeshKit, part: int) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var rows := 15
	var cols := 15
	var teeth := PackedFloat32Array([
		0.083, 0.146, 0.053, 0.106, 0.0,
		0.122, 0.067, 0.201, 0.113, 0.041,
		0.092, 0.165, 0.061, 0.119, 0.074
	])
	for j: int in rows:
		var t := float(j) / float(rows - 1)
		var z := 0.9 - 1.53 * t
		var bend := clampf((t - 0.34) / 0.66, 0.0, 1.0)
		var rise := 0.30 * bend * bend * (2.0 - bend)
		for i: int in cols:
			var u := float(i) / float(cols - 1)
			var zz := z
			var tooth := teeth[(i + 4 * part) % cols]
			if j == rows - 1:
				zz = -0.9 + tooth
			elif j == rows - 2:
				zz = -0.9 + 0.252 + tooth * 0.19
			if part == 0:
				var y := lerpf(-0.258, 0.258, u) + rise
				a.push_back(Vector3(0.026, y, zz))
				b.push_back(Vector3(-0.026, y, zz))
			else:
				var sign_y := 1.0 if part == 1 else -1.0
				var x := lerpf(-0.2, 0.2, u)
				var y := sign_y * 0.275 + rise
				a.push_back(Vector3(x, y + sign_y * 0.025, zz))
				b.push_back(Vector3(x, y - sign_y * 0.025, zz))
	_haut(k, a, b, cols, rows, STAHL, EISEN if part == 0 else STAHL, 3 + part)


static func _bolzenloch(k: MeshKit, p: Vector3, axis: Vector3) -> void:
	# Rostiger Sitz mit einem zurückliegenden, dunklen Lochgrund.
	k.push_dir(p, axis)
	k.mat(ROST, 0.39, 0.79)
	k.lathe(PackedVector2Array([
		Vector2(0.074, -0.017),
		Vector2(0.074, 0.009),
		Vector2(0.066, 0.016),
		Vector2(0.048, 0.016),
		Vector2(0.042, 0.009),
		Vector2(0.042, -0.017),
		Vector2(0.074, -0.017)
	]), 16, 29.0)
	_cyl(k, GUMMI, Vector3(0, -0.009, 0), Y, 0.045, 0.031, 16, 0.002)
	k.pop()


static func _spantbruch(k: MeshKit) -> void:
	for part: int in 3:
		_spantteil(k, part)
	# Seitlich überstehende, noch erhaltene Knotenbleche.
	for sx: float in [-1.0, 1.0]:
		_box(k, STAHL, Vector3(sx * 0.128, 0, 0.624), Vector3(0.244, 0.438, 0.051), 0.008)
		_box(k, EISEN, Vector3(sx * 0.204, 0, 0.63), Vector3(0.071, 0.48, 0.038), 0.006)
		for sy: float in [-1.0, 1.0]:
			_bolt(k, Vector3(sx * 0.155, sy * 0.139, 0.648), Z, 0.025)
	for z: float in [0.399, 0.173]:
		_bolzenloch(k, Vector3(0.025, 0.015, z), X)
	# Verbliebene Schweißraupen unter dem oberen Gurt.
	for sx: float in [-1.0, 1.0]:
		k.mat(ROST if sx > 0.0 else EISEN, 0.48, 0.69)
		k.tube(PackedVector3Array([
			Vector3(sx * 0.027, 0.247, 0.871),
			Vector3(sx * 0.028, 0.246, 0.711),
			Vector3(sx * 0.027, 0.248, 0.502),
			Vector3(sx * 0.028, 0.246, 0.318),
			Vector3(sx * 0.027, 0.247, 0.189)
		]), 0.009, 7)


# Zungen als durchgehend dicke Blechhaut.
# Jede Spalte endet an einer eigenen Position auf dem Bogen.
# Die Bogenradien enthalten den Versatz der beiden Blechseiten.
static func _zunge(k: MeshKit, left: float, right: float, top: float, height: float, depth: float, angle: float, lengths: PackedFloat32Array, paint: Color, seed: int, wave := 0.0, notch := false) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var rows := 17
	var cols := lengths.size()
	var radius := (depth - 0.05) / (1.0 - cos(angle)) + 0.025
	var straight := height - (radius + 0.025) * sin(angle)
	var bend_len := radius * angle
	for j: int in rows:
		var t := float(j) / float(rows - 1)
		for i: int in cols:
			var u := float(i) / float(cols - 1)
			var x := lerpf(left, right, u)
			var fraction := lengths[i]
			var distance := (straight + bend_len * fraction) * t
			var theta := clampf((distance - straight) / radius, 0.0, angle)
			var yy := top - minf(distance, straight) - radius * sin(theta)
			var zz := -radius * (1.0 - cos(theta))
			var amplitude := wave * sin(PI * u) * sin(PI * t)
			zz -= amplitude * (0.55 + 0.45 * sin(4.0 * PI * u + 2.4 * t))
			if notch and i < 4:
				var cut := 0.0
				if j == 7:
					cut = 0.045
				elif j == 8:
					cut = 0.279
				elif j == 9:
					cut = 0.072
				elif j == 10:
					cut = 0.021
				x += cut * (1.0 - float(i) * 0.25)
			var normal := Vector3(0, sin(theta), -cos(theta))
			var p := Vector3(x, yy, zz)
			a.push_back(p + normal * 0.025)
			b.push_back(p - normal * 0.025)
	_haut(k, a, b, cols, rows, paint, GRAU, seed)


static func _blechkopf(k: MeshKit, width: float, top: float, h: float, paint: Color) -> void:
	_box(k, paint, Vector3(0, top - h * 0.5, 0), Vector3(width, h, 0.05), 0.004)
	# Hinterlegte Bördelkante und drei durchgesteckte Schrauben.
	_box(k, EISEN, Vector3(0, top - 0.098, -0.014), Vector3(width - 0.038, 0.106, 0.036), 0.005)
	for i: int in 3:
		var x := (i - 1) * (width * 0.5 - 0.137)
		var p := Vector3(x, top - 0.099, -0.032)
		_cyl(k, ROST if i == 2 else EISEN, p + Z * 0.009, Z, 0.061, 0.037, 14, 0.004)
		_bolt(k, p - Z * 0.009, F, 0.037)
		_cyl(k, SILBER, Vector3(x, top - 0.099, 0.008), Z, 0.033, 0.033, 6, 0.003)


static func _blechfetzen_a(k: MeshKit) -> void:
	_blechkopf(k, 2.4, 0.8, 0.327, HUELLE)
	_zunge(k, -1.2, -0.433, 0.487, 1.118, 0.351, 0.97, PackedFloat32Array([
		0.57, 0.72, 0.68, 0.84, 0.79, 0.96, 1.0,
		0.88, 0.91, 0.67, 0.76, 0.53, 0.19
	]), HUELLE, 4)
	_zunge(k, -0.438, 0.364, 0.487, 1.287, 0.6, 1.36, PackedFloat32Array([
		0.12, 0.39, 0.61, 0.53, 0.82, 0.76, 0.93,
		1.0, 0.89, 0.94, 0.75, 0.68, 0.37, 0.15
	]), HUELLE, 7)
	_zunge(k, 0.36, 1.2, 0.487, 1.204, 0.465, 1.13, PackedFloat32Array([
		0.17, 0.46, 0.56, 0.49, 0.73, 0.91, 0.84,
		1.0, 0.88, 0.79, 0.83, 0.64, 0.51, 0.41
	]), GRAU, 2)
	# Abgerissene Versteifung auf der Rückseite der geraden Kante.
	_box(k, STAHL, Vector3(-0.738, 0.538, 0.006), Vector3(0.653, 0.088, 0.037), 0.006)
	_box(k, ROST, Vector3(-0.439, 0.54, 0.009), Vector3(0.062, 0.075, 0.031), 0.004)


static func _blechfetzen_b(k: MeshKit) -> void:
	_blechkopf(k, 1.6, 1.1, 0.367, GRAU)
	_zunge(k, -0.8, 0.147, 0.747, 1.847, 0.7, 1.11, PackedFloat32Array([
		0.46, 0.57, 0.49, 0.73, 0.68, 0.84, 0.77,
		0.94, 1.0, 0.89, 0.95, 0.71, 0.59, 0.42, 0.13
	]), GRAU, 5, 0.0, true)
	_zunge(k, 0.143, 0.8, 0.747, 1.092, 0.374, 1.22, PackedFloat32Array([
		0.11, 0.27, 0.54, 0.42, 0.68, 0.79,
		0.73, 0.98, 1.0, 0.81, 0.67, 0.52, 0.61
	]), HUELLE, 9)
	# Rest des breiten Warnstreifens, mit ausgeplatztem unteren Rand.
	k.push(Vector3(0, 0, -0.016))
	k.mat(ORANGE, 0.24, 0.68)
	k.extrude(PackedVector2Array([
		Vector2(0.31, 1.08), Vector2(0.469, 1.08),
		Vector2(0.469, 0.436), Vector2(0.427, 0.482),
		Vector2(0.408, 0.399), Vector2(0.367, 0.449),
		Vector2(0.344, 0.421), Vector2(0.31, 0.544)
	]), 0.032, 0.002)
	k.pop()
	# Quer eingerissener, leicht aufgebogener Rand der langen Zunge.
	k.push(Vector3(-0.656, 0.032, -0.023), Vector3(0, 0, -12))
	k.mat(ROST, 0.34, 0.81)
	k.extrude(PackedVector2Array([
		Vector2(-0.119, 0.013), Vector2(-0.069, 0.032),
		Vector2(-0.009, 0.014), Vector2(0.068, 0.041),
		Vector2(0.133, 0.012), Vector2(0.043, -0.003),
		Vector2(-0.022, 0.001), Vector2(-0.098, -0.013)
	]), 0.034, 0.001)
	k.pop()


static func _blechfetzen_c(k: MeshKit) -> void:
	_blechkopf(k, 3.2, 0.6, 0.305, HUELLE)
	_zunge(k, -1.6, -0.591, 0.309, 0.846, 0.362, 1.27, PackedFloat32Array([
		0.49, 0.66, 0.62, 0.79, 0.75, 0.84, 0.96,
		0.87, 1.0, 0.76, 0.59, 0.67, 0.48, 0.23
	]), GRAU, 8, 0.061)
	_zunge(k, -0.595, 0.664, 0.309, 0.909, 0.5, 1.46, PackedFloat32Array([
		0.24, 0.55, 0.49, 0.72, 0.64, 0.78, 0.82,
		0.73, 0.94, 1.0, 0.87, 0.96, 0.79, 0.61,
		0.67, 0.47, 0.22
	]), HUELLE, 1, 0.074)
	_zunge(k, 0.66, 1.6, 0.309, 0.781, 0.302, 1.19, PackedFloat32Array([
		0.15, 0.32, 0.49, 0.61, 0.57, 0.84, 0.76,
		0.94, 1.0, 0.83, 0.91, 0.69, 0.59, 0.39
	]), HUELLE, 6, 0.057)
	# Verbliebener oberer Teil einer Wartungsklappe.
	# Dichtung, zurückgesetztes Deckblech und zwei Scharnierrollen.
	_box(k, GUMMI, Vector3(-0.815, 0.357, -0.018), Vector3(0.836, 0.314, 0.041), 0.015)
	_box(k, STAHL, Vector3(-0.815, 0.36, -0.035), Vector3(0.779, 0.277, 0.045), 0.013)
	k.push(Vector3(-0.815, 0.347, -0.056))
	k.mat(GRAU, 0.45, 0.64)
	k.extrude(PackedVector2Array([
		Vector2(-0.352, 0.118), Vector2(0.35, 0.118),
		Vector2(0.35, -0.029), Vector2(0.291, -0.089),
		Vector2(0.243, -0.056), Vector2(0.178, -0.128),
		Vector2(0.068, -0.072), Vector2(-0.013, -0.105),
		Vector2(-0.114, -0.057), Vector2(-0.186, -0.093),
		Vector2(-0.277, -0.05), Vector2(-0.352, -0.086)
	]), 0.043, 0.005)
	k.pop()
	for sx: float in [-1.0, 1.0]:
		var x := -0.815 + sx * 0.242
		_box(k, EISEN, Vector3(x, 0.461, -0.055), Vector3(0.137, 0.104, 0.046), 0.006)
		_cyl(k, STAHL, Vector3(x, 0.493, -0.076), X, 0.035, 0.164, 12, 0.004)
		_cyl(k, SILBER, Vector3(x, 0.493, -0.076), X, 0.019, 0.189, 10, 0.002)
		_bolt(k, Vector3(x, 0.427, -0.077), F, 0.017)
	_box(k, EISEN, Vector3(-0.815, 0.349, -0.075), Vector3(0.204, 0.084, 0.036), 0.007)
	_box(k, SILBER, Vector3(-0.815, 0.349, -0.092), Vector3(0.118, 0.037, 0.034), 0.006)

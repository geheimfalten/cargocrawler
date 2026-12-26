extends RefCounted

# Bug, Krankenstation, Kühlraum und Automatikraum.
# +Y oben, -Z Vorderseite, +Z Wandanschluss.
# Der erneute Shell-Leseversuch wurde durch die Richtlinie blockiert.
# Grundlage sind die zuvor gelesenen Modellvorgaben und MeshKit-Quellen.
# Keine Ausführung von tools/check.ps1. Maße und Dreieckszahlen ungetestet.

const STAHL := Color("5d7480")
const EISEN := Color("394852")
const SILBER := Color("a6afae")
const BLANK := Color("c3c6bf")
const HUELLE := Color("a3a39a")
const ROST := Color("7a5038")
const OXID := Color("593d30")
const GUMMI := Color("20292c")
const ORANGE := Color("ea7a26")
const GELB := Color("d9a92e")
const CREME := Color("dedbc4")
const EMAIL := Color("e8e5d5")
const GRUEN := Color("588578")
const MINT := Color("9abcb1")
const ROT := Color("b74739")
const WEIN := Color("873c36")
const TUCH := Color("b9a98c")
const POLSTER := Color("79958c")
const KALT := Color("698b9c")
const BLAU := Color("42687e")
const EIS := Color("b9dbe1")
const REIF := Color("e1eeea")
const EISBLAU := Color("83b4c5")
const SCHAUM := Color("48575a")
const PAPIER := Color("ebdfb5")
const TINTE := Color("343b42")
const SIGNAL := Color("d64132")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"rr_bruchkranz",
		"rr_klemmspant",
		"rr_felssplitter_a",
		"rr_felssplitter_b",
		"rr_medischrank",
		"rr_opleuchte",
		"rr_infusion",
		"rr_krankentrage",
		"rr_kuehlaggregat",
		"rr_eiszapfen",
		"rr_kuehlkiste",
		"rr_kuehlkiste_nein",
		"rr_kuehlkiste_offen",
		"rr_kistendeckel",
		"rr_regelkarte",
		"rr_sichtzone"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"rr_bruchkranz": _bruchkranz(k)
		"rr_klemmspant": _klemmspant(k)
		"rr_felssplitter_a": _felssplitter_a(k)
		"rr_felssplitter_b": _felssplitter_b(k)
		"rr_medischrank": _medischrank(k)
		"rr_opleuchte": _opleuchte(k)
		"rr_infusion": _infusion(k)
		"rr_krankentrage": _krankentrage(k)
		"rr_kuehlaggregat": _kuehlaggregat(k)
		"rr_eiszapfen": _eiszapfen(k)
		"rr_kuehlkiste": _kuehlkiste(k)
		"rr_kuehlkiste_nein": _kuehlkiste_nein(k)
		"rr_kuehlkiste_offen": _kuehlkiste_offen(k)
		"rr_kistendeckel": _kistendeckel(k)
		"rr_regelkarte": _regelkarte(k)
		"rr_sichtzone": _sichtzone(k)
	return k.recenter()


# Gemeinsame Bauteile ------------------------------------------------------------

static func _material(k: MeshKit, c: Color) -> void:
	if c == GUMMI or c == SCHAUM:
		k.mat(c, 0.02, 0.89)
	elif c == TUCH or c == POLSTER or c == PAPIER:
		k.mat(c, 0.0, 0.86)
	elif c == BLANK or c == SILBER:
		k.mat(c, 0.83, 0.36)
	elif c == ROST or c == OXID:
		k.mat(c, 0.32, 0.84)
	elif c == EIS or c == REIF or c == EISBLAU:
		k.mat(c, 0.04, 0.32)
	elif c == EMAIL or c == CREME:
		k.mat(c, 0.21, 0.48)
	else:
		k.mat(c, 0.46, 0.59)


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.005) -> void:
	_material(k, c)
	k.box(size, bevel, p)


static func _c(k: MeshKit, col: Color, p: Vector3, axis: Vector3, r: float, h: float, sides := 12, bevel := 0.003) -> void:
	_material(k, col)
	k.push_dir(p, axis).cyl(r, h, sides, bevel).pop()


static func _stab(k: MeshKit, col: Color, a: Vector3, b: Vector3, r: float, sides := 10) -> void:
	var v := b - a
	if v.length_squared() < 0.00000001:
		return
	_c(k, col, (a + b) * 0.5, v, r, v.length(), sides, minf(r * 0.14, 0.004))


static func _holm(k: MeshKit, col: Color, a: Vector3, b: Vector3, width: float, depth: float, bevel := 0.005) -> void:
	var v := b - a
	if v.length_squared() < 0.00000001:
		return
	var angle := rad_to_deg(atan2(-v.x, v.y))
	k.push((a + b) * 0.5, Vector3(0, 0, angle))
	_b(k, col, Vector3.ZERO, Vector3(width, v.length(), depth), bevel)
	k.pop()


static func _schraube(k: MeshKit, p: Vector3, axis: Vector3, r := 0.012, col := SILBER) -> void:
	_material(k, col)
	k.bolt(p - axis.normalized() * r * 0.2, axis, r)


static func _schild(k: MeshKit, col: Color, p: Vector3, text: String, height: float) -> void:
	k.mat(col, 0.04, 0.75)
	k.push(p, Vector3(0, 180, 0)).label(text, height).pop()


static func _schlauch(k: MeshKit, col: Color, path: PackedVector3Array, radius: float, sides := 8, sub := 3) -> void:
	_material(k, col)
	k.tube(MeshKit.smooth_points(path, sub), radius, sides)


static func _flaeche(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a) + (c - a).cross(d - a)
	if n.length_squared() < 0.000000000001:
		n = hint
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.quad(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge), k.vert(d, n, edge))


static func _dreieck(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, hint: Vector3, edge := 0.0) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 0.000000000001:
		return
	if n.dot(hint) < 0.0:
		n = -n
	n = n.normalized()
	k.tri(k.vert(a, n, edge), k.vert(b, n, edge), k.vert(c, n, edge))


# Geschlossene Blechhaut mit getrennten Vorder-, Rück- und Schnittflächen.
static func _blechhaut(k: MeshKit, front: PackedVector3Array, back: PackedVector3Array, cols: int, rows: int, paint: Color, inside: Color, salt: int) -> void:
	for j: int in range(rows - 1):
		for i: int in range(cols - 1):
			var a := j * cols + i
			var b := a + 1
			var c := b + cols
			var d := a + cols
			var n := front[a] + front[b] + front[c] + front[d]
			n -= back[a] + back[b] + back[c] + back[d]
			var col := paint
			if j == rows - 2 and (i * 13 + salt) % 7 == 0:
				col = ROST
			_material(k, col)
			_flaeche(k, front[a], front[b], front[c], front[d], n)
			_material(k, inside)
			_flaeche(k, back[a], back[d], back[c], back[b], -n)

	for i: int in range(cols - 1):
		var last := (rows - 1) * cols + i
		var h0 := front[i] - front[i + cols]
		var h1 := front[last] - front[last - cols]
		_material(k, EISEN)
		_flaeche(k, front[i], back[i], back[i + 1], front[i + 1], h0, 0.45)
		_material(k, ROST if (i + salt) % 5 == 0 else BLANK)
		_flaeche(k, front[last], front[last + 1], back[last + 1], back[last], h1, 1.0)

	for j: int in range(rows - 1):
		for side: int in range(2):
			var i := 0 if side == 0 else cols - 1
			var offset := 1 if side == 0 else -1
			var a := j * cols + i
			var b := a + cols
			var hint := front[a] + front[b] - front[a + offset] - front[b + offset]
			_material(k, BLANK if j >= rows - 3 else EISEN)
			_flaeche(k, front[a], front[b], back[b], back[a], hint, 0.8)


# Raum 4. Aufgerissene Außenwand --------------------------------------------------

# Lokales +Y zeigt zum intakten Rand, -Y zur Öffnung.
# Die Einzelzungen folgen verschiedenen Biegeradien.
static func _bruchzunge(k: MeshKit, width: float, span: float, reach: float, salt: int, paint: Color) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var cols := 9
	var rows := 7
	for j: int in range(rows):
		var t := float(j) / float(rows - 1)
		for i: int in range(cols):
			var u := float(i) / float(cols - 1)
			var tooth := float((i * 17 + salt * 13 + i * i * 7) % 19) / 18.0
			var tear := 0.66 + 0.34 * tooth
			if i == 0 or i == cols - 1:
				tear *= 0.72
			if i == 3 and salt % 3 == 0:
				tear *= 0.48
			var bend := t * t * (2.0 - t)
			var x := (u - 0.5) * width
			x += sin(t * PI) * sin(u * PI) * 0.026 * sin(float(salt) * 1.7)
			x += (0.5 - u) * width * 0.08 * bend
			var y := -span * (0.69 * t + 0.31 * bend * tear)
			var z := -reach * bend * tear
			z += 0.019 * sin(u * PI * 3.0 + salt) * sin(t * PI)
			var n := Vector3(0, reach * (4.0 * t - 3.0 * t * t) * tear, -span)
			n = n.normalized()
			var p := Vector3(x, y, z)
			front.push_back(p + n * 0.015)
			back.push_back(p - n * 0.015)
	_blechhaut(k, front, back, cols, rows, paint, EISEN, salt)


static func _spantstummel(k: MeshKit, p: Vector3, angle: float, length: float, salt: int) -> void:
	k.push(p, Vector3(0, 0, angle))
	var tip := PackedVector2Array([
		Vector2(-0.072, 0.015),
		Vector2(0.072, 0.015),
		Vector2(0.072, -length * 0.73),
		Vector2(0.041, -length * 0.94),
		Vector2(0.019, -length * 0.72),
		Vector2(-0.008, -length),
		Vector2(-0.028, -length * 0.79),
		Vector2(-0.052, -length * 0.91),
		Vector2(-0.072, -length * 0.68)
	])
	k.mat(STAHL, 0.61, 0.6).extrude(tip, 0.046, 0.004)
	for s: float in [-1.0, 1.0]:
		var d := length * (0.68 + 0.09 * s)
		_b(k, EISEN, Vector3(s * 0.069, -d * 0.5, 0), Vector3(0.031, d, 0.17), 0.005)
		var a := Vector3(s * 0.069, -d + 0.013, -0.003)
		var b := Vector3(s * (0.085 + 0.009 * salt), -length * 0.92, -0.067)
		var axis := b - a
		k.push_dir((a + b) * 0.5, axis)
		_b(k, ROST if s > 0 else STAHL, Vector3.ZERO, Vector3(0.028, axis.length(), 0.143), 0.004)
		k.pop()
	_b(k, ROST, Vector3(0, -0.045, -0.028), Vector3(0.118, 0.076, 0.029), 0.004)
	_schraube(k, Vector3(0, -0.045, -0.043), F, 0.019)
	k.pop()


static func _kabelstummel(k: MeshKit, start: Vector3, drift: float, length: float, col: Color) -> void:
	var end := start + Vector3(drift, -length, -0.23)
	var path := PackedVector3Array([
		start,
		start + Vector3(drift * 0.18, -0.055, -0.064),
		start + Vector3(drift * 0.73, -length * 0.42, -0.19),
		start + Vector3(drift * 0.88, -length * 0.77, -0.213),
		end
	])
	_schlauch(k, col, path, 0.018, 8, 3)
	_c(k, GUMMI, start + Vector3(0, -0.013, -0.015), Y, 0.035, 0.069, 10)
	var axis := (end - path[3]).normalized()
	_c(k, GUMMI, end - axis * 0.016, axis, 0.022, 0.04, 9, 0.002)
	for s: float in [-1.0, 1.0]:
		var a := end + X * s * 0.006
		var b := a + axis * (0.052 + s * 0.012) + X * s * 0.011
		_stab(k, Color("b57743"), a, b, 0.004, 6)


static func _bruchkranz(k: MeshKit) -> void:
	# Geschlossener äußerer Anschlussring. Das Innere bleibt durchgehend frei.
	var outer := MeshKit.round_rect(5.4, 3.2, 0.085, 4)
	var inner := MeshKit.round_rect(5.04, 2.92, 0.135, 4)
	k.push(Vector3(0, 0, 0.285))
	k.mat(STAHL, 0.55, 0.62).frame(outer, inner, 0.13)
	k.pop()

	k.push(Vector3(0, 0, 0.228))
	k.mat(HUELLE, 0.42, 0.66)
	k.frame(MeshKit.round_rect(5.36, 3.16, 0.078, 4),
		MeshKit.round_rect(4.99, 2.88, 0.142, 4), 0.055)
	k.pop()

	for side: int in range(4):
		var horizontal := side % 2 == 0
		var count := 8 if horizontal else 5
		var available := 5.04 if horizontal else 2.89
		var radius := 1.502 if horizontal else 2.553
		var span := 0.324 if horizontal else 0.392
		var step := available / float(count)
		k.push(Vector3.ZERO, Vector3(0, 0, side * 90.0))
		for i: int in range(count):
			var salt := side * 11 + i
			var mid := -available * 0.5 + step * (float(i) + 0.5)
			var reach := 0.27 + 0.29 * float((salt * 7 + 4) % 13) / 12.0
			var extent := span + 0.025 * sin(salt * 2.47)
			var paint := HUELLE if salt % 4 != 1 else Color("8c9996")
			k.push(Vector3(mid, radius, 0.211))
			_bruchzunge(k, step - 0.009, extent, reach, salt, paint)
			k.pop()
			if i % 2 == 0:
				_b(k, EISEN, Vector3(mid, radius + 0.018, 0.192),
					Vector3(step * 0.76, 0.073, 0.043), 0.006)
				for s: float in [-1.0, 1.0]:
					_c(k, SILBER, Vector3(mid + s * step * 0.27, radius + 0.018, 0.166),
						F, 0.018, 0.027, 6, 0.002)
		k.pop()

	# Abgerissene Doppel-T-Spanten an den ehemaligen Plattenstößen.
	_spantstummel(k, Vector3(-1.61, 1.548, 0.154), 0, 0.328, 1)
	_spantstummel(k, Vector3(0.94, 1.548, 0.142), 0, 0.34, 3)
	_spantstummel(k, Vector3(-0.83, -1.548, 0.125), 180, 0.305, 2)
	_spantstummel(k, Vector3(2.626, -0.48, 0.16), -90, 0.407, 4)
	_spantstummel(k, Vector3(-2.626, 0.65, 0.16), 90, 0.392, 2)

	_kabelstummel(k, Vector3(-2.39, 1.49, 0.17), 0.112, 0.46, GUMMI)
	_kabelstummel(k, Vector3(-2.32, 1.49, 0.145), 0.082, 0.337, GELB)
	_kabelstummel(k, Vector3(2.415, 1.46, 0.153), -0.091, 0.568, ROT)
	_kabelstummel(k, Vector3(2.348, 1.46, 0.17), -0.055, 0.423, GUMMI)

	# Reste des gelben Kennstreifens auf der Anschlussebene.
	for x: float in [-2.49, 2.49]:
		for y: float in [-1.48, 1.48]:
			_b(k, ORANGE, Vector3(x, y, 0.191), Vector3(0.174, 0.045, 0.025), 0.004)


# Geknickter Doppel-T-Träger -----------------------------------------------------

# Miterpunkte einer durchgehenden, scharf geknickten Profilkante.
static func _versatzlinie(path: PackedVector2Array, offset: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i: int in range(path.size()):
		var prev := path[maxi(0, i - 1)]
		var next := path[mini(path.size() - 1, i + 1)]
		var a := (path[i] - prev).normalized()
		var b := (next - path[i]).normalized()
		if i == 0:
			a = b
		if i == path.size() - 1:
			b = a
		var na := Vector2(a.y, -a.x)
		var nb := Vector2(b.y, -b.x)
		var bisector := (na + nb).normalized()
		var scale := offset / maxf(0.35, bisector.dot(na))
		result.push_back(path[i] + bisector * scale)
	return result


static func _profilband(k: MeshKit, path: PackedVector2Array, lo: float, hi: float, depth: float, col: Color, bevel: float) -> void:
	var a := _versatzlinie(path, lo)
	var b := _versatzlinie(path, hi)
	var poly := PackedVector2Array()
	for i: int in range(a.size()):
		poly.push_back(a[i])
	for i: int in range(b.size() - 1, -1, -1):
		poly.push_back(b[i])
	_material(k, col)
	k.extrude(poly, depth, bevel, 26.0)


static func _spantfuss(k: MeshKit, x: float, s: float) -> void:
	var y := s * 1.16
	_b(k, EISEN, Vector3(x, y, 0), Vector3(0.44, 0.08, 0.35), 0.012)
	_b(k, STAHL, Vector3(x, y - s * 0.041, 0), Vector3(0.363, 0.031, 0.30), 0.007)
	for dx: float in [-0.157, 0.157]:
		for dz: float in [-0.111, 0.111]:
			_schraube(k, Vector3(x + dx, y - s * 0.043, dz), -Y * s, 0.022)
	for dz: float in [-0.087, 0.087]:
		var rib := PackedVector2Array([
			Vector2(-0.137, 0),
			Vector2(0.137, 0),
			Vector2(0.075, 0.143),
			Vector2(-0.075, 0.143)
		])
		k.push(Vector3(x, y - s * 0.052, dz), Vector3(0, 0, 180 if s > 0.0 else 0))
		k.mat(STAHL, 0.61, 0.54).extrude(rib, 0.024, 0.004)
		k.pop()


static func _klemmspant(k: MeshKit) -> void:
	var path := PackedVector2Array([
		Vector2(-1.08, -1.13),
		Vector2(-1.08, -0.82),
		Vector2(-0.915, -0.39),
		Vector2(-0.725, 0.145),
		Vector2(-0.64, 0.241),
		Vector2(-0.49, 0.272),
		Vector2(0.785, 0.434),
		Vector2(1.015, 0.603),
		Vector2(1.08, 0.845),
		Vector2(1.08, 1.13)
	])
	_profilband(k, path, -0.091, 0.091, 0.053, Color("52766a"), 0.006)
	_profilband(k, path, -0.119, -0.085, 0.245, GRUEN, 0.005)
	_profilband(k, path, 0.085, 0.119, 0.245, GRUEN, 0.005)

	_spantfuss(k, -1.08, -1.0)
	_spantfuss(k, 1.08, 1.0)

	# Versteifungsbleche quer zwischen den Gurten.
	for idx: int in [0, 1, 2, 5, 6, 8]:
		var a := path[idx]
		var b := path[idx + 1]
		var d := (b - a).normalized()
		var pos := a.lerp(b, 0.48)
		var angle := rad_to_deg(atan2(-d.x, d.y))
		k.push(Vector3(pos.x, pos.y, 0), Vector3(0, 0, angle))
		for s: float in [-1.0, 1.0]:
			_b(k, STAHL, Vector3(0, 0, s * 0.064), Vector3(0.18, 0.026, 0.101), 0.004)
		k.pop()

	# Aufgesetztes Reparaturblech am langen Schenkel.
	k.push(Vector3(0.29, 0.371, -0.035), Vector3(0, 0, 7.24))
	_b(k, ROST, Vector3.ZERO, Vector3(0.46, 0.144, 0.025), 0.006)
	_b(k, STAHL, Vector3(0.012, 0, -0.013), Vector3(0.395, 0.112, 0.023), 0.004)
	for x: float in [-0.148, 0.0, 0.148]:
		for y: float in [-0.032, 0.032]:
			_schraube(k, Vector3(x, y, -0.025), F, 0.012)
	k.pop()

	# Gestauchter Innenflansch und helle Aufrisse außen.
	for i: int in range(4):
		var a := Vector3(-0.793 + 0.036 * i, 0.152 + 0.043 * i, -0.114)
		var b := a + Vector3(0.061, -0.034, -0.009)
		_stab(k, ROST if i == 1 else EISEN, a, b, 0.012, 7)

	var crack := PackedVector3Array([
		Vector3(-0.771, 0.116, -0.033),
		Vector3(-0.704, 0.137, -0.034),
		Vector3(-0.718, 0.176, -0.035),
		Vector3(-0.655, 0.189, -0.034),
		Vector3(-0.672, 0.224, -0.034),
		Vector3(-0.605, 0.264, -0.035),
		Vector3(-0.588, 0.322, -0.034)
	])
	k.mat(OXID, 0.2, 0.88).tube(crack, 0.012, 6)
	var branch := PackedVector3Array([
		Vector3(-0.655, 0.189, -0.035),
		Vector3(-0.621, 0.175, -0.035),
		Vector3(-0.583, 0.194, -0.035),
		Vector3(-0.548, 0.18, -0.035)
	])
	k.mat(GUMMI, 0.04, 0.92).tube(branch, 0.006, 6)

	for i: int in range(7):
		var t := 0.06 + i * 0.144
		var p := path[5].lerp(path[6], t)
		_c(k, EISEN, Vector3(p.x, p.y, 0.029), Z, 0.018, 0.018, 8, 0.002)
		_c(k, SILBER, Vector3(p.x, p.y, 0.039), Z, 0.009, 0.012, 6, 0.001)


# Felsbruch ----------------------------------------------------------------------

# Unregelmäßige, gegeneinander verdrehte Bruchringe.
# Die Normierung erfolgt vor dem Aufbau der Facetten.
static func _fels(k: MeshKit, size: Vector3, salt: int, dark: Color, light: Color) -> void:
	var points := PackedVector3Array()
	var cols := 17
	var rows := 10
	var low := Vector3(100, 100, 100)
	var high := Vector3(-100, -100, -100)

	for j: int in range(rows):
		var v := float(j + 1) / float(rows + 1)
		var lat := PI * (v - 0.5)
		for i: int in range(cols):
			var angle := TAU * float(i) / float(cols)
			angle += 0.12 * sin(j * 3.1 + salt) + 0.041 * sin(i * 5.2 + j)
			var shape := 0.91 + 0.135 * sin(3.0 * angle + salt)
			shape += 0.083 * cos(5.0 * angle - v * 3.1)
			shape += 0.073 * sin(i * 14.93 + j * 7.17 + salt)
			var r := cos(lat) * shape
			var p := Vector3(cos(angle) * r, sin(lat), sin(angle) * r)
			p.x += 0.22 * p.y + 0.06 * sin(2.0 * lat + salt)
			p.z -= p.y * 0.15
			p.y += 0.049 * sin(i * 4.8 + j * 7.9 + salt)
			if salt == 3:
				p.y = minf(p.y, 0.68 + p.x * 0.19 - p.z * 0.09)
				p.x = maxf(p.x, -0.81 + 0.12 * p.z)
			else:
				p.z = minf(p.z, 0.67 - p.y * 0.24)
				p.x = minf(p.x, 0.75 + p.y * 0.18)
			points.push_back(p)
			low = low.min(p)
			high = high.max(p)

	var bottom := points.size()
	points.push_back(Vector3(-0.23, -1.08, 0.14))
	var top := points.size()
	points.push_back(Vector3(0.22, 0.68 if salt == 3 else 1.09, -0.17))
	low = low.min(points[bottom]).min(points[top])
	high = high.max(points[bottom]).max(points[top])

	for i: int in range(points.size()):
		points[i] = ((points[i] - low) / (high - low) - Vector3.ONE * 0.5) * size

	for j: int in range(rows - 1):
		for i: int in range(cols):
			var a := j * cols + i
			var b := j * cols + (i + 1) % cols
			var c := b + cols
			var d := a + cols
			var tone := 0.43 + 0.22 * sin(i * 1.4 + j * 0.83 + salt)
			tone += 0.12 * cos(j * 2.47 + i * 5.31)
			var hint := points[a] + points[b] + points[c] + points[d]
			k.mat(dark.lerp(light, clampf(tone, 0.0, 1.0)), 0.06, 0.9)
			if (i + j + salt) % 2 == 0:
				_dreieck(k, points[a], points[b], points[c], hint, 0.13)
				k.mat(dark.lerp(light, clampf(tone + 0.11, 0.0, 1.0)), 0.07, 0.87)
				_dreieck(k, points[a], points[c], points[d], hint, 0.13)
			else:
				_dreieck(k, points[a], points[b], points[d], hint, 0.13)
				_dreieck(k, points[b], points[c], points[d], hint, 0.13)

	for i: int in range(cols):
		var a := (rows - 1) * cols + i
		var b := (rows - 1) * cols + (i + 1) % cols
		k.mat(dark.lerp(light, 0.59 + 0.18 * sin(i + salt)), 0.04, 0.88)
		_dreieck(k, points[a], points[b], points[top], Y, 0.16)
		k.mat(dark.lerp(light, 0.32 + 0.13 * cos(i + salt)), 0.04, 0.94)
		_dreieck(k, points[i], points[(i + 1) % cols], points[bottom], -Y, 0.16)


static func _felssplitter_a(k: MeshKit) -> void:
	_fels(k, Vector3(0.7, 0.5, 0.6), 3, Color("514e49"), Color("77736a"))


static func _felssplitter_b(k: MeshKit) -> void:
	_fels(k, Vector3(0.35, 0.3, 0.4), 8, Color("55504a"), Color("80776b"))


# Sanitätsschrank ----------------------------------------------------------------

static func _kreuz(k: MeshKit, p: Vector3, size: float, depth: float, col: Color) -> void:
	var a := size * 0.5
	var b := size * 0.163
	var poly := PackedVector2Array([
		Vector2(-b, a), Vector2(b, a), Vector2(b, b),
		Vector2(a, b), Vector2(a, -b), Vector2(b, -b),
		Vector2(b, -a), Vector2(-b, -a), Vector2(-b, -b),
		Vector2(-a, -b), Vector2(-a, b), Vector2(-b, b)
	])
	_material(k, col)
	k.push(p).extrude(poly, depth, minf(0.002, depth * 0.22)).pop()


static func _beulentuer(k: MeshKit) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var cols := 13
	var rows := 21
	for j: int in range(rows):
		var v := float(j) / float(rows - 1)
		var y := -0.918 + 1.836 * v
		for i: int in range(cols):
			var u := float(i) / float(cols - 1)
			var x := -0.339 + 0.678 * u
			var dx := (x - 0.102) / 0.175
			var dy := (y + 0.274 + x * 0.29) / 0.237
			var r := sqrt(dx * dx + dy * dy)
			var dent := 0.064 * exp(-2.65 * r * r)
			var ridge := 0.012 * exp(-25.0 * (r - 0.94) * (r - 0.94))
			var fold := 0.014 * exp(-105.0 * absf(y + 0.26 + 0.68 * x))
			var mask := sin(u * PI) * sin(v * PI)
			var z := -0.186 + mask * (dent - ridge + fold)
			var p := Vector3(x, y, z)
			front.push_back(p)
			back.push_back(p + Z * 0.024)
	_blechhaut(k, front, back, cols, rows, CREME, Color("9b9e8d"), 4)


static func _medischrank(k: MeshKit) -> void:
	# Die Laschen bestimmen das Außenmaß von 90 cm.
	_b(k, GRUEN, Vector3(0, 0, 0.054), Vector3(0.744, 2.0, 0.362), 0.036)
	_b(k, MINT, Vector3(0, 0, 0.045), Vector3(0.758, 1.944, 0.355), 0.025)
	_b(k, GUMMI, Vector3(0, 0, -0.129), Vector3(0.727, 1.908, 0.032), 0.014)

	k.push(Vector3(0, 0, -0.148))
	k.mat(EMAIL, 0.26, 0.48)
	k.frame(MeshKit.round_rect(0.753, 1.956, 0.052, 5),
		MeshKit.round_rect(0.684, 1.848, 0.021, 5), 0.059)
	k.pop()

	_beulentuer(k)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var p := Vector3(s * 0.388, t * 0.786, 0.226)
			_b(k, STAHL, p, Vector3(0.124, 0.181, 0.048), 0.011)
			_b(k, GRUEN, p + Vector3(-s * 0.033, 0, -0.032),
				Vector3(0.068, 0.139, 0.087), 0.006)
			_schraube(k, Vector3(s * 0.416, t * 0.786, 0.202), F, 0.019)
			_b(k, SILBER, Vector3(s * 0.361, t * 0.848, 0.12),
				Vector3(0.045, 0.055, 0.188), 0.006)

	# Drei alte Scharniere, das untere mit Ersatzbolzen.
	for y: float in [-0.727, 0.012, 0.734]:
		_b(k, GRUEN, Vector3(-0.322, y, -0.185),
			Vector3(0.092, 0.126, 0.024), 0.005)
		_c(k, ROST if y < 0.0 else SILBER,
			Vector3(-0.354, y, -0.191), Y, 0.019, 0.152, 12, 0.003)
		for s: float in [-1.0, 1.0]:
			_c(k, EISEN, Vector3(-0.354, y + s * 0.064, -0.191),
				Y, 0.023, 0.023, 10, 0.002)
			_c(k, SILBER, Vector3(-0.299, y + s * 0.036, -0.201),
				F, 0.009, 0.015, 6, 0.001)

	_b(k, EMAIL, Vector3(0, 0.522, -0.188), Vector3(0.437, 0.437, 0.017), 0.008)
	_kreuz(k, Vector3(0, 0.522, -0.201), 0.326, 0.014, ROT)
	_b(k, GRUEN, Vector3(0, 0.814, -0.191), Vector3(0.441, 0.079, 0.019), 0.006)
	_schild(k, EMAIL, Vector3(0, 0.814, -0.205), "MED-04", 0.047)

	# Bügelgriff mit zwei angeschraubten Füßen.
	for y: float in [-0.092, 0.145]:
		_b(k, EISEN, Vector3(0.269, y, -0.193), Vector3(0.076, 0.057, 0.027), 0.006)
		_c(k, SILBER, Vector3(0.269, y, -0.213), F, 0.016, 0.054, 10, 0.002)
	_stab(k, GUMMI, Vector3(0.269, -0.1, -0.234),
		Vector3(0.269, 0.153, -0.234), 0.016, 12)
	_c(k, SILBER, Vector3(0.267, 0.233, -0.19), F, 0.029, 0.034, 12, 0.003)
	_b(k, GUMMI, Vector3(0.267, 0.23, -0.209), Vector3(0.006, 0.023, 0.007), 0.001)

	# Tiefe Lüftungsschlitze am Fuß der Tür.
	for i: int in range(7):
		var y := -0.825 + i * 0.032
		_b(k, EISEN, Vector3(0, y, -0.189), Vector3(0.421, 0.015, 0.011), 0.003)
		_b(k, HUELLE, Vector3(0, y + 0.008, -0.196),
			Vector3(0.427, 0.009, 0.012), 0.002)

	# Zwei Fünfergruppen und vier einzelne Striche.
	for i: int in range(12):
		var group := floori(float(i) / 4.0)
		var x := -0.232 + group * 0.111 + (i % 4) * 0.021
		var y := 0.056 + 0.003 * sin(i * 2.7)
		_holm(k, TINTE, Vector3(x, y, -0.19),
			Vector3(x + 0.006, y + 0.064, -0.19), 0.005, 0.006, 0.0)
	for i: int in range(2):
		var x := -0.241 + i * 0.111
		_holm(k, TINTE, Vector3(x, 0.066, -0.194),
			Vector3(x + 0.091, 0.113, -0.194), 0.005, 0.005, 0.0)


# OP-Leuchte ---------------------------------------------------------------------

static func _lichtkopf(k: MeshKit, index: int) -> void:
	# Der Lichtaustritt zeigt nach unten.
	k.mat(EMAIL, 0.31, 0.44)
	k.lathe(PackedVector2Array([
		Vector2(0.153, -0.066),
		Vector2(0.18, -0.066),
		Vector2(0.191, -0.055),
		Vector2(0.191, -0.027),
		Vector2(0.179, 0.003),
		Vector2(0.146, 0.036),
		Vector2(0.093, 0.058),
		Vector2(0.048, 0.064),
		Vector2(0, 0.064),
		Vector2(0, -0.045),
		Vector2(0.153, -0.045),
		Vector2(0.153, -0.066)
	]), 20, 35.0)

	_c(k, GUMMI, Vector3(0, -0.056, 0), Y, 0.163, 0.021, 20, 0.003)
	k.mat(MINT, 0.4, 0.44).push(Vector3(0, -0.063, 0))
	k.torus(0.169, 0.009, 20, 6).pop()

	for i: int in range(7):
		var angle := TAU * float(i) / 7.0
		var p := Vector3(cos(angle) * 0.104, -0.068, sin(angle) * 0.104)
		_c(k, SILBER, p, Y, 0.038, 0.015, 10, 0.002)
		var glow := 0.24 if index == 1 and i == 3 else 0.83
		k.mat(Color("fff3cf"), 0.02, 0.24, glow)
		k.push(p - Y * 0.01).cyl(0.031, 0.011, 10, 0.002).pop()

	_c(k, GRUEN, Vector3(0, -0.071, 0), Y, 0.039, 0.032, 12)
	_c(k, GUMMI, Vector3(0, -0.102, 0), Y, 0.018, 0.059, 10)
	_c(k, EMAIL, Vector3(0, -0.128, 0), Y, 0.025, 0.015, 10)
	_c(k, GRUEN, Vector3(0, 0.073, 0), Y, 0.052, 0.048, 12)
	_c(k, SILBER, Vector3(0, 0.094, 0), Z, 0.034, 0.13, 12)


static func _opleuchte(k: MeshKit) -> void:
	_c(k, STAHL, Vector3(0, 0.418, 0), Y, 0.163, 0.064, 20, 0.008)
	_c(k, EMAIL, Vector3(0, 0.377, 0), Y, 0.116, 0.048, 16, 0.006)
	_c(k, GRUEN, Vector3(0, 0.341, 0), Y, 0.079, 0.043, 16)
	_c(k, SILBER, Vector3(0, 0.227, 0), Y, 0.043, 0.223, 16)
	_c(k, EMAIL, Vector3(0, 0.121, 0), Y, 0.087, 0.106, 16, 0.008)
	_c(k, GRUEN, Vector3(0, 0.073, 0), Y, 0.093, 0.035, 16)

	for i: int in range(4):
		var a := TAU * float(i) / 4.0 + PI * 0.25
		_schraube(k, Vector3(cos(a) * 0.13, 0.386, sin(a) * 0.13), -Y, 0.012)

	for i: int in range(3):
		var angle := 30.0 + i * 120.0
		k.push(Vector3.ZERO, Vector3(0, angle, 0))
		var joint := Vector3(0.27, 0.02 + i * 0.008, 0)
		var head := Vector3(0.458, -0.301 + i * 0.011, 0)
		var end := head + Y * 0.095
		_holm(k, EMAIL, Vector3(0.048, 0.104, 0), joint, 0.064, 0.074, 0.009)
		_holm(k, MINT, joint, end, 0.056, 0.067, 0.008)
		_c(k, GRUEN, joint, Z, 0.063, 0.089, 14, 0.005)
		_c(k, SILBER, joint, Z, 0.038, 0.105, 12, 0.004)
		_c(k, EISEN, joint, Z, 0.015, 0.119, 6, 0.002)

		var cable := PackedVector3Array([
			Vector3(0.041, 0.139, -0.037),
			Vector3(0.135, 0.109, -0.046),
			joint + Vector3(0.025, 0.052, -0.053),
			joint + Vector3(0.061, -0.052, -0.049),
			end + Vector3(0.026, 0.019, -0.039),
			end
		])
		_schlauch(k, GUMMI, cable, 0.008, 6, 2)
		k.push(head, Vector3(0, 0, -5.0 + i * 4.0))
		_lichtkopf(k, i)
		k.pop()
		k.pop()

	# Seitliche Führungsbügel begrenzen den Schwenkbereich.
	for s: float in [-1.0, 1.0]:
		_schlauch(k, GRUEN, PackedVector3Array([
			Vector3(s * 0.338, -0.267, -0.21),
			Vector3(s * 0.526, -0.257, -0.255),
			Vector3(s * 0.632, -0.275, -0.175),
			Vector3(s * 0.612, -0.31, -0.082),
			Vector3(s * 0.493, -0.317, -0.059)
		]), 0.013, 8, 3)


# Infusionsständer ---------------------------------------------------------------

static func _beutel(k: MeshKit, side: float) -> void:
	var liquid := Color("bd7665") if side > 0.0 else Color("8ab9ba")
	var seam := Color("d5d9c8")
	var outline := PackedVector2Array([
		Vector2(-0.036, 0.157), Vector2(0.036, 0.157),
		Vector2(0.046, 0.132), Vector2(0.074, 0.11),
		Vector2(0.079, -0.095), Vector2(0.057, -0.131),
		Vector2(0.021, -0.144), Vector2(-0.025, -0.144),
		Vector2(-0.059, -0.13), Vector2(-0.077, -0.098),
		Vector2(-0.073, 0.111), Vector2(-0.043, 0.136)
	])
	k.mat(seam, 0.05, 0.44).extrude(outline, 0.016, 0.005)
	k.mat(liquid, 0.02, 0.33)
	k.push(Vector3(0, -0.009, 0)).ellipsoid(Vector3(0.071, 0.133, 0.033), 12, 8).pop()
	_b(k, EMAIL, Vector3(-0.009, 0.023, -0.032), Vector3(0.092, 0.097, 0.009), 0.004)
	_b(k, ROT if side > 0.0 else GRUEN, Vector3(-0.009, 0.051, -0.038),
		Vector3(0.076, 0.013, 0.005), 0.001)
	_schild(k, TINTE, Vector3(-0.009, 0.018, -0.039), "B" if side > 0.0 else "A", 0.031)

	for i: int in range(6):
		var y := -0.084 + i * 0.024
		_b(k, CREME, Vector3(0.048, y, -0.024),
			Vector3(0.023 if i % 2 == 0 else 0.014, 0.003, 0.009), 0.0)

	k.mat(SILBER, 0.7, 0.4)
	k.push_dir(Vector3(0, 0.153, 0), Z).torus(0.018, 0.0045, 12, 5).pop()
	_c(k, EMAIL, Vector3(0, -0.151, 0), Y, 0.013, 0.046, 10, 0.002)
	_c(k, GRUEN, Vector3(0, -0.167, 0), Y, 0.017, 0.017, 10, 0.002)
	_c(k, EISBLAU, Vector3(0, -0.197, 0), Y, 0.012, 0.05, 10, 0.002)


static func _infusion(k: MeshKit) -> void:
	# Konzentrische Magnetplatte mit Entriegelungshebel.
	_c(k, GUMMI, Vector3(0, -0.931, 0), Y, 0.244, 0.038, 24, 0.006)
	_c(k, STAHL, Vector3(0, -0.902, 0), Y, 0.25, 0.047, 24, 0.007)
	k.mat(GRUEN, 0.45, 0.58)
	k.push(Vector3(0, -0.88, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, -0.013), Vector2(0.226, -0.013),
		Vector2(0.226, 0.004), Vector2(0.185, 0.024),
		Vector2(0.092, 0.032), Vector2(0.071, 0.066),
		Vector2(0, 0.066)
	]), 20).pop()
	for i: int in range(4):
		var a := TAU * float(i) / 4.0 + 0.4
		_schraube(k, Vector3(cos(a) * 0.164, -0.854, sin(a) * 0.164), Y, 0.012)
	_b(k, ORANGE, Vector3(0.126, -0.84, -0.081), Vector3(0.117, 0.025, 0.056), 0.007)
	_c(k, EISEN, Vector3(0.081, -0.84, -0.081), Z, 0.019, 0.072, 10)

	_c(k, SILBER, Vector3(0, -0.346, 0), Y, 0.025, 0.971, 14, 0.003)
	_c(k, STAHL, Vector3(0, -0.774, 0), Y, 0.047, 0.108, 12)
	_c(k, GRUEN, Vector3(0, 0.121, 0), Y, 0.04, 0.077, 14)
	_c(k, SILBER, Vector3(0, 0.522, 0), Y, 0.016, 0.807, 12)
	_c(k, EMAIL, Vector3(0, 0.91, 0), Y, 0.037, 0.08, 12)
	_c(k, GUMMI, Vector3(0.042, 0.126, 0), X, 0.021, 0.054, 10)
	_c(k, ORANGE, Vector3(0.068, 0.126, 0), X, 0.032, 0.021, 10)

	for s: float in [-1.0, 1.0]:
		var x := s * 0.151
		_schlauch(k, SILBER, PackedVector3Array([
			Vector3(0, 0.906, 0),
			Vector3(s * 0.113, 0.906, 0),
			Vector3(x, 0.891, 0),
			Vector3(x, 0.862, -0.006),
			Vector3(x, 0.841, -0.015),
			Vector3(x, 0.847, -0.032)
		]), 0.008, 7, 3)
		k.push(Vector3(x, 0.695, -0.012))
		_beutel(k, s)
		k.pop()

		var path := PackedVector3Array([
			Vector3(x, 0.474, -0.012),
			Vector3(x + s * 0.008, 0.33, -0.035),
			Vector3(s * 0.065, 0.235, -0.076),
			Vector3(s * 0.045, 0.04, -0.081),
			Vector3(s * 0.092, -0.179, -0.098),
			Vector3(s * 0.158, -0.258, -0.132),
			Vector3(s * 0.191, -0.199, -0.162)
		])
		_schlauch(k, Color("9dc0be"), path, 0.0055, 6, 3)
		_b(k, ROT if s > 0.0 else BLAU, Vector3(s * 0.062, 0.223, -0.076),
			Vector3(0.033, 0.061, 0.023), 0.005)
		_c(k, EMAIL, path[path.size() - 1], Y, 0.009, 0.034, 8, 0.001)


# Krankentrage -------------------------------------------------------------------

static func _tragegurt(k: MeshKit, z: float, color: Color) -> void:
	# Der Gurt folgt dem Polsterquerschnitt und läuft unter die Holme.
	var outer := PackedVector2Array([
		Vector2(-0.344, -0.046), Vector2(-0.344, 0.049),
		Vector2(-0.307, 0.099), Vector2(-0.261, 0.111),
		Vector2(0.261, 0.111), Vector2(0.307, 0.099),
		Vector2(0.344, 0.049), Vector2(0.344, -0.046),
		Vector2(0.326, -0.046), Vector2(0.326, 0.041),
		Vector2(0.296, 0.083), Vector2(0.253, 0.094),
		Vector2(-0.253, 0.094), Vector2(-0.296, 0.083),
		Vector2(-0.326, 0.041), Vector2(-0.326, -0.046)
	])
	k.push(Vector3(0, 0, z))
	k.mat(color, 0.02, 0.84).extrude(outer, 0.087, 0.002)
	_b(k, EISEN, Vector3(0.061, 0.119, 0), Vector3(0.117, 0.028, 0.109), 0.006)
	_b(k, SILBER, Vector3(0.061, 0.136, 0), Vector3(0.085, 0.014, 0.079), 0.004)
	_b(k, ORANGE, Vector3(0.074, 0.145, 0), Vector3(0.038, 0.009, 0.052), 0.003)
	for s: float in [-1.0, 1.0]:
		_b(k, TUCH, Vector3(s * 0.205, 0.112, 0), Vector3(0.104, 0.005, 0.007), 0.001)
		_c(k, SILBER, Vector3(s * 0.342, -0.023, 0), X, 0.017, 0.035, 8, 0.002)
	k.pop()


static func _krankentrage(k: MeshKit) -> void:
	_b(k, GRUEN, Vector3(0, -0.027, 0), Vector3(0.657, 0.087, 1.695), 0.027)
	_b(k, TUCH, Vector3(0, 0.042, 0), Vector3(0.617, 0.112, 1.651), 0.044)
	_b(k, POLSTER, Vector3(0, 0.078, 0.155), Vector3(0.588, 0.046, 1.284), 0.018)
	_b(k, CREME, Vector3(0, 0.123, -0.65), Vector3(0.503, 0.104, 0.298), 0.048)

	for s: float in [-1.0, 1.0]:
		var x := s * 0.344
		_c(k, SILBER, Vector3(x, -0.027, 0), Z, 0.025, 1.952, 12, 0.004)
		for t: float in [-1.0, 1.0]:
			_c(k, GUMMI, Vector3(x, -0.027, t * 0.907), Z,
				0.031, 0.186, 12, 0.005)
			_c(k, GRUEN, Vector3(x, -0.027, t * 0.821), Z,
				0.03, 0.033, 12, 0.003)
			_b(k, STAHL, Vector3(s * 0.29, -0.087, t * 0.658),
				Vector3(0.096, 0.144, 0.098), 0.014)
			_b(k, GUMMI, Vector3(s * 0.29, -0.157, t * 0.658),
				Vector3(0.111, 0.036, 0.12), 0.008)
			_schraube(k, Vector3(s * 0.338, -0.092, t * 0.658), X * s, 0.014)

		for z: float in [-0.72, -0.341, 0.13, 0.57, 0.73]:
			_c(k, GRUEN, Vector3(x, -0.027, z), Z, 0.031, 0.047, 10)
			_b(k, STAHL, Vector3(s * 0.313, -0.031, z),
				Vector3(0.075, 0.048, 0.053), 0.005)

	for z: float in [-0.755, 0.0, 0.755]:
		_c(k, STAHL, Vector3(0, -0.073, z), X, 0.022, 0.683, 10, 0.003)

	_tragegurt(k, -0.359, WEIN)
	_tragegurt(k, 0.113, ROT)
	_tragegurt(k, 0.586, WEIN)
	_b(k, EMAIL, Vector3(0, -0.032, -0.857), Vector3(0.245, 0.073, 0.043), 0.006)
	_kreuz(k, Vector3(0, -0.032, -0.882), 0.059, 0.009, ROT)


# Raum 5. Eis und Wärmetauscher --------------------------------------------------

static func _zapfen(k: MeshKit, p: Vector3, length: float, radius: float, salt: int) -> void:
	var n := 7
	var rings := 5
	var pts := PackedVector3Array()
	for j: int in range(rings):
		var t := float(j) / float(rings - 1)
		var r := radius * (1.0 - t * 0.94)
		for i: int in range(n):
			var a := TAU * float(i) / float(n) + t * 0.21
			var f := 0.9 + 0.13 * sin(salt * 2.14 + i * 6.93 + j * 2.27)
			var v := Vector3(cos(a) * r * f, -length * t, sin(a) * r * f)
			v.x += sin(salt * 1.33) * length * t * t * 0.048
			v.z += cos(salt * 2.18) * length * t * 0.031
			pts.push_back(p + v)

	for j: int in range(rings - 1):
		for i: int in range(n):
			var a := j * n + i
			var b := j * n + (i + 1) % n
			var c := b + n
			var d := a + n
			var hint := pts[a] + pts[b] - p * 2.0
			hint.y = -0.02
			var col := EIS.lerp(REIF, 0.24 + 0.18 * sin(i * 3.17 + salt))
			if i == 2 or i == 3:
				col = EISBLAU.lerp(EIS, 0.45)
			k.mat(col, 0.03, 0.29)
			_flaeche(k, pts[a], pts[b], pts[c], pts[d], hint, 0.2)

	for i: int in range(n):
		var q := (rings - 1) * n
		var center := p + Vector3(sin(salt * 1.33) * length * 0.048,
			-length, cos(salt * 2.18) * length * 0.031)
		k.mat(EIS, 0.02, 0.28)
		_dreieck(k, pts[i], pts[(i + 1) % n], p, Y)
		_dreieck(k, pts[q + i], pts[q + (i + 1) % n], center, -Y)


static func _eisrand(k: MeshKit, width: float, height: float, depth: float, count: int, salt: int) -> void:
	# Oberseite bei y = 0. Die längste Spitze erreicht -height.
	var step := width / float(count)
	var shell := PackedVector2Array()
	shell.push_back(Vector2(-width * 0.5, 0))
	shell.push_back(Vector2(width * 0.5, 0))
	for i: int in range(count, -1, -1):
		var x := -width * 0.5 + float(i) * step
		var h := height * (0.158 + 0.066 * sin(i * 4.12 + salt))
		shell.push_back(Vector2(x, -h))
	k.mat(EIS, 0.03, 0.37).extrude(shell, depth, minf(0.009, height * 0.045), 16.0)

	for i: int in range(count):
		var x := -width * 0.5 + (i + 0.5) * step
		var f := float((i * 17 + salt * 3) % 23) / 22.0
		var root := -height * 0.085
		var length := height * (0.21 + 0.62 * f)
		if i == floori(float(count) * 0.39):
			length = height + root
		var z := depth * (0.248 * sin(i * 3.74 + salt))
		var r := minf(step * (0.32 + 0.14 * f), depth * 0.23)
		_zapfen(k, Vector3(x, root, z), length, r, i + salt)
		if i % 3 == 0:
			_zapfen(k, Vector3(x + step * 0.24, root, -depth * 0.27),
				height * (0.17 + 0.22 * f), r * 0.57, i + salt + 19)

	for i: int in range(count):
		var x := -width * 0.5 + (i + 0.5) * step
		var size := Vector3(step * 0.48, height * 0.063, depth * 0.21)
		k.mat(REIF, 0.01, 0.49)
		k.push(Vector3(x, -height * 0.073, -depth * 0.281))
		k.ellipsoid(size, 7, 4).pop()


static func _eiszapfen(k: MeshKit) -> void:
	_eisrand(k, 1.2, 0.6, 0.3, 16, 7)


static func _kuehlgitter(k: MeshKit, index: int) -> void:
	_c(k, EISEN, Vector3(0, 0, 0.014), Z, 0.319, 0.061, 24, 0.006)
	_c(k, GUMMI, Vector3(0, 0, -0.019), Z, 0.283, 0.018, 24, 0.003)

	# Breite, geschränkte Lüfterschaufeln hinter dem Schutzgitter.
	for i: int in range(7):
		k.push(Vector3.ZERO, Vector3(0, 0, i * 360.0 / 7.0 + index * 13.0))
		var poly := PackedVector2Array([
			Vector2(-0.024, 0.039), Vector2(0.028, 0.043),
			Vector2(0.089, 0.135), Vector2(0.095, 0.208),
			Vector2(0.055, 0.25), Vector2(-0.022, 0.257),
			Vector2(-0.053, 0.215), Vector2(-0.037, 0.125)
		])
		k.mat(STAHL if i != 4 else BLAU, 0.51, 0.57)
		k.push(Vector3(0, 0, -0.034), Vector3(0, 7, 0))
		k.extrude(poly, 0.012, 0.002).pop()
		k.pop()

	_c(k, STAHL, Vector3(0, 0, -0.046), Z, 0.083, 0.048, 16, 0.005)
	_c(k, SILBER, Vector3(0, 0, -0.072), Z, 0.042, 0.019, 12, 0.003)
	_c(k, ROST, Vector3(0, 0, -0.084), Z, 0.018, 0.016, 6, 0.002)

	for r: float in [0.103, 0.155, 0.207, 0.259, 0.295]:
		k.mat(SILBER if r < 0.29 else MINT, 0.69, 0.43)
		k.push_dir(Vector3(0, 0, -0.099), Z)
		k.torus(r, 0.006 if r < 0.29 else 0.012, 24, 5).pop()

	for i: int in range(4):
		k.push(Vector3(0, 0, -0.1), Vector3(0, 0, 22.5 + i * 45.0))
		_b(k, BLANK, Vector3.ZERO, Vector3(0.586, 0.012, 0.015), 0.002)
		k.pop()

	for i: int in range(4):
		var a := PI * 0.25 + float(i) * PI * 0.5
		var p := Vector3(cos(a) * 0.305, sin(a) * 0.305, -0.04)
		_b(k, STAHL, p, Vector3(0.049, 0.049, 0.088), 0.006)
		_c(k, SILBER, p - Z * 0.047, Z, 0.015, 0.023, 6, 0.002)


static func _kuehlaggregat(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, 0.087, 0.097), Vector3(1.6, 1.126, 0.506), 0.043)
	_b(k, KALT, Vector3(0, 0.087, 0.029), Vector3(1.561, 1.079, 0.424), 0.035)
	_b(k, MINT, Vector3(0, 0.158, -0.17), Vector3(1.509, 0.797, 0.063), 0.025)
	_b(k, BLAU, Vector3(0, -0.341, -0.175), Vector3(1.498, 0.18, 0.061), 0.018)

	for i: int in range(2):
		var x := -0.372 + i * 0.744
		k.push(Vector3(x, 0.157, -0.209))
		_kuehlgitter(k, i)
		k.pop()

	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.766, 0.084, 0.136),
			Vector3(0.055, 1.025, 0.361), 0.009)
		for y: float in [-0.371, 0.541]:
			_schraube(k, Vector3(s * 0.759, y, -0.166), F, 0.017)

	# Zwei unabhängig geführte Kältemittelleitungen.
	for i: int in range(2):
		var y := -0.288 - i * 0.095
		var z := -0.262 - i * 0.023
		var path := PackedVector3Array([
			Vector3(-0.734, y + 0.04, -0.155),
			Vector3(-0.711, y, z + 0.022),
			Vector3(-0.597, y, z),
			Vector3(-0.18, y, z),
			Vector3(0.421, y, z),
			Vector3(0.664, y, z),
			Vector3(0.716, y + 0.039, z + 0.034),
			Vector3(0.716, y + 0.073, -0.167)
		])
		_schlauch(k, EISBLAU if i == 0 else SILBER, path, 0.027, 10, 3)
		for x: float in [-0.58, 0.57]:
			_c(k, BLAU, Vector3(x, y, z), X, 0.043, 0.053, 12, 0.004)
			_c(k, BLANK, Vector3(x + 0.026, y, z), X, 0.037, 0.018, 10)
		for j: int in range(7):
			var x := -0.441 + 0.144 * j
			var r := 0.032 + 0.009 * sin(j * 3.7 + i)
			k.mat(REIF if j % 3 == 0 else EIS, 0.01, 0.42)
			k.push(Vector3(x, y - 0.007, z - 0.006))
			k.ellipsoid(Vector3(0.082, r, r), 9, 5).pop()

	_b(k, EISEN, Vector3(0, 0.588, -0.172), Vector3(0.458, 0.086, 0.04), 0.008)
	_schild(k, CREME, Vector3(0.044, 0.588, -0.196), "FROST-2", 0.044)
	k.mat(Color("86dfc0"), 0.02, 0.31, 0.52)
	k.push_dir(Vector3(-0.174, 0.588, -0.198), F).cyl(0.016, 0.012, 10, 0.002).pop()

	_b(k, EISEN, Vector3(0, -0.458, -0.134), Vector3(1.548, 0.061, 0.318), 0.012)
	k.push(Vector3(0, -0.441, -0.241))
	_eisrand(k, 1.494, 0.209, 0.204, 12, 5)
	k.pop()


# Transportkisten ----------------------------------------------------------------

# Die geschlossene Kiste besteht aus 55 cm Unterteil und 10 cm Deckel.
# Das gesonderte offene Unterteil ist entsprechend der Vorgabe 65 cm hoch.
# Seine Schaumoberkante liegt 17 cm unter dem Rand.
# Der 45 cm hohe Navcomputer steht 15 cm über dem Schaum und bleibt im Kasten.

static func _kistengriff(k: MeshKit, side: float, y: float) -> void:
	k.push(Vector3(side * 0.434, y, 0), Vector3(0, side * 90.0, 0))
	_b(k, GUMMI, Vector3(0, 0, 0.002), Vector3(0.292, 0.139, 0.017), 0.007)
	k.mat(EISEN, 0.54, 0.63)
	k.push(Vector3(0, 0, 0.008))
	k.frame(MeshKit.round_rect(0.306, 0.157, 0.031, 3),
		MeshKit.round_rect(0.247, 0.104, 0.024, 3), 0.016)
	k.pop()
	_b(k, SILBER, Vector3(0, 0.028, 0.009),
		Vector3(0.232, 0.031, 0.014), 0.005)
	for x: float in [-0.129, 0.129]:
		_c(k, BLANK, Vector3(x, 0, 0.011), Z, 0.008, 0.009, 6, 0.001)
	k.pop()


static func _schnapper(k: MeshKit, x: float, y: float, open: bool) -> void:
	k.push(Vector3(x, y, -0.298))
	_b(k, EISEN, Vector3(0, -0.046, -0.006), Vector3(0.084, 0.117, 0.023), 0.005)
	_c(k, SILBER, Vector3(0, -0.073, -0.016), X, 0.011, 0.095, 8, 0.001)
	if open:
		_b(k, ORANGE, Vector3(0, -0.096, -0.018), Vector3(0.056, 0.075, 0.016), 0.004)
		_b(k, BLANK, Vector3(0, -0.127, -0.021), Vector3(0.064, 0.014, 0.012), 0.002)
	else:
		_b(k, ORANGE, Vector3(0, -0.028, -0.018), Vector3(0.055, 0.074, 0.017), 0.004)
		_b(k, SILBER, Vector3(0, 0.012, -0.016), Vector3(0.078, 0.024, 0.019), 0.004)
		for s: float in [-1.0, 1.0]:
			_b(k, BLANK, Vector3(s * 0.026, -0.008, -0.021),
				Vector3(0.008, 0.05, 0.009), 0.001)
	k.pop()


static func _kistenrumpf(k: MeshKit, height: float, col: Color, open: bool) -> void:
	var bottom := -height * 0.5
	var top := height * 0.5

	# Hohlkörper mit tatsächlichem Innenraum.
	k.push(Vector3(0, 0.018, 0), Vector3(90, 0, 0))
	k.mat(col, 0.17, 0.65)
	k.frame(MeshKit.round_rect(0.865, 0.597, 0.043, 3),
		MeshKit.round_rect(0.799, 0.535, 0.027, 3), height - 0.036)
	k.pop()

	_b(k, col, Vector3(0, bottom + 0.032, 0), Vector3(0.859, 0.064, 0.591), 0.021)
	_b(k, EISEN, Vector3(0, bottom + 0.018, 0), Vector3(0.874, 0.036, 0.608), 0.012)

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(k, STAHL, Vector3(sx * 0.415, -0.002, sz * 0.287),
				Vector3(0.07, height - 0.026, 0.076), 0.011)
			_b(k, EISEN, Vector3(sx * 0.408, bottom + 0.045, sz * 0.279),
				Vector3(0.084, 0.09, 0.091), 0.01)
			_b(k, SILBER, Vector3(sx * 0.411, top - 0.043, sz * 0.283),
				Vector3(0.076, 0.068, 0.082), 0.007)

	for sz: float in [-1.0, 1.0]:
		for x: float in [-0.338, 0.338]:
			_b(k, col, Vector3(x, -0.015, sz * 0.302),
				Vector3(0.038, height - 0.123, 0.031), 0.007)
		_b(k, STAHL, Vector3(0, bottom + 0.071, sz * 0.301),
			Vector3(0.79, 0.038, 0.031), 0.006)

	for side: float in [-1.0, 1.0]:
		_kistengriff(k, side, top - 0.193)
		_schnapper(k, side * 0.239, top - 0.012, open)
		_b(k, EISEN, Vector3(side * 0.24, top - 0.022, 0.301),
			Vector3(0.125, 0.059, 0.036), 0.004)
		_c(k, SILBER, Vector3(side * 0.24, top - 0.009, 0.31),
			X, 0.014, 0.137, 8, 0.002)

	k.push(Vector3(0, top - 0.011, 0), Vector3(90, 0, 0))
	k.mat(GUMMI, 0.02, 0.88)
	k.frame(MeshKit.round_rect(0.871, 0.605, 0.039, 3),
		MeshKit.round_rect(0.789, 0.525, 0.023, 3), 0.022)
	k.pop()


static func _deckel(k: MeshKit, col: Color) -> void:
	_b(k, col, Vector3(0, 0.001, 0), Vector3(0.88, 0.076, 0.624), 0.022)
	_b(k, STAHL, Vector3(0, -0.031, 0), Vector3(0.9, 0.038, 0.65), 0.012)
	_b(k, col, Vector3(0, 0.029, 0), Vector3(0.753, 0.036, 0.485), 0.014)
	for x: float in [-0.31, -0.155, 0.0, 0.155, 0.31]:
		_b(k, col, Vector3(x, 0.041, 0), Vector3(0.054, 0.018, 0.53), 0.006)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(k, EISEN, Vector3(sx * 0.405, 0.006, sz * 0.278),
				Vector3(0.09, 0.085, 0.094), 0.012)
			_c(k, SILBER, Vector3(sx * 0.405, 0.043, sz * 0.278),
				Y, 0.013, 0.014, 6, 0.002)
		_b(k, BLANK, Vector3(sx * 0.239, -0.017, -0.311),
			Vector3(0.098, 0.048, 0.027), 0.004)


static func _kuehlkiste(k: MeshKit) -> void:
	k.push(Vector3(0, -0.05, 0))
	_kistenrumpf(k, 0.55, Color("789b99"), false)
	k.pop()
	k.push(Vector3(0, 0.275, 0))
	_deckel(k, Color("91aaa2"))
	k.pop()


# Schmale, leicht unregelmäßige Filzstiftstriche.
# Koordinaten in einem Raster von 0 bis 4, von unten nach oben.
static func _stiftzug(k: MeshKit, points: PackedVector2Array, salt: int) -> void:
	for i: int in range(points.size() - 1):
		var a := points[i]
		var b := points[i + 1]
		var width := 0.0031 + 0.00035 * sin(salt + i * 1.37)
		var p := Vector3(a.x * 0.007 + a.y * 0.00071, a.y * 0.009, 0)
		var q := Vector3(b.x * 0.007 + b.y * 0.00071, b.y * 0.009, 0)
		_holm(k, TINTE, p, q, width, 0.0018, 0.0)


static func _handschrift(k: MeshKit, text: String, height_offset: float) -> void:
	var width := text.length() * 0.039 - 0.011
	for i: int in range(text.length()):
		var x := -width * 0.5 + i * 0.039
		var y := height_offset + 0.0017 * sin(i * 3.11)
		k.push(Vector3(x, y, 0), Vector3(0, 0, 2.2 * sin(i * 4.7)))
		match text[i]:
			"N":
				_stiftzug(k, PackedVector2Array([Vector2(0, 0), Vector2(0, 4),
					Vector2(4, 0), Vector2(4, 4)]), i)
			"I":
				_stiftzug(k, PackedVector2Array([Vector2(2, 0), Vector2(2, 4)]), i)
				_stiftzug(k, PackedVector2Array([Vector2(0.7, 4), Vector2(3.1, 4)]), i)
			"C":
				_stiftzug(k, PackedVector2Array([Vector2(4, 3.6), Vector2(2.8, 4),
					Vector2(0.8, 3.7), Vector2(0, 2), Vector2(0.6, 0.4),
					Vector2(2.6, 0), Vector2(4, 0.6)]), i)
			"H":
				_stiftzug(k, PackedVector2Array([Vector2(0, 4), Vector2(0, 0)]), i)
				_stiftzug(k, PackedVector2Array([Vector2(4, 4), Vector2(4, 0)]), i)
				_stiftzug(k, PackedVector2Array([Vector2(0, 2.1), Vector2(4, 1.9)]), i)
			"T":
				_stiftzug(k, PackedVector2Array([Vector2(0, 4), Vector2(4, 4)]), i)
				_stiftzug(k, PackedVector2Array([Vector2(2, 4), Vector2(1.9, 0)]), i)
			"D":
				_stiftzug(k, PackedVector2Array([Vector2(0, 0), Vector2(0, 4),
					Vector2(2.3, 4), Vector2(4, 3.1), Vector2(4, 1.1),
					Vector2(2.6, 0.1), Vector2(0, 0)]), i)
			"E":
				_stiftzug(k, PackedVector2Array([Vector2(4, 4), Vector2(0, 4),
					Vector2(0, 0), Vector2(4, 0)]), i)
				_stiftzug(k, PackedVector2Array([Vector2(0, 2), Vector2(3.2, 2.1)]), i)
			"R":
				_stiftzug(k, PackedVector2Array([Vector2(0, 0), Vector2(0, 4),
					Vector2(2.8, 4), Vector2(4, 3.1), Vector2(3.1, 2),
					Vector2(0.2, 1.9)]), i)
				_stiftzug(k, PackedVector2Array([Vector2(2, 2), Vector2(4, 0)]), i)
		k.pop()


static func _kuehlkiste_nein(k: MeshKit) -> void:
	k.push(Vector3(0, -0.05, 0))
	_kistenrumpf(k, 0.55, Color("aa814b"), false)
	k.pop()
	k.push(Vector3(0, 0.275, 0))
	_deckel(k, Color("c49b58"))
	k.pop()

	# Schief aufgeklebter Papierstreifen, von -Z lesbar.
	k.push(Vector3(0.004, -0.024, -0.302), Vector3(0, 180, -6.5))
	var paper := PackedVector2Array([
		Vector2(-0.184, -0.075), Vector2(0.174, -0.075),
		Vector2(0.184, -0.053), Vector2(0.181, 0.072),
		Vector2(-0.165, 0.078), Vector2(-0.184, 0.057)
	])
	k.mat(PAPIER, 0.0, 0.88).extrude(paper, 0.008, 0.001)
	k.push(Vector3(0, 0, 0.0057))
	_handschrift(k, "NICHT", 0.015)
	_handschrift(k, "DIE HIER", -0.04)
	_holm(k, WEIN, Vector3(-0.145, -0.054, 0.001),
		Vector3(0.146, -0.05, 0.001), 0.003, 0.002, 0.0)
	k.pop()
	k.pop()


static func _kuehlkiste_offen(k: MeshKit) -> void:
	_kistenrumpf(k, 0.65, Color("789b99"), true)

	# Echte Aussparung, 620 x 420 mm, Tiefe 300 mm.
	# Oberkante +0.155, Muldenboden -0.145.
	_b(k, SCHAUM, Vector3(0, -0.2025, 0), Vector3(0.796, 0.115, 0.532), 0.009)
	k.push(Vector3(0, 0.005, 0), Vector3(90, 0, 0))
	k.mat(SCHAUM, 0.0, 0.93)
	k.frame(MeshKit.round_rect(0.798, 0.534, 0.026, 4),
		MeshKit.round_rect(0.62, 0.42, 0.012, 4), 0.3)
	k.pop()

	# Schaumsegmente und farbige Herausziehschlaufen.
	for s: float in [-1.0, 1.0]:
		for j: int in range(4):
			var z := -0.177 + j * 0.118
			_b(k, Color("56666a"), Vector3(s * 0.354, 0.154, z),
				Vector3(0.07, 0.006, 0.104), 0.002)
		_b(k, Color("59686a"), Vector3(0, 0.154, s * 0.239),
			Vector3(0.601, 0.006, 0.041), 0.002)
		_b(k, ORANGE, Vector3(s * 0.348, 0.163, 0.015),
			Vector3(0.049, 0.013, 0.096), 0.004)
		_b(k, WEIN, Vector3(s * 0.348, 0.171, 0.015),
			Vector3(0.026, 0.005, 0.049), 0.002)


static func _kistendeckel(k: MeshKit) -> void:
	_deckel(k, Color("91aaa2"))


# Raum 6. Regelkarte -------------------------------------------------------------

# Die Karte wird lokal von +Z betrachtet und als Ganzes zur Vorderseite gedreht.
static func _strich(k: MeshKit, col: Color, a: Vector2, b: Vector2, width: float, z := 0.005) -> void:
	_holm(k, col, Vector3(a.x, a.y, z), Vector3(b.x, b.y, z),
		width, 0.002, 0.0)


static func _pfeil(k: MeshKit, col: Color, a: Vector2, b: Vector2, width: float) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	var base := b - d * width * 3.1
	_strich(k, col, a, base, width)
	var poly := PackedVector2Array([
		b, base + n * width * 1.85, base - n * width * 1.85
	])
	k.mat(col, 0.04, 0.69)
	k.push(Vector3(0, 0, 0.0054)).extrude(poly, 0.002, 0.0).pop()


static func _tuerbild(k: MeshKit, center: Vector2, state: int, col: Color) -> void:
	k.push(Vector3(center.x, center.y, 0.004))
	k.mat(TINTE, 0.04, 0.73)
	k.frame(MeshKit.round_rect(0.134, 0.156, 0.013, 2),
		MeshKit.round_rect(0.114, 0.136, 0.006, 2), 0.003)
	var panel := 0.052 if state == 0 else 0.019
	if state == 2:
		panel = 0.032
	for s: float in [-1.0, 1.0]:
		_b(k, col, Vector3(s * (0.055 - panel * 0.5), 0, 0.001),
			Vector3(panel, 0.13, 0.003), 0.0)
		if state == 0:
			_b(k, PAPIER, Vector3(s * 0.028, 0.026, 0.003),
				Vector3(0.025, 0.026, 0.002), 0.0)
	k.pop()


static func _bewegungsbild(k: MeshKit, p: Vector2, moving: bool) -> void:
	var col := ROT if moving else GRUEN
	_c(k, col, Vector3(p.x + 0.013, p.y + 0.052, 0.005),
		Z, 0.016, 0.003, 10, 0.0)
	var shoulder := p + Vector2(0.008, 0.032)
	var hip := p + Vector2(-0.008, -0.014)
	_strich(k, col, shoulder, hip, 0.013)
	if moving:
		_strich(k, col, shoulder, p + Vector2(0.035, 0.009), 0.01)
		_strich(k, col, p + Vector2(0.035, 0.009), p + Vector2(0.057, 0.025), 0.01)
		_strich(k, col, shoulder, p + Vector2(-0.035, 0.018), 0.01)
		_strich(k, col, hip, p + Vector2(0.033, -0.027), 0.012)
		_strich(k, col, p + Vector2(0.033, -0.027), p + Vector2(0.05, -0.064), 0.012)
		_strich(k, col, hip, p + Vector2(-0.047, -0.056), 0.012)
		for i: int in range(3):
			var y := p.y - 0.021 + i * 0.022
			_strich(k, TINTE, Vector2(p.x - 0.091, y),
				Vector2(p.x - 0.049 + i * 0.004, y), 0.005)
	else:
		for s: float in [-1.0, 1.0]:
			_strich(k, col, shoulder, p + Vector2(s * 0.026, -0.012), 0.01)
			_strich(k, col, hip, p + Vector2(s * 0.018, -0.063), 0.012)


static func _regelkarte(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, 0, 0.004), Vector3(0.6, 0.8, 0.022), 0.009)
	_b(k, PAPIER, Vector3(0, 0, -0.006), Vector3(0.564, 0.765, 0.009), 0.004)
	k.push(Vector3(0, 0, -0.009), Vector3(0, 180, 0))

	_b(k, EISEN, Vector3(0, 0.323, 0.003), Vector3(0.528, 0.077, 0.003), 0.0)
	k.mat(EMAIL, 0.0, 0.75)
	k.push(Vector3(0, 0.323, 0.0055)).label("AUTO-06", 0.043).pop()

	for y: float in [0.064, -0.149]:
		_strich(k, STAHL, Vector2(-0.25, y), Vector2(0.25, y), 0.004)

	# 1. Bewegung schließt das Schott.
	_bewegungsbild(k, Vector2(-0.138, 0.174), true)
	_pfeil(k, TINTE, Vector2(-0.045, 0.174), Vector2(0.073, 0.174), 0.012)
	_tuerbild(k, Vector2(0.169, 0.174), 0, ROT)

	# 2. Stillstand lässt das Schott öffnen.
	_bewegungsbild(k, Vector2(-0.144, -0.043), false)
	_pfeil(k, TINTE, Vector2(-0.045, -0.043), Vector2(0.073, -0.043), 0.012)
	_tuerbild(k, Vector2(0.169, -0.043), 1, GRUEN)

	# 3. Stromausfall hält die Flügel in ihrer momentanen Position.
	var flash := PackedVector2Array([
		Vector2(-0.154, -0.183), Vector2(-0.117, -0.183),
		Vector2(-0.15, -0.238), Vector2(-0.115, -0.238),
		Vector2(-0.188, -0.32), Vector2(-0.165, -0.257),
		Vector2(-0.197, -0.257)
	])
	k.mat(GELB, 0.06, 0.66).push(Vector3(0, 0, 0.004))
	k.extrude(flash, 0.002, 0.0).pop()
	_strich(k, ROT, Vector2(-0.221, -0.309), Vector2(-0.094, -0.184), 0.012, 0.006)
	_pfeil(k, TINTE, Vector2(-0.045, -0.25), Vector2(0.073, -0.25), 0.012)
	_tuerbild(k, Vector2(0.169, -0.25), 2, STAHL)
	for x: float in [0.155, 0.183]:
		_b(k, ORANGE, Vector3(x, -0.25, 0.006),
			Vector3(0.011, 0.058, 0.002), 0.0)

	k.pop()
	for x: float in [-0.276, 0.276]:
		for y: float in [-0.376, 0.376]:
			_c(k, EISEN, Vector3(x, y, -0.009), F, 0.011, 0.012, 8, 0.001)


# Schraffierter Sichtbereich -----------------------------------------------------

# Geschlossene, dünne Markierungsstreifen in der XZ-Ebene.
static func _bodenstreifen(k: MeshKit, poly: PackedVector2Array, thickness: float, col: Color, y: float) -> void:
	k.mat(col, 0.08, 0.69, 0.14)
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.extrude(poly, thickness, 0.0)
	k.pop()


static func _sichtzone(k: MeshKit) -> void:
	# Spitze bei z = -1.5. Beide Flanken entsprechen x = +/-0.4*(z+1.5).
	var left := PackedVector2Array([
		Vector2(0, -1.5),
		Vector2(-1.2, 1.5),
		Vector2(-1.153, 1.5),
		Vector2(0, -1.39)
	])
	var right := PackedVector2Array([
		Vector2(0, -1.5),
		Vector2(1.2, 1.5),
		Vector2(1.153, 1.5),
		Vector2(0, -1.39)
	])
	_bodenstreifen(k, left, 0.02, SIGNAL, 0.0)
	_bodenstreifen(k, right, 0.02, SIGNAL, 0.0)

	# Parallele diagonale Streifen. Die Endpunkte werden analytisch an
	# den beiden Flanken und der hinteren Begrenzung abgeschnitten.
	# Geradengleichung z = 0.52*x + b.
	var slope := 0.52
	var margin := 0.055
	for i: int in range(28):
		var b0 := -1.305 + i * 0.124
		var b1 := b0 + 0.033
		var xl0 := (-0.4 * (b0 + 1.5) + margin) / (1.0 + 0.4 * slope)
		var xr0 := (0.4 * (b0 + 1.5) - margin) / (1.0 - 0.4 * slope)
		var xl1 := (-0.4 * (b1 + 1.5) + margin) / (1.0 + 0.4 * slope)
		var xr1 := (0.4 * (b1 + 1.5) - margin) / (1.0 - 0.4 * slope)
		xr0 = minf(xr0, (1.444 - b0) / slope)
		xr1 = minf(xr1, (1.444 - b1) / slope)
		if xr0 <= xl0 + 0.012 or xr1 <= xl1 + 0.012:
			continue
		var stripe := PackedVector2Array([
			Vector2(xl0, slope * xl0 + b0),
			Vector2(xr0, slope * xr0 + b0),
			Vector2(xr1, slope * xr1 + b1),
			Vector2(xl1, slope * xl1 + b1)
		])
		_bodenstreifen(k, stripe, 0.012,
			Color("c94a3b") if i % 4 != 0 else Color("df6450"), 0.0)

	# Unterbrochene Abschlusslinie und Entfernungsmarken.
	for i: int in range(12):
		var x := -1.058 + i * 0.192
		_b(k, SIGNAL, Vector3(x, 0, 1.478), Vector3(0.147, 0.016, 0.044), 0.002)
	for s: float in [-1.0, 1.0]:
		for i: int in range(5):
			var z := -0.99 + i * 0.5
			var x := s * (0.4 * (z + 1.5) - 0.063)
			k.push(Vector3(x, 0.004, z), Vector3(0, -s * 21.8, 0))
			_b(k, Color("ee8b63"), Vector3.ZERO, Vector3(0.074, 0.012, 0.022), 0.002)
			k.pop()

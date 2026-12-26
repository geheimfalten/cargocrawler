extends RefCounted
## Bergungstechnik aus den Zwischenräumen der Anselm-Baureihe.
## Alle Maße in Metern. Lokale Vorderseite -Z, oben +Y.

const LACK := Color("a3a39a")
const GRAU := Color("8d8f89")
const STAHL := Color("5d7480")
const EISEN := Color("394852")
const ROST := Color("7a5038")
const BLANK := Color("c1c5bf")
const GUMMI := Color("191e20")
const ORANGE := Color("ea7a26")
const STROM := Color("d9a92e")
const TREIB := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const KUPFER := Color("b87343")
const KERAMIK := Color("d0cdbb")
const GLAS := Color("25454d")
const LICHT := Color("91ed83")

const X := Vector3.RIGHT
const U := Vector3.UP
const Z := Vector3.BACK
const F := Vector3.FORWARD


static func ids() -> PackedStringArray:
	return [
		"wr_luftkanal",
		"wr_luftkanal_bogen",
		"wr_wassertank",
		"wr_schaltschrank",
		"wr_rohrverteiler",
		"wr_druckflaschen",
		"wr_kabeltrommel",
		"wr_tankbock",
		"wr_filterkasten"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"wr_luftkanal": _luftkanal(k)
		"wr_luftkanal_bogen": _luftkanal_bogen(k)
		"wr_wassertank": _wassertank(k)
		"wr_schaltschrank": _schaltschrank(k)
		"wr_rohrverteiler": _rohrverteiler(k)
		"wr_druckflaschen": _druckflaschen(k)
		"wr_kabeltrommel": _kabeltrommel(k)
		"wr_tankbock": _tankbock(k)
		"wr_filterkasten": _filterkasten(k)
	return k.recenter()


# Gemeinsame Beschläge und Werkstoffe.

static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, bevel := 0.007) -> void:
	k.mat(c, 0.38, 0.58).box(size, bevel, p)


static func _c(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, h: float, n := 16, bevel := 0.004) -> void:
	k.mat(c, 0.58, 0.46).push_dir(p, axis).cyl(r, h, n, bevel).pop()


static func _ring(k: MeshKit, c: Color, p: Vector3, axis: Vector3, r: float, wire: float, n := 24) -> void:
	k.mat(c, 0.53, 0.48).push_dir(p, axis).torus(r, wire, n, 8).pop()


static func _bolt(k: MeshKit, p: Vector3, axis: Vector3, r := 0.014, c := BLANK) -> void:
	k.mat(c, 0.78, 0.39).bolt(p - axis * r * 0.27, axis, r)


static func _leitung(k: MeshKit, c: Color, path: PackedVector3Array, r: float, sides := 8) -> void:
	k.mat(c, 0.12, 0.67).tube(path, r, sides, true)


static func _huelse(k: MeshKit, c: Color, p: Vector3, axis: Vector3, outer: float, inner: float, length: float, sides := 20) -> void:
	var h := length * 0.5
	var b := minf(0.006, minf((outer - inner) * 0.2, h * 0.23))
	k.mat(c, 0.57, 0.48).push_dir(p, axis)
	k.lathe(PackedVector2Array([
		Vector2(outer - b, -h),
		Vector2(outer, -h + b),
		Vector2(outer, h - b),
		Vector2(outer - b, h),
		Vector2(inner + b, h),
		Vector2(inner, h - b),
		Vector2(inner, -h + b),
		Vector2(inner + b, -h),
		Vector2(outer - b, -h)
	]), sides, 32.0)
	k.pop()


# Geschlossene, in das Schild eingelassene Schriftstege.
# Blickrichtung des Lesers ist lokal +Z.
static func _schrift(k: MeshKit, p: Vector3, word: String, height: float, c: Color) -> void:
	var px := height / 7.0
	var width := float(word.length() * 6 - 1)
	k.mat(c, 0.16, 0.64)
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
				k.box(Vector3(px * 0.97, px * float(last - row + 1), 0.03), 0.0, p + Vector3(x, y, 0.009))
				row = last + 1


static func _griff(k: MeshKit, p: Vector3, width: float, reach: float, r: float, c := EISEN) -> void:
	var w := width * 0.5
	var bend := minf(reach * 0.4, width * 0.15)
	k.push(p)
	_leitung(k, c, PackedVector3Array([
		Vector3(-w, 0, 0.009),
		Vector3(-w, 0, -reach + bend),
		Vector3(-w + bend * 0.293, 0, -reach + bend * 0.293),
		Vector3(-w + bend, 0, -reach),
		Vector3(w - bend, 0, -reach),
		Vector3(w - bend * 0.293, 0, -reach + bend * 0.293),
		Vector3(w, 0, -reach + bend),
		Vector3(w, 0, 0.009)
	]), r, 8)
	k.pop()


# Lüftungskanäle. Je zwei umlaufende Konturen pro Station.
# Die beiden Stirnringe schließen ausschließlich die Wandstärke.

static func _kanalhaut(k: MeshKit, bogen: bool) -> void:
	var outer := MeshKit.round_rect(0.62, 0.62, 0.105, 5)
	var inner := MeshKit.round_rect(0.54, 0.54, 0.065, 5)
	var count := outer.size()
	var points := PackedVector3Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	var stations := PackedFloat32Array()
	if bogen:
		for i: int in 17:
			stations.push_back(PI * 0.5 * float(i) / 16.0)
	else:
		stations = PackedFloat32Array([
			-1.465, -1.16, -0.78, -0.52, -0.34,
			-0.21, -0.08, 0.07, 0.24, 0.48, 0.92, 1.465
		])
	for j: int in stations.size():
		var t := stations[j]
		for layer: int in 2:
			var outline := outer if layer == 0 else inner
			for i: int in count:
				var q := outline[i]
				var v := Vector3.ZERO
				var paint := LACK if layer == 0 else DATEN
				if bogen:
					var radial := Vector3(-cos(t), 0, -sin(t))
					v = Vector3(0.47, 0, 0.47) + radial * (0.67 + q.x) + U * q.y
					if layer == 0 and j >= 7 and j <= 9:
						paint = GRAU
					if layer == 0 and j == 12 and q.y < -0.23:
						paint = ROST
				else:
					# Eingedrückte rechte Seitenwand mit versetzter Knicklinie.
					var zdist := (t + 0.21 + q.y * 0.29) / 0.39
					var weight := maxf(0.0, 1.0 - zdist * zdist)
					var side := clampf((q.x - 0.13) / 0.13, 0.0, 1.0)
					var dent := weight * side * (0.092 - q.y * 0.075)
					v = Vector3(q.x - dent, q.y - dent * 0.19, t)
					if layer == 0 and dent > 0.045:
						paint = GRAU
					if layer == 0 and dent > 0.075 and q.y < 0.0:
						paint = ROST
				points.push_back(v)
				colors.push_back(paint)
	var stride := count * 2
	for j: int in range(stations.size() - 1):
		for i: int in count:
			var a := j * stride + i
			var b := j * stride + (i + 1) % count
			var d := a + stride
			var e := b + stride
			indices.append_array(PackedInt32Array([a, d, e, a, e, b]))
			indices.append_array(PackedInt32Array([
				a + count, b + count, e + count,
				a + count, e + count, d + count
			]))
	var end := (stations.size() - 1) * stride
	for i: int in count:
		var j := (i + 1) % count
		indices.append_array(PackedInt32Array([
			i, j, j + count, i, j + count, i + count,
			end + i, end + j + count, end + j,
			end + i, end + i + count, end + j + count
		]))
	k.mat(LACK, 0.36, 0.61).raw(points, indices, 36.0, colors)


# Lokales +Z zeigt aus dem Kanal. Die Dichtung bleibt innerhalb des Flansches.
static func _kanalflansch(k: MeshKit, p: Vector3, yaw: float, damaged := false) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.mat(STAHL, 0.62, 0.48).push(F * 0.035)
	k.frame(MeshKit.round_rect(0.70, 0.70, 0.098, 5), MeshKit.round_rect(0.54, 0.54, 0.065, 5), 0.07)
	k.pop()
	k.mat(GUMMI, 0.06, 0.76).push(F * 0.071)
	k.frame(MeshKit.round_rect(0.655, 0.655, 0.105, 5), MeshKit.round_rect(0.553, 0.553, 0.068, 5), 0.034)
	k.pop()
	for s: float in [-1.0, 1.0]:
		for a: float in [-1.0, 1.0]:
			var color := ROST if damaged and s > 0.0 and a < 0.0 else BLANK
			_bolt(k, Vector3(s * 0.285, a * 0.285, -0.07), F, 0.017, color)
	k.pop()


static func _kanalband(k: MeshKit, p: Vector3, yaw: float, c: Color, width: float, clasp: bool) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.mat(c, 0.48, 0.53)
	k.frame(MeshKit.round_rect(0.65, 0.65, 0.116, 5), MeshKit.round_rect(0.586, 0.586, 0.084, 5), width)
	if clasp:
		_b(k, EISEN, Vector3(-0.318, 0.058, 0), Vector3(0.046, 0.147, width + 0.026), 0.009)
		_b(k, BLANK, Vector3(-0.335, 0.058, 0), Vector3(0.03, 0.085, width * 0.68), 0.005)
		for y: float in [0.006, 0.11]:
			_c(k, ROST if y < 0.02 else BLANK, Vector3(-0.332, y, 0), X, 0.012, 0.034, 6, 0.002)
	k.pop()


static func _luftkanal(k: MeshKit) -> void:
	_kanalhaut(k, false)
	_kanalflansch(k, Z * 1.5, 0.0)
	_kanalflansch(k, F * 1.5, 180.0, true)
	for z: float in [-1.08, 0.34, 1.09]:
		_kanalband(k, Z * z, 0.0, STAHL if z < 1.0 else GRAU, 0.075, true)
	_kanalband(k, F * 0.745, 0.0, WASSER, 0.155, false)
	# Verformte Bördelnaht auf der eingedrückten Seite.
	_leitung(k, ROST, PackedVector3Array([
		Vector3(0.302, -0.144, -0.61),
		Vector3(0.285, -0.147, -0.46),
		Vector3(0.237, -0.155, -0.33),
		Vector3(0.215, -0.161, -0.19),
		Vector3(0.239, -0.151, 0.015),
		Vector3(0.301, -0.144, 0.20)
	]), 0.016, 8)


static func _luftkanal_bogen(k: MeshKit) -> void:
	_kanalhaut(k, true)
	_kanalflansch(k, Vector3(-0.20, 0, 0.55), 0.0, true)
	_kanalflansch(k, Vector3(0.55, 0, -0.20), 90.0)
	# Radiale Falze der gepressten Bogensegmente.
	for i: int in 3:
		var a := deg_to_rad(22.5 + float(i) * 22.5)
		var center := Vector3(0.47 - 0.67 * cos(a), 0, 0.47 - 0.67 * sin(a))
		var color := WASSER if i == 1 else STAHL
		_kanalband(k, center, -rad_to_deg(a), color, 0.088 if i == 1 else 0.045, false)
	# Verschraubte Reparaturlasche auf dem Scheitel.
	k.push(Vector3(-0.004, 0.311, -0.004), Vector3(0, -45, 0))
	_b(k, GRAU, Vector3.ZERO, Vector3(0.29, 0.042, 0.19), 0.012)
	for x: float in [-0.105, 0.105]:
		for z: float in [-0.059, 0.059]:
			_bolt(k, Vector3(x, 0.021, z), U, 0.013, ROST if x < 0.0 else BLANK)
	k.pop()


# Druckbehälter mit gewölbten Böden, zwei Spannringen und Pegelrohr.

static func _wassertank(k: MeshKit) -> void:
	k.mat(LACK, 0.32, 0.62).push_dir(Vector3.ZERO, Z)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.665),
		Vector2(0.22, -1.655),
		Vector2(0.42, -1.616),
		Vector2(0.61, -1.54),
		Vector2(0.766, -1.43),
		Vector2(0.868, -1.295),
		Vector2(0.921, -1.155),
		Vector2(0.937, -1.005),
		Vector2(0.937, 1.24),
		Vector2(0.921, 1.39),
		Vector2(0.866, 1.532),
		Vector2(0.767, 1.66),
		Vector2(0.617, 1.768),
		Vector2(0.436, 1.842),
		Vector2(0.23, 1.886),
		Vector2(0, 1.90)
	]), 36, 42.0)
	k.pop()
	for z: float in [-0.86, 1.08]:
		_c(k, GUMMI, Z * z, Z, 0.96, 0.232, 32, 0.013)
		_c(k, WASSER, Z * z, Z, 0.981, 0.174, 32, 0.012)
		for s: float in [-1.0, 1.0]:
			_c(k, STAHL, Z * (z + s * 0.103), Z, 0.97, 0.037, 32, 0.006)
		for i: int in 4:
			k.push(Z * z, Vector3(0, 0, 45.0 + i * 90.0))
			_b(k, EISEN, Vector3(0, 0.976, 0), Vector3(0.155, 0.047, 0.193), 0.01)
			_bolt(k, Vector3(0, 0.9995, 0), U, 0.019)
			k.pop()
	for z: float in [-1.063, 1.295]:
		_ring(k, GRAU, Z * z, Z, 0.928, 0.019, 32)
	# Zentraler Anschluss mit offener blauer Muffe und tief liegendem Boden.
	_c(k, STAHL, F * 1.652, F, 0.286, 0.092, 24, 0.013)
	_huelse(k, WASSER, F * 1.775, F, 0.171, 0.108, 0.25, 24)
	_huelse(k, EISEN, F * 1.824, F, 0.241, 0.136, 0.078, 24)
	_huelse(k, WASSER, F * 1.873, F, 0.192, 0.108, 0.054, 24)
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_bolt(k, Vector3(cos(a) * 0.211, sin(a) * 0.211, -1.863), F, 0.014, ROST if i == 5 else BLANK)
	# Flaches, eingespanntes Mannloch.
	_c(k, EISEN, Vector3(0, 0.897, 0.10), U, 0.304, 0.116, 24, 0.012)
	_c(k, GUMMI, Vector3(0, 0.946, 0.10), U, 0.283, 0.036, 24, 0.004)
	_c(k, GRAU, Vector3(0, 0.964, 0.10), U, 0.266, 0.058, 24, 0.008)
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_bolt(k, Vector3(0.234 * cos(a), 0.993, 0.10 + 0.234 * sin(a)), U, 0.008)
	_b(k, STAHL, Vector3(0, 0.98, 0.10), Vector3(0.32, 0.04, 0.065), 0.008)
	# Seitlich senkrechtes Füllstandrohr mit Rückführungen.
	for y: float in [-0.48, 0.48]:
		_c(k, STAHL, Vector3(0.875, y, -0.487), X, 0.054, 0.193, 12, 0.006)
		_c(k, EISEN, Vector3(0.945, y, -0.487), U, 0.055, 0.108, 12, 0.006)
	_c(k, GLAS, Vector3(0.948, 0, -0.487), U, 0.034, 0.95, 16, 0.004)
	_c(k, WASSER, Vector3(0.948, -0.237, -0.487), U, 0.039, 0.427, 16, 0.004)
	_c(k, BLANK, Vector3(0.948, -0.024, -0.487), U, 0.044, 0.038, 12, 0.003)
	_b(k, EISEN, Vector3(0.904, 0, -0.399), Vector3(0.078, 0.89, 0.101), 0.012)
	for i: int in 11:
		_b(k, KERAMIK, Vector3(0.945, -0.4 + i * 0.08, -0.405), Vector3(0.034, 0.012, 0.059 if i % 5 == 0 else 0.034), 0.002)
	# Emaille-Schilder auf den beiden Längsseiten.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.93, 0, 0.275), Vector3(0, -s * 90.0, 0))
		_b(k, STAHL, Vector3.ZERO, Vector3(1.075, 0.312, 0.091), 0.022)
		_b(k, EISEN, Vector3(0, 0, -0.042), Vector3(1.016, 0.259, 0.044), 0.012)
		_schrift(k, Vector3(0, 0, -0.064), "WASSER", 0.164, KERAMIK)
		k.pop()
	# Definierte Auflagepunkte der beiden Spannreifen.
	for z: float in [-0.86, 1.08]:
		for s: float in [-1.0, 1.0]:
			_b(k, STAHL, Vector3(s * 0.974, 0, z), Vector3(0.052, 0.164, 0.128), 0.009)
		_b(k, EISEN, Vector3(0, -0.974, z), Vector3(0.17, 0.052, 0.136), 0.008)


# Schaltschrank mit angeschlagener linker Tür und offenem rechten Feld.

static func _schuetz(k: MeshKit, p: Vector3, burned: bool) -> void:
	k.push(p)
	_b(k, GUMMI, Vector3.ZERO, Vector3(0.191, 0.262, 0.084), 0.014)
	_b(k, GRAU if burned else KERAMIK, Vector3(0, 0, -0.057), Vector3(0.165, 0.208, 0.068), 0.011)
	_b(k, EISEN, Vector3(0, -0.018, -0.089), Vector3(0.126, 0.103, 0.047), 0.008)
	_b(k, ROST if burned else STAHL, Vector3(0, -0.012, -0.11), Vector3(0.075, 0.058, 0.033), 0.005)
	for x: float in [-0.052, 0.0, 0.052]:
		for y: float in [-0.107, 0.107]:
			_c(k, BLANK if not burned else KUPFER, Vector3(x, y, -0.063), F, 0.012, 0.037, 6, 0.002)
	k.pop()


static func _kabelbruch(k: MeshKit, p: Vector3, path: PackedVector3Array, c: Color) -> void:
	k.push(p)
	_leitung(k, c, MeshKit.smooth_points(path, 3), 0.022, 10)
	var tip := path[path.size() - 1]
	var dir := (tip - path[path.size() - 2]).normalized()
	var basis := MeshKit.basis_y(dir)
	for i: int in 5:
		var a := TAU * float(i) / 5.0
		var spread := basis.x * cos(a) + basis.z * sin(a)
		var length := 0.044 + 0.013 * float(i % 3)
		_leitung(k, KUPFER if i != 3 else BLANK, PackedVector3Array([
			tip - dir * 0.016 + spread * 0.006,
			tip + dir * 0.009 + spread * 0.009,
			tip + dir * length * 0.65 + spread * 0.018,
			tip + dir * length + spread * (0.019 + 0.004 * i)
		]), 0.0048, 6)
	k.pop()


static func _schaltschrank(k: MeshKit) -> void:
	# Rücken und Sockel bilden durchgehende Montageflächen.
	_b(k, STAHL, Vector3(0, 0, 0.26), Vector3(1.2, 2.2, 0.08), 0.014)
	_b(k, DATEN, Vector3(0, 0, 0.218), Vector3(1.084, 2.04, 0.042), 0.009)
	_b(k, STAHL, Vector3(0, -1.043, 0.125), Vector3(1.18, 0.114, 0.33), 0.014)
	_b(k, LACK, Vector3(0, 1.051, 0.154), Vector3(1.182, 0.098, 0.266), 0.012)
	for s: float in [-1.0, 1.0]:
		_b(k, GRAU, Vector3(s * 0.56, 0, 0.153), Vector3(0.08, 2.13, 0.264), 0.012)
		_b(k, EISEN, Vector3(s * 0.548, 0, 0.031), Vector3(0.067, 2.016, 0.043), 0.006)
		_b(k, STROM, Vector3(s * 0.416, -0.015, 0.164), Vector3(0.063, 1.788, 0.078), 0.008)
		for y: float in [-0.82, -0.15, 0.61, 0.84]:
			_b(k, GUMMI, Vector3(s * 0.416, y, 0.161), Vector3(0.106, 0.074, 0.104), 0.008)
			_bolt(k, Vector3(s * 0.416, y, 0.109), F, 0.016)
	for i: int in 3:
		var y := 0.59 - float(i) * 0.365
		_b(k, BLANK, Vector3(0, y, 0.173), Vector3(0.798, 0.084, 0.065), 0.005)
		for s: float in [-1.0, 1.0]:
			_b(k, STROM, Vector3(s * 0.31, y + 0.058, 0.13), Vector3(0.217, 0.036, 0.04), 0.004)
		for j: int in 3:
			_schuetz(k, Vector3((j - 1) * 0.223, y, 0.119), i == 2 and j == 2)
	# Aufgerissener unterer Kabelbaum.
	_b(k, EISEN, Vector3(0, -0.814, 0.14), Vector3(0.721, 0.144, 0.142), 0.012)
	for i: int in 5:
		var x := -0.272 + i * 0.136
		_c(k, GUMMI, Vector3(x, -0.753, 0.105), U, 0.045, 0.114, 12, 0.005)
	_kabelbruch(k, Vector3(-0.272, -0.742, 0.105), PackedVector3Array([
		Vector3.ZERO, Vector3(0.015, 0.139, -0.028),
		Vector3(0.113, 0.242, -0.107), Vector3(0.188, 0.21, -0.155)
	]), STROM)
	_kabelbruch(k, Vector3(0.136, -0.742, 0.105), PackedVector3Array([
		Vector3.ZERO, Vector3(-0.024, 0.152, -0.059),
		Vector3(0.038, 0.268, -0.114), Vector3(0.128, 0.314, -0.146)
	]), DATEN)
	_kabelbruch(k, Vector3(0.272, -0.742, 0.105), PackedVector3Array([
		Vector3.ZERO, Vector3(0.05, 0.098, -0.01),
		Vector3(0.094, 0.18, -0.098), Vector3(0.058, 0.24, -0.161)
	]), STROM)
	for x: float in [-0.136, 0.0]:
		_leitung(k, DATEN, MeshKit.smooth_points(PackedVector3Array([
			Vector3(x, -0.735, 0.104),
			Vector3(x - 0.037, -0.59, 0.068),
			Vector3(x - 0.067, -0.396, 0.071),
			Vector3(x, -0.23, 0.102)
		]), 3), 0.02, 8)
	# Aussetzende Segmente der grünen Statusanzeige.
	# MeshKit speichert Emission statisch. Zeitliches Flackern erfordert
	# eine Animation des Materials durch das Spiel.
	_b(k, GUMMI, Vector3(0.244, 0.87, 0.138), Vector3(0.323, 0.137, 0.146), 0.012)
	_b(k, GLAS, Vector3(0.244, 0.87, 0.065), Vector3(0.271, 0.087, 0.037), 0.006)
	var levels := PackedFloat32Array([0.96, 0.14, 0.71, 0.0, 0.39, 0.91, 0.08])
	for i: int in 7:
		var light := levels[i]
		k.mat(LICHT if light > 0.1 else Color("365643"), 0.04, 0.25, light)
		k.box(Vector3(0.026, 0.054, 0.032), 0.004, Vector3(0.139 + i * 0.035, 0.87, 0.042))
	# Eine von zwei Türhälften ist aus den Angeln gerissen.
	# Die verbleibende Hälfte steht 35 Grad offen.
	var angle := 35.0
	var hinge_z := -0.3 + 0.56 * sin(deg_to_rad(angle)) + 0.023 * cos(deg_to_rad(angle))
	for y: float in [-0.843, 0.0, 0.843]:
		_c(k, ROST, Vector3(-0.551, y, hinge_z), U, 0.038, 0.169, 12, 0.005)
		_c(k, BLANK, Vector3(-0.551, y, hinge_z), U, 0.023, 0.206, 12, 0.003)
		_b(k, ROST, Vector3(0.55, y, 0.046), Vector3(0.073, 0.124, 0.095), 0.006)
	k.push(Vector3(-0.551, 0, hinge_z), Vector3(0, angle, 0))
	_b(k, LACK, Vector3(0.28, 0, 0), Vector3(0.56, 2.012, 0.046), 0.0)
	_b(k, GRAU, Vector3(0.268, 0, -0.019), Vector3(0.474, 1.88, 0.036), 0.011)
	_b(k, EISEN, Vector3(0.268, 0.632, -0.039), Vector3(0.365, 0.181, 0.036), 0.009)
	_schrift(k, Vector3(0.268, 0.632, -0.057), "440V", 0.085, KERAMIK)
	_b(k, ORANGE, Vector3(0.269, 0.487, -0.035), Vector3(0.37, 0.057, 0.034), 0.005)
	for i: int in 6:
		_b(k, DATEN, Vector3(0.25, -0.73 + i * 0.063, -0.035), Vector3(0.326, 0.032, 0.039), 0.005)
	_b(k, EISEN, Vector3(0.395, 0.016, -0.039), Vector3(0.087, 0.256, 0.044), 0.008)
	_b(k, BLANK, Vector3(0.395, 0.016, -0.063), Vector3(0.039, 0.196, 0.052), 0.006)
	k.pop()


# Verteilblock. Abgänge besitzen durchgehend offene Rohrmündungen.

static func _handrad(k: MeshKit, p: Vector3, c: Color, tilt: float) -> void:
	k.push(p, Vector3(0, 0, tilt))
	_ring(k, c, Vector3.ZERO, F, 0.129, 0.016, 20)
	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 60.0))
		_b(k, c, Vector3.ZERO, Vector3(0.258, 0.025, 0.03), 0.005)
		k.pop()
	_c(k, EISEN, Vector3.ZERO, F, 0.043, 0.056, 12, 0.005)
	_c(k, BLANK, F * 0.025, F, 0.025, 0.03, 6, 0.003)
	k.pop()


static func _manometer(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_c(k, EISEN, Vector3.ZERO, F, 0.14, 0.104, 24, 0.009)
	_c(k, KERAMIK, F * 0.05, F, 0.123, 0.033, 24, 0.004)
	_ring(k, BLANK, F * 0.056, F, 0.129, 0.011, 24)
	for i: int in 13:
		k.push(F * 0.059, Vector3(0, 0, -126.0 + i * 21.0))
		_b(k, TREIB if i < 3 else DATEN, Vector3(0, 0.093, 0), Vector3(0.008, 0.031 if i % 3 == 0 else 0.02, 0.03), 0.001)
		k.pop()
	k.push(F * 0.066, Vector3(0, 0, 108))
	_b(k, TREIB, Vector3(0, 0.034, 0), Vector3(0.012, 0.113, 0.034), 0.002)
	k.pop()
	_c(k, EISEN, F * 0.078, F, 0.017, 0.034, 10, 0.002)
	k.pop()


static func _rohrverteiler(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.026, 0.304), Vector3(1.708, 0.926, 0.092), 0.019)
	for y: float in [-0.405, 0.241]:
		_b(k, GRAU, Vector3(0, y, 0.23), Vector3(1.753, 0.094, 0.129), 0.012)
		for s: float in [-1.0, 1.0]:
			_bolt(k, Vector3(s * 0.811, y, 0.1655), F, 0.023)
	_c(k, GRAU, Vector3(0, 0.181, 0.05), X, 0.142, 1.716, 24, 0.011)
	for s: float in [-1.0, 1.0]:
		_c(k, STAHL, Vector3(s * 0.844, 0.181, 0.05), X, 0.177, 0.112, 20, 0.009)
		_c(k, EISEN, Vector3(s * 0.876, 0.181, 0.05), X, 0.117, 0.042, 16, 0.005)
		_b(k, STAHL, Vector3(s * 0.467, 0.187, 0.193), Vector3(0.139, 0.243, 0.171), 0.016)
	for i: int in 4:
		var x := -0.612 + i * 0.408
		var color := WASSER if i < 2 else TREIB
		k.push(Vector3(x, 0, 0.05))
		_huelse(k, GRAU, Vector3(0, -0.238, 0), U, 0.087, 0.049, 0.724, 16)
		_c(k, STAHL, Vector3(0, 0.064, 0), U, 0.116, 0.107, 16, 0.008)
		_c(k, GRAU, Vector3(0, -0.166, 0), U, 0.132, 0.224, 16, 0.018)
		_c(k, EISEN, Vector3(0, -0.166, -0.117), F, 0.083, 0.152, 12, 0.008)
		_c(k, BLANK, Vector3(0, -0.166, -0.253), F, 0.032, 0.219, 12, 0.004)
		_c(k, ROST if i == 2 else STAHL, Vector3(0, -0.166, -0.21), F, 0.066, 0.069, 8, 0.005)
		_handrad(k, Vector3(0, -0.166, -0.36), GRAU if i != 2 else ROST, 12.0 + i * 17.0)
		_huelse(k, color, Vector3(0, -0.388, 0), U, 0.101, 0.057, 0.112, 16)
		_huelse(k, EISEN, Vector3(0, -0.528, 0), U, 0.137, 0.058, 0.067, 16)
		_huelse(k, BLANK if i == 3 else STAHL, Vector3(0, -0.575, 0), U, 0.102, 0.049, 0.05, 16)
		_b(k, STAHL, Vector3(0, -0.392, 0.137), Vector3(0.124, 0.078, 0.162), 0.007)
		k.pop()
	_c(k, KUPFER, Vector3(0, 0.349, 0.013), U, 0.038, 0.212, 12, 0.004)
	_c(k, EISEN, Vector3(0, 0.355, 0.013), U, 0.063, 0.066, 6, 0.005)
	_manometer(k, Vector3(0, 0.46, -0.021))


# Sechs Stellplätze mit fünf verbliebenen Druckflaschen.

static func _druckflasche(k: MeshKit, x: float, index: int) -> void:
	k.push(Vector3(x, 0, -0.037))
	k.mat(LACK if index % 2 == 0 else GRAU, 0.41, 0.56)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.653),
		Vector2(0.078, -0.653),
		Vector2(0.105, -0.637),
		Vector2(0.119, -0.602),
		Vector2(0.122, -0.558),
		Vector2(0.122, 0.389),
		Vector2(0.118, 0.431),
		Vector2(0.104, 0.47),
		Vector2(0.079, 0.504),
		Vector2(0.043, 0.526),
		Vector2(0.037, 0.556),
		Vector2(0, 0.556)
	]), 16, 42.0)
	_c(k, EISEN, U * -0.609, U, 0.127, 0.087, 16, 0.006)
	_c(k, WASSER, U * 0.348, U, 0.126, 0.087, 16, 0.005)
	_c(k, STAHL, U * 0.535, U, 0.054, 0.06, 12, 0.005)
	_c(k, KUPFER, U * 0.589, U, 0.038, 0.091, 8, 0.004)
	_c(k, GUMMI, U * 0.643, U, 0.053, 0.04, 12, 0.005)
	_c(k, BLANK, Vector3(0.041, 0.585, 0), X, 0.023, 0.065, 8, 0.003)
	_b(k, EISEN, Vector3(0, 0.116, -0.115), Vector3(0.115, 0.18, 0.038), 0.008)
	_b(k, KERAMIK, Vector3(0, 0.132, -0.133), Vector3(0.078, 0.082, 0.031), 0.004)
	k.pop()


static func _druckflaschen(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.697, 0.014), Vector3(1.8, 0.106, 0.522), 0.015)
	_b(k, STAHL, Vector3(0, 0.694, 0.184), Vector3(1.8, 0.112, 0.182), 0.014)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.862, 0, 0.071), Vector3(0.076, 1.423, 0.382), 0.012)
		_b(k, GRAU, Vector3(s * 0.862, 0, -0.113), Vector3(0.062, 1.31, 0.061), 0.008)
	for y: float in [-0.389, 0.253]:
		_b(k, STAHL, Vector3(0, y, 0.203), Vector3(1.745, 0.114, 0.144), 0.012)
		_b(k, GUMMI, Vector3(0, y, 0.111), Vector3(1.678, 0.087, 0.071), 0.008)
	for i: int in 6:
		var x := -0.6875 + float(i) * 0.275
		_huelse(k, EISEN, Vector3(x, -0.615, -0.037), U, 0.134, 0.101, 0.094, 16)
		if i != 3:
			_druckflasche(k, x, i)
		else:
			# Leere Schelle mit frei einsehbarer Bohrung.
			for y: float in [-0.389, 0.253]:
				_huelse(k, ROST, Vector3(x, y, -0.037), U, 0.135, 0.101, 0.071, 20)
				_b(k, EISEN, Vector3(x, y, 0.105), Vector3(0.087, 0.065, 0.105), 0.008)
			_b(k, ROST, Vector3(x, 0.568, 0.153), Vector3(0.099, 0.207, 0.084), 0.009)
			_bolt(k, Vector3(x, 0.539, 0.111), F, 0.021)
	for y: float in [-0.389, 0.253]:
		_b(k, GUMMI, Vector3(0, y, -0.17), Vector3(1.741, 0.087, 0.039), 0.006)
		_b(k, DATEN, Vector3(0, y, -0.187), Vector3(1.727, 0.055, 0.034), 0.005)
		for s: float in [-1.0, 1.0]:
			_b(k, ORANGE, Vector3(s * 0.845, y, -0.177), Vector3(0.091, 0.131, 0.164), 0.011)
			_bolt(k, Vector3(s * 0.845, y, -0.259), F, 0.019)
		_b(k, STAHL, Vector3(-0.393, y, -0.212), Vector3(0.146, 0.115, 0.064), 0.01)
		_b(k, BLANK, Vector3(-0.393, y, -0.245), Vector3(0.084, 0.065, 0.06), 0.006)


# Kabelhaspel mit offenen Speichenwangen und durchgehender Wicklung.

static func _kabeltrommel(k: MeshKit) -> void:
	var hub := Vector3(0, 0.04, 0)
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(s * 0.386, -0.457, 0), Vector3(0.228, 0.078, 0.8), 0.012)
		_b(k, GUMMI, Vector3(s * 0.386, -0.479, 0), Vector3(0.177, 0.042, 0.751), 0.007)
	for s: float in [-1.0, 1.0]:
		var z := s * 0.343
		_b(k, STAHL, Vector3(0, -0.422, z), Vector3(0.885, 0.074, 0.086), 0.01)
		for side: float in [-1.0, 1.0]:
			var a := Vector3(side * 0.366, -0.417, z)
			var b := Vector3(side * 0.036, 0.045, z)
			k.push_dir((a + b) * 0.5, b - a)
			_b(k, GRAU, Vector3.ZERO, Vector3(0.071, a.distance_to(b) + 0.045, 0.075), 0.009)
			k.pop()
			_bolt(k, Vector3(side * 0.352, -0.412, z + s * 0.043), Z * s, 0.018)
		_c(k, EISEN, Vector3(0, 0.04, z), Z, 0.092, 0.094, 16, 0.007)
		_c(k, BLANK, Vector3(0, 0.04, s * 0.3775), Z, 0.055, 0.043, 12, 0.005)
		_c(k, ROST, Vector3(0, 0.04, s * 0.385), Z, 0.034, 0.03, 6, 0.003)
	_c(k, EISEN, hub, Z, 0.074, 0.746, 16, 0.006)
	_c(k, GRAU, hub, Z, 0.204, 0.521, 24, 0.012)
	for s: float in [-1.0, 1.0]:
		k.push(hub + Z * (s * 0.259))
		_huelse(k, STAHL, Vector3.ZERO, Z, 0.46, 0.384, 0.052, 32)
		_huelse(k, GRAU, Vector3.ZERO, Z, 0.413, 0.371, 0.065, 32)
		_c(k, STAHL, Vector3.ZERO, Z, 0.161, 0.086, 20, 0.009)
		for i: int in 6:
			k.push(Vector3.ZERO, Vector3(0, 0, i * 60.0 + 13.0))
			_b(k, ROST if s < 0.0 and i == 4 else GRAU, Vector3(0, 0.267, 0), Vector3(0.067, 0.265, 0.048), 0.008)
			_bolt(k, Vector3(0, 0.126, s * 0.043), Z * s, 0.014)
			k.pop()
		k.pop()
	# Zwei Lagen, die äußere nur teilweise belegt.
	var path := PackedVector3Array()
	var steps := 20
	for i: int in range(8 * steps + 1):
		var f := float(i) / float(steps)
		var a := TAU * f
		path.push_back(Vector3(0.226 * cos(a), 0.04 + 0.226 * sin(a), -0.207 + f * 0.051))
	for i: int in range(1, steps + 1):
		var f := float(i) / float(steps)
		var a := TAU * f
		var r := 0.226 + 0.049 * f
		path.push_back(Vector3(r * cos(a), 0.04 + r * sin(a), 0.201 - 0.023 * f))
	for i: int in range(1, 4 * steps + 1):
		var f := float(i) / float(steps)
		var a := TAU * f
		path.push_back(Vector3(0.275 * cos(a), 0.04 + 0.275 * sin(a), 0.178 - f * 0.052))
	# Loses Ende läuft tangential aus der letzten Windung.
	path.append_array(PackedVector3Array([
		Vector3(0.276, 0.127, -0.035),
		Vector3(0.303, 0.219, -0.045),
		Vector3(0.361, 0.283, -0.064),
		Vector3(0.425, 0.278, -0.087),
		Vector3(0.458, 0.213, -0.101),
		Vector3(0.463, 0.106, -0.119),
		Vector3(0.446, -0.014, -0.14),
		Vector3(0.419, -0.106, -0.155)
	]))
	_leitung(k, GUMMI, path, 0.026, 8)
	var tip := path[path.size() - 1]
	var dir := (tip - path[path.size() - 2]).normalized()
	_c(k, DATEN, tip - dir * 0.012, dir, 0.034, 0.065, 12, 0.003)
	_c(k, KUPFER, tip + dir * 0.028, dir, 0.017, 0.043, 10, 0.002)


# Sattel. Kreismittelpunkt der Auflage liegt 0.94 m über dem Ursprung.
# Die innere Kontur des Gummis hat exakt Radius 1.08 m.

static func _sattelkontur(r: float, half_angle: float, segments: int) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i: int in segments + 1:
		var a := deg_to_rad(half_angle * (2.0 * float(i) / float(segments) - 1.0))
		result.push_back(Vector2(r * sin(a), 0.94 - r * cos(a)))
	return result


static func _tankbock(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, -0.389, 0), Vector3(2.6, 0.122, 0.5), 0.017)
	_b(k, EISEN, Vector3(0, -0.332, 0), Vector3(2.375, 0.077, 0.413), 0.012)
	var steel_arc := _sattelkontur(1.125, 59.0, 28)
	var body := PackedVector2Array([
		Vector2(-1.174, -0.354),
		Vector2(1.174, -0.354),
		Vector2(1.174, 0.248),
		Vector2(1.107, 0.358),
		Vector2(1.022, 0.374)
	])
	for i: int in range(steel_arc.size() - 1, -1, -1):
		body.push_back(steel_arc[i])
	body.append_array(PackedVector2Array([
		Vector2(-1.022, 0.374),
		Vector2(-1.107, 0.358),
		Vector2(-1.174, 0.248)
	]))
	k.mat(GRAU, 0.49, 0.58).extrude(body, 0.236, 0.012, 34.0)
	# Durchgehende, geschlossene Elastomerauflage.
	var rubber := _sattelkontur(1.08, 59.0, 32)
	var down := _sattelkontur(1.141, 59.0, 32)
	down.reverse()
	rubber.append_array(down)
	k.mat(GUMMI, 0.04, 0.82).extrude(rubber, 0.419, 0.005, 35.0)
	# Zwei seitliche Tragwangen unter dem Gummibett.
	for s: float in [-1.0, 1.0]:
		k.push(Z * (s * 0.162))
		var cheek := _sattelkontur(1.128, 58.0, 24)
		var underside := _sattelkontur(1.199, 58.0, 24)
		underside.reverse()
		cheek.append_array(underside)
		k.mat(STAHL, 0.61, 0.51).extrude(cheek, 0.077, 0.006, 34.0)
		k.pop()
		for x: float in [-0.86, -0.57, 0.0, 0.57, 0.86]:
			var top := 0.94 - sqrt(1.151 * 1.151 - x * x)
			var bottom := -0.337
			_b(k, STAHL, Vector3(x, (top + bottom) * 0.5, s * 0.148), Vector3(0.078, top - bottom + 0.039, 0.156), 0.009)
			_bolt(k, Vector3(x, bottom + 0.052, s * 0.226), Z * s, 0.022)
	for s: float in [-1.0, 1.0]:
		# Seitliche Spannlaschen mit vollständig durchbrochenem Langloch.
		k.push(Vector3(s * 1.112, 0.283, 0))
		k.mat(ORANGE, 0.42, 0.51)
		k.frame(MeshKit.round_rect(0.213, 0.334, 0.047, 5), MeshKit.round_rect(0.095, 0.174, 0.042, 5), 0.136)
		k.pop()
		_b(k, ORANGE, Vector3(s * 1.112, 0.106, 0), Vector3(0.212, 0.142, 0.252), 0.018)
		for a: float in [-1.0, 1.0]:
			_c(k, EISEN, Vector3(s * 1.112, 0.101, a * 0.135), Z, 0.063, 0.054, 12, 0.006)
			_c(k, BLANK, Vector3(s * 1.112, 0.101, a * 0.165), Z, 0.036, 0.044, 6, 0.004)
		for z: float in [-0.167, 0.167]:
			_bolt(k, Vector3(s * 1.231, -0.328, z), U, 0.032, ROST if s < 0.0 and z > 0.0 else BLANK)


# Filterkassetten mit gefalteten Lamellen, Griffen und Führungsschuhen.

static func _kassette(k: MeshKit, p: Vector3, pulled: bool, index: int) -> void:
	k.push(p)
	# Lokale Front bei z = 0, Kassettenkörper nach hinten.
	k.mat(STAHL, 0.53, 0.54).push(Z * 0.188)
	k.frame(MeshKit.round_rect(0.454, 0.568, 0.031, 3), MeshKit.round_rect(0.376, 0.485, 0.018, 3), 0.376)
	k.pop()
	k.mat(GRAU if pulled else LACK, 0.36, 0.6).push(Z * 0.017)
	k.frame(MeshKit.round_rect(0.474, 0.586, 0.035, 3), MeshKit.round_rect(0.368, 0.452, 0.019, 3), 0.052)
	k.pop()
	_b(k, GUMMI, Vector3(0, 0, 0.202), Vector3(0.394, 0.496, 0.065), 0.008)
	# Alternierende Schräglage der tiefen Filterfalten.
	for j: int in 9:
		var x := -0.16 + j * 0.04
		var angle := 10.0 if j % 2 == 0 else -10.0
		if pulled and j == 6:
			angle = 19.0
		k.push(Vector3(x, 0.009, 0.105), Vector3(0, angle, 0))
		_b(k, GRAU if j % 3 == 0 else LACK, Vector3.ZERO, Vector3(0.031, 0.454, 0.154), 0.004)
		k.pop()
	for y: float in [-0.111, 0.126]:
		_b(k, EISEN, Vector3(0, y, 0.022), Vector3(0.403, 0.033, 0.042), 0.004)
	for s: float in [-1.0, 1.0]:
		_b(k, EISEN, Vector3(s * 0.207, 0, 0.19), Vector3(0.052, 0.067, 0.342), 0.006)
		_bolt(k, Vector3(s * 0.197, 0.252, -0.009), F, 0.011, ROST if pulled and s > 0.0 else BLANK)
	_b(k, DATEN, Vector3(0, -0.251, -0.007), Vector3(0.308, 0.065, 0.043), 0.006)
	_griff(k, Vector3(0, -0.251, -0.025), 0.212, 0.058, 0.017, ORANGE if pulled else BLANK)
	_b(k, STAHL, Vector3(0, 0.254, -0.008), Vector3(0.173, 0.068, 0.036), 0.005)
	_schrift(k, Vector3(0, 0.254, -0.026), "F" + str(index + 1), 0.045, KERAMIK)
	if pulled:
		# Ein aufgebogener Führungsschuh und die sichtbare Dichtung.
		_b(k, GUMMI, Vector3(0, 0.277, 0.216), Vector3(0.409, 0.036, 0.073), 0.006)
		k.push(Vector3(0.222, -0.119, 0.169), Vector3(0, -6, 0))
		_b(k, ROST, Vector3.ZERO, Vector3(0.04, 0.072, 0.218), 0.006)
		k.pop()
	k.pop()


static func _filterkasten(k: MeshKit) -> void:
	# Rückwand und linker Filterrahmen.
	_b(k, STAHL, Vector3(-0.173, 0, 0.362), Vector3(1.054, 1.4, 0.076), 0.014)
	_b(k, DATEN, Vector3(-0.173, 0, 0.301), Vector3(0.981, 1.293, 0.067), 0.012)
	for s: float in [-1.0, 1.0]:
		_b(k, GRAU, Vector3(-0.173, s * 0.663, 0.117), Vector3(1.054, 0.074, 0.534), 0.012)
		_b(k, STAHL, Vector3(-0.173 + s * 0.494, 0, 0.123), Vector3(0.066, 1.32, 0.532), 0.009)
		_b(k, EISEN, Vector3(-0.173, s * 0.653, -0.141), Vector3(1.027, 0.049, 0.043), 0.006)
	_b(k, STAHL, Vector3(-0.173, 0, 0.092), Vector3(0.054, 1.312, 0.479), 0.008)
	_b(k, STAHL, Vector3(-0.173, 0, 0.096), Vector3(1.008, 0.063, 0.483), 0.008)
	# Vier unabhängige Einschübe. Rechts oben fehlt der Verriegelungsstift.
	for row: int in 2:
		for col: int in 2:
			var pulled := row == 1 and col == 1
			var x := -0.421 + col * 0.496
			var y := -0.316 + row * 0.632
			var z := -0.30 if pulled else -0.112
			_kassette(k, Vector3(x, y, z), pulled, row * 2 + col)
			for s: float in [-1.0, 1.0]:
				_b(k, EISEN, Vector3(x + s * 0.219, y - 0.252, 0.108), Vector3(0.045, 0.059, 0.443), 0.005)
	# Hohler seitlicher Sammelraum. Die offene Stirnseite besitzt
	# denselben Querschnitt und dieselbe Dichtung wie die Luftkanäle.
	for s: float in [-1.0, 1.0]:
		_b(k, GRAU, Vector3(0.45, s * 0.315, 0.03), Vector3(0.308, 0.066, 0.626), 0.01)
		_b(k, LACK, Vector3(0.451, 0, 0.03 + s * 0.303), Vector3(0.306, 0.588, 0.065), 0.009)
	k.push(Vector3(0.535, 0, 0.03), Vector3(0, 90, 0))
	k.mat(LACK, 0.39, 0.58)
	k.frame(MeshKit.round_rect(0.62, 0.62, 0.105, 5), MeshKit.round_rect(0.54, 0.54, 0.065, 5), 0.238)
	k.pop()
	_kanalflansch(k, Vector3(0.7, 0, 0.03), 90.0, true)
	_kanalband(k, Vector3(0.529, 0, 0.03), 90.0, WASSER, 0.086, false)
	# Dreieckige Aussteifungen zwischen Stutzen und Kassettengehäuse.
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.185, 0.244]:
			k.push(Vector3(0, 0, z))
			k.mat(STAHL, 0.54, 0.54)
			k.extrude(PackedVector2Array([
				Vector2(0.302, s * 0.297),
				Vector2(0.527, s * 0.297),
				Vector2(0.527, s * 0.355),
				Vector2(0.354, s * 0.583),
				Vector2(0.302, s * 0.583)
			]), 0.052, 0.006)
			k.pop()
		_bolt(k, Vector3(0.318, s * 0.599, -0.143), F, 0.015)

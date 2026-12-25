extends RefCounted
## models/marder_anzug.gd
## Gelenklokale Netze fuer den Schiffsmarder.
## Alle Schnittmuster und Profile sind in Millimetern angegeben.
## Die gemeinsame Laengsachse ist +Z, bei Gliedern nach -Y gedreht.

const SUIT := Color("bcb6a4")
const LIGHT := Color("cac4b3")
const CANVAS := Color("aaa99c")
const QUILT := Color("a5a292")
const THREAD := Color("827f72")
const UNDER := Color("2b3036")
const WEB := Color("414543")
const OLIVE := Color("6b6f5e")
const ORANGE := Color("d0632f")
const STEEL := Color("8a9196")
const IRON := Color("484b4b")
const TANK := Color("a6aaa1")
const CUTTER := Color("c8743a")
const GLOW := Color("7fd3d0")
const FUR := Color("7a4e31")
const DARK := Color("3d2a20")
const CREAM := Color("e6cfa6")
const PAD := Color("2a2023")
const HORN := Color("927b60")
const DIRT := Color("685a46")

const CHEST := 0
const WAIST := 1
const PELVIS := 2
const NECK := 3
const ARM := 4
const FOREARM := 5
const THIGH := 6
const SHIN := 7
const SOCKET := 8
const PAW := 9

const HALF_PI := PI * 0.5
const MM := Vector3(0.001, 0.001, 0.001)
const TURN := Vector3(90.0, 0.0, 0.0)


class Haut:
	var kind: int
	var profile: Array[Vector4]
	var lo: float
	var hi: float
	var side: float
	var rings: int
	var sides: int
	var length: float
	var zz := PackedFloat32Array()
	var points := PackedVector3Array()
	var colors := PackedColorArray()

	func _init(
		p_kind: int,
		p_profile: Array[Vector4],
		p_lo: float,
		p_hi: float,
		p_side: float,
		p_rings: int,
		p_sides: int,
		p_length: float = 0.0
	) -> void:
		kind = p_kind
		profile = p_profile
		lo = p_lo
		hi = p_hi
		side = p_side
		rings = p_rings
		sides = p_sides
		length = p_length


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"chest", "waist", "pelvis", "neck",
		"arm_l", "arm_r", "forearm_l", "forearm_tool",
		"thigh_l", "thigh_r", "shin_l", "shin_r",
		"hand_l", "hand_r", "foot_l", "foot_r",
		"griff_l", "griff_r"
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var side := -1.0 if id.ends_with("_l") else 1.0
	k.push(Vector3.ZERO, Vector3.ZERO, MM)
	match id:
		"chest":
			_chest(k)
		"waist":
			_waist(k)
		"pelvis":
			_pelvis(k)
		"neck":
			_neck(k)
		"arm_l", "arm_r":
			_arm(k, side)
		"forearm_l", "forearm_tool":
			_forearm(k, side, id == "forearm_tool")
		"thigh_l", "thigh_r":
			_thigh(k, side)
		"shin_l", "shin_r":
			_shin(k, side)
		"hand_l", "hand_r", "foot_l", "foot_r", "griff_l", "griff_r":
			_paw(k, side, id.begins_with("foot"), id.begins_with("griff"))
		_:
			push_error("Unbekanntes Anzugteil: " + id)
	k.pop()
	return k


# ---------------------------------------------------------------------------
# Profile, Anatomie und Stoff
# ---------------------------------------------------------------------------

static func _g(x: float, center: float, width: float) -> float:
	var d := (x - center) / width
	return exp(-0.5 * d * d)


static func _shade(c: Color, f: float) -> Color:
	return Color(
		clampf(c.r * f, 0.0, 1.0),
		clampf(c.g * f, 0.0, 1.0),
		clampf(c.b * f, 0.0, 1.0),
		1.0
	)


static func _slope(a: float, b: float, c: float, ha: float, hb: float) -> float:
	var da := (b - a) / ha
	var db := (c - b) / hb
	if da * db <= 0.0:
		return 0.0
	var wa := 2.0 * hb + ha
	var wb := hb + 2.0 * ha
	return (wa + wb) / (wa / da + wb / db)


## Vector4(Laengsposition, Halbmesser X, Halbmesser Y, Versatz Y).
static func _profile(p: Array[Vector4], z: float) -> Vector3:
	var last := p.size() - 1
	var first: Vector4 = p[0]
	var end: Vector4 = p[last]
	if z <= first.x:
		return Vector3(first.y, first.z, first.w)
	if z >= end.x:
		return Vector3(end.y, end.z, end.w)

	var j := 0
	while j < last - 1 and z > p[j + 1].x:
		j += 1
	var a: Vector4 = p[maxi(0, j - 1)]
	var b: Vector4 = p[j]
	var c: Vector4 = p[j + 1]
	var d: Vector4 = p[mini(last, j + 2)]
	var h := c.x - b.x
	var t := (z - b.x) / h
	var t2 := t * t
	var t3 := t2 * t
	var result := Vector3.ZERO

	for axis in 3:
		var q := axis + 1
		var m0 := (c[q] - b[q]) / h
		var m1 := m0
		if j > 0:
			m0 = _slope(a[q], b[q], c[q], b.x - a.x, h)
		if j + 1 < last:
			m1 = _slope(b[q], c[q], d[q], h, d.x - c.x)
		result[axis] = (
			(2.0 * t3 - 3.0 * t2 + 1.0) * b[q]
			+ (t3 - 2.0 * t2 + t) * h * m0
			+ (-2.0 * t3 + 3.0 * t2) * c[q]
			+ (t3 - t2) * h * m1
		)
	return result


static func _section(h: Haut, z: float) -> Vector3:
	var first: Vector4 = h.profile[0]
	var last: Vector4 = h.profile[h.profile.size() - 1]
	if z < first.x:
		var u := clampf((first.x - z) / maxf(first.x - h.lo, 0.001), 0.0, 1.0)
		var f := sqrt(maxf(0.0, 1.0 - u * u))
		return Vector3(first.y * f, first.z * f, first.w)
	if z > last.x:
		var u := clampf((z - last.x) / maxf(h.hi - last.x, 0.001), 0.0, 1.0)
		var f := sqrt(maxf(0.0, 1.0 - u * u))
		return Vector3(last.y * f, last.z * f, last.w)
	return _profile(h.profile, z)


## Schmale Mulde mit zwei verschieden hohen, weichen Stofflippen.
static func _crease(z: float, center: float, width: float) -> float:
	return (
		-1.0 * _g(z, center, width)
		+ 0.68 * _g(z, center - 1.55 * width, 1.12 * width)
		+ 0.37 * _g(z, center + 1.8 * width, 1.3 * width)
	)


static func _fold(h: Haut, z: float, a: float) -> float:
	var x := cos(a) * h.side
	var y := sin(a)
	var f := 0.0
	match h.kind:
		CHEST:
			f += 2.9 * _crease(z, 115.0 + 17.0 * x * x + 12.0 * y, 9.0)
			f += 2.4 * _crease(z, 79.0 + 24.0 * y - 9.0 * x * x, 11.0)
			f += 3.6 * _crease(z, -116.0 + 54.0 * y, 12.0) * _g(y, -0.22, 0.36)
			f += 2.1 * _crease(z, -155.0 - 20.0 * y, 9.0) * maxf(-y, 0.0)
			f *= 1.0 - smoothstep(131.0, 164.0, z)
		WAIST:
			var rib := 12.0 * a + 0.58 * sin(z * 0.025 + 2.0 * a)
			f = 1.55 * sin(rib) + 0.76 * sin(7.0 * a - z * 0.039)
			f += 4.3 * _crease(z, -49.0 + 18.0 * sin(2.0 * a + 0.3), 9.5)
			f += 3.8 * _crease(z, -9.0 + 17.0 * cos(a) + 7.0 * sin(3.0 * a), 8.0)
			f += 4.5 * _crease(z, 34.0 - 19.0 * sin(a + 0.4), 10.0)
			f += 2.7 * _crease(z, 59.0 + 13.0 * cos(3.0 * a), 7.0) * maxf(-y, 0.0)
			f *= 1.0 - smoothstep(55.0, 81.0, absf(z))
		PELVIS:
			f += 3.1 * _crease(z, -49.0 + 17.0 * y + 9.0 * x * x, 8.0)
			f += 3.8 * _crease(z, 12.0 + 37.0 * y, 11.0) * _g(y, -0.24, 0.48)
			f += 2.8 * _crease(z, 92.0 - 27.0 * y, 9.0)
			f *= smoothstep(-123.0, -85.0, z) * (1.0 - smoothstep(115.0, 155.0, z))
		ARM, THIGH:
			var bend := _g(y, -0.79, 0.46)
			var d := h.length - z
			f += 4.5 * _crease(d, 40.0 + 12.0 * x, 7.0) * bend
			f += 4.1 * _crease(d, 68.0 - 17.0 * x, 8.0) * bend
			f += 2.8 * _crease(d, 95.0 + 18.0 * x, 10.0) * (0.32 + 0.68 * bend)
			f += 2.7 * _crease(z, 65.0 + 19.0 * x + 13.0 * y, 9.0)
			f += 1.9 * sin(5.0 * a + 0.016 * z) * _g(z, 152.0, 79.0)
			f *= smoothstep(0.0, 32.0, z) * smoothstep(0.0, 24.0, d)
		FOREARM, SHIN:
			var bend := _g(y, -0.85, 0.45)
			f += 4.6 * _crease(z, 36.0 + 13.0 * x, 7.5) * bend
			f += 3.9 * _crease(z, 65.0 - 13.0 * x, 8.0) * bend
			f += 2.6 * _crease(z, 94.0 + 18.0 * x, 9.0) * bend
			f += 2.8 * _crease(z, h.length - 78.0 + 10.0 * x, 8.0)
			f += 2.4 * _crease(z, h.length - 51.0 - 9.0 * y, 7.0)
			f += 1.25 * sin(5.0 * a - 0.019 * z) * _g(z, 166.0, 85.0)
			f *= smoothstep(0.0, 22.0, z) * smoothstep(26.0, 48.0, h.length - z)
		SOCKET:
			f = 2.4 * _crease(z, -22.0 + 10.0 * x, 7.0) * _g(y, -0.2, 0.8)
			f *= 1.0 - smoothstep(-18.0, 0.0, z)
	return f


static func _surface(h: Haut, z: float, a: float) -> Vector3:
	var sec := _section(h, z)
	var x := cos(a)
	var y := sin(a)
	var sx := x * h.side
	var rx := sec.x
	var ry := sec.y
	var cx := 0.0
	var cy := sec.z
	var dx := 0.0
	var dy := 0.0
	var envelope := 1.0

	match h.kind:
		CHEST:
			var blade := _g(z, -67.0 + 56.0 * y, 63.0) * _g(y, 0.49, 0.25)
			var rib := _g(z, -12.0, 90.0) * _g(absf(x), 0.83, 0.3)
			var keel := _g(x, 0.0, 0.21) * _g(y, -1.0, 0.23) * _g(z, -58.0, 91.0)
			var pec := _g(absf(x), 0.47, 0.22) * _g(y, -0.82, 0.24)
			dx = 9.5 * blade + 3.2 * rib
			dy = 7.0 * blade + 8.3 * keel + 5.2 * pec * _g(z, -92.0, 73.0)
			envelope = smoothstep(-215.0, -160.0, z) * (1.0 - smoothstep(106.0, 167.0, z))
		WAIST:
			dx = -2.6 * _g(z, 2.0, 45.0) * _g(y, -0.18, 0.44)
			dy = -2.3 * _g(z, -8.0, 56.0) * maxf(-y, 0.0)
			envelope = 1.0 - smoothstep(54.0, 78.0, absf(z))
		PELVIS:
			var rump := _g(z, 64.0, 65.0) * _g(y, 0.42, 0.31)
			var seat := _g(z, 57.0, 56.0) * _g(y, -0.54, 0.34)
			dx = 7.4 * rump + 4.8 * seat
			dy = 6.6 * rump + 8.0 * seat
			envelope = smoothstep(-124.0, -70.0, z) * (1.0 - smoothstep(103.0, 161.0, z))
		NECK:
			dy = 1.4 * maxf(-y, 0.0) * _g(z, -9.0, 42.0)
		ARM:
			var tri := _g(z, 133.0, 67.0) * _g(y, 0.87, 0.36)
			var bi := _g(z, 157.0, 57.0) * _g(y, -0.83, 0.4)
			dx = 4.2 * _g(z, 65.0, 46.0) * _g(sx, 0.85, 0.37)
			dy = 9.1 * tri + 5.4 * bi
			cx = h.side * 3.4 * _g(z, 117.0, 72.0)
		FOREARM:
			dx = 4.2 * _g(z, 117.0, 63.0) * _g(sx, 0.76, 0.38)
			dy = 5.5 * _g(z, 102.0, 58.0) * _g(y, -0.75, 0.42)
			dy += 2.4 * _g(z, 57.0, 40.0) * maxf(y, 0.0)
			cx = h.side * 1.7 * _g(z, 112.0, 68.0)
		THIGH:
			var quad := _g(z, 149.0, 86.0) * _g(y, 0.81, 0.4)
			var ham := _g(z, 122.0, 72.0) * _g(y, -0.78, 0.41)
			dx = 7.8 * _g(z, 107.0, 70.0) * _g(sx, 0.86, 0.37)
			dy = 11.1 * quad + 8.9 * ham
			cx = h.side * 4.8 * _g(z, 125.0, 82.0)
		SHIN:
			var calf := _g(z, 119.0, 64.0) * _g(y, -0.88, 0.4)
			var tendon := _g(z, 284.0, 51.0) * _g(y, -0.96, 0.23)
			dx = 4.5 * calf
			dy = 12.2 * calf + 4.5 * tendon
			dy += 3.1 * _g(z, 170.0, 91.0) * _g(y, 0.96, 0.21)
			cx = h.side * 2.4 * _g(z, 106.0, 65.0)
		SOCKET:
			dx = 4.0 * _g(z, -37.0, 27.0) * _g(sx, 0.8, 0.5)
			dy = 5.0 * _g(z, -40.0, 33.0) * maxf(y, 0.0)
			envelope = 1.0 - smoothstep(-32.0, -2.0, z)

	if h.kind >= ARM and h.kind <= SHIN:
		envelope = smoothstep(0.0, 33.0, z) * smoothstep(0.0, 36.0, h.length - z)

	var taper := smoothstep(0.0, 19.0, minf(rx, ry))
	var fold := _fold(h, z, a) * taper
	var weight := envelope * taper
	return Vector3(
		cx * weight + x * (rx + dx * weight + fold),
		cy + y * (ry + dy * weight + fold),
		z
	)


static func _cloth_color(h: Haut, p: Vector3, a: float) -> Color:
	var z := p.z
	var y := sin(a)
	var x := cos(a) * h.side
	var variation := sin(7.0 * a + z * 0.021) * 0.018
	variation += sin(3.0 * a - z * 0.047) * 0.014
	var c := SUIT
	var soil := 0.0
	var fade := 0.0

	match h.kind:
		NECK:
			var fringe := 0.046 * sin(9.0 * a + z * 0.044)
			c = FUR.lerp(CREAM, smoothstep(0.13, 0.64, -y + fringe))
			return _shade(c, 1.0 + variation + 0.037 * sin(13.0 * a + z * 0.012))
		WAIST:
			var rib := sin(12.0 * a + 0.58 * sin(z * 0.025 + 2.0 * a))
			var amount := (0.085 + 0.065 * rib) * (1.0 - smoothstep(56.0, 79.0, absf(z)))
			c = UNDER.lerp(Color("666b68"), amount)
			variation *= 1.0 - smoothstep(55.0, 78.0, absf(z))
		CHEST:
			soil = 0.18 * maxf(-y, 0.0) * _g(z, 14.0, 145.0)
			soil += 0.13 * _g(z, 122.0, 20.0)
			fade = 0.12 * maxf(y, 0.0)
			var rear := smoothstep(125.0, 158.0, z)
			c = c.lerp(UNDER, rear)
			c = c.lerp(UNDER, 1.0 - smoothstep(-229.0, -201.0, z))
			soil *= 1.0 - rear
			fade *= 1.0 - rear
			variation *= 1.0 - rear
		PELVIS:
			soil = 0.15 * maxf(-y, 0.0) + 0.1 * _g(z, 123.0, 23.0)
			fade = 0.13 * maxf(y, 0.0)
			var front := smoothstep(-126.0, -94.0, z)
			c = UNDER.lerp(SUIT, front)
			soil *= front
			fade *= front
			variation *= front
			if z >= 165.0:
				return FUR
		ARM, THIGH:
			var d := h.length - z
			var joint := 1.0 - smoothstep(33.0, 45.0, d)
			c = SUIT.lerp(UNDER, joint)
			soil = 0.17 * _g(d, 73.0, 32.0) * (0.56 + 0.44 * maxf(-y, 0.0))
			fade = 0.15 * _g(z, 93.0, 69.0) * maxf(x, 0.0)
			var end_mask := smoothstep(0.0, 30.0, z) * smoothstep(0.0, 25.0, d)
			soil *= end_mask
			fade *= end_mask
			variation *= end_mask
		FOREARM, SHIN:
			var d := h.length - z
			c = UNDER.lerp(SUIT, smoothstep(33.0, 45.0, z))
			if h.kind == SHIN:
				c = c.lerp(Color("888b7b"), smoothstep(175.0, 207.0, z))
			soil = 0.28 * _g(z, 57.0, 43.0) * maxf(y, 0.0)
			soil += 0.24 * _g(d, 55.0, 18.0)
			soil *= smoothstep(0.0, 29.0, z)
			fade = 0.13 * _g(z, 138.0, 54.0) * maxf(x, 0.0)
			variation *= smoothstep(0.0, 22.0, z)
			if d <= 32.0:
				return DARK
		SOCKET:
			fade = 0.13 * _g(z, -41.0, 24.0)
			variation *= 1.0 - smoothstep(-28.0, -2.0, z)
		PAW:
			c = DARK.lerp(Color("523725"), 0.28 * maxf(y, 0.0))
			return _shade(c, 1.0 + variation)

	c = c.lerp(DIRT, clampf(soil, 0.0, 0.4))
	c = c.lerp(LIGHT, clampf(fade, 0.0, 0.25))
	var groove := minf(_fold(h, z, a), 0.0)
	return _shade(c, 1.0 + variation + groove * 0.017)


# ---------------------------------------------------------------------------
# Geschlossene Ringnetze und Abtastung der tatsaechlichen Dreiecksflaeche
# ---------------------------------------------------------------------------

static func _join(idx: PackedInt32Array, a: int, b: int, n: int) -> void:
	for i in n:
		var j := (i + 1) % n
		idx.append_array(PackedInt32Array([
			a + i, b + i, a + j,
			a + j, b + i, b + j
		]))


static func _cap(idx: PackedInt32Array, base: int, pole: int, n: int, front: bool) -> void:
	for i in n:
		var j := (i + 1) % n
		if front:
			idx.append_array(PackedInt32Array([pole, base + i, base + j]))
		else:
			idx.append_array(PackedInt32Array([pole, base + j, base + i]))


static func _ring_z(h: Haut, j: int) -> float:
	var t := float(j + 1) / float(h.rings + 1)
	var u := lerpf(t, 0.5 - 0.5 * cos(PI * t), 0.68)
	var z := lerpf(h.lo, h.hi, u)
	# Die Materialgrenze liegt auf einem eigenen Ring unter dem Bund.
	if h.kind == FOREARM or h.kind == SHIN:
		var border := h.length - 32.0
		var prev_t := float(j) / float(h.rings + 1)
		var next_t := float(j + 2) / float(h.rings + 1)
		var prev := lerpf(h.lo, h.hi, lerpf(prev_t, 0.5 - 0.5 * cos(PI * prev_t), 0.68))
		var next := lerpf(h.lo, h.hi, lerpf(next_t, 0.5 - 0.5 * cos(PI * next_t), 0.68))
		if border >= (prev + z) * 0.5 and border < (z + next) * 0.5:
			return border
	if h.kind == PELVIS:
		var border := 165.0
		var pt := float(j) / float(h.rings + 1)
		var nt := float(j + 2) / float(h.rings + 1)
		var pz := lerpf(h.lo, h.hi, lerpf(pt, 0.5 - 0.5 * cos(PI * pt), 0.68))
		var nz := lerpf(h.lo, h.hi, lerpf(nt, 0.5 - 0.5 * cos(PI * nt), 0.68))
		if border >= (pz + z) * 0.5 and border < (z + nz) * 0.5:
			return border
	return z


static func _is_fur(h: Haut, z: float) -> bool:
	if h.kind == NECK or h.kind == PAW:
		return true
	if h.kind == PELVIS:
		return z >= 165.0
	if h.kind == FOREARM or h.kind == SHIN:
		return z >= h.length - 32.0
	return false


static func _body(k: MeshKit, h: Haut) -> void:
	var cloth := PackedInt32Array()
	var fur := PackedInt32Array()
	var p0 := _surface(h, h.lo, 0.0)
	h.points.push_back(p0)
	h.colors.push_back(_cloth_color(h, p0, 0.0))

	for j in h.rings:
		var z := _ring_z(h, j)
		h.zz.push_back(z)
		var base := h.points.size()
		for i in h.sides:
			var a := TAU * float(i) / float(h.sides)
			var p := _surface(h, z, a)
			h.points.push_back(p)
			h.colors.push_back(_cloth_color(h, p, a))
		if j == 0:
			if _is_fur(h, h.lo):
				_cap(fur, base, 0, h.sides, true)
			else:
				_cap(cloth, base, 0, h.sides, true)
		else:
			var prev: float = h.zz[j - 1]
			if _is_fur(h, (prev + z) * 0.5):
				_join(fur, base - h.sides, base, h.sides)
			else:
				_join(cloth, base - h.sides, base, h.sides)

	var pole := h.points.size()
	var end := _surface(h, h.hi, 0.0)
	h.points.push_back(end)
	h.colors.push_back(_cloth_color(h, end, 0.0))
	if _is_fur(h, h.hi):
		_cap(fur, pole - h.sides, pole, h.sides, false)
	else:
		_cap(cloth, pole - h.sides, pole, h.sides, false)

	if not cloth.is_empty():
		k.mat(SUIT, 0.0, 0.85)
		k.raw(h.points, cloth, 80.0, h.colors)
	if not fur.is_empty():
		var fc := DARK if h.kind == FOREARM or h.kind == SHIN or h.kind == PAW else FUR
		k.mat(fc, 0.0, 0.95, 0.011)
		k.raw(h.points, fur, 80.0, h.colors)


## Baryzentrische Abtastung mit derselben Diagonale wie _join().
## So bleiben auch schmale Naehte auf den modellierten Falten liegen.
static func _at(h: Haut, z: float, a: float) -> Vector3:
	var t := fposmod(a, TAU) * float(h.sides) / TAU
	var i := floori(t) % h.sides
	var j := (i + 1) % h.sides
	var u: float = t - floor(t)
	var last := h.rings - 1
	var first_z: float = h.zz[0]
	var last_z: float = h.zz[last]

	if z <= first_z:
		var v := clampf((z - h.lo) / (first_z - h.lo), 0.0, 1.0)
		var p: Vector3 = h.points[1 + i]
		var q: Vector3 = h.points[1 + j]
		var pole: Vector3 = h.points[0]
		return pole.lerp(p.lerp(q, u), v)

	if z >= last_z:
		var v := clampf((z - last_z) / (h.hi - last_z), 0.0, 1.0)
		var b := 1 + last * h.sides
		var p: Vector3 = h.points[b + i]
		var q: Vector3 = h.points[b + j]
		var pole: Vector3 = h.points[h.points.size() - 1]
		return p.lerp(q, u).lerp(pole, v)

	var row := 0
	while row < last - 1 and z > h.zz[row + 1]:
		row += 1
	var za: float = h.zz[row]
	var zb: float = h.zz[row + 1]
	var v := (z - za) / (zb - za)
	var base := 1 + row * h.sides
	var p00: Vector3 = h.points[base + i]
	var p10: Vector3 = h.points[base + j]
	var p01: Vector3 = h.points[base + h.sides + i]
	var p11: Vector3 = h.points[base + h.sides + j]

	if u + v <= 1.0:
		return p00 + (p10 - p00) * u + (p01 - p00) * v
	return p11 + (p01 - p11) * (1.0 - u) + (p10 - p11) * (1.0 - v)


static func _normal(h: Haut, z: float, a: float) -> Vector3:
	var da := _surface(h, z, a + 0.009) - _surface(h, z, a - 0.009)
	var dz := _surface(h, z + 0.65, a) - _surface(h, z - 0.65, a)
	var n := da.cross(dz)
	if n.length_squared() < 0.000001:
		return Vector3(cos(a), sin(a), 0.0)
	return n.normalized()


static func _on(h: Haut, z: float, a: float, lift: float) -> Vector3:
	return _at(h, z, a) + _normal(h, z, a) * lift


static func _side_angle(a: float, side: float) -> float:
	return a if side > 0.0 else PI - a


# ---------------------------------------------------------------------------
# Aufgesetzte Schnittteile
# ---------------------------------------------------------------------------

## Abgerundetes Schnittmuster. Die Koordinaten bleiben in der Hautflaeche.
## Der Rand laeuft in den Grundstoff, die Mitte ist leicht ausgestopft.
## lanes gibt die Zahl der gesteppten Kammern an.
static func _patch(
	k: MeshKit, h: Haut, a0: float, z0: float,
	half_a: float, half_z: float, height: float,
	color: Color, nx: int, nz: int,
	lanes: int = 0, slant: float = 0.0,
	base_lift: float = 0.0, rough: float = 0.6
) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var stride := nx + 1

	for j in nz + 1:
		var v := 2.0 * float(j) / float(nz) - 1.0
		var corner := smoothstep(0.64, 1.0, absf(v))
		var width := half_a * (1.0 - 0.24 * corner)
		for i in nx + 1:
			var u := 2.0 * float(i) / float(nx) - 1.0
			var a := a0 + width * u + slant * v
			var z := z0 + half_z * v
			z += 0.035 * half_z * sin(PI * u) * (1.0 - v * v)
			var border := minf(1.0 - absf(u), 1.0 - absf(v))
			var roll := smoothstep(0.0, 0.30, border)
			var crown := (1.0 - u * u) * (1.0 - v * v)
			var stitch := 0.0
			if lanes > 1:
				var phase := (v + 1.0) * 0.5 * float(lanes) + 0.055 * u
				var distance := absf(phase - round(phase))
				stitch = _g(distance, 0.0, 0.072) * roll
			var lift := base_lift + lerpf(-0.65, height * 0.83, roll)
			lift += height * 0.17 * crown - height * 0.21 * stitch
			var c := color.lerp(THREAD, 0.28 * (1.0 - roll) + 0.25 * stitch)
			c = c.lerp(DIRT, 0.09 * smoothstep(0.1, 1.0, v))
			c = _shade(c, 1.0 + 0.055 * crown + 0.017 * sin(a * 8.0 + z * 0.06))
			points.push_back(_on(h, z, a, lift))
			colors.push_back(c)

	for j in nz:
		for i in nx:
			var b := j * stride + i
			idx.append_array(PackedInt32Array([
				b, b + stride, b + 1,
				b + 1, b + stride, b + stride + 1
			]))

	k.mat(color, 0.0, rough)
	k.raw(points, idx, 80.0, colors)


## Gurt mit eingezogenen Webkanten. Die erste und letzte Reihe
## verschwinden knapp unter dem Stoff.
static func _belt(
	k: MeshKit, h: Haut, z0: float, width: float,
	color: Color, height: float = 3.0,
	wave: float = 0.0, slant: float = 0.0,
	base_lift: float = 0.0
) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var offsets := PackedFloat32Array([-0.5, -0.43, 0.0, 0.43, 0.5])
	var lifts := PackedFloat32Array([-0.65, height * 0.89, height, height * 0.89, -0.65])
	var n := h.sides

	for j in 5:
		var offset: float = offsets[j]
		var lift: float = lifts[j]
		for i in n:
			var a := TAU * float(i) / float(n)
			var z := z0 + width * offset + wave * cos(2.0 * a) + slant * sin(a)
			var c := color
			if j == 0 or j == 4:
				c = _shade(c, 0.68)
			elif j == 1 or j == 3:
				c = _shade(c, 1.12)
			c = _shade(c, 1.0 + 0.025 * sin(5.0 * a))
			points.push_back(_on(h, z, a, lift + base_lift))
			colors.push_back(c)
		if j > 0:
			_join(idx, (j - 1) * n, j * n, n)

	k.mat(color, 0.0, 0.85)
	k.raw(points, idx, 80.0, colors)


## Laengsnaht als schmaler gewoelbter Streifen.
static func _seam(
	k: MeshKit, h: Haut, a0: float, z0: float, z1: float,
	color: Color, width: float = 2.3, lift: float = 1.0,
	swing: float = 0.0, steps: int = 20, offset: float = 0.0
) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for j in steps + 1:
		var t := float(j) / float(steps)
		var z := lerpf(z0, z1, t)
		var a := a0 + swing * sin(PI * t)
		var sec := _section(h, z)
		var r := maxf(10.0, Vector2(sec.x * sin(a), sec.y * cos(a)).length())
		var da := width * 0.5 / r
		for i in 3:
			var q := float(i - 1)
			var depth := lift if i == 1 else -0.3
			if j == 0 or j == steps:
				depth = -0.35
			pts.push_back(_on(h, z, a + da * q, offset + depth))
			cols.push_back(color if i == 1 else _shade(color, 0.79))
		if j > 0:
			for i in 2:
				var b := (j - 1) * 3 + i
				idx.append_array(PackedInt32Array([
					b, b + 3, b + 1, b + 1, b + 3, b + 4
				]))
	k.mat(color, 0.0, 0.85)
	k.raw(pts, idx, 80.0, cols)


## Die Klappe liegt auf dem gewoelbten Taschenkoerper.
static func _pocket(
	k: MeshKit, h: Haut, a: float, z: float,
	ha: float, hz: float, depth: float, side: float
) -> void:
	_patch(k, h, a, z, ha, hz, depth, OLIVE, 10, 10, 0, 0.035 * side, 0.0, 0.85)
	_patch(k, h, a - 0.025 * side, z - hz * 0.42,
		ha * 0.92, hz * 0.43, 4.0, Color("7c806b"),
		8, 4, 0, 0.016 * side, depth * 0.86, 0.85)
	_patch(k, h, a, z - hz * 0.08, ha * 0.22, hz * 0.29,
		2.7, WEB, 4, 4, 0, 0.0, depth * 0.97, 0.85)

	var n := _normal(h, z, a)
	var p := _on(h, z, a, depth + 2.9)
	k.mat(STEEL, 0.57, 0.48)
	k.push_dir(p, n).cyl(4.0, 2.2, 8, 0.55).pop()


# ---------------------------------------------------------------------------
# Brust, Kragen und Rueckenschub
# ---------------------------------------------------------------------------

static func _chest(k: MeshKit) -> void:
	var profile: Array[Vector4] = [
		Vector4(-215, 88, 88, 12),
		Vector4(-190, 110, 108, 10),
		Vector4(-153, 141, 132, 5),
		Vector4(-104, 158, 146, 2),
		Vector4(-48, 165, 152, 0),
		Vector4(12, 166, 154, -1),
		Vector4(69, 156, 146, -2),
		Vector4(111, 143, 134, -1),
		Vector4(146, 131, 123, 0),
		Vector4(170, 128, 120, 0)
	]
	var h := Haut.new(CHEST, profile, -260.0, 260.0, 1.0, 36, 40)
	_body(k, h)

	# Zwei getrennte Brustpolster lassen den Kiel und den Verschluss frei.
	for s: float in [-1.0, 1.0]:
		var a := _side_angle(-1.105, s)
		_patch(k, h, a, -55.0, 0.345, 102.0, 8.5,
			QUILT, 10, 14, 4, 0.045 * s)
		_seam(k, h, _side_angle(0.54, s), -149.0, 115.0,
			THREAD, 3.2, 1.1, -0.19 * s, 24)
		_seam(k, h, _side_angle(0.60, s), -141.0, 102.0,
			LIGHT, 2.3, 1.0, -0.19 * s, 22)

	# Bauchleiste mit heller Einfassung und kurzen Querstegen.
	_seam(k, h, -HALF_PI, -192.0, 126.0, WEB, 17.0, 2.8, 0.0, 32)
	for s: float in [-1.0, 1.0]:
		_seam(k, h, -HALF_PI + s * 0.067, -182.0, 120.0,
			LIGHT, 2.8, 1.15, 0.0, 28)
	for i in 9:
		var z := -164.0 + 28.0 * float(i)
		_patch(k, h, -HALF_PI, z, 0.056, 3.1, 1.8,
			CANVAS, 4, 2, 0, 0.0, 2.0, 0.85)

	_belt(k, h, 112.0, 24.0, WEB, 3.2, 4.0, -5.0)
	_belt(k, h, 133.0, 5.5, ORANGE, 1.65, 2.0, -2.0)
	_belt(k, h, -62.0, 19.0, WEB, 3.0, 8.0, -12.0)

	for s: float in [-1.0, 1.0]:
		_socket(k, s, true)
		_harness(k, h, s)

	_collar(k)
	_pack(k)


## Der Aermelansatz ist ein kurzer, weich auslaufender Stoffkeil.
## Die Gelenkebene hat genau den Querschnitt des Oberarms bzw. Oberschenkels.
static func _socket(k: MeshKit, side: float, front: bool) -> void:
	var r := 62.0 if front else 80.0
	var pos := Vector3(155.0 * side, -30.0, -100.0)
	if not front:
		pos = Vector3(115.0 * side, -30.0, 50.0)
	var profile: Array[Vector4] = [
		Vector4(-r * 0.86, r * 0.91, r * 1.08, 3),
		Vector4(-r * 0.53, r * 1.04, r * 1.08, 2),
		Vector4(-r * 0.21, r * 1.02, r * 1.025, 0),
		Vector4(0, r, r, 0)
	]
	var h := Haut.new(SOCKET, profile, -r * 1.51, r * 0.94, side, 11, 16)
	k.push(pos, TURN)
	_body(k, h)
	var a := _side_angle(0.12, side)
	if front:
		_patch(k, h, a, -20.0, 1.0, 49.0, 8.3,
			QUILT, 10, 8, 3, -0.11 * side)
		_seam(k, h, _side_angle(-0.96, side), -55.0, 19.0,
			ORANGE, 3.4, 1.3, 0.13 * side, 10)
	else:
		_seam(k, h, _side_angle(0.5, side), -68.0, 20.0,
			THREAD, 3.0, 1.1, -0.18 * side, 12)
	k.pop()


static func _collar(k: MeshKit) -> void:
	# Die Innenseite ist dunkler, der sichtbare Saum weich umgeschlagen.
	k.push(Vector3(0, 12, -215), TURN)
	k.mat(UNDER, 0.0, 0.85)
	k.lathe(PackedVector2Array([
		Vector2(84, 18), Vector2(83, -5), Vector2(84, -19),
		Vector2(87, -25), Vector2(91, -26), Vector2(94, -21),
		Vector2(95, 7), Vector2(90, 18), Vector2(84, 18)
	]), 32, 80.0)
	k.mat(QUILT, 0.0, 0.6)
	k.lathe(PackedVector2Array([
		Vector2(89, -24), Vector2(94, -28), Vector2(100, -27),
		Vector2(105, -21), Vector2(108, -11), Vector2(109, 3),
		Vector2(106, 15), Vector2(100, 25), Vector2(91, 28),
		Vector2(89, 15), Vector2(89, -24)
	]), 32, 80.0)
	k.mat(THREAD, 0.0, 0.85)
	k.push(Vector3(0, -17, 0)).torus(106.3, 1.35, 32, 5).pop()
	k.pop()


## Diagonale Tragegurte von der Platte zum hinteren Brustgurt.
static func _harness(k: MeshKit, h: Haut, side: float) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var steps := 27
	for j in steps + 1:
		var t := float(j) / float(steps)
		var a := _side_angle(1.12 - 2.41 * t, side)
		var z := -87.0 + 193.0 * t - 40.0 * sin(PI * t)
		var over := 3.3 * smoothstep(0.78, 1.0, t)
		over += 3.0 * _g(z + 62.0 - 8.0 * cos(2.0 * a) + 12.0 * sin(a), 0.0, 13.0)
		for i in 5:
			var q := (float(i) - 2.0) * 0.5
			# Winkel nimmt rechts ab. Die Querachse muss mitgespiegelt werden.
			var az := a - side * q * 0.034
			var zz := z - q * 10.5
			var lift := 3.0 - 0.35 * q * q
			if i == 0 or i == 4:
				lift = -0.45
			var c := WEB if i != 1 else Color("626456")
			if i == 3:
				c = ORANGE
			pts.push_back(_on(h, zz, az, lift + over))
			cols.push_back(c)

	for j in steps:
		for i in 4:
			var b := j * 5 + i
			var p: Vector3 = pts[b]
			var across: Vector3 = pts[b + 1] - p
			var along: Vector3 = pts[b + 5] - p
			var a := _side_angle(1.12 - 2.41 * float(j) / float(steps), side)
			var n := _normal(h, p.z, a)
			if across.cross(along).dot(n) > 0.0:
				idx.append_array(PackedInt32Array([
					b, b + 5, b + 1, b + 1, b + 5, b + 6
				]))
			else:
				idx.append_array(PackedInt32Array([
					b, b + 1, b + 5, b + 1, b + 6, b + 5
				]))
	k.mat(WEB, 0.0, 0.85).raw(pts, idx, 80.0, cols)


static func _pack(k: MeshKit) -> void:
	k.mat(WEB, 0.0, 0.85)
	k.box(Vector3(154, 23, 195), 8.0, Vector3(0, 155, 2))
	k.mat(Color("737975"), 0.0, 0.61)
	k.box(Vector3(107, 48, 188), 11.0, Vector3(0, 181, 3))
	k.mat(CANVAS, 0.0, 0.65)
	k.box(Vector3(87, 8, 93), 3.0, Vector3(0, 207, -27))
	k.mat(UNDER, 0.0, 0.85)
	k.push(Vector3(0, 211.7, -27), Vector3(-90, 0, 0))
	k.label("RS-0", 18.0)
	k.pop()

	for i in 4:
		k.mat(UNDER, 0.0, 0.85)
		k.box(Vector3(54, 2.0, 4.0), 0.7, Vector3(0, 205.5, 35.0 + i * 10.0))

	for s: float in [-1.0, 1.0]:
		var x := 92.0 * s
		for z: float in [-61.0, 76.0]:
			k.mat(WEB, 0.0, 0.85)
			k.push(Vector3(x, 138, z), Vector3(0, 0, -16.0 * s))
			k.box(Vector3(45, 28, 23), 5.0)
			k.pop()

		k.push(Vector3(x, 178, 0), TURN)
		k.mat(TANK, 0.42, 0.52)
		k.lathe(PackedVector2Array([
			Vector2(0, -135), Vector2(15, -132), Vector2(26, -124),
			Vector2(34, -112), Vector2(38, -92), Vector2(38, 89),
			Vector2(36, 104), Vector2(30, 115),
			Vector2(19, 122), Vector2(0, 124)
		]), 18, 70.0)

		for z: float in [-61.0, 76.0]:
			k.mat(WEB, 0.0, 0.85)
			k.push(Vector3(0, z, 0))
			k.lathe(PackedVector2Array([
				Vector2(37.5, -8), Vector2(40, -7),
				Vector2(41, -5), Vector2(41, 5),
				Vector2(40, 7), Vector2(37.5, 8)
			]), 18, 65.0)
			k.pop()

		k.mat(STEEL, 0.66, 0.43)
		k.push(Vector3(0, 125, 0)).cyl(17.0, 17.0, 12, 1.7).pop()
		k.mat(IRON, 0.72, 0.44)
		k.lathe(PackedVector2Array([
			Vector2(13, 129), Vector2(14, 138),
			Vector2(19, 151), Vector2(27, 167),
			Vector2(27.5, 170), Vector2(23.5, 170),
			Vector2(23, 167), Vector2(15, 151),
			Vector2(10, 137), Vector2(0, 137)
		]), 16, 48.0)
		k.pop()

		var hose := PackedVector3Array([
			Vector3(x, 178, -125),
			Vector3(92.0 * s, 179, -145),
			Vector3(79.0 * s, 159, -169),
			Vector3(65.0 * s, 133, -192),
			Vector3(54.0 * s, 102, -207),
			Vector3(47.0 * s, 83, -204)
		])
		k.mat(UNDER, 0.0, 0.85)
		k.tube(MeshKit.smooth_points(hose, 2), 7.5, 7, true)


# ---------------------------------------------------------------------------
# Taille, Hose und Hals
# ---------------------------------------------------------------------------

static func _waist(k: MeshKit) -> void:
	var profile: Array[Vector4] = [
		Vector4(-78, 128, 120, 0),
		Vector4(-53, 128, 120, 0),
		Vector4(-17, 127, 119, 1),
		Vector4(15, 128, 120, 0),
		Vector4(53, 128, 120, 0),
		Vector4(78, 128, 120, 0)
	]
	var h := Haut.new(WAIST, profile, -160.0, 160.0, 1.0, 28, 36)
	_body(k, h)
	for s: float in [-1.0, 1.0]:
		_seam(k, h, _side_angle(-0.25, s), -91.0, 92.0,
			Color("41474b"), 3.1, 1.0, 0.14 * s, 20)
		_seam(k, h, _side_angle(0.76, s), -87.0, 85.0,
			Color("383e42"), 2.4, 0.95, -0.12 * s, 18)


static func _pelvis(k: MeshKit) -> void:
	var profile: Array[Vector4] = [
		Vector4(-140, 128, 120, 0),
		Vector4(-119, 128, 120, 0),
		Vector4(-88, 132, 124, 0),
		Vector4(-38, 140, 131, 2),
		Vector4(12, 143, 134, 3),
		Vector4(57, 139, 129, 5),
		Vector4(97, 124, 116, 13),
		Vector4(128, 93, 90, 24),
		Vector4(149, 65, 64, 36),
		Vector4(165, 46, 46, 44),
		Vector4(170, 45, 45, 45)
	]
	var h := Haut.new(PELVIS, profile, -200.0, 200.0, 1.0, 28, 36)
	_body(k, h)
	_belt(k, h, -91.0, 28.0, CANVAS, 3.0, 3.0, -3.0)
	_belt(k, h, -66.0, 25.0, WEB, 3.2, 4.0, 1.0)
	_belt(k, h, -105.0, 5.0, ORANGE, 1.6, 3.0, -3.0, 1.1)

	for s: float in [-1.0, 1.0]:
		_socket(k, s, false)
		_seam(k, h, _side_angle(0.73, s), -83.0, 140.0,
			THREAD, 3.3, 1.0, -0.22 * s, 24)
		_seam(k, h, _side_angle(-0.91, s), -80.0, 115.0,
			CANVAS, 3.5, 1.1, 0.19 * s, 21)
		_pocket(k, h, _side_angle(0.235, s), -37.0, 0.29, 46.0, 26.0, s)

	# Ein aufgenaehter Flicken auf der rechten Gesaesshaelfte.
	_patch(k, h, 0.92, 54.0, 0.19, 25.0, 2.1,
		ORANGE, 6, 6, 0, -0.047, 0.0, 0.85)
	_seam(k, h, 0.91, 37.0, 72.0, LIGHT, 1.9, 0.9, -0.02, 7, 1.8)

	# Werkzeugschlaufe. Die Enden sind im Gurt eingenaeht.
	var loop := PackedVector3Array()
	for j in 10:
		var t := float(j) / 9.0
		var a := 2.27 + 0.33 * t
		var z := -65.0 + 35.0 * sin(PI * t)
		loop.push_back(_on(h, z, a, 1.0 + 16.0 * sin(PI * t)))
	k.mat(ORANGE, 0.0, 0.85).tube(loop, 3.2, 6, true)

	# Weicher Saum um den Fellansatz, ohne starre Endplatte.
	k.push(Vector3(0, 45, 170), TURN)
	k.mat(UNDER, 0.0, 0.85)
	k.lathe(PackedVector2Array([
		Vector2(43, -9), Vector2(44, 3), Vector2(46, 7),
		Vector2(50, 7), Vector2(54, 3), Vector2(57, -6),
		Vector2(55, -13), Vector2(48, -15), Vector2(43, -9)
	]), 24, 80.0)
	k.mat(QUILT, 0.0, 0.6)
	k.push(Vector3(0, -3, 0)).torus(53.5, 5.3, 24, 7).pop()
	k.pop()


static func _neck(k: MeshKit) -> void:
	var profile: Array[Vector4] = [
		Vector4(-47, 76, 75, 0),
		Vector4(-22, 79, 77.5, 0),
		Vector4(9, 80, 78, 0),
		Vector4(45, 78, 77, 0)
	]
	var h := Haut.new(NECK, profile, -100.0, 100.0, 1.0, 26, 32)
	_body(k, h)


# ---------------------------------------------------------------------------
# Aermel und Hosenbeine
# ---------------------------------------------------------------------------

static func _arm(k: MeshKit, side: float) -> void:
	var profile: Array[Vector4] = [
		Vector4(0, 62, 62, 0),
		Vector4(43, 62, 62, 1),
		Vector4(98, 59, 59, 2),
		Vector4(161, 55, 56, 2),
		Vector4(216, 50, 51, 1),
		Vector4(267, 46, 47, 0),
		Vector4(310, 46, 46, 0),
		Vector4(340, 47, 47, 0)
	]
	var h := Haut.new(ARM, profile, -60.0, 385.0, side, 26, 24, 340.0)
	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_seam(k, h, _side_angle(-0.28, side), 9.0, 303.0,
		THREAD, 3.2, 1.0, 0.155 * side, 26)
	_seam(k, h, _side_angle(-0.35, side), 16.0, 278.0,
		LIGHT, 2.0, 1.0, 0.155 * side, 24)
	_seam(k, h, _side_angle(1.91, side), 37.0, 274.0,
		CANVAS, 3.1, 1.0, 0.18 * side, 20)
	_belt(k, h, 260.0, 8.0, CANVAS, 1.8, 3.0, 4.0)
	_patch(k, h, _side_angle(0.48, side), 138.0, 0.51, 67.0,
		4.3, QUILT, 8, 10, 3, 0.09 * side, 0.0, 0.85)
	if side < 0.0:
		_patch(k, h, _side_angle(-0.67, side), 183.0, 0.27, 25.0,
			2.0, ORANGE, 6, 6, 0, -0.08, 0.0, 0.85)
		_seam(k, h, _side_angle(-0.67, side), 164.0, 202.0,
			LIGHT, 1.7, 0.9, 0.025, 7, 1.8)
	k.pop()


static func _forearm(k: MeshKit, side: float, tool: bool) -> void:
	var profile: Array[Vector4] = [
		Vector4(0, 47, 47, 0),
		Vector4(35, 47, 47, 0),
		Vector4(84, 47, 47, -1),
		Vector4(131, 44, 45, -1),
		Vector4(183, 41, 41, 0),
		Vector4(232, 37, 38, 0),
		Vector4(275, 35, 36, 0),
		Vector4(299, 36, 36, 0),
		Vector4(308, 34, 34, 0),
		Vector4(340, 34, 34, 0)
	]
	var h := Haut.new(FOREARM, profile, -45.0, 372.0, side, 26, 24, 340.0)
	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_patch(k, h, HALF_PI, 29.0, 1.02, 56.0, 8.2,
		Color("99998d"), 10, 10, 3)
	_seam(k, h, _side_angle(-0.25, side), 32.0, 294.0,
		THREAD, 3.0, 1.0, 0.16 * side, 23)
	_seam(k, h, _side_angle(-0.34, side), 58.0, 278.0,
		LIGHT, 1.9, 1.0, 0.16 * side, 18)
	_belt(k, h, 297.0, 26.0, CANVAS, 3.2, 1.5, 1.0)
	_belt(k, h, 303.0, 4.5, ORANGE, 1.4, 1.5, 1.0, 2.7)

	if tool:
		for z: float in [137.0, 237.0]:
			_belt(k, h, z, 15.0, WEB, 3.0)
	else:
		_patch(k, h, _side_angle(0.67, side), 161.0, 0.6, 63.0,
			4.5, QUILT, 8, 10, 3, -0.075 * side, 0.0, 0.85)
	k.pop()
	if tool:
		_cutter(k)


static func _thigh(k: MeshKit, side: float) -> void:
	var profile: Array[Vector4] = [
		Vector4(0, 80, 80, 0),
		Vector4(46, 80, 80, -1),
		Vector4(105, 77, 78, -2),
		Vector4(167, 72, 73, 0),
		Vector4(223, 65, 66, 1),
		Vector4(281, 57, 59, 2),
		Vector4(333, 54, 54, 1),
		Vector4(380, 55, 55, 0)
	]
	var h := Haut.new(THIGH, profile, -77.0, 433.0, side, 26, 24, 380.0)
	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_seam(k, h, _side_angle(-0.42, side), 8.0, 335.0,
		THREAD, 3.5, 1.05, 0.16 * side, 26)
	_seam(k, h, _side_angle(-0.48, side), 17.0, 317.0,
		LIGHT, 2.3, 1.0, 0.16 * side, 25)
	_seam(k, h, _side_angle(1.84, side), 22.0, 320.0,
		CANVAS, 3.4, 1.0, 0.18 * side, 22)
	_pocket(k, h, _side_angle(0.27, side), 159.0, 0.47, 58.0, 13.5, side)
	_patch(k, h, _side_angle(1.12, side), 243.0, 0.49, 55.0,
		5.2, QUILT, 8, 8, 3, -0.08 * side, 0.0, 0.85)
	_belt(k, h, 302.0, 8.0, CANVAS, 1.8, 3.0, -3.0)
	k.pop()


static func _shin(k: MeshKit, side: float) -> void:
	var profile: Array[Vector4] = [
		Vector4(0, 55, 55, 0),
		Vector4(43, 55, 55, -1),
		Vector4(97, 52, 53, -3),
		Vector4(151, 48, 50, -3),
		Vector4(214, 42, 44, -2),
		Vector4(272, 37, 38, -1),
		Vector4(317, 35, 36, 0),
		Vector4(338, 37, 37, 0),
		Vector4(348, 35, 35, 0),
		Vector4(380, 35, 35, 0)
	]
	var h := Haut.new(SHIN, profile, -53.0, 413.0, side, 26, 24, 380.0)
	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_patch(k, h, HALF_PI, 35.0, 1.03, 68.0, 9.5,
		Color("969689"), 12, 12, 3)
	_seam(k, h, _side_angle(-0.31, side), 31.0, 340.0,
		THREAD, 3.1, 1.0, 0.18 * side, 25)
	_seam(k, h, _side_angle(-0.39, side), 48.0, 327.0,
		LIGHT, 2.0, 1.0, 0.18 * side, 23)

	# Gamasche mit aufgenaehtem Schienbeinbesatz und zwei Webriemen.
	_patch(k, h, 1.39 if side > 0.0 else PI - 1.39, 263.0,
		0.82, 78.0, 5.2, Color("777b6e"), 10, 12, 3,
		0.065 * side, 0.0, 0.85)
	_belt(k, h, 204.0, 16.0, WEB, 3.0, 2.0, -3.0, 2.8)
	_belt(k, h, 311.0, 15.0, WEB, 3.0, -1.5, 2.0, 2.8)
	_belt(k, h, 337.0, 24.0, Color("65695f"), 3.0, 1.0, 0.0)

	for z: float in [204.0, 311.0]:
		var a := _side_angle(0.09, side)
		var p := _on(h, z, a, 6.8)
		var n := _normal(h, z, a)
		var by := Vector3.BACK
		var bx := by.cross(n).normalized()
		by = n.cross(bx).normalized()
		k.push_x(Transform3D(Basis(bx, by, n), p))
		k.mat(STEEL, 0.63, 0.48)
		k.frame(MeshKit.round_rect(19, 19, 3, 1),
			MeshKit.round_rect(13, 13, 2, 1), 2.5)
		k.pop()
	k.pop()


# ---------------------------------------------------------------------------
# Plasmaschneider
# ---------------------------------------------------------------------------

static func _cutter(k: MeshKit) -> void:
	# Zwei unterschiedlich tiefe Saettel gleichen den Unterarmkonus aus.
	for y: float in [-137.0, -237.0]:
		var depth := 12.0 if y > -200.0 else 20.0
		k.mat(WEB, 0.0, 0.85)
		k.box(Vector3(35, 17, depth), 3.0, Vector3(0, y, 51.0 - depth * 0.5))

	# Die Deckseite besteht aus einem Rahmen mit wirklich vertiefter Mulde.
	k.mat(CUTTER, 0.0, 0.58)
	k.box(Vector3(50, 170, 29), 6.0, Vector3(0, -187, 63.5))
	k.push(Vector3(0, -187, 80.0))
	k.frame(
		MeshKit.round_rect(48, 165, 7, 2),
		MeshKit.round_rect(24, 83, 6, 2),
		6.0
	)
	k.pop()
	k.mat(Color("583d30"), 0.0, 0.76)
	k.box(Vector3(25, 84, 1.8), 0.65, Vector3(0, -187, 78.1))
	for i in 5:
		k.mat(Color("80604a"), 0.0, 0.79)
		k.box(Vector3(18, 3.0, 2.3), 0.9,
			Vector3(0, -165.0 - float(i) * 11.0, 79.4))

	k.mat(GLOW, 0.0, 0.34, 0.8)
	k.box(Vector3(3.2, 91, 1.8), 0.7, Vector3(17, -183, 83.3))
	k.mat(UNDER, 0.0, 0.85)
	var cable := PackedVector3Array([
		Vector3(-16, -113, 63),
		Vector3(-27, -98, 60),
		Vector3(-39, -91, 43),
		Vector3(-44, -110, 27),
		Vector3(-38, -127, 18)
	])
	k.tube(MeshKit.smooth_points(cable, 2), 3.5, 6, true)

	k.mat(IRON, 0.71, 0.43)
	k.push(Vector3(0, -300, 66), Vector3(180, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, -35), Vector2(14, -35),
		Vector2(14, -24), Vector2(12, -19),
		Vector2(10, 15), Vector2(7.5, 27),
		Vector2(7.5, 31), Vector2(4, 31),
		Vector2(4, 23), Vector2(0, 23)
	]), 12, 47.0)
	k.pop()
	k.mat(Color("a18262"), 0.69, 0.46)
	k.push(Vector3(0, -329, 66), Vector3(180, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(5.8, -5), Vector2(5.8, 2),
		Vector2(4.2, 7), Vector2(2.3, 7),
		Vector2(2.3, -3), Vector2(0, -3)
	]), 10, 42.0)
	k.pop()


# ---------------------------------------------------------------------------
# Pfoten
# ---------------------------------------------------------------------------

## Die fuenf Zehen wachsen aus einem gemeinsamen Ring mit 16 Punkten
## oben und 16 unten. Benachbarte Zehen teilen ihre Wurzelkante.
static func _paw_front(i: int, width: float, front: float) -> Vector3:
	var top := i < 16
	var q := i if top else 31 - i
	var u := float(q) / 15.0
	var x := width * (1.0 - 2.0 * u)
	var arch := sqrt(maxf(0.0, 1.0 - 0.90 * pow(2.0 * u - 1.0, 2.0)))
	var y := -10.0 + 13.0 * arch if top else -17.0 - 12.0 * arch
	return Vector3(x, y, front + 6.0 * pow(2.0 * u - 1.0, 2.0))


static func _paw_angle(i: int) -> float:
	if i < 16:
		return acos(clampf(1.0 - 2.0 * float(i) / 15.0, -1.0, 1.0))
	return TAU - acos(clampf(1.0 - 2.0 * float(31 - i) / 15.0, -1.0, 1.0))


static func _paw_color(a: float, z: float) -> Color:
	var c := DARK.lerp(Color("543827"), 0.29 * maxf(sin(a), 0.0))
	c = c.lerp(Color("2e201b"), 0.25 * maxf(-sin(a), 0.0))
	return _shade(c, 1.0 + 0.038 * sin(11.0 * a + 0.027 * z))


static func _paw(k: MeshKit, side: float, hind: bool, grip: bool) -> void:
	var width := 37.0 if hind else 40.0
	var front := -73.0 if hind else -49.0
	var heel := 30.0 if hind else 27.0
	var profile: Array[Vector4] = [
		Vector4(front, width, 15, -13),
		Vector4(front + 12.0, width * 0.99, 19, -10),
		Vector4(-19, 36, 27, -4),
		Vector4(0, 36, 34, 2),
		Vector4(10, 32, 30, 1),
		Vector4(heel * 0.64, 25, 23, -2)
	]
	var h := Haut.new(PAW, profile, front - 10.0, heel, side, 11, 32)
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var rings := 11
	var sides := 32

	for j in rings:
		var t := float(j) / float(rings)
		var z := lerpf(front, heel, sin(t * HALF_PI))
		var base := pts.size()
		for i in sides:
			var a := _paw_angle(i)
			var regular := TAU * (float(i) + 0.5) / 32.0
			a = lerpf(a, regular, smoothstep(0.0, 0.37, t))
			var p := _surface(h, z, a)
			var q := _paw_front(i, width, front)
			q.z += z - front
			p = q.lerp(p, smoothstep(0.0, 0.34, t))
			# Weicher Mittelfussbogen, breite Auflage vor dem Gelenk.
			p.y += 2.2 * _g(z, -19.0, 14.0) * maxf(sin(a), 0.0)
			p.y = maxf(p.y, -32.5)
			p.x = clampf(p.x, -width, width)
			pts.push_back(p)
			cols.push_back(_paw_color(a, z))
		if j > 0:
			_join(idx, base - sides, base, sides)

	var heel_pole := pts.size()
	pts.push_back(Vector3(0, -2, heel))
	cols.push_back(DARK)
	_cap(idx, heel_pole - sides, heel_pole, sides, false)

	var tips := PackedVector3Array()
	var directions := PackedVector3Array()
	var thumb_flags := PackedByteArray()
	var lengths := PackedFloat32Array([24.0, 35.0, 40.0, 37.0, 29.0])
	var claw_extra := 6.0

	for f in 5:
		var toe_index := f if side < 0.0 else 4 - f
		var thumb := toe_index == 0
		var fraction := (float(f) - 2.0) * 0.5
		var length: float = lengths[toe_index]
		if hind:
			length += 1.0

		var boundary := PackedInt32Array()
		for q in 4:
			boundary.push_back(3 * f + q)
		for q in 4:
			boundary.push_back(31 - (3 * f + 3 - q))

		var center0 := Vector3.ZERO
		for q in 8:
			var bp: Vector3 = pts[boundary[q]]
			center0 += bp
		center0 /= 8.0

		var tip_x := -fraction * (width - 7.8)
		var tip_z := front - length
		var tip := Vector3(tip_x, -23.2, tip_z)
		var handle1 := center0 + Vector3(0, 8.0, -length * 0.40)
		var handle2 := tip + Vector3(0, 9.2, length * 0.29)

		if grip:
			tip.x = -fraction * (width + 4.0)
			tip.y = -54.0 + absf(fraction) * 3.0
			tip.z = front - length * 0.79
			handle1 = center0 + Vector3(-fraction * 8.0, 5.5, -length * 0.83)
			handle2 = tip + Vector3(0, 20.0, -5.0)
			if thumb:
				tip = Vector3(-side * 22.0, -49.0, front + 4.0)
				handle1 = center0 + Vector3(-side * 13.0, -4.0, 4.0)
				handle2 = tip + Vector3(-side * 19.0, 9.0, 5.0)

		var end_dir := (tip - handle2).normalized()
		tips.push_back(tip)
		directions.push_back(end_dir)
		thumb_flags.push_back(1 if thumb else 0)

		var prev := boundary
		var radius := 7.8 if hind else 8.5
		if thumb:
			radius *= 0.88

		var tangent_x := Vector3.RIGHT
		for j in 7:
			var t := float(j + 1) / 8.0
			var u := sin(t * HALF_PI)
			var center := center0.bezier_interpolate(handle1, handle2, tip, u)
			var tangent := center0.bezier_derivative(handle1, handle2, tip, u).normalized()
			if tangent.length_squared() < 0.5:
				tangent = Vector3.FORWARD
			tangent_x = (tangent_x - tangent * tangent_x.dot(tangent)).normalized()
			if tangent_x.length_squared() < 0.5:
				tangent_x = Vector3.UP.cross(tangent).normalized()
			var tangent_y := tangent_x.cross(tangent).normalized()
			var r := radius * (1.0 + 0.10 * _g(u, 0.57, 0.17))
			r *= sqrt(maxf(0.0, 1.0 - pow(u, 5.0)))
			var curr := PackedInt32Array()

			for q in 8:
				var a := TAU * (float(q) + 0.5) / 8.0
				var offset := tangent_x * (cos(a) * r)
				offset += tangent_y * (sin(a) * r * 1.13)
				var orig: Vector3 = pts[boundary[q]] - center0
				var p := center + (orig * (1.0 - 0.18 * u)).lerp(
					offset, smoothstep(0.0, 0.47, u))
				if not grip:
					p.y = maxf(p.y, -32.3)
					p.x = clampf(p.x, -width, width)
				else:
					p.y = maxf(p.y, -59.0)
				curr.push_back(pts.size())
				pts.push_back(p)
				cols.push_back(_paw_color(a, p.z))

			for q in 8:
				var next := (q + 1) % 8
				idx.append_array(PackedInt32Array([
					curr[q], prev[q], curr[next],
					curr[next], prev[q], prev[next]
				]))
			prev = curr

		var toe_pole := pts.size()
		pts.push_back(tip)
		cols.push_back(DARK)
		for q in 8:
			idx.append_array(PackedInt32Array([
				toe_pole, prev[q], prev[(q + 1) % 8]
			]))

	k.mat(DARK, 0.0, 0.95, 0.011)
	k.raw(pts, idx, 80.0, cols)
	_paw_pads(k, tips, directions, thumb_flags, hind, grip, side, claw_extra)


## Abgeflachte Ballen mit einer echten ebenen Kontaktflaeche.
## Der geschlossene Boden besteht aus einem Dreiecksfaecher.
static func _pad(
	k: MeshKit, center: Vector3, rx: float, rz: float,
	height: float, sides: int, yaw: float = 0.0
) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var radii := PackedFloat32Array([0.63, 0.91, 1.0, 0.81, 0.39])
	var levels := PackedFloat32Array([0.0, 0.10, 0.41, 0.78, 0.96])
	var rot := Basis(Vector3.UP, yaw)

	for j in 5:
		var r: float = radii[j]
		var level: float = levels[j]
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var local := Vector3(rx * r * cos(a), height * level, -rz * r * sin(a))
			pts.push_back(center + rot * local)
			cols.push_back(_shade(PAD, 0.91 + 0.13 * level + 0.025 * cos(3.0 * a)))
		if j > 0:
			_join(idx, (j - 1) * sides, j * sides, sides)

	var bottom := pts.size()
	pts.push_back(center)
	cols.push_back(PAD)
	_cap(idx, 0, bottom, sides, true)
	var top := pts.size()
	pts.push_back(center + Vector3.UP * height)
	cols.push_back(PAD)
	_cap(idx, 4 * sides, top, sides, false)
	k.mat(PAD, 0.0, 0.76)
	k.raw(pts, idx, 80.0, cols)


static func _paw_pads(
	k: MeshKit, tips: PackedVector3Array, directions: PackedVector3Array,
	thumb_flags: PackedByteArray, hind: bool, grip: bool,
	side: float, claw_extra: float
) -> void:
	var center_z := -40.0 if hind else -27.0
	var main_width := 23.0 if hind else 25.0
	var main_length := 26.0 if hind else 20.0

	_pad(k, Vector3(0, -36, center_z), main_width, main_length, 13.5, 12)
	_pad(k, Vector3(0, -36, 2), 15.0, 14.0, 11.0, 10)
	for s: float in [-1.0, 1.0]:
		_pad(k, Vector3(s * main_width * 0.66, -36, center_z - 9.0),
			10.0, 12.0, 11.4, 8, -s * 0.18)

	for f in 5:
		var tip: Vector3 = tips[f]
		var d: Vector3 = directions[f]
		var thumb := thumb_flags[f] != 0
		var flat := Vector3(d.x, 0, d.z)
		if flat.length_squared() < 0.001:
			flat = Vector3.FORWARD
		flat = flat.normalized()

		if not grip:
			var p := tip - flat * 8.5
			p.y = -36.0
			var yaw := atan2(-flat.x, -flat.z)
			_pad(k, p, 6.2 if hind else 6.7, 9.0, 12.0, 8, yaw)
			# Die Hornspitze endet an der vorgegebenen Pfotenlaenge.
			var root := tip - flat * 5.5 + Vector3.UP * 3.2
			var path := PackedVector3Array([
				root,
				tip + Vector3.UP * 3.0,
				tip + flat * 3.0 + Vector3.UP * 1.7,
				tip + flat * 5.0 - Vector3.UP * 1.2,
				tip + flat * claw_extra - Vector3.UP * 4.0
			])
			k.mat(HORN, 0.0, 0.52)
			k.tube(path, 2.2, 6, true, PackedFloat32Array([2.5, 2.2, 1.65, 0.92, 0.16]))
		else:
			# Die Zehenballen zeigen zur gegriffenen Kante.
			var inward := Vector3.BACK
			if thumb:
				inward = Vector3(side * 0.85, 0.0, -0.52).normalized()
			var pc := tip - d * 7.8 + inward * 4.4
			pc.y = maxf(pc.y, -51.0)
			k.mat(PAD, 0.0, 0.76)
			k.push_dir(pc, inward).ellipsoid(Vector3(6.0, 4.6, 7.9), 8, 5).pop()

			var end := tip + d * 4.0 + inward * 2.2
			end.y = -60.0 if f == 2 else maxf(end.y, -59.5)
			var path := PackedVector3Array([
				tip - d * 5.0 - inward * 1.6,
				tip - d * 1.4 - inward * 1.4,
				tip + d * 1.5,
				end
			])
			k.mat(HORN, 0.0, 0.52)
			k.tube(path, 2.2, 6, true, PackedFloat32Array([2.35, 1.95, 1.1, 0.12]))

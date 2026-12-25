extends RefCounted
## models/marder_anzug_fein.gd
## Gelenklokale Schnittteile fuer den Schiffsmarder.
## Alle Profile und Schnittmuster in Millimetern.
## Die unveraenderten Grundformen und Ausruestungsteile kommen aus dem
## gemeinsamen Schnittmuster des urspruenglichen Anzugs.

const Grund = preload("res://models/marder_anzug.gd")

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
const BEND := 10

const HALF_PI := PI * 0.5
const MM := Vector3(0.001, 0.001, 0.001)
const TURN := Vector3(90.0, 0.0, 0.0)


class Haut extends Grund.Haut:
	var joint := false
	var upper := false
	var knee := false
	var custom_z := PackedFloat32Array()

	func _init(
		p_kind: int, p_profile: Array[Vector4],
		p_lo: float, p_hi: float, p_side: float,
		p_rings: int, p_sides: int, p_length: float = 0.0
	) -> void:
		super(p_kind, p_profile, p_lo, p_hi, p_side,
			p_rings, p_sides, p_length)
		joint = p_kind >= 4 and p_kind <= 7
		upper = p_kind == 4 or p_kind == 6
		knee = p_kind == 6 or p_kind == 7


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"chest", "waist", "pelvis", "neck",
		"arm_l", "arm_r", "forearm_l", "forearm_tool",
		"thigh_l", "thigh_r", "shin_l", "shin_r",
		"hand_l", "hand_r", "foot_l", "foot_r",
		"griff_l", "griff_r",
		"beuge_arm", "beuge_knie"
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
		"hand_l", "hand_r", "foot_l", "foot_r":
			Grund._paw(k, side, id.begins_with("foot"), false)
		"griff_l", "griff_r":
			_grip(k, side)
		"beuge_arm", "beuge_knie":
			_bend(k, id == "beuge_knie")
		_:
			push_error("Unbekanntes Anzugteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Stoff und Schnittflaechen
# ---------------------------------------------------------------------------

static func _g(x: float, center: float, width: float) -> float:
	var d := (x - center) / width
	return exp(-0.5 * d * d)


static func _crease(z: float, center: float, width: float) -> float:
	return Grund._crease(z, center, width)


static func _shade(c: Color, f: float) -> Color:
	return Grund._shade(c, f)


static func _side_angle(a: float, side: float) -> float:
	return a if side > 0.0 else PI - a


static func _distance(h: Haut, z: float) -> float:
	return h.length - z if h.upper else z


static func _surface(h: Haut, z: float, a: float) -> Vector3:
	var x := cos(a)
	var y := sin(a)
	var sx := x * h.side

	if h.kind == BEND:
		var sec := Grund._section(h, z)
		var u := z / h.length
		var inside := pow(maxf(-y, 0.0), 1.65)
		var envelope := 1.0 - smoothstep(0.54, 0.88, absf(u))
		var phase := u * 5.0 * PI + 0.48 * x
		var rib := 2.45 * sin(phase) + 0.55 * sin(2.0 * phase)
		var f := inside * envelope * rib
		return Vector3(x * (sec.x + f), y * (sec.y + f), z)

	var p := Grund._surface(h, z, a)

	if h.kind == WAIST:
		var w := 1.0 - smoothstep(57.0, 82.0, absf(z))
		var f := 3.8 * _crease(z, -62.0 + 13.0 * sin(a + 0.7), 6.7)
		f += 3.5 * _crease(z, -30.0 + 19.0 * cos(2.0 * a), 6.8)
		f += 4.1 * _crease(z, 12.0 - 20.0 * sin(a - 0.3), 7.5)
		f += 3.7 * _crease(z, 48.0 + 13.0 * sin(2.0 * a + 0.9), 6.2)
		f += 0.8 * sin(17.0 * a + 0.035 * z)
		p += Vector3(x, y, 0) * f * w

	elif h.kind == CHEST:
		var w := smoothstep(118.0, 153.0, z)
		w *= 1.0 - smoothstep(176.0, 207.0, z)
		var roll := 3.8 * _g(z, 151.0 + 3.0 * y, 8.5)
		roll -= 2.1 * _g(z, 167.0, 6.0)
		p += Vector3(x, y, 0) * roll * w

	elif h.kind == PELVIS:
		var w := smoothstep(-165.0, -135.0, z)
		w *= 1.0 - smoothstep(-112.0, -85.0, z)
		var roll := 3.6 * _g(z, -123.0 + 3.0 * y, 8.0)
		roll -= 2.0 * _g(z, -139.0, 6.5)
		p += Vector3(x, y, 0) * roll * w

		# Laenglicher Ansatz des Gesaesses im selben Netz wie die Hose.
		var lateral := _g(absf(x), 0.94, 0.18)
		var hip := _g(z, 48.0 - 17.0 * y, 50.0)
		var seat := _g(y, -0.29, 0.51)
		var muscle := lateral * hip * seat
		var mask := smoothstep(-56.0, -18.0, z)
		mask *= 1.0 - smoothstep(113.0, 151.0, z)
		p.x += x * muscle * 21.0 * mask
		p.y -= muscle * 10.0 * mask
		var pull := 3.2 * _crease(z, 7.0 - 31.0 * y, 8.5)
		p += Vector3(x, y, 0) * pull * lateral * mask

	elif h.kind == SOCKET:
		var w := smoothstep(h.lo, -41.0, z)
		w *= 1.0 - smoothstep(2.0, h.hi, z)
		p.x -= h.side * 5.0 * w
		p.y += 3.5 * w

	elif h.joint:
		var d := _distance(h, z)
		var blend := smoothstep(41.0, 69.0, d)
		if d < 69.0:
			var sec := Grund._section(h, z)
			var plain := Vector3(x * sec.x, y * sec.y + sec.z, z)
			p = plain.lerp(p, blend)

		if h.kind == THIGH:
			# Zugfalten laufen zur Innenseite der Leiste aus.
			var inner := _g(sx, -0.76, 0.46)
			var gate := smoothstep(-48.0, 9.0, z)
			gate *= 1.0 - smoothstep(97.0, 145.0, z)
			var pull := 3.5 * _crease(z, 28.0 + 28.0 * y, 8.0)
			pull += 2.9 * _crease(z, 58.0 + 24.0 * y, 7.5)
			pull += 2.1 * _crease(z, 84.0 + 15.0 * y, 8.5)
			p += Vector3(x, y, 0) * pull * inner * gate

	return p


static func _color(h: Haut, p: Vector3, a: float) -> Color:
	var z := p.z
	var x := cos(a) * h.side
	var y := sin(a)

	if h.kind == BEND:
		var inside := maxf(-y, 0.0)
		var phase := z / h.length * 5.0 * PI + 0.48 * cos(a)
		var amount := 0.035 + 0.032 * inside * sin(phase)
		return UNDER.lerp(Color("555c60"), amount)

	if h.kind == SOCKET:
		var v := 0.014 * sin(5.0 * a + z * 0.027)
		return _shade(SUIT, 1.0 + v)

	if not h.joint:
		var c := Grund._cloth_color(h, p, a)
		if h.kind == PELVIS:
			var w := _g(z, 51.0, 60.0) * _g(absf(x), 0.95, 0.22)
			c = c.lerp(SUIT, w * 0.74)
		return c

	var d := _distance(h, z)
	var c := SUIT
	var variation := 0.018 * sin(7.0 * a + z * 0.021)
	variation += 0.014 * sin(3.0 * a - z * 0.047)
	var soil := 0.0
	var fade := 0.0

	if h.upper:
		soil = 0.11 * _g(d, 90.0, 29.0) * maxf(-y, 0.0)
		fade = 0.15 * _g(z, 93.0, 69.0) * maxf(x, 0.0)
		var root := smoothstep(0.0, 44.0, z)
		soil *= root
		fade *= root
		variation *= root
	else:
		var ankle := h.length - z
		if ankle <= 32.0:
			return DARK
		if h.kind == SHIN:
			c = c.lerp(Color("888b7b"), smoothstep(175.0, 207.0, z))
		soil = 0.12 * _g(z, 93.0, 38.0) * maxf(y, 0.0)
		soil += 0.24 * _g(ankle, 55.0, 18.0)
		fade = 0.13 * _g(z, 138.0, 54.0) * maxf(x, 0.0)

	var clean := smoothstep(40.0, 73.0, d)
	c = c.lerp(DIRT, clampf(soil * clean, 0.0, 0.4))
	c = c.lerp(LIGHT, clampf(fade * clean, 0.0, 0.25))
	var groove := minf(Grund._fold(h, z, a), 0.0)
	return _shade(c, 1.0 + clean * (variation + groove * 0.014))


static func _body(k: MeshKit, h: Haut) -> void:
	var cloth := PackedInt32Array()
	var fur := PackedInt32Array()
	var first := _surface(h, h.lo, 0.0)
	h.points.push_back(first)
	h.colors.push_back(_color(h, first, 0.0))

	if not h.custom_z.is_empty():
		h.rings = h.custom_z.size()

	for j in h.rings:
		var z: float
		if not h.custom_z.is_empty():
			z = h.custom_z[j]
		else:
			z = Grund._ring_z(h, j)

		h.zz.push_back(z)
		var base := h.points.size()
		for i in h.sides:
			var a := TAU * float(i) / float(h.sides)
			var p := _surface(h, z, a)
			h.points.push_back(p)
			h.colors.push_back(_color(h, p, a))

		if j == 0:
			if Grund._is_fur(h, h.lo):
				Grund._cap(fur, base, 0, h.sides, true)
			else:
				Grund._cap(cloth, base, 0, h.sides, true)
		else:
			var prev: float = h.zz[j - 1]
			if Grund._is_fur(h, (prev + z) * 0.5):
				Grund._join(fur, base - h.sides, base, h.sides)
			else:
				Grund._join(cloth, base - h.sides, base, h.sides)

	var pole := h.points.size()
	var last := _surface(h, h.hi, 0.0)
	h.points.push_back(last)
	h.colors.push_back(_color(h, last, 0.0))
	if Grund._is_fur(h, h.hi):
		Grund._cap(fur, pole - h.sides, pole, h.sides, false)
	else:
		Grund._cap(cloth, pole - h.sides, pole, h.sides, false)

	if not cloth.is_empty():
		k.mat(UNDER if h.kind == BEND else SUIT, 0.0, 0.85)
		k.raw(h.points, cloth, 82.0, h.colors)

	if not fur.is_empty():
		var fc := DARK if h.kind == FOREARM or h.kind == SHIN else FUR
		k.mat(fc, 0.0, 0.95, 0.011)
		k.raw(h.points, fur, 80.0, h.colors)


static func _normal(h: Haut, z: float, a: float) -> Vector3:
	var da := _surface(h, z, a + 0.009) - _surface(h, z, a - 0.009)
	var z0 := maxf(h.lo, z - 0.55)
	var z1 := minf(h.hi, z + 0.55)
	var dz := _surface(h, z1, a) - _surface(h, z0, a)
	var n := da.cross(dz)
	if n.length_squared() < 0.000001:
		return Vector3(cos(a), sin(a), 0.0)
	return n.normalized()


static func _on(h: Haut, z: float, a: float, lift: float) -> Vector3:
	return Grund._at(h, z, a) + _normal(h, z, a) * lift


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
		var sec := Grund._section(h, z)
		var r := maxf(10.0, Vector2(sec.x * sin(a), sec.y * cos(a)).length())
		var da := width * 0.5 / r
		for i in 3:
			var q := float(i - 1)
			var depth := lift if i == 1 else -0.35
			if j == 0 or j == steps:
				depth = -0.4
			pts.push_back(_on(h, z, a + da * q, offset + depth))
			cols.push_back(color if i == 1 else _shade(color, 0.79))

		if j > 0:
			for i in 2:
				var b := (j - 1) * 3 + i
				idx.append_array(PackedInt32Array([
					b, b + 3, b + 1,
					b + 1, b + 3, b + 4
				]))

	k.mat(color, 0.0, 0.85)
	k.raw(pts, idx, 80.0, cols)


static func _belt(
	k: MeshKit, h: Haut, z0: float, width: float,
	color: Color, height: float = 3.0,
	wave: float = 0.0, slant: float = 0.0,
	base_lift: float = 0.0
) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var offsets := PackedFloat32Array([-0.5, -0.43, 0.0, 0.43, 0.5])
	var lifts := PackedFloat32Array([
		-0.65, height * 0.89, height, height * 0.89, -0.65
	])

	for j in 5:
		var offset: float = offsets[j]
		var lift: float = lifts[j]
		for i in h.sides:
			var a := TAU * float(i) / float(h.sides)
			var z := z0 + width * offset + wave * cos(2.0 * a) + slant * sin(a)
			var c := color
			if j == 0 or j == 4:
				c = _shade(c, 0.68)
			elif j == 1 or j == 3:
				c = _shade(c, 1.12)
			pts.push_back(_on(h, z, a, lift + base_lift))
			cols.push_back(_shade(c, 1.0 + 0.025 * sin(5.0 * a)))

		if j > 0:
			Grund._join(idx, (j - 1) * h.sides, j * h.sides, h.sides)

	k.mat(color, 0.0, 0.85)
	k.raw(pts, idx, 80.0, cols)


# ---------------------------------------------------------------------------
# Runde Polster, Besatz und Taschen
# ---------------------------------------------------------------------------

## Konzentrische Schnittlinien einer weichen Superellipse.
## Die aeusserste Linie versinkt im Stoff, die vorletzten bilden die Naht.
static func _patch(
	k: MeshKit, h: Haut, a0: float, z0: float,
	half_a: float, half_z: float, height: float,
	color: Color, sides: int = 24, rings: int = 7,
	lanes: int = 0, slant: float = 0.0,
	base_lift: float = 0.0, exponent: float = 0.68,
	stitched: bool = true
) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var n := maxi(12, sides)
	var rows := maxi(5, rings)

	pts.push_back(_on(h, z0, a0, base_lift + height))
	cols.push_back(_shade(color, 1.045))

	for j in rows:
		var r: float
		if j == rows - 1:
			r = 1.0
		elif j == rows - 2:
			r = 0.968
		elif j == rows - 3:
			r = 0.915
		elif j == rows - 4:
			r = 0.866
		else:
			r = 0.80 * float(j + 1) / float(rows - 3)

		var base := pts.size()
		for i in n:
			var phi := TAU * float(i) / float(n)
			var ca := cos(phi)
			var sa := sin(phi)
			var u := signf(ca) * pow(absf(ca), exponent) * r
			var v := signf(sa) * pow(absf(sa), exponent) * r
			var a := a0 + half_a * u + slant * v
			var z := z0 + half_z * v
			var dome := sqrt(maxf(0.0, 1.0 - r * r))
			var roll := 1.0 - smoothstep(0.84, 1.0, r)
			var lift := height * (0.53 * roll + 0.47 * dome)
			var groove := 0.0

			if lanes > 1:
				for lane in range(1, lanes):
					var center := -1.0 + 2.0 * float(lane) / float(lanes)
					groove += _g(v, center + 0.055 * u * u, 0.047)
				groove *= 1.0 - smoothstep(0.68, 0.9, r)
				lift -= height * 0.20 * groove

			var c := color.lerp(THREAD, 0.22 * groove)
			if j == rows - 1:
				lift = -0.85
				c = _shade(color, 0.78)
			elif j == rows - 2:
				lift = height * 0.25 + 0.25
				c = _shade(color, 0.91)
			elif j == rows - 3 and stitched:
				lift -= minf(0.8, height * 0.13)
				c = color.lerp(THREAD, 0.77)
			elif j == rows - 4 and stitched:
				c = color.lerp(LIGHT, 0.22)

			c = _shade(c, 1.0 + 0.036 * dome + 0.012 * sin(7.0 * a + z * 0.05))
			pts.push_back(_on(h, z, a, base_lift + lift))
			cols.push_back(c)

		if j == 0:
			# In der Ebene Winkel/Laenge nimmt phi gegen den Uhrzeigersinn zu.
			Grund._cap(idx, base, 0, n, false)
		else:
			Grund._join(idx, base, base - n, n)

	k.mat(color, 0.0, 0.85)
	k.raw(pts, idx, 85.0, cols)


static func _pocket(
	k: MeshKit, h: Haut, a: float, z: float,
	ha: float, hz: float, depth: float, side: float
) -> void:
	_patch(k, h, a, z, ha, hz, depth,
		OLIVE, 24, 6, 0, 0.035 * side, 0.0, 0.48)
	_patch(k, h, a - 0.025 * side, z - hz * 0.33,
		ha * 0.83, hz * 0.39, 3.9,
		Color("7c806b"), 20, 5, 0, 0.016 * side,
		depth * 0.67, 0.53)
	_patch(k, h, a, z - hz * 0.08,
		ha * 0.22, hz * 0.29, 2.7,
		WEB, 12, 5, 0, 0.0, depth * 0.94, 0.55, false)

	var n := _normal(h, z, a)
	var p := _on(h, z, a, depth + 2.9)
	k.mat(STEEL, 0.57, 0.48)
	k.push_dir(p, n)
	k.cyl(4.0, 2.2, 8, 0.55)
	k.pop()


# ---------------------------------------------------------------------------
# Ellbogen und Knie
# ---------------------------------------------------------------------------

## Lokales +Y zeigt zum oberen Glied.
## TURN bildet die Schnittachse +Z auf -Y und die Aussenseite +Y auf +Z ab.
static func _bend(k: MeshKit, knee: bool) -> void:
	# Kugel aus Stoff: sieht in jeder Beugung gleich aus. Die dunklen Futter der Glieder (_inner_cap) schliessen buendig an.
	var r := 60.5 if knee else 51.5
	var profile: Array[Vector4] = []
	var zz := PackedFloat32Array()
	for n in 23:
		var w := lerpf(-1.44, 1.44, float(n) / 22.0)
		var z := r * sin(w)
		zz.push_back(z)
		profile.push_back(Vector4(z, r * cos(w), r * cos(w), 0))
	var h := Haut.new(BEND, profile, -r, r, 1.0, 23, 24, r)
	h.custom_z = zz

	k.push(Vector3.ZERO, TURN)
	_body(k, h)

	# Der Besatz bleibt vollstaendig auf der glatten Aussenseite.
	_patch(k, h, HALF_PI, 0.0,
		0.86 if knee else 0.84,
		42.0 if knee else 35.5,
		6.6 if knee else 5.6,
		QUILT, 32, 9, 3, 0.0, 0.0, 0.76)

	k.pop()


## Die dunkle Innenkuppe ist ein eigener, geschlossener Stoffkoerper.
## Unterschiedliche Radien und Tiefen vermeiden gleiche Endflaechen.
static func _inner_cap(k: MeshKit, h: Haut) -> void:
	# knapp unter dem Saum des Aermels, laeuft bis ans Gelenk in die Stoffkugel
	var r := 52.6 if h.knee else 44.6
	if not h.upper:
		r -= 0.6

	var tip := 3.2 if h.upper else 5.1
	var profile := PackedVector2Array([
		Vector2(0, tip),
		Vector2(r * 0.6, tip + 0.6),
		Vector2(r * 0.93, tip + 5.0),
		Vector2(r, tip + 12.0),
		Vector2(r, 33.5),
		Vector2(r * 0.94, 36.0),
		Vector2(0, 36.5)
	])

	var pos := Vector3(0, 0, h.length if h.upper else 0.0)
	var rot := Vector3(-90, 0, 0) if h.upper else TURN
	k.mat(UNDER, 0.0, 0.85)
	k.push(pos, rot)
	k.lathe(profile, 16, 85.0)
	k.pop()


## Feine Naht auf dem hellen Saum.
static func _hem(k: MeshKit, h: Haut) -> void:
	var center := h.length - 36.5 if h.upper else 36.5
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for j in 3:
		var z := center + float(j - 1) * 1.05
		for i in h.sides:
			var a := TAU * float(i) / float(h.sides)
			var lift := 0.84 if j == 1 else -0.18
			pts.push_back(_on(h, z, a, lift))
			cols.push_back(THREAD if j == 1 else CANVAS)
		if j > 0:
			Grund._join(idx, (j - 1) * h.sides, j * h.sides, h.sides)
	k.mat(THREAD, 0.0, 0.85)
	k.raw(pts, idx, 80.0, cols)


# ---------------------------------------------------------------------------
# Brust, Schulter, Kragen und Gurte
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
		Vector4(137, 134, 126, 0),
		Vector4(146, 131, 123, 0),
		Vector4(157, 130, 122, 0),
		Vector4(170, 128, 120, 0),
		Vector4(181, 124, 116, 0),
		Vector4(194, 116, 108, 0)
	]
	var h := Haut.new(CHEST, profile, -260.0, 260.0, 1.0, 34, 36)
	_body(k, h)

	for s: float in [-1.0, 1.0]:
		var a := _side_angle(-1.105, s)
		_patch(k, h, a, -55.0, 0.345, 102.0, 8.5,
			QUILT, 26, 8, 4, 0.045 * s, 0.0, 0.55)
		_seam(k, h, _side_angle(0.54, s), -149.0, 115.0,
			THREAD, 3.2, 1.1, -0.19 * s, 24)
		_seam(k, h, _side_angle(0.60, s), -141.0, 102.0,
			LIGHT, 2.3, 1.0, -0.19 * s, 22)

	_seam(k, h, -HALF_PI, -192.0, 126.0, WEB, 17.0, 2.8, 0.0, 32)
	for s: float in [-1.0, 1.0]:
		_seam(k, h, -HALF_PI + s * 0.067, -182.0, 120.0,
			LIGHT, 2.8, 1.15, 0.0, 28)

	for i in 9:
		var z := -164.0 + 28.0 * float(i)
		# Die kurzen Querstege liegen auf der Bauchleiste.
		var p := _on(h, z, -HALF_PI, 3.0)
		var n := _normal(h, z, -HALF_PI)
		var x := Vector3.RIGHT
		var y := n.cross(x).normalized()
		x = y.cross(n).normalized()
		k.push_x(Transform3D(Basis(x, y, n), p))
		k.mat(CANVAS, 0.0, 0.85)
		k.box(Vector3(16, 5.5, 2.1), 0.0)
		k.pop()

	_belt(k, h, 112.0, 24.0, WEB, 3.2, 4.0, -5.0)
	_belt(k, h, 133.0, 5.5, ORANGE, 1.65, 2.0, -2.0)
	_belt(k, h, -62.0, 19.0, WEB, 3.0, 8.0, -12.0)

	for s: float in [-1.0, 1.0]:
		_shoulder(k, s)
		_harness(k, h, s)

	_collar(k)
	Grund._pack(k)


static func _shoulder(k: MeshKit, side: float) -> void:
	var pos := Vector3(155.0 * side, -30.0, -100.0)
	var profile: Array[Vector4] = [
		Vector4(-65, 39, 49, 5),
		Vector4(-49, 51, 60, 4),
		Vector4(-32, 58, 64, 2),
		Vector4(-13, 61, 63, 1),
		Vector4(0, 62, 62, 0),
		Vector4(12, 58, 59, 0)
	]
	var h := Haut.new(SOCKET, profile, -89.0, 53.0, side, 13, 18)
	k.push(pos, TURN)
	_body(k, h)

	# Flache Kappe mit umlaufender Steppkante.
	var a := _side_angle(0.12, side)
	_patch(k, h, a, -22.0, 0.86, 39.0, 4.1,
		QUILT, 24, 6, 2, -0.085 * side, 0.0, 0.83)
	k.pop()


static func _collar(k: MeshKit) -> void:
	k.push(Vector3(0, 12, -215), TURN)

	k.mat(UNDER, 0.0, 0.85)
	k.lathe(PackedVector2Array([
		Vector2(84, 18), Vector2(83, -5), Vector2(84, -19),
		Vector2(87, -25), Vector2(91, -26), Vector2(94, -21),
		Vector2(95, 7), Vector2(90, 18), Vector2(84, 18)
	]), 28, 80.0)

	k.mat(QUILT, 0.0, 0.85)
	k.lathe(PackedVector2Array([
		Vector2(89, -24), Vector2(94, -28), Vector2(100, -27),
		Vector2(105, -21), Vector2(108, -11), Vector2(109, 3),
		Vector2(106, 15), Vector2(100, 25), Vector2(91, 28),
		Vector2(89, 15), Vector2(89, -24)
	]), 28, 80.0)

	k.mat(THREAD, 0.0, 0.85)
	k.push(Vector3(0, -17, 0))
	k.torus(106.3, 1.35, 28, 5)
	k.pop()
	k.pop()

	# Gerafftes Futter zwischen Kragen und beweglichem Hals.
	# Die obere Oeffnung folgt bereits dem hoeheren Halsansatz.
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var radii := PackedFloat32Array([91, 88, 82, 75, 68, 60, 51, 43])
	var depths := PackedFloat32Array([-224, -237, -243, -249, -254, -255, -249, -235])
	var shifts := PackedFloat32Array([12, 13, 15, 18, 22, 25, 28, 30])
	var n := 32

	for j in 8:
		var r: float = radii[j]
		var z: float = depths[j]
		var cy: float = shifts[j]
		var t := float(j) / 7.0
		for i in n:
			var a := TAU * float(i) / float(n)
			var phase := 11.0 * a + 2.3 * t + 0.6 * sin(3.0 * a)
			var gather := sin(PI * t) * (2.7 * sin(phase) + 1.1 * sin(6.0 * a))
			var throat := maxf(-sin(a), 0.0)
			var rr := r + gather
			var zz := z - 4.6 * throat * sin(PI * t)
			zz += 1.7 * cos(phase) * sin(PI * t)
			pts.push_back(Vector3(
				rr * cos(a),
				cy + rr * sin(a),
				zz
			))
			var c := UNDER.lerp(Color("555d60"),
				0.10 + 0.045 * sin(phase) + 0.035 * throat)
			cols.push_back(c)
		if j > 0:
			# Duennere Radien liegen weiter vorn, Normalen zeigen nach -Z.
			Grund._join(idx, j * n, (j - 1) * n, n)

	k.mat(UNDER, 0.0, 0.85)
	k.raw(pts, idx, 85.0, cols)


static func _strap_point(
	h: Haut, side: float, t: float, q: float
) -> Vector3:
	var a0 := 1.26 - 2.56 * t
	var z0 := -56.0 + 164.0 * t - 10.0 * sin(PI * t)
	var a := _side_angle(a0, side)
	var az := a - side * q * 0.032
	var z := z0 - q * 11.5

	var over := 3.7 * smoothstep(0.84, 0.98, t)
	over += 3.4 * _g(z + 62.0 - 8.0 * cos(2.0 * az)
		+ 12.0 * sin(az), 0.0, 14.0)

	# Ueber den Brustbesatz hinweg, danach in den Quergurt.
	var chest_pad := _g(a0, -1.105, 0.31)
	chest_pad *= 1.0 - smoothstep(17.0, 51.0, z)
	over += 8.3 * chest_pad

	var lift := 3.4 - 0.55 * q * q
	if absf(q) > 0.99:
		lift = -0.38

	var p := _on(h, z, az, lift + over)
	var plate := Vector3(
		side * (52.0 + 10.0 * q),
		153.0,
		-57.0 - 6.0 * q
	)
	return plate.lerp(p, smoothstep(0.0, 0.105, t))


static func _harness(k: MeshKit, h: Haut, side: float) -> void:
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var steps := 34
	var across := PackedFloat32Array([-1.0, -0.82, -0.53, 0.53, 0.82, 1.0])

	for j in steps + 1:
		var t := float(j) / float(steps)
		for i in 6:
			var q: float = across[i]
			var c := WEB
			if i == 1:
				c = Color("626456")
			elif i == 4:
				c = ORANGE
			elif i == 0 or i == 5:
				c = _shade(WEB, 0.78)
			pts.push_back(_strap_point(h, side, t, q))
			cols.push_back(c)

	for j in steps:
		for i in 5:
			var b := j * 6 + i
			var p: Vector3 = pts[b]
			var cross_dir: Vector3 = pts[b + 1] - p
			var along: Vector3 = pts[b + 6] - p
			var t := float(j) / float(steps)
			var a := _side_angle(1.26 - 2.56 * t, side)
			var n := _normal(h, p.z, a)
			if cross_dir.cross(along).dot(n) > 0.0:
				idx.append_array(PackedInt32Array([
					b, b + 6, b + 1,
					b + 1, b + 6, b + 7
				]))
			else:
				idx.append_array(PackedInt32Array([
					b, b + 1, b + 6,
					b + 1, b + 7, b + 6
				]))

	k.mat(WEB, 0.0, 0.85)
	k.raw(pts, idx, 80.0, cols)

	# Kleine Endschliesse auf dem umlaufenden Brustgurt.
	var center := _strap_point(h, side, 0.982, 0.0)
	var n := _normal(h, center.z, _side_angle(-1.254, side))
	var by := (_strap_point(h, side, 1.0, 0.0)
		- _strap_point(h, side, 0.95, 0.0)).normalized()
	var bx := by.cross(n).normalized()
	by = n.cross(bx).normalized()
	k.push_x(Transform3D(Basis(bx, by, n), center + n * 1.2))
	k.mat(STEEL, 0.63, 0.48)
	k.frame(MeshKit.round_rect(29, 20, 3.5, 2),
		MeshKit.round_rect(22, 13, 2, 2), 3.3)
	k.mat(IRON, 0.55, 0.48)
	k.box(Vector3(23, 3.0, 3.5), 0.65)
	k.pop()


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
	var h := Haut.new(WAIST, profile, -160.0, 160.0, 1.0, 38, 36)
	h.custom_z = PackedFloat32Array([
		-156, -148, -136, -120, -102, -86,
		-77, -71, -65, -59, -53, -47, -41,
		-35, -29, -23, -17, -11, -5,
		1, 7, 13, 19, 25, 31, 37,
		43, 49, 55, 61, 67, 73, 79,
		90, 106, 126, 143, 155
	])
	_body(k, h)

	for s: float in [-1.0, 1.0]:
		_seam(k, h, _side_angle(-0.25, s), -91.0, 92.0,
			Color("41474b"), 3.1, 1.0, 0.14 * s, 20)
		_seam(k, h, _side_angle(0.76, s), -87.0, 85.0,
			Color("383e42"), 2.4, 0.95, -0.12 * s, 18)


static func _pelvis(k: MeshKit) -> void:
	var profile: Array[Vector4] = [
		Vector4(-154, 119, 111, 0),
		Vector4(-145, 125, 117, 0),
		Vector4(-140, 128, 120, 0),
		Vector4(-129, 129, 121, 0),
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
	var h := Haut.new(PELVIS, profile, -200.0, 200.0, 1.0, 34, 38)
	_body(k, h)

	_belt(k, h, -91.0, 28.0, CANVAS, 3.0, 3.0, -3.0)
	_belt(k, h, -66.0, 25.0, WEB, 3.2, 4.0, 1.0)
	_belt(k, h, -105.0, 5.0, ORANGE, 1.6, 3.0, -3.0, 1.1)

	for s: float in [-1.0, 1.0]:
		_seam(k, h, _side_angle(0.73, s), -83.0, 140.0,
			THREAD, 3.3, 1.0, -0.22 * s, 24)
		_seam(k, h, _side_angle(-0.91, s), -80.0, 115.0,
			CANVAS, 3.5, 1.1, 0.19 * s, 21)
		_pocket(k, h, _side_angle(0.235, s), -37.0,
			0.29, 46.0, 26.0, s)

	_patch(k, h, 0.92, 54.0, 0.19, 25.0, 2.1,
		ORANGE, 24, 6, 0, -0.047, 0.0, 0.59)
	_seam(k, h, 0.91, 37.0, 72.0,
		LIGHT, 1.9, 0.9, -0.02, 7, 1.8)

	var loop := PackedVector3Array()
	for j in 10:
		var t := float(j) / 9.0
		var a := 2.27 + 0.33 * t
		var z := -65.0 + 35.0 * sin(PI * t)
		loop.push_back(_on(h, z, a, 1.0 + 16.0 * sin(PI * t)))
	k.mat(ORANGE, 0.0, 0.85)
	k.tube(loop, 3.2, 6, true)

	k.push(Vector3(0, 45, 170), TURN)
	k.mat(UNDER, 0.0, 0.85)
	k.lathe(PackedVector2Array([
		Vector2(43, -9), Vector2(44, 3), Vector2(46, 7),
		Vector2(50, 7), Vector2(54, 3), Vector2(57, -6),
		Vector2(55, -13), Vector2(48, -15), Vector2(43, -9)
	]), 24, 80.0)
	k.mat(QUILT, 0.0, 0.85)
	k.push(Vector3(0, -3, 0))
	k.torus(53.5, 5.3, 24, 7)
	k.pop()
	k.pop()


static func _neck(k: MeshKit) -> void:
	var profile: Array[Vector4] = [
		Vector4(-52, 70, 70, 0),
		Vector4(-36, 72, 71, 0),
		Vector4(-17, 75, 74, 0),
		Vector4(5, 78, 77, 0),
		Vector4(26, 80, 79, 0),
		Vector4(47, 80, 79, 0)
	]
	var h := Haut.new(NECK, profile, -100.0, 100.0, 1.0, 30, 36)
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
		Vector4(296, 46, 46, 0),
		Vector4(301, 47.2, 47.2, 0),
		Vector4(304, 48.0, 48.0, 0),
		Vector4(307, 47.2, 47.2, 0),
		Vector4(309, 44.5, 44.5, 0),
		Vector4(310, 39.6, 39.6, 0)
	]
	var h := Haut.new(ARM, profile, -60.0, 311.8, side, 27, 24, 340.0)
	h.custom_z = PackedFloat32Array([
		-57, -51, -42, -30, -15, 0, 16, 33,
		51, 70, 90, 110, 130, 150, 171, 192,
		213, 233, 251, 267, 281, 291, 296,
		301, 304, 307, 309, 310
	])

	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_inner_cap(k, h)
	_hem(k, h)

	_seam(k, h, _side_angle(-0.28, side), 9.0, 303.0,
		THREAD, 3.2, 1.0, 0.155 * side, 26)
	_seam(k, h, _side_angle(-0.35, side), 16.0, 278.0,
		LIGHT, 2.0, 1.0, 0.155 * side, 24)
	_seam(k, h, _side_angle(1.91, side), 37.0, 274.0,
		CANVAS, 3.1, 1.0, 0.18 * side, 20)

	_belt(k, h, 260.0, 8.0, CANVAS, 1.8, 3.0, 4.0)
	_patch(k, h, _side_angle(0.48, side), 138.0, 0.51, 67.0,
		4.3, QUILT, 24, 7, 3, 0.09 * side, 0.0, 0.61)

	if side < 0.0:
		_patch(k, h, _side_angle(-0.67, side), 183.0, 0.27, 25.0,
			2.0, ORANGE, 20, 5, 0, -0.08, 0.0, 0.58)
		_seam(k, h, _side_angle(-0.67, side), 164.0, 202.0,
			LIGHT, 1.7, 0.9, 0.025, 7, 1.8)
	k.pop()


static func _forearm(k: MeshKit, side: float, tool: bool) -> void:
	var profile: Array[Vector4] = [
		Vector4(30, 38.5, 38.5, 0),
		Vector4(31, 43.9, 43.9, 0),
		Vector4(33, 47.0, 47.0, 0),
		Vector4(36, 48.4, 48.4, 0),
		Vector4(39, 47.8, 47.8, 0),
		Vector4(44, 47, 47, 0),
		Vector4(84, 47, 47, -1),
		Vector4(131, 44, 45, -1),
		Vector4(183, 41, 41, 0),
		Vector4(232, 37, 38, 0),
		Vector4(275, 35, 36, 0),
		Vector4(299, 36, 36, 0),
		Vector4(308, 34, 34, 0),
		Vector4(340, 34, 34, 0)
	]
	var h := Haut.new(FOREARM, profile, 28.3, 372.0,
		side, 25, 18 if tool else 22, 340.0)
	h.custom_z = PackedFloat32Array([
		30, 31, 33, 36, 39, 44, 52, 64,
		80, 99, 120, 141, 162, 183, 206,
		229, 251, 271, 287, 299, 308,
		324, 340, 353, 364, 370
	])

	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_inner_cap(k, h)
	_hem(k, h)

	_seam(k, h, _side_angle(-0.25, side), 39.0, 294.0,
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
			4.5, QUILT, 26, 7, 3, -0.075 * side, 0.0, 0.62)

	k.pop()

	if tool:
		Grund._cutter(k)


static func _thigh(k: MeshKit, side: float) -> void:
	var profile: Array[Vector4] = [
		Vector4(-22, 76, 77, 0),
		Vector4(0, 80, 80, 0),
		Vector4(46, 80, 80, -1),
		Vector4(105, 77, 78, -2),
		Vector4(167, 72, 73, 0),
		Vector4(223, 65, 66, 1),
		Vector4(281, 57, 59, 2),
		Vector4(333, 54, 54, 1),
		Vector4(338, 54.7, 54.7, 0),
		Vector4(344, 56.0, 56.0, 0),
		Vector4(347, 55.0, 55.0, 0),
		Vector4(349, 51.1, 51.1, 0),
		Vector4(350, 45.5, 45.5, 0)
	]
	var h := Haut.new(THIGH, profile, -77.0, 351.8,
		side, 28, 22, 380.0)
	h.custom_z = PackedFloat32Array([
		-74, -68, -58, -45, -30, -15, 0,
		15, 30, 45, 60, 76, 93, 112,
		133, 155, 178, 201, 224, 248,
		272, 293, 311, 325, 333, 338,
		344, 347, 349, 350
	])

	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_inner_cap(k, h)
	_hem(k, h)

	_seam(k, h, _side_angle(-0.42, side), 8.0, 335.0,
		THREAD, 3.5, 1.05, 0.16 * side, 26)
	_seam(k, h, _side_angle(-0.48, side), 17.0, 317.0,
		LIGHT, 2.3, 1.0, 0.16 * side, 25)
	_seam(k, h, _side_angle(1.84, side), 22.0, 320.0,
		CANVAS, 3.4, 1.0, 0.18 * side, 22)

	_pocket(k, h, _side_angle(0.27, side), 159.0,
		0.47, 58.0, 13.5, side)
	_patch(k, h, _side_angle(1.12, side), 243.0, 0.49, 55.0,
		5.2, QUILT, 22, 6, 3, -0.08 * side, 0.0, 0.63)
	_belt(k, h, 302.0, 8.0, CANVAS, 1.8, 3.0, -3.0)
	k.pop()


static func _shin(k: MeshKit, side: float) -> void:
	var profile: Array[Vector4] = [
		Vector4(30, 44.2, 44.2, 0),
		Vector4(31, 50.0, 50.0, 0),
		Vector4(33, 54.0, 54.0, 0),
		Vector4(36, 56.3, 56.3, 0),
		Vector4(39, 55.8, 55.8, 0),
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
	var h := Haut.new(SHIN, profile, 28.4, 413.0, side, 27, 22, 380.0)
	h.custom_z = PackedFloat32Array([
		30, 31, 33, 36, 39, 43, 52,
		65, 82, 101, 122, 145, 169, 193,
		217, 241, 264, 285, 304, 321,
		336, 348, 363, 380, 394, 404, 411
	])

	k.push(Vector3.ZERO, TURN)
	_body(k, h)
	_inner_cap(k, h)
	_hem(k, h)

	_seam(k, h, _side_angle(-0.31, side), 40.0, 340.0,
		THREAD, 3.1, 1.0, 0.18 * side, 25)
	_seam(k, h, _side_angle(-0.39, side), 48.0, 327.0,
		LIGHT, 2.0, 1.0, 0.18 * side, 23)

	_patch(k, h, _side_angle(1.39, side), 263.0,
		0.82, 78.0, 5.2, Color("777b6e"), 28, 8, 3,
		0.065 * side, 0.0, 0.59)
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
# Zugreifende Vorderpfoten
# ---------------------------------------------------------------------------

static func _grip(k: MeshKit, side: float) -> void:
	var width := 40.0
	var front := -49.0
	var heel := 27.0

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
			var a := Grund._paw_angle(i)
			var regular := TAU * (float(i) + 0.5) / 32.0
			a = lerpf(a, regular, smoothstep(0.0, 0.37, t))
			var p := Grund._surface(h, z, a)
			var q := Grund._paw_front(i, width, front)
			q.z += z - front
			p = q.lerp(p, smoothstep(0.0, 0.34, t))
			p.y += 2.2 * _g(z, -19.0, 14.0) * maxf(sin(a), 0.0)
			p.y = maxf(p.y, -32.5)
			p.x = clampf(p.x, -width, width)
			pts.push_back(p)
			cols.push_back(Grund._paw_color(a, z))

		if j > 0:
			Grund._join(idx, base - sides, base, sides)

	var heel_pole := pts.size()
	pts.push_back(Vector3(0, -2, heel))
	cols.push_back(DARK)
	Grund._cap(idx, heel_pole - sides, heel_pole, sides, false)

	var tips := PackedVector3Array()
	var directions := PackedVector3Array()
	var thumbs := PackedByteArray()
	var lengths := PackedFloat32Array([24.0, 35.0, 40.0, 37.0, 29.0])

	for f in 5:
		var toe_index := f if side < 0.0 else 4 - f
		var thumb := toe_index == 0
		var fraction := (float(f) - 2.0) * 0.5
		var length: float = lengths[toe_index]
		var boundary := PackedInt32Array()

		for q in 4:
			boundary.push_back(3 * f + q)
		for q in 4:
			boundary.push_back(31 - (3 * f + 3 - q))

		var root := Vector3.ZERO
		for q in 8:
			var vi: int = boundary[q]
			var bp: Vector3 = pts[vi]
			root += bp
		root /= 8.0

		var tip := Vector3(
			-fraction * 43.0,
			-71.5 + 4.3 * absf(fraction),
			front - length * 0.42
		)

		var handle1 := root + Vector3(
			-fraction * 10.0,
			4.5,
			-length * 1.02
		)
		var handle2 := tip + Vector3(
			-fraction * 2.0,
			8.0,
			-length * 0.55
		)

		if thumb:
			tip = Vector3(-side * 14.0, -65.0, front + 1.0)
			handle1 = root + Vector3(-side * 20.0, -2.0, 2.0)
			handle2 = tip + Vector3(-side * 24.0, 6.5, 14.0)

		var end_dir := (tip - handle2).normalized()
		tips.push_back(tip)
		directions.push_back(end_dir)
		thumbs.push_back(1 if thumb else 0)

		var prev := boundary
		var radius := 7.5 if thumb else 8.5
		var tangent_x := Vector3.RIGHT

		for j in 9:
			var t := float(j + 1) / 10.0
			var u := sin(t * HALF_PI)
			var center := root.bezier_interpolate(handle1, handle2, tip, u)
			var tangent := root.bezier_derivative(handle1, handle2, tip, u).normalized()
			if tangent.length_squared() < 0.5:
				tangent = Vector3.FORWARD

			tangent_x = (tangent_x - tangent * tangent_x.dot(tangent)).normalized()
			if tangent_x.length_squared() < 0.5:
				tangent_x = MeshKit.basis_y(tangent).x
			var tangent_y := tangent_x.cross(tangent).normalized()
			var r := radius * (1.0 + 0.10 * _g(u, 0.57, 0.17))
			r *= sqrt(maxf(0.0, 1.0 - pow(u, 5.0)))
			var curr := PackedInt32Array()

			for q in 8:
				var a := TAU * (float(q) + 0.5) / 8.0
				var offset := tangent_x * (cos(a) * r)
				offset += tangent_y * (sin(a) * r * 1.13)
				var vi: int = boundary[q]
				var orig: Vector3 = pts[vi] - root
				var p := center + (orig * (1.0 - 0.18 * u)).lerp(
					offset, smoothstep(0.0, 0.43, u))
				p.y = maxf(p.y, -74.8)
				curr.push_back(pts.size())
				pts.push_back(p)
				cols.push_back(Grund._paw_color(a, p.z))

			for q in 8:
				var next := (q + 1) % 8
				idx.append_array(PackedInt32Array([
					curr[q], prev[q], curr[next],
					curr[next], prev[q], prev[next]
				]))
			prev = curr

		var pole := pts.size()
		pts.push_back(tip)
		cols.push_back(DARK)
		for q in 8:
			idx.append_array(PackedInt32Array([
				pole, prev[q], prev[(q + 1) % 8]
			]))

	k.mat(DARK, 0.0, 0.95, 0.011)
	k.raw(pts, idx, 80.0, cols)
	_grip_pads(k, tips, directions, thumbs, side)


static func _grip_pads(
	k: MeshKit, tips: PackedVector3Array,
	directions: PackedVector3Array,
	thumbs: PackedByteArray, side: float
) -> void:
	# Handflaeche und Handwurzel behalten ihre Auflage bei -36 mm.
	Grund._pad(k, Vector3(0, -36, -27), 25.0, 20.0, 13.5, 12)
	Grund._pad(k, Vector3(0, -36, 2), 15.0, 14.0, 11.0, 10)

	for s: float in [-1.0, 1.0]:
		Grund._pad(k, Vector3(s * 16.5, -36, -36),
			10.0, 12.0, 11.4, 8, -s * 0.18)

	for f in 5:
		var tip: Vector3 = tips[f]
		var d: Vector3 = directions[f]
		var flag: int = thumbs[f]
		var thumb := flag != 0

		var inward := Vector3(0.0, 0.63, 0.78).normalized()
		if thumb:
			inward = Vector3(side * 0.83, 0.23, -0.51).normalized()

		var pc := tip - d * 7.7 + inward * 4.0
		pc.y = maxf(pc.y, -67.5)
		k.mat(PAD, 0.0, 0.76)
		k.push_dir(pc, inward)
		k.ellipsoid(Vector3(6.0, 4.6, 7.9), 8, 5)
		k.pop()

		var end := tip + d * 4.3 + inward * 1.9
		end.y = maxf(end.y, -75.0)
		if f == 2:
			end.y = -75.0

		var path := PackedVector3Array([
			tip - d * 5.0 - inward * 1.6,
			tip - d * 1.4 - inward * 1.4,
			tip + d * 1.5,
			end
		])
		k.mat(HORN, 0.0, 0.52)
		k.tube(path, 2.2, 6, true,
			PackedFloat32Array([2.35, 1.95, 1.1, 0.12]))

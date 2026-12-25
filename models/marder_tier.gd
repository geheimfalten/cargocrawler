extends RefCounted
## models/marder_tier.gd
## Gelenklokale Koerperteile des Schiffsmarders.
## Die gemeinsame Ringflaeche laeuft lokal entlang +Z.
## Bei Gliedern bildet eine Drehung um X daraus -Y.

const FUR := Color("7a4e31")
const DARK := Color("3d2a20")
const CREAM := Color("e6cfa6")
const BACK_FUR := Color("593823")
const BELLY := Color("ac7850")
const PAD := Color("2a2023")
const CLAW := Color("927b60")
const WEB := Color("2b3036")
const STEEL := Color("8a9196")
const GUNMETAL := Color("474c50")
const TANK := Color("727971")
const CUTTER := Color("c8743a")

const CHEST := 0
const WAIST := 1
const PELVIS := 2
const NECK := 3
const ARM := 4
const FOREARM := 5
const THIGH := 6
const SHIN := 7
const PAW := 8


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"chest", "waist", "pelvis", "neck",
		"arm_l", "arm_r", "forearm_l", "forearm_tool",
		"thigh_l", "thigh_r", "shin_l", "shin_r",
		"hand_l", "hand_r", "foot_l", "foot_r"
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"chest":
			_chest(k)
		"waist":
			_waist(k)
		"pelvis":
			_pelvis(k)
		"neck":
			_neck(k)
		"arm_l":
			_arm(k, -1.0)
		"arm_r":
			_arm(k, 1.0)
		"forearm_l":
			_forearm(k, -1.0, false)
		"forearm_tool":
			_forearm(k, 1.0, true)
		"thigh_l":
			_thigh(k, -1.0)
		"thigh_r":
			_thigh(k, 1.0)
		"shin_l":
			_shin(k, -1.0)
		"shin_r":
			_shin(k, 1.0)
		"hand_l":
			_paw(k, -1.0, false)
		"hand_r":
			_paw(k, 1.0, false)
		"foot_l":
			_paw(k, -1.0, true)
		"foot_r":
			_paw(k, 1.0, true)
		_:
			push_error("Unbekanntes Marderteil: " + id)
	return k


# ---------------------------------------------------------------------------
# Mathematische Hilfen
# ---------------------------------------------------------------------------

static func _gauss(x: float, center: float, width: float) -> float:
	var d := (x - center) / width
	return exp(-0.5 * d * d)


static func _noise(i: int, channel: int) -> float:
	var n := float(i + 1) * 12.9898 + float(channel + 1) * 78.233
	return fposmod(sin(n) * 43758.5453123, 1.0)


static func _shade(c: Color, amount: float) -> Color:
	return Color(
		clampf(c.r * amount, 0.0, 1.0),
		clampf(c.g * amount, 0.0, 1.0),
		clampf(c.b * amount, 0.0, 1.0),
		1.0
	)


## Stuetzstellen als Vector4(z, Radius X, Radius Y, Mitte Y).
## Formtreue kubische Hermite-Interpolation mit begrenzten Tangenten.
static func _slope(a: float, b: float, c: float, ha: float, hb: float) -> float:
	var da := (b - a) / ha
	var db := (c - b) / hb
	if da * db <= 0.0:
		return 0.0
	var wa := 2.0 * hb + ha
	var wb := hb + 2.0 * ha
	return (wa + wb) / (wa / da + wb / db)


static func _profile(profile: Array[Vector4], z: float) -> Vector3:
	var last := profile.size() - 1
	if z <= profile[0].x:
		return Vector3(profile[0].y, profile[0].z, profile[0].w)
	if z >= profile[last].x:
		return Vector3(profile[last].y, profile[last].z, profile[last].w)

	var j := 0
	while j < last - 1 and z > profile[j + 1].x:
		j += 1

	var a: Vector4 = profile[maxi(0, j - 1)]
	var b: Vector4 = profile[j]
	var c: Vector4 = profile[j + 1]
	var d: Vector4 = profile[mini(last, j + 2)]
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


## Die Profile beschreiben den vollen Querschnitt zwischen den Kuppen.
## Ausserhalb dieses Bereichs fallen die Radien elliptisch auf null.
static func _section(
	profile: Array[Vector4], z: float, lo: float, hi: float
) -> Vector3:
	var first: Vector4 = profile[0]
	var last: Vector4 = profile[profile.size() - 1]
	if z < first.x:
		var u := clampf((first.x - z) / (first.x - lo), 0.0, 1.0)
		var f := sqrt(maxf(0.0, 1.0 - u * u))
		return Vector3(first.y * f, first.z * f, first.w)
	if z > last.x:
		var u := clampf((z - last.x) / (hi - last.x), 0.0, 1.0)
		var f := sqrt(maxf(0.0, 1.0 - u * u))
		return Vector3(last.y * f, last.z * f, last.w)
	return _profile(profile, z)


# ---------------------------------------------------------------------------
# Anatomie
# ---------------------------------------------------------------------------

## x und y sind hier die Richtung im Querschnitt.
## An den Polen verschwinden alle radialen Formzusaetze mit dem Radius.
static func _surface(
	kind: int,
	profile: Array[Vector4],
	lo: float,
	hi: float,
	z: float,
	angle: float,
	side: float
) -> Vector3:
	var sec := _section(profile, z, lo, hi)
	var x := cos(angle)
	var y := sin(angle)
	var ax := absf(x)
	var rx := sec.x
	var ry := sec.y
	var cx := 0.0
	var cy := sec.z
	var dx := 0.0
	var dy := 0.0

	match kind:
		CHEST:
			# Schulterblatt zieht vom Oberarm schraeg zum Widerrist.
			var blade := _gauss(z, -0.061 + 0.052 * y, 0.072)
			blade *= _gauss(y, 0.49, 0.27)
			var shoulder := _gauss(z, -0.100, 0.065)
			shoulder *= _gauss(y, -0.185, 0.325)
			var ribs := _gauss(z, 0.010, 0.102)
			var sternum := _gauss(x, 0.0, 0.235)
			sternum *= _gauss(y, -1.0, 0.25) * _gauss(z, -0.052, 0.12)
			var pec := _gauss(ax, 0.46, 0.23) * _gauss(y, -0.82, 0.25)
			pec *= _gauss(z, -0.110, 0.080)
			dx = 0.335 * shoulder + 0.100 * blade + 0.022 * ribs
			dy = 0.080 * blade + 0.060 * sternum + 0.048 * pec
			dy += 0.025 * _gauss(y, 1.0, 0.15) * _gauss(z, -0.08, 0.10)

		WAIST:
			var flank := _gauss(z, 0.008, 0.070)
			dx = -0.038 * flank * _gauss(y, -0.16, 0.46)
			dy = -0.026 * flank * _gauss(y, -0.80, 0.34)
			dy += 0.028 * _gauss(x, 0.0, 0.22) * maxf(y, 0.0)

		PELVIS:
			var hip := _gauss(z, 0.050, 0.069) * _gauss(y, -0.22, 0.39)
			var rump := _gauss(z, 0.070, 0.084) * _gauss(y, 0.48, 0.34)
			var haunch := _gauss(z, 0.075, 0.066) * _gauss(y, -0.46, 0.34)
			dx = 0.385 * hip + 0.092 * rump
			dy = 0.095 * rump + 0.115 * haunch
			dy -= 0.035 * _gauss(x, 0.0, 0.18) * maxf(y, 0.0)

		NECK:
			var nape := _gauss(z, 0.045, 0.070) * maxf(y, 0.0)
			var throat := _gauss(z, 0.016, 0.060) * maxf(-y, 0.0)
			dx = 0.026 * nape
			dy = 0.040 * nape + 0.047 * throat

		ARM:
			var triceps := _gauss(z, 0.133, 0.078) * _gauss(y, 0.82, 0.40)
			var biceps := _gauss(z, 0.154, 0.070) * _gauss(y, -0.83, 0.41)
			var deltoid := _gauss(z, 0.062, 0.052)
			dx = 0.062 * deltoid * _gauss(x * side, 0.82, 0.38)
			dx += 0.045 * triceps
			dy = 0.155 * triceps + 0.091 * biceps
			dy += 0.080 * _gauss(z, 0.327, 0.025) * maxf(y, 0.0)
			cx = side * 0.0040 * _gauss(z, 0.120, 0.077)

		FOREARM:
			var elbow := _gauss(z, 0.012, 0.027) * _gauss(y, 0.94, 0.31)
			var flexor := _gauss(z, 0.100, 0.062) * _gauss(y, -0.65, 0.47)
			var extensor := _gauss(z, 0.128, 0.074)
			extensor *= _gauss(x * side, 0.78, 0.35)
			dx = 0.082 * extensor + 0.030 * flexor
			dy = 0.180 * elbow + 0.115 * flexor
			dy += 0.046 * _gauss(z, 0.264, 0.060) * _gauss(y, 0.82, 0.22)
			cx = side * 0.0025 * _gauss(z, 0.110, 0.070)

		THIGH:
			var quad := _gauss(z, 0.155, 0.091) * _gauss(y, 0.80, 0.42)
			var ham := _gauss(z, 0.132, 0.084) * _gauss(y, -0.78, 0.40)
			var outer := _gauss(z, 0.104, 0.076) * _gauss(x * side, 0.85, 0.39)
			var knee := _gauss(z, 0.363, 0.029) * _gauss(y, 0.96, 0.29)
			dx = 0.105 * outer + 0.042 * ham
			dy = 0.145 * quad + 0.132 * ham + 0.092 * knee
			cx = side * 0.0055 * _gauss(z, 0.120, 0.085)

		SHIN:
			var calf := _gauss(z, 0.119, 0.068) * _gauss(y, -0.89, 0.42)
			var tendon := _gauss(z, 0.286, 0.060) * _gauss(y, -0.97, 0.20)
			var tibia := _gauss(z, 0.185, 0.102) * _gauss(y, 0.96, 0.22)
			var ankle := _gauss(z, 0.361, 0.021) * _gauss(ax, 0.95, 0.19)
			dx = 0.085 * calf + 0.065 * ankle
			dy = 0.235 * calf + 0.115 * tendon + 0.062 * tibia
			dy += 0.082 * _gauss(z, 0.010, 0.028) * maxf(y, 0.0)
			cx = side * 0.0028 * _gauss(z, 0.105, 0.065)

		PAW:
			var arch := _gauss(z, -0.006, 0.020) * maxf(y, 0.0)
			dy = 0.105 * arch
			dx = 0.040 * _gauss(z, -0.029, 0.016) * maxf(x * side, 0.0)

	return Vector3(cx + rx * x * (1.0 + dx), cy + ry * y * (1.0 + dy), z)


# ---------------------------------------------------------------------------
# Fellzeichnung
# ---------------------------------------------------------------------------

static func _fur_color(kind: int, p: Vector3, angle: float, side: float) -> Color:
	var x := cos(angle)
	var y := sin(angle)
	var z := p.z
	var c := FUR

	# Langsame Variation entlang der Haare, feinere quer dazu.
	var phase := 17.0 * angle + 1.8 * sin(9.0 * z + 2.0 * angle)
	var strands := 0.043 * sin(phase + 7.0 * z)
	strands += 0.024 * sin(31.0 * angle - 12.0 * z + 0.7)
	strands += 0.013 * sin(11.0 * angle + 28.0 * z)
	var fringe := 0.035 * sin(13.0 * angle + 43.0 * z)
	fringe += 0.020 * sin(23.0 * angle - 61.0 * z)

	if kind <= NECK:
		var dorsal := smoothstep(0.16, 0.98, y + fringe)
		c = FUR.lerp(BACK_FUR, dorsal * 0.68)
		var stripe := _gauss(x, 0.0, 0.19) * smoothstep(0.61, 1.0, y)
		c = c.lerp(BACK_FUR, stripe * 0.42)

		var ventral := smoothstep(0.26, 0.97, -y + fringe)
		c = c.lerp(BELLY, ventral * 0.74)

		if kind == NECK:
			var bib := smoothstep(0.22, 0.63, -y + fringe)
			c = c.lerp(CREAM, bib)

		if kind == CHEST:
			# Breiter Kehlansatz, seitlich ausgezogene Spitzen,
			# darunter ein schmaler werdender Brustfleck.
			var width := lerpf(0.82, 0.31, smoothstep(-0.20, 0.075, z))
			width += 0.12 * _gauss(z, -0.115, 0.039)
			var edge := width - absf(x) + fringe
			var bib := smoothstep(-0.10, 0.095, edge)
			bib *= smoothstep(0.16, 0.55, -y + fringe)
			var end_z := 0.080 - 0.100 * absf(x)
			end_z += 0.014 * sin(17.0 * angle + 0.4)
			bib *= 1.0 - smoothstep(end_z - 0.065, end_z + 0.012, z)
			c = c.lerp(CREAM, bib)

		if kind == PELVIS:
			var root := smoothstep(0.120, 0.184, z)
			c = c.lerp(FUR, root * 0.75)

	elif kind == PAW:
		c = DARK.lerp(Color("523725"), 0.31 * smoothstep(-0.1, 1.0, y))
		c = c.lerp(Color("30211b"), 0.34 * smoothstep(0.35, 1.0, -y))

	else:
		var upper := kind == ARM or kind == THIGH
		var length := 0.34 if kind == ARM or kind == FOREARM else 0.38
		var t := clampf(z / length, 0.0, 1.0)
		var shade := 0.0

		if upper:
			shade = 0.70 * smoothstep(0.045, 0.93, t + fringe)
		else:
			shade = 0.70 + 0.30 * smoothstep(0.03, 0.84, t + fringe)

		c = FUR.lerp(DARK, shade)
		var inner := smoothstep(0.12, 0.91, -x * side)
		var warm := 0.13 * inner * (1.0 - shade)
		c = c.lerp(BELLY, warm)
		c = c.lerp(BACK_FUR, 0.10 * maxf(y, 0.0) * (1.0 - shade))

	return _shade(c, 1.0 + strands)


# ---------------------------------------------------------------------------
# Gemeinsames geschlossenes Ringnetz
# ---------------------------------------------------------------------------

## a = aktueller Ring, b = naechster Ring in +Z.
## Bei Winkel 0 liegt die Umfangsrichtung in +Y.
## raw(a,b,a_next) liefert (+Y) x (+Z) = +X, also nach aussen.
static func _join(
	indices: PackedInt32Array, a: int, b: int, sides: int
) -> void:
	for i in sides:
		var j := (i + 1) % sides
		indices.append_array(PackedInt32Array([
			a + i, b + i, a + j,
			a + j, b + i, b + j
		]))


static func _cap(
	indices: PackedInt32Array,
	ring: int,
	pole: int,
	sides: int,
	front: bool
) -> void:
	for i in sides:
		var j := (i + 1) % sides
		if front:
			indices.append_array(PackedInt32Array([pole, ring + i, ring + j]))
		else:
			indices.append_array(PackedInt32Array([pole, ring + j, ring + i]))


## Mischt gleichmaessige Abstaende mit einer Polverdichtung.
static func _ring_z(lo: float, hi: float, t: float) -> float:
	var u := lerpf(t, 0.5 - 0.5 * cos(PI * t), 0.72)
	return lerpf(lo, hi, u)


static func _body(
	k: MeshKit,
	kind: int,
	profile: Array[Vector4],
	lo: float,
	hi: float,
	side: float,
	rings: int,
	sides: int,
	tufts: int
) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	var start := _surface(kind, profile, lo, hi, lo, 0.0, side)
	points.push_back(start)
	colors.push_back(_fur_color(kind, start, 0.0, side))

	for j in rings:
		var t := float(j + 1) / float(rings + 1)
		var z := _ring_z(lo, hi, t)
		var base := points.size()
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var p := _surface(kind, profile, lo, hi, z, a, side)
			points.push_back(p)
			colors.push_back(_fur_color(kind, p, a, side))
		if j == 0:
			_cap(indices, base, 0, sides, true)
		else:
			_join(indices, base - sides, base, sides)

	var pole := points.size()
	var end := _surface(kind, profile, lo, hi, hi, 0.0, side)
	points.push_back(end)
	colors.push_back(_fur_color(kind, end, 0.0, side))
	_cap(indices, pole - sides, pole, sides, false)

	k.mat(FUR, 0.0, 0.95, 0.011)
	k.raw(points, indices, 80.0, colors)

	_fur(k, kind, profile, lo, hi, side, tufts)


# ---------------------------------------------------------------------------
# Flache Fellzipfel
# ---------------------------------------------------------------------------

## Drei Vorderseiten und drei Rueckseiten. Die Wurzel sitzt im Fell.
## Der Mittelknick ergibt eine leicht gebogene, schmale Haarspitze.
static func _tuft(
	k: MeshKit,
	root: Vector3,
	forward: Vector3,
	normal: Vector3,
	length: float,
	width: float,
	lift: float,
	bend: float,
	color: Color
) -> void:
	var n := normal.normalized()
	var d := (forward - n * forward.dot(n)).normalized()
	if d.length_squared() < 0.5:
		return
	var w := d.cross(n).normalized()
	var p := root - n * 0.00055
	var mid := root + d * length * 0.49 + n * lift * 0.56
	var tip := root + d * length + n * lift + w * bend

	var points := PackedVector3Array([
		p - w * width,
		p + w * width,
		mid - w * width * 0.62,
		mid + w * width * 0.62,
		tip
	])
	var colors := PackedColorArray([
		color, color, _shade(color, 1.018),
		_shade(color, 1.018), _shade(color, 1.055)
	])
	var indices := PackedInt32Array([
		0, 1, 2, 1, 3, 2, 2, 3, 4,
		0, 2, 1, 1, 2, 3, 2, 4, 3
	])
	k.mat(color, 0.0, 0.95, 0.011)
	k.raw(points, indices, 80.0, colors)


static func _fur(
	k: MeshKit,
	kind: int,
	profile: Array[Vector4],
	lo: float,
	hi: float,
	side: float,
	count: int
) -> void:
	var z0: float = profile[0].x
	var z1: float = profile[profile.size() - 1].x
	var seed := 113 * (kind + 1)
	var span := hi - lo

	for i in count:
		var q := i + seed
		var u := _noise(q, 0)
		var v := _noise(q, 1)
		var group := _noise(q, 2)
		var a := TAU * u
		var z := lerpf(z0, z1, v)

		# Auf beiden Seiten der beweglichen Uebergaenge dichter.
		if group < 0.22:
			z = lerpf(lo + 0.40 * (z0 - lo), z0 + 0.045 * span, v)
		elif group < 0.49:
			z = lerpf(z1 - 0.085 * span, z1 + 0.49 * (hi - z1), v)
		elif kind == CHEST and group < 0.81:
			a = -PI * 0.5 + (u - 0.5) * 2.28
			z = lerpf(-0.205, 0.045, v)
		elif kind == PELVIS and group < 0.83:
			a = TAU * u
			z = lerpf(0.123, 0.178, v)
		elif kind == NECK and group < 0.79:
			a = -PI * 0.5 + (u - 0.5) * 2.30
		elif kind == ARM and group < 0.79:
			a = PI * 0.5 + (u - 0.5) * 1.80
			z = lerpf(0.210, 0.341, v)
		elif kind == FOREARM and group < 0.77:
			a = PI * 0.5 + (u - 0.5) * 1.72
			z = lerpf(-0.015, 0.087, v)
		elif kind == THIGH and group < 0.82:
			a = -PI * 0.5 + (u - 0.5) * 1.77
			z = lerpf(0.055, 0.320, v)
		elif kind == SHIN and group < 0.78:
			a = -PI * 0.5 + (u - 0.5) * 1.58
			z = lerpf(0.050, 0.285, v)

		# Unter dem Gurtband bleibt das Fell angelegt.
		if kind == CHEST and absf(z - 0.10) < 0.022:
			continue
		if kind == FOREARM and side > 0.0:
			if absf(z - 0.137) < 0.014 or absf(z - 0.237) < 0.014:
				continue

		z = clampf(z, lo + 0.015 * span, hi - 0.025 * span)
		var p := _surface(kind, profile, lo, hi, z, a, side)
		var pa := _surface(kind, profile, lo, hi, z, a - 0.024, side)
		var pb := _surface(kind, profile, lo, hi, z, a + 0.024, side)
		var pc := _surface(kind, profile, lo, hi, z - 0.001, a, side)
		var pd := _surface(kind, profile, lo, hi, z + 0.001, a, side)
		var across := (pb - pa).normalized()
		var along := (pd - pc).normalized()
		var n := across.cross(along).normalized()
		if n.length_squared() < 0.5:
			continue

		# Leichte Streuung in der Tangentialebene.
		var dir := (along + across * ((_noise(q, 3) - 0.5) * 0.28)).normalized()
		var length := lerpf(0.008, 0.0215, _noise(q, 4))
		if kind >= ARM:
			length *= 0.83
		if kind == NECK:
			length *= 0.90
		var width := length * lerpf(0.105, 0.190, _noise(q, 5))
		var lift := length * lerpf(0.095, 0.235, _noise(q, 6))
		var bend := length * (_noise(q, 7) - 0.5) * 0.18
		var col := _fur_color(kind, p, a, side)
		_tuft(k, p, dir, n, length, width, lift, bend, col)


# ---------------------------------------------------------------------------
# Rumpf
# ---------------------------------------------------------------------------

static func _chest_profile() -> Array[Vector4]:
	var p: Array[Vector4] = [
		Vector4(-0.199, 0.094, 0.095, 0.025),
		Vector4(-0.158, 0.137, 0.132, 0.010),
		Vector4(-0.105, 0.159, 0.148, 0.002),
		Vector4(-0.045, 0.165, 0.154, 0.000),
		Vector4(0.015, 0.163, 0.153, -0.002),
		Vector4(0.073, 0.155, 0.145, -0.002),
		Vector4(0.112, 0.145, 0.136, -0.001),
		Vector4(0.150, 0.132, 0.124, 0.000),
		Vector4(0.173, 0.130, 0.122, 0.000)
	]
	return p


static func _chest(k: MeshKit) -> void:
	var p := _chest_profile()
	_body(k, CHEST, p, -0.260, 0.260, 1.0, 28, 32, 360)
	_harness(k, p)
	for s: float in [-1.0, 1.0]:
		_tank(k, s)


static func _waist(k: MeshKit) -> void:
	var p: Array[Vector4] = [
		Vector4(-0.075, 0.130, 0.122, 0.000),
		Vector4(-0.037, 0.130, 0.122, 0.000),
		Vector4(0.009, 0.128, 0.120, 0.001),
		Vector4(0.049, 0.131, 0.123, 0.000),
		Vector4(0.078, 0.130, 0.122, 0.000)
	]
	_body(k, WAIST, p, -0.160, 0.160, 1.0, 28, 32, 184)


static func _pelvis(k: MeshKit) -> void:
	var p: Array[Vector4] = [
		Vector4(-0.126, 0.130, 0.122, 0.000),
		Vector4(-0.087, 0.132, 0.124, 0.000),
		Vector4(-0.035, 0.138, 0.132, 0.002),
		Vector4(0.018, 0.143, 0.135, 0.003),
		Vector4(0.060, 0.140, 0.131, 0.005),
		Vector4(0.099, 0.125, 0.118, 0.012),
		Vector4(0.129, 0.094, 0.092, 0.022),
		Vector4(0.151, 0.062, 0.063, 0.036),
		Vector4(0.170, 0.045, 0.045, 0.045)
	]
	_body(k, PELVIS, p, -0.200, 0.200, 1.0, 28, 32, 370)

	# Der geschlossene Kern steckt im Schwanz. Die Deckhaare laufen
	# frei nach hinten ueber den Anfang des beweglichen Schwanznetzes.
	for i in 84:
		var a := TAU * (float(i) + _noise(i, 22) * 0.55) / 84.0
		var z := lerpf(0.153, 0.174, _noise(i, 23))
		var root := _surface(PELVIS, p, -0.200, 0.200, z, a, 1.0)
		var n := Vector3(cos(a), sin(a), 0.0)
		var d := Vector3.BACK + n * 0.045
		var length := lerpf(0.016, 0.022, _noise(i, 24))
		var col := _fur_color(PELVIS, root, a, 1.0)
		_tuft(k, root, d, n, length, 0.0029, 0.0025, 0.0008 * sin(a * 5.0), col)


static func _neck(k: MeshKit) -> void:
	var p: Array[Vector4] = [
		Vector4(-0.051, 0.077, 0.076, 0.001),
		Vector4(-0.022, 0.079, 0.078, 0.000),
		Vector4(0.016, 0.080, 0.079, 0.000),
		Vector4(0.051, 0.080, 0.079, -0.001)
	]
	_body(k, NECK, p, -0.115, 0.115, 1.0, 28, 32, 184)


# ---------------------------------------------------------------------------
# Glieder
# ---------------------------------------------------------------------------

static func _arm(k: MeshKit, side: float) -> void:
	var p: Array[Vector4] = [
		Vector4(0.000, 0.062, 0.062, 0.000),
		Vector4(0.046, 0.063, 0.063, 0.001),
		Vector4(0.108, 0.059, 0.060, 0.003),
		Vector4(0.165, 0.055, 0.057, 0.002),
		Vector4(0.222, 0.049, 0.050, 0.001),
		Vector4(0.279, 0.043, 0.044, 0.000),
		Vector4(0.316, 0.044, 0.044, 0.000),
		Vector4(0.340, 0.045, 0.045, 0.000)
	]
	k.push(Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
	_body(k, ARM, p, -0.059, 0.385, side, 20, 20, 228)
	k.pop()


static func _forearm_profile() -> Array[Vector4]:
	var p: Array[Vector4] = [
		Vector4(0.000, 0.045, 0.045, 0.000),
		Vector4(0.034, 0.046, 0.046, 0.001),
		Vector4(0.086, 0.047, 0.047, -0.001),
		Vector4(0.133, 0.044, 0.045, -0.002),
		Vector4(0.185, 0.039, 0.040, -0.001),
		Vector4(0.241, 0.035, 0.035, 0.000),
		Vector4(0.300, 0.030, 0.031, 0.000),
		Vector4(0.340, 0.031, 0.031, 0.000)
	]
	return p


static func _forearm(k: MeshKit, side: float, tool: bool) -> void:
	var p := _forearm_profile()
	k.push(Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
	_body(k, FOREARM, p, -0.046, 0.371, side, 20, 20, 133 if tool else 222)
	if tool:
		for z: float in [0.137, 0.237]:
			_belt(k, FOREARM, p, -0.046, 0.371, side, z, 0.014, 24, 0.0022)
	k.pop()
	if tool:
		_cutter(k)


static func _thigh(k: MeshKit, side: float) -> void:
	var p: Array[Vector4] = [
		Vector4(0.000, 0.080, 0.080, 0.000),
		Vector4(0.048, 0.081, 0.082, -0.001),
		Vector4(0.108, 0.078, 0.080, -0.002),
		Vector4(0.169, 0.072, 0.075, 0.000),
		Vector4(0.222, 0.065, 0.068, 0.002),
		Vector4(0.282, 0.056, 0.059, 0.002),
		Vector4(0.332, 0.051, 0.052, 0.001),
		Vector4(0.380, 0.052, 0.052, 0.000)
	]
	k.push(Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
	_body(k, THIGH, p, -0.077, 0.432, side, 20, 20, 255)
	k.pop()


static func _shin(k: MeshKit, side: float) -> void:
	var p: Array[Vector4] = [
		Vector4(0.000, 0.052, 0.052, 0.000),
		Vector4(0.041, 0.053, 0.053, -0.001),
		Vector4(0.094, 0.051, 0.053, -0.003),
		Vector4(0.151, 0.047, 0.050, -0.004),
		Vector4(0.213, 0.040, 0.043, -0.002),
		Vector4(0.275, 0.034, 0.036, -0.001),
		Vector4(0.327, 0.030, 0.031, 0.000),
		Vector4(0.358, 0.032, 0.032, 0.000),
		Vector4(0.380, 0.032, 0.032, 0.000)
	]
	k.push(Vector3.ZERO, Vector3(90.0, 0.0, 0.0))
	_body(k, SHIN, p, -0.052, 0.412, side, 20, 20, 238)
	k.pop()


# ---------------------------------------------------------------------------
# Geschirr
# ---------------------------------------------------------------------------

static func _surface_normal(
	kind: int,
	profile: Array[Vector4],
	lo: float,
	hi: float,
	z: float,
	a: float,
	side: float
) -> Vector3:
	var da := (
		_surface(kind, profile, lo, hi, z, a + 0.007, side)
		- _surface(kind, profile, lo, hi, z, a - 0.007, side)
	)
	var dz := (
		_surface(kind, profile, lo, hi, z + 0.0006, a, side)
		- _surface(kind, profile, lo, hi, z - 0.0006, a, side)
	)
	return da.cross(dz).normalized()


## Gurtquerschnitt mit zwei abgerundeten Webkanten und gewoelbter Mitte.
## Die drei oberen Punkte folgen einzeln der darunterliegenden Haut.
static func _web_strip(
	k: MeshKit,
	left: PackedVector3Array,
	middle: PackedVector3Array,
	right: PackedVector3Array,
	normals: PackedVector3Array,
	closed: bool,
	height: float
) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var count := middle.size()
	var edge_color := Color("3b4044")

	for i in count:
		var n := normals[i]
		var l := left[i]
		var r := right[i]
		var m := middle[i]
		var inward := (r - l).normalized() * 0.0007
		points.append_array(PackedVector3Array([
			l + n * (height - 0.0015),
			l + inward + n * height,
			m + n * (height + 0.00045),
			r - inward + n * height,
			r + n * (height - 0.0015),
			r - n * 0.00035,
			l - n * 0.00035
		]))
		colors.append_array(PackedColorArray([
			WEB, edge_color, WEB, edge_color, WEB, WEB, WEB
		]))

	var steps := count if closed else count - 1
	for i in steps:
		var j := (i + 1) % count
		var a := i * 7
		var b := j * 7
		# Orientacion selon la normale de la face externe.
		var along := middle[j] - middle[i]
		var across := right[i] - left[i]
		var flip := across.cross(along).dot(normals[i]) < 0.0
		for h in 7:
			var q := (h + 1) % 7
			if flip:
				indices.append_array(PackedInt32Array([
					a + h, a + q, b + h,
					a + q, b + q, b + h
				]))
			else:
				indices.append_array(PackedInt32Array([
					a + h, b + h, a + q,
					a + q, b + h, b + q
				]))

	if not closed:
		for e in 2:
			var base := 0 if e == 0 else (count - 1) * 7
			var center := Vector3.ZERO
			for i in 7:
				center += points[base + i]
			center /= 7.0
			var ci := points.size()
			points.push_back(center)
			colors.push_back(WEB)
			var out_dir := middle[0] - middle[1] if e == 0 else middle[count - 1] - middle[count - 2]
			for i in 7:
				var j := (i + 1) % 7
				var n := (points[base + j] - center).cross(points[base + i] - center)
				if n.dot(out_dir) > 0.0:
					indices.append_array(PackedInt32Array([ci, base + i, base + j]))
				else:
					indices.append_array(PackedInt32Array([ci, base + j, base + i]))

	k.mat(WEB, 0.0, 0.88)
	k.raw(points, indices, 48.0, colors)


static func _belt(
	k: MeshKit,
	kind: int,
	profile: Array[Vector4],
	lo: float,
	hi: float,
	side: float,
	z: float,
	width: float,
	steps: int,
	height: float
) -> void:
	var left := PackedVector3Array()
	var middle := PackedVector3Array()
	var right := PackedVector3Array()
	var normals := PackedVector3Array()

	for i in steps:
		var a := TAU * float(i) / float(steps)
		var q := z
		if kind == CHEST:
			q += 0.006 * cos(a * 2.0) - 0.004 * sin(a)
		left.push_back(_surface(kind, profile, lo, hi, q - width * 0.5, a, side))
		middle.push_back(_surface(kind, profile, lo, hi, q, a, side))
		right.push_back(_surface(kind, profile, lo, hi, q + width * 0.5, a, side))
		normals.push_back(_surface_normal(kind, profile, lo, hi, q, a, side))

	_web_strip(k, left, middle, right, normals, true, height)


## Verlauf in den zwei Oberflaechenkoordinaten (Winkel, z).
## Die beiden Gurte laufen vom Ruecken ueber die Schulter nach unten.
static func _shoulder_path(t: float, side: float) -> Vector2:
	var a := 1.015 - 2.475 * smoothstep(0.08, 0.93, t)
	var z := 0.099 - 0.273 * sin(PI * t)
	if side < 0.0:
		a = PI - a
	return Vector2(a, z)


static func _shoulder_web(k: MeshKit, profile: Array[Vector4], side: float) -> void:
	var left := PackedVector3Array()
	var middle := PackedVector3Array()
	var right := PackedVector3Array()
	var normals := PackedVector3Array()
	var steps := 36

	for i in steps + 1:
		var t := float(i) / float(steps)
		var path := _shoulder_path(t, side)
		var prev := _shoulder_path(maxf(0.0, t - 0.002), side)
		var next := _shoulder_path(minf(1.0, t + 0.002), side)
		var a := path.x
		var z := path.y
		var da := (
			_surface(CHEST, profile, -0.260, 0.260, z, a + 0.005, 1.0)
			- _surface(CHEST, profile, -0.260, 0.260, z, a - 0.005, 1.0)
		) * 100.0
		var dz := (
			_surface(CHEST, profile, -0.260, 0.260, z + 0.0005, a, 1.0)
			- _surface(CHEST, profile, -0.260, 0.260, z - 0.0005, a, 1.0)
		) * 1000.0
		var n := da.cross(dz).normalized()
		var tangent := (da * (next.x - prev.x) + dz * (next.y - prev.y)).normalized()
		var across := tangent.cross(n).normalized()
		var aa := da.dot(da)
		var az := da.dot(dz)
		var zz := dz.dot(dz)
		var det := maxf(aa * zz - az * az, 0.0000001)
		var wa := (across.dot(da) * zz - across.dot(dz) * az) / det
		var wz := (across.dot(dz) * aa - across.dot(da) * az) / det
		var half_width := 0.0115
		wa *= half_width
		wz *= half_width

		var over := 0.0022 * smoothstep(0.073, 0.097, z)
		left.push_back(_surface(CHEST, profile, -0.260, 0.260, z - wz, a - wa, 1.0) + n * over)
		middle.push_back(_surface(CHEST, profile, -0.260, 0.260, z, a, 1.0) + n * over)
		right.push_back(_surface(CHEST, profile, -0.260, 0.260, z + wz, a + wa, 1.0) + n * over)
		normals.push_back(n)

	_web_strip(k, left, middle, right, normals, false, 0.003)


static func _harness(k: MeshKit, profile: Array[Vector4]) -> void:
	_belt(k, CHEST, profile, -0.260, 0.260, 1.0, 0.100, 0.028, 48, 0.003)

	for s: float in [-1.0, 1.0]:
		_shoulder_web(k, profile, s)

	# Schnalle auf der Bauchseite. Die lokale +Z-Flaeche zeigt nach -Y.
	var a := -PI * 0.5
	var z := 0.098
	var p := _surface(CHEST, profile, -0.260, 0.260, z, a, 1.0)
	var n := _surface_normal(CHEST, profile, -0.260, 0.260, z, a, 1.0)
	var bx := Vector3.RIGHT
	var by := n.cross(bx).normalized()
	var basis := Basis(bx, by, n)
	k.push_x(Transform3D(basis, p + n * 0.0062))
	k.mat(STEEL, 0.76, 0.43)
	k.frame(
		MeshKit.round_rect(0.055, 0.037, 0.006, 2),
		MeshKit.round_rect(0.045, 0.027, 0.003, 2),
		0.004
	)
	k.box(Vector3(0.005, 0.029, 0.0045), 0.0010)
	k.mat(GUNMETAL, 0.66, 0.48)
	k.box(Vector3(0.023, 0.005, 0.003), 0.0008, Vector3(0.010, 0.0, 0.0022))
	k.pop()


static func _tank(k: MeshKit, side: float) -> void:
	var x := side * 0.092

	# Zwei kurze Saettel verbinden jede Flasche mit dem Gurt.
	for z: float in [-0.064, 0.081]:
		k.mat(WEB, 0.0, 0.83)
		k.push(Vector3(x, 0.137, z), Vector3(0.0, 0.0, -side * 18.0))
		k.box(Vector3(0.046, 0.026, 0.024), 0.005)
		k.pop()

	k.push(Vector3(x, 0.178, 0.0), Vector3(90.0, 0.0, 0.0))
	k.mat(TANK, 0.39, 0.53)
	k.lathe(PackedVector2Array([
		Vector2(0.000, -0.136),
		Vector2(0.013, -0.133),
		Vector2(0.024, -0.126),
		Vector2(0.032, -0.116),
		Vector2(0.036, -0.100),
		Vector2(0.036, 0.094),
		Vector2(0.034, 0.107),
		Vector2(0.028, 0.117),
		Vector2(0.018, 0.123),
		Vector2(0.000, 0.124)
	]), 20, 65.0)

	for z: float in [-0.064, 0.081]:
		k.mat(WEB, 0.0, 0.83)
		k.push(Vector3(0.0, z, 0.0))
		k.lathe(PackedVector2Array([
			Vector2(0.0355, -0.0080),
			Vector2(0.0371, -0.0075),
			Vector2(0.0378, -0.0060),
			Vector2(0.0378, 0.0060),
			Vector2(0.0371, 0.0075),
			Vector2(0.0355, 0.0080)
		]), 20, 42.0)
		k.pop()

	# Duesenhals und hohle, nach +Z offene Glocke.
	k.mat(STEEL, 0.74, 0.42)
	k.push(Vector3(0.0, 0.124, 0.0))
	k.cyl(0.017, 0.018, 16, 0.0015)
	k.pop()

	k.mat(GUNMETAL, 0.78, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0.0130, 0.128),
		Vector2(0.0140, 0.138),
		Vector2(0.0190, 0.151),
		Vector2(0.0270, 0.167),
		Vector2(0.0275, 0.170),
		Vector2(0.0240, 0.170),
		Vector2(0.0235, 0.167),
		Vector2(0.0155, 0.151),
		Vector2(0.0100, 0.137),
		Vector2(0.0000, 0.137)
	]), 20, 44.0)
	k.pop()


# ---------------------------------------------------------------------------
# Plasmaschneider
# ---------------------------------------------------------------------------

static func _cutter(k: MeshKit) -> void:
	for y: float in [-0.137, -0.237]:
		# Unterschiedliche Unterlagen gleichen den schmaleren Unterarm aus.
		var depth := 0.011 if y > -0.2 else 0.019
		k.mat(WEB, 0.0, 0.86)
		k.box(
			Vector3(0.034, 0.017, depth),
			0.0025,
			Vector3(0.0, y, 0.050 - depth * 0.5)
		)
		k.mat(STEEL, 0.72, 0.45)
		k.box(Vector3(0.042, 0.007, 0.005), 0.001, Vector3(0.0, y, 0.050))

	k.mat(CUTTER, 0.16, 0.53)
	k.box(Vector3(0.046, 0.160, 0.030), 0.0055, Vector3(0.0, -0.187, 0.064))

	k.mat(GUNMETAL, 0.59, 0.51)
	k.box(Vector3(0.038, 0.013, 0.025), 0.003, Vector3(0.0, -0.266, 0.064))
	k.box(Vector3(0.030, 0.007, 0.022), 0.002, Vector3(0.0, -0.108, 0.064))

	# Schmale, versenkt wirkende Griffmulden auf der Aussenseite.
	k.mat(Color("563a2c"), 0.18, 0.68)
	for i in 4:
		k.box(
			Vector3(0.020, 0.0027, 0.0014),
			0.0005,
			Vector3(0.0, -0.145 - float(i) * 0.007, 0.0792)
		)

	k.mat(GUNMETAL, 0.71, 0.45)
	k.push(Vector3(0.0, -0.300, 0.066), Vector3(180.0, 0.0, 0.0))
	k.lathe(PackedVector2Array([
		Vector2(0.0000, -0.035),
		Vector2(0.0130, -0.035),
		Vector2(0.0130, -0.024),
		Vector2(0.0115, -0.020),
		Vector2(0.0100, 0.016),
		Vector2(0.0075, 0.028),
		Vector2(0.0075, 0.031),
		Vector2(0.0040, 0.031),
		Vector2(0.0040, 0.023),
		Vector2(0.0000, 0.023)
	]), 12, 43.0)
	k.pop()

	k.mat(Color("95765b"), 0.72, 0.50)
	k.push(Vector3(0.0, -0.329, 0.066), Vector3(180.0, 0.0, 0.0))
	k.lathe(PackedVector2Array([
		Vector2(0.0058, -0.005),
		Vector2(0.0058, 0.002),
		Vector2(0.0042, 0.007),
		Vector2(0.0023, 0.007),
		Vector2(0.0023, -0.003),
		Vector2(0.0000, -0.003)
	]), 10, 40.0)
	k.pop()


# ---------------------------------------------------------------------------
# Pfoten
# ---------------------------------------------------------------------------

## Die Zehen verzweigen sich direkt aus dem vorderen Handballenring.
## 16 Punkte oben, 16 unten, dazwischen an jeder Verzweigung
## genau eine gemeinsam benutzte Kante. Dadurch bleibt die Fellhaut
## auch zwischen den fuenf Zehen geschlossen.
static func _paw_front(i: int, width: float, z: float) -> Vector3:
	var top := i < 16
	var q := i if top else 31 - i
	var u := float(q) / 15.0
	var x := width * (1.0 - 2.0 * u)
	var arch := sqrt(maxf(0.0, 1.0 - 0.88 * pow(2.0 * u - 1.0, 2.0)))
	var y := 0.0075 + 0.0125 * arch if top else 0.0030 - 0.0090 * arch
	return Vector3(x, y, z + 0.006 * pow(2.0 * u - 1.0, 2.0))


static func _paw_angle(i: int) -> float:
	if i < 16:
		return acos(clampf(1.0 - 2.0 * float(i) / 15.0, -1.0, 1.0))
	return TAU - acos(clampf(1.0 - 2.0 * float(31 - i) / 15.0, -1.0, 1.0))


static func _paw(k: MeshKit, side: float, hind: bool) -> void:
	var width := 0.0360 if hind else 0.0400
	var front := -0.054 if hind else -0.039
	var heel := 0.030 if hind else 0.021
	var profile: Array[Vector4] = [
		Vector4(front, width, 0.014, 0.0060),
		Vector4(front + 0.012, width * 1.025, 0.0175, 0.0090),
		Vector4(-0.012, width * 0.93, 0.0200, 0.0120),
		Vector4(0.002, width * 0.80, 0.0210, 0.0130),
		Vector4(heel * 0.48, width * 0.65, 0.0170, 0.0100)
	]

	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var sides := 32
	var rings := 11

	for j in rings:
		var t := float(j) / float(rings)
		var z := front + (heel - front) * sin(t * PI * 0.5)
		var base := points.size()
		for i in sides:
			var a := _paw_angle(i)
			# Les deux extremites du premier anneau ont une epaisseur.
			# Les anneaux suivants retrouvent une repartition circulaire.
			var regular := TAU * (float(i) + 0.5) / 32.0
			a = lerpf(a, regular, smoothstep(0.0, 0.32, t))
			var p := _surface(PAW, profile, front - 0.012, heel, z, a, side)
			var q := _paw_front(i, width, front)
			q.z += z - front
			p = q.lerp(p, smoothstep(0.0, 0.34, t))
			points.push_back(p)
			colors.push_back(_fur_color(PAW, p, a, side))
		if j > 0:
			_join(indices, base - sides, base, sides)

	var heel_pole := points.size()
	points.push_back(Vector3(0.0, 0.010, heel))
	colors.push_back(DARK)
	_cap(indices, heel_pole - sides, heel_pole, sides, false)

	# Die innerste Zehe ist kuerzer und beweglicher.
	# Hinterpfoten haben einen laengeren Mittelfuss.
	var tips := PackedVector3Array()
	var dirs := PackedVector3Array()
	var lengths := PackedFloat32Array([0.025, 0.035, 0.040, 0.037, 0.030])

	for f in 5:
		var toe_index := f if side < 0.0 else 4 - f
		var fraction := (float(f) - 2.0) / 2.0
		var length: float = lengths[toe_index]
		if hind:
			length += 0.001
		var start_x := -fraction * width * 0.80
		var spread := 0.0048 if hind else 0.0060
		var tip_x := start_x - fraction * spread
		var tip_z := front - length
		var tip := Vector3(tip_x, 0.0030, tip_z)
		var direction := Vector3(tip_x - start_x, 0.0, -length).normalized()
		tips.push_back(tip)
		dirs.push_back(direction)

		var boundary := PackedInt32Array()
		for q in 4:
			boundary.push_back(3 * f + q)
		for q in 4:
			boundary.push_back(31 - (3 * f + 3 - q))

		var prev := boundary
		var center0 := Vector3.ZERO
		for q in 8:
			center0 += points[boundary[q]]
		center0 /= 8.0

		var toe_radius := 0.0081 if hind else 0.0090
		if toe_index == 0:
			toe_radius *= 0.88

		for j in 6:
			var t := float(j + 1) / 7.0
			var u := sin(t * PI * 0.5)
			var center := center0.lerp(tip, u)
			center.y += 0.0068 * sin(PI * u)
			var r := toe_radius * (1.0 + 0.12 * _gauss(u, 0.59, 0.17))
			r *= sqrt(maxf(0.0, 1.0 - pow(u, 5.0)))
			var curr := PackedInt32Array()

			for q in 8:
				var a := TAU * (float(q) + 0.5) / 8.0
				var offset := Vector3(
					cos(a) * r,
					sin(a) * r * 1.14,
					0.0
				)
				var p := center + offset
				var orig := points[boundary[q]] - center0
				p = (center + orig * (1.0 - 0.18 * u)).lerp(
					p, smoothstep(0.0, 0.52, u)
				)
				curr.push_back(points.size())
				points.push_back(p)
				colors.push_back(_fur_color(PAW, p, a, side))

			# Die Zehen laufen zur negativen Z-Seite.
			for q in 8:
				var h := (q + 1) % 8
				indices.append_array(PackedInt32Array([
					curr[q], prev[q], curr[h],
					curr[h], prev[q], prev[h]
				]))
			prev = curr

		var toe_pole := points.size()
		points.push_back(tip)
		colors.push_back(DARK)
		for q in 8:
			indices.append_array(PackedInt32Array([
				toe_pole, prev[q], prev[(q + 1) % 8]
			]))

	k.mat(DARK, 0.0, 0.95, 0.011)
	k.raw(points, indices, 80.0, colors)

	_pads(k, tips, dirs, hind)
	_paw_fur(k, side, hind, front, width, tips)


static func _pads(
	k: MeshKit,
	tips: PackedVector3Array,
	dirs: PackedVector3Array,
	hind: bool
) -> void:
	var center_z := -0.023 if hind else -0.016
	var main_width := 0.021 if hind else 0.024
	var main_length := 0.024 if hind else 0.020

	# Ein flacher Hauptballen mit weichen seitlichen Lappen.
	k.mat(PAD, 0.0, 0.76, 0.011)
	k.push(Vector3(0.0, -0.004, center_z))
	k.ellipsoid(Vector3(main_width, 0.008, main_length), 14, 8)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * main_width * 0.60, -0.0042, center_z - 0.006))
		k.ellipsoid(Vector3(0.011, 0.0072, 0.012), 8, 6)
		k.pop()

	for f in 5:
		var tip := tips[f]
		var d := dirs[f]
		var p := tip - d * 0.0082
		p.y = -0.0055
		var angle := rad_to_deg(atan2(-d.x, -d.z))
		k.mat(PAD, 0.0, 0.70, 0.011)
		k.push(p, Vector3(0.0, angle, 0.0))
		k.ellipsoid(Vector3(0.0065, 0.0065, 0.0090), 8, 6)
		k.pop()

		# Nur die gebogene Hornspitze ragt aus der Zehenkuppe.
		var root := tip - d * 0.0055 + Vector3.UP * 0.0035
		var path := PackedVector3Array([
			root,
			tip - d * 0.0005 + Vector3.UP * 0.0037,
			tip + d * 0.0035 + Vector3.UP * 0.0015,
			tip + d * 0.0060 - Vector3.UP * 0.0016,
			tip + d * 0.0068 - Vector3.UP * 0.0040
		])
		k.mat(CLAW, 0.0, 0.49, 0.011)
		k.tube(path, 0.0025, 6, true, PackedFloat32Array([
			0.0026, 0.0024, 0.00185, 0.00105, 0.00025
		]))


static func _paw_fur(
	k: MeshKit,
	side: float,
	hind: bool,
	front: float,
	width: float,
	tips: PackedVector3Array
) -> void:
	# Kleine Haarfaecher zwischen den Zehen verdecken die Verzweigungen.
	for f in 4:
		var x := width * (1.0 - 2.0 * float(3 * f + 3) / 15.0)
		var target := (tips[f] + tips[f + 1]) * 0.5
		for j in 4:
			var q := 4 * f + j
			var root := Vector3(
				x + (_noise(q, 41) - 0.5) * 0.004,
				0.0160 + _noise(q, 42) * 0.002,
				front + 0.004 + _noise(q, 43) * 0.005
			)
			var d := (target - root).normalized()
			var n := Vector3(0.0, 1.0, -0.20).normalized()
			var c := _shade(DARK, 1.0 + 0.08 * _noise(q, 44))
			_tuft(k, root, d, n, 0.0105, 0.0017, 0.0011, 0.0004, c)

	# Kurzer Fellsaum ueber dem Hand- oder Fussgelenk.
	for i in 24:
		var q := i + 81
		var a := lerpf(0.14, PI - 0.14, _noise(q, 48))
		var rx := 0.028 if hind else 0.030
		var root := Vector3(
			rx * cos(a),
			0.012 + 0.020 * sin(a),
			-0.007 + 0.013 * _noise(q, 49)
		)
		var n := Vector3(cos(a), sin(a), 0.0)
		var d := Vector3(side * 0.06, 0.0, -1.0)
		var c := _fur_color(PAW, root, a, side)
		_tuft(k, root, d, n, 0.010, 0.0016, 0.0015, 0.0005, c)

extends RefCounted

## Schiffsmarder. Alle internen Formmasse in Millimetern.
## Die Gelenkkoordinaten bleiben unveraendert.
const MM := 0.001
const FUR := Color("7a4e31")
const DARK := Color("3d2a20")
const CREAM := Color("e6cfa6")
const RIDGE := Color("593822")
const LEATHER := Color("1d1a1a")
const AMBER := Color("ffb545")
const PUPIL := Color("100e0d")
const RING_SIZE := 56
const EYE_R := 20.5
const LID_R := 22.2
const EYE_ANGLE := 24.0

## z, halbe Breite, Oberkante, Unterkante.
const PROFILE := [
	Vector4(-189, 0, -22, -22),
	Vector4(-188, 6, -15, -29),
	Vector4(-184, 15, -6, -39),
	Vector4(-178, 22, -1, -46),
	Vector4(-168, 29, 4, -52),
	Vector4(-155, 34, 9, -56),
	Vector4(-140, 39, 15, -59),
	Vector4(-128, 46, 23, -62),
	Vector4(-120, 55, 34, -64),
	Vector4(-110, 67, 49, -66),
	Vector4(-100, 75, 60, -68),
	Vector4(-90, 81, 69, -70),
	Vector4(-75, 88, 79, -72),
	Vector4(-55, 93, 88, -73),
	Vector4(-35, 96, 94, -74),
	Vector4(-15, 97, 96, -74),
	Vector4(5, 96, 95, -73),
	Vector4(25, 93, 90, -71),
	Vector4(45, 87, 81, -67),
	Vector4(65, 76, 67, -59),
	Vector4(80, 60, 49, -46),
	Vector4(90, 43, 34, -32),
	Vector4(96, 23, 18, -17),
	Vector4(98, 0, 0, 0)
]

const SECTIONS := [
	97.0, 94.0, 89.0, 82.0, 74.0, 65.0, 55.0, 45.0,
	35.0, 25.0, 15.0, 5.0, -5.0, -15.0, -25.0, -35.0,
	-45.0, -54.0, -62.0, -69.0, -75.0, -80.0, -84.0,
	-88.0, -92.0, -96.0, -99.0, -102.0, -105.0, -108.0,
	-111.0, -114.0, -117.0, -120.0, -123.0, -126.0,
	-129.0, -132.0, -135.0, -138.0, -141.0, -144.0,
	-147.0, -150.0, -153.0, -156.0, -159.0, -162.0,
	-165.0, -168.0, -171.0, -174.0, -176.0, -178.0,
	-180.0, -182.0, -184.0, -186.0, -187.0, -188.0
]


static func ids() -> PackedStringArray:
	return ["kopf", "ohr_l", "ohr_r", "lid"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * MM)
	match id:
		"kopf":
			_kopf(k)
		"ohr_l":
			_ohr(k, -1.0)
		"ohr_r":
			_ohr(k, 1.0)
		"lid":
			_lid(k)
	k.pop()
	return k


static func _kopf(k: MeshKit) -> void:
	_schaedel(k)
	_fell(k)
	for s: float in [-1.0, 1.0]:
		_auge(k, s)
		_schnurrhaare(k, s)
	_nase(k)
	_lippe(k)


static func _g(v: float, width: float) -> float:
	var t := v / width
	return exp(-t * t)


static func _rand(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + 4.1414) * 43758.5453, 1.0)


static func _shade(c: Color, amount: float) -> Color:
	return Color(
		clampf(c.r * amount, 0.0, 1.0),
		clampf(c.g * amount, 0.0, 1.0),
		clampf(c.b * amount, 0.0, 1.0),
		1.0
	)


static func _fur_mat(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.95, 0.011)


## Monotone kubische Interpolation mit ungleichen Stuetzstellenabstaenden.
## An einem lokalen Extremum wird die Tangente horizontal.
static func _slope(a: float, b: float, ha: float, hb: float) -> float:
	if a * b <= 0.0:
		return 0.0
	var w0 := 2.0 * hb + ha
	var w1 := hb + 2.0 * ha
	return (w0 + w1) / (w0 / a + w1 / b)


static func _curve(
	a: Vector4, b: Vector4, c: Vector4, d: Vector4,
	component: int, t: float
) -> float:
	var h := c.x - b.x
	var v := (c[component] - b[component]) / h
	var m0: float = v
	var m1: float = v
	if b.x > a.x:
		var h0 := b.x - a.x
		m0 = _slope((b[component] - a[component]) / h0, v, h0, h)
	if d.x > c.x:
		var h1 := d.x - c.x
		m1 = _slope(v, (d[component] - c[component]) / h1, h, h1)
	var t2 := t * t
	var t3 := t2 * t
	return (
		(2.0 * t3 - 3.0 * t2 + 1.0) * b[component]
		+ (t3 - 2.0 * t2 + t) * h * m0
		+ (-2.0 * t3 + 3.0 * t2) * c[component]
		+ (t3 - t2) * h * m1
	)


## Rueckgabe: Breite, Oberkante, Unterkante, Mittellinie.
static func _profil(z: float) -> Vector4:
	var last := PROFILE.size() - 1
	var i := 0
	while i < last - 1 and z > PROFILE[i + 1].x:
		i += 1
	var a: Vector4 = PROFILE[maxi(i - 1, 0)]
	var b: Vector4 = PROFILE[i]
	var c: Vector4 = PROFILE[i + 1]
	var d: Vector4 = PROFILE[mini(i + 2, last)]
	var t := clampf((z - b.x) / (c.x - b.x), 0.0, 1.0)
	var w := _curve(a, b, c, d, 1, t)
	var top := _curve(a, b, c, d, 2, t)
	var bottom := _curve(a, b, c, d, 3, t)
	var mid := (top + bottom) * 0.5
	mid -= 4.5 * _g(z + 56.0, 61.0)
	mid += 1.8 * _g(z + 161.0, 22.0)
	return Vector4(w, top, bottom, mid)


static func _eye_basis(s: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(-s * EYE_ANGLE))


static func _eye_center(s: float) -> Vector3:
	return Vector3(s * 50.0, 26.0, -94.0)


## Die Augenhoehle wird entlang der Blickachse eingedrueckt.
## u und v sind die Koordinaten in der Tangentialebene des Auges.
## Die lokale Tiefe ist positiv in Blickrichtung.
static func _orbita(p: Vector3) -> Vector3:
	var x := absf(p.x)
	if x < 12.0 or p.z > -60.0 or p.z < -145.0:
		return p
	var s := 1.0 if p.x >= 0.0 else -1.0
	var b := _eye_basis(s)
	var e := _eye_center(s)
	var q := b.transposed() * (p - e)
	var u := q.x * s
	var v := q.y - 0.075 * u
	var depth := -q.z
	var rho := sqrt(u * u / 625.0 + v * v / 484.0)
	var weight := 1.0 - smoothstep(0.66, 1.18, rho)
	weight *= smoothstep(-9.0, 1.0, depth)
	if weight <= 0.0:
		return p

	# Der Grund liegt 8 mm vor dem Augenzentrum.
	# Zum Orbitarand steigt die Flaeche unter dem Lid wieder an.
	var target := 8.0 + 2.8 * u * u / 256.0 + 9.0 * v * v / 144.0
	target = minf(target, 23.0)
	target += 1.3 * _g(v - 15.0, 5.5) * _g(u, 21.0)
	var new_depth := lerpf(depth, target, weight)
	q.z = -new_depth
	return e + b * q


## Winkel 0 zeigt nach rechts. Positive Winkel laufen ueber den Scheitel.
static func _haut(z: float, angle: float) -> Vector3:
	var f := _profil(z)
	var ca := cos(angle)
	var sa := sin(angle)
	var s := 1.0 if ca >= 0.0 else -1.0
	var x := f.x * absf(ca)
	var h := f.y - f.w if sa >= 0.0 else f.w - f.z
	var y := f.w + h * sa
	var side := absf(ca)
	var upper := maxf(sa, 0.0)
	var lower := maxf(-sa, 0.0)
	var end_fade := smoothstep(-189.0, -178.0, z)
	end_fade *= 1.0 - smoothstep(80.0, 98.0, z)

	# Flache Stirn, etwas vollere Schlaefen und breite Jochbogen.
	var dx := 1.8 * _g(z + 32.0, 42.0) * _g(y - 3.0, 34.0)
	dx += 7.0 * _g(z + 75.0, 27.0) * _g(y + 1.0, 19.0)
	dx += 6.8 * _g(z + 69.0, 36.0) * _g(y + 26.0, 22.0)
	dx -= 2.8 * _g(z + 106.0, 20.0) * _g(y + 21.0, 23.0)
	dx -= 3.0 * _g(z + 29.0, 54.0) * _g(y + 55.0, 16.0)

	# Schnurrhaarpolster, schmalerer Unterkiefer und Lippenfurche.
	var muzzle := _g(z + 156.0, 27.0)
	dx += 5.3 * muzzle * _g(y + 24.0, 13.0)
	dx -= 2.0 * muzzle * _g(y + 41.0, 3.6)
	dx -= 3.2 * _g(z + 143.0, 38.0) * _g(y + 51.0, 12.0)
	x += dx * side * end_fade

	var dy := -2.0 * _g(z + 42.0, 55.0) * _g(x, 29.0)
	dy += 3.0 * _g(z + 87.0, 25.0) * _g(x - 48.0, 24.0)
	dy += 3.5 * _g(z + 103.0, 17.0) * _g(x - 43.0, 18.0)
	dy -= 4.8 * _g(z + 123.0, 10.0) * _g(x, 28.0)
	dy += 3.1 * _g(z + 147.0, 23.0) * _g(x, 13.5)
	dy -= 1.3 * _g(z + 164.0, 19.0) * _g(x - 15.0, 8.0)
	y += dy * upper * end_fade
	y -= 2.7 * lower * _g(z + 151.0, 25.0) * _g(x, 21.0)
	y -= 1.0 * lower * _g(z + 36.0, 40.0) * _g(x, 38.0)

	var p := Vector3(s * x, y, z)
	p = _orbita(p)
	p.x = clampf(p.x, -99.8, 99.8)
	p.y = clampf(p.y, -75.0, 96.0)
	return p


## Gemeinsame Farbfunktion fuer Haut, Backenbart und Deckhaar.
static func fellfarbe(p: Vector3) -> Color:
	var x := absf(p.x)
	var y := p.y
	var z := p.z
	var strand := sin(0.58 * x + 0.73 * y - 0.087 * z)
	strand += 0.53 * sin(1.13 * x - 0.94 * y + 0.123 * z)
	var fringe := 1.55 * strand + 0.75 * sin(0.31 * z + 0.72 * y)

	var c := FUR
	var dorsal := _g(x, 13.0 + 0.11 * maxf(z + 150.0, 0.0))
	dorsal *= smoothstep(-12.0, 27.0, y + 0.12 * (-z - 80.0))
	c = c.lerp(RIDGE, 0.54 * dorsal)

	var bridge := _g(x, 15.0) * _g(z + 147.0, 39.0)
	bridge *= smoothstep(-20.0, 2.0, y)
	c = c.lerp(Color("694127"), 0.70 * bridge)

	var temple := _g(z + 53.0, 48.0) * _g(y - 19.0, 23.0)
	temple *= smoothstep(54.0, 84.0, x)
	c = c.lerp(Color("573923"), 0.47 * temple)

	var mask_x := (x - 54.0) / 35.0
	var mask_y := (y - 25.0 - 0.085 * (x - 50.0)) / 25.5
	var mask_z := (z + 96.0) / 43.0
	var mask_d := sqrt(mask_x * mask_x + mask_y * mask_y + mask_z * mask_z)
	var mask := 1.0 - smoothstep(0.65, 1.31, mask_d + fringe * 0.016)
	var tail := _g(y - 22.0, 15.0) * _g(z + 67.0, 35.0)
	tail *= smoothstep(53.0, 79.0, x)
	mask = maxf(mask, 0.72 * tail)
	c = c.lerp(DARK, mask)

	# Die helle Zeichnung steigt an der Wange an und zieht zur Kehle.
	var cheek_line := -20.0 + 24.0 * _g(z + 75.0, 55.0)
	cheek_line -= 0.23 * maxf(49.0 - x, 0.0)
	cheek_line -= 17.0 * smoothstep(-32.0, 49.0, z)
	var cheek := 1.0 - smoothstep(
		cheek_line - 13.0, cheek_line + 8.0, y + fringe
	)
	cheek *= smoothstep(17.0, 63.0, x)
	cheek *= 1.0 - smoothstep(12.0, 78.0, z)

	var pad_line := -12.0 - 0.20 * maxf(22.0 - x, 0.0)
	var pad := 1.0 - smoothstep(pad_line - 8.0, pad_line + 8.0, y + fringe)
	pad *= 1.0 - smoothstep(-145.0, -98.0, z)
	pad *= smoothstep(2.0, 19.0, x) * 0.32 + 0.68

	var throat_line := -39.0 + 8.0 * _g(z + 28.0, 77.0)
	var throat := 1.0 - smoothstep(
		throat_line - 15.0, throat_line + 9.0, y + fringe
	)
	throat *= 1.0 - smoothstep(48.0, 86.0, x)
	var chin := (1.0 - smoothstep(-45.0, -29.0, y + fringe))
	chin *= 1.0 - smoothstep(-108.0, -63.0, z)
	var pale := maxf(maxf(cheek, pad), maxf(throat, chin))
	pale *= 1.0 - 0.83 * mask
	var warm := Color("bc9368").lerp(CREAM, smoothstep(0.05, 0.91, pale))
	c = c.lerp(warm, pale)

	var brow := _g(y - 50.0, 8.0) * _g(x - 48.0, 22.0)
	brow *= _g(z + 91.0, 25.0)
	c = c.lerp(Color("a37347"), 0.28 * brow)
	var value := 1.0 + 0.043 * strand + 0.013 * sin(0.37 * x + 0.24 * z)
	return _shade(c, clampf(value, 0.92, 1.08))


static func _schaedel(k: MeshKit) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var rear := Vector3(0, 0, 98)
	points.push_back(rear)
	colors.push_back(fellfarbe(rear))

	for z: float in SECTIONS:
		for j in RING_SIZE:
			var a := TAU * float(j) / float(RING_SIZE)
			var p := _haut(z, a)
			points.push_back(p)
			colors.push_back(fellfarbe(p))

	var front := points.size()
	var tip := Vector3(0, -22, -189)
	points.push_back(tip)
	colors.push_back(fellfarbe(tip))

	for j in RING_SIZE:
		var next := (j + 1) % RING_SIZE
		indices.append_array(PackedInt32Array([0, 1 + next, 1 + j]))

	# Rechts bei Winkel 0 zeigt b-a nach +Y und c-a nach -Z.
	# raw() bildet (-Z) x (+Y) = +X, also die Aussennormale.
	for i in SECTIONS.size() - 1:
		var base := 1 + i * RING_SIZE
		for j in RING_SIZE:
			var next := (j + 1) % RING_SIZE
			var a := base + j
			var b := base + next
			var c := a + RING_SIZE
			var d := b + RING_SIZE
			indices.append_array(PackedInt32Array([a, b, c, b, d, c]))

	var last := 1 + (SECTIONS.size() - 1) * RING_SIZE
	for j in RING_SIZE:
		var next := (j + 1) % RING_SIZE
		indices.append_array(PackedInt32Array([last + j, last + next, front]))

	_fur_mat(k, FUR)
	k.raw(points, indices, 80.0, colors)


## Flaechennormale auf Grundlage derselben parametrischen Haut.
static func _normal(z: float, a: float) -> Vector3:
	var along := _haut(z + 0.35, a) - _haut(z - 0.35, a)
	var around := _haut(z, a + 0.006) - _haut(z, a - 0.006)
	var n := around.cross(along).normalized()
	if n.length_squared() < 0.1:
		return Vector3(cos(a), sin(a), 0).normalized()
	return n


## Drei Dreiecke pro Seite. Getrennte Normalen fuer die Rueckseite.
static func _zipfel(
	k: MeshKit, root: Vector3, n: Vector3, direction: Vector3,
	length: float, width: float, lift: float, bend: float,
	base_color: Color, tip_color: Color
) -> void:
	var tangent := (direction - n * direction.dot(n)).normalized()
	if tangent.length_squared() < 0.5:
		return
	var lateral := n.cross(tangent).normalized()
	var r := root - n * 0.30
	var m := root + tangent * (0.53 * length)
	m += n * (lift * 0.72) + lateral * (bend * 0.29)
	var t := root + tangent * length + n * lift + lateral * bend
	var pos := PackedVector3Array([
		r - lateral * width,
		r + lateral * width,
		m - lateral * (width * 0.59),
		m + lateral * (width * 0.49),
		t
	])
	var mid_color := base_color.lerp(tip_color, 0.43)
	for face: float in [-1.0, 1.0]:
		var vi := PackedInt32Array()
		for j in 5:
			var c := base_color
			if j >= 2:
				c = mid_color
			if j == 4:
				c = tip_color
			_fur_mat(k, c)
			var vn := n
			if j == 2 or j == 3:
				vn = (n - tangent * 0.09).normalized()
			if j == 4:
				vn = (n + tangent * 0.06).normalized()
			vi.push_back(k.vert(pos[j], vn * face))
		k.tri(vi[0], vi[1], vi[2])
		k.tri(vi[1], vi[3], vi[2])
		k.tri(vi[2], vi[3], vi[4])


static func _fell(k: MeshKit) -> void:
	# 132 Wurzeln, gespiegelt insgesamt 264 Fellbueschel.
	for i in 132:
		var r0 := _rand(i * 9 + 1)
		var r1 := _rand(i * 9 + 2)
		var r2 := _rand(i * 9 + 3)
		var r3 := _rand(i * 9 + 4)
		var r4 := _rand(i * 9 + 5)
		var z: float
		var a: float
		var length: float
		var flow: Vector3
		if i < 68:
			# Backenbart, mit dichtem Saum unter dem Jochbogen.
			z = lerpf(-111.0, -22.0, r0)
			a = lerpf(-0.74, 0.08, r1)
			length = lerpf(10.0, 19.5, r2)
			flow = Vector3(0.10, -0.22 - 0.24 * r3, 1.0)
		elif i < 99:
			# Hinterkopf und weicher Uebergang zum beweglichen Hals.
			z = lerpf(24.0, 71.0, r0)
			a = lerpf(-0.82, 0.79, r1)
			length = lerpf(11.0, 21.5, r2)
			flow = Vector3(-0.13, -0.31, 1.0)
		elif i < 119:
			z = lerpf(-162.0, -62.0, r0)
			a = lerpf(-1.51, -0.92, r1)
			length = lerpf(8.0, 16.0, r2)
			flow = Vector3(0.08, -0.06, 1.0)
		else:
			z = lerpf(-64.0, 36.0, r0)
			a = lerpf(0.98, 1.53, r1)
			length = lerpf(8.0, 13.5, r2)
			flow = Vector3(0.12, -0.02, 1.0)

		var p := _haut(z, a)
		var n := _normal(z, a)
		var width := lerpf(1.1, 2.65, r3)
		var lift := length * lerpf(0.065, 0.155, r4)
		var bend := (r1 - 0.5) * 2.5
		var c := fellfarbe(p)
		var end_c := _shade(c, lerpf(0.92, 1.08, r4))
		for s: float in [-1.0, 1.0]:
			var mirror := Vector3(s, 1, 1)
			_zipfel(
				k, p * mirror, n * mirror, flow * mirror,
				length, width, lift, bend * s, c, end_c
			)


## Ein zusammenhaengender Augapfel mit konzentrischen Kugelkappen.
## Die Iris erhaelt einen sehr schmalen dunklen Limbus.
static func _auge(k: MeshKit, s: float) -> void:
	k.push(_eye_center(s), Vector3(0, -s * EYE_ANGLE, 0))
	var sides := 20
	var center_color := PUPIL
	k.mat(center_color, 0.0, 0.1, 0.0)
	var pole := k.vert(Vector3(0, 0, -EYE_R - 0.65), Vector3.FORWARD)
	var previous := PackedInt32Array()

	# Winkel vom vorderen Pol, Radiuszuschlag, Farbzone.
	var zones := [
		Vector3(13.0, 0.65, 0),
		Vector3(21.3, 0.65, 0),
		Vector3(22.2, 0.54, 1),
		Vector3(29.0, 0.52, 2),
		Vector3(36.8, 0.46, 2),
		Vector3(40.0, 0.39, 3),
		Vector3(43.2, 0.24, 4),
		Vector3(50.0, 0.0, 5),
		Vector3(65.0, 0.0, 5),
		Vector3(85.0, 0.0, 5),
		Vector3(111.0, 0.0, 5),
		Vector3(143.0, 0.0, 5)
	]
	for j in zones.size():
		var zone: Vector3 = zones[j]
		var phi := deg_to_rad(zone.x)
		var radius := EYE_R + zone.y
		var ring := PackedInt32Array()
		for q in sides:
			var theta := TAU * float(q) / float(sides)
			var n := Vector3(
				sin(phi) * cos(theta),
				sin(phi) * sin(theta),
				-cos(phi)
			)
			var c := PUPIL
			match int(zone.z):
				1:
					c = Color("a76120")
				2:
					var light := 0.94 - 0.11 * sin(theta)
					light += 0.055 * sin(theta * 9.0 + 0.6)
					c = _shade(AMBER, light)
				3:
					c = Color("a35c1c")
				4:
					c = Color("432a18")
				5:
					c = Color("211913")
			k.mat(c, 0.0, 0.1, 0.0)
			ring.push_back(k.vert(n * radius, n))
		for q in sides:
			var next := (q + 1) % sides
			if j == 0:
				k.tri(pole, ring[q], ring[next])
			else:
				k.quad(previous[q], previous[next], ring[next], ring[q])
		previous = ring

	k.mat(Color("211913"), 0.0, 0.1, 0.0)
	var back := k.vert(Vector3(0, 0, EYE_R), Vector3.BACK)
	for q in sides:
		k.tri(previous[q], previous[(q + 1) % sides], back)

	# Kleiner heller Reflex ohne Emission.
	var highlight_dir := Vector3(-0.23, 0.31, -1.0).normalized()
	k.mat(Color("fff3d8"), 0.0, 0.08, 0.0)
	k.push(highlight_dir * 20.35)
	k.sphere(1.55, 7, 4)
	k.pop()
	_augenrand(k, s)
	k.pop()


## Die innere Kontur ist eine Mandel auf der Kugel.
## Der aeussere Saum laeuft in die eingedrueckte Gesichtsflaeche.
static func _augenrand(k: MeshKit, s: float) -> void:
	var sides := 24
	var previous := PackedInt32Array()
	for row in 4:
		var ring := PackedInt32Array()
		for j in sides:
			var a := TAU * float(j) / float(sides)
			var ca := cos(a)
			var sa := sin(a)
			var u := 16.4 * ca
			var h := 11.6 if sa >= 0.0 else 10.0
			var v := h * sa * (1.0 - 0.19 * absf(ca))
			v += 0.075 * u
			var x := u * s
			var y := v
			var depth := sqrt(maxf(0.1, EYE_R * EYE_R - x * x - y * y))
			var c := Color("251913")
			var n := Vector3(x, y, -depth).normalized()
			match row:
				0:
					depth += 0.64
					c = Color("201612")
				1:
					x *= 1.065
					y *= 1.10
					depth += 0.91
					c = Color("342219")
				2:
					x *= 1.19
					y *= 1.30
					depth += 0.25
					c = Color("493022")
					n = (n + Vector3.FORWARD * 0.55).normalized()
				3:
					x *= 1.38
					y *= 1.60
					depth = 5.0
					var wp := _eye_center(s) + _eye_basis(s) * Vector3(x, y, -depth)
					c = fellfarbe(wp)
					n = Vector3(x * 0.018, y * 0.022, -1).normalized()
			_fur_mat(k, c)
			ring.push_back(k.vert(Vector3(x, y, -depth), n))
		if row > 0:
			for j in sides:
				var next := (j + 1) % sides
				k.quad(previous[j], previous[next], ring[next], ring[j])
		previous = ring


## Geschlossene Stellung, um den Augapfel zentriert.
## Das untere Ende liegt bei -32 Grad, nach dem Oeffnen bei +43 Grad.
static func _lid(k: MeshKit) -> void:
	var columns := 14
	var rows := 8
	var grid: Array[PackedInt32Array] = []
	var lower := PackedVector3Array()

	for j in rows + 1:
		var t := float(j) / float(rows)
		var row := PackedInt32Array()
		for i in columns + 1:
			var u := 2.0 * float(i) / float(columns) - 1.0
			var yaw := deg_to_rad(57.0 * u)
			var lo := deg_to_rad(-32.0 + 4.0 * u * u)
			var hi := deg_to_rad(66.0 - 11.0 * u * u)
			var pitch := lerpf(lo, hi, t)
			var n := Vector3(
				sin(yaw),
				cos(yaw) * sin(pitch),
				-cos(yaw) * cos(pitch)
			)
			var c := DARK.lerp(Color("66432c"), smoothstep(0.08, 0.95, t))
			c = c.lerp(Color("271b16"), 1.0 - smoothstep(0.0, 0.18, t))
			c = _shade(c, 1.0 + 0.035 * sin(16.0 * u + 2.0 * t))
			_fur_mat(k, c)
			row.push_back(k.vert(n * LID_R, n))
			if j == 0:
				lower.push_back(n)
		grid.push_back(row)

	for j in rows:
		var a: PackedInt32Array = grid[j]
		var b: PackedInt32Array = grid[j + 1]
		for i in columns:
			k.quad(a[i], a[i + 1], b[i + 1], b[i])

	# Nach innen umgelegte Unterkante.
	_fur_mat(k, Color("2c1e17"))
	var edge_outer := PackedInt32Array()
	var edge_inner := PackedInt32Array()
	for i in columns + 1:
		var n: Vector3 = lower[i]
		var rim_n := Vector3(0, n.z, -n.y).normalized()
		edge_outer.push_back(k.vert(n * LID_R, rim_n))
		edge_inner.push_back(k.vert(n * (LID_R - 1.05), rim_n))
	for i in columns:
		k.quad(edge_outer[i], edge_outer[i + 1], edge_inner[i + 1], edge_inner[i])


## Abgerundet dreieckiges Nasenleder mit eingedrueckter Mittelnaht.
static func _nase(k: MeshKit) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var sides := 20
	points.push_back(Vector3(0, -11.8, -195.15))
	colors.push_back(Color("211d1c"))

	for j in 6:
		var phi := PI * 0.5 * float(j + 1) / 6.0
		var radius := sin(phi)
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var y := -11.8 + 10.0 * radius * sin(a)
			var x := 15.0 * radius * cos(a) * (1.0 + 0.21 * radius * sin(a))
			var groove := 0.85 * _g(x, 1.35) * _g(y + 15.5, 7.0)
			var pit := 1.15 * _g(absf(x) - 7.5, 3.5) * _g(y + 11.7, 2.4)
			var z := -186.0 - 10.0 * cos(phi) + groove + pit
			var c := LEATHER.lerp(Color("100f0f"), clampf(groove + pit, 0.0, 1.0))
			points.push_back(Vector3(x, y, z))
			colors.push_back(c)

	for i in sides:
		var next := (i + 1) % sides
		indices.append_array(PackedInt32Array([0, 1 + i, 1 + next]))
	for j in 5:
		var base := 1 + j * sides
		for i in sides:
			var next := (i + 1) % sides
			var a := base + i
			var b := base + next
			var c := a + sides
			var d := b + sides
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))

	var rear := points.size()
	points.push_back(Vector3(0, -12, -180))
	colors.push_back(LEATHER)
	var last := 1 + 5 * sides
	for i in sides:
		var next := (i + 1) % sides
		indices.append_array(PackedInt32Array([last + i, rear, last + next]))
	k.mat(LEATHER, 0.0, 0.3, 0.0)
	k.raw(points, indices, 80.0, colors)

	for s: float in [-1.0, 1.0]:
		k.mat(Color("090809"), 0.0, 0.58, 0.0)
		k.push(Vector3(s * 7.8, -11.5, -194.05), Vector3(0, -s * 24, s * 17))
		k.ellipsoid(Vector3(3.55, 1.72, 0.93), 8, 4)
		k.pop()

	k.mat(Color("100e0e"), 0.0, 0.47, 0.0)
	k.tube(
		PackedVector3Array([
			Vector3(0, -11.7, -195.42),
			Vector3(0, -14.5, -195.15),
			Vector3(0, -17.5, -194.00),
			Vector3(0, -20.0, -192.05)
		]),
		0.43, 4, false,
		PackedFloat32Array([0.24, 0.45, 0.48, 0.23])
	)


## Durchgehende, leicht angehobene Mundwinkel.
static func _lippe(k: MeshKit) -> void:
	var path := PackedVector3Array()
	var radii := PackedFloat32Array()
	var zs := [-122.0, -132.0, -143.0, -154.0, -164.0, -173.0, -179.0, -183.0]
	var angles := [-0.31, -0.36, -0.42, -0.48, -0.55, -0.64, -0.78, -1.01]
	for i in zs.size():
		var z: float = zs[i]
		var a: float = angles[i]
		var p := _haut(z, a) + _normal(z, a) * 0.22
		path.push_back(Vector3(-p.x, p.y, p.z))
		radii.push_back(0.30 if i == 0 else 0.76)
	var center := _haut(-184.0, -PI * 0.5)
	path.push_back(center + Vector3(0, -0.30, -0.18))
	radii.push_back(0.66)
	for i in range(zs.size() - 1, -1, -1):
		var z: float = zs[i]
		var a: float = angles[i]
		var p := _haut(z, a) + _normal(z, a) * 0.22
		path.push_back(p)
		radii.push_back(0.30 if i == 0 else 0.76)
	k.mat(Color("493025"), 0.0, 0.85, 0.011)
	k.tube(path, 0.75, 5, false, radii)


static func _schnurrhaare(k: MeshKit, s: float) -> void:
	for i in 6:
		var row := i % 3
		var column := int(i / 3)
		var z := -169.0 + 10.5 * float(column) + 2.7 * float(row)
		var a := 0.055 - 0.145 * float(row) - 0.07 * float(column)
		var root := _haut(z, a)
		root.x *= s
		var spread := 1.0 - float(row)
		var length := 98.0 + 9.0 * float(column) - 5.5 * float(row)
		var path := PackedVector3Array()
		var radii := PackedFloat32Array()
		for j in 7:
			var t := float(j) / 6.0
			var x := length * (t - 0.12 * t * t)
			var y := (spread * 14.0 + 4.5 * float(column)) * t
			y += 5.0 * sin(PI * t) - 7.0 * t * t
			var dz := (8.0 + 6.0 * float(column)) * t
			dz += (26.0 + 5.0 * float(row)) * t * t
			path.push_back(root + Vector3(s * (x - 0.45), y, dz))
			radii.push_back(lerpf(0.8, 0.2, t))
		k.mat(Color("e5d6b9"), 0.0, 0.73, 0.011)
		k.tube(path, 0.8, 3, false, radii)


## Ohrmuschel aus einem einzigen geschlossenen, gefalteten Ringprofil.
## Profilweg vom Ruecken ueber den Fellrand zum Grund der Muschel.
static func _ohr(k: MeshKit, s: float) -> void:
	k.push(Vector3.ZERO, Vector3(0, -s * 15.0, 0))
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var sides := 24
	var profile := [
		Vector2(0.24, 12.4),
		Vector2(0.48, 11.4),
		Vector2(0.70, 9.3),
		Vector2(0.87, 6.0),
		Vector2(0.97, 2.5),
		Vector2(1.00, -1.5),
		Vector2(0.98, -5.6),
		Vector2(0.92, -9.1),
		Vector2(0.84, -10.7),
		Vector2(0.76, -10.1),
		Vector2(0.69, -7.7),
		Vector2(0.60, -4.1),
		Vector2(0.48, -0.8),
		Vector2(0.33, 1.6),
		Vector2(0.17, 3.0)
	]
	var palette := [
		Color("493022"), Color("4c3021"), Color("523523"),
		Color("5b3926"), Color("67452e"), Color("896342"),
		Color("b89467"), Color("ddc29a"), Color("ead5ae"),
		Color("e4cba3"), Color("d7b78d"), Color("c29b75"),
		Color("ac805d"), Color("96694e"), Color("81553f")
	]

	points.push_back(Vector3(0, 25, 12.8))
	colors.push_back(Color("452c20"))
	for j in profile.size():
		var f: Vector2 = profile[j]
		var base_color: Color = palette[j]
		for i in sides:
			var a := TAU * float(i) / float(sides)
			var p := _ohrpunkt(f.x, f.y, a, s)
			var variation := 1.0 + 0.038 * sin(7.0 * a + 0.47 * float(j))
			var c := _shade(base_color, variation)
			var low := 1.0 - smoothstep(-8.0, 17.0, p.y)
			c = c.lerp(Color("69442d"), low * 0.60)
			points.push_back(p)
			colors.push_back(c)

	var center := points.size()
	points.push_back(Vector3(0, 25, 3.5))
	colors.push_back(Color("794d38"))

	for i in sides:
		var next := (i + 1) % sides
		indices.append_array(PackedInt32Array([0, 1 + next, 1 + i]))
	for j in profile.size() - 1:
		var base := 1 + j * sides
		for i in sides:
			var next := (i + 1) % sides
			var a := base + i
			var b := base + next
			var c := a + sides
			var d := b + sides
			indices.append_array(PackedInt32Array([a, b, c, b, d, c]))
	var last := 1 + (profile.size() - 1) * sides
	for i in sides:
		var next := (i + 1) % sides
		indices.append_array(PackedInt32Array([last + i, last + next, center]))

	_fur_mat(k, DARK)
	k.raw(points, indices, 80.0, colors)

	# Kurze, zur Muschelmitte gestrichene Haare am inneren Fellrand.
	for i in 22:
		var a := TAU * (float(i) + 0.31 * _rand(721 + i)) / 22.0
		var root := _ohrpunkt(0.77, -10.1, a, s)
		var n := Vector3(-0.24 * cos(a), -0.24 * sin(a), -1).normalized()
		var flow := Vector3(-cos(a), -sin(a) - 0.23, 0.3)
		var length := 8.0 + 2.8 * _rand(805 + i)
		var c := _shade(Color("e4cba3"), 0.95 + 0.08 * _rand(915 + i))
		_zipfel(
			k, root, n, flow, length, 1.25, 0.85,
			0.65 * sin(3.0 * a), c, Color("d3b38a")
		)
	k.pop()


static func _ohrpunkt(radius: float, depth: float, a: float, s: float) -> Vector3:
	var ca := cos(a)
	var sa := sin(a)
	var x := 34.5 * radius * ca * (1.0 - 0.10 * sa)
	var y := 25.0 + 41.5 * radius * sa
	# Der Ansatz reicht breit unter das Gelenk und taucht in den Kopf ein.
	var base := 1.0 - smoothstep(-15.0, 15.0, y)
	x *= 1.0 + 0.13 * base
	x += s * 2.1 * radius * sa
	var z := depth + 2.8 * radius * sa
	z += 1.5 * s * radius * ca
	z -= 1.7 * base
	return Vector3(x, y, z)

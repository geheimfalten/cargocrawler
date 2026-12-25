extends RefCounted

## Schiffsmarder. Alle Gelenke behalten ihren lokalen Ursprung.
## Die anatomischen Hilfsfunktionen rechnen in Millimetern.
## Erst bei der Ausgabe an MeshKit wird in Meter umgerechnet.

const MM := 0.001
const FUR := Color("7a4e31")
const DARK := Color("503322")
const MASK := Color("3d2a20")
const CREAM := Color("e6cfa6")
const NOSE := Color("1d1a1a")
const AMBER := Color("ffb545")
const PUPIL := Color("100f11")
const ORANGE := Color("d0632f")
const UNDER := Color("2b3036")
const GLOW := Color("7fd3d0")

const SIDES := 48
const EYE_ANGLE := 24.0
const EYE_R := 20.5
const LID_R := 22.2

## Z, halbe Breite, Oberkante, Unterkante.
const PROFILE := [
	Vector4(98, 0, 4, 4),
	Vector4(94, 29, 30, -21),
	Vector4(80, 57, 55, -44),
	Vector4(55, 79, 76, -61),
	Vector4(22, 95, 93, -72),
	Vector4(-12, 98, 96, -75),
	Vector4(-48, 96, 91, -73),
	Vector4(-75, 91, 82, -69),
	Vector4(-94, 83, 70, -65),
	Vector4(-105, 74, 60, -63),
	Vector4(-115, 58, 44, -61),
	Vector4(-125, 42, 27, -59),
	Vector4(-140, 36, 14, -57),
	Vector4(-160, 31, 8, -54),
	Vector4(-176, 23, 1, -49),
	Vector4(-185, 12, -10, -44),
	Vector4(-188, 0, -37, -37)
]

const Z_RINGS := [
	97.0, 94.0, 90.0, 84.0, 78.0, 71.0, 63.0, 55.0,
	47.0, 39.0, 31.0, 26.0, 22.0, 18.0, 12.0, 4.0,
	-4.0, -12.0, -21.0, -30.0, -39.0, -48.0, -56.0,
	-64.0, -71.0, -77.0, -82.0, -87.0, -91.0, -94.0,
	-97.0, -100.0, -103.0, -106.0, -109.0, -112.0,
	-115.0, -118.0, -121.0, -125.0, -130.0, -136.0,
	-142.0, -148.0, -154.0, -160.0, -165.0, -170.0,
	-174.0, -178.0, -181.0, -184.0, -186.0, -187.0
]


static func ids() -> PackedStringArray:
	return ["kopf", "ohr_l", "ohr_r", "lid"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"kopf":
			_head(k)
		"ohr_l":
			_ear(k, -1.0)
		"ohr_r":
			_ear(k, 1.0)
		"lid":
			_lid(k)
	return k


static func _fur(k: MeshKit, color: Color) -> void:
	k.mat(color, 0.0, 0.95, 0.011)


static func _shade(c: Color, f: float) -> Color:
	return Color(
		clampf(c.r * f, 0.0, 1.0),
		clampf(c.g * f, 0.0, 1.0),
		clampf(c.b * f, 0.0, 1.0)
	)


static func _rand(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + 0.713) * 43758.5453, 1.0)


static func _g(x: float, center: float, width: float) -> float:
	var d := (x - center) / width
	return exp(-d * d)


static func _g2(
	x: float, y: float,
	cx: float, cy: float,
	wx: float, wy: float
) -> float:
	return _g(x, cx, wx) * _g(y, cy, wy)


static func _idx(
	indices: PackedInt32Array,
	a: int, b: int, c: int
) -> void:
	indices.push_back(a)
	indices.push_back(b)
	indices.push_back(c)


## Verbindet zwei gleich orientierte, zyklische Ringe.
## Bei fortschreitendem -Z und Ringwinkel von +X nach +Y gilt
## (c-a) x (b-a) = -Z x +Y = +X.
static func _join(
	indices: PackedInt32Array,
	first: int, second: int, count: int
) -> void:
	for i in count:
		var j := (i + 1) % count
		_idx(indices, first + i, first + j, second + i)
		_idx(indices, first + j, second + j, second + i)


## Monotone kubische Interpolation mit begrenzten Tangenten.
## Dadurch bleiben die Extrema der Stuetzstellen erhalten.
static func _slope(a: float, b: float) -> float:
	if a * b <= 0.0:
		return 0.0
	return 2.0 * a * b / (a + b)


static func _profile(z: float) -> Vector4:
	var last := PROFILE.size() - 1
	var segment := 0
	for i in last:
		var end: Vector4 = PROFILE[i + 1]
		if z >= end.x:
			segment = i
			break
		segment = i

	var a: Vector4 = PROFILE[maxi(segment - 1, 0)]
	var b: Vector4 = PROFILE[segment]
	var c: Vector4 = PROFILE[segment + 1]
	var d: Vector4 = PROFILE[mini(segment + 2, last)]

	var span := b.x - c.x
	var t := clampf((b.x - z) / span, 0.0, 1.0)
	var t2 := t * t
	var t3 := t2 * t
	var result := Vector4.ZERO

	for axis in range(1, 4):
		var mid := (c[axis] - b[axis]) / span
		var left := mid
		var right := mid

		if segment > 0:
			left = (b[axis] - a[axis]) / (a.x - b.x)
		if segment + 1 < last:
			right = (d[axis] - c[axis]) / (c.x - d.x)

		var m0 := _slope(left, mid) * span
		var m1 := _slope(mid, right) * span

		result[axis - 1] = (
			(2.0 * t3 - 3.0 * t2 + 1.0) * b[axis]
			+ (t3 - 2.0 * t2 + t) * m0
			+ (-2.0 * t3 + 3.0 * t2) * c[axis]
			+ (t3 - t2) * m1
		)

	result.w = (result.y + result.z) * 0.5
	return result


## Rechte Gesichtshaelfte in das lokale Koordinatensystem des Auges.
## X laeuft zur Schlaefe, Y nach oben, Z in Blickrichtung.
static func _eye_space(p: Vector3) -> Vector3:
	var a := deg_to_rad(EYE_ANGLE)
	var dx := absf(p.x) - 50.0
	var dz := p.z + 94.0
	return Vector3(
		cos(a) * dx + sin(a) * dz,
		p.y - 26.0,
		sin(a) * dx - cos(a) * dz
	)


## Geschlossene Grundhaut. Alle anatomischen Erhebungen und Vertiefungen
## wirken auf dieselbe Flaeche.
static func _skin(z: float, angle: float) -> Vector3:
	var section := _profile(z)
	var ca := cos(angle)
	var sa := sin(angle)
	var side := 1.0 if ca >= 0.0 else -1.0
	var x := section.x * absf(ca)
	var y := section.w + (section.y - section.w) * sa

	# Zur Mittellinie und zu den beiden Polen laufen alle seitlichen
	# Formkorrekturen stetig aus.
	var lateral := smoothstep(0.0, 19.0, x)
	var ends := smoothstep(-188.0, -176.0, z)
	ends *= 1.0 - smoothstep(87.0, 98.0, z)
	var flank := lateral * ends

	# Breiter Jochbogen, darunter weichere, tiefere Backen.
	var arch := _g2(z, y, -66.0, 4.0, 34.0, 23.0)
	var cheek := _g2(z, y, -56.0, -24.0, 43.0, 25.0)
	var hollow := _g2(z, y, -94.0, -10.0, 22.0, 19.0)
	x += flank * (4.4 * arch + 5.2 * cheek - 2.7 * hollow)

	# Stirn, Stop und schmaler Nasenruecken.
	var upper := smoothstep(-0.25, 0.65, sa)
	var ridge := _g(x, 0.0, 15.0) * _g(z, -144.0, 34.0)
	var stop := _g(x, 0.0, 26.0) * _g(z, -119.0, 12.0)
	y += ends * upper * (4.1 * ridge - 4.6 * stop)

	# Leicht geschwungene Brauen mit weicher Schlaefe.
	var brow_y := 46.0 + 0.075 * (x - 48.0)
	var brow := _g2(x, y, 52.0, brow_y, 27.0, 13.0)
	brow *= _g(z, -101.0, 27.0)
	y += 3.8 * brow
	x += flank * 2.0 * brow
	var zz := z - 4.5 * brow

	# Schnurrhaarpolster oberhalb einer schmalen Lippenfurche.
	var pad := _g2(z, y, -159.0, -24.0, 23.0, 15.0)
	var lip_y := _lip_height(z)
	var furrow := _g2(z, y, -157.0, lip_y, 28.0, 3.4)
	x += flank * (4.4 * pad - 1.55 * furrow)
	zz -= 1.3 * pad * flank * _g(z, -176.0, 11.0)

	# Der Unterkiefer bleibt nach hinten breit und verjuengt sich
	# unter den Schnurrhaarpolstern zum Kinn.
	var lower := 1.0 - smoothstep(-0.85, -0.15, sa)
	var chin := _g(z, -163.0, 19.0) * _g(x, 0.0, 23.0)
	y -= ends * lower * (3.4 * chin + 1.3 * _g(z, -114.0, 28.0))
	x -= flank * 1.8 * lower * _g(z, -151.0, 25.0)

	var p := Vector3(side * x, y, zz)

	# Augenhoehle in lokaler Blickrichtung.
	# In der Mitte liegt die Haut rund 7 mm vor E.
	# Der Augapfel reicht dort bis 20.5 mm vor E.
	# Der knoecherne Rand steigt ausserhalb der Oeffnung wieder an.
	var e := _eye_space(p)
	var radial := Vector2(e.x, e.y * 1.08).length()
	var socket := 1.0 - smoothstep(19.0, 34.0, radial)
	socket *= smoothstep(-65.0, -40.0, -p.z)
	socket *= smoothstep(-27.0, -4.0, e.z)
	socket *= lateral

	var depression := _g2(e.x, e.y, 0.0, 0.0, 17.0, 13.0)
	var orbital_depth := 13.0 - 6.0 * depression
	orbital_depth += 2.2 * _g2(e.x, e.y, 0.0, 19.0, 20.0, 8.0)
	var correction := (orbital_depth - e.z) * socket
	var a := deg_to_rad(EYE_ANGLE)
	p += Vector3(side * sin(a), 0.0, -cos(a)) * correction

	# Druckstelle des Funkbuegels. Seine Innenkante liegt bei 94.5 mm.
	var band := _g(p.z, 38.0, 10.5)
	var radial_band := Vector2(p.x, p.y - 10.0)
	var dist := radial_band.length()
	if dist > 93.6:
		var compressed := lerpf(dist, 93.6, band)
		radial_band *= compressed / dist
		p.x = radial_band.x
		p.y = radial_band.y + 10.0

	p.x = clampf(p.x, -100.0, 100.0)
	p.y = clampf(p.y, -75.0, 96.0)
	return p


static func _lip_height(z: float) -> float:
	var t := clampf((-z - 132.0) / 55.0, 0.0, 1.0)
	return -34.5 - 8.1 * sin(t * PI * 0.83) - 2.0 * t


## Farbe der Haut und der unmittelbar darauf wurzelnden Haare.
static func fellfarbe(p: Vector3) -> Color:
	var x := absf(p.x)
	var y := p.y
	var z := p.z

	var fringe := (
		1.35 * sin(x * 0.47 + z * 0.097 + y * 0.21)
		+ 0.78 * sin(x * 0.87 - y * 0.49 + z * 0.13)
		+ 0.48 * sin(y * 1.17 + z * 0.31)
	)

	var c := FUR
	var back := smoothstep(-65.0, 85.0, z)
	c = c.lerp(Color("684128"), 0.31 * back)

	# Dunkler, nach hinten breiter werdender Aalstrich.
	var stripe_width := lerpf(11.0, 24.0, smoothstep(-170.0, 30.0, z))
	var stripe := _g(x + fringe, 0.0, stripe_width)
	stripe *= smoothstep(-12.0, 22.0, y + 0.18 * (-z - 105.0))
	c = c.lerp(Color("563622"), stripe * 0.68)

	# Cremefarbene Kehle, Kinn und seitlich hochgezogene Backen.
	var cheek := _g(z, -63.0, 52.0) * smoothstep(30.0, 81.0, x)
	var muzzle := _g(z, -157.0, 38.0)
	var jaw := _g(z, -112.0, 61.0)
	var boundary := -38.0 + 34.0 * cheek + 18.0 * muzzle + 7.0 * jaw
	boundary -= 13.0 * smoothstep(20.0, 80.0, z)
	boundary += fringe

	var cream_weight := 1.0 - smoothstep(
		boundary - 8.5, boundary + 8.5, y
	)
	var whisker_cream := _g2(z, y, -161.0, -29.0, 29.0, 19.0)
	whisker_cream *= smoothstep(5.0, 25.0, x)
	cream_weight = maxf(cream_weight, 0.97 * whisker_cream)
	var cream := CREAM.lerp(Color("cfb58f"), 0.32 * back)
	c = c.lerp(cream, cream_weight)

	# Die Maske folgt der Augenhoehle und zieht zur Schlaefe aus.
	var e := _eye_space(p)
	var mask_y := e.y - 0.085 * e.x + fringe * 0.55
	var mask_radius := Vector2((e.x - 4.0) / 41.0, mask_y / 29.0).length()
	var mask := 1.0 - smoothstep(0.66, 1.18, mask_radius)
	mask *= smoothstep(-55.0, -22.0, -z)
	mask *= smoothstep(-36.0, -4.0, e.z)

	var temple := _g2(z, y, -64.0, 23.0, 37.0, 17.0)
	temple *= smoothstep(53.0, 88.0, x)
	mask = maxf(mask, temple * 0.73)
	c = c.lerp(MASK, mask)

	# Warme Aufhellung ueber der Braue.
	var brow := _g2(e.x, e.y, -2.0, 26.0, 19.0, 7.0)
	brow *= smoothstep(-35.0, 1.0, e.z)
	c = c.lerp(Color("ac7951"), 0.30 * brow)

	# Feine, ueberwiegend nach hinten verlaufende Straehnen.
	var flow := y + 0.19 * x + 0.055 * z
	var streak := (
		0.044 * sin(flow * 0.73 + 0.70 * sin(z * 0.064))
		+ 0.023 * sin(flow * 1.39 + x * 0.16 - z * 0.035)
		+ 0.013 * sin(x * 0.86 + y * 0.38 + z * 0.095)
	)
	return _shade(c, 1.0 + streak)


static func _skull(k: MeshKit) -> void:
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	var rear := Vector3(0, 4, 98)
	points.push_back(rear * MM)
	colors.push_back(fellfarbe(rear))

	for z: float in Z_RINGS:
		for i in SIDES:
			var a := TAU * float(i) / float(SIDES)
			var p := _skin(z, a)
			points.push_back(p * MM)
			colors.push_back(fellfarbe(p))

	# Hinterer Pol, Normale +Z.
	for i in SIDES:
		var j := (i + 1) % SIDES
		_idx(indices, 0, 1 + j, 1 + i)

	for ring in range(Z_RINGS.size() - 1):
		var first := 1 + ring * SIDES
		_join(indices, first, first + SIDES, SIDES)

	var tip := points.size()
	var front := Vector3(0, -37, -188)
	points.push_back(front * MM)
	colors.push_back(fellfarbe(front))

	var last := 1 + (Z_RINGS.size() - 1) * SIDES
	for i in SIDES:
		var j := (i + 1) % SIDES
		_idx(indices, last + i, last + j, tip)

	_fur(k, FUR)
	k.raw(points, indices, 80.0, colors)


## Lokale Flaechennormale und Haarwuchsrichtung werden direkt aus
## derselben parametrischen Haut wie der Schaedel gewonnen.
static func _skin_normal(z: float, angle: float) -> Vector3:
	var along := _skin(z + 0.45, angle) - _skin(z - 0.45, angle)
	var across := _skin(z, angle + 0.009) - _skin(z, angle - 0.009)
	return across.cross(along).normalized()


## Gekruemmtes, beidseitiges Haarbuendel mit sechs Dreiecken.
## Die breite Wurzel steckt knapp unter der Haut.
static func _tuft(
	k: MeshKit,
	root: Vector3,
	normal: Vector3,
	direction: Vector3,
	length_mm: float,
	width_mm: float,
	lift: float,
	bend: float,
	color: Color,
	tip_color: Color
) -> void:
	var n := normal.normalized()
	var t := direction - n * direction.dot(n)
	if t.length_squared() < 0.000001:
		return
	t = t.normalized()
	var w := t.cross(n).normalized()
	var a := root - n * 0.32
	var b := root + t * (length_mm * 0.53)
	b += n * (length_mm * lift * 0.72) + w * (bend * 0.24)
	var c := root + t * length_mm + n * (length_mm * lift)
	c += w * bend

	var pts := PackedVector3Array([
		(a - w * width_mm) * MM,
		(a + w * width_mm) * MM,
		(b - w * width_mm * 0.57) * MM,
		(b + w * width_mm * 0.57) * MM,
		c * MM
	])

	for side: float in [-1.0, 1.0]:
		var vi := PackedInt32Array()
		for j in 5:
			var f := 0.0
			if j >= 2:
				f = 0.48
			if j == 4:
				f = 1.0
			_fur(k, color.lerp(tip_color, f))
			var vn := (n - t * lift * (1.0 - f)).normalized()
			vi.push_back(k.vert(pts[j], vn * side))
		k.tri(vi[0], vi[1], vi[2])
		k.tri(vi[1], vi[3], vi[2])
		k.tri(vi[2], vi[3], vi[4])


static func _coat(k: MeshKit) -> void:
	# 140 gespiegelte Paare.
	for i in 140:
		var u := _rand(i * 11 + 1)
		var v := _rand(i * 11 + 2)
		var r := _rand(i * 11 + 3)
		var z := 0.0
		var angle := 0.0
		var length_mm := 0.0
		var width_mm := 0.0
		var slope := 0.0
		var lift := 0.0

		if i < 72:
			# Backenbart, dichter am unteren Jochbogen.
			z = lerpf(-111.0, -27.0, u)
			angle = lerpf(-1.03, 0.095, v)
			length_mm = lerpf(11.0, 22.0, r)
			width_mm = lerpf(1.25, 2.65, _rand(i * 11 + 4))
			slope = lerpf(-0.38, -0.11, v)
			lift = lerpf(0.12, 0.255, _rand(i * 11 + 5))
		elif i < 105:
			# Uebergang zum beweglichen Hals.
			z = lerpf(34.0, 78.0, u)
			angle = lerpf(-1.28, 1.28, v)
			length_mm = lerpf(10.0, 19.0, r)
			width_mm = lerpf(1.5, 2.9, _rand(i * 11 + 4))
			slope = -0.19
			lift = lerpf(0.085, 0.19, _rand(i * 11 + 5))
		elif i < 127:
			# Kurzes Kinnfell.
			z = lerpf(-169.0, -91.0, u)
			angle = lerpf(-1.55, -0.96, v)
			length_mm = lerpf(8.0, 15.5, r)
			width_mm = lerpf(1.1, 2.1, _rand(i * 11 + 4))
			slope = -0.12
			lift = lerpf(0.09, 0.19, _rand(i * 11 + 5))
		else:
			# Vereinzelte flach liegende Scheitelhaare.
			z = lerpf(-72.0, -21.0, u)
			angle = lerpf(1.08, 1.53, v)
			length_mm = lerpf(8.0, 14.0, r)
			width_mm = lerpf(1.1, 1.9, _rand(i * 11 + 4))
			slope = 0.02
			lift = lerpf(0.055, 0.105, _rand(i * 11 + 5))

		var root := _skin(z, angle)
		var n := _skin_normal(z, angle)
		var tangent := (_skin(z + 0.6, angle) - root).normalized()
		var direction := tangent + Vector3(0.065, slope, 0.0)
		var bend := lerpf(-1.4, 1.4, _rand(i * 11 + 6))
		var color := fellfarbe(root)
		var tip_color := _shade(color, lerpf(0.94, 1.105, _rand(i * 11 + 7)))

		for s: float in [-1.0, 1.0]:
			var mirror := Vector3(s, 1.0, 1.0)
			_tuft(
				k, root * mirror, n * mirror, direction * mirror,
				length_mm, width_mm, lift, bend * s, color, tip_color
			)


## Tiefe einer Kugelkappe vor ihrem Ursprung.
static func _cap_depth(radius: float, x: float, y: float) -> float:
	return sqrt(maxf(0.0, radius * radius - x * x - y * y))


## Mandelfoermiger Lidspalt. Die aeusseren Winkel steigen leicht an.
static func _aperture(angle: float, side: float) -> Vector2:
	var ca := cos(angle)
	var sa := sin(angle)
	var height := 11.6 if sa >= 0.0 else 10.2
	var x := ca * 16.4
	var y := height * sa * (1.0 - 0.22 * ca * ca)
	y += side * ca * 1.15
	return Vector2(x, y)


## Sichtbarer Teil des Augapfels, Iris, Pupille und anschliessende
## Orbitalhaut bilden ein zusammenhaengendes, konzentrisches Netz.
## Die Iris ist auf die Kugel gekruemmt und ersetzt deren Oberflaeche.
## Es gibt keine zweite, fast deckungsgleiche Flaeche unter der Iris.
static func _eye(k: MeshKit, side: float) -> void:
	const N := 28
	k.push(
		Vector3(side * 50.0, 26.0, -94.0) * MM,
		Vector3(0.0, -side * EYE_ANGLE, 0.0)
	)

	k.mat(PUPIL, 0.0, 0.14, 0.011)
	var center := k.vert(Vector3(0, 0, -EYE_R) * MM, Vector3.FORWARD)
	var previous := PackedInt32Array()

	for ring in 11:
		var current := PackedInt32Array()

		for j in N:
			var a := TAU * float(j) / float(N)
			var d := Vector2(cos(a), sin(a))
			var opening := _aperture(a, side)
			var xy := Vector2.ZERO
			var depth := 0.0
			var normal := Vector3.FORWARD
			var color := PUPIL
			var rough := 0.16
			var emission := 0.011

			match ring:
				0:
					xy = d * 3.8
				1:
					xy = d * 8.3
				2:
					xy = d * 8.6
					color = Color("9b5019")
					rough = 0.23
					emission = 0.02
				3:
					xy = d * 9.6
					var ray := 0.94 + 0.06 * sin(a * 13.0 + 0.45)
					color = _shade(AMBER, ray)
					rough = 0.21
					emission = 0.05
				4:
					# Laengs der Kugel bis kurz vor den Lidspalt.
					var iris_r := minf(13.3, opening.length() - 0.73)
					xy = d * maxf(9.75, iris_r)
					color = AMBER.lerp(Color("c77a25"), 0.33 + 0.12 * sin(a * 9.0))
					rough = 0.22
					emission = 0.03
				5:
					var edge_r := minf(14.1, opening.length() - 0.32)
					xy = d * maxf(9.95, edge_r)
					color = Color("673812")
					rough = 0.23
					emission = 0.035
				6:
					xy = opening
					color = Color("231b17")
					rough = 0.19
				7:
					# Dunkle, abgerundete Lidkante.
					xy = opening * 1.065
					depth = _cap_depth(21.3, xy.x, xy.y) + 0.25
					color = Color("251a16")
					rough = 0.62
				8:
					# Fleischiger Rand des Augenlids.
					xy = Vector2(
						18.8 * d.x,
						14.3 * d.y + side * d.x * 1.05
					)
					depth = _cap_depth(23.4, xy.x, xy.y)
					color = Color("38251b")
					rough = 0.95
				9:
					# Uebergang unter die Braue und in die Wange.
					xy = Vector2(
						21.0 * d.x,
						17.1 * d.y + side * d.x * 0.8
					)
					depth = _cap_depth(24.8, xy.x, xy.y)
					depth += 0.9 * maxf(d.y, 0.0)
					color = MASK
					rough = 0.95
				10:
					# Die aeussere Kante taucht in die Grundhaut ein.
					xy = Vector2(26.0 * d.x, 23.5 * d.y)
					depth = 2.0
					color = MASK
					rough = 0.95

			if ring <= 6:
				depth = _cap_depth(EYE_R, xy.x, xy.y)
				normal = Vector3(xy.x, xy.y, -depth).normalized()
			elif ring <= 8:
				normal = Vector3(xy.x * 0.88, xy.y * 0.88, -depth).normalized()
			else:
				normal = Vector3(xy.x * 0.60, xy.y * 0.60, -16.0).normalized()

			if ring >= 9:
				var yaw := deg_to_rad(-side * EYE_ANGLE)
				var local := Vector3(xy.x, xy.y, -depth)
				var world := Vector3(side * 50.0, 26.0, -94.0)
				world += Basis(Vector3.UP, yaw) * local
				var mix_weight := 0.54 if ring == 9 else 1.0
				color = color.lerp(fellfarbe(world), mix_weight)

			k.mat(color, 0.0, rough, emission)
			current.push_back(k.vert(Vector3(xy.x, xy.y, -depth) * MM, normal))

		for j in N:
			var next := (j + 1) % N
			if ring == 0:
				k.tri(center, current[j], current[next])
			else:
				k.quad(previous[j], current[j], current[next], previous[next])
		previous = current

	# Kleiner, in die Hornhaut eingelassener Reflex.
	var hx := -3.5
	var hy := 5.4
	var hz := -_cap_depth(EYE_R, hx, hy)
	k.mat(Color("fff7dc"), 0.0, 0.12, 0.78)
	k.push(Vector3(hx, hy, hz - 0.35) * MM)
	k.ellipsoid(Vector3(1.65, 1.85, 0.78) * MM, 6, 3)
	k.pop()

	k.pop()


## Geschlossenes Oberlid im lokalen Augenkoordinatensystem.
## Horizontale Breite und vertikaler Winkel werden getrennt parametrisiert.
## Beim Drehen um +75 Grad verschwindet die Unterkante unter der Braue.
static func _lid(k: MeshKit) -> void:
	const NX := 16
	const NY := 6

	var outer := PackedInt32Array()
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()

	for j in NY + 1:
		var v := float(j) / float(NY)
		for i in NX + 1:
			var u := float(i) / float(NX) * 2.0 - 1.0
			var x := 18.35 * u
			var r := sqrt(maxf(0.0, LID_R * LID_R - x * x))
			var taper := pow(maxf(0.0, 1.0 - u * u), 0.56)
			var bottom := deg_to_rad(-9.0 - 23.5 * taper)
			var top := deg_to_rad(13.0 + 35.0 * taper)
			var a := lerpf(bottom, top, v)
			var p := Vector3(x, r * sin(a), -r * cos(a))
			var n := p.normalized()
			var color := MASK.lerp(Color("66402a"), 0.47 * v)
			color = color.lerp(Color("291b16"), 1.0 - smoothstep(0.0, 0.20, v))
			color = _shade(color, 1.0 + 0.037 * cos(u * 23.0 + v * 1.8))
			_fur(k, color)
			outer.push_back(k.vert(p * MM, n))
			positions.push_back(p)
			normals.push_back(n)

	for j in NY:
		for i in NX:
			var a := j * (NX + 1) + i
			k.quad(outer[a], outer[a + 1], outer[a + NX + 2], outer[a + NX + 1])

	var boundary := PackedInt32Array()
	for i in NX:
		boundary.push_back(i)
	for j in NY:
		boundary.push_back(j * (NX + 1) + NX)
	for i in NX:
		boundary.push_back(NY * (NX + 1) + NX - i)
	for j in NY:
		boundary.push_back((NY - j) * (NX + 1))

	# Ein Millimeter zurueckgebogener Saum.
	_fur(k, Color("2d1f18"))
	for i in boundary.size():
		var a := boundary[i]
		var b := boundary[(i + 1) % boundary.size()]
		var pa := positions[a]
		var pb := positions[b]
		var na := normals[a]
		var nb := normals[b]
		var edge_n := (pb - pa).cross((na + nb).normalized()).normalized()
		var va := k.vert(pa * MM, edge_n)
		var vb := k.vert(pb * MM, edge_n)
		var vc := k.vert((pb - nb * 1.0) * MM, edge_n)
		var vd := k.vert((pa - na * 1.0) * MM, edge_n)
		k.quad(va, vb, vc, vd)


## Ohrmuschel aus einem durchgehenden Querschnitt.
## Erste Haelfte von der Rueckseite zum Rand, zweite zur Innenmulde.
static func _ear(k: MeshKit, side: float) -> void:
	const N := 24
	var profile := PackedVector2Array([
		Vector2(0.21, 14.2),
		Vector2(0.45, 12.9),
		Vector2(0.69, 10.0),
		Vector2(0.87, 6.0),
		Vector2(0.975, 1.0),
		Vector2(1.0, -4.5),
		Vector2(0.973, -9.0),
		Vector2(0.902, -12.5),
		Vector2(0.816, -13.1),
		Vector2(0.751, -10.7),
		Vector2(0.682, -6.0),
		Vector2(0.567, -1.3),
		Vector2(0.412, 2.0),
		Vector2(0.246, 3.8),
		Vector2(0.115, 4.5)
	])

	var palette := PackedColorArray([
		Color("493023"),
		Color("4c3021"),
		Color("533522"),
		Color("5a3825"),
		Color("69452c"),
		Color("926744"),
		Color("c4a27b"),
		Color("e2c79e"),
		Color("ecd7b2"),
		Color("e6cfa6"),
		Color("d7b78e"),
		Color("c5a17b"),
		Color("ae8566"),
		Color("936c55"),
		Color("855e4c")
	])

	k.push(Vector3.ZERO, Vector3(0, -side * 18.0, 0))

	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	points.push_back(Vector3(0, 25, 14.8) * MM)
	colors.push_back(Color("482d20"))

	for ring in profile.size():
		var section := profile[ring]
		for i in N:
			var a := TAU * float(i) / float(N)
			var p := _ear_point(section.x, section.y, a, side)
			var tone := 1.0 + 0.042 * sin(a * 11.0 + section.x * 2.3)
			var c := _shade(palette[ring], tone)
			var root_dark := 1.0 - smoothstep(-6.0, 16.0, p.y)
			c = c.lerp(DARK, root_dark * 0.43)
			points.push_back(p * MM)
			colors.push_back(c)

	for i in N:
		_idx(indices, 0, 1 + (i + 1) % N, 1 + i)

	for ring in range(profile.size() - 1):
		var first := 1 + ring * N
		_join(indices, first, first + N, N)

	var center := points.size()
	points.push_back(Vector3(0, 25, 4.8) * MM)
	colors.push_back(Color("805b49"))

	var last := 1 + (profile.size() - 1) * N
	for i in N:
		_idx(indices, last + i, last + (i + 1) % N, center)

	_fur(k, DARK)
	k.raw(points, indices, 80.0, colors)

	# Kurze Bueschel am inneren Rand und in der unteren Ohrfalte.
	for i in 34:
		var a := TAU * (float(i) + 0.9 * _rand(2300 + i)) / 34.0
		var r := 0.72 + 0.17 * _rand(2400 + i)
		var root := _ear_point(r, -11.2, a, side)
		var radial := Vector3(cos(a), sin(a), 0.0)
		var n := (-radial * 0.48 + Vector3.FORWARD).normalized()
		var direction := -radial + Vector3(0, 0.25, 0.55)
		var color := CREAM.lerp(Color("d3b38b"), _rand(2500 + i) * 0.65)
		_tuft(
			k, root, n, direction,
			7.0 + 9.0 * _rand(2600 + i),
			0.7 + 0.5 * _rand(2700 + i),
			0.16, side * (_rand(2800 + i) - 0.5) * 6.0,
			color, _shade(color, 1.07)
		)

	k.pop()


static func _ear_point(
	radius: float, depth: float, angle: float, side: float
) -> Vector3:
	var ca := cos(angle)
	var sa := sin(angle)
	var top := maxf(sa, 0.0)
	var bottom := maxf(-sa, 0.0)
	var width := 35.0 * (1.0 - 0.105 * top + 0.055 * bottom)
	var x := width * ca * radius
	var y := 25.0 + (42.0 + 1.5 * bottom) * sa * radius
	x += side * 2.2 * top * radius
	var z := depth + 2.8 * top * radius
	z -= 1.8 * bottom * radius
	z += side * 1.3 * ca * radius
	return Vector3(x, y, z)


## Nasenleder mit breiter Oberkante, schmalerer Unterseite und
## modellierten Einziehungen an Nasenloechern und Mittelnaht.
static func _nose(k: MeshKit) -> void:
	const N := 20
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	points.push_back(Vector3(0, -12, -176.5) * MM)
	colors.push_back(NOSE)

	for ring in range(1, 8):
		var f := PI * float(ring) / 8.0
		var rr := sin(f)

		for i in N:
			var a := TAU * float(i) / float(N)
			var ca := cos(a)
			var sa := sin(a)
			var x := 14.6 * rr * ca * (1.0 + 0.18 * sa)
			var y := -12.0 + 10.3 * rr * sa
			var z := -186.25 + 9.75 * cos(f)
			var front := smoothstep(0.0, 0.88, -cos(f))
			var nostril := _g2(absf(x), y, 7.2, -11.0, 3.2, 2.4)
			var cleft := _g(x, 0.0, 1.8) * _g(y, -15.0, 6.5)
			z += front * (1.8 * nostril + 0.72 * cleft)
			var c := NOSE.lerp(Color("0b0a0b"), front * nostril)
			c = c.lerp(Color("100e0e"), front * cleft * 0.55)
			points.push_back(Vector3(x, y, z) * MM)
			colors.push_back(c)

	for i in N:
		_idx(indices, 0, 1 + (i + 1) % N, 1 + i)
	for ring in 6:
		var first := 1 + ring * N
		_join(indices, first, first + N, N)

	var tip := points.size()
	points.push_back(Vector3(0, -12, -196) * MM)
	colors.push_back(NOSE)
	var last := 1 + 6 * N
	for i in N:
		_idx(indices, last + i, last + (i + 1) % N, tip)

	k.mat(NOSE, 0.0, 0.3, 0.011)
	k.raw(points, indices, 80.0, colors)

	# Dunkler Grund der beiden seitlich geoeffneten Nasenloecher.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("080708"), 0.0, 0.68, 0.011)
		k.push(
			Vector3(s * 7.15, -11.0, -194.25) * MM,
			Vector3(0.0, -s * 21.0, s * 16.0)
		)
		k.ellipsoid(Vector3(3.05, 1.65, 0.83) * MM, 8, 4)
		k.pop()

	k.mat(Color("100e0f"), 0.0, 0.49, 0.011)
	k.tube(PackedVector3Array([
		Vector3(0, -12.0, -195.92) * MM,
		Vector3(0, -15.3, -195.53) * MM,
		Vector3(0, -18.3, -193.72) * MM,
		Vector3(0, -21.0, -190.65) * MM
	]), 0.00043, 4, false)


## Sucht den seitlichen Hautpunkt bei einer vorgegebenen Hoehe.
## Auf der unteren Haelfte ist Y monoton zum Ringwinkel.
static func _skin_at_height(z: float, wanted_y: float) -> Vector3:
	var section := _profile(z)
	var target := clampf(wanted_y, section.z + 0.15, section.y - 0.15)
	var lo := -PI * 0.5
	var hi := PI * 0.5
	for i in 12:
		var mid := (lo + hi) * 0.5
		var p := _skin(z, mid)
		if p.y < target:
			lo = mid
		else:
			hi = mid
	return _skin(z, (lo + hi) * 0.5)


static func _mouth(k: MeshKit) -> void:
	var right := PackedVector3Array()

	for z: float in [
		-133.0, -138.0, -144.0, -150.0, -156.0, -162.0,
		-168.0, -173.0, -177.0, -181.0, -184.0, -186.0,
		-187.0
	]:
		var p := _skin_at_height(z, _lip_height(z))
		p.x += 0.28
		p.z -= 0.18
		right.push_back(p * MM)

	var line := PackedVector3Array()
	var radii := PackedFloat32Array()

	for i in right.size():
		var p := right[i]
		p.x = -p.x
		line.push_back(p)
		radii.push_back(lerpf(0.00030, 0.00089, smoothstep(0.0, 4.0, float(i))))

	line.push_back(Vector3(0, -37.5, -188.25) * MM)
	radii.push_back(0.00076)

	for j in right.size():
		var i := right.size() - 1 - j
		line.push_back(right[i])
		radii.push_back(lerpf(0.00030, 0.00089, smoothstep(0.0, 4.0, float(i))))

	k.mat(Color("3a261e"), 0.0, 0.82, 0.011)
	k.tube(line, 0.00085, 4, false, radii)


static func _whiskers(k: MeshKit) -> void:
	k.mat(Color("e5d6b9"), 0.0, 0.73, 0.011)

	for s: float in [-1.0, 1.0]:
		for i in 6:
			var row := i % 3
			var column := 0 if i < 3 else 1
			var z := -171.0 + 11.0 * column + 2.1 * row
			var y := -19.0 - 6.3 * row - 2.6 * column
			var root := _skin_at_height(z, y)
			root.x -= 0.48

			var length_mm := 88.0 + 12.0 * column + 6.0 * _rand(3100 + i)
			var spread := 17.0 - 13.5 * row - 5.3 * column
			var sweep := 30.0 + 16.0 * column + 4.0 * row

			var path := PackedVector3Array()
			var radii := PackedFloat32Array()
			for j in 6:
				var t := float(j) / 5.0
				var p := root
				p.x += length_mm * (1.13 * t - 0.13 * t * t)
				p.y += spread * t + 5.3 * sin(PI * t) - 3.6 * t * t
				p.z += sweep * t * t - 5.2 * sin(PI * t)
				p.x *= s
				path.push_back(p * MM)
				radii.push_back(lerpf(0.0008, 0.0002, t))
			k.tube(path, 0.0008, 4, false, radii)


static func _radio(k: MeshKit) -> void:
	k.mat(ORANGE, 0.1, 0.45)
	k.push(Vector3(0, 0.009, 0.038), Vector3(90, 0, 0), Vector3(0.925, 1.0, 0.83))
	k.torus(0.1015, 0.007, 32, 6)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(UNDER, 0.2, 0.5)
		k.push_dir(Vector3(s * 0.095, -0.008, 0.038), Vector3.RIGHT * s)
		k.cyl(0.023, 0.018, 18, 0.0035)
		k.pop()

		k.mat(GLOW, 0.0, 0.3, 0.9)
		k.push_dir(Vector3(s * 0.1049, -0.008, 0.038), Vector3.RIGHT * s)
		k.cyl(0.0058, 0.0026, 8, 0.0008)
		k.pop()

	var arm := MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.099, -0.018, 0.029),
		Vector3(-0.104, -0.035, -0.020),
		Vector3(-0.096, -0.052, -0.070),
		Vector3(-0.076, -0.059, -0.108),
		Vector3(-0.055, -0.055, -0.139)
	]), 2)

	k.mat(UNDER, 0.15, 0.57)
	k.tube(arm, 0.00225, 6, true)
	k.push_dir(arm[arm.size() - 1], Vector3(0.58, 0.12, -0.81))
	k.cyl(0.0044, 0.012, 8, 0.0018)
	k.pop()


static func _head(k: MeshKit) -> void:
	_skull(k)
	_coat(k)
	for s: float in [-1.0, 1.0]:
		_eye(k, s)
	_nose(k)
	_mouth(k)
	_whiskers(k)
	_radio(k)

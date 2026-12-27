extends RefCounted
## models/figur_jung.gd
## PIP – ein junger Wuestenfuchs im Bergungsanzug.
## Alle Modellmasse in Millimetern, alle Spielmasse in Metern.
## +Y oben, -Z vorne, +X rechts.

const MM := 0.001

# Fell
const SAND := Color("dba568")
const HONEY := Color("c4874d")
const LIGHT := Color("f5d6a0")
const MILK := Color("fff0d2")
const CINNAMON := Color("995939")
const SOCK := Color("694337")
const EAR_DARK := Color("875045")
const EAR_PINK := Color("d99583")
const EAR_ROSE := Color("efb49c")

# Gesicht und Pfoten
const NOSE := Color("302328")
const MOUTH := Color("492c29")
const PAD := Color("774b4a")
const IRIS := Color("70401f")
const GOLD := Color("d9973e")
const PUPIL := Color("170f15")
const GLINT := Color("fff9e8")
const CLAW := Color("bba28a")

# Bergungsanzug
const CANVAS := Color("e1ded0")
const SEAM := Color("b3b6ad")
const PETROL := Color("286467")
const DEEP := Color("173a43")
const RUBBER := Color("26313b")
const ORANGE := Color("ed7939")
const APRICOT := Color("ffb563")
const STEEL := Color("95a6aa")
const TITAN := Color("526370")
const BLACK := Color("151e25")
const ICE := Color("94e6dc")

const CHEST_R := 132.0
const HIP_R := 120.0
const UPPER_ARM := 168.0
const LOWER_ARM := 177.0
const UPPER_LEG := 187.0
const LOWER_LEG := 191.0

const EYE := Vector3(66, 4, -101)
const EAR := Vector3(79, 82, 9)
const EYE_ANGLE := 25.0
const JET := Vector3(76, 144, 189)
const CUT := Vector3(65, -219, -13)


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"chest", "waist", "pelvis", "neck", "head",
		"ear_l", "ear_r", "lid",
		"arm_l", "arm_r",
		"forearm_l", "forearm_r",
		"hand_l", "hand_r",
		"griff_l", "griff_r",
		"thigh_l", "thigh_r",
		"shin_l", "shin_r",
		"foot_l", "foot_r",
		"beuge_arm", "beuge_knie"
	])


static func bau() -> Dictionary:
	return {
		"name": "Pip",
		"kg": 9.6,
		"abstand": 0.375,
		"brust": [0.132, 0.350],
		"becken": [0.120, 0.270],
		"schulter": Vector3(0.125, -0.013, -0.097),
		"huefte": Vector3(0.108, -0.010, 0.017),
		"arm": [0.168, 0.177],
		"bein": [0.187, 0.191],
		"dick": [0.044, 0.051],
		"sohle": [0.039, 0.043],
		"hals": Vector3(0.0, 0.036, -0.148),
		"kopf": 0.110,
		"kopf_r": 0.140,
		"schnauze": 0.283,
		"ohr": EAR * MM,
		"ohr_kippen": 23.0,
		"auge": EYE * MM,
		"auge_dreh": EYE_ANGLE,
		"lid_auf": 118.0,
		"schwanz": {
			"an": Vector3(0.0, 0.017, 0.119),
			"laenge": 0.395,
			"dicke": [
				0.031, 0.043, 0.054, 0.060,
				0.059, 0.048, 0.032, 0.010
			],
			"farben": [HONEY, LIGHT, CINNAMON],
			"haar": 0.022
		},
		"duese": JET * MM,
		"schneider": CUT * MM,
		"wesen": {
			"greiffeld": 0.8,
			"tempo": 1.14,
			"kraft": 0.68,
			"haftung": 1.16,
			"wendig": 1.36,
			"gehoer": 9.0
		}
	}


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var s := 1.0 if id.ends_with("_r") else -1.0

	# Die gemeinsame Skalierung laesst die Gelenkurspruenge unberuehrt.
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * MM)

	match id:
		"chest":
			_chest(k)
		"waist":
			_waist(k)
		"pelvis":
			_pelvis(k)
		"neck":
			_neck(k)
		"head":
			_head(k)
		"ear_l", "ear_r":
			_ear(k, s)
		"lid":
			_lid(k)
		"arm_l", "arm_r":
			_upper(k, s, false)
		"forearm_l", "forearm_r":
			_lower(k, s, false)
			if s > 0.0:
				_cutter(k)
		"thigh_l", "thigh_r":
			_upper(k, s, true)
		"shin_l", "shin_r":
			_lower(k, s, true)
		"hand_l", "hand_r":
			_paw(k, s, false, false)
		"griff_l", "griff_r":
			_paw(k, s, false, true)
		"foot_l", "foot_r":
			_paw(k, s, true, false)
		"beuge_arm":
			_joint(k, false)
		"beuge_knie":
			_joint(k, true)
		_:
			push_error("Unbekanntes Teil von Pip: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkzeuge
# ---------------------------------------------------------------------------

static func _fur(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.95, 0.011)


static func _cloth(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.85)


static func _metal(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.64, 0.36)


static func _soft(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.68)


static func _oval(
	k: MeshKit, p: Vector3, r: Vector3,
	sides: int = 12, rings: int = 7,
	rot: Vector3 = Vector3.ZERO
) -> void:
	k.push(p, rot)
	k.ellipsoid(r, sides, rings)
	k.pop()


static func _box(
	k: MeshKit, p: Vector3, size: Vector3,
	b: float = 2.0, rot: Vector3 = Vector3.ZERO
) -> void:
	k.push(p, rot)
	k.box(size, b)
	k.pop()


static func _cyl(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, rt: float = -1.0,
	n: int = 12, bevel: float = 1.0
) -> void:
	var axis := b - a
	k.push_dir((a + b) * 0.5, axis.normalized())
	k.cyl(r, axis.length(), n, bevel, rt)
	k.pop()


static func _band_z(
	k: MeshKit, z: float, rx: float, ry: float,
	width: float, cy: float = 0.0
) -> void:
	k.push(
		Vector3(0, cy, z),
		Vector3(90, 0, 0),
		Vector3(rx / ry, 1, 1)
	)
	# feiner als die Flaeche darunter und klar darueber, sonst schneiden sich beide im Zickzack
	k.cyl(ry + 3.5, width, 48, minf(2.0, width * 0.2))
	k.pop()


static func _band_y(
	k: MeshKit, y: float, rx: float,
	rz: float, width: float
) -> void:
	k.push(Vector3(0, y, 0), Vector3.ZERO, Vector3(rx / rz, 1, 1))
	k.cyl(rz + 2.2, width, 36, minf(1.7, width * 0.2))
	k.pop()


static func _line(
	k: MeshKit, points: PackedVector3Array,
	r: float, sides: int = 6
) -> void:
	k.tube(points, r, sides, true)


# Ein geschlossener Koerper aus elliptischen Querschnitten.
# Vector4 = Z, Radius X, Radius Y, Hoehe der Querschnittsmitte.
# Die beiden Enden werden mit eigenen Flaechennormalen geschlossen.
static func _loft(
	k: MeshKit, profile: Array[Vector4],
	n: int = 20, cheek: float = 0.0
) -> void:
	n = maxi(n, 36) if cheek == 0.0 else n
	var rows: Array[PackedInt32Array] = []

	for j in range(profile.size()):
		var p: Vector4 = profile[j]
		var prev: Vector4 = profile[maxi(0, j - 1)]
		var next: Vector4 = profile[mini(profile.size() - 1, j + 1)]
		var row := PackedInt32Array()

		for i in range(n):
			var a := TAU * float(i) / float(n)
			var ca := cos(a)
			var sa := sin(a)
			var bulge := 1.0 + cheek * maxf(0.0, -sa)
			var pos := Vector3(
				p.y * ca * bulge,
				p.w + p.z * sa,
				p.x
			)
			var tangent := Vector3(
				-p.y * sa * bulge,
				p.z * ca,
				0
			)
			if sa < 0.0:
				tangent.x -= p.y * cheek * ca * ca

			var along := Vector3(
				(next.y - prev.y) * ca * bulge,
				next.w - prev.w + (next.z - prev.z) * sa,
				next.x - prev.x
			)
			var normal := tangent.cross(along).normalized()
			row.append(k.vert(pos, normal))

		rows.append(row)

	for j in range(rows.size() - 1):
		var a: PackedInt32Array = rows[j]
		var b: PackedInt32Array = rows[j + 1]
		for i in range(n):
			var q := (i + 1) % n
			k.quad(a[i], b[i], b[q], a[q])

	for end in range(2):
		var j := 0 if end == 0 else profile.size() - 1
		var p: Vector4 = profile[j]
		var normal := Vector3.FORWARD if end == 0 else Vector3.BACK
		var center := k.vert(Vector3(0, p.w, p.x), normal)
		var rim := PackedInt32Array()

		for i in range(n):
			var a := TAU * float(i) / float(n)
			var sa := sin(a)
			rim.append(k.vert(Vector3(
				p.y * cos(a) * (1.0 + cheek * maxf(0.0, -sa)),
				p.w + p.z * sa,
				p.x
			), normal))

		for i in range(n):
			var q := (i + 1) % n
			if end == 0:
				k.tri(center, rim[i], rim[q])
			else:
				k.tri(center, rim[q], rim[i])


# ---------------------------------------------------------------------------
# Kopf
# ---------------------------------------------------------------------------

static func _head(k: MeshKit) -> void:
	# Sehr kurze Nase, breite Jochbeine, viel Stirn und Hinterkopf.
	var skull: Array[Vector4] = [
		Vector4(-145, 17, 15, -29),
		Vector4(-135, 38, 29, -23),
		Vector4(-120, 67, 53, -11),
		Vector4(-105, 94, 76, -2),
		Vector4(-84, 116, 94, 3),
		Vector4(-57, 134, 108, 6),
		Vector4(-24, 143, 116, 7),
		Vector4(9, 144, 119, 8),
		Vector4(39, 135, 112, 8),
		Vector4(66, 116, 95, 5),
		Vector4(87, 88, 72, 0),
		Vector4(102, 52, 48, -3),
		Vector4(109, 13, 13, -5)
	]
	_fur(k, SAND)
	_loft(k, skull, 32, 0.065)

	# Der helle Unterkiefer verschwindet seitlich im Backenpelz.
	_fur(k, MILK)
	_oval(k, Vector3(0, -57, -84), Vector3(85, 43, 62), 20, 10)
	_oval(k, Vector3(0, -52, -129), Vector3(43, 25, 28), 16, 8)

	for s: float in [-1.0, 1.0]:
		# Ausladende, etwas nach hinten gekaemmte Wangen.
		_fur(k, LIGHT)
		_oval(
			k, Vector3(s * 91, -37, -51),
			Vector3(54, 43, 59), 16, 9,
			Vector3(-9, -s * 19, s * 10)
		)
		_fur(k, MILK)
		_oval(
			k, Vector3(s * 79, -47, -83),
			Vector3(46, 31, 44), 16, 8,
			Vector3(-7, -s * 22, s * 12)
		)

		# Kleine dunkle Traenenspur vom Augenwinkel zur Wange.
		_fur(k, CINNAMON)
		_oval(
			k, Vector3(s * 85, -18, -101),
			Vector3(10, 25, 8), 12, 7,
			Vector3(-15, -s * 24, s * 24)
		)

		_eye(k, s)

		# Helle, aufmerksame Brauen.
		_fur(k, LIGHT)
		_oval(
			k, Vector3(s * 62, 42, -97),
			Vector3(31, 11, 12), 14, 7,
			Vector3(-13, -s * 24, s * 9)
		)

		# Zwei weiche Schnurrhaarkissen statt langer Hundeschnauze.
		_fur(k, MILK)
		_oval(
			k, Vector3(s * 22, -36, -139),
			Vector3(27, 21, 22), 16, 8
		)

		_soft(k, CINNAMON)
		for j in range(3):
			var x := 25.0 + 7.0 * float(j)
			var y := -32.0 - 4.0 * float(j % 2)
			var z := -160.0 + 2.2 * float(j)
			_oval(k, Vector3(s * x, y, z), Vector3(1.65, 1.45, 1.2), 6, 4)

		# Kurze, leicht nach unten gebogene Schnurrhaare.
		_soft(k, LIGHT)
		for j in range(2):
			var h := float(j) * 8.0
			k.tube(
				PackedVector3Array([
					Vector3(s * 36, -34 - h, -151),
					Vector3(s * 64, -32 - h, -153),
					Vector3(s * 91, -31 - h * 1.3, -146),
					Vector3(s * 113, -36 - h * 1.7, -131)
				]),
				0.85, 5, true,
				PackedFloat32Array([0.95, 0.77, 0.48, 0.15])
			)

	# Nasenruecken und feuchte, dreieckig abgerundete Nase.
	_fur(k, HONEY)
	_oval(k, Vector3(0, -13, -131), Vector3(24, 21, 25), 16, 8)

	k.mat(NOSE, 0.0, 0.23)
	_oval(k, Vector3(0, -23, -160), Vector3(18, 12, 13), 18, 9)
	_oval(k, Vector3(0, -29, -161), Vector3(12, 9, 10), 12, 7)

	for s: float in [-1.0, 1.0]:
		k.mat(PUPIL, 0.0, 0.38)
		_oval(
			k, Vector3(s * 9, -24, -170),
			Vector3(4, 2.8, 2), 8, 5,
			Vector3(0, -s * 18, s * 14)
		)

	_soft(k, MOUTH)
	_line(k, PackedVector3Array([
		Vector3(0, -31, -165),
		Vector3(0, -40, -162),
		Vector3(0, -48, -158)
	]), 1.5)

	for s: float in [-1.0, 1.0]:
		_line(k, PackedVector3Array([
			Vector3(0, -48, -158),
			Vector3(s * 10, -52, -156),
			Vector3(s * 20, -52, -153),
			Vector3(s * 30, -48, -149)
		]), 1.45)

	# Drei ungebuerstete Stirnbueschel.
	_fur(k, HONEY)
	_oval(
		k, Vector3(-13, 115, -12),
		Vector3(15, 23, 24), 12, 7,
		Vector3(-22, 0, 19)
	)
	_fur(k, LIGHT)
	_oval(
		k, Vector3(3, 119, -19),
		Vector3(12, 24, 22), 12, 7,
		Vector3(-28, 0, 8)
	)
	_fur(k, SAND)
	_oval(
		k, Vector3(18, 113, -15),
		Vector3(13, 19, 21), 12, 7,
		Vector3(-22, 0, -13)
	)


static func _eye(k: MeshKit, s: float) -> void:
	var pos := Vector3(s * EYE.x, EYE.y, EYE.z)
	k.push(pos, Vector3(0, -s * EYE_ANGLE, 0))

	# Dunkler Fellsaum um das grosse Jungtierauge.
	_fur(k, SOCK)
	_oval(k, Vector3(0, 1, 5), Vector3(31, 33, 23), 18, 10)

	k.mat(IRIS, 0.0, 0.17)
	_oval(k, Vector3.ZERO, Vector3(26, 27, 25), 20, 12)

	# Der Bernstein bleibt besonders am unteren Rand sichtbar.
	k.mat(GOLD, 0.0, 0.22)
	_oval(k, Vector3(0, -1, -14), Vector3(21, 22, 12), 18, 9)

	k.mat(PUPIL, 0.0, 0.12)
	_oval(k, Vector3(-s * 2, 2, -20), Vector3(17, 19, 8), 18, 10)

	k.mat(GLINT, 0.0, 0.14)
	_oval(k, Vector3(-7, 11, -26), Vector3(5, 5, 2.6), 10, 6)
	_oval(k, Vector3(7, -7, -27), Vector3(2.0, 2.0, 1.2), 8, 5)

	k.pop()


static func _lid(k: MeshKit) -> void:
	# Vorderes Kugelsegment. Ursprung und Drehpunkt sind die Augenmitte.
	_fur(k, HONEY)
	var rows: Array[PackedInt32Array] = []
	var n := 20
	var count := 8

	for j in range(count + 1):
		var lat := lerpf(-PI * 0.49, PI * 0.49, float(j) / float(count))
		var row := PackedInt32Array()
		for i in range(n + 1):
			var lon := lerpf(-PI * 0.51, PI * 0.51, float(i) / float(n))
			var normal := Vector3(
				sin(lon) * cos(lat),
				sin(lat),
				-cos(lon) * cos(lat)
			)
			var p := normal * Vector3(29.5, 30.0, 31.0)
			row.append(k.vert(p, normal))
		rows.append(row)

	for j in range(count):
		var a: PackedInt32Array = rows[j]
		var b: PackedInt32Array = rows[j + 1]
		for i in range(n):
			k.quad(a[i], a[i + 1], b[i + 1], b[i])

	_soft(k, MOUTH)
	var seam := PackedVector3Array()
	for i in range(13):
		var a := lerpf(-1.26, 1.26, float(i) / 12.0)
		seam.append(Vector3(
			29.8 * sin(a),
			-4.0 + 4.5 * sin(a) * sin(a),
			-31.4 * cos(a)
		))
	_line(k, seam, 1.8)


# ---------------------------------------------------------------------------
# Ohren
# ---------------------------------------------------------------------------

static func _ear(k: MeshKit, s: float) -> void:
	# Ein Fennekohr ist eine tiefe Schale mit aufgerolltem Rand.
	# Seine Laengsachse ist +Y, die Oeffnung schaut nach -Z.
	# Vector4 = Hoehe, halbe Breite, Tiefe, seitliche Verschiebung.
	var shape: Array[Vector4] = [
		Vector4(-19, 24, 18, -3),
		Vector4(0, 35, 24, 0),
		Vector4(25, 48, 29, 4),
		Vector4(57, 57, 32, 9),
		Vector4(91, 60, 33, 14),
		Vector4(122, 56, 30, 18),
		Vector4(151, 46, 25, 21),
		Vector4(176, 34, 20, 23),
		Vector4(195, 21, 14, 24),
		Vector4(207, 11, 9, 24),
		Vector4(212, 3, 4, 23)
	]

	# Die Schale wird aus einer Vorder- und einer Rueckseite aufgebaut.
	var n := 14
	var front: Array[PackedInt32Array] = []
	var back: Array[PackedInt32Array] = []

	for j in range(shape.size()):
		var p: Vector4 = shape[j]
		var v := float(j) / float(shape.size() - 1)
		var f := PackedInt32Array()
		var b := PackedInt32Array()

		for i in range(n + 1):
			var u := 2.0 * float(i) / float(n) - 1.0
			var x := s * p.w + u * p.y
			var y := p.x
			var sweep := 17.0 * v * v
			var hollow := 1.0 - u * u
			var zf := sweep - p.z * 0.88 + hollow * p.z * 0.88
			var zb := sweep - p.z * 0.88 + hollow * p.z * 1.69 + 3.0
			var edge := absf(u)

			if j <= 1 or j >= shape.size() - 2 or edge > 0.83:
				_fur(k, LIGHT)
			elif edge > 0.67:
				_fur(k, EAR_ROSE)
			elif v < 0.33:
				_soft(k, EAR_DARK)
			else:
				_soft(k, EAR_PINK)

			var nf := Vector3(
				-1.76 * u * p.z / p.y,
				0.09, -1
			).normalized()
			f.append(k.vert(Vector3(x, y, zf), nf))

			_fur(k, HONEY if v > 0.78 else SAND)
			var nb := Vector3(
				3.38 * u * p.z / p.y,
				0.07, 1
			).normalized()
			b.append(k.vert(Vector3(x, y, zb), nb))

		front.append(f)
		back.append(b)

	for j in range(shape.size() - 1):
		var f0: PackedInt32Array = front[j]
		var f1: PackedInt32Array = front[j + 1]
		var b0: PackedInt32Array = back[j]
		var b1: PackedInt32Array = back[j + 1]

		for i in range(n):
			k.quad(f0[i], f0[i + 1], f1[i + 1], f1[i])
			k.quad(b0[i], b1[i], b1[i + 1], b0[i + 1])

		k.quad(f0[0], f1[0], b1[0], b0[0])
		k.quad(f0[n], b0[n], b1[n], f1[n])

	for end in range(2):
		var j := 0 if end == 0 else shape.size() - 1
		var f: PackedInt32Array = front[j]
		var b: PackedInt32Array = back[j]
		for i in range(n):
			if end == 0:
				k.quad(f[i], b[i], b[i + 1], f[i + 1])
			else:
				k.quad(f[i], f[i + 1], b[i + 1], b[i])

	# Der helle Flaum endet kurz vor der Ohrspitze.
	_fur(k, MILK)
	for edge: float in [-1.0, 1.0]:
		var points := PackedVector3Array()
		var radii := PackedFloat32Array()
		for j in range(shape.size()):
			var p: Vector4 = shape[j]
			var v := float(j) / float(shape.size() - 1)
			points.append(Vector3(
				s * p.w + edge * p.y,
				p.x,
				17.0 * v * v - p.z * 0.88
			))
			radii.append(2.0 + 5.0 * sin(PI * v))
		k.tube(points, 5.0, 7, true, radii)

	# Kleine weiche Falten am Ohrgrund.
	_fur(k, LIGHT)
	_oval(
		k, Vector3(s * 4, 15, -12),
		Vector3(22, 27, 14), 12, 7,
		Vector3(-17, 0, -s * 15)
	)
	_fur(k, MILK)
	_oval(
		k, Vector3(-s * 17, 31, -17),
		Vector3(10, 28, 9), 10, 6,
		Vector3(-8, 0, s * 18)
	)

	# Nur links: ein winziger orangefarbener Funkclip.
	if s < 0.0:
		_metal(k, TITAN)
		_box(k, Vector3(-46, 35, -22), Vector3(13, 24, 12), 3.0,
			Vector3(0, 0, 17))
		_soft(k, ORANGE)
		_box(k, Vector3(-47, 36, -29), Vector3(10, 17, 5), 1.5,
			Vector3(0, 0, 17))
		_soft(k, ICE)
		_oval(k, Vector3(-47, 39, -32), Vector3(2, 3, 1.5), 8, 4)


# ---------------------------------------------------------------------------
# Rumpf und Anzug
# ---------------------------------------------------------------------------

static func _neck(k: MeshKit) -> void:
	_fur(k, LIGHT)
	_oval(k, Vector3(0, 0, 0), Vector3(76, 73, 93), 18, 10)

	# Umschlag des petrolfarbenen Schalkragens.
	_cloth(k, DEEP)
	_band_z(k, 30, 83, 80, 31)
	_cloth(k, PETROL)
	_band_z(k, 16, 85, 82, 19)
	_cloth(k, APRICOT)
	_band_z(k, 7, 86, 83, 4)


static func _chest(k: MeshKit) -> void:
	var p: Array[Vector4] = [
		Vector4(-180, 51, 53, 24),
		Vector4(-163, 83, 81, 19),
		Vector4(-140, 110, 108, 12),
		Vector4(-105, 128, 125, 4),
		Vector4(-62, 139, 134, 0),
		Vector4(-15, 141, 136, -2),
		Vector4(35, 135, 131, -3),
		Vector4(76, 126, 124, -2),
		Vector4(112, 115, 115, 0),
		Vector4(142, 106, 105, 1),
		Vector4(160, 94, 94, 0)
	]
	_cloth(k, CANVAS)
	_loft(k, p, 24)

	# Bauchlatz mit kontrastierendem Saum.
	_cloth(k, PETROL)
	_oval(k, Vector3(0, -109, -16), Vector3(89, 32, 122), 18, 9)

	_cloth(k, DEEP)
	_band_z(k, 103, 120, 119, 27)
	_cloth(k, ORANGE)
	_band_z(k, 91, 123, 122, 5)
	_cloth(k, SEAM)
	_band_z(k, 118, 116, 114, 5)

	# Breiter, weicher Halsabschluss.
	_cloth(k, DEEP)
	_band_z(k, -148, 105, 102, 23, 15)
	_cloth(k, PETROL)
	_band_z(k, -159, 99, 97, 13, 18)
	_cloth(k, APRICOT)
	_band_z(k, -164, 96, 95, 4, 19)

	# Rueckenbruecke zwischen den beiden Treibstoffflaschen.
	_metal(k, TITAN)
	_box(k, Vector3(0, 126, 9), Vector3(152, 32, 166), 7.0)
	_soft(k, DEEP)
	_box(k, Vector3(0, 144, 8), Vector3(67, 19, 137), 5.0)
	_cloth(k, PETROL)
	_box(k, Vector3(0, 155, 2), Vector3(55, 10, 111), 3.0)

	# Griff zum Einfangen eines enteilten Jungfuchses.
	_metal(k, STEEL)
	_line(k, PackedVector3Array([
		Vector3(-22, 154, 28),
		Vector3(-22, 174, 28),
		Vector3(-15, 181, 28),
		Vector3(15, 181, 28),
		Vector3(22, 174, 28),
		Vector3(22, 154, 28)
	]), 4.5, 8)
	_soft(k, ORANGE)
	_cyl(k, Vector3(-15, 181, 28), Vector3(15, 181, 28), 5.8, -1, 10)

	for s: float in [-1.0, 1.0]:
		_tank(k, s)

		# Schulterpasse und Befestigung des Rucksacks.
		_cloth(k, PETROL)
		_oval(
			k, Vector3(s * 115, 33, -85),
			Vector3(29, 67, 67), 14, 8,
			Vector3(-11, 0, s * 13)
		)
		_cloth(k, DEEP)
		_line(k, PackedVector3Array([
			Vector3(s * 75, 120, -64),
			Vector3(s * 106, 93, -96),
			Vector3(s * 116, 54, -121),
			Vector3(s * 105, 12, -138)
		]), 9.0, 7)

		_metal(k, STEEL)
		_box(k, Vector3(s * 114, 56, -116),
			Vector3(19, 24, 15), 2.0, Vector3(-14, 0, s * 10))

	# Kleine Brusttasche mit einem aufgenaehten Stern.
	_cloth(k, DEEP)
	_box(k, Vector3(0, -137, -36), Vector3(78, 16, 79), 5.0)
	_cloth(k, PETROL)
	_box(k, Vector3(0, -146, -37), Vector3(70, 9, 69), 3.0)
	_cloth(k, APRICOT)
	_box(k, Vector3(0, -152, -37), Vector3(12, 3, 42), 1.0)
	_box(k, Vector3(0, -152, -37), Vector3(42, 3, 12), 1.0)


static func _tank(k: MeshKit, s: float) -> void:
	var x := s * JET.x
	var y := JET.y

	# Zwei kurze emaillierte Druckflaschen.
	_metal(k, STEEL)
	_cyl(k, Vector3(x, y, -72), Vector3(x, y, 103), 35, 35, 16, 3.0)
	_oval(k, Vector3(x, y, -72), Vector3(35, 35, 31), 16, 8)
	_oval(k, Vector3(x, y, 103), Vector3(35, 35, 24), 16, 8)

	_soft(k, CANVAS)
	_cyl(k, Vector3(x, y, -49), Vector3(x, y, 71), 35.8, -1, 16)

	for z: float in [-53.0, 77.0]:
		_soft(k, RUBBER)
		_cyl(k, Vector3(x, y, z - 6), Vector3(x, y, z + 6), 38, -1, 16)
		_metal(k, TITAN)
		_box(k, Vector3(x - s * 25, y - 25, z),
			Vector3(26, 22, 17), 3.0)

	_soft(k, ORANGE)
	_cyl(k, Vector3(x, y, 44), Vector3(x, y, 55), 36.5, -1, 16)

	# Schlauch zur vorderen Ventilkappe.
	_soft(k, RUBBER)
	_line(k, PackedVector3Array([
		Vector3(x, y, -99),
		Vector3(x, y, -112),
		Vector3(x - s * 12, y - 4, -123),
		Vector3(x - s * 33, y - 20, -124),
		Vector3(x - s * 40, y - 39, -112)
	]), 4.5, 7)

	# Enger Hals, dann eine nach +Z offene Glocke.
	_metal(k, TITAN)
	_cyl(k, Vector3(x, y, 117), Vector3(x, y, 142), 23, 17, 14)
	_metal(k, STEEL)
	_cyl(k, Vector3(x, y, 139), Vector3(x, y, 149), 21, -1, 14)
	_metal(k, TITAN)
	_cyl(k, Vector3(x, y, 146), Vector3(x, y, 185), 15, 31, 16)

	_metal(k, STEEL)
	_cyl(k, Vector3(x, y, 183), Vector3(x, y, 189), 32, -1, 16)
	_soft(k, BLACK)
	_cyl(k, Vector3(x, y, 188.5), Vector3(x, y, 189.4), 27, -1, 16, 0.2)
	_metal(k, DEEP)
	_cyl(k, Vector3(x, y, 189.3), Vector3(x, y, 189.7), 17, -1, 14, 0.1)
	_soft(k, BLACK)
	_cyl(k, Vector3(x, y, 189.6), Vector3(x, y, 190), 12, -1, 12, 0.1)


static func _waist(k: MeshKit) -> void:
	# Die kurze, weiche Ziehharmonika zwischen Brust und Hose.
	var p: Array[Vector4] = [
		Vector4(-104, 100, 99, 0),
		Vector4(-78, 108, 107, 0),
		Vector4(-46, 110, 109, -1),
		Vector4(-13, 111, 110, -3),
		Vector4(19, 110, 109, -3),
		Vector4(49, 108, 107, -2),
		Vector4(79, 105, 104, 0),
		Vector4(104, 99, 98, 0)
	]
	_cloth(k, DEEP)
	_loft(k, p, 20)

	for j in range(5):
		var z := -56.0 + float(j) * 28.0
		var r := 111.0 + 3.0 * cos(z * 0.025)
		_cloth(k, PETROL)
		_band_z(k, z, r, r - 1.0, 8.0, -2.0)


static func _pelvis(k: MeshKit) -> void:
	# Runder Hosenboden, etwas breiter als die Taille.
	var p: Array[Vector4] = [
		Vector4(-137, 87, 86, 1),
		Vector4(-113, 104, 102, 0),
		Vector4(-79, 117, 113, 0),
		Vector4(-40, 126, 119, -2),
		Vector4(2, 129, 123, -3),
		Vector4(42, 124, 120, -2),
		Vector4(77, 112, 105, 2),
		Vector4(103, 86, 84, 7),
		Vector4(122, 56, 54, 12),
		Vector4(132, 29, 29, 16)
	]
	_cloth(k, CANVAS)
	_loft(k, p, 22)

	_cloth(k, DEEP)
	_band_z(k, -84, 118, 115, 27)
	_cloth(k, ORANGE)
	_band_z(k, -71, 121, 117, 5)

	# Verstaerkter Sitz.
	_cloth(k, PETROL)
	_oval(k, Vector3(0, 74, 40), Vector3(98, 48, 72), 16, 8)

	# Elastische Oeffnung fuer den buschigen Schwanz.
	_cloth(k, DEEP)
	_band_z(k, 116, 59, 57, 23, 15)
	_cloth(k, PETROL)
	_band_z(k, 129, 51, 49, 10, 16)

	# Eine einzelne kleine Fundtasche auf dem Ruecken.
	_cloth(k, SEAM)
	_box(k, Vector3(-37, 115, -15), Vector3(64, 27, 77), 6.0,
		Vector3(0, 0, 13))
	_cloth(k, CANVAS)
	_box(k, Vector3(-39, 129, -29), Vector3(63, 12, 39), 4.0,
		Vector3(0, 0, 13))
	_soft(k, ORANGE)
	_box(k, Vector3(-40, 136, -11), Vector3(17, 7, 24), 2.0,
		Vector3(0, 0, 13))


# ---------------------------------------------------------------------------
# Glieder
# ---------------------------------------------------------------------------

static func _upper(k: MeshKit, s: float, leg: bool) -> void:
	var length := UPPER_LEG if leg else UPPER_ARM
	var r := 55.0 if leg else 46.0

	# Voller Oberschenkel, kurze, weiche Aermel.
	var p: Array[Vector4] = [
		Vector4(-r * 0.68, r * 0.43, r * 0.43, 0),
		Vector4(-r * 0.41, r * 0.83, r * 0.84, 0),
		Vector4(0, r * 1.04, r * 1.04, 0),
		Vector4(length * 0.22, r * 1.10, r * 1.08, 1),
		Vector4(length * 0.48, r * 1.04, r * 1.02, 2),
		Vector4(length * 0.72, r * 0.94, r * 0.95, 1),
		Vector4(length * 0.89, r * 0.86, r * 0.88, 0),
		Vector4(length, r * 0.74, r * 0.76, 0)
	]

	_cloth(k, CANVAS)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	_loft(k, p, 16)
	k.pop()

	_cloth(k, SEAM)
	_band_y(k, -length * 0.70, r * 0.98, r * 0.98, 5.0)
	_cloth(k, DEEP)
	_band_y(k, -length * 0.89, r * 0.90, r * 0.92, 23.0)

	# Dunkler Balg am Ende des Aermels.
	_cloth(k, RUBBER)
	_oval(k, Vector3(0, -length, 0), Vector3(r * 0.82, r * 0.83, r * 0.82))

	if leg:
		_cloth(k, PETROL)
		_oval(
			k, Vector3(s * r * 0.84, -67, 3),
			Vector3(15, 57, 35), 12, 7,
			Vector3(-6, 0, -s * 5)
		)
		_cloth(k, SEAM)
		_box(k, Vector3(s * r * 1.07, -58, 4),
			Vector3(8, 36, 32), 3.0)
	else:
		# Das kleine Schulterabzeichen zeigt zwei Sternchen.
		_cloth(k, PETROL)
		_oval(
			k, Vector3(s * r * 0.91, -45, 0),
			Vector3(12, 36, 32), 12, 7
		)
		_cloth(k, APRICOT)
		for j in range(2):
			var y := -37.0 - float(j) * 16.0
			_box(k, Vector3(s * 54, y, 0), Vector3(4, 5, 18), 1.0)
			_box(k, Vector3(s * 54, y, 0), Vector3(4, 13, 5), 1.0)


static func _lower(k: MeshKit, s: float, leg: bool) -> void:
	var length := LOWER_LEG if leg else LOWER_ARM
	var r := 46.0 if leg else 40.0

	var p: Array[Vector4] = [
		Vector4(-r * 0.52, r * 0.54, r * 0.59, 0),
		Vector4(0, r * 0.89, r * 0.91, 0),
		Vector4(length * 0.16, r * 1.06, r * 1.07, 2),
		Vector4(length * 0.37, r * 1.07, r * 1.04, 2),
		Vector4(length * 0.64, r * 0.96, r * 0.95, 0),
		Vector4(length * 0.84, r * 0.87, r * 0.86, 0),
		Vector4(length * 0.97, r * 0.79, r * 0.78, 0)
	]
	_cloth(k, CANVAS)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	_loft(k, p, 16)
	k.pop()

	_cloth(k, RUBBER)
	_oval(k, Vector3.ZERO, Vector3(r * 0.93, r * 0.91, r * 0.94))

	# Schmale, nach hinten liegende Schutzschale.
	_cloth(k, SEAM)
	_oval(
		k, Vector3(0, -length * 0.34, r * 0.84),
		Vector3(r * 0.73, length * 0.31, r * 0.26), 12, 7
	)

	_cloth(k, PETROL)
	_band_y(k, -length + 28, r * 0.92, r * 0.91, 26)
	_cloth(k, APRICOT)
	_band_y(k, -length + 20, r * 0.94, r * 0.93, 5)
	_cloth(k, DEEP)
	_band_y(k, -length + 9, r * 0.83, r * 0.83, 14)

	_fur(k, SOCK)
	_oval(k, Vector3(0, -length, 0),
		Vector3(r * 0.70, r * 0.69, r * 0.70))

	if not leg and s < 0.0:
		# Die linke Manschette traegt den kleinen Ortungsempfaenger.
		_metal(k, TITAN)
		_box(k, Vector3(-39, -86, -4), Vector3(18, 64, 42), 4.0)
		_soft(k, DEEP)
		_box(k, Vector3(-49, -86, -4), Vector3(6, 54, 34), 2.0)
		_soft(k, ICE)
		for j in range(3):
			_box(k, Vector3(-53, -72 - j * 12, -4),
				Vector3(2, 5, 22 - j * 4), 0.6)


static func _joint(k: MeshKit, leg: bool) -> void:
	var r := 43.0 if leg else 37.0
	_cloth(k, RUBBER)
	_oval(k, Vector3.ZERO, Vector3(r, r, r), 28, 14)
	_cloth(k, PETROL)
	_oval(k, Vector3(0, 0, r * 0.57),
		Vector3(r * 0.94, r * 0.91, r * 0.54), 28, 12)
	_cloth(k, SEAM)
	_oval(k, Vector3(0, 0, r * 0.89),
		Vector3(r * 0.76, r * 0.73, r * 0.28), 26, 10)


# ---------------------------------------------------------------------------
# Pfoten
# ---------------------------------------------------------------------------

static func _paw(k: MeshKit, s: float, foot: bool, grip: bool) -> void:
	var scale_x := 1.12 if foot else 1.0
	var scale_y := 43.0 / 39.0 if foot else 1.0
	var scale_z := 1.18 if foot else 1.0
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(scale_x, scale_y, scale_z))

	# Breite, noch etwas zu grosse Jungtierpfoten.
	_fur(k, SOCK)
	_oval(k, Vector3(0, -6, -13), Vector3(34, 28, 43), 14, 8)
	_oval(k, Vector3(0, 0, 8), Vector3(27, 27, 25), 12, 7)

	_fur(k, HONEY)
	_oval(k, Vector3(0, 11, -18), Vector3(30, 16, 34), 12, 7)

	# Der grosse Sohlenballen ist abgeflacht und leicht herzfoermig.
	k.mat(PAD, 0.0, 0.59)
	_oval(k, Vector3(0, -32, -13), Vector3(23, 7, 21), 12, 7)
	for side: float in [-1.0, 1.0]:
		_oval(k, Vector3(side * 13, -32, -23), Vector3(12, 6.5, 13), 10, 6)

	for i in range(4):
		var t := float(i) - 1.5
		var x := t * 15.0
		var outer := absf(t) > 1.0
		var reach := 49.0 if outer else 56.0
		var spread := t * 7.0
		var radius := 10.0 if outer else 11.0

		if grip:
			# Eingekruemmte Finger, die Spitzen zeigen zur Handflaeche.
			var a := Vector3(x * 0.85, -8, -33)
			var b := Vector3(x * 1.08, -21, -reach)
			var c := Vector3(x * 0.92, -46, -reach + 4)
			var d := Vector3(x * 0.77, -54, -reach + 22)

			_fur(k, SOCK)
			_cyl(k, a, b, radius, radius * 0.94, 9, 1.6)
			_oval(k, b, Vector3.ONE * radius, 10, 6)
			_cyl(k, b, c, radius * 0.94, radius * 0.85, 9, 1.5)
			_oval(k, c, Vector3.ONE * radius * 0.87, 10, 6)
			_cyl(k, c, d, radius * 0.84, radius * 0.67, 9, 1.2)
			_oval(k, d, Vector3.ONE * radius * 0.70, 9, 5)

			k.mat(PAD, 0.0, 0.60)
			_oval(k, d + Vector3(0, 4, 1), Vector3(6, 4, 7), 9, 5)
		else:
			_fur(k, SOCK)
			_oval(
				k, Vector3(x, -19, -reach),
				Vector3(radius, 16, 23), 12, 7,
				Vector3(-7, -spread, 0)
			)

			k.mat(PAD, 0.0, 0.56)
			_oval(
				k, Vector3(x + t * 1.5, -33, -reach - 5),
				Vector3(radius * 0.76, 6, 12), 10, 6,
				Vector3(0, -spread, 0)
			)

			k.mat(CLAW, 0.0, 0.44)
			_cyl(
				k,
				Vector3(x + t * 2.0, -20, -reach - 17),
				Vector3(x + t * 3.0, -24, -reach - 26),
				3.6, 0.75, 7, 0.4
			)

	# Beweglicher Innenfinger. Beim Greifen liegt er den Zehen gegenueber.
	_fur(k, SOCK)
	if grip:
		var root := Vector3(-s * 24, -6, -10)
		var mid := Vector3(-s * 39, -30, -20)
		var tip := Vector3(-s * 21, -51, -25)
		_cyl(k, root, mid, 13, 11, 10, 2.0)
		_oval(k, mid, Vector3(11, 12, 11), 10, 6)
		_cyl(k, mid, tip, 11, 9, 10, 1.5)
		_oval(k, tip, Vector3(10, 10, 10), 10, 6)
		k.mat(PAD, 0.0, 0.55)
		_oval(k, tip + Vector3(s * 5, 2, -2), Vector3(6, 7, 7), 9, 5)
	else:
		_oval(
			k, Vector3(-s * 30, -12, -24),
			Vector3(12, 15, 21), 12, 7,
			Vector3(-9, s * 29, 0)
		)
		k.mat(PAD, 0.0, 0.56)
		_oval(k, Vector3(-s * 34, -24, -29),
			Vector3(8, 5, 11), 9, 5)

	k.pop()


# ---------------------------------------------------------------------------
# Plasmaschneider
# ---------------------------------------------------------------------------

static func _cutter(k: MeshKit) -> void:
	# Zwei Halteschellen, damit das Geraet beim Greifen nicht mitdreht.
	for y: float in [-51.0, -124.0]:
		_metal(k, TITAN)
		_box(k, Vector3(40, y, -7), Vector3(28, 17, 44), 3.0)
		_soft(k, RUBBER)
		_box(k, Vector3(51, y, -9), Vector3(13, 22, 42), 2.5)

	_metal(k, TITAN)
	_box(k, Vector3(60, -92, -10), Vector3(32, 148, 49), 5.0)

	# Dicke orange Schutzhaube mit dunklem Keramikeinsatz.
	_soft(k, ORANGE)
	_box(k, Vector3(69, -91, -11), Vector3(30, 137, 55), 6.0)

	_soft(k, APRICOT)
	_box(k, Vector3(76, -90, -37), Vector3(12, 109, 6), 2.0)

	_soft(k, DEEP)
	_box(k, Vector3(85, -90, -10), Vector3(6, 89, 32), 2.0)

	_metal(k, STEEL)
	for j in range(5):
		var y := -60.0 - float(j) * 14.0
		_box(k, Vector3(89, y, -10), Vector3(3, 5, 22), 0.8,
			Vector3(15, 0, 0))

	# Mechanischer Sicherungsschieber.
	_soft(k, RUBBER)
	_box(k, Vector3(65, -32, 17), Vector3(21, 29, 9), 2.0)
	_soft(k, APRICOT)
	_box(k, Vector3(65, -29, 23), Vector3(16, 14, 6), 1.5)

	# Ruecklaufleitung.
	_soft(k, RUBBER)
	_line(k, PackedVector3Array([
		Vector3(60, -19, -10),
		Vector3(61, -9, -9),
		Vector3(53, 0, -6),
		Vector3(41, 2, -1),
		Vector3(33, -8, 4),
		Vector3(34, -24, 5)
	]), 4.0, 7)

	# Keramik, Kupfer und die eigentliche Elektrode.
	_metal(k, STEEL)
	_cyl(k, Vector3(65, -151, -13), Vector3(65, -169, -13),
		19, 16, 14, 1.5)
	_soft(k, RUBBER)
	_cyl(k, Vector3(65, -167, -13), Vector3(65, -187, -13),
		15, 12, 14)

	_metal(k, STEEL)
	for j in range(3):
		var y := -171.0 - float(j) * 5.5
		_cyl(k, Vector3(65, y, -13), Vector3(65, y - 2.5, -13),
			15.5 - float(j), -1, 12, 0.5)

	_metal(k, Color("b86b43"))
	_cyl(k, Vector3(65, -185, -13), Vector3(65, -205, -13),
		12, 7, 14, 1.0)
	_metal(k, TITAN)
	_cyl(k, Vector3(65, -203, -13), Vector3(65, -216, -13),
		7.5, 4.5, 12, 0.6)
	_soft(k, ICE)
	_cyl(k, Vector3(65, -215, -13), CUT, 4.0, 2.8, 10, 0.4)

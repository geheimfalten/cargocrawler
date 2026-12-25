extends RefCounted
## models/figur_schneckenkatze.gd
## MOKKA | Hafenart Helix felis
## Die beiden Windungen des Hauses sind zugleich Druckspeicher.
## Alle Bauteile bleiben in ihren Gelenkkoordinaten.
## Modelliermasse in Millimetern, Schnittstelle in Metern.

const PELZ := Color("465c62")
const NACHT := Color("263d46")
const MILCH := Color("f1dfbf")
const WANGE := Color("c7c5ad")
const HAUT := Color("76afa4")
const BAUCH := Color("afd0b8")
const TUPFEN := Color("487f7c")
const ROSA := Color("d98b80")
const KORALLE := Color("ed9873")
const HAUS := Color("a84f35")
const KUPFER := Color("cf7547")
const HONIG := Color("edaa62")
const PERLMUTT := Color("f5d6a0")
const FUGE := Color("633831")
const ANZUG := Color("e1dbca")
const BAND := Color("354952")
const GUMMI := Color("202e37")
const STAHL := Color("93a6a8")
const MESSING := Color("c78c4a")
const ORANGE := Color("ed863d")
const GLAS := Color("80e4d6")
const IRIS := Color("d4d967")
const AUGE := Color("101e25")
const LICHT := Color("fff7db")

const A := 0.194
const U := 0.186
const B := 0.211
const S := 0.198
const EYE := Vector3(0.054, 0.014, -0.085)
const EAR := Vector3(0.039, 0.081, -0.034)
const JET := Vector3(0.153, 0.174, 0.213)
const TIP := Vector3(0.063, -0.237, -0.017)


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"chest", "waist", "pelvis", "neck", "head",
		"arm_l", "arm_r", "forearm_l", "forearm_r",
		"hand_l", "hand_r", "griff_l", "griff_r",
		"thigh_l", "thigh_r", "shin_l", "shin_r",
		"foot_l", "foot_r", "ear_l", "ear_r",
		"lid", "beuge_arm", "beuge_knie"
	])


static func bau() -> Dictionary:
	return {
		"name": "Mokka",
		"kg": 17.8,
		"abstand": 0.362,
		"brust": [0.151, 0.322],
		"becken": [0.138, 0.285],
		"schulter": Vector3(0.133, -0.024, -0.071),
		"huefte": Vector3(0.119, -0.019, 0.028),
		"arm": [A, U],
		"bein": [B, S],
		"dick": [0.046, 0.054],
		"sohle": [0.044, 0.049],
		"hals": Vector3(0.0, 0.033, -0.126),
		"kopf": 0.139,
		"kopf_r": 0.117,
		"schnauze": 0.273,
		"ohr": EAR,
		"ohr_kippen": 12.0,
		"auge": EYE,
		"auge_dreh": 17.0,
		"lid_auf": 83.0,
		"schwanz": {
			"an": Vector3(0.0, 0.018, 0.105),
			"laenge": 0.425,
			"dicke": [0.048, 0.046, 0.040, 0.034, 0.029, 0.032, 0.023, 0.009],
			"farben": [TUPFEN, HAUT, KORALLE],
			"haar": 0.0
		},
		"ruecken": Vector3(0.0, 0.20, 0.30), # hinter dem Haus, ueber der Huefte
		"buckel": [Vector3(0.0, 0.215, 0.02), 0.165], # das Haus stoesst an
		"duese": JET,
		"schneider": TIP,
		"wesen": {
			"tempo": 0.83,
			"kraft": 1.16,
			"haftung": 1.46,
			"wendig": 0.87
		}
	}


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var d := 1.0 if id.ends_with("_r") else -1.0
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
			_feeler(k, d)
		"lid":
			_lid(k)
		"arm_l", "arm_r":
			_upper(k, d, false)
		"forearm_l", "forearm_r":
			_lower(k, d, false)
			if d > 0.0:
				_cutter(k)
		"thigh_l", "thigh_r":
			_upper(k, d, true)
		"shin_l", "shin_r":
			_lower(k, d, true)
		"hand_l", "hand_r":
			_paw(k, d, false, false)
		"griff_l", "griff_r":
			_paw(k, d, false, true)
		"foot_l", "foot_r":
			_paw(k, d, true, false)
		"beuge_arm":
			_joint(k, 43.0)
		"beuge_knie":
			_joint(k, 49.0)
		_:
			push_error("Unbekanntes Schneckenkatzen-Teil: " + id)
	return k


# ---------------------------------------------------------------------------
# Kleiner Werkzeugkasten. Positionen und Radien hier in mm.
# ---------------------------------------------------------------------------

static func _v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z) * 0.001


static func _fur(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.95, 0.011)


static func _cloth(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.85)


static func _wet(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.29)


static func _metal(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.68, 0.35)


static func _oval(k: MeshKit, p: Vector3, r: Vector3,
		n: int = 12, m: int = 7, rot: Vector3 = Vector3.ZERO) -> void:
	k.push(p * 0.001, rot)
	k.ellipsoid(r * 0.001, n, m)
	k.pop()


static func _ball(k: MeshKit, p: Vector3, r: float,
		n: int = 10, m: int = 6) -> void:
	_oval(k, p, Vector3.ONE * r, n, m)


static func _box(k: MeshKit, p: Vector3, size: Vector3,
		b: float = 2.0, rot: Vector3 = Vector3.ZERO) -> void:
	k.push(p * 0.001, rot)
	k.box(size * 0.001, b * 0.001)
	k.pop()


static func _ring(k: MeshKit, p: Vector3, r: float, w: float,
		rot: Vector3 = Vector3.ZERO, n: int = 16, m: int = 6) -> void:
	k.push(p * 0.001, rot)
	k.torus(r * 0.001, w * 0.001, n, m)
	k.pop()


static func _cyl(k: MeshKit, p: Vector3, r: float, h: float,
		rt: float = -1.0, rot: Vector3 = Vector3.ZERO, n: int = 12) -> void:
	k.push(p * 0.001, rot)
	var top := rt * 0.001 if rt > 0.0 else -1.0
	k.cyl(r * 0.001, h * 0.001, n, 0.0007, top)
	k.pop()


static func _tube(k: MeshKit, pts: Array[Vector3],
		rs: Array[float], sides: int = 8) -> void:
	var p := PackedVector3Array()
	var r := PackedFloat32Array()
	for i in pts.size():
		var a: Vector3 = pts[i]
		var b: float = rs[i]
		p.append(a * 0.001)
		r.append(b * 0.001)
	k.tube(p, r[0], sides, true, r)


# Weiche, asymmetrische Querschnitte entlang Z.
# Vector4 = Z, Halbbreite, Halbhoehe, Hoehenversatz.
static func _body(k: MeshKit, rows: Array[Vector4], n: int = 20) -> void:
	n = maxi(n, 36) # fein genug, dass aufgesetzte Baender nicht im Zickzack schneiden
	var p := PackedVector3Array()
	var ix := PackedInt32Array()
	for i in rows.size():
		var row: Vector4 = rows[i]
		for j in n:
			var t := TAU * float(j) / float(n)
			p.append(_v(row.y * cos(t), row.w + row.z * sin(t), row.x))
	for i in range(rows.size() - 1):
		for j in n:
			var a := i * n + j
			var b := i * n + (j + 1) % n
			var c := a + n
			var e := b + n
			ix.append_array(PackedInt32Array([a, c, b, b, c, e]))
	var first: Vector4 = rows[0]
	var last: Vector4 = rows[rows.size() - 1]
	var front := p.size()
	p.append(_v(0, first.w, first.x))
	var back := p.size()
	p.append(_v(0, last.w, last.x))
	var base := (rows.size() - 1) * n
	for j in n:
		var q := (j + 1) % n
		ix.append_array(PackedInt32Array([
			front, j, q,
			back, base + q, base + j
		]))
	k.raw(p, ix, 65.0)


# Die gleiche Flaeche entlang -Y. Die Kruemmung zeigt nach +Z.
static func _limb(k: MeshKit, rows: Array[Vector4], n: int = 14) -> void:
	n = maxi(n, 26)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	_body(k, rows, n)
	k.pop()


# ---------------------------------------------------------------------------
# Brust, Gehaeuse und Antrieb
# ---------------------------------------------------------------------------

static func _chest(k: MeshKit) -> void:
	_cloth(k, ANZUG)
	_body(k, [
		Vector4(-164, 49, 53, 14),
		Vector4(-149, 91, 83, 10),
		Vector4(-119, 124, 112, 5),
		Vector4(-75, 145, 132, 0),
		Vector4(-17, 151, 139, -2),
		Vector4(44, 146, 133, -1),
		Vector4(92, 136, 122, 1),
		Vector4(126, 117, 108, 2),
		Vector4(139, 95, 86, 2)
	], 24)

	# Latz mit weichem, hellem Bauch.
	_cloth(k, BAND)
	_oval(k, Vector3(0, -111, -24), Vector3(94, 34, 111), 16, 8)
	_cloth(k, ANZUG)
	_oval(k, Vector3(0, -122, -31), Vector3(76, 26, 91), 16, 8)
	_metal(k, MESSING)
	_box(k, Vector3(0, -146, -61), Vector3(38, 6, 27), 2.5)
	k.mat(GUMMI, 0.0, 0.65)
	_box(k, Vector3(0, -150, -61), Vector3(25, 4, 14), 1.5)
	k.mat(GLAS, 0.18, 0.2)
	_box(k, Vector3(0, -153, -61), Vector3(14, 2, 4), 0.5)

	# Der dunkle Sattel umschliesst den empfindlichen Hausansatz.
	k.mat(GUMMI, 0.0, 0.67)
	_oval(k, Vector3(0, 108, 25), Vector3(139, 59, 153), 20, 9)
	_wet(k, TUPFEN)
	_oval(k, Vector3(0, 130, 23), Vector3(128, 57, 141), 18, 8)

	for side in [-1.0, 1.0]:
		var d: float = side
		_cloth(k, BAND)
		_tube(k, [
			Vector3(77*d, -110, -82),
			Vector3(115*d, -73, -105),
			Vector3(131*d, -15, -100),
			Vector3(124*d, 52, -82),
			Vector3(104*d, 99, -51),
			Vector3(85*d, 133, -12)
		], [12.0, 14.0, 15.0, 14.0, 13.0, 12.0], 8)
		_metal(k, STAHL)
		_box(k, Vector3(124*d, 36, -94),
			Vector3(14, 33, 25), 3.0, Vector3(0, 0, -12*d))
		_cloth(k, ORANGE)
		_box(k, Vector3(132*d, 36, -95),
			Vector3(5, 17, 17), 1.0)
		_engine(k, d)

	_shell(k)


# Eine bauchige, quer stehende Posthornschale.
# Die aufliegenden Spiralrippen folgen exakt der Ellipsoidoberflaeche.
static func _shell(k: MeshKit) -> void:
	k.push(_v(0, 218, 37), Vector3(-9, 0, 0))
	k.mat(HAUS, 0.08, 0.33)
	_oval(k, Vector3.ZERO, Vector3(124, 158, 170), 32, 19)

	# Heller Wachstumsrand und dunkle Naht auf dem Ruecken.
	for j in 3:
		var x := float(j - 1) * 19.0
		var f := sqrt(1.0 - x*x / (124.0*124.0))
		var p: Array[Vector3] = []
		var r: Array[float] = []
		for i in 41:
			var t := TAU * float(i) / 40.0
			p.append(Vector3(x, 158*f*cos(t), 170*f*sin(t)))
			r.append(4.5 if j == 1 else 2.2)
		if j == 1:
			k.mat(HONIG, 0.12, 0.32)
		else:
			k.mat(FUGE, 0.05, 0.46)
		_tube(k, p, r, 6)

	for side in [-1.0, 1.0]:
		var d: float = side
		var groove: Array[Vector3] = []
		var ridge: Array[Vector3] = []
		var line: Array[Vector3] = []
		var rg: Array[float] = []
		var rr: Array[float] = []
		var rl: Array[float] = []

		for i in 81:
			var u := float(i) / 80.0
			var t := -0.72 + u * TAU * 2.12
			var f := 0.037 + 0.919 * pow(u, 1.28)
			var y := 158.0 * f * cos(t)
			var z := 170.0 * f * sin(t)
			var x := 124.0 * sqrt(maxf(0.0, 1.0 - f*f))
			var normal := Vector3(
				d*x / (124.0*124.0),
				y / (158.0*158.0),
				z / (170.0*170.0)
			).normalized()
			var a := Vector3(x*d, y, z)
			var w := 3.2 + 11.8 * u
			groove.append(a + normal * 0.8)
			ridge.append(a + normal * (2.1 + 1.5*u))
			line.append(a + normal * (w*0.79 + 2.3))
			rg.append(w + 2.0)
			rr.append(w * 0.83)
			rl.append(0.9 + 1.6*u)

		k.mat(FUGE, 0.02, 0.42)
		_tube(k, groove, rg, 8)
		k.mat(KUPFER, 0.09, 0.3)
		_tube(k, ridge, rr, 8)
		k.mat(PERLMUTT, 0.12, 0.28)
		_tube(k, line, rl, 5)

		k.mat(HONIG, 0.12, 0.3)
		_oval(k, Vector3(124*d, 3, -3), Vector3(8, 15, 15), 12, 7)
		k.mat(FUGE, 0.03, 0.37)
		_oval(k, Vector3(131*d, 3, -3), Vector3(3, 7, 7), 10, 5)

		# Kleine helle Wachstumsschuppen, keine aufgedruckte Textur.
		for i in 12:
			var t := 0.23 + float(i) * 0.47
			var f := 0.84 + 0.035 * sin(float(i) * 2.3)
			var x := 124.0 * sqrt(1.0 - f*f)
			var p := Vector3(d*x, 158*f*cos(t), 170*f*sin(t))
			k.mat(HONIG if i % 3 != 0 else PERLMUTT, 0.05, 0.35)
			_oval(k, p, Vector3(4.0, 5.2, 5.2), 7, 4)

	k.pop()


static func _engine(k: MeshKit, d: float) -> void:
	var x := 153.0*d
	var axis := Vector3(90, 0, 0)
	_metal(k, BAND)
	_box(k, Vector3(126*d, 140, 55),
		Vector3(54, 46, 114), 5.0, Vector3(0, 0, 12*d))
	_metal(k, STAHL)
	_oval(k, Vector3(x, 174, 56), Vector3(32, 33, 118), 14, 9)
	_cloth(k, ANZUG)
	_cyl(k, Vector3(x, 174, 53), 33, 132, 33, axis, 16)

	for z in [-6.0, 102.0]:
		var zz: float = z
		k.mat(GUMMI, 0.0, 0.65)
		_cyl(k, Vector3(x, 174, zz), 35, 12, 35, axis)
		_metal(k, MESSING)
		_ring(k, Vector3(x, 174, zz+3), 34, 2, axis, 14, 5)

	_metal(k, BAND)
	_cyl(k, Vector3(x, 174, 150), 26, 53, 18, axis)
	_metal(k, STAHL)
	_cyl(k, Vector3(x, 174, 190), 17, 40, 30, axis, 16)
	_metal(k, MESSING)
	_ring(k, Vector3(x, 174, 208), 28, 4, axis, 16, 6)
	k.mat(AUGE, 0.18, 0.55)
	_cyl(k, Vector3(x, 174, 211), 24, 3, 24, axis, 16)
	k.mat(GLAS, 0.25, 0.19)
	_ring(k, Vector3(x, 174, 213), 15, 2.4, axis, 14, 5)

	# Ruecklaufleitung in den Druckspeicher.
	k.mat(GUMMI, 0.0, 0.54)
	_tube(k, [
		Vector3(x, 174, -47),
		Vector3(x, 188, -65),
		Vector3(143*d, 212, -68),
		Vector3(119*d, 230, -55),
		Vector3(93*d, 233, -36)
	], [7.0, 7.0, 7.0, 7.0, 8.0], 7)


static func _waist(k: MeshKit) -> void:
	_wet(k, HAUT)
	_body(k, [
		Vector4(-137, 68, 69, 0),
		Vector4(-109, 105, 97, 0),
		Vector4(-70, 120, 110, -2),
		Vector4(-21, 119, 111, -4),
		Vector4(23, 117, 109, -4),
		Vector4(69, 119, 109, -2),
		Vector4(106, 105, 97, 0),
		Vector4(135, 68, 67, 0)
	], 20)
	_wet(k, BAUCH)
	_oval(k, Vector3(0, -87, 0), Vector3(84, 30, 104), 14, 7)

	# Elastische Falten des Schneckenfusses.
	for i in 5:
		var z := float(i - 2) * 23.0
		k.push(_v(0, -3, z), Vector3(90, 0, 0), Vector3(1, 1, 0.92))
		_wet(k, TUPFEN if i == 2 else HAUT)
		k.torus(0.117, 0.005, 20, 6)
		k.pop()


static func _pelvis(k: MeshKit) -> void:
	_cloth(k, ANZUG)
	_body(k, [
		Vector4(-137, 70, 67, 1),
		Vector4(-116, 113, 100, 1),
		Vector4(-85, 128, 117, 1),
		Vector4(-39, 139, 127, 0),
		Vector4(12, 140, 131, 0),
		Vector4(60, 130, 119, 4),
		Vector4(101, 105, 95, 9),
		Vector4(127, 70, 67, 14),
		Vector4(139, 41, 43, 17)
	], 22)

	k.push(_v(0, 0, -75), Vector3(90, 0, 0), Vector3(1, 1, 0.91))
	_cloth(k, BAND)
	k.cyl(0.1395, 0.038, 48, 0.003)
	_cloth(k, ORANGE)
	k.push(_v(0, 12, 0))
	k.torus(0.1395, 0.003, 48, 5)
	k.pop()
	k.pop()

	for side in [-1.0, 1.0]:
		var d: float = side
		_cloth(k, BAND)
		_box(k, Vector3(120*d, 50, -19),
			Vector3(37, 54, 68), 7.0, Vector3(0, 0, 16*d))
		_cloth(k, ANZUG)
		_box(k, Vector3(135*d, 56, -22),
			Vector3(15, 42, 57), 4.0, Vector3(0, 0, 16*d))
		_metal(k, MESSING)
		_ball(k, Vector3(143*d, 58, -22), 6, 8, 5)

	_wet(k, TUPFEN)
	_oval(k, Vector3(0, 18, 116), Vector3(59, 53, 37), 14, 7)
	_metal(k, BAND)
	_ring(k, Vector3(0, 18, 130), 48, 6, Vector3(90, 0, 0))


static func _neck(k: MeshKit) -> void:
	_fur(k, WANGE)
	_body(k, [
		Vector4(-104, 49, 45, 0),
		Vector4(-82, 71, 66, 0),
		Vector4(-40, 78, 70, 0),
		Vector4(8, 80, 73, 0),
		Vector4(52, 83, 75, 0),
		Vector4(86, 71, 66, 0),
		Vector4(102, 48, 46, 0)
	], 18)
	k.push(Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 1, 0.93))
	_cloth(k, BAND)
	k.cyl(0.089, 0.043, 44, 0.003)
	_cloth(k, ORANGE)
	k.torus(0.089, 0.004, 44, 6)
	k.pop()
	_metal(k, MESSING)
	_oval(k, Vector3(0, -81, -6), Vector3(17, 8, 19), 12, 6)
	k.mat(GLAS, 0.12, 0.2)
	_ball(k, Vector3(0, -88, -7), 7, 9, 5)


# ---------------------------------------------------------------------------
# Katzenkopf. Die Ohren sitzen fest, die beiden Fuehler wippen.
# ---------------------------------------------------------------------------

static func _head(k: MeshKit) -> void:
	_fur(k, PELZ)
	_body(k, [
		Vector4(-106, 34, 35, -6),
		Vector4(-95, 71, 60, -2),
		Vector4(-75, 96, 80, 1),
		Vector4(-43, 111, 92, 4),
		Vector4(-7, 117, 100, 5),
		Vector4(28, 112, 95, 3),
		Vector4(60, 98, 81, -1),
		Vector4(85, 67, 60, -4),
		Vector4(98, 35, 34, -6)
	], 24)

	_fur(k, MILCH)
	_oval(k, Vector3(0, -43, -45), Vector3(89, 49, 63), 18, 9)
	_fur(k, WANGE)
	_oval(k, Vector3(0, -57, -77), Vector3(56, 30, 40), 14, 7)

	for side in [-1.0, 1.0]:
		var d: float = side
		_cat_ear(k, d)
		_fur(k, WANGE)
		_oval(k, Vector3(78*d, -27, -54),
			Vector3(36, 36, 37), 12, 7, Vector3(0, 0, -16*d))

		# Dunkle Fellinseln um die Augen.
		_fur(k, NACHT)
		_oval(k, Vector3(54*d, 16, -77),
			Vector3(40, 38, 21), 14, 8, Vector3(0, -17*d, 0))

		k.push(Vector3(EYE.x*d, EYE.y, EYE.z), Vector3(0, -17*d, 0))
		k.mat(AUGE, 0.06, 0.14)
		_oval(k, Vector3.ZERO, Vector3(30, 32, 22), 16, 10)
		k.mat(IRIS, 0.12, 0.23)
		_oval(k, Vector3(0, 0, -15), Vector3(23, 25, 10), 16, 9)
		k.mat(AUGE, 0.02, 0.11)
		_oval(k, Vector3(0, 1, -22), Vector3(10, 22, 5.5), 14, 8)
		k.mat(LICHT, 0.05, 0.1)
		_oval(k, Vector3(-7, 12, -26), Vector3(5.5, 6.5, 2.2), 9, 5)
		_ball(k, Vector3(7, -9, -26), 2.2, 7, 4)
		k.pop()

		_fur(k, MILCH)
		_oval(k, Vector3(48*d, 53, -73),
			Vector3(23, 7, 9), 10, 5, Vector3(0, -15*d, 12*d))
		_oval(k, Vector3(23*d, -29, -100),
			Vector3(32, 24, 25), 14, 8)

		# Drei kleine Pigmentpunkte auf jedem Schnurrkissen.
		_wet(k, NACHT)
		for j in 3:
			var x := 24.0 + float(j)*8.0
			var y := -25.0 - float(j%2)*7.0
			_ball(k, Vector3(x*d, y, -123 + 2*j), 1.8, 6, 4)

		# Schnurrhaare mit weicher, nach hinten gebogener Spitze.
		k.mat(PERLMUTT, 0.0, 0.58)
		for j in 3:
			var h := float(j - 1)
			_tube(k, [
				Vector3(32*d, -30+h*6, -118),
				Vector3(66*d, -29+h*11, -127),
				Vector3(107*d, -31+h*17, -121),
				Vector3((145-absf(h)*8)*d, -35+h*24, -98)
			], [1.05, 0.85, 0.55, 0.18], 5)

		# Kurze Tigerzeichnung auf Stirn und Schlaefe.
		_fur(k, NACHT)
		_oval(k, Vector3(26*d, 78, -46),
			Vector3(8, 11, 33), 10, 6, Vector3(27, -8*d, 0))
		_oval(k, Vector3(103*d, 22, -24),
			Vector3(12, 9, 30), 10, 5, Vector3(12, -17*d, 0))

		# Kleine feuchte Ansatzrosetten der Fuehler.
		_wet(k, TUPFEN)
		_oval(k, Vector3(39*d, 82, -34), Vector3(18, 15, 18), 10, 6)

	_fur(k, NACHT)
	_oval(k, Vector3(0, 80, -49),
		Vector3(9, 10, 34), 10, 6, Vector3(29, 0, 0))

	# Nasenspiegel und das winzige, doppelt geschwungene Katzenmaul.
	_wet(k, ROSA)
	_oval(k, Vector3(0, -15, -124), Vector3(15, 10, 10), 14, 7)
	_wet(k, FUGE)
	_oval(k, Vector3(0, -19, -129), Vector3(8, 6, 4), 10, 5)
	k.mat(NACHT, 0.0, 0.7)
	_tube(k, [
		Vector3(0, -21, -126),
		Vector3(0, -34, -124),
		Vector3(0, -39, -120)
	], [1.6, 1.5, 1.2], 5)
	for side in [-1.0, 1.0]:
		var d: float = side
		_tube(k, [
			Vector3(0, -37, -121),
			Vector3(8*d, -43, -121),
			Vector3(17*d, -44, -120),
			Vector3(25*d, -41, -119)
		], [1.4, 1.5, 1.2, 0.5], 5)


static func _cat_ear(k: MeshKit, d: float) -> void:
	# Flauschige Dreiecke mit umgeschlagenem Rand.
	k.push(_v(77*d, 57, 7), Vector3(-9, 0, -20*d))
	_fur(k, NACHT)
	_tube(k, [
		Vector3(0, -16, 0),
		Vector3(0, 7, 0),
		Vector3(4*d, 31, 1),
		Vector3(8*d, 51, 2),
		Vector3(11*d, 65, 3)
	], [35.0, 36.0, 26.0, 14.0, 4.0], 12)
	_fur(k, PELZ)
	_ball(k, Vector3(11*d, 64, 3), 5.0, 8, 5)

	_fur(k, ROSA)
	_oval(k, Vector3(1*d, 22, -22),
		Vector3(20, 30, 9), 12, 7, Vector3(17, 0, -10*d))
	_fur(k, MILCH)
	_tube(k, [
		Vector3(-23*d, 0, -23),
		Vector3(-17*d, 23, -22),
		Vector3(-5*d, 43, -14),
		Vector3(10*d, 60, -3)
	], [6.0, 5.0, 4.0, 2.0], 7)
	k.pop()


static func _feeler(k: MeshKit, d: float) -> void:
	_wet(k, HAUT)
	_tube(k, [
		Vector3(0, -9, 0),
		Vector3(0, 9, -2),
		Vector3(1*d, 30, -7),
		Vector3(4*d, 48, -15),
		Vector3(8*d, 65, -26),
		Vector3(14*d, 78, -39)
	], [13.0, 11.0, 8.5, 7.5, 7.0, 9.0], 10)
	_wet(k, TUPFEN)
	_oval(k, Vector3(13*d, 77, -38), Vector3(12, 13, 13), 12, 7)
	_wet(k, KORALLE)
	_oval(k, Vector3(15*d, 82, -43), Vector3(13, 14, 14), 12, 7)
	_wet(k, MILCH)
	_oval(k, Vector3(12*d, 89, -51), Vector3(5, 4, 5), 8, 5)


static func _lid(k: MeshKit) -> void:
	# Geschlossene, leicht gewoelbte Kappe im Augenkoordinatensystem.
	var p := PackedVector3Array()
	var ix := PackedInt32Array()
	var n := 16
	var rows := 6
	p.append(_v(0, 0, -29))
	for i in range(1, rows + 1):
		var a := float(i) / float(rows) * 1.53
		for j in n:
			var t := TAU * float(j) / float(n)
			p.append(_v(32*sin(a)*cos(t), 34*sin(a)*sin(t), -29*cos(a)))
	for j in n:
		ix.append_array(PackedInt32Array([0, 1+j, 1+(j+1)%n]))
	for i in range(rows - 1):
		for j in n:
			var a := 1 + i*n + j
			var b := 1 + i*n + (j+1)%n
			ix.append_array(PackedInt32Array([a, a+n, b, b, a+n, b+n]))
	_fur(k, PELZ)
	k.raw(p, ix, 70.0)
	k.mat(NACHT, 0.0, 0.76)
	_tube(k, [
		Vector3(-29, 1, -12),
		Vector3(-21, -4, -23),
		Vector3(-10, -7, -28),
		Vector3(0, -8, -29),
		Vector3(10, -7, -28),
		Vector3(21, -4, -23),
		Vector3(29, 1, -12)
	], [0.7, 1.5, 1.9, 2.0, 1.9, 1.5, 0.7], 5)


# ---------------------------------------------------------------------------
# Vier weiche Arbeitsglieder mit aufgesetzten Schutzmanschetten.
# ---------------------------------------------------------------------------

static func _upper(k: MeshKit, d: float, leg: bool) -> void:
	var l := B*1000.0 if leg else A*1000.0
	var r := 57.0 if leg else 48.0
	_wet(k, TUPFEN)
	_oval(k, Vector3.ZERO, Vector3(r*1.04, r, r*1.04), 12, 7)
	_cloth(k, ANZUG)
	_limb(k, [
		Vector4(-14, r*0.73, r*0.76, 0),
		Vector4(5, r*1.02, r*1.03, 0),
		Vector4(31, r*1.10, r*1.06, 1),
		Vector4(l*0.36, r*1.02, r, 2),
		Vector4(l*0.63, r*0.93, r*0.94, 4),
		Vector4(l-33, r*0.87, r*0.88, 3),
		Vector4(l-15, r*0.81, r*0.82, 1),
		Vector4(l-8, r*0.69, r*0.70, 0)
	])
	_cloth(k, BAND)
	_cyl(k, Vector3(0, -l+26, 2), r*0.91, 19, r*0.92)
	_cloth(k, ORANGE)
	_ring(k, Vector3(0, -l+34, 2), r*0.92, 2.1, Vector3.ZERO, 32, 5)

	# Laengsnaht und aufgesetzte Schutzschuppe.
	_cloth(k, WANGE)
	_tube(k, [
		Vector3(r*0.90*d, -33, -r*0.49),
		Vector3(r*0.88*d, -l*0.48, -r*0.43),
		Vector3(r*0.76*d, -l+43, -r*0.37)
	], [2.4, 2.1, 1.8], 5)
	_cloth(k, BAND)
	_oval(k, Vector3(r*0.88*d, -47, 3),
		Vector3(r*0.25, 37, r*0.67), 10, 6)
	_metal(k, STAHL)
	_oval(k, Vector3(r*1.04*d, -47, 3),
		Vector3(6, 26, r*0.49), 10, 6)
	_metal(k, MESSING)
	_ball(k, Vector3((r*1.04+5)*d, -47, 3), 5, 7, 4)

	_wet(k, HAUT)
	_oval(k, Vector3(0, -l, 0),
		Vector3(r*0.78, r*0.76, r*0.78), 12, 7)


static func _lower(k: MeshKit, d: float, leg: bool) -> void:
	var l := S*1000.0 if leg else U*1000.0
	var r := 48.0 if leg else 42.0
	_wet(k, HAUT)
	_limb(k, [
		Vector4(-13, r*0.62, r*0.65, 0),
		Vector4(4, r*0.90, r*0.88, 0),
		Vector4(32, r*1.01, r*0.99, 2),
		Vector4(l*0.48, r*0.96, r*0.94, 4),
		Vector4(l-42, r*0.80, r*0.83, 2),
		Vector4(l-15, r*0.71, r*0.72, 0),
		Vector4(l+5, r*0.67, r*0.66, 0)
	])
	_cloth(k, ANZUG)
	_limb(k, [
		Vector4(19, r*0.96, r*0.95, 1),
		Vector4(30, r*1.06, r*1.04, 2),
		Vector4(l*0.42, r*1.03, r*1.03, 4),
		Vector4(l-52, r*0.89, r*0.92, 3),
		Vector4(l-37, r*0.84, r*0.86, 2)
	])
	_cloth(k, BAND)
	_cyl(k, Vector3(0, -l+36, 2), r*0.92, 19, r*0.95)
	_cloth(k, ORANGE)
	_ring(k, Vector3(0, -l+29, 2), r*0.86, 2.5, Vector3.ZERO, 32, 5)
	_metal(k, BAND)
	_ring(k, Vector3(0, -29, 2), r*1.04, 3.0, Vector3.ZERO, 32, 5)

	if leg or d < 0.0:
		_cloth(k, WANGE)
		_oval(k, Vector3(r*0.87*d, -85, 1),
			Vector3(8, 42, 21), 10, 6)
		_cloth(k, BAND)
		_box(k, Vector3(r*0.99*d, -80, 1),
			Vector3(6, 33, 12), 2)
		k.mat(GLAS, 0.1, 0.23)
		_box(k, Vector3((r*0.99+3)*d, -77, 1),
			Vector3(2, 17, 5), 0.5)

	_wet(k, HAUT)
	_oval(k, Vector3(0, -l, 0),
		Vector3(r*0.72, r*0.69, r*0.72), 10, 6)


static func _joint(k: MeshKit, r: float) -> void:
	_wet(k, TUPFEN)
	_oval(k, Vector3(0, 0, 2), Vector3(r, r, r), 28, 14)
	_cloth(k, BAND)
	_oval(k, Vector3(0, 0, r*0.67), Vector3(r*0.85, r*0.81, r*0.42), 28, 12)
	_cloth(k, ANZUG)
	_oval(k, Vector3(0, 0, r*0.91), Vector3(r*0.68, r*0.61, r*0.26), 26, 10)


# ---------------------------------------------------------------------------
# Haftpfoten. Jede Zehe hat einen eigenen weichen Saugrand.
# ---------------------------------------------------------------------------

static func _paw(k: MeshKit, d: float, leg: bool, grip: bool) -> void:
	var f := 1.11 if leg else 1.0
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(f, f, f))

	_wet(k, HAUT)
	_oval(k, Vector3(0, -11, -14), Vector3(43, 28, 53), 14, 8)
	_fur(k, PELZ)
	_oval(k, Vector3(0, 0, -16), Vector3(41, 23, 46), 12, 7)
	_wet(k, BAUCH)
	_oval(k, Vector3(0, -32, -11), Vector3(35, 11, 37), 12, 6)
	_wet(k, TUPFEN)
	_oval(k, Vector3(0, -40, -10), Vector3(25, 4, 26), 10, 5)

	for i in 3:
		var a := float(i - 1)
		var x := 26.0*a
		var z := -60.0 + absf(a)*8.0
		var y := -23.0
		if grip:
			_wet(k, HAUT)
			_tube(k, [
				Vector3(x*0.82, -12, -32),
				Vector3(x, -19, z),
				Vector3(x, -39, z-6),
				Vector3(x*0.91, -55, z+3),
				Vector3(x*0.78, -57, z+16)
			], [14.0, 15.0, 14.0, 12.0, 9.0], 8)
			_wet(k, BAUCH)
			_oval(k, Vector3(x*0.85, -48, z+10),
				Vector3(10, 11, 8), 8, 5)
		else:
			_wet(k, HAUT)
			_oval(k, Vector3(x, y, z), Vector3(16, 18, 25), 10, 6)
			_wet(k, BAUCH)
			_oval(k, Vector3(x, -36, z-3), Vector3(14, 8, 18), 10, 5)
			_wet(k, TUPFEN)
			_ring(k, Vector3(x, -41, z-4), 9.5, 2.7, Vector3.ZERO, 10, 5)
			_wet(k, ROSA)
			_oval(k, Vector3(x, -41, z-4), Vector3(7, 2, 7), 8, 4)
			_fur(k, WANGE)
			_oval(k, Vector3(x, -10, z+2), Vector3(12, 8, 16), 8, 5)

	# Beweglicher innerer Gegenzeh.
	_wet(k, HAUT)
	if grip:
		_tube(k, [
			Vector3(-29*d, -12, -4),
			Vector3(-43*d, -25, -13),
			Vector3(-42*d, -43, -22),
			Vector3(-29*d, -51, -29)
		], [15.0, 14.0, 12.0, 9.0], 8)
		_wet(k, ROSA)
		_ball(k, Vector3(-29*d, -49, -30), 7, 8, 4)
	else:
		_oval(k, Vector3(-38*d, -21, -19),
			Vector3(15, 17, 22), 10, 6, Vector3(0, -25*d, 0))
		_wet(k, BAUCH)
		_oval(k, Vector3(-39*d, -34, -22), Vector3(12, 7, 14), 8, 5)
	k.pop()


# ---------------------------------------------------------------------------
# Plasmaschneider am rechten Unterarm.
# Die Spitze liegt bei TIP, die Werkzeugachse zeigt nach -Y.
# ---------------------------------------------------------------------------

static func _cutter(k: MeshKit) -> void:
	_metal(k, BAND)
	_box(k, Vector3(42, -97, -9), Vector3(24, 127, 45), 4.0)
	_metal(k, STAHL)
	_box(k, Vector3(55, -103, -13), Vector3(20, 139, 42), 4.0)
	_metal(k, ORANGE)
	_box(k, Vector3(64, -102, -15), Vector3(27, 128, 45), 5.0)
	k.mat(GUMMI, 0.0, 0.58)
	_box(k, Vector3(78, -95, -14), Vector3(4, 79, 24), 1.5)
	_metal(k, MESSING)
	for i in 5:
		_box(k, Vector3(81, -66-14*i, -14),
			Vector3(3, 5, 16), 0.7, Vector3(16, 0, 0))

	k.mat(GLAS, 0.15, 0.19)
	_box(k, Vector3(65, -101, -38), Vector3(9, 83, 3), 1.0)
	_metal(k, BAND)
	_cyl(k, Vector3(63, -175, -17), 17, 39, 18)
	_metal(k, STAHL)
	_cyl(k, Vector3(63, -203, -17), 11, 32, 15)
	_metal(k, MESSING)
	_ring(k, Vector3(63, -215, -17), 11, 3, Vector3.ZERO, 12, 5)
	_metal(k, GUMMI)
	_cyl(k, Vector3(63, -226, -17), 6, 20, 10)
	k.mat(GLAS, 0.2, 0.16)
	_cyl(k, Vector3(63, -236, -17), 4.8, 2, 5.0, Vector3.ZERO, 10)

	k.mat(GUMMI, 0.0, 0.52)
	_tube(k, [
		Vector3(62, -40, -13),
		Vector3(57, -25, -15),
		Vector3(45, -19, -23),
		Vector3(33, -27, -30),
		Vector3(27, -42, -30)
	], [4.5, 4.5, 4.5, 4.5, 4.5], 7)

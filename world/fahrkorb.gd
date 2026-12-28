class_name Fahrkorb
extends Node3D

## Meridian Instrumentenmanufaktur
##
## Eine stationäre Spillwinde zieht den Arbeitskorb an der Außenschiene.
## Die Winde besitzt einen eigenen Strom- und Datenanschluss.
## Der Korb selbst ist mechanisch. Er benötigt keine Schleppleitung.
##
## Lokales Bezugssystem des Korbes:
## +X radial nach außen, +Y oben, +Z entlang der Schiene.

const EMAILLE := Color("f0dbba")
const BRONZE := Color("a96d45")
const MESSING := Color("c29a61")
const PFLAUME := Color("59394d")
const SAMT := Color("875065")
const ROSE := Color("cc8179")
const ALU := Color("b8b9b2")
const EISEN := Color("4a4350")
const GUMMI := Color("28212c")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK

const RADIUS := 7.89
const TEMPO := 0.57
const PAUSE := 3.8

var werft: Neubau
var seite: int = 1
var antrieb: String = ""
var kennung: String = ""

var winkel: float = 0.0
var richtung: float = 1.0
var geschwindigkeit: float = 0.0
var warten: float = 0.0

var stationen := PackedFloat32Array()
var naechste: int = 1

var koerper: AnimatableBody3D
var solid: Cutter.Solid
var geraet: Netz.Geraet

var _bereit := false
var _ab := false


func einrichten(
	w: Neubau,
	s: int,
	id: String,
	motor: String
) -> void:
	werft = w
	seite = s
	kennung = id
	antrieb = motor

	stationen = PackedFloat32Array([
		deg_to_rad(40.0),
		deg_to_rad(80.0),
		deg_to_rad(120.0)
	])

	if seite > 0:
		winkel = stationen[0]
		naechste = 1
		richtung = 1.0
	else:
		winkel = stationen[2]
		naechste = 1
		richtung = -1.0

	warten = 2.4 if seite > 0 else 5.2

	set_physics_process(false)
	werft.ready.connect(_anmelden, CONNECT_ONE_SHOT)


func _anmelden() -> void:
	if not is_instance_valid(werft):
		return

	geraet = werft.netz.geraete.get(antrieb) as Netz.Geraet

	if geraet == null:
		push_error("Sonnenuhr: Korbwinde fehlt: " + antrieb)
		return

	# Der normale Schaltweg über Stellwerk.bedienen().
	var p := werft.netz.geraete.get("p_koerbe") as Netz.Geraet

	if p != null:
		p.pult = "schalter"
		p.steuert = ["su_winde_bb", "su_winde_sb"]
		p.node = werft.bauteil("p_koerbe")
		p.koerper = true

	koerper = AnimatableBody3D.new()
	koerper.name = kennung
	koerper.sync_to_physics = false
	koerper.collision_layer = Player.LAYER_WORLD
	koerper.collision_mask = 0

	koerper.set_meta("was", kennung)
	koerper.set_meta("bau_id", kennung)
	koerper.set_meta("raum", "#haut")
	koerper.set_meta("draussen", true)

	var k := MeshKit.new()
	_bauen(k)

	var mi := MeshInstance3D.new()
	mi.mesh = k.commit()
	mi.material_override = Look.variant(0.86, 0.04, 0.06)

	_kollisionen()

	koerper.add_child(mi)
	add_child(koerper)

	_stellen()

	solid = werft.cutter._register(koerper, mi)

	if solid == null:
		push_error("Sonnenuhr: Fahrkorb nicht registriert: " + kennung)
		return

	_bereich()

	_bereit = true
	set_physics_process(true)


func _kasten(
	k: MeshKit,
	p: Vector3,
	m: Vector3,
	c: Color,
	fase: float = 0.012
) -> void:
	k.mat(c, 0.48, 0.42)
	k.box(m, fase, p)


func _rad(
	k: MeshKit,
	p: Vector3,
	d: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 16
) -> void:
	k.mat(c, 0.65, 0.36)
	k.push_dir(p, d)
	k.cyl(r, h, n, minf(0.009, r * 0.12))
	k.pop()


func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color
) -> void:
	var d := b - a
	_rad(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, 10)


func _bogen(
	k: MeshKit,
	y: float,
	r: float,
	draht: float,
	c: Color
) -> void:
	k.mat(c, 0.53, 0.35)
	k.push(Vector3(0, y, 0), Vector3(0, 130, 0))
	k.torus(r, draht, 36, 8, 260.0)
	k.pop()


func _bauen(k: MeshKit) -> void:
	# Gewölbter Boden mit eingelegtem, rutschfestem Tritt.
	k.mat(SAMT, 0.31, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.162),
		Vector2(0.59, -0.162),
		Vector2(0.76, -0.132),
		Vector2(0.854, -0.076),
		Vector2(0.854, 0.004),
		Vector2(0.808, 0.018),
		Vector2(0, 0.018)
	]), 32)

	_rad(k, Y * 0.025, Y, 0.748, 0.026, PFLAUME, 32)

	k.mat(MESSING, 0.76, 0.34)
	k.push(Y * 0.031)
	k.torus(0.787, 0.021, 32, 6)
	k.pop()

	for j: int in 5:
		var x := -0.40 + float(j) * 0.20
		var laenge := 2.0 * sqrt(0.67 * 0.67 - x * x)

		_kasten(
			k,
			Vector3(x, 0.043, 0),
			Vector3(0.028, 0.018, laenge),
			BRONZE, 0.005
		)

	# Zum Ring hin bleibt zwischen den beiden Endpfosten ein Einstieg.
	for j: int in 7:
		var a := deg_to_rad(-130.0 + float(j) * 260.0 / 6.0)
		var p := Vector3(cos(a), 0, sin(a)) * 0.795

		_rad(k, p + Y * 0.067, Y, 0.066, 0.121, BRONZE)
		_stab(k, p + Y * 0.105, p + Y * 1.023, 0.029, MESSING)
		_rad(k, p + Y * 1.005, Y, 0.048, 0.062, ALU)

	_bogen(k, 1.028, 0.795, 0.043, EMAILLE)
	_bogen(k, 0.493, 0.795, 0.024, BRONZE)

	# Das Trittblech reicht vom Ring bis auf den Korbboden.
	_kasten(
		k, Vector3(-0.881, -0.068, 0),
		Vector3(0.128, 0.115, 1.19),
		BRONZE
	)

	for z: float in [-0.455, 0.455]:
		# Ausleger unter dem Tritt.
		_kasten(
			k, Vector3(-0.70, -0.205, z),
			Vector3(0.394, 0.117, 0.117),
			PFLAUME
		)

		_kasten(
			k, Vector3(-0.801, -0.305, z),
			Vector3(0.128, 0.217, 0.111),
			BRONZE
		)

		# Die Schiene besteht aus Sehnen. Die Mitte jeder Rolle
		# beschreibt unabhängig vom Korbmittelpunkt R = 7,055 m.
		var rollen_x := sqrt(7.055 * 7.055 - z * z) - RADIUS

		_rad(k, Vector3(rollen_x, -0.401, z), Y,
			0.144, 0.108, EISEN, 40)

		_rad(k, Vector3(rollen_x, -0.460, z), Y,
			0.071, 0.035, MESSING, 16)

	# Kleine Werkzeughaspel auf der Außenseite.
	_kasten(
		k, Vector3(0.515, 0.123, 0),
		Vector3(0.29, 0.171, 0.39), ROSE
	)

	_rad(k, Vector3(0.515, 0.318, 0), Z,
		0.141, 0.30, EISEN)

	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(0.515, 0.318, s * 0.15), Z,
			0.217, 0.039, EMAILLE, 20)

		_rad(k, Vector3(0.515, 0.318, s * 0.181), Z,
			0.061, 0.04, MESSING, 12)

	k.mat(GUMMI, 0.03, 0.76)
	for j: int in 6:
		k.push_dir(
			Vector3(0.515, 0.318, -0.105 + j * 0.042), Z
		)
		k.torus(0.158, 0.018, 20, 6)
		k.pop()

	# Handkurbel zum Einholen des Messlotseils.
	_stab(
		k, Vector3(0.515, 0.318, 0.197),
		Vector3(0.644, 0.363, 0.197), 0.019, BRONZE
	)
	_rad(k, Vector3(0.644, 0.363, 0.244), Z,
		0.028, 0.112, GUMMI, 10)


func _form(shape: Shape3D, p: Vector3, b: Basis = Basis.IDENTITY) -> void:
	var c := CollisionShape3D.new()
	c.shape = shape
	c.transform = Transform3D(b, p)
	koerper.add_child(c)


func _boxform(
	p: Vector3,
	m: Vector3,
	b: Basis = Basis.IDENTITY
) -> void:
	var shape := BoxShape3D.new()
	shape.size = m
	_form(shape, p, b)


func _kollisionen() -> void:
	var boden := CylinderShape3D.new()
	boden.radius = 0.849
	boden.height = 0.191
	_form(boden, Vector3(0, -0.058, 0))

	_boxform(
		Vector3(-0.881, -0.068, 0),
		Vector3(0.128, 0.115, 1.19)
	)

	# Einzelne Geländersegmente lassen den Korb tatsächlich begehbar.
	for j: int in 14:
		var a := deg_to_rad(-130.0 + (float(j) + 0.5) * 260.0 / 14.0)
		var d := Vector3(cos(a), 0, sin(a))
		var t := Vector3(-sin(a), 0, cos(a))
		var b := Basis(d, Y, t)

		for h: float in [0.493, 1.028]:
			_boxform(
				d * 0.786 + Y * h,
				Vector3(0.073, 0.075, 0.265), b
			)

	for j: int in 7:
		var a := deg_to_rad(-130.0 + float(j) * 260.0 / 6.0)
		var d := Vector3(cos(a), 0, sin(a))

		_boxform(
			d * 0.795 + Y * 0.527,
			Vector3(0.065, 1.011, 0.065)
		)

	_boxform(
		Vector3(0.515, 0.265, 0),
		Vector3(0.414, 0.511, 0.391)
	)

	for z: float in [-0.455, 0.455]:
		_boxform(
			Vector3(-0.702, -0.281, z),
			Vector3(0.336, 0.296, 0.117)
		)

		var rollen_x := sqrt(7.055 * 7.055 - z * z) - RADIUS
		var rolle := CylinderShape3D.new()
		rolle.radius = 0.144
		rolle.height = 0.108

		_form(rolle, Vector3(rollen_x, -0.401, z))


func _stellen() -> void:
	var a := winkel * float(seite)
	var d := Vector3(sin(a), 0, -cos(a))
	var t := Vector3(cos(a), 0, sin(a))

	koerper.transform = Transform3D(Basis(d, Y, t), d * RADIUS)


func _bereich() -> void:
	if solid != null and is_instance_valid(solid.mi):
		solid.box = solid.mi.global_transform * solid.mi.mesh.get_aabb()


func _schiene_heil(a: float) -> bool:
	# Beide Rollen brauchen eine Schiene.
	for versatz: float in [-0.064, 0.064]:
		var alpha := a * float(seite) + versatz
		var i := posmod(roundi(rad_to_deg(alpha) / 10.0), 36)
		var id := "su_schiene_%02d" % i

		if not Netz.heil(werft.bauteil(id)):
			return false

	return true


func _an_station() -> void:
	warten = PAUSE
	geschwindigkeit = 0.0

	if naechste == stationen.size() - 1:
		richtung = -1.0
	elif naechste == 0:
		richtung = 1.0

	naechste += int(richtung)


func _physics_process(dt: float) -> void:
	if not _bereit or _ab:
		return

	if not is_instance_valid(koerper) or koerper.is_queued_for_deletion():
		_ab = true
		set_physics_process(false)
		return

	# Während eines Schnittauftrags bleibt das zugehörige Mesh stehen.
	if solid == null or solid.task >= 0:
		geschwindigkeit = 0.0
		return

	if not _schiene_heil(winkel):
		geschwindigkeit = 0.0
		return

	if not geraet.laeuft:
		geschwindigkeit = 0.0
		return

	if warten > 0.0:
		warten = maxf(0.0, warten - dt)
		return

	var ziel := stationen[naechste]
	var rest := absf(ziel - winkel) * RADIUS

	var soll := minf(TEMPO, sqrt(maxf(0.0, rest * 0.78)))

	geschwindigkeit = move_toward(
		geschwindigkeit, soll, dt * 0.44
	)

	var neu := move_toward(
		winkel, ziel, geschwindigkeit * dt / RADIUS
	)

	if not _schiene_heil(neu):
		geschwindigkeit = 0.0
		return

	winkel = neu

	_stellen()
	_bereich()

	if absf(winkel - ziel) < 0.0001:
		_an_station()

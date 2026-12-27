extends ShipArm

## Werftgreifarm mit verstellbarem Ausschub und Wechselköpfen.
## Die Übernahme am Pult und die Kameraführung übernimmt main.gd.
## Die Last folgt der Hand über ShipArm._carry().

const SCHULTER := Vector3(0, 0.7, 0)
const OBERARM := 3.0
const UNTERARM := 1.6
const AUS_MIN := 0.9
const AUS_MAX := 2.4
const AUS_TEMPO := 0.85
const SUCHTAKT := 6
const KOPF_IDS := [
	"ut_kopf_zange",
	"ut_kopf_kralle",
	"ut_kopf_saugnapf",
]
const KOPF_NAMEN := ["Zange", "Kralle", "Saugnapf"]
const KOPF_LAENGEN := [0.72, 0.80, 0.40]
const KOPF_RADII := [0.9, 1.1, 0.7]
const KOPF_MASSEN := [250.0, 600.0, 400.0]
const KOPF_KOLLISION := [0.31, 0.39, 0.30]
const FLACH := 0.35

var level: Level
var teile: Dictionary = {}
var werk: Stellwerk

var auszug := AUS_MIN

var _kopf := 0
var _tick := 0
var _loot: Array[Loot] = []
var _ohne: Array[RID] = []
var _wechsel_gemeldet := false
var _hatte_strom := false
var _teleskopnetz: MeshInstance3D
var _teleskopform: CollisionShape3D
var _teleskop_basis: Mesh
var _letzter_auszug := -1.0
var _defekt := false


func _ready() -> void:
	if not is_instance_valid(level) and is_instance_valid(ship):
		level = ship.level

	if not is_instance_valid(werk) and is_instance_valid(level):
		werk = level.netz as Stellwerk

	_ball.radius = KOPF_KOLLISION[0]

	for id: String in [
		"ut_arm_sockel",
		"ut_arm_glied_lang",
		"ut_arm_glied_kurz",
		"ut_arm_teleskop",
		"ut_kopf_zange",
	]:
		var mesh := load("res://assets/meshes/%s.res" % id) as Mesh

		if mesh == null:
			push_error("Werftarm: Modell fehlt: " + id)
			_defekt = true
			return

		var n := AnimatableBody3D.new()
		n.sync_to_physics = false
		n.collision_layer = Player.LAYER_WORLD
		n.collision_mask = 0

		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.material_override = Look.variant(0.9)

		var c := CollisionShape3D.new()
		c.shape = Slicer.exact(mesh.get_faces())

		n.add_child(c)
		n.add_child(m)

		n.set_meta("was", id)
		n.set_meta("raum", "")
		n.set_meta("draussen", true)

		add_child(n)
		parts.push_back(n)
		_ohne.push_back(n.get_rid())

		if id == "ut_arm_teleskop":
			_teleskopnetz = m
			_teleskopform = c
			_teleskop_basis = mesh

	add_child(claw)

	aim = park
	_teleskop_anpassen()
	_bend()
	_bestand()


func _melden(text: String) -> void:
	note = text

	if is_instance_valid(werk):
		werk.gemeldet.emit(text)


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and (n as Node).is_inside_tree()
		and not (n as Node).is_queued_for_deletion()
	)


func whole() -> bool:
	if _defekt or parts.size() != 5:
		return false

	if not super.whole():
		return false

	for n: Node3D in parts:
		if not _heil(n) or not Netz.heil(n):
			return false

	return true


func _strom() -> bool:
	if not is_instance_valid(werk) or not whole():
		return false

	var g: Netz.Geraet = werk.geraete.get("arm")

	return g != null and g.laeuft and Netz.heil(g.node)


func _pult_an() -> bool:
	if not is_instance_valid(werk):
		return false

	var g: Netz.Geraet = werk.geraete.get("pult_arm")

	return g != null and g.laeuft and Netz.heil(g.node)


func _bestand() -> void:
	_loot.clear()

	for l: Loot in Loot.all:
		if _heil(l) and not l.freeze:
			_loot.push_back(l)


func _kopfwechsel() -> void:
	if not is_instance_valid(werk):
		return

	var neu := clampi(werk.stufe("kopf", "Kopf", 0), 0, 2)

	if neu == _kopf:
		_wechsel_gemeldet = false
		return

	if is_instance_valid(held):
		if not _wechsel_gemeldet:
			_melden("Kopfwechsel: erst die Last absetzen")
			_wechsel_gemeldet = true
		return

	if not whole():
		return

	var n := parts[4] as AnimatableBody3D

	if not _heil(n) or n.get_child_count() < 2:
		return

	var c := n.get_child(0) as CollisionShape3D
	var m := n.get_child(n.get_child_count() - 1) as MeshInstance3D

	if not _heil(c) or not _heil(m):
		return

	var id := String(KOPF_IDS[neu])
	var mesh := load("res://assets/meshes/%s.res" % id) as Mesh

	if mesh == null:
		_melden("Werkzeugkopf fehlt")
		return

	var form := Slicer.exact(mesh.get_faces())

	if form == null:
		return

	m.mesh = mesh
	c.shape = form
	n.set_meta("was", id)

	_kopf = neu
	_ball.radius = float(KOPF_KOLLISION[neu])
	_wechsel_gemeldet = false

	_bend()
	_boxen()
	_melden("Werkzeugkopf: " + String(KOPF_NAMEN[_kopf]))


func _teleskop_anpassen() -> void:
	if is_equal_approx(_letzter_auszug, auszug):
		return

	if not is_instance_valid(_teleskopnetz):
		return
	if not is_instance_valid(_teleskopform):
		return
	if _teleskop_basis == null:
		return

	# Nur Netz und Kollisionsform ändern.
	# Der AnimatableBody3D behält eine orthonormale Basis.
	var faktor := auszug / AUS_MAX
	_teleskopnetz.scale = Vector3(1, faktor, 1)

	var punkte := _teleskop_basis.get_faces()

	for i: int in punkte.size():
		var p := punkte[i]
		p.y *= faktor
		punkte[i] = p

	_teleskopform.shape = Slicer.exact(punkte)
	_letzter_auszug = auszug


func _unten() -> float:
	return UNTERARM + auszug + float(KOPF_LAENGEN[_kopf])


func _bend() -> void:
	if not whole() or not is_instance_valid(claw):
		return

	var d := aim - SCHULTER

	if d.length_squared() < 0.00001:
		d = Vector3.BACK

	var flach := Vector2(d.x, d.z)
	var yaw := _turn.get_euler().y

	if flach.length() > 0.05:
		yaw = atan2(d.x, d.z)

	_turn = Basis(Vector3.UP, yaw)

	var unten := _unten()
	var r := clampf(
		d.length(),
		absf(unten - OBERARM) + 0.08,
		OBERARM + unten - 0.025
	)

	var hoch := atan2(d.y, flach.length())
	var innen := acos(clampf(
		(OBERARM * OBERARM + r * r - unten * unten)
		/ (2.0 * OBERARM * r),
		-1.0, 1.0
	))

	var winkel := hoch + innen
	var ellenbogen := SCHULTER + _turn * Vector3(
		0, sin(winkel), cos(winkel)
	) * OBERARM

	var spitze := SCHULTER + d.normalized() * r
	var u := (ellenbogen - SCHULTER).normalized()
	var f := (spitze - ellenbogen).normalized()
	var x := _turn.x

	var oben_basis := Basis(x, u, x.cross(u)).orthonormalized()
	var unten_basis := Basis(x, f, x.cross(f)).orthonormalized()

	var teleskop := ellenbogen + f * UNTERARM
	var flansch := teleskop + f * auszug

	parts[0].transform = Transform3D(_turn, Vector3.ZERO)
	parts[1].transform = Transform3D(oben_basis, SCHULTER)
	parts[2].transform = Transform3D(unten_basis, ellenbogen)
	parts[3].transform = Transform3D(unten_basis, teleskop)

	# Der Saugnapf hat seinen Flansch oben und den Teller unten.
	if _kopf == 2:
		var b := unten_basis * Basis(Vector3.RIGHT, PI)
		parts[4].transform = Transform3D(b, spitze)
	else:
		parts[4].transform = Transform3D(unten_basis, flansch)

	aim = spitze
	claw.position = spitze


func _boxen() -> void:
	for s: Cutter.Solid in solids:
		if s == null or not _heil(s.node):
			continue

		if not is_instance_valid(s.mi) or s.mi.mesh == null:
			continue

		s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


func _ausschieben(dt: float) -> void:
	if not active:
		return

	var richtung := (
		float(Input.is_physical_key_pressed(KEY_W))
		- float(Input.is_physical_key_pressed(KEY_S))
	)

	if is_zero_approx(richtung):
		return

	var neu := clampf(
		auszug + richtung * AUS_TEMPO * dt,
		AUS_MIN, AUS_MAX
	)

	if is_equal_approx(neu, auszug):
		return

	var delta := neu - auszug
	var f := parts[3].basis.y.normalized()
	var schritt := f * delta

	if not _frei(schritt):
		return

	auszug = neu
	aim += schritt
	_teleskop_anpassen()


func _frei(schritt: Vector3) -> bool:
	if not is_inside_tree() or not whole():
		return false

	var q := PhysicsShapeQueryParameters3D.new()
	var ohne := _ohne.duplicate()

	if _heil(held):
		ohne.push_back(held.get_rid())

	q.shape = _ball
	q.collision_mask = Player.LAYER_WORLD
	q.exclude = ohne
	q.transform = Transform3D(Basis.IDENTITY, global_transform * aim)
	q.motion = global_basis * schritt

	var ergebnis := get_world_3d().direct_space_state.cast_motion(q)

	return ergebnis.size() >= 2 and ergebnis[0] >= 0.99


func steer(dir: Vector3, dt: float) -> void:
	if not active or not _strom() or not _pult_an():
		return

	# W und S bedienen den Ausschub.
	# Den entsprechenden Anteil aus der Kamerabewegung herausnehmen.
	var bewegung := dir
	var kamera := get_viewport().get_camera_3d()

	if is_instance_valid(kamera):
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_S):
			var lokal := kamera.global_basis.inverse() * bewegung
			lokal.z = 0.0
			bewegung = kamera.global_basis * lokal

	var schritt := global_basis.inverse() * bewegung.limit_length(1.0) * FAST * dt

	for achse: int in 3:
		var s := Vector3.ZERO
		s[achse] = schritt[achse]

		if absf(s[achse]) < 0.000001:
			continue

		var neu := aim + s
		var r := (neu - SCHULTER).length()
		var unten := _unten()

		if r < absf(unten - OBERARM) + 0.08:
			continue

		if r > OBERARM + unten - 0.025:
			continue

		if _frei(s):
			aim = neu

	_bend()
	_boxen()


func _passt(l: Loot) -> bool:
	if not _heil(l) or l.freeze:
		return false

	if l.kg > float(KOPF_MASSEN[_kopf]):
		return false

	if not is_instance_valid(l.mesh_i) or l.mesh_i.mesh == null:
		return false

	if is_instance_valid(level) and is_instance_valid(level.player):
		var pl := level.player

		if pl.held == l:
			return false
		if is_instance_valid(pl.traglast) and pl.traglast.teil == l:
			return false

	match _kopf:
		0:
			return true

		1:
			return (
				l.piece
				or l.id.begins_with("brocken_")
				or l.id.begins_with("asteroid_")
				or l.id.begins_with("splitter_")
				or l.id.begins_with("ab_erz_")
			)

		2:
			if l.piece:
				return false

			var b := l.mesh_i.mesh.get_aabb()
			return b.get_shortest_axis_size() < FLACH

	return false


func grip() -> void:
	if is_instance_valid(held):
		release()
		_melden("Last abgesetzt")
		return

	if not _strom() or not _pult_an():
		_melden("Greifarm ohne Strom")
		return

	if not _heil(claw):
		return

	var best: Loot = null
	var weit := float(KOPF_RADII[_kopf])

	for l: Loot in _loot:
		if not _passt(l):
			continue

		var b := l.mesh_i.mesh.get_aabb()
		var p := l.mesh_i.global_transform.affine_inverse() * claw.global_position
		var d := p.distance_to(p.clamp(b.position, b.end))

		if d <= weit:
			weit = d
			best = l

	if not _heil(best):
		shut = false

		var artikel := "den" if _kopf == 2 else "die"
		_melden("Nichts für %s %s in Reichweite" % [
			artikel, String(KOPF_NAMEN[_kopf])
		])
		return

	held = best
	shut = true

	# ShipArm._carry() verwendet parts[3] als Bezugskörper.
	_fit = parts[3].global_transform.affine_inverse() * held.global_transform

	for n: Node3D in parts:
		if _heil(n):
			held.add_collision_exception_with(n as PhysicsBody3D)

	held.sleeping = false
	_melden(held.title + " gegriffen")


func _physics_process(dt: float) -> void:
	if not is_instance_valid(ship) or not is_instance_valid(level):
		return

	if not ship.parked:
		return

	if not whole():
		_defekt = true
		if is_instance_valid(level.cutter):
			_fail()
		else:
			release()
			active = false
			set_physics_process(false)
		return

	_tick += 1

	if _tick % SUCHTAKT == 0:
		_bestand()

	if not _strom():
		if _hatte_strom:
			release()
			_melden("Greifarm ohne Strom")

		_hatte_strom = false
		return

	_hatte_strom = true

	_kopfwechsel()

	if active and _pult_an():
		_ausschieben(dt)

	closed = move_toward(closed, 1.0 if shut else 0.0, dt * 2.5)

	_bend()
	_boxen()

	if is_instance_valid(held) and held.is_queued_for_deletion():
		release()
		return

	_carry()

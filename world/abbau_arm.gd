extends ShipArm

## Fräsarm der Abbaustation.
## Die Walzenmitte ist zugleich das Steuerziel und der Kamerapunkt.

signal gefraest(ort: Vector3)

const HAND := 0.72
const RADIUS := 0.31
const EINDRINGEN := 0.15

var _winkel := 0.0
var _pause := 0.0
var _funken := 0.0
var _ohne: Array[RID] = []
var _fels: StaticBody3D
var _kern := SphereShape3D.new()
var _kontakt := SphereShape3D.new()


func _ready() -> void:
	_ball.radius = RADIUS
	_kern.radius = RADIUS - EINDRINGEN
	_kontakt.radius = RADIUS + 0.018

	for id: String in [
		"ab_arm_sockel",
		"ab_arm_ober",
		"ab_arm_unter",
		"ab_arm_hand",
		"ab_walze",
	]:
		var n := AnimatableBody3D.new()
		n.sync_to_physics = false
		n.collision_layer = Player.LAYER_WORLD
		n.collision_mask = 0

		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % id)
		m.material_override = Look.variant(0.9)

		var c := CollisionShape3D.new()
		c.shape = Slicer.exact(m.mesh.get_faces())
		n.add_child(c)
		n.add_child(m)

		n.set_meta("was", id)
		n.set_meta("draussen", true)
		add_child(n)

		parts.push_back(n)
		_ohne.push_back(n.get_rid())

	add_child(claw)
	aim = park
	_bend()


func _strom() -> bool:
	if not is_instance_valid(ship) or not is_instance_valid(ship.level):
		return false

	var netz := ship.level.netz
	if not is_instance_valid(netz):
		return false

	var g: Netz.Geraet = netz.geraete.get("arm")
	return g != null and g.laeuft and Netz.heil(g.node) and whole()


func _fels_suchen() -> void:
	if is_instance_valid(_fels):
		return

	if not is_instance_valid(ship) or not is_instance_valid(ship.level):
		return

	var teile: Dictionary = ship.level.get_meta("abbau_teile", {})
	var n: Variant = teile.get("fels")
	if is_instance_valid(n):
		_fels = n as StaticBody3D


func _bend() -> void:
	if parts.size() != 5 or not whole():
		return

	var schulter := Vector3(0, 0.8, 0)
	var d := aim - schulter
	var flach := Vector2(d.x, d.z)
	var yaw := _turn.get_euler().y

	if flach.length() > 0.05:
		yaw = atan2(d.x, d.z)

	_turn = Basis(Vector3.UP, yaw)

	var unten := LOW + HAND
	var r := clampf(d.length(), absf(unten - UP) + 0.1, UP + unten - 0.02)
	var hoch := atan2(d.y, flach.length())
	var innen := acos(clampf(
		(UP * UP + r * r - unten * unten) / (2.0 * UP * r),
		-1.0, 1.0
	))

	var a := hoch + innen
	var ellenbogen := schulter + _turn * Vector3(0, sin(a), cos(a)) * UP
	var spitze := schulter + d.normalized() * r
	var u := (ellenbogen - schulter).normalized()
	var f := (spitze - ellenbogen).normalized()
	var x := _turn.x

	parts[0].transform = Transform3D(_turn, Vector3.ZERO)
	parts[1].transform = Transform3D(Basis(x, u, x.cross(u)), schulter)
	parts[2].transform = Transform3D(Basis(x, f, x.cross(f)), ellenbogen)

	var hand := Transform3D(
		Basis(x, f, x.cross(f)),
		ellenbogen + f * LOW
	)
	parts[3].transform = hand
	parts[4].transform = hand * Transform3D(
		Basis(Vector3.RIGHT, _winkel),
		Vector3(0, HAND, 0)
	)

	claw.position = spitze


func _boxen() -> void:
	for s: Cutter.Solid in solids:
		if s == null or not is_instance_valid(s.node):
			continue
		if not is_instance_valid(s.mi) or s.mi.mesh == null:
			continue
		s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


func grip() -> void:
	if not _strom():
		shut = false
		note = "Fräsarm ohne Strom"
		return

	shut = not shut
	closed = 1.0 if shut else 0.0
	note = "Walze läuft" if shut else "Walze steht"


func release() -> void:
	shut = false
	closed = 0.0
	held = null


func _carry() -> void:
	# Die Walze hat keine Greiffinger.
	held = null


func _physics_process(dt: float) -> void:
	if not is_instance_valid(ship) or not ship.parked:
		return

	if not whole():
		_fail()
		return

	_fels_suchen()
	_pause = maxf(0.0, _pause - dt)
	_funken = maxf(0.0, _funken - dt)

	if not _strom():
		release()
		return

	if shut:
		_winkel = fposmod(_winkel + dt * 13.0, TAU)

	if active or shut:
		_bend()
		_boxen()

	if shut and is_instance_valid(_fels):
		_fraesen()


func _fraesen() -> void:
	if not is_instance_valid(claw):
		return

	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _kontakt
	q.transform = Transform3D(Basis.IDENTITY, claw.global_position)
	q.collision_mask = Player.LAYER_WORLD
	q.exclude = _ohne

	var raum := get_world_3d().direct_space_state
	var getroffen := false

	for h: Dictionary in raum.intersect_shape(q, 16):
		if is_instance_valid(h.collider) and h.collider == _fels:
			getroffen = true
			break

	if not getroffen:
		return

	var p := claw.global_position
	var richtung := (p - _fels.global_position).normalized()
	var treffer := raum.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			p + richtung * 0.4,
			p - richtung * 0.6,
			Player.LAYER_WORLD,
			_ohne
		)
	)

	if not treffer.is_empty() and treffer.collider == _fels:
		p = treffer.position
		richtung = treffer.normal
	else:
		p -= richtung * 0.23

	if _funken <= 0.0:
		_funken = 0.12
		Fx.sparks(p, richtung)
		Fx.dust(p, richtung)

	if _pause <= 0.0:
		_pause = 0.5
		gefraest.emit(p)


func steer(dir: Vector3, dt: float) -> void:
	if not _strom():
		return

	_fels_suchen()

	var schritt := global_basis.inverse() * dir.limit_length(1.0) * FAST * dt
	if schritt.length_squared() < 0.00000001:
		return

	var raum := get_world_3d().direct_space_state
	var ohne := _ohne.duplicate()
	var schneidet := shut and is_instance_valid(_fels)

	if schneidet:
		ohne.push_back(_fels.get_rid())

	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _ball
	q.collision_mask = Player.LAYER_WORLD
	q.exclude = ohne

	var tief := PhysicsShapeQueryParameters3D.new()
	tief.shape = _kern
	tief.collision_mask = Player.LAYER_WORLD
	tief.exclude = _ohne

	for achse: int in 3:
		var s := Vector3.ZERO
		s[achse] = schritt[achse]

		if absf(s[achse]) < 0.000001:
			continue

		var ziel := aim + s
		var r := (ziel - Vector3(0, 0.8, 0)).length()

		if r < 1.1 or r > UP + LOW + HAND - 0.03:
			continue

		q.transform = Transform3D(Basis.IDENTITY, global_transform * aim)
		q.motion = global_basis * s

		if raum.cast_motion(q)[0] < 0.99:
			continue

		if schneidet:
			tief.transform = Transform3D(Basis.IDENTITY, global_transform * ziel)
			var blockiert := false

			for h: Dictionary in raum.intersect_shape(tief, 16):
				if is_instance_valid(h.collider) and h.collider == _fels:
					blockiert = true
					break

			if blockiert:
				continue

		aim = ziel

	_bend()
	_boxen()

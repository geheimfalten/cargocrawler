class_name ShipArm
extends Node3D
## Greifarm auf dem Schiffsdach: Drehkranz, Ober- und Unterarm, Hand mit zwei Fingern. Gesteuert wird die Klaue, die Gelenke folgen.

const UP := 3.0               ## Oberarm
const LOW := 2.7              ## Unterarm
const PALM := 1.05            ## Flansch bis Klauenmitte
const FAST := 2.4             ## m/s
const GRAB := 1.1

var ship: Ship
var active := false
var aim := Vector3(0, 1.2, 4.0)     ## Klauenmitte, bezogen auf den Sockel
var park := Vector3(0, 1.2, 4.0)
var closed := 0.0
var shut := false
var held: Loot
var _fit := Transform3D.IDENTITY    ## Lage des Teils in der Hand
var parts: Array[Node3D] = []       ## Sockel, Oberarm, Unterarm, Hand, Finger, Finger
var solids: Array[Cutter.Solid] = []
var claw := Node3D.new()            ## Klauenmitte, daran haengt die Kamera
var note := ""
var _ball := SphereShape3D.new()
var _turn := Basis.IDENTITY


func _ready() -> void:
	_ball.radius = 0.42
	for id: String in ["arm_sockel", "arm_ober", "arm_unter", "arm_hand", "arm_finger", "arm_finger"]:
		var n := AnimatableBody3D.new()
		n.sync_to_physics = false
		n.collision_layer = Player.LAYER_WORLD
		n.collision_mask = 0
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % id)
		m.material_override = Look.variant(0.9)
		for f in Loot.shapes_of(id):
			var c := CollisionShape3D.new()
			c.shape = f
			n.add_child(c)
		n.add_child(m)
		n.set_meta("was", id)
		n.set_meta("draussen", true)
		add_child(n)
		parts.push_back(n)
	add_child(claw)
	aim = park
	_bend()


func enlist() -> void:
	for n in parts:
		var s := ship.level.cutter._register(n, n.get_child(n.get_child_count() - 1))
		s.ship = ship
		solids.push_back(s)


func whole() -> bool:
	for n in parts:
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			return false
	return true


## Gelenkwinkel aus der Klauenmitte: der Ellbogen zeigt immer nach oben.
func _bend() -> void:
	var sh := Vector3(0, 0.8, 0)
	var d := aim - sh
	var flat := Vector2(d.x, d.z)
	var yaw := atan2(d.x, d.z) if flat.length() > 0.05 else _turn.get_euler().y
	_turn = Basis(Vector3.UP, yaw)
	var low := LOW + PALM
	var r := clampf(d.length(), absf(low - UP) + 0.1, UP + low - 0.02)
	var up := atan2(d.y, flat.length())
	var inside := acos(clampf((UP * UP + r * r - low * low) / (2.0 * UP * r), -1.0, 1.0))
	var a1 := up + inside              # Oberarm ueber der Waagerechten
	var elbow := sh + _turn * Vector3(0, sin(a1), cos(a1)) * UP
	var tip := sh + d.normalized() * r
	var f := (tip - elbow).normalized()
	var x := _turn.x
	parts[0].transform = Transform3D(_turn, Vector3.ZERO)
	var u := (elbow - sh).normalized()
	parts[1].transform = Transform3D(Basis(x, u, x.cross(u)), sh)
	parts[2].transform = Transform3D(Basis(x, f, x.cross(f)), elbow)
	var hand := Transform3D(Basis(x, f, x.cross(f)), elbow + f * LOW)
	parts[3].transform = hand
	var open := lerpf(-34.0, 12.0, closed)
	for k in 2:
		var side := 1.0 if k == 0 else -1.0
		var b := Basis.IDENTITY if k == 0 else Basis(Vector3.UP, PI)
		parts[4 + k].transform = hand * Transform3D(Basis(Vector3.BACK, deg_to_rad(open) * side) * b, Vector3(0.26 * side, 0.42, 0))
	claw.position = tip


func _physics_process(dt: float) -> void:
	if not ship.parked:
		return
	if not whole():
		_fail()
		return
	closed = move_toward(closed, 1.0 if shut else 0.0, dt * 2.5)
	if active or closed != (1.0 if shut else 0.0):
		_bend()
		for s in solids:
			s.box = s.mi.global_transform * s.mi.mesh.get_aabb()
	_carry()


## Klaue verschieben (Weltrichtung, 0..1). Sie bleibt an Waenden haengen, statt hindurchzufahren.
func steer(dir: Vector3, dt: float) -> void:
	var step := global_basis.inverse() * dir.limit_length(1.0) * FAST * dt
	if step.length() < 1e-5:
		return
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _ball
	q.collision_mask = Player.LAYER_WORLD
	var skip: Array[RID] = []
	for n in parts:
		skip.push_back((n as CollisionObject3D).get_rid())
	if is_instance_valid(held):
		skip.push_back(held.get_rid())
	q.exclude = skip
	for ax in 3: # achsenweise, damit die Klaue an Kanten entlanggleitet
		var s := Vector3.ZERO
		s[ax] = step[ax]
		if absf(s[ax]) < 1e-6:
			continue
		var next := aim + s
		var r := (next - Vector3(0, 0.8, 0)).length()
		if (r > UP + LOW + PALM - 0.1 and r > (aim - Vector3(0, 0.8, 0)).length()) or r < 1.1:
			continue
		q.transform = Transform3D(Basis.IDENTITY, global_transform * aim)
		q.motion = global_basis * s
		if get_world_3d().direct_space_state.cast_motion(q)[0] >= 0.99:
			aim = next


## Klaue schliessen oder oeffnen.
func grip() -> void:
	if held:
		release()
		return
	shut = true
	var best: Loot = null
	var bd := GRAB
	for l in Loot.all:
		if l.freeze:
			continue
		var b := l.mesh_i.mesh.get_aabb()
		var q := l.global_transform.affine_inverse() * claw.global_position
		var d := q.distance_to(q.clamp(b.position, b.end))
		if d < bd:
			bd = d
			best = l
	if best == null:
		note = "Nichts in der Klaue"
		shut = false
		return
	held = best
	_fit = parts[3].global_transform.affine_inverse() * held.global_transform
	for n in parts:
		held.add_collision_exception_with(n)
	note = held.title + " gegriffen"


func release() -> void:
	shut = false
	if is_instance_valid(held):
		held.linear_velocity *= 0.2
		held.angular_velocity *= 0.2
		for n in parts:
			if is_instance_valid(n):
				held.remove_collision_exception_with(n)
	held = null


func _carry() -> void:
	if held == null:
		return
	if not is_instance_valid(held) or held.freeze:
		held = null
		shut = false
		return
	var want := parts[3].global_transform * _fit
	var to := want.origin - held.global_position
	if to.length() > 1.3:
		release()
		note = "Aus der Klaue gerutscht"
		return
	held.sleeping = false
	held.linear_velocity = held.linear_velocity.lerp(to * 5.0, 0.35).limit_length(4.0)
	var q := (want.basis * held.global_basis.inverse()).orthonormalized().get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	held.angular_velocity = held.angular_velocity.lerp(Vector3(q.x, q.y, q.z) * 8.0, 0.3).limit_length(3.0)


## Durchtrennt: alles hinter dem Schnitt faellt ab, der Arm ist hin.
func _fail() -> void:
	release()
	active = false
	ship.hurt = true
	var gone := false
	for k in parts.size():
		var n := parts[k]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			gone = true
		elif gone:
			for s in ship.level.cutter.fixed.duplicate():
				if s.node == n and s.task < 0:
					ship.level.cutter.loosen(s, Vector3.ZERO)
	set_physics_process(false)

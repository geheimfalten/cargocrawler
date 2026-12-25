class_name CameraRig
extends Camera3D
## Freie Verfolgerkamera ohne festes Oben. Rollt sanft zur Schiffsachse zurueck, wenn man nichts tut.

var p: Player
var rot := Basis.IDENTITY
var ref_up := Vector3.UP        ## Vector3.ZERO: im freien All kein Ausrichten
var sens := 0.0023
var roll := 0.0
var _dist := 2.6
var _pivot := Vector3.ZERO
var _roll_idle := 0.0
var _fov := 70.0
var shake := 0.0
var _cast := SphereShape3D.new()
var focus: Node3D = null        ## statt des Marders verfolgen (Klaue des Greifarms)
var skip: Array[Node3D] = []    ## daran stoesst die Kamera dabei nicht


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	near = 0.04
	far = 900.0
	fov = _fov
	_cast.radius = 0.13
	_pivot = p.chest.global_position


## Blick auf die Klaue: weiter weg, im Laderaum rueckt die Kamera heran.
func _follow(dt: float) -> void:
	var at := focus.get_global_transform_interpolated().origin
	_pivot = _pivot.lerp(at, 1.0 - exp(-7.0 * dt))
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _cast
	q.collision_mask = Player.LAYER_WORLD
	var ex: Array[RID] = []
	for n in skip:
		if is_instance_valid(n):
			ex.push_back((n as CollisionObject3D).get_rid())
	q.exclude = ex
	q.transform = Transform3D(Basis.IDENTITY, _pivot)
	q.motion = rot.z * 5.5
	var room := maxf(0.8, 5.5 * get_world_3d().direct_space_state.cast_motion(q)[0])
	_dist = lerpf(_dist, room, 1.0 - exp(-(20.0 if room < _dist else 3.0) * dt))
	global_transform = Transform3D(rot, _pivot + rot.z * _dist)
	fov = 70.0


func turn(d: Vector2) -> void:
	rot = (rot * Basis(Vector3.UP, -d.x * sens) * Basis(Vector3.RIGHT, -d.y * sens)).orthonormalized()


func _process(dt: float) -> void:
	if absf(roll) > 0.01:
		rot = (rot * Basis(Vector3.BACK, roll * 1.7 * dt)).orthonormalized()
		_roll_idle = 0.0
	else:
		_roll_idle += dt
	if ref_up != Vector3.ZERO and _roll_idle > 1.2:
		var f := -rot.z
		var steep := absf(f.dot(ref_up))
		if steep < 0.85:
			var want := (ref_up - f * ref_up.dot(f)).normalized()
			var ang := rot.y.signed_angle_to(want, f)
			rot = (Basis(f, ang * minf(1.0, dt * 1.1) * (1.0 - steep)) * rot).orthonormalized()
	if is_instance_valid(focus):
		_follow(dt)
		return
	p.view = rot
	var c := p.chest.get_global_transform_interpolated()
	var h := p.pelvis.get_global_transform_interpolated()
	var mid := c.origin.lerp(h.origin, 0.35)
	_pivot = _pivot.lerp(mid, 1.0 - exp(-16.0 * dt)) if _pivot.distance_to(mid) < 3.0 else mid
	# In engen Roehren rueckt die Kamera heran und bleibt auf der Achse
	var lift := lerpf(0.5, 0.12, p.narrow) * p.bau.gross
	var want_d := lerpf(2.7, 1.55, p.narrow) * lerpf(1.0, p.bau.gross, 0.7)
	if p.cutting:
		want_d *= 0.72
	var sp := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _cast
	q.collision_mask = Player.LAYER_WORLD
	q.transform = Transform3D(Basis.IDENTITY, _pivot)
	q.motion = rot.y * lift
	lift *= sp.cast_motion(q)[0]
	var from := _pivot + rot.y * lift
	if p.cutting:
		q.transform.origin = from
		q.motion = rot.x * 0.3
		from += rot.x * 0.3 * sp.cast_motion(q)[0]
	q.transform.origin = from
	q.motion = rot.z * want_d
	var room := maxf(0.45, want_d * sp.cast_motion(q)[0])
	_dist = lerpf(_dist, room, 1.0 - exp(-(24.0 if room < _dist else 3.5) * dt))
	shake = move_toward(shake, 0.0, dt * 1.6)
	var sh := Vector3(randf() - 0.5, randf() - 0.5, 0) * shake * 0.06
	global_transform = Transform3D(rot, from + rot.z * _dist + rot * sh)
	_fov = lerpf(_fov, 70.0 + clampf(p.vel.length() - 3.0, 0.0, 6.0) * 1.7, 1.0 - exp(-4.0 * dt))
	fov = _fov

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
var nach := Basis.IDENTITY      ## so weit hat die Kamera den Blick selbst nachgedreht, main.gd holt es ab
var _seite := 0.0               ## so weit steht sie beim Schneiden rechts neben dem Marder, m
var _lift := 0.0
var _einbrand: Einbrand = null   ## Lichtspuren auf dem Sensor
var _setzt_an := 0.0            ## so lange haelt sie das Ziel nach dem Druecken noch fest, s


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	near = 0.04
	far = 900.0
	fov = _fov
	_cast.radius = 0.13
	_pivot = p.chest.global_position
	if Einbrand.moeglich():
		_einbrand = Einbrand.new()
		var c := Compositor.new()
		c.compositor_effects = [_einbrand]
		compositor = c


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


## Beim Ansetzen rueckt die Kamera zur Seite, und der Koerper dreht sich in den Schnitt. Der Blick dreht sich so mit, dass das
## Fadenkreuz auf der Stelle bleibt, auf die man gezielt hat. schub: so weit wandert dabei der Marder selbst.
func _nachdrehen(seite: float, lift: float, schub: Vector3) -> void:
	var weit := (p.aim_point - global_position).dot(-rot.z) - _dist # vom Marder bis zum Ziel, laengs des Blicks
	var ziel := Vector3(_seite, _lift, -weit) - rot.inverse() * schub
	var rest := ziel.length_squared() - seite * seite - lift * lift
	if weit > 0.3 and rest > 0.09:
		var alt := rot
		rot = (rot * Basis(Quaternion(Vector3(seite, lift, -sqrt(rest)).normalized(), ziel.normalized()))).orthonormalized()
		nach = rot * alt.inverse() * nach


func _process(dt: float) -> void:
	if _einbrand:
		_einbrand.merken()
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
	var war := _pivot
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
	var seite := lerpf(_seite, 0.3 if p.cutting else 0.0, 1.0 - exp(-12.0 * dt))
	if seite > 0.002:
		q.transform.origin = from
		q.motion = rot.x * seite
		seite *= sp.cast_motion(q)[0]
	else:
		seite = 0.0
	_setzt_an = maxf(0.0, _setzt_an - dt) if p.cutting else 0.8
	var haelt := clampf(_setzt_an * 4.0, 0.0, 1.0) if p.cutting else 0.0
	if seite != _seite or haelt > 0.0:
		_nachdrehen(seite, lift, (_pivot - war) * haelt)
	from = _pivot + rot.y * lift + rot.x * seite
	_seite = seite
	_lift = lift
	p.view = rot
	q.transform.origin = from
	q.motion = rot.z * want_d
	var room := maxf(0.45, want_d * sp.cast_motion(q)[0])
	_dist = lerpf(_dist, room, 1.0 - exp(-(24.0 if room < _dist else 3.5) * dt))
	shake = move_toward(shake, 0.0, dt * 1.6)
	var sh := Vector3(randf() - 0.5, randf() - 0.5, 0) * shake * 0.06
	global_transform = Transform3D(rot, from + rot.z * _dist + rot * sh)
	_fov = lerpf(_fov, 70.0 + clampf(p.vel.length() - 3.0, 0.0, 6.0) * 1.7, 1.0 - exp(-4.0 * dt))
	fov = _fov

class_name Player
extends Node3D
## Schiffsmarder in Mikroschwerkraft: "intelligenter Ragdoll".
## Brust und Becken sind echte Starrkoerper mit Gelenk. Die vier Gliedmassen suchen selbst Halt und
## erzeugen dort echte Kraefte (mit Gegenkraft). Die Rueckenduese ist absichtlich schwach.
## Der Spieler gibt nur Richtung und Absicht vor.

enum { FREE, SWING, PLANT, WORK, SHOVE }

const M_CHEST := 34.0
const M_PELVIS := 26.0
const M := M_CHEST + M_PELVIS
const LAYER_WORLD := 1
const LAYER_ITEM := 2
const LAYER_PLAYER := 4

const SPEED := 3.6
const SPEED_SPRINT := 7.2
const SPEED_SLOW := 1.5
const JET := 3.2              ## m/s2: schwach, korrigiert nur
const RETRO := 6.5            ## m/s2: Bremsstoss vor einer Wand
const LEG := 13.0             ## m/s2: stark, aber nur mit Kontakt
const LEG_BRACE := 26.0       ## m/s2: beim Abfangen
const CLEAR := 0.4            ## Wunschabstand zur Wand
const TAIL_N := 10
const TAIL_SEG := 0.1

class Limb:
	var id := 0
	var body: RigidBody3D
	var anchor := Vector3.ZERO
	var front := false
	var side := 1.0
	var l1 := 0.34
	var l2 := 0.34
	var reach := 0.7
	var state := FREE
	var foot := Vector3.ZERO
	var foot_prev := Vector3.ZERO
	var foot_v := Vector3.ZERO
	var normal := Vector3.UP
	var target := Vector3.ZERO
	var from_rel := Vector3.ZERO
	var t := 0.0
	var dur := 0.15
	var on: Node3D
	var local := Vector3.ZERO
	var load := Vector3.ZERO
	var cool := 0.0
	var item: RigidBody3D
	var shove_dir := Vector3.ZERO

	func shoulder() -> Vector3:
		return body.global_transform * anchor

# --- Eingabe (Mensch oder Testbot) -----------------------------------------------
var move := Vector3.ZERO       ## x rechts, y hoch, z hinten, bezogen auf die Blickrichtung
var view := Basis.IDENTITY     ## Blickrichtung der Kamera
var sprint := false
var slow := false
var brake := false
var relax := false
var cutting := false
var aim_point := Vector3.ZERO

# --- Zustand -----------------------------------------------------------------------
var chest: RigidBody3D
var pelvis: RigidBody3D
var limbs: Array[Limb] = []
var time := 0.0
var tick := 0
var vel := Vector3.ZERO
var com := Vector3.ZERO
var goal := Vector3.ZERO
var wish := Vector3.ZERO
var steer := Vector3.ZERO
var tension := 1.0
var stun := 0.0
var ground_n := Vector3.ZERO
var near_n := Vector3.ZERO     ## naechste Flaeche: Normale
var near_d := 9.0
var threat_n := Vector3.ZERO
var threat_d := 99.0
var threat_p := Vector3.ZERO
var centre := Vector3.ZERO
var landing := 0.0             ## 0..1: dreht sich mit den Pfoten zur Wand
var narrow := 0.0              ## 0 frei .. 1 enge Roehre
var jet_a := Vector3.ZERO
var field := Vector3.ZERO
var held: RigidBody3D
var held_size := 0.2
var grip: Node3D               ## festsitzendes Teil, an dem gezerrt wird
var grip_at := Vector3.ZERO    ## Griffpunkt darauf (lokal)
var pull := 0.0                ## Zugkraft in N, geglaettet
var beam_from := Vector3.ZERO
var beam_to := Vector3.ZERO
var beam_hit := false
var beam_depth := 0.5         ## so weit schneidet der Strahl hinter der getroffenen Flaeche weiter
var aim_lock := false         ## auf eine Halterung gerastet: Strahl endet knapp dahinter
var beam_on := false
var beam_n := Vector3.UP
var beam_body: Object
var tail: PackedVector3Array = []
var tail_prev: PackedVector3Array = []   # Verlet-Vorposition
var tail_draw: PackedVector3Array = []   # fuer die Interpolation
var _vel_last := Vector3.ZERO
var _space: PhysicsDirectSpaceState3D
var _probe := PhysicsShapeQueryParameters3D.new()
var _ray := PhysicsRayQueryParameters3D.new()

# Messwerte fuer Tests und Anzeige
var stats := {"hard_hits": 0, "max_hit": 0.0, "plants": 0, "shoves": 0}

signal impact(strength: float, where: Vector3)
signal stepped(where: Vector3, normal: Vector3, force: float)
signal grabbed(item: RigidBody3D)
signal released(item: RigidBody3D)


func _ready() -> void:
	chest = _body(M_CHEST, 0.165, 0.5, Vector3.ZERO)
	pelvis = _body(M_PELVIS, 0.145, 0.42, Vector3(0, 0, 0.47))
	var hs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.12
	hs.shape = sp
	hs.position = Vector3(0, 0.05, -0.4)
	chest.add_child(hs)
	var j := PinJoint3D.new()
	add_child(j)
	j.position = Vector3(0, 0, 0.245)
	j.node_a = j.get_path_to(chest)
	j.node_b = j.get_path_to(pelvis)
	for k in 4:
		var l := Limb.new()
		l.id = k
		l.front = k < 2
		l.side = -1.0 if k % 2 == 0 else 1.0
		l.body = chest if l.front else pelvis
		l.anchor = Vector3(l.side * 0.155, -0.03, -0.1) if l.front else Vector3(l.side * 0.115, -0.03, 0.05)
		l.l1 = 0.34 if l.front else 0.38
		l.l2 = l.l1
		l.reach = l.l1 + l.l2 + 0.02
		l.foot = global_transform * (l.body.position + l.anchor + Vector3(l.side * 0.1, -0.4, 0))
		l.foot_prev = l.foot
		limbs.push_back(l)
	var s := SphereShape3D.new()
	s.radius = 0.2
	_probe.shape = s
	_probe.exclude = [chest.get_rid(), pelvis.get_rid()]
	_ray.exclude = _probe.exclude
	for k in TAIL_N + 1:
		tail.push_back(pelvis.global_transform * Vector3(0, 0.05, 0.2 + k * TAIL_SEG))
	tail_prev = tail.duplicate()
	tail_draw = tail.duplicate()


func _body(m: float, r: float, len_: float, at: Vector3) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.mass = m
	b.position = at
	b.gravity_scale = 0.0
	b.can_sleep = false
	b.continuous_cd = true
	b.collision_layer = LAYER_PLAYER
	b.collision_mask = LAYER_WORLD | LAYER_ITEM
	b.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	b.angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	var pm := PhysicsMaterial.new()
	pm.friction = 0.25
	pm.bounce = 0.05
	b.physics_material_override = pm
	var c := CollisionShape3D.new()
	var cs := CapsuleShape3D.new()
	cs.radius = r
	cs.height = len_
	c.shape = cs
	c.rotation.x = PI * 0.5
	b.add_child(c)
	add_child(b)
	return b


func teleport(at: Vector3, facing: Basis, v := Vector3.ZERO) -> void:
	var from := chest.global_transform
	var to := Transform3D(facing, at)
	var d := to * from.affine_inverse()
	for b: RigidBody3D in [chest, pelvis]:
		b.global_transform = to * Transform3D(Basis.IDENTITY, Vector3.ZERO if b == chest else Vector3(0, 0, 0.47))
		b.linear_velocity = v
		b.angular_velocity = Vector3.ZERO
		b.reset_physics_interpolation()
	for l in limbs:
		l.foot = d * l.foot
		l.foot_prev = l.foot
		l.foot_v = v
		l.state = FREE
	for k in tail.size():
		tail[k] = pelvis.global_transform * Vector3(0, 0.05, 0.2 + k * TAIL_SEG)
	tail_prev = tail.duplicate()
	tail_draw = tail.duplicate()
	vel = v
	_vel_last = v


# =====================================================================================
func _physics_process(dt: float) -> void:
	time += dt
	tick += 1
	_space = get_world_3d().direct_space_state
	com = (chest.global_position * M_CHEST + pelvis.global_position * M_PELVIS) / M
	vel = (chest.linear_velocity * M_CHEST + pelvis.linear_velocity * M_PELVIS) / M
	_feel_impact(dt)
	field = Forces.accel_at(com)
	_push_all(field)
	wish = (view * move).limit_length()
	_sense()
	_set_goal(dt)
	_limbs(dt)
	_jets(dt)
	_orient(dt)
	_carry(dt)
	_tug()
	_beam()
	_tail(dt)
	_vel_last = (chest.linear_velocity * M_CHEST + pelvis.linear_velocity * M_PELVIS) / M


## Beschleunigung auf den ganzen Koerper.
func _push_all(a: Vector3) -> void:
	chest.apply_central_force(a * M_CHEST)
	pelvis.apply_central_force(a * M_PELVIS)


## Harte Stoesse machen schlaff, danach kommt die Spannung zurueck.
func _feel_impact(dt: float) -> void:
	var dv := (vel - _vel_last).length()
	stats.max_hit = maxf(stats.max_hit, dv)
	if dv > 1.6 and time > 0.3:
		stats.hard_hits += 1
		impact.emit(dv, com)
		if dv > 2.4:
			tension = minf(tension, clampf(1.15 - dv * 0.17, 0.05, 1.0))
			stun = clampf(dv * 0.08, 0.15, 0.7)
	if relax:
		tension = move_toward(tension, 0.04, dt * 6.0)
	elif stun > 0.0:
		stun -= dt
	else:
		tension = move_toward(tension, 1.0, dt * 1.5)


# --- Wahrnehmung ----------------------------------------------------------------------

func _cast(from: Vector3, to: Vector3, mask := LAYER_WORLD) -> Dictionary:
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = mask
	return _space.intersect_ray(_ray)


## Kugel entlang motion schieben. Ergebnis: freier Anteil 0..1
func _sweep(from: Vector3, motion: Vector3, r := 0.2, mask := LAYER_WORLD) -> float:
	(_probe.shape as SphereShape3D).radius = r
	_probe.transform = Transform3D(Basis.IDENTITY, from)
	_probe.motion = motion
	_probe.collision_mask = mask
	return _space.cast_motion(_probe)[0]


func _sense() -> void:
	# Gefahr voraus: womit stosse ich in der naechsten halben Sekunde zusammen?
	threat_d = 99.0
	threat_n = Vector3.ZERO
	var sp := vel.length()
	var head := chest.global_position
	if sp > 0.5:
		var look := vel.normalized() * clampf(sp * 0.6, 0.6, 4.5)
		var f := _sweep(head, look, 0.17)
		if f < 1.0:
			var at := head + look * f
			var h := _cast(at, at + vel.normalized() * 0.5)
			if h.is_empty():
				_probe.transform.origin = at + vel.normalized() * 0.04
				_probe.motion = Vector3.ZERO
				h = _space.get_rest_info(_probe)
			if not h.is_empty():
				threat_n = h.normal
				threat_p = h.get("position", h.get("point", at))
				threat_d = f * look.length() + 0.17
	if tick % 2 == 0:
		_feel_walls()
	if tick % 3 == 0:
		_find_way()


## Acht Tastrichtungen quer zur Bewegung: naechste Wand, Roehrenmitte, Enge.
func _feel_walls() -> void:
	var f := wish.normalized() if wish.length() > 0.1 else (vel.normalized() if vel.length() > 0.8 else -chest.global_basis.z)
	var up := chest.global_basis.y
	up = (up - f * up.dot(f))
	up = up.normalized() if up.length() > 0.1 else chest.global_basis.x
	var rt := f.cross(up)
	var dist := PackedFloat32Array()
	near_d = 9.0
	for k in 8:
		var d := up.rotated(f, TAU * k / 8.0)
		var h := _cast(com, com + d * 1.7)
		var len_ := 1.7
		if not h.is_empty():
			len_ = com.distance_to(h.position)
			var bias := len_ - 0.25 * maxf(0.0, d.dot(-up)) # Bauchseite bevorzugt
			if bias < near_d:
				near_d = bias
				near_n = h.normal
		dist.push_back(len_)
	var fh := _cast(com, com + f * 1.5)
	if not fh.is_empty() and com.distance_to(fh.position) < near_d - 0.35:
		near_d = com.distance_to(fh.position)
		near_n = fh.normal
	if near_d > 1.7:
		near_n = Vector3.ZERO
	var c := Vector3.ZERO
	var tight := 0.0
	for k in 4:
		var span := dist[k] + dist[k + 4]
		if span < 2.0:
			var d := up.rotated(f, TAU * k / 8.0)
			c += d * (dist[k] - dist[k + 4]) * 0.5
			tight += 0.34 * smoothstep(2.0, 1.3, span)
	narrow = lerpf(narrow, minf(tight, 1.0), 0.25)
	centre = c
	if rt.is_zero_approx():
		centre = Vector3.ZERO


## Oeffnungen finden: wenn der direkte Weg versperrt ist, leicht zur besten freien Richtung lenken.
func _find_way() -> void:
	if wish.length() < 0.1:
		steer = Vector3.ZERO
		return
	var d := wish.normalized()
	var look := clampf(vel.length() * 0.55 + 0.7, 0.8, 2.6)
	var here := chest.global_position
	var free0 := _sweep(here, d * look, 0.23)
	if free0 >= 0.999:
		steer = steer.lerp(d, 0.6).normalized()
		return
	var best := d
	var best_s := free0 * 1.15 + 0.62
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	for ring in 2:
		var ang := 0.36 if ring == 0 else 0.72
		for k in 8:
			var ax := u.rotated(d, TAU * (k + ring * 0.5) / 8.0)
			var q := d.rotated(ax, ang)
			var open_ := _sweep(here, q * look, 0.23)
			if open_ < 0.85 and open_ < free0 + 0.45:
				continue # keine echte Oeffnung, nur eine schraege Wand
			var s := open_ * 1.15 + q.dot(d) * 0.62 + (q.dot(steer) * 0.22 if steer != Vector3.ZERO else 0.0)
			if s > best_s + 0.03:
				best_s = s
				best = q
	steer = steer.lerp(best, 0.45).normalized() if steer != Vector3.ZERO else best


# --- Absicht ---------------------------------------------------------------------------

func planted() -> int:
	var n := 0
	for l in limbs:
		if l.state == PLANT:
			n += 1
	return n


func has_wish() -> bool:
	return wish.length() > 0.08


func _set_goal(_dt: float) -> void:
	var v := SPEED_SPRINT if sprint else (SPEED_SLOW if slow else SPEED)
	if has_wish():
		var d := steer if steer != Vector3.ZERO else wish.normalized()
		goal = d * v * minf(wish.length(), 1.0)
		if near_n != Vector3.ZERO and narrow < 0.45:
			# Marder laufen gern an Flaechen entlang: sanft in Reichweite der Pfoten ziehen
			var along := 1.0 - absf(d.dot(near_n))
			var away := d.dot(near_n)
			if away < 0.55 and near_d < 1.6:
				goal -= near_n * clampf((near_d - CLEAR) * 2.2, -1.6, 1.3) * along
		goal += centre * 4.0 * narrow
		if near_n != Vector3.ZERO and near_d < 0.6:
			goal -= near_n * minf(0.0, goal.dot(near_n))
	elif brake or cutting:
		goal = Vector3.ZERO
	elif vel.length() < 1.3 and near_d < 1.0:
		goal = Vector3.ZERO # sich festhalten
	else:
		goal = vel          # treiben lassen: der Impuls bleibt erhalten
	# Vor einer Wand nur so schnell sein, wie Duesen und Beine noch abfangen koennen
	var vn := -vel.dot(threat_n)
	var land := 0.0
	if threat_n != Vector3.ZERO and vn > 0.3:
		var ok := sqrt(2.0 * RETRO * maxf(0.0, threat_d - lerpf(0.62, 0.82, narrow))) + lerpf(1.3, 0.9, narrow)
		var into := -goal.dot(threat_n)
		if into > ok and (has_wish() or into > 4.0):
			goal += threat_n * (into - ok)
		if vn > 1.4 and threat_d / vn < 0.75 and narrow < 0.5:
			land = 1.0
	landing = move_toward(landing, land, _dt * (9.0 if land > landing else 3.0))


# --- Gliedmassen -------------------------------------------------------------------------

func _limbs(dt: float) -> void:
	var n := planted()
	var swinging := 0
	ground_n = Vector3.ZERO
	for l in limbs:
		if l.state == SWING:
			swinging += 1
		if l.state == PLANT:
			ground_n += l.normal
	if n > 0:
		ground_n = (ground_n / n)
	# Welche Beschleunigung sollen die Beine liefern?
	var need := (goal - vel) * 9.0
	if goal != vel:
		need -= field
	var cap := LEG * (1.35 if sprint else 1.0)
	need = need.limit_length(cap)
	for l in limbs:
		l.foot_prev = l.foot
		l.t += dt
		l.cool -= dt
		l.load = Vector3.ZERO
		if tension < 0.3 and l.state != FREE and l.state != WORK:
			l.state = FREE
			l.cool = 0.25
		match l.state:
			FREE:
				_limb_float(l, dt)
				if l.cool <= 0.0 and tension > 0.45 and (tick + l.id) % 2 == 0:
					if not _try_shove(l):
						var urgent := threat_d < 1.2 and vel.dot(threat_n) < -0.8
						if urgent or swinging < 2:
							if _find_hold(l):
								swinging += 1
			SWING:
				_limb_swing(l, dt)
			PLANT:
				_limb_push(l, need, n)
			SHOVE:
				_limb_shove(l, dt)
			WORK:
				pass # Hand wird von _carry() oder _beam() gefuehrt


func _rest_pose(l: Limb) -> Vector3:
	var fast := smoothstep(0.6, 3.5, vel.length()) * (1.0 - narrow * 0.25)
	var paddle := sin(time * 2.1 + l.id * 1.9) * 0.035
	var a: Vector3
	var b: Vector3
	if l.front:
		a = Vector3(l.side * 0.13, -0.34 + paddle, -0.26)
		b = Vector3(l.side * 0.04, -0.2 + paddle, -0.5 + l.side * 0.07)
	else:
		a = Vector3(l.side * 0.12, -0.42 + paddle, 0.14)
		b = Vector3(l.side * 0.05, -0.16 + paddle, 0.6 + l.side * 0.06)
	return a.lerp(b, fast)


## Freies Glied: federt weich zur Ruhehaltung und schleppt nach (schlaff bei wenig Spannung).
func _limb_float(l: Limb, dt: float) -> void:
	var s := l.shoulder()
	var want := s + l.body.global_basis * _rest_pose(l)
	var base := _vel_at(l.body, s)
	var k := lerpf(3.0, 130.0, tension * tension)
	var c := lerpf(1.6, 17.0, tension)
	l.foot_v += ((want - l.foot) * k - (l.foot_v - base) * c + field * 0.6) * dt
	var to := l.foot + l.foot_v * dt
	var h := _cast(s, to + (to - s).normalized() * 0.05)
	if not h.is_empty():
		var p: Vector3 = h.position + h.normal * 0.035
		l.foot_v = (l.foot_v - h.normal * minf(0.0, (l.foot_v - base).dot(h.normal)))
		to = p
	l.foot = s + (to - s).limit_length(l.reach)
	l.normal = l.normal.lerp(l.body.global_basis.y, 0.15).normalized()


func _vel_at(b: RigidBody3D, p: Vector3) -> Vector3:
	return b.linear_velocity + b.angular_velocity.cross(p - b.global_position)


## Halt suchen: ein paar Tastrichtungen, der nuetzlichste Punkt gewinnt.
func _find_hold(l: Limb) -> bool:
	var want_move := has_wish()
	var danger := threat_d < maxf(1.0, vel.length() * 0.45) and vel.dot(threat_n) < -0.6
	if not want_move and not danger and vel.length() > 1.6 and not brake:
		return false
	if near_d > 1.35 and not danger:
		return false
	var b := l.body.global_basis
	var dur := lerpf(0.2, 0.11, clampf(vel.length() / 6.0, 0.0, 1.0))
	var s := l.shoulder() + vel * dur * 0.9
	var out := (b.x * l.side * 0.75 - b.y * 0.8).normalized()
	var trav := goal.normalized() if want_move else (vel.normalized() if vel.length() > 0.3 else Vector3.ZERO)
	var ahead := 0.75 if l.front else 0.35
	var dirs := [out + trav * ahead, -b.y + trav * ahead, b.x * l.side + trav * ahead, out + (-b.z if l.front else b.z) * 0.5]
	if near_n != Vector3.ZERO:
		dirs.push_back(-near_n + trav * ahead)
		dirs.push_back(-near_n + b.x * l.side * 0.45)
	if danger:
		dirs.push_back(-threat_n + b.x * l.side * 0.3 + b.y * (0.2 if l.front else -0.3))
		dirs.push_back(-threat_n + vel.normalized() * 0.5)
	if want_move and not l.front:
		dirs.push_back(-trav + out * 0.6)
	var best := 0.35
	var hit := {}
	for d: Vector3 in dirs:
		if d.length() < 0.05:
			continue
		var h := _cast(s, s + d.normalized() * l.reach * 0.97)
		if h.is_empty():
			continue
		var hn: Vector3 = h.normal
		var r: Vector3 = h.position - s
		var len_ := r.length()
		if len_ < 0.14:
			continue
		var score := 0.7 - absf(len_ / l.reach - 0.72) * 0.8
		score -= maxf(0.0, 0.45 - hn.dot(-r / len_)) * 1.2     # streifender Kontakt haelt schlecht
		score -= maxf(0.0, -(b.inverse() * r).x * l.side - 0.06) * 2.6  # Beine nicht ueberkreuzen
		if want_move:
			score += maxf(0.0, trav.dot(hn)) * 0.7             # Abstossen moeglich
			score += clampf(r.dot(trav) / l.reach, -0.3, 0.7) * (0.8 if l.front else 0.5)
		if danger:
			score += maxf(0.0, -vel.normalized().dot(hn)) * 1.1
		for o in limbs:
			if o != l and (o.state == PLANT or o.state == SWING) and o.target.distance_to(h.position) < 0.16:
				score -= 0.5
		if score > best:
			best = score
			hit = h
	if hit.is_empty():
		l.cool = 0.05
		return false
	l.state = SWING
	l.t = 0.0
	l.dur = dur if not danger else minf(dur, 0.1)
	l.target = hit.position + hit.normal * 0.02
	l.normal = hit.normal
	l.on = hit.collider
	l.local = l.on.global_transform.affine_inverse() * l.target
	l.from_rel = l.foot - l.shoulder()
	return true


func _limb_swing(l: Limb, _dt: float) -> void:
	if not is_instance_valid(l.on):
		l.state = FREE
		return
	l.target = l.on.global_transform * l.local
	var s := l.shoulder()
	var u := clampf(l.t / l.dur, 0.0, 1.0)
	var e := u * u * (3.0 - 2.0 * u)
	l.foot = (s + l.from_rel).lerp(l.target, e) + l.normal * sin(PI * u) * 0.07
	l.foot = s + (l.foot - s).limit_length(l.reach)
	l.foot_v = vel
	if u >= 1.0:
		if s.distance_to(l.target) <= l.reach * 1.02:
			l.state = PLANT
			l.t = 0.0
			l.foot = l.target
			stats.plants += 1
			stepped.emit(l.foot, l.normal, maxf(0.0, -vel.dot(l.normal)))
		else:
			l.state = FREE
			l.cool = 0.04


## Glied mit Halt: druecken, ziehen, abfedern. Die Gegenkraft geht in das, woran es sich haelt.
func _limb_push(l: Limb, need: Vector3, n: int) -> void:
	if not is_instance_valid(l.on):
		l.state = FREE
		return
	l.target = l.on.global_transform * l.local
	l.foot = l.target
	var s := l.shoulder()
	var r := s - l.foot
	var len_ := r.length()
	var trav := goal.normalized() if goal.length() > 0.2 else Vector3.ZERO
	var done := len_ > l.reach * 1.0
	if has_wish():
		done = done or (len_ > l.reach * 0.88 and r.dot(trav) > 0.0) or (l.t > 0.9 and grip == null)
	elif len_ < 0.12:
		done = true
	if done:
		l.state = FREE
		l.cool = 0.02
		return
	var nn := l.normal
	var v_rel := vel
	var rb := l.on as RigidBody3D
	if rb:
		v_rel -= rb.linear_velocity
	var a := need / maxf(n, 1.0)
	# Strebe: Abstand zur Flaeche halten und Aufprall ueber den ganzen Beinweg abbauen
	var h := r.dot(nn)
	var vn := v_rel.dot(nn)
	if h < CLEAR:
		a += nn * maxf(0.0, (CLEAR - h) * 55.0 - vn * 9.0) / maxf(n, 1.0)
	if vn < -0.7:
		a += nn * minf(LEG_BRACE, vn * vn / (2.0 * maxf(h - 0.2, 0.06))) / maxf(n, 1.0)
	# Krallen und Haftpolster: ziehen geht, aber schwaecher als druecken
	var an := a.dot(nn)
	var at := a - nn * an
	an = clampf(an, -LEG * 0.4, LEG_BRACE)
	at = at.limit_length(LEG * 0.95)
	var f := (nn * an + at) * M * tension * (1.15 if not l.front else 0.9)
	f = f.limit_length(1100.0)
	if rb:
		f = f.limit_length(rb.mass * 14.0)
		rb.apply_force(-f, l.foot - rb.global_position)
	l.load = f
	var share := 0.62 if l.front else 0.38
	chest.apply_force(f * share, (s - chest.global_position) * 0.22 if l.front else Vector3.ZERO)
	pelvis.apply_force(f * (1.0 - share), (s - pelvis.global_position) * 0.22 if not l.front else Vector3.ZERO)


# --- Hindernisse aus dem Weg raeumen -----------------------------------------------------

func _try_shove(l: Limb) -> bool:
	if not l.front or vel.length() < 0.35 and not has_wish():
		return false
	var d := (goal if goal.length() > 0.3 else vel).normalized()
	var from := chest.global_position
	var look := clampf(vel.length() * 0.45 + 0.75, 0.8, 1.9)
	var f := _sweep(from, d * look, 0.26, LAYER_ITEM)
	if f >= 1.0:
		return false
	_probe.transform.origin = from + d * (look * f + 0.05)
	_probe.motion = Vector3.ZERO
	var hit := _space.get_rest_info(_probe)
	if hit.is_empty():
		return false
	var it := instance_from_id(hit.collider_id) as RigidBody3D
	if it == null or it == held or it.freeze or it.mass > 40.0:
		return false
	for o in limbs:
		if o != l and o.item == it and o.state == SHOVE:
			return false
	if l.shoulder().distance_to(it.global_position) > l.reach + 0.35:
		return false
	var off := it.global_position - from
	off -= d * off.dot(d)
	var lat := off.normalized() if off.length() > 0.04 else chest.global_basis.x * l.side
	# die Pfote nehmen, die auf der richtigen Seite liegt
	if lat.dot(chest.global_basis.x) * l.side < -0.35:
		return false
	l.state = SHOVE
	l.t = 0.0
	l.item = it
	l.shove_dir = (lat + (-d) * 0.35 - near_n * 0.0).normalized()
	l.from_rel = l.foot - l.shoulder()
	stats.shoves += 1
	return true


func _limb_shove(l: Limb, _dt: float) -> void:
	var it := l.item
	if not is_instance_valid(it) or l.t > 0.55:
		l.state = FREE
		l.item = null
		l.cool = 0.05
		return
	var s := l.shoulder()
	var h := _cast(s, it.global_position, LAYER_ITEM)
	var p: Vector3 = h.position if not h.is_empty() and h.collider == it else it.global_position
	var u := clampf(l.t / 0.12, 0.0, 1.0)
	l.foot = s + ((s + l.from_rel).lerp(p, u) - s).limit_length(l.reach)
	l.normal = (s - p).normalized()
	l.foot_v = vel
	if u >= 1.0 and s.distance_to(p) < l.reach + 0.12:
		var v_goal := vel * 0.35 + l.shove_dir * 1.9
		var f := (v_goal - it.linear_velocity) * it.mass * 11.0
		f = f.limit_length(320.0)
		it.apply_force(f, (p - it.global_position) * 0.35)
		chest.apply_central_force(-f)
		l.load = -f


# --- Duesen und Ausrichtung ------------------------------------------------------------------

func _jets(_dt: float) -> void:
	var support := planted() / 4.0
	var a := (goal - vel) * 3.2
	if brake or cutting:
		a -= field # beim Schneiden und Bremsen gegen Sog und Schwerkraft halten
	var cap := JET * (1.5 if sprint else 1.0) * (1.0 - support * 0.75) * tension
	if goal == vel:
		a = -vel * 0.02 # Restdrift kaum merklich ausgleichen
		cap = 0.1
	elif not has_wish() and not brake and not cutting:
		cap *= 0.6
	if threat_n != Vector3.ZERO and (goal - vel).dot(threat_n) > 0.5 and vel.dot(threat_n) < -1.0:
		cap = maxf(cap, RETRO * tension)
	jet_a = a.limit_length(cap)
	_push_all(jet_a)


func _orient(dt: float) -> void:
	var cam_f := -view.z
	var cam_u := view.y
	var f := -chest.global_basis.z
	var want_f := f
	if grip:
		want_f = (grip.global_transform * grip_at - chest.global_position).normalized()
	elif cutting or (held and not has_wish()):
		want_f = (aim_point - chest.global_position).normalized() if cutting else cam_f
	elif has_wish():
		var d := goal.normalized() if goal.length() > 0.3 else wish.normalized()
		var fw := d.dot(cam_f)
		if fw > -0.35:
			want_f = (d + cam_f * 0.35 * (1.0 - narrow)).normalized()
		else:
			want_f = cam_f # rueckwaerts: Blick nach vorn behalten
		if narrow > 0.5:
			want_f = d if fw > -0.35 else -d
	elif vel.length() > 1.5:
		want_f = f.lerp(vel.normalized() if vel.normalized().dot(f) > -0.2 else f, 0.3).normalized()
	var want_u := cam_u
	if ground_n.length() > 0.45:
		want_u = cam_u.lerp(ground_n.normalized(), 0.82)
	elif near_n != Vector3.ZERO and near_d < 1.0 and narrow < 0.5:
		want_u = cam_u.lerp(near_n, 0.55)
	if field.length() > 1.0:
		want_u = want_u.lerp(-field.normalized(), 0.4)
	if landing > 0.0:
		# Bauch und Pfoten zur Wand, Kopf dorthin, wo er vorher schon oben war
		var lf := cam_u - threat_n * cam_u.dot(threat_n)
		if lf.length() < 0.3:
			lf = f - threat_n * f.dot(threat_n)
		want_f = want_f.lerp(lf.normalized(), landing).normalized()
		want_u = want_u.lerp(threat_n, landing)
	want_u -= want_f * want_u.dot(want_f)
	if want_u.length() < 0.15:
		want_u = chest.global_basis.y
	var tgt := Basis.looking_at(want_f, want_u)
	# Der freie Schwanz hilft beim Drehen
	var tail_help := lerpf(1.35, 1.0, narrow)
	_turn(chest, tgt, 46.0, 11.5, 34.0 * tail_help, dt)
	# Das Becken folgt der Wirbelsaeule
	var spine := (chest.global_transform * Vector3(0, 0, 0.2) - pelvis.global_position)
	var pf := (spine.normalized() * 0.6 - chest.global_basis.z).normalized()
	var pu := chest.global_basis.y
	pu -= pf * pu.dot(pf)
	_turn(pelvis, Basis.looking_at(pf, pu.normalized()), 30.0, 9.0, 30.0, dt)


func _turn(b: RigidBody3D, tgt: Basis, kp: float, kd: float, cap: float, dt: float) -> void:
	var q := (tgt.orthonormalized() * b.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	var ang := 2.0 * acos(clampf(q.w, -1.0, 1.0))
	var ax := Vector3(q.x, q.y, q.z)
	ax = ax.normalized() if ax.length() > 0.0001 else Vector3.ZERO
	var t := tension * tension
	var a := (ax * ang * kp * t - b.angular_velocity * kd * maxf(t, 0.05)).limit_length(cap)
	b.angular_velocity += a * dt


# --- Greifen, Tragen, Werfen ---------------------------------------------------------------------

func grab(it: RigidBody3D, size: float) -> void:
	if held:
		drop()
	held = it
	held_size = size
	it.add_collision_exception_with(chest)
	it.add_collision_exception_with(pelvis)
	it.sleeping = false
	grabbed.emit(it)


func drop() -> void:
	if held == null:
		return
	var it := held
	held = null
	for l in limbs:
		if l.state == WORK:
			l.state = FREE
			l.cool = 0.1
	if is_instance_valid(it):
		# erst wieder kollidieren, wenn Abstand da ist
		var tw := create_tween()
		tw.tween_interval(0.45)
		tw.tween_callback(func() -> void:
			if is_instance_valid(it) and it != held:
				it.remove_collision_exception_with(chest)
				it.remove_collision_exception_with(pelvis))
		released.emit(it)


func throw_held(dir: Vector3) -> void:
	if held == null:
		return
	var it := held
	var v := minf(11.0, sqrt(2.0 * 260.0 / it.mass))
	drop()
	it.apply_central_impulse(dir * v * it.mass)
	_impulse(-dir * v * it.mass) # Rueckstoss: der Impuls bleibt erhalten


func _impulse(p: Vector3) -> void:
	chest.apply_central_impulse(p * M_CHEST / M)
	pelvis.apply_central_impulse(p * M_PELVIS / M)
	_vel_last += p / M


func hands_needed() -> int:
	if held == null:
		return 0
	return 1 if held.mass < 4.0 and held_size < 0.32 else 2


func _carry(_dt: float) -> void:
	if held and not is_instance_valid(held):
		held = null
	if held == null:
		for l in limbs:
			if l.state == WORK and not cutting and grip == null:
				l.state = FREE
		return
	var two := hands_needed() == 2
	var b := chest.global_transform
	var hold := b * (Vector3(0, -0.2 - held_size * 0.25, -0.42 - held_size * 0.5) if two else Vector3(-0.17, -0.2, -0.45))
	var err := hold - held.global_position
	if err.length() > 2.2 and tension < 0.4 or err.length() > 4.0:
		drop()
		return
	var vr := _vel_at(chest, hold) - held.linear_velocity
	var f := (err * 60.0 + vr * 13.0) * held.mass
	f = f.limit_length(620.0 * maxf(tension, 0.15))
	held.apply_central_force(f)
	_push_all(-f / M)
	held.angular_velocity = held.angular_velocity.lerp(chest.angular_velocity, 0.12)
	for l in limbs:
		if not l.front or (l.side > 0.0 and not two):
			continue
		if l.side > 0.0 and cutting:
			continue
		l.state = WORK
		var s := l.shoulder()
		var side_pt := held.global_position + (b.basis.x * l.side * held_size * 0.62 if two else -b.basis.y * held_size * 0.3)
		var h := _cast(side_pt + (side_pt - held.global_position) * 1.5, held.global_position, LAYER_ITEM)
		var p: Vector3 = h.position if not h.is_empty() and h.collider == held else side_pt
		l.foot = l.foot.lerp(p, 0.4)
		l.foot = s + (l.foot - s).limit_length(l.reach)
		l.normal = (p - held.global_position).normalized() if p.distance_to(held.global_position) > 0.01 else b.basis.y
		l.foot_v = vel


# --- Zerren und Abreissen ------------------------------------------------------------------------------

func take_hold(n: Node3D, at: Vector3) -> void:
	drop()
	grip = n
	grip_at = n.global_transform.affine_inverse() * at
	pull = 0.0


func let_go() -> void:
	grip = null
	pull = 0.0
	for l in limbs:
		if l.front and l.state == WORK:
			l.state = FREE


## Beide Haende am Teil. Die Arme sind eine Feder: was Beine und Duese gegen sie aufbringen, zieht an der Befestigung.
func _tug() -> void:
	if grip == null:
		return
	if not is_instance_valid(grip) or tension < 0.3:
		let_go()
		return
	var at := grip.global_transform * grip_at
	var err := at - chest.global_transform * Vector3(0, -0.12, -0.6)
	if err.length() > 2.2:
		let_go()
		return
	var f := (err * 2600.0 - vel * 420.0).limit_length(1100.0)
	_push_all(f / M)
	var along := maxf(0.0, f.dot((at - chest.global_position).normalized())) if has_wish() else 0.0
	pull = lerpf(pull, along, 0.12)
	for l in limbs:
		if l.front:
			l.state = WORK
			var s := l.shoulder()
			l.foot = l.foot.lerp(s + (at + chest.global_basis.x * l.side * 0.09 - s).limit_length(l.reach), 0.4)
			l.normal = chest.global_basis.y
			l.foot_v = vel


# --- Plasmaschneider --------------------------------------------------------------------------------

func _beam() -> void:
	var l := limbs[1]
	if not cutting or tension < 0.4:
		if l.state == WORK and held == null and grip == null:
			l.state = FREE
		beam_hit = false
		beam_on = false
		return
	l.state = WORK
	var s := l.shoulder()
	var d := (aim_point - s).normalized()
	var arm := reach_to(s, d)
	l.foot = l.foot.lerp(s + d * (arm - 0.08), 0.4)
	l.normal = chest.global_basis.y
	l.foot_v = vel
	beam_from = l.foot + d * 0.08
	beam_on = l.foot.distance_to(s) > (arm - 0.08) * 0.7 and l.foot.distance_to(s) < arm + 0.05
	# bis einen halben Meter hinter die getroffene Flaeche, hoechstens 2.6 m weit
	var h := _cast(beam_from, beam_from + d * 2.4, LAYER_WORLD | LAYER_ITEM)
	beam_hit = not h.is_empty()
	if beam_hit:
		beam_n = h.normal
		beam_body = h.collider
	beam_to = h.position + d * beam_depth if beam_hit else beam_from + d * 2.0
	if aim_lock:
		beam_to = aim_point + d * 0.08
	_push_all(-d * 0.12)


## So weit streckt der Marder den Arm mit dem Schneider. In engen Schaechten zieht er ihn ein, sonst laege die Spitze
## hinter der Wand, die er schneiden will.
func reach_to(s: Vector3, d: Vector3) -> float:
	var h := _cast(s, s + d * 0.85, LAYER_WORLD | LAYER_ITEM)
	return 0.64 if h.is_empty() else clampf(s.distance_to(h.position) - 0.16, 0.12, 0.64)


# --- Schwanz ------------------------------------------------------------------------------------------

func _tail(dt: float) -> void:
	tail_draw = tail.duplicate()
	var pb := pelvis.global_basis
	var base := pelvis.global_transform * Vector3(0, 0.045, 0.2)
	var w := pb.inverse() * chest.angular_velocity
	var lean := chest.global_basis.y.cross(view.y).dot(chest.global_basis.z) # Rollfehler: Schwanz haelt dagegen
	var yaw := clampf(-w.y * 0.085 + lean * 0.1 + sin(time * 1.6) * 0.035, -0.34, 0.34)
	var pitch := clampf(-w.x * 0.07 + 0.06, -0.3, 0.3)
	var dir := Basis(pb.x, 0.28 * (1.0 - narrow)) * pb.z
	tail[0] = base
	tail_prev[0] = base
	var tgt := base
	var bv := pelvis.linear_velocity * dt
	for i in range(1, tail.size()):
		var wave := sin(time * 2.6 - i * 0.7) * 0.045
		dir = dir.rotated(pb.y, yaw + wave).rotated(pb.x, -pitch * 0.5)
		tgt += dir * TAIL_SEG
		var p := tail[i]
		var v := p - tail_prev[i]
		tail_prev[i] = p
		p += bv + (v - bv) * 0.93 + field * dt * dt * 0.6
		p += (tgt - p) * (0.2 * (1.0 - 0.55 * i / tail.size())) * maxf(tension, 0.06)
		p = tail[i - 1] + (p - tail[i - 1]).normalized() * TAIL_SEG
		if i % 2 == tick % 2:
			var h := _cast(tail[i - 1], p + (p - tail[i - 1]) * 0.4)
			if not h.is_empty():
				p = h.position + h.normal * 0.05
		tail[i] = p

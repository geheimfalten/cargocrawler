extends SceneTree
## Misst, wie ruhig sich der Marder bewegt. Ohne Fenster, fester Zeitschritt:
##   godot --headless --fixed-fps 60 --path . -s tools/ragdollmass.gd -- [slalom wand schacht kisten aufprall greifen]
## Taille: Winkel zwischen Brust und Becken (Beugen, Seite, Verdrehen) und Zittern (Aenderung der Relativdrehung je Tick).
## Pfoten: Sprung = Pfotentempo gegen die Schulter ueber 12 m/s im freien oder schwingenden Zustand.
var p: Player
var t := 0.0
var sc := ""
var boxes: Array[RigidBody3D] = []
var lim := 10.0
var done := false
var m := {}
var w_prev := Vector3.ZERO
var wc_prev := Vector3.ZERO
var rel_prev := Vector3.ZERO
var s_prev: Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var f_prev: Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var n := 0
var tail_prev: PackedVector3Array = []


func wall(c: Vector3, s: Vector3) -> void:
	var b := StaticBody3D.new()
	var sh := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = s
	sh.shape = bx
	b.add_child(sh)
	b.position = c
	root.add_child(b)


func tube(z0: float, z1: float, w: float) -> void:
	var l := absf(z1 - z0)
	var z := (z0 + z1) * 0.5
	wall(Vector3(w * 0.5 + 0.1, 0, z), Vector3(0.2, w + 0.4, l))
	wall(Vector3(-w * 0.5 - 0.1, 0, z), Vector3(0.2, w + 0.4, l))
	wall(Vector3(0, w * 0.5 + 0.1, z), Vector3(w + 0.4, 0.2, l))
	wall(Vector3(0, -w * 0.5 - 0.1, z), Vector3(w + 0.4, 0.2, l))


func crate(at: Vector3, mass: float, s: float) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.mass = mass
	b.gravity_scale = 0
	b.collision_layer = 2
	b.collision_mask = 7
	b.position = at
	var sh := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3.ONE * s
	sh.shape = bx
	b.add_child(sh)
	root.add_child(b)
	boxes.push_back(b)
	return b


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	sc = args[0]
	p = Player.new()
	match sc:
		"slalom": pass
		"wand": wall(Vector3(0, 0, -16), Vector3(30, 30, 0.4))
		"schacht":
			tube(3, -12, 1.2)
			wall(Vector3(0, 0, -13.3), Vector3(1.6, 1.6, 0.2))
			wall(Vector3(0, -0.7, -12.6), Vector3(1.6, 0.2, 1.4))
			for x: float in [-0.7, 0.7]:
				wall(Vector3(x, 3, -12.6), Vector3(0.2, 7.4, 1.4))
			wall(Vector3(0, 4.2, -13.3), Vector3(1.6, 7.0, 0.2))
			wall(Vector3(0, 3.7, -11.9), Vector3(1.6, 6.0, 0.2))
		"kisten":
			tube(3, -30, 2.4)
			for k in 7:
				crate(Vector3(sin(k * 2.3) * 0.35, cos(k * 1.7) * 0.35, -4 - k * 3.2), 3.0 + k, 0.45)
		"aufprall": wall(Vector3(0, 0, -9), Vector3(20, 20, 0.4))
		"greifen":
			tube(3, -30, 2.4)
			crate(Vector3(0, -0.2, -2.0), 12.0, 0.4)
	root.add_child(p)
	for k in ["max_bend", "max_side", "max_twist", "zit_sum", "zit_max", "acc_max", "acc_sum", "spruenge", "sprung_max", "streck", "frei_ticks", "arm_zit", "arm_max", "tail_max", "tail_sum", "ang_sum", "ang_max"]:
		m[k] = 0.0


func _rel() -> Vector3:
	var q := (p.chest.global_basis.orthonormalized().inverse() * p.pelvis.global_basis.orthonormalized()).get_rotation_quaternion()
	var v := Player.waist_angles(q)
	return Vector3(rad_to_deg(v.x), rad_to_deg(v.y), rad_to_deg(v.z)) # Beugen, Seite, Verdrehen


func _physics_process(dt: float) -> bool:
	if not p.is_node_ready():
		return false
	t += dt
	p.view = Basis.IDENTITY
	p.move = Vector3.ZERO
	match sc:
		"slalom":
			lim = 10.0
			# vorwaerts, Blick pendelt: harte Kurven, Sprint ab 5 s, Pause bei 8 s
			p.view = Basis(Vector3.UP, sin(t * 1.6) * 1.0) * Basis(Vector3.RIGHT, sin(t * 1.1) * 0.5)
			p.move = Vector3(0, 0, -1) if t < 8.0 else Vector3.ZERO
			p.sprint = t > 5.0
			p.brake = t > 8.0
		"wand":
			lim = 7.0
			p.move = Vector3(0, 0, -1)
			p.sprint = true
		"schacht":
			lim = 12.0
			p.sprint = false
			if p.com.z > -12.0 and p.com.y < 0.6:
				p.move = Vector3(0, 0, -1)
			else:
				p.view = Basis(Vector3.RIGHT, PI * 0.47)
				p.move = Vector3(0, 0, -1)
			if p.com.y > 5.5:
				done = true
		"kisten":
			lim = 12.0
			p.move = Vector3(0, 0, -1)
			if p.com.z < -27.0:
				done = true
		"aufprall":
			lim = 4.0
			if t < 0.05:
				p.teleport(Vector3.ZERO, Basis.IDENTITY, Vector3(0, 0, -11.0))
			p.relax = true
		"greifen":
			lim = 6.0
			if absf(t - 0.5) < 0.009:
				p.grab(boxes[0], 0.4)
			p.move = Vector3(0, 0, -1) if t < 3.0 else Vector3.ZERO
			if absf(t - 3.5) < 0.009:
				p.throw_held(Vector3(0, 0, -1))
	_messen(dt)
	if t > lim or done or not p.com.is_finite():
		_bericht()
		return true
	return false


func _messen(dt: float) -> void:
	var r := _rel()
	m.max_bend = maxf(m.max_bend, absf(r.x))
	m.max_side = maxf(m.max_side, absf(r.y))
	m.max_twist = maxf(m.max_twist, absf(r.z))
	var w := p.pelvis.angular_velocity - p.chest.angular_velocity
	if t > 0.3:
		n += 1
		var z := (w - w_prev).length()
		m.zit_sum += z * z
		if z > 1.0 and OS.get_cmdline_user_args().size() > 1:
			print("   z %.2f t %.2f halt %d land %.2f tens %.2f stun %.2f vel %.1f wchest %.2f wpelv %.2f" % [z, t, p.planted(), p.landing, p.tension, p.stun, p.vel.length(), p.chest.angular_velocity.length(), p.pelvis.angular_velocity.length()])
		m.zit_max = maxf(m.zit_max, z)
		var wc := p.chest.angular_velocity
		var ac := (wc - wc_prev).length() / dt
		m.acc_sum += ac * ac
		m.acc_max = maxf(m.acc_max, ac)
		m.ang_sum += wc.length() * wc.length()
		m.ang_max = maxf(m.ang_max, wc.length())
		for k in 4:
			var l := p.limbs[k]
			var s := l.shoulder()
			if l.state == Player.FREE or l.state == Player.SWING:
				var d0: Vector3 = f_prev[k] - s_prev[k]
				var vrel: float = ((l.foot - s) - d0).length() / dt
				m.frei_ticks += 1
				if vrel > 12.0:
					m.spruenge += 1
					if OS.get_cmdline_user_args().size() > 1:
						print("   sprung %.1f m/s limb %d state %d t %.2f dist %.2f reach %.2f vs %.1f" % [vrel, k, l.state, t, (l.foot - s).length(), l.reach, p.vel.length()])
				m.sprung_max = maxf(m.sprung_max, vrel)
				if (l.foot - s).length() > l.reach * 0.97:
					m.streck += 1
			# Zittern der Pfote: Beschleunigungsaenderung im Schulterbezug
		if tail_prev.size() > 0:
			var tl := 0.0
			for k in range(1, p.tail.size()):
				tl = maxf(tl, (p.tail[k] - tail_prev[k]).length() / dt)
			m.tail_max = maxf(m.tail_max, tl)
			m.tail_sum += tl
	for k in 4:
		s_prev[k] = p.limbs[k].shoulder()
		f_prev[k] = p.limbs[k].foot
	w_prev = w
	wc_prev = p.chest.angular_velocity
	rel_prev = r
	tail_prev = p.tail.duplicate()


func _bericht() -> void:
	var nn := maxf(n, 1)
	print("== %s %s %.1f s | Ende %s v %.2f | Stoesse %d (max %.1f) Tritte %d" % [sc, "ZIEL" if done else "Zeit", t, p.com.snapped(Vector3.ONE * 0.1), p.vel.length(), p.stats.hard_hits, p.stats.max_hit, p.stats.plants])
	print("   Taille max: beugen %.1f  seite %.1f  verdrehen %.1f Grad | Zittern eff %.3f max %.2f rad/s" % [m.max_bend, m.max_side, m.max_twist, sqrt(m.zit_sum / nn), m.zit_max])
	print("   Brust: Drehbeschl. eff %.1f max %.0f rad/s2 | Drehtempo eff %.2f max %.2f" % [sqrt(m.acc_sum / nn), m.acc_max, sqrt(m.ang_sum / nn), m.ang_max])
	print("   Pfoten: Spruenge %d von %d Ticks, max %.1f m/s, gestreckt %d | Schwanz max %.1f m/s mittel %.2f" % [m.spruenge, m.frei_ticks, m.sprung_max, m.streck, m.tail_max, m.tail_sum / nn])

extends SceneTree
## Bewegungstest ohne Fenster, mit festem Zeitschritt: godot --headless --fixed-fps 60 --path . -s tools/test_move.gd -- NAME
var p: Player
var t := 0.0
var name_ := ""
var log_: Array = []
var boxes: Array[RigidBody3D] = []
var p0 := Vector3.ZERO
var lim := 12.0
var done := false
var maxgap := 0.0
var seen_plants := 0

func wall(c: Vector3, s: Vector3) -> void:
	var b := StaticBody3D.new()
	var sh := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = s
	sh.shape = bx
	b.add_child(sh)
	b.position = c
	root.add_child(b)

func tube(z0: float, z1: float, w: float, c := Vector3.ZERO) -> void:
	var l := absf(z1 - z0)
	var z := (z0 + z1) * 0.5
	wall(c + Vector3(w * 0.5 + 0.1, 0, z), Vector3(0.2, w + 0.4, l))
	wall(c + Vector3(-w * 0.5 - 0.1, 0, z), Vector3(0.2, w + 0.4, l))
	wall(c + Vector3(0, w * 0.5 + 0.1, z), Vector3(w + 0.4, 0.2, l))
	wall(c + Vector3(0, -w * 0.5 - 0.1, z), Vector3(w + 0.4, 0.2, l))

func crate(at: Vector3, m: float, s: float) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.mass = m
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
	name_ = OS.get_cmdline_user_args()[0]
	p = Player.new()
	match name_:
		"gang": tube(3, -40, 2.4)
		"schacht", "schachtsprint":
			tube(3, -12, 1.2)
			# Knick nach oben, dann weiter
			wall(Vector3(0, 0, -13.3), Vector3(1.6, 1.6, 0.2))
			wall(Vector3(0, -0.7, -12.6), Vector3(1.6, 0.2, 1.4))
			for x: float in [-0.7, 0.7]: wall(Vector3(x, 3, -12.6), Vector3(0.2, 7.4, 1.4))
			wall(Vector3(0, 4.2, -13.3), Vector3(1.6, 7.0, 0.2))
			wall(Vector3(0, 3.7, -11.9), Vector3(1.6, 6.0, 0.2))
		"wand", "treiben": wall(Vector3(0, 0, -9), Vector3(20, 20, 0.4))
		"aufprall": wall(Vector3(0, 0, -9), Vector3(20, 20, 0.4))
		"kisten":
			tube(3, -30, 2.4)
			for k in 7: crate(Vector3(sin(k * 2.3) * 0.35, cos(k * 1.7) * 0.35, -4 - k * 3.2), 3.0 + k, 0.45)
		"impuls": crate(Vector3(0, -0.2, -0.95), 12.0, 0.4)
		"halten": wall(Vector3(0, -0.75, 0), Vector3(10, 0.3, 10))
		"drift": pass
	root.add_child(p)

func total_p() -> Vector3:
	var s := p.chest.linear_velocity * p.chest.mass + p.pelvis.linear_velocity * p.pelvis.mass
	for b in boxes: s += b.linear_velocity * b.mass
	return s

func _physics_process(dt: float) -> bool:
	if not p.is_node_ready(): return false
	t += dt
	p.view = Basis.IDENTITY
	p.move = Vector3.ZERO
	match name_:
		"gang":
			p.move = Vector3(0, 0, -1)
			p.sprint = t > 3.0
			lim = 8.0
			if p.com.z < -36.0: done = true
		"schacht", "schachtsprint":
			lim = 14.0
			p.sprint = name_ != "schacht"
			if p.com.z > -12.0 and p.com.y < 0.6: p.move = Vector3(0, 0, -1)
			else:
				p.view = Basis(Vector3.RIGHT, PI * 0.47)
				p.move = Vector3(0, 0, -1)
			if p.com.y > 5.5: done = true
		"wand":
			lim = 6.0
			p.move = Vector3(0, 0, -1) if t < 5.0 else Vector3.ZERO
			p.sprint = true
		"treiben":
			lim = 5.0
			if t < 0.05: p.teleport(Vector3.ZERO, Basis.IDENTITY, Vector3(0.4, 0, -3.5))
		"aufprall":
			lim = 4.0
			if t < 0.05: p.teleport(Vector3(0, 0, 0), Basis.IDENTITY, Vector3(0, 0, -11.0))
			p.relax = true
		"kisten":
			p.move = Vector3(0, 0, -1)
			lim = 12.0
			if p.com.z < -27.0: done = true
		"impuls":
			lim = 3.0
			if absf(t - 0.5) < 0.009: p.grab(boxes[0], 0.4)
			if absf(t - 1.5) < 0.009:
				p0 = total_p()
				p.throw_held(Vector3(0, 0, -1))
			if absf(t - 1.55) < 0.009:
				print("  Impuls vor dem Wurf %s, danach %s kg m/s" % [p0.snapped(Vector3.ONE * 0.1), total_p().snapped(Vector3.ONE * 0.1)])
				print("  Marder %.2f m/s, Kiste %.2f m/s" % [p.vel.z, boxes[0].linear_velocity.z])
		"halten":
			lim = 5.0
			if t < 0.05: p.teleport(Vector3.ZERO, Basis.IDENTITY, Vector3(0.6, 0, 0))
		"drift":
			lim = 5.0
			if t < 0.05: p.teleport(Vector3.ZERO, Basis.IDENTITY, Vector3(0, 0, -3.0))
	maxgap = maxf(maxgap, (p.chest.global_transform * Vector3(0, 0, 0.245)).distance_to(p.pelvis.global_transform * Vector3(0, 0, -0.225)))
	seen_plants = maxi(seen_plants, p.planted())
	if int(t / 1.0) != int((t - dt) / 1.0):
		log_.push_back("%.0fs pos %s v %.1f halt %d eng %.1f" % [t, p.com.snapped(Vector3.ONE * 0.1), p.vel.length(), p.planted(), p.narrow])
	if t > lim or done or not p.com.is_finite():
		print("== %s: %s nach %.1f s | Endpunkt %s, v %.2f | harte Stoesse %d, groesster %.1f m/s | Tritte %d, max Halt %d, weggeschoben %d | Gelenkspalt %.3f | Spannung %.2f" % [name_, "ZIEL" if done else "Zeit um", t, p.com.snapped(Vector3.ONE * 0.01), p.vel.length(), p.stats.hard_hits, p.stats.max_hit, p.stats.plants, seen_plants, p.stats.shoves, maxgap, p.tension])
		for s: String in log_: print("  ", s)
		return true
	return false

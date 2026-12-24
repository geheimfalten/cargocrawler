extends SceneTree
## Schiffe: fliegen, anhalten, an Bord gehen, Pult und Greifarm, Ladung, Weiterflug, Schaden.
## godot --headless --fixed-fps 60 --path . -s tools/schiffe.gd -- flug|bord|arm|schaden [schiff]
var m
var bad := 0
var mode := ""

func say(ok: bool, text: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", text])

func ship(id: String) -> Ship:
	for s: Ship in m.level.ships:
		if s.id == id: return s
	return null

func look(at: Vector3) -> void:
	var d: Vector3 = (at - m.p.com).normalized()
	var u: Vector3 = m.cam.rot.y
	if absf(u.dot(d)) > 0.97: u = m.cam.rot.z
	m.cam.rot = m.cam.rot.orthonormalized().slerp(Basis.looking_at(d, u), 0.14).orthonormalized()

## Wie ein Mensch durch die Wegpunkte (Schiffsmasse) fliegen.
func fly(s: Ship, way: Array, near := 0.75) -> bool:
	for k in way.size():
		var t := 0
		while true:
			var at: Vector3 = s.xf * (way[k] as Vector3)
			look(at)
			m.p.move = Vector3(0, 0, -clampf((-m.cam.rot.z).dot((at - m.p.com).normalized()) * 1.6 - 0.55, 0.0, 1.0))
			if m.p.com.distance_to(at) < near: break
			t += 1
			if t > 900:
				print("  HAENGT vor Punkt %d %s bei %s" % [k, way[k], s.local(m.p.com).snapped(Vector3.ONE * 0.01)])
				m.p.move = Vector3.ZERO
				return false
			await physics_frame
	m.p.move = Vector3.ZERO
	return true

func halt(s: Ship) -> void:
	s.stay = true
	s.speed = 0.0
	for k in 3: await physics_frame

func _initialize() -> void:
	mode = OS.get_cmdline_user_args()[0]
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 5: await physics_frame
	var ids: Array = [OS.get_cmdline_user_args()[1]] if OS.get_cmdline_user_args().size() > 1 else ["frachter", "kreuz", "schlepper"]
	match mode:
		"flug": await flug()
		"bord":
			for id: String in ids: await bord(ship(id))
		"arm":
			for id: String in ids:
				if ship(id).arm: await arm(ship(id))
		"schaden":
			for id: String in ids: await schaden(ship(id))
	print("== schiffe %s: %d Fehler" % [mode, bad])
	quit()

func flug() -> void:
	var from := {}
	var hit := {}
	for s: Ship in m.level.ships:
		from[s] = s.xf.origin
		hit[s] = 0
	m.p.teleport(Vector3(0, 0, 0), Basis.IDENTITY)
	var worst := 0.0
	var sum := 0.0
	# ganze Bahn auf Hindernisse abtasten, im Zeitraffer
	for s: Ship in m.level.ships:
		var q := PhysicsShapeQueryParameters3D.new()
		var b := BoxShape3D.new()
		b.size = s.box.size * 0.9
		q.shape = b
		q.collision_mask = Player.LAYER_WORLD
		var ex: Array[RID] = []
		for n in s.find_children("*", "CollisionObject3D", true, false): ex.push_back(n.get_rid())
		for o: Ship in m.level.ships: # andere Schiffe fahren zu anderer Zeit vorbei
			if o != s:
				for n in o.find_children("*", "CollisionObject3D", true, false): ex.push_back(n.get_rid())
		q.exclude = ex
		var keep := s.a
		for k in 180:
			s.a = TAU * k / 180.0
			q.transform = s._pose() * Transform3D(Basis.IDENTITY, s.box.get_center())
			if not root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(): hit[s] += 1
		s.a = keep
		say(hit[s] == 0, "%s: Bahn frei (%d von 180 Orten belegt)" % [s.title, hit[s]])
	for k in 600:
		var t := Time.get_ticks_usec()
		await physics_frame
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		sum += ms
		worst = maxf(worst, ms)
	for s: Ship in m.level.ships:
		say(s.xf.origin.distance_to(from[s]) > 20.0 and not s.parked, "%s: %.0f m in 10 s, %d Stueck an Bord" % [s.title, s.xf.origin.distance_to(from[s]), s.cargo.size()])
	print("  Tick im Mittel %.1f ms, laengster %.0f ms" % [sum / 600.0, worst])

## Heranfliegen, das Schiff haelt, hinein bis ans Pult, bedienen, weg, es fliegt weiter.
func bord(s: Ship) -> void:
	var way: Array = {"frachter": [Vector3(8, 0.2, 2.75), Vector3(2.6, 0.1, 2.75), Vector3(0.4, 0.4, 2.4), Vector3(0.6, 0.2, -1.3), Vector3(0.2, 0, -3.4), Vector3(0, 0, -4.9)],
		"kreuz": [Vector3(0, 4.5, 0.5), Vector3(0, 1.9, 0.45), Vector3(0, 0, 0.4)],
		"schlepper": [Vector3(0, 0, 10), Vector3(0, 0, 5.6), Vector3(0, 0.3, 2.2), Vector3(0, 0, -0.5), Vector3(0, 0, -1.9)]}[s.id]
	var a0 := s.a
	m.p.teleport(s._at(s.a + 0.35) + Vector3(0, 16, 0), Basis.IDENTITY)
	var t := 0
	while not s.parked and t < 1500:
		t += 1
		m.p.brake = true
		await physics_frame
	m.p.brake = false
	say(s.parked, "%s haelt nach %.1f s, Abstand %.0f m" % [s.title, t / 60.0, s.gap(m.p.com)])
	m.p.teleport(s.xf * ((way[0] as Vector3) * 1.0), Basis.IDENTITY)
	m.p.stats.hard_hits = 0
	var h: int = m.p.stats.hard_hits
	var ok := await fly(s, way)
	for k in 20: await physics_frame
	say(ok and s.stay and s.aboard(m.p.com), "an Bord, Autopilot haelt %s, harte Stoesse %d" % [s.stay, m.p.stats.hard_hits - h])
	var desk: Node3D = s.stations[0].node
	for k in 90:
		var d: Vector3 = (desk.global_position - m.cam.global_position).normalized()
		m.cam.rot = m.cam.rot.slerp(Basis.looking_at(d, s.xf.basis.y), 0.15).orthonormalized()
		await physics_frame
	if s.id != "frachter": await fly(s, [s.local(desk.global_position) + Vector3(0, 0.55, 1.2)], 0.6)
	else: await fly(s, [Vector3(0.75, 0.35, -5.9)], 0.6)
	for k in 60:
		var d: Vector3 = (desk.global_position - m.cam.global_position).normalized()
		m.cam.rot = m.cam.rot.slerp(Basis.looking_at(d, s.xf.basis.y), 0.2).orthonormalized()
		await physics_frame
	say(m.desk.get("art", "") == "steuer", "Steuerpult im Griff: %s (Abstand %.1f m)" % [m.desk.get("art", "nichts"), desk.global_position.distance_to(m.p.chest.global_position)])
	if m.desk.is_empty(): m.desk = {"node": desk, "art": "steuer", "ship": s}
	m.operate()
	say(not s.stay, "Autopilot frei")
	for k in 30: await physics_frame
	say(s.parked and not s.stay, "Schiff wartet, solange jemand an Bord ist")
	m.p.teleport(s.xf.origin + Vector3(0, 90, 0), Basis.IDENTITY)
	var at := s.xf.origin
	for k in 420: await physics_frame
	say(not s.parked and s.xf.origin.distance_to(at) > 5.0, "fliegt weiter, %.0f m, mit %d Stueck Ladung" % [s.xf.origin.distance_to(at), s.cargo.size()])

## Klaue holt eine Ladung von draussen und setzt sie in den Laderaum.
func arm(s: Ship) -> void:
	await halt(s)
	m.p.teleport(s.xf * Vector3(0, 0, -5.0 if s.id == "frachter" else -2.6), Basis.IDENTITY)
	for k in 10: await physics_frame
	var r := s.arm
	var l: Loot = null
	for x in Loot.all:
		if x.id == "l_ladung" or (l == null and x.id.begins_with("truemmer") and not x.freeze): l = x
	l.global_transform = s.xf * Transform3D(Basis.IDENTITY, Vector3(3.4, 5.4, 0) if s.id == "frachter" else Vector3(3.2, 4.4, 4.5))
	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	r.active = true
	var drive := func(to: Vector3) -> float: # Ziel in Schiffsmassen
		var left := 0.0
		for k in 900:
			var d: Vector3 = s.xf * to - r.claw.global_position
			left = d.length()
			if left < 0.12: break
			r.steer(d.normalized() * minf(1.0, left * 2.0), 1.0 / 60.0)
			await physics_frame
		return left
	var up := Vector3(1.5, 6.2, -1.5) if s.id == "frachter" else Vector3(1.0, 5.4, 5.6)
	await drive.call(up)
	var miss: float = await drive.call(s.local(l.global_position) + Vector3(0, 0.75, 0))
	r.grip()
	say(r.held == l, "%s: %s in der Klaue (Abstand %.2f m)" % [s.title, l.title, miss])
	var way: Array = [Vector3(0, 6.0, -2.4), Vector3(0, 4.4, -2.7), Vector3(0, 1.0, -2.7)] if s.id == "frachter" else [Vector3(0, 4.6, 7.4), Vector3(0, 0.6, 7.6), Vector3(0, 0.4, 5.0)]
	for w: Vector3 in way:
		miss = await drive.call(w)
	print("    Klaue bei %s, Rest %.2f, Ladung bei %s" % [s.local(r.claw.global_position).snapped(Vector3.ONE * 0.01), miss, s.local(l.global_position).snapped(Vector3.ONE * 0.01)])
	r.grip()
	for k in 40: await physics_frame
	var q := s.local(l.global_position)
	say(s.aboard(l.global_position), "Ladung an Bord bei %s, Liste: %s" % [q.snapped(Vector3.ONE * 0.1), s.load_list()])
	say(l.linear_velocity.length() < 1.5, "losgelassen mit %.2f m/s" % l.linear_velocity.length())

## Schneiden: Innenwand, Rumpfschale, Greifarm. Das Schiff darf danach nicht mehr fliegen.
func schaden(s: Ship) -> void:
	await halt(s)
	m.p.teleport(s.xf.origin + s.xf.basis.y * 20.0, Basis.IDENTITY)
	var c: Cutter = m.level.cutter
	var wait := func() -> void:
		var t := Time.get_ticks_msec()
		for k in 20: await physics_frame
		while c.busy() and Time.get_ticks_msec() - t < 25000: await physics_frame
		for k in 5: await physics_frame
	# Kreis durch die linke Wand des groessten Raums
	var w: Wall = null
	for x in s.walls:
		if x.cell.ends_with("lade" if s.id != "kreuz" else "kabine") and x.frame.basis.z.x > 0.9: w = x
	var n0: int = c.stats.pieces
	var o := w.frame.origin + Vector3(0, 0.1, 0.4)
	for k in 56:
		var a := TAU * k / 52.0
		var at: Vector3 = o + Vector3(0, sin(a), cos(a)) * 0.45
		c.beam(s.xf * (at + Vector3(0.8, 0, 0)), s.xf * (at - Vector3(1.9, 0, 0)), k > 0, null, 1 / 60.0)
		await physics_frame
	await wait.call()
	say(w.holes.size() == 1, "%s: Loch in der Innenwand, %d Stuecke" % [s.title, c.stats.pieces - n0])
	var g := s.xf
	var h := root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(g * (o + Vector3(0.5, 0, 0)), g * (o - Vector3(0.24, 0, 0)), 1))
	say(h.is_empty(), "Innenwand offen")
	for l in c.pieces: # Stuecke zur Seite, dann muss der Blick ins Freie gehen
		if is_instance_valid(l) and s.gap(l.global_position) < 3.0: l.global_position += g.basis * Vector3(-9, 6, 0)
	for k in 3: await physics_frame
	h = root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(g * (o + Vector3(0.5, 0, 0)), g * (o - Vector3(2.4, 0, 0)), 1))
	say(h.is_empty(), "auch die Aussenhaut ist durch" if h.is_empty() else "dahinter steht noch %s bei %s" % [h.collider.get_meta("was", h.collider.name), s.local(h.position).snapped(Vector3.ONE * 0.01)])
	say(s.hurt and s.parked, "beschaedigt, bleibt stehen")
	if s.arm:
		var u: Node3D = s.arm.parts[1]
		for k in 40:
			var x := lerpf(-0.7, 0.7, k / 39.0)
			c.beam(u.global_transform * Vector3(x, 1.5, 1.2), u.global_transform * Vector3(x, 1.4, -0.8), k > 0, null, 1 / 60.0)
			await physics_frame
		await wait.call()
		for k in 10: await physics_frame
		var free := Loot.all.filter(func(l: Loot) -> bool: return l.id.begins_with("arm_")).size()
		say(not s.arm.whole() and free >= 4, "Oberarm durchtrennt, %d Armteile treiben frei" % free)
	print("  laengste Rechnung %d ms, %s" % [c.stats.slowest, c.stats.get("detail", "")])

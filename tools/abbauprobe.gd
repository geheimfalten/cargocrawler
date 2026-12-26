extends SceneTree
## Rechenprobe der Abbaustation, ohne Bild: godot --headless --path . -s tools/abbauprobe.gd -- ort=pruefschiff plan=abbau
var m: Node
var w: Stellwerk
var t: Dictionary
var hand: Node


func _s(sek: float) -> void:
	for k in int(sek * Engine.physics_ticks_per_second):
		await physics_frame


func _stelle(n: String, e: String, v: int) -> void:
	w.stellen(w.geraete[n], e, v)


func _loot(id: String) -> Loot:
	for l in Loot.all:
		if l.id == id and l.share > 0.9:
			return l
	return null


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 6:
		await process_frame
	w = m.level.netz
	t = m.level.get_meta("abbau_teile")
	w.gemeldet.connect(func(x: String) -> void: print("   > ", x))
	var a: Node = t.aussen
	var p: Player = m.p
	p.brake = true
	await _s(1.0)
	if OS.get_cmdline_user_args().has("nurhand"): # nur Flasche, Messgeraet, Duese
		await _hand(a, p)
		quit()
		return

	if OS.get_cmdline_user_args().has("nurkette"): # Bohrer und Tunnel allein: kommt das Erz an?
		_stelle("tunnel", "Zug", 1)
		_stelle("bohrer", "Gang", 1)
		await _s(45.0)
		print("Korb %.0f kg" % t.korb_kg)
		for l: Loot in a._brocken:
			print("  %s im Rohr %s, Tempo %.2f, Korb %s" % [l.title, (a._rohr.affine_inverse() * l.global_position).snapped(Vector3.ONE * 0.1), l.linear_velocity.length(), l.has_meta("im_korb")])
		quit()
		return
	print("== Bohrer, Rover, Mast, Lidar an")
	var r0: Vector3 = t.rover.global_position
	var kopf0: Transform3D = t.gestaenge.global_transform
	for q: Array in [["bohrer", "Gang", 1], ["mast", "Stellung", 1], ["lidar", "Abtastung", 2], ["rover", "Auftrag", 1], ["funk", "Kanal", 0]]:
		_stelle(q[0], q[1], q[2])
	w.geraete.funk.an = true
	w.rechnen()
	var gross := 0.0
	for k in 24:
		var t0 := Time.get_ticks_usec()
		await _s(1.0)
		gross = maxf(gross, (Time.get_ticks_usec() - t0) / 60000.0)
	print("Gestaenge gesunken %.2f m, Brocken %d, Mast oben %s, Messpunkte %d, Rover gefahren %.2f m" % [kopf0.origin.y - t.gestaenge.global_position.y, a._brocken.size(), t.mast_oben, t.messpunkte.size(), r0.distance_to(t.rover.global_position)])
	var u: Dictionary = a._felsstrahl(t.rover.global_position, t.rover.global_basis.y)
	print("Rover ueber Fels: %s" % (("%.2f m" % t.rover.global_position.distance_to(u.position)) if u.size() else "KEIN FELS"))
	print("Mastspitze ueber Fuss: %.2f m, hoechste Zeit je Tick %.1f ms" % [t.mastspitze.global_position.y - t.mast.global_position.y, gross])
	print("Adern entdeckt: ", t.adern.map(func(x: Node3D) -> Variant: return x.get_meta("entdeckt", null)))

	print("== Tunnel zum Korb")
	_stelle("tunnel", "Zug", 1)
	var tr: Node3D = t.trichter
	for art: String in ["kristall", "nickel"]:
		a.erz(tr.global_transform * Vector3(0.2, 0.1, -0.5), Vector3.ZERO, art)
	await _s(14.0)
	print("Korb %.0f kg, %d Cr, Preis %d" % [t.korb_kg, t.korb_wert, a.preis()])

	print("== Karte gelb am Korb durchziehen")
	var geld: int = m.hud.credits
	await _karte("sc_karte_gelb", t.leser_korb)
	print("Geld %d -> %d" % [geld, m.hud.credits])
	print("== Karte blau an der Bruecke")
	await _karte("sc_karte_blau", t.leser_bruecke)
	print("Tuer Stufe %d" % w.stufe("erzlager", "Tür", -1))

	print("== Funk")
	for k in 3:
		_stelle("funk", "Kanal", k)
		await _s(1.0)

	await _hand(a, p)
	print("== Handbohrer am Fels")
	var hb := _loot("ab_handbohrer")
	var zahl: int = Loot.all.size()
	var o: Dictionary = {}
	for x: float in [0.0, 1.5, -1.5, 3.0, -3.0]:
		var von: Vector3 = t.fels.global_position + Vector3(x, 8, 7.5)
		o = m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + Vector3(0, -14, 0), Player.LAYER_WORLD))
		if o.size() and o.collider == t.fels:
			break
	p.held = null
	hb.freeze = true
	for k in 5 * 60:
		hand._gehalten()
		p.held = hb
		hb.global_transform = Transform3D(Basis.looking_at(Vector3.DOWN, Vector3.BACK), (o.position as Vector3) + Vector3.UP * 0.85)
		await physics_frame
	p.held = null
	print("neue Teile %d" % (Loot.all.size() - zahl))

	print("== Fraesarm")
	w.geraete.arm.an = true
	w.rechnen()
	var arm: ShipArm = t.fraesarm
	print("arm laeuft %s %s" % [w.geraete.arm.laeuft, w.geraete.arm.grund])
	arm.active = true
	arm.grip()
	var vor: int = a._brocken.size()
	for k in 600:
		var ziel: Vector3 = t.ader_arm.global_position - arm.claw.global_position
		arm.steer(ziel.normalized() if ziel.length() > 0.1 else Vector3.DOWN, 1.0 / 60.0)
		await physics_frame
	print("Walze %.2f m vor der Ader, neue Brocken %d, %s" % [arm.claw.global_position.distance_to(t.ader_arm.global_position), a._brocken.size() - vor, arm.note])

	print("== Rover sammelt")
	_stelle("rover", "Auftrag", 2)
	for k in 6:
		await _s(8.0)
		print("  Ladung %d, bei %s" % [t.rover_ladung, t.rover.global_position.snapped(Vector3.ONE * 0.1)])
	print("== zerschneiden: Mast, Rover, Ring, Flasche weg")
	for n: Node3D in [t.mastglieder[1], t.rover, t.ringe[2]]:
		n.queue_free()
	await _s(2.0)
	print("Ringe aktiv %d" % a._ringe_aktiv)
	print("== Ende")
	quit()


func _karte(id: String, leser: Node3D) -> void:
	var k := _loot(id)
	if k == null:
		print("KARTE FEHLT ", id)
		return
	k.freeze = true
	for i in 50:
		m.p.held = k
		k.global_transform = leser.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.05, 0.2 - 0.42 * i / 50.0, -0.05))
		await physics_frame
	m.p.held = null
	k.freeze = false
	await _s(0.5)


func _hand(a: Node, p: Player) -> void:
	var tr: Node3D = t.trichter
	print("== Fuellen")
	_stelle("fueller", "Druck", 1)
	w.geraete.fueller.an = true
	w.rechnen()
	var f: Loot
	for l: Loot in t.flaschen:
		if is_instance_valid(l) and not l.freeze and float(l.get_meta("o2", 1.0)) < 0.5:
			f = l
	if f:
		var fach: Transform3D = t.fueller.global_transform * Transform3D(Basis.IDENTITY, Vector3(-0.3, 0.75, -0.14))
		var stand: Transform3D = Transform3D(t.fueller.global_basis, fach.origin - t.fueller.global_basis.z * 0.9)
		p.teleport(stand.origin, Basis.looking_at(t.fueller.global_basis.z, Vector3.UP))
		f.global_position = p.chest.global_position - p.chest.global_basis.z * 0.4
		p.held = f
		await _s(0.1)
		print("  gehalten %s" % (p.held == f))
		p.held = null
		f.global_transform = fach
		f.linear_velocity = Vector3.ZERO
		await _s(14.0)
		print("Flasche o2 %.2f, %.1f kg, %d Cr, lose %s" % [f.get_meta("o2"), f.kg, f.value, not f.freeze])
	else:
		print("KEINE LEERE FLASCHE")

	print("== Strahlungsmesser")
	var sm := _loot("sm_messgeraet")
	sm.global_position = p.chest.global_position - p.chest.global_basis.z * 0.4
	p.held = sm
	await _s(0.5)
	hand = null
	for n in m.level.get_children():
		if n.get_script() and n.get_script().resource_path.ends_with("abbau_hand.gd"):
			hand = n
	print("Messwert %.2f, Hologramm %s" % [hand._messwert, hand._holo.visible])
	p.held = null

	print("== Duese an Brocken")
	var z: Loot = a.erz(tr.global_position + Vector3(4, 12, 0), Vector3.ZERO, "eisen")
	var d := _loot("nd_einzel")
	await _s(0.3)
	z.linear_velocity = Vector3.ZERO
	z.angular_velocity = Vector3.ZERO
	p.teleport(z.global_position + Vector3(0, 0, 3), Basis.IDENTITY)
	d.global_position = p.chest.global_position - p.chest.global_basis.z * 0.4
	p.held = d
	await _s(0.1)
	var h: Dictionary = m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(z.global_position + Vector3(0, 0, 2), z.global_position, Player.LAYER_ITEM, [d.get_rid(), p.chest.get_rid()]))
	d.global_transform = Transform3D(Basis(Vector3.UP, PI), h.position + Vector3(0, 0, 0.03))
	d.linear_velocity = Vector3.ZERO
	await physics_frame
	p.drop()
	await _s(4.0)
	print("Brocken schnell: %.2f m/s, Duese klebt %s, Ladung %.2f, Abstand %.2f" % [z.linear_velocity.length(), d.has_meta("angeklebt"), d.get_meta("ladung", 1.0), d.global_position.distance_to(z.global_position)])

	print("== Flasche aufgeschnitten")
	if f:
		f.global_position = z.global_position + Vector3(0, 4, 0)
		f.set_meta("o2", 1.0)
		f.share = 0.5
		await _s(1.5)
		print("Tempo %.1f m/s" % f.linear_velocity.length())

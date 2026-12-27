extends SceneTree
## Railgun der Abbaustation: uebernehmen, bewegte Ziele halten und treffen, Blech durchschlagen, nachladen, eigenes Schiff schonen.
##   godot --headless --fixed-fps 60 --path . -s tools/railgunprobe.gd -- ort=abbau      mit Fenster und "bild" auch ein Bild
var m: Node
var r: ShipArm


func _s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func _schau(at: Vector3) -> void:
	for k in 30: # die Kamera sitzt hinter dem Turm, der Blick dreht sich mit
		m.cam.rot = Basis.looking_at(at - m.cam.global_position, Vector3.UP)
		await physics_frame
		await process_frame


func _frei(l: Loot) -> bool:
	return r._sichtbar(l)


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(1.0)
	var t: Dictionary = m.level.get_meta("abbau_teile")
	var w: Stellwerk = m.level.netz
	r = t.railgun
	m.p.teleport((t.p_railgun as Node3D).global_transform * Vector3(0, 1.0, -0.8), Basis.IDENTITY)
	print("bedienen: '%s', gesteuert %s, Hinweis %s" % [w.bedienen(w.geraete.p_railgun), m.rig == r, w.hinweis(w.geraete.p_railgun)])
	await _s(2.6)
	print("Ladung %.2f, Schuss %d" % [r.ladung, r.schuss])

	print("== bewegte Ziele")
	var treffer := 0
	var schuesse := 0
	for q: Array in [[Vector3(-40, 22, -30), Vector3(0, 0, 0)], [Vector3(-60, 30, 20), Vector3(6, 1, -4)], [Vector3(30, 40, -60), Vector3(-9, 3, 5)], [Vector3(-90, 35, -90), Vector3(12, 0, 6)], [Vector3(20, 60, 100), Vector3(0, -8, 10)]]:
		var l := Loot.make("brocken_2", "Asteroidenbrocken", 900.0, 0)
		l.is_module = true
		l.position = r.global_position + (q[0] as Vector3)
		m.level.add_child(l)
		l.linear_velocity = q[1]
		await _schau(l.global_position)
		r._ziel = null
		var ok := false
		for k in 60 * 9:
			m.cam.rot = Basis.looking_at(l.global_position - m.cam.global_position, Vector3.UP)
			await physics_frame
			if not is_instance_valid(l):
				break
			if r._ziel == l and not r._fest:
				r._fest = true
			if r._ziel == l and r.ladung >= 1.0 and r._gerichtet() and not ok:
				var weit: float = l.global_position.distance_to(r.global_position)
				r.grip()
				ok = r.ladung == 0.0
				schuesse += 1
				print("  Schuss auf %.0f m, Ziel %.1f m/s, Vorhalt %.2f m, %s" % [weit, l.linear_velocity.length(), r._vorhalt.distance_to(l.global_position), r.note])
		var weg := not is_instance_valid(l) or l.is_queued_for_deletion()
		treffer += int(weg)
		print("  %s, Erzbrocken jetzt %d" % ["ZERPLATZT" if weg else "verfehlt (sichtbar %s, Ziel %s, gerichtet %s, %s)" % [_frei(l), r._ziel == l, r._gerichtet(), r.note], t.aussen._brocken.size()])
		if not weg:
			l.queue_free()
		r.release()
	print("Treffer %d von %d Schuessen" % [treffer, schuesse])

	print("== Blech: Frachtcontainer")
	var c := Loot.make("frachtcontainer", "Frachtcontainer", 120.0, 65)
	c.is_module = true
	c.position = r.global_position + Vector3(-25, 14, -8)
	c.basis = Basis.looking_at(Vector3(-25, 14, -8), Vector3.UP) * Basis(Vector3.UP, 0.25) # breite Seite zum Turm
	m.level.add_child(c)
	var vorher: int = m.level.cutter.stats.pieces
	var ecken: int = c.mesh_i.mesh.get_faces().size() / 3
	await _schau(c.global_position)
	for k in 60 * 6:
		m.cam.rot = Basis.looking_at(c.global_position - m.cam.global_position, Vector3.UP)
		await physics_frame
		if r._ziel == c and r.ladung >= 1.0 and r._gerichtet():
			r.grip()
			break
	await _s(1.0)
	while m.level.cutter.busy(): # rechnet in echter Zeit, die Probe laeuft schneller
		await process_frame
	await _s(0.5)
	var so: Variant = m.level.cutter.live.get(c.get_instance_id())
	print("  Schneider: %s, wartend %d, Auftraege %d" % ["kennt es" if so else "kennt es nicht", so.stanzen.size() if so else -1, m.tool.spreng._auftrag.size()])
	print("  Dreiecke %d -> %d" % [ecken, c.mesh_i.mesh.get_faces().size() / 3])
	print("  Tempo %.2f m/s, neue Bruchstuecke %d, Geschosse liegen %d" % [c.linear_velocity.length(), m.level.cutter.stats.pieces - vorher, Loot.all.filter(func(x: Loot) -> bool: return x.id == "rg_geschoss").size()])
	if OS.get_cmdline_user_args().has("bild"):
		var z := Loot.make("brocken_1", "Asteroidenbrocken", 900.0, 0)
		z.is_module = true
		z.position = r.global_position + Vector3(-30, 14, -26)
		m.level.add_child(z)
		z.linear_velocity = Vector3(5, 0, -3)
		for k in 150:
			m.cam.rot = Basis.looking_at(z.global_position - m.cam.global_position, Vector3.UP)
			await physics_frame
		r._fest = r._ziel == z
		for k in 12:
			m.cam.rot = Basis.looking_at(z.global_position + Vector3(0, -2, 3) - m.cam.global_position, Vector3.UP)
			await process_frame
		root.get_texture().get_image().save_jpg(".tmp/abbau/rg_ziel.jpg", 0.9)
		r.grip()
		for k in 5:
			await process_frame
		root.get_texture().get_image().save_jpg(".tmp/abbau/rg_schuss.jpg", 0.9)

	print("== eigenes Schiff, Magazin, Pult verlassen")
	r.release()
	await _schau(m.level.plan.p(0, 4.4, 25.0))
	await _s(4.0)
	var s0: int = r.schuss
	r.grip()
	print("  Schuss aufs eigene Dach: %s, Schuss verbraucht %d" % [r.note, s0 - r.schuss])
	r.schuss = 0
	r.ladung = 1.0
	r.grip()
	print("  leer: %s" % r.note)
	var e := Loot.make("ab_erz_eisen", "Eisenerz", 30.0, 45)
	m.level.add_child(e)
	e.global_position = (t.p_railgun as Node3D).global_transform * Vector3(0.33, 1.1, 0.05)
	await _s(0.6)
	print("  nach dem Eisenerz: %d Schuss" % r.schuss)
	m.operate()
	await _s(0.2)
	print("  Pult verlassen: rig %s, Kamera %s, Bildwinkel %.0f" % [m.rig, m.cam.focus, m.cam.fov])
	quit()

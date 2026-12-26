extends SceneTree
## Etappen auf Abbaustation und Raetselschiff durchgespielt, ohne Maus: jede Aufgabe wird ueber die echten Geraete erfuellt.
##   godot --headless --fixed-fps 60 --path . -s tools/schichtprobe.gd -- ort=abbau        oder ort=raetsel, ort=geologe (nur Handgeraete)
var m: Node


func _s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func _loot(id: String) -> Loot:
	for l in Loot.all:
		if l.id == id:
			return l
	return null


func _nimm(l: Loot) -> void:
	l.global_position = m.p.chest.global_position - m.p.chest.global_basis.z * 0.4
	m.p.grab(l, l.size)


func _karte(l: Loot, leser: Node3D) -> void:
	l.freeze = true
	for i in 60:
		m.p.held = l
		l.global_transform = leser.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.05, 0.2 - 0.42 * i / 60.0, -0.05))
		await physics_frame
	m.p.held = null
	l.freeze = false


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(0.5)
	var w: Netz = m.level.netz
	w.gemeldet.connect(func(t: String) -> void: print("   > ", t))
	var alt := ""
	var hand: Array = m.level.get_children().filter(func(n: Node) -> bool: return n.get_script() and n.get_script().resource_path.ends_with("abbau_hand.gd"))
	print("Handgeraete-Knoten: %d, Ort %s" % [hand.size(), m.ort])
	var zettel: Array = m.level.get_children().filter(func(n: Node) -> bool: return n is Schichtzettel)
	var z: Schichtzettel = zettel[0] if zettel.size() else null
	m.p.brake = true
	m.p.move = Vector3.ZERO
	if m.ort == "abbau":
		var t: Dictionary = m.level.get_meta("abbau_teile")
		w.stellen(w.geraete.bohrer, "Gang", 1)
		w.stellen(w.geraete.tunnel, "Zug", 1)
		await _s(0.5)
		await _karte(_loot("sc_karte_blau"), t.leser_bruecke)
		await _s(0.5)
		_nimm(_loot("sc_karte_gelb"))
		await _s(0.5)
		print("Stand: ", z.schritte.map(func(s: Schichtzettel.Schritt) -> bool: return s.da), "  ", m.hud.msg)
		for k in 90:
			await _s(1.0)
			if t.korb_kg >= 62.0:
				break
		await _karte(_loot("sc_karte_gelb"), t.leser_korb)
		await _s(1.0)
	elif m.ort == "raetsel":
		for r: String in ["maschine", "pumpen", "lade", "hals", "kuehl", "automatik", "leit", "bruecke"]:
			m.p.teleport((m.level.rooms[r] as AABB).get_center(), Basis.IDENTITY)
			await _s(0.6)
			if m.hud.msg != alt:
				alt = m.hud.msg
				print("  %s: %s" % [r, alt])
			if r == "pumpen":
				for g: Netz.Geraet in w.geraete.values():
					if g.pult == "ventil" and (m.level.rooms.pumpen as AABB).grow(1.0).has_point(g.node.global_position):
						w.bedienen(g)
				await _s(2.0)
				print("  nach dem Ventil: ", m.hud.msg)
		var l := _loot("bordcomputer")
		for h in l.mounts.duplicate():
			l.unmount(h)
		_nimm(l)
		await _s(0.6)
	else:
		for l in Loot.all:
			if l.id in ["sm_messgeraet", "ab_handbohrer", "nd_einzel", "o2_flasche", "ab_felsanker", "ab_brechhammer"]:
				print("  liegt da: %s in %s" % [l.id, m.level.sight.room_at(l.global_position)])
		var sm := _loot("sm_messgeraet")
		if sm == null:
			sm = Loot.make("sm_messgeraet", "Strahlungsmesser", 1.1, 180)
			m.level.add_child(sm)
		_nimm(sm)
		await _s(0.6)
		print("  Messwert %.2f, Hologramm %s" % [hand[0]._messwert, hand[0]._holo.visible])
	if z and is_instance_valid(z):
		print("Schritte: ", z.schritte.map(func(s: Schichtzettel.Schritt) -> bool: return s.da))
	print("Ende: %s | %d Cr | %s" % [m.hud.msg, m.hud.credits, Ausruestung.hat])
	quit()

extends SceneTree
## Spinne zerschneiden: Bein fuer Bein am Schenkel, Reiter sitzt
##   godot --headless --fixed-fps 60 --path . -s tools/spinnenschnitt.gd
const Main := preload("res://main.gd")
var bad := 0


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func _initialize() -> void:
	Main.ort = "wrack"
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(40)
	var s := Spinne.setzen(m.level, Vector3(-2.5, -2.5, 0.5))
	s.probe = true
	await warte(120)
	m.p.teleport(s.global_position + Vector3(0, 1.6, 0), s.global_basis)
	s.aufsitzen(m.p)
	await warte(40)
	var c: Cutter = m.level.cutter
	for nr in 6:
		var i: int = [0, 7, 2, 5, 3, 4][nr]
		var teil: Node3D = s.beine[i].teile[1]
		var ziel: Cutter.Solid = null
		for q in c.fixed:
			if q.node == teil:
				ziel = q
		if ziel == null:
			say(false, "Schenkel %d ist dem Schneider unbekannt" % i)
			continue
		ziel.box = ziel.mi.global_transform * ziel.mi.mesh.get_aabb()
		var lose := Loot.all.size()
		var nur: Array[Cutter.Solid] = [ziel]
		for k in 31:
			var x := teil.global_transform
			var o := x * Vector3(0.35, lerpf(-0.3, 0.3, k / 30.0), 0)
			var z := x.basis.z
			c.beam_auf(nur, o - z * 0.5, o + z * 0.5, k > 0)
			await physics_frame
		var t := Time.get_ticks_msec()
		while c.busy() and Time.get_ticks_msec() - t < 15000:
			await physics_frame
		await warte(90)
		var heil := s.beine.filter(func(b: Spinne.Bein) -> bool: return b.heil).size()
		say(not s.beine[i].heil and Loot.all.size() > lose, "Bein %d durch: %d Beine heil, Halt %d, %d Stücke frei, Reiter %s" % [i, heil, s.halt, Loot.all.size() - lose, "sitzt" if m.reitet else "abgeworfen"])
		if nr == 2:
			var a := s.global_position
			for k in 90:
				s.wunsch = (-s.global_basis.z).slide(s.oben).normalized()
				await physics_frame
			s.wunsch = Vector3.ZERO
			say(a.distance_to(s.global_position) > 0.6, "läuft mit fünf Beinen %.1f m" % a.distance_to(s.global_position))
	say(m.reitet == null, "mit zwei Beinen wird der Reiter abgeworfen")
	print("== Schnitt: %d Fehler" % bad)
	quit()

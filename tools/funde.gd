extends SceneTree
## Funde aus den Playtests als Pruefung, damit sie nicht wiederkommen.
var m
var bad := 0

func say(ok: bool, text: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", text])

func ray(a: Vector3, b: Vector3, mask := 3) -> Dictionary:
	return root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, mask))

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)
	for k in 6: await physics_frame
	var lv: Level = m.level
	var by := func(id: String) -> Loot:
		for l in Loot.all:
			if l.id == id: return l
		return null
	# 1. Vom Flur aus muss die Kapsel am Dock zu sehen sein
	var cap: Loot = by.call("dock_kapsel")
	for z: float in [18.5, 22.0, 26.0, 30.0, 32.0]:
		lv.sight.update(Hideout.AT + Vector3(-6, 0, z))
		say(lv.sight.out and cap.visible, "Kapsel sichtbar vom Flur bei z=%.0f, %d Raeume in Sicht" % [z, lv.sight._reach.size()])
	for q: Array in [["b_raum", Hideout.AT + Vector3(0, 0, 2.8), false], ["gang_a", Vector3(0, 0, -20), false], ["hangar", Vector3(0, 0, 2), true], ["reaktor", Vector3(2.9, 12, -30.4), true], ["crew", Vector3(20, 0, -26), false]]:
		for k in 30: lv.sight.update((q[1] as Vector3) + Vector3(0.13 * (k % 2), 0, 0))
		say(lv.sight.out == q[2], "%s: draussen %s" % [q[0], "sichtbar" if lv.sight.out else "verdeckt"])
	# 2. Triebwerke, Kupplungsringe und Antennen sind fest
	for q: Array in [["Triebwerk am Heck, Glocke", Vector3(-3.4, 6, 30.2), Vector3(-3.4, 2.6, 30.2)], ["Kupplung zum Heck", Vector3(-1.65, 5, 9.85), Vector3(-1.65, 1.0, 9.85)], ["Wartungsdeckel", Vector3(-5.9, 2.1, 7), Vector3(-5.9, 2.1, 9)], ["Antenne", Vector3(2.89, 23.05, -20), Vector3(2.89, 23.05, -26)]]:
		var h := ray(q[1], q[2])
		say(not h.is_empty(), "%s: %s" % [q[0], "fest bei %s" % h.position.snapped(Vector3.ONE * 0.1) if not h.is_empty() else "kein Widerstand"])
	var inside := ray(Vector3(-3.4, 2.6, 32), Vector3(-3.4, 2.6, 30.4))
	say(inside.is_empty(), "in die Triebwerksglocke kann man hineinschweben")
	# 3. Schnittspur liegt auf dem aufgesetzten Feld, nicht dahinter
	var n := 0
	var low := 0
	for w in lv.walls:
		for q: Array in w.relief:
			if q[1] != 0.016: continue
			n += 1
			var c: Vector2 = (q[0] as Rect2).get_center()
			if w.height(c) < 0.015: low += 1
	say(n > 20 and low == 0, "%d aufgesetzte Felder, davon ohne Hoehe %d" % [n, low])
	# 4. Loch in der Rosttuer: Teil faellt heraus, der Rahmen haengt noch, und durch das Loch kommt man hindurch
	var door: Loot = by.call("rosttuer")
	var x := door.global_transform
	var pts := []
	for k in 50:
		var a := TAU * k / 47.0
		pts.push_back(Vector3(cos(a) * 0.42, sin(a) * 0.5, 0))
	for k in pts.size():
		var at: Vector3 = Vector3(0, 0, -8.18) + pts[k]
		lv.cutter.beam(at + Vector3(0, 0, 0.8), at - Vector3(0, 0, 0.5), k > 0, null, 1 / 60.0)
		await physics_frame
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 30000 and lv.cutter.stats.pieces == 0: await physics_frame
	for k in 8: await physics_frame
	var core: Loot = lv.cutter.pieces.back() if lv.cutter.pieces.size() else null
	say(core != null and door.freeze, "Rosttuer: Kern %s, Rahmen haengt an %d Scharnieren" % ["frei" if core else "FEHLT", door.mounts.size()])
	if core: core.global_position += Vector3(0, 0, 3)
	for k in 3: await physics_frame
	say(ray(Vector3(0, 0, -7), Vector3(0, 0, -9)).is_empty(), "durch das Loch ist frei")
	say(not ray(Vector3(-0.66, 0, -7), Vector3(-0.66, 0, -9)).is_empty(), "der Rahmen haelt noch auf")
	while door.mounts.size():
		for q in lv.brackets.duplicate():
			if q.node == door.mounts[0]: lv.brackets.erase(q)
		door.unmount(door.mounts[0])
	for k in 6: await physics_frame
	var o := door.global_position
	say(door._cs.size() > 4, "lose Tuer besteht aus %d Formen" % door._cs.size())
	say(ray(o + Vector3(0, 0, 1), o - Vector3(0, 0, 1)).is_empty(), "auch durch die lose Tuer kommt man durch das Loch")
	# 5. Kleine Schnitte muessen auch an grossen Teilen etwas loesen
	for id: String in ["radiator", "lukenfeld", "rohrfeld", "wr_kupplung", "ct_container_rot"]:
		var s: Cutter.Solid = null
		for q in lv.cutter.fixed:
			if q.node.get_meta("was", "") == id: s = q
		var g := s.mi.global_transform
		var b := s.mi.mesh.get_aabb()
		var ax := b.get_shortest_axis_index()
		var from := Vector3.ZERO
		from[ax] = b.size[ax] * 0.5 + 0.3
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		var c := b.get_center()
		if id == "wr_kupplung": c[u] += b.size[u] * 0.46
		var n0: int = lv.cutter.stats.pieces + lv.cutter.fixed.size()
		for k in 42:
			var a := TAU * k / 39.0
			var at := c
			at[u] += cos(a) * 0.35
			at[v] += sin(a) * 0.35
			lv.cutter.beam(g * (at + from), g * (at - from), k > 0, null, 1 / 60.0)
			await physics_frame
		t = Time.get_ticks_msec()
		for k in 12: await physics_frame
		while lv.cutter.busy() and Time.get_ticks_msec() - t < 15000: await physics_frame
		for k in 4: await physics_frame
		var got: int = lv.cutter.stats.pieces + lv.cutter.fixed.size() - n0
		say(got > 0, "%s (%.1f m): kleiner Kreis loest %d Stueck, laengste Rechnung %d ms" % [id, s.box.get_longest_axis_size(), got, lv.cutter.stats.slowest])
	print("== Funde: %d Fehler" % bad)
	quit()

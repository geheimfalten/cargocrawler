extends SceneTree
## Schiebetueren der Yacht: schliessen, bei Naehe oeffnen, ohne Naehe wieder schliessen.  godot --headless --fixed-fps 60 --path . -s tools/tuerprobe.gd -- ort=lx_yacht
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 90:
		await physics_frame
	var L: Level = m.level
	var t: Node
	for n in L.get_children():
		if n.get_script() and String(n.get_script().resource_path).ends_with("tueren.gd"):
			t = n
	t._suchen()
	print("Tueren gefunden: %d" % t._tueren.size())
	if t._tueren.is_empty():
		quit()
		return
	var d: Dictionary = t._tueren[0]
	var l: StaticBody3D = d.loot
	var p := L.player.global_position
	print("Spieler %s, Tuer %s, Abstand %.1f" % [p.snapped(Vector3.ONE * 0.1), l.global_position.snapped(Vector3.ONE * 0.1), l.global_position.distance_to(p)])
	# Spieler neben die Tuer stellen
	m.p.teleport(l.global_position + l.global_basis.z * -1.2 + Vector3(0, -0.5, 0), Basis.IDENTITY)
	for k in 90:
		await physics_frame
	print("Spieler nah: offen %.2f, Kollision %s, Abstand %.1f" % [d.offen, l.collision_layer != 0, ((d.zu as Vector3) + l.global_basis.y * 1.1).distance_to(L.player.global_position)])
	t.nahe = 0.2   # Spieler gilt als fern
	for k in 120:
		await physics_frame
	print("Spieler fern: offen %.2f, Kollision %s, Abstand %.1f" % [d.offen, l.collision_layer != 0, ((d.zu as Vector3) + l.global_basis.y * 1.1).distance_to(L.player.global_position)])
	quit()

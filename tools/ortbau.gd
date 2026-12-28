extends SceneTree
## Baut einen Ort und meldet Aufbauzeit, Raeume, Teile und Fehler. godot --headless --fixed-fps 60 --path . -s tools/ortbau.gd -- ort=NAME
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 60:
		await physics_frame
	var L: Level = m.level
	print("ORT %s: Aufbau %d ms, Raeume %d, Loot %d, Geraete %d" % [L.get("schiff"), L.get("build_ms") if L.get("build_ms") != null else -1, L.rooms.size(), Loot.all.size(), L.netz.geraete.size() if L.netz else 0])
	quit()

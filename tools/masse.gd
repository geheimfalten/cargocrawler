extends SceneTree
## Schreibt Mitte und Groesse aller Modelle nach data/masse.json (fuer tools/plan_pruefen.py und die Auftraege an Codex).
func _initialize() -> void:
	var out := {}
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if f.ends_with(".res") and not f.contains("_form"):
			var b: AABB = (load("res://assets/meshes/" + f) as Mesh).get_aabb()
			var c := b.get_center().snapped(Vector3.ONE * 0.001)
			var s := b.size.snapped(Vector3.ONE * 0.001)
			out[f.trim_suffix(".res")] = [[c.x, c.y, c.z], [s.x, s.y, s.z]]
	var w := FileAccess.open("res://data/masse.json", FileAccess.WRITE)
	w.store_string(JSON.stringify(out))
	print("%d Modelle" % out.size())
	quit()

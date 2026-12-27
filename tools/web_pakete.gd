extends SceneTree
## Packt die Schiffsmodelle fuer die Webversion in zwei etwa gleich grosse Pakete (GitHub nimmt hoechstens 100 MB je Datei).
##   godot --headless --path . -s tools/web_pakete.gd -- web
func _initialize() -> void:
	var ziel: String = OS.get_cmdline_user_args()[0]
	var liste := []
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if f.ends_with(".res"):
			liste.push_back([FileAccess.get_file_as_bytes("res://assets/meshes/" + f).size(), f])
	liste.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var voll := [0, 0]
	var p := [PCKPacker.new(), PCKPacker.new()]
	for i in 2:
		p[i].pck_start("res://%s/welt%d.pck" % [ziel, i + 1])
	for q: Array in liste:
		var i := 0 if voll[0] <= voll[1] else 1
		voll[i] += q[0]
		p[i].add_file("res://assets/meshes/" + q[1], "res://assets/meshes/" + q[1])
	for i in 2:
		p[i].flush()
	print("%d Modelle, %.1f und %.1f MB" % [liste.size(), voll[0] / 1e6, voll[1] / 1e6])
	quit()

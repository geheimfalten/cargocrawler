extends SceneTree
## Backt ein Schaustück ohne Verbund-Prüfung (zu langsam für 300000 Dreiecke): -s tools/bake_frei.gd -- fr_schiff
func _initialize() -> void:
	for name_ in OS.get_cmdline_user_args():
		var s: GDScript = load("res://models/%s.gd" % name_)
		for id in s.ids():
			var t := Time.get_ticks_msec()
			var raw: ArrayMesh = s.build(id).commit()
			var a := raw.surface_get_arrays(0)
			print("%s: %d Dreiecke, gebaut in %d ms" % [id, (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size()) / 3, Time.get_ticks_msec() - t])
			ResourceSaver.save(raw, "res://assets/meshes/%s.res" % id, ResourceSaver.FLAG_COMPRESS)
	quit()

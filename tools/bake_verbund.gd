extends SceneTree
const Verbund := preload("res://kit/verbund.gd")
## Rueckt in schon gebackenen Netzen knapp schwebende Teile an ihren Nachbarn heran (kit/verbund.gd). Kollisionsformen bleiben.
##   godot --headless --path . -s tools/bake_verbund.gd -- [nur] Modell ...      nur: melden, nichts schreiben
func _initialize() -> void:
	await process_frame
	var a := Array(OS.get_cmdline_user_args())
	var schreiben := not a.has("nur")
	a.erase("nur")
	for id: String in a:
		var pfad := "res://assets/meshes/%s.res" % id
		var m: ArrayMesh = load(pfad)
		var q: Array = await Verbund.schliessen(m.surface_get_arrays(0))
		print("%s: %d Teile herangerueckt%s" % [id, q[2], "" if (q[1] as Array).is_empty() else ", PRUEFEN " + "; ".join(q[1])])
		if q[2] > 0 and schreiben:
			var im := ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, q[0], [], {}, null, "", m.surface_get_format(0) & ~Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			im.generate_lods(60.0, 25.0, [])
			ResourceSaver.save(im.get_mesh(), pfad, ResourceSaver.FLAG_COMPRESS)
	quit()

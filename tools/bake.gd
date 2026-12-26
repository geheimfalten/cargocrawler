extends SceneTree
const Verbund := preload("res://kit/verbund.gd")
## Backt alle Modelle nach assets/meshes (Netz und Kollisionsform). Aufruf: -s tools/bake.gd -- datei1 datei2:modell ...
## Knapp schwebende Teile rueckt kit/verbund.gd dabei an ihren Nachbarn heran, weiter entfernte meldet es.
func _initialize() -> void:
	var t := Time.get_ticks_msec()
	var n := 0
	for name_ in OS.get_cmdline_user_args():
		var nur := (name_ as String).get_slice(":", 1) if name_.contains(":") else ""
		var s: GDScript = load("res://models/%s.gd" % (name_ as String).get_slice(":", 0))
		if s == null:
			print("FEHLER laedt nicht: ", name_)
			continue
		for id in s.ids():
			if nur != "" and id != nur:
				continue
			var raw: ArrayMesh = s.build(id).commit()
			var fest: Array = await Verbund.schliessen(raw.surface_get_arrays(0))
			for mm: String in fest[1]:
				print("  PRUEFEN %s %s" % [id, mm])
			var im := ImporterMesh.new()
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, fest[0], [], {}, null, "", raw.surface_get_format(0))
			im.generate_lods(60.0, 25.0, [])
			var m: ArrayMesh = im.get_mesh()
			ResourceSaver.save(m, "res://assets/meshes/%s.res" % id, ResourceSaver.FLAG_COMPRESS)
			var big: bool = id.begins_with("asteroid_")
			var f: Shape3D = m.create_trimesh_shape() if big else m.create_convex_shape(true, true)
			ResourceSaver.save(f, "res://assets/meshes/%s_form.res" % id, ResourceSaver.FLAG_COMPRESS)
			n += 1
	print("gebacken: %d in %d ms" % [n, Time.get_ticks_msec() - t])
	quit()

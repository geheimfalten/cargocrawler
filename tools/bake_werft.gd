extends SceneTree
## Abgeleitete Teile fuer Schiffe mit Gerippe: passend gekuerzte Tanks und Halterungen. Nach bake.gd aufrufen.
func _initialize() -> void:
	var s: GDScript = load("res://models/werft_technik.gd")
	for q: Array in [["f_tank", "f_tank_gross", Vector3.ONE * 0.93], ["f_halter_129", "f_halter_160", Vector3(1, 1.29 / 1.6, 1)]]:
		var k := MeshKit.new()
		k.add_kit(s.build(q[1]), Transform3D(Basis.from_scale(q[2]), Vector3.ZERO))
		var m: ArrayMesh = k.commit()
		ResourceSaver.save(m, "res://assets/meshes/%s.res" % q[0], ResourceSaver.FLAG_COMPRESS)
		ResourceSaver.save(m.create_convex_shape(true, true), "res://assets/meshes/%s_form.res" % q[0], ResourceSaver.FLAG_COMPRESS)
		print(q[0], " ", m.get_aabb().size)
	quit()

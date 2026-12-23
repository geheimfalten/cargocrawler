extends SceneTree
## Offene Teile bekommen mehrere konvexe Formen (<id>_form_0.res ...), damit man hinein- und hindurchkommt.
func _initialize() -> void:
	for id in OS.get_cmdline_user_args():
		var mi := MeshInstance3D.new()
		mi.mesh = load("res://assets/meshes/%s.res" % id)
		root.add_child(mi)
		var set_ := MeshConvexDecompositionSettings.new()
		set_.max_convex_hulls = 22
		set_.max_concavity = 0.02
		set_.resolution = 60000
		mi.create_multiple_convex_collisions(set_)
		var n := 0
		for b in mi.get_children():
			for c in b.get_children():
				if c is CollisionShape3D:
					ResourceSaver.save((c as CollisionShape3D).shape.duplicate(), "res://assets/meshes/%s_form_%d.res" % [id, n], ResourceSaver.FLAG_COMPRESS)
					n += 1
		print(id, ": ", n, " Formen")
	quit()

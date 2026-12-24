extends SceneTree
## Liegt die Kollisionsform am sichtbaren Netz? Sonst schneidet der Strahl in die Luft davor.
## godot --headless --path . -s tools/formprobe.gd   (listet Teile, bei denen die Form im Mittel ueber 6 cm vor dem Netz liegt)
func _initialize() -> void:
	var ids := {}
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if f.ends_with(".res") and not f.contains("_form") and not f.begins_with("asteroid") and not f.begins_with("x_") and f != "basisfels.res":
			ids[f.trim_suffix(".res")] = true
	await physics_frame
	var schlecht := []
	for id: String in ids:
		var m: Mesh = load("res://assets/meshes/%s.res" % id)
		var b := m.get_aabb()
		if b.get_longest_axis_size() < 0.8 or not ResourceLoader.exists("res://assets/meshes/%s_form.res" % id): continue
		var body := StaticBody3D.new()
		body.collision_layer = 1
		for s in Loot.shapes_of(id):
			var c := CollisionShape3D.new()
			c.shape = s
			body.add_child(c)
		var netz := StaticBody3D.new()
		netz.collision_layer = 2
		var e := CollisionShape3D.new()
		e.shape = Slicer.exact(m.get_faces())
		netz.add_child(e)
		root.add_child(body)
		root.add_child(netz)
		await physics_frame
		await physics_frame
		var space := root.get_world_3d().direct_space_state
		var sum := 0.0
		var n := 0
		var most := 0.0
		for ax in 3:
			for i in 9:
				for j in 9:
					for z: float in [-1.0, 1.0]:
						var a := b.get_center()
						a[(ax + 1) % 3] = b.position[(ax + 1) % 3] + b.size[(ax + 1) % 3] * (i + 0.5) / 9.0
						a[(ax + 2) % 3] = b.position[(ax + 2) % 3] + b.size[(ax + 2) % 3] * (j + 0.5) / 9.0
						var d := Vector3.ZERO
						d[ax] = z * (b.size[ax] * 0.5 + 0.5)
						var h1 := space.intersect_ray(PhysicsRayQueryParameters3D.create(a + d, a - d, 1))
						var h2 := space.intersect_ray(PhysicsRayQueryParameters3D.create(a + d, a - d, 2))
						if h1 and h2:
							var t := (h1.position as Vector3).distance_to(h2.position)
							sum += t
							most = maxf(most, t)
							n += 1
		body.queue_free()
		netz.queue_free()
		if n and sum / n > 0.06: schlecht.push_back([sum / n, "%-22s im Mittel %.2f m, hoechstens %.2f m, %d Formen" % [id, sum / n, most, Loot.shapes_of(id).size()]])
	schlecht.sort_custom(func(p, q): return p[0] > q[0])
	for q in schlecht: print("  ", q[1])
	print("== %d Teile weichen ab" % schlecht.size())
	quit()

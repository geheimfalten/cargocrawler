extends SceneTree
## Bilder von Haendlerschiffen: godot --path . -s tools/handelbild.gd -- ort=kontor bilder=ORDNER
func _initialize() -> void:
	_los()


func _los() -> void:
	var ordner := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="):
			ordner = a.trim_prefix("bilder=")
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 40:
		await physics_frame
	var h: AABB = m.level.rooms.halle
	var c := h.get_center()
	var e := h.end
	var a := h.position
	m.hud.visible = false
	m.rucksack.visible = false
	var sicht := {
		"halle_heck": [Vector3(0.6, c.y + 0.9, a.z + 0.6), Vector3(-0.15, -0.22, 1)],
		"halle_bug": [Vector3(-0.6, c.y + 0.9, e.z - 0.6), Vector3(0.15, -0.22, -1)],
		"links": [Vector3(3.2, c.y + 0.4, c.z), Vector3(-1, -0.2, 0.0)],
		"rechts": [Vector3(-3.4, c.y + 0.4, c.z), Vector3(1, -0.2, 0.0)],
		"tor_aussen": [Vector3(14, 2.5, c.z - 7), Vector3(-0.85, -0.18, 0.5)],
		"schiff": [Vector3(27, 11, c.z - 22), Vector3(-0.72, -0.3, 0.62)]}
	for n: String in sicht:
		var o: Vector3 = sicht[n][0]
		var d: Vector3 = (sicht[n][1] as Vector3).normalized()
		m.p.teleport(o + d * 0.2, Basis.looking_at(d), Vector3.ZERO)
		m.view.visible = false
		var k := Camera3D.new()
		k.fov = 78
		k.far = 900
		root.add_child(k)
		k.look_at_from_position(o, o + d)
		k.make_current()
		for f in 45:
			m.p.teleport(o + d * 0.2, Basis.looking_at(d), Vector3.ZERO)
			await physics_frame
		await process_frame
		root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])
		k.queue_free()
	print("fps %d" % Engine.get_frames_per_second())
	quit()

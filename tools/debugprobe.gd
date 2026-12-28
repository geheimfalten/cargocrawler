extends SceneTree
## F5-Menue: oeffnen, Liste zaehlen, einen Ort anspringen.  godot --headless --fixed-fps 60 --path . -s tools/debugprobe.gd
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30:
		await physics_frame
	var dm: Node
	for n in m.get_children():
		if n.get_script() and String(n.get_script().resource_path).ends_with("debugmenue.gd"):
			dm = n
	if dm == null:
		print("kein Menue!")
		quit()
		return
	var e := InputEventKey.new()
	e.keycode = KEY_F5
	e.pressed = true
	Input.parse_input_event(e)
	await physics_frame
	await physics_frame
	print("Menue offen: %s, Eintraege: %d (Orte %d)" % [dm.visible, dm._liste.item_count, m.ORTE.size()])
	var ersteplan := -1
	for i in dm._liste.item_count:
		if String(dm._liste.get_item_metadata(i) if dm._liste.get_item_metadata(i) != null else "") == "lx_yacht":
			ersteplan = i
	print("lx_yacht in der Liste: %s" % (ersteplan >= 0))
	if ersteplan >= 0:
		dm._los(ersteplan)
		for k in 150:
			await physics_frame
		var cur := current_scene
		print("Nach dem Sprung: Szene %s, Ort %s, Level da %s" % [cur.name if cur else "?", cur.get("ort") if cur else "?", cur != null and cur.get("level") != null])
	quit()

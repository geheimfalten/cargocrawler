extends SceneTree
## F5-Menue: im Orbit oeffnen, durch Tippen filtern, mit Eingabe springen. Fehlende Bilder meldet es.
##   godot [--headless] --path . -s tools/debugprobe.gd -- speicher=user://probe_f5.res [bilder=DATEI.jpg]
const Menue := preload("res://debugmenue.gd")
var bilder := ""


func taste(k: int, u := 0) -> void:
	for d in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.unicode = u if d else 0
		e.pressed = d
		root.push_input(e, true)
	await process_frame


func foto(n: int) -> void:
	if bilder == "":
		return
	for k in 40: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(bilder.replace(".jpg", "%d.jpg" % n), 0.9)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="): bilder = a.trim_prefix("bilder=")
	change_scene_to_file("res://orbit/orbit.tscn")
	while current_scene == null or current_scene.get("rucksack") == null: await process_frame
	for k in 60: await process_frame
	await taste(KEY_F5)
	var d: Node = current_scene.get_children().filter(func(n: Node) -> bool: return n.get_script() == Menue)[0]
	print("  offen %s, %d Karten, %d Spalten, Pause %s" % [d.visible, d._karten.size(), d._raster.columns, paused])
	for b: Button in d._karten:
		for q in ["a", "i"]:
			if Menue._holen(b.get_meta("ziel"), q) == null: print("  ohne Bild: ", b.get_meta("ziel"), "_", q)
	await taste(KEY_RIGHT)
	await taste(KEY_DOWN)
	await foto(1)
	for c in "yacht": await taste(OS.find_keycode_from_string(c.to_upper()), c.unicode_at(0))
	print("  Filter '%s', Treffer %d, gewaehlt %s" % [d._filter, d._sicht.size(), d._karten[d._i].get_meta("ziel")])
	await foto(2)
	var alt := current_scene
	await taste(KEY_ENTER)
	while current_scene == null or current_scene == alt or current_scene.get("rucksack") == null: await process_frame
	print("  gesprungen nach %s, Pause %s" % [current_scene.ort, paused])
	quit()

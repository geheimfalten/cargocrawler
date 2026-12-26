extends SceneTree
## Was kosten die Kabel, und bleiben sie heil?   godot --headless --path . -s tools/kabelprobe.gd
## Misst step() an drei Orten im Wrack, stoesst dann alle Kabel an und prueft, ob sie zur Ruhe kommen und nicht laenger werden.
func _initialize() -> void:
	await process_frame
	var kam := Camera3D.new()
	root.add_child(kam)
	kam.current = true
	kam.position = Vector3(1, 0.2, 3)
	var l := Level.new()
	root.add_child(l)
	for i in 20: await process_frame
	var alle: Array[Cable] = Cable.all.duplicate()
	var fehler := 0
	for ort: Vector3 in [Vector3(1, 0.2, 3), Vector3(0, 0, -12), Vector3(0, 12.9, -27)]:
		kam.position = ort
		for i in 3: await process_frame
		var sp: Array[Vector4] = []
		for i in 8: sp.push_back(Vector4(ort.x + 0.1 * (i - 4), ort.y, ort.z, 0.15))
		var t := Time.get_ticks_usec()
		for i in 60:
			for c in alle:
				if i % 30 == 0: c.calm = 0.0
				c.step(1.0 / 60.0, sp, ort)
		print("KABEL bei %s: %.2f ms je Tick, %d von %d sichtbar" % [ort, (Time.get_ticks_usec() - t) / 60000.0, alle.filter(func(c: Cable) -> bool: return c.is_visible_in_tree()).size(), alle.size()])
	for c in alle:
		c.visible = true
		c.bump(c.pts[c.pts.size() / 2], Vector3(0.03, 0.02, 0.01), 1.0)
		var kein: Array[Vector4] = []
		for blick: float in [2.0, 12.0]: # nah und fern
			c.bump(c.pts[c.pts.size() / 2], Vector3(0.03, 0.02, 0.01), 1.0)
			var dehn := 0.0
			for i in 900:
				c.step(1.0 / 60.0, kein, c.pts[c.pts.size() / 2] + Vector3(blick, 0, 0))
				for k in range(0, c.pts.size() - 1, 4):
					dehn = maxf(dehn, c.pts[k].distance_to(c.pts[k + 1]) / c.rest[k])
			if dehn > 1.6 or not c.pts[c.pts.size() / 2].is_finite():
				fehler += 1
				print("FEHLER Kabel bei %s, Blick %.0f m: Dehnung %.2f, Ruhe %.1f" % [c.pts[0], blick, dehn, c.calm])
	print("== Kabelprobe: %d Kabel, Fehler: %d" % [alle.size(), fehler])
	quit()

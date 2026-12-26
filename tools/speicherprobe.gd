extends "res://tools/standprobe.gd"
## Uebersteht der Spielstand das Beenden? Zwei Laeufe hintereinander, dazwischen ist das Spiel wirklich aus:
##   godot --headless --fixed-fps 60 --path . -s tools/speicherprobe.gd -- speicher=user://probe.res neu schreiben [im=kontor]
##   godot --headless --fixed-fps 60 --path . -s tools/speicherprobe.gd -- speicher=user://probe.res lesen
const ZETTEL := "user://probe_soll.txt"

func _los() -> void:
	var a := OS.get_cmdline_user_args()
	change_scene_to_file("res://orbit/orbit.tscn")
	var im := ""
	for q in a:
		if q.begins_with("im="): im = q.trim_prefix("im=")
	await _da()
	if "lesen" in a:
		var soll: Dictionary = str_to_var(FileAccess.get_file_as_string(ZETTEL))
		ok("Szene %s, Ort %s" % [m.scene_file_path, m.ort], m.scene_file_path == soll.szene and m.ort == soll.ort)
		gleich("nach dem Neustart", soll.bild, bild())
		ok("Geld %d, vorher %d" % [m.hud.credits, soll.geld], m.hud.credits == soll.geld)
		ok("Aufrüstung da", Ausruestung.hat.has("schneidtiefe"))
		ok("Fundbuch da", m.katalog.gefunden.has("probe"))
		var da := _liste()
		for x: String in soll.liste:
			if da.has(x): da.erase(x)
			else: print("fehlt: ", x)
		for x in da: print("neu: ", x)
		print("== %d Fehler ==" % fehler)
		quit(mini(fehler, 1))
		return
	if im != "":
		m.wechseln(im)
		m = null
		await _da()
	var c: Cutter = m.level.cutter
	for w: Wall in m.level.walls:
		var r: Rect2 = w.rects[0] if w.rects.size() else Rect2()
		if w.ship == null and r.size.x > 1.6 and r.size.y > 1.6:
			var o := r.get_center()
			var p := PackedVector3Array()
			for e: Vector2 in [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(0.4, 0.4), Vector2(-0.4, 0.4), Vector2(-0.4, -0.4)]:
				p.push_back(w.xf * Vector3(o.x + e.x, o.y + e.y, 0.35))
			await zug(p, w.xf.basis.z * -0.7)
			break
	var frei: Array = c.fixed.filter(func(s: Cutter.Solid) -> bool: return s.ship == null and s.node.get_meta("was", "") in ["regal", "werkbank", "spind", "tisch", "wr_schaltschrank"])
	if frei.size():
		var b: AABB = frei[0].box
		await zug(PackedVector3Array([Vector3(b.position.x - 0.1, b.end.y + 0.2, b.get_center().z), Vector3(b.end.x + 0.1, b.end.y + 0.2, b.get_center().z)]), Vector3.DOWN * (b.size.y + 0.5))
	if Cable.all.size():
		Cable.all[0].cut(Cable.all[0].pts.size() / 2, Cable.all[0].pts[Cable.all[0].pts.size() / 2])
	m.hud.credits = 1234
	Ausruestung.nimm("schneidtiefe")
	m.katalog.gefunden.push_back("probe")
	await warte(30)
	print("geschnitten: ", c.stats)
	var f := FileAccess.open(ZETTEL, FileAccess.WRITE)
	f.store_string(var_to_str({"bild": bild(), "geld": 1234, "szene": m.scene_file_path, "ort": m.ort, "liste": _liste()}))
	f.close()
	var t := Time.get_ticks_msec()
	Speicher.ende = false
	m.beenden()
	while Time.get_ticks_msec() - t < 60000:
		await process_frame
		if FileAccess.file_exists(Speicher.pfad): print("Datei nach %d ms: %d KB" % [Time.get_ticks_msec() - t, FileAccess.get_file_as_bytes(Speicher.pfad).size() / 1024])
	print("  FEHLER  Spiel ging nicht zu")

func _da() -> void:
	for i in 3000:
		await process_frame
		m = current_scene
		if m and m.get("level") != null and m.get("hud") != null: break
	await warte(40)

func _liste() -> Array:
	return Loot.all.filter(func(l: Loot) -> bool: return not l.is_queued_for_deletion()).map(func(l: Loot) -> String: return "%s %d Cr %s" % [l.id, l.value, "Stück" if l.piece else ""])

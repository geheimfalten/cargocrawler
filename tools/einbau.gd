extends SceneTree
## Was ist an einem Ort wirklich verbaut, und was ist es wert, wenn man es loest? Schreibt eine JSON-Zeile je Modell.
##   godot --headless --fixed-fps 60 --path . -s tools/einbau.gd -- ort=NAME aus=DATEI.jsonl
## netze=ORDNER sichert dazu die im Code gebauten Teile (Schellen, Rohre, Spanten ...), je Sorte bis zu drei Groessen, fuer modulprobe.gd.
## fest/lose: Zahl der Teile. halter: Halterungen je Modul. abreissbar: Festigkeit steht in GRIP. geraet: haengt am Bordnetz.
## geloest: [Name, kg, Wert], nachdem ein fest verbautes Teil am Stueck geloest wurde. soll: [kg, Wert] aus data/module.json.
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	var c: Cutter = m.level.cutter
	var aus := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("aus="): aus = a.trim_prefix("aus=")
	var soll := {}
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	for a: String in d: soll[d[a].modell] = [d[a].kg, d[a].wert]
	var geraete := {}
	for g: Netz.Geraet in m.level.netz.geraete.values():
		if is_instance_valid(g.node): geraete[g.node.get_instance_id()] = g.titel
	var q := {}
	for l: Loot in Loot.all:
		if not q.has(l.id): q[l.id] = {"id": l.id, "ort": m.ort, "fest": 0, "lose": 0, "halter": [], "titel": l.title, "kg": l.kg, "wert": l.value, "modul": l.is_module}
		q[l.id].lose += 1
		if not q[l.id].halter.has(l.mounts.size()): q[l.id].halter.push_back(l.mounts.size())
		if geraete.has(l.get_instance_id()): q[l.id]["geraet"] = geraete[l.get_instance_id()]
	var ordner := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("netze="): ordner = a.trim_prefix("netze=")
	if ordner != "":
		DirAccess.make_dir_recursive_absolute(ordner)
		var schon := {}
		for s: Cutter.Solid in c.fixed:
			var w := String(s.node.get_meta("was", ""))
			if w == "" or m.level.has_mesh(w) or w.begins_with("asteroid"): continue
			var g := s.mi.mesh.get_aabb().size.snapped(Vector3.ONE * 0.05)
			if not schon.has(w): schon[w] = []
			if schon[w].size() >= 3 or schon[w].has(g): continue
			schon[w].push_back(g)
			ResourceSaver.save(s.mi.mesh, "%s/%s_%s_%d.res" % [ordner, w, m.ort, schon[w].size()])
	var probe := {}
	for s: Cutter.Solid in c.fixed:
		var w := String(s.node.get_meta("was", ""))
		if w == "": continue
		if not q.has(w): q[w] = {"id": w, "ort": m.ort, "fest": 0, "lose": 0, "titel": Cutter._name(w)}
		q[w].fest += 1
		if m.GRIP.has(w): q[w]["abreissbar"] = m.GRIP[w]
		if geraete.has(s.node.get_instance_id()): q[w]["geraet"] = geraete[s.node.get_instance_id()]
		if m.level.has_mesh(w) and not s.node.has_meta("schale") and not probe.has(w): probe[w] = s
	for w: String in q: if soll.has(w): q[w]["soll"] = soll[w]
	for w: String in probe:
		var s: Cutter.Solid = probe[w]
		if s.task >= 0 or not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or not c.fixed.has(s): continue
		var l: Loot = await c.loosen(s, Vector3.ZERO)
		if l: q[w]["geloest"] = [l.title, snappedf(l.kg, 0.1), l.value]
	var f := FileAccess.open(aus, FileAccess.WRITE) if aus != "" else null
	for w: String in q:
		if f: f.store_line(JSON.stringify(q[w]))
		else: print(JSON.stringify(q[w]))
	if f: f.close()
	print("== einbau %s: %d Modelle" % [m.ort, q.size()])
	quit()

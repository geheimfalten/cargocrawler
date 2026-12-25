extends SceneTree
## Zaehlt an einem Ort nach, was wirklich da ist, und schreibt es nach data/orte.json. Daraus zeichnet der Teilekatalog seine Ortsblaetter.
## Ein Ort je Aufruf: godot --headless --path . -s tools/ortsregister.gd -- ort=tanker [pruefen]   (alle: bash tools/ortsregister.sh)
const DATEI := "res://data/orte.json"
const WRACK := {"hangar": "Hangar", "gang_a": "Gang A", "lager": "Lager", "knoten": "Knoten", "gang_b": "Gang B", "crew": "Crewtrakt", "steig": "Aufstieg", "reaktor": "Reaktorraum"}


func _initialize() -> void:
	_los()


func _los() -> void:
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 5:
		await physics_frame
	var level: Level = m.level
	var ort: String = m.ort
	var titel := WRACK.duplicate()
	for r: Array in level.plan.d.get("raeume", []):
		titel[r[0]] = r[1]
	var q := {"titel": level.plan.d.titel, "raeume": [], "module": [], "lose": [0, 0]}
	for n: String in titel:
		if level.rooms.has(n):
			var b: AABB = level.rooms[n]
			q.raeume.push_back([titel[n], _r(b.position), _r(b.end)])
	for l in Loot.all:
		if l.has_meta("ware") or l.id == "h_turnbeutel" or l.has_meta("papier") or l.note != "" or l.global_position.length() > 250.0: # weiter weg warten Schiffe auf ihren Auftritt
			continue
		if l.is_module and l.value > 0:
			var wo := "außen"
			for n: String in titel:
				if level.rooms.has(n) and (level.rooms[n] as AABB).grow(0.3).has_point(l.global_position):
					wo = titel[n]
			q.module.push_back([l.id, l.title, l.value, _r(l.global_position), wo])
		elif not l.piece:
			q.lose[0] += 1
			q.lose[1] += l.value
	q.module.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2] or a[2] == b[2] and str(a) < str(b))
	var alles: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else {}
	var geld := 0
	for x: Array in q.module:
		geld += x[2]
	print("%s: %d Räume, %d Module (%d Cr), lose %d (%d Cr)" % [ort, q.raeume.size(), q.module.size(), geld, q.lose[0], q.lose[1]])
	if OS.get_cmdline_user_args().has("pruefen"):
		var alt: Dictionary = alles.get(ort, {})
		var gleich: bool = alt.size() and alt.module.map(func(x: Array) -> String: return x[1]) == q.module.map(func(x: Array) -> String: return x[1]) and alt.raeume.size() == q.raeume.size()
		print("  ok      Register stimmt" if gleich else "  FEHLER  %s: Register ist veraltet, tools/ortsregister.sh laufen lassen" % ort)
		quit(0 if gleich else 1)
		return
	alles[ort] = q
	var zeilen := alles.keys().map(func(k: String) -> String: return "%s: %s" % [JSON.stringify(k), JSON.stringify(alles[k])])
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	f.store_string("{\n" + ",\n".join(PackedStringArray(zeilen)) + "\n}\n")
	f.close()
	quit()


func _r(v: Vector3) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]

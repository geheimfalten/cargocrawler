extends SceneTree
## Zaehlt an einem Ort nach, was wirklich da ist, und schreibt es nach data/orte.json. Daraus zeichnet der Teilekatalog seine Ortsblaetter.
## Aufruf ueber bash tools/ortsregister.sh, das nur zaehlt, was sich geaendert hat. Von Hand:
##   godot --headless --path . -s tools/ortsregister.gd -- liste              was veraltet ist, ohne ein Level zu bauen
##   godot --headless --path . -s tools/ortsregister.gd -- ort=tanker [pruefen]
##   ort=pruefschiff plan=raetsel zaehlt einen Plan, den main.gd noch nicht als Ort kennt
const Wert := preload("res://wert.gd")
const DATEI := "res://data/orte.json"
const WRACK := {"hangar": "Hangar", "gang_a": "Gang A", "lager": "Lager", "knoten": "Knoten", "gang_b": "Gang B", "crew": "Crewtrakt", "steig": "Aufstieg", "reaktor": "Reaktorraum"}
## Raeume des Unterschlupfs: steht mit im Level des Wracks und wird mit ihm gezaehlt
const BASIS := {"b_raum": "Werkstatt", "b_schleuse": "Schleuse", "b_stollen": "Stollen", "b_kehre": "Kehre", "b_gang2": "Gang", "b_versteck": "", "b_flur": "Flur", "b_schleuse2": "Dock", "b_eck": "Eckraum", "b_k1": "Kabine 1", "b_k2": "Kabine 2",
	"b_k3": "Kabine 3", "b_k4": "Kabine 4", "b_k5": "Kabine 5", "b_funk": "Funkraum", "b_kueche": "Küche", "b_o_flur": "Flur oben", "b_o_wasch": "Waschraum", "b_o_lager": "Vorratslager", "b_o_wohn": "Aufenthalt", "b_o_ausguck": "Ausguck"}
## stand: Preise und der Plan des Orts, aendert sich davon etwas, wird neu gezaehlt. bau: Skripte, die alle Schiffe aufstellen.
## Daran arbeitet immer jemand, und die Zahlen bleiben fast immer gleich, deshalb gibt es dafuer nur einen Hinweis.
const PREISE := ["data/items.json", "data/module.json", "data/handel.json", "wert.gd"]
const BAU := ["world/level.gd", "world/builder.gd", "world/loot.gd", "world/nachruestung.gd"]
const WERFT := ["world/werft.gd", "world/baukasten.gd", "world/bauplan.gd"]
const RICHTLINIE := ["world/pruefschiff.gd", "world/einbau.gd"]


## Alle Orte: was main.gd kennt, dazu was im Teilekatalog schon einen Text hat.
static func alle_orte() -> Array:
	var out: Array = _main().ORTE.filter(func(o: String) -> bool: return o != "orbit")
	for o: String in JSON.parse_string(FileAccess.get_file_as_string("res://data/katalog.json")).orte:
		if not out.has(o) and o != "unterschlupf":
			out.push_back(o)
	return out


static func _main() -> Dictionary:
	return (load("res://main.gd") as Script).get_script_constant_map()


## Nach der Richtlinie gebaut, auch wenn main.gd den Ort noch nicht kennt
static func richtlinie(o: String) -> bool:
	return _main().NACH_RICHTLINIE.has(o) or not _main().ORTE.has(o)


## Fingerabdruck der Preise und aller Dateien, die nur diesen Ort beschreiben. Das Wrack steht in level.gd selbst
static func stand(o: String) -> String:
	var d: Array = PREISE.duplicate()
	if o == "wrack":
		d += ["world/level.gd", "world/hideout.gd"]
	for f in DirAccess.get_files_at("res://data/schiffe"):
		if f.ends_with(".json") and (f == o + ".json" or f.begins_with(o + "_")) or f == "ausstattung.json":
			d.push_back("data/schiffe/" + f)
	var plan := "res://data/schiffe/%s.json" % o
	if FileAccess.file_exists(plan):
		var p: Variant = JSON.parse_string(FileAccess.get_file_as_string(plan))
		if p is Dictionary and p.has("zusatz"):
			d.push_back("world/%s.gd" % p.zusatz)
	return _abdruck(d)


static func bau(o: String) -> String:
	return _abdruck(BAU + ([] if o == "wrack" else WERFT + (RICHTLINIE if richtlinie(o) else [])))


static func _abdruck(d: Array) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	for f: String in d:
		h.update((f + "\n" + FileAccess.get_file_as_string("res://" + f).replace("\r", "") + "\n").to_utf8_buffer())
	return h.finish().hex_encode().left(16)


## Orte, deren Zaehlung fehlt oder aus einem aelteren Stand stammt
static func veraltet() -> Array:
	var alles := _lesen()
	return alle_orte().filter(func(o: String) -> bool: return not alles.has(o) or alles[o].get("stand", "") != stand(o))


static func _lesen() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else {}


func _initialize() -> void:
	if OS.get_cmdline_user_args().has("liste"):
		var alt := veraltet()
		var alles := _lesen()
		for o: String in alle_orte():
			print("ORT %s %s %s" % [o, "alt" if alt.has(o) else ("frisch" if alles[o].get("bau", "") == bau(o) else "skript"), "plan" if not _main().ORTE.has(o) else "ort"])
		quit()
		return
	_los()


func _los() -> void:
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 5:
		await physics_frame
	var level: Level = m.level
	var ort: String = m.ort
	for a in OS.get_cmdline_user_args():
		if a.begins_with("plan="):
			ort = a.trim_prefix("plan=")
	var druck := stand(ort)
	var titel := WRACK.duplicate()
	for r: Array in level.plan.d.get("raeume", []):
		titel[r[0]] = r[1]
	var q := {"titel": level.plan.d.titel, "raeume": [], "module": [], "lose": [0, 0], "stand": druck, "bau": bau(ort)}
	for n: String in titel:
		if level.rooms.has(n):
			var b: AABB = level.rooms[n]
			q.raeume.push_back([titel[n], _r(b.position), _r(b.end)])
	for l in Loot.all:
		if l.has_meta("ware") or l.id.begins_with("dm_") or l.id == "h_turnbeutel" or l.has_meta("papier") or l.note != "" or l.global_position.length() > 250.0: # weiter weg warten Schiffe auf ihren Auftritt
			continue
		if l.is_module and l.value > 0:
			q.module.push_back([l.id, l.title, l.value, _r(l.global_position), _wo(level, titel, l.global_position)])
		elif not l.piece:
			q.lose[0] += 1
			q.lose[1] += l.value
	for s in level.cutter.fixed: # fest Eingebautes, das heil herausgeschnitten seinen vollen Wert bringt
		if not is_instance_valid(s.node) or s.node is Loot or s.ship:
			continue
		var was := String(s.node.get_meta("was", ""))
		var at: Vector3 = s.mi.global_transform * s.mi.mesh.get_aabb().get_center()
		if not Wert.tabelle().has(was) or at.length() > 250.0 or not s.mi.global_basis.get_scale().is_equal_approx(Vector3.ONE):
			continue
		var w: Array = Wert.tabelle()[was]
		q.module.push_back([was, w[3], int(w[0]), _r(at), _wo(level, titel, at)])
	q.module.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2] or a[2] == b[2] and str(a) < str(b))
	var alles := _lesen()
	var geld := 0
	for x: Array in q.module:
		geld += x[2]
	print("%s: %d Räume, %d Module (%d Cr), lose %d (%d Cr)" % [ort, q.raeume.size(), q.module.size(), geld, q.lose[0], q.lose[1]])
	if OS.get_cmdline_user_args().has("pruefen"):
		var gleich := alles.has(ort) and _inhalt(alles[ort]) == _inhalt(q)
		print("  ok      Register stimmt" if gleich else "  FEHLER  %s: Register ist veraltet, tools/ortsregister.sh laufen lassen" % ort)
		quit(0 if gleich else 1)
		return
	if druck != stand(ort): # jemand hat waehrend des Zaehlens gespeichert
		print("  FEHLER  %s: Dateien haben sich beim Zählen geändert, bitte wiederholen" % ort)
		quit(1)
		return
	var war: Dictionary = alles.get(ort, {})
	print("  ok      " + ("unverändert" if war.size() and _inhalt(war) == _inhalt(q) else "neu gezählt"))
	alles[ort] = q
	if ort == "wrack":
		var b := {"titel": "Unterschlupf", "raeume": [], "module": [], "lose": [0, 0]}
		for n: String in BASIS:
			if level.rooms.has(n):
				b.raeume.push_back([BASIS[n], _r((level.rooms[n] as AABB).position), _r((level.rooms[n] as AABB).end)])
		for l in Loot.all:
			if not l.has_meta("papier") and not l.id.begins_with("dm_") and l.note == "" and _wo(level, BASIS, l.global_position) != "außen":
				b.lose[0] += 1
				b.lose[1] += l.value
		alles["unterschlupf"] = b
	var zeilen := alles.keys().map(func(k: String) -> String: return "%s: %s" % [JSON.stringify(k), JSON.stringify(alles[k])])
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	f.store_string("{\n" + ",\n".join(PackedStringArray(zeilen)) + "\n}\n")
	f.close()
	quit()


## Zum Vergleichen: ohne Fingerabdruck, Zahlen wie nach dem Lesen aus der Datei
func _inhalt(q: Dictionary) -> String:
	var d := q.duplicate()
	d.erase("stand")
	d.erase("bau")
	return JSON.stringify(JSON.parse_string(JSON.stringify(d)))


func _wo(level: Level, titel: Dictionary, at: Vector3) -> String:
	for n: String in titel:
		if level.rooms.has(n) and (level.rooms[n] as AABB).grow(0.3).has_point(at):
			return titel[n]
	return "außen"


func _r(v: Vector3) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]

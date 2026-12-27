extends SceneTree
## Sprengen auf der Abbaustation: Rohre ins Bohrloch, Kappe, Sprengung (Zuender-Kurbeln selbst nicht gespielt).
##   godot --headless --fixed-fps 60 --path . -s tools/sprengprobe.gd -- ort=abbau
var m: Node
var L: Level


func _s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func _erz() -> int:
	var n := 0
	for l in Loot.all:
		if is_instance_valid(l) and l.id.begins_with("ab_erz") or l.id.begins_with("ab_fels") or l.id.begins_with("ab_brocken"):
			n += 1
	return n


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(2.0)
	L = m.level
	var sp: Node
	for n in L.get_children():
		if n.get_script() and String(n.get_script().resource_path).ends_with("abbau_sprengen.gd"):
			sp = n
	if sp == null:
		print("kein abbau_sprengen!")
		quit()
		return
	print("bereit %s, Mitte %s, Rohre im Level: " % [sp._bereit, sp._mitte])
	var rohre: Array[Loot] = []
	var kappe: Loot
	var zuender: Loot
	for l in Loot.all:
		if l.id == "ut_ladungsrohr":
			rohre.push_back(l)
		if l.id == "ut_bohrlochkappe":
			kappe = l
		if l.id == "ut_zuender":
			zuender = l
	print("Rohre %d, Kappe %s, Zuender %s" % [rohre.size(), kappe != null, zuender != null])
	for r in rohre.slice(0, 3):
		r.global_position = sp._mitte + sp._oben * 0.3
		r.linear_velocity = Vector3.ZERO
		r.freeze = false
		await _s(1.2)
	print("im Loch: %d Rohre" % sp._rohre.size())
	if kappe != null:
		kappe.global_position = sp._mitte + sp._oben * 0.35
		kappe.linear_velocity = Vector3.ZERO
		kappe.freeze = false
		await _s(1.2)
	print("Kappe drauf: %s" % [sp._kappe != null])
	var vor := _erz()
	sp._sprengen()
	await _s(2.0)
	print("Brocken: %d -> %d, Rohre im Loch %d" % [vor, _erz(), sp._rohre.size()])
	quit()

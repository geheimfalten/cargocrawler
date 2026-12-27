extends SceneTree
## Werftschiff: Aufbau und Wirkungen (Verpackung, Schweissarm, Traktor, Rahmen).
##   godot --headless --fixed-fps 60 --path . -s tools/werftschiffprobe.gd -- ort=pruefschiff plan=werftschiff
var m: Node
var L: Level
var w: Stellwerk
var t: Dictionary


func _s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func _loot(id_: String, kg: float, wert: int, p: Vector3) -> Loot:
	var l := Loot.make(id_, id_, kg, wert)
	l.is_module = true
	l.position = p
	L.add_child(l)
	return l


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(1.0)
	L = m.level
	w = L.netz
	t = L.get_meta("abbau_teile", L.get_meta("werft_teile", {}))
	for n in ["verpackung", "schweissarm", "traktor", "ring", "stase"]:
		print("%-12s laeuft %s %s" % [n, w.geraete[n].laeuft, w.geraete[n].grund])

	# --- Verpackung
	w.stellen(w.geraete.verpackung, "Programm", 1)
	var mitte: Vector3 = t.verpackung_mitte
	var vor := 0
	for l in Loot.all:
		if l.id == "ut_palette_folie":
			vor += 1
	var gut: Array[Loot] = t.verpackungsgut
	var kg := 0.0
	var wert := 0
	for l in gut:
		if is_instance_valid(l):
			kg += l.kg
			wert += l.value
	print("Verpackungsgut: %d Stueck, %.1f kg, %d Cr" % [gut.size(), kg, wert])
	await _s(1.0)
	var in_zone := 0
	for l in gut:
		if is_instance_valid(l) and l.global_position.distance_to(mitte) < 1.0:
			in_zone += 1
	print("im Wickelkreis: %d von %d, Mitte %s" % [in_zone, gut.size(), mitte])
	for l in gut:
		if is_instance_valid(l):
			print("   gut %s bei %s frei=%s" % [l.id, l.global_position, not l.freeze])
	# Zwei lose Stuecke selbst hineinlegen
	var a := _loot("ut_flickplatte", 5.0, 100, mitte + Vector3(0.2, 0.1, 0))
	var b := _loot("ut_zuender", 3.0, 50, mitte + Vector3(-0.2, 0.1, 0))
	a.freeze = false
	b.freeze = false
	await _s(6.0)
	var pakete: Array[Loot] = []
	for l in Loot.all:
		if l.id == "ut_palette_folie" and is_instance_valid(l):
			pakete.push_back(l)
	print("Pakete: %d (vorher %d), probe_a lebt %s" % [pakete.size(), vor, is_instance_valid(a) and a.is_inside_tree()])
	for p in pakete:
		print("  Paket %s %.1f kg %d Cr  %s" % [p.title, p.kg, p.value, p.info])

	# --- Traktorschale
	var schale: Node3D = t.traktor_schale
	var vorn := schale.global_transform * Vector3(0, 0, -4.0)
	var k1 := _loot("ut_ladungsrohr", 5.0, 10, vorn)
	k1.gravity_scale = 0.0
	w.stellen(w.geraete.traktor, "Zug", 1)
	w.stellen(w.geraete.traktor, "Reichweite", 1)
	var d0 := k1.global_position.distance_to(schale.global_position)
	await _s(3.0)
	print("Traktor ziehen: Abstand %.2f -> %.2f m, Tempo %.2f" % [d0, k1.global_position.distance_to(schale.global_position), k1.linear_velocity.length()])
	w.stellen(w.geraete.traktor, "Zug", 2)
	k1.global_position = schale.global_transform * Vector3(0, 0, -2.0)
	k1.linear_velocity = Vector3.ZERO
	d0 = k1.global_position.distance_to(schale.global_position)
	await _s(3.0)
	print("Traktor stossen: Abstand %.2f -> %.2f m" % [d0, k1.global_position.distance_to(schale.global_position)])
	w.stellen(w.geraete.traktor, "Zug", 0)

	# --- Rahmen
	var r2: Node3D = t.rahmen_2
	var xf: Transform3D = r2.get_meta("rahmen")
	var c2: Loot = _loot("ut_container_halb", 300.0, 400, xf.origin + Vector3(0.1, 0.4, 0))
	c2.freeze = false
	print("Station bei %s, Mitte %s, Rahmen 2 bei %s" % [(t.verpackung as Node3D).global_position, mitte, xf.origin])
	print("Rahmen 2 belegt vorher: %s, Container 2 %s" % [r2.get_meta("belegt", false), is_instance_valid(c2)])
	if is_instance_valid(c2):
		c2.freeze = false
		c2.global_transform = Transform3D(xf.basis, xf.origin + Vector3(0.1, 0.2, 0))
		c2.linear_velocity = Vector3.ZERO
	for n in L.get_children():
		if n.get_script() and String(n.get_script().resource_path).ends_with("werft_rahmen.gd"):
			print("  _container: %s, Netz.heil(Loot) %s, Netz.heil(Rahmen) %s, Plaetze %d, Tempo %.2f, Abstand %.2f" % [n._container(c2), Netz.heil(c2), Netz.heil(r2), n._plaetze.size(), c2.linear_velocity.length(), c2.global_position.distance_to(xf.origin)])
	await _s(2.0)
	print("Rahmen 2 belegt nachher: %s, Container frei %s" % [r2.get_meta("belegt", false), is_instance_valid(c2) and not c2.freeze])
	# --- Schweissarm
	var kopf: Vector3 = (t.schweissarm as Node3D).global_transform * Vector3(0, -1.9, -0.3)
	w.stellen(w.geraete.schweissarm, "Betrieb", 1)
	var s1 := _loot("ut_flickplatte", 2.0, 20, kopf + Vector3(0.0, 0.0, 0.0))
	var s2 := _loot("ut_flickplatte", 2.0, 20, kopf + Vector3(0.05, 0.0, 0.0))
	for x in [s1, s2]:
		x.gravity_scale = 0.0
		x.freeze = false
	await _s(7.0)
	print("Schweissarm: Kopf %s, s1 geschweisst %s, s2 geschweisst %s, Wert %d/%d" % [kopf, s1.has_meta("geschweisst"), s2.has_meta("geschweisst"), s1.value, s2.value])

	# --- Greifarm
	var arm: ShipArm = t.get("greifarm")
	if arm == null:
		print("Greifarm fehlt!")
	else:
		print("Greifarm: Teile %d, ganz %s, pult laeuft %s %s" % [arm.parts.size(), arm.whole(), w.geraete.pult_arm.laeuft, w.geraete.pult_arm.grund])
		w.stellen(w.geraete.arm, "Antrieb", 1)
		arm.active = true
		print("  strom %s pult_an %s aim %s unten %s defekt %s" % [arm._strom(), arm._pult_an(), arm.aim, arm._unten(), arm._defekt])
		var c0: Vector3 = arm.claw.global_position
		for k in 60:
			arm.steer(Vector3(0, 0, -1), 1.0 / 60.0)
			await physics_frame
		print("  aim nachher %s, frei(z) %s" % [arm.aim, arm._frei(Vector3(0, 0, -0.01))])
		print("  Klaue bewegt: %.2f m" % c0.distance_to(arm.claw.global_position))
		var gl := _loot("ut_zuender", 3.0, 90, arm.claw.global_position)
		gl.gravity_scale = 0.0
		gl.freeze = false
		await _s(0.3)
		arm.grip()
		await _s(0.5)
		print("  gegriffen: %s" % [arm.held != null])
		if arm.held != null:
			arm.grip()

	# --- Lampen
	var lp := _loot("ut_lampe_strahler", 1.0, 30, (L.start as Vector3) + Vector3(0, 0.5, 0))
	lp.gravity_scale = 0.0
	lp.freeze = false
	await _s(1.0)
	var lichter := 0
	for ch in lp.get_children():
		if ch is Light3D:
			lichter += 1
	print("Lampe: Lichter %d" % lichter)
	lp.linear_velocity = Vector3(0, 0, 3.0)
	await _s(0.1)
	lp.linear_velocity = Vector3.ZERO
	await _s(0.5)
	var li2 := 0
	for ch in lp.get_children():
		if ch is Light3D and (ch as Light3D).visible and (ch as Light3D).light_energy > 0.0:
			li2 += 1
	var splitter := 0
	for x in Loot.all:
		if x.id == "splitter_1":
			splitter += 1
	print("Lampe nach Stoss: Licht an %d, zerbrochen %s, Splitter %d" % [li2, lp.has_meta("zerbrochen"), splitter])
	quit()

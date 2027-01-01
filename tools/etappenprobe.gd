extends SceneTree
## Etappen aus PLAYTEST.md ueber den echten Spielstart (orbit.tscn), mit Speichern und Neustart dazwischen:
##   godot --headless --fixed-fps 60 --path . -s tools/etappenprobe.gd -- speicher=user://probe_etappe.res neu stand
##   godot --headless --fixed-fps 60 --path . -s tools/etappenprobe.gd -- speicher=user://probe_etappe.res neu ort=4 bei=zug zug
##   godot --headless --fixed-fps 60 --path . -s tools/etappenprobe.gd -- speicher=user://probe_etappe.res neu auftrag   (danach: nochmal auftragda)
##   ... neu kabel   (danach: nochmal kabelda)   Zerfallsbatterie und Magnetgreifer im Wrack anbringen und verbinden
##   danach jeweils: ... -- speicher=user://probe_etappe.res nochmal [zugda]
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func _da(alt: Node) -> Node:
	while current_scene == null or current_scene == alt or current_scene.get("p") == null or current_scene.get("rucksack") == null:
		await process_frame
	await warte(90)
	return current_scene


func _teile() -> Array:
	return Loot.all.filter(func(l: Loot) -> bool: return is_instance_valid(l) and l.id.begins_with("sp_") and l.id != "sp_kiste")


func _los() -> void:
	var a := OS.get_cmdline_user_args()
	change_scene_to_file("res://orbit/orbit.tscn")
	var m: Node = await _da(null)
	if "stand" in a:
		var t := _teile()
		var kiste: Array = Loot.all.filter(func(l: Loot) -> bool: return l.id == "sp_kiste")
		ok("Pruefstand steht im normal gestarteten Wrack: %d Teile, %d Kiste" % [t.size(), kiste.size()], t.size() == 6 and kiste.size() == 1)
		if t.size() == 6 and kiste.size() == 1:
			ok("nach dem Aufbau haengt alles", t.all(func(l: Loot) -> bool: return l.freeze))
			m.p.teleport(kiste[0].global_position + Vector3(0, 0.3, -1.2), Basis.IDENTITY)
			await warte(5)
			m.p.grabbed.emit(kiste[0])
			ok("Kiste fuellt den Vorrat: %s" % [Ausruestung.hat], Ausruestung.hat.get("sz_ladung", 0) == 3 and Ausruestung.hat.get("sz_zelle", 0) == 20)
			var geld: int = m.hud.credits
			for l: Loot in t:
				for h in l.mounts.duplicate():
					l.unmount(h)
				if l.freeze or l.share >= 0.995:
					l.queue_free()
			await warte(60)
			ok("Praemie: %d Cr" % (m.hud.credits - geld), m.hud.credits - geld == 150)
		m.wechseln("kontor")
		var k: Node = await _da(m)
		ok("beim Haendler noch %d Cr" % k.hud.credits, k.hud.credits == 150)
		ok("Vorrat reist mit", Ausruestung.hat.get("sz_mine", 0) == 3)
		k.wechseln("orbit")
		m = await _da(k)
		ok("Stand steht nach der Rueckkehr wieder: %d" % _teile().size(), _teile().size() == 6)
	elif "auftrag" in a:
		var A := load("res://auftrag.gd") as GDScript
		print("  gesucht: %s" % [["kontor", "kraemer", "tauschhof"].map(func(h: String) -> String: return h + " " + A.was(h))])
		var s: Dictionary = A._bereit()
		s.offen["kontor"] = {"gut": "modul", "ziel": A.offen("kraemer").get("ziel", "mond"), "n": 2, "da": 1, "ertrag": 90, "bis": A.Markt.heute() + 15}
		s.fertig["kraemer"] = 2
		m.hud.credits += 1
		m.wechseln("kontor")
		m = await _da(m)
	elif "kabel" in a or "kabelda" in a:
		var b := Bordgeraete.bei(m.level)
		if "kabel" in a:
			var lose := Loot.all.filter(func(l: Loot) -> bool: return l.id.begins_with("nm_") and not l.freeze)
			print("  lose im Wrack: %s" % [lose.map(func(l: Loot) -> String: return "%s %s %s" % [l.title, l.global_position.snapped(Vector3.ONE * 0.1), m.level.sight.room_at(l.global_position)])])
			ok("vier Geraete liegen im Wrack", lose.size() == 4)
			var n := 0
			for id: String in ["nm_zerfallsbatterie", "nm_magnetgreifer"]:
				var l: Loot = lose.filter(func(x: Loot) -> bool: return x.id == id)[0]
				l.position = Vector3(-2.0 + 3.0 * n, 2.7, 0.0)
				l.reset_physics_interpolation()
				n += 1
				await warte(3)
				print("  %s: %s" % [l.title, b.anbringen(l)])
			var x: Bordgeraete.Ding = b.dinge[-2]
			var y: Bordgeraete.Ding = b.dinge[-1]
			b.verlegen(x.name + ".netz", y.name + ".netz", PackedVector3Array([b.buchse(x, "netz"), b.buchse(y, "netz")]))
			await warte(30)
			ok("Batterie treibt den Magneten", y.g.laeuft)
			var v: Array = b.werk.geraete.values().filter(func(g: Netz.Geraet) -> bool: return g.titel.begins_with("Verteiler") and Netz.heil(g.node))
			ok("Verteiler im Wrack nehmen Kabel an: %s" % [b.anschluss(v[0].node, v[0].node.global_position)], b.anschluss(v[0].node, v[0].node.global_position).size() == 4)
			for ort: String in ["kontor", "orbit"]:
				var alt := m
				m.wechseln(ort)
				m = await _da(alt)
			b = Bordgeraete.bei(m.level)
		var da := b.dinge.filter(func(q: Bordgeraete.Ding) -> bool: return q.eigen)
		ok("beide Geraete haengen noch, der Magnet laeuft", da.size() == 2 and da[1].g.laeuft and b.strecken.size() == 1)
		ok("und liegen nicht doppelt herum", Loot.all.filter(func(l: Loot) -> bool: return l.id in ["nm_zerfallsbatterie", "nm_magnetgreifer"]).size() == 2)
		print("== %d Fehler ==" % fehler)
		quit(mini(fehler, 1))
		return
	elif "zug" in a:
		var r: Node3D = m.level.koerper.filter(func(x: Node3D) -> bool: return x.art == "wrack:zug")[0]
		ok("Start neben dem Zug, %.1f m" % r.luecke(m.p.com), r.luecke(m.p.com) < 6.0)
		var s: Array = r.teile.filter(func(x: Variant) -> bool: return is_instance_valid(x.node) and x.node.get_meta("was", "") == "ct_container_blau" and x.node.has_meta("bergung"))
		m.level.cutter.loosen(s[0], r.tempo(s[0].mi.global_position))
		await warte(30)
		var l: Loot = Loot.all.filter(func(x: Loot) -> bool: return x.id == "ct_container_blau" and x.has_meta("bergung") and not x.freeze)[0]
		var c: Vector3 = m.level.bergung.mitte(l)
		var raus := (c - r.global_position).normalized()
		m.p.teleport(c + raus * 1.6, r.global_basis, l.linear_velocity)
		m.cam.look_at(m.cam.global_position + raus)
		var neben: Node = m.p.schiff
		await physics_frame
		m.operate()
		ok("B setzt die Boje (im Schiff: %s)" % [neben.titel if neben else "nein"], l.has_meta("boje"))
		if not l.has_meta("boje"):
			m.level.bergung.boje(m.level.bergung.mitte(l), raus)
		for k in 30:
			m.p.teleport(r.global_transform * Vector3(0, r.halb.y + 2.0, 0), r.global_basis, r.tempo(r.global_position))
			await warte(30)
		ok("Geld %d" % m.hud.credits, m.hud.credits > 200)
		var alt := m
		m.wechseln("tauschhof")
		m = await _da(alt)
		alt = m
		m.wechseln("orbit")
		m = await _da(alt)
	if "auftrag" in a or "auftragda" in a:
		var A := load("res://auftrag.gd") as GDScript
		var o: Dictionary = A.offen("kontor")
		ok("Auftrag im Kontor: %s, Kredit beim Kraemer +%d" % [A.kurz("kontor"), A.kredit("kraemer")], o.get("da", 0) == 1 and o.get("ertrag", 0) == 90 and A.kredit("kraemer") == 200)
		print("== %d Fehler ==" % fehler)
		quit(mini(fehler, 1))
		return
	var zug: Array = m.level.koerper.filter(func(x: Node3D) -> bool: return x.art == "wrack:zug")
	var liste: Array = m.level.bergung.zeilen(zug[0]).map(func(q: Array) -> String: return q[1]) if zug.size() else []
	print("stand: Geld %d, Zug: %s" % [m.hud.credits, liste])
	if "zug" in a or "zugda" in a:
		ok("genau ein Container verkauft und nicht wieder da", liste.filter(func(x: String) -> bool: return x.contains("verkauft")).size() == 1)
	if "nochmal" in a:
		ok("nach dem Neustart: %s, %d Cr" % [m.scene_file_path, m.hud.credits], m.hud.credits > 0)
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))

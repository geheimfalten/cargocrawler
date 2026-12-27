extends SceneTree
## Kommt man aus dem Orbit an Bord und wieder zurueck? Mit echtem Szenenwechsel:
##   godot --headless --fixed-fps 60 --path . -s tools/ortprobe.gd [-- raetsel abbau]
const Main := preload("res://main.gd")
const Feld := preload("res://orbit/feld.gd")
const System := preload("res://orbit/system.gd")
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


## Bis die naechste Szene steht
func _da(alt: Node) -> Node:
	while current_scene == null or current_scene == alt or current_scene.get("p") == null or current_scene.get("rucksack") == null:
		await process_frame
	for k in 60:
		await physics_frame
	return current_scene


func _los() -> void:
	var liste := Array(OS.get_cmdline_user_args()).filter(func(a: String) -> bool: return System.BORD.has(a))
	for o: String in liste if liste.size() else ["raetsel", "abbau"]:
		var nr: int = System.wo(o, false)
		print("== %s bei %s" % [o, System.ORTE[nr].name if nr >= 0 else "keinem Ziel"])
		Main.ort = "orbit"
		Main._davor = o # so beginnt der Orbit gleich beim richtigen Ziel
		var alt := current_scene
		change_scene_to_file("res://orbit/orbit.tscn")
		var m: Node = await _da(alt)
		var s: Array = m.level.koerper.filter(func(r: Node3D) -> bool: return r.bord == o)
		ok("Schiff im Orbit", s.size() == 1 and Feld.ort == nr)
		if s.is_empty():
			continue
		m.p.teleport(s[0].global_position, s[0].global_basis, s[0].tempo(s[0].global_position))
		for k in 20:
			await physics_frame
		m.operate()
		var t0 := Time.get_ticks_msec()
		var b: Node = await _da(m)
		ok("an Bord: %s, nach %.1f s" % [b.level.plan.d.titel, (Time.get_ticks_msec() - t0) / 1000.0], b.ort == o)
		print("  lose Bordgeraete: %s" % [Loot.all.filter(func(l: Loot) -> bool: return l.id.begins_with("nm_") and not l.freeze).map(func(l: Loot) -> String: return l.title)])
		ok("Start in einem Raum", b.level.cells.any(func(c: Variant) -> bool: return c.box.has_point(b.p.com)))
		var aus: Node = b.get_children().filter(func(n: Node) -> bool: return n.get_script() == load("res://orbit/ausgang.gd"))[0]
		var fern := 0.0
		for l: Loot in Loot.all:
			if not l.freeze:
				fern = maxf(fern, aus.abstand(l.global_position))
		print("  fernstes lose Teil %.1f m neben der Huelle, Rueckweg ab %.0f m" % [fern, aus.WEG])
		b.p.teleport(aus._box.end + Vector3.ONE * 25.0, Basis.IDENTITY)
		m = await _da(b)
		ok("zurueck im Orbit am selben Ziel", m.scene_file_path.contains("orbit") and Feld.ort == nr)
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))

extends SceneTree
## Sonnenuhr: Koerbe fahren und lassen sich am Pult abschalten, der Ringstrom haelt einen Schnitt aus und den zweiten nicht.
##   godot --headless --fixed-fps 60 --path . -s tools/ringprobe.gd     (ohne speicher=)
const Main := preload("res://main.gd")
var bad := 0


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func kappen(id: String) -> int:
	var n := 0
	for c: Cable in Cable.all.duplicate():
		if String(c.get_meta("nb_kabel_id", "")).begins_with(id) and c.pts.size() > 4:
			c.cut(c.pts.size() / 2, c.global_transform * c.pts[c.pts.size() / 2])
			n += 1
			break
	return n


func tot(netz: Netz) -> Array:
	var a := []
	for g: Netz.Geraet in netz.geraete.values():
		if not g.laeuft:
			a.push_back(g.name)
	return a


func _initialize() -> void:
	Main.ort = "neu_sonnenuhr"
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(60)
	var w: Node = m.level
	var netz: Netz = w.netz
	say(tot(netz).is_empty(), "alle %d Geraete laufen, tot: %s" % [netz.geraete.size(), tot(netz)])
	var koerbe := []
	for s: Cutter.Solid in w.cutter.fixed:
		if String(s.node.get_meta("was", "")).begins_with("su_korb_"):
			koerbe.push_back(s.node)
	say(koerbe.size() == 2, "%d Koerbe" % koerbe.size())
	var p0: Array = koerbe.map(func(n: Node3D) -> Vector3: return n.global_position)
	await warte(900)
	for k in koerbe.size():
		say(koerbe[k].global_position.distance_to(p0[k]) > 0.3, "Korb %d ist %.2f m gefahren" % [k, koerbe[k].global_position.distance_to(p0[k])])
	var pult := netz.geraete.p_koerbe as Netz.Geraet
	print("       Pult: ", netz.bedienen(pult))
	await warte(60)
	p0 = koerbe.map(func(n: Node3D) -> Vector3: return n.global_position)
	await warte(600)
	say(koerbe[0].global_position.distance_to(p0[0]) < 0.02 and koerbe[1].global_position.distance_to(p0[1]) < 0.02, "am Pult abgeschaltet stehen beide")
	print("       Pult: ", netz.bedienen(pult))
	await warte(600)
	say(koerbe[0].global_position.distance_to(p0[0]) > 0.2, "wieder eingeschaltet faehrt er weiter")
	var ids := {}
	for c: Cable in Cable.all:
		if String(c.get_meta("nb_kabel_id", "")).begins_with("su_ringkabel"):
			ids[c.get_meta("nb_kabel_id")] = true
	print("       Ringkabel: ", ids.keys())
	say(kappen("su_ringkabel_04_08") == 1, "erstes Ringkabel gekappt")
	await warte(30)
	say(tot(netz).is_empty(), "Strom kommt von der anderen Seite, tot: %s" % [tot(netz)])
	say(kappen("su_ringkabel_09_12") == 1, "zweites Ringkabel gekappt")
	await warte(30)
	var t := tot(netz)
	say(not t.is_empty() and t.size() < netz.geraete.size() / 2, "nur der Abschnitt dazwischen ist tot: %s" % [t])
	print("== Ring: %d Fehler" % bad)
	quit()

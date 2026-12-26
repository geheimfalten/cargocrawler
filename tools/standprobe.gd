extends SceneTree
## Ueberleben Schnitte den Ortswechsel? godot --headless --fixed-fps 60 --path . -s tools/standprobe.gd [-- orbit]
## Wrack: Loch und Schlitz in der Wand, feste Teile zerschnitten und geloest, Kabel, Halterung, geflickte Leitung. Dann zweimal weg und zurueck.
const Main := preload("res://main.gd")
var fehler := 0
var m: Node


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func auf(ort: String) -> void:
	Main.ort = ort
	m = load("res://orbit/orbit.tscn" if ort == "orbit" else "res://main.tscn").instantiate()
	m.bot = true
	var t0 := Time.get_ticks_msec()
	root.add_child(m)
	print("%s aufgebaut in %d ms" % [ort, Time.get_ticks_msec() - t0])
	await warte(40)


func zu() -> void:
	var t0 := Time.get_ticks_usec()
	m._beute_merken()
	print("gemerkt in %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	Main._stand.geld = m.hud.credits
	m.queue_free()
	await process_frame
	await process_frame


## Strahl von a nach b, quer verschoben entlang des Wegs.
func zug(weg: PackedVector3Array, d: Vector3) -> void:
	var war := false
	for i in weg.size() - 1:
		var n := maxi(2, ceili(weg[i].distance_to(weg[i + 1]) / 0.03))
		for k in n:
			var p := weg[i].lerp(weg[i + 1], float(k) / (n - 1))
			m.level.cutter.beam(p, p + d, war, null, 1.0 / 60.0)
			war = true
			await physics_frame
	await warte(5)
	for f in 1500:
		if not m.level.cutter.busy():
			break
		await physics_frame
	await warte(10)


func bild() -> Dictionary:
	var c: Cutter = m.level.cutter
	var q := {"loecher": 0, "schlitze": 0, "dreiecke": 0, "fest": 0, "festnetz": 0, "kabel": Cable.all.size(), "punkte": 0, "halter": 0, "bruch": 0, "lose": 0, "stuecke": 0, "wert": 0, "laeuft": ""}
	for w: Wall in m.level.walls:
		if w.ship == null:
			q.loecher += w.holes.size()
			q.schlitze += w.blobs.size()
			q.dreiecke += w.mi.mesh.get_faces().size() / 3
	for s in c.fixed:
		if s.ship == null and is_instance_valid(s.node) and not s.node.is_queued_for_deletion():
			q.fest += 1
			q.festnetz += s.mi.mesh.get_faces().size() / 3
	for k in Cable.all:
		q.punkte += k.pinned.count(1)
	for b: Dictionary in m.level.brackets:
		q.halter += int(is_instance_valid(b.node) and not b.node.is_queued_for_deletion())
	for s: Netz.Strang in m.level.netz.straenge:
		q.bruch += s.bruch.size()
	for g: Netz.Geraet in m.level.netz.geraete.values():
		q.laeuft += "1" if g.laeuft else "0"
	for l in Loot.all:
		if not l.is_queued_for_deletion():
			q.lose += 1
			q.stuecke += int(l.piece)
			q.wert += l.value
	return q


func gleich(was: String, a: Dictionary, b: Dictionary) -> void:
	for k: String in a:
		ok("%s: %s %s, vorher %s" % [was, k, b[k], a[k]], a[k] == b[k])


func _los() -> void:
	var ort := "orbit" if "orbit" in OS.get_cmdline_user_args() else "wrack"
	if ort == "orbit":
		Main._davor = "wrack"
	await auf(ort)
	var ab_werk := bild()
	await zu()
	await auf(ort)
	gleich("unberührt", ab_werk, bild())
	var lv: Level = m.level
	# Loch und Schlitz in Hangarwaenden
	var n := 0
	for w: Wall in lv.walls:
		if w.cell != "hangar" or w.ship or w.rects.is_empty() or n >= 2:
			continue
		var r: Rect2 = w.rects[0]
		for x in w.rects:
			if x.get_area() > r.get_area():
				r = x
		if r.size.x < 1.6 or r.size.y < 1.6:
			continue
		var o := r.get_center()
		var p := PackedVector3Array()
		for e: Vector2 in ([Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(0.4, 0.4), Vector2(-0.4, 0.4), Vector2(-0.4, -0.4)] if n == 0 else [Vector2(-0.4, 0), Vector2(0.4, 0)]):
			p.push_back(w.xf * Vector3(o.x + e.x, o.y + e.y, 0.35))
		await zug(p, w.xf.basis.z * -0.7)
		n += 1
	# feste Teile: eins geloest, eins quer durch, dazu eine Leitung
	var c := lv.cutter
	var frei: Array = c.fixed.filter(func(s: Cutter.Solid) -> bool: return s.ship == null and s.node.get_meta("was", "") in ["regal", "werkbank", "spind", "tisch", "wr_schaltschrank"])
	print("feste Ziele: %d" % frei.size())
	if frei.size():
		await c.loosen(frei[0], Vector3.ZERO)
	for s: Cutter.Solid in frei.slice(1, 3):
		var b := s.box
		await zug(PackedVector3Array([Vector3(b.position.x - 0.1, b.end.y + 0.2, b.get_center().z), Vector3(b.end.x + 0.1, b.end.y + 0.2, b.get_center().z)]), Vector3.DOWN * (b.size.y + 0.5))
	var rohr: Array = lv.netz.straenge.filter(func(s: Netz.Strang) -> bool: return s.teile.size() > 2 and s.medium == "strom")
	if rohr.size() > 1:
		for k in 2:
			for s in c.fixed.duplicate():
				if s.node == rohr[k].teile[1]:
					await c.loosen(s, Vector3.ZERO)
		await warte(12)
		lv.netz.flicken([rohr[0], 1])
	# Kabel, Halterung, angeschnittenes Modul
	Cable.all[0].cut(Cable.all[0].pts.size() / 2, Cable.all[0].pts[Cable.all[0].pts.size() / 2])
	var h: Dictionary = lv.brackets[0]
	lv.brackets.erase(h)
	h.loot.unmount(h.node)
	for l: Loot in Loot.all.duplicate():
		if l.freeze and l.mounts.size() > 1 and l != h.loot:
			var b := l.global_transform * l.mesh_i.mesh.get_aabb()
			print("Modul %s" % l.title)
			await zug(PackedVector3Array([Vector3(b.position.x - 0.1, b.end.y + 0.1, b.get_center().z), Vector3(b.end.x + 0.1, b.end.y + 0.1, b.get_center().z)]), Vector3.DOWN * (b.size.y + 0.2))
			break
	await warte(30)
	var vor := bild()
	print("geschnitten: ", vor, " ", c.stats)
	ok("es gab etwas zu merken", vor.loecher > ab_werk.loecher and vor.schlitze > ab_werk.schlitze and vor.stuecke > 0 and vor.kabel > ab_werk.kabel and vor.bruch > 0)
	for mal in 2:
		await zu()
		await auf(ort)
		gleich("Besuch %d" % (mal + 2), vor, bild())
	# weiter schneiden geht: das Loch im Hangar bekommt ein zweites daneben, ein geladenes Stueck wird geteilt
	var st: Array = Loot.all.filter(func(l: Loot) -> bool: return l.piece and not l.freeze and l.size > 0.4)
	if st.size():
		var b: AABB = st[0].global_transform * st[0].mesh_i.mesh.get_aabb()
		var davor: int = m.level.cutter.stats.pieces
		await zug(PackedVector3Array([Vector3(b.position.x - 0.1, b.end.y + 0.2, b.get_center().z), Vector3(b.end.x + 0.1, b.end.y + 0.2, b.get_center().z)]), Vector3.DOWN * (b.size.y + 0.5))
		ok("geladenes Stück lässt sich weiter schneiden", m.level.cutter.stats.pieces > davor)
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))

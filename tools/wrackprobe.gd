extends SceneTree
## Prueft das Wrack der Anselm Frey: Strom, Wasser, Treibstoff, Halt und Zwischenraeume.
##   godot --headless --fixed-fps 60 --path . -s tools/wrackprobe.gd -- strom|wasser|sprit|probeschnitt|halt|gang
var m
var w: Level
var n: Netz
var bad := 0
var art := ""

func say(ok: bool, text: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", text])

func warten(s: float) -> void:
	for k in int(s * 60.0): await physics_frame

func ruhe() -> void:
	var t := Time.get_ticks_msec()
	for k in 6: await physics_frame
	while w.cutter.busy() and Time.get_ticks_msec() - t < 20000: await physics_frame
	for k in 20: await physics_frame

func schnitt(a: Vector3, b: Vector3, zug: Vector3, schritte := 24) -> void:
	for k in schritte + 1:
		var o := zug * (float(k) / schritte - 0.5)
		w.cutter.beam(a + o, b + o, k > 0, null, 1 / 60.0)
		await physics_frame
	await ruhe()

func kreis(at: Vector3, quer: Vector3, hoch: Vector3, tief: Vector3, r: float) -> void:
	for k in 52:
		var a := TAU * k / 48.0
		var q := at + (quer * cos(a) + hoch * sin(a)) * r
		w.cutter.beam(q - tief, q + tief, k > 0, null, 1 / 60.0)
		await physics_frame
	await ruhe()

func strang(b: String) -> Netz.Strang:
	for s in n.straenge:
		if s.b == b: return s
	return null

func kappen(s: Netz.Strang, k := 0) -> void:
	var a: Vector3 = s.wege[k][0]
	var b: Vector3 = s.wege[k][1]
	var z := (b - a).normalized()
	var x := z.cross(Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := z.cross(x)
	var c := a.lerp(b, 0.5)
	await schnitt(c - y * (s.r + 0.12), c + y * (s.r + 0.12), x * (s.r * 2.0 + 0.24), 16)

func an(q: String) -> bool:
	return (n.geraete[q] as Netz.Geraet).laeuft

func hell(r: String) -> int:
	var k := 0
	for q in w._lampen.get(r, []):
		if (q[0] as OmniLight3D).light_energy > 0.05: k += 1
	return k

func _initialize() -> void:
	art = OS.get_cmdline_user_args()[0]
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	w = m.level
	n = w.netz
	await call(art)
	print("== %s: %d Fehler, laengste Rechnung %d ms" % [art, bad, w.cutter.stats.slowest])
	quit()

func strom() -> void:
	var tot := []
	for g: Netz.Geraet in n.geraete.values():
		if not g.laeuft: tot.push_back("%s (%s)" % [g.name, g.grund])
	say(tot.is_empty(), "am Anfang laeuft alles: %d Geraete%s" % [n.geraete.size(), "" if tot.is_empty() else ", tot: " + ", ".join(tot)])
	var dunkel := w._lampen.keys().filter(func(r: String) -> bool: return hell(r) == 0)
	say(dunkel.is_empty() and w._lampen.size() > 12, "%d Raeume mit Licht%s" % [w._lampen.size(), "" if dunkel.is_empty() else ", dunkel: " + str(dunkel)])
	# Reaktor am Pult abschalten: der Sog hoert auf, das Licht kommt aus den Akkus
	print("  ", n.bedienen(n.geraete.p_reaktor))
	await warten(0.3)
	say(not an("reaktor") and w.reactor_field.strength == 0.0, "Reaktor aus, der Sog hoert auf")
	say(hell("hangar") > 0 and hell("crew") > 0 and an("akku"), "Licht kommt aus der Akkubank")
	# Kern aus der Akkubank: alles dunkel, auch die Schwerkraftplatten geben auf
	var f: Steckfach = n.geraete.akku.faecher[0]
	var kern := f.drin
	for x in kern.mounts.duplicate(): kern.unmount(x)
	kern.global_position += Vector3(1.2, 0, -0.9)
	await warten(0.6)
	say(hell("hangar") == 0 and hell("crew") == 0 and hell("reaktor") == 0, "ohne Kern ist das ganze Wrack dunkel")
	say((n.geraete.schwere_1.node as Loot).field.strength == 0.0, "Schwerkraftplatten sind aus")
	await warten(3.0)
	kern.global_position = f.global_position + Vector3(0, 0, -0.25)
	kern.linear_velocity = Vector3.ZERO
	await warten(0.8)
	say(f.drin == kern and hell("hangar") > 0, "Kern wieder eingesteckt, Licht an")
	n.bedienen(n.geraete.p_reaktor)
	await warten(0.3)
	say(an("reaktor") and w.reactor_field.strength > 1.0, "Reaktor laeuft wieder: %s" % n.geraete.reaktor.grund)
	# Hauptstrang zwischen Knoten und Technik kappen: hinten Akku, vorn Reaktor
	await kappen(strang("s_mitte"))
	say(hell("crew") > 0 and hell("hangar") > 0, "Hauptstrang durch: vorn Reaktor, hinten Akkus")
	# Abzweig zum Gang B
	await kappen(strang("s_v_gang_b"), 1)
	say(hell("gang_b") == 0 and hell("crew") > 0, "Abzweig zum Gang B durch: nur dort dunkel")
	await kappen(strang("s_schwere_1"), 1)
	say((n.geraete.schwere_1.node as Loot).field.strength == 0.0 and (n.geraete.schwere_2.node as Loot).field.strength > 0.0, "Abzweig zur ersten Schwerkraftplatte durch: nur sie ist aus")
	# Lampenkabel im Hangar
	var vor := hell("hangar")
	var c: Cable = null
	for x: Cable in Cable.all:
		if x.pts.size() > 5 and absf(x.pts[x.pts.size() - 1].x - 1.6) < 0.2 and x.pts[x.pts.size() - 1].z > 6.0: c = x
	c.cut(20, c.pts[20])
	await warten(0.3)
	say(hell("hangar") < vor and hell("hangar") > 0, "Lampenkabel im Hangar durch: %d von %d Lampen brennen" % [hell("hangar"), vor])
	# Reaktor aus der Verankerung: der Strom vorn ist weg
	var r: Loot = n.geraete.reaktor.node
	for x in r.mounts.duplicate(): r.unmount(x)
	await warten(0.4)
	say(not an("reaktor") and hell("crew") == 0 and hell("hangar") > 0, "Reaktor ausgebaut: vorn dunkel, hinten halten die Akkus")

func wasser() -> void:
	await kappen(strang("w_reaktor"), 2)
	await warten(0.3)
	say(n.lecks.size() == 1 and n.geraete.reaktor.frist > 30.0, "Kuehlwasser durch: %d Leck, Reaktor schaltet in %.0f s ab" % [n.lecks.size(), n.geraete.reaktor.frist])
	var s := strang("w_reaktor")
	var k: int = s.bruch[0]
	var ort: Vector3 = (s.wege[k][0] + s.wege[k][1]) * 0.5
	var l: Loot = null
	for x in Loot.all:
		if x.id == "schlauchkupplung" and l == null: l = x
	say(l != null and w.sight.room_at(l.global_position) == "lager", "Schlauchkupplung liegt im Lager")
	m.p.teleport(ort + Vector3(-1.3, -0.5, 0.3), Basis.looking_at(Vector3.RIGHT, Vector3.UP))
	l.global_position = ort + Vector3(-0.7, -0.3, 0)
	m.p.grab(l, l.size)
	await warten(0.5)
	m.operate()
	await warten(0.6)
	say(s.bruch.is_empty() and n.lecks.is_empty() and n.geraete.reaktor.frist == 0.0, "geflickt, Reaktor sicher")
	print("  ", n.bedienen(n.geraete.p_luft))
	await warten(41.0)
	say(not an("reaktor") and an("akku"), "Luftpult schaltet das Wasser ab, der Reaktor folgt nach 40 s: %s" % n.geraete.reaktor.grund)

func sprit() -> void:
	await kappen(strang("kugel"), 0) # erster Strang zum Kugeltank: ein Seitentank
	await warten(0.3)
	say(n.lecks.size() == 1, "Tankleitung durch: %d Leck" % n.lecks.size())
	var b: Netz.Strang = null
	for s in n.straenge:
		if s.a == "bunker": b = s
	var mitte := -1
	for k in b.wege.size(): # unter dem Hangarboden
		if absf(b.wege[k][0].y + 4.2) < 0.01 and absf(b.wege[k][1].y + 4.2) < 0.01 and b.wege[k][0].z > -6.0 and mitte < 0: mitte = k
	var at: Vector3 = (b.wege[mitte][0] + b.wege[mitte][1]) * 0.5
	await schnitt(Vector3(at.x, -3.2, at.z), Vector3(at.x, -4.5, at.z), Vector3(0.9, 0, 0), 24)
	await warten(0.3)
	say(b.bruch.size() == 1 and n.lecks.size() == 2, "Schnitt durch den Hangarboden trifft die Bunkerleitung")
	var leck: Leck = n.lecks[b]
	m.flare(Vector3.UP)
	Flare.all[0].body.global_position = leck.global_position + Vector3(0.2, 0.3, 0)
	await warten(0.3)
	say(leck.brennt, "der Treibstoff brennt an der Fackel")

## Regel: Jede Leitung hat einen Zweck. Nimm sie einzeln heraus und sieh nach, was ausfaellt.
func probeschnitt() -> void:
	if n is Stellwerk: n.zeit = false # sonst wird der Reaktor waehrenddessen heiss
	for g in ["reaktor"]: n.geraete[g].geduld = 0.0
	n.geraete.akku.an = false # sonst faengt die Ersatzquelle vieles auf
	n.rechnen()
	var ohne := 0
	for s in n.straenge:
		if s.medium == "sprit": continue # die Triebwerke des Wracks laufen nicht mehr
		var vor := {}
		for g: Netz.Geraet in n.geraete.values(): vor[g.name] = g.laeuft
		s.bruch.push_back(0)
		n.rechnen()
		var aus := []
		for g: Netz.Geraet in n.geraete.values():
			if vor[g.name] and not g.laeuft: aus.push_back(g.name)
		s.bruch.clear()
		n.geraete.akku.an = true
		n.rechnen()
		n.geraete.akku.an = false
		n.rechnen()
		if aus.is_empty():
			ohne += 1
			print("    %s %s-%s: nichts faellt aus" % [s.medium, s.a, s.b])
		else:
			print("    %s %s-%s: %s" % [s.medium, s.a, s.b, ", ".join(aus)])
	say(ohne <= 2, "%d Leitungen ohne Wirkung (zwei Wassertanks ersetzen einander)" % ohne)

func halt() -> void:
	var b0: int = w.trag.bande.size()
	w.trag._loesen()
	await ruhe()
	say(w.trag.bande.size() == b0, "%d Teile, alle haben Halt (%d ohne)" % [b0, b0 - w.trag.bande.size()])
	for r in w.rumpfe:
		var haengt := 0
		for f in r.felder:
			if w.trag.kennt(f): haengt += 1
		say(haengt == r.felder.size(), "%s: %d von %d Feldern haengen" % [r.name, haengt, r.felder.size()])
	# Huellenfeld der schraeg stehenden Sektionen anschneiden: der Rest haengt weiter
	for q: Array in [["crew", Vector3(24.6, 0, -19), Vector3.BACK, Vector3.RIGHT], ["turm", Vector3(-8, 9.0, -30.5), Vector3.LEFT, Vector3.UP], ["hangar", Vector3(6.5, 5.4, 3.6), Vector3.UP, Vector3.BACK]]:
		var n0: int = w.cutter.stats.pieces
		var t0: int = w.trag.bande.size()
		await kreis(q[1], q[3], (q[2] as Vector3).cross(q[3]), -(q[2] as Vector3) * 0.4, 0.55)
		say(w.cutter.stats.pieces > n0 and w.trag.bande.size() >= t0 - 1, "%s: Kreis in der Huelle loest %d Stueck, %d Teile haengen" % [q[0], w.cutter.stats.pieces - n0, w.trag.bande.size()])
		w.sight.update((q[1] as Vector3) + (q[2] as Vector3) * 2.0)
		say(w.sight.room_seen("zw_" + String(q[0]), w.sight.where), "man sieht hinein, Raum '%s'" % w.sight.where)
	# Durch Boden und Halterung: Wandstueck nimmt die Halterung mit
	var bug := w._sektion("bug")
	var weg := 0
	for v: Node3D in bug.spanten[bug.plan.spanten[3]]:
		if v == null: continue
		for s in w.cutter.fixed.duplicate():
			if s.node == v:
				await w.cutter.loosen(s, Vector3.ZERO)
				weg += 1
	await ruhe()
	say(weg > 0, "Spant am Bug geloest, %d Teile haengen noch" % w.trag.bande.size())

## Mit einer Kugel in Marderbreite alle Zwischenraeume abgehen
func gang() -> void:
	for k in w._deckel: # Deckel abnehmen
		for s in w.cutter.fixed.duplicate():
			if s.node == w._deckel[k]: (await w.cutter.loosen(s, Vector3.ZERO)).queue_free()
	await ruhe()
	var form := SphereShape3D.new()
	form.radius = 0.27
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = form
	q.collision_mask = Player.LAYER_WORLD
	var space := w.get_world_3d().direct_space_state
	for l in w.luken_orte():
		var da := {}
		var orte := {}
		var todo: Array[Vector3i] = [Vector3i(((l[1] as Vector3) / 0.2).round())]
		while todo.size() and da.size() < 60000:
			var c: Vector3i = todo.pop_back()
			if da.has(c): continue
			da[c] = true
			var at := Vector3(c) * 0.2
			var r := w.sight.room_at(at)
			if r == "" or w.rooms.has(r) and not r.begins_with("zw") and not r.begins_with("wl"):
				if r != "": orte[r] = 1
				else: orte["draussen"] = 1
				continue
			q.transform = Transform3D(Basis.IDENTITY, at)
			if space.intersect_shape(q, 1).size(): continue
			orte[r] = orte.get(r, 0) + 1
			for d: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]: todo.push_back(c + d)
		var zw := ""
		var raum := 0
		for o: String in orte:
			if o.begins_with("zw"):
				zw += "%s %.0f m3 " % [o, orte[o] * 0.008]
				raum += orte[o]
		var drin: Array = orte.keys().filter(func(o: String) -> bool: return not o.begins_with("zw") and not o.begins_with("wl"))
		say(raum > 200 and drin.size() > 0, "%s: %s, Anschluss an %s" % [l[0], zw, ", ".join(drin)])

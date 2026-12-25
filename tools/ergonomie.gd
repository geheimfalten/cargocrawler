extends SceneTree
## Misst die Bedienung des Schneiders mit dem echten Marder, ohne Fenster:
##   godot --headless --fixed-fps 60 --path . -s tools/ergonomie.gd -- [anlauf ansetzen rasten unterwegs abbruch anzeige takt]
## anlauf: zielen, Maus stillhalten, rechte Taste druecken. Wie weit liegt der Schnitt neben dem Fadenkreuz von vorher?
## ansetzen: Maus ruht 10 cm neben einer Halterung. Rastet der Strahl ein und trennt sie?
## rasten: freier Zug quer an einer Halterung vorbei, verschieden schnell. Folgt der Strahl der Maus?
## unterwegs: Mausrad waehrend einer laufenden Form. Bleibt die Schnitttiefe?
## abbruch: linke Taste mitten in einer Form. Bleibt der Arm stehen, und geht danach die naechste Form?
## anzeige: stimmt "geht durch" beim freien Schneiden (Dicke am Blickstrahl) mit dem Weg des echten Strahls (ab Pfote) ueberein?
## takt: wie lange dauern die Formen?
var m
var w: Level

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)
	for k in 30: await physics_frame
	w = m.level
	var a := Array(OS.get_cmdline_user_args()).filter(func(x: String) -> bool: return not x.contains("="))
	if a.is_empty(): a = ["anlauf", "ansetzen", "rasten", "unterwegs", "abbruch", "anzeige", "takt"]
	for x: String in a:
		print("== ", x)
		await call(x)
	quit()

func stellen(at: Vector3, blick: Vector3) -> void:
	m.tool.cancel()
	m.cut_down = false
	m.p.cutting = false
	m.p.brake = true
	var b := Basis.looking_at(blick, Vector3.UP if absf(blick.y) < 0.9 else Vector3.RIGHT)
	m.p.teleport(at, b)
	m.cam.rot = b
	for k in 50: await physics_frame

func zielen(at: Vector3) -> void:
	var d: Vector3 = (at - m.cam.global_position).normalized()
	m.cam.rot = Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT)

func rasten() -> void:
	var t: Loot = null
	for l: Loot in Loot.all: if l.id == "rosttuer" and l.mounts.size(): t = l
	var halter: Array = t.mounts.map(func(x: Node3D) -> Vector3: return x.global_position) # jede wird dabei durchtrennt
	var n := Vector3.BACK
	for i in halter.size(): # Grad je Sekunde
		var grad: float = [10.0, 30.0, 45.0][i % 3]
		var h: Vector3 = halter[i]
		var vor := h + n * 1.5
		await stellen(vor, -n)
		var von := h + Vector3(0.35, 0.1, 0)
		var bis := h + Vector3(-0.35, 0.1, 0) # 10 cm daneben vorbei
		var schritt := deg_to_rad(grad) / 60.0 * 1.6 # m je Tick auf der Wand
		var schritte := int(von.distance_to(bis) / schritt)
		var gerastet := 0
		var weg := 0.0
		w.cutter.set_physics_process(false) # nur messen, nichts abtrennen
		var klammern: Array = w.brackets.duplicate()
		m.tool.pick(CutTool.FREE)
		for k in schritte + 1:
			zielen(von.lerp(bis, float(k) / schritte))
			m.p.cutting = true
			await physics_frame
			if m._snapped:
				gerastet += 1
				weg = maxf(weg, m.p.aim_point.distance_to(von.lerp(bis, float(k) / schritte)))
		m.p.cutting = false
		w.cutter.set_physics_process(true)
		print("   %2.0f Grad/s: %d von %d Ticks auf die Halterung gezogen, bis %.0f cm neben der Maus, Halterungen getrennt: %d" % [grad, gerastet, schritte + 1, weg * 100.0, klammern.size() - w.brackets.size()])

func unterwegs() -> void:
	await stellen(Vector3(1.6, 0.2, -6.3), Vector3.FORWARD)
	m.tool.pick(CutTool.RECT)
	m.p.beam_depth = 0.5
	zielen(Vector3(1.5, 0.4, -8.0))
	for k in 20: await physics_frame
	m.cut_down = true
	for k in 20:
		zielen(Vector3(1.5, 0.4, -8.0).lerp(Vector3(2.1, -0.1, -8.0), k / 19.0))
		await physics_frame
	m.cut_down = false
	for k in 3: await physics_frame
	print("   laeuft: %s, noetig %.2f, note '%s'" % [m.tool.running, m.tool.need, m.tool.note])
	var tiefen := {}
	var k := 0
	while m.tool.running and k < 900:
		k += 1
		if k == 40: m.p.beam_depth = 0.1 # Mausrad mitten im Schnitt
		await physics_frame
		if m.tool._k > 0 and m.tool._k < m.tool._ende.size():
			tiefen[snappedf(absf((m.tool._base() * m.tool._f).basis.z.dot(w.cutter.last_b - m.tool._ebene[m.tool._k - 1])), 0.01)] = true
	print("   Tiefen waehrend derselben Form: %s" % str(tiefen.keys()))
	m.p.beam_depth = 0.5

func anzeige() -> void:
	# Blickstrahl und Pfotenstrahl an vielen Orten: Unterschied in Dicke und erstem Treffer
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var falsch_ja := 0
	var falsch_nein := 0
	var anderes := 0
	var n := 0
	for ort: Vector3 in [Vector3(0, 0, -6.5), Vector3(0, 0, -3), Vector3(-9, 0, 2), Vector3(9, 0, 0), Vector3(0, 5, -27), Vector3(0, 11.5, -25), Vector3(0, 0, -16)]:
		for r in 7:
			var b := Vector3(rng.randfn(), rng.randfn() * 0.5, rng.randfn()).normalized()
			await stellen(ort, b)
			if m.p.com.distance_to(ort) > 1.5: continue
			var o: Vector3 = m.cam.global_position
			var d: Vector3 = -m.cam.global_basis.z
			var h: Dictionary = m.tool._ray(o + d * 0.4, d, 6.0)
			if h.is_empty(): continue
			var s: Vector3 = m.p.limbs[1].shoulder()
			if s.distance_to(h.position) > 2.9: continue
			var e: Vector3 = (h.position - s).normalized()
			var a: Vector3 = s + e * m.p.reach_to(s, e)
			var g: Dictionary = m.tool._ray(a, e, 2.4)
			if g.is_empty(): continue
			n += 1
			if g.collider != h.collider or (g.position as Vector3).distance_to(h.position) > 0.1:
				anderes += 1
				continue
			var t1: float = m.tool.thick(h, d)
			var t2: float = m.tool.thick(g, e)
			if t1 <= 0.5 and t2 > 0.5: falsch_ja += 1
			if t1 > 0.5 and t2 <= 0.5: falsch_nein += 1
	print("   %d Blicke in Reichweite: %d-mal trifft die Pfote zuerst etwas anderes als das Fadenkreuz, Tiefe 0,5 m: %d-mal faelschlich 'geht durch', %d-mal faelschlich 'reicht nicht'" % [n, anderes, falsch_ja, falsch_nein])

func takt() -> void:
	for q: Array in [["Rechteck 0,6 x 0,5 m", CutTool.RECT, Vector2(0.6, -0.5)], ["Rechteck 1,1 x 1,1 m", CutTool.RECT, Vector2(1.1, -1.1)], ["Kreis r 0,5 m", CutTool.CIRCLE, Vector2(0.5, 0)], ["Schwert 1,2 m", CutTool.SWORD, Vector2(1.2, 0)]]:
		var t: CutTool = m.tool
		t.mode = q[1]
		t._a = Vector2.ZERO
		t._b = q[2]
		t._angle = 0.0
		var p := CutTool._dense(t.outline(), CutTool.SLASH if q[1] == CutTool.SWORD else CutTool.STEP)
		print("   %s: %.1f s Fahrt" % [q[0], (p.size() + 14) / 60.0])

func anlauf() -> void:
	m.tool.pick(CutTool.FREE)
	w.cutter.set_physics_process(false)
	for weit: float in [1.2, 1.6, 2.0]:
		await stellen(Vector3(1.6, 0.0, -8.0 + weit), Vector3.FORWARD)
		var vorher: Vector3 = m.p.aim_point
		var kam: Vector3 = m.cam.global_position
		var erster := Vector3.INF
		for k in 60:
			m.p.cutting = true
			await physics_frame
			if m.p.beam_on and m.p.beam_hit and erster == Vector3.INF:
				erster = m.p.beam_to - (m.p.beam_to - m.p.beam_from).normalized() * m.p.beam_depth
		var jetzt: Vector3 = m.p.beam_to - (m.p.beam_to - m.p.beam_from).normalized() * m.p.beam_depth
		m.p.cutting = false
		print("   %.1f m vor der Wand: erster Schnittpunkt %.0f cm neben dem Fadenkreuz von vorher, nach einer Sekunde %.0f cm, Kamera %.0f cm gewandert, Marder %.0f cm" % [weit, vorher.distance_to(erster) * 100, vorher.distance_to(jetzt) * 100, kam.distance_to(m.cam.global_position) * 100, m.p.com.distance_to(Vector3(1.6, 0.0, -8.0 + weit)) * 100])
	w.cutter.set_physics_process(true)

func ansetzen() -> void:
	var t: Loot = null
	for l: Loot in Loot.all: if l.id == "rosttuer" and l.mounts.size(): t = l
	var halter: Node3D = t.mounts[0]
	var h := halter.global_position
	await stellen(h + Vector3.BACK * 1.5, Vector3.FORWARD)
	m.tool.pick(CutTool.FREE)
	for k in 20:
		zielen(h + Vector3(0.1, 0, 0))
		await physics_frame
	var gerastet := 0
	for k in 90:
		m.p.cutting = true
		await physics_frame
		if m._snapped: gerastet += 1
	m.p.cutting = false
	print("   %d von 90 Ticks eingerastet, Halterung getrennt: %s" % [gerastet, not is_instance_valid(halter) or not t.mounts.has(halter)])

func abbruch() -> void:
	await stellen(Vector3(1.6, 0.2, -6.3), Vector3.FORWARD)
	m.tool.pick(CutTool.RECT)
	for runde in 2:
		zielen(Vector3(1.5, 0.4, -8.0))
		for k in 20: await physics_frame
		m.cut_down = true
		for k in 20:
			zielen(Vector3(1.5, 0.4, -8.0).lerp(Vector3(2.1, -0.1, -8.0), k / 19.0))
			await physics_frame
		m.cut_down = false
		for k in 40: await physics_frame
		var lief: bool = m.tool.running
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		if runde == 0:
			m.bot = false # sonst nimmt das Spiel keine Maustaste an
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			m._unhandled_input(e)
			if m.tool.running and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: # ohne Fenster gibt es keine gefangene Maus
				m.tool.cancel()
				print("   (ohne Fenster: Abbruch direkt am Werkzeug)")
			m.bot = true
		print("   Form %d: lief %s, danach %s, Marder greift: %s" % [runde + 1, lief, m.tool.running, m.p.held != null])

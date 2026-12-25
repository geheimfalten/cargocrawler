extends SceneTree
## Vorgezeichnete Formen quer ueber mehrere Teile: laeuft die Form bis zum Ende, und ist ueberall geschnitten, wo sie lag?
##   godot --headless --fixed-fps 60 --path . -s tools/formschnitt.gd -- [fall]
## Bedient wird das echte Werkzeug: druecken, Blick ziehen, drehen, loslassen. Jeder Fall beginnt in einer frischen Welt.
const R := CutTool.RECT
const K := CutTool.CIRCLE
const S := CutTool.SWORD
## Name, Form, Standort, von, bis, gedreht (Sekunden Q), Tiefe
const FAELLE := [
	["Tuer schraeg links ueber Wand", R, Vector3(-0.3, 0, -6.2), Vector3(-1.15, 0.55, -8), Vector3(0.3, -0.35, -8), 0.35, 0.6],
	["Tuer schraeg rechts ueber Wand", R, Vector3(0.3, 0, -6.2), Vector3(-0.3, 0.35, -8), Vector3(1.15, -0.55, -8), 0.35, 0.6],
	["Tuer schraeg andersherum", R, Vector3(0.2, 0, -6.2), Vector3(1.1, 0.5, -8), Vector3(-0.35, -0.4, -8), -0.35, 0.6],
	["Tuer gerade ueber rechte Wand", R, Vector3(0.3, 0, -6.2), Vector3(0.2, 0.4, -8), Vector3(1.2, -0.4, -8), 0.0, 0.6],
	["Tuer ueber obere Ecke", R, Vector3(0.3, 0.4, -6.2), Vector3(0.1, 1.3, -8), Vector3(1.1, 0.4, -8), 0.2, 0.6],
	["Tuer ganz, beide Waende", R, Vector3(0, 0, -6.4), Vector3(-0.95, 0.4, -8), Vector3(0.6, -0.1, -8), 0.2, 0.6],
	["Tuer Kreis ueber Wand", K, Vector3(0.3, 0, -6.2), Vector3(0.7, 0, -8), Vector3(1.2, 0.1, -8), 0.0, 0.6],
	["Tuer Kreis auf Scharnier", K, Vector3(0, 0.3, -6.2), Vector3(-0.72, 0.6, -8), Vector3(-0.4, 0.8, -8), 0.0, 0.6],
	["Tuer Schwert quer", S, Vector3(0, 0, -6.2), Vector3(-1.1, 0.4, -8), Vector3(0.45, -0.1, -8), 0.0, 0.6],
	["Tuer nur Mitte", R, Vector3(0, 0, -6.2), Vector3(-0.4, 0.4, -8.1), Vector3(0.4, -0.4, -8.1), 0.2, 0.6],
	["Rand Tuer nach rechts auf die Wand", R, Vector3(0.5, 0, -6.2), Vector3(0.55, 0.35, -8), Vector3(1.5, -0.45, -8), 0.3, 0.6],
	["Rand Tuer nach rechts andersherum", R, Vector3(0.5, 0, -6.2), Vector3(0.5, 0.35, -8), Vector3(1.5, -0.3, -8), -0.3, 0.6],
	["Rand Tuer nach links auf die Wand", R, Vector3(-0.5, 0, -6.2), Vector3(-0.55, 0.3, -8), Vector3(-1.5, -0.4, -8), 0.3, 0.6],
	["Rand Tuer nach oben auf die Wand", R, Vector3(0, 0.5, -6.2), Vector3(-0.35, 0.75, -8), Vector3(0.45, 1.5, -8), 0.3, 0.6],
	["Rand Tuer, kleiner Rest", R, Vector3(0.5, 0, -6.2), Vector3(0.7, 0.3, -8), Vector3(1.6, -0.5, -8), 0.1, 0.6],
	["Rand Kreis von der Tuer auf die Wand", K, Vector3(0.5, 0, -6.2), Vector3(0.75, -0.35, -8), Vector3(1.15, -0.35, -8), 0.0, 0.6],
	["Scharniere alle drei", R, Vector3(-0.3, 0, -6.2), Vector3(-0.5, 0.8, -8), Vector3(-1.0, -0.75, -8), 0.0, 0.6],
	["Scharniere schraeg", R, Vector3(-0.3, 0, -6.2), Vector3(-0.35, 0.75, -8), Vector3(-1.15, -0.6, -8), 0.2, 0.6],
	["Tank ueber Wand", R, Vector3(4.3, -0.6, -1.8), Vector3(5.6, -0.2, -2.5), Vector3(5.6, -0.9, -1.8), 0.2, 2.0],
	["Tank Kreis", K, Vector3(4.2, -0.6, -1.8), Vector3(5.6, -0.6, -2.4), Vector3(5.6, -0.2, -2.0), 0.0, 2.0],
]
var bad := 0
var tief := 0.0
var genau := false              ## Zustand der Waende ausgeben und Bilder ablegen

func _initialize() -> void:
	var w := Array(OS.get_cmdline_user_args())
	for x: String in w.duplicate():
		if x.begins_with("tief="): # andere Strahltiefe
			tief = float(x.substr(5))
			w.erase(x)
		if x == "genau":
			genau = true
			w.erase(x)
	if w.size() > 2 and w[0] == "zufall": # zufall von bis: Standort, Form, Groesse und Drehung gewuerfelt, immer rund um die rostige Tuer
		for k in range(int(w[1]), int(w[2])):
			await _fall(_wurf(k))
	elif w.size() > 2 and w[0] == "raum": # irgendwo im Wrack, irgendeine Richtung
		for k in range(int(w[1]), int(w[2])):
			await _fall([k])
	else:
		var nur := " ".join(w)
		for q: Array in FAELLE:
			if nur == "" or (q[0] as String).contains(nur):
				await _fall(q.duplicate())
	print("== formschnitt: %d Fehler" % bad)
	quit()

## Breite und Hoehe gelten in der gedrehten Lage, sonst wuerfelt man vor allem schmale Streifen
func _wurf(k: int) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = 1000 + k
	var von := Vector3(r.randf_range(-1.2, 1.2), r.randf_range(-1.1, 1.1), -8.05)
	var roll := r.randf_range(-0.7, 0.7)
	var q := (Vector2(r.randf_range(0.3, 1.2), r.randf_range(0.3, 1.0)) * Vector2([-1.0, 1.0][r.randi() % 2], [-1.0, 1.0][r.randi() % 2])).limit_length(1.5).rotated(roll * 1.5)
	var bis := von + Vector3(q.x, q.y, 0)
	var mitte := (von + bis) * 0.5
	var ort := mitte + Vector3(r.randf_range(-1.6, 1.6), r.randf_range(-0.9, 0.9), r.randf_range(1.0, 1.9))
	return ["Zufall %d" % k, [R, R, R, K][r.randi() % 4], ort, von, bis, roll, 0.6]

## Strahlen durch das Innere der Form: [Richtung, Weg bis zur ersten Flaeche, Dicke, was]
func _innen(m, t: CutTool, eye: Vector3) -> Array:
	var x: Transform3D = t._base() * t._f
	var q := t.outline()
	if t.mode == R: q = PackedVector2Array([q[1], q[2], q[3], q[4]])
	var c := Vector2.ZERO
	for v in q: c += v / q.size()
	# nur was der Umriss selbst trifft, muss herausfallen. Eine Laibung ganz im Innern haengt am Gang dahinter.
	var umriss := {}
	for v in CutTool._dense(q + PackedVector2Array([q[0]]), 0.05):
		var d := (x * Vector3(v.x, v.y, 0) - eye).normalized()
		var h := t._ray(eye, d, 4.0)
		if h: umriss[_wer(m, h)] = true
	var out := []
	for s: float in [0.25, 0.45, 0.65]:
		for v in CutTool._dense(q + PackedVector2Array([q[0]]), 0.12):
			var u := c + (v - c) * s
			var d := (x * Vector3(u.x, u.y, 0) - eye).normalized()
			var h := t._ray(eye, d, 4.0)
			if h and umriss.has(_wer(m, h)): out.push_back([d, eye.distance_to(h.position), h.normal])
	return out

## Standort und Form in einem zufaelligen Raum. Leeres Feld: dort passt nichts.
func _irgendwo(m, k: int) -> Array:
	var g := RandomNumberGenerator.new()
	g.seed = 5000 + k
	var zellen: Array = m.level.cells.filter(func(c) -> bool: return not c.frei and c.style != "tuer" and not c.name.begins_with("b_") and c.box.size[c.box.size.min_axis_index()] > 1.6)
	var sp: PhysicsDirectSpaceState3D = m.get_world_3d().direct_space_state
	for versuch in 60:
		var c = zellen[g.randi() % zellen.size()]
		var b: AABB = c.box.grow(-0.6)
		var ort := b.position + b.size * Vector3(g.randf(), g.randf(), g.randf())
		var d := Vector3(g.randfn(0, 1), g.randfn(0, 1), g.randfn(0, 1)).normalized()
		var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(ort, ort + d * 4.0, 3))
		if h.is_empty() or ort.distance_to(h.position) < 0.8 or ort.distance_to(h.position) > 2.0 or (h.normal as Vector3).dot(-d) < 0.5: continue
		var kugel := SphereShape3D.new()
		kugel.radius = 0.45
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = kugel
		q.transform.origin = ort
		q.collision_mask = 3
		if sp.intersect_shape(q, 1).size(): continue
		var quer := d.cross(Vector3(g.randfn(0, 1), g.randfn(0, 1), g.randfn(0, 1))).normalized()
		return ["Raum %d in %s" % [k, c.name], [R, R, K, S][g.randi() % 4], ort, h.position, (h.position as Vector3) + quer * g.randf_range(0.4, 1.1), g.randf_range(-0.6, 0.6), 0.6]
	return []

func _wer(m, h: Dictionary) -> Variant:
	var w := CutTool._wand(h, m.level.walls)
	return w if w else h.collider

func _was(n: Object) -> String:
	if n is Wall: return "Wand %s %s bei" % [n.cell, n.xf.basis.z.snapped(Vector3.ONE * 0.1)]
	return n.title if n is Loot else String(n.get_meta("was", "Wand?"))

func _blick(d: Vector3) -> Basis:
	d = d.normalized()
	return Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.95 else Vector3.BACK)

func _fall(q: Array) -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)
	for k in 30: await physics_frame
	var c: Cutter = m.level.cutter
	var t: CutTool = m.tool
	if q.size() == 1:
		q = _irgendwo(m, q[0])
		if q.is_empty():
			m.queue_free()
			for k in 5: await physics_frame
			return
	if tief > 0.0: q[6] = tief
	m.p.beam_depth = q[6]
	m.p.teleport(q[2], _blick((q[3] as Vector3) - (q[2] as Vector3)))
	t.pick(q[1])
	var schau := func(u: float) -> void: m.cam.rot = _blick((q[3] as Vector3).lerp(q[4], u) - m.cam.global_position)
	m.p.brake = true
	for k in 50:
		schau.call(0.0)
		await physics_frame
	m.cut_down = true
	for k in 50:
		schau.call(clampf((k - 5) / 40.0, 0.0, 1.0))
		m.turn_axis = signf(q[5]) if k > 5 and k - 5 < absf(q[5]) * 60.0 else 0.0
		await physics_frame
	m.turn_axis = 0.0
	var an: Loot
	for l in Loot.all:
		if l.id == ("tank" if (q[0] as String).begins_with("Tank") else "rosttuer") and l.global_position.distance_to(q[3]) < 2.5: an = l
	var haengt: Loot = t._on
	var weit := t.too_far
	var eye := t._eye()
	var innen := _innen(m, t, eye) if t._has else []
	var noetig := t.need
	if tief == 0.0: # wie ein Spieler: das Mausrad auf den angezeigten Wert stellen
		q[6] = clampf(ceilf(noetig * 10.0 - 0.01) / 10.0, 0.5, 2.0)
		m.p.beam_depth = q[6]
	var geht: bool = noetig <= q[6] + 0.01
	var dauer := 0
	for k in 24: # still halten, die Vorschau laeuft weiter
		schau.call(1.0)
		var us := Time.get_ticks_usec()
		t.step(1 / 60.0, true, 0.0, m.cam.global_position, m.cam.global_basis)
		dauer = maxi(dauer, Time.get_ticks_usec() - us)
	if genau:
		var ein := {}
		for w: Wall in t._rahmen: ein[w] = [0.0, 0]
		for v in CutTool._dense(t.outline(), 0.05):
			var d: Vector3 = ((t._base() * t._f) * Vector3(v.x, v.y, 0) - eye).normalized()
			var h := t._ray(eye, d, 4.0)
			if h:
				for w: Wall in t._rahmen:
					var bis := w.durch(eye, d)
					if bis > 0.0: ein[w] = [maxf(ein[w][0], bis - eye.distance_to(h.position)), ein[w][1] + 1]
		print("     Ebene %s, Ort %s, sucht %.1f, a %s b %s, Winkel %.2f, Blick %s, Umriss %s" % [t._f.basis.z, t._f.origin, t._such, t._a, t._b, t._angle, -m.cam.global_basis.z, Array(t.outline()).map(func(v: Vector2) -> Vector3: return (t._base() * t._f * Vector3(v.x, v.y, 0)).snapped(Vector3.ONE * 0.01))])
		print("     Rahmen: ", ein.keys().map(func(w: Wall) -> String: return "%s %s %.2f (%d)" % [w.cell, w.xf.basis.z.snapped(Vector3.ONE * 0.1), ein[w][0], ein[w][1]]))
	m.cut_down = false
	await physics_frame
	if not t.running:
		if not weit: bad += 1
		print("  %s %s: nicht losgelaufen (%s, zu weit %s)" % ["zu weit" if weit else "FEHLER", q[0], t.note, weit])
	else:
		var n := t._path.size()
		var k0 := 0
		var netze := []
		var sp := 1.0
		var leer := 0
		var ab := 0.0
		while t.running:
			m.p.brake = true
			k0 = t._k
			sp = minf(sp, m.p.tension)
			var v := t._path[maxi(k0, 0)]
			var at: Vector3 = t._base() * t._f * Vector3(v.x, v.y, 0)
			ab = maxf(ab, at.distance_to(m.p.limbs[1].shoulder()))
			if k0 >= 0 and t._ray(t._base() * t._apex, (at - t._base() * t._apex).normalized(), (t._base() * t._apex).distance_to(at) + t._such).is_empty(): leer += 1
			if an and is_instance_valid(an) and not netze.has(an.mesh_i.mesh): netze.push_back(an.mesh_i.mesh)
			await physics_frame
			OS.delay_msec(12)
		var ganz := k0 >= n - 1
		for k in 10: await physics_frame
		var t0 := Time.get_ticks_msec()
		while c.busy() and Time.get_ticks_msec() - t0 < 20000: await physics_frame
		for k in 20: await physics_frame
		var ziel := {}
		for l: Loot in Loot.all.duplicate():
			if l.piece and not l.freeze: l.global_position += Vector3(0, 300, 0)
		for k in 3: await physics_frame
		var steht := 0
		var zaehlt := 0
		for s: Array in innen:
			zaehlt += 1
			var h := t._ray(eye, s[0], s[1] + 0.03)
			if h and (h.normal as Vector3).dot(s[2]) > 0.9 and absf(eye.distance_to(h.position) - s[1]) < 0.02:
				steht += 1
				var wo := _was(_wer(m, h))
				if steht == 1: wo += " %s" % (h.position as Vector3).snapped(Vector3.ONE * 0.01)
				if wo.begins_with("Wand?") or _wer(m, h) is Wall and absf(((_wer(m, h) as Wall).inv * (h.position as Vector3)).z) > 0.005: # Stirnseite einer Nachbarwand, die buendig dahinter endet
					wo = "Kante von " + String(h.collider.name)
					steht -= 1
				elif _wer(m, h) is Wall and (_wer(m, h) as Wall).stoff(h.position) > 0: # rundum geschnitten, haengt aber noch an einer Nachbarwand
					wo = "haengt: " + wo
					steht -= 1
				ziel[wo] = ziel.get(wo, 0) + 1
		var gut: bool = ganz and (steht == 0 or not geht or q[1] == S) # ein Schwerthieb allein loest nichts heraus
		if not gut: bad += 1
		print("  %s %s: %d %% gefahren (%d von %d), haengt an %s, %d Netze, Spannung %.1f, weitester %.2f m, ins Leere %d, noetig %.2f m, eingestellt %.1f m, Vorschau %.1f ms, '%s' | %d Stuecke, %d Loecher | im Innern steht noch %d von %d %s" % [("ok    " if geht else "zu tief") if gut else "FEHLER", q[0], 100 * (k0 + 1) / n, k0 + 1, n, haengt.title if is_instance_valid(haengt) else "Welt", netze.size(), sp, ab, leer, noetig, q[6], dauer / 1000.0, t.note, c.stats.pieces, c.stats.holes, steht, zaehlt, ziel if ziel.size() else ""])
	if genau: await _lage(m, q, eye)
	m.queue_free()
	for k in 5: await physics_frame

func _lage(m, q: Array, eye: Vector3) -> void:
	var c: Cutter = m.level.cutter
	print("     Standort %s, von %s bis %s, Auge %s" % [q[2], q[3], q[4], eye])
	for w: Wall in c.hot_walls:
		w.zerfall()
		print("     Wand %s %s: %d Schlitze, %d Loecher %s, offen %s, am Rand %s, wartet %d" % [w.cell, w.xf.basis.z.snapped(Vector3.ONE * 0.1), w.blobs.size(), w.holes.size(), w.holes.map(func(h): return "%.2f m2" % absf(Wall.area2(h))), w.offen.map(func(h): return "%.2f m2" % absf(Wall.area2(h))), w.am_rand, w.queue.size()])
		for k: Array in w.kerne: print("         Kern %s, Versatz %s, Quelle %s" % [Array(k[0]).map(func(v: Vector2) -> Vector3: return (w.xf * Vector3(v.x, v.y, 0)).snapped(Vector3.ONE * 0.01)).slice(0, 12), k[1], w.quelle])
		for b in w.blobs:
			if b.size() > 4:
				var r := Wall._box(b)
				print("         Schlitz %s bis %s, Rand %s" % [w.xf * Vector3(r.position.x, r.position.y, 0), w.xf * Vector3(r.end.x, r.end.y, 0), w._rand(r.get_center())[0]])
	var f := FileAccess.open("res://.tmp/waende_%s.json" % (q[0] as String).replace(" ", "_"), FileAccess.WRITE)
	var alle := []
	var flach := func(p: PackedVector2Array) -> Array: return Array(p).map(func(v: Vector2) -> Array: return [v.x, v.y])
	for w: Wall in c.hot_walls:
		alle.push_back({"name": "%s %s" % [w.cell, w.xf.basis.z.snapped(Vector3.ONE * 0.1)], "x": str(w.xf.basis.x.snapped(Vector3.ONE * 0.1)), "y": str(w.xf.basis.y.snapped(Vector3.ONE * 0.1)), "o": str(w.xf.origin), "rects": w.rects.map(func(r: Rect2) -> Array: return [r.position.x, r.position.y, r.end.x, r.end.y]),
			"blobs": w.blobs.map(flach), "holes": w.holes.map(flach), "offen": w.offen.map(flach)})
	f.store_string(JSON.stringify(alle))
	f.close()
	for l: Loot in Loot.all:
		if l.id == "rosttuer" and c.live.has(l.get_instance_id()):
			var so: Cutter.Solid = c.live[l.get_instance_id()]
			print("     Tuer-Schnitte: %d Keile, %d klein, %d neu, haelt %.2f, beschaeftigt %s, laeuft %d" % [so.wedges.size(), so.klein.size(), so.fresh.size(), l.hold, c.busy(), so.task])
			if so.g.size(): # welche Verbindungen quer zum Umriss halten noch?
				var ring := m.tool.outline() as PackedVector2Array
				if m.tool.mode == R: ring = PackedVector2Array([ring[1], ring[2], ring[3], ring[4]])
				var inv: Transform3D = m.tool._f.affine_inverse()
				var e: Vector3 = inv * eye
				var drin := func(i: int) -> bool:
					var x: Vector3 = inv * (l.global_transform * (so.g.p[i] as Vector3))
					var y := e.lerp(x, e.z / (e.z - x.z))
					return Geometry2D.is_point_in_polygon(Vector2(y.x, y.y), ring)
				# kuerzester Weg vom Innern nach draussen: dort ist die Luecke im Schnitt
				var nb := {}
				for k in so.g.ea.size():
					if so.g.off[k]: continue
					for q2: Array in [[so.g.ea[k], so.g.eb[k]], [so.g.eb[k], so.g.ea[k]]]:
						if not nb.has(q2[0]): nb[q2[0]] = []
						nb[q2[0]].push_back(q2[1])
				var start := -1
				var tiefst := -INF
				for i in so.g.p.size():
					if drin.call(i):
						var weit: float = (l.global_transform * (so.g.p[i] as Vector3)).x
						if weit > tiefst:
							tiefst = weit
							start = i
				var von := {start: -1}
				var reihe := [start]
				var ende := -1
				while reihe.size() and ende < 0:
					var i: int = reihe.pop_front()
					for o: int in nb.get(i, []):
						if von.has(o): continue
						von[o] = i
						if (l.global_transform * (so.g.p[o] as Vector3)).x < -0.7:
							ende = o
							break
						reihe.push_back(o)
				print("         Zelle %.3f, %d Knoten, Weg hinaus: %s" % [so.g.cell, so.g.p.size(), ende])
				while ende >= 0:
					if von[ende] >= 0 and drin.call(ende) != drin.call(von[ende]):
						for w: Dictionary in so.wedges + so.klein:
							var pa: Vector3 = so.g.p[ende]
							var pb: Vector3 = so.g.p[von[ende]]
							var da: float = (w.n as Vector3).dot(pa) - w.d
							var db: float = (w.n as Vector3).dot(pb) - w.d
							if (da > 0.0) != (db > 0.0):
								var mm := pa.lerp(pb, da / (da - db))
								print("         Luecke: da %.4f db %.4f, trifft %s bei %s, Keil %s" % [da, db, Slicer.in_quad(w, mm, so.g.cell * 0.1), mm, w.q])
					print("         haelt: %s %s" % [(l.global_transform * (so.g.p[ende] as Vector3)).snapped(Vector3.ONE * 0.001), drin.call(ende)])
					ende = von[ende]
			for w: Dictionary in so.wedges + so.klein: print("         Keil n %s: %s" % [(l.global_basis * (w.n as Vector3)).snapped(Vector3.ONE * 0.01), (w.q as Array).map(func(x: Vector3) -> Vector3: return (l.global_transform * x).snapped(Vector3.ONE * 0.01))])
	for l: Loot in Loot.all:
		if l.id == "rosttuer": print("     Tuer %s: Netz %s, Halterungen %d" % [l.title, l.mesh_i.mesh.get_aabb(), l.mounts.size()])
	if DisplayServer.get_name() != "headless":
		var cam := Camera3D.new()
		root.add_child(cam)
		cam.fov = 80
		cam.look_at_from_position(eye + (eye - (q[3] + q[4]) * 0.5).normalized() * 0.3, (q[3] + q[4]) * 0.5)
		cam.make_current()
		var li := OmniLight3D.new()
		li.light_energy = 1.5
		li.omni_range = 6
		cam.add_child(li)
		m.p.visible = false
		if m.hud: m.hud.visible = false
		for k in 12: await process_frame
		root.get_texture().get_image().save_png("res://.tmp/form_%s.png" % (q[0] as String).replace(" ", "_"))
		cam.queue_free()

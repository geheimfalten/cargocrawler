extends SceneTree
## Fest verbaute Teile: sitzt etwas doppelt, und bleibt beim Zerschneiden und Loesen das Material gleich?
##   godot --headless --fixed-fps 60 --path . -s tools/loesen.gd -- [ort=NAME] doppelt | teile [name...]
## doppelt: zwei gleiche Teile am selben Platz, Teile ohne deutschen Namen.
## teile: von jeder Sorte eines durchschneiden, alle Bruchstuecke loesen, Rauminhalt und Groesse vergleichen.
var bad := 0
var anteil := 0                 ## teil=1/3: nur jede dritte Sorte
var von := 1
var m
var c: Cutter

func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	if not ok or OS.get_cmdline_user_args().has("alles"): print("  %s %s" % ["ok    " if ok else "FEHLER", t])

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	c = m.level.cutter
	var w := Array(OS.get_cmdline_user_args()).filter(func(x: String) -> bool: return not x.begins_with("ort=") and not x.begins_with("teil="))
	for x: String in OS.get_cmdline_user_args():
		if x.begins_with("teil="):
			anteil = int(x.substr(5).get_slice("/", 0))
			von = int(x.substr(5).get_slice("/", 1))
	if w.has("doppelt"): doppelt()
	if w.has("teile"): await teile(w.filter(func(x: String) -> bool: return not x in ["teile", "doppelt", "alles"]))
	print("== %s: %d Fehler" % [m.ort, bad])
	quit()

func doppelt() -> void:
	var alle := []
	for s in c.fixed: alle.push_back([String(s.node.get_meta("was", "ohne Namen: " + s.node.name + " in " + s.node.get_parent().name)), s.mi.global_transform * s.mi.mesh.get_aabb(), s.mi.mesh])
	for l in Loot.all: alle.push_back([l.id, l.mesh_i.global_transform * l.mesh_i.mesh.get_aabb(), l.mesh_i.mesh])
	var ort := {}
	for q in alle:
		var key := ((q[1] as AABB).get_center() / 0.25).round()
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					for o in ort.get(key + Vector3(dx, dy, dz), []):
						var a: AABB = q[1]
						var b: AABB = o[1]
						if a.get_center().distance_to(b.get_center()) < 0.03 and a.size.distance_to(b.size) < 0.03 and a.get_longest_axis_size() > 0.05:
							say(false, "doppelt: %s und %s bei %s, %s gross" % [q[0], o[0], a.get_center().snapped(Vector3.ONE * 0.01), a.size.snapped(Vector3.ONE * 0.01)])
		if not ort.has(key): ort[key] = []
		ort[key].push_back(q)
	var namenlos := {}
	for s in c.fixed:
		var w := String(s.node.get_meta("was", ""))
		if w != "" and not w.begins_with("asteroid") and Cutter._name(w).begins_with("Wrackteil"): namenlos[w] = namenlos.get(w, 0) + 1
	say(namenlos.is_empty(), "heissen beim Loesen nur 'Wrackteil': %s" % str(namenlos))
	print("  %d Teile verglichen" % alle.size())

static func inhalt(mesh: Mesh, xf: Transform3D) -> float:
	return absf(Slicer.volume(mesh.get_faces())) * absf(xf.basis.determinant())

static func flaeche(mesh: Mesh) -> float: # fuer Modelle, die selbst nicht geschlossen sind
	var v := mesh.get_faces()
	var f := 0.0
	for t in range(0, v.size(), 3): f += (v[t + 1] - v[t]).cross(v[t + 2] - v[t]).length() * 0.5
	return f

func ruhe() -> void:
	var t := Time.get_ticks_msec()
	for k in 5: await physics_frame
	while c.busy() and Time.get_ticks_msec() - t < 20000: await physics_frame
	for k in 5: await physics_frame

func teile(nur: Array) -> void:
	var sorten := {}
	for s in c.fixed:
		var w := String(s.node.get_meta("was", ""))
		if w == "" or s.node.has_meta("schale") or sorten.has(w) or (nur.size() and not nur.has(w)): continue
		sorten[w] = s
	var nr := -1
	for w: String in sorten:
		nr += 1
		if nr % von != anteil: continue
		var s: Cutter.Solid = sorten[w]
		if not is_instance_valid(s.node) or not c.fixed.has(s): continue
		var xf := s.mi.global_transform
		var v0 := inhalt(s.mi.mesh, xf)
		var f0 := flaeche(s.mi.mesh)
		var b := xf * s.mi.mesh.get_aabb()
		var vorher := {}
		for x in c.fixed: vorher[x.node.get_instance_id()] = true
		for l in Loot.all: vorher[l.get_instance_id()] = true
		var ax := b.get_longest_axis_index()
		var e := Vector3.ZERO
		e[ax] = 1.0
		e = (e + Vector3(0.13, 0.09, 0.11)).normalized() # leicht schraeg
		var u := e.cross(Vector3.UP if absf(e.y) < 0.8 else Vector3.RIGHT).normalized()
		var v := e.cross(u)
		var r := b.size.length() * 0.5 + 0.1
		var o := b.get_center() + e * b.size[ax] * 0.07
		var n := clampi(ceili(r * 2.0 / 0.05), 20, 90)
		var nur_der: Array[Cutter.Solid] = [s] # alles andere bleibt heil
		for k in n + 1: # nur dieses Teil schneiden
			var p := o + v * lerpf(-r, r, float(k) / n)
			c.beam_auf(nur_der, p - u * r, p + u * r, k > 0)
			await physics_frame
		await ruhe()
		var stuecke := 0
		for x in c.fixed.duplicate():
			if is_instance_valid(x.node) and not x.node.is_queued_for_deletion() and (x == s or not vorher.has(x.node.get_instance_id())) and x.task < 0 and c.fixed.has(x):
				await c.loosen(x, Vector3.ZERO)
		for k in 3: await physics_frame
		var v1 := 0.0
		var f1 := 0.0
		var gross := 0.0
		var namen := []
		for l: Loot in Loot.all.duplicate():
			if vorher.has(l.get_instance_id()): continue
			if l.id != w: # hing daran und faellt zu Recht mit
				l.queue_free()
				continue
			f1 += flaeche(l.mesh_i.mesh)
			v1 += inhalt(l.mesh_i.mesh, l.mesh_i.global_transform)
			gross = maxf(gross, l.mesh_i.mesh.get_aabb().get_longest_axis_size())
			namen.push_back(l.title)
			stuecke += 1
			l.queue_free()
		for k in 2: await physics_frame
		var ab := absf(v1 / maxf(v0, 1e-9) - 1.0)
		say(stuecke >= 1 and (ab < 0.12 or absf(v1 - v0) < 0.00015 or f1 < f0 * 1.5 and f1 > f0 * 0.8) and gross <= b.size.length() * 1.02 + 0.02, "%s: %d Stuecke, Inhalt %.4f -> %.4f m3 (%.0f %%), groesstes %.2f m von %.2f m, %s" % [w, stuecke, v0, v1, v1 / maxf(v0, 1e-9) * 100.0, gross, b.size.length(), namen.slice(0, 3)])
	print("  %d Sorten, davon jede %d. geprueft" % [sorten.size(), von])

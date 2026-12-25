extends SceneTree
## Haertetest fuer den Schneider ohne Spielwelt: jedes Modell wird auf neun Arten zerschnitten, danach wird nachgemessen.
##   godot --headless --path . -s tools/schnittprobe.gd -- [teil/von] [id ...] [laut] [fall=laengs]
## "rohr" und "bogen" als id pruefen ein gerades und ein gebogenes Rohr, wie sie im Spiel entstehen.
## "offen" zaehlt jede Huelle einzeln und schlaegt auch an, wenn Koerper heil ineinander stecken. Verlaesslich ist "Deckel".
## Gemessen wird je Schnitt: faellt etwas ab, bleibt das Volumen erhalten, sind die Stuecke geschlossen (Summe aller
## Flaechenvektoren = 0), passt die Kollisionsform zum Netz.
var c := Cutter.new()
var laut := false
var nur := ""
var rng := RandomNumberGenerator.new()
var zahl := {}
var schlimm: Array = []

func _initialize() -> void:
	await process_frame
	var ids: Array = []
	var teil := 0
	var von := 1
	for a in OS.get_cmdline_user_args():
		if a == "laut": laut = true
		elif a.begins_with("fall="): nur = a.trim_prefix("fall=")
		elif a.contains("/"):
			teil = int(a.get_slice("/", 0))
			von = int(a.get_slice("/", 1))
		else: ids.push_back(a)
	if ids.is_empty():
		for f in DirAccess.get_files_at("res://assets/meshes"):
			if f.ends_with(".res") and not f.contains("_form") and not f.begins_with("rt_") and not f.ends_with("_schatten.res"): ids.push_back(f.trim_suffix(".res"))
	var k := 0
	for id: String in ids:
		k += 1
		if von > 1 and k % von != teil: continue
		await modell(id)
		if k % 20 == 0: print("... ", k, " ", id)
	print("== Schnitte: %s" % str(zahl))
	schlimm.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for q: Array in schlimm.slice(0, 2000 if laut else 60): print("  ", q[1])
	c.free()
	quit()

## Ebener Zug durch den ganzen Kasten: Ebene durch at mit Normale n, Strahl laeuft entlang d.
func ebene(b: AABB, at: Vector3, n: Vector3, d: Vector3, schritte := 26) -> Array:
	n = n.normalized()
	d = (d - n * d.dot(n)).normalized()
	var z := n.cross(d)
	var r := b.size.length() * 0.75
	var out := []
	for k in schritte + 1:
		var o := at + z * lerpf(-r, r, float(k) / schritte)
		out.push_back([o - d * r, o + d * r])
	return out

func kreis(b: AABB, at: Vector3, ax: int, r: float) -> Array:
	var u := Vector3.ZERO
	var v := Vector3.ZERO
	var d := Vector3.ZERO
	u[(ax + 1) % 3] = 1.0
	v[(ax + 2) % 3] = 1.0
	d[ax] = b.size.length()
	var out := []
	for k in 53:
		var a := TAU * k / 50.0
		var o := at + (u * cos(a) + v * sin(a)) * r
		out.push_back([o - d, o + d])
	return out

func modell(id: String) -> void:
	var m: Mesh
	if id == "rohr": m = Bauplan.rohr(Vector3(0, 0, -2), Vector3(0, 0, 2), 0.12, "sprit", Vector3.ZERO).commit()
	elif id == "bogen":
		var k := MeshKit.new()
		k.mat(Color.RED).tube(MeshKit.smooth_points(PackedVector3Array([Vector3(-1, 0, 0), Vector3(-0.3, 0, 0), Vector3(0, 0, 0.3), Vector3(0, 0, 1)]), 5), 0.1, 12)
		m = k.commit()
	else: m = load("res://assets/meshes/%s.res" % id)
	var b := m.get_aabb()
	var lang := b.get_longest_axis_index()
	var kurz := b.get_shortest_axis_index()
	if kurz == lang: kurz = (lang + 1) % 3 # drei gleiche Kanten
	var mitte := b.get_center()
	var e := Vector3.ZERO
	e[lang] = 1.0
	var f := Vector3.ZERO
	f[kurz] = 1.0
	rng.seed = hash(id)
	var ende := mitte + e * b.size[lang] * 0.46
	var faelle := {
		"quer durch die Mitte": [ebene(b, mitte, e, f)],
		"laengs durch die Mitte": [ebene(b, mitte, f, e)],
		"schraeg": [ebene(b, mitte + b.size * 0.13, Vector3(0.6, 0.5, -0.62), Vector3(0.3, -1, 0.2))],
		"Scheibe am Ende": [ebene(b, ende, e, f)],
		"Kreuz": [ebene(b, mitte + b.size * 0.05, e, f), ebene(b, mitte - b.size * 0.04, e.cross(f), f)],
		"zweimal dieselbe Bahn": [ebene(b, mitte + e * b.size[lang] * 0.2, e, f), ebene(b, mitte + e * b.size[lang] * 0.2, e, f)],
		"Bohrung": [kreis(b, mitte, kurz, b.size[3 - lang - kurz] * 0.27 if lang != kurz else b.size.x * 0.2)],
		"wenige grobe Schritte": [ebene(b, mitte, Vector3(1, 0.3, 0.2), Vector3(0, 1, 0.4), 7)],
		"fast entlang der Flaeche": [ebene(b, mitte + f * b.size[kurz] * 0.31, f + e * 0.03, e)]}
	for name_: String in faelle:
		if nur != "" and not name_.contains(nur): continue
		await fall(id, m, name_, faelle[name_])
	if nur == "" or "nochmal zerschnitten".contains(nur): await nochmal(id, m, b, mitte, e, f)

## Ein Stueck abschneiden und dieses Stueck quer dazu noch einmal: stimmt die Schnittflaeche auch beim zweiten Mal?
func nochmal(id: String, m: Mesh, b: AABB, mitte: Vector3, e: Vector3, f: Vector3) -> void:
	var name_ := "nochmal zerschnitten"
	var s1 := await _schneiden(m, ebene(b, mitte + e * b.size[e.max_axis_index()] * 0.07, e, f))
	if s1.parts.size() < 2: return
	var gross: Dictionary = s1.parts[0]
	for q: Dictionary in s1.parts:
		if q.v.size() > gross.v.size(): gross = q
	var m2 := Slicer.to_mesh(gross)
	var b2 := m2.get_aabb()
	var g := e.cross(f)
	var s2 := await _schneiden(m2, ebene(b2, b2.get_center() + b2.size * 0.03, g, e))
	zahl["alle"] = zahl.get("alle", 0) + 1
	if s2.parts.size() < 2 or s2.wedges.is_empty(): return
	var raw := []
	for k in m.get_surface_count(): raw.push_back(m.surface_get_arrays(k))
	var v: PackedVector3Array = (await Slicer.soup_of(raw)).v
	for i in v.size(): v[i] -= gross.center
	var w1: Dictionary = s1.wedges[0]
	var d1: float = (w1.d as float) - (w1.n as Vector3).dot(gross.center)
	var x := _deckel(v, s2, s2.wedges[0], [w1.n, d1, signf((w1.n as Vector3).dot(b2.get_center()) - d1)])
	if x > 0.05:
		zahl[name_] = zahl.get(name_, 0) + 1
		schlimm.push_back([x * 8.0, "%s, %s: Deckel %.0f %% falsch, %d Stuecke" % [id, name_, x * 100.0, s2.parts.size()]])
	elif laut: print("  ok %s, %s" % [id, name_])

func _schneiden(m: Mesh, zug: Array) -> Cutter.Solid:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	root.add_child(mi)
	var s := Cutter.Solid.new()
	s.node = mi
	s.mi = mi
	s.size = m.get_aabb().get_longest_axis_size()
	s.fine = clampf(s.size / 0.14, 24.0, 48.0)
	c.tick += 5
	var vor := []
	for q: Array in zug:
		c.tick += 1
		c._mark(s, q[0], q[1], vor)
		vor = q
	c._commit(s)
	for k in m.get_surface_count(): s.raw.push_back(m.surface_get_arrays(k))
	var ws := s.fresh.duplicate()
	s.fresh = []
	await Cutter._calc(s, ws, ws.duplicate(), 0.0, Vector3.ONE, false, null, true)
	mi.queue_free()
	return s

func fall(id: String, m: Mesh, name_: String, zuege: Array) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	root.add_child(mi)
	var s := Cutter.Solid.new()
	s.node = mi
	s.mi = mi
	s.size = m.get_aabb().get_longest_axis_size()
	s.fine = clampf(s.size / 0.14, 24.0, 48.0)
	for z: Array in zuege:
		c.tick += 5
		var vor := []
		for q: Array in z:
			c.tick += 1
			c._mark(s, q[0], q[1], vor)
			vor = q
		c._commit(s)
	var raw := []
	for k in m.get_surface_count(): raw.push_back(m.surface_get_arrays(k))
	s.raw = raw
	var ws := s.fresh.duplicate()
	s.fresh = []
	var t0 := Time.get_ticks_msec()
	await Cutter._calc(s, ws, ws.duplicate(), 0.0, Vector3.ONE, false, null, true)
	var ms := Time.get_ticks_msec() - t0
	mi.queue_free()
	zahl["alle"] = zahl.get("alle", 0) + 1
	var ganz: Dictionary = await Slicer.soup_of(raw)
	var v0 := Slicer.volume(ganz.v)
	var maengel := []
	var schwere := 0.0
	# Muesste etwas abfallen? Nur wenn auf beiden Seiten der ersten Ebene mehr als eine Zelle Material steht
	if s.parts.size() < 2:
		var soll := true
		if name_ == "Bohrung": soll = ws.size() > 0 and _im_kreis(ganz.v, zuege[0]) > 0.0
		elif ws.size():
			var hi := 0.0
			var lo := 0.0
			for p: Vector3 in ganz.v:
				var x := (ws[0].n as Vector3).dot(p) - (ws[0].d as float)
				hi = maxf(hi, x)
				lo = minf(lo, x)
			soll = minf(hi, -lo) > s.size * 0.012
		if soll and s.size > 0.035:
			maengel.push_back("nichts faellt ab (%d Keile)" % ws.size())
			schwere = 5.0
	else:
		var sum := 0.0
		var fuge := minf(0.006, s.size * 0.012)
		var auf0 := _auf(ganz)[0] as float
		for q: Dictionary in s.parts:
			sum += q.vol
			var vv: PackedVector3Array = q.v
			var x := _auf(q)
			var ges: float = x[1]
			sum += (x[2] as float) * fuge # die Fuge selbst ist kein Verlust
			var auf := maxf(0.0, (x[0] as float) - auf0)
			if auf > 0.03 and ges > s.size * s.size * 0.004:
				maengel.push_back("offen %.0f %%" % (auf * 100.0))
				schwere = maxf(schwere, auf * 10.0)
			for p in vv:
				if not p.is_finite():
					maengel.push_back("NaN")
					schwere = 99.0
					break
		var ab := absf(sum / maxf(v0, 1e-12) - 1.0)
		if ab > 0.06 and v0 > 1e-7 and auf0 < 0.0005 and laut: # nur ein Hinweis: gilt nicht fuer Modelle mit Kreuzungen
			maengel.push_back("Volumen %+.0f %%" % ((sum / v0 - 1.0) * 100.0))
		if ws.size() and name_ != "Bohrung" and name_ != "Kreuz":
			var f := _deckel(ganz.v, s, ws[0])
			if f > 0.05:
				maengel.push_back("Deckel %.0f %% falsch" % (f * 100.0))
				schwere = maxf(schwere, f * 8.0)
	if ms > 1500:
		maengel.push_back("%d ms" % ms)
		schwere = maxf(schwere, ms / 4000.0)
	if maengel.size():
		for q: String in maengel:
			var art := q.get_slice(" ", 0) if not q.ends_with("ms") else "langsam"
			zahl[art] = zahl.get(art, 0) + 1
			zahl[name_] = zahl.get(name_, 0) + 1
		schlimm.push_back([schwere, "%s, %s: %s, %d Stuecke, %d ms" % [id, name_, ", ".join(maengel), s.parts.size(), ms]])
	elif laut: print("  ok %s, %s: %d Stuecke, %d ms" % [id, name_, s.parts.size(), ms])

## Schnittflaeche gegen die Wahrheit: Stichproben auf der Ebene, dort ist Material oder nicht (Windungszahl des Originals).
func _deckel(v: PackedVector3Array, s: Cutter.Solid, w: Dictionary, halb := []) -> float:
	var n: Vector3 = w.n
	var d: float = w.d
	var ux := MeshKit.basis_y(n).x
	var uy := n.cross(ux)
	var lo := Vector2(INF, INF)
	var hi := -lo
	var seg := []
	for t in range(0, v.size(), 3): # Umriss des Originals auf der Ebene
		var p := []
		for i in 3:
			var a := v[t + i]
			var b := v[t + (i + 1) % 3]
			var sa := n.dot(a) - d
			var sb := n.dot(b) - d
			if (sa > 0.0) != (sb > 0.0):
				var x := a.lerp(b, sa / (sa - sb))
				p.push_back(Vector2(ux.dot(x), uy.dot(x)))
		if p.size() == 2:
			var fn := (v[t + 2] - v[t]).cross(v[t + 1] - v[t])
			var q := Vector2(ux.dot(fn), uy.dot(fn))
			if (p[1] - p[0] as Vector2).cross(q) > 0.0: p.reverse()
			seg.push_back(p)
			for x: Vector2 in p:
				lo = lo.min(x)
				hi = hi.max(x)
	if seg.is_empty() or (hi - lo).x * (hi - lo).y < 1e-9: return 0.0
	var tri := {1: [], -1: []}
	for q: Dictionary in s.parts:
		for t in range(0, q.v.size(), 3):
			if q.uv[t].x < 3.5 or absf((q.n[t] as Vector3).dot(n)) < 0.99: continue
			if absf(n.dot(q.v[t] + q.center) - d) > s.size * 0.012 + 1e-4: continue # Innenwand einer ausgehoehlten Huelle, nicht dieser Schnitt
			var e := []
			for i in 3: # lose Stuecke sind auf ihre Mitte verschoben
				var x: Vector3 = q.v[t + i] + q.center
				e.push_back(Vector2(ux.dot(x), uy.dot(x)))
			if absf((e[1] - e[0] as Vector2).cross(e[2] - e[0])) < (hi - lo).x * (hi - lo).y * 1e-7: continue # ohne Flaeche: Godot haelt sonst die halbe Ebene fuer "innen"
			tri[-1 if (q.n[t] as Vector3).dot(n) > 0.0 else 1].push_back(e)
	var falsch := 0
	var voll := 0
	for k in 260:
		var x := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		var wind := 0
		for q: Array in seg:
			if (q[0].y > x.y) != (q[1].y > x.y):
				var cx: float = q[0].x + (x.y - q[0].y) / (q[1].y - q[0].y) * (q[1].x - q[0].x)
				if cx > x.x: wind += 1 if q[1].y > q[0].y else -1
		if halb.size():
			var tief: float = ((halb[0] as Vector3).dot(n * d + ux * x.x + uy * x.y) - halb[1]) * halb[2]
			if absf(tief) < s.size * 0.015: continue
			if tief < 0.0: wind = 0
		var soll := wind > 0
		if soll: voll += 1
		for seite: int in [1, -1]:
			var ist := false
			for e: Array in tri[seite]:
				if Geometry2D.point_is_inside_triangle(x, e[0], e[1], e[2]):
					ist = true
					break
			if ist != soll: falsch += 1
	return falsch * 0.5 / maxf(voll, 8.0)

## [Anteil offen, Oberflaeche, davon Schnittflaeche]
func _auf(q: Dictionary) -> Array:
	var a := Vector3.ZERO
	var ges := 0.0
	var schnitt := 0.0
	var vv: PackedVector3Array = q.v
	var uv: PackedVector2Array = q.uv
	for t in range(0, vv.size(), 3):
		var x := (vv[t + 1] - vv[t]).cross(vv[t + 2] - vv[t]) * 0.5
		a += x
		ges += x.length()
		if uv[t].x > 3.5: schnitt += x.length()
	return [a.length() / maxf(ges, 1e-9), ges, schnitt]

## Flaeche des Netzes innerhalb der Bohrung
func _im_kreis(v: PackedVector3Array, z: Array) -> float:
	var d := ((z[0][1] - z[0][0]) as Vector3).normalized()
	var m := Vector3.ZERO
	for k in 50: m += (z[k][0] as Vector3) / 50.0
	var r := (z[0][0] as Vector3).distance_to(m)
	var n := 0.0
	for t in range(0, v.size(), 3):
		var p := (v[t] + v[t + 1] + v[t + 2]) / 3.0 - m
		if (p - d * p.dot(d)).length() < r * 0.7: n += (v[t + 1] - v[t]).cross(v[t + 2] - v[t]).length() * 0.5
	return n

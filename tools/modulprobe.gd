extends "res://tools/schnittprobe.gd"
## Schneidbarkeit jedes Modells, eine JSON-Zeile je Modell. Baut auf schnittprobe.gd auf (Schnittbahnen, Schneiden).
##   godot --headless --path . -s tools/modulprobe.gd -- [teil/von] [id ...] aus=DATEI.jsonl
## Schon gepruefte Modelle in DATEI werden uebersprungen, ein abgebrochener Lauf geht also weiter.
## Luecken werden so gemessen, wie man sie sieht: Strahlen von aussen auf das Stueck. Trifft einer zuerst eine Rueckseite, blickt
## man dort durch ein Loch ins Innere. Ineinandersteckende geschlossene Koerper schlagen deshalb nicht an.
## loch0: am heilen Modell. loch: je Schnitt am schlechtesten Stueck, in Prozent der Strahlen. cm2: ungefaehre Lochflaeche.
## reihe=SCHNITT (quer, laengs, schraeg, ende): denselben Schnitt um -9 bis +9 mm verschoben. Zeigt, ob das Loch nur an einer
## genau getroffenen Flaeche entsteht oder ueberall.
const STRAHLEN := 500
var reihe := ""

func _initialize() -> void:
	await process_frame
	var ids: Array = []
	var teil := 0
	var von := 1
	var aus := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("reihe="): reihe = a.trim_prefix("reihe=")
		elif a.begins_with("aus="): aus = a.trim_prefix("aus=")
		elif a.contains("/") and not a.ends_with(".res"):
			teil = int(a.get_slice("/", 0))
			von = int(a.get_slice("/", 1))
		else: ids.push_back(a)
	if ids.is_empty():
		var form := RegEx.create_from_string("_form(_\\d+)?\\.res$")
		for f in DirAccess.get_files_at("res://assets/meshes"):
			if f.ends_with(".res") and form.search(f) == null: ids.push_back(f.trim_suffix(".res"))
	var fertig := {}
	if aus != "" and FileAccess.file_exists(aus):
		for z in FileAccess.get_file_as_string(aus).split("\n", false):
			var q: Variant = JSON.parse_string(z)
			if q is Dictionary: fertig[q.id] = true
	for k in ids.size():
		if k % von != teil or fertig.has(ids[k]): continue
		var q := await pruefen(ids[k])
		var z := JSON.stringify(q)
		if aus == "": print(z)
		else:
			var f := FileAccess.open(aus, FileAccess.READ_WRITE if FileAccess.file_exists(aus) else FileAccess.WRITE)
			f.seek_end()
			f.store_line(z)
			f.close()
	print("== modulprobe fertig")
	c.free()
	quit()

func pruefen(id: String) -> Dictionary:
	var m: Mesh = load(id if id.contains("/") else "res://assets/meshes/%s.res" % id) # auch Netze, die einbau.gd aus dem Spiel gesichert hat
	var raw := []
	for k in m.get_surface_count(): raw.push_back(m.surface_get_arrays(k))
	var v: PackedVector3Array = (await Slicer.soup_of(raw)).v
	var b := m.get_aabb()
	rng.seed = hash(id)
	var g := b.size
	var out := {"id": id, "dreiecke": v.size() / 3, "mass": [snappedf(g.x, 0.001), snappedf(g.y, 0.001), snappedf(g.z, 0.001)], "inhalt": Slicer.volume(v)}
	out.merge(huellen(v))
	var l0 : Array = await loch(v)
	out["loch0"] = l0[0]
	var lang := b.get_longest_axis_index()
	var kurz := b.get_shortest_axis_index()
	if kurz == lang: kurz = (lang + 1) % 3
	var e := Vector3.ZERO
	e[lang] = 1.0
	var f := Vector3.ZERO
	f[kurz] = 1.0
	var mitte := b.get_center()
	if reihe != "":
		out["reihe"] = []
		for mm: int in [-9, -6, -3, -1, 0, 1, 3, 6, 9]:
			var z: Array = {"quer": ebene(b, mitte + e * g[lang] * 0.07, e, f), "laengs": ebene(b, mitte + f * g[kurz] * 0.06, f, e),
				"schraeg": ebene(b, mitte + g * 0.13, Vector3(0.6, 0.5, -0.62), Vector3(0.3, -1, 0.2)), "ende": ebene(b, mitte + e * g[lang] * 0.4, e, f)}[reihe]
			var n: Vector3 = {"quer": e, "laengs": f, "schraeg": Vector3(0.6, 0.5, -0.62).normalized(), "ende": e}[reihe]
			for q: Array in z:
				q[0] += n * mm * 0.001
				q[1] += n * mm * 0.001
			var x := await _probe(m, v, z, l0[0])
			out.reihe.push_back([mm, x.loch, x.cm2, x.stuecke])
		return out
	out["schnitte"] = {
		"quer": await _probe(m, v, ebene(b, mitte + e * g[lang] * 0.07, e, f), l0[0], true),
		"laengs": await _probe(m, v, ebene(b, mitte + f * g[kurz] * 0.06, f, e), l0[0]),
		"schraeg": await _probe(m, v, ebene(b, mitte + g * 0.13, Vector3(0.6, 0.5, -0.62), Vector3(0.3, -1, 0.2)), l0[0]),
		"ende": await _probe(m, v, ebene(b, mitte + e * g[lang] * 0.4, e, f), l0[0])}
	return out

## Ein Schnitt. Dazu der Anteil je Stueck: so rechnet das Spiel Masse, Wert und die Dreiviertelregel (vol / Summe).
## Zum Vergleich der Anteil an der Oberflaeche, der auch bei offenen oder verdrehten Netzen stimmt.
func _probe(m: Mesh, v0: PackedVector3Array, zug: Array, l0: float, nochmal_ := false) -> Dictionary:
	var t := Time.get_ticks_msec()
	var s := await _schneiden(m, zug)
	var out := {"ms": Time.get_ticks_msec() - t, "stuecke": s.parts.size(), "loch": 0.0, "cm2": 0.0}
	if s.parts.is_empty():
		return out
	var summe := 0.0
	var flaeche := 0.0
	var gross: Dictionary = s.parts[0]
	for q: Dictionary in s.parts:
		summe += q.vol
		flaeche += _aussen(q)
		if _aussen(q) > _aussen(gross): gross = q
	var klein := []
	for q: Dictionary in s.parts:
		var x : Array = await loch(q.v)
		if x[0] - l0 > out.loch and (q.box as AABB).get_longest_axis_size() > 0.05:
			out.loch = snappedf(x[0] - l0, 0.01)
			out.cm2 = snappedf((x[0] - l0) * 0.01 * x[1] * 1e4, 0.1)
		klein.push_back([snappedf(q.vol / maxf(summe, 1e-9), 0.001), snappedf(_aussen(q) / maxf(flaeche, 1e-9), 0.001)])
	klein.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	out["anteile"] = klein.slice(0, 3) # [nach Inhalt, nach Oberflaeche]
	if nochmal_ and gross.v.size() >= 12:
		var m2 := Slicer.to_mesh(gross)
		var b2 := m2.get_aabb()
		var e := Vector3.ZERO
		e[b2.get_longest_axis_index()] = 1.0
		var f := Vector3.ZERO
		f[b2.get_shortest_axis_index()] = 1.0
		if e == f: f = Vector3(e.z, e.x, e.y)
		out["nochmal"] = await _probe(m2, gross.v, ebene(b2, b2.get_center() + b2.size * 0.03, e.cross(f), e), (await loch(gross.v))[0])
	return out

## Oberflaeche ohne die neuen Schnittflaechen
func _aussen(q: Dictionary) -> float:
	var a := _auf(q)
	return (a[1] as float) - (a[2] as float)

## [Prozent der Strahlen, die zuerst eine Rueckseite treffen, Oberflaeche]
func loch(v: PackedVector3Array) -> Array:
	if v.size() < 12: return [0.0, 0.0]
	var box := AABB(v[0], Vector3.ZERO)
	var summe := PackedFloat32Array()
	var ges := 0.0
	for t in range(0, v.size(), 3):
		ges += (v[t + 1] - v[t]).cross(v[t + 2] - v[t]).length() * 0.5
		summe.push_back(ges)
		for i in 3: box = box.expand(v[t + i])
	# Winzige Teile auf Handgroesse bringen, sonst rechnet die Physik dort ungenau
	var mal := 1.0 / maxf(box.get_longest_axis_size(), 1e-6)
	var w := Transform3D(Basis.from_scale(Vector3.ONE * mal), Vector3.ZERO) * v
	var r := box.size.length() * mal
	var koerper: Array[StaticBody3D] = []
	for beide: bool in [true, false]: # Ebene 1: Vorder- und Rueckseiten, Ebene 2: nur Vorderseiten
		var f := ConcavePolygonShape3D.new()
		f.backface_collision = beide
		f.set_faces(w)
		var c1 := CollisionShape3D.new()
		c1.shape = f
		var k := StaticBody3D.new()
		k.collision_layer = 1 if beide else 2
		k.add_child(c1)
		root.add_child(k)
		koerper.push_back(k)
	await physics_frame
	await physics_frame
	var space := root.get_world_3d().direct_space_state
	var hinten := 0
	var alle := 0
	for k in STRAHLEN:
		var i := mini(summe.bsearch(rng.randf() * ges), summe.size() - 1) * 3
		var u := sqrt(rng.randf())
		var x := rng.randf()
		var ziel := w[i] * (1.0 - u) + w[i + 1] * (u * (1.0 - x)) + w[i + 2] * (u * x)
		var d := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
		var s := _seite(space, ziel - d * r * 1.5, d, r)
		if s == 0: continue
		alle += 1
		if s > 0: continue
		var y := d.cross(Vector3.UP if absf(d.y) < 0.8 else Vector3.RIGHT).normalized() * r * 0.0008
		# Nachbarstrahlen: eine haarfeine Naht zwischen zwei Dreiecken ist kein Loch
		if _seite(space, ziel - d * r * 1.5 + y, d, r) < 0 and _seite(space, ziel - d * r * 1.5 - y, d, r) < 0: hinten += 1
	for k in koerper: k.free()
	return [100.0 * hinten / maxi(alle, 1), ges]

## 1: Vorderseite zuerst, -1: Rueckseite zuerst, 0: nichts oder streifend
func _seite(space: PhysicsDirectSpaceState3D, a: Vector3, d: Vector3, r: float) -> int:
	var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + d * r * 3.0, 1))
	if h.is_empty() or absf((h.normal as Vector3).dot(d)) < 0.05: return 0
	var g := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + d * r * 3.0, 2))
	if g.is_empty(): return -1
	return -1 if a.distance_to(g.position) > a.distance_to(h.position) + r * 0.002 else 1

## Zusammenhaengende Huellen: wie viele sind offen oder umgestuelpt?
func huellen(v: PackedVector3Array) -> Dictionary:
	var nr := {}
	var vater := PackedInt32Array()
	var ecke := PackedInt32Array()
	for p in v:
		var key := (p * 20000.0).round()
		if not nr.has(key):
			nr[key] = vater.size()
			vater.push_back(vater.size())
		ecke.push_back(nr[key])
	for t in range(0, v.size(), 3):
		for i in [1, 2]:
			var a := _wurzel(vater, ecke[t])
			var b := _wurzel(vater, ecke[t + i])
			if a != b: vater[a] = b
	var h := {}
	for t in range(0, v.size(), 3):
		var w := _wurzel(vater, ecke[t])
		if not h.has(w): h[w] = [Vector3.ZERO, 0.0, 0.0, v[t]]
		var n := (v[t + 1] - v[t]).cross(v[t + 2] - v[t]) * 0.5
		h[w][0] += n
		h[w][1] += n.length()
		h[w][2] -= n.dot(v[t] - h[w][3]) / 3.0
	var offen := 0
	var verdreht := 0
	for w: int in h:
		if (h[w][0] as Vector3).length() > h[w][1] * 0.005: offen += 1
		elif h[w][2] < -1e-7: verdreht += 1
	return {"huellen": h.size(), "offen": offen, "verdreht": verdreht}

static func _wurzel(vater: PackedInt32Array, i: int) -> int:
	while vater[i] != i: i = vater[i]
	return i

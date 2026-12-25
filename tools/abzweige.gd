extends SceneTree
## Rohre vom Hauptstrang zu den Geraeten, fuer die Schiffe aus plan_risse.py und plan_bauart_a.py. Drei Schritte:
##   godot --headless --path . -s tools/abzweige.gd -- ort=NAME messen     Geraete und Hindernisse nach .tmp/abzweig_NAME.json
##   python tools/plan_abzweige.py NAME                                   Wege suchen, nach data/schiffe/NAME_rohre.json
##   godot --headless --path . -s tools/abzweige.gd -- ort=NAME anlegen    Enden genau auf die Oberflaeche der Geraete ruecken
const NAH := 0.35                ## naeher am Geraet gilt eine Leitung als angeschlossen

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.has("messen"): # der reine Bauplan, ohne schon verlegte Abzweige
		for x in a:
			if x.begins_with("ort="): DirAccess.remove_absolute("res://data/schiffe/%s_rohre.json" % x.substr(4))
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 10: await physics_frame
	if a.has("messen"): messen(m)
	if a.has("anlegen"): anlegen(m)
	quit()

static func netz_von(n: Node) -> MeshInstance3D:
	if n is Loot: return n.mesh_i
	var l := n.find_children("*", "MeshInstance3D", true, false)
	return l[-1] if l.size() else null

func messen(m) -> void:
	var lv = m.level
	var mitte: float = lv.plan.mitte
	var kasten := func(b: AABB) -> Array: return [b.position.x, b.position.y, mitte - b.end.z, b.end.x, b.end.y, mitte - b.position.z].map(func(x: float) -> float: return snappedf(x, 0.001))
	var punkte := {}
	for s in lv.netz.straenge:
		for q: Array in [[s.a, s.wege[0][0]], [s.b, s.wege[-1][1]]]:
			punkte[s.medium + "|" + q[0]] = q[1]
	var geraete := []
	var ids := {}
	for g in lv.netz.geraete.values():
		if g.node == null or not is_instance_valid(g.node): continue
		var mi := netz_von(g.node)
		if mi == null: continue
		var b: AABB = mi.global_transform * mi.mesh.get_aabb()
		ids[g.node.get_instance_id()] = true
		var f: PackedVector3Array = mi.global_transform * mi.mesh.get_faces()
		for art: String in ["gibt", "braucht"]:
			for med: String in g.get(art):
				var nm: String = g.get(art)[med]
				if not punkte.has(med + "|" + nm): continue
				var p: Vector3 = punkte[med + "|" + nm]
				var d := INF
				for t in range(0, f.size(), 3): d = minf(d, p.distance_to((f[t] + f[t + 1] + f[t + 2]) / 3.0))
				var raum := ""
				for r: String in lv.rooms:
					if (lv.rooms[r] as AABB).grow(0.05).has_point(b.get_center()): raum = r
				geraete.push_back({"n": g.name, "was": g.node.get_meta("was", g.node.id if g.node is Loot else ""), "art": art, "m": med, "von": nm, "p": [p.x, p.y, mitte - p.z].map(func(x: float) -> float: return snappedf(x, 0.001)), "weit": snappedf(d, 0.01), "b": kasten.call(b), "raum": raum})
	var hindernisse := []
	for s in lv.cutter.fixed:
		var was := String(s.node.get_meta("was", ""))
		if was.begins_with("leitung") or was in ["spant", "huellenfeld", "kappe", "laengstraeger", "decktraeger"] or s.node.has_meta("schale"): continue
		if s.box.get_longest_axis_size() > 6.0 and was != "": continue
		hindernisse.push_back([was, 1 if ids.has(s.node.get_instance_id()) else 0, kasten.call(s.box)])
	for l in Loot.all:
		if l.freeze: hindernisse.push_back([l.id, 1 if ids.has(l.get_instance_id()) else 0, kasten.call(l.mesh_i.global_transform * l.mesh_i.mesh.get_aabb())])
	var raeume := {}
	for r: String in lv.rooms: raeume[r] = kasten.call(lv.rooms[r])
	var d := FileAccess.open("res://.tmp/abzweig_%s.json" % m.ort, FileAccess.WRITE)
	d.store_string(JSON.stringify({"geraete": geraete, "hindernisse": hindernisse, "raeume": raeume}))
	d.close()
	print("== %s: %d Anschluesse, davon %d ohne Rohr, %d Hindernisse" % [m.ort, geraete.size(), geraete.filter(func(q) -> bool: return q.weit > NAH).size(), hindernisse.size()])

## Jedes Rohr endet knapp in der Oberflaeche seines Geraets. Trifft die geplante Linie nicht, wird rundherum gesucht.
func anlegen(m) -> void:
	var pfad := "res://data/schiffe/%s_rohre.json" % m.ort
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	var lv = m.level
	var gut := 0
	for q: Dictionary in daten.abzweige:
		var g = lv.netz.geraete[q.geraet]
		var mi := netz_von(g.node)
		var f: PackedVector3Array = mi.global_transform * mi.mesh.get_faces()
		var weg: Array = q.weg
		var a: Vector3 = lv.plan.v(weg[-2])
		var b: Vector3 = lv.plan.v(weg[-1])
		var r := (b - a).normalized()
		var mitte: Vector3 = (mi.global_transform * mi.mesh.get_aabb()).get_center()
		var u := r.cross(Vector3.UP if absf(r.y) < 0.9 else Vector3.RIGHT).normalized()
		var v := r.cross(u)
		var kasten: AABB = mi.global_transform * mi.mesh.get_aabb()
		var best := INF
		var ort := Vector3.INF
		for ring in 24: # wenig zur Seite ruecken, aber auch nicht lange ueber dem Geraet laufen
			for k in (1 if ring == 0 else 8):
				var weg_: Vector3 = (u * cos(TAU * k / 8.0) + v * sin(TAU * k / 8.0)) * 0.05 * ring
				var d := INF
				for t in range(0, f.size(), 3):
					var h: Variant = Geometry3D.ray_intersects_triangle(a + weg_, r, f[t], f[t + 1], f[t + 2])
					if h != null: d = minf(d, (h as Vector3).distance_to(a + weg_))
				if d == INF: continue
				var rand: Variant = kasten.intersects_segment(a + weg_, a + weg_ + r * 30.0)
				var drueber := maxf(0.0, d - (a + weg_).distance_to(rand)) if rand != null else 0.0
				var note := ring * 0.05 + drueber * 1.5
				if note < best:
					best = note
					ort = a + weg_ + r * (d + 0.02)
			if best < ring * 0.05: break
		if ort == Vector3.INF:
			print("  FEHLER %s %s: Linie trifft das Geraet nicht" % [q.geraet, q.m])
			continue
		var s := ort - r * (ort - a).dot(r) - a # seitlich verschoben: das letzte Knie mitnehmen
		if s.length() > 0.001 and weg.size() > 2:
			for p in ([-2, -3] if q.raum != "" else [-2]): # in den Raum fuehren zwei Punkte auf einer Linie
				for x in 3:
					var w: float = [s.x, s.y, -s.z][x]
					weg[p][x] = snappedf(weg[p][x] + w, 0.001)
		weg[-1] = [snappedf(ort.x, 0.001), snappedf(ort.y, 0.001), snappedf(lv.plan.mitte - ort.z, 0.001)]
		gut += 1
	var d := FileAccess.open(pfad, FileAccess.WRITE)
	d.store_string(JSON.stringify(daten, " ", false))
	d.close()
	print("== %s: %d von %d Rohren sitzen am Geraet" % [m.ort, gut, daten.abzweige.size()])

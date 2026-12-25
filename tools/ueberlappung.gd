extends SceneTree
## Schneiden, wo Teile ineinanderstecken.
##   godot --headless --fixed-fps 60 --path . -s tools/ueberlappung.gd -- [ort=NAME] [teil=0/3] paare | kunst | wand
## paare: verbaute Teile, die sich durchdringen, je Sortenpaar einmal mit einer Ebene mitten durch die Ueberlappung
## kunst: zwei lose Teile absichtlich ineinander, auch exakt deckungsgleich und buendig
## wand:  Kreis durch eine Wand samt allem, was in ihr steckt
## Geprueft: kein Stueck liegt danach auf beiden Seiten, der Inhalt bleibt gleich, nichts rast davon.
const L := preload("res://tools/loesen.gd")
const TOL := 0.03
var m
var c: Cutter
var bad := 0
var zahl := 0
var anteil := 0
var halten := true
var geburt := {}                ## Loot -> Lage bei der Entstehung: danach treiben und drehen sich die Stuecke
var von := 1

func say(ok: bool, t: String) -> void:
	zahl += 1
	if not ok: bad += 1
	if not ok or OS.get_cmdline_user_args().has("alles"): print("  %s %s" % ["ok    " if ok else "FEHLER", t])

## Fuer die Schnittpruefung bleibt jedes neue Stueck stehen, wo es entsteht, und stoesst an nichts.
func still(l: Loot) -> void:
	geburt[l.get_instance_id()] = l.global_transform
	l.collision_layer = 0
	l.collision_mask = 0
	for k: String in ["linear_x", "linear_y", "linear_z", "angular_x", "angular_y", "angular_z"]: l.set("axis_lock_" + k, true)

func _neu(n: Node) -> void:
	if n is Loot and halten: n.ready.connect(still.bind(n), CONNECT_ONE_SHOT)

func ruhe() -> void:
	var t := Time.get_ticks_msec()
	for k in 6: await physics_frame
	while c.busy() and Time.get_ticks_msec() - t < 40000: await physics_frame
	if c.busy(): say(false, "Rechnung haengt")
	for k in 6: await physics_frame

func _initialize() -> void:
	node_added.connect(_neu)
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	c = m.level.cutter
	var a := OS.get_cmdline_user_args()
	for x in a:
		if x.begins_with("teil="):
			anteil = int(x.substr(5).get_slice("/", 0))
			von = int(x.substr(5).get_slice("/", 1))
	if a.has("paare"): await paare()
	if a.has("kunst"): await kunst()
	if a.has("wand"): await wand()
	if a.has("stoss"): await stoss()
	print("== %s ueberlappung: %d Pruefungen, %d Fehler, laengste Rechnung %d ms" % [m.ort, zahl, bad, c.stats.slowest])
	quit()

func ids() -> Dictionary:
	var d := {}
	for s in c.fixed: d[s.node.get_instance_id()] = true
	for l in Loot.all: d[l.get_instance_id()] = true
	return d

## Durchstoesst eine Kante des einen Netzes das andere?
func steckt(a: Cutter.Solid, b: Cutter.Solid) -> Variant:
	var q := a.box.intersection(b.box)
	if q.size[q.size.min_axis_index()] < 0.02: return null
	var fa := nah(a, q)
	var fb := nah(b, q)
	if fa.size() * fb.size() > 1500000 or fa.is_empty() or fb.is_empty(): return null
	var n := 0
	var sum := Vector3.ZERO
	for t in range(0, fa.size(), 3):
		for i in 3:
			var u := fa[t + i]
			var w := fa[t + (i + 1) % 3]
			for r in range(0, fb.size(), 3):
				var h: Variant = Geometry3D.segment_intersects_triangle(u, w, fb[r], fb[r + 1], fb[r + 2])
				if h != null:
					n += 1
					sum += h
		if n > 24: break
	return sum / n if n > 2 else null

func nah(s: Cutter.Solid, q: AABB) -> PackedVector3Array:
	var f: PackedVector3Array = s.mi.global_transform * s.mi.mesh.get_faces()
	var out := PackedVector3Array()
	for t in range(0, f.size(), 3):
		if q.intersects(AABB(f[t], Vector3.ZERO).expand(f[t + 1]).expand(f[t + 2]).grow(0.001)): out.append_array([f[t], f[t + 1], f[t + 2]])
	return out

func paare() -> void:
	var da := {}
	var liste := []
	var alle := c.fixed.filter(func(s) -> bool: return String(s.node.get_meta("was", "")) != "" and not s.node.has_meta("schale") and s.box.get_longest_axis_size() < 14.0)
	for i in alle.size():
		for k in range(i + 1, alle.size()):
			if not alle[i].box.intersects(alle[k].box): continue
			var namen := [String(alle[i].node.get_meta("was")), String(alle[k].node.get_meta("was"))]
			namen.sort()
			var key := "%s + %s" % namen
			if da.get(key, 0) >= 3: continue # hoechstens drei Versuche, ein echtes Ineinander zu finden
			var ort: Variant = steckt(alle[i], alle[k])
			da[key] = da.get(key, 0) + 1
			if ort != null:
				da[key] = 9
				liste.push_back([key, alle[i], alle[k], ort])
	print("  %d Sortenpaare stecken ineinander" % liste.size())
	for z in liste.size():
		if z % von != anteil: continue
		var q: Array = liste[z]
		if not is_instance_valid(q[1].node) or not is_instance_valid(q[2].node) or not c.fixed.has(q[1]) or not c.fixed.has(q[2]): continue
		var beide: Array[Cutter.Solid] = [q[1], q[2]]
		var n := [Vector3(1, 0.21, 0.13), Vector3(0.17, 1, 0.23), Vector3(0.12, 0.19, 1)][z / von % 3] as Vector3
		await ebene(q[0], beide, q[3], n.normalized())

## Schnitt mit einer ganzen Ebene durch diese Teile
func ebene(name_: String, beide: Array[Cutter.Solid], ort: Vector3, n: Vector3) -> void:
	var vorher := ids()
	var sorten := beide.map(func(s) -> String: return String(s.node.get_meta("was", s.node.id if s.node is Loot else "")))
	var v0 := 0.0
	var f0 := 0.0
	var box := beide[0].mi.global_transform * beide[0].mi.mesh.get_aabb()
	var quer := []
	for s in beide:
		v0 += L.inhalt(s.mi.mesh, s.mi.global_transform)
		f0 += L.flaeche(s.mi.mesh)
		box = box.merge(s.mi.global_transform * s.mi.mesh.get_aabb())
		quer.push_back(beidseits(s.mi, ort, n))
		vorher.erase(s.node.get_instance_id())
	for s in beide:
		if s.node is Loot: still(s.node)
	var u := n.cross(Vector3.UP if absf(n.y) < 0.8 else Vector3.RIGHT).normalized()
	var v := n.cross(u)
	var r := box.size.length() + 0.2
	var schritte := clampi(ceili(r * 2.0 / 0.06), 30, 160)
	for k in schritte + 1:
		var p := ort + v * lerpf(-r, r, float(k) / schritte)
		var alle: Array[Cutter.Solid] = [] # auch Bruchstuecke, die schon waehrend des Schnitts entstanden sind
		for x in c.fixed + c.live.values() + beide:
			if is_instance_valid(x.node) and not x.node.is_queued_for_deletion() and not vorher.has(x.node.get_instance_id()) and not alle.any(func(y) -> bool: return y.node == x.node): alle.push_back(x)
		c.beam_auf(alle, p - u * r, p + u * r, k > 0)
		await physics_frame
	await ruhe()
	var v1 := 0.0
	var f1 := 0.0
	var falsch := []
	var stuecke := 0
	var teile := []
	for s in c.fixed:
		if is_instance_valid(s.node) and not s.node.is_queued_for_deletion() and not vorher.has(s.node.get_instance_id()): teile.push_back([s.mi, String(s.node.get_meta("was", ""))])
	for l: Loot in Loot.all:
		if not vorher.has(l.get_instance_id()):
			teile.push_back([l.mesh_i, l.id])
	for q: Array in teile:
		if not sorten.has(q[1]): continue # hing nur daran
		stuecke += 1
		v1 += L.inhalt(q[0].mesh, q[0].global_transform)
		f1 += L.flaeche(q[0].mesh)
		var d: float = beidseits(q[0], ort, n)
		if d > TOL: falsch.push_back("%s %.2f m, %s" % [q[1], d, rest(q[0], ort, n)])
	var ab := absf(v1 / maxf(v0, 1e-9) - 1.0)
	var inhalt_ok := ab < 0.06 or absf(v1 - v0) < 0.0003 or (f1 > f0 * 0.85 and f1 < f0 * 1.6)
	var noetig: int = 2 + quer.filter(func(x: float) -> bool: return x > 0.05).size()
	say(falsch.is_empty() and inhalt_ok and stuecke >= noetig, "%s: %d Stuecke (noetig %d), Inhalt %.0f %%, Flaeche %.0f %%%s" % [name_, stuecke, noetig, v1 / maxf(v0, 1e-9) * 100, f1 / f0 * 100, ", NICHT GETRENNT: %s" % [falsch] if falsch.size() else ""])
	for l: Loot in Loot.all.duplicate():
		if not vorher.has(l.get_instance_id()): l.queue_free()
	for k in 2: await physics_frame

## Wie weit ragt das Netz auf beide Seiten? 0: liegt auf einer
func beidseits(mi: MeshInstance3D, ort: Vector3, n: Vector3) -> float:
	var hi := 0.0
	var lo := 0.0
	var xf := mi.global_transform
	var l := mi.get_parent() as Loot
	if l and geburt.has(l.get_instance_id()):
		xf = (geburt[l.get_instance_id()] as Transform3D) * Transform3D(Basis.IDENTITY, l.versatz) * mi.transform
	for p in xf * mi.mesh.get_faces():
		hi = maxf(hi, n.dot(p - ort))
		lo = maxf(lo, -n.dot(p - ort))
	return minf(hi, lo)

## Was haengt auf der falschen Seite? Flaeche beider Seiten und Kasten des kleineren Rests
func rest(mi: MeshInstance3D, ort: Vector3, n: Vector3) -> String:
	var xf := mi.global_transform
	var l := mi.get_parent() as Loot
	if l and geburt.has(l.get_instance_id()): xf = (geburt[l.get_instance_id()] as Transform3D) * Transform3D(Basis.IDENTITY, l.versatz) * mi.transform
	var f := xf * mi.mesh.get_faces()
	var a := [0.0, 0.0]
	var b := [[], []]
	for t in range(0, f.size(), 3):
		var s := n.dot((f[t] + f[t + 1] + f[t + 2]) / 3.0 - ort)
		if absf(s) < 0.008: continue
		var i := int(s > 0.0)
		a[i] += (f[t + 1] - f[t]).cross(f[t + 2] - f[t]).length() * 0.5
		b[i].append_array([f[t], f[t + 1], f[t + 2]])
	var k := 0 if a[0] < a[1] else 1
	if b[k].is_empty(): # kein ganzes Stueck, sondern Dreiecke, die ungeteilt ueber den Schnitt ragen
		var z := 0
		var fl := 0.0
		var bsp := []
		for t in range(0, f.size(), 3):
			var x := [n.dot(f[t] - ort), n.dot(f[t + 1] - ort), n.dot(f[t + 2] - ort)]
			if minf(x.max(), -x.min()) > TOL:
				z += 1
				fl += (f[t + 1] - f[t]).cross(f[t + 2] - f[t]).length() * 0.5
				if bsp.size() < 2: bsp.push_back("%s %s %s" % [f[t].snapped(Vector3.ONE * 0.001), f[t + 1].snapped(Vector3.ONE * 0.001), f[t + 2].snapped(Vector3.ONE * 0.001)])
		return "%d ungeteilte Dreiecke, %.5f m2, %s (Ort %s n %s), Netz %d Dreiecke, versatz %s" % [z, fl, bsp, ort.snapped(Vector3.ONE * 0.01), n.snapped(Vector3.ONE * 0.01), f.size() / 3, l.versatz if l else "fest"]
	var q := AABB(b[k][0], Vector3.ZERO)
	for p in b[k]: q = q.expand(p)
	return "Rest %.4f von %.2f m2, Kasten %s bei %s (Ort %s, n %s)" % [a[k], a[0] + a[1], q.size.snapped(Vector3.ONE * 0.01), q.get_center().snapped(Vector3.ONE * 0.01), ort.snapped(Vector3.ONE * 0.01), n.snapped(Vector3.ONE * 0.01)]

func kunst() -> void:
	var o := Vector3(0, 0, 0)
	var faelle := [["tank in frachtcontainer", "tank", "frachtcontainer", Vector3.ZERO, Vector3.ZERO], ["gleiches Teil deckungsgleich", "tank", "tank", Vector3.ZERO, Vector3.ZERO], ["gleiches Teil 1 mm versetzt", "tank", "tank", Vector3(0.001, 0, 0), Vector3.ZERO], ["gleiches Teil verdreht", "tank", "tank", Vector3.ZERO, Vector3(0, 40, 25)],
		["Container halb ineinander", "frachtcontainer", "frachtcontainer", Vector3(0.6, 0.2, 0), Vector3(0, 15, 0)], ["Container buendig", "frachtcontainer", "frachtcontainer", Vector3(0.5, 0, 0), Vector3.ZERO], ["Platte durch Spind", "schwerkraftplatte", "spind", Vector3.ZERO, Vector3(20, 0, 10)], ["Reaktor in Verteiler", "reaktor", "f_verteiler", Vector3(0.2, 0, 0), Vector3(0, 30, 0)], ["Rohr durch Tisch", "rohrbuendel", "tisch", Vector3(0, 0.1, 0), Vector3(0, 70, 0)]]
	m.p.teleport(Vector3(-5, 2.5, 6.5), Basis.IDENTITY)
	var nr := -1
	for f: Array in faelle:
		for n: Vector3 in [Vector3(1, 0, 0), Vector3(0.2, 1, 0.3).normalized(), Vector3(0.6, -0.3, 0.7).normalized()]:
			nr += 1
			if nr % von != anteil: continue
			var beide: Array[Cutter.Solid] = []
			for k in 2:
				var l := Loot.make(f[1 + k], "Probe", 40.0, 5)
				l.is_module = true
				l.position = o + (f[3] as Vector3) * k
				l.rotation_degrees = (f[4] as Vector3) * k
				m.level.add_child(l)
				l.freeze = true
				var s := Cutter.Solid.new()
				s.node = l
				s.mi = l.mesh_i
				s.last_tick = c.tick - 5
				s.size = l.mesh_i.mesh.get_aabb().get_longest_axis_size()
				s.fine = clampf(s.size / 0.14, 24.0, 48.0)
				c.live[l.get_instance_id()] = s
				beide.push_back(s)
			await ebene("%s, Ebene %s" % [f[0], n.snapped(Vector3.ONE * 0.1)], beide, o + (f[3] as Vector3) * 0.5 + n * 0.031, n)

func wand() -> void:
	var orte := [["Rohre in der Wand, Gang B", Vector3(8.6, 1.05, -28.2), Vector3.BACK], ["Rohrbogen in der Wand", Vector3(9.85, 0.85, -28.2), Vector3.BACK], ["Steigstueck in Gang A", Vector3(-1.2, 0.75, -14.9), Vector3.RIGHT], ["Rohrschott", Vector3(-1.0, 0.6, -24.4), Vector3.BACK], ["Durchfuehrung am Verteiler", Vector3(2.4, 0.4, -8.0), Vector3.BACK]]
	for z in orte.size():
		if z % von != anteil: continue
		var q: Array = orte[z]
		var o: Vector3 = q[1]
		var n: Vector3 = q[2]
		var u := Vector3.UP.cross(n)
		var auge := o + n * 1.4
		var r := 0.42
		var vorher := ids()
		var l0: int = c.stats.holes
		for k in 66:
			var at := o + (u * cos(TAU * k / 62.0) + Vector3.UP * sin(TAU * k / 62.0)) * r
			c.beam(auge, at + (at - auge).normalized() * 0.9, k > 0, null, 1 / 60.0)
			await physics_frame
		await ruhe()
		var falsch := []
		for s in c.fixed:
			if not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or String(s.node.get_meta("was", "")) == "" or s.node.has_meta("schale"): continue
			if s.box.get_center().distance_to(o) > 4.0: continue
			var drin := 0.0
			var aus := 0.0
			for p in s.mi.global_transform * s.mi.mesh.get_faces():
				var t := (p - auge).dot(-n)
				if t < 0.4 or t > 2.0: continue
				var x := auge + (p - auge) * (1.4 / t) - o
				var w := (r - Vector2(x.dot(u), x.y).length()) * t / 1.4
				drin = maxf(drin, w)
				aus = maxf(aus, -w)
			if minf(drin, aus) > TOL: falsch.push_back("%s %.2f m" % [s.node.get_meta("was"), minf(drin, aus)])
		say(falsch.is_empty() and c.stats.holes > l0, "%s: %d Loecher, %d neue Stuecke%s" % [q[0], c.stats.holes - l0, Loot.all.filter(func(l) -> bool: return not vorher.has(l.get_instance_id())).size(), ", NICHT GETRENNT: %s" % [falsch] if falsch.size() else ""])

## Zwei verkeilte Teile durchschneiden und laufen lassen: fliegt etwas davon?
func stoss() -> void:
	halten = false
	m.p.teleport(Vector3(-5, 2.5, 6.5), Basis.IDENTITY)
	for f: Array in [["tank", "frachtcontainer"], ["tank", "tank"], ["frachtcontainer", "frachtcontainer"], ["spind", "reaktor"], ["tisch", "rohrbuendel"]]:
		var vorher := ids()
		var beide: Array[Cutter.Solid] = []
		for k in 2:
			var l := Loot.make(f[k], "Probe", 40.0, 5)
			l.is_module = true
			l.position = Vector3(0.25 * k, 0, 1)
			l.rotation_degrees = Vector3(0, 35 * k, 0)
			m.level.add_child(l)
			l.freeze = true
			var s := Cutter.Solid.new()
			s.node = l
			s.mi = l.mesh_i
			s.last_tick = c.tick - 5
			s.size = l.mesh_i.mesh.get_aabb().get_longest_axis_size()
			s.fine = 24.0
			c.live[l.get_instance_id()] = s
			beide.push_back(s)
		for k in 61:
			var p := Vector3(0.1, lerpf(-2.0, 2.0, k / 60.0), 1)
			c.beam_auf(beide, p + Vector3(0, 0, 3), p - Vector3(0, 0, 3), k > 0)
			await physics_frame
		var schnell := 0.0
		for k in 240:
			await physics_frame
			OS.delay_msec(4)
			for l: Loot in Loot.all:
				if not vorher.has(l.get_instance_id()): schnell = maxf(schnell, l.linear_velocity.length())
		say(schnell < 3.0, "%s in %s: nach dem Schnitt hoechstens %.1f m/s" % [f[0], f[1], schnell])
		for l: Loot in Loot.all.duplicate():
			if not vorher.has(l.get_instance_id()): l.queue_free()
		await physics_frame

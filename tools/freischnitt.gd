extends SceneTree
## Freies Schneiden mit dem echten Marder rund um Luken und Tueren.
##   godot --headless --fixed-fps 60 --path . -s tools/freischnitt.gd -- [teil=0/3] [versatz=1] [name]
## Geprueft: kein Bruchstueck groesser als sein Teil, nichts schwebt ohne Halt, keine unsichtbare Wand, nichts rast davon.
var m
var c: Cutter
var bad := 0

func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])

func ruhe() -> void:
	var t := Time.get_ticks_msec()
	for k in 12: await physics_frame
	while c.busy() and Time.get_ticks_msec() - t < 25000: await physics_frame
	for k in 40: await physics_frame

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)
	for k in 30: await physics_frame
	c = m.level.cutter
	var teil := 0
	var von := 1
	var nur := ""
	var versatz := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("teil="):
			teil = int(a.substr(5).get_slice("/", 0))
			von = int(a.substr(5).get_slice("/", 1))
		elif a.begins_with("versatz="): versatz = int(a.substr(8)) # 0 bis 3: zusammen jede Art an jeder Luke
		else: nur = a
	var orte := []
	for q: Array in m.level.plan.d.luken:
		var g := Vector3(q[4] - q[1], q[5] - q[2], q[6] - q[3])
		var n := Vector3.ZERO
		n[g.min_axis_index()] = {"unten": 1.0, "oben": -1.0, "backbord": 1.0, "steuerbord": -1.0, "heck": -1.0, "bug": 1.0}[q[7]]
		orte.push_back([q[0], (Vector3(q[1], q[2], q[3]) + Vector3(q[4], q[5], q[6])) * 0.5 + n * 0.16, n])
	orte.append_array([["rosttuer", Vector3(0, 0, -8.05), Vector3.BACK], ["luke1", Vector3(22, 1.6, -31), Vector3.DOWN], ["luke2", Vector3(6, 11.45, -31), Vector3.LEFT], ["luke3", Vector3(4, 3.5, -5), Vector3.DOWN], ["luke4", Vector3(-1.98, 10.95, -21), Vector3.FORWARD]])
	# Name, Radius, eckig, Mitte versetzt
	var arten := [["im Rahmen", 0.34, false, 0.0], ["um den Rahmen", 0.8, false, 0.0], ["eckig um den Rahmen", 0.74, true, 0.0], ["halb daneben", 0.5, false, 0.6]]
	var nr := -1
	for k in orte.size():
		for i in arten.size():
			if (k + i + versatz) % arten.size() != 0 and nur == "": continue # an jeder Luke eine andere Art, damit sie heil beginnt
			if nur != "" and not nur.begins_with(orte[k][0]): continue
			if nur != "" and nur.contains(",") and int(nur.get_slice(",", 1)) != i: continue
			nr += 1
			if nr % von == teil: await fall(orte[k], arten[i])
			break
	print("== freischnitt: %d Fehler" % bad)
	quit()

func fall(ort: Array, art: Array) -> void:
	var n: Vector3 = ort[2]
	var hoch := Vector3.UP if absf(n.y) < 0.5 else Vector3.FORWARD
	var u := hoch.cross(n).normalized()
	var v := n.cross(u)
	var mitte: Vector3 = ort[1] + u * float(art[3])
	var platz := mitte + n * 1.45
	var groesse := {} # Teil -> laengste Abmessung, solange es heil ist
	var da := {}
	for s in c.fixed:
		var w := String(s.node.get_meta("was", ""))
		if w != "": groesse[w] = maxf(groesse.get(w, 0.0), s.box.size.length())
		da[s.node.get_instance_id()] = true
	for l in Loot.all:
		groesse[l.id] = maxf(groesse.get(l.id, 0.0), l.mesh_i.mesh.get_aabb().size.length())
		da[l.get_instance_id()] = true
	m.p.teleport(platz, _blick(-n, hoch))
	m.cam.rot = _blick(-n, hoch)
	m.tool.pick(CutTool.FREE)
	m.p.beam_depth = 0.5
	m.p.brake = true
	var r: float = art[1]
	var linie := []
	for k in 256:
		var t := k / 245.0
		if art[2]:
			var e := [u + v, v - u, -u - v, u - v, u + v, v - u]
			linie.push_back(mitte + (e[int(t * 4.0)] as Vector3).lerp(e[int(t * 4.0) + 1], fposmod(t * 4.0, 1.0)) * r)
		else: linie.push_back(mitte + (u * cos(t * TAU) + v * sin(t * TAU)) * r)
	for k in 45:
		m.cam.rot = _blick((linie[0] as Vector3) - m.cam.global_position, hoch)
		await physics_frame
	for at: Vector3 in linie:
		m.cam.rot = _blick(at - m.cam.global_position, hoch)
		m.p.cutting = true
		await physics_frame
		OS.delay_msec(5)
	m.p.cutting = false
	await ruhe()
	var name_ := "%s, %s" % [ort[0], art[0]]
	var zahl := {}
	var zu_gross := []
	var wild := 0
	for l: Loot in Loot.all:
		if da.has(l.get_instance_id()): continue
		zahl[l.title] = zahl.get(l.title, 0) + 1
		if groesse.has(l.id) and l.mesh_i.mesh.get_aabb().size.length() > groesse[l.id] * 1.03 + 0.03: zu_gross.push_back(l.title)
		if not l.global_position.is_finite() or l.linear_velocity.length() > 4.0: wild += 1
	var ganze := {} # gleiche grosse Bruchstuecke desselben Teils: genau so sah der Fehler an der Wartungsluke aus
	for l: Loot in Loot.all:
		if da.has(l.get_instance_id()) or not groesse.has(l.id) or l.id == "wandplatte": continue
		if l.mesh_i.mesh.get_aabb().size.length() > groesse[l.id] * 0.95: ganze[l.id] = ganze.get(l.id, 0) + 1
	var mehrfach := ganze.keys().filter(func(w: String) -> bool: return ganze[w] > 1 and not w in ["griffstange", "stecker", "wr_durchfuehrung"])
	var weg: float = m.p.com.distance_to(platz)
	say(zu_gross.is_empty() and wild == 0 and mehrfach.is_empty(), "%s: frei %s%s%s%s" % [name_, zahl, ", ZU GROSS %s" % [zu_gross] if zu_gross.size() else "", ", MEHRFACH %s" % [mehrfach] if mehrfach.size() else "", ", %d rasen" % wild if wild else ""] + (", Marder %.2f m abgetrieben" % weg if weg > 0.5 else ""))
	# Haelt alles, was noch haengt, auch irgendwo?
	var lose := []
	for s in c.fixed:
		if not is_instance_valid(s.node) or not s.node is CollisionObject3D or s.box.get_center().distance_to(mitte) > 2.2 or s.node.has_meta("schale"): continue
		if da.has(s.node.get_instance_id()): continue
		var q := PhysicsShapeQueryParameters3D.new()
		var b := BoxShape3D.new()
		b.size = s.box.size + Vector3.ONE * 0.06
		q.shape = b
		q.transform.origin = s.box.get_center()
		q.collision_mask = 1
		q.exclude = [(s.node as CollisionObject3D).get_rid()]
		if m.get_world_3d().direct_space_state.intersect_shape(q, 2).is_empty(): lose.push_back("%s %s" % [s.node.get_meta("was", s.node.name), s.box.size.snapped(Vector3.ONE * 0.01)])
	if lose.size(): say(false, "%s: haengt ohne Halt in der Luft: %s" % [name_, lose])
	# Unsichtbare Wand: Kollision, wo das Netz der Wand ein Loch hat
	for l: Loot in Loot.all.duplicate():
		if not da.has(l.get_instance_id()): l.queue_free()
	for k in 3: await physics_frame
	for w: Wall in _netze: _netze[w].queue_free()
	_netze.clear()
	for w: Wall in m.level.walls:
		var l := w.inv * mitte
		if absf(l.z) < 1.2 and w.rects.any(func(q: Rect2) -> bool: return q.grow(1.0).has_point(Vector2(l.x, l.y))): _netz_dazu(w)
	for k in 2: await physics_frame
	var geister := 0
	var strahlen := 0
	var wo := {}
	for i in 15:
		for k in 15:
			var at := mitte + (u * (i - 7) + v * (k - 7)) / 7.0 * r * 0.9
			var h := _ray(platz, at + (at - platz).normalized() * 0.6)
			if h.is_empty(): continue
			var w := CutTool._wand(h, m.level.walls)
			if w == null: continue
			var im := w.inv * (h.position as Vector3)
			if not w.rects.any(func(q: Rect2) -> bool: return q.grow(-0.03).has_point(Vector2(im.x, im.y))): continue # Fuge am Rand
			strahlen += 1
			if not _netz_trifft(w, platz, h.position):
				geister += 1
				wo[w] = wo.get(w, []) + [(h.position as Vector3).snapped(Vector3.ONE * 0.01)]
	say(geister <= strahlen * 0.04 + 1, "%s: Wand und Kollision stimmen an %d von %d Stellen" % [name_, strahlen - geister, strahlen] + str(wo.keys().map(func(w: Wall) -> String: return " | %s %s: %d, etwa %s, Loecher %d, Kerne %d" % [w.cell, w.xf.basis.z.snapped(Vector3.ONE * 0.1), wo[w].size(), wo[w][wo[w].size() / 2], w.holes.size(), w.kerne.size()]))) if geister > strahlen * 0.04 + 1 else null

func _blick(d: Vector3, hoch: Vector3) -> Basis:
	return Basis.looking_at(d.normalized(), hoch if absf(d.normalized().dot(hoch)) < 0.97 else Vector3.RIGHT)

func _ray(a: Vector3, b: Vector3) -> Dictionary:
	return m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1, [m.p.chest.get_rid(), m.p.pelvis.get_rid()]))

var _netze := {}

## Ist dort auch sichtbar Wand? Das Netz kommt dafuer als eigener Koerper auf eine sonst leere Ebene.
func _netz_trifft(w: Wall, a: Vector3, b: Vector3) -> bool:
	return m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b + (b - a).normalized() * 0.35, 1 << 20)).size() > 0

func _netz_dazu(w: Wall) -> void:
	if _netze.has(w): return
	var k := StaticBody3D.new()
	k.collision_layer = 1 << 20
	k.collision_mask = 0
	var f := CollisionShape3D.new()
	f.shape = Slicer.exact(w.mi.mesh.get_faces())
	k.add_child(f)
	m.add_child(k)
	k.global_transform = w.mi.global_transform
	_netze[w] = k

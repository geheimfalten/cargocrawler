extends SceneTree
## Schnitte im echten Spiel mit festem Strahl: -s tools/cutplay.gd -- systeme|waende|rest [bild]
## Jeder Fall: Ziel, Strahlen aus frei gewaehlter Richtung ziehen, dann Ergebnis pruefen.
var m: Node
var mode := ""
var t := 0
var i := -1
var job := {}
var phase := 0
var n0 := {}
var bad := 0
var wait := 0
var worst := 0.0
var clock := 0
var ende := 0
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	mode = OS.get_cmdline_user_args()[0]
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)

func find(id: String) -> Loot:
	for l in Loot.all:
		if l.id == id and not l.piece and l.get_parent() == m.level: return l
	return null

func cases() -> Array:
	var out := []
	if mode == "systeme":
		for id: String in ["tank", "batteriekern", "reaktor", "cockpit", "schubduese", "navcomputer", "schwerkraftplatte"]:
			for ang: float in [0.0, 37.0]: out.push_back({"loot": id, "ang": ang})
	elif mode == "waende":
		for q: Array in [["hangar", 1], ["gang_a", 0], ["crew", 1], ["reaktor", 2], ["kasten_0", 0], ["s1b", 1], ["gang_b", 2]]:
			for sh: String in ["kreis", "dreieck"]: out.push_back({"wall": q[0], "axis": q[1], "form": sh})
	elif mode == "trakt":
		for q: Array in [["trakt_c7", 0], ["trakt_c3", 1], ["b_kueche", 1], ["b_k4", 2]]:
			for sh: String in ["kreis", "dreieck"]: out.push_back({"wall": q[0], "axis": q[1], "form": sh})
		for w: String in ["k_bett", "k_hochbett", "g_kuechenzeile", "g_rundtisch", "g_funkgestell", "c_strebe", "dock_balg", "dock_tankrahmen", "c_erker"]: out.push_back({"was": w, "ang": 23.0})
		for id: String in ["dock_kapsel"]: out.push_back({"loot": id, "ang": 40.0})
	else:
		for w: String in ["frachtcontainer", "koje", "spind", "rohrbuendel", "lampe_lang", "regal", "radiator", "bruecke", "wr_kupplung", "ct_container_rot", "wr_wassertank", "f_reaktorpult"]: out.push_back({"was": w, "ang": 23.0})
		for id: String in ["rosttuer", "j_kaffeebecher", "j_ventil", "j_huellenplatte", "brocken_1", "truemmer_2"]: out.push_back({"loot": id, "ang": 61.0})
		out.push_back({"asteroid": true, "ang": 10.0})
	return out

var list := []

## Ebener Schnitt durch ein Objekt: Strahl quer zur Laengsachse, um ang gekippt.
func plane_cut(box: AABB, xf: Transform3D, ang: float) -> Array:
	var c := xf * box.get_center()
	var ax := (xf.basis * box.get_longest_axis()).normalized()
	var b := MeshKit.basis_y(ax)
	var dir := (b.x + ax * tan(deg_to_rad(ang)) * 0.6).normalized()
	var r := (xf.basis * box.size).length() * 0.62
	var out := []
	var k := 26
	for j in k + 1:
		var o := c + b.z * lerpf(-r, r, float(j) / k)
		out.push_back([o - dir * r, o + dir * r])
	return out

func _most(w: Wall) -> float:
	var a := 0.0
	for r in w.rects: a = maxf(a, r.get_area())
	return a

func start() -> bool:
	i += 1
	if i >= list.size(): return false
	var c: Dictionary = list[i]
	phase = 0
	wait = 0
	worst = 0
	job = {"beams": [], "name": str(c)}
	if c.has("loot"):
		var l := find(c.loot)
		if l == null:
			for x in Loot.all:
				if x.id == c.loot: l = x
		if l == null: return start()
		job.name = "%s %.0f Grad" % [c.loot, c.ang]
		job.l = l
		job.xf = l.global_transform
		l.linear_velocity = Vector3.ZERO
		l.angular_velocity = Vector3.ZERO
		job.kg = 0.0
		for x in Loot.all:
			if x.id == c.loot: job.kg += x.kg
		job.p = l.linear_velocity * l.mass
		job.beams = plane_cut(l.mesh_i.mesh.get_aabb(), l.mesh_i.global_transform, c.ang)
		n0 = {"kg": 0.0, "ids": Loot.all.map(func(x: Loot) -> int: return x.get_instance_id())}
	elif c.has("was") or c.has("asteroid"):
		var s = null
		for q in m.level.cutter.fixed:
			if (c.has("was") and q.node.get_meta("was", "") == c.was) or (c.has("asteroid") and q.size > 7.0 and not q.node.has_meta("was") and q.node is StaticBody3D): s = q
		if s == null:
			print("  fehlt: ", c)
			return start()
		job.name = "%s" % (c.was if c.has("was") else "asteroid, Ecke")
		job.beams = plane_cut(s.mi.mesh.get_aabb(), s.mi.global_transform, c.ang)
		n0 = {"ids": Loot.all.map(func(x: Loot) -> int: return x.get_instance_id()), "fixed": m.level.cutter.fixed.size()}
	else:
		for w in m.level.walls:
			if w.cell == c.wall and absf(w.frame.basis.z[c.axis]) > 0.9 and w.holes.size() < 2 and (mode != "trakt" or not job.has("w") or _most(w) >= _most(job.w)): job.w = w
		var w: Wall = job.w
		var r: Rect2 = w.rects[0]
		for q in w.rects:
			if q.get_area() > r.get_area(): r = q
		var rad := minf(r.size.x, r.size.y) * 0.28
		rad = minf(rad, 0.9)
		var o := r.get_center() + Vector2(r.size.x * (0.22 if c.form == "kreis" else -0.22), 0)
		var pts := []
		if c.form == "kreis":
			for k in 65: pts.push_back(o + Vector2.from_angle(TAU * k / 62.0) * rad)
		else:
			var e := [o + Vector2(-rad, -rad * 0.7), o + Vector2(rad, -rad * 0.4), o + Vector2(-rad * 0.2, rad)]
			for k in 3:
				for j in 16: pts.push_back((e[k] as Vector2).lerp(e[(k + 1) % 3], j / 16.0))
			for j in 3: pts.push_back((e[0] as Vector2).lerp(e[1], j / 16.0))
		var eye := w.frame * Vector3(o.x + 0.5, o.y + 0.3, 1.0)
		for q: Vector2 in pts:
			var at := w.frame * Vector3(q.x, q.y, 0)
			var d := (at - eye).normalized()
			job.beams.push_back([eye, at + d * 0.5])
		job.name = "%s %s" % [c.wall, c.form]
		job.holes = w.holes.size()
		job.probe = [w.frame * Vector3(o.x + 0.15, o.y + 0.09, 0.3), w.frame * Vector3(o.x - 0.11, o.y - 0.066, -0.22)] # in Schnittrichtung: schraeg geschnitten ist das Loch schraeg
		n0 = {"ids": Loot.all.map(func(x: Loot) -> int: return x.get_instance_id())}
	return true

func _physics_process(dt: float) -> bool:
	if ende > 0:
		ende -= 1
		return ende == 0
	if m == null or m.hud == null: return false
	t += 1
	if t < 5: return false
	if t == 5:
		list = cases()
		if mode == "leer": return true
		if mode == "eins": list = [{"loot": "batteriekern", "ang": 0.0}]
		if mode == "einwand": list = [{"wall": "crew", "axis": 1, "form": "kreis"}]
		start()
		clock = Time.get_ticks_usec()
		return false
	var now := Time.get_ticks_usec()
	worst = maxf(worst, (now - clock) / 1000.0)
	clock = now
	if phase < job.beams.size():
		if job.has("xf") and is_instance_valid(job.l) and not job.l.freeze and phase < 24:
			job.l.global_transform = job.xf
			job.l.linear_velocity = Vector3.ZERO
			job.l.angular_velocity = Vector3.ZERO
		var b: Array = job.beams[phase]
		m.level.cutter.beam(b[0], b[1], phase > 0, null, dt)
		phase += 1
		return false
	wait += 1
	OS.delay_msec(4)
	if wait > (3500 if m.level.cutter.threads == false else 700):
		var c = m.level.cutter
		for q in c.fixed + c.live.values():
			if q.task >= 0 or q.fresh.size(): print("  offen: ", q.node, " fest ", q.fixed, " fresh ", q.fresh.size(), " wedges ", q.wedges.size(), " last ", q.last_tick, " tick ", c.tick, " task ", q.task, " size ", q.size)
		print("ABBRUCH bei ", job.name)
		return true
	if wait < 12 or m.level.cutter.busy() or wait < 25: return false
	var fresh := []
	for l in Loot.all:
		if not n0.ids.has(l.get_instance_id()): fresh.push_back(l)
	var ok := true
	var text := ""
	if job.has("w"):
		var q := PhysicsRayQueryParameters3D.create(job.probe[0], job.probe[1], 1)
		var h := root.get_world_3d().direct_space_state.intersect_ray(q)
		ok = job.w.holes.size() == job.holes + 1 and fresh.size() > 0 and (h.is_empty() or (mode == "trakt" and h.collider != job.w.body)) # hinter der Aussenhaut steht die Innenwand
		text = "Loch %s, Durchgang %s, Platte %s kg, %d Teile frei" % [job.w.holes.size() > job.holes, "frei" if h.is_empty() else "VERSPERRT durch %s bei %s" % [h.collider.get_meta("was", h.collider.name), (h.position as Vector3).snapped(Vector3.ONE * 0.01)], str(snappedf(fresh[0].kg, 0.1)) if fresh.size() else "-", fresh.size()]
	elif job.has("l"):
		var kg := 0.0
		for x in Loot.all:
			if x.id == list[i].loot: kg += x.kg
		var fastest := 0.0
		for l in fresh:
			fastest = maxf(fastest, l.linear_velocity.length())
		ok = fresh.size() >= 1 and absf(kg / job.kg - 1.0) < 0.06 and fastest < 6.0
		text = "%d neue Teile, Masse %.1f von %.1f kg, schnellstes %.2f m/s" % [fresh.size(), kg, job.kg, fastest]
	else:
		ok = fresh.size() >= 1 or m.level.cutter.fixed.size() > n0.fixed
		text = "%d frei, %+d fest" % [fresh.size(), m.level.cutter.fixed.size() - n0.fixed]
	if not ok: bad += 1
	print("  %s %s: %s | Ruckler %.0f ms" % ["ok    " if ok else "FEHLER", job.name, text, worst])
	if not start():
		print("== %s: %d Faelle, %d Fehler | laengste Hintergrundrechnung %d ms" % [mode, list.size(), bad, m.level.cutter.stats.slowest])
		print("   langsamster: ", m.level.cutter.stats.get("detail", ""))
		var how := OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else ""
		if how == "frei":
			m.free()
			m = null
			ende = 12
			return false
		return true
	return false

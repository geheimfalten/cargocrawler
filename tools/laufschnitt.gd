extends SceneTree
## Schwert im Laufen: der Marder laeuft den Gang entlang, zeichnet dabei einen Hieb und laesst los.
##   godot --headless --fixed-fps 60 --path . -s tools/laufschnitt.gd
## Gemessen: Tempo vorher, beim Zeichnen, beim Hieb. Wie weit liegt der gezeichnete Strich neben dem, was das Fadenkreuz ueberfuhr,
## und der Schnitt neben dem Strich? Geht der Hieb zu Ende, und ist das Ziel zerteilt?
var m
var bad := 0

func _initialize() -> void:
	for q: Array in [
			# Name, Tempo (Umschalt), Bewegung, Ziel: Wand oder schwebende Teile
			["Stand, Wand", false, Vector3.ZERO, "wand"], ["Laufen, Wand", false, Vector3(0, 0, -1), "wand"], ["Sprint, Wand", true, Vector3(0, 0, -1), "wand"],
			["Laufen seitlich vorbei, Wand", false, Vector3(1, 0, 0), "seite"],
			["Stand, zwei schwebende Teile", false, Vector3.ZERO, "lose"],
			["Laufen, zwei schwebende Teile", false, Vector3(0, 0, -1), "lose"], ["Sprint, zwei schwebende Teile", true, Vector3(0, 0, -1), "lose"]]:
		await fall(q)
	print("== laufschnitt: %d Fehler" % bad)
	quit()

func fall(q: Array) -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	var c: Cutter = m.level.cutter
	var t: CutTool = m.tool
	var start := Vector3(0, 0, -15.0)
	var vorn := Vector3.FORWARD
	if q[3] == "seite": vorn = Vector3.LEFT
	m.p.teleport(start, Basis.looking_at(vorn))
	m.cam.rot = Basis.looking_at(vorn)
	t.pick(CutTool.SWORD)
	m.p.beam_depth = 1.0
	for k in 20: await physics_frame
	m.p.move = q[2]
	m.p.sprint = q[1]
	for k in 40: await physics_frame
	var v0: float = m.p.vel.length()
	var ziele: Array[Loot] = []
	# erst 20 Ticks zielen, dann 18 ziehen: so weit ist er beim Loslassen
	var dann: Vector3 = m.p.com + m.p.vel * (38.0 / 60.0) * 1.25
	var ab := dann + vorn * 1.7
	if q[3] == "lose":
		for x: float in [-0.35, 0.35]:
			var l := Loot.make("schaltkasten", "Probe", 20.0, 5)
			l.is_module = true
			l.position = ab + Vector3(x, 0, 0 if x < 0 else -0.35)
			m.level.add_child(l)
			l.linear_velocity = Vector3(0, 0.05 * signf(x), 0)
			ziele.push_back(l)
	# Der Blick wandert von einem Punkt zum andern, wie mit der Maus nachgefuehrt
	var pa: Vector3 = dann + Vector3(-1.5, 0.45, -1.7)
	var pb: Vector3 = dann + Vector3(-1.5, -0.45, -2.2)
	if q[3] == "seite":
		pa = dann + Vector3(-1.5, 0.4, -0.9)
		pb = dann + Vector3(-1.5, -0.4, -0.3)
	elif q[3] == "lose":
		pa = ab + Vector3(-0.85, 0.12, 0.12)
		pb = ab + Vector3(0.85, -0.08, 0.12)
	var blick := func(u: float) -> void: m.cam.rot = Basis.looking_at(pa.lerp(pb, u) - m.cam.global_position)
	for k in 20:
		blick.call(0.0)
		await physics_frame
	var anfang := Vector3.INF
	var schluss := Vector3.INF
	m.cut_down = true
	var n := 18
	var com0: Vector3 = m.p.com
	for k in n:
		blick.call(float(k) / (n - 1))
		await physics_frame
		if k == 0: anfang = m.p.aim_point
		schluss = m.p.aim_point
	var v1: float = m.p.vel.length()
	var weg0: float = m.p.com.distance_to(com0)
	m.cut_down = false
	await physics_frame
	var los := t.running
	if ziele.size() and los:
		print("     getroffen beim Loslassen: ", t._wer.map(func(x: Variant) -> String: return x.title if x is Loot else (str(x.name) if x else "-")), " Lage der Teile ", ziele.map(func(l: Loot) -> String: return "%s v %.1f" % [(l.global_position - m.p.com).snapped(Vector3.ONE * 0.01), l.linear_velocity.length()]), " Ende ", (t._ende[0] - m.p.com).snapped(Vector3.ONE * 0.01), (t._ende[-1] - m.p.com).snapped(Vector3.ONE * 0.01), " Auge ", (t._von[0] - m.p.com).snapped(Vector3.ONE * 0.01), " Mass ", ziele[0].mesh_i.mesh.get_aabb().size)
	var strich := [] # Punkte auf der Zeichenebene
	var neben := 0.0
	var k_ende := 0
	if los: # derselbe Blick auf dasselbe Teil: wo trifft der Schnitt, wo stand das Fadenkreuz?
		var o: Vector3 = m.cam.global_position
		var drauf := []
		for k in t._ebene.size():
			var h: Dictionary = t._ray(o, (t._ebene[k] - o).normalized(), 9.0)
			if h.size() and h.get("collider") == t._wer[k]: drauf.push_back(snappedf((h.position as Vector3).distance_to(t._flaeche[k]), 0.01))
		print("     Schnitt neben der sichtbaren Linie, je Punkt in m: ", drauf)
	var com1: Vector3 = m.p.com
	var punkte := t._ebene.size()
	if los:
		strich = [t._ebene[0], t._ebene[punkte - 1]]
		while t.running:
			k_ende = t._k
			await physics_frame
			if m.p.beam_on and k_ende > 0 and t.running: # der sichtbare Strahl
				var x: Vector3 = Geometry3D.get_closest_point_to_segment(m.p.aim_point, m.p.beam_from, m.p.beam_to)
				neben = maxf(neben, x.distance_to(m.p.aim_point))
	var v2: float = m.p.vel.length()
	var weg1: float = m.p.com.distance_to(com1)
	for k in 10: await physics_frame
	var t0 := Time.get_ticks_msec()
	while c.busy() and Time.get_ticks_msec() - t0 < 20000: await physics_frame
	for k in 10: await physics_frame
	for l in ziele:
		var so: Cutter.Solid = c.live.get(l.get_instance_id()) if is_instance_valid(l) else null
		print("     Teil: Anteil %.2f, haelt %.2f, Keile %s" % [l.share if is_instance_valid(l) else -1.0, l.hold if is_instance_valid(l) else -1.0, [so.wedges.size(), so.klein.size(), so.fresh.size()] if so else "keine"])
	var teile := c.stats.pieces as int
	var schlitze := 0
	for w: Wall in c.hot_walls: schlitze += w.blobs.size()
	var zerteilt := ziele.filter(func(l: Loot) -> bool: return is_instance_valid(l) and l.share < 0.97).size()
	var fertig := los and k_ende >= punkte - 1
	var gut: bool = fertig and (zerteilt == 2 if q[3] == "lose" else schlitze > 0 or teile > 0)
	if not gut: bad += 1
	print("  %s %s: Tempo %.1f, beim Loslassen %.1f, am Ende %.1f m/s | Weg beim Zeichnen %.2f, beim Hieb %.2f m | los %s '%s', gefahren %d von %d | Strich %.2f m, gezielt %.2f m, Anfang %.2f / Ende %.2f m neben dem Fadenkreuz | Strahl bis %.2f m neben dem Strich | Schlitze %d, Stuecke %d, zerteilt %d | zu weit %s" % ["ok    " if gut else "FEHLER", q[0], v0, v1, v2, weg0, weg1, los, t.note, k_ende + 1, punkte, (strich[0] as Vector3).distance_to(strich[1]) if los else 0.0, anfang.distance_to(schluss), (strich[0] as Vector3).distance_to(anfang) if los else -1.0, (strich[1] as Vector3).distance_to(schluss) if los else -1.0, neben, schlitze, teile, zerteilt, t.too_far])
	m.queue_free()
	for k in 5: await physics_frame

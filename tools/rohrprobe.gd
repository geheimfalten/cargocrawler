extends SceneTree
## Endet ein Rohr im Nichts? Prueft jedes Ende von Bordnetz-Leitungen und Rohrbuendeln: dort muss ein Anschluss sein,
## also ein Geraet, ein weiteres Rohr oder eine Durchfuehrung.
##   godot --headless --fixed-fps 60 --path . -s tools/rohrprobe.gd -- [ort=NAME] [alles]
const BRUECKEN := preload("res://models/rohrbruecken.gd")
const NAH := 0.06        ## so weit darf ein Buendel vom naechsten Stueck weg sein
const STUTZEN := 0.2     ## Bordnetz: runde Tanks und Stutzen beginnen etwas hinter dem Rohrende
var bad := 0

func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 20: await physics_frame
	var lv = m.level
	var alles := OS.get_cmdline_user_args().has("alles")
	var enden := []                 # [Name, Ort, Richtung nach aussen, Radius, Knoten]
	for s in lv.netz.straenge:
		for k in s.wege.size():
			var a: Vector3 = s.wege[k][0]
			var b: Vector3 = s.wege[k][1]
			if k > 0 and (s.wege[k - 1][1] as Vector3).distance_to(a) > 0.02:
				melde(false, "%s %s: Luecke von %.2f m im Weg bei %s" % [s.medium, s.b, (s.wege[k - 1][1] as Vector3).distance_to(a), a])
			if k == 0: enden.push_back(["%s %s Anfang" % [s.medium, s.b], a, (a - b).normalized(), s.r, s.teile])
			if k == s.wege.size() - 1: enden.push_back(["%s %s Ende" % [s.medium, s.b], b, (b - a).normalized(), s.r, s.teile])
	for n in lv.get_children():
		if not String(n.get_meta("was", "")).begins_with("rohr") or String(n.get_meta("was", "")) == "rohrfeld": continue
		for e: Array in BRUECKEN.enden(String(n.get_meta("was"))):
			enden.push_back(["%s bei %s" % [n.get_meta("was"), n.position.snapped(Vector3.ONE * 0.01)], n.transform * (e[0] as Vector3), n.basis * (e[1] as Vector3), 0.05, [n]])
	for e: Array in enden:
		var was := beruehrt(lv, e)
		melde(was != "", "%-34s %s  %s" % [e[0], (e[1] as Vector3).snapped(Vector3.ONE * 0.01), was if was != "" else "ENDET IM NICHTS, naechstes Teil: " + naechstes(lv, e)], alles)
	print("== %s: %d Rohrenden, %d ohne Anschluss" % [m.ort, enden.size(), bad])
	quit()

func melde(ok: bool, t: String, alles := false) -> void:
	if not ok: bad += 1
	if not ok or alles: print("  %s %s" % ["ok    " if ok else "FEHLER", t])

## Was liegt am Rohrende an? Kleine Kugel am Ende, eigene Stuecke zaehlen nicht.
func beruehrt(lv, e: Array) -> String:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = float(e[3]) + (NAH if String(e[0]).begins_with("rohr") else STUTZEN)
	q.shape = s
	q.transform.origin = (e[1] as Vector3) + (e[2] as Vector3) * NAH
	q.collision_mask = 3
	var ex: Array[RID] = []
	for n in e[4]:
		if is_instance_valid(n) and n is CollisionObject3D: ex.push_back(n.get_rid())
	q.exclude = ex
	var treffer := []
	for h in lv.get_world_3d().direct_space_state.intersect_shape(q, 40): treffer.push_back(h.collider)
	# steckt das Rohr schon im Geraet, liegt am Ende selbst nichts an: dann kreuzt es vorher dessen Oberflaeche
	var strahl := PhysicsRayQueryParameters3D.create((e[1] as Vector3) - (e[2] as Vector3) * 0.9, (e[1] as Vector3) + (e[2] as Vector3) * 0.12, 3)
	for k in 6:
		strahl.exclude = ex
		var h := lv.get_world_3d().direct_space_state.intersect_ray(strahl) as Dictionary
		if h.is_empty(): break
		ex.push_back(h.rid)
		if String(h.collider.get_meta("was", "")) != "": treffer.push_back(h.collider)
	for c in treffer:
		var w := String(c.get_meta("was", c.id if c is Loot else ""))
		if String(e[0]).begins_with("rohr"): # ein Buendel braucht ein weiteres Stueck genau gegenueber
			if w.begins_with("rohr"): return w
		elif w.begins_with("leitung"): # nur dasselbe Medium zaehlt als Fortsetzung
			if w == "leitung_" + String(e[0]).get_slice(" ", 0): return w
		elif w != "" and not w in ["spant", "decktraeger", "laengstraeger", "raumhalter", "huellenfeld", "kappe", "griffstange", "schwerkraftplatte"]: return w
	return ""

func naechstes(lv, e: Array) -> String:
	var best := ""
	var bd := INF
	for s in lv.cutter.fixed:
		if not is_instance_valid(s.node) or e[4].has(s.node): continue
		var w := String(s.node.get_meta("was", ""))
		if w == "" or w in ["spant", "decktraeger", "laengstraeger", "raumhalter", "huellenfeld", "kappe"]: continue
		var b: AABB = s.box
		var d := (e[1] as Vector3).distance_to((e[1] as Vector3).clamp(b.position, b.end))
		if d < bd:
			bd = d
			best = "%s in %.2f m" % [w, d]
	return best

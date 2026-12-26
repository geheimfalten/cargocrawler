extends SceneTree
## Rutschen Truemmer nach dem Schnitt durch Flaechen?
##   godot --headless --fixed-fps 60 --path . -s tools/truemmerprobe.gd -- [ort=NAME] [zahl=40] [tempo=3] [teil=0/2] [name=...]
## Von jeder Sorte ein Teil mitten durchschneiden, die Stuecke anstossen und 2,5 s verfolgen. Bei jedem Schritt laeuft ein Strahl
## vom alten zum neuen Schwerpunkt: Trifft er etwas Festes, ist das Stueck hindurch.
## TAUCHT: Eine sichtbare Ecke steckt spaeter als eine halbe Sekunde nach dem Schnitt mehr als 3 cm tief in etwas Festem.
## GEBOREN: steckt schon beim Entstehen in etwas Festem. DURCH: hat eine Flaeche durchquert. WEG: schneller als 12 m/s.
var m
var c: Cutter
var raum: PhysicsDirectSpaceState3D
var rng := RandomNumberGenerator.new()
var summe := {"stuecke": 0, "geboren": 0, "durch": 0, "weg": 0, "taucht": 0, "tief": 0.0}
var was_durch := {}


func _initialize() -> void:
	rng.seed = 11
	var zahl := 40
	var tempo := 3.0
	var teil := 0
	var von := 1
	var nur := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("zahl="): zahl = int(a.substr(5))
		if a.begins_with("tempo="): tempo = float(a.substr(6))
		if a.begins_with("name="): nur = a.substr(5)
		if a.begins_with("teil="):
			teil = int(a.substr(5).get_slice("/", 0))
			von = int(a.substr(5).get_slice("/", 1))
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 20:
		await physics_frame
	c = m.level.cutter
	raum = m.get_world_3d().direct_space_state
	var sorten := {}
	for s in c.fixed:
		var w := String(s.node.get_meta("was", ""))
		if w != "" and not s.ship and not s.node.has_meta("schale") and s.size > 0.25 and s.size < 4.5 and m.level.sight.room_at(s.box.get_center(), 0.3) != "":
			if not sorten.has(w): sorten[w] = []
			sorten[w].push_back(s)
	for l in Loot.all:
		if l.is_module and l.size > 0.2 and l.size < 3.0 and m.level.sight.room_at(l.global_position, 0.3) != "":
			if not sorten.has(l.id): sorten[l.id] = []
			sorten[l.id].push_back(l)
	var namen: Array = sorten.keys()
	namen.sort()
	for k in namen.size():
		if nur != "" and not nur.split(",").has(namen[k]) or nur == "" and (k % von != teil or k / von >= zahl):
			continue
		var x: Variant = sorten[namen[k]][rng.randi() % (sorten[namen[k]] as Array).size()]
		if x is Loot and is_instance_valid(x) or x is Cutter.Solid and is_instance_valid(x.node):
			await _probe(namen[k], x, tempo)
	print("== %s: %d Stuecke, %d in Festem geboren, %d durch eine Flaeche, %d davongeschossen, %d tauchen ein, im Mittel %.0f cm" % [m.ort, summe.stuecke, summe.geboren, summe.durch, summe.weg, summe.taucht, summe.tief * 100.0 / maxi(summe.taucht, 1)])
	var q := was_durch.keys()
	q.sort_custom(func(a: String, b: String) -> bool: return was_durch[a] > was_durch[b])
	for k: String in q:
		print("   durch %-24s %d" % [k, was_durch[k]])
	quit()


func _probe(name_: String, x: Variant, tempo: float) -> void:
	var s: Cutter.Solid = c._lebend(x) if x is Loot else x
	var box: AABB = s.mi.global_transform * s.mi.mesh.get_aabb()
	var ort := box.get_center() + Vector3(0.013, 0.017, 0.011)
	var lang := box.get_longest_axis_index()
	var n := Vector3(0.12, 0.09, 0.15)
	n[lang] = 1.0
	n = n.normalized()
	var vorher := {}
	for l in Loot.all:
		vorher[l.get_instance_id()] = true
	var alte_feste := {}
	for f in c.fixed:
		alte_feste[f.node.get_instance_id()] = true
	alte_feste.erase(s.node.get_instance_id())
	var u := n.cross(Vector3.UP if absf(n.y) < 0.8 else Vector3.RIGHT).normalized()
	var v := n.cross(u)
	var r := box.size.length() * 0.6 + 0.1
	var schritte := clampi(ceili(r * 2.0 / 0.05), 24, 110)
	var spur := {}
	for k in schritte + 1:
		var p := ort + v * lerpf(-r, r, float(k) / schritte)
		var alle: Array[Cutter.Solid] = []
		for q in c.fixed + c.live.values() + [s]:
			if is_instance_valid(q.node) and not q.node.is_queued_for_deletion() and not alte_feste.has(q.node.get_instance_id()) and (q == s or not vorher.has(q.node.get_instance_id())) and not alle.any(func(y: Cutter.Solid) -> bool: return y.node == q.node):
				alle.push_back(q)
		c.beam_auf(alle, p - u * r, p + u * r, k > 0)
		await physics_frame
		_spuren(spur, vorher, tempo, name_)
	while c.busy():
		await physics_frame
		_spuren(spur, vorher, tempo, name_)
	for q in c.fixed.duplicate(): # auch was noch an der Wand haengt, kommt frei
		if is_instance_valid(q.node) and not q.node.is_queued_for_deletion() and not alte_feste.has(q.node.get_instance_id()):
			await c.loosen(q, Vector3.ZERO)
	for l: Loot in Loot.all.duplicate():
		if (l == x or not vorher.has(l.get_instance_id())) and l.freeze:
			vorher.erase(l.get_instance_id())
			for h in l.mounts.duplicate():
				for g: Dictionary in m.level.brackets.duplicate():
					if g.node == h:
						m.level.brackets.erase(g)
				l.unmount(h)
			if l.freeze:
				l.loosen()
	var t := 0
	while t < 150 or c.busy() and t < 900:
		await physics_frame
		_spuren(spur, vorher, tempo, name_)
		t += 1
	for id: int in spur:
		if spur[id].tief > 0.03:
			summe.taucht += 1
			summe.tief += spur[id].tief
			if is_instance_valid(spur[id].l):
				print("  TAUCHT %s (%.2f m, %.1f kg, dick %.3f, %d Formen) %.0f cm in %s%s" % [name_, spur[id].l.size, spur[id].l.kg, spur[id].dick, spur[id].l._cs.size(), spur[id].tief * 100.0, spur[id].in, ", geboren in " + spur[id].geboren if spur[id].geboren != "" else ""])
		if spur[id].durch == "" and spur[id].geboren != "" and is_instance_valid(spur[id].l) and OS.get_cmdline_user_args().has("alles"):
			print("  GEBOREN %s (%.2f m, %d Formen) in %s" % [name_, spur[id].l.size, spur[id].l._cs.size(), spur[id].geboren])
		if spur[id].durch != "" and is_instance_valid(spur[id].l):
			print("  DURCH %s (%.2f m, %.1f kg, dick %.3f, %d Formen) durch %s nach %d Ticks bei %.1f m/s%s" % [name_, spur[id].l.size, spur[id].l.kg, spur[id].dick, spur[id].l._cs.size(), spur[id].durch, spur[id].wann, spur[id].v, ", geboren in " + spur[id].geboren if spur[id].geboren != "" else ""])
	for l: Loot in Loot.all.duplicate():
		if not vorher.has(l.get_instance_id()):
			l.queue_free()
	await physics_frame


static func _ecken(x: Mesh) -> PackedVector3Array:
	var f := x.get_faces()
	var out := PackedVector3Array()
	for d in 70: # die aeussersten Punkte in 70 Richtungen
		var y := 1.0 - 2.0 * (d + 0.5) / 70.0
		var n := Vector3(cos(d * 2.39996) * sqrt(1.0 - y * y), y, sin(d * 2.39996) * sqrt(1.0 - y * y))
		var best := f[0]
		for p in f:
			if p.dot(n) > best.dot(n):
				best = p
		if not out.has(best):
			out.push_back(best)
	return out


static func _name(n: Object) -> String:
	if n is Loot:
		return (n as Loot).id
	return "%s" % (n as Node).get_meta("was", "Wand " + String((n as Node).name).left(8) if n is StaticBody3D else (n as Node).name)


func _spuren(spur: Dictionary, vorher: Dictionary, tempo: float, _von: String) -> void:
	for l: Loot in Loot.all:
		var id := l.get_instance_id()
		if vorher.has(id) or l.freeze or l.is_queued_for_deletion():
			continue
		var st := PhysicsServer3D.body_get_direct_state(l.get_rid())
		var mitte: Vector3 = l.global_position + (st.center_of_mass if st else Vector3.ZERO)
		if not spur.has(id):
			summe.stuecke += 1
			var b := l.mesh_i.mesh.get_aabb().size
			spur[id] = {"l": l, "p": mitte, "alter": 0, "durch": "", "wann": 0, "v": 0.0, "geboren": "", "dick": b[b.min_axis_index()], "weg": false, "tief": 0.0, "in": "", "ecken": _ecken(l.mesh_i.mesh)}
			continue
		var q: Dictionary = spur[id]
		q.alter += 1
		if q.alter == 1: # steckt es in etwas Festem?
			for f in l.forms:
				var a := PhysicsShapeQueryParameters3D.new()
				a.shape = f
				a.transform = l.global_transform
				a.margin = 0.0
				a.collision_mask = Player.LAYER_WORLD
				a.exclude = [l.get_rid()]
				for h in raum.intersect_shape(a, 4):
					if q.geboren == "":
						q.geboren = _name(h.collider)
						summe.geboren += 1
			l.linear_velocity += Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * tempo
		var h2 := raum.intersect_ray(PhysicsRayQueryParameters3D.create(q.p, mitte, Player.LAYER_WORLD, [l.get_rid()])) if q.p != mitte else {}
		if not h2.is_empty() and q.durch == "" and l._wand == null: # kommt es gerade aus seiner eigenen Oeffnung, zaehlt das nicht
			q.durch = _name(h2.collider)
			q.wann = q.alter
			q.v = l.linear_velocity.length()
			summe.durch += 1
			was_durch[q.durch] = was_durch.get(q.durch, 0) + 1
		if q.alter > 30 and q.alter % 12 == 0 and q.durch == "" and l._wand == null:
			for e: Vector3 in q.ecken:
				var w := l.global_transform * e
				var h3 := raum.intersect_ray(PhysicsRayQueryParameters3D.create(mitte, w, Player.LAYER_WORLD, [l.get_rid()]))
				if not h3.is_empty() and w.distance_to(h3.position) * absf((h3.normal as Vector3).dot((w - mitte).normalized())) > q.tief:
					q.tief = w.distance_to(h3.position) * absf((h3.normal as Vector3).dot((w - mitte).normalized()))
					q.in = _name(h3.collider)
		if l.linear_velocity.length() > maxf(12.0, tempo * 2.0) and not q.weg:
			q.weg = true
			summe.weg += 1
		q.p = mitte

extends SceneTree
## Kommt jede Figur ueberall hin? Ohne Fenster:
##   godot --headless --fixed-fps 60 --path . -s tools/wegprobe.gd -- ort=wrack masse         ab welcher Dicke ist welcher Raum erreichbar
##   godot --headless --fixed-fps 60 --path . -s tools/wegprobe.gd -- ort=wrack flug jung      die Figur fliegt wirklich durch alle Raeume
const ZELLE := 0.2
const DICKEN := [0.14, 0.18, 0.22, 0.26, 0.3, 0.36]
const RICHTUNG := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
var m: Node
var w: Node
var q := PhysicsShapeQueryParameters3D.new()
var form := SphereShape3D.new()

var frei := {}          ## Zelle -> Raum


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 40:
		await physics_frame
	w = m.level
	q.shape = form
	q.collision_mask = Player.LAYER_WORLD
	if args.has("masse"):
		await masse()
	else:
		await flug()
	quit()


func _platz(at: Vector3) -> bool:
	q.transform = Transform3D(Basis.IDENTITY, at)
	q.motion = Vector3.ZERO
	return w.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Alles abgehen, was eine Kugel mit diesem Halbmesser erreicht. Draussen wird nicht weitergesucht.
func fluten(r: float) -> Dictionary:
	form.radius = r
	var da := {}
	var orte := {}
	var todo: Array[Vector3i] = []
	for at: Vector3 in _anfang():
		todo.push_back(Vector3i((at / ZELLE).round()))
	while todo.size() and da.size() < 900000:
		var c: Vector3i = todo.pop_back()
		if da.has(c):
			continue
		var at := Vector3(c) * ZELLE
		var name_: String = w.sight.room_at(at)
		if name_ == "":
			da[c] = ""
			continue
		if not _platz(at):
			da[c] = "x"
			continue
		da[c] = name_
		orte[name_] = int(orte.get(name_, 0)) + 1
		for d: Vector3i in RICHTUNG:
			if not da.has(c + d):
				todo.push_back(c + d)
	frei = da
	return orte


func _anfang() -> Array:
	var a := [m.p.com]
	if w is Werft:
		a.push_back((w as Werft).start)
		for x: Array in (w as Werft).plan.d.get("oeffnungen", []):
			var b: AABB = (w as Werft).plan.box(x, 1)
			a.push_back(b.get_center())
	for c: Variant in w.cells: # auch Inseln wie die Basis, die man nur von draussen erreicht
		a.push_back((c.box as AABB).get_center())
	return a


func masse() -> void:
	var enge := {}
	for r: float in DICKEN:
		var o := fluten(r)
		for n: String in o:
			enge[n] = r
	var alle: Array = (w.rooms as Dictionary).keys()
	for n: String in alle:
		if not enge.has(n):
			enge[n] = 0.0
	var nach := {}
	for n: String in enge:
		var k := "%.2f" % enge[n]
		if not nach.has(k):
			nach[k] = []
		nach[k].push_back(n)
	var ks := nach.keys()
	ks.sort()
	print("== masse %s: %d Raeume" % [m.ort, alle.size()])
	for k: String in ks:
		print("  bis %s m Halbmesser: %s" % [k if k != "0.00" else "nie", ", ".join(nach[k])])


func _dicke() -> float:
	var b: Koerperbau = m.p.bau
	var r := maxf(b.brust.x, b.becken.x) + 0.025
	if b.buckel.size() == 2:
		r = maxf(r, ((b.buckel[0] as Vector3).y + float(b.buckel[1]) + b.brust.x) * 0.5)
	return r


## Kuerzester Weg ueber die freien Zellen zum naechsten Raum aus offen.
func _weg(von: Vector3, offen: Dictionary) -> Array:
	var a := Vector3i((von / ZELLE).round())
	var best := INF
	var start := a
	for x in range(-3, 4):
		for y in range(-3, 4):
			for z in range(-3, 4):
				var c := a + Vector3i(x, y, z)
				var s: String = frei.get(c, "x")
				if s != "x" and s != "" and Vector3(c - a).length() < best:
					best = Vector3(c - a).length()
					start = c
	if best == INF:
		return []
	var von_wo := {start: start}
	var reihe: Array[Vector3i] = [start]
	var i := 0
	var ziel := start
	var name_ := ""
	while i < reihe.size():
		var c := reihe[i]
		i += 1
		var s: String = frei[c]
		if offen.has(s):
			# nicht nur bis zur Tuerschwelle: ein Stueck hinein
			ziel = c
			name_ = s
			if offen[s] == null or Vector3(c) * ZELLE == offen[s] or (Vector3(c) * ZELLE).distance_to(offen[s]) < 0.45:
				break
		for d: Vector3i in RICHTUNG:
			var n := c + d
			var t: String = frei.get(n, "x")
			if t != "x" and t != "" and not von_wo.has(n):
				von_wo[n] = c
				reihe.push_back(n)
	if name_ == "":
		return []
	var weg: Array[Vector3] = []
	var c := ziel
	while c != von_wo[c]:
		weg.push_front(Vector3(c) * ZELLE)
		c = von_wo[c]
	return [name_, _glatt(von, weg)]


## Punkte weglassen, zwischen denen freie Bahn ist.
func _glatt(von: Vector3, weg: Array[Vector3]) -> Array[Vector3]:
	var aus: Array[Vector3] = []
	var at := von
	var i := 0
	var sp: PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	while i < weg.size():
		var k := i
		for j in range(mini(weg.size() - 1, i + 24), i, -1):
			q.transform = Transform3D(Basis.IDENTITY, at)
			q.motion = weg[j] - at
			if sp.cast_motion(q)[0] >= 1.0:
				k = j
				break
		aus.push_back(weg[k])
		at = weg[k]
		i = k + 1
	return aus


func _blick(at: Vector3) -> void:
	var d: Vector3 = (at - m.p.com).normalized()
	var u: Vector3 = m.cam.rot.y
	if absf(u.dot(d)) > 0.97:
		u = m.cam.rot.z
	m.cam.rot = m.cam.rot.orthonormalized().slerp(Basis.looking_at(d, u), 0.14).orthonormalized()


func _fliege(weg: Array[Vector3]) -> bool:
	for i in weg.size():
		var t := 0
		var nah := 0.75 if i < weg.size() - 1 else 0.6
		while m.p.com.distance_to(weg[i]) > nah:
			_blick(weg[i])
			m.p.move = Vector3(0, 0, -clampf((-m.cam.rot.z).dot((weg[i] - m.p.com).normalized()) * 1.6 - 0.55, 0.0, 1.0))
			t += 1
			if t > 600:
				m.p.move = Vector3.ZERO
				return false
			await physics_frame
	m.p.move = Vector3.ZERO
	return true


func flug() -> void:
	var r := _dicke()
	var orte := fluten(r)
	form.radius = r
	# Je Raum ein Ziel moeglichst in der Mitte
	var offen := {}
	for n: String in orte:
		if orte[n] < 4:
			continue
		var mitte := Vector3.ZERO
		var zahl := 0
		for c: Vector3i in frei:
			if frei[c] == n:
				mitte += Vector3(c)
				zahl += 1
		mitte /= zahl
		var best := INF
		for c: Vector3i in frei:
			if frei[c] == n and Vector3(c).distance_squared_to(mitte) < best:
				best = Vector3(c).distance_squared_to(mitte)
				offen[n] = Vector3(c) * ZELLE
	var alle := offen.size()
	var haengt := 0
	var fest := 0
	var t0 := Engine.get_physics_frames()
	while offen.size():
		var weg := _weg(m.p.com, offen)
		if weg.is_empty(): # Insel, nur von draussen erreichbar: dorthin versetzen
			var n: String = offen.keys()[0]
			m.p.teleport(offen[n], Basis.IDENTITY)
			offen.erase(n)
			continue
		var name_: String = weg[0]
		var von: Vector3 = m.p.com
		var ging: bool = await _fliege(weg[1])
		if not ging: # zurueck auf Anfang und noch einmal: wer das nicht kann, sitzt wirklich fest
			var hier: Vector3 = m.p.com
			var los: bool = await _fliege([von] as Array[Vector3])
			if not los:
				fest += 1
				print("  SITZT FEST bei %s (Raum %s), eng %.2f, Halt %d" % [hier.snapped(Vector3.ONE * 0.01), w.sight.room_at(hier), m.p.narrow, m.p.planted()])
			var neu := _weg(m.p.com, {name_: offen[name_]})
			ging = los and not neu.is_empty() and await _fliege(neu[1])
		if not ging:
			haengt += 1
			print("  nicht erreicht: %s bei %s (Raum %s), eng %.2f, Halt %d, Ziel %s" % [name_, m.p.com.snapped(Vector3.ONE * 0.01), w.sight.room_at(m.p.com), m.p.narrow, m.p.planted(), (offen[name_] as Vector3).snapped(Vector3.ONE * 0.1)])
			m.p.teleport(offen[name_], Basis.IDENTITY)
			for k in 10:
				await physics_frame
		offen.erase(name_)
	print("== wege %s %s (Halbmesser %.2f): %d von %d Raeumen und Zwischenraeumen, %d nicht erreicht, %d mal festgesessen, harte Stoesse %d (max %.1f), %.0f s Spielzeit" % [m.ort, m.p.bau.name, r, alle - haengt, (w.rooms as Dictionary).size(), haengt, fest, m.p.stats.hard_hits, m.p.stats.max_hit, (Engine.get_physics_frames() - t0) / 60.0])

extends SceneTree
## Prueft das Pruefschiff im Spiel: godot --headless --fixed-fps 60 --path . -s tools/pruefprobe.gd -- ort=pruefschiff [bau|netz|leitungen|module|wege] ...
## bau: Laeuft alles, sitzen Leitungen am Modell? leitungen: jede einzeln durchschneiden, das Richtige muss ausfallen, danach flicken.
## module: jedes Modul und Bauteil durchschneiden, jedes muss in geschlossene Teile zerfallen. wege: Raeume und Zwischenraum begehbar?
var m
var w: Pruefschiff
var n: Netz
var bad := 0

func say(ok: bool, text: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", text])

func warten(s: float) -> void:
	for k in int(s * 60.0): await physics_frame

func ruhe(max_ := 20000) -> void:
	var t := Time.get_ticks_msec()
	for k in 5: await physics_frame
	while w.cutter.busy() and Time.get_ticks_msec() - t < max_: await physics_frame
	for k in 12: await physics_frame

func schnitt(a: Vector3, b: Vector3, zug: Vector3, schritte := 24) -> void:
	for k in schritte + 1:
		var o := zug * (float(k) / schritte - 0.5)
		w.cutter.beam(a + o, b + o, k > 0, null, 1 / 60.0)
		await physics_frame
	await ruhe()

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	w = m.level
	n = w.netz
	print("Aufbau %d ms, %d schneidbare Teile, %d Waende, %d Kabel, %d Module" % [w.build_ms, w.cutter.fixed.size(), w.walls.size(), Cable.all.size(), w._modul.size()])
	for a in OS.get_cmdline_user_args():
		if a.contains("="): continue
		var b0 := bad
		var t := Time.get_ticks_msec()
		print("== ", a)
		await call(a)
		print("== %s: %d Fehler, %.0f s, laengste Rechnung %d ms" % [a, bad - b0, (Time.get_ticks_msec() - t) / 1000.0, w.cutter.stats.slowest])
	quit()

func laufend() -> Array:
	return n.geraete.values().filter(func(g: Netz.Geraet) -> bool: return g.laeuft).map(func(g: Netz.Geraet) -> String: return g.name)

func anschalten() -> void:
	for g: Netz.Geraet in n.geraete.values(): g.an = true
	n.rechnen()
	n.rechnen()

## Waerme, Vorrat und Lastgrenzen ruhen lassen, vor den anderen Proben nennen.
func still() -> void:
	(n as Stellwerk).zeit = false
	n.rechnen()

func bau() -> void:
	var tot := []
	for g: Netz.Geraet in n.geraete.values():
		if not g.laeuft and g.an: tot.push_back("%s (%s)" % [g.name, g.grund])
	say(tot.is_empty(), "im Ruhezustand laufen alle %d Geraete%s" % [n.geraete.size(), "" if tot.is_empty() else ", tot: " + ", ".join(tot)])
	anschalten()
	tot = []
	for g: Netz.Geraet in n.geraete.values():
		if not g.laeuft: tot.push_back("%s (%s)" % [g.name, g.grund])
	say(tot.is_empty(), "alles eingeschaltet: alles laeuft%s" % ["" if tot.is_empty() else ", tot: " + ", ".join(tot)])
	var antriebe: int = w.plan.d.module.filter(func(q: Dictionary) -> bool: return q.art in ["triebwerk", "steuerduese"]).size()
	say(w._schub.size() == antriebe, "%d von %d Flammen" % [w._schub.size(), antriebe])
	# Enden an der Oberflaeche ihres Modells
	var weit := 0.0
	var wer := ""
	for q: Array in w._naehte:
		var mod: Node3D = w._modul.get(String(q[0]).get_slice(".", 0))
		if mod == null: continue
		var mi := Pruefschiff._netzkoerper(mod)
		var p: Vector3 = mi.global_transform.affine_inverse() * (q[1] as Vector3)
		var f := mi.mesh.get_faces()
		var best := INF
		for i in range(0, f.size(), 3):
			best = minf(best, _zum_dreieck(p, f[i], f[i + 1], f[i + 2]))
		best -= 0.11 if (w.arten[_art(q[0])].anschluesse[String(q[0]).get_slice(".", 1)] as Dictionary).has("fest") else 0.0 # offene Muffe: der Flansch sitzt auf ihrem Rand
		if best > weit:
			weit = best
			wer = q[0]
	say(weit < 0.05, "%d Leitungsenden sitzen am Modell, groesster Abstand %.0f mm (%s)" % [w._naehte.size(), weit * 1000, wer])
	var lose := []
	for a: String in w._modul:
		if w._modul[a] is Loot and (w._modul[a] as Loot).mounts.is_empty(): lose.push_back(a)
	say(lose.is_empty(), "jedes Modul haengt an Halterungen %s" % str(lose))
	var frei := 0
	for q: Array in w._sitz: if q[2] == null: frei += 1
	say(frei == 0, "%d von %d Halterungen draussen und am Gestell sitzen auf etwas" % [w._sitz.size() - frei, w._sitz.size()])
	if frei:
		var x := {}
		for q: Array in w._sitz: if q[2] == null: x[(q[1] as Loot).title] = x.get((q[1] as Loot).title, 0) + 1
		print("         ohne Halt: ", x)
	var mehr := 0
	for c: Cable in Cable.all: mehr = maxi(mehr, c.pts.size())
	say(mehr <= Cable.MAX, "hoechstens %d Stuetzpunkte je Kabel" % mehr)

func _art(a: String) -> String:
	for q: Dictionary in w.plan.d.module: if q.name == a.get_slice(".", 0): return q.art
	return ""

static func _zum_dreieck(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var nn := (b - a).cross(c - a)
	if nn.length_squared() < 1e-14: return p.distance_to(a)
	nn = nn.normalized()
	var q := p - nn * nn.dot(p - a)
	if (b - a).cross(q - a).dot(nn) >= 0 and (c - b).cross(q - b).dot(nn) >= 0 and (a - c).cross(q - c).dot(nn) >= 0: return absf(nn.dot(p - a))
	var d := INF
	for e: Array in [[a, b], [b, c], [c, a]]: d = minf(d, p.distance_to(Geometry3D.get_closest_point_to_segment(p, e[0], e[1])))
	return d

## Jede Leitung einmal durchschneiden. Was ausfaellt, muss genau das sein, was der Plan vorhersagt.
func leitungen() -> void:
	(n as Stellwerk).zeit = false # sonst werden waehrend der Proben Tanks leer und Geraete heiss
	anschalten()
	var voll := laufend()
	var gut := 0
	var alle: Array = w.plan.d.rohre + w.plan.d.kabel
	for q: Dictionary in alle:
		var ist_rohr: bool = q.has("m")
		var s: Netz.Strang = null
		for x in n.straenge:
			if x.a == q.a and x.b == q.b and s == null: s = x
		# laengstes Stueck, in seiner Mitte, quer durch
		var k := 0
		for i in s.wege.size():
			if (s.wege[i][0] as Vector3).distance_to(s.wege[i][1]) > (s.wege[k][0] as Vector3).distance_to(s.wege[k][1]) and i != int(q.get("flick", -1)): k = i
		var a: Vector3 = s.wege[k][0]
		var b: Vector3 = s.wege[k][1]
		var c := a.lerp(b, 0.5)
		if ist_rohr: # Bogenstuecke: laengste Gerade des Stuecks
			var l := 0.0
			for z: Array in w._rohrteile:
				if is_same(z[0], s.teile[k]) and (z[1] as Vector3).distance_to(z[2]) > l:
					l = (z[1] as Vector3).distance_to(z[2])
					a = z[1]
					b = z[2]
		else: # Kabel treiben zwischen den Schellen ein wenig: schneiden, wo es gerade ist
			var bd := INF
			for kb: Cable in Cable.all:
				for i in kb.pts.size() - 1:
					var pm := (kb.pts[i] + kb.pts[i + 1]) * 0.5
					if absf(kb.radius - s.r) < 0.001 and pm.distance_to(c) < bd:
						bd = pm.distance_to(c)
						a = kb.pts[i]
						b = kb.pts[i + 1]
		c = a.lerp(b, 0.5)
		var z := (b - a).normalized()
		var x := z.cross(Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT).normalized()
		var y := z.cross(x)
		var r: float = s.r + (0.07 if ist_rohr else 0.05)
		await schnitt(c - y * r, c + y * r, x * (r * 2.0 + 0.06), 12)
		for i in 12: await physics_frame
		n.rechnen()
		var jetzt := laufend()
		var aus := voll.filter(func(e: String) -> bool: return not jetzt.has(e))
		# Folgen der Folgen gehoeren dazu: vorhergesagt ist, was direkt dahinter liegt
		var direkt: Array = q.dahinter
		var ok: bool = s.bruch.size() > 0 and direkt.all(func(e: String) -> bool: return aus.has(e)) and (direkt.size() > 0 or aus.is_empty())
		if ok: gut += 1
		else: say(false, "%s -> %s: Bruch %d, aus %s, erwartet %s" % [q.a, q.b, s.bruch.size(), aus, direkt])
		var leck: bool = n.lecks.has(s)
		if ist_rohr and not leck and ok and n.lecks.is_empty(): say(false, "%s -> %s: kein Leck" % [q.a, q.b])
		# flicken
		var zeug := "schlauchkupplung" if ist_rohr else "r_drahtspule"
		var st := n.bruchstelle(c, zeug)
		if st.is_empty(): say(false, "%s -> %s: keine Bruchstelle zum Flicken" % [q.a, q.b])
		else: n.flicken(st)
		for i in s.bruch.duplicate(): n.flicken([s, i, c])
		n.rechnen()
		n.rechnen()
		var wieder := laufend()
		if wieder.size() != voll.size(): say(false, "%s -> %s: nach dem Flicken fehlen %s" % [q.a, q.b, voll.filter(func(e: String) -> bool: return not wieder.has(e))])
	say(gut == alle.size(), "%d von %d Probeschnitten treffen genau das, was dahinter liegt" % [gut, alle.size()])

## Jede Modulart und jede Sorte Bauteil einmal schraeg durchschneiden.
func module() -> void:
	var gut := 0
	var alle := 0
	var arten := {}
	for a: String in w._modul:
		var l: Node3D = w._modul[a]
		arten[a] = l
	var sorten := {}
	for s in w.cutter.fixed:
		var was := String(s.node.get_meta("was", ""))
		if was != "" and not sorten.has(was) and s.size > 0.1:
			sorten[was] = s.node
	for q: Dictionary in [arten, sorten]:
		for a: String in q:
			var v0: Variant = q[a]
			if not is_instance_valid(v0) or (v0 as Node).is_queued_for_deletion():
				print("         %s ging schon mit einem Nachbarn verloren" % a)
				continue
			var l: Node3D = v0
			alle += 1
			var mi := Pruefschiff._netzkoerper(l) if l is Loot else null
			if mi == null:
				for c in l.get_children(): if c is MeshInstance3D: mi = c
			var b := mi.global_transform * mi.mesh.get_aabb()
			var c := b.get_center()
			# Mitte auf das Netz legen: bei hohlen und schraegen Teilen liegt sie sonst daneben
			var f := mi.mesh.get_faces()
			var best := Vector3.INF
			for i in range(0, f.size(), maxi(3, f.size() / 1500 / 3 * 3)):
				var p := mi.global_transform * ((f[i] + f[i + 1] + f[i + 2]) / 3.0)
				if p.distance_to(c) < best.distance_to(c): best = p
			var ax := b.size.max_axis_index()
			var norm := Vector3.ZERO
			norm[ax] = 1.0
			norm = (norm + Vector3(0.23, 0.17, 0.29)).normalized() # schraeg
			var u := norm.cross(Vector3.UP if absf(norm.y) < 0.8 else Vector3.RIGHT).normalized()
			var v := norm.cross(u)
			var lang := b.size.length() * 0.6 + 0.1
			var n0: int = w.cutter.stats.cuts
			await schnitt(best - u * lang, best + u * lang, v * lang * 2.0, 40)
			var geteilt: bool = w.cutter.stats.cuts > n0
			if geteilt: gut += 1
			else: say(false, "%s zerfaellt nicht (%.2f x %.2f x %.2f m)" % [a, b.size.x, b.size.y, b.size.z])
	say(gut == alle, "%d von %d Modulen und Bauteilsorten zerteilt, %d Schnitte, %d Stuecke" % [gut, alle, w.cutter.stats.cuts, w.cutter.stats.pieces])

## Vom Start aus mit einer Kugel in Marderbreite alles abgehen, Zwischenraeume eingeschlossen.
func wege() -> void:
	for l in Loot.all: if not l.freeze: l.collision_layer = 0
	await physics_frame
	var form := SphereShape3D.new()
	form.radius = 0.3
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = form
	q.collision_mask = Player.LAYER_WORLD
	var space := w.get_world_3d().direct_space_state
	var da := {}
	var erreicht := {}
	var todo: Array[Vector3i] = [] # rund um den Start, falls dort gerade der Kran haengt
	for d: Vector3i in [Vector3i.ZERO, Vector3i(4, 0, 0), Vector3i(-4, 0, 0), Vector3i(0, -4, 0), Vector3i(0, 0, 5), Vector3i(0, 0, -5)]: todo.push_back(Vector3i((w.start / 0.2).round()) + d)
	while todo.size() and da.size() < 3000000:
		var c: Vector3i = todo.pop_back()
		if da.has(c): continue
		da[c] = true
		var at := Vector3(c) * 0.2
		var r := w.sight.room_at(at)
		q.transform = Transform3D(Basis.IDENTITY, at)
		if r == "":
			erreicht["draussen"] = erreicht.get("draussen", 0) + 1
			if not w.ship_box.grow(-0.2).has_point(at) or erreicht["draussen"] > 60000: continue
		if space.intersect_shape(q, 1).size(): continue
		if r != "": erreicht[r] = erreicht.get(r, 0) + 1
		for d: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]: todo.push_back(c + d)
	for z: Array in w.plan.d.raeume: say(erreicht.has(z[0]), "%s erreichbar (%.1f m3 frei)" % [z[1], erreicht.get(z[0], 0) * 0.008])
	for r in w.rumpfe:
		if r.name in ["turm", "anbau"]: print("         Zwischenraum %s ist nur fuer Leitungen (unter 60 cm)" % r.name)
		elif r.zw != "": say(erreicht.has(r.zw), "Zwischenraum %s erreichbar (%.1f m3 frei)" % [r.name, erreicht.get(r.zw, 0) * 0.008])
	say(erreicht.has("draussen"), "Weg nach draussen offen")

## Module ausbauen: Halterungen trennen. Am offenen Rohr leckt es, was dahinter hing, steht. Danach ein Tragwerk-Test.
func ausbau() -> void:
	anschalten()
	var t: Loot = w._modul.reserve
	for x in t.mounts.duplicate(): t.unmount(x)
	await warten(1.0)
	say(not t.freeze and n.lecks.size() == 1 and n.geraete.triebwerk_1.laeuft, "Reservetank ausgebaut: offenes Rohr leckt, Triebwerke laufen aus den Haupttanks weiter")
	n.bedienen(n.geraete.ventil)
	await warten(0.5)
	say(["triebwerk_1", "triebwerk_2", "triebwerk_3"].all(func(a: String) -> bool: return not n.geraete[a].laeuft) and n.geraete.duese_1.laeuft, "Ventil zu: Haupttriebwerke aus, Steuerduesen davor laufen weiter")
	n.bedienen(n.geraete.ventil)
	var s: Loot = w._modul.steuer
	for x in s.mounts.duplicate(): s.unmount(x)
	await warten(1.0)
	say(not n.geraete.triebwerk_1.laeuft and n.geraete.triebwerk_1.grund == "kein Signal" and n.geraete.reaktor.laeuft, "Steuercomputer ausgebaut: Triebwerke ohne Signal, Strom bleibt")
	var a: Node3D = w._modul.akku
	for f: Steckfach in n.geraete.akku.faecher:
		if f.drin: for x in f.drin.mounts.duplicate(): f.drin.unmount(x)
	await warten(1.0)
	say(not n.geraete.akku.laeuft and n.geraete.v5.laeuft and is_instance_valid(a), "Batteriekerne gezogen: Bruecke haengt weiter am Reaktor")
	# Balken unter einem Paar Halterungen weg: die Steuerduese verliert dort ihren Halt
	var d: Loot = w._modul.duese_1
	var vorher := d.mounts.size()
	var ab := 0
	for q: Array in w._sitz.duplicate():
		if q[1] == d and is_instance_valid(q[2]):
			for z in w.cutter.fixed.duplicate():
				if z.node == q[2] and z.task < 0:
					await w.cutter.loosen(z, Vector3.ZERO)
					ab += 1
	await warten(1.5)
	say(ab > 0 and (not is_instance_valid(d) or d.mounts.size() < vorher), "Traeger der Steuerduese abgetrennt (%d): Halterungen %d -> %d" % [ab, vorher, d.mounts.size()])

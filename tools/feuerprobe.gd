extends SceneTree
## Feuer in Mikroschwerkraft: haelt es sich an seine Regeln?
##   godot --headless --fixed-fps 60 --path . -s tools/feuerprobe.gd -- [bilder | flammen]
var m
var f: Feuer
var bad := 0

func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])

func leer() -> void:
	while f.tropfen.size(): f._weg(0)
	for x in f.stats: f.stats[x] = 0

## So lange brennt es, bis nichts mehr brennt
func dauer(hoechstens: float) -> float:
	var t := 0.0
	while t < hoechstens:
		await physics_frame
		t += 1 / 60.0
		if t > 0.2 and not f.tropfen.any(func(x) -> bool: return x.brennt): break
	return t

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	f = Feuer.bei(m.level)
	if OS.get_cmdline_user_args().has("flammen"):
		await flammen()
		quit()
		return
	if OS.get_cmdline_user_args().has("bilder"):
		await bilder()
		quit()
		return
	var still := Vector3(0, 0, 3) # Mitte des Hangars, keine Stroemung
	m.p.teleport(Vector3(-5.5, 2.5, 6.5), Basis.IDENTITY)
	for k in 5: await physics_frame
	say(Forces.accel_at(still).length() < 0.05, "Hangarmitte ist windstill (%.2f m/s2)" % Forces.accel_at(still).length())
	# 1 stille Luft
	f.dazu(still, Vector3.ZERO, 0.07)
	f.zuenden(still, 0.1)
	say(f.stats.entzuendet >= 1, "Tropfen faengt Feuer")
	for k in 60: await physics_frame
	var blau: float = f.tropfen[0].waerme
	var t := 1.0 + await dauer(40.0)
	say(t > 5.0 and t < 16.0 and f.stats.erstickt >= 1 and f.tropfen.size() >= 1, "in stiller Luft erstickt die Flamme nach %.1f s, %.0f %% des Treibstoffs bleiben" % [t, Wasser.sprit(m.level).menge() / Feuer.liter(0.07) * 100])
	say(blau < 0.1, "und brennt blau (Waerme %.2f)" % blau)
	# 2 Luftzug
	leer()
	var zug := Forces.make(Forces.Kind.TURBULENCE, Transform3D(Basis.IDENTITY, still), Vector3.ONE * 3.0, 3.0)
	m.level.add_child(zug)
	f.dazu(still, Vector3.ZERO, 0.07)
	f.zuenden(still, 0.1)
	for k in 90: await physics_frame
	var gelb: float = f.tropfen[0].waerme if f.tropfen.size() else 0.0
	t = 1.5 + await dauer(60.0)
	say(gelb > 0.4 and f.stats.verbrannt >= 1 and Wasser.sprit(m.level).menge() < 0.15 * Feuer.liter(0.07), "im Luftzug brennt sie gelb (Waerme %.2f) und nach %.1f s ist aller Treibstoff weg" % [gelb, t])
	zug.queue_free()
	for k in 3: await physics_frame
	# 3 ueberspringen
	leer()
	for k in 6: f.dazu(still + Vector3(k * 0.26, 0, 0), Vector3.ZERO, 0.055)
	f.dazu(still + Vector3(0, 1.4, 0), Vector3.ZERO, 0.055)
	f.zuenden(still, 0.05)
	for k in 200: await physics_frame
	say(f.stats.entzuendet >= 6 and not f.tropfen.any(func(y) -> bool: return y.brennt and y.p.distance_to(still + Vector3(0, 1.4, 0)) < 0.3), "Feuer springt die Kette entlang: %d Teilchen, der ferne Tropfen bleibt aus" % f.stats.entzuendet)
	# 4 zusammenfliessen
	leer()
	f.dazu(still, Vector3(0.2, 0, 0), 0.06)
	f.dazu(still + Vector3(0.4, 0, 0), Vector3(-0.2, 0, 0), 0.06)
	for k in 90: await physics_frame
	say(Wasser.sprit(m.level).stuecke.size() == 1 and absf(Wasser.sprit(m.level).menge() / (2.0 * Feuer.liter(0.06)) - 1.0) < 0.001, "zwei Tropfen werden einer, die Menge bleibt gleich")
	# 5 draussen
	leer()
	f.dazu(Vector3(-40, 30, 40), Vector3.ZERO, 0.07)
	f.zuenden(Vector3(-40, 30, 40), 0.2)
	t = 0.0
	while f.tropfen.size() and t < 10.0:
		await physics_frame
		t += 1 / 60.0
	say(f.stats.verdampft >= 1 and f.stats.verbrannt == 0, "im Vakuum brennt nichts, der Tropfen verdampft in %.1f s" % t)
	# 6 Schwerkraftplatte
	leer()
	var platte := Vector3(17.8, 0.3, -26.6)
	f.dazu(platte, Vector3.ZERO, 0.07)
	f.zuenden(platte, 0.1)
	for k in 120: await physics_frame
	var x: Feuer.Tropfen = f.tropfen[0] if f.tropfen.size() else null
	var g := Feuer._schwere(platte)
	say(x != null and x.waerme > 0.2 and x.zug.dot(-g.normalized()) > 0.2, "an der Schwerkraftplatte steigt die Flamme wieder auf (Schwere %.1f, Zug %s, Waerme %.2f)" % [g.length(), x.zug.snapped(Vector3.ONE * 0.1) if x else "-", x.waerme if x else 0.0])
	# 7 Kabel
	leer()
	var kabel: Cable = null
	for c: Cable in Cable.all:
		if m.level.sight.room_at(c.pts[c.pts.size() / 2]) == "hangar": kabel = c
	var n0 := Cable.all.size()
	var ort: Vector3 = kabel.pts[kabel.pts.size() / 2]
	for k in 3:
		f.dazu(ort + Vector3(0.05 * k, 0, 0), Vector3.ZERO, 0.08)
	f.zuenden(ort, 0.3)
	t = 0.0
	while Cable.all.size() == n0 and t < 15.0:
		await physics_frame
		t += 1 / 60.0
	say(Cable.all.size() > n0, "ein Kabel brennt nach %.1f s durch" % t)
	# 8 Leck
	leer()
	var leck := Leck.neu(m.level, Vector3(0, -2.5, 3), Vector3.UP, "sprit")
	for k in 300: await physics_frame
	var nass := f.tropfen.size()
	say(nass >= 3, "ein Leck laesst Tropfen schweben: %d nach 5 s" % nass)
	var an := 0
	for runde in 6: # sechs Lecks, jedes Mal ein Tropfen im Strahl angezuendet
		var l2 := Leck.neu(m.level, Vector3(-4 + runde * 1.6, -2.5, -4), Vector3.UP, "sprit")
		var ziel := l2.global_position + Vector3.UP * 0.6
		t = 0.0
		while t < 6.0 and not f.tropfen.any(func(y) -> bool: return y.p.distance_to(ziel) < 0.45):
			await physics_frame
			t += 1 / 60.0
		f.zuenden(ziel, 0.45)
		for k in 60: await physics_frame
		an += int(l2.brennt)
		l2.queue_free()
		leer()
		await physics_frame
	say(an == 6, "ein brennender Tropfen zuendet das Leck: %d von 6" % an)
	leck.zuenden()
	for k in 200: await physics_frame
	var us := 0
	for k in 300:
		await physics_frame
		var a := Time.get_ticks_usec()
		f._physics_process(1 / 60.0)
		us = maxi(us, Time.get_ticks_usec() - a)
	say(f.tropfen.size() <= Feuer.MOST and us < 6000, "%d Tropfen, hoechstens %.1f ms je Bild" % [f.tropfen.size(), us / 1000.0])
	leck.queue_free()
	for k in 1500: await physics_frame
	say(not f.tropfen.any(func(y) -> bool: return y.brennt), "ist das Leck zu, geht das Feuer von selbst aus (%d Tropfen uebrig)" % f.tropfen.size())
	# 9 Stichflamme: Wand, Russ, Marder, Teile, Ende, Vakuum
	leer()
	var l3 := Leck.neu(m.level, Vector3(-2.6, 0.9, -5.5), Vector3(0.75, 1, 0.15).normalized(), "sprit")
	for k in 5: await physics_frame
	l3.zuenden()
	var sf := l3.flamme
	var ding := Loot.make("sp_kiste", "Kiste", 6.0, 0)
	ding.position = l3.global_position + l3.global_basis.y * 1.2
	m.level.add_child(ding)
	var gebrannt := false
	for k in 120:
		await physics_frame
		gebrannt = gebrannt or ding.has_meta("zunge")
	say(sf.treffer.size() > 0 and absf(sf.treffer.position.y - 3.5) < 0.2 and sf._rand[0] > 1.0, "die Stichflamme laeuft an der Decke %.1f m weit auseinander" % sf._rand[0])
	say(gebrannt, "was im Strahl ist, brennt mit")
	var fleck: Decal = sf._russ
	say(fleck != null and fleck.albedo_mix > 0.2, "und hinterlaesst Russ")
	m.p.teleport(l3.global_position + l3.global_basis.y * 1.5, Basis.IDENTITY)
	for k in 3: await physics_frame # com gilt erst nach dem naechsten Tick
	var vor: Vector3 = m.p.com
	for k in 40: await physics_frame
	say(m.p.com.distance_to(vor) > 0.3, "sie draengt den Marder hinaus (%.1f m)" % m.p.com.distance_to(vor))
	m.p.teleport(Vector3(5.5, 2.5, 6.0), Basis.IDENTITY)
	l3.queue_free()
	for k in 300: await physics_frame
	say(not is_instance_valid(sf) and is_instance_valid(fleck) and not ding.has_meta("zunge"), "Leck zu: Flamme weg, Russ bleibt")
	var l4 := Leck.neu(m.level, Vector3(-40, 30, 40), Vector3.UP, "sprit")
	await physics_frame
	l4.zuenden()
	say(not l4.brennt, "im Vakuum zuendet kein Leck")
	l4.queue_free()
	leer()
	for y in f.tropfen:
		if not y.p.is_finite() or y.p.length() > 200.0: say(false, "Tropfen bei %s" % y.p)
	print("== feuer: %d Fehler" % bad)
	quit()

func bilder() -> void:
	m.hud.visible = false
	m.view.visible = false
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 60
	var o := Vector3(0, 0, 3)
	m.p.teleport(Vector3(-5.5, 2.5, 6.5), Basis.IDENTITY)
	var foto := func(name_: String) -> void:
		for k in 3: await process_frame
		root.get_texture().get_image().save_png("res://.tmp/feuer_%s.png" % name_)
	cam.look_at_from_position(o + Vector3(0.3, 0.25, 1.5), o)
	cam.make_current()
	f.dazu(o, Vector3.ZERO, 0.08)
	f.dazu(o + Vector3(0.62, 0.1, -0.2), Vector3.ZERO, 0.055)
	for k in 20: await physics_frame
	await foto.call("1_tropfen")
	f.zuenden(o, 0.05)
	for k in 90: await physics_frame
	await foto.call("2_still")
	leer()
	var zug := Forces.make(Forces.Kind.JET, Transform3D(Basis.looking_at(Vector3.RIGHT), o), Vector3(2, 2, 3), 3.0)
	m.level.add_child(zug)
	f.dazu(o, Vector3.ZERO, 0.08)
	f.zuenden(o, 0.1)
	for k in 150: await physics_frame
	await foto.call("3_luftzug")
	zug.queue_free()
	leer()
	var pl := Vector3(22.8, -1.1, -28)
	cam.look_at_from_position(pl + Vector3(-0.4, 0.4, 1.7), pl + Vector3(0, 0.15, 0))
	f.dazu(pl, Vector3.ZERO, 0.08)
	f.zuenden(pl, 0.1)
	for k in 150: await physics_frame
	await foto.call("4_schwerkraft")
	leer()
	cam.look_at_from_position(o + Vector3(1.6, 0.4, 3.4), o + Vector3(0, -0.6, 0))
	var leck := Leck.neu(m.level, o + Vector3(0, -2.2, 0), Vector3(0.25, 1, 0).normalized(), "sprit")
	for k in 360: await physics_frame
	await foto.call("5_leck")
	leck.zuenden()
	for k in 150: await physics_frame
	await foto.call("6_leck_brennt")
	leck.queue_free()
	for k in 150: await physics_frame
	await foto.call("7_danach")


## Stichflammen: frei, gegen eine Wand, mit Teil im Strahl, danach. Dazu die Zeit der Grafikkarte.
func flammen() -> void:
	m.hud.visible = false
	m.view.visible = false
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 70
	m.p.teleport(Vector3(5.5, 2.5, 6.0), Basis.IDENTITY)
	cam.make_current()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var foto := func(name_: String) -> void:
		var ms := 0.0
		for k in 20:
			await process_frame
			ms += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()) / 20.0
		print("%s: Grafik %.1f ms" % [name_, ms])
		root.get_texture().get_image().save_png("res://.tmp/flamme_%s.png" % name_)
	var o := Vector3(-3, -0.6, 0.5)
	cam.look_at_from_position(Vector3(-0.2, -0.4, 3.6), Vector3(-1.4, 0.8, -4))
	await foto.call("0_ohne")
	var decke := Leck.neu(m.level, Vector3(-2.6, 0.9, -5.5), Vector3(0.75, 1, 0.15).normalized(), "sprit")
	var frei := Leck.neu(m.level, Vector3(-3.6, -0.9, -3.5), Vector3(1, 0.04, 0.1).normalized(), "sprit")
	for k in 60: await physics_frame
	decke.zuenden()
	frei.zuenden()
	for k in 40: await physics_frame
	await foto.call("1_jung")
	for k in 150: await physics_frame
	var kiste := Loot.make("sp_kiste", "Kiste", 6.0, 0)
	kiste.position = Vector3(-1.8, -0.8, -3.3)
	m.level.add_child(kiste)
	for k in 40: await physics_frame
	await foto.call("2_voll")
	cam.look_at_from_position(Vector3(0.6, 1.7, -3.2), Vector3(-1.0, 3.3, -5.2))
	await foto.call("3_decke")
	cam.look_at_from_position(Vector3(0.6, -0.7, -3.2), Vector3(-3.6, -0.9, -3.5))
	await foto.call("4_von_vorn")
	cam.look_at_from_position(Vector3(-0.2, -0.4, 3.6), Vector3(-1.4, 0.8, -4))
	decke.queue_free()
	frei.queue_free()
	for k in 25: await physics_frame
	await foto.call("5_zu")
	for k in 200: await physics_frame
	await foto.call("6_russ")
	cam.look_at_from_position(Vector3(0.6, 1.7, -3.2), Vector3(-1.0, 3.3, -5.2))
	await foto.call("7_russ_nah")

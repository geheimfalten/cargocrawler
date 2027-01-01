extends SceneTree
## Schleimdose: Klecks sitzt am Ziel, Loses klebt daran, Klecks auf losem Teil, verdampfen, Spielstand. Mit Fenster Bilder: .tmp/bild/schleim.jpg
##   godot --headless --fixed-fps 60 --path . -s tools/schleimprobe.gd
const Main := preload("res://main.gd")
var m: Node
var bad := 0


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for i in n:
		await physics_frame


func ding(id: String, kg: float, at: Vector3) -> Loot:
	var l := Loot.make(id, id, kg, 10)
	l.is_module = true
	l.position = at
	m.level.add_child(l)
	return l


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	Main.ort = "neu_wasserkammer"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(60)
	for l in Loot.all.duplicate(): # freie Bahn
		if not l.freeze and l.id != "h_turnbeutel":
			l.queue_free()
	await warte(3)
	m.set_physics_process(false) # sonst zielt main.gd mit
	var o := Vector3(-1.0, 2.6, 0.2)
	m.p.teleport(o, Basis.IDENTITY)
	m.p.brake = true
	await warte(10)
	m.tool.pick(CutTool.SCHLEIM)
	var blick := Basis.looking_at(Vector3(-0.35, 0.1, -1).normalized())
	var kam: Vector3 = m.p.chest.global_position + blick.z * 1.2 + Vector3(0, 0.35, 0)
	var s: Schleimdose = m.tool.schleim
	m.tool.step(1 / 60.0, false, 0.0, kam, blick)
	s = m.tool.schleim
	var ziel := Vector3.ZERO
	for k in 40:
		m.tool.step(1 / 60.0, k > 20 and k < 24, 0.0, kam, blick)
		if k == 22:
			ziel = m.p.aim_point
		await physics_frame
	await warte(60)
	say(s.kleckse.size() == 1 and s.kleckse[0].bild.global_position.distance_to(ziel) < 0.12, "kleiner Klecks %.2f m neben dem Ziel, Radius %.3f" % [s.kleckse[0].bild.global_position.distance_to(ziel) if s.kleckse.size() else -1.0, s.kleckse[0].r if s.kleckse.size() else 0.0])
	blick = Basis.looking_at(Vector3(0.3, 0.05, -1).normalized())
	for k in 100:
		m.tool.step(1 / 60.0, k > 10 and k < 60, 0.0, kam, blick)
		await physics_frame
	await warte(40)
	say(s.kleckse.size() == 2 and s.kleckse[1].r > 0.09, "gehalten: dicker Klecks, Radius %.3f" % (s.kleckse[-1].r if s.kleckse.size() else 0.0))
	# Kern gegen den dicken Klecks
	var g := s.kleckse[-1]
	var n: Vector3 = g.bild.global_basis.y.normalized()
	var kern := ding("batteriekern", 14.0, g.bild.global_position + n * 1.0)
	kern.linear_velocity = -n * 1.2
	await warte(90)
	var kl := Kleber.bei(m.level)
	say(kl.geklebt(kern) and kern.freeze, "Batteriekern klebt am Klecks, %.2f m davon" % kern.global_position.distance_to(g.bild.global_position))
	if DisplayServer.get_name() != "headless":
		var ka := Camera3D.new()
		ka.fov = 55.0
		root.add_child(ka)
		m.hud.visible = false
		var bogen: Image
		var orte := [[o + Vector3(1.1, 0.5, 0.9), o + Vector3(0, 0, -1.2)], [m.p.limbs[1].foot + Vector3(0.35, 0.12, -0.05), m.p.limbs[1].foot], [g.bild.global_position + n * 0.35 + Vector3(-0.7, 0.45, 0), g.bild.global_position], [s.kleckse[0].bild.global_position + s.kleckse[0].bild.global_basis.y.normalized() * 0.25 + Vector3(0.12, 0.08, 0), s.kleckse[0].bild.global_position]]
		for i in 4:
			for k in 4:
				m.tool.step(1 / 60.0, false, 0.0, kam, blick)
				ka.global_position = orte[i][0]
				ka.look_at(orte[i][1])
				ka.make_current()
				await process_frame
			var b := root.get_texture().get_image()
			b.convert(Image.FORMAT_RGB8)
			if bogen == null:
				bogen = Image.create(b.get_width() * 2, b.get_height() * 2, false, Image.FORMAT_RGB8)
			bogen.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(b.get_width() * (i % 2), b.get_height() * (i / 2)))
		bogen.save_jpg("res://.tmp/bild/schleim.jpg", 0.9)
	# geloest: klebt nicht sofort wieder
	kl.loesen(kern)
	kern.linear_velocity = n * 0.6
	await warte(60)
	say(not kl.geklebt(kern), "gelöst bleibt gelöst")
	# Klecks auf losem Teil, das zur Decke fliegt
	var kiste := ding("rr_kuehlkiste", 12.0, Vector3(1.8, 3.2, -1.0))
	await warte(3)
	s.klatschen(kiste, kiste.global_position + Vector3(0, 0.33, 0), Vector3.UP, 0.12)
	kiste.linear_velocity = Vector3(0, 1.0, 0)
	await warte(150)
	print("    ", s.kleckse.map(func(k: Schleimdose.Klecks) -> Array: return [k.grund.name, k.grund.get_meta("was", ""), k.bild.global_position.snapped(Vector3.ONE * 0.01), k.r]), kl.geklebt(kiste), kiste.freeze, kiste.linear_velocity)
	say(kl.geklebt(kiste) and kiste.freeze, "Klecks auf loser Kiste: haftet an der Decke, Höhe %.2f" % kiste.global_position.y)
	# Spielstand
	var liste := Schleimdose.merken(m.level)
	var zahl := s.kleckse.size()
	for k in s.kleckse:
		k.bild.queue_free()
	await warte(3)
	Schleimdose.laden(m.level, liste)
	await warte(5)
	say(liste.size() == 2 and s.kleckse.size() == 2, "Spielstand: %d von %d Klecksen gemerkt, %d wieder da" % [liste.size(), zahl, s.kleckse.size()])
	# verdampfen
	var weg := s.kleckse[0].bild.global_position
	for k in 40:
		m.p.beam_on = true
		m.p.beam_from = weg + Vector3(0, 0.5, 0)
		m.p.beam_to = weg - Vector3(0, 0.5, 0)
		s._verdampft(s.kleckse[0], 1 / 60.0)
	await warte(3)
	say(s.kleckse[0].hitze > 0.25 or s.kleckse.size() == 1, "Plasmastrahl verdampft den Klecks")
	print("== Schleim: %d Fehler" % bad)
	quit()

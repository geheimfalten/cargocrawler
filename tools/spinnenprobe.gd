extends SceneTree
## Spinne: stehen, laufen, Wand hinauf, aufsitzen, abspringen. Mit Fenster auch Bilder: .tmp/bild/spinne.jpg
##   godot --path . --position -4000,0 --resolution 960x540 -s tools/spinnenprobe.gd
const Main := preload("res://main.gd")
var m: Node
var kam: Camera3D
var bogen: Image
var nr := 0
var bad := 0


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func knips(s: Spinne) -> void:
	if DisplayServer.get_name() == "headless":
		return
	kam.make_current()
	kam.position = s.global_position + (s.oben * 1.3 + s.global_basis.x * 1.9 - s.global_basis.z * 2.6)
	kam.look_at(s.global_position, s.oben)
	for k in 3:
		await process_frame
	var g := root.get_texture().get_image()
	g.convert(Image.FORMAT_RGB8)
	if bogen == null:
		bogen = Image.create(g.get_width() * 3, g.get_height() * 2, false, Image.FORMAT_RGB8)
	bogen.blit_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(g.get_width() * (nr % 3), g.get_height() * (nr / 3)))
	nr += 1


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	Main.ort = "wrack"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	kam = Camera3D.new()
	kam.fov = 65.0
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	await warte(30)
	m.hud.visible = false
	var s := Spinne.setzen(m.level, Vector3(-2.5, -2.5, 0.5))
	s.probe = true
	await warte(120)
	say(s.halt >= 7 and s.linear_velocity.length() < 0.1, "steht auf %d Beinen, Tempo %.2f" % [s.halt, s.linear_velocity.length()])
	await knips(s)
	var a := s.global_position
	s.wunsch = Vector3(0, 0, -1)
	await warte(75)
	say(a.distance_to(s.global_position) > 1.2, "in 1,25 s %.1f m gelaufen, Halt %d" % [a.distance_to(s.global_position), s.halt])
	await knips(s)
	# weiter: Richtung bleibt laengs der Flaeche, die Wand hinauf
	var kipp := 0.0
	var weg := 0.0
	var min_h := 9
	for k in 600:
		var n := s.global_position
		s.wunsch = (-s.global_basis.z).slide(s.oben).normalized()
		await physics_frame
		weg += n.distance_to(s.global_position)
		kipp = maxf(kipp, rad_to_deg(s.oben.angle_to(Vector3.UP)))
		min_h = mini(min_h, s.halt)
		if k in [130, 260]:
			await knips(s)
	say(kipp > 70.0, "Wand hinauf: %.0f Grad gekippt, %.1f m Weg, Halt nie unter %d" % [kipp, weg, min_h])
	s.wunsch = Vector3.ZERO
	await warte(60)
	s.probe = false
	m.p.teleport(s.global_position + s.oben * 1.6, s.global_basis)
	s.aufsitzen(m.p)
	await warte(90)
	say(m.p.chest.global_position.distance_to(s.global_transform * Spinne.SATTEL) < 0.15 and m.reitet == s, "Figur sitzt, %.2f m neben dem Sattel" % m.p.chest.global_position.distance_to(s.global_transform * Spinne.SATTEL))
	await knips(s)
	s.probe = true
	for k in 90:
		s.wunsch = (-s.global_basis.z).slide(s.oben).normalized()
		await physics_frame
	say(m.p.chest.global_position.distance_to(s.global_transform * Spinne.SATTEL) < 0.3 and m.p.tension > 0.7, "reitet mit, Abstand %.2f, Spannung %.2f" % [m.p.chest.global_position.distance_to(s.global_transform * Spinne.SATTEL), m.p.tension])
	await knips(s)
	s.schlaff = true
	var tr := s.linear_velocity
	await warte(80)
	var fern := 0.0
	for q in s.beine:
		fern = maxf(fern, q.fuss.distance_to(s.global_transform * q.huefte))
	say(s.halt == 0 and fern < 1.75 and m.reitet == s, "schlaff: kein Bein hält, längstes %.2f m, treibt %.2f m/s, Reiter bleibt" % [fern, s.linear_velocity.length()])
	s.schlaff = false
	s.wunsch = Vector3.ZERO
	await warte(240)
	say(s.halt >= 5, "wieder angespannt: Halt mit %d Beinen" % s.halt)
	# freier Raum: kein Schub aus dem Nichts
	m.p.brake = true # wie im Spiel beim Reiten
	for schlaff: bool in [true, false]:
		s.schlaff = schlaff
		s.global_position = Vector3(0, 400, 0)
		s.linear_velocity = Vector3(1, 0, 0)
		s.angular_velocity = Vector3.ZERO
		m.p.teleport(s.sattel(), s.global_basis)
		await warte(5)
		var v0 := s.linear_velocity
		await warte(240)
		say(s.linear_velocity.distance_to(v0) < 0.05 and m.reitet == s, "frei, %s: Tempo %.2f -> %.2f m/s in 4 s, Masse %.0f kg, Sattel %.2f m" % ["schlaff" if schlaff else "Flug", v0.length(), s.linear_velocity.length(), s.mass, m.p.chest.global_position.distance_to(s.sattel())])
	var p0 := s.linear_velocity * s.mass
	s.absteigen()
	var p1: Vector3 = s.linear_velocity * s.mass + m.p.chest.linear_velocity * m.p.bau.kg
	say(p0.distance_to(p1) < 5.0, "Absteigen: Schwung %.0f -> %.0f Ns, Spinne %.2f m/s" % [p0.length(), p1.length(), s.linear_velocity.length()])
	await warte(30)
	say(m.reitet == null, "abgestiegen, Spuren %d, Löcher %d" % [s._spuren, s.loecher])
	if bogen:
		bogen.save_jpg("res://.tmp/bild/spinne.jpg", 0.9)
	print("== Spinne: %d Fehler" % bad)
	quit()

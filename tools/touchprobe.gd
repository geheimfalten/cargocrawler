extends SceneTree
## Laesst sich die Figur mit den Fingern steuern? Echte Touch-Ereignisse im Bewegungsparcours und im Werftschiff.
##   godot --headless --fixed-fps 60 --path . -s tools/touchprobe.gd
var m: Node
var t: Node
var fehler := 0


func ok(s: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + s)


func f(n: int) -> void:
	for k in n:
		await physics_frame
		await process_frame


func finger(i: int, at: Vector2, unten: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = unten
	root.push_input(e, true)


func zieh(i: int, von: Vector2, nach: Vector2, schritte := 10) -> void:
	for k in schritte:
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = von.lerp(nach, (k + 1.0) / schritte)
		e.relative = (nach - von) / schritte
		root.push_input(e, true)
		await f(1)


func knopf(id: String) -> Vector2:
	for k in t._knoepfe:
		if k.id == id:
			return k.at
	return Vector2.INF


func tipp(id: String) -> void:
	var at := knopf(id)
	if at == Vector2.INF:
		ok("Knopf %s fehlt" % id, false)
		return
	finger(5, at, true)
	await f(4)
	finger(5, at, false)
	await f(4)


func _initialize() -> void:
	_los()


func _los() -> void:
	t = root.get_node_or_null("Touch")
	if t == null:
		t = load("res://touch.gd").new()
		t.name = "Touch"
		root.add_child(t)
	change_scene_to_file("res://parcours/parcours.tscn")
	await f(40)
	m = current_scene
	var s: Vector2 = t._flaeche.size
	finger(0, Vector2(s.x * 0.7, s.y * 0.4), true)
	finger(0, Vector2(s.x * 0.7, s.y * 0.4), false)
	await f(4)
	Maus.modus = Input.MOUSE_MODE_CAPTURED
	await f(4)
	ok("Touch erkannt, Knöpfe da: %d" % t._knoepfe.size(), Maus.touch and t._spielt() and t._knoepfe.size() >= 6)
	var p: Player = m.p
	# laufen
	var von := Vector2(150, s.y - 150)
	var o := p.com
	finger(0, von, true)
	await zieh(0, von, von + Vector2(0, -60), 6)
	await f(70)
	var weg := p.com - o
	var vor: Vector3 = -m.cam.global_basis.z
	ok("Stick nach vorn: %.1f m, %d %% davon geradeaus" % [weg.length(), roundi(weg.normalized().dot(vor) * 100.0)], weg.length() > 0.8 and weg.normalized().dot(vor) > 0.9)
	# halb gedrueckt laeuft er langsamer
	var voll := p.vel.length()
	await zieh(0, von + Vector2(0, -60), von + Vector2(0, -28), 4)
	await f(60)
	ok("halber Ausschlag ist langsamer: %.1f statt %.1f m/s" % [p.vel.length(), voll], p.vel.length() < voll * 0.85)
	# loslassen: bleibt stehen
	await zieh(0, von + Vector2(0, -28), von + Vector2(0, -70), 3)
	await f(30)
	var v0 := p.vel.length()
	o = p.com
	finger(0, von, false)
	await f(75)
	ok("loslassen: aus %.1f m/s nach %.2f m auf %.2f m/s, %d Pfoten halten" % [v0, p.com.distance_to(o), p.vel.length(), p.planted()], p.vel.length() < 0.25 and p.com.distance_to(o) < 1.2)
	# im Sprint loslassen: abspringen
	o = p.com
	finger(0, von, true)
	await zieh(0, von, von + Vector2(0, 112), 5)
	await f(40)
	var sprint := p.vel.length()
	finger(0, von, false)
	await f(25)
	ok("aus dem Sprint losgelassen fliegt er weiter: %.1f, dann %.1f m/s" % [sprint, p.vel.length()], p.vel.length() > sprint * 0.6)
	await f(120)
	# zur Seite
	o = p.com
	finger(0, von, true)
	await zieh(0, von, von + Vector2(-65, 0), 5)
	await f(50)
	finger(0, von, false)
	weg = p.com - o
	ok("Stick nach links: %.1f m" % weg.dot(-m.cam.global_basis.x), weg.dot(-m.cam.global_basis.x) > 0.3)
	await f(60)
	# umsehen: langsam genau, schnell weit
	var b := Vector2(s.x * 0.68, s.y * 0.45)
	var q0: Vector3 = -m.cam.rot.z
	finger(1, b, true)
	await zieh(1, b, b + Vector2(120, 0), 40)
	var langsam := q0.angle_to(-m.cam.rot.z)
	finger(1, b, false)
	await f(3)
	q0 = -m.cam.rot.z
	finger(1, b, true)
	await zieh(1, b, b + Vector2(120, 0), 4)
	var schnell := q0.angle_to(-m.cam.rot.z)
	finger(1, b, false)
	ok("120 Einheiten wischen: langsam %d Grad, schnell %d Grad" % [roundi(rad_to_deg(langsam)), roundi(rad_to_deg(schnell))], langsam > 0.2 and schnell > langsam * 1.4)
	# laufen und umsehen zugleich
	o = p.com
	q0 = -m.cam.rot.z
	finger(0, von, true)
	await zieh(0, von, von + Vector2(0, -60), 4)
	finger(1, b, true)
	await zieh(1, b, b + Vector2(-140, 0), 20)
	await f(20)
	ok("beide Daumen zugleich: %.1f m gelaufen, %d Grad gedreht" % [p.com.distance_to(o), roundi(rad_to_deg(q0.angle_to(-m.cam.rot.z)))], p.com.distance_to(o) > 0.25 and q0.angle_to(-m.cam.rot.z) > 0.25)
	finger(0, von, false)
	finger(1, b, false)
	await f(70)
	# zwei Finger rollen
	var x0: Vector3 = m.cam.rot.x
	finger(1, b, true)
	finger(2, b + Vector2(120, 0), true)
	await f(1)
	for k in 20:
		var w := deg_to_rad(3.0 * (k + 1))
		var e := InputEventScreenDrag.new()
		e.index = 2
		e.position = b + Vector2.from_angle(w) * 120.0
		root.push_input(e, true)
		await f(1)
	ok("zwei Finger verdreht: %d Grad gerollt" % roundi(rad_to_deg(x0.angle_to(m.cam.rot.x))), x0.angle_to(m.cam.rot.x) > 0.12)
	finger(1, b, false)
	finger(2, b, false)
	await tipp("mehr")
	ok("Mehr öffnet die Tafel", t._tafel == "mehr" and t._knoepfe.size() > 3)
	await tipp("zu")
	# --- Werftschiff: Werkzeuge
	(load("res://main.gd") as GDScript).set("ort", "werftschiff")
	change_scene_to_file("res://main.tscn")
	await f(60)
	m = current_scene
	Maus.modus = Input.MOUSE_MODE_CAPTURED
	await f(6)
	p = m.p
	ok("im Schiff sind alle Knöpfe da: %d" % t._knoepfe.size(), knopf("schneiden") != Vector2.INF and knopf("greifen") != Vector2.INF and knopf("benutzen") != Vector2.INF)
	var c := knopf("schneiden")
	finger(3, c, true)
	await f(12)
	var an: bool = m.cut_down and p.cutting
	q0 = -m.cam.rot.z
	await zieh(3, c, c + Vector2(-70, 0), 12)
	ok("Schneiden halten schneidet, Ziehen am Knopf bewegt den Strahl um %d Grad" % roundi(rad_to_deg(q0.angle_to(-m.cam.rot.z))), an and q0.angle_to(-m.cam.rot.z) > 0.08)
	finger(3, c, false)
	await f(4)
	ok("losgelassen, aus", not m.cut_down)
	await tipp("werkzeug")
	await tipp("t2")
	ok("Werkzeug gewählt: %s" % CutTool.NAMES[m.tool.mode], m.tool.mode == CutTool.RECT and t._tafel == "")
	var l := Loot.make("sp_kiste", "Kiste", 3.0, 0)
	l.position = p.chest.global_position - m.cam.global_basis.z * 1.0
	m.level.add_child(l)
	await f(12)
	await tipp("greifen")
	await f(20)
	ok("Greifen nimmt das Teil: %s" % (p.held.title if p.held else "-"), p.held != null)
	if p.held:
		await tipp("werfen")
		await f(10)
		ok("Werfen wirft es", p.held == null)
	await tipp("mehr")
	await tipp("t0")
	await f(10)
	ok("Katalog geht auf, das Spiel nimmt keine Finger mehr", m.katalog.offen and not t._spielt())
	await tipp("zu")
	await f(10)
	ok("und wieder zu", not m.katalog.offen and t._spielt())
	# Einstellpult
	var w: Stellwerk = m.level.netz
	var g: Netz.Geraet = null
	for x: Netz.Geraet in w.geraete.values():
		if w.einstellungen(x).size() and x.pult == "" and is_instance_valid(x.node) and (g == null or x.node.global_position.distance_to(p.com) < g.node.global_position.distance_to(p.com)):
			g = x
	p.teleport(g.node.global_position + (p.com - g.node.global_position).limit_length(1.8), Basis.IDENTITY)
	await f(3)
	w.bedienen(g)
	await f(4)
	var da: bool = w.offen and not t._spielt() and knopf("re") != Vector2.INF
	var key: String = w.einstellungen(g)[0][0]
	var wert := w.wert(g, key)
	await tipp("re")
	var neu := w.wert(g, key)
	if neu == wert:
		await tipp("li")
		neu = w.wert(g, key)
	await tipp("zu")
	ok("Einstellpult: Pfeile verstellen %s, %s von %d auf %d, dann zu" % [g.titel, key, wert, neu], da and neu != wert and not w.offen and t._spielt())
	# Figurenauswahl
	await tipp("figur")
	await f(6)
	var wahl: Auswahl = m.view._auswahl
	var auf: bool = wahl != null and wahl.offen and knopf("ok") != Vector2.INF
	await tipp("re")
	await tipp("ok")
	await f(20)
	ok("Figurenauswahl: auf, eins weiter, OK. Jetzt: %s" % Figure.STECKBRIEF[Figure.wahl()].name, auf and Figure.wahl() == "jung" and not wahl.offen and t._spielt())
	# echte Maus schaltet zurueck
	var k := InputEventMouseButton.new()
	k.button_index = MOUSE_BUTTON_LEFT
	k.pressed = true
	root.push_input(k, true)
	await f(2)
	ok("ein Mausklick schaltet Touch wieder ab", not Maus.touch and not t.visible)
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))

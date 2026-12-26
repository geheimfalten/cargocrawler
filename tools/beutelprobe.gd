extends SceneTree
## Rucksack und Bergenetz pruefen: godot --path . -s tools/beutelprobe.gd -- [bilder=ORDNER]
var fehler := 0
var ordner := ""
var m: Node
var r: Node


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="):
			ordner = a.trim_prefix("bilder=")
	_los()


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func bild(n: String) -> void:
	if ordner != "" and DisplayServer.get_name() != "headless":
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


func ding(id: String, titel: String, kg: float, wert: int, at: Vector3, modul := false) -> Loot:
	var l := Loot.make(id, titel, kg, wert)
	l.is_module = modul
	l.position = at
	m.level.add_child(l)
	return l


func hin(at: Vector3, d: Vector3) -> void:
	m.p.teleport(at, Basis.looking_at(d), Vector3.ZERO)
	m.cam.rot = Basis.looking_at(d)


## Weg nach 0,75 s Schub im freien All, nur mit der Duese.
func schub() -> float:
	hin(Vector3(-40, 45, 60), Vector3(0, 0, -1))
	await warte(40)
	if r.auf: # beide aus dem Stand
		r.beutel.linear_velocity = Vector3.ZERO
	for q: RigidBody3D in [m.p.chest, m.p.pelvis]:
		q.linear_velocity = Vector3.ZERO
	await warte(2)
	var a: Vector3 = m.p.com
	m.p.move = Vector3(0, 0, -1)
	await warte(45)
	m.p.move = Vector3.ZERO
	return (m.p.com - a).length()


func druck(c: Key) -> void:
	for an: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = c
		e.physical_keycode = c
		e.pressed = an
		root.push_input(e)


func maus(c: MouseButton) -> void:
	for an: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = c
		e.pressed = an
		root.push_input(e)


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = true
	root.add_child(m)
	await warte(30)
	r = m.rucksack
	var da := Loot.all.filter(func(l: Loot) -> bool: return l.id == "h_turnbeutel")
	ok("genau ein Turnbeutel, im Crewtrakt am Haken", da.size() == 1 and Hideout.TRACT.has_point(da[0].global_position - Hideout.AT))
	r.taste(KEY_T)
	ok("ohne Beutel sagt T, wo einer hängt", String(m.hud.msg).contains("Crewtrakt"))
	var ohne: float = await schub()
	var b: Loot = da[0]
	hin(Vector3(-1.5, 0.3, 2.0), Vector3(0, 0, -1))
	for k in 5: # vom Haken im Crewtrakt herholen
		b.global_position = m.p.chest.global_position + Vector3(0, -0.2, -0.7)
		b.linear_velocity = Vector3.ZERO
		await warte(1)
	m.p.grab(b, b.size)
	await warte(20)
	ok("er liegt in der Pfote", m.p.held == b)
	r.taste(KEY_T)
	await warte(40)
	ok("T setzt ihn auf", r.auf and b.global_position.distance_to(r._sitz().origin) < 0.12)
	await bild("b1_ruecken")
	m.cam.rot = Basis.looking_at(Vector3(-0.75, -0.55, -0.55).normalized())
	await warte(25)
	await bild("b2_ruecken_schraeg")

	# Einstecken: Einzelstuecke, Stapel, zu Grosses, voll
	var hier: Vector3 = m.p.com + Vector3(0, 0.2, -1.0)
	var q := {}
	for d: Dictionary in m.level._items:
		q[d.id] = d
	var n0 := Loot.all.size()
	for id: String in ["j_platine_defekt", "j_kopfhoerer", "j_ventil", "j_antenne", "h_walkman"]:
		var l := ding(id, String(q[id].name) if q.has(id) else "Kassettenspieler", float(q[id].gewicht) if q.has(id) else 0.3, int(q[id].wert) if q.has(id) else 24, hier)
		if not q.has(id):
			l.note = "Seite B."
			l.owner_name = "S. Falk"
		await warte(2)
		ok("steckt %s ein" % l.title, r.einstecken(l))
	await warte(110)
	ok("die Teile sind aus der Welt verschwunden", Loot.all.size() == n0 and r.inhalt.all(func(x: Dictionary) -> bool: return x.teile[0].get_parent() == null))
	var f0: int = r.felder()
	for k in 3:
		r.einstecken(ding("j_sicherung_durch", "Durchgebrannte Sicherung", 0.02, 5, hier))
	await warte(20)
	ok("gleiche Teile stapeln sich", r.felder() == f0 + 1)
	var kern := ding("batteriekern", "Asterion Batteriekern B-1", 14, 90, hier, true)
	await warte(2)
	ok("ein Batteriekern ist zu groß", not r.einstecken(kern) and Loot.all.has(kern))
	kern.queue_free()
	print("  Felder %d, Gewicht %.2f kg" % [r.felder(), b.mass])
	ok("Gewicht stimmt", absf(b.mass - (r._leer_kg + r.ladung())) < 0.001)
	r.oeffnen()
	await warte(10)
	await bild("b3_offen")
	r.waehlen(2)
	await warte(5)
	await bild("b4_gewaehlt")
	var titel: String = r.inhalt[r.wahl].teile[0].title
	var l2: Loot = r.herausnehmen()
	await warte(30)
	ok("%s kommt wieder in die Pfote" % titel, m.p.held == l2 and l2.title == titel and l2.global_position.distance_to(m.p.com) < 1.2 and Loot.all.has(l2))
	ok("und wieder hinein", r.einstecken(l2) and m.p.held == null)
	await warte(20)
	r.zu()
	var voll := 0
	for k in 20:
		var x := ding("j_visier", "Gesprungenes Helm-Visier", 0.4, 9, hier)
		await warte(1)
		if not r.einstecken(x):
			voll += 1
			x.queue_free()
	ok("irgendwann ist er voll", voll > 0 and r.felder() <= 12)
	await warte(20)

	# Echte Tasten: C oeffnet, Mausrad waehlt, Linksklick nimmt heraus, T steckt wieder ein
	m.bot = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	druck(KEY_C)
	ok("Taste C öffnet", r.offen)
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var tiefe: float = m.p.beam_depth
		var soll: int = (r.wahl + 1) % r.inhalt.size()
		maus(MOUSE_BUTTON_WHEEL_DOWN)
		ok("Mausrad wählt und lässt die Schnitttiefe in Ruhe", r.wahl == soll and m.p.beam_depth == tiefe)
		maus(MOUSE_BUTTON_LEFT)
		ok("Linksklick nimmt heraus", m.p.held != null)
		await warte(10)
		druck(KEY_T)
		ok("Taste T steckt wieder ein", m.p.held == null)
		await warte(20)
	druck(KEY_C)
	ok("Taste C schließt", not r.offen)
	m.bot = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Gewicht bremst
	var leicht: float = await schub()
	b.mass = 45.0
	var schwer: float = await schub()
	r._wiegen()
	print("  Weg nach 0,75 s Schub: ohne Beutel %.2f m, mit Beutel (%.1f kg) %.2f m, mit 45 kg %.2f m" % [ohne, b.mass, leicht, schwer])
	ok("schwere Last macht langsam, leichte kaum", schwer < leicht * 0.8 and leicht > ohne * 0.85)
	ok("er sitzt noch", r.auf)

	# Haengenbleiben: Beutel wird festgehalten, der Marder fliegt weiter
	hin(Vector3(-1.5, 0.3, 5.5), Vector3(0, 0, -1))
	await warte(20)
	b.freeze = true
	m.p.move = Vector3(0, 0, -1)
	m.p.sprint = true
	await warte(90)
	m.p.move = Vector3.ZERO
	m.p.sprint = false
	b.freeze = false
	ok("bleibt er hängen, rutscht er ab und der Inhalt bleibt drin", not r.auf and r.inhalt.size() > 0 and Loot.all.has(b))
	await warte(30)
	m.hud.target = b
	r.taste(KEY_T)
	ok("wieder aufgesetzt", r.auf)
	await warte(20)

	# Offen und ein harter Stoss
	var stueck: int = r.inhalt.reduce(func(a: int, x: Dictionary) -> int: return a + x.teile.size(), 0)
	r.oeffnen()
	var vorher := Loot.all.size()
	m.p.impact.emit(3.0, m.p.com)
	await warte(3)
	ok("bei offenem Beutel fliegen %d Teile heraus" % stueck, r.inhalt.is_empty() and Loot.all.size() == vorher + stueck and not r.offen)
	await warte(20)
	await bild("b5_ausgeschuettet")

	# Bergenetz
	var netz: Vector3 = Level.NET.get_center()
	m.hud.credits = 0
	m.hud.done.clear()
	ding("j_platine_defekt", "Defekte Platine", 0.2, 16, netz)
	await warte(40)
	ok("das Netz zahlt den halben Wert", m.hud.credits == 8)
	var t1 := ding("navcomputer", "Vektra Navigationscomputer NC-1", 9, 380, netz, true)
	await warte(40)
	ok("das erste Schiffsteil bleibt, ohne Geld", m.hud.credits == 8 and m.hud.done.has("navcomputer") and is_instance_valid(t1))
	ding("navcomputer", "Vektra Navigationscomputer NC-1", 9, 380, netz + Vector3(0.8, 0.8, 0), true)
	await warte(60)
	ok("das zweite wird verkauft, das erste bleibt", m.hud.credits == 198 and is_instance_valid(t1))
	var e := ding("h_walkman", "Kassettenspieler", 0.3, 24, netz + Vector3(-0.8, 0, 0))
	e.note = "Seite B."
	await warte(60)
	ok("Erinnerungsstücke kauft es nicht", m.hud.credits == 198 and is_instance_valid(e) and Loot.all.has(e))
	# Beutel ins Netz halten
	m.hud.credits = 0
	for id: String in ["j_platine_defekt", "j_ventil"]:
		r.einstecken(ding(id, String(q[id].name), 0.3, 10, m.p.com + Vector3(0, 0, -0.8)))
	var w := ding("h_walkman", "Kassettenspieler", 0.3, 24, m.p.com + Vector3(0, 0, -0.8))
	w.note = "Seite B."
	r.einstecken(w)
	r.einstecken(ding("r_drahtspule", "Drahtspule", 1.2, 12, m.p.com + Vector3(0, 0, -0.8)))
	await warte(20)
	r.absetzen(false)
	b.global_position = netz
	b.linear_velocity = Vector3.ZERO
	await warte(60)
	ok("Beutel im Netz: verkauft zwei Teile, Erinnerung und Flickzeug bleiben (%d Cr)" % m.hud.credits, m.hud.credits == 10 and r.inhalt.size() == 2 and Loot.all.has(b))
	# Beutel zerstoert
	b.global_position = Vector3(-3, 0.3, 4)
	await warte(5)
	var z := Loot.all.size()
	b.queue_free()
	await warte(5)
	ok("ist der Beutel zerstört, treibt sein Inhalt dort", r.beutel == null and Loot.all.size() == z - 1 + 2)
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

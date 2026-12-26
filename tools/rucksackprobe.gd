extends SceneTree
## Rucksack an der Figur: Sitz, Schwingen, Einstecken, Gewicht. godot --path . -s tools/rucksackprobe.gd -- [jung|schneckenkatze] [bilder=ORDNER]
var fehler := 0
var ordner := ""
var m: Node
var r: Node
var k: Camera3D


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


## Kamera in der Brust der Figur, sie faehrt mit.
func sicht(von: Vector3, nach: Vector3) -> void:
	var c: Transform3D = m.p.chest.global_transform
	k.look_at_from_position(c * von, c * nach, c.basis.y)


func bild(n: String) -> void:
	if ordner == "" or DisplayServer.get_name() == "headless":
		return
	k.make_current()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


func ding(id: String, titel: String, kg: float) -> Loot:
	var l := Loot.make(id, titel, kg, 10)
	l.position = m.p.chest.global_transform * Vector3(-0.1, -0.1, -0.7)
	m.level.add_child(l)
	return l


## Weg und Tempo nach t Ticks Vollgas aus dem Stand, weit draussen.
func lauf(t: int, rennen: bool) -> float:
	m.p.teleport(Vector3(-40, 45, 60), Basis.IDENTITY, Vector3.ZERO)
	await warte(30)
	m.p.sprint = rennen
	m.p.move = Vector3(0, 0, -1)
	await warte(t)
	var v: float = m.p.vel.length()
	m.p.move = Vector3.ZERO
	m.p.sprint = false
	return v


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(20)
	r = m.rucksack
	k = Camera3D.new()
	k.fov = 42
	root.add_child(k)
	m.hud.visible = false
	var g: float = m.p.bau.gross
	var at := Vector3(0.0, 0.5, 5.6)
	for f in 30:
		m.p.teleport(at, Basis(Vector3.UP, 0.4), Vector3.ZERO)
		await physics_frame
	for l in Loot.all:
		if l.id == "h_turnbeutel":
			r.aufsetzen(l)
			break
	await warte(30)
	ok("Rucksack sitzt, eigenes Netz ist versteckt", r.auf and r.sack.visible and not r.beutel.mesh_i.visible)
	sicht(Vector3(-1.0, 0.9, 1.15) * g, Vector3(0, 0.08, 0.1) * g)
	await bild("a_leer")
	sicht(Vector3(1.55, 0.25, 0.15) * g, Vector3(0, 0.08, 0.12) * g)
	await bild("b_seite")
	# Einstecken, Bild fuer Bild
	var l := ding("j_datapad", "Datapad", 0.4)
	m.p.grab(l, l.size)
	await warte(25)
	sicht(Vector3(-1.05, 0.75, -0.75) * g, Vector3(0, 0.1, 0.0) * g)
	r.taste(KEY_T)
	ok("Teil zählt sofort zum Inhalt", r.felder() == 2 and r.sack.bewegt())
	var marken := [0.12, 0.33, 0.5, 0.66, 0.78, 0.9]
	Engine.time_scale = 0.06 # Zeitlupe, sonst ist die Pfote beim Abspeichern schon weiter
	for i in marken.size():
		while r.sack._t < marken[i]:
			await process_frame
			sicht(Vector3(-1.05, 0.75, -0.75) * g, Vector3(0, 0.1, 0.0) * g)
		await bild("c_stopfen_%d" % i)
	Engine.time_scale = 1.0
	await warte(40)
	ok("danach ist es verschwunden und die Pfote frei", l.get_parent() == null and not r.sack.bewegt() and m.view.geste_k < 0)
	# Schwingen: Ruck zur Seite
	m.p._impulse(m.p.chest.global_basis * Vector3(2.4, 0.8, 0) * m.p.bau.kg)
	await warte(7)
	sicht(Vector3(-0.8, 1.0, 1.0) * g, Vector3(0, 0.12, 0.12) * g)
	await bild("d_ruck")
	var s: Node = r.sack
	var weit: float = (s._haken.richtung() as Vector3).angle_to(s._x.basis * s._haken.ruhe)
	ok("Anhänger schlenkert (%d Grad)" % roundi(rad_to_deg(weit)), weit > 0.12)
	await warte(420)
	var h: Vector3 = s._x.basis * s._haken.ruhe * s._haken.lang * s._haken.k + Forces.accel_at(s._x.origin) # Feder und Sog zusammen
	weit = (s._haken.richtung() as Vector3).angle_to(h)
	print("  Sog am Rucksack %.1f m/s2" % Forces.accel_at(s._x.origin).length())
	ok("und beruhigt sich wieder (%d Grad)" % roundi(rad_to_deg(weit)), weit < 0.35)
	# Gewicht
	var leicht: float = await lauf(120, false)
	var leicht_s: float = await lauf(150, true)
	for i in 9:
		r.einstecken(ding("r_kleinmotor", "Kleinmotor %d" % i, m.p.bau.kg * 0.08))
		await warte(6)
	await warte(60)
	print("  beladen %.2f, Stufe %s, Ruecken %.1f kg" % [m.p.beladen(), r.STUFEN[r._stufe][1], m.p.ruecken_kg])
	var schwer: float = await lauf(120, false)
	var schwer_s: float = await lauf(150, true)
	print("  Tempo leer %.2f, voll %.2f m/s; Sprint leer %.2f, voll %.2f m/s" % [leicht, schwer, leicht_s, schwer_s])
	ok("mit Last langsamer", schwer < leicht * 0.9 and schwer_s < leicht_s * 0.85)
	for f in 40:
		m.p.teleport(at, Basis(Vector3.UP, 0.4), Vector3.ZERO)
		await physics_frame
	sicht(Vector3(-1.0, 0.9, 1.15) * g, Vector3(0, 0.08, 0.1) * g)
	await bild("e_voll")
	Ausruestung.nimm("tragegestell")
	await warte(10)
	await bild("g_gestell")
	r.oeffnen()
	await warte(30)
	sicht(Vector3(-0.75, 0.8, -0.65) * g, Vector3(0, 0.15, 0.05) * g)
	r._auslage.visible = false
	await bild("f_offen")
	r.zu()
	m.hud.visible = true
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

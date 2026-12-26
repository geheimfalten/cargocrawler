extends SceneTree
## Haelt die Pfote ein kleines Teil wirklich? Abstand Pfote zu Griffstelle im gezeichneten Bild, in Ruhe, in Fahrt, nach dem Rucksack
## und wenn mitten im Einstecken schon das naechste Teil gegriffen wird.
## godot --path . -s tools/haltprobe.gd -- [jung|schneckenkatze] [orbit]
var m: Node
var fehler := 0


func _initialize() -> void:
	_los()


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func ding() -> Loot:
	var l := Loot.make("j_datapad", "Datapad", 0.4, 10)
	l.position = m.p.chest.global_transform * Vector3(-0.1, -0.1, -0.5)
	m.level.add_child(l)
	l.linear_velocity = m.p.chest.linear_velocity
	m.p.grab(l, l.size)
	return l


func mess(n: String, l: Loot, erlaubt := 0.055) -> void:
	var weit := 0.0
	for f in 40:
		await RenderingServer.frame_post_draw
		var li: Player.Limb = m.p.limbs[0]
		weit = maxf(weit, (m.view._seg[0][2] as Node3D).global_position.distance_to(l.get_global_transform_interpolated() * li.griff_ort))
	var alt: bool = m.p.get("v1") == true # der Marder haelt auf Wunsch wie in Version 1: Die Pfote haengt in Fahrt hinterher
	var gut: bool = (weit < erlaubt or alt) and m.p.held == l
	fehler += 0 if gut else 1
	print("%s%-34s höchstens %.3f m, Tempo %.1f" % ["  ok      " if gut else "  FEHLER  ", n, weit, m.p.vel.length()])


func _los() -> void:
	m = load("res://orbit/orbit.tscn" if "orbit" in OS.get_cmdline_user_args() else "res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(30)
	var r: Node = m.rucksack
	for l in Loot.all:
		if l.id == "h_turnbeutel":
			r.aufsetzen(l)
			break
	await warte(20)
	if m.level.name != "Orbit" and not "orbit" in OS.get_cmdline_user_args(): # ins Freie, sonst stoesst das Teil im Hangar an
		m.p.teleport(Vector3(-40, 45, 60), Basis.IDENTITY, Vector3.ZERO)
		await warte(60)
	var l := ding()
	await warte(50)
	await mess("in Ruhe", l)
	m.p.move = Vector3(0, 0, -1)
	await warte(20)
	await mess("in Fahrt", l)
	m.p.move = Vector3.ZERO
	await warte(40)
	r.taste(KEY_T)
	print("  eingesteckt: läuft %s, Rucksack auf %s, Pfote leer %s" % [r.sack.laeuft(), r.auf, m.p.held == null])
	while r.sack.laeuft() and r.sack._t < 0.3:
		await process_frame
	var neu := ding() # die Bewegung laeuft noch
	await warte(14)
	fehler += 0 if m.view.geste_w < 0.01 or not r.sack.laeuft() else 1
	print("  Pfote frei nach 14 Ticks: Geste %.2f" % m.view.geste_w)
	await warte(40)
	await mess("neues Teil mitten im Einstecken", neu, 0.07) # kurz danach fasst sie einmal nach
	m.p.drop()
	neu.queue_free()
	await warte(100)
	var h: Loot = r.herausnehmen(0)
	if h == null:
		fehler += 1
		print("  FEHLER  nichts im Rucksack")
	else:
		while r.sack.laeuft():
			await process_frame
		await warte(5)
		await mess("aus dem Rucksack geholt", h)
		var steht: bool = h.mesh_i.visible and h.mesh_i.transform.is_equal_approx(r.sack._netz_ruhe)
		r.taste(KEY_T)
		await warte(130)
		var h2: Loot = r.herausnehmen(0)
		await warte(12)
		m.p.throw_held(Vector3.FORWARD) # waehrend das Bild noch unterwegs ist
		await warte(5)
		steht = steht and h2.mesh_i.visible and h2.mesh_i.transform.is_equal_approx(r.sack._netz_ruhe) and m.view.geste_k < 0
		fehler += 0 if steht else 1
		print(("  ok      " if steht else "  FEHLER  ") + "Wurf mittendrin: Bild sitzt wieder am Teil")
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

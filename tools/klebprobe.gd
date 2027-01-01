extends SceneTree
## Kleben: Wand, geworfen, Modul an loser Kiste, loesen, Klebstelle schneiden, Wand weg, Spielstand
##   godot --headless --fixed-fps 60 --path . -s tools/klebprobe.gd
const Main := preload("res://main.gd")
var m: Node
var bad := 0
var k: Kleber


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for i in n:
		await physics_frame


func ding(id: String, titel: String, kg: float, at: Vector3) -> Loot:
	var l := Loot.make(id, titel, kg, 10)
	l.position = at
	m.level.add_child(l)
	return l


func _initialize() -> void:
	Main.ort = "neu_wasserkammer"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(60)
	k = Kleber.bei(m.level)
	var o := Vector3(-1.6, 2.6, -0.6)
	# Decke: aus der Pfote
	var a := ding("bordcomputer", "Bordcomputer", 24.0, o)
	m.p.teleport(o + Vector3(0, -0.4, 1.2), Basis.IDENTITY)
	await warte(3)
	m.p.held = a
	print("  ", k.taste(m.p, null))
	say(k.klebrig.has(a), "Bordcomputer klebrig")
	for i in 240:
		if k.geklebt(a):
			break
		a.apply_central_force(Vector3(0, 1, 0) * a.mass * 12.0)
		await physics_frame
	await warte(30)
	var da := a.global_position
	await warte(60)
	say(k.geklebt(a) and a.freeze and m.p.held == null and a.global_position.distance_to(da) < 0.001, "haftet an der Decke, Höhe %.2f, Pfote leer" % a.global_position.y)
	# geworfen
	var b := ding("batteriekern", "Batteriekern", 14.0, o + Vector3(0, -0.8, 0))
	m.p.held = b
	k.taste(m.p, null)
	m.p.held = null
	b.linear_velocity = Vector3(0, 0, -4)
	await warte(120)
	say(k.geklebt(b) and b.freeze, "geworfen, haftet bei %s" % b.global_position.snapped(Vector3.ONE * 0.1))
	# an loser Kiste
	var kiste := ding("rr_kuehlkiste", "Kühlkiste", 12.0, Vector3(1.5, 3.0, 1.0))
	var c := ding("navcomputer", "Navigationscomputer", 9.0, Vector3(1.5, 3.9, 1.0))
	m.p.held = c
	k.taste(m.p, null)
	m.p.held = null
	c.linear_velocity = Vector3(0, -1.5, 0)
	await warte(90)
	var rel := kiste.global_transform.affine_inverse() * c.global_position
	kiste.apply_impulse(Vector3(6, 2, 4), Vector3(0.2, 0.1, 0))
	await warte(90)
	var rel2 := kiste.global_transform.affine_inverse() * c.global_position
	say(k.geklebt(c) and not c.freeze and rel.distance_to(rel2) < 0.03, "Modul an loser Kiste: reist mit, Versatz %.3f m, Tempo %.2f / %.2f" % [rel.distance_to(rel2), kiste.linear_velocity.length(), c.linear_velocity.length()])
	# loesen mit K
	var strahl := PhysicsRayQueryParameters3D.create(Vector3(-0.7, 3, 0.15), Vector3(-0.7, 7, 0.15), Player.LAYER_WORLD)
	var decke: Vector3 = m.level.get_world_3d().direct_space_state.intersect_ray(strahl).position
	print("  ", k.taste(m.p, a))
	await warte(30)
	say(not k.geklebt(a) and not a.freeze and a.mounts.is_empty(), "K löst den Bordcomputer")
	# Klebstelle durchschneiden
	var st: Kleber.Stelle = k.stellen.filter(func(s: Kleber.Stelle) -> bool: return s.l == b)[0]
	var at := st.punkt.global_position
	for i in 40:
		m.level.cutter.beam(at + Vector3(0, 0.6, 0.1), at + Vector3(0, -0.6, 0.0), i > 0, null, 1.0 / 60.0)
		await physics_frame
	await warte(20)
	say(not k.geklebt(b) and not b.freeze, "Klebstelle durchgeschnitten, Kern ist lose")
	# Spielstand
	var d := ding("batteriekern", "Batteriekern", 14.0, decke + Vector3(0, -0.25, 0))
	k.haften(d, m.level, d.global_position + Vector3(0, 0.25, 0), true)
	await warte(5)
	var q: Dictionary = m._schnitte._beute(d)
	say((q.kleb as Vector3).is_finite(), "Spielstand kennt die Klebstelle")
	d.queue_free()
	await warte(12)
	var vor := k.stellen.size()
	m._schnitte._lose_laden(q)
	await warte(5)
	say(k.stellen.size() == vor + 1 and k.stellen[-1].l.freeze, "nach dem Laden haftet es wieder")
	await warte(60)
	say(k.stellen.size() == vor + 1, "und bleibt haften")
	var luft := ding("batteriekern", "Batteriekern", 14.0, Vector3(-3.0, 2.5, 0))
	k.haften(luft, m.level, luft.global_position + Vector3(0, 0.25, 0), true)
	await warte(60)
	say(not k.geklebt(luft) and not luft.freeze, "ohne Grund dahinter fällt es ab")
	print("== Kleben: %d Fehler" % bad)
	quit()

extends SceneTree
const Main := preload("res://main.gd")
## Bewegliche Zange eines neuen Schiffs: fahren, schliessen, greifen, ein Glied durchtrennen, Strom wegnehmen.
##   godot --headless --fixed-fps 60 --path . -s tools/zangenprobe.gd -- neu_nahtfalter     (ohne speicher=)
var bad := 0


func say(ok: bool, t: String) -> void:
	if not ok:
		bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func diff(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var d := 0.0
	for k in mini(a.size(), b.size()):
		d = maxf(d, absf(a[k] - b[k]))
	return d


func _initialize() -> void:
	Main.ort = OS.get_cmdline_user_args()[0]
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(60)
	var z: Node3D = m.level.kran.arm if m.level.get("kran") else null
	if z == null or not z.has_method("stellung"):
		say(false, "keine Zange am Schiff")
		quit()
		return
	print("  %d bewegliche Teile, Stellung %s" % [z.parts.size(), z.stellung()])
	say(z.whole(), "Zange heil")
	var pult: Netz.Geraet = null
	for g: Netz.Geraet in m.level.netz.geraete.values():
		if g.pult == "arm":
			pult = g
	# hinstellen, hinschauen, bedienen: derselbe Weg wie mit der Taste B
	if pult:
		var ziel: Vector3 = pult.node.global_transform * ((pult.node.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).get_aabb().get_center())
		for d: Vector3 in [Vector3.BACK, Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT]:
			var at := ziel + d * 1.1 + Vector3(0, 0.45, 0)
			var b := Basis.looking_at(ziel - at, Vector3.UP)
			m.p.teleport(at, b)
			m.cam.rot = b
			m.cam._pivot = at
			await warte(30)
			if m.desk.has("geraet") and m.desk.geraet == pult:
				break
		say(m.desk.has("geraet") and m.desk.geraet == pult, "Pult im Blick: %s" % pult.titel)
		m.operate()
	say(m.rig == z, "mit Bedienen uebernommen")
	if m.rig == null:
		m._take_rig(z)
	for q: Array in [["seitlich", Vector3.RIGHT], ["hoch", Vector3.UP], ["vor", Vector3.FORWARD], ["zurueck", Vector3.BACK]]:
		var s0: PackedFloat32Array = z.stellung()
		var c0: Vector3 = z.claw.global_position
		for k in 60:
			z.steer(q[1], 1.0 / 60.0)
			await physics_frame
		say(diff(s0, z.stellung()) > 0.01, "%s: Winkel %.2f, Mitte %.2f m weiter" % [q[0], diff(s0, z.stellung()), c0.distance_to(z.claw.global_position)])
	var auf: PackedFloat32Array = z.stellung()
	z.anschlag(0.0)
	await warte(5)
	var zu: PackedFloat32Array = z.stellung()
	z.anschlag(1.0)
	await warte(5)
	say(diff(zu, z.stellung()) > 0.1, "auf und zu: groesster Winkel %.2f" % diff(zu, z.stellung()))
	# Greifen: ein loses Teil zwischen die Spitzen legen
	z.anschlag(0.6)
	await warte(5)
	var l: Loot = null
	for x: Loot in Loot.all:
		var g: float = x.mesh_i.mesh.get_aabb().size.length()
		if not x.freeze and g > 0.5 and g < 2.0:
			l = x
			break
	if l:
		l.global_position = z.claw.global_position
		l.linear_velocity = Vector3.ZERO
		await warte(5)
		z.grip()
		await warte(120)
		say(z.held == l, "greift %s (%s)" % [l.title, z.note])
		z.release()
		await warte(30)
		say(z.held == null, "laesst los")
	else:
		print("  kein passendes loses Teil, Greifen nicht geprueft")
	# Ein Glied der ersten Seite durchschneiden, die andere muss weiter fahren
	var c: Cutter = m.level.cutter
	var ziel: Cutter.Solid = null
	for s: Cutter.Solid in z.solids:
		if s.node != z.parts[0] and (ziel == null or absf(s.box.get_center().x) > absf(ziel.box.get_center().x) and s.box.get_center().x < 0.0):
			ziel = s
	var heil := 0
	var b := ziel.mi.global_transform * ziel.mi.mesh.get_aabb()
	var ax := b.get_longest_axis_index()
	var e := Vector3.ZERO
	e[ax] = 1.0
	var u := e.cross(Vector3.UP if ax != 1 else Vector3.RIGHT).normalized()
	var v := e.cross(u)
	var r := b.size.length() * 0.5 + 0.1
	var nur: Array[Cutter.Solid] = [ziel]
	var lose0: int = Loot.all.size()
	for k in 61:
		var p := b.get_center() + v * lerpf(-r, r, k / 60.0)
		c.beam_auf(nur, p - u * r, p + u * r, k > 0)
		await physics_frame
	var t := Time.get_ticks_msec()
	while c.busy() and Time.get_ticks_msec() - t < 20000:
		await physics_frame
	await warte(60)
	for n: Variant in z.parts:
		heil += int(is_instance_valid(n) and not n.is_queued_for_deletion())
	say(Loot.all.size() > lose0, "Glied durchtrennt: %d Stuecke frei, %d von %d Teilen sitzen noch" % [Loot.all.size() - lose0, heil, z.parts.size()])
	say(z.whole(), "eine Seite bleibt brauchbar")
	z.anschlag(0.6)
	var weit := 0.0
	for d: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]:
		var s1: PackedFloat32Array = z.stellung()
		for k in 40:
			z.steer(d, 1.0 / 60.0)
			await physics_frame
		print("       %s: %.2f %s" % [d, diff(s1, z.stellung()), z.note])
		weit = maxf(weit, diff(s1, z.stellung()))
	for g: String in ["zange", "lager_bb", "lager_sb", "kopf_bb", "kopf_sb"]:
		print("       %s laeuft %s" % [g, m.level.netz.geraete[g].laeuft])
	say(weit > 0.01, "andere Seite faehrt weiter: %.2f" % weit)
	# Kabel am heilen Fluegel durchtrennen: er bleibt stehen, die Enden bewegen sich
	var spitze: Vector3 = z.spitze(1).global_position
	var ka: Cable = null
	var kd := INF
	for x: Cable in Cable.all:
		for q: Vector3 in [x.pts[0], x.pts[-1]]:
			if x.pts.size() > 8 and (x.global_transform * q).distance_to(spitze) < kd:
				kd = (x.global_transform * q).distance_to(spitze)
				ka = x
	var mitte := ka.pts.size() / 2
	var wo := ka.pts[mitte]
	ka.cut(mitte, ka.global_transform * wo)
	await warte(90)
	say(is_instance_valid(ka) and ka.pts[-1].distance_to(wo) > 0.02, "Kabel am Fluegel (%.2f m von der Spitze) durch, Ende treibt %.2f m" % [kd, ka.pts[-1].distance_to(wo)])
	var s2: PackedFloat32Array = z.stellung()
	z.note = ""
	for k in 40:
		z.steer(Vector3.BACK if k < 20 else Vector3.DOWN, 1.0 / 60.0)
		await physics_frame
	say(diff(s2, z.stellung()) < 0.001, "ohne Strom steht er still: %.3f, Meldung '%s'" % [diff(s2, z.stellung()), z.note])
	print("== Zange: %d Fehler" % bad)
	quit()

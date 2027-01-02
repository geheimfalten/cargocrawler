extends SceneTree
## Fliegen heisst im selben Feld bleiben: Aus einem Schiff hinaus und weit weg, die Karte wechselt nicht. Dann zu einem anderen
## Schiff, das dabei echt wird, und alle stehen noch, wo sie waren.
##   "$GODOT" --headless --fixed-fps 60 --path . -s orbit/feldprobe.gd -- VON [NACH]      z.B. kontor wrack
const Main := preload("res://main.gd")
const Feld := preload("res://orbit/feld.gd")
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += int(not gut)
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func _da(alt: Node) -> Node:
	var t := Time.get_ticks_msec()
	var im := Feld.im if alt else "?"
	while current_scene == null or alt and Feld.im == im or current_scene.get("p") == null or current_scene.get("rucksack") == null:
		await process_frame
		if Time.get_ticks_msec() - t > 45000:
			var hin: Array = alt.feld.koerper.filter(func(r: Node3D) -> bool: return r is Feld.Huelle).map(func(r: Node3D) -> float: return snappedf(r.luecke(alt.p.com), 0.1)) if is_instance_valid(alt) else []
			print("  FEHLER  kein Uebergang, Abstaende ", hin)
			quit(1)
			await process_frame
	for k in 5:
		await physics_frame
	return current_scene


## Name -> Abstand zur Mitte und Winkel auf der Bahn
func _stand(m: Node) -> Dictionary:
	var out := {}
	for r: Node3D in m.feld.koerper:
		out[r.titel + str(out.keys().filter(func(k: String) -> bool: return k.begins_with(r.titel)).size())] = r.bahn.lage.origin
	return out


func _los() -> void:
	var arg := OS.get_cmdline_user_args()
	var von: String = arg[0] if arg.size() else "tanker"
	Main.ort = von
	Main._davor = "orbit"
	change_scene_to_file("res://orbit/orbit.tscn")
	var m: Node = await _da(null)
	for k in 60:
		await physics_frame
	print("== %s, Region %s, %d Koerper" % [von, m.feld.System.ORTE[Feld.ort].name, m.feld.koerper.size()])
	ok("steht echt im Feld", m.feld.anselm != null and Feld.im == von and m.ort == von)
	var raum: String = m.level.sight.room_at(m.p.com) # neu_... beginnt vor der Tuer
	ok("beginnt am Schiff: " + (raum if raum != "" else "davor"), raum != "" or m.feld.anselm.luecke(m.p.com) < 3.0)
	ok("eigenes Laden, wenn Haendler", not m.feld.System.BORD.get(von, {}).has("haendler") or m.laden != null)
	# hinaus, weit weg
	m.bot_bleibt = true
	var a: Node3D = m.feld.anselm
	var b: AABB = m.level.ship_box
	m.p.teleport(b.get_center() + Vector3(0, b.size.y * 0.5 + 60.0, 0), Basis.IDENTITY)
	var vorher := {}
	for r: Node3D in m.feld.koerper:
		vorher[r] = r.global_position
	for k in 300:
		await physics_frame
	ok("60 m daneben ist es dieselbe Szene", current_scene == m and is_instance_valid(a))
	var bewegt := 0
	for r: Node3D in vorher:
		if r.global_position.distance_to(vorher[r]) > 1.0:
			bewegt += 1
	ok("%d von %d Koerpern sind in 5 s weitergezogen" % [bewegt, vorher.size() - 1], bewegt >= (vorher.size() - 1) * 0.6)
	print("  draussen sichtbar: %s, Raum '%s', Tempo %.2f, Bezug %.2f" % [m.level.sight.out, m.level.sight.where, m.p.vel.length(), m.p.bezug.length()])
	if arg.has("bild"):
		m.cam.rot = Basis.looking_at(b.get_center() - m.p.com)
		for k in 20:
			await process_frame
		root.get_texture().get_image().save_png("res://.tmp/feld_%s.png" % von)
	var nach: String = arg[1] if arg.size() > 1 else ""
	for q: Node3D in m.feld.koerper.filter(func(r: Node3D) -> bool: return r is Feld.Huelle and (nach == "" or r.name_ == nach)).slice(0, 1):
		# auf der Seite, die weg von allem anderen zeigt
		var oben: Array = q.bahn.kloetze.reduce(func(x: Array, y: Array) -> Array: return x if x[0].y + x[1].y > y[0].y + y[1].y else y)
		var at: Vector3 = q.global_transform * (oben[0] + Vector3(0, oben[1].y + 7.0, 0))
		m.p.teleport(at, q.global_basis, q.tempo(at))
		m.cam.rot = q.global_basis * Basis(Vector3.RIGHT, -1.2)
		m.p.grab(_kiste(m, at), 0.4)
		for k in 20:
			await process_frame
		if arg.has("bild"):
			root.get_texture().get_image().save_png("res://.tmp/feld_vor.png")
		var alt := _stand(m)
		var lage: Vector3 = q.global_transform.affine_inverse() * m.p.com
		m.bot_bleibt = false
		var t0 := Time.get_ticks_msec()
		var n: Node = await _da(m)
		print("== hin zu %s, %.1f s" % [q.name_ if is_instance_valid(q) else nach, (Time.get_ticks_msec() - t0) / 1000.0])
		var neu := _stand(n)
		var weit := 0.0
		var wer := ""
		for k: String in alt:
			var d: float = alt[k].distance_to(neu.get(k, Vector3.INF)) if neu.has(k) else INF
			if d > weit:
				weit = d
				wer = k
		ok("alle Koerper noch da, groesster Versatz %.2f m (%s)" % [weit, wer], weit < 1.5)
		var hier: Vector3 = n.feld.anselm.global_transform.affine_inverse() * n.p.com
		ok("Marder am selben Platz, Versatz %.2f m" % hier.distance_to(lage), hier.distance_to(lage) < 1.0)
		ok("haelt noch, was er hatte", n.p.held is Loot and n.p.held.title == "Probekiste")
		if arg.has("bild"):
			for k in 20:
				await process_frame
			root.get_texture().get_image().save_png("res://.tmp/feld_nach.png")
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))


func _kiste(m: Node, at: Vector3) -> Loot:
	var l := Loot.make("j_frachtkiste", "Probekiste", 6.0, 5)
	l.position = at + Vector3(0, 0, -0.6)
	m.level.add_child(l)
	return l

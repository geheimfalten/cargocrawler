extends SceneTree
## Datenmodule finden, einsetzen, lesen: godot --path . -s tools/datenprobe.gd -- [ort=tanker] [bilder=ORDNER]
## Mit ort: liegt dort jedes Modul frei im Raum und laesst es sich einstecken? Ohne: der ganze Weg im Unterschlupf.
const Leser := preload("res://datenleser.gd")
var fehler := 0
var ordner := ""
var m: Node


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func bild(n: String) -> void:
	if ordner == "":
		return
	for f in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="):
			ordner = a.trim_prefix("bilder=")
	_los()


func suche(id: String) -> Loot:
	for l in Loot.all:
		if l.id == id:
			return l
	return null


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(150)
	var hier: Array = Leser.alle().filter(func(d: Dictionary) -> bool: return d.ort == m.ort)
	for d: Dictionary in hier:
		var l := suche(d.id)
		var b: AABB = m.level.rooms.get(d.raum, AABB())
		ok("%s liegt in %s%s" % [d.titel, d.raum, "" if l == null else " bei %s" % l.global_position.snapped(Vector3.ONE * 0.1)], l != null and b.has_point(l.global_position) and l.linear_velocity.length() < 1.5)
		if l:
			var p := PhysicsShapeQueryParameters3D.new()
			p.shape = SphereShape3D.new()
			(p.shape as SphereShape3D).radius = 0.12
			p.transform.origin = l.global_position
			p.collision_mask = Player.LAYER_WORLD
			ok("  und steckt in nichts", m.get_world_3d().direct_space_state.intersect_shape(p).is_empty())
			ok("  niemand kauft es", not m.katalog.Wert.verkaeuflich(l))
	if m.ort != "wrack":
		print("Fehler: %d" % fehler)
		quit(1 if fehler else 0)
		return
	var leser: Node = m.katalog.leser
	ok("Der Leser haengt", leser != null and leser.node != null)
	var vorn: Vector3 = Leser.AN + Vector3(0.1, 0.0, -1.5)
	var an := func(t: int) -> void:
		for f in t:
			m.p.teleport(vorn, Basis.looking_at(Vector3(0, 0, 1)), Vector3.ZERO)
			m.cam.rot = Basis.looking_at(Vector3(-0.05, 0, 1))
			await physics_frame
	await an.call(60)
	var k := Camera3D.new() # nah am Leser, neben der Figur
	k.fov = 45
	k.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(k)
	k.look_at_from_position(Leser.AN + Vector3(0.75, 0.55, -1.15), Leser.AN + Vector3(0, 0, -0.1))
	if ordner != "":
		k.make_current()
		m.hud.visible = false
	await bild("1_leer")
	ok("Er gilt als Pult", not m.desk.is_empty() and m.desk.node == leser.node)
	# von Hand: greifen, davorhalten, loslassen
	var l := suche("dm_ausleihe")
	l.global_position = m.p.chest.global_transform * Vector3(-0.1, -0.1, -0.5)
	m.p.grab(l, l.size)
	await an.call(40)
	await bild("2_gehalten")
	ok("Einsetzen wird angeboten", leser.bereit() and m.katalog._nah)
	m.p.drop()
	await an.call(8)
	await bild("3_gleitet")
	await an.call(50)
	ok("steckt und ist lesbar", Ausruestung.hat.has("dm_ausleihe") and m.katalog._lesbar(m.katalog.module[m.katalog.nummer("dm_ausleihe")]) and leser._bild.dm_ausleihe.visible and not is_instance_valid(l))
	ok("Loslassen weiter weg setzt nichts ein", not Ausruestung.hat.has("dm_licht"))
	# aus dem Rucksack: alle uebrigen
	for x in Loot.all:
		if x.id == "h_turnbeutel":
			m.rucksack.aufsetzen(x)
			break
	await an.call(20)
	var werte := [Ausruestung.schneidtiefe(), Ausruestung.duesenvorrat(), Ausruestung.packen(), Ausruestung.scannerweite(), Ausruestung.ankauf()]
	var fl: int = m.level.flicker.size()
	for d: Dictionary in Leser.alle():
		if d.id == "dm_ausleihe":
			continue
		var x := suche(d.id)
		if x == null:
			x = Loot.make(d.id, d.titel, 0.3, 0)
			m.level.add_child(x)
		ok("%s passt in den Rucksack" % d.titel, m.rucksack.einstecken(x))
	await an.call(150)
	m.katalog.schirm_auf(leser.node)
	await an.call(60 * 6)
	ok("B setzt alles aus dem Rucksack ein", Leser.alle().all(func(d: Dictionary) -> bool: return Ausruestung.hat.has(d.id)) and m.rucksack.inhalt.is_empty())
	print("  vorher ", werte, "\n  nachher ", [Ausruestung.schneidtiefe(), Ausruestung.duesenvorrat(), Ausruestung.packen(), Ausruestung.scannerweite(), Ausruestung.ankauf()])
	ok("alle fuenf Werte sind besser", Ausruestung.schneidtiefe() > werte[0] and Ausruestung.duesenvorrat() > werte[1] and Ausruestung.packen() < werte[2] and Ausruestung.scannerweite() > werte[3] and Ausruestung.ankauf() > werte[4])
	ok("im Unterschlupf flackert nichts mehr (%d auf %d)" % [fl, m.level.flicker.size()], m.level.flicker.size() < fl and not m.level.flicker.any(func(o: Node3D) -> bool: return o.position.distance_to(Hideout.AT) < 40.0))
	await bild("4_voll")
	ok("Unterschlupf steht unter Orte", m.katalog.nummer("ort_unterschlupf") >= 0)
	m.hud.visible = true
	m.katalog.schirm_auf(leser.node)
	ok("B am Leser oeffnet das erste Modul", m.katalog.offen and m.katalog.blatt.id == "dm_ausleihe")
	for d: Dictionary in Leser.alle():
		m.katalog.wahl = m.katalog.nummer(d.id)
		m.katalog._holen()
		for f in 3:
			await process_frame
		ok("%s passt aufs Blatt" % d.titel, m.katalog._ende <= m.katalog._unten and m.katalog._dm_ende[0] <= m.katalog._dm_ende[1])
		await bild("5_" + d.id)
	m.katalog.wahl = m.katalog.nummer("ort_unterschlupf")
	m.katalog._holen()
	await bild("6_plan")
	m.katalog.zu()
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

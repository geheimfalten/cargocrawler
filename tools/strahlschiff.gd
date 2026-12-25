extends SceneTree
## Bilder der brennenden Schiffstriebwerke (mit Fenster): godot --path . -s tools/strahlschiff.gd
## Zuenden ueber das Brueckenpult, dann Bilder von hinten: kurz nach dem Zuenden, voller Schub, nach dem Abschalten.
var m
var w


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	w = m.level
	var p: Netz.Geraet = w.netz.geraete.get("p_kanzel", w.netz.geraete.get("p_bruecke"))
	var cam := Camera3D.new()
	cam.fov = 60
	cam.near = 0.05
	cam.far = 3000
	root.add_child(cam)
	m.hud.visible = false
	var at: Vector3 = w.plan.p(22, 8, -18)
	var d := Vector3(-0.6, -0.2, -0.9).normalized()
	m.p.teleport(at - d * 60.0, Basis.IDENTITY)
	cam.look_at_from_position(at, at + Vector3(-0.6, -0.2, -0.9))
	cam.make_current()
	for k in 20: await process_frame
	w.netz.bedienen(p)
	for k in 4: await process_frame
	root.get_texture().get_image().save_png("shots/strahl_schiff_zuenden.png")
	for k in 40: await process_frame
	root.get_texture().get_image().save_png("shots/strahl_schiff_voll.png")
	var t := Time.get_ticks_usec()
	for k in 30: await process_frame
	print("%d Strahlen, %.0f fps" % [w._schub.size(), 30e6 / (Time.get_ticks_usec() - t)])
	w.netz.bedienen(p)
	for k in 4: await process_frame
	root.get_texture().get_image().save_png("shots/strahl_schiff_aus.png")
	quit()

extends SceneTree
## Innenaufnahmen: baut ein Schiff mit ort=NAME und stellt die Kamera in Plankoordinaten (x, y, s) auf.
##   godot --path . --resolution 1920x1080 -s tools/innen.gd -- ort=lx_yacht speicher=user://probe.res von=0,-0.3,18.6 nach=0,0,23 bild=x.jpg fov=75
var m: Node


func _arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if (a as String).begins_with(n + "="):
			return (a as String).substr(n.length() + 1)
	return d


func _vec(s: String) -> Vector3:
	var q := s.split(",")
	return Vector3(float(q[0]), float(q[1]), float(q[2]))


func _initialize() -> void:
	if _arg("attrappen", "0") == "0":
		Builder.attrappen = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 90:
		await physics_frame
	m.hud.visible = false
	var L: Level = m.level
	var himmel := _arg("himmel", "")
	if himmel != "" and m.env and m.env.sky:
		(m.env.sky.sky_material as PanoramaSkyMaterial).panorama = ImageTexture.create_from_image(Image.load_from_file("res://assets/himmel/%s.png" % himmel))
	var cam := Camera3D.new()
	cam.fov = float(_arg("fov", "75"))
	cam.near = 0.05
	cam.far = 20000.0
	root.add_child(cam)
	var a := _vec(_arg("von", "0,0,0"))
	var b := _vec(_arg("nach", "0,0,1"))
	cam.global_position = L.plan.p(a.x, a.y, a.z)
	cam.look_at(L.plan.p(b.x, b.y, b.z), Vector3.UP)
	cam.make_current()
	m.p.teleport(cam.global_position + Vector3(0, 0, 30), cam.global_basis)
	m.p.visible = false
	for k in 40:
		await process_frame
	root.get_texture().get_image().save_jpg(_arg("bild", ".tmp/innen.jpg"), 0.9)
	quit()

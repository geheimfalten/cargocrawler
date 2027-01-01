extends SceneTree
## Szenische Bilder: baut ein Schiff, tauscht den Himmel, stellt eine Kamera ausserhalb auf und speichert JPG.
##   godot --path . --resolution 1920x1080 -s tools/szene.gd -- ort=pruefschiff plan=kb_packesel speicher=user://probe.res bild=ziel.jpg himmel=glut dist=1.4 yaw=35 nick=12 hoehe=0.3
## Ohne himmel= bleibt der Himmel des Spiels.
var m: Node
var L: Level


func _arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if (a as String).begins_with(n + "="):
			return (a as String).substr(n.length() + 1)
	return d


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 90:
		await physics_frame
	m.hud.visible = false
	L = m.level
	var himmel := _arg("himmel", "")
	if himmel != "" and m.env and m.env.sky:
		var sm := m.env.sky.sky_material as PanoramaSkyMaterial
		sm.panorama = ImageTexture.create_from_image(Image.load_from_file("res://assets/himmel/%s.png" % himmel))
	if _arg("hintergrund", "") == "weiss":
		# White Room: weisser Hintergrund und neutrales Umgebungslicht statt Himmel (nur fuer Aufnahmen)
		m.env.background_mode = Environment.BG_COLOR
		m.env.background_color = Color(1, 1, 1)
		m.env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		m.env.ambient_light_color = Color(1, 1, 1)
		m.env.ambient_light_energy = 0.7
		m.env.tonemap_exposure = 1.0
		m.env.glow_enabled = false
	var box := AABB(L.start, Vector3.ZERO)
	var modell := _arg("modell", "")
	if modell != "":
		var ms := load("res://assets/meshes/%s.res" % modell) as Mesh
		var mi := MeshInstance3D.new()
		mi.mesh = ms
		var r := maxf(ms.get_aabb().size.length() * 0.5, 0.0001)
		mi.material_override = Look.stoff(modell, 0.55 / r)
		L.add_child(mi)
		mi.global_position = L.start + Vector3(0, 400, 0)
		mi.rotation_degrees.y = float(_arg("drehen", "0"))
		box = mi.global_transform * ms.get_aabb()
	else:
		for n in L.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh and mi.is_visible_in_tree():
				box = box.merge(mi.global_transform * mi.mesh.get_aabb())
	var mitte := box.get_center() + Vector3.UP * float(_arg("hoehe", "0.0")) * box.size.y
	var abstand := box.size.length() * float(_arg("dist", "1.2"))
	var yaw := deg_to_rad(float(_arg("yaw", "35")))
	var nick := deg_to_rad(float(_arg("nick", "12")))
	var cam := Camera3D.new()
	cam.fov = float(_arg("fov", "55"))
	cam.near = 0.1
	cam.far = 20000.0
	root.add_child(cam)
	var richt := Vector3(sin(yaw) * cos(nick), sin(nick), cos(yaw) * cos(nick))
	cam.global_position = mitte + richt * abstand
	cam.look_at(mitte, Vector3.UP)
	cam.make_current()
	if _arg("licht", "") == "3":
		_dreipunkt(cam)
	m.p.teleport(cam.global_position - cam.global_basis.z * 30.0, cam.global_basis)
	m.p.visible = false
	for k in 40:
		await process_frame
	root.get_texture().get_image().save_jpg(_arg("bild", ".tmp/szene.jpg"), 0.9)
	print("Box ", box.size, " Abstand ", abstand)
	quit()


## Dreipunkt-Licht (licht=3): Hauptlicht warm von vorn links oben, Fuellicht kuehl und schwach von vorn rechts, Kantenlicht von hinten oben.
## Alle bisherigen Richtungslichter (die Sonne des Levels) werden fuer die Aufnahme abgeschaltet.
func _dreipunkt(cam: Camera3D) -> void:
	for n in m.find_children("*", "DirectionalLight3D", true, false):
		(n as DirectionalLight3D).visible = false
	var b := cam.global_basis
	var ziel := cam.global_position - b.z * float(_arg("dist", "1.2"))
	var def := [
		["haupt", Vector3(-1, 1.1, 1.0), Color(1.0, 0.92, 0.80), 2.6, true],
		["fuell", Vector3(1.2, 0.2, 1.0), Color(0.62, 0.74, 1.0), 0.7, false],
		["kante", Vector3(0.3, 0.9, -1.4), Color(1.0, 0.97, 0.92), 3.2, false]]
	for d in def:
		var l := DirectionalLight3D.new()
		l.light_color = d[2]
		l.light_energy = d[3]
		l.shadow_enabled = d[4]
		root.add_child(l)
		var richt: Vector3 = (b * (d[1] as Vector3)).normalized()
		l.global_position = cam.global_position
		l.look_at(cam.global_position - richt, Vector3.UP if absf(richt.y) < 0.95 else Vector3.RIGHT)

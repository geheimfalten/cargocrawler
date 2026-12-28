extends SceneTree
## Bilder fuer das F5-Menue: jeder Ort einmal von aussen und einmal von innen am Startpunkt -> assets/orte/NAME_a.jpg, NAME_i.jpg
##   godot --path . --position -4000,0 --resolution 1024x576 -s tools/ortbilder.gd [-- neu NAME ...]   (ohne speicher=, sonst laedt er einen Stand)
## Vorhandene Bilder bleiben, ausser mit neu. Danach einmal --import. Wer einen Plan umbaut, nimmt ihn mit neu NAME wieder auf.
const Main := preload("res://main.gd")
const Menue := preload("res://debugmenue.gd")
const Feld := preload("res://orbit/feld.gd")
const GROSS := Vector2i(512, 288)
var kam: Camera3D


func _initialize() -> void:
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/orte"))
	var arg := OS.get_cmdline_user_args()
	kam = Camera3D.new()
	kam.far = 20000.0
	kam.near = 0.05
	kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(kam)
	var nur := Array(arg).filter(func(a: String) -> bool: return a != "neu" and not a.contains("="))
	for o: String in nur if nur.size() else Menue.ziele(Main.ORTE):
		if not arg.has("neu") and FileAccess.file_exists("res://assets/orte/%s_i.jpg" % o):
			continue
		await _ort(o)
	quit()


func _ort(o: String) -> void:
	var t := Time.get_ticks_msec()
	Main.ort = o
	Main._befehl = false
	if o == "orbit":
		Feld.ort = 1
		Main._stand.erase("orbit")
		Main._davor = ""
	var m: Node = load("res://orbit/orbit.tscn" if o == "orbit" else "res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	for k in 45:
		await physics_frame
	for c in m.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = false
	m.view.visible = false
	var L: Level = m.level
	if o == "orbit":
		await _orbit(m)
		m.queue_free()
		for k in 6:
			await process_frame
		return
	var p: Player = m.p
	var da := p.com
	# innen: von hier in die Richtung mit dem weitesten Blick
	var raum := root.get_world_3d().direct_space_state
	var best := Vector3.FORWARD
	var weit := 0.0
	var hinten := 0.0
	for k in 24:
		var d := Vector3(sin(TAU * k / 24.0), 0, cos(TAU * k / 24.0))
		var s := _frei(raum, da, d, 14.0)
		if s > weit:
			weit = s
			best = d
	hinten = maxf(0.0, _frei(raum, da, -best, 1.6) - 0.35)
	kam.fov = 78
	kam.global_position = da - best * hinten + Vector3.UP * minf(0.35, maxf(0.0, _frei(raum, da - best * hinten, Vector3.UP, 1.0) - 0.25))
	kam.look_at(da + best * 4.0 - Vector3.UP * 0.2)
	var lampe := OmniLight3D.new() # dunkle Raeume: so viel Licht, dass man sie erkennt
	lampe.omni_range = 14.0
	lampe.light_energy = 0.0
	kam.add_child(lampe)
	if await _bild(o + "_i") < 0.09:
		lampe.light_energy = 2.2
		await _bild(o + "_i")
	lampe.free()
	# aussen: der Kasten um die meisten Teile, Fels und Himmel zaehlen nicht mit
	var xs := []
	var ys := []
	var zs := []
	for n in L.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var b := mi.global_transform * mi.mesh.get_aabb()
		if b.size.length() > 45.0 or b.get_center().distance_to(da) > 70.0 or mi.mesh.resource_path.contains("asteroid") or mi.mesh.resource_path.contains("brocken"):
			continue
		for q: Vector3 in [b.position, b.end]:
			xs.push_back(q.x)
			ys.push_back(q.y)
			zs.push_back(q.z)
	var u := Vector3.ZERO
	var v := Vector3.ZERO
	for q: Array in [[xs, 0], [ys, 1], [zs, 2]]:
		q[0].sort()
		var z: int = q[0].size()
		u[q[1]] = q[0][int(z * 0.05)]
		v[q[1]] = q[0][mini(z - 1, int(z * 0.95))]
	var mitte := (u + v) * 0.5
	var seite := Vector3(0.75, 0.38, 0.62)
	if m.get("level") and L._sun: # von der beleuchteten Seite
		var licht: Vector3 = L._sun.global_basis.z
		seite.x *= -1.0 if licht.x < 0.0 else 1.0
		seite.z *= -1.0 if licht.z < 0.0 else 1.0
	kam.fov = 42 if not o.begins_with("kb_") else 25 # die kleinen Boote treiben zwischen viel Schrott, der Kasten ist zu gross
	kam.global_position = mitte + seite.normalized() * clampf((v - u).length() * 0.98, 7.0, 140.0)
	kam.look_at(mitte)
	p.teleport(kam.global_position + kam.global_basis.z * 3.0, kam.global_basis)
	await _bild(o + "_a")
	print("%s: %.0f s, Kasten %s" % [o, (Time.get_ticks_msec() - t) / 1000.0, (v - u).snapped(Vector3.ONE)])
	kam.clear_current()
	m.queue_free()
	for k in 6:
		await process_frame
	paused = false


## Draussen: ein Schiff vor seinem Mond, einmal nah und einmal aus der Ferne
func _orbit(m: Node) -> void:
	var L: Node3D = m.level
	var r: Node3D = L.koerper.filter(func(x: Node3D) -> bool: return x.art == "schlepper")[0]
	var hin: Vector3 = (L.uhr.welt.basis * (Feld.System.ORTE[Feld.ort].himmel[0][2] as Vector3)).normalized()
	var quer := hin.cross(Vector3.UP).normalized()
	for q: Array in [["orbit_a", 24.0, 0.35], ["orbit_i", 62.0, -0.5]]:
		kam.fov = 62
		for k in 8:
			var at: Vector3 = r.global_position
			kam.look_at_from_position(at - hin * q[1] + quer * q[1] * q[2] + Vector3.UP * q[1] * 0.25, at + hin * 30.0)
			await process_frame
		await _bild(q[0])


func _frei(raum: PhysicsDirectSpaceState3D, a: Vector3, d: Vector3, l: float) -> float:
	var h := raum.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + d * l, Player.LAYER_WORLD | Player.LAYER_ITEM))
	return a.distance_to(h.position) if h.size() else l


## Gibt die mittlere Helligkeit zurueck
func _bild(n: String) -> float:
	kam.make_current()
	for c in root.find_children("*", "CanvasLayer", true, false): # manche Texte kommen erst spaeter
		(c as CanvasLayer).visible = false
	for c in root.find_children("*", "Label", true, false):
		if not c.get_viewport() is SubViewport:
			(c as Label).visible = false
	for k in 16:
		await process_frame
		kam.make_current()
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.resize(GROSS.x, GROSS.y, Image.INTERPOLATE_LANCZOS)
	im.save_jpg("res://assets/orte/%s.jpg" % n, 0.86)
	im.resize(16, 9, Image.INTERPOLATE_TRILINEAR)
	var hell := 0.0
	for i in 144:
		hell += im.get_pixel(i % 16, i / 16).get_luminance() / 144.0
	return hell

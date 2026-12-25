extends SceneTree
## Bilder der Figur in schwierigen Haltungen (mit Fenster): godot --fixed-fps 60 --path . -s tools/posenbild.gd -- ORDNER [pose ...]
## Je Pose drei Ansichten: ganze Figur, Schulter und Arme, Taille und Huefte. Waende sind unsichtbar.
const POSEN := {"landung": 2.42, "schacht": 4.05, "wende": 2.5, "ueberkopf": 2.4, "tragen": 2.6, "zerren": 2.4, "schlaff": 1.15, "wandhalt": 3.4}
const C := 640
var p: Player
var v: PlayerView
var pose := ""
var liste: PackedStringArray = []
var t := 0.0
var welt: Node3D
var vps: Array[SubViewport] = []
var cams: Array[Camera3D] = []
var fern: Camera3D
var warte := -1
var kiste: RigidBody3D
var pfosten: StaticBody3D


func wall(c: Vector3, s: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var sh := CollisionShape3D.new()
	sh.shape = BoxShape3D.new()
	sh.shape.size = s
	b.add_child(sh)
	b.position = c
	welt.add_child(b)
	return b


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	a = PackedStringArray(Array(a).filter(func(q: String) -> bool: return not Figure.ALLE.has(q)))
	liste = a.slice(1) if a.size() > 1 else PackedStringArray(POSEN.keys())
	root.size = Vector2i(320, 180)
	fern = Camera3D.new()
	root.add_child(fern)
	fern.make_current()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.25, 0.27, 0.3)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.66, 0.78)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	for k in 3:
		var vp := SubViewport.new()
		vp.size = Vector2i(C, C)
		vp.msaa_3d = Viewport.MSAA_4X
		vp.world_3d = root.world_3d
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var c := Camera3D.new()
		c.environment = e
		c.near = 0.03
		c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		vp.add_child(c)
		vps.push_back(vp)
		cams.push_back(c)
	for q: Array in [[Vector3(-48, 40, 0), 1.15, Color(1, 0.95, 0.88)], [Vector3(-10, -140, 0), 0.6, Color(0.6, 0.75, 1)]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = q[0]
		d.light_energy = q[1]
		d.light_color = q[2]
		d.shadow_enabled = q[1] > 1.0
		root.add_child(d)
	_neu()


func _neu() -> void:
	if welt:
		welt.free()
	pose = liste[0]
	t = 0.0
	welt = Node3D.new()
	root.add_child(welt)
	p = Player.new()
	v = PlayerView.new()
	v.p = p
	match pose:
		"landung", "schlaff", "wandhalt": wall(Vector3(0, 0, -9 if pose != "wandhalt" else -4), Vector3(20, 20, 0.4))
		"schacht":
			for s: float in [-0.7, 0.7]:
				wall(Vector3(s, 0, -4.5), Vector3(0.2, 1.6, 15))
				wall(Vector3(0, s, -4.5), Vector3(1.6, 0.2, 15))
			wall(Vector3(0, 0, -13.3), Vector3(1.6, 1.6, 0.2))
			wall(Vector3(0, -0.7, -12.6), Vector3(1.6, 0.2, 1.4))
			for s: float in [-0.7, 0.7]:
				wall(Vector3(s, 3, -12.6), Vector3(0.2, 7.4, 1.4))
			wall(Vector3(0, 4.2, -13.3), Vector3(1.6, 7.0, 0.2))
			wall(Vector3(0, 3.7, -11.9), Vector3(1.6, 6.0, 0.2))
		"wende", "ueberkopf", "tragen": wall(Vector3(0, -0.75, 0), Vector3(60, 0.2, 60))
		"zerren":
			wall(Vector3(0, -0.75, 0), Vector3(60, 0.2, 60))
			pfosten = wall(Vector3(0, -0.2, -1.1), Vector3(0.3, 0.3, 0.3))
	if pose == "tragen":
		kiste = RigidBody3D.new()
		kiste.mass = 14.0
		kiste.gravity_scale = 0
		kiste.collision_layer = 2
		kiste.collision_mask = 7
		kiste.position = Vector3(0, -0.2, -1.0)
		var sh := CollisionShape3D.new()
		sh.shape = BoxShape3D.new()
		sh.shape.size = Vector3.ONE * 0.44
		kiste.add_child(sh)
		var mi := MeshInstance3D.new()
		mi.mesh = BoxMesh.new()
		mi.mesh.size = Vector3.ONE * 0.44
		kiste.add_child(mi)
		welt.add_child(kiste)
	welt.add_child(p)
	welt.add_child(v)


func _physics_process(dt: float) -> bool:
	if p == null or not p.is_node_ready():
		return false
	t += dt
	p.move = Vector3.ZERO
	p.view = Basis.IDENTITY
	match pose:
		"landung":
			p.move = Vector3(0, 0, -1)
			p.sprint = true
		"wandhalt":
			p.move = Vector3(0, 0, -1) if t < 1.6 else Vector3.ZERO
			p.view = Basis(Vector3.UP, 0.0 if t < 2.4 else 1.1)
		"schlaff":
			if t < 0.05:
				p.teleport(Vector3.ZERO, Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.3), Vector3(0, 0, -9))
			p.relax = true
		"schacht":
			p.move = Vector3(0, 0, -1)
			if p.com.z < -12.0 or p.com.y > 0.6:
				p.view = Basis(Vector3.RIGHT, PI * 0.47)
		"wende":
			p.view = Basis(Vector3.UP, 0.0 if t < 2.1 else 2.2)
			p.move = Vector3(0, 0, -1)
			p.sprint = true
		"ueberkopf":
			p.cutting = t > 1.0
			p.view = Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.9)
			p.aim_point = p.com + Vector3(-0.8, 1.6, -0.9)
		"tragen":
			if absf(t - 0.4) < 0.009:
				p.grab(kiste, 0.44)
			p.view = Basis(Vector3.UP, 0.0 if t < 2.0 else 1.2)
			p.move = Vector3(0, 0, -1) if t > 1.0 else Vector3.ZERO
		"zerren":
			if absf(t - 0.8) < 0.009:
				p.take_hold(pfosten, Vector3(0, -0.2, -0.95))
			p.move = Vector3(0, 0, 1) if t > 1.0 else Vector3.ZERO
	return false


func _process(_dt: float) -> bool:
	if p == null or not p.is_node_ready():
		return false
	var c := p.chest.get_global_transform_interpolated().orthonormalized()
	var h := p.pelvis.get_global_transform_interpolated().orthonormalized()
	var m := c.origin.lerp(h.origin, 0.5)
	fern.global_position = m + Vector3(0, 1.9, 0.01)
	fern.look_at(m, Vector3.FORWARD)
	v.look_at_point = p.aim_point if p.cutting else p.com + p.view * Vector3(0, 0, -9)
	v.lamp.visible = false
	var b := c.basis
	_cam(0, m, m + (b.x * 0.75 + b.y * 0.35 - b.z * 0.55).normalized() * 2.6, 40.0, b.y)
	_cam(1, c * Vector3(0.05, -0.08, -0.12), c * Vector3(0.9, 0.15, -0.95), 42.0, b.y)
	_cam(2, m + h.basis.z * 0.1 - h.basis.y * 0.05, m + (h.basis.x * 0.9 - h.basis.y * 0.15 + h.basis.z * 0.35).normalized() * 1.25, 42.0, h.basis.y)
	if warte > 0:
		warte -= 1
		if warte == 0:
			var im := Image.create(C * 3, C, false, vps[0].get_texture().get_image().get_format())
			for k in 3:
				im.blit_rect(vps[k].get_texture().get_image(), Rect2i(0, 0, C, C), Vector2i(k * C, 0))
			im.save_png("%s/%s.png" % [OS.get_cmdline_user_args()[0], pose])
			print("ok ", pose)
			warte = -1
			liste = liste.slice(1)
			if liste.is_empty():
				return true
			_neu()
	elif t >= float(POSEN[pose]):
		warte = 2
	return false


func _cam(k: int, at: Vector3, von: Vector3, fov_: float, oben: Vector3) -> void:
	cams[k].fov = fov_
	cams[k].global_transform = Transform3D(Basis.looking_at(at - von, oben), von)

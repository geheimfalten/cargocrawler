extends SceneTree
## Rendert einen Kontaktbogen: godot --path . -s tools/sheet.gd -- models/datei.gd ausgabe.png spalten [id ...]
var frames := 0
var out := ""
var vp: SubViewport
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var s: GDScript = load("res://" + args[0])
	out = args[1]
	var cols := int(args[2])
	var ids: PackedStringArray = s.ids() if args.size() < 4 else args.slice(3)
	var rows := ceili(float(ids.size()) / cols)
	var cell := 200 if cols > 4 else 380
	vp = SubViewport.new()
	vp.size = Vector2i(cols * cell, rows * cell)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(vp)
	var m := ShaderMaterial.new()
	m.shader = load("res://kit/surface.gdshader")
	m.set_shader_parameter("glow_boost", 0.9)
	m.set_shader_parameter("grunge", load("res://assets/grunge.png"))
	var world := Node3D.new()
	vp.add_child(world)
	for k in ids.size():
		var kit: MeshKit = s.build(ids[k])
		var b := kit.aabb()
		var mi := MeshInstance3D.new()
		mi.mesh = kit.commit()
		var mm := m.duplicate()
		var r := maxf(b.size.length() * 0.5, 0.0001)
		mm.set_shader_parameter("tex_scale", 0.55 / r)
		mm.set_shader_parameter("lack", 1.0 if ids[k].begins_with("ut_") else 0.0)
		mi.material_override = mm
		var sc := 0.47 / r
		var bs := Basis.from_euler(Vector3(0.45, PI - 0.6, 0.0)).scaled(Vector3.ONE * sc)
		mi.transform = Transform3D(bs, Vector3(k % cols + 0.5, -(k / cols) - 0.5, 0) - bs * b.get_center())
		world.add_child(mi)
		var l := Label.new()
		l.text = ids[k]
		l.add_theme_font_size_override("font_size", 11)
		l.position = Vector2((k % cols) * cell + 4, (k / cols) * cell + 2)
		vp.add_child(l)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = rows
	cam.position = Vector3(cols * 0.5, -rows * 0.5, 10)
	world.add_child(cam)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.17, 0.19)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.62, 0.75)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	cam.environment = e
	for q: Array in [[Vector3(-45, 35, 0), 1.6, Color(1, 0.95, 0.88)], [Vector3(20, -120, 0), 0.7, Color(0.6, 0.75, 1)]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = q[0]
		d.light_energy = q[1]
		d.light_color = q[2]
		world.add_child(d)
func _process(_d: float) -> bool:
	frames += 1
	if frames == 4:
		vp.get_texture().get_image().save_png(out)
		print("gespeichert: ", out)
		return true
	return false

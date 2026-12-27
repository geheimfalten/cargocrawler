extends SceneTree
## Bilder vom Eis: Asteroid, Mond, Splitter und ein Splitter beim Zerfallen und Sublimieren:  godot --path . -s tools/eisbild.gd  -> .tmp/eis.png
const Formen := preload("res://models/eissplitter.gd")
const FELD := Vector2i(520, 400)
var felder: Array[SubViewport] = []
var stoff := ShaderMaterial.new()
var n := 0


func _initialize() -> void:
	stoff.shader = load("res://orbit/eis.gdshader")
	stoff.set_shader_parameter("eis_bild", load("res://assets/eis.png"))
	for q: Array in [["asteroid_eis", 0.3, 0.6], ["asteroid_eis", 0.3, 3.6], ["mo_frost", 0.35, 0.5], ["od_eisfaenger", 0.4, 0.5], ["mk_eiskern", 1.0, 0.5], ["ab_erz_eis", 1.0, 0.5]]:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % q[0])
		m.material_override = Look.stoff(q[0], q[1], 0.3, 0.0)
		_feld([m], m.mesh.get_aabb().size.length() * 0.5, m.mesh.get_aabb().get_center(), q[2])
	var ganz := []
	for i in 9:
		var m := MeshInstance3D.new()
		m.mesh = Formen.frei(Formen.ids()[i % 3], 100 + i).commit()
		m.material_override = stoff
		m.position = Vector3((i % 3 - 1) * 0.75, 0, (i / 3 - 1) * 1.15)
		ganz.push_back(m)
	_feld(ganz, 1.7, Vector3.ZERO, 0.4, -1.2)
	for weg: float in [0.0, 0.0, 0.3, 0.6, 0.85]:
		var auf := 0.0 if felder.size() == 7 else 0.5
		var teile := []
		for q: Array in Formen.bruch("eis_brocken", 14):
			var mm := MultiMeshInstance3D.new()
			mm.multimesh = MultiMesh.new()
			mm.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			mm.multimesh.use_custom_data = true
			mm.multimesh.mesh = q[0].commit()
			mm.multimesh.instance_count = 1
			mm.multimesh.set_instance_transform(0, Transform3D(Basis.IDENTITY, (q[1] as Vector3) * (1.0 + auf)))
			mm.multimesh.set_instance_custom_data(0, Color(weg, float(q[1].x) * 3.0, q[2]))
			mm.material_override = stoff
			teile.push_back(mm)
		_feld(teile, 0.75, Vector3.ZERO, 0.9)


func _feld(was: Array, r: float, mitte: Vector3, dreh: float, kipp := -0.4) -> void:
	var v := SubViewport.new()
	v.size = FELD
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var w := WorldEnvironment.new()
	w.environment = Environment.new()
	w.environment.background_mode = Environment.BG_COLOR
	w.environment.background_color = Color(0.03, 0.035, 0.05)
	w.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	w.environment.ambient_light_color = Color(0.45, 0.55, 0.75)
	w.environment.ambient_light_energy = 0.45
	w.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	v.add_child(w)
	var l := DirectionalLight3D.new()
	l.rotation = Vector3(-0.6, dreh + 0.9, 0)
	l.light_energy = 2.0
	l.shadow_enabled = true
	v.add_child(l)
	for m: Node3D in was:
		v.add_child(m)
	var c := Camera3D.new()
	c.fov = 35
	c.basis = Basis.from_euler(Vector3(kipp, dreh, 0))
	c.position = mitte + c.basis.z * r * 3.1
	c.far = 400
	v.add_child(c)
	c.make_current()
	felder.append(v)


func _process(_d: float) -> bool:
	n += 1
	if n < 12:
		return false
	var bild := Image.create(FELD.x * 3, FELD.y * 4, false, Image.FORMAT_RGB8)
	for i in felder.size():
		var b := felder[i].get_texture().get_image()
		b.convert(Image.FORMAT_RGB8)
		bild.blit_rect(b, Rect2i(Vector2i.ZERO, FELD), Vector2i(i % 3 * FELD.x, i / 3 * FELD.y))
	bild.save_png("res://.tmp/eis.png")
	return true

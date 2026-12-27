extends SceneTree
## Stofftexturen im Vergleich, oben ohne, unten mit:  godot --path . -s tools/stoffprobe.gd   -> .tmp/stoffe.png
## [Modell, Texturgroesse, Bildhoehe in m]
const TEILE := [["ga_boden", 0.9, 1.6], ["f_reaktor", 0.9, 2.0], ["ct_container_blau", 0.9, 2.0], ["ut_kopf_saugnapf", 1.0, 0.0], ["o_sofa", 0.9, 1.4], ["seesack_segeltuch_1", 1.0, 0.0], ["asteroid_2", 0.22, 0.0], ["ut_container_werkstatt", 0.9, 1.8]]
const FELD := Vector2i(400, 400)
var n := 0
var felder: Array[SubViewport] = []


func _initialize() -> void:
	for mit in 2:
		for q: Array in TEILE:
			felder.append(_feld(q, float(mit)))


func _feld(q: Array, mit: float) -> SubViewport:
	var v := SubViewport.new()
	v.size = FELD
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var w := WorldEnvironment.new()
	w.environment = Environment.new()
	w.environment.background_mode = Environment.BG_COLOR
	w.environment.background_color = Color(0.05, 0.06, 0.07)
	w.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	w.environment.ambient_light_color = Color(0.5, 0.55, 0.6)
	w.environment.ambient_light_energy = 0.7
	w.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	v.add_child(w)
	var l := DirectionalLight3D.new()
	l.rotation = Vector3(-0.7, 0.6, 0)
	l.light_energy = 1.3
	v.add_child(l)
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % q[0])
	var s := (Look.variant(q[1], 0.35, 0.0) if String(q[0]).begins_with("asteroid") else Look.stoff(q[0], q[1])).duplicate() as ShaderMaterial
	s.set_shader_parameter("stoff", mit)
	m.material_override = s
	v.add_child(m)
	var b := m.mesh.get_aabb()
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.size = q[2] if q[2] > 0.0 else b.size.length() * 0.75
	c.far = 200
	c.basis = Basis.from_euler(Vector3(-0.45, 0.5, 0))
	c.position = b.get_center() + c.basis.z * (b.size.length() * 0.5 + 1.0)
	v.add_child(c)
	c.make_current()
	return v


func _process(_d: float) -> bool:
	n += 1
	if n < 12:
		return false
	var bild := Image.create(FELD.x * TEILE.size(), FELD.y * 2, false, Image.FORMAT_RGB8)
	for i in felder.size():
		var b := felder[i].get_texture().get_image()
		b.convert(Image.FORMAT_RGB8)
		bild.blit_rect(b, Rect2i(Vector2i.ZERO, FELD), Vector2i(i % TEILE.size() * FELD.x, i / TEILE.size() * FELD.y))
	bild.save_png("res://.tmp/stoffe.png")
	return true

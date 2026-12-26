extends SceneTree
## Vorher-nachher-Bild je Modell (mit Fenster starten). Oben das heile Modell, unten in der Mitte durchgeschnitten und auseinandergezogen,
## jedes Stueck in eigener Farbe. Links der alte Stand aus dem Ordner alt, rechts assets/meshes.
##   godot --path . -s tools/vergleich.gd -- alt=.tmp/vorher bilder=docs/vergleich MODELL ...
const FARBE := ["8fa3b5", "e0752d", "3fa56b", "c94f7c", "d9b23c", "5b7fd6", "9a62c7", "4fb3bf", "b5533c", "7d8f3a"]
const ZELLE := 520
var alt := ".tmp/vorher"
var bilder := "docs/vergleich"
var vp: SubViewport
var welt: Node3D
var c := Cutter.new()

func _initialize() -> void:
	await process_frame
	var ids := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("alt="): alt = a.trim_prefix("alt=")
		elif a.begins_with("bilder="): bilder = a.trim_prefix("bilder=")
		else: ids.push_back(a)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + bilder))
	_buehne()
	for id: String in ids:
		await _bild(id)
	c.free()
	print("== fertig: %d Bilder" % ids.size())
	quit()

func _buehne() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(ZELLE * 2, ZELLE * 2 + 40)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.0 + 80.0 / ZELLE
	cam.position = Vector3(1, -1, 10)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.17, 0.19)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.62, 0.75)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	cam.environment = e
	vp.add_child(cam)
	for q: Array in [[Vector3(-45, 35, 0), 1.6, Color(1, 0.95, 0.88)], [Vector3(20, -120, 0), 0.7, Color(0.6, 0.75, 1)]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = q[0]
		d.light_energy = q[1]
		d.light_color = q[2]
		vp.add_child(d)

func _text(t: String, at: Vector2) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 20)
	l.position = at
	vp.add_child(l)
	l.add_to_group("weg")

func _netz(m: Mesh, mat: Material, spalte: int, reihe: int, b: AABB, weg := Vector3.ZERO) -> void:
	var r := maxf(b.size.length() * 0.5, 0.0001) * (1.0 if reihe == 0 else 1.2)
	var bs := Basis.from_euler(Vector3(0.45, PI - 0.6, 0.0)).scaled(Vector3.ONE * 0.47 / r)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.transform = Transform3D(bs, Vector3(spalte + 0.5, -reihe - 0.5, 0) + bs * (weg - b.get_center()))
	welt.add_child(mi)

func _bild(id: String) -> void:
	if welt: welt.free()
	for l in get_nodes_in_group("weg"): l.free()
	welt = Node3D.new()
	vp.add_child(welt)
	var rahmen := AABB()
	for spalte in 2:
		var pfad := ("res://%s/%s.res" % [alt, id]) if spalte == 0 else "res://assets/meshes/%s.res" % id
		var m: Mesh = ResourceLoader.load(pfad, "", ResourceLoader.CACHE_MODE_IGNORE)
		var b := m.get_aabb()
		if spalte == 0: rahmen = b
		var mat := (Look.surface() as ShaderMaterial).duplicate()
		mat.set_shader_parameter("tex_scale", 0.55 / (b.size.length() * 0.5))
		_netz(m, mat, spalte, 0, rahmen)
		var raw := []
		for k in m.get_surface_count(): raw.push_back(m.surface_get_arrays(k))
		var n := Vector3.ZERO
		n[rahmen.get_longest_axis_index()] = 1.0
		var teile := await _schneiden(m, raw, b, rahmen.get_center() + rahmen.size * 0.013, n)
		teile.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.v.size() > y.v.size())
		var namen := ["vorher", "nachher"]
		_text("%s: %s" % [id, namen[spalte]], Vector2(spalte * ZELLE + 12, 8))
		_text("durchgeschnitten: %d Stücke" % teile.size() if teile.size() else "Schnitt trennt nicht", Vector2(spalte * ZELLE + 12, ZELLE + 44))
		for k in teile.size():
			var v: PackedVector3Array = teile[k].v
			var ab: Vector3 = teile[k].get("center", Vector3.ZERO)
			var kiste := AABB(v[0], Vector3.ZERO)
			for p in v: kiste = kiste.expand(p)
			var seite := signf((kiste.get_center() + ab - rahmen.get_center()).dot(n))
			var f := StandardMaterial3D.new()
			f.albedo_color = Color(FARBE[k % FARBE.size()])
			f.roughness = 0.7
			f.cull_mode = BaseMaterial3D.CULL_DISABLED
			_netz(Slicer.to_mesh(teile[k]), f, spalte, 1, rahmen, ab + n * seite * rahmen.get_longest_axis_size() * 0.1)
	for i in 4: await process_frame
	vp.get_texture().get_image().save_png("res://%s/%s.png" % [bilder, id])
	print("BILD ", id)


func _schneiden(m: Mesh, raw: Array, b: AABB, at: Vector3, n: Vector3) -> Array:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.visible = false
	root.add_child(mi)
	var s := Cutter.Solid.new()
	s.node = mi
	s.mi = mi
	s.size = b.get_longest_axis_size()
	s.fine = clampf(s.size / 0.14, 24.0, 48.0)
	c.tick += 5
	var d := n.cross(Vector3.UP if absf(n.y) < 0.8 else Vector3.RIGHT).normalized()
	var z := n.cross(d)
	var r := b.size.length() * 0.75
	var vor := []
	for k in 27:
		var o := at + z * lerpf(-r, r, k / 26.0)
		c.tick += 1
		c._mark(s, o - d * r, o + d * r, vor)
		vor = [o - d * r, o + d * r]
	c._commit(s)
	s.raw = raw
	var ws := s.fresh.duplicate()
	s.fresh = []
	await Cutter._calc(s, ws, ws.duplicate(), 0.0, Vector3.ONE, false, null, true)
	mi.queue_free()
	return s.parts

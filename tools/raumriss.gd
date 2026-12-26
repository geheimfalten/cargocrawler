extends SceneTree
## Zeichnet einzelne Raeume als aufgeschnittene Kaesten aus den Modellen des Spiels. Gebraucht von tools/raumriss.py, das die
## Raeume beschreibt und die Blaetter setzt:   godot --path . -s tools/raumriss.gd -- .tmp/zeichnung/raeume_in.json
## Teile: m Modell, b Quader, r Rohr, k Kugel, f Figur. Farben, Normalen und Tiefe wie bei tools/zeichnung.gd.
const OUT := ".tmp/zeichnung/"
var vp: SubViewport
var world: Node3D
var cam: Camera3D
var shader: Shader
var mats: Array[ShaderMaterial] = []
var nr := 0


func mat(c: Color, eigen := 0.0, feld := 0.0, fein := false, schnitt := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	nr += 1
	for q: Array in [["farbe", c], ["bruch", 0], ["eigen", eigen], ["feld", feld], ["kennung", 2047.0 if schnitt else float(nr % 990 + (1010 if fein else 1))]]:
		m.set_shader_parameter(q[0], q[1])
	mats.push_back(m)
	return m


func show(mesh: Mesh, m: ShaderMaterial, xf: Transform3D) -> void:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.material_override = m
	i.transform = xf
	world.add_child(i)


func v(q: Array) -> Vector3:
	return Vector3(q[0], q[1], q[2])


func teil(q: Dictionary) -> void:
	match String(q.t):
		"m":
			var mesh: Mesh = load("res://assets/meshes/%s.res" % q.id)
			var s: float = q.get("s", 1.0)
			var b := Basis.from_euler(v(q.r) * PI / 180.0).scaled(Vector3.ONE * s)
			show(mesh, mat(Color("a9b1b0"), 1.0 if not q.has("f") else 0.35, 0.0, mesh.get_aabb().get_longest_axis_size() * s < 2.7) if not q.has("f") else mat(Color(q.f), 0.35), Transform3D(b, v(q.p)))
		"b":
			var b := BoxMesh.new()
			b.size = v(q.g)
			show(b, mat(Color(q.f), 0.0, q.get("feld", 0.0), false, q.get("schnitt", false)), Transform3D(Basis.from_euler(v(q.get("r", [0, 0, 0])) * PI / 180.0), v(q.p)))
		"r":
			var k := MeshKit.new()
			var pts := PackedVector3Array()
			for e: Array in q.pts:
				pts.push_back(v(e))
			k.mat(Color(q.f)).tube(pts, q.d, 14)
			show(k.commit(), mat(Color(q.f), 0.0, 0.0, true), Transform3D.IDENTITY)
		"k":
			var b := SphereMesh.new()
			b.radius = q.d
			b.height = q.d * 2.0
			show(b, mat(Color(q.f), 0.0, 0.0, true), Transform3D(Basis.IDENTITY, v(q.p)))
		"f":
			figur(q.id, Transform3D(Basis.from_euler(v(q.r) * PI / 180.0), v(q.p)))


## Figur im Schweben, Koerper zeigt nach -Z. Masse aus ihrem Koerperbau.
func figur(id: String, xf: Transform3D) -> void:
	var q := Figure.parts(id)
	var u := Figure.bau_von(id)
	var m := mat(Color.WHITE, 1.0, 0.0, true)
	var add := func(key: String, t: Transform3D) -> void:
		if q.has(key):
			show(q[key], m, xf * t)
	var lang := u.abstand
	add.call("chest", Transform3D(Basis.IDENTITY, Vector3(0, 0, -lang * 0.5)))
	add.call("waist", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	add.call("pelvis", Transform3D(Basis.IDENTITY, Vector3(0, 0, lang * 0.5)))
	var hals := Vector3(0, 0, -lang * 0.5) + u.hals
	var bn := Basis(Vector3.RIGHT, 0.5)
	add.call("neck", Transform3D(bn, hals))
	var head := Transform3D(Basis(Vector3.RIGHT, 0.1) * Basis(Vector3.UP, 0.35), hals + bn * Vector3(0, 0, -u.kopf))
	add.call("head", head)
	for s: float in [-1.0, 1.0]:
		var r := "_l" if s < 0.0 else "_r"
		add.call("ear" + r, head * Transform3D(Basis(Vector3.BACK, -s * (u.ohr_kippen if u.ohr_kippen < 3.0 else 0.0) * 0.5), Vector3(s * absf(u.ohr.x), u.ohr.y, u.ohr.z)))
		for vorn: bool in [true, false]:
			var a := (u.schulter if vorn else u.huefte) + Vector3(0, 0, -lang * 0.5 if vorn else lang * 0.5)
			a.x = s * absf(a.x)
			var l := u.arm if vorn else u.bein
			var sw := (1.0 if s > 0.0 else 0.2) if vorn else (-0.5 if s > 0.0 else -0.9)
			var b1 := Basis(Vector3.RIGHT, sw) * Basis(Vector3.BACK, s * 0.25)
			var b2 := Basis(Vector3.RIGHT, sw + (0.6 if vorn else -0.7)) * Basis(Vector3.BACK, s * 0.1)
			add.call(("arm" if vorn else "thigh") + r, Transform3D(b1, a))
			var e := a + b1 * Vector3(0, -l.x, 0)
			add.call(("forearm" if vorn else "shin") + r, Transform3D(b2, e))
			add.call(("hand" if vorn else "foot") + r, Transform3D(Basis(Vector3.RIGHT, -0.2), e + b2 * Vector3(0, -l.y, 0)))
	var k := MeshKit.new()
	var an := Vector3(0, 0, lang * 0.5) + u.schwanz_an
	var g := u.schwanz_laenge * (0.9 if u.marder else 1.0) * (1.0 if u.marder else u.gross)
	g = clampf(g, 0.35, 0.95)
	var c := Figure.FUR if u.marder else (Color(u.schwanz_farben[0]) if u.schwanz_farben.size() else Figure.FUR)
	k.mat(c).tube(MeshKit.smooth_points(PackedVector3Array([an, an + Vector3(0, 0.05, 0.25) * g, an + Vector3(0.05, 0.16, 0.55) * g, an + Vector3(0.1, 0.14, 0.82) * g, an + Vector3(0.12, 0.04, 1.0) * g]), 5), 0.07 if u.marder else 0.045, 12)
	show(k.commit(), m, xf)


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var ein: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://" + OS.get_cmdline_user_args()[0]))
	shader = load("res://tools/zeichnung.gdshader")
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.use_hdr_2d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.positional_shadow_atlas_size = 0
	root.add_child(vp)
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.5
	cam.far = 380.0
	vp.add_child(cam)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.86, 0.93, 1.0)
	e.ambient_light_energy = 0.66
	e.ssao_enabled = true
	e.ssao_radius = 0.8
	e.ssao_intensity = 2.4
	e.ssao_light_affect = 0.35
	cam.environment = e
	for q: Array in [[Vector3(0.62, 0.85, -0.2), 0.95, true], [Vector3(0.5, 0.15, -0.85), 0.3, false]]:
		var l := DirectionalLight3D.new()
		vp.add_child(l)
		l.look_at_from_position(q[0], Vector3.ZERO)
		l.light_energy = q[1]
		l.shadow_enabled = q[2]
		l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		l.directional_shadow_max_distance = 300.0
		l.shadow_bias = 0.06
		l.shadow_normal_bias = 1.2
		l.shadow_blur = 1.6
	var pfad := OUT + "raeume.json"
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pfad)) if FileAccess.file_exists(pfad) else {"bilder": {}}
	meta["massstab"] = 1.0
	for name_: String in ein.raeume:
		if world:
			world.queue_free()
		mats.clear()
		nr = 0
		world = Node3D.new()
		vp.add_child(world)
		for q: Dictionary in ein.raeume[name_].teile:
			teil(q)
		for a: Dictionary in ein.raeume[name_].ansichten:
			meta.bilder[a.name] = await ansicht(a)
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	f.store_string(JSON.stringify(meta))
	f.close()
	quit()


## Achsen kommen fertig aus raumriss.py, damit die eingezeichneten Wege genau passen.
func ansicht(a: Dictionary) -> Dictionary:
	var b := Basis(v(a.rechts), v(a.oben), v(a.zurueck))
	var w := int(a.b) * 2
	var h := int(a.h) * 2
	var ppm: float = a.ppm * 2.0
	var rand := 24
	var nx := ceili(w / 2400.0)
	var ny := ceili(h / 1700.0)
	var tw := ceili(w * 0.5 / nx) * 2
	var th := ceili(h * 0.5 / ny) * 2
	vp.size = Vector2i(tw + rand * 2, th + rand * 2)
	cam.size = vp.size.y / ppm
	for tx in nx:
		for ty in ny:
			var o := Vector3((tw * (tx + 0.5) - w * 0.5) / ppm, (h * 0.5 - th * (ty + 0.5)) / ppm, 0)
			cam.transform = Transform3D(b, v(a.ziel) + b * o + b.z * 120.0)
			for k in 3:
				for m in mats:
					m.set_shader_parameter("durchgang", k)
				for i in 4:
					await process_frame
				var img := vp.get_texture().get_image()
				img.convert(Image.FORMAT_RGBAH)
				var f := FileAccess.open(OUT + "%s_%d_%d_%d.bin" % [a.name, k, tx, ty], FileAccess.WRITE)
				f.store_buffer(img.get_data())
				f.close()
	print("%s: %d x %d" % [a.name, w, h])
	return {"w": w, "h": h, "nx": nx, "ny": ny, "tw": tw, "th": th, "rand": rand, "punkte": {}}

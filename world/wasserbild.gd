extends Node3D
## Wasseroberflaeche: Teilchen als weiche Flecken in ein kleines Nebenbild, daraus eine glatte Haut
## Nebenbild: R Dichte, G Tiefe x Dichte, B Frost x Dichte
## Einfacher Renderer (Web): Kugeln mit gemeinsamer Normale, kit/wasser_kugel.gdshader

const TEIL := 0.5                  ## Kantenlaenge des Nebenbilds gegen das Hauptbild

var wasser: Wasser
var _einfach := false
var _neben: SubViewport
var _kam: Camera3D
var _mm: MultiMeshInstance3D
var _haut: MeshInstance3D
var _stoff: ShaderMaterial
var _fleck: ShaderMaterial


func _ready() -> void:
	_einfach = RenderingServer.get_rendering_device() == null
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_mm = MultiMeshInstance3D.new()
	_mm.multimesh = MultiMesh.new()
	_mm.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_mm.multimesh.use_custom_data = true
	_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mm.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mm.custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
	if _einfach:
		var k := SphereMesh.new()
		k.radius = 1.0
		k.height = 2.0
		k.radial_segments = 12
		k.rings = 6
		_mm.multimesh.mesh = k
		_mm.multimesh.instance_count = wasser.grenze + 40
		_stoff = ShaderMaterial.new()
		_stoff.shader = preload("res://kit/wasser_kugel.gdshader")
		_mm.material_override = _stoff
		_faerben()
		add_child(_mm)
		return
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	_mm.multimesh.mesh = q
	_mm.multimesh.instance_count = wasser.grenze + 40
	_fleck = ShaderMaterial.new()
	_fleck.shader = preload("res://kit/wasser_fleck.gdshader")
	_mm.material_override = _fleck
	_neben = SubViewport.new()
	_neben.own_world_3d = true
	_neben.use_hdr_2d = true
	_neben.transparent_bg = false
	_neben.msaa_3d = Viewport.MSAA_DISABLED
	_neben.positional_shadow_atlas_size = 0
	_neben.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_neben)
	_neben.add_child(_mm)
	_kam = Camera3D.new()
	_kam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_kam.environment = e
	_neben.add_child(_kam)
	_haut = MeshInstance3D.new()
	_haut.mesh = q
	_stoff = ShaderMaterial.new()
	_stoff.shader = preload("res://kit/wasser_haut.gdshader")
	_stoff.set_shader_parameter("dichte", _neben.get_texture())
	_haut.material_override = _stoff
	_faerben()
	_haut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_haut.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_haut.custom_aabb = _mm.custom_aabb
	_haut.visible = false
	add_child(_haut)
	RenderingServer.frame_pre_draw.connect(_vor_dem_bild)


## Treibstoff: Bernstein
func _faerben() -> void:
	if wasser.art != "sprit":
		return
	_stoff.set_shader_parameter("tief", Color(0.95, 0.46, 0.12))
	_stoff.set_shader_parameter("satt", 0.34)
	_stoff.set_shader_parameter("saum", Color(1.0, 0.80, 0.58))
	_stoff.set_shader_parameter("ton", Vector3(0.98, 0.72, 0.46))
	if not _einfach:
		_haut.sorting_offset = 0.5 # vor dem Wasser


func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_vor_dem_bild):
		RenderingServer.frame_pre_draw.disconnect(_vor_dem_bild)


func _process(_dt: float) -> void:
	var n := wasser.p.size()
	var m := n + wasser.gaeste.size()
	_mm.visible = m > 0
	if not _einfach:
		_haut.visible = m > 0
		_neben.render_target_update_mode = SubViewport.UPDATE_ALWAYS if m > 0 else SubViewport.UPDATE_DISABLED
	if m == 0:
		return
	var t := wasser.anteil()
	var mm := _mm.multimesh
	m = mini(m, mm.instance_count)
	mm.visible_instance_count = m
	var alt := wasser.alt
	var p := wasser.p
	var gleich := alt.size() == n
	if n > 0 and wasser.art == "wasser" and not _einfach: # grosse Massen satter
		_stoff.set_shader_parameter("satt", clampf(0.10 + (Wasser.abstand(wasser.l[0]) - 0.063) * 1.3, 0.10, 0.45))
	var mal := 0.82 if _einfach else 1.05
	for i in mini(n, m):
		var at := alt[i].lerp(p[i], t) if gleich else p[i]
		var r := Wasser.abstand(wasser.l[i]) * mal
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(r, r, r)), at))
		var zur := Vector3.ZERO # Mitte des Stuecks gegen das Teilchen
		if _einfach and wasser.haufen[i] >= 0 and wasser.haufen[i] < wasser.stuecke.size():
			zur = (wasser.stuecke[wasser.haufen[i]].mitte as Vector3 - at).limit_length(r * 4.0)
		if not _einfach:
			zur = wasser.v[i] # Flecken in Flugrichtung gestreckt
		mm.set_instance_custom_data(i, Color(wasser.frost[i], zur.x, zur.y, zur.z))
	for i in range(n, m):
		var g := wasser.gaeste[i - n]
		var r := Wasser.abstand(g.w) * mal
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(r, r, r)), Vector3(g.x, g.y, g.z)))
		mm.set_instance_custom_data(i, Color(0, 0, 0, 0))


## Nebenkamera deckungsgleich mit der Hauptkamera
func _vor_dem_bild() -> void:
	if not is_inside_tree() or not _haut.visible:
		return
	var v := get_viewport()
	var c := v.get_camera_3d()
	if c == null:
		return
	var g := Vector2i(Vector2(v.get_visible_rect().size) * TEIL * v.scaling_3d_scale).max(Vector2i(16, 16))
	if v is Window:
		g = Vector2i(Vector2((v as Window).size) * TEIL * v.scaling_3d_scale).max(Vector2i(16, 16))
	if _neben.size != g:
		_neben.size = g
	var x := c.global_transform
	_kam.fov = c.fov
	_kam.keep_aspect = c.keep_aspect
	_kam.near = c.near
	_kam.far = c.far
	_kam.h_offset = c.h_offset
	_kam.v_offset = c.v_offset
	_kam.global_transform = x
	_kam.force_update_transform() # sonst gilt der Blick erst im naechsten Bild
	RenderingServer.camera_set_transform(_kam.get_camera_rid(), _kam.get_camera_transform())
	var inv := x.affine_inverse()
	var nah := INF
	var fern := 0.0
	var gross := 0.32
	for x_ in wasser.l:
		gross = maxf(gross, Wasser.abstand(x_) * 1.1)
	for i in wasser.p.size() + wasser.gaeste.size():
		var o: Vector3 = wasser.p[i] if i < wasser.p.size() else Vector3(wasser.gaeste[i - wasser.p.size()].x, wasser.gaeste[i - wasser.p.size()].y, wasser.gaeste[i - wasser.p.size()].z)
		var q := inv * o
		var r := gross
		if q.z > r:
			continue
		var z := maxf(-q.z, 0.05)
		nah = minf(nah, maxf(z - r, 0.02))
		fern = maxf(fern, z + r)
	if nah == INF:
		nah = 0.0
		fern = 1.0
	for s: ShaderMaterial in [_fleck, _stoff]:
		s.set_shader_parameter("nah", nah)
		s.set_shader_parameter("spanne", maxf(fern - nah, 0.5))


func truebung(t: float) -> void:
	if _stoff:
		_stoff.set_shader_parameter("schmutz", t)


func strom(an: float) -> void:
	if _stoff:
		_stoff.set_shader_parameter("strom", an)

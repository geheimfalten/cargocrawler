class_name Einbrand
extends CompositorEffect
## Kamerasensor: sehr helle Lichter brennen sich ein und ziehen Spuren, die erst schnell, dann langsam verblassen.
## Rechnet vor Tonwertkurve und Anzeige, deshalb brennen HUD und Menues nicht ein. Nur Forward+, abschaltbar mit ohneeinbrand.

const Code := preload("res://kit/einbrand_code.gd")
const SCHWELLE := 10.0                ## ab dieser Helligkeit (HDR), angestrahlte Waende bleiben darunter
const VOLL := 14.0
const STAERKE := 0.8
const SPRUNG := 0.7                   ## rad je Bild, darueber keine Spur
const KREIS := &"einbrand"

var fackeln: Array[Vector3] = []      ## Weltorte, je Bild von CameraRig
var _namen: Array[int] = []           ## Instanz-ID je Fackel
var _alt := {}                        ## Instanz-ID -> Bildort im letzten Bild
var _rd: RenderingDevice
var _shader: Array[RID] = []
var _rohr: Array[RID] = []
var _probe: RID
var _lage := Transform3D.IDENTITY
var _erst := true
var _zeit := 0


static func moeglich() -> bool:
	return RenderingServer.get_rendering_device() != null and RenderingServer.get_current_rendering_method() == "forward_plus" and not OS.get_cmdline_user_args().has("ohneeinbrand")


func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	RenderingServer.call_on_render_thread(_bauen)


func _bauen() -> void:
	_rd = RenderingServer.get_rendering_device()
	if _rd == null:
		return
	for text: String in [Code.SAMMELN, Code.ZEIGEN]:
		var quelle := RDShaderSource.new()
		quelle.source_compute = text
		var fertig := _rd.shader_compile_spirv_from_source(quelle)
		if fertig.compile_error_compute != "":
			push_error(fertig.compile_error_compute)
			return
		var s := _rd.shader_create_from_spirv(fertig)
		_shader.push_back(s)
		_rohr.push_back(_rd.compute_pipeline_create(s))
	var z := RDSamplerState.new()
	z.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	z.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	_probe = _rd.sampler_create(z)


func _notification(was: int) -> void:
	if was == NOTIFICATION_PREDELETE and _rd:
		for s in _shader: # Pipelines haengen daran
			_rd.free_rid(s)
		if _probe.is_valid():
			_rd.free_rid(_probe)


## Weltorte der brennenden Fackeln fuer dieses Bild
func merken() -> void:
	fackeln.clear()
	_namen.clear()
	for f in Flare.all:
		if is_instance_valid(f.core) and f.core.is_inside_tree():
			fackeln.push_back(f.core.get_global_transform_interpolated().origin)
			_namen.push_back(f.get_instance_id())


func _satz(nr: int, teile: Array) -> RID:
	var l: Array[RDUniform] = []
	for k in teile.size():
		var u := RDUniform.new()
		u.binding = k
		u.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE if teile[k][0] else RenderingDevice.UNIFORM_TYPE_IMAGE
		if teile[k][0]:
			u.add_id(_probe)
		u.add_id(teile[k][1])
		l.push_back(u)
	return UniformSetCacheRD.get_cache(_shader[nr], 0, l)


func _lauf(nr: int, satz: RID, werte: PackedFloat32Array, g: Vector2i) -> void:
	var b := werte.to_byte_array()
	var c := _rd.compute_list_begin()
	_rd.compute_list_bind_compute_pipeline(c, _rohr[nr])
	_rd.compute_list_bind_uniform_set(c, satz, 0)
	_rd.compute_list_set_push_constant(c, b, b.size())
	_rd.compute_list_dispatch(c, ceili(g.x / 8.0), ceili(g.y / 8.0), 1)
	_rd.compute_list_end()


func _render_callback(_art: int, daten: RenderData) -> void:
	var puffer := daten.get_render_scene_buffers() as RenderSceneBuffersRD
	var szene := daten.get_render_scene_data()
	if _rohr.size() < 2 or puffer == null or szene == null:
		return
	var g := puffer.get_internal_size()
	if g.x < 16 or g.y < 16:
		return
	var klein := g / 2
	var leer := _erst
	if not puffer.has_texture(KREIS, &"ladung"): # neu nach jeder Groessenaenderung
		puffer.create_texture(KREIS, &"ladung", RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT, RenderingDevice.TEXTURE_SAMPLES_1, klein, 1, 1, true, false)
		leer = true
	var ladung := puffer.get_texture(KREIS, &"ladung")
	var bild := puffer.get_color_layer(0)

	var jetzt := Time.get_ticks_usec()
	var dt := clampf((jetzt - _zeit) / 1e6, 0.001, 0.1)
	_zeit = jetzt
	var lage := szene.get_cam_transform()
	var pr := szene.get_cam_projection()
	var weite := Vector2(1.0 / absf(pr.x.x), 1.0 / absf(pr.y.y))
	var q := Quaternion((lage.basis.inverse() * _lage.basis).orthonormalized())
	var winkel := q.get_angle()
	var achse := q.get_axis() if winkel > 0.0002 else Vector3.UP
	if winkel > PI:
		winkel -= TAU
	var schritte := 1
	if not leer and absf(winkel) > 0.0002 and absf(winkel) < SPRUNG:
		schritte = clampi(ceili(absf(winkel) / (2.0 * weite.y) * klein.y / 2.0), 1, 24)
	_lage = lage
	_erst = false

	var orte := {}
	var spur: Array[float] = []
	var dick: Array[float] = []
	var ins := lage.affine_inverse()
	for k in mini(fackeln.size(), 3):
		var v := ins * fackeln[k]
		if v.z > -0.05:
			continue
		var o := Vector2(v.x / -v.z / weite.x * 0.5 + 0.5, 0.5 - v.y / -v.z / weite.y * 0.5)
		orte[_namen[k]] = o
		var von: Vector2 = _alt.get(_namen[k], o)
		if von.distance_to(o) > 0.6:
			von = o
		spur.append_array([von.x, von.y, o.x, o.y])
		dick.push_back(maxf(0.035 / -v.z / weite.y * 0.5, 1.2 / klein.y))
	_alt = orte
	var zahl := float(dick.size())
	spur.resize(12)
	dick.resize(3)

	var w := PackedFloat32Array([achse.x, achse.y, achse.z, winkel, weite.x, weite.y, dt, schritte])
	w.append_array(PackedFloat32Array(spur))
	w.append_array(PackedFloat32Array(dick))
	w.append_array(PackedFloat32Array([zahl, SCHWELLE, VOLL, 1.0 if leer else 0.0, 0.0]))
	_lauf(0, _satz(0, [[true, bild], [false, ladung]]), w, klein)
	_lauf(1, _satz(1, [[false, bild], [true, ladung]]), PackedFloat32Array([STAERKE, 0, 0, 0]), g)

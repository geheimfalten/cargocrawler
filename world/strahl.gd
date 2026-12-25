class_name Strahl
extends MeshInstance3D
## Triebwerksstrahl. Die Strahlachse ist -Z. Man setzt nur `ziel` (0 aus, 1 voller Schub);
## Zuenden, Aussetzen und Abschalten ergeben sich daraus. `druck` ist der Umgebungsdruck
## (0 Vakuum, 1 dichte Luft), solange er nicht an diesem Strahl selbst gesetzt wird.

enum Art { HAUPT, STEUER, MARDER, MARDER_KLEIN }

## laenge und radius in Metern, farben, helligkeit
const ARTEN := {
	Art.HAUPT: {"laenge": 7.0, "radius": 1.1, "kern": Color("e8f6ff"), "rand": Color("5aa8ff"), "hell": 1.0, "blitz": 1.0},
	Art.STEUER: {"laenge": 1.6, "radius": 0.16, "kern": Color("fff2dc"), "rand": Color("ffb070"), "hell": 1.1, "blitz": 0.8},
	Art.MARDER: {"laenge": 0.34, "radius": 0.02, "kern": Color("dff4ff"), "rand": Color("62c4ff"), "hell": 1.15, "blitz": 0.6},
	Art.MARDER_KLEIN: {"laenge": 0.2, "radius": 0.012, "kern": Color("dff4ff"), "rand": Color("62c4ff"), "hell": 1.1, "blitz": 0.5},
}
const RING := 20
const LAUF := 14
const SCHATTIERER := preload("res://world/strahl.gdshader")
const FLIMMERN := preload("res://world/strahl_flimmern.gdshader")

## Umgebungsdruck fuer alle Strahlen ohne eigenen Wert. Das Spiel spielt im Vakuum.
static var umgebung := 0.0
static var _mesh: ArrayMesh

var ziel := 0.0
var druck := -1.0
var stoerung := 0.0
var skala := 1.0
var _s := 0.0
var _zuend := 0.0
var _blitz := 0.0
var _an := false
var _aus := false
var _blitz_art := 1.0
var _mat: ShaderMaterial
var _flim: MeshInstance3D
var _fmat: ShaderMaterial
var _samen := 0.0
var _sputter := 0.0


static func neu(art: Art, skala_ := 1.0) -> Strahl:
	var s := Strahl.new()
	var d: Dictionary = ARTEN[art]
	s.skala = skala_
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.mesh = _form()
	s._samen = randf() * 50.0
	s._blitz_art = d.blitz
	var m := ShaderMaterial.new()
	m.shader = SCHATTIERER
	m.set_shader_parameter("laenge", d.laenge * skala_)
	m.set_shader_parameter("radius", d.radius * skala_)
	m.set_shader_parameter("kern_farbe", d.kern)
	m.set_shader_parameter("rand_farbe", d.rand)
	m.set_shader_parameter("helligkeit", d.hell)
	m.set_shader_parameter("samen", s._samen)
	s._mat = m
	s.material_override = m
	var r: float = d.radius * skala_ * 7.0
	var l: float = d.laenge * skala_ * 1.8
	s.custom_aabb = AABB(Vector3(-r, -r, -l), Vector3(r * 2.0, r * 2.0, l))
	s.visible = false
	s.set_meta("laenge", d.laenge * skala_)
	s.set_meta("radius", d.radius * skala_)
	return s


## Eine Huelle fuer alle Strahlen: UV.x laeuft von der Duese zum Ende, UV.y um die Achse.
static func _form() -> ArrayMesh:
	if _mesh:
		return _mesh
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var nr := PackedVector3Array()
	var ix := PackedInt32Array()
	for j in LAUF + 1:
		var u := pow(float(j) / LAUF, 1.5)
		for i in RING + 1:
			var a := float(i) / RING
			v.push_back(Vector3(cos(a * TAU), sin(a * TAU), -u))
			nr.push_back(Vector3(cos(a * TAU), sin(a * TAU), 0))
			uv.push_back(Vector2(u, a))
	for j in LAUF:
		for i in RING:
			var k := j * (RING + 1) + i
			ix.append_array([k, k + 1, k + RING + 1, k + 1, k + RING + 2, k + RING + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nr
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	_mesh = ArrayMesh.new()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh.custom_aabb = AABB(Vector3(-8, -8, -16), Vector3(16, 16, 16))
	return _mesh


## Schub nimmt ab, danach verschwindet der Strahl von selbst.
func abschalten() -> void:
	ziel = 0.0
	_aus = true
	if _s < 0.01:
		queue_free()


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	var z := ziel
	# Aussetzen: der Schub stottert, je staerker die Stoerung, desto tiefer die Luecken
	if stoerung > 0.0 and z > 0.0:
		_sputter -= dt
		if _sputter < 0.0:
			_sputter = randf_range(0.03, 0.14)
			set_meta("luecke", randf() < stoerung * 0.7)
		if get_meta("luecke", false):
			z *= 1.0 - stoerung
	if not _an and z > 0.05:
		_an = true
		_zuend = 0.0
		_blitz = _blitz_art
	elif _an and _s < 0.02 and z < 0.02:
		_an = false
	if _an:
		_s = move_toward(_s, z, dt * (16.0 if z > _s else 4.5))
		_zuend = minf(_zuend + dt * 9.0, 1.0)
		_blitz = maxf(_blitz - dt * 7.0, 0.0)
	visible = _an
	if not _an:
		if _flim:
			_flim.visible = false
		if _aus:
			queue_free()
		return
	var p := druck if druck >= 0.0 else umgebung
	var flackern := 1.0 + 0.07 * sin(Time.get_ticks_msec() * 0.071 + _samen) + 0.05 * sin(Time.get_ticks_msec() * 0.19 + _samen * 3.0)
	_mat.set_shader_parameter("schub", _s * flackern)
	_mat.set_shader_parameter("druck", p)
	_mat.set_shader_parameter("zuend", _zuend * 1.2)
	_mat.set_shader_parameter("blitz", _blitz)
	_flimmern(p)


func _flimmern(p: float) -> void:
	if p < 0.2:
		if _flim:
			_flim.visible = false
		return
	if not _flim:
		_flim = MeshInstance3D.new()
		_flim.mesh = _form()
		_flim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fmat = ShaderMaterial.new()
		_fmat.shader = FLIMMERN
		_fmat.set_shader_parameter("laenge", get_meta("laenge"))
		_fmat.set_shader_parameter("radius", get_meta("radius"))
		_flim.material_override = _fmat
		var r: float = get_meta("radius") * 12.0
		var l: float = get_meta("laenge") * 2.0
		_flim.custom_aabb = AABB(Vector3(-r, -r, -l), Vector3(r * 2.0, r * 2.0, l))
		add_child(_flim)
	_flim.visible = true
	_fmat.set_shader_parameter("staerke", p * clampf(_s, 0.0, 1.0))

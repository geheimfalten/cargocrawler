extends Node
## Ein Bildschirm in der Welt, vor den die Kamera faehrt: Glas aufs Modell setzen, davorfahren, Maus und Tasten aufs Glas umrechnen.
## Benutzt vom Teilekatalog (katalog.gd) und vom Zentralcomputer (zentrale.gd). Die Welt laeuft dabei weiter.

const SCHIRM := preload("res://katalog_schirm.gdshader")

signal taste(k: Key, echo: bool)    ## Taste gedrueckt, B und Esc kommen beide als Esc
signal zeichen(t: String)           ## druckbares Zeichen, zum Tippen
signal abgerissen                   ## Glas weg oder Marder gestossen: der Besitzer soll schliessen

var haupt: Node
var bild: SubViewport               ## was auf dem Glas zu sehen ist
var am: MeshInstance3D              ## Glas, vor dem die Kamera gerade steht
var tippen := false                 ## es wird Text geschrieben, B ist dann ein Buchstabe
var frisch := 0                     ## so viele Bilder lang wird noch neu gezeichnet
var _auge: Camera3D
var _fahrt := 0.0
var _von := Transform3D.IDENTITY
var _maus := Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	bild = SubViewport.new()
	bild.disable_3d = true
	bild.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(bild)
	_auge = Camera3D.new()
	_auge.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_auge.near = 0.04
	_auge.far = 900.0
	add_child(_auge)


## Glasscheibe vor den Bildschirm eines Modells setzen. masse: [Mitte des Glases, Neigung in Grad, Groesse], Vorderseite nach -Z.
func scheibe(modell: MeshInstance3D, masse: Array) -> MeshInstance3D:
	var g := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = masse[2]
	g.mesh = q
	var neigung := Basis(Vector3.RIGHT, deg_to_rad(masse[1]))
	g.transform = Transform3D(neigung * Basis(Vector3.UP, PI), masse[0] + neigung * Vector3(0, 0, -0.0005))
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stoff := ShaderMaterial.new()
	stoff.shader = SCHIRM
	stoff.set_shader_parameter("bild", bild.get_texture())
	g.material_override = stoff
	modell.add_child(g)
	return g


## Bildpunkte so waehlen, dass die Schrift auf jedem Glas gleich hoch ist.
func einpassen(g: MeshInstance3D) -> void:
	var gr := (g.mesh as QuadMesh).size
	bild.size = Vector2i(roundi(732.0 * gr.x / gr.y), 732)


func hin(g: MeshInstance3D) -> void:
	am = g
	einpassen(g)
	_maus = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_fahrt = 0.0
	_von = haupt.cam.global_transform
	_auge.fov = haupt.cam.fov
	_auge.global_transform = _von
	_auge.make_current()
	haupt.hud.visible = false
	get_viewport().scaling_3d_scale = 1.0 # Schrift braucht die volle Aufloesung


func weg() -> void:
	am = null
	haupt.cam.make_current()
	haupt.view.visible = true
	haupt.hud.visible = true
	get_viewport().scaling_3d_scale = 0.77
	Input.mouse_mode = _maus


func _exit_tree() -> void:
	if am:
		Input.mouse_mode = _maus
		get_viewport().scaling_3d_scale = 0.77


func _process(dt: float) -> void:
	if am and (not is_instance_valid(am) or not am.is_visible_in_tree() or haupt.p.tension < 0.4):
		abgerissen.emit()
	if am:
		var gr := (am.mesh as QuadMesh).size
		var fenster := get_viewport().get_visible_rect().size
		var x := am.global_transform.orthonormalized()
		var hoch := maxf(gr.y, gr.x * fenster.y / fenster.x) / 0.9
		var ziel := Transform3D(x.basis, x.origin + x.basis.z * (hoch * 0.5 / tan(deg_to_rad(27.0))))
		_fahrt = minf(1.0, _fahrt + dt / 0.45)
		var w := smoothstep(0.0, 1.0, _fahrt)
		_auge.global_transform = _von.interpolate_with(ziel, w)
		_auge.fov = lerpf(haupt.cam.fov, 54.0, w)
		haupt.view.visible = w < 0.35 # der Marder schwebt sonst im Bild
	if frisch > 0:
		frisch -= 1
		bild.render_target_update_mode = SubViewport.UPDATE_ONCE


## Tasten und Maus gehen zuerst hierher.
func _input(e: InputEvent) -> void:
	if am == null:
		return
	if e is InputEventKey:
		if not e.pressed:
			return
		var k: Key = (e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode else (e as InputEventKey).keycode
		if k == KEY_F11:
			return
		get_viewport().set_input_as_handled()
		var u := (e as InputEventKey).unicode
		if u >= 32:
			zeichen.emit(char(u))
		if tippen and k == KEY_B:
			return
		taste.emit(KEY_ESCAPE if k == KEY_B else k, e.echo)
	elif e is InputEventMouse:
		get_viewport().set_input_as_handled()
		var c := e.duplicate() as InputEventMouse
		c.position = punkt((e as InputEventMouse).position)
		c.global_position = c.position
		if c is InputEventMouseMotion:
			(c as InputEventMouseMotion).relative = c.position - punkt((e as InputEventMouse).position - (e as InputEventMouseMotion).relative)
		bild.push_input(c, true)


## Mausort im Fenster -> Bildpunkt auf dem Glas
func punkt(at: Vector2) -> Vector2:
	var x := am.global_transform.orthonormalized()
	var h: Variant = Plane(x.basis.z, x.origin).intersects_ray(_auge.project_ray_origin(at), _auge.project_ray_normal(at))
	if h == null:
		return Vector2(-1, -1)
	var l := x.affine_inverse() * (h as Vector3)
	var gr := (am.mesh as QuadMesh).size
	return Vector2(l.x / gr.x + 0.5, 0.5 - l.y / gr.y) * Vector2(bild.size)


## Bildpunkt auf dem Glas -> Mausort im Fenster (fuer Proben)
func fenster(at: Vector2) -> Vector2:
	var u := at / Vector2(bild.size)
	var gr := (am.mesh as QuadMesh).size
	return _auge.unproject_position(am.global_transform.orthonormalized() * Vector3((u.x - 0.5) * gr.x, (0.5 - u.y) * gr.y, 0))

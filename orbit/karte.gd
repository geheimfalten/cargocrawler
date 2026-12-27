extends CanvasLayer
## Sternenkarte (Taste M): das ganze System als Modell. Ziel waehlen, mit dem Schiff hinfliegen, in dem man gerade sitzt.
## Waehrend sie offen ist, steht das Spiel.

const System := preload("res://orbit/system.gd")
const Himmel := preload("res://orbit/himmel.gd")
const Sprung := preload("res://orbit/sprung.gd")
var haupt: Node
var offen := false
var wahl := 0
var _vp: SubViewport
var _bild: TextureRect
var _auge: Camera3D
var _dreh := Vector2(0.6, 0.62)
var _weit := 88.0
var _mitte := Vector3.ZERO
var _netze := {}              ## Name -> MeshInstance3D
var _ringe := {}
var _zeit := 0.0
var _oben: Control
var _marken: Array = []       ## [Bildpunkt, Nummer]
var _maus := Input.MOUSE_MODE_CAPTURED
var _zieht := false
var _hinweis := ""


func _ready() -> void:
	layer = 6
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.msaa_3d = Viewport.MSAA_2X
	add_child(_vp)
	_bild = TextureRect.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_bild)
	_oben = Control.new()
	_oben.set_anchors_preset(Control.PRESET_FULL_RECT)
	_oben.draw.connect(_malen)
	add_child(_oben)
	_auge = Camera3D.new()
	_auge.fov = 42.0
	_auge.far = 400.0
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.008, 0.011, 0.018)
	e.glow_enabled = true
	e.glow_intensity = 0.7
	e.glow_hdr_threshold = 1.0
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	_auge.environment = e
	_vp.add_child(_auge)
	var sonne := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	sonne.mesh = q
	var sm := ShaderMaterial.new()
	sm.shader = load("res://orbit/sonne.gdshader")
	sm.set_shader_parameter("farbe", Color(1.0, 0.9, 0.72))
	sm.set_shader_parameter("kern", 0.24)
	sonne.material_override = sm
	sonne.scale = Vector3.ONE * 10.0
	_vp.add_child(sonne)
	for n: String in System.KOERPER:
		var k: Dictionary = System.KOERPER[n]
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % k.netz)
		m.material_override = Himmel._planet(k, Vector3(0.35, 0.93, 0.1).normalized())
		_vp.add_child(m)
		_netze[n] = m
		if k.has("ring"):
			var r := MeshInstance3D.new()
			r.mesh = load("res://assets/meshes/hk_ring.res")
			var rm := ShaderMaterial.new()
			rm.shader = load("res://orbit/ring.gdshader")
			rm.set_shader_parameter("hell", 1.6)
			r.material_override = rm
			_vp.add_child(r)
			_ringe[n] = r
		if k.um == "":
			_vp.add_child(_linie(k.bahn, 0.16))
	# der Guertel zwischen Wueste und Ringplanet
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = load("res://assets/meshes/splitter_2.res")
	mm.instance_count = 500
	for k in 500:
		var a := randf() * TAU
		var r := 20.0 + randfn(0.0, 0.8)
		mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(randf(), randf(), randf()) * TAU).scaled(Vector3.ONE * randf_range(0.08, 0.3)), Vector3(cos(a) * r, randfn(0.0, 0.25), sin(a) * r)))
	var g := MultiMeshInstance3D.new()
	g.multimesh = mm
	g.material_override = Look.variant(1.0, 0.3, 0.0)
	_vp.add_child(g)
	var o := OmniLight3D.new()
	o.omni_range = 60.0
	o.omni_attenuation = 0.4
	o.light_energy = 2.2
	_vp.add_child(o)


static func _linie(r: float, staerke: float) -> MeshInstance3D:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for k in 129:
		im.surface_add_vertex(Vector3(cos(TAU * k / 128.0) * r, 0, sin(TAU * k / 128.0) * r))
	im.surface_end()
	var m := MeshInstance3D.new()
	m.mesh = im
	m.material_override = Look.glow(Color(0.45, 0.8, 0.85), 1.0, staerke)
	return m


func _ort(n: String) -> Vector3:
	var k: Dictionary = System.KOERPER[n]
	var a: float = TAU * _zeit / k.takt + hash(n) % 628 / 100.0
	var p: Vector3 = Vector3(cos(a), 0, sin(a)) * float(k.bahn)
	return p + (_ort(k.um) if k.um != "" else Vector3.ZERO)


func auf() -> void:
	offen = true
	visible = true
	wahl = haupt.level.ort
	_hinweis = ""
	_maus = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_zeit = haupt.level.uhr.zeit


func zu() -> void:
	offen = false
	visible = false
	get_tree().paused = false
	Input.mouse_mode = _maus
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED


func los() -> void:
	var warum: String = haupt.level.losfliegen(wahl)
	if warum == "":
		zu()
		haupt.hud.say("Kurs auf %s. %s" % [System.ORTE[wahl].name, "Der Kern lädt." if haupt.level.sprung and haupt.level.sprung.phase != "" else "Halt dich fest."], 5.0)
	else:
		_hinweis = warum


func _input(e: InputEvent) -> void:
	if haupt.bot:
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_M:
		if offen:
			zu()
		elif not haupt.katalog.offen:
			auf()
		get_viewport().set_input_as_handled()
		return
	if not offen:
		return
	get_viewport().set_input_as_handled()
	if e is InputEventKey and e.pressed:
		match (e as InputEventKey).keycode:
			KEY_ESCAPE:
				zu()
			KEY_ENTER, KEY_KP_ENTER:
				los()
			KEY_UP, KEY_LEFT, KEY_W, KEY_A:
				waehlen(posmod(wahl - 1, System.ORTE.size()))
			KEY_DOWN, KEY_RIGHT, KEY_S, KEY_D:
				waehlen(posmod(wahl + 1, System.ORTE.size()))
	elif e is InputEventMouseMotion and _zieht:
		_dreh += Vector2(-(e as InputEventMouseMotion).relative.x, (e as InputEventMouseMotion).relative.y) * 0.005
		_dreh.y = clampf(_dreh.y, 0.08, 1.5)
	elif e is InputEventMouseButton:
		var b := e as InputEventMouseButton
		if b.button_index == MOUSE_BUTTON_WHEEL_UP and b.pressed:
			_weit = maxf(8.0, _weit * 0.88)
		elif b.button_index == MOUSE_BUTTON_WHEEL_DOWN and b.pressed:
			_weit = minf(110.0, _weit / 0.88)
		elif b.button_index == MOUSE_BUTTON_LEFT:
			_zieht = b.pressed
			if b.pressed:
				if _knopf().has_point(b.position):
					los()
					return
				for q: Array in _marken:
					if (q[0] as Rect2).has_point(b.position):
						waehlen(q[1])


func waehlen(k: int) -> void:
	wahl = k
	_hinweis = ""


func _process(dt: float) -> void:
	if not offen:
		return
	_zeit += dt * 2.0
	_vp.size = _bild.size
	_bild.texture = _vp.get_texture()
	for n: String in _netze:
		var k: Dictionary = System.KOERPER[n]
		var at := _ort(n)
		var achse := Vector3(0.35, 0.93, 0.1).normalized()
		var x := achse.cross(Vector3.BACK).normalized()
		var bs := Basis(x, achse, x.cross(achse))
		for m: MeshInstance3D in [_netze[n], _ringe.get(n)]:
			if m == null:
				continue
			m.transform = Transform3D(bs * Basis(Vector3.UP, _zeit * 0.1) * Basis.from_scale(Vector3.ONE * float(k.r) / float(k.get("masse", 1.0))), at)
			var s := m.material_override as ShaderMaterial
			s.set_shader_parameter("sonne", -at.normalized())
			s.set_shader_parameter("mitte", at)
			s.set_shader_parameter("radius", k.r)
	# Nah heran folgt der Blick dem gewaehlten Ziel, weit weg zeigt er das ganze System
	var nah := smoothstep(60.0, 25.0, _weit)
	_mitte = _mitte.lerp(_ort(System.ORTE[wahl].bei) * nah, 1.0 - exp(-dt * 5.0))
	var b := Basis(Vector3.UP, _dreh.x) * Basis(Vector3.RIGHT, -_dreh.y)
	_auge.transform = Transform3D(b, _mitte + b.z * _weit)
	_oben.queue_redraw()


## Was man dort betreten kann. Das eigene Schiff ist, sobald es fliegt, immer dort, wo man selbst ist.
func _an_bord(nr: int) -> String:
	var flug: bool = haupt.level.flug
	var namen: Array = System.an_bord(nr, flug).map(func(q: String) -> String: return System.BORD[q].name + (" (Händler)" if System.BORD[q].has("haendler") else ""))
	if flug and nr == haupt.level.ort:
		namen.push_back(System.BORD.eigner.name)
	return ", ".join(namen)


func _knopf() -> Rect2:
	var g := _oben.size
	return Rect2(g.x - 372, g.y - 96, 330, 46)


func _malen() -> void:
	var g := _oben.size
	var f := ThemeDB.fallback_font
	var teal := Color(0.5, 0.95, 0.88)
	var hier: int = haupt.level.ort
	_marken.clear()
	_oben.draw_string(f, Vector2(42, 58), "Sternenkarte", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
	_oben.draw_string(f, Vector2(42, 82), "Alle Namen sind Arbeitstitel", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.6, 0.68, 0.72))
	for k in System.ORTE.size(): # Liste links
		var o: Dictionary = System.ORTE[k]
		var r := Rect2(34, 104 + k * 46, 400, 42)
		if k == wahl:
			_oben.draw_rect(r, Color(0.3, 0.75, 0.7, 0.22))
			_oben.draw_rect(Rect2(r.position, Vector2(3, r.size.y)), teal)
		_oben.draw_string(f, r.position + Vector2(14, 18), o.name + ("  (hier)" if k == hier else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE if k == wahl else Color(0.72, 0.78, 0.8))
		_oben.draw_string(f, r.position + Vector2(14, 35), _an_bord(k), HORIZONTAL_ALIGNMENT_LEFT, 380, 13, Color(1, 0.86, 0.6, 1.0 if k == wahl else 0.7))
		_marken.push_back([r, k])
	var weg: Vector2 = Vector2.INF
	for k in System.ORTE.size(): # Marken am Himmel
		var at := _ort(System.ORTE[k].bei)
		if _auge.is_position_behind(at):
			continue
		var p := _auge.unproject_position(at) * g / Vector2(_vp.size)
		if k == hier:
			weg = p
		var c := teal if k == wahl else Color(1, 0.86, 0.55, 0.7)
		var w := 16.0 if k == wahl else 9.0
		_oben.draw_arc(p, w, 0, TAU, 32, c, 1.6, true)
		if k == wahl or _weit < 30.0:
			_oben.draw_string(f, p + Vector2(w + 6, 5), System.ORTE[k].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c)
		_marken.push_back([Rect2(p - Vector2.ONE * 18, Vector2.ONE * 36), k])
	if weg != Vector2.INF and wahl != hier:
		var z := _auge.unproject_position(_ort(System.ORTE[wahl].bei)) * g / Vector2(_vp.size)
		_oben.draw_dashed_line(weg, z, Color(0.5, 0.95, 0.88, 0.6), 1.5, 8.0)
	# Beschreibung und Knopf
	var o: Dictionary = System.ORTE[wahl]
	var kasten := Rect2(g.x - 392, g.y - 292, 370, 262)
	_oben.draw_rect(kasten, Color(0.02, 0.035, 0.045, 0.8))
	_oben.draw_rect(kasten, Color(0.3, 0.6, 0.62, 0.5), false, 1.0)
	_oben.draw_string(f, kasten.position + Vector2(20, 36), o.name, HORIZONTAL_ALIGNMENT_LEFT, 330, 20, Color.WHITE)
	_oben.draw_multiline_string(f, kasten.position + Vector2(20, 64), o.text, HORIZONTAL_ALIGNMENT_LEFT, 330, 15, 3, Color(0.8, 0.86, 0.88))
	var wracks: int = (o.schiffe as Array).filter(func(q: Array) -> bool: return String(q[0]).begins_with("wrack")).size()
	_oben.draw_string(f, kasten.position + Vector2(20, 136), ("Mond mit Basis, " if o.has("weite") else "") + "%d große Wracks, %d Schiffe" % [wracks, (o.schiffe as Array).filter(func(q: Array) -> bool: return System.SCHIFFE.has(q[0])).size()], HORIZONTAL_ALIGNMENT_LEFT, 330, 14, Color(1, 0.86, 0.6))
	if wahl != hier and _hinweis == "":
		var hat: bool = Sprung.stand.karten.has(wahl)
		var satz := "Koordinaten vorhanden. Der Sprung kostet %d %% eines Kristalls." % ceili(Sprung.kosten(hier, wahl) * 100.0) if hat else "Keine Koordinaten. Datenkarte liegt bei: " + Sprung.liegt_bei(wahl)
		_oben.draw_multiline_string(f, kasten.position + Vector2(20, 160), satz, HORIZONTAL_ALIGNMENT_LEFT, 330, 14, 3, teal if hat else Color(1, 0.7, 0.4))
	if _hinweis != "":
		_oben.draw_multiline_string(f, kasten.position + Vector2(20, 176), _hinweis, HORIZONTAL_ALIGNMENT_LEFT, 330, 14, 2, Color(1, 0.55, 0.4))
	var b := _knopf()
	_oben.draw_rect(b, Color(0.3, 0.75, 0.7, 0.35 if wahl != hier else 0.12))
	_oben.draw_string(f, b.position + Vector2(0, 30), "Kern laden (Enter)" if wahl != hier else "Du bist hier", HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 17, Color.WHITE)
	_oben.draw_string(f, Vector2(42, g.y - 30), "Pfeile oder Klick: Ziel    Ziehen: drehen    Mausrad: Abstand    M oder Esc: schließen", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.65, 0.72, 0.75))

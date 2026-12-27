class_name Auswahl
extends CanvasLayer
## Wer geht hinaus? F3 oeffnet die Auswahl, das Spiel haelt so lange an. Jede Karte zeigt die lebende Figur, ihre Werte
## und wofuer man sie braucht. Gewechselt wird nur, wo der neue Koerper Platz hat.

const ORANGE := Color("e8793a")
const TUERKIS := Color(0.5, 0.95, 0.88)
const PAPIER := Color(0.92, 0.94, 0.95)
const FERN := Vector3(0, -6000, 0)    ## dort wirken keine Kraftfelder des Levels

var p: Player
var view: PlayerView
var offen := false
var _karten: Array[Button] = []
var _buehnen: Array[SubViewport] = []
var _i := 0
var _maus := Input.MOUSE_MODE_CAPTURED
var _meldung: Label
var _wurzel: Control
var _bau_n := 0


func _init(player: Player, v: PlayerView) -> void:
	p = player
	view = v
	layer = 20
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func auf() -> void:
	if offen or get_tree().paused:
		return
	offen = true
	if _wurzel == null:
		_bauen()
	visible = true
	_maus = Maus.modus
	Maus.modus = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_meldung.text = "Antippen wählt" if Maus.touch else "Pfeiltasten oder Maus, Eingabe wählt, P oder F3 schließt"
	_meldung.modulate = Color(1, 1, 1, 0.6)
	_waehle(maxi(0, Figure.WAHLBAR.find(Figure.wahl())))
	for b in _buehnen:
		b.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func zu() -> void:
	if not offen:
		return
	offen = false
	visible = false
	get_tree().paused = false
	Maus.modus = _maus
	for b in _buehnen:
		b.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _exit_tree() -> void:
	if offen:
		get_tree().paused = false


func _input(e: InputEvent) -> void:
	if not offen or not e is InputEventKey or not e.pressed:
		return
	match (e as InputEventKey).keycode:
		KEY_F3, KEY_P, KEY_ESCAPE: zu()
		KEY_LEFT, KEY_A: _waehle(posmod(_i - 1, _karten.size()))
		KEY_RIGHT, KEY_D: _waehle(posmod(_i + 1, _karten.size()))
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if not (e as InputEventKey).echo:
				_nehmen(_i)
	get_viewport().set_input_as_handled()


func _waehle(i: int) -> void:
	_i = i
	for k in _karten.size():
		_karten[k].add_theme_stylebox_override("normal", _rahmen(ORANGE if k == i else Color(0.3, 0.34, 0.38), 3 if k == i else 1))
		_karten[k].modulate = Color.WHITE if k == i else Color(0.78, 0.8, 0.82)


func _nehmen(i: int) -> void:
	var id: String = Figure.WAHLBAR[i]
	if id == Figure.wahl():
		zu()
		return
	var bau := Figure.bau_von(id)
	var frei := p.platz_fuer(bau)
	if frei == Vector3.INF:
		_meldung.text = "Hier ist es zu eng für %s. Such dir einen offeneren Ort." % bau.name
		_meldung.modulate = ORANGE
		return
	Figure.nimm(id)
	zu()
	p.verwandeln(bau, frei)
	view.neu_kleiden()


func _process(_dt: float) -> void:
	# Eine Vorschau je Bild aufbauen, damit das Oeffnen nicht haengt
	if offen and _bau_n < _buehnen.size():
		_figur_auf(_buehnen[_bau_n], Figure.WAHLBAR[_bau_n])
		_bau_n += 1


# --- Aufbau ----------------------------------------------------------------------------------

static func _rahmen(c: Color, breit: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.085, 0.1, 0.96)
	s.border_color = c
	s.set_border_width_all(breit)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(14)
	return s


static func _text(t: String, gross: int, c := PAPIER) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", gross)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _bauen() -> void:
	_wurzel = ColorRect.new()
	(_wurzel as ColorRect).color = Color(0.02, 0.03, 0.04, 0.9)
	_wurzel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_wurzel)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wurzel.add_child(mitte)
	var sp := VBoxContainer.new()
	sp.add_theme_constant_override("separation", 18)
	mitte.add_child(sp)
	sp.add_child(_text("Wer geht hinaus?", 30))
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 16)
	sp.add_child(reihe)
	for i in Figure.WAHLBAR.size():
		reihe.add_child(_karte(i, Figure.WAHLBAR[i]))
	_meldung = _text("", 16)
	sp.add_child(_meldung)


func _karte(i: int, id: String) -> Button:
	var bau := Figure.bau_von(id)
	var st: Dictionary = Figure.STECKBRIEF[id]
	var b := Button.new()
	b.custom_minimum_size = Vector2(372, 528)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("hover", _rahmen(TUERKIS, 2))
	b.add_theme_stylebox_override("pressed", _rahmen(ORANGE, 3))
	b.mouse_entered.connect(_waehle.bind(i))
	b.pressed.connect(_nehmen.bind(i))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 14
	v.offset_right = -14
	v.offset_top = 12
	v.offset_bottom = -12
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 6)
	b.add_child(v)
	var c := SubViewportContainer.new()
	c.stretch = true
	c.custom_minimum_size = Vector2(340, 215)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(c)
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_2X
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	c.add_child(sv)
	_buehnen.push_back(sv)
	v.add_child(_text(st.name, 24))
	v.add_child(_text("%s, %d kg" % [st.art, roundi(bau.kg)], 15, Color(0.65, 0.7, 0.74)))
	for q: Array in [["Tempo", bau.tempo / 1.3], ["Zugkraft", sqrt(bau.kraft * bau.kg / 60.0)], ["Halt an Wänden", st.halt], ["Passt durch Enges", st.eng]]:
		v.add_child(_balken(q[0], q[1]))
	var t := _text(st.text, 15, Color(0.82, 0.85, 0.87))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(340, 0)
	v.add_child(t)
	_karten.push_back(b)
	return b


static func _balken(t: String, wert: float) -> Control:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := _text(t, 14, Color(0.7, 0.74, 0.78))
	l.custom_minimum_size = Vector2(150, 0)
	h.add_child(l)
	var g := ColorRect.new()
	g.color = Color(1, 1, 1, 0.1)
	g.custom_minimum_size = Vector2(185, 8)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f := ColorRect.new()
	f.color = TUERKIS
	f.size = Vector2(185.0 * clampf(wert, 0.05, 1.0), 8)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(f)
	h.add_child(g)
	return h


## Eigene kleine Welt mit echter Figur: sie blinzelt, wippt mit den Ohren und paddelt.
func _figur_auf(sv: SubViewport, id: String) -> void:
	var q := Player.new()
	q.figur = id
	q.position = FERN
	sv.add_child(q)
	var v := PlayerView.new()
	v.p = q
	v.buehne = true
	sv.add_child(v)
	v.lamp.visible = false
	v.look_at_point = FERN + Vector3(-3.0, 0.7, -4.0)
	var g := q.bau.gross
	var c := Camera3D.new()
	c.fov = 34
	var m := FERN + Vector3(0, 0.02, q.bau.abstand * 0.45)
	sv.add_child(c)
	c.look_at_from_position(m + Vector3(-1.5, 0.5, -1.75) * (0.35 + 0.65 * g), m)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.1, 0.12, 0.14)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.68, 0.8)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	c.environment = e
	c.make_current()
	for l: Array in [[Vector3(-40, 150, 0), 1.1, Color(1, 0.94, 0.86)], [Vector3(-10, -30, 0), 0.7, Color(0.5, 0.75, 1)]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_energy = l[1]
		d.light_color = l[2]
		sv.add_child(d)

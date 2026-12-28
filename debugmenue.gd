extends CanvasLayer
## Debug-Menue auf F5: alle Orte und alle Schiffsplaene (auch Entwuerfe) als Bilderraster im Stil der Figurenauswahl (player/auswahl.gd).
## Karten Kante an Kante, nur Bild und Name. Die gewaehlte zeigt sich von innen. Pfeiltasten oder Maus, Eingabe springt,
## Tippen filtert, F5 oder Esc schliesst. Bilder macht tools/ortbilder.gd. Gebraucht wird nur haupt.wechseln(ziel) und haupt.ORTE.

const BILDER := "res://assets/orte/%s_%s.jpg"
const System := preload("res://orbit/system.gd")
const BREIT := 236.0          ## so breit ist eine Karte mindestens

var haupt: Node
var _offen := false
var _lief := true
var _alt := Input.MOUSE_MODE_CAPTURED
var _wurzel: Control
var _kopf: Label
var _rolle: ScrollContainer
var _raster: GridContainer
var _karten: Array[Button] = []
var _sicht: Array[int] = []   ## Karten, die der Filter uebrig laesst
var _i := -1                  ## gewaehlt, Nummer in _karten
var _filter := ""
var _lade := 0                ## so viele Karten haben schon ihr Bild


## Alle Orte und dahinter alle Plaene, auch fuer tools/ortbilder.gd
static func ziele(orte: Array) -> Array[String]:
	var out: Array[String] = []
	for o: String in orte:
		out.push_back(o)
	var d := DirAccess.open("res://data/schiffe")
	if d:
		var plaene: Array[String] = []
		for f: String in d.get_files():
			if not f.ends_with(".json") or f.ends_with("_dinge.json") or f.ends_with("_rohre.json"):
				continue
			var n := f.trim_suffix(".json")
			if n in out:
				continue
			if _plan(n).has("spanten"):
				plaene.push_back(n)
		plaene.sort()
		out.append_array(plaene)
	for f in DirAccess.get_files_at("res://world"): # von Grund auf neu gebaute Schiffe, siehe world/neubau.gd. Im Export heissen sie .gdc oder .gd.remap
		var n := f.get_slice(".", 0)
		if f.begins_with("neu_") and not n in out:
			out.push_back(n)
	for n: String in System.stuecke(): # Kaehne, Wracks, Stationen und Monde im Orbit
		out.push_back(n)
	return out


static func _plan(n: String) -> Dictionary:
	var f := "res://data/schiffe/%s.json" % n
	var q: Variant = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else null
	return q if q is Dictionary else {}


static func titel(n: String) -> String:
	if n == "wrack":
		return "Anselm Frey"
	if n == "orbit":
		return "Orbit"
	if n.begins_with("feld_"):
		return System.stuecke()[n][1]
	if n.begins_with("neu_"):
		return n.trim_prefix("neu_").capitalize() + " (neu)"
	var t := String(_plan(n).get("titel", ""))
	if n.ends_with("_jenseits"):
		return "%s, jenseits" % String(_plan(n.trim_suffix("_jenseits")).get("titel", n.trim_suffix("_jenseits").capitalize()))
	return t if t != "" else n.capitalize()


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _exit_tree() -> void:
	if _offen and _lief:
		get_tree().paused = false


func _oeffnen() -> void:
	if _wurzel == null:
		_bauen()
	_alt = Maus.modus
	Maus.modus = Input.MOUSE_MODE_VISIBLE
	_lief = not get_tree().paused
	get_tree().paused = true
	visible = true
	_offen = true
	_filter = ""
	_ordnen()


func _schliessen(zurueck := true) -> void:
	visible = false
	_offen = false
	if _lief:
		get_tree().paused = false
	if zurueck:
		Maus.modus = _alt


func _los(i: int) -> void:
	if i < 0 or i >= _karten.size():
		return
	_schliessen(false)
	haupt.call("wechseln", String(_karten[i].get_meta("ziel")))


func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed):
		return
	var k := (e as InputEventKey).keycode
	if k == KEY_F5 and not e.echo:
		if _offen:
			_schliessen()
		else:
			_oeffnen()
		get_viewport().set_input_as_handled()
	if not _offen:
		return
	match k:
		KEY_ESCAPE:
			if _filter != "":
				_filter = ""
				_ordnen()
			else:
				_schliessen()
		KEY_LEFT: _weiter(-1)
		KEY_RIGHT: _weiter(1)
		KEY_UP: _weiter(-_raster.columns)
		KEY_DOWN: _weiter(_raster.columns)
		KEY_ENTER, KEY_KP_ENTER:
			if not e.echo:
				_los(_i)
		KEY_BACKSPACE:
			_filter = _filter.left(-1)
			_ordnen()
		_:
			if (e as InputEventKey).unicode > 32:
				_filter += char((e as InputEventKey).unicode).to_lower()
				_ordnen()
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _weiter(um: int) -> void:
	if _sicht.is_empty():
		return
	var s := _sicht.find(_i)
	_waehle(_sicht[clampi(s + um, 0, _sicht.size() - 1)] if s >= 0 else _sicht[0])
	_rolle.ensure_control_visible(_karten[_i])


func _waehle(i: int) -> void:
	if _i >= 0 and _i < _karten.size():
		_zeigen(_karten[_i], false)
	_i = i
	if i >= 0:
		_zeigen(_karten[i], true)


## Die gewaehlte Karte: oranger Rahmen und der Blick von innen
func _zeigen(b: Button, an: bool) -> void:
	(b.get_node("rahmen") as Panel).add_theme_stylebox_override("panel", _rand(Auswahl.ORANGE if an else Auswahl.TUERKIS, 3) if an or b.has_meta("hier") else StyleBoxEmpty.new())
	b.modulate = Color.WHITE if an else Color(0.8, 0.82, 0.84)
	var innen := b.get_node("innen") as TextureRect
	if an and innen.texture == null:
		innen.texture = _holen(b.get_meta("ziel"), "i")
	innen.visible = an and innen.texture != null


static func _rand(c: Color, breit: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = c
	s.set_border_width_all(breit)
	return s


static func _holen(n: String, art: String) -> Texture2D:
	var f := BILDER % [n, art]
	return load(f) if ResourceLoader.exists(f) else null


func _ordnen() -> void:
	_sicht.clear()
	var hier := -1
	for i in _karten.size():
		var b := _karten[i]
		b.visible = _filter == "" or String(b.get_meta("suche")).contains(_filter)
		if b.visible:
			_sicht.push_back(i)
		if b.has_meta("hier"):
			hier = i
	_kopf.text = "Wohin?" if _filter == "" else "Wohin?  " + _filter
	_waehle(_sicht[0] if _sicht.size() and not _sicht.has(_i) and (_filter != "" or hier < 0) else (hier if _filter == "" else (_i if _sicht.size() else -1)))
	_breite()
	if _i >= 0:
		_rolle.ensure_control_visible.call_deferred(_karten[_i])


func _breite() -> void:
	var platz := _wurzel.size.x - 72.0
	_raster.columns = maxi(2, int(platz / BREIT))
	var b := floorf(platz / _raster.columns)
	for k in _karten:
		k.custom_minimum_size = Vector2(b, floorf(b * 9.0 / 16.0))


func _process(_dt: float) -> void: # ein paar Bilder je Bild, damit das Oeffnen nicht haengt
	if not _offen:
		return
	for k in 3:
		if _lade < _karten.size():
			(_karten[_lade].get_node("aussen") as TextureRect).texture = _holen(_karten[_lade].get_meta("ziel"), "a")
			_lade += 1


func _bauen() -> void:
	_wurzel = ColorRect.new()
	(_wurzel as ColorRect).color = Color(0.02, 0.03, 0.04, 0.94)
	_wurzel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_wurzel)
	_wurzel.resized.connect(_breite)
	_kopf = Auswahl._text("Wohin?", 30)
	_kopf.position = Vector2(30, 14)
	_wurzel.add_child(_kopf)
	_rolle = ScrollContainer.new()
	_rolle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rolle.offset_left = 30
	_rolle.offset_right = -30
	_rolle.offset_top = 66
	_rolle.offset_bottom = -24
	_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_wurzel.add_child(_rolle)
	_raster = GridContainer.new()
	_raster.add_theme_constant_override("h_separation", 0)
	_raster.add_theme_constant_override("v_separation", 0)
	_rolle.add_child(_raster)
	var alle := ziele(haupt.get("ORTE"))
	for i in alle.size():
		_raster.add_child(_karte(i, alle[i]))


func _karte(i: int, n: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	var grund := StyleBoxFlat.new()
	grund.bg_color = Color(0.07, 0.085, 0.1)
	for z in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(z, grund)
	b.set_meta("ziel", n)
	b.set_meta("suche", (n + " " + titel(n)).to_lower().replace(" ", ""))
	if n == String(haupt.get("ort")):
		b.set_meta("hier", true)
	b.mouse_entered.connect(_waehle.bind(i))
	b.pressed.connect(_los.bind(i))
	for q in ["aussen", "innen"]:
		var t := TextureRect.new()
		t.name = q
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
	var streif := ColorRect.new()
	streif.color = Color(0.02, 0.03, 0.04, 0.72)
	streif.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	streif.offset_top = -28
	streif.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(streif)
	var l := Auswahl._text(titel(n), 16)
	l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_left = 10
	l.offset_top = -27
	l.offset_right = -6
	l.clip_text = true
	b.add_child(l)
	var r := Panel.new()
	r.name = "rahmen"
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(r)
	_karten.push_back(b)
	_zeigen(b, false)
	return b

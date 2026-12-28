extends CanvasLayer
## Debug-Menue auf F5: alle Orte und alle Schiffsplaene (auch Entwuerfe) zum direkten Anspringen. Esc oder F5 schliesst.
## Pfeil hoch/runter, Eingabe springt, oben ein Suchfeld. Haengt an main.gd (haupt), gebraucht wird nur haupt.wechseln(ziel).

var haupt: Node
var _liste: ItemList
var _suche: LineEdit
var _namen: Array[String] = []
var _alt := Input.MOUSE_MODE_CAPTURED
var _offen := false
var _lief := true


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(520, 560)
	panel.position = Vector2(60, 60)
	add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var t := Label.new()
	t.text = "Debug: Ort wählen (F5 schließt)"
	box.add_child(t)
	_suche = LineEdit.new()
	_suche.placeholder_text = "Suchen ..."
	_suche.text_changed.connect(func(_s: String) -> void: _fuellen())
	_suche.text_submitted.connect(func(_s: String) -> void: _springen())
	box.add_child(_suche)
	_liste = ItemList.new()
	_liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_liste.custom_minimum_size = Vector2(500, 480)
	_liste.item_activated.connect(_los)
	box.add_child(_liste)


func _alle() -> Array[String]:
	var out: Array[String] = []
	var orte: Array = haupt.get("ORTE") if haupt and haupt.get("ORTE") != null else []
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
			var q: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/" + f))
			if q is Dictionary and (q as Dictionary).has("spanten"):
				plaene.push_back(n)
		plaene.sort()
		out.append_array(plaene)
	return out


func _fuellen() -> void:
	_liste.clear()
	var q := _suche.text.strip_edges().to_lower()
	var aktuell := String(haupt.get("ort")) if haupt else ""
	var orte: Array = haupt.get("ORTE") if haupt else []
	var plan_beginnt := false
	for n: String in _namen:
		if q != "" and not n.to_lower().contains(q):
			continue
		if not orte.has(n) and not plan_beginnt:
			plan_beginnt = true
			_liste.add_item("--- Pläne und Entwürfe ---", null, false)
			_liste.set_item_selectable(_liste.item_count - 1, false)
		var i := _liste.add_item(n + ("   (hier)" if n == aktuell else ""))
		_liste.set_item_metadata(i, n)
		if n == aktuell:
			_liste.select(i)


## Eingabe: das Markierte, sonst der erste Treffer der Suche
func _springen() -> void:
	if _liste.get_selected_items().size():
		_los(_liste.get_selected_items()[0])
		return
	for i in _liste.item_count:
		if _liste.is_item_selectable(i):
			_los(i)
			return


func _los(i: int) -> void:
	if i < 0 or i >= _liste.item_count:
		return
	var n: Variant = _liste.get_item_metadata(i)
	if n == null:
		return
	_schliessen(false)
	haupt.call("wechseln", String(n))


func _oeffnen() -> void:
	_namen = _alle()
	_suche.text = ""
	_fuellen()
	_alt = Maus.modus
	Maus.modus = Input.MOUSE_MODE_VISIBLE
	_lief = not get_tree().paused
	get_tree().paused = true # sonst laeuft der Marder beim Tippen los
	visible = true
	_offen = true
	_suche.grab_focus()


func _schliessen(zurueck := true) -> void:
	visible = false
	_offen = false
	if _lief:
		get_tree().paused = false
	if zurueck:
		Maus.modus = _alt


func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var k := (e as InputEventKey).keycode
	if k == KEY_F5:
		if _offen:
			_schliessen()
		else:
			_oeffnen()
		get_viewport().set_input_as_handled()
	elif _offen:
		if k == KEY_ESCAPE:
			_schliessen()
		elif k == KEY_DOWN or k == KEY_UP:
			var s := _liste.get_selected_items()
			var i := (s[0] if s.size() > 0 else -1) + (1 if k == KEY_DOWN else -1)
			while i >= 0 and i < _liste.item_count and not _liste.is_item_selectable(i):
				i += 1 if k == KEY_DOWN else -1
			if i >= 0 and i < _liste.item_count:
				_liste.select(i)
				_liste.ensure_current_is_visible()
		else:
			return # Buchstaben und Eingabe gehoeren dem Suchfeld
		get_viewport().set_input_as_handled()

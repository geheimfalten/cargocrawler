extends Control
## Startbild der Webversion (project.godot: run/main_scene.web): laedt die Modelle und beginnt dann auf der Anselm Frey.
## Solange kann man die Figur waehlen. Die Modelle liegen in welt1.pck und welt2.pck, gebaut von tools/web_bauen.sh.

const PAKETE := ["welt1.pck", "welt2.pck"]
const ZIEL := "res://orbit/orbit.tscn"

## Der Browser laedt selbst und legt die Datei in Godots Dateisystem: um ein Vielfaches schneller als HTTPRequest
const HOLEN := """
window.ccStand = 0;
(async function () {
	try {
		const a = await fetch('%s');
		if (!a.ok) throw new Error(a.status);
		const ganz = +a.headers.get('Content-Length') || 50e6, r = a.body.getReader();
		const teile = [];
		let n = 0;
		for (;;) {
			const q = await r.read();
			if (q.done) break;
			teile.push(q.value);
			n += q.value.length;
			window.ccStand = Math.min(0.99, n / ganz);
		}
		const alles = new Uint8Array(n);
		n = 0;
		for (const t of teile) { alles.set(t, n); n += t.length; }
		engine.copyToFS('%s', alles.buffer);
		window.ccStand = 2;
	} catch (e) { console.error(e); window.ccStand = -1; }
})();
"""

var _spalte: VBoxContainer
var _text: Label
var _balken: ProgressBar
var _noch: Button
var _karten := {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var h := ColorRect.new()
	h.color = Color("0a1216")
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(h)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mitte)
	_spalte = VBoxContainer.new()
	_spalte.add_theme_constant_override("separation", 14)
	mitte.add_child(_spalte)
	_zeile("Cargocrawler", 54, Color.WHITE)
	_zeile("Wrack der Anselm Frey", 24, Color("8fa6ad"))
	_zeile("Wer geht hinaus?", 22, Color.WHITE)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 16)
	_spalte.add_child(reihe)
	for id: String in Figure.WAHLBAR:
		reihe.add_child(_karte(id))
	_text = _zeile("", 18, Color("ffb26b"))
	_balken = ProgressBar.new()
	_balken.custom_minimum_size = Vector2(620, 24)
	_spalte.add_child(_balken)
	_noch = Button.new()
	_noch.text = "Noch einmal laden"
	_noch.custom_minimum_size = Vector2(320, 64)
	_noch.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_noch.visible = false
	_noch.pressed.connect(_laden)
	_spalte.add_child(_noch)
	_waehlen(Figure.wahl())
	_laden()


func _zeile(t: String, gr: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", gr)
	l.add_theme_color_override("font_color", c)
	_spalte.add_child(l)
	return l


func _karte(id: String) -> Button:
	var st: Dictionary = Figure.STECKBRIEF[id]
	var b := Button.new()
	b.custom_minimum_size = Vector2(340, 218)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(_waehlen.bind(id))
	var l := Label.new()
	l.text = "%s\n%s" % [st.name, st.text]
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_left = 16
	l.offset_right = -16
	l.offset_top = 12
	l.offset_bottom = -12
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 17)
	b.add_child(l)
	_karten[id] = b
	return b


func _waehlen(id: String) -> void:
	Figure.nimm(id)
	for k: String in _karten:
		for s: String in ["normal", "hover", "pressed"]:
			(_karten[k] as Button).add_theme_stylebox_override(s, Auswahl._rahmen(Auswahl.ORANGE if k == id else Color(0.3, 0.34, 0.38), 3 if k == id else 1))


func _laden() -> void:
	_noch.visible = false
	_balken.visible = true
	for i in PAKETE.size() if OS.has_feature("web") else 0:
		var ort := "/tmp/" + String(PAKETE[i])
		_text.text = "Lädt Modelle, Teil %d von %d" % [i + 1, PAKETE.size()]
		_balken.value = 0.0
		JavaScriptBridge.eval(HOLEN % [PAKETE[i], ort], true)
		var stand := 0.0
		while stand >= 0.0 and stand < 2.0: # 0 bis 1: Anteil, 2: fertig, -1: Fehler
			await get_tree().process_frame
			stand = float(JavaScriptBridge.eval("window.ccStand", true))
			_balken.value = clampf(stand, 0.0, 1.0) * 100.0
		if stand < 0.0 or not ProjectSettings.load_resource_pack(ort):
			_text.text = "Laden fehlgeschlagen. Prüf die Verbindung."
			_balken.visible = false
			_noch.visible = true
			return
	_balken.value = 100.0
	_text.text = "Baut das Wrack auf. Das Bild steht dabei still, das kann ein bis zwei Minuten dauern."
	for k in 6: # der Text soll noch zu sehen sein
		await get_tree().process_frame
	get_tree().change_scene_to_file(ZIEL)

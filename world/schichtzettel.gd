class_name Schichtzettel
extends CanvasLayer
## Aufgabenzettel fuer einen Ort: zeigt oben rechts den naechsten Schritt, zaehlt mit und zahlt am Ende einmal eine Praemie.
## Die Reihenfolge ist nur ein Vorschlag, jeder Schritt zaehlt, sobald er erfuellt ist. Was geschafft ist, bleibt es.
##   var z := Schichtzettel.neu(level, "abbau", "Schicht auf der Abbaustation", 120)
##   z.schritt("Bohrlafette einschalten", func() -> bool: return ..., func() -> String: return "12 von 60 kg")
##   z.schritt("...", func() -> bool: ..., Callable(), 150)      Praemie schon nach diesem Schritt
## Abgeschlossene Zettel stehen in Ausruestung.hat ("et_NAME") und reisen im Spielstand mit.

class Schritt:
	var text := ""
	var fertig: Callable
	var stand: Callable              ## Zwischenstand als Text, darf fehlen
	var lohn := 0
	var da := false
	var wie: Callable                ## nach dem Abhaken: Text, wie es geloest wurde, darf fehlen

var level: Level
var id := ""
var titel := ""
var lohn := 0
var schritte: Array[Schritt] = []
var sekunden := 0.0
var _tick := 0
var _text: RichTextLabel
var _bewegt := false


static func neu(l: Level, id_: String, titel_: String, lohn_: int) -> Schichtzettel:
	var z := Schichtzettel.new()
	z.level = l
	z.id = id_
	z.titel = titel_
	z.lohn = lohn_
	l.add_child(z)
	return z


static func erledigt(id_: String) -> bool:
	return Ausruestung.hat.has("et_" + id_)


func schritt(text: String, fertig: Callable, stand := Callable(), lohn_ := 0, wie := Callable()) -> void:
	var s := Schritt.new()
	s.text = text
	s.fertig = fertig
	s.stand = stand
	s.lohn = lohn_
	s.wie = wie
	schritte.push_back(s)


func _ready() -> void:
	layer = 2
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.scroll_active = false
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_text.offset_left = -372
	_text.offset_right = -20
	_text.offset_top = 150 # darueber steht die Liste der Schiffsteile
	_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_text.add_theme_constant_override("outline_size", 5)
	_text.add_theme_font_size_override("normal_font_size", 15)
	_text.add_theme_font_size_override("bold_font_size", 15)
	add_child(_text)


func _physics_process(dt: float) -> void:
	var pl := level.player
	if pl == null:
		return
	_bewegt = _bewegt or pl.move != Vector3.ZERO or pl.held != null
	if _bewegt:
		sekunden += dt
	var hud: Variant = level.get_parent().get("hud") if level.get_parent() else null
	visible = not hud is Hud or (hud as Hud).visible # am Zielgeraet der Railgun stoert er
	_tick += 1
	if _tick % 15 != 0:
		return
	var neu_ := false
	for s in schritte:
		if not s.da and s.fertig.is_valid() and s.fertig.call():
			s.da = true
			neu_ = true
			var t := "Geschafft: " + s.text
			if s.wie.is_valid():
				t += " (%s)" % s.wie.call()
			if s.lohn > 0 and _einmal("%s_%d" % [id, schritte.find(s)], s.lohn):
				t += ", +%d Cr" % s.lohn
			_sagen(t)
	if schritte.all(func(s: Schritt) -> bool: return s.da):
		var kam := _einmal(id, lohn)
		_sagen("%s geschafft in %s%s" % [titel, uhr(), ", +%d Cr" % lohn if kam and lohn > 0 else ""], 9.0)
		set_physics_process(false)
		create_tween().tween_callback(queue_free).set_delay(9.0)
	_malen(neu_)


func uhr() -> String:
	return "%d:%02d" % [int(sekunden) / 60, int(sekunden) % 60]


func _einmal(name_: String, cr: int) -> bool:
	if Ausruestung.hat.has("et_" + name_):
		return false
	Ausruestung.hat["et_" + name_] = true
	var hud: Variant = level.get_parent().get("hud") if level.get_parent() else null
	if hud is Hud:
		(hud as Hud).credits += cr
	return true


func _sagen(t: String, sek := 6.0) -> void:
	var hud: Variant = level.get_parent().get("hud") if level.get_parent() else null
	if hud is Hud:
		(hud as Hud).say(t, sek)


func _malen(_neu: bool) -> void:
	var da := schritte.filter(func(s: Schritt) -> bool: return s.da).size()
	var t := "[right][b]%s[/b]  %d von %d   %s\n" % [titel, da, schritte.size(), uhr()]
	var offen := 0
	for s in schritte:
		if s.da:
			continue
		offen += 1
		if offen > 2: # der naechste Schritt gross, der uebernaechste blass
			break
		var zusatz: String = (" (%s)" % s.stand.call()) if s.stand.is_valid() else ""
		t += ("[color=#8ff2e0]%s%s[/color]\n" if offen == 1 else "[color=#9aa4a8]%s%s[/color]\n") % [s.text, zusatz]
	_text.text = t + "[/right]"

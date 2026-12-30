extends CanvasLayer
## Steuerung mit den Fingern, als Autoload in jeder Szene. Erscheint beim ersten Tippen, verschwindet, sobald jemand klickt.
## Links: Daumenstick, er entsteht dort, wo man aufsetzt. Ueber den Rand hinaus gezogen: Sprint. Rechts: wischen dreht den Blick,
## zwei Finger verdreht rollen. Der Schneidknopf dreht beim Halten den Blick mit, so zieht ein Daumen den Schnitt.
## Wer den Stick loslaesst, bremst und haelt sich von selbst fest: Ohne Schwere triebe er sonst endlos weiter. Aus dem Sprint
## heraus losgelassen (oder nach Hoch und Runter) springt er ab und fliegt, bis wieder etwas unter den Pfoten ist.
## Knoepfe schicken dieselben Tasten wie eine Tastatur, das Spiel merkt keinen Unterschied. Menues bedient man durch Antippen.

const STICK := 82.0              ## Radius in Bildeinheiten
const SPRINT := 1.3              ## so weit ueber den Rand
const TOT := 0.12
const EIGEN := 7                 ## Geraetenummer der selbst erzeugten Mausklicks
const HELL := Color(0.5, 0.95, 0.88)
const ORANGE := Color(1.0, 0.62, 0.3)

class Knopf:
	var id := ""
	var text := ""
	var at := Vector2.ZERO
	var r := 44.0
	var taste := KEY_NONE        ## wird gedrueckt und losgelassen
	var tun := Callable()        ## oder: beim Antippen
	var dreht := false           ## Ziehen dreht den Blick mit
	var wichtig := false         ## gerade besonders nuetzlich

var _flaeche: Control
var _finger := {}                ## Nummer -> {rolle, von, at, knopf, zeit}
var _knoepfe: Array[Knopf] = []
var _stick := Vector2.ZERO
var _flug := false               ## abgesprungen: nicht bremsen, bis wieder etwas unter den Pfoten ist
var _seit := 0.0
var _haelt := false
var _halt_an := true             ## selbsttaetig festhalten
var _tafel := ""                 ## "", "mehr" oder "werkzeug"
var _dreh0 := 0.0
var _roll := 0.0
var _aktiv := {}                 ## Aktion -> Staerke, was gerade gedrueckt ist
var _hinweis := 0.0


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_flaeche = Control.new()
	_flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flaeche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flaeche.draw.connect(_malen)
	add_child(_flaeche)
	visible = false
	if "touch" in OS.get_cmdline_user_args():
		an()


func an() -> void:
	if Maus.touch:
		return
	Maus._soll = Maus.modus
	if _spielszene() and not get_tree().paused:
		Maus._soll = Input.MOUSE_MODE_CAPTURED
	Maus.touch = true
	visible = true
	_hinweis = 9.0
	if OS.has_feature("web"): # quer und im Vollbild, wo der Browser es erlaubt
		JavaScriptBridge.eval("try{var c=document.documentElement;(c.requestFullscreen?c.requestFullscreen({navigationUI:'hide'}):Promise.reject()).then(function(){screen.orientation.lock('landscape').catch(function(){})}).catch(function(){})}catch(e){}", true)


func aus() -> void:
	if not Maus.touch:
		return
	_alles_los()
	Maus.touch = false
	visible = false
	get_window().content_scale_factor = 1.0
	Input.mouse_mode = Maus._soll


func _szene() -> Node:
	return get_tree().current_scene


func _spielszene() -> bool:
	return _szene() != null and _szene().get("cam") is CameraRig and _szene().get("p") is Player


func _spielt() -> bool:
	return Maus.touch and _spielszene() and Maus.modus == Input.MOUSE_MODE_CAPTURED and not get_tree().paused and not _pult()


## Das Einstellpult laesst die Maus gefangen, will aber Pfeile statt Laufen.
func _pult() -> bool:
	var l: Variant = _teil("level")
	if l == null or not l.get("netz") is Stellwerk:
		return false
	return (l.netz as Stellwerk).offen


func _teil(name_: String) -> Variant:
	var s := _szene()
	return s.get(name_) if s else null


# --- Knoepfe -------------------------------------------------------------------------------------------------

func _knopf(id: String, text: String, at: Vector2, r: float, taste := KEY_NONE, tun := Callable()) -> Knopf:
	var k := Knopf.new()
	k.id = id
	k.text = text
	k.r = r
	k.taste = taste
	k.tun = tun
	var s := _flaeche.size
	k.at = Vector2(at.x if at.x >= 0.0 else s.x + at.x, at.y if at.y >= 0.0 else s.y + at.y)
	_knoepfe.push_back(k)
	return k


## Was gerade zu sehen ist, haengt davon ab, was man tut.
func _anordnen() -> void:
	_knoepfe.clear()
	var s := _flaeche.size
	if not _spielszene():
		return
	if not _spielt():
		_menue_knoepfe()
		return
	if _tafel != "":
		_tafel_knoepfe()
		return
	var p: Player = _teil("p")
	var tool: Variant = _teil("tool")
	var rig: Variant = _teil("rig")
	_knopf("mehr", "Mehr", Vector2(48, 46), 34, KEY_NONE, func() -> void: _tafel = "mehr")
	_knopf("figur", "Figur", Vector2(128, 46), 34, KEY_P)
	_knopf("hoch", "Hoch", Vector2(306, -196), 42).taste = KEY_SPACE
	_knopf("runter", "Runter", Vector2(306, -96), 42).taste = KEY_CTRL
	_knopf("roll_l", "↺", Vector2(52, -272), 32).taste = KEY_Q
	_knopf("roll_r", "↻", Vector2(134, -296), 32).taste = KEY_E
	var halt := _knopf("halt", "Halt" if _halt_an else "Halt aus", Vector2(-66, -290), 36, KEY_NONE, func() -> void: _halt_an = not _halt_an)
	halt.wichtig = _halt_an
	if tool == null:
		return
	var greift: bool = p.held != null or p.grip != null
	var g := _knopf("greifen", "Klaue" if rig else ("Los- lassen" if greift else "Greifen"), Vector2(-236, -88), 52, KEY_NONE, _klick)
	var hud: Variant = _teil("hud")
	g.wichtig = greift or hud != null and (hud.target != null or hud.fix != "")
	g.dreht = true
	var b := _knopf("benutzen", "Zurück" if rig else "Benutzen", Vector2(-212, -206), 46, KEY_B)
	b.wichtig = rig != null or hud != null and not (hud.desk as Dictionary).is_empty()
	if rig:
		return
	var mode: int = tool.mode
	var c := _knopf("schneiden", "Schneiden" if mode < CutTool.LADUNG else (("Zuziehen" if tool.fang and tool.fang.draussen else "Werfen") if mode == CutTool.NETZ else "Schießen" if mode >= CutTool.BLASTER else "Setzen"), Vector2(-96, -152), 62)
	c.dreht = true
	_knopf("werkzeug", CutTool.NAMES[mode], Vector2(-336, -158), 38, KEY_NONE, func() -> void: _tafel = "werkzeug")
	if p.held:
		_knopf("werfen", "Werfen", Vector2(-338, -62), 38, KEY_F)
	elif mode in [CutTool.LADUNG, CutTool.MINE]:
		_knopf("zuenden", "Zünden", Vector2(-338, -62), 38, KEY_J).wichtig = true
	elif mode == CutTool.NETZ and tool.fang and tool.fang.draussen:
		_knopf("loesen", "Öffnen" if tool.fang.zug > 0.15 else "Ein- packen", Vector2(-338, -62), 38, KEY_H)
	elif mode == CutTool.KABEL:
		_knopf("schritt", "Schritt zurück", Vector2(-338, -62), 38, KEY_H)
	if mode < CutTool.MINE:
		_knopf("tiefer", "Tiefer", Vector2(-160, -268), 30, KEY_NONE, _rad.bind(MOUSE_BUTTON_WHEEL_UP))
		_knopf("flacher", "Flacher", Vector2(-160 - 76, -292), 30, KEY_NONE, _rad.bind(MOUSE_BUTTON_WHEEL_DOWN))
	var r: Variant = _teil("rucksack")
	if r != null and r.get("offen"):
		_knopf("weiter", "Nächstes", Vector2(s.x * 0.5 + 70, -60), 36, KEY_NONE, _rad.bind(MOUSE_BUTTON_WHEEL_DOWN))
		_knopf("davor", "Voriges", Vector2(s.x * 0.5 - 70, -60), 36, KEY_NONE, _rad.bind(MOUSE_BUTTON_WHEEL_UP))


const MEHR := [["Katalog", KEY_TAB], ["Karte", KEY_M], ["Beutel", KEY_C], ["Ein- stecken", KEY_T], ["Lampe", KEY_L], ["Fackel", KEY_G], ["Scanner", KEY_V], ["Schlaff", KEY_R], ["Nächster Ort", KEY_F2], ["Neustart", KEY_BACKSPACE]]


func _tafel_knoepfe() -> void:
	var s := _flaeche.size
	var liste := []
	if _tafel == "mehr":
		for q: Array in MEHR:
			if q[1] in [KEY_L, KEY_R] or q[1] == KEY_BACKSPACE and _teil("tool") == null or q[1] != KEY_BACKSPACE and _teil("tool") != null and (q[1] != KEY_M or _teil("karte") != null):
				liste.push_back([q[0], q[1], Callable()])
	else:
		for m in CutTool.NAMES.size():
			liste.push_back([CutTool.NAMES[m], KEY_0 + (m + 1) % 10, Callable()])
	var spalten := 5 if liste.size() > 8 else 4
	for i in liste.size():
		var zeile := i / spalten
		var in_zeile := mini(spalten, liste.size() - zeile * spalten)
		var k := _knopf("t%d" % i, liste[i][0], Vector2(s.x * 0.5 + ((i % spalten) - (in_zeile - 1) * 0.5) * 124.0, s.y * 0.5 - 60 + zeile * 124.0), 52, liste[i][1])
		k.wichtig = _tafel == "werkzeug" and i == int((_teil("tool") as CutTool).mode)
	_knopf("zu", "Zurück", Vector2(48, 46), 34, KEY_NONE, func() -> void: _tafel = "")


## In Menues: schliessen, blaettern, waehlen. Alles andere tippt man direkt an.
func _menue_knoepfe() -> void:
	_knopf("zu", "Zu", Vector2(-54, 50), 40, KEY_ESCAPE)
	if not _pult() and _teil("katalog") == null and not get_tree().paused:
		return
	_knopf("auf", "▲", Vector2(116, -170), 36, KEY_UP)
	_knopf("ab", "▼", Vector2(116, -44), 36, KEY_DOWN)
	_knopf("li", "◀", Vector2(48, -107), 36, KEY_LEFT)
	_knopf("re", "▶", Vector2(184, -107), 36, KEY_RIGHT)
	if not _pult():
		_knopf("ok", "OK", Vector2(-60, -60), 42, KEY_ENTER).wichtig = true


func _treffer(at: Vector2) -> Knopf:
	var best: Knopf = null
	var bd := 1.22
	for k in _knoepfe:
		var d := at.distance_to(k.at) / k.r
		if d < bd:
			bd = d
			best = k
	return best


func _taste(t: Key, runter: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = t
	e.physical_keycode = t
	e.pressed = runter
	Input.parse_input_event(e)


func _maustaste(b: MouseButton, runter: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = runter
	e.device = EIGEN
	e.position = get_window().size * 0.5
	Input.parse_input_event(e)


func _klick() -> void:
	_maustaste(MOUSE_BUTTON_LEFT, true)
	_maustaste(MOUSE_BUTTON_LEFT, false)


func _rad(b: MouseButton) -> void:
	_maustaste(b, true)
	_maustaste(b, false)


# --- Finger ----------------------------------------------------------------------------------------------------

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and not Maus.touch:
		an()
		_anordnen()
	if not Maus.touch:
		return
	if e is InputEventMouse and e.device != EIGEN:
		if e.device == InputEvent.DEVICE_ID_EMULATION: # aus dem Finger gemacht: im Spiel nutzlos, in Menues der Klick
			if _spielt() or _treffer((e as InputEventMouse).position) != null:
				get_viewport().set_input_as_handled()
		elif e is InputEventMouseButton:
			aus()
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_auf(e.index, e.position)
		else:
			_ab(e.index)
		if _spielt():
			get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag and _finger.has(e.index):
		_ziehen(e.index, e.position, e.relative)
		if _spielt():
			get_viewport().set_input_as_handled()


func _auf(i: int, at: Vector2) -> void:
	_hinweis = minf(_hinweis, 6.0)
	var f := {"rolle": "", "von": at, "at": at, "knopf": null, "zeit": 0.0}
	var k := _treffer(at)
	if k:
		f.rolle = "knopf"
		f.knopf = k
		if k.id == "schneiden":
			Maus.schnitt = true
		elif k.taste != KEY_NONE:
			_taste(k.taste, true)
		elif k.tun.is_valid():
			k.tun.call()
		if _tafel != "" and k.id.begins_with("t"):
			_tafel = ""
	elif _tafel != "":
		_tafel = ""
	elif _spielt():
		var stick_da := _finger.values().any(func(q: Dictionary) -> bool: return q.rolle == "stick")
		f.rolle = "stick" if at.x < _flaeche.size.x * 0.42 and not stick_da else "blick"
	_finger[i] = f
	_dreh0 = INF


func _ab(i: int) -> void:
	if not _finger.has(i):
		return
	var f: Dictionary = _finger[i]
	_finger.erase(i)
	match f.rolle:
		"stick":
			_flug = _stick.length() > SPRINT
			_seit = 0.0
			_stick = Vector2.ZERO
		"knopf":
			var k: Knopf = f.knopf
			if k.id == "schneiden":
				Maus.schnitt = false
			elif k.taste != KEY_NONE:
				_taste(k.taste, false)
				if k.id in ["hoch", "runter"] and _spielt():
					_flug = true
					_seit = 0.0
		"blick":
			_roll = 0.0
	_dreh0 = INF


func _ziehen(i: int, at: Vector2, rel: Vector2) -> void:
	var f: Dictionary = _finger[i]
	f.at = at
	if f.rolle == "stick":
		var v: Vector2 = (at - f.von) / STICK
		if v.length() > SPRINT * 1.15: # der Stick laeuft dem Daumen nach
			f.von = at - v.normalized() * STICK * SPRINT * 1.15
		_stick = v
	elif f.rolle == "blick" or f.rolle == "knopf" and (f.knopf as Knopf).dreht and _spielt():
		var blicke := _finger.values().filter(func(q: Dictionary) -> bool: return q.rolle == "blick")
		if blicke.size() == 2:
			var w: float = (blicke[1].at - blicke[0].at).angle()
			if _dreh0 != INF:
				_roll = clampf(_roll + angle_difference(_dreh0, w) * 14.0, -1.0, 1.0)
			_dreh0 = w
			rel *= 0.5
		var cam: Variant = _teil("cam")
		if cam is CameraRig: # langsam gezogen zielt genau, schnell gewischt dreht weit
			var schnell := clampf(rel.length() / 26.0, 0.0, 1.0)
			(cam as CameraRig).turn(rel * (lerpf(1.1, 2.6, schnell) if not Maus.schnitt else lerpf(0.8, 1.5, schnell)))


# --- Ablauf ----------------------------------------------------------------------------------------------------

func _setzen(aktion: String, k: float) -> void:
	if not InputMap.has_action(aktion):
		return
	if k > 0.0:
		Input.action_press(aktion, k)
		_aktiv[aktion] = k
	elif _aktiv.has(aktion):
		Input.action_release(aktion)
		_aktiv.erase(aktion)


func _alles_los() -> void:
	for i: int in _finger.keys():
		_ab(i)
	for a: String in _aktiv.keys():
		_setzen(a, 0.0)
	Maus.schnitt = false
	_stick = Vector2.ZERO
	_roll = 0.0


func _process(dt: float) -> void:
	if get_index() != get_parent().get_child_count() - 1: # Eingaben zuerst sehen, auch nach einem Szenenwechsel
		get_parent().move_child.call_deferred(self, -1)
	if not Maus.touch:
		return
	var spielt := _spielt()
	# Auf kleinen Schirmen ist die Anzeige sonst nicht zu lesen. Menues sind fuer die volle Flaeche gemacht
	var klein := DisplayServer.screen_get_size().y / maxf(DisplayServer.screen_get_scale(), 1.0) < 600.0
	var soll := 1.3 if klein and spielt else 1.0
	if not is_equal_approx(get_window().content_scale_factor, soll):
		get_window().content_scale_factor = soll
	_hinweis = maxf(0.0, _hinweis - dt)
	if not spielt and (_stick != Vector2.ZERO or Maus.schnitt or _aktiv.size()):
		_alles_los()
	_anordnen()
	if spielt:
		var v := _stick.limit_length(1.0)
		var l := v.length()
		v = v.normalized() * clampf((l - TOT) / (1.0 - TOT), 0.0, 1.0) if l > TOT else Vector2.ZERO
		_setzen("links", maxf(0.0, -v.x))
		_setzen("rechts", maxf(0.0, v.x))
		_setzen("vor", maxf(0.0, -v.y))
		_setzen("zurueck", maxf(0.0, v.y))
		_setzen("sprint", 1.0 if _stick.length() > SPRINT else 0.0)
		_roll = move_toward(_roll, 0.0, dt * 3.0)
		_setzen("roll_l", maxf(0.0, -_roll) if absf(_roll) > 0.08 else 0.0)
		_setzen("roll_r", maxf(0.0, _roll) if absf(_roll) > 0.08 else 0.0)
		var steuert := v != Vector2.ZERO or _finger.values().any(func(q: Dictionary) -> bool: return q.rolle == "knopf" and (q.knopf as Knopf).id in ["hoch", "runter"])
		_seit += dt
		var p: Player = _teil("p")
		if steuert or _seit > 0.4 and p.planted() > 0:
			_flug = false
		_haelt = _halt_an and not steuert and not _flug and _teil("rig") == null
		_setzen("bremse", 1.0 if _haelt else 0.0)
	_flaeche.queue_redraw()


# --- Zeichnen --------------------------------------------------------------------------------------------------

func _malen() -> void:
	var s := _flaeche.size
	if s.y > s.x * 1.05:
		_flaeche.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.04, 0.05, 0.86))
		_schrift(s * 0.5, "Dreh das Gerät quer", 40, Color.WHITE)
		return
	if _tafel != "" and _spielt():
		_flaeche.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.04, 0.05, 0.6))
	if _spielt() and _tafel == "":
		var von := Vector2(142, s.y - 142)
		var dabei := false
		for f: Dictionary in _finger.values():
			if f.rolle == "stick":
				von = f.von
				dabei = true
		_flaeche.draw_circle(von, STICK, Color(0.03, 0.06, 0.07, 0.34 if dabei else 0.22))
		_flaeche.draw_arc(von, STICK, 0, TAU, 48, Color(HELL, 0.7 if dabei else 0.3), 2.5, true)
		if _stick.length() > SPRINT:
			_flaeche.draw_arc(von, STICK * SPRINT, 0, TAU, 48, Color(ORANGE, 0.8), 3.0, true)
		_flaeche.draw_circle(von + _stick.limit_length(1.15) * STICK, 34, Color(HELL, 0.55 if dabei else 0.22))
	var unten := _finger.values().filter(func(q: Dictionary) -> bool: return q.rolle == "knopf").map(func(q: Dictionary) -> String: return (q.knopf as Knopf).id)
	for k in _knoepfe:
		var an_: bool = unten.has(k.id) or k.id == "halt" and _haelt
		var c := ORANGE if k.id == "schneiden" else HELL
		_flaeche.draw_circle(k.at, k.r, Color(c, 0.5) if an_ else Color(0.03, 0.06, 0.07, 0.5))
		_flaeche.draw_arc(k.at, k.r, 0, TAU, 40, Color(c, 0.95 if k.wichtig or an_ or k.id == "schneiden" else 0.4), 3.0 if k.wichtig else 2.0, true)
		if PFEIL.has(k.text):
			_pfeil(k)
			continue
		var zeilen := k.text.replace("- ", "-\n").split("\n") if k.text.contains("- ") else k.text.split(" ")
		var gr := 30 if k.text.length() <= 2 else clampi(int(k.r * 3.1 / maxf(4.0, _laengste(zeilen))), 11, 19)
		for i in zeilen.size():
			_schrift(k.at + Vector2(0, (i - (zeilen.size() - 1) * 0.5) * gr * 1.05), zeilen[i], gr, Color(1, 1, 1, 0.95))
	if _hinweis > 0.0 and _spielt() and _tafel == "":
		var a := minf(1.0, _hinweis)
		_schrift(Vector2(s.x * 0.21, s.y - 262), "Laufen, weit ziehen: Sprint", 15, Color(1, 1, 1, a))
		_schrift(Vector2(s.x * 0.66, s.y * 0.36), "Wischen: umsehen. Zwei Finger drehen: rollen", 16, Color(1, 1, 1, a))


## Die Schrift im Browser kennt keine Pfeile, deshalb gezeichnet: Winkel, bei den Rollknoepfen ein Bogen dazu
const PFEIL := {"▲": 0.0, "▶": PI * 0.5, "▼": PI, "◀": -PI * 0.5, "↺": -1.0, "↻": 1.0}


func _pfeil(k: Knopf) -> void:
	var w := Color(1, 1, 1, 0.95)
	if k.text in ["↺", "↻"]:
		var z: float = PFEIL[k.text]
		var r := k.r * 0.45
		_flaeche.draw_arc(k.at, r, -PI * 0.5 - z * PI * 0.75, -PI * 0.5 + z * PI * 0.6, 28, w, 3.5, true)
		var ende := -PI * 0.5 + z * PI * 0.6
		var spitze := k.at + Vector2.from_angle(ende) * r
		var hin := Vector2.from_angle(ende + z * PI * 0.5)
		_flaeche.draw_colored_polygon(PackedVector2Array([spitze + hin * 11.0, spitze + hin.orthogonal() * 7.0, spitze - hin.orthogonal() * 7.0]), w)
		return
	var d := Vector2.UP.rotated(PFEIL[k.text]) * k.r * 0.42
	_flaeche.draw_colored_polygon(PackedVector2Array([k.at + d, k.at - d * 0.6 + d.orthogonal(), k.at - d * 0.6 - d.orthogonal()]), w)


static func _laengste(z: PackedStringArray) -> float:
	var n := 0
	for q in z:
		n = maxi(n, q.length())
	return n


func _schrift(at: Vector2, t: String, gr: int, c: Color) -> void:
	var f := ThemeDB.fallback_font
	var b := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x
	var o := at + Vector2(-b * 0.5, gr * 0.35)
	_flaeche.draw_string_outline(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, 5, Color(0, 0, 0, 0.6 * c.a))
	_flaeche.draw_string(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, c)

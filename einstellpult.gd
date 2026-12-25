class_name Einstellpult
extends CanvasLayer
## Einstellungen eines Moduls, Taste B am Gehaeuse. Am Zentralcomputer uebernimmt zentrale.gd, die Geraeteauswahl hier ist nur der Ersatz ohne ihn.
## Die Welt laeuft weiter: Wer waehrenddessen gestossen wird oder wegtreibt, laesst das Pult los.

const BREIT := 640.0
const TUERKIS := Color(0.4, 0.95, 0.85)
const WARN := Color(1.0, 0.6, 0.3)
const HELL := Color(0.92, 0.94, 0.95)
const MATT := Color(0.72, 0.79, 0.82)

var werk: Stellwerk
var sitz: Netz.Geraet                ## an diesem Gehaeuse steht der Marder
var liste: Array[Netz.Geraet] = []   ## am Steuercomputer: alles Erreichbare
var nr := 0
var zeile := 0
var _bild: Control
var _f: Font


func _ready() -> void:
	layer = 5
	_f = ThemeDB.fallback_font
	_bild = Control.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bild.draw.connect(_malen)
	add_child(_bild)
	visible = false


func auf(g: Netz.Geraet) -> void:
	sitz = g
	zeile = 0
	liste = [g]
	if (werk.stellungen[g.name] as Stellwerk.Stellung).art.get("fern", false):
		liste = werk.fern(g)
		if liste.is_empty():
			werk.gemeldet.emit("Kein Modul erreichbar: Das Signal kommt nirgends an")
			return
		nr = clampi(nr, 0, liste.size() - 1)
	else:
		nr = 0
	werk.offen = true
	visible = true


func zu() -> void:
	werk.offen = false
	visible = false


func geraet() -> Netz.Geraet:
	return liste[nr]


func ist_fern() -> bool:
	return liste[0] != sitz


func _process(_dt: float) -> void:
	if not visible:
		return
	var pl := werk.level.player
	if not Netz.heil(sitz.node) or pl and (pl.tension < 0.4 or _abstand(pl.chest.global_position) > 3.2):
		zu()
		return
	if ist_fern(): # Signal weg, Modul weg
		var jetzt := geraet()
		liste = werk.fern(sitz)
		if liste.is_empty():
			zu()
			return
		nr = maxi(0, liste.find(jetzt))
	zeile = clampi(zeile, 0, werk.einstellungen(geraet()).size() - 1)
	_bild.queue_redraw()


## Solange das Pult offen ist, gehoeren die Tasten ihm: Der Marder haelt sich fest. Laeuft nach der Eingabe und vor dem Marder.
func _physics_process(_dt: float) -> void:
	var pl := werk.level.player
	if visible and pl:
		pl.move = Vector3.ZERO
		pl.sprint = false
		pl.brake = true
		pl.cutting = false


func _abstand(at: Vector3) -> float:
	var b := Pruefschiff._netzkoerper(sitz.node).mesh.get_aabb()
	var l := sitz.node.global_transform.affine_inverse() * at
	return l.distance_to(l.clamp(b.position, b.end))


func _input(e: InputEvent) -> void:
	if not visible or not e is InputEventKey or not e.pressed:
		return
	var k: Key = (e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode else (e as InputEventKey).keycode
	if taste(k, e.echo):
		get_viewport().set_input_as_handled()


func taste(k: Key, echo := false) -> bool:
	var g := geraet()
	var alle := werk.einstellungen(g)
	match k:
		KEY_B, KEY_ESCAPE:
			if not echo:
				zu()
		KEY_W, KEY_UP:
			zeile = posmod(zeile - 1, alle.size())
		KEY_S, KEY_DOWN:
			zeile = posmod(zeile + 1, alle.size())
		KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT:
			if not echo:
				var q: Array = alle[zeile]
				var w := clampi(werk.wert(g, q[0]) + (1 if k in [KEY_D, KEY_RIGHT] else -1), 0, (q[2] as Array).size() - 1)
				if w != werk.wert(g, q[0]):
					werk.stellen(g, q[0], w)
		KEY_Q:
			nr = posmod(nr - 1, liste.size())
			zeile = 0
		KEY_E:
			nr = posmod(nr + 1, liste.size())
			zeile = 0
		_:
			return k != KEY_F11 and k != KEY_TAB
	return true


# --- Bild ------------------------------------------------------------------------------------------------

func _wort(at: Vector2, t: String, s: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	_bild.draw_string(_f, at, t, al, w, s, c)


func _malen() -> void:
	var g := geraet()
	var alle := werk.einstellungen(g)
	var lage := werk.zustand(g)
	var hoch := 118.0 + alle.size() * 34.0 + lage.size() * 21.0 + 22.0
	var gr := _bild.size
	var o := Vector2((gr.x - BREIT) * 0.5, maxf(20.0, minf(gr.y * 0.56, gr.y - hoch - 24.0)))
	_bild.draw_rect(Rect2(o, Vector2(BREIT, hoch)), Color(0.03, 0.05, 0.06, 0.95))
	_bild.draw_rect(Rect2(o, Vector2(4, hoch)), TUERKIS)
	_wort(o + Vector2(24, 32), g.titel, 21, Color.WHITE)
	_wort(o + Vector2(24, 32), "läuft" if g.laeuft else g.grund, 15, TUERKIS if g.laeuft else WARN, HORIZONTAL_ALIGNMENT_RIGHT, BREIT - 48)
	if ist_fern():
		_wort(o + Vector2(24, 54), "Gerät %d von %d am Steuercomputer, Q und E: wechseln" % [nr + 1, liste.size()], 13, MATT)
	else:
		_wort(o + Vector2(24, 54), "Am Gehäuse", 13, MATT)
	var y := 82.0
	for k in alle.size():
		var q: Array = alle[k]
		if k == zeile:
			_bild.draw_rect(Rect2(o + Vector2(12, y - 20), Vector2(BREIT - 24, 30)), Color(1, 1, 1, 0.07))
		_wort(o + Vector2(24, y), q[1], 16, HELL if k == zeile else MATT, HORIZONTAL_ALIGNMENT_LEFT, 280)
		var x := BREIT - 24.0
		var w := werk.wert(g, q[0])
		for z in range((q[2] as Array).size() - 1, -1, -1): # rechtsbuendig
			var t: String = q[2][z]
			var b := _f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 20.0
			x -= b
			var feld := Rect2(o + Vector2(x, y - 17), Vector2(b - 4, 24))
			if z == w:
				_bild.draw_rect(feld, TUERKIS if k == zeile else Color(0.55, 0.66, 0.68))
			_wort(o + Vector2(x + 8, y), t, 15, Color(0.04, 0.08, 0.09) if z == w else MATT)
		y += 34.0
	if alle.size():
		_wort(o + Vector2(24, y), "Folge: " + String(alle[zeile][3][werk.wert(g, alle[zeile][0])]), 14, HELL)
	y += 26.0
	for q: Array in lage:
		_wort(o + Vector2(24, y), q[0], 14, MATT if q[1] else WARN)
		y += 21.0
	_wort(o + Vector2(24, hoch - 12), "W S: Zeile    A D: verstellen    B: Pult verlassen", 13, MATT)

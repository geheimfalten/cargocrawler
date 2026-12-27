class_name Maus
extends RefCounted
## Ist die Maus eingefangen? Alle fragen hier statt bei Input: Mit Touch (touch.gd) gibt es keine Maus zum Einfangen, trotzdem
## muessen Spiel und Menues wissen, wer gerade die Eingaben bekommt.

static var touch := false        ## gespielt wird mit den Fingern
static var schnitt := false      ## Schneidknopf gedrueckt
static var hell := 1.0           ## Grundlicht im einfachen Renderer, siehe einfach()
static var _soll := Input.MOUSE_MODE_VISIBLE

static var modus: Input.MouseMode:
	get:
		return _soll if touch else Input.mouse_mode
	set(v):
		_soll = v
		if not touch:
			Input.mouse_mode = v


static func rechts() -> bool:
	return schnitt or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)


## Im Browser gibt es nur den einfachen Renderer: ohne FSR, und dieselben Lampen wirken dort dunkler.
static func einfach(env: Environment, v: Viewport) -> void:
	if RenderingServer.get_rendering_device() != null or DisplayServer.get_name() == "headless":
		v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		return
	v.scaling_3d_scale = 0.6 if OS.has_feature("web") else 0.77
	hell = 2.6
	env.ambient_light_energy *= hell
	env.tonemap_exposure *= 1.35
	env.glow_enabled = false


## Schatten sind dort zwei Drittel aller Zeichenaufrufe. Ohne sie fiele die Sonne durch die Waende, deshalb scheint sie nur, solange
## man draussen ist. Fuer jede Szene mit Level einmal je Viertelsekunde.
static func sparen(l: Level) -> void:
	if not OS.has_feature("web") and not "sparen" in OS.get_cmdline_user_args():
		return
	var mal := int(l.get_meta("gespart", 0))
	l.set_meta("gespart", mal + 1)
	if mal % 12 == 0: # alle drei Sekunden, es kommen Lampen dazu
		for n in l.get_tree().root.find_children("*", "Light3D", true, false):
			(n as Light3D).shadow_enabled = false
		for n in l.find_children("*", "ReflectionProbe", true, false):
			(n as ReflectionProbe).visible = false
	if l.sight and l.sight.sun:
		l.sight.sun.light_cull_mask = 0xFFFFF if l.sight.where == "" else 0

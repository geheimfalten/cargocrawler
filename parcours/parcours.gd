extends Node3D
## Bewegungsparcours: jede Figur hat ihren eigenen Weg, danach springen alle ueber die Schlucht. Eigene Szene, kein Spielstand.
##   godot --path . res://parcours/parcours.tscn -- [jung|schneckenkatze]
## Wege: Marder schiebt eine schwere Kiste durch den breiten Gang, Pip schluepft durch 0.42 m enge Rohre, Mokka haftet im Sturm.
## Versuch: Gemuetszustaende (gemuet.gd). 1-5 haelt einen fest, 0 laesst ihn selbst fuehlen, G schaltet zum Vergleich ab.
## Rot: harter Stoss, kostet Zeit. Bestzeiten je Figur liegen in user://parcours.cfg.

const START := Vector3(0, 0, -2)
const TOR := -8.0                 ## hier beginnen die Wege
const HALLE := -32.0              ## hier enden sie
const ZIEL := -66.0
const STRAFE := 2.0               ## s je hartem Stoss
const WEG := {"anzug": -4.0, "jung": 0.0, "schneckenkatze": 4.0}
const FARBE := {"anzug": Color("ff8a2a"), "jung": Color("ffd23f"), "schneckenkatze": Color("3fd6c4")}
const TIPP := {
	"anzug": "Linker Gang: die schwere Kiste sanft anschieben, nicht rammen. In der Kammer dahinter geht es links weiter.",
	"jung": "Mittlerer Gang: durch die engen Rohre. In den Kammern liegt das nächste Rohr versetzt.",
	"schneckenkatze": "Rechter Gang: gegen den Sturm. Dicht am Boden bleiben, dort haftest du.",
}
const DATEI := "user://parcours.cfg"
const GRAU := Color("6d747a")
const DUNKEL := Color("41484f")

var p: Player
var cam: CameraRig
var view: PlayerView
var bot := false
var laeuft := false
var fertig := false
var zeit := 0.0
var stoesse := 0
var figur := ""
var kiste: RigidBody3D
var _text: Label
var _gross: Label
var _mut: Label
var _best := ConfigFile.new()
var _mat: Material


func _ready() -> void:
	_tasten()
	_umgebung()
	_mat = Look.variant(1.0, 0.4, 0.4)
	add_child(Fx.new())
	_bauen()
	p = Player.new()
	p.position = START
	add_child(p)
	cam = CameraRig.new()
	cam.p = p
	add_child(cam)
	view = PlayerView.new()
	view.p = p
	add_child(view)
	view.gemuet.einschalten(true)
	cam.make_current()
	p.impact.connect(func(s: float, _w: Vector3) -> void:
		cam.shake = minf(1.0, s * 0.18)
		if laeuft and s > 2.4:
			stoesse += 1)
	p.stepped.connect(func(w: Vector3, n: Vector3, f: float) -> void:
		if f > 1.2:
			Fx.dust(w, n))
	_anzeige()
	_best.load(DATEI)
	neu()
	if not bot and DisplayServer.get_name() != "headless":
		Maus.modus = Input.MOUSE_MODE_CAPTURED


## Zurueck an den Start
func neu() -> void:
	figur = Figure.wahl()
	laeuft = false
	fertig = false
	zeit = 0.0
	stoesse = 0
	p.drop()
	p.teleport(START, Basis.IDENTITY)
	cam.rot = Basis.IDENTITY
	kiste.linear_velocity = Vector3.ZERO
	kiste.angular_velocity = Vector3.ZERO
	kiste.global_transform = Transform3D(Basis.IDENTITY, Vector3(WEG.anzug, 0, -16.0))
	kiste.reset_physics_interpolation()
	_gross.text = "%s\n%s" % [Figure.STECKBRIEF[figur].name if Figure.STECKBRIEF.has(figur) else figur, TIPP.get(figur, "")]


# --- Bauen --------------------------------------------------------------------------------------------

func _kasten(von: Vector3, bis: Vector3, farbe := GRAU) -> void:
	var s := bis - von
	if s.x < 0.01 or s.y < 0.01 or s.z < 0.01:
		return
	var b := StaticBody3D.new()
	b.position = (von + bis) * 0.5
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	(c.shape as BoxShape3D).size = s
	b.add_child(c)
	var m := MeshInstance3D.new()
	m.mesh = MeshKit.new().mat(farbe, 0.2, 0.7).box(s, 0.0).commit()
	m.material_override = _mat
	b.add_child(m)
	add_child(b)


## Massiver Block von z0 nach z1 zwischen x0 und x1 mit einem rechteckigen Kanal darin (Mitte, Breite, Hoehe)
func _kanal(x0: float, x1: float, z0: float, z1: float, mitte: Vector2, gr: Vector2, farbe := GRAU) -> void:
	var y0 := -2.0
	var y1 := 3.0
	var l := mitte.x - gr.x * 0.5
	var r := mitte.x + gr.x * 0.5
	var u := mitte.y - gr.y * 0.5
	var o := mitte.y + gr.y * 0.5
	_kasten(Vector3(x0, y0, z1), Vector3(l, y1, z0), farbe)
	_kasten(Vector3(r, y0, z1), Vector3(x1, y1, z0), farbe)
	_kasten(Vector3(l, y0, z1), Vector3(r, u, z0), farbe)
	_kasten(Vector3(l, o, z1), Vector3(r, y1, z0), farbe)


func _leuchte(at: Vector3, f: Color, weit := 7.0, staerke := 1.4) -> void:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = f
	l.omni_range = weit
	l.light_energy = staerke
	add_child(l)


## Leuchtrahmen um eine Oeffnung
func _rahmen(at: Vector3, gr: Vector2, f: Color) -> void:
	var k := MeshKit.new().mat(f, 0.0, 0.5, 1.0)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.05, gr.y + 0.1, 0.04), 0.0, Vector3(s * (gr.x * 0.5 + 0.03), 0, 0))
		k.box(Vector3(gr.x + 0.1, 0.05, 0.04), 0.0, Vector3(0, s * (gr.y * 0.5 + 0.03), 0))
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = Look.glow(f, 0.9)
	m.position = at
	add_child(m)


func _schild(at: Vector3, t: String, f: Color) -> void:
	var l := Label3D.new()
	l.text = t
	l.font_size = 64
	l.pixel_size = 0.004
	l.modulate = f
	l.outline_size = 10
	l.position = at
	add_child(l)


func _bauen() -> void:
	# Startraum
	_kasten(Vector3(-6.4, -2.4, TOR), Vector3(6.4, -2.0, 2.0), DUNKEL)
	_kasten(Vector3(-6.4, 3.0, HALLE - 6.0), Vector3(6.4, 3.4, 2.0), DUNKEL)
	_kasten(Vector3(-6.4, -2.0, 2.0), Vector3(6.4, 3.0, 2.4))
	for s: float in [-1.0, 1.0]:
		_kasten(Vector3(s * 6.2 - 0.2, -2.0, HALLE - 6.0), Vector3(s * 6.2 + 0.2, 3.0, 2.0))
	_leuchte(Vector3(0, 2.4, -3), Color(1, 0.93, 0.82), 11.0, 1.8)
	# Marder: breiter Gang mit schwerer Kiste, dann eine Kammer, in der sie zurueckbleibt, dahinter Schikanen
	_kanal(-6.0, -2.0, TOR, -20.0, Vector2(-4, 0), Vector2(1.5, 1.5))
	_kanal(-6.0, -2.0, -20.0, -23.6, Vector2(-4, 0), Vector2(3.6, 1.8))
	_kanal(-6.0, -2.0, -23.6, -24.0, Vector2(-5.2, 0), Vector2(0.9, 1.1), FARBE.anzug.darkened(0.4))
	_kanal(-6.0, -2.0, -24.0, HALLE, Vector2(-5.0, 0), Vector2(1.6, 1.6))
	for k in 2: # halbe Wand oben, halbe Wand unten
		var z := -26.4 - k * 2.6
		_kasten(Vector3(-5.8, -0.8 if k else 0.0, z - 0.2), Vector3(-4.2, 0.0 if k else 0.8, z), FARBE.anzug.darkened(0.4))
	kiste = RigidBody3D.new()
	kiste.mass = 260.0
	kiste.gravity_scale = 0.0
	kiste.lock_rotation = true
	kiste.collision_layer = Player.LAYER_ITEM
	kiste.collision_mask = 7
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	(c.shape as BoxShape3D).size = Vector3(1.36, 1.36, 0.9)
	kiste.add_child(c)
	var m := MeshInstance3D.new()
	m.mesh = MeshKit.new().mat(FARBE.anzug.darkened(0.25), 0.3, 0.6).box(Vector3(1.36, 1.36, 0.9), 0.05).commit()
	m.material_override = _mat
	kiste.add_child(m)
	add_child(kiste)
	# Pip: drei enge Rohre, dazwischen Kammern mit versetztem Ausgang
	var enge := Vector2(0.42, 0.42)
	_kanal(-2.0, 2.0, TOR, -11.5, Vector2(0, 0), enge)
	_kanal(-2.0, 2.0, -11.5, -13.1, Vector2(0, 0.35), Vector2(1.5, 1.5))
	_kanal(-2.0, 2.0, -13.1, -16.6, Vector2(0.3, 0.7), enge)
	_kanal(-2.0, 2.0, -16.6, -18.2, Vector2(0, 0.35), Vector2(1.5, 1.5))
	_kanal(-2.0, 2.0, -18.2, -21.7, Vector2(-0.3, 0.0), enge)
	_kanal(-2.0, 2.0, -21.7, HALLE, Vector2(0, 0), Vector2(1.5, 1.5))
	# Mokka: Sturm im Gang
	_kanal(2.0, 6.0, TOR, HALLE, Vector2(4, 0), Vector2(1.5, 1.5))
	add_child(Forces.make(Forces.Kind.JET, Transform3D(Basis(Vector3.UP, PI), Vector3(4, 0, -19)), Vector3(1.6, 1.6, 6.5), 22.0))
	for w: Array in [["anzug", Vector2(1.5, 1.5), "Marder\nkräftig"], ["jung", enge, "Pip\nschlüpft"], ["schneckenkatze", Vector2(1.5, 1.5), "Mokka\nhaftet"]]:
		var x: float = WEG[w[0]]
		_rahmen(Vector3(x, 0, TOR + 0.03), w[1], FARBE[w[0]])
		_rahmen(Vector3(-5.0 if w[0] == "anzug" else x, 0, HALLE - 0.03), Vector2(1.6, 1.6) if w[0] == "anzug" else Vector2(1.5, 1.5), FARBE[w[0]])
		_schild(Vector3(x, 1.5, TOR + 0.06), w[2], FARBE[w[0]])
		for k in 4:
			_leuchte(Vector3(x, 0.45, TOR - 3.0 - k * 6.0), FARBE[w[0]].lerp(Color.WHITE, 0.4), 4.5, 0.9)
	# Halle und Schlucht: drei Inseln im Freien, zwischen ihnen je fuenf Meter nichts
	_kasten(Vector3(-6.4, -2.4, HALLE - 6.0), Vector3(6.4, -2.0, HALLE), DUNKEL)
	_leuchte(Vector3(0, 2.0, HALLE - 3.0), Color(1, 0.93, 0.82), 10.0, 1.6)
	for k in 3:
		var z := HALLE - 11.0 - k * 8.0
		var x := [2.0, -2.0, 1.0][k] as float
		var y := [-1.6, -0.4, -1.8][k] as float
		_kasten(Vector3(x - 1.6, y - 0.4, z - 3.0), Vector3(x + 1.6, y, z), GRAU)
		_kasten(Vector3(x - 0.25, y + 0.001, z - 2.9), Vector3(x + 0.25, y + 0.02, z - 0.1), Color("d8dde0"))
		_leuchte(Vector3(x, y + 2.2, z - 1.5), Color(0.8, 0.9, 1.0), 6.0, 1.5)
	_rahmen(Vector3(0, 0, ZIEL), Vector2(3.0, 3.0), Color("7dff8a"))
	_kasten(Vector3(-3.0, -3.0, ZIEL - 6.4), Vector3(3.0, 3.0, ZIEL - 6.0), DUNKEL)
	_leuchte(Vector3(0, 0, ZIEL - 2.5), Color("7dff8a"), 8.0, 1.4)


# --- Ablauf -------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	Forces.clock += dt
	if not bot:
		p.move = Vector3(Input.get_axis("links", "rechts"), Input.get_axis("runter", "hoch"), Input.get_axis("vor", "zurueck"))
		p.sprint = Input.is_action_pressed("sprint")
		p.brake = Input.is_action_pressed("bremse")
		p.relax = Input.is_action_pressed("schlaff")
		cam.roll = Input.get_axis("roll_r", "roll_l")
	if figur != Figure.wahl():
		neu()
	if not laeuft and not fertig and p.com.z < TOR + 0.4:
		laeuft = true
	if laeuft:
		zeit += dt
		if p.com.z < ZIEL and absf(p.com.x) < 1.6 and absf(p.com.y) < 1.6:
			_im_ziel()
		elif p.com.z < ZIEL - 8.0 or absf(p.com.x) > 25.0 or absf(p.com.y) > 25.0:
			_gross.text = "Verflogen. %s: zurück an den Start" % ("Mehr, Neustart" if Maus.touch else "Rücktaste")


func _im_ziel() -> void:
	laeuft = false
	fertig = true
	var t := zeit + stoesse * STRAFE
	var alt: float = _best.get_value("zeit", figur, INF)
	_gross.text = "Im Ziel: %.1f s" % t
	if t < alt:
		_gross.text += "\nneue Bestzeit"
		if not bot:
			_best.set_value("zeit", figur, t)
			_best.save(DATEI)
	_gross.text += "\nF3: andere Figur     Rücktaste: noch einmal"


func _process(_dt: float) -> void:
	view.look_at_point = p.com - cam.global_basis.z * 9.0
	if laeuft:
		_gross.text = _gross.text if _gross.text.begins_with("Verflogen") else ""
	var g := view.gemuet
	_mut.visible = not Maus.touch
	_mut.text = "Gemüt: %s%s     1 neutral  2 neugierig  3 frierend  4 schockiert  5 panisch  0 von selbst  G aus" % [Gemuet.NAMEN[g.zustand], " (fest)" if g.fest >= 0 else ""] if g.an else "Gemüt aus     G an"
	var b: float = _best.get_value("zeit", figur, INF)
	_text.text = "%.1f s     Stöße %d%s     Bestzeit %s" % [zeit, stoesse, " (+%d s)" % int(stoesse * STRAFE) if stoesse else "", "%.1f s" % b if b < INF else "-"]


func _unhandled_input(e: InputEvent) -> void:
	if bot:
		return
	if e is InputEventMouseMotion and Maus.modus == Input.MOUSE_MODE_CAPTURED:
		cam.turn((e as InputEventMouseMotion).relative)
	elif e is InputEventMouseButton and e.pressed:
		Maus.modus = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		match (e as InputEventKey).keycode:
			KEY_BACKSPACE: neu()
			KEY_L: view.lamp.visible = not view.lamp.visible
			KEY_0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: view.gemuet.fest = (e as InputEventKey).keycode - KEY_1
			KEY_G:
				view._haare(1.0)
				view.gemuet.einschalten(not view.gemuet.an)
			KEY_ESCAPE:
				if Maus.modus == Input.MOUSE_MODE_VISIBLE:
					get_tree().quit()
				Maus.modus = Input.MOUSE_MODE_VISIBLE


func _anzeige() -> void:
	var c := CanvasLayer.new()
	add_child(c)
	_text = Label.new()
	_text.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_text.offset_top = 16.0
	_gross = Label.new()
	_gross.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_gross.offset_top = 64.0
	_mut = Label.new()
	_mut.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_mut.offset_top = -40.0
	for l: Label in [_text, _gross, _mut]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.offset_left = 110.0
		l.offset_right = -110.0
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		l.add_theme_font_size_override("font_size", 26 if l == _gross else (20 if l == _text else 16))
		c.add_child(l)


func _tasten() -> void:
	var m := {"vor": KEY_W, "zurueck": KEY_S, "links": KEY_A, "rechts": KEY_D, "hoch": KEY_SPACE, "runter": KEY_CTRL, "roll_l": KEY_Q, "roll_r": KEY_E,
		"sprint": KEY_SHIFT, "bremse": KEY_X, "schlaff": KEY_R}
	for a: String in m:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
			var e := InputEventKey.new()
			e.physical_keycode = m[a]
			InputMap.action_add_event(a, e)


func _umgebung() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := PanoramaSkyMaterial.new()
	sm.panorama = load("res://assets/sky.png")
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.58, 0.7)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.4
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	get_viewport().scaling_3d_scale = 0.77
	Maus.einfach(env, get_viewport())

extends Node3D
## Hauptszene: baut Welt, Spieler, Kamera und Anzeige auf und uebersetzt Eingaben in Absichten.

static var ort := "wrack"       ## "wrack" oder der Name eines Bauplans aus data/schiffe, F2 wechselt
const ORTE := ["wrack", "eigner", "bauart_a", "tanker", "traeger", "bergung", "vermesser", "geologe", "labor", "pruefschiff", "raetsel", "abbau", "werftschiff", "kontor", "kraemer", "tauschhof", "tanker_jenseits", "traeger_jenseits", "bergung_jenseits", "geologe_jenseits", "vermesser_jenseits", "orbit"]   ## ..._jenseits: world/jenseits.gd
const NACH_RICHTLINIE := ["eigner", "pruefschiff", "raetsel", "abbau", "werftschiff", "kontor", "kraemer", "tauschhof"]   ## gebaut mit tools/schiffbau.py
static var _stand := {"geld": 0, "teile": {}, "funde": {}, "eigen": {}, "flug": false, "fort": {}, "schnitte": {}} ## reist beim Ortswechsel mit, speicher.gd legt es auf die Festplatte
static var _befehl := true              ## ort=NAME auf der Befehlszeile gilt nur fuer den ersten Ort
static var _davor := "wrack"            ## von diesem Ort kommt man in den Orbit und steht dann bei seinem Schiff

var level: Level
var p: Player
var cam: CameraRig
var view: PlayerView
var tool: CutTool
var turn_axis := 0.0
var reach := Vector3.ZERO       ## Steuerung der Klaue
var scanner: Scanner
var fix: Cutter.Solid = null    ## fest verbautes Teil im Blick, das sich abreissen laesst
var rig: ShipArm = null         ## Greifarm, der gerade gesteuert wird
var reitet: Node = null         ## Spinne unter der Figur, world/spinne.gd
var desk := {}                  ## Pult im Blick: {node, art, ship}
var _over := 0.0
var cut_down := false       ## Schneidtaste (oder Testbot)
var hud: Hud
var katalog: CanvasLayer    ## Teilekatalog, Taste Tab
var rucksack: CanvasLayer   ## Turnbeutel auf dem Ruecken, Tasten T und C
var laden: Node3D            ## Warenhaus, nur auf Haendlerschiffen
var automat: CanvasLayer    ## Fuehler, Regeln und grosse Anzeigen
var zentrale: CanvasLayer   ## Zentralcomputer, nur auf Schiffen mit Stellwerk
var env: Environment
var closed_door := false
var bot := false            ## Testlauf: keine Tastatur
var overlay: ShaderMaterial
var overlay_cut: ShaderMaterial
var _marked: Loot
var _t := 0
var _was_cutting := false
var _snapped := false
var _was_snapped := false
var _last_dir := Vector3.FORWARD
var _still := 0.0
var _ansatz := Vector3.ZERO     ## Blick beim Ansetzen des freien Schnitts
var _zug := false               ## seitdem hat die Maus den Strahl bewegt
var _beute_alle: Array[String] = [] ## Schluessel aller Beute, die der Ort anfangs hat
var _schnitte: Schnittstand     ## was hier zerschnitten ist, bleibt es bis zum naechsten Besuch


func _ready() -> void:
	if Speicher.tor(self):
		return
	_keys()
	_environment()
	add_child(Fx.new())
	for a in OS.get_cmdline_user_args():
		if _befehl and a.begins_with("ort=") and not a.trim_prefix("ort=").is_valid_int():
			ort = a.trim_prefix("ort=")
	_befehl = false
	if ort == "wrack":
		level = Level.new()
	else:
		level = Neubau.new() if ort.begins_with("neu_") else Pruefschiff.new() if _richtlinie(ort) else Werft.new()
		(level as Werft).schiff = ort
	level.open_doors = bot and not closed_door
	add_child(level)
	p = Player.new()
	p.position = Vector3(-1.5, 0.2, 1.0)
	add_child(p)
	level.player = p
	_ort_laden()
	p.teleport((level as Werft).start if level is Werft else Vector3(1.0, 0.2, 3.0), Basis.IDENTITY, Vector3(0, 0, -0.5))
	cam = CameraRig.new()
	cam.p = p
	add_child(cam)
	view = PlayerView.new()
	view.p = p
	add_child(view)
	tool = CutTool.new()
	tool.p = p
	tool.cutter = level.cutter
	scanner = Scanner.new()
	scanner.level = level
	scanner.p = p
	add_child(scanner)
	tool.scanner = scanner
	cam.make_current()
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	hud.p = p
	hud.tool = tool
	hud.scanner = scanner
	hud.places = [["Unterschlupf", Hideout.AT + Vector3(15, 0, 0), 24.0], ["Crewcontainer", Hideout.AT + Vector3(-6, 0, 30), 24.0], ["Anselm Frey", Vector3(-9, 0, 0), 30.0]]
	hud.ships = level.ships
	if level is Werft:
		hud.places = [[level.plan.d.titel, Vector3.ZERO, 40.0]]
	hud.netz = level.netz
	_stand_laden()
	level.netz.gemeldet.connect(func(t: String) -> void: hud.say(t, 5.0))
	ui.add_child(hud)
	_debugmenue()
	katalog = preload("res://katalog.gd").new()
	katalog.haupt = self
	add_child(katalog)
	rucksack = preload("res://rucksack.gd").new()
	rucksack.haupt = self
	add_child(rucksack)
	if level is Werft and level.plan.d.has("laden"):
		laden = preload("res://laden.gd").new()
		laden.haupt = self
		level.add_child(laden)
	if level.netz is Stellwerk: # Zentralcomputer auf dem Glas des Steuercomputers
		var z := preload("res://zentrale.gd").new()
		z.haupt = self
		level.add_child(z)
		zentrale = z
		if (level.netz as Stellwerk).stellungen.values().any(func(s: Stellwerk.Stellung) -> bool: return s.artname in ["automatik", "grossanzeige", "laufschrift", "warnleuchte"]):
			automat = preload("res://automat.gd").new()
			automat.haupt = self
			level.add_child(automat)
	overlay = ShaderMaterial.new()
	overlay.shader = load("res://kit/mark.gdshader")
	overlay_cut = overlay.duplicate()
	overlay_cut.set_shader_parameter("tint", Vector3(1.0, 0.45, 0.1))
	overlay_cut.set_shader_parameter("gain", 1.6)
	overlay_cut.set_shader_parameter("base", 0.35)
	level.cable_cut.connect(func(w: Vector3) -> void: Fx.sparks(w, Vector3.UP))
	level.cutter.split.connect(func(t: String, broken: bool) -> void:
		if broken and Hud.NEEDS.values().any(func(n: String) -> bool: return t.contains(n)):
			hud.say(t + " ist zerschnitten und fällt aus"))
	level.module_loose.connect(func(l: Loot) -> void: hud.say(l.title + " ist frei"))
	p.stepped.connect(func(w: Vector3, n: Vector3, f: float) -> void:
		if f > 1.2:
			Fx.dust(w, n))
	p.impact.connect(func(s: float, _w: Vector3) -> void: cam.shake = minf(1.0, s * 0.18))
	if not bot and DisplayServer.get_name() != "headless":
		Maus.modus = Input.MOUSE_MODE_CAPTURED
	hud.say("%s. F2: nächstes Schiff. Flieg weit hinaus, dann bist du im Orbit." % level.plan.d.titel if level is Werft else "Wrack der Anselm Frey. Bring brauchbare Teile ins orange Bergenetz.", 7.0)
	if level is Werft and not bot: # wer weit genug wegfliegt, ist im Orbit
		var a := preload("res://orbit/ausgang.gd").new()
		a.haupt = self
		add_child(a)
	if ort == "eigner":
		_eigen_aufbauen()


func _keys() -> void:
	var m := {"vor": KEY_W, "zurueck": KEY_S, "links": KEY_A, "rechts": KEY_D, "hoch": KEY_SPACE, "runter": KEY_CTRL, "roll_l": KEY_Q, "roll_r": KEY_E,
		"sprint": KEY_SHIFT, "bremse": KEY_X, "werfen": KEY_F, "schlaff": KEY_R, "lampe": KEY_L, "hilfe": KEY_F1,
		"form1": KEY_1, "form2": KEY_2, "form3": KEY_3, "form4": KEY_4, "fackel": KEY_G, "scanner": KEY_V, "bedienen": KEY_B, "kleben": KEY_K}
	for a: String in m:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a)
		var e := InputEventKey.new()
		e.physical_keycode = m[a]
		InputMap.action_add_event(a, e)


func _environment() -> void:
	env = Environment.new()
	var sky := Sky.new()
	var sm := PanoramaSkyMaterial.new()
	sm.panorama = load("res://assets/sky.png")
	sm.energy_multiplier = 1.0
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# TEMPORAER (User-Wunsch 28.12.2026): Umgebungslicht von allen Seiten, leicht hellblau wie Atmosphaere,
	# damit es kein absolutes Schwarz gibt. Spaeter durch richtige Beleuchtung ersetzen.
	env.ambient_light_color = Color(0.55, 0.68, 0.88)
	env.ambient_light_energy = 0.32
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.15
	env.tonemap_white = 5.0
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	get_viewport().scaling_3d_scale = 0.77
	Maus.einfach(env, get_viewport())
	get_viewport().use_occlusion_culling = not OS.get_cmdline_user_args().has("ohneblende")


func _unhandled_input(e: InputEvent) -> void:
	if bot:
		return
	if e is InputEventMouseMotion and Maus.modus == Input.MOUSE_MODE_CAPTURED:
		cam.turn((e as InputEventMouseMotion).relative)
	elif e is InputEventMouseButton and e.pressed:
		if Maus.modus != Input.MOUSE_MODE_CAPTURED:
			Maus.modus = Input.MOUSE_MODE_CAPTURED
		elif (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if rig:
				rig.grip()
			elif tool.drawing or tool.running:
				tool.cancel()
			else:
				use()
		elif (e as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP:
			p.beam_depth = minf(Ausruestung.schneidtiefe(), p.beam_depth + 0.1)
		elif (e as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_DOWN:
			p.beam_depth = maxf(0.3, p.beam_depth - 0.1)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.is_action("bedienen"):
			operate()
		elif rig:
			pass
		elif (e as InputEventKey).keycode == KEY_ESCAPE:
			Maus.modus = Input.MOUSE_MODE_VISIBLE
		elif (e as InputEventKey).keycode == KEY_F11:
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif (e as InputEventKey).keycode == KEY_F2:
			wechseln(ORTE[(ORTE.find(ort) + 1) % ORTE.size()])
		elif e.is_action("werfen"):
			p.throw_held(-cam.global_basis.z)
		elif e.is_action("fackel"):
			flare(-cam.global_basis.z)
		elif e.is_action("scanner"):
			scanner.next()
		elif e.is_action("kleben") and not (e is InputEventKey and (e as InputEventKey).shift_pressed):
			hud.say(Kleber.bei(level).taste(p, hud.target), 4.0)
		elif e.is_action("lampe"):
			view.lamp.visible = not view.lamp.visible
		elif e.is_action("hilfe"):
			hud.help = not hud.help
		else:
			for k in 4:
				if e.is_action("form%d" % (k + 1)):
					tool.pick(k)


## Der Orbit hat eine eigene Szene (orbit/orbit.gd erbt von dieser hier), alle anderen Orte baut main.tscn.
## Auch Plaene ohne Eintrag oben (F5) erkennt man an der Bauweise: Paneele statt Luken
static func _richtlinie(o: String) -> bool:
	var f := "res://data/schiffe/%s.json" % o
	if o in NACH_RICHTLINIE or not FileAccess.file_exists(f):
		return o in NACH_RICHTLINIE
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
	return d is Dictionary and d.has("paneele") and not d.has("luken")


## F5: alle Orte und Plaene zum Anspringen. Auch orbit.gd ruft es, dort laeuft _ready von main.gd nicht.
func _debugmenue() -> void:
	var d := preload("res://debugmenue.gd").new()
	d.haupt = self
	add_child(d)


func wechseln(ziel: String) -> void:
	if ziel == "orbit" and ort != "orbit":
		_davor = ort
	if ort == "eigner":
		_eigen_merken()
	_anbau_merken()
	_beute_merken()
	ort = ziel
	_stand.geld = hud.credits
	get_tree().change_scene_to_file("res://orbit/orbit.tscn" if ziel == "orbit" else "res://main.tscn")


func _notification(was: int) -> void:
	if was == NOTIFICATION_WM_CLOSE_REQUEST and not get_tree().auto_accept_quit:
		beenden()


## Schliessen ist ein Ortswechsel an denselben Ort: Speicher.tor() schreibt danach und macht zu, statt neu aufzubauen.
func beenden() -> void:
	if Speicher.ende or level == null:
		get_tree().quit()
		return
	Speicher.ende = true
	_bleiben()


func _bleiben() -> void:
	wechseln(ort)


## Beute hat je Ort einen festen Schluessel aus Modell und Startplatz. Was beim Gehen fehlt oder zerschnitten ist, kommt beim
## naechsten Besuch nicht wieder. Haendler fuehren selbst Buch, und im eigenen Schiff liegen nur die eigenen Teile.
func _beute_zaehlt() -> bool:
	return ort != "eigner" and not (level is Werft and level.plan.d.has("laden"))


func _ort_laden() -> void:
	Bordgeraete.hinlegen(level, ort)
	_beute_laden()
	var b := Bordgeraete.bei(level)
	if b:
		b.laden((_stand.get("anbau", {}) as Dictionary).get(_bauplan(), {}))


## Mit plan=NAME steht an einem Ort ein anderes Schiff.
func _bauplan() -> String:
	return (level as Werft).schiff if level is Werft else ort


## Selbst angebrachte Geraete und verlegte Kabel
func _anbau_merken() -> void:
	var b := Bordgeraete.bei(level)
	if b:
		if not _stand.has("anbau"):
			_stand["anbau"] = {}
		_stand.anbau[_bauplan()] = b.stand()


func _beute_laden() -> void:
	if not _beute_zaehlt():
		return
	var fort: Dictionary = _stand.fort.get(ort, {})
	var schnitte: Dictionary = _stand.schnitte.get(ort, {})
	_schnitte = Schnittstand.new()
	_schnitte.anfang(level)
	_schnitte.laden(schnitte)
	var mal := {}
	for l: Loot in Loot.all.duplicate():
		if l.id == "h_turnbeutel" or l.has_meta("stueck"): # den Beutel verwaltet rucksack.gd, Stuecke der Schnittstand
			continue
		var k := "%s %s" % [l.id, l.global_position.snapped(Vector3.ONE * 0.1)]
		mal[k] = mal.get(k, 0) + 1
		k += " %d" % mal[k]
		l.set_meta("beute", k)
		_beute_alle.push_back(k)
		if not fort.has(k):
			_schnitte.form(l, schnitte)
			continue
		for m in l.mounts.duplicate(): # wie von Hand geloest, damit Leitungen und Felder es mitbekommen
			for q: Dictionary in level.brackets.duplicate():
				if q.node == m:
					level.brackets.erase(q)
			l.unmount(m)
		l.queue_free()
	if fort.size():
		level.netz.rechnen()


func _beute_merken() -> void:
	if not _beute_zaehlt():
		return
	var da := {}
	for l: Loot in Loot.all:
		if l != p.held and l != p.traglast.teil and l.has_meta("beute") and not l.has_meta("sold") and not l.has_meta("behalten") and not l.is_queued_for_deletion() and not l.piece and l.share > 0.75:
			da[l.get_meta("beute")] = true
	var fort: Dictionary = _stand.fort.get(ort, {})
	for k: String in _beute_alle:
		if not da.has(k):
			fort[k] = true
	_stand.fort[ort] = fort
	_stand.schnitte[ort] = _schnitte.merken(_stand.schnitte.get(ort, {}), da, [p.held, p.traglast.teil, rucksack.beutel])


## Das eigene Schiff: Schiffsteil -> [Titel, kg, Wert, Platz (leer: Steckfach), Fach des Geraets, wo es lose wartet (Bauplan)]
const EIGEN := {
	"cockpit": ["Cockpitkanzel", 55.0, 620, "cockpit", "", [0.3, 0.7, 17.6]],
	"schubduese": ["HBS Schubdüse SD-10", 30.0, 480, "duese", "", [-1.7, 0.7, 6.4]],
	"tank": ["Treibstofftank", 38.0, 260, "reserve", "", [0.9, 1.2, 6.2]],
	"batteriekern": ["Asterion Batteriekern B-1", 14.0, 90, "", "akku", [-0.7, 0.5, 11.4]],
	"navcomputer": ["Vektra Navigationscomputer NC-1", 9.0, 380, "", "kurs", [-1.5, 0.4, 14.8]]}


## Eingebautes sitzt wieder wie beim letzten Besuch. Was sonst noch im Bergenetz lag, wartet hier lose.
func _eigen_aufbauen() -> void:
	var s: Dictionary = _stand.eigen
	if s.size():
		(level as Pruefschiff).einbau.setzen(s)
	for id: String in EIGEN:
		var e: Array = EIGEN[id]
		if not hud.done.has(id) or s.size() and (s.plaetze.get(e[3]) != null or (s.faecher.get(e[4], []) as Array).any(func(x: Variant) -> bool: return x != null)):
			continue
		var l := Loot.make(id, e[0], e[1], e[2], "Gehört zu deinem Schiff.")
		l.is_module = true
		l.position = level.plan.v(e[5])
		level.add_child(l)
	var da: int = hud.done.size()
	var offen: PackedStringArray = (level as Pruefschiff).einbau.fehlend()
	hud.say("Dein Schiff. %s" % ("Alle Teile sind eingebaut." if offen.is_empty() else "Setz die geborgenen Teile ein." if da == EIGEN.size() else "Geborgen sind %d von %d Teilen, der Rest wartet im Wrack." % [da, EIGEN.size()]), 8.0)


## Ein Teil, das weder eingebaut ist noch hier herumliegt, hat man mitgenommen oder zerschnitten: Es fehlt dann wieder.
func _eigen_merken() -> void:
	var s: Dictionary = (level as Pruefschiff).einbau.stand()
	_stand.eigen = s
	for id: String in EIGEN:
		var e: Array = EIGEN[id]
		if s.plaetze.get(e[3]) != null or (s.faecher.get(e[4], []) as Array).any(func(x: Variant) -> bool: return x != null):
			hud.done[id] = true
		elif not Loot.all.any(func(l: Loot) -> bool: return l.id == id and l != p.held and l != p.traglast.teil and not l.piece and l.share > 0.75):
			hud.done.erase(id)


func _eigen_bereit() -> bool:
	return ort == "eigner" and (level as Pruefschiff).einbau.vollstaendig() and level.netz.geraete.triebwerk_sb.laeuft and level.netz.geraete.triebwerk_bb.laeuft


func _eigen_fliegt() -> void:
	if not _stand.flug and _eigen_bereit():
		_stand.flug = true
		hud.say("Beide Triebwerke laufen. B am Brückenpult: ablegen und in den Orbit fliegen.", 9.0)


## Geld, geborgene Schiffsteile und Funde vom vorigen Ort. Die beiden Verzeichnisse sind dieselben, nur das Geld ist eine Kopie.
func _stand_laden() -> void:
	hud.credits = _stand.geld
	hud.shown = _stand.geld
	hud.done = _stand.teile
	hud.found = _stand.funde


## Pult bedienen: Autopilot schalten oder den Greifarm uebernehmen.
func operate() -> void:
	if rig:
		_leave_rig()
		return
	if p.held is Loot: # Flickzeug in der Hand?
		var q := level.netz.bruchstelle(p.held.global_position, (p.held as Loot).id)
		if q.size():
			var l: Loot = p.held
			p.drop()
			l.id = "verbraucht" # erst nach dem Loslassen wegraeumen
			l.visible = false
			l.collision_layer = 0
			l.create_tween().tween_callback(l.queue_free).set_delay(3.0)
			level.netz.flicken(q)
			Fx.sparks(q[2])
			return
	if p.held is Loot: # Steckmodul vor einem leeren Fach
		var l: Loot = p.held
		var best: Steckfach = null
		for g: Netz.Geraet in level.netz.geraete.values():
			for f: Steckfach in g.faecher:
				if f.passt(l, Steckfach.GRIFFNAH) and (best == null or f.global_position.distance_to(l.global_position) < best.global_position.distance_to(l.global_position)):
					best = f
		if best:
			best.einstecken(l)
			return
	if p.held is Loot and (p.held as Loot).id == "ut_saugduese": # B gehalten: saugen, world/wasserwerk.gd
		return
	if desk.is_empty():
		hud.say("Kein Pult in Reichweite", 2.0)
		return
	if desk.has("geraet"):
		var g: Netz.Geraet = desk.geraet
		if g.pult == "archiv" and g.laeuft: # Verwaltungscomputer
			katalog.schirm_auf(desk.node)
		elif g.pult in ["kasse", "waage"]:
			laden.bedienen(g)
		elif g.pult == "automatik":
			automat.auf(g)
		elif g.name == "p_bruecke" and _eigen_bereit(): # beide Triebwerke laufen: ablegen
			_stand.flug = true
			wechseln("orbit")
		elif g.pult != "arm":
			hud.say(level.netz.bedienen(g), 4.0)
		elif not g.laeuft or not (level.netz.geraete[g.steuert[0]] as Netz.Geraet).laeuft:
			hud.say("Der Kran bekommt keinen Strom")
		else:
			_take_rig((level as Werft).kran.arm)
		return
	var s: Ship = desk.ship
	if s.hurt:
		hud.say("Störung: Das Schiff ist beschädigt, der Autopilot bleibt aus." if desk.art == "steuer" else "Störung: Der Arm bekommt keinen Strom mehr.")
		if desk.art == "steuer" or not s.arm.whole():
			return
	if desk.art == "steuer":
		s.stay = not s.stay
		s.told = true
		hud.say("Autopilot hält die Position" if s.stay else "Autopilot frei: Das Schiff fliegt weiter, sobald du weg bist", 4.0)
		return
	_take_rig(s.arm)


func _take_rig(arm: ShipArm) -> void:
	rig = arm
	rig.active = true
	cam.focus = rig.claw
	cam.skip = rig.parts
	hud.rig = rig


func _leave_rig() -> void:
	rig.active = false
	rig = null
	hud.rig = null
	cam.focus = null


## Pult im Blick, hoechstens zwei Meter entfernt.
func _find_desk(o: Vector3, d: Vector3) -> void:
	desk = {}
	hud.desk = {}
	if p.held or rig:
		return
	var bd := 2.1
	for q: Dictionary in level.pulte:
		if Netz.heil(q.node):
			var far := _desk_near(q.node, o, d, bd)
			if far < bd:
				bd = far
				desk = q
	for s in level.ships:
		if not s.parked:
			continue
		for q in s.stations:
			if not is_instance_valid(q.node) or q.node.is_queued_for_deletion():
				continue
			var far := _desk_near(q.node, o, d, bd)
			if far < bd:
				bd = far
				desk = {"node": q.node, "art": q.art, "ship": s}
	var schirm: Dictionary = katalog.im_visier(o, d)
	if schirm.size():
		desk = schirm
	hud.desk = desk


## Abstand zum Pult, wenn der Blick grob darauf liegt, sonst unendlich.
func _desk_near(n: Node3D, o: Vector3, d: Vector3, bd: float) -> float:
	var x := n.global_transform.affine_inverse()
	var b := (n.get_child(n.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb().grow(0.12)
	var c := x * p.chest.global_position
	var far := maxf(n.global_position.distance_to(p.chest.global_position) - b.size.length() * 0.25, c.distance_to(c.clamp(b.position, b.end)))
	if far < bd and ((n.global_position - o).normalized().dot(d) > 0.86 or b.intersects_segment(x * o, x * (o + d * 4.5))):
		return far
	return INF


func use() -> void:
	if p.held:
		p.drop()
	elif p.grip:
		p.let_go()
	elif hud.target and hud.target.mounts.is_empty():
		p.grab(hud.target, hud.target.size)
	elif hud.target:
		p.take_hold(hud.target, _near_point(hud.target.mesh_i))
	elif fix:
		p.take_hold(fix.node, _near_point(fix.mi))


## Griffpunkt: wo der Blick das Teil trifft, sonst sein naechster Punkt.
func _near_point(m: MeshInstance3D) -> Vector3:
	var inv := m.global_transform.affine_inverse()
	var b := m.mesh.get_aabb()
	return m.global_transform * (inv * p.aim_point).clamp(b.position, b.end)


## Magnesiumfackel werfen: der Rueckstoss ist klein, aber da.
func flare(dir: Vector3) -> void:
	Flare.throw_from(level, p.chest.global_position + dir * 0.6, dir, p.vel)
	p._impulse(-dir * 7.0 * 0.25)


## Festigkeit der Befestigungen in N. Frei schwebend schafft der Marder rund 190, mit beiden Hinterpfoten rund 780.
const GRIP := {"batteriekern": 700.0, "navcomputer": 350.0, "tank": 2000.0, "schubduese": 1600.0, "cockpit": 3000.0, "reaktor": 4000.0, "schwerkraftplatte": 900.0, "rosttuer": 1500.0, "dock_kapsel": 6000.0,
	"lampe_lang": 150.0, "grubenlampe": 90.0, "warnlampe": 90.0, "schaltkasten": 400.0, "f_verteiler": 420.0, "lueftung": 350.0, "hakenleiste": 160.0, "k_plakat": 60.0, "k_vorhangfenster": 70.0, "k_gelenklampe": 100.0, "k_nachttisch": 200.0, "k_kabinentuer": 520.0, "k_wandlamellen": 240.0, "k_schreibtisch": 420.0,
	"g_feuerloescher": 120.0, "g_kartenwand": 130.0, "g_deckenleuchte": 150.0, "g_drehhocker": 450.0, "g_leitstuhl": 600.0, "g_wassertank": 650.0, "c_schild": 220.0, "c_lamellen": 380.0, "c_strahler": 260.0, "c_kabelkasten": 700.0, "c_antennenreihe": 560.0, "dock_schaltpult": 680.0, "rohrbuendel": 500.0,
	"s_ueberkopf": 420.0, "s_schalttafel": 380.0, "s_bordlampe": 110.0, "s_staunetz": 260.0, "s_pilotensitz": 700.0, "s_seitenpult": 650.0, "l_zurrschiene": 300.0, "m_werkzeugwand": 280.0, "frachtcontainer": 1800.0, "wr_lukendeckel": 240.0, "wr_blechfetzen_a": 500.0, "wr_blechfetzen_b": 500.0, "wr_blechfetzen_c": 500.0, "wr_kabeltrommel": 420.0}


func strength(n: Node3D) -> float:
	if n is Loot:
		var l := n as Loot
		return float(GRIP.get(l.id, clampf(l.kg * 25.0, 150.0, 3000.0))) * l.mounts.size() / maxi(l.mounts0, 1) * l.hold
	for s in level.cutter.fixed:
		if s.node == n:
			return float(GRIP[n.get_meta("was")]) * s.hold
	return 1e9


## Abreissen: haelt der Zug kurz ueber der Festigkeit an, gibt eine Befestigung nach.
func _rip(dt: float) -> void:
	hud.need = 0.0
	if p.grip == null:
		_over = 0.0
		return
	if not is_instance_valid(p.grip) or (p.grip is Loot and (p.grip as Loot).mounts.is_empty()):
		var free: Loot = p.grip if is_instance_valid(p.grip) else null
		p.let_go()
		if free:
			p.grab(free, free.size)
		return
	hud.need = strength(p.grip)
	_over = _over + dt if p.pull > hud.need else maxf(0.0, _over - dt)
	if _over < 0.12:
		return
	_over = 0.0
	var at := p.grip.global_transform * p.grip_at
	var got: Loot = null
	if p.grip is Loot:
		var l := p.grip as Loot
		var m: Node3D = l.mounts[0]
		for q in l.mounts:
			if q.global_position.distance_to(at) < m.global_position.distance_to(at):
				m = q
		Fx.sparks(m.global_position, p.chest.global_position - at)
		for q: Dictionary in level.brackets.duplicate():
			if q.node == m:
				level.brackets.erase(q)
		l.unmount(m)
		l.value = int(l.value * 0.9) # abgerissen ist nicht ausgebaut
		if l.mounts.is_empty():
			got = l
	else:
		for s in level.cutter.fixed.duplicate():
			if s.node == p.grip and s.task < 0:
				got = await level.cutter.loosen(s, (p.chest.global_position - at).normalized() * 0.4)
				if got:
					got.value = maxi(1, int(got.value * 0.9)) # wie oben
	if got == null:
		return
	Fx.sparks(at, p.chest.global_position - at)
	for c in Cable.all: # Kabel in der Naehe reissen aus ihren Schellen
		for i in c.pts.size():
			if c.pinned[i] and c.pts[i].distance_to(at) < 0.5:
				c.pinned[i] = 0
				c.calm = 0.0
				Fx.sparks(c.pts[i])
	p.let_go()
	p.grab(got, got.size)
	cam.shake = 0.5
	hud.say(got.title + " abgerissen")


## Fest verbautes Teil dicht am Sehstrahl, das sich abreissen laesst.
func _find_fix(o: Vector3, d: Vector3) -> void:
	fix = null
	if hud.target or p.held:
		return
	var end := p.aim_point + d * 0.15
	var bd := 1.7
	var hier := p.chest.global_position
	for s in _nah_fest:
		if s.box.position.distance_squared_to(hier) > 30.0: # Abreissbares ist hoechstens drei Meter gross
			continue
		if not is_instance_valid(s.node) or not GRIP.has(s.node.get_meta("was", "")) or not s.box.grow(0.03).intersects_segment(o, end):
			continue
		var far := s.box.get_center().distance_to(p.chest.global_position) - s.box.get_shortest_axis_size() * 0.5
		if far < bd:
			bd = far
			fix = s


func _process(_dt: float) -> void:
	scanner.update(cam)
	RenderingServer.global_shader_parameter_set("cut_clock", Time.get_ticks_msec() / 1000.0)


func _physics_process(dt: float) -> void:
	_t += 1
	if not bot:
		p.move = Vector3(Input.get_axis("links", "rechts"), Input.get_axis("runter", "hoch"), Input.get_axis("vor", "zurueck"))
		p.sprint = Input.is_action_pressed("sprint")
		p.brake = Input.is_action_pressed("bremse")
		p.relax = Input.is_action_pressed("schlaff") and reitet == null # im Sattel gilt R der Spinne
		cut_down = Maus.rechts() and Maus.modus == Input.MOUSE_MODE_CAPTURED
		p.cutting = cut_down and tool.mode == CutTool.FREE
		turn_axis = Input.get_axis("roll_r", "roll_l")
		if rig or katalog.am or reitet: # die Tasten bewegen jetzt die Klaue oder blaettern im Katalog, der Marder haelt sich am Pult fest
			reach = p.move
			p.move = Vector3.ZERO
			p.sprint = false
			p.brake = true
			cut_down = false
			p.cutting = false
	if rig:
		if not rig.whole() or p.tension < 0.4:
			_leave_rig()
		else:
			rig.steer(cam.global_basis * reach, dt)
			if rig.note != "":
				hud.say(rig.note, 2.0)
				rig.note = ""
	cam.roll = 0.0 if tool.drawing else turn_axis
	_aim()
	tool.step(dt, cut_down, turn_axis, cam.global_position, cam.global_basis)
	if tool.note != "":
		hud.say(tool.note)
		tool.note = ""
	if tool.running:
		_was_cutting = false
	elif p.cutting and p.tension > 0.4:
		if p.beam_on:
			level.cutter.beam(p.beam_from, p.beam_to, _was_cutting and not _snapped and not _was_snapped, p.held, dt)
			if p.beam_hit and is_instance_valid(p.beam_body):
				level.cutter.seam.trace(p.beam_at, p.beam_n, p.beam_body)
			else:
				level.cutter.seam.lift()
		_was_cutting = p.beam_on
		_was_snapped = _snapped
		if p.beam_hit and _t % 4 == 0:
			Fx.sparks(p.beam_at, p.beam_from - p.beam_to)
	else:
		_was_cutting = false
		level.cutter.seam.lift()
	var sp: Array[Vector4] = []
	for q: Array in [[p.chest.global_position, 0.19], [p.pelvis.global_position, 0.17], [p.chest.global_transform * Vector3(0, 0.05, -0.42), 0.13], [p.limbs[0].foot, 0.06], [p.limbs[1].foot, 0.06], [p.limbs[2].foot, 0.07], [p.limbs[3].foot, 0.07]]:
		sp.push_back(Vector4(q[0].x, q[0].y, q[0].z, q[1]))
	for c: Cable in Cable.all.duplicate():
		c.step(dt, sp, p.com)
	_rip(dt)
	if _t % 15 == 0:
		_net()
		Maus.sparen(level)
	hud.outside = level.sight.where == ""
	# Im Schiff richtet sich die Kamera am Schiff aus, draussen nicht
	var up := Vector3.ZERO
	for s in level.ships: # an Bord zaehlt das Oben des Schiffs
		if s.parked and (s.aboard(p.com) or rig == s.arm and rig != null):
			up = s.global_basis.y
	cam.ref_up = up if up != Vector3.ZERO else Vector3.UP if level.ship_box.grow(3.0).has_point(p.com) or Hideout.BOX.has_point(p.com - Hideout.AT) or Hideout.TRACT.grow(3.0).has_point(p.com - Hideout.AT) else Vector3.ZERO


## Vorauswahl fuer das Zielen: nur was in Reichweite ist oder es bis zum naechsten Blick auf die ganze Liste werden kann.
var _nah_lose: Array[Loot] = []
var _nah_fest: Array[Cutter.Solid] = []
var _nah_stand := [Vector3.INF, 0, 0, -99]   ## Ort, Zahl der losen und festen Teile, Tick
const NAH_LUFT := 3.0                        ## so weit kommt etwas in einer Sechstelsekunde bei 18 m/s


func _naehe(alles := false) -> void:
	var hier := p.chest.global_position
	var fest := level.cutter.fixed
	if not alles and _t - int(_nah_stand[3]) < 10 and _nah_stand[1] == Loot.all.size() and _nah_stand[2] == fest.size() and hier.distance_squared_to(_nah_stand[0]) < 1.0:
		return
	_nah_stand = [hier, Loot.all.size(), fest.size(), _t if not alles else -99]
	_nah_lose = Loot.all.filter(func(l: Loot) -> bool: return alles or l.global_position.distance_to(hier) < 1.7 + l.size + NAH_LUFT)
	_nah_fest = fest.filter(func(s: Cutter.Solid) -> bool: return alles or s.box.position.distance_squared_to(hier) < 75.0) # 5,5 m aus _find_fix und die Luft


func _loses_im_blick(o: Vector3, d: Vector3, wahl: Array[Loot]) -> Loot:
	var best: Loot = null
	var bs := 0.32
	var hier := p.chest.global_position
	for l: Variant in wahl:
		if not is_instance_valid(l) or not l.is_inside_tree() or l == p.held:
			continue
		var at: Vector3 = l.global_position
		var r := at - o
		var along := r.dot(d)
		var weit: float = l.size
		if along < 0.2 or at.distance_to(hier) > 1.7 + weit:
			continue
		var off := (r - d * along).length() - weit * 0.75
		if off < bs:
			bs = off
			best = l
	return best


func _aim() -> void:
	_naehe()
	var o := cam.global_position
	var d := -cam.global_basis.z
	var ohne: Array[RID] = [p.chest.get_rid(), p.pelvis.get_rid()]
	if p.held:
		ohne.push_back(p.held.get_rid())
	var h := Strahlform.strahl(get_world_3d().direct_space_state, o + d * 0.4, o + d * 7.0, ohne)
	p.aim_point = h.position if not h.is_empty() else o + d * 7.0
	_last_dir = cam.nach * _last_dir # was die Kamera selbst nachdreht, ist keine Bewegung der Hand
	_ansatz = cam.nach * _ansatz if p.cutting and not tool.running else Vector3.ZERO
	cam.nach = Basis.IDENTITY
	if p.cutting:
		# Zielhilfe nur beim Ansetzen. Wer den Strahl zieht, schneidet bis zum Loslassen genau dort, wohin er zieht.
		if _ansatz == Vector3.ZERO:
			_ansatz = d
			_zug = false
		_zug = _zug or d.angle_to(_ansatz) > 0.035
		_still = _still + 1.0 if d.angle_to(_last_dir) < 0.012 else 0.0
		var at := _cut_help(o, d, p.aim_point) if _still > 4.0 and not _zug and not tool.running else p.aim_point
		_snapped = at != p.aim_point
		p.aim_point = at
	_last_dir = d
	var best := _loses_im_blick(o, d, _nah_lose)
	if not h.is_empty() and h.collider is Loot and (h.position as Vector3).distance_to(p.chest.global_position) < 2.3:
		best = h.collider
	hud.target = best
	if _t % 6 == 0:
		_find_desk(o, d)
	if _t % 3 == 0:
		_find_fix(o, d)
		hud.fix = "" if fix == null else Cutter._name(fix.node.get_meta("was")).trim_suffix(" (Teil)")
		hud.fix_need = strength(fix.node) if fix else 0.0
	if ort == "eigner" and _t % 60 == 0:
		_eigen_fliegt()
	_story(best)
	view.look_at_point = best.global_position if best and p.held == null else o + d * 9.0
	if _marked != best:
		if is_instance_valid(_marked):
			_mark(_marked, false)
		_marked = best
		if best:
			_mark(best, true)


## Zielhilfe: liegt eine Halterung dicht am Sehstrahl, zielt der Schneider genau darauf.
func _cut_help(o: Vector3, d: Vector3, at: Vector3) -> Vector3:
	var end := o + d * minf(o.distance_to(at) + 0.3, 7.0)
	var bs := 0.16
	var out := at
	for q: Dictionary in level.brackets:
		var n: Vector3 = (q.node as Node3D).global_position
		if n.distance_to(p.chest.global_position) > 3.0:
			continue
		var off := Geometry3D.get_closest_point_to_segment(n, o, end).distance_to(n)
		if off < bs:
			bs = off
			out = n
	return out


## Lose Teile leuchten am Rand, bei befestigten leuchten die Halterungen.
func _mark(l: Loot, on: bool) -> void:
	l.mesh_i.material_overlay = overlay if on and l.mounts.is_empty() else null
	for m in l.mounts:
		(m as MeshInstance3D).material_overlay = overlay_cut if on else null


## Hinweise: Rosttuer als Tutorial, Hinterlassenschaften beim Anfassen.
var _told := {}


func _story(best: Loot) -> void:
	var l: Loot = p.held as Loot if p.held else best
	if best and best.id == "rosttuer" and not best.piece:
		if best.mounts.size() == 3 and not _told.has("t1"):
			_told["t1"] = true
			hud.say("Zugerostet. Links sitzen drei Scharniere: %s halten und den Strahl darüberziehen." % ("Schneiden" if Maus.touch else "rechte Maustaste"), 9.0)
		elif best.mounts.size() < 3 and best.mounts.size() > 0 and not _told.has("t2"):
			_told["t2"] = true
			hud.say("Das hält sie nicht mehr lange.", 4.0)
		elif best.mounts.is_empty() and not _told.has("t3"):
			_told["t3"] = true
			hud.say("Die Tür ist lose. Greif sie, zieh sie heraus oder drück dich vorbei.", 7.0)
	if p.held and l and l.note != "" and not hud.found.has(l.id):
		hud.found[l.id] = true


## Das Bergenetz nimmt alles, zahlt aber nur einen Teil des Werts (KONZEPT_HANDEL.md).
const NETZ_ZAHLT := 0.5


func netzpreis(l: Loot) -> int:
	return ceili(l.value * NETZ_ZAHLT)


func _net() -> void:
	if level is Neubau: # hier steht kein Bergenetz, sein Kasten laege unsichtbar mitten im Schiff
		return
	for l: Loot in Loot.all.duplicate():
		if l == p.held or l.freeze or not Level.NET.has_point(l.global_position):
			continue
		if l == rucksack.beutel or l.id == "h_turnbeutel": # sein Inhalt wird verkauft, er selbst nicht
			continue
		if l.note != "": # Erinnerungsstuecke sind kein Schrott
			if not l.has_meta("abgelehnt"):
				l.set_meta("abgelehnt", true)
				hud.say("Erinnerungsstücke kauft das Netz nicht", 3.0)
			continue
		if l.is_module and Hud.NEEDS.has(l.id) and l.share >= 0.75 and (not hud.done.has(l.id) or l.has_meta("behalten")):
			if not hud.done.has(l.id): # das erste behaelt man, jedes weitere wird verkauft
				hud.done[l.id] = true
				l.set_meta("behalten", true)
				hud.say(l.title + " bleibt für dein Schiff")
				if hud.done.size() == Hud.NEEDS.size():
					hud.say("Alle Teile da. Dein Schiff schwebt nahe der Anselm Frey: hineinfliegen, B drücken und sie einsetzen.", 8.0)
		elif not l.has_meta("sold"):
			l.set_meta("sold", true)
			hud.credits += netzpreis(l)
			hud.say("%s: +%d Cr" % [l.title, netzpreis(l)], 2.0)
			var tw := l.create_tween()
			tw.tween_property(l.mesh_i, "scale", Vector3.ONE * 0.01, 0.35)
			tw.tween_callback(l.queue_free)

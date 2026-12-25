extends "res://main.gd"
## Orbit mit Uhrwerk. Im Spiel mit F4 oder F2 erreichbar, allein: godot --path . res://proto/orbit.tscn
## K schickt das naechste Schiff auf Rammkurs (nur zum Testen), F4 fuehrt zurueck zum Schiff, F2 zum naechsten Ort.

const Feld := preload("res://proto/feld.gd")
const Marder := preload("res://proto/marder.gd")
var _basis_alt := Basis.IDENTITY
var _schiff_alt: Node3D = null
var _anzeige: Label
var _warn := 0.0
var karte: CanvasLayer        ## Sternenkarte, Taste M


func _ready() -> void:
	ort = "orbit" # auch wenn die Szene allein gestartet wurde
	_keys()
	_environment()
	add_child(Fx.new())
	for q in OS.get_cmdline_user_args(): # ort=6 beginnt gleich dort
		if q.begins_with("ort="):
			Feld.ort = clampi(int(q.trim_prefix("ort=")), 0, Feld.System.ORTE.size() - 1)
	level = Feld.new()
	add_child(level)
	var himmel := preload("res://proto/himmel.gd").new()
	himmel.feld = level
	himmel.env = env
	himmel.sonne = level._sun
	level.himmel = himmel
	add_child(himmel)
	var a: Node3D = level.koerper[0]
	p = Marder.new()
	p.ruempfe = level.koerper
	add_child(p)
	level.player = p
	if a.innen == Vector3.ZERO: # nicht ueberall steht etwas Begehbares in der Mitte: dann beginnt es im ersten Schiff
		a = level.koerper.filter(func(r: Node3D) -> bool: return r.innen != Vector3.ZERO)[0]
	var at: Vector3 = a.global_transform * Vector3(0.9, 0, a.innen.z * 0.5)
	p.teleport(at, a.global_basis * Basis(Vector3.UP, -PI * 0.5), a.tempo(at))
	cam = CameraRig.new()
	cam.p = p
	cam.rot = a.global_basis * Basis(Vector3.UP, -PI * 0.5)
	add_child(cam)
	view = PlayerView.new()
	view.p = p
	add_child(view)
	tool = preload("res://proto/werkzeug.gd").new()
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
	hud.netz = level.netz
	_stand_laden()
	hud.help = false
	ui.add_child(hud)
	katalog = preload("res://proto/katalog_feld.gd").new()
	katalog.haupt = self
	add_child(katalog)
	karte = preload("res://proto/karte.gd").new()
	karte.haupt = self
	add_child(karte)
	level.angekommen.connect(func(nr: int) -> void: hud.say(level.System.ORTE[nr].name, 5.0))
	_anzeige = Label.new()
	_anzeige.position = Vector2(24, 24)
	_anzeige.add_theme_font_size_override("font_size", 16)
	ui.add_child(_anzeige)
	overlay = ShaderMaterial.new()
	overlay.shader = load("res://kit/mark.gdshader")
	overlay_cut = overlay.duplicate()
	p.stepped.connect(func(w: Vector3, n: Vector3, f: float) -> void:
		if f > 1.2:
			Fx.dust(w, n))
	p.impact.connect(func(s: float, _w: Vector3) -> void: cam.shake = minf(1.0, s * 0.18))
	for r in level.koerper:
		r.stoss.connect(_krach.bind(r))
	if not bot and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.say("%s. M: Sternenkarte. F4: zurück. K: Rammkurs zum Testen. F1: Hilfe" % level.System.ORTE[level.ort].name, 8.0)


func _krach(stufe: int, _tempo: float, _wo: Vector3, r: Node3D) -> void:
	if p.schiff == r:
		cam.shake = [0.35, 0.7, 1.0][stufe]
		hud.say(["Rempler", "Zusammenstoß", "Schwerer Zusammenstoß"][stufe] + " mit einem anderen Schiff", 3.0)


func _unhandled_input(e: InputEvent) -> void:
	if not bot and e is InputEventKey and e.pressed and not e.echo:
		if (e as InputEventKey).keycode == KEY_K:
			hud.say(rammkurs(1.4), 4.0)
			return
	super(e)


## Das naechste freie Schiff rammt das, an dem der Marder ist.
func rammkurs(eile: float) -> String:
	if p.schiff == null or p.schiff.bahn.fest:
		return "Erst auf ein fliegendes Schiff springen. Die Mitte wird nie gerammt."
	var best: RefCounted = null
	for s in level.uhr.schiffe:
		if s != p.schiff.bahn and not s.fest and s.masse > 10.0:
			if best == null or s.lage.origin.distance_to(p.com) < best.lage.origin.distance_to(p.com):
				best = s
	level.uhr.kurs(best, p.schiff.bahn, eile)
	return best.name + " hält auf dich zu. Such dir ein Loch."


func _net() -> void:
	pass


func flare(dir: Vector3) -> void:
	Flare.throw_from(level, p.chest.global_position + dir * 0.6, dir, p.vel + p.bezug)
	p._impulse(-dir * 7.0 * 0.25)


func _physics_process(dt: float) -> void:
	# Die Kamera dreht mit dem Rumpf mit, an dem der Marder ist
	if p.schiff and p.schiff == _schiff_alt:
		cam.rot = (p.schiff.global_basis * _basis_alt.inverse() * cam.rot).orthonormalized()
	_schiff_alt = p.schiff
	if p.schiff:
		_basis_alt = p.schiff.global_basis
	super(dt)
	if level.reise.size(): # unterwegs bebt es leise, am staerksten bei Schub
		var t: float = level.reise.t
		var schub := maxf(1.0 - absf(t - 3.0) / 3.5, 1.0 - absf(t - level.ABFLUG - level.FLUG - 2.5) / 3.5)
		cam.shake = maxf(cam.shake, 0.08 + 0.35 * clampf(schub, 0.0, 1.0))
	# Oben ist an Bord das Oben des Schiffs, auf einem Mond zeigt es vom Mittelpunkt weg
	cam.ref_up = p.schiff.global_basis.y if p.schiff and p.schiff.drin(p.com) else (-p.schwere.normalized() if p.schwere.length() > 0.08 else Vector3.ZERO)
	_melden(dt)


## Wer ist in der Naehe, wohin muss man springen, und kommt gleich etwas?
func _melden(dt: float) -> void:
	hud.places = []
	if level.reise.size():
		var o: Dictionary = level.System.ORTE[level.reise.ziel]
		_anzeige.text = "Unterwegs: %s\n%d m/s" % [o.name, roundi(level.reise.tempo * 40.0)]
		return
	var z := "Düse %d %%" % roundi(p.gas * 100.0)
	if p.schiff:
		z += "\nHier: " + p.schiff.titel
	if p.schwere != Vector3.ZERO:
		z += "\nAnziehung %.2f m/s²" % p.schwere.length()
	var nah := []
	for r in level.koerper:
		if r != p.schiff:
			nah.push_back([r.luecke(p.com), r])
	nah.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var blick := -cam.global_basis.z
	var ziel: Node3D = null
	var bw := 0.8
	for q: Array in nah.slice(0, 3):
		var r: Node3D = q[1]
		z += "\n%s, %d m" % [r.titel, roundi(q[0])]
		hud.places.push_back([r.titel, r.global_position, 9.0])
		var c := (r.global_position - p.com).normalized().dot(blick)
		if q[0] < 22.0 and c > bw:
			bw = c
			ziel = r
	if ziel and not p.schiff == ziel: # Vorhaltepunkt fuer einen Sprung mit normalem Tempo
		var weg: Vector3 = ziel.global_position - p.com
		var gegen: Vector3 = ziel.v - p.bezug
		var t := weg.length() / 3.6
		for k in 3:
			t = (weg + gegen * t).length() / 3.6
		hud.places.push_back(["Hierhin springen", ziel.global_position + gegen * t, 2.0])
	_anzeige.text = z
	_warn = maxf(0.0, _warn - dt)
	if p.schiff == null or _warn > 0.0:
		return
	for s in level.uhr.schiffe:
		if s != p.schiff.bahn and not s.fest and s.lage.origin.distance_to(p.schiff.global_position) < 25.0:
			var q: Array = level.uhr.luecke(p.schiff.bahn, s)
			var v: float = (p.schiff.v - s.v).dot(q[1])
			if v > 0.25 and q[0] / v < 7.0 and q[0] > 0.0:
				_warn = 12.0
				hud.say("%s kommt gleich an. Such dir ein Loch!" % s.name, 4.0)
				cam.shake = maxf(cam.shake, 0.25)
				return

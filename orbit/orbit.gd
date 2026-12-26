extends "res://main.gd"
## Orbit mit Uhrwerk. Im Spiel mit F4 oder F2 erreichbar, allein: godot --path . res://orbit/orbit.tscn
## K schickt das naechste Schiff auf Rammkurs (nur zum Testen), F4 fuehrt zurueck zum Schiff, F2 zum naechsten Ort.

const Feld := preload("res://orbit/feld.gd")
const Marder := preload("res://orbit/marder.gd")
var _basis_alt := Basis.IDENTITY
var _schiff_alt: Node3D = null
var _anzeige: Label
var _warn := 0.0
var _eigenes: Node3D = null
var karte: CanvasLayer        ## Sternenkarte, Taste M


func _ready() -> void:
	var von := _davor if ort == "orbit" else "" # leer: die Szene laeuft allein
	ort = "orbit" # auch wenn die Szene allein gestartet wurde
	_keys()
	_environment()
	add_child(Fx.new())
	if _stand.has("orbit"): # was der Orbit sich merkt, liegt beim uebrigen Stand
		Feld.ort = _stand.orbit.ort
		Feld.fort = _stand.orbit.fort
		Feld.fracht = _stand.orbit.fracht
		Feld.Anlagen.stand = _stand.orbit.anlagen
		Feld.mein = _stand.orbit.get("mein", "")
	Feld.flug = _stand.flug or "flug" in OS.get_cmdline_user_args() # flug: zum Ansehen
	var wo: int = Feld.System.wo(von, Feld.flug)
	if wo >= 0: # man kommt dort heraus, wo man von Bord gegangen ist
		Feld.ort = wo
	for q in OS.get_cmdline_user_args(): # ort=6 beginnt gleich dort
		if q.begins_with("ort="):
			Feld.ort = clampi(int(q.trim_prefix("ort=")), 0, Feld.System.ORTE.size() - 1)
	level = Feld.new()
	add_child(level)
	var himmel := preload("res://orbit/himmel.gd").new()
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
	var aus: Array = level.koerper.filter(func(r: Node3D) -> bool: return von != "" and r.bord == von)
	if aus.size():
		a = aus[0]
	elif level.eigen:
		a = level.eigen
	elif a.innen == Vector3.ZERO: # nicht ueberall steht etwas Begehbares in der Mitte: dann beginnt es im ersten Schiff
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
	tool = preload("res://orbit/werkzeug.gd").new()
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
	katalog = preload("res://orbit/katalog_feld.gd").new()
	katalog.haupt = self
	add_child(katalog)
	karte = preload("res://orbit/karte.gd").new()
	karte.haupt = self
	add_child(karte)
	rucksack = preload("res://orbit/beutel.gd").new()
	rucksack.haupt = self
	add_child(rucksack)
	_eigenes = _lager(a)
	level.auslagern(_eigenes)
	if rucksack.gepaeck.is_empty() and level.has_mesh("h_turnbeutel"): # im ersten Schiff haengt einer, falls man noch keinen hat
		var l := Loot.make("h_turnbeutel", "Turnbeutel", 0.4, 4)
		l.position = a.global_transform * Vector3(-0.6, 0.2, a.innen.z * 0.5)
		level.add_child(l)
		l.linear_velocity = a.tempo(l.global_position)
	p.released.connect(func(l: RigidBody3D) -> void: l.set_meta("gelegt", Engine.get_physics_frames()))
	level.netz.gemeldet.connect(func(t: String) -> void: hud.say(t, 5.0))
	level.angekommen.connect(func(nr: int) -> void: hud.say(level.System.ORTE[nr].name + (". " + level.anlage.PLAN[level.anlage.art].auftrag if level.anlage else ""), 9.0))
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
	hud.say("%s. Flieg in ein Schiff und drück B, um an Bord zu gehen. M: Sternenkarte. F1: Hilfe" % level.System.ORTE[level.ort].name, 8.0)


## Wo die Ladung liegt: im eigenen Schiff, sonst in dem, das man zuletzt benutzt hat, sonst im Startschiff.
func _lager(a: Node3D) -> Node3D:
	if level.eigen:
		return level.eigen
	var mit: Array = level.koerper.filter(func(r: Node3D) -> bool: return r.korb.size.x > 0.0)
	var alt: Array = mit.filter(func(r: Node3D) -> bool: return r.titel == Feld.mein)
	return alt[0] if alt.size() else a if a.korb.size.x > 0.0 else mit[0]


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


## Der Bergekorb im Heck der Schiffe nimmt an wie das Bergenetz am Wrack: halber Wert, Schiffsteile werden behalten.
func _net() -> void:
	for r: Node3D in level.koerper:
		if not r.nah or r.korb.size.x == 0.0:
			continue
		for l: Loot in Loot.all.duplicate():
			# nur was man selbst hineinlegt: Ladung, die beim Rempeln hineintreibt, ist nicht verkauft
			if Engine.get_physics_frames() - int(l.get_meta("gelegt", -9999)) > 900 and l != rucksack.beutel:
				continue
			if l == p.held or l.freeze or l.has_meta("sold") or l.has_meta("behalten") or not r.im_korb(l.global_position):
				continue
			if l == rucksack.beutel:
				_beutel_verkaufen()
			elif l.id == "h_turnbeutel":
				continue
			elif l.note != "":
				if not l.has_meta("abgelehnt"):
					l.set_meta("abgelehnt", true)
					hud.say("Erinnerungsstücke kauft der Korb nicht", 3.0)
			elif l.is_module and Hud.NEEDS.has(l.id) and l.share >= 0.75 and not hud.done.has(l.id):
				hud.done[l.id] = true
				l.set_meta("behalten", true)
				hud.say(l.title + " bleibt für dein Schiff")
			else:
				l.set_meta("sold", true)
				hud.credits += netzpreis(l)
				hud.say("%s: +%d Cr" % [l.title, netzpreis(l)], 2.0)
				var tw := l.create_tween()
				tw.tween_property(l.mesh_i, "scale", Vector3.ONE * 0.01, 0.35)
				tw.tween_callback(l.queue_free)


func _beutel_verkaufen() -> void:
	var summe := [0]
	rucksack.leeren(func(l: Loot) -> bool:
		if l.note != "" or Netz.FLICKT.has(l.id) or Hud.NEEDS.has(l.id):
			return false
		summe[0] += netzpreis(l)
		return true)
	if summe[0]:
		hud.credits += summe[0]
		hud.say("Aus dem Beutel verkauft: +%d Cr" % summe[0], 4.0)


## Das Schiff, dessen Ladung einem gehoert: das selbst gebaute, ohne eines das, in dem man zuletzt war.
func eigenes() -> Node3D:
	if Feld.flug:
		return level.eigen if is_instance_valid(level.eigen) else null
	if p.schiff and p.schiff.korb.size.x > 0.0 and not p.schiff.bahn.fest and p.schiff.drin(p.com):
		_eigenes = p.schiff
	return _eigenes if is_instance_valid(_eigenes) else null


## B: im Wrack, im eigenen Schiff und in jedem Schiff mit Schild an Bord gehen, an einer Anlage nachsehen, was fehlt.
func operate() -> void:
	if p.schiff and p.schiff.bord != "" and p.schiff.drin(p.com):
		if level.reise.size():
			hud.say("Erst ankommen, dann an Bord gehen", 3.0)
			return
		wechseln(p.schiff.bord)
		return
	if desk.has("geraet") and level.anlage and level.netz.geraete.has((desk.geraet as Netz.Geraet).name) and not (p.held is Loot):
		var g: Netz.Geraet = desk.geraet
		hud.say("%s %s" % [g.titel, "läuft" if g.laeuft else "steht: " + ("Batteriekern davorhalten und loslassen" if g.grund == "Fach leer" else g.grund)], 4.0)
		return
	super()


func wechseln(ziel: String) -> void:
	var mein := eigenes()
	if mein:
		Feld.mein = mein.titel
	level.einlagern(mein)
	level.abschied(mein)
	_stand.orbit = {"ort": Feld.ort, "fort": Feld.fort, "fracht": Feld.fracht, "anlagen": Feld.Anlagen.stand, "mein": Feld.mein}
	super(ziel)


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
	eigenes()
	if p.schiff and p.schiff.bord != "":
		z += "\nB: an Bord gehen" if p.schiff.drin(p.com) else "\nHinein durch die Luke"
	if level.anlage:
		for q: Array in level.anlage.zeilen():
			z += "\n%s %s" % ["●" if q[1] else "○", q[0]]
	if p.schwere != Vector3.ZERO:
		z += "\nAnziehung %.2f m/s²" % p.schwere.length()
	var nah := []
	for r in level.koerper:
		if r != p.schiff:
			nah.push_back([r.luecke(p.com), r])
	nah.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for q: Array in nah.slice(3): # was man betreten kann, sieht man von ueberall
		if q[1].bord != "":
			hud.places.push_back([q[1].titel, q[1].global_position, 9.0])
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

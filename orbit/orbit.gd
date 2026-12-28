extends "res://main.gd"
## Orbit mit Uhrwerk. Hier beginnt das Spiel, im Hangar der Anselm Frey. Von anderen Schiffen fuehrt orbit/ausgang.gd zurueck.
## K schickt das naechste Schiff auf Rammkurs (nur zum Testen), F2 springt zum naechsten Ort.

const Feld := preload("res://orbit/feld.gd")
const Marder := preload("res://orbit/marder.gd")
static var _t0 := true          ## erster Start: ort=NAME auf der Befehlszeile gilt nur einmal
static var _reise := false      ## man ist gerade mit einem Schiff angekommen
var _basis_alt := Basis.IDENTITY
var _schiff_alt: Node3D = null
var _anzeige: Label
var _warn := 0.0
var _eigenes: Node3D = null
var karte: CanvasLayer        ## Sternenkarte, Taste M


func _ready() -> void:
	if Speicher.tor(self):
		return
	var von := _davor if ort == "orbit" else "" # leer: Spielbeginn im Wrack
	for q in OS.get_cmdline_user_args():
		if q.begins_with("ort=") and ORTE.has(q.trim_prefix("ort=")) and _t0:
			_t0 = false
			ort = q.trim_prefix("ort=")
			for f: Callable in [set_process, set_physics_process, set_process_unhandled_input]:
				f.call(false)
			get_tree().change_scene_to_file.call_deferred("res://main.tscn")
			return
	var erst := _t0
	_t0 = false
	_keys()
	_environment()
	add_child(Fx.new())
	if _stand.has("orbit"): # was der Orbit sich merkt, liegt beim uebrigen Stand
		Feld.ort = _stand.orbit.ort
		Feld.fort = _stand.orbit.fort
		Feld.fracht = _stand.orbit.fracht
		Feld.Anlagen.stand = _stand.orbit.anlagen
		Feld.mein = _stand.orbit.get("mein", "")
		Feld.mit = _stand.orbit.get("mit", "")
	Feld.Sprung.stand = _stand.get("orbit", {}).get("sprung", Feld.Sprung.neuer_stand())
	Feld.flug = _stand.flug or "flug" in OS.get_cmdline_user_args() # flug: zum Ansehen
	var wo: int = Feld.System.wo(von, Feld.flug)
	if wo >= 0 and not _reise: # man kommt dort heraus, wo man von Bord gegangen ist
		Feld.ort = wo
	for q in OS.get_cmdline_user_args(): # ort=6 beginnt gleich dort
		if erst and q.begins_with("ort=") and q.trim_prefix("ort=").is_valid_int():
			Feld.ort = clampi(int(q.trim_prefix("ort=")), 0, Feld.System.ORTE.size() - 1)
	level = Feld.new()
	ort = "wrack" if Feld.ort == 0 else "orbit" # am Ringplaneten ist man im Wrack oder daneben: Beute, Papiere und Bilder wie dort
	level.nach_wrack = _ort_laden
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
	p.feld = level
	add_child(p)
	level.player = p
	var aus: Array = level.koerper.filter(func(r: Node3D) -> bool: return von != "" and r.bord == von)
	if _reise: # im Schiff, mit dem man geflogen ist
		a = level.koerper[-1] if Feld.mit != "" and not (level.eigen and _reise_eigen) else level.eigen
	elif aus.size():
		a = aus[0]
	elif level.anselm:
		a = level.anselm
	elif level.eigen:
		a = level.eigen
	elif a.innen == Vector3.ZERO: # nicht ueberall steht etwas Begehbares in der Mitte: dann beginnt es im ersten Schiff
		a = level.koerper.filter(func(r: Node3D) -> bool: return r.innen != Vector3.ZERO)[0]
	_reise = false
	var bei: Node3D = null # bei=zug: zum Testen gleich neben diesem Wrack beginnen, einmal je Programmstart
	for q in OS.get_cmdline_user_args():
		if q.begins_with("bei=") and not _bei:
			var da: Array = level.koerper.filter(func(x: Node3D) -> bool: return x.art == "wrack:" + q.trim_prefix("bei="))
			bei = da[0] if da.size() else null
	_bei = true
	var at: Vector3 = a.global_transform * Vector3(0.9, 0, a.innen.z * 0.5)
	if bei:
		at = bei.global_transform * Vector3(0, bei.halb.y + 1.5, 0)
		p.teleport(at, bei.global_basis, bei.tempo(at))
	elif a == level.anselm:
		p.teleport(Vector3(1.0, 0.2, 3.0), Basis.IDENTITY, Vector3(0, 0, -0.5))
	else:
		p.teleport(at, a.global_basis * Basis(Vector3.UP, -PI * 0.5), a.tempo(at))
	cam = CameraRig.new()
	cam.p = p
	cam.rot = Basis.IDENTITY if a == level.anselm else a.global_basis * Basis(Vector3.UP, -PI * 0.5)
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
	hud.ships = level.ships
	_stand_laden()
	hud.help = false
	ui.add_child(hud)
	_debugmenue()
	katalog = (preload("res://katalog.gd") if level.anselm else preload("res://orbit/katalog_feld.gd")).new()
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
	if level.anselm == null and rucksack.gepaeck.is_empty() and level.has_mesh("h_turnbeutel"): # im ersten Schiff haengt einer, falls man noch keinen hat
		var l := Loot.make("h_turnbeutel", "Turnbeutel", 0.4, 4)
		l.position = a.global_transform * Vector3(-0.6, 0.2, a.innen.z * 0.5)
		level.add_child(l)
		l.linear_velocity = a.tempo(l.global_position)
	p.released.connect(func(l: RigidBody3D) -> void:
		l.set_meta("gelegt", Engine.get_physics_frames())
		if level.sprung:
			level.sprung.losgelassen(l))
	if level.sprung:
		level.sprung.gemeldet.connect(func(t: String) -> void: hud.say(t, 5.0))
	if level.netz is Stellwerk: # Zentralcomputer des Wracks
		zentrale = preload("res://zentrale.gd").new()
		zentrale.haupt = self
		level.add_child(zentrale)
	level.cable_cut.connect(func(w: Vector3) -> void: Fx.sparks(w, Vector3.UP))
	level.module_loose.connect(func(l: Loot) -> void: hud.say(l.title + " ist frei"))
	level.cutter.split.connect(func(t: String, broken: bool) -> void:
		if broken and Hud.NEEDS.values().any(func(n: String) -> bool: return t.contains(n)):
			hud.say(t + " ist zerschnitten und fällt aus"))
	level.uebersetzen.connect(_uebersetzen)
	level.netz.gemeldet.connect(func(t: String) -> void: hud.say(t, 5.0))
	level.angekommen.connect(func(nr: int) -> void: hud.say(level.System.ORTE[nr].name + (". " + level.anlage.PLAN[level.anlage.art].auftrag if level.anlage else ""), 9.0))
	level.bergung.geborgen.connect(func(was: String, cr: int, anteil: float) -> void:
		hud.credits += cr
		hud.say("%s verkauft: +%d Cr%s" % [was, cr, " (%d %% heil)" % roundi(anteil * 100.0) if anteil < 0.95 else ""], 5.0))
	_anzeige = Label.new()
	_anzeige.position = Vector2(24, 24)
	_anzeige.add_theme_font_size_override("font_size", 16)
	ui.add_child(_anzeige)
	overlay = ShaderMaterial.new()
	overlay.shader = load("res://kit/mark.gdshader")
	overlay_cut = overlay.duplicate()
	overlay_cut.set_shader_parameter("tint", Vector3(1.0, 0.45, 0.1))
	overlay_cut.set_shader_parameter("gain", 1.6)
	overlay_cut.set_shader_parameter("base", 0.35)
	p.stepped.connect(func(w: Vector3, n: Vector3, f: float) -> void:
		if f > 1.2:
			Fx.dust(w, n))
	p.impact.connect(func(s: float, _w: Vector3) -> void: cam.shake = minf(1.0, s * 0.18))
	for r in level.koerper:
		r.stoss.connect(_krach.bind(r))
	if not bot and DisplayServer.get_name() != "headless":
		Maus.modus = Input.MOUSE_MODE_CAPTURED
	hud.say("Wrack der Anselm Frey. Bring brauchbare Teile ins orange Bergenetz." if a == level.anselm else "%s. B im Schiff: an Bord. M: Sternenkarte" % level.System.ORTE[level.ort].name, 8.0)


## Wo die Ladung liegt: im eigenen Schiff, sonst in dem, das man zuletzt benutzt hat, sonst im Startschiff.
func _lager(a: Node3D) -> Node3D:
	if level.eigen:
		return level.eigen
	var mit: Array = level.koerper.filter(func(r: Node3D) -> bool: return r.korb.size.x > 0.0)
	if Feld.mit != "":
		return level.koerper[-1]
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
	var hier: Vector3 = level.uhr.welt.affine_inverse() * p.com
	var best: RefCounted = null
	for s in level.uhr.schiffe:
		if s != p.schiff.bahn and not s.fest and s.masse > 10.0:
			if best == null or s.lage.origin.distance_to(hier) < best.lage.origin.distance_to(hier):
				best = s
	level.uhr.kurs(best, p.schiff.bahn, eile)
	return best.name + " hält auf dich zu. Such dir ein Loch."


## Der Bergekorb im Heck der Schiffe nimmt an wie das Bergenetz am Wrack: halber Wert, Schiffsteile werden behalten.
func _net() -> void:
	if level.anselm:
		super()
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
	if level.sprung:
		var blick := -cam.global_basis.z
		if level.sprung.bedienen(p.com, blick):
			return
		if level.sprung.kursrechner(p.com, blick):
			karte.auf()
			return
	if p.schiff and p.schiff.bord != "" and p.schiff.drin(p.com):
		if level.reise.size():
			hud.say("Erst ankommen, dann an Bord gehen", 3.0)
			return
		wechseln(p.schiff.bord)
		return
	var boje: String = level.bergung.boje(p.com, -cam.global_basis.z)
	if boje != "":
		hud.say(boje, 4.0)
		return
	if desk.has("geraet") and level.anlage and level.netz.geraete.has((desk.geraet as Netz.Geraet).name) and not (p.held is Loot):
		var g: Netz.Geraet = desk.geraet
		hud.say("%s %s" % [g.titel, "läuft" if g.laeuft else "steht: " + ("Batteriekern davorhalten und loslassen" if g.grund == "Fach leer" else g.grund)], 4.0)
		return
	super()


## Nur das Wrack merkt sich Beute und Schnitte wie die Orte in main.tscn, die Schiffe auf den Ringen fuehren feld.gd fort.
func _beute_zaehlt() -> bool:
	return level.anselm != null or ort == "wrack"


func wechseln(ziel: String) -> void:
	if ziel == "orbit": # hier ist man schon draussen
		hud.say("Du bist schon im Orbit. Flieg hinaus, oder nimm mit M ein Ziel in die Karte", 4.0)
		return
	_verlassen()
	if ziel == "wrack": # F2: zurueck an den Anfang
		_davor = "wrack"
		_stand.geld = hud.credits
		ort = "orbit"
		get_tree().change_scene_to_file("res://orbit/orbit.tscn")
		return
	super(ziel)


## Mit dem Schiff zur Anselm hin oder von ihr weg: Das Wrack ist zu gross, um es unterwegs aufzubauen. Es wird kurz dunkel.
func _uebersetzen(ziel: int) -> void:
	var schwarz := ColorRect.new()
	schwarz.color = Color(0, 0, 0, 0)
	schwarz.set_anchors_preset(Control.PRESET_FULL_RECT)
	var c := CanvasLayer.new()
	c.layer = 20
	c.add_child(schwarz)
	add_child(c)
	cam.shake = 0.6
	var tw := create_tween()
	tw.tween_property(schwarz, "color:a", 0.0 if Feld.Sprung.ankunft else 1.0, 0.1 if Feld.Sprung.ankunft else 2.2)
	tw.tween_callback(func() -> void:
		_reise = true
		_reise_eigen = p.schiff == level.eigen
		_verlassen()
		if ort == "wrack":
			_anbau_merken()
			_beute_merken()
		_stand.orbit.ort = ziel
		_stand.geld = hud.credits
		_davor = "orbit"
		ort = "orbit"
		get_tree().change_scene_to_file("res://orbit/orbit.tscn"))


static var _reise_eigen := false
static var _bei := false


## Fenster zu: alles merken und beim naechsten Start hier weitermachen.
func _bleiben() -> void:
	_verlassen()
	if ort == "wrack":
		_anbau_merken()
		_beute_merken()
	_stand.geld = hud.credits
	_davor = "orbit"
	ort = "orbit"
	get_tree().change_scene_to_file("res://orbit/orbit.tscn")


func _verlassen() -> void:
	var mein := eigenes()
	if level.anselm: # was man aus dem Wrack mitnimmt, liegt dort nicht mehr
		for l: Loot in Loot.all:
			if l.has_meta("beute") and level.koerper.any(func(r: Node3D) -> bool: return r != level.anselm and (r.nah and r.drin(l.global_position) or r.ladung.any(func(q: Array) -> bool: return is_instance_valid(q[0]) and q[0] == l))):
				l.remove_meta("beute")
	if mein:
		Feld.mein = mein.titel
	level.einlagern(mein)
	level.abschied(mein)
	_stand.orbit = {"ort": Feld.ort, "fort": Feld.fort, "fracht": Feld.fracht, "anlagen": Feld.Anlagen.stand, "mein": Feld.mein, "mit": Feld.mit, "sprung": Feld.Sprung.stand}


func flare(dir: Vector3) -> void:
	Flare.throw_from(level, p.chest.global_position + dir * 0.6, dir, p.vel + p.bezug)
	p._impulse(-dir * 7.0 * 0.25)


func _physics_process(dt: float) -> void:
	# Die Kamera dreht mit dem Rumpf mit, an dem der Marder ist
	if p.schiff and p.schiff == _schiff_alt and p.schiff != level.anselm:
		cam.rot = (p.schiff.global_basis * _basis_alt.inverse() * cam.rot).orthonormalized()
	_schiff_alt = p.schiff
	if p.schiff:
		_basis_alt = p.schiff.global_basis
	super(dt)
	var im_wrack: bool = level.anselm != null and p.schiff == level.anselm
	var oben := cam.ref_up
	if level.reise.size(): # unterwegs bebt es leise, am staerksten bei Schub
		var t: float = level.reise.t
		var schub := maxf(1.0 - absf(t - 3.0) / 3.5, 1.0 - absf(t - level.ABFLUG - level.FLUG - 2.5) / 3.5)
		cam.shake = maxf(cam.shake, 0.06 if level.reise.has("sprung") else 0.08 + 0.35 * clampf(schub, 0.0, 1.0))
	# Oben ist an Bord das Oben des Schiffs, auf einem Mond zeigt es vom Mittelpunkt weg
	cam.ref_up = oben if im_wrack else p.schiff.global_basis.y if p.schiff and p.schiff.drin(p.com) else (-p.schwere.normalized() if p.schwere.length() > 0.08 else Vector3.ZERO)
	_melden(dt)


## Wer ist in der Naehe, wohin muss man springen, und kommt gleich etwas?
func _melden(dt: float) -> void:
	hud.places = [["Unterschlupf", Hideout.AT + Vector3(15, 0, 0), 24.0], ["Crewcontainer", Hideout.AT + Vector3(-6, 0, 30), 24.0]] if level.anselm else []
	_anzeige.position = Vector2(196, 12) if Maus.touch else Vector2(24, 24) # links oben sitzen sonst Knoepfe
	if level.reise.size():
		var o: Dictionary = level.System.ORTE[level.reise.ziel]
		_anzeige.text = "Sprung: %s" % o.name if level.reise.has("sprung") else "Unterwegs: %s\n%d m/s" % [o.name, roundi(level.reise.tempo * 40.0)]
		return
	var z := "Düse %d %%" % roundi(p.gas * 100.0)
	if p.schiff:
		z += "\nHier: " + p.schiff.titel
	eigenes()
	if p.schiff and p.schiff.bord != "":
		z += "\nB: an Bord gehen" if p.schiff.drin(p.com) else "\nHinein durch die Luke"
	if level.sprung:
		for q: String in level.sprung.zeilen():
			z += "\n" + q
	if level.anlage:
		for q: Array in level.anlage.zeilen():
			z += "\n%s %s" % ["●" if q[1] else "○", q[0]]
	if level.bergung.griffbereit(p.com):
		z += "\nB: Boje setzen, sie zieht in Blickrichtung"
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
	var bei: Node3D = p.schiff if p.schiff else nah[0][1]
	if bei.beute.size() and bei.luecke(p.com) < 15.0:
		z += "\nZu holen:"
		for q: Array in level.bergung.zeilen(bei):
			z += "\n%s %s" % q
	for q: Array in level.bergung.lose(p.com):
		if q[1] < 40.0:
			hud.places.push_back([level.bergung.WERT[q[0].id][0] + " frei", level.bergung.mitte(q[0]), 3.0])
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
	if p.schiff == null or _warn > 0.0 or p.schiff == level.anselm and level.sight.where != "":
		return
	for s in level.uhr.schiffe:
		if s != p.schiff.bahn and not s.fest and s.szene.origin.distance_to(p.com) < 30.0:
			var q: Array = level.uhr.luecke(p.schiff.bahn, s)
			var v: float = (p.schiff.bahn.v - s.v).dot(q[1])
			if v > 0.25 and q[0] / v < 7.0 and q[0] > 0.0:
				_warn = 12.0
				hud.say("%s kommt gleich an. Such dir ein Loch!" % s.name, 4.0)
				cam.shake = maxf(cam.shake, 0.25)
				return

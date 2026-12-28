extends "res://main.gd"
## Orbit mit Uhrwerk. Hier beginnt das Spiel, im Hangar der Anselm Frey, und hier bleibt man: Das Schiff, bei dem man ist, steht
## echt im Feld (feld.im), alle anderen ziehen in voller Groesse vorbei. Hinausfliegen wechselt nichts. Kommt man an ein anderes
## Schiff heran, wird jenes echt (_heran), und alles steht danach, wo es war. Eine andere Region erreicht nur der Sprungantrieb.
## K schickt das naechste Schiff auf Rammkurs (nur zum Testen), F2 springt zum naechsten Ort.

const Feld := preload("res://orbit/feld.gd")
const Marder := preload("res://orbit/marder.gd")
static var _t0 := true          ## erster Start: ort=NAME auf der Befehlszeile gilt nur einmal
var feld: Feld                 ## das ganze Feld. level ist das Schiff, bei dem man ist, im freien Raum das Feld selbst
var _alt := {}                 ## Uebergang von Schiff zu Schiff: Lage, Tempo und Blick des Marders in der neuen Szene
var _basis_alt := Basis.IDENTITY
var _schiff_alt: Node3D = null
var _anzeige: Label
var bot_bleibt := false       ## Testlauf: kein Uebergang zu einem anderen Schiff
var _warn := 0.0
var _eigenes: Node3D = null
var karte: CanvasLayer        ## Sternenkarte, Taste M


func _ready() -> void:
	if Speicher.tor(self):
		return
	var von := _davor if ort == "orbit" else "" # leer: Spielbeginn im Wrack
	var erst := _t0
	_t0 = false
	for q in OS.get_cmdline_user_args(): # ort=tanker beginnt gleich dort
		if erst and q.begins_with("ort=") and not q.trim_prefix("ort=").is_valid_int():
			ort = q.trim_prefix("ort=")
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
	# Bei welchem Schiff man ist: beim gewaehlten, sonst beim zuletzt besuchten
	var orbit_alt: Dictionary = _stand.get("orbit", {})
	Feld.im = ort if ort != "orbit" else "" if _frei else von if von != "" and von != "orbit" else String(orbit_alt.get("im", "wrack" if Feld.ort == 0 else ""))
	if ort == "wrack" and erst and orbit_alt.has("im"):
		Feld.im = orbit_alt.im
	var wo: int = Feld.System.wo(Feld.im, Feld.flug)
	if wo >= 0:
		Feld.ort = wo
	for q in OS.get_cmdline_user_args(): # ort=6 beginnt gleich dort
		if erst and q.begins_with("ort=") and q.trim_prefix("ort=").is_valid_int():
			Feld.ort = clampi(int(q.trim_prefix("ort=")), 0, Feld.System.ORTE.size() - 1)
			Feld.im = "wrack" if Feld.ort == 0 else ""
	Feld.extra = ""
	if _neben != "":
		var da: int = Feld.System.wo_art(_neben)
		if da >= 0:
			Feld.ort = da
		else:
			Feld.extra = _neben
	if Feld.im == "" and Feld.ort == 0 and not Feld.flug:
		Feld.im = "wrack"
	_frei = false
	feld = Feld.new()
	level = feld
	ort = Feld.im if Feld.im != "" else "orbit" # Beute, Papiere und Bilder wie an diesem Ort
	if Feld.im != "":
		feld.kern = _raeume(Feld.im)
	feld.nach_wrack = func() -> void:
		level = feld.kern
		_beute_alle.clear()
		_ort_laden()
	add_child(feld)
	Feld.weiter_mit = {}
	var himmel := preload("res://orbit/himmel.gd").new()
	himmel.feld = feld
	himmel.env = env
	himmel.sonne = feld._sun
	feld.himmel = himmel
	add_child(himmel)
	feld.verlassen.connect(_wechseln_zu.bind(""))
	feld.angekommen.connect(func(nr: int) -> void: hud.say(feld.System.ORTE[nr].name + (". " + feld.anlage.PLAN[feld.anlage.art].auftrag if feld.anlage else ""), 9.0))
	feld.bergung.geborgen.connect(func(was: String, cr: int, anteil: float) -> void:
		hud.credits += cr
		hud.say("%s verkauft: +%d Cr%s" % [was, cr, " (%d %% heil)" % roundi(anteil * 100.0) if anteil < 0.95 else ""], 5.0))
	_ausstatten()


## Ein Schiff mit allen Raeumen, noch nicht aufgebaut
static func _raeume(name_: String) -> Level:
	if name_ == "wrack":
		return preload("res://orbit/kern_wrack.gd").new()
	var k: Werft = preload("res://orbit/kern_neu.gd").new() if name_.begins_with("neu_") else preload("res://orbit/kern_pruef.gd").new() if _richtlinie(name_) else preload("res://orbit/kern_werft.gd").new()
	k.schiff = name_
	return k


## Marder, Kamera, Werkzeug und Anzeige. Sie entstehen bei jedem Schiff neu, wie frueher an jedem Ort.
func _ausstatten() -> void:
	var a: Node3D = feld.koerper[0]
	p = Marder.new()
	p.ruempfe = feld.koerper
	p.feld = feld
	add_child(p)
	feld.player = p
	level.player = p
	if feld.anselm:
		a = feld.anselm
	elif feld.eigen:
		a = feld.eigen
	elif a.innen == Vector3.ZERO: # nicht ueberall steht etwas Begehbares in der Mitte: dann beginnt es im ersten Schiff
		a = feld.koerper.filter(func(r: Node3D) -> bool: return r.innen != Vector3.ZERO)[0]
	var bei: Node3D = null # bei=zug: zum Testen gleich neben diesem Wrack beginnen, einmal je Programmstart
	for q in OS.get_cmdline_user_args():
		if q.begins_with("bei=") and not _bei:
			var da: Array = feld.koerper.filter(func(x: Node3D) -> bool: return x.art == "wrack:" + q.trim_prefix("bei="))
			bei = da[0] if da.size() else null
	_bei = true
	if _neben != "" and _alt.is_empty():
		var da: Array = feld.koerper.filter(func(x: Node3D) -> bool: return x.art == _neben)
		bei = da[0]
		_neben = ""
	var at: Vector3 = a.global_transform * Vector3(0.9, 0, a.innen.z * 0.5)
	if _alt.size():
		p.teleport(_alt.lage.origin, _alt.lage.basis, _alt.tempo)
	elif bei:
		at = bei.global_transform * (Vector3(0, bei.halb.y + (6.0 if bei.mond.size() else 1.5), 0) if bei.innen == Vector3.ZERO else Vector3(0.9, 0, bei.innen.z * 0.5))
		p.teleport(at, bei.global_basis, bei.tempo(at))
	elif a == feld.anselm and Feld.im != "wrack":
		p.teleport((feld.kern as Werft).start, Basis.IDENTITY, Vector3(0, 0, -0.5))
	elif a == feld.anselm:
		p.teleport(Vector3(1.0, 0.2, 3.0), Basis.IDENTITY, Vector3(0, 0, -0.5))
	else:
		p.teleport(at, a.global_basis * Basis(Vector3.UP, -PI * 0.5), a.tempo(at))
	cam = CameraRig.new()
	cam.p = p
	cam.rot = _alt.blick if _alt.size() else Basis.IDENTITY if a == feld.anselm else a.global_basis * Basis(Vector3.UP, -PI * 0.5)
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
	katalog = (preload("res://katalog.gd") if feld.anselm else preload("res://orbit/katalog_feld.gd")).new()
	katalog.haupt = self
	add_child(katalog)
	karte = preload("res://orbit/karte.gd").new()
	karte.haupt = self
	add_child(karte)
	rucksack = preload("res://orbit/beutel.gd").new()
	rucksack.haupt = self
	add_child(rucksack)
	if _alt.is_empty():
		_eigenes = _lager(a)
		feld.auslagern(_eigenes)
	if _alt.is_empty() and feld.anselm == null and rucksack.gepaeck.is_empty() and level.has_mesh("h_turnbeutel"): # im ersten Schiff haengt einer, falls man noch keinen hat
		var l := Loot.make("h_turnbeutel", "Turnbeutel", 0.4, 4)
		l.position = a.global_transform * Vector3(-0.6, 0.2, a.innen.z * 0.5)
		level.add_child(l)
		l.linear_velocity = a.tempo(l.global_position)
	p.released.connect(func(l: RigidBody3D) -> void:
		l.set_meta("gelegt", Engine.get_physics_frames())
		if feld.sprung:
			feld.sprung.losgelassen(l))
	if feld.sprung and feld.sprung.gemeldet.get_connections().is_empty():
		feld.sprung.gemeldet.connect(func(t: String) -> void: hud.say(t, 5.0))
	if feld.kern is Werft and feld.kern.plan.d.has("laden"):
		laden = preload("res://laden.gd").new()
		laden.haupt = self
		level.add_child(laden)
	if level.netz is Stellwerk: # Zentralcomputer
		zentrale = preload("res://zentrale.gd").new()
		zentrale.haupt = self
		level.add_child(zentrale)
		if feld.kern is Werft and (level.netz as Stellwerk).stellungen.values().any(func(s: Stellwerk.Stellung) -> bool: return s.artname in ["automatik", "grossanzeige", "laufschrift", "warnleuchte"]):
			automat = preload("res://automat.gd").new()
			automat.haupt = self
			level.add_child(automat)
	if not level.has_meta("verbunden"): # das freie Feld kommt oefter wieder
		level.set_meta("verbunden", true)
		level.cable_cut.connect(func(w: Vector3) -> void: Fx.sparks(w, Vector3.UP))
		level.module_loose.connect(func(l: Loot) -> void: hud.say(l.title + " ist frei"))
		level.cutter.split.connect(func(t: String, broken: bool) -> void:
			if broken and Hud.NEEDS.values().any(func(n: String) -> bool: return t.contains(n)):
				hud.say(t + " ist zerschnitten und fällt aus"))
		level.netz.gemeldet.connect(func(t: String) -> void: hud.say(t, 5.0))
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
	for r in feld.koerper:
		if not r.stoss.is_connected(_krach):
			r.stoss.connect(_krach.bind(r))
	if not bot and DisplayServer.get_name() != "headless":
		Maus.modus = Input.MOUSE_MODE_CAPTURED
	if ort == "eigner":
		_eigen_aufbauen()
	elif _alt.size():
		if feld.anselm:
			hud.say(a.titel, 4.0)
	else:
		hud.say("Wrack der Anselm Frey. Bring brauchbare Teile ins orange Bergenetz." if ort == "wrack" else "%s, %s. Draußen ziehen die anderen Schiffe vorbei." % [a.titel, feld.System.ORTE[feld.ort].name] if feld.kern else "%s. M: Sternenkarte" % feld.System.ORTE[feld.ort].name, 8.0)
	_alt = {}


## Wo die Ladung liegt: im eigenen Schiff, sonst in dem, das man zuletzt benutzt hat, sonst im Startschiff.
func _lager(a: Node3D) -> Node3D:
	if feld.eigen:
		return feld.eigen
	var mit: Array = feld.koerper.filter(func(r: Node3D) -> bool: return r.korb.size.x > 0.0)
	if Feld.mit != "":
		return feld.koerper[-1]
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
	var hier: Vector3 = feld.uhr.welt.affine_inverse() * p.com
	var best: RefCounted = null
	for s in feld.uhr.schiffe:
		if s != p.schiff.bahn and not s.fest and s.masse > 10.0:
			if best == null or s.lage.origin.distance_to(hier) < best.lage.origin.distance_to(hier):
				best = s
	feld.uhr.kurs(best, p.schiff.bahn, eile)
	return best.name + " hält auf dich zu. Such dir ein Loch."


## Der Bergekorb im Heck der Schiffe nimmt an wie das Bergenetz am Wrack: halber Wert, Schiffsteile werden behalten.
func _net() -> void:
	if Feld.im == "wrack":
		super()
	for r: Node3D in feld.koerper:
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
		return feld.eigen if is_instance_valid(feld.eigen) else null
	if p.schiff and p.schiff.korb.size.x > 0.0 and not p.schiff.bahn.fest and p.schiff.drin(p.com):
		_eigenes = p.schiff
	return _eigenes if is_instance_valid(_eigenes) else null


## B: im Wrack, im eigenen Schiff und in jedem Schiff mit Schild an Bord gehen, an einer Anlage nachsehen, was fehlt.
func operate() -> void:
	if feld.sprung:
		var blick := -cam.global_basis.z
		if feld.sprung.bedienen(p.com, blick):
			return
		if feld.sprung.kursrechner(p.com, blick):
			karte.auf()
			return
	if p.schiff and p.schiff.bord != "" and p.schiff.drin(p.com):
		if feld.reise.size():
			hud.say("Erst ankommen, dann an Bord gehen", 3.0)
			return
		wechseln(p.schiff.bord)
		return
	var boje: String = feld.bergung.boje(p.com, -cam.global_basis.z)
	if boje != "":
		hud.say(boje, 4.0)
		return
	if desk.has("geraet") and feld.anlage and feld.netz.geraete.get((desk.geraet as Netz.Geraet).name) == desk.geraet and not (p.held is Loot):
		var g: Netz.Geraet = desk.geraet
		hud.say("%s %s" % [g.titel, "läuft" if g.laeuft else "steht: " + ("Batteriekern davorhalten und loslassen" if g.grund == "Fach leer" else g.grund)], 4.0)
		return
	super()


## Jedes echte Schiff merkt sich Beute und Schnitte (main.gd), den Rest des Felds fuehrt feld.gd.
func _beute_zaehlt() -> bool:
	return Feld.im != "" and (Feld.im == "wrack" or super())


## Zu einem anderen Schiff, ohne hinzufliegen: B im eigenen Schiff, F2 und F5. "orbit": mit dem eigenen Schiff ablegen.
func wechseln(ziel: String) -> void:
	if ziel == "orbit" and not (ort == "eigner" and _stand.flug): # hier ist man schon draussen
		hud.say("Du bist schon im Orbit. Flieg einfach hinaus", 4.0)
		return
	var stueck: Array = Feld.System.stuecke().get(ziel, [])
	if stueck.size():
		_neben = stueck[0]
		_neu_bauen("orbit", Feld.System.wo_art(_neben))
		return
	_neu_bauen(ziel)


static var _neben := ""         ## F5: neben diesem Stueck des Felds beginnen
static var _frei := false       ## kein echtes Schiff aufbauen, auch wenn man zuletzt bei einem war


## Merken, was hier ist, und das Feld mit einem anderen echten Schiff neu aufbauen. "orbit": ohne eines
func _neu_bauen(ziel: String, nr := -2) -> void:
	_merken()
	if nr == -2:
		nr = Feld.System.wo(ziel, _stand.flug)
	if nr < 0 or nr == Feld.ort: # dasselbe Feld: Alle Schiffe bleiben, wo sie sind
		Feld.weiter_mit = feld.uhr.merken()
		if ort == "eigner" or ziel == "eigner": # aus dem kleinen Schiff wird das grosse oder umgekehrt
			(Feld.weiter_mit.schiffe as Dictionary).erase("Dein Schiff/0")
	_frei = ziel == "orbit"
	_davor = "orbit"
	ort = ziel
	get_tree().change_scene_to_file("res://orbit/orbit.tscn")


func _merken() -> void:
	_schiff_merken()
	_verlassen()


const HERAN := 9.0              ## m bis zur Huelle


## Wer auf ein anderes Schiff zufliegt, ist gleich bei ihm. Haengt er noch an einem, bleibt alles, wie es ist. Bei einem Mond
## steht kein Schiff mehr echt da, seine Anlage braucht festen Grund.
func _heran() -> void:
	if _unterwegs or feld.reise.size() or p.planted() > 0 and p.brocken == null or feld.sprung and feld.sprung.phase != "":
		return
	if p.schiff and p.schiff.drin(p.com) or feld.anselm and level.sight.room_at(p.com) != "":
		return
	var hier: float = feld.anselm.luecke(p.com) if feld.anselm else INF
	for r: Node3D in feld.koerper:
		var mond: bool = r.mond.size() > 0 and feld.anselm != null
		if not (r is Feld.Huelle or mond):
			continue
		var d: float = r.luecke(p.com)
		if d < HERAN and d < hier - 1.0:
			_unterwegs = true
			if not mond: # der Aufbau haelt das Bild an, dann soll wenigstens dastehen, warum
				hud.say(r.titel, 9.0)
				await get_tree().process_frame
				await get_tree().process_frame
			_wechseln_zu.call_deferred("" if mond else r.name_)
			return


var _unterwegs := false


## Das Feld bleibt, das Schiff mit den Raeumen darin wechselt. "": keines
func _wechseln_zu(name_: String) -> void:
	_schiff_merken()
	var hand: Array = [p.held, p.traglast.teil, rucksack.beutel] + rucksack.seesaecke.alle.map(func(s: Seesack) -> Loot: return s.l)
	var lage := p.chest.global_transform
	var tempo: Vector3 = p.vel + p.bezug
	var blick := cam.rot
	var bleibt: Array = [feld, feld.himmel, Fx.me]
	var weg := get_children()
	weg.reverse()
	for n in weg: # Anzeige und Rucksack zuerst, der packt dabei ein
		if not n in bleibt and not n is WorldEnvironment:
			n.free()
	for l: Variant in hand:
		if is_instance_valid(l):
			l.free()
	feld.player = null
	level = feld
	laden = null
	zentrale = null
	automat = null
	rig = null
	fix = null
	desk = {}
	_marked = null
	_schiff_alt = null
	ort = name_ if name_ != "" else "orbit" # fuer _ort_laden, sobald das Schiff steht
	var q: Dictionary = feld.umstellen(name_, _raeume(name_) if name_ != "" else null)
	_alt = {"lage": (q.um as Transform3D) * lage, "tempo": q.tempo.call(lage.origin, tempo), "blick": (q.um as Transform3D).basis * blick}
	_nah_lose.clear()
	_nah_fest.clear()
	_ausstatten()
	_unterwegs = false


## Beute, Schnitte und Anbauten des Schiffs, das man verlaesst
func _schiff_merken() -> void:
	_stand.geld = hud.credits
	if feld.anselm == null:
		return
	_mitgenommenes()
	if ort == "eigner":
		_eigen_merken()
	_anbau_merken()
	_beute_merken()


func _mitgenommenes() -> void: # was in einem anderen Schiff liegt, liegt hier nicht mehr
	for l: Loot in Loot.all:
		if l.has_meta("beute") and feld.koerper.any(func(r: Node3D) -> bool: return r != feld.anselm and (r.nah and r.drin(l.global_position) or r.ladung.any(func(q: Array) -> bool: return is_instance_valid(q[0]) and q[0] == l))):
			l.remove_meta("beute")


static var _bei := false


## Fenster zu: alles merken und beim naechsten Start hier weitermachen.
func _bleiben() -> void:
	_merken()
	_davor = "orbit"
	ort = "orbit"
	get_tree().change_scene_to_file("res://orbit/orbit.tscn")


func _verlassen() -> void:
	var mein := eigenes()
	if mein:
		Feld.mein = mein.titel
	feld.einlagern(mein)
	feld.abschied(mein)
	_stand.orbit = {"ort": Feld.ort, "fort": Feld.fort, "fracht": Feld.fracht, "anlagen": Feld.Anlagen.stand, "mein": Feld.mein, "mit": Feld.mit, "im": Feld.im, "sprung": Feld.Sprung.stand}


func flare(dir: Vector3) -> void:
	Flare.throw_from(level, p.chest.global_position + dir * 0.6, dir, p.vel + p.bezug)
	p._impulse(-dir * 7.0 * 0.25)


func _physics_process(dt: float) -> void:
	# Die Kamera dreht mit dem Rumpf mit, an dem der Marder ist
	if p.schiff and p.schiff == _schiff_alt and p.schiff != feld.anselm:
		cam.rot = (p.schiff.global_basis * _basis_alt.inverse() * cam.rot).orthonormalized()
	_schiff_alt = p.schiff
	if p.schiff:
		_basis_alt = p.schiff.global_basis
	super(dt)
	if _t % 6 == 0 and not bot_bleibt:
		_heran()
	var im_wrack: bool = feld.anselm != null and p.schiff == feld.anselm
	var oben := cam.ref_up
	if feld.reise.size(): # unterwegs bebt es leise, am staerksten bei Schub
		var t: float = feld.reise.t
		var schub := maxf(1.0 - absf(t - 3.0) / 3.5, 1.0 - absf(t - feld.ABFLUG - feld.FLUG - 2.5) / 3.5)
		cam.shake = maxf(cam.shake, 0.06 if feld.reise.has("sprung") else 0.08 + 0.35 * clampf(schub, 0.0, 1.0))
	# Oben ist an Bord das Oben des Schiffs, auf einem Mond zeigt es vom Mittelpunkt weg
	cam.ref_up = oben if im_wrack else p.schiff.global_basis.y if p.schiff and p.schiff.drin(p.com) else (-p.schwere.normalized() if p.schwere.length() > 0.08 else Vector3.ZERO)
	_melden(dt)


## Wer ist in der Naehe, wohin muss man springen, und kommt gleich etwas?
func _melden(dt: float) -> void:
	hud.places = [["Unterschlupf", Hideout.AT + Vector3(15, 0, 0), 24.0], ["Crewcontainer", Hideout.AT + Vector3(-6, 0, 30), 24.0]] if Feld.im == "wrack" else []
	_anzeige.position = Vector2(196, 12) if Maus.touch else Vector2(24, 24) # links oben sitzen sonst Knoepfe
	if feld.reise.size():
		var o: Dictionary = feld.System.ORTE[feld.reise.ziel]
		_anzeige.text = "Sprung: %s" % o.name if feld.reise.has("sprung") else "Unterwegs: %s\n%d m/s" % [o.name, roundi(feld.reise.tempo * 40.0)]
		return
	var z := "Düse %d %%" % roundi(p.gas * 100.0)
	if p.schiff:
		z += "\nHier: " + p.schiff.titel
	eigenes()
	if p.schiff and p.schiff.bord != "":
		z += "\nB: in die Räume" if p.schiff.drin(p.com) else "\nHinein durch die Luke"
	if feld.sprung:
		for q: String in feld.sprung.zeilen():
			z += "\n" + q
	if feld.anlage:
		for q: Array in feld.anlage.zeilen():
			z += "\n%s %s" % ["●" if q[1] else "○", q[0]]
	if feld.bergung.griffbereit(p.com):
		z += "\nB: Boje setzen, sie zieht in Blickrichtung"
	if p.schwere != Vector3.ZERO:
		z += "\nAnziehung %.2f m/s²" % p.schwere.length()
	var nah := []
	for r in feld.koerper:
		if r != p.schiff:
			nah.push_back([r.luecke(p.com), r])
	nah.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for q: Array in nah.slice(3): # was man betreten kann, sieht man von ueberall
		if q[1] is Feld.Huelle:
			hud.places.push_back([q[1].titel, q[1].global_position, 9.0])
	var bei: Node3D = p.schiff if p.schiff else nah[0][1]
	if bei.beute.size() and bei.luecke(p.com) < 15.0:
		z += "\nZu holen:"
		for q: Array in feld.bergung.zeilen(bei):
			z += "\n%s %s" % q
	for q: Array in feld.bergung.lose(p.com):
		if q[1] < 40.0:
			hud.places.push_back([feld.bergung.WERT[q[0].id][0] + " frei", feld.bergung.mitte(q[0]), 3.0])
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
	if p.schiff == null or _warn > 0.0 or p.schiff == feld.anselm and level.sight.where != "":
		return
	for s in feld.uhr.schiffe:
		if s != p.schiff.bahn and not s.fest and s.szene.origin.distance_to(p.com) < 30.0:
			var q: Array = feld.uhr.luecke(p.schiff.bahn, s)
			var v: float = (p.schiff.bahn.v - s.v).dot(q[1])
			if v > 0.25 and q[0] / v < 7.0 and q[0] > 0.0:
				_warn = 12.0
				hud.say("%s kommt gleich an. Such dir ein Loch!" % s.name, 4.0)
				cam.shake = maxf(cam.shake, 0.25)
				return

extends CanvasLayer
## Zentralcomputer: laeuft auf dem Glas des Steuercomputers. Schiffsplan mit allen Modulen, Einstellungen mit Vorschau, Meldungen, Programme.
## - Verstellen laesst sich nur, wohin das Signal des Steuercomputers kommt. Alles andere bleibt sichtbar, aber gesperrt.
## - Die Vorschau rechnet das Bordnetz mit der neuen Einstellung einmal durch und stellt danach alles zurueck.
## - Bruchstellen zeigt er nicht, das ist Sache des Netzpults.
## Regeln und Zahlen stehen in world/stellwerk.gd. Fuer Module am Gehaeuse bleibt das kleine Einstellpult zustaendig.

const Bildschirm := preload("res://bildschirm.gd")
## Mitte des Glases, Neigung, Groesse je Modell
const GLAS := {"rt_steuercomputer": [Vector3(-0.22, 0.49, -0.036), 0.0, Vector2(0.53, 0.37)],
	"g1_steuercomputer": [Vector3(-0.22, 0.49, -0.036), 0.0, Vector2(0.53, 0.37)], "g9_steuercomputer": [Vector3(-0.22, 0.49, -0.036), 0.0, Vector2(0.53, 0.37)]}
const STILL := ["dose", "verzweiger_sprit", "verzweiger_wasser"]     ## nur Leitungsbauteile, im Plan bloss Punkte
const SCHALTER := {"triebwerk": ["aus", "ein"], "steuerduese": ["aus", "ein"], "tormotor": ["Tor auf", "Tor zu"], "wasseraufbereiter": ["aus", "ein"], "luftaufbereiter": ["aus", "ein"]}
const PROGRAMME := ["Werk", "Speicher 1", "Speicher 2"]

const GRUND := Color("14181a")
const FELD := Color("1d2326")
const AMBER := Color("f0b95a")
const MATT := Color("a08a5c")
const LEISE := Color("4b4a40")
const WARN := Color("ff6b3d")
const GUT := Color("8fd0a0")
const MEDIUM := {"strom": Color("e2b235"), "daten": Color("8b979d"), "sprit": Color("cf4336"), "wasser": Color("3f92cc")}

static var gemerkt := {}             ## Schiff -> gespeicherte Programme, ueberlebt den Ortswechsel

var haupt: Node
var werk: Stellwerk
var schirm: Bildschirm
var alt: CanvasLayer                 ## Einstellpult fuer alles andere
var steuer: Netz.Geraet
var glas: MeshInstance3D
var offen := false
var wahl: Netz.Geraet
var zeile := 0
var entwurf := {}                    ## {key, wert}: ausgesucht, noch nicht uebernommen
var vorschau: Array = []             ## [Text, in Ordnung]
var programm := ""                   ## ausgesuchtes Programm, noch nicht geladen
var speicher := {}                   ## Name -> {Geraet: {Einstellung: Stufe}}
var von_oben := true
var geraete: Array[Netz.Geraet] = [] ## im Plan gezeigt, von Heck nach Bug
var _ort := {}                       ## Geraet -> Ort in der Welt
var _platz := {}                     ## Geraet -> Ort im Plan
var _erreicht := {}
var _flaechen: Array = []            ## [Rect2, Klick, Darueber]
var _maus := Vector2(-1, -1)
var _bild: Control
var _grundriss: Control
var _wege: Array = []                ## [Linie, Farbe, Geraet, Geraet]
var _faellig := false
var _norm: SystemFont
var _fett: SystemFont
var _hell := 0.0
var dauer := 0                       ## Mikrosekunden fuers letzte Bild (fuer Proben)
var _uhr := 0
var _plan := Rect2()
var _raeume: Array = []              ## [Name, AABB]
var _sorgen: Array = []              ## Meldungen, einmal je Bild


func _ready() -> void:
	werk = haupt.level.netz
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.art.get("fern", false):
			steuer = s.g
	if steuer == null or not is_instance_valid(steuer.node):
		return
	var modell := Pruefschiff._netzkoerper(steuer.node)
	var id: String = (steuer.node as Loot).id if steuer.node is Loot else String(steuer.node.get_meta("was", ""))
	if not GLAS.has(id):
		return
	steuer.titel = "Zentralcomputer"
	_norm = _schrift(400)
	_fett = _schrift(700)
	schirm = Bildschirm.new()
	schirm.haupt = haupt
	add_child(schirm)
	schirm.taste.connect(func(k: Key, echo: bool) -> void: taste(k, echo))
	schirm.abgerissen.connect(zu)
	glas = schirm.scheibe(modell, GLAS[id])
	schirm.einpassen(glas)
	_grundriss = Control.new()
	_grundriss.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grundriss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grundriss.draw.connect(_grundriss_malen)
	schirm.bild.add_child(_grundriss)
	_bild = Control.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.draw.connect(_malen)
	_bild.gui_input.connect(_griff)
	schirm.bild.add_child(_bild)
	_sammeln()
	var schiff: String = haupt.level.plan.d.titel
	if not gemerkt.has(schiff):
		gemerkt[schiff] = {}
	speicher = gemerkt[schiff]
	speicher.Werk = _werkseinstellung()
	alt = werk.pultbild
	werk.pultbild = self
	werk.gestellt.connect(func(_g: Netz.Geraet) -> void: _erreicht = {})


func _schrift(dicke: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Bahnschrift", "DIN Alternate", "Arial"])
	f.font_weight = dicke
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return f


func _sammeln() -> void:
	for g: Netz.Geraet in werk.geraete.values():
		if not is_instance_valid(g.node) or not werk.stellungen.has(g.name) or g == steuer:
			continue
		var m := Pruefschiff._netzkoerper(g.node)
		_ort[g] = m.global_transform * m.mesh.get_aabb().get_center()
		if not STILL.has(_art(g)):
			geraete.push_back(g)
	geraete.sort_custom(func(a: Netz.Geraet, b: Netz.Geraet) -> bool: return _ort[a].z > _ort[b].z)
	_ort[steuer] = steuer.node.global_position
	for q: Array in haupt.level.plan.d.raeume:
		if haupt.level.rooms.has(q[0]):
			_raeume.push_back([q[1], haupt.level.rooms[q[0]]])


func _art(g: Netz.Geraet) -> String:
	return (werk.stellungen[g.name] as Stellwerk.Stellung).artname


# --- Auf und zu ------------------------------------------------------------------------------------------

## Das Stellwerk ruft hier an, sobald jemand vor einem Modul B drueckt.
func auf(g: Netz.Geraet) -> void:
	if g != steuer:
		alt.call("auf", g)
		return
	if offen or not glas.visible:
		return
	offen = true
	werk.offen = true
	if wahl == null:
		wahl = werk.geraete.get("reaktor", geraete[0])
	_verwerfen()
	schirm.hin(glas)


func zu() -> void:
	if not offen:
		return
	offen = false
	werk.offen = false
	_verwerfen()
	schirm.weg()


func _process(dt: float) -> void:
	if glas == null or not is_instance_valid(glas):
		return
	var heil := Netz.heil(steuer.node)
	glas.visible = heil
	var strom := heil and steuer.laeuft
	_hell = move_toward(_hell, 1.0 if strom else 0.0, dt * (1.6 if strom else 5.0))
	(glas.material_override as ShaderMaterial).set_shader_parameter("an", _hell)
	if offen and not strom:
		zu()
		haupt.hud.say("Der Zentralcomputer ist aus: " + steuer.grund, 4.0)
	_uhr += 1
	# Zweimal je Sekunde neu, nach einer Eingabe sofort. Ist niemand in der Naehe, steht das Bild
	if strom and _uhr % 30 == 0 and (offen or haupt.p.com.distance_to(glas.global_position) < 9.0):
		neu()
	if _faellig and _uhr % 3 == 0: # Mausbewegungen kommen oefter als Bilder
		_faellig = false
		neu()


func neu() -> void:
	_bild.queue_redraw()
	schirm.frisch = maxi(schirm.frisch, 2)


## Solange er offen ist, haelt sich der Marder fest. Laeuft nach der Eingabe und vor dem Marder.
func _physics_process(_dt: float) -> void:
	if offen:
		haupt.p.move = Vector3.ZERO
		haupt.p.sprint = false
		haupt.p.brake = true
		haupt.p.relax = false


# --- Was sich verstellen laesst --------------------------------------------------------------------------

## Kommt das Signal des Steuercomputers bis zu diesem Geraet?
func erreichbar(g: Netz.Geraet) -> bool:
	if _erreicht.is_empty():
		_erreicht = werk._lauf("daten", [steuer.gibt.get("daten", "")]) if steuer.laeuft else {"": true}
	if g.koerper and not Netz.heil(g.node):
		return false
	return _kabel(g).any(func(x: String) -> bool: return _erreicht.has(x))


func _kabel(g: Netz.Geraet) -> Array:
	return ([g.braucht.get("strom", ""), g.gibt.get("strom", ""), g.braucht.get("daten", ""), g.gibt.get("daten", "")] + (g.leitet.get("strom", []) as Array)).filter(func(x: String) -> bool: return x != "")


## Haengt am Stromkabel, aber das Signal kommt nicht an. Tanks, Ventile und die Antenne haben keins.
func stumm(g: Netz.Geraet) -> bool:
	return (g.braucht.has("strom") or g.gibt.has("strom") or g.leitet.has("strom")) and Netz.heil(g.node) and not erreichbar(g)


## [Schluessel, Titel, Stufen, Folgen]. Zu den Einstellungen des Steckbriefs kommt ein Schalter fuer alles, was sonst nur ein Pult schaltet.
func stellbar(g: Netz.Geraet) -> Array:
	var out := []
	var art := _art(g)
	if SCHALTER.has(art) and not (werk.stellungen[g.name] as Stellwerk.Stellung).art.get("einstellungen", {}).values().any(func(q: Dictionary) -> bool: return q.get("an", false)):
		out.push_back(["!an", "Tor" if art == "tormotor" else "Schalter", SCHALTER[art], ["", ""]])
	return out + werk.einstellungen(g)


func stufe(g: Netz.Geraet, key: String) -> int:
	return int(g.an) if key == "!an" else werk.wert(g, key)


func stellen(g: Netz.Geraet, key: String, wert: int) -> void:
	if not erreichbar(g):
		return
	if key == "!an":
		g.an = wert == 1
		werk.rechnen()
		werk.gestellt.emit(g)
	else:
		werk.stellen(g, key, wert)


# --- Vorschau --------------------------------------------------------------------------------------------

## Rechnet das Netz mit geaenderten Einstellungen durch und stellt alles zurueck. aenderung: {Geraet: {Schluessel: Stufe}}
## Liefert den Stand vorher und nachher: {laeuft, grund, kw, heiss, druck}
func probe(aenderung: Dictionary) -> Array:
	var vorher := _stand()
	var sig := werk.is_blocking_signals()
	werk.set_block_signals(true)
	var g0 := {}
	for g: Netz.Geraet in werk.geraete.values():
		g0[g] = [g.an, g.laeuft, g.grund, g.frist, g.braucht.duplicate()]
	var s0 := {}
	for s: Stellwerk.Stellung in werk.stellungen.values():
		s0[s] = [s.werte.duplicate(), s.abwurf, s.waerme, s.rate, s.heiss]
	var netz0 := [werk.nass.duplicate(), werk.druck, werk._gemerkt]
	for g: Netz.Geraet in aenderung:
		_setzen(g, aenderung[g])
	var reich0 := _erreicht
	_erreicht = {}
	werk._gemerkt = {}
	for s: Stellwerk.Stellung in werk.stellungen.values():
		s.abwurf = false
	werk._ausgleich()
	while werk.zeit:
		var s := werk._zuviel()
		if s == null:
			break
		s.abwurf = true
		werk._ausgleich()
	werk._druck()
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.art.get("waerme", false) or s.artname == "triebwerk":
			werk._waermen(s, 0.0)
	var nachher := _stand()
	for g: Netz.Geraet in g0:
		g.an = g0[g][0]
		g.laeuft = g0[g][1]
		g.grund = g0[g][2]
		g.frist = g0[g][3]
		g.braucht = g0[g][4]
	for s: Stellwerk.Stellung in s0:
		s.werte = s0[s][0]
		s.abwurf = s0[s][1]
		s.waerme = s0[s][2]
		s.rate = s0[s][3]
		s.heiss = s0[s][4]
	werk.nass = netz0[0]
	werk.druck = netz0[1]
	werk._gemerkt = netz0[2]
	_erreicht = reich0
	werk.set_block_signals(sig)
	return [vorher, nachher]


func _setzen(g: Netz.Geraet, was: Dictionary) -> void:
	var s: Stellwerk.Stellung = werk.stellungen[g.name]
	for key: String in was:
		if key == "!an":
			g.an = was[key] == 1
		else:
			s.werte[key] = was[key]
			if (s.art.get("einstellungen", {}).get(key, {}) as Dictionary).get("an", false):
				g.an = was[key] == 1


func _stand() -> Dictionary:
	var d := {"laeuft": {}, "grund": {}, "heiss": {}, "druck": {}, "kw": strombilanz(), "stumm": {}, "steuer": steuer.laeuft}
	for g in geraete:
		if stumm(g):
			d.stumm[g] = true
	for s: Stellwerk.Stellung in werk.stellungen.values():
		d.laeuft[s.g] = s.g.laeuft
		d.grund[s.g] = s.g.grund
		if s.rate > 0.0 and s.g.laeuft:
			d.heiss[s.g] = ceili((1.0 - s.waerme) / s.rate)
		if s.artname == "triebwerk":
			d.druck[s.g] = float(werk.druck.get(s.g.braucht.get("sprit", ""), 0.0))
	return d


## [Angebot, Bedarf] in kW, gesehen von der staerksten laufenden Quelle.
func strombilanz() -> Array:
	var best := [0.0, 0.0]
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.g.gibt.has("strom") and s.g.laeuft:
			var v := werk.versorgung(s.g)
			if v[0] > best[0]:
				best = [v[0], v[1]]
	return best


## Unterschied zweier Staende in Worten.
func folgen(a: Dictionary, b: Dictionary) -> Array:
	var out := []
	if a.steuer and not b.steuer:
		out.push_back(["Der Zentralcomputer selbst geht aus. Zurückstellen lässt sich das nur am Gehäuse.", false])
	if absf(a.kw[0] - b.kw[0]) > 0.5 or absf(a.kw[1] - b.kw[1]) > 0.5:
		out.push_back(["Strom: %d von %d kW, jetzt %d von %d" % [roundi(b.kw[1]), roundi(b.kw[0]), roundi(a.kw[1]), roundi(a.kw[0])], b.kw[0] - b.kw[1] >= 0.0])
	var aus := {}
	var ein := []
	for g: Netz.Geraet in b.laeuft:
		if STILL.has(_art(g)):
			continue
		if a.laeuft[g] and not b.laeuft[g]:
			var w: String = b.grund[g]
			aus[w] = aus.get(w, []) + [g.titel]
		elif b.laeuft[g] and not a.laeuft[g]:
			ein.push_back(g.titel)
	for w: String in aus:
		out.push_back(["Geht aus (%s): %s" % [w, _liste(aus[w])], w == "ausgeschaltet"])
	if ein.size():
		out.push_back(["Läuft an: " + _liste(ein), true])
	var still := []
	for g: Netz.Geraet in b.stumm:
		if not a.stumm.has(g):
			still.push_back(g.titel)
	if still.size() and b.steuer:
		out.push_back(["Kein Signal mehr zu: " + _liste(still), false])
	for g: Netz.Geraet in b.heiss:
		if not a.heiss.has(g):
			out.push_back(["%s wird heiß, schaltet in %d s ab" % [g.titel, b.heiss[g]], false])
	for g: Netz.Geraet in a.heiss:
		if not b.heiss.has(g) and b.laeuft[g]:
			out.push_back(["%s kühlt wieder ab" % g.titel, true])
	var schlecht := []
	var gut := []
	for g: Netz.Geraet in b.druck:
		var p: float = b.druck[g]
		var war: float = a.druck[g]
		var ok := p >= Stellwerk.DRUCK_MIN and p <= Stellwerk.DRUCK_MAX
		if absf(p - war) > 0.1:
			(gut if ok else schlecht).push_back(p)
	if schlecht.size():
		out.push_back(["Triebwerke bekommen %d bar: %s" % [roundi(schlecht[0]), "zu wenig, sie stottern" if schlecht[0] < Stellwerk.DRUCK_MIN else "zu viel, sie werden heißer"], false])
	elif gut.size():
		out.push_back(["Triebwerke bekommen %d bar, das passt" % roundi(gut[0]), true])
	return out


func _liste(t: Array) -> String:
	var n := {}
	for x: String in t:
		n[x] = int(n.get(x, 0)) + 1
	var w := PackedStringArray()
	for x: String in n:
		w.push_back(x if n[x] == 1 else "%d x %s" % [n[x], x])
	return ", ".join(w.slice(0, 4)) + (" und %d weitere" % (w.size() - 4) if w.size() > 4 else "")


## Eine Stufe aussuchen, ohne sie zu uebernehmen.
func entwerfen(key: String, wert: int) -> void:
	programm = ""
	if wert == stufe(wahl, key) or not erreichbar(wahl):
		_verwerfen()
		return
	if entwurf.get("key", "") == key and entwurf.get("wert", -1) == wert:
		return
	entwurf = {"key": key, "wert": wert}
	var p := probe({wahl: {key: wert}})
	vorschau = folgen(p[0], p[1])
	neu()


func _verwerfen() -> void:
	entwurf = {}
	programm = ""
	vorschau = []


func uebernehmen() -> void:
	if programm != "":
		_laden(programm)
	elif entwurf.size():
		stellen(wahl, entwurf.key, entwurf.wert)
	_verwerfen()
	neu()


# --- Programme -------------------------------------------------------------------------------------------

func _werkseinstellung() -> Dictionary:
	var d := {}
	for s: Stellwerk.Stellung in werk.stellungen.values():
		var e := {}
		for key: String in s.art.get("einstellungen", {}):
			e[key] = int(s.art.einstellungen[key].start)
		if s.art.get("abgaenge", false):
			for q: Array in werk.einstellungen(s.g):
				e[q[0]] = 1
		if e.size():
			d[s.g.name] = e
	return d


## Alle Einstellungen, so wie sie gerade sind.
func merken(n: String) -> void:
	var d := {}
	for g in geraete:
		var e := {}
		for q: Array in stellbar(g):
			e[q[0]] = stufe(g, q[0])
		if e.size():
			d[g.name] = e
	speicher[n] = d
	neu()


## Was dieses Programm hier und jetzt aendern wuerde. Unerreichbares bleibt, wie es ist.
func unterschied(n: String) -> Dictionary:
	var d := {}
	for name_: String in speicher.get(n, {}):
		var g: Netz.Geraet = werk.geraete.get(name_)
		if g == null or not erreichbar(g):
			continue
		for key: String in speicher[n][name_]:
			if stufe(g, key) != int(speicher[n][name_][key]):
				if not d.has(g):
					d[g] = {}
				d[g][key] = int(speicher[n][name_][key])
	return d


func aussuchen(n: String) -> void:
	if not speicher.has(n) or programm == n:
		return
	entwurf = {}
	programm = n
	var d := unterschied(n)
	vorschau = []
	if d.is_empty():
		vorschau.push_back(["Es ist schon alles so eingestellt", true])
	else:
		var wer := []
		for g: Netz.Geraet in d:
			wer.push_back(g.titel)
		vorschau.push_back(["Verstellt: " + _liste(wer), true])
		var p := probe(d)
		vorschau += folgen(p[0], p[1])
	neu()


## Alles auf einmal setzen und nur einmal rechnen, sonst faellt unterwegs etwas aus.
func _laden(n: String) -> void:
	var d := unterschied(n)
	for g: Netz.Geraet in d:
		_setzen(g, d[g])
	werk.rechnen()
	for g: Netz.Geraet in d:
		werk.gestellt.emit(g)


# --- Meldungen -------------------------------------------------------------------------------------------

## Was gerade nicht stimmt: [Geraet oder null, Text]
func meldungen() -> Array:
	var out := []
	var still := 0
	for g in geraete:
		if not is_instance_valid(g.node) or not Netz.heil(g.node):
			out.push_back([g, g.titel + ": zerstört oder ausgebaut"])
			continue
		if stumm(g):
			still += 1
			continue
		if not g.laeuft and g.grund != "ausgeschaltet" and g.pult != "ventil":
			out.push_back([g, "%s: %s" % [g.titel, g.grund]])
			continue
		for q: Array in werk.zustand(g):
			if not q[1]:
				out.push_back([g, "%s: %s" % [g.titel, q[0]]])
				break
	if still:
		out.push_back([null, "%s, das Signal kommt dort nicht an" % ("Ein Modul antwortet nicht" if still == 1 else "%d Module antworten nicht" % still)])
	return out


# --- Bedienen --------------------------------------------------------------------------------------------

func waehlen(g: Netz.Geraet) -> void:
	if g == null:
		return
	wahl = g
	zeile = 0
	_verwerfen()
	neu()


func taste(k: Key, echo := false) -> void:
	var alle := stellbar(wahl)
	match k:
		KEY_ESCAPE:
			if echo:
				return
			if entwurf.size() or programm != "":
				_verwerfen()
			else:
				zu()
		KEY_W, KEY_UP, KEY_S, KEY_DOWN:
			if alle.size():
				zeile = posmod(zeile + (1 if k in [KEY_S, KEY_DOWN] else -1), alle.size())
				_verwerfen()
		KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT:
			if alle.size():
				var q: Array = alle[clampi(zeile, 0, alle.size() - 1)]
				var jetzt: int = entwurf.wert if entwurf.get("key", "") == q[0] else stufe(wahl, q[0])
				entwerfen(q[0], clampi(jetzt + (1 if k in [KEY_D, KEY_RIGHT] else -1), 0, (q[2] as Array).size() - 1))
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if not echo:
				uebernehmen()
		KEY_Q, KEY_E:
			waehlen(geraete[posmod(geraete.find(wahl) + (1 if k == KEY_E else -1), geraete.size())])
		KEY_F: # naechste Stoerung
			var m := meldungen().filter(func(q: Array) -> bool: return q[0] != null)
			if m.size():
				var hier := -1
				for i in m.size():
					if m[i][0] == wahl:
						hier = i
				waehlen(m[(hier + 1) % m.size()][0])
		KEY_X:
			von_oben = not von_oben
			_platz = {}
		KEY_1, KEY_2, KEY_3:
			aussuchen(PROGRAMME[k - KEY_1])
	neu()


func _griff(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_maus = (e as InputEventMouseMotion).position
		_faellig = true
	elif e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_maus = (e as InputEventMouseButton).position
		for i in range(_flaechen.size() - 1, -1, -1):
			if (_flaechen[i][0] as Rect2).has_point(_maus):
				(_flaechen[i][1] as Callable).call()
				neu()
				return


func _knopf(r: Rect2, klick: Callable) -> bool:
	_flaechen.push_back([r, klick])
	return r.has_point(_maus)


# --- Bild ------------------------------------------------------------------------------------------------

func _wort(at: Vector2, t: String, z: int, c: Color, f: Font = null, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_bild.draw_string(f if f else _norm, at, t, al, w, z, c)


func _absatz(at: Vector2, t: String, z: int, c: Color, w: float) -> float:
	_bild.draw_multiline_string(_norm, at + Vector2(0, _norm.get_ascent(z)), t, HORIZONTAL_ALIGNMENT_LEFT, w, z, -1, c)
	return _norm.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w, z).y


func _malen() -> void:
	var t0 := Time.get_ticks_usec()
	_flaechen = []
	_sorgen = meldungen()
	var gr := _bild.size
	if wahl == null:
		wahl = werk.geraete.get("reaktor", geraete[0])
	var spalte := 366.0
	_kopf(gr)
	_plan = Rect2(20, 72, gr.x - spalte - 56, 410)
	_plan_malen()
	var teil := roundf(_plan.size.x * 0.6)
	_meldungen_malen(Rect2(20, 498, teil - 20, 150))
	_verbraucher_malen(Rect2(20 + teil, 498, _plan.size.x - teil, 150))
	_programme_malen(Rect2(20, 660, _plan.size.x, 54))
	_modul_malen(Rect2(gr.x - spalte - 16, 72, spalte, gr.y - 88))
	dauer = Time.get_ticks_usec() - t0


func _kopf(gr: Vector2) -> void:
	_wort(Vector2(20, 36), "Zentralcomputer", 24, AMBER, _fett)
	_wort(Vector2(20, 55), haupt.level.plan.d.titel, 13, MATT)
	var kw := strombilanz()
	var x := gr.x - 382.0
	var ok: bool = kw[1] <= kw[0] and kw[0] > 0.0
	_wort(Vector2(x, 33), "Strom %d von %d kW" % [roundi(kw[1]), roundi(kw[0])], 16, AMBER if ok else WARN, _fett)
	var b := Rect2(x, 42, 366, 12)
	_bild.draw_rect(b, FELD)
	var breit: float = maxf(kw[0], kw[1])
	if breit > 0.0:
		_bild.draw_rect(Rect2(b.position, Vector2(b.size.x * kw[1] / breit, 12)), AMBER if ok else WARN)
	_bild.draw_rect(b, LEISE, false, 1.0)
	var voll := 0.0
	var ist := 0.0
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.g.gibt.has("sprit") and s.art.has("vorrat"):
			voll += float(s.art.vorrat)
			ist += s.stand * float(s.art.vorrat) if Netz.heil(s.g.node) else 0.0
	if voll > 0.0:
		_wort(Vector2(x + 180, 33), "Treibstoff %d %%" % roundi(100.0 * ist / voll), 16, AMBER if ist > voll * 0.15 else WARN, _fett, 186, HORIZONTAL_ALIGNMENT_RIGHT)


## Ort in der Welt -> Ort im Plan. Der Bug zeigt nach rechts.
func _p(w: Vector3) -> Vector2:
	return Vector2(-w.z, w.x if von_oben else -w.y) * _mass + _null


var _mass := 1.0
var _null := Vector2.ZERO


func _einrichten() -> void:
	var a := Vector2.INF
	var b := -Vector2.INF
	_mass = 1.0
	_null = Vector2.ZERO
	for q: Array in _raeume:
		for e in 8:
			a = a.min(_p((q[1] as AABB).get_endpoint(e)))
			b = b.max(_p((q[1] as AABB).get_endpoint(e)))
	for g: Netz.Geraet in _ort:
		a = a.min(_p(_ort[g]))
		b = b.max(_p(_ort[g]))
	var platz := _plan.grow(-22)
	_mass = minf(platz.size.x / (b.x - a.x), platz.size.y / (b.y - a.y))
	_null = platz.get_center() - (a + b) * 0.5 * _mass
	_wege = []
	for s in werk.straenge:
		if s.medium == "daten":
			continue
		var weg := PackedVector2Array()
		for q: Array in s.wege:
			for e: Vector3 in q:
				var p := _p(e)
				if weg.is_empty() or weg[-1].distance_to(p) > 1.5:
					weg.push_back(p)
		if weg.size() > 1:
			_wege.push_back([weg, MEDIUM[s.medium], s.a.get_slice(".", 0), s.b.get_slice(".", 0)])
	_grundriss.queue_redraw()
	# Zeichen auseinanderschieben, bis sich keine zwei ueberdecken
	_platz = {}
	for g in geraete:
		_platz[g] = _p(_ort[g])
	for runde in 60:
		for i in geraete.size():
			for k in range(i + 1, geraete.size()):
				var d: Vector2 = _platz[geraete[k]] - _platz[geraete[i]]
				var l := d.length()
				if l < 25.0:
					var weg := (d / l if l > 0.01 else Vector2.from_angle(i * 2.4)) * (25.0 - l) * 0.5
					_platz[geraete[i]] -= weg
					_platz[geraete[k]] += weg
		for g in geraete:
			_platz[g] = (_platz[g] as Vector2).lerp(_p(_ort[g]), 0.02).clamp(_plan.position + Vector2(14, 14), _plan.end - Vector2(14, 14))


## Hintergrund: Raeume und Leitungen, wie sie gebaut wurden. Ob sie noch heil sind, weiss nur das Netzpult.
## Liegt auf einer eigenen Flaeche und wird nur neu gezeichnet, wenn sich die Ansicht aendert.
func _grundriss_malen() -> void:
	_grundriss.draw_rect(Rect2(Vector2.ZERO, _grundriss.size), GRUND)
	_grundriss.draw_rect(_plan, FELD)
	for q: Array in _raeume:
		var r := Rect2(_p((q[1] as AABB).position), Vector2.ZERO).expand(_p((q[1] as AABB).end))
		_grundriss.draw_rect(r, Color(1, 1, 1, 0.025))
		_grundriss.draw_rect(r, LEISE, false, 1.0)
	for q: Array in _wege:
		_grundriss.draw_polyline(q[0], Color(q[1], 0.33), 1.0, true)


func _plan_malen() -> void:
	if _platz.is_empty():
		_einrichten()
	# Das Modul, um das es geht, zeigt seine Leitungen kraeftig
	var mit: Dictionary = {}
	for q: Array in _wege:
		if wahl != null and (q[2] == wahl.name or q[3] == wahl.name):
			mit[q[0]] = q[1]
	for weg: PackedVector2Array in mit:
		_bild.draw_polyline(weg, mit[weg], 2.0, true)
	var sorge := {}
	for m: Array in _sorgen:
		sorge[m[0]] = true
	_bild.draw_circle(_p(_ort[steuer]), 5.0, AMBER)
	var name_: Netz.Geraet = null
	for g in geraete:
		var p: Vector2 = _platz[g]
		var echt := _p(_ort[g])
		if echt.distance_to(p) > 7.0:
			_bild.draw_line(echt, p, LEISE, 1.0, true)
			_bild.draw_circle(echt, 1.5, LEISE)
		if _knopf(Rect2(p - Vector2(12, 12), Vector2(24, 24)), waehlen.bind(g)):
			name_ = g
		_zeichen(g, p, g == wahl, sorge.has(g))
	if name_ == null:
		name_ = wahl
	if name_:
		var p: Vector2 = _platz.get(name_, _p(_ort[name_]))
		var w := _norm.get_string_size(name_.titel, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var at := Vector2(clampf(p.x - w * 0.5, _plan.position.x + 6, _plan.end.x - w - 6), p.y - 19 if p.y > _plan.position.y + 40 else p.y + 28)
		_bild.draw_rect(Rect2(at + Vector2(-5, -14), Vector2(w + 10, 19)), GRUND)
		_wort(at, name_.titel, 14, AMBER)
	_wort(_plan.position + Vector2(10, 18), "Heck", 12, MATT)
	_wort(_plan.position + Vector2(0, 18), "Bug", 12, MATT, null, _plan.size.x - 10, HORIZONTAL_ALIGNMENT_RIGHT)
	var k := Rect2(_plan.position.x + 10, _plan.end.y - 30, 118, 22)
	var drauf := _knopf(k, func() -> void: taste(KEY_X))
	_bild.draw_rect(k, LEISE if drauf else GRUND)
	_wort(k.position + Vector2(0, 16), "X: von oben" if not von_oben else "X: von der Seite", 13, AMBER, null, k.size.x, HORIZONTAL_ALIGNMENT_CENTER)


## Ein Modul im Plan: Form nach Aufgabe, Farbe nach Zustand, Ring fuer Waerme oder Vorrat.
func _zeichen(g: Netz.Geraet, p: Vector2, an: bool, sorge: bool) -> void:
	var c := AMBER if g.laeuft else MATT
	var weg := stumm(g)
	if weg:
		c = Color("6a6a62")
	if sorge and not weg:
		c = WARN
	var grund := GRUND
	if an:
		_bild.draw_circle(p, 14.5, AMBER)
		_bild.draw_circle(p, 12.5, GRUND)
	else:
		_bild.draw_circle(p, 12.0, grund)
	var s: Stellwerk.Stellung = werk.stellungen[g.name]
	if s.art.has("vorrat") or s.artname == "akkubank":
		_bild.draw_arc(p, 10.5, -PI * 0.5, -PI * 0.5 + TAU * s.stand, 28, c, 2.0, true)
	elif s.waerme > 0.02:
		_bild.draw_arc(p, 10.5, -PI * 0.5, -PI * 0.5 + TAU * s.waerme, 28, WARN, 2.5, true)
	var voll := g.laeuft and not weg
	match s.artname:
		"reaktor":
			_bild.draw_circle(p, 6.5, c, voll, -1.0 if voll else 1.5, true)
			_bild.draw_circle(p, 2.5, GRUND if voll else c)
		"verteiler", "schaltschrank":
			for q: Vector2 in [Vector2(-3, -3), Vector2(3, -3), Vector2(-3, 3), Vector2(3, 3)]:
				_bild.draw_rect(Rect2(p + q - Vector2(2, 2), Vector2(4, 4)), c, voll)
		"triebwerk", "steuerduese":
			var f := PackedVector2Array([p + Vector2(6, -3), p + Vector2(6, 3), p + Vector2(-6, 6.5), p + Vector2(-6, -6.5)])
			if voll:
				_bild.draw_colored_polygon(f, c)
			else:
				f.push_back(f[0])
				_bild.draw_polyline(f, c, 1.5, true)
		"tank", "reservetank", "wassertank":
			_bild.draw_rect(Rect2(p - Vector2(5, 3), Vector2(10, 6)), MEDIUM.wasser if s.artname == "wassertank" and not weg else (MEDIUM.sprit if not weg else c))
		"akkubank":
			_bild.draw_rect(Rect2(p - Vector2(6, 3.5), Vector2(10, 7)), c, voll, -1.0 if voll else 1.5)
			_bild.draw_rect(Rect2(p + Vector2(4, -1.5), Vector2(2.5, 3)), c)
		"pumpe", "druckregler", "ventil":
			var f := PackedVector2Array([p + Vector2(-5, -5), p + Vector2(6, 0), p + Vector2(-5, 5), p + Vector2(-5, -5)])
			if voll:
				_bild.draw_colored_polygon(f.slice(0, 3), c)
			else:
				_bild.draw_polyline(f, c, 1.5, true)
		_:
			if g.pult != "":
				_bild.draw_rect(Rect2(p - Vector2(6, 4), Vector2(12, 5)), c, voll, -1.0 if voll else 1.5)
				_bild.draw_line(p + Vector2(0, 1), p + Vector2(0, 6), c, 1.5)
			else:
				_bild.draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), c, voll, -1.0 if voll else 1.5)
	if weg:
		_bild.draw_line(p + Vector2(-8, 8), p + Vector2(8, -8), c, 1.5, true)


func _meldungen_malen(r: Rect2) -> void:
	var alle := _sorgen
	_wort(r.position + Vector2(0, 14), "Meldungen" if alle.size() else "Keine Meldungen, alles läuft", 15, AMBER, _fett)
	if alle.size():
		_wort(r.position + Vector2(0, 14), "F: nächste", 13, MATT, null, r.size.x, HORIZONTAL_ALIGNMENT_RIGHT)
	var y := r.position.y + 24
	for i in mini(alle.size(), 5):
		if i == 4 and alle.size() > 5:
			_wort(Vector2(r.position.x + 10, y + 16), "und %d weitere" % (alle.size() - 4), 14, MATT)
			break
		var k := Rect2(r.position.x, y, r.size.x, 22)
		if alle[i][0] != null and _knopf(k, waehlen.bind(alle[i][0])) or alle[i][0] == wahl:
			_bild.draw_rect(k, FELD)
		_bild.draw_rect(Rect2(r.position.x, y + 4, 3, 14), WARN)
		_wort(Vector2(r.position.x + 10, y + 16), alle[i][1], 14, AMBER, null, r.size.x - 14)
		y += 24


## Wer am meisten Strom nimmt. Bei Ueberlast sieht man hier, wo sich Sparen lohnt.
func _verbraucher_malen(r: Rect2) -> void:
	_wort(r.position + Vector2(0, 14), "Größte Verbraucher", 15, AMBER, _fett)
	var alle := []
	for g in geraete:
		var l := werk.last(werk.stellungen[g.name])
		if l > 0.0:
			alle.push_back([l, g])
	alle.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var y := r.position.y + 24
	for q: Array in alle.slice(0, 5):
		var k := Rect2(r.position.x, y, r.size.x, 22)
		if _knopf(k, waehlen.bind(q[1])) or q[1] == wahl:
			_bild.draw_rect(k, FELD)
		_bild.draw_rect(Rect2(r.position.x, y + 18, (r.size.x - 4) * float(q[0]) / float(alle[0][0]), 2), MATT)
		_wort(Vector2(r.position.x + 4, y + 14), q[1].titel, 14, AMBER, null, r.size.x - 60)
		_wort(Vector2(r.position.x, y + 14), "%d kW" % roundi(q[0]), 14, MATT, null, r.size.x - 4, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 24


func _programme_malen(r: Rect2) -> void:
	_wort(r.position + Vector2(0, 14), "Programme", 15, AMBER, _fett)
	var w := (r.size.x - 20.0) / 3.0
	for i in 3:
		var n: String = PROGRAMME[i]
		var k := Rect2(r.position.x + i * (w + 10), r.position.y + 22, w, 30)
		var da := speicher.has(n)
		var lang := w if i == 0 else w - 74.0
		var drauf := _knopf(Rect2(k.position, Vector2(lang, 30)), aussuchen.bind(n))
		_bild.draw_rect(k, FELD)
		if programm == n:
			_bild.draw_rect(Rect2(k.position, Vector2(lang, 30)), AMBER)
		elif drauf and da:
			_bild.draw_rect(Rect2(k.position, Vector2(lang, 30)), LEISE)
		_wort(k.position + Vector2(10, 20), "%d  %s" % [i + 1, n if da else "leer"], 14, GRUND if programm == n else (AMBER if da else MATT))
		if i:
			var m := Rect2(k.position + Vector2(lang, 0), Vector2(74, 30))
			if _knopf(m, merken.bind(n)):
				_bild.draw_rect(m, LEISE)
			_bild.draw_line(m.position + Vector2(0, 6), m.position + Vector2(0, 24), LEISE)
			_wort(m.position + Vector2(0, 20), "merken", 13, AMBER, null, 74, HORIZONTAL_ALIGNMENT_CENTER)


func _modul_malen(r: Rect2) -> void:
	_bild.draw_rect(r, FELD)
	var x := r.position.x + 16
	var w := r.size.x - 32
	var y := r.position.y + 14
	if programm != "":
		_wort(Vector2(x, y + 20), "Programm %s" % programm, 21, AMBER, _fett)
		_vorschau_malen(x, y + 40, w)
		_fuss(r)
		return
	var g := wahl
	var da := erreichbar(g)
	_wort(Vector2(x, y + 20), g.titel, 21, AMBER, _fett, w)
	var lage := "läuft" if g.laeuft else g.grund
	if not Netz.heil(g.node):
		lage = "zerstört oder ausgebaut"
	elif stumm(g):
		lage = "kein Signal, nur am Gehäuse verstellbar"
	_wort(Vector2(x, y + 40), lage, 15, GUT if g.laeuft and not stumm(g) else (MATT if g.grund == "ausgeschaltet" and da else WARN), null, w)
	y += 56
	if not stumm(g):
		y = _messwerte(g, x, y, w)
	var alle := stellbar(g)
	zeile = clampi(zeile, 0, maxi(0, alle.size() - 1))
	for i in alle.size():
		if String(alle[i][1]).begins_with("Abgang: ") and (i == 0 or not String(alle[i - 1][1]).begins_with("Abgang: ")):
			_wort(Vector2(x, y + 13), "Abgänge, Strom und Signal zu", 13, MATT)
			y += 20
		y = _einstellung(g, alle[i], i, x, y, w, da)
	if alle.is_empty():
		y += 4
		y += _absatz(Vector2(x, y), "Hier gibt es nichts zu verstellen." if g.pult != "ventil" else "Das Ventil dreht man von Hand, direkt am Rohr.", 14, MATT, w) + 8
	y += 6
	if entwurf.size():
		_vorschau_malen(x, y, w)
	elif alle.size() and da:
		var q: Array = alle[zeile]
		var t: String = q[3][stufe(g, q[0])]
		if t != "":
			_wort(Vector2(x, y + 13), "Jetzt", 13, MATT)
			_absatz(Vector2(x, y + 18), t, 14, AMBER, w)
	_fuss(r)


func _fuss(r: Rect2) -> void:
	var x := r.position.x + 16
	var y := r.end.y - 34
	if entwurf.size() or programm != "" and unterschied(programm).size():
		var k := Rect2(x, y - 44, r.size.x - 32, 34)
		var drauf := _knopf(k, uebernehmen)
		_bild.draw_rect(k, AMBER.lightened(0.25) if drauf else AMBER)
		_wort(k.position + Vector2(0, 22), "Leertaste: übernehmen", 15, GRUND, _fett, k.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_wort(Vector2(x, y + 6), "Q E: Modul   W S: Zeile   A D: Stufe", 13, MATT)
	_wort(Vector2(x, y + 23), "B: verwerfen" if entwurf.size() or programm != "" else "B: weggehen", 13, MATT)


## Balken fuer Waerme, Vorrat und Druck, der Rest als Text.
func _messwerte(g: Netz.Geraet, x: float, y: float, w: float) -> float:
	var s: Stellwerk.Stellung = werk.stellungen[g.name]
	var l := werk.last(s)
	if l > 0.0:
		_wort(Vector2(x, y + 13), "Nimmt %d kW" % roundi(l), 14, MATT)
		y += 20
	for q: Array in werk.zustand(g):
		var t: String = q[0]
		_wort(Vector2(x, y + 13), t, 14, AMBER if q[1] else WARN, null, w)
		y += 19
		var u := -1.0
		if t.begins_with("Wärme"):
			u = s.waerme
		elif t.begins_with("Vorrat") or t.begins_with("Ladung"):
			u = s.stand
		elif t.begins_with("Druck"):
			var an: String = g.braucht.get("sprit", "%s.aus" % g.name)
			var b := Rect2(x, y, w, 8)
			_bild.draw_rect(b, GRUND)
			var gut := Rect2(x + w * Stellwerk.DRUCK_MIN / 10.0, y, w * (Stellwerk.DRUCK_MAX - Stellwerk.DRUCK_MIN) / 10.0, 8)
			_bild.draw_rect(gut, Color(GUT, 0.35)) # hier fuehlen sich Triebwerke wohl
			var p := clampf(float(werk.druck.get(an, 0.0)) / 10.0, 0.0, 1.0)
			_bild.draw_rect(Rect2(x + w * p - 2, y - 2, 4, 12), AMBER if q[1] else WARN)
			y += 15
		if u >= 0.0:
			_bild.draw_rect(Rect2(x, y, w, 8), GRUND)
			_bild.draw_rect(Rect2(x, y, w * u, 8), AMBER if q[1] else WARN)
			y += 15
	return y + 6


func _einstellung(g: Netz.Geraet, q: Array, i: int, x: float, y: float, w: float, da: bool) -> float:
	var stufen: Array = q[2]
	var kurz: bool = stufen.size() == 2 # zwei Stufen passen neben den Titel
	var hoch := 30.0 if kurz else 54.0
	if i == zeile and da:
		_bild.draw_rect(Rect2(x - 16, y - 2, 4, hoch - 2), AMBER)
	_wort(Vector2(x, y + (18 if kurz else 15)), String(q[1]).trim_prefix("Abgang: "), 15, (AMBER if i == zeile else MATT) if da else LEISE.lightened(0.2), null, w * 0.64 if kurz else w)
	var ist := stufe(g, q[0])
	var soll: int = entwurf.wert if entwurf.get("key", "") == q[0] else -1
	var x0 := x + w * 0.66 if kurz else x
	var b := (w * 0.34 if kurz else w) / stufen.size()
	for k in stufen.size():
		var r := Rect2(x0 + k * b, y if kurz else y + 21, b - 3, 26)
		_bild.draw_rect(r, GRUND)
		var c := MATT if da else LEISE.lightened(0.2)
		if da and _knopf(r, _klick.bind(i, q[0], k)):
			_bild.draw_rect(r, LEISE)
		if k == ist:
			_bild.draw_rect(r, (AMBER if da else LEISE) if soll < 0 else MATT)
			c = GRUND
		if k == soll:
			_bild.draw_rect(r, AMBER, false, 2.0)
			c = AMBER
		_wort(r.position + Vector2(0, 18), stufen[k], 14 if stufen[k].length() < 12 else 12, c, null, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	return y + hoch + 4


## Erster Klick sucht aus und zeigt die Folgen, ein zweiter auf dieselbe Stufe uebernimmt.
func _klick(i: int, key: String, wert: int) -> void:
	zeile = i
	if entwurf.get("key", "") == key and entwurf.get("wert", -1) == wert:
		uebernehmen()
	else:
		entwerfen(key, wert)


func _vorschau_malen(x: float, y: float, w: float) -> void:
	_wort(Vector2(x, y + 13), "Wenn du das übernimmst", 13, MATT)
	y += 20
	if entwurf.size():
		for q: Array in stellbar(wahl):
			if q[0] == entwurf.key and String(q[3][entwurf.wert]) != "":
				y += _absatz(Vector2(x, y), q[3][entwurf.wert], 14, AMBER, w) + 5
	if vorschau.is_empty():
		_absatz(Vector2(x, y), "Sonst ändert sich nichts.", 14, MATT, w)
	for q: Array in vorschau:
		_bild.draw_rect(Rect2(x, y + 3, 3, 12), GUT if q[1] else WARN)
		y += _absatz(Vector2(x + 10, y), q[0], 14, AMBER if q[1] else WARN, w - 10) + 5

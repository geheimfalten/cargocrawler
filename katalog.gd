extends CanvasLayer
## Teilekatalog (Taste Tab): Datenblaetter aller Module mit Funktion, gezeichnet aus den echten Modellen.
## Inhalt steht in data/katalog.json. Wer beim Aufschlagen ein Modul ansieht, landet gleich auf dessen Blatt.
## Waehrend man liest, steht das Spiel.
## Dieselben Seiten laufen auf Bildschirmen in der Welt (Wandanzeigen, Verwaltungscomputer). Dort liest man mit Taste B, und die Welt laeuft weiter.

const FORM := preload("res://katalog_form.gdshader")
const STRICH := preload("res://katalog_strich.gdshader")
const LISTE := 284.0                 ## Breite der Liste
const ZEILE := 21.0
const MEDIEN := {"strom": "Strom", "sprit": "Treibstoff", "wasser": "Wasser", "daten": "Signal", "schub": "Schub"}
const FARBE := {"strom": Color("e2b235"), "sprit": Color("cf4336"), "wasser": Color("3f92cc"), "daten": Color("8b979d"), "schub": Color("ea7a26")}
## Diese Modelle stehen auf einem gemeinsamen Blatt
const GLEICH := {"arm_sockel": "greifarm", "arm_ober": "greifarm", "arm_unter": "greifarm", "arm_hand": "greifarm", "arm_finger": "greifarm",
	"ab_arm_ober": "ab_arm_sockel", "ab_arm_unter": "ab_arm_sockel", "ab_arm_hand": "ab_arm_sockel", "ab_walze": "ab_arm_sockel", "ab_bohrgestaenge": "ab_lafette", "ab_bohrloch": "ab_lafette",
	"tt_ring": "tt_trichter", "tt_gestell": "tt_trichter", "tt_schalter": "tt_trichter", "kl_kopf": "kl_rumpf", "kl_sohle": "kl_rumpf", "kl_fuehler": "kl_rumpf", "kl_greifer": "kl_rumpf",
	"li_kopf": "li_sockel", "ma_glied": "ma_fuss", "ma_spitze": "ma_fuss", "nd_vierer": "nd_einzel", "fk_hoerer": "fk_funkgeraet", "fk_knopf": "fk_funkgeraet", "sc_karte_blau": "sc_leser", "sc_karte_gelb": "sc_leser", "sc_karte_rot": "sc_leser"}
const Bildschirm := preload("res://bildschirm.gd")
## Modelle mit Bildschirm: Mitte des Glases, Neigung in Grad, Groesse in Metern. Alle zeigen nach -Z.
const GLAS := {"f_anzeige": [Vector3(0.02, 0.026, -0.0625), 0.0, Vector2(0.989, 0.566)], "rt_verwaltung": [Vector3(0.36, 0.1311, -0.1234), -8.0, Vector2(0.57, 0.37)]}
const WEIT := 40.0                   ## Abstand der Zeichenkamera

const Wert := preload("res://wert.gd")
const Laden := preload("res://laden.gd")
const Leser := preload("res://datenleser.gd")
const Markt := preload("res://markt.gd")
const Marktblatt := preload("res://marktblatt.gd")
const Post := preload("res://post.gd")
const Auftrag := preload("res://auftrag.gd")
static var gefunden: Array[String] = []      ## Fundstuecke, die der Spieler schon in der Hand oder im Blick hatte
static var papiere: Array[String] = []       ## gelesene Frachtpapiere

var orte := {}                       ## data/orte.json: was es wo gibt, nachgezaehlt mit tools/ortsregister.gd
var leser: Leser                     ## Modulleser und lose Datenmodule
var _ziel := {}                      ## Ort -> Name des Ziels auf der Sternenkarte, bei dem er kreist
var _papier := {}                    ## id -> Eintrag aus data/papiere.json
var _dinge := {}                     ## id -> Eintrag aus data/items.json
var _anlass: Loot                    ## das Stueck, wegen dem aufgeschlagen wurde: Zustand und Preis gelten dafuer
var _gebote: Array = []              ## [[Wer, Betrag]]
var _rat := ""
var haupt: Node                      ## Hauptszene: Blick, Level, Anzeige
var daten := {}
var module: Array = []
var _stellen := {}                   ## Modell -> Einstellungen
var zeilen: Array = []               ## Liste: Gruppentitel (String) oder Nummer des Moduls (int)
var wahl := 0
var stelle := 0                      ## Ausfuehrung auf dem Blatt: 0 Standard, sonst Nummer in _reihe[id]
var blatt := {}                      ## das aufgeschlagene Blatt samt Ausfuehrung
var _reihe := {}                     ## Modell -> Ausfuehrungen aus module.json
var _von := {}                       ## Modell einer Ausfuehrung -> [Modell des Blatts, Nummer]
var _nr := -1
var _reiter: Array[Rect2] = []       ## Ausfuehrungen auf dem Blatt, zum Anklicken
var offen := false
var dreh := Vector2(-0.62, 0.42)
var nah := 1.0
var rollen := 0.0
var am: Node3D                       ## Bildschirm, an dem gerade gelesen wird
var _schirme: Array[Dictionary] = [] ## {node, glas, netz, geraet, strom, hell}
var glas: Bildschirm                 ## Bild fuer alle Bildschirme und Fahrt davor
var _hier := {}                      ## Modell -> Anzahl auf diesem Schiff
var _maus := Input.MOUSE_MODE_CAPTURED
var _halb := Vector3.ONE             ## halbe Abmessungen
var _mitte := Vector3.ZERO
var _zieht := false
var _buehne: Node3D
var _stoff: ShaderMaterial
var _sicht: Array[SubViewport] = []  ## Schraegbild, Vorderseite, Seite, Draufsicht
var _kamera: Array[Camera3D] = []
var _bild: Array[TextureRect] = []
var _grund: Control
var _oben: Control
var _wink: Control
var _norm: SystemFont
var _fett: SystemFont
var _hand: SystemFont


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	daten = JSON.parse_string(FileAccess.get_file_as_string("res://data/katalog.json"))
	if FileAccess.file_exists("res://data/module.json"): # Einstellungen stehen im Steckbrief der Modulart
		var arten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
		for a: Dictionary in arten.values():
			_stellen[a.modell] = a.get("einstellungen", {})
			var r: Array = (a.get("varianten", {}) as Dictionary).values()
			if r.size():
				_reihe[a.modell] = r
			for k in r.size():
				_stellen[r[k].modell] = r[k].get("einstellungen", {})
				_von[r[k].modell] = [a.modell, k + 1]
	for g: String in daten.gruppen:
		for q: Dictionary in daten.module:
			if q.gruppe == g:
				module.push_back(q)
	_orte_laden()
	for d: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json")):
		_dinge[d.id] = d
	for d: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/papiere.json")).papiere:
		_papier[d.id] = d
	for d: Dictionary in Post.papiere(): # was die Leute im Markt inzwischen geschrieben haben
		_papier[d.id] = d
	for id in gefunden:
		_fund(id)
	for id in papiere:
		_fund(id)
	for d: Dictionary in Leser.alle():
		if Leser.steckt(d.id):
			_fund(d.id)
	module.append_array(Marktblatt.blaetter())
	_ordnen()
	_norm = _schrift(["Bahnschrift", "DIN Alternate", "Arial"], 400)
	_fett = _schrift(["Bahnschrift", "DIN Alternate", "Arial"], 700)
	_hand = _schrift(["Segoe Print", "Ink Free", "Comic Sans MS"], 400)
	_wink = _flaeche(_wink_malen)
	_wink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grund = _flaeche(_blatt_malen)
	for k in 4:
		var t := TextureRect.new()
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.material = ShaderMaterial.new()
		(t.material as ShaderMaterial).shader = STRICH
		_grund.add_child(t)
		_bild.push_back(t)
	_oben = Control.new()
	_oben.set_anchors_preset(Control.PRESET_FULL_RECT)
	_oben.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_oben.draw.connect(_marken_malen)
	_grund.add_child(_oben)
	_grund.visible = false
	_grund.gui_input.connect(_griff)
	_grund.resized.connect(func() -> void:
		if _sicht.size():
			_zeigen())
	if haupt:
		_schirme_suchen()
		_papiere_auslegen()
		leser = Leser.new()
		leser.haupt = haupt
		leser.katalog = self
		haupt.level.add_child(leser)


func _schrift(namen: Array, dicke: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(namen)
	f.font_weight = dicke
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return f


func _flaeche(malen: Callable) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(malen)
	add_child(c)
	return c


# --- Orte, Funde und Papiere -------------------------------------------------------------------------

func _orte_laden() -> void:
	if FileAccess.file_exists("res://data/orte.json"):
		orte = JSON.parse_string(FileAccess.get_file_as_string("res://data/orte.json"))
	var reihe: Array = daten.orte.keys()
	for o: String in orte: # gezaehlt, aber noch ohne Text
		if not reihe.has(o):
			reihe.push_back(o)
	for o: String in reihe:
		if orte.has(o) and (haupt == null or haupt.ORTE.has(o) or o == "unterschlupf" and Leser.steckt("dm_grundriss")): # wohin man noch nicht kommt, steht auch nicht im Katalog
			_ort_blatt(o)
	if ResourceLoader.exists("res://orbit/system.gd"): # die Orte der Sternenkarte
		var s: Script = load("res://orbit/system.gd")
		var k := s.get_script_constant_map()
		for nr in (k.ORTE as Array).size(): # welches Schiff bei welchem Ziel kreist, sagt die Sternenkarte selbst
			for o: String in s.an_bord(nr, false):
				_ziel[o] = String(k.ORTE[nr].name)
		for o: Dictionary in k.get("ORTE", []):
			var netz: String = k.KOERPER[o.bei].netz
			if ResourceLoader.exists("res://assets/meshes/%s.res" % netz):
				module.push_back({"id": netz, "gruppe": "Sternenkarte", "himmel": o, "name": o.name, "typ": "", "hersteller": "register", "zweck": o.text})


func _ort_blatt(o: String) -> void:
	var t: Array = daten.orte.get(o, ["", ""])
	module.push_back({"id": "ort_" + o, "gruppe": "Orte", "ort": o, "name": orte[o].titel, "typ": t[0], "hersteller": "register", "zweck": t[1]})


## Ein Blatt fuer ein Fundstueck oder ein Papier anlegen. Liefert seine Nummer oder -1.
func _fund(id: String) -> int:
	var k := nummer(id)
	if k >= 0:
		return k
	var m := Leser.eintrag(id)
	if m.size():
		module.push_back({"id": id, "gruppe": "Datenmodule", "dm": m, "wende": true, "name": m.titel, "typ": m.art, "hersteller": m.hersteller, "zweck": m.zweck, "masse": 0.3, "wert": 0})
	elif _papier.has(id):
		var p: Dictionary = _papier[id]
		module.push_back({"id": id, "gruppe": "Papiere", "papier": p, "name": p.titel, "typ": "", "hersteller": "papier", "zweck": ""})
	elif _dinge.has(id) and ResourceLoader.exists("res://assets/meshes/%s.res" % id):
		var d: Dictionary = _dinge[id]
		var felder := int(d.groesse.b) * int(d.groesse.h)
		module.push_back({"id": id, "gruppe": "Fundstücke", "name": d.name, "typ": Laden.GRUPPEN.get(Wert.gruppe(id), Wert.gruppe(id).capitalize()), "hersteller": d.hersteller if daten.hersteller.has(d.hersteller) else "unmarkiert",
			"zweck": d.beschreibung, "beutel": "%d %s%s" % [felder, "Feld" if felder == 1 else "Felder", ", bis %d auf einem Stapel" % int(d.stapel) if int(d.stapel) > 1 else ""], "masse": d.gewicht, "wert": d.wert})
	else:
		return -1
	return module.size() - 1


## Liste nach Gruppen: erst die festen, dann was man unterwegs dazugelernt hat.
func _ordnen() -> void:
	zeilen = []
	for g: String in ["Markt"] + (daten.gruppen as Array) + ["Orte", "Sternenkarte", "Fundstücke", "Papiere", "Datenmodule"]:
		var da := range(module.size()).filter(func(k: int) -> bool: return module[k].gruppe == g)
		if da.size():
			zeilen.push_back(g)
			zeilen.append_array(da)


## Was der Spieler ansieht, bekommt ein Blatt, falls es noch keines hat.
func _merken(id: String) -> int:
	var vorher := module.size()
	var k := _fund(id)
	if module.size() > vorher:
		(papiere if _papier.has(id) else gefunden).push_back(id)
		_ordnen()
	return k


## Papiere dieses Orts schweben in ihrem Raum. Gelesene liegen nicht noch einmal da.
func _papiere_auslegen() -> void:
	var level: Level = haupt.level
	for p: Dictionary in _papier.values().filter(func(q: Dictionary) -> bool: return not q.has("tag")) + Post.hier(haupt.ort, papiere):
		if p.ort != haupt.ort or papiere.has(p.id) or not level.rooms.has(p.raum) or not level.has_mesh(p.modell):
			continue
		var b := (level.rooms[p.raum] as AABB).grow(-0.4)
		var l := Loot.make(p.modell, p.titel, 0.1, 0)
		l.set_meta("papier", p.id)
		l.position = b.position + b.size * Vector3(p.anteil[0], p.anteil[1], p.anteil[2])
		l.rotation = Vector3(0.3, float(p.anteil[2]) * TAU, 0.2)
		l.angular_velocity = Vector3(0.05, 0.12, 0.03)
		level.add_child(l)


## Eingesetzt: Blatt anlegen, beim Grundriss auch das des Unterschlupfs
func datenmodul(id: String) -> void:
	_merken(id)
	if id == "dm_grundriss" and nummer("ort_unterschlupf") < 0 and orte.has("unterschlupf"):
		_ort_blatt("unterschlupf")
	_ordnen()
	_wink.queue_redraw()


## Steckt das Modul im Leser? Vorher zeigt das Blatt nur sein Gehaeuse.
func _lesbar(q: Dictionary) -> bool:
	return q.has("dm") and Leser.steckt(q.id)


# --- Auf- und zuschlagen --------------------------------------------------------------------------

## Welches Blatt gehoert zu dem, was der Marder gerade ansieht oder traegt? -1: keines.
func im_blick() -> int:
	return nummer(modell_im_blick())


func modell_im_blick() -> String:
	var n := ding_im_blick()
	if n == null:
		return ""
	return String(n.get_meta("papier", (n as Loot).id)) if n is Loot else String(n.get_meta("was", ""))


func ding_im_blick() -> Node:
	if haupt == null or haupt.get("hud") == null:
		return null
	if haupt.p.held is Loot:
		return haupt.p.held
	if not (haupt.desk as Dictionary).is_empty() and is_instance_valid(haupt.desk.node):
		return haupt.desk.node
	if is_instance_valid(haupt.hud.target):
		return haupt.hud.target
	var p: Player = haupt.p # sonst das feste Teil, auf das der Blick faellt
	var o: Vector3 = haupt.cam.global_position
	var d: Vector3 = -haupt.cam.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(o + d * 0.4, o + d * 6.0, Player.LAYER_WORLD | Player.LAYER_ITEM, [p.chest.get_rid(), p.pelvis.get_rid()])
	var h := p.get_world_3d().direct_space_state.intersect_ray(q)
	return h.collider as Node if h.size() and is_instance_valid(h.collider) else null


func nummer(modell: String) -> int:
	var id: String = _von[modell][0] if _von.has(modell) else GLEICH.get(modell, modell)
	for k in module.size():
		if module[k].id == id:
			return k
	return -1


func auf(k := -1, modell := "") -> void:
	if offen:
		return
	offen = true
	if k >= 0:
		wahl = k
		_nr = k
		stelle = _von[modell][1] if _von.has(modell) else 0
	_zaehlen()
	_buehne_weg()
	_buehne_bauen()
	_maus = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	get_viewport().disable_3d = true # das Blatt deckt alles zu
	if haupt:
		haupt.hud.visible = false
	_wink.visible = false
	if _grund.get_parent() != self:
		_grund.reparent(self, false)
	_grund.visible = true
	_holen()


func zu() -> void:
	if not offen:
		return
	if am:
		_schirm_zu()
		return
	offen = false
	_grund.visible = false
	_wink.visible = true
	if haupt:
		haupt.hud.visible = true
	get_viewport().disable_3d = false
	get_tree().paused = false
	Input.mouse_mode = _maus
	_buehne_weg()
	if _schirme.size():
		_ruhebild()


func _buehne_weg() -> void:
	for v in _sicht:
		v.queue_free()
	_sicht.clear()
	_kamera.clear()


func _exit_tree() -> void:
	if offen and am == null: # Ortswechsel oder Ende: nichts angehalten zuruecklassen
		get_tree().paused = false
		get_viewport().disable_3d = false


## Was ist auf diesem Schiff verbaut oder liegt herum?
func _zaehlen() -> void:
	_hier = {}
	if haupt == null:
		return
	var da := {}
	for g: Netz.Geraet in haupt.level.netz.geraete.values():
		if Netz.heil(g.node):
			da[g.node] = true
	for q: Dictionary in haupt.level.pulte:
		if Netz.heil(q.node):
			da[q.node] = true
	for s: Ship in haupt.level.ships:
		for q in s.stations:
			if Netz.heil(q.node):
				da[q.node] = true
	for l in Loot.all:
		if not l.piece and nummer(l.id) >= 0:
			da[l] = true
	for s in haupt.level.cutter.fixed:
		if Netz.heil(s.node) and nummer(s.node.get_meta("was", "")) >= 0:
			da[s.node] = true
	for n: Node in da:
		var id: String = (n as Loot).id if n is Loot else String(n.get_meta("was", ""))
		if id.begins_with("arm_"):
			id = "greifarm" if id == "arm_sockel" else ""
		if _von.has(id): # Ausfuehrungen zaehlen beim gemeinsamen Blatt
			id = _von[id][0]
		_hier[id] = int(_hier.get(id, 0)) + 1


func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed) or haupt == null or haupt.bot:
		return
	if taste((e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode else (e as InputEventKey).keycode, e.echo):
		get_viewport().set_input_as_handled()


# --- Bildschirme in der Welt ----------------------------------------------------------------------

## Alle Modelle mit Bildschirm bekommen eine Scheibe mit dem Bild des Katalogs. Strom kommt vom Verteiler des Raums.
func _schirme_suchen() -> void:
	var level: Level = haupt.level
	glas = Bildschirm.new()
	glas.haupt = haupt
	add_child(glas)
	glas.taste.connect(func(k: Key, echo: bool) -> void: taste(k, echo))
	glas.abgerissen.connect(_schirm_zu)
	if not level is Werft and level.has_mesh("f_anzeige"): # Versuch: Im alten Wrack haengt noch keine, eine kommt neben die Rosttuer
		var n := level.stueck("f_anzeige", Transform3D(Basis(Vector3.UP, PI), Vector3(4.5, 0.3, (level.rooms.hangar as AABB).position.z + 0.065)), Vector3.ONE, "hangar")
		level.sight.add(n, "hangar")
		level.cutter._register(n, n.get_child(n.get_child_count() - 1))
	for n in level.get_children():
		var id: String = (n as Loot).id if n is Loot else String(n.get_meta("was", ""))
		if not GLAS.has(id):
			continue
		var m := (n as Loot).mesh_i if n is Loot else n.get_child(n.get_child_count() - 1) as MeshInstance3D
		var g := glas.scheibe(m, GLAS[id])
		var s := {"node": n, "glas": g, "traeger": m, "netz": m.mesh, "geraet": null, "strom": null, "hell": 0.0}
		for x: Dictionary in level.pulte:
			if x.node == n:
				s.geraet = x.geraet
				s.strom = x.geraet
		if s.geraet == null: # die Wandanzeige ist im Bordnetz kein eigenes Geraet
			var x := Netz.Geraet.new()
			x.titel = "Wandanzeige"
			x.pult = "archiv"
			x.grund = "kein Strom"
			s.geraet = x
			for v: Netz.Geraet in level.netz.geraete.values():
				if v.licht.has(n.get_meta("raum", "")):
					s.strom = v
		_schirme.push_back(s)
	if _schirme.is_empty():
		return
	_ruhebild()


## Solange niemand liest, steht die zuletzt aufgeschlagene Seite auf den Bildschirmen. Das kostet nichts.
func _ruhebild() -> void:
	glas.einpassen(_schirme[0].glas)
	if _grund.get_parent() != glas.bild:
		_grund.reparent(glas.bild, false)
	_grund.visible = true
	_buehne_bauen()
	_holen()


## Am Bildschirm lesen: Die Kamera faehrt davor, der Marder haelt sich fest, die Welt laeuft weiter.
func schirm_auf(n: Node3D) -> void:
	if offen:
		return
	if leser and n == leser.node:
		leser.bedienen()
		return
	var s := _schirm_von(n)
	if s.is_empty(): # ein Pult ohne eigenes Glas
		auf()
		return
	offen = true
	am = n
	_zaehlen()
	glas.einpassen(s.glas)
	if _sicht.is_empty():
		_ruhebild()
	else:
		_holen()
	_wink.visible = false
	glas.hin(s.glas)


## Faellt der Blick aufs Glas einer Wandanzeige, gilt sie als Pult, auch wenn ein anderes naeher steht.
func im_visier(o: Vector3, d: Vector3) -> Dictionary:
	var p: Player = haupt.p
	for s in _schirme:
		if not is_instance_valid(s.glas) or not (s.glas as MeshInstance3D).visible:
			continue
		var x := (s.glas as MeshInstance3D).global_transform.orthonormalized()
		if x.origin.distance_to(p.chest.global_position) > 2.3 or d.dot(x.basis.z) > -0.2:
			continue
		var h: Variant = Plane(x.basis.z, x.origin).intersects_ray(o, d)
		if h == null or o.distance_to(h) > o.distance_to(p.aim_point) + 0.25: # etwas steht davor
			continue
		var l := x.affine_inverse() * (h as Vector3)
		var gr := ((s.glas as MeshInstance3D).mesh as QuadMesh).size * 0.5
		if absf(l.x) < gr.x + 0.08 and absf(l.y) < gr.y + 0.08:
			return {"node": s.node, "geraet": s.geraet}
	return {}


func _schirm_von(n: Node3D) -> Dictionary:
	for s in _schirme:
		if is_instance_valid(s.node) and s.node == n:
			return s
	return {}


func _schirm_zu() -> void:
	offen = false
	am = null
	_zieht = false
	glas.weg()
	_wink.visible = true
	_grund.queue_redraw()


func _process(dt: float) -> void:
	for s in _schirme:
		if not is_instance_valid(s.glas):
			continue
		var an: bool = is_instance_valid(s.traeger) and Netz.heil(s.node) and (s.traeger as MeshInstance3D).mesh == s.netz
		(s.glas as MeshInstance3D).visible = an # angeschnitten ist das Glas hin
		var strom: bool = an and (s.strom == null or (s.strom as Netz.Geraet).laeuft)
		if s.strom != s.geraet:
			(s.geraet as Netz.Geraet).laeuft = strom
		s.hell = move_toward(s.hell, 1.0 if strom else 0.0, dt * (1.6 if strom else 5.0))
		((s.glas as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("an", s.hell)
		if am and s.node == am and not strom:
			_schirm_zu()
			haupt.hud.say("Der Bildschirm ist aus", 3.0)


func taste(k: Key, echo := false) -> bool:
	if not offen:
		if k == KEY_TAB and not echo:
			var was := modell_im_blick()
			var ding := ding_im_blick()
			_anlass = ding as Loot if ding is Loot else null
			auf(_merken(was), was)
			return true
		if k == KEY_B and not echo and leser and leser.bereit(): # loslassen genuegt, der Leser greift zu
			haupt.p.drop()
			return true
		return false
	match k:
		KEY_TAB, KEY_ESCAPE:
			if not echo:
				zu()
		KEY_W, KEY_UP:
			blaettern(-1)
		KEY_S, KEY_DOWN:
			blaettern(1)
		KEY_A, KEY_LEFT:
			springen(-1)
		KEY_D, KEY_RIGHT:
			springen(1)
		KEY_Q:
			ausfuehrung(-1)
		KEY_E:
			ausfuehrung(1)
	return true


func blaettern(d: int) -> void:
	var i := zeilen.find(wahl)
	while true: # in der Reihenfolge der Liste, Gruppentitel ueberspringen
		i = posmod(i + d, zeilen.size())
		if zeilen[i] is int:
			wahl = zeilen[i]
			break
	_holen()


## Naechste oder vorige Ausfuehrung desselben Moduls.
func ausfuehrung(d: int) -> void:
	var n: int = (_reihe.get(module[wahl].id, []) as Array).size() + 1
	if n > 1:
		stelle = posmod(stelle + d, n)
		_holen()


## Blatt der Modulart, ueberschrieben mit den Werten der Ausfuehrung. Bedarf, Ausbau und Ausfall sind gleich.
func _gemischt() -> Dictionary:
	var q: Dictionary = module[wahl]
	var r: Array = _reihe.get(q.id, [])
	stelle = clampi(stelle, 0, r.size())
	if stelle == 0:
		if Wert.tabelle().has(q.id) and not q.has("ort"): # Gewicht und Wert stehen nur an einer Stelle
			q = q.duplicate()
			q.wert = Wert.tabelle()[q.id][0]
			q.masse = Wert.tabelle()[q.id][1]
		return q
	var a: Dictionary = r[stelle - 1]
	q = q.duplicate()
	for k: String in ["notiz", "marken", "werbung"]:
		q.erase(k)
	q.merge({"id": a.modell, "name": a.titel, "typ": a.typ, "hersteller": a.hersteller, "masse": a.kg, "wert": a.wert, "zweck": "%s %s" % [q.zweck, a.info]}, true)
	return q


## Zum Anfang der naechsten oder vorigen Gruppe.
func springen(d: int) -> void:
	var g := zeilen.filter(func(x: Variant) -> bool: return x is String)
	wahl = zeilen[zeilen.find(g[posmod(g.find(module[wahl].gruppe) + d, g.size())]) + 1]
	_holen()


func _griff(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var b := e as InputEventMouseButton
		var links := b.position.x < LISTE
		if b.button_index == MOUSE_BUTTON_LEFT:
			if b.pressed:
				for k in _reiter.size():
					if _reiter[k].has_point(b.position):
						stelle = k
						_holen()
						return
			_zieht = b.pressed and _feld(0).has_point(b.position)
			if b.pressed and links:
				var k := floori((b.position.y - 64.0 + rollen) / ZEILE)
				if b.position.y > 64.0 and k >= 0 and k < zeilen.size() and zeilen[k] is int:
					wahl = zeilen[k]
					_holen()
		elif b.pressed and b.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var d := -1.0 if b.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
			if links:
				rollen = clampf(rollen + d * ZEILE * 3.0, 0.0, _rollen_max())
				_grund.queue_redraw()
			elif _feld(0).has_point(b.position):
				nah = clampf(nah * (1.0 - d * 0.12), 0.7, 5.0)
				_zeigen()
	elif e is InputEventMouseMotion and _zieht:
		var r := (e as InputEventMouseMotion).relative
		dreh = Vector2(dreh.x - r.x * 0.008, clampf(dreh.y + r.y * 0.008, -1.5, 1.5))
		_zeigen()


# --- Zeichnung ------------------------------------------------------------------------------------

func _buehne_bauen() -> void:
	_stoff = ShaderMaterial.new()
	_stoff.shader = FORM
	var welt := World3D.new()
	for k in 4:
		var v := SubViewport.new()
		v.world_3d = welt
		v.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF # sonst hinkt die Kamera nach
		v.transparent_bg = true
		v.use_hdr_2d = true # die Tiefe braucht mehr als 256 Stufen
		v.positional_shadow_atlas_size = 0
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(v)
		var c := Camera3D.new()
		c.projection = Camera3D.PROJECTION_ORTHOGONAL
		c.near = 0.5
		c.far = WEIT * 2.0
		v.add_child(c)
		c.current = true
		_sicht.push_back(v)
		_kamera.push_back(c)
		(_bild[k].material as ShaderMaterial).set_shader_parameter("bild", v.get_texture())
		_bild[k].texture = v.get_texture()
	_buehne = Node3D.new()
	_sicht[0].add_child(_buehne)


func _netz(id: String, xf := Transform3D.IDENTITY) -> void:
	var pfad := "res://assets/meshes/%s.res" % id
	if not ResourceLoader.exists(pfad):
		push_warning("Katalog ohne Modell: " + id)
		return
	var m := MeshInstance3D.new()
	m.mesh = load(pfad)
	m.material_override = _stoff
	m.transform = xf
	_buehne.add_child(m)


## Blatt aufschlagen: Modell auf die Buehne stellen und einpassen.
func _holen() -> void:
	if wahl != _nr:
		_nr = wahl
		stelle = 0
	blatt = _gemischt()
	var q := blatt
	_preisen()
	for n in _buehne.get_children():
		n.free()
	_buehne.transform = Transform3D.IDENTITY
	if q.get("teile", "") == "greifarm":
		_netz("arm_sockel")
		var a := Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 0.8, 0))
		var b := a * Transform3D(Basis(Vector3.RIGHT, 1.75), Vector3(0, 3.0, 0))
		var h := b * Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 2.7, 0))
		_netz("arm_ober", a)
		_netz("arm_unter", b)
		_netz("arm_hand", h)
		for k in 2:
			_netz("arm_finger", h * Transform3D(Basis(Vector3.BACK, -0.3 if k == 0 else 0.3) * (Basis.IDENTITY if k == 0 else Basis(Vector3.UP, PI)), Vector3(0.26 if k == 0 else -0.26, 0.42, 0)))
	elif not q.has("ort") and not q.has("markt"):
		_netz(q.papier.modell if q.has("papier") else q.id)
	var box := AABB()
	var erst := true
	for m: MeshInstance3D in _buehne.get_children():
		var b := m.transform * m.mesh.get_aabb()
		box = b if erst else box.merge(b)
		erst = false
	_mitte = box.get_center()
	_halb = box.size * 0.5 if not erst else Vector3.ONE
	if q.get("wende", false): # diese Modelle zeigen mit der Bedienseite nach -Z
		_buehne.transform = Transform3D(Basis(Vector3.UP, PI), _mitte - Basis(Vector3.UP, PI) * _mitte)
	nah = 1.0
	dreh = Vector2(q.blick[0], q.blick[1]) if q.has("blick") else Vector2(-0.62, 0.42)
	_marken_setzen(q.get("marken", []))
	# Liste mitfuehren
	var y := zeilen.find(wahl) * ZEILE
	var hoch := _grund.size.y - 64.0 - 44.0
	rollen = clampf(rollen, maxf(0.0, y + ZEILE * 2.0 - hoch), maxf(0.0, y - ZEILE * 2.0))
	rollen = clampf(rollen, 0.0, _rollen_max())
	_zeigen()


## Was bringt dieses Teil, und sollte man es behalten? Gilt fuer das angesehene Stueck, sonst fuer ein heiles.
func _preisen() -> void:
	_gebote = []
	_rat = ""
	if haupt and am:
		_anlass = haupt.p.held as Loot if is_instance_valid(haupt.p.held) else null
	if blatt.has("ort") or blatt.has("himmel") or blatt.has("papier") or not blatt.has("wert"):
		return
	var hier: bool = is_instance_valid(_anlass) and _anlass.id == blatt.id and not _anlass.has_meta("ware")
	var w: int = _anlass.value if hier else int(blatt.wert)
	if w <= 0:
		return
	_gebote = _bieten(w, Wert.gruppe(blatt.id, true))
	_rat = Wert.rat(blatt.id, _anlass.share if hier else 1.0, _gebote, haupt.hud.done if haupt else {})


func _bieten(w: int, g: String) -> Array:
	var buch := {}
	if haupt and haupt.get("laden") and is_instance_valid(haupt.laden): # beim Haendler zaehlt, was er heute schon genommen hat
		buch = {haupt.laden.schiff: {"satt": haupt.laden.satt}}
	return Wert.gebote(w, g, (Laden.buch as Dictionary).merged(buch, true))


## Hinweise stehen in der Datei als Anteil der halben Masse (-1 bis 1, wie auf dem Blatt gesehen) und rasten auf der naechsten Ecke ein.
func _marken_setzen(liste: Array) -> void:
	_marken = []
	var ziele: Array[Vector3] = []
	for m: Array in liste:
		ziele.push_back(_mitte + _halb * Vector3(m[1], m[2], m[3]))
		_marken.push_back([m[0], ziele[-1], Vector3.ZERO, INF])
	if _marken.is_empty():
		return
	var auge := Basis.from_euler(Vector3(-dreh.y, dreh.x, 0)).z
	for x: MeshInstance3D in _buehne.get_children():
		var a := x.mesh.surface_get_arrays(0)
		var xf := _buehne.transform * x.transform
		var ecken: PackedVector3Array = xf * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var lage: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in _marken.size():
			var m: Array = _marken[i]
			var ziel := ziele[i]
			var bd: float = m[3]
			for k in ecken.size():
				var d := ecken[k].distance_squared_to(ziel)
				if d < bd and (xf.basis * lage[k]).dot(auge) > 0.12: # nur, was man von hier aus sieht
					bd = d
					m[1] = ecken[k]
					m[2] = xf.basis * lage[k]
			m[3] = bd


var _breite := 1.0                   ## halbe Breite des Schraegbilds in Metern
var _marken: Array = []              ## [Text, Ort, Flaechenlage, Abstand]


func _rollen_max() -> float:
	return maxf(0.0, zeilen.size() * ZEILE - (_grund.size.y - 64.0 - 44.0))


## Zeichenfelder auf dem Blatt: 0 Schraegbild, 1 vorn, 2 Seite, 3 oben.
func _feld(k: int) -> Rect2:
	var b := _blatt()
	var w := b.size.x - 372.0
	var oben := b.size.y * 0.60
	if k == 0:
		return Rect2(b.position + Vector2(24, 24), Vector2(w - 36, oben - (24 if _gebote.is_empty() else 70)))
	return Rect2(b.position + Vector2(24 + (k - 1) * (w - 36) / 3.0, oben + 14), Vector2((w - 36) / 3.0, b.size.y - oben - 38))


func _blatt() -> Rect2:
	return Rect2(LISTE + 14, 16, _grund.size.x - LISTE - 30, _grund.size.y - 32)


func _zeigen() -> void:
	if _sicht.is_empty():
		return
	var r := _halb.length()
	_stoff.set_shader_parameter("vorn", WEIT - r)
	_stoff.set_shader_parameter("tiefe", r * 2.0)
	var ink := Color(String(daten.hersteller[blatt.hersteller].tinte))
	var blick: Array[Basis] = [Basis.from_euler(Vector3(-dreh.y, dreh.x, 0)), Basis.IDENTITY, Basis(Vector3.UP, PI * 0.5), Basis(Vector3.RIGHT, -PI * 0.5)]
	# die drei Risse teilen sich einen Massstab
	var platz := _feld(1).size - Vector2(56, 62)
	var mass := maxf(maxf(_halb.x, _halb.z) * 2.0 / platz.x, maxf(_halb.y, _halb.z) * 2.0 / platz.y)
	for k in 4:
		var f := _feld(k)
		if k > 0:
			f = Rect2(f.get_center() - platz * 0.5 + Vector2(8, -6), platz)
		elif _lesbar(blatt): # oben steht der Inhalt, darunter das Modul
			f = _feld(1).merge(_feld(3)).grow(-10)
		_bild[k].visible = not blatt.has("markt") and not blatt.has("ort") and not blatt.has("papier") and not (_lesbar(blatt) and (k > 0 or blatt.id == "dm_ausleihe")) and (k == 0 or not blatt.has("himmel"))
		_bild[k].position = f.position
		_bild[k].size = f.size
		_sicht[k].size = Vector2i(f.size * 2.0)
		var hoch := mass * f.size.y
		if k == 0: # so weit weg, dass das gedrehte Teil immer ins Feld passt
			var b := blick[0].inverse()
			var e := Vector2.ZERO
			for s in 8:
				var p := b * (_halb * Vector3(1 if s & 1 else -1, 1 if s & 2 else -1, 1 if s & 4 else -1))
				e = e.max(Vector2(absf(p.x), absf(p.y)))
			hoch = maxf(e.y * 2.32, e.x * 3.0 * f.size.y / f.size.x) / nah # seitlich bleibt Platz fuer die Hinweise
			_breite = e.x
		_kamera[k].size = hoch * 1.02
		_kamera[k].transform = Transform3D(blick[k], _mitte + blick[k].z * WEIT)
		_sicht[k].render_target_update_mode = SubViewport.UPDATE_ONCE
		var m := _bild[k].material as ShaderMaterial
		m.set_shader_parameter("tinte", ink)
	_grund.queue_redraw()
	_oben.queue_redraw()


## Ort am Modell -> Ort auf dem Blatt
func _punkt(k: int, w: Vector3) -> Vector2:
	var v := _kamera[k].transform.affine_inverse() * w
	var s := _bild[k].size.y / _kamera[k].size
	return _bild[k].position + _bild[k].size * 0.5 + Vector2(v.x, -v.y) * s


# --- Malen ----------------------------------------------------------------------------------------

func _wort(c: Control, at: Vector2, t: String, z: int, col: Color, f: Font = null, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	c.draw_string(f if f else _norm, at, t, al, w, z, col)


## Mehrzeiliger Text, liefert seine Hoehe.
func _absatz(c: Control, at: Vector2, t: String, z: int, col: Color, w: float, f: Font = null) -> float:
	var s: Font = f if f else _norm
	c.draw_multiline_string(s, at + Vector2(0, s.get_ascent(z)), t, HORIZONTAL_ALIGNMENT_LEFT, w, z, -1, col)
	return s.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w, z).y


func _wink_malen() -> void:
	if offen or _im_modell == "":
		return
	var k := _im_blick
	var s := _wink.size
	var ding: Loot = _im_ding if is_instance_valid(_im_ding) else null
	if ding and Wert.verkaeuflich(ding) and ding.value > 0:
		var q := _bieten(ding.value, Wert.gruppe(ding.id, ding.is_module))
		var b := Wert.bestes(q)
		var z := "Bergenetz %d Cr" % q[0][1] + ("   %s %d Cr" % q[b] if b else "")
		if Hud.NEEDS.has(ding.id) and not haupt.hud.done.has(ding.id) and ding.share >= 0.75:
			z = "Fehlt deinem Schiff"
		_wink.draw_string_outline(_norm, Vector2(0, s.y - 66), z, HORIZONTAL_ALIGNMENT_CENTER, s.x, 14, 5, Color(0, 0, 0, 0.55))
		_wort(_wink, Vector2(0, s.y - 66), z, 14, Color(0.98, 0.87, 0.55), null, s.x, HORIZONTAL_ALIGNMENT_CENTER)
	var m := Leser.eintrag(_im_modell)
	if m.size():
		for z: Array in [["%s   Zuletzt bei %s" % [m.notiz, m.von], 66, Color(0.98, 0.9, 0.72)], ["B oder loslassen: einsetzen" if _nah else "Lesbar im Modulleser, Werkstatt im Unterschlupf", 48, Color(0.5, 0.95, 0.85) if _nah else Color(0.8, 0.86, 0.88)]]:
			_wink.draw_string_outline(_norm, Vector2(0, s.y - z[1]), z[0], HORIZONTAL_ALIGNMENT_CENTER, s.x, 14, 5, Color(0, 0, 0, 0.55))
			_wort(_wink, Vector2(0, s.y - z[1]), z[0], 14, z[2], null, s.x, HORIZONTAL_ALIGNMENT_CENTER)
		return
	if not _im_modell in papiere and _papier.has(_im_modell):
		_wink.draw_string_outline(_norm, Vector2(0, s.y - 48), "Tab: lesen", HORIZONTAL_ALIGNMENT_CENTER, s.x, 14, 5, Color(0, 0, 0, 0.55))
		_wort(_wink, Vector2(0, s.y - 48), "Tab: lesen", 14, Color(0.8, 0.86, 0.88), null, s.x, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var t := "Tab: Datenblatt %s" % (_reihe[_von[_im_modell][0]][_von[_im_modell][1] - 1].titel if _von.has(_im_modell) else (module[k].name if k >= 0 else (_dinge[_im_modell].name if _dinge.has(_im_modell) else "")))
	if k < 0 and not _dinge.has(_im_modell):
		return
	_wink.draw_string_outline(_norm, Vector2(0, s.y - 48), t, HORIZONTAL_ALIGNMENT_CENTER, s.x, 14, 5, Color(0, 0, 0, 0.55))
	_wort(_wink, Vector2(0, s.y - 48), t, 14, Color(0.8, 0.86, 0.88), null, s.x, HORIZONTAL_ALIGNMENT_CENTER)


var _im_blick := -1
var _im_modell := ""
var _im_ding: Loot
var _im_wert := -1
var _nah := false       ## die Pfote haelt ein Datenmodul vor den Leser
var _tick := 0


func _physics_process(dt: float) -> void:
	_tick += 1
	if haupt and not get_tree().paused: # die Wirtschaft laeuft ueberall weiter, nur beim Lesen steht sie
		var neu := Markt.laufen(dt)
		Post.laufen()
		var gesucht := Auftrag.laufen()
		if (neu != "" or gesucht != "") and not haupt.bot and haupt.hud.msg_t <= 0.0:
			haupt.hud.say("%s: %s" % [Markt.daten().zeitung, neu] if neu != "" else gesucht, 7.0)
	if offen or _tick % 8 != 0:
		return
	var was := "" if haupt and (haupt.rig or haupt.zentrale and haupt.zentrale.offen) else modell_im_blick()
	var k := nummer(was)
	var ding := ding_im_blick() as Loot if was != "" else null
	var w := ding.value if ding else -1
	var nah_ := leser != null and leser.bereit()
	if k != _im_blick or was != _im_modell or w != _im_wert or nah_ != _nah:
		_nah = nah_
		_im_ding = ding
		_im_wert = w
		_im_modell = was
		_im_blick = k
		_wink.queue_redraw()


func _blatt_malen() -> void:
	if glas:
		glas.frisch = 4
	var g := _grund
	g.draw_rect(Rect2(Vector2.ZERO, g.size), Color("121413"))
	_liste_malen(g)
	var q := blatt
	var h: Dictionary = daten.hersteller[q.hersteller]
	var ink := Color(String(h.tinte))
	var matt := Color(ink, 0.72)
	var fein := Color(ink, 0.28)
	var b := _blatt()
	g.draw_rect(b, Color(String(h.papier)))
	# Millimeterpapier, Rand und Feldmarken
	var raster := Color(ink, 0.055)
	var x := b.position.x + 12
	while x < b.end.x - 12:
		g.draw_line(Vector2(x, b.position.y + 12), Vector2(x, b.end.y - 12), raster)
		x += 16.0
	var y := b.position.y + 12
	while y < b.end.y - 12:
		g.draw_line(Vector2(b.position.x + 12, y), Vector2(b.end.x - 12, y), raster)
		y += 16.0
	g.draw_rect(b.grow(-12), ink, false, 1.5)
	for k in 6:
		var mx := b.position.x + 12 + (b.size.x - 24) * (k + 0.5) / 6.0
		_wort(g, Vector2(mx - 10, b.position.y + 10), str(k + 1), 9, matt, null, 20, HORIZONTAL_ALIGNMENT_CENTER)
	for k in 4:
		var my := b.position.y + 12 + (b.size.y - 24) * (k + 0.5) / 4.0
		_wort(g, Vector2(b.position.x + 1, my + 3), "ABCD"[k], 9, matt, null, 10, HORIZONTAL_ALIGNMENT_CENTER)
	var sp := b.end.x - 12 - 336.0 # Textspalte
	g.draw_line(Vector2(sp, b.position.y + 12), Vector2(sp, b.end.y - 12), ink, 1.5)
	var trenn := _feld(1).position.y - 4
	if not q.has("papier") and not _lesbar(q) and not q.has("markt"):
		g.draw_line(Vector2(b.position.x + 12, trenn), Vector2(sp, trenn), fein)
	if q.has("ort"):
		_plan_malen(g, orte[q.ort], ink, matt, fein)
	elif q.has("markt"):
		Marktblatt.malen(self, g, q.markt, ink, matt, fein)
	elif _lesbar(q):
		_dm_malen(g, q.dm, ink, matt, fein)
	elif q.has("papier"):
		_papier_malen(g, q.papier, ink, matt, fein)
	if _gebote.size():
		_gebote_malen(g, ink, matt, fein)
	_kopf_malen(g, q, h, Vector2(sp + 16, b.position.y + 26), 304.0, ink, matt, fein)


func _liste_malen(g: Control) -> void:
	var bern := Color("c9b98f")
	var unten := g.size.y - 44.0
	for k in zeilen.size():
		var y := 64.0 + k * ZEILE - rollen
		if y < 50.0 or y > unten:
			continue
		if zeilen[k] is String:
			_wort(g, Vector2(18, y + 16), zeilen[k], 12, Color(bern, 0.62), _fett)
			g.draw_line(Vector2(18, y + 19), Vector2(LISTE - 10, y + 19), Color(bern, 0.2))
			continue
		var q: Dictionary = module[zeilen[k]]
		var an: bool = zeilen[k] == wahl
		if an:
			g.draw_rect(Rect2(10, y, LISTE - 14, ZEILE), bern)
		var col := Color("14120c") if an else Color(bern, 0.95)
		var da := int(_hier.get(q.id, 0)) if q.id != "markt_zeitung" else Marktblatt.ungelesen()
		_wort(g, Vector2(18, y + 15), q.name, 14, col, null, 214)
		if da:
			_wort(g, Vector2(LISTE - 58, y + 15), str(da), 13, Color(col, 0.8), null, 44, HORIZONTAL_ALIGNMENT_RIGHT)
	g.draw_rect(Rect2(0, 0, LISTE + 4, 62), Color("121413"))
	_wort(g, Vector2(18, 34), "Teilekatalog", 22, bern, _fett)
	_wort(g, Vector2(18, 53), "%d Blätter" % module.size(), 12, Color(bern, 0.6))
	_wort(g, Vector2(LISTE - 130, 53), "vor Ort", 12, Color(bern, 0.6), null, 116, HORIZONTAL_ALIGNMENT_RIGHT)
	g.draw_rect(Rect2(0, unten + 4, LISTE + 4, 44), Color("121413"))
	_wort(g, Vector2(18, g.size.y - 24), "W S: blättern   A D: Gruppe   Q E: Ausführung", 12, Color(bern, 0.75))
	_wort(g, Vector2(18, g.size.y - 9), "Maus: drehen, Rad: Größe   %s: zu" % ("Tab" if am == null else "B"), 12, Color(bern, 0.75))


func _zahl(v: float) -> String:
	return (("%.2f" % v) if v < 10.0 else ("%.1f" % v)).trim_suffix("0").trim_suffix(".").replace(".", ",")


## Rechte Spalte: Hersteller, Anschluesse, Bedienung, Ausbau, Randnotiz und Schriftfeld.
func _kopf_malen(g: Control, q: Dictionary, h: Dictionary, at: Vector2, w: float, ink: Color, matt: Color, fein: Color) -> void:
	_zeichen(g, q.hersteller, Rect2(at, Vector2(40, 40)), ink)
	_wort(g, at + Vector2(52, 20), h.name, 22, ink, _fett)
	_wort(g, at + Vector2(52, 37), h.zeile, 13, matt)
	var y := at.y + 52
	g.draw_line(Vector2(at.x - 16, y), Vector2(at.x + w + 16, y), ink, 1.5)
	y += 9
	y += _absatz(g, Vector2(at.x, y), q.name, 23 if String(q.name).length() < 25 else 19, ink, w, _fett)
	if q.typ != "":
		_wort(g, Vector2(at.x, y + 14), "Ohne Typenschild" if q.typ == "ohne" else ("Typ " if q.has("bedienung") else "") + String(q.typ), 15, matt)
		y += 24
	else:
		y += 6
	y += _absatz(g, Vector2(at.x, y), q.zweck, 14, ink, w) + 8
	for z: Array in [["braucht", "Braucht"], ["leitet", "Leitet"], ["gibt", "Liefert"], ["flickt", "Flickt"]]:
		var was: Array = q.get(z[0], [])
		if was.is_empty():
			continue
		_wort(g, Vector2(at.x, y + 13), z[1], 13, matt)
		var x := at.x + 62
		for m: String in was:
			var kann := m.ends_with("?")
			m = m.trim_suffix("?")
			var t: String = MEDIEN[m] + (" (je nach Schiff)" if kann else "")
			var breit := _norm.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			if x > at.x + 62 and x + 16 + breit > at.x + w + 8:
				x = at.x + 62
				y += 18
			g.draw_rect(Rect2(x, y + 3, 11, 11), FARBE[m])
			g.draw_rect(Rect2(x, y + 3, 11, 11), ink, false, 1.0)
			_wort(g, Vector2(x + 16, y + 13), t, 14, ink)
			x += breit + 30
		y += 19
	y += 5
	if q.has("ort"):
		y = _ort_text(g, q.ort, Vector2(at.x, y), w, ink, matt)
	elif q.has("himmel"):
		y = _himmel_text(g, q.himmel, Vector2(at.x, y), w, ink, matt)
	elif q.has("markt"):
		y = Marktblatt.spalte(self, g, q.markt, Vector2(at.x, y), w, ink, matt)
	elif q.has("dm"):
		y = _dm_text(g, q, Vector2(at.x, y), w, ink, matt)
	elif q.has("papier"):
		y = _papier_text(g, q.papier, Vector2(at.x, y), w, ink, matt)
	for z: Array in ([["Bedienen", q.bedienung], ["Wenn es ausfällt", q.ausfall]] if q.has("bedienung") else ([["Im Beutel", q.beutel]] if q.has("beutel") else [])):
		_wort(g, Vector2(at.x, y + 12), z[0], 13, matt)
		y += 16
		y += _absatz(g, Vector2(at.x, y), z[1], 14, ink, w) + 7
	var stell: Dictionary = _stellen.get(q.id, {})
	if stell.size():
		_wort(g, Vector2(at.x, y + 12), "Einstellungen, ab Werk fett", 13, matt)
		y += 16
		for e: String in stell:
			var x := at.x
			_wort(g, Vector2(x, y + 13), e, 14, matt)
			x += maxf(_norm.get_string_size(e, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 10, 76)
			for k in (stell[e].stufen as Array).size():
				var t: String = stell[e].stufen[k]
				var f: Font = _fett if k == int(stell[e].start) else _norm
				_wort(g, Vector2(x, y + 13), t, 14, ink, f)
				x += f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 12
			y += 18
		y += 5
	var schritte: Array = q.get("ausbau", [])
	if schritte.size():
		_wort(g, Vector2(at.x, y + 12), "Ausbau" if q.gruppe != "Flickzeug" else "Fundort", 13, matt)
		y += 16
	var eins := schritte.size() == 1
	for k in schritte.size():
		if not eins:
			_wort(g, Vector2(at.x, y + _norm.get_ascent(14)), "%d" % (k + 1), 14, ink, _fett)
		y += _absatz(g, Vector2(at.x + (0 if eins else 16), y), q.ausbau[k], 14, ink, w - (0 if eins else 16)) + 1
	# Schriftfeld unten, fest
	var u := _blatt().end.y - 12
	var kl := _absatz_hoch(h.klein, 11, w)
	var werb := _absatz_hoch("„%s“" % q.werbung, 13, w) if q.has("werbung") else -13.0
	var f := u - kl - werb - 86
	_unten = f
	_ende = y
	g.draw_line(Vector2(at.x - 16, f), Vector2(at.x + w + 16, f), ink, 1.5)
	if q.has("werbung"):
		_absatz(g, Vector2(at.x, f + 7), "„%s“" % q.werbung, 13, ink, w)
	var t1 := f + werb + 13
	g.draw_line(Vector2(at.x - 16, t1), Vector2(at.x + w + 16, t1), fein)
	var ohne: bool = q.has("markt") or _lesbar(q) or q.has("ort") or q.has("himmel") or q.has("papier")
	var felder := [] if ohne else [["Maße in m", "%s x %s x %s" % [_zahl(_halb.x * 2), _zahl(_halb.y * 2), _zahl(_halb.z * 2)]], ["Gewicht", ("%s kg" % str(q.masse).trim_suffix(".0").replace(".", ",")) if q.has("masse") else "fest verbaut"], ["Wert heil", ("%d Cr" % q.wert) if q.has("wert") else "Altmetall"]]
	var sp := [0.0, 134.0, 226.0]
	for k in felder.size():
		_wort(g, Vector2(at.x + sp[k], t1 + 15), felder[k][0], 11, matt)
		_wort(g, Vector2(at.x + sp[k], t1 + 31), felder[k][1], 14, ink)
		if k:
			g.draw_line(Vector2(at.x + sp[k] - 9, t1), Vector2(at.x + sp[k] - 9, t1 + 38), fein)
	g.draw_line(Vector2(at.x - 16, t1 + 38), Vector2(at.x + w + 16, t1 + 38), fein)
	_wort(g, Vector2(at.x, t1 + 54), h.spruch, 14, ink, _fett)
	_absatz(g, Vector2(at.x, t1 + 58), h.klein, 11, matt, w)
	# Randnotiz der Leute, die damit gearbeitet haben
	if q.has("notiz"):
		var stift := Color("9c1f1a") if Color(String(h.papier)).get_luminance() > 0.35 else Color("ffe9a8" if q.hersteller == "vektra" else "ffd36b")
		if q.hersteller == "tkm": # auf Packpapier braucht es dunkleres Rot
			stift = Color("7a1210")
		var t := "%s  (%s)" % [q.notiz[1], q.notiz[0]]
		var hh := _absatz_hoch(t, 13, w - 6, _hand)
		if y + 6 + hh < f:
			_absatz(g, Vector2(at.x + 3, y + maxf(6.0, minf(22.0, (f - y - hh) * 0.5))), t, 13, stift, w - 6, _hand)
			_ende = y + 6 + hh
		else:
			_ende = y + 6 + hh


# --- Preise, Orte und Papiere malen -------------------------------------------------------------------

## Leiste unter der Zeichnung: Wer zahlt was dafuer?
func _gebote_malen(g: Control, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(0)
	var y := f.end.y + 4
	var am_besten := Wert.bestes(_gebote)
	g.draw_line(Vector2(f.position.x - 12, y), Vector2(f.end.x + 12, y), fein)
	var x := f.position.x
	for k in _gebote.size():
		_wort(g, Vector2(x, y + 16), _gebote[k][0], 12, matt)
		_wort(g, Vector2(x, y + 33), "%d Cr" % _gebote[k][1], 15, ink, _fett if k == am_besten else _norm)
		x += 76
	if is_instance_valid(_anlass) and _anlass.id == blatt.id and _anlass.share < 0.98:
		_wort(g, Vector2(x + 4, y + 16), "Dieses Stück: %d %% erhalten" % roundi(_anlass.share * 100.0), 12, matt)
		_wort(g, Vector2(x + 4, y + 33), _rat, 13, ink, null, f.end.x - x)
	elif _rat != "":
		_absatz(g, Vector2(x + 4, y + 5), _rat, 13, ink, f.end.x - x - 4)


## Seitenriss und Draufsicht eines Orts aus seinen echten Raeumen. Nummern wie in der Spalte daneben.
func _plan_malen(g: Control, o: Dictionary, ink: Color, matt: Color, fein: Color) -> void:
	var von := Vector3.INF
	var bis := -Vector3.INF
	for r: Array in o.raeume:
		von = von.min(Vector3(r[1][0], r[1][1], r[1][2]))
		bis = bis.max(Vector3(r[2][0], r[2][1], r[2][2]))
	var a := _feld(0)
	var c := _feld(1).merge(_feld(3))
	var liste := _wichtig(o)
	for blick in 2: # 0: von der Seite, 1: von oben. Der Bug liegt rechts
		var f := (a if blick == 0 else c).grow(-14)
		f.position.y += 12
		f.size.y -= 12
		_wort(g, f.position + Vector2(0, -6), ("Von der Seite" if blatt.ort == "unterschlupf" else "Von der Seite, Bug rechts") if blick == 0 else "Von oben", 12, matt)
		var h := 1 if blick == 0 else 0
		var mass := minf(f.size.x / (bis.z - von.z), f.size.y / (bis[h] - von[h]))
		var mitte := (von + bis) * 0.5
		var p := func(v: Vector3) -> Vector2: return f.get_center() + Vector2(mitte.z - v.z, mitte[h] - v[h]) * mass # der Bug zeigt im Spiel nach -Z
		for r: Array in o.raeume:
			var e: Vector2 = p.call(Vector3(r[1][0], r[1][1], r[1][2]))
			var z: Vector2 = p.call(Vector3(r[2][0], r[2][1], r[2][2]))
			var kasten := Rect2(e, z - e).abs()
			g.draw_rect(kasten, Color(ink, 0.07))
			g.draw_rect(kasten, ink, false, 1.5)
			if _norm.get_string_size(r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x < kasten.size.x - 6 and kasten.size.y > 16:
				_wort(g, kasten.position + Vector2(4, 13), r[0], 11, ink)
		for k in liste.size():
			var q: Array = liste[k]
			var at: Vector2 = p.call(Vector3(q[3][0], q[3][1], q[3][2]))
			if not f.grow(12).has_point(at):
				continue
			g.draw_circle(at, 8.0, ink)
			_wort(g, at + Vector2(-8, 4), str(k + 1), 11, Color(String(daten.hersteller.register.papier)), _fett, 16, HORIZONTAL_ALIGNMENT_CENTER)
		if haupt and haupt.get("ort") == ("wrack" if blatt.ort == "unterschlupf" else blatt.ort) and f.has_point(p.call(haupt.p.com)):
			g.draw_arc(p.call(haupt.p.com), 6.0, 0, TAU, 20, Color("c0392b"), 2.5, true)
			_wort(g, (p.call(haupt.p.com) as Vector2) + Vector2(10, 4), "du", 12, Color("c0392b"), _fett)


## Die lohnendsten Teile eines Orts: erst was dem eigenen Schiff fehlt, dann nach Wert. Gleiches am selben Platz nur einmal.
func _wichtig(o: Dictionary) -> Array:
	var fertig: Dictionary = haupt.hud.done if haupt else {}
	var da := {}
	var out := []
	for q: Array in o.module:
		var s := "%s|%s" % [q[0], q[4]]
		if not da.has(s):
			da[s] = true
			out.push_back(q)
	var fehlt := func(q: Array) -> bool: return Hud.NEEDS.has(q[0]) and not fertig.has(q[0])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[2] > y[2] if fehlt.call(x) == fehlt.call(y) else fehlt.call(x))
	return out.slice(0, 9)


func _ort_text(g: Control, wo: String, at: Vector2, w: float, ink: Color, matt: Color) -> float:
	var o: Dictionary = orte[wo]
	var y := at.y
	var geld := 0
	for q: Array in o.module:
		geld += int(q[2])
	if _ziel.has(wo) and not (wo == "eigner" and haupt and haupt._stand.flug): # das eigene Schiff bleibt nicht im Dock
		_wort(g, Vector2(at.x, y + 13), "Kreist", 13, matt)
		_wort(g, Vector2(at.x + 72, y + 13), _ziel[wo], 14, ink, null, w - 72)
		y += 19
	for z: Array in ([] if (o.module as Array).is_empty() else [["Eingebaut", "%d Module, heil zusammen %d Cr" % [(o.module as Array).size(), geld]]]) + [["Lose", "%d Teile, zusammen %d Cr" % [int(o.lose[0]), int(o.lose[1])] if o.lose[1] > 0 else "nichts von Wert"]]:
		_wort(g, Vector2(at.x, y + 13), z[0], 13, matt)
		_wort(g, Vector2(at.x + 72, y + 13), z[1], 14, ink)
		y += 19
	if Wert.daten().haendler.has(wo):
		var art: Dictionary = Wert.daten().haendler[wo]
		var b: Dictionary = Laden.buch.get(wo, {})
		if haupt.get("laden") and is_instance_valid(haupt.laden) and haupt.laden.schiff == wo:
			b = {"schulden": haupt.laden.schulden, "gut": haupt.laden.gutschrift}
		var will := PackedStringArray((art.kauft as Dictionary).keys().map(func(x: String) -> String: return Laden.GRUPPEN.get(x, x)))
		for z: Array in [["Sucht", ", ".join(will)], ["Kauft für", Markt.ziele()[Markt.fuer(wo)].name], ["Sein Boot", Markt.fahrplan(wo)], ["Kasse", "%d Cr bar" % int(art.kasse)], ["Dein Buch", "%d Cr offen" % b.schulden if b.get("schulden", 0) > 0 else ("%d Cr Gutschrift" % b.gut if b.get("gut", 0) > 0 else "leer")]]:
			_wort(g, Vector2(at.x, y + 13), z[0], 13, matt)
			y += maxf(19.0, _absatz(g, Vector2(at.x + 72, y), z[1], 14, ink, w - 72) + 2)
	if (o.module as Array).is_empty():
		return y
	y += 7
	_wort(g, Vector2(at.x, y + 12), "Verbaut" if wo == "eigner" or Wert.daten().haendler.has(wo) else "Was sich auszubauen lohnt", 13, matt)
	y += 17
	var fertig: Dictionary = haupt.hud.done if haupt else {}
	var liste := _wichtig(o)
	for k in liste.size():
		var q: Array = liste[k]
		var fehlt: bool = Hud.NEEDS.has(q[0]) and not fertig.has(q[0])
		_wort(g, Vector2(at.x, y + 13), str(k + 1), 13, matt)
		_wort(g, Vector2(at.x + 18, y + 13), q[1], 13, ink, _fett if fehlt else _norm, w - 82)
		_wort(g, Vector2(at.x, y + 13), "%d Cr" % int(q[2]), 13, ink, null, w, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 17
	if liste.any(func(q: Array) -> bool: return Hud.NEEDS.has(q[0]) and not fertig.has(q[0])):
		_wort(g, Vector2(at.x, y + 13), "Fett: fehlt deinem Schiff", 12, matt)
		y += 18
	return y


func _himmel_text(g: Control, o: Dictionary, at: Vector2, w: float, ink: Color, matt: Color) -> float:
	var zahl := {"wrack": 0, "fels": 0, "schiff": 0}
	for s: Array in o.schiffe:
		var a := String(s[0]).get_slice(":", 0)
		zahl[a if zahl.has(a) else "schiff"] += 1
	var y := at.y
	_wort(g, Vector2(at.x, y + 12), "Auf den Ringen", 13, matt)
	y += 16
	for z: Array in [["wrack", "%d große Wracks zum Zerlegen", "1 großes Wrack zum Zerlegen"], ["schiff", "%d Schiffe und Trittsteine", "1 Schiff"], ["fels", "%d Felsen", "1 Felsen"]]:
		if zahl[z[0]]:
			_wort(g, Vector2(at.x, y + 13), z[1] % zahl[z[0]] if zahl[z[0]] > 1 else z[2], 14, ink)
			y += 18
	var bord := PackedStringArray(_ziel.keys().filter(func(x: String) -> bool: return _ziel[x] == o.name and orte.has(x) and not (x == "eigner" and haupt and haupt._stand.flug)).map(func(x: String) -> String: return orte[x].titel))
	if bord.size():
		y += 5
		_wort(g, Vector2(at.x, y + 12), "Zum Betreten", 13, matt)
		y += 16 + _absatz(g, Vector2(at.x, y + 16), ", ".join(bord), 14, ink, w)
	y += 5
	_wort(g, Vector2(at.x, y + 12), "Hinkommen", 13, matt)
	return y + 16 + _absatz(g, Vector2(at.x, y + 16), "Im Orbit mit M die Sternenkarte öffnen.", 14, ink, w)


func _dm_text(g: Control, q: Dictionary, at: Vector2, w: float, ink: Color, matt: Color) -> float:
	var d: Dictionary = q.dm
	var y := at.y
	var drin := _lesbar(q)
	for z: Array in [["Zuletzt bei", d.von], ["Lag in", d.wo], ["Wirkt", d.wirkt if drin else "erst im Modulleser. Er hängt in der Werkstatt im Unterschlupf."]]:
		_wort(g, Vector2(at.x, y + 13), z[0], 13, matt)
		y += maxf(20.0, _absatz(g, Vector2(at.x + 78, y), z[1], 14, ink, w - 78, _fett if z[0] == "Wirkt" and drin else _norm) + 4)
	return y


## Der Inhalt eines Datenmoduls: kurze Eintraege untereinander, wie sie auf dem kleinen Schirm des Lesers standen.
func _dm_malen(g: Control, d: Dictionary, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(0).merge(_feld(1)).merge(_feld(3)).grow(-16)
	var y := f.position.y + 4
	for k in (d.text as Array).size():
		var e: Array = d.text[k]
		_wort(g, Vector2(f.position.x, y + 15), e[0], 14, matt, null, 118)
		var hand: bool = e[0] == "Randnotiz"
		y += maxf(20.0, _absatz(g, Vector2(f.position.x + 126, y), e[1], 17 if not hand else 16, ink, f.size.x - 130, _hand if hand else _norm)) + 12
		g.draw_line(Vector2(f.position.x, y - 5), Vector2(f.end.x, y - 5), fein)
	if d.id == "dm_ausleihe": # wo die anderen liegen
		y += 14
		for x: Dictionary in Leser.alle():
			var da := Leser.steckt(x.id)
			_wort(g, Vector2(f.position.x, y + 14), x.titel, 14, matt if da else ink)
			_wort(g, Vector2(f.position.x + 232, y + 14), "zurück" if da else "%s: %s" % [x.von, x.wo], 14, matt if da else ink, null, f.size.x - 232)
			y += 22
	_dm_ende = [y, f.end.y if d.id == "dm_ausleihe" else _feld(1).position.y + 14]


var _dm_ende := [0.0, 0.0] ## Ende des Textes und des Felds, fuer die Pruefung


func _papier_text(g: Control, p: Dictionary, at: Vector2, w: float, ink: Color, matt: Color) -> float:
	var y := at.y
	for z: Array in [["Gefunden", _ortsname(p.ort)], ["Kommt von" if p.has("brief") else "Führt zu", _ortsname(p.ziel)]]:
		_wort(g, Vector2(at.x, y + 13), z[0], 13, matt)
		_wort(g, Vector2(at.x + 72, y + 13), z[1], 14, ink, _fett if z[0] != "Gefunden" else _norm, w - 72)
		y += 20
	return y + 4 + _absatz(g, Vector2(at.x, y + 4), "Mehr dazu steht unter Orte." if orte.has(p.ziel) else "Mehr dazu steht unter Sternenkarte.", 13, matt, w)


func _ortsname(o: String) -> String:
	return orte[o].titel if orte.has(o) else "Gürtel am Ringplaneten"


## Das Formular selbst, so gross, dass man es am Bildschirm lesen kann.
func _papier_malen(g: Control, p: Dictionary, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(0).merge(_feld(1)).merge(_feld(3))
	var r := Rect2(f.get_center() - Vector2(230, f.size.y * 0.5 - 6), Vector2(460, f.size.y - 12))
	g.draw_rect(Rect2(r.position + Vector2(9, 9), r.size), Color("d9a7a0")) # Durchschlag
	g.draw_rect(r, Color("f6efdc"))
	g.draw_rect(r, ink, false, 1.5)
	var x := r.position.x + 24
	var y := r.position.y + 48
	_wort(g, Vector2(x, y), p.titel, 28, ink, _fett)
	y += 18
	g.draw_line(Vector2(x, y), Vector2(r.end.x - 24, y), ink, 2.0)
	for q: Array in p.felder:
		_wort(g, Vector2(x, y + 25), q[0], 13, matt)
		_wort(g, Vector2(x + 120, y + 25), q[1], 17, ink)
		y += 36
		g.draw_line(Vector2(x, y), Vector2(r.end.x - 24, y), fein)
	y += 18
	for q: Array in p.posten:
		g.draw_rect(Rect2(x, y, 412, 30), fein, false, 1.0)
		g.draw_line(Vector2(x + 66, y), Vector2(x + 66, y + 30), fein)
		_wort(g, Vector2(x + 8, y + 21), q[0], 15, ink)
		_wort(g, Vector2(x + 76, y + 21), q[1], 15, ink)
		y += 30
	_absatz(g, Vector2(x + 6, y + 24), p.vermerk, 19, Color("9c1f1a"), 390, _hand)
	var c := r.end - Vector2(82, 74) # Stempel
	g.draw_arc(c, 42, 0, TAU, 48, Color(0.17, 0.3, 0.55, 0.55), 3.0, true)
	g.draw_arc(c, 34, 0, TAU, 48, Color(0.17, 0.3, 0.55, 0.4), 1.5, true)
	_wort(g, c + Vector2(-34, 5), "ERLEDIGT", 13, Color(0.17, 0.3, 0.55, 0.65), _fett, 68, HORIZONTAL_ALIGNMENT_CENTER)


var _unten := 0.0       ## Oberkante des Schriftfelds und Ende des Textes darueber, fuer die Pruefung
var _ende := 0.0


func _absatz_hoch(t: String, z: int, w: float, f: Font = null) -> float:
	return (f if f else _norm as Font).get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w, z).y


## Firmenzeichen aus einfachen Formen.
func _zeichen(g: Control, wer: String, r: Rect2, ink: Color) -> void:
	var c := r.get_center()
	var s := r.size.x * 0.5
	match wer:
		"hbs": # Spant mit Schweissnaht
			g.draw_rect(Rect2(c - Vector2(s, s), Vector2(s * 0.5, s * 2)), ink)
			g.draw_rect(Rect2(c + Vector2(s * 0.5, -s), Vector2(s * 0.5, s * 2)), ink)
			g.draw_rect(Rect2(c - Vector2(s * 0.5, s * 0.22), Vector2(s, s * 0.44)), ink)
		"asterion": # Stern im Ring
			g.draw_arc(c, s * 0.92, 0, TAU, 40, ink, 2.5, true)
			var p := PackedVector2Array()
			for k in 8:
				p.push_back(c + Vector2.from_angle(TAU * k / 8.0 - PI * 0.5) * s * (0.72 if k % 2 == 0 else 0.2))
			g.draw_colored_polygon(p, ink)
		"vektra": # Leiterbahnen als V
			for k in 3:
				var d := k * s * 0.42
				g.draw_polyline(PackedVector2Array([c + Vector2(-s + d, -s), c + Vector2(0, s - d * 1.6), c + Vector2(s - d, -s)]), ink, 2.5, true)
		"ostrava": # Rettungsring
			g.draw_arc(c, s * 0.7, 0, TAU, 40, ink, s * 0.42, true)
			for k in 4:
				var d := Vector2.from_angle(TAU * k / 4.0 + PI * 0.25)
				g.draw_line(c + d * s * 0.46, c + d * s * 0.94, Color(String(daten.hersteller.ostrava.papier)), 5.0, true)
		"kalvari": # Kreuz aus zwei Atemzuegen
			g.draw_rect(Rect2(c - Vector2(s * 0.24, s), Vector2(s * 0.48, s * 2)), ink)
			g.draw_rect(Rect2(c - Vector2(s, s * 0.24), Vector2(s * 0.62, s * 0.48)), ink)
			g.draw_rect(Rect2(c + Vector2(s * 0.38, -s * 0.24), Vector2(s * 0.62, s * 0.48)), ink)
		"tkm": # Haken
			g.draw_line(c - Vector2(0, s), c + Vector2(0, -s * 0.2), ink, 6.0)
			g.draw_arc(c + Vector2(0, s * 0.3), s * 0.55, -PI * 0.5, PI * 0.95, 30, ink, 6.0, true)
		"Marke Eigenbau": # von Hand aufgemalt
			g.draw_line(c - Vector2(s * 0.8, s * 0.9), c + Vector2(s * 0.9, s * 0.7), ink, 5.0, true)
			g.draw_line(c + Vector2(s * 0.7, -s * 0.8), c + Vector2(-s * 0.9, s * 0.9), ink, 5.0, true)
		"zeitung", "markt", "register", "papier", "unmarkiert", "nutripak", "grauwerk": # schlichter Stempel mit Anfangsbuchstaben
			g.draw_rect(r.grow(-2), ink, false, 2.5)
			_wort(g, r.position + Vector2(0, 30), String(daten.hersteller[wer].name).left(1), 26, ink, _fett, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		"lumen": # Auge mit Lichtstrahlen
			g.draw_circle(c + Vector2(0, s * 0.25), s * 0.3, ink)
			for k in 7:
				var d := Vector2.from_angle(PI + PI * k / 6.0)
				g.draw_line(c + Vector2(0, s * 0.25) + d * s * 0.5, c + Vector2(0, s * 0.25) + d * s * 1.1, ink, 2.5, true)


## Masslinien an den Rissen und Hinweise am Schraegbild.
func _marken_malen() -> void:
	if _sicht.is_empty():
		return
	var q := blatt
	if q.has("ort") or q.has("papier") or q.has("himmel") or q.has("markt") or _lesbar(q):
		_reiter.clear()
		return
	var ink := Color(String(daten.hersteller[q.hersteller].tinte))
	var papier := Color(String(daten.hersteller[q.hersteller].papier))
	var matt := Color(ink, 0.72)
	for k: int in [1, 2, 3]:
		var f := _feld(k)
		_wort(_oben, Vector2(f.position.x, f.position.y + 11), ["", "Vorderseite", "Seite", "Draufsicht"][k], 12, matt)
		var e: Vector3 = _halb
		var ecke := _kamera[k].basis * ([Vector3.ZERO, Vector3(e.x, e.y, 0), Vector3(e.z, e.y, 0), Vector3(e.x, e.z, 0)][k] as Vector3)
		var a := _punkt(k, _mitte - ecke)
		var c := _punkt(k, _mitte + ecke)
		var u := a.y + 13
		_mass(Vector2(a.x, u), Vector2(c.x, u), _zahl([0, e.x, e.z, e.x][k] * 2.0), ink)
		if k != 2:
			_mass(Vector2(a.x - 12, a.y), Vector2(a.x - 12, c.y), _zahl([0, e.y, 0, e.z][k] * 2.0), ink)
	var feld := _feld(0)
	_reiter.clear()
	var reihe_: Array = _reihe.get(module[wahl].id, [])
	if reihe_.size():
		var rx := feld.position.x
		for k in reihe_.size() + 1:
			var t: String = "Standard" if k == 0 else reihe_[k - 1].linie
			var r := Rect2(rx, feld.position.y - 2, _fett.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 16, 21)
			if k == stelle:
				_oben.draw_rect(r, ink)
			else:
				_oben.draw_rect(r, matt, false, 1.0)
			_wort(_oben, r.position + Vector2(8, 15), t, 13, papier if k == stelle else ink, _fett if k == stelle else _norm)
			_reiter.push_back(r)
			rx = r.end.x + 5
	# Beschriftung links und rechts neben dem Teil, ohne dass sich Zeilen ueberdecken
	var rand := _bild[0].size.y / _kamera[0].size * _breite
	var mitte := _bild[0].position + _bild[0].size * 0.5
	var seiten := [[], []]
	for m: Array in _marken:
		var p := _punkt(0, m[1])
		if feld.has_point(p) and (m[2] as Vector3).dot(_kamera[0].basis.z) > -0.05: # sonst liegt es auf der Rueckseite
			(seiten[1 if p.x > mitte.x else 0] as Array).push_back([p, m[0]])
	for k in 2:
		var reihe: Array = seiten[k]
		reihe.sort_custom(func(x: Array, y: Array) -> bool: return x[0].y < y[0].y)
		var frei := feld.position.y + (40.0 if _reiter.size() else 14.0)
		for i in reihe.size():
			var p: Vector2 = reihe[i][0]
			var lang := _norm.get_string_size(reihe[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			var y := minf(maxf(frei, p.y + (-22.0 if p.y < mitte.y else 14.0)), feld.end.y - 8.0 - (reihe.size() - 1 - i) * 20.0)
			frei = y + 20.0
			var x := minf(mitte.x + rand + 22.0, feld.end.x - lang - 4.0) if k else maxf(mitte.x - rand - 22.0 - lang, feld.position.x + 4.0)
			var an := Vector2(x - 5.0 if k else x + lang + 5.0, y - 4.0)
			_oben.draw_polyline(PackedVector2Array([p, Vector2(an.x + (-12.0 if k else 12.0), an.y), an]), papier, 4.0, true)
			_oben.draw_polyline(PackedVector2Array([p, Vector2(an.x + (-12.0 if k else 12.0), an.y), an]), ink, 1.2, true)
			_oben.draw_circle(p, 3.0, ink)
			_oben.draw_rect(Rect2(x - 3, y - 13, lang + 6, 17), Color(papier, 0.88))
			_wort(_oben, Vector2(x, y), reihe[i][1], 13, ink)


func _mass(a: Vector2, b: Vector2, t: String, ink: Color) -> void:
	_oben.draw_line(a, b, ink, 1.0)
	var d := (b - a).normalized()
	for p: Vector2 in [a, b]:
		_oben.draw_line(p - Vector2(4, 4).rotated(d.angle()), p + Vector2(4, 4).rotated(d.angle()), ink, 1.4, true)
		_oben.draw_line(p - d.orthogonal() * 4, p + d.orthogonal() * 4, ink, 1.0)
	var w := _norm.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	if absf(d.x) > 0.5:
		_wort(_oben, (a + b) * 0.5 + Vector2(-w * 0.5, 13), t, 12, ink)
	else:
		_wort(_oben, (a + b) * 0.5 + Vector2(-w - (4 if a.distance_to(b) > 22.0 else 11), 4), t, 12, ink)

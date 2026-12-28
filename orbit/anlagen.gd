extends RefCounted
## Stillgelegte Anlagen auf den kleinen Monden, gebaut mit dem Bordnetz der Schiffe (world/netz.gd).
## Reaktor braucht einen Batteriekern, Leitungen liegen offen im Gelaende und haben Luecken: Drahtspule oder Schlauchkupplung
## davorhalten, Taste B. Laeuft eine Anlage, liefert sie Ware, auch waehrend man weg ist.
##
## geraete  Name -> {titel, bei: Modell am Mond, gibt, braucht, fach: Batteriekern noetig, licht: schaltet die Lampen der Basis,
##          ware: [Modell, Name, kg, Wert, Satz, alle s, hoechstens], auswurf: Ort am Modell}
## straenge [Medium, von, bis, Weg, Luecken]. Weg: Punkte ["Bauplatz", x, z] am Boden oder ["frei", Vector3] in Mondkoordinaten

const Monde := preload("res://orbit/monde.gd")
const DICK := {"strom": 0.045, "wasser": 0.07}
const PLAN := {
	"grube": {
		"auftrag": "Der Bohrturm steht still. Läuft er wieder, fördert er Erz.",
		"geraete": {
			"reaktor": {"titel": "Reaktor", "bei": "mt_reaktor", "gibt": {"strom": "r"}, "fach": true, "licht": true},
			"turm": {"titel": "Bohrturm", "bei": "mt_bohrturm", "braucht": {"strom": "t"}, "auswurf": Vector3(2.0, -4.2, 2.9), "ware": ["mk_erz", "Erzbrocken", 11.0, 60, "Frisch gefördert.", 75.0, 6]}},
		"straenge": [["strom", "r", "t", [["grube_a", -8.3, -1.0], ["grube_a", -9.6, 2.0], ["grube_c", 0.5, 7.5], ["grube_c", 0.4, 2.7]], [6]]],
		"kram": [["r_drahtspule", "Drahtspule", 1.2, 14, "Flickt Stromleitungen: an die Bruchstelle halten, Taste B.", "grube_a", -1.5, 7.2]]},
	"frost": {
		"auftrag": "Das Gewächshaus ist trocken. Der Eisbohrer liefert Wasser, wenn er Strom bekommt.",
		"geraete": {
			"reaktor": {"titel": "Reaktor", "bei": "mt_reaktor", "gibt": {"strom": "r"}, "licht": true},
			"bohrer": {"titel": "Eisbohrer", "bei": "mt_eisbohrer", "braucht": {"strom": "e"}, "gibt": {"wasser": "w"}, "auswurf": Vector3(2.4, -2.8, -1.0), "ware": ["mk_eiskern", "Eiskern", 5.0, 35, "Noch kalt.", 90.0, 4]},
			"haus": {"titel": "Gewächshaus", "bei": "mb_gewaechshaus", "braucht": {"wasser": "h"}, "auswurf": Vector3(0, -0.6, 1.5), "ware": ["mk_topfpflanze", "Frische Pflanze", 1.2, 45, "Es wächst wieder.", 60.0, 6]}},
		"straenge": [["strom", "r", "e", [["frost_a", -6.0, 0.6], ["frost_a", -3.4, 6.5], ["steg", -5.7], ["steg", 5.7], ["frost_b", 4.2, -4.0], ["frost_b", 5.0, -1.0]], [5]],
			["wasser", "w", "h", [["frost_b", 3.4, 2.4], ["frost_b", 3.1, 4.4], ["frost_b", 2.6, 4.6]], [1]]],
		"kram": [["r_drahtspule", "Drahtspule", 1.2, 14, "Flickt Stromleitungen: an die Bruchstelle halten, Taste B.", "frost_a", 0.6, 4.4], ["schlauchkupplung", "Schlauchkupplung", 1.6, 14, "Flickt Wasserleitungen: an die Bruchstelle halten, Taste B.", "frost_b", 0.4, -4.6]]},
	"hohl": {
		"auftrag": "Die künstliche Sonne ist aus. Ihr Reaktor braucht einen Batteriekern.",
		"geraete": {
			"reaktor": {"titel": "Reaktor", "bei": "mt_reaktor", "gibt": {"strom": "r"}, "fach": true},
			"sonne": {"titel": "Künstliche Sonne", "bei": "mt_kunstsonne", "braucht": {"strom": "s"}, "licht": true, "sonne": true},
			"garten": {"titel": "Gewächshaus", "bei": "mb_gewaechshaus", "mit": ["sonne"], "auswurf": Vector3(0, -0.6, 1.5), "ware": ["mk_topfpflanze", "Frische Pflanze", 1.2, 45, "Sie dreht sich zur Lampe.", 60.0, 6]}},
		"straenge": [["strom", "r", "s", [["frei", Vector3(0.62, 0, -14.4)], ["frei", Vector3(0.62, 0, -2.5)]], []]],
		"kram": []}}

static var stand := {}         ## Mond -> {kern, geflickt: [[Strang, Stueck]], ware: {Geraet: Zahl}, uhr}. Gilt bis zum Beenden

var art := ""
var level: Level
var mond: Node3D
var _uhr := {}                 ## Geraet -> Sekunden bis zur naechsten Ware
var _da := {}                  ## Geraet -> [Loot], was noch am Auswurf liegt
var _licht := []               ## [Lampe, volle Staerke]
var _fertig := false
var _kugel: ShaderMaterial

signal laeuft_alles


func aufbauen(l: Level, m: Node3D, art_: String, plan: Dictionary) -> void:
	level = l
	mond = m
	art = art_
	var p: Dictionary = PLAN[art]
	var n := level.netz
	var alt: Dictionary = stand.get(art, {})
	for name_: String in p.geraete:
		var q: Dictionary = p.geraete[name_]
		var g := n.geraet(name_, q.titel)
		g.node = _finde(q.bei)
		g.koerper = true
		g.gibt = (q.get("gibt", {}) as Dictionary).duplicate()
		g.braucht = (q.get("braucht", {}) as Dictionary).duplicate()
		g.mit = q.get("mit", [])
		if q.has("fach") and g.node:
			var f := Steckfach.new()
			f.level = level
			f.id = "batteriekern"
			var b: AABB = (g.node.get_child(1) as MeshInstance3D).mesh.get_aabb()
			level.add_child(f)
			f.global_transform = g.node.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, -0.1, b.position.z - 0.32))
			g.faecher.push_back(f)
			if alt.get("kern", false):
				var k := Loot.make("batteriekern", "Asterion Batteriekern B-1", 14.0, 90, "Rastet im Fach ein.")
				k.is_module = true
				k.transform = f.global_transform
				f.setzen(k, true)
				level.add_child(k)
		if q.has("licht") or q.has("sonne"):
			g.folgt = _schalten.bind(name_, q)
		_da[name_] = []
		_uhr[name_] = 8.0
		if g.node:
			level.pulte.push_back({"node": g.node, "geraet": g})
	_lampen(p)
	for i in (p.straenge as Array).size():
		_strang(p.straenge[i], i, alt.get("geflickt", []), plan)
	n.bereit = true
	n._alt = ""
	n.rechnen()
	_nachliefern(alt)
	_fertig = true


func _finde(id: String) -> Node3D:
	for x in mond.teile_da.get_children():
		if x.get_meta("was", "") == id:
			return x
	return null


func _lampen(p: Dictionary) -> void:
	_licht.clear()
	for x in mond.teile_da.get_children():
		if x is OmniLight3D:
			if not x.has_meta("voll"):
				x.set_meta("voll", x.light_energy)
			_licht.push_back([x, x.get_meta("voll")])
	for name_: String in p.geraete:
		if p.geraete[name_].has("licht"):
			_schalten(false, name_, p.geraete[name_])


## Ohne Strom glimmt die Notbeleuchtung.
func _schalten(an: bool, name_: String, q: Dictionary) -> void:
	if q.has("sonne"): # auch die Kugel selbst wird dunkel
		var g: Netz.Geraet = level.netz.geraete[name_]
		if is_instance_valid(g.node):
			var m := g.node.get_child(1) as MeshInstance3D
			if _kugel == null:
				_kugel = m.material_override.duplicate()
			m.material_override = _kugel
			_kugel.set_shader_parameter("glow_boost", 3.0 if an else 0.04)
	for x: Array in _licht:
		if is_instance_valid(x[0]):
			var gross: bool = (x[0] as OmniLight3D).omni_range > 20.0
			if gross != q.has("sonne") and gross:
				continue
			(x[0] as OmniLight3D).light_energy = float(x[1]) * (1.0 if an else (0.03 if gross else 0.22))


## Leitung entlang des Wegs in Stuecken von rund anderthalb Metern, am Boden dem Gelaende nach.
func _strang(q: Array, nr: int, geflickt: Array, plan: Dictionary) -> void:
	var s := level.netz.strang(q[0], q[1], q[2], DICK[q[0]])
	var punkte: Array = [] # in Mondkoordinaten
	var alt := Vector3.INF
	var war_steg := false
	for w: Array in q[3]:
		var frei: bool = w[0] == "frei" or w[0] == "steg"
		var hin: Vector3
		if w[0] == "frei":
			hin = w[1]
		elif w[0] == "steg":
			hin = (plan.steg as Transform3D) * Vector3(0.86, 0.1, w[1])
		else:
			hin = Monde.platz(w[0]) * Vector3(w[1], 0.06, w[2])
			hin = _boden(plan, hin)
		if alt != Vector3.INF:
			var n := maxi(1, roundi(alt.distance_to(hin) / 1.5))
			for k in range(1, n + 1):
				var x := alt.lerp(hin, float(k) / n)
				if not frei or not war_steg and k < n and w[0] == "steg":
					x = _boden(plan, x) if k < n else hin
				punkte.push_back(x)
		else:
			punkte.push_back(hin)
		alt = hin
		war_steg = frei
	for k in punkte.size() - 1:
		var a: Vector3 = punkte[k]
		var b: Vector3 = punkte[k + 1]
		s.wege.push_back([mond.global_transform * a, mond.global_transform * b])
		s.raeume.push_back("")
		var luecke: bool = (q[4] as Array).has(k)
		if luecke and not geflickt.has([nr, k]):
			s.teile.push_back(null)
			s.bruch.push_back(k)
		else:
			s.teile.push_back(mond.rohr(a, b, s.r, q[0], luecke))


func _boden(plan: Dictionary, p: Vector3) -> Vector3:
	var d := p.normalized()
	return d * (Monde._hoehe(plan.form, d, false, plan.mond.r) + 0.07)


# --- Betrieb -----------------------------------------------------------------------------------------------

func schritt(dt: float) -> void:
	if not _fertig:
		return
	var p: Dictionary = PLAN[art]
	for name_: String in p.geraete:
		var q: Dictionary = p.geraete[name_]
		var g: Netz.Geraet = level.netz.geraete[name_]
		if not q.has("ware") or not g.laeuft or not is_instance_valid(g.node):
			continue
		_uhr[name_] -= dt
		if _uhr[name_] <= 0.0:
			_uhr[name_] = q.ware[5]
			_auswerfen(name_, q, g)


## Was noch in der Naehe liegt, zaehlt: Ist der Platz voll, wartet die Anlage.
func _auswerfen(name_: String, q: Dictionary, g: Netz.Geraet) -> bool:
	var at: Vector3 = g.node.global_transform * (q.auswurf as Vector3)
	_da[name_] = (_da[name_] as Array).filter(func(l: Variant) -> bool: return is_instance_valid(l) and l.is_inside_tree() and (l as Loot).global_position.distance_to(at) < 5.0)
	if (_da[name_] as Array).size() >= int(q.ware[6]):
		return false
	var w: Array = q.ware
	var l := Loot.make(w[0], w[1], w[2], w[3], w[4])
	var oben := (at - mond.global_position).normalized()
	l.position = at + oben * (0.7 + 0.45 * (_da[name_] as Array).size()) if mond.mond.hohl == 0.0 else at + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)
	l.rotation = Vector3(randf(), randf(), randf()) * TAU
	level.add_child(l)
	(_da[name_] as Array).push_back(l)
	return true


## Waehrend man weg war, lief die Anlage weiter.
func _nachliefern(alt: Dictionary) -> void:
	if alt.is_empty():
		return
	var weg := Time.get_ticks_msec() / 1000.0 - float(alt.uhr)
	for name_: String in PLAN[art].geraete:
		var q: Dictionary = PLAN[art].geraete[name_]
		var g: Netz.Geraet = level.netz.geraete[name_]
		if q.has("ware"):
			var n: int = alt.ware.get(name_, 0) + (int(weg / float(q.ware[5])) if g.laeuft else 0)
			for k in mini(n, q.ware[6]):
				_auswerfen(name_, q, g)


## Beim Abflug merken, abbauen und das Netz leeren.
func abbauen() -> void:
	var n := level.netz
	merken()
	_fertig = false
	for g: Netz.Geraet in n.geraete.values():
		for f: Steckfach in g.faecher:
			var k := f.drin
			f.freigeben()
			if is_instance_valid(k):
				k.queue_free()
			f.queue_free()
	for x in n.lecks.values():
		if is_instance_valid(x):
			(x as Node).queue_free()
	n.lecks.clear()
	if is_instance_valid(mond): # beim Umziehen verschwindet er samt Rohren, sonst kommen sie neu
		for s: Netz.Strang in n.straenge:
			for t: Variant in s.teile:
				if is_instance_valid(t) and (t as Node).get_parent() == mond.teile_da:
					for q: Cutter.Solid in mond.teile.duplicate():
						if q.node == t:
							level.cutter.fixed.erase(q)
							level.cutter.hot.erase(q)
							mond.teile.erase(q)
					(t as Node).queue_free()
	n.geraete.clear()
	n.straenge.clear()
	n.bereit = false
	n._alt = ""
	level.pulte.clear()
	for x in level.get_children(): # geflickte Stuecke stehen fuer sich im Level
		if x is StaticBody3D and String(x.get_meta("was", "")).begins_with("leitung_"):
			x.queue_free()


func merken() -> void:
	if not _fertig:
		return
	var p: Dictionary = PLAN[art]
	var q := {"kern": false, "geflickt": [], "ware": {}, "uhr": Time.get_ticks_msec() / 1000.0}
	for g: Netz.Geraet in level.netz.geraete.values():
		for f: Steckfach in g.faecher:
			q.kern = q.kern or f.drin != null
	for i in level.netz.straenge.size():
		for k: int in p.straenge[i][4]:
			if not level.netz.straenge[i].bruch.has(k):
				q.geflickt.push_back([i, k])
	for name_: String in _da:
		q.ware[name_] = (_da[name_] as Array).filter(func(l: Variant) -> bool: return is_instance_valid(l) and l.is_inside_tree()).size()
	stand[art] = q


## Fuer die Anzeige: was laeuft, was fehlt.
func zeilen() -> Array:
	var out := []
	if _fertig:
		for g: Netz.Geraet in level.netz.geraete.values():
			out.push_back(["%s %s" % [g.titel, "läuft" if g.laeuft else "aus: " + ("Batteriekern fehlt" if g.grund == "Fach leer" else g.grund)], g.laeuft])
	return out

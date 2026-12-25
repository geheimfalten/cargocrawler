class_name Nachruestung
extends RefCounted
## Bringt Einstellungen, Vorraete, Waerme und Ausfuehrungen (world/stellwerk.gd) auf Schiffe mit aelterem Bauplan.
## Welche Ausfuehrung wo steht, sagt data/schiffe/ausstattung.json: Schiff -> Geraet oder "Modell|Raum" -> Linie.
## Drei Aufrufe: vorher() nach dem Laden des Plans, moebel() vor cutter.setup(), nachher() nach _netz().

const ARTEN := {"f_reaktor": "reaktor", "reaktor": "reaktor", "f_akkubank": "akkubank", "f_verteiler": "verteiler", "f_pumpe": "pumpe", "f_ventil": "ventil",
	"f_wasseraufbereiter": "wasseraufbereiter", "f_luftaufbereiter": "luftaufbereiter", "f_tank": "tank", "wr_wassertank": "wassertank", "tank": "reservetank", "tk_kugeltank": "tank", "schwerkraftplatte": "schwerkraftplatte",
	"f_rechner": "speicher", "f_steckplatz": "kursrechner", "f_reaktorpult": "reaktorpult", "f_netzpult": "netzpult", "f_ladepult": "ladepult", "f_luftpult": "luftpult", "s_armsteuerung": "kranpult",
	"f_bruecke_pult": "brueckenpult", "s_steuerpult": "brueckenpult", "g_funkgestell": "funkgeraet", "f_pflanzregal": "pflanzregal", "bs_flutlicht": "flutlicht"}
const FLAMME := [Color("6f8cff"), Color("5aa8ff"), Color("ff8a3a")]

var level: Baukasten
var werk: Stellwerk
var arten: Dictionary
var wahl: Dictionary                  ## Geraet oder "Modell|Raum" -> Linie
var _zug := {}


static func fuer(l: Baukasten, schiff: String) -> Nachruestung:
	var n := Nachruestung.new()
	n.level = l
	n.werk = l.netz as Stellwerk
	n.arten = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/ausstattung.json"))
	n.wahl = alle.get(schiff, {})
	return n


## Ausfuehrung eines Modells in dieser Linie, leer wenn es sie nicht gibt oder das Modell eine andere Bauform hat.
func _ausf(modell: String, linie: String) -> Dictionary:
	var a: Dictionary = arten.get(ARTEN.get(modell, "triebwerk" if modell.ends_with("_triebwerk") else ""), {})
	return (a.get("varianten", {}) as Dictionary).get(linie, {}) if a.get("modell", "") == modell else {}


## Technik und Module, die erst noch gebaut werden: im Plan das Modell austauschen.
func vorher() -> void:
	for q: Dictionary in level.plan.d.geraete:
		var v := _ausf(q.teil[0], wahl.get(q.n, "")) if q.has("teil") else {}
		if v.size():
			q.teil[0] = v.modell
	for q: Dictionary in level.plan.d.get("module", []):
		var v := _ausf(q.id, wahl.get(q.name, ""))
		if v.size():
			q.merge({"id": v.modell, "titel": v.titel, "kg": v.kg, "wert": v.wert, "info": v.info}, true)


## Einrichtung steht schon: Netz und Kollision austauschen. Der Schneider liest beides erst danach.
func moebel() -> void:
	for k: String in wahl:
		var ort := k
		for q: Dictionary in level.plan.d.geraete:
			if q.n == k and q.has("ding"):
				ort = "%s|%s" % [q.ding[0], q.ding[1]]
			elif q.n == k and q.has("ist"):
				ort = "modul|" + String(q.ist)
		var n: Node3D = level.dinge.get(ort)
		if n is Loot: # vom Level selbst gesetzt, nicht aus dem Plan
			_loot(n as Loot, _ausf((n as Loot).id, wahl[k]))
			continue
		var v := _ausf(ort.get_slice("|", 0), wahl[k])
		if n == null or v.is_empty():
			continue
		var m := n.get_child(n.get_child_count() - 1) as MeshInstance3D
		m.mesh = load("res://assets/meshes/%s.res" % v.modell)
		for c in n.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).shape = Slicer.exact(m.mesh.get_faces())
				(c as CollisionShape3D).transform = m.transform
		n.set_meta("was", v.modell)


func _loot(l: Loot, v: Dictionary) -> void:
	if v.is_empty():
		return
	l.id = v.modell
	l.title = v.titel
	l.info = v.info
	l.kg = v.kg
	l.mass = v.kg
	l.value = int(v.wert)
	l.mesh_i.mesh = load("res://assets/meshes/%s.res" % v.modell)
	l.forms = Loot.shapes_of(v.modell)
	l._shape()


func nachher() -> void:
	var pumpe := false
	var quellen := 0
	for q: Dictionary in level.plan.d.geraete:
		pumpe = pumpe or q.has("teil") and ARTEN.get(q.teil[0], "") == "pumpe" or String(q.n) == "pumpe"
		quellen += 1 if (q.get("gibt", {}) as Dictionary).has("strom") else 0
	for q: Dictionary in level.plan.d.geraete:
		var g: Netz.Geraet = werk.geraete[q.n]
		var name_ := _artname(q, g)
		if name_ == "":
			continue
		var a: Dictionary = (arten[name_] as Dictionary).duplicate(true)
		var v: Dictionary = (a.get("varianten", {}) as Dictionary).get(wahl.get(q.n, ""), {})
		var modell := _modell(q, g)
		if v.size() and v.modell == modell:
			a.merge(v, true)
			g.titel = v.titel
		elif (a.get("bauformen", {}) as Dictionary).has(modell):
			a.merge(a.bauformen[modell], true)
		a.erase("abgaenge") # die alten Verteiler haben keine einzelnen Abgaenge
		var k: Dictionary = a.get("kennwerte", {})
		match name_:
			"triebwerk":
				if modell != arten.triebwerk.modell and not k.has("verbrauch"): # kleine Triebwerke brauchen weniger
					k["verbrauch"] = float(a.kg) / float(arten.triebwerk.kg)
				if not pumpe:
					k["eigenpumpe"] = true
			"verteiler":
				a.einstellungen = {"Raumstrom": {"stufen": ["aus", "ein"], "folge": ["Licht aus, was daran hängt, steht", "Licht und Geräte laufen"], "start": 1, "an": true}}
			"akkubank":
				if quellen == 1: # einzige Quelle an Bord: gross genug fuer eine lange Bergung
					k["sekunden"] = 3600.0
			"tank":
				if modell == "tk_kugeltank":
					a.vorrat = 9000
			"reaktor":
				g.geduld = 0.0 # das uebernimmt die Waerme
				if modell == "f_reaktor":
					k["kw"] = [120.0, 200.0, 300.0]
		a.kennwerte = k
		werk.anlegen(g, name_, a)
		if name_ == "schwerkraftplatte" and g.node is Loot and (g.node as Loot).field:
			(g.node as Loot).field.set_meta("voll", (g.node as Loot).field.strength)
		if g.node and g.pult == "" and werk.einstellungen(g).size():
			level.pulte.push_back({"node": g.node, "geraet": g})
			if g.node is Loot: # die Blickabfrage nimmt das letzte Kind als Netz
				Pruefschiff._netz_zuletzt(g.node)
				g.node.child_order_changed.connect(Pruefschiff._netz_zuletzt.bind(g.node), CONNECT_DEFERRED)
	_reichweite()
	var pult := Einstellpult.new()
	pult.werk = werk
	werk.pultbild = pult
	level.add_child(pult)
	level.set_meta("nachruestung", self) # sonst verschwindet sie nach dem Aufbau, und mit ihr die Verbindung
	werk.gestellt.connect(_gestellt)
	werk.rechnen()


## Manche Schiffe haben grosse Triebwerke an einem kleinen Tank. Der soll bei vollem Schub trotzdem drei Minuten reichen.
func _reichweite() -> void:
	var da := 0.0
	var weg := 0.0
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.g.gibt.has("sprit"):
			da += float(s.art.get("vorrat", 0.0))
		elif s.artname == "triebwerk":
			weg += Stellwerk.KG_TRIEBWERK * float(s.kenn("verbrauch", 1.0)) * 180.0
	if da > 0.0 and weg > da:
		for s: Stellwerk.Stellung in werk.stellungen.values():
			if s.artname == "triebwerk":
				s.art.kennwerte["verbrauch"] = float(s.kenn("verbrauch", 1.0)) * da / weg


func _modell(q: Dictionary, g: Netz.Geraet) -> String:
	if q.has("teil"):
		return q.teil[0]
	if g.node is Loot:
		return (g.node as Loot).id
	return String(g.node.get_meta("was", "")) if is_instance_valid(g.node) else ""


func _artname(q: Dictionary, g: Netz.Geraet) -> String:
	if String(q.n).begins_with("triebwerk"):
		return "triebwerk"
	if q.has("arm"):
		return "kran"
	if String(q.n) == "tor":
		return "tormotor"
	if q.has("ding"):
		return ARTEN.get(q.ding[0], "")
	var m := _modell(q, g)
	if m.contains("_") and m.get_slice("_", 0) in ["eb", "os", "in", "g1", "g9"]:
		m = m.substr(3)
		return m if arten.has(m) else ""
	var a: String = ARTEN.get(m, "")
	if a in ["tank", "reservetank"] and not g.gibt.has("sprit"):
		return "wassertank" if g.gibt.has("wasser") else ""
	return a if a != "" else ("pumpe" if String(q.n) == "pumpe" else "")


## Wie eine Einstellung aussieht: Flamme, Luftzug, Schwerkraft.
func _gestellt(g: Netz.Geraet) -> void:
	var s: Stellwerk.Stellung = werk.stellungen.get(g.name)
	if s == null or not is_instance_valid(g.node) or g.node.is_queued_for_deletion():
		return
	match s.artname:
		"triebwerk":
			if level._schub.has(g.name):
				_flamme(s, level._schub[g.name])
		"schwerkraftplatte":
			if g.node is Loot and is_instance_valid((g.node as Loot).field):
				var f := (g.node as Loot).field
				f.strength = float(f.get_meta("voll", 0.0)) * int(s.werte["Stärke"]) * 0.5 * float(s.kenn("kraft", 1.0)) if g.laeuft else 0.0
		"luftaufbereiter":
			if not _zug.has(g.name):
				var b := g.node.global_basis.orthonormalized()
				_zug[g.name] = Forces.make(Forces.Kind.JET, Transform3D(b, g.node.global_position - b.z * 2.2), Vector3(0.9, 0.9, 1.9), 0.0)
				level.add_child(_zug[g.name])
			(_zug[g.name] as Forces).strength = float(s.kenn("zug", [0.0, 0.05, 0.6])[int(s.werte.Luftmenge)]) if g.laeuft else 0.0


func _flamme(s: Stellwerk.Stellung, x: Array) -> void:
	if not is_instance_valid(x[0]) or not x[0] is Strahl:
		return
	var q := werk.schub(s.g)
	var fl := x[0] as Strahl
	fl.ziel = minf(lerpf(0.35, 1.0, float(q.kraft)), 1.3)
	fl.stoerung = 0.8 if q.stottert else 0.0
	var m := fl.material_override as ShaderMaterial
	m.set_shader_parameter("rand_farbe", FLAMME[q.gemisch])
	m.set_shader_parameter("kern_farbe", [Color("dfe6ff"), Color("e8f6ff"), Color("ffe2b0")][q.gemisch])
	m.set_shader_parameter("laenge", float(Strahl.ARTEN[Strahl.Art.HAUPT].laenge) * fl.skala * [0.75, 1.0, 1.45][q.gemisch])
	(x[1] as OmniLight3D).light_color = Color("8fd8ff").lerp(FLAMME[q.gemisch], 0.6)
	(x[1] as OmniLight3D).light_energy = 6.0 * float(q.kraft)
	(x[2] as Forces).strength = 26.0 * float(q.kraft)

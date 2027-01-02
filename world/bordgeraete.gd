class_name Bordgeraete
extends Node3D
## Was die 18 Geraete aus BAUTEILE.md tun, und die Kabel, die man ihnen mit dem Kabelschiesser legt (player/kabelschiesser.gd).
## - Jedes dieser Geraete ist ein gewoehnliches Loot. Sobald es irgendwo festsitzt, haengt es als Netz.Geraet am Stellwerk.
## - Strom bekommt es nur ueber ein Kabel. Kabel tragen Strom und Signal, wie die Kabelbaeume im Schiff.
## - Loest oder zerschneidet man es, faellt es aus dem Netz, und seine Kabel reissen dort ab.
## - Selbst Angebrachtes und Verlegtes merkt sich der Ort (stand/laden, main.gd speichert es im Spielstand).

const KW_PUFFER := 60.0                ## so viel traegt die Kondensatorbank bei einer Spitze
const PUFFER_S := 20.0
const BUCHSE := Vector3.UP              ## die gelbe Buchse, die auf den Modellen oben sitzt
const FASST := 0.75                    ## m, so nah muss etwas am Einwurf sein

## last: kW, rang: wird bei Ueberlast in dieser Reihenfolge abgeworfen. an: Anschluesse als Anteil der halben Kiste.
const ARTEN := {
	"nm_kondensator": {"titel": "Kondensatorbank", "last": 0.0, "rang": 3, "an": {"netz": BUCHSE}},
	"nm_sicherung": {"titel": "Sicherungsblock", "last": 0.0, "rang": 2, "an": {"ein": BUCHSE, "aus": Vector3(-1, 0, 0)}, "fach": ["nm_sicherungspatrone", Vector3(0, -0.1, -0.2)],
		"einstellungen": {"Nennleistung": {"stufen": ["5 kW", "25 kW", "50 kW"], "folge": ["brennt früh durch, schützt am besten", "reicht für wenige Geräte", "trägt fast alles"], "start": 1}}},
	"nm_umschalter": {"titel": "Umschalter", "last": 0.0, "rang": 2, "an": {"a": Vector3(-1, 0.6, 0), "b": Vector3(-1, -0.6, 0), "aus": BUCHSE},
		"einstellungen": {"Zuleitung": {"stufen": ["A", "B", "selbsttätig"], "folge": ["nur Zuleitung A", "nur Zuleitung B", "nimmt B, sobald A tot ist"], "start": 2}}},
	"nm_zerfallsbatterie": {"titel": "Zerfallsbatterie", "last": 0.0, "rang": 1, "an": {"netz": BUCHSE}, "liefert": 12.0},
	"nm_waermepumpe": {"titel": "Wärmepumpe", "last": [0.0, 9.0], "rang": 40, "an": {"netz": BUCHSE},
		"einstellungen": {"Betrieb": {"stufen": ["aus", "ein"], "folge": ["pumpt nicht", "kühlt den Reaktor am selben Netz eine Stufe stärker, 9 kW"], "start": 1}}},
	"nm_klappradiator": {"titel": "Klappradiator", "last": 1.0, "rang": 42, "an": {"netz": Vector3(1, 0, 0.6)},
		"einstellungen": {"Flügel": {"stufen": ["eingeklappt", "ausgeklappt"], "folge": ["kühlt nicht, ist geschützt", "kühlt den Reaktor am selben Netz, draußen dreimal so gut wie drinnen"], "start": 1}}},
	"nm_kreisel": {"titel": "Kreiselblock", "last": [0.0, 6.0], "rang": 62, "an": {"netz": BUCHSE},
		"einstellungen": {"Drehzahl": {"stufen": ["aus", "ein"], "folge": ["läuft langsam aus", "Loses in der Nähe kommt zur Ruhe, 6 kW"], "start": 1}}},
	"nm_radar": {"titel": "Suchradar", "last": 4.0, "rang": 64, "an": {"netz": Vector3(0.8, -0.7, 0)},
		"einstellungen": {"Reichweite": {"stufen": ["40 m", "90 m", "160 m"], "folge": ["nur das Nächste", "die Umgebung", "auch weit Entferntes"], "start": 1}}},
	"nm_prallschild": {"titel": "Prallschild", "last": 0.0, "rang": 1, "an": {}},
	"nm_magnetgreifer": {"titel": "Magnetgreifer", "last": [0.0, 5.0], "rang": 58, "an": {"netz": Vector3(0.4, 0.9, 0)},
		"einstellungen": {"Magnet": {"stufen": ["aus", "ein"], "folge": ["lässt los", "zieht Metall aus drei Metern an und hält es, 5 kW"], "start": 1}}},
	"nm_teiledrucker": {"titel": "Teiledrucker", "last": 9.0, "rang": 60, "an": {"netz": BUCHSE},
		"einstellungen": {"Vorlage": {"stufen": ["Drahtspule", "Schlauchkupplung", "Sicherungspatrone", "CO2-Patrone"], "folge": ["braucht 3 kg Schrott", "braucht 3 kg Schrott", "braucht 1 kg Schrott", "braucht 6 kg Schrott"], "start": 0}}},
	"nm_sortierer": {"titel": "Erzsortierer", "last": 5.0, "rang": 61, "an": {"netz": BUCHSE}},
	"nm_co2filter": {"titel": "CO2-Filter", "last": 2.0, "rang": 25, "an": {"netz": BUCHSE}, "fach": ["nm_co2patrone", Vector3(0.18, -0.25, -0.12)]},
	"nm_sauerstofferzeuger": {"titel": "Sauerstofferzeuger", "last": 7.0, "rang": 30, "an": {"netz": BUCHSE}},
	"nm_loeschanlage": {"titel": "Löschanlage", "last": 0.0, "rang": 1, "an": {},
		"einstellungen": {"Auslösung": {"stufen": ["gesperrt", "bei Feuer", "jetzt"], "folge": ["löscht nie", "löscht, sobald es in der Nähe brennt", "ein Stoß sofort"], "start": 1}}},
	"nm_zuggeraet": {"titel": "Zuggerät", "last": 0.0, "rang": 1, "an": {},
		"einstellungen": {"Anzeige": {"stufen": ["Zug", "Bestwert"], "folge": ["was gerade daran zieht", "der stärkste Zug bisher"], "start": 0}}},
	"nm_drohnenbucht": {"titel": "Drohnenbucht", "last": 3.0, "rang": 28, "an": {"netz": BUCHSE},
		"einstellungen": {"Auftrag": {"stufen": ["warten", "flicken"], "folge": ["die Drohne bleibt zu Hause", "die Drohne flickt Kabel, je Bruch eine Drahtspule"], "start": 1}}},
	"nm_schaltkasten": {"titel": "Schaltkasten", "last": 0.0, "rang": 2, "an": {"ein": BUCHSE, "aus": Vector3(-1, 0, 0)},
		"einstellungen": {"Schalter": {"stufen": ["aus", "ein"], "folge": ["dahinter fehlen Strom und Signal", "Strom und Signal gehen durch"], "start": 1, "an": true}}},
	"nm_zeitschaltuhr": {"titel": "Zeitschaltuhr", "last": 0.0, "rang": 2, "an": {"ein": BUCHSE, "aus": Vector3(-1, 0, 0)},
		"einstellungen": {"Takt": {"stufen": ["5 s", "20 s", "60 s"], "folge": ["schaltet alle 5 Sekunden um", "schaltet alle 20 Sekunden um", "schaltet jede Minute um"], "start": 0}}}}
const ANSCHLUSS := {"netz": "Strom", "ein": "Eingang", "aus": "Ausgang", "a": "Zuleitung A", "b": "Zuleitung B"}

## Wo sie lose herumliegen: Ort -> Modelle. Nur ein Vorschlag, bis die Geschichte es besser weiss.
const LIEGT := {
	"wrack": ["nm_zerfallsbatterie", "nm_magnetgreifer", "nm_loeschanlage", "nm_zeitschaltuhr"],
	"bauart_a": ["nm_kondensator", "nm_sicherung", "nm_sicherungspatrone", "nm_sicherungspatrone", "nm_umschalter", "nm_zuggeraet"],
	"tanker": ["nm_waermepumpe", "nm_klappradiator"], "traeger": ["nm_prallschild", "nm_kreisel"]}
const LOSE := {"nm_kondensator": [160, 320], "nm_sicherung": [26, 85], "nm_umschalter": [18, 70], "nm_zerfallsbatterie": [95, 720], "nm_waermepumpe": [110, 290], "nm_kreisel": [150, 380],
	"nm_klappradiator": [85, 210], "nm_radar": [44, 190], "nm_prallschild": [130, 90], "nm_magnetgreifer": [140, 240], "nm_teiledrucker": [180, 640], "nm_sortierer": [150, 310], "nm_co2filter": [48, 150],
	"nm_sauerstofferzeuger": [105, 380], "nm_loeschanlage": [32, 120], "nm_zuggeraet": [90, 60], "nm_drohnenbucht": [62, 280], "nm_zeitschaltuhr": [4, 45], "nm_schaltkasten": [3, 30], "nm_flickdrohne": [14, 340],
	"nm_sicherungspatrone": [0.6, 8], "nm_co2patrone": [3, 22]}
const NAMEN := {"nm_sicherungspatrone": "Sicherungspatrone", "nm_co2patrone": "CO2-Patrone", "nm_flickdrohne": "Flickdrohne"}
const DRUCKT := [["r_drahtspule", "Drahtspule", 1.2, 12, 3.0], ["schlauchkupplung", "Schlauchkupplung", 1.6, 12, 3.0], ["nm_sicherungspatrone", "Sicherungspatrone", 0.6, 8, 1.0], ["nm_co2patrone", "CO2-Patrone", 3.0, 22, 6.0]]

class Ding:
	var l: Loot
	var art := ""
	var name := ""
	var g: Netz.Geraet
	var s: Stellwerk.Stellung
	var d := {}                       ## was sich das Geraet merkt, nur Zahlen
	var teile: Array[AnimatableBody3D] = []
	var schild: Label3D
	var feld: Forces
	var eigen := false                ## vom Spieler angebracht
	var ort := Vector3.ZERO

class Strecke:                        ## ein selbst verlegter Kabelbaum
	var a := ""
	var b := ""
	var weg := PackedVector3Array()
	var straenge: Array[Netz.Strang] = []
	var kabel: Array = []

var level: Level
var werk: Stellwerk
var dinge: Array[Ding] = []
var strecken: Array[Strecke] = []
var _t := 0
var _nr := 0
var _marken: Array[Label3D] = []
var _drohnen := {}                    ## Name der Bucht -> {l, weg, k, tut, zeit, ziel}


## Der Knoten dieses Orts, null: hier gibt es kein Bordnetz mit Einstellungen.
static func bei(l: Level) -> Bordgeraete:
	if l == null or not l.netz is Stellwerk or not l is Baukasten:
		return null
	if l.has_meta("bordgeraete") and is_instance_valid(l.get_meta("bordgeraete")):
		return l.get_meta("bordgeraete")
	var b := Bordgeraete.new()
	b.level = l
	b.werk = l.netz as Stellwerk
	l.set_meta("bordgeraete", b)
	l.add_child(b)
	b.suchen()
	return b


## Loses Geraet zum Finden. Vor dem Zaehlen der Beute rufen, damit Mitgenommenes wegbleibt.
static func hinlegen(l: Level, ort: String) -> void:
	if not LIEGT.has(ort) or not l is Baukasten:
		return
	var w := RandomNumberGenerator.new()
	w.seed = hash("bord " + ort)
	var raeume: Array = l.rooms.keys().filter(func(r: String) -> bool: return not r.begins_with("tuer") and not r.begins_with("zw") and not r.begins_with("b_") and (l.rooms[r] as AABB).get_shortest_axis_size() > 2.6)
	raeume.sort()
	if raeume.is_empty():
		return
	for id: String in LIEGT[ort]:
		var x := loses(id)
		var halb := (load("res://assets/meshes/%s.res" % id) as Mesh).get_aabb()
		var r := halb.size.length() * 0.5
		for versuch in 200:
			var dreh := Basis(Vector3.UP, (w.randi() % 4) * PI * 0.5) # gerade, damit auch Grosses in enge Raeume passt
			var gross := (Transform3D(dreh, Vector3.ZERO) * AABB(halb.size * -0.5, halb.size)).size + Vector3.ONE * 0.2
			var b: AABB = l.rooms[raeume[w.randi() % raeume.size()]]
			b = AABB(b.position + gross * 0.5, b.size - gross)
			if b.size.x < 0.05 or b.size.y < 0.05 or b.size.z < 0.05:
				continue
			var at := b.position + b.size * Vector3(w.randf(), w.randf(), w.randf())
			var kiste := AABB(at - gross * 0.5, gross)
			if l.cutter.fixed.any(func(s: Cutter.Solid) -> bool: return s.box.intersects(kiste)) or Loot.all.any(func(o: Loot) -> bool: return kiste.grow(o.size * 0.5).has_point(o.global_position)) or at.distance_to(l.player.com if l.player else Vector3.ZERO) < 1.5 + r:
				continue
			x.transform = Transform3D(dreh, at - dreh * halb.get_center())
			break
		if x.position == Vector3.ZERO:
			x.free()
			continue
		l.add_child(x)


static func loses(id: String) -> Loot:
	var q: Array = LOSE[id]
	var x := Loot.make(id, ARTEN[id].titel if ARTEN.has(id) else NAMEN.get(id, id), q[0], q[1], "Mit dem Kabelschießer (8) festsetzen und anschließen." if ARTEN.has(id) else "Passt in das Gerät mit dem gleichen Namen.")
	x.is_module = true
	return x


# --- An- und abmelden --------------------------------------------------------------------------------------

func suchen() -> void:
	for l in Loot.all:
		if ARTEN.has(l.id) and Netz.heil(l) and l.mounts.size() and not l.piece and level.is_ancestor_of(l) and not dinge.any(func(x: Ding) -> bool: return x.l == l):
			anmelden(l, "bg_%s_%s" % [l.id.trim_prefix("nm_"), Schnittstand._ort(l.global_position, 0.1).replace(" ", "_")])


func anmelden(l: Loot, name_: String, eigen := false) -> Ding:
	var a: Dictionary = (ARTEN[l.id] as Dictionary).duplicate(true)
	var x := Ding.new()
	x.l = l
	x.art = l.id.trim_prefix("nm_")
	x.name = name_
	x.eigen = eigen
	x.ort = l.global_position
	var g := werk.geraet(name_, a.titel)
	g.node = l
	g.koerper = true
	g.set_meta("still", true) # meldet sich selbst
	g.set_meta("zeilen", _zeilen.bind(x))
	x.g = g
	var netz := name_ + ".netz"
	if a.has("liefert"):
		g.gibt = {"strom": netz}
	elif (a.an as Dictionary).has("netz"):
		g.braucht = {"strom": netz}
	elif (a.an as Dictionary).has("aus"):
		var ein := name_ + (".ein" if (a.an as Dictionary).has("ein") else ".a")
		g.leitet = {"strom": [ein, name_ + ".aus"], "daten": [ein, name_ + ".aus"]}
	if a.has("fach"):
		var f := Steckfach.new()
		f.level = level
		f.id = a.fach[0]
		level.add_child(f)
		f.global_transform = l.global_transform * Transform3D(Basis.IDENTITY, a.fach[1])
		g.faecher.push_back(f)
		if not l.has_meta("gefuellt"): # beim ersten Mal steckt eine Patrone drin
			l.set_meta("gefuellt", true)
			_patrone(f)
	if not a.has("einstellungen"):
		a["einstellungen"] = {}
	x.s = werk.anlegen(g, x.art, a)
	level.pulte.push_back({"node": l, "geraet": g})
	Pruefschiff._netz_zuletzt(l) # die Blickabfrage nimmt das letzte Kind als Netz
	if not l.child_order_changed.is_connected(Pruefschiff._netz_zuletzt):
		l.child_order_changed.connect(Pruefschiff._netz_zuletzt.bind(l), CONNECT_DEFERRED)
	_aufbauen(x)
	dinge.push_back(x)
	werk.neu_verdrahtet()
	return x


func _patrone(f: Steckfach) -> void:
	var p := loses(f.id)
	p.transform = f.global_transform
	level.add_child(p)
	f.setzen(p)


func abmelden(x: Ding) -> void:
	dinge.erase(x)
	for q in strecken: # am Geraet reisst das Kabel ab
		for e: Array in [[q.a, 0], [q.b, q.weg.size() - 2]]:
			if String(e[0]).get_slice(".", 0) == x.name:
				_reissen(q, e[1], e[0] == q.a)
	for f: Steckfach in x.g.faecher:
		f.freigeben()
		f.queue_free()
	for n in x.teile:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			for s in level.cutter.fixed.duplicate():
				if s.node == n:
					level.cutter.fixed.erase(s)
			n.queue_free()
	for n: Variant in [x.schild, x.feld]:
		if is_instance_valid(n):
			(n as Node).queue_free()
	for k in range(level.pulte.size() - 1, -1, -1):
		if level.pulte[k].get("geraet") == x.g:
			level.pulte.remove_at(k)
	werk.geraete.erase(x.name)
	werk.stellungen.erase(x.name)
	werk.kuehlhilfe.clear()
	if is_instance_valid(x.l):
		x.l.remove_meta("verbaut")
	werk.neu_verdrahtet()


## Kleiner Text am Geraet
func _schild(x: Ding, at: Vector3, hoch := 0.05) -> void:
	var t := Label3D.new()
	t.font_size = 40
	t.pixel_size = hoch / 40.0
	t.outline_size = 5
	t.modulate = Color(0.65, 1.0, 0.8)
	t.double_sided = false
	t.visibility_range_end = 9.0
	add_child(t)
	t.global_transform = x.l.global_transform * Transform3D(Basis(Vector3.UP, PI), at)
	x.schild = t


## Bewegliches Teil am Geraet, schneidbar wie alles andere
func _beweglich(x: Ding, modell: String, lage: Transform3D) -> void:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % modell)
	m.material_override = Look.variant(1.0)
	var c := CollisionShape3D.new()
	c.shape = Slicer.exact(m.mesh.get_faces())
	n.add_child(c)
	n.add_child(m)
	n.set_meta("was", modell)
	n.set_meta("lage", lage)
	n.set_meta("raum", level.sight.room_at(x.l.global_position, 0.3))
	level.add_child(n)
	n.global_transform = x.l.global_transform * lage
	level.cutter._register(n, m)
	x.teile.push_back(n)


func _dreh(x: Ding, k: int, lage: Transform3D) -> void:
	if k < x.teile.size() and is_instance_valid(x.teile[k]) and not x.teile[k].is_queued_for_deletion():
		x.teile[k].global_transform = x.l.global_transform * lage
		for s in level.cutter.fixed:
			if s.node == x.teile[k]:
				s.box = s.mi.global_transform * s.mi.mesh.get_aabb()
				return


func _da(x: Ding, k: int) -> bool:
	return k < x.teile.size() and is_instance_valid(x.teile[k]) and not x.teile[k].is_queued_for_deletion()


func _aufbauen(x: Ding) -> void:
	match x.art:
		"klappradiator":
			for k in 4:
				_beweglich(x, "nm_radiatorlamelle", _lamelle(k, 0.0))
			x.d["auf"] = 0.0
		"kreisel":
			_beweglich(x, "nm_kreiselrad", Transform3D.IDENTITY)
			x.d["tempo"] = 0.0
			x.d["winkel"] = 0.0
		"radar":
			_beweglich(x, "nm_radarbalken", Transform3D(Basis.IDENTITY, Vector3(0, 0.7, 0)))
			x.d["winkel"] = 0.0
		"sortierer":
			_beweglich(x, "nm_sortierklappe", Transform3D(Basis.IDENTITY, Vector3(-0.2, 0.28, 0)))
			x.d["klappe"] = 0.0
			_schild(x, Vector3(0.62, 0.42, -0.5))
		"teiledrucker":
			x.d["kg"] = 0.0
			x.d["fertig"] = 0.0
			_beweglich(x, "nm_druckkopf", Transform3D(Basis.IDENTITY, Vector3(0, 0.42, -0.05)))
			_schild(x, Vector3(0, -0.02, -0.5))
		"kondensator":
			x.s.stand = 0.3
			_schild(x, Vector3(0, -0.62, -0.3))
		"sauerstofferzeuger":
			x.d["wasser"] = 2.0
			_schild(x, Vector3(0, -0.62, -0.32))
		"loeschanlage":
			x.d["stoesse"] = 3
			x.d["zeit"] = 0.0
		"zuggeraet":
			x.d["best"] = 0.0
			_schild(x, Vector3(0, 1.45, -0.3), 0.09)
		"zeitschaltuhr":
			x.d["rest"] = 5.0
			_schild(x, Vector3(0, -0.3, -0.1))
		"co2filter":
			x.d["rest"] = 240.0
			x.feld = Forces.make(Forces.Kind.JET, x.l.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.2, -1.7)), Vector3(1.0, 1.0, 1.7), 0.0)
			level.add_child(x.feld)
		"drohnenbucht":
			x.d["spulen"] = 1
			_schild(x, Vector3(0, -0.36, -0.4))
		"prallschild":
			x.d["treffer"] = 0


## Weltpunkt eines eigenen Anschlusses
func buchse(x: Ding, port: String) -> Vector3:
	var b := x.l.mesh_i.mesh.get_aabb()
	var an: Vector3 = ARTEN["nm_" + x.art].an[port]
	if an == BUCHSE:
		return x.l.global_transform * Vector3(0, b.end.y + 0.02, 0.05)
	return x.l.global_transform * (b.get_center() + b.size * 0.5 * an * Vector3(1.03, 1, 1))


# --- Kabel ------------------------------------------------------------------------------------------------

## Anschluss am getroffenen Koerper: [Name, Ort, Titel] oder leer. Ein Verteiler bekommt fuer jedes Kabel einen neuen Abgang.
func anschluss(n: Object, at: Vector3) -> Array:
	for x in dinge:
		if x.l == n:
			var best := []
			var bd := INF
			for p: String in ARTEN["nm_" + x.art].an:
				var o := buchse(x, p)
				if o.distance_to(at) < bd:
					bd = o.distance_to(at)
					best = [x.name + "." + p, o, "%s, %s" % [x.g.titel, ANSCHLUSS[p]], n]
			return best
	for g: Netz.Geraet in werk.geraete.values():
		if g.node != n or not Netz.heil(g.node):
			continue
		if g.leitet.has("strom"):
			var k := 0
			while (g.leitet.strom as Array).has("%s.s%d" % [g.name, k]) and strecken.any(func(q: Strecke) -> bool: return q.a == "%s.s%d" % [g.name, k] or q.b == "%s.s%d" % [g.name, k]):
				k += 1
			return ["%s.s%d" % [g.name, k], at, g.titel, n]
		var p: String = g.gibt.get("strom", g.braucht.get("strom", ""))
		return [p, at, g.titel, n] if p != "" else []
	return []


func _abgang(port: String) -> void:
	var g: Netz.Geraet = werk.geraete.get(port.get_slice(".", 0))
	if g and port.get_slice(".", 1).begins_with("s") and port.get_slice(".", 1).substr(1).is_valid_int():
		for m: String in ["strom", "daten"]:
			if g.leitet.has(m) and not (g.leitet[m] as Array).has(port):
				(g.leitet[m] as Array).push_back(port)


## Ein Stueck Kabel zwischen zwei Schellen, haengt leicht durch.
func stueck(a: Vector3, b: Vector3) -> Cable:
	var quer := (b - a).cross(Vector3.UP)
	var aus := (quer.cross(b - a) if quer.length() > 0.01 else Vector3.RIGHT).normalized() * -1.0
	var c := Cable.strung(PackedVector3Array([a, b]), 1.025, aus, 0.034)
	c.has_wall = false
	level.add_child(c)
	return c


## Fertiger Weg von Anschluss a zu Anschluss b. kabel: schon gespannte Stuecke. bruch: was beim Laden schon durch war
func verlegen(a: String, b: String, weg: PackedVector3Array, kabel: Array = [], bruch: Array = []) -> Strecke:
	_abgang(a)
	_abgang(b)
	var q := Strecke.new()
	q.a = a
	q.b = b
	q.weg = weg
	for m: String in ["strom", "daten"]:
		var s := werk.strang(m, a, b, 0.042)
		s.set_meta("geschossen", true) # schnittstand.gd laesst sie aus
		for k in weg.size() - 1:
			s.wege.push_back([weg[k], weg[k + 1]])
			s.raeume.push_back(level.sight.room_at((weg[k] + weg[k + 1]) * 0.5, 0.3))
			s.teile.push_back(self) # das Kabel meldet sich selbst
		q.straenge.push_back(s)
	for k in weg.size() - 1:
		var c: Variant = kabel[k] if k < kabel.size() else null
		if bruch.has(k):
			for s in q.straenge:
				s.bruch.push_back(k)
			q.kabel.push_back(null)
			continue
		if c == null:
			c = stueck(weg[k], weg[k + 1])
		(c as Cable).was_cut.connect(_durch.bind(q, k))
		q.kabel.push_back(c)
	strecken.push_back(q)
	werk.neu_verdrahtet()
	return q


func _durch(wo: Vector3, q: Strecke, k: int) -> void:
	level.cable_cut.emit(wo)
	for s in q.straenge:
		if not s.bruch.has(k):
			s.bruch.push_back(k)
	werk.rechnen()


func _reissen(q: Strecke, k: int, vorn: bool) -> void:
	if k < 0 or k >= q.kabel.size() or not is_instance_valid(q.kabel[k]):
		return
	var c := q.kabel[k] as Cable
	c.pinned[0 if vorn else c.pinned.size() - 1] = 0
	c.calm = 0.0
	for s in q.straenge:
		if not s.bruch.has(k):
			s.bruch.push_back(k)


# --- Anbringen --------------------------------------------------------------------------------------------

## Loses Geraet an die naechste Flaeche setzen. Liefert "" oder warum es nicht geht.
func anbringen(l: Loot) -> String:
	if not ARTEN.has(l.id) or l.piece or l.share <= 0.75:
		return "Das lässt sich nicht mehr anbringen"
	var raum := l.get_world_3d().direct_space_state
	var b := l.mesh_i.mesh.get_aabb()
	var mitte := l.global_transform * b.get_center()
	var best := {}
	var bd := 1.0
	for k in 26:
		var d := Vector3([-1, 0, 1][(k if k < 13 else k + 1) % 3], [-1, 0, 1][((k if k < 13 else k + 1) / 3) % 3], [-1, 0, 1][(k if k < 13 else k + 1) / 9]).normalized()
		var h := raum.intersect_ray(PhysicsRayQueryParameters3D.create(mitte, mitte + d * 3.0, Player.LAYER_WORLD, [l.get_rid()]))
		if h.is_empty() or h.collider is Loot or h.collider is AnimatableBody3D:
			continue
		var luft := mitte.distance_to(h.position) - _halb(b, l.global_basis, -(h.normal as Vector3))
		if luft < bd:
			bd = luft
			best = h
	if best.is_empty():
		return "Keine Wand nah genug: schieb es näher heran"
	# Welche Seite an die Wand kommt: die naechstliegende. Wandgeraete haben sie hinten, der Magnetgreifer oben
	var n: Vector3 = best.normal
	var achse := Vector3.ZERO
	var bw := -2.0
	for a: Vector3 in [Vector3.BACK, Vector3.UP, Vector3.DOWN]:
		var gut := (l.global_basis * a).dot(-n) + (0.7 if a == _rueckseite(l.id) else 0.0)
		if gut > bw:
			bw = gut
			achse = a
	var jetzt := (l.global_basis * achse).normalized()
	var dreh := Basis(Quaternion(jetzt, -n)) if jetzt.dot(-n) > -0.999 else Basis(l.global_basis.x.normalized(), PI)
	l.global_basis = (dreh * l.global_basis).orthonormalized()
	# auf die Achsen des Raums einrasten, sonst haengt es schief
	var quer := l.global_basis.x
	if absf(quer.dot(n)) > 0.9:
		quer = l.global_basis.y
	var z := Vector3.UP if absf(n.y) < 0.9 else Vector3.BACK
	for v: Vector3 in [z, -z, z.cross(n), n.cross(z)]:
		if v.dot(quer) > 0.7:
			l.global_basis = (Basis(Quaternion(quer.normalized(), (v - n * v.dot(n)).normalized())) * l.global_basis).orthonormalized()
			break
	var weg := _halb(b, l.global_basis, -n)
	var neu: Vector3 = (best.position as Vector3) + n * ((mitte - (best.position as Vector3)).dot(n) * 0.0 + weg + 0.01) + ((mitte - (best.position as Vector3)) - n * (mitte - (best.position as Vector3)).dot(n))
	l.global_position += neu - l.global_transform * b.get_center()
	festsetzen(l, n)
	_nr += 1
	while werk.geraete.has("kg_%d" % _nr):
		_nr += 1
	anmelden(l, "kg_%d" % _nr, true)
	return ""


static func _rueckseite(id: String) -> Vector3:
	return {"nm_magnetgreifer": Vector3.UP, "nm_loeschanlage": Vector3.UP, "nm_radar": Vector3.DOWN, "nm_klappradiator": Vector3.DOWN, "nm_kreisel": Vector3.DOWN, "nm_zerfallsbatterie": Vector3.DOWN, "nm_zuggeraet": Vector3.DOWN, "nm_teiledrucker": Vector3.DOWN, "nm_sortierer": Vector3.DOWN}.get(id, Vector3.BACK)


static func _halb(b: AABB, basis_: Basis, d: Vector3) -> float:
	var v := basis_.inverse() * d
	return absf(v.x) * b.size.x * 0.5 + absf(v.y) * b.size.y * 0.5 + absf(v.z) * b.size.z * 0.5


## Halterungen zwischen Geraet und Wand, zerschneidbar wie alle
func festsetzen(l: Loot, n: Vector3) -> void:
	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.reset_physics_interpolation()
	var b := l.mesh_i.mesh.get_aabb()
	var u := l.global_basis.inverse() * -n
	var ax := u.abs().max_axis_index()
	var fuss := b.get_center() + u.normalized() * b.size[ax] * 0.5
	for s: float in [-1.0, 1.0]:
		var e := (ax + 1) % 3 if b.size[(ax + 1) % 3] > b.size[(ax + 2) % 3] else (ax + 2) % 3
		var c := fuss
		c[e] += s * b.size[e] * 0.45
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/halterung.res")
		m.material_override = Look.variant(2.0)
		level.add_child(m)
		m.global_transform = Transform3D(l.global_basis.orthonormalized(), l.global_transform * c)
		l.mounts.push_back(m)
		level.brackets.push_back({"node": m, "loot": l, "heat": 0.0})
		level.sight.add(m, level.sight.room_at(m.global_position, 0.3))
		if level is Pruefschiff and not (level as Pruefschiff)._an_wand(m.global_position): # haelt nur, solange das Teil dahinter da ist
			var an := (level as Pruefschiff)._halt_bei(m.global_position)
			if an:
				(level as Pruefschiff)._sitz.push_back([m, l, an, (level as Pruefschiff)._weite(an, m.global_position) + 0.06])
	l.mounts0 = l.mounts.size()
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
	l.remove_meta("beute")
	l.set_meta("verbaut", true)


# --- Merken -----------------------------------------------------------------------------------------------

func stand() -> Dictionary:
	var out := {"geraete": [], "kabel": []}
	for x in dinge:
		if x.eigen and Netz.heil(x.l):
			out.geraete.push_back({"name": x.name, "id": x.l.id, "titel": x.l.title, "kg": x.l.kg, "wert": x.l.value, "lage": x.l.global_transform, "werte": x.s.werte.duplicate(), "stand": x.s.stand, "d": x.d.duplicate(),
				"drohne": _drohnen.has(x.name), "fach": x.g.faecher.size() > 0 and (x.g.faecher[0] as Steckfach).drin != null})
	for q in strecken:
		out.kabel.push_back({"a": q.a, "b": q.b, "weg": q.weg, "bruch": q.straenge[0].bruch.duplicate()})
	return out


func laden(st: Dictionary) -> void:
	for q: Dictionary in st.get("geraete", []):
		var l := loses(q.id)
		l.title = q.titel
		l.kg = q.kg
		l.value = q.wert
		l.transform = q.lage
		l.set_meta("gefuellt", true)
		level.add_child(l)
		var u := l.global_basis * _rueckseite(l.id)
		festsetzen(l, -u.normalized())
		var x := anmelden(l, q.name, true)
		x.s.werte.merge(q.werte, true)
		x.s.stand = q.stand
		x.d.merge(q.d, true)
		if q.drohne:
			x.d.erase("hatte")
		if q.fach:
			_patrone(x.g.faecher[0])
	for q: Dictionary in st.get("kabel", []):
		verlegen(q.a, q.b, q.weg, [], q.bruch)
	werk.neu_verdrahtet()


# --- Ablauf ------------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_t += 1
	if _t % 20 == 0:
		suchen()
		_flicken_gleich()
	for x: Ding in dinge.duplicate():
		if not Netz.heil(x.l) or x.l.mounts.is_empty():
			if x.art == "kondensator" and x.s.stand > 0.15 and (not is_instance_valid(x.l) or x.l.share < 0.98):
				_entladen(x)
			elif x.art == "kreisel" and float(x.d.tempo) > 0.25 and is_instance_valid(x.l): # der Schwung will irgendwohin
				x.l.angular_velocity = x.l.global_basis.y * 14.0 * float(x.d.tempo)
				x.l.linear_velocity += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * 2.5 * float(x.d.tempo)
				_sagen("Der Rotor drehte noch: Der Kreiselblock reißt sich los")
			abmelden(x)
			continue
		if has_method("_" + x.art):
			call("_" + x.art, x, dt)
	if _t % 30 == 0:
		_kuehlen()
	_drohnen_fliegen(dt)


func _sagen(t: String) -> void:
	werk.gemeldet.emit(t)


## Eine Drahtspule flickt Strom und Signal zugleich, auch auf Schiffen, deren Leitungen sonst getrennt laufen.
func _flicken_gleich() -> void:
	for q in strecken:
		for k: int in q.straenge[1].bruch.duplicate():
			if not q.straenge[0].bruch.has(k):
				q.straenge[1].bruch.erase(k)
		for k: int in q.straenge[0].bruch.duplicate():
			if not q.straenge[1].bruch.has(k):
				q.straenge[0].bruch.erase(k)


func _zeilen(x: Ding) -> Array:
	match x.art:
		"kondensator": return [["Ladung %d %%" % roundi(x.s.stand * 100.0), x.s.stand > 0.2]]
		"sicherung": return [["Patrone in Ordnung" if x.g.an else "Patrone durchgebrannt oder fehlt", x.g.an]]
		"umschalter": return [["Durchgeschaltet: " + ("A" if (x.g.leitet.strom[0] as String).ends_with(".a") else "B"), true]]
		"zerfallsbatterie": return [["Liefert 12 kW, strahlt", true]]
		"radar": return [["Steht drinnen, sieht nur 15 m weit" if _drin(x) else "Freie Sicht", not _drin(x)]]
		"klappradiator": return [["Drinnen kühlt er kaum" if _drin(x) else "Strahlt ins All ab", not _drin(x)]]
		"teiledrucker": return [["Schrott %.1f kg" % float(x.d.kg), true]]
		"co2filter": return [["Patrone reicht noch %d s" % roundi(x.d.rest), float(x.d.rest) > 30.0]]
		"sauerstofferzeuger": return [["Wasser %.1f kg" % float(x.d.wasser), float(x.d.wasser) > 0.4]]
		"loeschanlage": return [["%d Stöße übrig" % int(x.d.stoesse), int(x.d.stoesse) > 0]]
		"schaltkasten": return [["Durchgang offen" if x.g.an else "Durchgang gesperrt", x.g.an]]
		"zeitschaltuhr": return [["%s, noch %d s" % ["ein" if x.g.an else "aus", ceili(x.d.rest)], true]]
		"prallschild": return [["%d von 10 Treffern" % int(x.d.treffer), int(x.d.treffer) < 7]]
		"drohnenbucht": return [["Drahtspulen: %d" % int(x.d.spulen), int(x.d.spulen) > 0], [_drohnentext(x), _drohnen.has(x.name)]]
	return []


func _drin(x: Ding) -> bool:
	return level.sight.room_at(x.l.global_position) != ""


func _stufe(x: Ding, e: String) -> int:
	return int(x.s.werte.get(e, 0))


## Loses in der Naehe eines Punkts am Geraet, das niemand haelt
func _nah(x: Ding, at: Vector3, weit: float, passt: Callable) -> Loot:
	var p := x.l.global_transform * at
	for l in Loot.all:
		if l != level.player.held and not l.freeze and not l.is_queued_for_deletion() and not l.has_meta("weg") and l.global_position.distance_to(p) < weit and passt.call(l):
			return l
	return null


## Verschwindet im Einwurf.
func _schlucken(l: Loot, wohin: Vector3) -> void:
	l.set_meta("weg", true)
	l.set_meta("sold", true)
	l.collision_layer = 0
	l.collision_mask = 0
	l.linear_velocity = (wohin - l.global_position) * 2.0
	var tw := l.create_tween()
	tw.tween_property(l.mesh_i, "scale", Vector3.ONE * 0.02, 0.4)
	tw.tween_callback(l.queue_free)


func _auswurf(x: Ding, l: Loot, at: Vector3, v: Vector3) -> void:
	l.position = x.l.global_transform * at
	l.linear_velocity = x.l.global_basis * v
	level.add_child(l)


# --- Strom -------------------------------------------------------------------------------------------------

func _kondensator(x: Ding, dt: float) -> void:
	if x.g.has_meta("hilft"):
		x.s.stand = maxf(0.0, x.s.stand - dt / PUFFER_S)
		if x.s.stand == 0.0:
			x.g.remove_meta("hilft")
			x.g.set_meta("leer", true)
			werk.neu_rechnen()
			_sagen("Kondensatorbank leer")
	elif x.g.laeuft:
		x.s.stand = minf(1.0, x.s.stand + dt / (PUFFER_S * 2.0))
		if x.g.has_meta("leer") and x.s.stand > 0.5:
			x.g.remove_meta("leer")
			werk.neu_rechnen()
	x.schild.text = "%d %%" % roundi(x.s.stand * 100.0)
	if _t % 10 == 0 and x.l.share < 0.98 and x.s.stand > 0.15:
		_entladen(x)


## Angeschnitten: alles auf einmal
func _entladen(x: Ding) -> void:
	var o := x.ort
	var k := x.s.stand
	x.s.stand = 0.0
	_sagen("Die Kondensatorbank entlädt sich")
	for i in 5:
		Fx.sparks(o + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.8, Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5))
	var licht := OmniLight3D.new()
	licht.light_color = Color(0.6, 0.8, 1.0)
	licht.light_energy = 24.0 * k
	licht.omni_range = 11.0
	add_child(licht)
	licht.global_position = o
	var tw := licht.create_tween()
	tw.tween_property(licht, "light_energy", 0.0, 0.35)
	tw.tween_callback(licht.queue_free)
	Feuer.bei(level).zuenden(o, 2.0)
	for l in Loot.all:
		var d := l.global_position - o
		if not l.freeze and d.length() < 4.0:
			l.apply_central_impulse(d.normalized() * minf(l.mass, 60.0) * 3.0 * k)
	if level.player and level.player.com.distance_to(o) < 4.0:
		level.player._impulse((level.player.com - o).normalized() * 140.0 * k)
	for c: Cable in Cable.all.duplicate():
		for p in c.pts:
			if p.distance_to(o) < 1.2:
				c.cut(clampi(c.pts.size() / 2, 1, c.pts.size() - 2), p)
				break


func _sicherung(x: Ding, _dt: float) -> void:
	var f: Steckfach = x.g.faecher[0]
	var da := f.drin != null
	if da != x.g.an:
		x.g.an = da
		werk.neu_rechnen()
		if da:
			_sagen("Neue Patrone sitzt")
	if not da or _t % 30 != 0:
		return
	x.g.an = false # nur was hinter der Sicherung haengt
	werk._gemerkt.clear()
	var dahinter: Dictionary = werk._lauf("strom", [x.name + ".aus"])
	x.g.an = true
	werk._gemerkt.clear()
	var kw := 0.0
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if dahinter.has(s.g.braucht.get("strom", "")):
			kw += werk.last(s)
	if kw > [5.0, 25.0, 50.0][_stufe(x, "Nennleistung")]:
		var l := f.drin
		f.freigeben()
		l.share = 0.6 # passt nicht mehr ins Fach
		l.value = 1
		l.title = "Durchgebrannte Patrone"
		f._leer_seit = Engine.get_physics_frames()
		x.g.an = false
		Fx.sparks(f.global_position, -x.l.global_basis.z)
		l.linear_velocity = -x.l.global_basis.z * 0.6
		_sagen("Sicherung durchgebrannt: %d kW waren zu viel" % roundi(kw))
		werk.neu_rechnen()


func _umschalter(x: Ding, _dt: float) -> void:
	if _t % 12 != 0:
		return
	var jetzt: String = x.g.leitet.strom[0]
	var soll: String = x.name + [".a", ".b", ""][_stufe(x, "Zuleitung")]
	if _stufe(x, "Zuleitung") == 2:
		var nass: Dictionary = werk.nass.get("strom", {})
		soll = jetzt
		for p: String in [".a", ".b"]: # A hat Vorrang
			if _lebt(x, p):
				soll = x.name + p
				break
	if soll != jetzt:
		for m: String in ["strom", "daten"]:
			x.g.leitet[m] = [soll, x.name + ".aus"]
		werk.neu_verdrahtet()
		_sagen("Umschalter: Zuleitung " + soll.right(1).to_upper())


## Kommt an diesem Eingang Strom an, ohne den eigenen Ausgang mitzuzaehlen?
func _lebt(x: Ding, p: String) -> bool:
	x.g.an = false
	werk._gemerkt.clear()
	var da: Dictionary = werk._lauf("strom", [x.name + p])
	x.g.an = true
	werk._gemerkt.clear()
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.g.laeuft and s.g.gibt.has("strom") and da.has(s.g.gibt.strom) and werk.leistung(s) > 0.0:
			return true
	return false


## B kippt ihn direkt, ohne Einstellpult (Stellwerk.bedienen)
func _schaltkasten(x: Ding, _dt: float) -> void:
	if not x.g.has_meta("schalter"):
		x.g.set_meta("schalter", "Schalter")
	x.g.set_meta("hinweis", "B: ausschalten" if x.g.an else "B: einschalten")
	var soll := _stufe(x, "Schalter") == 1
	if x.g.an != soll: # nach dem Laden
		x.g.an = soll
		werk.neu_rechnen()


func _zeitschaltuhr(x: Ding, dt: float) -> void:
	x.d.rest = float(x.d.rest) - dt
	var takt: float = [5.0, 20.0, 60.0][_stufe(x, "Takt")]
	x.d.rest = minf(x.d.rest, takt)
	if float(x.d.rest) <= 0.0:
		x.d.rest = takt
		x.g.an = not x.g.an
		werk.neu_rechnen()
	x.schild.text = "%s %d" % ["EIN" if x.g.an else "AUS", ceili(x.d.rest)]


# --- Waerme ------------------------------------------------------------------------------------------------

func _klappradiator(x: Ding, dt: float) -> void:
	var ziel := float(_stufe(x, "Flügel")) if x.g.laeuft else float(x.d.auf)
	if absf(float(x.d.auf) - ziel) > 0.001 or _t % 40 == 0:
		x.d.auf = move_toward(x.d.auf, ziel, dt * 0.3)
		var a: float = x.d.auf
		for k in x.teile.size():
			_dreh(x, k, _lamelle(k, a))


## Wie ein Akkordeon: zusammengelegt liegen sie flach uebereinander, ausgeklappt kippt jede andersherum.
static func _lamelle(k: int, a: float) -> Transform3D:
	var w := lerpf(0.0, 1.22, a)
	if k % 2:
		w = PI - w # umgeschlagen, ihre Achse liegt auf der anderen Seite
	var hoch := lerpf(0.02 + k * 0.05, 0.27 + (k + 0.5) * 1.12 * sin(1.22), a)
	return Transform3D(Basis(Vector3.RIGHT, w), Vector3(0, hoch - 0.54 * sin(w), 0.54 * cos(w))) # 0,54: so weit liegt die Mitte der Lamelle vor der Achse


func _kuehlen() -> void:
	var neu := {}
	for x in dinge:
		var k := 0.0
		if x.art == "waermepumpe" and x.g.laeuft and _stufe(x, "Betrieb") == 1:
			k = 1.0
		elif x.art == "klappradiator" and float(x.d.auf) > 0.9 and x.g.laeuft:
			k = (0.33 if _drin(x) else 1.0) * x.teile.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion()).size() / 4.0
		if k <= 0.0:
			continue
		var da: Dictionary = werk._lauf("strom", [x.name + ".netz"])
		for s: Stellwerk.Stellung in werk.stellungen.values():
			if s.artname == "reaktor" and da.has(s.g.gibt.get("strom", "")):
				neu[s.g.name] = float(neu.get(s.g.name, 0.0)) + k
	werk.kuehlhilfe = neu


# --- Bewegung und Sicht --------------------------------------------------------------------------------------

func _kreisel(x: Ding, dt: float) -> void:
	if not _da(x, 0):
		x.g.sperre = "Rotor fehlt"
		return
	var an := x.g.laeuft and _stufe(x, "Drehzahl") == 1
	x.d.tempo = move_toward(x.d.tempo, 1.0 if an else 0.0, dt / (12.0 if an else 45.0))
	x.d.winkel = fposmod(float(x.d.winkel) + dt * 26.0 * float(x.d.tempo), TAU)
	if float(x.d.tempo) > 0.0:
		_dreh(x, 0, Transform3D(Basis(Vector3.UP, x.d.winkel), Vector3.ZERO))
	if float(x.d.tempo) < 0.3:
		return
	for l in Loot.all:
		if not l.freeze and l != level.player.held and l.global_position.distance_to(x.ort) < 7.0:
			l.angular_velocity *= 1.0 - 1.2 * float(x.d.tempo) * dt
			if l.linear_velocity.length() < 1.5:
				l.linear_velocity *= 1.0 - 0.7 * float(x.d.tempo) * dt


func _radar(x: Ding, dt: float) -> void:
	if not _da(x, 0):
		x.g.sperre = "Antenne fehlt"
	elif x.g.laeuft:
		x.d.winkel = fposmod(float(x.d.winkel) + dt * 1.6, TAU)
		_dreh(x, 0, Transform3D(Basis(Vector3.UP, x.d.winkel), Vector3(0, 0.7, 0)))
	if _t % 20 != 0:
		return
	var ziele := []
	if x.g.laeuft:
		var weit: float = 15.0 if _drin(x) else [40.0, 90.0, 160.0][_stufe(x, "Reichweite")]
		for l in Loot.all:
			if not l.freeze and l.kg >= 2.0 and l != level.player.held and not l.has_meta("weg") and l.global_position.distance_to(x.ort) < weit and (_drin(x) or level.sight.room_at(l.global_position) == ""):
				ziele.push_back(l)
		ziele.sort_custom(func(a: Loot, b: Loot) -> bool: return a.global_position.distance_squared_to(level.player.com) < b.global_position.distance_squared_to(level.player.com))
	for k in 8:
		if k >= _marken.size():
			if k >= ziele.size():
				break
			var t := Label3D.new()
			t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			t.fixed_size = true
			t.no_depth_test = true
			t.pixel_size = 0.0011
			t.font_size = 22
			t.outline_size = 5
			t.modulate = Color(0.45, 1.0, 0.65)
			add_child(t)
			_marken.push_back(t)
		_marken[k].visible = k < ziele.size()
		if k < ziele.size():
			_marken[k].set_meta("l", ziele[k])


func _process(_dt: float) -> void:
	for t in _marken:
		var l: Variant = t.get_meta("l") if t.visible else null
		if t.visible and is_instance_valid(l):
			t.global_position = (l as Loot).global_position
			t.text = "◇ %s\n%d m" % [(l as Loot).title, roundi((l as Loot).global_position.distance_to(level.player.com))]
		else:
			t.visible = false


func _prallschild(x: Ding, _dt: float) -> void:
	var hinein := x.l.global_transform.affine_inverse()
	for l in Loot.all:
		if l.freeze or l.linear_velocity.length_squared() < 6.0:
			continue
		var p := hinein * l.global_position
		var v := hinein.basis * l.linear_velocity
		if absf(p.x) < 1.1 + l.size * 0.3 and absf(p.y) < 1.1 + l.size * 0.3 and absf(p.z) < 0.5 + l.size * 0.5 + absf(v.z) * 0.05 and p.z * v.z < 0.0:
			l.linear_velocity *= 0.12
			l.angular_velocity *= 0.3
			Fx.sparks(l.global_position, -l.linear_velocity)
			x.d.treffer = int(x.d.treffer) + 1
			if int(x.d.treffer) >= 10:
				_sagen("Der Prallschild ist durch")
				for m in x.l.mounts.duplicate():
					for q: Dictionary in level.brackets.duplicate():
						if q.node == m:
							level.brackets.erase(q)
					x.l.unmount(m)
				return


func _magnetgreifer(x: Ding, dt: float) -> void:
	if not x.g.laeuft or _stufe(x, "Magnet") == 0:
		return
	var hinein := x.l.global_transform.affine_inverse()
	var flaeche := x.l.global_transform * Vector3(0, -0.68, 0)
	for l in Loot.all:
		if l.freeze or l == level.player.held or not (l.is_module or l.piece or l.kg >= 8.0 or l.id.begins_with("ab_erz_eisen")):
			continue
		var p := hinein * l.global_position
		var d := l.global_position.distance_to(flaeche)
		if p.y > -0.3 or d > 3.2 + l.size * 0.5:
			continue
		var nah := l.size * 0.55
		if d < nah + 0.25:
			l.linear_velocity = l.linear_velocity.lerp((flaeche - l.global_position).limit_length(0.3), minf(1.0, dt * 8.0))
			l.angular_velocity *= 1.0 - minf(1.0, dt * 6.0)
		else:
			l.sleeping = false
			l.apply_central_force((flaeche - l.global_position).normalized() * minf(l.mass * 5.0, 900.0) / (1.0 + d * d * 0.35))
			l.linear_velocity *= 1.0 - 0.6 * dt


# --- Werkstatt -----------------------------------------------------------------------------------------------

static func _schrott(l: Loot) -> bool:
	return l.note == "" and l.id != "h_turnbeutel" and l.kg <= 60.0 and not l.id.begins_with("pa_") and not l.id.begins_with("dm_") and (l.piece or l.share < 0.75 or l.id in ["ab_erz_eisen", "ab_erz_nickel", "mk_erz"])


func _teiledrucker(x: Ding, dt: float) -> void:
	var q: Array = DRUCKT[_stufe(x, "Vorlage")]
	if x.g.laeuft and _t % 10 == 0 and float(x.d.kg) < 40.0:
		var l := _nah(x, Vector3(0, 0.95, 0.1), FASST, _schrott)
		if l:
			x.d.kg = float(x.d.kg) + l.kg
			_schlucken(l, x.l.global_transform * Vector3(0, 0.8, 0.1))
	if x.g.laeuft and (float(x.d.fertig) > 0.0 or float(x.d.kg) >= float(q[4])):
		if float(x.d.fertig) == 0.0:
			x.d.kg = float(x.d.kg) - float(q[4])
			x.d["was"] = _stufe(x, "Vorlage")
		x.d.fertig = float(x.d.fertig) + dt / 12.0
		_dreh(x, 0, Transform3D(Basis.IDENTITY, Vector3(sin(_t * 0.09) * 0.3, 0.42, -0.05 + sin(_t * 0.023) * 0.18)))
		if float(x.d.fertig) >= 1.0:
			x.d.fertig = 0.0
			var w: Array = DRUCKT[int(x.d.was)]
			var l := Loot.make(w[0], w[1], w[2], w[3], "Frisch gedruckt.")
			_auswurf(x, l, Vector3(0, 0.2, -0.85), Vector3(0, 0, -0.25))
			_sagen("Gedruckt: " + String(w[1]))
	x.schild.text = "DRUCKT %d %%" % roundi(float(x.d.fertig) * 100.0) if float(x.d.fertig) > 0.0 else "%s: %.1f von %.0f kg" % [q[1], float(x.d.kg), float(q[4])]
	x.schild.visible = x.g.laeuft


func _sortierer(x: Ding, dt: float) -> void:
	x.d.klappe = move_toward(x.d.klappe, 0.0, dt * 0.4)
	_dreh(x, 0, Transform3D(Basis(Vector3.BACK, float(x.d.klappe)), Vector3(-0.2, 0.28, 0)))
	x.schild.visible = x.g.laeuft
	x.schild.text = "BEREIT"
	if not x.g.laeuft or _t % 15 != 0:
		return
	var l := _nah(x, Vector3(0, 0.8, 0.1), FASST, func(o: Loot) -> bool: return not o.has_meta("sortiert") and not o.title.ends_with("sortiert") and (o.id.begins_with("ab_erz_") or o.id == "mk_erz" or o.id.begins_with("brocken_") or o.id.begins_with("splitter_") or o.id.begins_with("ab_stein") or o.id.begins_with("ab_taub")))
	if l == null:
		return
	var edel := l.id in ["ab_erz_kristall", "ab_erz_strahl"]
	var erz := l.id.begins_with("ab_erz_") or l.id == "mk_erz"
	l.set_meta("sortiert", true)
	if erz:
		l.value = roundi(l.value * 1.25)
		l.title += ", sortiert"
	else:
		l.value = 0
	x.d.klappe = 0.5 if edel else (0.0 if erz else -0.5)
	l.global_position = x.l.global_transform * Vector3(0.5 if edel else (0.0 if erz else -0.5), -0.1, -0.75 - l.size * 0.5) # Kristall, Eisen, Stein: so steht es an den Schaechten
	l.linear_velocity = x.l.global_basis * Vector3(0, 0, -0.5)
	l.reset_physics_interpolation()
	_sagen(l.title if erz else "Taubes Gestein aussortiert")


# --- Luft -----------------------------------------------------------------------------------------------------

func _luft(x: Ding, dt: float, weit: float) -> void:
	for t in Feuer.bei(level).tropfen:
		if t.p.distance_to(x.ort) < weit:
			t.luft = minf(1.0, t.luft + dt * 0.3)


func _co2filter(x: Ding, dt: float) -> void:
	x.feld.strength = 0.45 if x.g.laeuft else 0.0
	if not x.g.laeuft:
		return
	_luft(x, dt, 6.0) # ohne Abgas erstickt auch keine Flamme
	x.d.rest = float(x.d.rest) - dt
	for l in Loot.all: # Kleinteile bleiben am Gitter haengen
		if not l.freeze and l.kg < 1.5 and l != level.player.held and l.global_position.distance_to(x.l.global_transform * Vector3(0, 0.3, -0.35)) < 0.45:
			l.linear_velocity *= 1.0 - minf(1.0, dt * 5.0)
	if float(x.d.rest) <= 0.0:
		x.d.rest = 240.0
		var f: Steckfach = x.g.faecher[0]
		var l := f.drin
		f.freigeben()
		if l:
			l.share = 0.6
			l.value = 2
			l.title = "Verbrauchte CO2-Patrone"
			l.linear_velocity = -x.l.global_basis.z * 0.4
		_sagen("CO2-Filter: Die Patrone ist verbraucht")
		werk.neu_rechnen()


func _sauerstofferzeuger(x: Ding, dt: float) -> void:
	x.schild.text = "WASSER %.1f KG" % float(x.d.wasser)
	if not x.g.laeuft:
		return
	if _t % 10 == 0:
		var eis := _nah(x, Vector3(0, 0.8, -0.2), FASST, func(l: Loot) -> bool: return l.id in ["mk_eiskern", "ab_erz_eis"])
		if eis and float(x.d.wasser) < 20.0:
			x.d.wasser = float(x.d.wasser) + eis.kg * 0.5
			_schlucken(eis, x.l.global_transform * Vector3(0, 0.7, 0))
	if float(x.d.wasser) <= 0.0:
		return
	var fl := _nah(x, Vector3(0, -0.1, -0.6), 0.9, func(l: Loot) -> bool: return l.id == "o2_flasche" and l.share > 0.95 and float(l.get_meta("o2", 0.0)) < 1.0)
	if fl:
		fl.linear_velocity *= 1.0 - minf(1.0, dt * 4.0)
		fl.angular_velocity *= 1.0 - minf(1.0, dt * 4.0)
		var f := minf(1.0, float(fl.get_meta("o2", 0.0)) + dt / 20.0)
		x.d.wasser = maxf(0.0, float(x.d.wasser) - dt / 20.0 * 0.6)
		fl.set_meta("o2", f)
		x.schild.text = "FÜLLT %d %%" % roundi(f * 100.0)
		if f >= 1.0:
			fl.set_meta("voll", true)
			fl.set_meta("bar", 200.0)
			fl.kg = 15.0
			fl.mass = 15.0
			fl.value = 120
			fl.info = "200 bar"
			_sagen("Sauerstoffflasche voll")
	else:
		x.d.wasser = maxf(0.0, float(x.d.wasser) - dt * 0.002)
		_luft(x, dt, 5.0) # was keiner auffaengt, naehrt die Flammen


func _loeschanlage(x: Ding, dt: float) -> void:
	if float(x.d.zeit) > 0.0:
		x.d.zeit = float(x.d.zeit) - dt
		_loeschen(x)
		return
	if _t % 12 != 0 or int(x.d.stoesse) <= 0:
		return
	var los := _stufe(x, "Auslösung") == 2
	if _stufe(x, "Auslösung") == 1:
		los = Feuer.bei(level).tropfen.any(func(t: Feuer.Tropfen) -> bool: return t.brennt and _im_blick(x, t.p)) or werk.lecks.values().any(func(k: Variant) -> bool: return is_instance_valid(k) and (k as Leck).brennt and _im_blick(x, (k as Leck).global_position))
	if not los:
		return
	x.s.werte["Auslösung"] = 1
	x.d.stoesse = int(x.d.stoesse) - 1
	x.d.zeit = 2.5
	_sagen("Löschanlage löst aus, noch %d Stöße" % int(x.d.stoesse))
	for k in 3:
		var p := Fx.me._make(60, 1.6, Color(0.86, 0.92, 0.95), 0.16, 4.5, 0.9)
		Fx.belichtet(p, 0.3)
		p.get_parent().remove_child(p)
		x.l.add_child(p)
		p.explosiveness = 0.0
		p.transform = Transform3D(Basis(Vector3.RIGHT, PI), Vector3((k - 1) * 0.36, -0.3, -0.1))
		(p.process_material as ParticleProcessMaterial).spread = 38.0
		p.one_shot = false
		p.emitting = true
		p.create_tween().tween_callback(func() -> void: p.emitting = false).set_delay(2.4)
		get_tree().create_timer(4.5).timeout.connect(p.queue_free)


func _im_blick(x: Ding, p: Vector3) -> bool:
	if p.distance_to(x.ort) > 6.0:
		return false
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(x.ort, p, Player.LAYER_WORLD, [x.l.get_rid()]))
	return h.is_empty() or (h.position as Vector3).distance_to(p) < 0.5


func _loeschen(x: Ding) -> void:
	for t in Feuer.bei(level).tropfen:
		if t.brennt and _im_blick(x, t.p):
			t.brennt = false
			t.luft = 0.0
	for k: Variant in werk.lecks.values():
		if is_instance_valid(k) and (k as Leck).brennt and _im_blick(x, (k as Leck).global_position):
			(k as Leck).loeschen()
	for l in Loot.all: # der Stoss schiebt Loses weg
		var d := l.global_position - x.ort
		if not l.freeze and l != level.player.held and d.length() < 3.0 and d.dot(x.l.global_basis.y) < 0.0:
			l.apply_central_force(d.normalized() * minf(l.mass, 30.0) * 2.0)


func _zuggeraet(x: Ding, _dt: float) -> void:
	var zug := level.player.pull if level.player and level.player.grip == x.l else 0.0
	if zug > float(x.d.best) + 1.0:
		x.d.best = zug
	x.schild.text = "BESTWERT %d N" % roundi(x.d.best) if _stufe(x, "Anzeige") == 1 else "%d N" % roundi(zug)


# --- Drohne ----------------------------------------------------------------------------------------------------

func _drohnentext(x: Ding) -> String:
	if not _drohnen.has(x.name):
		return "Die Drohne fehlt"
	return {"parkt": "Die Drohne wartet", "hin": "Die Drohne ist unterwegs", "flickt": "Die Drohne flickt", "heim": "Die Drohne kommt zurück"}[_drohnen[x.name].tut]


func _drohnenbucht(x: Ding, _dt: float) -> void:
	x.schild.text = "SPULEN %d" % int(x.d.spulen)
	if not _drohnen.has(x.name) and not x.d.has("hatte"):
		x.d["hatte"] = 1
		var l := loses("nm_flickdrohne")
		l.transform = x.l.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, -0.1))
		level.add_child(l)
		l.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		l.freeze = true
		_drohnen[x.name] = {"l": l, "weg": PackedVector3Array(), "k": 0, "tut": "parkt", "zeit": 0.0, "ziel": []}
	if _t % 30 != 0:
		return
	if int(x.d.spulen) < 6:
		var sp := _nah(x, Vector3(0, 0, -0.5), 1.0, func(l: Loot) -> bool: return l.id == "r_drahtspule")
		if sp:
			x.d.spulen = int(x.d.spulen) + 1
			_schlucken(sp, x.ort)
	if not _drohnen.has(x.name):
		var neu := _nah(x, Vector3(0, 0, -0.5), 1.0, func(l: Loot) -> bool: return l.id == "nm_flickdrohne" and l.share > 0.9)
		if neu:
			neu.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			neu.freeze = true
			_drohnen[x.name] = {"l": neu, "weg": PackedVector3Array([x.ort]), "k": 0, "tut": "heim", "zeit": 0.0, "ziel": []}
		return
	var q: Dictionary = _drohnen[x.name]
	if q.tut != "parkt" or not x.g.laeuft or _stufe(x, "Auftrag") == 0 or int(x.d.spulen) <= 0:
		return
	var best := []
	var bw := PackedVector3Array()
	var bl := INF
	for s in werk.straenge:
		if s.medium != "strom" and s.medium != "daten":
			continue
		for k: int in s.bruch:
			var at: Vector3 = (s.wege[k][0] + s.wege[k][1]) * 0.5
			var weg := pfad(x.ort, at)
			var lang := 0.0
			for i in weg.size() - 1:
				lang += weg[i].distance_to(weg[i + 1])
			if weg.size() and lang < bl and lang < 120.0:
				bl = lang
				bw = weg
				best = [s, k, at]
	if best.size():
		x.d.spulen = int(x.d.spulen) - 1
		q.merge({"weg": bw, "k": 0, "tut": "hin", "ziel": best}, true)
		_sagen("Flickdrohne startet, %d m Weg" % roundi(bl))


## Weg durch die offenen Raeume, von Durchgang zu Durchgang. Leer: kein Weg.
func pfad(von: Vector3, nach: Vector3) -> PackedVector3Array:
	var a := level.sight.room_at(von, 0.3)
	var b := level.sight.room_at(nach, 0.4)
	var her := {a: ""}
	var todo := [a]
	while todo.size() and not her.has(b):
		var r: String = todo.pop_front()
		for n: String in level.sight.links.get(r, []):
			if n != "" and not her.has(n) and not (n.begins_with("zw") and n != b):
				her[n] = r
				todo.push_back(n)
	if a == "" or b == "" or not her.has(b):
		return PackedVector3Array()
	var weg := PackedVector3Array([nach])
	var r := b
	while r != a:
		var kisten := []
		for n: String in [r, her[r]]:
			for c in level.cells:
				if c.name == n:
					kisten.push_back(c.box)
		weg.insert(0, (kisten[0] as AABB).grow(0.02).intersection(kisten[1]).get_center())
		r = her[r]
	weg.insert(0, von)
	return weg


func _drohnen_fliegen(dt: float) -> void:
	for n: String in _drohnen.keys():
		var q: Dictionary = _drohnen[n]
		var x: Ding = null
		for y in dinge:
			if y.name == n:
				x = y
		if not is_instance_valid(q.l) or q.l.is_queued_for_deletion() or q.l.share < 0.9 or x == null or q.l == level.player.held:
			if is_instance_valid(q.l) and q.l.freeze and q.l != level.player.held:
				q.l.freeze = false
			_drohnen.erase(n)
			if x:
				_sagen("Flickdrohne verloren")
			continue
		var l: Loot = q.l
		match q.tut:
			"parkt":
				l.global_transform = x.l.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, -0.1))
			"hin", "heim":
				var ziel: Vector3 = q.weg[q.k]
				var letzt: bool = q.k == (q.weg as PackedVector3Array).size() - 1
				if letzt and q.tut == "hin": # haelt vor der Bruchstelle
					ziel += (l.global_position - ziel).limit_length(0.45)
				var d := ziel - l.global_position
				if d.length() > 0.02:
					var schau := Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.RIGHT)
					l.global_basis = l.global_basis.orthonormalized().slerp(schau, minf(1.0, dt * 4.0))
				l.global_position = l.global_position.move_toward(ziel, dt * 2.2)
				if l.global_position.distance_to(ziel) < 0.03:
					if not letzt:
						q.k += 1
					elif q.tut == "hin":
						q.tut = "flickt"
						q.zeit = 3.0
					else:
						q.tut = "parkt"
			"flickt":
				q.zeit -= dt
				if _t % 12 == 0:
					Fx.sparks(q.ziel[2], l.global_position - (q.ziel[2] as Vector3))
				if q.zeit <= 0.0:
					if (q.ziel[0] as Netz.Strang).bruch.has(q.ziel[1]):
						werk.flicken(q.ziel)
						_flicken_gleich()
						werk.neu_rechnen()
					var heim := pfad(l.global_position, x.ort)
					q.merge({"weg": heim if heim.size() else PackedVector3Array([x.ort]), "k": 0, "tut": "heim"}, true)

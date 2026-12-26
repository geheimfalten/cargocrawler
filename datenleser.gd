extends Node3D
## Datenmodule: lose Steckkassetten mit Notizen zum Unterschlupf und zum Werkzeug. Inhalt in data/datenmodule.json.
## Man findet sie an vielen Orten, traegt sie in der Pfote oder im Rucksack zum Modulleser in der Werkstatt des Unterschlupfs und
## laesst sie davor los (oder drueckt B). Eingesetzt sind sie lesbar (katalog.gd, Gruppe Datenmodule) und wirken dauerhaft.
## Was steckt, steht in Ausruestung.hat und reist und speichert damit wie jede Aufruestung.
## Verloren geht keines: Was weder steckt noch mitgetragen wird, liegt beim naechsten Besuch wieder an seinem Platz.

const DATEI := "res://data/datenmodule.json"
const AN := Hideout.AT + Vector3(-0.15, 0.25, 3.39)  ## Mitte des Lesers, die Rueckseite liegt an der Wand
const SPALTE := [-0.275, -0.085]
const ZEILE := [0.165, 0.055, -0.055, -0.165]
const STECKT := -0.07                ## Mitte eines Moduls, das 5 cm herausschaut
const NAH := 1.3                    ## m, so nah muss das Modul zum Einsetzen sein

static var _alle: Array = []

var haupt: Node
var katalog: CanvasLayer
var node: Node3D                     ## der Leser, null: hier ist keiner
var geraet: Netz.Geraet
var _bild := {}                      ## Modul -> Netz im Schacht
var _lampe := {}
var _tick := 0
var _wartet: Array[String] = []      ## noch aus dem Rucksack einzusetzen
var _pause := 0.0


static func alle() -> Array:
	if _alle.is_empty():
		_alle = JSON.parse_string(FileAccess.get_file_as_string(DATEI)).module
	return _alle


static func eintrag(id: String) -> Dictionary:
	for d: Dictionary in alle():
		if d.id == id:
			return d
	return {}


static func steckt(id: String) -> bool:
	return Ausruestung.hat.has(id)


func _ready() -> void:
	var level: Level = haupt.level
	(haupt.p as Player).released.connect(_losgelassen)
	if not level.rooms.has("b_raum") or not level.has_mesh("dm_leser"):
		return
	node = level.stueck("dm_leser", Transform3D(Basis.IDENTITY, AN), Vector3.ONE, "b_raum")
	level.sight.add(node, "b_raum")
	level.cutter._register(node, node.get_child(node.get_child_count() - 1))
	geraet = Netz.Geraet.new() # haengt an der alten Batterie der Werkstatt, nicht am Bordnetz
	geraet.titel = "Modulleser"
	geraet.pult = "archiv"
	geraet.laeuft = true
	level.pulte.push_back({"node": node, "geraet": geraet})
	for k in alle().size():
		var id: String = alle()[k].id
		var b := MeshInstance3D.new()
		b.mesh = load("res://assets/meshes/%s.res" % id)
		b.material_override = Look.variant(1.0)
		b.position = _schacht(k)
		b.visibility_range_end = 20.0
		add_child(b)
		_bild[id] = b
		var l := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(0.011, 0.011, 0.006)
		l.mesh = q
		l.position = AN + Vector3(SPALTE[k / 4] + 0.082, ZEILE[k % 4], -0.101)
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.visibility_range_end = 20.0
		add_child(l)
		_lampe[id] = l
	_anzeigen()
	_licht()


func _schacht(k: int) -> Vector3:
	return AN + Vector3(SPALTE[k / 4], ZEILE[k % 4], STECKT)


func _anzeigen() -> void:
	var ganz := Netz.heil(node)
	for id: String in _bild:
		(_bild[id] as Node3D).visible = ganz and steckt(id)
		(_lampe[id] as Node3D).visible = ganz
		(_lampe[id] as MeshInstance3D).material_override = Look.glow(Color("6dff9a") if steckt(id) else Color("ff8a3c"), 2.6 if steckt(id) else 0.35)


func _physics_process(dt: float) -> void:
	_tick += 1
	if _tick == 20: # der Rucksack ist jetzt ausgepackt
		_auslegen()
	if _tick % 15 == 0: # das Bergenetz soll sie nicht fuer 0 Cr schlucken
		for l in Loot.all:
			if l.id.begins_with("dm_") and not l.has_meta("sold"):
				l.set_meta("sold", true)
	if node and _tick % 30 == 0 and not Netz.heil(node):
		_anzeigen()
		node = null
	_pause -= dt
	if _wartet.size() and _pause <= 0.0:
		_pause = 0.6
		var l: Loot = haupt.rucksack.entnehmen(_wartet.pop_front(), haupt.p.chest.global_transform * Vector3(0, -0.05, -0.45)) if node else null
		if l:
			einsetzen(l)


## Module dieses Orts, die weder stecken noch mitgetragen werden
func _auslegen() -> void:
	var level: Level = haupt.level
	var da := {}
	for l in Loot.all:
		da[l.id] = true
	for q: Dictionary in haupt.rucksack.inhalt:
		for l: Loot in q.teile:
			da[l.id] = true
	for d: Dictionary in alle():
		if d.ort != haupt.ort or steckt(d.id) or da.has(d.id) or not level.rooms.has(d.raum) or not level.has_mesh(d.id):
			continue
		var b := (level.rooms[d.raum] as AABB).grow(-0.4)
		var l := Loot.make(d.id, d.titel, 0.3, 0)
		l.position = b.position + b.size * Vector3(d.anteil[0], d.anteil[1], d.anteil[2])
		l.rotation = Vector3(0.4, float(d.anteil[0]) * TAU, 0.3)
		l.angular_velocity = Vector3(0.06, 0.14, 0.04)
		level.add_child(l)


# --- Einsetzen ---------------------------------------------------------------------------------------------

## Haelt die Pfote gerade ein Modul vor den Leser?
func bereit() -> bool:
	var l := haupt.p.held as Loot if is_instance_valid(haupt.p.held) else null
	return node != null and l != null and _passt(l)


func _passt(l: Loot) -> bool:
	return not l.piece and l.share > 0.75 and not eintrag(l.id).is_empty() and not steckt(l.id) and l.global_position.distance_to(AN) < NAH


func _losgelassen(b: RigidBody3D) -> void:
	if node and b is Loot and _passt(b):
		einsetzen(b)


## Taste B am Leser: erst was im Rucksack steckt, sonst lesen.
func bedienen() -> void:
	if _wartet.size():
		return
	for q: Dictionary in haupt.rucksack.inhalt:
		for l: Loot in q.teile:
			if not eintrag(l.id).is_empty() and not steckt(l.id) and not l.piece:
				_wartet.push_back(l.id)
	if _wartet.size():
		return
	for d: Dictionary in alle():
		if steckt(d.id):
			katalog.auf(katalog.nummer(d.id))
			return
	haupt.hud.say("Alle Schächte sind leer. Halte ein Datenmodul davor und lass es los.", 5.0)


func einsetzen(l: Loot) -> void:
	var d := eintrag(l.id)
	var k := alle().find(d)
	Ausruestung.hat[l.id] = true
	Loot.all.erase(l)
	if haupt.hud.target == l:
		haupt.hud.target = null
	if haupt._marked == l:
		haupt._mark(l, false)
		haupt._marked = null
	l.collision_layer = 0
	l.collision_mask = 0
	l.freeze = true
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var hin := Transform3D(Basis.IDENTITY, _schacht(k) + Vector3(0, 0, -0.17))
	var tw := l.create_tween()
	tw.tween_property(l, "global_transform", hin, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(l, "global_position", _schacht(k), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		l.queue_free()
		_anzeigen())
	katalog.datenmodul(l.id)
	haupt.hud.say("%s eingesetzt. %s B: lesen" % [d.titel, d.wirkt], 8.0)
	if l.id == "dm_licht":
		_licht()


## Lampenplan: Die drei wackligen Klemmen sind nachgezogen, alle Lampen im Unterschlupf leuchten heller.
func _licht() -> void:
	if not steckt("dm_licht"):
		return
	var level: Level = haupt.level
	for n in level.get_children():
		var o := n as OmniLight3D
		if o == null or o.has_meta("plan") or o.position.distance_to(Hideout.AT) > 42.0:
			continue
		o.set_meta("plan", true)
		var e: float = o.get_meta("e", o.light_energy) * 1.35
		o.set_meta("e", e)
		o.light_energy = e
		level.flicker.erase(o)

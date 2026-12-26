extends Node3D
## Schneidpruefstand an der Rueckwand des Hangars im Wrack: sechs Stationen, jede fuer eine Art zu schneiden, von rechts nach
## links (Blick zur Rueckwand, +Z: rechts ist -X). Hinter der dritten steht die Sprengkiste, ohne sie fehlen Ladungen, Minen und Blasterzellen fuer den Rest.
## Nichts ist verboten: Wer eine Station anders loest, bekommt eine gelbe statt einer gruenen Lampe.
## Der Stand steht bei jedem Besuch wieder heil da, seine Teile sind nichts wert. sprengzeug.gd legt ihn an.

const FUELLUNG := {"ladung": 3, "mine": 3, "zelle": 20} ## so weit fuellt die Kiste auf
const LOHN := 150
const VORN := Vector3(0, 1.6, 7.25) ## rechts davon bleibt die Wartungsluke frei (x bis -5,25), links unten das Bergenetz
## Modell, Titel, x, Ecken der Halter, gedachte Schnittarten, Aufgabe
const STATIONEN := [
	["sp_platte", "Prüfplatte", -4.5, [[-0.56, 0.56], [0.56, 0.56], [-0.56, -0.56], [0.56, -0.56]], [CutTool.FREE], "1 FREI", "Halter an den Ecken durchtrennen"],
	["sp_stange", "Prüfstange", -3.08, [[-0.6, 0.0], [0.6, 0.0]], [CutTool.SWORD], "2 SCHWERT", "Stange in einem Hieb teilen"],
	["sp_platte", "Prüfplatte", -1.66, [[-0.56, 0.56], [0.56, 0.56], [-0.56, -0.56], [0.56, -0.56]], [CutTool.RECT, CutTool.CIRCLE], "3 RECHTECK, 4 KREIS", "Tiefe 0,3 m. Dahinter steht die Kiste"],
	["sp_panzer", "Panzerplatte", -0.24, [[-0.56, 0.56], [0.56, 0.56], [-0.56, -0.56], [0.56, -0.56]], [CutTool.LADUNG], "5 LADUNG", "Setzen, zurück, J"],
	["sp_platte", "Prüfplatte", 1.18, [[-0.56, 0.56], [0.56, 0.56], [-0.56, -0.56], [0.56, -0.56]], [CutTool.MINE], "6 MINE", "Setzen, in Deckung, J"],
	["sp_scheibe", "Zielscheibe", 2.6, [[-0.38, 0.0], [0.38, 0.0]], [CutTool.BLASTER], "7 BLASTER", "Aus der Ferne treffen"]]

var tool: CutTool
var fertig := 0
var _ziele: Array = []        ## [Teil, Station, Lampe, erledigt]
var _kiste: Loot
var _takt := 0
var _begruesst := false


static func passt(l: Level) -> bool:
	return not l is Werft and l.rooms.has("hangar") and l.has_mesh("sp_gestell") and l.has_mesh("sp_kiste")


func _ready() -> void:
	set_meta("buendel", true)
	var lv := tool.cutter.level
	for q: Array in STATIONEN:
		var at := VORN + Vector3(q[2], 0, 0)
		var mi := MeshInstance3D.new()
		mi.mesh = load("res://assets/meshes/sp_gestell.res")
		mi.material_override = Look.variant(1.0)
		var b := lv._solid(mi, Transform3D(Basis.IDENTITY, at))
		b.set_meta("was", "sp_gestell")
		lv.cutter._register(b, mi)
		var ecken := (q[3] as Array).map(func(e: Array) -> Vector3: return Vector3(e[0], e[1], 0.05))
		var l := lv.module(q[0], q[1], 30.0, 0, at - Vector3(0, 0, 0.16 if q[0] == "sp_panzer" else 0.1), Vector3.ZERO, ecken)
		l.set_meta("sold", true)
		var lampe := MeshInstance3D.new()
		var k := SphereMesh.new()
		k.radius = 0.045
		k.height = 0.09
		k.radial_segments = 10
		k.rings = 5
		lampe.mesh = k
		lampe.material_override = Look.glow(Color(0.9, 0.2, 0.12), 1.2)
		lampe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lampe.position = at + Vector3(0, 0.8, 0)
		add_child(lampe)
		_schrift(q[5], at + Vector3(0, 1.03, 0), 0.13)
		_schrift(q[6], at + Vector3(0, 0.91, 0), 0.062)
		_ziele.push_back([l, q, lampe, false])
	_kiste = Loot.make("sp_kiste", "Sprengkiste", 4.0, 0, "Ladungen, Minen und Blasterzellen. Greifen füllt den Vorrat auf.")
	_kiste.position = VORN + Vector3(STATIONEN[2][2], 0, 0.4)
	_kiste.set_meta("sold", true)
	lv.add_child(_kiste)
	tool.p.grabbed.connect(_gegriffen)


func _schrift(t: String, at: Vector3, hoch: float) -> void:
	var n := Label3D.new()
	n.text = t
	n.font_size = 48
	n.pixel_size = hoch / 48.0
	n.outline_size = 6
	n.modulate = Color(1.0, 0.86, 0.5)
	n.double_sided = false
	n.visibility_range_end = 14.0
	n.transform = Transform3D(Basis(Vector3.UP, PI), at)
	add_child(n)


func _gegriffen(it: RigidBody3D) -> void:
	if it == _kiste:
		var hat := Ausruestung.hat
		for k: String in FUELLUNG:
			hat["sz_" + k] = maxi(int(hat.get("sz_" + k, 0)), FUELLUNG[k])
		tool.note = "Vorrat: %d Ladungen, %d Minen, %d Blasterzellen. Tasten 5, 6, 7" % [hat.sz_ladung, hat.sz_mine, hat.sz_zelle]


func _physics_process(_dt: float) -> void:
	_takt += 1
	if _takt % 15 != 0:
		return
	for l: Loot in Loot.all: # Bruchstuecke sind so wertlos wie das Ganze
		if l.id.begins_with("sp_") and not l.has_meta("sold"):
			l.set_meta("sold", true)
	if not _begruesst and tool.p.com.distance_to(VORN + Vector3(-1.0, 0, 0)) < 5.5:
		_begruesst = true
		tool.note = "Schneidprüfstand: sechs Stationen von rechts nach links, die Zahl ist die Taste"
	for z: Array in _ziele:
		if z[3] or not _geschafft(z[0], z[1]):
			continue
		z[3] = true
		fertig += 1
		var gedacht: bool = (z[1][4] as Array).has(tool.zuletzt)
		(z[2] as MeshInstance3D).material_override = Look.glow(Color(0.25, 1.0, 0.45) if gedacht else Color(1.0, 0.75, 0.2), 1.8)
		tool.note = "%d von %d geschafft" % [fertig, _ziele.size()] + ("" if gedacht else ", auf deine Art")
		if fertig == _ziele.size():
			_alle()


## Frei: die Platte ist los. Sonst: es fehlt etwas.
func _geschafft(l: Variant, q: Array) -> bool:
	if not is_instance_valid(l):
		return true
	return not (l as Loot).freeze or (q[4][0] != CutTool.FREE and (l as Loot).share < 0.995)


func _alle() -> void:
	tool.note = "Prüfstand geschafft"
	var haupt := tool.cutter.level.get_parent()
	if not Ausruestung.hat.has("sz_lohn") and haupt.get("hud") is Hud:
		Ausruestung.hat["sz_lohn"] = true
		(haupt.get("hud") as Hud).credits += LOHN
		tool.note += ": +%d Cr" % LOHN

extends Node
## Elektrische Schiebetueren (lx_schiebetuer, lx_st_schiebetuer, alles mit "schiebetuer" im Namen): gleiten zur Seite, wenn der Spieler naeht,
## und schliessen wieder. Laeuft in jedem Level (Level.handgeraete). Im Plan sind sie feste Koerper (StaticBody3D, Meta "was"): offen hat die Tuer keine Kollision.
## Der Strom wird noch nicht geprueft.

const SUCHTAKT := 12
var nahe := 2.3             ## m: so nah muss der Spieler (oder ein Marder-Abstand) sein
const TEMPO := 2.4            ## m/s
const OFFEN_KOLLISION := 0.45 ## ab diesem Anteil ist der Durchgang frei

var level: Level
var _tick := 0
var _tueren: Array[Dictionary] = []   ## {loot, zu: Vector3, breite, offen 0..1, schicht, maske}


func _ready() -> void:
	process_priority = 20


func _suchen() -> void:
	if not is_instance_valid(level):
		return
	for n: Node in level.get_children():
		if not (n is StaticBody3D) or not String(n.get_meta("was", "")).contains("schiebetuer"):
			continue
		var bekannt := false
		for t: Dictionary in _tueren:
			if t.loot == n:
				bekannt = true
				break
		if bekannt:
			continue
		var breite := 1.1
		for c: Node in n.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).mesh:
				breite = (c as MeshInstance3D).mesh.get_aabb().size.x
		var k := n as StaticBody3D
		_tueren.push_back({"loot": k, "zu": k.global_position, "breite": breite, "offen": 0.0, "schicht": k.collision_layer, "maske": k.collision_mask})


func _spieler() -> Vector3:
	if is_instance_valid(level) and is_instance_valid(level.player):
		return level.player.global_position
	return Vector3(1e9, 1e9, 1e9)


func _physics_process(dt: float) -> void:
	_tick += 1
	if _tick % SUCHTAKT == 0:
		_suchen()
	if _tueren.is_empty():
		return
	var p := _spieler()
	for i: int in range(_tueren.size() - 1, -1, -1):
		var t := _tueren[i]
		var l := t.loot as StaticBody3D
		if not is_instance_valid(l) or l.is_queued_for_deletion() or not l.is_inside_tree():
			_tueren.remove_at(i)
			continue
		var mitte: Vector3 = (t.zu as Vector3) + l.global_basis.y * 1.1
		var soll := 1.0 if mitte.distance_to(p) < nahe else 0.0
		var alt: float = t.offen
		var neu := move_toward(alt, soll, dt * TEMPO / maxf(float(t.breite), 0.5))
		if neu == alt:
			continue
		t.offen = neu
		l.global_position = (t.zu as Vector3) + l.global_basis.x * float(t.breite) * 0.98 * neu
		if neu >= OFFEN_KOLLISION and l.collision_layer != 0:
			l.collision_layer = 0
			l.collision_mask = 0
		elif neu < OFFEN_KOLLISION and l.collision_layer == 0:
			l.collision_layer = int(t.schicht)
			l.collision_mask = int(t.maske)

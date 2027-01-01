class_name Steckfach
extends Node3D
## Fach fuer ein steckbares Modul. Ein passendes, heiles Teil rastet ein: davor loslassen, hinhalten oder B.
## Zwei Klemmen halten es. Durchtrennt oder abgerissen ist es wieder lose, und das Geraet dahinter faellt aus.

const NAH := 0.7
const GRIFFNAH := 1.6            ## m, Reichweite fuer B
var level: Level
var id := ""                  ## dieses Modul passt
var drin: Loot
var _leer_seit := 0
var _raus: Loot                ## eben entnommen: erst nach Abstand wieder von selbst


func setzen(l: Loot, sofort := false) -> void:
	drin = l
	if not sofort:
		l.linear_velocity = Vector3.ZERO
		l.angular_velocity = Vector3.ZERO
		l.global_transform = global_transform
		l.reset_physics_interpolation()
	for c: Vector3 in [Vector3(0.27, -0.2, -0.17), Vector3(-0.27, -0.2, -0.17)]:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/halterung.res")
		m.material_override = Look.variant(2.0)
		m.transform = (transform if sofort else global_transform) * Transform3D(Basis.IDENTITY, c)
		level.add_child(m)
		l.mounts.push_back(m)
		level.brackets.push_back({"node": m, "loot": l, "heat": 0.0})
		if level.sight:
			level.sight.add(m, level.sight.room_at(m.global_position, 0.3))
	l.mounts0 = l.mounts.size()
	if not sofort:
		l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		l.freeze = true
		l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
		Fx.sparks(global_position, -global_basis.z)


## Das Gestell ist zerschnitten: was im Fach steckt, kommt frei.
func freigeben() -> bool:
	if drin == null:
		return false
	var l := drin
	drin = null
	if is_instance_valid(l):
		for m in l.mounts.duplicate():
			for q: Dictionary in level.brackets.duplicate():
				if q.node == m:
					level.brackets.erase(q)
			l.unmount(m)
	return true


## true, wenn sich etwas geaendert hat.
func pruefen() -> bool:
	if drin and (not is_instance_valid(drin) or not drin.freeze or drin.share <= 0.75):
		_raus = drin if is_instance_valid(drin) else null
		drin = null
		_leer_seit = Engine.get_physics_frames()
		return true
	if drin or Engine.get_physics_frames() - _leer_seit < 150:
		return false
	if not is_instance_valid(_raus) or _raus.global_position.distance_to(global_position) > 1.3:
		_raus = null
	for l in Loot.all:
		if passt(l, NAH) and l != _raus:
			einstecken(l)
			return true
	return false


func passt(l: Loot, weit: float) -> bool:
	return drin == null and l.id == id and not l.freeze and l.share > 0.75 and l.global_position.distance_to(global_position) < weit


## Aus der Pfote oder frei schwebend
func einstecken(l: Loot) -> void:
	if level.player and level.player.held == l:
		level.player.drop()
	_raus = null
	setzen(l)
	if level.netz:
		level.netz.gemeldet.emit("%s eingerastet" % l.title)

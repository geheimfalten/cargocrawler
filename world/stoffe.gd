extends Node
## Erde (ut_erd...): zerbroeselt nach dem Schnitt zu Staub
## Wasser: world/wasserwerk.gd, hier nur angelegt

const SUCHTAKT := 6
const ERDE_ZEIT := 0.9

var level: Level
var werk: Node                  ## Wasserwerk
var _tick := 0
var _erde: Dictionary = {}      ## Instanz-Id -> Restzeit


func _ready() -> void:
	werk = preload("res://world/wasserwerk.gd").new()
	werk.set("level", level)
	add_child(werk)


func _ganz(l: Loot) -> bool:
	return is_instance_valid(l) and not l.is_queued_for_deletion() and l.is_inside_tree() and l.share >= 0.98 and not l.piece


func _erde_pruefen(l: Loot, dt: float) -> void:
	var k := l.get_instance_id()
	if _ganz(l) and not _erde.has(k):
		return
	if not _erde.has(k):
		_erde[k] = ERDE_ZEIT * (0.6 + float(k % 7) * 0.12)
		Fx.dust(l.global_position, Vector3.UP)
	_erde[k] -= dt * SUCHTAKT
	if _erde[k] <= 0.0:
		Fx.dust(l.global_position, Vector3.UP)
		_erde.erase(k)
		l.queue_free()
	else:
		var s := clampf(_erde[k] / ERDE_ZEIT, 0.15, 1.0)
		if is_instance_valid(l.mesh_i):
			l.mesh_i.scale = Vector3.ONE * s


func _physics_process(dt: float) -> void:
	_tick += 1
	if not is_instance_valid(level) or _tick % SUCHTAKT != 0:
		return
	for l: Loot in Loot.all.duplicate():
		if is_instance_valid(l) and l.id.begins_with("ut_erd") and not l.is_queued_for_deletion() and l.is_inside_tree():
			_erde_pruefen(l, dt)

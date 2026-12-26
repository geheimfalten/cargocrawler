extends Node
## Wer von einem Schiff weit genug wegfliegt, ist wieder im Orbit, dort, wo das Schiff steht. Ersetzt F4 als Rueckweg.

const WARNT := 14.0           ## m neben der Huelle: ab hier steht es in der Anzeige
const WEG := 30.0

var haupt: Node
var _box := AABB()
var _t := 0
var _gesagt := false


func _ready() -> void:
	for c in haupt.level.cells:
		_box = c.box if _box.size == Vector3.ZERO else _box.merge(c.box)


func abstand(p: Vector3) -> float:
	return p.distance_to(p.clamp(_box.position, _box.end))


func _physics_process(_dt: float) -> void:
	_t += 1
	if _t % 10 != 0:
		return
	var d := abstand(haupt.p.com)
	if d < WARNT * 0.7:
		_gesagt = false
	elif d > WEG:
		set_physics_process(false)
		haupt.wechseln("orbit")
	elif d > WARNT and not _gesagt:
		_gesagt = true
		haupt.hud.say("Flieg weiter weg, dann bist du im Orbit", 4.0)

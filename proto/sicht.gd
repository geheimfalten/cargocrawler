extends Sight
## Im Prototyp gibt es keine Raeume: alles gilt als draussen und wird gezeichnet.


func add(_n: Node3D, _r: String) -> void:
	pass


func room_at(_p: Vector3, _grow := 0.0) -> String:
	return ""


func update(_eye: Vector3) -> void:
	where = ""


func update_loot(_t: int) -> void:
	pass

extends Node
## Schlaegt den Takt des Uhrwerks, wenn im Tick alles andere fertig ist.
var feld: Node


func _ready() -> void:
	process_physics_priority = 100


func _physics_process(dt: float) -> void:
	feld.weiter(dt)

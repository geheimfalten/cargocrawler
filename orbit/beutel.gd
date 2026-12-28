extends "res://rucksack.gd"
## Turnbeutel im Orbit: verkauft wird im Bergekorb der Schiffe (orbit.gd), das Bergenetz am Wrack gibt es hier nicht.


func _ins_netz() -> void:
	if haupt.feld.im == "wrack":
		super()

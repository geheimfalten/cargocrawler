extends Level
## Die Anselm Frey im Orbit. koerper und anselm liest world/schnittstand.gd: was in einem anderen Schiff liegt, fehlt hier.

var koerper: Array = []
var anselm: Node3D


## Die drei Schiffe des Wracks fliegen ueber und unter den Ringen.
func _ships() -> void:
	for k in LANES.size():
		var q: Array = LANES[k].duplicate()
		q[2] = q[2] + [Vector3(0, 18, 0), Vector3(0, -8, 0), Vector3(0, 66, 0)][k]
		var s := Ship.make(self, q[0], q)
		add_child(s)
		s.build()
		ships.push_back(s)

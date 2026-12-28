class_name NeubauTragwerk
extends Tragwerk
## Freies Schiff ohne Ankerteil: der groesste zusammenhaengende Rest bleibt stehen, alles davon Getrennte loest sich.
## Im alten Tragwerk hing alles an den Raumkaesten. Hier gab es dafuer ein oder zwei Teile, mit denen das ganze Schiff zerfiel.


func _loesen() -> void:
	_offen = false
	var gross := {}
	for s: Cutter.Solid in level.cutter.fixed:
		if is_instance_valid(s.node):
			gross[s.node.get_instance_id()] = s.box.size.x * s.box.size.y * s.box.size.z
	var gesehen := {}
	var bleibt := {}
	var bv := -1.0
	for start: int in bande:
		if gesehen.has(start):
			continue
		var da := {start: true}
		var todo := [start]
		var v := 0.0
		while todo.size():
			var id: int = todo.pop_back()
			v += float(gross.get(id, 0.0))
			for q: Dictionary in bande.get(id, []):
				for o: Variant in [q.a, q.b]:
					if is_instance_valid(o) and not da.has(o.get_instance_id()):
						da[o.get_instance_id()] = true
						todo.push_back(o.get_instance_id())
		gesehen.merge(da)
		if v > bv:
			bv = v
			bleibt = da
	for id: int in bande.keys():
		if bleibt.has(id):
			continue
		var n := instance_from_id(id) as Node3D
		bande.erase(id)
		if n == null or n.is_queued_for_deletion():
			continue
		for s: Cutter.Solid in level.cutter.fixed.duplicate():
			if s.node == n:
				if s.task >= 0: # wird gerade gerechnet, das Ergebnis meldet sich selbst
					bande[id] = []
				else:
					level.cutter.loosen(s, Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.15)

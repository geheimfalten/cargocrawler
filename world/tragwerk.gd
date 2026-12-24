class_name Tragwerk
extends RefCounted
## Was woran haengt. Jedes Teil des Gerippes ist an Punkten mit anderen Teilen oder mit einem Raumkasten verbunden.
## Regel: Was keinen Weg mehr zu einem Raumkasten hat, loest sich. Ein Schnitt nimmt nur die Verbindungen mit, die am
## abgetrennten Stueck sitzen.

var level: Level
var bande := {}               ## Instanz-Id -> [Verbindung]; Verbindung = {at, a, b}, b == null: Raumkasten
var _offen := false


func tie(a: Node3D, b: Node3D, at: Vector3) -> void:
	var q := {"at": at, "a": a, "b": b}
	for n: Node3D in [a, b]:
		if n:
			if not bande.has(n.get_instance_id()):
				bande[n.get_instance_id()] = []
			bande[n.get_instance_id()].push_back(q)


func kennt(n: Node3D) -> bool:
	return bande.has(n.get_instance_id())


## Welche Stuecke halten noch? Liefert die Zahl der Verbindungen je Stueck und merkt sich, wohin jede gehoert.
func halt(s: Cutter.Solid, n: int) -> PackedInt32Array:
	var held := PackedInt32Array()
	held.resize(n)
	var inv := s.mi.global_transform.affine_inverse()
	for q: Dictionary in bande[s.node.get_instance_id()]:
		var at: Vector3 = inv * (q.at as Vector3)
		var bd := INF
		var bi := 0
		for i in s.g.p.size():
			var e := at.distance_squared_to(s.g.p[i])
			if e < bd:
				bd = e
				bi = s.comp[i]
		q["stueck"] = bi
		held[bi] += 1
	return held


## Nach dem Zerteilen: Verbindungen auf die neuen Teile umhaengen. neu: Stueck -> Knoten, fehlende sind frei.
func umhaengen(alt: Node3D, neu: Dictionary) -> void:
	var id := alt.get_instance_id()
	var alte: Array = bande.get(id, [])
	bande.erase(id)
	for q: Dictionary in alte:
		var n: Node3D = neu.get(q.stueck)
		if n == null:
			_weg(q, alt)
			continue
		if q.a == alt:
			q.a = n
		else:
			q.b = n
		if not bande.has(n.get_instance_id()):
			bande[n.get_instance_id()] = []
		bande[n.get_instance_id()].push_back(q)
	pruefen()


## Teil ganz verschwunden oder abgerissen.
func weg(n: Node3D) -> void:
	var id := n.get_instance_id()
	var alte: Array = bande.get(id, [])
	bande.erase(id)
	for q: Dictionary in alte:
		_weg(q, n)
	pruefen()


func _weg(q: Dictionary, n: Node3D) -> void:
	var o: Variant = q.b if is_same(q.a, n) else q.a
	if is_instance_valid(o) and bande.has(o.get_instance_id()):
		bande[o.get_instance_id()].erase(q)


func pruefen() -> void:
	if not _offen:
		_offen = true
		_loesen.call_deferred()


## Von den Raumkaesten aus alles abgehen. Was dabei nicht erreicht wird, haengt nirgends mehr.
func _loesen() -> void:
	_offen = false
	var da := {}
	var todo := []
	for id: int in bande:
		for q: Dictionary in bande[id]:
			if q.b == null and not da.has(id):
				da[id] = true
				todo.push_back(id)
	while todo.size():
		for q: Dictionary in bande[todo.pop_back()]:
			for o: Variant in [q.a, q.b]:
				if is_instance_valid(o) and not da.has(o.get_instance_id()):
					da[o.get_instance_id()] = true
					todo.push_back(o.get_instance_id())
	for id: int in bande.keys():
		if da.has(id):
			continue
		var n := instance_from_id(id) as Node3D
		bande.erase(id)
		if n == null or n.is_queued_for_deletion():
			continue
		for s in level.cutter.fixed.duplicate():
			if s.node == n:
				if s.task >= 0: # wird gerade gerechnet, das Ergebnis meldet sich selbst
					bande[id] = []
				else:
					level.cutter.loosen(s, Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.15)

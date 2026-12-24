class_name Sight
extends Node
## Zeichnet nur, was vom aktuellen Raum aus sichtbar sein kann. Raeume sind ueber ihre Oeffnungen verbunden.

const HOPS := 4
var level: Level
var links := {}        ## Raum -> Nachbarn
var things := {}       ## Raum -> Knoten ("" = draussen)
var sun: DirectionalLight3D
var where := "?"
var _dist := {}
var panes: Array[String] = []   ## Fensterzellen: Blick nach draussen, ohne dass Raeume dahinter mitgezeichnet werden
var _near := false
var by_layer := false     ## Browser: Sonne nur auf Ebene 2


func setup(l: Level) -> void:
	level = l
	for a in l.cells:
		links[a.name] = []
		for b in l.cells:
			if a != b and a.box.grow(0.02).intersects(b.box):
				links[a.name].push_back(b.name)
	links[""] = []
	join("", "tor")
	join("", "leck")
	if links.has("b_stollen"):
		join("", "b_stollen")
	for c in l.cells:
		if c.name.begins_with("b_f_"):
			panes.push_back(c.name)
	_measure()
	for n in l.get_children():
		if n is Loot or n is ReflectionProbe or n is Forces or n is DirectionalLight3D or not n is Node3D:
			continue
		var r := ""
		if n is StaticBody3D and level.rooms.has(String(n.name)):
			r = n.name
		elif not n.has_meta("draussen"):
			var at: Vector3 = (n as Cable).pts[(n as Cable).pts.size() / 2] if n is Cable else (n as Node3D).position
			if n is Node3D and n.has_meta("mitte"):
				at = n.get_meta("mitte")
			r = room_at(at, 0.45)
		if not things.has(r):
			things[r] = []
		things[r].push_back(n)


func join(a: String, b: String) -> void:
	if a != b and not links[a].has(b):
		links[a].push_back(b)
		links[b].push_back(a)


func _measure() -> void:
	for k: String in links:
		_dist[k] = _bfs(k)


## Ein Loch in der Wand: ab jetzt sieht man hindurch.
func opened(a: String, b: String) -> void:
	join(a, b)
	_measure()
	where = "?"


func add(n: Node3D, r: String) -> void:
	if not things.has(r):
		things[r] = []
	things[r].push_back(n)
	if by_layer:
		layer(n, r == "")


func _bfs(from: String) -> Dictionary:
	var d := {from: 0}
	var q := [from]
	while not q.is_empty():
		var a: String = q.pop_front()
		for b: String in links[a]:
			if not d.has(b):
				d[b] = d[a] + 1
				q.push_back(b)
	return d


func room_at(p: Vector3, grow := 0.0) -> String:
	for c in level.cells:
		if c.box.has_point(p):
			return c.name
	if grow > 0.0:
		for c in level.cells:
			if c.box.grow(grow).has_point(p):
				return c.name
	return ""


func outside_seen(r: String) -> bool:
	return r == "" or _dist[r].get("", 99) <= 3 or panes.any(func(q: String) -> bool: return _dist[r].get(q, 99) <= 1)


func room_seen(r: String, from: String) -> bool:
	if r == "":
		return outside_seen(from)
	if from == "" and _near and r.begins_with("b_"):
		return true
	return _dist[from].get(r, 99) <= HOPS


func update(eye: Vector3) -> void:
	var r := room_at(eye, 0.2)
	var n := r == "" and Hideout.TRACT.grow(35.0).has_point(eye - Hideout.AT)
	if r != where or n != _near:
		_near = n
		where = r
		for k: String in things:
			var on := room_seen(k, r)
			for x in things[k]: # ohne Typ: zerschnittene Kabel koennen schon geloescht sein
				if is_instance_valid(x):
					x.visible = on
		if sun:
			sun.visible = outside_seen(r)


static func layer(n: Node, out: bool) -> void:
	if n is VisualInstance3D and not n is Light3D:
		(n as VisualInstance3D).layers = 3 if out else 1
	for c in n.get_children():
		layer(c, out)


func sort_layers() -> void:
	for k: String in things:
		for n in things[k]:
			if is_instance_valid(n):
				layer(n, k == "" and not (n is StaticBody3D and level.rooms.has(String(n.name))))


## Loses wandert zwischen Raeumen, deshalb laufend pruefen (ein Teil pro Bild).
func update_loot(tick: int) -> void:
	var a := Loot.all
	for i in range(tick % 6, a.size(), 6):
		var r := room_at(a[i].global_position, 0.3)
		a[i].visible = room_seen(r, where)
		if by_layer:
			a[i].mesh_i.layers = 3 if r == "" else 1

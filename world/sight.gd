class_name Sight
extends Node
## Zeichnet nur, was vom aktuellen Raum aus sichtbar sein kann. Raeume sind ueber ihre Oeffnungen verbunden.
## Fuer den Blick nach draussen zaehlt nicht der Raum, sondern die Sichtlinie: von der Kamera durch Tueren, Fenster und Schnittloecher.

const HOPS := 4
var level: Level
var links := {}        ## Raum -> Nachbarn
var gates := {}        ## Raum -> [[Nachbar, vier Eckpunkte der Oeffnung]], "" = draussen
var things := {}       ## Raum -> Knoten ("" = draussen, "#sonne" = Schattenflaechen)
var sun: DirectionalLight3D
var where := "?"
var out := true        ## draussen ist zu sehen
var lit := true        ## Sonne kann in einen sichtbaren Raum fallen
var offen := false     ## Schiff ohne geschlossene Huelle: das Gerippe ist auch von draussen zu sehen
var deckel := {}       ## Luke -> Deckel: solange er heil ist, sieht man nicht hindurch
var _dist := {}
var _near := false
var _eye := Vector3.INF
var _reach := {}       ## Raeume mit Sichtlinie
var _dark := 0
var _steps := 0


func setup(l: Level) -> void:
	level = l
	for a in l.cells:
		links[a.name] = []
		gates[a.name] = []
	links[""] = []
	gates[""] = []
	for a in l.cells:
		for b in l.cells:
			if (a.frei or b.frei) and not (a.name.begins_with("wl_") or b.name.begins_with("wl_")):
				continue
			if a != b and a.box.grow(0.02).intersects(b.box):
				links[a.name].push_back(b.name)
				gates[a.name].push_back([b.name, _gap(a.box.grow(0.02).intersection(b.box))])
		if a.open_face != Vector3.ZERO and not a.name.begins_with("wl_"):
			var ax := a.open_face.abs().max_axis_index()
			var f := a.box
			f.position[ax] = a.box.end[ax] if a.open_face[ax] > 0.0 else a.box.position[ax]
			f.size[ax] = 0.0
			gates[a.name].push_back(["", _gap(f)])
			if not a.name.begins_with("b_f_"): # durch Fenster sieht man hinaus, zeichnet aber nicht alles dahinter mit
				join("", a.name)
	_measure()
	for n in l.get_children():
		if n is Ship or n.has_meta("fernbild") or n is OccluderInstance3D: # schalten sich selbst oder gelten immer
			continue
		if n is Loot or n is ReflectionProbe or n is Forces or n is DirectionalLight3D or not n is Node3D:
			continue
		var r := ""
		if n.has_meta("sonne"):
			r = "#sonne"
		elif n.has_meta("raum"):
			r = n.get_meta("raum")
		elif n is StaticBody3D and level.rooms.has(String(n.name)):
			r = n.name
		elif not n.has_meta("draussen"):
			var at: Vector3 = (n as Cable).pts[(n as Cable).pts.size() / 2] if n is Cable else (n as Node3D).position
			if n is Node3D and n.has_meta("mitte"):
				at = n.get_meta("mitte")
			r = room_at(at, 0.45)
		if not things.has(r):
			things[r] = []
		things[r].push_back(n)


## Vier Ecken einer Oeffnung aus der flachen Schnittmenge zweier Raeume.
static func _gap(b: AABB) -> PackedVector3Array:
	var a := b.get_shortest_axis_index()
	var u := (a + 1) % 3
	var v := (a + 2) % 3
	var out_ := PackedVector3Array()
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var p := b.get_center()
		p[u] = b.position[u] + b.size[u] * q.x
		p[v] = b.position[v] + b.size[v] * q.y
		out_.push_back(p)
	return out_


func join(a: String, b: String) -> void:
	if a != b and not links[a].has(b):
		links[a].push_back(b)
		links[b].push_back(a)


func _measure() -> void:
	for k: String in links:
		_dist[k] = _bfs(k)


## Ein Loch in der Wand: ab jetzt sieht man hindurch.
func opened(a: String, b: String, gap := PackedVector3Array()) -> void:
	if gap.size() == 4:
		gates[a].push_back([b, gap])
		gates[b].push_back([a, gap])
	join(a, b)
	_measure()
	where = "?"
	_eye = Vector3.INF


func add(n: Node3D, r: String) -> void:
	if not things.has(r):
		things[r] = []
	things[r].push_back(n)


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
	var nah := ""
	for c in level.cells:
		var b := c.box
		if b.has_point(p):
			if c.rumpf == null or c.rumpf.drin(p):
				return c.name
		elif grow > 0.0 and nah == "" and c.rumpf == null and b.grow(grow).has_point(p):
			nah = c.name
	return nah


## Sichtkegel durch die Oeffnungen verfolgen. cone: Ebenen durch das Auge.
func _follow(r: String, from: String, cone: Array[Plane], depth: int) -> void:
	_reach[r] = true
	_steps += 1
	if r == "" or depth > 8 or _steps > 400:
		return
	for g: Array in gates[r]:
		if g[0] == from and depth > 0:
			continue
		if deckel.has(g[0]) and Netz.heil(deckel[g[0]]):
			continue
		var p: PackedVector3Array = g[1]
		var mid := (p[0] + p[2]) * 0.5
		var n := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
		if absf(n.dot(_eye - mid)) < 0.35 and _eye.distance_to(mid) < p[0].distance_to(p[2]) * 0.5 + 0.35: # Auge steht in der Oeffnung
			_follow(g[0], r, cone, depth + 1)
			continue
		for q in cone:
			p = Geometry3D.clip_polygon(p, q)
			if p.size() < 3:
				break
		if p.size() < 3:
			continue
		mid = Vector3.ZERO
		for q in p:
			mid += q
		mid /= p.size()
		var next: Array[Plane] = []
		for i in p.size():
			var m := (p[i] - _eye).cross(p[(i + 1) % p.size()] - _eye)
			if m.length_squared() < 1e-9:
				continue
			m = m.normalized()
			if m.dot(mid - _eye) > 0.0: # clip_polygon behaelt, was hinter der Ebene liegt
				m = -m
			next.push_back(Plane(m, m.dot(_eye) + 0.02))
		_follow(g[0], r, next, depth + 1)


## Hat ein sichtbarer Raum selbst ein Fenster?
func _sunny() -> bool:
	for k: String in _reach:
		for g: Array in gates[k]:
			if g[0] == "":
				return true
	return _reach.has("")


func _look(eye: Vector3, r: String) -> void:
	_eye = eye
	_reach = {}
	_steps = 0
	_follow(r, r, [], 0)


## Ist ein Zwischenraum in Sicht? Von draussen genuegt ein offenes Huellenfeld.
func _zw() -> bool:
	for k: String in _reach:
		if k.begins_with("zw"):
			return true
	return _reach.has("") and links[""].any(func(k: String) -> bool: return k.begins_with("zw"))


## Von draussen: liegt eine Oeffnung dieses Zwischenraums dem Auge zugewandt und nah genug?
func _hinein(r: String) -> bool:
	var mitte: Vector3 = (level.rooms[r] as AABB).get_center()
	for g: Array in gates[""]:
		if not String(g[0]).begins_with(r):
			continue
		var p: PackedVector3Array = g[1]
		var m := (p[0] + p[2]) * 0.5
		var n := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
		if n.dot(m - mitte) < 0.0:
			n = -n
		if n.dot(_eye - m) > -0.3 and _eye.distance_to(m) < 28.0:
			return true
	return false


func room_seen(r: String, from: String) -> bool:
	if r == "":
		return out
	if r == "#sonne":
		return lit
	if r.begins_with("zw_"): # Zwischenraum einer Sektion: auch er braucht eine Sichtlinie
		for k: String in _reach:
			if k.begins_with(r):
				return true
		return out and from == "" and _hinein(r)
	if r == "zw" or r == "#haut": # Zwischenraum und Huelle: nur mit Sichtlinie
		return (out and (r == "#haut" or offen)) or _zw()
	if from == "" and _near and r.begins_with("b_"):
		return true
	return _dist[from].get(r, 99) <= HOPS or _reach.has(r)


func update(eye: Vector3) -> void:
	var r := room_at(eye, 0.2)
	var fading := (out and not _reach.has("")) or (lit and not _sunny()) # wartet noch aufs Ausblenden
	if r == where and eye.distance_to(_eye) < 0.12 and not fading:
		return
	var n := r == "" and Hideout.TRACT.grow(35.0).has_point(eye - Hideout.AT)
	var had := _reach
	if r != where or eye.distance_to(_eye) >= 0.12:
		_look(eye, r)
	var o := _reach.has("")
	var s := _sunny()
	# einschalten sofort, ausschalten erst nach kurzer Zeit: kein Flackern an Tuerkanten
	_dark = 0 if o and s else _dark + 1
	o = o or (out and _dark < 25)
	s = s or o or (lit and _dark < 25)
	if r == where and n == _near and o == out and s == lit and had.has_all(_reach.keys()):
		return
	var turned := o != out
	_near = n
	where = r
	out = o
	lit = s
	for k: String in things:
		var on := room_seen(k, r)
		for x in things[k]: # ohne Typ: zerschnittene Kabel koennen schon geloescht sein
			if is_instance_valid(x) and x.visible != on:
				x.visible = on
	if sun:
		sun.visible = lit
	if turned:
		for l in Loot.all:
			_loot(l)


func _loot(l: Loot) -> void:
	var at := l.global_position
	if at.distance_squared_to(l.raum_ort) > 0.0025: # erst nachsehen, wenn es sich bewegt hat
		l.raum_ort = at
		l.raum = room_at(at, 0.3)
	l.visible = room_seen(l.raum, where)


## Loses wandert zwischen Raeumen, deshalb laufend pruefen (ein Teil pro Bild).
func update_loot(tick: int) -> void:
	var a := Loot.all
	for i in range(tick % 6, a.size(), 6):
		_loot(a[i])

class_name Kleber
extends Node
## Gehaltenes klebrig machen: K. Haftet am naechsten Ding, das es beruehrt, auch geworfen
## Fester Grund: eingefroren. Beweglicher Grund: starres Gelenk, Gewicht haengt mit dran
## Loesen: K darauf, Klebstelle durchschneiden, abreissen

const HARZ := Color(0.93, 0.62, 0.16)
const TAST := 0.09                    ## m, Umkreis der Klebstelle, in dem noch Grund sein muss
const NICHT := ["h_turnbeutel"]

class Stelle:
	var l: Loot
	var punkt: MeshInstance3D        ## Klebstelle, zugleich Halterung
	var grund: Node3D
	var gelenk: Generic6DOFJoint3D   ## null: eingefroren
	var tast := TAST

var level: Level
var klebrig: Array[Loot] = []
var stellen: Array[Stelle] = []
var _t := 0

static var _da := {}
static var _haut: StandardMaterial3D
static var _harz: StandardMaterial3D


static func bei(lv: Level) -> Kleber:
	var k: Variant = _da.get(lv.get_instance_id())
	if is_instance_valid(k):
		return k
	var neu := Kleber.new()
	neu.level = lv
	_da[lv.get_instance_id()] = neu
	lv.add_child(neu)
	return neu


func _ready() -> void:
	process_physics_priority = 30
	if _haut == null:
		_haut = StandardMaterial3D.new()
		_haut.albedo_color = Color(HARZ, 0.22)
		_haut.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_haut.roughness = 0.08
		_haut.emission_enabled = true
		_haut.emission = HARZ * 0.25
		_harz = StandardMaterial3D.new()
		_harz.albedo_color = HARZ
		_harz.roughness = 0.12
		_harz.metallic_specular = 0.7


func _exit_tree() -> void:
	_da.erase(level.get_instance_id() if is_instance_valid(level) else 0)


## Taste K. ziel: worauf die Figur blickt. Rueckgabe: Text fuer die Anzeige
func taste(p: Player, ziel: Loot) -> String:
	var l := p.held as Loot
	if l:
		if l.id in NICHT:
			return "Das bleibt beweglich"
		if klebrig.has(l):
			_trocken(l)
			return "Nicht mehr klebrig"
		klebrig.push_back(l)
		l.contact_monitor = true
		l.max_contacts_reported = 6
		l.mesh_i.material_overlay = _haut
		return "%s ist klebrig: Halt es an etwas, dann haftet es" % l.title
	for g: Variant in [p.grip, ziel]:
		if is_instance_valid(g) and g is Loot and geklebt(g):
			var name_ := (g as Loot).title
			loesen(g)
			return "%s gelöst" % name_
	return "Nimm erst etwas in die Pfote, dann macht K es klebrig"


func geklebt(l: Loot) -> bool:
	return stellen.any(func(s: Stelle) -> bool: return s.l == l)


func _trocken(l: Loot) -> void:
	klebrig.erase(l)
	l.contact_monitor = false
	l.max_contacts_reported = 0
	if l.mesh_i.material_overlay == _haut:
		l.mesh_i.material_overlay = null


func _physics_process(_dt: float) -> void:
	_t += 1
	for k in range(klebrig.size() - 1, -1, -1):
		if not is_instance_valid(klebrig[k]) or klebrig[k].is_queued_for_deletion():
			klebrig.remove_at(k)
			continue
		var l := klebrig[k]
		if l.freeze: # eingesteckt oder eingebaut
			_trocken(l)
			continue
		var s := PhysicsServer3D.body_get_direct_state(l.get_rid())
		for i in s.get_contact_count():
			var o := s.get_contact_collider_object(i) as Node3D
			if o == null or o == level.player.chest or o == level.player.pelvis:
				continue
			var at := s.get_contact_collider_position(i)
			if at.distance_to(l.global_position) > l.size * 2.0 + 0.5:
				at = s.transform.origin
			haften(l, o, at)
			break
	if _t % 6 == 0:
		_pruefen()


func haften(l: Loot, grund: Node3D, at: Vector3, still := false, stoff: Material = null, tast := TAST) -> void:
	if klebrig.has(l):
		_trocken(l)
	if level.player and level.player.held == l:
		level.player.drop()
	l.remove_meta("beute") # gehoert ab jetzt hierher, der Spielstand merkt es sich als loses Teil
	var q := Stelle.new()
	q.l = l
	q.grund = grund
	q.tast = tast
	q.punkt = MeshInstance3D.new()
	var form := SphereMesh.new()
	form.radius = clampf(l.size * 0.16, 0.035, 0.12)
	form.height = form.radius * 1.3
	form.radial_segments = 14
	form.rings = 7
	q.punkt.mesh = form
	q.punkt.material_override = stoff if stoff else _harz
	q.punkt.set_meta("buendel", true)
	level.add_child(q.punkt)
	q.punkt.global_position = at
	l.mounts.push_back(q.punkt)
	l.mounts0 = l.mounts.size()
	level.brackets.push_back({"node": q.punkt, "loot": l, "heat": 0.0})
	stellen.push_back(q)
	_befestigen(q)
	if not still:
		Fx.dust(at, Vector3.ZERO)
		if level.netz:
			level.netz.gemeldet.emit("%s haftet" % l.title)


static func _beweglich(n: Node3D) -> bool:
	return n is AnimatableBody3D or n is RigidBody3D and not (n as RigidBody3D).freeze


func _befestigen(q: Stelle) -> void:
	var l := q.l
	if _beweglich(q.grund):
		q.punkt.reparent(l)
		l.move_child(l.mesh_i, -1)
		var g := Generic6DOFJoint3D.new() # Grenzen 0: starr
		level.add_child(g)
		g.global_position = q.punkt.global_position
		g.exclude_nodes_from_collision = true
		g.node_a = g.get_path_to(q.grund)
		g.node_b = g.get_path_to(l)
		q.gelenk = g
		if q.grund is RigidBody3D:
			l.linear_velocity = (q.grund as RigidBody3D).linear_velocity
			l.angular_velocity = (q.grund as RigidBody3D).angular_velocity
		return
	if q.punkt.get_parent() != level: # eigener Knoten: bleibt beim Zerschneiden sitzen
		q.punkt.reparent(level)
	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD


## Klebstelle weg, Grund weg, Grund beweglich geworden
func _pruefen() -> void:
	for k in range(stellen.size() - 1, -1, -1):
		var q := stellen[k]
		if not is_instance_valid(q.l) or q.l.is_queued_for_deletion():
			if is_instance_valid(q.punkt) and not level.brackets.any(func(b: Dictionary) -> bool: return is_same(b.node, q.punkt) and is_instance_valid(b.loot) and b.loot != q.l):
				q.punkt.queue_free()
			_ab(k)
			continue
		if not is_instance_valid(q.punkt) or q.punkt.is_queued_for_deletion() or not q.l.mounts.has(q.punkt):
			_ab(k)
			continue
		var da: bool = is_instance_valid(q.grund) and not q.grund.is_queued_for_deletion()
		if q.gelenk:
			if not da or q.grund is RigidBody3D and (q.grund as RigidBody3D).freeze and not q.l.freeze:
				if da: # Grund wurde selbst fest: mit einfrieren
					q.gelenk.queue_free()
					q.gelenk = null
					_befestigen(q)
				else:
					loesen(q.l)
			continue
		if da and _beweglich(q.grund): # Grund hat sich geloest: mitnehmen
			q.l.freeze = false
			q.l.collision_layer = Player.LAYER_ITEM
			_befestigen(q)
			continue
		if _t % 30 == 0 and not _grund_da(q):
			loesen(q.l)


## Weggeschnittene Wand haelt nichts mehr
func _grund_da(q: Stelle) -> bool:
	var f := PhysicsShapeQueryParameters3D.new()
	var k := SphereShape3D.new()
	k.radius = q.tast
	f.shape = k
	f.transform = Transform3D(Basis.IDENTITY, q.punkt.global_position)
	f.collision_mask = Player.LAYER_WORLD
	f.exclude = [q.l.get_rid()]
	return not level.get_world_3d().direct_space_state.intersect_shape(f, 1).is_empty()


func loesen(l: Loot) -> void:
	for k in range(stellen.size() - 1, -1, -1):
		var q := stellen[k]
		if q.l != l:
			continue
		var m := q.punkt
		_ab(k)
		if is_instance_valid(m) and l.mounts.has(m):
			for b: Dictionary in level.brackets.duplicate():
				if is_same(b.node, m):
					level.brackets.erase(b)
			l.unmount(m)


func _ab(k: int) -> void:
	if is_instance_valid(stellen[k].l):
		stellen[k].l.set_meta("kleb_los", Time.get_ticks_msec()) # nicht gleich wieder am selben Klecks
	if is_instance_valid(stellen[k].gelenk):
		stellen[k].gelenk.queue_free()
	stellen.remove_at(k)


## Spielstand: Ort der Klebstelle an festem Grund, sonst INF
static func ort(l: Loot) -> Vector3:
	var lv := l.get_parent() as Level
	var k: Variant = _da.get(lv.get_instance_id()) if lv else null
	if is_instance_valid(k):
		for q: Stelle in (k as Kleber).stellen:
			if q.l == l and q.gelenk == null and is_instance_valid(q.punkt):
				return q.punkt.global_position
	return Vector3.INF

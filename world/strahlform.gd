class_name Strahlform
extends RefCounted
## Was trifft der Schneidstrahl? Immer das sichtbare Modell. Fuer Stoesse und Pfoten haben lose Teile und Module eine einfache Huelle,
## die oft weit vor dem Netz liegt. Deshalb bekommt jedes Teil in Reichweite einen unsichtbaren Zwilling mit genau seinem Netz, auf
## einer eigenen Ebene, die nur dieser Strahl sieht. Er entsteht erst, wenn das Teil gebraucht wird, und faehrt mit ihm mit.
## Teile, bei denen das nicht genau geht, stehen in KOLLISION.md.

const EBENE := 1 << 15
const MEISTE := 60000                 ## Dreiecke: darueber bleibt es bei der einfachen Form

static var _formen := {}              ## Pfad eines Modells -> genaue Form, teilen sich alle gleichen Teile
static var _nah: Array[Loot] = []
static var _nah_um := Vector3.INF
static var _nah_seit := -99


## Wie intersect_ray, nur genau. ausser: RIDs, die der Strahl nicht sehen soll.
static func strahl(raum: PhysicsDirectSpaceState3D, von: Vector3, nach: Vector3, ausser: Array[RID] = []) -> Dictionary:
	var ohne := ausser.duplicate()
	var genau: Array[CollisionObject3D] = []
	var q := PhysicsRayQueryParameters3D.create(von, nach, Player.LAYER_WORLD | Player.LAYER_ITEM, ohne)
	var fest := {}
	for k in 32: # feste, genaue Flaechen suchen, einfache Huellen ueberspringen
		var h := raum.intersect_ray(q)
		if h.is_empty():
			break
		if not _grob(h.collider):
			fest = h
			break
		if not h.collider is Loot:
			genau.push_back(h.collider)
		ohne.push_back(h.rid)
		q.exclude = ohne
	var ende: Vector3 = fest.position if fest.size() else nach
	for l in _naehe(von, von.distance_to(nach)):
		if is_instance_valid(l) and l.is_inside_tree() and l.collision_layer != 0 and not ausser.has(l.get_rid()):
			var b := l.mesh_i.mesh.get_aabb()
			var m := l.mesh_i.global_transform * b.get_center()
			if Geometry3D.get_closest_point_to_segment(m, von, ende).distance_to(m) <= b.size.length() * 0.5:
				genau.push_back(l)
	var an: Array[StaticBody3D] = []
	var wem := {}
	for x in genau:
		var z := _zwilling(x)
		if z:
			z.collision_layer = EBENE
			an.push_back(z)
			wem[z] = x
	var best := fest
	if an.size():
		var g := raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, ende, EBENE))
		if g.size() and wem.has(g.collider):
			var x: CollisionObject3D = wem[g.collider]
			best = g
			best["collider"] = x
			best["collider_id"] = x.get_instance_id()
			best["rid"] = x.get_rid()
			best["shape"] = 0
	for z in an:
		z.collision_layer = 0
	return best


## Lose Teile und Module immer, Festes nur, wenn seine Form vereinfacht ist.
static func _grob(x: Object) -> bool:
	if x is Loot:
		return true
	if not x is StaticBody3D or not (x as Node).has_meta("was"): # Raumwaende rechnen ihre Loecher selbst (world/wall.gd)
		return false
	var netz := false
	var einfach := false
	for c in (x as Node).get_children():
		if c is MeshInstance3D: # gestauchte Netze bleiben bei ihrer Form
			netz = netz or (c as MeshInstance3D).global_basis.get_scale().is_equal_approx(Vector3.ONE)
		if c is CollisionShape3D:
			if (c as CollisionShape3D).shape is ConcavePolygonShape3D:
				return false
			einfach = true
	return netz and einfach


static func _naehe(um: Vector3, weit: float) -> Array[Loot]:
	var jetzt := Engine.get_physics_frames()
	if jetzt - _nah_seit > 5 or jetzt < _nah_seit or um.distance_to(_nah_um) > 1.5:
		_nah_seit = jetzt
		_nah_um = um
		_nah.clear()
		for l in Loot.all:
			if l.is_inside_tree() and l.global_position.distance_to(um) < maxf(weit, 8.0) + 3.0 + l.size * 1.8:
				_nah.push_back(l)
	return _nah


static func _netz(x: CollisionObject3D) -> MeshInstance3D:
	if x is Loot:
		return (x as Loot).mesh_i
	for c in x.get_children():
		if c is MeshInstance3D:
			return c
	return null


static func _zwilling(x: CollisionObject3D) -> StaticBody3D:
	var m := _netz(x)
	if m == null or m.mesh == null:
		return null
	var z: StaticBody3D = x.get_meta("zwilling") if x.has_meta("zwilling") and is_instance_valid(x.get_meta("zwilling")) else null
	if z == null or z.get_meta("netz") != m.mesh.get_instance_id():
		if z == null:
			z = StaticBody3D.new()
			z.top_level = true
			z.collision_mask = 0
			z.collision_layer = 0
			z.add_child(CollisionShape3D.new())
			x.add_child(z, false, Node.INTERNAL_MODE_BACK) # intern: das letzte sichtbare Kind bleibt das Netz
			x.set_meta("zwilling", z)
		z.set_meta("netz", m.mesh.get_instance_id())
		(z.get_child(0) as CollisionShape3D).shape = _form(m.mesh, x)
	z.global_transform = m.global_transform.orthonormalized()
	PhysicsServer3D.body_set_state(z.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, z.global_transform)
	return z


static func _form(m: Mesh, x: CollisionObject3D) -> Shape3D:
	var pfad := m.resource_path
	if pfad != "" and _formen.has(pfad):
		return _formen[pfad]
	var f := m.get_faces()
	var s: Shape3D
	if f.size() / 3 > MEISTE and x is Loot:
		s = (x as Loot).forms[0]
	else:
		s = Slicer.exact(f)
	if pfad != "":
		_formen[pfad] = s
	return s

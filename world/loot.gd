class_name Loot
extends RigidBody3D
## Alles, was man greifen kann: Ramsch und Schiffsmodule. Module haengen an Halterungen, bis alle durchtrennt sind.

static var all: Array[Loot] = []

var raum := ""                ## Raum, in dem es zuletzt war (fuer die Sichtbarkeit)
var raum_ort := Vector3.INF
var id := ""
var title := ""
var info := ""
var note := ""               ## Satz beim Untersuchen (Hinterlassenschaften)
var owner_name := ""
var value := 0
var kg := 1.0
var size := 0.2
var is_module := false
var mounts: Array[Node3D] = []
var mounts0 := 0             ## urspruengliche Zahl der Halterungen
var field: Forces            ## Kraftfeld, das verschwindet, wenn das Bauteil abgetrennt wird
var glow_light: OmniLight3D
var mesh_i: MeshInstance3D
var hold := 1.0              ## so viel haelt an der letzten Schnittebene noch zusammen
var share := 1.0             ## Anteil am urspruenglichen Bauteil (1 = heil)
var versatz := Vector3.ZERO  ## so weit ist der Ursprung durch Schnitte gewandert: was am Koerper haftet, rechnet es heraus
var piece := false           ## abgeschnittenes Stueck
var data := {}               ## Netz eines Stuecks, siehe Slicer
var forms: Array[Shape3D] = []
var look: Material
var luft := 1.0              ## Kollision etwas kleiner als das Netz: sitzt genau in einer Oeffnung und darf nicht klemmen
var vent := Vector3.ZERO     ## austretendes Gas (lokale Kraft)
var _cs: Array[CollisionShape3D] = []
var _exact: Shape3D          ## angeschnitten und noch befestigt: Kollision genau wie das Netz

signal came_loose(l: Loot)


static func make(id_: String, title_: String, kg_: float, value_: int, info_ := "") -> Loot:
	var l := Loot.new()
	l.id = id_
	l.title = title_
	l.info = info_
	l.kg = kg_
	l.value = value_
	return l


func _ready() -> void:
	all.push_back(self)
	gravity_scale = 0.0
	mass = maxf(kg, 0.25)
	collision_layer = Player.LAYER_ITEM
	collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp = 0.03
	mesh_i = MeshInstance3D.new()
	mesh_i.mesh = Slicer.to_mesh(data) if piece else load("res://assets/meshes/%s.res" % id)
	size = mesh_i.mesh.get_aabb().size.length() * 0.58
	mesh_i.material_override = look if look else Look.variant(1.0 if is_module else 3.5)
	if not is_module or size < 0.3:
		mesh_i.visibility_range_end = 40.0
	add_child(mesh_i)
	if piece and forms.is_empty():
		_take(data)
	elif forms.is_empty():
		forms = shapes_of(id)
	_shape()
	data = {}
	var pm := PhysicsMaterial.new()
	pm.bounce = 0.35
	pm.friction = 0.4
	physics_material_override = pm
	mounts0 = mounts.size()
	if not mounts.is_empty():
		freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		freeze = true
		collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
		_shape()


func _exit_tree() -> void:
	all.erase(self)


func unmount(m: Node3D) -> void:
	mounts.erase(m)
	m.queue_free()
	if mounts.is_empty():
		loosen()


func loosen() -> void:
	if not freeze:
		return
	freeze = false
	if _exact:
		_exact = null
		_shape()
	collision_layer = Player.LAYER_ITEM
	sleeping = false
	angular_velocity = Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.25
	if field:
		field.queue_free()
		field = null
	came_loose.emit(self)


## Kollisionsformen eines Modells: eine Huelle, bei offenen Teilen mehrere.
static func shapes_of(id_: String) -> Array[Shape3D]:
	var out: Array[Shape3D] = []
	while ResourceLoader.exists("res://assets/meshes/%s_form_%d.res" % [id_, out.size()]):
		out.push_back(load("res://assets/meshes/%s_form_%d.res" % [id_, out.size()]))
	if out.is_empty() and ResourceLoader.exists("res://assets/meshes/%s_form.res" % id_):
		out.push_back(load("res://assets/meshes/%s_form.res" % id_))
	if out.is_empty(): # Schiffsteile (x_...) haben keine gebackene Form
		out.push_back(_hull((load("res://assets/meshes/%s.res" % id_) as Mesh).get_faces()))
	return out


static func _hull(pts: PackedVector3Array) -> ConvexPolygonShape3D:
	var b := AABB(pts[0], Vector3.ZERO) if pts.size() else AABB()
	for p in pts:
		b = b.expand(p)
	if b.get_shortest_axis_size() < 0.008: # hauchduenne Bleche: Quader statt Huelle
		b = b.grow(0.005)
		pts = PackedVector3Array()
		for k in 8:
			pts.push_back(b.get_endpoint(k))
	var h := ConvexPolygonShape3D.new()
	h.points = pts
	return h


## Formen eines Schnittstuecks: hohle und durchloecherte Teile aus vielen kleinen Bloecken.
func _take(p: Dictionary) -> void:
	forms = []
	for q: PackedVector3Array in p.get("forms", []):
		var h := ConvexPolygonShape3D.new()
		h.points = _enger(q, p)
		forms.push_back(h)
	if forms.is_empty():
		forms.push_back(_hull(_enger(p.hull, p)))
	_exact = Slicer.exact(p.v) if freeze or not mounts.is_empty() else null


func _enger(q: PackedVector3Array, p: Dictionary) -> PackedVector3Array:
	if luft == 1.0:
		return q
	var c := (p.box as AABB).get_center()
	return Transform3D(Basis.from_scale(Vector3.ONE * luft), c * (1.0 - luft)) * q


func _shape() -> void:
	for c in _cs:
		c.queue_free()
	_cs.clear()
	var use := forms
	if freeze and _exact:
		use = [_exact]
	for f in use:
		var c := CollisionShape3D.new()
		c.shape = f
		add_child(c)
		_cs.push_back(c)


## Nach einem Schnitt: neues Netz und neue Kollisionsform.
func reshape(p: Dictionary) -> void:
	mesh_i.mesh = Slicer.to_mesh(p)
	size = mesh_i.mesh.get_aabb().size.length() * 0.58
	_take(p)
	_shape()
	sleeping = false

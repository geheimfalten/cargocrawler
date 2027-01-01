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
var flink := INF             ## ab diesem Quadrat des Tempos springt es weiter als es dick ist: dann rechnet level.gd seinen Weg durchgehend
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
	if piece and look is ShaderMaterial and (id == "ut_wasserblase_klein" or id == "ut_wasserblase_gross"):
		look = look.duplicate()
	mesh_i.material_override = look if look else Look.stoff(id, 1.0 if is_module else 3.5)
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
	set_physics_process(false)
	if not freeze:
		_aus_der_wand()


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
	_aus_der_wand()


# --- Aus der Wand ------------------------------------------------------------------------------------------
# Rahmen, Pulte und Bilder stecken mit der Rueckseite in der Wand. Frisch geloest wuerde die Physik sie auf dem kuerzesten Weg
# hinausdruecken, auch zur falschen Seite. Deshalb gleiten sie erst in den Raum, und so lange stoert sie diese Wand nicht.

const HERAUS := 0.8                  ## m/s
var _wand: Wall
var _wand_koerper: Array[PhysicsBody3D] = []
var _wand_zeit := 0.0


func _aus_der_wand() -> void:
	var l := get_parent() as Level
	if l == null or l.cutter == null or _wand: # waehrend des Aufbaus steht noch nicht alles
		return
	var p := _punkte()
	if p.is_empty():
		return
	var mitte := global_transform * p[0]
	for q in p:
		mitte += (global_transform * q - mitte) / p.size()
	var best := -INF
	for w in l.walls:
		if w.away or absf((w.inv * mitte).z) > size + 0.4:
			continue
		var tief := 0.0
		for q in p:
			var x := w.inv * (global_transform * q)
			if x.z < 0.0 and x.z > -0.2 and _im_material(w, Vector2(x.x, x.y)):
				tief = maxf(tief, minf(-x.z, x.z + 0.2))
		if tief < 0.012:
			continue
		if not _wand_koerper.has(w.body):
			_wand_koerper.push_back(w.body)
			add_collision_exception_with(w.body)
		var vorn := (w.inv * mitte).z # die Wand, vor der es am weitesten steht, zeigt den Weg hinaus
		if vorn > best:
			best = vorn
			_wand = w
	if _wand:
		_wand_zeit = 1.2
		set_physics_process(true)


func _punkte() -> PackedVector3Array:
	var out := PackedVector3Array()
	for f in forms:
		if f is ConvexPolygonShape3D:
			out.append_array((f as ConvexPolygonShape3D).points)
	return out


static func _im_material(w: Wall, x: Vector2) -> bool:
	for h in w.holes:
		if Geometry2D.is_point_in_polygon(x, h):
			return false
	for r in w.rects:
		if r.has_point(x):
			return true
	return false


## Duenne, schnelle Stuecke rutschten sonst durch Waende. Fuer alle waere es zu teuer. Das Level ruft es je Schritt.
func wegrechnung() -> void:
	var schnell := linear_velocity.length_squared() > flink
	if schnell != continuous_cd:
		continuous_cd = schnell


func _physics_process(dt: float) -> void:
	_wand_zeit -= dt
	var tief := 0.0
	if is_instance_valid(_wand) and not freeze:
		for q in _punkte():
			tief = maxf(tief, -(_wand.inv * (global_transform * q)).z)
	if tief < 0.004 or tief > 0.75 or _wand_zeit <= 0.0:
		for b in _wand_koerper:
			if is_instance_valid(b):
				remove_collision_exception_with(b)
		_wand_koerper.clear()
		_wand = null
		set_physics_process(false)
		return
	var n := _wand.xf.basis.z.normalized()
	linear_velocity += n * maxf(0.0, HERAUS - linear_velocity.dot(n))
	angular_velocity *= 0.8
	sleeping = false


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
	var kante: AABB = mesh_i.mesh.get_aabb()
	flink = pow(kante.get_shortest_axis_size() * Engine.physics_ticks_per_second * 0.25, 2.0)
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

class_name Ship
extends Node3D
## Begehbares, frei fliegendes Schiff. In Fahrt folgt es seiner Bahn und ist innen verstaut. Kommt der Marder nahe, haelt der
## Autopilot an: Dann steht das Schiff fest im Raum, alles ist begehbar und schneidbar wie im Wrack, und nichts wackelt.
## Beschaedigte Schiffe fliegen nicht mehr weiter.

const STOP := 24.0            ## so nah am Rumpf haelt der Autopilot an
const LEAVE := 38.0           ## erst dahinter geht es weiter
const BRAKE := 1.6            ## m/s2

var level: Level
var id := ""
var title := ""
var cells: Array[Builder.Cell] = []
var walls: Array[Wall] = []
var solids: Array[Cutter.Solid] = []
var stations: Array[Dictionary] = []   ## {node, art}: was sich bedienen laesst
var arm: ShipArm
var inner := Node3D.new()
var box := AABB()             ## Rumpf in Schiffsmassen
var hold := AABB()            ## Laderaum
var centre := Vector3.ZERO    ## Bahn
var radius := Vector3.ONE
var cruise := 4.0
var a := 0.0
var speed := 0.0
var hurt := false
var stay := false             ## Autopilot haelt, bis jemand am Pult weiterfliegen laesst
var told := false             ## jemand hat am Pult entschieden
var parked := false           ## steht fest, Waende und Teile sind an ihrem Platz
var cargo: Array = []         ## [Loot, Lage im Schiff] waehrend der Fahrt
var xf := Transform3D.IDENTITY   ## Lage des Schiffs, auch wenn nur das Fernbild faehrt
var ghost := Node3D.new()     ## Fernbild: nur die sichtbaren Netze, ohne Koerper und Einrichtung
var real := true              ## das echte Schiff ist vor Ort
var _tick := 0
var _nodes: Array = []        ## [Teil, Netz] bis zur Anmeldung beim Schneider


static func make(l: Level, id_: String, lane: Array) -> Ship:
	var s := Ship.new()
	s.level = l
	s.id = id_
	s.name = "schiff_" + id_
	s.title = lane[1]
	s.centre = lane[2]
	s.radius = lane[3]
	s.cruise = lane[4]
	s.a = lane[5]
	s.speed = s.cruise
	s.set_meta("draussen", true)
	return s


func build() -> void:
	var plan := ShipPlans.of(id)
	add_child(inner)
	for q: Array in plan.raeume:
		var c := Builder.Cell.new("%s_%s" % [id, q[0]], q[1], q[2], q[3], q[4] if q.size() > 4 else Vector3.ZERO)
		cells.push_back(c)
		if q[0] == "lade" or hold.size == Vector3.ZERO:
			hold = c.box
	for q: Array in plan.teile:
		var n := part("x_%s_%s" % [id, q[0]], Vector3.ZERO, Vector3.ZERO, true, self)
		n.set_meta("schale", true)
		var b: AABB = n.get_child(n.get_child_count() - 1).mesh.get_aabb()
		box = b if box.size == Vector3.ZERO else box.merge(b)
	var free: Array[Builder.Cell] = []   # hinter Scheiben steht keine Wand
	for f: AABB in plan.frei:
		free.push_back(Builder.Cell.new("frei", f.position, f.end, "tuer"))
	for c in cells:
		var b := Builder.build(c, Builder.faces(cells, c, free), -1.0, level.rng, walls)
		inner.add_child(b)
	for w in walls:
		w.ship = self
	level.walls.append_array(walls)
	ShipFit.fit(self)
	xf = _pose()
	global_transform = xf
	ghost.set_meta("draussen", true)
	ghost.set_meta("fernbild", true)
	level.add_child(ghost)
	_go(true)


## Bahnpunkt und Blickrichtung zum Winkel a.
func _at(q: float) -> Vector3:
	return centre + Vector3(cos(q), sin(q * 2.0), sin(q)) * radius


func _slope(q: float) -> Vector3:
	return Vector3(-sin(q), 2.0 * cos(q * 2.0), cos(q)) * radius


func _pose() -> Transform3D:
	var d := _slope(a).normalized()
	var turn := (_slope(a + 0.1).normalized() - d).dot(d.cross(Vector3.UP)) # in die Kurve legen
	return Transform3D(Basis.looking_at(d, Vector3.UP + d.cross(Vector3.UP) * turn * 3.0), _at(a))


## Ein Teil an Bord. exact: Kollision genau wie das Netz (Rahmen, Schalen).
func part(mesh: String, at: Vector3, rot := Vector3.ZERO, exact := false, parent: Node3D = null, solid := true, mat: Material = null) -> Node3D:
	if not level.has_mesh(mesh):
		return null
	var n: Node3D = StaticBody3D.new() if solid else Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % mesh)
	m.material_override = mat if mat else Look.variant(0.4 if mesh.begins_with("x_") else 0.9)
	if solid:
		(n as StaticBody3D).collision_layer = Player.LAYER_WORLD
		(n as StaticBody3D).collision_mask = 0
		var forms: Array[Shape3D] = []
		if exact:
			forms.push_back(Slicer.exact(m.mesh.get_faces()))
		else:
			forms = level._shapes(mesh)
		for f in forms:
			var c := CollisionShape3D.new()
			c.shape = f
			n.add_child(c)
	n.add_child(m)
	n.set_meta("was", mesh)
	n.set_meta("draussen", true)
	n.position = at
	n.rotation_degrees = rot
	(parent if parent else inner).add_child(n)
	_nodes.push_back([n, m])
	return n


func lamp(at: Vector3, c: Color, e: float, r: float) -> void:
	var b := part("s_bordlampe", at, Vector3.ZERO, false, null, false)
	var o := OmniLight3D.new()
	o.position = at - Vector3(0, 0.3, 0)
	o.light_color = c
	o.light_energy = e
	o.omni_range = r
	o.omni_attenuation = 1.25
	o.light_specular = 0.4
	o.set_meta("e", e)
	inner.add_child(o)
	if b:
		b.set_meta("licht", o)


## Loses an Bord: wird waehrend der Fahrt festgehalten.
func stow(l: Loot, at: Vector3, rot := Vector3.ZERO) -> void:
	l.position = at
	level.add_child(l)
	cargo.push_back([l, Transform3D(Basis.from_euler(rot * PI / 180.0), at)])
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true


## Nach dem Bau der Welt: alle Teile beim Schneider anmelden.
func enlist() -> void:
	for q: Array in _nodes:
		var s := level.cutter._register(q[0], q[1])
		s.ship = self
		solids.push_back(s)
	_nodes.clear()
	if arm:
		arm.enlist()
	for n: Node in get_children() + (arm.get_children() if arm else []):
		if n is StaticBody3D and n.has_meta("was"):
			var m: MeshInstance3D = n.get_child(n.get_child_count() - 1)
			var c := MeshInstance3D.new()
			c.mesh = m.mesh
			c.material_override = m.material_override
			c.transform = global_transform.affine_inverse() * m.global_transform
			ghost.add_child(c)
	_go(true)
	_swap(false)


## Weit weg faehrt nur das Fernbild, das spart Rechenzeit. In der Naehe uebernimmt das echte Schiff.
func _swap(near: bool) -> void:
	real = near
	_show()
	global_transform = xf if near else Transform3D(Basis.IDENTITY, Vector3(0, -6000, 400.0 * get_index()))
	reset_physics_interpolation()
	for q: Array in cargo:
		if is_instance_valid(q[0]):
			(q[0] as Loot).global_transform = global_transform * (q[1] as Transform3D)
			(q[0] as Loot).reset_physics_interpolation()


func local(p: Vector3) -> Vector3:
	return xf.affine_inverse() * p


func _show() -> void:
	var on := level.sight == null or level.sight.out
	visible = on and real
	ghost.visible = on and not real


## Abstand zum Rumpf.
func gap(p: Vector3) -> float:
	var q := local(p)
	return q.distance_to(q.clamp(box.position, box.end))


func aboard(p: Vector3) -> bool:
	var q := local(p)
	for c in cells:
		if c.box.has_point(q):
			return true
	return false


## Gehoert dieser Punkt der Aussenschale noch zum Kern des Schiffs?
func core(p: Vector3) -> bool:
	var q := local(p)
	for c in cells:
		if q.distance_to(q.clamp(c.box.position, c.box.end)) < 0.42:
			return true
	return false


## Fahrt aufnehmen (away) oder anhalten: Waende, Teile und Ladung an ihren Platz bringen.
func _go(away: bool) -> void:
	parked = not away
	if not away and not real:
		_swap(true)
	for w in walls:
		w.away = away
		if not away:
			w.place()
	for s: Cutter.Solid in solids + (arm.solids if arm else []):
		if is_instance_valid(s.node):
			s.box = AABB(Vector3(0, -9000, 0), Vector3.ZERO) if away else s.mi.global_transform * s.mi.mesh.get_aabb()
	if away:
		for l in Loot.all:
			if not l.freeze and aboard(l.global_position):
				cargo.push_back([l, global_transform.affine_inverse() * l.global_transform])
				l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
				l.freeze = true
	else:
		for q: Array in cargo:
			if is_instance_valid(q[0]):
				var l: Loot = q[0]
				l.global_transform = global_transform * (q[1] as Transform3D)
				l.freeze = false
				l.linear_velocity = Vector3.ZERO
				l.angular_velocity = Vector3.ZERO
				l.reset_physics_interpolation()
				l.sleeping = true
		cargo.clear()
	if arm:
		arm.active = false


func _physics_process(dt: float) -> void:
	_tick += 1
	var p := level.player
	var far := gap(p.com) if p else 1e9
	if p and parked and _tick % 10 == 0:
		if far > LEAVE:
			told = told and not stay
		elif not stay and not told and aboard(p.com):
			stay = true
	if parked:
		if not hurt and not stay and far > LEAVE:
			_go(true)
		return
	var want := 0.0 if hurt or stay or far < STOP else cruise
	speed = move_toward(speed, want, BRAKE * dt)
	if speed <= 0.0:
		_go(false)
		return
	a = fposmod(a + speed * dt / _slope(a).length(), TAU)
	xf = _pose()
	if real != (far < 70.0):
		_swap(not real)
	if not real:
		ghost.global_transform = xf
		return
	global_transform = xf
	for q: Array in cargo:
		if is_instance_valid(q[0]):
			(q[0] as Loot).global_transform = global_transform * (q[1] as Transform3D)


func _process(_dt: float) -> void:
	_show()
	if _tick % 8 == 0:
		inner.visible = gap(get_viewport().get_camera_3d().global_position) < 42.0


## Was liegt im Laderaum? [Anzahl, Gewicht, Wert]
func load_list() -> Array:
	var out := [0, 0.0, 0]
	for l in Loot.all:
		if hold.has_point(local(l.global_position)) and not l.piece:
			out[0] += 1
			out[1] += l.kg
			out[2] += l.value
	return out

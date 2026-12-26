class_name Scanner
extends Node3D
## "Beam Emittance": gruene Punktwolke dessen, was hinter der Wand liegt. Eng gebuendelt schaut der Strahl tief und scharf,
## weit aufgefaechert zeigt er viel, aber flach und verrauscht. Dichtes leuchtet heller. Nahe am laufenden Reaktor ueberstrahlt das Bild.

enum { OFF, TIGHT, WIDE }
const NAMES := ["aus", "eng", "weit"]
const DEPTH := [0.0, 9.0, 5.0]        ## m vor dem Marder
const RADIUS := [0.0, 0.2, 0.42]      ## Anteil der Bildhoehe
const DENSE := {"tank": 1.0, "batteriekern": 1.0, "reaktor": 1.0, "schubduese": 0.8, "dock_tankrahmen": 0.9, "navcomputer": 0.7, "rohrbuendel": 0.6, "schaltkasten": 0.6, "schwerkraftplatte": 0.8}
const DANGER := {"tank": "Tank", "batteriekern": "Batterie", "reaktor": "Reaktor", "dock_tankrahmen": "Tank"}
const MOST := 90

static var _clouds := {}              ## Netz -> Punktwolke

var level: Level
var p: Player
var mode := OFF
var seen := {}                        ## Instanz-Id -> [Knoten, Name]: das weiss der Spieler
var _mat: ShaderMaterial
var _pool: Array[MeshInstance3D] = []
var _of: Array = []                   ## [Knoten mit Lage, Netz, Dichte]
var _tick := 0
var _cables: MeshInstance3D
var _screen: ShaderMaterial


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://world/scanner.gdshader")
	_mat.render_priority = 20
	var s := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	s.mesh = q
	s.custom_aabb = AABB(Vector3.ONE * -900, Vector3.ONE * 1800)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_screen = ShaderMaterial.new()
	_screen.shader = load("res://world/scanner_schirm.gdshader")
	_screen.render_priority = 10
	s.material_override = _screen
	add_child(s)
	for k in MOST:
		_pool.push_back(_node())
	_cables = _node()
	_cables.mesh = ImmediateMesh.new()
	visible = false


func _node() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visible = false
	add_child(m)
	return m


func next() -> void:
	mode = (mode + 1) % 3
	visible = mode != OFF
	_tick = 0


## Punkte gleichmaessig auf der Oberflaeche, einmal je Netz.
static func cloud(m: Mesh) -> ArrayMesh:
	if _clouds.has(m):
		return _clouds[m]
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
	var n := ix.size() / 3
	var rng := RandomNumberGenerator.new()
	rng.seed = n
	# grosse Dreiecke bekommen mehr Punkte: aus zufaelligen Dreiecken nach Flaeche waehlen
	var pick := PackedInt32Array()
	var sum := PackedFloat32Array()
	var total := 0.0
	for k in mini(n, 900):
		var t := (rng.randi() % n) if n > 900 else k
		total += (v[ix[t * 3 + 1]] - v[ix[t * 3]]).cross(v[ix[t * 3 + 2]] - v[ix[t * 3]]).length()
		pick.push_back(t)
		sum.push_back(total)
	var out := PackedVector3Array()
	var count := clampi(int(m.get_aabb().get_longest_axis_size() * 900.0), 260, 2200)
	for k in count:
		var t := pick[mini(sum.bsearch(rng.randf() * total), pick.size() - 1)]
		var x := rng.randf()
		var y := rng.randf()
		if x + y > 1.0:
			x = 1.0 - x
			y = 1.0 - y
		var o := v[ix[t * 3]]
		out.push_back(o + (v[ix[t * 3 + 1]] - o) * x + (v[ix[t * 3 + 2]] - o) * y)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = out
	var c := ArrayMesh.new()
	c.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arr)
	if _clouds.size() > 400:
		_clouds.clear()
	_clouds[m] = c
	return c


func update(cam: Camera3D) -> void:
	if mode == OFF:
		return
	_tick += 1
	var o := cam.global_position
	var d := -cam.global_basis.z
	var far: float = DEPTH[mode] * Ausruestung.scannerweite() + o.distance_to(p.chest.global_position)
	if _tick % 12 == 1:
		_collect(o, d, far)
	for k in _of.size():
		if is_instance_valid(_of[k][0]):
			_pool[k].global_transform = (_of[k][0] as Node3D).get_global_transform_interpolated()
		else:
			_pool[k].visible = false
	var glare := 0.0
	if is_instance_valid(level.reactor_field):
		glare = clampf(1.0 - o.distance_to(level.reactor_field.global_position) / 14.0, 0.0, 1.0)
	_mat.set_shader_parameter("radius", RADIUS[mode])
	_screen.set_shader_parameter("radius", RADIUS[mode])
	_mat.set_shader_parameter("depth", far)
	_mat.set_shader_parameter("noise", glare + (0.35 if mode == WIDE else 0.0))


func _collect(o: Vector3, d: Vector3, far: float) -> void:
	var found := []
	var spread := 0.32 if mode == TIGHT else 0.62
	var test := func(n: Node3D, m: MeshInstance3D, id: String, r: float) -> void:
		var to := m.global_transform * m.mesh.get_aabb().get_center() - o
		var along := to.dot(d)
		if along < -r or along > far + r + 2.6:
			return
		var off := (to - d * along).length() - r
		if off < maxf(along, 0.0) * spread:
			found.push_back([along, m, m.mesh, DENSE.get(id, 0.35)])
			if DANGER.has(id) and off < 0.0:
				seen[n.get_instance_id()] = [n, DANGER[id]]
	for l in Loot.all:
		if l.size > 0.12:
			test.call(l, l.mesh_i, l.id, l.size * 0.8)
	for s in level.cutter.fixed:
		if is_instance_valid(s.node) and s.node.has_meta("was"): # Fels und Rahmen wuerden alles verdecken
			test.call(s.node, s.mi, s.node.get_meta("was"), s.box.get_longest_axis_size() * 0.5)
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_of = []
	for k in MOST:
		var on := k < found.size()
		_pool[k].visible = on
		if on:
			_of.push_back([found[k][1], found[k][2], found[k][3]])
			_pool[k].mesh = cloud(found[k][2])
			_pool[k].set_instance_shader_parameter("dense", found[k][3])
	var im := _cables.mesh as ImmediateMesh
	im.clear_surfaces()
	var pts := PackedVector3Array()
	for c: Cable in Cable.all:
		var mid := c.pts[c.pts.size() / 2]
		if mid.distance_to(o + d * far * 0.5) > far * 0.5 + 5.0:
			continue
		for k in c.pts.size() - 1:
			for i in 12:
				pts.push_back(c.pts[k].lerp(c.pts[k + 1], i / 12.0) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.05)
		for q in c.pts:
			var along := (q - o).dot(d)
			if along > 0.3 and along < far and (q - o - d * along).length() < along * 0.18:
				seen[c.get_instance_id()] = [c, "Stromkabel"]
				break
	_cables.visible = not pts.is_empty()
	if pts.size():
		im.surface_begin(Mesh.PRIMITIVE_POINTS)
		for q in pts:
			im.surface_add_vertex(q)
		im.surface_end()
		_cables.set_instance_shader_parameter("dense", 0.9)


## Was liegt hinter der Flaeche im Weg des Strahls? Nur, was der Scanner schon gezeigt hat.
func warn(a: Vector3, b: Vector3, skip: Object) -> String:
	for k: int in seen.keys():
		var n: Object = seen[k][0]
		if not is_instance_valid(n):
			seen.erase(k)
			continue
		if n == skip:
			continue
		if n is Cable:
			var c := n as Cable
			for q in c.pts:
				if Geometry3D.get_closest_point_to_segment(q, a, b).distance_to(q) < 0.12:
					return seen[k][1]
		else:
			var at := (n as Node3D).global_position
			var r := (n as Loot).size * 0.55 if n is Loot else 0.9
			if Geometry3D.get_closest_point_to_segment(at, a, b).distance_to(at) < r:
				return seen[k][1]
	return ""

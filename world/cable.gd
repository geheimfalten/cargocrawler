class_name Cable
extends Node3D
## Kabelbaum als Punktkette (Verlet). In regelmaessigen Abstaenden festgezurrt, dazwischen mit Durchhang.
## cut() trennt ihn an einem Punkt in zwei eigenstaendige Haelften, die frei baumeln.

const MAX := 48
const COLORS := ["c8443a", "3f8fbf", "d9b44a", "4a5054", "7a8076", "d0632f"]

static var all: Array[Cable] = []
static var _mesh: ArrayMesh

var pts := PackedVector3Array()
var prev := PackedVector3Array()
var rest := PackedFloat32Array()
var pinned := PackedByteArray()
var acc := PackedVector3Array()
var heat := PackedFloat32Array()
var radius := 0.028
var wall := Plane()
var has_wall := false
var fray_a := 0.0
var fray_b := 0.0
var calm := 0.0
var schnitte := []          ## wo dieses Kabel durchtrennt wurde, alle Haelften teilen sich die Liste

# Optionale Betreuung durch die Neubauwerft.
# Bestehende Kabel benutzen unveraendert ihre bisherige Schnittbehandlung.
var nb_schnitt: Callable = Callable()
var nb_bewegt: bool = false

var _mat: ShaderMaterial
var _mi: MeshInstance3D
var _tick := 0

signal was_cut(where: Vector3)


## clamps: Schellen. slack 1.1 = 10 Prozent laenger als der Abstand. out: Richtung von der Wand weg.
static func strung(clamps: PackedVector3Array, slack := 1.12, out := Vector3.DOWN, radius_ := 0.028) -> Cable:
	var c := Cable.new()
	c.radius = radius_
	var total := 0.0
	for k in clamps.size() - 1:
		total += clamps[k].distance_to(clamps[k + 1])
	var step := maxf(0.17, total / (MAX - 2.0 - clamps.size()))
	for k in clamps.size() - 1:
		var d := clamps[k].distance_to(clamps[k + 1])
		var n := maxi(3, roundi(d / step))
		for i in n:
			var u := float(i) / n
			var bulge := sin(PI * u) * d * sqrt(maxf(slack - 1.0, 0.0)) * 0.6
			c._add(clamps[k].lerp(clamps[k + 1], u) + out * bulge + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.02 * float(i > 0), i == 0)
			c.rest.push_back(d * slack / n)
	c._add(clamps[clamps.size() - 1], true)
	var hoch := clamps[0]
	for q in clamps: # die Wand liegt hinter der aeussersten Schelle, auch wenn das Kabel tiefer beginnt
		if q.dot(out) < hoch.dot(out):
			hoch = q
	c.wall = Plane(out, hoch - out * 0.03)
	c.has_wall = true
	return c


func _add(p: Vector3, pin: bool) -> void:
	pts.push_back(p)
	prev.push_back(p)
	pinned.push_back(1 if pin else 0)
	acc.push_back(Vector3.ZERO)
	heat.push_back(0.0)


static func _strands() -> ArrayMesh:
	if _mesh:
		return _mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 84
	var sides := 5
	var base := 0
	for s in 6:
		var ang := TAU * s / 5.0
		var off := 0.6 if s < 5 else 0.0
		for r in rings + 1:
			for k in sides + 1:
				var a := TAU * k / sides
				st.set_color(Color(COLORS[s]))
				st.set_uv(Vector2(float(r) / rings, 0))
				st.set_uv2(Vector2(ang, off))
				st.set_normal(Vector3(0, cos(a), sin(a)))
				st.add_vertex(Vector3(0, cos(a), sin(a)) * 0.38)
		for r in rings:
			for k in sides:
				var a := base + r * (sides + 1) + k
				for q: int in [a, a + sides + 1, a + 1, a + 1, a + sides + 1, a + sides + 2]:
					st.add_index(q)
		base += (rings + 1) * (sides + 1)
	_mesh = st.commit()
	return _mesh


func _ready() -> void:
	all.push_back(self)
	_mi = MeshInstance3D.new()
	_mi.mesh = _strands()
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://world/cable.gdshader")
	_mi.material_override = _mat
	_mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_mi)
	_mat.set_shader_parameter("radius", radius)
	_shape_changed()


## Lage aus einem gemerkten Stand (Schnittstand).
func stellen(p: PackedVector3Array, r: PackedFloat32Array, fest: PackedByteArray, a: float, b: float) -> void:
	pts = p.duplicate()
	prev = p.duplicate()
	rest = r.duplicate()
	pinned = fest.duplicate()
	acc = PackedVector3Array()
	acc.resize(p.size())
	heat = PackedFloat32Array()
	heat.resize(p.size())
	fray_a = a
	fray_b = b
	calm = 0.0
	if _mat:
		_shape_changed()


func _exit_tree() -> void:
	all.erase(self)


func _shape_changed() -> void:
	_mat.set_shader_parameter("count", pts.size())
	_mat.set_shader_parameter("fray_a", fray_a)
	_mat.set_shader_parameter("fray_b", fray_b)
	_upload()


func _upload() -> void:
	_mat.set_shader_parameter("pts", pts)
	var b := AABB(pts[0], Vector3.ZERO)
	for k in range(0, pts.size(), 3):
		b = b.expand(pts[k])
	b = b.expand(pts[pts.size() - 1])
	_mi.custom_aabb = b.grow(0.35)


const FERN := 7.0                 ## m: ab hier rechnet ein Kabel halb so oft und mit weniger Runden
var _offen := 0.0                 ## seit dem letzten Rechnen vergangene Zeit
var _schritt := 1.0 / 60.0        ## Schrittweite des letzten Rechnens


## spheres: x,y,z = Mitte, w = Radius (Koerper und Pfoten des Spielers)
func step(dt: float, spheres: Array[Vector4], viewer: Vector3) -> void:
	_tick += 1
	_offen += dt
	var n := pts.size()
	var c := pts[n / 2]
	var far := c.distance_to(viewer)
	if far > 16.0:
		_offen = 0.0
		return
	# Nur was den Kasten des Kabels beruehrt, kann einen Punkt schieben
	var kiste := _mi.custom_aabb
	var nah: Array[Vector4] = []
	for s in spheres:
		if kiste.grow(s.w).has_point(Vector3(s.x, s.y, s.z)):
			nah.push_back(s)
	if nah.is_empty():
		if calm > 1.0 and _tick % 60 != 0 or not is_visible_in_tree(): # wer es nicht sieht und nicht beruehrt, braucht es nicht
			_offen = 0.0
			return
		if far > FERN and calm <= 1.0 and (_tick + get_index()) % 2: # ferne Kabel in jedem zweiten Tick, dafuer mit doppeltem Schritt
			return
	dt = minf(_offen, dt * 2.0)
	_offen = 0.0
	var takt := dt / _schritt        # die Geschwindigkeit steckt im Abstand zum letzten Punkt, also in dessen Schrittweite
	_schritt = dt
	var brems := pow(0.988, dt * 60.0) * takt
	var runden := 5 if far <= FERN or nah.size() else 3
	if _tick % 5 == 0:
		for i in n:
			acc[i] = Forces.accel_at(pts[i])
	var dt2 := dt * dt
	var moved := 0.0
	for i in n:
		if pinned[i]:
			continue
		var p := pts[i]
		var v := (p - prev[i]) * brems
		prev[i] = p
		p += v + acc[i] * dt2
		for s in nah:
			var o := Vector3(s.x, s.y, s.z)
			var d := p - o
			var m := s.w + radius
			var l2 := d.length_squared()
			if l2 < m * m and l2 > 0.000001:
				p = o + d * (m / sqrt(l2))
		if has_wall:
			var w := wall.distance_to(p)
			if w < radius:
				p += wall.normal * (radius - w)
		pts[i] = p
		moved = maxf(moved, v.length_squared())
	for it in runden:
		for i in n - 1:
			var a := pts[i]
			var b := pts[i + 1]
			var d := b - a
			var l := d.length()
			if l <= rest[i] and it < runden - 1 or l < 0.0001:
				continue
			var e := d * ((l - rest[i]) / l)
			if l < rest[i]:
				e *= 0.25
			if pinned[i]:
				if not pinned[i + 1]:
					pts[i + 1] = b - e
			elif pinned[i + 1]:
				pts[i] = a + e
			else:
				pts[i] = a + e * 0.5
				pts[i + 1] = b - e * 0.5
	# Biegesteife: Kabel knicken nicht
	for i in n - 2:
		if nb_bewegt and pinned[i + 1]:
			continue
		var a := pts[i]
		var b := pts[i + 2]
		var d := b - a
		var l := d.length()
		var m := (rest[i] + rest[i + 1]) * 0.86
		if l < m and l > 0.0001:
			var e := d * ((m - l) / l * 0.16)
			if not pinned[i]:
				pts[i] = a - e
			if not pinned[i + 2]:
				pts[i + 2] = b + e
	calm = 0.0 if moved > 0.0000012 * (dt * 60.0) * (dt * 60.0) else calm + dt
	_upload()


func bump(where: Vector3, dir: Vector3, r := 0.5) -> void:
	for i in pts.size():
		var d := pts[i].distance_to(where)
		if d < r and not pinned[i]:
			prev[i] -= dir * (1.0 - d / r)
	calm = 0.0


## Strahl a-b gegen den Kabelbaum. Liefert true, sobald er durchtrennt ist.
func burn(a: Vector3, b: Vector3, dt: float) -> bool:
	for i in pts.size() - 1:
		var q := Geometry3D.get_closest_points_between_segments(a, b, pts[i], pts[i + 1])
		if q[0].distance_to(q[1]) < radius + 0.02:
			heat[i] += dt
			calm = 0.0
			if heat[i] > 0.09:
				cut(i, q[1])
				return true
	return false


func cut(i: int, where: Vector3) -> void:
	if nb_schnitt.is_valid():
		nb_schnitt.call(self, i, where)
		return

	schnitte.push_back(where)
	var n := pts.size()
	var kick := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * 0.022
	if n - i - 1 >= 3:
		var o := Cable.new()
		o.radius = radius
		o.wall = wall
		o.has_wall = has_wall
		o.schnitte = schnitte
		o.fray_a = 1.0
		o.fray_b = fray_b
		for k in range(i + 1, n):
			o._add(pts[k], pinned[k] == 1)
			o.prev[o.prev.size() - 1] = prev[k]
			if k < n - 1:
				o.rest.push_back(rest[k])
		o.prev[0] += kick
		o.prev[1] += kick * 0.6
		get_parent().add_child(o)
		o.was_cut.connect(func(w: Vector3) -> void: was_cut.emit(w))
	was_cut.emit(where)
	if i + 1 < 3:
		queue_free()
		all.erase(self)
		return
	pts = pts.slice(0, i + 1)
	prev = prev.slice(0, i + 1)
	rest = rest.slice(0, i)
	pinned = pinned.slice(0, i + 1)
	acc = acc.slice(0, i + 1)
	heat = heat.slice(0, i + 1)
	fray_b = 1.0
	prev[i] -= kick
	prev[i - 1] -= kick * 0.6
	calm = 0.0
	_shape_changed()

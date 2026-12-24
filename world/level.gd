class_name Level
extends Node3D
## Wrack der "Anselm Frey": Hangar, Gaenge, Lager, Crewdeck, Reaktorraum, zwei Wartungsschaechte, Huelle, Truemmerfeld.

const SUN := Vector3(-0.80, 0.36, 0.42)
const NET := AABB(Vector3(2.6, -3.2, 3.6), Vector3(3.8, 3.4, 3.8))   ## Bergenetz im Hangar

var cells: Array[Builder.Cell] = []
var rooms := {}
var brackets: Array[Dictionary] = []   ## {node, loot, heat, a, b}
var flicker: Array[OmniLight3D] = []
var rng := RandomNumberGenerator.new()
var _items: Array = []
var _spin: Array = []
var _tick := 0
var _frame := 0
var ship_box := AABB(Vector3(-9, -6, -36), Vector3(37, 25, 46))
var build_ms := 0
var sight: Sight
var cutter: Cutter
var walls: Array[Wall] = []
var open_doors := false       ## Testlaeufe ohne Rosttuer
var base: Hideout
var ships: Array[Ship] = []
var player: Player
var trag: Tragwerk            ## nur Schiffe mit Gerippe
var reactor_field: Forces
var reactor_light: OmniLight3D
var _sun: DirectionalLight3D
var _outer := false

signal cable_cut(where: Vector3)
signal module_loose(l: Loot)


func _cell(n: String, a: Vector3, b: Vector3, style: String, open := Vector3.ZERO) -> void:
	var c := Builder.Cell.new(n, a, b, style, open)
	cells.push_back(c)
	rooms[n] = c.box


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	rng.seed = 73
	seed(73)
	_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	_cells()
	base = Hideout.new()
	base.cells(self)
	var none: Array[Builder.Cell] = []
	for c in cells:
		add_child(Builder.build(c, Builder.faces(cells, c, none), -1.0, rng, walls, _ribs(c.name)))
	_hull()
	base.hull(self)
	_frames()
	_furnish()
	_cables()
	_fields()
	_modules()
	_junk()
	_lights()
	_space()
	base.fill(self)
	_rust_door()
	_ships()
	_wire_lamps()
	_shadow_walls()
	sight = Sight.new()
	add_child(sight)
	sight.setup(self)
	sight.sun = _sun
	cutter = Cutter.new()
	cutter.level = self
	add_child(cutter)
	cutter.setup()
	for s in ships:
		s.enlist()
	build_ms = Time.get_ticks_msec() - t0


func _cells() -> void:
	_cell("hangar", Vector3(-7, -3.5, -8), Vector3(7, 3.5, 8), "hangar")
	_cell("tor", Vector3(-9.2, -2.5, -4.5), Vector3(-7, 2.7, 4.5), "tuer", Vector3.LEFT)
	_cell("tuer1", Vector3(-0.8, -1, -8.4), Vector3(0.8, 1, -8), "tuer")
	_cell("gang_a", Vector3(-1.2, -1.2, -24.4), Vector3(1.2, 1.2, -8.4), "gang")
	_cell("tuer_l", Vector3(-1.6, -1, -17.8), Vector3(-1.2, 1, -16.2), "tuer")
	_cell("lager", Vector3(-7.6, -1.5, -20.5), Vector3(-1.6, 1.5, -13.5), "lager")
	_cell("tuer2", Vector3(-0.8, -1, -24.8), Vector3(0.8, 1, -24.4), "tuer")
	_cell("knoten", Vector3(-2.2, -2, -29.2), Vector3(2.2, 2, -24.8), "gang")
	_cell("tuer3", Vector3(2.2, -1, -27.8), Vector3(2.6, 1, -26.2), "tuer")
	_cell("gang_b", Vector3(2.6, -1.2, -28.2), Vector3(15, 1.2, -25.8), "gang")
	_cell("tuer4", Vector3(15, -1, -27.8), Vector3(15.4, 1, -26.2), "tuer")
	_cell("crew", Vector3(15.4, -1.6, -33), Vector3(25.4, 1.6, -21), "crew")
	_cell("tuer5", Vector3(-0.8, 2, -27.8), Vector3(0.8, 2.4, -26.2), "tuer")
	_cell("steig", Vector3(-1.2, 2.4, -28.2), Vector3(1.2, 7.6, -25.8), "gang")
	_cell("tuer6", Vector3(-0.8, 7.6, -27.8), Vector3(0.8, 8, -26.2), "tuer")
	_cell("reaktor", Vector3(-6, 8, -33), Vector3(6, 17, -21), "reaktor")
	# Wartungsschacht 1: Crewdeck -> Reaktorraum
	_cell("luke1", Vector3(21.525, 1.6, -31.475), Vector3(22.475, 1.9, -30.525), "tuer")
	_cell("s1a", Vector3(21.45, 1.9, -31.55), Vector3(22.55, 6, -30.45), "schacht")
	_cell("s1b", Vector3(14.9, 4.9, -31.55), Vector3(21.45, 6, -30.45), "schacht")
	_cell("s1c", Vector3(14.9, 6, -31.55), Vector3(16, 12, -30.45), "schacht")
	_cell("s1d", Vector3(6.3, 10.9, -31.55), Vector3(14.9, 12, -30.45), "schacht")
	_cell("luke2", Vector3(6, 10.975, -31.475), Vector3(6.3, 11.925, -30.525), "tuer")
	# Wartungsschacht 2: Hangardecke -> Reaktorraum
	_cell("luke3", Vector3(3.525, 3.5, -5.475), Vector3(4.475, 3.8, -4.525), "tuer")
	_cell("s2a", Vector3(3.45, 3.8, -5.55), Vector3(4.55, 11.5, -4.45), "schacht")
	_cell("s2b", Vector3(3.45, 10.4, -13.5), Vector3(4.55, 11.5, -5.55), "schacht")
	_cell("s2c", Vector3(-2.55, 10.4, -13.5), Vector3(3.45, 11.5, -12.4), "schacht")
	_cell("s2d", Vector3(-2.55, 10.4, -20.7), Vector3(-1.45, 11.5, -13.5), "schacht")
	_cell("luke4", Vector3(-2.475, 10.475, -21), Vector3(-1.525, 11.425, -20.7), "tuer")
	# Riss in der Reaktordecke: zweiter Ausgang ins All
	_cell("leck", Vector3(1.6, 17, -31.5), Vector3(4.2, 19.4, -29.3), "tuer", Vector3.UP)


func _hull() -> void:
	var solid: Array[Builder.Cell] = [
		Builder.Cell.new("huelle_u", Vector3(-9, -5.2, -36), Vector3(28, 5.4, 10), "huelle"),
		Builder.Cell.new("huelle_o", Vector3(-8.4, 5.4, -36), Vector3(24, 19, -2.6), "huelle"),
		Builder.Cell.new("bug", Vector3(-4, -3.6, -46), Vector3(20, 11, -36), "huelle"),
		Builder.Cell.new("nase", Vector3(1, -1.6, -53), Vector3(15, 7, -46), "huelle"),
		Builder.Cell.new("heck", Vector3(-3, -3.4, 10), Vector3(22, 9, 27), "huelle"),
		Builder.Cell.new("turm", Vector3(8, 19, -30), Vector3(18, 23, -16), "huelle"),
	]
	for c in solid:
		var h := Builder.build(c, Builder.faces(solid, c, cells), 1.0, rng, walls)
		h.set_meta("draussen", true)
		add_child(h)
	_outer = true
	# Triebwerke am Heck
	for q: Vector3 in [Vector3(1.8, 0.2, 28.6), Vector3(9.5, 0.2, 28.6), Vector3(17.2, 0.2, 28.6), Vector3(9.5, 7.6, 28.6)]:
		_static("schubduese", q, Vector3.ZERO, 4.2)
		_put("triebwerksring", Vector3(q.x, q.y, 27), Vector3.BACK)
	_dress()
	for k in 9:
		_static("frachtcontainer", Vector3(-1.5 + (k % 3) * 2.6, 6.2, 0.5 + (k / 3) * 2.9), Vector3(0, 90 if k % 2 else 0, 0), 1.0, true)
	_static("j_antenne", Vector3(13, 25.4, -24), Vector3.ZERO, 14.0)
	_static("j_antenne", Vector3(10, 24.4, -19), Vector3(0, 40, 0), 9.0)
	_outer = false


## Setzt ein Anbauteil mit der Rueckseite (+Z) auf eine Huellenflaeche.
func _put(id: String, at: Vector3, out: Vector3, up := Vector3.UP, solid := true) -> void:
	if not has_mesh(id):
		return
	var d := (load("res://assets/meshes/%s.res" % id) as Mesh).get_aabb().size.z
	var n := _static(id, Vector3.ZERO, Vector3.ZERO, 1.0, solid)
	n.transform = Transform3D(Basis.looking_at(out, up), at + out * (d * 0.5 - 0.01))
	var m := Look.variant(0.16, 0.6, 0.7)
	if id == "namensschild":
		m = m.duplicate()
		m.set_shader_parameter("tint", Color(0.3, 0.16, 0.1))
	(n.get_child(n.get_child_count() - 1) as MeshInstance3D).material_override = m


## Kantenpanzer entlang einer Huellenkante. n1 und n2 sind die Richtungen der beiden Flaechen.
func _edge(from: Vector3, to: Vector3, n1: Vector3, n2: Vector3) -> void:
	if not has_mesh("kantenpanzer"):
		return
	var len_ := from.distance_to(to)
	var n := maxi(1, roundi(len_ / 6.0))
	for k in n:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/kantenpanzer.res")
		m.material_override = Look.variant(0.16, 0.6, 0.7)
		m.scale = Vector3(len_ / n / 6.0, 1, 1)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var b := _solid(m, Transform3D(Basis.looking_at(n1, n2), from.lerp(to, (k + 0.5) / n) - (n1 + n2) * 0.22))
		b.set_meta("was", "kantenpanzer")
		b.set_meta("draussen", true)


## Netz mit genauer Kollision in die Welt setzen.
func _solid(m: MeshInstance3D, xf := Transform3D.IDENTITY) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = Player.LAYER_WORLD
	b.collision_mask = 0
	var c := CollisionShape3D.new()
	c.shape = Slicer.exact(m.transform * m.mesh.get_faces())
	b.add_child(c)
	b.add_child(m)
	b.transform = xf
	add_child(b)
	return b


## Anbauten, die aus den Huellenquadern ein Schiff machen.
func _dress() -> void:
	var l := Vector3.LEFT
	var r := Vector3.RIGHT
	var u := Vector3.UP
	var f := Vector3.FORWARD
	_put("bugplatte", Vector3(8, 2.7, -53), f)
	_put("bruecke", Vector3(8, 15, -36), f)
	_put("sensorturm", Vector3(11, 23, -26), u, f)
	_put("sensorturm", Vector3(-5, 19, -8), u, f)
	_put("namensschild", Vector3(-9, 4.1, 0.6), l)
	_put("namensschild", Vector3(28, 2.8, -6), r)
	_put("namensschild", Vector3(-8.4, 16.6, -16), l)
	for z: float in [-31.0, -24.5, -11.0]:
		_put("radiator", Vector3(-8.4, 11, z), l)
	for z: float in [-31.0, -24.0, -17.0, -10.0]:
		_put("radiator", Vector3(24, 12, z), r)
	_put("rohrfeld", Vector3(-9, -3.4, -13), l)
	_put("rohrfeld", Vector3(-9, 2.6, -25), l)
	_put("rohrfeld", Vector3(-3, 3.2, 18), l)
	_put("rohrfeld", Vector3(-4, 6, -41), l)
	_put("rohrfeld", Vector3(4, 5.4, 6), u, f)
	_put("rohrfeld", Vector3(3, 12, -2.6), Vector3.BACK)
	_put("lukenfeld", Vector3(-9, 0, -20), l)
	_put("lukenfeld", Vector3(-9, 0, -31.5), l)
	_put("lukenfeld", Vector3(28, 0, -20), r)
	_put("lukenfeld", Vector3(28, 0, -28), r)
	_put("lukenfeld", Vector3(16, 13, -2.6), Vector3.BACK)
	_put("lukenfeld", Vector3(12, 5.4, -1), u, f)
	_put("dockingkragen", Vector3(-4, 1.5, -41), l)
	_put("dockingkragen", Vector3(28, 0, -12), r)
	_put("dockingkragen", Vector3(22, 3, 18), r)
	var b := Vector3.BACK
	var dn := Vector3.DOWN
	for q: Array in [[Vector3(-8.4, 19, -36), Vector3(-8.4, 19, -2.6), l, u], [Vector3(24, 19, -36), Vector3(24, 19, -2.6), r, u], [Vector3(-8.4, 19, -2.6), Vector3(24, 19, -2.6), b, u], [Vector3(-8.4, 19, -36), Vector3(24, 19, -36), f, u],
			[Vector3(-8.4, 5.6, -2.6), Vector3(-8.4, 19, -2.6), l, b], [Vector3(24, 5.6, -2.6), Vector3(24, 19, -2.6), r, b], [Vector3(-8.4, 5.6, -36), Vector3(-8.4, 19, -36), l, f],
			[Vector3(-9, -5.2, -36), Vector3(-9, -5.2, 10), l, dn], [Vector3(28, -5.2, -36), Vector3(28, -5.2, 10), r, dn], [Vector3(-9, -5.2, 10), Vector3(-9, 5.4, 10), l, b], [Vector3(-9, -5.2, -36), Vector3(-9, 5.4, -36), l, f], [Vector3(28, 5.4, -36), Vector3(28, 5.4, 10), r, u],
			[Vector3(-3, 9, 10), Vector3(-3, 9, 27), l, u], [Vector3(22, 9, 10), Vector3(22, 9, 27), r, u], [Vector3(-3, -3.4, 10), Vector3(-3, -3.4, 27), l, dn], [Vector3(-4, 11, -46), Vector3(-4, 11, -36), l, u], [Vector3(-4, -3.6, -46), Vector3(-4, 11, -46), l, f], [Vector3(-4, -3.6, -46), Vector3(-4, -3.6, -36), l, dn], [Vector3(1, 7, -53), Vector3(1, 7, -46), l, u]]:
		_edge(q[0], q[1], q[2], q[3])


func has_mesh(id: String) -> bool:
	return ResourceLoader.exists("res://assets/meshes/%s.res" % id)


func _static(id: String, at: Vector3, rot := Vector3.ZERO, scl := 1.0, solid := true) -> Node3D:
	if not has_mesh(id):
		return null
	var n: Node3D
	if solid:
		var b := StaticBody3D.new()
		b.collision_layer = Player.LAYER_WORLD
		b.collision_mask = 0
		for f in _shapes(id, scl):
			var c := CollisionShape3D.new()
			c.shape = f
			b.add_child(c)
		n = b
	else:
		n = Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % id)
	m.material_override = Look.variant(0.9)
	m.scale = Vector3.ONE * scl
	n.add_child(m)
	n.set_meta("was", id)
	n.position = at
	n.rotation_degrees = rot
	if _outer:
		n.set_meta("draussen", true)
	add_child(n)
	return n


## Grosses und Skaliertes bekommt die genaue Form des Netzes, sonst waeren Triebwerke und Kragen zugemauert.
var _forms := {}


func _shapes(id: String, scl := 1.0) -> Array[Shape3D]:
	var m: Mesh = load("res://assets/meshes/%s.res" % id)
	if scl == 1.0 and (m.get_aabb().get_longest_axis_size() < 2.5 or ResourceLoader.exists("res://assets/meshes/%s_form_0.res" % id)):
		return Loot.shapes_of(id)
	var key := "%s %.2f" % [id, scl]
	if not _forms.has(key):
		var f := m.get_faces()
		if scl != 1.0:
			f = Transform3D(Basis.from_scale(Vector3.ONE * scl), Vector3.ZERO) * f
		_forms[key] = Slicer.exact(f)
	return [_forms[key]]


func _frames() -> void:
	for q: Array in [[Vector3(0, 0, -8.2), 0], [Vector3(0, 0, -24.6), 0], [Vector3(-1.4, 0, -17), 90], [Vector3(2.4, 0, -27), 90], [Vector3(15.2, 0, -27), 90]]:
		_static("schott_rahmen", q[0], Vector3(0, q[1], 0), 1.0, false)
	for q: Array in [[Vector3(22, 1.75, -31), Vector3(90, 0, 0)], [Vector3(6.15, 11.45, -31), Vector3(0, 90, 0)], [Vector3(4, 3.65, -5), Vector3(90, 0, 0)], [Vector3(-2, 10.95, -20.85), Vector3.ZERO]]:
		_static("luke_rahmen", q[0], q[1], 1.0, false)


## Spanten geben den Gaengen Tiefe. Sie sitzen auf den Waenden und werden mit ihnen zerschnitten.
func _ribs(room: String) -> Array:
	var out := []
	for q: Array in [["gang_a", 2, 2.0, 0.09], ["gang_b", 0, 2.05, 0.09], ["steig", 1, 1.7, 0.09], ["s1a", 1, 1.0, 0.035], ["s1b", 0, 1.1, 0.035], ["s1c", 1, 1.0, 0.035], ["s1d", 0, 1.05, 0.035], ["s2a", 1, 1.0, 0.035], ["s2b", 2, 1.1, 0.035], ["s2c", 0, 1.0, 0.035], ["s2d", 2, 1.0, 0.035], ["hangar", 2, 4.0, 0.22], ["lager", 2, 2.3, 0.1]]:
		if q[0] != room:
			continue
		var b: AABB = rooms[room]
		var ax: int = q[1]
		var d: float = q[3]
		var n := maxi(1, roundi(b.size[ax] / (q[2] as float)))
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		for i in range(0, n + 1):
			if (i == 0 or i == n) and d < 0.2:
				continue
			for s: float in [-1.0, 1.0]:
				for e in 2:
					var a1 := u if e == 0 else v
					var a2 := v if e == 0 else u
					var c := b.get_center()
					c[ax] = b.position[ax] + b.size[ax] * i / n
					c[a1] += s * (b.size[a1] * 0.5 - d * 0.5)
					# keine Spanten quer durch Oeffnungen
					var probe := c
					probe[a1] += s * (d + 0.1)
					var blocked := false
					for cell in cells:
						if cell.name != room and cell.box.grow(0.12).has_point(probe):
							blocked = true
					if blocked:
						continue
					var sz := Vector3.ZERO
					sz[ax] = maxf(0.07, d * 0.8)
					sz[a1] = d
					sz[a2] = b.size[a2]
					out.push_back({"axis": a1, "s": s, "size": sz, "at": c, "col": Color("5a6064") if d < 0.2 else Color("8a7a4a")})
	return out


func _furnish() -> void:
	# Hangar
	for q: Array in [["werkbank", Vector3(-2.6, -3.0, 7.6), Vector3(0, 0, 0)], ["regal", Vector3(0.2, -2.5, 7.7), Vector3.ZERO], ["spind", Vector3(1.6, -2.55, 7.7), Vector3.ZERO], ["bordcomputer", Vector3(-4.4, -2.9, 7.7), Vector3.ZERO],
			["frachtcontainer", Vector3(5.6, -2.9, -6.4), Vector3(0, 90, 0)], ["frachtcontainer", Vector3(4.2, -2.9, -6.6), Vector3(0, 82, 0)], ["frachtcontainer", Vector3(5.2, -1.7, -6.5), Vector3(0, 97, 0)],
			["schaltkasten", Vector3(2.4, 0.4, -7.85), Vector3(0, 180, 0)], ["lueftung", Vector3(-3.4, 1.4, -7.93), Vector3(0, 180, 0)], ["lueftung", Vector3(6.93, 1.2, -2.5), Vector3(0, 90, 0)],
			["griffstange", Vector3(1.4, 0.0, -7.9), Vector3(0, 180, 90)], ["griffstange", Vector3(-1.4, 0.0, -7.9), Vector3(0, 180, 90)],
			# Gang A und Knoten
			["schaltkasten", Vector3(1.08, 0.1, -12.4), Vector3(0, 90, 0)], ["rohrbuendel", Vector3(-1.08, 0.85, -11), Vector3(0, -90, 0)], ["rohrbuendel", Vector3(-1.08, 0.85, -13), Vector3(0, -90, 0)], ["rohrbuendel", Vector3(-1.08, 0.85, -21), Vector3(0, -90, 0)],
			["griffstange", Vector3(1.12, -0.5, -18), Vector3(0, 90, 0)], ["griffstange", Vector3(1.12, -0.5, -20.4), Vector3(0, 90, 0)], ["konsole", Vector3(0, -1.45, -28.8), Vector3(0, 180, 0)],
			["griffstange", Vector3(-2.1, 0, -27), Vector3(0, -90, 90)], ["griffstange", Vector3(-1.4, 1.93, -27), Vector3(90, 90, 0)],
			# Gang B
			["rohrbuendel", Vector3(5, 0.85, -28.08), Vector3(0, 180, 0)], ["rohrbuendel", Vector3(7, 0.85, -28.08), Vector3(0, 180, 0)], ["rohrbuendel", Vector3(12, 0.85, -28.08), Vector3(0, 180, 0)], ["schaltkasten", Vector3(9.4, 0, -25.92), Vector3(0, 0, 0)],
			# Lager
			["regal", Vector3(-7.3, -0.5, -15), Vector3(0, -90, 0)], ["regal", Vector3(-7.3, -0.5, -17), Vector3(0, -90, 0)], ["regal", Vector3(-7.3, -0.5, -19), Vector3(0, -90, 0)], ["frachtcontainer", Vector3(-4.2, -0.9, -19.8), Vector3.ZERO], ["frachtcontainer", Vector3(-4.0, -0.9, -14.2), Vector3(0, 3, 0)],
			# Crewdeck
			["koje", Vector3(17, -1.1, -32.5), Vector3(0, 180, 0)], ["koje", Vector3(17, 0.1, -32.5), Vector3(0, 180, 0)], ["koje", Vector3(19.4, -1.1, -32.5), Vector3(0, 180, 0)], ["koje", Vector3(19.4, 0.1, -32.5), Vector3(0, 180, 0)],
			["spind", Vector3(15.7, -0.65, -30.6), Vector3(0, -90, 0)], ["spind", Vector3(15.7, -0.65, -29.9), Vector3(0, -90, 0)], ["kombuese", Vector3(23.2, -0.6, -21.35), Vector3.ZERO], ["kombuese", Vector3(21.3, -0.6, -21.35), Vector3.ZERO],
			["tisch", Vector3(21.6, -1.2, -24.4), Vector3.ZERO], ["stuhl", Vector3(21.2, -1.12, -25.4), Vector3(0, 180, 0)], ["stuhl", Vector3(22.2, -1.12, -23.5), Vector3.ZERO], ["konsole", Vector3(24.9, -1.05, -27.4), Vector3(0, 90, 0)], ["lueftung", Vector3(25.33, 0.6, -29.6), Vector3(0, 90, 0)],
			# Reaktorraum
			["konsole", Vector3(-5.5, 8.55, -27), Vector3(0, -90, 0)], ["schaltkasten", Vector3(-5.88, 11, -23.4), Vector3(0, -90, 0)], ["schaltkasten", Vector3(-5.88, 11, -30.6), Vector3(0, -90, 0)], ["lueftung", Vector3(5.93, 13.6, -24), Vector3(0, 90, 0)]]:
		_static(q[0], q[1], q[2])
	for z: float in [-3.0, 1.0, 5.0]:
		_static("hangartor_segment", Vector3(-7.9, 3.55, z), Vector3(90, 90, 0))
	# Trennwaende im Crewdeck
	var wall := Builder.Cell.new("wand", Vector3.ZERO, Vector3.ONE, "crew")
	for q: Array in [[Vector3(20.6, 0, -31.2), Vector3(0.16, 3.2, 3.6)], [Vector3(20.0, 0, -22.4), Vector3(0.16, 3.2, 2.8)]]:
		var b := StaticBody3D.new()
		b.collision_layer = Player.LAYER_WORLD
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = q[1]
		c.shape = s
		b.add_child(c)
		var k := MeshKit.new()
		var z0: float = (q[1] as Vector3).z
		k.mat(Color("8f836d"), 0.1, 0.6)
		for i in 2:
			for j in 2:
				k.box(Vector3(0.15, 1.57, z0 * 0.5 - 0.02), 0.02, Vector3(0, (i - 0.5) * 1.6, (j - 0.5) * z0 * 0.5))
		k.mat(Color("b5652f"), 0.1, 0.5).box(Vector3(0.17, 0.08, z0), 0.01, Vector3(0, 0.3, 0))
		var m := MeshInstance3D.new()
		m.mesh = k.commit()
		m.material_override = Look.variant(0.5)
		b.add_child(m)
		b.position = q[0]
		add_child(b)


# --- Kabelbaeume -----------------------------------------------------------------------------

func _run(from: Vector3, to: Vector3, n: int, out: Vector3, slack := 1.13, r := 0.028) -> void:
	var p := PackedVector3Array()
	for k in n + 1:
		p.push_back(from.lerp(to, float(k) / n))
	_run_pts(p, out, slack, r)


func _run_pts(p: PackedVector3Array, out: Vector3, slack := 1.13, r := 0.028) -> void:
	var c := Cable.strung(p, slack, out, r)
	c.was_cut.connect(func(w: Vector3) -> void: cable_cut.emit(w))
	add_child(c)
	if not has_mesh("kabelschelle"):
		return
	for k in p.size():
		var along := (p[mini(k + 1, p.size() - 1)] - p[maxi(k - 1, 0)]).normalized()
		var x := (along - out * along.dot(out)).normalized()
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/kabelschelle.res")
		m.material_override = Look.variant(2.0)
		m.transform = Transform3D(Basis(x, out, x.cross(out)), p[k])
		m.visibility_range_end = 22.0
		add_child(m)


func _cables() -> void:
	# Schellen sitzen etwa 6 cm vor der Wand, der Durchhang zeigt in den Raum
	_run(Vector3(0.75, 1.08, -8.9), Vector3(0.75, 1.08, -16.0), 5, Vector3.DOWN)
	_run(Vector3(0.75, 1.08, -16.4), Vector3(0.75, 1.08, -24.0), 5, Vector3.DOWN, 1.2)
	_run(Vector3(-0.35, 1.08, -9.4), Vector3(-0.35, 1.08, -15.6), 4, Vector3.DOWN, 1.1, 0.02)
	_run(Vector3(3.2, 1.08, -26.6), Vector3(9, 1.08, -26.6), 4, Vector3.DOWN, 1.18)
	_run(Vector3(9.2, 1.08, -27.3), Vector3(14.6, 1.08, -27.3), 4, Vector3.DOWN, 1.1, 0.022)
	_run(Vector3(-6.3, 3.36, -7.4), Vector3(-6.3, 3.36, 0.4), 4, Vector3.DOWN, 1.16, 0.036)
	_run(Vector3(-2, 3.36, -7), Vector3(-2, 3.36, 6.5), 5, Vector3.DOWN, 1.14, 0.036)
	_run(Vector3(1.6, 3.36, -7), Vector3(1.6, 3.36, 6.5), 5, Vector3.DOWN, 1.2, 0.03)
	_run(Vector3(16, 1.48, -23), Vector3(24.8, 1.48, -23), 5, Vector3.DOWN, 1.15)
	_run(Vector3(18.4, 1.48, -32), Vector3(18.4, 1.48, -24.4), 4, Vector3.DOWN, 1.12, 0.022)
	_run(Vector3(1.08, 2.8, -26.4), Vector3(1.08, 7.3, -26.4), 3, Vector3.LEFT, 1.15)
	_run(Vector3(-7.0, 1.38, -14), Vector3(-2.2, 1.38, -14), 3, Vector3.DOWN, 1.2, 0.024)
	_run(Vector3(15.35, 6.3, -30.56), Vector3(15.35, 11, -30.56), 4, Vector3.FORWARD, 1.06, 0.018)
	# Reaktor: schwere Straenge von der Decke zum Kern
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var d := Vector3(cos(a), 0, sin(a))
		var p := PackedVector3Array([Vector3(0, 16.86, -27) + d * 3.8, Vector3(0, 16.86, -27) + d * 2.2, Vector3(0, 14.3, -27) + d * 0.75])
		var c := Cable.strung(p, 1.16, Vector3.DOWN, 0.042)
		c.has_wall = false
		c.was_cut.connect(func(w: Vector3) -> void: cable_cut.emit(w))
		add_child(c)
	_run(Vector3(-5.86, 9.4, -22), Vector3(-5.86, 9.4, -32), 5, Vector3.RIGHT, 1.14, 0.034)
	_run(Vector3(5.86, 15, -22), Vector3(5.86, 15, -30), 4, Vector3.LEFT, 1.2, 0.034)


# --- Kraftfelder ------------------------------------------------------------------------------

func _field(kind: Forces.Kind, at: Vector3, rot: Vector3, half: Vector3, g: float, swirl := 0.0) -> Forces:
	var f := Forces.make(kind, Transform3D(Basis.from_euler(rot * PI / 180.0), at), half, g)
	f.swirl = swirl
	add_child(f)
	var p := GPUParticles3D.new()
	p.amount = 46 if kind != Forces.Kind.TURBULENCE else 24
	p.lifetime = 2.2
	p.preprocess = 2.0
	p.visibility_aabb = AABB(-half * 1.3, half * 2.6)
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = half * 0.92
	m.gravity = Vector3.ZERO
	match kind:
		Forces.Kind.GRAVITY: m.gravity = Vector3(0, -g * 0.42, 0)
		Forces.Kind.JET: m.gravity = Vector3(0, 0, -g * 0.9)
		Forces.Kind.RADIAL:
			m.radial_accel_min = -g * 0.5
			m.radial_accel_max = -g * 0.35
			m.tangential_accel_min = swirl * 0.6
			m.tangential_accel_max = swirl
	m.scale_min = 0.5
	m.scale_max = 1.3
	if kind == Forces.Kind.GRAVITY or kind == Forces.Kind.JET:
		m.gravity = f.global_basis * m.gravity
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.013, 0.013)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.albedo_color = Color(1.0, 0.8, 0.45, 0.6) if kind == Forces.Kind.GRAVITY else Color(0.6, 0.85, 1.0, 0.5)
	q.material = qm
	p.draw_pass_1 = q
	p.local_coords = kind == Forces.Kind.RADIAL
	f.add_child(p)
	return f


func _fields() -> void:
	reactor_field = _field(Forces.Kind.RADIAL, Vector3(0, 12.2, -27), Vector3.ZERO, Vector3(5.8, 4.2, 5.8), 1.5, 0.75)
	_field(Forces.Kind.JET, Vector3(2.9, 16.4, -30.4), Vector3(90, 0, 0), Vector3(1.5, 1.4, 3.2), 5.0)
	_field(Forces.Kind.TURBULENCE, Vector3(0, 5, -27), Vector3.ZERO, Vector3(1.3, 2.7, 1.3), 2.2)
	_field(Forces.Kind.TURBULENCE, Vector3(-9, 0, 0), Vector3.ZERO, Vector3(3, 3, 4.5), 1.0)


# --- Module mit Halterungen --------------------------------------------------------------------

func module(id: String, title: String, kg: float, value: int, at: Vector3, rot: Vector3, corners: Array, info := "", field: Forces = null, bracket := "halterung", box := Vector3.ZERO, parent: Node3D = null) -> Loot:
	if parent == null:
		parent = self

	if not has_mesh(id):
		if field:
			field.queue_free()
		return null
	var l := Loot.make(id, title, kg, value, info)
	l.is_module = true
	l.position = at
	l.rotation_degrees = rot
	l.field = field
	if box != Vector3.ZERO:
		var bs := BoxShape3D.new()
		bs.size = box
		l.forms = [bs]
	for c: Vector3 in corners:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % bracket) if has_mesh(bracket) else BoxMesh.new()
		m.material_override = Look.variant(2.0)
		var b := Basis.from_euler(rot * PI / 180.0)
		m.transform = Transform3D(b * Basis(Vector3.UP, atan2(c.x, c.z)), at + b * c)
		parent.add_child(m)
		l.mounts.push_back(m)
		brackets.push_back({"node": m, "loot": l, "heat": 0.0})
	l.came_loose.connect(func(x: Loot) -> void: module_loose.emit(x))
	parent.add_child(l)
	return l


## Erstes Hindernis und Tutorial: zugerostete Tuer mit drei Scharnieren.
func _rust_door() -> void:
	if open_doors or not has_mesh("rosttuer"):
		return
	var l := module("rosttuer", "Zugerostete Tür", 38, 12, Vector3(0, 0, -8.18), Vector3(0, 180, 0), [Vector3(0.72, 0.66, -0.1), Vector3(0.72, 0, -0.1), Vector3(0.72, -0.66, -0.1)], "", null, "rosttuer_scharnier", Vector3(1.54, 1.92, 0.12))
	l.came_loose.connect(func(x: Loot) -> void: x.linear_velocity = Vector3(0.05, 0, 0.45))


# --- Freifliegende Schiffe -----------------------------------------------------------------------

## Bauplan, Name, Bahnmitte, Bahnradien, Tempo, Startwinkel
const LANES := [["frachter", "Freier Frachter K-47", Vector3(10, 26, -8), Vector3(62, 9, 78), 4.2, 2.75], ["schlepper", "Schlepper MU-87", Vector3(4, -46, 4), Vector3(74, 5, 60), 3.0, 2.2], ["kreuz", "Bergungskreuz KX-4", Vector3(-6, 8, -12), Vector3(58, -20, 96), 5.0, 4.1]]


## Liegt ein Brocken mit Radius r auf einer Flugbahn?
func _on_lane(at: Vector3, r: float) -> bool:
	for q: Array in LANES:
		for k in 72:
			var a := TAU * k / 72.0
			if at.distance_to(q[2] + Vector3(cos(a), sin(a * 2.0), sin(a)) * (q[3] as Vector3)) < r + 12.0:
				return true
	return false


func _ships() -> void:
	for q: Array in LANES:
		var s := Ship.make(self, q[0], q)
		add_child(s)
		s.build()
		ships.push_back(s)


func _modules() -> void:
	# Schwerkraftplatten: solange sie haengen, ziehen sie. Abtrennen schaltet das Feld aus.
	var q := [Vector3(0.82, 0, 0.6), Vector3(-0.82, 0, 0.6), Vector3(0.82, 0, -0.6), Vector3(-0.82, 0, -0.6)]
	module("schwerkraftplatte", "Schwerkraftplatte (defekt)", 26, 340, Vector3(8.4, 0, -28.1), Vector3(90, 0, 0), q, "Zieht zur Seite. Abtrennen schaltet sie ab.", _field(Forces.Kind.GRAVITY, Vector3(8.4, 0, -27), Vector3(90, 0, 0), Vector3(2.2, 1.2, 1.2), 3.4))
	module("schwerkraftplatte", "Schwerkraftplatte (verpolt)", 26, 340, Vector3(17.8, 1.52, -26.6), Vector3(180, 0, 0), q, "Zieht zur Decke.", _field(Forces.Kind.GRAVITY, Vector3(17.8, 0, -26.6), Vector3(180, 0, 0), Vector3(1.9, 1.6, 2.2), 2.6))
	module("schwerkraftplatte", "Schwerkraftplatte", 26, 340, Vector3(22.8, -1.52, -28), Vector3.ZERO, q, "Laeuft noch mit halber Kraft.", _field(Forces.Kind.GRAVITY, Vector3(22.8, 0, -28), Vector3.ZERO, Vector3(2.4, 1.6, 2.2), 2.6))
	module("batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(-5.6, 9.0, -31.6), Vector3(0, 40, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Energie fuer dein eigenes Schiff.")
	module("batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(-1.86, -1.4, -25.4), Vector3(0, 90, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Energie fuer dein eigenes Schiff.")
	module("navcomputer", "Vektra Navigationscomputer NC-1", 9, 380, Vector3(24.95, 0.55, -25.2), Vector3(0, 90, 0), [Vector3(0.26, 0, 0.16), Vector3(-0.26, 0, 0.16)], "Ohne ihn fliegst du blind.")
	module("tank", "Treibstofftank", 38, 260, Vector3(5.9, -0.6, -1.8), Vector3(0, 0, 0), [Vector3(0.05, 0.52, 0.6), Vector3(0.05, 0.52, -0.6), Vector3(0.05, -0.52, 0.6), Vector3(0.05, -0.52, -0.6)], "Halb voll. Vorsicht mit dem Strahl.")
	module("schubduese", "HBS Schubdüse SD-10", 30, 480, Vector3(-3.8, -2.7, -6.9), Vector3(0, 0, 0), [Vector3(0.36, 0.34, -0.25), Vector3(-0.36, 0.34, -0.25)], "Das wichtigste Teil fuer den Heimweg.")
	module("cockpit", "Cockpitkanzel", 55, 620, Vector3(-3.6, 1.2, 3.4), Vector3(0, 90, 0), [Vector3(1.0, 0.7, 0.6), Vector3(-1.0, 0.7, 0.6), Vector3(1.0, 0.7, -0.6), Vector3(-1.0, 0.7, -0.6)], "Hier sitzt spaeter der Bordcomputer.")
	module("reaktor", "Asterion Kompaktreaktor KR-0", 60, 650, Vector3(0, 13, -27), Vector3.ZERO, [Vector3(0.8, 1.15, 0), Vector3(-0.8, 1.15, 0), Vector3(0, 1.15, 0.8), Vector3(0, 1.15, -0.8)], "Noch warm. Der Sog kommt von hier.")
	# Aufhaengung des Reaktors
	var k := MeshKit.new()
	k.mat(Color("5a6064"), 0.6, 0.45)
	for a in 4:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 4)
		k.tube(PackedVector3Array([Vector3(0, 14.2, -27) + d * 0.86, Vector3(0, 17, -27) + d * 2.0]), 0.06, 10)
	k.push(Vector3(0, 14.2, -27)).torus(0.86, 0.06, 32, 10).pop()
	k.mat(Color("d9b44a"), 0.2, 0.5).push(Vector3(0, 11.2, -27)).torus(2.4, 0.05, 48, 8).pop()
	k.mat(Color("5a6064"), 0.6, 0.45)
	for a in 4:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * (a + 0.5) / 4)
		k.tube(PackedVector3Array([Vector3(0, 11.2, -27) + d * 2.4, Vector3(0, 8, -27) + d * 3.0]), 0.045, 10)
	var mr := MeshInstance3D.new()
	mr.mesh = k.commit()
	mr.material_override = Look.variant(0.8)
	_solid(mr).set_meta("mitte", Vector3(0, 12, -27))
	k = MeshKit.new()
	# Bergenetz: Rahmen aus Rohren
	k.mat(Color("d0632f"), 0.2, 0.5)
	for e in 12:
		var ax := e / 4
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		var a := NET.position
		a[u] += NET.size[u] * float(e % 4 % 2)
		a[v] += NET.size[v] * float(e % 4 / 2)
		var b := a
		b[ax] += NET.size[ax]
		k.tube(PackedVector3Array([a, b]), 0.035, 10)
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = Look.variant(0.8)
	_solid(m).set_meta("mitte", NET.get_center())


# --- Ramsch -----------------------------------------------------------------------------------------

func _junk() -> void:
	var by_id := {}
	for d: Dictionary in _items:
		if has_mesh(d.id):
			by_id[d.id] = d
	var kinds := {"persoenlich": [], "elektronik": [], "mechanik": [], "container": [], "rest": []}
	for id: String in by_id:
		var c: String = by_id[id].kategorie
		(kinds[c] if kinds.has(c) else kinds.rest).push_back(by_id[id])
	for q: Array in [["hangar", 16, ["mechanik", "container", "rest"]], ["gang_a", 11, ["elektronik", "container", "persoenlich"]], ["lager", 24, ["container", "mechanik", "rest", "elektronik"]],
			["knoten", 5, ["elektronik", "mechanik"]], ["gang_b", 9, ["elektronik", "persoenlich", "mechanik"]], ["crew", 24, ["persoenlich", "persoenlich", "container", "elektronik"]],
			["steig", 4, ["mechanik", "elektronik"]], ["reaktor", 15, ["mechanik", "elektronik", "rest"]], ["s1b", 2, ["mechanik"]], ["s1d", 2, ["elektronik"]], ["s2b", 2, ["mechanik"]], ["s2c", 1, ["container"]]]:
		var b: AABB = (rooms[q[0]] as AABB).grow(-0.42 if (rooms[q[0]] as AABB).size.y > 1.3 else -0.3)
		for k: int in q[1]:
			var pool: Array = kinds[q[2][rng.randi() % (q[2] as Array).size()]]
			if pool.is_empty():
				continue
			var d: Dictionary = pool[rng.randi() % pool.size()]
			var at := b.position + b.size * Vector3(rng.randf(), rng.randf(), rng.randf())
			while NET.grow(0.6).has_point(at):
				at = b.position + b.size * Vector3(rng.randf(), rng.randf(), rng.randf())
			drop_item(d, at)


func drop_item(d: Dictionary, at: Vector3) -> Loot:
	var l := Loot.make(d.id, d.name, d.gewicht, int(d.wert), d.beschreibung)
	l.position = at
	l.rotation = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
	l.linear_velocity = Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.09
	l.angular_velocity = Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.5
	add_child(l)
	return l


# --- Licht ----------------------------------------------------------------------------------------------

func _lamp(at: Vector3, rot: Vector3, c: Color, e: float, r: float, broken := false, mesh := true) -> OmniLight3D:
	var body: Node3D = null
	if mesh:
		body = _static("lampe_lang", at, rot, 1.0, false)
	var o := OmniLight3D.new()
	o.position = at + Basis.from_euler(rot * PI / 180.0) * Vector3(0, -0.45, 0)
	o.light_color = c
	o.light_energy = e
	o.omni_range = r
	o.omni_attenuation = 1.25
	o.light_specular = 0.6
	o.distance_fade_enabled = true
	o.distance_fade_begin = 32.0
	o.distance_fade_length = 8.0
	o.set_meta("e", e)
	add_child(o)
	if broken:
		flicker.push_back(o)
	if body:
		body.set_meta("licht", o)
	return o


## Einzeln gesetzte Leuchten kennen ihr Licht: wer sie abreisst oder zerschneidet, macht es aus.
func _wire_lamps() -> void:
	var lights := get_children().filter(func(n: Node) -> bool: return n is OmniLight3D)
	for n in get_children():
		if n.has_meta("licht") or not ["grubenlampe", "warnlampe", "g_deckenleuchte"].has(n.get_meta("was", "")):
			continue
		for o: OmniLight3D in lights:
			if o.position.distance_to((n as Node3D).position) < 0.95:
				n.set_meta("licht", o)
				break


func _lights() -> void:
	var cool := Color(0.82, 0.92, 1.0)
	var warm := Color(1.0, 0.82, 0.6)
	var teal := Color(0.45, 0.95, 0.92)
	var amber := Color(1.0, 0.55, 0.2)
	_lamp(Vector3(0, 3.42, -4), Vector3.ZERO, cool, 4.2, 11.0)
	_lamp(Vector3(3.5, 3.42, 4), Vector3.ZERO, cool, 4.2, 11.0)
	_lamp(Vector3(-4, 3.42, 5), Vector3(0, 90, 0), warm, 2.6, 8.5, true)
	_lamp(Vector3(0.2, 1.14, -11.2), Vector3(0, 90, 0), cool, 1.4, 5.5)
	_lamp(Vector3(0.2, 1.14, -17), Vector3(0, 90, 0), cool, 1.4, 5.5, true)
	_lamp(Vector3(0.2, 1.14, -22), Vector3(0, 90, 0), cool, 1.3, 5.5)
	_lamp(Vector3(-4.4, 1.44, -17), Vector3.ZERO, warm, 1.7, 7.0)
	_lamp(Vector3(-1.4, 1.94, -26), Vector3(0, 90, 0), teal, 1.5, 6.0)
	_lamp(Vector3(5.4, 1.14, -27), Vector3.ZERO, cool, 1.2, 5.5, true)
	_lamp(Vector3(12, 1.14, -27), Vector3.ZERO, cool, 1.4, 5.5)
	_lamp(Vector3(17.6, 1.54, -29.6), Vector3.ZERO, warm, 1.7, 6.5)
	_lamp(Vector3(22.6, 1.54, -24.6), Vector3.ZERO, warm, 1.9, 7.0)
	_lamp(Vector3(23, 1.54, -30), Vector3(0, 90, 0), warm, 1.3, 6.0, true)
	_lamp(Vector3(0, 5, -28.14), Vector3(-90, 0, 0), teal, 1.2, 5.0)
	for q: Vector3 in [Vector3(22, 5.5, -31), Vector3(17, 5.5, -31), Vector3(15.45, 9, -31), Vector3(10, 11.5, -31), Vector3(4, 7, -5), Vector3(4, 11, -9), Vector3(0, 11, -13), Vector3(-2, 11, -17)]:
		_static("warnlampe", q + Vector3(0, 0.42, 0) if q.y != 9.0 and q.y != 7.0 else q + Vector3(0.45, 0, 0), Vector3(180, 0, 0) if q.y != 9.0 and q.y != 7.0 else Vector3(0, 0, 90), 1.0, false)
		_lamp(q, Vector3.ZERO, amber, 0.8, 3.6, false, false)
	# Reaktor: tuerkises Glimmen aus dem Kern, warmes Randlicht
	reactor_light = _lamp(Vector3(0, 12.9, -27), Vector3.ZERO, teal, 5.0, 12.0, false, false)
	_lamp(Vector3(-4.6, 8.7, -30), Vector3(180, 0, 0), amber, 1.5, 6.5, true, false)
	_lamp(Vector3(4.6, 8.7, -23), Vector3(180, 0, 0), amber, 1.2, 6.0, false, false)
	for n: String in ["hangar", "gang_a", "lager", "knoten", "gang_b", "crew", "reaktor", "b_raum", "b_flur", "b_kueche", "b_funk", "b_eck", "b_o_flur", "b_o_wasch", "b_o_wohn", "b_o_ausguck"]:
		var b: AABB = rooms[n]
		var p := ReflectionProbe.new()
		p.position = b.get_center() + Vector3(0.3, 0.2, 0.3)
		p.size = b.size + Vector3.ONE * 0.5
		p.box_projection = true
		p.interior = true
		p.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		p.ambient_color = Color(0.62, 0.72, 0.85) if n != "crew" and n != "lager" and not n.begins_with("b_") else Color(0.85, 0.76, 0.64)
		p.ambient_color_energy = 0.34
		p.max_distance = 30.0
		p.intensity = 0.8
		add_child(p)
	var sun := DirectionalLight3D.new()
	sun.look_at_from_position(SUN * 10.0, Vector3.ZERO, Vector3.UP)
	sun.light_color = Color(1.0, 0.94, 0.86)
	sun.light_energy = 2.6
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 70.0
	sun.directional_shadow_split_1 = 0.22
	sun.shadow_normal_bias = 2.6
	sun.shadow_bias = 0.12
	sun.shadow_blur = 1.4
	add_child(sun)
	_sun = sun


# --- Truemmerfeld --------------------------------------------------------------------------------------------

func _space() -> void:
	var keep := ship_box.grow(9.0).merge(AABB(Vector3(-6, -6, -56), Vector3(30, 20, 90)))
	var n := 0
	# grosse Brocken mit echter Kollision
	for k in 200:
		if n >= 16 or not has_mesh("asteroid_1"):
			break
		var d := Vector3(rng.randfn(), rng.randfn() * 0.6, rng.randfn()).normalized()
		var at := Vector3(6, 4, -12) + d * rng.randf_range(38, 105)
		var s := rng.randf_range(0.7, 2.4)
		if keep.grow(s * 8.0).has_point(at) or at.distance_to(Hideout.AT) < 24.0 + s * 8.0 or Hideout.TRACT.grow(6.0 + s * 8.0).has_point(at - Hideout.AT) or _on_lane(at, s * 7.5):
			continue
		n += 1
		var b := StaticBody3D.new()
		b.collision_layer = Player.LAYER_WORLD
		b.collision_mask = 0
		var id := "asteroid_%d" % (n % 6 + 1)
		var c := CollisionShape3D.new()
		var sh: ConcavePolygonShape3D = (load("res://assets/meshes/%s_form.res" % id) as ConcavePolygonShape3D).duplicate()
		var f := sh.get_faces()
		for i in f.size():
			f[i] *= s
		sh.set_faces(f)
		c.shape = sh
		b.add_child(c)
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % id)
		m.scale = Vector3.ONE * s
		m.material_override = Look.variant(0.22, 0.35, 0.0)
		b.add_child(m)
		b.transform = Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU), at)
		b.set_meta("draussen", true)
		add_child(b)
	# mittlere und kleine Brocken, abgerissene Schiffsteile: frei treibend und anstossbar
	for k in 34:
		var id: String = ["brocken_%d" % (k % 5 + 1), "splitter_%d" % (k % 4 + 1), "truemmer_%d" % (k % 5 + 1)][k % 3]
		if not has_mesh(id):
			continue
		var at := Vector3(-24, 1, 2) + Vector3(rng.randfn() * 9, rng.randfn() * 6, rng.randfn() * 16)
		if ship_box.grow(2.5).has_point(at) or at.distance_to(Hideout.AT) < 20.0 or Hideout.TRACT.grow(3.0).has_point(at - Hideout.AT):
			continue
		var names := {"b": "Asteroidenbrocken", "s": "Gesteinssplitter", "t": "Wrackteil"}
		var kg: float = {"b": 900.0, "s": 16.0, "t": 140.0}[id[0]]
		var l := Loot.make(id, names[id[0]], kg, {"b": 0, "s": 3, "t": 45}[id[0]], "Treibt im Friedhof.")
		l.is_module = true
		l.position = at
		l.rotation = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
		l.linear_velocity = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.07
		l.angular_velocity = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.05
		add_child(l)
	# ferner Guertel als Instanzen
	for v in 3:
		var src := "splitter_%d" % (v + 1)
		if not has_mesh(src):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = load("res://assets/meshes/%s.res" % src)
		mm.instance_count = 230
		for k in 230:
			var a := rng.randf() * TAU
			var r := rng.randf_range(120, 420)
			var at := Vector3(cos(a) * r, rng.randfn() * 22.0 + sin(a) * r * 0.22, sin(a) * r)
			mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU).scaled(Vector3.ONE * (3.0 + pow(rng.randf(), 5.0) * 42.0)), at))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Look.variant(0.4, 0.35, 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("draussen", true)
		add_child(mi)


# --- Laufend ------------------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_tick += 1
	Forces.clock += dt
	for l in Loot.all:
		if l.freeze:
			continue
		if l.sleeping and (_tick + l.get_index()) % 30 != 0:
			continue
		var a := Forces.accel_at(l.global_position)
		if a.length_squared() > 0.01:
			l.apply_central_force(a * l.mass)
		if l.vent.length_squared() > 1.0: # austretendes Gas schiebt das Teil an
			l.apply_central_force(l.global_basis * l.vent)
			l.vent = l.vent.lerp(Vector3.ZERO, dt * 0.7)


## Einfache unsichtbare Flaechen werfen den Sonnenschatten. Nach einem Schnitt faellt Licht durchs Loch.
var _shades := {}
var _shade_mat: StandardMaterial3D


func _shadow_walls() -> void:
	_shade_mat = StandardMaterial3D.new()
	_shade_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for w in walls:
		if w.ship == null and not _shades.has(w.cell):
			var m := MeshInstance3D.new()
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			m.material_override = _shade_mat
			m.set_meta("sonne", true)
			add_child(m)
			_shades[w.cell] = m
			shade(w.cell)


func shade(cell: String) -> void:
	if not _shades.has(cell):
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for w in walls:
		if w.cell != cell:
			continue
		for z: Array in w.area():
			for i: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(w.frame * Vector3(z[i].x, z[i].y, -0.1))
	(_shades[cell] as MeshInstance3D).mesh = st.commit()
	_block(cell)


## Dieselben Flaechen verdecken alles, was dahinter liegt: es wird gar nicht erst gezeichnet.
var _blinds := {}


func _block(cell: String) -> void:
	if not _blinds.has(cell):
		var n := OccluderInstance3D.new()
		n.occluder = ArrayOccluder3D.new()
		add_child(n)
		_blinds[cell] = n
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for w in walls:
		if w.cell != cell:
			continue
		for z: Array in w.area():
			var o := v.size()
			for i in 4:
				v.push_back(w.frame * Vector3(z[i].x, z[i].y, -0.1))
			ix.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	(_blinds[cell].occluder as ArrayOccluder3D).set_arrays(v, ix)


func _process(_dt: float) -> void:
	_frame += 1
	sight.update(get_viewport().get_camera_3d().global_position)
	sight.update_loot(_frame)
	for o in flicker:
		if randf() < 0.05:
			o.light_energy = float(o.get_meta("e")) * (randf_range(0.15, 0.5) if randf() < 0.3 else randf_range(0.85, 1.05))

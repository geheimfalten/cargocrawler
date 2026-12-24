class_name Werft
extends Level
## Ein Schiff mit Gerippe, gebaut aus einem Bauplan: Huellenfelder auf Spanten, Raumkaesten an Halterungen, dazwischen Leitungen.
## Der Zwischenraum heisst "zw" und ist ein eigener Raum.

const RICHTUNG := {"oben": Vector3.UP, "unten": Vector3.DOWN, "backbord": Vector3.LEFT, "steuerbord": Vector3.RIGHT, "bug": Vector3.FORWARD, "heck": Vector3.BACK}
const WARM := Color(1.0, 0.84, 0.64)
const KUEHL := Color(0.84, 0.93, 1.0)

var schiff := "bauart_a"
var plan: Bauplan
var netz: Netz
var start := Vector3.ZERO
var pulte: Array[Dictionary] = []     ## {node, geraet}
var stoerung: Array = []
var dinge := {}                       ## "id|raum" -> Knoten
var spanten := {}                     ## s -> vier Viertel
var decks := {}                       ## s -> Decktraeger
var kran: Ship                        ## nur Traeger des Laufkrans
var _balken: Array = []               ## [Laengstraeger, s0, s1, x, y]
var _lampen := {}                     ## Raum -> [[Licht, Netz]]
var _felder: Array = []


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	rng.seed = 73
	seed(73)
	_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	plan = Bauplan.lade(schiff)
	trag = Tragwerk.new()
	trag.level = self
	netz = Netz.new()
	netz.level = self
	add_child(netz)
	start = plan.v(plan.d.start)
	_cells()
	_kaesten()
	_gerippe()
	_haut()
	_geraete_teile()
	_leitungen()
	_moebel()
	_junk()
	_lights()
	_space()
	_shadow_walls()
	sight = Sight.new()
	add_child(sight)
	sight.offen = plan.d.has("offen")
	sight.setup(self)
	sight.sun = _sun
	cutter = Cutter.new()
	cutter.level = self
	add_child(cutter)
	cutter.setup()
	_netz()
	if kran:
		kran.arm.enlist()
	build_ms = Time.get_ticks_msec() - t0


# --- Raeume ---------------------------------------------------------------------------------------

func _q(q: Array, at: int, n: String, stil: String, offen := Vector3.ZERO) -> void:
	var b := plan.box(q, at)
	_cell(n, b.position, b.end, stil, offen)


func _cells() -> void:
	for q: Array in plan.d.raeume:
		_q(q, 2, q[0], q[8])
	var k := 0
	for q: Array in plan.d.tueren:
		_q(q, 0, "tuer_%d" % k, "tuer")
		k += 1
	for q: Array in plan.d.luken:
		_q(q, 1, q[0], "tuer", RICHTUNG[q[7]])
	for q: Array in plan.d.oeffnungen:
		_q(q, 1, q[0], "tuer", RICHTUNG[q[7]])
	var f: Array = plan.d.form
	var n := 0
	for q: Array in plan.d.get("zw", [[plan.spanten[0], float(f[-1][0]) - 0.5]]):
		var r0 := plan.ring((float(q[0]) + float(q[1])) * 0.5, plan.innen(0))
		var c := Builder.Cell.new("zw" if n == 0 else "zw%d" % n, plan.p(r0[3].x, r0[5].y, q[1]), plan.p(r0[0].x, r0[1].y, q[0]), "zw")
		c.frei = true
		cells.push_back(c)
		rooms[c.name] = c.box
		n += 1
	var w := plan.form(float(f[-1][0]) * 0.3)
	ship_box = AABB(plan.p(-w[0] - 1.0, -w[1] - 1.0, float(f[-1][0]) + 3.0), Vector3(w[0] * 2.0 + 2.0, w[1] * 2.0 + 2.0, float(f[-1][0]) + 9.0))


func _kaesten() -> void:
	var innen: Array[Builder.Cell] = []
	for c in cells:
		if not c.frei:
			innen.push_back(c)
	var none: Array[Builder.Cell] = []
	for c in innen:
		add_child(Builder.build(c, Builder.faces(innen, c, none), -1.0, rng, walls))
	var aussen: Array[Builder.Cell] = []
	for q: Array in plan.d.kaesten:
		var b := plan.box(q)
		aussen.push_back(Builder.Cell.new("kasten_%d" % aussen.size(), b.position, b.end, "kasten"))
	for c in aussen:
		var n0 := walls.size()
		var h := Builder.build(c, Builder.faces(aussen, c, innen), 1.0, rng, walls)
		h.set_meta("raum", "zw")
		add_child(h)
		for k in range(n0, walls.size()):
			walls[k].raum = "zw"


# --- Gerippe und Huelle ---------------------------------------------------------------------------

## Teil aus einem Baukasten-Netz, Mitte bei at. raum: "zw" oder "#haut"
func teil(k: MeshKit, at: Vector3, was: String, raum: String, form: Shape3D = null, mat: Material = null) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = Player.LAYER_WORLD
	b.collision_mask = 0
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = mat if mat else Look.variant(0.3, 0.5, 0.6)
	var c := CollisionShape3D.new()
	c.shape = form if form else Slicer.exact(m.mesh.get_faces())
	b.add_child(c)
	b.add_child(m)
	b.position = at
	b.set_meta("was", was)
	b.set_meta("raum", raum)
	add_child(b)
	return b


func _gerippe() -> void:
	var luecken := {}
	for q: Array in plan.d.get("spant_luecken", []):
		luecken["%.1f %d" % [q[0], q[1]]] = true
	var ohne := {}
	for q: Array in plan.d.get("spant_ohne", []):
		for t in q[1]:
			ohne["%.1f %d" % [q[0], t]] = true
	for s in plan.spanten:
		var viertel: Array[Node3D] = []
		for t in 4:
			var r := plan.ring(s, plan.innen(s) - 0.3)
			var at := plan.p([r[0].x, r[7].x, r[4].x, r[3].x][t], [r[0].y, r[7].y, r[4].y, r[3].y][t], s)
			if ohne.has("%.1f %d" % [s, t]):
				viertel.push_back(null)
				continue
			viertel.push_back(teil(plan.spant(s, t, at, 2.75 if luecken.has("%.1f %d" % [s, t]) else 0.0), at, "spant", "zw"))
		spanten[s] = viertel
		for t in 4:
			if t in [1, 3] and luecken.has("%.1f 3" % s) and t == 3 or t == 2 and luecken.has("%.1f 2" % s):
				continue # an der Toroeffnung stossen die Viertel nicht aneinander
			if viertel[t] == null or viertel[(t + 1) % 4] == null:
				continue
			var r := plan.ring(s, plan.innen(s) - 0.3)
			var y := plan.form(s)[3]
			trag.tie(viertel[t], viertel[(t + 1) % 4], [plan.p(r[0].x, y, s), plan.p(0, r[5].y, s), plan.p(r[3].x, y, s), plan.p(0, r[1].y, s)][t])
	for s: float in plan.d.get("deck", []):
		var x := plan.form(s)[0] - plan.innen(s) + 0.06
		var k := MeshKit.new()
		k.mat(Bauplan.STAHL, 0.55, 0.45).box(Vector3(x * 2.0, 0.34, 0.12), 0.01)
		for y: float in [-0.17, 0.17]:
			k.box(Vector3(x * 2.0, 0.05, 0.3), 0.008, Vector3(0, y, 0))
		var b := teil(k, plan.p(0, 0, s), "decktraeger", "zw")
		decks[s] = b
		for q: float in [-1.0, 1.0]:
			trag.tie(b, spanten[s][0 if q > 0 else 3], plan.p(q * x, 0, s))
	# Laengstraeger in den Kanten und unter Dach und Boden
	var laengs := []
	for i in 8:
		laengs.push_back(func(s: float) -> Vector2: return plan.ring(s, Bauplan.BLECH + 0.24)[i])
	for q: Array in plan.d.get("laengs", []):
		laengs.push_back(func(_s: float) -> Vector2: return Vector2(q[0], q[1]))
	for i in laengs.size():
		var vor: Node3D = null
		var k0 := 0
		var ende := plan.spanten.size() - 1
		while k0 < ende:
			var k1 := mini(k0 + (1 if k0 == 0 or k0 >= ende - 2 else 2), ende)
			var s0: float = plan.spanten[k0]
			var s1: float = plan.spanten[k1]
			var u: Vector2 = laengs[i].call(s0)
			var w: Vector2 = laengs[i].call(s1)
			if i >= 8 and absf(w.y) > minf(plan.form(s1)[1] + signf(w.y) * plan.form(s1)[3], plan.form(s0)[1] + signf(w.y) * plan.form(s0)[3]) - 0.3:
				vor = null
				k0 = k1
				continue # hier ist der Rumpf zu flach
			var a := plan.p(u.x, u.y, s0)
			var b := plan.p(w.x, w.y, s1)
			var c := (a + b) * 0.5
			var n := teil(Bauplan.traeger(a, b, 0.2, 0.22, c), c, "laengstraeger", "zw")
			_balken.push_back([n, s0, s1, u.x, u.y])
			for k in range(k0, k1 + 1):
				var e := a.lerp(b, inverse_lerp(s0, s1, plan.spanten[k]))
				if _viertel(plan.spanten[k], e):
					trag.tie(n, _viertel(plan.spanten[k], e), e)
			if vor:
				trag.tie(n, vor, a)
			vor = n
			k0 = k1
	for q: Array in plan.d.get("platten", []): # Deck einer offenen Bucht
		var b := plan.box(q)
		var k := MeshKit.new()
		k.mat(Color("6f7d82"), 0.45, 0.6).box(b.size, 0.02)
		k.mat(Color("d9a92e"), 0.1, 0.6)
		for x: float in [-1.0, 1.0]:
			k.box(Vector3(0.18, 0.012, b.size.z - 0.2), 0.002, Vector3(x * (b.size.x * 0.5 - 0.3), b.size.y * 0.5 + 0.004, 0))
		trag.tie(teil(k, b.get_center(), "buchtdeck", "zw"), null, b.get_center())
	_halterungen()


func _viertel(s: float, e: Vector3) -> Node3D:
	return spanten[s][(0 if e.y >= 0.0 else 1) if e.x >= 0.0 else (3 if e.y >= 0.0 else 2)]


## Zwischen Raumkasten und Gerippe, an jedem Spant: oben, unten und seitlich.
func _halterungen() -> void:
	for q: Array in plan.d.kaesten:
		var b := plan.box(q)
		if b.size.x < 0.75 * plan.form((float(q[2]) + float(q[5])) * 0.5)[0] or b.size.z < 1.6:
			continue
		var h := b.size.x * 0.5
		var mx := b.get_center().x
		for s in plan.spanten:
			if s < float(q[2]) + 0.35 or s > float(q[5]) - 0.35:
				continue
			var r := plan.ring(s, plan.innen(s))
			var y0: float = q[1]
			var y1: float = q[4]
			for x: float in [mx - h * 0.63, mx + h * 0.34]:
				if decks.has(s) and y0 > 0.0:
					_halter(plan.p(x, y0, s), plan.p(x, 0.2, s), decks[s])
				elif y0 < 0.0:
					_halter(plan.p(x, y0, s), plan.p(x, r[5].y, s), _viertel(s, plan.p(x, -1, s)))
				if decks.has(s) and y1 < 0.0:
					_halter(plan.p(x, y1, s), plan.p(x, -0.2, s), decks[s])
				elif y1 > 0.0:
					_halter(plan.p(x, y1, s), plan.p(x, r[1].y, s), _viertel(s, plan.p(x, 1, s)))
			var y := (y0 + y1) * 0.5
			for z: float in [-1.0, 1.0]:
				var luecke := z < 0.0 and (plan.d.get("spant_luecken", []) as Array).any(func(e: Array) -> bool: return is_equal_approx(e[0], s))
				if absf(r[0].x - h) < 2.0 and not luecke:
					_halter(plan.p(mx + z * h, y, s), plan.p(z * r[0].x, y, s), _viertel(s, plan.p(z, y if absf(y) > 0.1 else 0.1, s)))


func _halter(a: Vector3, b: Vector3, an: Node3D) -> void:
	var l := a.distance_to(b)
	if l < 0.18 or l > 3.0 or an == null:
		return
	var src := "f_halter_63" if l < 0.78 else ("f_halter_96" if l < 1.3 else "f_halter_160")
	var n := stueck(src, Transform3D(MeshKit.basis_y(b - a), (a + b) * 0.5), Vector3(1, l / float(src.get_slice("_", 2)) * 100.0, 1), "zw", "raumhalter")
	trag.tie(n, null, a)
	trag.tie(n, an, b)


## Fertiges Modell als fester Koerper mit genauer Form. Gestauchtes wird ins Netz eingerechnet, damit der Schnitt stimmt.
var _netze := {}


func stueck(id: String, xf: Transform3D, scl := Vector3.ONE, raum := "", was := "", solid := true, mat: Material = null) -> Node3D:
	if not has_mesh(id):
		push_warning("Modell fehlt: " + id)
		return Node3D.new()
	var key := "%s %s" % [id, scl.snapped(Vector3.ONE * 0.001)]
	if not _netze.has(key):
		var m0: ArrayMesh = load("res://assets/meshes/%s.res" % id)
		if not scl.is_equal_approx(Vector3.ONE):
			var a := m0.surface_get_arrays(0)
			a[Mesh.ARRAY_VERTEX] = Transform3D(Basis.from_scale(scl), Vector3.ZERO) * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			m0 = ArrayMesh.new()
			m0.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_netze[key] = [m0, Slicer.exact(m0.get_faces())]
	var n: Node3D = StaticBody3D.new() if solid else Node3D.new()
	if solid:
		(n as StaticBody3D).collision_layer = Player.LAYER_WORLD
		(n as StaticBody3D).collision_mask = 0
		var c := CollisionShape3D.new()
		c.shape = _netze[key][1]
		n.add_child(c)
	var m := MeshInstance3D.new()
	m.mesh = _netze[key][0]
	m.material_override = mat if mat else Look.variant(0.9 if m.mesh.get_aabb().get_longest_axis_size() < 3.0 else 0.4)
	n.add_child(m)
	n.transform = xf
	n.set_meta("was", was if was != "" else id)
	if raum != "":
		n.set_meta("raum", raum)
	add_child(n)
	return n


func _loch(q: Array, i: int) -> Array: # Oeffnung auf Rumpfflaeche i: [s0, s1, von, bis] entlang der Kante
	var dir: String = q[7]
	if dir == "backbord" and i == 3:
		return [q[3], q[6], q[2], q[5]]
	if dir == "steuerbord" and i == 7:
		return [q[3], q[6], q[2], q[5]]
	if dir == "oben" and i == 1:
		return [q[3], q[6], q[1], q[4]]
	if dir == "unten" and i == 5:
		return [q[3], q[6], q[1], q[4]]
	return []


## Huellenfelder: jedes ist mit vier Bolzen an zwei Spanten verschraubt.
func _haut() -> void:
	var glas := {}
	for q: Array in plan.d.get("glas", []):
		glas["%d %.1f" % [q[0], q[1]]] = true
	var streifen := {}
	for q: Array in plan.d.get("streifen", []):
		streifen["%d %.1f" % [q[0], q[1]]] = true
	for k in plan.kanten.size() - 1:
		var s0: float = plan.kanten[k]
		var s1: float = plan.kanten[k + 1]
		var weg := []
		for q: Array in plan.d.get("offen", []):
			if s0 > float(q[0]) - 0.1 and s1 < float(q[1]) + 0.1:
				weg.append_array(q[2].map(func(x: float) -> int: return int(x)))
		for i in 8:
			if i in weg:
				continue
			var r := plan.ring((s0 + s1) * 0.5, 0.0)
			var laenge := r[i].distance_to(r[(i + 1) % 8])
			var n := plan.teilung(i, (s0 + s1) * 0.5)
			for j in n:
				var v0 := float(j) / n
				var v1 := (j + 1.0) / n
				# Oeffnungen ausschneiden
				var rest: Array[Rect2] = [Rect2(s0, v0, s1 - s0, v1 - v0)]
				for q: Array in plan.d.oeffnungen:
					var o := _loch(q, i)
					if o.is_empty():
						continue
					var ax := 0 if i in [1, 5] else 1
					var t0 := inverse_lerp(r[i][ax], r[(i + 1) % 8][ax], float(o[2]))
					var t1 := inverse_lerp(r[i][ax], r[(i + 1) % 8][ax], float(o[3]))
					rest = Builder._cut(rest, Rect2(float(o[0]), minf(t0, t1), float(o[1]) - float(o[0]), absf(t1 - t0)))
				for x in rest:
					if x.size.x > 0.15 and x.size.y * laenge > 0.15:
						_feld(i, x.position.x, x.end.x, x.position.y, x.end.y, glas.has("%d %.1f" % [i, s0]), streifen.has("%d %.1f" % [i, s0]))
	# Endkappen
	for e in 2:
		var s: float = plan.kanten[0] if e == 0 else plan.kanten[-1]
		var r := plan.ring(s, 0.0)
		for q: Array in [[r[1], r[2], r[5], r[6]], [r[0], r[1], r[6], r[7]], [r[2], r[3], r[4], r[5]]]:
			var c := PackedVector3Array()
			for w: Vector2 in q:
				c.push_back(plan.p(w.x, w.y, s))
			_platte(c, "kappe", false, false)


func _feld(i: int, s0: float, s1: float, v0: float, v1: float, glas: bool, streifen: bool) -> void:
	_platte(plan.feld(i, s0, s1, v0, v1), "huellenfeld", glas, streifen)


func _platte(e: PackedVector3Array, was: String, glas: bool, streifen: bool) -> void:
	var c := (e[0] + e[1] + e[2] + e[3]) * 0.25
	var k: MeshKit
	var mat: Material = Look.variant(0.14, 0.6, 0.7)
	if was == "kappe": # Normale zeigt entlang der Laengsachse
		k = MeshKit.new()
		var z := signf(c.z - plan.p(0, 0, 32).z) * Bauplan.BLECH
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for q in e:
			a.push_back(q - c)
			b.push_back(q - c - Vector3(0, 0, z))
		k.mat(Color(Bauplan.SKIN[1]).darkened(0.15), 0.3, 0.6)
		Bauplan.hexa(k, a, b)
	elif glas:
		k = MeshKit.new()
		var n := (e[1] - e[0]).cross(e[3] - e[0]).normalized()
		if n.dot(e[0] - Vector3(0, 0, e[0].z)) < 0.0:
			n = -n
		var rahmen := func(f: float, h: float) -> PackedVector3Array:
			var o := PackedVector3Array()
			for q in e:
				o.push_back(q.lerp(c, f) + n * h - c)
			return o
		k.mat(Color("4a5a5f"), 0.4, 0.5)
		var ao: PackedVector3Array = rahmen.call(0.01, 0.0)
		var ai: PackedVector3Array = rahmen.call(0.16, 0.0)
		var bo: PackedVector3Array = rahmen.call(0.01, -Bauplan.BLECH)
		var bi: PackedVector3Array = rahmen.call(0.16, -Bauplan.BLECH)
		for q in 4:
			var w := (q + 1) % 4
			Bauplan.hexa(k, PackedVector3Array([ao[q], ao[w], ai[w], ai[q]]), PackedVector3Array([bo[q], bo[w], bi[w], bi[q]]))
		_scheibe(rahmen.call(0.155, -0.04), rahmen.call(0.155, -0.08), c)
	else:
		k = plan.platte(e, c, Color(Bauplan.SKIN[rng.randi() % 4]), rng.randi() % 21, Bauplan.ORANGE if streifen else Color.TRANSPARENT)
	var b := teil(k, c, was, "#haut", null, mat)
	_felder.push_back(b)
	for q in e:
		var at := q.lerp(c, 0.06)
		var s := plan.mitte - at.z
		var best: float = plan.spanten[0]
		for x in plan.spanten:
			if absf(x - s) < absf(best - s):
				best = x
		trag.tie(b, _viertel(best, at), at)


func _scheibe(a: PackedVector3Array, b: PackedVector3Array, c: Vector3) -> void:
	var g := StandardMaterial3D.new()
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.albedo_color = Color(0.55, 0.75, 0.72, 0.16)
	g.roughness = 0.08
	g.metallic = 0.3
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	var k := MeshKit.new()
	k.mat(Color.WHITE)
	Bauplan.hexa(k, a, b)
	var n := teil(k, c, "s_scheibe", "#haut", null, g)
	(n.get_child(n.get_child_count() - 1) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trag.tie(n, _viertel(plan.spanten[-1] if plan.mitte - c.z > plan.spanten[-1] - 2.0 else plan.spanten[-2], c), c)


# --- Technik --------------------------------------------------------------------------------------

func _lage(q: Array) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(q[4], q[5], q[6]) * PI / 180.0), plan.p(q[1], q[2], q[3]))


func _geraete_teile() -> void:
	for q: Array in plan.d.aussen:
		var n := stueck(q[0], _lage(q), Vector3.ONE, "#haut")
		if n.position.z > plan.p(0, 0, 0.5).z:
			trag.tie(n, null, n.position)
		else:
			_an_huelle(n)
	for q: Array in plan.d.technik:
		stueck(q[0], _lage(q), Vector3.ONE, "zw" if plan.d.has("offen") or String(q[0]) in ["c_strebe"] else "")
	for q: Dictionary in plan.d.module:
		var rot := Vector3(q.rot[0], q.rot[1], q.rot[2])
		var ecken := []
		for e: Array in q.ecken:
			ecken.push_back(Vector3(e[0], e[1], e[2]))
		var l := module(q.id, q.titel, q.kg, int(q.wert), plan.v(q.p), rot, ecken, q.info, null, q.halter)
		if l:
			dinge["modul|" + String(q.name)] = l


## Anbauten draussen haengen am naechsten Huellenfeld. Faellt das, fallen sie mit.
func _an_huelle(n: Node3D) -> void:
	var nah := _felder.duplicate()
	nah.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.distance_squared_to(n.position) < b.position.distance_squared_to(n.position))
	# Fuesse: beide Enden der laengsten Seite, jeder am Feld, auf dem er steht
	var b := (n.get_child(n.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb()
	var ax := b.size.max_axis_index()
	for z: float in [-0.47, 0.47]:
		var at := b.get_center()
		at[ax] += b.size[ax] * z
		var fuss := n.transform * at
		var best: Node3D = null
		var bd := INF
		for f in nah.slice(0, 14):
			var q := (f.get_child(f.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb()
			var o := fuss - (f as Node3D).position
			var e := o.distance_to(o.clamp(q.position, q.end))
			if e < bd:
				bd = e
				best = f
		trag.tie(n, best if bd < 0.6 else null, fuss)


## Ein Rohrstueck. flick: Schlauch oder Draht ueber einer Bruchstelle.
func leitung(a: Vector3, b: Vector3, r: float, medium: String, flick := false) -> Node3D:
	var c := (a + b) * 0.5
	var k: MeshKit
	if flick:
		k = MeshKit.new()
		var h := Vector3(0, minf(0.18, a.distance_to(b) * 0.08), 0)
		k.mat((Bauplan.MEDIEN[medium][1] as Color).lightened(0.12), 0.0, 0.8).tube(MeshKit.smooth_points(PackedVector3Array([a - c, a.lerp(b, 0.3) - c - h, a.lerp(b, 0.7) - c - h, b - c]), 5), r, 10)
		k.mat(Color("8a9196"), 0.7, 0.4)
		for q: Vector3 in [a, b]:
			k.push_dir(q - c, b - a).cyl(r * 1.7, 0.12, 14).pop()
	else:
		k = Bauplan.rohr(a, b, r, medium, c)
	var f := BoxShape3D.new()
	f.size = Vector3(r * 1.8, r * 1.8, a.distance_to(b))
	var n := teil(k, c, "leitung_" + medium, "zw", f, Look.variant(0.9))
	if absf((b - a).normalized().z) < 0.99: # Quader an der Leitung ausrichten
		(n.get_child(0) as CollisionShape3D).basis = Basis.looking_at((b - a).normalized(), Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
	n.set_meta("fest", true)
	if sight:
		sight.add(n, "zw")
		cutter._register(n, n.get_child(n.get_child_count() - 1))
	return n


func _leitungen() -> void:
	for q: Array in plan.d.leitungen:
		var s := netz.strang(q[0], q[1], q[2], q[3])
		for w: Array in plan.stuecke(q[4]):
			s.wege.push_back(w)
			s.teile.push_back(leitung(w[0], w[1], q[3], q[0]))


# --- Einrichtung ----------------------------------------------------------------------------------

func _moebel() -> void:
	var pfad := "res://data/schiffe/%s_dinge.json" % schiff
	if not FileAccess.file_exists(pfad):
		return
	for q: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Array) + (plan.d.get("nachtrag", []) as Array):
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(q.w)), plan.v(q.p))
		if q.id == "f_deckenlampe":
			var m := Look.variant(0.9).duplicate() as ShaderMaterial
			_lampe(q.r, stueck(q.id, xf, Vector3.ONE, q.r, "", false, m), m)
			continue
		var n := stueck(q.id, xf, Vector3.ONE, q.r, "", q.id != "k_plakat" and q.id != "g_kartenwand", (Look.variant(0.9).duplicate() if q.id.begins_with("f_") else null))
		if not dinge.has("%s|%s" % [q.id, q.r]):
			dinge["%s|%s" % [q.id, q.r]] = n


func _lampe(raum: String, n: Node3D, m: ShaderMaterial) -> void:
	var o := OmniLight3D.new()
	var klein: bool = (rooms[raum] as AABB).get_longest_axis_size() < 5.0
	var hoch: bool = (rooms[raum] as AABB).size.y > 5.0
	o.position = n.position + Vector3(0, -0.35, 0)
	o.light_color = KUEHL
	for q: Array in plan.d.raeume:
		if q[0] == raum and q[8] in ["kabine", "crew"]:
			o.light_color = WARM
	o.light_energy = 1.7 if klein else (5.0 if hoch else 2.3)
	o.omni_range = 5.0 if klein else (11.0 if hoch else 7.5)
	o.omni_attenuation = 1.25
	o.light_specular = 0.5
	o.set_meta("e", o.light_energy)
	o.set_meta("raum", raum)
	add_child(o)
	n.set_meta("licht", o)
	if not _lampen.has(raum):
		_lampen[raum] = []
	_lampen[raum].push_back([o, m, false])


func _junk() -> void:
	var arten := {"persoenlich": [], "elektronik": [], "mechanik": [], "container": [], "rest": []}
	for d: Dictionary in _items:
		if has_mesh(d.id):
			(arten[d.kategorie] if arten.has(d.kategorie) else arten.rest).push_back(d)
	if schiff != "bauart_a":
		for q: Array in plan.d.raeume:
			var b: AABB = (rooms[q[0]] as AABB).grow(-0.35)
			for k in 3:
				var pool: Array = arten[["persoenlich", "elektronik", "mechanik"][rng.randi() % 3]]
				drop_item(pool[rng.randi() % pool.size()], b.position + b.size * Vector3(rng.randf(), rng.randf_range(0.3, 0.8), rng.randf()))
		return
	for q: Array in [["lade", 14, ["container", "mechanik"]], ["werkstatt", 9, ["mechanik", "rest"]], ["messe", 8, ["persoenlich", "container"]], ["luft", 5, ["mechanik"]], ["rechner", 6, ["elektronik"]], ["bruecke", 6, ["elektronik", "persoenlich"]], ["flur", 3, ["persoenlich"]], ["k1", 2, ["persoenlich"]], ["k2", 2, ["persoenlich"]], ["k3", 2, ["persoenlich"]], ["gang", 3, ["mechanik"]]]:
		if not rooms.has(q[0]):
			continue
		var b: AABB = (rooms[q[0]] as AABB).grow(-0.45)
		for k: int in q[1]:
			var pool: Array = arten[q[2][rng.randi() % (q[2] as Array).size()]]
			drop_item(pool[rng.randi() % pool.size()], b.position + b.size * Vector3(rng.randf(), rng.randf_range(0.25, 0.8), rng.randf()))
	# Flickzeug gehoert an Bord
	for q: Array in [["werkstatt", "r_drahtspule", "Drahtspule", 1.2, "Flickt Strom- und Datenleitungen: an die Bruchstelle halten, Taste B."], ["werkstatt", "schlauchkupplung", "Schlauchkupplung", 1.6, "Flickt Treibstoff- und Wasserleitungen: an die Bruchstelle halten, Taste B."]]:
		if rooms.has(q[0]) and has_mesh(q[1]):
			for k in 3:
				var l := Loot.make(q[1], q[2], q[3], 12, q[4])
				l.position = (rooms[q[0]] as AABB).get_center() + Vector3(-1.5 + k * 0.5, 0.3, 0.6 if q[1] == "r_drahtspule" else -0.4)
				add_child(l)


func _lights() -> void:
	for q: Array in plan.d.raeume:
		var b: AABB = rooms[q[0]]
		if minf(b.size.x, b.size.z) < 2.3:
			continue
		var p := ReflectionProbe.new()
		p.position = b.get_center() + Vector3(0.3, 0.2, 0.3)
		p.size = b.size + Vector3.ONE * 0.5
		p.box_projection = true
		p.interior = true
		p.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		p.ambient_color = Color(0.85, 0.76, 0.64) if q[8] in ["kabine", "crew"] else Color(0.62, 0.72, 0.85)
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


# --- Netz -----------------------------------------------------------------------------------------

func _netz() -> void:
	for q: Dictionary in plan.d.geraete:
		var g := netz.geraet(q.n, q.t)
		for key: String in ["gibt", "braucht", "leitet"]:
			g.set(key, q.get(key, {}))
		g.mit = q.get("mit", [])
		g.steuert = q.get("steuert", [])
		g.pult = q.get("pult", "")
		g.geduld = q.get("geduld", 0.0)
		g.an = not q.get("aus", false)
		g.licht = q.get("licht", [])
		if q.has("teil"):
			var innen: bool = String(q.n) == "kurs"
			g.node = stueck(q.teil[0], _lage(q.teil), Vector3.ONE, "bruecke" if innen else ("#haut" if String(q.n).begins_with("triebwerk") else "zw"))
			sight.add(g.node, g.node.get_meta("raum"))
			cutter._register(g.node, g.node.get_child(g.node.get_child_count() - 1))
			if not innen:
				trag.tie(g.node, spanten[plan.spanten[0]][0] if String(q.n).begins_with("triebwerk") else null, g.node.position)
		elif q.has("ding"):
			g.node = dinge.get("%s|%s" % [q.ding[0], q.ding[1]])
			if g.node == null:
				push_warning("Geraet ohne Modell: %s" % str(q.ding))
		elif q.has("ist"):
			g.node = dinge.get("modul|" + String(q.ist))
		g.koerper = g.node != null
		if q.has("faecher") and g.node:
			for k in (q.faecher.p as Array).size():
				var e: Array = q.faecher.p[k]
				var f := Steckfach.new()
				f.level = self
				f.id = q.faecher.id
				f.transform = g.node.transform * Transform3D(Basis.IDENTITY, Vector3(e[0], e[1], e[2]))
				add_child(f)
				g.faecher.push_back(f)
				if k < int(q.faecher.voll):
					var l := Loot.make(f.id, "Asterion Batteriekern B-1" if f.id == "batteriekern" else "Vektra Navigationscomputer NC-1", 14 if f.id == "batteriekern" else 9, 90 if f.id == "batteriekern" else 380, "Rastet im Fach ein.")
					l.is_module = true
					l.transform = f.transform
					f.setzen(l, true)
					add_child(l)
		if g.licht.size():
			g.folgt = _licht_folgt.bind(g)
		elif String(q.n).begins_with("triebwerk"):
			g.folgt = _schub_folgt.bind(g)
		elif g.titel == "Reaktor" and g.node:
			var o := OmniLight3D.new()
			o.position = g.node.position + Vector3(-1.2, 0, 0) * (g.node.get_child(g.node.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb().size.x * 0.6
			o.light_color = Color(0.5, 0.95, 0.95)
			o.omni_range = 9.0
			o.set_meta("raum", q.ding[1])
			add_child(o)
			sight.add(o, q.ding[1])
			g.folgt = func(an: bool) -> void:
				o.light_energy = 3.2 if an else 0.0
				_pult_folgt(an, g)
		elif String(q.n) == "tor":
			_tor_bauen(g)
		elif q.has("arm"):
			_kran_bauen(g, q)
		if g.pult != "":
			pulte.push_back({"node": g.node, "geraet": g})
			if g.pult != "ventil":
				g.folgt = _pult_folgt.bind(g)
	_lampenkabel()
	netz.bereit = true
	netz.rechnen()


## Zu diesem Verteiler gehoeren die Lampen seiner Raeume.
func _licht_folgt(an: bool, g: Netz.Geraet) -> void:
	for r: String in g.licht:
		for q: Array in _lampen.get(r, []):
			if not is_instance_valid(q[0]):
				continue
			var o: OmniLight3D = q[0]
			var hell: bool = an and not q[2]
			o.light_energy = float(o.get_meta("e")) if hell else 0.0
			(q[1] as ShaderMaterial).set_shader_parameter("glow_boost", 3.0 if hell else 0.0)
			(q[1] as ShaderMaterial).set_shader_parameter("tint", Vector3.ONE * (1.0 if hell else 0.45))


## In jedem Raum haengen die Lampen in Reihe an einem Kabel, das am Verteiler beginnt.
func _lampenkabel() -> void:
	for g: Netz.Geraet in netz.geraete.values():
		for r: String in g.licht:
			var kasten: Node3D = dinge.get("f_verteiler|" + r)
			var rest: Array = (_lampen.get(r, []) as Array).duplicate()
			if kasten == null or rest.is_empty():
				continue
			var decke := (rooms[r] as AABB).end.y - 0.07
			var weg := PackedVector3Array([kasten.position + Vector3(0, 0.62, 0), Vector3(kasten.position.x, decke, kasten.position.z)])
			var folge := []
			while rest.size():
				var hier := weg[weg.size() - 1]
				rest.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Node3D).position.distance_squared_to(hier) < (b[0] as Node3D).position.distance_squared_to(hier))
				var q: Array = rest.pop_front()
				folge.push_back(q)
				weg.push_back(Vector3((q[0] as Node3D).position.x, decke, (q[0] as Node3D).position.z + 0.24))
			var c := Cable.strung(weg, 1.05, Vector3.DOWN, 0.022)
			c.was_cut.connect(_kabel_ab.bind(g, weg, folge))
			add_child(c)
			sight.add(c, r)


func _kabel_ab(where: Vector3, g: Netz.Geraet, weg: PackedVector3Array, folge: Array) -> void:
	cable_cut.emit(where)
	var bd := INF
	var bk := 0
	for k in weg.size() - 1:
		var e := Geometry3D.get_closest_point_to_segment(where, weg[k], weg[k + 1]).distance_to(where)
		if e < bd:
			bd = e
			bk = k
	for k in folge.size():
		if k + 2 > bk:
			folge[k][2] = true
	_licht_folgt(g.laeuft, g)


func _pult_folgt(an: bool, g: Netz.Geraet) -> void:
	if Netz.heil(g.node):
		var m := (g.node.get_child(g.node.get_child_count() - 1) as MeshInstance3D).material_override as ShaderMaterial
		if m:
			m.set_shader_parameter("glow_boost", 3.0 if an else 0.0)


var _schub := {}


func _schub_folgt(an: bool, g: Netz.Geraet) -> void:
	if _schub.has(g.name):
		for x: Node in _schub[g.name]:
			if is_instance_valid(x):
				x.queue_free()
		_schub.erase(g.name)
	if not an or not Netz.heil(g.node):
		return
	var gr := (g.node.get_child(g.node.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb().size
	var f0 := gr.x / 3.4
	var at := g.node.global_position + Vector3(0, 0, gr.z * 0.46)
	var flamme := MeshInstance3D.new()
	var k := MeshKit.new()
	k.mat(Color("9fe0ff"), 0.0, 1.0, 1.0).push(Vector3(0, 0, 3.4 * f0), Vector3(90, 0, 0)).cyl(1.25 * f0, 7.0 * f0, 24, 0.0, 0.15 * f0).pop()
	flamme.mesh = k.commit()
	flamme.material_override = Look.glow(Color("8fd8ff"), 2.0, 0.4)
	flamme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flamme.position = at
	add_child(flamme)
	var o := OmniLight3D.new()
	o.position = at + Vector3(0, 0, 3)
	o.light_color = Color("8fd8ff")
	o.light_energy = 6.0
	o.omni_range = 14.0
	add_child(o)
	var f := Forces.make(Forces.Kind.JET, Transform3D(Basis(Vector3.UP, PI), at + Vector3(0, 0, 7.0 * f0)), Vector3(1.7 * f0, 1.7 * f0, 8.0 * f0), 26.0)
	add_child(f)
	_schub[g.name] = [flamme, o, f]


# --- Ladetor --------------------------------------------------------------------------------------

var _fluegel: Array[AnimatableBody3D] = []
var _tor_auf := 1.0
var _tor_soll := 1.0


## Zwei Schiebefluegel. Am Anfang steht das Tor offen, das Ladepult schliesst es, solange Strom da ist.
func _tor_bauen(g: Netz.Geraet) -> void:
	for q: Array in plan.d.oeffnungen:
		if q[0] != "tor" or not has_mesh("f_torfluegel"):
			continue
		var b := plan.box(q, 1)
		for k in 2:
			var n := AnimatableBody3D.new()
			n.sync_to_physics = false
			n.collision_layer = Player.LAYER_WORLD
			n.collision_mask = 0
			var m := MeshInstance3D.new()
			m.mesh = load("res://assets/meshes/f_torfluegel.res")
			m.material_override = Look.variant(0.5)
			var c := CollisionShape3D.new()
			c.shape = Slicer.exact(m.mesh.get_faces())
			n.add_child(c)
			n.add_child(m)
			n.set_meta("was", "f_torfluegel")
			n.set_meta("raum", "zw")
			n.set_meta("mitte", Vector3(-7.55 * signf(-b.get_center().x), b.get_center().y, b.get_center().z))
			n.rotation_degrees = Vector3(0, 90, 0)
			add_child(n)
			sight.add(n, "#haut")
			cutter._register(n, m)
			_fluegel.push_back(n)
	g.folgt = func(an: bool) -> void:
		_tor_soll = 0.0 if an else _tor_soll
	_tor_stellen()


func _tor_stellen() -> void:
	for k in _fluegel.size():
		var n := _fluegel[k]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			continue
		n.position = (n.get_meta("mitte") as Vector3) + Vector3(0, 0, (1.0 if k == 0 else -1.0) * (1.06 + _tor_auf * 2.12))
		for s in cutter.fixed:
			if s.node == n:
				s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


func _kran_bauen(g: Netz.Geraet, q: Dictionary) -> void:
	kran = Ship.new()
	kran.level = self
	kran.title = g.titel
	kran.parked = true
	kran.arm = ShipArm.new()
	kran.arm.ship = kran
	kran.arm.transform = Transform3D(Basis(Vector3.BACK, PI), plan.v(q.arm))
	kran.arm.park = Vector3(q.park[0], q.park[1], q.park[2])
	kran.arm.set_meta("raum", "lade")
	add_child(kran.arm)
	g.node = kran.arm.parts[0]
	g.koerper = true


func _exit_tree() -> void:
	if kran:
		kran.free()


func _physics_process(dt: float) -> void:
	super(dt)
	var g: Netz.Geraet = netz.geraete.get("tor")
	if g and g.an != (_tor_soll == 0.0) and (netz.nass.get("strom", {}) as Dictionary).has(g.braucht.get("strom", "")):
		_tor_soll = 0.0 if g.an else 1.0
	if _tor_auf != _tor_soll:
		_tor_auf = move_toward(_tor_auf, _tor_soll, dt * 0.35)
		_tor_stellen()

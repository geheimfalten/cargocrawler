class_name Werft
extends Level
## Ein Schiff mit Gerippe, gebaut aus einem Bauplan: Huellenfelder auf Spanten, Raumkaesten an Halterungen, dazwischen Leitungen.
## Der Zwischenraum heisst "zw" und ist ein eigener Raum.

const RICHTUNG := {"oben": Vector3.UP, "unten": Vector3.DOWN, "backbord": Vector3.LEFT, "steuerbord": Vector3.RIGHT, "bug": Vector3.FORWARD, "heck": Vector3.BACK}
const WARM := Color(1.0, 0.84, 0.64)
const KUEHL := Color(0.84, 0.93, 1.0)

var schiff := "bauart_a"
var start := Vector3.ZERO
var rumpf: Rumpf
var jenseits: Jenseits                ## nur an Orten NAME_jenseits: dasselbe Schiff, von jenseits zurueck
var kran: Ship                        ## nur Traeger des Laufkrans


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	rng.seed = 73
	seed(73)
	_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	var bau := Jenseits.plan(schiff)
	plan = Bauplan.lade(bau)
	if Jenseits.ist(schiff):
		jenseits = Jenseits.neu(self)
	trag = Tragwerk.new()
	trag.level = self
	netz = Stellwerk.new()
	netz.level = self
	add_child(netz)
	var nach := Nachruestung.fuer(self, bau) # Einstellungen, Vorraete und Ausfuehrungen
	nach.vorher()
	start = plan.v(plan.d.start)
	_cells()
	_kaesten()
	rumpf = Rumpf.new()
	rumpf.level = self
	rumpf.plan = plan
	rumpfe.push_back(rumpf)
	rumpf.bauen()
	_geraete_teile()
	var pfad := "res://data/schiffe/%s_rohre.json" % bau
	if FileAccess.file_exists(pfad):
		rohre = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	_leitungen()
	_moebel()
	nach.moebel()
	if jenseits:
		jenseits.moebel()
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
	handgeraete(schiff)
	lose_frei()
	_netz()
	nach.nachher()
	if jenseits:
		jenseits.nachher()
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

# --- Technik --------------------------------------------------------------------------------------

func _geraete_teile() -> void:
	for q: Array in plan.d.aussen:
		var n := stueck(q[0], _lage(q), Vector3.ONE, "#haut")
		if n.position.z > plan.p(0, 0, 0.5).z:
			trag.tie(n, null, n.position)
		else:
			rumpf.an_huelle(n)
	for q: Array in plan.d.technik:
		stueck(q[0], _lage(q), Vector3.ONE, "zw" if plan.d.has("offen") or String(q[0]) in ["c_strebe"] else "")
	_plan_module()


# --- Einrichtung ----------------------------------------------------------------------------------

func _moebel() -> void:
	var pfad := "res://data/schiffe/%s_dinge.json" % Jenseits.plan(schiff)
	if not FileAccess.file_exists(pfad):
		return
	for q: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(pfad)) as Array) + (plan.d.get("nachtrag", []) as Array):
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(q.w)), plan.v(q.p))
		if jenseits:
			if jenseits.fehlt(q):
				continue
			xf = jenseits.schief(q, xf)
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
		if q[0] == raum and q[8] in ["kabine", "crew", "luxus"]:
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
		p.ambient_color = Color(0.85, 0.76, 0.64) if q[8] in ["kabine", "crew", "luxus"] else Color(0.62, 0.72, 0.85)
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

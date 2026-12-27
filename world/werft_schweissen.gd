extends Node

## Handschweißzange und Deckenschweißarm.
## Jede bewegliche Schweißverbindung behält die beiden Loot-Körper.
## Wandflicken werden anhand der vorhandenen Wandkollision geprüft.

const SUCHTAKT := 6
const PRUEFTAKT := 12
const ABSTAND := 0.08
const WANDABSTAND := 0.1
const HANDZEIT := 2.0
const ARMZEIT := 3.0
const ARMSUCHE := 2.0
const ARMRADIUS := 0.5
const STRAHL := 0.3
const FUNKENZEIT := 0.1
const KUEHLZEIT := 6.0
const WERTFAKTOR := 0.85
const DUESE := Vector3(0, -0.02, -0.55)
const ARMKOPF := Vector3(0, -1.9, -0.3)
const NAHT_RADIUS := 0.01
const NAHT_LAENGE := 0.15
const BLAU := Color(0.65, 0.84, 1.0)
const HEISS := Color(1.0, 0.61, 0.27)
const KALT := Color(0.16, 0.065, 0.032)

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _loot: Array[Loot] = []
var _bindungen: Array[Dictionary] = []
var _raupen: Array[Dictionary] = []
var _hand: Dictionary = {}
var _arm: Dictionary = {}
var _tick := 0
var _armuhr := 0.0
var _zeit := 0.0


func _ready() -> void:
	_hand = _auftrag()
	_arm = _auftrag()


func _auftrag() -> Dictionary:
	var licht := OmniLight3D.new()
	licht.light_color = BLAU
	licht.omni_range = 1.9
	licht.light_energy = 0.0
	licht.shadow_enabled = false
	add_child(licht)

	return {
		"a": null,
		"b": null,
		"licht": licht,
		"zeit": 0.0,
		"funken": 0.0,
		"wand": {},
		"anteil_a": 0.0,
		"anteil_b": 0.0,
	}


func _melden(text: String) -> void:
	if is_instance_valid(werk):
		werk.gemeldet.emit(text)


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and not (n as Node).is_queued_for_deletion()
		and (n as Node).is_inside_tree()
	)


func _pfote(l: Loot) -> bool:
	if not is_instance_valid(level):
		return false

	var pl := level.player

	if not is_instance_valid(pl):
		return false

	return (
		pl.held == l
		or (is_instance_valid(pl.traglast) and pl.traglast.teil == l)
	)


func _lose(l: Loot) -> bool:
	return (
		_heil(l)
		and not l.freeze
		and not _pfote(l)
		and is_instance_valid(l.mesh_i)
		and l.mesh_i.mesh != null
		and not l.has_meta("geschweisst")
		and not l.has_meta("angeschweisst")
		and l.id != "h_turnbeutel"
	)


func _arm_an() -> bool:
	if not is_instance_valid(werk):
		return false

	var g: Netz.Geraet = werk.geraete.get("schweissarm")

	return (
		g != null
		and g.laeuft
		and Netz.heil(g.node)
		and werk.stufe("schweissarm", "Betrieb", 0) == 1
	)


func _bestand() -> void:
	_loot.clear()

	for l: Loot in Loot.all:
		if _lose(l):
			_loot.push_back(l)


func _kasten(l: Loot) -> AABB:
	return l.mesh_i.global_transform * l.mesh_i.mesh.get_aabb()


func _paar(a: Loot, b: Loot) -> Dictionary:
	if not _lose(a) or not _lose(b) or a == b:
		return {}

	var ka := _kasten(a)
	var kb := _kasten(b)

	var pa := kb.get_center().clamp(ka.position, ka.end)
	var pb := pa.clamp(kb.position, kb.end)
	pa = pb.clamp(ka.position, ka.end)

	var d := pa.distance_to(pb)

	if d >= ABSTAND:
		return {}

	return {
		"ort": (pa + pb) * 0.5,
		"abstand": d,
	}


func _nachbar(a: Loot) -> Loot:
	if not _lose(a):
		return null

	var best: Loot = null
	var abstand := INF

	for b: Loot in _loot:
		if not _lose(b) or a == b:
			continue

		if a.global_position.distance_to(b.global_position) > a.size + b.size + ABSTAND:
			continue

		var q := _paar(a, b)
		if q.is_empty():
			continue

		var d := float(q.abstand)

		if d < abstand:
			best = b
			abstand = d

	return best


func _anfangen(q: Dictionary, a: Loot, b: Loot, wand: Dictionary) -> void:
	_abstellen(q)

	q.a = a
	q.b = b
	q.wand = wand
	q.anteil_a = a.share
	q.anteil_b = b.share if _heil(b) else 0.0


func _abstellen(q: Dictionary) -> void:
	q.a = null
	q.b = null
	q.wand = {}
	q.zeit = 0.0
	q.funken = 0.0

	var licht := q.licht as OmniLight3D
	if is_instance_valid(licht):
		licht.light_energy = 0.0


func _bogen(q: Dictionary, p: Vector3, n: Vector3, dt: float) -> void:
	q.zeit = float(q.zeit) + dt
	q.funken = float(q.funken) - dt

	var licht := q.licht as OmniLight3D
	if is_instance_valid(licht):
		licht.global_position = p + n * 0.035
		licht.light_energy = (
			2.3
			+ 0.75 * sin(_zeit * 111.0)
			+ 0.45 * sin(_zeit * 67.0)
		)

	if float(q.funken) <= 0.0:
		q.funken = FUNKENZEIT
		Fx.sparks(p, n)


# --------------------------------------------------------------------
# Handgerät
# --------------------------------------------------------------------

func _zange() -> Loot:
	if not is_instance_valid(level):
		return null

	var pl := level.player

	if not is_instance_valid(pl) or not is_instance_valid(pl.held):
		return null

	var l := pl.held as Loot

	if not _heil(l) or l.id != "ut_schweisszange":
		return null

	if l.share < 0.75:
		return null

	return l


func _handbetrieb(dt: float) -> void:
	var z := _zange()

	if not _heil(z) or not Input.is_action_pressed("bedienen"):
		_abstellen(_hand)
		return

	var spitze := z.global_transform * DUESE
	var vor := -z.global_basis.z.normalized()
	var ohne: Array[RID] = [z.get_rid()]

	var h := level.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			spitze,
			spitze + vor * STRAHL,
			Player.LAYER_ITEM | Player.LAYER_WORLD,
			ohne
		)
	)

	if h.is_empty() or not is_instance_valid(h.collider):
		_abstellen(_hand)
		return

	var a := h.collider as Loot

	if not _lose(a):
		_abstellen(_hand)
		return

	if not _heil(_hand.a) or _hand.a != a:
		var wand: Dictionary = {}

		if a.id == "ut_flickplatte":
			wand = _wandplatz(a)

		var b: Loot = null

		if wand.is_empty():
			b = _nachbar(a)
			if not _lose(b):
				_abstellen(_hand)
				return

		_anfangen(_hand, a, b, wand)
		_melden("Schweißzange: Naht begonnen")

	if not is_equal_approx(a.share, float(_hand.anteil_a)):
		_abstellen(_hand)
		return

	var ort: Vector3 = h.position
	var normale: Vector3 = h.normal

	if not (_hand.wand as Dictionary).is_empty():
		if _tick % SUCHTAKT == 0:
			var platz := _wandplatz(a)

			if platz.is_empty():
				_abstellen(_hand)
				return

			_hand.wand = platz

		_bogen(_hand, ort, normale, dt)

		if float(_hand.zeit) >= HANDZEIT:
			var platz := _wandplatz(a)
			if not platz.is_empty():
				_flicken(a, platz)
			_abstellen(_hand)

		return

	if not _heil(_hand.b):
		_abstellen(_hand)
		return

	var b := _hand.b as Loot

	if not _lose(b) or not is_equal_approx(b.share, float(_hand.anteil_b)):
		_abstellen(_hand)
		return

	var paar := _paar(a, b)

	if paar.is_empty():
		_abstellen(_hand)
		return

	_bogen(_hand, ort, normale, dt)

	if float(_hand.zeit) >= HANDZEIT:
		_verbinden(a, b, paar.ort)
		_abstellen(_hand)


# --------------------------------------------------------------------
# Wandflicken
# --------------------------------------------------------------------

func _wandtreffer(
	von: Vector3,
	nach: Vector3,
	ohne: Array[RID]
) -> Dictionary:
	var h := level.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			von, nach, Player.LAYER_WORLD, ohne
		)
	)

	if h.is_empty() or not _heil(h.collider):
		return {}

	var n := h.collider as Node3D
	if not is_instance_valid(n) or n is Loot:
		return {}

	# Nur tatsächliche Wandflächen zulassen.
	# Die Kollision folgt den vorhandenen Ausschnitten der Raumwand.
	if n.get_meta("was", "") != "wandplatte":
		return {}

	return h


func _wandplatz(l: Loot) -> Dictionary:
	if not _lose(l) or l.id != "ut_flickplatte":
		return {}

	var b := l.mesh_i.mesh.get_aabb()
	var mitte := l.mesh_i.global_transform * b.get_center()
	var ohne: Array[RID] = [l.get_rid()]

	# Die dünne Achse aus dem Modell bestimmen.
	# Die vorhandene Flickplatte liegt mit ihrer Dicke entlang Y.
	var achse := b.get_shortest_axis_index()
	var senkrecht := l.mesh_i.global_basis[achse].normalized()
	var halb := b.size[achse] * 0.5

	for seite: float in [-1.0, 1.0]:
		var d := senkrecht * seite
		var h := _wandtreffer(
			mitte,
			mitte + d * (halb + WANDABSTAND),
			ohne
		)

		if h.is_empty():
			continue

		var n: Vector3 = h.normal
		var p: Vector3 = h.position

		if n.dot(-d) < 0.90:
			continue

		var quer := l.global_basis.x.slide(n).normalized()
		if quer.length_squared() < 0.1:
			quer = l.global_basis.z.slide(n).normalized()

		if quer.length_squared() < 0.1:
			continue

		var basis: Basis

		if achse == 1:
			var y := -n * seite
			basis = Basis(quer, y, quer.cross(y)).orthonormalized()
		else:
			var z := -n
			basis = Basis(quer, z.cross(quer), z).orthonormalized()

		var zielmitte := p + n * (halb + 0.001)
		var xf := Transform3D(
			basis,
			zielmitte - basis * b.get_center()
		)

		var breit := b.size.x * 0.5
		var hoch := b.size.z * 0.5 if achse == 1 else b.size.y * 0.5
		var u := basis.x
		var v := basis.z if achse == 1 else basis.y
		var passt := true

		# Mitte, Ränder und Fläche auf durchgehende Wand prüfen.
		for ix: int in 9:
			for iy: int in 7:
				var x := lerpf(-breit, breit, float(ix) / 8.0)
				var y := lerpf(-hoch, hoch, float(iy) / 6.0)
				var punkt := p + u * x + v * y
				var rand := _wandtreffer(
					punkt + n * 0.04,
					punkt - n * 0.04,
					ohne
				)

				if rand.is_empty():
					passt = false
					break

				var rn: Vector3 = rand.normal
				var rp: Vector3 = rand.position

				if rn.dot(n) < 0.98 or absf((rp - p).dot(n)) > 0.012:
					passt = false
					break

			if not passt:
				break

		if passt:
			return {"xf": xf, "ort": p, "normal": n}

	return {}


func _flicken(l: Loot, platz: Dictionary) -> void:
	if not _lose(l):
		return

	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.global_transform = platz.xf
	l.collision_layer = Player.LAYER_WORLD
	l.reset_physics_interpolation()
	l.set_meta("angeschweisst", true)

	var p: Vector3 = platz.ort
	var n: Vector3 = platz.normal

	_raupe(l, p + n * 0.081)
	Fx.sparks(p, n)
	_melden("Wand geflickt")


# --------------------------------------------------------------------
# Automatischer Schweißarm
# --------------------------------------------------------------------

func _unter_kopf(l: Loot, kopf: Vector3) -> bool:
	if not _lose(l):
		return false

	var b := _kasten(l)
	var p := kopf.clamp(b.position, b.end)

	return (
		p.y <= kopf.y + 0.04
		and p.distance_squared_to(kopf) <= ARMRADIUS * ARMRADIUS
	)


func _armsuche(kopf: Vector3) -> void:
	var nah: Array[Loot] = []

	for l: Loot in _loot:
		if _unter_kopf(l, kopf):
			nah.push_back(l)

	var best := INF
	var a: Loot = null
	var b: Loot = null

	for i: int in nah.size():
		for j: int in range(i + 1, nah.size()):
			var paar := _paar(nah[i], nah[j])

			if paar.is_empty():
				continue

			var ort: Vector3 = paar.ort
			var d := ort.distance_squared_to(kopf)

			if d < best and d <= ARMRADIUS * ARMRADIUS:
				best = d
				a = nah[i]
				b = nah[j]

	if _lose(a) and _lose(b):
		_anfangen(_arm, a, b, {})
		_melden("Schweißarm: Naht begonnen")


func _armbetrieb(dt: float) -> void:
	var n: Variant = teile.get("schweissarm")

	if not _arm_an() or not _heil(n):
		_abstellen(_arm)
		_armuhr = 0.0
		return

	var kopf := (n as Node3D).global_transform * ARMKOPF

	if not _heil(_arm.a) or not _heil(_arm.b):
		_abstellen(_arm)
		_armuhr += dt

		if _armuhr >= ARMSUCHE:
			_armuhr = 0.0
			_armsuche(kopf)

		return

	var a := _arm.a as Loot
	var b := _arm.b as Loot

	if not _unter_kopf(a, kopf) or not _unter_kopf(b, kopf):
		_abstellen(_arm)
		return

	if (
		not is_equal_approx(a.share, float(_arm.anteil_a))
		or not is_equal_approx(b.share, float(_arm.anteil_b))
	):
		_abstellen(_arm)
		return

	var paar := _paar(a, b)

	if paar.is_empty():
		_abstellen(_arm)
		return

	var ort: Vector3 = paar.ort

	if ort.distance_to(kopf) > ARMRADIUS:
		_abstellen(_arm)
		return

	_bogen(_arm, kopf, Vector3.DOWN, dt)

	if float(_arm.zeit) >= ARMZEIT:
		_verbinden(a, b, ort)
		_abstellen(_arm)
		_armuhr = 0.0


# --------------------------------------------------------------------
# Verbindung und Naht
# --------------------------------------------------------------------

func _verbinden(a: Loot, b: Loot, ort: Vector3) -> void:
	if not _lose(a) or not _lose(b) or a == b:
		return

	if not is_instance_valid(level):
		return

	var gelenk := Generic6DOFJoint3D.new()
	level.add_child(gelenk)
	gelenk.global_transform = Transform3D(a.global_basis, ort)
	gelenk.exclude_nodes_from_collision = true

	for ax: String in ["x", "y", "z"]:
		gelenk.set("linear_limit_%s/enabled" % ax, true)
		gelenk.set("linear_limit_%s/lower_distance" % ax, 0.0)
		gelenk.set("linear_limit_%s/upper_distance" % ax, 0.0)
		gelenk.set("angular_limit_%s/enabled" % ax, true)
		gelenk.set("angular_limit_%s/lower_angle" % ax, 0.0)
		gelenk.set("angular_limit_%s/upper_angle" % ax, 0.0)

	a.add_collision_exception_with(b)
	b.add_collision_exception_with(a)

	gelenk.node_a = gelenk.get_path_to(a)
	gelenk.node_b = gelenk.get_path_to(b)

	a.set_meta("geschweisst", b.get_instance_id())
	b.set_meta("geschweisst", a.get_instance_id())

	for l: Loot in [a, b]:
		if not _heil(l):
			continue

		l.value = int(float(l.value) * WERTFAKTOR)

		if not l.title.ends_with(" (geschweißt)"):
			l.title += " (geschweißt)"

		l.sleeping = false

	var naht := _raupe(a, ort)

	_bindungen.push_back({
		"a": a,
		"b": b,
		"id_a": a.get_instance_id(),
		"id_b": b.get_instance_id(),
		"anteil_a": a.share,
		"anteil_b": b.share,
		"mesh_a": a.mesh_i.mesh,
		"mesh_b": b.mesh_i.mesh,
		"gelenk": gelenk,
		"naht": naht,
	})

	Fx.sparks(ort, Vector3.UP)
	_melden("Teile verschweißt")


func _raupe(a: Loot, ort: Vector3) -> MeshInstance3D:
	if not _heil(a):
		return null

	var m := MeshInstance3D.new()
	var kapsel := CapsuleMesh.new()

	kapsel.radius = NAHT_RADIUS
	kapsel.height = NAHT_LAENGE
	kapsel.radial_segments = 8
	kapsel.rings = 3

	var stoff := Look.glow(HEISS, 2.5)

	m.mesh = kapsel
	m.material_override = stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	a.add_child(m)
	m.global_position = ort

	_raupen.push_back({
		"node": m,
		"stoff": stoff,
		"zeit": 0.0,
	})

	return m


func _kuehlen(dt: float) -> void:
	for i: int in range(_raupen.size() - 1, -1, -1):
		var q := _raupen[i]

		if not _heil(q.node) or not is_instance_valid(q.stoff):
			_raupen.remove_at(i)
			continue

		q.zeit = float(q.zeit) + dt

		var f := clampf(float(q.zeit) / KUEHLZEIT, 0.0, 1.0)
		var stoff := q.stoff as StandardMaterial3D
		stoff.albedo_color = (HEISS * 2.5).lerp(KALT, smoothstep(0.0, 1.0, f))

		if f >= 1.0:
			stoff.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			stoff.albedo_color = KALT
			stoff.metallic = 0.65
			stoff.roughness = 0.66
			_raupen.remove_at(i)


func _verbindung_heil(q: Dictionary) -> bool:
	if not _heil(q.a) or not _heil(q.b) or not _heil(q.gelenk):
		return false

	var a := q.a as Loot
	var b := q.b as Loot

	if not is_instance_valid(a.mesh_i) or not is_instance_valid(b.mesh_i):
		return false

	return (
		is_equal_approx(a.share, float(q.anteil_a))
		and is_equal_approx(b.share, float(q.anteil_b))
		and a.mesh_i.mesh == q.mesh_a
		and b.mesh_i.mesh == q.mesh_b
	)


func _loesen(q: Dictionary) -> void:
	if is_instance_valid(q.gelenk):
		(q.gelenk as Generic6DOFJoint3D).queue_free()

	if is_instance_valid(q.naht):
		(q.naht as MeshInstance3D).queue_free()

	if _heil(q.a):
		var a := q.a as Loot

		if int(a.get_meta("geschweisst", 0)) == int(q.id_b):
			a.remove_meta("geschweisst")

		if _heil(q.b):
			a.remove_collision_exception_with(q.b)

	if _heil(q.b):
		var b := q.b as Loot

		if int(b.get_meta("geschweisst", 0)) == int(q.id_a):
			b.remove_meta("geschweisst")

		if _heil(q.a):
			b.remove_collision_exception_with(q.a)


func _pruefen() -> void:
	for i: int in range(_bindungen.size() - 1, -1, -1):
		var q := _bindungen[i]

		if _verbindung_heil(q):
			continue

		_loesen(q)
		_bindungen.remove_at(i)
		_melden("Schweißnaht getrennt")


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		return

	_tick += 1
	_zeit += dt

	if _tick % SUCHTAKT == 0:
		_bestand()

	if _tick % PRUEFTAKT == 0:
		_pruefen()

	_kuehlen(dt)
	_handbetrieb(dt)
	_armbetrieb(dt)


func _exit_tree() -> void:
	for q: Dictionary in _bindungen:
		_loesen(q)

	_bindungen.clear()

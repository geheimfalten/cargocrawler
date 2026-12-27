extends Node

## Tragbare Werkzeuge. Funktioniert auch ohne die Abbaustation.
## Der gemeinsame Erzbestand wird verwendet, falls er vorhanden ist.

const SPITZEN := {
	"ab_handbohrer": [-0.8, 4.0],
	"ab_brechhammer": [-0.75, 2.5],
	"ab_spreizkeil": [-0.45, 6.0],
}

var level: Level
var teile: Dictionary = {}
var werk: Stellwerk

var _tick := 0
var _zeit := 0.0
var _loot: Array[Loot] = []
var _vorher: Loot
var _spieler: Player
var _aussen: Node

var _arbeit := 0.0
var _ziel_id := 0
var _werkzeug_id := 0
var _effekt := 0.0

var _duesen: Array[Dictionary] = []
var _ventile: Array[Loot] = []
var _eigene_brocken: Array[Loot] = []

var _holo: Node3D
var _balken: Array[MeshInstance3D] = []
var _zahl: Label3D
var _scheibe: MeshInstance3D
var _messwert := 0.0
var _klickzeit := 0.0
var _audio: AudioStreamPlayer3D
var _ton: AudioStreamGeneratorPlayback
var _klickrest := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 483019

	var a: Variant = teile.get("aussen")
	if is_instance_valid(a):
		_aussen = a as Node

	_hologramm_bauen()
	_loot_suchen()
	_spieler_binden()


func _heil(n: Variant) -> bool:
	return is_instance_valid(n) and not (n as Node).is_queued_for_deletion()


func _melden(text: String) -> void:
	if is_instance_valid(werk):
		werk.gemeldet.emit(text)
	elif is_instance_valid(level) and is_instance_valid(level.netz):
		level.netz.gemeldet.emit(text)


func _spieler_binden() -> void:
	if not is_instance_valid(level) or not is_instance_valid(level.player):
		return

	if _spieler == level.player:
		return

	if is_instance_valid(_spieler):
		if _spieler.released.is_connected(_losgelassen):
			_spieler.released.disconnect(_losgelassen)

	_spieler = level.player
	if not _spieler.released.is_connected(_losgelassen):
		_spieler.released.connect(_losgelassen)


func _gehalten() -> Loot:
	if not is_instance_valid(_spieler):
		return null

	var n: Variant = _spieler.held
	return n as Loot if _heil(n) else null


func _loot_suchen() -> void:
	_loot.clear()

	var bestand: Array = teile.get("abbau_loot", [])
	if is_instance_valid(_aussen) and teile.has("abbau_loot"):
		for n: Variant in bestand:
			if _heil(n) and n is Loot:
				_loot.push_back(n)
	else:
		for l: Loot in Loot.all:
			if _heil(l) and l.is_inside_tree():
				_loot.push_back(l)

	for l: Loot in _loot:
		if not _heil(l):
			continue

		if l.id == "nd_einzel" and not l.has_meta("ladung"):
			l.set_meta("ladung", 1.0)

		if l.id == "o2_flasche":
			if not l.has_meta("o2"):
				l.set_meta("o2", 1.0 if bool(l.get_meta("voll", false)) else 0.0)
			_sauerstoff(l)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		return

	_tick += 1
	_zeit += dt
	_effekt = maxf(0.0, _effekt - dt)

	if not is_instance_valid(_spieler) or _spieler != level.player:
		_spieler_binden()

	if _tick % 6 == 0:
		_loot_suchen()

	var l := _gehalten()

	_messen(l, dt)
	_arbeiten(l, dt)
	_schieben(dt)
	_ventile_pruefen()

	_vorher = l


func _losgelassen(it: RigidBody3D) -> void:
	if not _heil(it) or not it is Loot:
		return

	var l := it as Loot
	if l.share < 0.98:
		return

	match l.id:
		"nd_einzel":
			_ankleben(l)
		"ab_felsanker":
			_verankern(l)


# --------------------------------------------------------------------
# Strahlungsmesser
# --------------------------------------------------------------------

func _hologramm_bauen() -> void:
	_holo = Node3D.new()
	level.add_child(_holo)
	_holo.visible = false

	var material := Look.glow(Color("42eada"), 1.2, 0.19)

	_scheibe = MeshInstance3D.new()
	var flaeche := CylinderMesh.new()
	flaeche.top_radius = 0.165
	flaeche.bottom_radius = 0.165
	flaeche.height = 0.0015
	flaeche.radial_segments = 36
	_scheibe.mesh = flaeche
	_scheibe.material_override = material
	_scheibe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_holo.add_child(_scheibe)

	for r: float in [0.052, 0.105, 0.164]:
		var ring := MeshInstance3D.new()
		var form := TorusMesh.new()
		form.inner_radius = r - 0.0012
		form.outer_radius = r + 0.0012
		form.rings = 36
		form.ring_segments = 5
		ring.mesh = form
		ring.material_override = Look.glow(Color("68f6e5"), 1.4, 0.55)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.position.y = 0.002
		_holo.add_child(ring)

	for i: int in 2:
		var strich := MeshInstance3D.new()
		var form := BoxMesh.new()
		form.size = Vector3(0.324, 0.001, 0.0015)
		strich.mesh = form
		strich.material_override = Look.glow(Color("42eada"), 1.0, 0.5)
		strich.rotation.y = float(i) * PI * 0.5
		strich.position.y = 0.003
		strich.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_holo.add_child(strich)

	_zahl = Label3D.new()
	_zahl.pixel_size = 0.00055
	_zahl.font_size = 56
	_zahl.outline_size = 3
	_zahl.position = Vector3(0, 0.158, 0)
	_zahl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_zahl.shaded = false
	_zahl.modulate = Color("70ffdf")
	_zahl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_holo.add_child(_zahl)

	_audio = AudioStreamPlayer3D.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 16000.0
	generator.buffer_length = 0.08
	_audio.stream = generator
	_audio.volume_db = -15.0
	_audio.max_distance = 5.0
	level.add_child(_audio)


func _balken_holen(i: int) -> MeshInstance3D:
	if i < _balken.size():
		return _balken[i]

	var m := MeshInstance3D.new()
	var form := BoxMesh.new()
	form.size = Vector3(0.009, 1.0, 0.009)
	m.mesh = form
	m.material_override = Look.glow(Color("68f6e5"), 1.4, 0.7)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_holo.add_child(m)
	_balken.push_back(m)
	return m


func _messen(l: Loot, dt: float) -> void:
	if not is_instance_valid(_holo):
		return

	if not _heil(l) or l.id != "sm_messgeraet" or l.share < 0.98:
		_holo.visible = false
		if is_instance_valid(_audio) and _audio.playing:
			_audio.stop()
			_ton = null
		return

	_holo.visible = true
	# Es steigt aus der Linse, bleibt aber aufrecht zum Träger, auch wenn das Gerät in der Pfote kippt.
	var lage := l.global_basis.orthonormalized()
	if is_instance_valid(_spieler):
		lage = _spieler.chest.global_basis.orthonormalized()
	_holo.global_transform = Transform3D(
		lage, l.global_transform * Vector3(0, 0.13, -0.02) + lage.y * 0.03
	)

	if is_instance_valid(_audio):
		_audio.global_position = _holo.global_position
		if not _audio.playing:
			_audio.play()
			_ton = _audio.get_stream_playback() as AudioStreamGeneratorPlayback

	if _tick % 6 == 0:
		_quellen(l)

	_klickzeit -= dt
	if _klickzeit <= 0.0:
		var rate := clampf(0.55 + sqrt(_messwert) * 2.7, 0.55, 28.0)
		_klickzeit = _rng.randf_range(0.65, 1.35) / rate
		_klickrest = 94

	_klicken()


func _quellen(messer: Loot) -> void:
	var quellen: Array[Dictionary] = []
	var gesehen := {}

	for l: Loot in _loot:
		if not _heil(l):
			continue

		var kraft := 0.0
		if l.id == "ab_erz_strahl":
			kraft = 36.0
		elif l.id == "batteriekern":
			kraft = 2.4
		elif l.id == "nm_zerfallsbatterie":
			kraft = 70.0

		if kraft > 0.0:
			quellen.push_back({"node": l, "kraft": kraft * l.share})
			gesehen[l.get_instance_id()] = true

	var stell := werk
	if not is_instance_valid(stell) and is_instance_valid(level.netz):
		stell = level.netz as Stellwerk

	if is_instance_valid(stell):
		for s: Stellwerk.Stellung in stell.stellungen.values():
			if s.artname != "reaktor" or s.g == null:
				continue
			if not _heil(s.g.node):
				continue
			var id := s.g.node.get_instance_id()
			if gesehen.has(id):
				continue
			quellen.push_back({
				"node": s.g.node,
				"kraft": 240.0 if s.g.laeuft else 12.0,
			})

	var raum := level.get_world_3d().direct_space_state
	var von := _holo.global_position
	var summe := 0.08
	var anzahl := 0

	for q: Dictionary in quellen:
		if not _heil(q.node):
			continue

		var n: Node3D = q.node
		var ziel := n.global_position
		var d := ziel - von
		var staerke := float(q.kraft) / maxf(0.09, d.length_squared())

		var ohne: Array[RID] = [messer.get_rid()]
		if n is CollisionObject3D:
			ohne.push_back((n as CollisionObject3D).get_rid())

		var h := raum.intersect_ray(
			PhysicsRayQueryParameters3D.create(
				von, ziel, Player.LAYER_WORLD, ohne
			)
		)

		if not h.is_empty():
			staerke /= 3.0

		summe += staerke

		var lokal := _holo.global_basis.inverse() * d
		var quer := Vector3(lokal.x, 0, lokal.z)
		var r := clampf(0.025 + d.length() * 0.010, 0.025, 0.153)
		var hoehe := clampf(log(1.0 + staerke) * 0.031, 0.008, 0.135)
		var farbwert := clampf(log(1.0 + staerke) / 4.0, 0.0, 1.0)

		var m := _balken_holen(anzahl)
		m.visible = true
		m.position = quer.normalized() * r + Vector3.UP * (hoehe * 0.5 + 0.004)
		m.scale = Vector3(1, hoehe, 1)

		var mat := m.material_override as StandardMaterial3D
		mat.albedo_color = Color("52efda").lerp(Color("ff3825"), farbwert)
		var farbe := mat.albedo_color
		farbe.a = 0.78
		mat.albedo_color = farbe

		anzahl += 1

	for i: int in range(anzahl, _balken.size()):
		if is_instance_valid(_balken[i]):
			_balken[i].visible = false

	_messwert = summe
	_zahl.text = "%.2f µSv/h" % summe
	_zahl.modulate = Color("68f6e5").lerp(
		Color("ff5436"), clampf(log(1.0 + summe) / 4.0, 0.0, 1.0)
	)


func _klicken() -> void:
	if not is_instance_valid(_ton):
		return

	var n := mini(1280, _ton.get_frames_available())
	if n <= 0:
		return

	var daten := PackedVector2Array()
	daten.resize(n)

	for i: int in n:
		var x := 0.0
		if _klickrest > 0:
			var f := float(_klickrest) / 94.0
			x = _rng.randf_range(-0.85, 0.85) * f * f
			_klickrest -= 1
		daten[i] = Vector2(x, x)

	_ton.push_buffer(daten)


# --------------------------------------------------------------------
# Navigationsdüsen
# --------------------------------------------------------------------

func _ankleben(d: Loot) -> void:
	if not _heil(d) or d.freeze:
		return
	if float(d.get_meta("ladung", 1.0)) <= 0.0 or d.has_meta("angeklebt"):
		return

	var p := d.global_position
	var achse := d.global_basis.z.normalized()
	var raum := level.get_world_3d().direct_space_state
	var ohne: Array[RID] = [d.get_rid()]

	var h := raum.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			p - achse * 0.025,
			p + achse * 0.12,
			Player.LAYER_ITEM,
			ohne
		)
	)

	if h.is_empty() or not _heil(h.collider) or not h.collider is Loot:
		return

	var ziel := h.collider as Loot
	if ziel == d or ziel.freeze or ziel.kg < 8.0 or ziel.share < 0.05:
		return

	var ort: Vector3 = h.position
	if ort.distance_to(p) > 0.12:
		return

	d.global_position = ort - achse * 0.002
	d.linear_velocity = ziel.linear_velocity
	d.angular_velocity = ziel.angular_velocity
	d.add_collision_exception_with(ziel)
	ziel.add_collision_exception_with(d)

	var gelenk := Generic6DOFJoint3D.new()
	level.add_child(gelenk)
	gelenk.global_transform = d.global_transform
	gelenk.exclude_nodes_from_collision = true

	# Alle sechs Freiheitsgrade werden auf null begrenzt.
	for ax: String in ["x", "y", "z"]:
		gelenk.set("linear_limit_%s/enabled" % ax, true)
		gelenk.set("linear_limit_%s/lower_distance" % ax, 0.0)
		gelenk.set("linear_limit_%s/upper_distance" % ax, 0.0)
		gelenk.set("angular_limit_%s/enabled" % ax, true)
		gelenk.set("angular_limit_%s/lower_angle" % ax, 0.0)
		gelenk.set("angular_limit_%s/upper_angle" % ax, 0.0)

	gelenk.node_a = gelenk.get_path_to(d)
	gelenk.node_b = gelenk.get_path_to(ziel)

	d.set_meta("angeklebt", true)

	var strahl := _duesenstrahl()
	_duesen.push_back({
		"duese": d,
		"ziel": ziel,
		"gelenk": gelenk,
		"strahl": strahl,
		"zeit": -1.5,
		"rest": float(d.get_meta("ladung", 1.0)),
	})

	_melden("Düse haftet. Schub in 1,5 s")


func _duesenstrahl() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 32
	p.lifetime = 0.28
	p.local_coords = false
	p.emitting = false
	p.visibility_aabb = AABB(Vector3(-2, -2, -3), Vector3(4, 4, 6))

	var m := ParticleProcessMaterial.new()
	m.gravity = Vector3.ZERO
	m.direction = Vector3.FORWARD
	m.spread = 12.0
	m.initial_velocity_min = 2.5
	m.initial_velocity_max = 4.7
	m.scale_min = 0.4
	m.scale_max = 1.0
	p.process_material = m

	var quad := QuadMesh.new()
	quad.size = Vector2(0.045, 0.045)

	var stoff := Look.glow(Color("79cfff"), 2.5, 0.65)
	stoff.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad.material = stoff
	p.draw_pass_1 = quad

	level.add_child(p)
	return p


func _duese_ab(q: Dictionary, leer: bool) -> void:
	if _heil(q.gelenk):
		(q.gelenk as Node).queue_free()
	if _heil(q.strahl):
		(q.strahl as Node).queue_free()

	if not _heil(q.duese):
		return

	var d: Loot = q.duese
	d.remove_meta("angeklebt")

	if leer:
		d.set_meta("ladung", 0.0)
		d.info = "Treibmittel verbraucht."

	if _heil(q.ziel):
		var ziel: Loot = q.ziel
		d.remove_collision_exception_with(ziel)
		ziel.remove_collision_exception_with(d)

	d.apply_central_impulse(-d.global_basis.z * 0.45)


func _schieben(dt: float) -> void:
	for i: int in range(_duesen.size() - 1, -1, -1):
		var q: Dictionary = _duesen[i]

		if not _heil(q.duese) or not _heil(q.ziel) or not _heil(q.gelenk):
			_duese_ab(q, false)
			_duesen.remove_at(i)
			continue

		var d: Loot = q.duese
		var ziel: Loot = q.ziel

		if d.share < 0.98 or ziel.freeze or d == _gehalten():
			_duese_ab(q, false)
			_duesen.remove_at(i)
			continue

		q["zeit"] = float(q.zeit) + dt
		if float(q.zeit) < 0.0:
			continue

		var rest := maxf(0.0, float(q.rest) - dt / 8.0)
		q["rest"] = rest
		d.set_meta("ladung", rest)

		var kraft := d.global_basis.z * 60.0
		ziel.sleeping = false
		d.sleeping = false
		ziel.apply_force(kraft, d.global_position - ziel.global_position)

		if _heil(q.strahl):
			var strahl: GPUParticles3D = q.strahl
			strahl.global_transform = d.global_transform.translated_local(
				Vector3(0, 0, -0.42)
			)
			strahl.emitting = true

		if rest <= 0.0:
			_duese_ab(q, true)
			_duesen.remove_at(i)
			_melden("Navigationsdüse leer")


# --------------------------------------------------------------------
# Gesteinswerkzeuge und Felsanker
# --------------------------------------------------------------------

func _ist_fels(n: Variant) -> bool:
	if not _heil(n) or not n is Node3D:
		return false

	var koerper := n as Node3D
	if bool(koerper.get_meta("fels", false)):
		return true

	for kind: Node in koerper.get_children():
		if kind is MeshInstance3D:
			var m := kind as MeshInstance3D
			if m.mesh != null and m.mesh.resource_path.contains("asteroid_"):
				return true

	return false


func _spitze(l: Loot, z: float, weit: float) -> Dictionary:
	var p := l.global_transform * Vector3(0, 0, z)
	var vor := -l.global_basis.z.normalized()
	var ohne: Array[RID] = [l.get_rid()]
	var raum := level.get_world_3d().direct_space_state

	var h := raum.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			p - vor * 0.12, p + vor * weit,
			Player.LAYER_WORLD | Player.LAYER_ITEM, ohne
		)
	)

	if h.is_empty() or not _heil(h.collider):
		return {}

	var ort: Vector3 = h.position
	if ort.distance_to(p) > weit:
		return {}

	return h


func _verankern(l: Loot) -> void:
	if l.freeze:
		return

	var h := _spitze(l, -0.35, 0.16)
	if h.is_empty() or not _ist_fels(h.collider):
		return

	var p: Vector3 = h.position
	var n: Vector3 = h.normal

	var achse := Vector3.UP
	if absf(n.dot(achse)) > 0.95:
		achse = Vector3.RIGHT

	l.global_transform = Transform3D(
		Basis.looking_at(-n, achse),
		p + n * 0.22
	)

	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
	l.set_meta("felsanker", true)
	l.info = "Im Fels verankert."
	l.reset_physics_interpolation()

	Fx.dust(p, n)
	_melden("Felsanker sitzt")


func _arbeiten(l: Loot, dt: float) -> void:
	if not _heil(l) or not SPITZEN.has(l.id) or l.share < 0.98:
		_arbeit = 0.0
		_ziel_id = 0
		_werkzeug_id = 0
		return

	var daten: Array = SPITZEN[l.id]
	var h := _spitze(l, float(daten[0]), 0.25)

	if h.is_empty():
		_arbeit = 0.0
		_ziel_id = 0
		return

	var n := h.collider as Node3D
	if not _heil(n):
		return

	var keil := l.id == "ab_spreizkeil"
	var brocken := n is Loot and (n as Loot).id.begins_with("brocken_")

	if not _ist_fels(n) and not (keil and brocken):
		_arbeit = 0.0
		_ziel_id = 0
		return

	if _ziel_id != n.get_instance_id() or _werkzeug_id != l.get_instance_id():
		_arbeit = 0.0
		_ziel_id = n.get_instance_id()
		_werkzeug_id = l.get_instance_id()

	_arbeit += dt

	var ort: Vector3 = h.position
	var normal: Vector3 = h.normal

	if _effekt <= 0.0:
		_effekt = 0.22 if keil else 0.13

		Fx.sparks(ort, normal)
		Fx.dust(ort, normal)

		if is_instance_valid(_spieler):
			var rueck := 1.4 if keil else 2.6
			if l.id == "ab_brechhammer":
				rueck = 4.2
			_spieler._impulse(l.global_basis.z * rueck)

	if _arbeit < float(daten[1]):
		return

	var art := ""
	if brocken:
		var sorten: Array[String] = ["eisen", "nickel", "eis", "kristall", "strahl"]
		art = sorten[_rng.randi_range(0, sorten.size() - 1)]

	var seite := l.global_basis.x
	var menge := 2 if keil else 1
	var erzeugt := 0

	for i: int in menge:
		var d := -1.0 if i == 0 else 1.0
		var p := ort + normal * 0.4

		if keil:
			p += seite * d * 0.29

		var neu := _erz(
			p,
			normal * 0.62 + seite * d * 0.30,
			art
		)

		if neu:
			erzeugt += 1

	if erzeugt > 0:
		_arbeit = 0.0
		Fx.dust(ort, normal)

		if brocken and _heil(n):
			n.queue_free()
			_ziel_id = 0
			_melden("Gesteinsbrocken gespalten")
	else:
		_arbeit = maxf(0.0, float(daten[1]) - 0.5)


func _erz(p: Vector3, v: Vector3, art: String) -> Loot:
	if is_instance_valid(_aussen):
		return _aussen.call("erz", p, v, art) as Loot

	# Außerhalb der Abbaustation gibt es keine registrierten Adern.
	for i: int in range(_eigene_brocken.size() - 1, -1, -1):
		if not _heil(_eigene_brocken[i]):
			_eigene_brocken.remove_at(i)

	if _eigene_brocken.size() >= 40:
		var alt := _eigene_brocken[0]
		var bezug := p

		if is_instance_valid(_spieler) and is_instance_valid(_spieler.chest):
			bezug = _spieler.chest.global_position

		if _heil(alt) and not alt.has_meta("erz_behalten"):
			if alt.global_position.distance_to(bezug) > 25.0:
				alt.queue_free()
				_eigene_brocken.pop_front()

		if _eigene_brocken.size() >= 40:
			_melden("Zu viel loses Erz: erst abtransportieren")
			return null

	var daten := {
		"eisen": ["Eisenerz", 30.0, 45],
		"nickel": ["Nickelerz", 26.0, 80],
		"eis": ["Wassereis", 12.0, 20],
		"kristall": ["Kristall", 9.0, 160],
		"strahl": ["Strahlendes Erz", 22.0, 240],
	}

	var neu: Loot

	if daten.has(art):
		var q: Array = daten[art]
		neu = Loot.make("ab_erz_" + art, q[0], float(q[1]), int(q[2]))
	else:
		art = "gestein"
		neu = Loot.make(
			"splitter_%d" % _rng.randi_range(1, 4),
			"Taubes Gestein", 8.0, 3
		)

	neu.set_meta("erz", art)
	neu.position = level.to_local(p)
	level.add_child(neu)
	neu.linear_velocity = v
	_eigene_brocken.push_back(neu)
	return neu


# --------------------------------------------------------------------
# Sauerstoff
# --------------------------------------------------------------------

func _sauerstoff(l: Loot) -> void:
	if not _heil(l):
		return

	if l.has_meta("vent_bis") and not _ventile.has(l):
		_ventile.push_back(l)

	var f := float(l.get_meta("o2", 0.0))

	if l.share >= 0.98 or f <= 0.05 or l.has_meta("o2_leck"):
		return

	l.set_meta("o2_leck", true)
	l.set_meta("o2", 0.0)
	l.set_meta("bar", 0.0)
	l.set_meta("voll", false)

	if l.freeze and bool(l.get_meta("im_fueller", false)):
		l.freeze = false
		l.collision_layer = Player.LAYER_ITEM
		l.remove_meta("im_fueller")

	l.vent = Vector3(
		_rng.randf_range(-0.35, 0.35),
		-1.0,
		_rng.randf_range(-0.35, 0.35)
	).normalized() * (15.0 + 30.0 * f)

	l.set_meta("vent_bis", Time.get_ticks_msec() + roundi(1000.0 + f * 2500.0))
	l.sleeping = false
	l.kg = maxf(0.25, 9.0 * l.share)
	l.mass = l.kg
	l.value = roundi(40.0 * l.share)
	l.info = "Flasche undicht."

	if not _ventile.has(l):
		_ventile.push_back(l)

	var feuer := Feuer.bei(level)
	if feuer.brennt_bei(l.global_position, 1.7):
		feuer.zuenden(l.global_position, 2.5)

	Fx.dust(l.global_position, -(l.global_basis * l.vent.normalized()))
	_melden("Sauerstoff tritt aus")


func _ventile_pruefen() -> void:
	var jetzt := Time.get_ticks_msec()

	for i: int in range(_ventile.size() - 1, -1, -1):
		var l := _ventile[i]

		if not _heil(l):
			_ventile.remove_at(i)
			continue

		if jetzt >= int(l.get_meta("vent_bis", 0)):
			l.vent = Vector3.ZERO
			l.remove_meta("vent_bis")
			_ventile.remove_at(i)
			continue

		if _tick % 6 == 0:
			var feuer := Feuer.bei(level)
			if feuer.brennt_bei(l.global_position, 1.2):
				feuer.zuenden(l.global_position, 2.0)

			Fx.dust(
				l.global_position + l.global_basis.y * 0.28,
				-(l.global_basis * l.vent.normalized())
			)


func _exit_tree() -> void:
	if is_instance_valid(_spieler):
		if _spieler.released.is_connected(_losgelassen):
			_spieler.released.disconnect(_losgelassen)

	for q: Dictionary in _duesen:
		_duese_ab(q, false)

	if is_instance_valid(_audio):
		_audio.stop()

extends Node

## Mechanische Containerverriegelungen auf dem Dach.
## Die vier Halterungen sind unabhängig voneinander schneidbar.
## Nach dem Lösen muss der Container den Fangbereich einmal verlassen.

const RAHMEN := ["rahmen_1", "rahmen_2"]
const INTERVALL := 0.25
const SUCHTAKT := 6
const FANGRADIUS := 0.9
const MAX_TEMPO := 0.6
const MAX_LAENGE := 3.4
const ECK_X := 1.43
const ECK_Y := -0.015
const ECK_Z := 1.22
const SICHTWEITE := 0.3
const HALT_SPIEL := 0.06
const HALTERZAHL := 4
const VORZEICHEN := [-1.0, 1.0]

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _plaetze: Array[Dictionary] = []
var _uhr := 0.0
var _tick := 0
var _letzte_suche := -SUCHTAKT


func _ready() -> void:
	for key: String in RAHMEN:
		var n: Variant = teile.get(key)

		if not _heil(n):
			continue

		var rahmen := n as Node3D

		if not rahmen.has_meta("rahmen"):
			continue

		var platz: Variant = rahmen.get_meta("rahmen")

		if not platz is Transform3D:
			continue

		var container: Loot = null

		if rahmen.has_meta("container"):
			var alt: Variant = rahmen.get_meta("container")

			if _heil(alt) and alt is Loot:
				container = alt as Loot

		if not _heil(container) and key == "rahmen_1":
			var erster: Variant = teile.get("container_1")

			if _heil(erster) and erster is Loot:
				var l := erster as Loot

				if l.freeze and not l.mounts.is_empty():
					container = l

		var belegt := _heil(container) and container.freeze

		rahmen.set_meta("belegt", belegt)

		if belegt:
			rahmen.set_meta("container", container)

		_plaetze.push_back({
			"key": key,
			"rahmen": rahmen,
			"platz": platz,
			"container": container,
			"belegt": belegt,
			"gesperrt": {},
		})


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and not (n as Node).is_queued_for_deletion()
		and (n as Node).is_inside_tree()
	)


func _melden(text: String) -> void:
	if is_instance_valid(werk):
		werk.gemeldet.emit(text)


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


func _container(l: Loot) -> bool:
	if not _heil(l) or l.freeze or _pfote(l):
		return false

	if l.piece or not l.mounts.is_empty():
		return false

	if l.share < 0.75:
		return false

	if l.id == "ut_container_halb":
		return true

	if not l.id.begins_with("ct_container_"):
		return false

	if not is_instance_valid(l.mesh_i) or l.mesh_i.mesh == null:
		return false

	var b := l.mesh_i.mesh.get_aabb()
	return b.get_longest_axis_size() < MAX_LAENGE


func _frei(q: Dictionary) -> void:
	if not bool(q.belegt):
		return

	var gesperrt: Dictionary = q.gesperrt

	if _heil(q.container):
		var l := q.container as Loot

		gesperrt[l.get_instance_id()] = l

		if l.has_meta("rahmen"):
			l.remove_meta("rahmen")

	if _heil(q.rahmen):
		var n := q.rahmen as Node3D
		n.set_meta("belegt", false)

		if n.has_meta("container"):
			n.remove_meta("container")

	q.container = null
	q.belegt = false

	_melden("Container frei")


func _zustand(q: Dictionary) -> void:
	if not bool(q.belegt):
		return

	if not _heil(q.container):
		_frei(q)
		return

	var l := q.container as Loot

	if not l.freeze or l.mounts.is_empty():
		_frei(q)


func _sperren_pruefen(q: Dictionary) -> void:
	var gesperrt: Dictionary = q.gesperrt
	var platz: Transform3D = q.platz

	for id: int in gesperrt.keys():
		var n: Variant = gesperrt[id]

		if not _heil(n):
			gesperrt.erase(id)
			continue

		var l := n as Loot

		if l.global_position.distance_squared_to(platz.origin) > FANGRADIUS * FANGRADIUS:
			gesperrt.erase(id)


func _kandidat(q: Dictionary, liste: Array[Loot]) -> Loot:
	var platz: Transform3D = q.platz
	var gesperrt: Dictionary = q.gesperrt
	var best: Loot = null
	var weit := FANGRADIUS * FANGRADIUS

	for l: Loot in liste:
		if not _container(l):
			continue

		if gesperrt.has(l.get_instance_id()):
			continue

		if l.linear_velocity.length_squared() >= MAX_TEMPO * MAX_TEMPO:
			continue

		var d := l.global_position.distance_squared_to(platz.origin)

		if d <= weit:
			best = l
			weit = d

	return best


func _halterung(l: Loot, xf: Transform3D) -> bool:
	if not _heil(l) or not is_instance_valid(level):
		return false

	var vorher := l.mounts.size()

	level._halterung(l, xf, "halterung")

	if l.mounts.size() <= vorher:
		return false

	var b := l.mounts[-1] as MeshInstance3D

	if not is_instance_valid(b):
		return false

	if is_instance_valid(level.sight):
		level.sight.add(
			b,
			level.sight.room_at(b.global_position, SICHTWEITE)
		)

	if not level._an_wand(b.global_position):
		var an: Node3D = level._halt_bei(b.global_position)

		if is_instance_valid(an):
			level._sitz.push_back([
				b,
				l,
				an,
				level._weite(an, b.global_position) + HALT_SPIEL,
			])

	return true


func _halter_entfernen(l: Loot) -> void:
	if not _heil(l) or not is_instance_valid(level):
		return

	for m: Node3D in l.mounts.duplicate():
		for i: int in range(level._sitz.size() - 1, -1, -1):
			var q: Array = level._sitz[i]

			if q.size() >= 2 and q[0] == m and q[1] == l:
				level._sitz.remove_at(i)

		for i: int in range(level.brackets.size() - 1, -1, -1):
			var q: Dictionary = level.brackets[i]

			if q.get("node") == m and q.get("loot") == l:
				level.brackets.remove_at(i)

		if is_instance_valid(m):
			l.unmount(m)
		else:
			l.mounts.erase(m)

	l.mounts0 = l.mounts.size()


func _einsetzen(q: Dictionary, l: Loot) -> void:
	if not _heil(q.rahmen) or not _container(l):
		return

	var rahmen := q.rahmen as Node3D

	if not Netz.heil(rahmen) or bool(q.belegt):
		return

	var platz: Transform3D = q.platz
	var alt := l.global_transform
	var v := l.linear_velocity
	var w := l.angular_velocity

	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.global_transform = platz
	l.reset_physics_interpolation()

	var zahl := 0

	for sx: float in VORZEICHEN:
		for sz: float in VORZEICHEN:
			var ecke := Vector3(sx * ECK_X, ECK_Y, sz * ECK_Z)
			var xf := platz.translated_local(ecke)

			if _halterung(l, xf):
				zahl += 1

	if zahl != HALTERZAHL:
		_halter_entfernen(l)

		if _heil(l):
			l.global_transform = alt
			l.linear_velocity = v
			l.angular_velocity = w
			l.reset_physics_interpolation()

		_melden("Container nicht verriegelt")
		return

	l.mounts0 = l.mounts.size()
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
	l.set_meta("draussen", true)
	l.set_meta("rahmen", rahmen)

	rahmen.set_meta("container", l)
	rahmen.set_meta("belegt", true)

	q.container = l
	q.belegt = true

	Fx.sparks(platz.origin, platz.basis.y)
	_melden("Container eingerastet")


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		return

	_tick += 1
	_uhr += dt

	if _uhr < INTERVALL or _tick - _letzte_suche < SUCHTAKT:
		return

	_uhr = fmod(_uhr, INTERVALL)
	_letzte_suche = _tick

	var frei: Array[Dictionary] = []

	for q: Dictionary in _plaetze:
		_zustand(q)

		if not _heil(q.rahmen):
			continue

		if not Netz.heil(q.rahmen):
			continue

		_sperren_pruefen(q)

		if not bool(q.belegt):
			frei.push_back(q)

	if frei.is_empty():
		return

	var liste: Array[Loot] = []

	for l: Loot in Loot.all:
		if _container(l):
			liste.push_back(l)

	for q: Dictionary in frei:
		var l := _kandidat(q, liste)

		if _heil(l):
			_einsetzen(q, l)

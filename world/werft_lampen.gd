extends Node

## Ortsunabhängige Arbeitslampen.
## Benötigt ausschließlich level.
## Die Lichtquellen hängen unmittelbar an den beweglichen Loot-Körpern.

const SUCHTAKT := 20
const MAX_LICHTER := 24
const BRUCHSTOSS := 1.8
const HEILANTEIL := 0.98
const FLACKERZEIT := 0.6
const FUNKEN_MIN := 6.0
const FUNKEN_MAX := 14.0
const SPLITTERZAHL := 6
const SPLITTER_KG := 0.04
const SPLITTER_WERT := 1
const SPLITTER_MIN := 0.6
const SPLITTER_MAX := 1.6
const DREHZAHL := 2.0
const STARTWERT := 731904
const WARM := Color("ffd98a")
const WARNLICHT := Color("ff922c")

# Energie, Reichweite, lokaler Lichtpunkt, Spotwinkel.
const DATEN := {
	"ut_lampe_klemm": [1.2, 6.0, Vector3(0, 0.215, -0.085), 0.0],
	"ut_lampe_kaefig": [0.9, 4.0, Vector3(0, 0.155, 0), 0.0],
	"ut_lampe_gitter": [1.4, 6.0, Vector3(0, 0.085, -0.075), 0.0],
	"ut_lampe_magnet": [0.8, 4.5, Vector3(0, 0.075, -0.045), 0.0],
	"ut_lampe_rundum": [2.5, 9.0, Vector3(0, 0.185, 0), 40.0],
	"ut_lampe_strahler": [3.0, 11.0, Vector3(0, 0.245, -0.13), 60.0],
}

var level: Level

var _rng := RandomNumberGenerator.new()
var _tick := 0
var _zeit := 0.0
var _lampen: Dictionary = {}
var _quellen: Array[Dictionary] = []
var _wahl_neu := true
var _doppelt := false


func _ready() -> void:
	if not is_instance_valid(level):
		set_physics_process(false)
		return

	# Verhindert doppelte Beleuchtung, wenn die Werft und später
	# die gemeinsamen Handgeräte denselben Knoten anlegen.
	var alt: Variant = level.get_meta("werft_lampen_node") if level.has_meta("werft_lampen_node") else null

	if is_instance_valid(alt) and alt != self:
		_doppelt = true
		set_physics_process(false)
		queue_free()
		return

	level.set_meta("werft_lampen_node", self)

	_rng.seed = STARTWERT
	_suchen()
	_auswaehlen()


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and (n as Node).is_inside_tree()
		and not (n as Node).is_queued_for_deletion()
	)


func _melden(text: String) -> void:
	if not is_instance_valid(level):
		return

	var netz := level.netz

	if is_instance_valid(netz):
		netz.gemeldet.emit(text)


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


func _spielerort() -> Vector3:
	if is_instance_valid(level):
		var pl := level.player

		if is_instance_valid(pl) and is_instance_valid(pl.chest):
			return pl.chest.global_position

		var kamera := level.get_viewport().get_camera_3d()

		if is_instance_valid(kamera):
			return kamera.global_position

	return Vector3.ZERO


func _suchen() -> void:
	for l: Loot in Loot.all:
		if not _heil(l):
			continue

		if not l.id.begins_with("ut_lampe_"):
			continue

		if not level.is_ancestor_of(l):
			continue

		var id := l.get_instance_id()

		if not _lampen.has(id):
			_anmelden(l)

	for id: int in _lampen.keys():
		var q: Dictionary = _lampen[id]

		if not _heil(q.loot):
			_lampen.erase(id)

	for i: int in range(_quellen.size() - 1, -1, -1):
		var q := _quellen[i]

		if not _heil(q.licht) or not _heil(q.loot):
			_quellen.remove_at(i)

	_wahl_neu = true


func _anmelden(l: Loot) -> void:
	if not _heil(l):
		return

	var kaputt := (
		l.id == "ut_lampe_kaputt"
		or l.piece
		or l.share < HEILANTEIL
		or bool(l.get_meta("zerbrochen", false))
	)

	var q := {
		"loot": l,
		"vorher": l.linear_velocity,
		"pfote": _pfote(l),
		"kaputt": kaputt,
		"flackern": 0.0,
		"funken": _rng.randf_range(FUNKEN_MIN, FUNKEN_MAX),
		"quellen": [],
	}

	_lampen[l.get_instance_id()] = q

	if kaputt:
		return

	if l.id == "ut_lampe_kette":
		for i: int in 6:
			var x := -0.625 + float(i) * 0.25
			_licht(q, Vector3(x, 0.045, 0), 0.25, 2.2, 0.0)
	elif DATEN.has(l.id):
		var d: Array = DATEN[l.id]
		_licht(q, d[2], float(d[0]), float(d[1]), float(d[3]))


func _licht(
	q: Dictionary,
	ort: Vector3,
	energie: float,
	weite: float,
	winkel: float
) -> void:
	if not _heil(q.loot):
		return

	var l := q.loot as Loot
	var licht: Light3D

	if winkel > 0.0:
		var spot := SpotLight3D.new()
		spot.spot_angle = winkel
		spot.spot_range = weite
		spot.spot_attenuation = 0.85
		licht = spot
	else:
		var omni := OmniLight3D.new()
		omni.omni_range = weite
		omni.omni_attenuation = 0.95
		licht = omni

	licht.light_color = WARNLICHT if l.id == "ut_lampe_rundum" else WARM
	licht.light_energy = 0.0
	licht.shadow_enabled = false
	licht.visible = false
	licht.position = ort

	l.add_child(licht)

	var quelle := {
		"loot": l,
		"licht": licht,
		"energie": energie,
		"aktiv": false,
		"abstand": INF,
	}

	(q.quellen as Array).push_back(quelle)
	_quellen.push_back(quelle)


func _naeher(a: Dictionary, b: Dictionary) -> bool:
	return float(a.abstand) < float(b.abstand)


func _auswaehlen() -> void:
	var p := _spielerort()
	var liste: Array[Dictionary] = []

	for q: Dictionary in _quellen:
		q.aktiv = false

		if not _heil(q.licht) or not _heil(q.loot):
			continue

		var licht := q.licht as Light3D
		var l := q.loot as Loot
		var id := l.get_instance_id()

		licht.visible = false
		licht.light_energy = 0.0

		if not _lampen.has(id):
			continue

		var zustand: Dictionary = _lampen[id]

		if bool(zustand.kaputt) and float(zustand.flackern) <= 0.0:
			continue

		q.abstand = licht.global_position.distance_squared_to(p)
		liste.push_back(q)

	liste.sort_custom(_naeher)

	for i: int in mini(MAX_LICHTER, liste.size()):
		liste[i].aktiv = true

	_wahl_neu = false


func _ausfall(q: Dictionary, stoss: bool) -> void:
	if bool(q.kaputt) or not _heil(q.loot):
		return

	var l := q.loot as Loot

	q.kaputt = true
	q.flackern = FLACKERZEIT
	q.funken = _rng.randf_range(FUNKEN_MIN, FUNKEN_MAX)

	Fx.sparks(l.global_position, l.global_basis.y)

	if stoss:
		l.set_meta("zerbrochen", true)
		l.title = "Zerbrochene Lampe"
		l.value = 1

		_splitter(l)
		_melden("Lampenglas zerbrochen")
	else:
		_melden("Lampe beschädigt")

	_wahl_neu = true


func _richtung() -> Vector3:
	var z := _rng.randf_range(-1.0, 1.0)
	var a := _rng.randf_range(0.0, TAU)
	var r := sqrt(maxf(0.0, 1.0 - z * z))

	return Vector3(cos(a) * r, z, sin(a) * r)


func _splitter(l: Loot) -> void:
	if not _heil(l) or not is_instance_valid(level):
		return

	var mitte := l.global_position

	if is_instance_valid(l.mesh_i) and l.mesh_i.mesh != null:
		mitte = l.mesh_i.global_transform * l.mesh_i.mesh.get_aabb().get_center()

	for i: int in SPLITTERZAHL:
		var d := _richtung()

		var s := Loot.make(
			"splitter_1",
			"Glassplitter",
			SPLITTER_KG,
			SPLITTER_WERT,
			"Bruchstück einer Arbeitslampe."
		)

		s.look = Look.glow(Color(0.65, 0.79, 0.81), 0.65)
		s.set_meta("glas", true)

		level.add_child(s)

		s.global_position = mitte + d * 0.12
		s.linear_velocity = d * _rng.randf_range(SPLITTER_MIN, SPLITTER_MAX)
		s.angular_velocity = _richtung() * _rng.randf_range(1.0, 5.0)
		s.reset_physics_interpolation()


func _lampe(q: Dictionary, dt: float) -> void:
	if not _heil(q.loot):
		return

	var l := q.loot as Loot
	var v := l.linear_velocity
	var vorher: Vector3 = q.vorher
	var pfote := _pfote(l)
	var stase := bool(l.get_meta("stase", false))

	if not bool(q.kaputt):
		if l.piece or l.share < HEILANTEIL:
			_ausfall(q, false)
		elif (
			not pfote
			and not bool(q.pfote)
			and not stase
			and not l.freeze
			and v.distance_squared_to(vorher) > BRUCHSTOSS * BRUCHSTOSS
		):
			_ausfall(q, true)

	q.vorher = v
	q.pfote = pfote

	var faktor := 1.0

	if bool(q.kaputt):
		var rest := float(q.flackern)

		if rest > 0.0:
			rest = maxf(0.0, rest - dt)
			q.flackern = rest

			faktor = (
				_rng.randf_range(0.05, 1.25)
				* rest / FLACKERZEIT
			)

			if rest <= 0.0:
				_wahl_neu = true
		else:
			faktor = 0.0

		if l.id == "ut_lampe_kaputt" and not l.piece:
			q.funken = float(q.funken) - dt

			if float(q.funken) <= 0.0:
				q.funken = _rng.randf_range(FUNKEN_MIN, FUNKEN_MAX)

				Fx.sparks(
					l.global_transform * Vector3(0, 0.17, 0),
					l.global_basis.y
				)

	for quelle: Dictionary in q.quellen:
		if not _heil(quelle.licht):
			continue

		var licht := quelle.licht as Light3D
		var an := bool(quelle.aktiv) and faktor > 0.0

		licht.visible = an
		licht.light_energy = float(quelle.energie) * faktor if an else 0.0

		if an and l.id == "ut_lampe_rundum":
			licht.rotation.y = fposmod(_zeit * TAU * DREHZAHL, TAU)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		return

	_tick += 1
	_zeit += dt

	if _tick % SUCHTAKT == 0:
		_suchen()

	if _wahl_neu:
		_auswaehlen()

	for q: Dictionary in _lampen.values():
		_lampe(q, dt)


func _exit_tree() -> void:
	if _doppelt:
		return

	for q: Dictionary in _quellen:
		if is_instance_valid(q.licht):
			(q.licht as Light3D).queue_free()

	_quellen.clear()
	_lampen.clear()

	if is_instance_valid(level):
		if level.has_meta("werft_lampen_node") and level.get_meta("werft_lampen_node") == self:
			level.remove_meta("werft_lampen_node")

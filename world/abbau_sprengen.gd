extends Node

## Bergbau-Minispiel am vorhandenen Bohrloch.
## Spielwerte für Einsatz, Wirkung und Nachschub.
## Ohne Bohrloch und Fels bleibt der Knoten inaktiv.

const SUCHTAKT := 6
const STARTWERT := 84723
const ROHRE_MAX := 3
const ROHRE_KISTE := 4
const ROHR_RADIUS := 0.5
const KAPPE_RADIUS := 0.6
const EINSETZTEMPO := 0.8
const EINSETZZEIT := 0.42
const KURBELZEIT := 1.5
const KABELWEITE := 5.0
const SICHERHEIT := 6.0
const WIRKWEITE := 9.0
const VERDAEMMUNG := 0.4
const BROCKEN := 6
const MIT_KAPPE := 1.5
const ERZ_MIN := 0.8
const ERZ_MAX := 3.0
const NACHSCHUBZEIT := 20.0
const NACHSCHUB_MAX := 3
const BLITZZEIT := 0.24
const STAUBZEIT := 1.15
const STAUBTAKT := 0.09

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _rng := RandomNumberGenerator.new()
var _tick := 0
var _bereit := false
var _mitte := Vector3.ZERO
var _oben := Vector3.UP
var _plaetze: Array[Transform3D] = []
var _rohre: Array[Loot] = []
var _kappe: Loot
var _einsetzen: Array[Dictionary] = []
var _loot: Array[Loot] = []
var _rollen: Array[Loot] = []

var _kurbel := 0.0
var _prozent := -1
var _zuender: Loot
var _warte_auf_loslassen := false
var _meldung := ""

var _nachschub := -1.0
var _lieferungen := 0
var _blitz: OmniLight3D
var _blitzzeit := 0.0
var _staub := 0.0
var _staubuhr := 0.0


func _ready() -> void:
	_rng.seed = STARTWERT

	if not _heil(teile.get("bohrloch")) or not _heil(teile.get("fels")):
		set_physics_process(false)
		return

	_blitz = OmniLight3D.new()
	_blitz.light_color = Color(1.0, 0.81, 0.52)
	_blitz.omni_range = 12.0
	_blitz.light_energy = 0.0
	_blitz.shadow_enabled = false
	add_child(_blitz)

	# Die Felskollision ist erst im Physikschritt sicher abfragbar.
	set_physics_process(true)


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and (n as Node).is_inside_tree()
		and not (n as Node).is_queued_for_deletion()
	)


func _ganz(l: Loot) -> bool:
	return (
		_heil(l)
		and not l.piece
		and l.share >= 0.98
	)


func _melden(text: String) -> void:
	if _meldung == text:
		return

	_meldung = text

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


func _bestand() -> void:
	_loot.clear()
	_rollen.clear()

	for l: Loot in Loot.all:
		if not _heil(l):
			continue

		if not level.is_ancestor_of(l):
			continue

		_loot.push_back(l)

		if l.id == "ut_zuendkabelrolle" and _ganz(l):
			_rollen.push_back(l)


# --------------------------------------------------------------------
# Ausrüstung auf der Felsfläche
# --------------------------------------------------------------------

func _felsort(p: Vector3) -> Dictionary:
	if not is_instance_valid(level):
		return {}

	var fels: Variant = teile.get("fels")

	if not _heil(fels):
		return {}

	var raum := level.get_world_3d().direct_space_state
	var ohne: Array[RID] = []

	for i: int in 12:
		var h := raum.intersect_ray(
			PhysicsRayQueryParameters3D.create(
				p + Vector3.UP * 5.0,
				p - Vector3.UP * 7.0,
				Player.LAYER_WORLD,
				ohne
			)
		)

		if h.is_empty() or not is_instance_valid(h.collider):
			return {}

		if h.collider == fels:
			return h

		ohne.push_back(h.rid)

	return {}


func _aufbauen() -> bool:
	var loch: Variant = teile.get("bohrloch")

	if not _heil(loch) or not _heil(teile.get("fels")):
		return false

	var n := loch as Node3D
	var h := _felsort(n.global_position)

	if h.is_empty():
		return false

	_mitte = h.position
	_oben = (h.normal as Vector3).normalized()

	if _oben.y < 0.0:
		_oben = -_oben

	_plaetze.clear()

	var start := _rng.randf_range(0.0, TAU)

	for i: int in 8:
		var gefunden := false

		for versuch: int in 20:
			var winkel := (
				start
				+ TAU * float(i) / 8.0
				+ _rng.randf_range(-0.12, 0.12)
			)

			var r := _rng.randf_range(1.15, 1.78)
			var p := _mitte + Vector3(cos(winkel), 0, sin(winkel)) * r
			var treffer := _felsort(p)

			if treffer.is_empty():
				continue

			var ort: Vector3 = treffer.position
			var normal: Vector3 = treffer.normal

			if normal.y < 0.45:
				continue

			var frei := true

			for alt: Transform3D in _plaetze:
				if alt.origin.distance_to(ort) < 0.54:
					frei = false
					break

			if not frei:
				continue

			var b := MeshKit.basis_y(normal)
			b = b * Basis(Vector3.UP, _rng.randf_range(-0.4, 0.4))

			_plaetze.push_back(Transform3D(b, ort + normal * 0.025))
			gefunden = true
			break

		if not gefunden:
			_plaetze.clear()
			return false

	_kiste()

	_ablegen(
		"ut_bohrlochkappe", "Bohrlochkappe",
		1.0, 25, _plaetze[5]
	)

	_ablegen(
		"ut_zuender", "Zündkasten",
		3.0, 90, _plaetze[6]
	)

	_ablegen(
		"ut_zuendkabelrolle", "Zündkabelrolle",
		2.5, 40, _plaetze[7]
	)

	_blitz.global_position = _mitte + _oben * 0.65
	_bereit = true

	_bestand()
	return true


func _ablegen(
	id: String,
	titel: String,
	kg: float,
	wert: int,
	xf: Transform3D
) -> Loot:
	var l := Loot.make(id, titel, kg, wert)

	l.set_meta("draussen", true)

	level.add_child(l)

	if is_instance_valid(l.mesh_i) and l.mesh_i.mesh != null:
		var b := l.mesh_i.mesh.get_aabb()
		xf.origin -= xf.basis.y * b.position.y

	l.global_transform = xf
	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.reset_physics_interpolation()

	return l


func _kiste() -> void:
	if _plaetze.size() < 5 or not is_instance_valid(level):
		return

	var kiste := _ablegen(
		"ut_sprengkiste", "Sprengkiste",
		4.0, 80, _plaetze[0]
	)

	kiste.set_meta("sprengkiste", true)

	for i: int in ROHRE_KISTE:
		var l := _ablegen(
			"ut_ladungsrohr", "Ladungsrohr",
			1.4, 60, _plaetze[i + 1]
		)

		l.set_meta("ladung", true)


# --------------------------------------------------------------------
# Einsetzen am Bohrloch
# --------------------------------------------------------------------

func _aufraeumen() -> void:
	for i: int in range(_rohre.size() - 1, -1, -1):
		var l := _rohre[i]

		if not _ganz(l) or not l.freeze:
			_rohre.remove_at(i)

			if _heil(l):
				l.remove_meta("im_loch")
				l.freeze = false
				l.collision_layer = Player.LAYER_ITEM

	if is_instance_valid(_kappe):
		if not _ganz(_kappe) or not _kappe.freeze:
			if _heil(_kappe):
				_kappe.remove_meta("im_loch")
				_kappe.freeze = false
				_kappe.collision_layer = Player.LAYER_ITEM

			_kappe = null
	else:
		_kappe = null


func _wartet(l: Loot) -> bool:
	for q: Dictionary in _einsetzen:
		if _heil(q.loot) and q.loot == l:
			return true

	return false


func _ueber_loch(l: Loot, radius: float) -> bool:
	if not _ganz(l) or l.freeze or _pfote(l) or _wartet(l):
		return false

	var d := l.global_position - _mitte
	var h := d.dot(_oben)

	if h < -0.05 or h > 0.85:
		return false

	if d.slide(_oben).length_squared() > radius * radius:
		return false

	return l.linear_velocity.length_squared() < EINSETZTEMPO * EINSETZTEMPO


func _einlegen(l: Loot, kappe: bool) -> void:
	if not _ganz(l) or _wartet(l):
		return

	var b := MeshKit.basis_y(_oben)
	var ziel: Transform3D

	if kappe:
		ziel = Transform3D(b, _mitte + _oben * 0.305)
	else:
		var index := _rohre.size()
		var x := float(index - 1) * 0.15

		ziel = Transform3D(
			b * Basis(Vector3.RIGHT, PI * 0.5),
			_mitte - _oben * 0.4 + b.x * x
		)

	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO

	var tween := create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	# Während der kurzen Einsetzbewegung übernimmt der Tween die Lage.
	# Die Felskollision darf das Rohr nicht aus der Aufnahme drücken.
	var maske := l.collision_mask
	var ebene := l.collision_layer

	l.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	l.freeze = true
	l.collision_mask = 0
	l.collision_layer = 0

	tween.tween_property(l, "global_transform", ziel, EINSETZZEIT)

	_einsetzen.push_back({
		"loot": l,
		"kappe": kappe,
		"ziel": ziel,
		"tween": tween,
		"maske": maske,
		"ebene": ebene,
	})


func _einsetzen_pruefen() -> void:
	for i: int in range(_einsetzen.size() - 1, -1, -1):
		var q := _einsetzen[i]
		var tween := q.tween as Tween

		if not _heil(q.loot):
			if is_instance_valid(tween) and tween.is_valid():
				tween.kill()

			_einsetzen.remove_at(i)
			continue

		var l := q.loot as Loot

		if not _ganz(l) or _pfote(l):
			if is_instance_valid(tween) and tween.is_valid():
				tween.kill()

			l.collision_mask = int(q.maske)
			l.collision_layer = int(q.ebene)
			l.freeze = false
			_einsetzen.remove_at(i)
			continue

		if is_instance_valid(tween) and tween.is_running():
			continue

		l.global_transform = q.ziel
		l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		l.freeze = true
		l.collision_mask = int(q.maske)
		l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
		l.set_meta("im_loch", true)
		l.reset_physics_interpolation()

		if bool(q.kappe):
			_kappe = l
			_melden("Bohrlochkappe sitzt")
		else:
			_rohre.push_back(l)
			_melden("Bohrloch: %d von %d Ladungen" % [
				_rohre.size(), ROHRE_MAX
			])

		_einsetzen.remove_at(i)


func _aufnahme() -> void:
	if not _einsetzen.is_empty() or _heil(_kappe):
		return

	for l: Loot in _loot:
		if not _heil(l):
			continue

		if l.id == "ut_ladungsrohr":
			if _rohre.size() >= ROHRE_MAX:
				continue

			if _ueber_loch(l, ROHR_RADIUS):
				_einlegen(l, false)
				return

		elif l.id == "ut_bohrlochkappe":
			if _rohre.is_empty():
				continue

			if _ueber_loch(l, KAPPE_RADIUS):
				_einlegen(l, true)
				return


# --------------------------------------------------------------------
# Bedienung des Zündkastens
# --------------------------------------------------------------------

func _zuender_in_der_pfote() -> Loot:
	if not is_instance_valid(level):
		return null

	var pl := level.player

	if not is_instance_valid(pl) or not is_instance_valid(pl.held):
		return null

	var l := pl.held as Loot

	if not _ganz(l) or l.id != "ut_zuender":
		return null

	return l


func _kabel_da(z: Loot) -> bool:
	if not _ganz(z):
		return false

	for rolle: Loot in _rollen:
		if not _ganz(rolle):
			continue

		if rolle.global_position.distance_squared_to(z.global_position) <= KABELWEITE * KABELWEITE:
			return true

	return false


func _abstand_ok() -> bool:
	if not is_instance_valid(level):
		return false

	var pl := level.player

	if not is_instance_valid(pl) or not is_instance_valid(pl.chest):
		return false

	return pl.chest.global_position.distance_squared_to(_mitte) >= SICHERHEIT * SICHERHEIT


func _kurbel_null() -> void:
	_kurbel = 0.0
	_prozent = -1
	_zuender = null


func _kurbeln(dt: float) -> void:
	var z := _zuender_in_der_pfote()

	if not Input.is_action_pressed("bedienen"):
		_warte_auf_loslassen = false
		_kurbel_null()
		return

	if not _ganz(z):
		_kurbel_null()
		return

	if _warte_auf_loslassen:
		return

	if not _einsetzen.is_empty():
		_melden("Einsetzen abwarten")
		_kurbel_null()
		return

	if _rohre.is_empty():
		_melden("Kein Sprengstoff im Loch")
		_kurbel_null()
		return

	if not _kabel_da(z):
		_melden("Kabel fehlt: Rolle in die Nähe legen")
		_kurbel_null()
		return

	if not _abstand_ok():
		_melden("Zu nah. Mindestens 6 m weg")
		_kurbel_null()
		return

	if not is_instance_valid(_zuender) or _zuender != z:
		_kurbel_null()
		_zuender = z

	_kurbel += dt

	var prozent := mini(100, floori(_kurbel / KURBELZEIT * 10.0) * 10)

	if prozent != _prozent:
		_prozent = prozent
		_melden("Zünder: %d %%" % prozent)

	if _kurbel < KURBELZEIT:
		return

	_aufraeumen()

	if _rohre.is_empty():
		_melden("Kein Sprengstoff im Loch")
		_kurbel_null()
		return

	if not _kabel_da(z) or not _abstand_ok():
		_kurbel_null()
		return

	_warte_auf_loslassen = true
	_kurbel_null()
	_sprengen()


# --------------------------------------------------------------------
# Spielwirkung
# --------------------------------------------------------------------

func _richtung() -> Vector3:
	var b := MeshKit.basis_y(_oben)
	var winkel := _rng.randf_range(0.0, TAU)
	var hoehe := _rng.randf_range(0.35, 1.0)
	var r := sqrt(maxf(0.0, 1.0 - hoehe * hoehe))

	return b * Vector3(cos(winkel) * r, hoehe, sin(winkel) * r)


func _druckfaktor(d: float) -> float:
	var f := clampf(1.0 - d / WIRKWEITE, 0.0, 1.0)
	return f * f


func _druck(verdichtet: bool) -> void:
	var faktor := VERDAEMMUNG if verdichtet else 1.0

	for l: Loot in _loot:
		if not _heil(l) or l.freeze or _pfote(l):
			continue

		var d := l.global_position - _mitte
		var weit := d.length()

		if weit >= WIRKWEITE:
			continue

		var richtung := d.normalized() if weit > 0.01 else _oben
		var staerke := _druckfaktor(weit) * faktor

		l.sleeping = false
		l.apply_central_impulse(
			richtung * minf(l.mass * 5.0, 120.0) * staerke
		)

	var pl := level.player

	if not is_instance_valid(pl):
		return

	if not is_instance_valid(pl.chest) or not is_instance_valid(pl.pelvis):
		return

	var d := pl.chest.global_position - _mitte
	var weit := d.length()

	if weit >= WIRKWEITE:
		return

	var f := _druckfaktor(weit) * faktor
	var richtung := d.normalized() if weit > 0.01 else _oben

	pl._impulse(richtung * pl.bau.kg * 4.0 * f)


func _kamera(verdichtet: bool) -> void:
	if not is_instance_valid(level):
		return

	var haupt := level.get_parent()

	if not is_instance_valid(haupt):
		return

	var cam: Variant = haupt.get("cam")

	if not is_instance_valid(cam):
		return

	var staerke := 0.34 if verdichtet else 0.72

	var pl := level.player

	if is_instance_valid(pl) and is_instance_valid(pl.chest):
		var weit := pl.chest.global_position.distance_to(_mitte)
		staerke *= clampf(1.0 - weit / 30.0, 0.0, 1.0)

	var alt: Variant = cam.get("shake")

	if alt is float or alt is int:
		cam.set("shake", maxf(float(alt), staerke))


func _erz(zahl: int) -> int:
	var aussen: Variant = teile.get("aussen")

	if not _heil(aussen) or not (aussen as Node).has_method("erz"):
		return 0

	var entstanden := 0

	for i: int in zahl:
		if not _heil(aussen):
			break

		var d := _richtung()
		var p := _mitte + _oben * 0.54 + d * _rng.randf_range(0.18, 0.62)

		var l := (aussen as Node).call("erz", p, d, "") as Loot

		if not _heil(l):
			break

		l.linear_velocity = d * _rng.randf_range(ERZ_MIN, ERZ_MAX)
		l.sleeping = false
		entstanden += 1

	return entstanden


func _verbrauchen(l: Loot) -> void:
	if not _heil(l):
		return

	l.collision_layer = 0
	l.collision_mask = 0
	l.queue_free()


func _sprengen() -> void:
	if _rohre.is_empty() or not is_instance_valid(level):
		return

	var zahl := _rohre.size()
	var verdichtet := _ganz(_kappe)

	var soll := zahl * BROCKEN

	if verdichtet:
		soll = roundi(float(soll) * MIT_KAPPE)

	for l: Loot in _rohre:
		_verbrauchen(l)

	_rohre.clear()

	if _heil(_kappe):
		_verbrauchen(_kappe)

	_kappe = null

	_blitzzeit = BLITZZEIT
	_staub = STAUBZEIT
	_staubuhr = 0.0

	if is_instance_valid(_blitz):
		_blitz.light_energy = 18.0

	Fx.sparks(_mitte + _oben * 0.32, _oben)
	Fx.dust(_mitte + _oben * 0.38, _oben)

	_druck(verdichtet)
	_kamera(verdichtet)

	var entstanden := _erz(soll)

	if _lieferungen < NACHSCHUB_MAX and _nachschub < 0.0:
		_nachschub = NACHSCHUBZEIT

	_melden("Gesprengt: %d Brocken" % entstanden)


func _effekte(dt: float) -> void:
	if _blitzzeit > 0.0:
		_blitzzeit = maxf(0.0, _blitzzeit - dt)

		if is_instance_valid(_blitz):
			var f := _blitzzeit / BLITZZEIT
			_blitz.light_energy = 18.0 * f * f

	if _staub > 0.0:
		_staub = maxf(0.0, _staub - dt)
		_staubuhr -= dt

		if _staubuhr <= 0.0:
			_staubuhr = STAUBTAKT
			var d := _richtung()

			Fx.dust(
				_mitte + _oben * 0.35 + d * 0.24,
				d
			)


func _nachliefern(dt: float) -> void:
	if _nachschub < 0.0:
		return

	_nachschub -= dt

	if _nachschub > 0.0:
		return

	_nachschub = -1.0

	if _lieferungen >= NACHSCHUB_MAX:
		return

	_lieferungen += 1
	_kiste()

	_melden("Sprengkiste geliefert: %d von %d" % [
		_lieferungen, NACHSCHUB_MAX
	])


func _abbrechen() -> void:
	_kurbel_null()

	for q: Dictionary in _einsetzen:
		var tween := q.tween as Tween

		if is_instance_valid(tween) and tween.is_valid():
			tween.kill()

		if _heil(q.loot):
			var l := q.loot as Loot
			l.collision_mask = int(q.maske)
			l.collision_layer = int(q.ebene)
			l.freeze = false

	_einsetzen.clear()

	for l: Loot in _rohre:
		if _heil(l):
			l.remove_meta("im_loch")
			l.freeze = false
			l.collision_layer = Player.LAYER_ITEM

	_rohre.clear()

	if _heil(_kappe):
		_kappe.remove_meta("im_loch")
		_kappe.freeze = false
		_kappe.collision_layer = Player.LAYER_ITEM

	_kappe = null

	if is_instance_valid(_blitz):
		_blitz.light_energy = 0.0


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		return

	_tick += 1

	if not _heil(teile.get("fels")) or not Netz.heil(teile.get("bohrloch")):
		_abbrechen()
		set_physics_process(false)
		return

	if not _bereit:
		if _tick == 1 or _tick % 60 == 0:
			if not _aufbauen() and _tick == 60:
				push_warning("Sprengstelle: Keine freien Ablageplätze gefunden.")
		return

	_effekte(dt)
	_nachliefern(dt)
	_einsetzen_pruefen()
	_aufraeumen()

	if _tick % SUCHTAKT == 0:
		_bestand()
		_aufnahme()

	_kurbeln(dt)


func _exit_tree() -> void:
	_abbrechen()

extends Node

## Traktorschale, Förderring und Handtraktor.
## Forces übernimmt das gemeinsame Außenfeld für Spieler und Loot.

const SUCHTAKT := 6
const REICHWEITEN := [5.0, 10.0, 18.0]
const FELDKRAFT := 3.0
const FELDBREITE := 0.9
const FELDSTEIGUNG := 0.08
const RINGTIEFE := 0.3
const RINGRADIUS := 1.0
const RINGTEMPO := 2.5
const RINGMITTE := 3.2
const RINGREGELUNG := 7.0
const STABSPITZE := Vector3(0, 0, -0.65)
const STABWEITE := 7.0
const STABWINKEL := 6.0
const STABMASSE := 150.0
const STABTEMPO := 2.0
const STABREGELUNG := 5.0
const TUERKIS := Color(0.4, 0.95, 0.85)

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _tick := 0
var _zeit := 0.0
var _loot: Array[Loot] = []

var _feld: Forces
var _kegel: MeshInstance3D
var _kegelstoff: StandardMaterial3D
var _schalenzug := 0
var _reichweite := -1
var _feldlage := Transform3D.IDENTITY

var _ringzug := 0
var _emitter: Array[MeshInstance3D] = []
var _ringstoffe: Array[StandardMaterial3D] = []

var _linie: MeshInstance3D
var _liniennetz: ImmediateMesh
var _linienfarbe: StandardMaterial3D
var _spitzenlicht: OmniLight3D
var _ziel: Loot
var _gesperrt := false
var _stab_aktiv := false


func _ready() -> void:
	_kegel_bauen()
	_ring_bauen()
	_stab_bauen()


func _melden(text: String) -> void:
	if is_instance_valid(werk):
		werk.gemeldet.emit(text)


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and (n as Node).is_inside_tree()
		and not (n as Node).is_queued_for_deletion()
	)


func _an(key: String) -> bool:
	if not is_instance_valid(werk):
		return false

	var g: Netz.Geraet = werk.geraete.get(key)
	return g != null and g.laeuft and Netz.heil(g.node)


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
	return _heil(l) and not l.freeze and not _pfote(l)


func _bestand() -> void:
	_loot.clear()

	for l: Loot in Loot.all:
		if _heil(l) and not l.freeze:
			_loot.push_back(l)


# --------------------------------------------------------------------
# Traktorschale
# --------------------------------------------------------------------

func _kegel_bauen() -> void:
	var z := CylinderMesh.new()

	# Lokales +Y des Zylinders wird auf die Blickrichtung gelegt.
	z.top_radius = 1.0
	z.bottom_radius = 0.23
	z.height = 1.0
	z.radial_segments = 32
	z.rings = 1
	z.cap_top = false
	z.cap_bottom = false

	_kegelstoff = Look.glow(TUERKIS, 0.8, 0.12)

	_kegel = MeshInstance3D.new()
	_kegel.mesh = z
	_kegel.material_override = _kegelstoff
	_kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kegel.visible = false
	add_child(_kegel)


func _feld_weg() -> void:
	if is_instance_valid(_feld):
		_feld.strength = 0.0
		_feld.queue_free()
		_feld = null

	if is_instance_valid(_kegel):
		_kegel.visible = false


func _feld_bauen(xf: Transform3D, zug: int, r: float) -> void:
	_feld_weg()

	var breit := FELDBREITE + FELDSTEIGUNG * r
	var mitte := xf * Vector3(0, 0, -r * 0.5)
	var basis := xf.basis.orthonormalized()

	if zug == 1:
		basis = basis * Basis(Vector3.UP, PI)

	_feld = Forces.make(
		Forces.Kind.JET,
		Transform3D(basis, mitte),
		Vector3(breit, breit, r * 0.5),
		FELDKRAFT
	)

	_feld.falloff = 0.35
	add_child(_feld)
	_feldlage = xf


func _schale() -> void:
	var n: Variant = teile.get("traktor_schale")
	var zug := 0
	var reich := 0

	if _heil(n) and _an("traktor"):
		zug = werk.stufe("traktor", "Zug", 0)
		reich = clampi(werk.stufe("traktor", "Reichweite", 1), 0, 2)

	if zug == 0:
		if _schalenzug != 0:
			_melden("Traktorschale aus")

		_schalenzug = 0
		_reichweite = -1
		_feld_weg()
		return

	var xf := (n as Node3D).global_transform
	var r := float(REICHWEITEN[reich])
	var breit := FELDBREITE + FELDSTEIGUNG * r
	var wechsel := zug != _schalenzug or reich != _reichweite

	# Forces merkt sich seine inverse Lage beim Eintritt in den Baum.
	# Bei einer geschwenkten Schale muss auch diese Lage nachgeführt werden.
	if wechsel or not is_instance_valid(_feld):
		_feld_bauen(xf, zug, r)
	elif not _feldlage.is_equal_approx(xf):
		var basis := xf.basis.orthonormalized()

		if zug == 1:
			basis = basis * Basis(Vector3.UP, PI)

		_feld.global_transform = Transform3D(
			basis, xf * Vector3(0, 0, -r * 0.5)
		)
		_feld._inv = _feld.global_transform.affine_inverse()
		_feldlage = xf

	if wechsel:
		var art := "Ziehen" if zug == 1 else "Stoßen"
		_melden("Traktorschale: %s, %d m" % [art, int(r)])

	_schalenzug = zug
	_reichweite = reich

	if is_instance_valid(_kegel):
		var b := MeshKit.basis_y(-xf.basis.z.normalized())

		_kegel.global_transform = Transform3D(
			b * Basis.from_scale(Vector3(breit, r, breit)),
			xf * Vector3(0, 0, -r * 0.5)
		)

		_kegel.visible = true

	if is_instance_valid(_kegelstoff):
		var puls := 0.095 + 0.025 * sin(_zeit * 4.0)
		_kegelstoff.albedo_color = Color(
			TUERKIS.r * 0.8,
			TUERKIS.g * 0.8,
			TUERKIS.b * 0.8,
			puls
		)


# --------------------------------------------------------------------
# Förderring
# --------------------------------------------------------------------

func _ring_bauen() -> void:
	var n: Variant = teile.get("traktor_ring")

	if not _heil(n):
		return

	# Drei schmale Leuchtstreifen pro Emitter.
	# Das Gehäuse selbst behält sein ursprüngliches Material.
	for reihe: int in 3:
		var stoff := Look.glow(TUERKIS, 1.0, 0.4)
		_ringstoffe.push_back(stoff)

		for i: int in 12:
			var m := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(0.115, 0.012, 0.036)

			m.mesh = b
			m.material_override = stoff
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visible = false
			add_child(m)

			_emitter.push_back(m)


func _ringlicht(xf: Transform3D, zug: int) -> void:
	var vor := -1.0 if zug == 1 else 1.0

	for reihe: int in _ringstoffe.size():
		var stoff := _ringstoffe[reihe]
		var z := float(reihe - 1) * 0.112
		var phase := fposmod(_zeit * 3.8 - float(reihe) * vor, 3.0)
		var hell := 0.24 + 2.5 * exp(-phase * phase * 2.0)

		if is_instance_valid(stoff):
			stoff.albedo_color = Color(
				TUERKIS.r * hell,
				TUERKIS.g * hell,
				TUERKIS.b * hell,
				0.54
			)

		for i: int in 12:
			var index := reihe * 12 + i
			if index >= _emitter.size():
				continue

			var m := _emitter[index]

			if not is_instance_valid(m):
				continue

			m.visible = zug != 0

			if zug == 0:
				continue

			var winkel := TAU * float(i) / 12.0
			var b := Basis(Vector3.BACK, winkel)
			var p := b * Vector3(0, 0.754, z)

			m.global_transform = xf * Transform3D(b, p)


func _im_ring(p: Vector3) -> bool:
	return (
		absf(p.z) < RINGTIEFE
		and Vector2(p.x, p.y).length_squared() < RINGRADIUS * RINGRADIUS
	)


func _ringtempo(
	p: Vector3,
	v: Vector3,
	vor: float,
	dt: float
) -> Vector3:
	var soll := Vector3(
		-p.x * RINGMITTE,
		-p.y * RINGMITTE,
		vor * RINGTEMPO
	)

	return v.lerp(soll, 1.0 - exp(-RINGREGELUNG * dt)).limit_length(RINGTEMPO)


func _ring(dt: float) -> void:
	var n: Variant = teile.get("traktor_ring")
	var zug := 0

	if _heil(n) and _an("ring"):
		zug = werk.stufe("ring", "Zug", 0)

	if zug != _ringzug:
		match zug:
			0:
				_melden("Traktorring aus")
			1:
				_melden("Traktorring: zum Bug")
			2:
				_melden("Traktorring: zum Heck")

	_ringzug = zug

	if zug == 0 or not _heil(n):
		_ringlicht(Transform3D.IDENTITY, 0)
		return

	var xf := (n as Node3D).global_transform
	var inv := xf.affine_inverse()
	var vor := -1.0 if zug == 1 else 1.0

	_ringlicht(xf, zug)

	for l: Loot in _loot:
		if not _lose(l):
			continue

		var p := inv * l.global_position

		if not _im_ring(p):
			continue

		var v := inv.basis * l.linear_velocity
		l.linear_velocity = xf.basis * _ringtempo(p, v, vor, dt)
		l.sleeping = false

	var pl := level.player

	if not is_instance_valid(pl):
		return

	if not is_instance_valid(pl.chest) or not is_instance_valid(pl.pelvis):
		return

	var p := inv * pl.chest.global_position

	if not _im_ring(p):
		return

	var v := inv.basis * pl.chest.linear_velocity
	var neu := _ringtempo(p, v, vor, dt)
	var delta := xf.basis * (neu - v)

	pl._impulse(delta * pl.bau.kg)


# --------------------------------------------------------------------
# Handtraktor
# --------------------------------------------------------------------

func _stab_bauen() -> void:
	_liniennetz = ImmediateMesh.new()
	_linienfarbe = Look.glow(TUERKIS, 1.8, 0.80)

	_linie = MeshInstance3D.new()
	_linie.mesh = _liniennetz
	_linie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_linie.visible = false
	add_child(_linie)

	_spitzenlicht = OmniLight3D.new()
	_spitzenlicht.light_color = TUERKIS
	_spitzenlicht.omni_range = 0.85
	_spitzenlicht.light_energy = 0.0
	_spitzenlicht.shadow_enabled = false
	add_child(_spitzenlicht)


func _stab_in_der_pfote() -> Loot:
	if not is_instance_valid(level):
		return null

	var pl := level.player

	if not is_instance_valid(pl) or not is_instance_valid(pl.held):
		return null

	var l := pl.held as Loot

	if not _heil(l) or l.id != "ut_traktor_stab":
		return null

	return l if l.share >= 0.75 else null


func _im_kegel(l: Loot, p: Vector3, vor: Vector3) -> bool:
	if not _lose(l) or l.kg > STABMASSE:
		return false

	var d := l.global_position - p
	var lang := d.length()

	if lang > STABWEITE:
		return false

	if lang < 0.08:
		return true

	return d.dot(vor) >= lang * cos(deg_to_rad(STABWINKEL))


func _sichtbar(
	stab: Loot,
	l: Loot,
	p: Vector3
) -> bool:
	if not _heil(stab) or not _heil(l):
		return false

	var ohne: Array[RID] = [stab.get_rid()]
	var h := level.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(
			p,
			l.global_position,
			Player.LAYER_WORLD | Player.LAYER_ITEM,
			ohne
		)
	)

	return h.is_empty() or (is_instance_valid(h.collider) and h.collider == l)


func _stabziel(stab: Loot, p: Vector3, vor: Vector3) -> Loot:
	var best: Loot = null
	var weit := INF

	for l: Loot in _loot:
		if not _im_kegel(l, p, vor):
			continue

		var d := l.global_position.distance_squared_to(p)

		if d >= weit:
			continue

		if _sichtbar(stab, l, p):
			weit = d
			best = l

	return best


func _linie_zeigen(a: Vector3, b: Vector3) -> void:
	if not is_instance_valid(_linie) or not is_instance_valid(_liniennetz):
		return

	_liniennetz.clear_surfaces()
	_liniennetz.surface_begin(Mesh.PRIMITIVE_LINES, _linienfarbe)
	_liniennetz.surface_add_vertex(Vector3.ZERO)
	_liniennetz.surface_add_vertex(b - a)
	_liniennetz.surface_end()

	_linie.global_transform = Transform3D(Basis.IDENTITY, a)
	_linie.visible = true


func _stab_aus() -> void:
	if _stab_aktiv:
		_melden("Handtraktor gelöst")

	_stab_aktiv = false
	_ziel = null

	if is_instance_valid(_linie):
		_linie.visible = false

	if is_instance_valid(_spitzenlicht):
		_spitzenlicht.light_energy = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var taste := event as InputEventKey

		if (
			taste.pressed
			and not taste.echo
			and (taste.keycode == KEY_F or taste.physical_keycode == KEY_F)
			and _heil(_stab_in_der_pfote())
		):
			_gesperrt = true
			_stab_aus()


func _stab(dt: float) -> void:
	var l := _stab_in_der_pfote()
	var gedrueckt := Input.is_action_pressed("bedienen")

	if not gedrueckt:
		_gesperrt = false

	if not _heil(l) or not gedrueckt or _gesperrt:
		_stab_aus()
		return

	var p := l.global_transform * STABSPITZE
	var vor := -l.global_basis.z.normalized()

	if is_instance_valid(_spitzenlicht):
		_spitzenlicht.global_position = p
		_spitzenlicht.light_energy = 0.65 + 0.11 * sin(_zeit * 24.0)

	if _tick % SUCHTAKT == 0:
		var neu := _stabziel(l, p, vor)

		if _heil(neu) and (not _heil(_ziel) or neu != _ziel):
			_melden("Handtraktor: " + neu.title)

		_ziel = neu

	if not _im_kegel(_ziel, p, vor):
		if _stab_aktiv:
			_melden("Handtraktor: Ziel verloren")

		_ziel = null
		_stab_aktiv = false

		if is_instance_valid(_linie):
			_linie.visible = false

		return

	var d := p - _ziel.global_position
	var soll := (d * 3.0).limit_length(STABTEMPO)

	_ziel.linear_velocity = _ziel.linear_velocity.lerp(
		soll,
		1.0 - exp(-STABREGELUNG * dt)
	).limit_length(STABTEMPO)

	_ziel.sleeping = false
	_stab_aktiv = true
	_linie_zeigen(p, _ziel.global_position)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		_feld_weg()
		_stab_aus()
		return

	_tick += 1
	_zeit += dt

	if _tick % SUCHTAKT == 0:
		_bestand()

	_schale()
	_ring(dt)
	_stab(dt)


func _exit_tree() -> void:
	if is_instance_valid(_feld):
		_feld.strength = 0.0

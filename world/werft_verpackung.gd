extends Node

## Verpackungsstation. Der Drehteller nimmt höchstens zwölf Stücke auf.
## Während des Wickelns bleibt das Packgut greifbar.

const RADIUS := 0.75
const HALBHOEHE := 0.8
const TEMPO := 0.5
const MAX_KG := 400.0
const MAX_STUECK := 12
const MIN_STUECK := 0.05
const WICKELZEIT := 3.5
const VORRAT := 10
const FOLIE_KG := 1.5
const WERTFAKTOR := 1.1
const WERTZUSCHLAG := 10
const SUCHTAKT := 6

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _mitte := Vector3.ZERO
var _gut: Array[Loot] = []
var _bestand: Array[int] = []
var _anteile: Dictionary = {}
var _folien: Array[MeshInstance3D] = []
var _licht: OmniLight3D
var _zeit := 0.0
var _tick := 0
var _wickelt := false
var _meldung := ""


func _ready() -> void:
	if not teile.has("verpackung_mitte"):
		set_physics_process(false)
		return

	_mitte = teile["verpackung_mitte"]
	teile["folie_vorrat"] = VORRAT

	for i: int in 2:
		var m := MeshInstance3D.new()
		var z := CylinderMesh.new()

		z.top_radius = 0.715 + float(i) * 0.018
		z.bottom_radius = z.top_radius
		z.height = 1.0
		z.radial_segments = 32
		z.rings = 1
		z.cap_top = false
		z.cap_bottom = false

		var stoff := StandardMaterial3D.new()
		stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
		stoff.albedo_color = Color(0.94, 0.97, 1.0, 0.19)
		stoff.roughness = 0.32

		m.mesh = z
		m.material_override = stoff
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		_folien.push_back(m)

	_licht = OmniLight3D.new()
	_licht.light_color = Color(1.0, 0.83, 0.53)
	_licht.omni_range = 2.4
	_licht.light_energy = 0.0
	_licht.shadow_enabled = false
	add_child(_licht)
	_licht.global_position = _mitte + Vector3.UP * 1.35


func _melden(text: String) -> void:
	if text == _meldung:
		return
	_meldung = text
	if is_instance_valid(werk):
		werk.gemeldet.emit(text)


func _an() -> bool:
	if not is_instance_valid(level) or not is_instance_valid(werk):
		return false

	var g: Netz.Geraet = werk.geraete.get("verpackung")
	return (
		g != null
		and g.laeuft
		and Netz.heil(g.node)
		and werk.stufe("verpackung", "Programm", 0) == 1
	)


func _heil(l: Loot) -> bool:
	return (
		is_instance_valid(l)
		and l.is_inside_tree()
		and not l.is_queued_for_deletion()
	)


func _pfote(l: Loot) -> bool:
	if not is_instance_valid(level):
		return false

	var pl := level.player
	if not is_instance_valid(pl):
		return false

	if pl.held == l:
		return true

	return is_instance_valid(pl.traglast) and pl.traglast.teil == l


func _passt(l: Loot) -> bool:
	if not _heil(l) or l.freeze or _pfote(l):
		return false

	if l.id in ["h_turnbeutel", "ut_palette_folie"]:
		return false

	if l.piece and l.size < MIN_STUECK:
		return false

	var p := l.global_position - _mitte

	return (
		absf(p.y) <= HALBHOEHE
		and Vector2(p.x, p.z).length_squared() <= RADIUS * RADIUS
		and l.linear_velocity.length_squared() < TEMPO * TEMPO
	)


func _suchen() -> Array[Loot]:
	var liste: Array[Loot] = []

	for l: Loot in Loot.all:
		if _passt(l):
			liste.push_back(l)

	return liste


func _ids(liste: Array[Loot]) -> Array[int]:
	var ids: Array[int] = []

	for l: Loot in liste:
		if _heil(l):
			ids.push_back(l.get_instance_id())

	ids.sort()
	return ids


func _beginnen(liste: Array[Loot]) -> void:
	if int(teile.get("folie_vorrat", 0)) <= 0:
		_melden("Folie leer")
		return

	if liste.is_empty():
		_meldung = ""
		return

	var auswahl: Array[Loot] = []
	var kg := 0.0
	var bruch := false

	for l: Loot in liste:
		if not _heil(l):
			continue
		if auswahl.size() >= MAX_STUECK:
			break

		auswahl.push_back(l)
		kg += l.kg
		bruch = bruch or l.piece

	if auswahl.size() < 2 and not bruch:
		_melden("Mindestens zwei Stücke oder ein Bruchstück auflegen")
		return

	if kg > MAX_KG:
		_melden("Packgut zu schwer: höchstens 400 kg")
		return

	_gut = auswahl
	_bestand = _ids(liste)
	_anteile.clear()

	for l: Loot in _gut:
		if _heil(l):
			_anteile[l.get_instance_id()] = l.share

	_zeit = 0.0
	_wickelt = true
	_melden("Wickeln: %d Stücke, %.1f kg" % [_gut.size(), kg])


func _unveraendert() -> bool:
	for l: Loot in _gut:
		if not _heil(l) or l.freeze or _pfote(l):
			return false

		var id := l.get_instance_id()

		if not _anteile.has(id):
			return false

		if not is_equal_approx(l.share, float(_anteile[id])):
			return false

		var p := l.global_position - _mitte

		if absf(p.y) > HALBHOEHE:
			return false
		if Vector2(p.x, p.z).length_squared() > RADIUS * RADIUS:
			return false

	return true


func _halten() -> void:
	for l: Loot in _gut:
		if not _heil(l):
			continue

		l.linear_velocity = Vector3.ZERO
		l.angular_velocity = Vector3.ZERO


func _zeigen() -> void:
	var f := clampf(_zeit / WICKELZEIT, 0.0, 1.0)

	for i: int in _folien.size():
		var m := _folien[i]
		if not is_instance_valid(m):
			continue

		var fort := clampf(f * 1.18 - float(i) * 0.18, 0.0, 1.0)
		var h := maxf(0.008, 1.42 * fort)

		m.visible = fort > 0.0
		m.scale = Vector3(1.0, h, 1.0)

		var y := h * 0.5 if i == 0 else 1.42 - h * 0.5
		m.global_position = _mitte + Vector3.UP * y
		m.rotation.y = _zeit * (5.0 if i == 0 else -4.0)

	if is_instance_valid(_licht):
		_licht.light_energy = 0.8 + 0.38 * sin(_zeit * 53.0)


func _stoppen() -> void:
	_wickelt = false
	_zeit = 0.0
	_gut.clear()
	_bestand.clear()
	_anteile.clear()

	for m: MeshInstance3D in _folien:
		if is_instance_valid(m):
			m.visible = false

	if is_instance_valid(_licht):
		_licht.light_energy = 0.0


func _abbruch(text: String) -> void:
	_stoppen()
	_melden(text)


func _fertig() -> void:
	if not _an() or not _unveraendert():
		_abbruch("Wickeln abgebrochen")
		return

	var kg := 0.0
	var wert := 0
	var zahl := _gut.size()

	for l: Loot in _gut:
		if not _heil(l):
			_abbruch("Packgut verändert")
			return

		kg += l.kg
		wert += l.value

	if kg > MAX_KG:
		_abbruch("Packgut zu schwer")
		return

	var paket := Loot.make(
		"ut_palette_folie",
		"Frachtpaket",
		kg + FOLIE_KG,
		int(float(wert) * WERTFAKTOR) + WERTZUSCHLAG,
		"%d Stücke, verpackt." % zahl
	)

	paket.is_module = true

	for l: Loot in _gut:
		if _heil(l):
			l.collision_layer = 0
			l.collision_mask = 0
			l.queue_free()

	level.add_child(paket)
	paket.global_transform = Transform3D(Basis.IDENTITY, _mitte)
	paket.linear_velocity = Vector3.ZERO
	paket.angular_velocity = Vector3.ZERO
	paket.reset_physics_interpolation()

	teile["folie_vorrat"] = maxi(
		0, int(teile.get("folie_vorrat", 0)) - 1
	)

	_stoppen()
	_melden("Frachtpaket fertig. Folie: noch %d" % int(teile["folie_vorrat"]))


func _physics_process(dt: float) -> void:
	_tick += 1

	if not _an():
		if _wickelt:
			_abbruch("Wickeln unterbrochen")
		else:
			_meldung = ""
		return

	if _wickelt:
		if not _unveraendert():
			_abbruch("Packgut verändert. Wickeln abgebrochen")
			return

		_halten()
		_zeit += dt
		_zeigen()

	if _tick % SUCHTAKT != 0:
		return

	var liste := _suchen()

	if _wickelt:
		if _ids(liste) != _bestand:
			_abbruch("Packgut verändert. Neu zählen")
			return

		if _zeit >= WICKELZEIT:
			_fertig()
	else:
		_beginnen(liste)

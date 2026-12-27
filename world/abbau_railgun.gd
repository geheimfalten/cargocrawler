extends ShipArm

## Railgun der Abbaustation.
## Verwendet die Steuerung und Kameraführung des vorhandenen Kranarms.
## Die Geschosse werden zwischen zwei Physikschritten durchgehend geprüft.

const TEMPO := 180.0
const LADEZEIT := 2.2
const KAPAZITAET := 12
const LEBENSZEIT := 3.0
const REICHWEITE := 300.0
const SUCHWINKEL := 5.0
const DREHEN := 55.0
const HEBEN := 35.0
const MIN_HOEHE := -12.0
const MAX_HOEHE := 80.0
const RUECKLAUF := 0.5
const LOCH := 0.16              ## m, Radius. Feiner sieht das Schneidraster grosser Teile nicht
const DURCHSCHLAG := 3.5       ## m, tiefer geht kein Schuss
const RUECKWEG := 0.35
const MASKE := Player.LAYER_WORLD | Player.LAYER_ITEM
const TUERKIS := Color(0.5, 0.95, 0.88)
const BERNSTEIN := Color(1.0, 0.66, 0.3)
const DUNKEL := Color(0.025, 0.055, 0.07, 0.84)

var level: Level
var haupt: Node
var aussen: Node
var geraet: Netz.Geraet

var schuss := KAPAZITAET
var ladung := 0.0

var _gier := 0.0
var _hoehe := 0.0
var _rueckzeit := 0.0
var _rueck := 0.0
var _zoom := 70.0
var _vorher_aktiv := false
var _alt_fov := 70.0
var _tick := 0
var _defekt := false
var _ohne: Array[RID] = []

var _ziel: Loot
var _fest := false
var _vorhalt := Vector3.ZERO
var _blickpunkt := Vector3.ZERO
var _soll := Vector3.FORWARD
var _hat_loesung := false
var _eigenes_schiff := false
var _hinweiszeit := 0.0
var _brummt := false

var _anzeige: CanvasLayer
var _bild: Control
var _brummen: AudioStreamPlayer3D
var _schlag: AudioStreamPlayer3D

var _geschossnetz: Mesh
var _spurnetz: CylinderMesh
var _spurstoff: StandardMaterial3D

class Flug:
	var node: MeshInstance3D
	var ort := Vector3.ZERO
	var richtung := Vector3.FORWARD
	var alter := 0.0
	var durch := 0
	var getroffen := false
	var ohne: Array[RID] = []

var _fluege: Array[Flug] = []


# ---------------------------------------------------------------------------
# Aufbau und Verbindung zum vorhandenen Kran
# ---------------------------------------------------------------------------

func _ready() -> void:
	process_priority = 100

	for id: String in [
		"rg_sockel",
		"rg_turm",
		"rg_lauf",
		"rg_magazin",
	]:
		var n := AnimatableBody3D.new()
		n.sync_to_physics = false
		n.collision_layer = Player.LAYER_WORLD
		n.collision_mask = 0

		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % id) as Mesh
		m.material_override = Look.variant(0.9)

		if m.mesh == null:
			push_error("Railgun: Modell fehlt: " + id)
			m.free()
			n.free()
			_defekt = true
			return

		var c := CollisionShape3D.new()
		c.shape = Slicer.exact(m.mesh.get_faces())
		n.add_child(c)
		n.add_child(m)

		n.set_meta("was", id)
		n.set_meta("draussen", true)
		n.set_meta("raum", "")
		add_child(n)
		parts.push_back(n)
		_ohne.push_back(n.get_rid())

	add_child(claw)
	_bend()

	_geschossnetz = load("res://assets/meshes/rg_geschoss.res") as Mesh

	_spurnetz = CylinderMesh.new()
	_spurnetz.top_radius = 0.009
	_spurnetz.bottom_radius = 0.032
	_spurnetz.height = 1.35
	_spurnetz.radial_segments = 8
	_spurnetz.rings = 1
	_spurstoff = Look.glow(Color("a0e9ff"), 3.6, 0.62)

	_ton_aufbauen()
	_anzeige_aufbauen()


func whole() -> bool:
	if _defekt or parts.size() != 4:
		return false

	for n: Node3D in parts:
		if not is_instance_valid(n):
			return false
		if n.is_queued_for_deletion() or not Netz.heil(n):
			return false

	return true


func _strom() -> bool:
	return (
		is_instance_valid(geraet)
		and geraet.laeuft
		and whole()
	)


func _kamera() -> Camera3D:
	if not is_instance_valid(haupt):
		return null
	var c: Variant = haupt.get("cam")
	if is_instance_valid(c) and c is Camera3D:
		return c as Camera3D
	return null


func _achse() -> Vector3:
	return global_transform * Vector3(0, 1.25, 0)


func _richtung() -> Vector3:
	var b := Basis(Vector3.UP, _gier) * Basis(Vector3.RIGHT, _hoehe)
	return (global_basis * b * Vector3.FORWARD).normalized()


func _muendung() -> Vector3:
	return _achse() + _richtung() * (3.5 - _rueck)


func _bend() -> void:
	if not whole():
		return

	_turn = Basis(Vector3.UP, _gier)
	var lauf := _turn * Basis(Vector3.RIGHT, _hoehe)

	parts[0].transform = Transform3D.IDENTITY
	parts[1].transform = Transform3D(_turn, Vector3(0, 0.5, 0))
	parts[2].transform = Transform3D(
		lauf,
		Vector3(0, 1.25, 0) + lauf.z * _rueck
	)
	parts[3].transform = Transform3D(
		_turn,
		Vector3(0, 0.5, 0) + _turn * Vector3(-0.96, 0.48, 0.07)
	)

	if is_instance_valid(claw):
		claw.transform = Transform3D(
			_turn,
			Vector3(0, 2.75, 0)
		)

	for s: Cutter.Solid in solids:
		if not is_instance_valid(s):
			continue
		if not is_instance_valid(s.node) or not is_instance_valid(s.mi):
			continue
		if s.mi.mesh != null:
			s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


func _carry() -> void:
	held = null


func release() -> void:
	held = null
	shut = false
	closed = 0.0
	_fest = false
	_ziel = null


func _fail() -> void:
	if _defekt:
		return

	_defekt = true
	active = false
	release()
	_meldung("Railgun beschädigt", 3.0)

	if is_instance_valid(ship):
		ship.hurt = true

	if is_instance_valid(_brummen):
		_brummen.stop()

	# Lose Baugruppen übernimmt der vorhandene Schneider.
	if not is_instance_valid(level) or not is_instance_valid(level.cutter):
		return

	var traeger_fehlt := false
	for i: int in parts.size():
		var n: Node3D = parts[i]

		if not is_instance_valid(n) or not Netz.heil(n):
			if i <= 1:
				traeger_fehlt = true
			continue

		if not traeger_fehlt:
			continue

		for s: Cutter.Solid in level.cutter.fixed.duplicate():
			if not is_instance_valid(s) or not is_instance_valid(s.node):
				continue
			if s.node == n and s.task < 0:
				level.cutter.loosen(s, Vector3.ZERO)
				break


func _meldung(text: String, zeit := 1.8) -> void:
	note = text
	_hinweiszeit = zeit


# ---------------------------------------------------------------------------
# Blick, Zielsuche und Vorhalt
# ---------------------------------------------------------------------------

func _strahl(
	von: Vector3,
	nach: Vector3,
	ausser: Array[RID]
) -> Dictionary:
	if not is_inside_tree() or von.distance_squared_to(nach) < 0.0000001:
		return {}

	var q := PhysicsRayQueryParameters3D.create(von, nach, MASKE, ausser)
	q.hit_from_inside = false
	return get_world_3d().direct_space_state.intersect_ray(q)


func _brauchbar(l: Loot) -> bool:
	return (
		is_instance_valid(l)
		and l.is_inside_tree()
		and not l.is_queued_for_deletion()
		and not l.freeze
		and l.size > 0.25
		and l.global_position.distance_squared_to(_achse())
			<= REICHWEITE * REICHWEITE
	)


func _sichtbar(l: Loot) -> bool:
	if not _brauchbar(l):
		return false

	var h := _strahl(_achse(), l.global_position, _ohne)
	return h.is_empty() or h.get("collider") == l


func _suchen(cam: Camera3D) -> void:
	if not is_instance_valid(cam):
		return

	if _fest:
		if _sichtbar(_ziel):
			return
		_fest = false
		_ziel = null
		_meldung("Ziel verloren")

	var vor := -cam.global_basis.z
	var best := cos(deg_to_rad(SUCHWINKEL))
	var gefunden: Loot = null

	for l: Loot in Loot.all:
		if not _brauchbar(l):
			continue

		var d := l.global_position - cam.global_position
		if d.length_squared() < 0.0001:
			continue

		var wert := vor.dot(d.normalized())
		if wert <= best:
			continue

		if not _sichtbar(l):
			continue

		best = wert
		gefunden = l

	_ziel = gefunden


func _unhandled_input(event: InputEvent) -> void:
	if not active or not whole():
		return

	if event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		if e.button_index != MOUSE_BUTTON_RIGHT or not e.pressed:
			return

		if _fest:
			_fest = false
			_ziel = null
			_meldung("Ziel freigegeben")
		elif _sichtbar(_ziel):
			_fest = true
			_meldung("Ziel gehalten")
		else:
			_meldung("Kein freies Ziel")

		get_viewport().set_input_as_handled()


## Gesucht ist die kleinste positive Flugzeit.
## |r + v*t|² = (Lauflänge + Geschosstempo*t)²
## Die Mündung liegt bereits ein Stück vor der Schwenkachse.
func _flugzeit(r: Vector3, v: Vector3) -> float:
	var laenge := 3.5 - _rueck
	var a := v.length_squared() - TEMPO * TEMPO
	var b := 2.0 * (r.dot(v) - TEMPO * laenge)
	var c := r.length_squared() - laenge * laenge

	if c <= 0.0:
		return -1.0

	if absf(a) < 0.0001:
		if absf(b) < 0.0001:
			return -1.0
		var t := -c / b
		return t if t > 0.0 else -1.0

	var disk := b * b - 4.0 * a * c
	if disk < 0.0:
		return -1.0

	var wurzel := sqrt(disk)
	var t1 := (-b - wurzel) / (2.0 * a)
	var t2 := (-b + wurzel) / (2.0 * a)
	var best := INF

	if t1 > 0.0:
		best = t1
	if t2 > 0.0:
		best = minf(best, t2)

	return best if best < INF else -1.0


func _zielen(cam: Camera3D, dt: float) -> void:
	if not is_instance_valid(cam):
		return

	var von := cam.global_position
	var ende := von - cam.global_basis.z * 400.0
	var h := _strahl(von, ende, _ohne)
	_blickpunkt = ende if h.is_empty() else h.position

	if _tick % 6 == 0:
		_suchen(cam)

	if not _brauchbar(_ziel):
		if _fest:
			_meldung("Ziel verloren")
		_ziel = null
		_fest = false

	var achse := _achse()
	_vorhalt = _blickpunkt
	_hat_loesung = true

	if is_instance_valid(_ziel):
		var r := _ziel.global_position - achse
		var v := _ziel.linear_velocity
		var t := _flugzeit(r, v)
		_hat_loesung = t > 0.0 and t <= LEBENSZEIT

		if _hat_loesung:
			_vorhalt = _ziel.global_position + v * t
		else:
			_vorhalt = _ziel.global_position

	var d := _vorhalt - achse
	if d.length_squared() < 0.0001:
		_hat_loesung = false
		return

	_soll = d.normalized()

	if not _strom():
		return

	var lokal := global_basis.inverse() * _soll
	var flach := Vector2(lokal.x, lokal.z).length()
	var gier_ziel := _gier

	if flach > 0.00001:
		gier_ziel = atan2(-lokal.x, -lokal.z)

	var hoch_ziel := clampf(
		atan2(lokal.y, flach),
		deg_to_rad(MIN_HOEHE),
		deg_to_rad(MAX_HOEHE)
	)

	var differenz := wrapf(gier_ziel - _gier, -PI, PI)
	var schritt := deg_to_rad(DREHEN) * dt

	_gier = wrapf(
		_gier + clampf(differenz, -schritt, schritt),
		-PI, PI
	)
	_hoehe = move_toward(_hoehe, hoch_ziel, deg_to_rad(HEBEN) * dt)


func steer(dir: Vector3, dt: float) -> void:
	if not active or not whole():
		return

	var cam := _kamera()
	if not is_instance_valid(cam):
		return

	var lokal := cam.global_basis.inverse() * dir
	_zoom = clampf(_zoom + lokal.z * 48.0 * dt, 18.0, 70.0)


## Frei zum Schuss, wenn die Abweichung am Ziel kleiner ist als ein Fünftel seiner Größe. Ein fester Winkel wäre auf 60 m ein Meter.
func _gerichtet() -> bool:
	if not _hat_loesung:
		return false
	var erlaubt := 0.004
	if is_instance_valid(_ziel):
		erlaubt = clampf(_ziel.size * 0.2 / maxf(_vorhalt.distance_to(_achse()), 1.0), 0.0004, 0.02)
	return _richtung().angle_to(_soll) <= erlaubt


func _schiff_im_weg() -> bool:
	if not is_instance_valid(level):
		return true

	var a := _muendung()
	var b := a + _richtung() * 40.0
	var h := _strahl(a, b, _ohne)

	if h.is_empty():
		return false

	var p: Vector3 = h.position
	return level.ship_box.has_point(p) or level.ship_box.grow(0.02).has_point(p)


# ---------------------------------------------------------------------------
# Kondensator, Magazin und Schuss
# ---------------------------------------------------------------------------

func nachfuellen(l: Loot) -> bool:
	if not whole() or schuss >= KAPAZITAET:
		return false

	if not is_instance_valid(l) or l.is_queued_for_deletion():
		return false
	if l.freeze:
		return false

	var menge := 0
	match l.id:
		"ab_erz_eisen":
			menge = 4
		"rg_geschoss":
			menge = 1
		_:
			return false

	schuss = mini(KAPAZITAET, schuss + menge)
	l.queue_free()
	_meldung("Magazin: %d / %d" % [schuss, KAPAZITAET])
	return true


func grip() -> void:
	if not active:
		return
	if not whole():
		_meldung("Railgun beschädigt")
		return
	if not _strom():
		_meldung("Kein Strom")
		return
	if schuss <= 0:
		_meldung("Magazin leer: Eisenerz in den Trichter am Pult", 3.0)
		return
	if ladung < 1.0:
		_meldung("Lädt: %d %%" % int(ladung * 100.0))
		return
	if not _hat_loesung:
		_meldung("Kein erreichbarer Vorhaltepunkt")
		return
	if not _gerichtet():
		_meldung("Richtet sich aus")
		return

	_eigenes_schiff = _schiff_im_weg()
	if _eigenes_schiff:
		_meldung("Eigenes Schiff im Schussfeld")
		return

	if not is_instance_valid(level) or _geschossnetz == null:
		_meldung("Geschoss fehlt")
		return

	var f := Flug.new()
	f.ort = _muendung()
	f.richtung = _richtung()
	f.ohne = _ohne.duplicate()

	var n := MeshInstance3D.new()
	n.mesh = _geschossnetz
	n.material_override = Look.variant(1.8)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("draussen", true)
	level.add_child(n)
	n.global_transform = Transform3D(
		Basis.looking_at(f.richtung, Vector3.UP),
		f.ort
	)

	var spur := MeshInstance3D.new()
	spur.mesh = _spurnetz
	spur.material_override = _spurstoff
	spur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spur.rotation_degrees = Vector3(90, 0, 0)
	spur.position = Vector3(0, 0, 0.82)
	n.add_child(spur)

	f.node = n
	_fluege.push_back(f)

	schuss -= 1
	ladung = 0.0
	_rueckzeit = RUECKLAUF
	_rueck = RUECKWEG
	_bend()

	_blitz(f.ort, Color("bdeaff"), 7.0, 0.095)

	if is_instance_valid(_schlag):
		_schlag.play()

	var cam := _kamera()
	if is_instance_valid(cam):
		cam.set("shake", 0.6)

	_meldung("Schuss", 0.35)


func _laden(dt: float) -> void:
	if not _strom() or schuss <= 0:
		if _brummt and is_instance_valid(_brummen):
			_brummen.stop()
		_brummt = false
		return

	if ladung >= 1.0:
		return

	if not _brummt and is_instance_valid(_brummen):
		_brummen.play(ladung * LADEZEIT)
		_brummt = true

	ladung = minf(1.0, ladung + dt / LADEZEIT)

	if ladung >= 1.0:
		_brummt = false
		if is_instance_valid(_brummen):
			_brummen.stop()


func _physics_process(dt: float) -> void:
	_tick += 1

	# Bereits fliegende Geschosse bleiben unabhängig vom Zustand des Turms.
	_flug(dt)

	if _hinweiszeit > 0.0:
		_hinweiszeit = maxf(0.0, _hinweiszeit - dt)
		if _hinweiszeit == 0.0:
			note = ""

	if _defekt:
		return
	if not whole():
		_fail()
		return

	_laden(dt)

	var alt := _rueck
	if _rueckzeit > 0.0:
		_rueckzeit = maxf(0.0, _rueckzeit - dt)
		var t := _rueckzeit / RUECKLAUF
		_rueck = RUECKWEG * smoothstep(0.0, 1.0, t)

	if active:
		var cam := _kamera()
		if is_instance_valid(cam):
			_zielen(cam, dt)
		_bend()
		_eigenes_schiff = _schiff_im_weg()
	elif alt != _rueck:
		_bend()

	_carry()


# ---------------------------------------------------------------------------
# Flug und Treffer
# ---------------------------------------------------------------------------

func _flug(dt: float) -> void:
	for i: int in range(_fluege.size() - 1, -1, -1):
		var f := _fluege[i]

		if not is_instance_valid(f.node):
			_fluege.remove_at(i)
			continue

		var schritt := minf(dt, LEBENSZEIT - f.alter)
		f.alter += schritt
		var ende := f.ort + f.richtung * TEMPO * schritt
		var fertig := false

		# Mehrere dünne Bleche können im selben Physikschritt liegen.
		for j: int in 4:
			if f.ort.distance_squared_to(ende) < 0.000001:
				break

			var h := _strahl(f.ort, ende, f.ohne)
			if h.is_empty():
				f.ort = ende
				break

			var at: Vector3 = h.position
			var normal: Vector3 = h.normal
			if normal.length_squared() < 0.01:
				normal = -f.richtung

			f.ort = at
			f.getroffen = true

			if not _treffer(f, h, at, normal):
				fertig = true
				break

			var rid: RID = h.rid
			if rid.is_valid() and not f.ohne.has(rid):
				f.ohne.push_back(rid)

			var rest := at.distance_to(ende)
			f.ort = at + f.richtung * minf(0.006, rest)

		if is_instance_valid(f.node):
			f.node.global_position = f.ort

		if fertig or f.alter >= LEBENSZEIT:
			if f.getroffen:
				_restgeschoss(f)
			if is_instance_valid(f.node):
				f.node.queue_free()
			_fluege.remove_at(i)


func _treffer(
	f: Flug, h: Dictionary, at: Vector3, normal: Vector3
) -> bool:
	var n: Variant = h.get("collider")
	if not is_instance_valid(n):
		return false

	Fx.sparks(at, normal)
	Fx.dust(at, normal)
	_blitz(at + normal * 0.07, Color("ffe6bf"), 4.2, 0.085)

	if n is Loot:
		var l := n as Loot

		if l.id.begins_with("brocken_") or l.id.begins_with("asteroid_"):
			if not _zerplatzen(l, at, normal):
				_stossen(l, at, f.richtung)
			return false

	if n is StaticBody3D and (n as StaticBody3D).get_meta("fels", false):
		for i: int in 3:
			var d := (normal + Vector3(
				randf_range(-0.45, 0.45),
				randf_range(-0.45, 0.45),
				randf_range(-0.45, 0.45)
			)).normalized()
			Fx.dust(at + d * 0.08, d)

		_erz(at + normal * 0.22, normal)
		return false

	_stanzen(n, at, normal, f.richtung)

	if n is Loot:
		_stossen(n as Loot, at, f.richtung)

	f.durch += 1
	return f.durch < 3


func _stossen(l: Loot, at: Vector3, richtung: Vector3) -> void:
	if not is_instance_valid(l) or l.is_queued_for_deletion() or l.freeze:
		return

	var impuls := minf(216.0, l.mass * 6.0)
	l.sleeping = false
	l.apply_impulse(richtung * impuls, at - l.global_position)


func _erz(at: Vector3, richtung: Vector3) -> Loot:
	if not is_instance_valid(aussen) or not aussen.has_method("erz"):
		return null

	var l := aussen.call("erz", at, richtung) as Loot
	if not is_instance_valid(l) or l.is_queued_for_deletion():
		return null
	return l


func _zerplatzen(l: Loot, at: Vector3, normal: Vector3) -> bool:
	if not is_instance_valid(l) or not is_instance_valid(aussen):
		return false

	var basis := MeshKit.basis_y(normal)
	var neu: Array[Loot] = []
	var mitte := l.global_position
	var radius := clampf(l.size * 0.36, 0.28, 0.8)

	for i: int in 4:
		var a := TAU * float(i) / 4.0 + 0.38
		var lokal := Vector3(cos(a), 0.42 + 0.16 * (i % 2), sin(a))
		var d := (basis * lokal.normalized()).normalized()
		var e := _erz(mitte + d * radius, d)

		if not is_instance_valid(e):
			# Ein voller Erzvorrat darf den Ursprungsbrocken nicht vernichten.
			for vorher: Loot in neu:
				if is_instance_valid(vorher):
					vorher.queue_free()
			return false

		e.linear_velocity = d * randf_range(1.0, 2.0)
		e.angular_velocity = Vector3(
			randf_range(-1.5, 1.5),
			randf_range(-1.5, 1.5),
			randf_range(-1.5, 1.5)
		)
		neu.push_back(e)

	if is_instance_valid(l):
		l.queue_free()

	Fx.dust(at, normal)
	return true


## So tief muss das Loch gehen, damit der Kern frei wird: bis in den ersten Hohlraum hinter der Wand, sonst ganz hindurch.
func _tiefe(n: Variant, at: Vector3, d: Vector3) -> float:
	var mi: MeshInstance3D = null
	if n is Loot:
		mi = (n as Loot).mesh_i
	elif n is Node:
		for k: Node in (n as Node).get_children():
			if k is MeshInstance3D:
				mi = k as MeshInstance3D
	if not is_instance_valid(mi) or mi.mesh == null:
		return 0.6
	var inv := mi.global_transform.affine_inverse()
	var a := inv * (at - d * 0.15)
	var b := inv * (at + d * DURCHSCHLAG)
	var f := mi.mesh.get_faces()
	var wege: Array[float] = []
	for i: int in range(0, f.size(), 3):
		var s: Variant = Geometry3D.segment_intersects_triangle(a, b, f[i], f[i + 1], f[i + 2])
		if s != null:
			wege.push_back((mi.global_transform * (s as Vector3) - at).dot(d))
	if wege.is_empty():
		return 0.6
	wege.sort()
	for i: int in range(1, wege.size() - 1): # ungerade Nummer: hier kommt er heraus
		if i % 2 == 1 and wege[i + 1] - wege[i] > 0.12:
			return wege[i] + minf(0.1, (wege[i + 1] - wege[i]) * 0.5)
	return wege[wege.size() - 1] + 0.12


func _stanzen(n: Variant, at: Vector3, normal: Vector3, richtung: Vector3) -> void:
	if not is_instance_valid(haupt):
		return

	var tool := haupt.get("tool") as Object # CutTool ist kein Node
	if tool == null:
		return

	var s := tool.get("spreng") as Node
	if not is_instance_valid(s):
		return
	if not s.has_method("_ausstanzen") or not s.has_method("_quer"):
		return

	var achse := normal - richtung
	if achse.length_squared() < 0.000001:
		achse = -richtung
	achse = achse.normalized()

	var ring := PackedVector2Array()
	for i: int in 12:
		ring.push_back(Vector2.from_angle(TAU * float(i) / 12.0) * LOCH)

	var keine: Array[PackedVector2Array] = []
	var basis: Basis = s.call("_quer", achse)
	var xf := Transform3D(basis, at)
	var auftrag: Array = s.get("_auftrag")

	var tief := _tiefe(n, at, -achse)

	# Der Auftrag kommt bis zu 8 Ticks später dran, solange treibt das Ziel weiter: Lage am Ziel merken.
	var am: Variant = null
	if is_instance_valid(n) and n is Node3D:
		am = (n as Node3D).global_transform.affine_inverse() * xf

	auftrag.push_back(func() -> void:
		if not is_instance_valid(s):
			return
		var jetzt := xf
		if am != null and is_instance_valid(n):
			jetzt = (n as Node3D).global_transform * (am as Transform3D)
		s.call("_ausstanzen", jetzt, ring, keine, tief, -jetzt.basis.z * 3.0, 0.3)
	)


func _restgeschoss(f: Flug) -> void:
	if not is_instance_valid(level):
		return

	var l := Loot.make("rg_geschoss", "Metallgeschoss", 1.2, 14)
	level.add_child(l)

	if not is_instance_valid(l):
		return

	l.global_transform = Transform3D(
		Basis.looking_at(f.richtung, Vector3.UP),
		f.ort - f.richtung * 0.19
	)
	l.linear_velocity = -f.richtung * 0.16 + Vector3.UP * 0.06
	l.angular_velocity = Vector3(0.23, -0.31, 0.12)


func _blitz(at: Vector3, farbe: Color, energie: float, dauer: float) -> void:
	if not is_instance_valid(level):
		return

	var licht := OmniLight3D.new()
	licht.light_color = farbe
	licht.light_energy = energie
	licht.omni_range = 5.0
	licht.shadow_enabled = false
	licht.set_meta("draussen", true)
	level.add_child(licht)
	licht.global_position = at

	var tw := licht.create_tween()
	tw.tween_property(licht, "light_energy", 0.0, dauer)
	tw.tween_callback(licht.queue_free)


# ---------------------------------------------------------------------------
# Geräusche
# Zwei kurze, lokal erzeugte Geräusche ohne externe Audiodateien.
# ---------------------------------------------------------------------------

func _klang(laden: bool) -> AudioStreamWAV:
	var rate := 22050
	var dauer := LADEZEIT if laden else 0.39
	var zahl := int(dauer * rate)
	var daten := PackedByteArray()
	daten.resize(zahl * 2)

	var rng := RandomNumberGenerator.new()
	rng.seed = 791041 if laden else 42071
	var phase := 0.0
	var tief := 0.0

	for i: int in zahl:
		var t := float(i) / float(rate)
		var u := t / dauer
		var rauschen := rng.randf_range(-1.0, 1.0)
		var wert := 0.0

		if laden:
			var hz := 64.0 + 179.0 * u * u
			phase += TAU * hz / float(rate)
			var huelle := minf(1.0, t * 24.0) * minf(1.0, (dauer - t) * 32.0)
			wert = (
				sin(phase) * 0.31
				+ sin(phase * 2.01) * 0.11
				+ sin(phase * 3.0) * 0.05
				+ rauschen * 0.025
			) * huelle
		else:
			tief = lerpf(tief, rauschen, 0.21)
			var knall := rauschen * exp(-t * 74.0)
			var schlag := sin(TAU * (107.0 * t - 83.0 * t * t)) * exp(-t * 19.0)
			var blech := sin(TAU * 719.0 * t) * exp(-t * 32.0)
			wert = (
				knall * 0.70
				+ schlag * 0.65
				+ tief * exp(-t * 12.0) * 0.57
				+ blech * 0.16
			)

		daten.encode_s16(i * 2, int(clampf(wert, -1.0, 1.0) * 32760.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = daten
	return wav


func _ton_aufbauen() -> void:
	_brummen = AudioStreamPlayer3D.new()
	_brummen.stream = _klang(true)
	_brummen.position = Vector3(0, 1.16, 0)
	_brummen.volume_db = -12.0
	_brummen.unit_size = 5.0
	_brummen.max_distance = 36.0
	add_child(_brummen)

	_schlag = AudioStreamPlayer3D.new()
	_schlag.stream = _klang(false)
	_schlag.position = Vector3(0, 1.25, 0)
	_schlag.volume_db = 1.0
	_schlag.unit_size = 9.0
	_schlag.max_distance = 90.0
	add_child(_schlag)


# ---------------------------------------------------------------------------
# Kamera und eigene Anzeige
# ---------------------------------------------------------------------------

func _anzeige_aufbauen() -> void:
	_anzeige = CanvasLayer.new()
	_anzeige.layer = 24
	_anzeige.visible = false
	add_child(_anzeige)

	_bild = Control.new()
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anzeige.add_child(_bild)
	_bild.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bild.draw.connect(_zeichnen)


func _process(_dt: float) -> void:
	var cam := _kamera()
	var an := active and whole()

	if is_instance_valid(_anzeige):
		_anzeige.visible = an

	if an:
		if not _vorher_aktiv:
			if is_instance_valid(cam):
				_alt_fov = cam.fov
			_zoom = 70.0

		if is_instance_valid(cam):
			cam.fov = _zoom

		if is_instance_valid(haupt):
			var hud: Variant = haupt.get("hud")
			if is_instance_valid(hud):
				hud.set("rig", null)
				hud.set("visible", false) # die eigene Anzeige ersetzt sie

		if is_instance_valid(_bild):
			_bild.queue_redraw()

	elif _vorher_aktiv:
		if is_instance_valid(cam):
			cam.fov = _alt_fov
		_hud_zurueck()
		release()

	_vorher_aktiv = an


func _text(
	p: Vector2, text: String, farbe: Color,
	groesse := 17, mittig := false
) -> void:
	if not is_instance_valid(_bild):
		return

	var schrift := ThemeDB.fallback_font
	var ort := p

	if mittig:
		ort.x -= schrift.get_string_size(
			text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse
		).x * 0.5

	_bild.draw_string_outline(
		schrift, ort, text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, 4,
		Color(0.01, 0.02, 0.03, 0.96)
	)
	_bild.draw_string(
		schrift, ort, text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe
	)


func _linie(a: Vector2, b: Vector2, farbe: Color, dicke := 1.5) -> void:
	if is_instance_valid(_bild):
		_bild.draw_line(a, b, farbe, dicke, true)


func _klammern(p: Vector2, r: float, farbe: Color) -> void:
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			var e := p + Vector2(x, y) * r
			var l := clampf(r * 0.43, 8.0, 22.0)
			_linie(e, e - Vector2(x * l, 0), farbe, 2.0)
			_linie(e, e - Vector2(0, y * l), farbe, 2.0)


func _raute(p: Vector2, farbe: Color) -> void:
	var v := PackedVector2Array([
		p + Vector2(0, -9),
		p + Vector2(9, 0),
		p + Vector2(0, 9),
		p + Vector2(-9, 0),
		p + Vector2(0, -9),
	])
	if is_instance_valid(_bild):
		_bild.draw_polyline(v, farbe, 1.8, true)


func _zielbild(cam: Camera3D, mass: Vector2) -> void:
	if not is_instance_valid(cam) or not _brauchbar(_ziel):
		return

	var farbe := BERNSTEIN if _fest else TUERKIS
	var ort := _ziel.global_position
	var r := ort - _achse()
	var weit := r.length()
	var v := _ziel.linear_velocity
	var radial := r.normalized()
	var anflug := -v.dot(radial)
	var quer := (v - radial * v.dot(radial)).length()

	if not cam.is_position_behind(ort):
		var p := cam.unproject_position(ort)
		var rand := cam.unproject_position(ort + cam.global_basis.x * _ziel.size)
		var radius := clampf(p.distance_to(rand), 17.0, 116.0)

		_klammern(p, radius, farbe)

		if _hat_loesung and not cam.is_position_behind(_vorhalt):
			var vpunkt := cam.unproject_position(_vorhalt)
			_linie(p, vpunkt, Color(farbe.r, farbe.g, farbe.b, 0.65), 1.1)
			_raute(vpunkt, farbe)

	var x := maxf(20.0, mass.x - 335.0)
	var y := mass.y * 0.29

	_text(Vector2(x, y), "GEHALTEN" if _fest else "ZIELVORSCHLAG",
		farbe, 15)
	_text(Vector2(x, y + 27), _ziel.title, farbe, 20)
	_text(Vector2(x, y + 54), "%.1f m    %.1f kg" % [
		weit, _ziel.mass
	], farbe)
	_text(Vector2(x, y + 78), "Quer %.1f m/s" % quer, farbe)
	_text(Vector2(x, y + 102), "Annäherung %+.1f m/s" % anflug, farbe)

	if not _hat_loesung:
		_text(Vector2(x, y + 130), "Außer Reichweite", BERNSTEIN)


func _zeichnen() -> void:
	if not active or not whole() or not is_instance_valid(_bild):
		return

	var cam := _kamera()
	if not is_instance_valid(cam):
		return

	var mass := _bild.size
	var mitte := mass * 0.5
	var farbe := BERNSTEIN if _fest else TUERKIS

	# Festes Fadenkreuz und einzelne Striche außerhalb des Zentrums.
	for d: Vector2 in [
		Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN
	]:
		_linie(mitte + d * 5.0, mitte + d * 19.0, TUERKIS, 1.5)
		_linie(mitte + d * 28.0, mitte + d * 32.0, TUERKIS, 1.2)

	_bild.draw_circle(mitte, 1.7, TUERKIS)

	# Die Entfernung der Projektion entspricht der Entfernung des Sollpunkts.
	var laenge := clampf(_vorhalt.distance_to(_achse()), 4.0, 400.0)
	var ist := _achse() + _richtung() * laenge

	if not cam.is_position_behind(ist):
		var kreis := cam.unproject_position(ist)
		_bild.draw_arc(kreis, 12.0, 0.0, TAU, 40, farbe, 1.5, true)

		if (
			_strom()
			and ladung >= 1.0
			and schuss > 0
			and _gerichtet()
			and not _eigenes_schiff
		):
			_bild.draw_circle(kreis, 3.4, farbe)

	_zielbild(cam, mass)

	var links := mitte.x - 164.0
	var unten := mass.y - 115.0
	var balken := Rect2(links, unten, 235.0, 13.0)

	_bild.draw_rect(balken.grow(3.0), DUNKEL, true)
	_bild.draw_rect(balken, TUERKIS, false, 1.0)

	var fuellung := Rect2(
		balken.position + Vector2(2, 2),
		Vector2((balken.size.x - 4.0) * ladung, balken.size.y - 4.0)
	)
	_bild.draw_rect(fuellung, TUERKIS if _strom() else BERNSTEIN)

	_text(Vector2(links, unten - 9.0),
		"Kondensator  %d %%" % int(ladung * 100.0), TUERKIS, 15)
	_text(Vector2(links + 249.0, unten + 12.0),
		"%02d / %02d" % [schuss, KAPAZITAET],
		BERNSTEIN if schuss <= 2 else TUERKIS, 20)

	_text(Vector2(24, 38), "RAILGUN", TUERKIS, 18)
	_text(Vector2(24, 62), "Bildwinkel %.0f°" % _zoom, TUERKIS, 15)
	_text(Vector2(24, 84), "Höhe %+.1f°" % rad_to_deg(_hoehe), TUERKIS, 15)

	var status := note
	var hud: Variant = haupt.get("hud") if is_instance_valid(haupt) else null
	if status.is_empty() and is_instance_valid(hud) and float(hud.get("msg_t")) > 0.0:
		status = hud.get("msg") # main.gd nimmt note an sich und reicht es dorthin weiter

	if status.is_empty():
		if not _strom():
			status = "Kein Strom"
		elif _eigenes_schiff:
			status = "Eigenes Schiff im Schussfeld"
		elif schuss == 0:
			status = "Magazin leer: Eisenerz in den Trichter am Pult"
		elif not _gerichtet():
			status = "Richtet sich aus"

	if not status.is_empty():
		_text(Vector2(mitte.x, unten + 40.0), status, BERNSTEIN, 17, true)

	var hilfe := "Maus: zielen   Linksklick: Schuss   Rechtsklick: Ziel halten   W S: Zoom   B: Pult verlassen"
	var groesse := 16

	if mass.x < 850.0:
		groesse = 13

	_text(Vector2(mitte.x, mass.y - 23.0), hilfe, TUERKIS, groesse, true)


func _hud_zurueck() -> void:
	var hud: Variant = haupt.get("hud") if is_instance_valid(haupt) else null
	if is_instance_valid(hud):
		hud.set("visible", true)


func _exit_tree() -> void:
	if _vorher_aktiv:
		_hud_zurueck()
		var cam := _kamera()
		if is_instance_valid(cam):
			cam.fov = _alt_fov

	for f: Flug in _fluege:
		if is_instance_valid(f.node):
			f.node.queue_free()

	_fluege.clear()

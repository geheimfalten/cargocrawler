class_name CutTool
extends RefCounted
## Schnittformen und Schnitthilfe. Frei zieht der Spieler den Strahl selbst; Schwert, Rechteck und Kreis zeichnet er vor,
## beim Loslassen faehrt der Arm sie ab. Die Form haengt am getroffenen Koerper, auch wenn der treibt.

enum { FREE, SWORD, RECT, CIRCLE }
const NAMES := ["Frei", "Schwert", "Rechteck", "Kreis"]
const STEP := 0.025           ## m pro Tick: ruhige Hand
const SLASH := 0.15           ## m pro Tick: Schwerthieb
const REACH := 2.9            ## so weit kommt der Strahl von der Schulter aus
const DEEP := 2.5             ## weiter wird die Dicke nicht gemessen

var p: Player
var cutter: Cutter
var scanner: Scanner
var danger := ""              ## liegt hinter der Flaeche, vom Scanner gezeigt
var mode := FREE
var drawing := false
var running := false
var preview: Array = []       ## [Weltpunkt, geht durch]
var need := 0.0               ## noetige Tiefe an der dicksten Stelle (0 = nichts getroffen)
var too_far := false
var note := ""                ## Meldung fuer die Anzeige, wird dort abgeholt
var done := 0.0               ## Fortschritt 0..1

var _o := Vector3.ZERO        ## Sehstrahl beim Druecken
var _d := Vector3.ZERO
var _has := false             ## Zeichenebene gefunden
var _on: Loot                 ## Koerper, an dem die Form haengt (null: Welt)
var _mesh: Mesh
var _f := Transform3D.IDENTITY   ## Zeichenebene, bezogen auf _on
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _angle := 0.0
var _spent := false
var _apex := Vector3.ZERO     ## fester Ausgangspunkt des Strahls, bezogen auf _on
var _path := PackedVector2Array()
var _k := 0
var _tick := 0


func pick(m: int) -> void:
	if running:
		return
	cancel()
	mode = m


func cancel() -> void:
	_spent = drawing
	drawing = false
	_has = false
	preview = []
	need = 0.0


## Ein Tick. o, view: Kamera; down: Schneidtaste; roll: Q und E drehen das Rechteck.
func step(dt: float, down: bool, roll: float, o: Vector3, view: Basis) -> void:
	_tick += 1
	if running:
		_run()
		return
	if not down:
		_spent = false
	if mode == FREE:
		if _tick % 4 == 0:
			_probe_free(o, -view.z)
		return
	if down and not drawing and not _spent:
		drawing = true
		_has = false
		_angle = 0.0
		_o = o
		_d = -view.z
	if not drawing:
		return
	p.brake = true
	if not _has or mode == SWORD:
		_find(o, view)
	if _has:
		if _on and not is_instance_valid(_on):
			cancel()
			return
		_angle += roll * 1.5 * dt
		_b = _flat(o, -view.z, _b)
		if _tick % 3 == 0 or not down:
			_look()
	if not down:
		_release()


func _find(o: Vector3, view: Basis) -> void:
	var h := _ray(o + view.z * -0.4, -view.z, 7.0)
	if h.is_empty():
		return
	if _has and o.distance_to(h.position) > o.distance_to(_base() * _f.origin) - 0.15:
		return # das Schwert nimmt sich, was unterwegs am naechsten liegt
	var n: Vector3 = h.normal
	if mode == SWORD or n.dot(view.z) < 0.5:
		n = view.z
	var up := view.y - n * view.y.dot(n)
	up = up.normalized() if up.length() > 0.1 else view.x.cross(n).normalized()
	_on = h.collider as Loot
	_mesh = _on.mesh_i.mesh if _on else null
	_f = _base().affine_inverse() * Transform3D(Basis(up.cross(n), up, n), h.position)
	_has = true
	_a = _flat(_o, _d, Vector2.ZERO, false)
	_b = _a


func _base() -> Transform3D:
	return _on.global_transform if _on else Transform3D.IDENTITY


## Sehstrahl auf die Zeichenebene, hoechstens 1.6 m vom Anfang.
func _flat(o: Vector3, d: Vector3, old: Vector2, short := true) -> Vector2:
	var inv := (_base() * _f).affine_inverse()
	var a := inv * o
	var v := inv.basis * d
	if v.z > -0.05:
		return old
	var q := a - v * (a.z / v.z)
	var x := Vector2(q.x, q.y)
	return _a + (x - _a).limit_length(1.6) if short else x


## Eckpunkte der Form auf der Zeichenebene, geschlossen und mit etwas Ueberstand.
func outline() -> PackedVector2Array:
	var out := PackedVector2Array()
	match mode:
		SWORD:
			var d := (_b - _a).normalized() * 0.05
			out = PackedVector2Array([_a - d, _b + d])
		RECT:
			var q := (_b - _a).rotated(-_angle)
			var c := [_a, _a + Vector2(q.x, 0).rotated(_angle), _b, _a + Vector2(0, q.y).rotated(_angle)]
			var m: Vector2 = (c[0] + c[1]) * 0.5
			out = PackedVector2Array([m, c[1], c[2], c[3], c[0], m, m + ((c[1] as Vector2) - m).limit_length(0.05)])
		CIRCLE:
			var r := _a.distance_to(_b)
			var n := clampi(int(r * 90.0), 20, 72)
			for k in n + 2:
				out.push_back(_a + Vector2.from_angle(TAU * k / n) * r)
	return out


static func _dense(q: PackedVector2Array, gap: float) -> PackedVector2Array:
	var out := PackedVector2Array([q[0]])
	for k in q.size() - 1:
		var n := maxi(1, ceili(q[k].distance_to(q[k + 1]) / gap))
		for i in n:
			out.push_back(q[k].lerp(q[k + 1], (i + 1.0) / n))
	return out


func _eye() -> Vector3:
	var s := p.limbs[1].shoulder()
	var x := _base() * _f
	var mitte := x * Vector3((_a.x + _b.x) * 0.5, (_a.y + _b.y) * 0.5, 0)
	var d := (mitte - s).normalized()
	# In der Enge zieht er den Arm ein. Dicht vor einer grossen Form traefe der Strahl die Raender sonst zu flach.
	var platz := s.distance_to(mitte) - maxf(0.1, _a.distance_to(_b) * (0.8 if mode == CIRCLE else 0.45))
	return s + d * clampf(platz, 0.0, p.reach_to(s, d))


## Schnitthilfe: wo trifft die Form, und reicht die Tiefe?
func _look() -> void:
	preview = []
	need = 0.0
	danger = ""
	too_far = false
	if _a.distance_to(_b) < 0.03:
		return
	var x := _base() * _f
	var eye := _eye()
	var q := outline()
	var near := false
	var sum := 0.0
	for k in q.size() - 1:
		sum += q[k].distance_to(q[k + 1])
	for v in _dense(q, maxf(0.05, sum / 40.0)):
		var at := x * Vector3(v.x, v.y, 0)
		var d := (at - eye).normalized()
		var far := at.distance_to(p.limbs[1].shoulder()) > REACH
		too_far = too_far or far
		near = near or not far
		var h := _ray(eye, d, eye.distance_to(at) + 0.6)
		if h.is_empty():
			preview.push_back([at, true])
			continue
		var t := thick(h, d)
		need = maxf(need, t)
		if danger == "":
			danger = scanner.warn(h.position, h.position + d * p.beam_depth, h.collider)
		preview.push_back([h.position + h.normal * 0.004, t <= p.beam_depth])
	if mode == SWORD: # Enden duerfen ins Leere gehen
		too_far = not near


func _probe_free(o: Vector3, d: Vector3) -> void:
	need = 0.0
	danger = ""
	if p.cutting or scanner.mode != Scanner.OFF:
		var h := _ray(o + d * 0.4, d, 6.0)
		if not h.is_empty():
			need = thick(h, d)
			danger = scanner.warn(h.position, h.position + d * p.beam_depth, h.collider)


func _ray(from: Vector3, d: Vector3, far: float) -> Dictionary:
	var ex: Array[RID] = [p.chest.get_rid(), p.pelvis.get_rid()]
	if p.held:
		ex.push_back(p.held.get_rid())
	return p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + d * far, Player.LAYER_WORLD | Player.LAYER_ITEM, ex))


## Dicke des getroffenen Koerpers entlang des Strahls: von hinten zurueckschauen, Fremdes ueberspringen.
func thick(h: Dictionary, d: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(h.position + d * DEEP, h.position, Player.LAYER_WORLD | Player.LAYER_ITEM)
	var ex: Array[RID] = [p.chest.get_rid(), p.pelvis.get_rid()]
	for k in 8:
		q.exclude = ex
		var b := p.get_world_3d().direct_space_state.intersect_ray(q)
		if b.is_empty():
			return DEEP
		if b.collider == h.collider:
			return (h.position as Vector3).distance_to(b.position)
		ex.push_back(b.rid)
	return DEEP


func _release() -> void:
	var small := not _has or _a.distance_to(_b) < 0.06
	if small or too_far:
		note = "Zu weit weg: näher heran" if not _has or not small else ""
		cancel()
		_spent = false
		return
	if need > p.beam_depth + 0.01 and need < DEEP:
		note = ("Geht nicht durch: %.1f m nötig, Mausrad stellt die Tiefe" % (ceilf(need * 10.0) / 10.0)).replace(".", ",")
	if mode == SWORD: # schnell, aber ungenau
		_b = _a + (_b - _a).rotated(randfn(0.0, 0.025)) * randf_range(1.0, 1.06)
	_path = _dense(outline(), SLASH if mode == SWORD else STEP)
	_apex = _base().affine_inverse() * _eye()
	_k = -14 # der Arm geht erst in Stellung
	drawing = false
	running = true


func _run() -> void:
	if (_mesh and (not is_instance_valid(_on) or _on.mesh_i.mesh != _mesh)) or p.tension < 0.4:
		_end(p.tension < 0.4)
		return
	var x := _base() * _f
	var v := _path[maxi(_k, 0)]
	var at := x * Vector3(v.x, v.y, 0)
	p.cutting = true
	p.brake = true
	p.aim_point = at
	p.aim_lock = false
	if at.distance_to(p.limbs[1].shoulder()) > REACH + 0.6 and mode != SWORD:
		_end(true)
		return
	if _k >= 0:
		var from := _base() * _apex
		var d := (at - from).normalized()
		var h := _ray(from, d, from.distance_to(at) + 0.6)
		cutter.beam(from, (h.position if not h.is_empty() else at) + d * p.beam_depth, _k > 0, p.held, 1.0 / Engine.physics_ticks_per_second)
		if h.is_empty():
			cutter.seam.lift()
		else:
			cutter.seam.trace(h.position, h.normal, h.collider)
			if _k % 3 == 0:
				Fx.sparks(h.position, h.normal)
	_k += 1
	done = clampf(float(_k) / _path.size(), 0.0, 1.0)
	if _k >= _path.size():
		_end(false)


func _end(broken: bool) -> void:
	running = false
	_spent = true
	_has = false
	preview = []
	need = 0.0
	done = 0.0
	p.cutting = false
	p.brake = false
	cutter.seam.lift()
	if broken:
		note = "Schnitt abgebrochen"

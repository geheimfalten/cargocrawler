class_name Schleimdose
extends Node3D
## Schleimdose (Taste 0): Rechtsklick spritzt einen Klecks, gehalten einen dicken
## Klecks haftet, wo er trifft. Loses, das ihn beruehrt, klebt genau dort (world/kleber.gd)
## Klecks auf losem Teil: klebt das Teil an das Naechste, das er beruehrt
## Weg damit: Plasmastrahl verdampft ihn. CutTool legt den Knoten an

const GRUEN := Color("7ddc2f")
const KLEIN := 0.055                  ## m, Radius
const GROSS := 0.17
const LADEZEIT := 1.1                 ## s bis zum dicksten Klecks
const TEMPO := 11.0                   ## m/s
const PAUSE := 0.22
const WEIT := 25.0                    ## m, Zielhilfe
const MEISTE := 40

class Klecks:
	var bild: MeshInstance3D          ## Kind seines Grunds
	var grund: Node3D
	var r := 0.05
	var hitze := 0.0

var tool: CutTool
var kleckse: Array[Klecks] = []
var _flug: Array[Dictionary] = []     ## {p, v, r, t, bild}
var _dose: MeshInstance3D
var _geist: MeshInstance3D
var _tropfen: MeshInstance3D          ## waechst beim Laden an der Duese
var _duese := Vector3(0, 0.06, -0.11)
var _druck := 0.0
var _gedrueckt := false
var _pause := 0.0
var _t := 0
var _in_hand := false

static var _stoff: StandardMaterial3D
static var _formen: Array[ArrayMesh] = []
static var _da := {}                  ## Level -> Schleimdose
static var _wartet := {}              ## Level -> gespeicherte Kleckse


func _ready() -> void:
	set_meta("buendel", true) # nicht schneidbar
	_vorbereiten()
	_da[tool.cutter.level.get_instance_id()] = self
	_dose = MeshInstance3D.new()
	if ResourceLoader.exists("res://assets/meshes/ut_schleimdose.res"):
		_dose.mesh = load("res://assets/meshes/ut_schleimdose.res")
		_dose.material_override = Look.stoff("ut_schleimdose", 3.0)
		_duese = load("res://models/ut_schleim.gd").duese()
	_dose.visible = false
	add_child(_dose)
	_tropfen = MeshInstance3D.new()
	_tropfen.mesh = _formen[3]
	_tropfen.material_override = _stoff
	_tropfen.visible = false
	add_child(_tropfen)
	_geist = MeshInstance3D.new()
	_geist.mesh = _formen[0]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(GRUEN, 0.28)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_geist.material_override = m
	_geist.visible = false
	for x in [_dose, _tropfen, _geist]:
		x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _exit_tree() -> void:
	for k: Variant in _da.keys():
		if is_same(_da[k], self):
			_da.erase(k)
			_wartet.erase(k)


static func _vorbereiten() -> void:
	if _stoff:
		return
	_stoff = StandardMaterial3D.new()
	_stoff.albedo_color = GRUEN
	_stoff.roughness = 0.07
	_stoff.metallic_specular = 0.75
	_stoff.emission_enabled = true
	_stoff.emission = GRUEN * 0.22
	_stoff.rim_enabled = true
	_stoff.rim = 0.6
	_stoff.rim_tint = 0.7
	var kugel := SphereMesh.new()
	kugel.radius = 1.0
	kugel.height = 2.0
	kugel.radial_segments = 18
	kugel.rings = 9
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 3:
		_formen.push_back(_spritzer(rng))
	var st := SurfaceTool.new() # zuletzt der Tropfen im Flug
	st.append_from(kugel, 0, Transform3D.IDENTITY)
	_formen.push_back(st.commit())


## Flacher Spritzer, Radius 1, Unterseite auf y = 0: Kuppe mit ungleichen Zungen, an den Enden Tropfen
static func _spritzer(rng: RandomNumberGenerator) -> ArrayMesh:
	const RUND := 56
	const RINGE := 10
	var zungen := []
	var w0 := rng.randf() * TAU
	for i in 8:
		zungen.push_back([w0 + TAU * (i + rng.randf_range(-0.32, 0.32)) / 8.0, rng.randf_range(0.08, 0.5), rng.randf_range(0.10, 0.19)])
	var rand := PackedFloat32Array()
	var dick := PackedFloat32Array()
	for i in RUND:
		var w := TAU * i / RUND
		var r := 0.56 + 0.03 * sin(w * 3.0 + w0)
		var d := 0.0
		for z: Array in zungen:
			var q := wrapf(w - float(z[0]), -PI, PI) / float(z[2])
			r += float(z[1]) * exp(-q * q)
			d += float(z[1]) * exp(-q * q)
		rand.push_back(r)
		dick.push_back(d)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var ort := func(i: int, k: int) -> Vector3:
		var t := float(k) / RINGE
		var w := TAU * (i % RUND) / RUND
		var weit := rand[i % RUND] * t
		var h := 0.44 * exp(-pow(weit / 0.42, 2.0)) + 0.10 * sqrt(maxf(0.0, 1.0 - pow(t, 6.0)))
		h += 0.30 * dick[i % RUND] * exp(-pow((t - 0.84) / 0.10, 2.0)) # Tropfen am Zungenende
		return Vector3(cos(w) * weit, h if k < RINGE else -0.03, sin(w) * weit)
	for i in RUND:
		for k in RINGE:
			var a: Vector3 = ort.call(i, k)
			var b: Vector3 = ort.call(i + 1, k)
			var c: Vector3 = ort.call(i + 1, k + 1)
			var d: Vector3 = ort.call(i, k + 1)
			for v: Vector3 in ([a, d, c] if k == 0 else [a, d, c, a, c, b]):
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	return st.commit()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_0 and Maus.modus == Input.MOUSE_MODE_CAPTURED:
		tool.pick(CutTool.SCHLEIM)
		if tool.mode == CutTool.SCHLEIM:
			tool.note = "Schleimdose: Rechtsklick spritzt, halten macht den Klecks dicker"


## Ein Tick mit gewaehlter Dose, gerufen von CutTool.step
func step(dt: float, down: bool, o: Vector3, d: Vector3) -> void:
	_pause -= dt
	var p := tool.p
	_in_hand = p.tension >= 0.4
	if not _in_hand:
		_druck = 0.0
		_gedrueckt = false
		return
	var ab := maxf(0.4, (p.limbs[1].shoulder() - o).dot(d))
	var h := tool._ray(o + d * ab, d, WEIT)
	var ziel: Vector3 = h.position if h.size() else o + d * WEIT
	p.dose = true
	p.aim_point = ziel
	_geist.visible = h.size() > 0
	if h.size():
		_geist.global_transform = _lage(h.position, h.normal, radius_jetzt())
	if down and (_gedrueckt or _pause <= 0.0):
		_gedrueckt = true
		_druck = minf(1.0, _druck + dt / LADEZEIT)
	if _gedrueckt and (not down or _druck >= 1.0):
		spritzen(_muendung(), ziel, radius_jetzt())
		_druck = 0.0
		_gedrueckt = false
		_pause = PAUSE


func radius_jetzt() -> float:
	return lerpf(KLEIN, GROSS, _druck)


static func _lage(at: Vector3, n: Vector3, r: float) -> Transform3D:
	return Transform3D(MeshKit.basis_y(n.normalized()) * Basis.from_scale(Vector3.ONE * r), at)


func _muendung() -> Vector3:
	return _dose.global_transform * _duese if _dose.is_inside_tree() else tool.p.limbs[1].foot


func spritzen(von: Vector3, ziel: Vector3, r: float) -> void:
	var p := tool.p
	var v := (ziel - von).normalized() * TEMPO
	var b := MeshInstance3D.new()
	b.mesh = _formen[3]
	b.material_override = _stoff
	add_child(b)
	b.global_position = von
	_flug.push_back({"p": von, "v": v + p.vel, "r": r, "t": 4.0, "bild": b})
	p._impulse(-v * pow(r, 3.0) * 4188.0 * 0.5) # Rueckstoss, halbe Wasserdichte
	Fx.dust(von, v * 0.1)


func _physics_process(dt: float) -> void:
	_t += 1
	if tool.mode != CutTool.SCHLEIM or not _in_hand:
		tool.p.dose = false
		_gedrueckt = false
		_druck = 0.0
		_geist.visible = false
	var id := tool.cutter.level.get_instance_id()
	if _wartet.has(id):
		_aufstellen(_wartet[id])
		_wartet.erase(id)
	for i in range(_flug.size() - 1, -1, -1):
		_fliegen(_flug[i], dt)
		if _flug[i].t <= 0.0:
			(_flug[i].bild as Node).queue_free()
			_flug.remove_at(i)
	for i in range(kleckse.size() - 1, -1, -1):
		var k := kleckse[i]
		if not is_instance_valid(k.bild) or k.bild.is_queued_for_deletion() or not is_instance_valid(k.grund):
			kleckse.remove_at(i)
			continue
		if _verdampft(k, dt):
			Fx.dust(k.bild.global_position, Vector3.UP)
			k.bild.queue_free()
			kleckse.remove_at(i)
			continue
		if (_t + i) % 3 == 0:
			_beruehren(k)


func _process(_dt: float) -> void:
	var an := tool.mode == CutTool.SCHLEIM and _in_hand and tool.p.dose
	_dose.visible = an and _dose.mesh != null
	_tropfen.visible = an and _druck > 0.02
	if not an:
		return
	var hand: Vector3 = tool.p.limbs[1].foot
	var d := (tool.p.aim_point - hand).normalized()
	var hoch := tool.p.chest.global_basis.y
	if absf(d.dot(hoch)) > 0.97:
		hoch = tool.p.chest.global_basis.z
	_dose.global_transform = Transform3D(Basis.looking_at(d, hoch), hand)
	var r := radius_jetzt() * 0.55
	_tropfen.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * r * (1.0 + 0.06 * sin(_t * 0.5))), _muendung() + d * r * 0.7)


func _fliegen(q: Dictionary, dt: float) -> void:
	q.t -= dt
	q.v += Forces.accel_at(q.p) * dt
	var v: Vector3 = q.v
	var h := tool._ray(q.p, v.normalized(), v.length() * dt + float(q.r) * 0.3)
	if h.is_empty():
		q.p += v * dt
		var lang := 1.0 + 0.18 * sin(q.t * 26.0)
		(q.bild as Node3D).global_transform = Transform3D(MeshKit.basis_y(v.normalized()) * Basis.from_scale(Vector3(1.0 / sqrt(lang), lang * 1.25, 1.0 / sqrt(lang)) * float(q.r) * 0.62), q.p)
		return
	q.t = 0.0
	if h.collider is RigidBody3D and not (h.collider as RigidBody3D).freeze:
		(h.collider as RigidBody3D).apply_impulse(v * pow(q.r, 3.0) * 4188.0 * 0.5, (h.position as Vector3) - (h.collider as Node3D).global_position)
	for n in 2:
		Fx.dust(h.position, h.normal)
	klatschen(h.collider, h.position, h.normal, q.r)


## Neuer Klecks. Auf einen vorhandenen getroffen: der wird dicker
func klatschen(grund: Node3D, at: Vector3, n: Vector3, r: float, still := false) -> Klecks:
	for k in kleckse:
		if k.grund == grund and is_instance_valid(k.bild) and k.bild.global_position.distance_to(at) < k.r * 0.7:
			k.r = minf(pow(pow(k.r, 3.0) + pow(r, 3.0), 1.0 / 3.0), GROSS * 1.4)
			_wackeln(k, still)
			return k
	if kleckse.size() >= MEISTE:
		var alt: Klecks = kleckse.pop_front()
		if is_instance_valid(alt.bild):
			alt.bild.queue_free()
	var k := Klecks.new()
	k.grund = grund
	k.r = r
	k.bild = MeshInstance3D.new()
	k.bild.mesh = _formen[randi() % 3]
	k.bild.material_override = _stoff
	k.bild.set_meta("buendel", true)
	k.bild.visibility_range_end = 60.0
	grund.add_child(k.bild)
	grund.move_child(k.bild, 0) # der Schneider sucht das Netz eines Teils hinten
	k.bild.global_transform = Transform3D(MeshKit.basis_y(n.normalized()) * Basis(Vector3.UP, randf() * TAU), at)
	kleckse.push_back(k)
	_wackeln(k, still)
	return k


## Flachklatschen und nachwabbeln
func _wackeln(k: Klecks, still: bool) -> void:
	var ruhe := Vector3.ONE * k.r
	if still:
		k.bild.scale = ruhe
		return
	k.bild.scale = ruhe * Vector3(0.6, 1.7, 0.6)
	var t := k.bild.create_tween()
	t.tween_property(k.bild, "scale", ruhe * Vector3(1.25, 0.6, 1.25), 0.07)
	t.tween_property(k.bild, "scale", ruhe, 0.55).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _verdampft(k: Klecks, dt: float) -> bool:
	var p := tool.p
	if p.beam_on and Geometry3D.get_closest_point_to_segment(k.bild.global_position, p.beam_from, p.beam_to).distance_to(k.bild.global_position) < k.r + 0.03:
		k.hitze += dt
	return k.hitze > 0.25


func _beruehren(k: Klecks) -> void:
	var lv := tool.cutter.level
	var eigen := k.grund as Loot
	var lose := eigen != null and not eigen.freeze
	var kleber := Kleber.bei(lv)
	var f := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = k.r * 1.1
	f.shape = s
	f.transform = Transform3D(Basis.IDENTITY, k.bild.global_position)
	f.collision_mask = Player.LAYER_ITEM | (Player.LAYER_WORLD if lose else 0)
	f.exclude = [(k.grund as CollisionObject3D).get_rid()] if k.grund is CollisionObject3D else []
	for h: Dictionary in get_world_3d().direct_space_state.intersect_shape(f, 4):
		var o := h.collider as Node3D
		if o == null or o == tool.p.chest or o == tool.p.pelvis:
			continue
		var l := o as Loot
		var grund := k.grund
		if l == null or l.freeze: # Festes trifft auf den Klecks am losen Teil
			if not lose:
				continue
			l = eigen
			grund = o
		if not darf(l) or kleber.geklebt(l):
			continue
		kleber.haften(l, grund, k.bild.global_position, false, _stoff, maxf(Kleber.TAST, k.r * 1.4))
		return


func darf(l: Loot) -> bool:
	return not l.id in Kleber.NICHT and l != tool.p.traglast.teil and Time.get_ticks_msec() - int(l.get_meta("kleb_los", -99999)) > 2500


# --- Spielstand --------------------------------------------------------------

static func merken(lv: Level) -> Array:
	var out := []
	var s: Variant = _da.get(lv.get_instance_id())
	if is_instance_valid(s):
		for k in (s as Schleimdose).kleckse:
			if is_instance_valid(k.bild) and not k.grund is RigidBody3D:
				out.push_back([k.bild.global_position, k.bild.global_basis.y.normalized(), k.r])
	elif _wartet.has(lv.get_instance_id()):
		return _wartet[lv.get_instance_id()]
	return out


static func laden(lv: Level, liste: Array) -> void:
	if liste.size():
		_wartet[lv.get_instance_id()] = liste


func _aufstellen(liste: Array) -> void:
	for q: Array in liste:
		var h := tool._ray((q[0] as Vector3) + (q[1] as Vector3) * 0.12, -(q[1] as Vector3), 0.3)
		if h.size():
			klatschen(h.collider, h.position, h.normal, q[2], true)

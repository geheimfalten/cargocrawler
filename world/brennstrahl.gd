class_name Brennstrahl
extends Node3D
## Nur der Effekt eines grossen Brennschneiders, er schneidet selbst nichts. Haengt an einer Duese: Strahl, Spritzer, Qualm, Licht und
## eine gluehende Spur, die mit dem getroffenen Teil mitwandert. Kern und frische Glut brennen sich in die Kamera ein (player/einbrand.gd).
##   var b := Brennstrahl.an(level, duese, Transform3D(...), 2.5)   # +Y der Lage ist die Strahlrichtung
##   b.aus()                                                        # erlischt, die Spur glueht noch aus

const GLUT := 7.0                     ## s bis kalt
const PUNKTE := 180
const SCHRITT := 0.035                ## m zwischen zwei Spurpunkten
const SPRUNG := 0.35                  ## m, darueber beginnt eine neue Spur

var level: Level
var quelle: Node3D
var lage := Transform3D.IDENTITY
var weit := 2.5
var dicke := 0.05
var kraft := 0.0
var treffer := {}                     ## leer: der Strahl trifft nichts
var auslassen: Array[RID] = []        ## Koerper des Schneiders selbst
var _aus := false
var _t := 0.0
var _blatt: MeshInstance3D
var _stoff: ShaderMaterial
var _spritzer: GPUParticles3D
var _qualm: GPUParticles3D
var _licht: OmniLight3D
var _spur: MeshInstance3D
var _netz := ImmediateMesh.new()
var _punkte: Array[Dictionary] = []   ## koerper, ort und normale darin, zeit, neu


static func an(l: Level, q: Node3D, lage_ := Transform3D.IDENTITY, weit_ := 2.5, dicke_ := 0.05) -> Brennstrahl:
	var b := Brennstrahl.new()
	b.level = l
	b.quelle = q
	b.lage = lage_
	b.weit = weit_
	b.dicke = dicke_
	l.add_child(b)
	return b


func aus() -> void:
	_aus = true


func _ready() -> void:
	set_meta("buendel", true) # kein schneidbares Teil
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_blatt = MeshInstance3D.new()
	var z := Stichflamme.zunge()
	_blatt.mesh = z.mesh
	z.free()
	_blatt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stoff = ShaderMaterial.new()
	_stoff.shader = preload("res://world/brennstrahl.gdshader")
	_stoff.set_shader_parameter("rauschen", Stichflamme.rauschen())
	_blatt.material_override = _stoff
	_blatt.custom_aabb = AABB(Vector3(-0.5, -0.1, -0.5), Vector3(1.0, weit + 0.2, 1.0))
	_stoff.set_shader_parameter("dicke", dicke)
	add_child(_blatt)

	_spritzer = Fx.me._make(150, 0.85, Color(1.0, 0.66, 0.3), 0.014, 7.5, 13.0)
	(_spritzer.draw_pass_1 as QuadMesh).size = Vector2(0.011, 0.13) # laengs gezogen
	((_spritzer.draw_pass_1 as QuadMesh).material as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	((_spritzer.draw_pass_1 as QuadMesh).material as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	_spritzer.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	_spritzer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spritzer.visibility_aabb = AABB(Vector3.ONE * -7.0, Vector3.ONE * 14.0)
	var m := _spritzer.process_material as ParticleProcessMaterial
	m.spread = 58.0
	m.damping_min = 1.0
	m.damping_max = 5.0
	_qualm = Fx.me.schwebstaub(40, 0.07, 0.75, Color(0.62, 0.6, 0.58, 0.075), 2.8, 0.45)
	var n := _qualm.process_material as ParticleProcessMaterial
	n.direction = Vector3.UP
	n.spread = 50.0
	n.initial_velocity_min = 0.3
	n.initial_velocity_max = 0.9
	n.damping_min = 0.1
	n.damping_max = 0.3
	for p: GPUParticles3D in [_spritzer, _qualm]:
		p.get_parent().remove_child(p)
		p.one_shot = false
		p.explosiveness = 0.0
		p.emitting = false
		add_child(p)

	_licht = OmniLight3D.new()
	_licht.light_color = Color(1.0, 0.82, 0.62)
	_licht.omni_range = 11.0
	_licht.light_energy = 0.0
	add_child(_licht)

	_spur = MeshInstance3D.new()
	_spur.mesh = _netz
	_spur.top_level = true
	_spur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var g := ShaderMaterial.new()
	g.shader = preload("res://world/glutspur.gdshader")
	_spur.material_override = g
	add_child(_spur)
	_folgen()


func _folgen() -> void:
	global_transform = (quelle.get_global_transform_interpolated() * lage).orthonormalized()


func _physics_process(dt: float) -> void:
	_t += dt
	if not _aus and (not is_instance_valid(quelle) or not quelle.is_inside_tree()):
		aus()
	kraft = move_toward(kraft, 0.0 if _aus else 1.0, dt * (5.0 if _aus else 3.0))
	if _aus:
		treffer = {}
	else:
		var von := (quelle.global_transform * lage).orthonormalized()
		treffer = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von.origin, von.origin + von.basis.y * weit, Player.LAYER_WORLD, auslassen))
		if treffer.size():
			_merken()
	while _punkte.size() and (_t - float(_punkte[0].zeit) > GLUT or _punkte.size() > PUNKTE):
		_punkte.pop_front()
	if _aus and kraft <= 0.0 and _punkte.is_empty():
		queue_free()


func _merken() -> void:
	var k := treffer.collider as Node3D
	var ort := k.global_transform.affine_inverse() * (treffer.position as Vector3)
	var neu := true
	if _punkte.size():
		var q := _punkte[-1]
		if is_instance_valid(q.koerper) and q.koerper == k:
			var d := (q.ort as Vector3).distance_to(ort)
			if d < SCHRITT:
				q.zeit = _t # wer stehen bleibt, heizt nach
				return
			neu = d > SPRUNG
	_punkte.push_back({"koerper": k, "ort": ort, "normale": k.global_basis.inverse() * (treffer.normal as Vector3), "zeit": _t, "neu": neu})


func _process(_dt: float) -> void:
	if not _aus and is_instance_valid(quelle) and quelle.is_inside_tree():
		_folgen()
	var trifft := treffer.size() > 0
	var l := global_position.distance_to(treffer.position) if trifft else weit
	_blatt.visible = kraft > 0.01
	_stoff.set_shader_parameter("laenge", maxf(0.05, l * lerpf(0.4, 1.0, kraft)))
	_stoff.set_shader_parameter("kraft", kraft * randf_range(0.88, 1.08))
	_spritzer.emitting = trifft and kraft > 0.5
	_qualm.emitting = _spritzer.emitting
	if trifft:
		var n: Vector3 = treffer.normal
		var hin := (n + global_basis.y.bounce(n) * 0.4).normalized()
		for p: GPUParticles3D in [_spritzer, _qualm]:
			p.global_transform = Transform3D(MeshKit.basis_y(hin), treffer.position + n * 0.02)
		_licht.global_position = treffer.position + n * 0.3
	else:
		_licht.global_position = global_position + global_basis.y * 0.3
	_licht.light_energy = kraft * (randf_range(4.5, 7.0) if trifft else 1.4)
	_zeichnen()


func _zeichnen() -> void:
	_netz.clear_surfaces()
	_spur.global_transform = Transform3D.IDENTITY
	var stellen: Array[Dictionary] = []
	for q in _punkte:
		if is_instance_valid(q.koerper) and (q.koerper as Node3D).is_inside_tree():
			var t := (q.koerper as Node3D).get_global_transform_interpolated()
			var n := (t.basis * (q.normale as Vector3)).normalized()
			stellen.push_back({"o": t * (q.ort as Vector3) + n * 0.006, "n": n, "h": exp(-3.2 * (_t - float(q.zeit)) / GLUT), "k": q.koerper, "neu": q.neu})
	var offen := false
	for k in range(1, stellen.size()):
		var a := stellen[k - 1]
		var b := stellen[k]
		if b.neu or a.k != b.k or (a.o as Vector3).distance_to(b.o) > SPRUNG:
			continue
		if not offen:
			_netz.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			offen = true
		# Querrichtung je Ecke aus beiden Nachbarn, damit Kurven geschlossen bleiben
		var qa := _quer(stellen, k - 1)
		var qb := _quer(stellen, k)
		for e: Array in [[a, qa, -1.0], [a, qa, 1.0], [b, qb, 1.0], [a, qa, -1.0], [b, qb, 1.0], [b, qb, -1.0]]:
			_netz.surface_set_color(Color(e[0].h, 0, 0))
			_netz.surface_set_uv(Vector2(e[2], 0))
			_netz.surface_add_vertex(e[0].o + e[1] * e[2] * dicke * 1.5)
	if offen:
		_netz.surface_end()


func _quer(s: Array[Dictionary], k: int) -> Vector3:
	var v: Dictionary = s[k - 1] if k > 0 and not s[k].neu and s[k - 1].k == s[k].k else s[k]
	var w: Dictionary = s[k + 1] if k + 1 < s.size() and not s[k + 1].neu and s[k + 1].k == s[k].k else s[k]
	return ((w.o as Vector3) - (v.o as Vector3)).cross(s[k].n).normalized()

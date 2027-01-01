class_name Fx
extends Node3D
## Funken und Staubwoelkchen aus einem kleinen Vorrat.

static var me: Fx
var _sparks: Array[GPUParticles3D] = []
var _dust: Array[GPUParticles3D] = []
var _i := 0
var _k := 0


func _ready() -> void:
	me = self
	for k in 8:
		_sparks.push_back(_make(26, 0.75, Color(1.0, 0.62, 0.25), 0.016, 3.2, 7.0))
	for k in 6:
		_dust.push_back(belichtet(_make(12, 0.9, Color(0.55, 0.55, 0.52), 0.02, 0.6, 1.0), 0.12))


func _make(n: int, life: float, c: Color, s: float, v: float, energy: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = n
	p.lifetime = life
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 0.93
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3.ONE * -4, Vector3.ONE * 8)
	var m := ParticleProcessMaterial.new()
	m.gravity = Vector3.ZERO
	m.direction = Vector3.UP
	m.spread = 62.0
	m.initial_velocity_min = v * 0.25
	m.initial_velocity_max = v
	m.damping_min = 0.6
	m.damping_max = 2.4
	m.scale_min = 0.4
	m.scale_max = 1.2
	var g := Gradient.new()
	g.set_color(0, Color(c.r * energy, c.g * energy, c.b * energy))
	g.set_color(1, Color(c.r, c.g * 0.4, 0.0, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	gt.use_hdr = true
	m.color_ramp = gt
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(s, s)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.vertex_color_use_as_albedo = true
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = qm
	p.draw_pass_1 = q
	add_child(p)
	return p


## Statt selbst zu leuchten nehmen die Teilchen das Licht von Fackel, Helmlampe und Flammen an. eigen: Rest im Dunkeln
static func belichtet(p: GPUParticles3D, eigen := 0.05, streu := 1.0) -> GPUParticles3D:
	var s := ShaderMaterial.new()
	s.shader = preload("res://kit/schwebstoff.gdshader")
	s.set_shader_parameter("eigen", eigen)
	s.set_shader_parameter("streu", streu)
	(p.draw_pass_1 as QuadMesh).material = s
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gt := (p.process_material as ParticleProcessMaterial).color_ramp as GradientTexture1D
	if gt:
		var c := gt.gradient.get_color(0)
		gt.gradient.set_color(1, Color(c.r, c.g, c.b, 0.0))
	return p


## Schwebeteilchen rund um eine Lichtquelle: blenden ein und aus, bleiben in der Luft stehen
func schwebstaub(n: int, weit: float, s: float, c: Color, leben: float, streu := 1.0) -> GPUParticles3D:
	var p := belichtet(_make(n, leben, c, s, 0.06, 1.0), 0.0, streu)
	p.one_shot = false
	p.explosiveness = 0.0
	p.visibility_aabb = AABB(Vector3.ONE * -weit * 2.0, Vector3.ONE * weit * 4.0)
	var m := p.process_material as ParticleProcessMaterial
	m.spread = 180.0
	m.damping_min = 0.0
	m.damping_max = 0.0
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = weit
	var g := (m.color_ramp as GradientTexture1D).gradient
	g.set_color(0, Color(c, 0.0))
	g.add_point(0.25, c)
	g.add_point(0.7, c)
	return p


func _fire(l: Array[GPUParticles3D], k: int, at: Vector3, dir: Vector3) -> void:
	var p := l[k % l.size()]
	p.global_transform = Transform3D(MeshKit.basis_y(dir if dir.length() > 0.01 else Vector3.UP), at)
	p.restart()


static func sparks(at: Vector3, dir := Vector3.UP) -> void:
	if me:
		me._i += 1
		me._fire(me._sparks, me._i, at, dir)


static func dust(at: Vector3, dir := Vector3.UP) -> void:
	if me:
		me._k += 1
		me._fire(me._dust, me._k, at, dir)

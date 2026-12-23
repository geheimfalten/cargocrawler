class_name PlayerView
extends Node3D
## Zeichnet den Marder: zwei Koerper, Taille, Kopf, vier IK-Glieder, Schwanz, Duesenflammen.

var p: Player
var look_at_point := Vector3.ZERO
var _m := {}
var _tail: MeshInstance3D
var _tail_mat: ShaderMaterial
var _seg: Array = []
var _flames: Array[MeshInstance3D] = []
var _head_b := Basis.IDENTITY
var _ear_v := Vector2.ZERO
var _ear := Vector2.ZERO
var _head_last := Basis.IDENTITY
var _blink := 2.0
var _spread: Array[float] = [0.0, 0.0, 0.0, 0.0]
var skin: ShaderMaterial
var lamp: SpotLight3D
var beam: MeshInstance3D
var beam_light: OmniLight3D


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var parts := Figure.parts()
	skin = Look.skin()
	for key: String in ["chest", "waist", "pelvis", "neck", "head", "ear_l", "ear_r"]:
		_m[key] = _mi(parts[key], skin)
	for s in 2:
		_m["lid%d" % s] = _mi(parts["lid"], skin)
	for k in 4:
		var f := k < 2
		var r := k % 2 == 1
		_seg.push_back([
			_mi(parts["arm" if f else "thigh"], skin),
			_mi(parts[("forearm_tool" if r else "forearm") if f else "shin"], skin),
			_mi(parts[("hand_" if f else "foot_") + ("r" if r else "l")], skin)])
	_tail_mat = ShaderMaterial.new()
	var ts := Shader.new()
	ts.code = Look.faded((load("res://player/tail.gdshader") as Shader).code)
	_tail_mat.shader = ts
	_tail = _mi(Figure.tail_tube(), _tail_mat)
	var fm := Look.glow(Color("8fd8ff"), 2.2, 0.55)
	for k in 6:
		var f := _mi(parts["flame"], fm)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_flames.push_back(f)
	lamp = SpotLight3D.new()
	lamp.light_color = Color(0.92, 0.96, 1.0)
	lamp.light_energy = 3.2
	lamp.spot_range = 15.0
	lamp.spot_angle = 36.0
	lamp.spot_angle_attenuation = 1.2
	lamp.shadow_enabled = true
	lamp.shadow_bias = 0.08
	lamp.shadow_normal_bias = 2.0
	add_child(lamp)
	var bm := CylinderMesh.new()
	bm.top_radius = 0.011
	bm.bottom_radius = 0.006
	bm.height = 1.0
	bm.radial_segments = 8
	bm.rings = 1
	beam = _mi(bm, Look.glow(Color("7ff5ea"), 5.0))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_light = OmniLight3D.new()
	beam_light.light_color = Color("7ff5ea")
	beam_light.omni_range = 3.5
	add_child(beam_light)
	_head_b = p.chest.global_basis


func _mi(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	add_child(m)
	return m


func _process(dt: float) -> void:
	var f := Engine.get_physics_interpolation_fraction()
	var c := p.chest.get_global_transform_interpolated()
	var h := p.pelvis.get_global_transform_interpolated()
	_m.chest.global_transform = c
	_m.pelvis.global_transform = h
	# Taille und Hals aus den Nachbarn mitteln
	var a := c * Vector3(0, 0, 0.17)
	var b := h * Vector3(0, 0, -0.14)
	c = c.orthonormalized()
	h = h.orthonormalized()
	var wb := c.basis.slerp(h.basis, 0.5).orthonormalized()
	_m.waist.global_transform = Transform3D(Basis.looking_at((a - b).normalized(), wb.y) if a.distance_to(b) > 0.02 else wb, (a + b) * 0.5)
	_head(dt, c)
	for k in 4:
		_limb(k, f)
	_draw_tail(f, h)
	# Kamera sehr nah: Figur durchscheinend, damit man noch etwas sieht
	var near := get_viewport().get_camera_3d().global_position.distance_to(c.origin.lerp(h.origin, 0.4))
	var fade := 0.72 * smoothstep(1.35, 0.7, near)
	skin.set_shader_parameter("fade", fade)
	_tail_mat.set_shader_parameter("fade", clampf(fade * 1.25, 0.0, 0.85))
	_jets(c, dt)
	var on := p.cutting and p.tension > 0.4
	beam.visible = on
	beam_light.visible = on
	if on:
		var d := p.beam_to - p.beam_from
		if d.length() > 0.05:
			var flick := randf_range(0.8, 1.25)
			beam.global_transform = Transform3D(MeshKit.basis_y(d) * Basis.from_scale(Vector3(flick, d.length(), flick)), p.beam_from + d * 0.5)
		beam_light.global_position = p.beam_to - d.normalized() * (0.6 if p.beam_hit else 0.1)
		beam_light.light_energy = randf_range(1.4, 2.4)


func _head(dt: float, c: Transform3D) -> void:
	var root := c * Vector3(0, 0.035, -0.235)
	var dir := (look_at_point - root).normalized()
	var fwd := -c.basis.z
	if dir.dot(fwd) < 0.1:
		dir = (dir + fwd * (0.45 - dir.dot(fwd))).normalized()
	var want := Basis.looking_at(dir, c.basis.y.lerp(p.view.y, 0.35 if c.basis.y.dot(p.view.y) > 0.0 else 0.0))
	var stiff := lerpf(1.5, 11.0, p.tension)
	_head_b = _head_b.orthonormalized().slerp(want.orthonormalized(), 1.0 - exp(-stiff * dt))
	var mid := c.basis.slerp(_head_b, 0.5).orthonormalized()
	_m.neck.global_transform = Transform3D(mid, root - mid.z * 0.035)
	var hx := Transform3D(_head_b, root - mid.z * 0.09 - _head_b.z * 0.05 + mid.y * 0.02)
	_m.head.global_transform = hx
	# Ohren schleppen nach, bei Schreck angelegt
	var dq := (_head_b * _head_last.inverse()).get_euler() / maxf(dt, 0.001)
	_head_last = _head_b
	var tgt := Vector2(clampf(-dq.x * 0.05, -0.5, 0.5) + (1.0 - p.tension) * 0.9 + clampf(p.vel.length() * 0.04, 0.0, 0.35), clampf(dq.y * 0.04, -0.4, 0.4))
	_ear_v += ((tgt - _ear) * 190.0 - _ear_v * 15.0) * minf(dt, 0.033)
	_ear += _ear_v * minf(dt, 0.033)
	for s: float in [-1.0, 1.0]:
		var e: MeshInstance3D = _m.ear_l if s < 0.0 else _m.ear_r
		e.global_transform = hx * Transform3D(Basis.from_euler(Vector3(_ear.x, _ear.y, -s * 0.42)), Vector3(s * 0.063, 0.068, 0.012))
	_blink -= dt
	if _blink < -0.13:
		_blink = randf_range(1.4, 5.0)
	var shut := 1.0 if _blink < 0.0 or p.tension < 0.25 else 0.0
	for s in 2:
		var sd := -1.0 if s == 0 else 1.0
		var lid: MeshInstance3D = _m["lid%d" % s]
		lid.global_transform = hx * Transform3D(Basis.from_euler(Vector3(0, -sd * 0.42, 0)), Vector3(sd * (0.054 - 0.008 * (1.0 - shut)), 0.026 + 0.008 * (1.0 - shut), -0.109 + 0.03 * (1.0 - shut)))
	lamp.global_transform = Transform3D(_head_b, hx.origin + _head_b.y * 0.1 - _head_b.z * 0.12)


func _limb(k: int, f: float) -> void:
	var l := p.limbs[k]
	var bx := (p.chest if l.front else p.pelvis).get_global_transform_interpolated()
	var s := bx * l.anchor
	var ft := l.foot_prev.lerp(l.foot, f)
	if l.state == Player.PLANT:
		ft = l.foot
	var paw := 0.045
	var up := l.normal.normalized() if l.state != Player.FREE else bx.basis.y
	var ankle := ft + (up * paw if l.state == Player.PLANT or l.state == Player.SWING else Vector3.ZERO)
	var d := ankle - s
	var len_ := clampf(d.length(), 0.08, (l.l1 + l.l2) * 0.998)
	d = d.normalized()
	# Ellenbogen nach hinten aussen, Knie nach vorn aussen
	var pole := bx.basis * (Vector3(l.side * 0.55, 0.25, 0.8) if l.front else Vector3(l.side * 0.6, 0.15, -0.8))
	pole = (pole - d * pole.dot(d))
	pole = pole.normalized() if pole.length() > 0.02 else bx.basis.x * l.side
	var ca := clampf((l.l1 * l.l1 + len_ * len_ - l.l2 * l.l2) / (2.0 * l.l1 * len_), -1.0, 1.0)
	var elbow := s + d * (ca * l.l1) + pole * (sqrt(1.0 - ca * ca) * l.l1)
	var end := s + d * len_
	var parts: Array = _seg[k]
	parts[0].global_transform = Transform3D(_down(elbow - s, pole), s)
	parts[1].global_transform = Transform3D(_down(end - elbow, pole), elbow)
	# Pfote: mit Halt liegt sie flach auf, sonst haengt sie locker in Verlaengerung
	var lo := (end - elbow).normalized()
	var fwd: Vector3
	if l.state == Player.FREE:
		fwd = (lo - bx.basis.z * 0.25).normalized()
		up = bx.basis.y if absf(fwd.dot(bx.basis.y)) < 0.95 else -bx.basis.z
	else:
		fwd = -bx.basis.z + lo * 0.3
		fwd -= up * fwd.dot(up)
		if fwd.length() < 0.1:
			fwd = lo - up * lo.dot(up) + bx.basis.x * 0.01
	var want := Basis.looking_at(fwd.normalized(), up)
	var pw: MeshInstance3D = parts[2]
	var now := pw.global_basis.orthonormalized() if pw.has_meta("ok") else want
	pw.set_meta("ok", true)
	pw.global_transform = Transform3D(now.slerp(want, 0.35), end)


## Basis, deren -Y entlang d zeigt; Z zeigt zum Polvektor hin.
func _down(d: Vector3, pole: Vector3) -> Basis:
	var y := -d.normalized()
	var z := (pole - y * pole.dot(y))
	z = z.normalized() if z.length() > 0.001 else MeshKit.basis_y(y).z
	return Basis(y.cross(z), y, z)


func _draw_tail(f: float, h: Transform3D) -> void:
	var off := h * Vector3(0, 0.045, 0.17) - p.tail_draw[0].lerp(p.tail[0], f)
	var pts := PackedVector3Array()
	for k in p.tail.size():
		pts.push_back(p.tail_draw[k].lerp(p.tail[k], f) + off)
	_tail_mat.set_shader_parameter("pts", pts)
	_tail_mat.set_shader_parameter("up_ref", h.basis.y)
	_tail.custom_aabb = AABB(h.origin - Vector3.ONE * 1.4, Vector3.ONE * 2.8)


func _jets(c: Transform3D, _dt: float) -> void:
	var a := c.basis.inverse() * p.jet_a
	var push := a.length() / 4.8
	# hinten zwei Hauptduesen, seitlich und oben/unten kleine Steuerduesen
	var pos := [Vector3(-0.092, 0.178, 0.17), Vector3(0.092, 0.178, 0.17), Vector3(-0.135, 0.178, 0), Vector3(0.135, 0.178, 0), Vector3(0, 0.222, 0.06), Vector3(0, 0.16, -0.16)]
	var dir := [Vector3.BACK, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.FORWARD]
	for k in 6:
		var amt := clampf(-a.dot(dir[k]) / 3.0, 0.0, 1.3) if push > 0.05 else 0.0
		var fl := _flames[k]
		fl.visible = amt > 0.06
		if fl.visible:
			var len_ := (0.3 if k < 2 else 0.17) * amt * randf_range(0.75, 1.15)
			var w := (0.05 if k < 2 else 0.028)
			var b := Basis.looking_at(-dir[k], Vector3.UP if absf(dir[k].y) < 0.9 else Vector3.RIGHT)
			fl.global_transform = c * Transform3D(b * Basis.from_scale(Vector3(w, w, len_)), pos[k])

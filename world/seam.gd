class_name Seam
extends MultiMeshInstance3D
## Gluehende Schnittspur auf der Oberflaeche: ein Ringpuffer kurzer Streifen, die abkuehlen und verblassen.

const N := 700
var _at := 0
var _on: Array = []       ## [Koerper, lokale Lage] fuer Spuren auf beweglichen Teilen
var _last := [Vector3.INF, Vector3.INF] ## Spur vorn, Spur hinten
var _body := [null, null]
var level: Level


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var b := BoxMesh.new()
	b.size = Vector3.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = b
	multimesh.instance_count = N
	for k in N:
		multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -900, 0)))
	_on.resize(N)
	var m := ShaderMaterial.new()
	m.shader = load("res://world/seam.gdshader")
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)


func lift() -> void:
	_last = [Vector3.INF, Vector3.INF]


## seite 1: Austritt auf der Rueckseite
func trace(p: Vector3, n: Vector3, body: Object, seite := 0) -> void:
	if body is StaticBody3D: # aufgesetzte Felder und Wellblech stehen vor oder hinter der Wandebene
		for w in level.walls:
			if w.body == body:
				var q := w.inv * p
				if absf(q.z) < 0.03:
					p += w.xf.basis.z * w.height(Vector2(q.x, q.y))
					n = w.xf.basis.z
					break
	var davor: Vector3 = _last[seite]
	if davor != Vector3.INF and body == _body[seite] and davor.distance_to(p) < 0.6:
		var d := p - davor
		var l := d.length()
		if l < 0.01:
			return
		var x := d / l
		var z := (n - x * n.dot(x)).normalized()
		var xf := Transform3D(Basis(x * (l + 0.008), z.cross(x) * 0.016, z * 0.008), (p + davor) * 0.5)
		multimesh.set_instance_transform(_at, xf)
		multimesh.set_instance_custom_data(_at, Color(Time.get_ticks_msec() / 1000.0, 0, 0, 0))
		_on[_at] = [body, (body as Node3D).global_transform.affine_inverse() * xf] if body is Loot else null
		_at = (_at + 1) % N
	_last[seite] = p
	_body[seite] = body


func _process(_dt: float) -> void:
	for k in N:
		if _on[k] == null:
			continue
		if not is_instance_valid(_on[k][0]):
			_on[k] = null
			multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -900, 0)))
		elif not (_on[k][0] as Loot).sleeping:
			multimesh.set_instance_transform(k, (_on[k][0] as Node3D).get_global_transform_interpolated() * (_on[k][1] as Transform3D))


## Nach dem Auftrennen glueht die Schnittflaeche selbst, die Spur darauf verschwindet.
func clear_on(body: Object) -> void:
	for k in N:
		if _on[k] != null and _on[k][0] == body:
			_on[k] = null
			multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -900, 0)))

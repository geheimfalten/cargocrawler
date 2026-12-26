extends Seam
## Gluehspur, die auch an bewegten Ruempfen haengen bleibt.


func trace(p: Vector3, n: Vector3, body: Object, seite := 0) -> void:
	var k := _at
	super(p, n, body, seite)
	if _at != k and body is AnimatableBody3D:
		_on[k] = [body, (body as Node3D).global_transform.affine_inverse() * multimesh.get_instance_transform(k)]


func _process(_dt: float) -> void:
	for k in N:
		if _on[k] == null:
			continue
		if not is_instance_valid(_on[k][0]):
			_on[k] = null
			multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -900, 0)))
		else:
			multimesh.set_instance_transform(k, (_on[k][0] as Node3D).get_global_transform_interpolated() * (_on[k][1] as Transform3D))

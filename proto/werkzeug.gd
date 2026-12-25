extends CutTool
## Schnittformen haengen auch an bewegten Ruempfen.

var _rumpf: Node3D = null


func _find(o: Vector3, view: Basis) -> void:
	if not _has:
		var h := _ray(o + view.z * -0.4, -view.z, 7.0)
		_rumpf = null
		if not h.is_empty() and h.collider is AnimatableBody3D:
			_rumpf = (h.collider as Node3D).get_parent().get_parent()
	super(o, view)


func _base() -> Transform3D:
	if _on:
		return _on.global_transform
	return _rumpf.global_transform if _rumpf else Transform3D.IDENTITY


## Das Werkzeug rechnet festes Material beim Abfahren in Weltkoordinaten um. Am Rumpf bleibt die Form in Rumpfkoordinaten.
func _run() -> void:
	if _on == null and _rumpf:
		_lage = Transform3D.IDENTITY
	super()


## Das Anlegen rechnet in der Welt, danach gehoert die Ebene wieder dem Rumpf.
func _anlegen(o: Vector3, view: Basis) -> void:
	if _rumpf == null:
		super(o, view)
		return
	var r := _rumpf
	_f = _base() * _f
	_rumpf = null
	super(o, view)
	_rumpf = r
	_f = _base().affine_inverse() * _f

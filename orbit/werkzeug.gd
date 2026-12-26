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


## Vor dem Abfahren: Schollen des Mondbodens unter der Form zusammenfuegen.
func _release() -> void:
	if _has and _rumpf and _on == null and _rumpf.mond.size():
		var x := _base() * _f
		var eye := _eye()
		var da := {}
		for v in _dense(outline(), 0.2):
			var at := x * Vector3(v.x, v.y, 0)
			var von := _start(eye, at)
			var h := _ray(von, (at - von).normalized(), von.distance_to(at) + maxf(1.0, p.beam_depth))
			if not h.is_empty() and (h.collider as Node).has_meta("scholle"):
				da[h.collider] = true
		if da.size() > 1:
			_rumpf.verschmelzen(da.keys())
	super()

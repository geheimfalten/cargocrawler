extends CutTool
## Schnittformen haengen auch an bewegten Ruempfen.

var _rumpf: Node3D = null


func _anker(ziel: Object) -> void:
	_rumpf = (ziel as Node3D).get_parent().get_parent() if ziel is AnimatableBody3D else null


func _base() -> Transform3D:
	if is_instance_valid(_on):
		return super()
	return _rumpf.global_transform if is_instance_valid(_rumpf) else Transform3D.IDENTITY


## Vor dem Abfahren: Schollen des Mondbodens, die der Strahl beruehrt, zusammenfuegen.
func _release() -> void:
	var k := _schnittkoerper()
	if k.size() and is_instance_valid(_rumpf) and _on == null and _rumpf.mond.size():
		var da := {}
		for v in _dense(outline(), 0.2):
			var von := _punkt(k, v, k.z0)
			var ende := _punkt(k, v, k.z1)
			var h := _ray(von, (ende - von).normalized(), von.distance_to(ende))
			if not h.is_empty() and (h.collider as Node).has_meta("scholle"):
				da[h.collider] = true
		if da.size() > 1:
			_rumpf.verschmelzen(da.keys())
	super()

extends "res://orbit/rumpf.gd"
## Ein betretbares Schiff in voller Groesse, solange man noch nicht bei ihm ist: ein einziges Netz aus tools/huellen.gd, ohne
## Raeume und ohne Kollision. Kommt der Marder heran, baut orbit.gd an derselben Stelle das echte Schiff auf.

const System := preload("res://orbit/system.gd")
var name_ := ""                ## Ort aus main.gd ORTE


func laden() -> void:
	halb = bahn.halb
	nah = false
	teile_da.visible = false
	fern.visible = true
	var netz := System.huelle(name_)
	if netz:
		var m := MeshInstance3D.new()
		m.mesh = netz
		m.position = -(preload("res://orbit/anselm.gd").MITTE if name_ == "wrack" else System.masse(name_).mitte as Vector3)
		var stoffe: Array = netz.get_meta("stoffe")
		for k in stoffe.size():
			m.set_surface_override_material(k, _stoff(stoffe[k]))
		fern.add_child(m)


static var _stoffe := {}


static func _stoff(q: Dictionary) -> Material:
	var key := var_to_str(q)
	if not _stoffe.has(key):
		if q.has("farbe"):
			var g := StandardMaterial3D.new()
			g.albedo_color = q.farbe
			g.emission_enabled = q.licht != Color.BLACK
			g.emission = q.licht
			g.emission_energy_multiplier = q.kraft
			_stoffe[key] = g
		else:
			var s := Look.surface().duplicate() as ShaderMaterial
			for u: String in q:
				s.set_shader_parameter(u, q[u])
			_stoffe[key] = s
	return _stoffe[key]


func fahren(_dt: float, _abstand: float) -> void:
	v = bahn.szene_v
	w = bahn.szene_dw
	global_transform = bahn.szene


func treffer(stufe: int, staerke: float, ort: Vector3, _aus: Vector3) -> void:
	stoss.emit(stufe, staerke, ort)


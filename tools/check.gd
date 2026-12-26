extends SceneTree
const Verbund := preload("res://kit/verbund.gd")
## Prueft Modelldateien ohne Fenster:
##   godot --headless --path . -s tools/check.gd -- models/datei.gd [id ...]
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var s: GDScript = load("res://" + args[0])
	if s == null or not s.can_instantiate():
		print("FEHLER: Skript laedt nicht")
		quit(1)
		return
	var ids: PackedStringArray = s.ids() if args.size() < 2 else args.slice(1)
	var bad := 0
	for id in ids:
		var kit: MeshKit = s.build(id)
		if kit == null or kit.tri_count() == 0:
			print("FEHLER leer: ", id)
			bad += 1
			continue
		var b := kit.aabb()
		var nan := not (b.size.is_finite() and b.position.is_finite())
		if nan or not kit._stack.is_empty():
			bad += 1
		var fest: Array = await Verbund.schliessen(kit.commit().surface_get_arrays(0))
		for t: String in fest[1]:
			print("FEHLER %s %s" % [id, t])
			bad += 1
		if fest[2] > 0:
			print("Hinweis %s: %d Teile schweben knapp, beim Backen werden sie herangerueckt" % [id, fest[2]])
		print("%s  %d Dreiecke  %.3f x %.3f x %.3f m  Mitte %.3f %.3f %.3f%s%s" % [id, kit.tri_count(), b.size.x, b.size.y, b.size.z, b.get_center().x, b.get_center().y, b.get_center().z, "  FEHLER NaN" if nan else "", "" if kit._stack.is_empty() else "  FEHLER push ohne pop"])
	print("FERTIG: %d Modelle, %d Fehler" % [ids.size(), bad])
	quit(1 if bad else 0)

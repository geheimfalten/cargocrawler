extends SceneTree
## Masse der Modelle fuer Schiffe von jenseits (jr_, jb_): Mitte und Groesse nach .tmp/jenseits/masse.json, dazu die Bildschirme
func _initialize() -> void:
	var out := {}
	for f in ["jenseits_rechner", "jenseits_bruch"]:
		var s: GDScript = load("res://models/%s.gd" % f)
		for id: String in s.ids():
			var k: MeshKit = s.build(id)
			var b := k.aabb()
			out[id] = [[b.get_center().x, b.get_center().y, b.get_center().z], [b.size.x, b.size.y, b.size.z]]
			print("%-16s %5d Dreiecke  von %s bis %s%s" % [id, k.tri_count(), b.position.snapped(Vector3.ONE * 0.01), b.end.snapped(Vector3.ONE * 0.01), "  Schirm " + str(s.schirm(id)) if f == "jenseits_rechner" else ""])
	FileAccess.open("res://.tmp/jenseits/masse.json", FileAccess.WRITE).store_string(JSON.stringify(out))
	quit()

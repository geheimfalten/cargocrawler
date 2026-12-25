extends SceneTree
## Welche Modelle trifft der Schneidstrahl nicht genau? Listet Gruende, Ergebnis steht in KOLLISION.md.
##   godot --headless --path . -s tools/strahlformen.gd
func _initialize() -> void:
	var gross := []
	var offen := []
	var ohne := []
	var zahl := 0
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if not f.ends_with(".res") or f.contains("_form"): continue
		zahl += 1
		var id := f.trim_suffix(".res")
		var m: Mesh = load("res://assets/meshes/" + f)
		var v := m.get_faces()
		if v.size() / 3 > Strahlform.MEISTE: gross.push_back("%s %d" % [id, v.size() / 3])
		if not ResourceLoader.exists("res://assets/meshes/%s_form.res" % id) and not ResourceLoader.exists("res://assets/meshes/%s_form_0.res" % id): ohne.push_back(id)
		var kanten := {}
		for i in range(0, v.size(), 3):
			var k: Array[Vector3i] = []
			for e in 3: k.push_back(Vector3i((v[i + e] * 5000.0).round()))
			if k[0] == k[1] or k[1] == k[2] or k[0] == k[2]: continue
			for e in 3:
				var a := k[e]
				var b := k[(e + 1) % 3]
				var s := [a, b] if a < b else [b, a]
				kanten[s] = kanten.get(s, 0) + (1 if a < b else -1)
		var rand := 0
		for s: Array in kanten: if kanten[s] != 0: rand += 1
		if rand > kanten.size() * 0.02: offen.push_back("%s %d%%" % [id, roundi(100.0 * rand / kanten.size())])
	print("MODELLE ", zahl)
	print("GROSS ", ", ".join(gross))
	print("OHNE ", ", ".join(ohne))
	print("OFFEN ", offen.size(), " ", ", ".join(offen))
	quit()

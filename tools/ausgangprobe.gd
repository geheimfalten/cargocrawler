extends SceneTree
## Wegfliegen fuehrt in den Orbit, F4 tut nichts mehr. godot --headless --fixed-fps 60 --path . -s tools/ausgangprobe.gd
const Main := preload("res://main.gd")
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func warte(n: int) -> void:
	for f in n:
		await physics_frame


func _los() -> void:
	for ort: String in ["tanker", "kontor", "eigner"]:
		Main.ort = ort
		change_scene_to_file("res://main.tscn")
		await warte(60)
		var m := current_scene
		var e := InputEventKey.new()
		e.keycode = KEY_F4
		e.pressed = true
		m._unhandled_input(e)
		await warte(20)
		ok("%s: F4 bleibt ohne Wirkung, am Start ist man an Bord" % ort, current_scene == m and Main.ort == ort)
		m.hud.credits = 123
		var a: Node = m.get_children().filter(func(n: Node) -> bool: return n.get_script() == preload("res://orbit/ausgang.gd"))[0]
		var b: AABB = a._box
		m.p.teleport(b.get_center() + Vector3(0, b.size.y * 0.5 + 20.0, 0), Basis.IDENTITY, Vector3.ZERO)
		await warte(25)
		ok("%s: 20 m daneben ist man noch da" % ort, is_instance_valid(m) and current_scene == m)
		m.p.teleport(b.get_center() + Vector3(0, b.size.y * 0.5 + 34.0, 0), Basis.IDENTITY, Vector3.ZERO)
		for f in 300:
			await physics_frame
			if current_scene and current_scene != m:
				break
		await warte(30)
		ok("%s: 34 m daneben ist man im Orbit, Geld kommt mit" % ort, current_scene != null and current_scene.scene_file_path == "res://orbit/orbit.tscn" and current_scene.hud.credits == 123)
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))

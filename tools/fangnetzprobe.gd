extends SceneTree
## Fangnetz: Teile im Netz bleiben, Hereinfliegendes wird gefangen, zerschnittenes Netz gibt frei.
##   godot --headless --fixed-fps 60 --path . -s tools/fangnetzprobe.gd -- ort=werftschiff
var m: Node
var L: Level


func _s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func _teil(p: Vector3, v := Vector3.ZERO) -> Loot:
	var l := Loot.make("ut_ladungsrohr", "Rohr", 1.0, 10)
	l.is_module = true
	l.position = p
	L.add_child(l)
	l.gravity_scale = 0.0
	l.linear_velocity = v
	return l


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await _s(1.0)
	L = m.level
	var net := Loot.make("ut_fangnetz_voll", "Fangnetz", 8.0, 120)
	net.is_module = true
	net.position = L.start + Vector3(0, 300, 0)
	L.add_child(net)
	net.freeze = true
	await _s(0.3)
	var f := Fangnetz.anlegen(L, net, Vector3.ZERO, Vector3(1.1, 0.7, 0.6))
	var mitte := net.global_position
	var drin := [_teil(mitte + Vector3(0.3, 0.1, 0.0)), _teil(mitte + Vector3(-0.5, -0.2, 0.1), Vector3(0.6, 0.3, 0.0)), _teil(mitte + Vector3(0.0, 0.3, -0.2), Vector3(0.0, 0.0, 2.0))]
	var fremd := _teil(mitte + Vector3(0.0, 0.0, -3.0), Vector3(0.0, 0.0, 2.5))
	for k in 6:
		await _s(1.0)
		print("  t=%d %s | %s | fremd %s  drin-liste %d" % [k + 1, f._lokal(drin[0]).snapped(Vector3.ONE * 0.01), f._lokal(drin[2]).snapped(Vector3.ONE * 0.01), f._lokal(fremd).snapped(Vector3.ONE * 0.01), f._drin.size()])
	var bleiben := 0
	for l in drin:
		if f._lokal(l).abs().x < 1.1 and f._lokal(l).abs().y < 0.7 and f._lokal(l).abs().z < 0.6:
			bleiben += 1
	print("Netz ganz %s: %d von 3 Teilen noch im Beutel, hereingeflogenes Teil: lokal %s (Tempo %.2f)" % [f.ganz(), bleiben, f._lokal(fremd).snapped(Vector3.ONE * 0.01), fremd.linear_velocity.length()])
	# Netz zerschneiden: Anteil sinkt, danach fliegen die Teile weg
	net.freeze = false
	net.share = 0.4
	await _s(0.3)
	for l in drin:
		l.linear_velocity = Vector3(1.5, 0.0, 0.0)
	await _s(3.0)
	var raus := 0
	for l in drin:
		if f._lokal(l).x > 1.1:
			raus += 1
	print("Netz zerschnitten (ganz %s): %d von 3 Teilen draussen" % [f.ganz(), raus])
	quit()

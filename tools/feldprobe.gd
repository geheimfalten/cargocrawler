extends SceneTree
## Greiffeld: laeuft die Figur in der Luft? Start in HOEHE m ueber dem Boden, 1 s stehen, 3 s laufen, 1,5 s loslassen, dann mit 6 m/s zum Boden.
##   godot --headless --fixed-fps 60 --path . -s tools/feldprobe.gd -- jung [ohnefeld]
var p: Player


func _initialize() -> void:
	var b := StaticBody3D.new()
	var sh := CollisionShape3D.new()
	sh.shape = BoxShape3D.new()
	sh.shape.size = Vector3(200, 0.2, 200)
	b.add_child(sh)
	b.position.y = -0.1
	root.add_child(b)
	p = Player.new()
	root.add_child(p)
	await physics_frame
	for hoch: float in [0.4, 0.7, 0.9, 1.1, 1.5]:
		p.teleport(Vector3(0, hoch, 0), Basis.IDENTITY)
		p.move = Vector3.ZERO
		await _warte(60)
		var h0 := p.com.y
		p.move = Vector3(0, 0, -1)
		var n := 0
		var luft := 0
		var bis := 0.0
		for k in 180:
			await physics_frame
			n += p.planted()
			for l in p.limbs:
				luft += int(l.state == Player.PLANT and l.luft > 0.0)
			if bis == 0.0 and p.vel.length() > 0.8 * p.goal.length():
				bis = k / 60.0
		var h1 := p.com.y
		var v := p.vel.length()
		p.move = Vector3.ZERO
		await _warte(90)
		print("%.1f m: steht auf %.2f, laeuft auf %.2f mit %.1f m/s (80 %% nach %.2f s), Pfoten im Mittel %.1f, davon Luft %.1f, danach %.2f m und %.2f m/s" % [hoch, h0, h1, v, bis, n / 180.0, luft / 180.0, p.com.y, p.vel.length()])
	p.stats.max_hit = 0.0
	p.stats.hard_hits = 0
	p.teleport(Vector3(0, 6, 0), Basis.IDENTITY, Vector3(0, -6, 0))
	await _warte(150)
	print("Fall mit 6 m/s: haerteste Aenderung %.2f m/s je Tick, harte Stoesse %d, Ende %.2f m" % [p.stats.max_hit, p.stats.hard_hits, p.com.y])
	quit()


func _warte(n: int) -> void:
	for k in n:
		await physics_frame

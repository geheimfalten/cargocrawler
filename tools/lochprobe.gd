extends SceneTree
## Durch welche Oeffnung kommt welche Figur? Ohne Fenster:
##   godot --headless --fixed-fps 60 --path . -s tools/lochprobe.gd -- jung
## Loch: quadratische Oeffnung in einer Wand. Rohr: zwei Meter Schacht. Knick: Schacht mit rechtem Winkel. Sog: so starker
## Gegenzug, gegen den sie an einer Wand noch vorankommt. Druck: Kiste mit dieser Masse, die sie aus dem Weg schiebt.
var p: Player
var welt: Node3D


func wand(c: Vector3, s: Vector3) -> void:
	if s.x <= 0.0 or s.y <= 0.0 or s.z <= 0.0:
		return
	var b := StaticBody3D.new()
	var sh := CollisionShape3D.new()
	sh.shape = BoxShape3D.new()
	sh.shape.size = s
	b.add_child(sh)
	b.position = c
	welt.add_child(b)


func rohr(s: float, z0: float, z1: float) -> void:
	var l := z0 - z1
	var z := (z0 + z1) * 0.5
	for q: float in [-1.0, 1.0]:
		wand(Vector3(q * (s * 0.5 + 2.0), 0, z), Vector3(4, 8, l))
		wand(Vector3(0, q * (s * 0.5 + 2.0), z), Vector3(s, 4, l))


func neu() -> void:
	if welt:
		welt.free()
	welt = Node3D.new()
	root.add_child(welt)
	p = Player.new()
	welt.add_child(p)
	p.view = Basis.IDENTITY


func lauf(ziel: Callable, sek: float, blick := Callable()) -> bool:
	for k in int(sek * 60.0):
		p.move = Vector3(0, 0, -1)
		if blick.is_valid():
			p.view = blick.call()
		await physics_frame
		if ziel.call():
			return true
	return false


func _initialize() -> void:
	await physics_frame
	var aus := {}
	for art: String in ["Loch", "Rohr", "Knick"]:
		aus[art] = "keine"
		for s: float in [0.32, 0.36, 0.4, 0.44, 0.48, 0.52, 0.56, 0.6, 0.65, 0.7, 0.8, 0.9, 1.0, 1.1]:
			var gut := 0
			for v in 3:
				neu()
				p.position = Vector3(0.05 * v, -0.04 * v, 0)
				match art:
					"Loch": rohr(s, -2.0, -2.1)
					"Rohr": rohr(s, -2.0, -4.0)
					"Knick":
						rohr(s, -2.0, -4.0)
						# danach nach oben: Boden und Stirn zu, Seiten zu
						wand(Vector3(0, -s * 0.5 - 0.1, -4.0 - s * 0.5), Vector3(s, 0.2, s))
						wand(Vector3(0, 1.5 - s * 0.5, -4.0 - s - 0.1), Vector3(s + 0.4, 3.0, 0.2))
						for q: float in [-1.0, 1.0]:
							wand(Vector3(q * (s * 0.5 + 0.1), 1.5 - s * 0.5, -4.0 - s * 0.5), Vector3(0.2, 3.0, s))
				var ok := false
				if art == "Knick":
					ok = await lauf(func() -> bool: return p.com.y > s * 0.5 + 0.9, 9.0, func() -> Basis: return Basis(Vector3.RIGHT, PI * 0.47) if p.chest.global_position.z < -4.0 - s * 0.3 else Basis.IDENTITY)
				else:
					ok = await lauf(func() -> bool: return p.com.z < (-3.0 if art == "Loch" else -4.9), 7.0)
				if ok:
					gut += 1
			if gut == 3:
				aus[art] = "%.2f m" % s
				break
	# Blinder Schacht: hinein und rueckwaerts wieder heraus
	var eng := float(String(aus.Rohr).trim_suffix(" m")) + 0.04 if aus.Rohr != "keine" else 1.0
	neu()
	rohr(eng, -2.0, -6.0)
	wand(Vector3(0, 0, -6.1), Vector3(eng, eng, 0.2))
	await lauf(func() -> bool: return p.com.z < -4.6, 9.0)
	var tief := -p.com.z
	for k in 90:
		p.move = Vector3.ZERO
		await physics_frame
	var raus := false
	for k in 1200:
		p.move = Vector3(0, 0, 1)
		await physics_frame
		if p.com.z > -1.2:
			raus = true
			break
	print("  blinder Schacht %.2f m: %.1f m tief hinein, rueckwaerts heraus: %s" % [eng, tief - 2.0, raus])
	# Gegenzug an einer Wand
	var sog := 0.0
	for g: float in [2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 10.0, 12.0, 15.0, 20.0, 25.0]:
		neu()
		wand(Vector3(0, -0.45, -5), Vector3(6, 0.2, 30))
		var f := Forces.make(Forces.Kind.JET, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -8)), Vector3(3, 3, 6.0), g)
		welt.add_child(f)
		if await lauf(func() -> bool: return p.com.z < -7.0, 14.0):
			sog = g
		else:
			break
	# Stossen
	var druck := 0.0
	for kg: float in [10.0, 20.0, 40.0, 80.0, 160.0, 320.0, 640.0]:
		neu()
		rohr(1.4, 2.0, -9.0)
		var b := RigidBody3D.new()
		b.mass = kg
		b.gravity_scale = 0
		b.lock_rotation = true # sonst verkantet sie sich
		b.collision_layer = 2
		b.collision_mask = 7
		var sh := CollisionShape3D.new()
		sh.shape = BoxShape3D.new()
		sh.shape.size = Vector3(1.3, 1.3, 0.8)
		b.add_child(sh)
		b.position = Vector3(0, 0, -2.5)
		welt.add_child(b)
		if await lauf(func() -> bool: return b.position.z < -6.0, 12.0):
			druck = kg
		else:
			break
	print("== loch %s: Loch ab %s, Rohr ab %s, Knick ab %s | Gegenzug an der Wand bis %.0f m/s2 | schiebt in 12 s %.0f kg" % [p.bau.name, aus.Loch, aus.Rohr, aus.Knick, sog, druck])
	quit()

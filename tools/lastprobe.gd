extends SceneTree
## Rucksack von leer bis voll: Tempo, Bremsweg, Wende, Aufprall und wie weit der Beutel hinterherhinkt.
##   godot --headless --fixed-fps 60 --path . -s tools/lastprobe.gd -- [jung|schneckenkatze]
## Gang im Wrack, echter Rucksack mit fester Masse.
const VON := Vector3(0, 0, -11)
var m
var p: Player

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 20: await physics_frame
	p = m.p
	for anteil: float in [0.0, 0.3, 1.2]:
		await messen(anteil * p.bau.kg)
	quit()

func setzen(at: Vector3, blick: Vector3) -> void:
	p.move = Vector3.ZERO
	p.sprint = false
	p.brake = false
	p.teleport(at, Basis.looking_at(blick))
	p.view = Basis.looking_at(blick)
	m.cam.rot = p.view
	var r = m.rucksack
	if r.beutel and r.auf: # der Sprung zaehlt nicht als Haengenbleiben
		r.beutel.global_transform = r._sitz()
		r.beutel.linear_velocity = Vector3.ZERO
	for k in 45: await physics_frame

func messen(kg: float) -> void:
	var r = m.rucksack
	if kg > 0.0:
		if r.beutel == null:
			var l := Loot.make(r.BEUTEL, "Turnbeutel", kg, 5)
			m.level.add_child(l)
			l.global_position = p.com + Vector3.UP * 0.3
			r.aufsetzen(l)
		r._leer_kg = kg
		r._wiegen()
	await setzen(VON, Vector3.FORWARD)
	var aus := "%s Rucksack %4.0f kg (%.1f):" % [p.bau.name if "name" in p.bau else "", kg, kg / p.bau.kg]
	var hinkt := 0.0
	var hart := 0.0
	for renn: bool in [false, true]: # Tempo und Bremsweg
		await setzen(VON, Vector3.FORWARD)
		p.move = Vector3(0, 0, -1)
		p.sprint = renn
		var spitze := 0.0
		var t90 := -1
		for k in 110:
			await physics_frame
			spitze = maxf(spitze, p.vel.length())
			if kg > 0.0 and r.auf: hinkt = maxf(hinkt, r._sitz().origin.distance_to(r.beutel.global_position))
		var tempo := p.vel.length()
		p.move = Vector3.ZERO
		p.sprint = false
		p.brake = true
		var ab := p.com
		var t := 0
		while p.vel.length() > 0.25 and t < 240: t += 1; await physics_frame
		aus += " %s %.1f m/s, steht nach %.1f m / %.1f s;" % ["Sprint" if renn else "Lauf", tempo, p.com.distance_to(ab), t / 60.0]
	await setzen(VON + Vector3(0, 0, -4), Vector3.FORWARD) # Wende
	p.view = Basis.looking_at(Vector3.BACK)
	m.cam.rot = p.view
	p.move = Vector3(0, 0, -1)
	var w := 0
	while -p.chest.global_basis.z.z < 0.9 and w < 240: w += 1; await physics_frame
	aus += " Wende %.1f s;" % (w / 60.0)
	await setzen(Vector3(0, 0, -22), Vector3.FORWARD) # Sprint auf die Schottwand zu
	p.move = Vector3(1, 0, -0.4)
	p.sprint = true
	var v0 := p.vel
	for k in 120:
		await physics_frame
		hart = maxf(hart, (p.vel - v0).length())
		v0 = p.vel
	print(aus, " groesster Ruck %.1f m/s; Beutel hinkt %.2f m, sitzt %s" % [hart, hinkt, r.auf])

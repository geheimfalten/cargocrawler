extends SceneTree
## Raetselschiff: Batteriekern hinhalten und mit B stecken, Kran bekommt Strom
##   godot --headless --fixed-fps 60 --path . -s tools/steckprobe.gd
const Main := preload("res://main.gd")


func _initialize() -> void:
	var bad := 0
	Main.ort = "raetsel"
	Main._befehl = false
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	for k in 200:
		await physics_frame
	var g: Netz.Geraet = m.level.netz.geraete["akku_3"]
	print("  Fächer an der Notversorgung: ", g.faecher.size())
	var kerne := Loot.all.filter(func(l: Loot) -> bool: return l.id == "batteriekern" and not l.freeze)
	print("  lose Kerne: ", kerne.size())
	for art: String in ["halten", "B"]:
		var l: Loot = kerne[0] if art == "halten" else Loot.make("batteriekern", "Batteriekern", 14.0, 90)
		if art == "B":
			m.level.add_child(l)
		var f: Steckfach = g.faecher[-1] if art == "halten" else g.faecher[0]
		var vorn := -f.global_basis.z
		m.p.teleport(f.global_position + vorn * 1.15, Basis.looking_at(-vorn))
		l.global_position = f.global_position + vorn * (0.6 if art == "halten" else 1.2)
		l.linear_velocity = Vector3.ZERO
		m.p.held = l
		if art == "B":
			m.operate()
		for k in 25:
			await physics_frame
		var ok: bool = f.drin == l and m.p.held == null and l.freeze
		bad += int(not ok)
		print("  %s %s: eingerastet %s, Pfote leer %s" % ["ok    " if ok else "FEHLER", art, f.drin == l, m.p.held == null])
	for k in 60:
		await physics_frame
	var kran: Netz.Geraet = m.level.netz.geraete["kran"]
	print("  Notversorgung läuft %s, Kran läuft %s (%s)" % [g.laeuft, kran.laeuft, kran.grund])
	print("== Stecken: %d Fehler" % bad)
	quit()

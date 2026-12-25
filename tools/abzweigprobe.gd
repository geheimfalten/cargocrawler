extends SceneTree
## Haengt jedes Geraet wirklich an seinem Rohr? godot --headless --fixed-fps 60 --path . -s tools/abzweigprobe.gd -- ort=NAME
## Jeden Abzweig kappen und wieder ganz machen: es darf nur das eine Geraet ausfallen (und was von ihm lebt).
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 20: await physics_frame
	var n: Netz = m.level.netz
	var bad := 0
	for g: Netz.Geraet in n.geraete.values(): g.an = true
	n.rechnen()
	var lief := {}
	for g: Netz.Geraet in n.geraete.values(): lief[g.name] = g.laeuft
	var tot := lief.keys().filter(func(x: String) -> bool: return not lief[x])
	if tot.size():
		bad += 1
		print("  FEHLER laeuft von Anfang an nicht: %s" % str(tot.map(func(x: String) -> String: return "%s (%s)" % [x, n.geraete[x].grund])))
	var geprueft := 0
	for q: Dictionary in m.level.rohre.get("abzweige", []):
		for s: Netz.Strang in n.straenge:
			if s.b != q.zu: continue
			geprueft += 1
			var d: float = (s.wege[-1][0] as Vector3).distance_to(s.wege[-1][1])
			s.bruch.push_back(s.teile.size() - 1)
			for x: Netz.Geraet in n.geraete.values(): x.frist = 0.0
			n.rechnen()
			var g: Netz.Geraet = n.geraete[q.geraet]
			if q.art == "braucht" and g.laeuft and g.geduld == 0.0:
				bad += 1
				print("  FEHLER %s laeuft ohne %s weiter" % [q.geraet, q.m])
			s.bruch.clear()
			for x: Netz.Geraet in n.geraete.values(): x.frist = 0.0
			n.rechnen()
			for x: String in lief:
				if lief[x] and not n.geraete[x].laeuft:
					bad += 1
					print("  FEHLER nach dem Flicken von %s %s steht %s: %s" % [q.geraet, q.m, x, n.geraete[x].grund])
	print("== %s: %d Abzweige gekappt und geflickt, %d Fehler" % [m.ort, geprueft, bad])
	quit()

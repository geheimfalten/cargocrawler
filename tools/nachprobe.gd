extends SceneTree
## Nachgeruestete Schiffe: godot --headless --fixed-fps 60 --path . -s tools/nachprobe.gd -- ort=NAME
## Laeuft alles wie vorher, wirken Einstellungen, stehen die Ausfuehrungen da, leeren sich Tanks und Akkus?
var bad := 0
var m
var k: Stellwerk

func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])

func erste(art: String) -> Stellwerk.Stellung:
	for s: Stellwerk.Stellung in k.stellungen.values(): if s.artname == art: return s
	return null

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for i in 20: await physics_frame
	k = m.level.netz
	var ohne := k.geraete.values().filter(func(g: Netz.Geraet) -> bool: return not k.stellungen.has(g.name)).map(func(g: Netz.Geraet) -> String: return g.name)
	print("  %d Geraete, ohne Steckbrief: %s" % [k.geraete.size(), str(ohne)])
	var wahl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/ausstattung.json")).get(m.ort, {})
	var fehlt := []
	for n: String in wahl:
		var x: Node3D = k.geraete[n].node if k.geraete.has(n) else m.level.dinge.get(n)
		var id := "" if x == null else ((x as Loot).id if x is Loot else String(x.get_meta("was", "")))
		if not id.get_slice("_", 0) in ["eb", "os", "in", "g1", "g9"]: fehlt.push_back("%s (%s)" % [n, id])
	say(fehlt.is_empty(), "%d Ausfuehrungen stehen da %s" % [wahl.size(), str(fehlt)])
	for g: Netz.Geraet in k.geraete.values(): g.an = true
	k.rechnen()
	for i in 40: k.schritt(0.5)
	var tot := []
	for g: Netz.Geraet in k.geraete.values(): if not g.laeuft and g.grund != "Wackelkontakt" and not g.grund.ends_with("fehlt"): tot.push_back("%s: %s" % [g.name, g.grund])
	say(tot.is_empty(), "zwanzig Sekunden alles an, alles laeuft %s" % str(tot))
	for s: Stellwerk.Stellung in k.stellungen.values(): if s.rate > 0.0: say(false, s.g.name + " wird in der Voreinstellung heiss")
	var t := erste("triebwerk")
	if t:
		var f: Array = m.level._schub.get(t.g.name, [])
		if f.size():
			var voll: float = f[2].strength
			k.stellen(t.g, "Schub", 0)
			say(f[2].strength < voll * 0.5, "Schub ein Drittel: Strahl %.0f statt %.0f" % [f[2].strength, voll])
			k.stellen(t.g, "Schub", 2)
		else: say(false, "keine Flamme an " + t.g.name)
	var ta := erste("tank")
	if ta == null: ta = erste("reservetank")
	if ta and t: say(ta.stand < 1.0, "Tank leert sich: %.1f %%" % (ta.stand * 100))
	var r := erste("reaktor")
	if r:
		k.stellen(r.g, "Kühlung", 0)
		for i in 240: k.schritt(0.5)
		say(r.heiss or r.waerme > 0.2, "zu schwache Kuehlung: Reaktor %d %% warm" % roundi(r.waerme * 100))
		k.stellen(r.g, "Kühlung", 1)
	var v := erste("verteiler")
	k.stellen(v.g, "Raumstrom", 0)
	var hell := (m.level._lampen.get(v.g.licht[0], []) as Array).any(func(q: Array) -> bool: return q[0].light_energy > 0.0)
	say(not hell, "Raumstrom aus: %s dunkel" % v.g.licht[0])
	k.bedienen(v.g)
	say(k.offen, "Einstellpult geht auf")
	print("== %s: %d Fehler" % [m.ort, bad])
	quit()

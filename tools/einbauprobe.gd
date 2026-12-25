extends SceneTree
## Module ausbauen, tauschen und einsetzen: godot --headless --fixed-fps 60 --path . -s tools/einbauprobe.gd -- ort=pruefschiff plan=kutter tausch
##   oder: ort=pruefschiff plan=eigner aufbau    (das eigene Schiff mit den fuenf Teilen in Gang bringen)
var bad := 0
var m
var w: Pruefschiff
var k: Stellwerk

func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])

func warten(s: float) -> void:
	for i in int(s * 60): await physics_frame

func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for i in 20: await physics_frame
	w = m.level
	k = w.werk
	for a in OS.get_cmdline_user_args(): if not a.contains("="): await call(a)
	print("== %d Fehler" % bad)
	quit()

func teil(id: String, titel: String, kg: float, bei: Vector3) -> Loot:
	var l := Loot.make(id, titel, kg, 100)
	l.is_module = true
	l.position = bei
	w.add_child(l)
	return l

func platz(n: String) -> Einbau.Platz:
	for p in w.einbau.plaetze: if p.q.name == n: return p
	return null

func tausch() -> void:
	var alt: Loot = w._modul.pumpe
	say(k.druck.get("pumpe.aus", 0.0) == 4.0, "Eigenbaupumpe: %.1f bar" % k.druck.get("pumpe.aus", 0.0))
	for x in alt.mounts.duplicate(): alt.unmount(x)
	alt.linear_velocity = Vector3(-1.2, 0.6, 0)
	await warten(1.0)
	say(not k.geraete.pumpe.laeuft and k.lecks.size() == 1, "ausgebaut: Pumpe weg, das offene Rohr leckt")
	alt.global_position = platz("pumpe").xf.origin + Vector3(-1.6, 1.6, 0)
	alt.linear_velocity = Vector3.ZERO
	await warten(3.5)
	var neu := teil("in_pumpe", "Treibstoffpumpe Schwerlast", 190, platz("pumpe").xf.origin + Vector3(-0.5, 0.4, 0))
	await warten(1.0)
	say(neu.freeze and neu.mounts.size() == 4 and w._modul.pumpe == neu, "Schwerlastpumpe rastet am selben Platz ein")
	say(k.geraete.pumpe.laeuft and k.lecks.is_empty() and k.druck.get("pumpe.aus", 0.0) == 6.0, "Rohre dicht, jetzt %.1f bar" % k.druck.get("pumpe.aus", 0.0))
	say(w.pulte.filter(func(q: Dictionary) -> bool: return q.geraet == k.geraete.pumpe and q.node == neu).size() == 1, "ihr Einstellpult gehoert zum neuen Modul")
	for x in neu.mounts.duplicate(): neu.unmount(x)
	await warten(1.0)
	say(not k.geraete.pumpe.laeuft and k.lecks.size() == 1, "auch die neue laesst sich wieder ausbauen")
	var falsch := teil("rt_druckregler", "Druckregler", 22, platz("pumpe").xf.origin + Vector3(0, 1.0, 0))
	neu.queue_free()
	await warten(4.0)
	say(not falsch.freeze, "ein Druckregler passt nicht auf den Platz der Pumpe")

func aufbau() -> void:
	var an := func(n: String) -> bool: return k.geraete[n].laeuft
	say(not an.call("reaktor") and not an.call("v2"), "am Anfang ist alles dunkel (Reaktor: %s)" % k.geraete.reaktor.grund)
	var f: Steckfach = k.geraete.akku.faecher[1]
	teil("batteriekern", "Batteriekern", 14, f.global_position + Vector3(0, 0, 0.35).rotated(Vector3.UP, 0))
	await warten(4.0)
	say(an.call("akku") and an.call("reaktor") and an.call("v2"), "Batteriekern: Licht, Wasser und Reaktor laufen an")
	for g in ["triebwerk_sb", "triebwerk_bb"]: k.geraete[g].an = true
	k.rechnen()
	say(not an.call("triebwerk_sb"), "ohne Navigationscomputer zuendet nichts (%s)" % k.geraete.triebwerk_sb.grund)
	f = k.geraete.kurs.faecher[0]
	teil("navcomputer", "Navigationscomputer", 9, f.global_position + Vector3(0, 0.3, 0))
	await warten(4.0)
	say(an.call("triebwerk_sb") and an.call("triebwerk_bb"), "Navigationscomputer: Triebwerke zuenden (%s)" % k.geraete.triebwerk_sb.grund)
	for q: Array in [["cockpit", "cockpit", "Cockpitkanzel", 55.0], ["reserve", "tank", "Treibstofftank", 38.0], ["duese", "schubduese", "Schubduese", 30.0]]:
		teil(q[1], q[2], q[3], platz(q[0]).xf.origin + Vector3(0.1, 0.15, 0.1))
		await warten(1.0)
		say(w._modul.has(q[0]) and (w._modul[q[0]] as Loot).freeze, "%s sitzt" % q[2])
	k.geraete.duese.an = true
	k.rechnen()
	say(an.call("duese") and w._schub.has("duese") and an.call("cockpit") and an.call("reserve"), "Schubduese brennt aus dem kleinen Tank (%s)" % k.geraete.duese.grund)
	var tot := k.geraete.values().filter(func(g: Netz.Geraet) -> bool: return not g.laeuft and g.grund != "Wackelkontakt").map(func(g: Netz.Geraet) -> String: return g.name + ": " + g.grund)
	say(tot.is_empty(), "alle fuenf Teile da, das ganze Schiff laeuft %s" % str(tot))

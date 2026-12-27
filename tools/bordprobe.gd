extends SceneTree
## Wirken die 18 Bordgeraete, und verlegt der Kabelschiesser wirklich Strom?
##   godot --headless --fixed-fps 60 --path . -s tools/bordprobe.gd -- ort=pruefschiff plan=messe [bilder]
## bilder braucht eine Grafikkarte, Fotos nach .tmp/bord_*.png
var m: Node
var b: Bordgeraete
var w: Stellwerk
var fehler := 0
var meld := PackedStringArray()


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func s(sek: float) -> void:
	for k in int(sek * 60.0):
		await physics_frame


func ding(art: String) -> Bordgeraete.Ding:
	for x in b.dinge:
		if x.art == art:
			return x
	return null


func lege(id: String, at: Vector3, titel := "", kg := 1.0, wert := 5) -> Loot:
	var l := Bordgeraete.loses(id) if Bordgeraete.LOSE.has(id) else Loot.make(id, titel, kg, wert)
	l.position = at
	m.level.add_child(l)
	return l


## Kabel vom Verteiler zu diesem Anschluss
func strom(x: Bordgeraete.Ding, port := "netz") -> void:
	var v: Netz.Geraet = w.geraete.v2
	var a := b.anschluss(v.node, v.node.global_position)
	b.verlegen(a[0], x.name + "." + port, PackedVector3Array([a[1], b.buchse(x, port)]))


func vor(x: Bordgeraete.Ding, p: Vector3) -> Vector3:
	return x.l.global_transform * p


func _initialize() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await s(1.0)
	b = Bordgeraete.bei(m.level)
	w = m.level.netz
	w.gemeldet.connect(func(t: String) -> void: meld.push_back(t))
	ok("alle 18 Geräte der Messe hängen am Bordnetz: %d" % b.dinge.size(), b.dinge.size() == 18)
	if "bilder" in OS.get_cmdline_user_args():
		await _bilder()
		quit()
		return
	await _wirkung()
	await _schiessen()
	print("== %d Fehler ==" % fehler)
	quit(mini(fehler, 1))


func _wirkung() -> void:
	m.p.teleport(m.level.start, Basis.IDENTITY)
	ok("ohne Kabel läuft nichts, was Strom braucht", not ding("magnetgreifer").g.laeuft and ding("magnetgreifer").g.grund == "kein Strom")
	# Magnet
	var x := ding("magnetgreifer")
	strom(x)
	ok("mit Kabel läuft der Magnetgreifer", x.g.laeuft)
	var l: Loot
	# Kabel kappen und flicken
	var q: Bordgeraete.Strecke = b.strecken[-1]
	(q.kabel[0] as Cable).cut(4, (q.kabel[0] as Cable).pts[4])
	await s(0.5)
	ok("Kabel durch, Magnet aus", not x.g.laeuft)
	var br := w.bruchstelle((q.weg[0] + q.weg[1]) * 0.5, "r_drahtspule", 3.0)
	if br.size():
		w.flicken(br)
	await s(1.0)
	ok("geflickt läuft er wieder", x.g.laeuft and q.straenge.all(func(z: Netz.Strang) -> bool: return z.bruch.is_empty()))
	# Kreisel
	x = ding("kreisel")
	strom(x)
	l = lege("nm_kreiselrad" if false else "sp_kiste", vor(x, Vector3(0, 2.0, -1.5)), "Kiste", 6.0)
	await s(13.0)
	l.angular_velocity = Vector3(0, 6, 0)
	await s(2.0)
	ok("Kreisel dreht hoch (%.2f), Loses kommt zur Ruhe: %.2f rad/s" % [x.d.tempo, l.angular_velocity.length()], float(x.d.tempo) > 0.95 and l.angular_velocity.length() < 1.2)
	# Radar
	x = ding("radar")
	strom(x)
	await s(1.0)
	ok("Radar zeigt %d Ziele" % b._marken.filter(func(t: Label3D) -> bool: return t.visible).size(), b._marken.any(func(t: Label3D) -> bool: return t.visible))
	# Prallschild
	x = ding("prallschild")
	l = lege("sp_kiste", vor(x, Vector3(0, 0, -1.6)), "Kiste", 6.0)
	await s(0.1)
	l.linear_velocity = x.l.global_basis * Vector3(0, 0, 9)
	await s(0.5)
	ok("Prallschild bremst von 9 auf %.1f m/s, Treffer %d" % [l.linear_velocity.length(), x.d.treffer], l.linear_velocity.length() < 2.0 and int(x.d.treffer) >= 1)
	# Drucker
	x = ding("teiledrucker")
	strom(x)
	l = lege("ab_erz_eisen", vor(x, Vector3(0, 1.25, 0.1)), "Eisenerz", 12.0, 40)
	await s(14.0)
	var gedruckt := Loot.all.filter(func(o: Loot) -> bool: return o.id == "r_drahtspule" and o.info == "Frisch gedruckt.")
	ok("Drucker macht aus Schrott eine Drahtspule, Rest %.1f kg" % float(x.d.kg), gedruckt.size() == 1)
	# Sortierer
	x = ding("sortierer")
	strom(x)
	l = lege("ab_erz_kristall", vor(x, Vector3(0, 1.0, 0.1)), "Kristall", 3.0, 100)
	await s(1.5)
	ok("Sortierer: %s, %d Cr" % [l.title, l.value], l.value == 125 and l.title.contains("sortiert"))
	# CO2-Filter
	x = ding("co2filter")
	strom(x)
	await s(0.3)
	ok("CO2-Filter läuft mit Patrone", x.g.laeuft and x.feld.strength > 0.1)
	x.d.rest = 0.05
	await s(0.5)
	ok("Patrone verbraucht, Filter steht: %s" % x.g.grund, not x.g.laeuft)
	# Sauerstoff
	x = ding("sauerstofferzeuger")
	strom(x)
	l = lege("o2_flasche", vor(x, Vector3(0, -0.1, -0.7)), "Sauerstoffflasche", 9.0, 40)
	await s(21.5)
	ok("Flasche gefüllt: %d %%, %d Cr, Wasser %.1f kg" % [roundi(float(l.get_meta("o2", 0.0)) * 100.0), l.value, x.d.wasser], l.value == 120)
	# Loeschanlage
	x = ding("loeschanlage")
	var f := Feuer.bei(m.level)
	f.dazu(vor(x, Vector3(0, 0.2, -1.6)), Vector3.ZERO, 0.08, true)
	await s(1.5)
	ok("Löschanlage hat gelöscht, noch %d Stöße" % int(x.d.stoesse), int(x.d.stoesse) == 2 and not f.tropfen.any(func(t: Feuer.Tropfen) -> bool: return t.brennt))
	# Zerfallsbatterie als Quelle, Uhr, Umschalter, Sicherung
	var quelle := ding("zerfallsbatterie")
	var uhr := ding("zeitschaltuhr")
	var pumpe := ding("waermepumpe")
	b.verlegen(quelle.name + ".netz", uhr.name + ".ein", PackedVector3Array([b.buchse(quelle, "netz"), b.buchse(uhr, "ein")]))
	b.verlegen(uhr.name + ".aus", pumpe.name + ".netz", PackedVector3Array([b.buchse(uhr, "aus"), b.buchse(pumpe, "netz")]))
	var an := 0
	for k in 12:
		await s(1.0)
		an += int(pumpe.g.laeuft)
	ok("Zerfallsbatterie treibt die Wärmepumpe, die Uhr taktet: %d von 12 s an" % an, an >= 4 and an <= 8)
	var um := ding("umschalter")
	var bucht := ding("drohnenbucht")
	strom(um, "a")
	b.verlegen(quelle.name + ".netz", um.name + ".b", PackedVector3Array([b.buchse(quelle, "netz"), b.buchse(um, "b")]))
	b.verlegen(um.name + ".aus", bucht.name + ".netz", PackedVector3Array([b.buchse(um, "aus"), b.buchse(bucht, "netz")]))
	await s(0.5)
	ok("Umschalter nimmt A", String(um.g.leitet.strom[0]).ends_with(".a") and bucht.g.laeuft)
	w.stellen(bucht.g, "Auftrag", 0)
	var za: Bordgeraete.Strecke = b.strecken[-3]
	(za.kabel[0] as Cable).cut(4, (za.kabel[0] as Cable).pts[4])
	await s(1.0)
	ok("A gekappt, B springt ein", String(um.g.leitet.strom[0]).ends_with(".b") and bucht.g.laeuft)
	# Drohne flickt genau dieses Kabel
	var weg := b.pfad(bucht.ort, za.weg[0])
	w.stellen(bucht.g, "Auftrag", 1)
	var t := 0.0
	while za.straenge[0].bruch.size() and t < 60.0:
		await s(0.5)
		t += 0.5
	ok("Flickdrohne flickt das Kabel nach %.0f s (Weg %d Punkte)" % [t, weg.size()], za.straenge[0].bruch.is_empty() and za.straenge[1].bruch.is_empty())
	await s(0.6)
	ok("und der Umschalter geht auf A zurück", String(um.g.leitet.strom[0]).ends_with(".a"))
	var si := ding("sicherung")
	strom(si, "ein")
	ok("Sicherung leitet", si.g.an)
	b.verlegen(si.name + ".aus", pumpe.name + ".netz", PackedVector3Array([b.buchse(si, "aus"), b.buchse(pumpe, "netz")]))
	w.stellen(si.g, "Nennleistung", 2)
	await s(1.0)
	ok("Wärmepumpe läuft jetzt dauernd und kühlt: %s" % w.kuehlhilfe, pumpe.g.laeuft and w.kuehlhilfe.size() > 0 and si.g.an)
	w.stellen(si.g, "Nennleistung", 0)
	meld.clear()
	await s(1.5)
	ok("zu viel Last: %s" % ", ".join(meld), not si.g.an)
	lege("nm_sicherungspatrone", si.g.faecher[0].global_position)
	w.stellen(si.g, "Nennleistung", 2)
	await s(4.0)
	ok("neue Patrone, es geht weiter", si.g.an)
	# Radiator
	x = ding("klappradiator")
	strom(x)
	await s(5.0)
	ok("Klappradiator fährt aus (%.2f) und kühlt mit" % float(x.d.auf), float(x.d.auf) > 0.95 and float(w.kuehlhilfe.values()[0]) > 1.1)
	# Kondensator: Ueberlast
	x = ding("kondensator")
	strom(x)
	x.s.stand = 1.0
	x.g.remove_meta("leer")
	var fresser := w.geraet("fresser", "Prüflast")
	fresser.braucht = {"strom": x.name + ".netz"}
	fresser.set_meta("still", true)
	w.anlegen(fresser, "prueflast", {"last": 110.0, "rang": 99, "einstellungen": {}})
	w.neu_verdrahtet()
	await s(3.0)
	var v := w.versorgung(w.geraete.reaktor)
	ok("Kondensatorbank trägt die Spitze: %d von %d kW, Ladung %.2f" % [v[1], v[0], x.s.stand], fresser.laeuft and x.s.stand < 0.95)
	await s(20.0)
	ok("danach ist sie leer und die Last fällt ab: %s" % fresser.grund, not fresser.laeuft)
	w.geraete.erase("fresser")
	w.stellungen.erase("fresser")
	w.neu_verdrahtet()
	x.s.stand = 0.9
	x.l.share = 0.9
	meld.clear()
	await s(0.4)
	ok("angeschnitten entlädt sie sich: %s" % ", ".join(meld), x.s.stand < 0.1 and meld.has("Die Kondensatorbank entlädt sich"))
	# Zuggeraet
	x = ding("zuggeraet")
	m.p.grip = x.l
	m.p.pull = 640.0
	b._zuggeraet(x, 0.016)
	m.p.grip = null
	ok("Zuggerät merkt sich %d N" % roundi(x.d.best), float(x.d.best) == 640.0)


## Der Kabelschiesser selbst, mit echten Strahlen
func _schiessen() -> void:
	var t: CutTool = m.tool
	t.pick(CutTool.KABEL)
	var k: Node = t.schiesser
	Ausruestung.hat.erase("kabel_m")
	k.geraete = b
	# loses Geraet vor der Hallenwand anschrauben
	var halle: AABB = m.level.rooms.halle
	var v: Node3D = w.geraete.v2.node
	var z0 := v.global_position.z
	var at := Vector3(-6.5, halle.end.y - 1.0, z0 - 6.0)
	var l := lege("nm_magnetgreifer", at)
	await s(0.3)
	k.treffen({"tun": "schrauben", "at": at, "n": Vector3.DOWN, "l": l})
	await s(0.3)
	var x: Bordgeraete.Ding = null
	for y in b.dinge:
		if y.l == l:
			x = y
	ok("loses Gerät sitzt an der Wand, %d Halterungen: %s" % [l.mounts.size(), t.note], x != null and l.freeze and l.mounts.size() == 2)
	if x == null:
		return
	var naechste := l.global_transform * l.mesh_i.mesh.get_aabb()
	print("  Kiste %s, Wand bei %.2f" % [naechste, halle.position.x])
	# Strang: Verteiler -> Schellen -> Geraet, gezielt wie der Spieler
	var schuss := func(o: Vector3, nach: Vector3) -> Dictionary:
		m.p.teleport(o + Vector3(0, -0.6, 0), Basis.IDENTITY)
		await s(0.1)
		var q: Dictionary = k.ziel(t._ray(o, (nach - o).normalized(), 14.0))
		if q.tun != "":
			k._abfeuern(q)
			await s(0.5)
		return q
	var q: Dictionary = await schuss.call(Vector3(1.0, 0.8, z0 - 3.0), v.global_position)
	ok("Schuss 1: " + String(q.text), q.tun == "anfang")
	q = await schuss.call(Vector3(-1, 0.8, z0 - 3.0), Vector3(-9.0, -5.0, z0 - 30.0))
	ok("daneben: " + String(q.text), q.tun == "")
	var ziele := [Vector3(0.5, halle.end.y - 0.02, z0 - 1.0), Vector3(-3.0, halle.end.y - 0.02, z0 - 3.5)]
	for e: Vector3 in ziele:
		q = await schuss.call(Vector3(e.x, 0.8, e.z - 1.2), e)
		ok("Schelle bei %s: %s" % [(q.at as Vector3).snapped(Vector3.ONE * 0.1), q.text], q.tun == "schelle")
	var vorher := k.kabel.size() as int
	k.zurueck()
	ok("H nimmt einen Schuss zurück", k.kabel.size() == vorher - 1 and k.weg.size() == vorher)
	q = await schuss.call(Vector3(ziele[-1].x, 0.8, ziele[-1].z - 1.2), ziele[-1])
	q = await schuss.call(l.global_position + Vector3(1.8, -1.6, 0.6), l.global_transform * l.mesh_i.mesh.get_aabb().get_center())
	ok("letzter Schuss: %s" % q.text, q.tun == "ende")
	await s(0.3)
	ok("das neue Gerät läuft: %s. Trommel %.0f m" % [t.note, k.vorrat()], x.g.laeuft and k.vorrat() < 60.0)
	var erz := lege("ab_erz_eisen", l.global_position + Vector3(0.3, -2.6, 0.4), "Eisenerz", 12.0, 40)
	var d0 := erz.global_position.distance_to(vor(x, Vector3(0, -0.68, 0)))
	m.p.teleport(m.level.start, Basis.IDENTITY)
	await s(6.0)
	var d1 := erz.global_position.distance_to(vor(x, Vector3(0, -0.68, 0)))
	ok("er zieht Eisen an und hält es: %.2f auf %.2f m, %.2f m/s" % [d0, d1, erz.linear_velocity.length()], d1 < 0.7 and erz.linear_velocity.length() < 0.3)
	# Merken und neu aufbauen
	var st: Dictionary = b.stand()
	var kopie: Dictionary = bytes_to_var(var_to_bytes(st))
	ok("Stand: %d eigene Geräte, %d Stränge" % [kopie.geraete.size(), kopie.kabel.size()], kopie.geraete.size() == 1 and kopie.kabel.size() == b.strecken.size())
	m._anbau_merken()
	m._stand.geld = 0
	var alt := m
	m = load("res://main.tscn").instantiate()
	m.bot = true
	alt.queue_free()
	await process_frame
	await process_frame
	root.add_child(m)
	await s(1.0)
	b = Bordgeraete.bei(m.level)
	w = m.level.netz
	var da := b.dinge.filter(func(y: Bordgeraete.Ding) -> bool: return y.eigen)
	ok("nach dem Wiederkommen steht und läuft es noch, %d Stränge" % b.strecken.size(), da.size() == 1 and da[0].g.laeuft and b.strecken.size() == kopie.kabel.size())
	# Abreissen
	if da.size():
		var g: Loot = da[0].l
		for h in g.mounts.duplicate():
			g.unmount(h)
		await s(0.5)
		ok("abgerissen: Gerät lose, Kabel hängt, Netz heil", not g.freeze and not b.dinge.has(da[0]) and b.strecken[-1].straenge[0].bruch.size() == 1)


func _bilder() -> void:
	m.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 68
	root.add_child(cam)
	var foto := func(n: String, von: Vector3, nach: Vector3) -> void:
		cam.look_at_from_position(von, nach)
		cam.make_current()
		for k in 12: await process_frame
		root.get_texture().get_image().save_png("res://.tmp/bord_%s.png" % n)
	var t: CutTool = m.tool
	for a: String in ["radar", "klappradiator", "kreisel", "teiledrucker", "sauerstofferzeuger", "drohnenbucht"]:
		strom(ding(a))
	await s(5.0)
	for a: String in ["klappradiator", "teiledrucker", "radar"]:
		var x := ding(a)
		await foto.call(a, vor(x, Vector3(-1.4, 1.5, -2.6)), vor(x, Vector3(0, 0.3, 0)))
	await _schiessen_bild(t, foto)


func _schiessen_bild(t: CutTool, foto: Callable) -> void:
	var halle: AABB = m.level.rooms.halle
	var v: Node3D = w.geraete.v2.node
	var z0 := v.global_position.z
	t.pick(CutTool.KABEL)
	await s(0.2)
	var k: Node = t.schiesser
	k.geraete = b
	var l := lege("nm_magnetgreifer", Vector3(-6.0, halle.end.y - 1.0, z0 - 6.0))
	await s(0.2)
	k.treffen({"tun": "schrauben", "at": l.position, "n": Vector3.DOWN, "l": l})
	await s(0.2)
	lege("ab_erz_eisen", l.global_position + Vector3(0.3, -1.8, 0.4), "Eisenerz", 12.0, 40)
	var an := b.anschluss(v, v.global_position + Vector3(0, 0.3, -0.1))
	k.treffen({"tun": "anfang", "at": an[1], "n": Vector3.FORWARD, "an": an})
	for e: Vector3 in [Vector3(1.6, halle.end.y - 0.06, z0 - 1.0), Vector3(-1.0, halle.end.y - 0.06, z0 - 2.5), Vector3(-3.8, halle.end.y - 0.06, z0 - 4.0)]:
		k.treffen({"tun": "schelle", "at": e, "n": Vector3.DOWN})
	m.p.teleport(Vector3(-2.6, 0.2, z0 - 5.0), Basis.IDENTITY)
	var ziel := b.anschluss(l, b.buchse(b.dinge[-1], "netz"))
	for i in 20:
		k._zeigen({"tun": "ende", "at": ziel[1], "text": "Anschließen: Magnetgreifer", "an": ziel})
		await physics_frame
	k.set_physics_process(false)
	await foto.call("schiessen", Vector3(-1.0, 0.6, z0 - 7.6), Vector3(-2.2, 1.9, z0 - 3.0))
	k.set_physics_process(true)
	k.treffen({"tun": "ende", "at": ziel[1], "n": Vector3.DOWN, "an": ziel})
	await s(4.0)
	await foto.call("fertig", Vector3(-1.6, 0.3, z0 - 8.0), Vector3(-3.6, 2.0, z0 - 4.0))

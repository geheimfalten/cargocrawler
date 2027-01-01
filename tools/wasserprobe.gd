extends SceneTree
## Wasser: Masse, Schwappen, Schnitt, Saugen, Rohr, Loeschen, Frost, Preis, Kosten
##   godot --headless --fixed-fps 60 --path . -s tools/wasserprobe.gd -- [masse schneiden saugen loeschen frost figur strom]   (ohne speicher=)
const Main := preload("res://main.gd")
const ORT := Vector3(0, 300, 0)
var bad := 0
var m: Node
var L: Level
var werk: Node
var wahl: Array = []
var grund := 0.0                  ## Wasser, das zum Ort gehoert


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func neu(id: String, kg: float, at: Vector3, pegel := -1.0) -> Loot:
	var l := Loot.make(id, id, kg, 100)
	l.is_module = true
	if pegel >= 0.0:
		l.set_meta("pegel", pegel)
	l.position = at
	L.add_child(l)
	return l


func weg(l: Variant) -> void:
	if is_instance_valid(l):
		l.free()


func leeren() -> void:
	if Wasser.da(L):
		var w := Wasser.bei(L)
		while w.p.size():
			w.weg(w.p.size() - 1)


func summe() -> float:
	var b: Dictionary = werk.bilanz()
	return b.frei + b.tanks + b.rohr + b.duese + b.eis - grund


func schnitt(l: Loot, hoch: float) -> void:
	var c := L.cutter
	var s := c._lebend(l)
	var n := Vector3(0.05, 1.0, 0.04).normalized()
	var u := n.cross(Vector3.RIGHT).normalized()
	var v := n.cross(u)
	for k in 41:
		var o := l.global_position + Vector3(0, hoch, 0) + v * lerpf(-1.5, 1.5, k / 40.0)
		var nur: Array[Cutter.Solid] = [s]
		c.last_a = o - u * 1.5
		c.last_b = o + u * 1.5
		c.beam_auf(nur, o - u * 1.5, o + u * 1.5, k > 0)
		await physics_frame
	var t := Time.get_ticks_msec()
	while c.busy() and Time.get_ticks_msec() - t < 20000:
		await physics_frame


func platte(at: Vector3, g: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = g
	b.add_child(c)
	b.position = at
	L.add_child(b)
	return b


func kammer(o: Vector3, g: Vector3) -> Array:
	var out := []
	for a in 3:
		for s: float in [-1.0, 1.0]:
			var d := Vector3.ZERO
			d[a] = s
			var h := g + Vector3.ONE * 0.6
			h[a] = 0.3
			out.push_back(platte(o + d * (g[a] * 0.5 + 0.15), h))
	return out


func _initialize() -> void:
	wahl = Array(OS.get_cmdline_user_args()).filter(func(x: String) -> bool: return not x.contains("="))
	Main.ort = "neu_wasserkammer" if wahl.has("kammer") else "neu_sonnenuhr" if wahl == ["strom"] else "kutter"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(60)
	L = m.level
	for n in L.get_children():
		if n.get("werk") is Node and n.get_script().resource_path.ends_with("stoffe.gd"):
			werk = n.werk
	L.sight.gates["probe"] = []
	L.sight.links["probe"] = []
	for k: Variant in L.sight._dist.keys():
		L.sight._dist[k]["probe"] = 99
	L.sight._dist["probe"] = {"probe": 0}
	L.cells.push_back(Builder.Cell.new("probe", ORT - Vector3.ONE * 60.0, ORT + Vector3.ONE * 60.0, "gang"))
	grund = summe()
	for x: String in ["masse", "schneiden", "saugen", "loeschen", "frost", "figur", "strom"]:
		if (wahl.is_empty() and x != "strom") or wahl.has(x):
			print("== ", x)
			leeren()
			await call(x)
	print("== Wasser: %d Fehler, Werk %.3f ms" % [bad, werk.ms])
	quit()


func masse() -> void:
	var tempo := []
	for f: float in [0.0, 500.0, 1000.0]:
		var t := neu("ut_wassertank_sichtglas", 60.0, ORT + Vector3(f * 0.02, 0, 0), f)
		await warte(30)
		var kg := t.mass + (werk._lose_kg(werk.tanks[t.get_instance_id()]) as float)
		var mitte := t.global_position + Vector3(0, 0.8, 0)
		t.linear_velocity = Vector3.ZERO
		t.apply_central_impulse(Vector3(0, 0, 300.0))
		await warte(1)
		var v0 := t.linear_velocity.z
		var kl := v0
		var gr := v0
		for k in 420:
			await physics_frame
			kl = minf(kl, t.linear_velocity.z)
			gr = maxf(gr, t.linear_velocity.z)
		var tk: Variant = werk.tanks.get(t.get_instance_id())
		var imp: float = t.mass * t.linear_velocity.z + (float(werk._lose_kg(tk)) * tk.u.z if tk else 0.0)
		tempo.push_back(t.linear_velocity.z)
		say(absf(kg - 60.0 - f) < 1.0, "%4d l: Gesamtmasse %.0f kg" % [f, kg])
		say(absf(imp - 300.0) < 15.0, "        Impuls nach 7 s %.0f von 300 Ns, Tempo Start %.2f, danach %.2f bis %.2f, Ende %.2f m/s" % [imp, v0, kl, gr, t.linear_velocity.z])
		if f == 500.0:
			say(v0 - kl > 0.05, "        halb voll: Wasser bleibt zurück und bremst den Tank um %.2f m/s" % (v0 - kl))
			# abrupt anhalten
			t.linear_velocity = Vector3.ZERO
			await warte(200)
			say(t.linear_velocity.z > 0.02, "        nach Vollbremsung schiebt das Wasser weiter: %.2f m/s" % t.linear_velocity.z)
			var tk2: Variant = werk.tanks[t.get_instance_id()]
			t.angular_velocity = Vector3(0, 0, 1.2)
			await warte(240)
			say(t.angular_velocity.length() < 1.15, "        Drehen: %.2f statt 1.20 rad/s, Wasserseite %s" % [t.angular_velocity.length(), tk2.n.snappedf(0.1)])
		weg(t)
		await warte(15)
	say(tempo[0] > tempo[1] * 3.0 and tempo[1] > tempo[2] * 1.3, "leer, halb, voll verschieden schnell: %.2f / %.2f / %.2f m/s" % tempo)


func schnitt_test(hoch: float, liter: float, tempo: Vector3) -> Dictionary:
	leeren()
	await warte(5)
	var t := neu("ut_wassertank_sichtglas", 60.0, ORT, liter)
	await warte(20)
	werk.tanks[t.get_instance_id()].n = Vector3.DOWN
	t.linear_velocity = tempo
	werk.tanks[t.get_instance_id()].u = tempo
	var vor := summe()
	await schnitt(t, hoch)
	await warte(14)
	var w := Wasser.bei(L)
	var direkt := w.menge()
	await warte(6)
	var v := Vector3.ZERO
	for i in w.p.size():
		v += w.v[i] * w.l[i] / maxf(w.menge(), 0.01)
	var raus := 0.0
	var stueck: Array = Loot.all.filter(func(x: Loot) -> bool: return x.id == "ut_wassertank_sichtglas")
	for i in w.p.size():
		var drin := false
		for s: Loot in stueck:
			drin = drin or (s.global_transform * s.mesh_i.mesh.get_aabb()).has_point(w.p[i])
		raus += 0.0 if drin else w.l[i]
	await warte(240)
	var out := {"vor": vor, "direkt": direkt, "v": v, "raus": raus, "nach": summe(), "stuecke": w.stuecke.size(), "n": w.p.size(), "ms": w.ms.duplicate()}
	for s: Loot in stueck:
		weg(s)
	return out


func schneiden() -> void:
	var a := await schnitt_test(0.45, 400.0, Vector3(0.6, 0, 0))
	say(absf(a.direkt - 400.0) < 0.5 and absf(a.nach - 400.0) < 0.5, "Schnitt im Wasser: %.1f l frei von %.0f, nach 4 s %.1f l, %d Teilchen, %d Stücke" % [a.direkt, a.vor, a.nach, a.n, a.stuecke])
	say(absf(a.v.x - 0.6) < 0.2, "Wasser fährt mit dem Tank weiter: %s m/s" % (a.v as Vector3).snappedf(0.01))
	var b := await schnitt_test(1.30, 400.0, Vector3.ZERO)
	say(b.raus < 20.0, "Schnitt an trockener Stelle: nach 0,3 s %.0f l ausgetreten" % b.raus)
	var c := await schnitt_test(0.10, 400.0, Vector3.ZERO)
	say(c.direkt < 0.1 and c.nach > 0.0 or c.direkt < 0.1, "Schnitt durch die Kufen: Tank bleibt dicht, frei %.1f l" % c.direkt)
	print("       Zeiten ", a.ms)


func saugen() -> void:
	var waende := kammer(ORT, Vector3(5, 4, 5))
	var w := Wasser.bei(L)
	var orte := PackedVector3Array()
	while orte.size() < 200:
		var q := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5
		if q.length() < 0.25:
			orte.push_back(ORT + Vector3(-1.2, 0, 0) + q)
	w.schwall(orte, 50.0, func(_q: Vector3) -> Vector3: return Vector3(-2.2, 0.5, 0.3))
	await warte(240)
	say(absf(w.menge() - 50.0) < 0.01, "nach zwei Wänden %.2f l in %d Stücken" % [w.menge(), w.stuecke.size()])
	var bleibt := 0
	for q in w.p:
		bleibt += int((q - ORT).abs().x < 2.55 and (q - ORT).abs().y < 2.05 and (q - ORT).abs().z < 2.55)
	say(bleibt == w.p.size(), "%d von %d Teilchen in der Kammer" % [bleibt, w.p.size()])
	# Duese am Rohr, zwei Rohre, Becken dahinter
	var becken := neu("ut_auffangbecken", 20.0, ORT + Vector3(20, -1.0, 0), 0.0)
	becken.freeze = true
	var r1 := neu("ut_sichtrohr_gerade", 3.0, ORT + Vector3(16.0, 0, 0))
	var r2 := neu("ut_sichtrohr_gerade", 3.0, ORT + Vector3(18.0, 0, 0))
	r1.freeze = true
	r2.freeze = true
	becken.global_position = ORT + Vector3(19.4, -0.2, 0)
	var d := neu("ut_saugduese", 4.0, ORT)
	d.freeze = true
	await warte(20)
	var f: Player = m.p
	werk.hand = d
	werk.taste = 1
	d.set_meta("kette", [])
	var zeit := 0
	# Duese folgt dem naechsten Wasser wie eine Hand, Schlauch ins Rohr
	while w.menge() > 0.3 and zeit < 3600:
		var i := w.naechstes(d.global_position)
		if i < 0:
			break
		var ziel := w.p[i]
		var hin := (ziel - d.global_position)
		if hin.length() > 0.01:
			var b := Basis.looking_at(hin.normalized(), Vector3.UP if absf(hin.normalized().y) < 0.95 else Vector3.RIGHT)
			d.global_transform = Transform3D(b, d.global_position.move_toward(ziel - hin.normalized() * 0.75, 1.6 / 60.0))
		if float(d.get_meta("wasser", 0.0)) > 29.0: # an den Rohren leeren
			var da := d.global_transform
			d.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), ORT + Vector3(30, 5, 0))
			werk.taste = 0
			await warte(2)
			var voll := float(d.get_meta("wasser"))
			werk._ins_rohr(werk._rohrkette(ORT + Vector3(14.95, 0.15, 0)), voll, 0.0)
			d.set_meta("wasser", 0.0)
			d.global_transform = da
			werk.taste = 1
		zeit += 1
		await physics_frame
	werk.taste = 0
	var rest := float(d.get_meta("wasser", 0.0))
	werk._ins_rohr(werk._rohrkette(ORT + Vector3(14.95, 0.15, 0)), rest, 0.0)
	d.set_meta("wasser", 0.0)
	var k: Array = werk._rohrkette(ORT + Vector3(14.95, 0.15, 0))
	say(k.size() == 4, "Rohrkette mit %d Punkten" % k.size())
	await warte(420)
	var im: float = werk.tanks[becken.get_instance_id()].liter
	say(im >= 49.0, "%.2f von 50 l im Becken, %.1f s Saugen, Rest im Raum %.2f, Bilanz %.3f" % [im, zeit / 60.0, w.menge(), summe()])
	say(absf(summe() - 50.0) < 0.05, "nichts verloren, nichts dazu")
	say(becken.value > 100, "Becken jetzt %d Cr wert, Name: %s" % [becken.value, becken.title])
	# umfuellen: Becken -> Duese -> Tank
	var tank := neu("ut_wassertank_sichtglas", 60.0, ORT + Vector3(25, 0, 0), 0.0)
	tank.freeze = true
	d.global_transform = Transform3D(Basis.looking_at(Vector3.DOWN, Vector3.FORWARD), becken.global_transform * Vector3(0, 0.75, 0))
	await warte(15)
	werk.taste = 1
	await warte(150)
	werk.taste = 0
	await warte(3)
	var g := float(d.get_meta("wasser", 0.0))
	say(g > 25.0, "aus dem Becken gesaugt: %.1f l" % g)
	d.global_transform = Transform3D(Basis.IDENTITY, tank.global_transform * Vector3(0, 0.7, 1.05))
	await warte(3)
	werk.taste = 1
	await warte(180)
	werk.taste = 0
	say(float(tank.get_meta("pegel")) > 25.0 and absf(summe() - 50.0) < 0.05, "in den Tank gefüllt: %.1f l, Bilanz %.3f" % [float(tank.get_meta("pegel")), summe()])
	werk.hand = null
	for x: Variant in [becken, r1, r2, d, tank] + waende:
		weg(x)
	await warte(15)


func loeschen() -> void:
	var f := Feuer.bei(L)
	f.dazu(ORT + Vector3(0, 0, -2.2), Vector3.ZERO, 0.12, true)
	f.dazu(ORT + Vector3(0.12, 0.05, -2.25), Vector3.ZERO, 0.08, true)
	var brennt := f.tropfen.filter(func(t: Feuer.Tropfen) -> bool: return t.brennt).size()
	var d := neu("ut_saugduese", 4.0, ORT)
	d.freeze = true
	d.set_meta("wasser", 20.0)
	m.p.teleport(ORT + Vector3(0, -4, 6), Basis.IDENTITY)
	werk.hand = d
	werk.taste = 2
	var v0: Vector3 = m.p.vel
	await warte(75)
	var ruck: float = (m.p.vel - v0).length()
	werk.taste = 0
	await warte(60)
	var noch := f.tropfen.filter(func(t: Feuer.Tropfen) -> bool: return t.brennt).size()
	say(brennt >= 2 and noch == 0 and int(f.stats.get("geloescht", 0)) > 0, "Spritzen löscht: vorher %d Flammen, nachher %d" % [brennt, noch])
	say(ruck > 0.05, "Rückstoß beim Spritzen %.2f m/s" % ruck)
	say(float(d.get_meta("trueb", 0.0)) < 0.01 and Wasser.bei(L).trueb.size() > 0, "Wasser im Raum %.1f l" % Wasser.bei(L).menge())
	werk.hand = null
	weg(d)
	await warte(30)
	var tr := 0.0
	for q in Wasser.bei(L).trueb:
		tr = maxf(tr, q)
	say(tr > 0.1, "Treibstoff verschmutzt das Wasser: %.2f" % tr)


func frost() -> void:
	var w := Wasser.bei(L)
	var weit := ORT + Vector3(200, 0, 0)
	for k in 40:
		w.dazu(weit + Vector3(randf(), randf(), randf()) * 0.25, Vector3(0.1, 0, 0), 0.25)
	await warte(60 * 34)
	var b: Dictionary = werk.bilanz()
	say(b.eis > 9.9 and b.frei < 0.1, "im All nach 34 s: %.1f l Eis, %.1f l flüssig" % [b.eis, b.frei])
	var e: Loot = null
	for l in Loot.all:
		if l.has_meta("eis_liter") and (e == null or float(l.get_meta("eis_liter")) > float(e.get_meta("eis_liter"))):
			e = l
	if e:
		say(absf(e.mass - float(e.get_meta("eis_liter"))) < 0.3, "Eisbrocken wiegt %.1f kg, Tempo %.2f m/s" % [e.mass, e.linear_velocity.x])
		e.global_position = ORT + Vector3(0, 5, 0)
		await warte(60 * 24)
		b = werk.bilanz()
		say(b.frei > 8.0 and absf(summe() - 10.0) < 0.05, "im Raum getaut: %.1f l flüssig, %.1f l Eis" % [b.frei, b.eis])


func figur() -> void:
	var w := Wasser.bei(L)
	var f: Player = m.p
	f.teleport(ORT + Vector3(0, 0, 3), Basis.IDENTITY)
	await warte(30)
	var orte := PackedVector3Array()
	while orte.size() < 200:
		var q := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5
		if q.length() < 0.25:
			orte.push_back(f.com + Vector3(0, 0, -2.2) + q)
	w.schwall(orte, 50.0, func(_q: Vector3) -> Vector3: return Vector3(0, 0, 3.0))
	var v0 := f.vel
	var hoch := 0.0
	for k in 120:
		await physics_frame
		hoch = maxf(hoch, (f.vel - v0).z)
	say(hoch > 0.15, "50 l mit 3 m/s treffen die Figur: sie wird %.2f m/s schnell, Wasser in %d Stücken" % [hoch, w.stuecke.size()])
	var kiste := neu("ab_erz_eisen", 20.0, ORT + Vector3(0, 20, 0))
	leeren()
	for k in 80:
		w.dazu(ORT + Vector3(0, 20, -1.5) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.3, Vector3(0, 0, 3), 0.25)
	await warte(90)
	say(kiste.linear_velocity.z > 0.2, "20 l treffen 20 kg Erz: %.2f m/s" % kiste.linear_velocity.z)
	weg(kiste)


func strom() -> void:
	var netz := L.netz
	var ziel: Cable = null
	for c: Cable in Cable.all:
		if String(c.get_meta("nb_kabel_id", "")).begins_with("su_ringkabel_04_08"):
			ziel = c
	for id: String in ["wk_kabel_probe"] if wahl.has("kammer") else ["su_ringkabel_04_08", "su_ringkabel_09_12"]:
		for c: Cable in Cable.all.duplicate():
			if String(c.get_meta("nb_kabel_id", "")).begins_with(id) and c.pts.size() > (2 if wahl.has("kammer") else 4):
				c.cut(c.pts.size() / 2, c.global_transform * c.pts[c.pts.size() / 2])
				break
	await warte(40)
	var tot: Array = netz.geraete.values().filter(func(g: Netz.Geraet) -> bool: return not g.laeuft).map(func(g: Netz.Geraet) -> String: return g.name)
	say(tot.size() > 0, "zwei Kabel gekappt, ohne Strom: %s" % [tot])
	werk._enden_suchen()
	var paar := {}
	for e: Dictionary in werk._enden:
		if not paar.has(e.s):
			paar[e.s] = []
		paar[e.s].push_back(e)
	var s: Array = []
	for k: Variant in paar:
		if paar[k][0].live != paar[k][1].live:
			s = paar[k]
			break
	say(s.size() == 2, "offene Enden gefunden: %d, Abstand %.2f m" % [werk._enden.size(), (s[0].p as Vector3).distance_to(s[1].p) if s.size() == 2 else -1.0])
	if s.size() != 2:
		return
	var w := Wasser.bei(L)
	var a: Vector3 = s[0].p
	var b: Vector3 = s[1].p
	for k in 200: # 50 l: Durchmesser wie die Luecke
		w.dazu(a.lerp(b, randf_range(-0.05, 1.05)) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.32, Vector3.ZERO, 0.25)
	var beste := 99
	var haelt := 0.0
	for k in 60:
		await warte(5)
		haelt += 5.0 / 60.0 if werk._bruecken.size() else 0.0
		beste = mini(beste, netz.geraete.values().filter(func(g: Netz.Geraet) -> bool: return not g.laeuft and g.sperre == "").size())
	say(beste < tot.size(), "Wasser zwischen den Enden: ohne Strom nur noch %d" % beste)
	say(haelt > 0.5, "Brücke hielt %.1f von 5 s" % haelt)
	var f: Player = m.p
	f.teleport(a.lerp(b, 0.5) + Vector3(0, 0.45, 0), Basis.IDENTITY)
	var min_s := 1.0
	for k in 90:
		await physics_frame
		min_s = minf(min_s, f.tension)
	say(min_s < 0.5, "Figur im Wasser bekommt einen Schlag, Spannung %.2f" % min_s)
	leeren()
	await warte(500)
	var danach: int = netz.geraete.values().filter(func(g: Netz.Geraet) -> bool: return not g.laeuft).size()
	say(danach >= tot.size() and werk._bruecken.is_empty(), "ohne Wasser wieder getrennt: %d ohne Strom" % danach)

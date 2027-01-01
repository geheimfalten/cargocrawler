extends RefCounted

## Zusätzliche Einbauten des Rätselschiffs.
## vorher() baut die Körper und Leitungen.
## nachher() verbindet sie mit dem fertigen Stellwerk.

const Automatikraum = preload("res://automatikraum.gd")

var _l: Level
var _z: Zusatznetz
var _auto: RefCounted
var _rng := RandomNumberGenerator.new()


func vorher(l: Level) -> void:
	_l = l
	_z = Zusatznetz.neu(l)
	_rng.seed = 11047

	_raum1()
	_raum2()
	_raum3()
	_raum4()
	_raum5()
	_raum6()
	_raum7()
	_raum8()
	_aussenweg()


func nachher() -> void:
	_z.anschliessen()
	_auto.anschliessen()

	var werk := _l.netz as Stellwerk

	# Nur die Lampen hinter der Bruchstelle hängen an dieser Dose.
	# V5 und der Luftaufbereiter bleiben unabhängig davon in Betrieb.
	var licht: Netz.Geraet = werk.geraete["d_licht5"]
	licht.braucht = {"strom": "d_licht5.r"}
	licht.licht = ["kuehl"]
	licht.folgt = _l._licht_folgt.bind(licht)

	# Der Eigenbau liefert 25 kW.
	# 12 + 10 kW Wasser, 2 kW Verteiler, 1 kW Reaktorpult.
	# Der Lastabwurf trifft zuerst Rechner und Schleuse.
	for name_: String in ["wasser_7a", "wasser_7b"]:
		var g: Netz.Geraet = werk.geraete[name_]
		werk.stellen(g, "Durchfluss", 2)

	# Der Notreaktor hat kein Kühlwasser. Er startet trotzdem und hält
	# gedrosselt 80, normal 40, unter voller Last 27 Sekunden.
	werk.kaltstart["notreaktor"] = true

	# In der Druckleitung am Ausleger ist nur noch ein Rest.
	# Ein offenes Leck braucht ihn in gut 30 Sekunden auf.
	werk.anlegen(werk.geraete["rr_sprit8"], "restdruck", {
		"vorrat": 40.0, "einstellungen": {},
	})

	_kernfach(werk)
	werk._alt = ""
	werk.rechnen()
	_lager()
	_etappe()


## Einzelnes Fach neben der Akkubank des Krans
func _kernfach(werk: Stellwerk) -> void:
	for n in _l.get_children():
		if n is Node3D and n.get_meta("was", "") == "rr_kernfach":
			var f := Steckfach.new()
			f.level = _l
			f.id = "batteriekern"
			f.transform = (n as Node3D).transform * Transform3D(Basis.IDENTITY, Vector3(0, -0.09, -0.15))
			_l.add_child(f)
			(werk.geraete["akku_3"] as Netz.Geraet).faecher.push_back(f)
			return


## Der Schacht ist so eng, dass niemand zwischen stehenden Blättern hindurchpasst. Klemmt etwas Schweres den Rotor fest,
## reißt er nach zwei Sekunden aus dem Lager und treibt lose im Schacht.
func _lager() -> void:
	var takt := Timer.new()
	takt.wait_time = 0.5
	takt.autostart = true
	_l.add_child(takt)
	var klemmt := {"mal": 0}
	takt.timeout.connect(func() -> void:
		var g: Netz.Geraet = _l.netz.geraete["rr_luefter"]
		klemmt.mal = int(klemmt.mal) + 1 if g.sperre == "blockiert" else 0
		if int(klemmt.mal) < 4:
			return
		takt.stop()
		for t: Zusatznetz.Teil in _z.teile:
			if t.name != "rr_luefter" or not is_instance_valid(t.rotor):
				continue
			for s in _l.cutter.fixed.duplicate():
				if s.node == t.rotor and s.task < 0:
					Fx.sparks(t.rotor.global_position, Vector3.BACK)
					_l.netz.gemeldet.emit("Der Rotor reißt aus dem Lager")
					_l.cutter.loosen(s, Vector3(0, 0, 0.4)))


## Etappe fuer den Playtest: Jeder Raum zaehlt, sobald man im naechsten steht, und der Zettel sagt, auf welchem Weg.
## Nach dem Frachtraum gibt es die erste Praemie, wer weitergeht, bekommt am Ende die zweite.
func _etappe() -> void:
	if Schichtzettel.erledigt("raetsel"):
		return
	var z := Schichtzettel.neu(_l, "raetsel", "Rätselschiff", 500)
	var werk := _l.netz as Stellwerk
	var in_ := func(raum: String) -> bool:
		return is_instance_valid(_l.player) and (_l.rooms[raum] as AABB).has_point(_l.player.com)
	z.schritt("Am Lüfter vorbei: mit etwas Schwerem blockieren oder den Rotor herausschneiden", in_.bind("maschine"), Callable(), 0, func() -> String:
		var g: Netz.Geraet = werk.geraete["rr_luefter"]
		if g.sperre != "":
			return "Rotor raus" if g.sperre == "Rotor fehlt" else g.sperre
		return "gegen den Wind" if g.laeuft else "ohne Strom")
	var leck := func() -> bool:
		return not _l.netz.lecks.values().any(func(x: Variant) -> bool: return is_instance_valid(x) and (_l.rooms["pumpen"] as AABB).grow(0.4).has_point((x as Node3D).global_position))
	z.schritt("Pumpenraum: das Leck stoppen", leck, Callable(), 0, func() -> String:
		return "Ventil zu" if not (werk.geraete["ventil"] as Netz.Geraet).an else "Leitung geflickt oder leer")
	z.schritt("Durch die verklemmte Tür in den Frachtraum", in_.bind("lade"), Callable(), 150, func() -> String:
		return "mit offenem Leck" if not leck.call() else "Leck war zu")
	for q: Array in [["hals", "An den Containern vorbei in den Halsgang"], ["kuehl", "Krankenstation: am Fels vorbei in den Kühlraum"], ["automatik", "Kühlraum: den Weg in den Automatikraum finden"],
			["leit", "Automatikraum: durch die Tür, die auf Bewegung zugeht"], ["bruecke", "Schleusenraum: Strom auf die Schleuse bringen, dann in die Brücke"]]:
		z.schritt(q[1], in_.bind(q[0]))
	z.schritt("Ausleger: den Bordcomputer in die Pfote bekommen", func() -> bool:
		return is_instance_valid(_l.player) and _l.player.held is Loot and (_l.player.held as Loot).id == "bordcomputer")


# --------------------------------------------------------------------
# Gemeinsame Bauhilfen
# --------------------------------------------------------------------

func _p(x: float, y: float, s: float) -> Vector3:
	return _l.plan.p(x, y, s)


func _xf(
	x: float,
	y: float,
	s: float,
	ry := 0.0,
	rx := 0.0,
	rz := 0.0
) -> Transform3D:
	var b := Basis.from_euler(
		Vector3(rx, ry, rz) * PI / 180.0
	)
	return Transform3D(b, _p(x, y, s))


func _fest(
	id: String,
	xf: Transform3D,
	raum: String,
	gross := Vector3.ONE
) -> Node3D:
	var n := _l.stueck(id, xf, gross, raum)
	_l.trag.tie(n, null, xf.origin)
	return n


func _lose(
	id: String,
	titel: String,
	kg: float,
	wert: int,
	xf: Transform3D,
	info := "",
	tempo := Vector3.ZERO
) -> Loot:
	var l := Loot.make(id, titel, kg, wert, info)
	l.transform = xf
	_l.add_child(l)
	l.linear_velocity = tempo
	return l


func _befestigt(
	id: String,
	titel: String,
	kg: float,
	wert: int,
	xf: Transform3D,
	halter: Array[Vector3],
	info: String
) -> Loot:
	var l := Loot.make(id, titel, kg, wert, info)
	l.is_module = true
	l.transform = xf

	for h: Vector3 in halter:
		var b := Basis(Vector3.UP, atan2(h.x, h.z))
		_l._halterung(l, xf * Transform3D(b, h), "halterung")

	_l.add_child(l)
	return l


func _bruch(
	von: String,
	nach: String,
	weg: Array[Vector3],
	fehlt: int,
	r := 0.04,
	medium := "strom"
) -> Netz.Strang:
	# Ein wirklich fehlendes Stück. Netz.bruchstelle() findet es
	# und Netz.flicken() setzt an derselben Stelle Ersatz ein.
	var s := _l.netz.strang(medium, von, nach, r)

	for k in range(weg.size() - 1):
		var a: Vector3 = weg[k]
		var b: Vector3 = weg[k + 1]
		var raum := _l.zwischenraum((a + b) * 0.5)

		s.wege.push_back([a, b])
		s.raeume.push_back(raum)

		if k == fehlt:
			s.bruch.push_back(k)
			s.teile.push_back(null)
		else:
			s.teile.push_back(
				_l.leitung(a, b, r, medium, false, raum)
			)

	return s


# --------------------------------------------------------------------
# 1 Gegenwind
# --------------------------------------------------------------------

func _raum1() -> void:
	_fest(
		"rr_schacht",
		_xf(0, 0, 13.6),
		"schacht",
		Vector3(1, 1, 0.8)
	)

	_z.luefter(
		"rr_luefter",
		"rr_luefter.strom",
		_p(0, 0, 11.8),
		Vector3.BACK,
		1.58,
		"schacht",
		"Schachtlüfter"
	)

	_z.kabel("d_luft.r", "rr_luefter.strom", [
		_p(-1.205, 1.25, 12.10),
		_p(-1.205, 1.25, 11.80),
		_p(-1.205, 0.63, 11.80),
		_p(-0.74, 0.63, 11.80),
	], 0.04)

	_lose(
		"rr_huellplatte", "Hüllenplatte", 14.0, 8,
		_xf(-0.12, 0.12, 10.1, 20, 18, 12),
		"Schwer genug, um den Rotor zu blockieren."
	)

	for q: Vector3 in [
		Vector3(-0.48, -0.42, 8.5),
		Vector3(0.42, 0.39, 9.1),
		Vector3(-0.3, 0.32, 7.25),
		Vector3(0.27, -0.34, 9.65),
	]:
		_lose(
			"splitter_1", "Metallsplitter", 0.7, 1,
			_xf(q.x, q.y, q.z, 42, 25, 16),
			"Eine scharfe Bruchkante."
		)


# --------------------------------------------------------------------
# 2 Funkenflug
# --------------------------------------------------------------------

func _raum2() -> void:
	_fest(
		"rr_rohrleck",
		_xf(-1.29, -0.05, 29.6),
		"pumpen"
	)

	# Die Pumpe ist um 90 Grad gedreht.
	# Der Ausgang zeigt in Richtung Bug.
	var weg: Array[Vector3] = [
		_p(-2.57, -1.04, 32.0),
		_p(-2.57, -1.04, 32.35),
		_p(-2.57, 0.48, 32.35),
		_p(-2.57, 0.48, 29.6),
		_p(-1.29, 0.48, 29.6),
		_p(-1.29, -0.05, 29.6),
		_p(-0.81, -0.05, 29.6),
		_p(-0.52, -0.05, 29.6),
	]

	var strang := _bruch(
		"pumpe.aus", "rr_leck2.ende",
		weg, 5, 0.065, "sprit"
	)

	# Das Netz übernimmt die Lebensdauer des Lecks.
	# Ventil schließen oder die Leitung flicken beendet den Strahl.
	_l.netz.lecks[strang] = Leck.neu(
		_l, weg[5], Vector3.RIGHT, "sprit"
	)

	var feuer := Feuer.bei(_l)

	for i in 25:
		var p := _p(
			_rng.randf_range(-1.05, 1.95),
			_rng.randf_range(-0.85, 1.03),
			_rng.randf_range(28.55, 31.55)
		)
		var v := Vector3(
			_rng.randf_range(-0.055, 0.09),
			_rng.randf_range(-0.04, 0.04),
			_rng.randf_range(-0.055, 0.055)
		)
		feuer.dazu(
			p, v, _rng.randf_range(0.035, 0.085), false
		)

	var halter: Array[Vector3] = [
		Vector3(-0.72, -0.82, 0),
		Vector3(-0.72, 0.82, 0),
		Vector3(0.72, -0.82, 0),
		Vector3(0.72, 0.82, 0),
	]
	_befestigt(
		"rr_klemmtuer", "Verklemmte Tür", 86.0, 25,
		_xf(0, -0.55, 33.97),
		halter,
		"Die Tür hängt noch an vier Halterungen."
	)


# --------------------------------------------------------------------
# 3 Schwerfracht
# --------------------------------------------------------------------

func _raum3() -> void:
	_lose(
		"ct_container_gelb", "Schwerfrachtcontainer",
		1400.0, 450,
		_xf(-0.3, 0.065, 48.2, 90),
		"Sechs Meter lang. Auf zwei Kufen."
	)

	_lose(
		"ct_container_blau", "Frachtcontainer",
		980.0, 310,
		_xf(-2.48, -0.38, 40.6),
		"Versiegelte Ladung."
	)
	_lose(
		"ct_container_rot", "Frachtcontainer",
		920.0, 290,
		_xf(2.42, 1.75, 40.6),
		"Der Verschluss ist unbeschädigt."
	)

	_lose(
		"frachtcontainer", "Kleiner Frachtcontainer",
		120.0, 65,
		_xf(1.95, -0.94, 42.55, 8),
		"Unverzurrt."
	)
	_lose(
		"frachtcontainer", "Kleiner Frachtcontainer",
		120.0, 65,
		_xf(2.75, -0.91, 38.55, 90),
		"Unverzurrt."
	)

	var kern := _lose(
		"batteriekern", "Batteriekern", 14.0, 90,
		_xf(1.12, -0.1, 37.9, 30, 20),
		"Passt in die Akkubank des Krans."
	)
	kern.is_module = true


# --------------------------------------------------------------------
# 4 Der Stein
# --------------------------------------------------------------------

func _raum4() -> void:
	_fest(
		"rr_bruchkranz",
		_xf(-3.52, 0.4, 64.1, -90),
		"kranken"
	)

	var spant := _l.stueck(
		"rr_klemmspant",
		_xf(1.36, -0.12, 64.9, 78, 0, 14),
		Vector3.ONE,
		"kranken"
	)

	_l.trag.tie(spant, null, _p(2.18, -1.68, 64.9))

	var fels_xf := _xf(-0.9, 0.3, 64.1, 40, 10)
	var mesh := load(
		"res://assets/meshes/asteroid_5.res"
	) as Mesh

	# Der Spind reicht von x = 2.95 bis x = 3.45.
	# Die äußerste Felskante endet 42 cm vor seiner Innenseite.
	var rechts := -INF
	for v: Vector3 in mesh.get_faces():
		rechts = maxf(rechts, (fels_xf.basis * (v * 0.62)).x)

	fels_xf.origin.x = 2.95 - 0.42 - rechts

	var fels := _l.stueck(
		"asteroid_5", fels_xf, Vector3.ONE * 0.62,
		"kranken"
	)

	# Kein zweiter Halt am Rumpf oder am Bruchkranz.
	_l.trag.tie(fels, spant, _p(1.38, 0.25, 64.85))

	_fest(
		"wr_blechfetzen_a",
		_xf(-3.2, 0.7, 61.8, -80, 0, 20),
		"kranken"
	)
	_fest(
		"wr_blechfetzen_b",
		_xf(-3.15, 0.5, 66.5, -100, 0, -15),
		"kranken"
	)

	_lose(
		"rr_felssplitter_a", "Felssplitter", 24.0, 4,
		_xf(2.1, -1.3, 61.35, 30)
	)
	_lose(
		"rr_felssplitter_b", "Felssplitter", 6.0, 1,
		_xf(-1.2, 0.9, 67.7, 25)
	)
	_lose(
		"h_sanitasche", "Sanitätstasche", 1.8, 18,
		_xf(0.9, -0.2, 67.1, 20, 20)
	)
	_lose(
		"k_nachttisch", "Nachttisch", 11.0, 5,
		_xf(2.4, -0.5, 66.7, 40, 30, 20)
	)


# --------------------------------------------------------------------
# 5 Blind
# --------------------------------------------------------------------

func _raum5() -> void:
	# V5.o4 liegt an der Backbordwand bei s = 81.348.
	# d_licht5.r zeigt von der Dose in Richtung Heck.
	# Das fehlende Stück sitzt vor der ersten Lampe.
	var weg: Array[Vector3] = [
		_p(-3.405, 0.7, 81.348),
		_p(-3.405, 1.45, 81.348),
		_p(-3.405, 1.45, 79.0),
		_p(-3.405, 1.45, 78.0),
		_p(-3.19, 1.19, 77.85),
		_p(-3.19, 1.19, 77.35),
		_p(-3.19, 1.19, 76.58),
		_p(-3.445, 1.13, 76.58),
		_p(-3.445, 1.13, 76.8),
	]
	_bruch("v5.o4", "d_licht5.r", weg, 4)

	_kisten()


func _kisten() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11

	var belegt: Array[AABB] = []

	# Die Türbereiche und der Tank bleiben frei.
	belegt.push_back(
		AABB(_p(1.32, -1.7, 82.78), Vector3(2.18, 2.19, 4.18))
	)
	belegt.push_back(
		AABB(_p(1.04, -1.7, 71.72), Vector3(2.25, 2.85, 1.32))
	)

	var offen := _xf(0.9, 0.4, 80.0)

	# Die offene Kiste erhält fünf Wände. Damit bleibt der Hohlraum
	# auch dann frei, wenn das Modell nur eine konvexe Form besitzt.
	var k := Loot.make(
		"rr_kuehlkiste_offen", "Offene Kühlkiste",
		12.0, 18, "Der Deckel fehlt."
	)
	k.transform = offen
	k.forms = _kistenformen()
	_l.add_child(k)

	belegt.push_back(
		AABB(offen.origin - Vector3(0.52, 0.42, 0.4),
			Vector3(1.04, 0.84, 0.8))
	)

	var nav := _lose(
		"navcomputer", "Navigationscomputer",
		9.0, 380,
		Transform3D(
			Basis.IDENTITY,
			offen.origin + Vector3(0, 0.035, 0)
		),
		"Rastet im Navigationsfach ein."
	)
	nav.is_module = true

	var modelle: Array[String] = [
		"rr_kuehlkiste",
		"rr_kuehlkiste",
		"rr_kuehlkiste_nein",
		"j_frachtkiste",
		"j_frachtkiste",
		"l_ladung",
		"j_munitionskiste",
	]

	var zahl := 0
	var versuche := 0

	while zahl < 45 and versuche < 12000:
		versuche += 1

		var id: String = modelle[rng.randi_range(0, modelle.size() - 1)]
		var mesh := load("res://assets/meshes/%s.res" % id) as Mesh

		var xf := _xf(
			rng.randf_range(-2.02, 2.95),
			rng.randf_range(-1.22, 1.13),
			rng.randf_range(72.5, 81.75),
			rng.randf_range(0, 360),
			rng.randf_range(-35, 35),
			rng.randf_range(-35, 35)
		)

		var box := (xf * mesh.get_aabb()).grow(0.065)

		if box.position.x < -2.47 or box.end.x > 3.27:
			continue
		if box.position.y < -1.59 or box.end.y > 1.46:
			continue
		if box.position.z < _p(0, 0, 82.12).z:
			continue
		if box.end.z > _p(0, 0, 72.05).z:
			continue

		var frei := true
		for alt: AABB in belegt:
			if box.intersects(alt):
				frei = false
				break

		if not frei:
			continue

		belegt.push_back(box)

		var kg := 12.0
		var wert := 18
		var titel := "Kühlkiste"

		if id == "l_ladung":
			kg = 48.0
			wert = 35
			titel = "Ladung"
		elif id == "j_frachtkiste":
			kg = 7.0
			wert = 12
			titel = "Frachtkiste"
		elif id == "j_munitionskiste":
			kg = 3.0
			wert = 8
			titel = "Kleine Kiste"

		var l := _lose(id, titel, kg, wert, xf)
		l.angular_velocity = Vector3(
			rng.randf_range(-0.035, 0.035),
			rng.randf_range(-0.035, 0.035),
			rng.randf_range(-0.035, 0.035)
		)

		zahl += 1


func _kistenformen() -> Array[Shape3D]:
	var out: Array[Shape3D] = []

	for q: Array in [
		[Vector3(0, -0.30, 0), Vector3(0.90, 0.06, 0.65)],
		[Vector3(-0.425, 0, 0), Vector3(0.05, 0.64, 0.65)],
		[Vector3(0.425, 0, 0), Vector3(0.05, 0.64, 0.65)],
		[Vector3(0, 0, -0.30), Vector3(0.80, 0.64, 0.05)],
		[Vector3(0, 0, 0.30), Vector3(0.80, 0.64, 0.05)],
	]:
		var mitte: Vector3 = q[0]
		var d: Vector3 = q[1]
		var e := AABB(mitte - d * 0.5, d)
		var pts := PackedVector3Array()

		for i in 8:
			pts.push_back(e.get_endpoint(i))

		var form := ConvexPolygonShape3D.new()
		form.points = pts
		out.push_back(form)

	return out


# --------------------------------------------------------------------
# 6 Wer zuckt, verliert
# --------------------------------------------------------------------

func _raum6() -> void:
	var tuer := _z.schleuse(
		"rr_tuer6",
		"rr_tuer6.strom",
		_p(0, -0.55, 91.9),
		Vector3.FORWARD,
		"automatik",
		"Tür zum Leitstand"
	)

	# Ohne Strom bleibt die anfangs offene Tür stehen.
	tuer.auf = 1.0

	# Beide Abgänge liegen elektrisch hinter derselben Bruchstelle
	# wie die Lampen im Kühlraum.
	_z.kabel("d_licht5.l", "rr_pc6.strom", [
		_p(-3.445, 1.13, 77.30),
		_p(-3.445, 1.33, 77.30),
		_p(-3.445, 1.33, 80.0),
		_p(-3.445, 1.33, 82.45),
		_p(-2.91, 1.33, 82.45),
		_p(-2.91, 1.33, 84.9),
		_p(-2.91, 1.33, 87.1),
		_p(-2.91, -0.10, 87.1),
	], 0.04)

	# Die Stromleitung der Tür verlässt den Raum an Steuerbord.
	_z.kabel("rr_pc6.strom", "rr_tuer6.strom", [
		_p(-2.91, -0.10, 87.24),
		_p(-2.91, 1.46, 87.24),
		_p(-0.45, 1.46, 87.24),
		_p(2.98, 1.46, 87.24),
		_p(4.10, 1.46, 87.24),
		_p(4.10, -1.10, 87.24),
		_p(4.10, -1.10, 89.5),
		_p(4.10, -1.10, 91.48),
		_p(2.85, -1.10, 91.48),
		_p(1.12, -1.10, 91.48),
		_p(1.12, 0.44, 91.48),
		_p(0.88, 0.44, 91.9),
	], 0.04)

	_auto = Automatikraum.neu(
		_l, _z, "automatik", "rr_pc6.strom"
	)

	_auto.rechner(
		"rr_pc6",
		_xf(-2.88, -0.89, 87.1, -90)
	)

	_auto.fuehler(
		"rr_fuehler6",
		"fuehler_bewegung",
		_xf(0, 0.85, 91.65, 180),
		[
			_p(-2.88, -0.1, 86.95),
			_p(-2.88, 1.20, 86.95),
			_p(-3.08, 1.20, 86.95),
			_p(-3.08, 1.20, 89.9),
			_p(-3.08, 1.20, 91.55),
			_p(0, 1.20, 91.55),
			_p(0, 0.98, 91.65),
		]
	)

	_auto.leuchte(
		"rr_warnung6",
		_xf(1.3, 0.8, 91.65, 180),
		[
			_p(-2.88, -0.1, 87.1),
			_p(-2.74, 1.02, 87.1),
			_p(-2.74, 1.02, 89.5),
			_p(-2.74, 1.02, 91.41),
			_p(1.3, 1.02, 91.41),
			_p(1.3, 0.97, 91.65),
		]
	)

	_auto.tuer(tuer, [
		_p(-2.88, -0.1, 87.1),
		_p(-2.69, 0.93, 87.1),
		_p(-2.69, 0.93, 89.4),
		_p(-2.69, 0.93, 91.32),
		_p(-0.91, 0.93, 91.32),
		_p(-0.91, 0.44, 91.9),
	])

	_auto.regel("rr_fuehler6", 0, "rr_tuer6", "Tür", 0)
	_auto.regel("rr_fuehler6", 0, "rr_warnung6", "Licht", 1)

	var eimer := _lose(
		"k_eimer", "Eimer", 1.2, 2,
		_xf(0.5, -0.2, 90.4, 0, 50, 30),
		"Ein leerer Blecheimer.",
		Vector3(-0.36, 0.035, 0.08)
	)
	eimer.angular_velocity = Vector3(0.13, 0.24, 0.09)

	_lose(
		"stuhl", "Stuhl", 7.0, 6,
		_xf(-1.8, -0.8, 89.1, 30, 40)
	)


# --------------------------------------------------------------------
# 7 Fünfundzwanzig Kilowatt
# --------------------------------------------------------------------

func _raum7() -> void:
	_lose(
		"ut_bordradio", "Bordradio", 6.0, 65,
		_xf(1.1, 7.3, 91.5, 35, 12),
		"Es rauscht."
	)

	_z.schleuse(
		"rr_schleuse7",
		"rr_schleuse7.strom",
		_p(0, 7.05, 87.0),
		Vector3.BACK,
		"schleuse",
		"Schleuse zur Brücke"
	)

	# Die Schleuse hängt am vorhandenen Netz der Akkubank.
	# Die Zwischendose hat keine eigene elektrische Last.
	_z.kabel("d_mitte7.o", "rr_schleuse7.strom", [
		_p(1.55, 6.81, 87.155),
		_p(1.55, 7.75, 87.155),
		_p(1.04, 7.75, 87.155),
		_p(1.04, 7.75, 87.0),
	], 0.04)

	# Von der letzten Stammdose zunächst zurück zum Steigschacht.
	# Die senkrechte Strecke liegt bei s = 95.2 innerhalb der Luke.
	var weg: Array[Vector3] = [
		_p(4.905, 2.50, 96.275),
		_p(4.905, 2.14, 96.275),
		_p(4.905, 2.14, 95.2),
		_p(3.0, 2.14, 95.2),
		_p(1.0, 2.14, 95.2),
		_p(0.47, 2.14, 95.2),
		_p(0.47, 3.85, 95.2),
		_p(0.47, 5.45, 95.2),
		_p(0.47, 6.25, 95.2),
		_p(-1.45, 6.25, 95.2),
		_p(-3.05, 6.25, 95.2),
		_p(-3.05, 6.25, 93.4),
		_p(-3.05, 6.25, 92.65),
		_p(-2.94, 6.42, 92.51),
		_p(-2.94, 6.42, 92.07),
		_p(-3.19, 6.42, 92.07),
		_p(-3.19, 6.70, 92.07),
		_p(-3.19, 6.70, 92.452),
		_p(-3.19, 7.007, 92.452),
	]

	_bruch("d9.u", "v7.u1", weg, 13, 0.045)


# --------------------------------------------------------------------
# 8 Am letzten Halter
# --------------------------------------------------------------------

func _raum8() -> void:
	var fuss := _l.stueck(
		"rr_ausleger_fuss",
		_xf(0, 7.15, 81.35, 180),
		Vector3.ONE,
		""
	)

	# Nur die unteren beiden Halter reichen noch bis zum Rumpf. Die abgerissenen oben gehören schon zum Modell des Fußes.
	for x: float in [-1.0, 1.0]:
		var halter := _l.stueck(
			"rr_halter_ganz",
			_xf(x, 6.2, 81.98, 180),
			Vector3.ONE,
			""
		)
		_l.trag.tie(halter, null, _p(x, 6.2, 82.3))
		_l.trag.tie(fuss, halter, _p(x, 6.2, 81.70))

	var vorher := fuss
	var felder: Array[Node3D] = []
	var s := 80.9

	for i in 4:
		var lang := 3.0 if i < 3 else 0.9
		var feld := _l.stueck(
			"rr_ausleger_feld",
			_xf(0, 7.15, s - lang * 0.5, 180),
			Vector3(1, 1, lang / 3.0),
			""
		)

		# Jedes Feld hängt ausschließlich am vorherigen Feld.
		_l.trag.tie(feld, vorher, _p(0, 7.15, s))
		felder.push_back(feld)
		vorher = feld
		s -= lang

	var kopf := _l.stueck(
		"rr_ausleger_kopf",
		_xf(0, 7.15, s - 0.8, 180),
		Vector3.ONE,
		""
	)
	_l.trag.tie(kopf, vorher, _p(0, 7.15, s))

	_ausleger_aufbauten(felder, kopf, s)
	_ausleger_leitung(felder)
	_bordcomputer(s)


func _ausleger_aufbauten(
	felder: Array[Node3D],
	kopf: Node3D,
	s: float
) -> void:
	for i in 2:
		var pos := 79.3 - i * 3.95
		var steg := _l.stueck(
			"tk_steg",
			_xf(0, 8.65, pos, 180),
			Vector3.ONE,
			""
		)
		_l.trag.tie(steg, felder[i], _p(0, 8.1, pos))

	var antenne := _l.stueck(
		"c_antennenreihe",
		_xf(0, 9.0, 72.7, 90),
		Vector3.ONE,
		""
	)
	_l.trag.tie(antenne, felder[2], _p(0, 8.13, 72.7))

	var turm := _l.stueck(
		"sensorturm",
		_xf(0, 10.7, s - 0.6, 180, 90),
		Vector3.ONE * 0.75,
		""
	)
	_l.trag.tie(turm, kopf, _p(0, 8.1, s - 0.6))

	var schirm := _l.stueck(
		"vm_parabol",
		_xf(0, 7.2, s - 2.05),
		Vector3.ONE * 0.8,
		""
	)
	_l.trag.tie(schirm, kopf, _p(0, 7.2, s - 1.55))

	var netz := _l.stueck(
		"s_staunetz",
		_xf(-0.9, 7.0, s - 0.5, 90),
		Vector3.ONE,
		""
	)
	_l.trag.tie(netz, kopf, _p(-0.98, 7.0, s - 0.5))


func _ausleger_leitung(felder: Array[Node3D]) -> void:
	var quelle := _l.netz.geraet(
		"rr_sprit8", "Druckleitung Ausleger"
	)
	quelle.gibt = {"sprit": "rr_sprit8.aus"}

	_z.kabel(
		"rr_sprit8.aus", "rr_sprit8.ende",
		[
			_p(1.55, 6.5, 82.25),
			_p(1.55, 6.5, 80.0),
			_p(1.55, 6.5, 77.0),
			_p(1.55, 6.5, 74.0),
			_p(1.55, 6.5, 71.0),
			_p(1.55, 6.5, 70.25),
		],
		0.10, "sprit"
	)

	# Das erste Stück gehört zum Rumpf, der Rest hängt an den Feldern.
	# Treibt der Ausleger davon, reißt die Leitung und drückt ihn weg.
	var strang: Netz.Strang = _l.netz.straenge[-1]
	for k in strang.teile.size():
		var a: Vector3 = strang.wege[k][0]
		if k == 0:
			_l.trag.tie(strang.teile[k], null, a)
			continue
		var mitte: Vector3 = (a + strang.wege[k][1]) * 0.5
		var i := int((80.9 - (_l.plan.mitte - mitte.z)) / 3.0)
		_l.trag.tie(
			strang.teile[k], felder[clampi(i, 0, 3)], mitte
		)

	for i in 4:
		var s := 79.8 - i * 2.7
		var schelle := _l.stueck(
			"rr_leitungsschelle",
			_xf(1.55, 6.5, s, 180),
			Vector3.ONE,
			""
		)
		_l.trag.tie(
			schelle, felder[mini(i, 3)],
			_p(1.12, 6.5, s)
		)


func _bordcomputer(s: float) -> void:
	var halter: Array[Vector3] = [
		Vector3(-0.31, -0.49, 0.23),
		Vector3(0.31, -0.49, 0.23),
		Vector3(-0.31, 0.49, 0.23),
		Vector3(0.31, 0.49, 0.23),
	]

	_befestigt(
		"bordcomputer", "Bordcomputer",
		24.0, 900,
		_xf(0, 6.95, s - 0.36),
		halter,
		"Vier Halterungen am Kopf des Auslegers."
	)


# --------------------------------------------------------------------
# Außenweg vom Bruchloch auf den Rücken
# --------------------------------------------------------------------

func _aussenweg() -> void:
	for s: float in [61.65, 66.55]:
		for y: float in [0.45, 2.35]:
			_fest(
				"rr_handlauf",
				_xf(-6.07, y, s, 0, 0, 90),
				""
			)

		_fest(
			"rr_handlauf",
			_xf(-5.27, 3.61, s, 0, 0, 45),
			""
		)

	for x: float in [-4.02, -2.05]:
		_fest(
			"rr_handlauf",
			_xf(x, 4.39, 66.55),
			""
		)

	for s: float in [68.05, 71.05, 74.05, 77.05, 80.05]:
		_fest(
			"rr_leine",
			_xf(-2.05, 4.52, s),
			""
		)

	for s: float in [67.5, 70.5, 73.5, 76.5, 79.5, 81.5]:
		_fest(
			"rr_haltebuegel",
			_xf(-2.05, 4.39, s),
			""
		)

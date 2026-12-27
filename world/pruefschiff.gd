class_name Pruefschiff
extends Werft
## Baut jedes Schiff aus tools/schiffbau.py, nicht nur das Pruefschiff. Schiff nach KONZEPT_MODULE.md: mehrere, auch schraege Rumpfteile, alle Modularten, jede Leitung von Anschluss zu Anschluss.
## Der Plan kommt aus tools/plan_pruefschiff.py, die Modularten aus data/module.json.
## - Kabelbaeume fuehren Strom und Daten zugleich: ein Schnitt trennt beides.
## - Rohre bestehen aus gebogenen Stuecken mit Muffen und haengen an Schellen.
## - Module haengen an Halterungen. Fehlt, woran eine Halterung sitzt, haelt sie nicht mehr.
## - Wird ein Modul ausgebaut, bleibt am offenen Rohr ein Leck.
## - Einstellungen und ihre Folgen rechnet das Stellwerk (world/stellwerk.gd), hier steht nur, wie sie aussehen.

const STAHL := Color("5d7480")
const ROHRSTANGE := Color("8f8d84")
const FARBE := {"kabel": Color("d9a92e"), "sprit": Color("c03a30"), "wasser": Color("2f7fb5")}

var arten := {}
var werk: Stellwerk
var einbau: Einbau
var dauer: Array = []          ## [Abschnitt, Millisekunden seit Programmstart bei seinem Ende]
var _feld := {}               ## Schwerkraft, Luftzug und Lampen, die eine Einstellung veraendert: Name -> Knoten
var _modul := {}              ## Name -> Knoten
var _enden: Array = []        ## [Strang, Stueck, Modulname]: offene Rohrenden nach dem Ausbau
var _kabel: Array = []        ## [Cable, Raeume]
var _sitz: Array = []         ## [Halterung, Loot, woran sie sitzt]
var _klemmen: Array = []      ## [Schelle, Ort]: ist sie weg, haengt das Kabel dort lose
var _naehte: Array = []       ## fuer die Pruefung: [Rohr oder Kabel, Anschluss, Ort]
var _buendel_teile := {}      ## Raum -> Teile, die gemeinsam gezeichnet werden


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	_dauer("Beginn")
	rng.seed = 73
	seed(73)
	_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	arten = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	for a in OS.get_cmdline_user_args(): # anderes Schiff nach derselben Bauweise ansehen: ort=pruefschiff plan=NAME
		if schiff == "pruefschiff" and a.begins_with("plan="):
			schiff = a.trim_prefix("plan=")
	plan = Bauplan.lade(schiff)
	trag = Tragwerk.new()
	trag.level = self
	werk = Stellwerk.new()
	netz = werk
	netz.level = self
	add_child(netz)
	werk.pultbild = Einstellpult.new()
	werk.pultbild.set("werk", werk)
	add_child(werk.pultbild)
	start = plan.v(plan.d.start)
	Builder.attrappen = false
	_roh_sammeln = true
	for d: Dictionary in plan.d.sektionen:
		var r := Rumpf.new()
		r.level = self
		r.name = d.name
		r.zw = d.zw
		r.plan = Bauplan.aus(d)
		r.lage = Transform3D(_basis(d.basis), plan.v(d.ort))
		rumpfe.push_back(r)
	rumpf = rumpfe[0]
	_dauer("Plan")
	_cells()
	_kaesten()
	_dauer("Raumkästen")
	for r in rumpfe:
		r.bauen()
	_dauer("Rumpf")
	_verbinden()
	for q: Dictionary in plan.d.balken:
		_balken(q)
	for q: Array in plan.d.boecke:
		var n := stueck("wr_tankbock", Transform3D(Basis.IDENTITY, plan.v(q)), Vector3.ONE, "")
		trag.tie(n, _spant(plan.v(q)), n.position - Vector3(0, 0.44, 0))
	_dauer("Balken")
	for q: Dictionary in plan.d.module:
		_modul_bauen(q)
	for q: Dictionary in plan.d.get("ausstellung", []):
		_ausstellen(q)
	_dauer("Module")
	for q: Dictionary in plan.d.rohre:
		_rohr(q)
	_dauer("Rohre")
	for q: Dictionary in plan.d.stuetzen:
		_stuetze(q)
	for q: Array in plan.d.durchfuehrungen:
		_durchfuehrung(q)
	for q: Array in plan.d.get("kappen", []):
		_blindkappe(q)
	_dauer("Schellen")
	for q: Dictionary in plan.d.kabel:
		_kabelbaum(q)
	for q: Dictionary in plan.d.paneele:
		_paneel(q)
	_dauer("Kabel")
	_einrichten()
	_lights()
	_dauer("Einrichtung")
	_umgebung()
	_shadow_walls()
	_dauer("Umgebung")
	var zusatz: RefCounted = null # eigene Einbauten eines Plans, etwa world/raetselbau.gd: vorher() stellt, nachher() schliesst an
	if plan.d.has("zusatz"):
		zusatz = (load("res://world/%s.gd" % plan.d.zusatz) as GDScript).new()
		zusatz.vorher(self)
	_dauer("Zusatzbau")
	_zusammen()
	_roh_sammeln = false
	_roh.clear()
	_dauer("Bündeln")
	sight = Sight.new()
	add_child(sight)
	sight.setup(self)
	sight.sun = _sun
	for r in rumpfe:
		if r.zw != "":
			for q: PackedVector3Array in r.luecken:
				sight.opened("", r.zw, q)
	_durchgaenge()
	for q: Array in _kabel: # Kabel laufen durch mehrere Raeume und schalten sich selbst, siehe _process
		for r: String in sight.things:
			(sight.things[r] as Array).erase(q[0])
	_dauer("Sicht")
	cutter = Cutter.new()
	cutter.level = self
	add_child(cutter)
	cutter.setup()
	handgeraete(schiff)
	lose_frei()
	_dauer("Schneiden")
	_netz()
	if zusatz:
		zusatz.nachher()
	if kran:
		kran.arm.enlist()
	_bordgeraete()
	_dauer("Netz")
	_sitze()
	_leicht()
	_dauer("Halterungen")
	Builder.attrappen = true
	build_ms = Time.get_ticks_msec() - t0

## Fernseher und Flaschenfueller haben ihr Verhalten von der Abbaustation. Je Schiff wirkt eines davon.
func _bordgeraete() -> void:
	if has_meta("abbau_teile"):
		return
	var teile := {}
	for g: Netz.Geraet in netz.geraete.values():
		var s: Stellwerk.Stellung = werk.stellungen.get(g.name)
		if s and s.artname in ["fernseher", "fueller"] and g.name == s.artname and g.node:
			teile[s.artname] = g.node
	if teile.is_empty():
		return
	var b := ship_box
	var m := b.get_center()
	var raum: AABB = rooms[plan.d.raeume[0][0]]
	# beide Aussenkameras auf der Sonnenseite
	teile["blicke"] = [Transform3D(), _blick(Vector3(m.x - b.size.x * 0.55, m.y + b.size.y * 0.75, b.position.z - b.size.z * 0.12), m), _blick(Vector3(m.x - b.size.x * 0.45, m.y + b.size.y * 0.5, b.end.z + b.size.z * 0.28), m + Vector3(0, 0, b.size.z * 0.2)),
		_blick(raum.position + raum.size * Vector3(0.5, 0.93, 0.05), raum.get_center() - Vector3(0, raum.size.y * 0.25, 0))]
	var n: Node = (load("res://world/abbau_innen.gd") as GDScript).new()
	n.set("level", self)
	n.set("teile", teile)
	n.set("werk", werk)
	add_child(n)


static func _blick(von: Vector3, nach: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(nach - von, Vector3.UP), von)


## Wie lange jeder Abschnitt des Aufbaus dauert, gelesen von tools/raetselbild.gd.
func _dauer(was: String) -> void:
	dauer.push_back([was, Time.get_ticks_msec()])


## Truemmerfeld ohne Teile, die im Schiff stecken.
func _umgebung() -> void:
	var vorher := get_children()
	_space()
	for n in get_children():
		if vorher.has(n) or not n is Node3D or n is MultiMeshInstance3D or n is Light3D:
			continue
		var gross := 1.0
		for m in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
			if (m as MeshInstance3D).mesh:
				gross = maxf(gross, (m as MeshInstance3D).mesh.get_aabb().size.length() * 0.5 * (n as Node3D).scale.x)
		if ship_box.grow(gross + 2.0).has_point((n as Node3D).position):
			remove_child(n)
			n.queue_free()


## Was drinnen liegt, wirft keinen Sonnenschatten und wird aus der Ferne nicht gezeichnet.
func _leicht() -> void:
	for q: Array in _kabel:
		var mi: MeshInstance3D = (q[0] as Cable)._mi
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 32.0
	var innen: Array[MeshInstance3D] = []
	for r: String in sight.things:
		if rooms.has(r) and not r.begins_with("tuer"):
			for n: Variant in sight.things[r]:
				if n is MeshInstance3D:
					innen.push_back(n)
				elif n is StaticBody3D and not rooms.has(String(n.name)):
					for c in (n as Node).get_children():
						if c is MeshInstance3D:
							innen.push_back(c)
	for l in Loot.all:
		if sight.room_at(l.position) != "":
			innen.push_back(l.mesh_i)
	for mi in innen:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.visibility_range_end == 0.0:
			mi.visibility_range_end = 40.0


static func _basis(b: Array) -> Basis:
	return Basis(Vector3(b[0][0], b[1][0], b[2][0]), Vector3(b[0][1], b[1][1], b[2][1]), Vector3(b[0][2], b[1][2], b[2][2]))


# --- Raeume und Rumpf ------------------------------------------------------------------------------------

func _cells() -> void:
	for q: Array in plan.d.raeume:
		_q(q, 2, q[0], q[8])
	for k in plan.d.tueren.size():
		_q(plan.d.tueren[k], 0, "tuer_%d" % k, "tuer")
	for q: Array in plan.d.oeffnungen:
		_q(q, 1, q[0], "tuer", RICHTUNG[q[7]])
	ship_box = AABB(plan.p(0, 0, 20), Vector3.ZERO)
	for r in rumpfe:
		var b := AABB(r.lage.origin, Vector3.ZERO)
		for q: Array in r.plan.d.form:
			for x: float in [-1.0, 1.0]:
				for y: float in [-1.0, 1.0]:
					b = b.expand(r.ort(r.plan.p(x * float(q[1]), float(q[4]) + y * float(q[2]), q[0])))
		ship_box = ship_box.merge(b)
		if r.zw == "":
			continue
		_cell(r.zw, b.position, b.end, "zw")
		cells[-1].frei = true
		cells[-1].rumpf = r


func _kaesten() -> void:
	var innen: Array[Builder.Cell] = []
	for c in cells:
		if not c.frei:
			innen.push_back(c)
	var none: Array[Builder.Cell] = []
	for c in innen:
		add_child(Builder.build(c, Builder.faces(innen, c, none), -1.0, rng, walls))
	var aussen: Array[Builder.Cell] = []
	for q: Array in plan.d.kaesten:
		var b := plan.box(q)
		aussen.push_back(Builder.Cell.new("kasten_%d" % aussen.size(), b.position, b.end, "kasten"))
	for k in aussen.size():
		var n0 := walls.size()
		var h := Builder.build(aussen[k], Builder.faces(aussen, aussen[k], innen), 1.0, rng, walls)
		var r: String = "zw_" + String(plan.d.kaesten[k][6])
		h.set_meta("raum", r)
		for i in range(n0, walls.size()):
			walls[i].raum = r
		add_child(h)


func _teil_von(name_: String) -> Rumpf:
	for r in rumpfe:
		if r.name == name_:
			return r
	return null


## Naechster Spant irgendeiner Sektion, in deren Naehe der Punkt liegt.
func _spant(at: Vector3, name_ := "") -> Node3D:
	var best: Node3D = null
	var bd := INF
	for r in rumpfe:
		if name_ != "" and r.name != name_:
			continue
		var q := r.lage.affine_inverse() * at
		var n := r.naechster(q)
		if n and n.position.distance_to(at) < bd:
			bd = n.position.distance_to(at)
			best = n
	return best


## Rumpfteile haengen an ihren Nachbarn: Ausleger am Rumpf, Gondeln an den Auslegern, das Tankgestell unter dem Bauch.
func _verbinden() -> void:
	for q: Array in plan.d.get("fugen", []): # [Teil, Spant 0 oder -1, Nachbar, Kragen, offen]
		var r := _teil_von(q[0])
		var s: float = r.plan.spanten[q[1]]
		for t in 4:
			var v: Node3D = r.spanten[s][t]
			if v:
				trag.tie(v, _spant(v.position, q[2]), v.position)
		if q[3]: # Kragen, wo der Ausleger in den Nachbarn greift
			var f := r.plan.form(s)
			var k := MeshKit.new()
			k.mat(STAHL, 0.55, 0.45)
			var ende: float = r.plan.kanten[q[1]]
			var a := MeshKit.round_rect(f[0] * 2.0 + 0.5, f[1] * 2.0 + 0.5, 0.45, 3)
			var i := MeshKit.round_rect(f[0] * 2.0 + 0.02, f[1] * 2.0 + 0.02, 0.36, 3)
			k.frame(a, i, 0.22)
			k.mat(Bauplan.ORANGE, 0.3, 0.55)
			for z in 12:
				var w := TAU * (z + 0.5) / 12.0
				var e := Vector2(cos(w) * (f[0] + 0.13), sin(w) * (f[1] + 0.13)).clamp(Vector2(-f[0] - 0.13, -f[1] - 0.13), Vector2(f[0] + 0.13, f[1] + 0.13))
				k.bolt(Vector3(e.x, e.y, 0.11 if q[1] == 0 else -0.11), Vector3.BACK if q[1] == 0 else Vector3.FORWARD, 0.045)
			var n := teil(k, r.plan.p(0, 0, ende), "kragen", "", null, null, r.lage)
			trag.tie(n, r.viertel_bei(s, r.plan.p(1, 1, s)), n.position)
	for q: Array in plan.d.verbinder: # orange Halterungen zwischen Bauch und Tankgestell
		var a := plan.v(q)
		var b := plan.v(q, 3)
		var l := a.distance_to(b)
		var n := stueck("f_halter_96", Transform3D(MeshKit.basis_y(b - a), (a + b) * 0.5), Vector3(1, l / 0.96, 1), "", "raumhalter")
		trag.tie(n, _spant(a, q[6]), a)
		trag.tie(n, _spant(b, q[7]), b)


## Oeffnungen zwischen den Zwischenraeumen: hier sieht man hindurch.
func _durchgaenge() -> void:
	for q: Array in plan.d.get("fugen", []):
		if not q[4]:
			continue
		var r := _teil_von(q[0])
		var s: float = r.plan.kanten[q[1]]
		var f := r.plan.form(s)
		var g := PackedVector3Array()
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			g.push_back(r.ort(r.plan.p(e.x * f[0] * 0.95, e.y * f[1] * 0.95, s)))
		sight.opened(r.zw, _teil_von(q[2]).zw, g)


# --- Module ----------------------------------------------------------------------------------------------

## Steckbrief der Ausfuehrung: die Modulart, ueberschrieben mit dem, was an dieser Variante anders ist.
func _ausf(q: Dictionary) -> Dictionary:
	if q.has("entwurf"): # Ausstellungsstueck ohne Steckbrief
		return q.entwurf
	var a: Dictionary = arten[q.art]
	return a.merged(a.varianten[q.variante], true) if q.get("variante", "") != "" else a


func _modul_bauen(q: Dictionary) -> void:
	var a := _ausf(q)
	var xf := Transform3D(_basis(q.basis), plan.v(q.p))
	if a.bau == "kran" or q.get("leer", false): # leer: Platz mit Leitungen, das Modul fehlt noch (world/einbau.gd)
		return
	var raum: String = q.raum
	if a.bau == "fest":
		var n := stueck(a.modell, xf, Vector3.ONE, raum, "", true, Look.variant(0.9).duplicate())
		_modul[q.name] = n
		return
	var l := Loot.make(a.modell, q.titel, a.kg, int(a.wert), "Zerlegen: " + ", ".join(PackedStringArray(a.zerlegen)) + ".")
	l.is_module = true
	l.look = Look.stoff(a.modell, 1.0).duplicate()
	l.transform = xf
	for e: Array in a.halter:
		var c := Vector3(e[0], e[1], e[2])
		_halterung(l, xf * Transform3D(Basis(Vector3.UP, atan2(c.x, c.z)), c), "halterung", 1.0 if a.kg < 100 else 1.7)
	add_child(l)
	l.came_loose.connect(func(x: Loot) -> void: module_loose.emit(x))
	_modul[q.name] = l


## Ausstellungsstueck auf einem Sockel. Das Schild nennt Linie, Typ, Gewicht und Preis.
func _ausstellen(q: Dictionary) -> void:
	var a := _ausf(q)
	var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(q.ry)), plan.v(q.p))
	var unten := Vector3(xf.origin.x, float(q.boden) + float(q.sockel) * 0.5, xf.origin.z)
	var b := maxf(0.7, float(q.masse[0]) * 0.8)
	var t := maxf(0.6, float(q.masse[2]) * 0.75)
	var k := MeshKit.new()
	k.mat(STAHL, 0.5, 0.5).box(Vector3(b, q.sockel, t), 0.02)
	var vorn := -maxf(t * 0.5 + 0.16, float(q.masse[2]) * 0.5 + 0.12) # Schildpult vor dem Stueck
	k.mat(STAHL, 0.5, 0.5).box(Vector3(0.1, 0.1, absf(vorn) - t * 0.5 + 0.1), 0.01, Vector3(0, 0.05 - float(q.sockel) * 0.5, (vorn - t * 0.5) * 0.5))
	k.push(Vector3(0, 0.2 - float(q.sockel) * 0.5, vorn), Vector3(35, 0, 0))
	k.mat(Color("d8d2bd"), 0.0, 0.7).box(Vector3(0.96, 0.32, 0.03), 0.006)
	k.push(Vector3(0, 0, -0.0165), Vector3(0, 180, 0)).mat(Color("1d2225"), 0.0, 0.8)
	var titel: String = String(a.get("linie", "Standard")).to_upper().replace("Ä", "AE")
	k.push(Vector3(0, 0.075, 0)).label(titel, 0.075).pop()
	k.push(Vector3(0, -0.02, 0)).label(String(a.titel if q.has("entwurf") else arten[q.art].titel).to_upper().replace("Ü", "UE").replace("Ä", "AE").replace("Ö", "OE"), 0.045).pop()
	k.push(Vector3(0, -0.1, 0)).label("%d KG  %d CR" % [roundi(a.kg), roundi(a.wert)], 0.045).pop()
	k.pop()
	k.pop()
	var s := teil(k, Vector3.ZERO, "laengstraeger", q.raum, null, Look.variant(0.6), Transform3D(xf.basis, unten))
	trag.tie(s, null, unten)
	var l := Loot.make(a.modell, a.titel, a.kg, int(a.wert), a.get("info", "Standardmodell."))
	l.is_module = true
	l.look = Look.stoff(a.modell, 1.0).duplicate()
	(l.look as ShaderMaterial).set_shader_parameter("glow_boost", 1.8)
	l.transform = xf
	for x: float in [-1.0, 1.0]:
		_halterung(l, Transform3D(xf.basis, unten + xf.basis * Vector3(x * b * 0.42, float(q.sockel) * 0.5, 0)), "halterung")
	add_child(l)
	l.came_loose.connect(func(z: Loot) -> void: module_loose.emit(z))


func _halterung(l: Loot, xf: Transform3D, id: String, gross := 1.0) -> void:
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % id)
	m.material_override = Look.variant(2.0)
	m.transform = xf.scaled_local(Vector3.ONE * gross)
	add_child(m)
	l.mounts.push_back(m)
	brackets.push_back({"node": m, "loot": l, "heat": 0.0})


## Merkt sich, woran jede Halterung sitzt: an einem Balken, Huellenfeld oder Bock. An der Raumwand haelt sie die Wand.
func _sitze() -> void:
	for q in brackets:
		var at: Vector3 = (q.node as Node3D).global_position
		if _an_wand(at):
			continue
		var an := _halt_bei(at)
		if an == null:
			push_warning("Halterung ohne Halt: %s" % (q.loot as Loot).title)
		_sitz.push_back([q.node, q.loot, an, _weite(an, at) + 0.06])


func _an_wand(at: Vector3) -> bool:
	for c in cells:
		if not c.frei and c.box.grow(0.05).has_point(at) and not c.box.grow(-0.35).has_point(at):
			return true
	return false


func _weite(n: Node3D, at: Vector3) -> float:
	for s in cutter.fixed:
		if s.node == n:
			return at.distance_to(at.clamp(s.box.position, s.box.end))
	return 0.0


func _halt_bei(at: Vector3, weit := 0.55) -> Node3D:
	var best: Node3D = null
	var bd := weit
	for s in cutter.fixed:
		if not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or String(s.node.get_meta("was", "")).get_slice("_", 0) in ["leitung", "stecker", "schelle", "blindkappe", "durchfuehrung"]:
			continue
		var d := at.distance_to(at.clamp(s.box.position, s.box.end))
		if d < bd:
			bd = d
			best = s.node
	return best


## Paneel vor einer Leitung: zwei Schienen an der Wand, darauf das loesbare Blech mit vier Schnellverschluessen.
func _paneel(q: Dictionary) -> void:
	var aus := Vector3(q.aussen[0], q.aussen[1], -float(q.aussen[2]))
	var x := Vector3(q.laengs[0], q.laengs[1], -float(q.laengs[2]))
	var andersrum := (-aus).cross(x).y < -0.5 # Schrift aufrecht: dann zeigt der Pfeil des gespiegelten Paneels in Fliessrichtung
	if andersrum:
		x = -x
	var b := Basis(x, (-aus).cross(x), -aus)
	var xf := Transform3D(b, plan.v(q.p))
	var k := MeshKit.new()
	k.mat(STAHL, 0.5, 0.55)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(1.48, 0.03, float(q.tief) - 0.03), 0.006, Vector3(0, s * 0.215, float(q.tief) * 0.5 + 0.015))
		k.box(Vector3(1.48, 0.07, 0.025), 0.005, Vector3(0, s * 0.2, 0.035))
	_merken(teil(k, Vector3.ZERO, "paneelrahmen", q.r, null, Look.variant(0.9), xf), q.r)
	var id := "rt_paneel_" + String(q.m) + ("_r" if andersrum else "")
	var l := Loot.make(id, "Paneel " + String(q.nr), 6.0, 18, "Dahinter läuft Leitung %s. Vier Schnellverschlüsse halten es." % q.nr)
	l.is_module = true
	l.transform = xf
	if q.fehlt: # liegt schon lose im Raum, die Leitung ist zu sehen
		l.position += aus * 1.1 - Vector3(0, 0.5, 0)
		l.rotate(Vector3(0.3, 1, 0.2).normalized(), 0.7)
		add_child(l)
		return
	for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_halterung(l, xf * Transform3D(Basis.IDENTITY, Vector3(e.x * 0.68, e.y * 0.19, 0.0)), "rt_verschluss")
	add_child(l)
	_modul["paneel_%d" % _modul.size()] = l


# --- Balken, Schellen, Durchfuehrungen --------------------------------------------------------------------

func _merken(n: Node3D, raum: String) -> void:
	if not _buendel_teile.has(raum):
		_buendel_teile[raum] = []
	_buendel_teile[raum].push_back(n)


func _raum(at: Vector3) -> String:
	var r := zwischenraum(at)
	return r


func _balken(q: Dictionary) -> void:
	var a := plan.v(q.a)
	var b := plan.v(q.b)
	var c := (a + b) * 0.5
	var k: MeshKit
	if q.rund: # Geruestrohr mit Kupplungen an den Enden
		k = MeshKit.new()
		k.mat(ROHRSTANGE, 0.6, 0.5).tube(PackedVector3Array([a - c, b - c]), float(q.w) * 0.5, 10)
		k.mat(Color("7a5038"), 0.5, 0.7)
		for z: float in [0.12, 0.88]:
			k.push_dir(a.lerp(b, z) - c, b - a).cyl(float(q.w) * 0.85, 0.09, 8).pop()
	else:
		k = Bauplan.traeger(a, b, q.w, q.h, c, STAHL)
	var raum := "" if q.sek == "kiel" else _raum(c)
	var n := teil(k, c, "laengstraeger", raum)
	_merken(n, raum)
	if q.sek != "":
		for e: Vector3 in [a, b]:
			trag.tie(n, _spant(e, q.sek), e)
	else:
		for e: Vector3 in [a, b]:
			trag.tie(n, null, e)


## Schelle um die Leitung und Strebe bis zur Wand oder zum Spant.
func _stuetze(q: Dictionary) -> void:
	var p := plan.v(q.p)
	var an := plan.v(q.an)
	var d := Vector3(q.dir[0], q.dir[1], q.dir[2])
	var hin := an - p
	var l := hin.length()
	hin = hin - d * hin.dot(d)
	if hin.length() < 0.001: # der Halt liegt genau in Laufrichtung: irgendeine Querrichtung
		hin = d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT)
	hin = hin.normalized()
	var r: float = q.r
	var xf := Transform3D(Basis(d, -hin, d.cross(-hin)).orthonormalized(), p) # x laengs, -y zur Wand
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 0, 90))
	k.mat(Color("283436"), 0.05, 0.8).lathe(PackedVector2Array([Vector2(r + 0.002, -0.022), Vector2(r + 0.014, -0.022), Vector2(r + 0.014, 0.022), Vector2(r + 0.002, 0.022), Vector2(r + 0.002, -0.022)]), 16)
	k.mat(Color("879391"), 0.75, 0.4).lathe(PackedVector2Array([Vector2(r + 0.012, -0.016), Vector2(r + 0.024, -0.016), Vector2(r + 0.024, 0.016), Vector2(r + 0.012, 0.016), Vector2(r + 0.012, -0.016)]), 16)
	k.pop()
	k.mat(STAHL, 0.55, 0.5)
	var ziel := xf.affine_inverse() * an
	var fuss := Vector3(0, -r - 0.012, 0)
	var strebe := Bauplan.traeger(fuss, ziel, 0.034, 0.05, Vector3.ZERO, STAHL)
	k.add_kit(strebe)
	if q.kabel: # Pritsche: gelochte Rinne unter dem Kabel
		for z in 3:
			k.box(Vector3(0.05, 0.012, 0.13), 0.002, Vector3((z - 1) * 0.13, -r - 0.018, 0))
		for z: float in [-1.0, 1.0]:
			k.box(Vector3(0.44, 0.04, 0.01), 0.002, Vector3(0, -r - 0.006, z * 0.066))
	var n := teil(k, Vector3.ZERO, "schelle", q.raum, null, Look.variant(0.9), xf)
	_merken(n, q.raum)
	trag.tie(n, _spant(an, q.sek) if q.sek != "" else null, an)
	if q.kabel:
		_klemmen.push_back([n, p])
	else:
		for z: Array in _rohrteile:
			if (z[1] as Vector3).distance_to(p) < 4.0 and Geometry3D.get_closest_point_to_segment(p, z[1], z[2]).distance_to(p) < 0.12:
				trag.tie(z[0], n, p)
				break


func _durchfuehrung(q: Array) -> void:
	var at := plan.v(q)
	var r: float = q[6]
	var haut: bool = q[7] == "haut"
	var b := MeshKit.basis_y(Vector3(q[3], q[4], q[5]))
	var k := MeshKit.new()
	var a := r + 0.075
	var h := 0.24 if haut else 0.2
	for z: float in [-1.0, 1.0]:
		k.mat(Color("5d7480"), 0.55, 0.5).lathe(PackedVector2Array([Vector2(r + 0.02, z * h - 0.02), Vector2(a, z * h - 0.02), Vector2(a, z * h + 0.02), Vector2(r + 0.02, z * h + 0.02), Vector2(r + 0.02, z * h - 0.02)]), 18)
		k.mat(Color("1d2225"), 0.0, 0.8).lathe(PackedVector2Array([Vector2(r + 0.003, z * h - 0.028), Vector2(r + 0.026, z * h - 0.028), Vector2(r + 0.026, z * h + 0.028), Vector2(r + 0.003, z * h + 0.028), Vector2(r + 0.003, z * h - 0.028)]), 16)
		for w in 6:
			var e := TAU * w / 6.0
			k.mat(Color("aab0ac"), 0.8, 0.35).bolt(Vector3(cos(e) * (a - 0.022), z * (h + 0.02), sin(e) * (a - 0.022)), Vector3.UP * z, 0.009)
	k.mat(Color("39444a"), 0.5, 0.5).lathe(PackedVector2Array([Vector2(r + 0.02, -h), Vector2(r + 0.045, -h), Vector2(r + 0.045, h), Vector2(r + 0.02, h), Vector2(r + 0.02, -h)]), 16)
	var raum: String = "" if haut else (String(q[7]) if q[7] != "" else _raum(at + b.y * 0.3))
	var n := teil(k, Vector3.ZERO, "durchfuehrung", raum, null, Look.variant(1.2), Transform3D(b, at))
	_merken(n, raum)
	trag.tie(n, null, at)


## Verschlusskappe auf einem Anschluss, an dem nichts haengt.
func _blindkappe(q: Array) -> void:
	if q[6] == "kabel":
		return # leere Stopfbuchsen sind von sich aus geschlossen
	var n := Vector3(q[3], q[4], q[5])
	var at := plan.v(q) + n * 0.022
	var k := MeshKit.new()
	k.mat(FARBE[q[6]].darkened(0.3), 0.4, 0.5).cyl(0.125, 0.04, 20)
	k.mat(Color("d9a92e"), 0.2, 0.6).push(Vector3(0, 0.026, 0)).cyl(0.05, 0.02, 6).pop()
	var t := teil(k, Vector3.ZERO, "blindkappe", q[7], null, Look.variant(1.0), Transform3D(MeshKit.basis_y(n), at))
	trag.tie(t, null, at)


# --- Rohre -----------------------------------------------------------------------------------------------

var _rohrteile: Array = []    ## [Knoten, von, bis]


## Rohr mit Boegen an den Ecken, geteilt an Waenden und alle paar Meter.
func _rohr(q: Dictionary) -> void:
	var r: float = q.r
	var pts: Array[Vector3] = []
	for e: Array in q.weg:
		pts.push_back(plan.v(e))
	var s := netz.strang(q.m, q.a, q.b, r)
	# Punktfolge mit gerundeten Ecken
	var lauf: Array[Vector3] = [pts[0]]
	for i in range(1, pts.size() - 1):
		var u := (pts[i] - pts[i - 1])
		var w := (pts[i + 1] - pts[i])
		var winkel := u.angle_to(w)
		var d := minf((r * 2.6 + 0.02) * tan(winkel * 0.5), minf(u.length(), w.length()) * 0.48)
		var a := pts[i] - u.normalized() * d
		var b := pts[i] + w.normalized() * d
		var n := maxi(2, ceili(winkel / 0.3))
		for z in n + 1:
			var t := float(z) / n
			lauf.push_back(a.lerp(pts[i], t).lerp(pts[i].lerp(b, t), t))
	lauf.push_back(pts[-1])
	# Teilen: wo sich der Raum aendert und nach hoechstens 3.4 m
	var stueck_: Array[Vector3] = [lauf[0]]
	var teile: Array = []
	var lang := 0.0
	for i in range(1, lauf.size()):
		var a := stueck_[-1]
		var b := lauf[i]
		var schritte := maxi(1, int(a.distance_to(b) / 0.1))
		var ra := _raum(a.lerp(b, 0.02))
		for z in range(1, schritte + 1):
			var c := a.lerp(b, float(z) / schritte)
			var rc := _raum(c)
			var schnitt := rc != ra and rc != "" and ra != "" or lang + stueck_[-1].distance_to(c) > 3.4
			if schnitt and stueck_[-1].distance_to(c) + lang > 0.3 and c.distance_to(b) > 0.12:
				stueck_.push_back(c)
				teile.push_back(stueck_)
				stueck_ = [c]
				lang = 0.0
			ra = rc
		lang += stueck_[-1].distance_to(b)
		if stueck_[-1].distance_to(b) > 0.001:
			stueck_.push_back(b)
	if stueck_.size() > 1:
		teile.push_back(stueck_)
	var vor: Node3D = null
	for i in teile.size():
		var w: Array[Vector3] = []
		w.assign(teile[i])
		var mitte := w[w.size() / 2] if w.size() > 2 else (w[0] + w[1]) * 0.5
		var raum := _raum(mitte)
		var n := _rohrstueck(w, r, q.m, raum, i == 0, i == teile.size() - 1)
		s.wege.push_back([w[0], w[-1]])
		s.raeume.push_back(raum)
		s.teile.push_back(n)
		if vor:
			trag.tie(n, vor, w[0])
		for z in w.size() - 1:
			_rohrteile.push_back([n, w[z], w[z + 1]])
		vor = n
	trag.tie(s.teile[0], null, pts[0])
	trag.tie(s.teile[-1], null, pts[-1])
	_enden.push_back([s, 0, String(q.a).get_slice(".", 0)])
	_enden.push_back([s, -1, String(q.b).get_slice(".", 0)])
	_naehte.push_back([q.a, pts[0]])
	_naehte.push_back([q.b, pts[-1]])


func _rohrstueck(w: Array[Vector3], r: float, medium: String, raum: String, anfang: bool, ende: bool) -> Node3D:
	var c := Vector3.ZERO
	for q in w:
		c += q / w.size()
	var k := MeshKit.new()
	var col: Color = Bauplan.MEDIEN[medium][1]
	var pts := PackedVector3Array()
	for q in w:
		pts.push_back(q - c)
	# ungerade Seitenzahl: sonst liegen Ecken genau in der Mittelebene, und ein Schnitt der Laenge nach bleibt offen
	k.mat(col, 0.15, 0.5).tube(pts, r, 13)
	for z: Array in [[pts[0], (pts[1] - pts[0]).normalized(), anfang], [pts[-1], (pts[-2] - pts[-1]).normalized(), ende]]:
		if z[2]: # Flansch am Anschluss
			k.mat(Color("39444a"), 0.6, 0.45).push_dir(z[0] + z[1] * 0.024, z[1]).cyl(r + 0.062, 0.044, 17).pop()
			for e in 6:
				var a := TAU * e / 6.0
				k.push_dir(z[0], z[1]).mat(Color("aab0ac"), 0.8, 0.35).bolt(Vector3(cos(a) * (r + 0.042), 0.045, sin(a) * (r + 0.042)), Vector3.UP, 0.009).pop()
		else: # Muffe
			k.mat(col.darkened(0.35), 0.4, 0.5).push_dir(z[0] + z[1] * 0.035, z[1]).cyl(r * 1.24, 0.07, 13).pop()
	var n := teil(k, c, "leitung_" + medium, raum, null, Look.variant(0.9))
	n.set_meta("fest", true)
	return n


# --- Kabelbaeume -----------------------------------------------------------------------------------------

## Kabel durch alle Schellen. Hoechstens 48 Stuetzpunkte, so viele fasst das Modell.
static func _strang_kabel(weg: PackedVector3Array, r: float) -> Cable:
	var c := Cable.new()
	c.radius = r
	var total := 0.0
	for k in weg.size() - 1:
		total += weg[k].distance_to(weg[k + 1])
	var teilung := PackedInt32Array()
	var schritt := 0.17
	while true:
		teilung.clear()
		var summe := 1
		for k in weg.size() - 1:
			teilung.push_back(maxi(1, roundi(weg[k].distance_to(weg[k + 1]) / schritt)))
			summe += teilung[-1]
		if summe <= Cable.MAX or schritt > 3.0:
			break
		schritt *= 1.08
	for k in weg.size() - 1:
		var d := weg[k].distance_to(weg[k + 1])
		for i in teilung[k]:
			var u := float(i) / teilung[k]
			var bauch := Vector3.DOWN * sin(PI * u) * d * 0.02
			c._add(weg[k].lerp(weg[k + 1], u) + bauch, i == 0)
			c.rest.push_back(d * 1.012 / teilung[k])
	c._add(weg[-1], true)
	return c


func _kabelbaum(q: Dictionary) -> void:
	var weg := PackedVector3Array()
	for e: Array in q.weg:
		weg.push_back(plan.v(e))
	var straenge: Array[Netz.Strang] = []
	for m: String in ["strom", "daten"]:
		var s := netz.strang(m, q.a, q.b, q.r)
		for k in weg.size() - 1:
			s.wege.push_back([weg[k], weg[k + 1]])
			s.raeume.push_back(_raum((weg[k] + weg[k + 1]) * 0.5))
			s.teile.push_back(self) # das Kabel meldet sich selbst, siehe _kabel_durch
		straenge.push_back(s)
	var flick := int(q.get("flick", -1))
	if flick >= 0: # hier wurde schon einmal repariert
		var n := super.leitung(weg[flick], weg[flick + 1], float(q.r) * 0.9, "strom", true, straenge[0].raeume[flick])
		for s in straenge:
			s.teile[flick] = n
	for w: PackedVector3Array in ([weg] if flick < 0 else [weg.slice(0, flick + 1), weg.slice(flick + 1)]):
		if w.size() < 2:
			continue
		var c := _strang_kabel(w, q.r)
		c.was_cut.connect(_kabel_durch.bind(straenge))
		add_child(c)
		var r := {}
		for p in w:
			r[_raum(p)] = true
		_kabel.push_back([c, r.keys()])
	for e: Array in [[q.a, weg[0], weg[1]], [q.b, weg[-1], weg[-2]]]:
		_stecker(e[1], (e[2] - e[1]).normalized(), q.r)
		_naehte.push_back([e[0], e[1]])


func _stecker(at: Vector3, weg: Vector3, r: float) -> void:
	var b := MeshKit.basis_y(-weg) * Basis(Vector3.RIGHT, PI * 0.5) # +Z des Steckers zeigt in den Anschluss
	var g := r / 0.034 * 0.42
	var raum := _raum(at + weg * 0.1)
	var n := stueck("wr_stecker", Transform3D(b, at + weg * 0.055), Vector3.ONE * g, raum, "stecker")
	trag.tie(n, null, at)
	_merken(n, raum)


## Ein Kabelbaum ist durch: Strom und Daten fehlen dahinter.
func _kabel_durch(wo: Vector3, straenge: Array[Netz.Strang]) -> void:
	cable_cut.emit(wo)
	var best := 0
	var bd := INF
	for k in straenge[0].wege.size():
		var d := Geometry3D.get_closest_point_to_segment(wo, straenge[0].wege[k][0], straenge[0].wege[k][1]).distance_to(wo)
		if d < bd:
			bd = d
			best = k
	for s in straenge:
		if not s.bruch.has(best):
			s.bruch.push_back(best)
	netz.rechnen()


## Flicken: Eine Drahtspule verbindet Strom und Daten zugleich.
func leitung(a: Vector3, b: Vector3, r: float, medium: String, flick := false, raum := "zw") -> Node3D:
	var n := super.leitung(a, b, r, medium, flick, raum)
	if flick and medium in ["strom", "daten"]:
		for s in netz.straenge:
			if s.medium in ["strom", "daten"] and s.medium != medium:
				for k: int in s.bruch.duplicate():
					if (s.wege[k][0] as Vector3).is_equal_approx(a) and (s.wege[k][1] as Vector3).is_equal_approx(b):
						s.bruch.erase(k)
						s.teile[k] = n
	return n


func _lampenkette(q: Dictionary, g: Netz.Geraet) -> void:
	var weg := PackedVector3Array()
	for e: Array in q.weg:
		weg.push_back(plan.v(e))
	var c := _strang_kabel(weg, 0.022)
	var folge: Array = _lampen.get(q.raum, [])
	var raeume := {}
	for e in weg:
		raeume[_raum(e)] = true
	var erste := int(q.erste)
	var ab := int(q.get("ab", 0))
	var zahl := int(q.get("zahl", 999))
	c.was_cut.connect(func(wo: Vector3) -> void:
		cable_cut.emit(wo)
		var bk := 0
		var bd := INF
		for k in weg.size() - 1:
			var d := Geometry3D.get_closest_point_to_segment(wo, weg[k], weg[k + 1]).distance_to(wo)
			if d < bd:
				bd = d
				bk = k
		for k in range(ab, mini(ab + zahl, folge.size())): # nur die Lampen an diesem Kabel
			if k - ab + erste > bk:
				folge[k][2] = true
		_licht_folgt(g.laeuft and werk.licht_offen(g), g))
	add_child(c)
	_kabel.push_back([c, raeume.keys()])
	_stecker(weg[0], (weg[1] - weg[0]).normalized(), 0.022)


# --- Einrichtung -----------------------------------------------------------------------------------------

func _einrichten() -> void:
	for q: Dictionary in plan.d.dinge:
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(q.w)), plan.v(q.p))
		if q.id == "f_deckenlampe" or q.has("lampe"):
			var m := Look.variant(0.9).duplicate() as ShaderMaterial
			_lampe(q.r, stueck(q.id, xf, Vector3.ONE, q.r, "", false, m), m)
		else:
			stueck(q.id, xf, Vector3.ONE, q.r)
	for q: Array in plan.d.get("fracht", []):
		var l := Loot.make(q[0], "Frachtcontainer", 120, 60, "Schwer, aber lose.")
		l.position = plan.p(q[1], q[2], q[3])
		l.rotation_degrees.y = q[4]
		add_child(l)
	for e: Array in plan.d.get("flickzeug", []): # je vier Drahtspulen und Schlauchkupplungen in zwei Reihen ab diesem Punkt
		for k in 4:
			for q: Array in [["r_drahtspule", "Drahtspule", 1.2, "Flickt Kabelbäume: an die Bruchstelle halten, Taste B."], ["schlauchkupplung", "Schlauchkupplung", 1.6, "Flickt Rohre: an die Bruchstelle halten, Taste B."]]:
				var l := Loot.make(q[0], q[1], q[2], 12, q[3])
				l.position = plan.p(float(e[0]) + k * 0.35, e[1], float(e[2]) - (0.0 if q[0] == "r_drahtspule" else 0.25))
				add_child(l)
	var arten_ := {}
	for d: Dictionary in _items:
		if has_mesh(d.id):
			if not arten_.has(d.kategorie):
				arten_[d.kategorie] = []
			arten_[d.kategorie].push_back(d)
	for q: Array in plan.d.get("beute", []): # [Raum, Kategorie, Zahl]
		var b: AABB = (rooms[q[0]] as AABB).grow(-0.7)
		for k: int in q[2]:
			var pool: Array = arten_.get(q[1], [])
			if pool.size():
				drop_item(pool[rng.randi() % pool.size()], b.position + b.size * Vector3(rng.randf(), rng.randf_range(0.3, 0.8), rng.randf()))


## Viele kleine Teile gemeinsam zeichnen, siehe Baukasten.buendeln.
func _zusammen() -> void:
	var schon := {}
	for a: Array in _buendel_teile.values():
		for n: Node3D in a:
			schon[n] = true
	for n in get_children():
		if n is StaticBody3D and n.get_meta("was", "") in ["spant", "decktraeger", "raumhalter"] or n is StaticBody3D and n.get_meta("was", "") == "laengstraeger" and not schon.has(n):
			_merken(n, n.get_meta("raum", ""))
	for r: String in _buendel_teile:
		buendeln(_buendel_teile[r], r, r == "")
	for r in rumpfe:
		buendeln(r.felder.filter(func(n: Node3D) -> bool: return n.get_meta("was", "") != "s_scheibe"), r.haut, true)


# --- Netz ------------------------------------------------------------------------------------------------

func _netz() -> void:
	for q: Dictionary in plan.d.geraete:
		var a := _ausf(q)
		var g := netz.geraet(q.n, q.t)
		for key: String in ["gibt", "braucht", "leitet"]:
			g.set(key, q.get(key, {}))
		g.mit = q.get("mit", [])
		g.steuert = q.get("steuert", [])
		g.pult = q.get("pult", "")
		g.geduld = q.get("geduld", 0.0)
		g.an = not q.get("aus", false)
		g.licht = q.get("licht", [])
		g.node = _modul.get(q.n)
		g.koerper = g.node != null or q.get("leer", false)
		werk.anlegen(g, q.art, a)
		var folgen: Array[Callable] = []
		if a.has("faecher"):
			_faecher(g, a.faecher, int(q.get("voll", a.faecher.voll)))
		match String(q.art):
			"verteiler":
				if g.licht.size():
					folgen.push_back(_licht_folgt.bind(g))
			"triebwerk", "steuerduese":
				folgen.push_back(_schub_folgt.bind(g))
			"tormotor":
				_tor_bauen(g)
				folgen.push_back(func(an: bool) -> void: _tor_soll = 0.0 if an else _tor_soll)
			"kran":
				for m: Dictionary in plan.d.module:
					if m.name == q.n:
						_kran_bauen(g, m)
			"reaktor":
				folgen.push_back(_schein(g, Color(0.5, 0.95, 0.95), 3.2, 9.0, Vector3(0, 0, -1.3)))
			"flutlicht":
				folgen.push_back(_strahler(g))
			"schwerkraftplatte":
				folgen.push_back(_schwere(g))
			"pflanzregal":
				folgen.push_back(_schein(g, Color(0.95, 0.75, 1.0), 1.5, 4.5, Vector3(0, 0.4, -0.7)))
			"luftaufbereiter":
				_luftzug(g)
		if g.node and (g.pult != "" or werk.bedienbar(g) or a.get("abgaenge", false) or a.get("fern", false)):
			pulte.push_back({"node": g.node, "geraet": g})
			if g.node is Loot: # die Blickabfrage nimmt das letzte Kind als Netz
				_netz_zuletzt(g.node)
				g.node.child_order_changed.connect(_netz_zuletzt.bind(g.node), CONNECT_DEFERRED) # Anschneiden haengt neue Formen an
		if g.pult != "ventil" and a.bau != "kran":
			folgen.push_back(_leuchtet.bind(g))
		g.folgt = func(an: bool) -> void:
			for f in folgen:
				f.call(an)
	for q: Dictionary in plan.d.licht:
		_lampenkette(q, netz.geraete[String(q.a).get_slice(".", 0)])
		werk.lampen_an(q.a)
	werk.gestellt.connect(_gestellt)
	einbau = Einbau.new()
	add_child(einbau)
	einbau.setup(self)
	netz.bereit = true
	netz.rechnen()


func _faecher(g: Netz.Geraet, d: Dictionary, voll: int) -> void:
	for k in (d.p as Array).size():
		var e: Array = d.p[k]
		var f := Steckfach.new()
		f.level = self
		f.id = d.id
		f.transform = g.node.transform * Transform3D(Basis.IDENTITY, Vector3(e[0], e[1], e[2]))
		add_child(f)
		g.faecher.push_back(f)
		if k < voll:
			var akku: bool = d.id == "batteriekern"
			var l := Loot.make(d.id, "Asterion Batteriekern B-1" if akku else "Vektra Navigationscomputer NC-1", 14 if akku else 9, 90 if akku else 380, "Rastet im Fach ein.")
			l.is_module = true
			l.transform = f.transform
			f.setzen(l, true)
			add_child(l)


static func _netz_zuletzt(n: Variant) -> void:
	if not is_instance_valid(n) or not is_instance_valid((n as Loot).mesh_i): # inzwischen zerschnitten
		return
	var l := n as Loot
	if l.mesh_i.get_index() != l.get_child_count() - 1:
		l.move_child(l.mesh_i, -1)


static func _netzkoerper(n: Node3D) -> MeshInstance3D:
	return (n as Loot).mesh_i if n is Loot else n.get_child(n.get_child_count() - 1) as MeshInstance3D


## Anzeigen leuchten nur, solange das Modul laeuft.
func _leuchtet(an: bool, g: Netz.Geraet) -> void:
	if not is_instance_valid(g.node) or g.node.is_queued_for_deletion():
		return
	var m := _netzkoerper(g.node).material_override as ShaderMaterial
	if m:
		m.set_shader_parameter("glow_boost", 2.6 if an else 0.0)


func _schein(g: Netz.Geraet, c: Color, e: float, weit: float, vor: Vector3) -> Callable:
	var o := OmniLight3D.new()
	o.position = g.node.transform * vor
	o.light_color = c
	o.omni_range = weit
	add_child(o)
	_feld[g.name] = [o, e, c]
	sight.add(o, sight.room_at(g.node.position))
	return func(an: bool) -> void: o.light_energy = e if an else 0.0


func _strahler(g: Netz.Geraet) -> Callable:
	var o := SpotLight3D.new()
	o.transform = g.node.transform * Transform3D(Basis(Vector3.RIGHT, -0.25), Vector3(0, 0.5, -0.45))
	o.light_color = Color(1.0, 0.95, 0.85)
	o.spot_range = 26.0
	o.spot_angle = 34.0
	add_child(o)
	var hell: float = werk.stellungen[g.name].kenn("hell", 1.0)
	return func(an: bool) -> void: o.light_energy = 9.0 * hell if an else 0.0


## Die Platte zieht nur, solange sie Strom hat.
func _schwere(g: Netz.Geraet) -> Callable:
	var halt := {"feld": null}
	var at := g.node.position
	return func(an: bool) -> void:
		if is_instance_valid(halt.feld):
			(halt.feld as Node).queue_free()
		halt.feld = null
		if an:
			var f := Forces.make(Forces.Kind.GRAVITY, Transform3D(Basis.IDENTITY, at + Vector3(0, 1.5, 0)), Vector3(1.3, 1.6, 1.3), 2.4)
			add_child(f)
			halt.feld = f
			_feld[g.name] = [f, 2.4]


## Der Luftaufbereiter blaest in den Raum. Bei hoher Luftmenge treibt Loses davon.
func _luftzug(g: Netz.Geraet) -> void:
	var b := g.node.transform.basis.orthonormalized()
	var f := Forces.make(Forces.Kind.JET, Transform3D(b, g.node.position - b.z * 2.2), Vector3(0.9, 0.9, 1.9), 0.0)
	add_child(f)
	_feld[g.name] = [f, 0.0]


## Eine Einstellung, der Druck oder die Waerme hat sich geaendert.
func _gestellt(g: Netz.Geraet) -> void:
	if not is_instance_valid(g.node) or g.node.is_queued_for_deletion():
		return
	var s: Stellwerk.Stellung = werk.stellungen[g.name]
	if g.licht.size():
		_licht_folgt(g.laeuft and werk.licht_offen(g), g)
	if _schub.has(g.name):
		_schub_stellen(g)
	var x: Array = _feld.get(g.name, [null])
	if not is_instance_valid(x[0]):
		return
	match s.artname:
		"schwerkraftplatte":
			(x[0] as Forces).strength = float(x[1]) * int(s.werte["Stärke"]) * 0.5 * float(s.kenn("kraft", 1.0))
		"luftaufbereiter":
			(x[0] as Forces).strength = float(s.kenn("zug", [0.0, 0.05, 0.6])[int(s.werte.Luftmenge)]) if g.laeuft else 0.0
		"pflanzregal":
			(x[0] as OmniLight3D).light_energy = float(x[1]) * float(s.kenn("hell", 1.0)) if g.laeuft and int(s.werte.Licht) == 1 else 0.0
		"reaktor": # wird er heiss, leuchtet er orange
			(x[0] as OmniLight3D).light_color = (x[2] as Color).lerp(Color(1.0, 0.35, 0.1), s.waerme)
			(x[0] as OmniLight3D).light_energy = float(x[1]) * [0.6, 1.0, 1.5][int(s.werte.Leistung)] * (1.0 + s.waerme) if g.laeuft else 0.0


func _tor_bauen(_g: Netz.Geraet) -> void:
	for k in 2:
		var n := AnimatableBody3D.new()
		n.sync_to_physics = false
		n.collision_layer = Player.LAYER_WORLD
		n.collision_mask = 0
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/f_torfluegel.res")
		m.material_override = Look.variant(0.5)
		var c := CollisionShape3D.new()
		c.shape = Slicer.exact(m.mesh.get_faces())
		n.add_child(c)
		n.add_child(m)
		n.set_meta("was", "f_torfluegel")
		n.set_meta("raum", "#haut")
		n.set_meta("mitte", plan.v(plan.d.tor))
		n.rotation_degrees = Vector3(0, 90, 0)
		add_child(n)
		sight.add(n, "#haut")
		cutter._register(n, m)
		_fluegel.push_back(n)
	_tor_stellen()


## Flamme, Licht und Strahl in Richtung der Duese, auch wenn sie schraeg sitzt.
func _schub_folgt(an: bool, g: Netz.Geraet) -> void:
	if _schub.has(g.name):
		for x: Variant in (_schub[g.name] as Array).slice(0, 3):
			if is_instance_valid(x):
				if x is Strahl:
					x.abschalten()
				else:
					x.queue_free()
		_schub.erase(g.name)
	if not an or not Netz.heil(g.node):
		return
	var gr := _netzkoerper(g.node).mesh.get_aabb().size
	var f0 := gr.x / 3.4
	var b := g.node.global_basis.orthonormalized()
	var at := g.node.global_position + b.z * gr.z * 0.46
	var flamme := Strahl.neu(Strahl.Art.HAUPT, f0)
	flamme.transform = Transform3D(b * Basis(Vector3.UP, PI), at)
	flamme.ziel = 1.0
	add_child(flamme)
	var o := OmniLight3D.new()
	o.position = at + b.z * 3.0 * f0
	o.light_color = Color("8fd8ff")
	o.light_energy = 6.0 * f0
	o.omni_range = 14.0 * f0
	add_child(o)
	var f := Forces.make(Forces.Kind.JET, Transform3D(b * Basis(Vector3.UP, PI), at + b.z * 7.0 * f0), Vector3(1.7 * f0, 1.7 * f0, 8.0 * f0), 26.0)
	add_child(f)
	_schub[g.name] = [flamme, o, f, f0]
	_schub_stellen(g)


const FLAMME := [Color("6f8cff"), Color("5aa8ff"), Color("ff8a3a")]   ## Rand der Flamme: mager, normal, fett


## Schub und Gemisch sieht man an der Flamme: mager kurz und fahl, fett lang und russig orange. Zu wenig Druck laesst sie stottern.
func _schub_stellen(g: Netz.Geraet) -> void:
	var q := werk.schub(g)
	var x: Array = _schub[g.name]
	var f0: float = x[3]
	if not is_instance_valid(x[0]):
		return
	var fl := x[0] as Strahl
	fl.ziel = minf(lerpf(0.35, 1.0, float(q.kraft)), 1.3)
	fl.stoerung = 0.8 if q.stottert else 0.0
	var m := fl.material_override as ShaderMaterial
	m.set_shader_parameter("rand_farbe", FLAMME[q.gemisch])
	m.set_shader_parameter("kern_farbe", [Color("dfe6ff"), Color("e8f6ff"), Color("ffe2b0")][q.gemisch])
	m.set_shader_parameter("laenge", float(Strahl.ARTEN[Strahl.Art.HAUPT].laenge) * f0 * [0.75, 1.0, 1.45][q.gemisch])
	(x[1] as OmniLight3D).light_color = Color("8fd8ff").lerp(FLAMME[q.gemisch], 0.6)
	(x[1] as OmniLight3D).light_energy = 6.0 * f0 * float(q.kraft)
	(x[2] as Forces).strength = 26.0 * float(q.kraft)
	var mat := _netzkoerper(g.node).material_override as ShaderMaterial
	if mat:
		mat.set_shader_parameter("glow_boost", 2.6 + 9.0 * float(q.waerme))


# --- Laufend ---------------------------------------------------------------------------------------------

## Geraete und ihre Folgen halten sich gegenseitig fest. Vor dem Ortswechsel loesen, sonst bleibt alles im Speicher.
func _exit_tree() -> void:
	super()
	for g: Netz.Geraet in netz.geraete.values():
		g.folgt = Callable()
	for q: Array in _kabel:
		if is_instance_valid(q[0]):
			for v: Dictionary in (q[0] as Cable).was_cut.get_connections():
				(q[0] as Cable).was_cut.disconnect(v.callable)


func _process(dt: float) -> void:
	super(dt)
	if sight == null or not sight._dist.has(sight.where) or Engine.get_process_frames() % 3 != 0:
		return
	for k in range(_kabel.size() - 1, -1, -1):
		var c: Variant = _kabel[k][0]
		if not is_instance_valid(c) or (c as Node).is_queued_for_deletion():
			_kabel.remove_at(k)
			continue
		var an: bool = (_kabel[k][1] as Array).any(func(r: String) -> bool: return sight.room_seen(r, sight.where))
		if (c as Cable).visible != an:
			(c as Cable).visible = an


func _physics_process(dt: float) -> void:
	super(dt)
	if _tick % 20 == 0:
		_offene_enden()
	if _tick % 20 == 10:
		_halt_pruefen()


## Ist das Modul am Ende einer Leitung ausgebaut, steht das Rohr offen und laeuft aus.
func _offene_enden() -> void:
	var neu := false
	for k in range(_enden.size() - 1, -1, -1):
		var n: Variant = _modul.get(_enden[k][2])
		if is_instance_valid(n) and not (n as Node).is_queued_for_deletion() and not (n is Loot and not (n as Loot).freeze):
			continue
		var s: Netz.Strang = _enden[k][0]
		var i: int = 0 if _enden[k][1] == 0 else s.teile.size() - 1
		if not s.bruch.has(i):
			s.bruch.push_back(i)
		_enden.remove_at(k)
		neu = true
	if neu:
		netz.rechnen()


## Halterungen und Kabel haengen an Balken, Boecken und Schellen. Sind die weg, haelt nichts mehr.
func _halt_pruefen() -> void:
	for k in range(_sitz.size() - 1, -1, -1):
		var m: Variant = _sitz[k][0]
		var l: Variant = _sitz[k][1]
		if not is_instance_valid(m) or not is_instance_valid(l):
			_sitz.remove_at(k)
			continue
		var an: Variant = _sitz[k][2]
		if is_instance_valid(an) and not (an as Node).is_queued_for_deletion():
			continue
		var at := (m as Node3D).global_position
		var neu := _halt_bei(at, _sitz[k][3])
		if neu:
			_sitz[k][2] = neu
			continue
		_sitz.remove_at(k)
		for q: Dictionary in brackets.duplicate():
			if is_same(q.node, m):
				brackets.erase(q)
				if is_instance_valid(q.loot) and (q.loot as Loot).mounts.has(m):
					(q.loot as Loot).unmount(m)
	for k in range(_klemmen.size() - 1, -1, -1):
		var n: Variant = _klemmen[k][0]
		if is_instance_valid(n) and not (n as Node).is_queued_for_deletion():
			continue
		for c: Cable in Cable.all:
			for i in range(1, c.pts.size() - 1):
				if c.pinned[i] and c.pts[i].distance_to(_klemmen[k][1]) < 0.2:
					c.pinned[i] = 0
					c.calm = 0.0
		_klemmen.remove_at(k)

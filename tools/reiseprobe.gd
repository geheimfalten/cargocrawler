extends SceneTree
## Kommt beim Ortswechsel alles mit? godot --headless --path . -s tools/reiseprobe.gd
## Wrack -> Kraemer -> Tauschhof -> Kraemer: Beutel, getragenes Teil, Buch, verkaufte Ware, Tragegestell, Papiere.
const Main := preload("res://main.gd")
var fehler := 0
var m: Node


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_los()


func warte(n: int) -> void:
	for f in n:
		await physics_frame


## Wie wechseln() im Spiel, nur ohne den Umweg ueber die laufende Szene.
func nach(ort: String) -> void:
	if m:
		Main._stand.geld = m.hud.credits
		m.queue_free()
		await process_frame
		await process_frame
	Main.ort = ort
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	await warte(30)


func nimm(l: Loot) -> void:
	if m.p.held:
		m.p.drop()
		await warte(35)
	l.freeze = false
	l.global_position = m.p.chest.global_transform * Vector3(0, -0.2, -0.7)
	l.linear_velocity = m.p.vel
	m.p.grab(l, l.size)
	await warte(4)


func ding(id: String, titel: String, kg: float, wert: int, modul := false) -> Loot:
	var l := Loot.make(id, titel, kg, wert)
	l.is_module = modul
	l.position = m.p.chest.global_transform * Vector3(0, 0, -1.2)
	m.level.add_child(l)
	return l


func ware(id: String) -> Loot:
	for l: Loot in m.laden.ware:
		if l.id == id:
			return l
	return null


func _los() -> void:
	await nach("wrack")
	for l in Loot.all:
		if l.id == "h_turnbeutel":
			m.rucksack.aufsetzen(l)
			break
	ok("Beutel sitzt", m.rucksack.auf)
	for k in 3:
		m.rucksack.einstecken(ding("r_kleinmotor", "Kleinmotor", 0.3, 28))
	m.rucksack.einstecken(ding("j_datapad", "Datapad mit Sprung", 0.4, 21))
	await warte(20)
	var tank := ding("tank", "Treibstofftank", 38.0, 91, true) # leer, also weniger wert
	await nimm(tank)
	m.hud.credits = 700
	var kg: float = m.rucksack.ladung()

	await nach("kraemer")
	var r: Node = m.rucksack
	ok("Beutel kommt mit, Inhalt gleich schwer", r.auf and is_equal_approx(r.ladung(), kg) and r.inhalt.size() >= 2)
	ok("nur ein Beutel da", Loot.all.filter(func(l: Loot) -> bool: return l.id == "h_turnbeutel").is_empty())
	ok("der Tank in den Pfoten auch, mit seinem Wert", m.p.held is Loot and m.p.held.id == "tank" and m.p.held.value == 91 and m.p.held.is_module)
	ok("Geld kommt mit", m.hud.credits == 700)
	m.p.drop()
	await warte(35)
	var motor: Loot = r.herausnehmen(0)
	ok("Herausgenommenes ist ein echtes Teil", motor != null and motor.is_inside_tree() and motor.mesh_i.mesh != null and motor.get_child_count() > 1)
	m.p.drop()
	# Tragegestell
	var t := ware("au_tragegestell")
	ok("Tragegestell hängt im Laden", t != null)
	await nimm(t)
	m.laden.bedienen(m.laden.kasse)
	ok("gekauft für 450 Cr: 24 Felder", m.hud.credits == 250 and r.SPALTEN * r.REIHEN == 24 and Ausruestung.hat.has("tragegestell"))
	await warte(5)
	# Unbezahlt mitnehmen
	var d := ware("r_drahtspule")
	var preis: int = m.laden.preis("r_drahtspule")
	r.einstecken(d)
	await warte(15)
	var schon: float = 0.0
	var z := ding("r_kleinmotor", "Kleinmotor", 0.3, 28)
	z.position = m.laden.waage.node.global_position
	await warte(130)
	m.laden.bedienen(m.laden.waage)
	await warte(25)
	schon = m.laden.satt.get("komponente", 0.0)
	var geld: int = m.hud.credits
	ok("auf der Waage verkauft", geld > 250 and schon > 0.5)
	var stueck: int = m.laden.ware.size()

	await nach("tauschhof")
	ok("Unbezahltes steht im Buch vom Krämer: %d Cr" % m.laden.buch.kraemer.schulden, m.laden.buch.kraemer.schulden == preis)
	ok("der Tauschhof hat ein eigenes, leeres Buch", m.laden.schulden == 0)
	ok("Gestell bleibt", m.rucksack.SPALTEN == 6 and m.rucksack.beutel.mesh_i.has_node("gestell"))
	ok("die Drahtspule gehört jetzt dir", m.rucksack.inhalt.any(func(q: Dictionary) -> bool: return q.teile[0].id == "r_drahtspule" and not q.teile[0].has_meta("ware")))

	await nach("kraemer")
	ok("Buch, Sättigung und leere Plätze sind noch da", m.laden.schulden == preis and m.laden.satt.get("komponente", 0.0) > schon * 0.8 and m.laden.ware.size() == stueck - 1)
	ok("kein zweites Tragegestell", ware("au_tragegestell") == null)
	m.laden.bedienen(m.laden.kasse)
	ok("Buch bezahlt", m.laden.schulden == 0 and m.hud.credits == geld - preis)

	# Papiere
	var papier: Loot = null
	for l in Loot.all:
		if l.has_meta("papier"):
			papier = l
	ok("ein Frachtpapier liegt da", papier != null)
	await nimm(papier)
	m.bot = false
	m.katalog.taste(KEY_TAB)
	ok("Tab liest es: %s" % m.katalog.blatt.name, m.katalog.offen and m.katalog.blatt.has("papier"))
	m.katalog.taste(KEY_TAB)
	m.bot = true
	await nach("wrack")
	ok("gelesenes Papier bleibt in der Liste und liegt nicht doppelt da", m.katalog.zeilen.has("Papiere") and m.p.held is Loot and m.p.held.has_meta("papier"))
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

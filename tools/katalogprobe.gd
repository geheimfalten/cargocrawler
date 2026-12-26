extends SceneTree
## Teilekatalog pruefen: godot --path . -s tools/katalogprobe.gd -- [bilder=ORDNER] [ort=bauart_a]
## Prueft, ob jedes Geraet der Schiffe ein Blatt hat, ob Bedarf und Lieferung stimmen, ob Texte passen und ob Oeffnen und Schliessen das Spiel sauber anhaelt.

var fehler := 0
var ordner := ""


func ok(t: String, gut: bool) -> void:
	if not gut:
		fehler += 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="):
			ordner = a.trim_prefix("bilder=")
	_los()


func _los() -> void:
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30:
		await process_frame
	var kat: Node = m.katalog
	if OS.get_cmdline_user_args().has("schirm"):
		await _schirm(m, kat)
		print("Fehler: %d" % fehler)
		quit(1 if fehler else 0)
		return
	_daten(kat)
	var alt: Array = preload("res://tools/ortsregister.gd").veraltet()
	if alt.size(): # kein Fehler im Katalog, nur eine Erinnerung
		print("  Hinweis Ortsregister veraltet (%s): bash tools/ortsregister.sh" % ", ".join(PackedStringArray(alt)))
	for o: String in m.ORTE:
		if o != "orbit":
			ok("Ort %s hat Text, Zählung und Ziel" % o, kat.daten.orte.has(o) and kat.orte.has(o) and kat._ziel.has(o))
	kat.auf()
	ok("Spiel steht, solange der Katalog offen ist", paused and kat.offen)
	for id: String in kat._dinge: # alle Funde und Papiere einmal aufschlagen
		kat._fund(id)
	for id: String in kat._papier:
		kat._fund(id)
		var p: Dictionary = kat._papier[id]
		if not (p.ziel == "orbit" or kat.orte.has(p.ziel)) or not kat.orte.has(p.ort):
			ok("Papier %s führt an einen Ort, den es nicht gibt" % id, false)
	kat._ordnen()
	for l in Loot.all: # nennt das Blatt denselben Wert wie das Teil vor Ort?
		var nr: int = kat.nummer(l.id)
		if nr >= 0 and l.share == 1.0 and not l.piece and l.note == "" and kat.Wert.tabelle().has(l.id) and l.value > kat.Wert.tabelle()[l.id][0]:
			print("  Hinweis %s ist vor Ort %d Cr wert, auf dem Blatt %d" % [l.title, l.value, kat.Wert.tabelle()[l.id][0]])
	var lang := 0
	for k in kat.module.size():
		kat.wahl = k
		var t0 := Time.get_ticks_msec()
		kat._holen()
		lang = maxi(lang, Time.get_ticks_msec() - t0)
		for f in 3:
			await process_frame
		var q: Dictionary = kat.module[k]
		if kat._ende > kat._unten:
			ok("%s: Text ragt %d ins Schriftfeld" % [q.id, kat._ende - kat._unten], false)
		if ordner != "":
			root.get_texture().get_image().save_png("%s/%02d_%s.png" % [ordner, k, q.id])
	var arten := 0
	for modell: String in kat._von: # jede Ausfuehrung landet auf ihrem eigenen Blatt
		kat.zu()
		kat.auf(kat.nummer(modell), modell)
		for f in 3:
			await process_frame
		arten += 1
		if kat.blatt.id != modell or kat._buehne.get_child_count() == 0 or not kat.daten.hersteller.has(kat.blatt.hersteller):
			ok("%s: eigenes Blatt mit Modell und Hersteller" % modell, false)
		if kat._ende > kat._unten:
			ok("%s: Text ragt %d ins Schriftfeld" % [modell, kat._ende - kat._unten], false)
		if kat._reiter.is_empty() or kat._reiter[-1].end.x > kat._feld(0).end.x:
			ok("%s: Ausführungen passen nicht aufs Blatt" % modell, false)
		if ordner != "":
			root.get_texture().get_image().save_png("%s/v_%s.png" % [ordner, modell])
	print("  Ausführungen: %d" % arten)
	kat.wahl = kat.nummer("f_pumpe")
	kat._holen()
	await process_frame
	await process_frame
	kat.taste(KEY_E)
	ok("E zeigt die nächste Ausführung", kat.stelle == 1 and kat.blatt.id == "eb_pumpe")
	_maus(kat._reiter[0].get_center(), true)
	_maus(kat._reiter[0].get_center(), false)
	ok("Klick auf Standard führt zurück", kat.stelle == 0 and kat.blatt.id == "f_pumpe")
	print("  Blatt aufschlagen: höchstens %d ms" % lang)
	kat.taste(KEY_ESCAPE)
	ok("nach dem Schließen läuft es weiter", not paused and not kat.offen and not root.disable_3d and m.hud.visible)
	kat.taste(KEY_TAB)
	ok("Tab öffnet", kat.offen)
	var w: int = kat.wahl
	kat.taste(KEY_S)
	ok("S blättert", kat.wahl == (w + 1) % kat.module.size())
	kat.taste(KEY_TAB)
	ok("Tab schließt", not kat.offen and not paused)
	await _blick(m, kat)
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)


## Vor jedes Pult stellen: Der Katalog muss dessen Blatt aufschlagen. Zum Schluss mit echten Tasten und Maus.
func _blick(m: Node, kat: Node) -> void:
	for q: Dictionary in m.level.pulte:
		m.desk = q
		m.hud.target = null
		var k: int = kat.im_blick()
		ok("Blick auf %s öffnet das richtige Blatt" % q.geraet.titel, k >= 0 and k == kat.nummer(_modell(q.node)) and kat.modell_im_blick() == _modell(q.node))
	var pult: Node3D = null
	for q: Dictionary in m.level.pulte:
		if _modell(q.node) == "f_reaktorpult":
			pult = q.node
	if pult == null:
		return
	var d := pult.global_basis.z
	var at := pult.global_position - d * 1.5 + Vector3(0, 0.5, 0)
	for f in 60: # im Wrack zieht der Sog des Reaktors, deshalb jedes Mal zurueck
		m.p.teleport(at, Basis.looking_at(d), Vector3.ZERO)
		m.cam.rot = Basis.looking_at(d + Vector3(0, -0.25, 0))
		await process_frame
	if ordner != "":
		root.get_texture().get_image().save_png(ordner + "/x_im_spiel.png")
	var soll: int = kat.im_blick()
	ok("Im Spiel wird ein Blatt angeboten", soll >= 0 and kat._im_blick == soll)
	m.bot = false
	_druck(KEY_TAB)
	for f in 4:
		await process_frame
	ok("Taste Tab öffnet genau dieses: %s" % kat.module[kat.wahl].name, kat.offen and kat.wahl == soll)
	var vorher: Vector2 = kat.dreh
	var mitte: Vector2 = kat._feld(0).get_center()
	_maus(mitte, true)
	var w := InputEventMouseMotion.new()
	w.position = mitte + Vector2(60, 0)
	w.relative = Vector2(60, 0)
	w.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(w, true)
	_maus(mitte + Vector2(60, 0), false)
	ok("Ziehen dreht die Zeichnung", kat.dreh != vorher)
	kat.rollen = 0.0
	_maus(Vector2(60, 64 + 21.0 * (kat.zeilen.find(kat.nummer("f_reaktor")) + 0.5)), true)
	ok("Klick in die Liste wählt %s" % kat.module[kat.wahl].name, kat.module[kat.wahl].id == "f_reaktor")
	var ort: String = m.ort
	_druck(KEY_F2)
	ok("F2 wechselt beim Lesen nicht den Ort", m.ort == ort)
	_druck(KEY_ESCAPE)
	await process_frame
	ok("Esc schließt, Spiel läuft", not kat.offen and not paused)
	var g := Netz.Geraet.new() # Verwaltungscomputer: B schlaegt den Katalog auf, ohne Strom nicht
	g.titel = "Verwaltungscomputer"
	g.pult = "archiv"
	m.desk = {"node": pult, "geraet": g}
	m.operate()
	ok("Verwaltungscomputer ohne Strom bleibt zu", not kat.offen)
	g.laeuft = true
	m.operate()
	ok("Verwaltungscomputer öffnet den Katalog", kat.offen)
	kat.zu()
	m.bot = true


## Bildschirme in der Welt: davorstellen, mit B lesen, blaettern, klicken, Strom weg.
func _schirm(m: Node, kat: Node) -> void:
	print("  Bildschirme: %d" % kat._schirme.size())
	ok("es gibt einen Bildschirm", kat._schirme.size() > 0)
	if kat._schirme.is_empty():
		return
	for f in 10:
		await physics_frame
	for x: Dictionary in kat._schirme: # steht etwas Festes vor dem Glas?
		var g: Transform3D = x.glas.global_transform.orthonormalized()
		var gr: Vector2 = (x.glas.mesh as QuadMesh).size * 0.4
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2.ZERO]:
			var q := PhysicsRayQueryParameters3D.create(g * Vector3(0, 0, 0.75), g * Vector3(e.x * gr.x, e.y * gr.y, 0.01), Player.LAYER_WORLD)
			var h: Dictionary = m.get_world_3d().direct_space_state.intersect_ray(q)
			if h.size() and h.collider != x.node:
				ok("Bildschirm in %s: davor hängt %s" % [x.node.get_meta("raum", "?"), h.collider.get_meta("was", h.collider.name)], false)
				break
	var s: Dictionary = kat._schirme[0]
	for x: Dictionary in kat._schirme:
		if x.node.global_position.distance_to(m.p.com) < s.node.global_position.distance_to(m.p.com):
			s = x
	var glas: MeshInstance3D = s.glas
	var d := -glas.global_basis.z.normalized()
	for f in 90:
		m.p.teleport(glas.global_position - d * 1.7 + Vector3(0, -0.35, 0), Basis.looking_at(d), Vector3.ZERO)
		m.cam.rot = Basis.looking_at(d)
		await process_frame
	_bild("s1_davor")
	ok("Bildschirm hat Strom", s.hell > 0.9)
	ok("B wird angeboten", not m.desk.is_empty() and m.desk.node == s.node)
	m.bot = false
	_druck(KEY_B)
	for f in 60:
		await process_frame
	ok("B öffnet am Bildschirm, die Welt läuft weiter", kat.am == s.node and not paused and not root.disable_3d)
	_bild("s2_lesen")
	var w: int = kat.wahl
	_druck(KEY_S)
	ok("S blättert", kat.wahl == w + 1)
	kat.wahl = kat.nummer("f_pumpe")
	kat._holen()
	for f in 10:
		await process_frame
	_bild("s3_pumpe")
	# Klick auf eine Zeile der Liste, dort wo sie auf dem Glas zu sehen ist
	kat.rollen = 0.0
	var ziel := Vector2(60, 64 + 21.0 * (kat.zeilen.find(kat.nummer("f_reaktor")) + 0.5))
	var fenster: Vector2 = kat.glas.fenster(ziel)
	ok("Mausort trifft das Glas", kat.glas.punkt(fenster).distance_to(ziel) < 2.0)
	_maus(fenster, true)
	_maus(fenster, false)
	ok("Klick auf dem Glas wählt %s" % kat.module[kat.wahl].name, kat.module[kat.wahl].id == "f_reaktor")
	var t0 := Time.get_ticks_msec()
	for f in 60:
		await process_frame
	print("  Bildrate beim Lesen: %d" % roundi(60000.0 / (Time.get_ticks_msec() - t0)))
	if s.strom != s.geraet and s.strom != null: # Verteiler aus: Glas dunkel, Kamera zurueck
		s.strom.sperre = "Probe"
		m.level.netz.rechnen()
		for f in 40:
			await process_frame
		ok("ohne Strom geht der Bildschirm aus", kat.am == null and s.hell == 0.0)
		_bild("s4_dunkel")
		s.strom.sperre = ""
		m.level.netz.rechnen()
		for f in 60:
			await process_frame
		m.desk = {"node": s.node, "geraet": s.geraet}
		_druck(KEY_B)
	ok("wieder am Bildschirm", kat.am == s.node)
	_druck(KEY_B)
	ok("B legt weg, Kamera ist wieder beim Marder", kat.am == null and m.cam.current and m.view.visible and m.hud.visible)
	_druck(KEY_TAB)
	ok("Tab öffnet weiter das große Blatt", kat.offen and kat.am == null and paused)
	_druck(KEY_TAB)
	for f in 10:
		await process_frame
	ok("danach steht das Bild wieder auf dem Glas", kat._grund.get_parent() == kat.glas.bild)
	m.bot = true
	# Bildschirm zerschneiden: das Glas darf nicht in der Luft stehen bleiben
	for x in m.level.cutter.fixed.duplicate():
		if x.node == s.node:
			await m.level.cutter.loosen(x, Vector3.ZERO)
	for f in 20:
		await process_frame
	ok("abgerissener Bildschirm ist aus", not is_instance_valid(glas) or not glas.is_visible_in_tree())
	_bild("s5_abgerissen")


func _bild(n: String) -> void:
	if ordner != "":
		root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


func _modell(n: Node) -> String:
	return (n as Loot).id if n is Loot else String(n.get_meta("was", ""))


func _druck(k: Key) -> void:
	for an: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = an
		root.push_input(e)


func _maus(at: Vector2, an: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = at
	e.pressed = an
	root.push_input(e, true) # Orte in Masse der Anzeige, nicht des Fensters


func _daten(kat: Node) -> void:
	var steck: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	for f in DirAccess.get_files_at("res://data/schiffe"):
		if not f.ends_with(".json") or f.ends_with("_dinge.json"):
			continue
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/" + f))
		if not d.has("geraete"): # Beiwerk zu einem Bauplan
			continue
		for g: Dictionary in d.geraete:
			var id := ""
			if g.has("ding"):
				id = g.ding[0]
			elif g.has("teil"):
				id = g.teil[0]
			elif g.has("ist"):
				for x: Dictionary in d.module:
					if x.name == g.ist:
						id = x.id
				if id == "":
					id = {"reaktor": "reaktor", "schwere_1": "schwerkraftplatte", "schwere_2": "schwerkraftplatte", "schwere_3": "schwerkraftplatte"}.get(g.ist, "")
			elif g.has("steht"):
				for t: Array in d.technik:
					if t.size() > 9 and t[9] == g.steht:
						id = t[0]
			elif g.has("arm"):
				id = "greifarm"
			elif g.n == "tor":
				id = "f_torfluegel"
			elif g.has("art") and steck.has(g.art): # Plaene nach der Richtlinie nennen nur die Modulart
				var v: String = g.get("variante", "")
				id = steck[g.art].varianten[v].modell if v != "" and steck[g.art].get("varianten", {}).has(v) else steck[g.art].modell
			if id == "":
				print("  ohne Körper: %s in %s" % [g.t, f])
				continue
			var k: int = kat.nummer(id)
			if k < 0:
				ok("%s (%s, %s) hat kein Blatt" % [g.t, id, f], false)
				continue
			var q: Dictionary = kat.module[k]
			for art: String in ["braucht", "gibt", "leitet"]:
				for medium: String in g.get(art, {}):
					if not (q.get(art, []) as Array).has(medium) and not (q.get(art, []) as Array).has(medium + "?"):
						ok("%s in %s %s %s, das fehlt auf dem Blatt" % [id, f, art, medium], false)
	if FileAccess.file_exists("res://data/module.json"): # Steckbriefe der Modularten
		var arten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
		for n: String in arten:
			var k: int = kat.nummer(arten[n].modell)
			if k < 0:
				ok("Steckbrief %s (%s) hat kein Blatt" % [n, arten[n].modell], false)
				continue
			for art: String in ["braucht", "gibt", "leitet"]:
				for medium: String in arten[n].get(art, {}):
					var l: Array = kat.module[k].get(art, [])
					if not l.has(medium) and not l.has(medium + "?"):
						ok("Steckbrief %s %s %s, das fehlt auf dem Blatt" % [n, art, medium], false)
	for q: Dictionary in kat.module:
		if q.id != "greifarm" and not q.has("ort") and not q.has("papier") and not q.has("markt") and not ResourceLoader.exists("res://assets/meshes/%s.res" % q.id):
			ok("Modell %s fehlt" % q.id, false)
		if not kat.daten.hersteller.has(q.hersteller):
			ok("Hersteller %s fehlt" % q.hersteller, false)

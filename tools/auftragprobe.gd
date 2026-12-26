extends SceneTree
## Auftraege der Haendler: godot --headless --path . -s tools/auftragprobe.gd -- ort=kraemer     (ort: ein Haendlerschiff)
## Erst die Regeln allein, dann ein ganzer Auftrag an der echten Waage.
const Markt := preload("res://markt.gd")
const Auftrag := preload("res://auftrag.gd")
const Wert := preload("res://wert.gd")
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func _initialize() -> void:
	_regeln()
	_los()


func _regeln() -> void:
	var zahl := {}
	var tage_ohne := 0
	var start := 0
	for saat in [7, 21, 99, 5]:
		Markt.neu(saat)
		for k in 25:
			Markt._tag()
		for h: String in Markt.daten().haendler:
			start += 0 if Auftrag.offen(h).is_empty() else 1
		for k in 400:
			Markt._tag()
			if Auftrag.laufen() != "":
				pass
			for h: String in Markt.daten().haendler:
				var a := Auftrag.offen(h)
				if a.is_empty():
					tage_ohne += 1
				elif int(a.bis) - Markt.heute() == Auftrag.TAGE:
					var s := h + " " + String(a.gut)
					zahl[s] = int(zahl.get(s, 0)) + 1
	print("  Auftraege in 4 x 400 Tagen: ", zahl)
	ok("am Anfang haengen Auftraege (%d von 12)" % start, start >= 10)
	ok("selten sucht einer nichts (%d %% der Tage)" % roundi(tage_ohne / 48.0), tage_ohne < 4800 * 0.35)
	Markt.neu(7)
	for k in 25:
		Markt._tag()
	var h := "kraemer"
	Auftrag._bereit().offen[h] = {"gut": "elektronik", "ziel": "station", "n": 3, "da": 0, "ertrag": 0, "bis": Markt.heute() + 5}
	ok("falsche Ware zaehlt nicht", Auftrag.liefern(h, [["mechanik", "j_ventil", 10]]) == 0 and Auftrag.offen(h).da == 0)
	Auftrag.gekauft(h, "j_sensor")
	ok("von hier gekauft zaehlt nicht", Auftrag.liefern(h, [["elektronik", "j_sensor", 10]]) == 0 and Auftrag.offen(h).da == 0)
	ok("danach zaehlt ein anderer", Auftrag.liefern(h, [["elektronik", "j_sensor", 10]]) == 0 and Auftrag.offen(h).da == 1)
	ok("ueberzaehlige bringen keinen Zuschlag", Auftrag.liefern(h, [["elektronik", "j_sensor", 20], ["elektronik", "j_sensor", 30], ["elektronik", "j_sensor", 900]]) == 30)
	ok("erfuellt: Auftrag weg, mehr Kredit", Auftrag.offen(h).is_empty() and Auftrag.kredit(h) == Auftrag.KREDIT)
	Auftrag._bereit().offen["kontor"] = {"gut": "modul", "ziel": "mond", "n": 2, "da": 1, "ertrag": 9, "bis": Markt.heute() + 1}
	Markt._tag()
	Auftrag.laufen()
	ok("abgelaufen ist abgelaufen", Auftrag.offen("kontor").is_empty())
	var kopie: Dictionary = bytes_to_var(var_to_bytes(Markt.stand))
	ok("laesst sich speichern", kopie.auftraege.fertig[h] == 1)
	Markt.stand.erase("auftraege")
	ok("alter Spielstand ohne Auftraege laeuft weiter", Auftrag.laufen() == "" and Markt.stand.has("auftraege"))


func _los() -> void:
	var m: Node = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for f in 40:
		await physics_frame
	var l: Node = m.laden
	if l == null:
		ok("ort= ist kein Haendlerschiff", false)
	else:
		var h: String = l.schiff
		var g: String = l.art.kauft.keys()[0]
		Auftrag._bereit().offen[h] = {"gut": g, "ziel": "mond", "n": 2, "da": 0, "ertrag": 0, "bis": Markt.heute() + 9}
		var id: String = {"modul": "f_pumpe", "persoenlich": "j_datapad", "schrott": "hl_schrottwuerfel"}[g]
		var geld: int = m.hud.credits
		var bar: int = l.barschaft
		var preise := []
		for k in 2:
			var x := Loot.make(id, id, 2.0, int(Wert.tabelle()[id][0]))
			x.is_module = g == "modul"
			m.level.add_child(x)
			x.global_position = l.waage.node.global_position
			l._auflegen(x)
			for f in 130:
				await physics_frame
			print("     ", l.angebot.preis, " Cr ", l.angebot.zeilen)
			preise.push_back(int(l.angebot.preis))
			l.bedienen(l.waage)
			for f in 40:
				await physics_frame
		var plus := roundi(preise[0] * 0.5)
		ok("das zweite Stueck bringt den Zuschlag (%s)" % [preise], preise[1] > preise[0] + plus)
		ok("bezahlt, was auf dem Schirm stand", m.hud.credits - geld == mini(preise[0] + preise[1], bar))
		ok("Auftrag weg, im Buch darf mehr stehen", Auftrag.offen(h).is_empty() and l._grenze() == int(Wert.daten().kredit) + Auftrag.KREDIT)
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

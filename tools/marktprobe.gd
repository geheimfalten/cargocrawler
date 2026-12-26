extends SceneTree
## Wirtschaft ohne Spiel durchrechnen: godot --headless --path . -s tools/marktprobe.gd -- [tage=600] [saat=7] [zeitung]
## Bleiben Preise in Grenzen und in Bewegung, fahren die Boote verschieden, lohnt Handel, ohne dass man im Kreis reich wird?
const Markt := preload("res://markt.gd")
const Wert := preload("res://wert.gd")
var fehler := 0


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func arg(n: String, sonst: int) -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(n + "="):
			return int(a.get_slice("=", 1))
	return sonst


func _initialize() -> void:
	var n := arg("tage", 600)
	Markt.neu(arg("saat", 7))
	var lagen := {}
	var fahrten := {}
	var weg := {}
	var schleife := 0.0
	var schleife_wo := ""
	var beste: Array = []
	var arten := {}
	var gross := 0
	var t0 := Time.get_ticks_usec()
	for t in n:
		var vorher := {}
		for h: String in Markt.daten().haendler:
			vorher[h] = Markt.stand.boot[h].wo
		var m0: Variant = Markt.stand.meldungen[0] if Markt.stand.meldungen.size() else null
		Markt._tag()
		for m: Dictionary in Markt.stand.meldungen:
			if m.tag == Markt.stand.tag:
				arten[m.text] = int(arten.get(m.text, 0)) + 1
				gross += 1 if m.gross else 0
		for h: String in vorher:
			var b: Dictionary = Markt.stand.boot[h]
			if b.wo == "hin" and vorher[h] == "laden":
				var k := "%s %s" % [h, b.ziel]
				fahrten[k] = int(fahrten.get(k, 0)) + 1
				weg[h] = (weg.get(h, []) as Array) + [b.bis - Markt.stand.tag]
		for z: String in Markt.ziele():
			for g: String in Markt.daten().gueter:
				var k := z + " " + g
				if not lagen.has(k):
					lagen[k] = []
				lagen[k].push_back(Markt.lage(z, g))
		if t % 5 == 0: # beim selben Haendler kaufen und zurueckverkaufen darf nie Gewinn bringen
			var spanne := 0.0
			for id: String in ["f_pumpe", "j_datapad", "r_kleinmotor", "frachtcontainer"]:
				var w := float(Wert.tabelle()[id][0])
				var g: String = Wert.gruppe(id)
				var kauf := INF
				var verkauf := 0.0
				for h: String in Markt.daten().haendler:
					var ein := Wert.kaufpreis(id, h) / w
					var aus := Wert.ankaufpreis(id, h) / w
					kauf = minf(kauf, ein)
					verkauf = maxf(verkauf, aus)
					if aus - ein > schleife:
						schleife = aus - ein
						schleife_wo = "%s %s" % [h, id]
				spanne = maxf(spanne, verkauf - kauf)
			beste.push_back(spanne)
	print("  %d Tage in %.0f ms" % [n, (Time.get_ticks_usec() - t0) / 1000.0])
	var starr := []
	var am_rand := []
	print("  Lage je Ziel und Gut: tiefste, mittlere, hoechste")
	for z: String in Markt.ziele():
		var zeile := "  %-8s" % z
		for g: String in Markt.daten().gueter:
			var v: Array = lagen[z + " " + g]
			var mi: float = v.min()
			var ma: float = v.max()
			zeile += " %s %.2f/%.2f/%.2f" % [g.left(4), mi, v.reduce(func(a: float, b: float) -> float: return a + b) / v.size(), ma]
			if ma - mi < 0.2:
				starr.push_back(z + " " + g)
			if v.filter(func(x: float) -> bool: return x > 2.15 or x < 0.46).size() > v.size() * 0.05:
				am_rand.push_back(z + " " + g)
		print(zeile)
	ok("die meisten Preise bewegen sich, ruhig bleiben %s" % [starr], starr.size() <= 6)
	ok("keiner klebt am Anschlag %s" % [am_rand], am_rand.is_empty())
	var orte: Array = load("res://orbit/system.gd").get_script_constant_map().ORTE
	var gleich: Array = Markt.ziele().values().filter(func(q: Dictionary) -> bool: return orte.any(func(o: Dictionary) -> bool: return o.name == q.name or o.bei == q.bei and q.art != "Station"))
	ok("kein Handelsziel ist ein Reiseziel %s" % [gleich], gleich.is_empty())
	print("  Fahrten ", fahrten)
	for h: String in weg:
		print("  %s: %d Fahrten, im Mittel %.1f Tage hin" % [h, weg[h].size(), weg[h].reduce(func(a: float, b: float) -> float: return a + b) / weg[h].size()])
		ok("%s faehrt zu mindestens drei Zielen" % h, fahrten.keys().filter(func(k: String) -> bool: return k.begins_with(h + " ")).size() >= 3)
	ok("im selben Laden kaufen und verkaufen bringt nichts ein (%.2f %s)" % [schleife, schleife_wo], schleife <= 0.0)
	print("  bester Handel zwischen zwei Laeden: %d %% der Zeit ueber 5 %% Gewinn, hoechstens %d %%" % [roundi(100.0 * beste.filter(func(x: float) -> bool: return x > 0.05).size() / beste.size()), roundi(100.0 * (beste.max() as float))])
	var meld := 0
	for k: String in arten:
		meld += arten[k]
	print("  Schlagzeilen: %d in %d Tagen, davon %d grosse, %d verschiedene, haeufigste %d mal" % [meld, n, gross, arten.size(), arten.values().max()])
	ok("etwa jeden zweiten bis fuenften Tag eine Meldung", float(n) / meld > 0.9 and float(n) / meld < 5.0)
	ok("keine Luecke im Text", not arten.keys().any(func(t: String) -> bool: return t.contains("{") or t.contains("  ")))
	if OS.get_cmdline_user_args().has("zeitung"):
		for m: Dictionary in Markt.schlagzeilen(30):
			print("  Tag %d (vom %d): %s" % [m.sicht, m.tag, m.text])
	var s := var_to_bytes(Markt.stand).size()
	print("  Stand: %d Byte" % s)
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)

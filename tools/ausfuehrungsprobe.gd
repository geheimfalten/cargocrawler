extends "res://tools/stellprobe.gd"
## Wirken die Kennwerte der Ausfuehrungen? godot --headless --fixed-fps 60 --path . -s tools/ausfuehrungsprobe.gd -- ort=pruefschiff ausfuehrungen
## Setzt im Pruefschiff nacheinander jede Ausfuehrung in die Rechnung ein und misst nach.

func nimm(a: String, linie: String) -> void:
	var s := st(a)
	var art: Dictionary = w.arten[s.artname]
	s.art = art.merged(art.varianten[linie], true) if linie != "" else art
	k._key = ""
	neu()

func ausfuehrungen() -> void:
	seed(5)
	neu()
	var zahl := 0
	for art: String in w.arten:
		for linie: String in w.arten[art].get("varianten", {}):
			zahl += 1
			var v: Dictionary = w.arten[art].varianten[linie]
			if not ResourceLoader.exists("res://assets/meshes/%s.res" % v.modell): say(false, "Modell fehlt: " + v.modell)
	say(zahl >= 41, "%d Ausfuehrungen, alle gebacken" % zahl)
	nimm("pumpe", "industrie")
	stell("pumpe", "Druck", 2)
	say(is_equal_approx(k.druck["pumpe.aus"], 12.0) and is_equal_approx(k.druck[ge("triebwerk_1").braucht.sprit], 4.0), "Schwerlastpumpe: 12 bar, der Regler haelt die Triebwerke bei 4")
	nimm("pumpe", "haushalt")
	stell("pumpe", "Druck", 0)
	say(k.schub(ge("triebwerk_1")).stottert, "Haushaltspumpe auf niedrig: Triebwerke stottern")
	nimm("pumpe", "")
	nimm("reaktor", "baureihe1")
	say(k.leistung(st("reaktor")) == 104.0 and not an("kran"), "Reaktor der Baureihe 1: 104 statt 144 kW, der Kran faellt aus")
	nimm("reaktor", "baureihe9")
	say(k.leistung(st("reaktor")) == 204.0, "Reaktor der Baureihe 9: 204 kW")
	nimm("reaktor", "industrie")
	stell("reaktor", "Leistung", 2)
	lauf(60)
	say(an("reaktor") and st("reaktor").waerme < 0.45, "Schwerlastreaktor ohne passende Kuehlung: nach 60 s erst %d %% warm" % roundi(st("reaktor").waerme * 100))
	nimm("reaktor", "")
	nimm("akku", "baureihe9")
	ge("reaktor").an = false
	k.rechnen()
	say(k.versorgung(ge("akku"))[0] == 90.0, "Akkubank der Baureihe 9 traegt 90 kW")
	nimm("akku", "baureihe1")
	ge("reaktor").an = false
	k.rechnen()
	lauf(400)
	say(an("akku") and st("akku").stand > 0.2, "Akkubank der Baureihe 1 haelt laenger: nach 400 s noch %d %%" % roundi(st("akku").stand * 100))
	nimm("akku", "")
	nimm("wasser", "haushalt")
	stell("wasser", "Durchfluss", 2)
	stell("reaktor", "Kühlung", 2)
	stell("reaktor", "Leistung", 2)
	lauf(5)
	say(st("reaktor").rate > 0.0, "Haushalts-Wasseraufbereiter reicht nicht fuer volle Last")
	nimm("wasser", "")
	lauf(60)
	var normal := 1.0 - st("tank_1").stand
	nimm("triebwerk_1", "industrie")
	var stark: float = k.schub(ge("triebwerk_1")).kraft
	lauf(60)
	say(stark == 1.5 and 1.0 - st("tank_1").stand > normal, "Schwerlasttriebwerk: 1,5-facher Schub, mehr Verbrauch")
	nimm("triebwerk_1", "")
	nimm("pumpe", "eigenbau")
	var aus := 0
	var rucke := 0
	var war := true
	for i in 1200:
		k.schritt(0.5)
		if st("tank_1").stand < 0.5: for t in ["tank_1", "tank_2", "reserve"]: st(t).stand = 1.0
		aus += 0 if an("pumpe") else 1
		rucke += 1 if war and not an("pumpe") else 0
		war = an("pumpe")
	say(rucke >= 3 and rucke <= 20 and aus < 80, "Eigenbaupumpe setzt in zehn Minuten %d-mal aus, zusammen %d s" % [rucke, aus / 2])
	nimm("pumpe", "")

extends RefCounted
## Eine Automatik an beliebigem Ort im Level: Rechner, Fuehler, Warnleuchte und Tueren, die nach Regeln schalten (automat.gd).
## Braucht ein Zusatznetz (world/zusatznetz.gd) fuer Kabel und Schleuse. Beispiel fuer Ort E, Tuer schliesst bei Bewegung:
##   var z := Zusatznetz.neu(self)
##   var tuer := z.schleuse("e_tuer", "e_strom", mitte, achse, "bug_auto", "Tür Automatikraum")
##   z.kabel("ANSCHLUSS_MIT_STROM", "e_strom", [Punkte])
##   var a := Automatikraum.neu(self, z, "bug_auto", "e_strom")
##   a.rechner("e_rechner", Transform)                       die Bedienseite zeigt nach -Z
##   a.fuehler("e_fuehler", "fuehler_bewegung", Transform, [Punkte vom Rechner zum Fuehler])
##   a.tuer(tuer, [Punkte vom Rechner zur Tuer])
##   a.regel("e_fuehler", 0, "e_tuer", "Tür", 0)             wenn er meldet, dann zu, danach wieder auf
##   ... alles davon vor sight.setup() und cutter.setup()
##   z.anschliessen()                                        nach _netz()
##   a.anschliessen()                                        gleich danach
## main.gd legt automat.gd dann von selbst an, weil ein Automatikrechner im Bordnetz steht.

var level: Level
var netz: Zusatznetz
var raum := ""
var strom := ""
var _pc := ""
var _teile: Array = []                ## [Name, Art, Knoten]
var _tueren: Array = []
var _regeln: Array = []
var _arten := {}


static func neu(l: Level, z: Zusatznetz, raum_: String, strom_: String) -> RefCounted:
	var a: RefCounted = (load("res://automatikraum.gd") as GDScript).new()
	a.level = l
	a.netz = z
	a.raum = raum_
	a.strom = strom_
	a._arten = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	return a


func rechner(name_: String, xf: Transform3D) -> void:
	_pc = name_
	_stellen(name_, "automatik", xf)


## weg: vom Rechner zum Fuehler. Ein Stromkabel und ein Datenkabel liegen nebeneinander, jedes laesst sich einzeln kappen.
func fuehler(name_: String, art: String, xf: Transform3D, weg: Array) -> void:
	_stellen(name_, art, xf)
	netz.kabel(strom, name_ + ".strom", weg, 0.03)
	netz.kabel(_pc + ".daten", name_ + ".daten", _daneben(weg), 0.022, "daten")


func leuchte(name_: String, xf: Transform3D, weg: Array) -> void:
	_stellen(name_, "warnleuchte", xf)
	netz.kabel(strom, name_ + ".strom", weg, 0.03)
	netz.kabel(_pc + ".daten", name_ + ".daten", _daneben(weg), 0.022, "daten")


## Die Schleuse bekommt ihr Signal vom Rechner. Ohne Signal bleibt sie, wie sie ist.
func tuer(t: Zusatznetz.Teil, weg: Array) -> void:
	_tueren.push_back(t)
	netz.kabel(_pc + ".daten", t.name + ".daten", weg, 0.022, "daten")


## ist: 0 meldet, 1 ist still. key und wert: Einstellung des Geraets und ihre Stufe.
func regel(wenn: String, ist: int, geraet: String, key: String, wert: int, zurueck := true) -> void:
	_regeln.push_back({"wenn": wenn, "ist": ist, "geraet": geraet, "key": key, "wert": wert, "zurueck": zurueck})


func _daneben(weg: Array) -> Array:
	return weg.map(func(p: Vector3) -> Vector3: return p + Vector3(0.05, -0.07, 0.05)) # auch neben senkrechten und laengs laufenden Stuecken


func _stellen(name_: String, art: String, xf: Transform3D) -> void:
	var n := level.stueck(_arten[art].modell, xf, Vector3.ONE, raum, "", true, Look.variant(0.9).duplicate())
	if level.trag:
		level.trag.tie(n, null, xf.origin)
	_teile.push_back([name_, art, n])


func anschliessen() -> void:
	var werk := level.netz as Stellwerk
	var wo := {}
	for q: Array in _teile:
		var g := werk.geraet(q[0], _arten[q[1]].titel)
		g.node = q[2]
		g.koerper = true
		if q[1] == "automatik":
			g.pult = "automatik"
			g.braucht = {"strom": strom}
			g.gibt = {"daten": q[0] + ".daten"} # das Signal kommt aus dem Rechner selbst
		else:
			g.braucht = {"strom": q[0] + ".strom", "daten": q[0] + ".daten"}
		werk.anlegen(g, q[1], _arten[q[1]])
		level.pulte.push_back({"node": q[2], "geraet": g})
		wo[q[0]] = raum
	for t: Zusatznetz.Teil in _tueren:
		t.geraet.braucht["daten"] = t.name + ".daten"
		wo[t.name] = raum
	var alt: Dictionary = level.get_meta("automatik", {"raum": {}, "regeln": []})
	(alt.raum as Dictionary).merge(wo)
	(alt.regeln as Array).append_array(_regeln)
	level.set_meta("automatik", alt)
	werk._nb_zahl = -1
	werk._alt = ""
	werk.rechnen()

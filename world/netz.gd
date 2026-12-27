class_name Netz
extends Node
## Versorgungsnetz eines Schiffs: Strom, Treibstoff, Wasser und Luft, Daten.
## Regeln:
## - Eine Leitung besteht aus einzelnen Rohrstuecken. Fehlt eines oder ist es zerschnitten, fliesst dort nichts mehr.
## - Ein Geraet laeuft, wenn es heil, eingeschaltet und an alles angeschlossen ist, was es braucht.
## - Ein Pult steuert nur, was es ueber Strom und Datenleitung erreicht.
## - Lampen haengen in Reihe hinter dem Verteiler ihres Raums. Ein Schnitt durchs Kabel macht alles dahinter dunkel.
## - Aus offenen Treibstoff- und Wasserleitungen stroemt es, bis das Ventil zu oder die Quelle weg ist. Treibstoff brennt.
## - Steckbare Module (Batteriekern, Navigationscomputer) wirken, sobald sie im Fach sitzen.

class Strang:
	var medium := ""
	var a := ""
	var b := ""
	var r := 0.1
	var teile: Array[Node3D] = []
	var wege: Array = []          ## [von, bis] je Teil
	var bruch: Array[int] = []
	var raeume: Array = []        ## in welchem Zwischenraum jedes Teil liegt

class Geraet:
	var name := ""
	var titel := ""
	var node: Node3D              ## null: hat keinen eigenen Koerper
	var koerper := false
	var teile0 := 1.0
	var gibt := {}                ## Medium -> Anschluss
	var braucht := {}
	var leitet := {}              ## Medium -> [Anschluss, Anschluss]
	var mit: Array = []           ## diese Geraete muessen auch laufen
	var steuert: Array = []
	var pult := ""
	var an := true
	var laeuft := false
	var grund := ""               ## warum es nicht laeuft
	var sperre := ""              ## faellt aus diesem Grund aus, egal was angeschlossen ist
	var geduld := 0.0             ## so lange laeuft es ohne Zulauf weiter
	var frist := 0.0
	var faecher: Array = []       ## Steckfach
	var licht: Array = []         ## Raeume, deren Lampen daran haengen
	var folgt: Callable           ## wird bei jedem Wechsel gerufen

signal gemeldet(text: String)

var level: Level
var straenge: Array[Strang] = []
var geraete := {}
var nass := {}                    ## Medium -> {Anschluss: true}, was gerade versorgt ist
var lecks := {}                   ## Strang -> Leck
var zeigen := false               ## Netzpult: Stoerstellen anzeigen
var bereit := false
var _tick := 0
var _alt := ""


func strang(medium: String, a: String, b: String, r: float) -> Strang:
	var s := Strang.new()
	s.medium = medium
	s.a = a
	s.b = b
	s.r = r
	straenge.push_back(s)
	return s


func geraet(name_: String, titel: String) -> Geraet:
	var g := Geraet.new()
	g.name = name_
	g.titel = titel
	geraete[name_] = g
	return g


static func heil(n: Variant) -> bool:
	if not is_instance_valid(n) or (n as Node).is_queued_for_deletion():
		return false
	if n is Loot:
		return (n as Loot).freeze and (n as Loot).share > 0.75
	return true


func _physics_process(_dt: float) -> void:
	_tick += 1
	if not bereit or _tick % 10 != 0:
		return
	var neu := false
	for s in straenge:
		for k in s.teile.size():
			if not s.bruch.has(k) and not heil(s.teile[k]):
				s.bruch.push_back(k)
				neu = true
	for g: Geraet in geraete.values():
		for f: Steckfach in g.faecher:
			if g.koerper and not heil(g.node): # das Gestell ist zerschnitten, sein Fach haelt nichts mehr
				neu = f.freigeben() or neu
				continue
			neu = f.pruefen() or neu
		if g.frist > 0.0:
			g.frist -= 10.0 / Engine.physics_ticks_per_second
			neu = neu or g.frist <= 0.0
	rechnen()


## Was ist versorgt? Quellen haengen selbst am Netz (Reaktor braucht Wasser, Wasser braucht Strom),
## deshalb wird gerechnet, bis sich nichts mehr aendert.
func rechnen() -> void:
	for runde in 8:
		for m: String in Bauplan.MEDIEN:
			nass[m] = _flut(m)
		var gleich := true
		for g: Geraet in geraete.values():
			var war := g.laeuft
			_stand(g)
			if war != g.laeuft:
				gleich = false
		if gleich:
			break
	var jetzt := ""
	for g: Geraet in geraete.values():
		jetzt += "1" if g.laeuft else "0"
	for s in straenge:
		jetzt += str(s.bruch.size())
	if jetzt == _alt:
		return
	var erst := _alt == ""
	var vorher := _alt
	_alt = jetzt
	var k := 0
	for g: Geraet in geraete.values():
		var anders := erst or vorher[k] != jetzt[k]
		k += 1
		if not anders:
			continue
		if g.folgt.is_valid():
			g.folgt.call(g.laeuft)
		if not erst and g.pult == "" and g.licht.is_empty() and not g.name.begins_with("tank") and not g.name.begins_with("triebwerk"):
			gemeldet.emit("%s läuft" % g.titel if g.laeuft else "%s aus: %s" % [g.titel, g.grund])
	_undicht()


func _flut(m: String) -> Dictionary:
	var da := {}
	var todo := []
	for g: Geraet in geraete.values():
		if g.gibt.has(m) and g.laeuft:
			todo.push_back(g.gibt[m])
	while todo.size():
		var x: String = todo.pop_back()
		if da.has(x):
			continue
		da[x] = true
		for s in straenge:
			if s.medium == m and s.bruch.is_empty() and (s.a == x or s.b == x):
				todo.push_back(s.b if s.a == x else s.a)
		for g: Geraet in geraete.values():
			if g.leitet.has(m) and (g.leitet[m] as Array).has(x) and g.an and (not g.koerper or heil(g.node)):
				todo.append_array(g.leitet[m])
	return da


func _stand(g: Geraet) -> void:
	var ok := true
	g.grund = ""
	if g.koerper and not heil(g.node):
		ok = false
		g.grund = "zerstört"
	elif g.sperre != "":
		ok = false
		g.grund = g.sperre
	elif not g.an:
		ok = false
		g.grund = "ausgeschaltet"
	elif g.faecher.size() and not g.faecher.any(func(f: Steckfach) -> bool: return f.drin != null):
		ok = false
		g.grund = "Fach leer"
	else:
		for n: String in g.mit:
			if geraete.has(n) and not (geraete[n] as Geraet).laeuft:
				ok = false
				g.grund = "%s fehlt" % (geraete[n] as Geraet).titel
		for m: String in g.braucht:
			if not (nass[m] as Dictionary).has(g.braucht[m]):
				ok = false
				g.grund = "kein %s" % {"strom": "Strom", "sprit": "Treibstoff", "wasser": "Wasser", "daten": "Signal"}[m]
				if g.geduld > 0.0 and g.laeuft: # laeuft heiss, bis die Frist um ist
					if g.frist == 0.0:
						g.frist = g.geduld
						gemeldet.emit("%s: %s, Abschaltung in %d s" % [g.titel, g.grund, roundi(g.geduld)])
					ok = g.frist > 0.0
	if ok and g.grund == "":
		g.frist = 0.0
	g.laeuft = ok
	if not ok:
		g.frist = 0.0


## Leck: dort, wo ein Medium noch ansteht und das naechste Rohrstueck fehlt.
func _undicht() -> void:
	for s in straenge:
		if s.medium != "sprit" and s.medium != "wasser":
			continue
		var druck := s.bruch.size() > 0 and ((nass[s.medium] as Dictionary).has(s.a) or (nass[s.medium] as Dictionary).has(s.b))
		if druck and not lecks.has(s):
			var von_a: bool = (nass[s.medium] as Dictionary).has(s.a)
			var k: int = s.bruch.min() if von_a else s.bruch.max()
			var weg: Array = s.wege[k]
			var hin: Vector3 = ((weg[1] - weg[0]) as Vector3).normalized() * (1.0 if von_a else -1.0)
			var at: Vector3 = weg[0] if von_a else weg[1]
			var schnitt := Geometry3D.get_closest_point_to_segment((level.cutter.last_a + level.cutter.last_b) * 0.5, weg[0], weg[1])
			if schnitt.distance_to(level.cutter.last_b) < 3.0:
				at = schnitt
			lecks[s] = Leck.neu(level, at, hin, s.medium)
			gemeldet.emit("Treibstoff tritt aus" if s.medium == "sprit" else "Wasser tritt aus")
		elif not druck and lecks.has(s):
			if is_instance_valid(lecks[s]):
				(lecks[s] as Node).queue_free()
			lecks.erase(s)


## Naechste Bruchstelle, die sich mit diesem Teil flicken laesst: [Strang, Stueck, Ort] oder leer.
const FLICKT := {"r_drahtspule": ["strom", "daten"], "schlauchkupplung": ["sprit", "wasser"]}


func bruchstelle(at: Vector3, id: String, weit := 1.6) -> Array:
	var out := []
	var bd := weit
	for s in straenge:
		if not (FLICKT.get(id, []) as Array).has(s.medium):
			continue
		for k in s.bruch:
			var q := Geometry3D.get_closest_point_to_segment(at, s.wege[k][0], s.wege[k][1])
			if q.distance_to(at) < bd:
				bd = q.distance_to(at)
				out = [s, k, q]
	return out


func flicken(q: Array) -> void:
	var s: Strang = q[0]
	var k: int = q[1]
	s.teile[k] = level.leitung(s.wege[k][0], s.wege[k][1], s.r * 0.8, s.medium, true, s.raeume[k])
	s.bruch.erase(k)
	gemeldet.emit("%s geflickt" % {"strom": "Stromleitung", "daten": "Datenleitung", "sprit": "Treibstoffleitung", "wasser": "Wasserleitung"}[s.medium])
	rechnen()


## Zeilen fuer die Anzeige am Pult: [Text, in Ordnung]
func zeilen(g: Geraet) -> Array:
	var out := []
	if g.pult == "netz":
		for m: String in Bauplan.MEDIEN:
			var n := 0
			for s in straenge:
				if s.medium == m:
					n += s.bruch.size()
			out.push_back(["%s: %s" % [Bauplan.MEDIEN[m][0], "in Ordnung" if n == 0 else "%d Bruchstelle%s" % [n, "" if n == 1 else "n"]], n == 0])
		return out
	for k: String in g.steuert:
		var x: Geraet = geraete[k]
		out.push_back(["%s: %s" % [x.titel, "läuft" + (", Abschaltung in %d s" % ceili(x.frist) if x.frist > 0.0 else "") if x.laeuft else x.grund], x.laeuft and x.frist <= 0.0])
	if g.pult == "ventil":
		out.push_back(["offen" if g.an else "geschlossen", g.an])
	return out


## Taste B: das Pult schaltet, was es erreicht. Liefert eine Meldung.
func bedienen(g: Geraet) -> String:
	if g.pult == "ventil":
		g.an = not g.an
		rechnen()
		return "Ventil offen" if g.an else "Ventil geschlossen"
	if not g.laeuft:
		return "%s ist tot: %s" % [g.titel, g.grund]
	if g.has_meta("antwort"): # falsch angepasster Rechner (world/jenseits.gd)
		return (g.get_meta("antwort") as Callable).call()
	if g.pult == "netz":
		zeigen = not zeigen
		return "Störstellen werden angezeigt" if zeigen else "Anzeige aus"
	var an: bool = not (geraete[g.steuert[0]] as Geraet).an
	for k: String in g.steuert:
		(geraete[k] as Geraet).an = an
	rechnen()
	var x: Geraet = geraete[g.steuert[0]]
	return "%s %s" % [x.titel, "läuft" if x.laeuft else ("aus" if not an else "startet nicht: " + x.grund)]

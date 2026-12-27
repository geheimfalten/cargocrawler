class_name Stellwerk
extends Netz
## Bordnetz mit Einstellungen, Regeln in KONZEPT_MODULE.md. Welche Stufen es gibt, steht im Steckbrief (tools/steckbriefe.py).
## - Strom: Jede Quelle liefert so viele kW, wie sie kann. Reicht es nicht, faellt aus, was den hoechsten Rang hat.
## - Druck: Tanks geben 3 bar, die Pumpe hebt ihn an, der Druckregler begrenzt ihn. Triebwerke brauchen rund 4 bar.
## - Waerme: Reaktor und Triebwerke werden heiss, wenn Leistung und Kuehlung nicht zusammenpassen, und schalten ab.
## - Vorrat: Tanks und Akkubank werden leer. Lecks kosten Vorrat, und damit Gewicht und Wert des Tanks.
## Was wann ausfaellt, steht hier. Wie es aussieht, macht das Schiff ueber `gestellt`.

const KW_REAKTOR := [100.0, 150.0, 220.0]
const KW_KUEHLUNG := [2.0, 6.0, 20.0]
const KW_AKKU := 45.0
const KW_LADEN := 15.0
const AKKU_SEKUNDEN := 240.0          ## so lange traegt eine volle Akkubank ihre volle Last
const TANKDRUCK := 3.0
const PUMPE := [3.0, 5.0, 8.0]
const REGLER := [2.0, 4.0, 6.0]
const DRUCK_MIN := 3.5                ## darunter stottert ein Haupttriebwerk
const DRUCK_MAX := 5.5                ## darueber wird es heiss
const PLATZT := 6.0                   ## ab hier platzen geflickte und angeschnittene Rohre
const PLATZT_NACH := 4.0
const GEMISCH_KG := [0.7, 1.0, 1.6]
const SCHUB := [0.33, 0.67, 1.0]
const DUESE := [0.6, 1.0, 1.3]        ## Kraft der Steuerduese je Gemisch
const KG_TRIEBWERK := 0.5             ## Treibstoff je Sekunde bei vollem Schub
const KG_DUESE := 0.1
const KG_LECK := 1.2
const LEER_WERT := 0.35               ## so viel ist ein leerer Tank noch wert

class Stellung:
	var g: Netz.Geraet
	var art: Dictionary
	var artname := ""
	var werte := {}                   ## Einstellung -> Stufe, bei Verteilern Anschluss -> 0 oder 1
	var waerme := 0.0                 ## 0 kalt, 1 schaltet ab
	var rate := 0.0                   ## Waerme je Sekunde
	var heiss := false                ## abgeschaltet, kuehlt noch
	var stand := 1.0                  ## Vorrat in Tank oder Akkubank
	var abwurf := false               ## bekommt gerade keinen Strom zugeteilt
	var wert0 := 0
	var kg0 := 0.0

	var ruckt := 0.0                  ## so lange setzt es noch aus (Wackelkontakt)

	## Kennwert der Ausfuehrung, sonst der des Standardmodells.
	func kenn(name_: String, sonst: Variant) -> Variant:
		return (art.get("kennwerte", {}) as Dictionary).get(name_, sonst)

signal gestellt(g: Netz.Geraet)      ## Einstellung, Druck, Waerme oder Zufuhr haben sich geaendert

var stellungen := {}                  ## Name -> Stellung
var druck := {}                       ## Anschluss -> bar
var zeit := true                      ## false: Waerme, Vorrat und Lastgrenzen ruhen (fuer Proben)
var offen := false                    ## das Einstellpult ist aufgeschlagen
var pultbild: CanvasLayer
var kaltstart := {}                   ## Name -> true: dieser Reaktor startet auch ohne Kuehlwasser und haelt dann, bis er zu heiss ist
var kuehlhilfe := {}                  ## Reaktor -> zusaetzliche Kuehlstufen (world/bordgeraete.gd)
var _key := ""
var _uhr := 0
var _wackel := {}                     ## [Strang, Stueck] als Text -> Sekunden unter zu hohem Druck
var _geflickt := {}                   ## Rohr -> true
var _abgeworfen: Array = []


func anlegen(g: Netz.Geraet, artname: String, art: Dictionary) -> Stellung:
	var s := Stellung.new()
	s.g = g
	s.artname = artname
	s.art = art
	for e: String in art.get("einstellungen", {}):
		var q: Dictionary = art.einstellungen[e]
		s.werte[e] = int(q.start)
		if q.get("an", false):
			s.werte[e] = 1 if g.an else 0
	if g.node is Loot:
		s.wert0 = (g.node as Loot).value
		s.kg0 = (g.node as Loot).kg
	stellungen[g.name] = s
	_key = ""
	return s


func stufe(name_: String, einstellung: String, sonst := 1) -> int:
	var s: Stellung = stellungen.get(name_)
	return int(s.werte.get(einstellung, sonst)) if s else sonst


# --- Einstellen ------------------------------------------------------------------------------------------

## Alle Einstellungen eines Geraets: [Schluessel, Titel, Stufen, Folgen]. Verteiler haben eine je belegtem Abgang.
func einstellungen(g: Netz.Geraet) -> Array:
	var out := []
	var s: Stellung = stellungen.get(g.name)
	if s == null:
		return out
	for e: String in s.art.get("einstellungen", {}):
		var q: Dictionary = s.art.einstellungen[e]
		out.push_back([e, e, q.stufen, q.folge])
	if s.art.get("abgaenge", false):
		for x: String in g.leitet.get("strom", []):
			var ziel := _ziel(x)
			if ziel != "":
				out.push_back([x, "Abgang: " + ziel, ["aus", "ein"], ["dort fehlen Strom und Signal", "Strom und Signal gehen durch"]])
	return out


## Was haengt am anderen Ende dieses Anschlusses?
func _ziel(x: String) -> String:
	for s in straenge:
		if s.medium == "strom" and (s.a == x or s.b == x):
			var h: Netz.Geraet = geraete.get((s.b if s.a == x else s.a).get_slice(".", 0))
			return h.titel if h else ""
	return "Lampen" if (stellungen[x.get_slice(".", 0)] as Stellung).werte.has("licht:" + x) else ""


## Das Lampenkabel dieses Verteilers beginnt an diesem Abgang.
func lampen_an(x: String) -> void:
	(stellungen[x.get_slice(".", 0)] as Stellung).werte["licht:" + x] = 1


func licht_offen(g: Netz.Geraet) -> bool:
	var s: Stellung = stellungen.get(g.name)
	if s:
		for k: String in s.werte:
			if k.begins_with("licht:") and int(s.werte.get(k.trim_prefix("licht:"), 1)) == 0:
				return false
	return true


func stellen(g: Netz.Geraet, einstellung: String, wert: int) -> void:
	var s: Stellung = stellungen[g.name]
	for q: Array in einstellungen(g):
		if q[0] == einstellung:
			wert = clampi(wert, 0, (q[2] as Array).size() - 1)
	s.werte[einstellung] = wert
	if (s.art.einstellungen.get(einstellung, {}) as Dictionary).get("an", false):
		g.an = wert == 1
	rechnen()
	gestellt.emit(g)


## Geraete, die sich vom Steuercomputer aus einstellen lassen: alle, zu denen sein Signal kommt.
func fern(g: Netz.Geraet) -> Array[Netz.Geraet]:
	var out: Array[Netz.Geraet] = []
	if not g.laeuft:
		return out
	var da := _lauf("daten", [g.gibt.get("daten", "")])
	for h: Netz.Geraet in geraete.values():
		if h == g or einstellungen(h).is_empty() or h.koerper and not heil(h.node):
			continue
		var kabel: Array = [h.braucht.get("strom", ""), h.gibt.get("strom", "")] + (h.leitet.get("strom", []) as Array)
		if kabel.any(func(x: String) -> bool: return x != "" and da.has(x)):
			out.push_back(h)
	return out


func bedienbar(g: Netz.Geraet) -> bool:
	return g.pult == "ventil" or einstellungen(g).size() > 0 and (not g.koerper or heil(g.node))


func hinweis(g: Netz.Geraet) -> String:
	if g.has_meta("hinweis"):
		return g.get_meta("hinweis")
	return "B: einstellen" if _einstellbar(g) else "B: ein oder aus"


func _einstellbar(g: Netz.Geraet) -> bool:
	var s: Stellung = stellungen.get(g.name)
	return g.pult == "" and s != null and (einstellungen(g).size() > 0 or s.art.get("fern", false))


func bedienen(g: Netz.Geraet) -> String:
	if g.has_meta("rig"): # ferngesteuertes Geraet, etwa die Railgun: main.gd steuert es wie einen Greifarm
		var rig: Variant = g.get_meta("rig")
		if not g.laeuft:
			return "%s ist tot: %s" % [g.titel, g.grund]
		if not is_instance_valid(rig) or not (rig as ShipArm).whole():
			return "%s antwortet nicht: beschädigt" % g.titel
		level.get_parent().call("_take_rig", rig)
		return ""
	if _einstellbar(g):
		if (stellungen[g.name] as Stellung).art.get("fern", false) and not g.laeuft:
			return "%s ist tot: %s" % [g.titel, g.grund]
		if pultbild:
			pultbild.call("auf", g)
		return ""
	var t := super(g)
	for s: Stellung in stellungen.values(): # Schalter und Einstellung "ein" sind dasselbe
		for e: String in s.art.get("einstellungen", {}):
			if s.art.einstellungen[e].get("an", false):
				s.werte[e] = 1 if s.g.an else 0
	return t


func zeilen(g: Netz.Geraet) -> Array:
	var out := super(g) if g.pult != "" else []
	if g.pult == "":
		for q: Array in einstellungen(g).slice(0, 4):
			out.push_back(["%s: %s" % [q[1], q[2][_wert(g, q[0])]], true])
	return out + zustand(g)


func _wert(g: Netz.Geraet, k: String) -> int:
	if ((stellungen[g.name] as Stellung).art.get("einstellungen", {}).get(k, {}) as Dictionary).get("an", false):
		return int(g.an) # der Schalter selbst gilt, egal wer ihn umgelegt hat
	return int((stellungen[g.name] as Stellung).werte.get(k, 1))


func wert(g: Netz.Geraet, k: String) -> int:
	return _wert(g, k)


## Messwerte am Geraet: [Text, in Ordnung]
func zustand(g: Netz.Geraet) -> Array:
	var out := []
	var s: Stellung = stellungen.get(g.name)
	if s == null:
		return out
	if s.waerme > 0.02:
		var t := "Wärme %d %%" % roundi(s.waerme * 100.0)
		if s.heiss:
			t += ", überhitzt, kühlt ab"
		elif s.rate > 0.0:
			t += ", schaltet in %d s ab" % ceili((1.0 - s.waerme) / s.rate)
		out.push_back([t, s.rate <= 0.0 and not s.heiss])
	match s.artname:
		"reaktor", "akkubank":
			var q := versorgung(g)
			out.push_back(["Verbrauch %d von %d kW" % [roundi(q[1]), roundi(q[0])], q[1] <= q[0]])
			if s.artname == "akkubank":
				out.push_back(["Ladung %d %%" % roundi(s.stand * 100.0), s.stand > 0.15])
			elif g.braucht.has("wasser") and int(s.werte["Kühlung"]) > stufe_wasser(g):
				out.push_back(["Das Wasser reicht nicht für diese Kühlung", false])
		"triebwerk", "steuerduese", "druckregler", "pumpe":
			var p := triebwerksdruck(s) if g.braucht.has("sprit") else float(druck.get(_ausgang(g), 0.0))
			var gut := s.artname != "triebwerk" or p >= DRUCK_MIN and p <= DRUCK_MAX
			out.push_back([("Druck %.0f bar" % p) + ("" if gut else (", zu niedrig" if p < DRUCK_MIN else ", zu hoch")), gut])
	if g.has_meta("zeilen"):
		out.append_array((g.get_meta("zeilen") as Callable).call())
	if s.art.has("vorrat"):
		out.push_back(["Vorrat %d %%" % roundi(s.stand * 100.0), s.stand > 0.15])
	return out


# --- Rechnen ---------------------------------------------------------------------------------------------

func rechnen() -> void:
	if not bereit:
		return
	var key := _eingang()
	if key == _key:
		return
	_key = key
	_gemerkt.clear()
	for s: Stellung in stellungen.values():
		s.abwurf = false
	_ausgleich()
	var raus: Array = []
	while zeit:
		var s := _zuviel()
		if s == null:
			break
		s.abwurf = true
		raus.push_back(s.g.titel)
		_ausgleich()
	_druck()
	_melden()
	if raus.size() and raus != _abgeworfen:
		gemeldet.emit("Überlast, abgeschaltet: " + ", ".join(PackedStringArray(raus.slice(0, 3))) + (" und %d weitere" % (raus.size() - 3) if raus.size() > 3 else ""))
	_abgeworfen = raus
	_undicht()
	for s: Stellung in stellungen.values():
		gestellt.emit(s.g)


## Nach dem Aufbau kam ein Geraet oder Kabel dazu oder weg.
func neu_verdrahtet() -> void:
	_nb_zahl = -1
	_besitzer.clear()
	_alt = "" # die Liste der Geraete ist nicht mehr dieselbe
	neu_rechnen()


func neu_rechnen() -> void:
	_key = ""
	rechnen()


## Alles, wovon das Ergebnis abhaengt. Aendert sich nichts, wird nicht gerechnet.
func _eingang() -> String:
	var t := PackedStringArray(["1" if zeit else "0"])
	for g: Netz.Geraet in geraete.values():
		var s: Stellung = stellungen.get(g.name)
		t.push_back("%d%d%d%s" % [int(g.an), int(not g.koerper or heil(g.node)), g.faecher.filter(func(f: Steckfach) -> bool: return f.drin != null).size(), g.sperre])
		if s:
			t.push_back("%s%d%d%d" % [str(s.werte.values()) + str(int(s.ruckt > 0.0)), int(s.heiss), int(s.stand > 0.0), int(s.stand >= 1.0)])
	for s in straenge:
		t.push_back(str(s.bruch))
	return "|".join(t)


func _ausgleich() -> void:
	for runde in 10:
		for m: String in Bauplan.MEDIEN:
			nass[m] = _flut(m)
		var gleich := true
		for g: Netz.Geraet in geraete.values():
			var war := g.laeuft
			_stand(g)
			gleich = gleich and war == g.laeuft
		if gleich:
			return


func _flut(m: String) -> Dictionary:
	var quellen := []
	var reserve := []
	for g: Netz.Geraet in geraete.values():
		if g.gibt.has(m) and g.laeuft:
			var s: Stellung = stellungen.get(g.name)
			if s and s.artname == "akkubank":
				if int(s.werte.Betrieb) == 0 and zeit:
					continue
				if int(s.werte.Betrieb) == 1 or not zeit:
					reserve.push_back(g.gibt[m])
					continue
			quellen.push_back(g.gibt[m])
	var da := _lauf(m, quellen).duplicate()
	for x: String in reserve: # springt nur ein, wo sonst nichts ankommt
		if not da.has(x):
			da.merge(_lauf(m, [x]))
	return da


var _gemerkt := {}                    ## Ergebnisse von _lauf. Gelten, bis sich am Netz etwas aendert


## Alle Anschluesse, die von hier aus erreichbar sind. Das Ergebnis nicht veraendern, es wird wiederverwendet.
func _lauf(m: String, von: Array) -> Dictionary:
	var merk := m + ",".join(PackedStringArray(von))
	if _gemerkt.has(merk):
		return _gemerkt[merk]
	var da := {}
	_gemerkt[merk] = da
	var todo := von.duplicate()
	var nb: Dictionary = _nachbarn().get(m, {})
	while todo.size():
		var x: String = todo.pop_back()
		if da.has(x) or x == "" or _zu(x):
			continue
		da[x] = true
		for q: Array in nb.get(x, []):
			if (q[0] as Netz.Strang).bruch.is_empty():
				todo.push_back(q[1])
		var g: Netz.Geraet = _leiter[m].get(x)
		if g and g.an and (not g.koerper or heil(g.node)):
			for y: String in g.leitet[m]:
				if not da.has(y):
					todo.push_back(y)
	return da


var _nb := {}                         ## Medium -> Anschluss -> [[Strang, anderes Ende]]
var _leiter := {}                     ## Medium -> Anschluss -> Geraet, das ihn weiterleitet
var _besitzer := {}                   ## Anschluss -> Stellung, nur bei Verteilern
var _nb_zahl := -1


## Wer haengt an wem? Leitungen kommen nach dem Aufbau keine mehr dazu, geschnitten wird nur ihr Zustand.
func _nachbarn() -> Dictionary:
	if _nb_zahl == straenge.size() + geraete.size() * 1000:
		return _nb
	_nb_zahl = straenge.size() + geraete.size() * 1000
	_nb = {}
	_leiter = {}
	for m: String in Bauplan.MEDIEN:
		_nb[m] = {}
		_leiter[m] = {}
	for s in straenge:
		for q: Array in [[s.a, s.b], [s.b, s.a]]:
			if not _nb[s.medium].has(q[0]):
				_nb[s.medium][q[0]] = []
			_nb[s.medium][q[0]].push_back([s, q[1]])
	for g: Netz.Geraet in geraete.values():
		for m: String in g.leitet:
			for x: String in g.leitet[m]:
				_leiter[m][x] = g
				if stellungen.has(g.name) and (stellungen[g.name] as Stellung).art.get("abgaenge", false):
					_besitzer[x] = stellungen[g.name]
	return _nb


## Am Verteiler ausgeschalteter Abgang: die Verbindung endet an seinem Stecker.
func _zu(x: String) -> bool:
	var s: Stellung = _besitzer.get(x)
	return s != null and int(s.werte.get(x, 1)) == 0


func _stand(g: Netz.Geraet) -> void:
	var s: Stellung = stellungen.get(g.name)
	if s and s.artname == "verteiler" and g.leitet.has("strom"): # Strom an irgendeinem Abgang genuegt
		for x: String in g.leitet.strom:
			if (nass.strom as Dictionary).has(x):
				g.braucht["strom"] = x
				break
	var war := g.laeuft
	super(g)
	if s == null:
		return
	if s.artname == "reaktor" and zeit and (war or kaltstart.has(g.name)) and g.grund == "kein Wasser" and s.waerme < 1.0:
		g.laeuft = true # laeuft ohne Kuehlung weiter, bis er zu heiss ist
	if s.heiss:
		g.laeuft = false
		g.grund = "überhitzt"
	elif g.laeuft and s.stand <= 0.0 and int(s.werte.get("Betrieb", 1)) != 0: # beim Laden zaehlt eine leere Akkubank mit
		g.laeuft = false
		g.grund = "leer"
	elif g.laeuft and s.ruckt > 0.0:
		g.laeuft = false
		g.grund = "Wackelkontakt"
	elif g.laeuft and s.abwurf:
		g.laeuft = false
		g.grund = "zu wenig Strom"


# --- Strom -----------------------------------------------------------------------------------------------

func last(s: Stellung) -> float:
	var l: Variant = s.art.get("last", 0.0)
	if s.artname == "akkubank":
		return KW_LADEN if int(s.werte.Betrieb) == 0 and s.stand < 1.0 and s.g.laeuft else 0.0
	if not s.g.laeuft:
		return 0.0
	if l is Array:
		var e := "Schub" if s.werte.has("Schub") else String((s.art.einstellungen as Dictionary).keys()[0])
		return float(l[int(s.werte[e])])
	return float(l)


func leistung(s: Stellung) -> float:
	if not s.g.laeuft:
		return 0.0
	if s.art.has("liefert"):
		return float(s.art.liefert)
	if s.artname == "reaktor":
		return float(s.kenn("kw", KW_REAKTOR)[int(s.werte.Leistung)]) - KW_KUEHLUNG[int(s.werte["Kühlung"])]
	if s.artname == "akkubank" and int(s.werte.Betrieb) > 0:
		return float(s.kenn("kw", KW_AKKU)) if int(s.werte.Betrieb) == 2 or not _fremdstrom(s) else 0.0
	return 0.0


## Bekommt die Akkubank Strom von woanders?
func _fremdstrom(s: Stellung) -> bool:
	var quellen := []
	for q: Stellung in stellungen.values():
		if q != s and q.g.laeuft and q.g.gibt.has("strom") and not (q.artname == "akkubank" and int(q.werte.Betrieb) < 2):
			quellen.push_back(q.g.gibt.strom)
	return _lauf("strom", quellen).has(s.g.gibt.strom)


## [kW Angebot, kW Bedarf, Verbraucher] in dem Teil des Netzes, an dem diese Quelle haengt.
func versorgung(g: Netz.Geraet) -> Array:
	var da := _lauf("strom", [g.gibt.strom])
	var gibt := 0.0
	var nimmt := 0.0
	var wer: Array[Stellung] = []
	for s: Stellung in stellungen.values():
		if da.has(s.g.gibt.get("strom", "")):
			gibt += leistung(s)
			nimmt += last(s)
		elif da.has(s.g.braucht.get("strom", "")):
			var l := last(s)
			nimmt += l
			if l > 0.0:
				wer.push_back(s)
	for s: Stellung in stellungen.values(): # Kondensatorbaenke springen nur ein, wenn es nicht reicht
		if s.artname == "kondensator" and da.has(s.g.braucht.get("strom", "")):
			if nimmt > gibt and gibt > 0.0 and s.g.laeuft and s.stand > 0.0 and not s.g.has_meta("leer"):
				gibt += 60.0
				s.g.set_meta("hilft", true)
			elif s.g.has_meta("hilft"):
				s.g.remove_meta("hilft")
	return [gibt, nimmt, wer]


## Naechstes Geraet, das bei Ueberlast ausfaellt, oder null.
func _zuviel() -> Stellung:
	for q: Stellung in stellungen.values():
		if q.g.gibt.has("strom") and q.g.laeuft and leistung(q) > 0.0:
			var v := versorgung(q.g)
			if v[1] > v[0]:
				var best: Stellung = null
				for s: Stellung in v[2]:
					if best == null or float(s.art.rang) > float(best.art.rang):
						best = s
				return best
	return null


# --- Druck -----------------------------------------------------------------------------------------------

func _druck() -> void:
	druck = {}
	var todo := []
	for s: Stellung in stellungen.values():
		if s.g.gibt.has("sprit") and s.g.laeuft:
			todo.push_back([s.g.gibt.sprit, TANKDRUCK])
	while todo.size():
		var q: Array = todo.pop_back()
		var x: String = q[0]
		var p: float = q[1]
		if float(druck.get(x, 0.0)) >= p:
			continue
		druck[x] = p
		for e: Array in _nachbarn().sprit.get(x, []):
			if (e[0] as Netz.Strang).bruch.is_empty():
				todo.push_back([e[1], p])
		var g: Netz.Geraet = _leiter.sprit.get(x)
		if g == null or not g.an or g.koerper and not heil(g.node):
			continue
		var s: Stellung = stellungen.get(g.name)
		if s and s.artname in ["pumpe", "druckregler"]: # nur in Pfeilrichtung
			if x != _ausgang(g):
				var aus: float = p
				if s.artname == "druckregler":
					aus = minf(p, float(s.kenn("bar", REGLER)[int(s.werte.Enddruck)]))
				elif g.laeuft:
					aus = maxf(p, float(s.kenn("bar", PUMPE)[int(s.werte.Druck)]))
				todo.push_back([_ausgang(g), aus])
			continue
		for y: String in g.leitet.sprit:
			if y != x:
				todo.push_back([y, p])


## Hinter der Pumpe oder dem Regler. In den aelteren Bauplaenen heissen die Anschluesse anders, der Ausgang steht dort hinten.
func _ausgang(g: Netz.Geraet) -> String:
	var l: Array = g.leitet.get("sprit", [""])
	return g.name + ".aus" if l.has(g.name + ".aus") else String(l[-1])


## Druck am Triebwerk. Schiffe ohne Treibstoffpumpe haben eine im Triebwerk, dort stimmt er immer.
func triebwerksdruck(s: Stellung) -> float:
	return 4.0 if s.kenn("eigenpumpe", false) else float(druck.get(s.g.braucht.get("sprit", ""), TANKDRUCK))


## Schub eines Triebwerks: {kraft 0..1, stottert, gemisch, waerme}
func schub(g: Netz.Geraet) -> Dictionary:
	var s: Stellung = stellungen[g.name]
	var p := triebwerksdruck(s)
	var stottert := s.artname == "triebwerk" and p < DRUCK_MIN
	var k: float = SCHUB[int(s.werte.Schub)] if s.artname == "triebwerk" else DUESE[int(s.werte.Gemisch)]
	k *= float(s.kenn("kraft", 1.0))
	return {"kraft": k * (0.5 if stottert else 1.0), "stottert": stottert, "gemisch": int(s.werte.get("Gemisch", 1)), "waerme": s.waerme}


# --- Melden ----------------------------------------------------------------------------------------------

func _melden() -> void:
	var jetzt := ""
	for g: Netz.Geraet in geraete.values():
		jetzt += "1" if g.laeuft else "0"
	var erst := _alt == ""
	var vorher := _alt
	_alt = jetzt
	var k := 0
	for g: Netz.Geraet in geraete.values():
		var anders := erst or vorher[k] != jetzt[k]
		k += 1
		if not anders:
			continue
		if g.folgt.is_valid():
			g.folgt.call(g.laeuft)
		if not erst and g.pult == "" and g.licht.is_empty() and not _ruckelt(g) and not g.has_meta("still") and not g.name.begins_with("tank") and not g.name.begins_with("triebwerk") and g.grund != "zu wenig Strom":
			gemeldet.emit("%s läuft" % g.titel if g.laeuft else "%s aus: %s" % [g.titel, g.grund])


## Aussetzer meldet niemand, man sieht und hoert sie.
func _ruckelt(g: Netz.Geraet) -> bool:
	return stellungen.has(g.name) and ((stellungen[g.name] as Stellung).art.get("kennwerte", {}) as Dictionary).has("aussetzer")


func flicken(q: Array) -> void:
	super(q)
	var n: Node3D = (q[0] as Netz.Strang).teile[q[1]]
	_geflickt[n.get_instance_id()] = true


# --- Was mit der Zeit geschieht --------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	super(dt)
	_uhr += 1
	if not bereit or not zeit or _uhr % 30 != 0:
		return
	schritt(30.0 / Engine.physics_ticks_per_second)


func schritt(dt: float) -> void:
	for s: Stellung in stellungen.values():
		if s.art.get("waerme", false) or s.artname == "triebwerk":
			_waermen(s, dt)
		_rucken(s, dt)
	_verbrauchen(dt)
	_platzen(dt)
	rechnen()


## Selbst Gebautes setzt ab und zu kurz aus. Licht flackert, Triebwerke stocken.
func _rucken(s: Stellung, dt: float) -> void:
	if s.ruckt > 0.0:
		s.ruckt = maxf(0.0, s.ruckt - dt)
	elif s.g.laeuft and s.art.has("kennwerte") and randf() < dt / float(s.kenn("aussetzer", INF)):
		s.ruckt = randf_range(0.5, 1.6)


## Kuehlung, die das Wasser hergibt: so hoch wie der Durchfluss des Aufbereiters, ohne Wasser keine.
func stufe_wasser(g: Netz.Geraet) -> int:
	if not (nass.get("wasser", {}) as Dictionary).has(g.braucht.get("wasser", "")):
		return -1
	var best := 1
	for s: Stellung in stellungen.values():
		if s.artname == "wasseraufbereiter" and s.g.laeuft:
			best = int(s.kenn("stufen", [0, 1, 2])[int(s.werte.Durchfluss)])
	return best


func _waermen(s: Stellung, dt: float) -> void:
	var war := s.waerme
	var kalt := -1.0 / 40.0
	s.rate = kalt
	if s.g.laeuft:
		if s.artname == "reaktor":
			var kuehl := int(s.werte["Kühlung"]) # ohne Wasseranschluss kuehlt er an der Luft
			if s.g.braucht.has("wasser"):
				kuehl = mini(kuehl, stufe_wasser(s.g))
			var zuviel := float(int(s.werte.Leistung) - kuehl) - float(kuehlhilfe.get(s.g.name, 0.0))
			s.rate = zuviel / 80.0 * float(s.kenn("waerme", 1.0)) if zuviel > 0 else kalt
		else:
			var q := schub(s.g)
			var p := triebwerksdruck(s)
			var hitze: float = [1.0, 0.0, -1.0][q.gemisch] + (0.6 if p > DRUCK_MAX else 0.0)
			hitze = hitze * SCHUB[int(s.werte.Schub)] - 0.35
			s.rate = hitze / 22.0 * float(s.kenn("waerme", 1.0)) if hitze > 0.0 else kalt
	s.waerme = clampf(s.waerme + s.rate * dt, 0.0, 1.0)
	s.g.frist = (1.0 - s.waerme) / s.rate if s.rate > 0.0 and s.g.laeuft else 0.0 # die Pulte zeigen "Abschaltung in ..."
	if s.rate > 0.0 and war < 0.4 and s.waerme >= 0.4:
		gemeldet.emit("%s wird heiß, Abschaltung in %d s" % [s.g.titel, ceili((1.0 - s.waerme) / s.rate)])
	if s.waerme >= 1.0 and s.g.laeuft:
		s.heiss = true
		if s.artname == "triebwerk" or kaltstart.has(s.g.name): # zuendet nicht von selbst wieder
			s.g.an = false
	elif s.heiss and s.waerme < 0.4:
		s.heiss = false
	if absf(s.waerme - war) > 0.0001:
		gestellt.emit(s.g)


func _verbrauchen(dt: float) -> void:
	var bedarf := []                  # [Medium, Anschluss, kg]
	for s: Stellung in stellungen.values():
		if s.artname == "triebwerk" and s.g.laeuft:
			bedarf.push_back(["sprit", s.g.braucht.sprit, KG_TRIEBWERK * float(s.kenn("verbrauch", 1.0)) * SCHUB[int(s.werte.Schub)] * GEMISCH_KG[int(s.werte.Gemisch)] * dt])
		elif s.artname == "steuerduese" and s.g.laeuft:
			bedarf.push_back(["sprit", s.g.braucht.sprit, KG_DUESE * float(s.kenn("verbrauch", 1.0)) * GEMISCH_KG[int(s.werte.Gemisch)] * dt])
		elif s.artname == "akkubank":
			if int(s.werte.Betrieb) == 0:
				if s.g.laeuft and _fremdstrom(s):
					s.stand = minf(1.0, s.stand + dt * KW_LADEN / float(s.kenn("kw", KW_AKKU)) / float(s.kenn("sekunden", AKKU_SEKUNDEN)))
			elif leistung(s) > 0.0:
				var v := versorgung(s.g)
				s.stand = maxf(0.0, s.stand - dt * minf(1.0, float(v[1]) / maxf(float(v[0]), 1.0)) / float(s.kenn("sekunden", AKKU_SEKUNDEN)))
	for s: Netz.Strang in lecks:
		var x := s.a if (nass[s.medium] as Dictionary).has(s.a) else s.b
		bedarf.push_back([s.medium, x, KG_LECK * dt * maxf(1.0, float(druck.get(x, 0.0)) / TANKDRUCK)])
	for q: Array in bedarf:
		var da := _lauf(q[0], [q[1]])
		var tanks := []
		for s: Stellung in stellungen.values():
			if s.art.has("vorrat") and s.stand > 0.0 and s.g.laeuft and (s.g.gibt.has(q[0]) and da.has(s.g.gibt[q[0]]) or q[0] == "wasser" and _roh(s, da)):
				tanks.push_back(s)
		var voll := 0.0
		for s: Stellung in tanks:
			voll += s.stand * float(s.art.vorrat)
		for s: Stellung in tanks: # alle leeren sich gleichmaessig
			s.stand = maxf(0.0, s.stand - float(q[2]) / maxf(voll, 0.001) * s.stand)
			if s.stand < 0.005:
				s.stand = 0.0
			_wiegen(s)


## Der Wassertank speist ueber den Aufbereiter, das Leck dahinter haengt mittelbar an ihm.
func _roh(s: Stellung, da: Dictionary) -> bool:
	for a: Stellung in stellungen.values():
		if a.artname == "wasseraufbereiter" and a.g.laeuft and da.has(a.g.gibt.wasser) and a.g.braucht.has("wasser") and _lauf("wasser", [a.g.braucht.wasser]).has(s.g.gibt.get("wasser", "-")):
			return true
	return false


## Ein leerer Tank ist leichter und weniger wert.
func _wiegen(s: Stellung) -> void:
	if not (s.g.node is Loot) or not heil(s.g.node):
		return
	var l := s.g.node as Loot
	l.kg = s.kg0 - (1.0 - s.stand) * float(s.art.vorrat)
	l.mass = maxf(l.kg, 0.25)
	l.value = int(s.wert0 * lerpf(LEER_WERT, 1.0, s.stand))


## Unter hohem Druck geben geflickte und angeschnittene Rohre nach.
func _platzen(dt: float) -> void:
	var hoch: Array[Netz.Strang] = []
	for s in straenge:
		if s.medium == "sprit" and s.bruch.is_empty() and maxf(druck.get(s.a, 0.0), druck.get(s.b, 0.0)) >= PLATZT:
			hoch.push_back(s)
	if hoch.is_empty():
		_wackel.clear()
		return
	var schwach := {}
	for q in level.cutter.fixed:
		if q.hold < 0.97 and is_instance_valid(q.node):
			schwach[q.node.get_instance_id()] = true
	for s in hoch:
		for k in s.teile.size():
			if not is_instance_valid(s.teile[k]):
				continue
			var id := s.teile[k].get_instance_id()
			if not schwach.has(id) and not _geflickt.has(id):
				continue
			if not _wackel.has(id):
				_wackel[id] = 0.0
				gemeldet.emit("Zu hoher Druck: Ein beschädigtes Rohr gibt nach")
			_wackel[id] += dt
			if _wackel[id] >= PLATZT_NACH:
				_bersten(s, k)


func _bersten(s: Netz.Strang, k: int) -> void:
	var n := s.teile[k]
	_wackel.erase(n.get_instance_id())
	_geflickt.erase(n.get_instance_id())
	var mitte: Vector3 = ((s.wege[k][0] as Vector3) + (s.wege[k][1] as Vector3)) * 0.5
	Fx.sparks(mitte)
	for q in level.cutter.fixed.duplicate():
		if q.node == n and q.task < 0:
			level.cutter.loosen(q, Vector3.ZERO)
			break
	if not s.bruch.has(k):
		s.bruch.push_back(k)
	gemeldet.emit("Rohr geplatzt")

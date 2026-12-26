extends RefCounted
## Leute und Schriftstuecke zum Markt: Zettel, Briefe, Aushaenge und Lieferscheine. Texte in data/post.json, Regeln in KONZEPT_WIRTSCHAFT.md.
## - Gerechnet wird nur in markt.gd. Hier wird gelesen, was dort geschieht, und jemand schreibt etwas dazu.
## - echo: Antwort auf ein Ereignis des Markts, so viele Tage spaeter, wie die Nachricht unterwegs ist.
## - alltag: eigene kleine Ereignisse in drei Schritten (vorher, dann, danach). wirkt: aendert einen Ankaufspreis, solange es dauert.
## - faeden: Geschichten in festen Schritten. Lieferscheine gehoeren zu Fahrten, die es wirklich gab.
## Jedes Papier ist ein Eintrag wie in data/papiere.json, der Teilekatalog legt es aus und zeigt es.
## Alles Veraenderliche liegt in Markt.stand.post und wird damit mitgespeichert.

const Markt := preload("res://markt.gd")
const HOECHSTENS := 60               ## so viele ungelesene Papiere hebt die Welt auf
const JE_ORT := 4                    ## so viele liegen hoechstens gleichzeitig an einem Ort, die neuesten
const VORLAUF := 14                  ## so viele Tage Post liegen schon da, wenn man anfaengt
const PAUSE := 45                    ## Tage, bis sich etwas Alltaegliches wiederholt

static var _d := {}


static func daten() -> Dictionary:
	if _d.is_empty():
		_d = JSON.parse_string(FileAccess.get_file_as_string("res://data/post.json"))
	return _d


static func _bereit() -> Dictionary:
	Markt._bereit()
	if not Markt.stand.has("post"):
		var r := RandomNumberGenerator.new()
		r.seed = int(Markt.stand.saat) + 1
		var f := {}
		for k in (daten().faeden as Array).size():
			f[daten().faeden[k].id] = [0, int(Markt.stand.tag) - 9 + 4 * k]
		Markt.stand["post"] = {"tag": int(Markt.stand.tag) - VORLAUF, "wuerfel": r.state, "nr": 4510, "papiere": [], "wartet": [], "laeuft": [], "ruhe": {}, "echos": {}, "boote": {}, "faeden": f, "zuletzt": {}}
	return Markt.stand.post


## Nach jedem Schritt des Markts aufrufen, holt versaeumte Tage nach.
static func laufen() -> void:
	var s := _bereit()
	if s.tag >= Markt.stand.tag:
		return
	var r := RandomNumberGenerator.new()
	r.seed = Markt.stand.saat
	r.state = s.wuerfel
	while s.tag < Markt.stand.tag:
		s.tag += 1
		_echos(s, r)
		_alltag(s, r)
		_faeden(s)
		if int(s.tag) % 9 == 0:
			_kurszettel(s, r)
		for q: Array in (s.wartet as Array).duplicate():
			if s.tag >= q[0]:
				s.wartet.erase(q)
				_ablegen(s, q[1])
	_boote(s, r)
	s.wuerfel = r.state


# --- Was geschieht -----------------------------------------------------------------------------------------

static func _echos(s: Dictionary, r: RandomNumberGenerator) -> void:
	var da := {}
	for e: Dictionary in Markt.stand.ereignisse:
		var k := "%s %s" % [e.ziel, e.gut]
		da[k] = true
		if not s.echos.has(k) and daten().echo.has(k):
			s.echos[k] = true
			_schicken(s, daten().echo[k].dann, int(s.tag) + Markt.alter(e.ziel), r)
	for k: String in (s.echos as Dictionary).keys():
		if not da.has(k):
			s.echos.erase(k)
			_schicken(s, daten().echo[k].danach, int(s.tag) + Markt.alter(k.get_slice(" ", 0)), r)


static func _alltag(s: Dictionary, r: RandomNumberGenerator) -> void:
	for q: Dictionary in (s.laeuft as Array).duplicate():
		if s.tag >= q.bis:
			s.laeuft.erase(q)
			s.ruhe[q.id] = int(s.tag) + PAUSE
	if s.laeuft.size() >= 2 or r.randf() > 0.14:
		return
	var wahl: Array = daten().alltag.filter(func(e: Dictionary) -> bool:
		return int(s.ruhe.get(e.id, -99)) <= s.tag and not s.laeuft.any(func(q: Dictionary) -> bool: return q.id == e.id) and _passt(e))
	if wahl.is_empty():
		return
	var e: Dictionary = wahl[r.randi() % wahl.size()]
	var ab := int(s.tag) + 3
	s.laeuft.push_back({"id": e.id, "ab": ab, "bis": ab + int(e.tage)})
	_schicken(s, e.vorher, s.tag, r)
	_schicken(s, e.dann, ab, r)
	_schicken(s, e.danach, ab + int(e.tage), r)


static func _passt(e: Dictionary) -> bool:
	if not e.has("wenn"):
		return true
	var v := Markt.an(e.wenn.haendler, e.wenn.gut)
	return v > float(e.wenn.get("ueber", 0.0)) and v < float(e.wenn.get("unter", 9.0))


static func _gerade() -> Array:
	var s: Dictionary = Markt.stand.get("post", {})
	return daten().alltag.filter(func(e: Dictionary) -> bool:
		return s.has("laeuft") and s.laeuft.any(func(q: Dictionary) -> bool: return q.id == e.id and Markt.stand.tag >= q.ab and Markt.stand.tag < q.bis))


## Faktor auf den Ankauf eines Haendlers, von markt.gd gefragt. Legt nichts an, sonst riefen sich beide im Kreis.
static func faktor(h: String, g: String) -> float:
	var m := 1.0
	for e: Dictionary in _gerade():
		for w: Array in e.get("wirkt", []):
			if w[0] == h and w[1] == g:
				m *= float(w[2])
	return m


## Was die Laufschrift dieses Haendlers gerade ausserdem sagt
static func laufschrift(h: String) -> Array:
	var out := []
	for e: Dictionary in _gerade():
		if e.has("laufschrift") and e.laufschrift[0] == h:
			out.push_back(e.laufschrift[1])
	return out


static func _faeden(s: Dictionary) -> void:
	for f: Dictionary in daten().faeden:
		var z: Array = s.faeden[f.id]
		if z[0] < (f.schritte as Array).size() and s.tag >= z[1]:
			_ablegen(s, _brief(f.schritte[z[0]], f.schritte[z[0]].text[0]))
			z[0] += 1
			z[1] = int(s.tag) + int(f.abstand)


## Faehrt ein Boot los oder kommt es zurueck, bleibt beim Haendler der Durchschlag liegen.
static func _boote(s: Dictionary, r: RandomNumberGenerator) -> void:
	for h: String in Markt.daten().haendler:
		var b: Dictionary = Markt.stand.boot[h]
		var war: String = s.boote.get(h, "laden")
		s.boote[h] = b.wo
		if war == b.wo or b.wo == "laden":
			continue
		var posten := []
		for g: String in b.ladung:
			var n := roundi(b.ladung[g])
			if n > 0 and posten.size() < 4:
				posten.push_back([str(n), _ziehen(s, "w" + g, daten().ware[g], r)])
		if posten.is_empty():
			continue
		s.nr += r.randi_range(1, 9)
		var hier: String = Markt.daten().haendler[h].name
		var dort: String = Markt.ziele()[b.ziel].name
		var hin: bool = b.wo == "hin"
		_ablegen(s, {"ort": h, "modell": "pa_frachtbrief", "titel": "%s %d" % ["Frachtbrief" if hin else "Ladeliste", s.nr],
			"felder": [["Absender", hier if hin else dort], ["Empfänger", dort if hin else hier], ["Tag", str(s.tag)]],
			"posten": posten, "vermerk": _ziehen(s, "vermerk", daten().bausteine.vermerk, r), "ziel": h})


static func _kurszettel(s: Dictionary, r: RandomNumberGenerator) -> void:
	var g: Array = Markt.daten().haendler.kraemer.gueter.keys()
	g.sort_custom(func(a: String, b: String) -> bool: return Markt.an("kraemer", a) > Markt.an("kraemer", b))
	var x := func(k: String) -> String: return ("x %.2f" % Markt.an("kraemer", k)).replace(".", ",")
	var t: String = _setzen(s, _ziehen(s, "kurs", daten().kurszettel, r), r)
	t = t.format({"hoch": Markt.daten().gueter[g[0]], "hoch_x": x.call(g[0]), "tief": Markt.daten().gueter[g[-1]], "tief_x": x.call(g[-1])})
	_ablegen(s, _brief({"form": "Preise von Tag %d" % s.tag, "von": "pasternak", "ort": "kraemer"}, t))


# --- Papiere -----------------------------------------------------------------------------------------------

static func _schicken(s: Dictionary, liste: Array, tag: int, r: RandomNumberGenerator) -> void:
	for q: Dictionary in liste:
		s.wartet.push_back([tag + int(q.get("nach", 0)), _brief(q, _setzen(s, _ziehen(s, str(hash(q.text)), q.text, r), r))])


## Nie zweimal hintereinander dasselbe
static func _ziehen(s: Dictionary, was: String, liste: Array, r: RandomNumberGenerator) -> String:
	var k := r.randi() % liste.size()
	if liste.size() > 1 and k == int(s.zuletzt.get(was, -1)):
		k = (k + 1) % liste.size()
	s.zuletzt[was] = k
	return liste[k]


static func _setzen(s: Dictionary, t: String, r: RandomNumberGenerator) -> String:
	for k: String in daten().bausteine:
		if t.contains("{#%s}" % k):
			t = t.replace("{#%s}" % k, _ziehen(s, k, daten().bausteine[k], r))
	return t


static func _brief(q: Dictionary, t: String) -> Dictionary:
	var wer: Dictionary = daten().schreiber[q.von]
	var felder := [["Von", wer.name], ["Stelle", wer.stelle]]
	if q.has("an"):
		felder.push_back(["An", daten().schreiber[q.an].name])
	return {"ort": q.ort, "modell": "pa_anhaenger" if q.form in ["Zettel", "Randnotiz"] else "pa_frachtbrief", "titel": q.titel if q.has("titel") else q.form,
		"felder": felder, "posten": [], "vermerk": t, "ziel": daten().zu_hause.get(q.von, q.ort), "brief": true}


static func _ablegen(s: Dictionary, p: Dictionary) -> void:
	s.nr += 1
	p["id"] = "post_%d" % s.nr
	p["tag"] = s.tag
	p["raum"] = daten().raum[p.ort]
	p["anteil"] = [0.25 + fposmod(s.nr * 0.37, 0.5), 0.35 + fposmod(s.nr * 0.23, 0.35), 0.15 + fposmod(s.nr * 0.61, 0.7)]
	s.papiere.push_back(p)
	var gelesen: Array = (load("res://katalog.gd") as GDScript).get("papiere")
	var offen: Array = s.papiere.filter(func(q: Dictionary) -> bool: return not gelesen.has(q.id))
	if offen.size() > HOECHSTENS: # was man gelesen hat, bleibt im Katalog
		s.papiere.erase(offen[0])


static func papiere() -> Array:
	laufen()
	return _bereit().papiere


## Was davon gerade an einem Ort liegt: die neuesten, die man noch nicht gelesen hat.
static func hier(ort: String, gelesen: Array) -> Array:
	var da: Array = papiere().filter(func(p: Dictionary) -> bool: return p.ort == ort and not gelesen.has(p.id))
	return da.slice(-JE_ORT)

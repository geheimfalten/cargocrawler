extends RefCounted
## Auftraege der Haendler: Fehlt am Ziel der naechsten Fahrt etwas, sucht der Laden eine feste Zahl davon und zahlt einen Zuschlag.
## Regeln in KONZEPT_HANDEL.md, die Saetze der Haendler stehen in data/markt.json ("auftrag", Platzhalter).
## - Ein Auftrag je Haendler. Er haengt einfach da, man muss ihn nicht annehmen. Verkauft wird wie immer auf der Waage.
## - Jedes passende Stueck wird normal bezahlt. Ist die Zahl voll, kommt ZUSCHLAG auf alles, was dafuer abgegeben wurde.
## - Was im selben Laden gekauft wurde, zaehlt nicht. Sonst liesse sich im Kreis verkaufen.
## - Jeder erfuellte Auftrag erhoeht, was man anschreiben lassen darf.
## Alles Veraenderliche liegt in Markt.stand.auftraege und wird damit mitgespeichert.

const Markt := preload("res://markt.gd")
const ZUSCHLAG := 0.5
const AB := 1.08                     ## so knapp muss es am Ziel mindestens sein
const TAGE := 18                     ## so lange gilt ein Auftrag, ein Tag ist eine Minute
const PAUSE := 3                     ## Tage bis zum naechsten
const MENGE := {"modul": 2, "elektronik": 5, "komponente": 2, "mechanik": 5, "persoenlich": 5, "nahrung": 3, "schrott": 3, "container": 4} ## nach dem, was ein Schiff hergibt
const KREDIT := 100                  ## je erfuelltem Auftrag mehr im Buch
const KREDIT_MAL := 3


static func _bereit() -> Dictionary:
	Markt._bereit()
	if not Markt.stand.has("auftraege"):
		Markt.stand["auftraege"] = {"tag": int(Markt.stand.tag), "offen": {}, "ab": {}, "fertig": {}, "gekauft": {}, "zuletzt": {}}
		for h: String in Markt.daten().haendler:
			_neu(h)
	return Markt.stand.auftraege


## Nach jedem Schritt des Markts aufrufen. Liefert einen Satz, wenn ein neuer Auftrag dazukam, sonst "".
static func laufen() -> String:
	var s := _bereit()
	if s.tag >= Markt.stand.tag:
		return ""
	s.tag = int(Markt.stand.tag)
	var t := ""
	for h: String in Markt.daten().haendler:
		if s.offen.has(h):
			if s.tag >= int(s.offen[h].bis):
				s.offen.erase(h)
				s.ab[h] = int(s.tag) + PAUSE
		elif s.tag >= int(s.ab.get(h, 0)) and _neu(h):
			t = "%s: gesucht werden %s" % [Markt.daten().haendler[h].name, was(h)]
	return t


## Das Gut, das am Ziel der naechsten Fahrt fehlt und womit dieser Haendler am liebsten handelt. Nicht zweimal hintereinander dasselbe.
static func _neu(h: String) -> bool:
	var s: Dictionary = Markt.stand.auftraege
	var z := Markt.fuer(h)
	var best := ""
	var hoch := 0.0
	for g: String in Markt.daten().haendler[h].gueter:
		var v := (Markt.bekannt(z, g) - 1.0) * float(Markt.daten().haendler[h].gueter[g])
		if Markt.bekannt(z, g) > AB and v > hoch and s.zuletzt.get(h, "") != g:
			hoch = v
			best = g
	if best == "":
		return false
	s.zuletzt[h] = best
	s.offen[h] = {"gut": best, "ziel": z, "n": MENGE[best], "da": 0, "ertrag": 0, "bis": int(Markt.stand.tag) + TAGE}
	return true


## Der offene Auftrag eines Haendlers, leer: gerade keiner
static func offen(h: String) -> Dictionary:
	return _bereit().offen.get(h, {})


static func fertig(h: String) -> int:
	return int(_bereit().fertig.get(h, 0))


static func kredit(h: String) -> int:
	return KREDIT * mini(fertig(h), KREDIT_MAL)


## "5 x Elektronik"
static func was(h: String) -> String:
	var a := offen(h)
	return "" if a.is_empty() else "%d x %s" % [a.n, Markt.daten().gueter[a.gut]]


static func noch(h: String) -> String:
	var t := maxi(1, int(offen(h).bis) - int(Markt.stand.tag))
	return "noch %d Tag%s" % [t, "" if t == 1 else "e"]


static func kurz(h: String) -> String:
	var a := offen(h)
	return "" if a.is_empty() else "Gesucht: %s, %d von %d da, %s" % [was(h), a.da, a.n, noch(h)]


## Was der Haendler selbst dazu schreibt
static func satz(h: String) -> String:
	var a := offen(h)
	if a.is_empty():
		return ""
	var wo: String = Markt.ziele()[a.ziel].in
	var gut: String = Markt.daten().gueter[a.gut]
	return String(Markt.daten().haendler[h].auftrag).format({"n": a.n, "gut": gut, "GUT": gut.to_upper(), "ziel": wo, "Ziel": wo[0].to_upper() + wo.substr(1), "ZIEL": wo.to_upper(), "bis": a.bis})


## Haendler, die diese Warengruppe gerade suchen
static func sucht(g: String) -> Array:
	return Markt.daten().haendler.keys().filter(func(h: String) -> bool: return offen(h).get("gut", "") == g)


## Im Laden gekauft: zaehlt dort nicht mehr
static func gekauft(h: String, id: String) -> void:
	var k: Dictionary = _bereit().gekauft
	if not k.has(h):
		k[h] = {}
	k[h][id] = int(k[h].get(id, 0)) + 1


## teile: [[Gruppe, Modell, Preis]]. Rechnet nur: {zaehlt, ertrag, voll, plus}
static func vorschau(h: String, teile: Array) -> Dictionary:
	var out := {"zaehlt": 0, "ertrag": 0, "voll": false, "plus": 0, "fremd": 0}
	var a := offen(h)
	if a.is_empty():
		return out
	var von_hier: Dictionary = (_bereit().gekauft.get(h, {}) as Dictionary).duplicate()
	for q: Array in teile:
		if q[0] != a.gut or int(a.da) + int(out.zaehlt) >= int(a.n):
			continue
		if int(von_hier.get(q[1], 0)) > 0:
			von_hier[q[1]] -= 1
			out.fremd += 1
			continue
		out.zaehlt += 1
		out.ertrag += int(q[2])
	out.voll = int(a.da) + int(out.zaehlt) >= int(a.n)
	out.plus = roundi((int(a.ertrag) + int(out.ertrag)) * ZUSCHLAG)
	return out


## Verkauft. -> Zuschlag, wenn der Auftrag damit voll ist, sonst 0
static func liefern(h: String, teile: Array) -> int:
	var s := _bereit()
	var v := vorschau(h, teile)
	var k: Dictionary = s.gekauft.get(h, {})
	for q: Array in teile: # wieder beim Laden, von dem es kam
		if int(k.get(q[1], 0)) > 0:
			k[q[1]] -= 1
	if v.zaehlt == 0:
		return 0
	var a: Dictionary = s.offen[h]
	a.da += v.zaehlt
	a.ertrag += v.ertrag
	if not v.voll:
		return 0
	s.offen.erase(h)
	s.ab[h] = int(Markt.stand.tag) + PAUSE
	s.fertig[h] = fertig(h) + 1
	return v.plus

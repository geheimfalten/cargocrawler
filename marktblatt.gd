extends RefCounted
## Blaetter der Gruppe Markt im Teilekatalog: die Zeitung, vier Handelsziele und die Boote der drei Haendler.
## Gerechnet wird in markt.gd, hier wird nur gemalt. k ist der Katalog, von ihm kommen Schriften und Felder.
const Markt := preload("res://markt.gd")
const Auftrag := preload("res://auftrag.gd")
const System := preload("res://orbit/system.gd")
const TEUER := Color("a8321f")
const BILLIG := Color("2c6b3a")


static func blaetter() -> Array:
	var out := [{"id": "markt_zeitung", "gruppe": "Markt", "markt": "zeitung", "name": "Der Ringbote", "typ": "", "hersteller": "zeitung", "zweck": "Was in den Sektoren passiert und was es für deine Ladung heißt."}]
	out.push_back({"id": "markt_auftraege", "gruppe": "Markt", "markt": "auftraege", "name": "Aufträge", "typ": "", "hersteller": "markt", "zweck": "Was die Händler gerade suchen. Annehmen muss man nichts, abgeben reicht."})
	for z: String in Markt.ziele():
		var d: Dictionary = Markt.ziele()[z]
		out.push_back({"id": "markt_" + z, "gruppe": "Markt", "markt": z, "name": d.name, "typ": d.art, "hersteller": "markt", "zweck": d.text})
	out.push_back({"id": "markt_boote", "gruppe": "Markt", "markt": "boote", "name": "Boote der Händler", "typ": "", "hersteller": "markt", "zweck": "Die Läden bleiben, wo sie sind. Ihre Boote bringen weg, was du verkaufst, und holen neue Ware."})
	return out


## Schlagzeilen seit dem letzten Lesen
static func ungelesen() -> int:
	return Markt.schlagzeilen().filter(func(m: Dictionary) -> bool: return m.sicht > int(Markt.stand.gelesen)).size()


static func _feld(k: Node) -> Rect2:
	return k._feld(0).merge(k._feld(1)).merge(k._feld(3)).grow(-16)


static func _mal(v: float) -> String:
	return ("x %.2f" % v).replace(".", ",")


static func _wort_fuer(v: float) -> String:
	return "sehr knapp" if v > 1.45 else ("knapp" if v > 1.12 else ("im Überfluss" if v < 0.72 else ("reichlich" if v < 0.9 else "normal")))


static func malen(k: Node, g: Control, was: String, ink: Color, matt: Color, fein: Color) -> void:
	match was:
		"zeitung":
			_zeitung(k, g, ink, matt, fein)
		"boote":
			_boote(k, g, ink, matt, fein)
		"auftraege":
			_auftraege(k, g, ink, matt, fein)
		_:
			_ziel(k, g, was, ink, matt, fein)


static func _zeitung(k: Node, g: Control, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(k)
	var liste := Markt.schlagzeilen(14)
	Markt.stand.gelesen = Markt.heute()
	k._wort(g, Vector2(f.position.x, f.position.y + 36), Markt.daten().zeitung, 40, ink, k._fett, f.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	g.draw_line(Vector2(f.position.x, f.position.y + 50), Vector2(f.end.x, f.position.y + 50), ink, 2.0)
	k._wort(g, Vector2(f.position.x, f.position.y + 66), "Tag %d" % Markt.heute(), 13, matt)
	k._wort(g, Vector2(f.position.x, f.position.y + 66), "Preis: ein Blick", 13, matt, null, f.size.x, HORIZONTAL_ALIGNMENT_RIGHT)
	g.draw_line(Vector2(f.position.x, f.position.y + 74), Vector2(f.end.x, f.position.y + 74), ink, 1.0)
	var y := f.position.y + 84
	var kopf := liste.filter(func(m: Dictionary) -> bool: return m.gross)
	if kopf.size(): # die groesste Neuigkeit steht oben
		y += k._absatz(g, Vector2(f.position.x, y), kopf[0].text, 27, ink, f.size.x, k._fett) + 4
		k._wort(g, Vector2(f.position.x, y + 13), _herkunft(kopf[0]), 13, matt)
		y += 24
		liste.erase(kopf[0])
	for m: Dictionary in liste:
		var hoch: float = k._absatz_hoch(m.text, 15, f.size.x - 128)
		if y + hoch + 12 > f.end.y:
			break
		g.draw_line(Vector2(f.position.x, y), Vector2(f.end.x, y), fein)
		k._wort(g, Vector2(f.position.x, y + 19), "Tag %d" % m.tag, 13, matt)
		k._absatz(g, Vector2(f.position.x + 64, y + 5), m.text, 15, ink, f.size.x - 128)
		if m.gut != "":
			var v := Markt.bekannt(m.ziel, m.gut)
			_pfeil(g, Vector2(f.end.x - 18, y + 13), v)
		y += hoch + 12


static func _herkunft(m: Dictionary) -> String:
	var her: int = Markt.heute() - int(m.tag)
	return "%s, %s" % [Markt.ziele()[m.ziel].name, "von heute" if her == 0 else ("von gestern" if her == 1 else "vor %d Tagen" % her)]


## Dreieck nach oben: teuer. Nach unten: billig
static func _pfeil(g: Control, at: Vector2, v: float) -> void:
	if absf(v - 1.0) < 0.1:
		g.draw_line(at - Vector2(5, 0), at + Vector2(5, 0), Color(0, 0, 0, 0.35), 2.0)
		return
	var s := -1.0 if v > 1.0 else 1.0
	g.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -5 * s), at + Vector2(6, -5 * s), at + Vector2(0, 6 * s)]), TEUER if v > 1.0 else BILLIG)


## Tabelle eines Ziels: wie knapp ist was, und wie kam es dazu
static func _ziel(k: Node, g: Control, z: String, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(k)
	var a := Markt.alter(z)
	k._wort(g, Vector2(f.position.x, f.position.y + 14), "Was dort gezahlt wird, %s" % ("Stand heute" if a == 0 else ("Stand gestern" if a == 1 else "Stand vor %d Tagen" % a)), 14, matt)
	k._wort(g, Vector2(f.position.x + 356, f.position.y + 14), "die letzten 30 Tage", 14, matt)
	var y := f.position.y + 28
	var hoch := minf(64.0, (f.end.y - y) / 8.0)
	var gueter: Array = Markt.daten().gueter.keys()
	gueter.sort_custom(func(x: String, w: String) -> bool: return Markt.bekannt(z, x) > Markt.bekannt(z, w))
	for gut: String in gueter:
		var v := Markt.bekannt(z, gut)
		var c := TEUER if v > 1.12 else (BILLIG if v < 0.9 else ink)
		var m := y + hoch * 0.5
		g.draw_line(Vector2(f.position.x, y), Vector2(f.end.x, y), fein)
		k._wort(g, Vector2(f.position.x, m - 2), Markt.daten().gueter[gut], 17, ink, k._fett)
		k._wort(g, Vector2(f.position.x, m + 16), _wort_fuer(v), 13, c)
		# Balken ab der Mitte: rechts teurer, links billiger als normal
		var mx := f.position.x + 200
		var b := (v - 1.0) * (54.0 if v > 1.0 else 90.0)
		g.draw_rect(Rect2(minf(mx, mx + b), m - 8, absf(b), 14), c)
		g.draw_line(Vector2(mx, m - 13), Vector2(mx, m + 11), ink, 1.5)
		k._wort(g, Vector2(f.position.x + 276, m + 5), _mal(v), 15, ink)
		var alle: Array = Markt.stand.verlauf[z][gut]
		var reihe: Array = alle.slice(0, maxi(2, alle.size() - a))
		var x0 := f.position.x + 356
		var breit := f.end.x - x0 - 4
		g.draw_line(Vector2(x0, m), Vector2(x0 + breit, m), fein) # normal
		var p := PackedVector2Array()
		for i in reihe.size():
			p.push_back(Vector2(x0 + breit * i / maxf(1.0, reihe.size() - 1), m - clampf(float(reihe[i]) - 1.0, -0.5, 1.0) * hoch * 0.46))
		g.draw_polyline(p, c, 2.0, true)
		g.draw_circle(p[-1], 3.0, c)
		y += hoch


static func _boote(k: Node, g: Control, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(k)
	var y := f.position.y
	var hoch := f.size.y / 3.0
	for h: String in Markt.daten().haendler:
		var d: Dictionary = Markt.daten().haendler[h]
		var ziel := Markt.fuer(h)
		g.draw_line(Vector2(f.position.x, y), Vector2(f.end.x, y), fein)
		k._wort(g, Vector2(f.position.x, y + 28), d.name, 23, ink, k._fett)
		k._wort(g, Vector2(f.position.x + 150, y + 27), "%s. %s" % [d.typ, d.regel], 14, matt)
		k._wort(g, Vector2(f.position.x, y + 50), "Boot %s" % Markt.fahrplan(h), 15, ink)
		k._wort(g, Vector2(f.position.x, y + 74), "Kauft jetzt für: %s, %s" % [Markt.ziele()[ziel].name, _weg(Markt.tage(d.bei, Markt.ort(ziel)))], 15, ink, k._fett)
		var x := f.position.x
		var gueter: Array = d.gueter.keys()
		gueter.sort_custom(func(a: String, b: String) -> bool: return Markt.an(h, a) > Markt.an(h, b))
		for gut: String in gueter:
			var v := Markt.an(h, gut)
			k._wort(g, Vector2(x, y + 102), Markt.daten().gueter[gut], 14, matt)
			k._wort(g, Vector2(x, y + 124), "zahlt " + _mal(v), 16, TEUER if v > 1.12 else (BILLIG if v < 0.9 else ink), k._fett)
			var vk := Markt.vk(h, gut)
			k._wort(g, Vector2(x, y + 143), "verkauft " + _mal(vk), 13, matt)
			x += 142
		y += hoch


## Je Haendler ein Zettel: was fehlt, wie viel schon da ist, was dazugehoert
static func _auftraege(k: Node, g: Control, ink: Color, matt: Color, fein: Color) -> void:
	var f := _feld(k)
	var y := f.position.y
	var hoch := f.size.y / 3.0
	for h: String in Markt.daten().haendler:
		var d: Dictionary = Markt.daten().haendler[h]
		var a := Auftrag.offen(h)
		g.draw_line(Vector2(f.position.x, y), Vector2(f.end.x, y), fein)
		k._wort(g, Vector2(f.position.x, y + 28), d.name, 23, ink, k._fett)
		var ort := System.wo(h, true)
		k._wort(g, Vector2(f.position.x + 150, y + 27), "liegt hier: " + System.ORTE[ort].name if ort >= 0 else "", 14, matt)
		if a.is_empty():
			k._wort(g, Vector2(f.position.x, y + 58), "Sucht gerade nichts Bestimmtes.", 15, matt)
			y += hoch
			continue
		k._wort(g, Vector2(f.position.x, y + 27), Auftrag.noch(h), 14, matt, null, f.size.x, HORIZONTAL_ALIGNMENT_RIGHT)
		k._wort(g, Vector2(f.position.x, y + 56), Auftrag.was(h), 19, TEUER, k._fett)
		for i in int(a.n): # ein Kaestchen je Stueck
			var r := Rect2(f.position.x + 200 + i * 26, y + 40, 19, 19)
			if i < int(a.da):
				g.draw_rect(r, BILLIG)
			g.draw_rect(r, ink, false, 1.5)
		if int(a.ertrag) > 0:
			k._wort(g, Vector2(f.position.x + 350, y + 55), "Zuschlag bisher %d Cr" % roundi(int(a.ertrag) * Auftrag.ZUSCHLAG), 14, BILLIG)
		var tief: float = k._absatz(g, Vector2(f.position.x, y + 68), Auftrag.satz(h), 15, ink, f.size.x)
		k._absatz(g, Vector2(f.position.x, y + 74 + tief), _dazu(k, a.gut), 13, matt, f.size.x)
		y += hoch


## Beispiele, damit klar ist, was als Elektronik oder Mechanik gilt
static func _dazu(k: Node, gut: String) -> String:
	if gut == "modul":
		return "Zählt: jedes ausgebaute Schiffsmodul, vom Fühler bis zum Reaktor."
	var t: Dictionary = k.Wert.tabelle()
	var ids: Array = t.keys().filter(func(id: String) -> bool: return t[id][2] == gut and ResourceLoader.exists("res://assets/meshes/%s.res" % id))
	return "Zählt zum Beispiel: %s." % ", ".join(PackedStringArray(ids.slice(0, 5).map(func(id: String) -> String: return t[id][3])))


static func _weg(t: float) -> String:
	return "%d Tag%s" % [roundi(t), "" if roundi(t) == 1 else "e"]


static func spalte(k: Node, g: Control, was: String, at: Vector2, w: float, ink: Color, matt: Color) -> float:
	var y := at.y
	var zeilen := []
	if was == "zeitung":
		k._wort(g, Vector2(at.x, y + 13), "Wer gerade am meisten zahlt", 13, matt)
		y += 22
		for gut: String in Markt.daten().gueter:
			var best := ""
			var hoch := 0.0
			for h: String in Markt.daten().haendler:
				var v: float = k.Wert.faktor(k.Wert.daten().haendler[h], gut, 0.0, h)
				if v > hoch:
					hoch = v
					best = h
			k._wort(g, Vector2(at.x, y + 13), Markt.daten().gueter[gut], 14, ink)
			k._wort(g, Vector2(at.x + 110, y + 13), Markt.daten().haendler[best].name, 14, ink, k._fett)
			k._wort(g, Vector2(at.x, y + 13), "%d %% vom Wert" % roundi(hoch * 100.0), 14, TEUER if hoch > 1.0 else ink, null, w, HORIZONTAL_ALIGNMENT_RIGHT)
			y += 21
		y += 6
		return y + k._absatz(g, Vector2(at.x, y), "Pfeil nach oben: dort knapp und teuer. Nach unten: dort billig.", 13, matt, w)
	if was == "boote":
		return y + k._absatz(g, Vector2(at.x, y), "Ein Händler zahlt mehr für das, was am Ziel seiner nächsten Fahrt fehlt. Kommt sein Boot voll zurück, wird die Ware bei ihm billiger. Solange du im Laden bist, bleiben seine Preise stehen.", 14, ink, w)
	if was == "auftraege":
		y += k._absatz(g, Vector2(at.x, y), "Leg das Gesuchte dort auf die Waage. Jedes Stück wird normal bezahlt. Mit dem letzten kommen %d %% auf alles dazu, was du dafür abgegeben hast." % roundi(Auftrag.ZUSCHLAG * 100.0), 14, ink, w) + 8
		y += k._absatz(g, Vector2(at.x, y), "Was du im selben Laden gekauft hast, zählt nicht. Aus dem Beutel geht alles auf einmal.", 14, ink, w) + 8
		k._wort(g, Vector2(at.x, y + 13), "Erfüllt und im Buch erlaubt", 13, matt)
		y += 20
		for h: String in Markt.daten().haendler:
			k._wort(g, Vector2(at.x, y + 13), Markt.daten().haendler[h].name, 14, ink, k._fett)
			k._wort(g, Vector2(at.x, y + 13), "%d x, bis %d Cr" % [Auftrag.fertig(h), int(k.Wert.daten().kredit) + Auftrag.kredit(h)], 14, ink, null, w, HORIZONTAL_ALIGNMENT_RIGHT)
			y += 21
		return y
	var d: Dictionary = Markt.ziele()[was]
	var o := Markt.ort(was)
	var weg := Markt.tage("ringplanet", o)
	zeilen = [["Sektor", Markt.sektor(o)], ["Entfernung", "%s vom Ringsektor" % _weg(weg)], ["Bewohnt", d.wer]]
	if was == "flotte":
		zeilen.insert(1, ["Lage", "unterwegs dorthin" if Markt.stand.flotte.nach != "" else "liegt dort, noch %s" % _weg(maxf(1.0, float(Markt.stand.flotte.bis) - Markt.heute()))])
	var her: Array = Markt.daten().gueter.keys().filter(func(x: String) -> bool: return float(d.gueter[x]) >= 1.0)
	var hin: Array = Markt.daten().gueter.keys().filter(func(x: String) -> bool: return float(d.gueter[x]) <= -1.0)
	for q: Array in [["Stellt her", her], ["Braucht", hin]]:
		zeilen.push_back([q[0], ", ".join(PackedStringArray((q[1] as Array).map(func(x: String) -> String: return Markt.daten().gueter[x])))])
	var wer := PackedStringArray()
	for h: String in Markt.daten().haendler:
		if Markt.fuer(h) == was:
			wer.push_back(Markt.daten().haendler[h].name)
	zeilen.push_back(["Kauft dafür", ", ".join(wer) if wer.size() else "gerade niemand"])
	for q: Array in zeilen:
		k._wort(g, Vector2(at.x, y + 13), q[0], 13, matt)
		y += maxf(20.0, k._absatz(g, Vector2(at.x + 84, y), q[1], 14, ink, w - 84) + 4)
	var neu := Markt.schlagzeilen().filter(func(m: Dictionary) -> bool: return m.ziel == was).slice(0, 4)
	if neu.size():
		y += 6
		k._wort(g, Vector2(at.x, y + 13), "Zuletzt gemeldet", 13, matt)
		y += 18
		for m: Dictionary in neu:
			y += k._absatz(g, Vector2(at.x, y), m.text, 14, ink, w) + 6
	return y

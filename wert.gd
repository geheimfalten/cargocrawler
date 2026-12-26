extends RefCounted
## Was ist ein Teil wert, wer zahlt wie viel, und braucht man es selbst?
## Kasse, Waage und Teilekatalog rechnen alle hier, damit ueberall dieselbe Zahl steht. Regeln in KONZEPT_HANDEL.md.

const NETZ := 0.5                    ## wie NETZ_ZAHLT in main.gd
const FIRMA := {"kontor": "Kontor", "kraemer": "Krämer", "tauschhof": "Tauschhof"}

const Markt := preload("res://markt.gd")
const Auftrag := preload("res://auftrag.gd")

static var _daten := {}
static var _werte := {}              ## Modell -> [Wert, kg, Gruppe, Name]


static func daten() -> Dictionary:
	if _daten.is_empty():
		_daten = JSON.parse_string(FileAccess.get_file_as_string("res://data/handel.json"))
	return _daten


static func tabelle() -> Dictionary:
	if _werte.size():
		return _werte
	for d: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json")):
		_werte[d.id] = [int(d.wert), float(d.gewicht), String(d.kategorie), String(d.name)]
	for a: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json")) as Dictionary).values():
		_werte[a.modell] = [int(a.wert), float(a.kg), "modul", String(a.titel)]
		for v: Dictionary in (a.get("varianten", {}) as Dictionary).values():
			_werte[v.modell] = [int(v.wert), float(v.kg), "modul", String(v.titel)]
		for f: String in a.get("bauformen", {}): # groessere und kleinere Bauformen derselben Art
			var x: Dictionary = a.bauformen[f]
			_werte[f] = [int(x.get("wert", a.wert)), float(x.get("kg", a.kg)), "modul", String(x.get("titel", a.titel))]
	for id: String in daten().werte:
		_werte[id] = daten().werte[id]
	return _werte


## h: bei welchem Haendler. Er verkauft nie billiger, als er dasselbe Teil zuruecknimmt.
static func kaufpreis(id: String, h := "") -> int:
	if not tabelle().has(id):
		return 1
	var f := float(daten().verkauf)
	if h != "":
		f = maxf(f * Markt.vk(h, gruppe(id)), faktor(daten().haendler[h], gruppe(id), 0.0, h) * 1.08)
	return ceili(float(tabelle()[id][0]) * f)


static func ankaufpreis(id: String, h: String) -> int:
	return maxi(1, roundi(float(tabelle()[id][0]) * faktor(daten().haendler[h], gruppe(id), 0.0, h)))


static func gruppe(id: String, modul := false) -> String:
	return String(tabelle()[id][2]) if tabelle().has(id) else ("modul" if modul else "schrott")


## Zahlt der Haendler: Wert x Ankauf x Ort x Markt x Saettigung.
static func faktor(art: Dictionary, g: String, satt := 0.0, h := "") -> float:
	return (Markt.an(h, g) if h != "" else 1.0) * Ausruestung.ankauf() * float(daten().ankauf) * float(art.kauft.get(g, art.sonst)) * pow(float(daten().satt), satt)


static func verkaeuflich(l: Loot) -> bool:
	return l.note == "" and not l.has_meta("ware") and not l.has_meta("papier") and l.id not in ["verbraucht", "h_turnbeutel"] and not l.id.begins_with("dm_")


## [[Name, Betrag]], das Bergenetz zuerst. buch: was sich die Haendler gemerkt haben (laden.gd).
static func gebote(wert: int, g: String, buch := {}) -> Array:
	var out := [["Bergenetz", ceili(wert * NETZ)]]
	for h: String in daten().haendler:
		var satt: float = (buch.get(h, {}) as Dictionary).get("satt", {}).get(g, 0.0)
		out.push_back([FIRMA[h], maxi(1, roundi(wert * faktor(daten().haendler[h], g, satt, h)))])
	return out


## Index des besten Gebots, bei Gleichstand das naehere (das Netz).
static func bestes(q: Array) -> int:
	var b := 0
	for k in q.size():
		if q[k][1] > q[b][1]:
			b = k
	return b


## Ein Satz dazu, ob man es besser behaelt. fertig: was schon fuers eigene Schiff eingelagert ist.
static func rat(id: String, anteil: float, q: Array, fertig: Dictionary) -> String:
	if Hud.NEEDS.has(id) and not fertig.has(id):
		return "Fehlt deinem Schiff. Das Bergenetz lagert es ein." if anteil >= 0.75 else "Fehlt deinem Schiff, ist dafür aber zu beschädigt."
	if Netz.FLICKT.has(id):
		return "Flickt Leitungen. Eins behalten lohnt."
	if q.is_empty():
		return ""
	for h: String in Auftrag.sucht(gruppe(id)): # ein Auftrag schlaegt das beste Gebot meistens
		return "%s sucht das gerade: %d %% Zuschlag, wenn der Auftrag voll wird." % [FIRMA[h], roundi(Auftrag.ZUSCHLAG * 100.0)]
	var b := bestes(q)
	for h: String in daten().haendler:
		if FIRMA[h] == q[b][0] and q[b][1] > int(daten().haendler[h].kasse):
			return "%s hat nur %d Cr bar, der Rest wird Gutschrift." % [q[b][0], int(daten().haendler[h].kasse)]
	if b == 0 or q[b][1] - q[0][1] < 5:
		return "Der Weg zum Händler lohnt sich dafür kaum."
	return "%s zahlt %d Cr mehr als das Netz." % [q[b][0], q[b][1] - q[0][1]]

extends RefCounted
## Simulierte Wirtschaft: vier Handelsziele stellen her und verbrauchen, drei Haendlertypen fahren mit ihren Booten dazwischen.
## Daraus entstehen Preise und Schlagzeilen. Zahlen und Texte stehen in data/markt.json, Regeln in KONZEPT_HANDEL.md.
## - Gerechnet wird in Tagen, ein Tag dauert TAG Sekunden Spielzeit. Der Teilekatalog treibt die Uhr an, im Katalog steht sie.
## - Lage 1,0 heisst normal, darueber ist etwas knapp und teuer, darunter gibt es zu viel davon.
## - Ein Haendler kauft fuer das Ziel ein, zu dem sein Boot als Naechstes faehrt. Was es mitbringt, wird bei ihm billiger.
## - Nachrichten brauchen Zeit: Je weiter weg ein Ziel ist, desto aelter ist, was man darueber weiss.
## Alles Veraenderliche liegt in stand, damit es sich speichern laesst.

const DATEI := "res://data/markt.json"
const TAG := 60.0
const SOLL := 50.0                   ## normaler Vorrat eines Ziels
const VERKEHR := 0.08                ## so viel vom Unterschied gleicht der uebrige Verkehr am Tag aus
const LADEN_SOLL := 20.0
const VERLAUF := 30
const STRECKE := 9.0                 ## Karteneinheiten, die ein Boot am Tag schafft
const KNAPP := 1.5
const VIEL := 0.68

static var stand := {}
static var fest := {}                ## Haendler -> {an, vk}: Solange man im Laden ist, aendern sich seine Preise nicht
static var _d := {}
static var _system: GDScript


static func daten() -> Dictionary:
	if _d.is_empty():
		_d = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	return _d


static func ziele() -> Dictionary:
	return daten().ziele


static func _bereit() -> void:
	if stand.size():
		return
	neu(randi())
	for k in 25: # die Welt lief schon, bevor man dazukam
		_tag()
	stand.gelesen = stand.tag - 4


## Neue Wirtschaft. Gleiche Saat, gleicher Verlauf.
static func neu(saat: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = saat
	stand = {"tag": 0, "rest": 0.0, "wuerfel": r.state, "saat": saat, "lager": {}, "verlauf": {}, "boot": {}, "laden": {}, "ereignisse": [], "meldungen": [], "zuletzt": {}, "flotte": {"bei": "ringplanet", "nach": "", "bis": 14.0}, "gelesen": 0}
	for z: String in ziele():
		stand.lager[z] = {}
		stand.verlauf[z] = {}
		for g: String in daten().gueter:
			stand.lager[z][g] = SOLL + float(ziele()[z].gueter[g]) / VERKEHR
			stand.verlauf[z][g] = [lage(z, g)]
	for h: String in daten().haendler:
		stand.laden[h] = {}
		for g: String in daten().haendler[h].gueter:
			stand.laden[h][g] = LADEN_SOLL
		stand.boot[h] = {"wo": "laden", "ziel": "", "bis": r.randf_range(0.5, 3.0), "plan": "", "ladung": {}, "spieler": {}}
	stand.wuerfel = r.state


# --- Uhr -------------------------------------------------------------------------------------------------

## Liefert die Schlagzeile, die gerade eingetroffen ist, sonst "".
static func laufen(dt: float) -> String:
	_bereit()
	stand.rest += dt
	var neu_ := ""
	while stand.rest >= TAG:
		stand.rest -= TAG
		_tag()
		for m: Dictionary in stand.meldungen:
			if m.gross and m.sicht == stand.tag:
				neu_ = m.text
	return neu_


static func heute() -> int:
	_bereit()
	return stand.tag


static func _wurf() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = stand.saat
	r.state = stand.wuerfel
	return r


static func _tag() -> void:
	var r := _wurf()
	stand.tag += 1
	_flotte(r)
	_ereignisse(r)
	for z: String in ziele():
		for g: String in daten().gueter:
			var netto: float = ziele()[z].gueter[g]
			var her := maxf(netto, 0.0) + 0.6
			var weg := maxf(-netto, 0.0) + 0.6
			for e: Dictionary in stand.ereignisse:
				if e.ziel == z and e.wirkt.has(g):
					her *= float(e.wirkt[g][0])
					weg *= float(e.wirkt[g][1])
			var b: float = stand.lager[z][g]
			weg *= clampf(b / SOLL * 1.8, 0.35, 1.0) # wer fast nichts mehr hat, spart
			stand.lager[z][g] = maxf(4.0, b + her - weg + (SOLL - b) * VERKEHR + r.randf_range(-1.8, 1.8))
	for h: String in daten().haendler:
		_boot(h, r)
		for g: String in stand.laden[h]:
			stand.laden[h][g] = lerpf(stand.laden[h][g], LADEN_SOLL, 0.06)
	for z: String in ziele():
		for g: String in daten().gueter:
			var v: Array = stand.verlauf[z][g]
			v.push_back(lage(z, g))
			if v.size() > VERLAUF:
				v.pop_front()
	_lage_melden(r)
	stand.wuerfel = r.state


# --- Preise ----------------------------------------------------------------------------------------------

## Wie es wirklich steht: 1 normal, hoeher ist knapp
static func lage(z: String, g: String) -> float:
	return clampf(pow(SOLL / float(stand.lager[z][g]), 0.78), 0.45, 2.2)


## Was man hier davon weiss
static func bekannt(z: String, g: String) -> float:
	var v: Array = stand.verlauf[z][g]
	return v[maxi(0, v.size() - 1 - alter(z))]


## So viele Tage ist die letzte Nachricht von dort alt
static func alter(z: String) -> int:
	return floori(tage(ort(z), "ringplanet") * 0.4)


## Ankauf: Der Haendler zahlt, was er am naechsten Ziel dafuer bekommt.
static func an(h: String, g: String) -> float:
	_bereit()
	if fest.has(h):
		return fest[h].an.get(g, 1.0)
	if not daten().haendler.has(h) or not daten().haendler[h].gueter.has(g):
		return 1.0
	return clampf(bekannt(fuer(h), g), 0.75, 1.5)


## Verkauf: billig, wenn sein Boot gerade viel davon gebracht hat
static func vk(h: String, g: String) -> float:
	_bereit()
	if fest.has(h):
		return fest[h].vk.get(g, 1.0)
	if not stand.laden.has(h) or not stand.laden[h].has(g):
		return 1.0
	return clampf(pow(LADEN_SOLL / maxf(float(stand.laden[h][g]), 1.0), 0.35), 0.8, 1.25)


static func einfrieren(h: String) -> void:
	fest.erase(h)
	var q := {"an": {}, "vk": {}, "fuer": fuer(h)}
	for g: String in daten().gueter:
		q.an[g] = an(h, g)
		q.vk[g] = vk(h, g)
	fest[h] = q


## Fuer welches Ziel kauft dieser Haendler gerade ein?
static func fuer(h: String) -> String:
	_bereit()
	if fest.has(h):
		return fest[h].fuer
	var b: Dictionary = stand.boot[h]
	return b.plan if b.plan != "" else _wahl(h)


## Was ein Ziel zahlt, wenn man selbst dort ist. bei: Koerper aus orbit/system.gd. 1, wenn dort kein Handelsziel liegt.
static func vor_ort(bei: String, g: String) -> float:
	_bereit()
	for z: String in ziele():
		if ort(z) == bei and daten().gueter.has(g):
			return lage(z, g)
	return 1.0


## Der Spieler hat einem Haendler etwas verkauft: Es faehrt mit dem naechsten Boot mit.
static func geliefert(h: String, g: String, n: int) -> void:
	_bereit()
	if stand.laden.has(h) and stand.laden[h].has(g):
		stand.laden[h][g] += n
		stand.boot[h].spieler[g] = int(stand.boot[h].spieler.get(g, 0)) + n


# --- Wege ------------------------------------------------------------------------------------------------

static func ort(z: String) -> String:
	if z != "flotte":
		return ziele()[z].bei
	return stand.flotte.nach if stand.flotte.nach != "" else stand.flotte.bei


static func sektor(bei: String) -> String:
	var k := bei
	while k != "" and not daten().sektoren.has(k):
		k = _koerper()[k].um
	return daten().sektoren.get(k, "unbekannt")


static func _koerper() -> Dictionary:
	if _system == null:
		_system = load("res://orbit/system.gd")
	return _system.get_script_constant_map().KOERPER


static func _platz(n: String) -> Vector2:
	var k: Dictionary = _koerper()[n]
	var a: float = TAU * stand.tag * TAG / float(k.takt) + hash(n) % 628 / 100.0
	return Vector2(cos(a), sin(a)) * float(k.bahn) + (_platz(k.um) if k.um != "" else Vector2.ZERO)


## Reisetage zwischen zwei Koerpern, sie wandern auf ihren Bahnen
static func tage(a: String, b: String) -> float:
	return 1.0 + _platz(a).distance_to(_platz(b)) / STRECKE


static func _flotte(r: RandomNumberGenerator) -> void:
	var f: Dictionary = stand.flotte
	if stand.tag < f.bis:
		return
	if f.nach != "":
		f.bei = f.nach
		f.nach = ""
		f.bis = stand.tag + r.randf_range(14, 24)
		return
	var frei: Array = daten().flotte_liegt.filter(func(k: String) -> bool: return k != f.bei)
	f.nach = frei[r.randi() % frei.size()]
	f.bis = stand.tag + tage(f.bei, f.nach)
	_melden("zieht", {"sektor": sektor(f.nach)}, "flotte", "", true, r)


# --- Boote -----------------------------------------------------------------------------------------------

## Wohin lohnt es sich fuer diesen Typ? Gewinn der Ladung gegen den Weg, weite: wie sehr ihn Entfernung stoert
static func _wahl(h: String) -> String:
	var d: Dictionary = daten().haendler[h]
	var best := ""
	var bw := -INF
	for z: String in ziele():
		var w := 0.0
		for g: String in d.gueter: # hinbringen, was fehlt, und mitnehmen, was dort uebrig ist
			w += float(d.gueter[g]) * (maxf(0.0, bekannt(z, g) - 1.0) + 0.7 * maxf(0.0, 1.0 - bekannt(z, g)))
		w /= pow(tage(d.bei, ort(z)), float(d.weite))
		if z == stand.boot[h].ziel:
			w *= 0.6 # nicht immer dieselbe Strecke
		if w > bw:
			bw = w
			best = z
	return best


static func _boot(h: String, r: RandomNumberGenerator) -> void:
	var b: Dictionary = stand.boot[h]
	var d: Dictionary = daten().haendler[h]
	if b.wo == "laden" and (b.plan == "" or stand.tag % 3 == 0):
		b.plan = _wahl(h)
	if stand.tag < b.bis:
		return
	match b.wo:
		"laden":
			b.ziel = b.plan
			b.ladung = {}
			var platz: float = d.laedt
			var gut: Array = d.gueter.keys()
			gut.sort_custom(func(x: String, y: String) -> bool: return lage(b.ziel, x) * float(d.gueter[x]) > lage(b.ziel, y) * float(d.gueter[y]))
			for g: String in gut:
				if lage(b.ziel, g) < 1.0:
					continue
				var n := minf(minf(platz, d.laedt * 0.6), maxf(0.0, float(stand.laden[h][g]) - 6.0))
				b.ladung[g] = n
				stand.laden[h][g] -= n
				platz -= n
			b.wo = "hin"
			b.bis = stand.tag + tage(d.bei, ort(b.ziel))
			b.plan = "" # was der Laden jetzt annimmt, ist fuer die naechste Fahrt
			b.plan = _wahl(h)
		"hin":
			_abladen(h, r)
			b.wo = "zurueck"
			b.bis = stand.tag + tage(d.bei, ort(b.ziel))
		"zurueck":
			for g: String in b.ladung:
				stand.laden[h][g] += b.ladung[g]
			b.ladung = {}
			b.wo = "laden"
			b.bis = stand.tag + r.randf_range(1.0, 2.5)


static func _abladen(h: String, r: RandomNumberGenerator) -> void:
	var b: Dictionary = stand.boot[h]
	var d: Dictionary = daten().haendler[h]
	var z: String = b.ziel
	for g: String in b.ladung:
		var vorher := lage(z, g)
		stand.lager[z][g] += b.ladung[g]
		var von_dir: int = b.spieler.get(g, 0)
		if von_dir >= 5 and b.ladung[g] >= 3.0:
			_melden("spieler", {"n": von_dir}, z, g, true, r)
		elif vorher > 1.35 and lage(z, g) < vorher - 0.12:
			_melden("geliefert", {"haendler": d.in}, z, g, false, r)
		b.spieler.erase(g)
	b.ladung = {}
	var platz: float = d.laedt
	var gut: Array = d.gueter.keys()
	gut.sort_custom(func(x: String, y: String) -> bool: return lage(z, x) < lage(z, y))
	for g: String in gut:
		if lage(z, g) > 0.95 or platz <= 0.0:
			break
		var n := minf(platz, float(stand.lager[z][g]) * 0.2)
		stand.lager[z][g] -= n
		b.ladung[g] = n
		platz -= n


# --- Ereignisse und Schlagzeilen ---------------------------------------------------------------------------

static func _ereignisse(r: RandomNumberGenerator) -> void:
	for e: Dictionary in stand.ereignisse.duplicate():
		if stand.tag >= e.bis:
			stand.ereignisse.erase(e)
			_text(daten().ereignisse[e.nr].ende, {}, e.ziel, e.gut, false, r)
	if stand.ereignisse.size() >= 3 or r.randf() > 0.3:
		return
	var nr := r.randi() % (daten().ereignisse as Array).size()
	var q: Dictionary = daten().ereignisse[nr]
	var z: String = q.ziel[r.randi() % (q.ziel as Array).size()]
	var wann: int = stand.zuletzt.get("e%d" % nr, -99)
	if stand.tag - wann < 30 or stand.ereignisse.any(func(e: Dictionary) -> bool: return e.ziel == z):
		return
	stand.zuletzt["e%d" % nr] = stand.tag
	stand.ereignisse.push_back({"nr": nr, "ziel": z, "gut": q.wirkt.keys()[0], "wirkt": q.wirkt, "bis": stand.tag + r.randi_range(int(q.tage[0]), int(q.tage[1]))})
	for g: String in q.wirkt:
		stand.lager[z][g] = maxf(4.0, float(stand.lager[z][g]) + float(q.wirkt[g][2]))
	_text(q.text, {}, z, q.wirkt.keys()[0], true, r)


## Mangel und Ueberfluss werden gemeldet, wenn sie anfangen, dasselbe hoechstens alle 20 Tage.
static func _lage_melden(r: RandomNumberGenerator) -> void:
	for z: String in ziele():
		for g: String in daten().gueter:
			var v: Array = stand.verlauf[z][g]
			if v.size() < 2:
				continue
			for q: Array in [["knapp", v[-1] >= KNAPP and v[-2] < KNAPP], ["viel", v[-1] <= VIEL and v[-2] > VIEL]]:
				var s := "%s %s %s" % [q[0], z, g]
				if q[1] and stand.tag - int(stand.zuletzt.get(s, -99)) >= 20:
					stand.zuletzt[s] = stand.tag
					_melden(q[0], {}, z, g, false, r)


static func _melden(art: String, mehr: Dictionary, z: String, g: String, gross: bool, r: RandomNumberGenerator) -> void:
	_text(daten()[art], mehr, z, g, gross, r)


static func _text(wahl: Array, mehr: Dictionary, z: String, g: String, gross: bool, r: RandomNumberGenerator) -> void:
	var t: String = wahl[r.randi() % wahl.size()]
	var wo: String = ziele()[z].in
	var q := {"ziel": wo, "Ziel": wo[0].to_upper() + wo.substr(1), "gut": daten().gueter.get(g, "")}
	var viele := g in ["modul", "komponente", "nahrung", "container"] # Mehrzahl
	q.merge({"wird": "werden" if viele else "wird", "fehlt": "fehlen" if viele else "fehlt"})
	q.merge(mehr, true)
	t = t.format(q)
	stand.meldungen.push_front({"tag": stand.tag, "sicht": stand.tag + alter(z), "ziel": z, "gut": g, "text": t[0].to_upper() + t.substr(1), "gross": gross})
	if stand.meldungen.size() > 60:
		stand.meldungen.pop_back()


## Was hier schon angekommen ist, das Neueste zuerst
static func schlagzeilen(n := 60) -> Array:
	_bereit()
	var out: Array = stand.meldungen.filter(func(m: Dictionary) -> bool: return m.sicht <= stand.tag)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.sicht > b.sicht or a.sicht == b.sicht and a.tag > b.tag)
	return out.slice(0, n)


## Eine Zeile dazu, wo das Boot ist
static func fahrplan(h: String) -> String:
	_bereit()
	var b: Dictionary = stand.boot[h]
	var noch := maxi(1, ceili(float(b.bis) - stand.tag))
	var t := "%d Tag%s" % [noch, "" if noch == 1 else "en"]
	match b.wo:
		"hin":
			return "unterwegs: %s, Ankunft in %s" % [ziele()[b.ziel].name, t]
		"zurueck":
			return "auf dem Rückweg, wieder da in %s" % t
	return "wird beladen, fährt in %s" % t

extends CanvasLayer
## Automatik: Fuehler melden, der Automatikrechner schaltet nach Regeln, grosse Anzeigen zeigen Programme. Konzept: KONZEPT_AUTOMATIK.md
## - Ein Fuehler zaehlt nur mit Strom und Signal. Eine Regel wirkt nur, wohin das Kabel des Automatikrechners reicht.
## - Eine Regel schaltet, wenn ihre Bedingung eintritt, und auf Wunsch zurueck, wenn sie endet. Wer dazwischen von Hand verstellt, behaelt recht.
## - Zwischen zwei Schaltungen derselben Regel liegen mindestens fuenf Sekunden, damit nichts flattert.
## - Programme und Texte der Anzeigen sind gewoehnliche Einstellungen: verstellbar am Gehaeuse, am Zentralcomputer und durch Regeln.

const Bildschirm := preload("res://bildschirm.gd")
const GLAS := {
	"automatik": [Vector3(0, 0.45, -0.301), 0.0, Vector2(0.62, 0.42)],
	"grossanzeige": [Vector3(0, 0.05, -0.089), 0.0, Vector2(2.2, 1.24)],
	"laufschrift": [Vector3(0, 0, -0.071), 0.0, Vector2(2.24, 0.2)],
}
const REGELN := 6
const RUHE := 5.0
const MESSWERTE := {                 ## was der Rechner auch ohne Fuehler weiss
	"reserve": ["Stromreserve", ["unter 10 kW", "unter 30 kW", "über 60 kW"]],
	"reaktor": ["Reaktorwärme", ["über 40 %", "über 70 %"]],
	"sprit": ["Treibstoff", ["unter 50 %", "unter 20 %"]],
	"akku": ["Akkuladung", ["unter 60 %", "unter 20 %"]],
}
const GRUND := Color("101513")
const FELD := Color("1a211e")
const HELL := Color("b9e6c3")
const MATT := Color("6d9079")
const LEISE := Color("34443b")
const WARN := Color("ff7a4a")
const GELB := Color("f0cf6a")

static var gemerkt := {}             ## Schiff -> {regeln, text}

var haupt: Node
var werk: Stellwerk
var level: Level
var extra := {}                      ## was automatikraum.gd ins Level gesetzt hat: {raum, regeln}
var regeln: Array = []               ## {wenn, ist, geraet, key, wert, zurueck, an, aktiv, alt, seit}
var text := "WILLKOMMEN AN BORD"
var fuehler: Array[Netz.Geraet] = []
var stand := {}                      ## Fuehler -> {meldet, wert, seit, spur}
var verlauf: Array[Vector2] = []     ## je Sekunde: Bedarf, Angebot
var rechner: Netz.Geraet
var offen := false
var zeile := 0
var feld := 0
var tippt := false
var _raum := {}                      ## Geraet -> Name des Raums
var _anzeigen: Array = []            ## {g, bild, glas, flaeche, art}
var _pult: Node                      ## Bildschirm des Automatikrechners
var _glas: MeshInstance3D
var _flaeche: Control
var _klick: Array = []
var _maus := Vector2(-1, -1)
var _lampen := {}                    ## Warnleuchte -> Licht
var _tick := 0
var _zeit := 0.0
var _norm: SystemFont
var _fett: SystemFont


func _ready() -> void:
	level = haupt.level
	werk = level.netz
	_norm = _schrift(400)
	_fett = _schrift(700)
	extra = level.get_meta("automatik", {"raum": {}, "regeln": []})
	for q: Dictionary in level.plan.d.get("module", []):
		if werk.geraete.has(q.name):
			_raum[werk.geraete[q.name]] = String(q.get("raum", ""))
	for n: String in extra.raum:
		_raum[werk.geraete[n]] = extra.raum[n]
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.g.node == null:
			continue
		if s.art.has("fuehler"):
			fuehler.push_back(s.g)
			stand[s.g] = {"meldet": false, "wert": 0.0, "seit": 0.0, "spur": PackedFloat32Array()}
		elif s.artname in ["grossanzeige", "laufschrift"]:
			_anzeige_bauen(s)
		elif s.artname == "warnleuchte":
			_leuchte_bauen(s.g)
		elif s.artname == "automatik" and rechner == null:
			rechner = s.g
	var schiff: String = level.plan.d.titel
	if gemerkt.has(schiff):
		text = gemerkt[schiff].text
		for r: Dictionary in gemerkt[schiff].regeln:
			regeln.push_back(r.duplicate())
	else:
		text = level.plan.d.get("laufschrift", text)
		for q: Dictionary in (level.plan.d.get("regeln", []) as Array) + (extra.regeln as Array):
			regeln.push_back(regel(q.wenn, int(q.ist), q.geraet, q.key, int(q.wert), bool(q.get("zurueck", true))))
	while regeln.size() < REGELN:
		regeln.push_back({})
	if rechner:
		_pult_bauen()


func _schrift(dicke: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Bahnschrift", "DIN Alternate", "Arial"])
	f.font_weight = dicke
	return f


func regel(wenn: String, ist: int, geraet: String, key: String, wert: int, zurueck := true) -> Dictionary:
	return {"wenn": wenn, "ist": ist, "geraet": geraet, "key": key, "wert": wert, "zurueck": zurueck, "an": true, "aktiv": false, "alt": 0, "seit": -99.0}


# --- Fuehler ---------------------------------------------------------------------------------------------

func _empfindlich(g: Netz.Geraet) -> int:
	return werk.wert(g, "Empfindlichkeit")


## Was misst dieser Fuehler gerade? 0 bis 1, dazu ab wann er meldet.
func messen(g: Netz.Geraet) -> Array:
	var raum: String = _raum.get(g, "")
	if not level.rooms.has(raum):
		return [0.0, 1.0]
	var b: AABB = (level.rooms[raum] as AABB).grow(0.15)
	var fein := _empfindlich(g)
	match (werk.stellungen[g.name] as Stellwerk.Stellung).art.fuehler:
		"bewegung":
			var v := 0.0
			if b.has_point(haupt.p.com):
				v = (haupt.p.vel as Vector3).length()
			for l in Loot.all:
				if not l.freeze and l.kg > 0.15 and l != haupt.p.held and b.has_point(l.global_position):
					v = maxf(v, l.linear_velocity.length() * (1.0 if fein == 2 or l.kg > 5.0 else 0.4))
			return [clampf(v / 3.0, 0.0, 1.0), [0.5, 0.1, 0.03][fein]]
		"waerme":
			var w := 0.0
			for s: Stellwerk.Stellung in werk.stellungen.values():
				if _raum.get(s.g, "-") == raum:
					w = maxf(w, s.waerme)
			for t in Feuer.bei(level).tropfen:
				if t.brennt and b.has_point(t.p):
					w = 1.0
			return [w, [0.7, 0.4, 0.2][fein]]
		"leck":
			var m := 0.0
			for x: Variant in werk.lecks.values():
				if is_instance_valid(x) and b.grow(0.3).has_point((x as Node3D).global_position):
					m = 1.0
			var frei := 0
			for t in Feuer.bei(level).tropfen:
				if b.has_point(t.p):
					frei += 1
			return [maxf(m, minf(frei * 0.12, 0.9)), [0.95, 0.5, 0.1][fein]]
	return [0.0, 1.0]


func _fuehlen() -> void:
	for g in fuehler:
		var s: Dictionary = stand[g]
		var q := messen(g) if g.laeuft and Netz.heil(g.node) else [0.0, 1.0]
		s.wert = q[0]
		var an: bool = q[0] >= q[1]
		if an != s.meldet and (an or _zeit - s.seit > 1.5): # kurzes Nachhalten
			s.meldet = an
			s.seit = _zeit
		if _tick % 30 == 0:
			s.spur.push_back(s.wert)
			if s.spur.size() > 60:
				s.spur.remove_at(0)


# --- Regeln ----------------------------------------------------------------------------------------------

func quellen() -> Array:
	var out := []
	for g in fuehler:
		out.push_back(g.name)
	return out + MESSWERTE.keys()


func quelle_name(q: String) -> String:
	return MESSWERTE[q][0] if MESSWERTE.has(q) else ((werk.geraete[q] as Netz.Geraet).titel if werk.geraete.has(q) else "?")


func bedingungen(q: String) -> Array:
	return MESSWERTE[q][1] if MESSWERTE.has(q) else ["meldet", "ist still"]


## Tritt die Bedingung zu? null: Die Quelle antwortet nicht.
func trifft(q: String, ist: int) -> Variant:
	if werk.geraete.has(q):
		var g: Netz.Geraet = werk.geraete[q]
		if not stand.has(g) or not g.laeuft or not erreichbar(g):
			return null
		return stand[g].meldet == (ist == 0)
	match q:
		"reserve":
			var kw := _bilanz()
			return [kw[0] - kw[1] < 10.0, kw[0] - kw[1] < 30.0, kw[0] - kw[1] > 60.0][ist]
		"reaktor":
			var w := 0.0
			for s: Stellwerk.Stellung in werk.stellungen.values():
				if s.artname == "reaktor":
					w = maxf(w, s.waerme)
			return w > [0.4, 0.7][ist]
		"sprit":
			return _vorrat("tank") < [0.5, 0.2][ist]
		"akku":
			return _vorrat("akkubank") < [0.6, 0.2][ist]
	return null


func _vorrat(a: String) -> float:
	var n := 0
	var v := 0.0
	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s.artname == a:
			n += 1
			v += s.stand
	return v / n if n else 1.0


func _bilanz() -> Array:
	return haupt.zentrale.strombilanz()


## Alles, was sich schalten laesst: [Geraet, Schluessel, Titel, Stufen]
func ziele() -> Array:
	var out := []
	var da: Array = haupt.zentrale.geraete
	if da.is_empty(): # kein Zentralcomputer an Bord: alles, wohin das eigene Signal reicht
		da = werk.stellungen.values().map(func(s: Stellwerk.Stellung) -> Netz.Geraet: return s.g).filter(func(g: Netz.Geraet) -> bool: return is_instance_valid(g.node) and erreichbar(g))
	for g: Netz.Geraet in da:
		if g == rechner or g.leitet.has("strom"):
			continue
		for q: Array in haupt.zentrale.stellbar(g):
			if q[0] != "Empfindlichkeit":
				out.push_back([g, q[0], g.titel + ("" if q[0] in ["!an", "Betrieb", "Licht"] else ", " + String(q[1])), q[2]])
	return out


func ziel(r: Dictionary) -> Array:
	for z: Array in ziele():
		if (z[0] as Netz.Geraet).name == r.geraet and z[1] == r.key:
			return z
	return []


func erreichbar(g: Netz.Geraet) -> bool:
	if rechner == null or not rechner.laeuft or g.koerper and not Netz.heil(g.node):
		return false
	var da := werk._lauf("daten", [rechner.braucht.get("daten", rechner.gibt.get("daten", ""))])
	return haupt.zentrale._kabel(g).any(func(x: String) -> bool: return da.has(x))


func _schalten(r: Dictionary, wert: int) -> void:
	var g: Netz.Geraet = werk.geraete.get(r.geraet)
	if g == null or not erreichbar(g) or haupt.zentrale.stufe(g, r.key) == wert:
		return
	if r.key == "!an":
		g.an = wert == 1
		werk.rechnen()
		werk.gestellt.emit(g)
	else:
		werk.stellen(g, r.key, wert)


func _regeln() -> void:
	if rechner == null or not rechner.laeuft:
		return
	for r: Dictionary in regeln:
		if r.is_empty() or not r.an:
			continue
		var t: Variant = trifft(r.wenn, r.ist)
		if t == null or t == r.aktiv or _zeit - r.seit < RUHE:
			continue
		var g: Netz.Geraet = werk.geraete.get(r.geraet)
		if g == null:
			continue
		r.aktiv = t
		r.seit = _zeit
		if t:
			r.alt = haupt.zentrale.stufe(g, r.key)
			_schalten(r, r.wert)
		elif r.zurueck and haupt.zentrale.stufe(g, r.key) == r.wert: # hat inzwischen jemand von Hand verstellt, gilt das
			_schalten(r, r.alt)


func _physics_process(dt: float) -> void:
	_tick += 1
	_zeit += dt
	if offen:
		haupt.p.move = Vector3.ZERO
		haupt.p.sprint = false
		haupt.p.brake = true
		haupt.p.relax = false
	if _tick % 10 == 0:
		_fuehlen()
		_regeln()
	if _tick % 60 == 0:
		var kw := _bilanz()
		verlauf.push_back(Vector2(kw[1], kw[0]))
		if verlauf.size() > 120:
			verlauf.remove_at(0)


# --- Anzeigen --------------------------------------------------------------------------------------------

func _anzeige_bauen(s: Stellwerk.Stellung) -> void:
	var b := Bildschirm.new()
	b.haupt = haupt
	add_child(b)
	var g := b.scheibe(Pruefschiff._netzkoerper(s.g.node), GLAS[s.artname])
	b.bild.size = Vector2i(1100, 620) if s.artname == "grossanzeige" else Vector2i(1120, 100)
	var f := Control.new()
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.bild.add_child(f)
	var a := {"g": s.g, "bild": b, "glas": g, "flaeche": f, "art": s.artname, "hell": 0.0}
	f.draw.connect(_malen.bind(a))
	werk.gestellt.connect(func(g_: Netz.Geraet) -> void:
		if g_ == a.g:
			f.queue_redraw()
			b.frisch = 4)
	_anzeigen.push_back(a)


func _leuchte_bauen(g: Netz.Geraet) -> void:
	var o := SpotLight3D.new()
	o.light_color = Color(1.0, 0.5, 0.12)
	o.spot_range = 9.0
	o.spot_angle = 38.0
	o.light_energy = 0.0
	o.position = g.node.global_position - g.node.global_basis.z.normalized() * 0.2
	level.add_child(o)
	_lampen[g] = o


func _process(dt: float) -> void:
	for g: Netz.Geraet in _lampen:
		var o: SpotLight3D = _lampen[g]
		var an: bool = g.laeuft and Netz.heil(g.node) and werk.wert(g, "Licht") == 1
		o.light_energy = 7.0 if an else 0.0
		if an:
			o.rotation = Vector3(0, _zeit * 5.0, 0)
	for a: Dictionary in _anzeigen:
		if not is_instance_valid(a.glas):
			continue
		var g: Netz.Geraet = a.g
		var heil := Netz.heil(g.node)
		a.glas.visible = heil
		a.hell = move_toward(a.hell, 1.0 if heil and g.laeuft else 0.0, dt * 2.0)
		(a.glas.material_override as ShaderMaterial).set_shader_parameter("an", a.hell)
		var nah: bool = a.hell > 0.0 and haupt.p.com.distance_to(a.glas.global_position) < 22.0
		if nah and (a.art == "laufschrift" or Engine.get_process_frames() % 30 == 0): # die Schrift laeuft, der Rest reicht zweimal je Sekunde
			(a.flaeche as Control).queue_redraw()
			a.bild.frisch = 2
	if rechner:
		_pult_laufen()


func _wort(f: Control, at: Vector2, t: String, z: int, c: Color, s: Font = null, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	f.draw_string(s if s else _norm, at, t, al, w, z, c)


func _malen(a: Dictionary) -> void:
	var f: Control = a.flaeche
	f.draw_rect(Rect2(Vector2.ZERO, f.size), GRUND)
	if a.art == "laufschrift":
		var t := "+++ ".join(PackedStringArray(["", _lauftext(werk.wert(a.g, "Text")) + " "]))
		var w := _fett.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 66).x
		var x := -fposmod(_zeit * 150.0, w)
		while x < f.size.x:
			_wort(f, Vector2(x, 73), t, 66, GELB, _fett)
			x += w
		return
	match werk.wert(a.g, "Programm"):
		0: _bild_meldungen(f)
		1: _bild_strom(f)
		2: _bild_plan(f)
		3: _bild_fuehler(f)
		4: _bild_angebot(f)


func _lauftext(p: int) -> String:
	match p:
		0:
			var m: Array = haupt.zentrale.meldungen()
			return "ALLES IN ORDNUNG" if m.is_empty() else " +++ ".join(PackedStringArray(m.slice(0, 4).map(func(q: Array) -> String: return String(q[1]).to_upper())))
		1:
			if haupt.laden:
				return " +++ ".join(PackedStringArray(haupt.laden.werbung())).to_upper()
			return String(level.plan.d.titel).to_upper()
	return text


func _titel(f: Control, t: String, rechts := "") -> void:
	_wort(f, Vector2(40, 66), t, 44, HELL, _fett)
	_wort(f, Vector2(40, 66), rechts, 30, MATT, null, f.size.x - 80, HORIZONTAL_ALIGNMENT_RIGHT)
	f.draw_line(Vector2(40, 88), Vector2(f.size.x - 40, 88), LEISE, 2.0)


func _bild_meldungen(f: Control) -> void:
	var m: Array = haupt.zentrale.meldungen()
	for g in fuehler:
		if stand[g].meldet and g.laeuft and (werk.stellungen[g.name] as Stellwerk.Stellung).art.fuehler != "bewegung":
			m.push_front([g, "%s meldet" % g.titel])
	_titel(f, "Meldungen", level.plan.d.titel)
	if m.is_empty():
		_wort(f, Vector2(0, 350), "Alles in Ordnung", 84, HELL, _fett, f.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var y := 150.0
	for q: Array in m.slice(0, 7):
		f.draw_rect(Rect2(40, y - 34, 8, 44), WARN)
		_wort(f, Vector2(68, y), q[1], 38, HELL, null, f.size.x - 110)
		y += 66


func _bild_strom(f: Control) -> void:
	var kw := _bilanz()
	_titel(f, "Strom", "%d von %d kW" % [roundi(kw[1]), roundi(kw[0])])
	var r := Rect2(90, 120, f.size.x - 130, 420)
	var hoch := 60.0
	for v in verlauf:
		hoch = maxf(hoch, maxf(v.x, v.y) * 1.15)
	for k in 5:
		var y := r.end.y - r.size.y * k / 4.0
		f.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), LEISE, 1.0)
		_wort(f, Vector2(20, y + 8), str(roundi(hoch * k / 4.0)), 24, MATT)
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for i in verlauf.size():
		var x := r.end.x - (verlauf.size() - 1 - i) * r.size.x / 119.0
		a.push_back(Vector2(x, r.end.y - r.size.y * verlauf[i].x / hoch))
		b.push_back(Vector2(x, r.end.y - r.size.y * verlauf[i].y / hoch))
	if a.size() > 1:
		f.draw_polyline(b, MATT, 3.0, true)
		f.draw_polyline(a, GELB, 5.0, true)
		_wort(f, a[-1] + Vector2(-190, 34), "Verbrauch", 28, GELB, null, 180, HORIZONTAL_ALIGNMENT_RIGHT)
		_wort(f, b[-1] + Vector2(-190, -14), "Angebot", 28, MATT, null, 180, HORIZONTAL_ALIGNMENT_RIGHT)
	_wort(f, Vector2(90, 588), "vor zwei Minuten", 24, MATT)
	_wort(f, Vector2(90, 588), "jetzt", 24, MATT, null, r.size.x, HORIZONTAL_ALIGNMENT_RIGHT)


func _bild_plan(f: Control) -> void:
	_titel(f, "Schiffsplan", "Heck links, Bug rechts")
	var r := Rect2(50, 110, f.size.x - 100, f.size.y - 150)
	var lo := Vector2.INF
	var hi := -Vector2.INF
	var p := func(w: Vector3) -> Vector2: return Vector2(-w.z, w.x)
	for q: Array in _raeume():
		var b: AABB = level.rooms[q[0]]
		for e: Vector3 in [b.position, b.end]:
			lo = lo.min(p.call(e))
			hi = hi.max(p.call(e))
	var m := minf(r.size.x / (hi.x - lo.x), r.size.y / (hi.y - lo.y))
	var o := r.get_center() - (lo + hi) * 0.5 * m
	for q: Array in _raeume():
		var b: AABB = level.rooms[q[0]]
		var k := Rect2(p.call(b.position) * m + o, Vector2.ZERO).expand(p.call(b.end) * m + o)
		var heiss := fuehler.any(func(g: Netz.Geraet) -> bool: return _raum.get(g, "") == q[0] and stand[g].meldet and g.laeuft)
		f.draw_rect(k, Color(GELB, 0.16) if heiss else FELD)
		f.draw_rect(k, MATT, false, 2.0)
		_wort(f, k.position + Vector2(10, 30), q[1], 24, HELL, null, k.size.x - 12)
	for g in fuehler:
		if not is_instance_valid(g.node):
			continue
		var at: Vector2 = p.call(g.node.global_position) * m + o
		f.draw_circle(at, 9.0, GELB if stand[g].meldet else (HELL if g.laeuft else LEISE))
	if level.ship_box.has_point(haupt.p.com):
		var at: Vector2 = p.call(haupt.p.com) * m + o
		f.draw_arc(at, 13.0, 0, TAU, 24, WARN, 4.0, true)
		_wort(f, at + Vector2(20, 8), "du", 24, WARN)


## [Name, Titel] der Raeume. Das alte Wrack nennt keine, dort zaehlen die mit Fuehlern.
func _raeume() -> Array:
	return level.plan.d.raeume if level.plan.d.has("raeume") else (extra.raum as Dictionary).values().reduce(func(a: Array, r: String) -> Array: return a if a.any(func(q: Array) -> bool: return q[0] == r) else a + [[r, r]], [])


func _bild_fuehler(f: Control) -> void:
	_titel(f, "Fühler", "die letzte halbe Minute")
	var y := 108.0
	var h := minf(100.0, 500.0 / maxi(fuehler.size(), 1))
	for g in fuehler:
		var s: Dictionary = stand[g]
		var c := GELB if s.meldet else (HELL if g.laeuft else LEISE)
		_wort(f, Vector2(40, y + 36), g.titel, 32, c, _fett, 420)
		_wort(f, Vector2(40, y + 68), ("meldet" if s.meldet else "still") if g.laeuft else g.grund, 26, MATT if g.laeuft else WARN)
		var r := Rect2(480, y + 6, f.size.x - 520, h - 18)
		f.draw_rect(r, FELD)
		var grenze: float = messen(g)[1]
		var gy := r.end.y - r.size.y * grenze
		f.draw_dashed_line(Vector2(r.position.x, gy), Vector2(r.end.x, gy), MATT, 2.0, 10.0)
		var w := PackedVector2Array()
		for i in s.spur.size():
			w.push_back(Vector2(r.position.x + r.size.x * i / 59.0, r.end.y - r.size.y * clampf(s.spur[i], 0.0, 1.0)))
		if w.size() > 1:
			f.draw_polyline(w, c, 4.0, true)
		y += h


func _bild_angebot(f: Control) -> void:
	if haupt.laden == null:
		_wort(f, Vector2(0, 340), level.plan.d.titel, 90, HELL, _fett, f.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var l: Dictionary = level.plan.d.laden
	_titel(f, l.firma, l.spruch)
	var q: Array = haupt.laden.auszug(6)
	_wort(f, Vector2(40, 136), "Aus dem Regal", 30, MATT)
	var y := 186.0
	for z: Array in q:
		_wort(f, Vector2(40, y), z[0], 34, HELL, null, 480)
		_wort(f, Vector2(40, y), "%d Cr" % z[1], 34, GELB, _fett, 560, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 54
	_wort(f, Vector2(680, 136), "Wir suchen", 30, MATT)
	y = 186.0
	for t: String in haupt.laden.gesucht():
		_wort(f, Vector2(680, y), t, 34, HELL, null, 380)
		y += 54
	_wort(f, Vector2(40, 580), "Nimm, was du brauchst. Bezahlt wird an der Kasse.", 28, MATT)


# --- Automatikrechner: Regeln schreiben --------------------------------------------------------------------

func _pult_bauen() -> void:
	_pult = Bildschirm.new()
	_pult.haupt = haupt
	add_child(_pult)
	_pult.taste.connect(func(k: Key, echo: bool) -> void: taste(k, echo))
	_pult.zeichen.connect(_tippen)
	_pult.abgerissen.connect(zu)
	_glas = _pult.scheibe(Pruefschiff._netzkoerper(rechner.node), GLAS.automatik)
	_pult.einpassen(_glas)
	_flaeche = Control.new()
	_flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flaeche.draw.connect(_pult_malen)
	_flaeche.gui_input.connect(_griff)
	_pult.bild.add_child(_flaeche)


func _pult_laufen() -> void:
	if not is_instance_valid(_glas):
		return
	_glas.visible = Netz.heil(rechner.node)
	(_glas.material_override as ShaderMaterial).set_shader_parameter("an", 1.0 if rechner.laeuft else 0.0)
	if offen and not rechner.laeuft:
		zu()
		haupt.hud.say("Der Automatikrechner ist aus: " + rechner.grund, 4.0)
	if Engine.get_process_frames() % (15 if offen else 60) == 0 and rechner.laeuft and haupt.p.com.distance_to(_glas.global_position) < 9.0:
		neu()


func neu() -> void:
	_pult.tippen = tippt
	_flaeche.queue_redraw()
	_pult.frisch = maxi(_pult.frisch, 2)


func auf(g: Netz.Geraet) -> void:
	if offen or g != rechner:
		return
	if not g.laeuft:
		haupt.hud.say("Der Automatikrechner ist aus: " + g.grund, 3.0)
		return
	offen = true
	werk.offen = true
	_pult.hin(_glas)
	neu()


func zu() -> void:
	if not offen:
		return
	offen = false
	tippt = false
	werk.offen = false
	_pult.weg()
	_merken()


func _merken() -> void:
	gemerkt[level.plan.d.titel] = {"text": text, "regeln": regeln.map(func(r: Dictionary) -> Dictionary: return r.duplicate())}


## Felder einer Regel: Quelle, Bedingung, Geraet, Stufe, danach
func drehen(d: int) -> void:
	if zeile >= REGELN:
		return
	var r: Dictionary = regeln[zeile]
	var z := ziele()
	var q := quellen()
	if z.is_empty() or q.is_empty():
		return
	if r.is_empty():
		r = regel(q[0], 0, z[0][0].name, z[0][1], (z[0][3] as Array).size() - 1)
		r.an = false # erst fertig schreiben, dann einschalten
		regeln[zeile] = r
		neu()
		return
	_loslassen(r)
	match feld:
		0:
			r.wenn = q[posmod(q.find(r.wenn) + d, q.size())]
			r.ist = 0
		1:
			r.ist = posmod(int(r.ist) + d, bedingungen(r.wenn).size())
		2:
			var i := 0
			for k in z.size():
				if (z[k][0] as Netz.Geraet).name == r.geraet and z[k][1] == r.key:
					i = k
			i = posmod(i + d, z.size())
			r.geraet = z[i][0].name
			r.key = z[i][1]
			r.wert = (z[i][3] as Array).size() - 1
		3:
			var s: Array = ziel(r)
			if s.size():
				r.wert = posmod(int(r.wert) + d, (s[3] as Array).size())
		4:
			r.zurueck = not r.zurueck
	neu()


## Bevor sich eine Regel aendert, nimmt sie zurueck, was sie geschaltet hat.
func _loslassen(r: Dictionary) -> void:
	if r.size() and r.aktiv:
		if r.zurueck:
			_schalten(r, r.alt)
		r.aktiv = false
	if r.size():
		r.seit = -99.0


func umschalten() -> void:
	if zeile >= REGELN:
		tippt = not tippt
	elif (regeln[zeile] as Dictionary).size():
		_loslassen(regeln[zeile])
		regeln[zeile].an = not regeln[zeile].an
	else:
		drehen(1)
	neu()


func taste(k: Key, echo := false) -> void:
	if tippt:
		match k:
			KEY_BACKSPACE:
				text = text.left(-1)
			KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE:
				tippt = false
		neu()
		return
	match k:
		KEY_ESCAPE:
			if not echo:
				zu()
				return
		KEY_W, KEY_UP:
			zeile = posmod(zeile - 1, REGELN + 1)
		KEY_S, KEY_DOWN:
			zeile = posmod(zeile + 1, REGELN + 1)
		KEY_Q:
			feld = posmod(feld - 1, 5)
		KEY_E:
			feld = posmod(feld + 1, 5)
		KEY_A, KEY_LEFT:
			drehen(-1)
		KEY_D, KEY_RIGHT:
			drehen(1)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if not echo:
				umschalten()
		KEY_DELETE, KEY_X:
			if zeile < REGELN:
				_loslassen(regeln[zeile])
				regeln[zeile] = {}
	neu()


func _tippen(t: String) -> void:
	if tippt and text.length() < 60:
		text += t.to_upper()
		neu()


func _griff(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_maus = (e as InputEventMouseMotion).position
	elif e is InputEventMouseButton and e.pressed:
		_maus = (e as InputEventMouseButton).position
		var d := 1 if (e as InputEventMouseButton).button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_WHEEL_UP] else -1
		for q: Array in _klick:
			if (q[0] as Rect2).has_point(_maus):
				zeile = q[1]
				if q[2] < 0:
					if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
						umschalten()
				else:
					feld = q[2]
					drehen(d)
				neu()
				return


func _pult_malen() -> void:
	var f := _flaeche
	var gr := f.size
	_klick = []
	f.draw_rect(Rect2(Vector2.ZERO, gr), GRUND)
	_wort(f, Vector2(30, 46), "Automatik", 32, HELL, _fett)
	_wort(f, Vector2(30, 46), level.plan.d.titel, 20, MATT, null, gr.x - 60, HORIZONTAL_ALIGNMENT_RIGHT)
	var y := 66.0
	for i in REGELN:
		var r: Dictionary = regeln[i]
		var k := Rect2(20, y, gr.x - 40, 80)
		f.draw_rect(k, FELD)
		if i == zeile:
			f.draw_rect(Rect2(20, y, 5, 80), HELL)
		var knopf := Rect2(gr.x - 122, y + 10, 92, 60)
		_klick.push_back([knopf if r.size() else k, i, -1])
		if r.is_empty():
			_wort(f, Vector2(42, y + 47), "%d   freie Zeile, D: neue Regel" % (i + 1), 20, MATT)
			y += 86
			continue
		var z := ziel(r)
		var c := HELL if r.an else MATT
		var t: Variant = trifft(r.wenn, r.ist)
		_wort(f, Vector2(42, y + 31), "wenn", 19, MATT)
		_wort(f, Vector2(42, y + 66), "dann", 19, MATT)
		_feld(f, i, 0, Vector2(104, y + 6), 330, quelle_name(r.wenn), c)
		_feld(f, i, 1, Vector2(442, y + 6), 180, bedingungen(r.wenn)[r.ist], c)
		_feld(f, i, 2, Vector2(104, y + 41), 330, z[2] if z.size() else "Gerät fehlt", c if z.size() else WARN)
		_feld(f, i, 3, Vector2(442, y + 41), 180, z[3][r.wert] if z.size() else "", c)
		_feld(f, i, 4, Vector2(630, y + 41), 180, "danach zurück" if r.zurueck else "bleibt so", c)
		if t == null:
			_wort(f, Vector2(634, y + 31), "Fühler schweigt", 18, WARN)
		elif r.aktiv:
			_wort(f, Vector2(634, y + 31), "trifft gerade zu", 18, GELB)
		f.draw_rect(knopf, HELL if r.an else LEISE)
		_wort(f, knopf.position + Vector2(0, 38), "ein" if r.an else "aus", 22, GRUND if r.an else HELL, _fett, knopf.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		y += 86
	var k := Rect2(20, y + 2, gr.x - 40, 46)
	_klick.push_back([k, REGELN, -1])
	f.draw_rect(k, FELD)
	if zeile == REGELN:
		f.draw_rect(Rect2(20, y + 2, 5, 46), HELL)
	_wort(f, Vector2(42, y + 32), "Laufschrift", 19, MATT)
	_wort(f, Vector2(160, y + 33), text + ("_" if tippt and _tick % 40 < 20 else ""), 22, GELB if tippt else HELL, null, gr.x - 200)
	_wort(f, Vector2(30, gr.y - 34), "W S: Zeile    Q E: Feld    A D: ändern    Leertaste: ein, aus" if zeile < REGELN else ("Tippen, Eingabe: fertig" if tippt else "Leertaste: Text schreiben"), 19, MATT)
	_wort(f, Vector2(30, gr.y - 12), "X: Regel löschen    B: weggehen", 19, MATT)


func _feld(f: Control, i: int, nr: int, at: Vector2, w: float, t: String, c: Color) -> void:
	var r := Rect2(at, Vector2(w, 32))
	_klick.push_back([r, i, nr])
	var hier := i == zeile and nr == feld
	f.draw_rect(r, LEISE if hier or r.has_point(_maus) else GRUND)
	if hier:
		f.draw_rect(r, HELL, false, 2.0)
	_wort(f, at + Vector2(10, 23), t, 19, c, null, w - 14)


func _exit_tree() -> void:
	_merken()

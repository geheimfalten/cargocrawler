class_name Wasser
extends Node3D
## Freies Wasser: Teilchen mit Volumen, Masse, Impuls
## Ablauf: Kraefte -> Thread (Druck, Zusammenhalt, Pfoten) -> Wandkontakt -> Uebernahme
## Takt 30 Hz, Wandkontakt auf zwei Physikschritte verteilt
## Mengenregel: Liter nur verschieben, nie loeschen
## Zwei Fluessigkeiten je Ort, unvermischt: bei() Wasser, sprit() Treibstoff (Flammen: world/feuer.gd)

const MOST := 200                  ## Teilchen je Ort
const MOST_WEB := 90
const SPRIT_MOST := 110
const SPRIT_WEB := 45
const KORN := 0.25                 ## l, Wunschgroesse eines Teilchens
const DT := 1.0 / 30.0
const WEITE := 1.62                ## Reichweite in Teilchenabstaenden
const DICHTE := 1.6               ## Ruhedichte
const DRUCK := 0.17
const NAH := 0.3
const ZAEH := 0.16                ## Angleichen benachbarter Tempi
const LUFT := 0.10                 ## 1/s, Bremsung in Raeumen
const SPRITZ := 0.4
const HAFT := 1.5                  ## m/s2, Zug zur benetzten Wand
const SCHNELL := 9.0               ## m/s
const FERN := 45.0                 ## m, ab hier halber Takt
const RUHE := 0.025                ## m/s

var level: Level
var p := PackedVector3Array()
var v := PackedVector3Array()
var l := PackedFloat32Array()      ## Liter
var trueb := PackedFloat32Array()  ## 0 sauber, 1 verschmutzt
var frost := PackedFloat32Array()  ## 0 fluessig, 1 fest
var wand := PackedVector3Array()   ## Normale der beruehrten Flaeche, ZERO: frei
var ebene := PackedFloat32Array()  ## Abstand der gemerkten Wandebene, INF: keine
var eck := PackedVector3Array()    ## zweite Flaeche in Ecken: Normale, ZERO: keine
var eck_d := PackedFloat32Array()  ## und ihr Abstand
var kraft := PackedVector3Array()  ## m/s2 von aussen
var haufen := PackedInt32Array()   ## Teilchen -> Nummer des zusammenhaengenden Stuecks
var stuecke: Array[Dictionary] = []  ## {n, liter, mitte, tempo, box, strom, aussen}
var alt := PackedVector3Array()    ## Lage vor der letzten Uebernahme, zum Glaetten
var gaeste := PackedVector4Array() ## nur gezeichnet: Wasser in Rohren, w = Liter
var sog := []                      ## [Ort, Richtung, Reichweite, Staerke]
var halter := PackedVector3Array() ## Punkte, an denen Wasser haengen bleibt (Kabelenden)
var kugeln: Array = []             ## [Ort, Radius, Tempo] der Figur
var ms := {"thread": 0.0, "haupt": 0.0, "haupt_max": 0.0}
var schlaeft := false
var bild: Node3D                   ## Zeichnung, world/wasserbild.gd
var art := "wasser"
var grenze := MOST
var marken: Array = []             ## je Teilchen ein Anhang oder null, sein Feld i folgt dem Teilchen

var _auftrag := -1
var _erg := {}
var _phase := 0                    ## 0 frei, 1 rechnet, 2 halbe Wandpruefung
var _seit := 0                     ## Physikschritte seit der Uebernahme
var _still := 0
var _tick := 0
var _feld_i := 0
var _frage := PhysicsRayQueryParameters3D.new()
var _faden := not OS.has_feature("web") or OS.has_feature("threads")
var _stoesse := {}                 ## Koerper -> [Impuls, Impuls x Ort]
var _lauf := 0
var _takt := 2                     ## Physikschritte je Rechnung: 2, in Ruhe 4
var _geaendert := true           ## Paarliste und Stuecke ungueltig
var _neu := false                  ## Zahl der Teilchen seit Auftragsbeginn geaendert

static var _da := {}
static var _da_sprit := {}


static func bei(lv: Level) -> Wasser:
	var w: Variant = _da.get(lv.get_instance_id())
	if is_instance_valid(w):
		return w
	var neu := Wasser.new()
	neu.level = lv
	neu.grenze = most() if OS.has_feature("web") else int(lv.get_meta("wasser_most", most()))
	_da[lv.get_instance_id()] = neu
	lv.add_child(neu)
	return neu


static func sprit(lv: Level) -> Wasser:
	var w: Variant = _da_sprit.get(lv.get_instance_id())
	if is_instance_valid(w):
		return w
	var neu := Wasser.new()
	neu.level = lv
	neu.art = "sprit"
	neu.grenze = SPRIT_WEB if OS.has_feature("web") else SPRIT_MOST
	_da_sprit[lv.get_instance_id()] = neu
	lv.add_child(neu)
	return neu


static func da(lv: Level) -> bool:
	return is_instance_valid(_da.get(lv.get_instance_id()))


static func most() -> int:
	return MOST_WEB if OS.has_feature("web") else MOST


## Schwerpunkt gegen den Ursprung, Weltachsen
static func schwerpunkt(b: RigidBody3D) -> Vector3:
	var s := PhysicsServer3D.body_get_direct_state(b.get_rid())
	return s.center_of_mass if s else Vector3.ZERO


static func abstand(liter: float) -> float:
	return pow(liter * 0.001, 1.0 / 3.0)


func _ready() -> void:
	set_meta("buendel", true) # nicht schneidbar
	_frage.collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM
	bild = preload("res://world/wasserbild.gd").new()
	bild.set("wasser", self)
	add_child(bild)


func _exit_tree() -> void:
	if _auftrag >= 0:
		WorkerThreadPool.wait_for_task_completion(_auftrag)
		_auftrag = -1
	(_da_sprit if art == "sprit" else _da).erase(level.get_instance_id() if is_instance_valid(level) else 0)


func menge() -> float:
	var s := 0.0
	for x in l:
		s += x
	return s


# --- Zugang ------------------------------------------------------------------

func dazu(at: Vector3, tempo: Vector3, liter: float, schmutz := 0.0, kalt := 0.0) -> int:
	if liter <= 0.0:
		return -1
	if p.size() >= grenze and not _platz():
		var i := naechstes(at)
		_mischen(i, liter, tempo, schmutz)
		return i
	p.push_back(at)
	v.push_back(tempo)
	l.push_back(liter)
	trueb.push_back(schmutz)
	frost.push_back(kalt)
	wand.push_back(Vector3.ZERO)
	ebene.push_back(INF)
	eck.push_back(Vector3.ZERO)
	eck_d.push_back(0.0)
	kraft.push_back(Vector3.ZERO)
	haufen.push_back(-1)
	alt.push_back(at)
	marken.push_back(null)
	_neu = true
	wecken()
	return p.size() - 1


## Menge auf viele Teilchen verteilt, orte: Startpunkte
func schwall(orte: PackedVector3Array, liter: float, tempo: Callable, schmutz := 0.0) -> void:
	if orte.is_empty() or liter <= 0.0:
		return
	var je := liter / orte.size()
	for q in orte:
		dazu(q, tempo.call(q), je, schmutz)


func weg(i: int) -> void:
	var e := p.size() - 1
	if marken[i]:
		marken[i].i = -1
	marken[i] = marken[e] if i != e else null
	if marken[i]:
		marken[i].i = i
	marken.resize(e)
	if i != e:
		p[i] = p[e]
		v[i] = v[e]
		l[i] = l[e]
		trueb[i] = trueb[e]
		frost[i] = frost[e]
		wand[i] = wand[e]
		ebene[i] = ebene[e]
		eck[i] = eck[e]
		eck_d[i] = eck_d[e]
		kraft[i] = kraft[e]
		haufen[i] = haufen[e]
		alt[i] = alt[e]
	for a: Variant in [p, v, l, trueb, frost, wand, ebene, eck, eck_d, kraft, haufen, alt]:
		a.resize(e)
	_neu = true


func _mischen(i: int, liter: float, tempo: Vector3, schmutz: float) -> void:
	var g := l[i] + liter
	v[i] = (v[i] * l[i] + tempo * liter) / g
	trueb[i] = (trueb[i] * l[i] + schmutz * liter) / g
	l[i] = g
	wecken()


## Zwei nahe, kleine Teilchen vereinen, Impuls und Menge bleiben
func _platz() -> bool:
	var a := -1
	var bd := INF
	for k in p.size():
		if l[k] < bd:
			bd = l[k]
			a = k
	var b := -1
	bd = INF
	for k in p.size():
		var d := p[k].distance_squared_to(p[a])
		if k != a and d < bd:
			bd = d
			b = k
	if b < 0 or bd > 4.0:
		return false
	var g := l[a] + l[b]
	p[b] = (p[a] * l[a] + p[b] * l[b]) / g
	alt[b] = p[b]
	_mischen(b, l[a], v[a], trueb[a])
	if marken[a] and marken[b]:
		marken[b].aufnehmen(marken[a])
	weg(a)
	return true


func naechstes(at: Vector3) -> int:
	var b := -1
	var bd := INF
	for k in p.size():
		var d := p[k].distance_squared_to(at)
		if d < bd:
			bd = d
			b = k
	return b


func wecken() -> void:
	schlaeft = false
	_still = 0


# --- Takt --------------------------------------------------------------------

func _physics_process(_dt: float) -> void:
	_tick += 1
	_seit += 1
	if p.is_empty():
		if _phase == 1:
			_abholen()
		_phase = 0
		return
	var t := Time.get_ticks_usec()
	if schlaeft and _tick % 6 == 0:
		_pruefen_ob_wach()
	if _phase == 1 and _abholen():
		if _neu: # Teilchen dazu oder weg: Ergebnis passt nicht mehr
			_geaendert = true
			_phase = 0
		else:
			_wandkontakt(0, p.size() / 2)
			_phase = 2
	elif _phase == 2:
		if _neu:
			_geaendert = true
			_phase = 0
		else:
			_wandkontakt(p.size() / 2, p.size())
			_uebernehmen()
			_phase = 0
	if _phase == 0 and not schlaeft and _seit >= _takt - 2 and (not _weit_weg() or _tick % 4 == 0):
		_starten()
	var z := (Time.get_ticks_usec() - t) / 1000.0
	ms.haupt = lerpf(ms.haupt, z, 0.05)
	ms.haupt_max = maxf(ms.haupt_max, z)


func _weit_weg() -> bool:
	var c := get_viewport().get_camera_3d()
	return c != null and stuecke.size() > 0 and c.global_position.distance_to(stuecke[0].mitte) > FERN


func _starten() -> void:
	_kugeln_holen()
	# Kraftfelder: ein Viertel je Takt
	if Forces.all.size():
		for i in range(_feld_i, p.size(), 4):
			kraft[i] = Forces.accel_at(p[i])
		_feld_i = (_feld_i + 1) % 4
	elif _feld_i >= 0:
		kraft.fill(Vector3.ZERO)
		_feld_i = 0
	_geaendert = _geaendert or _neu
	_neu = false
	var vor := _erg
	_lauf += 1
	# Kopien: Packed-Arrays sind Verweise, der Thread liest mit
	_erg = {"p": p.duplicate(), "v": v.duplicate(), "l": l.duplicate(), "wand": wand.duplicate(), "kraft": kraft.duplicate(), "frost": frost.duplicate(), "kugeln": kugeln.duplicate(), "sog": sog.duplicate(), "halter": halter.duplicate(), "dt": DT * _takt * 0.5, "fertig": false}
	_erg["zaehlen"] = _lauf % 3 == 0 or stuecke.is_empty() or haufen.size() != p.size() or _geaendert
	if _lauf % 2 == 1 and not _geaendert and vor.has("pa"):
		_erg["liste"] = true
		_erg["pa"] = vor.pa
		_erg["pb"] = vor.pb
	_geaendert = false
	_phase = 1
	if _faden:
		_auftrag = WorkerThreadPool.add_task(rechnen.bind(_erg))
	else:
		rechnen(_erg)


func _abholen() -> bool:
	if not _erg.get("fertig", false):
		return false
	if _auftrag >= 0:
		WorkerThreadPool.wait_for_task_completion(_auftrag)
		_auftrag = -1
	ms.thread = lerpf(ms.thread, _erg.ms, 0.1)
	return true


func _kugeln_holen() -> void:
	kugeln.clear()
	var f := level.player
	if not is_instance_valid(f) or f.chest == null:
		return
	kugeln.push_back([f.chest.global_position, 0.21, f.chest.linear_velocity])
	kugeln.push_back([f.pelvis.global_position, 0.19, f.pelvis.linear_velocity])
	kugeln.push_back([f.chest.global_transform * Vector3(0, 0.05, -0.42), 0.14, f.chest.linear_velocity])
	for g in f.limbs:
		kugeln.push_back([g.foot, 0.075, g.foot_v.limit_length(6.0)])


func _pruefen_ob_wach() -> void:
	_kugeln_holen()
	var b := AABB(p[0], Vector3.ZERO)
	for q in p:
		b = b.expand(q)
	b = b.grow(0.3)
	if sog.size() or Forces.all.size() and _tick % 30 == 0 and Forces.accel_at(b.get_center()).length() > 0.05:
		wecken()
	for k: Array in kugeln:
		if b.has_point(k[0]) and (k[2] as Vector3).length() > 0.05:
			wecken()
			return
	for q: Loot in Loot.all:
		if not q.freeze and not q.sleeping and b.grow(q.size * 0.5).has_point(q.global_position) and q.linear_velocity.length() > 0.05:
			wecken()
			return


# --- Rechnung, ohne Szene ----------------------------------------------------

static func rechnen(e: Dictionary) -> void:
	var t0 := Time.get_ticks_usec()
	var dt: float = e.dt
	var p0: PackedVector3Array = e.p
	var x := p0.duplicate()
	var u: PackedVector3Array = e.v.duplicate()
	var lit: PackedFloat32Array = e.l
	var wn: PackedVector3Array = e.wand
	var a: PackedVector3Array = e.kraft
	var fr: PackedFloat32Array = e.frost
	var n := x.size()
	var h := PackedFloat32Array()
	h.resize(n)
	var zelle := 0.0
	for i in n:
		h[i] = pow(lit[i] * 0.001, 1.0 / 3.0) * WEITE
		zelle = maxf(zelle, h[i])
	# Sog der Duese
	for s: Array in e.sog:
		var ort: Vector3 = s[0]
		var hin: Vector3 = s[1]
		for i in n:
			var d: Vector3 = ort - x[i]
			var w := d.length()
			if w > s[2] or w < 0.001:
				continue
			d /= w
			if w > 0.4 and -d.dot(hin) < 0.25:
				continue
			var ziel := d * lerpf(3.4, 1.2, w / float(s[2]))
			u[i] = u[i].lerp(ziel, float(s[3]) * dt * (1.25 - w / float(s[2])))
	for i in n:
		var q := u[i] + a[i] * dt
		if wn[i] != Vector3.ZERO:
			q -= wn[i] * HAFT * dt
		u[i] = (q * (1.0 - LUFT * dt) if fr[i] <= 0.0 else q).limit_length(SCHNELL) # Frost: All, keine Luft
		x[i] += u[i] * dt
	for o: Vector3 in e.halter:
		for i in n:
			var d := o - x[i]
			var q := d.length_squared()
			if q < 0.09:
				q = sqrt(q)
				u[i] = u[i] * 0.93 + d * (0.5 if q > 0.06 else 0.0)
				x[i] += d * dt * 0.5
	# Nachbarn im Gitter, nur halbe Umgebung. Liste gilt zwei Takte, daher 10 % Zugabe
	var pa: PackedInt32Array = e.get("pa", PackedInt32Array())
	var pb: PackedInt32Array = e.get("pb", PackedInt32Array())
	if not e.get("liste", false):
		pa = PackedInt32Array()
		pb = PackedInt32Array()
		var g := {}
		var kz := 1.0 / (zelle * 1.1)
		for i in n:
			var k := Vector3i((x[i] * kz).floor())
			if g.has(k):
				(g[k] as Array[int]).push_back(i)
			else:
				var neu_: Array[int] = [i]
				g[k] = neu_
		for k: Vector3i in g:
			var hier: Array[int] = g[k]
			var andere: Array[int] = []
			for o: Vector3i in NACHBARN:
				if g.has(k + o):
					andere.append_array(g[k + o])
			var m := hier.size()
			for s in m:
				var i := hier[s]
				var xi := x[i]
				var hi := h[i] * 0.55
				for r in range(s + 1, m):
					var j := hier[r]
					var hh := hi + h[j] * 0.55
					if xi.distance_squared_to(x[j]) < hh * hh:
						pa.push_back(i)
						pb.push_back(j)
				for j in andere:
					var hh := hi + h[j] * 0.55
					if xi.distance_squared_to(x[j]) < hh * hh:
						pa.push_back(i)
						pb.push_back(j)
	var np := pa.size()
	var pq := PackedFloat32Array()
	var pd := PackedVector3Array()
	pq.resize(np)
	pd.resize(np)
	var rho := PackedFloat32Array()
	var rhn := PackedFloat32Array()
	rho.resize(n)
	rhn.resize(n)
	for c in np:
		var i := pa[c]
		var j := pb[c]
		var d := x[j] - x[i]
		var r := d.length()
		var q := 1.0 - 2.0 * r / (h[i] + h[j])
		if q <= 0.0:
			continue
		pq[c] = q
		pd[c] = d / r if r > 1e-4 else Vector3.UP
		var w := q * q
		rho[i] += w
		rho[j] += w
		w *= q
		rhn[i] += w
		rhn[j] += w
	var ver := PackedVector3Array()
	ver.resize(n)
	for c in np:
		var q := pq[c]
		if q <= 0.0:
			continue
		var i := pa[c]
		var j := pb[c]
		var hh := (h[i] + h[j]) * 0.5
		var druck := (rho[i] + rho[j] - 2.0 * DICHTE) * DRUCK * 0.5
		var s := (druck * q + (rhn[i] + rhn[j]) * 0.5 * NAH * q * q) * hh * 0.5
		var f := pd[c] * clampf(s, -0.03 * hh, 0.22 * hh)
		var mi := lit[i]
		var mj := lit[j]
		var ge := 2.0 / (mi + mj)
		ver[i] -= f * mj * ge
		ver[j] += f * mi * ge
	for i in n:
		x[i] += ver[i].limit_length(h[i] * 0.4)
	# Figur: verdraengt Wasser, bekommt den Gegenstoss
	var gegen := []
	var kontakt := []
	var box := AABB(x[0], Vector3.ZERO)
	for q in x:
		box = box.expand(q)
	for s: Array in e.kugeln:
		var ort: Vector3 = s[0]
		var tempo: Vector3 = s[2]
		ort += tempo * dt
		var imp := Vector3.ZERO
		var nass := -1
		if not box.grow(float(s[1]) + zelle).has_point(ort):
			gegen.push_back(imp)
			kontakt.push_back(nass)
			continue
		for i in n:
			var d := x[i] - ort
			var weit: float = s[1] + h[i] * 0.34
			var q := d.length_squared()
			if q < weit * weit:
				q = sqrt(q)
				var hin := d / q if q > 1e-4 else Vector3.UP
				var schieb := hin * (weit - q)
				x[i] += schieb
				imp -= schieb / dt * lit[i]
				nass = i
		gegen.push_back(imp)
		kontakt.push_back(nass)
	for i in n:
		u[i] = (x[i] - p0[i]) / dt
	# Zaehigkeit
	var glatt := PackedVector3Array()
	glatt.resize(n)
	for c in np:
		if pq[c] <= 0.0:
			continue
		var i := pa[c]
		var j := pb[c]
		var z := ZAEH + maxf(fr[i], fr[j]) * 0.12
		var f := (u[j] - u[i]) * pq[c] * z * 2.0 / (lit[i] + lit[j])
		glatt[i] += f * lit[j]
		glatt[j] -= f * lit[i]
	for i in n:
		u[i] = (u[i] + glatt[i]).limit_length(SCHNELL)
	# zusammenhaengende Stuecke, jeder dritte Takt
	if e.get("zaehlen", true):
		var kopf := PackedInt32Array()
		kopf.resize(n)
		for i in n:
			kopf[i] = i
		for c in np:
			if pq[c] < 0.06:
				continue
			var i := pa[c]
			var j := pb[c]
			while kopf[i] != i:
				kopf[i] = kopf[kopf[i]]
				i = kopf[i]
			while kopf[j] != j:
				kopf[j] = kopf[kopf[j]]
				j = kopf[j]
			if i != j:
				kopf[j] = i
		var nr := {}
		var hf := PackedInt32Array()
		hf.resize(n)
		var st: Array[Dictionary] = []
		for i in n:
			var r := i
			while kopf[r] != r:
				r = kopf[r]
			if not nr.has(r):
				nr[r] = st.size()
				st.push_back({"n": 0, "liter": 0.0, "mitte": Vector3.ZERO, "tempo": Vector3.ZERO, "box": AABB(x[i], Vector3.ZERO), "strom": false})
			var k: int = nr[r]
			hf[i] = k
			var s: Dictionary = st[k]
			s.n += 1
			s.liter += lit[i]
			s.mitte += x[i] * lit[i]
			s.tempo += u[i] * lit[i]
			s.box = (s.box as AABB).expand(x[i])
		for s in st:
			s.mitte /= s.liter
			s.tempo /= s.liter
		e["haufen"] = hf
		e["stuecke"] = st
	e["x"] = x
	e["u"] = u
	e["pa"] = pa
	e["pb"] = pb
	e["gegen"] = gegen
	e["kontakt"] = kontakt
	e["paare"] = np
	e["ms"] = (Time.get_ticks_usec() - t0) / 1000.0
	e["fertig"] = true


const NACHBARN: Array[Vector3i] = [
	Vector3i(1, 0, 0), Vector3i(-1, 1, 0), Vector3i(0, 1, 0), Vector3i(1, 1, 0),
	Vector3i(-1, -1, 1), Vector3i(0, -1, 1), Vector3i(1, -1, 1), Vector3i(-1, 0, 1), Vector3i(0, 0, 1), Vector3i(1, 0, 1),
	Vector3i(-1, 1, 1), Vector3i(0, 1, 1), Vector3i(1, 1, 1)]


# --- Wand und Koerper --------------------------------------------------------

func _wandkontakt(von: int, bis: int) -> void:
	var raum := get_world_3d().direct_space_state
	var x: PackedVector3Array = _erg.x
	var u: PackedVector3Array = _erg.u
	for i in range(von, bis):
		var r := abstand(l[i]) * 0.5
		if eck[i] != Vector3.ZERO: # zweite Flaeche: nie hindurch, gelegentlich nachsehen, ob es sie dort noch gibt
			var e := x[i].dot(eck[i]) - eck_d[i]
			if e > r * 1.8:
				eck[i] = Vector3.ZERO
			elif e < r * 0.9:
				x[i] += eck[i] * (r * 0.9 - e)
				var ve := u[i].dot(eck[i])
				if ve < 0.0:
					u[i] -= eck[i] * ve
				if (i + _lauf) % 6 == 0:
					_frage.from = p[i]
					_frage.to = p[i] - eck[i] * r * 1.5
					if raum.intersect_ray(_frage).is_empty():
						eck[i] = Vector3.ZERO
		var weg_ := x[i] - p[i]
		if ebene[i] != INF and (i + _lauf) % 4: # gemerkte Ebene statt Strahl, jeder vierte Takt prueft nach
			var a := x[i].dot(wand[i]) - ebene[i]
			if weg_.length_squared() < r * r * 0.03 and a < r * 1.8: # drei Takte ohne Strahl: zusammen unter r
				if a < r:
					x[i] += wand[i] * (r - a)
					var hinein := u[i].dot(wand[i])
					if hinein < 0.0:
						u[i] -= wand[i] * hinein
					u[i] *= 0.97
				continue
		var hin := weg_ if wand[i] == Vector3.ZERO else weg_ - wand[i] * (r + maxf(0.0, weg_.dot(wand[i])))
		var lang := hin.length()
		if lang < 0.0004:
			continue
		hin /= lang
		_frage.from = p[i]
		_frage.to = p[i] + hin * (lang + r)
		var t := raum.intersect_ray(_frage)
		if t.is_empty():
			wand[i] = Vector3.ZERO
			ebene[i] = INF
			continue
		var nn: Vector3 = t.normal
		if nn == Vector3.ZERO:
			continue
		var at: Vector3 = t.position
		# Mitte auf Abstand r, Rest der Bewegung entlang der Flaeche
		var tief := r - (x[i] - at).dot(nn)
		if tief > 0.0:
			x[i] += nn * tief
			# schraeger Weg: nie hinter die getroffene Flaeche
			if (x[i] - at).length() > lang + r:
				x[i] = at + nn * r
		# Ecke: auf dem Weg entlang der einen Flaeche keine zweite durchqueren
		var neu := x[i] - p[i]
		if neu.length_squared() > r * r * 0.0004: # auch langsames Kriechen
			_frage.from = p[i]
			_frage.to = p[i] + neu + neu.normalized() * r * 0.6
			var z2 := raum.intersect_ray(_frage)
			if z2.size() and (z2.normal as Vector3) != Vector3.ZERO:
				var t2 := r * 0.6 - (x[i] - (z2.position as Vector3)).dot(z2.normal)
				if t2 > 0.0:
					x[i] += (z2.normal as Vector3) * t2
					if (x[i] - p[i]).length_squared() > neu.length_squared() * 1.5: # Kante: stehen bleiben
						x[i] = p[i]
					if z2.collider is StaticBody3D and not z2.collider is AnimatableBody3D and (z2.normal as Vector3).dot(nn) < 0.8:
						eck[i] = z2.normal
						eck_d[i] = (z2.normal as Vector3).dot(z2.position)
					var v2 := u[i].dot(z2.normal)
					if v2 < 0.0:
						u[i] -= (z2.normal as Vector3) * v2
		var k: Object = t.collider
		var vb := Vector3.ZERO
		if k is RigidBody3D and not (k as RigidBody3D).freeze:
			var rb := k as RigidBody3D
			vb = rb.linear_velocity + rb.angular_velocity.cross(at - rb.global_position - schwerpunkt(rb))
		var rel := u[i] - vb
		var vn := rel.dot(nn)
		if vn < 0.0:
			var ds := -nn * vn * 1.08
			var tang := rel - nn * vn
			ds -= tang * 0.05
			if vn < -1.6: # Aufprall: auseinanderspritzen
				var z := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)
				z -= nn * z.dot(nn)
				ds += z * -vn * SPRITZ + nn * -vn * randf() * SPRITZ * 0.3
			u[i] += ds
			if k is RigidBody3D and not (k as RigidBody3D).freeze:
				if not _stoesse.has(k):
					_stoesse[k] = [Vector3.ZERO, Vector3.ZERO, 0.0]
				var q: Array = _stoesse[k]
				var j := -ds * l[i]
				q[0] += j
				q[1] += at * j.length()
				q[2] += j.length()
		if ebene[i] != INF and wand[i].dot(nn) < 0.8: # Wechsel der Flaeche: die alte bleibt als Ecke
			eck[i] = wand[i]
			eck_d[i] = ebene[i]
		wand[i] = nn
		ebene[i] = nn.dot(at) if k is StaticBody3D and not k is AnimatableBody3D else INF
	_erg.x = x
	_erg.u = u


func _uebernehmen() -> void:
	alt = p
	p = _erg.x
	v = _erg.u
	if _erg.has("haufen"):
		haufen = _erg.haufen
		stuecke = _erg.stuecke
	_seit = 0
	var schnell := 0.0
	for q in v:
		schnell = maxf(schnell, q.length_squared())
	_still = _still + 1 if schnell < RUHE * RUHE else 0
	_takt = 4 if schnell < 0.04 and sog.is_empty() else 2
	if _still > 45:
		schlaeft = true
	# gesammelte Stoesse auf lose Koerper
	for k: Variant in _stoesse:
		if is_instance_valid(k) and _stoesse[k][2] > 0.0005:
			var rb := k as RigidBody3D
			var j: Vector3 = _stoesse[k][0]
			j = j.limit_length(rb.mass * 6.0)
			rb.apply_impulse(j, _stoesse[k][1] / _stoesse[k][2] - rb.global_position)
	_stoesse.clear()
	# Gegenstoss auf die Figur
	var f := level.player
	if is_instance_valid(f):
		var j := Vector3.ZERO
		for q: Vector3 in _erg.gegen:
			j += q
		if j.length() > 0.01:
			f._impulse(j.limit_length(M_STOSS))


const M_STOSS := 60.0              ## Ns je Takt, Grenze fuer die Figur


## Beruehrt die Figur Wasser? Nummer des Stuecks, -1: nein
func an_figur() -> int:
	for i: int in _erg.get("kontakt", []):
		if i >= 0 and i < haufen.size():
			return haufen[i]
	return -1


## Gezeichnete Lage eines Teilchens
func ort(i: int) -> Vector3:
	return alt[i].lerp(p[i], anteil()) if alt.size() == p.size() else p[i]


## Glaettung: 0 alte, 1 neue Lage
func anteil() -> float:
	return clampf((_seit + Engine.get_physics_interpolation_fraction()) / _takt, 0.0, 1.0)

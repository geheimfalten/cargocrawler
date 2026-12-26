class_name CutTool
extends RefCounted
## Schnittformen und Schnitthilfe. Frei zieht der Spieler den Strahl selbst; Schwert, Rechteck und Kreis zeichnet er vor,
## beim Loslassen faehrt der Arm sie ab. Der Strahl reicht dabei immer bis zur eingestellten Tiefe hinter die Zeichenebene und
## schneidet alles, was bis dahin liegt, egal wie viele Teile es sind. Treiben sie auseinander, behaelt jedes seine eigene Linie.
## Faellt unterwegs schon ein Stueck ab, faehrt der Arm trotzdem bis zum Ende: die Form liegt oft ueber mehreren Teilen.

enum { FREE, SWORD, RECT, CIRCLE }
const NAMES := ["Frei", "Schwert", "Rechteck", "Kreis"]
const STEP := 0.025           ## m pro Tick: ruhige Hand
const SLASH := 0.07           ## m pro Tick: Schwerthieb, langsam genug, dass man den Strahl fahren sieht
const REACH := 2.9            ## so weit kommt der Strahl von der Schulter aus
const DEEP := 3.5             ## weiter wird die Dicke nicht gemessen. Muss ueber der groessten Schnitttiefe liegen (Ausruestung.schneidtiefe)

var p: Player
var cutter: Cutter
var scanner: Scanner
var danger := ""              ## liegt hinter der Flaeche, vom Scanner gezeigt
var mode := FREE
var drawing := false
var running := false
var preview: Array = []       ## [Weltpunkt, geht durch]
var need := 0.0               ## noetige Tiefe an der dicksten Stelle (0 = nichts getroffen)
var too_far := false
var leer := 0.0               ## Anteil der Form, der nichts trifft
var note := ""                ## Meldung fuer die Anzeige, wird dort abgeholt
var done := 0.0               ## Fortschritt 0..1

var _o := Vector3.ZERO        ## Sehstrahl beim Druecken
var _d := Vector3.ZERO
var _has := false             ## Zeichenebene gefunden
var _on: Loot                 ## treibender Koerper, an dem die Form haengt (null: Welt, auch bei allem Festgeschraubten)
var _treibt := false
var _v0 := Vector3.ZERO       ## Loot.versatz beim Ansetzen
var _f := Transform3D.IDENTITY   ## Zeichenebene, bezogen auf _on
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _angle := 0.0
var _spent := false
# Die Bahn steht beim Loslassen fest, in Weltkoordinaten dieses Augenblicks. Wohin ein Teil seitdem getrieben ist, weiss der Cutter
var _von := PackedVector3Array() ## Ausgangspunkt des Strahls: bei Rechteck und Kreis immer derselbe
var _ebene := PackedVector3Array() ## Punkte auf der Zeichenebene
var _flaeche := PackedVector3Array() ## was der Strahl dort zuerst trifft, dahin zeigt die Pfote
var _ende := PackedVector3Array() ## so weit reicht er
var _wer: Array = []          ## getroffener Koerper oder null
var _kamera := Vector3.ZERO
var _such := 0.6              ## so weit hinter der Zeichenebene wird noch Flaeche gesucht
var _nah: Array[Wall] = []    ## Waende rund um die Form
var _rahmen: Array[Wall] = [] ## Waende, die durch muessen, damit das Stueck frei ist
var _rand_need := PackedFloat32Array([0, 0, 0, 0]) ## Tiefe dafuer, enger abgetastet als die Vorschau: jedes Mal ein Viertel der Punkte
var _runde := 0
var _path := PackedVector2Array()
var _k := 0
var _tick := 0


func pick(m: int) -> void:
	if running:
		return
	cancel()
	mode = m


## Auch mitten in der Fahrt. Was bis dahin geschnitten ist, bleibt geschnitten.
func cancel() -> void:
	if running:
		_end(true)
		return
	_spent = drawing
	drawing = false
	_has = false
	preview = []
	need = 0.0


## Ein Tick. o, view: Kamera; down: Schneidtaste; roll: Q und E drehen das Rechteck.
func step(dt: float, down: bool, roll: float, o: Vector3, view: Basis) -> void:
	_tick += 1
	_kamera = o
	if running:
		_run()
		return
	if not down:
		_spent = false
	if mode == FREE:
		if _tick % 4 == 0:
			_probe_free(o, -view.z)
		return
	if down and not drawing and not _spent:
		drawing = true
		_has = false
		_angle = 0.0
		_o = o
		_d = -view.z
	if not drawing:
		return
	p.brake = true
	if not _has or mode == SWORD:
		_find(o, view)
	if _has:
		if _treibt and not is_instance_valid(_on):
			cancel()
			return
		_angle += roll * 1.5 * dt
		_b = _flat(o, -view.z, _b)
		if mode != SWORD and not _treibt and _tick % 6 == 0:
			_anlegen(o, view)
		if not down:
			_look(true)
		elif _tick % 12 == 0:
			_umgebung(_base() * _f, _eye(), outline())
		elif _tick % 3 == 0:
			_look(false)
	if not down:
		_release()


func _find(o: Vector3, view: Basis) -> void:
	var h := _ray(o - view.z * _ab(o, -view.z), -view.z, 7.0)
	if h.is_empty():
		return
	if _has and o.distance_to(h.position) > o.distance_to(_base() * _f.origin) - 0.15:
		return # das Schwert nimmt sich, was unterwegs am naechsten liegt
	var n := _zu_mir(h.normal, view)
	if mode == SWORD or n.dot(view.z) < 0.5:
		n = view.z
	var up := view.y - n * view.y.dot(n)
	up = up.normalized() if up.length() > 0.1 else view.x.cross(n).normalized()
	_on = h.collider as Loot
	if _on and _on.freeze:
		_on = null
	_treibt = _on != null
	_v0 = _on.versatz if _treibt else Vector3.ZERO
	_f = _base().affine_inverse() * Transform3D(Basis(up.cross(n), up, n), h.position)
	_has = true
	_nah.clear()
	_rahmen.clear()
	_such = 0.6 if n != view.z or mode == SWORD else 1.8
	_a = _flat(_o, _d, Vector2.ZERO, false)
	_b = _a
	if mode != SWORD and not _treibt:
		_anlegen(o, view)


## Die Form liegt auf der Flaeche, die sie zum groessten Teil bedeckt. Der eine Punkt, an dem man ansetzt, taugt dafuer nicht:
## an einem Griff oder Scharnier stuende sie schraeg im Raum, und der Strahl ginge neben der Wand ins Leere.
func _anlegen(o: Vector3, view: Basis) -> void:
	var von := Vector2(_d.dot(view.x), _d.dot(view.y)) / maxf(-_d.dot(view.z), 0.2)
	var weit := von.length()
	var mitte := von * 0.5
	var halb := (von * 0.5).abs().max(Vector2(0.12, 0.12))
	if mode == CIRCLE:
		mitte = von
		halb = Vector2.ONE * maxf(weit, 0.12)
	var lagen := [] # [Normale, vorderster Punkt, Stimmen]
	var alt := _f.basis.z
	var fuer := 0
	var alle := 0
	for i in 5:
		for k in 5:
			var q := mitte + halb * Vector2(i - 2, k - 2) * 0.5
			var hin := (view.x * q.x + view.y * q.y - view.z).normalized()
			var h := _ray(o + hin * _ab(o, hin), hin, 5.0)
			if h.is_empty():
				continue
			alle += 1
			var n := _zu_mir(h.normal, view)
			var at: Vector3 = h.position
			if n.dot(alt) > 0.97 and absf(alt.dot(at - _f.origin)) < 0.25:
				fuer += 1
			var neu := true
			for l: Array in lagen:
				var ab := n.dot(at - l[1])
				if n.dot(l[0]) > 0.97 and absf(ab) < 0.25:
					l[2] += 1
					neu = false
					if ab > 0.0:
						l[1] = at
					break
			if neu:
				lagen.push_back([n, at, 1])
	var best := []
	for l: Array in lagen:
		if best.is_empty() or l[2] > best[2]:
			best = l
	if best.is_empty() or best[2] * 3 < alle or best[2] * 10 <= fuer * 14:
		return # keine Flaeche ueberwiegt (rund, zerklueftet), oder sie liegt schon gut
	var nn: Vector3 = best[0]
	if nn.dot(view.z) < 0.35:
		return
	var up := view.y - nn * view.y.dot(nn)
	up = up.normalized() if up.length() > 0.1 else view.x.cross(nn).normalized()
	_f = Transform3D(Basis(up.cross(nn), up, nn), best[1])
	_such = 0.6
	_nah.clear()
	_a = _flat(_o, _d, _a, false)
	_b = _flat(o, -view.z, _a)


func _base() -> Transform3D:
	return _on.global_transform * Transform3D(Basis.IDENTITY, _v0 - _on.versatz) if is_instance_valid(_on) else Transform3D.IDENTITY


## Sehstrahl auf die Zeichenebene, hoechstens 1.6 m vom Anfang.
func _flat(o: Vector3, d: Vector3, old: Vector2, short := true) -> Vector2:
	var inv := (_base() * _f).affine_inverse()
	var a := inv * o
	var v := inv.basis * d
	if v.z > -0.05:
		return old
	var q := a - v * (a.z / v.z)
	var x := Vector2(q.x, q.y)
	return _a + (x - _a).limit_length(1.6) if short else x


## Eckpunkte der Form auf der Zeichenebene, geschlossen und mit etwas Ueberstand.
func outline() -> PackedVector2Array:
	var out := PackedVector2Array()
	match mode:
		SWORD:
			var d := (_b - _a).normalized() * 0.05
			out = PackedVector2Array([_a - d, _b + d])
		RECT:
			var q := (_b - _a).rotated(-_angle)
			var c := [_a, _a + Vector2(q.x, 0).rotated(_angle), _b, _a + Vector2(0, q.y).rotated(_angle)]
			var m: Vector2 = (c[0] + c[1]) * 0.5
			out = PackedVector2Array([m, c[1], c[2], c[3], c[0], m, m + ((c[1] as Vector2) - m).limit_length(0.05)])
		CIRCLE:
			var r := _a.distance_to(_b)
			var n := clampi(int(r * 90.0), 20, 72)
			for k in n + 2:
				out.push_back(_a + Vector2.from_angle(TAU * k / n) * r)
	return out


static func _dense(q: PackedVector2Array, gap: float) -> PackedVector2Array:
	var out := PackedVector2Array([q[0]])
	for k in q.size() - 1:
		var n := maxi(1, ceili(q[k].distance_to(q[k + 1]) / gap))
		for i in n:
			out.push_back(q[k].lerp(q[k + 1], (i + 1.0) / n))
	return out


## Jede Form schneidet genau das, was sie im Bild ueberdeckt: alle Strahlen kommen von der Kamera. Von der Pfote aus laege der
## Schnitt neben der Zeichnung, und zwar umso weiter, je naeher und schraeger man steht.
func _eye() -> Vector3:
	return _kamera


## So weit vor der Kamera steht der Marder. Was dazwischen schwebt, soll weder das Ziel verdecken noch geschnitten werden.
func _ab(o: Vector3, d: Vector3) -> float:
	return maxf(0.4, (p.limbs[1].shoulder() - o).dot(d) - 0.4)


## Flaechen zeigen immer zum Betrachter, auch wenn er von hinten auf eine Wand schaut.
static func _zu_mir(n: Vector3, view: Basis) -> Vector3:
	return n if n.dot(view.z) >= 0.0 else -n


## Hier beginnt der Strahl auf seiner Linie von der Kamera zum Ziel: vor dem Marder.
func _start(eye: Vector3, at: Vector3) -> Vector3:
	var vor := maxf(p.limbs[1].shoulder().distance_to(at) - 0.25, 0.4)
	return at + (eye - at).limit_length(vor)


## Weg je Meter Tiefe: schraeg zur Zeichenebene ist er laenger als die Tiefe. Ganz flach gilt eine Grenze.
func _schraeg(x: Transform3D, eye: Vector3, at: Vector3) -> float:
	return minf(eye.distance_to(at) / maxf(x.basis.z.dot(eye - at), 0.01), 4.0)


## Wie weit vom Auge aus endet das Letzte, was der Strahl bis weit schneidet? Hintereinander liegende Teile zaehlen alle.
func _reicht(eye: Vector3, d: Vector3, h: Dictionary, weit: float) -> float:
	var bis := 0.0
	var ohne: Array[RID] = []
	for k in 3:
		var dick := thick(h, d, _nah)
		if dick >= DEEP:
			return INF
		bis = maxf(bis, eye.distance_to(h.position) + maxf(dick, _tief(eye, d, h)))
		if bis >= weit or _wand(h, _nah): # die Waende eines Raums sind ein Koerper, _tief kennt sie alle
			break
		ohne.push_back(h.rid)
		h = _ray(eye, d, weit, ohne)
		if h.is_empty():
			break
	return bis


## Schnitthilfe: wo trifft die Form, und reicht die Tiefe? genau: alles auf einmal, sonst verteilt es sich auf mehrere Ticks
func _look(genau := true) -> void:
	preview = []
	need = 0.0
	danger = ""
	too_far = false
	if _a.distance_to(_b) < 0.03:
		return
	var x := _base() * _f
	var auge := _eye()
	var q := outline()
	var near := false
	var sum := 0.0
	if genau:
		_umgebung(x, auge, q)
	_runde = (_runde + 1) % 4
	for k in 4:
		if genau or k == _runde:
			_rand_need[k] = _randtiefe(x, auge, q, k)
		need = maxf(need, _rand_need[k])
	for k in q.size() - 1:
		sum += q[k].distance_to(q[k + 1])
	leer = 0.0
	var punkte := _dense(q, maxf(0.05, sum / 40.0))
	for v in punkte:
		var at := x * Vector3(v.x, v.y, 0)
		var eye := _start(auge, at)
		var d := (at - eye).normalized()
		var far := at.distance_to(p.limbs[1].shoulder()) > REACH
		too_far = too_far or far
		near = near or not far
		var hin := eye.distance_to(at)
		var schraeg := _schraeg(x, eye, at)
		var h := _ray(eye, d, hin + maxf(_such, p.beam_depth * schraeg))
		if h.is_empty():
			leer += 1.0 / punkte.size()
			preview.push_back([at, true])
			continue
		var ab := maxf(hin, eye.distance_to(h.position)) # die Tiefe zaehlt ab der Flaeche, liegt sie weiter hinten als die Zeichnung
		var t := maxf((_reicht(eye, d, h, ab + p.beam_depth * schraeg) - ab) / schraeg, 0.05)
		if t > Ausruestung.schneidtiefe(): # tiefer stellt das Mausrad nicht
			t = DEEP
		need = maxf(need, t)
		if danger == "":
			danger = scanner.warn(h.position, eye + d * (ab + p.beam_depth * schraeg), h.collider)
		preview.push_back([h.position + h.normal * 0.004, t <= p.beam_depth and not (far and mode == SWORD)])
	if mode == SWORD: # Enden duerfen ins Leere gehen
		too_far = not near


## Waende rund um die Form, und welche davon durch muessen: die getroffenen und was am Rand an ihnen haengt, etwa die Laibung
## einer Tuer. Sonst hiesse es "geht durch", und das Stueck hinge doch noch am Rahmen fest.
func _umgebung(x: Transform3D, eye: Vector3, q: PackedVector2Array) -> void:
	var mitte := x * Vector3((_a.x + _b.x) * 0.5, (_a.y + _b.y) * 0.5, 0)
	if _nah.is_empty():
		for w: Wall in cutter.level.walls:
			var l := w.inv * mitte
			if not w.away and w.rects.any(func(r: Rect2) -> bool: return l.distance_to(Vector3(clampf(l.x, r.position.x, r.end.x), clampf(l.y, r.position.y, r.end.y), 0)) < 2.6):
				_nah.push_back(w)
	_rahmen.clear()
	if mode == SWORD or _nah.is_empty() or _a.distance_to(_b) < 0.03:
		return
	var ring := _ring(q)
	for v in _dense(ring + PackedVector2Array([ring[0]]), 0.15):
		var at := x * Vector3(v.x, v.y, 0)
		var von := _start(eye, at)
		var h := _ray(von, (at - von).normalized(), von.distance_to(at) + _such)
		var w := _wand(h, _nah)
		if w and not _rahmen.has(w):
			_rahmen.push_back(w)
	var inv := x.affine_inverse()
	var e := inv * eye
	for w: Wall in _rahmen.duplicate():
		var n := w.xf.basis.z
		var da := w.inv * mitte
		for k: Array in w.kante():
			if absf(k[0].x - da.x) > 2.0 or absf(k[0].y - da.y) > 2.0:
				continue
			var ort := w.xf * Vector3(k[0].x, k[0].y, 0)
			var l := inv * ort
			if e.z - l.z < 0.05:
				continue
			var auf := e.lerp(l, e.z / (e.z - l.z))
			if not Geometry2D.is_point_in_polygon(Vector2(auf.x, auf.y), ring):
				continue
			for o in _nah:
				if o == w or o.hull != w.hull or _rahmen.has(o) or absf((o.inv * ort).z) > 0.1:
					continue
				for weg: Vector3 in [n * 0.04, -n * 0.04, w.xf.basis * Vector3(k[1].x, k[1].y, 0) * 0.04]:
					if o.stoff(ort + weg) >= 0:
						_rahmen.push_back(o)
						break


## Die Form ohne den Ueberstand am Ende
func _ring(q: PackedVector2Array) -> PackedVector2Array:
	return q.slice(1, q.size() - 2) if mode == RECT else q.slice(0, q.size() - 2)


## Tiefe an den Raendern, jeder vierte Punkt ab k
func _randtiefe(x: Transform3D, auge: Vector3, q: PackedVector2Array, k: int) -> float:
	if _rahmen.size() < 2:
		return 0.0
	var ring := _ring(q)
	var punkte := _dense(ring + PackedVector2Array([ring[0]]), 0.04)
	var tief := 0.0
	for i in range(k, punkte.size(), 4):
		var at := x * Vector3(punkte[i].x, punkte[i].y, 0)
		var eye := _start(auge, at)
		var d := (at - eye).normalized()
		var h := _ray(eye, d, eye.distance_to(at) + _such)
		if not h.is_empty():
			var t := (_tief(eye, d, h) + eye.distance_to(h.position) - maxf(eye.distance_to(at), eye.distance_to(h.position))) / _schraeg(x, eye, at)
			tief = maxf(tief, t if t <= Ausruestung.schneidtiefe() else DEEP)
	return tief


## So tief hinter der getroffenen Flaeche endet die letzte Wand, die durch muss.
func _tief(eye: Vector3, d: Vector3, h: Dictionary) -> float:
	var t := 0.0
	for w in _rahmen:
		t = maxf(t, w.durch(eye, d) - eye.distance_to(h.position))
	return t


## Welche Wand hat der Strahl getroffen? Alle Waende eines Raums teilen sich einen Koerper, der sagt also noch nichts.
static func _wand(h: Dictionary, unter: Array[Wall]) -> Wall:
	if h.is_empty() or not h.collider is StaticBody3D or (h.collider as Node).has_meta("was"):
		return null
	for w in unter: # nach der Lage, nicht nach dem Koerper: liegen zwei Waende buendig, meldet der Strahl manchmal die hintere
		if absf((h.normal as Vector3).dot(w.xf.basis.z)) < 0.9:
			continue
		var l := w.inv * (h.position as Vector3)
		var x := Vector2(l.x, l.y)
		if (absf(l.z) < 0.03 or absf(l.z + 0.2) < 0.03) and w.rects.any(func(r: Rect2) -> bool: return r.grow(0.02).has_point(x)) and not w.holes.any(func(q: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(x, q)):
			return w
	return null


func _probe_free(o: Vector3, d: Vector3) -> void:
	need = 0.0
	danger = ""
	if p.cutting or scanner.mode != Scanner.OFF:
		var h := _ray(o + d * 0.4, d, 6.0)
		if not h.is_empty():
			need = thick(h, d)
			danger = scanner.warn(h.position, h.position + d * p.beam_depth, h.collider)


func _ray(from: Vector3, d: Vector3, far: float, ohne: Array[RID] = []) -> Dictionary:
	var ex: Array[RID] = [p.chest.get_rid(), p.pelvis.get_rid()]
	ex.append_array(ohne)
	if p.held:
		ex.push_back(p.held.get_rid())
	return Strahlform.strahl(p.get_world_3d().direct_space_state, from, from + d * far, ex)


## Dicke des getroffenen Koerpers entlang des Strahls: von hinten zurueckschauen, Fremdes ueberspringen. Bei Waenden rechnen,
## denn hinter der Wand liegt oft gleich die naechste desselben Raums.
func thick(h: Dictionary, d: Vector3, unter: Array[Wall] = cutter.level.walls) -> float:
	var w := _wand(h, unter)
	if w:
		return maxf(0.17, w.durch((h.position as Vector3) - d * 0.05, d) - 0.05)
	var ex: Array[RID] = [p.chest.get_rid(), p.pelvis.get_rid()]
	for k in 24:
		var b := Strahlform.strahl(p.get_world_3d().direct_space_state, h.position + d * DEEP, h.position, ex)
		if b.is_empty():
			return DEEP
		if b.collider == h.collider:
			return (h.position as Vector3).distance_to(b.position)
		ex.push_back(b.rid)
	return DEEP


func _release() -> void:
	var small := not _has or _a.distance_to(_b) < 0.06
	if small or too_far:
		note = "Zu weit weg: näher heran" if not _has or not small else ""
		cancel()
		_spent = false
		return
	if need > p.beam_depth + 0.01 and need < DEEP:
		note = ("Geht nicht durch: %.1f m nötig, Mausrad stellt die Tiefe" % (ceilf(need * 10.0) / 10.0)).replace(".", ",")
	elif mode != SWORD and leer > 0.85: # Luecken zwischen den Teilen sind erlaubt
		note = "Die Form trifft fast nichts: anders ansetzen"
	if mode == SWORD: # schnell, aber ungenau
		_b = _a + (_b - _a).rotated(randfn(0.0, 0.025)) * randf_range(1.0, 1.06)
	_path = _dense(outline(), SLASH if mode == SWORD else STEP)
	var x := _base() * _f
	var auge := _eye()
	_von.clear()
	_ebene.clear()
	_flaeche.clear()
	_ende.clear()
	_wer.clear()
	for v in _path:
		var at := x * Vector3(v.x, v.y, 0)
		if mode == SWORD and at.distance_to(p.limbs[1].shoulder()) > REACH: # im Laufen bleibt der Anfang zurueck: laenger als der Arm reicht wird der Hieb nie
			continue
		var von := _start(auge, at)
		var d := (at - von).normalized()
		var tief := p.beam_depth * _schraeg(x, von, at)
		var h := _ray(von, d, von.distance_to(at) + maxf(_such, tief))
		var ende := von + d * (maxf(von.distance_to(at), von.distance_to(h.position) if not h.is_empty() else 0.0) + tief)
		_von.push_back(von)
		_ebene.push_back(at)
		_ende.push_back(ende)
		_flaeche.push_back(h.position if not h.is_empty() else at)
		_wer.push_back(h.get("collider"))
	if _ebene.is_empty():
		note = "Zu weit weg: näher heran"
		cancel()
		_spent = false
		return
	cutter.mitlaufen(auge)
	_k = -14 # der Arm geht erst in Stellung
	drawing = false
	running = true


func _run() -> void:
	if p.tension < 0.4:
		_end(true)
		return
	var i := maxi(_k, 0)
	var x := _wohin(_wer[i])
	if (x * _ebene[i]).distance_to(p.limbs[1].shoulder()) > REACH + 0.6 and mode != SWORD: # dieses Teil ist davongetrieben, die anderen nicht
		x = _wohin(null)
		if (x * _ebene[i]).distance_to(p.limbs[1].shoulder()) > REACH + 0.6:
			_end(true)
			return
	p.cutting = true
	p.brake = true
	p.aim_point = x * _flaeche[i]
	p.aim_lock = false
	if _k >= 0:
		var von := x * _von[i]
		var nach := x * _ende[i]
		var h := _ray(von, (nach - von).normalized(), von.distance_to(nach))
		p.beam_ziel = nach
		cutter.beam(_von[i], _ende[i], _k > 0, p.held, 1.0 / Engine.physics_ticks_per_second)
		if h.is_empty():
			cutter.seam.lift()
		else:
			cutter.seam.trace(h.position, h.normal, h.collider)
			var r := _ray(nach, (von - nach).normalized(), von.distance_to(nach)) # wo er hinten wieder austritt, glueht es auch
			if not r.is_empty() and r.collider == h.collider and (r.position as Vector3).distance_to(h.position) > 0.02:
				cutter.seam.trace(r.position, r.normal, r.collider, 1)
			if _k % 3 == 0:
				Fx.sparks(h.position, h.normal)
	_k += 1
	done = clampf(float(_k) / _ebene.size(), 0.0, 1.0)
	if _k >= _ebene.size():
		_end(false)


## So hat sich ein Teil seit dem Loslassen bewegt. Wo nichts getroffen wurde, gilt der Koerper, auf dem gezeichnet wurde.
func _wohin(n: Variant) -> Transform3D:
	if is_instance_valid(n):
		return cutter.mitlauf(n)
	return cutter.mitlauf(_on) if is_instance_valid(_on) else cutter.bezug()


func _end(broken: bool) -> void:
	running = false
	cutter.mitlauf_ende()
	p.beam_ziel = Vector3.INF
	_spent = true
	_has = false
	preview = []
	need = 0.0
	done = 0.0
	p.cutting = false
	p.brake = false
	cutter.seam.lift()
	if broken:
		note = "Schnitt abgebrochen"

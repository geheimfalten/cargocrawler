class_name CutTool
extends RefCounted
## Schnittformen und Schnitthilfe. Frei zieht der Spieler den Strahl selbst; Schwert, Rechteck und Kreis zeichnet er vor,
## beim Loslassen faehrt der Arm sie ab.
## Eine Regel fuer alles: Der Strahl ist so lang wie eingestellt, egal was im Weg ist, und schneidet alles, was er beruehrt.
## Die Form liegt im Bild. Jeder ihrer Punkte ist ein Strahl entlang der Sicht: er beginnt am Marder und endet nach der
## Strahllaenge. Zusammen ergeben sie den Schnittkoerper, und den bekommt der Cutter am Ende der Fahrt in einem Stueck.

enum { FREE, SWORD, RECT, CIRCLE }
const NAMES := ["Frei", "Schwert", "Rechteck", "Kreis"]
const STEP := 0.025           ## m pro Tick: ruhige Hand
const SLASH := 0.07           ## m pro Tick: Schwerthieb, langsam genug, dass man den Strahl fahren sieht
const LANG := 1.6             ## laenger wird keine Form, im Stand wie im Laufen
const DEEP := 3.5             ## weiter wird die Dicke nicht gemessen. Muss ueber der groessten Strahllaenge liegen (Ausruestung.schneidtiefe)

var p: Player
var cutter: Cutter
var scanner: Scanner
var danger := ""              ## liegt hinter der Flaeche, vom Scanner gezeigt
var mode := FREE
var drawing := false
var running := false
var preview: Array = []       ## [Weltpunkt, geht durch]
var need := 0.0               ## noetige Strahllaenge an der dicksten Stelle (0 = nichts getroffen)
var too_far := false          ## der Strahl beruehrt nirgends etwas
var note := ""                ## Meldung fuer die Anzeige, wird dort abgeholt
var done := 0.0               ## Fortschritt 0..1

var _kamera := Vector3.ZERO
var _has := false             ## Zeichenebene steht
var _on: Loot                 ## treibender Koerper, an dem die Form haengt (null: Welt, auch bei allem Festgeschraubten)
var _treibt := false
var _v0 := Vector3.ZERO       ## Loot.versatz beim Ansetzen
var _f := Transform3D.IDENTITY   ## Zeichenebene quer zum Blick, bezogen auf _on
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _angle := 0.0
var _spent := false
var _nah: Array[Wall] = []    ## Waende rund um die Form, nur um ihre Dicke zu messen
var _path := PackedVector2Array()
# Die Bahn steht beim Loslassen fest, in Weltkoordinaten dieses Augenblicks. Wohin ein Teil seitdem getrieben ist, weiss der Cutter
var _koerper := {}            ## siehe _schnittkoerper()
var _von := PackedVector3Array()
var _ende := PackedVector3Array()
var _flaeche := PackedVector3Array() ## was der Strahl dort zuerst beruehrt, dahin zeigt die Pfote
var _wer: Array = []          ## der Koerper dort oder null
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
		_angle = 0.0
		_find(o, view)
	if not drawing:
		return
	p.brake = true
	if _treibt and not is_instance_valid(_on):
		cancel()
		return
	_angle += roll * 1.5 * dt
	_b = _flat(o, -view.z, _b)
	if not down:
		_look()
		_release()
	elif _tick % 3 == 0:
		_look()


## Die Zeichenebene steht quer zum Blick, am Teil unter dem Fadenkreuz. Ist dort nichts, am Ende des Strahls.
func _find(o: Vector3, view: Basis) -> void:
	var d := -view.z
	var ab := maxf(0.4, (p.limbs[1].shoulder() - o).dot(d)) # was zwischen Kamera und Marder schwebt, verdeckt nichts
	var weit := 0.64 * p.bau.g_arm + p.beam_depth
	var h := _ray(o + d * ab, d, weit)
	_on = h.get("collider") as Loot
	if _on and _on.freeze:
		_on = null
	_treibt = _on != null
	_anker(h.get("collider"))
	_v0 = _on.versatz if _treibt else Vector3.ZERO
	var at: Vector3 = h.position if not h.is_empty() else o + d * (ab + weit)
	_f = _base().affine_inverse() * Transform3D(view.orthonormalized(), at)
	_has = true
	_a = Vector2.ZERO
	_b = _a
	_nah.clear()
	for w: Wall in cutter.level.walls:
		var l := w.inv * at
		if not w.away and w.rects.any(func(r: Rect2) -> bool: return l.distance_to(Vector3(clampf(l.x, r.position.x, r.end.x), clampf(l.y, r.position.y, r.end.y), 0)) < 4.5):
			_nah.push_back(w)


## Im Orbit haengt die Form auch an einem fahrenden Rumpf (orbit/werkzeug.gd).
func _anker(_ziel: Object) -> void:
	pass


func _base() -> Transform3D:
	return _on.global_transform * Transform3D(Basis.IDENTITY, _v0 - _on.versatz) if is_instance_valid(_on) else Transform3D.IDENTITY


## Sehstrahl auf die Zeichenebene, hoechstens LANG vom Anfang.
func _flat(o: Vector3, d: Vector3, old: Vector2) -> Vector2:
	var inv := (_base() * _f).affine_inverse()
	var a := inv * o
	var v := inv.basis * d
	if v.z > -0.05 or a.z < 0.05:
		return old
	var q := a - v * (a.z / v.z)
	return _a + (Vector2(q.x, q.y) - _a).limit_length(LANG)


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
			var n := clampi(int(r * 90.0), 20, 48)
			for k in n + 2:
				out.push_back(_a + Vector2.from_angle(TAU * k / n) * r)
	return out


## Die geschlossene Form ohne den Ueberstand am Ende
func _ring() -> PackedVector2Array:
	var q := outline()
	return q.slice(1, 5) if mode == RECT else q.slice(0, q.size() - 2)


static func _dense(q: PackedVector2Array, gap: float) -> PackedVector2Array:
	var out := PackedVector2Array([q[0]])
	for k in q.size() - 1:
		var n := maxi(1, ceili(q[k].distance_to(q[k + 1]) / gap))
		for i in n:
			out.push_back(q[k].lerp(q[k + 1], (i + 1.0) / n))
	return out


## Der Schnittkoerper: alle Strahlen durch die Form. In Koordinaten der Zeichenebene (z zum Betrachter) ist das eine Pyramide mit
## der Spitze im Auge, abgeschnitten bei z0 (Marder) und z1 (Ende des Strahls). Vorschau, Fahrt und Schnitt rechnen alle hiermit.
func _schnittkoerper() -> Dictionary:
	var x := _base() * _f
	var inv := x.affine_inverse()
	var auge := inv * _kamera
	if auge.z < 0.2: # die Ebene ist hinter die Kamera geraten
		return {}
	var s := p.limbs[1].shoulder()
	var mitte := x * Vector3((_a.x + _b.x) * 0.5, (_a.y + _b.y) * 0.5, 0)
	var arm := p.reach_to(s, (mitte - s).normalized())
	var z := (inv * s).z
	# Der Koerper beginnt an der Schulter, nicht an der Duese: Steht der Marder schraeg vor einer Flaeche, liegt ein Teil der Form
	# naeher als sein gestreckter Arm. Dort finge der Strahl sonst erst dahinter an und liesse den Kreis offen.
	return {"form": x, "auge": auge, "z0": minf(z - 0.05, auge.z - 0.15), "z1": minf(z, auge.z - 0.15) - arm - p.beam_depth, "duese": minf(z, auge.z - 0.15) - arm}


## Punkt v der Form in der Tiefe z, Welt
static func _punkt(k: Dictionary, v: Vector2, z: float) -> Vector3:
	var e: Vector3 = k.auge
	return (k.form as Transform3D) * (e + (Vector3(v.x, v.y, 0) - e) * ((e.z - z) / e.z))


## Schnitthilfe: was beruehrt die Form zuerst, und kommt der Strahl dort hinten wieder heraus?
func _look() -> void:
	preview = []
	need = 0.0
	danger = ""
	too_far = true
	var k := _schnittkoerper()
	if k.is_empty() or _a.distance_to(_b) < 0.03:
		return
	var q := outline()
	var getroffen := {}
	var leer := [] # [Nummer in der Vorschau, Strahlende, Richtung]
	var sum := 0.0
	for i in q.size() - 1:
		sum += q[i].distance_to(q[i + 1])
	for v in _dense(q, maxf(0.05, sum / 40.0)):
		var von := _punkt(k, v, k.z0)
		var ende := _punkt(k, v, k.z1)
		var d := (ende - von).normalized()
		var h := _ray(von, d, von.distance_to(ende))
		if h.is_empty():
			leer.push_back([preview.size(), ende, d])
			preview.push_back([_punkt(k, v, maxf(0.0, k.z1)), true])
			continue
		too_far = false
		getroffen[h.collider] = true
		var dick := thick(h, d, _nah)
		var raus: Vector3 = (k.form as Transform3D).affine_inverse() * ((h.position as Vector3) + d * dick)
		need = maxf(need, DEEP if dick >= DEEP else maxf((k.duese as float) - raus.z, 0.1))
		if danger == "":
			danger = scanner.warn(h.position, ende, h.collider)
		preview.push_back([h.position + h.normal * 0.004, dick < DEEP and raus.z > k.z1])
	# Liegt dasselbe Teil dort knapp hinter dem Strahlende, bliebe die Form offen: gestrichelt zeigen und die Laenge nennen
	for l: Array in leer if getroffen.size() else []:
		var h := _ray(l[1], l[2], DEEP - p.beam_depth)
		if h.is_empty() or not getroffen.has(h.collider):
			continue
		var raus: Vector3 = (k.form as Transform3D).affine_inverse() * ((h.position as Vector3) + (l[2] as Vector3) * thick(h, l[2], _nah))
		need = maxf(need, minf((k.duese as float) - raus.z, DEEP))
		preview[l[0]] = [h.position + h.normal * 0.004, false]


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
			var s := p.limbs[1].shoulder()
			var dick := thick(h, d)
			need = DEEP if dick >= DEEP else maxf(s.distance_to(h.position) - p.reach_to(s, ((h.position as Vector3) - s).normalized()) + dick, 0.1)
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
	_koerper = _schnittkoerper()
	if _koerper.is_empty() or _a.distance_to(_b) < 0.06:
		cancel()
		_spent = false
		return
	if too_far:
		note = "Der Strahl berührt nichts: näher heran oder länger stellen"
	elif need > p.beam_depth + 0.01 and need < DEEP:
		note = ("Geht nicht durch: Strahl von %.1f m nötig" % (ceilf(need * 10.0) / 10.0)).replace(".", ",")
	if mode == SWORD: # schnell, aber ungenau
		_b = _a + (_b - _a).rotated(randfn(0.0, 0.025)) * randf_range(1.0, 1.06)
	_path = _dense(outline(), SLASH if mode == SWORD else STEP)
	_von.clear()
	_ende.clear()
	_flaeche.clear()
	_wer.clear()
	for v in _path:
		var von := _punkt(_koerper, v, _koerper.z0)
		var ende := _punkt(_koerper, v, _koerper.z1)
		var h := _ray(von, (ende - von).normalized(), von.distance_to(ende))
		_von.push_back(von)
		_ende.push_back(ende)
		_flaeche.push_back(h.position if not h.is_empty() else ende)
		_wer.push_back(h.get("collider"))
	cutter.mitlaufen(_kamera)
	if mode != SWORD:
		cutter.waende_vormerken(_koerper, _ring())
	_k = -14 # der Arm geht erst in Stellung
	drawing = false
	running = true


## Der Strahl faehrt die Linie ab. Kabel, Halterungen und Raumwaende trennt er dabei, alle anderen Teile am Ende in einem Stueck.
func _run() -> void:
	var i := maxi(_k, 0)
	var x := _wohin(_wer[i])
	if p.tension < 0.4 or (x * _ende[i]).distance_to(p.limbs[1].shoulder()) > p.beam_depth + 3.0:
		_end(true)
		return
	p.cutting = true
	p.brake = true
	p.aim_point = x * _flaeche[i]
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
	done = clampf(float(_k) / _path.size(), 0.0, 1.0)
	if _k >= _path.size():
		_end(false)


## So hat sich ein Teil seit dem Loslassen bewegt. Wo nichts getroffen wurde, gilt der Koerper, auf dem gezeichnet wurde.
func _wohin(n: Variant) -> Transform3D:
	if is_instance_valid(n):
		return cutter.mitlauf(n)
	return cutter.mitlauf(_on) if is_instance_valid(_on) else cutter.bezug()


func _end(broken: bool) -> void:
	if not broken and mode != SWORD: # geschlossene Form: der Ueberstand am Ende gehoert nur zur Fahrt
		cutter.schneiden(_koerper, _ring(), true, p.held)
	elif _k > 1: # offene Linie, beim Abbruch so weit, wie der Arm gekommen ist
		cutter.schneiden(_koerper, _path.slice(0, _k), false, p.held)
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

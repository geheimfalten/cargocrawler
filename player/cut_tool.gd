class_name CutTool
extends RefCounted
## Schnittformen und Schnitthilfe. Frei zieht der Spieler den Strahl selbst; Schwert, Rechteck und Kreis zeichnet er vor,
## beim Loslassen faehrt der Arm sie ab.
## Frei und Schwert: Der Strahl ist so lang wie eingestellt, egal was im Weg ist, und schneidet alles, was er beruehrt.
## Rechteck und Kreis: Der Schnitt beginnt dort, wo die Linie liegt, und geht von da so tief wie eingestellt. Wie weit der Marder
## weg steht, ist gleich, solange die Linie in Reichweite ist (REICHT). Auch hier wird alles geschnitten, was in der Tiefe liegt.
## Ein Rechteck oder Kreis liegt auf der Flaeche unter dem Fadenkreuz und schneidet senkrecht zu ihr, egal von wo man schaut.
## Das Schwert liegt im Bild, jeder Punkt ist ein Strahl entlang der Sicht, ebenso eine Form, die in der Luft beginnt. Zusammen ergeben sie den Schnittkoerper, und den
## bekommt der Cutter am Ende der Fahrt in einem Stueck.

enum { FREE, SWORD, RECT, CIRCLE, LADUNG, MINE, BLASTER, KABEL, NETZ, SCHLEIM } ## ab LADUNG: player/sprengzeug.gd, ein Versuch
const NAMES := ["Frei", "Schwert", "Rechteck", "Kreis", "Ladung", "Mine", "Blaster", "Kabel", "Netz", "Schleim"]
const STEP := 0.025           ## m pro Tick: ruhige Hand
const SLASH := 0.07           ## m pro Tick: Schwerthieb, langsam genug, dass man den Strahl fahren sieht
const LANG := 1.6             ## laenger wird keine Form, im Stand wie im Laufen
const REICHT := 2.0           ## so weit vor der Schulter darf ein Rechteck oder Kreis liegen
const FERN := 30.0            ## m: so weit vor der Flaeche liegt die Spitze eines geraden Schnittkoerpers, er ist damit praktisch ein Rohr
const DEEP := 3.5             ## weiter wird die Dicke nicht gemessen. Muss ueber der groessten Strahllaenge liegen (Ausruestung.schneidtiefe)

var p: Player
var cutter: Cutter
var scanner: Scanner
var danger := ""              ## liegt hinter der Flaeche, vom Scanner gezeigt
var mode := FREE
var drawing := false
var running := false
var preview: Array = []       ## [Weltpunkt, geht durch]
var need := 0.0               ## noetige Tiefe oder Strahllaenge an der dicksten Stelle (0 = nichts getroffen)
var too_far := false          ## die Form beruehrt nirgends etwas
var note := ""                ## Meldung fuer die Anzeige, wird dort abgeholt
var done := 0.0               ## Fortschritt 0..1

var zuletzt := FREE           ## womit zuletzt geschnitten wurde, fuer world/pruefstand.gd
var spreng: Node3D            ## Ladungen, Minen und Blaster
var schiesser: Node3D         ## Kabelschiesser
var fang: Fischernetz         ## Schleppnetz
var schleim: Schleimdose
var _kamera := Vector3.ZERO
var _has := false             ## Zeichenebene steht
var _on: Loot                 ## treibender Koerper, an dem die Form haengt (null: Welt, auch bei allem Festgeschraubten)
var _ziel: Object             ## was beim Ansetzen unter dem Fadenkreuz lag, null: Luft
var _grenze := 0.0            ## treibt die Bahn weiter weg als das, bricht die Fahrt ab
var _treibt := false
var _v0 := Vector3.ZERO       ## Loot.versatz beim Ansetzen
var _gerade := false          ## die Zeichenebene liegt auf der Flaeche, geschnitten wird senkrecht dazu
var _f := Transform3D.IDENTITY   ## Zeichenebene quer zum Blick oder auf der Flaeche, bezogen auf _on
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


## Name fuer die Leiste unten, bei Sprengzeug mit dem Vorrat
func schild(k: int) -> String:
	if k == NETZ:
		return fang.schild() if fang else "Netz"
	if k == SCHLEIM:
		return NAMES[k]
	if k == KABEL:
		return "Kabel %d m" % roundi(load("res://player/kabelschiesser.gd").vorrat())
	return NAMES[k] if k < LADUNG else "%s %d" % [NAMES[k], load("res://player/sprengzeug.gd").vorrat(k)]


## Rechteck und Kreis rechnen ab der gezeichneten Linie, Frei und Schwert ab dem Marder.
func ab_linie() -> bool:
	return mode == RECT or mode == CIRCLE


## Ein Tick. o, view: Kamera; down: Schneidtaste; roll: Q und E drehen das Rechteck.
func step(dt: float, down: bool, roll: float, o: Vector3, view: Basis) -> void:
	_tick += 1
	_kamera = o
	if spreng == null:
		spreng = load("res://player/sprengzeug.gd").new()
		spreng.tool = self
		cutter.level.add_child(spreng)
		schiesser = load("res://player/kabelschiesser.gd").new()
		schiesser.tool = self
		cutter.level.add_child(schiesser)
		fang = Fischernetz.new()
		fang.tool = self
		cutter.level.add_child(fang)
		schleim = Schleimdose.new()
		schleim.tool = self
		cutter.level.add_child(schleim)
	if running:
		_run()
		return
	if mode == SCHLEIM:
		schleim.step(dt, down, o, -view.z)
		return
	if mode == NETZ:
		fang.step(dt, down, o, -view.z)
		return
	if mode == KABEL:
		schiesser.step(dt, down, o, -view.z)
		return
	if mode >= LADUNG:
		spreng.step(dt, down, o, -view.z)
		return
	if not down:
		_spent = false
	if mode == FREE:
		if p.cutting:
			zuletzt = FREE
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


## Die Zeichenebene liegt bei Rechteck und Kreis auf der Flaeche unter dem Fadenkreuz, sonst quer zum Blick. Ist dort nichts, am Ende der Reichweite.
func _find(o: Vector3, view: Basis) -> void:
	var d := -view.z
	var ab := maxf(0.4, (p.limbs[1].shoulder() - o).dot(d)) # was zwischen Kamera und Marder schwebt, verdeckt nichts
	var weit := REICHT if ab_linie() else 0.64 * p.bau.g_arm + p.beam_depth
	var h := _ray(o + d * ab, d, weit)
	_on = h.get("collider") as Loot
	if _on and _on.freeze:
		_on = null
	_treibt = _on != null
	_ziel = h.get("collider")
	_anker(_ziel)
	_v0 = _on.versatz if _treibt else Vector3.ZERO
	var at: Vector3 = h.position if not h.is_empty() else o + d * (ab + weit)
	var quer := view.orthonormalized()
	_gerade = false
	if ab_linie() and h.size():
		var q := _flaeche_dort(h, o + d * ab, view)
		var n: Vector3 = q[0]
		if n.dot(-d) > 0.15: # ganz flach gesehen laesst sich auf der Flaeche nicht zeichnen
			_gerade = true
			at = o + d * (((q[1] as Vector3) - o).dot(n) / d.dot(n))
			var rechts := view.y.cross(n)
			if rechts.length() < 0.3: # Blick laengs ueber Boden oder Decke
				rechts = view.x - n * view.x.dot(n)
			rechts = rechts.normalized()
			quer = Basis(rechts, n.cross(rechts), n)
	_f = _base().affine_inverse() * Transform3D(quer, at)
	_has = true
	_a = Vector2.ZERO
	_b = _a
	_nah.clear()
	for w: Wall in cutter.level.walls:
		var l := w.inv * at
		if not w.away and w.rects.any(func(r: Rect2) -> bool: return l.distance_to(Vector3(clampf(l.x, r.position.x, r.end.x), clampf(l.y, r.position.y, r.end.y), 0)) < 4.5):
			_nah.push_back(w)


## Wohin zeigt die Flaeche unter dem Fadenkreuz? Liegt es auf einer Schraube oder einer Fase, zaehlt die Flaeche ringsum:
## die Richtung, die von neun Stellen die meisten teilen, bei Gleichstand die Mitte. Liefert [Normale, Punkt darauf].
func _flaeche_dort(h: Dictionary, von: Vector3, view: Basis) -> Array:
	var d := -view.z
	var orte := [[h.normal, h.position]]
	for k in 8:
		var w := Vector2.from_angle(TAU * k / 8.0) * 0.07
		var q := _ray(von + view.x * w.x + view.y * w.y, d, von.distance_to(h.position) + 0.4)
		if q.size() and q.collider == h.collider:
			orte.push_back([q.normal, q.position])
	var best: Array = orte[0]
	var meiste := 0
	for a: Array in orte:
		var n := 0
		for b: Array in orte:
			n += int((a[0] as Vector3).dot(b[0]) > 0.98)
		if n > meiste:
			meiste = n
			best = a
	var normale := (best[0] as Vector3).normalized()
	return [normale if normale.dot(d) <= 0.0 else -normale, best[1]]


## Im Orbit haengt die Form auch an einem fahrenden Rumpf (orbit/werkzeug.gd).
func _anker(_was: Object) -> void:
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
## der Spitze im Auge, abgeschnitten bei z0 (vorn) und z1 (hinten). Die eingestellte Tiefe zaehlt ab duese. Vorschau, Fahrt und Schnitt rechnen alle hiermit.
func _schnittkoerper() -> Dictionary:
	var x := _base() * _f
	var inv := x.affine_inverse()
	var auge := inv * _kamera
	if auge.z < (0.05 if _gerade else 0.2): # die Ebene ist hinter die Kamera geraten
		return {}
	var s := p.limbs[1].shoulder()
	if ab_linie():
		return _ab_linie({"form": x, "auge": Vector3(0, 0, FERN) if _gerade else auge}, (inv * s).z)
	var mitte := x * Vector3((_a.x + _b.x) * 0.5, (_a.y + _b.y) * 0.5, 0)
	var arm := p.reach_to(s, (mitte - s).normalized())
	var z := (inv * s).z
	# Der Koerper beginnt an der Schulter, nicht an der Duese: Steht der Marder schraeg vor einer Flaeche, liegt ein Teil der Form
	# naeher als sein gestreckter Arm. Dort finge der Strahl sonst erst dahinter an und liesse den Kreis offen.
	return {"form": x, "auge": auge, "z0": minf(z - 0.05, auge.z - 0.15), "z1": minf(z, auge.z - 0.15) - arm - p.beam_depth, "duese": minf(z, auge.z - 0.15) - arm}


## Rechteck und Kreis: vorn liegt der Schnitt knapp vor der naechsten Stelle, an der die Linie im Bild etwas beruehrt, hinten so
## tief wie eingestellt hinter ihrer fernsten Stelle auf dem Teil, an dem gezeichnet wird. So reicht er auch auf einer schraegen
## Flaeche ringsum tief genug. Was die Linie weiter hinten streift, etwa die Wand hinter einer Kiste, zieht ihn nicht laenger.
func _ab_linie(k: Dictionary, schulter: float) -> Dictionary:
	var ring := _ring()
	var kasten := Rect2(ring[0], Vector2.ZERO)
	var umfang := 0.0
	var gross := 0.0
	for i in ring.size():
		kasten = kasten.expand(ring[i])
		umfang += ring[i].distance_to(ring[(i + 1) % ring.size()])
		gross = maxf(gross, ring[i].distance_to(_a))
	var orte := []
	if umfang > 0.05:
		var zu := ring.duplicate()
		zu.push_back(ring[0])
		var dicht := _dense(zu, umfang / 48.0)
		for i in 12:
			orte.push_back([dicht[i * (dicht.size() - 1) / 12], true])
		# auch innen: ragt dort etwas vor, ein Handrad etwa, muss es ganz im Schnittkoerper liegen, sonst haelt es das Stueck fest
		orte.push_back([kasten.get_center(), false])
		for i in 4:
			orte.push_back([kasten.get_center().lerp(ring[i * ring.size() / 4], 0.5), false])
	var schraeg := gross * 2.5 + 0.1 # steiler als knapp 70 Grad ist es nicht mehr dieselbe Flaeche
	var von := minf(schulter + 0.25, (k.auge as Vector3).z - 0.15)
	var bis := minf(schulter - REICHT, -schraeg)
	if _gerade: # quer zur Flaeche gemessen. Bei flachem Blick ist der Marder ihr nah, gemessen wird trotzdem von etwas weiter vorn
		von = clampf(schulter + 0.1, 0.3, 0.6)
		bis = -schraeg
	var ziel: Object = _ziel if is_instance_valid(_ziel) else null
	var vorn := 0.0
	var da := false
	var auf := PackedFloat32Array() # Tiefen der Linie auf dem Teil
	for q: Array in orte:
		var a := _punkt(k, q[0], von)
		var b := _punkt(k, q[0], bis)
		var h := _ray(a, (b - a).normalized(), a.distance_to(b))
		if h.is_empty():
			continue
		var z := ((k.form as Transform3D).affine_inverse() * (h.position as Vector3)).z
		var eigen: bool = ziel == null or h.collider == ziel
		if not q[1] and not eigen: # schwebt frei in der Form, die Linie beruehrt es nicht
			continue
		vorn = maxf(vorn, z) if da else z
		da = true
		if q[1] and eigen:
			auf.push_back(z)
	var um := 0.0 if ziel else vorn # in der Luft angesetzt: dann zaehlt das Naechste, das die Linie beruehrt
	var tief := INF
	for z in auf:
		if absf(z - um) < schraeg:
			tief = minf(tief, z)
	if tief == INF:
		tief = um
	k["z0"] = minf(vorn + 0.1, (k.auge as Vector3).z - 0.15)
	k["duese"] = minf(tief, k.z0 - 0.05)
	k["z1"] = k.duese - p.beam_depth
	return k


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
		note = "In Reichweite ist dort nichts: näher heran" if ab_linie() else "Der Strahl berührt nichts: näher heran oder länger stellen"
	elif need > p.beam_depth + 0.01 and need < DEEP:
		note = ("Geht nicht durch: %s von %.1f m nötig" % ["Tiefe" if ab_linie() else "Strahl", ceilf(need * 10.0) / 10.0]).replace(".", ",")
	if mode == SWORD: # schnell, aber ungenau
		_b = _a + (_b - _a).rotated(randfn(0.0, 0.025)) * randf_range(1.0, 1.06)
	_path = _dense(outline(), SLASH if mode == SWORD else STEP)
	_von.clear()
	_ende.clear()
	_flaeche.clear()
	_wer.clear()
	_grenze = p.beam_depth + 3.0
	for v in _path:
		var von := _punkt(_koerper, v, _koerper.z0)
		var ende := _punkt(_koerper, v, _koerper.z1)
		var h := _ray(von, (ende - von).normalized(), von.distance_to(ende))
		_von.push_back(von)
		_ende.push_back(ende)
		_grenze = maxf(_grenze, ende.distance_to(p.limbs[1].shoulder()) + 1.5)
		_flaeche.push_back(h.position if not h.is_empty() else ende)
		_wer.push_back(h.get("collider"))
	cutter.mitlaufen((_koerper.form as Transform3D) * (_koerper.auge as Vector3))
	if mode != SWORD:
		cutter.waende_vormerken(_koerper, _ring())
	_k = -14 # der Arm geht erst in Stellung
	drawing = false
	running = true


## Der Strahl faehrt die Linie ab. Kabel, Halterungen und Raumwaende trennt er dabei, alle anderen Teile am Ende in einem Stueck.
func _run() -> void:
	var i := maxi(_k, 0)
	var x := _wohin(_wer[i])
	if p.tension < 0.4 or (x * _ende[i]).distance_to(p.limbs[1].shoulder()) > _grenze:
		_end(true)
		return
	p.cutting = true
	p.brake = true
	p.aim_point = x * _flaeche[i]
	if _k >= 0:
		var von := x * _von[i]
		var nach := x * _ende[i]
		var h := _ray(von, (nach - von).normalized(), von.distance_to(nach))
		# ein gerader Schnitt laeuft nicht in Richtung Pfote, der sichtbare Strahl endet dann knapp hinter der Linie
		p.beam_ziel = p.aim_point + (nach - von).normalized() * 0.03 if _gerade and not h.is_empty() else nach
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
	zuletzt = mode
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

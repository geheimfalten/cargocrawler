class_name Wall
extends RefCounted
## Eine schneidbare Wand. Schlitze sind 2D-Flaechen auf der Wand; schliesst sich einer zum Ring, faellt der Kern heraus.
## Damit ist jede Kurve in jedem Winkel moeglich, auch quer ueber Platten, Spanten und Tuerrahmen.

const KERF := 0.007

var cell := ""
var hull := false
var raum := ""                              ## bei Aussenwaenden: der Raum davor ("" = draussen)
var frame := Transform3D.IDENTITY     ## x rechts, y hoch, z in den Raum
var body: StaticBody3D
var mi: MeshInstance3D
var shapes: Array[CollisionShape3D] = []
var rects: Array[Rect2] = []
var blobs: Array[PackedVector2Array] = []   ## Schlitze, Loecher und Tueroeffnungen
var holes: Array[PackedVector2Array] = []   ## was wirklich fehlt
var kerne: Array = []                       ## [Umriss, Versatz pro Meter Tiefe] der Loecher, nicht am Wandrand gestutzt: schraeg geschnitten, schraeg offen
var last := Vector2.INF
var last_tick := -9
var bahn := PackedVector2Array()             ## freier Zug: Weg auf dieser Wand
var ring := false                           ## in diesem Zug hat sich ein Schlitz geschlossen
var quelle := Vector3.ZERO                  ## von hier kam der Strahl zuletzt
static var auge := Vector3.INF              ## Fluchtpunkt der laufenden Form. Sonst gilt der Anfang des Strahls
var queue: Array = []                       ## herausgetrennte Umrisse, die noch gerechnet werden
var task := -1
var out := {}
var ready := false
var side := 1.0
var xf := Transform3D.IDENTITY             ## Lage der Wand in der Welt (Schiffe bewegen sich)
var inv := Transform3D.IDENTITY
var ship: Object                            ## gehoert zu diesem Schiff
var away := false                           ## Schiff in Fahrt: hier wird nicht geschnitten
var relief: Array = []                      ## [Rechteck, Hoehe]: aufgesetzte Felder, Wellblech
var offen: Array[PackedVector2Array] = []   ## vom Rest der Wand getrennt, haengt nur noch an der Nachbarwand
var pruefen := false                        ## nachsehen, ob am Rand etwas abgetrennt ist
var los := false                            ## ganz aus dem Verbund geloest (Schacht einer Luke)
var am_rand := false                        ## ein Schnitt hat den Rand erreicht
var nachsehen := -1                         ## in diesem Tick den Rand pruefen
var _umriss: Array[PackedVector2Array] = []
var _kante: Array = []
var _netz := {}                             ## Dreiecke der Wand nach dem letzten Loch, spart das Zuruecklesen von der Grafikkarte
var _netz_von: Mesh                         ## zu diesem Netz gehoeren sie
var _flaeche := {}                          ## Tiefe -> verbliebene Flaeche, gilt bis zum naechsten Loch


static func area2(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	return s * 0.5


## Weltlage merken, nach dem Bau und wenn ein Schiff gehalten hat.
func place() -> void:
	xf = (body.global_transform if body.is_inside_tree() else body.transform) * frame
	inv = xf.affine_inverse()


## Hoehe der sichtbaren Oberflaeche ueber der Wandebene.
func height(p: Vector2) -> float:
	var z := 0.0
	for q: Array in relief:
		if (q[0] as Rect2).has_point(p):
			z = q[1]
	return z


## Strahl a-b. Liefert den Durchstosspunkt auf der Wand oder INF. Durch ist er, wenn er hinten herauskommt oder an der
## Stirnseite: eine Tuerlaibung ist nur 40 cm tief, flache Strahlen verlassen sie an der Hinterkante.
func hit(a: Vector3, b: Vector3) -> Vector2:
	if away:
		return Vector2.INF
	var p := inv * a
	var q := inv * b
	var hi := maxf(p.z, q.z)
	var lo := minf(p.z, q.z)
	if hi < 0.0 or lo >= 0.0:
		return Vector2.INF
	if lo > -0.16:
		var ende := p if p.z < q.z else q
		for r in rects:
			if r.has_point(Vector2(ende.x, ende.y)):
				return Vector2.INF
	var t := p.z / (p.z - q.z)
	var x := p.lerp(q, t)
	for r in rects:
		if r.grow(0.3).has_point(Vector2(x.x, x.y)):
			quelle = auge if auge != Vector3.INF else a
			side = signf(p.z + 0.08)
			return Vector2(x.x, x.y)
	return Vector2.INF


## Abstand zum Rand der Wandflaeche, negativ ausserhalb, und der naechste Punkt ein Stueck jenseits des Rands.
func _rand(p: Vector2) -> Array:
	var tief := -INF
	var aus := p
	for r in rects:
		var d := [p.x - r.position.x, r.end.x - p.x, p.y - r.position.y, r.end.y - p.y]
		var k := 0
		for i in 4:
			if d[i] < d[k]:
				k = i
		if d[k] > tief:
			tief = d[k]
			var weg: float = d[k] + 0.08
			aus = p + [Vector2(-weg, 0), Vector2(weg, 0), Vector2(0, -weg), Vector2(0, weg)][k]
	return [tief, aus]


## Wo der verlaengerte Strahl die Wandebene trifft, auch neben der Wand oder zu weit weg
func _ebene(a: Vector3, b: Vector3) -> Vector2:
	var p := inv * a
	var q := inv * b
	if absf(p.z - q.z) < 1e-4:
		return Vector2.INF
	var t := p.z / (p.z - q.z)
	if t < 0.0 or t > 4.0:
		return Vector2.INF
	var x := p.lerp(q, t)
	return Vector2(x.x, x.y)


## Vom Punkt p auf der Wand zum Strahl daneben: der Punkt ein Stueck jenseits des Rands, den er dabei ueberquert. INF, wenn
## er die Wand nicht ueber den Rand verlaesst, sondern nur nicht tief genug reicht.
func _hinaus(p: Vector2, a: Vector3, b: Vector3) -> Vector2:
	var r := _rand(p)
	var x := _ebene(a, b)
	if x == Vector2.INF or (_rand(x)[0] as float) >= 0.0:
		return r[1] if r[0] < 0.03 else Vector2.INF
	var d := (x - p).normalized()
	for k in 16:
		var q := p + d * 0.02 * k
		if (_rand(q)[0] as float) < 0.0:
			return q + d * 0.08
	return Vector2.INF


## Der Strahl kommt von einer Nachbarwand herueber: der Schlitz beginnt schon am Rand. a, b: Strahl im letzten Tick
func rein(h: Vector2, a: Vector3, b: Vector3) -> void:
	last = h
	var x := _hinaus(h, a, b)
	if x != Vector2.INF:
		last = x
		draw(h)
		last = h
		am_rand = true


## Der Strahl wandert auf eine Nachbarwand: Schlitz bis ueber den Rand ziehen.
func raus(a: Vector3, b: Vector3) -> void:
	var x := _hinaus(last, a, b)
	if x != Vector2.INF:
		draw(x)
		am_rand = true


## Der Strahl schwenkt der Laenge nach durch die Wand, etwa an einer Tuerlaibung, auf die man von vorn schaut. Er kommt nie
## auf der Rueckseite heraus, trennt sie aber: der Schlitz liegt dort, wo die ueberstrichene Flaeche die Wandmitte schneidet.
func quer(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3) -> bool:
	if away:
		return false
	var q := [inv * a0, inv * b0, inv * b1, inv * a1]
	var tief := false
	var flach := true
	for k: int in [0, 3]:
		var d: Vector3 = (q[1] if k == 0 else q[2]) - q[k]
		flach = flach and absf(d.z) < d.length() * 0.35
	if not flach:
		return false
	var s := []
	for k in 4:
		var u: Vector3 = q[k] + Vector3(0, 0, 0.08)
		var v: Vector3 = q[(k + 1) % 4] + Vector3(0, 0, 0.08)
		if (u.z < 0.0) != (v.z < 0.0):
			var x := u.lerp(v, u.z / (u.z - v.z))
			s.push_back(Vector2(x.x, x.y))
	if s.size() != 2:
		return false
	var alt := last
	for r in rects:
		var c := Cutter._clip(AABB(Vector3(r.position.x - 0.08, r.position.y - 0.08, -1), Vector3(r.size.x + 0.16, r.size.y + 0.16, 2)), Vector3(s[0].x, s[0].y, 0), Vector3(s[1].x, s[1].y, 0))
		if c.is_empty():
			continue
		last = Vector2(c[0].x, c[0].y)
		draw(Vector2(c[1].x, c[1].y))
		tief = true
	last = alt
	return tief


## Weg vom Punkt a in Richtung d, bis der Strahl die Wand ganz durchquert hat, -1 wenn er sie nicht trifft.
func durch(a: Vector3, d: Vector3) -> float:
	var p := inv * a
	var v := inv.basis * d
	var weit := -1.0
	for r in rects:
		var c := Cutter._clip(AABB(Vector3(r.position.x, r.position.y, -0.17), Vector3(r.size.x, r.size.y, 0.17)), p, p + v * 6.0)
		if c.is_empty():
			continue
		var m: Vector3 = (c[0] + c[1]) * 0.5
		if holes.any(func(h: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(Vector2(m.x, m.y), h)):
			continue
		weit = maxf(weit, p.distance_to(c[1]) + (0.02 if v.z > 0.0 else 0.0)) # von hinten muss er vorn wirklich heraus
	return weit


## Punkte am aeusseren Rand der Wand, alle 3 cm: [Ort, Richtung nach aussen]
func kante() -> Array:
	if _kante.is_empty():
		for r in rects:
			for s: Array in [[r.position, Vector2(r.end.x, r.position.y), Vector2(0, -1)], [Vector2(r.position.x, r.end.y), r.end, Vector2(0, 1)], [r.position, Vector2(r.position.x, r.end.y), Vector2(-1, 0)], [Vector2(r.end.x, r.position.y), r.end, Vector2(1, 0)]]:
				var n := maxi(1, ceili((s[0] as Vector2).distance_to(s[1]) / 0.03))
				for k in n:
					var p := (s[0] as Vector2).lerp(s[1], (k + 0.5) / n)
					var aus: Vector2 = p + (s[2] as Vector2) * 0.01
					if not rects.any(func(o: Rect2) -> bool: return o.grow(0.002).has_point(aus)):
						_kante.push_back([p, s[2]])
	return _kante


## Ein herausgetrennter Umriss ohne das, was ueber die Wand hinausragt. Eine Wand mit Tuer besteht aus mehreren Rechtecken:
## ein Stueck um die Tuerecke liegt auf zweien oder dreien davon. Liefert [Flaechen, umschliesst eine Oeffnung].
func beschneiden(poly: PackedVector2Array) -> Array:
	var aus: Array[PackedVector2Array] = []
	var offnung := false
	for r in rects:
		var g := r.grow(0.002)
		for neu: PackedVector2Array in Geometry2D.intersect_polygons(poly, PackedVector2Array([g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)])):
			var k := 0
			while k < aus.size():
				var m := Geometry2D.merge_polygons(aus[k], neu)
				var voll := m.filter(func(q: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(q))
				if voll.size() == 1:
					offnung = offnung or m.size() > 1
					neu = voll[0]
					aus.remove_at(k)
					k = 0
				else:
					k += 1
			aus.push_back(neu)
	return [aus.filter(func(q: PackedVector2Array) -> bool: return absf(area2(q)) > 0.0005), offnung]


## Umriss eines Lochs, dort wo er am Wandrand endet ein Stueck darueber hinaus. Sonst wanderte bei einem schraegen Loch der
## Rand mit in die Tiefe, und hinten bliebe ein Streifen stehen.
func ueber_rand(poly: PackedVector2Array, weit: float) -> PackedVector2Array:
	var out_ := poly
	var s := signf(area2(poly))
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var n := Vector2(b.y - a.y, a.x - b.x).normalized() * s
		var m := (a + b) * 0.5 + n * 0.02
		if a.distance_to(b) < 0.005 or rects.any(func(r: Rect2) -> bool: return r.has_point(m)):
			continue
		for q: PackedVector2Array in Geometry2D.merge_polygons(out_, PackedVector2Array([a - n * 0.004, b - n * 0.004, b + n * weit, a + n * weit])):
			if not Geometry2D.is_polygon_clockwise(q) and absf(area2(q)) >= absf(area2(out_)):
				out_ = q
	return out_


## Welche Stuecke sind vom groessten Rest getrennt, haben also nur noch Kontakt zum Wandrand?
func zerfall() -> void:
	pruefen = false
	offen.clear()
	if _umriss.is_empty():
		for r in rects:
			var g := r.grow(0.05)
			var neu := PackedVector2Array([g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)])
			var k := 0
			while k < _umriss.size():
				var m := Geometry2D.merge_polygons(_umriss[k], neu).filter(func(q: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(q))
				if m.size() == 1:
					neu = m[0]
					_umriss.remove_at(k)
					k = 0
				else:
					k += 1
			_umriss.push_back(neu)
	var rest: Array[PackedVector2Array] = _umriss.duplicate()
	for b in blobs:
		var neu: Array[PackedVector2Array] = []
		for p in rest:
			for q in Geometry2D.clip_polygons(p, b):
				if not Geometry2D.is_polygon_clockwise(q):
					neu.push_back(q)
		rest = neu
	if rest.size() < 2:
		return
	rest.sort_custom(func(a: PackedVector2Array, b: PackedVector2Array) -> bool: return absf(area2(a)) > absf(area2(b)))
	for p in rest.slice(_umriss.size()):
		if absf(area2(p)) > 0.003:
			offen.push_back(p)


## Punkte, an denen ein abgetrenntes Stueck den Wandrand beruehrt: [Ort in der Welt, Richtung nach aussen]
func kontakte(p: PackedVector2Array) -> Array:
	var out_ := []
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		var n := maxi(1, ceili(a.distance_to(b) / 0.08))
		for k in n:
			var q := a.lerp(b, (k + 0.5) / n)
			var nah := Vector2.INF
			var drin := false
			for r in rects:
				if r.grow(-0.001).has_point(q):
					drin = true
					break
				var c := q.clamp(r.position, r.end)
				if c.distance_squared_to(q) < nah.distance_squared_to(q):
					nah = c
			if not drin and nah.distance_to(q) < 0.1 and nah.distance_to(q) > 0.045: # Umriss, nicht der Schnitt daneben
				var o := (q - nah).normalized()
				out_.push_back([xf * Vector3(nah.x, nah.y, 0), xf.basis * Vector3(o.x, o.y, 0)])
	return out_


## Was ist an diesem Punkt der Wand? -1 nichts, 0 feste Wand, sonst Nummer des offenen Stuecks + 1
func stoff(p: Vector3) -> int:
	var q := inv * p
	if absf(q.z) > 0.05:
		return -1
	var x := Vector2(q.x, q.y)
	var da := false
	for r in rects:
		da = da or r.grow(0.02).has_point(x)
	if not da:
		return -1
	for i in offen.size():
		if Geometry2D.is_point_in_polygon(x, offen[i]):
			return i + 1
	for h in holes:
		if Geometry2D.is_point_in_polygon(x, h):
			return -1
	return 0


## Beim freien Zug wandert die Pfote mit, deshalb trifft der Schlitz in der hinteren Wand seinen Anfang um Zentimeter nicht.
## Hat sich der Ring vorn geschlossen, wird er auch hier geschlossen.
func schliessen() -> void:
	var weg := 0.0
	var best := 0.12
	var ziel := Vector2.INF
	for i in range(bahn.size() - 2, -1, -1):
		weg += bahn[i].distance_to(bahn[i + 1])
		var ab := bahn[i].distance_to(bahn[-1])
		if weg > 0.4 and ab < best:
			best = ab
			ziel = bahn[i]
	if ziel != Vector2.INF:
		last = bahn[-1]
		draw(ziel)


## Schlitz bis zum neuen Punkt ziehen. Neue Kerne landen in queue.
func draw(to: Vector2) -> void:
	var d := to - last
	var l := d.length()
	if l < 0.012:
		return
	d /= l
	var n := Vector2(-d.y, d.x) * KERF
	var a := last - d * KERF
	var b := to + d * KERF
	last = to
	var blob := PackedVector2Array([a - n, b - n, b + n, a + n])
	var box := _box(blob)
	var keep: Array[PackedVector2Array] = []
	var cores: Array[PackedVector2Array] = []
	for o in blobs:
		if not _box(o).intersects(box):
			keep.push_back(o)
			continue
		var res := Geometry2D.merge_polygons(blob, o)
		var outer: Array[PackedVector2Array] = []
		var inner: Array[PackedVector2Array] = []
		for r in res:
			if Geometry2D.is_polygon_clockwise(r):
				inner.push_back(r)
			else:
				outer.push_back(r)
		if outer.size() == 1:
			blob = outer[0]
			box = _box(blob)
			cores.append_array(inner)
		else:
			keep.push_back(o)
	keep.push_back(blob)
	blobs = keep
	for c in cores:
		if absf(area2(c)) > 0.0025:
			c.reverse()
			ring = true
			queue.push_back(_simple(c))


static func _box(p: PackedVector2Array) -> Rect2:
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p:
		r = r.expand(q)
	return r


static func _simple(p: PackedVector2Array) -> PackedVector2Array:
	# Douglas-Peucker auf dem geschlossenen Zug, 5 mm
	var far := 0
	for i in p.size():
		if p[i].distance_squared_to(p[0]) > p[far].distance_squared_to(p[0]):
			far = i
	var a := _dp(p.slice(0, far + 1))
	var tail := p.slice(far)
	tail.push_back(p[0])
	var b := _dp(tail)
	a.remove_at(a.size() - 1)
	b.remove_at(b.size() - 1)
	a.append_array(b)
	return a


static func _dp(p: PackedVector2Array) -> PackedVector2Array:
	if p.size() < 3:
		return p
	var m := 0.0
	var k := 0
	for i in range(1, p.size() - 1):
		var d := Geometry2D.get_closest_point_to_segment(p[i], p[0], p[p.size() - 1]).distance_to(p[i])
		if d > m:
			m = d
			k = i
	if m < 0.005:
		return PackedVector2Array([p[0], p[p.size() - 1]])
	var a := _dp(p.slice(0, k + 1))
	a.remove_at(a.size() - 1)
	a.append_array(_dp(p.slice(k)))
	return a


## Verbliebene Wandflaeche als Trapeze, vorn (z = 0) oder hinten. Nur lesen, das Ergebnis wird wiederverwendet.
func area(z := 0.0) -> Array:
	if not _flaeche.has(z):
		_flaeche[z] = _fuellen(z, kerne)
	return _flaeche[z]


func _fuellen(z: float, kerne: Array) -> Array:
	var seg := []
	for r in rects:
		var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		for i in 4:
			seg.push_back([c[i], c[(i + 1) % 4]])
	if kerne.is_empty():
		return rects.map(func(r: Rect2) -> Array: return [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	for k: Array in kerne:
		var h: PackedVector2Array = k[0]
		var weg: Vector2 = k[1] * z
		for i in h.size():
			seg.push_back([h[(i + 1) % h.size()] + weg, h[i] + weg])
	return Slicer.fill(seg, 0.0005)


## Schraeger Durchstoss: Versatz der Hinterseite pro Meter Tiefe, gesehen vom Schneider auf die Mitte des Stuecks.
func slant(poly: PackedVector2Array) -> Vector2:
	var m := _box(poly).get_center()
	var d := (Vector3(m.x, m.y, 0) - inv * quelle).normalized()
	if absf(d.z) < 0.15:
		return Vector2.ZERO
	return Vector2(d.x, d.y) / d.z


## Was der Schneider zum Rechnen braucht: die gemerkten Dreiecke, beim ersten Loch das Netz selbst.
func vorlage() -> Dictionary:
	return _netz if _netz.size() and _netz_von == mi.mesh else {"raw": [mi.mesh.surface_get_arrays(0)]}


## Das Loch uebernehmen, das compute gerechnet hat.
func oeffnen() -> void:
	_netz = out.parts[0]
	mi.mesh = Slicer.to_mesh(_netz)
	_netz_von = mi.mesh
	holes = out.holes
	kerne = out.kerne
	_flaeche = out.flaeche
	_huelle(out.huelle)


## Teilt das Wandnetz in das, was in der Naehe des Umrisses liegt, und den Rest, den der Schnitt nicht beruehren kann.
## Gemessen wird entlang der Schnittrichtung: dort ist auch ein schraeger Schnittkoerper ein gerades Rechteck.
func _umkreis(s: Dictionary, poly: PackedVector2Array, sl: Vector2, pace: Pace) -> Array:
	var r := _box(poly).grow(0.03 * (1.0 + sl.length()))
	var v: PackedVector3Array = Transform3D(Vector3.RIGHT, Vector3.UP, Vector3(-sl.x, -sl.y, 1.0), Vector3.ZERO) * frame.affine_inverse() * (s.v as PackedVector3Array)
	var teile := []
	for k in 2:
		teile.push_back({"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "uv2": PackedVector2Array()})
	var ab := 0
	var war := -1
	for t in range(0, v.size() + 3, 3):
		if pace and t % 192 == 0 and pace.due():
			await pace.rest()
		var nah := -1
		if t < v.size():
			var a := v[t]
			var b := v[t + 1]
			var c := v[t + 2]
			var weg := minf(a.x, minf(b.x, c.x)) > r.end.x or maxf(a.x, maxf(b.x, c.x)) < r.position.x or minf(a.y, minf(b.y, c.y)) > r.end.y or maxf(a.y, maxf(b.y, c.y)) < r.position.y
			nah = 0 if weg else 1
		if nah != war:
			if war >= 0: # am Stueck kopieren
				for key: String in teile[war]:
					teile[war][key].append_array(s[key].slice(ab, t))
			ab = t
			war = nah
	return teile


## Hintergrundrechnung: Kern aus dem Wandnetz loesen. Gerechnet wird nur im Umkreis des Schnitts, der Rest der Wand
## kommt unveraendert dazu. Auch die neue Kollision entsteht hier, damit das Bild nicht stockt.
func compute(von: Dictionary, poly: PackedVector2Array, sl: Vector2, now: float, pace: Pace = null) -> void:
	var t0 := Time.get_ticks_msec()
	var s: Dictionary = await Slicer.soup_of(von.raw, pace) if von.has("raw") else von
	var geteilt := await _umkreis(s, poly, sl, pace)
	var fern: Dictionary = geteilt[0]
	s = geteilt[1]
	var ws := []
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var at := func(p: Vector2, z: float) -> Vector3: return frame * Vector3(p.x + sl.x * z, p.y + sl.y * z, z)
		var w := Slicer.wedge(at.call(a, 0.5), at.call(a, -0.45), at.call(b, -0.45), at.call(b, 0.5))
		if w.size():
			ws.push_back(w)
	var back := frame.affine_inverse()
	var pick := func(p: Vector3, _near: Array) -> int:
		var l := back * p
		return 1 if Geometry2D.is_point_in_polygon(Vector2(l.x, l.y) - sl * l.z, poly) else 0
	var parts: Array = await Slicer.divide(s, ws, 2, pick, now, 0.00005, {}, PackedInt32Array(), 0.009, 1, pace)
	out = {"parts": parts, "poly": poly, "sl": sl}
	if (parts[1].v as PackedVector3Array).size():
		for key: String in fern:
			fern[key].append_array(parts[0][key])
		parts[0] = fern
		await Slicer.finish([parts[1]], Vector3.ONE, [true], pace) # Masse und Form braucht nur das Stueck, nicht die Wand
		_loch(poly, sl)
		if pace and pace.due():
			await pace.rest()
		out["flaeche"] = {0.0: _fuellen(0.0, out.kerne), -0.2: _fuellen(-0.2, out.kerne)}
		if pace and pace.due():
			await pace.rest()
		out["huelle"] = _mantel(out.holes, out.kerne, out.flaeche)
	out["ms"] = Time.get_ticks_msec() - t0
	ready = true


## Umrisse des neuen Lochs, samt dem Schlitz drumherum.
func _loch(poly: PackedVector2Array, sl: Vector2) -> void:
	var genau := beschneiden(poly) # Stuecke vom Rand ragen etwas ueber die Wand hinaus
	var teile: Array[PackedVector2Array] = []
	teile.assign(genau[0])
	if teile.is_empty():
		teile.push_back(poly)
	var neu: Array[PackedVector2Array] = holes.duplicate()
	for q in teile:
		var grown := Geometry2D.offset_polygon(q, KERF * 2.0)
		neu.push_back(grown[0] if grown.size() else q)
	var ganz := Geometry2D.offset_polygon(ueber_rand(poly, sl.length() * 0.2 + 0.03), KERF * 2.0)
	out["teile"] = teile
	out["ring"] = genau[1]
	out["holes"] = neu
	out["kerne"] = kerne + [[ganz[0] if ganz.size() else poly, sl]]


## Steht an diesem Punkt noch Wand?
func _steht(p: Vector2, holes: Array[PackedVector2Array]) -> bool:
	for h in holes:
		if Geometry2D.is_point_in_polygon(p, h):
			return false
	for r in rects:
		if r.grow(-0.002).has_point(p):
			return true
	return false


## Kollision nach einem Loch: Vorder- und Rueckseite plus Lochrand.
func _mantel(holes: Array[PackedVector2Array], kerne: Array, flaeche: Dictionary) -> PackedVector3Array:
	var f := PackedVector3Array()
	for d: float in [0.0, -0.2]:
		for z: Array in flaeche[d]:
			for i: int in [0, 1, 2, 0, 2, 3]:
				f.push_back(frame * Vector3(z[i].x, z[i].y, d))
	for k0: Array in kerne:
		var h: PackedVector2Array = k0[0]
		var weg: Vector2 = k0[1] * -0.2
		var aussen := 1.0 if area2(h) > 0.0 else -1.0
		for i in h.size():
			var e0 := h[i]
			var e1 := h[(i + 1) % h.size()]
			var n := maxi(1, ceili(e0.distance_to(e1) / 0.06))
			var quer := Vector2(e1.y - e0.y, e0.x - e1.x).normalized() * aussen * 0.004
			for k in n:
				var a := e0.lerp(e1, float(k) / n)
				var b := e0.lerp(e1, (k + 1.0) / n)
				var m := (a + b) * 0.5 + quer
				if not _steht(m, holes) and not (weg != Vector2.ZERO and not rects.any(func(r: Rect2) -> bool: return r.has_point(m)) and rects.any(func(r: Rect2) -> bool: return r.has_point(m + weg))): # die Kante liegt im Nachbarloch oder am Wandrand: dort ist nichts mehr
					continue
				var a2 := a + weg
				var b2 := b + weg
				for q: Vector3 in [Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(b2.x, b2.y, -0.2), Vector3(a.x, a.y, 0), Vector3(b2.x, b2.y, -0.2), Vector3(a2.x, a2.y, -0.2)]:
					f.push_back(frame * q)
	return f


## Nachdem holes und kerne von aussen gesetzt wurden (Spielstand): Restflaeche und Kollision neu rechnen.
func rebuild() -> void:
	_flaeche = {0.0: _fuellen(0.0, kerne), -0.2: _fuellen(-0.2, kerne)}
	_huelle(_mantel(holes, kerne, _flaeche))


func _huelle(f: PackedVector3Array) -> void:
	for c in shapes:
		c.queue_free()
	shapes.clear()
	if f.is_empty():
		return
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(f)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)
	shapes.push_back(cs)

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
var last := Vector2.INF
var last_tick := -9
var dir := Vector3.ZERO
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


## Strahl a-b. Liefert den Durchstosspunkt auf der Wand oder INF.
func hit(a: Vector3, b: Vector3) -> Vector2:
	if away:
		return Vector2.INF
	var p := inv * a
	var q := inv * b
	var hi := maxf(p.z, q.z)
	var lo := minf(p.z, q.z)
	if hi < 0.0 or lo > -0.16:
		return Vector2.INF
	var t := p.z / (p.z - q.z)
	var x := p.lerp(q, t)
	for r in rects:
		if r.grow(0.3).has_point(Vector2(x.x, x.y)):
			dir = dir.lerp((q - p).normalized(), 0.2) if last_tick >= 0 and dir != Vector3.ZERO else (q - p).normalized()
			side = signf(p.z + 0.08)
			return Vector2(x.x, x.y)
	return Vector2.INF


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


## Verbliebene Wandflaeche als Trapeze.
func area() -> Array:
	var seg := []
	for r in rects:
		var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		for i in 4:
			seg.push_back([c[i], c[(i + 1) % 4]])
	if holes.is_empty():
		return rects.map(func(r: Rect2) -> Array: return [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	for h in holes:
		for i in h.size():
			seg.push_back([h[(i + 1) % h.size()], h[i]])
	return Slicer.fill(seg, 0.0005)


## Schraeger Durchstoss: Versatz der Hinterseite pro Meter Tiefe.
func slant() -> Vector2:
	if absf(dir.z) < 0.25:
		return Vector2.ZERO
	return Vector2(dir.x, dir.y) / dir.z


## Hintergrundrechnung: Kern aus dem Wandnetz loesen.
func compute(raw: Array, poly: PackedVector2Array, sl: Vector2, now: float, pace: Pace = null) -> void:
	var s := await Slicer.soup_of(raw, pace)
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
	await Slicer.finish(parts, Vector3.ONE, [false, true], pace)
	out = {"parts": parts, "poly": poly, "sl": sl}
	ready = true


## Kollision nach einem Loch neu aufbauen: Vorder- und Rueckseite plus Lochrand.
func rebuild() -> void:
	var f := PackedVector3Array()
	for z: Array in area():
		for d: float in [0.0, -0.2]:
			for i: int in [0, 1, 2, 0, 2, 3]:
				f.push_back(frame * Vector3(z[i].x, z[i].y, d))
	for h in holes:
		for i in h.size():
			var a := h[i]
			var b := h[(i + 1) % h.size()]
			for q: Vector3 in [Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(b.x, b.y, -0.2), Vector3(a.x, a.y, 0), Vector3(b.x, b.y, -0.2), Vector3(a.x, a.y, -0.2)]:
				f.push_back(frame * q)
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

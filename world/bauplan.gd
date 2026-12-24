class_name Bauplan
extends RefCounted
## Bauplan eines Schiffs mit Gerippe, gelesen aus data/schiffe. Daraus entstehen das begehbare Schiff und die Risszeichnung.
## Masse: x Steuerbord, y oben, s Meter vom Heck nach vorn. In der Welt zeigt der Bug nach -Z.

const BLECH := 0.14           ## Dicke eines Huellenfelds
const MEDIEN := {"strom": ["Strom", Color("d9a92e")], "sprit": ["Treibstoff", Color("c03a30")], "wasser": ["Wasser und Luft", Color("2f7fb5")], "daten": ["Daten", Color("3f4a50")]}
const STAHL := Color("5d7480")
const TRAEGER := Color("74888f")
const ORANGE := Color("ea7a26")
const SKIN := ["b9c1bd", "aeb8b2", "c3c8c0", "9fb0a4"]

var d := {}
var mitte := 32.0             ## dieses s liegt im Weltursprung
var steg := 0.5               ## Steghoehe eines Spants
var spanten := PackedFloat32Array()
var kanten := PackedFloat32Array()   ## Teilung der Huellenfelder


static func lade(id: String) -> Bauplan:
	return aus(JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/%s.json" % id)))


static func aus(plan_: Dictionary) -> Bauplan:
	var b := Bauplan.new()
	b.d = plan_
	b.mitte = float(b.d.get("mitte", 32.0))
	b.steg = float(b.d.get("steg", 0.5))
	b.spanten = PackedFloat32Array(b.d.spanten)
	b.kanten = PackedFloat32Array(b.d.felder)
	return b


func p(x: float, y: float, s: float) -> Vector3:
	return Vector3(x, y, mitte - s)


func v(q: Array, at := 0) -> Vector3:
	return p(q[at], q[at + 1], q[at + 2])


## Quader aus sechs Zahlen: x0 y0 s0 x1 y1 s1
func box(q: Array, at := 0) -> AABB:
	var a := v(q, at)
	return AABB(a, Vector3.ZERO).expand(v(q, at + 3))


func form(s: float) -> PackedFloat32Array:
	var f: Array = d.form
	for k in f.size() - 1:
		if s <= float(f[k + 1][0]) or k == f.size() - 2:
			var t := clampf(inverse_lerp(float(f[k][0]), float(f[k + 1][0]), s), 0.0, 1.0)
			var out := PackedFloat32Array()
			for i in range(1, 5):
				out.push_back(lerpf(float(f[k][i]), float(f[k + 1][i]), t))
			return out
	return PackedFloat32Array()


## Achteck im Rumpfquerschnitt, um t nach innen versetzt. Feld i liegt zwischen Ecke i und i + 1:
## 0 Fase oben Steuerbord, 1 Dach, 2 Fase Backbord, 3 Bordwand Backbord, 4 Fase unten, 5 Boden, 6 Fase unten Steuerbord, 7 Bordwand Steuerbord
func ring(s: float, t: float) -> PackedVector2Array:
	var f := form(s)
	var w := f[0] - t
	var h := f[1] - t
	var c := f[2] - t * 0.586
	var y := f[3]
	return PackedVector2Array([Vector2(w, y + h - c), Vector2(w - c, y + h), Vector2(-w + c, y + h), Vector2(-w, y + h - c), Vector2(-w, y - h + c), Vector2(-w + c, y - h), Vector2(w - c, y - h), Vector2(w, y - h + c)])


## Innenkante der Spanten.
func innen(s: float) -> float:
	return BLECH + 0.02 + steg + 0.1


## Geschlossener Koerper aus zwei Vierecken (gleiche Reihenfolge).
static func hexa(k: MeshKit, a: PackedVector3Array, b: PackedVector3Array) -> void:
	var m := Vector3.ZERO
	for i in 4:
		m += (a[i] + b[i]) / 8.0
	for q: Array in [[a[0], a[1], a[2], a[3]], [b[0], b[1], b[2], b[3]], [a[0], a[1], b[1], b[0]], [a[1], a[2], b[2], b[1]], [a[2], a[3], b[3], b[2]], [a[3], a[0], b[0], b[3]]]:
		var n := ((q[2] - q[0]) as Vector3).cross(q[3] - q[1]).normalized()
		if n.dot((q[0] + q[2]) * 0.5 - m) < 0.0:
			n = -n
		k.quad(k.vert(q[0], n), k.vert(q[1], n), k.vert(q[2], n), k.vert(q[3], n))


## Viertel eines Spants, Mitte bei c. teil 0: oben nach Steuerbord, 1: Steuerbord nach unten, 2: unten nach Backbord, 3: Backbord nach oben
func spant(s: float, teil: int, c: Vector3, luecke := 0.0) -> MeshKit:
	var k := MeshKit.new()
	k.mat(STAHL, 0.55, 0.45)
	var pts := func(t: float) -> PackedVector2Array:
		var r := ring(s, t)
		var y := form(s)[3]
		var u := y - luecke # am Ladetor endet der Spant vor der Oeffnung
		var o := y + luecke
		return [PackedVector2Array([Vector2(0, r[1].y), r[1], r[0], Vector2(r[0].x, y)]), PackedVector2Array([Vector2(r[0].x, y), r[7], r[6], Vector2(0, r[6].y)]), PackedVector2Array([Vector2(0, r[5].y), r[5], r[4], Vector2(r[4].x, u)]), PackedVector2Array([Vector2(r[3].x, o), r[3], r[2], Vector2(0, r[2].y)])][teil]
	for lay: Array in [[BLECH + 0.02, BLECH + 0.02 + steg, 0.06], [BLECH + steg, BLECH + 0.12 + steg, 0.21], [BLECH + 0.01, BLECH + 0.07, 0.17]]:
		var o: PackedVector2Array = pts.call(lay[0])
		var i: PackedVector2Array = pts.call(lay[1])
		for e in o.size() - 1:
			var a := PackedVector3Array()
			var b := PackedVector3Array()
			for q: Vector2 in [o[e], o[e + 1], i[e + 1], i[e]]:
				a.push_back(p(q.x, q.y, s - lay[2]) - c)
				b.push_back(p(q.x, q.y, s + lay[2]) - c)
			hexa(k, a, b)
	return k


## Eckpunkte eines Huellenfelds auf der Aussenhaut: [s0 v0, s0 v1, s1 v1, s1 v0]
func feld(i: int, s0: float, s1: float, v0: float, v1: float, t := 0.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	for z: Array in [[s0, v0], [s0, v1], [s1, v1], [s1, v0]]:
		var r := ring(z[0], t)
		var e := r[i].lerp(r[(i + 1) % 8], z[1])
		out.push_back(p(e.x, e.y, z[0]))
	return out


## Wie viele Felder nebeneinander: Dach, Boden und Bordwand werden geteilt.
func teilung(i: int, s: float) -> int:
	var r := ring(s, 0.0)
	return maxi(1, roundi(r[i].distance_to(r[(i + 1) % 8]) / float(d.get("feldmass", 4.6))))


## Ein Huellenfeld: Platte mit Rand, aufgesetztem Blech und Bolzen. loch: [v, s, halbe Breite, halbe Laenge] in m um die Feldmitte
func platte(ecken: PackedVector3Array, c: Vector3, col: Color, muster: int, streifen: Color = Color.TRANSPARENT) -> MeshKit:
	var k := MeshKit.new()
	var n := (ecken[1] - ecken[0]).cross(ecken[3] - ecken[0]).normalized()
	if n.dot(ecken[0] - Vector3(0, 0, ecken[0].z)) < 0.0:
		n = -n
	var m := (ecken[0] + ecken[1] + ecken[2] + ecken[3]) * 0.25
	var ein := func(f: float, h: float) -> PackedVector3Array:
		var out := PackedVector3Array()
		for i in 4:
			var u := (ecken[(i + 1) % 4] - ecken[i]).normalized()
			var w := (ecken[(i + 3) % 4] - ecken[i]).normalized()
			out.push_back(ecken[i] + (u + w) * f + n * h - c)
		return out
	k.mat(col, 0.3, 0.6)
	hexa(k, ein.call(0.012, 0.0), ein.call(0.012, -BLECH))
	k.mat(col.darkened(0.1), 0.35, 0.55)
	var gross: bool = ecken[0].distance_to(ecken[1]) > 1.3 and ecken[0].distance_to(ecken[3]) > 1.3
	if gross and muster % 3 != 2:
		hexa(k, ein.call(0.26, 0.028), ein.call(0.24, -0.01))
	if streifen.a > 0.0:
		k.mat(streifen, 0.05, 0.6)
		var a: PackedVector3Array = ein.call(0.03, 0.034)
		var b: PackedVector3Array = ein.call(0.03, -0.01)
		var q := func(z: PackedVector3Array) -> PackedVector3Array: return PackedVector3Array([z[0].lerp(z[3], 0.4), z[1].lerp(z[2], 0.4), z[1].lerp(z[2], 0.56), z[0].lerp(z[3], 0.56)])
		hexa(k, q.call(a), q.call(b))
	k.mat(Color("7b7f80"), 0.75, 0.4)
	var rand: PackedVector3Array = ein.call(0.13, 0.0)
	for i in 4:
		for t: float in ([0.0, 0.5] if gross else [0.0]):
			k.push_dir(rand[i].lerp(rand[(i + 1) % 4], t) + n * 0.004, n).cyl(0.035, 0.03, 6, 0.0).pop()
	if gross and muster % 7 == 3: # Wartungsklappe
		k.mat(Color("8a9396"), 0.4, 0.5)
		var u := (ecken[1] - ecken[0]).normalized()
		k.push_x(Transform3D(Basis(u, n, u.cross(n)), m - c)).box(Vector3(0.7, 0.09, 0.5), 0.015, Vector3(0.3, 0.02, 0.2)).pop()
	return k


## Kantiger Traeger von a nach b, Mitte bei c.
static func traeger(a: Vector3, b: Vector3, w: float, h: float, c: Vector3, col := TRAEGER) -> MeshKit:
	var k := MeshKit.new()
	var z := (b - a).normalized()
	var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	k.mat(col, 0.5, 0.5).push_x(Transform3D(Basis.looking_at(z, up), (a + b) * 0.5 - c)).box(Vector3(w, h, a.distance_to(b)), 0.012).pop()
	return k


## Rohrstueck mit Muffen an beiden Enden, Mitte bei c.
static func rohr(a: Vector3, b: Vector3, r: float, medium: String, c: Vector3, muffen := true) -> MeshKit:
	var k := MeshKit.new()
	var col: Color = MEDIEN[medium][1]
	k.mat(col, 0.15, 0.5).tube(PackedVector3Array([a - c, b - c]), r, 12)
	if muffen and a.distance_to(b) > r * 6.0:
		k.mat(col.darkened(0.35), 0.4, 0.5)
		for q: Array in [[a, b], [b, a]]:
			var z := ((q[1] - q[0]) as Vector3).normalized()
			k.tube(PackedVector3Array([q[0] - c + z * 0.01, q[0] - c + z * (r * 1.4)]), r * 1.28, 12)
	return k


## Leitungsweg in Stuecke von hoechstens max_ Metern teilen: [[von, bis], ...]
func stuecke(weg: Array, max_ := 4.0) -> Array:
	var out := []
	for k in weg.size() - 1:
		var a := v(weg[k])
		var b := v(weg[k + 1])
		var n := maxi(1, ceili(a.distance_to(b) / max_ - 0.05))
		for i in n:
			out.push_back([a.lerp(b, float(i) / n), a.lerp(b, (i + 1.0) / n)])
	return out

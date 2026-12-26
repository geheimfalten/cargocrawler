class_name MeshKit
extends RefCounted
## Baukasten fuer prozedurale Modelle. Alles landet in EINEM Mesh mit EINEM Material.
## Einheiten: Meter. +Y oben, -Z vorne. Die Dreiecksrichtung wird automatisch korrigiert.
## Vertexdaten: COLOR.rgb = Farbe, UV = (Leuchten, Kantenabrieb), UV2 = (Metall, Rauheit)

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _uv2 := PackedVector2Array()
var _i := PackedInt32Array()
var _x := Transform3D.IDENTITY:
	set(t):
		_x = t
		_nb = t.basis.inverse().transposed()
var _nb := Basis.IDENTITY      ## dreht Normalen mit, gehoert immer zu _x
var _stack: Array[Transform3D] = []
var _col := Color(0.6, 0.62, 0.64)
var _metal := 0.0
var _rough := 0.6
var _emis := 0.0


# --- Material und Transformation -------------------------------------------------

## Setzt das Material fuer alles, was danach gebaut wird.
func mat(color: Color, metal := 0.0, rough := 0.6, emission := 0.0) -> MeshKit:
	_col = color
	_metal = metal
	_rough = rough
	_emis = emission
	return self


## Merkt sich die aktuelle Transformation und wendet eine neue relativ dazu an.
func push(pos := Vector3.ZERO, rot_deg := Vector3.ZERO, scl := Vector3.ONE) -> MeshKit:
	_stack.push_back(_x)
	var b := Basis.from_euler(rot_deg * (PI / 180.0)) * Basis.from_scale(scl)
	_x = _x * Transform3D(b, pos)
	return self


func push_x(t: Transform3D) -> MeshKit:
	_stack.push_back(_x)
	_x = _x * t
	return self


## Legt die lokale +Y-Achse auf dir (z. B. um Zylinder oder Bolzen auszurichten).
func push_dir(pos: Vector3, dir: Vector3) -> MeshKit:
	return push_x(Transform3D(basis_y(dir), pos))


func pop() -> MeshKit:
	_x = _stack.pop_back()
	return self


static func basis_y(dir: Vector3) -> Basis:
	var y := dir.normalized()
	var h := Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.BACK
	var z := h.cross(y).normalized()
	return Basis(y.cross(z).normalized(), y, z)


# --- Rohgeometrie ----------------------------------------------------------------

func vert(p: Vector3, n: Vector3, edge := 0.0) -> int:
	_v.push_back(_x * p)
	_n.push_back((_nb * n).normalized())
	_c.push_back(_col)
	_uv.push_back(Vector2(_emis, edge))
	_uv2.push_back(Vector2(_metal, _rough))
	return _v.size() - 1


func tri(a: int, b: int, c: int) -> void:
	var g := (_v[b] - _v[a]).cross(_v[c] - _v[a])
	if g.length_squared() < 1e-18:
		return
	if g.dot(_n[a] + _n[b] + _n[c]) > 0.0:
		_i.append_array([a, c, b])
	else:
		_i.append_array([a, b, c])


func quad(a: int, b: int, c: int, d: int) -> void:
	tri(a, b, c)
	tri(a, c, d)


## Beliebiges Dreiecksnetz. Winkel unter smooth_deg werden glatt schattiert.
## colors ist optional (eine Farbe pro Punkt).
func raw(points: PackedVector3Array, indices: PackedInt32Array, smooth_deg := 40.0, colors := PackedColorArray()) -> MeshKit:
	var fn := PackedVector3Array()
	var around: Array[PackedInt32Array] = []
	around.resize(points.size())
	for t in range(0, indices.size(), 3):
		var a := points[indices[t]]
		var nn := (points[indices[t + 2]] - a).cross(points[indices[t + 1]] - a)
		fn.push_back(nn)
		for k in 3:
			around[indices[t + k]].push_back(t / 3)
	var lim := cos(deg_to_rad(smooth_deg))
	var keep := _col
	for t in range(0, indices.size(), 3):
		var me := fn[t / 3].normalized()
		var ids := PackedInt32Array()
		for k in 3:
			var vi := indices[t + k]
			var sum := Vector3.ZERO
			for f in around[vi]:
				if fn[f].normalized().dot(me) >= lim:
					sum += fn[f]
			if colors.size() == points.size():
				_col = colors[vi]
			ids.push_back(vert(points[vi], sum if sum.length_squared() > 0.0 else me))
		tri(ids[0], ids[1], ids[2])
	_col = keep
	return self


# --- Vorlagen --------------------------------------------------------------------
# Schrauben, Platten und Leisten kommen in einem Schiff tausendfach gleich vor. Jede Form wird einmal Punkt fuer Punkt gerechnet
# und danach als Ganzes gesetzt.

const VORLAGEN_MAX := 3000
static var _vorlagen := {}     ## Masse -> [Punkte, Normalen, (0, Kantenabrieb), Dreiecke]


## Setzt eine schon gerechnete Form. Falsch: Es gibt sie noch nicht, oder sie waere hier gespiegelt oder verzerrt.
func _setzen(key: Variant, um := Vector3.ZERO) -> bool:
	var q: Variant = _vorlagen.get(key)
	if q == null or not _gerade():
		return false
	var o := _v.size()
	_v.append_array(_x.translated_local(um) * (q[0] as PackedVector3Array))
	_n.append_array(Transform3D(_x.basis, Vector3.ZERO) * (q[1] as PackedVector3Array))
	_uv.append_array(Transform2D(0.0, Vector2(_emis, 0.0)) * (q[2] as PackedVector2Array))
	var zahl := (q[0] as PackedVector3Array).size()
	var c := PackedColorArray()
	c.resize(zahl)
	c.fill(_col)
	_c.append_array(c)
	var w := PackedVector2Array()
	w.resize(zahl)
	w.fill(Vector2(_metal, _rough))
	_uv2.append_array(w)
	var ix: PackedInt32Array = q[3]
	var at := _i.size()
	_i.resize(at + ix.size())
	for i in ix.size():
		_i[at + i] = ix[i] + o
	return true


func _gerade() -> bool:
	return _x.basis.is_conformal() and is_equal_approx(_x.basis.determinant(), 1.0)


## Liefert die leere Vorlage, in die die Form gerechnet wird, oder null: Dann baut sie der Aufrufer hier an Ort und Stelle.
func _vorlage() -> MeshKit:
	return MeshKit.new() if _gerade() and OS.get_thread_caller_id() == OS.get_main_thread_id() else null


func _ablegen(key: Variant, k: MeshKit) -> void:
	if _vorlagen.size() >= VORLAGEN_MAX:
		_vorlagen.clear()
	_vorlagen[key] = [k._v, k._n, k._uv, k._i]


# --- Grundformen -----------------------------------------------------------------

## Quader mit gefasten Kanten. Die Fasen bekommen automatisch Kantenabrieb.
func box(size: Vector3, bevel := 0.004, center := Vector3.ZERO) -> MeshKit:
	var key := Vector4(size.x, size.y, size.z, bevel)
	if _setzen(key, center):
		return self
	var k := _vorlage()
	if k == null:
		return _box(size, bevel, center)
	_ablegen(key, k._box(size, bevel, Vector3.ZERO))
	_setzen(key, center)
	return self


func _box(size: Vector3, bevel: float, center: Vector3) -> MeshKit:
	var h := size * 0.5
	var b := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.95)
	for a in 3:
		var u := (a + 1) % 3
		var w := (a + 2) % 3
		for s: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[a] = s
			var q := PackedInt32Array()
			for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var p := Vector3.ZERO
				p[a] = s * h[a]
				p[u] = k.x * (h[u] - b)
				p[w] = k.y * (h[w] - b)
				q.push_back(vert(center + p, n))
			quad(q[0], q[1], q[2], q[3])
	if b <= 0.00001:
		return self
	for a in 3:
		var u := (a + 1) % 3
		var w := (a + 2) % 3
		for su: float in [-1.0, 1.0]:
			for sw: float in [-1.0, 1.0]:
				var nu := Vector3.ZERO
				nu[u] = su
				var nw := Vector3.ZERO
				nw[w] = sw
				var pu := Vector3.ZERO
				pu[u] = su * h[u]
				pu[w] = sw * (h[w] - b)
				var pw := Vector3.ZERO
				pw[u] = su * (h[u] - b)
				pw[w] = sw * h[w]
				var l := Vector3.ZERO
				l[a] = h[a] - b
				quad(vert(center + pu - l, nu, 1.0), vert(center + pu + l, nu, 1.0), vert(center + pw + l, nw, 1.0), vert(center + pw - l, nw, 1.0))
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var s := Vector3(sx, sy, sz)
				var i := h - Vector3(b, b, b)
				tri(vert(center + Vector3(h.x, i.y, i.z) * s, Vector3(sx, 0, 0), 1.0),
					vert(center + Vector3(i.x, h.y, i.z) * s, Vector3(0, sy, 0), 1.0),
					vert(center + Vector3(i.x, i.y, h.z) * s, Vector3(0, 0, sz), 1.0))
	return self


func _strip(r0: float, y0: float, n0: Vector2, r1: float, y1: float, n1: Vector2, sides: int, edge: float, sweep: float) -> void:
	var a := PackedInt32Array()
	var b := PackedInt32Array()
	for k in sides + 1:
		var t := sweep * k / sides
		var c := cos(t)
		var s := sin(t)
		a.push_back(vert(Vector3(r0 * c, y0, r0 * s), Vector3(n0.x * c, n0.y, n0.x * s), edge))
		b.push_back(vert(Vector3(r1 * c, y1, r1 * s), Vector3(n1.x * c, n1.y, n1.x * s), edge))
	for k in sides:
		quad(a[k], a[k + 1], b[k + 1], b[k])


## Zylinder oder Kegelstumpf entlang Y, mittig. radius_top < 0 bedeutet: gleicher Radius.
func cyl(radius: float, height: float, sides := 16, bevel := 0.003, radius_top := -1.0) -> MeshKit:
	var key := PackedFloat32Array([radius, height, sides, bevel, radius_top])
	if _setzen(key):
		return self
	var k := _vorlage()
	if k == null:
		return _cyl(radius, height, sides, bevel, radius_top)
	_ablegen(key, k._cyl(radius, height, sides, bevel, radius_top))
	_setzen(key)
	return self


func _cyl(radius: float, height: float, sides: int, bevel: float, radius_top: float) -> MeshKit:
	var rt := radius if radius_top < 0.0 else radius_top
	var h := height * 0.5
	var b := minf(bevel, minf(h, maxf(minf(radius, rt), 0.0001)) * 0.9)
	var sn := Vector2(height, radius - rt).normalized()
	var dn := Vector2(0, -1)
	var up := Vector2(0, 1)
	_strip(0, -h, dn, radius - b, -h, dn, sides, 0.0, TAU)
	_strip(radius - b, -h, dn, radius, -h + b, sn, sides, 1.0, TAU)
	_strip(radius, -h + b, sn, rt, h - b, sn, sides, 0.0, TAU)
	_strip(rt, h - b, sn, rt - b, h, up, sides, 1.0, TAU)
	_strip(rt - b, h, up, 0, h, up, sides, 0.0, TAU)
	return self


## Drehkoerper um Y. profile = (Radius, Hoehe) von unten nach oben, Aussenseite zuerst.
## Fuer hohle Teile laeuft das Profil aussen hoch und innen wieder herunter.
func lathe(profile: PackedVector2Array, sides := 24, smooth_deg := 38.0, sweep_deg := 360.0) -> MeshKit:
	var key := [profile, sides, smooth_deg, sweep_deg]
	if _setzen(key):
		return self
	var k := _vorlage()
	if k == null:
		return _lathe(profile, sides, smooth_deg, sweep_deg)
	_ablegen(key, k._lathe(profile, sides, smooth_deg, sweep_deg))
	_setzen(key)
	return self


func _lathe(profile: PackedVector2Array, sides: int, smooth_deg: float, sweep_deg: float) -> MeshKit:
	var m := profile.size() - 1
	var sn: Array[Vector2] = []
	for k in m:
		var d := profile[k + 1] - profile[k]
		sn.push_back(Vector2(d.y, -d.x).normalized())
	var lim := cos(deg_to_rad(smooth_deg))
	for k in m:
		var n0 := sn[k]
		var n1 := sn[k]
		if k > 0 and sn[k - 1].dot(sn[k]) > lim:
			n0 = (sn[k - 1] + sn[k]).normalized()
		if k < m - 1 and sn[k + 1].dot(sn[k]) > lim:
			n1 = (sn[k + 1] + sn[k]).normalized()
		_strip(profile[k].x, profile[k].y, n0, profile[k + 1].x, profile[k + 1].y, n1, sides, 0.0, deg_to_rad(sweep_deg))
	return self


func sphere(radius: float, sides := 16, rings := 10, squash := Vector3.ONE) -> MeshKit:
	return ellipsoid(Vector3.ONE * radius * squash, sides, rings)


func ellipsoid(r: Vector3, sides := 16, rings := 10) -> MeshKit:
	var start := _v.size()
	for j in rings + 1:
		var f := PI * j / rings
		for k in sides + 1:
			var t := TAU * k / sides
			var d := Vector3(sin(f) * cos(t), cos(f), sin(f) * sin(t))
			vert(d * r, d / r)
	for j in rings:
		for k in sides:
			var a := start + j * (sides + 1) + k
			quad(a, a + 1, a + sides + 2, a + sides + 1)
	return self


func torus(big_r: float, small_r: float, seg := 24, sides := 8, sweep_deg := 360.0) -> MeshKit:
	var start := _v.size()
	for j in seg + 1:
		var t := deg_to_rad(sweep_deg) * j / seg
		var o := Vector3(cos(t), 0, sin(t))
		for k in sides + 1:
			var f := TAU * k / sides
			var n := o * cos(f) + Vector3.UP * sin(f)
			vert(o * big_r + n * small_r, n)
	for j in seg:
		for k in sides:
			var a := start + j * (sides + 1) + k
			quad(a, a + 1, a + sides + 2, a + sides + 1)
	return self


## Weiche Zwischenpunkte (Catmull-Rom) fuer tube().
static func smooth_points(p: PackedVector3Array, sub := 4) -> PackedVector3Array:
	var out := PackedVector3Array()
	for k in p.size() - 1:
		var a := p[maxi(k - 1, 0)]
		var d := p[mini(k + 2, p.size() - 1)]
		for s in sub:
			out.push_back(p[k].cubic_interpolate(p[k + 1], a, d, float(s) / sub))
	out.push_back(p[p.size() - 1])
	return out


## Schlauch, Kabel, Griff oder Feder entlang einer Punktfolge. radii optional: ein Radius pro Punkt.
func tube(p: PackedVector3Array, radius: float, sides := 8, caps := true, radii := PackedFloat32Array()) -> MeshKit:
	var m := p.size()
	if m < 2:
		return self
	var start := _v.size()
	var tan0 := (p[1] - p[0]).normalized()
	var side := basis_y(tan0).x
	for j in m:
		var tn := (p[mini(j + 1, m - 1)] - p[maxi(j - 1, 0)]).normalized()
		side = (side - tn * side.dot(tn)).normalized()
		var bi := tn.cross(side)
		var r := radii[j] if radii.size() == m else radius
		for k in sides + 1:
			var f := TAU * k / sides
			var n := side * cos(f) + bi * sin(f)
			vert(p[j] + n * r, n)
	for j in m - 1:
		for k in sides:
			var a := start + j * (sides + 1) + k
			quad(a, a + 1, a + sides + 2, a + sides + 1)
	if caps:
		for e in 2:
			var j := 0 if e == 0 else m - 1
			var n := -tan0 if e == 0 else (p[m - 1] - p[m - 2]).normalized()
			var ring := PackedVector3Array()
			for k in sides:
				ring.push_back(_v[start + j * (sides + 1) + k])
			var inv := _x.affine_inverse()
			var c := vert(p[j], n)
			var ids := PackedInt32Array()
			for q in ring:
				ids.push_back(vert(inv * q, n))
			for k in sides:
				tri(c, ids[k], ids[(k + 1) % sides])
	return self


## Extrudiert einen 2D-Umriss (XY) mittig entlang Z, mit Fase.
func extrude(poly: PackedVector2Array, depth: float, bevel := 0.002, smooth_deg := 30.0) -> MeshKit:
	var p := poly.duplicate()
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	var m := p.size()
	var h := depth * 0.5
	var b := minf(bevel, h * 0.95)
	var en: Array[Vector2] = []
	for k in m:
		var d := (p[(k + 1) % m] - p[k]).normalized()
		en.push_back(Vector2(d.y, -d.x))
	var inner := PackedVector2Array()
	for k in m:
		var mit := (en[(k + m - 1) % m] + en[k]).normalized()
		inner.push_back(p[k] - mit * (b / maxf(mit.dot(en[k]), 0.35)))
	var idx := Geometry2D.triangulate_polygon(inner)
	var lim := cos(deg_to_rad(smooth_deg))
	for s: float in [-1.0, 1.0]:
		var nz := Vector3(0, 0, s)
		var ids := PackedInt32Array()
		for q in inner:
			ids.push_back(vert(Vector3(q.x, q.y, s * h), nz))
		for t in range(0, idx.size(), 3):
			tri(ids[idx[t]], ids[idx[t + 1]], ids[idx[t + 2]])
	for k in m:
		var k2 := (k + 1) % m
		var pe := en[(k + m - 1) % m]
		var ne := en[k2]
		var a2 := (pe + en[k]).normalized() if pe.dot(en[k]) > lim else en[k]
		var b2 := (ne + en[k]).normalized() if ne.dot(en[k]) > lim else en[k]
		var na := Vector3(a2.x, a2.y, 0)
		var nb := Vector3(b2.x, b2.y, 0)
		var pa := Vector3(p[k].x, p[k].y, 0)
		var pb := Vector3(p[k2].x, p[k2].y, 0)
		var z := Vector3(0, 0, h - b)
		quad(vert(pa - z, na), vert(pb - z, nb), vert(pb + z, nb), vert(pa + z, na))
		if b > 0.00001:
			for s: float in [-1.0, 1.0]:
				var nz := Vector3(0, 0, s)
				var ia := Vector3(inner[k].x, inner[k].y, s * h)
				var ib := Vector3(inner[k2].x, inner[k2].y, s * h)
				quad(vert(pa + z * s, na, 1.0), vert(pb + z * s, nb, 1.0), vert(ib, nz, 1.0), vert(ia, nz, 1.0))
	return self


## Rahmen oder Lochscheibe: Aussen- und Innenumriss mit GLEICHER Punktzahl, extrudiert entlang Z.
func frame(outer: PackedVector2Array, inner: PackedVector2Array, depth: float) -> MeshKit:
	var m := outer.size()
	var z := Vector3(0, 0, depth * 0.5)
	for k in m:
		var k2 := (k + 1) % m
		var oa := Vector3(outer[k].x, outer[k].y, 0)
		var ob := Vector3(outer[k2].x, outer[k2].y, 0)
		var ia := Vector3(inner[k].x, inner[k].y, 0)
		var ib := Vector3(inner[k2].x, inner[k2].y, 0)
		for s: float in [-1.0, 1.0]:
			var nz := Vector3(0, 0, s)
			quad(vert(oa + z * s, nz), vert(ob + z * s, nz), vert(ib + z * s, nz), vert(ia + z * s, nz))
		var no := (ob - oa).cross(Vector3.BACK).normalized()
		if no.dot(oa - ia) < 0.0:
			no = -no
		quad(vert(oa - z, no, 0.5), vert(ob - z, no, 0.5), vert(ob + z, no, 0.5), vert(oa + z, no, 0.5))
		var ni := (ib - ia).cross(Vector3.BACK).normalized()
		if ni.dot(oa - ia) > 0.0:
			ni = -ni
		quad(vert(ia - z, ni), vert(ib - z, ni), vert(ib + z, ni), vert(ia + z, ni))
	return self


# --- Umrisse fuer extrude()/frame() ------------------------------------------------

static func ngon(radius: float, sides: int, start_deg := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in sides:
		p.push_back(Vector2.from_angle(TAU * k / sides + deg_to_rad(start_deg)) * radius)
	return p


static func round_rect(w: float, h: float, r: float, seg := 4) -> PackedVector2Array:
	var p := PackedVector2Array()
	var cs := [Vector2(w * 0.5 - r, h * 0.5 - r), Vector2(-w * 0.5 + r, h * 0.5 - r), Vector2(-w * 0.5 + r, -h * 0.5 + r), Vector2(w * 0.5 - r, -h * 0.5 + r)]
	for c in 4:
		for s in seg + 1:
			p.push_back(cs[c] + Vector2.from_angle(PI * 0.5 * (c + float(s) / seg)) * r)
	return p


static func gear_outline(r_out: float, r_in: float, teeth: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in teeth:
		for q: Vector2 in [Vector2(0.0, r_in), Vector2(0.28, r_in), Vector2(0.4, r_out), Vector2(0.68, r_out), Vector2(0.8, r_in)]:
			p.push_back(Vector2.from_angle(TAU * (k + q.x) / teeth) * q.y)
	return p


# --- Details ---------------------------------------------------------------------

## Sechskantschraube auf einer Flaeche.
func bolt(pos: Vector3, normal: Vector3, radius := 0.008) -> MeshKit:
	push_dir(pos + normal.normalized() * radius * 0.3, normal)
	cyl(radius * 1.35, radius * 0.25, 12, 0.0)
	push(Vector3(0, radius * 0.4, 0))
	cyl(radius, radius * 0.7, 6, radius * 0.12)
	pop()
	return pop()


const FONT := {
	"0": "3E5149453E", "1": "00427F4000", "2": "4261514946", "3": "2141454B31", "4": "1814127F10",
	"5": "2745454539", "6": "3C4A494930", "7": "0171090503", "8": "3649494936", "9": "064949291E",
	"A": "7E1111117E", "B": "7F49494936", "C": "3E41414122", "D": "7F4141221C", "E": "7F49494941",
	"F": "7F09090901", "G": "3E4149497A", "H": "7F0808087F", "I": "00417F4100", "J": "2040413F01",
	"K": "7F08142241", "L": "7F40404040", "M": "7F020C027F", "N": "7F0408107F", "O": "3E4141413E",
	"P": "7F09090906", "Q": "3E4151215E", "R": "7F09192946", "S": "4649494931", "T": "01017F0101",
	"U": "3F4040403F", "V": "1F2040201F", "W": "3F4038403F", "X": "6314081463", "Y": "0708700807",
	"Z": "6151494543", "-": "0808080808", ".": "0060600000", "/": "2010080402", "!": "00005F0000",
}


## Aufgedruckter Text. Liegt in der lokalen XY-Ebene, Blickrichtung +Z, mittig.
## Etwa 0.0005 ueber die Flaeche setzen, sonst flimmert es. Umlaute gibt es nicht.
func label(text: String, height: float) -> MeshKit:
	var px := height / 7.0
	var w := text.length() * 6 - 1
	for ci in text.length():
		var hex: String = FONT.get(text[ci].to_upper(), "")
		if hex == "":
			continue
		for cx in 5:
			var bits := hex.substr(cx * 2, 2).hex_to_int()
			var y := 0
			while y < 7:
				if bits & (1 << y):
					var y1 := y
					while y1 < 6 and bits & (1 << (y1 + 1)):
						y1 += 1
					var x0 := (ci * 6 + cx - w * 0.5) * px
					var top := (3.5 - y) * px
					var bot := (3.5 - y1 - 1) * px
					var nz := Vector3(0, 0, 1)
					quad(vert(Vector3(x0, bot, 0), nz), vert(Vector3(x0 + px, bot, 0), nz), vert(Vector3(x0 + px, top, 0), nz), vert(Vector3(x0, top, 0), nz))
					y = y1
				y += 1
	return self


## Fuegt ein anderes Modell ein.
func add_kit(o: MeshKit, xf := Transform3D.IDENTITY) -> MeshKit:
	var base := _v.size()
	var t := _x * xf
	var nb := t.basis.inverse().transposed()
	for i in o._v.size():
		_v.push_back(t * o._v[i])
		_n.push_back((nb * o._n[i]).normalized())
	_c.append_array(o._c)
	_uv.append_array(o._uv)
	_uv2.append_array(o._uv2)
	for i in o._i:
		_i.push_back(base + i)
	return self


# --- Abschluss -------------------------------------------------------------------

func tri_count() -> int:
	return _i.size() / 3


func aabb() -> AABB:
	if _v.is_empty():
		return AABB()
	var b := AABB(_v[0], Vector3.ZERO)
	for p in _v:
		b = b.expand(p)
	return b


## Verschiebt das ganze Modell so, dass sein Mittelpunkt im Ursprung liegt.
func recenter() -> MeshKit:
	var c := aabb().get_center()
	for k in _v.size():
		_v[k] -= c
	return self


## Alle Dreiecke einzeln, wie Mesh.get_faces(), aber ohne sie von der Grafikkarte zurueckzulesen.
func flaechen() -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(_i.size())
	for i in _i.size():
		out[i] = _v[_i[i]]
	return out


func commit(into: ArrayMesh = null) -> ArrayMesh:
	var m := into if into else ArrayMesh.new()
	if _v.is_empty():
		return m
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder())
	return m


## Punkte, Normalen, Farben und Dreiecke in der Ordnung von Mesh.ARRAY_*.
func felder() -> Array:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_COLOR] = _c
	a[Mesh.ARRAY_TEX_UV] = _uv
	a[Mesh.ARRAY_TEX_UV2] = _uv2
	a[Mesh.ARRAY_INDEX] = _i
	return a

class_name Slicer
extends RefCounted
## Trennt beliebige Dreiecksnetze entlang der Strahlbahn. Reine Rechenarbeit ohne Knoten, laeuft im Hintergrund.
##
## Keil (Wedge) = ebenes Stueck der Strahlbahn: {n, d, q: [4 Eckpunkte]}. Kurven bestehen aus mehreren Keilen.
## Netz = {v, n, c, uv, uv2} als Dreiecksliste (drei Eintraege pro Dreieck).
## Zusammenhang: ein feines Gitter aus Oberflaechenzellen. Der Strahl kappt Verbindungen; was keine mehr hat, ist ab.

const CAP := 4.0   ## Kennung in UV.x: Schnittflaeche. UV2.x traegt dann den Zeitpunkt des Schnitts.


static func soup(m: Mesh) -> Dictionary:
	var raw := []
	for s in m.get_surface_count():
		raw.push_back(m.surface_get_arrays(s))
	return await soup_of(raw)


static func soup_of(raw: Array, pace: Pace = null) -> Dictionary:
	var out := {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "uv2": PackedVector2Array()}
	for a: Array in raw:
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var w: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2] if a[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
		if a[Mesh.ARRAY_INDEX] == null: # schon einzelne Dreiecke: am Stueck uebernehmen
			if c.is_empty():
				c.resize(v.size())
				c.fill(Color.GRAY)
			if u.is_empty():
				u.resize(v.size())
			if w.is_empty():
				w.resize(v.size())
				w.fill(Vector2(0.3, 0.5))
			out.v.append_array(v)
			out.n.append_array(n)
			out.c.append_array(c)
			out.uv.append_array(u)
			out.uv2.append_array(w)
			continue
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for i in idx:
			if pace and out.v.size() % 64 == 0 and pace.due():
				await pace.rest()
			out.v.push_back(v[i])
			out.n.push_back(n[i])
			out.c.push_back(c[i] if c.size() else Color.GRAY)
			out.uv.push_back(u[i] if u.size() else Vector2.ZERO)
			out.uv2.push_back(w[i] if w.size() else Vector2(0.3, 0.5))
	return out


static func to_mesh(s: Dictionary) -> ArrayMesh:
	var m := ArrayMesh.new()
	if (s.v as PackedVector3Array).is_empty():
		return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = s.v
	a[Mesh.ARRAY_NORMAL] = s.n
	a[Mesh.ARRAY_COLOR] = s.c
	a[Mesh.ARRAY_TEX_UV] = s.uv
	a[Mesh.ARRAY_TEX_UV2] = s.uv2
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


static func wedge(a0: Vector3, b0: Vector3, b1: Vector3, a1: Vector3) -> Dictionary:
	var n := (b0 - a0).cross(b1 - a0) + (b1 - a0).cross(a1 - a0)
	if n.length_squared() < 1e-16:
		return {}
	n = n.normalized()
	var c := (a0 + b0 + b1 + a1) * 0.25
	var box := AABB(a0, Vector3.ZERO).expand(b0).expand(b1).expand(a1)
	return {"n": n, "d": n.dot(c), "q": [a0, b0, b1, a1], "box": box}


## Liegt p (auf der Keilebene) innerhalb des Vierecks?
static func in_quad(w: Dictionary, p: Vector3, eps := 0.0) -> bool:
	var q: Array = w.q
	var n: Vector3 = w.n
	for k in 4:
		var a: Vector3 = q[k]
		var e: Vector3 = (q[(k + 1) % 4] as Vector3) - a
		var l := e.length()
		if l > 1e-7 and n.cross(e).dot(p - a) < -eps * l:
			return false
	return true


static func crosses(w: Dictionary, a: Vector3, b: Vector3, eps := 0.0) -> bool:
	var n: Vector3 = w.n
	var da := n.dot(a) - (w.d as float)
	var db := n.dot(b) - (w.d as float)
	if (da > 0.0) == (db > 0.0):
		return false
	return in_quad(w, a + (b - a) * (da / (da - db)), eps)


# --- Zusammenhang -----------------------------------------------------------------------

## Tastpunkte auf einem Dreieck, Abstand hoechstens step. Schmale Dreiecke brauchen nur eine Reihe.
static func samples(a: Vector3, b: Vector3, c: Vector3, step: float) -> PackedVector3Array:
	var ab := a.distance_to(b)
	var bc := b.distance_to(c)
	var ca := c.distance_to(a)
	# Startecke zwischen laengster und kuerzester Kante
	var o := a
	var e := b - a
	var f := c - a
	if ab >= bc and ab >= ca:
		if bc < ca:
			o = b
			e = a - b
			f = c - b
	elif bc >= ca:
		if ab < ca:
			o = b
			e = c - b
			f = a - b
		else:
			o = c
			e = b - c
			f = a - c
	else:
		if ab < bc:
			o = a
			e = c - a
			f = b - a
		else:
			o = c
			e = a - c
			f = b - c
	var mi := clampi(ceili(e.length() / step), 1, 90)
	var mj := clampi(ceili(f.length() / step), 1, 90)
	var out := PackedVector3Array()
	for j in mj + 1:
		var v := float(j) / mj
		var n := ceili(mi * (1.0 - v))
		for i in n + 1:
			out.push_back(o + f * v + e * ((1.0 - v) * (float(i) / n if n > 0 else 0.0)))
	return out


static func lattice(v: PackedVector3Array, pace: Pace = null, fine := 24.0) -> Dictionary:
	var box := AABB(v[0], Vector3.ZERO)
	for p in v:
		box = box.expand(p)
	var cell := maxf(box.get_longest_axis_size() / fine, 0.001)
	var o := box.position - Vector3.ONE * cell * 0.5
	var ids := {}
	var sum := PackedVector3Array()
	var cnt := PackedInt32Array()
	for t in range(0, v.size(), 3):
		if pace and t % 48 == 0 and pace.due():
			await pace.rest()
		for p in samples(v[t], v[t + 1], v[t + 2], cell * 0.7):
			var c := Vector3i(((p - o) / cell).floor())
			var id: int = ids.get(c, -1)
			if id < 0:
				id = sum.size()
				ids[c] = id
				sum.push_back(p)
				cnt.push_back(1)
			else:
				sum[id] += p
				cnt[id] += 1
	for i in sum.size():
		sum[i] /= cnt[i]
	var ea := PackedInt32Array()
	var eb := PackedInt32Array()
	for c: Vector3i in ids:
		if pace and ids[c] % 16 == 0 and pace.due():
			await pace.rest()
		var i: int = ids[c]
		for x in range(0, 2):
			for y in range(-1 if x else 0, 2):
				for z in range(-1 if x or y else 1, 2):
					var j: int = ids.get(c + Vector3i(x, y, z), -1)
					if j >= 0:
						ea.push_back(i)
						eb.push_back(j)
	var reach := 0.0
	for k in ea.size():
		reach = maxf(reach, sum[ea[k]].distance_to(sum[eb[k]]))
	var g := {"cell": cell, "reach": reach, "o": o, "ids": ids, "p": sum, "ea": ea, "eb": eb, "off": PackedByteArray(), "box": box}
	g.off.resize(ea.size())
	# Von Anfang an lose Einzelteile (Schrauben, Leuchten) an den naechsten Nachbarn binden
	var comp := flood(g)
	var n := 0
	for k in comp:
		n = maxi(n, k + 1)
	if n > 1:
		var size := PackedInt32Array()
		size.resize(n)
		for k in comp:
			size[k] += 1
		var main := 0
		for k in n:
			if size[k] > size[main]:
				main = k
		for k in n:
			if k == main:
				continue
			var bd := INF
			var bi := -1
			var bj := -1
			var mine := PackedInt32Array()
			for i in comp.size():
				if comp[i] == k and mine.size() < 12:
					mine.push_back(i)
			for i in mine:
				for j in range(0, comp.size()):
					if comp[j] != k and (comp[j] == main or comp[j] < k):
						var dd := (g.p[i] as Vector3).distance_squared_to(g.p[j])
						if dd < bd:
							bd = dd
							bi = i
							bj = j
			if bi >= 0:
				g.ea.push_back(bi)
				g.eb.push_back(bj)
				g.off.push_back(0)
				g.reach = maxf(g.reach, sqrt(bd))
	return g


static func sever(g: Dictionary, ws: Array, pace: Pace = null) -> int:
	var ea: PackedInt32Array = g.ea
	var eb: PackedInt32Array = g.eb
	var p: PackedVector3Array = g.p
	var off: PackedByteArray = g.off
	var n := 0
	var cell: float = g.cell
	for w: Dictionary in ws:
		var box := (w.box as AABB).grow((g.reach as float) * 1.05)
		var wn: Vector3 = w.n
		var wd: float = w.d
		# nur Knoten nahe der Schnittebene betrachten
		var side := PackedFloat32Array()
		side.resize(p.size())
		for i in p.size():
			side[i] = wn.dot(p[i]) - wd if box.has_point(p[i]) else INF
		for k in ea.size():
			if pace and k % 256 == 0 and pace.due():
				await pace.rest()
			if off[k]:
				continue
			var a := side[ea[k]]
			var b := side[eb[k]]
			if a == INF or b == INF or (a > 0.0) == (b > 0.0):
				continue
			var pa := p[ea[k]]
			if in_quad(w, pa + (p[eb[k]] - pa) * (a / (a - b)), cell * 0.1):
				off[k] = 1
				n += 1
	g.off = off
	return n


## Schnittkoerper einer geschlossenen Form in Koordinaten eines Teils. lage: vom Teil auf die Zeichenebene. Darin ist er eine
## Pyramide mit der Spitze im Auge ueber dem Umriss poly, abgeschnitten bei z0 (vorn) und z1 (Ende des Strahls).
## Liefert [liegt p in der Pyramide, Tiefe z].
static func im_kegel(k: Dictionary, p: Vector3) -> Array:
	var q: Vector3 = (k.lage as Transform3D) * p
	var e: Vector3 = k.auge
	if q.z > e.z - 0.001:
		return [false, q.z]
	var u := Vector2(e.x, e.y) + Vector2(q.x - e.x, q.y - e.y) * (e.z / (e.z - q.z))
	return [(k.rahmen as Rect2).has_point(u) and Geometry2D.is_point_in_polygon(u, k.poly), q.z]


## Ist der Querschnitt des Schnittkoerpers in der Tiefe z ganz in der Luft?
static func _deckel_frei(v: PackedVector3Array, k: Dictionary, z: float, pace: Pace = null) -> bool:
	var e: Vector3 = k.auge
	var mal := e.z / (e.z - z) # von dort auf die Zeichenebene, wo der Umriss liegt
	var poly: PackedVector2Array = k.poly
	var rahmen: Rect2 = k.rahmen
	for t in range(0, v.size(), 3):
		if pace and t % 192 == 0 and pace.due():
			await pace.rest()
		var q := [(k.lage as Transform3D) * v[t], (k.lage as Transform3D) * v[t + 1], (k.lage as Transform3D) * v[t + 2]]
		var s := PackedVector2Array()
		for i in 3:
			var a: Vector3 = q[i]
			var b: Vector3 = q[(i + 1) % 3]
			if (a.z > z) != (b.z > z):
				var x := a.lerp(b, (a.z - z) / (a.z - b.z))
				s.push_back(Vector2(e.x, e.y) + Vector2(x.x - e.x, x.y - e.y) * mal)
		if s.size() < 2 or not rahmen.intersects(Rect2(s[0], Vector2.ZERO).expand(s[1]).grow(1e-5)):
			continue
		if Geometry2D.is_point_in_polygon(s[0], poly) or Geometry2D.is_point_in_polygon(s[1], poly):
			return false
		for i in poly.size():
			if Geometry2D.segment_intersects_segment(s[0], s[1], poly[i], poly[(i + 1) % poly.size()]) != null:
				return false
	# keine Flaeche im Querschnitt: er liegt ganz in der Luft oder ganz im Material, ein Punkt entscheidet
	var m := rahmen.get_center()
	var p := (k.lage as Transform3D).affine_inverse() * (e + (Vector3(m.x, m.y, 0) - e) * ((e.z - z) / e.z))
	return not _massiv(v, p, Vector3.UP, 0.0)


## Ausstanzen: Fuer jeden Knoten steht rechnerisch fest, ob er innen liegt. Jede Verbindung von innen nach aussen, die der Strahl
## ueberstreicht, wird gekappt, eine Luecke kann dabei nicht bleiben. Hinter dem Strahlende haelt das Stueck noch am Grund, aber
## nur, wenn dort Material ist. Endet der Strahl im Hohlraum einer Doppelwand, verbindet das Gitter beide Waende bloss ueber Luft.
## v: Netz des Teils. Liefert, wie viele neu gekappt sind.
static func stanzen(g: Dictionary, k: Dictionary, v: PackedVector3Array, pace: Pace = null) -> int:
	var vorn_frei := await _deckel_frei(v, k, k.z0, pace)
	var hinten_frei := await _deckel_frei(v, k, k.z1, pace)
	var ea: PackedInt32Array = g.ea
	var eb: PackedInt32Array = g.eb
	var p: PackedVector3Array = g.p
	var off: PackedByteArray = g.off
	var drin := PackedByteArray()
	var z := PackedFloat32Array()
	drin.resize(p.size())
	z.resize(p.size())
	for i in p.size():
		if pace and i % 256 == 0 and pace.due():
			await pace.rest()
		var q := im_kegel(k, p[i])
		z[i] = q[1]
		drin[i] = int(q[0] and z[i] <= k.z0 and z[i] >= k.z1)
	var neu := 0
	for j in ea.size():
		var a := ea[j]
		var b := eb[j]
		if off[j] or drin[a] == drin[b]:
			continue
		var aussen := z[b] if drin[a] else z[a]
		if aussen > k.z0 and not vorn_frei or aussen < k.z1 and not hinten_frei: # nach vorn hinaus zum Marder oder nach hinten ueber das Strahlende
			continue
		off[j] = 1
		neu += 1
	g.off = off
	return neu


## Liegt auf diesem Keil schon eine gekappte Verbindung? Dann hat eine fruehere Bahn sie erledigt, er gehoert trotzdem dazu.
static func beteiligt(g: Dictionary, w: Dictionary) -> bool:
	var ea: PackedInt32Array = g.ea
	var eb: PackedInt32Array = g.eb
	var p: PackedVector3Array = g.p
	var off: PackedByteArray = g.off
	var box := (w.box as AABB).grow((g.reach as float) * 1.05)
	for k in ea.size():
		if off[k] and box.has_point(p[ea[k]]) and crosses(w, p[ea[k]], p[eb[k]], (g.cell as float) * 0.1):
			return true
	return false


## Anteil der Verbindungen quer zur Ebene des Keils, die noch halten.
static func hold(g: Dictionary, w: Dictionary) -> float:
	var ea: PackedInt32Array = g.ea
	var eb: PackedInt32Array = g.eb
	var n: Vector3 = w.n
	var side := PackedByteArray()
	side.resize(g.p.size())
	for i in side.size():
		side[i] = 1 if n.dot(g.p[i]) > w.d else 0
	var whole := 0
	var gone := 0
	for k in ea.size():
		if side[ea[k]] != side[eb[k]]:
			whole += 1
			gone += g.off[k]
	return 1.0 - float(gone) / maxi(whole, 1)


static func flood(g: Dictionary) -> PackedInt32Array:
	var n: int = (g.p as PackedVector3Array).size()
	var par := PackedInt32Array(range(n))
	var ea: PackedInt32Array = g.ea
	var eb: PackedInt32Array = g.eb
	var off: PackedByteArray = g.off
	for k in ea.size():
		if off[k]:
			continue
		var a := ea[k]
		var b := eb[k]
		while par[a] != a:
			par[a] = par[par[a]]
			a = par[a]
		while par[b] != b:
			par[b] = par[par[b]]
			b = par[b]
		if a != b:
			par[a] = b
	var names := {}
	var out := PackedInt32Array()
	out.resize(n)
	for i in n:
		var r := i
		while par[r] != r:
			r = par[r]
		if not names.has(r):
			names[r] = names.size()
		out[i] = names[r]
	return out


# --- Dreiecke zerlegen --------------------------------------------------------------------

static func _mid(s: Dictionary, i: int, j: int, t: float) -> Array:
	return [s.v[i].lerp(s.v[j], t), s.n[i].lerp(s.n[j], t), s.c[i].lerp(s.c[j], t), s.uv[i].lerp(s.uv[j], t), s.uv2[i].lerp(s.uv2[j], t)]


static func _corner(s: Dictionary, i: int) -> Array:
	return [s.v[i], s.n[i], s.c[i], s.uv[i], s.uv2[i]]


static func _lerp(a: Array, b: Array, t: float) -> Array:
	return [a[0].lerp(b[0], t), a[1].lerp(b[1], t), a[2].lerp(b[2], t), a[3].lerp(b[3], t), a[4].lerp(b[4], t)]


## Teilt ein Dreieck an allen Keilen, die es wirklich treffen. Liefert Dreiecke aus je drei Ecken.
static func _shatter(tri: Array, ws: Array, eps: float) -> Array:
	var kisten: Array[AABB] = []
	for w: Dictionary in ws:
		kisten.push_back((w.box as AABB).grow(eps * 40.0))
	var fertig := []
	var todo := [[tri, PackedInt32Array(range(ws.size()))]] # [Dreieck, Keile, die noch an der Reihe sind]
	while todo.size():
		var q: Array = todo.pop_back()
		var t: Array = q[0]
		var tb := AABB(t[0][0], Vector3.ZERO).expand(t[1][0]).expand(t[2][0]).grow(eps)
		var nah := PackedInt32Array() # jedes Bruchstueck nimmt nur mit, was es ueberhaupt erreichen kann
		for i: int in q[1]:
			if kisten[i].intersects(tb):
				nah.push_back(i)
		var ganz := true
		for z in nah.size():
			var w: Dictionary = ws[nah[z]]
			var n: Vector3 = w.n
			var d: float = w.d
			var s := [n.dot(t[0][0]) - d, n.dot(t[1][0]) - d, n.dot(t[2][0]) - d]
			for k in 3:
				if absf(s[k]) < eps:
					s[k] = 0.0
			if maxf(s[0], maxf(s[1], s[2])) <= 0.0 or minf(s[0], minf(s[1], s[2])) >= 0.0:
				continue
			var up := []
			var dn := []
			var cut := []
			for k in 3:
				var a: Array = t[k]
				var b: Array = t[(k + 1) % 3]
				var sa: float = s[k]
				var sb: float = s[(k + 1) % 3]
				if sa >= 0.0:
					up.push_back(a)
				if sa <= 0.0:
					dn.push_back(a)
				if sa == 0.0:
					cut.push_back(a[0])
				if sa * sb < 0.0:
					# immer von der gleichen Seite aus rechnen, damit Nachbarn exakt dieselbe Ecke bekommen
					var x := _lerp(a, b, sa / (sa - sb)) if sa > 0.0 else _lerp(b, a, sb / (sb - sa))
					up.push_back(x)
					dn.push_back(x)
					cut.push_back(x[0])
			if cut.size() >= 2 and not _touches(w, cut[0], cut[1], eps * 40.0):
				continue
			var weiter := nah.slice(z + 1)
			for poly: Array in [up, dn]:
				for k in range(1, poly.size() - 1):
					todo.push_back([[poly[0], poly[k], poly[k + 1]], weiter])
			ganz = false
			break
		if ganz:
			fertig.push_back(t)
	return fertig


## Trifft die Strecke a-b (auf der Ebene) das Viereck?
static func _touches(w: Dictionary, a: Vector3, b: Vector3, eps: float) -> bool:
	var t := _im_viereck(w, a, b, eps)
	return t.x <= t.y


## Welcher Teil der Strecke a-b liegt im Viereck? (von, bis), leer wenn von > bis
static func _im_viereck(w: Dictionary, a: Vector3, b: Vector3, eps: float) -> Vector2:
	var t0 := 0.0
	var t1 := 1.0
	var n: Vector3 = w.n
	for k in 4:
		var q: Vector3 = w.q[k]
		var e: Vector3 = (w.q[(k + 1) % 4] as Vector3) - q
		var l := e.length()
		if l < 1e-7:
			continue
		var m := n.cross(e) / l
		var fa := m.dot(a - q) + eps
		var fb := m.dot(b - q) + eps
		if fa < 0.0 and fb < 0.0:
			return Vector2(1.0, 0.0)
		if fa < 0.0:
			t0 = maxf(t0, fa / (fa - fb))
		elif fb < 0.0:
			t1 = minf(t1, fa / (fa - fb))
	return Vector2(t0, t1)


## Zu welchem Stueck gehoert dieser Punkt? -1: kein Knoten ohne Schnitt dazwischen gefunden (raten nimmt trotzdem den naechsten).
static func _node_comp(g: Dictionary, comp: PackedInt32Array, ws: Array, p: Vector3, raten := false) -> int:
	var cell: float = g.cell
	var c := Vector3i(((p - (g.o as Vector3)) / cell).floor())
	var ids: Dictionary = g.ids
	var pts: PackedVector3Array = g.p
	var any := -1
	var ad := INF
	var here: int = ids.get(c, -1)
	if here >= 0:
		var clear := true
		for w: Dictionary in ws:
			if crosses(w, p, pts[here], cell * 0.1):
				clear = false
				break
		if clear:
			return comp[here]
	for r in range(1, 4):
		var bd := INF
		var bi := -1
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				for z in range(-r, r + 1):
					if r > 1 and maxi(absi(x), maxi(absi(y), absi(z))) < r:
						continue
					var i: int = ids.get(c + Vector3i(x, y, z), -1)
					if i < 0:
						continue
					var d := p.distance_squared_to(pts[i])
					if d < ad:
						ad = d
						any = i
					if d >= bd:
						continue
					var ok := true
					for w: Dictionary in ws:
						if crosses(w, p, pts[i], cell * 0.1):
							ok = false
							break
					if ok:
						bd = d
						bi = i
		if bi >= 0:
			return comp[bi]
	if not raten:
		return -1
	return comp[any] if any >= 0 else 0


## Kompletter Schnitt eines Koerpers. parts leer: er haengt noch zusammen. g.comp sagt danach, welche Zelle zu welchem Teil gehoert.
## Liegen Ecken des Koerpers genau auf der Schnittebene (Rohr laengs durch die Mitte), ist an ihnen nicht zu entscheiden,
## was oben und was unten ist. Darum rueckt eine neue Ebene in die naechste Luecke, hoechstens 0,04 % der Koerperlaenge.
static func ruecken(s: Dictionary, w: Dictionary, alte: Array, lang: float, pace: Pace = null) -> void:
	var eps := lang * 1e-5
	var spiel := eps * 40.0
	var n: Vector3 = w.n
	var d: float = w.d
	var x := 0.0
	var ziel := d
	var fest := false
	for a: Dictionary in alte: # dieselbe Ebene wie ein frueherer Schnitt: dabei bleiben
		if not is_same(a, w) and a.has("lage") and (a.n as Vector3) == n and absf((a.d as float) - d) < spiel * 1.01:
			ziel = a.d # genau dieselbe Zahl, sonst zaehlt sie als zweite Ebene
			x = ziel - d
			fest = true
			break
	if not fest:
		if not s.has("ecken"):
			var da := {}
			for p: Vector3 in s.v:
				da[p] = true
			s["ecken"] = PackedVector3Array(da.keys())
		if pace and pace.due():
			await pace.rest()
		var nah := PackedFloat32Array()
		var stoert := false
		for p: Vector3 in s.ecken:
			var t := n.dot(p) - d
			if t < spiel and t > -spiel:
				nah.push_back(t)
				stoert = stoert or absf(t) < eps * 3.0
		if stoert:
			nah.sort()
			var best := INF
			var weit := 0.0
			var notfalls := 0.0
			for i in nah.size() + 1:
				var lo := nah[i - 1] if i > 0 else -spiel
				var hi := nah[i] if i < nah.size() else spiel
				if hi - lo > weit:
					weit = hi - lo
					notfalls = (lo + hi) * 0.5
				if hi - lo >= eps * 8.0:
					var y := clampf(0.0, lo + eps * 4.0, hi - eps * 4.0)
					if absf(y) < absf(best):
						best = y
			x = best if best < INF else notfalls
			ziel = d + x
	w["lage"] = true
	if x == 0.0:
		return
	w.d = ziel
	w.q = (w.q as Array).map(func(p: Vector3) -> Vector3: return p + n * x)
	w.box = AABB((w.box as AABB).position + n * x, (w.box as AABB).size)


static func cut_solid(s: Dictionary, g: Dictionary, ws: Array, now: float, kerf := 0.0, pace: Pace = null) -> Array:
	var comp := flood(g)
	var n := 0
	for k in comp:
		n = maxi(n, k + 1)
	if n < 2:
		return []
	var pick := func(p: Vector3, near: Array) -> int:
		return _node_comp(g, comp, near, p)
	g["comp"] = comp
	var parts: Array = await divide(s, ws, n, pick, now, (g.box as AABB).get_longest_axis_size() * 1e-5, g, comp, kerf, 0, pace)
	return parts if parts.size() > 1 else []


# --- Lupe -------------------------------------------------------------------------------------

## Dreieck auf einen Quader beschneiden.
static func _im_kasten(a: Vector3, b: Vector3, c: Vector3, box: AABB) -> PackedVector3Array:
	var p := PackedVector3Array([a, b, c])
	if box.has_point(a) and box.has_point(b) and box.has_point(c):
		return p
	for ax in 3:
		for s: float in [1.0, -1.0]:
			var lim := box.position[ax] if s > 0.0 else -box.end[ax]
			var out := PackedVector3Array()
			for i in p.size():
				var u := p[i]
				var v := p[(i + 1) % p.size()]
				var du := u[ax] * s - lim
				var dv := v[ax] * s - lim
				if du >= 0.0:
					out.push_back(u)
				if (du > 0.0 and dv < 0.0) or (du < 0.0 and dv > 0.0):
					out.push_back(u.lerp(v, du / (du - dv)))
			p = out
			if p.size() < 3:
				return PackedVector3Array()
	return p


## Wo die Keile die Oberflaeche wirklich treffen. Leerer Quader: nirgends.
static func treffer(v: PackedVector3Array, ws: Array, pace: Pace = null) -> AABB:
	var out := AABB()
	var da := false
	var zone := AABB()
	for k in ws.size():
		zone = ws[k].box if k == 0 else zone.merge(ws[k].box)
	for t in range(0, v.size(), 3):
		if pace and t % 96 == 0 and pace.due():
			await pace.rest()
		var tb := AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2])
		if not zone.intersects(tb.grow(0.0001)):
			continue
		for w: Dictionary in ws:
			var n: Vector3 = w.n
			var d: float = w.d
			var s := [n.dot(v[t]) - d, n.dot(v[t + 1]) - d, n.dot(v[t + 2]) - d]
			if (s[0] > 0.0) == (s[1] > 0.0) and (s[1] > 0.0) == (s[2] > 0.0):
				continue
			var p := []
			for i in 3:
				var j := (i + 1) % 3
				if (s[i] > 0.0) != (s[j] > 0.0):
					p.push_back(v[t + i].lerp(v[t + j], s[i] / (s[i] - s[j])))
			if p.size() != 2:
				continue
			var im := _im_viereck(w, p[0], p[1], 0.0) # nur der Teil der Schnittlinie, den die Bahn erreicht
			if im.x <= im.y:
				for i: float in [im.x, im.y]:
					var q: Vector3 = (p[0] as Vector3).lerp(p[1], i)
					out = out.expand(q) if da else AABB(q, Vector3.ZERO)
					da = true
	return out


## Kleine Kerne in grossen Teilen: rund um den Schnitt noch einmal mit feinem Gitter nachsehen. Was dort abgetrennt ist
## und den Rand des Ausschnitts nicht beruehrt, faellt heraus. Teil 0 ist immer der Rest. Leer: es haengt noch alles.
## Der Ausschnitt umfasst die neuen Keile und alles, was daran anschliesst, aber keine alten Schnitte anderswo.
static func lupe(s: Dictionary, g: Dictionary, ws: Array, now: float, kerf: float, pace: Pace = null, stanzen_ := []) -> Array:
	var v: PackedVector3Array = s.v
	var ort := AABB()
	var da := false
	for w: Dictionary in ws:
		if not w.has("ort"):
			w["ort"] = await treffer(v, [w], pace)
		if w.has("neu") and (w.ort as AABB).size != Vector3.ZERO:
			ort = ort.merge(w.ort) if da else (w.ort as AABB)
			da = true
		w.erase("neu")
	if not da:
		return []
	for runde in 6:
		var vorher_ := ort
		for w: Dictionary in ws:
			if (w.ort as AABB).size != Vector3.ZERO and (w.ort as AABB).grow(0.006).intersects(ort):
				ort = ort.merge(w.ort)
		if ort == vorher_:
			break
	var lang := ort.size
	var kurz := lang[lang.min_axis_index()]
	var mitte := lang.x + lang.y + lang.z - kurz - lang[lang.max_axis_index()]
	var grob: float = g.cell
	if mitte < 0.01:
		return []
	var cell := clampf(mitte / 9.0, 0.004, grob * 0.7)
	if ort.get_longest_axis_size() / cell > 90.0:
		return []
	var box := ort.grow(maxf(cell * 3.0, minf(mitte * 0.5, grob)))
	var o := box.position - Vector3.ONE * cell * 0.5
	var ids := {}
	var sum := PackedVector3Array()
	var cnt := PackedInt32Array()
	for t in range(0, v.size(), 3):
		if pace and t % 48 == 0 and pace.due():
			await pace.rest()
		if not box.intersects(AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2]).grow(0.0001)):
			continue
		var poly := _im_kasten(v[t], v[t + 1], v[t + 2], box)
		for i in range(1, poly.size() - 1):
			for p in samples(poly[0], poly[i], poly[i + 1], cell * 0.7):
				var c := Vector3i(((p - o) / cell).floor())
				var id: int = ids.get(c, -1)
				if id < 0:
					ids[c] = sum.size()
					sum.push_back(p)
					cnt.push_back(1)
				else:
					sum[id] += p
					cnt[id] += 1
		if sum.size() > 60000:
			return []
	if sum.is_empty():
		return []
	var rand := PackedByteArray()
	rand.resize(sum.size())
	for i in sum.size():
		sum[i] /= cnt[i]
		rand[i] = int(not box.grow(-cell * 1.3).has_point(sum[i]))
	var ea := PackedInt32Array()
	var eb := PackedInt32Array()
	for c: Vector3i in ids:
		var i: int = ids[c]
		for x in range(0, 2):
			for y in range(-1 if x else 0, 2):
				for z in range(-1 if x or y else 1, 2):
					var j: int = ids.get(c + Vector3i(x, y, z), -1)
					if j >= 0:
						ea.push_back(i)
						eb.push_back(j)
	var f := {"cell": cell, "reach": cell * 2.6, "o": o, "ids": ids, "p": sum, "ea": ea, "eb": eb, "off": PackedByteArray(), "box": g.box, "haupt": 0}
	f.off.resize(ea.size())
	# Einzelteile, die schon vorher nirgends anliegen (Schrauben, Aufschriften), an den naechsten Nachbarn binden
	var vorher := flood(f)
	var fest := {}
	var klein := {}
	for i in sum.size():
		if rand[i]:
			fest[vorher[i]] = true
	for i in sum.size():
		if not fest.has(vorher[i]):
			if not klein.has(vorher[i]):
				klein[vorher[i]] = []
			if klein[vorher[i]].size() < 12:
				klein[vorher[i]].push_back(i)
	for k: int in klein:
		var bd := INF
		var bi := -1
		var bj := -1
		for i: int in klein[k]:
			for j in sum.size():
				if vorher[j] != k and sum[i].distance_squared_to(sum[j]) < bd:
					bd = sum[i].distance_squared_to(sum[j])
					bi = i
					bj = j
		if bi >= 0:
			f.ea.push_back(bi)
			f.eb.push_back(bj)
			f.off.push_back(0)
			f.reach = maxf(f.reach, sqrt(bd))
	await sever(f, ws, pace)
	for k: Dictionary in stanzen_:
		await stanzen(f, k, v, pace)
	var comp := flood(f)
	fest = {}
	for i in sum.size():
		if rand[i]:
			fest[comp[i]] = true
	var namen := {}
	var zahl := {}
	for c in comp:
		zahl[c] = zahl.get(c, 0) + 1
	for i in comp.size():
		var c := comp[i]
		if fest.has(c) or zahl[c] < 4:
			comp[i] = 0
			continue
		if not namen.has(c):
			namen[c] = namen.size() + 1
		comp[i] = namen[c]
	if namen.is_empty():
		return []
	var innen := box.grow(-cell)
	var pick := func(p: Vector3, near: Array) -> int:
		return _node_comp(f, comp, near, p) if innen.has_point(p) else 0
	var parts: Array = await divide(s, ws, namen.size() + 1, pick, now, (g.box as AABB).get_longest_axis_size() * 1e-5, f, comp, kerf, 0, pace)
	if parts.size() < 2 or (parts[0].v as PackedVector3Array).is_empty():
		return []
	# Bahnen, die nur diesen Kern umschliessen, sind erledigt
	for k in range(1, parts.size()):
		var kern := AABB((parts[k].v as PackedVector3Array)[0], Vector3.ZERO)
		for p: Vector3 in parts[k].v:
			kern = kern.expand(p)
		for w: Dictionary in ws:
			if (w.ort as AABB).size != Vector3.ZERO and kern.grow(cell * 2.0).encloses(w.ort):
				w["fertig"] = true
	return parts


## Verteilt alle Dreiecke auf n Teile und verschliesst die Schnittflaechen.
static func divide(s: Dictionary, ws: Array, n: int, pick: Callable, now: float, eps: float, g := {}, comp := PackedInt32Array(), kerf := 0.0, kerf_from := 0, pace: Pace = null) -> Array:
	var parts := []
	for k in n:
		parts.push_back({"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "uv2": PackedVector2Array()})
	var v: PackedVector3Array = s.v
	var edges := []          # pro Keil: [teil, a, b, seite, normale]
	var wn := PackedVector3Array()
	var wd := PackedFloat32Array()
	var wb: Array[AABB] = []
	var margin: float = g.cell * 1.9 if g.size() else eps * 40.0
	var blatt := PackedInt32Array() # Keile in derselben Ebene teilen sich eine Schnittflaeche
	for w: Dictionary in ws:
		var gleich := -1
		for k in blatt.size():
			if blatt[k] == k and (ws[k].n as Vector3) == (w.n as Vector3) and ws[k].d == w.d:
				gleich = k
				break
		blatt.push_back(gleich if gleich >= 0 else blatt.size())
		edges.push_back([])
		wn.push_back(w.n)
		wd.push_back(w.d)
		wb.push_back((w.box as AABB).grow(margin))
	var ids: Dictionary = g.ids if g.size() else {}
	var go: Vector3 = g.o if g.size() else Vector3.ZERO
	var gc: float = g.cell if g.size() else 1.0
	var zone := AABB()
	for k in wb.size():
		zone = wb[k] if k == 0 else zone.merge(wb[k])
	var rim: Array[PackedInt32Array] = []
	rim.resize(n)
	var back := {}           # [Teil, Ecke] -> Rueckzug fuer die Schnittfuge
	var plain: Array[PackedInt32Array] = []
	plain.resize(n)
	var unklar := [] # [Ecken, Keile, Nummern der Keile, Nummer im Original oder -1]
	for t in range(0, v.size(), 3):
		if pace and t % 24 == 0 and pace.due():
			await pace.rest()
		var a := v[t]
		var b := v[t + 1]
		var c := v[t + 2]
		var near := []
		var ni := PackedInt32Array()
		var crossing := false
		var tb := AABB(a, Vector3.ZERO).expand(b).expand(c)
		for k in (wn.size() if zone.intersects(tb) else 0):
			if not wb[k].intersects(tb):
				continue
			var m := wn[k]
			var d := wd[k]
			var sa := m.dot(a) - d
			var sb := m.dot(b) - d
			var sc := m.dot(c) - d
			if (sa > margin and sb > margin and sc > margin) or (sa < -margin and sb < -margin and sc < -margin):
				continue
			if maxf(absf(sa), maxf(absf(sb), absf(sc))) < eps * 2.0:
				for q: Array in [[a, b], [b, c], [c, a]]: # liegt schon in dieser Ebene: dort ist zu
					edges[blatt[k]].push_back([-1, q[0], q[1], 0.0, Vector3.ZERO])
				continue
			near.push_back(ws[k])
			ni.push_back(k)
			if minf(sa, minf(sb, sc)) < eps * 2.0 and maxf(sa, maxf(sb, sc)) > -eps * 2.0:
				crossing = true
		if not crossing:
			var m := (a + b + c) / 3.0
			var q := -1
			if near.is_empty() and ids.size():
				var id: int = ids.get(Vector3i(((m - go) / gc).floor()), -1)
				if id >= 0:
					q = comp[id]
			if q < 0:
				q = pick.call(m, near)
			if q < 0:
				unklar.push_back([[a, b, c], near, ni, t])
			else:
				plain[q].push_back(t)
			continue
		for f: Array in _shatter([_corner(s, t), _corner(s, t + 1), _corner(s, t + 2)], near, eps):
			var m: Vector3 = (f[0][0] + f[1][0] + f[2][0]) / 3.0
			var q: int = pick.call(m, near)
			if q < 0:
				unklar.push_back([f, near, ni, -1])
				continue
			_zuteilen(f, q, m, ni, blatt, wn, wd, parts, rim, edges, eps, kerf)
	if unklar.size():
		_klaeren(unklar, v, plain, parts, rim, edges, blatt, wn, wd, eps, kerf, g, comp)
	var gruppen := [] # Keile je Ebene
	for k in ws.size():
		gruppen.push_back([])
	for k in ws.size():
		gruppen[blatt[k]].push_back(ws[k])
	var linien := {}
	var haupt := 0
	if g.size():
		var gross := PackedInt32Array()
		gross.resize(n)
		for q in comp:
			gross[q] += 1
		for k in n:
			if gross[k] > gross[haupt]:
				haupt = k
		haupt = g.get("haupt", haupt)
	if n > 2 and g.size(): # Vorder- und Rueckseite eines Kerns gehoeren zusammen, dazwischen ist Material
		var paare := []
		for k in ws.size():
			await _caps(parts, edges[k], k, gruppen, linien, haupt, v, now, eps, kerf, back, kerf_from, pace, paare)
		var neu := PackedInt32Array(range(n))
		for q: Array in paare:
			if q[0] == haupt or q[1] == haupt:
				continue
			var a := neu[q[0]]
			var b := neu[q[1]]
			for k in n:
				if neu[k] == a:
					neu[k] = b
		var namen := {}
		for k in n:
			if not namen.has(neu[k]):
				namen[neu[k]] = namen.size()
		if namen.size() < n:
			var zusammen := []
			var rim2: Array[PackedInt32Array] = []
			var plain2: Array[PackedInt32Array] = []
			rim2.resize(namen.size())
			plain2.resize(namen.size())
			for k in namen.size():
				zusammen.push_back({"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "uv2": PackedVector2Array()})
			for k in n:
				var z: int = namen[neu[k]]
				for i in rim[k]:
					rim2[z].push_back(i + (zusammen[z].v as PackedVector3Array).size())
				plain2[z].append_array(plain[k])
				for key: String in ["v", "n", "c", "uv", "uv2"]:
					zusammen[z][key].append_array(parts[k][key])
			for liste: Array in edges:
				for e: Array in liste:
					if e[0] >= 0:
						e[0] = namen[neu[e[0]]]
			for i in comp.size():
				comp[i] = namen[neu[comp[i]]]
			haupt = namen[neu[haupt]]
			g["comp"] = comp
			parts = zusammen
			rim = rim2
			plain = plain2
			n = parts.size()
			back.clear()
			if n < 2:
				return parts
	# unberuehrte Dreiecke im Block kopieren
	var sn: PackedVector3Array = s.n
	var sc_: PackedColorArray = s.c
	var su: PackedVector2Array = s.uv
	var sw: PackedVector2Array = s.uv2
	for k in n:
		var pv := PackedVector3Array()
		var pn := PackedVector3Array()
		var pc := PackedColorArray()
		var pu := PackedVector2Array()
		var pw := PackedVector2Array()
		for t in plain[k]:
			if pace and t % 96 == 0 and pace.due():
				await pace.rest()
			for i in range(t, t + 3):
				pv.push_back(v[i])
				pn.push_back(sn[i])
				pc.push_back(sc_[i])
				pu.push_back(su[i])
				pw.push_back(sw[i])
		var o: Dictionary = parts[k]
		o.v.append_array(pv)
		o.n.append_array(pn)
		o.c.append_array(pc)
		o.uv.append_array(pu)
		o.uv2.append_array(pw)
	var fugen := _fugen(v, gruppen, eps, kerf) if kerf > 0.0 else {}
	var boden := []
	if g.is_empty(): # Wand: der Schnitt geht immer ganz durch, nach Material in der Tiefe muss niemand suchen
		v = PackedVector3Array()
	for k in ws.size():
		await _caps(parts, edges[k], k, gruppen, linien, haupt, v, now, eps, kerf, back, kerf_from, pace, null, boden, fugen)
	_boeden(parts, boden, now, eps, back)
	if kerf > 0.0:
		_ecken(parts, gruppen, kerf, eps, fugen)
	# Schnittfuge: nur Ecken, an denen wirklich zwei Stuecke aneinandergrenzen, weichen zurueck
	if back.size():
		for k in n:
			var o: Dictionary = parts[k]
			var pv: PackedVector3Array = o.v
			for i in rim[k]:
				var mv: Vector3 = back.get([k, Vector3i((pv[i] / (eps * 6.0)).round())], Vector3.ZERO)
				if mv != Vector3.ZERO:
					pv[i] += mv
			o.v = pv
	return parts


## Ein Dreieck in sein Stueck legen und merken, welche seiner Kanten auf einer Schnittebene liegen.
static func _zuteilen(f: Array, q: int, m: Vector3, ni: PackedInt32Array, blatt: PackedInt32Array, wn: PackedVector3Array, wd: PackedFloat32Array, parts: Array, rim: Array[PackedInt32Array], edges: Array, eps: float, kerf: float) -> void:
	var o: Dictionary = parts[q]
	for x: Array in f:
		if kerf > 0.0:
			rim[q].push_back((o.v as PackedVector3Array).size())
		o.v.push_back(x[0])
		o.n.push_back((x[1] as Vector3).normalized())
		o.c.push_back(x[2])
		o.uv.push_back(x[3])
		o.uv2.push_back(x[4])
	var fn: Vector3 = (f[2][0] - f[0][0]).cross(f[1][0] - f[0][0])
	var schon := PackedInt32Array()
	for k in ni:
		if schon.has(blatt[k]):
			continue
		schon.push_back(blatt[k])
		var nn := wn[k]
		var dd := wd[k]
		var side := nn.dot(m) - dd
		if absf(side) < eps * 0.2:
			continue
		for i in 3:
			var p0: Vector3 = f[i][0]
			var p1: Vector3 = f[(i + 1) % 3][0]
			if absf(nn.dot(p0) - dd) < eps * 2.0 and absf(nn.dot(p1) - dd) < eps * 2.0 and p0.distance_squared_to(p1) > eps * eps:
				edges[blatt[k]].push_back([q, p0, p1, 1.0 if side > 0.0 else -1.0, fn])


static func _kante(a: Vector3, b: Vector3, snap: float) -> Array:
	var u := Vector3i((a / snap).round())
	var w := Vector3i((b / snap).round())
	return [u, w] if u < w else [w, u]


## Duenne Scheiben haben oft keine eigene Gitterzelle. Ihre Dreiecke uebernehmen das Stueck von dem Nachbarn, mit dem sie
## eine Kante teilen, die nicht auf einem Schnitt liegt.
static func _klaeren(unklar: Array, v: PackedVector3Array, plain: Array[PackedInt32Array], parts: Array, rim: Array[PackedInt32Array], edges: Array, blatt: PackedInt32Array, wn: PackedVector3Array, wd: PackedFloat32Array, eps: float, kerf: float, g: Dictionary, comp: PackedInt32Array) -> void:
	var snap := eps * 6.0
	var wer := {} # Kante -> unklare Dreiecke
	var kanten := []
	for i in unklar.size():
		var f: Array = unklar[i][0]
		var p := [f[0], f[1], f[2]] if unklar[i][3] >= 0 else [f[0][0], f[1][0], f[2][0]]
		var hier := []
		for j in 3:
			var a: Vector3 = p[j]
			var b: Vector3 = p[(j + 1) % 3]
			var auf := false
			for k: int in unklar[i][2]:
				auf = auf or absf(wn[k].dot(a) - wd[k]) < eps * 2.0 and absf(wn[k].dot(b) - wd[k]) < eps * 2.0
			if auf:
				continue
			var key := _kante(a, b, snap)
			hier.push_back(key)
			if not wer.has(key):
				wer[key] = []
			wer[key].push_back(i)
		kanten.push_back(hier)
	var teil := PackedInt32Array()
	teil.resize(unklar.size())
	teil.fill(-1)
	var todo := PackedInt32Array()
	for q in parts.size():
		var pv: PackedVector3Array = parts[q].v
		for quelle: Array in [[pv, range(0, pv.size(), 3)], [v, plain[q]]]:
			var qv: PackedVector3Array = quelle[0]
			for t: int in quelle[1]:
				for j in 3:
					var key := _kante(qv[t + j], qv[t + (j + 1) % 3], snap)
					if wer.has(key):
						for i: int in wer[key]:
							if teil[i] < 0:
								teil[i] = q
								todo.push_back(i)
	while todo.size():
		var i := todo[todo.size() - 1]
		todo.remove_at(todo.size() - 1)
		for key: Array in kanten[i]:
			for j: int in wer[key]:
				if teil[j] < 0:
					teil[j] = teil[i]
					todo.push_back(j)
	for i in unklar.size():
		var u: Array = unklar[i]
		var f: Array = u[0]
		var m: Vector3 = (f[0] + f[1] + f[2]) / 3.0 if u[3] >= 0 else (f[0][0] + f[1][0] + f[2][0]) / 3.0
		var q := teil[i]
		if q < 0:
			q = _node_comp(g, comp, u[1], m, true)
		if u[3] >= 0:
			plain[q].push_back(u[3])
		else:
			_zuteilen(f, q, m, u[2], blatt, wn, wd, parts, rim, edges, eps, kerf)


## Laeuft ein Schnitt dicht an einer gleichgerichteten Flaeche entlang, bleibt dort nur eine duenne Schicht stehen. Weicht die
## Schnittflaeche weiter zurueck, als die Schicht dick ist, kommt sie auf der anderen Seite wieder heraus, und man sieht ins
## Innere. Dort wird die Fuge schmaler. [Ebene, Seite] -> Fuge, nur wo sie von der vollen abweicht
static func _fugen(v: PackedVector3Array, gruppen: Array, eps: float, kerf: float) -> Dictionary:
	var out := {}
	# Erst alles weglassen, was von jedem Schnitt weit weg ist: eine Form hat schnell hundert Ebenen
	var zone := AABB()
	for g: Array in gruppen:
		for w: Dictionary in g:
			zone = w.box if zone == AABB() else zone.merge(w.box)
	zone = zone.grow(kerf * 1.5)
	var nah := PackedInt32Array()
	for t in range(0, v.size(), 3):
		if zone.intersects(AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2])):
			nah.push_back(t)
	for k in gruppen.size():
		if gruppen[k].is_empty():
			continue
		var n: Vector3 = gruppen[k][0].n
		var d: float = gruppen[k][0].d
		var box: AABB = gruppen[k][0].box
		for w: Dictionary in gruppen[k]:
			box = box.merge(w.box)
		box = box.grow(kerf * 1.5)
		for t in nah:
			var a := n.dot(v[t]) - d
			if absf(a) > kerf * 1.5:
				continue
			var b := n.dot(v[t + 1]) - d
			var c := n.dot(v[t + 2]) - d
			var side := signf(a + b + c)
			var dick := minf(absf(a), minf(absf(b), absf(c)))
			if maxf(absf(b), absf(c)) > kerf * 1.5 or dick < eps * 2.0 or dick > kerf * 1.2 or signf(a) != side or signf(b) != side or signf(c) != side:
				continue
			var fn := (v[t + 1] - v[t]).cross(v[t + 2] - v[t])
			if absf(fn.dot(n)) < fn.length() * 0.9 or not box.intersects(AABB(v[t], Vector3.ZERO).expand(v[t + 1]).expand(v[t + 2])):
				continue
			out[[k, side]] = minf(out.get([k, side], kerf), dick * 0.4)
	return out


## Schnittflaechen: Randkanten beider Seiten einsammeln, orientieren, an den Knicken schliessen und fuellen.
## paare != null: nur nachsehen, welche Teile durch Material verbunden sind. boden sammelt die Kanten am Grund blinder Schnitte.
static func _caps(parts: Array, edges: Array, k: int, gruppen: Array, linien: Dictionary, haupt: int, ganz: PackedVector3Array, now: float, eps: float, kerf := 0.0, back := {}, kerf_from := 0, pace: Pace = null, paare: Variant = null, boden: Array = [], fugen := {}) -> void:
	if edges.is_empty():
		return
	var w: Dictionary = gruppen[k][0]
	var n: Vector3 = w.n
	var ux := MeshKit.basis_y(n).x
	var uy := n.cross(ux)
	var snap := eps * 6.0
	edges = _stossen(edges, snap)
	# gleiche Kante auf beiden Seiten im selben Teil: dort ist nichts offen
	var seen := {}
	var zu := {} # Kanten fertiger Flaechen in dieser Ebene: innen zaehlen sie doppelt, nur ihr Umriss bleibt
	for e: Array in edges:
		var a := Vector3i((e[1] / snap).round())
		var b := Vector3i((e[2] / snap).round())
		if e[0] < 0:
			var z := [a, b] if a < b else [b, a]
			zu[z] = not zu.get(z, false)
			continue
		var key := [e[0], a, b] if a < b else [e[0], b, a]
		var m: int = seen.get(key, 0)
		seen[key] = m | (1 if e[3] > 0.0 else 2)
	for side: float in [1.0, -1.0]:
		if pace and pace.due():
			await pace.rest()
		var segs := {}
		for e: Array in edges:
			if e[3] != side:
				continue
			var part: int = e[0]
			var a := Vector3i((e[1] / snap).round())
			var b := Vector3i((e[2] / snap).round())
			if seen[[part, a, b] if a < b else [part, b, a]] == 3 or zu.get([a, b] if a < b else [b, a], false):
				continue
			var pa: Vector3 = e[1]
			var pb: Vector3 = e[2]
			if paare == null and kerf > 0.0 and part >= kerf_from:
				for key: Array in [[part, a], [part, b]]:
					_weichen(back, key, n * side * (fugen.get([k, side], kerf) as float))
			# Material liegt links der Kante
			if n.cross(pb - pa).dot(e[4]) > 0.0:
				var h := pa
				pa = pb
				pb = h
			if not segs.has(part):
				segs[part] = []
			segs[part].push_back([Vector2(ux.dot(pa), uy.dot(pa)), Vector2(ux.dot(pb), uy.dot(pb))])
		_schliessen(segs, k, side, gruppen, linien, haupt, ganz, ux, uy, snap, paare, boden)
		if paare != null:
			continue
		for part: int in segs:
			var seg: Array = segs[part]
			if seg.size() < 2:
				continue
			var base := n * ((w.d as float) + (side * (fugen.get([k, side], kerf) as float) if part >= kerf_from else 0.0))
			var nn := -n * side
			var o: Dictionary = parts[part]
			if kerf > 0.0 and part >= kerf_from:
				if not o.has("kappen"):
					o["kappen"] = []
				o.kappen.push_back([k, side, (o.v as PackedVector3Array).size(), 0])
			for z: Array in fill(seg, snap, true):
				if pace and o.v.size() % 24 == 0 and pace.due():
					await pace.rest()
				_cap_tri(o, base, ux, uy, z[0], z[1], z[2], nn, now)
				_cap_tri(o, base, ux, uy, z[0], z[2], z[3], nn, now)
			if kerf > 0.0 and part >= kerf_from:
				o.kappen[-1][3] = (o.v as PackedVector3Array).size()


## Auf einer Seite des Schnitts kann ein Dreieck ueber den Knick hinausreichen, auf der anderen ist es dort geteilt. Wo ein
## Teil auf beiden Seiten liegt, werden die Kanten an den Ecken der Gegenseite geteilt: dann heben sie sich genau auf.
static func _stossen(edges: Array, snap: float) -> Array:
	for runde in 2:
		var seen := {}
		var keys := []
		for e: Array in edges:
			if e[0] < 0:
				keys.push_back(null)
				continue
			var key := [e[0], _kante(e[1], e[2], snap)]
			keys.push_back(key)
			seen[key] = (seen.get(key, 0) as int) | (1 if e[3] > 0.0 else 2)
		var seiten := {}
		for i in edges.size():
			if keys[i] != null and seen[keys[i]] != 3:
				seiten[edges[i][0]] = (seiten.get(edges[i][0], 0) as int) | seen[keys[i]]
		var ecken := {}
		for i in edges.size():
			if keys[i] != null and seen[keys[i]] != 3 and seiten[edges[i][0]] == 3:
				for p: Vector3 in [edges[i][1], edges[i][2]]:
					ecken[[edges[i][0], Vector3i((p / snap).round())]] = p
		if ecken.is_empty() or ecken.size() > 500:
			return edges
		var je_teil := {}
		for key: Array in ecken:
			if not je_teil.has(key[0]):
				je_teil[key[0]] = PackedVector3Array()
			je_teil[key[0]].push_back(ecken[key])
		var out := []
		var geteilt := false
		for i in edges.size():
			var e: Array = edges[i]
			if keys[i] == null or seen[keys[i]] == 3 or not je_teil.has(e[0]):
				out.push_back(e)
				continue
			var a: Vector3 = e[1]
			var b: Vector3 = e[2]
			var l := a.distance_to(b)
			var d := (b - a) / maxf(l, 1e-9)
			var orte := []
			for p: Vector3 in je_teil[e[0]]:
				var t := d.dot(p - a)
				if t > snap * 1.5 and t < l - snap * 1.5 and (a + d * t).distance_squared_to(p) < snap * snap * 4.0:
					orte.push_back([t, p])
			if orte.is_empty():
				out.push_back(e)
				continue
			geteilt = true
			orte.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
			orte.push_back([l, b])
			for q: Array in orte:
				if a.distance_to(q[1]) > snap:
					out.push_back([e[0], a, q[1], e[3], e[4]])
				a = q[1]
		edges = out
		if not geteilt:
			break
	return edges


static func _weichen(back: Dictionary, key: Array, weg: Vector3) -> void:
	var had: Vector3 = back.get(key, Vector3.ZERO)
	if had.dot(weg) < weg.length_squared() * 0.5:
		back[key] = had + weg


## Stossen zwei Schnittflaechen im Winkel aneinander, ruecken beide um die Fuge zurueck. Ihre gemeinsame Kante muss mit,
## sonst steht am Stueck ein Grat ueber und in der Ecke des Lochs klafft ein Spalt.
static func _ecken(parts: Array, gruppen: Array, kerf: float, eps: float, fugen := {}) -> void:
	var snap := eps * 6.0
	for o: Dictionary in parts:
		if not o.has("kappen"):
			continue
		var kappen: Array = o.kappen
		o.erase("kappen")
		var seite := {} # Ebene -> auf welcher Seite das Teil liegt, 0 = auf beiden
		for q: Array in kappen:
			seite[q[0]] = q[1] if not seite.has(q[0]) or seite[q[0]] == q[1] else 0.0
		var v: PackedVector3Array = o.v
		for q: Array in kappen:
			var n: Vector3 = gruppen[q[0]][0].n
			var eigen := n * (q[1] as float) * (fugen.get([q[0], q[1]], kerf) as float)
			var nachbarn := []
			for j: int in seite:
				if j == q[0] or seite[j] == 0.0 or absf(n.dot(gruppen[j][0].n)) > 0.97:
					continue
				var nah := false
				for a: Dictionary in gruppen[q[0]]:
					for b: Dictionary in gruppen[j]:
						nah = nah or (a.box as AABB).grow(kerf).intersects((b.box as AABB).grow(kerf))
				if nah:
					nachbarn.push_back(j)
			if nachbarn.is_empty():
				continue
			for i in range(q[2], q[3]):
				var p := v[i] - eigen
				var weg := Vector3.ZERO
				for j: int in nachbarn:
					var m: Vector3 = gruppen[j][0].n
					if absf(m.dot(p) - (gruppen[j][0].d as float)) > snap * 3.0:
						continue
					for b: Dictionary in gruppen[j]:
						if in_quad(b, p, kerf * 2.0):
							weg += m * (seite[j] as float) * (fugen.get([j, seite[j]], kerf) as float)
							break
				if weg != Vector3.ZERO:
					v[i] += weg
		o.v = v


## Schnittgerade zweier Schnittebenen und der Abschnitt, den beide Bahnen wirklich erreichen: [Punkt, Richtung, von, bis]
static func _linie(a: Array, b: Array) -> Array:
	var n1: Vector3 = a[0].n
	var n2: Vector3 = b[0].n
	var d := n1.cross(n2)
	var l := d.length()
	var p := Vector3.ZERO
	var dir := Vector3.ZERO
	if l > 0.002:
		dir = d / l
		p = (n2.cross(d) * (a[0].d as float) + d.cross(n1) * (b[0].d as float)) / (l * l)
	else: # fast dieselbe Ebene: der Knick liegt am gemeinsamen Strahl
		var bd := INF
		for x: Dictionary in a:
			for y: Dictionary in b:
				for q: Array in [[x.q[0], x.q[1], y.q[3], y.q[2]], [x.q[3], x.q[2], y.q[0], y.q[1]]]:
					var weit := (q[0] as Vector3).distance_to(q[2]) + (q[1] as Vector3).distance_to(q[3])
					if weit < bd:
						bd = weit
						p = q[0]
						dir = ((q[1] - q[0]) as Vector3).normalized()
	var von := -INF
	var bis := INF
	for liste: Array in [a, b]:
		var lo := INF
		var hi := -INF
		for x: Dictionary in liste:
			var t0 := -INF
			var t1 := INF
			var gross := ((x.q[1] - x.q[0]) as Vector3).length()
			for k in 4:
				var q: Vector3 = x.q[k]
				var e: Vector3 = (x.q[(k + 1) % 4] as Vector3) - q
				if e.length() < 1e-7:
					continue
				var m := (x.n as Vector3).cross(e) / e.length()
				var f := m.dot(p - q) + gross * 0.004
				var s := m.dot(dir)
				if absf(s) < 1e-6:
					if f < 0.0:
						t1 = -INF
				elif s > 0.0:
					t0 = maxf(t0, -f / s)
				else:
					t1 = minf(t1, -f / s)
			if t0 < t1:
				lo = minf(lo, t0)
				hi = maxf(hi, t1)
		if lo < hi:
			von = maxf(von, lo)
			bis = minf(bis, hi)
	return [p, dir, von, bis] if von < bis and is_finite(von) and is_finite(bis) else []


## Liegt gleich hinter p in Richtung d Material? Zaehlt, wie oft der Weg nach draussen Flaechen durchstoesst.
static func _massiv(ganz: PackedVector3Array, p: Vector3, d: Vector3, eps: float) -> bool:
	var dir := (d + Vector3(0.0013, 0.0021, -0.0017)).normalized()
	var o := p + d * eps * 60.0
	var wind := 0
	for t in range(0, ganz.size(), 3):
		if Geometry3D.ray_intersects_triangle(o, dir, ganz[t], ganz[t + 1], ganz[t + 2]) != null:
			wind += 1 if (ganz[t + 2] - ganz[t]).cross(ganz[t + 1] - ganz[t]).dot(dir) > 0.0 else -1
	return wind > 0


## Der Umriss einer Schnittflaeche ist dort offen, wo die Bahn auf eine andere Ebene abknickt. Alle offenen Enden an einem
## Knick liegen auf der Schnittgeraden beider Ebenen; an ihr entlang wechseln sich Eintritt und Austritt ab. Fehlt der
## Austritt, reicht das Material tiefer als der Strahl: dann endet die Flaeche an der Strahlspitze.
static func _schliessen(segs: Dictionary, k: int, side: float, gruppen: Array, linien: Dictionary, haupt: int, ganz: PackedVector3Array, ux: Vector3, uy: Vector3, snap: float, paare: Variant, boden: Array) -> void:
	var n: Vector3 = gruppen[k][0].n
	var fuss := n * (gruppen[k][0].d as float)
	var rest := {}
	var je_linie := {}
	var weiter := {} # [Teil, Ecke, Richtung] -> naechste Ecke des Umrisses
	# Nur Ebenen, deren Bahn in der Naehe liegt: eine freihaendige Linie hat schnell hundert davon
	var hier: AABB = gruppen[k][0].box
	for w: Dictionary in gruppen[k]:
		hier = hier.merge(w.box)
	hier = hier.grow(snap * 80.0 + hier.get_longest_axis_size() * 0.01)
	var andere := PackedInt32Array()
	for j in gruppen.size():
		if j != k and not gruppen[j].is_empty() and gruppen[j].any(func(w: Dictionary) -> bool: return hier.intersects(w.box)):
			andere.push_back(j)
	for part: int in segs:
		rest[part] = []
		var bal := {}
		for s: Array in segs[part]:
			weiter[[part, Vector2i((s[0] / snap).round()), 1]] = s[1]
			weiter[[part, Vector2i((s[1] / snap).round()), -1]] = s[0]
			for q: Array in [[s[0], -1, s[1]], [s[1], 1, s[0]]]:
				var key := Vector2i((q[0] / snap).round())
				var had: Array = bal.get(key, [0, q[0], q[2]])
				bal[key] = [had[0] + q[1], q[0], q[2]]
		for key: Vector2i in bal:
			var q: Array = bal[key]
			for i in absi(q[0]):
				var p3 := ux * (q[1] as Vector2).x + uy * (q[1] as Vector2).y + fuss
				var am := -1
				var nah := snap * 1.5
				for j in andere:
					var weit := absf((gruppen[j][0].n as Vector3).dot(p3) - (gruppen[j][0].d as float))
					if weit < nah:
						var g := [mini(j, k), maxi(j, k)]
						if not linien.has(g):
							linien[g] = _linie(gruppen[g[0]], gruppen[g[1]])
						var l: Array = linien[g]
						if l.is_empty():
							continue
						var wo := (l[1] as Vector3).dot(p3 - l[0])
						if wo < l[2] - snap * 60.0 or wo > l[3] + snap * 60.0:
							continue
						nah = weit
						am = j
				var ev := [0.0, signi(q[0]), part, q[1], q[2], p3]
				if am < 0:
					rest[part].push_back(ev)
					continue
				var l: Array = linien[[mini(am, k), maxi(am, k)]]
				ev[0] = (l[1] as Vector3).dot(p3 - l[0])
				if not je_linie.has(am):
					je_linie[am] = []
				je_linie[am].push_back(ev)
	var aus := {}
	var ein := {}
	var uebrig := [] # [Ereignis, Schnittgerade, Laufrichtung]
	for j: int in je_linie:
		var l: Array = linien[[mini(j, k), maxi(j, k)]]
		var dir := Vector2(ux.dot(l[1]), uy.dot(l[1]))
		# An derselben Geraden koennen Stuecke von beiden Seiten liegen. Jede Seite wird fuer sich verbunden,
		# sonst gelten zwei Nachbarn als Vorder- und Rueckseite eines Kerns.
		var links := 0.0
		var lage := []
		for e: Array in je_linie[j]: # dem Umriss folgen, bis er die Gerade klar verlaesst
			var p: Vector2 = e[4]
			for schritt in 24:
				if absf(dir.cross(p - e[3])) > snap * 30.0:
					break
				var q: Variant = weiter.get([e[2], Vector2i((p / snap).round()), -e[1]])
				if q == null:
					break
				p = q
			lage.push_back(dir.cross(p - e[3]))
			links += signf(lage[-1])
		# In einer Kurve knickt die Bahn nur wenig, dort liegt nie auf beiden Seiten etwas: die Mehrheit entscheidet
		var kurve := absf(n.dot(gruppen[j][0].n)) > 0.9
		var seiten := {1.0: [], -1.0: []}
		for i in lage.size():
			var x: float = lage[i] if absf(lage[i]) > snap * 3.0 and not kurve else links
			seiten[1.0 if x >= 0.0 else -1.0].push_back(je_linie[j][i])
		for lauf: float in seiten: # so herum liegt das Material links
			var liste: Array = seiten[lauf]
			liste.sort_custom(func(a: Array, b: Array) -> bool: return a[0] * lauf < b[0] * lauf)
			var stapel := []
			var offen := []
			for e: Array in liste:
				if e[1] > 0:
					stapel.push_back(e)
					continue
				var wer := stapel.size() - 1
				for i in stapel.size():
					if stapel[i][2] == e[2]:
						wer = i
				if wer < 0:
					offen.push_back(e)
					continue
				var o: Array = stapel[wer]
				stapel.remove_at(wer)
				if o[2] == e[2]:
					if (o[3] as Vector2).distance_squared_to(e[3]) > snap * snap:
						segs[o[2]].push_back([o[3], e[3]])
				elif paare != null:
					(paare as Array).push_back([o[2], e[2]])
				else: # die Rueckseite gehoert noch zum Rest: der Kern endet genau dort
					segs[o[2]].push_back([o[3], e[3]])
					_merken(aus, o[2], [e[3], e[5]])
					_merken(ein, e[2], [e[3], e[5]])
			for e: Array in stapel + offen:
				uebrig.push_back([e, l, (l[1] as Vector3) * (lauf if e[1] > 0 else -lauf)])
	# Dicht beieinander liegende Knicke: vorn endet der Umriss am einen, hinten am andern. Was sich in Strahlrichtung
	# gegenueberliegt, gehoert zusammen.
	for i in uebrig.size():
		var e: Array = uebrig[i][0]
		if e[1] <= 0:
			continue
		var best := -1
		var bd := INF
		for j in uebrig.size():
			var f: Array = uebrig[j][0]
			if f[1] >= 0 or f[2] != e[2] and paare == null:
				continue
			var weg: Vector3 = f[5] - e[5]
			var weit := weg.length()
			if weit < bd and weit > snap and weg.dot(uebrig[i][2]) > weit * 0.94:
				bd = weit
				best = j
		if best >= 0:
			var f: Array = uebrig[best][0]
			if f[2] == e[2]:
				segs[e[2]].push_back([e[3], f[3]])
			elif paare != null:
				(paare as Array).push_back([e[2], f[2]])
			e[1] = 0
			f[1] = 0
	if paare != null:
		return
	for q: Array in uebrig:
		var e: Array = q[0]
		if e[1] == 0:
			continue
		var l: Array = q[1]
		var d: Vector3 = q[2]
		var ende: float = l[3] if d.dot(l[1]) > 0.0 else l[2]
		var tief := (ende - (e[0] as float)) * signf(d.dot(l[1]))
		var p3: Vector3 = (l[0] as Vector3) + (l[1] as Vector3) * ende
		# nur wenn die Strahlspitze wirklich im Material steckt, endet der Schnitt dort blind
		if tief < snap * 4.0 or not _massiv(ganz, e[5], d, snap / 6.0) or not _massiv(ganz, p3, d, 0.0) or not _massiv(ganz, p3, -d, 0.0):
			rest[e[2]].push_back(e)
			continue
		var p2 := Vector2(ux.dot(p3), uy.dot(p3))
		segs[e[2]].push_back([e[3], p2] if e[1] > 0 else [p2, e[3]])
		_merken(aus if e[1] > 0 else ein, e[2], [p2, p3])
	for part: int in segs:
		var a: Array = aus.get(part, [])
		var b: Array = ein.get(part, [])
		while a.size() and b.size():
			var q: Array = a.pop_back()
			var bi := 0
			for i in b.size():
				if (q[0] as Vector2).distance_squared_to(b[i][0]) < (q[0] as Vector2).distance_squared_to(b[bi][0]):
					bi = i
			var z: Array = b[bi]
			b.remove_at(bi)
			segs[part].push_back([q[0], z[0]])
			boden.push_back([part, q[1], z[1], n * side] if side > 0.0 else [part, z[1], q[1], n * side])
		for q: Array in a:
			rest[part].push_back([0.0, 1, part, q[0]])
		for q: Array in b:
			rest[part].push_back([0.0, -1, part, q[0]])
		# uebrig bleibt, was an keinem Knick liegt: mit dem naechsten Punkt verbinden
		var liste: Array = rest[part]
		for e: Array in liste:
			if e[1] <= 0:
				continue
			var bi := -1
			var bd := INF
			for i in liste.size():
				if liste[i][1] < 0:
					var d := (e[3] as Vector2).distance_squared_to(liste[i][3])
					if d < bd:
						bd = d
						bi = i
			if bi >= 0:
				if bd > snap * snap:
					segs[part].push_back([e[3], liste[bi][3]])
				liste[bi][1] = 0


static func _merken(in_: Dictionary, part: int, was: Array) -> void:
	if not in_.has(part):
		in_[part] = []
	in_[part].push_back(was)


## Grund eines Schnitts, der nicht durchgeht: die Kanten an der Strahlspitze zu Ringen legen und fuellen.
static func _boeden(parts: Array, boden: Array, now: float, eps: float, back: Dictionary) -> void:
	var snap := eps * 6.0
	var fuge := {}
	for e: Array in boden: # an jeder Ecke stossen zwei Schnittflaechen zusammen, beide weichen zurueck
		for p: Vector3 in [e[1], e[2]]:
			_weichen(fuge, [e[0], Vector3i((p / (snap * 20.0)).round())], e[3] * minf(0.006, eps * 1200.0) if back.size() else Vector3.ZERO)
	# Kanten zu Ketten verbinden, offene Ketten desselben Teils mit dem naechsten Anfang schliessen
	var offen := boden.duplicate()
	var ketten := []
	while offen.size():
		var e: Array = offen.pop_back()
		var kette := [e[1], e[2]]
		var weiter := true
		while weiter:
			weiter = false
			for i in offen.size():
				if offen[i][0] != e[0]:
					continue
				if (offen[i][1] as Vector3).distance_to(kette[-1]) < snap * 20.0:
					kette.push_back(offen[i][2])
				elif (offen[i][2] as Vector3).distance_to(kette[0]) < snap * 20.0:
					kette.push_front(offen[i][1])
				else:
					continue
				offen.remove_at(i)
				weiter = true
				break
		ketten.push_back([e[0], kette])
	var ringe := []
	while ketten.size():
		var k: Array = ketten.pop_back()
		while true:
			var ende: Vector3 = k[1][-1]
			var bd := ende.distance_to(k[1][0])
			var bi := -1
			for i in ketten.size():
				if ketten[i][0] == k[0] and ende.distance_to(ketten[i][1][0]) < bd:
					bd = ende.distance_to(ketten[i][1][0])
					bi = i
			if bi < 0:
				break
			(k[1] as Array).append_array(ketten[bi][1])
			ketten.remove_at(bi)
		ringe.push_back(k)
	for e: Array in ringe:
		var ring := PackedVector3Array()
		for p: Vector3 in e[1]:
			if ring.is_empty() or ring[-1].distance_to(p) > snap * 20.0:
				ring.push_back(p)
		if ring.size() > 1 and ring[0].distance_to(ring[-1]) < snap * 20.0:
			ring.remove_at(ring.size() - 1)
		if ring.size() < 3:
			continue
		var c := Vector3.ZERO
		for i in ring.size():
			ring[i] += fuge.get([e[0], Vector3i((ring[i] / (snap * 20.0)).round())], Vector3.ZERO)
			c += ring[i] / ring.size()
		var nn := Vector3.ZERO
		for i in ring.size():
			nn += (ring[i] - c).cross(ring[(i + 1) % ring.size()] - c)
		if nn.length_squared() < 1e-14:
			continue
		nn = nn.normalized()
		var ux := MeshKit.basis_y(nn).x
		var uy := nn.cross(ux)
		var flach := PackedVector2Array()
		for p in ring:
			flach.push_back(Vector2(ux.dot(p - c), uy.dot(p - c)))
		var tri := Geometry2D.triangulate_polygon(flach)
		var o: Dictionary = parts[e[0]]
		if tri.is_empty(): # verschlungener Ring: Faecher um die Mitte
			for i in ring.size():
				_boden_tri(o, c, ring[i], ring[(i + 1) % ring.size()], nn, now)
		for i in range(0, tri.size(), 3):
			_boden_tri(o, ring[tri[i]], ring[tri[i + 1]], ring[tri[i + 2]], nn, now)


static func _boden_tri(o: Dictionary, a: Vector3, b: Vector3, c: Vector3, nn: Vector3, now: float) -> void:
	var g := (b - a).cross(c - a)
	if g.length_squared() < 1e-20:
		return
	for q: Vector3 in ([a, c, b] if g.dot(nn) > 0.0 else [a, b, c]):
		o.v.push_back(q)
		o.n.push_back(nn)
		o.c.push_back(Color(0.23, 0.24, 0.26))
		o.uv.push_back(Vector2(CAP, 0))
		o.uv2.push_back(Vector2(now, 0.6))


static func _cap_tri(o: Dictionary, base: Vector3, ux: Vector3, uy: Vector3, a: Vector2, b: Vector2, c: Vector2, nn: Vector3, now: float) -> void:
	var p := [base + ux * a.x + uy * a.y, base + ux * b.x + uy * b.y, base + ux * c.x + uy * c.y]
	var g: Vector3 = (p[1] - p[0]).cross(p[2] - p[0])
	if g.length_squared() < 1e-20:
		return
	if g.dot(nn) > 0.0:
		p = [p[0], p[2], p[1]]
	for q: Vector3 in p:
		o.v.push_back(q)
		o.n.push_back(nn)
		o.c.push_back(Color(0.23, 0.24, 0.26))
		o.uv.push_back(Vector2(CAP, 0))
		o.uv2.push_back(Vector2(now, 0.6))


## Fuellt gerichtete Kanten streifenweise (Windungszahl), mit Loechern und ineinander steckenden Koerpern.
static func fill(seg: Array, snap: float, einzeln := false) -> Array:
	# Kanten nach Unterkante sortiert, von unten nach oben durchgehen: nur die gerade aktiven pruefen
	var es := []
	var ys := PackedFloat64Array()
	for s: Array in seg:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		if absf(a.y - b.y) < snap * 0.01:
			continue
		var dn := 1.0 if b.y > a.y else -1.0
		var lo := a if dn > 0.0 else b
		var hi := b if dn > 0.0 else a
		es.push_back([lo.y, hi.y, lo.x, (hi.x - lo.x) / (hi.y - lo.y), int(-dn)])
		ys.push_back(lo.y)
		ys.push_back(hi.y)
	if es.is_empty():
		return []
	es.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	for i in es.size():
		es[i].push_back(i)
	ys.sort()
	var out := []
	var letzte := {} # [linke, rechte Kante] -> Streifen der Zeile davor: liegt der naechste zwischen denselben Kanten, waechst er einfach weiter
	var act := []
	var next := 0
	var y0 := ys[0]
	for yi in range(1, ys.size()):
		var y1 := ys[yi]
		if y1 - y0 < snap * 0.5:
			continue
		var ym := (y0 + y1) * 0.5
		while next < es.size() and es[next][0] < ym:
			act.push_back(es[next])
			next += 1
		var keep := []
		var hit := []
		for e: Array in act:
			if e[1] > ym:
				keep.push_back(e)
				var x: float = e[2]
				var m: float = e[3]
				var l: float = e[0]
				hit.push_back([x + (ym - l) * m, x + (y0 - l) * m, x + (y1 - l) * m, e[4], e[5]])
		act = keep
		hit.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		var wind := 0
		var zeile := {}
		for i in hit.size() - 1:
			wind += hit[i][3]
			if wind > 0 and hit[i + 1][0] - hit[i][0] > snap * 0.2:
				# Stecken Koerper ineinander, bekommt jeder seinen Deckel. Sonst geht die Rechnung beim naechsten Schnitt nicht auf.
				for mal in (mini(wind, 4) if einzeln else 1):
					var key := Vector3i(hit[i][4], hit[i + 1][4], mal)
					var z: Array = letzte.get(key, [])
					if z.is_empty():
						z = [Vector2(hit[i][1], y0), Vector2(hit[i + 1][1], y0), Vector2.ZERO, Vector2.ZERO]
						out.push_back(z)
					z[2] = Vector2(hit[i + 1][2], y1)
					z[3] = Vector2(hit[i][2], y1)
					zeile[key] = z
		letzte = zeile
		y0 = y1
	return out


## Gitter fuer ein abgetrenntes Stueck: seine Zellen samt schon gekappter Verbindungen, dazu neue Zellen auf der Schnittflaeche.
static func inherit(g: Dictionary, comp: PackedInt32Array, part: int, s: Dictionary, ws: Array, pace: Pace = null) -> Dictionary:
	var cell: float = g.cell
	var o: Vector3 = g.o
	var ids := {}
	var p := PackedVector3Array()
	var to := PackedInt32Array()
	to.resize(comp.size())
	to.fill(-1)
	for i in comp.size():
		if comp[i] == part:
			to[i] = p.size()
			p.push_back(g.p[i])
	for c: Vector3i in g.ids:
		var i: int = to[g.ids[c]]
		if i >= 0:
			ids[c] = i
	var ea := PackedInt32Array()
	var eb := PackedInt32Array()
	var off := PackedByteArray()
	var ga: PackedInt32Array = g.ea
	var gb: PackedInt32Array = g.eb
	var go: PackedByteArray = g.off
	for k in ga.size():
		if pace and k % 256 == 0 and pace.due():
			await pace.rest()
		if to[ga[k]] >= 0 and to[gb[k]] >= 0:
			ea.push_back(to[ga[k]])
			eb.push_back(to[gb[k]])
			off.push_back(go[k])
	# Schnittflaechen haben noch keine Zellen
	var v: PackedVector3Array = s.v
	var uv: PackedVector2Array = s.uv
	var nn: PackedVector3Array = s.n
	var fresh := []
	for t in range(0, v.size(), 3):
		if pace and t % 48 == 0 and pace.due():
			await pace.rest()
		if uv[t].x < 3.5:
			continue
		var inward := nn[t] * cell * 0.15
		for q in samples(v[t] - inward, v[t + 1] - inward, v[t + 2] - inward, cell * 0.7):
			var c := Vector3i(((q - o) / cell).floor())
			if not ids.has(c):
				ids[c] = p.size()
				p.push_back(q)
				fresh.push_back(c)
	# nur angefangene Schnitte bleiben: solche, die im Stueck noch etwas getrennt halten
	var open_ := []
	for w: Dictionary in ws:
		for k in off.size():
			if pace and k % 256 == 0 and pace.due():
				await pace.rest()
			if off[k] and crosses(w, p[ea[k]], p[eb[k]], cell * 0.1):
				open_.push_back(w)
				break
	s["open"] = open_
	var first := p.size() - fresh.size()
	for c: Vector3i in fresh:
		if pace and ids[c] % 8 == 0 and pace.due():
			await pace.rest()
		var i: int = ids[c]
		for x in range(-1, 2):
			for y in range(-1, 2):
				for z in range(-1, 2):
					var j: int = ids.get(c + Vector3i(x, y, z), -1)
					if j < 0 or j == i or (j >= first and j < i):
						continue
					var cut := 0
					for w: Dictionary in open_:
						if crosses(w, p[i], p[j]):
							cut = 1
							break
					ea.push_back(i)
					eb.push_back(j)
					off.push_back(cut)
	return {"cell": cell, "reach": maxf(g.reach, cell * 2.6), "o": o, "ids": ids, "p": p, "ea": ea, "eb": eb, "off": off, "box": g.box}


## Gitter mitskalieren und verschieben (gleichmaessige Skalierung).
static func moved(g: Dictionary, scl: float, shift: Vector3) -> Dictionary:
	var p: PackedVector3Array = g.p
	for i in p.size():
		p[i] = p[i] * scl - shift
	g.p = p
	g.o = (g.o as Vector3) * scl - shift
	g.cell = g.cell * scl
	g.reach = g.reach * scl
	g.box = AABB((g.box as AABB).position * scl - shift, (g.box as AABB).size * scl)
	return g


## Strahlstueck zwischen zwei Stellungen als Keil. c0/c1: Teil des Strahls nahe am Koerper, bestimmt die Ebene.
static func sweep(a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3, c0: Array, c1: Array, more: float, plane := {}) -> Dictionary:
	# Dreht sich das Teil im Strahl, laufen die Enden gegeneinander: dann zaehlt das Ende, das sich weiter bewegt
	var weg := weite(c0, c1)
	var n := ((c0[1] - c0[0]) as Vector3).normalized().cross(weg)
	if n.length_squared() < 1e-14:
		return {}
	n = n.normalized()
	var d := n.dot((c0[0] + c0[1] + c1[0] + c1[1]) * 0.25)
	if plane.size():
		n = plane.n
		d = plane.d
	var dir := weg.normalized() * more
	return _viereck(n, d, [a0 - dir, b0 - dir, b1 + dir, a1 + dir])


## Bewegung des Strahls am Koerper zwischen zwei Stellungen.
static func weite(c0: Array, c1: Array) -> Vector3:
	var u: Vector3 = c1[0] - c0[0]
	var v: Vector3 = c1[1] - c0[1]
	if u.dot(v) >= 0.0:
		return (u + v) * 0.5
	return u if u.length_squared() > v.length_squared() else v


static func _viereck(n: Vector3, d: float, ecken: Array) -> Dictionary:
	var q := []
	for p: Vector3 in ecken:
		q.push_back(p - n * (n.dot(p) - d))
	var box := AABB(q[0], Vector3.ZERO).expand(q[1]).expand(q[2]).expand(q[3])
	var um := Vector3.ZERO # Umlaufsinn ueber die Flaeche, auch wenn zwei Ecken zusammenfallen
	for k in 4:
		um += (q[k] as Vector3 - q[0]).cross(q[(k + 1) % 4] - q[0])
	if n.dot(um) < 0.0:
		n = -n
		d = -d
	return {"n": n, "d": d, "q": q, "box": box}


## Dieselbe Bahn, am Ende um dieses Stueck verlaengert.
static func laenger(w: Dictionary, weit: float) -> Dictionary:
	var q: Array = w.q
	var weg := ((q[2] - q[1]) as Vector3) + ((q[3] - q[0]) as Vector3)
	if weg.length() < 1e-6:
		return w
	weg = weg.normalized() * weit
	var x := w.duplicate()
	x.q = [q[0], q[1], q[2] + weg, q[3] + weg]
	x.box = (w.box as AABB).expand(q[2] + weg).expand(q[3] + weg)
	return x


## Kreuzen sich Anfang und Ende der Bahn (das Teil dreht sich um einen Punkt auf dem Strahl), sind es zwei Dreiecke.
static func teilen(w: Dictionary, more: float) -> Array:
	var q: Array = w.q
	var n: Vector3 = w.n
	var e: Vector3 = q[1] - q[0]
	var f: Vector3 = q[2] - q[3]
	var nenner := n.dot(e.cross(f))
	if absf(nenner) < 1e-9:
		return [w]
	var t := n.dot((q[3] - q[0] as Vector3).cross(f)) / nenner
	var u := n.dot((q[3] - q[0] as Vector3).cross(e)) / nenner
	if t < 0.02 or t > 0.98 or u < 0.02 or u > 0.98:
		return [w]
	var x: Vector3 = q[0] + e * t
	var out := []
	for h: Array in [[q[0], x, q[3]], [q[1], x, q[2]]]:
		var weg := ((h[2] - h[0]) as Vector3).normalized() * more
		var spitz := x + (x - (h[0] + h[2]) * 0.5 as Vector3).normalized() * more * 2.5 # ueber den Drehpunkt hinaus, sonst bleibt dort ein Zapfen
		out.push_back(_viereck(n, w.d, [h[0] - weg, spitz - weg, spitz + weg, h[2] + weg]))
	return out


## Macht aus rohen Teilen fertige Stuecke: skaliert, zentriert, mit Huelle, Volumen und Ausdehnung.
static func finish(parts: Array, scl: Vector3, recenter: Array, pace: Pace = null) -> void:
	for k in parts.size():
		var o: Dictionary = parts[k]
		var v: PackedVector3Array = o.v
		if scl != Vector3.ONE:
			for i in v.size():
				v[i] *= scl
		var box := AABB(v[0], Vector3.ZERO) if v.size() else AABB()
		for p in v:
			box = box.expand(p)
		var c := box.get_center() if recenter[k] else Vector3.ZERO
		if recenter[k]:
			for i in v.size():
				v[i] -= c
		o.v = v
		o.center = c
		o.box = box
		if pace and pace.due():
			await pace.rest()
		o.vol = volume(v)
		if pace and pace.due():
			await pace.rest()
		o.hull = hull_points(v) if v.size() else PackedVector3Array()
		o.forms = await blocks(v, box, o.hull, pace) if v.size() else []


## Ein fertiges Stueck auf seine Mitte schieben, ohne Volumen und Huelle neu zu rechnen.
static func recentre(o: Dictionary) -> void:
	var c := (o.box as AABB).get_center()
	var t := Transform3D(Basis.IDENTITY, -c)
	o.v = t * (o.v as PackedVector3Array)
	o.hull = t * (o.hull as PackedVector3Array)
	o.forms = (o.forms as Array).map(func(q: PackedVector3Array) -> PackedVector3Array: return t * q)
	o.center = c


# --- Masse und Form --------------------------------------------------------------------------

static func volume(v: PackedVector3Array) -> float:
	var s := 0.0
	for t in range(0, v.size(), 3):
		s -= v[t].dot(v[t + 1].cross(v[t + 2]))
	return absf(s) / 6.0


## Wenige Randpunkte fuer eine konvexe Huelle.
static func hull_points(v: PackedVector3Array) -> PackedVector3Array:
	var dirs := PackedVector3Array()
	for i in 46:
		var y := 1.0 - 2.0 * (i + 0.5) / 46.0
		dirs.push_back(Vector3(cos(i * 2.39996) * sqrt(1.0 - y * y), y, sin(i * 2.39996) * sqrt(1.0 - y * y)))
	for d: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]:
		dirs.push_back(d)
	var best := PackedFloat32Array()
	best.resize(dirs.size())
	best.fill(-INF)
	var pts := PackedVector3Array()
	pts.resize(dirs.size())
	var step := maxi(1, v.size() / 6000)
	for i in range(0, v.size(), step):
		for k in dirs.size():
			var d := dirs[k].dot(v[i])
			if d > best[k]:
				best[k] = d
				pts[k] = v[i]
	return pts


## Genaue Form fuer Festes: das Netz selbst.
static func exact(v: PackedVector3Array) -> ConcavePolygonShape3D:
	var s := ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(v)
	return s


## Hohle, durchloecherte oder winklige Teile bekommen statt einer geschlossenen Huelle viele kleine:
## die Oberflaeche wird auf ein grobes Raster verteilt, jede belegte Zelle ergibt einen Block.
static func blocks(v: PackedVector3Array, box: AABB, hull: PackedVector3Array, pace: Pace = null) -> Array:
	var long := box.get_longest_axis_size()
	var room := box.size.x * box.size.y * box.size.z
	if long < 0.6 or room < 1e-6 or v.size() > 120000:
		return []
	var thick := box.get_shortest_axis_size() / long
	var c := long / (8.0 if thick < 0.12 else (6.0 if thick < 0.3 else 4.0))
	var n := Vector3i(clampi(ceili(box.size.x / c - 0.3), 1, 8), clampi(ceili(box.size.y / c - 0.3), 1, 8), clampi(ceili(box.size.z / c - 0.3), 1, 8))
	var d := box.size / Vector3(n)
	var pts := {}
	var nor := {}
	for t in range(0, v.size(), 3):
		if pace and t % 96 == 0 and pace.due():
			await pace.rest()
		var a := (v[t] - box.position) / d
		var b := (v[t + 1] - box.position) / d
		var e := (v[t + 2] - box.position) / d
		var lo := a.min(b).min(e)
		var hi := a.max(b).max(e)
		var i0 := Vector3i(clampi(floori(lo.x + 1e-4), 0, n.x - 1), clampi(floori(lo.y + 1e-4), 0, n.y - 1), clampi(floori(lo.z + 1e-4), 0, n.z - 1))
		var i1 := Vector3i(clampi(floori(hi.x - 1e-4), i0.x, n.x - 1), clampi(floori(hi.y - 1e-4), i0.y, n.y - 1), clampi(floori(hi.z - 1e-4), i0.z, n.z - 1))
		var m := (v[t + 2] - v[t]).cross(v[t + 1] - v[t])
		for x in range(i0.x, i1.x + 1):
			for y in range(i0.y, i1.y + 1):
				for z in range(i0.z, i1.z + 1):
					var key := x + 16 * (y + 16 * z)
					var poly := PackedVector3Array([a, b, e])
					if i0 != i1:
						poly = _inside(poly, Vector3(x, y, z))
						if poly.size() < 3:
							continue
					if not pts.has(key):
						pts[key] = PackedVector3Array()
						nor[key] = Vector3.ZERO
					pts[key].append_array(poly) # ohne Typ: eine Umwandlung waere eine Kopie
					nor[key] += m
	if not _hollow(pts, n, d, box, hull):
		return []
	var out := []
	for key: int in pts:
		var q: PackedVector3Array = pts[key]
		for i in q.size():
			q[i] = box.position + q[i] * d
		if q.size() > 40:
			q = hull_points(q)
		# hauchduenne Flicken brauchen etwas Fleisch nach innen
		var up: Vector3 = (nor[key] as Vector3).normalized()
		var thin := INF
		var far := -INF
		for p in q:
			thin = minf(thin, p.dot(up))
			far = maxf(far, p.dot(up))
		if up != Vector3.ZERO and far - thin < 0.02:
			for i in q.size():
				q.push_back(q[i] - up * 0.025)
		var b := AABB(q[0], Vector3.ZERO)
		for p in q:
			b = b.expand(p)
		var wide := 0.0 # Splitterdreiecke tragen nichts und ergeben keinen Koerper
		for i in range(1, q.size() - 1):
			wide = maxf(wide, (q[i] - q[0]).cross(q[i + 1] - q[0]).length())
		if wide > 0.0015:
			out.push_back(q)
	return out if out.size() > 1 else []


## Gibt es innerhalb der Huelle leere Zellen, in die man von aussen kommt? Sonst genuegt die Huelle.
static func _hollow(pts: Dictionary, n: Vector3i, d: Vector3, box: AABB, hull: PackedVector3Array) -> bool:
	var dirs := []
	for i in 26:
		var y := 1.0 - 2.0 * (i + 0.5) / 26.0
		var q := Vector3(cos(i * 2.39996) * sqrt(1.0 - y * y), y, sin(i * 2.39996) * sqrt(1.0 - y * y))
		var most := -INF
		for p in hull:
			most = maxf(most, q.dot(p))
		dirs.push_back([q, most])
	var todo: Array[Vector3i] = []
	var seen := {}
	for x in n.x:
		for y in n.y:
			for z in n.z:
				if (x == 0 or y == 0 or z == 0 or x == n.x - 1 or y == n.y - 1 or z == n.z - 1) and not pts.has(x + 16 * (y + 16 * z)):
					todo.push_back(Vector3i(x, y, z))
	while todo.size():
		var c: Vector3i = todo.pop_back()
		var key := c.x + 16 * (c.y + 16 * c.z)
		if seen.has(key):
			continue
		seen[key] = true
		var at := box.position + (Vector3(c) + Vector3.ONE * 0.5) * d
		var deep := true
		for q: Array in dirs:
			if (q[0] as Vector3).dot(at) > (q[1] as float) - (q[0] as Vector3).abs().dot(d) * 0.3:
				deep = false
				break
		if deep:
			return true
		for s: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			var e := c + s
			if e.x >= 0 and e.y >= 0 and e.z >= 0 and e.x < n.x and e.y < n.y and e.z < n.z and not pts.has(e.x + 16 * (e.y + 16 * e.z)):
				todo.push_back(e)
	return false


## Vieleck auf den Einheitswuerfel bei o beschneiden.
static func _inside(p: PackedVector3Array, o: Vector3) -> PackedVector3Array:
	for ax in 3:
		for s: float in [1.0, -1.0]:
			var lim := o[ax] if s > 0.0 else -(o[ax] + 1.0)
			var out := PackedVector3Array()
			for i in p.size():
				var a := p[i]
				var b := p[(i + 1) % p.size()]
				var da := a[ax] * s - lim
				var db := b[ax] * s - lim
				if da >= 0.0:
					out.push_back(a)
				if (da > 0.0 and db < 0.0) or (da < 0.0 and db > 0.0):
					out.push_back(a.lerp(b, da / (da - db)))
			p = out
			if p.size() < 3:
				return p
	return p

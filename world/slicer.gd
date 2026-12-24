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
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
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
	var todo := [tri]
	for w: Dictionary in ws:
		var n: Vector3 = w.n
		var d: float = w.d
		var box := (w.box as AABB).grow(eps * 40.0)
		var next := []
		for t: Array in todo:
			var s := [n.dot(t[0][0]) - d, n.dot(t[1][0]) - d, n.dot(t[2][0]) - d]
			for k in 3:
				if absf(s[k]) < eps:
					s[k] = 0.0
			var hi: float = maxf(s[0], maxf(s[1], s[2]))
			var lo: float = minf(s[0], minf(s[1], s[2]))
			if hi <= 0.0 or lo >= 0.0 or not box.intersects(AABB(t[0][0], Vector3.ZERO).expand(t[1][0]).expand(t[2][0]).grow(eps)):
				next.push_back(t)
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
				next.push_back(t)
				continue
			for poly: Array in [up, dn]:
				for k in range(1, poly.size() - 1):
					next.push_back([poly[0], poly[k], poly[k + 1]])
		todo = next
	return todo


## Trifft die Strecke a-b (auf der Ebene) das Viereck?
static func _touches(w: Dictionary, a: Vector3, b: Vector3, eps: float) -> bool:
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
			return false
		if fa < 0.0:
			t0 = maxf(t0, fa / (fa - fb))
		elif fb < 0.0:
			t1 = minf(t1, fa / (fa - fb))
	return t0 <= t1


static func _node_comp(g: Dictionary, comp: PackedInt32Array, ws: Array, p: Vector3) -> int:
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
	return comp[any] if any >= 0 else 0


## Kompletter Schnitt eines Koerpers. parts leer: er haengt noch zusammen.
static func cut_solid(s: Dictionary, g: Dictionary, ws: Array, now: float, kerf := 0.0, pace: Pace = null) -> Array:
	var comp := flood(g)
	var n := 0
	for k in comp:
		n = maxi(n, k + 1)
	if n < 2:
		return []
	var pick := func(p: Vector3, near: Array) -> int:
		return _node_comp(g, comp, near, p)
	return await divide(s, ws, n, pick, now, (g.box as AABB).get_longest_axis_size() * 1e-5, g, comp, kerf, 0, pace)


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
	for w: Dictionary in ws:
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
			var m := wn[k]
			var d := wd[k]
			var sa := m.dot(a) - d
			var sb := m.dot(b) - d
			var sc := m.dot(c) - d
			if (sa > margin and sb > margin and sc > margin) or (sa < -margin and sb < -margin and sc < -margin):
				continue
			if not wb[k].intersects(tb):
				continue
			if maxf(absf(sa), maxf(absf(sb), absf(sc))) < eps * 2.0:
				continue # liegt schon in dieser Ebene (fertige Schnittflaeche)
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
			plain[q].push_back(t)
			continue
		for f: Array in _shatter([_corner(s, t), _corner(s, t + 1), _corner(s, t + 2)], near, eps):
			var m: Vector3 = (f[0][0] + f[1][0] + f[2][0]) / 3.0
			var q: int = pick.call(m, near)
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
			for k in near.size():
				var nn := wn[ni[k]]
				var dd := wd[ni[k]]
				var side := nn.dot(m) - dd
				if absf(side) < eps * 0.2:
					continue
				for i in 3:
					var p0: Vector3 = f[i][0]
					var p1: Vector3 = f[(i + 1) % 3][0]
					if absf(nn.dot(p0) - dd) < eps * 2.0 and absf(nn.dot(p1) - dd) < eps * 2.0 and p0.distance_squared_to(p1) > eps * eps:
						edges[ni[k]].push_back([q, p0, p1, 1.0 if side > 0.0 else -1.0, fn])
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
	for k in ws.size():
		await _caps(parts, edges[k], ws[k], now, eps, kerf, back, kerf_from, pace)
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


## Schnittflaechen: Randkanten beider Seiten einsammeln, orientieren und fuellen.
static func _caps(parts: Array, edges: Array, w: Dictionary, now: float, eps: float, kerf := 0.0, back := {}, kerf_from := 0, pace: Pace = null) -> void:
	if edges.is_empty():
		return
	var n: Vector3 = w.n
	var ux := MeshKit.basis_y(n).x
	var uy := n.cross(ux)
	var snap := eps * 6.0
	# gleiche Kante auf beiden Seiten im selben Teil: dort ist nichts offen
	var seen := {}
	for e: Array in edges:
		var a := Vector3i((e[1] / snap).round())
		var b := Vector3i((e[2] / snap).round())
		var key := [e[0], a, b] if a < b else [e[0], b, a]
		var m: int = seen.get(key, 0)
		seen[key] = m | (1 if e[3] > 0.0 else 2)
	for part in parts.size():
		for side: float in [1.0, -1.0]:
			if pace and true and pace.due():
				await pace.rest()
			var seg := []
			for e: Array in edges:
				if e[0] != part or e[3] != side:
					continue
				var a := Vector3i((e[1] / snap).round())
				var b := Vector3i((e[2] / snap).round())
				if seen[[part, a, b] if a < b else [part, b, a]] == 3:
					continue
				var pa: Vector3 = e[1]
				var pb: Vector3 = e[2]
				if kerf > 0.0 and part >= kerf_from:
					for key: Array in [[part, a], [part, b]]:
						var had: Vector3 = back.get(key, Vector3.ZERO)
						if had.dot(n * side) < kerf * 0.5:
							back[key] = had + n * side * kerf
				# Material liegt links der Kante
				if n.cross(pb - pa).dot(e[4]) > 0.0:
					var h := pa
					pa = pb
					pb = h
				seg.push_back([Vector2(ux.dot(pa), uy.dot(pa)), Vector2(ux.dot(pb), uy.dot(pb))])
			if seg.size() < 2:
				continue
			_close(seg, snap)
			var base := n * ((w.d as float) + (side * kerf if part >= kerf_from else 0.0))
			var nn := -n * side
			var o: Dictionary = parts[part]
			for z: Array in fill(seg, snap):
				if pace and o.v.size() % 24 == 0 and pace.due():
					await pace.rest()
				_cap_tri(o, base, ux, uy, z[0], z[1], z[2], nn, now)
				_cap_tri(o, base, ux, uy, z[0], z[2], z[3], nn, now)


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


## Offene Enden (dort knickt der Schnitt auf den naechsten Keil) gerade verbinden.
static func _close(seg: Array, snap: float) -> void:
	var bal := {}
	for s: Array in seg:
		var a := Vector2i((s[0] / snap).round())
		var b := Vector2i((s[1] / snap).round())
		bal[a] = [bal.get(a, [0])[0] - 1, s[0]]
		bal[b] = [bal.get(b, [0])[0] + 1, s[1]]
	var ends := []
	var starts := []
	for k: Vector2i in bal:
		for i in absi(bal[k][0]):
			(ends if bal[k][0] > 0 else starts).push_back(bal[k][1])
	for e: Vector2 in ends:
		var bi := -1
		var bd := INF
		for i in starts.size():
			var d := e.distance_squared_to(starts[i])
			if d < bd:
				bd = d
				bi = i
		if bi >= 0:
			if bd > snap * snap:
				seg.push_back([e, starts[bi]])
			starts.remove_at(bi)


## Fuellt gerichtete Kanten streifenweise (Windungszahl), mit Loechern und ineinander steckenden Koerpern.
static func fill(seg: Array, snap: float) -> Array:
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
	ys.sort()
	var out := []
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
				hit.push_back([x + (ym - l) * m, x + (y0 - l) * m, x + (y1 - l) * m, e[4]])
		act = keep
		hit.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		var wind := 0
		for i in hit.size() - 1:
			wind += hit[i][3]
			if wind != 0 and hit[i + 1][0] - hit[i][0] > snap * 0.2:
				out.push_back([Vector2(hit[i][1], y0), Vector2(hit[i + 1][1], y0), Vector2(hit[i + 1][2], y1), Vector2(hit[i][2], y1)])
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
	var m0: Vector3 = (c0[0] + c0[1]) * 0.5
	var m1: Vector3 = (c1[0] + c1[1]) * 0.5
	var n := ((c0[1] - c0[0]) as Vector3).normalized().cross(m1 - m0)
	if n.length_squared() < 1e-14:
		return {}
	n = n.normalized()
	var d := n.dot((c0[0] + c0[1] + c1[0] + c1[1]) * 0.25)
	if plane.size():
		n = plane.n
		d = plane.d
	var dir := (m1 - m0).normalized() * more
	var q := []
	for p: Vector3 in [a0 - dir, b0 - dir, b1 + dir, a1 + dir]:
		q.push_back(p - n * (n.dot(p) - d))
	var box := AABB(q[0], Vector3.ZERO).expand(q[1]).expand(q[2]).expand(q[3])
	if n.cross(q[1] - q[0]).dot(((q[2] + q[3]) * 0.5) - q[0]) < 0.0:
		n = -n
		d = -d
	return {"n": n, "d": d, "q": q, "box": box}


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

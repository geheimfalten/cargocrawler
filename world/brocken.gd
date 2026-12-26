class_name Brocken
extends RefCounted
## Haengt ein Schnittstueck wirklich zusammen? Das Gitter in slicer.gd verbindet alles, was in benachbarten Zellen liegt, auch
## ueber Luft hinweg. Hier entscheidet die Oberflaeche selbst: Schalen (Dreiecke mit gemeinsamen Ecken) halten nur dann
## aneinander, wenn sie sich beruehren, durchdringen oder ineinander im Material stecken. Der Rest wird ein eigenes Stueck.
## Reine Rechenarbeit ohne Knoten, laeuft im Hintergrund.

static var aus := OS.has_environment("OHNE_BROCKEN") ## nur fuer Vergleichslaeufe
const KLEBT := 0.02              ## m: so weit darf eine Kleinigkeit (Aufschrift, Schraube) schweben und bleibt trotzdem am Teil


## Ordnet die Dreiecke aller Stuecke eines Schnitts neu und passt comp (Gitterzelle -> Stueck) an. Das Gitter irrt in beide
## Richtungen: Getrenntes haengt ueber Luft zusammen, und kleine Teile fallen ab, obwohl sie fest sitzen. Bleibt nur ein
## Brocken uebrig, ist nichts ab: dann kommt eine leere Liste zurueck. fuge: Abstand zweier Schnittflaechen
## Grosse Stuecke, die der Schnitt getrennt hat, kommen nie wieder zusammen, nur Reste unter einem Zehntel. nur_trennen: auch die nicht
static func ordnen(parts: Array, p: PackedVector3Array, comp: PackedInt32Array, lang: float, fuge: float, ws: Array, pace: Pace = null, nur_trennen := false) -> Array:
	if aus or parts.size() < 2:
		return parts
	var v := PackedVector3Array()
	var teil := PackedInt32Array()
	for k in parts.size():
		v.append_array(parts[k].v)
		var x := PackedInt32Array()
		x.resize((parts[k].v as PackedVector3Array).size() / 3)
		x.fill(k)
		teil.append_array(x)
	var mass := PackedFloat32Array()
	mass.resize(parts.size())
	var alle := 0.0
	for t in teil.size():
		var f := (v[t * 3 + 1] - v[t * 3]).cross(v[t * 3 + 2] - v[t * 3]).length()
		mass[teil[t]] += f
		alle += f
	var gross := PackedInt32Array()
	for k in parts.size():
		gross.push_back(k if nur_trennen or mass[k] > alle * 0.1 else -1)
	var q := await gruppen(v, lang, pace, fuge, teil, ws, gross)
	var g: PackedInt32Array = q[0]
	var n: int = q[1]
	if n < 2:
		return []
	# je altem Stueck: in welche Brocken geht es? Meist genau in einen, dann bleibt es, wie es ist
	var wohin := []
	for k in parts.size():
		wohin.push_back({})
	for i in g.size():
		wohin[teil[i]][g[i]] = true
	var glatt := parts.size() == n
	for x: Dictionary in wohin:
		glatt = glatt and x.size() < 2
	if glatt:
		return parts
	var neu := []
	for k in n:
		neu.push_back({"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "uv": PackedVector2Array(), "uv2": PackedVector2Array()})
	var ab := 0
	for k in parts.size():
		var t: Dictionary = parts[k]
		var m := (t.v as PackedVector3Array).size() / 3
		if wohin[k].size() == 1:
			var o: Dictionary = neu[wohin[k].keys()[0]]
			for key: String in ["v", "n", "c", "uv", "uv2"]:
				o[key].append_array(t[key])
		else:
			for i in m:
				if pace and i % 128 == 0 and pace.due():
					await pace.rest()
				var o: Dictionary = neu[g[ab + i]]
				for e in range(i * 3, i * 3 + 3):
					o.v.push_back(t.v[e])
					o.n.push_back(t.n[e])
					o.c.push_back(t.c[e])
					o.uv.push_back(t.uv[e])
					o.uv2.push_back(t.uv2[e])
		ab += m
	# Gitterzellen folgen dem naechsten Dreieck ihres alten Stuecks, wo dieses auf mehrere Brocken verteilt wurde
	var zelle := lang / 40.0
	var netz := {}
	for i in g.size():
		if wohin[teil[i]].size() < 2:
			continue
		if pace and i % 64 == 0 and pace.due():
			await pace.rest()
		for x in Slicer.samples(v[i * 3], v[i * 3 + 1], v[i * 3 + 2], zelle * 0.6):
			var c := Vector3i((x / zelle).floor())
			var f: Array = netz.get_or_add(c, [])
			if f.size() < 32:
				f.push_back([x, g[i], teil[i]])
	for i in comp.size():
		var k := comp[i]
		if wohin[k].size() < 2:
			comp[i] = wohin[k].keys()[0] if wohin[k].size() else 0
			continue
		var bd := INF
		var wer: int = wohin[k].keys()[0]
		var c := Vector3i((p[i] / zelle).floor())
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for dz in range(-1, 2):
					for x: Array in netz.get(c + Vector3i(dx, dy, dz), []):
						var d := (x[0] as Vector3).distance_squared_to(p[i])
						if x[2] == k and d < bd:
							bd = d
							wer = x[1]
		comp[i] = wer
	return neu


## [Brocken je Dreieck, Anzahl], der groesste ist Nummer 0. teil: Stueck je Dreieck, Kleinigkeiten kleben nur an ihrem eigenen.
static func gruppen(v: PackedVector3Array, lang: float, pace: Pace = null, fuge := INF, teil := PackedInt32Array(), ws := [], stuecke := PackedInt32Array()) -> Array:
	var eps := maxf(lang * 2e-5, 5e-5)
	var ids := {}
	var par := PackedInt32Array()
	var ecke := PackedInt32Array()
	ecke.resize(v.size() / 3)
	for t in ecke.size():
		if pace and t % 64 == 0 and pace.due():
			await pace.rest()
		var erst := -1
		for i in 3:
			var e := Vector3i((v[t * 3 + i] / eps).round())
			var c: Variant = e if teil.is_empty() else Vector4i(e.x, e.y, e.z, teil[t])
			var id: int = ids.get(c, -1)
			if id < 0:
				id = par.size()
				ids[c] = id
				par.push_back(id)
			while par[id] != id:
				par[id] = par[par[id]]
				id = par[id]
			if erst < 0:
				erst = id
			elif id != erst:
				par[id] = erst
		ecke[t] = erst
	var namen := {}
	var schale := PackedInt32Array()
	schale.resize(ecke.size())
	var kasten: Array[AABB] = []
	var tris: Array[PackedInt32Array] = []
	for t in ecke.size():
		var r := ecke[t]
		while par[r] != r:
			r = par[r]
		if not namen.has(r):
			namen[r] = namen.size()
			kasten.push_back(AABB(v[t * 3], Vector3.ZERO))
			tris.push_back(PackedInt32Array())
		var n: int = namen[r]
		schale[t] = n
		kasten[n] = kasten[n].expand(v[t * 3]).expand(v[t * 3 + 1]).expand(v[t * 3 + 2])
		tris[n].push_back(t)
	var n := kasten.size()
	if n == 1:
		return [schale, 1]
	var tol := minf(clampf(lang * 0.002, 0.0015, 0.004), fuge * 0.4) # sonst klebten beide Seiten des Schnitts gleich wieder zusammen
	var bund := PackedInt32Array(range(n))
	var haupt := PackedInt32Array() # Brocken -> das grosse Stueck, zu dem er gehoert, oder -1
	for a in n:
		haupt.push_back(stuecke[teil[tris[a][0]]] if stuecke.size() else -1)
	var mitte := PackedVector3Array()
	var halb := PackedVector3Array()
	mitte.resize(schale.size())
	halb.resize(schale.size())
	# Faecher: je Zelle die Dreiecke, nach Schalen getrennt. Nur was sich ein Fach teilt, kann sich beruehren.
	var fach := maxf(lang / 32.0, tol * 4.0)
	var faecher := {}
	var andere: Array[Array] = [] # Schale -> Kaesten der Schalen, die ihr nahe kommen
	for a in n:
		var ka := kasten[a].grow(tol)
		var l := []
		for b in n:
			if b != a and ka.intersects(kasten[b]):
				l.push_back(kasten[b].grow(tol))
		andere.push_back(l)
	for t in schale.size():
		if pace and t % 64 == 0 and pace.due():
			await pace.rest()
		var a := v[t * 3]
		var b := v[t * 3 + 1]
		var c := v[t * 3 + 2]
		var lo := a.min(b).min(c) - Vector3.ONE * tol
		var hi := a.max(b).max(c) + Vector3.ONE * tol
		mitte[t] = (lo + hi) * 0.5
		halb[t] = (hi - lo) * 0.5
		var kt := AABB(lo, hi - lo)
		var egal := true
		for x: AABB in andere[schale[t]]:
			if x.intersects(kt):
				egal = false
				break
		if egal:
			continue
		var u := Vector3i((lo / fach).floor())
		var o := Vector3i((hi / fach).floor())
		var viele := (o.x - u.x + 1) * (o.y - u.y + 1) * (o.z - u.z + 1) > 8
		var nn := (b - a).cross(c - a).normalized()
		for x in range(u.x, o.x + 1):
			for y in range(u.y, o.y + 1):
				for z in range(u.z, o.z + 1):
					if viele and absf(nn.dot((Vector3(x, y, z) + Vector3.ONE * 0.5) * fach - a)) > fach * 0.9: # schraeg daran vorbei
						continue
					var k := Vector3i(x, y, z)
					var f: Dictionary = faecher.get_or_add(k, {})
					if not f.has(schale[t]):
						f[schale[t]] = PackedInt32Array()
					f[schale[t]].push_back(t)
	var luft := fuge * 0.6 if fuge < INF else 0.0
	var ebenen := [] # Keile derselben Ebene zusammengefasst: [Normale, Abstand, Kasten]
	for w: Dictionary in ws:
		var da := false
		for e: Array in ebenen:
			if (e[0] as Vector3).is_equal_approx(w.n) and is_equal_approx(e[1], w.d):
				e[2] = (e[2] as AABB).merge((w.box as AABB).grow(fuge * 2.0))
				da = true
				break
		if not da:
			ebenen.push_back([w.n, w.d, (w.box as AABB).grow(fuge * 2.0)])
	# Schalen, die ganz auf einer Seite einer Schnittebene liegen: [kleinster, groesster Abstand] je Ebene
	var seiten: Array[PackedVector2Array] = []
	if not teil.is_empty():
		for a in n:
			var l := PackedVector2Array()
			for k in mini(ebenen.size(), 24):
				var e: Array = ebenen[k]
				var en: Vector3 = e[0]
				var lo := INF
				var hi := -INF
				for t in tris[a]:
					for i in range(t * 3, t * 3 + 3):
						var x := en.dot(v[i])
						lo = minf(lo, x)
						hi = maxf(hi, x)
				l.push_back(Vector2(lo - e[1], hi - e[1]))
				if pace and pace.due():
					await pace.rest()
			seiten.push_back(l)
	var fern := {} # Schalenpaare, zwischen denen ein Schnitt liegt
	var offen := n # so viele Brocken sind es noch
	var schritt := 0
	for k: Vector3i in faecher:
		if offen == 1:
			break
		var f: Dictionary = faecher[k]
		if f.size() < 2:
			continue
		var wer := f.keys()
		var nur := [] # Schnittebenen, die durch dieses Fach laufen
		var hier := AABB(Vector3(k) * fach, Vector3.ONE * fach).grow(luft)
		for e: Array in ebenen:
			if (e[2] as AABB).intersects(hier) and absf((e[0] as Vector3).dot(hier.get_center()) - e[1]) < fach + luft:
				nur.push_back(e)
		for x in wer.size():
			for y in range(x + 1, wer.size()):
				var ra := _wurzel(bund, wer[x])
				var rb := _wurzel(bund, wer[y])
				if ra == rb or haupt[ra] >= 0 and haupt[rb] >= 0 and haupt[ra] != haupt[rb] or not kasten[wer[x]].grow(tol).intersects(kasten[wer[y]]):
					continue
				if seiten.size() and teil[tris[wer[x]][0]] != teil[tris[wer[y]][0]]:
					var paar := Vector2i(wer[x], wer[y])
					if not fern.has(paar):
						var trennt := false
						var zone := kasten[wer[x]].grow(tol).intersection(kasten[wer[y]].grow(tol))
						for q in seiten[wer[x]].size():
							var sa := seiten[wer[x]][q]
							var sb := seiten[wer[y]][q]
							if (sa.y < luft and sb.x > -luft or sb.y < luft and sa.x > -luft) and (ebenen[q][2] as AABB).encloses(zone):
								trennt = true
								break
						fern[paar] = trennt
					if fern[paar]:
						continue
				var fest := false
				for ta: int in f[wer[x]]:
					var ma := mitte[ta]
					var ha := halb[ta]
					for tb: int in f[wer[y]]:
						var d := (ma - mitte[tb]).abs() - ha - halb[tb]
						if d.x < 0.0 and d.y < 0.0 and d.z < 0.0 and (nur.is_empty() or teil[ta] == teil[tb] or not _am_schnitt(v, ta * 3, tb * 3, nur, luft)) and _nah(v, ta * 3, tb * 3, tol, nur if nur.size() and teil[ta] != teil[tb] else [], fuge):
							fest = true
							break
					schritt += 1
					if pace and schritt % 16 == 0 and pace.due():
						await pace.rest()
					if fest:
						break
				if fest:
					bund[ra] = rb
					haupt[rb] = maxi(haupt[ra], haupt[rb])
					offen -= 1
	# im Material eingebettet, ohne eine Flaeche zu beruehren (auch die Innenhaut eines hohlen Koerpers)
	if offen > 1:
		var gross := {} # Brocken -> seine groesste Schale
		for a in n:
			var r := _wurzel(bund, a)
			if not gross.has(r) or kasten[a].size.length_squared() > kasten[gross[r]].size.length_squared():
				gross[r] = a
		for r: int in gross:
			var a: int = gross[r]
			var summe := 0
			var halt := -1
			var ra := _wurzel(bund, a)
			for b in n:
				var rb := _wurzel(bund, b)
				if ra == rb or haupt[ra] >= 0 and haupt[rb] >= 0 and haupt[ra] != haupt[rb] or not kasten[b].encloses(kasten[a]):
					continue
				var w := await _windung(v, tris[b], v[tris[a][0] * 3], pace)
				summe += w
				if w != 0 and (halt < 0 or kasten[b].size.length_squared() < kasten[halt].size.length_squared()):
					halt = b
			if summe != 0 and halt >= 0:
				var rh := _wurzel(bund, halt)
				haupt[rh] = maxi(haupt[ra], haupt[rh])
				bund[ra] = rh
				offen -= 1
	if offen == 1:
		schale.fill(0)
		return [schale, 1]
	var flaeche := {}
	var huelle := {}
	for a in n:
		var r := _wurzel(bund, a)
		var f := 0.0
		for t in tris[a]:
			f += (v[t * 3 + 1] - v[t * 3]).cross(v[t * 3 + 2] - v[t * 3]).length()
		flaeche[r] = flaeche.get(r, 0.0) + f
		huelle[r] = (huelle[r] as AABB).merge(kasten[a]) if huelle.has(r) else kasten[a]
	if flaeche.size() > 1:
		# Kleinigkeiten, die das Modell knapp ueber der Flaeche schweben laesst, bleiben am naechsten Nachbarn
		var alle := 0.0
		for r: int in flaeche:
			alle += flaeche[r]
		for r: int in flaeche.keys():
			if flaeche[r] > alle * 0.01 or (huelle[r] as AABB).get_longest_axis_size() > lang * 0.15:
				continue
			var mein := PackedInt32Array()
			for a in n:
				if _wurzel(bund, a) == r:
					mein.append_array(tris[a])
			var um := (huelle[r] as AABB).grow(KLEBT)
			var um_m := um.get_center()
			var um_h := um.size * 0.5
			var ziel := -1
			for t in schale.size():
				var d := (mitte[t] - um_m).abs() - halb[t] - um_h
				if d.x > 0.0 or d.y > 0.0 or d.z > 0.0 or not teil.is_empty() and teil[t] != teil[mein[0]]:
					continue
				var x := _wurzel(bund, schale[t])
				if x == r or flaeche.get(x, 0.0) <= flaeche[r]:
					continue
				for u in mein:
					var h := (mitte[t] - mitte[u]).abs() - halb[t] - halb[u] - Vector3.ONE * KLEBT
					if h.x < 0.0 and h.y < 0.0 and h.z < 0.0 and _nah(v, u * 3, t * 3, KLEBT):
						ziel = x
						break
				if ziel >= 0:
					break
			if ziel >= 0:
				bund[r] = ziel
	var nummer := {}
	var mass := {}
	for a in n:
		var r := _wurzel(bund, a)
		mass[r] = mass.get(r, 0.0) + (flaeche.get(a, 0.0) if a != r else flaeche.get(r, 0.0))
	var reihe := mass.keys()
	reihe.sort_custom(func(a: int, b: int) -> bool: return mass[a] > mass[b])
	for r: int in reihe:
		nummer[r] = nummer.size()
	var out := PackedInt32Array()
	out.resize(schale.size())
	for t in out.size():
		out[t] = nummer[_wurzel(bund, schale[t])]
	return [out, nummer.size()]


## Haengen zwei Stuecke noch an ihrer Oberflaeche zusammen? Dann teilen sie sich Ecken, an denen kein Schnitt liegt.
static func haut_haelt(parts: Array, ws: Array, fuge: float, pace: Pace = null) -> bool:
	var wem := {}
	for k in parts.size():
		var v: PackedVector3Array = parts[k].v
		for i in v.size():
			if pace and i % 256 == 0 and pace.due():
				await pace.rest()
			var p := v[i]
			if wem.get_or_add(p, k) == k:
				continue
			var am_schnitt := false
			for w: Dictionary in ws:
				if absf((w.n as Vector3).dot(p) - (w.d as float)) < fuge * 1.5 and Slicer.in_quad(w, p, fuge * 2.0):
					am_schnitt = true
					break
			if not am_schnitt:
				return true
	return false


static func _wurzel(b: PackedInt32Array, x: int) -> int:
	while b[x] != x:
		x = b[x]
	return x


## Kommen sich zwei Dreiecke naeher als tol? Beruehrungen direkt an einer der Schnittebenen zaehlen nicht.
static func _nah(v: PackedVector3Array, a: int, b: int, tol: float, ebenen := [], fuge := 0.0) -> bool:
	for i in 3:
		var p := v[a + i]
		var q := v[a + (i + 1) % 3]
		var x: Variant = Geometry3D.segment_intersects_triangle(p, q, v[b], v[b + 1], v[b + 2])
		if x != null and _zaehlt(x, ebenen, fuge):
			return true
		x = Geometry3D.segment_intersects_triangle(v[b + i], v[b + (i + 1) % 3], v[a], v[a + 1], v[a + 2])
		if x != null and _zaehlt(x, ebenen, fuge):
			return true
		if _ueber(p, v[b], v[b + 1], v[b + 2], tol) and _zaehlt(p, ebenen, fuge) or _ueber(v[b + i], v[a], v[a + 1], v[a + 2], tol) and _zaehlt(v[b + i], ebenen, fuge):
			return true
		for j in 3:
			var c := Geometry3D.get_closest_points_between_segments(p, q, v[b + j], v[b + (j + 1) % 3])
			if c[0].distance_squared_to(c[1]) < tol * tol and _zaehlt(c[0], ebenen, fuge):
				return true
	return false


static func _zaehlt(p: Vector3, ebenen: Array, fuge: float) -> bool:
	for e: Array in ebenen:
		if absf((e[0] as Vector3).dot(p) - e[1]) < fuge * 1.5 and (e[2] as AABB).has_point(p):
			return false
	return true


## Liegen die beiden an einer Schnittebene einander gegenueber? Dann zaehlt es nicht, dass sie sich dort fast beruehren.
static func _am_schnitt(v: PackedVector3Array, a: int, b: int, ebenen: Array, luft: float) -> bool:
	for e: Array in ebenen:
		var n: Vector3 = e[0]
		var d: float = e[1]
		var x := Vector3(n.dot(v[a]), n.dot(v[a + 1]), n.dot(v[a + 2])) - Vector3.ONE * d
		var y := Vector3(n.dot(v[b]), n.dot(v[b + 1]), n.dot(v[b + 2])) - Vector3.ONE * d
		if maxf(x.x, maxf(x.y, x.z)) < luft and minf(y.x, minf(y.y, y.z)) > -luft or maxf(y.x, maxf(y.y, y.z)) < luft and minf(x.x, minf(x.y, x.z)) > -luft:
			return true
	return false


## Liegt p hoechstens tol ueber der Flaeche des Dreiecks? (Die Raender pruefen die Kanten.)
static func _ueber(p: Vector3, a: Vector3, b: Vector3, c: Vector3, tol: float) -> bool:
	var n := (b - a).cross(c - a)
	var l := n.length()
	if l < 1e-14 or absf((p - a).dot(n)) > tol * l:
		return false
	return (b - a).cross(p - a).dot(n) >= 0.0 and (c - b).cross(p - b).dot(n) >= 0.0 and (a - c).cross(p - c).dot(n) >= 0.0


## Wie oft umschliesst diese Schale den Punkt? Gezaehlt an einem schraegen Strahl.
static func _windung(v: PackedVector3Array, ta: PackedInt32Array, p: Vector3, pace: Pace) -> int:
	var d := Vector3(0.5377, 0.6143, 0.5775)
	var s := 0
	for k in ta.size():
		if pace and k % 512 == 0 and pace.due():
			await pace.rest()
		var t := ta[k] * 3
		if Geometry3D.ray_intersects_triangle(p, d, v[t], v[t + 1], v[t + 2]) != null:
			s += 1 if (v[t + 1] - v[t]).cross(v[t + 2] - v[t]).dot(d) > 0.0 else -1
	return s

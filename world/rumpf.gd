class_name Rumpf
extends RefCounted
## Gerippe und Huelle einer Sektion: Spanten, Traeger, Halterungen fuer die Raumkaesten und verschraubte Huellenfelder.
## Ein Schiff aus der Werft hat einen Rumpf. Das Wrack besteht aus mehreren, die auch quer oder senkrecht stehen koennen (lage).

var level: Baukasten
var plan: Bauplan
var lage := Transform3D.IDENTITY
var name := ""
var zw := "zw"                 ## Raumname des Zwischenraums, "" = offen im All
var haut := "#haut"
var spanten := {}              ## s -> vier Viertel
var decks := {}                ## s -> Decktraeger
var balken: Array = []         ## [Laengstraeger, s0, s1, x, y]
var felder: Array = []
var luecken: Array = []        ## fehlende Felder: vier Ecken in der Welt
var flaechen := {}             ## Feld -> Eckpunkte in der Welt: es verdeckt alles, was dahinter liegt
var _blende: OccluderInstance3D
var _blende_neu := false


func ort(at: Vector3) -> Vector3:
	return lage * at


func bauen() -> void:
	_gerippe()
	_haut()


## Liegt ein Punkt der Welt im Achteck dieses Rumpfs?
func drin(at: Vector3) -> bool:
	var q := lage.affine_inverse() * at
	var s := plan.mitte - q.z
	var f: Array = plan.d.form
	if s < float(f[0][0]) or s > float(f[-1][0]):
		return false
	var w := plan.form(s)
	var x := absf(q.x)
	var y := absf(q.y - w[3])
	return x <= w[0] and y <= w[1] and x + y <= w[0] + w[1] - w[2]


func _teil(k: MeshKit, at: Vector3, was: String, raum: String, mat: Material = null) -> StaticBody3D:
	return level.teil(k, at, was, raum, null, mat, lage)


func _tie(a: Node3D, b: Node3D, at: Vector3) -> void:
	level.trag.tie(a, b, lage * at)


# --- Gerippe -----------------------------------------------------------------------------------------

func _gerippe() -> void:
	var luecke := {}
	for q: Array in plan.d.get("spant_luecken", []):
		luecke["%.1f %d" % [q[0], q[1]]] = float(q[2]) if q.size() > 2 else 2.75
	var ohne := {}
	for q: Array in plan.d.get("spant_ohne", []):
		for t in q[1]:
			ohne["%.1f %d" % [q[0], t]] = true
	for s in plan.spanten:
		var viertel: Array[Node3D] = []
		for t in 4:
			var r := plan.ring(s, plan.innen(s) - 0.3)
			var at := plan.p([r[0].x, r[7].x, r[4].x, r[3].x][t], [r[0].y, r[7].y, r[4].y, r[3].y][t], s)
			if ohne.has("%.1f %d" % [s, t]):
				viertel.push_back(null)
				continue
			viertel.push_back(_teil(plan.spant(s, t, at, luecke.get("%.1f %d" % [s, t], 0.0)), at, "spant", zw))
		spanten[s] = viertel
		for t in 4:
			if t in [1, 3] and luecke.has("%.1f 3" % s) and t == 3 or t == 2 and luecke.has("%.1f 2" % s):
				continue # an der Toroeffnung stossen die Viertel nicht aneinander
			if viertel[t] == null or viertel[(t + 1) % 4] == null:
				continue
			var r := plan.ring(s, plan.innen(s) - 0.3)
			var y := plan.form(s)[3]
			_tie(viertel[t], viertel[(t + 1) % 4], [plan.p(r[0].x, y, s), plan.p(0, r[5].y, s), plan.p(r[3].x, y, s), plan.p(0, r[1].y, s)][t])
	for s: float in plan.d.get("deck", []):
		var x := plan.form(s)[0] - plan.innen(s) + 0.06
		var k := MeshKit.new()
		k.mat(Bauplan.STAHL, 0.55, 0.45).box(Vector3(x * 2.0, 0.34, 0.12), 0.01)
		for y: float in [-0.17, 0.17]:
			k.box(Vector3(x * 2.0, 0.05, 0.3), 0.008, Vector3(0, y, 0))
		var b := _teil(k, plan.p(0, 0, s), "decktraeger", zw)
		decks[s] = b
		for q: float in [-1.0, 1.0]:
			_tie(b, spanten[s][0 if q > 0 else 3], plan.p(q * x, 0, s))
	_laengs()
	for q: Array in plan.d.get("platten", []): # Deck einer offenen Bucht
		var b := plan.box(q)
		var k := MeshKit.new()
		k.mat(Color("6f7d82"), 0.45, 0.6).box(b.size, 0.02)
		k.mat(Color("d9a92e"), 0.1, 0.6)
		for x: float in [-1.0, 1.0]:
			k.box(Vector3(0.18, 0.012, b.size.z - 0.2), 0.002, Vector3(x * (b.size.x * 0.5 - 0.3), b.size.y * 0.5 + 0.004, 0))
		_tie(_teil(k, b.get_center(), "buchtdeck", zw), null, b.get_center())
	if plan.d.has("halter"):
		_halter_liste()
	else:
		_halterungen()


## Laengstraeger in den Kanten und unter Dach und Boden.
func _laengs() -> void:
	var laengs := []
	for i in 8:
		laengs.push_back(func(s: float) -> Vector2: return plan.ring(s, Bauplan.BLECH + 0.24)[i])
	for q: Array in plan.d.get("laengs", []):
		laengs.push_back(func(_s: float) -> Vector2: return Vector2(q[0], q[1]))
	var weg := {}
	for q: Array in plan.d.get("laengs_ohne", []):
		weg["%d %.1f" % [q[0], q[1]]] = true
	for i in laengs.size():
		var vor: Node3D = null
		var k0 := 0
		var ende := plan.spanten.size() - 1
		while k0 < ende:
			var k1 := mini(k0 + (1 if k0 == 0 or k0 >= ende - 2 or plan.d.has("sektion") else 2), ende)
			var s0: float = plan.spanten[k0]
			var s1: float = plan.spanten[k1]
			var u: Vector2 = laengs[i].call(s0)
			var w: Vector2 = laengs[i].call(s1)
			if weg.has("%d %.1f" % [i, s0]) or i >= 8 and absf(w.y) > minf(plan.form(s1)[1] + signf(w.y) * plan.form(s1)[3], plan.form(s0)[1] + signf(w.y) * plan.form(s0)[3]) - 0.3:
				vor = null
				k0 = k1
				continue # fehlt, oder der Rumpf ist hier zu flach
			var a := plan.p(u.x, u.y, s0)
			var b := plan.p(w.x, w.y, s1)
			var c := (a + b) * 0.5
			var n := _teil(Bauplan.traeger(a, b, 0.2, 0.22, c), c, "laengstraeger", zw)
			balken.push_back([n, s0, s1, u.x, u.y])
			for k in range(k0, k1 + 1):
				var e := a.lerp(b, inverse_lerp(s0, s1, plan.spanten[k]))
				if viertel_bei(plan.spanten[k], e):
					_tie(n, viertel_bei(plan.spanten[k], e), e)
			if vor:
				_tie(n, vor, a)
			vor = n
			k0 = k1


func viertel_bei(s: float, e: Vector3) -> Node3D:
	if not spanten.has(s): # Zahlen aus dem Bauplan sind genauer als die gepackten Schluessel
		for x: float in spanten:
			if absf(x - s) < 0.01:
				s = x
	return spanten[s][(0 if e.y >= 0.0 else 1) if e.x >= 0.0 else (3 if e.y >= 0.0 else 2)]


## Naechster Spant, der an dieser Stelle noch steht.
func naechster(at: Vector3) -> Node3D:
	var s := plan.mitte - at.z
	var best: Node3D = null
	var bd := INF
	for x in plan.spanten:
		if absf(x - s) < bd and viertel_bei(x, at):
			bd = absf(x - s)
			best = viertel_bei(x, at)
	return best


## Zwischen Raumkasten und Gerippe, an jedem Spant: oben, unten und seitlich.
func _halterungen() -> void:
	for q: Array in plan.d.kaesten:
		var b := plan.box(q)
		if b.size.x < 0.75 * plan.form((float(q[2]) + float(q[5])) * 0.5)[0] or b.size.z < 1.6:
			continue
		var h := b.size.x * 0.5
		var mx := b.get_center().x
		for s in plan.spanten:
			if s < float(q[2]) + 0.35 or s > float(q[5]) - 0.35:
				continue
			var r := plan.ring(s, plan.innen(s))
			var y0: float = q[1]
			var y1: float = q[4]
			for x: float in [mx - h * 0.63, mx + h * 0.34]:
				if decks.has(s) and y0 > 0.0:
					_halter(plan.p(x, y0, s), plan.p(x, 0.2, s), decks[s])
				elif y0 < 0.0:
					_halter(plan.p(x, y0, s), plan.p(x, r[5].y, s), viertel_bei(s, plan.p(x, -1, s)))
				if decks.has(s) and y1 < 0.0:
					_halter(plan.p(x, y1, s), plan.p(x, -0.2, s), decks[s])
				elif y1 > 0.0:
					_halter(plan.p(x, y1, s), plan.p(x, r[1].y, s), viertel_bei(s, plan.p(x, 1, s)))
			var y := (y0 + y1) * 0.5
			for z: float in [-1.0, 1.0]:
				var luecke := z < 0.0 and (plan.d.get("spant_luecken", []) as Array).any(func(e: Array) -> bool: return is_equal_approx(e[0], s))
				if absf(r[0].x - h) < 2.0 and not luecke:
					_halter(plan.p(mx + z * h, y, s), plan.p(z * r[0].x, y, s), viertel_bei(s, plan.p(z, y if absf(y) > 0.1 else 0.1, s)))


## Im Wrack stehen die Halterungen einzeln im Bauplan: [x, y, s, Richtung x, Richtung y] ab der Wand des Raumkastens.
func _halter_liste() -> void:
	for q: Array in plan.d.halter:
		var s: float = q[2]
		var r := plan.ring(s, plan.innen(s))
		var a := Vector2(q[0], q[1])
		var d := Vector2(q[3], q[4])
		var best := INF
		for i in 8:
			var e: Variant = Geometry2D.segment_intersects_segment(a, a + d * 9.0, r[i], r[(i + 1) % 8])
			if e != null:
				best = minf(best, a.distance_to(e))
		if best < 9.0:
			var b := a + d * best
			_halter(plan.p(a.x, a.y, s), plan.p(b.x, b.y, s), viertel_bei(s, plan.p(b.x if absf(b.x) > 0.02 else 0.02, b.y if absf(b.y) > 0.02 else 0.02, s)))


var _halterorte: Array = []           ## [Mitte, Richtung] jeder gebauten Halterung


func _halter(a: Vector3, b: Vector3, an: Node3D) -> void:
	var l := a.distance_to(b)
	if l < 0.18 or l > 3.0 or an == null:
		return
	var mitte := (a + b) * 0.5
	for q: Array in plan.d.get("kaesten", []): # ein anderer Raum liegt dazwischen: der hat seine eigene Halterung
		if plan.box(q).grow(-0.1).intersects_segment(a.lerp(b, 0.02), b):
			return
	for q: Array in _halterorte: # zwei Raumkaesten nebeneinander: dieselbe Stelle braucht nur eine Halterung
		if mitte.distance_to(q[0]) < 0.68 and absf((b - a).normalized().dot(q[1])) > 0.9:
			return
	_halterorte.push_back([mitte, (b - a).normalized()])
	var src := "f_halter_63" if l < 0.78 else ("f_halter_96" if l < 1.3 else "f_halter_160")
	var n := level.stueck(src, lage * Transform3D(MeshKit.basis_y(b - a), (a + b) * 0.5), Vector3(1, l / float(src.get_slice("_", 2)) * 100.0, 1), zw, "raumhalter")
	_tie(n, null, a)
	_tie(n, an, b)


# --- Huelle ------------------------------------------------------------------------------------------

func _loch(q: Array, i: int) -> Array: # Oeffnung auf Rumpfflaeche i: [s0, s1, von, bis] entlang der Kante
	var dir: String = q[7]
	if dir == "backbord" and i == 3:
		return [q[3], q[6], q[2], q[5]]
	if dir == "steuerbord" and i == 7:
		return [q[3], q[6], q[2], q[5]]
	if dir == "oben" and i == 1:
		return [q[3], q[6], q[1], q[4]]
	if dir == "unten" and i == 5:
		return [q[3], q[6], q[1], q[4]]
	return []


## Huellenfelder: jedes ist mit vier Bolzen an zwei Spanten verschraubt.
func _haut() -> void:
	var glas := {}
	for q: Array in plan.d.get("glas", []):
		glas["%d %.1f" % [q[0], q[1]]] = true
	var streifen := {}
	for q: Array in plan.d.get("streifen", []):
		streifen["%d %.1f" % [q[0], q[1]]] = true
	var fehlt := {}
	for q: Array in plan.d.get("fehlt", []):
		fehlt["%d %.1f %d" % [q[0], q[1], q[2]]] = true
	var riss := {}
	for q: Array in plan.d.get("riss", []):
		riss["%d %.1f %d" % [q[0], q[1], q[2]]] = true
	for k in plan.kanten.size() - 1:
		var s0: float = plan.kanten[k]
		var s1: float = plan.kanten[k + 1]
		var weg := []
		for q: Array in plan.d.get("offen", []):
			if s0 > float(q[0]) - 0.1 and s1 < float(q[1]) + 0.1:
				weg.append_array(q[2].map(func(x: float) -> int: return int(x)))
		for i in 8:
			if i in weg:
				continue
			var r := plan.ring((s0 + s1) * 0.5, 0.0)
			var laenge := r[i].distance_to(r[(i + 1) % 8])
			var n := plan.teilung(i, (s0 + s1) * 0.5)
			for j in n:
				var v0 := float(j) / n
				var v1 := (j + 1.0) / n
				var key := "%d %.1f %d" % [i, s0, j]
				if fehlt.has(key):
					luecken.push_back(lage * plan.feld(i, s0, s1, v0, v1))
					continue
				if riss.has(key):
					_riss(plan.feld(i, s0, s1, v0, v1))
					continue
				# Oeffnungen ausschneiden
				var rest: Array[Rect2] = [Rect2(s0, v0, s1 - s0, v1 - v0)]
				for q: Array in (plan.d.get("oeffnungen", []) as Array) + (plan.d.get("loecher", []) as Array):
					var o := _loch(q, i)
					if o.is_empty():
						continue
					var ax := 0 if i in [1, 5] else 1
					var t0 := inverse_lerp(r[i][ax], r[(i + 1) % 8][ax], float(o[2]))
					var t1 := inverse_lerp(r[i][ax], r[(i + 1) % 8][ax], float(o[3]))
					rest = Builder._cut(rest, Rect2(float(o[0]), minf(t0, t1), float(o[1]) - float(o[0]), absf(t1 - t0)))
				for x in rest:
					if x.size.x > 0.15 and x.size.y * laenge > 0.15:
						_platte(plan.feld(i, x.position.x, x.end.x, x.position.y, x.end.y), "huellenfeld", glas.has("%d %.1f" % [i, s0]), streifen.has("%d %.1f" % [i, s0]))
	for e in 2:
		if plan.d.has("kappen"):
			if plan.d.kappen[e] != null:
				_kappe_raster(e, plan.d.kappen[e])
			continue
		var s: float = plan.kanten[0] if e == 0 else plan.kanten[-1]
		var r := plan.ring(s, 0.0)
		for q: Array in [[r[1], r[2], r[5], r[6]], [r[0], r[1], r[6], r[7]], [r[2], r[3], r[4], r[5]]]:
			var c := PackedVector3Array()
			for w: Vector2 in q:
				c.push_back(plan.p(w.x, w.y, s))
			_platte(c, "kappe", false, false)


func _farbe() -> Color:
	var f: Array = plan.d.get("farben", Bauplan.SKIN)
	return Color(f[level.rng.randi() % f.size()] as String)


func _aussen() -> ShaderMaterial:
	return Look.variant(0.14, 0.75, 0.95) if plan.d.has("sektion") else Look.variant(0.14, 0.6, 0.7)


func _platte(e: PackedVector3Array, was: String, glas: bool, streifen: bool) -> void:
	var c := (e[0] + e[1] + e[2] + e[3]) * 0.25
	var k: MeshKit
	if was == "kappe": # Normale zeigt entlang der Laengsachse
		k = MeshKit.new()
		var z := signf(c.z - plan.p(0, 0, (plan.kanten[0] + plan.kanten[-1]) * 0.5).z) * Bauplan.BLECH
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for q in e:
			a.push_back(q - c)
			b.push_back(q - c - Vector3(0, 0, z))
		k.mat(Color(Bauplan.SKIN[1]).darkened(0.15), 0.3, 0.6)
		Bauplan.hexa(k, a, b)
	elif glas:
		k = MeshKit.new()
		var n := (e[1] - e[0]).cross(e[3] - e[0]).normalized()
		if n.dot(e[0] - Vector3(0, 0, e[0].z)) < 0.0:
			n = -n
		var rahmen := func(f: float, h: float) -> PackedVector3Array:
			var o := PackedVector3Array()
			for q in e:
				o.push_back(q.lerp(c, f) + n * h - c)
			return o
		k.mat(Color("4a5a5f"), 0.4, 0.5)
		var ao: PackedVector3Array = rahmen.call(0.01, 0.0)
		var ai: PackedVector3Array = rahmen.call(0.16, 0.0)
		var bo: PackedVector3Array = rahmen.call(0.01, -Bauplan.BLECH)
		var bi: PackedVector3Array = rahmen.call(0.16, -Bauplan.BLECH)
		for q in 4:
			var w := (q + 1) % 4
			Bauplan.hexa(k, PackedVector3Array([ao[q], ao[w], ai[w], ai[q]]), PackedVector3Array([bo[q], bo[w], bi[w], bi[q]]))
		_scheibe(rahmen.call(0.155, -0.04), rahmen.call(0.155, -0.08), c)
	else:
		k = plan.platte(e, c, _farbe(), level.rng.randi() % 21, Bauplan.ORANGE if streifen else Color.TRANSPARENT)
	var b := _teil(k, c, was, haut, _aussen())
	felder.push_back(b)
	if was == "huellenfeld" and not glas:
		_decken(b, e, c)
	for q in e:
		var at := q.lerp(c, 0.06)
		_tie(b, naechster(at), at)


func _decken(b: Node3D, e: PackedVector3Array, c: Vector3) -> void:
	var p := PackedVector3Array()
	for q in e:
		p.push_back(lage * (c + (q - c) * 0.985))
	flaechen[b.get_instance_id()] = p


## Eine unsichtbare Blende aus allen heilen Feldern dieser Sektion.
func blende() -> void:
	_blende_neu = false
	if _blende == null:
		_blende = OccluderInstance3D.new()
		_blende.occluder = ArrayOccluder3D.new()
		level.add_child(_blende)
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for p: PackedVector3Array in flaechen.values():
		var o := v.size()
		v.append_array(p)
		for i in range(1, p.size() - 1):
			ix.append_array(PackedInt32Array([o, o + i, o + i + 1]))
	(_blende.occluder as ArrayOccluder3D).set_arrays(v, ix)


func ohne(n: Node3D) -> void:
	if flaechen.erase(n.get_instance_id()) and _blende and not _blende_neu:
		_blende_neu = true
		blende.call_deferred()


## Aufgerissenes Feld: die Platte hat ein gezacktes Loch, der Rest haengt noch an seinen Bolzen.
func _riss(e: PackedVector3Array) -> void:
	var c := (e[0] + e[1] + e[2] + e[3]) * 0.25
	var n := (e[1] - e[0]).cross(e[3] - e[0]).normalized()
	if n.dot(e[0] - Vector3(0, 0, e[0].z)) < 0.0:
		n = -n
	var x := (e[3] - e[0]).normalized()
	var y := n.cross(x)
	var rand := PackedVector2Array()
	for q in e:
		var u := (q - c) * 0.994
		rand.push_back(Vector2(u.dot(x), u.dot(y)))
	if Geometry2D.is_polygon_clockwise(rand):
		rand.reverse()
	var gr := Rect2(rand[0], Vector2.ZERO)
	for q in rand:
		gr = gr.expand(q)
	var loch := PackedVector2Array() # laenglicher Riss, schraeg im Feld
	var schraeg := level.rng.randf_range(0.0, PI)
	var n0 := 15
	var weit := 0.55
	for i in n0:
		weit = clampf(weit + level.rng.randf_range(-0.26, 0.26), 0.34, 0.82)
		var q := Vector2.from_angle(TAU * (i + level.rng.randf_range(-0.3, 0.3)) / n0)
		q = Vector2(q.x, q.y * 0.52).rotated(schraeg) * weit
		loch.push_back(q * gr.size + gr.size * Vector2(0.06, -0.04))
	var stuecke := []
	for i in 4: # vier Zwickel um das Loch, jeder fuer sich ein Teil
		var keil := PackedVector2Array([loch[0] * 0.0, Vector2.from_angle(TAU * (i - 0.02) / 4.0 + 0.6) * 30.0, Vector2.from_angle(TAU * (i + 0.5) / 4.0 + 0.6) * 42.0, Vector2.from_angle(TAU * (i + 1.02) / 4.0 + 0.6) * 30.0])
		for q in Geometry2D.intersect_polygons(rand, keil):
			for z in Geometry2D.clip_polygons(q, loch):
				if not Geometry2D.is_polygon_clockwise(z) and absf(Wall.area2(z)) > 0.05:
					stuecke.push_back(z)
	var farbe := _farbe()
	for z: PackedVector2Array in stuecke:
		var fest: Array[Vector3] = [] # wo es an einem Spant sitzt
		for q in e:
			if Geometry2D.is_point_in_polygon(Vector2((q - c).dot(x), (q - c).dot(y)) * 0.9, z):
				fest.push_back(q.lerp(c, 0.06))
		for i in z.size():
			var m := (z[i] + z[(i + 1) % z.size()]) * 0.5
			if gr.size.x * 0.5 - absf(m.x) < 0.1:
				fest.push_back(c + x * m.x * 0.97 + y * m.y)
		if fest.is_empty(): # was nirgends haengt, ist laengst davongetrieben
			continue
		var k := MeshKit.new()
		_prisma(k, z, Transform3D(Basis(x, y, n), Vector3.ZERO), Bauplan.BLECH, farbe)
		var b := _teil(k, c, "huellenfeld", haut, _aussen())
		felder.push_back(b)
		for at in fest:
			_tie(b, naechster(at), at)
	luecken.push_back(lage * PackedVector3Array([c + (e[0] - c) * 0.5, c + (e[1] - c) * 0.5, c + (e[2] - c) * 0.5, c + (e[3] - c) * 0.5]))


## Ebenes Vieleck als Platte. Die Vorderseite liegt in der xy-Ebene von xf, die Dicke geht nach -z.
static func _prisma(k: MeshKit, z: PackedVector2Array, xf: Transform3D, dick: float, farbe: Color) -> void:
	var tri := Geometry2D.triangulate_polygon(z)
	var n := xf.basis.z
	k.mat(farbe, 0.3, 0.6)
	for i in range(0, tri.size(), 3):
		var d := [z[tri[i]], z[tri[i + 1]], z[tri[i + 2]]]
		for h: float in [0.0, -dick]:
			var p := d.map(func(q: Vector2) -> Vector3: return xf * Vector3(q.x, q.y, h))
			var m := n if h == 0.0 else -n
			k.tri(k.vert(p[0], m), k.vert(p[1], m), k.vert(p[2], m))
	k.mat(farbe.darkened(0.35), 0.6, 0.5)
	for i in z.size():
		var a := z[i]
		var b := z[(i + 1) % z.size()]
		var m := xf.basis * Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		k.quad(k.vert(xf * Vector3(a.x, a.y, 0), m), k.vert(xf * Vector3(b.x, b.y, 0), m), k.vert(xf * Vector3(b.x, b.y, -dick), m), k.vert(xf * Vector3(a.x, a.y, -dick), m))


## Endkappe aus einzelnen Platten mit Durchlaessen. Die Platten haengen an senkrechten Traegern hinter der Kappe.
func _kappe_raster(e: int, loecher: Array) -> void:
	var s: float = plan.kanten[0] if e == 0 else plan.kanten[-1]
	var innen := 1.0 if e == 0 else -1.0
	var r := plan.ring(s, 0.0)
	var f := plan.form(s)
	var xs := [-f[0], f[0]]
	var ys := [f[3] - f[1], f[3] + f[1]]
	for q: Array in loecher:
		xs.append_array([q[0], q[2]])
		ys.append_array([q[1], q[3]])
	xs = _teilen(xs, 4.2)
	ys = _teilen(ys, 4.2)
	var spant: float = plan.spanten[0] if e == 0 else plan.spanten[-1]
	var pfosten := []
	for x: float in xs.slice(1, -1):
		var h := f[1] - maxf(0.0, absf(x) - (f[0] - f[2])) - 0.22
		var a := plan.p(x, f[3] - h, s + innen * (Bauplan.BLECH + 0.1))
		var b := plan.p(x, f[3] + h, s + innen * (Bauplan.BLECH + 0.1))
		var c := (a + b) * 0.5
		var n := _teil(Bauplan.traeger(a, b, 0.16, 0.16, c), c, "laengstraeger", zw)
		for q: Vector3 in [a, b]:
			_tie(n, viertel_bei(spant, q), q)
		pfosten.push_back([x, n])
	var basis := Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK) if e == 0 else Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD)
	for i in xs.size() - 1:
		for j in ys.size() - 1:
			var m := Vector2((xs[i] + xs[i + 1]) * 0.5, (ys[j] + ys[j + 1]) * 0.5)
			if loecher.any(func(q: Array) -> bool: return m.x > q[0] and m.x < q[2] and m.y > q[1] and m.y < q[3]):
				continue
			var feld := PackedVector2Array([Vector2(xs[i] + 0.012, ys[j] + 0.012), Vector2(xs[i + 1] - 0.012, ys[j] + 0.012), Vector2(xs[i + 1] - 0.012, ys[j + 1] - 0.012), Vector2(xs[i] + 0.012, ys[j + 1] - 0.012)])
			for z in Geometry2D.intersect_polygons(feld, r):
				if absf(Wall.area2(z)) < 0.04:
					continue
				var mitte := Vector2.ZERO
				for q in z:
					mitte += q / z.size()
				var c := plan.p(mitte.x, mitte.y, s)
				var lokal := PackedVector2Array()
				for q in z:
					lokal.push_back(Vector2((q.x - mitte.x) * basis.x.x, q.y - mitte.y))
				if Geometry2D.is_polygon_clockwise(lokal):
					lokal.reverse()
				var k := MeshKit.new()
				_prisma(k, lokal, Transform3D(basis, Vector3.ZERO), Bauplan.BLECH, _farbe().darkened(0.12))
				k.mat(Color("7b7f80"), 0.75, 0.4)
				for q in lokal:
					var w := q - q.normalized() * minf(0.16, q.length() * 0.4)
					k.push_dir(basis * Vector3(w.x, w.y, 0.004), basis.z).cyl(0.035, 0.03, 6, 0.0).pop()
				var b := _teil(k, c, "kappe", haut, _aussen())
				felder.push_back(b)
				var ecken := PackedVector3Array()
				for q in z:
					ecken.push_back(plan.p(q.x, q.y, s))
				_decken(b, ecken, c)
				for q in z:
					var at := plan.p(q.x, q.y, s)
					for pf: Array in pfosten:
						if absf(pf[0] - q.x) < 0.1:
							_tie(b, pf[1], at)
					if absf(q.x) > f[0] - 0.4 or absf(q.y - f[3]) > f[1] - 0.4:
						_tie(b, viertel_bei(spant, at), at)


static func _teilen(q: Array, weit: float) -> Array:
	q.sort()
	var out := [q[0]]
	for k in range(1, q.size()):
		var a: float = out[-1]
		var n := maxi(1, ceili((q[k] - a) / weit - 0.15))
		for i in n:
			out.push_back(lerpf(a, q[k], (i + 1.0) / n))
	return out


func _scheibe(a: PackedVector3Array, b: PackedVector3Array, c: Vector3) -> void:
	var g := StandardMaterial3D.new()
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.albedo_color = Color(0.55, 0.75, 0.72, 0.16)
	g.roughness = 0.08
	g.metallic = 0.3
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	var k := MeshKit.new()
	k.mat(Color.WHITE)
	Bauplan.hexa(k, a, b)
	var n := _teil(k, c, "s_scheibe", haut, g)
	(n.get_child(n.get_child_count() - 1) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tie(n, viertel_bei(plan.spanten[-1] if plan.mitte - c.z > plan.spanten[-1] - 2.0 else plan.spanten[-2], c), c)


## Anbauten draussen haengen am naechsten Huellenfeld. Faellt das, fallen sie mit.
func an_huelle(n: Node3D) -> void:
	var inv := lage.affine_inverse()
	var hier := inv * n.position
	var nah := felder.duplicate()
	nah.sort_custom(func(a: Node3D, b: Node3D) -> bool: return (inv * a.position).distance_squared_to(hier) < (inv * b.position).distance_squared_to(hier))
	# Fuesse: beide Enden der laengsten Seite, jeder am Feld, auf dem er steht
	var b := (n.get_child(n.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb()
	var ax := b.size.max_axis_index()
	for z: float in [-0.47, 0.47]:
		var at := b.get_center()
		at[ax] += b.size[ax] * z
		var fuss := n.transform * at
		var best: Node3D = null
		var bd := INF
		for f in nah.slice(0, 14):
			var q := (f.get_child(f.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb()
			var o := inv * fuss - inv * (f as Node3D).position
			var e := o.distance_to(o.clamp(q.position, q.end))
			if e < bd:
				bd = e
				best = f
		level.trag.tie(n, best if bd < (2.4 if plan.d.has("sektion") else 0.6) else null, fuss)

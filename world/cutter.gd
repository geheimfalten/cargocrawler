class_name Cutter
extends Node
## Fuehrt den Plasmastrahl durch die Welt. Alles ist schneidbar: Module, Ramsch, Moebel, Rohre, Waende, Huelle, Asteroiden.
## Pro Koerper wird die echte Strahlbahn gesammelt; ein Hintergrundauftrag prueft, ob etwas abgetrennt ist.

class Solid:
	var node: Node3D              ## Loot oder fest verbautes Teil
	var mi: MeshInstance3D
	var fixed := false
	var box := AABB()             ## Welt, nur fuer feste Teile
	var raw := []
	var soup := {}
	var g := {}
	var wedges: Array = []
	var fresh: Array = []         ## noch nicht verrechnet
	var plane := {}               ## Ebene der laufenden Bahn
	var draft := {}               ## vorlaeufiges Stueck der laufenden Bahn, waechst mit
	var dirty := false
	var a0 := Vector3.ZERO
	var b0 := Vector3.ZERO
	var c0 := []
	var trail: Array = []         ## [a, b, naher Abschnitt]
	var last_tick := -9
	var task := -1
	var ready := false            ## Rechnung fertig
	var parts: Array = []
	var comp := PackedInt32Array()
	var size := 0.1
	var grain := 0.1              ## Massstab fuer Toleranzen der Schnittbahn
	var hold := 1.0
	var ship: Ship                ## Teil eines Schiffs
	var klein: Array = []         ## Schnitte, die das grobe Gitter nicht spuert: die Lupe schaut sie sich am Ende des Zugs an
	var zug := 0                  ## zaehlt die Zuege: wartende werden einzeln abgearbeitet, damit jeder auf fertige Flaechen trifft
	var ebenen: Array = []        ## [Normale, Abstand] der bisherigen Schnitte. Eigene Liste: die Keile selbst aendert der Hintergrundauftrag
	var frisch := false           ## seit dem letzten Blick durch die Lupe kam etwas dazu
	var laeuft := false           ## bei der letzten Rechnung lag der freie Strahl noch auf dem Teil
	var wartet := -1              ## Zug, nach dem das Gitter schon getrennt ist, die Oberflaeche aber noch haelt
	var stanzen: Array = []       ## geschlossene Formen, die noch zu schneiden sind, in Koordinaten des Teils (Slicer.im_kegel)
	var schub := Vector3.ZERO     ## dahin treibt ein ausgestanzter Kern: zum Schneider hin oder von ihm weg, nicht gegen den Lochrand
	var fine := 24.0              ## Zellen entlang der laengsten Seite: grosse Teile brauchen mehr, sonst faellt kein kleines Stueck heraus

const MAX_PIECES := 110
const Wert := preload("res://wert.gd")

var level: Level
var fixed: Array[Solid] = []
var hot: Array[Solid] = []        ## angeschnittene feste Teile, nur die brauchen Rechenzeit
var hot_walls: Array[Wall] = []
var live := {}                    ## Instanz-Id -> Solid, solange daran geschnitten wird
var jobs: Array[Solid] = []
var wall_jobs: Array[Wall] = []
var tick := 0
var last_a := Vector3.ZERO
var last_b := Vector3.ZERO
var pieces: Array[Loot] = []
var stats := {"cuts": 0, "pieces": 0, "holes": 0, "slowest": 0, "wand": 0}
var clock := 0.0
var threads := (not OS.has_feature("web") or OS.has_feature("threads")) and not OS.get_cmdline_user_args().has("haeppchen")
var seam: Seam
var _stellen: Array = []      ## [Wand, Umriss, Tempo, bis Tick]: hier ging eben die Wand auf, was daran hing, kommt noch
var _pairs: Array = []        ## frisch getrennte Haelften: erst nach kurzer Zeit wieder aneinander stossen lassen

var _lauf := {}               ## Loot-Id -> Bahn einer Form, bezogen auf das Teil: jedes treibende Teil nimmt seine Schnittlinie mit
var _laeuft := false
var _stanzwand := {}          ## Wand -> [Umrisse, Strahlen der Fahrt]: wird am Ende einer geschlossenen Form ausgestanzt
var _bewegt := false          ## auch feste Teile fahren (Orbit)

signal split(title: String, broken: bool)


func setup() -> void:
	mitlauf_ende() # nichts aus dem letzten Ort uebrig lassen
	seam = Seam.new()
	seam.level = level
	level.add_child(seam)
	for n in level.get_children():
		if n.has_meta("buendel") or n is Loot or n is Cable or n is Seam or n is GPUParticles3D or n is Light3D or n is ReflectionProbe or n is Forces:
			continue
		if n is StaticBody3D and level.walls.any(func(w: Wall) -> bool: return w.body == n):
			continue
		var mi: MeshInstance3D = null
		if n is MeshInstance3D:
			mi = n
		elif n is Node3D:
			for c in n.get_children():
				if c is MeshInstance3D:
					mi = c
		if mi == null or mi.mesh == null or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		if level.brackets.any(func(q: Dictionary) -> bool: return q.node == mi):
			continue
		_register(n, mi)


func _register(n: Node3D, mi: MeshInstance3D) -> Solid:
	var s := Solid.new()
	s.node = n
	s.mi = mi
	s.fixed = true
	s.box = mi.global_transform * mi.mesh.get_aabb()
	s.size = mi.mesh.get_aabb().get_longest_axis_size()
	s.fine = clampf(s.box.get_longest_axis_size() / 0.14, 24.0, 64.0 if n.has_meta("was") else 40.0)
	fixed.push_back(s)
	return s


## Ab jetzt gelten alle Strahlen fuer den Augenblick dieses Aufrufs: ein loses Teil, das seitdem weggetrieben ist, wird dort
## geschnitten, wo die Form damals auf ihm lag.
func mitlaufen(auge := Vector3.INF) -> void:
	_lauf.clear()
	Wall.auge = auge
	_laeuft = true
	for l in Loot.all:
		mitlauf(l)
	if _bewegt:
		for s in fixed:
			mitlauf(s.node)


func mitlauf_ende() -> void:
	for w: Wall in _stanzwand: # abgebrochen: die Schlitze bis hierher bleiben
		var war := false
		for q: Array in _stanzwand[w][1]:
			var h := w.hit(q[0], q[1])
			if h != Vector2.INF:
				if war:
					w.draw(h)
				else:
					w.last = h
			war = h != Vector2.INF
		if not hot_walls.has(w):
			hot_walls.push_back(w)
	_stanzwand.clear()
	_lauf.clear()
	_laeuft = false
	Wall.auge = Vector3.INF


## So hat sich ein Teil seit dem Loslassen bewegt. Festes bewegt sich nur mit seinem Schiff.
func mitlauf(n: Node3D) -> Transform3D:
	if not _laeuft:
		return Transform3D.IDENTITY
	var k := n if n is Loot else _traeger(n)
	if k == null or not k.is_inside_tree():
		return Transform3D.IDENTITY
	var id := k.get_instance_id()
	if not _lauf.has(id): # eben erst aus einer Wand gefallen
		_lauf[id] = k.global_transform.affine_inverse()
	return k.global_transform * (_lauf[id] as Transform3D)


## Neues Stueck eines Teils, das x weit mitgelaufen ist: es behaelt dessen Schnittlinie.
func _erben(l: Loot, x: Transform3D) -> void:
	if _laeuft:
		_lauf[l.get_instance_id()] = l.global_transform.affine_inverse() * x


## Bewegter Rumpf, an dem ein festes Teil sitzt. Im Wrack steht alles still, im Orbit nicht (orbit/schnitt.gd).
func _traeger(_n: Node3D) -> Node3D:
	return null


## Wogegen Kabel, Halterungen und leere Stellen der Form ruhen.
func bezug() -> Transform3D:
	return Transform3D.IDENTITY


## Ein Tick Strahl von a nach b. joined: der Strahl lief schon im letzten Tick (dann zaehlt die ueberstrichene Flaeche).
func beam(a: Vector3, b: Vector3, joined: bool, skip: Node3D, dt: float) -> void:
	if joined and (last_a.distance_to(a) > 1.2 or last_b.distance_to(b) > 3.5):
		joined = false
	var ruht := bezug()
	var sw := Slicer.wedge(ruht * last_a, ruht * last_b, ruht * b, ruht * a) if joined else {}
	_cables(ruht * a, ruht * b, sw, dt)
	_brackets(ruht * a, ruht * b, sw, dt)
	if not _laeuft: # eine Form bekommen die Teile am Ende in einem Stueck, siehe schneiden()
		_teile_streifen(a, b, joined, skip)
	for w in level.walls:
		if _stanzwand.has(w): # bekommt ihr Loch am Ende in einem Stueck
			_stanzwand[w][1].push_back([a, b])
			continue
		var h := w.hit(a, b)
		if joined and (h == Vector2.INF or w.last_tick != tick - 1) and w.quer(last_a, last_b, a, b):
			w.am_rand = true
			w.nachsehen = tick + 2
			if not hot_walls.has(w):
				hot_walls.push_back(w)
		if h == Vector2.INF:
			if joined and w.last_tick == tick - 1:
				w.raus(a, b)
			continue
		if w.last_tick == tick - 1 and joined:
			w.draw(h)
		else:
			if joined:
				w.rein(h, last_a, last_b)
			else:
				w.last = h
		if not w.am_rand and (w._rand(h)[0] as float) < 0.0:
			w.am_rand = true
		if not _laeuft: # Formen treffen ihren Anfang von selbst
			if not joined or w.last_tick < tick - 1:
				w.bahn.clear()
				w.ring = false
			w.bahn.push_back(h)
		w.last_tick = tick
		if not hot_walls.has(w):
			hot_walls.push_back(w)
	last_a = a
	last_b = b


## Der freie Strahl an allen Teilen, die er beruehrt.
func _teile_streifen(a: Vector3, b: Vector3, joined: bool, skip: Node3D) -> void:
	var vor := [last_a, last_b] if joined else []
	var fegt := AABB(a, Vector3.ZERO).expand(b).expand(last_a).expand(last_b) if joined else AABB()
	for s in fixed:
		if s.box.grow(0.12 + s.size * 0.05).intersects_segment(a, b) or joined and (s.last_tick == tick - 1 or s.box.intersects(fegt)):
			_mark(s, a, b, vor)
			if s.last_tick >= 0 and not hot.has(s):
				hot.push_back(s)
	var mid := (a + b) * 0.5
	var half := a.distance_to(b) * 0.5
	for l in Loot.all:
		if l == skip:
			continue
		var kiste := l.mesh_i.mesh.get_aabb() # manches Modell liegt weit neben seinem Ursprung
		var kern := l.mesh_i.global_transform * kiste.get_center()
		if kern.distance_to(mid) <= half + kiste.size.length() * 0.5 + (1.5 if joined else 0.3):
			_mark(_lebend(l), a, b, vor)


func _lebend(l: Loot) -> Solid:
	var s: Solid = live.get(l.get_instance_id())
	if s == null:
		s = Solid.new()
		s.node = l
		s.mi = l.mesh_i
		s.size = l.mesh_i.mesh.get_aabb().get_longest_axis_size()
		s.fine = clampf(s.size / 0.14, 24.0, 48.0)
		live[l.get_instance_id()] = s
	return s


## Eine gezeichnete Linie durch alle Teile, die der Schnittkoerper k beruehrt (CutTool._schnittkoerper).
## zu: geschlossen, das Innere wird ausgestanzt. Sonst ist es ein offener Schnitt: je gerades Stueck der Linie eine Schnittflaeche.
## Gerechnet wird in den Koordinaten jedes Teils, dort, wo die Form beim Loslassen auf ihm lag. Danach ist es gleich, wohin es treibt.
func schneiden(k: Dictionary, linie: PackedVector2Array, zu: bool, skip: Node3D) -> void:
	if zu:
		_waende_stanzen()
	var zug: PackedVector2Array = linie if zu else Wall._dp(linie)
	var rahmen := Wall._box(zug)
	var teile: Array[Solid] = []
	var grob := AABB((k.form as Transform3D) * _im_kegel(k, zug[0], k.z0), Vector3.ZERO) # grob aussortieren, fest sind es Tausende
	for v in zug:
		grob = grob.expand((k.form as Transform3D) * _im_kegel(k, v, k.z0)).expand((k.form as Transform3D) * _im_kegel(k, v, k.z1))
	var je := {} # fahrender Rumpf -> Kasten dort, wo er jetzt ist
	for s in fixed:
		if not is_instance_valid(s.node) or s.node.is_queued_for_deletion():
			continue
		var hier := grob
		if _bewegt:
			var t := _traeger(s.node)
			if not je.has(t):
				je[t] = mitlauf(s.node) * grob
			hier = je[t]
		if hier.intersects(s.box):
			teile.push_back(s)
	for l in Loot.all:
		if l == skip or not l.is_inside_tree() or l.is_queued_for_deletion():
			continue
		var kiste := l.mesh_i.mesh.get_aabb()
		if (mitlauf(l) * grob).grow(kiste.size.length() * 0.5).has_point(l.mesh_i.global_transform * kiste.get_center()):
			teile.push_back(_lebend(l))
	for s in teile:
		var lage := _lage_in(k, s.node, s.mi)
		if s.size * s.mi.global_basis.get_scale().x < 0.02 or not _trifft(k, rahmen, lage, s.mi.mesh.get_aabb()):
			continue
		var keile := []
		var zurueck := lage.affine_inverse()
		for i in zug.size() if zu else zug.size() - 1:
			var a := zug[i]
			var b := zug[(i + 1) % zug.size()]
			var w := Slicer.wedge(zurueck * _im_kegel(k, a, k.z0), zurueck * _im_kegel(k, a, k.z1), zurueck * _im_kegel(k, b, k.z1), zurueck * _im_kegel(k, b, k.z0))
			if w.size():
				w["neu"] = true
				keile.push_back(w)
		_commit(s) # eine freie Bahn, die gerade noch lief
		s.trail = []
		s.c0 = []
		if zu:
			s.stanzen.push_back({"lage": lage, "auge": k.auge, "z0": k.z0, "z1": k.z1, "poly": zug, "rahmen": rahmen, "keile": keile})
		else:
			s.zug += 1
			for w: Dictionary in keile:
				w["zug"] = s.zug
				s.fresh.push_back(w)
			s.frisch = true
		s.last_tick = tick
		if s.fixed and not hot.has(s):
			hot.push_back(s)


## Vom Netz eines Teils auf die Zeichenebene der Form, so wie es beim Loslassen lag.
func _lage_in(k: Dictionary, n: Node3D, mi: MeshInstance3D) -> Transform3D:
	return (k.form as Transform3D).affine_inverse() * mitlauf(n).affine_inverse() * mi.global_transform


## Welche Waende eine geschlossene Form ganz durchstoesst, steht schon beim Loslassen fest. Jede bekommt genau ihren Anteil,
## auch ueber Raumecken und bei flachem Blick, wo ein gezogener Schlitz den Uebergang zur Nachbarwand verfehlt.
## Reicht der Strahl an einer Wand eines Raums nicht durch, bleibt es dort bei Schlitzen: das Stueck haengt dann noch fest.
func waende_vormerken(k: Dictionary, form: PackedVector2Array) -> void:
	_stanzwand.clear()
	var poly := form.duplicate()
	if Wall.area2(poly) < 0.0:
		poly.reverse()
	var auge: Vector3 = (k.form as Transform3D) * (k.auge as Vector3)
	var plan := {}
	var zu_kurz := {}
	for w in level.walls:
		if w.away or w.los:
			continue
		var lage := (k.form as Transform3D).affine_inverse() * w.xf
		var von := w.inv * auge
		if absf(von.z) < 0.03:
			continue
		var voll := 0.0
		var durch := 0.0
		for r in w.rects:
			# was vor dem Schnittkoerper liegt, zaehlt nicht: bei einer Ladung waere das die Wand gegenueber
			for q in Geometry2D.intersect_polygons(poly, _schatten(k, lage, r, 0.0, -INF, k.z0)):
				voll += absf(Wall.area2(q))
				for tief in Geometry2D.intersect_polygons(q, _schatten(k, lage, r, 0.0, k.z1, k.z0)):
					for ganz in Geometry2D.intersect_polygons(tief, _schatten(k, lage, r.grow(4.0), -0.17, k.z1, k.z0)):
						durch += absf(Wall.area2(ganz))
		if voll < 0.0005:
			continue
		if durch < voll * 0.98:
			if durch > 0.0005 or voll > 0.02:
				zu_kurz[[w.cell, w.hull]] = true
			continue
		# etwas ueber den Wandrand hinaus, bei schraegem Blick weiter: hinten ist das Stueck versetzt
		w.quelle = auge
		var umrisse: Array[PackedVector2Array] = []
		for r in w.rects:
			var weit := 0.08
			for q in Geometry2D.intersect_polygons(poly, _schatten(k, lage, r, 0.0, -INF, INF)):
				weit = maxf(weit, 0.08 + w.slant(_auf_wand(k, lage, q)).length() * 0.2)
			for q in Geometry2D.intersect_polygons(poly, _schatten(k, lage, r.grow(weit), 0.0, -INF, INF)):
				var neu := _auf_wand(k, lage, q)
				var i := 0
				while i < umrisse.size():
					var m := Geometry2D.merge_polygons(umrisse[i], neu).filter(func(x: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(x))
					if m.size() == 1:
						neu = m[0]
						umrisse.remove_at(i)
						i = 0
					else:
						i += 1
				umrisse.push_back(neu)
		plan[w] = umrisse.filter(func(q: PackedVector2Array) -> bool: return absf(Wall.area2(q)) > 0.0025)
	for w: Wall in plan:
		if not zu_kurz.has([w.cell, w.hull]) and (plan[w] as Array).size():
			_stanzwand[w] = [plan[w], []]


## Waende, die eine geschlossene Form nicht glatt durchstoesst, bekommen Schlitze entlang der Linie. Bei Rechteck und Kreis zieht
## sie der fahrende Strahl, eine Ladung hat keinen. Nach waende_vormerken und vor schneiden aufrufen.
func waende_schlitzen(k: Dictionary, form: PackedVector2Array) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for i in form.size() + 2: # etwas Ueberstand, damit sich der Ring schliesst
		a.push_back((k.form as Transform3D) * _im_kegel(k, form[i % form.size()], k.z0))
		b.push_back((k.form as Transform3D) * _im_kegel(k, form[i % form.size()], k.z1))
	var grob := AABB(a[0], Vector3.ZERO)
	for i in a.size():
		grob = grob.expand(a[i]).expand(b[i])
	for w in level.walls:
		if w.away or w.los or _stanzwand.has(w):
			continue
		var hier := w.inv * grob
		if not w.rects.any(func(r: Rect2) -> bool: return AABB(Vector3(r.position.x - 0.3, r.position.y - 0.3, -0.2), Vector3(r.size.x + 0.6, r.size.y + 0.6, 0.25)).intersects(hier)):
			continue
		var war := false
		var da := false
		for i in a.size():
			var h := w.hit(a[i], b[i])
			if i > 0 and (h == Vector2.INF or not war) and w.quer(a[i - 1], b[i - 1], a[i], b[i]):
				w.am_rand = true
				da = true
			if h == Vector2.INF:
				if war:
					w.raus(a[i], b[i])
				war = false
				continue
			if war:
				w.draw(h)
			elif i > 0:
				w.rein(h, a[i - 1], b[i - 1])
			else:
				w.last = h
			if (w._rand(h)[0] as float) < 0.0:
				w.am_rand = true
			war = true
			da = true
		if da:
			w.last_tick = tick
			w.nachsehen = tick + 2
			if not hot_walls.has(w):
				hot_walls.push_back(w)


func _waende_stanzen() -> void:
	for w: Wall in _stanzwand:
		for q: PackedVector2Array in _stanzwand[w][0]:
			w.queue.push_back(Wall._simple(q))
			w.blobs.push_back(q)
		w.last_tick = tick
		w.am_rand = true
		w.nachsehen = tick + 2
		w.side = signf((w.inv * w.quelle).z + 0.08)
		if not hot_walls.has(w):
			hot_walls.push_back(w)
	_stanzwand.clear()


## Ein Rechteck der Wand in der Tiefe z, vom Auge auf die Zeichenebene geworfen. Es zaehlt nur, was zwischen den Tiefen
## hinten und vorn der Form liegt.
static func _schatten(k: Dictionary, lage: Transform3D, r: Rect2, z: float, hinten: float, vorn: float) -> PackedVector2Array:
	var e: Vector3 = k.auge
	var p: Array[Vector3] = []
	for q: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		p.push_back(lage * Vector3(q.x, q.y, z))
	for g: Array in [[minf(vorn, e.z - 0.05), 1.0], [hinten, -1.0]]:
		if absf(g[0]) == INF:
			continue
		var neu: Array[Vector3] = []
		for i in p.size():
			var a := p[i]
			var b := p[(i + 1) % p.size()]
			var da: float = (g[0] - a.z) * g[1]
			var db: float = (g[0] - b.z) * g[1]
			if da >= 0.0:
				neu.push_back(a)
			if (da >= 0.0) != (db >= 0.0):
				neu.push_back(a.lerp(b, da / (da - db)))
		p = neu
	var aus := PackedVector2Array()
	for q in p:
		var v := e + (q - e) * (e.z / (e.z - q.z))
		aus.push_back(Vector2(v.x, v.y))
	if aus.size() > 2 and Wall.area2(aus) < 0.0:
		aus.reverse()
	return aus if aus.size() > 2 else PackedVector2Array()


## Umriss von der Zeichenebene auf die Vorderseite der Wand geworfen
static func _auf_wand(k: Dictionary, lage: Transform3D, q: PackedVector2Array) -> PackedVector2Array:
	var zurueck := lage.affine_inverse()
	var a := zurueck * (k.auge as Vector3)
	var aus := PackedVector2Array()
	for v in q:
		var x := zurueck * Vector3(v.x, v.y, 0)
		x = a + (x - a) * (a.z / (a.z - x.z))
		aus.push_back(Vector2(x.x, x.y))
	if Wall.area2(aus) < 0.0:
		aus.reverse()
	return aus


## Punkt der Zeichenebene, entlang der Sicht in die Tiefe z geschoben
static func _im_kegel(k: Dictionary, v: Vector2, z: float) -> Vector3:
	var e: Vector3 = k.auge
	return e + (Vector3(v.x, v.y, 0) - e) * ((e.z - z) / e.z)


## Kann der Schnittkoerper den Kasten beruehren? Lieber einmal zu oft ja.
static func _trifft(k: Dictionary, rahmen: Rect2, lage: Transform3D, kiste: AABB) -> bool:
	var ecken := [rahmen.position, rahmen.end, Vector2(rahmen.position.x, rahmen.end.y), Vector2(rahmen.end.x, rahmen.position.y)]
	var form := AABB(_im_kegel(k, ecken[0], k.z0), Vector3.ZERO)
	for v: Vector2 in ecken:
		form = form.expand(_im_kegel(k, v, k.z0)).expand(_im_kegel(k, v, k.z1))
	form = form.grow(0.01)
	if not form.intersects(lage * kiste):
		return false
	return (lage.affine_inverse() * form).intersects(kiste)


## Ein Schnitt um eine Raumecke trifft mehrere Waende. Jedes Stueck reicht dort bis an den Wandrand und haengt an der
## Nachbarwand, bis auch deren Seite getrennt ist. Ist sie das, reisst die Kante, auch wenn das Nachbarstueck selbst noch
## weiter hinten haengt: sonst hielte der Gangboden ein Stueck Wand fest, das vorn neben der Tuer rundum geschnitten ist.
func _wandraender() -> void:
	var neu := false
	for w in hot_walls:
		if w.am_rand and (tick - w.last_tick == 2 or w.nachsehen == tick or tick - w.last_tick < 2 and tick % 6 == 0):
			w.pruefen = true
		if w.pruefen:
			w.zerfall()
			neu = true
	if not neu:
		return
	var stuecke := []
	for w in hot_walls:
		for i in w.offen.size():
			stuecke.push_back([w, i, false]) # Wand, Nummer, haengt fest
	for s: Array in stuecke:
		var w: Wall = s[0]
		var n := w.xf.basis.z
		var orte := w.kontakte(w.offen[s[1]])
		var fest := 0
		for q: Array in orte:
			var hier := false
			for o: Wall in level.walls:
				if o == w or o.hull != w.hull or o.away:
					continue
				if absf((o.inv * (q[0] as Vector3)).z) > 0.1:
					continue
				for weg: Vector3 in [n * 0.04, -n * 0.04, (q[1] as Vector3) * 0.04]:
					hier = hier or o.stoff((q[0] as Vector3) + weg) == 0
			fest += int(hier)
		s[2] = fest > maxi(1, orte.size() / 5) # die Schnitte beider Waende treffen sich am Rand nie ganz genau
	for s: Array in stuecke:
		if not s[2]:
			var w: Wall = s[0]
			var p := w.offen[s[1]]
			w.queue.push_back(Wall._simple(p))
			w.blobs.push_back(p)
			w.pruefen = true


## Strahl nur auf bestimmte Teile, fuer die Pruefung.
func beam_auf(teile: Array[Solid], a: Vector3, b: Vector3, joined: bool) -> void:
	var vor := [last_a, last_b] if joined else []
	for s in teile:
		if is_instance_valid(s.node):
			_mark(s, a, b, vor)
			if s.fixed and not hot.has(s):
				hot.push_back(s)
	last_a = a
	last_b = b


## Teil des Strahls, der nahe am Koerper verlaeuft.
static func _clip(box: AABB, a: Vector3, b: Vector3) -> Array:
	var t0 := 0.0
	var t1 := 1.0
	var d := b - a
	for k in 3:
		if absf(d[k]) < 1e-9:
			if a[k] < box.position[k] or a[k] > box.end[k]:
				return []
			continue
		var u := (box.position[k] - a[k]) / d[k]
		var v := (box.end[k] - a[k]) / d[k]
		t0 = maxf(t0, minf(u, v))
		t1 = minf(t1, maxf(u, v))
	if t1 - t0 < 1e-4:
		return []
	return [a + d * t0, a + d * t1]


## vor: Strahl im letzten Tick, falls er schon lief. Ein schneller Hieb ist zwischen zwei Ticks weiter als ein kleines Teil
## breit ist, deshalb beginnt und endet die Bahn nicht am ersten und letzten Treffer, sondern einen Strahl davor und danach.
func _mark(s: Solid, wa: Vector3, wb: Vector3, vor := []) -> void:
	if s.size * s.mi.global_basis.get_scale().x < 0.02:
		return
	s.grain = minf(s.size, 1.2 / s.mi.global_basis.get_scale().x) # auch an riesigen Teilen zaehlt ein kleiner Schnitt
	var inv := s.mi.global_transform.affine_inverse()
	var a := inv * wa
	var b := inv * wb
	var box := s.mi.mesh.get_aabb().grow(s.size * 0.06)
	var near := _clip(box, a, b)
	var lief := s.last_tick == tick - 1 and not s.c0.is_empty()
	if vor.is_empty():
		if near.is_empty():
			_commit(s)
			return
		if not lief:
			_ansetzen(s, a, b, near)
			return
	else:
		var pa := inv * (vor[0] as Vector3)
		var pb := inv * (vor[1] as Vector3)
		if near.is_empty() and lief: # eben hinausgefahren
			var e: Array = s.trail[-1] if s.trail.size() else [s.a0, s.b0, s.c0]
			_ziehen(s, a, b, _wie(e[0], e[1], e[2], a, b))
			_absetzen(s)
			return
		if near.is_empty(): # ganz uebersprungen?
			var schritt := maxf(pa.distance_to(a), pb.distance_to(b))
			if schritt < s.size * 0.1:
				return
			var n := clampi(ceili(schritt / (s.size * 0.15)), 2, 12)
			for k in range(1, n):
				var qa := pa.lerp(a, float(k) / n)
				var qb := pb.lerp(b, float(k) / n)
				var q := _clip(box, qa, qb)
				if q.is_empty():
					continue
				_ansetzen(s, pa, pb, _wie(qa, qb, q, pa, pb))
				_ziehen(s, a, b, _wie(qa, qb, q, a, b))
				_absetzen(s)
				return
			return
		if not lief:
			_ansetzen(s, pa, pb, _wie(a, b, near, pa, pb))
	_ziehen(s, a, b, near)


func _absetzen(s: Solid) -> void:
	_commit(s)
	s.c0 = []
	s.trail = []
	s.plane = {}
	s.last_tick = tick


## Derselbe Abschnitt auf einem anderen Strahl.
static func _wie(a: Vector3, b: Vector3, near: Array, na: Vector3, nb: Vector3) -> Array:
	var l := maxf(a.distance_to(b), 1e-6)
	return [na.lerp(nb, a.distance_to(near[0]) / l), na.lerp(nb, a.distance_to(near[1]) / l)]


func _ansetzen(s: Solid, a: Vector3, b: Vector3, near: Array) -> void:
	_commit(s)
	s.zug += 1
	s.a0 = a
	s.b0 = b
	s.c0 = near
	s.trail = []
	s.plane = {}
	s.draft = {}
	s.last_tick = tick


func _ziehen(s: Solid, a: Vector3, b: Vector3, near: Array) -> void:
	s.last_tick = tick
	# Eine Bahn behaelt ihre Schnittebene, solange der Strahl nahe daran bleibt. Kurven werden zu mehreren Ebenen.
	var tol := s.grain * 0.01
	if s.plane.is_empty() and s.trail.size():
		var w := Slicer.sweep(s.a0, s.b0, a, b, s.c0, near, 0.0)
		if w.size() and Slicer.weite(s.c0, near).length() > s.grain * 0.1:
			for q: Array in s.trail:
				if _off(w, q[2]) > tol:
					_commit(s)
					break
			if s.trail.size():
				s.plane = {"n": w.n, "d": w.d}
	elif s.plane.size() and (_off(s.plane, near) > tol or (s.b0 - s.a0).angle_to(b - a) > 0.6):
		_commit(s) # Knick, oder das Teil hat sich im Strahl weit gedreht
	s.trail.push_back([a, b, near])


static func _off(w: Dictionary, near: Array) -> float:
	return maxf(absf((w.n as Vector3).dot(near[0]) - w.d), absf((w.n as Vector3).dot(near[1]) - w.d))


## Schliesst das laufende ebene Stueck ab und beginnt am letzten Strahl ein neues.
func _commit(s: Solid) -> void:
	if s.trail.is_empty():
		return
	var e: Array = s.trail[s.trail.size() - 1]
	var w := Slicer.sweep(s.a0, s.b0, e[0], e[1], s.c0, e[2], s.grain * 0.012, s.plane)
	var moved := Slicer.weite(s.c0, e[2]).length()
	if w.is_empty() or moved < s.grain * 0.004:
		return
	w = _einrasten(s, w, e[2])
	s.draft = {}
	s.plane = {}
	s.frisch = true
	for x: Dictionary in Slicer.teilen(w, s.grain * 0.012):
		x["neu"] = true
		x["zug"] = s.zug
		s.fresh.push_back(x)
	if not s.ebenen.has([w.n, w.d]):
		s.ebenen.push_back([w.n, w.d])
		if s.ebenen.size() > 300:
			s.ebenen.pop_front()
	# Das naechste Stueck beginnt genau auf dieser Ebene, nicht am Strahl daneben. Sonst bleibt in Kurven zwischen zwei
	# Stuecken eine Stufe von einem Zentimeter offen, und daran haelt das Teil fest, obwohl der Schnitt rundum laeuft.
	var auf := func(p: Vector3) -> Vector3: return p - (w.n as Vector3) * ((w.n as Vector3).dot(p) - (w.d as float))
	s.a0 = auf.call(e[0])
	s.b0 = auf.call(e[1])
	s.c0 = (e[2] as Array).map(auf)
	s.trail = []


## Wer eine Linie nachzieht, trifft sie nie genau. Liegt die neue Bahn praktisch auf einer alten, gilt deren Ebene:
## sonst entstuenden zwei fast gleiche Schnittflaechen und hauchduenne Splitter dazwischen.
func _einrasten(s: Solid, w: Dictionary, zuletzt: Array) -> Dictionary:
	var tol := s.grain * 0.012
	for alt: Array in s.ebenen:
		var n: Vector3 = alt[0]
		var d: float = alt[1]
		var gleich := n.dot(w.n)
		if absf(gleich) < 0.999:
			continue
		var weit := 0.0
		for p: Vector3 in s.c0 + zuletzt:
			weit = maxf(weit, absf(n.dot(p) - d))
		if weit > tol:
			continue
		var q := []
		for p: Vector3 in w.q:
			q.push_back(p - n * (n.dot(p) - d))
		if gleich < 0.0:
			q = [q[3], q[2], q[1], q[0]]
		var box := AABB(q[0], Vector3.ZERO).expand(q[1]).expand(q[2]).expand(q[3])
		return {"n": n, "d": d, "q": q, "box": box}
	return w


## Zwischenstand der laufenden Bahn, ohne sie zu beenden: gerade Schnitte bleiben so ein einziges Stueck.
func _sketch(s: Solid) -> void:
	if s.trail.is_empty() or s.plane.is_empty():
		return
	var e: Array = s.trail[s.trail.size() - 1]
	var w := Slicer.sweep(s.a0, s.b0, e[0], e[1], s.c0, e[2], s.grain * 0.012, s.plane)
	if w.size() and Slicer.teilen(w, 0.0).size() == 1:
		w = _einrasten(s, w, e[2])
		w["draft"] = true
		s.draft = w
		s.dirty = true


## Angefangene Schnitte gelten auf den neuen Stuecken weiter (shift: neuer Mittelpunkt im alten Koerper).
static func _inherit(from: Solid, to: Solid, p: Dictionary, shift: Vector3, scl: Vector3) -> void:
	for k: Dictionary in from.stanzen: # noch nicht gerechnete Formen gehen auf das Stueck ueber
		var x := k.duplicate()
		x.lage = (k.lage as Transform3D) * Transform3D(Basis.from_scale(Vector3.ONE / scl), shift / scl)
		var nach := (x.lage as Transform3D).affine_inverse()
		x.keile = []
		for w: Dictionary in k.keile:
			var e: Array = (w.q as Array).map(func(q: Vector3) -> Vector3: return nach * ((k.lage as Transform3D) * q))
			var y := Slicer.wedge(e[0], e[1], e[2], e[3])
			if y.size():
				y["neu"] = true
				x.keile.push_back(y)
		to.stanzen.push_back(x)
		to.last_tick = maxi(to.last_tick, 0)
	if not scl.is_equal_approx(Vector3.ONE * scl.x) or not p.has("g"):
		return
	to.soup = p
	to.g = Slicer.moved(p.g, scl.x, shift)
	p.erase("g")
	var move := func(q: Vector3) -> Vector3: return q * scl - shift
	for list: Array in [p.open, from.fresh, from.klein]:
		for w: Dictionary in list:
			var q: Array = (w.q as Array).map(move)
			# Normale und Abstand uebernehmen statt neu rechnen: Bahnen in derselben Ebene muessen genau gleich bleiben
			var x := {"n": w.n, "d": (w.d as float) * scl.x - (w.n as Vector3).dot(shift), "q": q, "box": AABB(q[0], Vector3.ZERO).expand(q[1]).expand(q[2]).expand(q[3])}
			for k: String in ["draft", "lage", "zug"]:
				if w.has(k):
					x[k] = w[k]
			(to.wedges if is_same(list, p.open) else (to.fresh if is_same(list, from.fresh) else to.klein)).push_back(x)
	to.zug = from.zug
	for e: Array in from.ebenen:
		to.ebenen.push_back([e[0], (e[1] as float) * scl.x - (e[0] as Vector3).dot(shift)])
	if from.c0.size():
		to.a0 = move.call(from.a0)
		to.b0 = move.call(from.b0)
		to.c0 = from.c0.map(move)
		for t: Array in from.trail:
			to.trail.push_back([move.call(t[0]), move.call(t[1]), (t[2] as Array).map(move)])
		to.last_tick = from.last_tick
		if from.plane.size():
			to.plane = {"n": from.plane.n, "d": from.plane.d * scl.x - (from.plane.n as Vector3).dot(shift)}
	elif to.fresh.size():
		to.last_tick = 0


func _cables(a: Vector3, b: Vector3, sw: Dictionary, dt: float) -> void:
	for f in Fischernetz.alle:
		f.schneiden(a, b, sw, dt)
	var todo := Cable.all.duplicate()
	while todo.size(): # das abgetrennte Ende kommt noch einmal dran: ein Kabel kann die Schnittflaeche mehrmals queren
		var c: Cable = todo.pop_back()
		if c.pts[c.pts.size() / 2].distance_to(a) > 14.0:
			continue
		var done := false
		if sw.size():
			for i in c.pts.size() - 1:
				if Slicer.crosses(sw, c.pts[i], c.pts[i + 1]):
					var bisher := Cable.all.duplicate()
					c.cut(i, c.pts[i])
					for neu: Cable in Cable.all:
						if not bisher.has(neu):
							todo.push_back(neu)
					done = true
					break
		if not done:
			c.burn(a, b, dt)


func _brackets(a: Vector3, b: Vector3, sw: Dictionary, dt: float) -> void:
	for q: Dictionary in level.brackets.duplicate():
		if not is_instance_valid(q.node):
			level.brackets.erase(q)
			continue
		var n: Node3D = q.node
		var at := n.global_position
		if at.distance_to(a) > 5.0:
			continue
		var gone := false
		if sw.size():
			for d: Vector3 in [n.global_basis.x, n.global_basis.y, n.global_basis.z]:
				gone = gone or Slicer.crosses(sw, at - d * 0.05, at + d * 0.05)
		if Geometry3D.get_closest_point_to_segment(at, a, b).distance_to(at) < 0.12:
			q.heat += dt
			if randf() < 0.3:
				Fx.sparks(at, a - b)
			gone = gone or q.heat > 0.3
		if gone:
			Fx.sparks(at, a - b)
			level.brackets.erase(q)
			(q.loot as Loot).unmount(n)


# --- Auftraege -------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	tick += 1
	clock = Time.get_ticks_msec() / 1000.0
	_collect()
	while _pairs.size() and _pairs[0][0] <= tick:
		var q: Array = _pairs.pop_front()
		if is_instance_valid(q[1]) and is_instance_valid(q[2]):
			q[1].remove_collision_exception_with(q[2])
	for k in range(hot.size() - 1, -1, -1):
		if not is_instance_valid(hot[k].node) or hot[k].node.is_queued_for_deletion():
			hot.remove_at(k)
	var all: Array = hot.duplicate()
	all.append_array(live.values())
	for s: Solid in all:
		if s.last_tick < 0 or not is_instance_valid(s.node):
			continue
		if tick - s.last_tick > 1:
			_commit(s)
		elif tick % 9 == 0 and s.trail.size() > 3 and s.task < 0:
			_sketch(s)
		if s.task >= 0 or jobs.size() >= 2:
			continue
		if s.fresh.size() or s.dirty or s.stanzen.size():
			_start(s)
		elif (s.frisch or s.wartet >= 0) and tick - s.last_tick > 1: # Zug zu Ende
			_start(s, true)
	_wandraender()
	var ende := hot_walls.filter(func(w: Wall) -> bool: return w.bahn.size() > 0 and tick - w.last_tick > 1)
	if ende.any(func(w: Wall) -> bool: return w.ring):
		for w: Wall in ende:
			if not w.ring:
				w.schliessen()
	for w: Wall in ende:
		w.bahn.clear()
		w.ring = false
	for w in hot_walls:
		if w.queue.size() and w.mi.mesh.get_surface_count() == 0: # von dieser Wand ist nichts mehr da
			w.queue.clear()
		if w.queue.size() and w.task < 0 and wall_jobs.size() < 2:
			var von := w.vorlage()
			w.out = {}
			w.ready = false
			var poly: PackedVector2Array = w.queue.pop_front()
			if threads:
				w.task = WorkerThreadPool.add_task(w.compute.bind(von, poly, w.slant(poly), clock))
			else:
				w.task = 0
				w.compute(von, poly, w.slant(poly), clock, Pace.make(get_tree()))
			wall_jobs.push_back(w)
	if _stellen.size() and tick % 10 == 0:
		_nachzuegler()
	for k: int in live.keys():
		var s: Solid = live[k]
		if s.task < 0 and (not is_instance_valid(s.node) or tick - s.last_tick > 3600):
			live.erase(k)


## Beim Beenden erst alle Hintergrundauftraege abwarten.
func _exit_tree() -> void:
	if not threads:
		return
	for s in jobs:
		WorkerThreadPool.wait_for_task_completion(s.task)
	for w in wall_jobs:
		WorkerThreadPool.wait_for_task_completion(w.task)
	jobs.clear()
	wall_jobs.clear()


func busy() -> bool:
	return jobs.size() > 0 or wall_jobs.size() > 0 or hot.any(func(s: Solid) -> bool: return (s.fresh.size() > 0 or s.frisch or s.wartet >= 0) and is_instance_valid(s.node)) or live.values().any(func(s: Solid) -> bool: return (s.fresh.size() > 0 or s.frisch or s.wartet >= 0) and is_instance_valid(s.node)) or hot_walls.any(func(w: Wall) -> bool: return w.queue.size() > 0)


func _start(s: Solid, lupe := false) -> void:
	if lupe:
		s.frisch = false
	if s.g.is_empty() and s.raw.is_empty():
		for k in s.mi.mesh.get_surface_count():
			s.raw.push_back(s.mi.mesh.surface_get_arrays(k))
	var ws := s.fresh.filter(func(w: Dictionary) -> bool: return w.zug == s.fresh[0].zug)
	s.fresh = s.fresh.slice(ws.size())
	var st := s.stanzen
	s.stanzen = []
	s.schub = ((st[-1].lage as Transform3D).affine_inverse().basis * Vector3.BACK).normalized() if st.size() else Vector3.ZERO
	lupe = lupe or st.size() > 0 # ein kleiner Kern soll nicht auf den naechsten Durchgang warten
	var every := s.wedges.filter(func(w: Dictionary) -> bool: return not w.has("draft")) + ws
	if s.draft.size() and s.fresh.is_empty():
		ws.push_back(s.draft)
		every.push_back(s.draft)
	s.dirty = false
	s.laeuft = tick - s.last_tick <= 1 and s.c0.size() > 0
	s.parts = []
	jobs.push_back(s)
	s.ready = false
	if threads:
		s.task = WorkerThreadPool.add_task(_work.bind(s, ws, every, clock, s.mi.global_basis.get_scale(), s.node is Loot and (s.node as Loot).freeze, null, lupe, st))
	else:
		s.task = 0
		_work(s, ws, every, clock, s.mi.global_basis.get_scale(), s.node is Loot and (s.node as Loot).freeze, Pace.make(get_tree()), lupe, st)


static func _work(s: Solid, ws: Array, every: Array, now: float, scl: Vector3, pinned: bool, pace: Pace = null, lupe := false, st := []) -> void:
	await _calc(s, ws, every, now, scl, pinned, pace, lupe, st)
	s.ready = true


static func _calc(s: Solid, ws: Array, every: Array, now: float, scl: Vector3, pinned: bool, pace: Pace, lupe := false, st := []) -> void:
	var t0 := Time.get_ticks_msec()
	if s.g.is_empty():
		s.soup = await Slicer.soup_of(s.raw, pace)
		s.raw = []
		s.g = await Slicer.lattice(s.soup.v, pace, s.fine)
	var hits := 0
	var lang := (s.g.box as AABB).get_longest_axis_size()
	for w: Dictionary in ws:
		if not w.has("lage"):
			await Slicer.ruecken(s.soup, w, s.wedges + s.klein + ws, lang, pace)
	for w: Dictionary in ws: # was nichts kappt, muss spaeter auch nicht zerteilen
		var n: int = await Slicer.sever(s.g, [w], pace)
		hits += n
		if n == 0 and not w.has("draft") and not Slicer.beteiligt(s.g, w):
			every.erase(w)
			s.klein.push_back(w)
	for k: Dictionary in st:
		for w: Dictionary in k.keile:
			await Slicer.ruecken(s.soup, w, s.wedges + s.klein + ws + k.keile, lang, pace)
		var n: int = await Slicer.stanzen(s.g, k, s.soup.v, pace)
		hits += n
		(every if n > 0 else s.klein).append_array(k.keile)
	s.klein = s.klein.slice(-160)
	s.wedges = every
	var fuge := minf(0.006 / scl.x, s.size * 0.012)
	var parts: Array = []
	var t1 := Time.get_ticks_msec()
	if hits > 0 or s.wartet >= 0 and not s.laeuft:
		var zuege := [s.wartet, s.zug, ws[0].get("zug", s.zug) if ws.size() else s.zug]
		s.wartet = -1
		s.comp = Slicer.flood(s.g)
		var most := 0
		for k in s.comp:
			most = maxi(most, k + 1)
		if most > 1:
			t1 = Time.get_ticks_msec()
			# Trennt schon die laufende Bahn, steckt der Strahl noch im letzten Rest: der reisst mit durch. Sonst blieben dort
			# ganze Flaechen ungeteilt und ragten ueber den Schnitt hinaus.
			var ganz := every.map(func(w: Dictionary) -> Dictionary: return Slicer.laenger(w, (s.g.cell as float) * 2.0) if w.has("draft") else w)
			# Der Strahl teilt auch dort, wo das Gitter nichts mehr zu kappen fand: ein Rohr ist oft nur eine Zelle dick
			for w: Dictionary in s.klein:
				if w.has("zug") and zuege.has(w.zug):
					ganz.push_back(w)
			parts = await Slicer.cut_solid(s.soup, s.g, ganz, now, fuge, pace)
			# Dasselbe Rohr gilt im Gitter schon als durch, wenn der Strahl erst in seiner Mitte ist. Solange er noch laeuft, faellt
			# es nicht: Sonst traefe der Rest des Zugs zwei Stuecke, von denen keines weiss, dass es am anderen haengt.
			if parts.size() and s.laeuft and await Brocken.haut_haelt(parts, ganz, fuge, pace):
				parts = []
				s.wartet = zuege[2]
			if parts.size():
				s.comp = s.g.comp
	var bahnen: Array = every + s.klein # die Lupe streicht gleich, was erledigt ist
	var nah := parts.is_empty() and lupe
	if nah: # nichts Grosses ab: ist es etwas Kleines?
		parts = await Slicer.lupe(s.soup, s.g, every + s.klein, now, fuge, pace, st)
		if parts.size():
			s.comp = PackedInt32Array()
			s.comp.resize((s.g.p as PackedVector3Array).size())
			s.klein = s.klein.filter(func(w: Dictionary) -> bool: return not w.has("fertig"))
			every = every.filter(func(w: Dictionary) -> bool: return not w.has("fertig"))
	if parts.is_empty():
		if every.size() and st.is_empty(): # ein Kern, der noch am Grund haengt, schwaecht das Teil selbst nicht
			s.hold = Slicer.hold(s.g, every[every.size() - 1])
		return
	var tb := Time.get_ticks_msec()
	parts = await Brocken.ordnen(parts, s.g.p, s.comp, lang, fuge, bahnen, pace, nah) # was sich nirgends beruehrt, haengt nicht zusammen
	if parts.is_empty(): # beruehrt sich noch alles: der Schnitt war nicht durch
		return
	var t2 := Time.get_ticks_msec()
	var keep := []
	for k in parts.size():
		keep.push_back(not s.fixed and not pinned)
		if _big(parts[k], (s.g.box as AABB).get_longest_axis_size(), true):
			if nah and k > 0:
				parts[k]["g"] = await Slicer.lattice(parts[k].v, pace)
				parts[k]["open"] = []
			else:
				parts[k]["g"] = await Slicer.inherit(s.g, s.comp, k, parts[k], every, pace)
	var t3 := Time.get_ticks_msec()
	await Slicer.finish(parts, scl, keep, pace)
	parts[0]["zeiten"] = "%d Dreiecke, %d Keile: Kappen %d, Teilen %d, davon Ordnen %d, Gitter %d, Abschluss %d ms" % [s.soup.v.size() / 3, every.size(), t1 - t0, t2 - t1, t2 - tb, t3 - t2, Time.get_ticks_msec() - t3]
	parts[0]["ms"] = Time.get_ticks_msec() - t0
	s.parts = parts


func _collect() -> void:
	for s: Solid in jobs.duplicate():
		if not s.ready:
			continue
		if threads:
			WorkerThreadPool.wait_for_task_completion(s.task)
		s.task = -1
		jobs.erase(s)
		if s.parts.is_empty() and is_instance_valid(s.node) and s.node is Loot:
			(s.node as Loot).hold = s.hold
		if s.parts.size() > 1 and is_instance_valid(s.node) and not s.node.is_queued_for_deletion():
			stats.cuts += 1
			if s.parts[0].ms > stats.slowest:
				stats.slowest = s.parts[0].ms
				stats["detail"] = s.parts[0].zeiten
			if s.fixed:
				_split_fixed(s)
			else:
				_split_loot(s)
	for w: Wall in wall_jobs.duplicate():
		if w.ready:
			if threads:
				WorkerThreadPool.wait_for_task_completion(w.task)
			w.task = -1
			wall_jobs.erase(w)
			_open_wall(w)


# --- Ergebnis: lose Koerper -------------------------------------------------------------------------

static func _big(p: Dictionary, whole: float, early := false) -> bool:
	if early:
		return (p.v as PackedVector3Array).size() >= 12
	return (p.v as PackedVector3Array).size() >= 12 and p.has("g") and (p.g.p as PackedVector3Array).size() > 6 and (p.box as AABB).get_longest_axis_size() > minf(whole * 0.06, 0.06)


func _split_loot(s: Solid) -> void:
	var l := s.node as Loot
	live.erase(l.get_instance_id())
	seam.clear_on(l)
	var whole: float = l.mesh_i.mesh.get_aabb().get_longest_axis_size()
	var total := 0.0
	for p: Dictionary in s.parts:
		total += p.vol
	total = maxf(total, 1e-9)
	var xf := l.global_transform
	var bahn := mitlauf(l) # die Stuecke behalten die Schnittlinie des Ganzen
	var com := xf.origin
	var v := l.linear_velocity
	var w := l.angular_velocity
	if not l.freeze:
		var st := PhysicsServer3D.body_get_direct_state(l.get_rid())
		if st:
			com = xf.origin + st.center_of_mass
	# Halterungen bleiben an dem Stueck, an dem sie sitzen
	var mounts := []
	for p in s.parts:
		mounts.push_back([])
	for m in l.mounts:
		var at := xf.affine_inverse() * m.global_position
		var bi := 0
		var bd := INF
		for i in s.g.p.size():
			var d := at.distance_squared_to(s.g.p[i])
			if d < bd:
				bd = d
				bi = s.comp[i]
		mounts[bi].push_back(m)
	var main := 0
	for k in s.parts.size():
		if (mounts[k] as Array).size() * 1e6 + s.parts[k].vol > (mounts[main] as Array).size() * 1e6 + s.parts[main].vol:
			main = k
	var kg := l.kg
	var value := l.value
	var share := l.share
	var frozen := l.freeze
	var root: String = l.title.trim_suffix(" (Teil)")
	var push: Vector3 = xf.basis * (s.schub if s.schub != Vector3.ZERO else (s.wedges[-1].n as Vector3 if s.wedges.size() else Vector3.UP))
	var main_c: Vector3 = xf * (s.parts[main].center as Vector3 if not frozen else (s.parts[main].box as AABB).get_center())
	var recoil := Vector3.ZERO
	for k in s.parts.size():
		var p: Dictionary = s.parts[k]
		if k == main:
			continue
		var c: Vector3 = xf * (p.center as Vector3 if not frozen else (p.box as AABB).get_center())
		if not _big(p, whole) or (p.vol < total * 0.003 and (p.box as AABB).get_longest_axis_size() < 0.08 and (mounts[k] as Array).is_empty()):
			Fx.sparks(c, push)
			continue
		var f: float = p.vol / total
		var free: bool = (mounts[k] as Array).is_empty()
		if frozen and free:
			Slicer.recentre(p)
		var o := _piece(l.id, root + " (Teil)", kg * f, int(value * f * 0.6), p, Transform3D(xf.basis, c if frozen and free else (xf.origin if frozen else c)), l.mesh_i.material_override, mounts[k], [], l.luft)
		o.share = share * f
		_erben(o, bahn)
		_carry_on(s, o, p, xf)
		o.info = l.info
		var away := push * signf(push.dot(c - main_c)) if absf(push.dot(c - main_c)) > 0.001 else push
		var j := away * 0.12 * minf(o.mass, l.mass)
		o.linear_velocity = v + w.cross(c - com) + j / o.mass
		o.angular_velocity = w
		recoil -= j
		o.add_collision_exception_with(l)
		_pairs.push_back([tick + 42, o, l])
		if root.begins_with("Treibstofftank"):
			o.vent = xf.basis.inverse() * away * minf(90.0, o.mass * 5.0)
	var mp: Dictionary = s.parts[main]
	var mf: float = mp.vol / total
	l.reshape(mp)
	l.hold = 1.0
	l.kg = kg * mf
	l.mass = maxf(l.kg, 0.25)
	l.value = int(value * mf * (1.0 if mf > 0.9 else 0.8))
	l.share = share * mf
	if l.share < 0.75:
		l.title = root + " (Teil)"
	if frozen:
		var ms: Array[Node3D] = []
		ms.assign(mounts[main])
		l.mounts = ms
		if ms.is_empty():
			l.loosen()
	else:
		l.global_transform = Transform3D(xf.basis, main_c)
		l.versatz += xf.affine_inverse() * main_c
		l.linear_velocity = v + w.cross(main_c - com) + recoil / l.mass
		l.reset_physics_interpolation()
	_erben(l, bahn)
	_carry_on(s, l, mp, xf)
	_system_fails(l, root)
	split.emit(root, l.share < 0.75)


func _carry_on(s: Solid, l: Loot, p: Dictionary, xf: Transform3D) -> void:
	var n := Solid.new()
	n.node = l
	n.mi = l.mesh_i
	n.size = l.mesh_i.mesh.get_aabb().get_longest_axis_size()
	live[l.get_instance_id()] = n
	var now := l.global_transform if l.is_inside_tree() else l.transform
	_inherit(s, n, p, xf.affine_inverse() * now.origin, Vector3.ONE)


func _piece(id: String, title: String, kg: float, value: int, p: Dictionary, xf: Transform3D, mat: Material, mounts: Array, shapes: Array[Shape3D] = [], luft := 1.0) -> Loot:
	var o := Loot.make(id, title, kg, value)
	o.luft = luft
	o.data = p
	o.forms = shapes
	o.look = mat
	o.is_module = true
	o.piece = true
	o.transform = xf
	o.mounts.assign(mounts)
	for q: Dictionary in level.brackets:
		if mounts.has(q.node):
			q.loot = o
	level.add_child(o)
	pieces.push_back(o)
	stats.pieces += 1
	for k in range(pieces.size() - 1, -1, -1):
		if not is_instance_valid(pieces[k]) or pieces[k].is_queued_for_deletion():
			pieces.remove_at(k)
	if pieces.size() > MAX_PIECES: # die kleinsten Splitter raeumen
		var least: Loot = null
		for x in pieces:
			if x.mounts.is_empty() and (least == null or x.size < least.size) and x != o:
				least = x
		if least:
			pieces.erase(least)
			least.queue_free()
	return o


## Zerschnittene Systeme fallen aus.
func _system_fails(l: Loot, root: String) -> void:
	if l.field:
		l.field.queue_free()
		l.field = null
	match l.id:
		"reaktor":
			if is_instance_valid(level.reactor_field):
				level.reactor_field.queue_free()
				level.reactor_light.light_energy = 0.4
				level.reactor_light.set_meta("e", 0.8)
				level.flicker.push_back(level.reactor_light)
			for k in 4:
				Fx.sparks(l.global_position + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5), Vector3.UP)
		"tank", "f_tank":
			if root.begins_with("Treibstofftank"):
				for k in 3:
					Fx.dust(l.global_position, Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5))
		"batteriekern", "navcomputer":
			Fx.sparks(l.global_position, Vector3.UP)


# --- Ergebnis: fest verbaute Teile ---------------------------------------------------------------------

## Beruehrt dieser Punkt Wand oder Huelle?
func _anchored(p: Vector3) -> bool:
	for w in level.walls:
		if w.away:
			continue
		var q := w.inv * p
		if q.z > 0.13 or q.z < -0.3:
			continue
		var x := Vector2(q.x, q.y)
		for r in w.rects:
			if r.grow(0.05).has_point(x):
				var gone := false
				for h in w.holes:
					gone = gone or Geometry2D.is_point_in_polygon(x, h)
				if not gone:
					return true
	return false


func _split_fixed(s: Solid) -> void:
	var xf := s.mi.global_transform
	var rot := Transform3D(xf.basis.orthonormalized(), xf.origin)
	var held := PackedInt32Array()
	held.resize(s.parts.size())
	var shell := s.node.has_meta("schale")
	var count := PackedInt32Array()
	count.resize(s.parts.size())
	for i in range(0, s.g.p.size(), 2):
		count[s.comp[i]] += 1
	var trag := level.trag if level.trag and level.trag.kennt(s.node) else null
	if trag:
		held = trag.halt(s, s.parts.size())
	for i in range(0, 0 if trag else s.g.p.size(), 2):
		# Schiffsrumpf: grosse Stuecke halten am Gerippe, ausgeschnittene fallen heraus
		if held[s.comp[i]] < 3 and (count[s.comp[i]] * 16 > s.g.p.size() and s.ship.core(xf * (s.g.p[i] as Vector3)) if shell else _anchored(xf * (s.g.p[i] as Vector3))):
			held[s.comp[i]] += 1
	if s.node.has_meta("achse"): # Rotor: haengt nur an der Welle, nie an der Wand
		held.fill(0)
	if s.ship:
		s.ship.hurt = true
	var rock := String(s.node.get_meta("was", "")) == "" and s.node is StaticBody3D and s.size > 5.0 and not s.node.has_meta("mitte")
	var main := 0
	for k in s.parts.size():
		if held[k] * 1e6 + s.parts[k].vol > held[main] * 1e6 + s.parts[main].vol:
			main = k
	if rock or shell:
		held[main] = 1
	fixed.erase(s)
	var neu := {}
	var mat := s.mi.material_override
	var whole: float = s.size * xf.basis.get_scale().x
	var room: String = level.sight.room_at(s.box.get_center(), 0.45)
	var had_shape := s.node is StaticBody3D
	var total := 0.0
	for p: Dictionary in s.parts:
		total += p.vol
	var anteil := float(s.node.get_meta("anteil", 1.0)) / maxf(total, 1e-9)
	var lose: Array[Loot] = []
	for k in s.parts.size():
		var p: Dictionary = s.parts[k]
		if not _big(p, whole):
			Fx.sparks(rot * (p.box as AABB).get_center(), Vector3.UP)
			continue
		if held[k]:
			var n: Node3D = StaticBody3D.new() if had_shape else Node3D.new()
			var m := MeshInstance3D.new()
			m.mesh = Slicer.to_mesh(p)
			m.material_override = mat
			n.add_child(m)
			if had_shape:
				(n as StaticBody3D).collision_layer = Player.LAYER_WORLD
				var c := CollisionShape3D.new()
				if rock:
					var tm := ConcavePolygonShape3D.new()
					tm.set_faces(p.v)
					c.shape = tm
				else: # genau wie das Netz: durch ein Loch kommt man auch hindurch
					c.shape = Slicer.exact(p.v)
				n.add_child(c)
			for key: String in ["was", "draussen", "schale", "raum"]:
				if s.node.has_meta(key):
					n.set_meta(key, s.node.get_meta(key))
			n.set_meta("anteil", p.vol * anteil)
			n.transform = rot
			level.add_child(n)
			level.sight.add(n, s.node.get_meta("raum", "" if s.node.has_meta("draussen") else room))
			neu[k] = n
			_register(n, m).ship = s.ship
			_inherit(s, fixed[fixed.size() - 1], p, Vector3.ZERO, xf.basis.get_scale())
			hot.push_back(fixed[fixed.size() - 1])
		else:
			var o := _free_part(s, p, rot, mat, Vector3.ZERO, p.vol * anteil)
			for a in lose: # Schnittflaechen liegen noch aneinander
				o.add_collision_exception_with(a)
				_pairs.push_back([tick + 42, o, a])
			lose.push_back(o)
	_dark(s.node)
	_durchblick(s)
	s.node.queue_free()
	if trag:
		trag.umhaengen(s.node, neu)


## Bergewert, vorlaeufig: am Stueck geloest der volle Wert aus wert.gd, als Bruchstueck dieser Teil davon
const WERT_BRUCH := 0.6


## [kg, Cr] eines heilen Teils, leer ohne Eintrag
static func steckbrief(was: String) -> Array:
	var w: Array = Wert.tabelle().get(was, [])
	return [w[1], w[0]] if w.size() else []


## anteil: so viel vom heilen Bauteil steckt in dem Stueck
func _free_part(s: Solid, p: Dictionary, rot: Transform3D, mat: Material, v: Vector3, anteil := 1.0) -> Loot:
	Slicer.recentre(p)
	var was := String(s.node.get_meta("was", "Wrackteil"))
	var heavy := 1400.0 if s.size > 5.0 and s.node is StaticBody3D and not s.node.has_meta("was") else 130.0
	var kg := clampf(p.vol * heavy, 0.3, 4000.0)
	var wert := 1 + int(minf(p.vol * 40.0, 60.0))
	var brief := steckbrief(was)
	if brief.size():
		kg = maxf(brief[0] * anteil, 0.3)
		wert = maxi(1, int(brief[1] * anteil * WERT_BRUCH))
	var o := _piece(was, _name(was), kg, wert, p, Transform3D(rot.basis, rot * (p.center as Vector3)), mat, [])
	o.share = anteil
	_erben(o, mitlauf(s.node))
	if p.has("g") and p.has("open") or s.stanzen.size():
		_mitnehmen(s, o, p)
	o.linear_velocity = v + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.08
	o.angular_velocity = Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.15
	return o


static var namen := {} ## Anfang der Kennung -> Name, vom Entwurf eines neu gebauten Schiffs (world/neubau.gd)

static func _name(was: String) -> String:
	var bester := ""
	for a: String in namen: # der laengste passende Anfang gilt
		if was.begins_with(a) and a.length() > bester.length():
			bester = a
	if bester != "":
		return String(namen[bester]) + " (Teil)"
	var n := {"spant": "Spant", "decktraeger": "Decksträger", "laengstraeger": "Längsträger", "huellenfeld": "Hüllenfeld", "kappe": "Hüllenfeld", "buchtdeck": "Deckplatte", "raumhalter": "Halterung", "leitung_strom": "Stromleitung", "leitung_sprit": "Treibstoffleitung", "leitung_wasser": "Wasserleitung", "leitung_daten": "Datenleitung",
		"f_triebwerk": "Triebwerk", "f_reaktor": "Reaktor", "f_reaktorpult": "Reaktorpult", "f_verteiler": "Stromverteiler", "f_ladepult": "Ladepult", "f_luftpult": "Luftpult", "f_netzpult": "Netzpult", "f_bruecke_pult": "Brückenpult", "f_akkubank": "Akkubank", "f_rechner": "Rechnerschrank", "f_pumpe": "Treibstoffpumpe", "f_ventil": "Ventil", "f_deckenlampe": "Lampe", "f_notlampe": "Notleuchte", "f_schott": "Schott", "f_wartungsluke": "Wartungsluke", "f_luftaufbereiter": "Luftaufbereiter", "f_wasseraufbereiter": "Wasseraufbereiter", "f_pflanzregal": "Pflanzregal", "f_waermetauscher": "Wärmetauscher", "f_kartentisch": "Kartentisch", "f_kommandosessel": "Kommandosessel", "f_torfluegel": "Torflügel", "f_torrahmen": "Torrahmen", "f_kuehlflaeche": "Kühlfläche", "f_mast": "Mast", "f_aufbau": "Dachaufbau", "f_bugpanzer": "Bugpanzer", "f_schubgeruest": "Schubgerüst", "f_anzeige": "Anzeige", "f_steckplatz": "Steckplatz", "f_handlauf": "Handlauf",
		"koje": "Koje", "spind": "Spind", "kombuese": "Kombüse", "tisch": "Tisch", "stuhl": "Stuhl", "konsole": "Konsole", "regal": "Regal", "werkbank": "Werkbank", "frachtcontainer": "Frachtcontainer", "lampe_lang": "Lampe",
		"lueftung": "Lüftung", "rohrbuendel": "Rohr", "rohr_meter": "Rohr", "rohr_halb": "Rohr", "rohr_schott_l": "Rohr", "rohr_schott_r": "Rohr", "rohr_bogen_l": "Rohr", "rohr_bogen_r": "Rohr", "rohr_steig_l": "Rohr", "rohr_steig_r": "Rohr", "rohr_innen": "Rohr", "schaltkasten": "Schaltkasten", "griffstange": "Haltegriff", "bordcomputer": "Bordcomputer", "schubduese": "Triebwerk", "radiator": "Radiator", "bruecke": "Brücke", "sensorturm": "Sensorturm", "namensschild": "Schriftzug",
		"grubenlampe": "Grubenlampe", "warnlampe": "Warnlampe", "hakenleiste": "Hakenleiste", "k_plakat": "Plakat", "k_gelenklampe": "Gelenklampe", "k_vorhangfenster": "Vorhang", "k_schrank": "Schrank", "k_bett": "Bett", "k_hochbett": "Hochbett", "k_schreibtisch": "Schreibtisch", "k_nachttisch": "Nachttisch",
		"k_kabinentuer": "Kabinentür", "k_wandlamellen": "Wandverkleidung", "g_feuerloescher": "Feuerlöscher", "g_kartenwand": "Kartenwand", "g_funkgestell": "Funkgestell", "g_kuehlschrank": "Kühlschrank", "g_wassertank": "Wassertank", "g_drehhocker": "Hocker", "g_rundtisch": "Tisch", "g_kuechenzeile": "Küchenzeile",
		"g_leitplatz": "Leitplatz", "g_leitstuhl": "Bedienersitz", "g_theke": "Theke", "g_deckenleuchte": "Leuchte", "c_schild": "Schild", "c_lamellen": "Lüftungsgitter", "c_strahler": "Strahler", "c_kabelkasten": "Aggregat", "c_antennenreihe": "Antennenreihe", "c_strebe": "Stützstrebe", "arm_sockel": "Drehkranz", "arm_ober": "Oberarm", "arm_unter": "Unterarm", "arm_hand": "Klauenhand", "arm_finger": "Greiffinger", "arm_ablage": "Armablage", "s_pilotensitz": "Pilotensitz", "s_steuerpult": "Steuerpult", "s_ueberkopf": "Schaltertafel", "s_seitenpult": "Seitenpult", "s_armsteuerung": "Armsteuerung", "s_staunetz": "Staunetz", "s_notkoje": "Notkoje", "s_bordlampe": "Bordlampe", "s_schalttafel": "Sicherungskasten", "s_schottrahmen": "Schottrahmen",
		"l_spant": "Spant", "l_klemme": "Containerklemme", "l_zurrschiene": "Zurrschiene", "l_winde": "Seilwinde", "l_lukenrahmen": "Lukenrahmen", "l_lukenklappe": "Lukenklappe", "m_rohrwand": "Rohrwand", "m_pumpe": "Treibstoffpumpe", "m_werkzeugwand": "Werkzeugwand", "kantenpanzer": "Kantenpanzer", "triebwerksring": "Triebwerksring", "j_antenne": "Antenne", "hangartor_segment": "Hangartor",
		"dock_schaltpult": "Schaltpult", "dock_kranhaken": "Kranhaken", "dock_giesspfanne": "Gießpfanne", "dock_greifer": "Erzgreifer", "dock_haltearm": "Haltearm", "dock_tankrahmen": "Tankrahmen",
		"basisfels": "Felsbrocken", "felsstuetze": "Felsstütze", "blindkappe": "Blindkappe", "bs_flutlicht": "Flutlicht", "bs_greifklaue": "Greifklaue", "bs_kranarm": "Kranarm", "bs_schmelzofen": "Schmelzofen", "bs_schneidportal": "Schneidportal", "bs_seilwinde": "Seilwinde",
		"bs_triebwerk": "Triebwerk", "bs_wrackstueck": "Rumpfstück", "c_dachkasten_a": "Dachkasten", "c_dachkasten_b": "Dachkasten", "c_eckbeschlag": "Eckbeschlag", "c_erker": "Erker", "c_felsanker": "Felsanker", "c_fenster": "Fenster", "rundfenster": "Rundfenster",
		"ct_container_blau": "Frachtcontainer", "ct_container_gelb": "Frachtcontainer", "ct_container_rot": "Frachtcontainer", "ct_container_kuehl": "Kühlcontainer", "ct_klammer": "Containerklammer", "ct_ladeplan": "Ladeplan", "ct_rangierkran": "Rangierkran", "ct_scheinwerfer": "Scheinwerfer", "ct_steuerduese": "Steuerdüse",
		"ct_triebwerk": "Triebwerk", "dock_balg": "Faltenbalg", "dock_ring": "Dockingring", "dock_schlauchbuendel": "Schlauchbündel", "dockingkragen": "Dockingkragen", "f_andockkragen": "Dockingkragen", "kragen": "Kragen", "durchfuehrung": "Durchführung", "wr_durchfuehrung": "Durchführung",
		"f_poslampe_gruen": "Positionslampe", "f_poslampe_rot": "Positionslampe", "ge_bohrturm": "Bohrturm", "ge_kernlager": "Bohrkernlager", "ge_landekralle": "Landekralle", "ge_mikroskoptisch": "Mikroskoptisch", "ge_probenkarussell": "Probenkarussell", "ge_rover": "Rover", "ge_triebwerk": "Triebwerk",
		"ge_zentrifuge": "Zentrifuge", "j_frachtkiste": "Frachtkiste", "kistenregal": "Kistenregal", "k_kugelsessel": "Kugelsessel", "lb_abzug": "Laborabzug", "lb_antennenring": "Antennenring", "lb_gewaechskuppel": "Gewächskuppel", "lb_handschuhkasten": "Handschuhkasten", "lb_kryolager": "Kryolager",
		"lb_labortisch": "Labortisch", "lb_teleskop": "Teleskop", "lb_triebwerk": "Triebwerk", "luke_rahmen": "Lukenrahmen", "lukenfeld": "Lukenfeld", "wr_lukendeckel": "Lukendeckel", "schott_rahmen": "Schottrahmen", "o_dusche": "Dusche", "o_fernrohr": "Fernrohr",
		"o_kicker": "Kickertisch", "o_kistentisch": "Kistentisch", "o_leiter": "Leiter", "o_sofa": "Sofa", "o_toilette": "Toilette", "o_vorratsregal": "Vorratsregal", "o_waschmaschine": "Waschmaschine", "o_waschplatz": "Waschplatz", "ofen": "Ofen",
		"paneelrahmen": "Paneelrahmen", "reaktor": "Reaktor", "rohrfeld": "Rohrfeld", "rt_gitterrost": "Gitterrost", "rt_verwaltung": "Verwaltungscomputer", "schelle": "Rohrschelle", "stecker": "Stecker", "wr_stecker": "Stecker", "tk_kugeltank": "Kugeltank",
		"tk_kuppler": "Schlauchkuppler", "tk_ladearm": "Ladearm", "tk_pumpstand": "Pumpstand", "tk_schlauchtrommel": "Schlauchtrommel", "tk_steg": "Laufsteg", "tk_steuerstand": "Steuerstand", "tk_triebwerk": "Triebwerk", "vm_ausleger": "Ausleger", "vm_lidar": "Lidar",
		"vm_messtisch": "Messtisch", "vm_parabol": "Parabolantenne", "vm_schlafnische": "Schlafnische", "vm_solarfluegel": "Solarflügel", "vm_triebwerk": "Triebwerk", "wr_blechfetzen_a": "Blechfetzen", "wr_blechfetzen_b": "Blechfetzen", "wr_blechfetzen_c": "Blechfetzen", "wr_druckflaschen": "Druckflaschen",
		"wr_filterkasten": "Filterkasten", "wr_kabeltrommel": "Kabeltrommel", "wr_kupplung": "Kupplungsring", "wr_luftkanal": "Luftkanal", "wr_luftkanal_bogen": "Luftkanal", "wr_rohrverteiler": "Rohrverteiler", "wr_schaltschrank": "Schaltschrank", "wr_spantbruch": "Spant", "wr_tankbock": "Tankbock",
		"wr_traegerende_a": "Träger", "wr_traegerende_b": "Träger", "wr_wassertank": "Wassertank"}
	if was.begins_with("x_"):
		return "Rumpfteil (Teil)"
	if was.begins_with("s_scheibe"):
		return "Scheibe (Teil)"
	if not n.has(was): # Ausfuehrungen und neuere Module heissen wie auf ihrem Datenblatt
		var q: Array = preload("res://wert.gd").tabelle().get(was, [])
		return (String(q[3]) if q.size() > 3 else "Wrackteil") + " (Teil)"
	return String(n[was]) + " (Teil)"


## Ein Huellenfeld ist offen: ab jetzt sieht man in den Zwischenraum.
func _durchblick(s: Solid) -> void:
	level.aus_buendel(s.node)
	if s.node.get_meta("was", "") != "huellenfeld" and s.node.get_meta("was", "") != "kappe":
		return
	var da := []
	for c in level.cells:
		if c.frei and c.box.grow(1.6).has_point(s.box.get_center()):
			da.push_back(c.name)
	for n: String in da:
		level.sight.opened("", n, Sight._gap(s.box))


func _dark(n: Node3D) -> void:
	if n.has_meta("licht"):
		var o: OmniLight3D = n.get_meta("licht")
		level.flicker.erase(o)
		o.light_energy = 0.0 # nicht nur unsichtbar: die Sichtpruefung schaltet Lichter wieder ein
		o.set_meta("e", 0.0)
		o.visible = false
		Fx.sparks(o.global_position, Vector3.UP)


# --- Ergebnis: Loch in der Wand ---------------------------------------------------------------------------

func _open_wall(w: Wall) -> void:
	var poly: PackedVector2Array = w.out.poly
	if w.out.ms > stats.wand:
		stats.wand = w.out.ms
		stats["wand_was"] = "%s, %d Ecken, %d Dreiecke" % [w.cell, poly.size(), (w.out.parts[0].v as PackedVector3Array).size() / 3]
	var sl: Vector2 = w.out.sl
	var p: Dictionary = w.out.parts[1]
	if (p.v as PackedVector3Array).is_empty():
		return
	var teile: Array[PackedVector2Array] = w.out.teile
	var ring: bool = w.out.ring # das Stueck umschliesst eine Tuer
	w.oeffnen()
	level.shade(w.cell)
	stats.holes += 1
	var base := w.body.global_transform
	var forms: Array[Shape3D] = []
	var c: Vector3 = p.center
	var flach: Array[PackedVector2Array] = []
	for q in teile:
		for s: PackedVector2Array in Geometry2D.offset_polygon(q, -0.012):
			if Geometry2D.is_polygon_clockwise(s):
				continue
			if not ring:
				flach.push_back(s)
				continue
			for r in w.rects: # rings um eine Tuer: die Oeffnung bleibt offen
				flach.append_array(Geometry2D.intersect_polygons(s, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])))
	for s in flach:
		for q: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(s):
			var pts := PackedVector3Array()
			for x in q:
				for z: float in [0.0, -0.17]:
					pts.push_back(w.frame * Vector3(x.x + sl.x * z, x.y + sl.y * z, z) - c)
			var h := ConvexPolygonShape3D.new()
			h.points = pts
			forms.push_back(h)
	var area := 0.0
	for q in flach if ring else teile:
		area += absf(Wall.area2(q))
	var o := _piece("wandplatte", "Hüllenplatte" if w.hull else "Wandplatte", area * (90.0 if w.hull else 42.0), 2 + int(area * 14.0), p, Transform3D(base.basis, base * c), w.mi.material_override, [], forms)
	o.linear_velocity = w.xf.basis.z * w.side * 0.14
	var inv := w.inv
	var inside := func(at: Vector3) -> bool:
		var q := inv * at
		return q.z > -0.35 and q.z < 0.45 and Geometry2D.is_point_in_polygon(Vector2(q.x, q.y), poly)
	# was an diesem Wandstueck hing, kommt mit frei
	_stellen.push_back([w, poly, o.linear_velocity, tick + 900])
	for s: Solid in fixed.duplicate():
		if s.task < 0 and s.stanzen.is_empty() and s.fresh.is_empty() and _hing_an(s, w, poly): # wird es noch geschnitten, kommt es danach dran
			await loosen(s, o.linear_velocity)
	for q: Dictionary in level.brackets.duplicate():
		if inside.call((q.node as Node3D).global_position):
			level.brackets.erase(q)
			(q.loot as Loot).unmount(q.node)
	for k in Cable.all:
		for i in k.pts.size():
			if k.pinned[i] and inside.call(k.pts[i]):
				k.pinned[i] = 0
				k.calm = 0.0
	# Durchblick
	var here := w.xf * Vector3(poly[0].x, poly[0].y, 0)
	var gap := PackedVector3Array()
	var r2 := Wall._box(poly)
	for q: Vector2 in [r2.position, Vector2(r2.end.x, r2.position.y), r2.end, Vector2(r2.position.x, r2.end.y)]:
		gap.push_back(w.xf * Vector3(q.x, q.y, 0))
	if w.ship:
		w.ship.hurt = true
	elif w.raum != "":
		level.sight.opened(w.raum, level.sight.room_at(c - w.xf.basis.z * 0.45), gap)
	elif w.hull:
		for cell in level.cells:
			if cell.box.grow(2.6).has_point(c):
				level.sight.opened("", cell.name, gap)
	else:
		level.sight.opened(w.cell, level.sight.room_at(c - w.xf.basis.z * 0.45), gap)
	Fx.sparks(here, w.xf.basis.z)
	split.emit(o.title, false)
	_schacht_los(w.xf * Vector3(r2.get_center().x, r2.get_center().y, 0), r2.size.length() * 0.5 + 1.2)


## Der kurze Schacht einer Luke oder Tuer haengt nur an den Waenden davor und dahinter. Sind beide rundherum weg, faellt er mit,
## sonst stuenden seine vier Seiten als leerer Kasten im Raum.
func _schacht_los(at: Vector3, weit: float) -> void:
	for cell: Builder.Cell in level.cells:
		if cell.style != "tuer" or cell.frei or cell.box.get_center().distance_to(at) > weit:
			continue
		var seiten := level.walls.filter(func(w: Wall) -> bool: return w.cell == cell.name and not w.away and not w.los)
		if seiten.is_empty():
			continue
		var nah := level.walls.filter(func(o: Wall) -> bool: return o.cell != cell.name and not o.away and o.rects.any(func(r: Rect2) -> bool: return absf((o.inv * cell.box.get_center()).z) < 1.0 and r.grow(1.5).has_point(Vector2((o.inv * cell.box.get_center()).x, (o.inv * cell.box.get_center()).y))))
		var alle := 0
		var halt := 0
		for w: Wall in seiten:
			for k: Array in w.kante():
				alle += 1
				var p := w.xf * Vector3(k[0].x, k[0].y, 0)
				var aus := w.xf.basis * Vector3(k[1].x, k[1].y, 0)
				var fest := false
				for o: Wall in nah:
					if absf((o.inv * p).z) > 0.12:
						continue
					# neben dem Schacht, in der Ebene der Nachbarwand, hinter der eigenen Platte
					fest = fest or o.stoff(p - w.xf.basis.z * 0.04 - o.xf.basis.z * (o.inv * p).z) >= 0
				halt += int(fest)
		if halt * 20 > alle: # der Schnitt laeuft nie ganz genau an der Kante entlang
			continue
		for w: Wall in seiten:
			w.los = true
			for r in w.rects:
				var p := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
				w.queue.push_back(p)
				w.blobs.push_back(p)
			if not hot_walls.has(w):
				hot_walls.push_back(w)


## Hing dieses Teil an dem herausgetrennten Stueck Wand?
func _hing_an(s: Solid, w: Wall, poly: PackedVector2Array) -> bool:
	if not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or s.node.has_meta("schale"):
		return false
	var q := w.inv * s.box.get_center()
	if absf(q.z) > 5.0 or q.z < -0.35 or not Geometry2D.is_point_in_polygon(Vector2(q.x, q.y), poly):
		return false
	var lb := w.inv * s.box
	return lb.position.z <= 0.15 and lb.end.z >= -0.3


## Teile, an denen beim Oeffnen der Wand noch gerechnet wurde, und ihre Bruchstuecke. Sonst blieben sie in der Luft stehen.
func _nachzuegler() -> void:
	_stellen = _stellen.filter(func(q: Array) -> bool: return q[3] > tick)
	for s: Solid in hot.duplicate():
		if s.task >= 0 or s.fresh.size() or s.stanzen.size() or not fixed.has(s):
			continue
		for q: Array in _stellen:
			if _hing_an(s, q[0], q[1]):
				loosen(s, q[2])
				break


## Angefangene Schnitte gelten auf dem geloesten Teil weiter. p: sein Netz, falls es neu berechnet wurde
func _mitnehmen(s: Solid, o: Loot, p := {}) -> void:
	var n := Solid.new()
	n.node = o
	n.mi = o.mesh_i
	n.size = o.mesh_i.mesh.get_aabb().get_longest_axis_size()
	n.fine = s.fine
	if p.is_empty(): # dasselbe Netz am selben Ort
		for key: String in ["soup", "g", "wedges", "fresh", "klein", "ebenen", "zug", "frisch", "wartet", "stanzen"]:
			n.set(key, s.get(key))
		n.last_tick = 0
	else:
		_inherit(s, n, p, p.center, s.mi.global_basis.get_scale())
	live[o.get_instance_id()] = n


## Ein fest verbautes Teil ganz aus seiner Befestigung loesen.
func loosen(s: Solid, v: Vector3) -> Loot:
	var out: Loot = null
	fixed.erase(s)
	hot.erase(s) # waehrend des Losreissens kein zweiter Auftrag
	if s.ship:
		s.ship.hurt = true
	var was := String(s.node.get_meta("was", ""))
	var heil := was != "" and level.has_mesh(was) and s.mi.global_basis.get_scale().is_equal_approx(Vector3.ONE)
	heil = heil and s.mi.mesh == load("res://assets/meshes/%s.res" % was) # ein Bruchstueck bleibt ein Bruchstueck
	if heil:
		var bx := s.mi.mesh.get_aabb().size
		var brief := steckbrief(was)
		if brief.is_empty():
			brief = [clampf(bx.x * bx.y * bx.z * 45.0, 0.5, 900.0), 4]
		var whole := Loot.make(was, _name(was).trim_suffix(" (Teil)"), brief[0], brief[1])
		whole.is_module = true
		whole.look = s.mi.material_override
		whole.transform = s.mi.global_transform
		whole.linear_velocity = v
		level.add_child(whole)
		_erben(whole, mitlauf(s.node))
		if s.g.size() or s.stanzen.size():
			_mitnehmen(s, whole)
		out = whole
	else:
		var all: Dictionary = await Slicer.soup(s.mi.mesh)
		await Slicer.finish([all], s.mi.global_basis.get_scale(), [false])
		if s.g.size():
			all["g"] = s.g
			all["open"] = s.wedges
		out = _free_part(s, all, Transform3D(s.mi.global_basis.orthonormalized(), s.mi.global_position), s.mi.material_override, v, s.node.get_meta("anteil", 1.0))
	_dark(s.node)
	_durchblick(s)
	s.node.queue_free()
	if level.trag:
		level.trag.weg(s.node)
	return out

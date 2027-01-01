class_name Schnittstand
extends RefCounted
## Was am Ort zerschnitten ist, ueberlebt den Ortswechsel. Jeder Ort baut sich immer gleich auf; hier steht nur, was danach
## anders ist: Loecher und Schlitze in Waenden, feste Teile, Kabel, Halterungen, geflickte Leitungen und lose Stuecke.
## Ablauf: anfang() gleich nach dem Aufbau, laden() mit dem Stand vom letzten Besuch, merken() beim Verlassen.
## Netze und Formen werden nicht kopiert, der Stand haelt sie nur fest. speicher.gd schreibt ihn auf die Festplatte.
## Angefangene Schnitte an festen Teilen und Beute gehen verloren, solange nichts abgetrennt ist. Schlitze in Waenden bleiben.

const METAS := ["was", "draussen", "schale", "raum", "anteil"]

var level: Level
var _waende := {}             ## Schluessel -> [Wand, Zahl der Schlitze, Loecher und Kerne ab Werk]
var _feste := {}              ## Schluessel -> [Teil des Schneiders]
var _knoten := {}             ## Schluessel -> [Instanz-Ids ab Werk]
var _rohre := {}              ## Instanz-Id der Rohrstuecke ab Werk
var _kabel := {}              ## Schluessel -> Kabel, wie es ab Werk haengt
var _spur := {}               ## Schluessel -> gemeinsame Schnittliste aller Haelften
var _fest0 := {}              ## Schluessel -> feste Punkte ab Werk
var _halter := {}             ## Instanz-Id -> Schluessel der Halterung nach ihrem Startplatz, manche sitzen auf Schiffen und fahren


static func _ort(p: Vector3, fein := 0.02) -> String:
	var q := (p / fein).round()
	return "%d %d %d" % [q.x, q.y, q.z]


## Bruchstuecke behalten den Ursprung des Ganzen. Daran erkennt man, wozu sie gehoeren.
static func _platz(s: Cutter.Solid) -> String:
	return "%s %s" % [s.node.get_meta("was", ""), _ort(s.mi.global_position)]


static func _da(n: Variant) -> bool:
	return is_instance_valid(n) and not (n as Node).is_queued_for_deletion()


static func _heil(l: Loot) -> bool:
	var weg := "res://assets/meshes/%s.res" % l.id
	return not ResourceLoader.exists(weg) or l.mesh_i.mesh == load(weg)


func anfang(l: Level) -> void:
	level = l
	var mal := {}
	for w in level.walls:
		if w.ship:
			continue
		var k := "%s %s %s" % [w.cell, _ort(w.xf.origin), _ort(w.xf.basis.z)]
		mal[k] = mal.get(k, 0) + 1
		_waende["%s %d" % [k, mal[k]]] = [w, w.blobs.size(), w.holes.size(), w.kerne.size()]
	for s in level.cutter.fixed:
		if s.ship or not _da(s.node):
			continue
		var k := _platz(s)
		if not _feste.has(k):
			_feste[k] = []
			_knoten[k] = []
		_feste[k].push_back(s)
		_knoten[k].push_back(s.node.get_instance_id())
	for s in level.netz.straenge:
		for n in s.teile:
			if _da(n):
				_rohre[n.get_instance_id()] = true
	for q in level.brackets:
		if _da(q.node):
			_halter[(q.node as Node).get_instance_id()] = _ort((q.node as Node3D).global_position)
	for c in Cable.all:
		var k := "%s %s" % [_ort(c.pts[0]), _ort(c.pts[-1])]
		mal[k] = mal.get(k, 0) + 1
		k += " %d" % mal[k]
		_kabel[k] = c
		_spur[k] = c.schnitte
		_fest0[k] = c.pinned.count(1)


# --- Merken --------------------------------------------------------------------------------------------

## da: Schluessel der Beute, die der Ort selbst wieder hinlegt. ohne: was mit auf die Reise geht.
func merken(alt: Dictionary, da: Dictionary, ohne: Array) -> Dictionary:
	var st := {"waende": {}, "feste": (alt.get("feste", {}) as Dictionary).duplicate(), "kabel": {}, "flicken": [], "halter": {}, "lose": [], "formen": {}, "schleim": Schleimdose.merken(level)}
	_waende_merken(st)
	_feste_merken(st)
	_kabel_merken(st)
	for q in level.brackets:
		if _da(q.node):
			st.halter[_halter.get((q.node as Node).get_instance_id(), "")] = true
	for l: Loot in Loot.all: # Beutel und Papiere (pa_) legen rucksack.gd und katalog.gd selbst hin
		if l.is_queued_for_deletion() or ohne.has(l) or l.has_meta("verbaut"):
			continue
		if da.has(l.get_meta("beute", "")):
			if not _heil(l):
				st.formen[l.get_meta("beute")] = _beute(l)
		elif not l.has_meta("sold") and not l.has_meta("behalten") and l.id != "h_turnbeutel" and not l.id.begins_with("pa_") and not (l.freeze and l.mounts.is_empty()) and not _an_bord(l):
			st.lose.push_back(_beute(l))
	return st


## Im Orbit liegt manches in anderen Schiffen oder treibt weit draussen. Darueber fuehrt der Orbit Buch.
func _an_bord(l: Loot) -> bool:
	var koerper: Variant = level.get("koerper")
	if koerper == null:
		return false
	var p := l.global_position
	if not level.ship_box.grow(6.0).has_point(p) and p.distance_to(Hideout.AT) > 40.0:
		return true
	return (koerper as Array).any(func(r: Node3D) -> bool: return r != level.get("anselm") and (r.nah and r.drin(p) or r.ladung.any(func(q: Array) -> bool: return is_instance_valid(q[0]) and q[0] == l)))


func _waende_merken(st: Dictionary) -> void:
	for k: String in _waende:
		var w: Wall = _waende[k][0]
		if w.task >= 0 and level.cutter.threads: # wird gerade gerechnet: Umriss zurueck in die Schlange, beim naechsten Mal faellt er heraus
			WorkerThreadPool.wait_for_task_completion(w.task)
			w.task = -1
			level.cutter.wall_jobs.erase(w)
			w.queue.push_front(w.out.poly)
		if w.blobs.size() == _waende[k][1] and w.holes.size() == _waende[k][2] and w.queue.is_empty() and w.kerne.size() == _waende[k][3]:
			continue
		st.waende[k] = {"netz": w.mi.mesh, "blobs": w.blobs.duplicate(), "holes": w.holes.duplicate(), "kerne": w.kerne.duplicate(), "offen": w.offen.duplicate(), "los": w.los, "queue": w.queue.duplicate(), "quelle": w.quelle}


func _feste_merken(st: Dictionary) -> void:
	var jetzt := {}
	for s in level.cutter.fixed:
		if s.ship == null and _da(s.node):
			var k := _platz(s)
			if not jetzt.has(k):
				jetzt[k] = []
			jetzt[k].push_back(s)
	var schlauch := {}
	for i in level.netz.straenge.size():
		var s := level.netz.straenge[i]
		if s.has_meta("geschossen"): # merkt sich world/bordgeraete.gd
			continue
		for k in s.teile.size():
			if _da(s.teile[k]) and not _rohre.has(s.teile[k].get_instance_id()):
				schlauch[s.teile[k].get_instance_id()] = true
				st.flicken.push_back([i, k])
	for k: String in _knoten:
		st.feste.erase(k)
		var hier: Array = jetzt.get(k, [])
		if (_knoten[k] as Array).all(func(id: int) -> bool: return hier.any(func(s: Cutter.Solid) -> bool: return s.node.get_instance_id() == id)):
			continue
		var teile := []
		for s: Cutter.Solid in hier:
			if not schlauch.has(s.node.get_instance_id()):
				teile.push_back(_teil(s))
		st.feste[k] = teile


func _teil(s: Cutter.Solid) -> Dictionary:
	var q := {"netz": s.mi.mesh, "stoff": s.mi.material_override, "lage": s.mi.global_transform, "koerper": s.node is StaticBody3D, "formen": [], "metas": {}, "bande": [], "zimmer": level.sight.room_at(s.box.get_center(), 0.45)}
	for m: String in METAS:
		if s.node.has_meta(m):
			q.metas[m] = s.node.get_meta(m)
	for c in s.node.get_children():
		if c is CollisionShape3D:
			q.formen.push_back([(c as CollisionShape3D).shape, (c as CollisionShape3D).global_transform])
	if level.trag and level.trag.kennt(s.node):
		for b: Dictionary in level.trag.bande[s.node.get_instance_id()]:
			q.bande.push_back(b.at)
	return q


func _kabel_merken(st: Dictionary) -> void:
	for k: String in _spur:
		var spur: Array = _spur[k]
		var haelften := []
		var fest := 0
		for c in Cable.all:
			if is_same(c.schnitte, spur) and _da(c):
				fest += c.pinned.count(1)
				haelften.push_back({"pts": c.pts.duplicate(), "rest": c.rest.duplicate(), "pinned": c.pinned.duplicate(), "a": c.fray_a, "b": c.fray_b})
		if spur.size() or fest != _fest0[k]:
			st.kabel[k] = {"spur": spur.duplicate(), "teile": haelften}


func _beute(l: Loot) -> Dictionary:
	var q := {"lage": l.global_transform, "netz": l.mesh_i.mesh, "stoff": l.mesh_i.material_override, "formen": l.forms.duplicate(), "tempo": l.linear_velocity, "drall": l.angular_velocity, "heil": _heil(l) and not l.piece, "halter": [], "kleb": Kleber.ort(l)}
	for k: String in ["id", "title", "info", "note", "owner_name", "value", "kg", "is_module", "share", "piece", "luft", "versatz"]:
		q[k] = l.get(k)
	for m in l.mounts:
		if _da(m):
			q.halter.push_back(_halter.get(m.get_instance_id(), ""))
	return q


# --- Laden ---------------------------------------------------------------------------------------------

func laden(st: Dictionary) -> void:
	if st.is_empty():
		return
	Schleimdose.laden(level, st.get("schleim", []))
	_waende_laden(st)
	for k: String in st.feste:
		if _feste.has(k):
			_fest_laden(_feste[k], st.feste[k])
	_kabel_laden(st)
	for q: Dictionary in level.brackets.duplicate():
		if _da(q.node) and not st.halter.has(_halter[(q.node as Node).get_instance_id()]):
			level.brackets.erase(q)
			(q.loot as Loot).unmount(q.node)
	for q: Dictionary in st.lose:
		_lose_laden(q)
	for s in level.netz.straenge: # gleich nachsehen, was fehlt: die Meldungen dazu gab es beim Schneiden
		for k in s.teile.size():
			if not s.bruch.has(k) and not Netz.heil(s.teile[k]):
				s.bruch.push_back(k)
	for q: Array in st.flicken:
		var s := level.netz.straenge[q[0]]
		if s.bruch.has(q[1]):
			level.netz.flicken([s, q[1]])
	level.netz.rechnen()


func _waende_laden(st: Dictionary) -> void:
	var zellen := {}
	for k: String in st.waende:
		if not _waende.has(k):
			continue
		var w: Wall = _waende[k][0]
		var q: Dictionary = st.waende[k]
		w.mi.mesh = q.netz
		w.blobs.assign(q.blobs)
		w.holes.assign(q.holes)
		w.kerne = (q.kerne as Array).duplicate()
		w.offen.assign(q.offen)
		w.los = q.los
		w.quelle = q.quelle
		w.queue = (q.queue as Array).duplicate()
		if w.queue.size() and not level.cutter.hot_walls.has(w):
			level.cutter.hot_walls.push_back(w)
		if w.kerne.size() == _waende[k][3]: # nur Schlitze
			continue
		w.rebuild()
		zellen[w.cell] = true
		for kern: Array in w.kerne.slice(_waende[k][3]):
			_durchblick(w, Wall._box(kern[0]))
	for c: String in zellen:
		level.shade(c)


## Wie in Cutter._open_wall: ab jetzt sieht man hindurch.
func _durchblick(w: Wall, r: Rect2) -> void:
	var gap := PackedVector3Array()
	for q: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		gap.push_back(w.xf * Vector3(q.x, q.y, 0))
	var c := w.xf * Vector3(r.get_center().x, r.get_center().y, 0)
	var dahinter := level.sight.room_at(c - w.xf.basis.z * 0.45)
	if w.raum != "":
		level.sight.opened(w.raum, dahinter, gap)
	elif w.hull:
		for cell in level.cells:
			if cell.box.grow(2.6).has_point(c):
				level.sight.opened("", cell.name, gap)
	else:
		level.sight.opened(w.cell, dahinter, gap)


func _fest_laden(ganze: Array, teile: Array) -> void:
	var cutter := level.cutter
	var neu := {}
	for i in teile.size():
		var q: Dictionary = teile[i]
		var n: Node3D = StaticBody3D.new() if q.koerper else Node3D.new()
		var lage: Transform3D = q.lage
		n.transform = Transform3D(lage.basis.orthonormalized(), lage.origin)
		for f: Array in q.formen:
			var c := CollisionShape3D.new()
			c.shape = f[0]
			c.transform = n.transform.affine_inverse() * (f[1] as Transform3D)
			n.add_child(c)
		var m := MeshInstance3D.new()
		m.mesh = q.netz
		m.material_override = q.stoff
		m.transform = n.transform.affine_inverse() * lage
		n.add_child(m)
		if n is StaticBody3D:
			(n as StaticBody3D).collision_layer = Player.LAYER_WORLD
		for k: String in q.metas:
			n.set_meta(k, q.metas[k])
		level.add_child(n)
		level.sight.add(n, q.metas.get("raum", "" if q.metas.has("draussen") else q.zimmer))
		cutter._register(n, m)
		neu[i] = n
	for s: Cutter.Solid in ganze:
		cutter.fixed.erase(s)
		cutter._dark(s.node)
		cutter._durchblick(s)
		s.node.queue_free()
		if level.trag == null or not level.trag.kennt(s.node):
			continue
		for b: Dictionary in level.trag.bande[s.node.get_instance_id()]:
			b["stueck"] = -1
			for i in teile.size():
				if (teile[i].bande as Array).any(func(at: Vector3) -> bool: return at.is_equal_approx(b.at)):
					b.stueck = i
		level.trag.umhaengen(s.node, neu)


func _kabel_laden(st: Dictionary) -> void:
	for k: String in st.kabel:
		var c: Cable = _kabel.get(k)
		if not _da(c):
			continue
		var q: Dictionary = st.kabel[k]
		for wo: Vector3 in q.spur: # Lampen und Geraete dahinter gehen aus
			c.was_cut.emit(wo)
		c.schnitte.assign(q.spur)
		for i in (q.teile as Array).size():
			var t: Dictionary = q.teile[i]
			var o := c
			if i > 0:
				o = Cable.new()
				o.radius = c.radius
				o.wall = c.wall
				o.has_wall = c.has_wall
				o.schnitte = c.schnitte
				o.was_cut.connect(func(wo: Vector3) -> void: c.was_cut.emit(wo))
			o.stellen(t.pts, t.rest, t.pinned, t.a, t.b)
			if i > 0:
				c.get_parent().add_child(o)
		if (q.teile as Array).is_empty():
			Cable.all.erase(c)
			c.queue_free()


func _lose_laden(q: Dictionary) -> void:
	var l: Loot
	if q.heil:
		l = Loot.make(q.id, q.title, q.kg, q.value, q.info)
		l.is_module = q.is_module
		l.look = q.stoff
		l.luft = q.luft
		l.forms.assign(q.formen)
		l.transform = q.lage
		level.add_child(l)
	else:
		var halter: Array[Node3D] = []
		for b in level.brackets:
			if _da(b.node) and (q.halter as Array).has(_halter[(b.node as Node).get_instance_id()]):
				halter.push_back(b.node)
				(b.loot as Loot).mounts.erase(b.node)
				if (b.loot as Loot).mounts.is_empty():
					(b.loot as Loot).loosen()
		var formen: Array[Shape3D] = []
		formen.assign(q.formen)
		l = level.cutter._piece(q.id, q.title, q.kg, q.value, {"v": PackedVector3Array()}, q.lage, q.stoff, halter, formen, q.luft)
		l.piece = q.piece
		l.is_module = q.is_module
		_formen(l, q)
	for k: String in ["info", "note", "owner_name", "share", "versatz"]:
		l.set(k, q[k])
	l.linear_velocity = q.tempo
	l.angular_velocity = q.drall
	l.set_meta("stueck", true)
	if (q.get("kleb", Vector3.INF) as Vector3).is_finite():
		Kleber.bei(level).haften(l, level, q.kleb, true, null, 0.25)


## Beute, die der Ort wieder hinlegt, der aber schon ein Stueck fehlt.
func form(l: Loot, st: Dictionary) -> void:
	var q: Variant = (st.get("formen", {}) as Dictionary).get(l.get_meta("beute", ""))
	if q == null:
		return
	l.forms.assign(q.formen)
	_formen(l, q)
	for k: String in ["title", "value", "kg", "share", "versatz"]:
		l.set(k, q[k])
	l.mass = maxf(l.kg, 0.25)


func _formen(l: Loot, q: Dictionary) -> void:
	l.mesh_i.mesh = q.netz
	l.size = (q.netz as Mesh).get_aabb().size.length() * 0.58
	l._exact = Slicer.exact((q.netz as Mesh).get_faces()) if l.freeze else null
	l._shape()

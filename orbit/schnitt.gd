extends Cutter
## Schneider fuer bewegte Ruempfe. Schnittbahnen liegen schon in Koerperkoordinaten, hier kommen nur Halt, Tempo und Zugehoerigkeit dazu.

const Bergung := preload("res://orbit/bergung.gd")
var _rumpf: Node3D = null


func setup() -> void:
	_bewegt = true
	mitlauf_ende()
	seam = preload("res://orbit/spur.gd").new()
	seam.level = level
	level.add_child(seam)


var _anker: Array = []         ## Weltpunkte, an denen das gerade geteilte Stueck haelt
var _weite := 0.95


func _anchored(p: Vector3) -> bool:
	if _rumpf == null: # das feste Wrack
		return super(p)
	if _anker.is_empty():
		return _rumpf.haelt(p)
	for a: Vector3 in _anker:
		if a.distance_squared_to(p) < _weite * _weite:
			return true
	return false


## Woran haengt das Teil? Grosse Wrackteile an ihren Ankern, Einzelstuecke an ihrem groessten Rest.
func _anker_setzen(s: Solid) -> void:
	_anker = []
	_weite = 0.95
	if s.node.has_meta("anker"):
		for a: Vector3 in s.node.get_meta("anker"):
			_anker.push_back(s.node.global_transform * a)
	elif _rumpf.einzeln:
		var zahl := {}
		for i in range(0, s.g.p.size(), 2):
			zahl[s.comp[i]] = zahl.get(s.comp[i], 0) + 1
		var best: int = zahl.keys().reduce(func(x: int, y: int) -> int: return x if zahl[x] >= zahl[y] else y)
		_weite = 0.002
		for i in range(0, s.g.p.size(), 2):
			if s.comp[i] == best and _anker.size() < 4:
				_anker.push_back(s.mi.global_transform * (s.g.p[i] as Vector3))


func _split_fixed(s: Solid) -> void:
	var eltern := s.node.get_parent()
	if _traeger(s.node) == null: # im Wrack und an geflickten Leitungen faehrt nichts
		_rumpf = null
		super(s)
		return
	_rumpf = eltern.get_parent()
	var alt := fixed.duplicate()
	var stuecke := pieces.duplicate()
	seam.clear_on(s.node)
	var boden: bool = s.node.has_meta("scholle")
	_anker_setzen(s)
	var berge := String(s.node.get_meta("bergung", ""))
	var mit: Variant = s.node.get_meta("anker") if s.node.has_meta("anker") else null
	super(s)
	for q in fixed:
		if not alt.has(q):
			if mit != null:
				q.node.set_meta("anker", mit)
			if berge != "":
				q.node.set_meta("bergung", berge)
			if boden:
				q.node.set_meta("scholle", [])
				q.node.set_meta("innen", true)
				q.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_rumpf.uebernehmen(q)
	for l in pieces:
		if not stuecke.has(l):
			l.linear_velocity += _rumpf.tempo(l.global_position)
			l.angular_velocity += _rumpf.w
			if berge != "":
				l.set_meta("bergung", berge)
				l.title = Bergung.WERT[l.id][0] + " (Teil)"
			if boden:
				l.title = "Gesteinsbrocken"
	_rumpf = null


## Was abreisst oder weiter zerteilt wird, bleibt das Teil, fuer das der Schlepper zahlt (siehe bergung.gd).
func loosen(s: Solid, v: Vector3) -> Loot:
	var berge := String(s.node.get_meta("bergung", ""))
	var l: Loot = await super(s, v)
	if l and berge != "":
		l.set_meta("bergung", berge)
		l.title = Bergung.WERT[l.id][0]
	return l


func _split_loot(s: Solid) -> void:
	var berge := String(s.node.get_meta("bergung", ""))
	var alt := pieces.duplicate()
	super(s)
	if berge != "":
		for l in pieces:
			if not alt.has(l):
				l.set_meta("bergung", berge)


func _traeger(n: Node3D) -> Node3D:
	var eltern := n.get_parent()
	if eltern == null or eltern == level:
		return null
	var r := eltern.get_parent()
	return r as Node3D if r and r.has_method("uebernehmen") else null


func bezug() -> Transform3D:
	var r: Node3D = level.player.schiff
	if not _laeuft or r == null:
		return Transform3D.IDENTITY
	var id := r.get_instance_id()
	if not _lauf.has(id):
		_lauf[id] = r.global_transform.affine_inverse()
	return r.global_transform * (_lauf[id] as Transform3D)


func mitlaufen(auge := Vector3.INF) -> void:
	super(auge)
	bezug()


## Der Strahl vom letzten Tick gilt am Rumpf, nicht in der Welt: er faehrt mit.
var _mit: Node3D = null
var _mit_xf := Transform3D.IDENTITY


func beam(a: Vector3, b: Vector3, joined: bool, skip: Node3D, dt: float) -> void:
	var r: Node3D = level.player.schiff
	if joined and r and r == _mit and not _laeuft: # eine Form rechnet das Mitfahren je Teil
		var zug := r.global_transform * _mit_xf.affine_inverse()
		last_a = zug * last_a
		last_b = zug * last_b
	_mit = r
	if r:
		_mit_xf = r.global_transform
	super(a, b, joined, skip, dt)

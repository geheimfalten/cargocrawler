extends Node3D
## Schnittladung (5), Splittermine (6) und Blaster (7). Rechte Maustaste setzt oder schiesst, J zuendet alles Gesetzte.
## Geschnitten wird wie bei Rechteck und Kreis mit Cutter.schneiden, nur haengt der Schnittkoerper an der Flaeche statt am Blick.
## CutTool legt den Knoten beim ersten Tick an und reicht die Taste durch. Der Vorrat steht in Ausruestung.hat
## (sz_...) und wird so mitgespeichert, Nachschub gibt es am Pruefstand. Was haftet, ist beim Ortswechsel weg.

const MEISTE := 6             ## so viele Ladungen und Minen haften gleichzeitig
const RING := 0.35            ## m, Radius der Schnittladung
const VOR := 0.6              ## m: so weit darf vorstehen, was der Ring neben seiner Flaeche noch mitnimmt
const SPLITTER := 32
const WEIT := 6.0             ## m, so weit fliegen die Splitter der Mine
const BOLZEN := 40.0          ## m/s
const LOCH := 0.08            ## m, Radius eines Blastertreffers
const AUGE := 30.0            ## m: so weit weg liegt die Spitze des Schnittkoerpers, er ist damit praktisch ein gerades Rohr

const FACH := {CutTool.LADUNG: "sz_ladung", CutTool.MINE: "sz_mine", CutTool.BLASTER: "sz_zelle"}
const LEER := "Vorrat leer. Die Sprengkiste steht am Prüfstand hinten im Hangar"

var tool: CutTool
var haftend: Array = []       ## {mine, an, lokal, v0, lage, tief, bild}
var _bolzen: Array = []       ## {p, v, t, bild}
var _auftrag: Array[Callable] = [] ## Schnitte warten hier, solange der Arm eine Form faehrt
var _folgen: Array = []       ## {bis, da, ort, n, linien, k, stoss}: die Stuecke fallen erst, wenn der Hintergrund fertig gerechnet hat
var _geist: MeshInstance3D
var _gezogen := false
var _pause := 0.0
var _takt := 0


func _ready() -> void:
	set_meta("buendel", true) # kein schneidbares Teil
	_geist = MeshInstance3D.new()
	_geist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_geist.visible = false
	add_child(_geist)
	var stand := preload("res://world/pruefstand.gd")
	if stand.passt(tool.cutter.level):
		var x := stand.new()
		x.tool = tool
		tool.cutter.level.add_child(x)


static func vorrat(m: int) -> int:
	return int(Ausruestung.hat.get(FACH[m], 0))


func _nimm() -> bool:
	var n := vorrat(tool.mode)
	if n <= 0:
		tool.note = LEER
		return false
	Ausruestung.hat[FACH[tool.mode]] = n - 1
	return true


func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	match (e as InputEventKey).physical_keycode:
		KEY_5: _waehle(CutTool.LADUNG, "Schnittladung: Rechtsklick setzt sie, Mausrad stellt die Tiefe, J zündet")
		KEY_6: _waehle(CutTool.MINE, "Splittermine: Rechtsklick setzt sie, J zündet. Geh in Deckung")
		KEY_7: _waehle(CutTool.BLASTER, "Blaster: Rechtsklick schießt")
		KEY_J: zuenden()


func _waehle(m: int, t: String) -> void:
	tool.pick(m)
	if tool.mode == m:
		tool.note = t


# --- Setzen und schiessen ---------------------------------------------------------------------------

## Ein Tick mit gewaehltem Sprengzeug, gerufen von CutTool.step.
func step(dt: float, down: bool, o: Vector3, d: Vector3) -> void:
	_pause -= dt
	var neu := down and not _gezogen
	_gezogen = down
	var p := tool.p
	if p.tension < 0.4:
		_geist.visible = false
		return
	var ab := maxf(0.4, (p.limbs[1].shoulder() - o).dot(d))
	if tool.mode == CutTool.BLASTER:
		_geist.visible = false
		if down and _pause <= 0.0:
			_pause = 0.35
			if _nimm():
				_schuss(o + d * ab, d)
		return
	var h := tool._ray(o + d * ab, d, CutTool.REICHT)
	_geist.visible = not h.is_empty()
	if h.is_empty():
		if neu:
			tool.note = "Dort ist nichts zum Anheften: näher heran"
		return
	var mine := tool.mode == CutTool.MINE
	var lage := Transform3D(_quer(h.normal), h.position)
	_geist.mesh = _form(mine)
	_geist.material_override = _stoff(Color(0.4, 1.0, 0.85), 0.7)
	_geist.global_transform = lage * _liegt()
	if not neu:
		return
	if haftend.size() >= MEISTE:
		tool.note = "Mehr als %d haften nicht gleichzeitig. J zündet" % MEISTE
		return
	if not _nimm():
		return
	var an := h.collider as Node3D
	var bild := MeshInstance3D.new()
	bild.mesh = _form(mine)
	bild.material_override = _stoff(Color(1.0, 0.3, 0.12), 2.0)
	bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bild)
	bild.global_transform = lage * _liegt()
	haftend.push_back({"mine": mine, "an": an, "lokal": an.global_transform.affine_inverse() * lage, "v0": (an as Loot).versatz if an is Loot else Vector3.ZERO, "lage": lage, "tief": p.beam_depth, "bild": bild})
	Fx.dust(h.position, h.normal)


## Schuss vom Marder auf das, was unter dem Fadenkreuz liegt.
func _schuss(von: Vector3, d: Vector3) -> void:
	var p := tool.p
	var h := tool._ray(von, d, 60.0)
	var ziel: Vector3 = h.position if h.size() else von + d * 60.0
	var los := p.limbs[1].shoulder()
	var v := (ziel - los).normalized()
	var bild := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = 0.025
	c.height = 0.35
	c.radial_segments = 8
	c.rings = 2
	bild.mesh = c
	bild.material_override = _stoff(Color(0.35, 0.8, 1.0), 6.0)
	bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bild)
	bild.global_transform = Transform3D(MeshKit.basis_y(v), los + v * 0.3)
	_bolzen.push_back({"p": los, "v": v * BOLZEN + p.vel, "t": 2.0, "bild": bild})
	p._impulse(-v * p.bau.kg * 0.25)


# --- Zuenden ----------------------------------------------------------------------------------------

## Eine nach der anderen, in der Reihenfolge, in der sie gesetzt wurden.
func zuenden() -> void:
	if haftend.is_empty():
		tool.note = "Es haftet keine Ladung"
		return
	for q: Dictionary in haftend:
		_auftrag.push_back(_knall.bind(q))
	haftend = []


func _knall(q: Dictionary) -> void:
	_nachfuehren(q)
	tool.zuletzt = CutTool.MINE if q.mine else CutTool.LADUNG
	(q.bild as Node).queue_free()
	var x: Transform3D = q.lage
	var n := x.basis.z
	var ring := PackedVector2Array()
	var linien: Array[PackedVector2Array] = []
	if q.mine:
		for i in 9: # gezackter Rand
			ring.push_back(Vector2.from_angle(TAU * (i + randf_range(-0.25, 0.25)) / 9.0) * randf_range(0.3, 0.46))
		var a := randf() * PI
		for i in 3: # sternfoermig zersprungen, nicht alle Risse durch denselben Punkt
			var r := Vector2.from_angle(a + PI * (i + randf_range(-0.2, 0.2)) / 3.0)
			var m := r.orthogonal() * randf_range(-0.07, 0.07)
			linien.push_back(PackedVector2Array([m - r * 0.55, m + r * 0.55]))
	else:
		for i in 28:
			ring.push_back(Vector2.from_angle(TAU * i / 28.0) * RING)
	_ausstanzen(x, ring, linien, 0.4 if q.mine else q.tief, n * 2.2 if q.mine else -n * 1.4, 0.55 if q.mine else 0.3, _vorn(x, ring, q.an))
	if q.mine:
		_splittern(x.origin + n * 0.06, n)
	_druck(x.origin + n * 0.05, 4.0 if q.mine else 2.5, 4.0 if q.mine else 2.5)
	_blitz(x.origin + n * 0.12, Color(1.0, 0.7, 0.4), 14.0 if q.mine else 9.0)
	Feuer.bei(tool.cutter.level).zuenden(x.origin, 1.0)


## So weit vor der Flaeche muss der Schnitt beginnen: vor allem, was unter der Linie liegt, auch wenn es weiter vorsteht als das
## Teil, an dem die Ladung haftet. Innen zaehlt nur dieses Teil selbst, was dort frei schwebt, beruehrt die Linie nicht.
func _vorn(x: Transform3D, ring: PackedVector2Array, an: Variant) -> float:
	var weit := 0.0
	var orte := [[Vector2.ZERO, false]]
	for i in ring.size():
		orte.push_back([ring[i], true])
		orte.push_back([ring[i] * 0.5, false])
	for q: Array in orte:
		var v: Vector2 = q[0]
		var h := tool._ray(x * Vector3(v.x, v.y, VOR), -x.basis.z, VOR)
		if h.size() and (q[1] or is_instance_valid(an) and h.collider == an):
			weit = maxf(weit, (x.affine_inverse() * (h.position as Vector3)).z)
	return weit + 0.1


## Rohrfoermiger Schnitt senkrecht zur Flaeche. linien zerteilen danach, was darin liegt. stoss: Tempo der Stuecke
func _ausstanzen(x: Transform3D, ring: PackedVector2Array, linien: Array[PackedVector2Array], tief: float, stoss: Vector3, streuung: float, vorn := 0.1) -> void:
	var c := tool.cutter
	var kasten := Rect2(ring[0], Vector2.ZERO)
	for v in ring:
		kasten = kasten.expand(v)
	var k := {"form": x, "auge": Vector3(0, 0, AUGE), "z0": vorn, "z1": -tief, "duese": 0.0}
	var da := {}
	for l: Variant in c.pieces: # koennen schon geloescht sein
		if is_instance_valid(l):
			da[l.get_instance_id()] = true
	c.mitlaufen(x * (k.auge as Vector3))
	c.waende_vormerken(k, ring)
	c.waende_schlitzen(k, ring)
	var skip: Node3D = tool.p.held
	c.schneiden(k, ring, true, skip)
	for l in linien:
		c.schneiden(k, l, false, skip)
	c.mitlauf_ende()
	for i in ring.size(): # Kabel und Halterungen, sonst trennt die der fahrende Strahl
		var u := ring[i]
		var w := ring[(i + 1) % ring.size()]
		var a := CutTool._punkt(k, w, k.z0)
		var b := CutTool._punkt(k, w, k.z1)
		var sw := Slicer.wedge(CutTool._punkt(k, u, k.z0), CutTool._punkt(k, u, k.z1), b, a)
		c._cables(a, b, sw, 1.0)
		c._brackets(a, b, sw, 1.0)
	_folgen.push_back({"bis": _takt + 480, "da": da, "ort": x.origin, "ende": x * Vector3(0, 0, -tief), "weit": kasten.size.length() * 0.5 + 0.25, "k": k, "linien": linien, "stoss": stoss, "streuung": streuung})


## Neue Stuecke am Ort eines Schnitts fliegen weg. Eine Wandplatte zerspringt erst jetzt, vorher war sie noch Teil der Wand.
func _folgen_pruefen() -> void:
	for i in range(_folgen.size() - 1, -1, -1):
		var f: Dictionary = _folgen[i]
		if f.bis < _takt:
			_folgen.remove_at(i)
			continue
		for x: Variant in tool.cutter.pieces:
			if not is_instance_valid(x) or not (x as Loot).is_inside_tree() or f.da.has(x.get_instance_id()):
				continue
			var l := x as Loot
			f.da[l.get_instance_id()] = true
			var kiste := l.mesh_i.mesh.get_aabb()
			var mitte := l.mesh_i.global_transform * kiste.get_center()
			if l.freeze or mitte.distance_to(Geometry3D.get_closest_point_to_segment(mitte, f.ort, f.ende)) > (f.weit as float) + 0.5 or kiste.get_longest_axis_size() > (f.weit as float) * 2.5:
				continue
			if (f.linien as Array).size() and l.id == "wandplatte" and not l.has_meta("zersprungen"):
				l.set_meta("zersprungen", true)
				_zerlegen(l, f.k, f.linien)
			else:
				l.linear_velocity += (f.stoss as Vector3) + _irgendwohin() * (f.streuung as float) * (f.stoss as Vector3).length()
				l.angular_velocity += _irgendwohin() * 3.0
				l.sleeping = false


func _zerlegen(l: Loot, k: Dictionary, linien: Array) -> void:
	var c := tool.cutter
	var s := c._lebend(l)
	var inv := l.mesh_i.global_transform.affine_inverse()
	for q: PackedVector2Array in linien:
		var w := Slicer.wedge(inv * CutTool._punkt(k, q[0], k.z0), inv * CutTool._punkt(k, q[0], k.z1), inv * CutTool._punkt(k, q[1], k.z1), inv * CutTool._punkt(k, q[1], k.z0))
		if w.is_empty():
			continue
		s.zug += 1
		w["neu"] = true
		w["zug"] = s.zug
		s.fresh.push_back(w)
	s.frisch = true
	s.last_tick = c.tick


## Splitter in alle Richtungen ausser nach hinten: Sie stossen Loses an und durchschlagen Kabel und Halterungen.
func _splittern(von: Vector3, n: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	for i in SPLITTER:
		var y := 1.0 - 2.0 * (i + 0.5) / SPLITTER
		var w := i * 2.39996 + randf() * 0.4
		var d := (Vector3(cos(w), 0, sin(w)) * sqrt(1.0 - y * y) + Vector3(0, y, 0)).normalized()
		if d.dot(n) < 0.05:
			d = (d - n * (d.dot(n) * 2.0 - 0.1)).normalized()
		var h := tool._ray(von, d, WEIT)
		var bis: Vector3 = h.position if h.size() else von + d * WEIT
		st.add_vertex(von)
		st.add_vertex(bis)
		tool.cutter._cables(von, bis, {}, 1.0)
		tool.cutter._brackets(von, bis, {}, 0.35)
		if h.is_empty():
			continue
		if i % 5 == 0:
			Fx.sparks(bis, h.normal)
		if h.collider is Loot:
			_anstossen(h.collider, bis, d * 1.5)
	var bild := MeshInstance3D.new()
	bild.mesh = st.commit()
	var m := _stoff(Color(1.0, 0.65, 0.3), 3.0)
	bild.material_override = m
	bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bild)
	bild.global_transform = Transform3D.IDENTITY
	var tw := bild.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.25)
	tw.tween_callback(bild.queue_free)


## Druckstoss: kraft ist das Tempo in m/s direkt daneben.
func _druck(von: Vector3, kraft: float, weit: float) -> void:
	for l: Loot in Loot.all:
		var weg := l.global_position - von
		if l != tool.p.held and weg.length() < weit:
			_anstossen(l, l.global_position, weg.normalized() * minf(l.mass * kraft, 30.0) * _nach(weg.length(), weit))
	var p := tool.p
	var hin := p.com - von
	var f := _nach(hin.length(), weit * 1.5)
	if f > 0.0:
		p._impulse(hin.normalized() * p.bau.kg * kraft * f)
		p.tension = minf(p.tension, 1.0 - 0.9 * f) # nah dran wird man benommen
		p.impact.emit(6.0 * f, von)


static func _nach(d: float, weit: float) -> float:
	var x := clampf(1.0 - d / weit, 0.0, 1.0)
	return x * x


static func _anstossen(l: Loot, at: Vector3, stoss: Vector3) -> void:
	if l.freeze:
		return
	l.sleeping = false
	l.apply_impulse(stoss.limit_length(l.mass * 6.0), at - l.global_position)


# --- Ablauf -----------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_takt += 1
	if tool.mode < CutTool.LADUNG or tool.mode == CutTool.KABEL:
		_geist.visible = false
		_gezogen = true # wer mit gedrueckter Taste wechselt, setzt nicht gleich etwas
	for q: Dictionary in haftend:
		_nachfuehren(q)
	for i in range(_bolzen.size() - 1, -1, -1):
		_fliegen(_bolzen[i], dt)
		if _bolzen[i].t <= 0.0:
			(_bolzen[i].bild as Node).queue_free()
			_bolzen.remove_at(i)
	if _auftrag.size() and _takt % 8 == 0 and not tool.running and not tool.cutter._laeuft:
		(_auftrag.pop_front() as Callable).call()
	if _folgen.size():
		_folgen_pruefen()


## Was haftet, faehrt mit. Ist das Teil darunter weg, sucht es sich das Stueck, das jetzt dort liegt, sonst bleibt es in der Luft.
func _nachfuehren(q: Dictionary) -> void:
	if is_instance_valid(q.an) and (q.an as Node3D).is_inside_tree() and not (q.an as Node).is_queued_for_deletion():
		var an: Node3D = q.an
		q.lage = an.global_transform * (Transform3D(Basis.IDENTITY, (q.v0 as Vector3) - (an as Loot).versatz) if an is Loot else Transform3D.IDENTITY) * (q.lokal as Transform3D)
	elif _takt % 10 == 0:
		var x: Transform3D = q.lage
		var h := tool._ray(x.origin + x.basis.z * 0.08, -x.basis.z, 0.2)
		if h.size():
			q.an = h.collider
			q.lokal = (q.an as Node3D).global_transform.affine_inverse() * x
			q.v0 = (q.an as Loot).versatz if q.an is Loot else Vector3.ZERO
	(q.bild as Node3D).global_transform = (q.lage as Transform3D) * _liegt()
	(q.bild as Node3D).visible = _takt % 40 > 5


func _fliegen(b: Dictionary, dt: float) -> void:
	b.t -= dt
	var v: Vector3 = b.v
	var d := v.normalized()
	var h := tool._ray(b.p, d, v.length() * dt)
	if h.is_empty():
		b.p += v * dt
		(b.bild as Node3D).global_position = b.p
		return
	b.t = 0.0
	tool.zuletzt = CutTool.BLASTER
	var at: Vector3 = h.position
	if h.collider is Loot:
		_anstossen(h.collider, at, d * 6.0)
	Fx.sparks(at, h.normal)
	_blitz(at + (h.normal as Vector3) * 0.1, Color(0.45, 0.8, 1.0), 4.0)
	Feuer.bei(tool.cutter.level).zuenden(at, 0.35)
	# flach auftreffende Schuesse brennen nicht laengs durch die Wand, sondern halb schraeg hinein
	var ring := PackedVector2Array()
	for i in 12:
		ring.push_back(Vector2.from_angle(TAU * i / 12.0) * LOCH)
	var keine: Array[PackedVector2Array] = []
	_auftrag.push_front(_ausstanzen.bind(Transform3D(_quer(((h.normal as Vector3) - d).normalized()), at), ring, keine, 0.3, d * 2.5, 0.3))


# --- Bilder -----------------------------------------------------------------------------------------

func _blitz(at: Vector3, c: Color, hell: float) -> void:
	var o := OmniLight3D.new()
	o.light_color = c
	o.light_energy = hell
	o.omni_range = 7.0
	add_child(o)
	o.global_position = at
	for k in 3:
		Fx.sparks(at, _irgendwohin())
	Fx.dust(at)
	var tw := o.create_tween()
	tw.tween_property(o, "light_energy", 0.0, 0.3)
	tw.tween_callback(o.queue_free)


static func _form(mine: bool) -> Mesh:
	if mine:
		var c := CylinderMesh.new()
		c.top_radius = 0.045
		c.bottom_radius = 0.075
		c.height = 0.045
		c.radial_segments = 12
		c.rings = 1
		return c
	var t := TorusMesh.new()
	t.inner_radius = RING - 0.012
	t.outer_radius = RING + 0.012
	t.rings = 28
	t.ring_segments = 6
	return t


static func _stoff(c: Color, hell: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(c.r * hell, c.g * hell, c.b * hell, 0.85)
	return m


## Die Netze stehen auf y, die Flaeche zeigt nach z.
static func _liegt() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.015))


static func _quer(n: Vector3) -> Basis:
	return Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.95 else Vector3.RIGHT)


static func _irgendwohin() -> Vector3:
	return Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized()

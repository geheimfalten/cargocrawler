extends Node3D
## Kabelschiesser (Taste 8): verlegt Kabelbaeume Schuss fuer Schuss. Rechte Maustaste schiesst, H nimmt den letzten Schuss zurueck.
## - Der erste Schuss sitzt auf einem Anschluss: Verteiler, Akkubank oder eines der Geraete aus world/bordgeraete.gd.
## - Jeder weitere setzt eine Schelle dorthin, wo er trifft, und spannt das Kabel bis dahin. Zwischen zwei Schellen muss freie Bahn sein.
## - Der Schuss auf einen zweiten Anschluss schliesst den Strang. Ab dann fliessen Strom und Signal, und man kann ihn kappen und flicken.
## - Ein loses Geraet schraubt der erste Schuss an die naechste Wand. Ein Schuss auf eine Drahtspule fuellt die Trommel.
## CutTool legt den Knoten an und reicht die Taste durch, wie bei player/sprengzeug.gd.

const WEIT := 14.0            ## m, so weit fliegt der Dorn
const STUECK := 7.0           ## m, laenger spannt kein Stueck
const TEMPO := 45.0           ## m/s
const VOLL := 120.0
const SPULE := 20.0           ## m je Drahtspule
const START := 60.0

var tool: CutTool
var geraete: Bordgeraete
var von := []                 ## [Anschluss, Ort, Titel], leer: noch kein Strang angefangen
var weg := PackedVector3Array()
var kabel: Array[Cable] = []
var schellen: Array[Node3D] = []
var _gezogen := true
var _pause := 0.0
var _dorn := {}               ## fliegender Dorn: {p, ziel, tun, bild, faden}
var _linie: MeshInstance3D
var _punkt: MeshInstance3D
var _text: Label3D
var _stoff: StandardMaterial3D
var _buchsen: Array[Label3D] = []
var _t := 0


static func vorrat() -> float:
	return float(Ausruestung.hat.get("kabel_m", START))


static func _nimm(m: float) -> void:
	Ausruestung.hat["kabel_m"] = clampf(vorrat() - m, 0.0, VOLL)


func _ready() -> void:
	set_meta("buendel", true) # kein schneidbares Teil
	_stoff = StandardMaterial3D.new()
	_stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_linie = MeshInstance3D.new()
	var z := CylinderMesh.new()
	z.top_radius = 0.012
	z.bottom_radius = 0.012
	z.height = 1.0
	z.radial_segments = 6
	z.rings = 1
	_linie.mesh = z
	_punkt = MeshInstance3D.new()
	var k := SphereMesh.new()
	k.radius = 0.045
	k.height = 0.09
	k.radial_segments = 12
	k.rings = 6
	_punkt.mesh = k
	for m: MeshInstance3D in [_linie, _punkt]:
		m.material_override = _stoff
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
	_text = _schrift(20)


func _schrift(gross: int) -> Label3D:
	var t := Label3D.new()
	t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	t.fixed_size = true
	t.no_depth_test = true
	t.pixel_size = 0.0011
	t.font_size = gross
	t.outline_size = 6
	t.visible = false
	add_child(t)
	return t


func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	match (e as InputEventKey).physical_keycode:
		KEY_8:
			tool.pick(CutTool.KABEL)
			if tool.mode == CutTool.KABEL:
				tool.note = "Kabelschießer: Rechtsklick auf einen Anschluss, dann von Wand zu Wand bis zum nächsten. H: Schuss zurück"
		KEY_H:
			if tool.mode == CutTool.KABEL:
				zurueck()


## Den letzten Schuss zuruecknehmen, das Kabel laeuft wieder auf die Trommel.
func zurueck() -> void:
	if von.is_empty():
		tool.note = "Kein Strang angefangen"
		return
	if kabel.is_empty():
		von = []
		weg.clear()
	else:
		var c := kabel.pop_back() as Cable
		_nimm(-weg[-1].distance_to(weg[-2]))
		if is_instance_valid(c):
			c.queue_free()
		weg.remove_at(weg.size() - 1)
	if schellen.size() and schellen.size() >= weg.size():
		schellen.pop_back().queue_free()


## Ein Tick mit gewaehltem Kabelschiesser, gerufen von CutTool.step.
func step(dt: float, down: bool, o: Vector3, d: Vector3) -> void:
	_t += 1
	_pause -= dt
	var neu := down and not _gezogen
	_gezogen = down
	if geraete == null:
		geraete = Bordgeraete.bei(tool.cutter.level)
	var p := tool.p
	if geraete == null or p.tension < 0.4:
		_zeigen_aus()
		if neu:
			tool.note = "Hier gibt es kein Bordnetz"
		return
	_pruefen()
	var ab := maxf(0.4, (p.limbs[1].shoulder() - o).dot(d))
	var h := tool._ray(o + d * ab, d, WEIT)
	var q := ziel(h)
	_zeigen(q)
	if not neu or _pause > 0.0 or _dorn.size():
		return
	if q.tun == "":
		tool.note = q.text
		return
	_pause = 0.3
	_abfeuern(q)


## Was wuerde ein Schuss hier tun? {tun, at, n, text, gut, an, l}. tun: "" (geht nicht), spule, schrauben, anfang, schelle, ende
func ziel(h: Dictionary) -> Dictionary:
	var q := {"tun": "", "at": Vector3.INF, "n": Vector3.UP, "text": "Zu weit weg", "an": [], "l": null}
	if h.is_empty():
		return q
	q.at = h.position
	q.n = h.normal
	var l := h.collider as Loot
	if l and l.id == "r_drahtspule" and not l.freeze:
		q.merge({"tun": "spule", "l": l, "text": "Drahtspule: +%d m" % roundi(SPULE)}, true)
		if vorrat() >= VOLL - 1.0:
			q.merge({"tun": "", "text": "Die Trommel ist voll"}, true)
		return q
	if l and Bordgeraete.ARTEN.has(l.id) and not l.freeze:
		q.merge({"tun": "schrauben", "l": l, "text": "%s an die Wand schrauben" % l.title}, true)
		return q
	if l and not l.freeze:
		q.text = "Das treibt, da hält keine Schelle"
		return q
	var an := geraete.anschluss(h.collider, h.position)
	if von.is_empty():
		if an.is_empty():
			q.text = "Fang an einem Verteiler oder Gerät an"
			return q
		q.merge({"tun": "anfang", "an": an, "at": an[1], "text": "Hier anfangen: " + String(an[2])}, true)
		return q
	if an.size() and an[0] == von[0]:
		q.text = "Hier fängt der Strang schon an"
		return q
	var hier: Vector3 = an[1] if an.size() else (h.position as Vector3) + (h.normal as Vector3) * 0.05
	q.at = hier
	var lang := weg[-1].distance_to(hier)
	if lang > STUECK:
		q.text = "Zu weit für ein Stück: %.1f von %.0f m" % [lang, STUECK]
	elif lang < 0.15:
		q.text = "Zu nah an der letzten Schelle"
	elif lang > vorrat():
		q.text = "Zu wenig Kabel auf der Trommel"
	elif _verbaut(weg[-1], hier, h.collider):
		q.text = "Dazwischen ist etwas im Weg"
	elif an.size():
		if geraete.strecken.any(func(s: Bordgeraete.Strecke) -> bool: return s.a == von[0] and s.b == an[0] or s.b == von[0] and s.a == an[0]):
			q.text = "Diese zwei sind schon verbunden"
			return q
		q.merge({"tun": "ende", "an": an, "text": "Anschließen: %s, %.1f m" % [an[2], lang]}, true)
	else:
		q.merge({"tun": "schelle", "text": "%.1f m" % lang}, true)
	return q


## Freie Bahn zwischen zwei Schellen? An den Enden darf es anliegen.
func _verbaut(a: Vector3, b: Vector3, am: Object) -> bool:
	var d := (b - a).normalized()
	var ohne: Array[RID] = []
	for k in 4:
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + d * 0.06, b - d * 0.06, Player.LAYER_WORLD, ohne))
		if h.is_empty():
			return false
		if h.collider != am and h.collider != (von[3] if von.size() > 3 else null) and (h.position as Vector3).distance_to(b) > 0.12 and (h.position as Vector3).distance_to(a) > 0.12:
			return true
		if h.collider == am and not am is Loot and (h.position as Vector3).distance_to(b) > 0.35 and (h.position as Vector3).distance_to(a) > 0.35:
			return true # dieselbe Wand, aber um die Ecke
		ohne.push_back(h.rid)
	return false


func _abfeuern(q: Dictionary) -> void:
	var p := tool.p
	var los := p.limbs[1].foot
	var bild := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.006
	c.bottom_radius = 0.016
	c.height = 0.16
	c.radial_segments = 8
	bild.mesh = c
	bild.material_override = Look.glow(Color(1.0, 0.75, 0.3), 2.5)
	bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bild)
	var faden := MeshInstance3D.new()
	faden.mesh = _linie.mesh
	var m := _stoff.duplicate() as StandardMaterial3D
	m.albedo_color = Color(0.85, 0.65, 0.2, 0.9)
	faden.material_override = m
	faden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(faden)
	_dorn = {"p": los, "q": q, "bild": bild, "faden": faden}
	p._impulse(((los - (q.at as Vector3)).normalized()) * p.bau.kg * 0.12)
	Fx.dust(los, (q.at as Vector3) - los)


func _strich(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var l := maxf(a.distance_to(b), 0.01)
	m.global_transform = Transform3D(MeshKit.basis_y((b - a) / l) * Basis.from_scale(Vector3(1, l, 1)), (a + b) * 0.5)


func _physics_process(dt: float) -> void:
	if tool.mode != CutTool.KABEL:
		_zeigen_aus()
		_gezogen = true # wer mit gedrueckter Taste wechselt, schiesst nicht gleich
	if _dorn.is_empty():
		return
	var at: Vector3 = _dorn.q.at
	if is_instance_valid(_dorn.q.l):
		at = (_dorn.q.l as Loot).global_position
	var p: Vector3 = (_dorn.p as Vector3).move_toward(at, TEMPO * dt)
	_dorn.p = p
	(_dorn.bild as Node3D).global_position = p
	if at.distance_to(p) > 0.02:
		(_dorn.bild as Node3D).global_basis = MeshKit.basis_y((at - p).normalized())
	_strich(_dorn.faden, weg[-1] if weg.size() else tool.p.limbs[1].foot, p)
	if p.distance_to(at) > 0.05:
		return
	(_dorn.bild as Node).queue_free()
	(_dorn.faden as Node).queue_free()
	var q: Dictionary = _dorn.q
	_dorn = {}
	treffen(q)


## Der Dorn sitzt.
func treffen(q: Dictionary) -> void:
	Fx.sparks(q.at, q.n)
	match String(q.tun):
		"spule":
			if is_instance_valid(q.l):
				_nimm(-SPULE)
				geraete._schlucken(q.l, tool.p.chest.global_position)
				tool.note = "Trommel: %d m" % roundi(vorrat())
		"schrauben":
			if is_instance_valid(q.l) and not (q.l as Loot).freeze and tool.p.held != q.l:
				var warum := geraete.anbringen(q.l)
				tool.note = warum if warum != "" else "%s sitzt. %s" % [(q.l as Loot).title, "Jetzt anschließen" if (Bordgeraete.ARTEN[(q.l as Loot).id].an as Dictionary).size() else "Braucht keinen Strom"]
		"anfang":
			von = (q.an as Array).duplicate()
			var x := geraete.dinge.filter(func(y: Bordgeraete.Ding) -> bool: return y.name == String(von[0]).get_slice(".", 0))
			von.push_back(x[0].l if x.size() else (geraete.werk.geraete[String(von[0]).get_slice(".", 0)] as Netz.Geraet).node)
			weg = PackedVector3Array([von[1]])
			_schelle(von[1], q.n)
			tool.note = "Strang beginnt: %s" % von[2]
		"schelle", "ende":
			if von.is_empty():
				return
			_nimm(weg[-1].distance_to(q.at))
			kabel.push_back(geraete.stueck(weg[-1], q.at))
			weg.push_back(q.at)
			_schelle(q.at, q.n)
			if q.tun == "ende":
				_fertig(q.an)


func _schelle(at: Vector3, n: Vector3) -> void:
	var m := MeshInstance3D.new()
	var k := MeshKit.new()
	k.mat(Color("8a9196"), 0.7, 0.4).box(Vector3(0.13, 0.02, 0.05), 0.004, Vector3(0, -0.04, 0))
	k.mat(Color("d9a92e"), 0.2, 0.6).box(Vector3(0.09, 0.05, 0.036), 0.012)
	m.mesh = k.commit()
	m.material_override = Look.variant(1.0)
	m.visibility_range_end = 25.0
	m.set_meta("buendel", true)
	geraete.add_child(m)
	m.global_transform = Transform3D(MeshKit.basis_y(n), at)
	schellen.push_back(m)


func _fertig(an: Array) -> void:
	var q := geraete.verlegen(von[0], an[0], weg, kabel)
	var lang := 0.0
	for k in weg.size() - 1:
		lang += weg[k].distance_to(weg[k + 1])
	var strom: bool = (geraete.werk.nass.strom as Dictionary).has(q.b) and (geraete.werk.nass.strom as Dictionary).has(q.a)
	tool.note = "%s und %s verbunden, %.0f m Kabel. %s" % [String(von[2]).get_slice(",", 0), String(an[2]).get_slice(",", 0), lang, "Strom liegt an" if strom else "Noch kommt kein Strom"]
	von = []
	weg = PackedVector3Array()
	kabel = []
	schellen = []


## Wer das angefangene Kabel zerschneidet oder das Geraet dahinter abreisst, faengt neu an.
func _pruefen() -> void:
	if von.is_empty():
		return
	var kaputt := not Netz.heil(von[3])
	for c in kabel:
		kaputt = kaputt or not is_instance_valid(c) or c.is_queued_for_deletion() or c.schnitte.size() > 0
	if kaputt:
		von = []
		weg = PackedVector3Array()
		kabel = []
		schellen = []
		tool.note = "Der angefangene Strang ist ab"


# --- Anzeige ------------------------------------------------------------------------------------------------

func _zeigen_aus() -> void:
	_linie.visible = false
	_punkt.visible = false
	_text.visible = false
	for t in _buchsen:
		t.visible = false


func _zeigen(q: Dictionary) -> void:
	var da: bool = (q.at as Vector3).is_finite()
	var gut: bool = q.tun != ""
	_stoff.albedo_color = Color(0.4, 1.0, 0.8, 0.75) if gut else Color(1.0, 0.35, 0.25, 0.6)
	_punkt.visible = da
	_text.visible = da
	_linie.visible = da and weg.size() > 0 and not q.tun in ["spule", "schrauben"]
	if da:
		_punkt.global_position = q.at
		_text.global_position = (q.at as Vector3) + Vector3.UP * 0.12
		_text.text = q.text
		_text.modulate = Color(0.75, 1.0, 0.9) if gut else Color(1.0, 0.7, 0.6)
	if _linie.visible:
		_strich(_linie, weg[-1], q.at)
	if _t % 10 == 0:
		_buchsen_zeigen()


## Anschluesse in der Naehe beschriften
func _buchsen_zeigen() -> void:
	var orte := []
	for x in geraete.dinge:
		if x.ort.distance_to(tool.p.com) < 7.0:
			for a: String in Bordgeraete.ARTEN["nm_" + x.art].an:
				orte.push_back([geraete.buchse(x, a), Bordgeraete.ANSCHLUSS[a], (geraete.werk.nass.get("strom", {}) as Dictionary).has(x.name + "." + a)])
	for g: Netz.Geraet in geraete.werk.geraete.values():
		if g.leitet.has("strom") and not g.has_meta("still") and Netz.heil(g.node) and g.node.global_position.distance_to(tool.p.com) < 9.0:
			orte.push_back([g.node.global_position, g.titel, g.laeuft])
	for k in maxi(orte.size(), _buchsen.size()):
		if k >= _buchsen.size():
			_buchsen.push_back(_schrift(16))
		_buchsen[k].visible = k < orte.size()
		if k < orte.size():
			_buchsen[k].global_position = orte[k][0]
			_buchsen[k].text = "● " + String(orte[k][1])
			_buchsen[k].modulate = Color(1.0, 0.85, 0.35) if orte[k][2] else Color(0.6, 0.65, 0.7)

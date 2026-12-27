extends Node3D
## Bewegter Rumpf. Wohin er faehrt, bestimmt allein das Uhrwerk (uhrwerk.gd). Dieser Knoten traegt die genauen, schneidbaren
## Teile als bewegte Koerper. Er wird als Letztes im Tick gesetzt: Knoten, Kollision und Marder stimmen dann ueberein.

const Boden := preload("res://orbit/boden.gd")
const Bergung := preload("res://orbit/bergung.gd")
const DICKE := 0.14
const NAH := 20.0             ## m bis zum Rumpf: ab hier ist er echt
const FERN := 26.0
const FENDER := 0.45          ## so weit stehen die Eckpuffer vor: dazwischen passt ein Marder

var level: Node3D
var titel := ""
var innen := Vector3.ZERO     ## halbe Innenmasse, null: offene Platte
var halb := Vector3.ONE       ## halbe Aussenmasse ohne Puffer
var art := ""
var bahn: RefCounted          ## Schiff im Uhrwerk
var offen := false            ## Wrackstueck: Loses zwischen den Traegern faehrt mit
var mond := {}                ## kleiner Mond: Radius und Anziehung, siehe monde.gd
var schollen := {}            ## Mondboden, siehe boden.gd
var korb := AABB()            ## Bergekorb in Rumpfkoordinaten
var bord := ""                ## Ort, zu dem es hier an Bord geht (system.gd BORD)
var stamm := ""               ## Wrack: fester Name dieses Stuecks an diesem Ort, fuer feld.fort
var beute := {}               ## Wrack: Schluessel -> Modell, wofuer der Schlepper zahlt (bergung.gd)
var einzeln := false          ## ein einziges Teil: das groesste Stueck bleibt, der Rest faellt ab
var teile: Array[Cutter.Solid] = []
var v := Vector3.ZERO
var w := Vector3.ZERO         ## Drehgeschwindigkeit
var _a := Vector3.ZERO        ## gleichmaessige Beschleunigung, ohne Stoesse
var _dw := Vector3.ZERO
var nah := true               ## die echten Teile sind da. Sonst fliegt nur das Fernbild
var teile_da := Node3D.new()  ## traegt die echten Teile, bleibt in der Ferne einfach stehen
var fern := Node3D.new()      ## Fernbild: alles in einem Netz
var ladung: Array = []        ## [Loot, Lage im Rumpf] solange das Schiff fern ist
var _fest := 0                ## Ticks, bis die Waende wieder anstossen
var _neu_da := true           ## Suchkaesten neu setzen, auch wenn der Koerper steht
var _neu := true              ## Fernbild muss neu gebaut werden

static var vorrat := {}       ## Modell -> [Netz, Flaechen], im Hintergrund vorbereitet
var langsam := false          ## waehrend einer Reise: nach jedem grossen Teil ein Bild Pause

signal stoss(stufe: int, tempo: float, wo: Vector3)


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	teile_da.top_level = true
	add_child(teile_da)
	add_child(fern)
	fern.visible = false


func aufstellen() -> void:
	transform = bahn.szene
	teile_da.transform = bahn.szene
	v = bahn.szene_v
	w = bahn.szene_dw


func tempo(p: Vector3) -> Vector3:
	return v + w.cross(p - global_position)


## Was mitfaehrt, wird mitgenommen, solange das Schiff ruhig faehrt. Einen Stoss spuert Loses erst durch die Wand.
func mitnahme(p: Vector3) -> Vector3:
	var r := p - global_position
	return _a + _dw.cross(r) + w.cross(w.cross(r))


func fahren(dt: float, abstand: float) -> void:
	var a: Vector3 = (bahn.szene_v - v) / dt
	var dw: Vector3 = (bahn.szene_dw - w) / dt
	_a = a if a.length() < 0.7 else Vector3.ZERO
	_dw = dw if dw.length() < 0.3 else Vector3.ZERO
	v = bahn.szene_v
	w = bahn.szene_dw
	global_transform = bahn.szene
	if nah and abstand > FERN:
		_wechseln(false)
	elif not nah and abstand < NAH:
		_wechseln(true)
	if not nah:
		return
	teile_da.global_transform = bahn.szene
	if _fest > 0:
		_fest -= 1
		if _fest == 0:
			_fest_werden()
	elif _halt > 0:
		_halt -= 1
		if _halt == 0:
			_halt_pruefen()
	if bahn.fest and v == Vector3.ZERO and Engine.get_physics_frames() % 20 != 0 and not _neu_da:
		return
	_neu_da = false
	for k in range(teile.size() - 1, -1, -1):
		var s := teile[k]
		if is_instance_valid(s.node) and not s.node.is_queued_for_deletion():
			s.box = s.mi.global_transform * s.mi.mesh.get_aabb()
		elif s.task < 0:
			teile.remove_at(k)
			_neu = true
			_halt = 5


var _halt := 0                 ## Ticks, bis nachgesehen wird, was seinen Halt verloren hat


## Bergeteile haengen am Nachbarn. Ist der an allen Ankern weggeschnitten, etwa die Konsole unter einem Container, kommen sie frei.
func _halt_pruefen() -> void:
	if beute.is_empty():
		return
	var raum := get_world_3d().direct_space_state
	var kugel := SphereShape3D.new()
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = kugel
	frage.collision_mask = Player.LAYER_WORLD
	for s: Cutter.Solid in teile.duplicate():
		if not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or not s.node.has_meta("bergung") or not s.node is CollisionObject3D:
			continue
		if s.task >= 0: # wird gerade geschnitten
			_halt = 10
			continue
		var koerper: RID = (s.node as CollisionObject3D).get_rid()
		var lage: Transform3D = PhysicsServer3D.body_get_state(koerper, PhysicsServer3D.BODY_STATE_TRANSFORM) # wo die Physik es sieht, wie die Nachbarn
		kugel.radius = Bergung.NAH.get(s.node.get_meta("was"), 0.15)
		frage.exclude = [koerper]
		var haelt_ := false
		for a: Vector3 in s.node.get_meta("anker"):
			frage.transform = Transform3D(Basis.IDENTITY, lage * a)
			if raum.intersect_shape(frage, 8).any(func(q: Dictionary) -> bool: return (q.collider as Node).get_parent() == teile_da and not (q.collider as Node).is_queued_for_deletion()):
				haelt_ = true
				break
		if not haelt_:
			var at := s.mi.global_transform * s.mi.mesh.get_aabb().get_center()
			var l: Loot = await level.cutter.loosen(s, tempo(at))
			if l:
				l.angular_velocity = w


## Zwischen echtem Rumpf und Fernbild wechseln. Loses an Bord wird solange verstaut.
func _wechseln(da: bool) -> void:
	nah = da
	if not da:
		if _neu:
			_fernbild()
		for l: Loot in Loot.all:
			if not l.freeze and (drin(l.global_position) or mond.size() and bahn.szene.origin.distance_to(l.global_position) < mond.r + 10.0):
				ladung.push_back([l, global_transform.affine_inverse() * l.global_transform])
		for q: Array in ladung:
			var l: Loot = q[0]
			l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
			l.freeze = true
			l.visible = false
			l.global_position = Vector3(0, -7000, 0) + l.global_position
			l.reset_physics_interpolation()
	else:
		teile_da.global_transform = bahn.szene
		teile_da.reset_physics_interpolation()
	fern.visible = not da
	teile_da.visible = da
	_fest = 0
	_neu_da = true
	for n in teile_da.get_children():
		if n is CollisionObject3D: # erst an den Platz ruecken, dann fest werden: sonst fegen die Waende alles weg
			(n as CollisionObject3D).collision_layer = 0
		if n is AnimatableBody3D and da:
			n.reset_physics_interpolation()
	if da:
		_fest = 3
	else:
		for s in teile:
			s.box = AABB(Vector3(0, -9000, 0), Vector3.ZERO)


## Die Waende sind an ihrem Platz: jetzt stossen sie wieder an, und Loses kommt zurueck.
func _fest_werden() -> void:
	for n in teile_da.get_children():
		if n is CollisionObject3D:
			(n as CollisionObject3D).collision_layer = Player.LAYER_WORLD
	for q: Array in ladung:
		if is_instance_valid(q[0]):
			var l: Loot = q[0]
			l.global_transform = global_transform * (q[1] as Transform3D)
			l.freeze = false
			l.visible = true
			l.linear_velocity = tempo(l.global_position)
			l.angular_velocity = w
			l.reset_physics_interpolation()
	ladung.clear()


func _fernbild() -> void:
	_neu = false
	for n in fern.get_children():
		if not n.has_meta("bleibt"):
			n.queue_free()
	var nach := {}                # Material -> Werkzeug
	for s in teile:
		if not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or s.node.has_meta("innen"):
			continue
		var lage := teile_da.global_transform.affine_inverse() * s.mi.global_transform
		if s.wedges.size() or not s.node.has_meta("heil"): # Geschnittenes hat ein anderes Netzformat
			var m := MeshInstance3D.new()
			m.mesh = s.mi.mesh
			m.material_override = s.mi.material_override
			m.transform = lage
			fern.add_child(m)
			continue
		if s.mi.mesh is ArrayMesh and (s.mi.mesh as ArrayMesh).surface_get_array_index_len(0) > 4500: # grosse Modelle behalten ihre Fernstufen
			var g := MeshInstance3D.new()
			g.mesh = s.mi.mesh
			g.material_override = s.mi.material_override
			g.transform = lage
			fern.add_child(g)
			continue
		var mat := s.mi.material_override
		if not nach.has(mat):
			nach[mat] = SurfaceTool.new()
		(nach[mat] as SurfaceTool).append_from(s.mi.mesh, 0, lage)
	for mat: Material in nach:
		var m := MeshInstance3D.new()
		m.mesh = (nach[mat] as SurfaceTool).commit()
		m.material_override = mat
		fern.add_child(m)
	for n in fern.get_children(): # in der Ferne lohnt kein Schattenwurf
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Folgen eines Zusammenstosses. mittel: Lampen und Angeschnittenes reissen ab. hart: dazu ein bis zwei Platten an der Stelle.
func treffer(stufe: int, staerke: float, ort: Vector3, aus: Vector3) -> void:
	stoss.emit(stufe, staerke, ort)
	if stufe == 0 or not nah: # in der Ferne aendert ein Stoss nur die Bahn
		return
	var weg: Array[Cutter.Solid] = []
	var platten: Array = []
	for s in teile:
		if not is_instance_valid(s.node) or s.node.is_queued_for_deletion() or s.task >= 0:
			continue
		var was: String = s.node.get_meta("was", "")
		if was == "s_bordlampe" or s.hold < 0.45 and s.mi.global_position.distance_to(ort) < 7.0:
			weg.push_back(s)
		elif was == "huellenfeld" or s.node.has_meta("lose"):
			platten.push_back([(s.mi.global_transform * s.mi.mesh.get_aabb().get_center()).distance_to(ort) * (0.4 + 0.6 * s.hold), s])
	if stufe == 2:
		platten.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		for k in mini(1 + int(randf() < 0.5), platten.size()):
			weg.push_back(platten[k][1])
	for s in weg:
		var at := s.mi.global_transform * s.mi.mesh.get_aabb().get_center()
		var raus := (at - global_position).normalized()
		Fx.sparks(at, raus)
		var l: Loot = await level.cutter.loosen(s, tempo(at) + (raus - aus * 0.3) * 0.5)
		if l == null:
			continue
		l.angular_velocity = w + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.6
		l.collision_mask = Player.LAYER_ITEM | Player.LAYER_PLAYER # erst frei kommen, dann wieder anstossen
		l.create_tween().tween_callback(func() -> void: l.collision_mask |= Player.LAYER_WORLD).set_delay(2.0)


## Abstand zum Rumpf ohne Puffer.
func luecke(p: Vector3) -> float:
	if mond.size():
		return maxf(0.0, bahn.szene.origin.distance_to(p) - mond.r - 1.5)
	return bahn.szene.origin.distance_to(p) - halb.length() if bahn.szene.origin.distance_to(p) > halb.length() + 40.0 else _dicht(p)


func _dicht(p: Vector3) -> float:
	var q := global_transform.affine_inverse() * p
	if bahn.kloetze.size() < 2:
		return q.distance_to(q.clamp(-halb, halb))
	var best := INF
	for x: Array in bahn.kloetze:
		best = minf(best, q.distance_to(q.clamp(x[0] - x[1], x[0] + x[1])))
	return best


func drin(p: Vector3) -> bool:
	var h := halb if offen else innen
	return h != Vector3.ZERO and AABB(-h, h * 2.0).has_point(global_transform.affine_inverse() * p)


## Schneidbares Teil in Rumpfkoordinaten.
func teil(k: MeshKit, at: Vector3, was: String, genau := false) -> void:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = Look.variant(0.4)
	var f := CollisionShape3D.new()
	var q := BoxShape3D.new() # heile Teile sind massiv: nichts rutscht hindurch. Nach einem Schnitt gilt genau das Netz
	var bx := m.mesh.get_aabb()
	q.size = bx.size
	f.shape = Slicer.exact(m.mesh.get_faces()) if genau else q as Shape3D
	f.position = Vector3.ZERO if genau else bx.get_center()
	n.add_child(f)
	n.add_child(m)
	n.position = at
	n.set_meta("was", was)
	n.set_meta("draussen", true)
	n.set_meta("heil", true)
	teile_da.add_child(n)


## Im Hintergrund: Netze laden und ihre Flaechen auspacken.
static func vorbereiten(ids: Array) -> Dictionary:
	var out := {}
	for id: String in ids:
		if not vorrat.has(id) and not out.has(id):
			var m: Mesh = load("res://assets/meshes/%s.res" % id)
			out[id] = [m, m.get_faces()]
	return out


## Fertiges Modell als Teil, Kollision genau wie das Netz.
func modell(id: String, lage: Transform3D, anker := [], lose := false, was := "?", groesse := 1.0) -> void:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0
	var m := MeshInstance3D.new()
	m.mesh = vorrat[id][0] if vorrat.has(id) else load("res://assets/meshes/%s.res" % id)
	m.scale = Vector3.ONE * groesse
	m.material_override = Look.stoff("" if id.begins_with("ut_") else id, 0.3 if groesse == 1.0 else 0.22, 0.5, 0.8 if groesse == 1.0 else 0.0)
	var f := CollisionShape3D.new()
	var v: PackedVector3Array = vorrat[id][1] if vorrat.has(id) else m.mesh.get_faces()
	if groesse != 1.0:
		for i in v.size():
			v[i] *= groesse
	f.shape = Slicer.exact(v)
	n.add_child(f)
	n.add_child(m)
	n.transform = lage
	n.set_meta("was", id if was == "?" else was)
	n.set_meta("draussen", true)
	n.set_meta("heil", true)
	if anker.size():
		n.set_meta("anker", anker)
	if lose:
		n.set_meta("lose", true)
	teile_da.add_child(n)


## Grosses Wrack aus mehreren Teilen, siehe wracks.gd.
func wrack(plan: Dictionary) -> void:
	offen = true
	halb = bahn.halb
	for k in (plan.teile as Array).size():
		var q: Dictionary = plan.teile[k]
		var key := "%s/teil%d" % [stamm, k]
		if Bergung.WERT.has(q.id):
			beute[key] = q.id
			if level.fort.has(key): # schon verkauft
				continue
		modell(q.id, q.lage, q.anker, q.lose)
		if beute.has(key):
			teile_da.get_child(-1).set_meta("bergung", key)
		if langsam:
			await get_tree().process_frame


## Kleiner Mond mit seiner Basis, siehe monde.gd.
func mond_bauen(plan: Dictionary) -> void:
	mond = plan.mond
	einzeln = true
	halb = Vector3.ONE * float(mond.r)
	schollen = plan.schollen
	var grob := MeshInstance3D.new() # den Schatten wirft eine grobe Fassung
	grob.mesh = load("res://assets/meshes/%s_schatten.res" % mond.netz)
	grob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	teile_da.add_child(grob)
	var ganz := MeshInstance3D.new() # von weitem ist er ein einziges Netz mit Fernstufen
	ganz.mesh = load("res://assets/meshes/%s.res" % mond.netz)
	ganz.material_override = Look.stoff(mond.netz, 0.35, 0.3, 0.0)
	ganz.set_meta("bleibt", true)
	fern.add_child(ganz)
	if mond.hohl == 0.0:
		var kern: ArrayMesh = schollen.kern
		var felder := kern.surface_get_arrays(0)
		scholle([], felder, Boden.flaechen(felder)).remove_meta("heil")
		if langsam:
			await get_tree().process_frame
	for k in (schollen.felder as Array).size():
		if (schollen.felder[k] as Array).size():
			scholle([k], schollen.felder[k], schollen.flaechen[k])
			if langsam and k % 3 == 2:
				await get_tree().process_frame
	for q: Dictionary in plan.teile:
		modell(q.id, q.lage, q.anker)
		var teil_: Node3D = teile_da.get_child(teile_da.get_child_count() - 1)
		var bild := teil_.get_child(1) as MeshInstance3D
		bild.lod_bias = 1.6
		if String(q.id).begins_with("mi_"): # aus der Ferne sieht man nicht hinein, und die Sonne scheint kaum herein
			teil_.set_meta("innen", true)
			bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bild.visibility_range_end = 26.0
		if langsam:
			await get_tree().process_frame
	for q: Array in plan.licht:
		var o := OmniLight3D.new()
		o.position = q[0]
		o.light_color = q[1]
		o.light_energy = q[2]
		o.omni_range = q[3]
		o.omni_attenuation = 1.2
		o.light_specular = 0.4
		o.distance_fade_enabled = true
		o.distance_fade_begin = 34.0
		o.distance_fade_length = 10.0
		teile_da.add_child(o)


## Leitungsstueck in Rumpfkoordinaten, schneidbar.
func rohr(a: Vector3, b: Vector3, r: float, medium: String, geflickt := false) -> AnimatableBody3D:
	var l := a.distance_to(b)
	var k := MeshKit.new()
	k.mat((Bauplan.MEDIEN[medium][1] as Color).lightened(0.12 if geflickt else 0.0), 0.1, 0.65).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(r, l + r, 10).pop()
	k.mat(Color("5d7480"), 0.6, 0.45)
	for z: float in [-0.32, 0.32]:
		k.push(Vector3(0, 0, z * l), Vector3(90, 0, 0)).cyl(r * 1.45, 0.07, 10).pop()
	teil(k, (a + b) * 0.5, "leitung_" + medium)
	var n: AnimatableBody3D = teile_da.get_child(teile_da.get_child_count() - 1)
	var d := (b - a).normalized()
	n.basis = Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT)
	n.set_meta("anker", [Vector3(0, 0, l * 0.45), Vector3(0, 0, -l * 0.45)])
	n.set_meta("innen", true)
	(n.get_child(1) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	teile.push_back(level.cutter._register(n, n.get_child(1)))
	_neu_da = true
	return n


## Eine Scholle des Mondbodens. nummern: woraus sie besteht
func scholle(nummern: Array, felder: Array, flaechen: PackedVector3Array) -> AnimatableBody3D:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0
	var f := CollisionShape3D.new()
	f.shape = Slicer.exact(flaechen)
	n.add_child(f)
	var m := MeshInstance3D.new()
	m.mesh = Boden.netz(felder)
	m.material_override = Look.stoff(mond.netz, 0.35, 0.3, 0.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	n.set_meta("was", "")
	n.set_meta("draussen", true)
	n.set_meta("heil", true)
	n.set_meta("innen", true) # im Fernbild steht schon der ganze Mond
	n.set_meta("scholle", nummern)
	teile_da.add_child(n)
	return n


## Liegt eine Schnittform ueber mehreren heilen Schollen, werden sie vorher eine. Sonst hielte das Stueck an der Grenze fest.
func verschmelzen(knoten: Array) -> void:
	var alt: Array = teile.filter(func(s: Cutter.Solid) -> bool: return is_instance_valid(s.node) and knoten.has(s.node))
	if alt.size() < 2 or alt.any(func(s: Cutter.Solid) -> bool: return not s.node.has_meta("heil") or s.wedges.size() or s.fresh.size() or s.task >= 0):
		return
	var nummern := []
	var dreiecke := PackedInt32Array()
	for s: Cutter.Solid in alt:
		for k: int in s.node.get_meta("scholle"):
			nummern.push_back(k)
			dreiecke.append_array(schollen.stuecke[k])
	var felder := Boden.koerper(schollen, dreiecke)
	var n := scholle(nummern, felder, Boden.flaechen(felder))
	for s: Cutter.Solid in alt:
		level.cutter.fixed.erase(s)
		level.cutter.hot.erase(s)
		teile.erase(s)
		s.node.queue_free()
	teile.push_back(level.cutter._register(n, n.get_child(1)))


## Nach einem Schnitt baut der Schneider starre Teile in die Welt: hier werden daraus wieder bewegte Teile des Rumpfs.
func uebernehmen(s: Cutter.Solid) -> void:
	var alt := s.node as StaticBody3D
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = alt.collision_layer
	n.collision_mask = 0
	for key in alt.get_meta_list():
		n.set_meta(key, alt.get_meta(key))
	var lage := global_transform.affine_inverse() * alt.global_transform
	for kind in alt.get_children():
		alt.remove_child(kind)
		n.add_child(kind)
	n.remove_meta("heil")
	n.transform = lage
	teile_da.add_child(n)
	n.reset_physics_interpolation()
	_neu = true
	alt.queue_free()
	s.node = n
	teile.push_back(s)
	_neu_da = true
	_halt = 5


## Haelt diese Stelle noch am Gerippe? Kanten und Spanten tragen.
func haelt(p: Vector3) -> bool:
	var q := (global_transform.affine_inverse() * p).abs()
	if innen == Vector3.ZERO:
		return q.x < 0.5 and q.z < 0.5
	var d := 0.12
	var kante := int(q.x > innen.x - d) + int(q.y > innen.y - d) + int(q.z > innen.z - d)
	return kante >= 2 or (kante >= 1 and q.z < d)


func huette(tuer: float) -> void:
	halb = innen + Vector3.ONE * DICKE
	var blech := Color("8c8f88")
	var orange := Color("c8622e")
	var a := innen
	var platte := func(at: Vector3, g: Vector3, f: Color) -> void:
		var k := MeshKit.new()
		k.mat(f, 0.45, 0.5).box(g, 0.012)
		k.mat(f.darkened(0.45), 0.6, 0.45)
		var ax := g.min_axis_index()
		var u := (ax + 1) % 3
		var r := g
		r[ax] = DICKE + 0.03
		r[u] = 0.07
		if g[u] > 1.2:
			for s: float in [-0.25, 0.25]: # Sicken
				var o := Vector3.ZERO
				o[u] = g[u] * s
				k.box(r, 0.008, o)
		teil(k, at, "huellenfeld")
	var d := DICKE
	for z: float in [-0.5, 0.5]:
		var l := a.z
		var zz := a.z * z
		for s: float in [-1.0, 1.0]:
			platte.call(Vector3(0, s * (a.y + d * 0.5), zz), Vector3(a.x * 2.0, d, l - 0.01), blech)
		platte.call(Vector3(-a.x - d * 0.5, 0, zz), Vector3(d, a.y * 2.0, l - 0.01), blech)
		if z < 0.0:
			platte.call(Vector3(a.x + d * 0.5, 0, zz), Vector3(d, a.y * 2.0, l - 0.01), blech)
		else: # Seite mit offener Luke
			var x := a.x + d * 0.5
			var rand := (l - tuer) * 0.5
			var hoch := a.y - tuer * 0.5
			platte.call(Vector3(x, 0, rand * 0.5), Vector3(d, a.y * 2.0, rand), orange)
			platte.call(Vector3(x, 0, l - rand * 0.5), Vector3(d, a.y * 2.0, rand), orange)
			for s: float in [-1.0, 1.0]:
				platte.call(Vector3(x, s * (tuer * 0.5 + hoch * 0.5), l * 0.5), Vector3(d, hoch, tuer), orange)
	for s: float in [-1.0, 1.0]:
		platte.call(Vector3(0, 0, s * (a.z + d * 0.5)), Vector3(a.x * 2.0, a.y * 2.0, d), blech)
	for ax in 3: # Gerippe: zwoelf Kanten
		for e in 4:
			var at := Vector3.ZERO
			at[(ax + 1) % 3] = (a[(ax + 1) % 3] + d * 0.5) * (1.0 if e & 1 else -1.0)
			at[(ax + 2) % 3] = (a[(ax + 2) % 3] + d * 0.5) * (1.0 if e & 2 else -1.0)
			var g := Vector3.ONE * (d + 0.04)
			g[ax] = a[ax] * 2.0 + (d * 2.0 if ax == 2 else 0.0)
			var kb := MeshKit.new()
			kb.mat(Color("5a6064"), 0.6, 0.45).box(g, 0.01)
			teil(kb, at, "spant")
	if art != "eigen": # dort sitzen die Feldspulen
		_puffer()
	# Leuchte
	var k := MeshKit.new()
	k.mat(Color(1.0, 0.86, 0.66), 0.0, 0.5, 1.0).box(Vector3(0.18, 0.05, 1.2), 0.01)
	teil(k, Vector3(0, a.y - 0.04, 0), "s_bordlampe")
	var o := OmniLight3D.new()
	o.position = Vector3(0, a.y - 0.5, 0)
	o.light_color = Color(1.0, 0.86, 0.66)
	o.light_energy = 2.2
	o.omni_range = 7.0
	teile_da.add_child(o)
	teile_da.get_child(teile_da.get_child_count() - 2).set_meta("licht", o)
	o.set_meta("e", 2.2)


## Bergekorb im Heck: Was darin treibt, ist verkauft wie im Bergenetz am Wrack.
func bergekorb() -> void:
	var h := Vector3(0.75, 0.75, 0.62)
	korb = AABB(Vector3(-h.x, -h.y, -innen.z + 0.06), h * 2.0)
	var k := MeshKit.new()
	k.mat(Color("d0632f"), 0.2, 0.5)
	for ax in 3:
		for e in 4:
			var a := Vector3.ZERO
			a[(ax + 1) % 3] = h[(ax + 1) % 3] * (1.0 if e & 1 else -1.0)
			a[(ax + 2) % 3] = h[(ax + 2) % 3] * (1.0 if e & 2 else -1.0)
			var b := a
			a[ax] = -h[ax]
			b[ax] = h[ax]
			k.tube(PackedVector3Array([a, b]), 0.03, 8)
	teil(k, korb.get_center(), "bergekorb", true)


func im_korb(p: Vector3) -> bool:
	return korb.size.x > 0.0 and korb.has_point(global_transform.affine_inverse() * p)


## Schild an beiden Seiten und ueber der Luke.
func schild(text: String) -> void:
	for s: float in [-1.0, 1.0]:
		var k := MeshKit.new()
		k.mat(Color("24333a"), 0.3, 0.6).box(Vector3(0.07, 0.62, 0.42 * text.length() + 0.3), 0.01)
		k.mat(Color("ffd9a0"), 0.0, 0.6, 1.0).push(Vector3(s * 0.045, 0, 0), Vector3(0, 90 * s, 0)).label(text, 0.42).pop()
		teil(k, Vector3(s * (halb.x + 0.035), halb.y - 0.36, -innen.z * 0.42), "schild")


## Offene Platte als Trittstein.
func platte(g: Vector3) -> void:
	halb = g * 0.5
	var k := MeshKit.new()
	k.mat(Color("7d6a55"), 0.5, 0.6).box(g, 0.03)
	k.mat(Color("5a6064"), 0.6, 0.45)
	for s: float in [-0.3, 0.3]:
		k.box(Vector3(g.x * 0.96, g.y + 0.2, 0.16), 0.02, Vector3(0, 0, g.z * s))
	teil(k, Vector3.ZERO, "buchtdeck")
	_puffer()


func _puffer() -> void:
	for e in 8:
		var s := Vector3(1 if e & 1 else -1, 1 if e & 2 else -1, 1 if e & 4 else -1)
		var k := MeshKit.new()
		var g := FENDER + 0.16
		k.mat(Color("d9b44a"), 0.2, 0.6).box(Vector3.ONE * g, 0.05)
		if innen != Vector3.ZERO or s.y > 0:
			teil(k, s * (halb + Vector3.ONE * (g * 0.5 - 0.16)), "kantenpanzer")


## Beim Schneider anmelden, sobald alles steht.
func anmelden() -> void:
	for n in teile_da.get_children():
		if n is AnimatableBody3D:
			teile.push_back(level.cutter._register(n, n.get_child(1)))

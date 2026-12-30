class_name Baukasten
extends Node3D
## Was Wrack und Schiffe gemeinsam haben: Teile setzen, Leitungen legen, Geraete und Lampen ans Netz haengen.

var cells: Array[Builder.Cell] = []
var rooms := {}
var brackets: Array[Dictionary] = []   ## {node, loot, heat, a, b}
var flicker: Array[OmniLight3D] = []
var rng := RandomNumberGenerator.new()
var walls: Array[Wall] = []
var sight: Sight
var cutter: Cutter
var plan: Bauplan
var trag: Tragwerk
var netz: Netz
var rumpfe: Array[Rumpf] = []
var pulte: Array[Dictionary] = []     ## {node, geraet}
var dinge := {}                       ## "id|raum" -> Knoten
var rohre := {}                       ## Abzweige vom Hauptstrang zu den Geraeten, siehe tools/plan_abzweige.py
var _lampen := {}                     ## Raum -> [[Licht, Material, dunkel]]

signal cable_cut(where: Vector3)
signal module_loose(l: Loot)


func has_mesh(id: String) -> bool:
	return ResourceLoader.exists("res://assets/meshes/%s.res" % id)


## Handgeraete, die an einem Ort liegen: [Modell, Titel, kg, Wert, Text, Meta]. Fluege und Raetsel geben ihnen Arbeit.
const HANDGERAETE := {
	"wrack": [["ut_saugduese", "Saugdüse", 4.0, 90, "B halten: Wasser saugen, an einem Tank umfüllen. Umschalt und B: spritzen."], ["ut_wassertank_trag", "Tragbarer Wassertank", 9.0, 120, "Halb voll schwappt er. Zerschneiden lässt das Wasser heraus."], ["sm_messgeraet", "Strahlungsmesser", 1.1, 180, "In der Pfote zeigt er, wo es strahlt."]],
	"geologe": [["ab_handbohrer", "Handbohrer", 18.0, 140, "Spitze an den Fels halten."], ["ab_felsanker", "Felsanker", 2.0, 12, "Am Fels loslassen, dann hält er."]],
	"labor": [["ut_saugduese", "Saugdüse", 4.0, 90, "B halten: Wasser saugen, an einem Tank umfüllen. Umschalt und B: spritzen."], ["ut_wassertank_trag", "Tragbarer Wassertank", 9.0, 120, "Halb voll schwappt er. Zerschneiden lässt das Wasser heraus."], ["sm_messgeraet", "Strahlungsmesser", 1.1, 180, "In der Pfote zeigt er, wo es strahlt."], ["o2_flasche", "Sauerstoffflasche", 9.0, 40, "Leer."]],
	"bergung": [["nd_einzel", "Navigationsdüse", 2.4, 60, "Mit der Klebefläche an etwas Loses halten und loslassen."], ["nd_einzel", "Navigationsdüse", 2.4, 60, "Mit der Klebefläche an etwas Loses halten und loslassen."], ["ab_brechhammer", "Brechhammer", 14.0, 110, "Spitze an den Fels halten."]],
	"tanker": [["ut_saugduese", "Saugdüse", 4.0, 90, "B halten: Wasser saugen, an einem Tank umfüllen. Umschalt und B: spritzen."], ["ut_wassertank_trag", "Tragbarer Wassertank", 9.0, 120, "Halb voll schwappt er. Zerschneiden lässt das Wasser heraus."], ["ut_auffangbecken", "Auffangbecken", 20.0, 60, "Fängt schwebendes Wasser auf."], ["ut_sichtrohr_gerade", "Sichtrohr", 3.0, 25, "Saugdüse an ein Ende halten, das Wasser wandert hindurch."], ["ut_sichtrohr_gerade", "Sichtrohr", 3.0, 25, "Saugdüse an ein Ende halten, das Wasser wandert hindurch."], ["o2_flasche", "Sauerstoffflasche", 9.0, 40, "Leer."], ["nd_einzel", "Navigationsdüse", 2.4, 60, "Mit der Klebefläche an etwas Loses halten und loslassen."]]}


## Strahlungsmesser, Duesen, Bohrer und Flaschen wirken in jedem Schiff (world/abbau_hand.gd). ort: legt dort auch welche hin.
func handgeraete(ort := "") -> Node:
	if has_meta("hand"):
		return get_meta("hand")
	var h: Node = (load("res://world/abbau_hand.gd") as GDScript).new()
	h.set("level", self)
	set_meta("hand", h)
	add_child(h)
	if ResourceLoader.exists("res://world/tueren.gd"):
		var tueren: Node = (load("res://world/tueren.gd") as GDScript).new()
		tueren.set("level", self)
		add_child(tueren)
	if ResourceLoader.exists("res://world/stoffe.gd"):
		var stoffe: Node = (load("res://world/stoffe.gd") as GDScript).new()
		stoffe.set("level", self)
		add_child(stoffe)
	if ResourceLoader.exists("res://world/werft_lampen.gd"):
		var lampen: Node = (load("res://world/werft_lampen.gd") as GDScript).new()
		lampen.set("level", self)
		add_child(lampen)
	var w := RandomNumberGenerator.new()
	w.seed = hash(ort)
	var namen: Array = rooms.keys().filter(func(r: String) -> bool: return not r.begins_with("tuer") and not r.begins_with("zw") and (rooms[r] as AABB).get_shortest_axis_size() > 2.0)
	for q: Array in HANDGERAETE.get(ort, []):
		if namen.is_empty() or not has_mesh(q[0]):
			continue
		var b: AABB = (rooms[namen[w.randi() % namen.size()]] as AABB).grow(-0.7)
		var l := Loot.make(q[0], q[1], q[2], q[3], q[4])
		l.position = b.position + b.size * Vector3(w.randf(), w.randf_range(0.2, 0.8), w.randf())
		l.set_meta("ramsch", true)
		add_child(l)
	return h


## Liegt dieser Weltpunkt im Material des Teils? Zwei Strahlen muessen ungerade oft durch seine Oberflaeche gehen.
static func steckt_in(mi: MeshInstance3D, at: Vector3) -> bool:
	var p := mi.global_transform.affine_inverse() * at
	if mi.mesh == null or not mi.mesh.get_aabb().has_point(p):
		return false
	var f := mi.mesh.get_faces()
	for d: Vector3 in [Vector3(31, 83, 46), Vector3(-71, 29, -64)]:
		var zahl := 0
		for t in range(0, f.size(), 3):
			if Geometry3D.segment_intersects_triangle(p, p + d, f[t], f[t + 1], f[t + 2]) != null:
				zahl += 1
		if zahl % 2 == 0:
			return false
	return true


## Kleinkram wird gewuerfelt und landet manchmal mitten in einem Moebel oder Geraet. Er rueckt zur naechsten freien Seite,
## solange er dabei im Raum bleibt. Nach cutter.setup() rufen, dann sind alle festen Teile bekannt.
func lose_frei() -> void:
	for l in Loot.all:
		if not l.has_meta("ramsch"):
			continue
		var raum := AABB()
		for r: String in rooms:
			if (rooms[r] as AABB).has_point(l.position):
				raum = (rooms[r] as AABB).grow(-0.15)
				break
		if raum.size == Vector3.ZERO:
			continue
		var luft := l.size * 0.55 + 0.02
		for runde in 5:
			var weg := Vector3.ZERO
			for s in cutter.fixed:
				if s.box.get_longest_axis_size() > 4.5 or not s.box.grow(luft * 0.4).has_point(l.position):
					continue
				var best := INF
				for ax in 3:
					for z: float in [-1.0, 1.0]:
						var ziel := l.position
						ziel[ax] = (s.box.end[ax] + luft) if z > 0.0 else (s.box.position[ax] - luft)
						var d := absf(ziel[ax] - l.position[ax])
						if d < best and raum.has_point(ziel):
							best = d
							weg = ziel - l.position
				if weg != Vector3.ZERO:
					break
			if weg == Vector3.ZERO:
				break
			l.position += weg


## Teil aus einem Baukasten-Netz, Mitte bei at. raum: "zw" oder "#haut"
func teil(k: MeshKit, at: Vector3, was: String, raum: String, form: Shape3D = null, mat: Material = null, lage := Transform3D.IDENTITY) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = Player.LAYER_WORLD
	b.collision_mask = 0
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = mat if mat else Look.variant(0.3, 0.5, 0.6)
	var c := CollisionShape3D.new()
	c.shape = form if form else Slicer.exact(k.flaechen())
	if _roh_sammeln:
		_roh[m.mesh] = k.felder()
	_sparen(m, raum)
	b.add_child(c)
	b.add_child(m)
	b.transform = lage * Transform3D(Basis.IDENTITY, at)
	b.set_meta("was", was)
	b.set_meta("raum", raum)
	add_child(b)
	return b


## Im Zwischenraum einer geschlossenen Sektion wirft nur die Huelle Schatten, und aus der Ferne sieht man nichts davon.
static func _sparen(m: MeshInstance3D, raum: String) -> void:
	if raum.begins_with("zw_"):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 30.0


## Fertiges Modell als fester Koerper mit genauer Form. Gestauchtes wird ins Netz eingerechnet, damit der Schnitt stimmt.
var _netze := {}


func stueck(id: String, xf: Transform3D, scl := Vector3.ONE, raum := "", was := "", solid := true, mat: Material = null) -> Node3D:
	if not has_mesh(id):
		push_warning("Modell fehlt: " + id)
		return Node3D.new()
	var key := "%s %s" % [id, scl.snapped(Vector3.ONE * 0.001)]
	if not _netze.has(key):
		var m0: ArrayMesh = load("res://assets/meshes/%s.res" % id)
		if not scl.is_equal_approx(Vector3.ONE):
			var a := m0.surface_get_arrays(0)
			a[Mesh.ARRAY_VERTEX] = Transform3D(Basis.from_scale(scl), Vector3.ZERO) * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			m0 = ArrayMesh.new()
			m0.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_netze[key] = [m0, Slicer.exact(m0.get_faces())]
	var n: Node3D = StaticBody3D.new() if solid else Node3D.new()
	if solid:
		(n as StaticBody3D).collision_layer = Player.LAYER_WORLD
		(n as StaticBody3D).collision_mask = 0
		var c := CollisionShape3D.new()
		c.shape = _netze[key][1]
		n.add_child(c)
	var m := MeshInstance3D.new()
	m.mesh = _netze[key][0]
	m.material_override = mat if mat else Look.stoff(id, 0.9 if m.mesh.get_aabb().get_longest_axis_size() < 3.0 else 0.4)
	_sparen(m, raum)
	n.add_child(m)
	n.transform = xf
	n.set_meta("was", was if was != "" else id)
	if was == "raumhalter" and raum.begins_with("zw_"): # viele Dreiecke, und man sieht sie nur von nahem
		m.visibility_range_end = 16.0
	if raum != "":
		n.set_meta("raum", raum)
	add_child(n)
	return n


# --- Buendel -------------------------------------------------------------------------------------------
# Hunderte einzeln schneidbarer Platten und Traeger waeren einzeln gezeichnet zu teuer. Deshalb zeichnet ein gemeinsames
# Netz sie zusammen. Wird ein Teil zerschnitten oder geloest, verschwindet es aus dem Buendel und seine Stuecke zeichnen sich selbst.

var _roh_sammeln := false     ## waehrend des Aufbaus: Netze fuer buendeln() aufheben, Zuruecklesen von der Grafikkarte ist teuer
var _roh := {}                ## Netz -> seine Felder
var _buendel := {}            ## Knoten-Id -> [Buendel, erster Punkt, Anzahl]


func buendeln(teile: Array, raum: String, schatten: bool) -> void:
	var nach_stoff := {}
	for n: Node3D in teile:
		var mi := n.get_child(n.get_child_count() - 1) as MeshInstance3D
		if mi == null or mi.material_override == null or mi.mesh.get_surface_count() != 1:
			continue
		if not nach_stoff.has(mi.material_override):
			nach_stoff[mi.material_override] = []
		nach_stoff[mi.material_override].push_back([n, mi])
	for stoff: Material in nach_stoff:
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var c := PackedColorArray()
		var u := PackedVector2Array()
		var u2 := PackedVector2Array()
		var ix := PackedInt32Array()
		var m := MeshInstance3D.new()
		var b := {"netz": m, "arrays": [], "neu": false}
		for q: Array in nach_stoff[stoff]:
			var n: Node3D = q[0]
			var mi: MeshInstance3D = q[1]
			if not _roh.has(mi.mesh):
				_roh[mi.mesh] = mi.mesh.surface_get_arrays(0)
			var a: Array = _roh[mi.mesh]
			var xf := n.transform * mi.transform
			var o := v.size()
			_buendel[n.get_instance_id()] = [b, o, (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()]
			v.append_array(xf * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array))
			nn.append_array(Transform3D(xf.basis, Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array))
			c.append_array(a[Mesh.ARRAY_COLOR])
			u.append_array(a[Mesh.ARRAY_TEX_UV])
			u2.append_array(a[Mesh.ARRAY_TEX_UV2])
			var dazu: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var at := ix.size()
			ix.resize(at + dazu.size())
			for i in dazu.size():
				ix[at + i] = dazu[i] + o
			mi.visible = false
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_TEX_UV] = u
		arr[Mesh.ARRAY_TEX_UV2] = u2
		arr[Mesh.ARRAY_INDEX] = ix
		b.arrays = arr
		m.mesh = ArrayMesh.new()
		(m.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.material_override = stoff
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if schatten else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.set_meta("raum", raum)
		m.set_meta("buendel", true)
		add_child(m)
	if not _roh_sammeln:
		_roh.clear()


## Dieses Teil wird gerade zerschnitten oder geloest.
func aus_buendel(n: Node3D) -> void:
	for r in rumpfe:
		r.ohne(n)
	var q: Variant = _buendel.get(n.get_instance_id())
	if q == null:
		return
	_buendel.erase(n.get_instance_id())
	var b: Dictionary = q[0]
	var v: PackedVector3Array = b.arrays[Mesh.ARRAY_VERTEX]
	var ort := v[q[1]]
	for i in range(q[1], q[1] + q[2]): # auf einen Punkt zusammenfallen lassen
		v[i] = ort
	b.arrays[Mesh.ARRAY_VERTEX] = v
	if not b.neu:
		b.neu = true
		_buendel_neu.call_deferred(b)


func _buendel_neu(b: Dictionary) -> void:
	b.neu = false
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays)
	(b.netz as MeshInstance3D).mesh = m


# --- Leitungen und Geraete -----------------------------------------------------------------------------

func _lage(q: Array) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(q[4], q[5], q[6]) * PI / 180.0), plan.p(q[1], q[2], q[3]))


## Ein Rohrstueck. flick: Schlauch oder Draht ueber einer Bruchstelle.
func leitung(a: Vector3, b: Vector3, r: float, medium: String, flick := false, raum := "zw") -> Node3D:
	var c := (a + b) * 0.5
	var k: MeshKit
	if flick:
		k = MeshKit.new()
		var h := Vector3(0, minf(0.18, a.distance_to(b) * 0.08), 0)
		k.mat((Bauplan.MEDIEN[medium][1] as Color).lightened(0.12), 0.0, 0.8).tube(MeshKit.smooth_points(PackedVector3Array([a - c, a.lerp(b, 0.3) - c - h, a.lerp(b, 0.7) - c - h, b - c]), 5), r, 10)
		k.mat(Color("8a9196"), 0.7, 0.4)
		for q: Vector3 in [a, b]:
			k.push_dir(q - c, b - a).cyl(r * 1.7, 0.12, 14).pop()
	else:
		k = Bauplan.rohr(a, b, r, medium, c)
	var f := BoxShape3D.new()
	f.size = Vector3(r * 1.8, r * 1.8, a.distance_to(b))
	var n := teil(k, c, "leitung_" + medium, raum, f, Look.variant(0.9))
	if absf((b - a).normalized().z) < 0.99: # Quader an der Leitung ausrichten
		(n.get_child(0) as CollisionShape3D).basis = Basis.looking_at((b - a).normalized(), Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
	n.set_meta("fest", true)
	if sight:
		sight.add(n, raum)
		cutter._register(n, n.get_child(n.get_child_count() - 1))
	return n


## Mehrere Leitungen vom selben Anschluss laufen oft erst ein Stueck gemeinsam, etwa vom Tank zu drei Triebwerken. Das
## gemeinsame Stueck wird ein Rohr mit Abzweigen. Sonst laegen dort mehrere Rohre ineinander, jedes mit eigenem Leck.
static func staemme(leitungen: Array) -> Array:
	var out := []
	var gruppen := {}
	for q: Array in leitungen:
		var key := "%s|%s" % [q[0], q[1]]
		if not gruppen.has(key):
			gruppen[key] = []
		gruppen[key].push_back([q, 0])
	for key: String in gruppen:
		_abzweigen(gruppen[key], (gruppen[key][0][0] as Array)[1], out)
	return out


## Leitungen [q, ab Punkt], die alle hier beginnen, nach ihrem naechsten Punkt aufteilen.
static func _abzweigen(hier: Array, von: String, out: Array) -> void:
	var nach := {}
	for l: Array in hier:
		var weg: Array = l[0][4]
		if l[1] + 1 >= weg.size():
			continue
		var p := str(Vector3(weg[l[1] + 1][0], weg[l[1] + 1][1], weg[l[1] + 1][2]).snapped(Vector3.ONE * 0.001))
		if not nach.has(p):
			nach[p] = []
		nach[p].push_back(l)
	for p: String in nach:
		var zweig: Array = nach[p]
		var q: Array = zweig[0][0]
		var i: int = zweig[0][1]
		if zweig.size() == 1:
			out.push_back([q[0], von, q[2], q[3], (q[4] as Array).slice(i)])
			continue
		var name := "%s/%d" % [von, out.size()]
		for l: Array in zweig: # endet eine davon genau hier, heisst der Knoten wie ihr Anschluss
			if l[1] + 2 == (l[0][4] as Array).size():
				name = l[0][2]
		out.push_back([q[0], von, name, q[3], (q[4] as Array).slice(i, i + 2)])
		_abzweigen(zweig.map(func(l: Array) -> Array: return [l[0], l[1] + 1]), name, out)


func _leitungen() -> void:
	var weg: Array = rohre.get("weg", []) # Strangstuecke, die niemand braucht
	for q: Array in staemme(plan.d.leitungen.filter(func(q: Array) -> bool: return not weg.has([q[0], q[1], q[2]]))):
		var s := netz.strang(q[0], q[1], q[2], q[3])
		for w: Array in plan.stuecke(q[4]):
			var raum := zwischenraum((w[0] + w[1]) * 0.5)
			s.wege.push_back(w)
			s.raeume.push_back(raum)
			s.teile.push_back(leitung(w[0], w[1], q[3], q[0], false, raum))
	var raeume := {}
	for q: Dictionary in rohre.get("abzweige", []):
		raeume[q.zu] = q.raum
	for q: Array in staemme(rohre.get("abzweige", []).map(func(z: Dictionary) -> Array: return [z.m, z.von, z.zu, z.r, z.weg])):
		var s := netz.strang(q[0], q[1], q[2], q[3])
		var wege := plan.stuecke(q[4])
		for k in wege.size(): # das letzte Stueck liegt schon im Raum des Geraets
			var raum: String = raeume[q[2]] if k == wege.size() - 1 and raeume.get(q[2], "") != "" else zwischenraum((wege[k][0] + wege[k][1]) * 0.5)
			s.wege.push_back(wege[k])
			s.raeume.push_back(raum)
			s.teile.push_back(leitung(wege[k][0], wege[k][1], q[3], q[0], false, raum))
	for q: Array in rohre.get("durch", []):
		stueck("wr_durchfuehrung", Transform3D([Basis(Vector3.UP, PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5), Basis.IDENTITY][int(q[3])], plan.v(q)), Vector3.ONE, "zw")


## In welchem Zwischenraum liegt dieser Punkt? "" = draussen
func zwischenraum(at: Vector3) -> String:
	if rumpfe.size() == 1:
		return rumpfe[0].zw
	for c in cells: # manche Leitung geht bis ans Geraet in den Raum hinein
		if not c.frei and c.box.has_point(at):
			return c.name
	for r in rumpfe:
		if r.drin(at):
			return r.zw
	return ""


# --- Netz -----------------------------------------------------------------------------------------

## Woran die Triebwerke haengen.
func _heck() -> Node3D:
	return rumpfe[0].spanten[rumpfe[0].plan.spanten[0]][0]


func _netz() -> void:
	for q: Dictionary in plan.d.geraete:
		var g := netz.geraet(q.n, q.t)
		for key: String in ["gibt", "braucht", "leitet"]:
			g.set(key, (q.get(key, {}) as Dictionary).duplicate())
		for z: Dictionary in rohre.get("abzweige", []): # haengt am Ende seines eigenen Rohrs, nicht mehr unsichtbar am Hauptstrang
			if z.geraet == g.name:
				(g.get(z.art) as Dictionary)[z.m] = z.zu
		g.mit = q.get("mit", [])
		g.steuert = q.get("steuert", [])
		g.pult = q.get("pult", "")
		g.geduld = q.get("geduld", 0.0)
		g.an = not q.get("aus", false)
		g.licht = q.get("licht", [])
		if q.has("teil"):
			var innen: bool = String(q.n) == "kurs" or q.has("raum") and not String(q.raum).begins_with("zw")
			g.node = stueck(q.teil[0], _lage(q.teil), Vector3.ONE, q.get("raum", "bruecke" if innen else ("#haut" if String(q.n).begins_with("triebwerk") else "zw")), "", true, Look.variant(0.9).duplicate() if q.has("pult") else null)
			sight.add(g.node, g.node.get_meta("raum"))
			cutter._register(g.node, g.node.get_child(g.node.get_child_count() - 1))
			if not innen:
				trag.tie(g.node, _heck() if String(q.n).begins_with("triebwerk") else null, g.node.position)
		elif q.has("ding"):
			g.node = dinge.get("%s|%s" % [q.ding[0], q.ding[1]])
			if g.node == null:
				push_warning("Geraet ohne Modell: %s" % str(q.ding))
		elif q.has("steht"):
			g.node = dinge.get("technik|" + String(q.steht))
		elif q.has("ist"):
			g.node = dinge.get("modul|" + String(q.ist))
		g.koerper = g.node != null
		if q.has("faecher") and g.node:
			for k in (q.faecher.p as Array).size():
				var e: Array = q.faecher.p[k]
				var f := Steckfach.new()
				f.level = self as Node as Level
				f.id = q.faecher.id
				f.transform = g.node.transform * Transform3D(Basis.IDENTITY, Vector3(e[0], e[1], e[2]))
				add_child(f)
				g.faecher.push_back(f)
				if k < int(q.faecher.voll):
					var l := Loot.make(f.id, "Asterion Batteriekern B-1" if f.id == "batteriekern" else "Vektra Navigationscomputer NC-1", 14 if f.id == "batteriekern" else 9, 90 if f.id == "batteriekern" else 380, "Rastet im Fach ein.")
					l.is_module = true
					l.transform = f.transform
					f.setzen(l, true)
					add_child(l)
		if g.licht.size():
			g.folgt = _licht_folgt.bind(g)
		elif String(q.n).begins_with("triebwerk"):
			g.folgt = _schub_folgt.bind(g)
		elif g.titel == "Reaktor" and g.node and q.has("ding"):
			var o := OmniLight3D.new()
			o.position = g.node.position + Vector3(-1.2, 0, 0) * (g.node.get_child(g.node.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb().size.x * 0.6
			o.light_color = Color(0.5, 0.95, 0.95)
			o.omni_range = 9.0
			o.set_meta("raum", q.ding[1])
			add_child(o)
			sight.add(o, q.ding[1])
			g.folgt = func(an: bool) -> void:
				o.light_energy = 3.2 if an else 0.0
				_pult_folgt(an, g)
		elif String(q.n) == "tor":
			call("_tor_bauen", g)
		elif q.has("arm"):
			call("_kran_bauen", g, q)
		if g.pult != "":
			pulte.push_back({"node": g.node, "geraet": g})
			if g.pult != "ventil":
				g.folgt = _pult_folgt.bind(g)
	_lampenkabel()
	netz.bereit = true
	netz.rechnen()


## Zu diesem Verteiler gehoeren die Lampen seiner Raeume.
func _licht_folgt(an: bool, g: Netz.Geraet) -> void:
	for r: String in g.licht:
		for q: Array in _lampen.get(r, []):
			if not is_instance_valid(q[0]):
				continue
			var o: OmniLight3D = q[0]
			var hell: bool = an and not q[2]
			o.set_meta("an", hell)
			o.light_energy = float(o.get_meta("e")) if hell else 0.0
			if q[1] == null:
				continue
			(q[1] as ShaderMaterial).set_shader_parameter("glow_boost", 3.0 if hell else 0.0)
			(q[1] as ShaderMaterial).set_shader_parameter("tint", Vector3.ONE * (1.0 if hell else 0.45))


## In jedem Raum haengen die Lampen in Reihe an einem Kabel, das am Verteiler beginnt.
func _lampenkabel() -> void:
	for g: Netz.Geraet in netz.geraete.values():
		for r: String in g.licht:
			var kasten: Node3D = dinge.get("f_verteiler|" + r)
			if rumpfe.size() > 1: # im Wrack liegen die Kabel schon
				continue
			var rest: Array = (_lampen.get(r, []) as Array).duplicate()
			if kasten == null or rest.is_empty():
				continue
			var decke := (rooms[r] as AABB).end.y - 0.07
			var weg := PackedVector3Array([kasten.position + Vector3(0, 0.62, 0), Vector3(kasten.position.x, decke, kasten.position.z)])
			var folge := []
			while rest.size():
				var hier := weg[weg.size() - 1]
				rest.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Node3D).position.distance_squared_to(hier) < (b[0] as Node3D).position.distance_squared_to(hier))
				var q: Array = rest.pop_front()
				folge.push_back(q)
				weg.push_back(Vector3((q[0] as Node3D).position.x, decke, (q[0] as Node3D).position.z + 0.24))
			var c := Cable.strung(weg, 1.05, Vector3.DOWN, 0.022)
			c.was_cut.connect(_kabel_ab.bind(g, weg, folge))
			add_child(c)
			sight.add(c, r)


func _kabel_ab(where: Vector3, g: Netz.Geraet, weg: PackedVector3Array, folge: Array) -> void:
	cable_cut.emit(where)
	var bd := INF
	var bk := 0
	for k in weg.size() - 1:
		var e := Geometry3D.get_closest_point_to_segment(where, weg[k], weg[k + 1]).distance_to(where)
		if e < bd:
			bd = e
			bk = k
	for k in folge.size():
		if k + 2 > bk:
			folge[k][2] = true
	_licht_folgt(g.laeuft, g)


func _pult_folgt(an: bool, g: Netz.Geraet) -> void:
	if Netz.heil(g.node):
		var m := (g.node.get_child(g.node.get_child_count() - 1) as MeshInstance3D).material_override as ShaderMaterial
		if m:
			m.set_shader_parameter("glow_boost", 3.0 if an else 0.0)


var _schub := {}


func _schub_folgt(an: bool, g: Netz.Geraet) -> void:
	if _schub.has(g.name):
		for x: Node in _schub[g.name]:
			if is_instance_valid(x):
				if x is Strahl:
					x.abschalten()
				else:
					x.queue_free()
		_schub.erase(g.name)
	if not an or not Netz.heil(g.node):
		return
	var gr := (g.node.get_child(g.node.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb().size
	var f0 := gr.x / 3.4
	var at := g.node.global_position + Vector3(0, 0, gr.z * 0.46)
	var flamme := Strahl.neu(Strahl.Art.HAUPT, f0)
	flamme.transform = Transform3D(Basis(Vector3.UP, PI), at)
	flamme.ziel = 1.0
	add_child(flamme)
	var o := OmniLight3D.new()
	o.position = at + Vector3(0, 0, 3)
	o.light_color = Color("8fd8ff")
	o.light_energy = 6.0
	o.omni_range = 14.0
	add_child(o)
	var f := Forces.make(Forces.Kind.JET, Transform3D(Basis(Vector3.UP, PI), at + Vector3(0, 0, 7.0 * f0)), Vector3(1.7 * f0, 1.7 * f0, 8.0 * f0), 26.0)
	add_child(f)
	_schub[g.name] = [flamme, o, f]

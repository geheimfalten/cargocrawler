class_name Level
extends Baukasten
## Wrack der "Anselm Frey": Hangar, Gaenge, Lager, Crewdeck, Reaktorraum und zwei Wartungsschaechte in sechs Sektionen
## mit eigenem Gerippe, dazu der aufgerissene Bug und das Truemmerfeld. Der Bauplan steht in data/schiffe/wrack.json (tools/plan_wrack.py).

const SUN := Vector3(-0.80, 0.36, 0.42)
const NET := AABB(Vector3(2.6, -3.2, 3.6), Vector3(3.8, 3.4, 3.8))   ## Bergenetz im Hangar

var _items: Array = []
var _spin: Array = []
var _tick := 0
var _frame := 0
var ship_box := AABB(Vector3(-9.6, -5.4, -48), Vector3(36.8, 24.6, 74))
var build_ms := 0
var open_doors := false       ## Testlaeufe ohne Rosttuer
var base: Hideout
var ships: Array[Ship] = []
var player: Player
var reactor_field: Forces
var reactor_light: OmniLight3D
var _sun: DirectionalLight3D
var _outer := false

func _cell(n: String, a: Vector3, b: Vector3, style: String, open := Vector3.ZERO) -> void:
	var c := Builder.Cell.new(n, a, b, style, open)
	cells.push_back(c)
	rooms[n] = c.box


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	rng.seed = 73
	seed(73)
	_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	plan = Bauplan.lade("wrack")
	trag = Tragwerk.new()
	trag.level = self
	netz = Stellwerk.new()
	netz.level = self
	add_child(netz)
	var nach := Nachruestung.fuer(self, "wrack") # Einstellungen, Vorraete und Ausfuehrungen
	nach.vorher()
	_sektionen()
	_cells()
	base = Hideout.new()
	base.cells(self)
	var innen: Array[Builder.Cell] = []
	for c in cells:
		if not c.frei:
			innen.push_back(c)
	var none: Array[Builder.Cell] = []
	for c in innen:
		add_child(Builder.build(c, Builder.faces(innen, c, none), -1.0, rng, walls, _ribs(c.name)))
	_kaesten_wrack(innen)
	_hull()
	base.hull(self)
	_frames()
	_furnish()
	_cables()
	_fields()
	_modules()
	_plan_module()
	_leitungen()
	_junk()
	_lights()
	_space()
	base.fill(self)
	_rust_door()
	_ships()
	_wire_lamps()
	_shadow_walls()
	nach.moebel()
	_zusammenfassen()
	sight = Sight.new()
	add_child(sight)
	sight.setup(self)
	sight.sun = _sun
	_durchblicke()
	for r: String in sight.things: # Moebel werfen nur dort Schatten, wo die Sonne hinkommt
		if rooms.has(r) and not r in ["hangar", "tor", "reaktor", "leck"] and not r.begins_with("b_") and not r.begins_with("zw"):
			for n: Node in sight.things[r]:
				if n.get_meta("was", "") == "wr_lukendeckel": # haelt die Sonne draussen
					continue
				for m in n.get_children() + [n]:
					if m is MeshInstance3D:
						m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cutter = Cutter.new()
	cutter.level = self
	add_child(cutter)
	cutter.setup()
	lose_frei()
	_netz()
	_folgen()
	nach.nachher()
	for s in ships:
		s.enlist()
	build_ms = Time.get_ticks_msec() - t0


func _cells() -> void:
	_cell("hangar", Vector3(-7, -3.5, -8), Vector3(7, 3.5, 8), "hangar")
	_cell("tor", Vector3(-9.2, -2.5, -4.5), Vector3(-7, 2.7, 4.5), "tuer", Vector3.LEFT)
	_cell("tuer1", Vector3(-0.8, -1, -8.4), Vector3(0.8, 1, -8), "tuer")
	_cell("gang_a", Vector3(-1.2, -1.2, -24.4), Vector3(1.2, 1.2, -8.4), "gang")
	_cell("tuer_l", Vector3(-1.6, -1, -17.8), Vector3(-1.2, 1, -16.2), "tuer")
	_cell("lager", Vector3(-7.6, -1.5, -20.5), Vector3(-1.6, 1.5, -13.5), "lager")
	_cell("tuer2", Vector3(-0.8, -1, -24.8), Vector3(0.8, 1, -24.4), "tuer")
	_cell("knoten", Vector3(-2.2, -2, -29.2), Vector3(2.2, 2, -24.8), "gang")
	_cell("tuer3", Vector3(2.2, -1, -27.8), Vector3(2.6, 1, -26.2), "tuer")
	_cell("gang_b", Vector3(2.6, -1.2, -28.2), Vector3(15, 1.2, -25.8), "gang")
	_cell("tuer4", Vector3(15, -1, -27.8), Vector3(15.4, 1, -26.2), "tuer")
	_cell("crew", Vector3(15.4, -1.6, -33), Vector3(25.4, 1.6, -21), "crew")
	_cell("tuer5", Vector3(-0.8, 2, -27.8), Vector3(0.8, 2.4, -26.2), "tuer")
	_cell("steig", Vector3(-1.2, 2.4, -28.2), Vector3(1.2, 7.6, -25.8), "gang")
	_cell("tuer6", Vector3(-0.8, 7.6, -27.8), Vector3(0.8, 8, -26.2), "tuer")
	_cell("reaktor", Vector3(-6, 8, -33), Vector3(6, 17, -21), "reaktor")
	# Wartungsschacht 1: Crewdeck -> Reaktorraum
	_cell("luke1", Vector3(21.525, 1.6, -31.475), Vector3(22.475, 1.9, -30.525), "tuer")
	_cell("s1a", Vector3(21.45, 1.9, -31.55), Vector3(22.55, 6, -30.45), "schacht")
	_cell("s1b", Vector3(14.9, 4.9, -31.55), Vector3(21.45, 6, -30.45), "schacht")
	_cell("s1c", Vector3(14.9, 6, -31.55), Vector3(16, 12, -30.45), "schacht")
	_cell("s1d", Vector3(6.3, 10.9, -31.55), Vector3(14.9, 12, -30.45), "schacht")
	_cell("luke2", Vector3(6, 10.975, -31.475), Vector3(6.3, 11.925, -30.525), "tuer")
	# Wartungsschacht 2: Hangardecke -> Reaktorraum
	_cell("luke3", Vector3(3.525, 3.5, -5.475), Vector3(4.475, 3.8, -4.525), "tuer")
	_cell("s2a", Vector3(3.45, 3.8, -5.55), Vector3(4.55, 11.5, -4.45), "schacht")
	_cell("s2b", Vector3(3.45, 10.4, -13.5), Vector3(4.55, 11.5, -5.55), "schacht")
	_cell("s2c", Vector3(-2.55, 10.4, -13.5), Vector3(3.45, 11.5, -12.4), "schacht")
	_cell("s2d", Vector3(-2.55, 10.4, -20.7), Vector3(-1.45, 11.5, -13.5), "schacht")
	_cell("luke4", Vector3(-2.475, 10.475, -21), Vector3(-1.525, 11.425, -20.7), "tuer")
	# Riss in der Reaktordecke: zweiter Ausgang ins All
	_cell("leck", Vector3(1.6, 17, -31.5), Vector3(4.2, 19.4, -29.3), "tuer", Vector3.UP)
	# Wartungsluken in den Zwischenraum, danach die Zwischenraeume selbst
	for q: Array in plan.d.luken:
		_cell(q[0], Vector3(q[1], q[2], q[3]), Vector3(q[4], q[5], q[6]), "tuer", {"oben": Vector3.UP, "unten": Vector3.DOWN, "backbord": Vector3.LEFT, "steuerbord": Vector3.RIGHT, "bug": Vector3.FORWARD, "heck": Vector3.BACK}[q[7]])
	for q: Array in plan.d.durchstiege:
		_cell(q[0], Vector3(q[1], q[2], q[3]), Vector3(q[4], q[5], q[6]), "zw")
		cells[-1].frei = true
	for r in rumpfe:
		if r.zw == "":
			continue
		var f: Array = r.plan.d.form
		var b := AABB(r.ort(r.plan.p(0, 0, f[0][0])), Vector3.ZERO)
		for q: Array in f:
			for x: float in [-1.0, 1.0]:
				for y: float in [-1.0, 1.0]:
					b = b.expand(r.ort(r.plan.p(x * float(q[1]), float(q[4]) + y * float(q[2]), q[0])))
		_cell(r.zw, b.position, b.end, "zw")
		cells[-1].frei = true
		cells[-1].rumpf = r


# --- Sektionen -------------------------------------------------------------------------------------------

func _sektionen() -> void:
	for d: Dictionary in plan.d.sektionen:
		var r := Rumpf.new()
		r.level = self
		r.name = d.name
		r.zw = d.zw
		r.plan = Bauplan.aus(d)
		r.lage = Transform3D(Basis.from_euler(Vector3(d.lage[3], d.lage[4], d.lage[5]) * PI / 180.0), Vector3(d.lage[0], d.lage[1], d.lage[2]))
		rumpfe.push_back(r)


var _deckel := {}             ## Luke -> Deckel, der sie noch verschliesst


## Wartungsluken mit ihrer Mitte, fuer die Pruefung.
func luken_orte() -> Array:
	return plan.d.luken.map(func(q: Array) -> Array: return [q[0], (Vector3(q[1], q[2], q[3]) + Vector3(q[4], q[5], q[6])) * 0.5])


func _naher_zwischenraum(at: Vector3) -> String:
	for r in rumpfe:
		if r.drin(at):
			return r.zw
	return "" if rumpfe.is_empty() else rumpfe[0].zw


func _sektion(n: String) -> Rumpf:
	for r in rumpfe:
		if r.name == n:
			return r
	return null


## Aussenwaende der Raeume. Sie stehen im Zwischenraum ihrer Sektion oder, bei den Schaechten, frei im All.
func _kaesten_wrack(innen: Array[Builder.Cell]) -> void:
	var aussen: Array[Builder.Cell] = []
	for q: Array in plan.d.kaesten:
		aussen.push_back(Builder.Cell.new("kasten_%d" % aussen.size(), Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), "kasten"))
	for k in aussen.size():
		var n0 := walls.size()
		var h := Builder.build(aussen[k], Builder.faces(aussen, aussen[k], innen), 1.0, rng, walls)
		var r := _sektion(plan.d.kaesten[k][6])
		if r:
			h.set_meta("raum", r.zw)
			for i in range(n0, walls.size()):
				walls[i].raum = r.zw
		else:
			h.set_meta("draussen", true)
		add_child(h)


func _hull() -> void:
	for r in rumpfe:
		r.bauen()
	for q: Array in plan.d.kupplungen: # Ringe zwischen den Sektionen
		var n := stueck("wr_kupplung", Transform3D([Basis.IDENTITY, Basis(Vector3.UP, PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5)][int(q[3])], Vector3(q[0], q[1], q[2])))
		n.set_meta("raum", "")
		(n.get_child(n.get_child_count() - 1) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for a in 4:
			trag.tie(n, null, n.transform * (Vector3(cos(TAU * a / 4), sin(TAU * a / 4), 0) * 1.6))
	var bug := _sektion("bug") # der Bug hat keinen Raum, er haengt an seiner Kupplung
	for t in 4:
		trag.tie(bug.spanten[bug.plan.spanten[0]][t], null, bug.ort(bug.plan.p(1.5 if t < 2 else -1.5, 1.5 if t % 3 == 0 else -1.5, bug.plan.spanten[0])))
	for q: Array in plan.d.technik:
		var xf := Transform3D(Basis.from_euler(Vector3(q[4], q[5], q[6]) * PI / 180.0), Vector3(q[1], q[2], q[3]))
		var n := stueck(q[0], xf, Vector3.ONE, q[7])
		if q.size() > 9 and q[9] != "":
			dinge["technik|" + String(q[9])] = n
		var r := _sektion(q[8])
		if r == null:
			continue
		if q[7] == "":
			n.set_meta("raum", "")
		if q[0] == "f_triebwerk" or q[0] == "f_schubgeruest" or r.zw == "": # haengt am Gerippe, nicht an einem Raum
			var b := (n.get_child(n.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb()
			for e in 8:
				var at := xf * b.get_endpoint(e)
				trag.tie(n, r.naechster(r.lage.affine_inverse() * at), at)
		else:
			trag.tie(n, null, xf.origin)
	for q: Array in plan.d.luken: # Deckel im Rahmen der Wartungsluken
		if q.size() < 9 or not has_mesh("wr_lukendeckel"):
			continue
		var b := AABB(Vector3(q[1], q[2], q[3]), Vector3(q[4] - q[1], q[5] - q[2], q[6] - q[3]))
		var ax := b.get_shortest_axis_index()
		var mitte := b.get_center()
		mitte[ax] += 0.06 if q[7] in ["unten", "backbord", "bug"] else -0.06 # der Quader reicht aussen etwas weiter
		var xf := Transform3D([Basis(Vector3.UP, PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5), Basis.IDENTITY][ax], mitte)
		if q[7] in ["heck", "steuerbord", "unten"]: # die Aussenseite zeigt in den Raum
			pass
		else:
			xf.basis = xf.basis * Basis(Vector3.UP, PI)
		_deckel[q[0]] = stueck("wr_lukendeckel", xf, Vector3.ONE, q[8])
	for q: Array in plan.d.durchfuehrungen: # wo eine Leitung durch eine Wand geht
		if has_mesh("wr_durchfuehrung"):
			var at := Vector3(q[0], q[1], q[2])
			stueck("wr_durchfuehrung", Transform3D([Basis(Vector3.UP, PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5), Basis.IDENTITY][int(q[3])], at), Vector3.ONE, _naher_zwischenraum(at)).get_child(-1).visibility_range_end = 12.0
	for q: Array in plan.d.fachwerk:
		_fachwerk(AABB(Vector3(q[0], q[1], q[2]), Vector3(q[3] - q[0], q[4] - q[1], q[5] - q[2])), q[6])
	_abriss(bug)
	_outer = true
	_dress()
	var dach := _sektion("hangar")
	for k in 9:
		dach.an_huelle(_static("frachtcontainer", Vector3(-1.5 + (k % 3) * 2.6, 6.02, 0.5 + (k / 3) * 2.9), Vector3(0, 90 if k % 2 else 0, 0), 1.0, true))
	_static("j_antenne", Vector3(3.6, 21.2, -23.4), Vector3.ZERO, 14.0)
	_static("j_antenne", Vector3(-3.4, 20.4, -31), Vector3(0, 40, 0), 9.0)
	_outer = false
	for q: Array in plan.d.treibgut:
		var l := Loot.make(q[0], q[1], q[2], int(q[3]), "Abgerissen, treibt neben dem Wrack.")
		l.is_module = true
		l.position = Vector3(q[4][0], q[4][1], -float(q[4][2]))
		l.rotation_degrees = Vector3(q[5][0], q[5][1], q[5][2])
		l.angular_velocity = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.02
		add_child(l)


## Offener Gittertraeger um einen Schacht, der frei zwischen zwei Sektionen laeuft.
func _fachwerk(b: AABB, ax: int) -> void:
	var u := (ax + 1) % 3
	var v := (ax + 2) % 3
	var n := maxi(1, roundi(b.size[ax] / 2.3))
	var rahmen: Array[Node3D] = []
	var ecke := func(t: float, x: float, y: float, d: float) -> Vector3:
		var p := b.get_center()
		p[ax] = b.position[ax] + b.size[ax] * t
		p[u] += x * (b.size[u] * 0.5 + d)
		p[v] += y * (b.size[v] * 0.5 + d)
		return p
	var stahl := Look.variant(0.3, 0.7, 0.9)
	for k in n: # Schellen um den Schacht
		var t := (k + 0.5) / n
		var c: Vector3 = ecke.call(t, 0.0, 0.0, 0.0)
		var kit := MeshKit.new()
		for e: Array in [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]:
			kit.add_kit(Bauplan.traeger(ecke.call(t, e[0], e[1], 0.08), ecke.call(t, e[2], e[3], 0.08), 0.18, 0.14, c, Bauplan.STAHL))
		var r := teil(kit, c, "laengstraeger", "", null, stahl)
		for e in 4:
			trag.tie(r, null, ecke.call(t, [0, 1, 0, -1][e], [-1, 0, 1, 0][e], 0.05))
		rahmen.push_back(r)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			var a: Vector3 = ecke.call(0.0, x, y, 0.2)
			var z: Vector3 = ecke.call(1.0, x, y, 0.2)
			var g := teil(Bauplan.traeger(a, z, 0.12, 0.12, (a + z) * 0.5), (a + z) * 0.5, "laengstraeger", "", null, stahl)
			for k in n:
				trag.tie(g, rahmen[k], ecke.call((k + 0.5) / n, x, y, 0.2))
	for k in n - 1: # Streben, abwechselnd
		for s: float in [-1.0, 1.0]:
			var w := 1.0 if k % 2 == 0 else -1.0
			var a: Vector3 = ecke.call((k + 0.5) / n, s, w, 0.2)
			var z: Vector3 = ecke.call((k + 1.5) / n, s, -w, 0.2)
			var g := teil(Bauplan.traeger(a, z, 0.07, 0.07, (a + z) * 0.5), (a + z) * 0.5, "laengstraeger", "", null, stahl)
			trag.tie(g, rahmen[k], a)
			trag.tie(g, rahmen[k + 1], z)


## Am Bug sind die Laengstraeger abgerissen und Blechfetzen haengen am Gerippe.
func _abriss(r: Rumpf) -> void:
	var enden := {}
	for q: Array in r.balken: # letztes Stueck jeder Kante
		var key := "%.1f %.1f" % [signf(q[3]) * (1.0 if absf(q[3]) > absf(q[4]) else 0.5), signf(q[4])]
		if not enden.has(key) or enden[key][2] < q[2]:
			enden[key] = q
	var k := 0
	for q: Array in enden.values():
		var a := r.plan.p(q[3], q[4], q[2])
		var id := "wr_traegerende_a" if k % 2 == 0 else "wr_traegerende_b"
		var l := 2.2 if k % 2 == 0 else 1.6
		var n := stueck(id, r.lage * Transform3D(Basis(Vector3.BACK, k * 1.3), a + Vector3(0, 0, -l * 0.5 - 0.05)))
		n.set_meta("raum", "")
		trag.tie(n, q[0], r.ort(a))
		k += 1
	for q: Array in [["wr_blechfetzen_a", 3, 37.9, 0.4, 0.0], ["wr_blechfetzen_b", 5, 41.2, -0.8, 1.6], ["wr_blechfetzen_c", 2, 34.5, 0.0, 0.0], ["wr_blechfetzen_b", 7, 34.5, 0.5, 0.0], ["wr_blechfetzen_a", 1, 34.5, -1.2, 0.0], ["wr_blechfetzen_c", 6, 37.9, 0.0, 0.0]]:
		# die gerade Kante sitzt am Spant, die Zungen wehen nach vorn
		var ring := r.plan.ring(q[2], 0.06)
		var e0 := ring[q[1]]
		var e1 := ring[(q[1] + 1) % 8]
		var x := (e1 - e0).normalized()
		var m := (e0 + e1) * 0.5 + x * float(q[3])
		var aus := Vector3(x.y, -x.x, 0)
		if aus.dot(Vector3(m.x, m.y, 0)) < 0.0:
			aus = -aus
		var hoch := Vector3.BACK # +Y des Modells zeigt zum Heck
		var h: float = {"a": 1.6, "b": 2.2, "c": 1.2}[String(q[0]).right(1)]
		var n := stueck(q[0], r.lage * Transform3D(Basis(hoch.cross(-aus), hoch, -aus), r.plan.p(m.x, m.y, float(q[2]) + h * 0.5) ))
		n.set_meta("raum", "")
		var am := r.plan.p(m.x, m.y, q[2])
		trag.tie(n, r.naechster(am), r.ort(am))
	var rest := stueck("wr_spantbruch", r.lage * Transform3D(Basis(Vector3.BACK, -PI * 0.5) * Basis(Vector3.UP, PI * 0.5), r.plan.p(4.95, 1.4, 44.6)))
	rest.set_meta("raum", "")
	trag.tie(rest, r.viertel_bei(44.6, r.plan.p(4.9, -0.4, 44.6)), r.ort(r.plan.p(4.95, 0.5, 44.6)))


func _zusammenfassen() -> void:
	var gerippe := {}
	for n in get_children():
		if n is StaticBody3D and n.get_meta("was", "") in ["spant", "laengstraeger"]:
			var r: String = n.get_meta("raum")
			if r == "": # Bug und Schaechte getrennt, damit nicht alles auf einmal im Bild ist
				r = " bug" if n.position.z < -30.0 and n.position.y < 5.0 else (" schacht1" if n.position.x > 7.0 else " schacht2")
			if not gerippe.has(r):
				gerippe[r] = []
			gerippe[r].push_back(n)
	for r: String in gerippe:
		buendeln(gerippe[r], "" if r.begins_with(" ") else r, r.begins_with(" "))
	for r in rumpfe:
		buendeln(r.felder, r.haut, true)
		r.blende()


## Fehlende Felder und Durchstiege: hier sieht man in den Zwischenraum hinein und von dort hinaus.
func _durchblicke() -> void:
	for r in rumpfe:
		if r.zw != "":
			for q: PackedVector3Array in r.luecken:
				sight.opened("", r.zw, q)
	sight.deckel = _deckel
	for q: Array in plan.d.durchstiege:
		var b := AABB(Vector3(q[1], q[2], q[3]), Vector3(q[4] - q[1], q[5] - q[2], q[6] - q[3]))
		var g := Sight._gap(b)
		sight.opened(q[0], q[7], g)
		sight.opened(q[0], q[8], g)


## Setzt ein Anbauteil mit der Rueckseite (+Z) auf eine Huellenflaeche.
func _put(id: String, at: Vector3, out: Vector3, up := Vector3.UP, solid := true) -> Node3D:
	if not has_mesh(id):
		return null
	var d := (load("res://assets/meshes/%s.res" % id) as Mesh).get_aabb().size.z
	var n := _static(id, Vector3.ZERO, Vector3.ZERO, 1.0, solid)
	n.transform = Transform3D(Basis.looking_at(out, up), at + out * (d * 0.5 - 0.01))
	var m := Look.variant(0.16, 0.6, 0.7)
	if id == "namensschild":
		m = m.duplicate()
		m.set_shader_parameter("tint", Color(0.3, 0.16, 0.1))
	(n.get_child(n.get_child_count() - 1) as MeshInstance3D).material_override = m
	return n


## Netz mit genauer Kollision in die Welt setzen.
func _solid(m: MeshInstance3D, xf := Transform3D.IDENTITY) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = Player.LAYER_WORLD
	b.collision_mask = 0
	var c := CollisionShape3D.new()
	c.shape = Slicer.exact(m.transform * m.mesh.get_faces())
	b.add_child(c)
	b.add_child(m)
	b.transform = xf
	add_child(b)
	return b


## Anbauten auf der Aussenhaut: [Modell, Sektion, Seite, Ort auf der Achse, quer dazu, Ausrichtung]
func _dress() -> void:
	for q: Array in plan.d.anbau:
		var r := _sektion(q[1])
		var at := Vector3.ZERO
		var aus := Vector3.FORWARD
		var hoch := Vector3.UP
		if q[2] is String: # auf der Endkappe
			at = r.plan.p(q[4][0], q[4][1], r.plan.kanten[-1])
		else:
			var i: int = q[2]
			var ring := r.plan.ring(q[3], 0.0)
			var t := (ring[(i + 1) % 8] - ring[i]).normalized()
			var m := (ring[i] + ring[(i + 1) % 8]) * 0.5
			aus = Vector3(t.y, -t.x, 0)
			if aus.dot(Vector3(m.x, m.y, 0)) < 0.0:
				aus = -aus
			hoch = Vector3(t.x, t.y, 0)
			if (r.lage.basis * hoch).dot(Vector3(0.1, 1, -0.05)) < 0.0:
				hoch = -hoch
			m += Vector2(hoch.x, hoch.y) * float(q[4])
			at = r.plan.p(m.x, m.y, q[3])
			if q[5] is String:
				hoch = Vector3.FORWARD
		var n := _put(q[0], r.lage * at, r.lage.basis * aus, r.lage.basis * hoch)
		if n:
			r.an_huelle(n)


func _static(id: String, at: Vector3, rot := Vector3.ZERO, scl := 1.0, solid := true) -> Node3D:
	if not has_mesh(id):
		return null
	var n: Node3D
	if solid:
		var b := StaticBody3D.new()
		b.collision_layer = Player.LAYER_WORLD
		b.collision_mask = 0
		for f in _shapes(id, scl):
			var c := CollisionShape3D.new()
			c.shape = f
			b.add_child(c)
		n = b
	else:
		n = Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % id)
	m.material_override = Look.variant(0.9)
	m.scale = Vector3.ONE * scl
	n.add_child(m)
	n.set_meta("was", id)
	n.position = at
	n.rotation_degrees = rot
	if _outer:
		n.set_meta("draussen", true)
	add_child(n)
	return n


## Grosses und Skaliertes bekommt die genaue Form des Netzes, sonst waeren Triebwerke und Kragen zugemauert.
var _forms := {}


func _shapes(id: String, scl := 1.0) -> Array[Shape3D]:
	var m: Mesh = load("res://assets/meshes/%s.res" % id)
	if scl == 1.0 and (m.get_aabb().get_longest_axis_size() < 2.5 or ResourceLoader.exists("res://assets/meshes/%s_form_0.res" % id)):
		return Loot.shapes_of(id)
	var key := "%s %.2f" % [id, scl]
	if not _forms.has(key):
		var f := m.get_faces()
		if scl != 1.0:
			f = Transform3D(Basis.from_scale(Vector3.ONE * scl), Vector3.ZERO) * f
		_forms[key] = Slicer.exact(f)
	return [_forms[key]]


func _frames() -> void:
	for q: Array in [[Vector3(0, 0, -8.2), 0], [Vector3(0, 0, -24.6), 0], [Vector3(-1.4, 0, -17), 90], [Vector3(2.4, 0, -27), 90], [Vector3(15.2, 0, -27), 90]]:
		_static("schott_rahmen", q[0], Vector3(0, q[1], 0), 1.0, false)
	for q: Array in [[Vector3(22, 1.75, -31), Vector3(90, 0, 0)], [Vector3(6.15, 11.45, -31), Vector3(0, 90, 0)], [Vector3(4, 3.65, -5), Vector3(90, 0, 0)], [Vector3(-2, 10.95, -20.85), Vector3.ZERO]]:
		_static("luke_rahmen", q[0], q[1], 1.0, false)


## Spanten geben den Gaengen Tiefe. Sie sitzen auf den Waenden und werden mit ihnen zerschnitten.
func _ribs(room: String) -> Array:
	var out := []
	for q: Array in [["gang_a", 2, 2.0, 0.09], ["gang_b", 0, 2.05, 0.09], ["steig", 1, 1.7, 0.09], ["s1a", 1, 1.0, 0.035], ["s1b", 0, 1.1, 0.035], ["s1c", 1, 1.0, 0.035], ["s1d", 0, 1.05, 0.035], ["s2a", 1, 1.0, 0.035], ["s2b", 2, 1.1, 0.035], ["s2c", 0, 1.0, 0.035], ["s2d", 2, 1.0, 0.035], ["hangar", 2, 4.0, 0.22], ["lager", 2, 2.3, 0.1]]:
		if q[0] != room:
			continue
		var b: AABB = rooms[room]
		var ax: int = q[1]
		var d: float = q[3]
		var n := maxi(1, roundi(b.size[ax] / (q[2] as float)))
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		for i in range(0, n + 1):
			if (i == 0 or i == n) and d < 0.2:
				continue
			for s: float in [-1.0, 1.0]:
				for e in 2:
					var a1 := u if e == 0 else v
					var a2 := v if e == 0 else u
					var c := b.get_center()
					c[ax] = b.position[ax] + b.size[ax] * i / n
					c[a1] += s * (b.size[a1] * 0.5 - d * 0.5)
					# keine Spanten quer durch Oeffnungen
					var probe := c
					probe[a1] += s * (d + 0.1)
					var blocked := false
					for cell in cells:
						if cell.name != room and cell.box.grow(0.12).has_point(probe):
							blocked = true
					if blocked:
						continue
					var sz := Vector3.ZERO
					sz[ax] = maxf(0.07, d * 0.8)
					sz[a1] = d
					sz[a2] = b.size[a2]
					out.push_back({"axis": a1, "s": s, "size": sz, "at": c, "col": Color("5a6064") if d < 0.2 else Color("8a7a4a")})
	return out


const Rohrbruecken := preload("res://models/rohrbruecken.gd")
const VERTEILER := [["f_verteiler", "hangar", Vector3(2.4, 0.4, -7.85), 180.0], ["f_verteiler", "gang_a", Vector3(1.05, 0.05, -12.4), 90.0], ["f_verteiler", "lager", Vector3(-5.9, 0.4, -13.65), 0.0], ["f_verteiler", "knoten", Vector3(1.5, 0.2, -24.95), 0.0],
	["f_verteiler", "gang_b", Vector3(9.4, 0.05, -25.95), 0.0], ["f_verteiler", "crew", Vector3(15.55, 0.4, -24.7), -90.0], ["f_verteiler", "reaktor", Vector3(-5.85, 11, -23.4), -90.0]]
const PULTE := [["f_reaktorpult", "reaktor", Vector3(-5.58, 8.72, -27), -90.0], ["f_netzpult", "knoten", Vector3(0, -0.98, -28.78), 180.0], ["f_luftpult", "lager", Vector3(-2.35, -0.78, -20.18), 180.0]]


## Rohrstraenge in den Gaengen, lueckenlos von Schott zu Schott: [Anfang, Drehung, Stuecke]. Wo etwas im Weg ist, laufen sie
## in der Wand weiter: in Gang A ueber der Tuer zum Lager, in Gang B hinter der Schwerkraftplatte.
const ROHRE := [[Vector3(-1.08, 0.85, -24.4), -90.0, ["rohr_schott_l", "rohrbuendel", "rohrbuendel", "rohr_bogen_r", "rohr_steig_r", "rohr_innen", "rohr_innen", "rohr_steig_l", "rohr_bogen_l", "rohr_meter", "rohrbuendel", "rohrbuendel", "rohr_schott_r"]],
	[Vector3(15, 0.85, -28.08), 180.0, ["rohr_schott_l", "rohrbuendel", "rohrbuendel", "rohr_halb", "rohr_bogen_r", "rohr_innen", "rohr_innen", "rohr_bogen_l", "rohr_halb", "rohr_meter", "rohrbuendel", "rohr_schott_r"]]]


func _rohrlauf(von: Vector3, dreh: float, stuecke: Array) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(dreh))
	var at := von
	for id: String in stuecke:
		var l: float = Rohrbruecken.LAENGE[id]
		if id == "rohr_steig_l": # beginnt oben
			at.y -= Rohrbruecken.STUFE
		_static(id, at + b.x * l * 0.5, Vector3(0, dreh, 0))
		at += b.x * l
		if id == "rohr_steig_r":
			at.y += Rohrbruecken.STUFE


func _furnish() -> void:
	# Hangar
	for q: Array in [["werkbank", Vector3(-2.6, -3.0, 7.6), Vector3(0, 0, 0)], ["regal", Vector3(0.2, -2.5, 7.7), Vector3.ZERO], ["spind", Vector3(1.6, -2.55, 7.7), Vector3.ZERO], ["bordcomputer", Vector3(-4.4, -2.9, 7.7), Vector3.ZERO],
			["frachtcontainer", Vector3(5.6, -2.9, -6.4), Vector3(0, 90, 0)], ["frachtcontainer", Vector3(4.2, -2.9, -6.6), Vector3(0, 82, 0)], ["frachtcontainer", Vector3(5.2, -1.7, -6.5), Vector3(0, 97, 0)],
			["lueftung", Vector3(-3.4, 1.4, -7.93), Vector3(0, 180, 0)], ["lueftung", Vector3(6.93, 1.2, -2.5), Vector3(0, 90, 0)],
			["griffstange", Vector3(1.4, 0.0, -7.9), Vector3(0, 180, 90)], ["griffstange", Vector3(-1.4, 0.0, -7.9), Vector3(0, 180, 90)],
			# Gang A und Knoten
			["griffstange", Vector3(1.12, -0.5, -18), Vector3(0, 90, 0)], ["griffstange", Vector3(1.12, -0.5, -20.4), Vector3(0, 90, 0)],
			["griffstange", Vector3(-2.1, 0, -27), Vector3(0, -90, 90)], ["griffstange", Vector3(-1.4, 1.93, -27), Vector3(90, 90, 0)],
			# Lager
			["regal", Vector3(-7.3, -0.5, -15), Vector3(0, -90, 0)], ["regal", Vector3(-7.3, -0.5, -17), Vector3(0, -90, 0)], ["regal", Vector3(-7.3, -0.5, -19), Vector3(0, -90, 0)], ["frachtcontainer", Vector3(-4.2, -0.9, -19.8), Vector3.ZERO], ["frachtcontainer", Vector3(-4.0, -0.9, -14.2), Vector3(0, 3, 0)],
			# Crewdeck
			["koje", Vector3(17, -1.1, -32.5), Vector3(0, 180, 0)], ["koje", Vector3(17, 0.1, -32.5), Vector3(0, 180, 0)], ["koje", Vector3(19.4, -1.1, -32.5), Vector3(0, 180, 0)], ["koje", Vector3(19.4, 0.1, -32.5), Vector3(0, 180, 0)],
			["spind", Vector3(15.7, -0.65, -30.6), Vector3(0, -90, 0)], ["spind", Vector3(15.7, -0.65, -29.9), Vector3(0, -90, 0)], ["kombuese", Vector3(23.2, -0.6, -21.35), Vector3.ZERO], ["kombuese", Vector3(21.3, -0.6, -21.35), Vector3.ZERO],
			["tisch", Vector3(21.6, -1.2, -24.4), Vector3.ZERO], ["stuhl", Vector3(21.2, -1.12, -25.4), Vector3(0, 180, 0)], ["stuhl", Vector3(22.2, -1.12, -23.5), Vector3.ZERO], ["konsole", Vector3(24.9, -1.05, -27.4), Vector3(0, 90, 0)], ["lueftung", Vector3(25.33, 0.6, -29.6), Vector3(0, 90, 0)],
			# Reaktorraum
			["schaltkasten", Vector3(-5.88, 11, -30.6), Vector3(0, -90, 0)], ["lueftung", Vector3(5.93, 13.6, -24), Vector3(0, 90, 0)]]:
		_static(q[0], q[1], q[2])
	for q: Array in ROHRE:
		_rohrlauf(q[0], q[1], q[2])
	# Verteiler und Pulte haengen am Bordnetz
	for q: Array in VERTEILER + PULTE:
		var n := stueck(q[0], Transform3D(Basis(Vector3.UP, deg_to_rad(q[3])), q[2]), Vector3.ONE, q[1], "", true, Look.variant(0.9).duplicate())
		dinge["%s|%s" % [q[0], q[1]]] = n
	# Trennwaende im Crewdeck
	var wall := Builder.Cell.new("wand", Vector3.ZERO, Vector3.ONE, "crew")
	for q: Array in [[Vector3(20.6, 0, -31.2), Vector3(0.16, 3.2, 3.6)], [Vector3(20.0, 0, -22.4), Vector3(0.16, 3.2, 2.8)]]:
		var b := StaticBody3D.new()
		b.collision_layer = Player.LAYER_WORLD
		var c := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = q[1]
		c.shape = s
		b.add_child(c)
		var k := MeshKit.new()
		var z0: float = (q[1] as Vector3).z
		k.mat(Color("8f836d"), 0.1, 0.6)
		for i in 2:
			for j in 2:
				k.box(Vector3(0.15, 1.57, z0 * 0.5 - 0.02), 0.02, Vector3(0, (i - 0.5) * 1.6, (j - 0.5) * z0 * 0.5))
		k.mat(Color("b5652f"), 0.1, 0.5).box(Vector3(0.17, 0.08, z0), 0.01, Vector3(0, 0.3, 0))
		var m := MeshInstance3D.new()
		m.mesh = k.commit()
		m.material_override = Look.variant(0.5)
		b.add_child(m)
		b.position = q[0]
		add_child(b)


# --- Kabelbaeume -----------------------------------------------------------------------------

func _run(from: Vector3, to: Vector3, n: int, out: Vector3, slack := 1.13, r := 0.028) -> Cable:
	var p := PackedVector3Array()
	for k in n + 1:
		p.push_back(from.lerp(to, float(k) / n))
	return _run_pts(p, out, slack, r)


var _schellen := {}


## stecker: am ersten Punkt sitzt ein Stecker, der haelt das Kabel dort schon.
func _run_pts(p: PackedVector3Array, out: Vector3, slack := 1.13, r := 0.028, stecker := false) -> Cable:
	var c := Cable.strung(p, slack, out, r)
	c.was_cut.connect(func(w: Vector3) -> void: cable_cut.emit(w))
	add_child(c)
	if not has_mesh("kabelschelle"):
		return c
	for k in range(int(stecker), p.size()):
		var along := (p[mini(k + 1, p.size() - 1)] - p[maxi(k - 1, 0)]).normalized()
		var x := (along - out * along.dot(out)).normalized()
		if x == Vector3.ZERO: # Kabel laeuft hier in Richtung des Durchhangs
			x = out.cross(Vector3.RIGHT if absf(out.x) < 0.9 else Vector3.UP).normalized()
		var hier := p[k].snapped(Vector3.ONE * 0.02)
		if _schellen.has(hier): # zwei Kabel stossen hier aneinander und teilen sich die Schelle
			continue
		_schellen[hier] = true
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/kabelschelle.res")
		m.material_override = Look.variant(2.0)
		m.transform = Transform3D(Basis(x, out, x.cross(out)), p[k])
		m.set_meta("was", "schelle")
		m.visibility_range_end = 22.0
		add_child(m)
	return c


## Kabel vom Verteiler zu den Lampen: [Verteiler, Eckpunkte, Durchhang, Dicke]. Jede Lampe haengt am naechsten Kabel ihres
## Verteilers. Schellen sitzen etwa 6 cm vor der Wand. Fuenfter Wert: haengt am Ende dieses anderen Kabels.
const BAEUME := [
	["hangar", [Vector3(2.4, 1.02, -7.78), Vector3(2.4, 3.36, -7.78), Vector3(1.6, 3.36, -7), Vector3(1.6, 3.36, 6.5)], 1.14, 0.036], ["hangar", [Vector3(2.2, 1.02, -7.78), Vector3(2.2, 3.3, -7.8), Vector3(-3.0, 3.36, -7.6), Vector3(-3.0, 3.36, 6.5)], 1.12, 0.036],
	["hangar", [Vector3(2.65, 1.02, -7.78), Vector3(2.65, 3.36, -7.78), Vector3(3.55, 3.42, -5.45), Vector3(3.55, 11.4, -5.45)], 1.03, 0.02],
	["gang_a", [Vector3(1.02, 0.68, -12.55), Vector3(0.75, 1.08, -12.6), Vector3(0.75, 1.08, -24.0)], 1.13, 0.028], ["gang_a", [Vector3(1.02, 0.68, -12.25), Vector3(0.75, 1.08, -12.2), Vector3(0.75, 1.08, -8.9)], 1.12, 0.028],
	["lager", [Vector3(-5.9, 1.02, -13.7), Vector3(-5.9, 1.38, -14.0), Vector3(-4.75, 1.38, -14.2), Vector3(-4.75, 1.38, -19.6)], 1.13, 0.024],
	["knoten", [Vector3(1.5, 0.82, -25.0), Vector3(1.5, 1.88, -25.0), Vector3(1.4, 1.93, -26.0), Vector3(-1.6, 1.93, -26.2)], 1.12, 0.024], ["knoten", [Vector3(1.65, 0.82, -25.0), Vector3(1.65, 1.9, -25.05), Vector3(0.74, 1.93, -26.3), Vector3(0.74, 2.5, -26.3), Vector3(1.08, 2.8, -26.1), Vector3(1.08, 7.3, -26.1)], 1.06, 0.026],
	["gang_b", [Vector3(9.25, 0.68, -25.98), Vector3(9.0, 1.08, -26.6), Vector3(3.2, 1.08, -26.6)], 1.15, 0.028], ["gang_b", [Vector3(9.55, 0.68, -25.98), Vector3(9.8, 1.08, -26.6), Vector3(14.6, 1.08, -26.6)], 1.12, 0.026],
	["crew", [Vector3(15.6, 1.02, -24.55), Vector3(15.6, 1.48, -24.3), Vector3(24.8, 1.48, -24.3), Vector3(24.8, 1.48, -30.4), Vector3(22.7, 1.5, -30.4)], 1.09, 0.028], ["crew", [Vector3(15.6, 1.02, -24.85), Vector3(15.6, 1.48, -25.0), Vector3(18.4, 1.48, -25.0), Vector3(18.4, 1.48, -32)], 1.1, 0.024],
	["crew", [Vector3(22.7, 1.5, -30.4), Vector3(22.42, 1.95, -30.58), Vector3(22.42, 5.88, -30.58), Vector3(15.6, 5.88, -30.58), Vector3(15.88, 6.4, -30.58), Vector3(15.88, 11.88, -30.58), Vector3(6.8, 11.88, -30.58)], 1.03, 0.018, 10],
	["reaktor", [Vector3(-5.8, 10.38, -23.55), Vector3(-5.86, 9.9, -24.0), Vector3(-5.86, 9.9, -30.2), Vector3(-5.6, 8.2, -30.2)], 1.12, 0.034], ["reaktor", [Vector3(-5.8, 10.38, -23.25), Vector3(-5.86, 8.2, -21.6), Vector3(4.4, 8.14, -21.4)], 1.08, 0.03],
	["hangar", [Vector3(3.55, 11.4, -5.45), Vector3(3.55, 11.4, -13.4), Vector3(-2.45, 11.4, -13.4), Vector3(-2.45, 11.4, -20.4)], 1.03, 0.02, 2]]


func _cables() -> void:
	for q: Array in BAEUME:
		var p := PackedVector3Array()
		for k in (q[1] as Array).size() - 1: # alle 2,2 m eine Schelle
			var a: Vector3 = q[1][k]
			var b: Vector3 = q[1][k + 1]
			var n := maxi(1, roundi(a.distance_to(b) / 2.2))
			for i in n:
				p.push_back(a.lerp(b, float(i) / n))
		p.push_back(q[1][-1])
		var c := _run_pts(p, Vector3.DOWN, q[2], q[3], q.size() < 5)
		if q.size() < 5 and has_mesh("wr_stecker"): # Stecker am Verteiler
			var s := _static("wr_stecker", (q[1][0] as Vector3) + (q[1][1] - q[1][0]).normalized() * 0.1, Vector3.ZERO, 1.0, false)
			s.basis = Basis.looking_at((q[1][1] - q[1][0]).normalized(), Vector3.RIGHT if absf((q[1][1] - q[1][0]).normalized().x) < 0.9 else Vector3.UP)
		var baum := {"verteiler": q[0], "weg": p, "lampen": [], "folgt": []}
		if q.size() > 4: # beginnt nicht am Verteiler, sondern am Ende eines anderen Kabels
			_baeume[q[4]].folgt.push_back(baum)
		c.was_cut.connect(_baum_ab.bind(baum))
		_baeume.push_back(baum)
	# Reaktor: schwere Straenge von der Decke zum Kern. Sind alle ab, kommt kein Strom mehr heraus.
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var d := Vector3(cos(a), 0, sin(a))
		var p := PackedVector3Array([Vector3(0, 16.86, -27) + d * 3.8, Vector3(0, 16.86, -27) + d * 2.2, Vector3(0, 14.3, -27) + d * 0.75])
		var c := Cable.strung(p, 1.16, Vector3.DOWN, 0.042)
		c.has_wall = false
		c.was_cut.connect(func(w: Vector3) -> void:
			cable_cut.emit(w)
			_straenge.erase(k)
			if _straenge.is_empty() and netz.geraete.has("reaktor"):
				(netz.geraete.reaktor as Netz.Geraet).sperre = "Stromkabel ab"
				netz.rechnen())
		add_child(c)


var _baeume: Array = []           ## {verteiler, weg, lampen: [[Lampe, Strecke]]}
var _straenge := [0, 1, 2, 3]     ## Kabel am Reaktor, die noch ganz sind


## Wie weit entlang des Wegs liegt der naechste Punkt? [Abstand, Strecke]
static func _strecke(weg: PackedVector3Array, at: Vector3) -> Vector2:
	var best := Vector2(INF, 0.0)
	var l := 0.0
	for k in weg.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(at, weg[k], weg[k + 1])
		if q.distance_to(at) < best.x:
			best = Vector2(q.distance_to(at), l + weg[k].distance_to(q))
		l += weg[k].distance_to(weg[k + 1])
	return best


func _baum_ab(where: Vector3, baum: Dictionary) -> void:
	var s := _strecke(baum.weg, where).y
	for q: Array in baum.lampen:
		if q[1] > s:
			q[0][2] = true
	for b: Dictionary in baum.folgt:
		for q: Array in b.lampen:
			q[0][2] = true
	var g: Netz.Geraet = netz.geraete.get("v_" + String(baum.verteiler))
	if g:
		_licht_folgt(g.laeuft, g)


# --- Kraftfelder ------------------------------------------------------------------------------

func _field(kind: Forces.Kind, at: Vector3, rot: Vector3, half: Vector3, g: float, swirl := 0.0) -> Forces:
	var f := Forces.make(kind, Transform3D(Basis.from_euler(rot * PI / 180.0), at), half, g)
	f.swirl = swirl
	add_child(f)
	var p := GPUParticles3D.new()
	p.amount = 46 if kind != Forces.Kind.TURBULENCE else 24
	p.lifetime = 2.2
	p.preprocess = 2.0
	p.visibility_aabb = AABB(-half * 1.3, half * 2.6)
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = half * 0.92
	m.gravity = Vector3.ZERO
	match kind:
		Forces.Kind.GRAVITY: m.gravity = Vector3(0, -g * 0.42, 0)
		Forces.Kind.JET: m.gravity = Vector3(0, 0, -g * 0.9)
		Forces.Kind.RADIAL:
			m.radial_accel_min = -g * 0.5
			m.radial_accel_max = -g * 0.35
			m.tangential_accel_min = swirl * 0.6
			m.tangential_accel_max = swirl
	m.scale_min = 0.5
	m.scale_max = 1.3
	if kind == Forces.Kind.GRAVITY or kind == Forces.Kind.JET:
		m.gravity = f.global_basis * m.gravity
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.013, 0.013)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.albedo_color = Color(1.0, 0.8, 0.45, 0.6) if kind == Forces.Kind.GRAVITY else Color(0.6, 0.85, 1.0, 0.5)
	q.material = qm
	p.draw_pass_1 = q
	p.local_coords = kind == Forces.Kind.RADIAL
	f.add_child(p)
	return f


func _fields() -> void:
	reactor_field = _field(Forces.Kind.RADIAL, Vector3(0, 12.2, -27), Vector3.ZERO, Vector3(5.8, 4.2, 5.8), 1.5, 0.75)
	_field(Forces.Kind.JET, Vector3(2.9, 16.4, -30.4), Vector3(90, 0, 0), Vector3(1.5, 1.4, 3.2), 5.0)
	_field(Forces.Kind.TURBULENCE, Vector3(0, 5, -27), Vector3.ZERO, Vector3(1.3, 2.7, 1.3), 2.2)
	_field(Forces.Kind.TURBULENCE, Vector3(-9, 0, 0), Vector3.ZERO, Vector3(3, 3, 4.5), 1.0)


# --- Module mit Halterungen --------------------------------------------------------------------

func module(id: String, title: String, kg: float, value: int, at: Vector3, rot: Vector3, corners: Array, info := "", field: Forces = null, bracket := "halterung", box := Vector3.ZERO, parent: Node3D = null) -> Loot:
	if parent == null:
		parent = self

	if not has_mesh(id):
		if field:
			field.queue_free()
		return null
	var l := Loot.make(id, title, kg, value, info)
	l.is_module = true
	l.position = at
	l.rotation_degrees = rot
	l.field = field
	if box != Vector3.ZERO:
		var bs := BoxShape3D.new()
		bs.size = box
		l.forms = [bs]
		var g := (load("res://assets/meshes/%s.res" % id) as Mesh).get_aabb().size
		l.luft = minf(box.x / g.x, box.y / g.y)
	for c: Vector3 in corners:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % bracket) if has_mesh(bracket) else BoxMesh.new()
		m.material_override = Look.variant(2.0)
		var b := Basis.from_euler(rot * PI / 180.0)
		m.transform = Transform3D(b * Basis(Vector3.UP, atan2(c.x, c.z)), at + b * c)
		parent.add_child(m)
		l.mounts.push_back(m)
		brackets.push_back({"node": m, "loot": l, "heat": 0.0})
	l.came_loose.connect(func(x: Loot) -> void: module_loose.emit(x))
	parent.add_child(l)
	return l


## Module aus dem Bauplan: Tanks und anderes, das an eigenen Halterungen haengt.
func _plan_module() -> void:
	for q: Dictionary in plan.d.module:
		var rot := Vector3(q.rot[0], q.rot[1], q.rot[2])
		var ecken := []
		for e: Array in q.ecken:
			ecken.push_back(Vector3(e[0], e[1], e[2]))
		var l := module(q.id, q.titel, q.kg, int(q.wert), plan.v(q.p), rot, ecken, q.info, null, q.halter)
		if l:
			dinge["modul|" + String(q.name)] = l


## Was im Wrack passiert, wenn Strom oder Wasser fehlen.
func _folgen() -> void:
	for baum: Dictionary in _baeume: # jede Lampe an das naechste Kabel ihres Verteilers
		var g: Netz.Geraet = netz.geraete["v_" + String(baum.verteiler)]
		for r: String in g.licht:
			for q: Array in _lampen.get(r, []):
				var at: Vector3 = (q[0] as Node3D).position
				var hier := _strecke(baum.weg, at)
				if _baeume.all(func(b: Dictionary) -> bool: return b.verteiler != baum.verteiler or _strecke(b.weg, at).x >= hier.x):
					baum.lampen.push_back([q, hier.y])
	var re: Netz.Geraet = netz.geraete.reaktor
	var kern := re.node as Loot
	var stoff := Look.variant(0.9).duplicate() as ShaderMaterial
	if kern:
		kern.mesh_i.material_override = stoff
	re.folgt = _reaktor_folgt.bind(stoff)
	for k in [1, 2, 3]:
		var g: Netz.Geraet = netz.geraete["schwere_%d" % k]
		if g.node and (g.node as Loot).field:
			g.folgt = _schwere_folgt.bind(g, (g.node as Loot).field.strength)
	netz._alt = "" # alle Zustaende einmal melden, ohne Text
	netz.rechnen()


func _reaktor_folgt(an: bool, stoff: ShaderMaterial) -> void:
	stoff.set_shader_parameter("glow_boost", 1.0 if an else 0.0)
	if is_instance_valid(reactor_field):
		_feld_an(reactor_field, 1.5 if an else 0.0)
	if Netz.heil(netz.geraete.reaktor.node) or not an:
		reactor_light.light_energy = 5.0 if an else 0.25


func _schwere_folgt(an: bool, g: Netz.Geraet, stark: float) -> void:
	if is_instance_valid(g.node) and (g.node as Loot).field:
		_feld_an((g.node as Loot).field, stark if an else 0.0)


func _feld_an(f: Forces, stark: float) -> void:
	f.strength = stark
	for c in f.get_children():
		if c is GPUParticles3D:
			c.emitting = stark > 0.0


## Erstes Hindernis und Tutorial: zugerostete Tuer mit drei Scharnieren.
func _rust_door() -> void:
	if open_doors or not has_mesh("rosttuer"):
		return
	var l := module("rosttuer", "Zugerostete Tür", 38, 12, Vector3(0, 0, -8.18), Vector3(0, 180, 0), [Vector3(0.72, 0.66, -0.1), Vector3(0.72, 0, -0.1), Vector3(0.72, -0.66, -0.1)], "", null, "rosttuer_scharnier", Vector3(1.54, 1.92, 0.12))
	l.came_loose.connect(func(x: Loot) -> void: x.linear_velocity = Vector3(0.05, 0, 0.45))


# --- Freifliegende Schiffe -----------------------------------------------------------------------

## Bauplan, Name, Bahnmitte, Bahnradien, Tempo, Startwinkel
const LANES := [["frachter", "Freier Frachter K-47", Vector3(10, 26, -8), Vector3(62, 9, 78), 4.2, 2.75], ["schlepper", "Schlepper MU-87", Vector3(4, -46, 4), Vector3(74, 5, 60), 3.0, 2.2], ["kreuz", "Bergungskreuz KX-4", Vector3(-6, 8, -12), Vector3(58, -20, 96), 5.0, 4.1]]


## Liegt ein Brocken mit Radius r auf einer Flugbahn?
func _on_lane(at: Vector3, r: float) -> bool:
	for q: Array in LANES:
		for k in 72:
			var a := TAU * k / 72.0
			if at.distance_to(q[2] + Vector3(cos(a), sin(a * 2.0), sin(a)) * (q[3] as Vector3)) < r + 12.0:
				return true
	return false


func _ships() -> void:
	for q: Array in LANES:
		var s := Ship.make(self, q[0], q)
		add_child(s)
		s.build()
		ships.push_back(s)


func _modules() -> void:
	# Schwerkraftplatten: solange sie haengen, ziehen sie. Abtrennen schaltet das Feld aus.
	var q := [Vector3(0.82, 0, 0.6), Vector3(-0.82, 0, 0.6), Vector3(0.82, 0, -0.6), Vector3(-0.82, 0, -0.6)]
	dinge["modul|schwere_1"] = module("schwerkraftplatte", "Schwerkraftplatte (defekt)", 26, 340, Vector3(8.4, 0, -28.1), Vector3(90, 0, 0), q, "Zieht zur Seite. Ohne Strom hört sie auf.", _field(Forces.Kind.GRAVITY, Vector3(8.4, 0, -27), Vector3(90, 0, 0), Vector3(2.2, 1.2, 1.2), 3.4))
	dinge["modul|schwere_2"] = module("schwerkraftplatte", "Schwerkraftplatte (verpolt)", 26, 340, Vector3(17.8, 1.52, -26.6), Vector3(180, 0, 0), q, "Zieht zur Decke.", _field(Forces.Kind.GRAVITY, Vector3(17.8, 0, -26.6), Vector3(180, 0, 0), Vector3(1.9, 1.6, 2.2), 2.6))
	dinge["modul|schwere_3"] = module("schwerkraftplatte", "Schwerkraftplatte", 26, 340, Vector3(22.8, -1.52, -28), Vector3.ZERO, q, "Laeuft noch mit halber Kraft.", _field(Forces.Kind.GRAVITY, Vector3(22.8, 0, -28), Vector3.ZERO, Vector3(2.4, 1.6, 2.2), 2.6))
	module("batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(-5.6, 9.0, -31.6), Vector3(0, 40, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Energie fuer dein eigenes Schiff.")
	module("batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(-1.86, -1.4, -25.4), Vector3(0, 90, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Energie fuer dein eigenes Schiff.")
	module("navcomputer", "Vektra Navigationscomputer NC-1", 9, 380, Vector3(24.95, 0.55, -25.2), Vector3(0, 90, 0), [Vector3(0.26, 0, 0.16), Vector3(-0.26, 0, 0.16)], "Ohne ihn fliegst du blind.")
	module("tank", "Treibstofftank", 38, 260, Vector3(5.9, -0.6, -1.8), Vector3(0, 0, 0), [Vector3(0.05, 0.52, 0.6), Vector3(0.05, 0.52, -0.6), Vector3(0.05, -0.52, 0.6), Vector3(0.05, -0.52, -0.6)], "Halb voll. Vorsicht mit dem Strahl.")
	module("schubduese", "HBS Schubdüse SD-10", 30, 480, Vector3(-3.8, -2.7, -6.9), Vector3(0, 0, 0), [Vector3(0.36, 0.34, -0.25), Vector3(-0.36, 0.34, -0.25)], "Das wichtigste Teil fuer den Heimweg.")
	module("cockpit", "Cockpitkanzel", 55, 620, Vector3(-3.6, 1.2, 3.4), Vector3(0, 90, 0), [Vector3(1.0, 0.7, 0.6), Vector3(-1.0, 0.7, 0.6), Vector3(1.0, 0.7, -0.6), Vector3(-1.0, 0.7, -0.6)], "Hier sitzt spaeter der Bordcomputer.")
	dinge["modul|reaktor"] = module("reaktor", "Asterion Kompaktreaktor KR-0", 60, 650, Vector3(0, 13, -27), Vector3.ZERO, [Vector3(0.8, 1.15, 0), Vector3(-0.8, 1.15, 0), Vector3(0, 1.15, 0.8), Vector3(0, 1.15, -0.8)], "Noch warm. Der Sog kommt von hier, und das ganze Wrack hängt an seinem Strom.")
	# Aufhaengung des Reaktors
	var k := MeshKit.new()
	k.mat(Color("5a6064"), 0.6, 0.45)
	for a in 4:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * a / 4)
		k.tube(PackedVector3Array([Vector3(0, 14.2, -27) + d * 0.86, Vector3(0, 17, -27) + d * 2.0]), 0.06, 10)
	k.push(Vector3(0, 14.2, -27)).torus(0.86, 0.06, 32, 10).pop()
	k.mat(Color("d9b44a"), 0.2, 0.5).push(Vector3(0, 11.2, -27)).torus(2.4, 0.05, 48, 8).pop()
	k.mat(Color("5a6064"), 0.6, 0.45)
	for a in 4:
		var d := Vector3.RIGHT.rotated(Vector3.UP, TAU * (a + 0.5) / 4)
		k.tube(PackedVector3Array([Vector3(0, 11.2, -27) + d * 2.4, Vector3(0, 8, -27) + d * 3.0]), 0.045, 10)
	var mr := MeshInstance3D.new()
	mr.mesh = k.commit()
	mr.material_override = Look.variant(0.8)
	_solid(mr).set_meta("mitte", Vector3(0, 12, -27))
	k = MeshKit.new()
	# Bergenetz: Rahmen aus Rohren
	k.mat(Color("d0632f"), 0.2, 0.5)
	for e in 12:
		var ax := e / 4
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		var a := NET.position
		a[u] += NET.size[u] * float(e % 4 % 2)
		a[v] += NET.size[v] * float(e % 4 / 2)
		var b := a
		b[ax] += NET.size[ax]
		k.tube(PackedVector3Array([a, b]), 0.035, 10)
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = Look.variant(0.8)
	_solid(m).set_meta("mitte", NET.get_center())


# --- Ramsch -----------------------------------------------------------------------------------------

func _junk() -> void:
	var by_id := {}
	for d: Dictionary in _items:
		if has_mesh(d.id):
			by_id[d.id] = d
	var kinds := {"persoenlich": [], "elektronik": [], "mechanik": [], "container": [], "rest": []}
	for id: String in by_id:
		var c: String = by_id[id].kategorie
		(kinds[c] if kinds.has(c) else kinds.rest).push_back(by_id[id])
	for q: Array in [["hangar", 16, ["mechanik", "container", "rest"]], ["gang_a", 11, ["elektronik", "container", "persoenlich"]], ["lager", 24, ["container", "mechanik", "rest", "elektronik"]],
			["knoten", 5, ["elektronik", "mechanik"]], ["gang_b", 9, ["elektronik", "persoenlich", "mechanik"]], ["crew", 24, ["persoenlich", "persoenlich", "container", "elektronik"]],
			["steig", 4, ["mechanik", "elektronik"]], ["reaktor", 15, ["mechanik", "elektronik", "rest"]], ["s1b", 2, ["mechanik"]], ["s1d", 2, ["elektronik"]], ["s2b", 2, ["mechanik"]], ["s2c", 1, ["container"]]]:
		var b: AABB = (rooms[q[0]] as AABB).grow(-0.42 if (rooms[q[0]] as AABB).size.y > 1.3 else -0.3)
		for k: int in q[1]:
			var pool: Array = kinds[q[2][rng.randi() % (q[2] as Array).size()]]
			if pool.is_empty():
				continue
			var d: Dictionary = pool[rng.randi() % pool.size()]
			var at := b.position + b.size * Vector3(rng.randf(), rng.randf(), rng.randf())
			while NET.grow(0.6).has_point(at):
				at = b.position + b.size * Vector3(rng.randf(), rng.randf(), rng.randf())
			drop_item(d, at)
	_flickzeug(Vector3(-5.6, 0, -17))


## Flickzeug liegt im Lager.
func _flickzeug(at: Vector3) -> void:
	for q: Array in [["r_drahtspule", "Drahtspule", 1.2, 15, "Flickt Strom- und Datenleitungen: an die Bruchstelle halten, Taste B."], ["schlauchkupplung", "Schlauchkupplung", 1.6, 12, "Flickt Treibstoff- und Wasserleitungen: an die Bruchstelle halten, Taste B."]]:
		if has_mesh(q[0]):
			for k in 3:
				var l := Loot.make(q[0], q[1], q[2], q[3], q[4])
				l.position = at + Vector3(k * 0.5, 0.3, 0.6 if q[0] == "r_drahtspule" else -0.4)
				add_child(l)


func drop_item(d: Dictionary, at: Vector3) -> Loot:
	var l := Loot.make(d.id, d.name, d.gewicht, int(d.wert), d.beschreibung)
	l.position = at
	l.set_meta("ramsch", true)
	l.rotation = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
	l.linear_velocity = Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.09
	l.angular_velocity = Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 0.5
	add_child(l)
	return l


# --- Licht ----------------------------------------------------------------------------------------------

func _lamp(at: Vector3, rot: Vector3, c: Color, e: float, r: float, broken := false, mesh := true) -> OmniLight3D:
	var body: Node3D = null
	if mesh:
		body = _static("lampe_lang", at, rot, 1.0, false)
	var o := OmniLight3D.new()
	o.position = at + Basis.from_euler(rot * PI / 180.0) * Vector3(0, -0.45, 0)
	o.light_color = c
	o.light_energy = e
	o.omni_range = r
	o.omni_attenuation = 1.25
	o.light_specular = 0.6
	o.distance_fade_enabled = true
	o.distance_fade_begin = 32.0
	o.distance_fade_length = 8.0
	o.set_meta("e", e)
	add_child(o)
	if broken:
		flicker.push_back(o)
	if body:
		body.set_meta("licht", o)
	_ans_netz(o, body)
	return o


## Lampen an Bord des Wracks haengen am Verteiler ihres Raums.
func _ans_netz(o: OmniLight3D, body: Node3D) -> void:
	for c in cells:
		if c.frei or c.style == "tuer" or c.name.begins_with("b_") or not c.box.grow(0.05).has_point(o.position):
			continue
		var m: ShaderMaterial = null
		if body:
			m = Look.variant(0.9).duplicate()
			(body.get_child(body.get_child_count() - 1) as MeshInstance3D).material_override = m
		if not _lampen.has(c.name):
			_lampen[c.name] = []
		_lampen[c.name].push_back([o, m, false])
		return


## Einzeln gesetzte Leuchten kennen ihr Licht: wer sie abreisst oder zerschneidet, macht es aus.
func _wire_lamps() -> void:
	var lights := get_children().filter(func(n: Node) -> bool: return n is OmniLight3D)
	for n in get_children():
		if n.has_meta("licht") or not ["grubenlampe", "warnlampe", "g_deckenleuchte"].has(n.get_meta("was", "")):
			continue
		for o: OmniLight3D in lights:
			if o.position.distance_to((n as Node3D).position) < 0.95:
				n.set_meta("licht", o)
				break


func _lights() -> void:
	var cool := Color(0.82, 0.92, 1.0)
	var warm := Color(1.0, 0.82, 0.6)
	var teal := Color(0.45, 0.95, 0.92)
	var amber := Color(1.0, 0.55, 0.2)
	_lamp(Vector3(0, 3.42, -4), Vector3.ZERO, cool, 4.2, 11.0)
	_lamp(Vector3(3.5, 3.42, 4), Vector3.ZERO, cool, 4.2, 11.0)
	_lamp(Vector3(-4, 3.42, 5), Vector3(0, 90, 0), warm, 2.6, 8.5, true)
	_lamp(Vector3(0.2, 1.14, -11.2), Vector3(0, 90, 0), cool, 1.4, 5.5)
	_lamp(Vector3(0.2, 1.14, -17), Vector3(0, 90, 0), cool, 1.4, 5.5, true)
	_lamp(Vector3(0.2, 1.14, -22), Vector3(0, 90, 0), cool, 1.3, 5.5)
	_lamp(Vector3(-4.4, 1.44, -17), Vector3.ZERO, warm, 1.7, 7.0)
	_lamp(Vector3(-1.4, 1.94, -26), Vector3(0, 90, 0), teal, 1.5, 6.0)
	_lamp(Vector3(5.4, 1.14, -27), Vector3.ZERO, cool, 1.2, 5.5, true)
	_lamp(Vector3(12, 1.14, -27), Vector3.ZERO, cool, 1.4, 5.5)
	_lamp(Vector3(17.6, 1.54, -29.6), Vector3.ZERO, warm, 1.7, 6.5)
	_lamp(Vector3(22.6, 1.54, -24.6), Vector3.ZERO, warm, 1.9, 7.0)
	_lamp(Vector3(23, 1.54, -30), Vector3(0, 90, 0), warm, 1.3, 6.0, true)
	_lamp(Vector3(0, 5, -28.14), Vector3(-90, 0, 0), teal, 1.2, 5.0)
	for q: Array in [[Vector3(22, 5.5, -31)], [Vector3(17, 5.5, -31)], [Vector3(15.45, 9, -31)], [Vector3(10, 11.5, -31)], [Vector3(4, 7, -5)], [Vector3(4, 11, -9)], [Vector3(0, 11, -13)], [Vector3(-2, 11, -17)],
			[Vector3(-4.6, 8.46, -30), 1.5, 6.5, true], [Vector3(4.4, 8.46, -22.6), 1.2, 6.0]]:
		var at: Vector3 = q[0]
		var oben := at.y != 9.0 and at.y != 7.0
		var unten := q.size() > 1 # im Reaktorraum stehen sie auf dem Boden
		var n := _static("warnlampe", at + (Vector3(0, -0.38, 0) if unten else (Vector3(0, 0.42, 0) if oben else Vector3(0.45, 0, 0))), Vector3.ZERO if unten else (Vector3(180, 0, 0) if oben else Vector3(0, 0, 90)), 1.0, false)
		var o := _lamp(at + Vector3(0, 0.45, 0), Vector3.ZERO, amber, q[1] if unten else 0.8, q[2] if unten else 3.6, q.size() > 3, false)
		n.set_meta("licht", o)
		for e: Array in _lampen.values():
			for x: Array in e:
				if x[0] == o:
					x[1] = Look.variant(0.9).duplicate()
					(n.get_child(n.get_child_count() - 1) as MeshInstance3D).material_override = x[1]
	# Reaktor: tuerkises Glimmen aus dem Kern
	reactor_light = _lamp(Vector3(0, 12.9, -27), Vector3.ZERO, teal, 5.0, 12.0, false, false)
	_lampen.reaktor = (_lampen.reaktor as Array).filter(func(x: Array) -> bool: return x[0] != reactor_light)
	for n: String in ["hangar", "gang_a", "lager", "knoten", "gang_b", "crew", "reaktor", "b_raum", "b_flur", "b_kueche", "b_funk", "b_eck", "b_o_flur", "b_o_wasch", "b_o_wohn", "b_o_ausguck"]:
		var b: AABB = rooms[n]
		var p := ReflectionProbe.new()
		p.position = b.get_center() + Vector3(0.3, 0.2, 0.3)
		p.size = b.size + Vector3.ONE * 0.5
		p.box_projection = true
		p.interior = true
		p.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		p.ambient_color = Color(0.62, 0.72, 0.85) if n != "crew" and n != "lager" and not n.begins_with("b_") else Color(0.85, 0.76, 0.64)
		p.ambient_color_energy = 0.34
		p.max_distance = 30.0
		p.intensity = 0.8
		add_child(p)
	var sun := DirectionalLight3D.new()
	sun.look_at_from_position(SUN * 10.0, Vector3.ZERO, Vector3.UP)
	sun.light_color = Color(1.0, 0.94, 0.86)
	sun.light_energy = 2.6
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 70.0
	sun.directional_shadow_split_1 = 0.22
	sun.shadow_normal_bias = 2.6
	sun.shadow_bias = 0.12
	sun.shadow_blur = 1.4
	add_child(sun)
	_sun = sun


# --- Truemmerfeld --------------------------------------------------------------------------------------------

func _space() -> void:
	var keep := ship_box.grow(9.0).merge(AABB(Vector3(-6, -6, -56), Vector3(30, 20, 90)))
	var n := 0
	# grosse Brocken mit echter Kollision
	for k in 200:
		if n >= 16 or not has_mesh("asteroid_1"):
			break
		var d := Vector3(rng.randfn(), rng.randfn() * 0.6, rng.randfn()).normalized()
		var at := Vector3(6, 4, -12) + d * rng.randf_range(38, 105)
		var s := rng.randf_range(0.7, 2.4)
		if keep.grow(s * 8.0).has_point(at) or at.distance_to(Hideout.AT) < 24.0 + s * 8.0 or Hideout.TRACT.grow(6.0 + s * 8.0).has_point(at - Hideout.AT) or _on_lane(at, s * 7.5):
			continue
		n += 1
		var b := StaticBody3D.new()
		b.collision_layer = Player.LAYER_WORLD
		b.collision_mask = 0
		var id := "asteroid_%d" % (n % 6 + 1)
		var c := CollisionShape3D.new()
		var sh: ConcavePolygonShape3D = (load("res://assets/meshes/%s_form.res" % id) as ConcavePolygonShape3D).duplicate()
		var f := sh.get_faces()
		for i in f.size():
			f[i] *= s
		sh.set_faces(f)
		c.shape = sh
		b.add_child(c)
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % id)
		m.scale = Vector3.ONE * s
		m.material_override = Look.variant(0.22, 0.35, 0.0)
		b.add_child(m)
		b.transform = Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU), at)
		b.set_meta("draussen", true)
		add_child(b)
	# mittlere und kleine Brocken, abgerissene Schiffsteile: frei treibend und anstossbar
	for k in 34:
		var id: String = ["brocken_%d" % (k % 5 + 1), "splitter_%d" % (k % 4 + 1), "truemmer_%d" % (k % 5 + 1)][k % 3]
		if not has_mesh(id):
			continue
		var at := Vector3(-24, 1, 2) + Vector3(rng.randfn() * 9, rng.randfn() * 6, rng.randfn() * 16)
		if ship_box.grow(2.5).has_point(at) or at.distance_to(Hideout.AT) < 20.0 or Hideout.TRACT.grow(3.0).has_point(at - Hideout.AT):
			continue
		var names := {"b": "Asteroidenbrocken", "s": "Gesteinssplitter", "t": "Wrackteil"}
		var kg: float = {"b": 900.0, "s": 16.0, "t": 140.0}[id[0]]
		var l := Loot.make(id, names[id[0]], kg, {"b": 0, "s": 3, "t": 45}[id[0]], "Treibt im Friedhof.")
		l.is_module = true
		l.position = at
		l.rotation = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
		l.linear_velocity = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.07
		l.angular_velocity = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.05
		add_child(l)
	# ferner Guertel als Instanzen
	for v in 3:
		var src := "splitter_%d" % (v + 1)
		if not has_mesh(src):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = load("res://assets/meshes/%s.res" % src)
		mm.instance_count = 230
		for k in 230:
			var a := rng.randf() * TAU
			var r := rng.randf_range(120, 420)
			var at := Vector3(cos(a) * r, rng.randfn() * 22.0 + sin(a) * r * 0.22, sin(a) * r)
			mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU).scaled(Vector3.ONE * (3.0 + pow(rng.randf(), 5.0) * 42.0)), at))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Look.variant(0.4, 0.35, 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("draussen", true)
		add_child(mi)


# --- Laufend ------------------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_tick += 1
	Forces.clock += dt
	for l in Loot.all:
		if l.freeze:
			continue
		if l.sleeping and (_tick + l.get_index()) % 30 != 0:
			continue
		var schnell := l.linear_velocity.length_squared() > l.flink
		if schnell != l.continuous_cd: # duenne, schnelle Stuecke rutschten sonst durch Waende. Fuer alle waere es zu teuer
			l.continuous_cd = schnell
		var a := Forces.accel_at(l.global_position)
		if a.length_squared() > 0.01:
			l.apply_central_force(a * l.mass)
		if l.vent.length_squared() > 1.0: # austretendes Gas schiebt das Teil an
			l.apply_central_force(l.global_basis * l.vent)
			l.vent = l.vent.lerp(Vector3.ZERO, dt * 0.7)


## Einfache unsichtbare Flaechen werfen den Sonnenschatten. Nach einem Schnitt faellt Licht durchs Loch.
var _shades := {}
var _shade_mat: StandardMaterial3D


func _shadow_walls() -> void:
	_shade_mat = StandardMaterial3D.new()
	_shade_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for w in walls:
		if w.ship == null and not _shades.has(w.cell):
			var m := MeshInstance3D.new()
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			m.material_override = _shade_mat
			m.set_meta("sonne", true)
			add_child(m)
			_shades[w.cell] = m
			shade(w.cell)


func shade(cell: String) -> void:
	if not _shades.has(cell):
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for w in walls:
		if w.cell != cell:
			continue
		for z: Array in w.area():
			for i: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(w.frame * Vector3(z[i].x, z[i].y, -0.1))
	(_shades[cell] as MeshInstance3D).mesh = st.commit()
	_block(cell)


## Dieselben Flaechen verdecken alles, was dahinter liegt: es wird gar nicht erst gezeichnet.
var _blinds := {}


func _block(cell: String) -> void:
	if not _blinds.has(cell):
		var n := OccluderInstance3D.new()
		n.occluder = ArrayOccluder3D.new()
		add_child(n)
		_blinds[cell] = n
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for w in walls:
		if w.cell != cell:
			continue
		for z: Array in w.area():
			var o := v.size()
			for i in 4:
				v.push_back(w.frame * Vector3(z[i].x, z[i].y, -0.1))
			ix.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	(_blinds[cell].occluder as ArrayOccluder3D).set_arrays(v, ix)


func _process(_dt: float) -> void:
	_frame += 1
	sight.update(get_viewport().get_camera_3d().global_position)
	sight.update_loot(_frame)
	for o in flicker:
		if randf() < 0.05 and o.get_meta("an", true):
			o.light_energy = float(o.get_meta("e")) * (randf_range(0.15, 0.5) if randf() < 0.3 else randf_range(0.85, 1.05))

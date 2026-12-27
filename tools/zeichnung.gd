extends SceneTree
## Risszeichnungen: baut die Schiffe genau wie im Spiel (Werft), bricht sie auf und gibt Farbe, Normalen und Tiefe
## fuer tools/zeichnung.py aus.   godot --path . -s tools/zeichnung.gd -- blatt1|blatt2|blatt3|blatt4|blatt5 [Massstab] [ansicht ...]

const OUT := ".tmp/zeichnung/"
const STAHL := Bauplan.STAHL
const ORANGE := Bauplan.ORANGE
const WAND := Color("9aa5a6")
const SKIN := Color("b9c1bd")
const INNEN := {"reaktor": ["b7d3d1", "8fb0b0"], "gang": ["d5d8d2", "a9afaa"], "laderaum": ["cfd3c2", "a9af9a"], "kabine": ["ecdcbc", "c9a97c"], "crew": ["ecdcbc", "bda483"], "schiff": ["dfe3dd", "9fb0b5"], "lager": ["d3d6c6", "a3a78f"], "schacht": ["c6ccd0", "98a3a8"], "tuer": ["8d999d", "7d898d"]}
## Ansicht: [Schiff, Blickziel (x, y, s), Pixel je Meter, Breite, Hoehe, Art]
const BLATT := {
	"blatt1": {"schiff": ["bauart_a", Vector3(0, 1.8, 33.0), 60.0, 4720, 2260, "riss"], "quer": ["bauart_a", Vector3(0, 0, 43), 66.0, 1180, 900, "quer"], "detail": ["", Vector3(0, 2.3, 0), 128.0, 760, 1180, "detail"]},
	"blatt2": {"traeger": ["traeger", Vector3(0, 0.6, 30), 36.0, 2340, 1060, "riss"], "tanker": ["tanker", Vector3(0, 0.9, 26), 36.0, 2080, 960, "riss"], "bergung": ["bergung", Vector3(0, 1.2, 18.8), 36.0, 1600, 900, "riss"],
		"vermesser": ["vermesser", Vector3(0, 0.9, 9.6), 60.0, 1600, 940, "riss"], "geologe": ["geologe", Vector3(0, 1.0, 11.0), 60.0, 1640, 1120, "riss"], "labor": ["labor", Vector3(0, 0.6, 13.8), 60.0, 2060, 1060, "riss"]},
	"blatt3": {"grube": ["bb_grube", Vector3(0, 1.0, 30.0), 72.0, 4820, 2300, "riss"], "module": ["", Vector3.ZERO, 128.0, 4776, 1130, "module"]},
	"blatt4": {"spaeher": ["bb_spaeher", Vector3(0, 0.6, 8.6), 58.0, 1500, 900, "riss"], "hauer": ["bb_hauer", Vector3(0, 0.6, 18.6), 42.0, 2000, 1160, "riss"], "schuett": ["bb_schuett", Vector3(0, 1.0, 27.0), 38.0, 2500, 1160, "riss"],
		"werfter": ["bb_werfter", Vector3(0, 0.6, 17.0), 42.0, 1800, 960, "riss"], "sprenger": ["bb_sprenger", Vector3(0, 0.3, 7.2), 58.0, 1300, 860, "riss"]},
	"blatt5": {"packesel": ["kb_packesel", Vector3(0, 0.4, 11.0), 74.0, 2000, 1050, "riss"], "greifer": ["kb_greifer", Vector3(0, 3.0, 9.0), 66.0, 1800, 1500, "riss"], "flicker": ["kb_flicker", Vector3(0, 0.2, 7.6), 88.0, 1500, 980, "riss"],
		"schlepper": ["kb_schlepper", Vector3(0, 0.4, 6.5), 74.0, 1200, 900, "riss"], "karren": ["kb_karren", Vector3(0, 0.2, 7.0), 88.0, 1400, 940, "riss"], "geruest": ["kb_geruest", Vector3(0, 0.4, 6.0), 88.0, 1400, 980, "riss"]},
	"blatt6": {"rohrlader": ["kb_rohrlader", Vector3(0, 0.6, 8.4), 100.0, 2100, 1300, "riss"], "kaefer": ["kb_kaefer", Vector3(0, 1.0, 5.5), 130.0, 1700, 1300, "riss"], "mastkahn": ["kb_mastkahn", Vector3(0, 1.0, 6.3), 118.0, 1800, 1300, "riss"]},
	"blatt7": {"yacht": ["lx_yacht", Vector3(0, 0.2, 13.0), 124.0, 3900, 2100, "riss"]},
	"blatt8": {"alteisen": ["hd_alteisen", Vector3(0, 0.4, 17.0), 70.0, 2800, 1500, "riss"], "kolonial": ["hd_kolonial", Vector3(0, 0.4, 12.0), 74.0, 2100, 1300, "riss"]}}
## Schiffsmarder zum Groessenvergleich: Ort, Drehung um y, Neigung
const MARDER := {"bauart_a": [[Vector3(1.75, 0.45, 45.9), 0.0, -0.05], [Vector3(0.6, -1.2, 26.2), 0.5, 0.25], [Vector3(-0.2, 2.5, 55.6), -0.9, 0.3]], "tanker": [[Vector3(1.2, 6.9, 30), 0.3, 0.1]], "traeger": [[Vector3(2.3, 2.6, 30.5), 0.2, 0.2]], "bergung": [[Vector3(1.2, 1.4, 21.4), 0.9, 0.2]],
	"vermesser": [[Vector3(0.2, -0.2, 8.4), 0.4, 0.1]], "geologe": [[Vector3(0.4, 0.4, 14.2), 0.5, 0.1]], "labor": [[Vector3(0.4, 0.2, 14.0), 0.4, 0.1]],
	"bb_grube": [[Vector3(-1.4, 1.2, 15.0), 0.6, 0.2], [Vector3(-1.4, -2.4, 45.2), 0.9, 0.1], [Vector3(-1.6, 1.9, 40.2), -0.5, 0.2]], "bb_spaeher": [[Vector3(0.0, 0.1, 6.4), 0.5, 0.1]], "bb_hauer": [[Vector3(-1.0, -1.8, 24.0), 0.4, 0.1]],
	"bb_schuett": [[Vector3(2.3, 7.2, 24.0), 0.3, 0.1], [Vector3(-0.4, -2.0, 47.4), 0.6, 0.1]], "bb_werfter": [[Vector3(1.0, 2.0, 17.6), 0.5, 0.2]], "bb_sprenger": [[Vector3(0.2, 0.2, 6.6), 0.5, 0.1]],
	"kb_packesel": [[Vector3(0.0, -0.3, 16.0), 0.4, 0.1]], "kb_karren": [[Vector3(0.0, -0.3, 10.2), 0.4, 0.1]], "kb_flicker": [[Vector3(0.0, -0.3, 11.0), 0.4, 0.1]], "kb_greifer": [[Vector3(0.0, -0.3, 13.0), 0.4, 0.1]], "kb_geruest": [[Vector3(0.0, -0.3, 9.6), 0.4, 0.1]], "kb_schlepper": [[Vector3(0.0, -0.3, 8.0), 0.4, 0.1]], "lx_yacht": [[Vector3(0.9, -1.4, 19.4), 0.3, 0.1]], "hd_alteisen": [[Vector3(0.0, -1.0, 31.0), 0.4, 0.1]], "hd_kolonial": [[Vector3(0.0, -1.0, 19.8), 0.4, 0.1]]}

var world: Node3D
var vp: SubViewport
var cam: Camera3D
var mats: Array[ShaderMaterial] = []
var shader: Shader
var next_id := 1
var marks := {}
var res := 0.35
var plan: Bauplan
var verdeckt: Array[Node3D] = []     ## nur im Querschnitt zu sehen


func mat(c: Color, bruch := 0, eigen := 0.0, feld := 0.0, fein := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	next_id += 1
	for q: Array in [["farbe", c], ["bruch", bruch], ["eigen", eigen], ["feld", feld], ["kennung", float(next_id % 990 + (1010 if fein else 1))]]:
		m.set_shader_parameter(q[0], q[1])
	if plan:
		var b: Array = plan.d.bruch
		var f := plan.form((float(b[0]) + float(b[1])) * 0.5)
		m.set_shader_parameter("ebene", float(plan.d.ebene))
		m.set_shader_parameter("mitte", plan.mitte)
		m.set_shader_parameter("halb", Vector2(f[0], f[1]))
		m.set_shader_parameter("loch", Vector4(b[0], b[1], b[2] if b.size() > 2 else b[0] + f[1] * 0.45, b[3] if b.size() > 3 else b[1] - f[1] * 0.45))
	mats.push_back(m)
	return m


func show(mesh: Mesh, m: ShaderMaterial, xf := Transform3D.IDENTITY) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.material_override = m
	i.transform = xf
	world.add_child(i)
	return i


# --- Schiff aus dem Spiel uebernehmen ----------------------------------------------------------------

## Liegt dieser Punkt der Aussenhaut im aufgebrochenen Bereich?
func _offen(at: Vector3) -> bool:
	var b: Array = plan.d.bruch
	var s := plan.mitte - at.z
	var f := plan.form((float(b[0]) + float(b[1])) * 0.5)
	return at.x > -0.02 * f[0] and s > float(b[0]) and s < float(b[1])


func schiff(id: String) -> void:
	for c in world.get_children():
		if c is MeshInstance3D:
			c.queue_free()
	mats.clear()
	verdeckt.clear()
	marks.clear()
	next_id = 1
	var w := Werft.new()
	w.schiff = id
	var bau := SubViewport.new()
	bau.own_world_3d = true
	root.add_child(bau)
	w.process_mode = Node.PROCESS_MODE_DISABLED
	bau.add_child(w)
	while w.build_ms == 0:
		await process_frame
	plan = w.plan
	for n in w.get_children():
		_teil(w, n)
	if w.kran:
		for n in w.kran.arm.parts:
			_teil(w, n)
	_raeume(w)
	for q: Array in MARDER.get(id, []):
		marten(Transform3D(Basis(Vector3.UP, q[1]) * Basis(Vector3.RIGHT, q[2]), plan.p(q[0].x, q[0].y, q[0].z)))
	Loot.all.clear()
	Cable.all.clear()
	bau.queue_free()


func _teil(w: Werft, n: Node) -> void:
	var mi: MeshInstance3D = null
	if n is Loot:
		if not (n as Loot).freeze:
			return
		mi = (n as Loot).mesh_i
	elif n is MeshInstance3D and w.brackets.any(func(q: Dictionary) -> bool: return q.node == n):
		mi = n
	elif n is Node3D and n.has_meta("was"):
		mi = n.get_child(n.get_child_count() - 1) as MeshInstance3D
	if mi == null or mi.mesh == null:
		return
	var was := String(n.get_meta("was", ""))
	var raum := String(n.get_meta("raum", ""))
	var xf := mi.global_transform
	var mitte := xf * mi.mesh.get_aabb().get_center()
	var bruch := 1
	if was in ["spant", "decktraeger", "laengstraeger"]:
		bruch = 3
	elif was in ["huellenfeld", "kappe", "s_scheibe"]:
		bruch = 2
	elif was != "buchtdeck" and was != "lb_antennenring": # der Ring wird mit aufgeschnitten
		bruch = 0 # Einrichtung bleibt ganz: links der Schnittebene sichtbar, rechts davon weg
	var fein: bool = mi.mesh.get_aabb().get_longest_axis_size() < 2.7 and bruch < 2
	var c := Color("33464f") if was == "s_scheibe" else Color("a9b1b0")
	var i := show(mi.mesh, mat(c, bruch, 0.0 if was == "s_scheibe" else 1.0, 0.0, fein), xf)
	var frei := false # steht in einer offenen Bucht oder im offenen Gerippe
	for q: Array in plan.d.get("offen", []):
		frei = frei or plan.mitte - mitte.z > float(q[0]) - 0.5 and plan.mitte - mitte.z < float(q[1]) + 0.5
	if raum == "#haut" and bruch == 0 and not frei and _offen(mitte) and absf(mitte.x) < plan.form(plan.mitte - mitte.z)[0] + 0.7 and mitte.y < plan.form(plan.mitte - mitte.z)[1] + 0.9:
		verdeckt.push_back(i) # sass auf einem Feld, das hier fehlt
	elif bruch == 0 and raum != "#haut" and mitte.x > float(plan.d.ebene) - 0.05 and not (frei and raum == "zw" and was != "raumhalter"):
		verdeckt.push_back(i)


## Waende als volle Platten, damit der Schnitt durch sie sichtbar wird.
func _raeume(w: Werft) -> void:
	var innen: Array[Builder.Cell] = []
	for c in w.cells:
		if not c.frei:
			innen.push_back(c)
	var none: Array[Builder.Cell] = []
	for c in innen:
		var farben: Array = INNEN.get(c.style, INNEN.gang)
		var dick := 0.2
		for q: Array in plan.d.kaesten: # Wandstaerke wie im Bauplan
			var k := plan.box(q)
			if k.grow(0.01).encloses(c.box):
				dick = clampf(k.end.x - c.box.end.x, 0.1, 0.3)
		for f: Dictionary in Builder.faces(innen, c, none):
			for lay: Array in [[0.0, 0.055, Color(farben[1] if f.a == 1 and f.s < 0.0 else farben[0])], [0.061, dick, WAND]]:
				var sz := Vector3.ZERO
				var at := Vector3.ZERO
				var r: Rect2 = f.rect
				sz[f.a] = lay[1] - lay[0]
				sz[(f.a + 1) % 3] = r.size.x
				sz[(f.a + 2) % 3] = r.size.y
				at[f.a] = f.plane + f.s * (lay[0] + lay[1]) * 0.5
				at[(f.a + 1) % 3] = r.get_center().x
				at[(f.a + 2) % 3] = r.get_center().y
				var b := BoxMesh.new()
				b.size = sz
				show(b, mat(lay[2], 1, 0.0, 1.2 if lay[0] == 0.0 else 0.0), Transform3D(Basis.IDENTITY, at))
	# Rahmen um jeden Kasten, damit er als eigenes Stueck lesbar bleibt
	for q: Array in plan.d.kaesten:
		var b := plan.box(q)
		var d := 0.2 if b.size.x > 4.0 else 0.12
		if b.size.z < 1.0:
			continue
		for y: float in [b.position.y, b.end.y]:
			for z: float in [b.position.z, b.end.z]:
				_kante(Vector3(b.size.x + d, d, d), Vector3(b.get_center().x, y, z))
			for x: float in [b.position.x, b.end.x]:
				_kante(Vector3(d, d, b.size.z), Vector3(x, y, b.get_center().z))
		for x: float in [b.position.x, b.end.x]:
			for z: float in [b.position.z, b.end.z]:
				_kante(Vector3(d, b.size.y, d), Vector3(x, b.get_center().y, z))
	for q: Array in plan.d.raeume:
		var b := plan.box(q, 2)
		marks[q[0]] = Vector3(float(plan.d.ebene), b.end.y - 0.55 * b.size.y / 3.0, b.end.z - minf(0.62, b.size.z * 0.2))
	for q: Array in plan.d.get("marken", []): # einzelne Geraete, siehe plan_bergbau.py. Gleiche teilen sich die erste Nummer
		if not marks.has(q[0]):
			marks[q[0]] = plan.p(q[1], q[2], q[3])


func _kante(size: Vector3, at: Vector3) -> void:
	var b := BoxMesh.new()
	b.size = size
	show(b, mat(Color("6f7d82"), 1), Transform3D(Basis.IDENTITY, at))


## Schiffsmarder als Massstab. Koerper zeigt nach -Z.
func marten(xf: Transform3D, bend := 0.0) -> void:
	var q := Figure.parts()
	var m := mat(Color.WHITE, 0, 1.0, 0.0, true)
	var add := func(key: String, t: Transform3D) -> void:
		show(q[key], m, xf * t)
	add.call("chest", Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.28)))
	add.call("waist", Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	add.call("pelvis", Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.22)))
	add.call("neck", Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(0, 0.07, -0.55)))
	var head := Transform3D(Basis(Vector3.RIGHT, 0.15) * Basis(Vector3.UP, -0.5), Vector3(0, 0.15, -0.68))
	add.call("head", head)
	add.call("ear_l", head * Transform3D(Basis.IDENTITY, Vector3(-0.065, 0.075, 0.0)))
	add.call("ear_r", head * Transform3D(Basis.IDENTITY, Vector3(0.065, 0.075, 0.0)))
	for k in 4:
		var s := -1.0 if k % 2 == 0 else 1.0
		var fore := k < 2
		var l := 0.34 if fore else 0.38
		var a := Vector3(s * 0.16, -0.05, -0.38) if fore else Vector3(s * 0.13, -0.04, 0.27)
		var swing := (0.9 if s > 0.0 else -0.2) if fore else (0.7 if s < 0.0 else -0.5)
		var b1 := Basis(Vector3.RIGHT, swing + bend)
		var b2 := Basis(Vector3.RIGHT, swing + bend + (0.7 if fore else -0.9))
		var r := "_l" if s < 0.0 else "_r"
		add.call(("arm" if fore else "thigh") + r, Transform3D(b1, a))
		var e := a + b1 * Vector3(0, -l, 0)
		add.call(("forearm_l" if s < 0.0 else "forearm_r") if fore else "shin" + r, Transform3D(b2, e))
		add.call(("hand_" if fore else "foot_") + ("l" if s < 0.0 else "r"), Transform3D(Basis(Vector3.RIGHT, -0.3), e + b2 * Vector3(0, -l, 0)))
	var t := MeshKit.new()
	t.mat(Figure.FUR).tube(MeshKit.smooth_points(PackedVector3Array([Vector3(0, 0.03, 0.4), Vector3(0, 0.1, 0.62), Vector3(0.03, 0.2, 0.86), Vector3(0.06, 0.2, 1.1), Vector3(0.05, 0.1, 1.3)]), 6), 0.075, 12)
	show(t.commit(), m, xf)


# --- Anschluss, auseinandergezogen -----------------------------------------------------------------

const ECK := Vector3(300, 0, 0)


func detail() -> void:
	var y := 0.0
	var put := func(size: Vector3, at: Vector3, c: Color, feld := 0.0) -> void:
		var b := BoxMesh.new()
		b.size = size
		show(b, mat(c, 0, 0.0, feld), Transform3D(Basis.IDENTITY, ECK + at))
	# Raumecke
	put.call(Vector3(3.2, 0.1, 3.2), Vector3(0, y, 0), WAND)
	put.call(Vector3(3.2, 0.06, 3.2), Vector3(0, y - 0.09, 0), Color("ecdcbc"))
	put.call(Vector3(0.22, 0.22, 3.42), Vector3(1.6, y, 0), Color("6f7d82"))
	put.call(Vector3(3.2, 0.22, 0.22), Vector3(-0.1, y, -1.6), Color("6f7d82"))
	put.call(Vector3(0.1, 1.0, 3.2), Vector3(1.6, y - 0.6, 0), WAND)
	put.call(Vector3(3.1, 1.0, 0.1), Vector3(-0.1, y - 0.6, -1.6), WAND)
	marks["d_raum"] = ECK + Vector3(1.6, y - 0.55, 0.6)
	# Leitungen laufen neben der Halterung
	for q: Array in [[0.85, Color("2f7fb5"), 0.12], [1.15, Color("d9a92e"), 0.09]]:
		var k := MeshKit.new()
		k.tube(PackedVector3Array([ECK + Vector3(q[0], 0.75, -1.9), ECK + Vector3(q[0], 0.75, 1.9)]), q[2], 16)
		show(k.commit(), mat(q[1]))
	marks["d_leitung"] = ECK + Vector3(1.15, 0.75, 1.2)
	# Halterung
	var h := MeshKit.new()
	h.box(Vector3(0.9, 0.1, 0.9), 0.015, Vector3(0, 0.05, 0)).box(Vector3(0.74, 0.1, 0.74), 0.015, Vector3(0, 1.1, 0))
	h.push(Vector3(0, 0.57, 0)).cyl(0.16, 1.0, 20).pop().push(Vector3(0, 0.57, 0)).cyl(0.28, 0.36, 20).pop()
	for a in 4:
		var d := Vector2.from_angle(TAU * (a + 0.5) / 4.0) * 0.5
		h.push(Vector3(d.x, 0.12, d.y)).cyl(0.05, 0.06, 6).pop()
	show(h.commit(), mat(ORANGE), Transform3D(Basis.IDENTITY, ECK + Vector3(0, 1.25, 0)))
	marks["d_halter"] = ECK + Vector3(0.37, 2.35, 0.2)
	# Spant
	put.call(Vector3(3.6, 0.1, 0.5), Vector3(0, 3.35, 0), STAHL)
	put.call(Vector3(3.6, 0.6, 0.14), Vector3(0, 3.7, 0), STAHL)
	put.call(Vector3(3.6, 0.08, 0.5), Vector3(0, 4.04, 0), STAHL)
	marks["d_spant"] = ECK + Vector3(1.8, 3.7, 0)
	# Huellenfelder
	for i in 2:
		put.call(Vector3(3.6, 0.14, 1.9), Vector3(0, 5.2, -0.98 + i * 1.96), SKIN)
		put.call(Vector3(3.0, 0.05, 1.3), Vector3(0, 5.29, -0.98 + i * 1.96), SKIN.darkened(0.12))
	marks["d_huelle"] = ECK + Vector3(1.8, 5.2, 0.9)
	for i in 5: # Achse
		marks["d_achse%d" % i] = ECK + Vector3(0, [0.05, 1.25, 2.4, 3.3, 5.35][i], 0)
	marks["d_achse2b"] = ECK + Vector3(0, 4.08, 0)
	marks["d_achse4a"] = ECK + Vector3(0, 5.13, 0)


# --- Die 18 Bordgeraete einzeln, je Reihe neun -----------------------------------------------------------

const MODUL_BLICK := Vector3(0.62, 0.42, -0.95)
const MODULE := ["nm_zerfallsbatterie", "nm_kondensator", "nm_sicherung", "nm_umschalter", "nm_zeitschaltuhr", "nm_waermepumpe", "nm_klappradiator", "nm_kreisel", "nm_radar",
	"nm_magnetgreifer", "nm_sortierer", "nm_teiledrucker", "nm_drohnenbucht", "nm_co2filter", "nm_sauerstofferzeuger", "nm_loeschanlage", "nm_zuggeraet", "nm_prallschild"]


func module() -> void:
	var b := Basis.looking_at(-MODUL_BLICK.normalized(), Vector3.UP)
	for k in MODULE.size():
		var teile := [[MODULE[k], Transform3D.IDENTITY]]
		match MODULE[k]:
			"nm_klappradiator":
				for i in 2:
					teile.push_back(["nm_radiatorlamelle", Bordgeraete._lamelle(i, 1.0)])
			"nm_kreisel":
				teile.push_back(["nm_kreiselrad", Transform3D.IDENTITY])
			"nm_radar":
				teile.push_back(["nm_radarbalken", Transform3D(Basis(Vector3.UP, 0.5), Vector3(0, 0.7, 0))])
			"nm_drohnenbucht":
				teile.push_back(["nm_flickdrohne", Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.1, 0.75, -0.25))])
			"nm_teiledrucker":
				teile.push_back(["nm_druckkopf", Transform3D(Basis.IDENTITY, Vector3(0, 0.42, -0.05))])
		var kiste := AABB()
		for q: Array in teile: # Umriss im Bild, damit alle gleich gross erscheinen
			var m: Mesh = load("res://assets/meshes/%s.res" % q[0])
			var a := (Transform3D(b.inverse(), Vector3.ZERO) * (q[1] as Transform3D)) * m.get_aabb()
			kiste = a if kiste.size == Vector3.ZERO else kiste.merge(a)
		var g := minf(2.75 / kiste.size.x, 2.45 / kiste.size.y)
		var o := ECK + b.x * (k % 9 - 4) * 4.14 + b.y * (3.05 if k < 9 else -1.4)
		for q: Array in teile:
			show(load("res://assets/meshes/%s.res" % q[0]), mat(Color.WHITE, 0, 1.0, 0.0, true), Transform3D(Basis.from_scale(Vector3.ONE * g), o - b * kiste.get_center() * g) * (q[1] as Transform3D))
		marks[MODULE[k]] = o


# --- Ausgabe --------------------------------------------------------------------------------------------

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var blatt: String = a[0]
	if a.size() > 1:
		res = float(a[1])
	DirAccess.make_dir_recursive_absolute(OUT)
	shader = load("res://tools/zeichnung.gdshader")
	root.add_child(Fx.new())
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.use_hdr_2d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.positional_shadow_atlas_size = 0
	root.add_child(vp)
	world = Node3D.new()
	vp.add_child(world)
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.5
	cam.far = 380.0
	world.add_child(cam)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.86, 0.93, 1.0)
	e.ambient_light_energy = 0.62
	e.ssao_enabled = true
	e.ssao_radius = 1.3 if blatt in ["blatt1", "blatt3"] else 0.8
	e.ssao_intensity = 2.6
	e.ssao_light_affect = 0.35
	cam.environment = e
	for q: Array in [[Vector3(0.62, 0.78, -0.12), 0.95, true], [Vector3(0.5, 0.15, -0.85), 0.32, false]]:
		var l := DirectionalLight3D.new()
		world.add_child(l)
		l.look_at_from_position(q[0], Vector3.ZERO)
		l.light_energy = q[1]
		l.shadow_enabled = q[2]
		l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		l.directional_shadow_max_distance = 300.0
		l.shadow_bias = 0.06
		l.shadow_normal_bias = 1.2
		l.shadow_blur = 1.6
	var alt: Dictionary = {}
	if FileAccess.file_exists(OUT + blatt + ".json"): # einzelne Ansichten neu zeichnen
		alt = JSON.parse_string(FileAccess.get_file_as_string(OUT + blatt + ".json"))
	var meta := {"massstab": res, "bilder": alt.get("bilder", {}) if a.size() > 2 else {}}
	var jetzt := "?"
	for n: String in BLATT[blatt]:
		if a.size() > 2 and not a.slice(2).has(n):
			continue
		var q: Array = BLATT[blatt][n]
		if q[0] != jetzt:
			jetzt = q[0]
			if jetzt == "":
				for c in world.get_children():
					if c is MeshInstance3D:
						c.queue_free()
				plan = null
				mats.clear()
				marks.clear()
				verdeckt.clear()
				if q[5] == "module":
					module()
				else:
					detail()
			else:
				await schiff(jetzt)
			for k in 3:
				await process_frame
		meta.bilder[n] = await _view(n, q)
	var f := FileAccess.open(OUT + blatt + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta))
	f.close()
	quit()


func _view(name_: String, v: Array) -> Dictionary:
	var yaw := deg_to_rad(27.0)
	var nick := deg_to_rad(17.5)
	var dir := Vector3(cos(nick) * cos(yaw), sin(nick), -cos(nick) * sin(yaw))
	if v[5] == "quer":
		dir = Vector3(0, 0, -1)
	elif v[5] == "module":
		dir = MODUL_BLICK.normalized()
	elif v[5] == "detail":
		dir = Vector3(cos(0.42) * cos(0.62), sin(0.42), -cos(0.42) * sin(0.62))
	var ziel: Vector3 = plan.p(v[1].x, v[1].y, v[1].z) if plan else ECK + (v[1] as Vector3)
	var b := Basis.looking_at(-dir, Vector3.UP)
	var w := int(v[3] * res) * 2
	var h := int(v[4] * res) * 2
	var ppm: float = v[2] * res * 2.0
	for x in verdeckt:
		x.visible = v[5] == "quer"
	var rand := 24
	var nx := ceili(w / 2400.0)
	var ny := ceili(h / 1700.0)
	var tw := ceili(w * 0.5 / nx) * 2
	var th := ceili(h * 0.5 / ny) * 2
	vp.size = Vector2i(tw + rand * 2, th + rand * 2)
	cam.size = vp.size.y / ppm
	for m in mats:
		m.set_shader_parameter("quer", v[5] == "quer")
		m.set_shader_parameter("quer_z", plan.p(0, 0, 43.2).z if plan else 0.0)
	for tx in nx:
		for ty in ny:
			var o := Vector3((tw * (tx + 0.5) - w * 0.5) / ppm, (h * 0.5 - th * (ty + 0.5)) / ppm, 0)
			cam.transform = Transform3D(b, ziel + b * o + dir * 150.0)
			for k in 3:
				for m in mats:
					m.set_shader_parameter("durchgang", k)
				for i in 4:
					await process_frame
				var img := vp.get_texture().get_image()
				img.convert(Image.FORMAT_RGBAH)
				var f := FileAccess.open(OUT + "%s_%d_%d_%d.bin" % [name_, k, tx, ty], FileAccess.WRITE)
				f.store_buffer(img.get_data())
				f.close()
	var at := {}
	for key: String in marks:
		var q := b.inverse() * ((marks[key] as Vector3) - ziel)
		at[key] = [(q.x * ppm + w * 0.5) / 2.0, (h * 0.5 - q.y * ppm) / 2.0]
	print("%s: %d x %d in %d Kacheln" % [name_, w, h, nx * ny])
	return {"w": w, "h": h, "nx": nx, "ny": ny, "tw": tw, "th": th, "rand": rand, "punkte": at}

extends SceneTree
## Sucht, was beim Zerschneiden doppelt erscheint. Aendert nichts.
##   godot --headless --path . -s tools/doppelsuche.gd -- ort=NAME [plan=NAME] | orbit ort=N | modelle     alles: bash tools/doppelsuche.sh
## WAND: ein Teil steckt im Material einer Raumwand, dort ist nichts ausgespart.   WANDWAND: zwei Waende im selben Raum.
## Netze und Lagen gehen nach .tmp/doppel, tools/doppelsuche.py sucht darin TEIL (steckt in einem anderen) und MODELL (doppelt in sich).
const PROBEN := 160
var m
var ort := ""
var netze := {}


func _initialize() -> void:
	var arg := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp/doppel"))
	if arg.has("modelle"):
		_modelle()
		quit()
		return
	var orbit := arg.has("orbit")
	m = load("res://orbit/orbit.tscn" if orbit else "res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 12:
		await physics_frame
	ort = "orbit" if orbit else (String(m.level.schiff) if m.level is Werft else "wrack")
	for a in arg:
		if a.begins_with("plan=") or orbit and a.begins_with("ort="):
			ort = ort + ":" + a.get_slice("=", 1)
	var alle := [] # [Name, Kasten, Netz, Lage]
	for s in m.level.cutter.fixed:
		if is_instance_valid(s.node):
			alle.push_back([String(s.node.get_meta("was", _netz(s.mi.mesh))), s.box, s.mi.mesh, s.mi.global_transform])
	for l in Loot.all:
		alle.push_back(["beute:" + l.id, l.mesh_i.global_transform * l.mesh_i.mesh.get_aabb(), l.mesh_i.mesh, l.mesh_i.global_transform])
	for q: Array in alle:
		if (q[1] as AABB).get_longest_axis_size() >= 0.08:
			_in_wand(q)
	_wandpaare()
	_ausgeben(alle)
	print("== %s: %d Teile, %d Waende" % [ort, alle.size(), m.level.walls.size()])
	quit()


static func _netz(x: Mesh) -> String:
	return x.resource_path.get_file().trim_suffix(".res") if x.resource_path != "" else "gebaut"


static func _s(v: Vector3) -> String:
	return "%.2f %.2f %.2f" % [v.x, v.y, v.z]


## Gleichmaessig verteilte Punkte auf der Oberflaeche, im Netz gemerkt
func _punkte(x: Mesh) -> PackedVector3Array:
	if netze.has(x):
		return netze[x]
	var f := x.get_faces()
	var summe := PackedFloat32Array()
	var ganz := 0.0
	for t in range(0, f.size(), 3):
		ganz += (f[t + 1] - f[t]).cross(f[t + 2] - f[t]).length()
		summe.push_back(ganz)
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 5
	var aus := PackedVector3Array()
	if ganz > 0.0:
		for i in PROBEN:
			var t := mini(summe.bsearch(zufall.randf() * ganz), summe.size() - 1) * 3
			var u := sqrt(zufall.randf())
			var v := zufall.randf()
			aus.push_back(f[t] * (1.0 - u) + f[t + 1] * u * (1.0 - v) + f[t + 2] * u * v)
	netze[x] = aus
	return aus


## Wirkliche Tiefe des Wandnetzes, ohne Rippen
func _dick(w: Wall) -> float:
	return minf(0.2, -(w.frame.affine_inverse() * w.mi.mesh.get_aabb()).position.z)


func _in_wand(q: Array) -> void:
	var p: PackedVector3Array = (q[3] as Transform3D) * _punkte(q[2])
	if p.is_empty():
		return
	var kasten: AABB = q[1]
	for w: Wall in m.level.walls:
		var dicke := _dick(w)
		var k := w.inv * kasten
		if k.position.z > -0.01 or k.end.z < -dicke + 0.01:
			continue
		var drin := 0
		var tief := 0.0
		var vorn := false
		var hinten := false
		for x in p:
			var l := w.inv * x
			var auf := false
			for r in w.rects:
				if r.has_point(Vector2(l.x, l.y)):
					auf = true
					break
			if not auf:
				continue
			vorn = vorn or l.z > 0.0
			hinten = hinten or l.z < -dicke
			if l.z < -0.004 and l.z > -dicke:
				drin += 1
				tief = maxf(tief, -l.z)
		if drin * 100 >= PROBEN * 4 and tief > 0.03:
			print("WAND|%s|%s|%d|%.2f|%s|%s%s|%s|%s" % [ort, q[0], drin * 100 / PROBEN, tief, "durch" if vorn and hinten else ("vorn" if vorn else ("hinten" if hinten else "ganz drin")), w.cell, " aussen" if w.hull else "", _s(kasten.get_center()), _s(kasten.size)])


func _wandpaare() -> void:
	var ws: Array = m.level.walls
	for i in ws.size():
		for k in range(i + 1, ws.size()):
			var a: Wall = ws[i]
			var b: Wall = ws[k]
			var g := a.xf.basis.z.dot(b.xf.basis.z)
			if absf(g) < 0.99:
				continue
			var lage := a.inv * b.xf
			var d := lage.origin.z
			# Material von a: -Dicke bis 0. Material von b: je nach Richtung
			var von := d - _dick(b) if g > 0.0 else d
			var bis := d if g > 0.0 else d + _dick(b)
			var luft := maxf(von, -_dick(a)) - minf(bis, 0.0) # < 0: sie liegen ineinander
			if luft > 0.6 or (g > 0.0 and absf(d) < 0.001 and a.cell == b.cell and a.hull == b.hull):
				continue
			var flaeche := 0.0
			var wo := Vector2.ZERO
			for r in a.rects:
				for s in b.rects:
					var e0 := lage * Vector3(s.position.x, s.position.y, 0)
					var e1 := lage * Vector3(s.end.x, s.end.y, 0)
					var t := Rect2(minf(e0.x, e1.x), minf(e0.y, e1.y), absf(e1.x - e0.x), absf(e1.y - e0.y)).intersection(r)
					if t.get_area() > 0.02:
						flaeche += t.get_area()
						wo = t.get_center()
			if flaeche > 0.05:
				print("WANDWAND|%s|%s%s + %s%s|%s|%.3f|%.2f|%s" % [ort, a.cell, " aussen" if a.hull else "", b.cell, " aussen" if b.hull else "", "gleich gerichtet" if g > 0.0 else "Ruecken an Ruecken" if d < 0.0 else "einander zugewandt", luft, flaeche, _s(a.xf * Vector3(wo.x, wo.y, 0))])


## Netze und Lagen fuer tools/doppelsuche.py, das rechnet, was worin steckt
func _ausgeben(alle: Array) -> void:
	var nr := {}
	var zeilen := []
	var f := FileAccess.open("res://.tmp/doppel/%s.netze" % ort.replace(":", "_"), FileAccess.WRITE)
	for q: Array in alle:
		if (q[1] as AABB).get_longest_axis_size() < 0.08:
			continue
		if not nr.has(q[2]):
			nr[q[2]] = nr.size()
			_netz_schreiben(f, _netz(q[2]), (q[2] as Mesh).get_faces())
		var t: Transform3D = q[3]
		zeilen.push_back([q[0], nr[q[2]], [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]])
	f.close()
	FileAccess.open("res://.tmp/doppel/%s.json" % ort.replace(":", "_"), FileAccess.WRITE).store_string(JSON.stringify(zeilen))


static func _netz_schreiben(f: FileAccess, id: String, v: PackedVector3Array) -> void:
	f.store_pascal_string(id)
	f.store_32(v.size())
	f.store_buffer(v.to_byte_array())


func _modelle() -> void:
	var f := FileAccess.open("res://.tmp/doppel/modelle.netze", FileAccess.WRITE)
	for d in DirAccess.get_files_at("res://assets/meshes"):
		if d.ends_with(".res") and not d.contains("_form") and not d.ends_with("_schatten.res"):
			var x := load("res://assets/meshes/" + d) as Mesh
			if x:
				_netz_schreiben(f, d.trim_suffix(".res"), x.get_faces())
	print("== modelle")

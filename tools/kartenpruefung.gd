extends SceneTree
## Prueft einen Ort: Was steht doppelt, was kennt der Schneider nicht, was steckt fast ganz in etwas anderem?
##   godot --headless --path . -s tools/kartenpruefung.gd -- ort=NAME [plan=NAME]      alle Orte: bash tools/kartenpruefung.sh
## DOPPELT: gleiches Netz fast am gleichen Platz, oder zwei Teile mit gleichem Kasten.
## FREMD: sichtbar und fest, aber weder Wand noch Schneidteil noch Beute: Der Strahl geht hindurch oder prallt ab.
## INNEN: mindestens ein Drittel seiner Oberflaeche liegt in einem anderen Teil.
var m
var c: Cutter
var orte := ""


func _initialize() -> void:
	var orbit := OS.get_cmdline_user_args().has("orbit")
	m = load("res://orbit/orbit.tscn" if orbit else "res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 12:
		await physics_frame
	c = m.level.cutter
	orte = String(m.level.schiff) if m.level is Werft else ("orbit" if orbit else "wrack")
	var alle := []      # [Name, Kasten, Netz, Lage, Knoten]
	var bekannt := {}
	for s in c.fixed:
		if not is_instance_valid(s.node):
			continue
		bekannt[s.mi.get_instance_id()] = true
		alle.push_back([String(s.node.get_meta("was", "ohne Namen")), s.mi.global_transform * s.mi.mesh.get_aabb(), s.mi.mesh, s.mi.global_transform, s.node])
	for l in Loot.all:
		bekannt[l.mesh_i.get_instance_id()] = true
		alle.push_back([l.id, l.mesh_i.global_transform * l.mesh_i.mesh.get_aabb(), l.mesh_i.mesh, l.mesh_i.global_transform, l])
	for w in m.level.walls:
		bekannt[w.mi.get_instance_id()] = true
	for q: Dictionary in m.level.brackets:
		bekannt[q.node.get_instance_id()] = true
		alle.push_back(["halterung", q.node.global_transform * q.node.mesh.get_aabb(), q.node.mesh, q.node.global_transform, q.node])
	_doppelt(alle)
	alle.sort_custom(func(x: Array, y: Array) -> bool: return x[1].position.x < y[1].position.x)
	for i in alle.size():
		var a: AABB = alle[i][1]
		if a.get_longest_axis_size() < 0.08 or a.get_longest_axis_size() > 9.0:
			continue
		for k in range(i + 1, alle.size()):
			var b: AABB = alle[k][1]
			if b.position.x > a.end.x:
				break
			if b.get_longest_axis_size() >= 0.08 and b.get_longest_axis_size() < 9.0 and a.intersects(b):
				_innen(alle[i], alle[k])
	_fremd(bekannt, alle)
	print("== %s: %d Teile" % [orte, alle.size()])
	quit()


static func _netzname(x: Mesh) -> String:
	return x.resource_path.get_file().trim_suffix(".res") if x.resource_path != "" else "gebaut"


func _doppelt(alle: Array) -> void:
	var ort := {}
	for i in alle.size():
		var q: Array = alle[i]
		var a: AABB = q[1]
		if a.get_longest_axis_size() < 0.04:
			continue
		var key := (a.get_center() / 0.5).round()
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					for o: Array in ort.get(key + Vector3(dx, dy, dz), []):
						var b: AABB = o[1]
						var d := a.get_center().distance_to(b.get_center())
						var gleich: bool = q[2] == o[2] or _netzname(q[2]) != "gebaut" and _netzname(q[2]) == _netzname(o[2])
						var kasten := d < 0.03 and a.size.distance_to(b.size) < 0.03
						var fast: bool = gleich and d < minf(a.get_shortest_axis_size(), b.get_shortest_axis_size()) * 0.6 and a.size.distance_to(b.size) < a.size.length() * 0.35
						if kasten or fast:
							print("DOPPELT %s | %s + %s | Abstand %.3f | bei %s | %s | Raum %s/%s" % [orte, q[0], o[0], d, a.get_center().snapped(Vector3.ONE * 0.01), a.size.snapped(Vector3.ONE * 0.01), q[4].get_meta("raum", "-"), o[4].get_meta("raum", "-")])
		if not ort.has(key):
			ort[key] = []
		ort[key].push_back(q)


## Wie viel vom kleineren Teil steckt im groesseren? 60 Punkte seiner Oberflaeche, je zwei Strahlen, die beide sagen muessen: innen.
func _innen(q: Array, o: Array) -> void:
	var k: Array = q if (q[1] as AABB).get_volume() < (o[1] as AABB).get_volume() else o
	var g: Array = o if k == q else q
	var teil := (k[1] as AABB).intersection(g[1])
	if teil.get_volume() < (k[1] as AABB).get_volume() * 0.3 or String(k[0]) == "halterung" or String(g[0]) == "huellenfeld":
		return
	var f: PackedVector3Array = (g[3] as Transform3D) * (g[2] as Mesh).get_faces()
	var p: PackedVector3Array = (k[3] as Transform3D) * (k[2] as Mesh).get_faces()
	if f.size() > 90000 or p.is_empty():
		return
	var drin := 0
	var raster := RandomNumberGenerator.new()
	raster.seed = 5
	var summe := PackedFloat32Array()
	var ganz := 0.0
	for t in range(0, p.size(), 3):
		ganz += (p[t + 1] - p[t]).cross(p[t + 2] - p[t]).length()
		summe.push_back(ganz)
	for i in 60:
		var t := mini(summe.bsearch(raster.randf() * ganz), summe.size() - 1) * 3
		var von := (p[t] + p[t + 1] + p[t + 2]) / 3.0
		if not (g[1] as AABB).has_point(von):
			continue
		var beide := true
		for d: Vector3 in [Vector3(0.31, 0.83, 0.46), Vector3(-0.71, 0.29, -0.64)]:
			var zahl := 0
			for u in range(0, f.size(), 3):
				if Geometry3D.segment_intersects_triangle(von, von + d * 40.0, f[u], f[u + 1], f[u + 2]) != null:
					zahl += 1
			beide = beide and zahl % 2 == 1
		drin += int(beide)
	if drin >= 21:
		print("INNEN %s | %d %% von %s in %s | bei %s | %s | Raum %s" % [orte, drin * 100 / 60, k[0], g[0], (k[1] as AABB).get_center().snapped(Vector3.ONE * 0.01), (k[1] as AABB).size.snapped(Vector3.ONE * 0.01), k[4].get_meta("raum", "-")])


func _fremd(bekannt: Dictionary, _alle: Array) -> void:
	var zahl := {}
	for n: Node in m.level.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if bekannt.has(mi.get_instance_id()) or mi.mesh == null or not mi.visible or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		var weg := ""
		var x: Node = mi
		var egal := false
		while x and x != m.level:
			egal = egal or x is Cable or x is Loot or x is Seam or x.has_meta("buendel") or x is Forces or x is Scanner or x is Leck
			weg = "%s/%s" % [x.get_script().resource_path.get_file() if x.get_script() else x.get_class(), weg]
			x = x.get_parent()
		if egal or mi.has_meta("buendel"):
			continue
		var mat := mi.material_override if mi.material_override else (mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() else null)
		var licht := mat is StandardMaterial3D and ((mat as StandardMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED)
		var key := "%s | %s | %s%s" % [_netzname(mi.mesh), mi.mesh.get_class(), weg, " | Leuchtbild" if licht else ""]
		if not zahl.has(key):
			zahl[key] = [0, mi.global_position.snapped(Vector3.ONE * 0.1), (mi.global_transform * mi.get_aabb()).size.snapped(Vector3.ONE * 0.01), mi.get_parent().get_meta("was", mi.get_meta("was", ""))]
		zahl[key][0] += 1
	for k: String in zahl:
		print("FREMD %s | %d x %s | %s" % [orte, zahl[k][0], k, zahl[k].slice(1)])

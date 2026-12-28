extends SceneTree
## Aussenansicht jedes betretbaren Schiffs als ein Netz, dazu seine Masse. So zieht es im Orbit vorbei, bis man hinkommt (orbit/huelle.gd).
##   godot --headless --path . -s tools/huellen.gd [-- NAME ...]     nach jeder Aenderung an der Huelle eines Schiffs
const Main := preload("res://main.gd")
const KLEIN := 1.0            ## m: kleinere Teile sieht man aus der Ferne nicht
const DREIECKE := 110000      ## so viele behaelt ein Schiff hoechstens, die kleinsten Teile fallen zuerst weg. Verduennen zerreisst grosse Rundungen
const ORDNER := "res://assets/huellen/"


func _initialize() -> void:
	var liste := Array(OS.get_cmdline_user_args())
	if liste.is_empty():
		liste = Main.ORTE.filter(func(o: String) -> bool: return o != "orbit")
	await process_frame
	for o: String in liste:
		var l: Level = Level.new() if o == "wrack" else Neubau.new() if o.begins_with("neu_") else Pruefschiff.new() if Main._richtlinie(o) else Werft.new()
		if l is Werft:
			(l as Werft).schiff = o
		l.set_process(false)
		l.set_physics_process(false)
		root.add_child(l)
		_backen(l, o)
		l.free()
		for x: Loot in Loot.all.duplicate():
			if is_instance_valid(x):
				x.free()
		await process_frame
	quit()


static func _fels(n: Node) -> bool:
	return n is StaticBody3D and not n.has_meta("was") and n.get_children().any(func(c: Node) -> bool: return c is MeshInstance3D and (c as MeshInstance3D).mesh.resource_path.contains("asteroid_"))


func _backen(l: Level, o: String) -> void:
	var nach := {}
	var teile := [] # [Groesse, Netz, Flaeche, Stoff, Lage]
	for r: String in l.sight.things:
		if r != "" and r != "#haut" and not (l.sight.offen and r.begins_with("zw")):
			continue
		for n: Variant in l.sight.things[r]:
			if not is_instance_valid(n) or not n is Node3D or n is MultiMeshInstance3D or n is Cable or n is Ship:
				continue
			if _fels(n) and (n as Node3D).position.distance_to(Hideout.AT) > 5.0:
				continue
			for m: Node in [n] + (n as Node).find_children("*", "MeshInstance3D", true, false):
				if not m is MeshInstance3D or not (m as MeshInstance3D).mesh or not (m as MeshInstance3D).visible or m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
					continue
				var gross: float = ((m as Node3D).global_transform * (m.mesh as Mesh).get_aabb()).abs().size.length()
				if gross < KLEIN:
					continue
				for s in m.mesh.get_surface_count():
					var mat: Material = m.material_override if m.material_override else m.mesh.surface_get_material(s)
					teile.push_back([gross, m.mesh, s, mat, l.global_transform.affine_inverse() * (m as Node3D).global_transform])
	teile.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	var zahl := 0
	var grenze := 0.0
	for q: Array in teile:
		var a: Array = (q[1] as Mesh).surface_get_arrays(q[2])
		var n: int = (a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX]).size() / 3
		if zahl + n > DREIECKE and q[0] < 6.0:
			continue
		zahl += n
		grenze = q[0]
		if not nach.has(q[3]):
			nach[q[3]] = SurfaceTool.new()
		(nach[q[3]] as SurfaceTool).append_from(q[1], q[2], q[4])
	var im := ImporterMesh.new()
	var ecken := 0
	for mat: Material in nach:
		var roh: ArrayMesh = (nach[mat] as SurfaceTool).commit()
		if roh.get_surface_count() == 0:
			continue
		if (roh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as Variant) == null: # die Stufen brauchen eine Eckenliste
			(nach[mat] as SurfaceTool).index()
			roh = (nach[mat] as SurfaceTool).commit()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, roh.surface_get_arrays(0), [], {}, mat, "", roh.surface_get_format(0))
		ecken += roh.surface_get_array_len(0)
	im.generate_lods(60.0, 25.0, [])
	var netz: ArrayMesh = im.get_mesh()
	var kl := []
	for q in _teile(l): # je Rumpfteil ein Quader
		kl.push_back([q.position, q.size])
	netz.set_meta("teile", kl)
	var stoffe := [] # nur die Werte: Materialien lassen sich nicht im Hintergrund laden
	for k in netz.get_surface_count():
		stoffe.push_back(_werte(netz.surface_get_material(k)))
		netz.surface_set_material(k, null)
	netz.set_meta("stoffe", stoffe)
	ecken = 0
	for s in netz.get_surface_count():
		ecken += netz.surface_get_array_len(s)
	var fehler := ResourceSaver.save(netz, ORDNER + o + ".res", ResourceSaver.FLAG_COMPRESS)
	print("HUELLE %s: %d Stoffe, %d Ecken, %d Dreiecke, Teile ab %.1f m, %s, Teile %s%s" % [o, nach.size(), ecken, zahl, grenze, netz.get_aabb(), kl, "" if fehler == OK else "  FEHLER " + error_string(fehler)])


static func _werte(m: Material) -> Dictionary:
	var out := {}
	if m is ShaderMaterial and (m as ShaderMaterial).shader == Look.surface().shader:
		for u: Dictionary in RenderingServer.get_shader_parameter_list((m as ShaderMaterial).shader.get_rid()) + (m as ShaderMaterial).shader.get_shader_uniform_list():
			var w: Variant = (m as ShaderMaterial).get_shader_parameter(u.name)
			if w != null and not w is Object:
				out[u.name] = w
	elif m is StandardMaterial3D:
		out = {"farbe": m.albedo_color, "licht": m.emission if m.emission_enabled else Color.BLACK, "kraft": m.emission_energy_multiplier}
	else:
		print("  unbekannter Stoff ", m, " ", (m as ShaderMaterial).shader.resource_path if m is ShaderMaterial else "")
	return out


static func _teile(l: Level) -> Array[AABB]:
	var out: Array[AABB] = []
	for r in l.rumpfe:
		var b := AABB()
		for q: Array in r.plan.d.form:
			for x: float in [-1.0, 1.0]:
				for y: float in [-1.0, 1.0]:
					var at: Vector3 = r.ort(r.plan.p(x * float(q[1]), float(q[4] if q.size() > 4 else 0.0) + y * float(q[2]), q[0]))
					b = AABB(at, Vector3.ZERO) if b == AABB() else b.expand(at)
		out.push_back(b)
	if out.is_empty() and l is Neubau: # hat keine Rumpfteile, sein Kasten stimmt
		out.push_back(l.ship_box)
	return out

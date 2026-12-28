extends SceneTree

const Main := preload("res://main.gd")
const OUT := "res://.tmp/schiffpruef/"

var _file: FileAccess
var _parts: Array[Dictionary] = []
var _notes: Array[String] = []
var _rooms: Dictionary = {}
var _bundles: Dictionary = {}
var _level: Level
var _inv := Transform3D.IDENTITY
var _count := 0
var _failed := false
var _lod_cache: Dictionary = {}


class ProbeWerft extends Werft:
	func _space() -> void:
		var old: Array[Node] = get_children()
		super()
		for n: Node in get_children():
			if not old.has(n):
				n.set_meta("_probe_space", true)


class ProbePruefschiff extends Pruefschiff:
	func _space() -> void:
		var old: Array[Node] = get_children()
		super()
		for n: Node in get_children():
			if not old.has(n):
				n.set_meta("_probe_space", true)


class ProbeNeubau extends Neubau:
	func _space() -> void:
		var old: Array[Node] = get_children()
		super()
		for n: Node in get_children():
			if not old.has(n):
				n.set_meta("_probe_space", true)


class ProbeLevel extends Level:
	func _space() -> void:
		var old: Array[Node] = get_children()
		super()
		for n: Node in get_children():
			if not old.has(n):
				n.set_meta("_probe_space", true)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Aufruf: godot --headless --path . -s tools/schiffpruef.gd -- NAME ...")
		quit(2)
		return

	var err := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT)
	)
	if err != OK and err != ERR_ALREADY_EXISTS:
		printerr("Ausgabeordner: ", error_string(err))
		quit(2)
		return

	await process_frame

	for ort: String in args:
		if ort.contains("/") or ort.contains("\\") or ort.contains(".."):
			printerr("Ungueltiger Name: ", ort)
			_failed = true
			continue
		if ort == "orbit":
			printerr("Bitte einen Schiffsnamen angeben.")
			_failed = true
			continue

		var t0 := Time.get_ticks_msec()
		var l: Level

		if ort == "wrack":
			l = ProbeLevel.new()
		elif ort.begins_with("neu_"):
			l = ProbeNeubau.new()
		elif Main._richtlinie(ort):
			l = ProbePruefschiff.new()
		else:
			l = ProbeWerft.new()

		if l is Werft:
			(l as Werft).schiff = ort

		l.set_process(false)
		l.set_physics_process(false)
		root.add_child(l)

		_export(l, ort)

		l.free()
		_level = null
		_bundles.clear()
		_rooms.clear()
		_lod_cache.clear()

		for x: Loot in Loot.all.duplicate():
			if is_instance_valid(x):
				x.free()

		print("SCHIFFPRUEF ", ort, " Zeit_ms=", Time.get_ticks_msec() - t0)
		await process_frame

	quit(1 if _failed else 0)


func _export(l: Level, ort: String) -> void:
	_level = l
	_inv = l.global_transform.affine_inverse()
	_parts.clear()
	_notes.clear()
	_rooms.clear()
	_bundles.clear()
	_lod_cache.clear()
	_count = 0

	_file = FileAccess.open(OUT + ort + ".bin", FileAccess.WRITE)
	if _file == null:
		printerr("BIN nicht schreibbar: ", ort)
		_failed = true
		return

	_file.big_endian = false

	var cells: Array[Dictionary] = []

	for c: Builder.Cell in l.cells:
		var box: AABB = c.box
		cells.push_back({
			"name": c.name,
			"min": _vec(box.position),
			"max": _vec(box.end),
			"frei": c.frei
		})

	if l.sight != null:
		for r: String in l.sight.things:
			for value: Variant in l.sight.things[r]:
				if value is Node and is_instance_valid(value):
					var node := value as Node
					_rooms[node.get_instance_id()] = r

	for w: Wall in l.walls:
		if is_instance_valid(w.mi):
			var room: String = w.raum
			if room.is_empty():
				room = w.cell
			_rooms[w.mi.get_instance_id()] = room

	_collect_bundles(l)

	for n: Node in l.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not _eligible(mi):
			continue

		var uid := mi.get_instance_id()
		if _bundles.has(uid):
			_export_bundle(mi, _bundles[uid])
		elif mi.has_meta("buendel"):
			_notes.push_back("Buendel ohne Zuordnung: " + str(mi.get_path()))
		else:
			_export_mesh(mi)

	var orbit_path := "res://assets/huellen/%s.res" % ort

	if ResourceLoader.exists(orbit_path):
		var orbit_mesh := load(orbit_path) as Mesh
		if orbit_mesh != null:
			_export_orbit(orbit_mesh, orbit_path)
	else:
		_notes.push_back("Keine Orbit-Huelle: " + orbit_path)

	var bytes := _file.get_position()
	_file.flush()
	var io_error := _file.get_error()
	_file.close()

	if io_error != OK:
		printerr("BIN Schreibfehler: ", error_string(io_error))
		_failed = true
		return

	var cameras: Array[Dictionary] = []
	for n: Node in root.find_children("*", "Camera3D", true, false):
		var cam := n as Camera3D
		cameras.push_back({
			"path": str(cam.get_path()),
			"near": cam.near,
			"far": cam.far,
			"fov": cam.fov
		})

	var middle := 0.0
	if l.plan != null:
		middle = l.plan.mitte

	var data := {
		"version": 1,
		"name": ort,
		"builder": "Pruefschiff" if l is Pruefschiff else (
			"Werft" if l is Werft else "Level"
		),
		"format": "float32-le xyz xyz xyz",
		"triangle_bytes": 36,
		"units": "m",
		"mitte": middle,
		"bytes": bytes,
		"base_triangles": _count,
		"mesh_lod_threshold": root.mesh_lod_threshold,
		"project_lod_threshold": ProjectSettings.get_setting(
			"rendering/mesh_lod/lod_change/threshold_pixels", null
		),
		"cameras": cameras,
		"cells": cells,
		"parts": _parts,
		"notes": _notes
	}

	var out := FileAccess.open(OUT + ort + ".json", FileAccess.WRITE)
	if out == null:
		printerr("JSON nicht schreibbar: ", ort)
		_failed = true
		return

	out.store_string(JSON.stringify(data, "\t", false, true))
	out.flush()
	var json_error := out.get_error()
	out.close()

	if json_error != OK:
		_failed = true
		printerr("JSON Schreibfehler: ", error_string(json_error))

	print("SCHIFFPRUEF ", ort,
		" Teile=", _parts.size(),
		" Grunddreiecke=", _count,
		" Bytes=", bytes,
		" Hinweise=", _notes.size())

	for note: String in _notes:
		print("  HINWEIS ", note)


func _vec(v: Vector3) -> Array:
	return [v.x, v.y, v.z]


func _eligible(mi: MeshInstance3D) -> bool:
	if mi == null or mi.mesh == null:
		return false
	if not mi.is_visible_in_tree() or mi.layers == 0:
		return false
	if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		return false
	if mi.mesh.resource_path.contains("asteroid_"):
		return false

	var n: Node = mi
	while n != null and n != _level:
		if n.has_meta("_probe_space"):
			return false
		if n is MultiMeshInstance3D:
			return false
		if n is GPUParticles3D or n is CPUParticles3D:
			return false
		if n is Light3D or n is OccluderInstance3D:
			return false
		if n is MeshInstance3D:
			var m := n as MeshInstance3D
			if m.mesh != null and m.mesh.resource_path.contains("asteroid_"):
				return false
		n = n.get_parent()

	return true


func _collect_bundles(l: Level) -> void:
	for key: Variant in l._buendel:
		var row: Array = l._buendel[key]
		if row.size() < 3:
			continue

		var info: Dictionary = row[0]
		var draw := info.get("netz") as MeshInstance3D
		var owner_node := instance_from_id(int(key)) as Node3D

		if not is_instance_valid(draw) or not is_instance_valid(owner_node):
			continue

		var src: MeshInstance3D = null

		for child: Node in owner_node.get_children():
			if child is MeshInstance3D:
				src = child as MeshInstance3D

		if src == null or src.mesh == null:
			_notes.push_back("Buendelquelle fehlt: " + str(owner_node.name))
			continue

		var id := draw.get_instance_id()
		if not _bundles.has(id):
			_bundles[id] = []

		var entries: Array = _bundles[id]
		entries.push_back({
			"src": src,
			"first": int(row[1]),
			"size": int(row[2])
		})


func _room(mi: MeshInstance3D) -> String:
	var n: Node = mi
	while n != null and n != _level:
		if n.has_meta("raum"):
			return str(n.get_meta("raum"))
		if _rooms.has(n.get_instance_id()):
			return str(_rooms[n.get_instance_id()])
		if _level.rooms.has(String(n.name)):
			return String(n.name)
		n = n.get_parent()
	return ""


func _info(src: MeshInstance3D, draw: MeshInstance3D) -> Dictionary:
	var was := ""
	var loose := false
	var module := false
	var n: Node = src

	while n != null and n != _level:
		if was.is_empty() and n.has_meta("was"):
			was = str(n.get_meta("was"))
		if n.has_meta("ramsch"):
			loose = true
		if n is Loot:
			module = (n as Loot).is_module
			if not module:
				loose = true
		n = n.get_parent()

	var room := _room(src)
	if room.is_empty():
		room = _room(draw)

	var path := src.mesh.resource_path
	var label := was

	if label.is_empty() and not path.is_empty():
		label = path.get_file().get_basename()
	if label.is_empty():
		label = String(src.get_parent().name)

	var d := {
		"id": _parts.size(),
		"name": label,
		"node": str(_level.get_path_to(src)),
		"resource_path": path,
		"was": was,
		"raum": room,
		"kind": "ship",
		"loose": loose,
		"module": module,
		"bundled": src != draw,
		"draw_node": str(_level.get_path_to(draw)),
		"lod_bias": draw.lod_bias,
		"visibility_begin": draw.visibility_range_begin,
		"visibility_end": draw.visibility_range_end,
		"visibility_begin_margin": draw.visibility_range_begin_margin,
		"visibility_end_margin": draw.visibility_range_end_margin,
		"visibility_fade": int(draw.visibility_range_fade_mode),
		"source_lod_bias": src.lod_bias,
		"source_visibility_end": src.visibility_range_end,
		"layers": draw.layers,
		"surfaces": []
	}

	return d


func _export_mesh(mi: MeshInstance3D) -> void:
	var info := _info(mi, mi)
	var xf := _inv * mi.global_transform
	var surfaces: Array = info["surfaces"]

	for s in mi.mesh.get_surface_count():
		var surf := _surface(mi.mesh, s, xf)
		if surf.is_empty():
			continue
		var mat := mi.get_active_material(s)
		surf["transparent"] = _transparent(mat)
		surfaces.push_back(surf)

	if not surfaces.is_empty():
		_parts.push_back(info)


func _transparent(mat: Material) -> bool:
	if mat is BaseMaterial3D:
		return (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	return false


func _export_bundle(draw: MeshInstance3D, entries: Array) -> void:
	if draw.mesh.get_surface_count() != 1:
		_notes.push_back("Unerwartete Buendeloberflaechen: " + str(draw.get_path()))
		return

	entries.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["first"]) < int(b["first"])
	)

	var a := draw.mesh.surface_get_arrays(0)
	if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null:
		_notes.push_back("Buendel ohne Punkte: " + str(draw.get_path()))
		return

	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var xf := _inv * draw.global_transform
	verts = xf * verts

	var ix := _indices(a, verts.size())
	var det := xf.basis.determinant()
	var pos := 0
	var actual_lods := _read_lods(draw.mesh, 0, verts.size())

	if not (actual_lods["items"] as Array).is_empty():
		_notes.push_back("Buendel hat unerwartete aktive LODs: " + str(draw.get_path()))

	for entry: Dictionary in entries:
		var src := entry["src"] as MeshInstance3D
		var first := int(entry["first"])
		var last := first + int(entry["size"])

		while pos + 2 < ix.size() and ix[pos] < first:
			pos += 3

		var start := pos
		var mixed := false

		while pos + 2 < ix.size() and ix[pos] < last:
			if ix[pos] < first or ix[pos + 1] < first or ix[pos + 1] >= last:
				mixed = true
			if ix[pos + 2] < first or ix[pos + 2] >= last:
				mixed = true
			pos += 3

		if mixed:
			_notes.push_back("Gemischte Buendelindizes: " + str(src.get_path()))
			continue
		if pos <= start:
			continue

		var local_ix := ix.slice(start, pos)
		var info := _info(src, draw)
		var block := _write_triangles(verts, local_ix, det < 0.0)
		var source := _read_lods(
			src.mesh, 0, src.mesh.surface_get_array_len(0)
		)

		var source_edges: Array[float] = []
		for lod: Dictionary in source["items"]:
			source_edges.push_back(float(lod["edge_length"]))

		var surf := {
			"surface": 0,
			"base": block,
			"lods": [],
			"lod_status": "bundle_no_lod",
			"source_lod_status": source["status"],
			"source_lod_edges_inactive": source_edges,
			"transparent": _transparent(draw.get_active_material(0))
		}

		for lod: Dictionary in actual_lods["items"]:
			var lod_ix: PackedInt32Array = lod["indices"]
			var selected := PackedInt32Array()
			for k in range(0, lod_ix.size() - 2, 3):
				if lod_ix[k] >= first and lod_ix[k] < last:
					if lod_ix[k + 1] >= first and lod_ix[k + 1] < last:
						if lod_ix[k + 2] >= first and lod_ix[k + 2] < last:
							selected.push_back(lod_ix[k])
							selected.push_back(lod_ix[k + 1])
							selected.push_back(lod_ix[k + 2])
			if not selected.is_empty():
				var out := _write_triangles(verts, selected, det < 0.0)
				out["edge_length"] = lod["edge_length"]
				(surf["lods"] as Array).push_back(out)
				surf["lod_status"] = "bundle_lod"

		(info["surfaces"] as Array).push_back(surf)
		_parts.push_back(info)
		_count += int(block["triangles"])

	if pos < ix.size():
		_notes.push_back("Buendel mit nicht zugeordneten Indizes: " + str(ix.size() - pos))


func _export_orbit(mesh: Mesh, path: String) -> void:
	for s in mesh.get_surface_count():
		var surf := _surface(mesh, s, Transform3D.IDENTITY)
		if surf.is_empty():
			continue

		surf["transparent"] = _transparent(mesh.surface_get_material(s))

		_parts.push_back({
			"id": _parts.size(),
			"name": "ORBIT_" + str(s),
			"node": "orbit/" + str(s),
			"resource_path": path,
			"was": "orbit",
			"raum": "#orbit",
			"kind": "orbit",
			"bundled": false,
			"loose": false,
			"module": false,
			"lod_bias": null,
			"visibility_begin": null,
			"visibility_end": null,
			"surfaces": [surf]
		})


func _surface(mesh: Mesh, s: int, xf: Transform3D) -> Dictionary:
	var primitive: int = mesh.call("surface_get_primitive_type", s)

	if primitive != Mesh.PRIMITIVE_TRIANGLES and primitive != Mesh.PRIMITIVE_TRIANGLE_STRIP:
		return {}

	var arrays := mesh.surface_get_arrays(s)
	if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
		return {}

	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.is_empty():
		return {}

	var ix := _indices(arrays, verts.size())
	if primitive == Mesh.PRIMITIVE_TRIANGLE_STRIP:
		ix = _strip(ix)

	if ix.size() < 3:
		return {}

	var found := _read_lods(mesh, s, verts.size())
	var transformed := xf * verts
	var mirror := xf.basis.determinant() < 0.0
	var base := _write_triangles(transformed, ix, mirror)

	_count += int(base["triangles"])

	var out := {
		"surface": s,
		"base": base,
		"lods": [],
		"lod_status": found["status"]
	}

	for lod: Dictionary in found["items"]:
		var indices: PackedInt32Array = lod["indices"]
		if primitive == Mesh.PRIMITIVE_TRIANGLE_STRIP:
			indices = _strip(indices)
		var block := _write_triangles(transformed, indices, mirror)
		block["edge_length"] = float(lod["edge_length"])
		(out["lods"] as Array).push_back(block)

	return out


func _indices(a: Array, count: int) -> PackedInt32Array:
	var ix := PackedInt32Array()
	if a[Mesh.ARRAY_INDEX] != null:
		ix = a[Mesh.ARRAY_INDEX]
	if ix.is_empty():
		ix.resize(count)
		for i in count:
			ix[i] = i
	return ix


func _strip(ix: PackedInt32Array) -> PackedInt32Array:
	var result := PackedInt32Array()
	for i in range(2, ix.size()):
		var a := ix[i - 2]
		var b := ix[i - 1]
		var c := ix[i]
		if a == b or a == c or b == c:
			continue
		if i % 2 == 0:
			result.append_array(PackedInt32Array([a, b, c]))
		else:
			result.append_array(PackedInt32Array([b, a, c]))
	return result


func _write_triangles(
		vertices: PackedVector3Array,
		indices: PackedInt32Array,
		mirror: bool
) -> Dictionary:
	var offset := _file.get_position()
	var count := 0
	var buffer := PackedVector3Array()
	buffer.resize(3 * 16384)

	var at := 0
	for k in range(0, indices.size() - 2, 3):
		var a := indices[k]
		var b := indices[k + 1]
		var c := indices[k + 2]

		if a < 0 or b < 0 or c < 0:
			continue
		if a >= vertices.size() or b >= vertices.size() or c >= vertices.size():
			continue

		buffer[at] = vertices[a]
		buffer[at + 1] = vertices[c if mirror else b]
		buffer[at + 2] = vertices[b if mirror else c]
		at += 3
		count += 1

		if at == buffer.size():
			_store_vectors(buffer)
			at = 0

	if at > 0:
		buffer.resize(at)
		_store_vectors(buffer)

	return {"offset": offset, "triangles": count}


func _store_vectors(points: PackedVector3Array) -> void:
	var data := points.to_byte_array()
	if data.size() == points.size() * 12:
		_file.store_buffer(data)
		return

	var values := PackedFloat32Array()
	values.resize(points.size() * 3)
	for i in points.size():
		values[i * 3] = points[i].x
		values[i * 3 + 1] = points[i].y
		values[i * 3 + 2] = points[i].z
	_file.store_buffer(values.to_byte_array())


func _read_lods(mesh: Mesh, s: int, vertex_count: int) -> Dictionary:
	var key := "%d:%d" % [mesh.get_instance_id(), s]
	if _lod_cache.has(key):
		return _lod_cache[key]

	var result := {"status": "unavailable", "items": []}
	var raw: Variant = null

	if RenderingServer.has_method("mesh_get_surface"):
		var response: Variant = RenderingServer.call(
			"mesh_get_surface", mesh.get_rid(), s
		)
		if response is Dictionary:
			var dict: Dictionary = response
			if dict.has("lods"):
				raw = dict["lods"]
				result["status"] = "rendering_server"
			elif not dict.is_empty():
				result["status"] = "no_lods_reported"

	if raw == null and mesh is ArrayMesh:
		for prop: Dictionary in mesh.get_property_list():
			if String(prop["name"]) != "_surfaces":
				continue
			var surfaces: Variant = mesh.get("_surfaces")
			if surfaces is Array and s < (surfaces as Array).size():
				var surface: Variant = (surfaces as Array)[s]
				if surface is Dictionary:
					var d: Dictionary = surface
					if d.has("lods"):
						raw = d["lods"]
						result["status"] = "array_mesh"
					elif not d.is_empty():
						result["status"] = "no_lods_reported"
			break

	var pairs: Array[Dictionary] = []

	if raw is Dictionary:
		var table: Dictionary = raw
		for edge: Variant in table:
			pairs.push_back({
				"edge_length": float(edge),
				"data": table[edge]
			})
	elif raw is Array:
		var items: Array = raw
		var i := 0
		while i < items.size():
			var item: Variant = items[i]
			if item is Dictionary:
				var d: Dictionary = item
				pairs.push_back({
					"edge_length": float(d.get("edge_length", 0.0)),
					"data": d.get("index_data", d.get("indices", null))
				})
				i += 1
			elif item is Array and (item as Array).size() >= 2:
				var pair: Array = item
				pairs.push_back({
					"edge_length": float(pair[0]),
					"data": pair[1]
				})
				i += 1
			elif (item is float or item is int) and i + 1 < items.size():
				pairs.push_back({
					"edge_length": float(item),
					"data": items[i + 1]
				})
				i += 2
			else:
				result["status"] = "unknown_lod_format"
				i += 1
	elif raw != null:
		result["status"] = "unknown_lod_format"

	for pair: Dictionary in pairs:
		var indices := _decode_indices(pair["data"], vertex_count)
		if indices.size() < 3:
			result["status"] = "invalid_lod_data"
			continue
		(result["items"] as Array).push_back({
			"edge_length": float(pair["edge_length"]),
			"indices": indices
		})

	(result["items"] as Array).sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["edge_length"]) < float(b["edge_length"])
	)

	_lod_cache[key] = result
	return result


func _decode_indices(data: Variant, vertex_count: int) -> PackedInt32Array:
	var out := PackedInt32Array()

	if data is PackedInt32Array:
		out = data
	elif data is Array:
		out = PackedInt32Array(data)
	elif data is PackedByteArray:
		var bytes: PackedByteArray = data
		if vertex_count <= 65536:
			if bytes.size() % 2 != 0:
				return out
			out.resize(bytes.size() / 2)
			for i in out.size():
				out[i] = bytes.decode_u16(i * 2)
		else:
			if bytes.size() % 4 != 0:
				return out
			out = bytes.to_int32_array()

	for i in out:
		if i < 0 or i >= vertex_count:
			return PackedInt32Array()

	return out

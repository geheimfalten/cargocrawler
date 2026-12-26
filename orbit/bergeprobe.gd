extends SceneTree
## Bergung pruefen: godot --headless --fixed-fps 60 --path . -s orbit/bergeprobe.gd -- ortN [konsole]
## Ohne Zusatz: an jedem Wrack des Orts alle Bergeteile loesen, Boje setzen, warten, was gezahlt wird und wie schnell sie treiben.
## konsole: am Containerzug echte Schnitte durch die Konsolen eines Containers, sonst nichts.
const Feld := preload("res://orbit/feld.gd")
var m: Node
var t := 0
var wracks: Array = []
var nr := -1
var seit := 0
var los := 0
var ab := 0
var schnell := 0.0
var konsole := false
var los_: Loot = null


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		if x.begins_with("ort"):
			Feld.ort = int(x.substr(3))
		konsole = konsole or x == "konsole"
	m = load("res://orbit/orbit.tscn").instantiate()
	m.bot = true
	root.add_child(m)


func _hin(r: Node3D) -> void:
	var at: Vector3 = r.global_transform * (Vector3(0, 0, -3.0) if konsole else Vector3(0, r.halb.y + 2.0, 0)) # nur wer am Rumpf ist, dessen Strahl faehrt mit
	m.p.teleport(at, r.global_basis, r.tempo(at))


func _physics_process(_dt: float) -> bool:
	if m.p == null or not m.p.is_node_ready():
		return false
	t += 1
	if t == 5:
		wracks = m.level.koerper.filter(func(r: Node3D) -> bool: return r.beute.size() > 0 and (r.art == "wrack:zug" if konsole else not "nur" in OS.get_cmdline_user_args() or r.art == "wrack:hangar"))
		print("Wracks: %s" % [wracks.map(func(r: Node3D) -> String: return r.titel)])
		return _weiter()
	if t < 5:
		return false
	var r: Node3D = wracks[nr]
	seit += 1
	_hin(r)
	if konsole:
		return _konsole(r)
	if seit == 40:
		print("%s: %s" % [r.titel, m.level.bergung.zeilen(r)])
		r._halt_pruefen()
		print("ungeschnitten halten %d von %d" % [r.teile.filter(func(s: Variant) -> bool: return s.node.has_meta("bergung") and not s.node.is_queued_for_deletion()).size(), r.beute.size()])
		for s: Variant in r.teile.duplicate():
			if s.node.has_meta("bergung"):
				los += 1
				m.level.cutter.loosen(s, r.tempo(s.mi.global_position))
	if seit == 100:
		for l: Loot in Loot.all.duplicate():
			if l.has_meta("bergung") and not l.has_meta("boje"):
				var c: Vector3 = m.level.bergung.mitte(l)
				schnell = maxf(schnell, (l.linear_velocity - r.tempo(c)).length())
				var raus: Vector3 = (c - r.global_position).normalized()
				if r.art == "wrack:hangar": # nur hinten ist er offen
					raus = r.global_basis.z
				m.level.bergung.boje(c, raus)
				ab += 1
	if seit == 900:
		print("%s: %d geloest, %d Bojen, schnellstes nach 1 s %.2f m/s, Geld %d, %s" % [r.titel, los, ab, schnell, m.hud.credits, m.level.bergung.zeilen(r).map(func(q: Array) -> String: return "%s %s" % q)])
		return _weiter()
	return false


## Vier gerade Schnitte an den zwei Konsolen eines Containers, gezogen wie mit dem Schneider.
func _konsole(r: Node3D) -> bool:
	var ziel: Array = r.teile.filter(func(s: Variant) -> bool: return is_instance_valid(s.node) and s.node.get_meta("was", "") == "ct_container_blau")
	if seit == 40:
		print("vorher %s" % [m.level.bergung.zeilen(r)[0]])
		r._halt_pruefen()
	if seit == 60:
		print("ungeschnitten haelt alles: %s" % [r.teile.filter(func(s: Variant) -> bool: return s.node.has_meta("bergung")).size()])
	var traeger: Array = r.teile.filter(func(s: Variant) -> bool: return is_instance_valid(s.node) and not s.node.is_queued_for_deletion() and s.node.get_meta("was", "") == "gc_traeger" and (r.global_transform.affine_inverse() * s.mi.global_transform * s.mi.mesh.get_aabb().get_center()).z < 0.0)
	for k in 4: # je Konsole zwei Zuege von innen, links und rechts neben dem Fuss
		var z := -3.6 + (1.8 if k > 1 else -1.8)
		var y := 0.78 if k % 2 else -0.78
		var ab_ := 80 + k * 200
		if seit >= ab_ and seit < ab_ + 60:
			var f: float = (seit - ab_) / 59.0
			var zz := lerpf(z - 0.42, z + 0.42, f)
			m.level.cutter.beam(r.global_transform * Vector3(0.4, y, zz), r.global_transform * Vector3(1.21, y, zz), f > 0.0, null, 1.0 / 60.0)
	if seit in [300, 700]:
		print("Tick %d: am %s, Traeger %s, Statistik %s" % [seit, m.p.schiff.titel if m.p.schiff else "nichts", traeger.map(func(s: Variant) -> Array: return [s.wedges.size(), s.fresh.size(), s.task, s.last_tick, snappedf(s.hold, 0.01)]), m.level.cutter.stats])
	if ziel.is_empty() and los == 0:
		los = seit
		print("Container frei nach Tick %d, Traegerstuecke %d" % [seit, traeger.size()])
	if seit == 1400:
		print("Statistik %s, Zeile %s, Traegerstuecke %d" % [m.level.cutter.stats, m.level.bergung.zeilen(r)[0], traeger.size()])
		return true
	return false


func _weiter() -> bool:
	nr += 1
	seit = 0
	los = 0
	ab = 0
	schnell = 0.0
	return nr >= wracks.size()

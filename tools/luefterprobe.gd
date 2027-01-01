extends SceneTree
## Raetselschiff, Schachtluefter: zerschneiden, nichts doppelt, alles treibt frei
##   godot --headless --fixed-fps 60 --path . -s tools/luefterprobe.gd [-- klemmen]
const Main := preload("res://main.gd")
var bad := 0
var m: Node
var c: Cutter


func say(ok: bool, t: String) -> void:
	bad += int(not ok)
	print("  %s %s" % ["ok    " if ok else "FEHLER", t])


func warte(n: int) -> void:
	for k in n:
		await physics_frame


func stuecke(wort: String) -> Array:
	var out := []
	for s in c.fixed:
		if is_instance_valid(s.node) and not s.node.is_queued_for_deletion() and String(s.node.get_meta("was", "")) == wort:
			out.push_back([s.node, s.mi])
	for l in Loot.all:
		if l.id == wort and not l.is_queued_for_deletion():
			out.push_back([l, l.mesh_i])
	return out


func inhalt(wort: String) -> float:
	var v := 0.0
	for q: Array in stuecke(wort):
		v += absf(Slicer.volume((q[1] as MeshInstance3D).mesh.get_faces()))
	return v


func schnitt(von: Vector3, hin: Vector3, tiefe: Vector3) -> void:
	for k in 31:
		var a := von.lerp(hin, k / 30.0)
		c.beam(a - tiefe * 0.6, a + tiefe * 0.6, k > 0, null, 1.0 / 60.0)
		await physics_frame


func bericht(t: String) -> void:
	for w: String in ["lu_rotor", "lu_rahmen"]:
		var st := stuecke(w)
		var fest := st.filter(func(q: Array) -> bool: return not q[0] is Loot)
		print("  %s %s: %d Stücke, davon %d fest, Inhalt %.5f" % [t, w, st.size(), fest.size(), inhalt(w)])


func _initialize() -> void:
	Main.ort = "raetsel"
	Main._befehl = false
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	while m.get("p") == null or m.get("rucksack") == null:
		await process_frame
	await warte(60)
	c = m.level.cutter
	var r: Node3D = stuecke("lu_rotor")[0][0]
	if OS.get_cmdline_user_args().has("doppelt"):
		await doppelt(r)
		return
	var o := r.global_position
	var x := r.global_transform.basis.orthonormalized()
	var v0 := inhalt("lu_rotor")
	bericht("vorher")
	print("  Netze unter dem Rotorplatz: ", m.level.find_children("*", "MeshInstance3D", true, false).filter(func(q: MeshInstance3D) -> bool: return q.mesh and q.global_position.distance_to(o) < 0.3 and q.is_visible_in_tree()).map(func(q: MeshInstance3D) -> String: return "%s %s" % [q.get_parent().get_meta("was", q.get_parent().name), q.mesh.get_aabb().size.snapped(Vector3.ONE * 0.01)]))
	for w in 2:
		var d := (x.x * cos(w * 0.8) + x.y * sin(w * 0.8))
		await schnitt(o - d * 0.85, o + d * 0.85, x.z * 0.2)
		var t := Time.get_ticks_msec()
		await warte(8)
		while c.busy() and Time.get_ticks_msec() - t < 20000:
			await physics_frame
		await warte(20)
		bericht("Schnitt %d" % (w + 1))
	say(absf(inhalt("lu_rotor") / v0 - 1.0) < 0.12, "Rotorinhalt %.2f des alten" % (inhalt("lu_rotor") / v0))
	await warte(180)
	var fest := stuecke("lu_rotor").filter(func(q: Array) -> bool: return not q[0] is Loot)
	say(fest.is_empty(), "kein Rotorstück hängt mehr fest: %d" % fest.size())
	for dir: float in [-1.0, 1.0]:
		var lahm := 0
		var da := {}
		for q: Array in stuecke("lu_rotor"):
			if q[0] is Loot:
				da[q[0]] = (q[0] as Loot).global_position
		for k in 90:
			for l: Loot in da:
				if is_instance_valid(l):
					l.apply_central_force(x.z * dir * 60.0)
			await physics_frame
		for l: Loot in da:
			if is_instance_valid(l) and l.global_position.distance_to(da[l]) < 0.4:
				lahm += 1
				print("    klemmt: %.1f kg, %.2f m vom Rotorplatz, %.2f m bewegt" % [l.mass, l.global_position.distance_to(o), l.global_position.distance_to(da[l])])
		say(lahm == 0, "1,5 s mit 60 N gezogen (%+.0f): %d von %d Stücken klemmen" % [dir, lahm, da.size()])
	print("== Lüfter: %d Fehler" % bad)
	quit()


## Losreissen und Schnitt zugleich: ein Rotor, nicht zwei
func doppelt(r: Node3D) -> void:
	var v0 := inhalt("lu_rotor")
	var o := r.global_position
	var x := r.global_basis.orthonormalized()
	for s in c.fixed.duplicate():
		if s.node == r:
			await schnitt(o - x.x * 0.85, o + x.x * 0.85, x.z * 0.2)
			c.loosen(s, Vector3.ZERO)
	for k in 90:
		await physics_frame
	while c.busy():
		await physics_frame
	await warte(20)
	bericht("nach beidem")
	say(absf(inhalt("lu_rotor") / v0 - 1.0) < 0.12, "Rotorinhalt %.2f des alten" % (inhalt("lu_rotor") / v0))
	print("== Lüfter doppelt: %d Fehler" % bad)
	quit()

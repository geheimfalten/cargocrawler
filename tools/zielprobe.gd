extends SceneTree
## Was kostet das Zielen je Tick? godot --headless --fixed-fps 60 --path . -s tools/zielprobe.gd [-- orbit]
## Vergleicht ausserdem an vielen Stellen im Wrack, ob die Vorauswahl dasselbe findet wie die Suche ueber alles.
const Main := preload("res://main.gd")


func _initialize() -> void:
	_los()


func _los() -> void:
	var ort := "orbit" if "orbit" in OS.get_cmdline_user_args() else "wrack"
	Main.ort = ort
	var m: Node = load("res://orbit/orbit.tscn" if ort == "orbit" else "res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for f in 60:
		await physics_frame
	var o: Vector3 = m.cam.global_position
	var d: Vector3 = -m.cam.global_basis.z
	for q: Array in [["ganz", func() -> void:
			m._t += 1
			m._aim()], ["Pulte", func() -> void: m._find_desk(o, d)], ["Festes", func() -> void:
			m.hud.target = null
			m._find_fix(o, d)], ["Hinweise", func() -> void: m._story(null)]]:
		var t0 := Time.get_ticks_usec()
		for k in 600:
			q[1].call()
		print("%s: %.3f ms" % [q[0], (Time.get_ticks_usec() - t0) / 600000.0])
	print("%d lose, %d fest" % [Loot.all.size(), m.level.cutter.fixed.size()])
	if m.has_method("_naehe"):
		var falsch := 0
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		var treffer := 0
		for l: Loot in Loot.all.duplicate():
			if not is_instance_valid(l):
				continue
			var ab := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * 1.2
			m.p.teleport(l.global_position + ab, Basis.IDENTITY, Vector3.ZERO)
			await physics_frame
			await physics_frame
			for k in 8:
				var r := (Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.5 - ab).normalized()
				m.hud.target = null
				m.p.aim_point = m.p.chest.global_position + r * 4.0
				m._find_fix(m.p.chest.global_position, r)
				var kurz: Variant = m.fix
				m._naehe(true)
				m._find_fix(m.p.chest.global_position, r)
				treffer += int(kurz != null)
				falsch += int(kurz != m.fix)
				var a: Variant = m._loses_im_blick(m.p.chest.global_position, r, m._nah_lose)
				var b: Variant = m._loses_im_blick(m.p.chest.global_position, r, Loot.all)
				treffer += int(a != null)
				falsch += int(a != b)
				m._naehe()
		print("== %d Abweichungen bei %d Treffern ==" % [falsch, treffer])
	quit()

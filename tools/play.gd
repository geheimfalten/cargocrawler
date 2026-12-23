extends SceneTree
## Spieltest ohne Fenster: godot --headless --fixed-fps 60 --path . -s tools/play.gd -- rundkurs|sprint|bergen|kabel
const RUN := [Vector3(0, 0, -6), Vector3(0, 0, -10), Vector3(0, 0, -23), Vector3(0, 0, -27), Vector3(9, 0, -27), Vector3(17, 0, -27), Vector3(22, 0.3, -30.9), Vector3(22, 5.4, -31), Vector3(15.5, 5.45, -31), Vector3(15.45, 11.4, -31), Vector3(8, 11.45, -31), Vector3(2.6, 11, -30.6),
	Vector3(-2.4, 11, -23), Vector3(-2, 10.95, -19), Vector3(-2, 10.95, -13), Vector3(4, 10.95, -13), Vector3(4, 10.95, -5), Vector3(4, 5, -5), Vector3(4, 1, -5), Vector3(-6, 0, 0), Vector3(-15, 0, 0)]
var m: Node
var mode := ""
var t := 0.0
var i := 0
var tl := 0.0
var step := 0
var wait := 0.0
var bat: Loot
var near := 9.0
var t_phys := 0

func _initialize() -> void:
	mode = OS.get_cmdline_user_args()[0]
	m = load("res://main.tscn").instantiate()
	m.bot = true
	m.closed_door = mode == "tuer"
	root.add_child(m)

func look(at: Vector3) -> void:
	var d: Vector3 = (at - m.cam.global_position if m.p.cutting else at - m.p.com).normalized()
	var u: Vector3 = m.cam.rot.y
	if absf(u.dot(d)) > 0.97: u = m.cam.rot.z
	var b := Basis.looking_at(d, u)
	m.cam.rot = m.cam.rot.orthonormalized().slerp(b, 0.14).orthonormalized()

func go(at: Vector3) -> void:
	look(at)
	# wie ein Mensch: erst drehen, dann schieben
	m.p.move = Vector3(0, 0, -clampf((-m.cam.rot.z).dot((at - m.p.com).normalized()) * 1.6 - 0.55, 0.0, 1.0))

func _physics_process(dt: float) -> bool:
	if m == null or m.p == null or m.hud == null: return false
	t += dt
	tl += dt
	if not m.p.com.is_finite():
		print("FEHLER: NaN")
		return true
	match mode:
		"rundkurs", "sprint":
			m.p.sprint = mode == "sprint"
			go(RUN[i])
			if m.p.com.distance_to(RUN[i]) < (0.75 if i != 18 else 1.2):
				print("  Punkt %d %s nach %.1f s, Tempo %.1f, Stoesse bisher %d" % [i, RUN[i], tl, m.p.vel.length(), m.p.stats.hard_hits])
				tl = 0.0
				i += 1
			if tl > 12.0:
				print("  HAENGT vor Punkt %d %s bei %s, Tempo %.2f, eng %.2f, Halt %d" % [i, RUN[i], m.p.com.snapped(Vector3.ONE * 0.01), m.p.vel.length(), m.p.narrow, m.p.planted()])
				i = 99
			if i >= RUN.size():
				print("== %s: %s in %.0f s | harte Stoesse %d, groesster %.1f m/s | Tritte %d | weggeschoben %d" % [mode, "GANZER WEG" if i == RUN.size() else "ABBRUCH", t, m.p.stats.hard_hits, m.p.stats.max_hit, m.p.stats.plants, m.p.stats.shoves])
				return true
		"tasten":
			m.bot = false
			for q: Array in [["vor", 0.5, Vector3(0, 0, -1)], ["zurueck", 2.5, Vector3(0, 0, 1)], ["rechts", 4.5, Vector3(1, 0, 0)], ["hoch", 6.5, Vector3(0, 1, 0)], ["runter", 8.5, Vector3(0, -1, 0)]]:
				if absf(t - q[1]) < 0.009:
					m.p.teleport(Vector3(0, 0, 0), Basis.IDENTITY)
					m.cam.rot = Basis.IDENTITY
					Input.action_press(q[0])
				if absf(t - q[1] - 1.0) < 0.009:
					print("  %s: Tempo in die richtige Richtung %.1f m/s" % [q[0], m.p.vel.dot(q[2])])
					Input.action_release(q[0])
			if t > 10.0:
				print("== tasten fertig")
				return true
		"module":
			# jedes Teil: heranfliegen, Halterungen schneiden, greifen, ins Netz setzen
			var all_ := ["cockpit", "schubduese", "tank", "navcomputer", "batteriekern", "schwerkraftplatte", "reaktor"]
			if i >= all_.size():
				print("== module fertig, im Netz: %s, %d Cr" % [m.hud.done.keys(), m.hud.credits])
				return true
			if bat == null:
				for l in Loot.all:
					if l.id == all_[i] and not l.mounts.is_empty(): bat = l
				step = bat.mounts.size()
				tl = 0.0
				wait = 0.0
			if not bat.mounts.is_empty() and tl < 14.0:
				var g: Vector3 = bat.mounts[0].global_position
				var room: AABB = m.level.rooms["hangar" if bat.position.z > -8.0 else ("crew" if bat.position.x > 15.0 else ("reaktor" if bat.position.y > 7.0 else ("gang_b" if bat.position.x > 3.0 else "knoten")))]
				if wait <= 0.0:
					var side: Vector3 = (g - bat.global_position).normalized()
					var at: Vector3 = g + (side * 0.6 + (room.get_center() - g).normalized()).normalized() * 1.5
					at = at.clamp(room.position + Vector3.ONE * 0.6, room.end - Vector3.ONE * 0.6)
					m.p.teleport(at, Basis.looking_at((g - at).normalized(), Vector3.UP if absf((g - at).normalized().y) < 0.95 else Vector3.RIGHT))
					wait = 1.8
				wait -= dt
				m.p.cutting = wait < 1.5
				look(g)
			else:
				m.p.cutting = false
				var frei: bool = bat.mounts.is_empty()
				var geht := false
				if frei:
					m.p.grab(bat, bat.size)
					geht = m.p.held == bat
					m.p.drop()
					bat.global_position = Level.NET.get_center()
					bat.linear_velocity = Vector3.ZERO
				if not frei: print("   uebrig: ", bat.mounts.map(func(x): return bat.to_local(x.global_position).snapped(Vector3.ONE * 0.01)), " Marder ", bat.to_local(m.p.com), " Stuecke ", m.level.cutter.stats.pieces, " Anteil ", bat.share)
				print("  %s: %d Halterungen, frei: %s nach %.1f s, greifbar: %s" % [all_[i], step, frei, tl, geht])
				bat = null
				i += 1
		"zerlegen":
			# wie mit der Maus: Strahl halten und den Blick ziehen
			var jobs := [
				["Tank quer", Vector3(3.6, -0.6, -1.8), Vector3(5.9, 1.1, -1.7), Vector3(5.9, -2.1, -1.9), "tank"],
				["Tank schraeg", Vector3(3.6, -0.2, -1.2), Vector3(5.9, 0.9, -3.2), Vector3(5.9, -1.7, 0.2), "tank"],
				["Reaktor schraeg", Vector3(0.2, 13.0, -24.7), Vector3(-2.1, 13.5, -27.0), Vector3(2.1, 12.5, -27.0), "reaktor"],
				["Kreis in Gangwand", Vector3(0.1, 0, -20), Vector3.ZERO, Vector3.ZERO, "wand"]]
			if i >= jobs.size():
				print("== zerlegen fertig: %d Schnitte, %d Stuecke, %d Loecher" % [m.level.cutter.stats.cuts, m.level.cutter.stats.pieces, m.level.cutter.stats.holes])
				return true
			var q: Array = jobs[i]
			if tl < dt * 1.5:
				m.p.beam_depth = 2.0 if q[4] != "wand" else 0.5
				var to: Vector3 = q[2] if q[4] != "wand" else Vector3(-1.2, 0.45, -20)
				m.p.teleport(q[1], Basis.looking_at((to - (q[1] as Vector3)).normalized()))
				step = m.level.cutter.stats.pieces
				wait = 0.0
			var on := tl > 0.9 and tl < 3.4
			var u := clampf((tl - 1.0) / 2.2, 0.0, 1.0)
			var at: Vector3 = (q[2] as Vector3).lerp(q[3], u)
			if q[4] == "wand":
				at = Vector3(-1.2, sin(u * TAU * 1.06 + 1.2) * 0.42, -20 + cos(u * TAU * 1.06 + 1.2) * 0.42)
			m.p.cutting = tl > 0.3 and tl < 3.4
			m.p.beam_on = m.p.beam_on and on
			m.cam.rot = Basis.looking_at((at - m.cam.global_position).normalized())
			if tl < 0.9: m._was_cutting = false
			OS.delay_msec(2)
			if tl > 5.5 and not m.level.cutter.busy():
				print("  %s: %d neue Stuecke (%s kg), Marder %.2f m vom Standpunkt" % [q[0], m.level.cutter.stats.pieces - step, ", ".join(m.level.cutter.pieces.slice(-(m.level.cutter.stats.pieces - step)).map(func(x): return "%s %.1f" % [x.title, x.kg])) if m.level.cutter.stats.pieces > step else "", m.p.com.distance_to(q[1])])
				i += 1
				tl = 0.0
		"tuer":
			# Tutorial: Scharniere schneiden, dann durch die Oeffnung
			if bat == null:
				for l in Loot.all:
					if l.id == "rosttuer": bat = l
				if bat == null:
					print("FEHLER: keine Rosttuer")
					return true
				m.p.teleport(Vector3(-0.3, 0, -5.9), Basis.IDENTITY)
			if not bat.mounts.is_empty():
				m.p.cutting = tl > 0.6
				look(bat.mounts[0].global_position)
			elif step == 0:
				step = 1
				m.p.cutting = false
				print("  Scharniere durch nach %.1f s, Hinweise gezeigt: %s" % [t, m._told.keys()])
				tl = 0.0
			elif tl > 1.0:
				go(Vector3(0, 0, -11))
				if m.p.com.z < -10.0:
					print("== tuer: DURCH nach %.1f s, Tuer jetzt bei %s, harte Stoesse %d" % [t, bat.global_position.snapped(Vector3.ONE * 0.1), m.p.stats.hard_hits])
					return true
			if t > 35.0:
				print("== tuer: ZEIT UM bei %s, Tuer %s, Scharniere %d" % [m.p.com, bat.global_position, bat.mounts.size()])
				return true
		"basis":
			var B := Hideout.AT
			var way := [Vector3(-13, -2, 2), B + Vector3(26, 0, 0), B + Vector3(20, 0, 0), B + Vector3(12, 0, 0), B + Vector3(5.8, 0, 0), B + Vector3(2.8, 0.2, 0.6), B + Vector3(-2.6, 0.2, 0.4), B + Vector3(-6, 0, 0), B + Vector3(-12, 0, 0)]
			if i == 0 and t < 0.1:
				m.p.teleport(Vector3(-5, 0, 0), Basis.looking_at(Vector3(-1, 0, 0)))
				for s in m.level.ships: s["start"] = s.l.global_position
			m.p.sprint = i == 1 and m.p.com.distance_to(way[1]) > 12.0
			if i < way.size():
				go(way[i])
				if m.p.com.distance_to(way[i]) < (1.0 if i > 1 else 1.6):
					print("  Punkt %d nach %.1f s, Stoesse %d" % [i, t, m.p.stats.hard_hits])
					i += 1
					tl = 0.0
			else:
				for l in Loot.all:
					if l.note != "" and m.p.held == null and l.global_position.distance_to(m.p.com) < 3.0: m.p.grab(l, l.size)
				if tl > 0.6:
					print("  in der Hand: %s, gefunden %d, Hinterlassenschaften im Spiel %d" % [m.p.held.title if m.p.held else "-", m.hud.found.size(), Loot.all.filter(func(x): return x.note != "").size()])
					for s in m.level.ships: print("  %s: %.0f m geflogen, %.1f m/s" % [s.l.title, s.l.global_position.distance_to(s.start), s.l.linear_velocity.length()])
					print("== basis: ANGEKOMMEN in %.0f s, harte Stoesse %d" % [t, m.p.stats.hard_hits])
					return true
			if tl > 30.0:
				print("== basis: HAENGT vor Punkt %d bei %s" % [i, m.p.com - B])
				return true
		"schiffe":
			if t < 0.03:
				for s in m.level.ships: s["start"] = s.l.global_position; s["min"] = 99.0; s["weg"] = 0.0; s["vor"] = s.l.global_position
			for s in m.level.ships:
				s.weg += s.l.global_position.distance_to(s.vor)
				s.vor = s.l.global_position
				if t > 8.0: s.min = minf(s.min, s.l.linear_velocity.length())
			if t > 170.0:
				for s in m.level.ships: print("  %s: %.0f m Weg, langsamstes Tempo %.1f m/s, Runde %.0f %%" % [s.l.title, s.weg, s.min, (s.a - (0.0 if s.l.id == "flug_frachter" else (2.2 if s.l.id == "flug_schlepper" else 4.1))) / TAU * 100.0])
				print("== schiffe fertig")
				return true
		"kabel":
			var c0 := Cable.all.size()
			if t < 0.1:
				m.p.teleport(Vector3(0, -0.2, -12), Basis.IDENTITY)
				m.cam.rot = Basis.looking_at(Vector3(0.5, 0.75, -1).normalized())
			if t > 0.8 and t < 4.5:
				m.p.cutting = true
				m.cam.rot = Basis.looking_at(Vector3(0.45, 0.62 + 0.45 * sin(t * 2.2), -1).normalized())
			if absf(t - 0.6) < 0.009: step = c0
			if t > 6.0:
				var mx := 0.0
				for c in Cable.all:
					for k in c.rest.size(): mx = maxf(mx, c.pts[k].distance_to(c.pts[k + 1]) / c.rest[k])
				print("== kabel: vorher %d, nachher %d Straenge | groesste Dehnung %.2f" % [step, c0, mx])
				return true
		"bergen":
			if bat == null:
				for l in Loot.all:
					if l.id == "batteriekern" and l.position.y < 5: bat = l
				m.p.teleport(Vector3(-0.4, -0.7, -25.6), Basis.IDENTITY)
				m.cam.rot = Basis.looking_at(Vector3(-1, -0.45, 0))
			match step:
				0:
					if not bat.mounts.is_empty():
						m.p.cutting = tl > 0.7
						look(bat.mounts[0].global_position)
					else:
						m.p.cutting = false
						print("  Batterie frei nach %.1f s" % t)
						step = 1
						tl = 0.0
				1:
					go(bat.global_position)
					if m.hud.target == bat and tl > 0.4:
						m.use()
						if m.p.held == bat:
							print("  gegriffen nach %.1f s mit %d Haenden" % [t, m.p.hands_needed()])
							step = 2
							tl = 0.0
							i = 0
				2:
					var way := [Vector3(0, 0, -26.5), Vector3(0, 0, -23.5), Vector3(0, 0, -9.5), Vector3(0, 0, -5.5), Vector3(3.6, -1.2, 3.2)]
					go(way[i])
					if m.p.com.distance_to(way[i]) < 0.8:
						i += 1
						if i == way.size():
							print("  am Netz nach %.1f s, Batterie noch in der Hand: %s, Stoesse %d" % [t, m.p.held == bat, m.p.stats.hard_hits])
							m.p.throw_held(Vector3(0.6, -0.2, 1).normalized() * 0.4)
							step = 3
							m.p.move = Vector3.ZERO
				3:
					wait += dt
					if m.hud.done.has("batteriekern") or wait > 4.0:
						print("== bergen: %s in %.1f s, %d Cr" % ["GEBORGEN" if m.hud.done.has("batteriekern") else "NICHT IM NETZ", t, m.hud.credits])
						return true
			if t > 50.0:
				print("== bergen: ZEIT UM in Schritt %d.%d bei %s, Batterie %s, gehalten %s, Ziel %s" % [step, i, m.p.com, bat.global_position, m.p.held, m.hud.target.title if m.hud.target else "-"])
				return true
	return false

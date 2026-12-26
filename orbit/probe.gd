extends SceneTree
## Messungen zum Orbit-Prototyp: godot --headless --fixed-fps 60 --path . -s orbit/probe.gd -- NAME
## halt, lauf, schnitt [still], sprung [starr] [vorhalten], kisten [hart], klemm, schaden; mit Fenster: tempo [still], bilder
## Gemessen wird am Kahn (a), gerammt vom Schlepper (b). Das Uhrwerk allein prueft uhrprobe.gd.
const Feld := preload("res://orbit/feld.gd")
const System := preload("res://orbit/system.gd")
var m: Node
var p: Player
var t := 0
var art := ""
var arg: PackedStringArray
var a: Node3D
var b: Node3D
var d := {}
var ms: Array[float] = []
var uhr := 0
var _durch := 0


func _initialize() -> void:
	arg = OS.get_cmdline_user_args()
	art = arg[0]
	Feld.zu = art == "kisten"
	Feld.still = arg.has("still")
	for x in arg:
		if x.begins_with("ort") and x.length() > 3:
			Feld.ort = int(x.substr(3))
	m = load("res://orbit/orbit.tscn").instantiate()
	m.bot = true
	root.add_child(m)


func _lokal(x: Vector3) -> Vector3:
	return a.global_transform.affine_inverse() * x


func _setz(at: Vector3, blick: Vector3, r: Node3D = null, v := Vector3.ZERO) -> void:
	r = r if r else a
	var q: Vector3 = r.global_transform * at
	var f: Basis = r.global_basis * Basis.looking_at(blick, Vector3.UP if absf(blick.y) < 0.9 else Vector3.RIGHT)
	m.cam.rot = f
	p.view = f
	p.teleport(q, f, r.tempo(q) + r.global_basis * v)


func _physics_process(_dt: float) -> bool:
	if m == null or m.p == null or not m.p.is_node_ready():
		return false
	p = m.p
	if art != "reise" or t < 100: # unterwegs gibt es nur das eigene Schiff
		a = m.level.koerper[1]
		b = m.level.koerper[4]
		if arg.has("wrack"): # statt des Kahns die Triebwerkssektion
			a = m.level.koerper[5]
		if arg.has("modul") or arg.has("boden"):
			a = m.level.koerper[0]
	t += 1
	if t == 1 and art in ["halt", "lauf", "schnitt", "sprung"]:
		for l: Loot in Loot.all.duplicate():
			l.free()
	if _durch > 0:
		_durch -= 1
		if _durch == 0:
			for n in b.teile_da.get_children():
				if n is AnimatableBody3D:
					n.collision_layer = Player.LAYER_WORLD
	return call(art)


func _pfoten() -> float:
	var weit := 0.0
	var sp := p.get_world_3d().direct_space_state
	for l in p.limbs:
		if l.state == Player.PLANT:
			var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(l.foot + l.normal * 0.3, l.foot - l.normal * 0.3, 1))
			weit = maxf(weit, 0.0 if h.is_empty() else absf((h.position as Vector3).distance_to(l.foot) - 0.02))
	return weit


func halt() -> bool:
	if t == 5:
		_setz(Vector3(-0.9, 0, -1.5), Vector3(0, 0, -1))
		d = {"p": 0.0, "n": 0, "weg": 0.0, "w0": Vector3.ZERO}
	p.brake = t > 5
	if t == 180:
		d.o = _lokal(p.com)
		d.w0 = p.com
	if arg.has("genau") and t % 300 == 0:
		print("halt %d s: %s, Halt %d, rel %.2f, Schiff %s, dreht %.3f, zustand %s" % [t / 60, _lokal(p.com).snapped(Vector3.ONE * 0.01), p.planted(), p.vel.length(), p.schiff.titel if p.schiff else "-", a.w.length(), p.limbs.map(func(l: Variant) -> int: return l.state)])
	if t > 180:
		d.p = maxf(d.p, _pfoten())
		d.n += int(p.planted() > 0)
		d.weg = maxf(d.weg, _lokal(p.com).distance_to(d.o))
	if t == 180 + 3600:
		print("halt: 60 s, Pfoten hoechstens %.1f cm daneben, Halt in %d %% der Zeit, im Rumpf hoechstens %.2f m gewandert, in der Welt %.1f m, harte Stoesse %d" % [d.p * 100, d.n / 36, d.weg, p.com.distance_to(d.w0), p.stats.hard_hits])
		return true
	return false


func lauf() -> bool:
	if t == 5:
		_setz(Vector3(0, 0, 2.6), Vector3(0, 0, -1))
	m.cam.ref_up = a.global_basis.y
	if t > 5: # innen nach vorn und zurueck
		p.move = Vector3(0, 0, -1) if (t / 180) % 2 == 0 else Vector3(0, 0, 1)
	if t % 90 == 0:
		print("lauf %.1f s: Rumpf %s, relativ %.1f m/s, Halt %d" % [t / 60.0, _lokal(p.com).snapped(Vector3.ONE * 0.1), p.vel.length(), p.planted()])
	return t > 900


## Von der Mitte zum naechsten Schiff: warten, bis eines nah ist, vorhalten, springen. starr: nur abstossen, danach treiben.
func sprung() -> bool:
	if t == 1:
		d = {"los": 0, "gas": 1.0, "min": 99.0, "ok": 0, "n": 0, "zeit": 0.0, "warten": 0, "ab": 60}
	if t == 5:
		_setz(Vector3(3.2, 0, 3.0), Vector3(1, 0, 0), m.level.koerper[0])
	p.brake = d.los == 0
	if d.los == 0:
		p.move = Vector3.ZERO
		if t < d.ab:
			return false
		for r in m.level.koerper:
			if r != p.schiff and r.luecke(p.com) < 14.0 and r.bahn.masse > (0.0 if arg.has("alle") else 10.0):
				d.ziel = r
				d.los = t
				d.min = 99.0
				d.gas = 1.0
				d.warten = maxi(d.warten, t - d.ab)
				return false
		return t > 200000
	var r: Node3D = d.ziel
	var weit: float = r.luecke(p.com)
	d.min = minf(d.min, weit)
	d.gas = minf(d.gas, p.gas)
	if t == d.los + 1 or not arg.has("starr"):
		var hin: Vector3 = r.global_position - p.com
		if arg.has("vorhalten") and p.schiff != r:
			var gegen: Vector3 = r.v - p.bezug
			for k in 3:
				hin = r.global_position - p.com + gegen * hin.length() / 3.6
		d.hin = hin.normalized()
	p.view = Basis.looking_at(d.hin, Vector3.UP)
	p.move = Vector3.ZERO if arg.has("starr") and t > d.los + 40 else Vector3(0, 0, -1)
	var da: bool = p.schiff == r and weit < 1.0
	if da or t > d.los + 1200:
		d.n += 1
		d.ok += int(da)
		if da:
			d.zeit += (t - d.los) / 60.0
		d.low = minf(d.get("low", 1.0), d.gas)
		if arg.has("genau"):
			print("sprung %d zu %s: %s, %.1f s, naechster Abstand %.1f m, gewartet %.0f s" % [d.n, r.titel, da, (t - d.los) / 60.0, d.min, (d.los - d.ab) / 60.0])
		if d.n == 16:
			print("sprung %s: %d von 16 angekommen, im Mittel %.1f s, Duese runter bis %d %%, laengstes Warten %.0f s, harte Stoesse %d" % [" ".join(arg.slice(1)), d.ok, d.zeit / maxi(d.ok, 1), d.low * 100, d.warten / 60.0, p.stats.hard_hits])
			return true
		d.los = 0
		d.ab = t + 120
		_setz(Vector3(3.2, 0, 3.0), Vector3(1, 0, 0), m.level.koerper[0])
	return false


func schnitt() -> bool:
	var jetzt := Time.get_ticks_usec()
	if t > 160:
		d.tick = maxf(d.get("tick", 0.0), (jetzt - uhr) / 1000.0)
	uhr = jetzt
	if t == 5:
		if arg.has("wrack"):
			_setz(Vector3(-6.4, 1.9, -4.9), Vector3(1, 0, 0))
		elif arg.has("modul"): # Hohlmond, Seitenwand der Schleuse
			_setz(Vector3(3.8, 28.7, -3.0), Vector3(0, 0, 1))
		elif arg.has("boden"): # Grubenmond, neben der Schleuse
			_setz(Vector3(8.2, 26.5, 0.0), Vector3(0, -1, 0))
		else:
			_setz(Vector3(-0.7, 0, -1.75), Vector3(-1, 0, 0))
	if t > 5 and t < 120:
		p.brake = true
	if t == 90:
		m.tool.pick(CutTool.RECT)
		d.blick = a.global_basis.inverse() * m.cam.rot
	if t == 120:
		m.cut_down = true
	if t == 122:
		d.ecke = _lokal(p.aim_point)
	if t > 122 and t <= 152:
		m.cam.rot = a.global_basis * (d.blick as Basis) * Basis(Vector3.UP, -(t - 122) * 0.0085) * Basis(Vector3.RIGHT, -(t - 122) * 0.0085)
	if t == 156:
		d.ecke2 = _lokal(p.aim_point)
		m.cut_down = false
	if arg.has("genau") and t in [121, 125, 140, 155, 157, 158, 175]:
		print("schnitt %d: Form %d, zeichnet %s, hat %s, zu weit %s, a %s, b %s, Bedarf %.2f, laeuft %s, Schulter %.2f" % [t, m.tool.mode, m.tool.drawing, m.tool._has, m.tool.too_far, m.tool._a, m.tool._b, m.tool.need, m.tool.running, p.limbs[1].shoulder().distance_to(p.aim_point)])
	if arg.has("genau") and t % 120 == 0 and t < 900:
		var q: Array = a.teile.filter(func(x: Variant) -> bool: return x.last_tick > 0)
		print("schnitt %d: laeuft %s %.2f, geschnitten %s, Statistik %s" % [t, m.tool.running, m.tool.done, q.map(func(x: Variant) -> Array: return [x.node.get_meta("was"), x.wedges.size(), x.fresh.size(), snappedf(x.hold, 0.01), x.task]), m.level.cutter.stats])
	if t > 160 and not d.has("frei"):
		for l in Loot.all:
			if l.piece:
				d.frei = t
				var c := _lokal(l.global_position)
				var bx: Vector3 = l.mesh_i.mesh.get_aabb().size
				d.l = l
				print("schnitt: Stueck %s m gross, Mitte im Rumpf %s, gezeichnet %s bis %s, nach %.1f s, Tempo gegen Rumpf %.2f m/s" % [bx.snapped(Vector3.ONE * 0.01), c.snapped(Vector3.ONE * 0.001), (d.ecke as Vector3).snapped(Vector3.ONE * 0.01), (d.ecke2 as Vector3).snapped(Vector3.ONE * 0.01), (t - 156) / 60.0, (l.linear_velocity - a.tempo(l.global_position)).length()])
	if t > 2400:
		if not d.has("frei"):
			print("schnitt: langsamster Schnitt %s ms, laengster Tick %.0f ms" % [m.level.cutter.stats.slowest, d.get("tick", 0.0)])
			print("schnitt: nichts gefallen, Hinweis '%s', Bedarf %.2f, Zeichnung %s %s" % [m.tool.note, m.tool.need, d.get("ecke"), d.get("ecke2")])
			return true
	if d.has("frei") and t == d.frei + 120:
		var sp := p.get_world_3d().direct_space_state
		var mid: Vector3 = ((d.ecke as Vector3) + (d.ecke2 as Vector3)) * 0.5
		var q := PhysicsRayQueryParameters3D.create(a.global_transform * (mid + Vector3(0.6, 0, 0)), a.global_transform * (mid - Vector3(0.6, 0, 0)), 1)
		print("schnitt: langsamster Schnitt %s ms, laengster Tick %.0f ms" % [m.level.cutter.stats.slowest, d.tick])
		print("schnitt: Loch %s, Teile am Rumpf %d" % ["offen" if sp.intersect_ray(q).is_empty() else "zu", a.teile.size()])
		return true
	return false


## Kahn und Schlepper aufs Ramm-Mass bringen: B steht seitlich an A und faehrt mit eile auf ihn zu.
func _rammen(weg: Vector3, eile: float) -> void:
	var x: RefCounted = b.bahn
	var y: RefCounted = a.bahn
	m.level.uhr._sperre.clear()
	x.ziel = null
	y.ziel = null
	y.schub_v = Vector3.ZERO
	m.level.uhr._versetzen(x, y.lage.origin + a.global_basis * weg - x.lage.origin)
	x.schub_v += y.v - x.v - (a.global_basis * weg).normalized() * eile
	x.lage = m.level.uhr._lage(x)
	x.v = y.v
	m.level.uhr.kurs(x, y, eile)
	_durch = 4 # das Versetzen selbst darf nichts anstossen
	for n in b.teile_da.get_children():
		if n is AnimatableBody3D:
			n.collision_layer = 0


func kisten() -> bool:
	if t == 2:
		d = {"n": 0, "k": [], "stufen": [0, 0, 0], "v": 0.0, "weg": 0.0}
		for k in 33:
			var l := Loot.make("j_frachtkiste", "Kiste", 8.0, 1)
			l.transform = a.global_transform * Transform3D(Basis.IDENTITY, Vector3(-1.2 + (k % 4) * 0.8, -1.0 + (k / 4 % 3) * 0.9, -2.9 + (k / 12) * 2.0))
			m.level.add_child(l)
			l.linear_velocity = a.tempo(l.global_position)
		a.stoss.connect(func(s: int, v: float, _w: Vector3) -> void:
			d.n += 1
			d.stufen[s] += 1
			d.v = maxf(d.v, v))
	if t == 300:
		for l in Loot.all:
			if a.drin(l.global_position):
				d.k.push_back([l, _lokal(l.global_position)])
	if t > 2 and t < 900: # ruckt der Rumpf, ohne dass es gekracht hat?
		var dv: float = (a.v - d.get("va", a.v)).length() * 60.0
		if dv > 0.7:
			print("kisten: Tick %d, Ruck %.1f m/s2, nah %s, Drehung %.3f" % [t, dv, a.nah, a.w.length()])
		if t % 120 == 0 and d.k.size():
			var weit := 0.0
			for q: Array in d.k:
				weit = maxf(weit, (q[1] as Vector3).distance_to(_lokal(q[0].global_position)))
			print("kisten: Tick %d, gewandert %.2f m" % [t, weit])
	if t in [4, 6, 10, 20, 40, 58, 62, 90, 118, 122, 200, 290] and arg.has("genau"):
		var su := Vector3.ZERO
		var mx := 0.0
		var nz := 0
		for l: Loot in Loot.all:
			if a.drin(l.global_position):
				var rv: Vector3 = l.linear_velocity - a.tempo(l.global_position)
				su += rv
				mx = maxf(mx, rv.length())
				nz += 1
		print("kisten: Tick %d, %d drin, Mittel %s, schnellste %.2f, nah %s, v %s" % [t, nz, (su / maxf(nz, 1)).snapped(Vector3.ONE * 0.01), mx, a.nah, a.v.snapped(Vector3.ONE * 0.01)])
	d.va = a.v
	if t == 900: # zehn Sekunden Ruhe: liegt noch alles, wo es war?
		for q: Array in d.k:
			d.weg = maxf(d.weg, (q[1] as Vector3).distance_to(_lokal(q[0].global_position)))
	if t > 300:
		for q: Array in d.k:
			var v: float = q[0].linear_velocity.length()
			if v > d.get("vk", 0.0):
				d.vk = v
				if v > 6.0:
					print("kisten: Tick %d, Kiste %.1f m/s bei %s, Luecke Kahn %.2f, Schlepper %.2f" % [t, v, _lokal(q[0].global_position).snapped(Vector3.ONE * 0.1), a.luecke(q[0].global_position), b.luecke(q[0].global_position)])
	if t % 60 == 0:
		p.teleport(a.global_transform * Vector3(0, 9, 0), Basis.IDENTITY, a.v)
	if t > 900 and t % 300 == 0 and d.n < 10:
		_rammen(Vector3([-1, 1][d.n % 2] * 9.0, 0, sin(d.n) * 2.0), 0.4 + d.n * (0.06 if not arg.has("hart") else 0.3))
	if t > 900 and (d.n >= 10 and t % 300 == 250 or t > 9000):
		var drin := 0
		var fern := 0.0
		for q: Array in d.k:
			drin += int(a.drin(q[0].global_position))
			fern = maxf(fern, a.luecke(q[0].global_position))
		print("kisten: %d von %d noch im Rumpf nach %d Stoessen %s, haertester %.1f m/s, weiteste %.2f m ausserhalb, in Ruhe hoechstens %.2f m gewandert, Platten am Rumpf %d von 14, schnellste Kiste %.1f m/s" % [drin, d.k.size(), d.n, d.stufen, d.v, fern, d.weg, a.teile_da.get_children().filter(func(n: Node) -> bool: return n.get_meta("was", "") == "huellenfeld").size(), d.vk])
		return true
	return false


## Marder steht aussen am Kahn, der Schlepper kommt genau dort an.
func klemm() -> bool:
	if t == 1:
		d = {"n": 0, "fest": 0, "bums": 0}
		a.stoss.connect(func(_s: int, _v: float, _w: Vector3) -> void: d.bums += 1)
	var k := t % 600
	if t > 5 and k == 5:
		p.teleport(a.global_transform * Vector3(0, 30, 0), Basis.IDENTITY, a.v)
	if t > 5 and k == 10:
		_rammen(Vector3(-6.4, (d.n % 5) * 0.4 - 0.8, (d.n % 7) * 0.4 - 1.2), 0.8)
	if t > 5 and k == 14:
		_setz(Vector3(-2.35, 0, -1.7), Vector3(0, 0, -1))
	p.brake = true
	if k == 15:
		d.wand = false
		d.innen = false
	if k > 15:
		for r: Node3D in [a, b]:
			var q: Vector3 = r.global_transform.affine_inverse() * p.com
			var luke: bool = q.x > r.innen.x - 0.6 and absf(q.y) < 0.8 and absf(q.z - r.innen.z * 0.5) < 0.8
			if r.drin(p.com) and not d.innen:
				d.innen = true
				if k < 20: # schon beim Hinstellen im Rumpf: zaehlt nicht
					continue
				d.luke = d.get("luke", 0) + int(luke)
				d.wand = not luke
				if not luke:
					print("klemm: Fall %d, Tick %d, %s bei %s" % [d.n, k, r.titel, q.snapped(Vector3.ONE * 0.01)])
	if k == 599:
		d.n += 1
		var fern := p.com.distance_to(a.global_position)
		if d.wand or fern > 40.0 or not p.com.is_finite():
			d.fest += 1
			print("klemm: Fall %d, im Kahn %s, im Schlepper %s, Entfernung %.0f m" % [d.n - 1, _lokal(p.com).snapped(Vector3.ONE * 0.1), (b.global_transform.affine_inverse() * p.com).snapped(Vector3.ONE * 0.1), fern])
		if d.n == 15:
			print("klemm: 15 Mal, %d Mal durch eine Wand gedrueckt oder weggeschossen, %d Mal durch die offene Luke hinein, groesster Stoss %.1f m/s, harte Stoesse %d, Rumpfkontakte %d" % [d.fest, d.get("luke", 0), p.stats.max_hit, p.stats.hard_hits, d.bums])
			return true
	return false


## Folgen je Stufe: was reisst ab?
func schaden() -> bool:
	if t == 1:
		d = {"n": 0, "alt": 0}
		a.stoss.connect(func(s: int, v: float, _w: Vector3) -> void:
			d.n += 1
			d.s = s
			d.v = v)
	if t % 60 == 0:
		p.teleport(a.global_transform * Vector3(0, 10, 0), Basis.IDENTITY, a.v)
	if t > 5 and t % 500 == 10:
		d.alt = a.teile.size()
		d.p = Loot.all.size()
		_rammen(Vector3(-9.0, 0, 1.5), [0.3, 0.8, 1.6][t / 500 % 3])
	if t % 500 == 499:
		print("schaden: Stufe %s mit %.2f m/s, Teile am Kahn %d -> %d, lose Stuecke %d -> %d" % [d.get("s"), d.get("v", 0.0), d.alt, a.teile.size(), d.p, Loot.all.size()])
	if t == 100 and arg.has("bild"):
		pass
	return t > 1500


func tempo() -> bool:
	if t == 5:
		if arg.has("labor"):
			_setz(Feld.Monde.platz("frost_a") * Vector3(0.4, 1.5, 3.6), Vector3(-0.2, -0.15, 1), m.level.koerper[0])
		elif arg.has("hoehle"):
			_setz(Vector3(12, 3, 4), Vector3(-1, -0.25, -0.3), m.level.koerper[0])
		elif arg.has("kuppel"):
			_setz(Feld.Monde.platz("grube_a") * Vector3(0, 1.5, -4.2), Vector3(0.3, -0.15, -1), m.level.koerper[0])
		elif arg.has("innen"):
			_setz(Vector3(0.2, 0, 2.6), Vector3(-0.2, -0.05, -1))
		else:
			_setz(Vector3(3.4, 0.4, 4.5), Vector3(0.3, 0.0, -1), m.level.koerper[0])
		uhr = Time.get_ticks_usec()
	p.brake = true
	if t == 20: # einzelne Kostentreiber ausschalten
		var h: Node3D = m.level.himmel
		for x in arg:
			match x:
				"ohnestaub": h.get_meta("mm").visible_instance_count = 0; h._stoff.shader = null
				"ohnehimmel":
					h.visible = false
					h.set_process(false)
				"ohneschiffe":
					for r in m.level.koerper.slice(1):
						r.visible = false
						r.teile_da.visible = false
				"ohneschatten": m.level._sun.shadow_enabled = false
				"ohneui": m.hud.visible = false
				"ohnelicht":
					for n in m.level.koerper[0].teile_da.get_children():
						if n is OmniLight3D:
							n.visible = false
				"ohnelampe": m.view.lamp.visible = false
				"ohnemoebel":
					for n in m.level.koerper[0].teile_da.get_children():
						n.visible = not n.has_meta("innen")
				"ohneboden": m.level.koerper[0].teile_da.get_child(0).visible = false
				"ohnemodule":
					for n in m.level.koerper[0].teile_da.get_children():
						n.visible = not String(n.get_meta("was", "")).begins_with("mb_")
	return false


func _process(_dt: float) -> bool:
	if art == "tempo" and t > 120:
		var j := Time.get_ticks_usec()
		ms.push_back((j - uhr) / 1000.0)
		uhr = j
		if t > 900:
			ms.pop_front()
			var sum := 0.0
			for x in ms:
				sum += x
			ms.sort()
			print("tempo %s: %.1f fps im Mittel, schlechtestes Prozent %.1f fps, Physik %.1f ms, Skripte %.1f ms, %d Zeichenaufrufe, %d Dreiecke" % [" ".join(arg.slice(1)), 1000.0 * ms.size() / sum, 1000.0 / ms[int(ms.size() * 0.99)], Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
			return true
	return false


func bilder() -> bool:
	p.brake = true
	match t:
		5: _setz(Vector3(3.6, 1.2, 6.5), Vector3(-0.72, -0.1, -0.62), m.level.koerper[0])
		200: _foto("planet")
	# je Wrack ein Bild aus der Naehe
	var k := (t - 210) / 130
	if t >= 210 and k < 6:
		var liste: Array = m.level.koerper.filter(func(r: Node3D) -> bool: return r.offen or r.einzeln)
		if k >= liste.size():
			return true
		var r: Node3D = liste[k]
		if (t - 210) % 130 == 0:
			var ab: Vector3 = Vector3(1, 0.55, 0.9).normalized() * (r.halb.length() + 5.0)
			_setz(ab, -ab.normalized(), r)
		if (t - 210) % 130 == 125:
			_foto("wrack%d" % k)
	return k >= 6


func _monddings() -> Node3D:
	return m.level.koerper[0]


## Bodenhoehe unter dem Marder entlang der Anziehung
func _ueber_boden() -> float:
	var mond := _monddings()
	var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.com, mond.global_position, 1))
	return p.com.distance_to(h.position) if not h.is_empty() else 99.0


## Auf einem Mond: fallen lassen, landen, einmal herumlaufen, abspringen
func mond() -> bool:
	var o := _monddings()
	if t == 5:
		d = {"phase": 0, "weg": 0.0, "hoch": 0.0, "von": t, "luft": 0, "alt": Vector3.ZERO, "schritte": 0}
		var n := (Vector3(0.25, 0.35, -0.9) if not arg.has("spalte") else Vector3(0.3, 0.74, 0.67)).normalized()
		p.teleport(o.global_position + n * (o.mond.r + 9.0), Basis.looking_at(n.cross(Vector3.RIGHT).normalized(), n))
	if t < 6:
		return false
	var up: Vector3 = (p.com - o.global_position).normalized()
	match d.phase:
		0: # fallen
			p.move = Vector3.ZERO
			if p.planted() >= 2 and p.vel.length() < 0.4 or t - d.von > 2400:
				print("mond %s: gelandet nach %.1f s, groesster Stoss %.1f m/s, harte Stoesse %d, Pfoten %d, %.2f m ueber dem Boden" % [o.titel, (t - d.von) / 60.0, p.stats.max_hit, p.stats.hard_hits, p.planted(), _ueber_boden()])
				d.phase = 1
				d.von = t
				d.alt = p.com
				d.vorn = -p.chest.global_basis.z
		1: # laufen: immer geradeaus um den Mond
			d.vorn = ((d.vorn as Vector3) - up * up.dot(d.vorn)).normalized()
			p.view = Basis.looking_at(d.vorn, up)
			p.move = Vector3(0, 0, -1)
			d.weg += p.com.distance_to(d.alt)
			d.alt = p.com
			var h := _ueber_boden()
			d.hoch = maxf(d.hoch, h if h < 90.0 else 0.0)
			d.luft += int(h > 1.5)
			if t - d.von > 3000:
				print("mond %s: gelaufen %.0f m in 50 s, hoechstens %.1f m ueber dem Boden, in %d %% der Zeit weiter als 1,5 m, harte Stoesse %d" % [o.titel, d.weg, d.hoch, 100 * d.luft / 3000, p.stats.hard_hits])
				d.phase = 2
				d.von = t
		2: # stehen
			p.move = Vector3.ZERO
			if t - d.von == 240:
				d.alt = p.com
			if t - d.von > 840:
				print("mond %s: steht, in 10 s %.2f m gewandert, %.2f m ueber dem Boden, Pfoten %d" % [o.titel, p.com.distance_to(d.alt), _ueber_boden(), p.planted()])
				d.phase = 3
				d.von = t
				d.hoch = 0.0
				d.dauer = 45 if not arg.has("weit") else 200
		3, 4: # springen: erst kurz, dann mit Sprint und gedrueckter Taste
			p.view = Basis.looking_at(up, d.vorn)
			var dt_ := t - int(d.von)
			p.sprint = d.phase == 4
			p.move = Vector3(0, 0, -1) if dt_ < (35 if d.phase == 3 else 150) else Vector3.ZERO
			d.hoch = maxf(d.hoch, p.com.distance_to(o.global_position) - o.mond.r)
			if dt_ > 60 and p.planted() >= 2 and p.vel.length() < 0.5 or dt_ > 1500:
				print("mond %s: %s, bis %.1f m hoch, %s nach %.1f s" % [o.titel, "kurzer Sprung" if d.phase == 3 else "Sprint nach oben", d.hoch, "wieder unten" if p.planted() >= 2 else "im Orbit", dt_ / 60.0])
				d.phase += 1
				d.von = t
				d.hoch = 0.0
				p.sprint = false
		5: return true
	return false


## Fotos von einem Mond: von aussen, vom Boden, aus der Basis. Orte in Bauplatz- oder Weltmassen
func mondbilder() -> bool:
	var o := _monddings()
	var n: String = o.titel
	var g := Transform3D.IDENTITY
	var w := func(platz: String, von: Vector3, nach: Vector3) -> Array:
		var x: Transform3D = Feld.Monde.platz(platz) if platz != "" else g
		return [x * von, x * nach, x.basis.y if platz != "" else von.normalized()]
	var liste: Array = {
		"Grubenmond": [w.call("", Vector3(30, 38, 26), Vector3(0, 8, 0)), w.call("grube_a", Vector3(9.5, 2.2, 7.5), Vector3(0, 1.5, -1)), w.call("grube_a", Vector3(0, 1.7, -4.0), Vector3(1.5, 0.9, -7.5)), w.call("grube_c", Vector3(3.5, 3.0, 7.5), Vector3(0, 3.0, 0)), w.call("grube_b", Vector3(8, 3.0, 5), Vector3(0, 0.5, 0)), w.call("grube_a", Vector3(1.5, 1.6, 8.0), Vector3(-1, 1.2, 3.5))],
		"Frostmond": [w.call("", Vector3(-26, 34, 32), Vector3(0, 8, 6)), w.call("frost_a", Vector3(8.5, 2.0, 7.5), Vector3(0, 1.3, 0)), w.call("", Vector3(11, 24.5, 21.5), Vector3(0, 19.0, 17.5)), w.call("frost_b", Vector3(-7, 2.4, -6), Vector3(0, 1.4, 2)), w.call("frost_b", Vector3(0, 1.6, -0.5), Vector3(0, 1.0, 5)), w.call("frost_a", Vector3(0.6, 1.6, 3.2), Vector3(-0.5, 1.0, 6.6))],
		"Hohlmond": [w.call("", Vector3(62, 8, 12), Vector3(0, 0, 0)), w.call("", Vector3(17, 3, 4), Vector3(-10, -3, -2)), w.call("", Vector3(2, -9, 9), Vector3(-6, -8, -12)), w.call("", Vector3(-3, 6, 10), Vector3(-12, -4, -4)), w.call("hohl_h", Vector3(7, 2.4, 7), Vector3(0, 1.2, 0)), w.call("hohl_f", Vector3(7.5, 2.0, 0), Vector3(-2, 5, 0))]}[n]
	var k := (t - 60) / 90
	if t < 60:
		return false
	if k >= liste.size():
		return true
	var q: Array = liste[k]
	p.brake = true
	if (t - 60) % 90 == 0:
		m.view.visible = false
		p.teleport(o.global_position + q[0], Basis.looking_at((q[1] - q[0]).normalized(), q[2]))
	m.cam.focus = null
	# feste Kamera genau dort, ohne Marder davor
	if d.get("cam") == null:
		d.cam = Camera3D.new()
		d.cam.fov = 75.0
		d.cam.far = 900.0
		m.add_child(d.cam)
		d.cam.make_current()
		m.hud.visible = false
	d.cam.global_transform = Transform3D(Basis.looking_at((q[1] - q[0]).normalized(), q[2]), o.global_position + q[0])
	d.cam.reset_physics_interpolation()
	if (t - 60) % 90 == 85:
		_foto("mond_%s_%d" % [n.to_lower(), k])
		print("mondbilder %s %d: %d fps" % [n, k, Performance.get_monitor(Performance.TIME_FPS)])
	return false


## Zehn Schnitte in den Mondboden an verschiedenen Stellen, die Haelfte genau auf einer Grenze zwischen zwei Schollen
func graben() -> bool:
	var o := _monddings()
	if t == 5:
		d = {"n": 0, "von": 6, "ok": 0, "zeit": 0.0, "lang": 0.0, "tick": 0.0}
	if t < 6:
		return false
	var jetzt := Time.get_ticks_usec()
	var k: int = t - int(d.von)
	if k > 60:
		d.tick = maxf(d.tick, (jetzt - uhr) / 1000.0)
	uhr = jetzt
	if k == 0:
		var r: PackedVector3Array = Feld.Boden._richtungen()
		var i: int = 3 + d.n * 7
		var n := r[i]
		if d.n % 2: # Mitte zwischen dieser und der naechsten Scholle
			var nah := r[0]
			for q in r:
				if q != n and q.dot(n) > nah.dot(n) or nah == n:
					nah = q
			n = (n + nah).normalized()
		var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o.global_position + n * 45.0, o.global_position, 1))
		if h.is_empty() or not (h.collider as Node).has_meta("scholle"):
			d.n += 1
			d.von = t + 1
			return d.n >= 10
		d.wo = h.position
		d.da = Loot.all.size()
		var quer := n.cross(Vector3.RIGHT if absf(n.x) < 0.8 else Vector3.UP).normalized()
		d.f = Basis.looking_at(-n, quer)
		d.auf = (h.position as Vector3) + n * 1.15
	p.cutting = false
	p.brake = true
	if k < 260:
		p.teleport(d.auf, d.f)
	if k == 0:
		m.cam.rot = d.f
	if k == 60:
		m.tool.pick(CutTool.RECT)
		m.cam.rot = d.f * Basis(Vector3.UP, 0.05) * Basis(Vector3.RIGHT, 0.05)
	if k == 90:
		m.cut_down = true
	if k > 95 and k <= 115:
		m.cam.rot = (d.f as Basis) * Basis(Vector3.UP, 0.05 - (k - 95) * 0.006) * Basis(Vector3.RIGHT, 0.05 - (k - 95) * 0.006)
	if k == 122:
		m.cut_down = false
	var frei := Loot.all.filter(func(l: Variant) -> bool: return l.piece and l.global_position.distance_to(d.wo) < 2.0)
	if k > 125 and frei.size() or k > 1500:
		var da := frei.size() > 0
		d.ok += int(da)
		d.zeit += k / 60.0 - 2.0
		print("graben %s: Stelle %d %s, %s nach %.1f s, %s, Hinweis '%s'" % [o.titel, d.n, "auf der Grenze" if d.n % 2 else "in der Mitte", "geloest" if da else "NICHT geloest", k / 60.0 - 2.0, frei.map(func(l: Variant) -> String: return "%s %s" % [l.title, (l.mesh_i.mesh.get_aabb().size as Vector3).snapped(Vector3.ONE * 0.01)]), m.tool.note])
		m.tool.cancel()
		for l: Loot in frei:
			l.queue_free()
		d.n += 1
		d.von = t + 1
		if d.n >= 10:
			print("graben %s: %d von 10 geloest, langsamste Rechnung %s ms, laengster Ruck %.0f ms" % [o.titel, d.ok, m.level.cutter.stats.slowest, d.tick])
			return true
	return false


## In jedes Haus an der Innenwand des Hohlmonds hineinfliegen, dazu ins Gewaechshaus
func haeuser() -> bool:
	var o := _monddings()
	if t == 5:
		d = {"k": 0, "von": t, "liste": o.teile_da.get_children().filter(func(n: Node) -> bool: return n.get_meta("was", "") in ["mt_haengehaus", "mb_gewaechshaus"]), "ok": 0}
	if t < 6:
		return false
	var n: Node3D = d.liste[d.k]
	var x := n.global_transform
	var h: Vector3 = (n.get_child(1) as MeshInstance3D).mesh.get_aabb().size * 0.5
	var k: int = t - int(d.von)
	var tuer := Vector3(0, 1.45 - h.y, -h.z)
	if k == 1:
		var frei: bool = p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(x * (tuer + Vector3(0, 0, -3.0)), x * (tuer + Vector3(0, 0, 0.8)), 1)).is_empty()
		d.frei = frei
		p.teleport(x * (tuer + Vector3(0, 0, -2.2)), x.basis * Basis.IDENTITY.rotated(Vector3.UP, PI))
	var z: Vector3 = x * (tuer + Vector3(0, 0, 2.0))
	var hin := z - p.com
	p.view = Basis.looking_at(hin.normalized(), x.basis.y)
	p.slow = true
	p.move = Vector3(0, 0, -1) if k > 5 else Vector3.ZERO
	if hin.length() < 0.6 or k > 1200:
		var da := hin.length() < 0.6
		d.ok += int(da)
		print("haeuser: %s %d %s nach %.1f s, Sichtlinie %s, zuletzt %s" % [n.get_meta("was"), d.k, "betreten" if da else "NICHT betreten", k / 60.0, "frei" if d.frei else "versperrt", (x.affine_inverse() * p.com).snapped(Vector3.ONE * 0.1)])
		d.k += 1
		d.von = t
		if d.k >= (d.liste as Array).size():
			print("haeuser: %d von %d betreten" % [d.ok, d.liste.size()])
			return true
	return false


## Mondanlage in Gang setzen: Batteriekern ans Fach, Luecken flicken, Ware abwarten, verlassen und wiederkommen
func aufgabe() -> bool:
	var l: Node3D = m.level
	if t == 180:
		var netz: Netz = l.netz
		print("aufgabe %s: %s" % [_monddings().titel, l.anlage.zeilen().map(func(q: Array) -> String: return q[0])])
		for g: Netz.Geraet in netz.geraete.values():
			for f: Steckfach in g.faecher:
				var k := Loot.make("batteriekern", "Kern", 14.0, 90)
				k.is_module = true
				k.position = f.global_position + (f.global_position - _monddings().global_position).normalized() * 0.2
				l.add_child(k)
		for i in netz.straenge.size():
			var s: Netz.Strang = netz.straenge[i]
			for k: int in s.bruch.duplicate():
				var at: Vector3 = (s.wege[k][0] + s.wege[k][1]) * 0.5
				var hoch := at.distance_to(_monddings().global_position)
				var ueber := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + (at - _monddings().global_position).normalized() * 6.0, _monddings().global_position, 1))
				var q := netz.bruchstelle(at + Vector3(0.3, 0, 0), {"strom": "r_drahtspule", "wasser": "schlauchkupplung"}[s.medium])
				print("aufgabe: Luecke in %s, %d Stuecke, %.1f m lang, %.2f m ueber dem Boden, flickbar %s" % [s.medium, s.teile.size(), s.wege[k][0].distance_to(s.wege[k][1]), hoch - (ueber.position as Vector3).distance_to(_monddings().global_position) if ueber.size() else 9.0, q.size() > 0])
				if q.size():
					netz.flicken(q)
	if t == 350:
		print("aufgabe: danach %s" % [l.anlage.zeilen().map(func(q: Array) -> String: return q[0])])
	if t == 350 + 60 * 110:
		var w := Loot.all.filter(func(x: Variant) -> bool: return x.id in ["mk_erz", "mk_eiskern", "mk_topfpflanze"] and x.title in ["Erzbrocken", "Eiskern", "Frische Pflanze"])
		print("aufgabe: nach 110 s liegt an Ware da: %s" % [w.map(func(x: Variant) -> String: return x.title)])
		var s: Netz.Strang = l.netz.straenge[0] # Leitung durchtrennen
		(s.teile[0] as Node).queue_free()
	if t == 410 + 60 * 110:
		print("aufgabe: Leitung durchtrennt, %s" % [l.anlage.zeilen().map(func(q: Array) -> String: return q[0])])
		(l.anlage.stand as Dictionary).clear()
		l.netz.flicken([l.netz.straenge[0], 0, Vector3.ZERO])
	if t == 450 + 60 * 110:
		var o := _monddings()
		l.anlage.abbauen()
		var alt: Dictionary = l.anlage.stand[l.anlage.art]
		alt.uhr -= 400.0
		l._anlage_bauen(o, l.System.ORTE[l.ort].mitte)
	if t == 490 + 60 * 110:
		print("aufgabe: nach 400 s Abwesenheit %s, liegt da: %d" % [l.anlage.zeilen().map(func(q: Array) -> String: return q[0]), Loot.all.filter(func(x: Variant) -> bool: return x.title in ["Erzbrocken", "Eiskern", "Frische Pflanze"]).size()])
		return true
	return false


## Verkaufen im Bergekorb, Haendler betreten, Ladung und Beute merken
func handel() -> bool:
	var l: Node3D = m.level
	if t == 5:
		_setz(Vector3(0.6, 0, 1.6), Vector3(0, 0, -1))
		d = {"geld": m.hud.credits}
	p.brake = true
	if t == 60:
		var k := Loot.make("j_frachtkiste", "Testkiste", 6.0, 40)
		k.position = a.global_transform * (a.korb.get_center() as Vector3)
		l.add_child(k)
		k.linear_velocity = a.tempo(k.global_position)
		k.set_meta("gelegt", Engine.get_physics_frames())
	if t == 120:
		print("handel: Korb zahlt %d Cr, Beutel da %s" % [m.hud.credits - int(d.geld), Loot.all.any(func(x: Variant) -> bool: return x.id == "h_turnbeutel")])
		print("handel: Haendler am Ort: %s" % [l.koerper.filter(func(r: Node3D) -> bool: return System.BORD.get(r.bord, {}).has("haendler")).map(func(r: Node3D) -> String: return r.titel)])
		var b: Array = l._quellen.keys().filter(func(q: String) -> bool: return is_instance_valid(l._quellen[q]))
		d.b = b.size()
		var tb: Loot = m.rucksack.beutel if is_instance_valid(m.rucksack.beutel) else Loot.all.filter(func(x: Variant) -> bool: return x.id == "h_turnbeutel")[0]
		if tb != m.rucksack.beutel:
			m.rucksack.aufsetzen(tb)
		var ding := Loot.make(["h_tasse", "h_becher", "h_dose", "h_taschenlampe", "h_teddy", "schlauchkupplung"].filter(func(x: String) -> bool: return l.has_mesh(x))[0], "Testware", 0.5, 30)
		l.add_child(ding)
		var hinein: bool = m.rucksack.einstecken(ding)
		var alt: int = m.hud.credits
		m.rucksack.absetzen(false)
		var im_beutel: int = m.rucksack.inhalt.size()
		m.rucksack.beutel.global_position = a.global_transform * (a.korb.get_center() as Vector3)
		m.rucksack.beutel.freeze = false
		m._net()
		print("handel: Beutel eingesteckt %s, %d drin, im Korb +%d Cr, danach %d drin" % [hinein, im_beutel, m.hud.credits - alt, m.rucksack.inhalt.size()])
		var weg: Loot = l._quellen[b[0]]
		weg.free()
		l.einlagern(m.eigenes())
		print("handel: %d Beutestuecke am Ort, gemerkt als weg %d, Ladung im eigenen Schiff %d" % [d.b, l.fort.size(), l.fracht.size()])
		return true
	return false


## Durch die Schleuse in die Basis: Knoten, dann Kuppel (Grubenmond und Frostmond) oder nur Knoten (Hohlmond)
func basis() -> bool:
	var o := _monddings()
	var pl: Transform3D = o.global_transform * Feld.Monde.platz({"Grubenmond": "grube_a", "Frostmond": "frost_a", "Hohlmond": "hohl_h"}[o.titel])
	if t == 5:
		d = {"k": 0, "von": t, "ziele": [Vector3(8.0, 1.05, 0), Vector3(3.8, 1.1, 0), Vector3(0, 1.1, 0)] + ([] if o.titel == "Hohlmond" else [Vector3(0, 1.3, -5.0)]) + ([Vector3(0, 1.3, 5.0)] if o.titel != "Hohlmond" else [])}
		p.teleport(pl * Vector3(9.5, 1.3, 0), Basis.looking_at(-pl.basis.x, pl.basis.y))
	if t < 6:
		return false
	var z: Vector3 = pl * (d.ziele[d.k] as Vector3)
	var hin := z - p.com
	p.view = Basis.looking_at(hin.normalized(), pl.basis.y)
	p.slow = true
	p.move = Vector3(0, 0, -1) if hin.length() > 0.3 else Vector3.ZERO
	if hin.length() < 0.7 or t - d.von > 1500:
		print("basis %s: Ziel %d %s nach %.1f s, Ort %s, eng %.1f" % [o.titel, d.k, "erreicht" if hin.length() < 0.7 else "NICHT erreicht", (t - d.von) / 60.0, (pl.affine_inverse() * p.com).snapped(Vector3.ONE * 0.1), p.narrow])
		d.k += 1
		d.von = t
		if d.k >= d.ziele.size():
			var liegt := 0
			var tief := 0
			for l: Loot in Loot.all:
				if String(l.id).begins_with("mk_"):
					liegt += 1
					if arg.has("genau"):
						print("basis: %s schlaeft %s, %.3f m/s, dreht %.3f" % [l.title, l.sleeping, l.linear_velocity.length(), l.angular_velocity.length()])
					tief += int(l.global_position.distance_to(o.global_position) < o.mond.r - 6.0 and o.mond.hohl == 0.0)
			print("basis %s: %d lose Dinge, %d durch den Boden gefallen, %d Teile, schlafend %d" % [o.titel, liegt, tief, o.teile.size(), Loot.all.filter(func(l: Variant) -> bool: return l.sleeping).size()])
			return true
	return false


## Einmal durchs ganze System: Karte, Abflug, Flug, Ankunft an jedem Ort. bild: mit Fotos
func reise() -> bool:
	var jetzt := Time.get_ticks_usec()
	if d.has("n") and m.level.reise.size() and (jetzt - uhr) / 1000.0 > d.get("ruck", 0.0):
		d.ruck = (jetzt - uhr) / 1000.0
		d.ruck_t = m.level.reise.t
	uhr = jetzt
	if t == 5:
		_setz(Vector3(0.2, 0, 2.6), Vector3(0.9, 0.1, -0.5))
		d = {"n": 0, "start": 200, "alt": -1, "k": 0, "warten": 0}
	if t < 100:
		p.brake = true
		return false
	var l: Node3D = m.level
	if arg.has("bild") and t == 110:
		m.karte.auf()
		m.karte.waehlen(2)
	if arg.has("bild") and t == 150:
		_foto("karte")
		m.karte._weit = 22.0
	if arg.has("bild") and t == 190:
		_foto("karte_nah")
		m.karte.zu()
	if t < 200:
		return false
	p.brake = true
	if l.reise.is_empty():
		if d.warten > 0:
			d.warten -= 1
			if d.warten == 60 and arg.has("bild"):
				_blick(l)
			if d.warten == 20 and arg.has("bild"):
				_foto("ort%d" % l.ort)
			if d.warten == 15 and arg.has("bild"):
				_setz(Vector3(0.2, 0, 2.6), Vector3(0.9, 0.1, -0.5), d.mein)
			return false
		if d.n > 0:
			var frei := 0
			for x in Loot.all:
				frei += int(not x.freeze)
			print("reise: angekommen bei %s nach %.0f s, im Schiff %s, %d Schiffe, %d feste Teile, %d Loses, Kisten an Bord %d, harte Stoesse %d, laengster Ruck %.0f ms bei %.1f s" % [l.System.ORTE[l.ort].name, (t - d.start) / 60.0, p.schiff.titel if p.schiff else "-", l.koerper.size(), l.cutter.fixed.size(), frei, Loot.all.filter(func(x: Variant) -> bool: return p.schiff and p.schiff.drin(x.global_position)).size(), p.stats.hard_hits, d.get("ruck", 0.0), d.get("ruck_t", 0.0)])
			d.ruck = 0.0
		if d.n >= l.System.ORTE.size() or d.n > 0 and arg.has("kurz"):
			return true
		d.n += 1
		if arg.has("monde") and d.n < 6:
			d.n = 6
		d.start = t
		d.mein = p.schiff
		var warum: String = l.losfliegen(d.n % l.System.ORTE.size())
		if warum != "":
			print("reise: geht nicht: ", warum)
			return true
		d.warten = 150
	elif arg.has("bild") and d.n == 1:
		if absf(l.reise.t - 4.0) < 0.009:
			_foto("abflug")
		if absf(l.reise.t - 9.0) < 0.009:
			_foto("flug")
	return false


func _blick(l: Node3D) -> void:
	# neben das Schiff, zwischen Planet und Feldmitte: so sind Planet und Wahrzeichen im Bild
	var r: Node3D = d.mein
	var hin: Vector3 = l.himmel._saetze[0].dinge[0].dir
	var ab: Vector3 = r.global_basis.inverse() * hin
	_setz(ab * (r.halb.length() + 1.5), ab, r)


## Planetenschatten: Sonne wandert hinter den Planeten und wieder heraus. Blick von der Mitte auf den Planeten
func schatten() -> bool:
	p.brake = true
	var h: Node3D = m.level.himmel
	if t % 60 == 5:
		var r: Node3D = m.level.koerper[0]
		var ab: Vector3 = r.global_basis.inverse() * (h._saetze[0].dinge[0].dir as Vector3)
		_setz(ab * 9.5, ab, r)
	if t == 8:
		m.level.uhr.zeit = 240.0 * 0.36 - 30.0
	for q: Array in [[300, "a"], [980, "b"], [1800, "c"], [2700, "d"]]:
		if t == q[0]:
			_foto("schatten_" + q[1])
			print("schatten %s: Licht %.2f" % [q[1], h.licht])
	return t > 2710


func _foto(n: String) -> void:
	root.get_texture().get_image().save_png("res://.tmp/orbit_%s.png" % n)

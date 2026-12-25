extends SceneTree
## Schneider an schwierigen Stellen im Wrack: Ecken, Kanten, Stoesse, Loecher neben Loechern, Rohrboegen, Drehendes.
##   godot --headless --fixed-fps 60 --path . -s tools/schnittorte.gd -- waende|huelle|technik|loses|marder [fall]
var m
var w: Level
var c: Cutter
var bad := 0
var art := ""
var nur := ""
var n_frei := 0
var n_loch := 0

func say(ok: bool, text: String) -> void:
	if not ok: bad += 1
	print("  %s %s" % ["ok    " if ok else "FEHLER", text])

func ruhe() -> void:
	var t := Time.get_ticks_msec()
	for k in 6: await physics_frame
	while c.busy() and Time.get_ticks_msec() - t < 25000: await physics_frame
	for k in 14: await physics_frame
	if c.busy(): say(false, "Rechnung haengt: Auftraege %s, Waende %s, wartend %s" % [c.jobs.map(func(s) -> String: return "%s bereit %s" % [s.node.get_meta("was", s.node.name) if is_instance_valid(s.node) else "weg", s.ready]), c.wall_jobs.map(func(w) -> String: return "%s bereit %s" % [w.cell, w.ready]), c.hot_walls.filter(func(w) -> bool: return w.queue.size() > 0).map(func(w) -> String: return "%s %d Auftrag %d" % [w.cell, w.queue.size(), w.task]) + (c.hot + c.live.values()).filter(func(s) -> bool: return (s.fresh.size() > 0 or s.frisch) and is_instance_valid(s.node)).map(func(s) -> String: return "%s neu %d frisch %s Auftrag %d letzter %d jetzt %d" % [s.node.get_meta("was", s.node.name), s.fresh.size(), s.frisch, s.task, s.last_tick, c.tick])])

func _initialize() -> void:
	art = OS.get_cmdline_user_args()[0]
	if OS.get_cmdline_user_args().size() > 1: nur = OS.get_cmdline_user_args()[1]
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	w = m.level
	c = w.cutter
	await call(art)
	print("== %s: %d Fehler, laengste Rechnung %d ms, Wand %d ms (%s), %d Stuecke, %d Loecher" % [art, bad, c.stats.slowest, c.stats.wand, c.stats.get("wand_was", ""), c.stats.pieces, c.stats.holes])
	quit()

## Strahl vom Auge durch eine Reihe von Zielpunkten, wie mit der Maus gezogen. tief: Weg hinter dem Punkt
func ziehen(auge: Vector3, ziele: Array, tief: float) -> void:
	for k in ziele.size():
		var d := ((ziele[k] as Vector3) - auge).normalized()
		c.beam(auge, (ziele[k] as Vector3) + d * tief, k > 0, null, 1 / 60.0)
		await physics_frame

func linie(a: Vector3, b: Vector3, schritt := 0.03) -> Array:
	var n := maxi(1, ceili(a.distance_to(b) / schritt))
	var out := []
	for k in n + 1: out.push_back(a.lerp(b, float(k) / n))
	return out

func zug(ecken: Array, schritt := 0.03) -> Array:
	var out := []
	for k in ecken.size() - 1: out.append_array(linie(ecken[k], ecken[k + 1], schritt).slice(0 if k == 0 else 1))
	return out

func rund(at: Vector3, u: Vector3, v: Vector3, r: float, ueber := 1.05, n := 60) -> Array:
	var out := []
	for k in int(n * ueber) + 1:
		var a := TAU * k / n
		out.push_back(at + (u * cos(a) + v * sin(a)) * r)
	return out

func merke() -> void:
	n_frei = c.stats.pieces
	n_loch = c.stats.holes

func neu() -> Array:
	return Loot.all.filter(func(l: Loot) -> bool: return l.piece).slice(-(c.stats.pieces - n_frei)) if c.stats.pieces > n_frei else []

## Weg freiraeumen, was gerade herausgefallen ist, und mit einer Kugel pruefen, ob man hindurchkommt
func durch(a: Vector3, b: Vector3, r: float) -> String:
	for l in Loot.all:
		if l.piece and not l.freeze: l.global_position += Vector3(0, 300, 0)
	for k in 3: await physics_frame
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = r
	q.shape = s
	q.collision_mask = 3
	for k in 25:
		q.transform.origin = a.lerp(b, k / 24.0)
		for h in w.get_world_3d().direct_space_state.intersect_shape(q, 4):
			return "%s bei %.2f m, %s" % [h.collider.name, a.distance_to(b) * k / 24.0, h.collider.get_meta("was", h.collider.id if h.collider is Loot else "")]
	return ""

## Alle Stuecke pruefen: endliche Werte, sinnvolles Tempo, Netz und Kollision passen zusammen
func gesund(was: String) -> void:
	var wild := 0
	var leer := 0
	for l in Loot.all:
		if not l.global_position.is_finite() or not l.linear_velocity.is_finite(): wild += 1
		elif l.piece and l.linear_velocity.length() > 5.0: wild += 1
		if l.piece and (l.mesh_i.mesh == null or l.mesh_i.mesh.get_surface_count() == 0 or l._cs.is_empty()): leer += 1
	if wild or leer: say(false, "%s: %d Stuecke rasen oder sind ungueltig, %d ohne Netz oder Form" % [was, wild, leer])

func fall(name_: String) -> bool:
	return nur == "" or name_.contains(nur)

# --- Waende ----------------------------------------------------------------------------------------------

func waende() -> void:
	var A := Vector3(3.5, 0.5, 4.5)
	if fall("Ecke zweier"): # Hangar: Steuerbordwand x = 7, Rueckwand z = 8
		merke()
		var auge := Vector3(5.2, 0.3, 6.2)
		var r := 0.55
		var pfad := []
		for k in 74: # Kreis um die Kante, der zur Haelfte auf jeder Wand liegt
			var a := TAU * k / 70.0
			var s := sin(a) * r
			pfad.push_back(Vector3(7.0, 0.3 + cos(a) * r, 8.0 - s) if s >= 0.0 else Vector3(7.0 + s, 0.3 + cos(a) * r, 8.0))
		await ziehen(auge, pfad, 0.35)
		await ruhe()
		var kg := 0.0
		for l in neu(): kg += l.kg
		say(c.stats.holes >= n_loch + 2, "Ecke zweier Waende: %d Loecher, %d Stuecke, %.0f kg" % [c.stats.holes - n_loch, c.stats.pieces - n_frei, kg])
		var weg := await durch(Vector3(6.5, 0.3, 7.5), Vector3(7.05, 0.3, 8.05), 0.12)
		say(weg == "", "durch die Ecke frei%s" % ("" if weg == "" else ", im Weg: " + weg))
	if fall("Raumecke"): # Boden y = -3.5, x = 7, z = 8
		merke()
		var e := Vector3(7, -3.5, 8)
		var pfad := zug([e + Vector3(-0.6, 0, 0), e + Vector3(0, 0, -0.6), e + Vector3(0, 0.6, 0), e + Vector3(-0.6, 0, 0), e + Vector3(-0.3, 0, -0.3)])
		await ziehen(Vector3(5.4, -2.0, 6.4), pfad, 0.35)
		await ruhe()
		say(c.stats.holes >= n_loch + 3, "Raumecke, drei Flaechen: %d Loecher, %d Stuecke" % [c.stats.holes - n_loch, c.stats.pieces - n_frei])
	if fall("Tuerkante"): # Tuer im Hangar x +-0.8, z = -8: Kreis halb auf der Kante
		merke()
		await ziehen(Vector3(0.6, 0, -6.2), rund(Vector3(0.8, 0, -8), Vector3.RIGHT, Vector3.UP, 0.4), 0.3)
		await ruhe()
		say(c.stats.holes == n_loch + 1 or c.stats.holes == n_loch + 2, "Tuerkante: %d Loecher, %d Stuecke" % [c.stats.holes - n_loch, c.stats.pieces - n_frei])
		var weg := await durch(Vector3(1.1, 0, -7.6), Vector3(1.1, 0, -8.08), 0.06)
		say(weg == "", "an der Tuerkante frei%s" % ("" if weg == "" else ", im Weg: " + weg))
	if fall("Loch im Loch"): # Boden des Hangars, y = -3.5
		merke()
		var o := Vector3(-3.5, -3.5, 2.0)
		await ziehen(Vector3(-3.3, -1.8, 2.2), rund(o, Vector3.RIGHT, Vector3.BACK, 0.3), 0.3)
		await ruhe()
		await ziehen(Vector3(-3.3, -1.8, 2.2), rund(o, Vector3.RIGHT, Vector3.BACK, 0.7), 0.3)
		await ruhe()
		say(c.stats.holes == n_loch + 4, "Kreis um ein Loch: %d Loecher" % (c.stats.holes - n_loch))
		say(await durch(o + Vector3(0.45, 0.5, 0), o + Vector3(0.45, -0.18, 0), 0.12) == "", "Ring ist heraus")
	if fall("Loch neben Loch"):
		merke()
		var o := Vector3(-3.5, -3.5, -2.5)
		for x: float in [0.0, 0.55, 1.1]:
			await ziehen(o + Vector3(0.4, 1.7, 0.2), rund(o + Vector3(x, 0, 0), Vector3.RIGHT, Vector3.BACK, 0.35), 0.3)
			await ruhe()
		say(c.stats.holes == n_loch + 6, "drei ueberlappende Kreise: %d Loecher" % (c.stats.holes - n_loch))
		var weg := await durch(o + Vector3(0.28, 0.5, 0), o + Vector3(0.28, -0.08, 0), 0.08)
		say(weg == "", "Steg zwischen den Loechern ist weg%s" % ("" if weg == "" else ", im Weg: " + weg))
	if fall("Achterschleife"):
		merke()
		var o := Vector3(3.0, 3.5, -1.0)
		var pfad := []
		for k in 126:
			var a := TAU * k / 120.0
			pfad.push_back(o + Vector3(sin(a) * 0.7, 0, sin(a * 2.0) * 0.35))
		await ziehen(Vector3(3.0, 1.9, -1.2), pfad, 0.3)
		await ruhe()
		say(c.stats.holes == n_loch + 4, "Acht: %d Loecher" % (c.stats.holes - n_loch))
	if fall("Spirale"):
		merke()
		var o := Vector3(-4.6, 3.5, -4.0)
		var pfad := []
		for k in 200:
			var a := TAU * k / 62.0
			pfad.push_back(o + Vector3(cos(a), 0, sin(a)) * (0.18 + 0.11 * k / 62.0))
		await ziehen(o + Vector3(0.1, -1.7, 0.1), pfad, 0.3)
		await ruhe()
		say(c.stats.holes == n_loch, "offene Spirale loest nichts: %d Loecher" % (c.stats.holes - n_loch))
		await ziehen(o + Vector3(0.1, -1.7, 0.1), linie(pfad[199], pfad[199 - 62]), 0.3)
		await ruhe()
		say(c.stats.holes > n_loch, "geschlossen loest sie sich: %d Loecher" % (c.stats.holes - n_loch))
	if fall("in zwei Haelften"):
		merke()
		var o := Vector3(7, 1.8, -5.5)
		var k1 := rund(o, Vector3.BACK, Vector3.UP, 0.5, 0.55)
		await ziehen(Vector3(5.2, 1.6, -5.4), k1, 0.3)
		await ruhe()
		var zwischen: int = c.stats.holes - n_loch
		var k2 := []
		for k in 34: k2.push_back(o + Vector3(0, sin(PI * 0.97 + PI * k / 31.0), cos(PI * 0.97 + PI * k / 31.0)) * 0.5)
		await ziehen(Vector3(5.2, 2.2, -5.6), k2, 0.3)
		await ruhe()
		say(zwischen == 0 and c.stats.holes == n_loch + 1, "Kreis in zwei Haelften von zwei Standorten: %d Loecher" % (c.stats.holes - n_loch))
	if fall("ganze Schachtwand"): # Schacht 1.1 m breit: Rechteck groesser als die Wand
		merke()
		var o := Vector3(18, 4.9, -31)
		await ziehen(Vector3(18, 5.7, -31), zug([o + Vector3(-0.5, 0, -0.62), o + Vector3(0.5, 0, -0.62), o + Vector3(0.5, 0, 0.62), o + Vector3(-0.5, 0, 0.62), o + Vector3(-0.5, 0, -0.62), o + Vector3(-0.4, 0, -0.62)]), 0.3)
		await ruhe()
		say(c.stats.holes > n_loch, "Rechteck ueber die ganze Schachtbreite: %d Loecher, %d Stuecke" % [c.stats.holes - n_loch, c.stats.pieces - n_frei])
	if fall("flacher Winkel"):
		merke()
		var o := Vector3(-1.2, 0.2, -21.5)
		await ziehen(Vector3(-0.6, 0.3, -20.0), rund(o, Vector3.BACK, Vector3.UP, 0.35), 0.6)
		await ruhe()
		say(c.stats.holes > n_loch, "Gangwand im flachen Winkel: %d Loecher" % (c.stats.holes - n_loch))
	if fall("Wandluke"): # Stueck, an dem etwas haengt: Luefter an der Hangarwand
		merke()
		await ziehen(Vector3(5.2, 1.2, -2.5), rund(Vector3(7, 1.2, -2.5), Vector3.BACK, Vector3.UP, 0.62), 0.3)
		await ruhe()
		var luefter := Loot.all.filter(func(l: Loot) -> bool: return l.id == "lueftung")
		say(c.stats.holes > n_loch and luefter.size() > 0, "Wandstueck mit Luefter: %d Loecher, Luefter %s" % [c.stats.holes - n_loch, "frei" if luefter.size() else "haengt in der Luft"])
	gesund("Waende")

# --- Huelle ------------------------------------------------------------------------------------------------

func feld_bei(at: Vector3) -> Node3D:
	var best: Node3D = null
	var bd := INF
	for r in w.rumpfe:
		for f: Node3D in r.felder:
			if is_instance_valid(f) and f.global_position.distance_to(at) < bd:
				bd = f.global_position.distance_to(at)
				best = f
	return best

func huelle() -> void:
	if fall("Stoss"): # Dach des Hangars: vier Felder treffen sich ueber einem Spant
		merke()
		var r := w._sektion("hangar")
		var ring := r.plan.ring(1.7, 0.0)
		var n: int = r.plan.teilung(1, 0.0)
		var q := ring[1].lerp(ring[2], 1.0 / n)
		var o := r.ort(r.plan.p(q.x, q.y, 1.7))
		await ziehen(o + Vector3(0.3, 1.6, 0.4), rund(o, Vector3.RIGHT, Vector3.BACK, 0.5), 0.95)
		await ruhe()
		say(c.stats.pieces - n_frei >= 4, "Stoss von vier Feldern ueber dem Spant: %d Stuecke" % (c.stats.pieces - n_frei))
		var weg := await durch(o + Vector3(0, 0.6, 0), o + Vector3(0, -0.5, 0), 0.3)
		say(weg == "", "Loch durch Huelle und Spant frei%s" % ("" if weg == "" else ", im Weg: " + weg))
	if fall("schraege Sektion"):
		merke()
		var r := w._sektion("turm")
		var e := r.plan.feld(0, 5.6, 7.2, 0.0, 1.0)
		var mm := (e[0] + e[1] + e[2] + e[3]) * 0.25
		var n := (e[1] - e[0]).cross(e[3] - e[0]).normalized()
		if n.dot(Vector3(mm.x, mm.y, 0)) < 0.0: n = -n
		var u := (e[3] - e[0]).normalized()
		var o := r.ort(mm)
		var nw := r.lage.basis * n
		await ziehen(o + nw * 1.7, rund(o, r.lage.basis * u, r.lage.basis * n.cross(u), 0.3), 0.3)
		await ruhe()
		say(c.stats.pieces > n_frei, "schraeges Feld am Turmhals: %d Stuecke" % (c.stats.pieces - n_frei))
	if fall("aufgerissenes"):
		merke()
		var f: Node3D = null
		var r := w._sektion("heck")
		for q in r.felder.filter(func(x) -> bool: return is_instance_valid(x)):
			if r.flaechen.has(q.get_instance_id()): continue
			f = q
			break
		var b := (f.get_child(1) as MeshInstance3D).global_transform * (f.get_child(1) as MeshInstance3D).mesh.get_aabb()
		var ax := b.get_shortest_axis_index()
		var o := b.get_center()
		var d := Vector3.ZERO
		d[ax] = signf(o[ax]) * 1.5
		var u := Vector3.ZERO
		u[b.get_longest_axis_index()] = 1.0
		var z := d.normalized().cross(u) * b.size.length()
		await ziehen(o + d, linie(o - z * 0.6, o + z * 0.6), 0.4)
		await ruhe()
		say(c.stats.pieces > n_frei or not is_instance_valid(f), "Rest eines aufgerissenen Feldes: %d Stuecke, altes Teil %s" % [c.stats.pieces - n_frei, "ersetzt" if not is_instance_valid(f) else "unveraendert"])
	if fall("Traeger im Spant"): # Laengstraeger laufen durch die Spanten
		merke()
		var r := w._sektion("technik")
		var q: Array = r.balken[5]
		var at := r.ort(r.plan.p(q[3], q[4], 13.9))
		for z: float in [-0.35, 0.35]:
			await ziehen(at + Vector3(0.9, 0.9, z), linie(at + Vector3(-0.3, 0.3, z), at + Vector3(0.3, -0.3, z), 0.02), 0.7)
		await ruhe()
		say(true, "Traeger am Knoten mit dem Spant: %d Stuecke" % (c.stats.pieces - n_frei))
	if fall("Kupplung"): # Ring zum Heck auf allen vier Seiten durchtrennen
		merke()
		var o := Vector3(0, 0, 9.85)
		for a in 4:
			var d := Vector3(cos(TAU * a / 4), sin(TAU * a / 4), 0)
			var q := Vector3(-d.y, d.x, 0)
			await ziehen(o + d * 3.6, linie(o + d * 1.65 - q * 2.0, o + d * 1.65 + q * 2.0), 0.6)
		await ruhe()
		var ganz := c.fixed.filter(func(s) -> bool: return s.node.get_meta("was", "") == "wr_kupplung" and s.box.get_center().distance_to(o) < 0.6)
		say(c.stats.pieces > n_frei or ganz.size() > 1, "Kupplungsring rundum: %d frei, %d Teile haengen, Schnitte %s" % [c.stats.pieces - n_frei, ganz.size(), ganz.map(func(s) -> int: return s.wedges.size())])
	if fall("kleine Loecher"): # wie klein darf ein Kreis in einem grossen Feld sein?
		for r: float in [0.3, 0.2, 0.14, 0.1, 0.07, 0.06]:
			merke()
			var o := Vector3(4.4, 1.4 - r * 6.0, -11.0 - r * 6.0) # heiles Feld neben Gang A
			await ziehen(o + Vector3(1.5, 0.1, 0.1), rund(o, Vector3.BACK, Vector3.UP, r, 1.05, 40), 0.3)
			await ruhe()
			say(c.stats.pieces > n_frei, "Kreis mit %.0f cm Durchmesser im Huellenfeld: %d Stuecke" % [r * 200.0, c.stats.pieces - n_frei])
	gesund("Huelle")

# --- Technik ------------------------------------------------------------------------------------------------

func strang(b: String) -> Netz.Strang:
	for s in w.netz.straenge:
		if s.b == b: return s
	return null

func technik() -> void:
	if fall("Rohrbogen"): # genau an der Ecke, wo zwei Rohrstuecke zusammenstossen
		merke()
		var e: Vector3 = strang("s_hangar").wege[-1][1]
		await ziehen(e + Vector3(1.2, 0.0, 0.3), linie(e + Vector3(0, -0.3, 0.02), e + Vector3(0, 0.3, 0.02), 0.02), 0.4)
		await ruhe()
		var ab := w.netz.straenge.filter(func(s) -> bool: return s.bruch.size() > 0).map(func(s) -> String: return s.b)
		say(ab.size() > 0, "Rohrbogen, drei Rohre treffen sich: gekappt %s" % str(ab))
	if fall("zwei Rohre"): # Strom und Daten laufen nebeneinander, ein Schnitt trifft beide
		var a := strang("s_mitte")
		var b := strang("d_hinten")
		await ziehen(Vector3(1.47, 1.6, -17.2), linie(Vector3(1.05, 2.55, -17.2), Vector3(1.9, 2.55, -17.2), 0.02), 0.25)
		await ruhe()
		say(a.bruch.size() == 1 and b.bruch.size() == 1, "zwei Rohre nebeneinander: Strom %d, Daten %d" % [a.bruch.size(), b.bruch.size()])
	if fall("nur ein Rohr"): # das Datenrohr daneben darf nichts abbekommen
		var a := strang("d_ecke")
		var b := strang("w_reaktor")
		var a0: int = a.bruch.size()
		var b0: int = b.bruch.size()
		await ziehen(Vector3(0.98, 1.75, -23.4), linie(Vector3(0.84, 2.55, -23.4), Vector3(1.11, 2.55, -23.4), 0.015), 0.22)
		await ruhe()
		say(b.bruch.size() == b0 + 1 and a.bruch.size() == a0, "nur das Wasserrohr: Wasser %d, Daten %d" % [b.bruch.size() - b0, a.bruch.size() - a0])
	if fall("Durchfuehrung"): # Wandstueck samt Rohr, das hindurchlaeuft
		merke()
		var s := strang("s_v_hangar")
		var o := Vector3(2.4, 0.4, -8.0)
		await ziehen(Vector3(2.4, 0.3, -6.3), rund(o, Vector3.RIGHT, Vector3.UP, 0.75), 1.1)
		await ruhe()
		say(c.stats.holes > n_loch, "Kreis um Verteiler und Durchfuehrung: %d Loecher, %d Stuecke, Verteiler %s" % [c.stats.holes - n_loch, c.stats.pieces - n_frei, "laeuft" if w.netz.geraete.v_hangar.laeuft else w.netz.geraete.v_hangar.grund])
		say(not w.netz.geraete.v_hangar.laeuft, "Hangar verliert seinen Strom")
	if fall("Kugeltank"):
		for q: Array in [[0.5, 0.9], [0.25, 0.8], [0.12, 0.7]]:
			merke()
			var d := Vector3(1.6 - q[0] * 6.0, 1.7, 0.9).normalized() # oberhalb des Umlaufs, jedes Mal woanders
			var o := Vector3(0, 0, 15.6) + d * 4.0
			await ziehen(o + d * 1.6, rund(o, Vector3.BACK, d.cross(Vector3.BACK), q[0], 1.05, 44), q[1])
			await ruhe()
			say(c.stats.pieces > n_frei, "Kugeltank, Kreis %.0f cm, %.1f m tief: %d Stuecke, laengste Rechnung %d ms" % [q[0] * 200, q[1], c.stats.pieces - n_frei, c.stats.slowest])
	if fall("Akkubank"): # im Fach steckt ein Kern
		merke()
		var g: Netz.Geraet = w.netz.geraete.akku
		var kern: Loot = g.faecher[0].drin
		var o: Vector3 = g.node.global_position
		await ziehen(o + Vector3(-0.4, 1.6, -1.6), linie(o + Vector3(-0.42, 1.6, -0.2), o + Vector3(-0.42, -1.7, -0.2), 0.03), 1.6)
		await ruhe()
		say(not g.laeuft, "Akkubank zersaegt: %s, Kern %s" % [g.grund, "haengt noch an %d Halterungen" % kern.mounts.size() if is_instance_valid(kern) and kern.freeze else "frei"])
		var lose: bool = is_instance_valid(kern) and kern.freeze and not Netz.heil(g.node)
		say(not lose, "der Kern schwebt nicht fest in der Luft")
	if fall("Lukendeckel"):
		merke()
		var d: Node3D = w._deckel.wl_hangar
		var o := d.global_position
		await ziehen(o + Vector3(0.1, 0, -1.5), rund(o, Vector3.RIGHT, Vector3.UP, 0.3, 1.05, 40), 0.25)
		await ruhe()
		say(c.stats.pieces > n_frei, "Kreis im Lukendeckel: %d Stuecke" % (c.stats.pieces - n_frei))
	if fall("riesige Antenne"): # 14-fach vergroessertes Kleinteil
		merke()
		await ziehen(Vector3(3.6, 21.0, -21.4), linie(Vector3(2.4, 21.0, -23.4), Vector3(4.6, 21.0, -23.4)), 0.8)
		await ruhe()
		say(c.stats.pieces > n_frei, "vergroesserte Antenne: %d Stuecke" % (c.stats.pieces - n_frei))
	if fall("Fachwerkstrebe"):
		merke()
		var s: Cutter.Solid = null
		for x in c.fixed:
			if x.node.get_meta("was", "") == "laengstraeger" and x.node.get_meta("raum", "?") == "" and x.box.position.y > 9.0 and minf(x.mi.mesh.get_aabb().size.x, x.mi.mesh.get_aabb().size.y) < 0.5 and x.size > 2.0: s = x
		var b := s.box
		var ax := b.get_longest_axis_index()
		var e := Vector3.ZERO
		e[ax] = 1.0
		var u := e.cross(Vector3.UP if ax != 1 else Vector3.RIGHT).normalized()
		await ziehen(b.get_center() + u * 1.2, linie(b.get_center() + e.cross(u) * 1.0, b.get_center() - e.cross(u) * 1.0, 0.03), 0.8)
		await ruhe()
		say(not is_instance_valid(s.node), "Strebe im Fachwerk durch: %d Stuecke frei" % (c.stats.pieces - n_frei))
	gesund("Technik")

# --- Loses ---------------------------------------------------------------------------------------------------

func loses() -> void:
	var platz := Vector3(-3, 0, 0)
	if fall("drehend"): # Strahl steht im Raum, das Teil dreht sich hinein
		for id: String in ["tank", "frachtcontainer", "f_verteiler"]:
			merke()
			var l := Loot.make(id, "Probe", 60.0, 10)
			l.is_module = true
			l.position = platz
			w.add_child(l)
			await physics_frame
			l.angular_velocity = Vector3(0, 1.4, 0) # ohne Taumeln, sonst trifft sich die Schnittlinie nicht
			var kg := l.kg
			for k in 170: # gut eine halbe Umdrehung
				c.beam(platz + Vector3(0, 0.02, 2.0), platz + Vector3(0, 0.02, -2.0), k > 0, null, 1 / 60.0)
				await physics_frame
			await ruhe()
			var sum := l.kg if is_instance_valid(l) else 0.0
			for x in neu(): sum += x.kg
			say(c.stats.pieces > n_frei and absf(sum / kg - 1.0) < 0.08, "%s dreht sich in den Strahl: %d Stuecke, Masse %.0f von %.0f kg" % [id, c.stats.pieces - n_frei, sum, kg])
			for x in Loot.all.duplicate():
				if x.piece or x == l: x.queue_free()
			for k in 4: await physics_frame
	if fall("immer weiter"): # Stuecke von Stuecken
		merke()
		var l := Loot.make("tank", "Probe", 60.0, 10)
		l.is_module = true
		l.position = platz
		w.add_child(l)
		for runde in 5:
			await physics_frame
			for x in Loot.all:
				if x.piece or x == l:
					x.linear_velocity = Vector3.ZERO
					x.angular_velocity = Vector3.ZERO
			var n := Vector3([1, 0, 0.3, 0.7, -0.4][runde], [0.1, 1, 0.5, -0.6, 0.2][runde], [0.2, 0.1, 1, 0.5, 0.8][runde]).normalized()
			var u := n.cross(Vector3.UP if absf(n.y) < 0.8 else Vector3.RIGHT).normalized()
			var v := n.cross(u)
			for k in 41:
				var o := platz + v * lerpf(-1.4, 1.4, k / 40.0)
				c.beam(o - u * 1.8, o + u * 1.8, k > 0, null, 1 / 60.0)
				await physics_frame
			await ruhe()
			var sum := 0.0
			var zahl := 0
			for x in Loot.all:
				if x.piece or x == l:
					sum += x.kg
					zahl += 1
			say(absf(sum / 60.0 - 1.0) < 0.12, "Tank, Runde %d: %d Stuecke, zusammen %.0f von 60 kg" % [runde + 1, zahl, sum])
		for x in Loot.all.duplicate():
			if x.piece or x == l: x.queue_free()
		for k in 4: await physics_frame
	if fall("Hieb"): # Schwert: 15 cm je Tick durch kleine Teile
		for id: String in ["j_kaffeebecher", "r_drahtspule", "batteriekern", "j_ventil"]:
			merke()
			var l := Loot.make(id, "Probe", 2.0, 1)
			l.position = platz
			w.add_child(l)
			for k in 3: await physics_frame
			var o := l.global_position
			for k in 9: # trifft das Teil hoechstens in einem oder zwei Ticks
				c.beam(o + Vector3(0.0, (k - 4) * 0.15 + 0.06, 1.0), o + Vector3(0.0, (k - 4) * 0.15 + 0.06, -0.6), k > 0, null, 1 / 60.0)
				await physics_frame
			await ruhe()
			say(c.stats.pieces > n_frei, "schneller Hieb durch %s (%.0f cm): %d Stuecke" % [id, l.mesh_i.mesh.get_aabb().get_longest_axis_size() * 100.0, c.stats.pieces - n_frei])
			for x in Loot.all.duplicate():
				if x.piece or x == l: x.queue_free()
			for k in 4: await physics_frame
	if fall("nachziehen"): # dieselbe Linie dreimal, leicht zittrig
		merke()
		var l := Loot.make("frachtcontainer", "Probe", 60.0, 10)
		l.is_module = true
		l.position = platz
		w.add_child(l)
		await physics_frame
		for runde in 3:
			for k in 31:
				l.linear_velocity = Vector3.ZERO
				l.angular_velocity = Vector3.ZERO
				var y := lerpf(0.9, -0.9 if runde == 2 else 0.05, k / 30.0)
				c.beam(platz + Vector3(0.2 + 0.004 * sin(runde * 2.0 + k * 0.1), y, 1.6), platz + Vector3(0.2 + 0.004 * cos(runde * 3.0), y, -1.4), k > 0, null, 1 / 60.0)
				await physics_frame
			await ruhe()
		var sum := l.kg
		for x in neu(): sum += x.kg
		say(c.stats.pieces == n_frei + 1 and absf(sum / 60.0 - 1.0) < 0.05, "zittrig nachgezogen: %d Stuecke (soll 1), Masse %.0f von 60 kg" % [c.stats.pieces - n_frei, sum])
	gesund("Loses")

# --- Mit dem Marder ----------------------------------------------------------------------------------------------

## Schnittform wie mit der Maus: an die Stelle setzen, druecken, Blick ziehen, loslassen, warten bis der Arm fertig ist.
## Liefert die Meldung des Werkzeugs oder ""
func form(modus: int, stand: Vector3, von: Vector3, bis: Vector3, tief: float, oben := Vector3.UP, dreh := 0.0) -> String:
	var d := (von - stand).normalized()
	if absf(d.dot(oben)) > 0.95: oben = Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.RIGHT
	m.p.beam_depth = tief
	m.p.teleport(stand, Basis.looking_at(d, oben))
	m.cam.rot = Basis.looking_at(d, oben)
	m.cam._pivot = stand
	m.tool.cancel()
	m.tool.pick(modus)
	m.hud.msg = ""
	merke()
	var ziel := func(at: Vector3) -> void:
		var q: Vector3 = (at - m.cam.global_position).normalized()
		m.cam.rot = Basis.looking_at(q, oben if absf(q.dot(oben)) < 0.95 else m.cam.rot.y)
	for k in 45:
		m.p.brake = true
		ziel.call(von)
		await physics_frame
	m.cut_down = true
	for k in 45:
		ziel.call(von.lerp(bis, clampf(k / 34.0, 0.0, 1.0)))
		m.turn_axis = dreh if k > 10 and k < 30 else 0.0
		await physics_frame
	m.cut_down = false
	m.turn_axis = 0.0
	var t := 0
	await physics_frame
	var lief: bool = m.tool.running
	while m.tool.running and t < 900:
		t += 1
		await physics_frame
	await ruhe()
	m.p.brake = false
	return "%s%s" % ["" if lief else "nicht gestartet ", m.hud.msg]

func marder() -> void:
	var faelle := [
		# Name, Form, Standort, Anfang, Ende, Tiefe, erwartet: mindestens so viele Loecher und Stuecke
		["Wand im Schacht, 55 cm entfernt", CutTool.CIRCLE, Vector3(18.6, 5.45, -31), Vector3(18.3, 5.45, -30.45), Vector3(18.3, 5.68, -30.45), 0.4, 1, 1],
		["Schachtdecke ueber dem Kopf", CutTool.RECT, Vector3(17.4, 5.3, -31), Vector3(17.2, 6.0, -31.25), Vector3(17.7, 6.0, -30.8), 0.4, 1, 1],
		["Hangarboden vor den Fuessen", CutTool.CIRCLE, Vector3(-2.0, -2.4, 0.5), Vector3(-2.0, -3.5, -0.4), Vector3(-1.55, -3.5, -0.4), 0.5, 1, 1],
		["Rechteck um die Raumecke", CutTool.RECT, Vector3(-5.6, 0.4, -6.4), Vector3(-7.0, 0.75, -7.55), Vector3(-6.5, 0.05, -8.0), 0.5, 2, 2],
		["Kreis auf der Tuerkante", CutTool.CIRCLE, Vector3(0.5, 0.2, -6.4), Vector3(0.95, 0.3, -8.0), Vector3(1.25, 0.3, -8.0), 0.4, 1, 1],
		["gedrehtes Rechteck an der Decke", CutTool.RECT, Vector3(-4.0, 2.0, 1.5), Vector3(-4.3, 3.5, 1.2), Vector3(-3.7, 3.5, 1.7), 0.4, 1, 1],
		["Huelle von innen, im Zwischenraum", CutTool.CIRCLE, Vector3(-3.0, 4.2, 3.6), Vector3(-3.0, 5.26, 3.3), Vector3(-2.7, 5.26, 3.3), 0.4, 0, 1],
		["Huelle von aussen, schraege Fase", CutTool.CIRCLE, Vector3(9.4, 5.6, -7.4), Vector3(8.0, 4.4, -7.6), Vector3(8.0, 4.4, -7.2), 0.5, 0, 1],
		["Turmhals, trichterfoermig", CutTool.RECT, Vector3(6.6, 5.0, -24.0), Vector3(5.4, 6.4, -25.5), Vector3(5.0, 6.2, -26.0), 0.6, 0, 1],
		["Rohr hinter Rohr, Schwert", CutTool.SWORD, Vector3(1.9, 1.7, -18.4), Vector3(1.0, 2.55, -18.4), Vector3(1.9, 2.55, -18.4), 0.3, 0, 1],
		["Halterung unter dem Dach, Schwert", CutTool.SWORD, Vector3(-3.0, 4.2, 0.6), Vector3(-4.0, 4.2, 1.7), Vector3(-5.0, 4.25, 1.7), 0.8, 0, 0],
		["Kugeltank, flach", CutTool.CIRCLE, Vector3(4.6, 1.6, 12.4), Vector3(2.7, 1.5, 13.0), Vector3(2.7, 1.9, 13.0), 0.3, 0, 1],
		["Rechteck in einer Ecke am Boden", CutTool.RECT, Vector3(-5.2, -2.2, 0.2), Vector3(-6.4, -3.5, -0.3), Vector3(-5.9, -3.5, 0.3), 0.4, 1, 1],
		["kleines Loch in der Hangarwand", CutTool.CIRCLE, Vector3(5.6, 0.6, 3.0), Vector3(7.0, 0.7, 2.4), Vector3(7.0, 0.77, 2.4), 0.5, 1, 1]]
	for q: Array in faelle:
		if not fall(q[0]): continue
		var h: Vector3 = q[2]
		var text := await form(q[1], q[2], q[3], q[4], q[5], Vector3.UP, 0.7 if q[0].begins_with("gedreht") else 0.0)
		var ok: bool = c.stats.holes - n_loch >= q[6] and c.stats.pieces - n_frei >= q[7]
		var weit: float = m.p.com.distance_to(h)
		if not ok:
			for x in c.hot_walls:
				if c.tick - x.last_tick < 200 and x.blobs.size(): print("        Wand ", x.cell, " ", x.xf.basis.z.snapped(Vector3.ONE * 0.1), " offen ", x.offen.map(func(o: PackedVector2Array) -> float: return snappedf(absf(Wall.area2(o)), 0.01)), " letzter Schlitz ", Wall._box(x.blobs[-1]))
		say(ok and weit < 1.2, "%s: %d Loecher, %d Stuecke, Marder %.2f m verrutscht%s" % [q[0], c.stats.holes - n_loch, c.stats.pieces - n_frei, weit, ", Meldung: " + text if text.strip_edges() != "" else ""])
	gesund("Marder")

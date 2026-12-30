class_name Hud
extends Control
## Schlichte Anzeige: Fadenkreuz, Ziel, vier Gliedmassen, Tempo, Bergeliste.

const NEEDS := {"cockpit": "Cockpit", "schubduese": "Schubdüse", "tank": "Tank", "batteriekern": "Batteriekern", "navcomputer": "Navcomputer"}
const STATE_COL := [Color(0.55, 0.6, 0.65, 0.75), Color(0.95, 0.85, 0.5), Color(0.5, 0.95, 0.88), Color(1.0, 0.6, 0.3), Color(1.0, 0.45, 0.35)]

var p: Player
var target: Loot
var tool: CutTool
var scanner: Scanner
var fix := ""                 ## fest verbautes Teil im Blick
var fix_need := 0.0
var need := 0.0               ## noetige Kraft, solange gezerrt wird
var credits := 0
var shown := 0.0
var done := {}
var msg := ""
var msg_t := 0.0
var help := true
var outside := false
var found := {}               ## untersuchte Hinterlassenschaften
var places: Array = []        ## [Name, Ort] fuer Wegmarken im freien All
var ships: Array[Ship] = []
var fps := 0.0
var desk := {}                ## Pult im Blick
var rig: ShipArm              ## Greifarm unter Kontrolle
var netz: Netz                ## Versorgungsnetz, nur auf Schiffen mit Gerippe
var _f: Font


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_f = ThemeDB.fallback_font


func say(t: String, sec := 3.0) -> void:
	msg = t
	msg_t = sec


func _process(dt: float) -> void:
	msg_t -= dt
	shown = move_toward(shown, credits, maxf(20.0, absf(credits - shown) * 3.0) * dt)
	fps = lerpf(fps, 1.0 / maxf(dt, 0.001), 0.05)
	queue_redraw()


func _text(at: Vector2, t: String, s := 16, c := Color(0.92, 0.94, 0.95), al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	if al == HORIZONTAL_ALIGNMENT_RIGHT:
		at.x -= w
	elif al == HORIZONTAL_ALIGNMENT_CENTER:
		at.x -= w * 0.5
	draw_string_outline(_f, at, t, al, w, s, 5, Color(0, 0, 0, 0.55))
	draw_string(_f, at, t, al, w, s, c)


func _draw() -> void:
	var size := get_viewport_rect().size
	var c := size * 0.5
	var teal := Color(0.5, 0.95, 0.88)
	if rig:
		_rig_view(size, c, teal)
		return
	# Fadenkreuz
	_cut_help(c, teal)
	if p.cutting or tool.drawing:
		for k in 4:
			var d := Vector2.from_angle(PI * 0.25 + k * PI * 0.5)
			draw_line(c + d * 7, c + d * 14, teal, 2.0, true)
	else:
		draw_circle(c, 2.4, Color(1, 1, 1, 0.75))
		if target and p.held == null:
			draw_arc(c, 13, 0, TAU, 32, teal if target.mounts.is_empty() else Color(1, 0.6, 0.3), 1.8, true)
	if scanner.mode != Scanner.OFF:
		var r: float = Scanner.RADIUS[scanner.mode] * size.y
		draw_arc(c, r, 0, TAU, 96, Color(0.25, 1.0, 0.45, 0.55), 2.0, true)
		draw_arc(c, r + 5, 0, TAU, 96, Color(0.25, 1.0, 0.45, 0.2), 1.0, true)
		_text(c + Vector2(0, r + 22), "Beam Emittance %s, %d m" % [Scanner.NAMES[scanner.mode], Scanner.DEPTH[scanner.mode]], 13, Color(0.45, 1.0, 0.6), HORIZONTAL_ALIGNMENT_CENTER, 400)
	if p.grip:
		var w := 220.0
		var u := clampf(p.pull / maxf(need, 1.0), 0.0, 1.0)
		draw_rect(Rect2(c + Vector2(-w * 0.5, 44), Vector2(w, 8)), Color(0, 0, 0, 0.55))
		draw_rect(Rect2(c + Vector2(-w * 0.5, 44), Vector2(w * u, 8)), Color(1, 0.66, 0.3).lerp(teal, u))
		_text(c + Vector2(0, 74), "Zug %d von %d N" % [roundi(p.pull), roundi(need)], 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 400)
		_text(c + Vector2(0, 94), "Wegziehen zum Abreißen. Mit den Hinterpfoten an der Wand geht mehr." if need > 190.0 else "Wegziehen zum Abreißen", 13, Color(0.75, 0.82, 0.84), HORIZONTAL_ALIGNMENT_CENTER, 700)
	elif fix != "" and target == null and desk.is_empty():
		draw_arc(c, 13, 0, TAU, 32, Color(1, 0.6, 0.3), 1.8, true)
		_text(c + Vector2(0, 74), fix, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 700)
		_text(c + Vector2(0, 96), "Sitzt fest, hält rund %d N" % (roundi(fix_need / 10.0) * 10), 14, Color(1, 0.68, 0.36), HORIZONTAL_ALIGNMENT_CENTER, 700)
	if not desk.is_empty() and p.grip == null:
		_desk_view(c, teal)
	# Ziel oder getragenes Teil
	var l: Loot = p.held as Loot if p.held else target
	if l and is_instance_valid(l) and p.grip == null and desk.is_empty():
		var at := c + Vector2(0, 74)
		var kg := ("%.0f kg" % l.kg) if l.kg >= 10.0 else ("%.2f kg" % l.kg).replace(".", ",")
		_text(at, l.title, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 700)
		_text(at + Vector2(0, 22), kg if not l.has_meta("ware") else "%s   Preis %d Cr" % [kg, roundi(ceilf(l.value * 1.15 - 0.001))], 15, Color(0.8, 0.86, 0.88), HORIZONTAL_ALIGNMENT_CENTER, 700)
		if l.note != "":
			_text(at + Vector2(0, 46), l.note if p.held else l.owner_name, 17 if p.held else 14, Color(0.98, 0.9, 0.72), HORIZONTAL_ALIGNMENT_CENTER, 1000)
			if p.held:
				_text(at + Vector2(0, 68), "%s, Fundstück %d von 48" % [l.owner_name, found.size()], 13, Color(0.72, 0.78, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 700)
		elif not l.mounts.is_empty():
			_text(at + Vector2(0, 44), "Noch %d Halterung%s: durchtrennen, zerlegen oder greifen und abreißen" % [l.mounts.size(), "" if l.mounts.size() == 1 else "en"], 15, Color(1, 0.68, 0.36), HORIZONTAL_ALIGNMENT_CENTER, 700)
		elif p.held:
			_text(at + Vector2(0, 44), "Greifen: loslassen, Werfen: weg damit" if Maus.touch else "Linke Maustaste: loslassen    F: werfen", 14, Color(0.72, 0.78, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 700)
	# Wegmarken im freien All
	var cam := get_viewport().get_camera_3d()
	var marks := places.duplicate() if outside else []
	if outside:
		for s in ships:
			marks.push_back([s.title + (", hält" if s.parked else ""), s.xf.origin, 22.0])
	if netz and netz.zeigen:
		for s in netz.straenge:
			for k in s.bruch:
				marks.push_back(["Bruch: " + Bauplan.MEDIEN[s.medium][0], (s.wege[k][0] + s.wege[k][1]) * 0.5, 0.6])
	if netz and p.held and Netz.FLICKT.has(p.held.id) and netz.bruchstelle(p.held.global_position, p.held.id).size():
		_text(c + Vector2(0, 142), "B: Leitung flicken", 16, teal, HORIZONTAL_ALIGNMENT_CENTER, 700)
	for q: Array in marks:
		var far: float = p.com.distance_to(q[1])
		if far < float(q[2]) or cam == null or cam.is_position_behind(q[1]):
			continue
		var sp := cam.unproject_position(q[1])
		if Rect2(Vector2.ZERO, size).grow(-30).has_point(sp):
			draw_arc(sp, 7, 0, TAU, 20, Color(1, 0.86, 0.55, 0.8), 1.5, true)
			_text(sp + Vector2(14, 5), "%s, %d m" % [q[0], roundi(far)], 13, Color(1, 0.9, 0.7, 0.85))
	# Schnittformen
	for k in (0 if Maus.touch else CutTool.NAMES.size()): # mit Touch hat der Werkzeugknopf die Auswahl
		var on := tool.mode == k
		_text(Vector2(c.x + (k - (CutTool.NAMES.size() - 1) * 0.5) * 96.0, size.y - 22), "%d %s" % [(k + 1) % 10, tool.schild(k)], 15 if on else 13, teal if on else Color(0.65, 0.7, 0.72, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 96)
	# Gliedmassen von oben gesehen
	var unten := size.y if not Maus.touch else 262.0 # unten links ist sonst der Daumen
	var links := 74.0 if not Maus.touch else 136.0
	var o := Vector2(links, unten - 92)
	draw_set_transform(o, 0, Vector2.ONE)
	draw_line(Vector2(0, -26), Vector2(0, 24), Color(0.8, 0.84, 0.86, 0.8), 15.0, true)
	draw_circle(Vector2(0, -40), 10, Color(0.8, 0.84, 0.86, 0.8))
	draw_polyline(PackedVector2Array([Vector2(0, 28), Vector2(5, 42), Vector2(-2, 56), Vector2(6, 68)]), Color(0.8, 0.84, 0.86, 0.6), 5.0, true)
	for k in 4:
		var q := p.limbs[k]
		var s := Vector2(q.side * 8, -18 if q.front else 18)
		var e := Vector2(q.side * 33, -32 if q.front else 32)
		var col: Color = STATE_COL[q.state]
		draw_line(s, e, col, 4.0, true)
		draw_circle(e, 6.0 + minf(q.load.length() / 160.0, 5.0), col)
	draw_set_transform(Vector2.ZERO)
	_text(Vector2(links + 60, unten - 84), ("%.1f m/s" % p.vel.length()).replace(".", ","), 24)
	var st := "schwebt"
	if p.tension < 0.5:
		st = "benommen"
	elif p.planted() > 0:
		st = "%d Pfoten haben Halt" % p.planted() if p.planted() > 1 else "1 Pfote hat Halt"
	if p.held:
		st += ", trägt mit %s" % ("beiden Händen" if p.hands_needed() == 2 else "links")
	_text(Vector2(links + 60, unten - 60), st, 14, Color(0.75, 0.82, 0.84))
	# Bergeliste
	var r := Vector2(size.x - 26, 40)
	_text(r, "%d Cr" % roundi(shown), 26, Color(0.98, 0.87, 0.55), HORIZONTAL_ALIGNMENT_RIGHT, 300)
	_text(r + Vector2(0, 26), "Für dein eigenes Schiff ins Bergenetz:", 14, Color(0.75, 0.82, 0.84), HORIZONTAL_ALIGNMENT_RIGHT, 420)
	var y := 48
	for id: String in NEEDS:
		var ok: bool = done.has(id)
		_text(r + Vector2(-20, y), NEEDS[id], 15, teal if ok else Color(0.88, 0.9, 0.91), HORIZONTAL_ALIGNMENT_RIGHT, 300)
		if ok:
			draw_circle(r + Vector2(-6, y - 5), 5, teal)
		else:
			draw_arc(r + Vector2(-6, y - 5), 5, 0, TAU, 20, Color(0.7, 0.75, 0.78), 1.5, true)
		y += 21
	if msg_t > 0.0:
		_text(Vector2(c.x, (258 if help else 92) if not Maus.touch else 196), msg, 20, Color(1, 1, 1, clampf(msg_t * 2.0, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 1000)
	if help and not Maus.touch:
		var t := ["W A S D: bewegen, Leertaste: hoch, Strg: runter", "Maus: umsehen, Q und E: rollen", "Umschalt: Sprint, X: bremsen und festhalten", "Linke Maustaste: greifen oder zerren, F: werfen, G: Fackel", "8: Kabelschießer, H: Schuss zurück", "9: Netz auswerfen, Rechtsklick halten zieht zu, H: öffnen, einpacken", "0: Schleimdose, Rechtsklick spritzt, halten macht den Klecks dicker. Loses klebt daran fest", "T: einstecken oder Beutel ab- und aufsetzen, C: Beutel öffnen", "Rechte Maustaste: Plasmaschneider ziehen, schneidet alles", "1 bis 4: Schnittform, vorzeichnen und loslassen, Linksklick bricht ab", "Mausrad: Strahllänge oder Tiefe, Q und E drehen das Rechteck", "5 Schnittladung, 6 Splittermine, 7 Blaster, J zündet. Vorrat: Kiste am Prüfstand", "V: Scanner aus, eng, weit, B: Pult bedienen", "Saugdüse in der Pfote: B halten saugt Wasser, Umschalt und B spritzt", "K: Gehaltenes klebrig machen, haftet beim Berühren. K darauf: wieder lösen", "R: schlaff werden, L: Lampe, Tab: Teilekatalog", "F1: Hilfe, F2: Ort, P oder F3: Figur, F11: Vollbild, Esc: Maus"]
		draw_rect(Rect2(16, 16, 440, t.size() * 22 + 18), Color(0.03, 0.05, 0.06, 0.55))
		for k in t.size():
			_text(Vector2(28, 41 + k * 22), t[k], 15)
	_text(Vector2(size.x - 26, size.y - 18), "%d fps" % roundi(fps) if not OS.has_feature("web") else "%d fps, Rechnen %d ms, Physik %d ms, %d Aufrufe" % [roundi(fps), roundi(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0), roundi(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))], 12, Color(0.6, 0.65, 0.68), HORIZONTAL_ALIGNMENT_RIGHT, 420)


## Anzeige am Pult: was es kann und wie es um das Schiff steht.
func _desk_view(c: Vector2, teal: Color) -> void:
	var row := func(k: int, t: String, z: int, col: Color) -> void: _text(c + Vector2(0, 74 + k * 22), t, z, col, HORIZONTAL_ALIGNMENT_CENTER, 800)
	draw_arc(c, 13, 0, TAU, 32, teal, 1.8, true)
	if desk.has("geraet"):
		var g: Netz.Geraet = desk.geraet
		row.call(0, g.titel, 19, Color.WHITE)
		var steht: bool = not g.laeuft and g.pult != "ventil"
		var stellbar: bool = netz is Stellwerk and (netz as Stellwerk).bedienbar(g) # laesst sich auch im Stand einstellen
		if steht:
			row.call(2 if stellbar else 1, "Tot: " + g.grund, 15, Color(1, 0.6, 0.3))
			if not stellbar:
				return
		row.call(1, {"arm": "B: Kran steuern", "netz": "B: Störstellen anzeigen", "ventil": "B: Ventil drehen", "archiv": "B: Teilekatalog aufschlagen", "automatik": "B: Regeln schreiben", "jenseits": "B: tun, was er vorschlägt", "kasse": "B: bezahlen", "waage": "Etwas in den Korb legen, B: Preis annehmen"}.get(g.pult, (netz as Stellwerk).hinweis(g) if netz is Stellwerk else "B: ein oder aus"), 15, teal)
		var k := 3 if steht else 2
		for q: Array in netz.zeilen(g):
			row.call(k, q[0], 14, Color(0.8, 0.86, 0.88) if q[1] else Color(1, 0.6, 0.3))
			k += 1
		return
	var s: Ship = desk.ship
	row.call(0, s.title, 19, Color.WHITE)
	if desk.art == "arm":
		row.call(1, "B: Greifarm steuern" if s.arm.whole() else "Der Greifarm ist durchtrennt", 15, teal if s.arm.whole() else Color(1, 0.6, 0.3))
		return
	var q := s.load_list()
	row.call(1, "Störung, fliegt nicht mehr" if s.hurt else ("B: Autopilot weiterfliegen lassen" if s.stay else "B: Autopilot anhalten"), 15, Color(1, 0.6, 0.3) if s.hurt else teal)
	if s.hold.size.x > 3.0:
		row.call(2, "Laderaum: %d Stück, %d kg, %d Cr" % [q[0], roundi(q[1]), q[2]] if q[0] else "Laderaum: leer", 14, Color(0.8, 0.86, 0.88))


func _rig_view(size: Vector2, c: Vector2, teal: Color) -> void:
	draw_arc(c, 16, 0, TAU, 32, teal if rig.held else Color(1, 1, 1, 0.6), 2.0, true)
	if rig.held:
		_text(c + Vector2(0, 74), rig.held.title, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 700)
		_text(c + Vector2(0, 96), "%d kg   %d Cr" % [roundi(rig.held.kg), rig.held.value], 15, Color(0.8, 0.86, 0.88), HORIZONTAL_ALIGNMENT_CENTER, 700)
	_text(Vector2(c.x, size.y - 52), "Greifarm, %s" % rig.ship.title, 17, teal, HORIZONTAL_ALIGNMENT_CENTER, 900)
	_text(Vector2(c.x, size.y - 28), "W A S D, Leertaste, Strg: Klaue bewegen    Linke Maustaste: greifen und loslassen    B: Pult verlassen", 14, Color(0.85, 0.89, 0.9), HORIZONTAL_ALIGNMENT_CENTER, 1100)
	if msg_t > 0.0:
		_text(Vector2(c.x, 92), msg, 20, Color(1, 1, 1, clampf(msg_t * 2.0, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 1000)


## Schnitthilfe: Vorschau der Form (durchgezogen: geht durch, gestrichelt: nicht tief genug) und die noetige Tiefe.
func _cut_help(c: Vector2, teal: Color) -> void:
	var amber := Color(1, 0.66, 0.3)
	var cam := get_viewport().get_camera_3d()
	if tool.running:
		draw_arc(c, 18, -PI * 0.5, -PI * 0.5 + TAU * tool.done, 40, teal, 3.0, true)
	elif tool.preview.size() > 1 and cam:
		for k in tool.preview.size() - 1:
			var a: Array = tool.preview[k]
			var b: Array = tool.preview[k + 1]
			if cam.is_position_behind(a[0]) or cam.is_position_behind(b[0]):
				continue
			var x := cam.unproject_position(a[0])
			var y := cam.unproject_position(b[0])
			if tool.too_far:
				draw_line(x, y, Color(1, 0.35, 0.3), 2.0, true)
			elif a[1] and b[1]:
				draw_line(x, y, teal, 2.5, true)
			else:
				draw_line(x.lerp(y, 0.2), x.lerp(y, 0.7), amber, 2.5, true)
	if tool.danger != "" and not tool.running:
		_text(c + Vector2(26, -16), "Dahinter: " + tool.danger, 15, Color(1, 0.42, 0.35))
	if not (p.cutting or tool.drawing):
		return
	var t := ("%s %.1f m" % ["Tiefe" if tool.ab_linie() else "Strahl", p.beam_depth]).replace(".", ",")
	var ok := true
	if tool.need >= CutTool.DEEP:
		t += ", zu dick für einen Schnitt"
		ok = false
	elif tool.need > p.beam_depth:
		t += (", braucht %.1f m" % (ceilf(tool.need * 10.0) / 10.0)).replace(".", ",")
		ok = false
	elif tool.need > 0.0:
		t += ", geht durch"
	_text(c + Vector2(26, 6), t, 14, teal if ok else amber)
	if target and is_instance_valid(target) and target.hold < 0.97:
		_text(c + Vector2(26, 26), "hält noch zu %d %%" % ceili(target.hold * 100.0), 14, amber)

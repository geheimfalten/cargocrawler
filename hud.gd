class_name Hud
extends Control
## Schlichte Anzeige: Fadenkreuz, Ziel, vier Gliedmassen, Tempo, Bergeliste.

const NEEDS := {"cockpit": "Cockpit", "schubduese": "Schubdüse", "tank": "Tank", "batteriekern": "Batteriekern", "navcomputer": "Navcomputer"}
const STATE_COL := [Color(0.55, 0.6, 0.65, 0.75), Color(0.95, 0.85, 0.5), Color(0.5, 0.95, 0.88), Color(1.0, 0.6, 0.3), Color(1.0, 0.45, 0.35)]

var p: Player
var target: Loot
var credits := 0
var shown := 0.0
var done := {}
var msg := ""
var msg_t := 0.0
var help := true
var outside := false
var found := {}               ## untersuchte Hinterlassenschaften
var places: Array = []        ## [Name, Ort] fuer Wegmarken im freien All
var fps := 0.0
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
	# Fadenkreuz
	if p.cutting:
		for k in 4:
			var d := Vector2.from_angle(PI * 0.25 + k * PI * 0.5)
			draw_line(c + d * 7, c + d * 14, teal, 2.0, true)
		_text(c + Vector2(24, 6), ("%.1f m tief" % p.beam_depth).replace(".", ","), 14, teal)
	else:
		draw_circle(c, 2.4, Color(1, 1, 1, 0.75))
		if target and p.held == null:
			draw_arc(c, 13, 0, TAU, 32, teal if target.mounts.is_empty() else Color(1, 0.6, 0.3), 1.8, true)
	# Ziel oder getragenes Teil
	var l: Loot = p.held as Loot if p.held else target
	if l and is_instance_valid(l):
		var at := c + Vector2(0, 74)
		var kg := ("%.0f kg" % l.kg) if l.kg >= 10.0 else ("%.2f kg" % l.kg).replace(".", ",")
		_text(at, l.title, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 700)
		_text(at + Vector2(0, 22), "%s   %d Cr" % [kg, l.value], 15, Color(0.8, 0.86, 0.88), HORIZONTAL_ALIGNMENT_CENTER, 700)
		if l.note != "":
			_text(at + Vector2(0, 46), l.note if p.held else l.owner_name, 17 if p.held else 14, Color(0.98, 0.9, 0.72), HORIZONTAL_ALIGNMENT_CENTER, 1000)
			if p.held:
				_text(at + Vector2(0, 68), "%s, Fundstück %d von 48" % [l.owner_name, found.size()], 13, Color(0.72, 0.78, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 700)
		elif not l.mounts.is_empty():
			_text(at + Vector2(0, 44), "Noch %d Halterung%s: durchtrennen oder das Teil selbst zerlegen" % [l.mounts.size(), "" if l.mounts.size() == 1 else "en"], 15, Color(1, 0.68, 0.36), HORIZONTAL_ALIGNMENT_CENTER, 700)
		elif p.held:
			_text(at + Vector2(0, 44), "Linke Maustaste: loslassen    F: werfen", 14, Color(0.72, 0.78, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 700)
	# Wegmarken im freien All
	var cam := get_viewport().get_camera_3d()
	for q: Array in (places if outside else []):
		var far: float = p.com.distance_to(q[1])
		if far < float(q[2]) or cam == null or cam.is_position_behind(q[1]):
			continue
		var sp := cam.unproject_position(q[1])
		if Rect2(Vector2.ZERO, size).grow(-30).has_point(sp):
			draw_arc(sp, 7, 0, TAU, 20, Color(1, 0.86, 0.55, 0.8), 1.5, true)
			_text(sp + Vector2(14, 5), "%s, %d m" % [q[0], roundi(far)], 13, Color(1, 0.9, 0.7, 0.85))
	# Gliedmassen von oben gesehen
	var o := Vector2(74, size.y - 92)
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
	_text(Vector2(134, size.y - 84), ("%.1f m/s" % p.vel.length()).replace(".", ","), 24)
	var st := "schwebt"
	if p.tension < 0.5:
		st = "benommen"
	elif p.planted() > 0:
		st = "%d Pfoten haben Halt" % p.planted() if p.planted() > 1 else "1 Pfote hat Halt"
	if p.held:
		st += ", trägt mit %s" % ("beiden Händen" if p.hands_needed() == 2 else "links")
	_text(Vector2(134, size.y - 60), st, 14, Color(0.75, 0.82, 0.84))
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
		_text(Vector2(c.x, 236 if help else 92), msg, 20, Color(1, 1, 1, clampf(msg_t * 2.0, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 1000)
	if help:
		var t := ["W A S D: bewegen, Leertaste: hoch, Strg: runter", "Maus: umsehen, Q und E: rollen", "Umschalt: Sprint, X: bremsen und festhalten", "Linke Maustaste: greifen, F: werfen", "Rechte Maustaste: Plasmaschneider ziehen, schneidet alles", "Mausrad: Schnitttiefe", "R: schlaff werden, L: Lampe", "F1: Hilfe, F11: Vollbild, Esc: Maus freigeben"]
		draw_rect(Rect2(16, 16, 440, t.size() * 22 + 18), Color(0.03, 0.05, 0.06, 0.55))
		for k in t.size():
			_text(Vector2(28, 41 + k * 22), t[k], 15)
	_text(Vector2(size.x - 26, size.y - 18), "%d fps" % roundi(fps), 12, Color(0.6, 0.65, 0.68), HORIZONTAL_ALIGNMENT_RIGHT, 100)

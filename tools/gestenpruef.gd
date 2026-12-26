extends SceneTree
## Rechnet player/stopfgeste.gd nach, ohne Spiel: godot --headless --path . -s tools/gestenpruef.gd
## Armlaenge, Freiraum zu Kopf, Brust und Sack, Tempo, Griff und Deckel, fuer alle Figuren, Richtungen, Lasten und Teilgroessen.
const N := 200
const F := {
	"marder": {"schulter": Vector3(-0.155, -0.030, -0.100), "ober": 0.340, "unter": 0.340, "hals": Vector3(0, 0.035, -0.235), "kopf": Vector3(0, 0.062, -0.374), "kopf_r": 0.12, "brust": AABB(Vector3(-0.216, -0.166, -0.260), Vector3(0.432, 0.384, 0.52)), "halt": Vector3(-0.170, -0.200, -0.450), "sack": Vector3(0, 0.270, 0.100), "mass": Vector3(0.30, 0.17, 0.38)},
	"pip": {"schulter": Vector3(-0.125, -0.013, -0.097), "ober": 0.168, "unter": 0.177, "hals": Vector3(0, 0.036, -0.148), "kopf": Vector3(0, 0.040, -0.258), "kopf_r": 0.14, "brust": AABB(Vector3(-0.147, -0.154, -0.180), Vector3(0.294, 0.341, 0.37)), "halt": Vector3(-0.133, -0.099, -0.275), "sack": Vector3(0, 0.222, 0.060), "mass": Vector3(0.21, 0.13, 0.26)},
	"mokka": {"schulter": Vector3(-0.133, -0.024, -0.071), "ober": 0.194, "unter": 0.186, "hals": Vector3(0, 0.033, -0.126), "kopf": Vector3(0, 0.038, -0.265), "kopf_r": 0.117, "brust": AABB(Vector3(-0.189, -0.154, -0.164), Vector3(0.378, 0.539, 0.379)), "halt": Vector3(-0.141, -0.119, -0.267), "sack": Vector3(0, 0.200, 0.330), "mass": Vector3(0.24, 0.13, 0.23)}}
var schlimm := {}      ## Regel -> [Anzahl, schlimmster Wert, wo]


func _initialize() -> void:
	var laeufe := 0
	for figur: String in F:
		for raus: bool in [false, true]:
			for last: float in [0.0, 0.5, 1.0]:
				for g: Vector3 in [Vector3(0.04, 0.02, 0.06), Vector3(0.09, 0.015, 0.17), Vector3(0.12, 0.10, 0.12), Vector3(0.30, 0.12, 0.20)]:
					for voll: float in [0.72, 1.22]:
						_lauf(figur, raus, last, g, voll)
						laeufe += 1
	for r: String in schlimm:
		print("  FEHLER  %-26s %5d mal, schlimmster Wert %.3f bei %s" % [r, schlimm[r][0], schlimm[r][1], schlimm[r][2]])
	print("%d Läufe, %d Regeln verletzt" % [laeufe, schlimm.size()])
	quit(1 if schlimm.size() else 0)


func _nein(regel: String, wert: float, wo: String) -> void:
	if not schlimm.has(regel):
		schlimm[regel] = [0, wert, wo]
	schlimm[regel][0] += 1
	if absf(wert) > absf(schlimm[regel][1]):
		schlimm[regel][1] = wert
		schlimm[regel][2] = wo


func _strecke(a: Vector3, b: Vector3, c: Vector3) -> float:
	return Geometry3D.get_closest_point_to_segment(c, a, b).distance_to(c)


func _lauf(figur: String, raus: bool, last: float, g: Vector3, voll: float) -> void:
	var q: Dictionary = F[figur]
	var klein := minf(1.0, q.ober / 0.25)
	g *= klein
	var arm: float = q.ober + q.unter
	var d := q.duplicate()
	d.merge({"figur": figur, "raus": raus, "last": last, "hoehe": q.mass.y, "teil_mass": g})
	d.teil = Transform3D(Basis.from_euler(Vector3(0.4, 0.9, -0.3)), q.halt)
	d.griff_b = Basis.looking_at(Vector3(0.1, 0.8, -0.3).normalized(), Vector3(0, -0.3, -1).normalized())
	d.griff = q.halt + Vector3(-0.01, -g.y * 0.5 - 0.04, 0.02)
	var x: RefCounted = (load("res://player/stopfgeste.gd") as GDScript).new()
	x.beginnen(d)
	var zeit: float = x.dauer()
	var sack := Transform3D(Basis.IDENTITY, q.sack)
	var m := Vector3(q.mass.x, q.mass.y * voll, q.mass.z)
	var vor := Vector3.INF
	var vor_b := Basis.IDENTITY
	var vor_t := Transform3D.IDENTITY
	var fest := Transform3D.IDENTITY
	var hat := false
	var vor_e := Vector3.INF
	var alt := {}
	for i in N + 1:
		var t := float(i) / N
		var s: Dictionary = x.stand(t, sack, m)
		x.nachziehen(alt, s, zeit / N) # wie im Spiel
		alt = s
		var wo := "%s %s last %.1f Teil %.2f voll %.1f t %.3f" % [figur, "raus" if raus else "rein", last, g.z, voll, t]
		var h: Vector3 = s.pfote
		if not h.is_finite() or not (s.teil as Transform3D).is_finite() or not (s.pfote_b as Basis).is_finite():
			_nein("NaN", 1.0, wo)
			continue
		var sch: Vector3 = q.schulter + s.schulter
		var l := h.distance_to(sch) / arm
		if s.w > 0.5 and t > 0.05 and (l < 0.335 or l > (0.996 if figur == "mokka" else 0.972)):
			_nein("Armlänge", l, wo)
		var n := (h - sch).normalized()
		var ein: float = (q.ober * q.ober - q.unter * q.unter + pow(l * arm, 2)) / (2.0 * l * arm)
		var pol: Vector3 = (s.ellbogen - n * n.dot(s.ellbogen)).normalized()
		var e := sch + n * ein + pol * sqrt(maxf(0.0, q.ober * q.ober - ein * ein))
		if s.w > 0.5:
			var r: float = 0.62 * 0.5 * (q.brust as AABB).size.x
			var nah := INF
			for k in 9:
				var c := e.lerp(h, k / 8.0)
				nah = minf(nah, c.distance_to(Vector3(0, 0, clampf(c.z, q.brust.position.z, q.brust.end.z))))
			if nah < r - 0.004:
				_nein("Arm in der Brust", r - nah, wo)
			var kopf := q.kopf_r - _strecke(e, h, q.kopf) as float
			if kopf > 0.004:
				_nein("Unterarm im Kopf", kopf, wo)
			if h.distance_to(q.kopf) < q.kopf_r + 0.016:
				_nein("Pfote im Kopf", q.kopf_r + 0.02 - h.distance_to(q.kopf), wo)
		var im := sack.affine_inverse() * h
		var kasten := AABB(Vector3(-m.x, -q.mass.y, -m.z) * 0.5, m)
		var tiefe: float = im.z + m.z * 0.5
		if kasten.grow(-0.003).has_point(im) and tiefe > 0.052:
			_nein("Pfote im Sack", tiefe, wo)
		if vor != Vector3.INF:
			var v := h.distance_to(vor) * N / zeit / arm
			if v > 7.5:
				_nein("Tempo Pfote", v, wo)
			var w: float = (s.pfote_b as Basis).get_rotation_quaternion().angle_to(vor_b.get_rotation_quaternion()) * N / zeit
			if w > 22.0:
				_nein("Drehtempo Pfote rad/s", w, wo)
			var ve := e.distance_to(vor_e) * N / zeit / arm
			if ve > 11.0 and s.w > 0.3:
				_nein("Tempo Ellbogen", ve, wo)
			if not s.drin:
				var vt := (s.teil as Transform3D).origin.distance_to(vor_t.origin) * N / zeit / arm
				if vt > 7.5 and not (raus and t < 0.5):
					_nein("Tempo Teil", vt, wo)
		vor = h
		vor_b = s.pfote_b
		vor_t = s.teil
		vor_e = e
		if i == 0:
			if h.distance_to(d.griff) > 0.002: _nein("Start Pfote", h.distance_to(d.griff), wo)
			if not raus and (s.teil as Transform3D).origin.distance_to(q.halt) > 0.002: _nein("Start Teil", 1.0, wo)
		if s.greift and not s.drin:
			var f: Transform3D = (s.teil as Transform3D).affine_inverse() * Transform3D(s.pfote_b, h)
			if hat and f.origin.distance_to(fest.origin) > 0.02 and not raus:
				_nein("Griff rutscht", f.origin.distance_to(fest.origin), wo)
			if not hat:
				hat = true
				fest = f
		var auf := sack * Vector3(0, 0, -m.z * 0.5)
		if s.w > 0.5 and tiefe > -0.01 and kasten.grow(0.01).has_point(im) and s.deckel < 2.3:
			_nein("Deckel nicht offen", s.deckel, wo)
		if not s.drin and t > 0.02: # das Teil steckt nicht seitlich im Sack und nicht im Kopf
			var o: Vector3 = (s.teil as Transform3D).origin
			if o.distance_to(q.kopf) < q.kopf_r + minf(g.x, minf(g.y, g.z)) * 0.4:
				_nein("Teil im Kopf", o.distance_to(q.kopf), wo)
			var oben := sack.affine_inverse() * o
			if oben.z > -m.z * 0.5 + 0.01 and oben.y > -q.mass.y * 0.5 + m.y:
				_nein("Teil über dem Sack", oben.y, wo)
			if (s.teil as Transform3D).origin.z > -m.z * 0.5 + q.sack.z and s.deckel < 2.3:
				_nein("Teil durch den Deckel", s.deckel, wo)
		if i == N:
			if raus and (s.teil as Transform3D).origin.distance_to(q.halt) > 0.002: _nein("Ende Teil", 1.0, wo)
			if not raus and s.w > 0.001: _nein("Ende w", s.w, wo)

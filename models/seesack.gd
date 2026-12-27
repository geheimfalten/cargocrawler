extends RefCounted
## Seesaecke in drei Ausfuehrungen. +Y zeigt zum Hals, der Ursprung liegt in der Mitte.
## h_seesack_FORM: das Fundstueck (halb voll, fuer Kollision und Katalog). seesack_FORM_0 .. _4: schlaff bis prall.
## seesack_FORM_hals: der zugezogene Hals, Drehpunkt an der Schnur. seesack_FORM_gurt: ein Glied des Gurts, 1 m lang entlang Z.

const FORMEN := ["segeltuch", "bergung", "flicken"]
const L := 0.56
const R := 0.122
const STUFEN := 5
const SEITEN := 36
const TUCH := {"segeltuch": Color("767a55"), "bergung": Color("d2682a"), "flicken": Color("3b5874")}
const BODEN := {"segeltuch": Color("4a4434"), "bergung": Color("343a3f"), "flicken": Color("6b4a33")}
const BAND := {"segeltuch": Color("c9bc97"), "bergung": Color("4a5157"), "flicken": Color("8a6844")}
const SEIL := Color("cbb88f")


static func ids() -> PackedStringArray:
	var o := PackedStringArray()
	for f: String in FORMEN:
		o.push_back("h_seesack_" + f)
		for s in STUFEN:
			o.push_back("seesack_%s_%d" % [f, s])
		o.push_back("seesack_%s_hals" % f)
		o.push_back("seesack_%s_gurt" % f)
	return o


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var teil := id.trim_prefix("h_").trim_prefix("seesack_")
	var form := teil.get_slice("_", 0)
	if id.begins_with("h_"):
		_sack(k, form, 0.5)
		k.push(Vector3(0, L * 0.5 - 0.012, 0))
		_hals(k, form)
		k.pop()
	elif teil.ends_with("hals"):
		_hals(k, form)
	elif teil.ends_with("gurt"):
		k.mat(BAND[form], 0.0, 0.85).box(Vector3(0.034, 0.005, 1.0), 0.0015)
	else:
		_sack(k, form, float(teil.get_slice("_", 1)) / (STUFEN - 1))
	return k


## Oberflaeche: voll ist er prall und beult, leer faellt er oben zusammen, was drin ist, liegt unten.
static func _punkt(form: String, voll: float, t: float, a: float) -> Vector3:
	var lage := float(FORMEN.find(form)) * 2.1
	var hier := clampf((voll * 1.3 - t) * 2.6 + 0.45, 0.0, 1.0)          # so prall ist er auf dieser Hoehe
	var rund := minf(1.0, sqrt(clampf(t / 0.075, 0.0, 1.0)) * 0.5 + 0.5 * smoothstep(0.0, 0.06, t))
	var zu := 1.0 - 0.8 * pow(smoothstep(0.8, 1.0, t), 1.3)              # zum Hals hin zugezogen
	var r := R * rund * zu * lerpf(0.72, 1.03, hier)
	r *= 1.0 + 0.09 * voll * sin(PI * clampf(t * 1.25, 0.0, 1.0))
	# Beulen vom Inhalt
	r *= 1.0 + 0.05 * hier * (sin(a * 2.0 + t * 9.0 + lage) * sin(t * 13.0 + lage) + 0.6 * sin(a * 3.0 - t * 15.0 + lage * 2.0))
	# Falten: laengs zum Hals, quer im schlaffen Stoff
	var falte := smoothstep(0.62, 0.98, t)
	r *= 1.0 + 0.085 * falte * sin(a * 12.0 + sin(t * 9.0))
	var knick := (1.0 - hier) * smoothstep(0.05, 0.2, t) * (1.0 - falte)
	r *= 1.0 - knick * (0.12 * pow(absf(sin(t * 19.0 + 0.7 * sin(a * 2.0 + lage))), 3.0) + 0.05 * sin(a * 5.0 + t * 21.0))
	var flach := lerpf(0.55, 1.0, lerpf(hier, 1.0, 0.25 * smoothstep(0.85, 1.0, t)))
	var y := (t - 0.5) * L * lerpf(0.93, 1.0, voll)
	if t < 0.02:
		y += 0.006
	return Vector3(cos(a) * r * lerpf(1.12, 1.0, hier), y, sin(a) * r * flach)


static func _farbe(form: String, t: float, a: float) -> Color:
	var c: Color = TUCH[form]
	var w := fposmod(a, TAU)
	if t < 0.13:
		return BODEN[form]
	match form:
		"segeltuch":
			if absf(t - 0.3) < 0.022 or absf(t - 0.36) < 0.009:
				return Color("ddd6bd")
			if absf(w - PI) < 0.07:
				return c.darkened(0.25) # Laengsnaht
		"bergung":
			if absf(t - 0.32) < 0.03 or absf(t - 0.7) < 0.03:
				return Color("cdd3cf")
			if absf(t - 0.32) < 0.045 or absf(t - 0.7) < 0.045:
				return Color("343a3f")
		"flicken":
			if t > 0.36 and t < 0.6 and w > 0.5 and w < 1.45:
				return Color("b4442f")
			if t > 0.2 and t < 0.4 and w > 2.5 and w < 3.4:
				return Color("c9973b")
			if t > 0.52 and t < 0.74 and w > 4.0 and w < 4.8:
				return Color("7d8f6a")
			return c if int(floorf(w / TAU * 12.0)) % 2 == 0 else Color("c4b99d")
	return c


static func _sack(k: MeshKit, form: String, voll: float) -> void:
	var pts := PackedVector3Array()
	var farben := PackedColorArray()
	var idx := PackedInt32Array()
	var hoehen := PackedFloat32Array([0.0, 0.008, 0.022, 0.045, 0.075])
	for j in 34:
		hoehen.push_back(0.105 + 0.895 * j / 33.0)
	for t in hoehen:
		for s in SEITEN:
			var a := TAU * s / SEITEN
			pts.push_back(_punkt(form, voll, t, a) * (Vector3(0.3, 1, 0.3) if t == 0.0 else Vector3.ONE))
			farben.push_back(_farbe(form, t, a))
	for j in hoehen.size() - 1:
		for s in SEITEN:
			var a := j * SEITEN + s
			var b := j * SEITEN + (s + 1) % SEITEN
			idx.append_array([a, b, a + SEITEN, b, b + SEITEN, a + SEITEN])
	# Boden schliessen
	pts.push_back(Vector3(0, pts[0].y, 0))
	farben.push_back(BODEN[form])
	for s in SEITEN:
		idx.append_array([pts.size() - 1, (s + 1) % SEITEN, s])
	k.mat(TUCH[form], 0.0, 0.85).raw(pts, idx, 70.0, farben)
	# Naht um den Boden
	var naht := PackedVector3Array()
	for s in SEITEN + 1:
		var q := _punkt(form, voll, 0.13, TAU * s / SEITEN)
		naht.push_back(Vector3(q.x * 1.012, q.y, q.z * 1.012))
	k.mat(BAND[form], 0.0, 0.85).tube(naht, 0.0042, 5, false)
	# Ringe fuer den Gurt, unten und oben auf derselben Seite
	for t: float in [0.13, 0.86]:
		var q := _punkt(form, voll, t, PI * 0.5)
		k.mat(BAND[form], 0.0, 0.85).push(q + Vector3(0, 0, 0.001)).box(Vector3(0.036, 0.05, 0.008), 0.002).pop()
		k.mat(Color("a6ada9"), 0.85, 0.35).push(q + Vector3(0, 0, 0.016), Vector3(0, 90, 0)).torus(0.015, 0.0032, 14, 6).pop()
	# Traggriff quer
	var g := PackedVector3Array()
	for s in 5:
		var t := 0.42 + 0.05 * s
		var q := _punkt(form, voll, t, -PI * 0.5)
		g.push_back(Vector3(q.x, q.y, q.z - 0.026 * sin(PI * s / 4.0) - 0.002))
	k.mat(BAND[form], 0.0, 0.85).tube(MeshKit.smooth_points(g, 3), 0.007, 6)


## Kraus gezogener Stoff mit Schnur und zwei losen Enden
static func _hals(k: MeshKit, form: String) -> void:
	var c: Color = TUCH[form]
	var reihen := [[-0.03, 0.03], [-0.012, 0.024], [0.0, 0.021], [0.012, 0.024], [0.035, 0.04], [0.06, 0.054], [0.078, 0.06], [0.074, 0.05], [0.045, 0.026], [0.02, 0.008]]
	var pts := PackedVector3Array()
	var farben := PackedColorArray()
	var idx := PackedInt32Array()
	for j in reihen.size():
		for s in SEITEN:
			var a := TAU * s / SEITEN
			var auf := smoothstep(0.0, 0.07, reihen[j][0])
			var r: float = reihen[j][1] * (1.0 + (0.1 + 0.16 * auf) * sin(a * 9.0))
			pts.push_back(Vector3(cos(a) * r, reihen[j][0] + 0.008 * auf * sin(a * 4.0 + 1.0), sin(a) * r))
			farben.push_back(c if j < 7 else c.darkened(0.6))
	for j in reihen.size() - 1:
		for s in SEITEN:
			var a := j * SEITEN + s
			var b := j * SEITEN + (s + 1) % SEITEN
			idx.append_array([a, b, a + SEITEN, b, b + SEITEN, a + SEITEN])
	k.mat(c, 0.0, 0.85).raw(pts, idx, 75.0, farben)
	k.mat(SEIL, 0.0, 0.9)
	for y: float in [-0.004, 0.006]:
		k.push(Vector3(0, y, 0)).torus(0.025, 0.0045, 20, 6).pop()
	for s: float in [-1.0, 1.0]:
		var e := PackedVector3Array([Vector3(s * 0.008, 0, 0.026), Vector3(s * 0.02, 0.012, 0.046), Vector3(s * 0.034, -0.02, 0.06), Vector3(s * 0.03, -0.07 - 0.02 * s, 0.056)])
		k.tube(MeshKit.smooth_points(e, 4), 0.0036, 6)
		k.push(e[3]).sphere(0.0075, 8, 6).pop()

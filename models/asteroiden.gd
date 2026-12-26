extends RefCounted
## Wrackfeld: Naturgestein und abgerissene Schiffsbauteile.
## Alle Abmessungen in Metern. Deterministische Geometrie ohne externe Ressourcen.


static func ids() -> PackedStringArray:
	return [
		"asteroid_1", "asteroid_2", "asteroid_3",
		"asteroid_4", "asteroid_5", "asteroid_6",
		"brocken_1", "brocken_2", "brocken_3",
		"brocken_4", "brocken_5",
		"splitter_1", "splitter_2", "splitter_3", "splitter_4",
		"truemmer_1", "truemmer_2", "truemmer_3",
		"truemmer_4", "truemmer_5"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"asteroid_1": _asteroid_1(k)
		"asteroid_2": _asteroid_2(k)
		"asteroid_3": _asteroid_3(k)
		"asteroid_4": _asteroid_4(k)
		"asteroid_5": _asteroid_5(k)
		"asteroid_6": _asteroid_6(k)
		"brocken_1": _brocken_1(k)
		"brocken_2": _brocken_2(k)
		"brocken_3": _brocken_3(k)
		"brocken_4": _brocken_4(k)
		"brocken_5": _brocken_5(k)
		"splitter_1": _splitter_1(k)
		"splitter_2": _splitter_2(k)
		"splitter_3": _splitter_3(k)
		"splitter_4": _splitter_4(k)
		"truemmer_1": _truemmer_1(k)
		"truemmer_2": _truemmer_2(k)
		"truemmer_3": _truemmer_3(k)
		"truemmer_4": _truemmer_4(k)
		"truemmer_5": _truemmer_5(k)
	return k.recenter()


# -------------------------------------------------------------------------------
# Gestein
# -------------------------------------------------------------------------------

# Formtypen fuer die grossraeumige Verformung vor den Einschlaegen.
const LANG := 0
const KANTIG := 1
const DOPPEL := 2
const PLATTE := 3
const KRATER := 4
const SPALT := 5

const KEINE_ADER := 0
const ROSTERZ := 1
const EIS := 2


static func _asteroid_1(k: MeshKit) -> void:
	# Laenglicher, asymmetrisch auslaufender Monolith.
	_stein(k, 18437, 13.6, 4, LANG, Vector3(1.64, 0.79, 0.94),
		Color("514e49"), Color("77736a"), KEINE_ADER, 7)


static func _asteroid_2(k: MeshKit) -> void:
	# Blockiger Eisenkoerper mit grossen Scherflaechen.
	_stein(k, 39071, 10.8, 4, KANTIG, Vector3(1.14, 0.96, 1.04),
		Color("494643"), Color("736b60"), ROSTERZ, 5)


static func _asteroid_3(k: MeshKit) -> void:
	# Zwei ungleich grosse Kontaktkoerper mit eingeschnuerter Taille.
	_stein(k, 72539, 13.9, 4, DOPPEL, Vector3(1.58, 0.94, 0.91),
		Color("55504a"), Color("80776b"), KEINE_ADER, 8)


static func _asteroid_4(k: MeshKit) -> void:
	# Duenne geschichtete Scholle mit schraeger Abbruchkante.
	_stein(k, 52183, 11.7, 4, PLATTE, Vector3(1.32, 0.43, 1.05),
		Color("484d50"), Color("717a7e"), EIS, 6)


static func _asteroid_5(k: MeshKit) -> void:
	# Alte Regolithoberflaeche mit mehreren Generationen von Einschlaegen.
	_stein(k, 91733, 9.4, 4, KRATER, Vector3(1.09, 0.91, 1.0),
		Color("514b44"), Color("80766a"), KEINE_ADER, 18)


static func _asteroid_6(k: MeshKit) -> void:
	# Tief aufgerissener Kern mit versetzten Schollen.
	_stein(k, 64811, 12.5, 4, SPALT, Vector3(1.29, 0.87, 1.06),
		Color("424447"), Color("6c6d6c"), KEINE_ADER, 6)


static func _brocken_1(k: MeshKit) -> void:
	_stein(k, 21101, 2.45, 3, KANTIG, Vector3(1.18, 0.83, 0.93),
		Color("514c45"), Color("81796e"), KEINE_ADER, 3)


static func _brocken_2(k: MeshKit) -> void:
	_stein(k, 21121, 1.86, 3, LANG, Vector3(1.47, 0.62, 0.84),
		Color("41474b"), Color("747a7c"), KEINE_ADER, 2)


static func _brocken_3(k: MeshKit) -> void:
	_stein(k, 21143, 2.17, 3, PLATTE, Vector3(1.12, 0.39, 0.98),
		Color("544e48"), Color("81766b"), KEINE_ADER, 3)


static func _brocken_4(k: MeshKit) -> void:
	_stein(k, 21163, 1.38, 3, SPALT, Vector3(1.19, 0.87, 0.78),
		Color("434344"), Color("73706d"), KEINE_ADER, 2)


static func _brocken_5(k: MeshKit) -> void:
	_stein(k, 21187, 1.08, 3, KRATER, Vector3(1.04, 0.88, 0.94),
		Color("5a5149"), Color("897c6c"), KEINE_ADER, 5)


static func _splitter_1(k: MeshKit) -> void:
	_stein(k, 31013, 0.58, 2, LANG, Vector3(1.51, 0.43, 0.60),
		Color("47494a"), Color("797b78"), KEINE_ADER, 0)


static func _splitter_2(k: MeshKit) -> void:
	_stein(k, 31039, 0.41, 2, PLATTE, Vector3(1.14, 0.26, 0.87),
		Color("534b42"), Color("887c6b"), KEINE_ADER, 0)


static func _splitter_3(k: MeshKit) -> void:
	_stein(k, 31051, 0.29, 2, KANTIG, Vector3(0.91, 1.14, 0.74),
		Color("4d4a47"), Color("76716b"), KEINE_ADER, 1)


static func _splitter_4(k: MeshKit) -> void:
	_stein(k, 31081, 0.22, 2, SPALT, Vector3(1.32, 0.58, 0.71),
		Color("424649"), Color("727876"), KEINE_ADER, 0)


# Der Schluessel ist unabhaengig von der Laufrichtung der Kante.
# Dadurch verwenden beide angrenzenden Dreiecke denselben Mittelpunkt.
static func _mitte(p: PackedVector3Array, cache: Dictionary,
		a: int, b: int) -> int:
	var key := mini(a, b) * 65536 + maxi(a, b)
	if cache.has(key):
		return int(cache[key])
	var idx := p.size()
	p.push_back((p[a] + p[b]).normalized())
	cache[key] = idx
	return idx


static func _ikosaeder(p: PackedVector3Array,
		stufen: int) -> PackedInt32Array:
	var g := (1.0 + sqrt(5.0)) * 0.5
	for v: Vector3 in [
		Vector3(-1, g, 0), Vector3(1, g, 0),
		Vector3(-1, -g, 0), Vector3(1, -g, 0),
		Vector3(0, -1, g), Vector3(0, 1, g),
		Vector3(0, -1, -g), Vector3(0, 1, -g),
		Vector3(g, 0, -1), Vector3(g, 0, 1),
		Vector3(-g, 0, -1), Vector3(-g, 0, 1)
	]:
		p.push_back(v.normalized())

	# MeshKit.raw verwendet (c-a).cross(b-a) fuer die Flaechennormale.
	var idx := PackedInt32Array([
		0, 5, 11,  0, 1, 5,  0, 7, 1,  0, 10, 7,  0, 11, 10,
		1, 9, 5,  5, 4, 11,  11, 2, 10,  10, 6, 7,  7, 8, 1,
		3, 4, 9,  3, 2, 4,  3, 6, 2,  3, 8, 6,  3, 9, 8,
		4, 5, 9,  2, 11, 4,  6, 10, 2,  8, 7, 6,  9, 1, 8
	])

	for level: int in stufen:
		var cache: Dictionary = {}
		var neu := PackedInt32Array()
		neu.resize(idx.size() * 4)
		var w := 0
		for t: int in range(0, idx.size(), 3):
			var a := idx[t]
			var b := idx[t + 1]
			var c := idx[t + 2]
			var ab := _mitte(p, cache, a, b)
			var bc := _mitte(p, cache, b, c)
			var ca := _mitte(p, cache, c, a)
			neu[w] = a
			neu[w + 1] = ab
			neu[w + 2] = ca
			neu[w + 3] = b
			neu[w + 4] = bc
			neu[w + 5] = ab
			neu[w + 6] = c
			neu[w + 7] = ca
			neu[w + 8] = bc
			neu[w + 9] = ab
			neu[w + 10] = bc
			neu[w + 11] = ca
			w += 12
		idx = neu
	return idx


static func _richtung(rng: RandomNumberGenerator) -> Vector3:
	var h := rng.randf_range(-1.0, 1.0)
	var a := rng.randf_range(0.0, TAU)
	var r := sqrt(maxf(0.0, 1.0 - h * h))
	return Vector3(r * cos(a), h, r * sin(a))


static func _rauschen(seed_wert: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = seed_wert
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 1.0
	n.fractal_type = FastNoiseLite.FRACTAL_NONE
	return n


# Die Parameter der Einschlaege liegen in der unverformten Richtungskugel.
# xyz ist die Achse, w der Sehnenradius des Kraterrandes.
static func _einschlaege(rng: RandomNumberGenerator, anzahl: int,
		form: int, stufen: int) -> Array[Vector4]:
	var krater: Array[Vector4] = []
	for i: int in anzahl:
		var r := rng.randf_range(0.145, 0.265)
		if i == 0:
			r = 0.49 if form == KRATER else 0.36
		elif i == 1:
			r = 0.37 if form == KRATER else 0.285
		elif i < 5 and form == KRATER:
			r = rng.randf_range(0.255, 0.335)
		if stufen == 3:
			r = maxf(r, 0.29)
		elif stufen == 2:
			r = 0.43

		var d := _richtung(rng)
		for versuch: int in 24:
			var frei := true
			for alt: Vector4 in krater:
				var achse := Vector3(alt.x, alt.y, alt.z)
				if d.distance_to(achse) < (r + alt.w) * 0.86:
					frei = false
					break
			if frei:
				break
			d = _richtung(rng)
		krater.push_back(Vector4(d.x, d.y, d.z, r))
	return krater


# Schnitt in normierten Koordinaten. Die radiale Projektion erhaelt
# unterschiedliche Punkte auch auf grossen ebenen Bruchflaechen.
static func _bruchflaechen(rng: RandomNumberGenerator,
		form: int, stufen: int) -> Array[Plane]:
	var ebenen: Array[Plane] = []
	var anzahl := 5
	var tiefe := 0.86
	match form:
		KANTIG:
			anzahl = 10
			tiefe = 0.74
		PLATTE:
			anzahl = 6
			tiefe = 0.81
			ebenen.push_back(Plane(Vector3(0.12, 1.0, -0.07).normalized(), 0.73))
			ebenen.push_back(Plane(Vector3(-0.06, -1.0, 0.11).normalized(), 0.69))
		DOPPEL:
			anzahl = 4
			tiefe = 0.91
		KRATER:
			anzahl = 3
			tiefe = 0.91
		SPALT:
			anzahl = 7
			tiefe = 0.80
		LANG:
			anzahl = 5
			tiefe = 0.84
	if stufen == 2:
		anzahl += 2
		tiefe -= 0.09
	for i: int in anzahl:
		var d := _richtung(rng)
		for versuch: int in 12:
			var frei := true
			for e: Plane in ebenen:
				if d.dot(e.normal) > 0.83:
					frei = false
					break
			if frei:
				break
			d = _richtung(rng)
		ebenen.push_back(Plane(d, rng.randf_range(tiefe - 0.055, tiefe + 0.09)))
	return ebenen


static func _stein(k: MeshKit, seed_wert: int, durchmesser: float,
		stufen: int, form: int, streckung: Vector3, dunkel: Color,
		hell: Color, ader: int, anzahl_krater: int) -> void:
	# 4 Stufen: 2562 Punkte, 5120 Dreiecke.
	# 3 Stufen: 642 Punkte, 1280 Dreiecke.
	# 2 Stufen: 162 Punkte, 320 Dreiecke.
	var punkte := PackedVector3Array()
	var idx := _ikosaeder(punkte, stufen)
	var farben := PackedColorArray()
	farben.resize(punkte.size())

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_wert
	var n := _rauschen(seed_wert)
	var m := _rauschen(seed_wert + 4099)
	var ebenen := _bruchflaechen(rng, form, stufen)
	var krater := _einschlaege(rng, anzahl_krater, form, stufen)
	var lage := Basis.from_euler(Vector3(
		rng.randf_range(-0.45, 0.45),
		rng.randf_range(-0.62, 0.62),
		rng.randf_range(-0.38, 0.38)))
	var ader_normale := Vector3(0.41, 0.78, -0.47).normalized()
	var klein := Vector3.ONE * 100.0
	var gross := -klein

	for i: int in punkte.size():
		var d := lage * punkte[i]
		var breit := n.get_noise_3dv(d * 1.43)
		var mittel := m.get_noise_3dv(d * 3.65 + Vector3(4.3, -1.2, 7.8))
		var fein := n.get_noise_3dv(d * 8.7 + Vector3(3.1, 6.4, -2.7))
		var korn := m.get_noise_3dv(d * 17.4)
		var gratfeld := n.get_noise_3dv(d * 3.1 + Vector3(-8.1, 2.6, 1.7))
		var grat := pow(maxf(0.0, 1.0 - absf(gratfeld) * 2.2), 3.0)
		var radius := 0.98 + breit * 0.225 + mittel * 0.105
		radius += fein * 0.045 + korn * 0.016 + grat * 0.059
		if stufen == 2:
			radius += mittel * 0.11 + fein * 0.045
		elif stufen == 3:
			radius += mittel * 0.045

		var spalte := 0.0
		var schicht := 0.0
		var seite := 0.0

		match form:
			LANG:
				radius *= 1.0 + d.x * 0.115 - 0.07 * d.y * d.z
				radius += 0.045 * sin(d.x * 5.2 + d.z * 1.8)
			KANTIG:
				var achse := maxf(absf(d.x), maxf(absf(d.y), absf(d.z)))
				radius *= lerpf(1.0, 0.91 / achse, 0.48)
			DOPPEL:
				# Die Taille liegt leicht neben dem geometrischen Mittelpunkt.
				var u := d.x + 0.105 + d.z * 0.075
				var taille := exp(-u * u * 13.5)
				radius *= 1.055 - 0.385 * taille + 0.105 * d.x
				radius += 0.058 * d.y * signf(u)
			PLATTE:
				schicht = sin((d.y + mittel * 0.055 + d.x * 0.13) * 27.0)
				radius += schicht * 0.027 * (1.0 - absf(d.y))
				radius *= 1.0 + 0.09 * d.x - 0.065 * d.z
			KRATER:
				radius += 0.095 * d.x * d.y - 0.055 * d.z
			SPALT:
				var riss := d.x + 0.24 * d.y - 0.13 * d.z + mittel * 0.085
				var oeffnung := smoothstep(-0.58, 0.34, d.y - d.z * 0.53)
				spalte = (1.0 - smoothstep(0.018, 0.175, absf(riss))) * oeffnung
				seite = smoothstep(-0.075, 0.075, riss) - 0.5
				radius -= spalte * 0.405
				radius += 0.085 * seite * oeffnung
				radius += 0.043 * exp(-pow((absf(riss) - 0.19) / 0.075, 2.0)) * oeffnung

		# Begrenzung auf wenige echte Ebenen mit gebrochenen Randgraten.
		var schnitt := 0.0
		var kante := 0.0
		for e: Plane in ebenen:
			var proj := e.normal.dot(d)
			if proj <= 0.30:
				continue
			var grenze := e.d / proj
			var abstand := radius - grenze
			if abstand > 0.0:
				schnitt = maxf(schnitt, smoothstep(0.0, 0.12, abstand))
				radius = grenze
			kante = maxf(kante, 1.0 - smoothstep(0.0, 0.047, absf(abstand)))

		# Kraterboeden sind Ebenen senkrecht zur Einschlagachse.
		# Die Boeschung verbindet sie mit einem schmalen Auswurfring.
		var boden := 0.0
		var rand := 0.0
		for kr: Vector4 in krater:
			var achse := Vector3(kr.x, kr.y, kr.z)
			var cos_w := d.dot(achse)
			if cos_w < 1.0 - kr.w * kr.w * 1.10:
				continue
			var dist := sqrt(maxf(0.0, 2.0 - 2.0 * cos_w))
			var q := dist / kr.w
			q *= 1.0 + fein * 0.055 + mittel * 0.032
			if q >= 1.43:
				continue

			var mulde := 1.0 - smoothstep(0.43, 0.96, q)
			var lippe := exp(-pow((q - 1.015) / 0.16, 2.0))
			var auswurf := exp(-pow((q - 1.15) / 0.235, 2.0))
			var grund := 0.98 + n.get_noise_3dv(achse * 1.43) * 0.225
			grund += m.get_noise_3dv(achse * 3.65 + Vector3(4.3, -1.2, 7.8)) * 0.105
			match form:
				LANG:
					grund *= 1.0 + achse.x * 0.115 - 0.07 * achse.y * achse.z
					grund += 0.045 * sin(achse.x * 5.2 + achse.z * 1.8)
				DOPPEL:
					var u := achse.x + 0.105 + achse.z * 0.075
					grund *= 1.055 - 0.385 * exp(-u * u * 13.5) + 0.105 * achse.x
					grund += 0.058 * achse.y * signf(u)
				PLATTE:
					grund *= 1.0 + 0.09 * achse.x - 0.065 * achse.z
				KRATER:
					grund += 0.095 * achse.x * achse.y - 0.055 * achse.z
			for e: Plane in ebenen:
				var nd := e.normal.dot(achse)
				if nd > 0.3:
					grund = minf(grund, e.d / nd)

			var tiefe := kr.w * (0.50 if form == KRATER else 0.43)
			var ebener_boden := maxf(0.26, grund - tiefe) / maxf(cos_w, 0.45)
			ebener_boden += korn * 0.005
			radius = lerpf(radius, minf(radius, ebener_boden), mulde)
			radius += kr.w * (lippe * 0.195 + auswurf * 0.038) * (1.0 + fein * 0.24)
			boden = maxf(boden, mulde)
			rand = maxf(rand, lippe)

		# Die grossen Formverschiebungen erfolgen nach dem radialen Schnitt.
		var p := d * maxf(radius, 0.19)
		match form:
			LANG:
				p.y += 0.125 * (p.x * p.x - 0.32)
				p.z += 0.09 * p.x * p.y
			DOPPEL:
				p.y += 0.125 * p.x + 0.06 * p.x * p.x
				p.z -= 0.09 * p.x
			PLATTE:
				p.y += 0.145 * p.x - 0.095 * p.z + 0.11 * p.x * p.z
			SPALT:
				p.y += seite * 0.105 * smoothstep(-0.65, 0.35, d.y)
				p.z += seite * 0.085

		p *= streckung
		punkte[i] = p
		klein = klein.min(p)
		gross = gross.max(p)

		# Farbablagerungen folgen der Geologie und der Einschlagtiefe.
		var ton := 0.38 + breit * 0.26 + mittel * 0.18 + fein * 0.14 + korn * 0.09
		ton += grat * 0.17 + kante * 0.105 + schnitt * 0.075 + rand * 0.26
		ton += schicht * 0.065
		var farbe := dunkel.lerp(hell, clampf(ton, 0.0, 1.0))
		farbe = farbe.lerp(Color("292a2b"), boden * 0.65)
		farbe = farbe.lerp(Color("202225"), spalte * 0.86)

		if ader != KEINE_ADER:
			var feld := d.dot(ader_normale) + breit * 0.19 + mittel * 0.085 + fein * 0.025
			var haupt := 1.0 - smoothstep(0.014, 0.080, absf(feld - 0.105))
			var zweig := 1.0 - smoothstep(0.008, 0.048, absf(feld + 0.17 + d.x * 0.28))
			zweig *= smoothstep(-0.4, 0.32, d.z)
			var einschluss := maxf(haupt, zweig * 0.83)
			einschluss *= clampf(0.75 + mittel * 0.52 + korn * 0.24, 0.15, 1.0)
			einschluss *= 1.0 - boden * 0.75
			if ader == ROSTERZ:
				var erz := Color("75442e").lerp(Color("b66b3c"), clampf(0.55 + fein, 0.0, 1.0))
				farbe = farbe.lerp(erz, einschluss)
			else:
				var eis := Color("859fa5").lerp(Color("c2d3d0"), clampf(0.48 + fein, 0.0, 1.0))
				farbe = farbe.lerp(eis, einschluss * 0.91)

		farben[i] = farbe

	# Exakte groesste AABB-Ausdehnung unabhaengig vom Seed.
	var ausdehnung := gross - klein
	var faktor := durchmesser / maxf(ausdehnung.x, maxf(ausdehnung.y, ausdehnung.z))
	for i: int in punkte.size():
		punkte[i] *= faktor

	k.mat(dunkel, 0.045 if ader == ROSTERZ else 0.015, 0.93)
	k.raw(punkte, idx, 28.0, farben)


# -------------------------------------------------------------------------------
# Gemeinsame Blech- und Beschlaggeometrie
# -------------------------------------------------------------------------------

# Viereck mit nach aussen gerichteter Normale entlang (b-a) x (d-a).
static func _feld(idx: PackedInt32Array, a: int, b: int, c: int, d: int) -> void:
	idx.append_array(PackedInt32Array([a, c, b, a, d, c]))


# Geschlossene, dickwandige Schale zwischen zwei unregelmaessigen Randlinien.
# Pro Querschnitt folgen aussen unten, aussen oben, innen unten, innen oben.
static func _schale(k: MeshKit, unten: PackedVector3Array,
		oben: PackedVector3Array, normalen: PackedVector3Array,
		dicke: float, lack: Color, innen: Color, winkel: float) -> void:
	var p := PackedVector3Array()
	var idx := PackedInt32Array()
	var farben := PackedColorArray()
	for i: int in unten.size():
		var off := normalen[i].normalized() * dicke
		p.push_back(unten[i])
		p.push_back(oben[i])
		p.push_back(unten[i] - off)
		p.push_back(oben[i] - off)
		farben.push_back(lack)
		farben.push_back(lack)
		farben.push_back(innen)
		farben.push_back(innen)
		if i == 0:
			continue
		var a := (i - 1) * 4
		var b := i * 4
		_feld(idx, a, b, b + 1, a + 1)
		_feld(idx, a + 2, a + 3, b + 3, b + 2)
		_feld(idx, a, a + 2, b + 2, b)
		_feld(idx, a + 1, b + 1, b + 3, a + 3)

	var ende := (unten.size() - 1) * 4
	_feld(idx, 0, 1, 3, 2)
	_feld(idx, ende, ende + 2, ende + 3, ende + 1)
	k.mat(lack, 0.56, 0.57)
	k.raw(p, idx, winkel, farben)


static func _steg(k: MeshKit, a: Vector3, b: Vector3,
		breite: float, tiefe: float, fase: float) -> void:
	var v := b - a
	k.push_dir((a + b) * 0.5, v)
	k.box(Vector3(breite, v.length(), tiefe), fase)
	k.pop()


static func _hohlring(k: MeshKit, pos: Vector3, richtung: Vector3,
		aussen: float, innen: float, hoehe: float, seiten: int) -> void:
	var h := hoehe * 0.5
	var b := minf(0.007, minf(hoehe * 0.19, (aussen - innen) * 0.3))
	k.push_dir(pos, richtung)
	k.lathe(PackedVector2Array([
		Vector2(aussen - b, -h),
		Vector2(aussen, -h + b),
		Vector2(aussen, h - b),
		Vector2(aussen - b, h),
		Vector2(innen, h),
		Vector2(innen, -h),
		Vector2(aussen - b, -h)
	]), seiten, 32.0)
	k.pop()


# -------------------------------------------------------------------------------
# 1. Verbogene Huelle mit drei innenliegenden T-Spanten
# -------------------------------------------------------------------------------

static func _haut_z(x: float) -> float:
	var knick := maxf(0.0, x - 0.57)
	return 0.075 * x * x + 0.42 * knick + 0.19 * knick * knick


static func _haut_normal(x: float) -> Vector3:
	var steigung := 0.15 * x
	if x > 0.57:
		steigung += 0.42 + 0.38 * (x - 0.57)
	return Vector3(-steigung, 0, 1).normalized()


static func _truemmer_1(k: MeshKit) -> void:
	var xs := PackedFloat32Array([
		-1.82, -1.62, -1.40, -1.16, -0.94, -0.69, -0.44, -0.20,
		0.04, 0.28, 0.48, 0.57, 0.69, 0.84, 1.02, 1.16, 1.32, 1.45, 1.59, 1.72
	])
	var oben_y := PackedFloat32Array([
		0.72, 0.98, 1.01, 1.02, 1.02, 1.02, 1.015, 1.02,
		1.02, 1.02, 1.01, 0.96, 1.03, 0.83, 0.90, 0.62, 0.74, 0.32, 0.46, 0.12
	])
	var unten_y := PackedFloat32Array([
		-0.58, -0.81, -0.76, -0.94, -0.92, -0.93, -0.92, -0.94,
		-0.93, -0.93, -0.92, -0.84, -0.93, -0.75, -0.87, -0.74, -0.78, -0.57, -0.64, -0.43
	])
	var unten := PackedVector3Array()
	var oben := PackedVector3Array()
	var normen := PackedVector3Array()
	for i: int in xs.size():
		var x := xs[i]
		var z := _haut_z(x)
		var falte := maxf(0.0, x - 0.82)
		unten.push_back(Vector3(x, unten_y[i], z - falte * 0.09))
		oben.push_back(Vector3(x, oben_y[i], z + falte * 0.14))
		normen.push_back(_haut_normal(x))
	_schale(k, unten, oben, normen, 0.042, Color("a6ada9"), Color("545f64"), 22.0)

	# Warmgewalzte T-Profile, an der verbogenen Seite aus dem Blech gezogen.
	for x: float in [-1.34, -0.43, 0.43]:
		var n := _haut_normal(x)
		var rot := Vector3(0, rad_to_deg(atan2(n.x, n.z)), 0)
		k.push(Vector3(x, 0.015, _haut_z(x)), rot)
		k.mat(Color("48555a"), 0.73, 0.49)
		k.box(Vector3(0.055, 1.81, 0.19), 0.009, Vector3(0, 0, -0.126))
		k.mat(Color("788489"), 0.75, 0.43)
		k.box(Vector3(0.19, 1.84, 0.041), 0.007, Vector3(0, 0, -0.217))
		k.mat(Color("303a40"), 0.69, 0.58)
		for y: float in [-0.73, -0.28, 0.22, 0.72]:
			k.bolt(Vector3(0, y, -0.2375), Vector3.FORWARD, 0.024)
		k.pop()

	# Herstellerstreifen auf der wenig gekruemmten Aussenhaut.
	k.mat(Color("c75b2e"), 0.31, 0.53)
	for i: int in range(1, 11):
		var x0 := xs[i]
		var x1 := xs[i + 1]
		var a := Vector3(x0, 0.60, _haut_z(x0) + 0.011)
		var b := Vector3(x1, 0.60, _haut_z(x1) + 0.011)
		var v := b - a
		k.push((a + b) * 0.5, Vector3(0, -rad_to_deg(atan2(v.z, v.x)), 0))
		k.box(Vector3(v.length() - 0.001, 0.185, 0.015), 0.002)
		k.pop()

	k.mat(Color("313a3d"), 0.42, 0.52)
	k.push(Vector3(-0.49, 0.19, _haut_z(-0.49) + 0.021), Vector3(0, 4.2, 0))
	k.box(Vector3(0.66, 0.265, 0.028), 0.014)
	k.mat(Color("e0d9c5"), 0.17, 0.59)
	k.push(Vector3(0, 0, 0.019)).label("H-07", 0.135).pop()
	k.pop()

	# Umgeklappter Rest einer Befestigungslasche.
	k.mat(Color("7f8b8b"), 0.66, 0.51)
	k.push(Vector3(1.16, -0.41, _haut_z(1.16) - 0.08), Vector3(-17, -34, 12))
	k.frame(MeshKit.round_rect(0.23, 0.39, 0.045, 3),
		MeshKit.round_rect(0.105, 0.22, 0.031, 3), 0.052)
	k.pop()


# -------------------------------------------------------------------------------
# 2. Gebrochener Doppel-T-Traeger mit Anschlussplatte und gerissener Leitung
# -------------------------------------------------------------------------------

static func _truemmer_2(k: MeshKit) -> void:
	var stahl := Color("65747a")
	var bruch := Color("899298")
	var steg := PackedVector2Array([
		Vector2(-1.89, -0.265), Vector2(1.48, -0.265),
		Vector2(1.72, -0.215), Vector2(1.37, -0.14),
		Vector2(1.61, -0.07), Vector2(1.30, 0.012),
		Vector2(1.85, 0.10), Vector2(1.53, 0.16),
		Vector2(1.67, 0.247), Vector2(1.25, 0.265),
		Vector2(-1.89, 0.265)
	])
	k.mat(stahl, 0.79, 0.49).extrude(steg, 0.066, 0.009, 23.0)

	# Untergurt und nach oben ausgerissener Obergurt.
	k.mat(Color("55636b"), 0.78, 0.48)
	k.box(Vector3(3.39, 0.082, 0.40), 0.013, Vector3(-0.20, -0.287, 0))
	k.box(Vector3(3.11, 0.082, 0.40), 0.013, Vector3(-0.34, 0.287, 0))
	k.mat(bruch, 0.81, 0.43)
	k.push(Vector3(1.20, 0.287, 0), Vector3(0, 0, 16))
	k.extrude(PackedVector2Array([
		Vector2(-0.04, -0.041), Vector2(0.40, -0.041),
		Vector2(0.69, -0.014), Vector2(0.53, 0.035),
		Vector2(0.27, 0.047), Vector2(-0.04, 0.041)
	]), 0.385, 0.007)
	k.pop()
	k.push(Vector3(1.47, -0.289, 0), Vector3(0, 0, -12))
	k.extrude(PackedVector2Array([
		Vector2(-0.042, -0.04), Vector2(0.29, -0.04),
		Vector2(0.48, 0.018), Vector2(0.21, 0.04),
		Vector2(-0.042, 0.04)
	]), 0.37, 0.006)
	k.pop()

	# Quersteifen sind beidseitig in das offene Profil eingesetzt.
	for x: float in [-1.58, -0.67, 0.31, 1.07]:
		for s: float in [-1.0, 1.0]:
			k.mat(Color("49595e"), 0.73, 0.53)
			k.box(Vector3(0.048, 0.50, 0.16), 0.006, Vector3(x, 0, s * 0.108))

	# Schwere, noch verschraubte Stirnplatte.
	k.mat(Color("78868a"), 0.76, 0.46)
	k.push(Vector3(-1.918, 0, 0), Vector3(0, 90, 0))
	k.extrude(MeshKit.round_rect(0.63, 0.86, 0.055, 3), 0.092, 0.012)
	k.pop()
	k.mat(Color("343f45"), 0.84, 0.43)
	for y: float in [-0.347, 0.347]:
		for z: float in [-0.237, 0.237]:
			k.bolt(Vector3(-1.964, y, z), Vector3.LEFT, 0.042)

	# Gelbe Lastkennzeichnung mit schwarzem Feld.
	k.mat(Color("d09a32"), 0.31, 0.55)
	k.box(Vector3(0.69, 0.27, 0.019), 0.005, Vector3(-0.18, 0.016, 0.040))
	k.mat(Color("242e31"), 0.2, 0.67)
	k.push(Vector3(-0.18, 0.016, 0.055)).label("R-42", 0.14).pop()

	# Versorgungsleitung haengt an zwei verbliebenen Schellen.
	k.mat(Color("292f32"), 0.14, 0.74)
	var kabel := PackedVector3Array([
		Vector3(-1.56, -0.06, -0.118),
		Vector3(-1.03, -0.093, -0.15),
		Vector3(-0.67, -0.09, -0.13),
		Vector3(-0.10, -0.145, -0.19),
		Vector3(0.31, -0.10, -0.13),
		Vector3(0.78, -0.22, -0.26),
		Vector3(1.02, -0.46, -0.31),
		Vector3(1.31, -0.60, -0.22)
	])
	k.tube(MeshKit.smooth_points(kabel, 3), 0.032, 10)
	k.mat(Color("b27740"), 0.85, 0.42)
	for i: int in 3:
		var off := Vector3(0, float(i - 1) * 0.014, float(i % 2) * 0.011)
		k.tube(PackedVector3Array([
			kabel[7] + off,
			kabel[7] + off + Vector3(0.055, -0.012 * i, 0.026),
			kabel[7] + off + Vector3(0.105 + 0.024 * i, -0.025 * i, 0.018 * i)
		]), 0.006, 6)


# -------------------------------------------------------------------------------
# 3. Rohrsatz mit offenen Bohrungen, Flanschen und geborstenen Enden
# -------------------------------------------------------------------------------

# Hohles gebogenes Rohr. Beide Mantelflaechen und beide Schnittkanten
# werden separat aufgebaut, damit die Innenwand sichtbar dunkel bleibt.
static func _rohr(k: MeshKit, pfad: PackedVector3Array, radius: float,
		wand: float, lack: Color, seed_wert: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_wert
	var p := PackedVector3Array()
	var idx := PackedInt32Array()
	var farben := PackedColorArray()
	var seiten := 18
	var achse := (pfad[1] - pfad[0]).normalized()
	var rechts := MeshKit.basis_y(achse).x
	var ausriss := PackedFloat32Array()
	for j: int in seiten:
		var wert := rng.randf_range(-0.017, 0.021)
		if j == 3 or j == 11:
			wert += radius * 0.52
		ausriss.push_back(wert)

	for i: int in pfad.size():
		var tangent := (pfad[mini(i + 1, pfad.size() - 1)] - pfad[maxi(i - 1, 0)]).normalized()
		rechts = (rechts - tangent * rechts.dot(tangent)).normalized()
		var quer := tangent.cross(rechts).normalized()
		for j: int in seiten:
			var a := TAU * float(j) / float(seiten)
			var radial := rechts * cos(a) + quer * sin(a)
			var mitte := pfad[i]
			var r := radius
			if i == pfad.size() - 1:
				mitte += tangent * ausriss[j]
				r *= 1.0 + 0.049 * sin(3.0 * a + 0.4) + 0.035 * cos(2.0 * a)
			p.push_back(mitte + radial * r)
			p.push_back(mitte + radial * (r - wand))
			farben.push_back(lack)
			farben.push_back(Color("303a3c"))

	for i: int in pfad.size() - 1:
		for j: int in seiten:
			var a := (i * seiten + j) * 2
			var b := (i * seiten + (j + 1) % seiten) * 2
			var c := b + seiten * 2
			var d := a + seiten * 2
			_feld(idx, a, b, c, d)
			_feld(idx, a + 1, d + 1, c + 1, b + 1)

	for j: int in seiten:
		var a := j * 2
		var b := ((j + 1) % seiten) * 2
		var off := (pfad.size() - 1) * seiten * 2
		_feld(idx, a, a + 1, b + 1, b)
		_feld(idx, a + off, b + off, b + off + 1, a + off + 1)

	k.mat(lack, 0.68, 0.48).raw(p, idx, 35.0, farben)


static func _truemmer_3(k: MeshKit) -> void:
	var positionen: Array[Vector2] = [
		Vector2(-0.195, -0.125), Vector2(0.158, -0.125),
		Vector2(-0.176, 0.181), Vector2(0.145, 0.163)
	]
	var radien := PackedFloat32Array([0.153, 0.125, 0.106, 0.092])
	var laengen := PackedFloat32Array([1.51, 1.19, 1.67, 1.36])
	var lacke: Array[Color] = [
		Color("899c9c"), Color("b56b38"), Color("6e8087"), Color("447c83")
	]
	var biegung: Array[Vector2] = [
		Vector2(-0.17, -0.18), Vector2(0.16, -0.035),
		Vector2(-0.32, 0.22), Vector2(0.23, 0.26)
	]

	for i: int in positionen.size():
		var yz := positionen[i]
		var r := radien[i]
		var ende := laengen[i]
		var b := biegung[i]
		var pfad := PackedVector3Array([
			Vector3(-1.43, yz.x, yz.y),
			Vector3(-1.29, yz.x, yz.y),
			Vector3(-0.76, yz.x, yz.y),
			Vector3(0.02, yz.x, yz.y),
			Vector3(0.51, yz.x, yz.y),
			Vector3(0.73, yz.x + b.x * 0.08, yz.y + b.y * 0.06),
			Vector3(lerpf(0.73, ende, 0.48), yz.x + b.x * 0.39, yz.y + b.y * 0.43),
			Vector3(ende - 0.085, yz.x + b.x * 0.88, yz.y + b.y * 0.91),
			Vector3(ende, yz.x + b.x, yz.y + b.y)
		])
		_rohr(k, pfad, r, 0.014, lacke[i], 7501 + i * 127)

		k.mat(Color("87928f"), 0.79, 0.42)
		_hohlring(k, Vector3(-1.38, yz.x, yz.y), Vector3.RIGHT,
			r + 0.032, r - 0.013, 0.105, 18)
		k.mat(Color("343e42"), 0.54, 0.57)
		_hohlring(k, Vector3(-1.23, yz.x, yz.y), Vector3.RIGHT,
			r + 0.012, r - 0.004, 0.047, 18)
		k.mat(Color("d7b251") if i % 2 == 0 else Color("dde0cd"), 0.23, 0.57)
		_hohlring(k, Vector3(0.28, yz.x, yz.y), Vector3.RIGHT,
			r + 0.008, r - 0.004, 0.065, 18)

	# Rechteckige, isolierte Sammelschellen mit vorstehenden Stehbolzen.
	for x: float in [-0.83, 0.41]:
		k.mat(Color("4a595f"), 0.71, 0.51)
		k.push(Vector3(x, -0.019, 0.006), Vector3(0, 90, 0))
		k.frame(MeshKit.round_rect(0.735, 0.816, 0.115, 4),
			MeshKit.round_rect(0.591, 0.678, 0.085, 4), 0.112)
		k.pop()
		for i: int in positionen.size():
			var yz: Vector2 = positionen[i]
			var seite: float = signf(yz.y)
			var innen: float = yz.y + seite * (radien[i] - 0.008)
			var aussen: float = 0.006 + seite * 0.3035
			k.box(Vector3(0.084, 0.058, absf(aussen - innen)), 0.003, Vector3(x, yz.x, (innen + aussen) * 0.5))
		k.mat(Color("8a999b"), 0.8, 0.4)
		for z: float in [-0.257, 0.257]:
			k.bolt(Vector3(x, 0.382, z), Vector3.UP, 0.031)

	# Rest eines abgerissenen Haltewinkels zwischen den Schellen.
	k.mat(Color("53656b"), 0.73, 0.53)
	k.box(Vector3(1.36, 0.065, 0.19), 0.009, Vector3(-0.21, -0.428, 0.015))
	k.push(Vector3(-0.36, -0.50, 0.015), Vector3(0, 0, -9))
	k.frame(MeshKit.round_rect(0.38, 0.23, 0.035, 3),
		MeshKit.round_rect(0.23, 0.096, 0.022, 3), 0.087)
	k.pop()


# -------------------------------------------------------------------------------
# 4. Halbes Solarpaneel mit ausgebrochenen Zellreihen und offenem Kabelbaum
# -------------------------------------------------------------------------------

static func _solar_zelle(k: MeshKit, x: float, y: float,
		ton: Color, defekt: bool) -> void:
	k.push(Vector3(x, y, 0.038))
	var w := 0.367
	var h := 0.307
	var c := 0.028
	var umriss := PackedVector2Array([
		Vector2(-w * 0.5 + c, -h * 0.5),
		Vector2(w * 0.5 - c, -h * 0.5),
		Vector2(w * 0.5, -h * 0.5 + c),
		Vector2(w * 0.5, h * 0.5 - c),
		Vector2(w * 0.5 - c, h * 0.5),
		Vector2(-w * 0.5 + c, h * 0.5),
		Vector2(-w * 0.5, h * 0.5 - c),
		Vector2(-w * 0.5, -h * 0.5 + c)
	])
	if defekt:
		umriss = PackedVector2Array([
			Vector2(-0.155, -0.153), Vector2(0.117, -0.153),
			Vector2(0.166, -0.119), Vector2(0.079, -0.063),
			Vector2(0.109, -0.028), Vector2(0.012, 0.017),
			Vector2(0.046, 0.053), Vector2(-0.054, 0.103),
			Vector2(-0.078, 0.153), Vector2(-0.155, 0.153),
			Vector2(-0.183, 0.125), Vector2(-0.183, -0.125)
		])
	k.mat(ton, 0.42, 0.25).extrude(umriss, 0.017, 0.002)
	k.mat(Color("9aafba"), 0.69, 0.37)
	if defekt:
		k.box(Vector3(0.009, 0.269, 0.007), 0.0, Vector3(-0.119, 0, 0.012))
	else:
		for u: float in [-0.092, 0.092]:
			k.box(Vector3(0.008, 0.283, 0.007), 0.0, Vector3(u, 0, 0.012))
		k.mat(Color("405f83"), 0.44, 0.34)
		for v: float in [-0.092, 0.0, 0.092]:
			k.box(Vector3(0.336, 0.0045, 0.005), 0.0, Vector3(0, v, 0.009))
	k.pop()


static func _truemmer_4(k: MeshKit) -> void:
	var grund := PackedVector2Array([
		Vector2(-1.67, -1.02), Vector2(1.16, -1.02),
		Vector2(1.29, -0.91), Vector2(1.17, -0.76),
		Vector2(1.42, -0.64), Vector2(1.28, -0.49),
		Vector2(1.65, -0.31), Vector2(1.51, -0.21),
		Vector2(1.64, -0.065), Vector2(1.32, 0.026),
		Vector2(1.44, 0.16), Vector2(1.16, 0.25),
		Vector2(1.24, 0.46), Vector2(0.92, 0.58),
		Vector2(1.04, 0.77), Vector2(0.82, 0.84),
		Vector2(0.90, 1.02), Vector2(-1.67, 1.02)
	])
	k.mat(Color("303c45"), 0.52, 0.58).extrude(grund, 0.053, 0.006)

	var palette: Array[Color] = [
		Color("233d62"), Color("29486d"), Color("203957"),
		Color("304d74"), Color("263f64"), Color("283c5c")
	]
	var spalten := PackedInt32Array([7, 7, 8, 7, 6, 6])
	for zeile: int in 6:
		for spalte: int in spalten[zeile]:
			if (zeile == 3 and spalte == 5) or (zeile == 1 and spalte == 3):
				continue
			var x := -1.428 + float(spalte) * 0.396
			var y := -0.825 + float(zeile) * 0.330
			var defekt := spalte == spalten[zeile] - 1 and zeile != 1
			var ton := palette[(spalte * 5 + zeile * 3 + spalte * zeile) % palette.size()]
			if zeile == 4 and spalte == 2:
				ton = Color("192839")
			_solar_zelle(k, x, y, ton, defekt)

	# Umlaufendes Aluminiumprofil mit abgerissenen Laengsholmen.
	k.mat(Color("9ca9ad"), 0.82, 0.39)
	k.box(Vector3(0.102, 2.16, 0.138), 0.012, Vector3(-1.70, 0, 0))
	k.box(Vector3(2.59, 0.091, 0.118), 0.01, Vector3(-0.414, 1.034, 0))
	k.box(Vector3(2.91, 0.091, 0.118), 0.01, Vector3(-0.254, -1.034, 0))
	k.push(Vector3(1.19, -1.034, 0), Vector3(0, -17, -13))
	k.box(Vector3(0.39, 0.086, 0.104), 0.008, Vector3(0.166, 0, 0))
	k.pop()

	# Rueckseitige Versteifung und Anschlussdose.
	k.mat(Color("65747b"), 0.74, 0.49)
	for x: float in [-1.32, -0.13, 0.66]:
		k.box(Vector3(0.068, 1.96, 0.085), 0.008, Vector3(x, 0, -0.064))
	k.mat(Color("404d53"), 0.51, 0.57)
	k.box(Vector3(0.47, 0.34, 0.153), 0.028, Vector3(-1.13, -0.21, -0.145))
	k.mat(Color("ce8237"), 0.35, 0.53)
	k.box(Vector3(0.32, 0.125, 0.018), 0.005, Vector3(-1.13, -0.21, -0.228))
	k.mat(Color("292f32"), 0.12, 0.66)
	k.push(Vector3(-1.13, -0.21, -0.243), Vector3(0, 180, 0))
	k.label("PV-6", 0.068)
	k.pop()

	# Zweiteiliges, noch beweglich wirkendes Scharnier.
	for y: float in [-0.65, 0.65]:
		k.mat(Color("626f72"), 0.76, 0.45)
		k.box(Vector3(0.22, 0.28, 0.085), 0.012, Vector3(-1.795, y, -0.018))
		k.mat(Color("afbab8"), 0.83, 0.35)
		_hohlring(k, Vector3(-1.914, y, 0), Vector3.UP, 0.079, 0.036, 0.245, 16)

	# Zwei freigelegte Kupferleitungen an der Bruchseite.
	for s: float in [-1.0, 1.0]:
		var draht := PackedVector3Array([
			Vector3(0.69, -0.22 + s * 0.043, -0.081),
			Vector3(1.13, -0.22 + s * 0.043, -0.086),
			Vector3(1.50, -0.26 + s * 0.052, -0.094),
			Vector3(1.77, -0.32 + s * 0.103, -0.16),
			Vector3(1.91, -0.56 + s * 0.125, -0.11)
		])
		k.mat(Color("ac4b32") if s > 0.0 else Color("222c30"), 0.13, 0.68)
		k.tube(MeshKit.smooth_points(draht, 3), 0.019, 8)
		k.mat(Color("b77a43"), 0.86, 0.41)
		k.tube(PackedVector3Array([
			draht[4], draht[4] + Vector3(0.041, -0.075, 0.021)
		]), 0.009, 7)


# -------------------------------------------------------------------------------
# 5. Aufgerissene Tankschale mit Spannbaendern und Flanschstutzen
# -------------------------------------------------------------------------------

static func _tank_punkt(a: float, y: float, r: float) -> Vector3:
	return Vector3(sin(a) * r, y, cos(a) * r)


static func _tank_band(k: MeshKit, y: float, a0: float, a1: float,
		r: float, breite: float) -> void:
	var unten := PackedVector3Array()
	var oben := PackedVector3Array()
	var normen := PackedVector3Array()
	for i: int in 31:
		var a := lerpf(a0, a1, float(i) / 30.0)
		var n := Vector3(sin(a), 0, cos(a))
		unten.push_back(_tank_punkt(a, y - breite * 0.5, r))
		oben.push_back(_tank_punkt(a, y + breite * 0.5, r))
		normen.push_back(n)
	_schale(k, unten, oben, normen, 0.032, Color("8c999b"), Color("536164"), 32.0)


static func _truemmer_5(k: MeshKit) -> void:
	var r := 1.13
	var unten := PackedVector3Array()
	var oben := PackedVector3Array()
	var normen := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 88271
	var start := -1.67
	var ende := 1.46

	# Die Randfahnen sind unterschiedlich weit nach aussen aufgeboerdelt.
	for i: int in 43:
		var u := float(i) / 42.0
		var a := lerpf(start, ende, u)
		var n := Vector3(sin(a), 0, cos(a))
		var riss_oben := rng.randf_range(-0.13, 0.13)
		var riss_unten := rng.randf_range(-0.095, 0.095)
		if i % 7 == 2:
			riss_oben -= 0.22
		if i % 9 == 3:
			riss_unten += 0.19
		if i == 15 or i == 16:
			riss_oben -= 0.34
		var links := 1.0 - smoothstep(0.0, 0.18, u)
		var rechts := smoothstep(0.79, 1.0, u)
		var y0 := -1.32 + riss_unten + 0.23 * links + 0.11 * rechts
		var y1 := 1.39 + riss_oben - 0.19 * links - 0.38 * rechts
		var a0 := a - links * 0.12 + rechts * 0.08
		var a1 := a + links * 0.09 - rechts * 0.16
		var p0 := _tank_punkt(a0, y0, r + links * 0.13 + rechts * 0.08)
		var p1 := _tank_punkt(a1, y1, r + links * 0.21 + rechts * 0.28)
		if i > 35:
			p1 += n * (0.045 * sin(float(i) * 2.1))
		unten.push_back(p0)
		oben.push_back(p1)
		normen.push_back(n)
	_schale(k, unten, oben, normen, 0.052, Color("768b88"), Color("424e50"), 30.0)

	# Spannbaender enden vor den aufgerissenen Seiten.
	_tank_band(k, -0.76, -1.21, 1.03, r + 0.029, 0.135)
	_tank_band(k, 0.62, -1.18, 1.01, r + 0.029, 0.135)

	# Spannschloesser auf den Bandenden.
	for y: float in [-0.76, 0.62]:
		var a := -1.055
		var n := Vector3(sin(a), 0, cos(a))
		k.push(_tank_punkt(a, y, r + 0.06), Vector3(0, rad_to_deg(a), 0))
		k.mat(Color("48585a"), 0.73, 0.52)
		k.box(Vector3(0.225, 0.205, 0.095), 0.016)
		k.mat(Color("b2b9ae"), 0.81, 0.4)
		for x: float in [-0.069, 0.069]:
			k.bolt(Vector3(x, 0, 0.0475), Vector3.BACK, 0.025)
		k.pop()
		k.mat(Color("768384"), 0.76, 0.44)
		_steg(k, _tank_punkt(a, y, r + 0.07),
			_tank_punkt(a - 0.22, y - 0.025, r + 0.12) + n * 0.015,
			0.058, 0.053, 0.008)

	# Schweissring und abgebrochener Einfuellstutzen.
	var winkel := 0.31
	var normal := Vector3(sin(winkel), 0, cos(winkel))
	var basis := _tank_punkt(winkel, -0.035, r)
	k.mat(Color("536565"), 0.76, 0.5)
	_hohlring(k, basis + normal * 0.023, normal, 0.286, 0.142, 0.075, 24)
	k.mat(Color("8e9b98"), 0.79, 0.42)
	_hohlring(k, basis + normal * 0.154, normal, 0.169, 0.137, 0.245, 22)
	k.mat(Color("a2aaa4"), 0.82, 0.39)
	_hohlring(k, basis + normal * 0.283, normal, 0.251, 0.136, 0.072, 24)

	# Innenliegende dunkle Ventilplatte mit sichtbarer Sitzkante.
	k.mat(Color("263234"), 0.51, 0.64)
	k.push_dir(basis + normal * 0.072, normal)
	k.cyl(0.139, 0.028, 22, 0.004)
	k.pop()
	k.mat(Color("38484a"), 0.76, 0.46)
	var tangente := Vector3(cos(winkel), 0, -sin(winkel))
	for i: int in 8:
		if i == 2 or i == 5:
			continue
		var a := TAU * float(i) / 8.0
		var pos := basis + normal * 0.319
		pos += (tangente * cos(a) + Vector3.UP * sin(a)) * 0.207
		k.bolt(pos, normal, 0.023)

	# Kontrastfarbene Typentafel, tangential zur Tankwand.
	var schild_winkel := -0.37
	k.push(_tank_punkt(schild_winkel, 0.075, r + 0.016),
		Vector3(0, rad_to_deg(schild_winkel), 0))
	k.mat(Color("d4a43d"), 0.31, 0.52)
	k.box(Vector3(0.46, 0.27, 0.033), 0.015)
	k.mat(Color("293638"), 0.22, 0.62)
	k.push(Vector3(0, 0, 0.022)).label("N2-8", 0.105).pop()
	k.pop()

	# Losgerissene Bandzunge auf der offenen Seite der Schale.
	k.mat(Color("9aa7a4"), 0.75, 0.46)
	var zunge := PackedVector3Array([
		_tank_punkt(0.97, 0.62, r + 0.026),
		_tank_punkt(1.12, 0.62, r + 0.045),
		_tank_punkt(1.28, 0.57, r + 0.16),
		_tank_punkt(1.40, 0.43, r + 0.32)
	])
	for i: int in zunge.size() - 1:
		_steg(k, zunge[i], zunge[i + 1], 0.105, 0.028, 0.005)

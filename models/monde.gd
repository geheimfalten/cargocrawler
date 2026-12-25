extends RefCounted

# Alle Entfernungen in Metern. Die Richtungen bleiben bei der
# Verformung erhalten, damit die Bauplatzebenen exakt definiert sind.

const GRUBE := 0
const FROST := 1
const HOHL := 2
const UNTERTEILUNG := 6
const UEBERGANG := 3.5


class Kugelnetz:
	var richtungen := PackedVector3Array()
	var dreiecke := PackedInt32Array()


class Bauplatz:
	var n: Vector3
	var h: float
	var r: float
	var quer: Vector3
	var entlang: Vector3

	func _init(normal: Vector3, hoehe: float, radius: float) -> void:
		n = normal.normalized()
		h = hoehe
		r = radius
		var hilfe := Vector3.RIGHT if absf(n.x) < 0.85 else Vector3.BACK
		quer = n.cross(hilfe).normalized()
		entlang = quer.cross(n).normalized()


class Krater:
	var n: Vector3
	var r: float
	var tiefe: float
	var rand: float
	var grenze: float

	func _init(normal: Vector3, radius: float, tief: float, wall: float, mondradius: float) -> void:
		n = normal.normalized()
		r = radius
		tiefe = tief
		rand = wall
		grenze = cos(asin(minf(0.99, 1.65 * r / mondradius)))


class Gestein:
	var gross: FastNoiseLite
	var mittel: FastNoiseLite
	var fein: FastNoiseLite
	var farbe: FastNoiseLite
	var ader: FastNoiseLite
	var korn: FastNoiseLite
	var bruch: FastNoiseLite
	var scholle: FastNoiseLite

	func _init(s: int) -> void:
		gross = _rauschen(s + 11, 0.056, 2)
		mittel = _rauschen(s + 37, 0.165, 2)
		fein = _rauschen(s + 73, 0.62, 2)
		farbe = _rauschen(s + 107, 0.091, 3)
		ader = _rauschen(s + 163, 0.127, 2)
		korn = _rauschen(s + 211, 0.79, 2)
		bruch = _rauschen(s + 257, 0.29, 2)
		scholle = FastNoiseLite.new()
		scholle.seed = s + 307
		scholle.noise_type = FastNoiseLite.TYPE_CELLULAR
		scholle.frequency = 0.156
		scholle.fractal_type = FastNoiseLite.FRACTAL_NONE
		scholle.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
		scholle.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		scholle.cellular_jitter = 0.92

	static func _rauschen(s: int, frequenz: float, lagen: int) -> FastNoiseLite:
		var noise := FastNoiseLite.new()
		noise.seed = s
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency = frequenz
		noise.fractal_type = FastNoiseLite.FRACTAL_FBM
		noise.fractal_octaves = lagen
		noise.fractal_lacunarity = 2.03
		noise.fractal_gain = 0.46
		return noise


static func ids() -> PackedStringArray:
	return ["mo_grube", "mo_frost", "mo_hohl"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"mo_grube":
			_grube(k)
		"mo_frost":
			_frost(k)
		"mo_hohl":
			_hohl(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsames Ikosaedernetz
# ---------------------------------------------------------------------------

static func _kanten_id(a: int, b: int) -> int:
	return (mini(a, b) << 32) | maxi(a, b)


static func _mitte(a: int, b: int, punkte: PackedVector3Array, cache: Dictionary) -> int:
	var key := _kanten_id(a, b)
	if cache.has(key):
		return int(cache[key])
	var index := punkte.size()
	punkte.push_back((punkte[a] + punkte[b]).normalized())
	cache[key] = index
	return index


static func _ikosaeder() -> Kugelnetz:
	var netz := Kugelnetz.new()
	var phi := (1.0 + sqrt(5.0)) * 0.5
	var p := PackedVector3Array([
		Vector3(-1, phi, 0), Vector3(1, phi, 0),
		Vector3(-1, -phi, 0), Vector3(1, -phi, 0),
		Vector3(0, -1, phi), Vector3(0, 1, phi),
		Vector3(0, -1, -phi), Vector3(0, 1, -phi),
		Vector3(phi, 0, -1), Vector3(phi, 0, 1),
		Vector3(-phi, 0, -1), Vector3(-phi, 0, 1)
	])
	for i: int in p.size():
		p[i] = p[i].normalized()

	var idx := PackedInt32Array([
		0, 11, 5,  0, 5, 1,  0, 1, 7,  0, 7, 10,  0, 10, 11,
		1, 5, 9,  5, 11, 4,  11, 10, 2,  10, 7, 6,  7, 1, 8,
		3, 9, 4,  3, 4, 2,  3, 2, 6,  3, 6, 8,  3, 8, 9,
		4, 9, 5,  2, 4, 11,  6, 2, 10,  8, 6, 7,  9, 8, 1
	])

	# MeshKit.raw berechnet (c-a) kreuz (b-a).
	for t: int in range(0, idx.size(), 3):
		var a := p[idx[t]]
		var b := p[idx[t + 1]]
		var c := p[idx[t + 2]]
		if (c - a).cross(b - a).dot(a) < 0.0:
			var temp := idx[t + 1]
			idx[t + 1] = idx[t + 2]
			idx[t + 2] = temp

	for stufe: int in range(6):
		var cache: Dictionary = {}
		var neu := PackedInt32Array()
		neu.resize(idx.size() * 4)
		var j := 0
		for t: int in range(0, idx.size(), 3):
			var a := idx[t]
			var b := idx[t + 1]
			var c := idx[t + 2]
			var ab := _mitte(a, b, p, cache)
			var bc := _mitte(b, c, p, cache)
			var ca := _mitte(c, a, p, cache)
			neu[j] = a
			neu[j + 1] = ab
			neu[j + 2] = ca
			neu[j + 3] = ab
			neu[j + 4] = b
			neu[j + 5] = bc
			neu[j + 6] = ca
			neu[j + 7] = bc
			neu[j + 8] = c
			neu[j + 9] = ab
			neu[j + 10] = bc
			neu[j + 11] = ca
			j += 12
		idx = neu

	netz.richtungen = p
	netz.dreiecke = idx
	return netz


# ---------------------------------------------------------------------------
# Gelände, Einschläge und Bauplätze
# ---------------------------------------------------------------------------

static func _einheit(x: float) -> float:
	return clampf(x, 0.0, 1.0)


static func _band(x: float, mitte: float, kern: float, breite: float) -> float:
	return 1.0 - smoothstep(kern, breite, absf(x - mitte))


static func _gelaende(p: Vector3, g: Gestein) -> float:
	var a := clampf(g.gross.get_noise_3dv(p) * 1.48, -1.0, 1.0)
	var b := clampf(g.mittel.get_noise_3dv(p) * 1.36, -1.0, 1.0)
	var c := clampf(g.fein.get_noise_3dv(p) * 1.32, -1.0, 1.0)
	return 1.6 * a + 0.6 * b + 0.12 * c


static func _achsenabstand(d: Vector3, n: Vector3, radius: float) -> float:
	return d.cross(n).length() * radius


static func _platzabstand(d: Vector3, platz: Bauplatz) -> float:
	var q := d.dot(platz.n)
	if q <= 0.0:
		return 100000.0
	return _achsenabstand(d, platz.n, platz.h / q)


static func _bauplatz(d: Vector3, radius: float, platz: Bauplatz) -> float:
	var q := d.dot(platz.n)
	if q <= 0.0:
		return radius

	var ebene := platz.h / q
	var seitlich := d.cross(platz.n).length()
	var abstand := seitlich * ebene
	if abstand <= platz.r:
		return ebene

	# Auch abgesenktes Gelände darf nicht in den Bauzylinder hineinragen.
	var bodenabstand := seitlich * radius
	var s := minf(abstand, bodenabstand)
	if s >= platz.r + UEBERGANG:
		return radius
	if s <= platz.r:
		return ebene

	return lerpf(ebene, radius, smoothstep(platz.r, platz.r + UEBERGANG, s))


static func _platzfarbe(d: Vector3, platz: Bauplatz, col: Color, art: int, g: Gestein, innen: bool = false) -> Color:
	var q := d.dot(platz.n)
	if q <= 0.0:
		return col
	var p := d * (platz.h / q)
	var v := p - platz.n * platz.h
	var dist := v.length()
	if dist > platz.r + 1.5:
		return col

	var x := v.dot(platz.quer)
	var y := v.dot(platz.entlang)
	var staub := g.korn.get_noise_3dv(p)
	var fleck := g.farbe.get_noise_3dv(p)
	var basis := Color("958777")
	var dunkel := Color("51473c")
	var hell := Color("b8a78d")

	if art == FROST:
		basis = Color("bed4db")
		dunkel = Color("7198a4")
		hell = Color("e6f0ee")
	elif art == HOHL:
		basis = Color("726352") if innen else Color("625a50")
		dunkel = Color("40352e") if innen else Color("322f2d")
		hell = Color("aa8660") if innen else Color("90806a")

	var boden := basis.lerp(hell, _einheit(0.22 + 0.32 * fleck + 0.19 * staub))
	var streifen := 0.5 + 0.5 * sin(y * 4.7 + 0.6 * sin(x * 0.62))
	boden = boden.lerp(dunkel, 0.07 * streifen)

	# Zwei leicht gebogene Radspuren und eine zweite Einfahrt.
	var kurve := x - 0.42 * sin(y * 0.41) - 0.025 * y * y
	var spur := _band(absf(kurve), 0.87, 0.10, 0.39)
	var querfahrt := y + 0.31 * x - 1.3 + 0.22 * sin(x * 0.7)
	var zweite := _band(absf(querfahrt), 0.84, 0.08, 0.35)
	zweite *= smoothstep(-1.3, 2.0, x) * 0.72
	var profil := 0.83 + 0.17 * cos(y * 9.0 + x * 2.1)
	boden = boden.lerp(dunkel, maxf(spur * profil, zweite) * 0.46)
	var wulst := _band(absf(kurve), 1.27, 0.025, 0.23)
	boden = boden.lerp(hell, 0.19 * wulst)

	var gewicht := 1.0 - smoothstep(platz.r - 0.35, platz.r + 1.5, dist)
	return col.lerp(boden, gewicht)


static func _kraterfeld(anzahl: int, s: int, mondradius: float, plaetze: Array[Bauplatz], sperren: Array[Vector4]) -> Array[Krater]:
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	var result: Array[Krater] = []

	for versuch: int in range(1400):
		if result.size() >= anzahl:
			break
		var y := rng.randf_range(-1.0, 1.0)
		var az := rng.randf_range(0.0, TAU)
		var ring := sqrt(maxf(0.0, 1.0 - y * y))
		var n := Vector3(cos(az) * ring, y, sin(az) * ring)
		var r := 1.0 + 4.0 * pow(rng.randf(), 1.65)
		if result.size() < 3:
			r = rng.randf_range(3.6, 5.0)
		var frei := true

		for platz: Bauplatz in plaetze:
			var winkel := atan2(platz.r + 2.2, platz.h) + asin(1.3 * r / mondradius)
			if n.dot(platz.n) > cos(winkel):
				frei = false
				break
		if not frei:
			continue

		for gebiet: Vector4 in sperren:
			var achse := Vector3(gebiet.x, gebiet.y, gebiet.z)
			if n.dot(achse) > cos(gebiet.w + asin(1.35 * r / mondradius)):
				frei = false
				break
		if not frei:
			continue

		for alt: Krater in result:
			if n.dot(alt.n) > cos(1.13 * (r + alt.r) / mondradius):
				frei = false
				break
		if not frei:
			continue

		var tiefe := r * rng.randf_range(0.25, 0.46)
		var wall := r * rng.randf_range(0.075, 0.145)
		result.push_back(Krater.new(n, r, tiefe, wall, mondradius))

	return result


# x = Höhenänderung, y = dunkles Auswurfmaterial, z = heller Kraterrand.
static func _einschlaege(d: Vector3, mondradius: float, feld: Array[Krater], unruhe: float) -> Vector3:
	var h := 0.0
	var schatten := 0.0
	var wall := 0.0
	for krater: Krater in feld:
		var q := d.dot(krater.n)
		if q < krater.grenze:
			continue
		var dist := sqrt(maxf(0.0, 1.0 - q * q)) * mondradius
		var t := dist / krater.r * (1.0 + unruhe * 0.065)
		var mulde := 1.0 - smoothstep(0.17, 1.0, t)
		var rand := _band(t, 1.0, 0.025, 0.29)
		var auswurf := _band(t, 1.19, 0.02, 0.40)
		h += -krater.tiefe * mulde + krater.rand * (rand + 0.19 * auswurf)
		schatten = maxf(schatten, mulde)
		wall = maxf(wall, rand)
	return Vector3(h, schatten, wall)


static func _felsfarbe(p: Vector3, g: Gestein, innen: bool, grube: bool) -> Color:
	var a := g.farbe.get_noise_3dv(p)
	var b := g.korn.get_noise_3dv(p)
	var c := g.bruch.get_noise_3dv(p)
	var ader := g.ader.get_noise_3dv(p + Vector3(0.0, 1.7 * c, 0.8 * a))
	var mineral := _band(ader, 0.045, 0.014, 0.105)
	var kern := _band(ader, 0.045, 0.004, 0.043)
	var anteil := _einheit(0.49 + 0.64 * a + 0.24 * b + 0.17 * c)
	var tief := Color("252428")
	var hoch := Color("62594e")
	var erde := Color("97612e")
	var erz := Color("d7a353")

	if grube:
		tief = Color("514841")
		hoch = Color("9b8e7c")
		erde = Color("8d452b")
		erz = Color("c07040")
	elif innen:
		tief = Color("594134")
		hoch = Color("ae8862")
		erde = Color("b87935")
		erz = Color("efbe6b")

	var col := tief.lerp(hoch, anteil)
	var maske := _einheit(0.69 + 0.58 * c + 0.19 * a)
	col = col.lerp(erde, mineral * maske * 0.82)
	col = col.lerp(erz, kern * maske * 0.78)
	var bruchlinie := _band(c + 0.18 * a, -0.15, 0.005, 0.050)
	return col.lerp(tief, bruchlinie * 0.30)


# ---------------------------------------------------------------------------
# Tagebau
# ---------------------------------------------------------------------------

# Abstand zum begrenzten Großkreisbogen, dazu Längskoordinate in Metern.
static func _bogen(d: Vector3, start: Vector3, ende: Vector3, radius: float) -> Vector2:
	var n := start.cross(ende).normalized()
	var tangente := n.cross(start)
	var laenge := acos(clampf(start.dot(ende), -1.0, 1.0))
	var winkel := atan2(d.dot(tangente), d.dot(start))
	if winkel < 0.0 or winkel > laenge:
		var da := acos(clampf(d.dot(start), -1.0, 1.0))
		var db := acos(clampf(d.dot(ende), -1.0, 1.0))
		if da < db:
			return Vector2(da * radius, 0.0)
		return Vector2(db * radius, laenge * radius)
	return Vector2(absf(asin(clampf(d.dot(n), -1.0, 1.0))) * radius, winkel * radius)


static func _strasse(d: Vector3, a: Vector3, b: Vector3, rand: Vector3) -> Vector2:
	var ab := _bogen(d, a, b, 26.0)
	var ac := _bogen(d, a, rand, 26.0)
	if ac.x < ab.x:
		return ac
	return ab


static func _strassenfarbe(col: Color, weg: Vector2, kleinkorn: float) -> Color:
	var breite := 1.0 - smoothstep(1.35, 2.15, weg.x)
	var spur := _band(weg.x, 0.87, 0.10, 0.39)
	var rand := _band(weg.x, 1.47, 0.035, 0.27)
	var profil := 0.86 + 0.14 * cos(weg.y * 8.3)
	var farbe := Color("9c8970").lerp(Color("b7a38a"), _einheit(0.35 + kleinkorn * 0.44))
	farbe = farbe.lerp(Color("584838"), spur * profil * 0.65)
	farbe = farbe.lerp(Color("c3ab85"), rand * 0.40)
	return col.lerp(farbe, breite * 0.94)


# Das Profil wird über den Winkel parametrisiert. Die Bankettflächen
# liegen auf parallelen Ebenen, die steilen Böschungen verbinden sie.
static func _tagebau(d: Vector3, radius: float, n: Vector3, unruhe: float) -> float:
	var q := d.dot(n)
	if q < 0.84:
		return radius

	var winkel := acos(clampf(q, -1.0, 1.0))
	var lippe := asin(9.5 / 26.0)
	var a0 := atan2(4.5, 20.8)
	var a1 := atan2(5.32, 21.85)
	var a2 := atan2(6.14, 21.85)
	var a3 := atan2(6.97, 22.95)
	var a4 := atan2(7.84, 22.95)
	var a5 := atan2(8.65, 24.0)

	var versatz := 0.0048 * unruhe * smoothstep(a0, a1, winkel)
	versatz *= 1.0 - smoothstep(a5, lippe, winkel)
	var w := winkel + versatz
	var hoehe := 20.8
	hoehe += 1.05 * smoothstep(a0, a1, w)
	hoehe += 1.10 * smoothstep(a2, a3, w)
	hoehe += 1.05 * smoothstep(a4, a5, w)

	var bank := hoehe / q
	var rand := _band(winkel, lippe, 0.005, 0.041)
	var aussen := 1.0 - smoothstep(lippe, lippe + 0.105, winkel)
	var fels := lerpf(radius, bank, aussen)
	return fels + rand * (0.57 + 0.13 * unruhe)


static func _tagebaufarbe(d: Vector3, n: Vector3, col: Color, g: Gestein) -> Color:
	var q := d.dot(n)
	if q < 0.85:
		return col
	var w := acos(clampf(q, -1.0, 1.0))
	var lippe := asin(9.5 / 26.0)
	var stein := g.korn.get_noise_3dv(d * 26.0)
	var schicht := g.farbe.get_noise_3dv(d * 26.0)
	var bank := Color("a58b6d").lerp(Color("75604e"), _einheit(0.42 + 0.45 * stein))
	var wand := Color("594438").lerp(Color("a65b37"), _einheit(0.54 + 0.49 * schicht + 0.23 * stein))

	var stufe1 := _band(w, 0.225, 0.009, 0.023)
	var stufe2 := _band(w, 0.284, 0.008, 0.021)
	var stufe3 := _band(w, 0.337, 0.007, 0.020)
	var stufe := maxf(stufe1, maxf(stufe2, stufe3))
	var profil := bank.lerp(wand, stufe * 0.94)
	var rand := _band(w, lippe, 0.004, 0.033)
	profil = profil.lerp(Color("c39b6c"), rand * 0.63)
	var gewicht := 1.0 - smoothstep(lippe + 0.008, lippe + 0.087, w)
	return col.lerp(profil, gewicht)


static func _grube(k: MeshKit) -> void:
	var netz := _ikosaeder()
	var g := Gestein.new(18473)
	var a := Bauplatz.new(Vector3.UP, 25.4, 10.5)
	var b := Bauplatz.new(Vector3(0.94, 0.34, 0.0), 25.2, 7.5)
	var c := Bauplatz.new(Vector3(-0.62, 0.30, 0.72), 20.8, 4.5)
	var plaetze: Array[Bauplatz] = [a, b, c]
	var sperren: Array[Vector4] = [
		Vector4(c.n.x, c.n.y, c.n.z, asin(9.5 / 26.0) + 0.065)
	]
	var feld := _kraterfeld(21, 820193, 26.0, plaetze, sperren)
	var zum_platz := (a.n - c.n * a.n.dot(c.n)).normalized()
	var randwinkel := asin(9.5 / 26.0)
	var rand := (c.n * cos(randwinkel) + zum_platz * sin(randwinkel)).normalized()

	var points := PackedVector3Array()
	var colors := PackedColorArray()
	points.resize(netz.richtungen.size())
	colors.resize(netz.richtungen.size())

	for i: int in netz.richtungen.size():
		var d := netz.richtungen[i]
		var p := d * 26.0
		var unruhe := g.bruch.get_noise_3dv(p)
		var korn := g.korn.get_noise_3dv(p)
		var einschlag := _einschlaege(d, 26.0, feld, unruhe)
		var radius := 26.0 + _gelaende(p, g) + einschlag.x
		var col := _felsfarbe(p, g, false, true)
		col = col.lerp(Color("453c35"), einschlag.y * 0.44)
		col = col.lerp(Color("b9a38a"), einschlag.z * 0.39)

		var weg := _strasse(d, a.n, b.n, rand)
		var strassengewicht := 1.0 - smoothstep(1.43, 3.05, weg.x)
		var strassenhoehe := 26.05 + 0.15 * g.gross.get_noise_3dv(p)
		radius = lerpf(radius, strassenhoehe, strassengewicht)
		col = _strassenfarbe(col, weg, korn)

		radius = _tagebau(d, radius, c.n, unruhe)
		col = _tagebaufarbe(d, c.n, col, g)

		# Der Terrassenanstieg ist der Übergang des Grubenbodens.
		# Innerhalb des Bauzylinders wird die Ebene nochmals exakt gesetzt.
		var qc := d.dot(c.n)
		if qc > 0.0:
			var dc := _platzabstand(d, c)
			if dc <= c.r or _achsenabstand(d, c.n, radius) <= c.r:
				radius = c.h / qc
		radius = _bauplatz(d, radius, a)
		radius = _bauplatz(d, radius, b)

		for platz: Bauplatz in plaetze:
			col = _platzfarbe(d, platz, col, GRUBE, g)

		points[i] = d * radius
		colors[i] = col

	k.mat(Color("887665"), 0.045, 0.91)
	k.raw(points, netz.dreiecke, 45.0, colors)


# ---------------------------------------------------------------------------
# Eismond
# ---------------------------------------------------------------------------

# x = Tiefe, y = Wandanteil, z = heller Bruchrand, w = Spaltenboden.
static func _spalte(d: Vector3, mitte: Vector3, normal: Vector3) -> Vector4:
	var entlang := atan2(d.x, d.dot(mitte))
	var t := absf(entlang) / deg_to_rad(62.0)
	if t >= 1.0:
		return Vector4.ZERO

	var quer := absf(asin(clampf(d.dot(normal), -1.0, 1.0))) * 26.0
	var auslauf := sqrt(maxf(0.0, 1.0 - t * t)) * (1.0 - pow(t, 5.0))
	var halb := 2.5 * auslauf
	if quer > halb + 1.15:
		return Vector4.ZERO

	var u := quer / maxf(0.001, halb)
	var tiefenfaktor := 1.0 - pow(t, 3.5)
	var innen := 1.0 - smoothstep(0.40, 1.0, u)
	var grund := 1.0 - smoothstep(0.23, 0.65, u)
	var wand := _band(u, 0.72, 0.08, 0.38)
	var rand := _band(quer, halb + 0.12, 0.045, 0.68) * auslauf
	var tiefe := 7.0 * tiefenfaktor * innen
	return Vector4(tiefe, wand * tiefenfaktor, rand, grund * tiefenfaktor)


static func _frost(k: MeshKit) -> void:
	var netz := _ikosaeder()
	var g := Gestein.new(590581)
	var a := Bauplatz.new(Vector3.UP, 25.4, 9.5)
	var b := Bauplatz.new(Vector3(0.0, 0.1, 1.0), 25.4, 8.5)
	var c := Bauplatz.new(Vector3(0.2, -0.6, -0.77), 25.2, 7.0)
	var plaetze: Array[Bauplatz] = [a, b, c]

	var mitte := Vector3(0.0, 0.74, 0.67).normalized()
	var spaltennormal := Vector3.RIGHT.cross(mitte).normalized()
	var sperren: Array[Vector4] = []
	for j: int in range(-3, 4):
		var winkel := deg_to_rad(62.0) * float(j) / 3.0
		var achse := mitte * cos(winkel) + Vector3.RIGHT * sin(winkel)
		sperren.push_back(Vector4(achse.x, achse.y, achse.z, 0.22))
	var feld := _kraterfeld(5, 155317, 26.0, plaetze, sperren)

	var points := PackedVector3Array()
	var colors := PackedColorArray()
	points.resize(netz.richtungen.size())
	colors.resize(netz.richtungen.size())

	for i: int in netz.richtungen.size():
		var d := netz.richtungen[i]
		var p := d * 26.0
		var gross := clampf(g.gross.get_noise_3dv(p) * 1.42, -1.0, 1.0)
		var mittel := g.mittel.get_noise_3dv(p)
		var fein := g.fein.get_noise_3dv(p)
		var fleck := g.farbe.get_noise_3dv(p)
		var korn := g.korn.get_noise_3dv(p)
		var bruch := g.bruch.get_noise_3dv(p)
		var ader := g.ader.get_noise_3dv(p)
		var zelle := maxf(0.0, g.scholle.get_noise_3dv(p) + 1.0)
		var fuge := 1.0 - smoothstep(0.018, 0.145, zelle)
		var grat := _band(zelle, 0.155, 0.016, 0.136)
		var riss := _band(ader + 0.095 * bruch, 0.0, 0.006, 0.065)
		var schicht := floorf(gross * 5.0 + 0.5) / 5.0
		var platte := lerpf(gross, schicht, 0.67)
		var kante := 1.0 - 2.0 * absf(mittel)
		var einschlag := _einschlaege(d, 26.0, feld, bruch)

		var radius := 26.0 + 1.6 * platte
		radius += 0.6 * clampf(0.73 * kante + 0.47 * grat - 0.38 * fuge, -1.0, 1.0)
		radius += 0.12 * clampf(1.3 * fein, -1.0, 1.0)
		radius -= 0.27 * fuge + 0.11 * riss
		radius += einschlag.x * 0.78

		var schnee := _einheit(0.60 + 0.57 * fleck + 0.23 * korn + 0.16 * gross)
		var col := Color("8fbdce").lerp(Color("f3f7f5"), schnee)
		var staub := smoothstep(0.25, 0.63, bruch + 0.21 * fleck)
		col = col.lerp(Color("929fa5"), staub * 0.49)
		col = col.lerp(Color("4a9cae"), fuge * 0.74)
		col = col.lerp(Color("146c7b"), riss * 0.69)
		col = col.lerp(Color("f5fcfc"), grat * 0.53)
		col = col.lerp(Color("7295a3"), einschlag.y * 0.55)
		col = col.lerp(Color("f8fcfb"), einschlag.z * 0.80)

		var sp := _spalte(d, mitte, spaltennormal)
		if sp.x > 0.0 or sp.z > 0.0:
			var glattung := _einheit(sp.x / 7.0)
			radius = lerpf(radius, 26.0, glattung)
			radius -= sp.x
			radius += sp.z * (0.38 + 0.10 * bruch)
			col = col.lerp(Color("c6f1f1"), sp.z * 0.86)
			col = col.lerp(Color("228998"), sp.y * 0.92)
			col = col.lerp(Color("075361"), glattung * 0.93)
			var grundfarbe := Color("062f3b").lerp(Color("096071"), _einheit(0.42 + 0.46 * korn))
			col = col.lerp(grundfarbe, sp.w)

		for platz: Bauplatz in plaetze:
			radius = _bauplatz(d, radius, platz)
			col = _platzfarbe(d, platz, col, FROST, g)

		points[i] = d * radius
		colors[i] = col

	k.mat(Color("d4e5e9"), 0.025, 0.39)
	k.raw(points, netz.dreiecke, 45.0, colors)


# ---------------------------------------------------------------------------
# Hohle Schale
# ---------------------------------------------------------------------------

# Das Lochprofil hängt nur vom Winkel um die jeweilige Lochachse ab.
# Dadurch bleibt jeder gezackte Rand eine zusammenhängende Kontur.
static func _lochabstand(d: Vector3, n: Vector3, winkel: float, g: Gestein) -> float:
	var q := d.dot(n)
	if q < cos(winkel + 0.16):
		return 10.0
	var tangente := d - n * q
	var laenge := tangente.length()
	if laenge < 0.00001:
		return -winkel
	tangente /= laenge
	var probe := (n * cos(winkel) + tangente * sin(winkel)) * 28.0
	var grob := g.mittel.get_noise_3dv(probe)
	var fein := g.fein.get_noise_3dv(probe)
	var bruch := g.bruch.get_noise_3dv(probe)
	var zacken := 0.031 * grob + 0.014 * fein + 0.019 * bruch
	return acos(clampf(q, -1.0, 1.0)) - winkel - zacken


static func _lochfeld(d: Vector3, loecher: Array[Vector4], g: Gestein) -> float:
	var dist := 10.0
	for loch: Vector4 in loecher:
		var n := Vector3(loch.x, loch.y, loch.z)
		dist = minf(dist, _lochabstand(d, n, loch.w, g))
	return dist


# Nur Randkanten bleiben im Dictionary. Die Orientierung entspricht
# der äußeren Fläche und wird beim Anschluss der Wand umgekehrt.
static func _randkante(kanten: Dictionary, a: int, b: int) -> void:
	var key := _kanten_id(a, b)
	if kanten.has(key):
		kanten.erase(key)
	else:
		kanten[key] = Vector2i(a, b)


static func _wandreihe(index: int, anzahl: int, points: PackedVector3Array, colors: PackedColorArray, reihen: Dictionary, g: Gestein, loecher: Array[Vector4]) -> PackedInt32Array:
	if reihen.has(index):
		var vorhanden: PackedInt32Array = reihen[index]
		return vorhanden

	var reihe := PackedInt32Array()
	reihe.resize(8)
	reihe[0] = index
	reihe[7] = index + anzahl
	var aussen := points[index]
	var innen := points[index + anzahl]
	var d := aussen.normalized()
	var achse := Vector3.RIGHT
	var beste := -2.0

	for loch: Vector4 in loecher:
		var n := Vector3(loch.x, loch.y, loch.z)
		var wert := d.dot(n) - cos(loch.w)
		if wert > beste:
			beste = wert
			achse = n

	var zum_loch := (achse - d * d.dot(achse)).normalized()
	var seitlich := d.cross(zum_loch).normalized()

	for j: int in range(1, 7):
		var t := float(j) / 7.0
		var p := aussen.lerp(innen, t)
		var gewicht := sin(PI * t)
		var grob := g.mittel.get_noise_3dv(p)
		var fein := g.fein.get_noise_3dv(p)
		var bruch := g.bruch.get_noise_3dv(p)
		var schicht := sin(t * TAU * 2.0 + grob * 1.2)
		var versatz := 0.26 * grob + 0.085 * fein + 0.105 * schicht
		p += zum_loch * gewicht * versatz
		p += seitlich * gewicht * 0.038 * bruch
		p += d * gewicht * 0.085 * fein

		var kalt := _felsfarbe(p, g, false, false)
		var warm := _felsfarbe(p, g, true, false)
		var col := kalt.lerp(warm, smoothstep(0.05, 0.94, t))
		var band := _band(t + 0.035 * grob, 0.43, 0.022, 0.115)
		col = col.lerp(Color("bc8747"), band * _einheit(0.52 + 0.42 * bruch))
		col = col.lerp(Color("382b26"), 0.14 * (1.0 - absf(schicht)))

		reihe[j] = points.size()
		points.push_back(p)
		colors.push_back(col)

	reihen[index] = reihe
	return reihe


static func _waende(kanten: Dictionary, anzahl: int, points: PackedVector3Array, indices: PackedInt32Array, colors: PackedColorArray, g: Gestein, loecher: Array[Vector4]) -> void:
	var reihen: Dictionary = {}
	for key: int in kanten:
		var kante: Vector2i = kanten[key]
		var a := _wandreihe(kante.x, anzahl, points, colors, reihen, g, loecher)
		var b := _wandreihe(kante.y, anzahl, points, colors, reihen, g, loecher)

		for j: int in range(7):
			var a0 := a[j]
			var b0 := b[j]
			var a1 := a[j + 1]
			var b1 := b[j + 1]
			# Die kürzere Diagonale vermeidet unnötig spitze Wanddreiecke.
			if points[b0].distance_squared_to(points[a1]) <= points[a0].distance_squared_to(points[b1]):
				indices.push_back(b0)
				indices.push_back(a0)
				indices.push_back(a1)
				indices.push_back(b0)
				indices.push_back(a1)
				indices.push_back(b1)
			else:
				indices.push_back(b0)
				indices.push_back(a0)
				indices.push_back(b1)
				indices.push_back(a0)
				indices.push_back(a1)
				indices.push_back(b1)


static func _hohl(k: MeshKit) -> void:
	var netz := _ikosaeder()
	var g := Gestein.new(770391)
	var innen_g := Gestein.new(770417)
	var f := Bauplatz.new(Vector3.DOWN, 17.2, 8.0)
	var g_platz := Bauplatz.new(Vector3.FORWARD, 17.4, 5.5)
	var h := Bauplatz.new(Vector3.UP, 27.4, 6.5)
	var innenplaetze: Array[Bauplatz] = [f, g_platz]
	var aussenplaetze: Array[Bauplatz] = [h]

	var n1 := Vector3.RIGHT
	var n2 := Vector3(-0.5, 0.2, 0.84).normalized()
	var n3 := Vector3(-0.55, 0.75, -0.35).normalized()
	var loecher: Array[Vector4] = [
		Vector4(n1.x, n1.y, n1.z, deg_to_rad(30.0)),
		Vector4(n2.x, n2.y, n2.z, deg_to_rad(13.0)),
		Vector4(n3.x, n3.y, n3.z, deg_to_rad(11.0))
	]
	var feld := _kraterfeld(13, 506139, 28.0, aussenplaetze, loecher)

	var anzahl := netz.richtungen.size()
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var abstaende := PackedFloat32Array()
	points.resize(anzahl * 2)
	colors.resize(anzahl * 2)
	abstaende.resize(anzahl)

	for i: int in anzahl:
		var d := netz.richtungen[i]
		var pa := d * 28.0
		var pi := d * 18.0
		var abstand := _lochfeld(d, loecher, g)
		abstaende[i] = abstand

		var bruch := g.bruch.get_noise_3dv(pa)
		var einschlag := _einschlaege(d, 28.0, feld, bruch)
		var ra := 28.0 + _gelaende(pa, g) + einschlag.x
		var ri := 18.0 + _gelaende(pi, innen_g) * 0.78
		var rand := 1.0 - smoothstep(0.0, 0.095, absf(abstand))
		var splitter := g.fein.get_noise_3dv(pa)
		ra += rand * (0.26 + 0.41 * bruch + 0.19 * splitter)
		ri -= rand * (0.18 + 0.26 * bruch)

		var ca := _felsfarbe(pa, g, false, false)
		var ci := _felsfarbe(pi, innen_g, true, false)
		ca = ca.lerp(Color("17191e"), einschlag.y * 0.52)
		ca = ca.lerp(Color("88725c"), einschlag.z * 0.43)
		ca = ca.lerp(Color("95724d"), rand * _einheit(0.33 + 0.35 * splitter))
		ci = ci.lerp(Color("d4a76f"), rand * _einheit(0.34 + 0.33 * bruch))

		ra = _bauplatz(d, ra, h)
		ca = _platzfarbe(d, h, ca, HOHL, g)
		for platz: Bauplatz in innenplaetze:
			ri = _bauplatz(d, ri, platz)
			ci = _platzfarbe(d, platz, ci, HOHL, innen_g, true)

		points[i] = d * ra
		points[i + anzahl] = d * ri
		colors[i] = ca
		colors[i + anzahl] = ci

	var kanten: Dictionary = {}
	var dreiecke := netz.dreiecke

	for t: int in range(0, dreiecke.size(), 3):
		var a := dreiecke[t]
		var b := dreiecke[t + 1]
		var c := dreiecke[t + 2]

		# Dieselbe Lochentscheidung für beide Schalenflächen.
		if abstaende[a] + abstaende[b] + abstaende[c] < 0.0:
			continue

		indices.push_back(a)
		indices.push_back(b)
		indices.push_back(c)

		# Umgekehrter Umlaufsinn für die zum Mittelpunkt zeigende Fläche.
		indices.push_back(a + anzahl)
		indices.push_back(c + anzahl)
		indices.push_back(b + anzahl)

		_randkante(kanten, a, b)
		_randkante(kanten, b, c)
		_randkante(kanten, c, a)

	_waende(kanten, anzahl, points, indices, colors, g, loecher)

	k.mat(Color("514239"), 0.095, 0.86)
	k.raw(points, indices, 45.0, colors)

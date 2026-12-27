extends RefCounted

## NACHTSCHWALBE – zivile Außenanlagen.
## Facettierte Stahlhaut, matte Absorberkeramik, eingelassene Lichtbänder.
## Tragwerk und Verkleidung bestehen aus getrennten geschlossenen Körpern.
## Maße der Bauhilfen in Millimetern, Ausgabe in Metern.
## Vorderseite -Z, Montagefläche +Z, oben +Y.

const PERL := Color("f4f4f0")
const ELFEN := Color("e8e4d8")
const GRAU := Color("c9ced0")
const KERAMIK := Color("e3e7e6")
const KERAMIK2 := Color("dce1e2")
const KERAMIK3 := Color("edf0ee")
const CHROM := Color("d9dde0")
const GOLD := Color("c9a45a")
const TITAN := Color("89959c")
const FUGE := Color("2a2f33")
const GRAPHIT := Color("39454e")
const GUMMI := Color("222a30")
const GLAS := Color("a5c8cc")
const LINSE := Color("34546b")
const BLAU := Color("4a9fd8")
const CYAN := Color("83ecf5")
const LICHT := Color("d9f6ff")
const GRUEN := Color("8edac0")
const KUPFER := Color("ac8055")
const HITZE := Color("57636e")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_st_fluegel",
		"lx_st_triebwerk",
		"lx_st_leitwerk",
		"lx_st_ftl",
		"lx_st_lebenserhaltung",
		"lx_st_zusatztank",
		"lx_st_klima_aussen",
		"lx_st_sensorfenster",
		"lx_st_landebein",
		"lx_st_luke",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"lx_st_fluegel":
			_fluegel(k)
		"lx_st_triebwerk":
			_triebwerk(k)
		"lx_st_leitwerk":
			_leitwerk(k)
		"lx_st_ftl":
			_ftl(k)
		"lx_st_lebenserhaltung":
			_leben(k)
		"lx_st_zusatztank":
			_tank(k)
		"lx_st_klima_aussen":
			_klima(k)
		"lx_st_sensorfenster":
			_sensor(k)
		"lx_st_landebein":
			_bein(k)
		"lx_st_luke":
			_luke(k)
		_:
			push_error("Unbekanntes Außenmodul der Nachtschwalbe: " + id)
	k.pop()
	return k


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in [PERL, ELFEN, GRAU]:
		k.mat(c, 0.15, 0.32)
	elif c in [KERAMIK, KERAMIK2, KERAMIK3]:
		k.mat(c, 0.06, 0.82)
	elif c in [CHROM, GOLD, TITAN, KUPFER]:
		k.mat(c, 0.84, 0.26)
	elif c in [GLAS, LINSE]:
		k.mat(c, 0.21, 0.12)
	elif c in [BLAU, CYAN, LICHT, GRUEN]:
		k.mat(c, 0.08, 0.16)
	elif c in [GRAPHIT, HITZE, FUGE]:
		k.mat(c, 0.48, 0.53)
	else:
		k.mat(c, 0.05, 0.78)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase := 0.0, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, h: float, c: Color, n := 16, fase := 0.0
) -> void:
	_mat(k, c)
	k.push_dir(p, d.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 8
) -> void:
	var d := b - a
	if d.length_squared() < 0.001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + 6, c, n)


static func _rohr(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, h: float, wand: float, c: Color, n := 20
) -> void:
	var ri := r - wand
	var t := h * 0.5
	_mat(k, c)
	k.push_dir(p, d.normalized())
	k.lathe(PackedVector2Array([
		Vector2(ri, -t), Vector2(r, -t),
		Vector2(r, t), Vector2(ri, t),
		Vector2(ri, -t),
	]), n)
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, d: Vector3,
	r: float, draht: float, c: Color,
	n := 28, seiten := 7
) -> void:
	_mat(k, c)
	k.push_dir(p, d.normalized())
	k.torus(r, draht, n, seiten)
	k.pop()


static func _leitung(
	k: MeshKit, punkte: PackedVector3Array,
	r: float, c: Color, n := 8
) -> void:
	_mat(k, c)
	k.tube(punkte, r, n, true)


static func _schrift(
	k: MeshKit, text: String, p: Vector3,
	h: float, c: Color, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.label(text, h)
	k.pop()


static func _verschluss(k: MeshKit, p: Vector3, d: Vector3, r := 13.0) -> void:
	_rad(k, p, d, r, 9, TITAN, 12)
	_rad(k, p + d.normalized() * 4, d, r * 0.64, 7, CHROM, 6)


static func _dreieck(
	k: MeshKit, a: Vector3, b: Vector3, c: Vector3,
	dicke: float, farbe: Color
) -> void:
	var ab := b - a
	var ac := c - a
	var n := ab.cross(ac)
	if n.length_squared() < 0.001:
		return

	var ex := ab.normalized()
	var ez := n.normalized()
	var ey := ez.cross(ex).normalized()

	_mat(k, farbe)
	k.push_x(Transform3D(Basis(ex, ey, ez), a))
	k.extrude(PackedVector2Array([
		Vector2.ZERO,
		Vector2(ab.length(), 0),
		Vector2(ac.dot(ex), ac.dot(ey)),
	]), dicke)
	k.pop()


static func _haut(
	k: MeshKit, a: Vector3, b: Vector3,
	c: Vector3, d: Vector3, dicke: float, farbe: Color
) -> void:
	var ab := b - a
	var ad := d - a
	var n := ab.cross(ad)
	if n.length_squared() < 0.001:
		return

	var ez := n.normalized()
	if absf((c - a).dot(ez)) > 0.2:
		_dreieck(k, a, b, c, dicke, farbe)
		_dreieck(k, a, c, d, dicke, farbe)
		return

	var ex := ab.normalized()
	var ey := ez.cross(ex).normalized()
	var ac := c - a

	_mat(k, farbe)
	k.push_x(Transform3D(Basis(ex, ey, ez), a))
	k.extrude(PackedVector2Array([
		Vector2.ZERO,
		Vector2(ab.length(), 0),
		Vector2(ac.dot(ex), ac.dot(ey)),
		Vector2(ad.dot(ex), ad.dot(ey)),
	]), dicke)
	k.pop()


static func _kasten(
	k: MeshKit, p: Vector3, mass: Vector3,
	c: Color, vorne := true, oben := true
) -> void:
	var w := mass.x
	var h := mass.y
	var t := mass.z
	k.push(p)
	for s: float in [-1.0, 1.0]:
		_b(k, X * s * (w * 0.5 - 5), Vector3(10, h, t - 8), c)
	_b(k, Y * (-h * 0.5 + 5), Vector3(w - 8, 10, t), GRAU)
	_b(k, Z * (t * 0.5 - 5), Vector3(w - 9, h - 8, 10), c)
	if oben:
		_b(k, Y * (h * 0.5 - 5), Vector3(w - 7, 10, t - 3), c)
	if vorne:
		_b(k, Z * (-t * 0.5 + 5), Vector3(w - 8, h - 9, 10), c)
	k.pop()


static func _linse(
	k: MeshKit, p: Vector3, r: float, c: Color
) -> void:
	k.push(p)
	_rad(k, Vector3.ZERO, Z, r, r * 0.49, GRAPHIT, 24)
	_rohr(k, -Z * r * 0.21, Z, r * 0.94,
		r * 0.28, r * 0.12, CHROM, 24)
	_rad(k, -Z * r * 0.34, Z, r * 0.79, 10, c, 24)
	_ring(k, -Z * r * 0.37, Z, r * 0.67, r * 0.025, GOLD, 24, 5)
	_rad(k, -Z * r * 0.38, Z, r * 0.42, 8, LINSE, 20)
	_rad(k, Vector3(-r * 0.19, r * 0.20, -r * 0.43),
		Z, r * 0.095, 8, LICHT, 10)
	k.pop()


static func _sechseck(
	k: MeshKit, p: Vector3, n: Vector3,
	r: float, c: Color
) -> void:
	_rad(k, p, n, r, 10, c, 6)


static func _ledreihe(
	k: MeshKit, p: Vector3, zahl: int, schritt: float
) -> void:
	var w := float(zahl - 1) * schritt + 32
	_b(k, p, Vector3(w, 36, 16), FUGE, 4)
	for i: int in zahl:
		var x := float(i) * schritt - float(zahl - 1) * schritt * 0.5
		_b(k, p + Vector3(x, 0, -9),
			Vector3(schritt * 0.57, 14, 6),
			CYAN if i % 4 != 3 else BLAU, 2)


# ---------------------------------------------------------------------------
# Deltaflügel
# ---------------------------------------------------------------------------

static func _vorn(x: float) -> float:
	var u := absf(x) / 8000.0
	return -3494.0 + 5290.0 * u + 125.0 * u * u


static func _hinten(x: float) -> float:
	var u := absf(x)
	var zacken := absf(fposmod(u, 1600.0) - 800.0) / 800.0
	return 3494.0 - 480.0 * (1.0 - zacken) - 0.027 * u


static func _profil(x: float, t: float, oben: bool) -> Vector3:
	var u := absf(x) / 8000.0
	var z := lerpf(_vorn(x), _hinten(x), t)
	var dicke := 1.0 - 0.82 * pow(u, 1.44)
	var sehne := 350.0 + 55.0 * u
	var rundung := pow(maxf(0.0, sin(t * PI)), 0.68)
	var y := sehne
	if oben:
		y += (23.0 + 315.0 * rundung) * dicke
	else:
		y -= (23.0 + 321.0 * rundung) * dicke
	return Vector3(x, y, z)


static func _wartungsfeld(i: int, j: int) -> bool:
	return i in [3, 4, 5] and j in [4, 5]


static func _fluegel(k: MeshKit) -> void:
	var teilung: Array[float] = [
		0.0, 0.035, 0.10, 0.18, 0.27, 0.38,
		0.50, 0.62, 0.73, 0.82, 0.90, 1.0,
	]

	for s: float in [-1.0, 1.0]:
		for i: int in 20:
			var x0 := s * float(i) * 400.0
			var x1 := s * float(i + 1) * 400.0

			for j: int in range(teilung.size() - 1):
				var t0 := teilung[j]
				var t1 := teilung[j + 1]
				for oben: bool in [true, false]:
					if oben and _wartungsfeld(i, j):
						continue

					var a := _profil(x0, t0, oben)
					var b := _profil(x1, t0, oben)
					var c := _profil(x1, t1, oben)
					var d := _profil(x0, t1, oben)
					var material := PERL if oben else GRAU

					if j >= 9:
						material = ELFEN
					elif (i + j) % 7 == 0:
						material = KERAMIK3

					_haut(k, a, b, c, d, 10, material)

					if j == 9:
						_stab(k, a, b, 13, FUGE, 6)
					if j == 10 and i % 2 == 0:
						_stab(k, a, d, 12, TITAN, 6)

			# Vorderkante und gezackte Klappenabschlüsse.
			for t: float in [0.0, 1.0]:
				var a := _profil(x0, t, true)
				var b := _profil(x1, t, true)
				var c := _profil(x1, t, false)
				var d := _profil(x0, t, false)
				_haut(k, a, b, c, d, 10, CHROM if t == 0.0 else TITAN)
				if t == 0.0:
					_stab(k, (a + d) * 0.5, (b + c) * 0.5,
						12, BLAU, 8)

			# Rippen in Flugrichtung.
			if i % 2 == 0 or i in [3, 5]:
				for j: int in range(teilung.size() - 1):
					var a := _profil(x0, teilung[j], true)
					var b := _profil(x0, teilung[j + 1], true)
					var c := _profil(x0, teilung[j + 1], false)
					var d := _profil(x0, teilung[j], false)
					_haut(k, a, b, c, d, 12, TITAN)

		# Geschlossene Flügelspitze.
		for j: int in range(teilung.size() - 1):
			var x := s * 7995.0
			_haut(k, _profil(x, teilung[j], true),
				_profil(x, teilung[j + 1], true),
				_profil(x, teilung[j + 1], false),
				_profil(x, teilung[j], false), 10, CHROM)

		# Durchgehende Kastenholme.
		for t: float in [0.18, 0.38, 0.62, 0.82]:
			for i: int in 10:
				var x0 := s * i * 800.0
				var x1 := s * (i + 1) * 800.0
				var a := _profil(x0, t, true)
				var b := _profil(x1, t, true)
				var c := _profil(x1, t, false)
				var d := _profil(x0, t, false)
				_haut(k, a, b, c, d, 12, GRAPHIT)
				_stab(k, a - Y * 18, b - Y * 18, 25, TITAN, 7)
				_stab(k, d + Y * 18, c + Y * 18, 23, TITAN, 7)

		_fliesen(k, s)
		_fluegelklappe(k, s)


static func _fliesen(k: MeshKit, s: float) -> void:
	# Jede Keramikfliese ist ein eigener flacher Sechskant.
	var r := 77.0
	var dx := sqrt(3.0) * r
	var dz := 1.5 * r

	for j: int in 59:
		var z := -3360.0 + j * dz
		for i: int in 60:
			var x := 85.0 + i * dx + float(j % 2) * dx * 0.5
			if x > 7880.0:
				continue

			var v := _vorn(x)
			var h := _hinten(x)
			var t := (z - v) / (h - v)

			if t < 0.065 or t > 0.805:
				continue
			if x > 1080 and x < 2520 and t > 0.245 and t < 0.535:
				continue

			var p := _profil(s * x, t, true)
			var px := _profil(s * (x + 2.0),
				(z - _vorn(x + 2.0)) / (_hinten(x + 2.0) - _vorn(x + 2.0)), true)
			var pz := _profil(s * x, t + 0.0005, true)
			var normal := (pz - p).cross(px - p).normalized()
			if normal.y < 0:
				normal = -normal

			var farbe := KERAMIK
			if (i * 13 + j * 7) % 11 == 0:
				farbe = KERAMIK2
			elif (i + j * 3) % 5 == 0:
				farbe = KERAMIK3

			_sechseck(k, p + normal * 6, normal, r - 1.6, farbe)


static func _fluegelklappe(k: MeshKit, s: float) -> void:
	var a := _profil(s * 1200, 0.27, true)
	var b := _profil(s * 2400, 0.27, true)
	var c := _profil(s * 2400, 0.50, true)
	var d := _profil(s * 1200, 0.50, true)

	_stab(k, a, b, 26, CHROM)
	_stab(k, b, c, 25, TITAN)
	_stab(k, c, d, 25, TITAN)
	_stab(k, d, a, 25, TITAN)

	# Geöffnete Wartungshaube mit zwei Gasdruckstützen.
	var e := a.lerp(d, 0.38) + Y * 24
	var f := b.lerp(c, 0.38) + Y * 24
	_haut(k, a, b, f, e, 10, ELFEN)
	_stab(k, e, f, 14, BLAU)

	for q: float in [0.18, 0.82]:
		var fuss := a.lerp(b, q).lerp(d.lerp(c, q), 0.51) - Y * 137
		var kopf := e.lerp(f, q)
		_stab(k, fuss, kopf, 19, CHROM)
		_stab(k, fuss, fuss.lerp(kopf, 0.54), 29, GRAPHIT)


# ---------------------------------------------------------------------------
# Flaches Triebwerk mit versetztem Einlasskanal
# ---------------------------------------------------------------------------

static func _triebwerk(k: MeshKit) -> void:
	var stationen: Array = [
		[-2500.0, 890.0, 350.0, 410.0],
		[-2240.0, 1070.0, 230.0, 590.0],
		[-1780.0, 1230.0, 105.0, 760.0],
		[-1120.0, 1295.0, 36.0, 1010.0],
		[-350.0, 1295.0, 5.0, 1095.0],
		[490.0, 1270.0, 16.0, 1010.0],
		[1240.0, 1190.0, 82.0, 883.0],
		[1860.0, 1090.0, 155.0, 745.0],
		[2160.0, 1040.0, 200.0, 692.0],
	]

	for i: int in range(stationen.size() - 1):
		var a: Array = stationen[i]
		var b: Array = stationen[i + 1]
		var pa := _motorprofil(a)
		var pb := _motorprofil(b)

		for j: int in pa.size():
			var j1 := (j + 1) % pa.size()
			if i in [2, 3] and j == 0:
				continue
			var c := PERL if j in [0, 1, 7] else GRAU
			if i >= 6:
				c = HITZE if j in [2, 3, 4, 5, 6] else ELFEN

			_haut(k, pa[j], pa[j1], pb[j1], pb[j], 10, c)
			if i in [1, 3, 5, 7]:
				_stab(k, pa[j], pa[j1], 12, TITAN, 6)

		for j: int in [1, 3, 5, 7]:
			_stab(k, pa[j], pb[j], 17, TITAN, 6)

	# Geschlossene scharfe Nase.
	var nase := _motorprofil(stationen[0])
	for j: int in nase.size():
		_dreieck(k, Vector3(0, 380, -2495),
			nase[j], nase[(j + 1) % nase.size()], 10, ELFEN)

	# Einlass mit Lamellen über dem S-förmigen Luftweg.
	for i: int in 19:
		var x := -820.0 + i * 91.0
		_stab(k, Vector3(x, 749, -1780),
			Vector3(x, 1084, -350), 13, TITAN, 6)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 915, 751, -1780),
			Vector3(s * 973, 1082, -350), 29, CHROM)
		_stab(k, Vector3(s * 934, 767, -1780),
			Vector3(s * 992, 1090, -350), 9, BLAU)

	var kanal: Array = [
		[-1770.0, 730.0, 570.0, 894.0],
		[-1330.0, 688.0, 389.0, 873.0],
		[-830.0, 598.0, 238.0, 806.0],
		[-270.0, 710.0, 276.0, 734.0],
		[290.0, 783.0, 354.0, 700.0],
		[870.0, 698.0, 274.0, 756.0],
		[1560.0, 618.0, 242.0, 866.0],
		[2170.0, 651.0, 239.0, 976.0],
	]

	for i: int in range(kanal.size() - 1):
		var a: Array = kanal[i]
		var b: Array = kanal[i + 1]
		for s: float in [-1.0, 1.0]:
			_haut(k, Vector3(s * a[3], a[1], a[0]),
				Vector3(s * a[3], a[2], a[0]),
				Vector3(s * b[3], b[2], b[0]),
				Vector3(s * b[3], b[1], b[0]), 10, GRAPHIT)

		for j: int in [1, 2]:
			if j == 1 and i < 2:
				continue
			_haut(k, Vector3(-a[3], a[j], a[0]),
				Vector3(a[3], a[j], a[0]),
				Vector3(b[3], b[j], b[0]),
				Vector3(-b[3], b[j], b[0]), 10, HITZE)

	# Zwei sichtbare Verdichter.
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 371, 490, -521)
		k.push(p, Vector3.ZERO, Vector3(1, 0.51, 1))
		_rohr(k, Vector3.ZERO, Z, 358, 171, 23, TITAN, 24)
		_rad(k, Vector3.ZERO, Z, 82, 204, CHROM, 16)
		for j: int in 16:
			var a := TAU * float(j) / 16.0
			var d := Vector3(cos(a), sin(a), 0)
			_b(k, d * 203, Vector3(274, 25, 115),
				HITZE, 0, Vector3(0, 12, rad_to_deg(a) + 10))
		k.pop()

	# Vier getrennte Schubvektorklappen mit echten Scharnierachsen.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector3(sx * 505, 445 + sy * 214, 2146)
			var winkel := sy * 7.0
			if sx > 0 and sy > 0:
				winkel = 13.0

			_rad(k, p, X, 39, 997, TITAN, 12)
			k.push(p, Vector3(winkel, 0, 0))
			_b(k, Vector3(0, 0, 167), Vector3(986, 14, 350), HITZE)
			_b(k, Vector3(0, sy * 17, 162),
				Vector3(970, 12, 340), KERAMIK2)
			for i: int in 7:
				_b(k, Vector3(-417 + i * 139, sy * 28, 155),
					Vector3(129, 10, 294), GRAPHIT)
			k.pop()

	# Hitzeschutz am Auslass.
	for s: float in [-1.0, 1.0]:
		for i: int in 10:
			_b(k, Vector3(-918 + i * 204, 445 + s * 269, 1982),
				Vector3(195, 13, 332), HITZE, 0,
				Vector3(s * 7, 0, 0))

	# Bündige Wartungsklappe.
	_b(k, Vector3(0, 1026, 353), Vector3(1040, 12, 510),
		FUGE, 0, Vector3(5, 0, 0))
	_b(k, Vector3(0, 1033, 353), Vector3(1015, 10, 486),
		ELFEN, 0, Vector3(5, 0, 0))
	for x: float in [-455.0, 455.0]:
		for z: float in [150.0, 556.0]:
			_verschluss(k, Vector3(x, 1060 - z * 0.087, z), Y)


static func _motorprofil(a: Array) -> PackedVector3Array:
	var z: float = a[0]
	var w: float = a[1]
	var unten: float = a[2]
	var oben: float = a[3]
	var h := oben - unten

	return PackedVector3Array([
		Vector3(-w * 0.75, oben, z),
		Vector3(w * 0.75, oben, z),
		Vector3(w, oben - h * 0.29, z),
		Vector3(w, unten + h * 0.26, z),
		Vector3(w * 0.69, unten, z),
		Vector3(-w * 0.69, unten, z),
		Vector3(-w, unten + h * 0.26, z),
		Vector3(-w, oben - h * 0.29, z),
	])


# ---------------------------------------------------------------------------
# V-Leitwerk
# ---------------------------------------------------------------------------

static func _leitwerk(k: MeshKit) -> void:
	var hoehen: Array[float] = [
		0, 180, 440, 780, 1120, 1460, 1800, 2100, 2300, 2395,
	]
	for i: int in range(hoehen.size() - 1):
		var y0 := hoehen[i]
		var y1 := hoehen[i + 1]

		for s: float in [-1.0, 1.0]:
			for j: int in 5:
				var t0 := float(j) / 5.0
				var t1 := float(j + 1) / 5.0
				var a := _flossenpunkt(y0, t0, s)
				var b := _flossenpunkt(y0, t1, s)
				var c := _flossenpunkt(y1, t1, s)
				var d := _flossenpunkt(y1, t0, s)
				_haut(k, a, b, c, d, 10,
					ELFEN if j == 4 else PERL)
				if j == 4:
					_stab(k, a, d, 10, FUGE, 6)
				if i in [1, 4, 7]:
					_stab(k, a, b, 8, SILBER_FLOSSE(), 5)

		for t: float in [0.0, 1.0]:
			var a := _flossenpunkt(y0, t, -1)
			var b := _flossenpunkt(y0, t, 1)
			var c := _flossenpunkt(y1, t, 1)
			var d := _flossenpunkt(y1, t, -1)
			_haut(k, a, b, c, d, 10, TITAN)
			if t == 0:
				_stab(k, (a + b) * 0.5, (c + d) * 0.5, 12, BLAU)

		if i % 2 == 0:
			for j: int in 5:
				var t := float(j) / 5.0
				var u := float(j + 1) / 5.0
				_haut(k, _flossenpunkt(y0, t, -1),
					_flossenpunkt(y0, t, 1),
					_flossenpunkt(y0, u, 1),
					_flossenpunkt(y0, u, -1), 10, TITAN)

	for j: int in 5:
		var a := float(j) / 5.0
		var b := float(j + 1) / 5.0
		_haut(k, _flossenpunkt(2395, a, -1),
			_flossenpunkt(2395, a, 1),
			_flossenpunkt(2395, b, 1),
			_flossenpunkt(2395, b, -1), 10, CHROM)

	_b(k, Vector3(0, 42, 0), Vector3(300, 84, 2780), GRAU, 22)
	for s: float in [-1.0, 1.0]:
		for i: int in 8:
			_verschluss(k, Vector3(s * 120, 83, -1190 + i * 340), Y)


static func SILBER_FLOSSE() -> Color:
	return Color("c9ced0")


static func _flossenpunkt(y: float, t: float, s: float) -> Vector3:
	var f := y / 2395.0
	var vorn := -1385 + 2160 * f - 85 * sin(f * PI)
	var hinten := 1395 - 127 * f
	var dicke := (22 + 105 * sin(PI * t)) * (1.0 - f * 0.72)
	return Vector3(s * dicke, y, lerpf(vorn, hinten, t))


# ---------------------------------------------------------------------------
# Ulterianischer Sprungantrieb
# ---------------------------------------------------------------------------

static func _ftl(k: MeshKit) -> void:
	var mitte := Vector3(0, 1200, 0)
	k.push(mitte, Vector3.ZERO, Vector3(1.0, 0.8, 1.0))

	# Abgeflachter Tragkranz mit getrennten Facetten.
	_rohr(k, Vector3.ZERO, Z, 1460, 410, 186, GRAPHIT, 48)
	_ring(k, Z * 205, Z, 1370, 53, CHROM, 48, 8)
	_ring(k, -Z * 205, Z, 1370, 53, CHROM, 48, 8)

	for i: int in 36:
		var a := TAU * float(i) / 36.0
		var d := Vector3(cos(a), sin(a), 0)
		k.push(d * 1388, Vector3(0, 0, rad_to_deg(a)))
		_b(k, Vector3.ZERO, Vector3(211, 227, 549),
			PERL if i % 3 else ELFEN, 22)
		_b(k, Vector3(-58, 0, -279), Vector3(44, 178, 17), BLAU, 5)
		_b(k, Vector3(88, 0, 0), Vector3(19, 102, 409), TITAN)
		if i % 3 == 0:
			_b(k, Vector3(-39, 0, -291), Vector3(30, 82, 14), GOLD)
		k.pop()

	# Beide Spulen haben entgegengesetzte Wicklungsrichtungen.
	for s: float in [-1.0, 1.0]:
		var r := 1010.0 if s > 0 else 1125.0
		var z := s * 268
		_ring(k, Z * z, Z, r, 85, GRAPHIT, 48, 8)
		_ring(k, Z * (z + s * 54), Z, r - 43, 19, CYAN, 48, 6)

		var draht := PackedVector3Array()
		for i: int in range(385):
			var a := TAU * float(i) / 384.0
			var w := a * 32.0 * s
			var radial := r + cos(w) * 97.0
			draht.push_back(Vector3(
				cos(a) * radial,
				sin(a) * radial,
				z + sin(w) * 97.0
			))
		_leitung(k, draht, 15, GOLD if s > 0 else TITAN, 6)

		for i: int in 8:
			var a := TAU * float(i) / 8.0
			var d := Vector3(cos(a), sin(a), 0)
			_stab(k, d * 1350, d * r + Z * z, 41, CHROM)
			_stab(k, d * r + Z * z,
				d * 542 + Z * s * 476, 29, TITAN)

	# Rohrkäfig um den facettierten Kristall.
	for s: float in [-1.0, 1.0]:
		_ring(k, Z * s * 488, Z, 551, 36, GOLD, 24, 7)
		_ring(k, Z * s * 492, Z, 492, 17, LEUCHT_FTL(), 24, 6)

	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var b := a + PI * 0.25
		var p := Vector3(cos(a) * 550, sin(a) * 550, -488)
		var q := Vector3(cos(b) * 550, sin(b) * 550, 488)
		_stab(k, p, q, 29, CHROM)
		_stab(k, p, Vector3(0, 0, -1020), 24, TITAN)
		_stab(k, q, Vector3(0, 0, 1020), 24, TITAN)

		var p0 := Vector3(cos(a) * 402, sin(a) * 402, -127)
		var p1 := Vector3(cos(b) * 402, sin(b) * 402, -127)
		var q0 := Vector3(cos(a) * 375, sin(a) * 375, 195)
		var q1 := Vector3(cos(b) * 375, sin(b) * 375, 195)

		_dreieck(k, Vector3(0, 0, -1007), p0, p1, 12,
			CYAN if i % 2 else LICHT)
		_haut(k, p0, p1, q1, q0, 12, GLAS)
		_dreieck(k, q0, q1, Vector3(0, 0, 1007), 12,
			BLAU if i % 2 else CYAN)

	for s: float in [-1.0, 1.0]:
		_rad(k, Z * s * 1018, Z, 94, 164, GOLD, 12)
		_rad(k, Z * s * 1080, Z, 63, 40, CYAN, 12)

	# Kühlkämme an vier Quadranten.
	for j: int in 4:
		var a := float(j) * 90.0 + 45.0
		k.push(Vector3.ZERO, Vector3(0, 0, a))
		for i: int in 9:
			_b(k, Vector3(1265, -168 + i * 42, 325),
				Vector3(208, 12, 291), TITAN, 0, Vector3(0, 16, 0))
		k.pop()

	_b(k, Vector3(0, -1377, -273), Vector3(508, 166, 14), FUGE)
	_b(k, Vector3(0, -1377, -281), Vector3(483, 143, 10), ELFEN)
	for x: float in [-207.0, 207.0]:
		_verschluss(k, Vector3(x, -1377, -288), -Z)
	k.pop()


static func LEUCHT_FTL() -> Color:
	return CYAN


# ---------------------------------------------------------------------------
# Lebenserhaltung
# ---------------------------------------------------------------------------

static func _speicher(k: MeshKit, p: Vector3) -> void:
	k.push(p, Vector3.ZERO, Vector3(1.0, 0.71, 1.0))
	var profil := PackedVector2Array()
	for i: int in range(13):
		var a := -PI * 0.5 + PI * float(i) / 12.0
		profil.push_back(Vector2(maxf(0, cos(a) * 314), sin(a) * 314))
	for i: int in range(12, -1, -1):
		var a := -PI * 0.5 + PI * float(i) / 12.0
		profil.push_back(Vector2(maxf(0, cos(a) * 302), sin(a) * 302))
	profil.push_back(profil[0])
	_mat(k, ELFEN)
	k.lathe(profil, 24, 90.0)
	_ring(k, Vector3.ZERO, Y, 314, 18, CHROM, 24, 6)
	_ring(k, Vector3.ZERO, X, 314, 13, TITAN, 24, 6)
	_rad(k, Y * 310, Y, 51, 64, GOLD, 12)
	k.pop()


static func _leben(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 600, 0), Vector3(1600, 1200, 1400), GRAU, false, false)

	for s: float in [-1.0, 1.0]:
		for z: float in [-651.0, 651.0]:
			_b(k, Vector3(s * 753, 600, z),
				Vector3(72, 1194, 72), TITAN, 8)
		_speicher(k, Vector3(s * 365, 824, 223))
		_b(k, Vector3(s * 365, 584, 223),
			Vector3(497, 74, 506), GRAPHIT, 16)
		_b(k, Vector3(s * 365, 286, 451),
			Vector3(42, 571, 74), TITAN)

	# CO2-Wäscher mit entnehmbaren Kartuschen.
	for i: int in 4:
		var x := -575.0 + i * 181
		_rad(k, Vector3(x, 297, -299), Y, 76, 494, GRAU, 16, 10)
		for y: float in [67.0, 527.0]:
			_rad(k, Vector3(x, y, -299), Y, 82, 44, TITAN, 14)
		_rad(k, Vector3(x, 562, -299), Y, 27, 53, GOLD, 10)
		_b(k, Vector3(x, 292, -376), Vector3(67, 315, 10), PERL)
		_b(k, Vector3(x, 328, -383), Vector3(17, 192, 7), BLAU)

	# Wasseraufbereitung mit zwei Filterkammern.
	for x: float in [290.0, 544.0]:
		_rohr(k, Vector3(x, 310, -292), Y, 107, 485, 4, GLAS, 20)
		_rad(k, Vector3(x, 251, -292), Y, 69, 363, LINSE, 16)
		for y: float in [68.0, 551.0]:
			_rad(k, Vector3(x, y, -292), Y, 117, 41, CHROM, 16)
		_rad(k, Vector3(x, 588, -292), Y, 37, 51, GOLD, 10)

	for i: int in 3:
		var y := 633.0 + i * 55.0
		_stab(k, Vector3(-748, y, -272), Vector3(748, y, -272),
			18, [CHROM, GOLD, TITAN][i])
		for x: float in [-575.0, -213.0, 290.0, 544.0]:
			_stab(k, Vector3(x, 554, -299),
				Vector3(x, y, -272), 13, TITAN)

	for s: float in [-1.0, 1.0]:
		_leitung(k, PackedVector3Array([
			Vector3(s * 365, 1052, 223),
			Vector3(s * 365, 1100, 223),
			Vector3(s * 553, 1100, 112),
			Vector3(s * 688, 998, -95),
			Vector3(s * 688, 745, -272),
		]), 23, CHROM)

	# Zurückgesetztes Wartungsfenster.
	_b(k, Vector3(0, 401, -636), Vector3(1440, 773, 4), GLAS)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 729, 411, -637),
			Vector3(48, 810, 72), CHROM)
	_b(k, Vector3(0, 814, -633), Vector3(1498, 87, 91), PERL, 10)
	_b(k, Vector3(0, 1001, -629), Vector3(1498, 300, 12), ELFEN)
	_b(k, Vector3(0, 1192, 0), Vector3(1575, 12, 1380), PERL)

	_ledreihe(k, Vector3(355, 999, -642), 10, 58)
	_schrift(k, "O2   CO2   H2O", Vector3(-322, 998, -638), 65, GRAPHIT)
	for i: int in 12:
		_b(k, Vector3(-659 + i * 119, 1112, -638),
			Vector3(83, 12, 9), FUGE)


# ---------------------------------------------------------------------------
# Linsenförmiger Zusatztank
# ---------------------------------------------------------------------------

static func _tank(k: MeshKit) -> void:
	k.push(Vector3(0, 450, 0))
	var stationen: Array = [
		[-2750.0, 0.0], [-2710.0, 0.24],
		[-2580.0, 0.49], [-2330.0, 0.74],
		[-1960.0, 0.90], [-1450.0, 0.97],
		[-700.0, 1.0], [0.0, 1.0],
		[700.0, 1.0], [1450.0, 0.97],
		[1960.0, 0.90], [2330.0, 0.74],
		[2580.0, 0.49], [2710.0, 0.24],
		[2750.0, 0.0],
	]

	for i: int in range(stationen.size() - 1):
		var a: Array = stationen[i]
		var b: Array = stationen[i + 1]
		for j: int in 24:
			var u := TAU * float(j) / 24.0
			var v := TAU * float(j + 1) / 24.0
			var p := Vector3(cos(u) * 617 * a[1], sin(u) * 413 * a[1], a[0])
			var q := Vector3(cos(v) * 617 * a[1], sin(v) * 413 * a[1], a[0])
			var r := Vector3(cos(v) * 617 * b[1], sin(v) * 413 * b[1], b[0])
			var t := Vector3(cos(u) * 617 * b[1], sin(u) * 413 * b[1], b[0])
			var c := PERL if j < 12 else ELFEN

			if i == 0:
				_dreieck(k, p, r, t, 10, c)
			elif i == stationen.size() - 2:
				_dreieck(k, p, q, r, 10, c)
			else:
				_haut(k, p, q, r, t, 10, c)

			if j in [0, 12] and i > 0 and i < 13:
				_stab(k, p, t, 8, TITAN, 6)

	for z: float in [-1370.0, 0.0, 1370.0]:
		k.push(Vector3(0, 0, z), Vector3.ZERO, Vector3(1.0, 0.68, 1.0))
		_rohr(k, Vector3.ZERO, Z, 644, 118, 42, TITAN, 32)
		_rohr(k, Vector3.ZERO, Z, 650, 37, 16, CHROM, 32)
		k.pop()
		_b(k, Vector3(0, 401, z), Vector3(355, 98, 187), GRAU, 18)
		_b(k, Vector3(0, 432, z), Vector3(204, 36, 158), GRAPHIT, 7)
		_b(k, Vector3(1, 440, z), Vector3(91, 20, 133), GOLD, 4)

	_rohr(k, Vector3(0, 376, 1830), Y, 71, 132, 13, TITAN, 18)
	_rohr(k, Vector3(0, 426, 1830), Y, 97, 34, 41, GOLD, 18)

	_b(k, Vector3(610, 0, 687), Vector3(22, 111, 1065), FUGE, 6)
	_b(k, Vector3(622, 0, 687), Vector3(4, 82, 1020), GLAS)
	_b(k, Vector3(625, 0, 502), Vector3(6, 24, 641), BLAU)
	for i: int in 11:
		_b(k, Vector3(626, 29, 210 + i * 95),
			Vector3(6, 24 if i % 5 == 0 else 13, 6), CHROM)

	k.pop()


# ---------------------------------------------------------------------------
# Klimawärmetauscher
# ---------------------------------------------------------------------------

static func _klima(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 250, 0), Vector3(1400, 500, 1000), PERL, false, false)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 644, 252, 0),
			Vector3(86, 490, 978), GRAU, 14)

	# Wärmetauscher mit einzeln gelöteten Lamellen.
	for i: int in 42:
		_b(k, Vector3(-574 + i * 28, 135, 32),
			Vector3(8, 237, 755), TITAN)
	for z: float in [-274.0, -89.0, 96.0, 281.0]:
		_rad(k, Vector3(0, 125, z), X, 24, 1240, KUPFER, 10)

	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 301, 348, 5)
		_rohr(k, p, Y, 276, 162, 15, GRAPHIT, 28)
		_rad(k, p, Y, 68, 181, CHROM, 16)

		for i: int in 11:
			var a := TAU * float(i) / 11.0
			k.push(p, Vector3(0, rad_to_deg(a), 0))
			_b(k, Vector3(158, 0, 30), Vector3(212, 13, 74),
				GRAU, 4, Vector3(19, -12, 0))
			k.pop()

		_ring(k, p + Y * 86, Y, 251, 10, CHROM, 28, 6)
		_ring(k, p + Y * 86, Y, 146, 8, TITAN, 24, 5)
		for i: int in 8:
			var a := TAU * float(i) / 8.0
			_stab(k, p + Y * 86,
				p + Vector3(cos(a) * 270, 86, sin(a) * 270), 7, TITAN, 6)

	for i: int in 25:
		_b(k, Vector3(-600 + i * 50, 472, 0),
			Vector3(11, 34, 954), KERAMIK)
	for z: float in [-465.0, 465.0]:
		_b(k, Vector3(0, 477, z), Vector3(1324, 46, 61), PERL, 7)

	for i: int in 2:
		var y := 155.0 + i * 115
		_leitung(k, PackedVector3Array([
			Vector3(-640, y, -313),
			Vector3(-603, y, -421),
			Vector3(-492, y, -453),
			Vector3(438, y, -453),
			Vector3(592, y, -403),
			Vector3(639, y, -279),
		]), 19, GOLD if i == 0 else CHROM)

	_b(k, Vector3(0, 51, -473), Vector3(1270, 83, 54), GRAU)
	_ledreihe(k, Vector3(419, 52, -496), 5, 48)


# ---------------------------------------------------------------------------
# Sensorfenster
# ---------------------------------------------------------------------------

static func _sensor(k: MeshKit) -> void:
	_kasten(k, Vector3(0, 200, 0), Vector3(2000, 400, 800), PERL, false)

	_b(k, Vector3(0, 200, 54), Vector3(1940, 356, 12), GRAPHIT)

	for i: int in 5:
		var x := -760.0 + i * 380.0
		var r: float = [127.0, 102.0, 151.0, 113.0, 93.0][i]
		_stab(k, Vector3(x, 198, 55), Vector3(x, 198, -188),
			49, TITAN, 12)
		_linse(k, Vector3(x, 198, -216), r, GLAS if i % 2 else LINSE)
		_rohr(k, Vector3(x, 198, -146), Z, r + 16,
			131, 12, FUGE, 20)

	# Sechs leicht gegeneinander geneigte Glasfacetten.
	for i: int in 6:
		var x0 := -960.0 + i * 320.0
		var x1 := x0 + 320.0
		var z0 := -395.0 + 47.0 * pow(x0 / 960.0, 2)
		var z1 := -395.0 + 47.0 * pow(x1 / 960.0, 2)
		_haut(k, Vector3(x0, 42, z0), Vector3(x1, 42, z1),
			Vector3(x1, 358, z1), Vector3(x0, 358, z0), 4, GLAS)
		for y: float in [42.0, 358.0]:
			_stab(k, Vector3(x0, y, z0), Vector3(x1, y, z1), 12, CHROM)
		if i % 2 == 0:
			_stab(k, Vector3(x0, 42, z0), Vector3(x0, 358, z0),
				7, TITAN, 6)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 968, 200, -335),
			Vector3(51, 388, 121), GRAU, 8)
	_b(k, Vector3(0, 27, -378), Vector3(1860, 14, 24), BLAU)
	_b(k, Vector3(0, 374, -369), Vector3(1810, 17, 33), CHROM)


# ---------------------------------------------------------------------------
# Fahrwerk
# ---------------------------------------------------------------------------

static func _bein(k: MeshKit) -> void:
	_rad(k, Vector3(0, 31, 0), Y, 238, 62, GUMMI, 24, 10)
	_rad(k, Vector3(0, 73, 0), Y, 218, 48, TITAN, 24, 9)
	_rad(k, Vector3(0, 116, 0), X, 87, 301, CHROM, 16)

	_stab(k, Vector3(0, 112, 0), Vector3(0, 861, 115), 57, CHROM, 16)
	_stab(k, Vector3(0, 640, 80), Vector3(0, 1320, 198), 96, PERL, 18)

	for i: int in 7:
		var y := 532.0 + i * 27.0
		_rohr(k, Vector3(0, y, (y - 112) * 0.155),
			Vector3(0, 1, 0.155), 77, 21, 23, GRAPHIT, 16)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 107, 132, 0),
			Vector3(s * 104, 707, -177), 28, TITAN)
		_stab(k, Vector3(s * 104, 707, -177),
			Vector3(s * 111, 1183, 153), 31, GRAU)
		_rad(k, Vector3(s * 105, 707, -177), X, 55, 74, GOLD, 12)
		_b(k, Vector3(s * 123, 1346, 196),
			Vector3(49, 239, 191), SILBER_FLOSSE(), 9)

	_rad(k, Vector3(0, 1350, 192), X, 91, 401, TITAN, 16)
	_b(k, Vector3(0, 1460, 205),
		Vector3(483, 80, 289), GRAU, 15)

	# Facettierte, seitlich angeschlagene Fahrwerksklappe.
	for s: float in [-1.0, 1.0]:
		_haut(k, Vector3(0, 205, -345),
			Vector3(s * 222, 243, -259),
			Vector3(s * 235, 1250, -80),
			Vector3(0, 1324, -141), 12, PERL)
		_stab(k, Vector3(s * 222, 245, -259),
			Vector3(s * 235, 1250, -80), 12, GRAU)
		_stab(k, Vector3(s * 105, 708, -177),
			Vector3(s * 220, 708, -177), 17, CHROM)
	_stab(k, Vector3(0, 212, -344),
		Vector3(0, 1319, -140), 8, BLAU)


# ---------------------------------------------------------------------------
# Bündige Luke mit gefalteter Rampe
# ---------------------------------------------------------------------------

static func _luke(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 564, 108, 0),
			Vector3(72, 216, 1800), GRAU, 11)
		_b(k, Vector3(0, 108, s * 863),
			Vector3(1070, 216, 74), PERL, 10)
		_b(k, Vector3(s * 520, 214, 0),
			Vector3(30, 28, 1689), FUGE)
		_b(k, Vector3(s * 506, 225, 0),
			Vector3(13, 15, 1640), BLAU)

	# Hohle Luke mit zwei ineinanderliegenden Rampensegmenten.
	for i: int in 2:
		var z := -419.0 + i * 838.0
		var y := 206.0 - i * 23.0
		_b(k, Vector3(0, y, z), Vector3(1030, 12, 831), ELFEN)
		_b(k, Vector3(0, y - 68, z), Vector3(1015, 10, 824), GRAU)

		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 493, y - 34, z),
				Vector3(38, 74, 829), TITAN)
		for j: int in 6:
			_b(k, Vector3(0, y - 34, z - 346 + j * 138),
				Vector3(992, 69, 12), GRAU)
			_b(k, Vector3(0, y + 8, z - 346 + j * 138),
				Vector3(907, 9, 31), GUMMI)

	for z: float in [-822.0, 0.0, 822.0]:
		_rad(k, Vector3(0, 156, z), X, 35, 1090, TITAN, 16)
		for s: float in [-1.0, 1.0]:
			_rohr(k, Vector3(s * 421, 156, z), X, 47, 134, 18, CHROM)

	for s: float in [-1.0, 1.0]:
		for z: float in [-701.0, 701.0]:
			_rad(k, Vector3(s * 556, 226, z), Y, 29, 32, FUGE, 12)
			_rad(k, Vector3(s * 556, 243, z), Y, 21, 14, GOLD, 8)

	_b(k, Vector3(0, 224, -851), Vector3(632, 18, 37), BLAU, 5)
	_b(k, Vector3(0, 224, 851), Vector3(632, 18, 37), CHROM, 5)

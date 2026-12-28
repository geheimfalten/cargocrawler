extends RefCounted

## PETE — Sonnige Aussichten seit 2178.
##
## Hochaufgelöste Konservendose mit gewickeltem Stoffetikett.
## Das Motiv folgt der Pixelvorlage aus tools/pixel_pete.py.
##
## Außenmaß: Ø 85 mm, Höhe einschließlich Falz 110 mm.
## Ursprung Mitte Boden, Hauptmotiv nach -Z, +Y oben.
##
## Die Konstruktion erfolgt intern in Millimetern.
## Erst das fertige Modell wird in Meter übertragen.
##
## Die Stoffbahn besitzt eine eigene Innen- und Außenseite,
## eingewebte Farbkanten, eine überlappende Abschlusskante,
## einzelne Stiche und einen leicht unregelmäßigen Gewebeverlauf.
## Gesicht und Buchstaben werden auf die Zylinderform gebogen.


# ===========================================================================
# Farben der Pixelvorlage und ergänzende Materialtöne
# ===========================================================================

const LINIE := Color("1e181c")
const STAHL := Color("b0b8c0")
const STAHL2 := Color("7a828e")
const STAHL3 := Color("d6dce2")
const STAHL4 := Color("929da8")
const STAHL5 := Color("e4e9ec")
const FALZ := Color("515c67")
const SCHATTEN := Color("414a52")

const PETROL := Color("267c8e")
const PETROL2 := Color("1c5c6c")
const PETROL3 := Color("328795")
const PETROL4 := Color("236f80")

const GELB := Color("f7c846")
const GELB2 := Color("d69628")
const GELB3 := Color("edb436")
const GELB4 := Color("ffda66")
const GELB5 := Color("e6ad35")
const GELB6 := Color("f5c34a")
const STOFF_INNEN := Color("bd8527")
const FADEN := Color("ffe198")
const FADEN2 := Color("ac7026")

const ROT := Color("d64838")
const ROT2 := Color("ac342d")
const ROT3 := Color("ed6246")
const ROT4 := Color("e2503b")
const WEISS := Color("f8f0e0")
const CREME := Color("e6d9bf")
const WANGE := Color("ef7951")

const R := 40.55
const BODEN := 0.0
const HOEHE := 110.0
const BAND_UNTEN := 24.0
const BAND_OBEN := 81.0
const BAND_DICKE := 0.64
const BAND_RADIUS := R + BAND_DICKE

const MANTEL_N := 160
const BAND_N := 176
const BAND_M := 48

# Der Überstand liegt hinter der linken Schulter der Dose.
const BAND_START := -2.72
const UEBERSTAND := 0.315

const SONNE_Y := 54.0

const BUCH := {
	"P": ["111", "101", "111", "100", "100"],
	"E": ["111", "100", "111", "100", "111"],
	"T": ["111", "010", "010", "010", "010"],
}


# ===========================================================================
# Öffentliche Schnittstelle
# ===========================================================================

static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_dose_pete",
	])


static func build(id: String) -> MeshKit:
	var mm := MeshKit.new()

	match id:
		"ut_dose_pete":
			_mantel(mm)
			_boden(mm)
			_deckel(mm)
			_oeffner(mm)
			_stoffband(mm)
			_saumnaht(mm)
			_sonne(mm)
			_schrift(mm)
			_gebrauchsspuren(mm)

		_:
			push_error("Unbekannte PETE-Dose: " + id)
			return mm

	var k := MeshKit.new()
	var skala := Basis.from_scale(Vector3.ONE * 0.001)

	k.add_kit(mm, Transform3D(skala, Vector3.ZERO))

	if k.tri_count() > 60000:
		push_warning(
			"PETE: Dreiecksbudget überschritten (%d)." %
			k.tri_count()
		)

	return k


# ===========================================================================
# Grundformen
# ===========================================================================

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [STAHL, STAHL2, STAHL3, STAHL4, STAHL5, FALZ, SCHATTEN]:
		k.mat(c, 0.84, 0.31)
	elif c in [PETROL, PETROL2, PETROL3, PETROL4]:
		k.mat(c, 0.29, 0.39)
	elif c in [
		GELB, GELB2, GELB3, GELB4, GELB5, GELB6,
		FADEN, FADEN2, STOFF_INNEN
	]:
		k.mat(c, 0.01, 0.91)
	elif c in [ROT, ROT2, ROT3, ROT4, WEISS, CREME, WANGE]:
		k.mat(c, 0.035, 0.63)
	else:
		k.mat(c, 0.025, 0.74)


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase := 0.0,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit,
	p: Vector3,
	r: float,
	h: float,
	c: Color,
	n := 48,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push(p)
	k.cyl(r, h, n, fase)
	k.pop()


static func _ring(
	k: MeshKit,
	y: float,
	r: float,
	d: float,
	c: Color,
	n := 128,
	m := 8
) -> void:
	_stoff(k, c)
	k.push(Vector3(0, y, 0))
	k.torus(r, d, n, m)
	k.pop()


static func _faden(
	k: MeshKit,
	weg: PackedVector3Array,
	r: float,
	c: Color,
	n := 6
) -> void:
	if weg.size() < 2:
		return

	_stoff(k, c)
	k.tube(weg, r, n, true)


static func _profil(
	k: MeshKit,
	punkte: PackedVector2Array,
	c: Color,
	n := 128
) -> void:
	_stoff(k, c)
	k.lathe(punkte, n, 48.0)


static func _radial(a: float) -> Vector3:
	return Vector3(-sin(a), 0.0, -cos(a))


static func _tangente(a: float) -> Vector3:
	return Vector3(-cos(a), 0.0, sin(a))


static func _zylinder(a: float, y: float, r: float) -> Vector3:
	return _radial(a) * r + Vector3.UP * y


static func _weich(t: float) -> float:
	var f := clampf(t, 0.0, 1.0)
	return f * f * (3.0 - 2.0 * f)


# ===========================================================================
# Blechmantel
# ===========================================================================

## Eine breite Delle im unteren freien Blechbereich.
## Die beiden Sicken werden direkt im Querschnitt des Mantels erzeugt.
static func _radius(a: float, y: float) -> float:
	var r := R

	# Eingezogene Schultern unter den beiden Falzen.
	if y < 5.2:
		r -= 0.68 * (1.0 - _weich((y - 2.6) / 2.6))

	if y > 104.0:
		r -= 0.58 * _weich((y - 104.0) / 2.7)

	# Zwei umlaufende Versteifungssicken.
	for yy: float in [16.4, 101.2]:
		var d := absf(y - yy)

		if d < 2.05:
			r -= 0.72 * (0.5 + 0.5 * cos(PI * d / 2.05))

		if d > 1.65 and d < 2.85:
			r += 0.105 * sin(PI * (d - 1.65) / 1.20)

	# Lokale Verformung unterhalb des Etiketts.
	var da := wrapf(a - 0.94, -PI, PI)
	var u := da / 0.235
	var v := (y - 10.1) / 4.0
	var d2 := u * u + v * v

	if d2 < 6.0:
		r -= 1.36 * exp(-d2 * 1.35)
		r += 0.22 * exp(-pow(sqrt(d2) - 1.20, 2.0) * 7.0)

	return r


static func _mantelpunkt(a: float, y: float) -> Vector3:
	return _zylinder(a, y, _radius(a, y))


static func _mantelnormale(a: float, y: float) -> Vector3:
	var quer := _mantelpunkt(a + 0.002, y) - _mantelpunkt(a - 0.002, y)
	var hoch := _mantelpunkt(a, y + 0.035) - _mantelpunkt(a, y - 0.035)
	var n := quer.cross(hoch).normalized()

	if n.dot(_radial(a)) < 0.0:
		n = -n

	return n


static func _mantel(k: MeshKit) -> void:
	var zeilen: Array[float] = [
		2.3, 3.0, 3.5, 4.2, 5.2,
		6.5, 7.8, 9.0, 10.0, 11.0, 12.2, 13.4,
		13.7, 14.15, 14.6, 15.0, 15.45, 15.9,
		16.4, 16.9, 17.35, 17.8, 18.2, 18.7, 19.25,
		20.5, 22.0, 24.0, 48.0, 72.0, 81.0,
		84.0, 91.0, 96.0,
		98.35, 98.8, 99.3, 99.75, 100.2, 100.7,
		101.2, 101.7, 102.2, 102.65, 103.10,
		103.6, 104.05, 104.7, 105.4, 106.1, 106.9,
	]

	var vorher := PackedInt32Array()

	for j: int in zeilen.size():
		var y := zeilen[j]
		var reihe := PackedInt32Array()

		for i: int in range(MANTEL_N + 1):
			var a := TAU * float(i) / float(MANTEL_N)
			var p := _mantelpunkt(a, y)
			var n := _mantelnormale(a, y)

			var farbe := PETROL

			if absf(y - 16.4) < 0.85 or absf(y - 101.2) < 0.85:
				farbe = PETROL2
			elif absf(y - 16.4) < 1.65 or absf(y - 101.2) < 1.65:
				farbe = PETROL4
			elif y < 4.0 or y > 105.0:
				farbe = PETROL2

			_stoff(k, farbe)
			reihe.push_back(k.vert(p, n))

		if j > 0:
			for i: int in MANTEL_N:
				k.quad(
					vorher[i],
					vorher[i + 1],
					reihe[i + 1],
					reihe[i]
				)

		vorher = reihe

	# Innenmantel aus dünnem verzinntem Stahlblech.
	var innen := R - 1.70

	_profil(k, PackedVector2Array([
		Vector2(innen, 106.9),
		Vector2(innen, 2.3),
	]), STAHL2, 96)

	# Geschlossene obere und untere Schnittkante der Mantelschale.
	for y: float in [2.3, 106.9]:
		var n := Vector3.UP if y > 50.0 else Vector3.DOWN

		_stoff(k, STAHL2)

		for i: int in MANTEL_N:
			var a := TAU * float(i) / float(MANTEL_N)
			var b := TAU * float(i + 1) / float(MANTEL_N)

			k.quad(
				k.vert(_mantelpunkt(a, y), n),
				k.vert(_mantelpunkt(b, y), n),
				k.vert(_zylinder(b, y, innen), n),
				k.vert(_zylinder(a, y, innen), n)
			)


# ===========================================================================
# Gewalzter Bodenfalz und gewölbtes Bodenblech
# ===========================================================================

static func _boden(k: MeshKit) -> void:
	# Eingepresster Boden mit umlaufender Standkante.
	_profil(k, PackedVector2Array([
		Vector2(0.0, 2.34),
		Vector2(20.0, 2.30),
		Vector2(29.5, 2.09),
		Vector2(33.0, 1.78),
		Vector2(35.0, 1.29),
		Vector2(36.2, 0.93),
		Vector2(37.8, 0.75),
		Vector2(39.2, 0.71),
		Vector2(40.0, 1.03),
		Vector2(40.50, 1.90),
		Vector2(40.32, 2.69),
		Vector2(39.73, 3.03),
		Vector2(37.7, 2.76),
		Vector2(34.0, 2.48),
		Vector2(29.0, 2.78),
		Vector2(0.0, 2.97),
	]), STAHL, 128)

	# Vollständig zurückgerolltes Falzprofil.
	_profil(k, PackedVector2Array([
		Vector2(39.38, 0.25),
		Vector2(39.95, 0.02),
		Vector2(40.38, BODEN),
		Vector2(41.38, BODEN),
		Vector2(41.90, 0.17),
		Vector2(42.30, 0.58),
		Vector2(42.50, 1.12),
		Vector2(42.50, 2.22),
		Vector2(42.32, 2.83),
		Vector2(41.94, 3.24),
		Vector2(41.34, 3.47),
		Vector2(40.48, 3.48),
		Vector2(39.88, 3.24),
		Vector2(39.58, 2.75),
		Vector2(39.38, 0.25),
	]), STAHL3, 128)

	_ring(k, 2.94, 41.92, 0.25, STAHL2, 112, 6)
	_ring(k, 0.73, 42.12, 0.18, STAHL5, 112, 6)

	# Zwei feine Prägelinien im Boden.
	_ring(k, 2.22, 23.8, 0.14, STAHL2, 80, 5)
	_ring(k, 1.87, 31.7, 0.15, STAHL4, 96, 5)


# ===========================================================================
# Deckel mit Bördelung und Aufreißprägung
# ===========================================================================

static func _deckel(k: MeshKit) -> void:
	_profil(k, PackedVector2Array([
		Vector2(0.0, 105.55),
		Vector2(29.0, 105.55),
		Vector2(33.0, 105.44),
		Vector2(35.1, 105.02),
		Vector2(36.4, 104.85),
		Vector2(37.9, 105.06),
		Vector2(39.0, 105.62),
		Vector2(40.1, 106.42),
		Vector2(40.28, 107.75),
		Vector2(39.52, 108.24),
		Vector2(38.60, 107.53),
		Vector2(37.80, 106.54),
		Vector2(36.95, 106.09),
		Vector2(35.95, 105.99),
		Vector2(34.92, 106.22),
		Vector2(33.10, 106.58),
		Vector2(30.0, 106.68),
		Vector2(0.0, 106.68),
	]), STAHL, 128)

	# Heller Deckelfalz mit gerundeter Oberkante.
	_profil(k, PackedVector2Array([
		Vector2(39.64, 106.04),
		Vector2(40.67, 105.84),
		Vector2(41.43, 105.94),
		Vector2(42.03, 106.28),
		Vector2(42.38, 106.88),
		Vector2(42.50, 107.52),
		Vector2(42.50, 108.70),
		Vector2(42.34, 109.20),
		Vector2(41.98, 109.64),
		Vector2(41.48, 109.93),
		Vector2(40.90, HOEHE),
		Vector2(40.20, 109.93),
		Vector2(39.68, 109.62),
		Vector2(39.29, 109.12),
		Vector2(39.17, 108.57),
		Vector2(39.16, 107.15),
		Vector2(39.64, 106.04),
	]), STAHL3, 128)

	_ring(k, 109.73, 41.48, 0.16, STAHL5, 128, 6)
	_ring(k, 106.68, 42.12, 0.19, STAHL2, 112, 6)
	_ring(k, 106.07, 36.38, 0.15, FALZ, 112, 6)

	# Kleine eingeprägte konzentrische Werkzeugspuren.
	_ring(k, 106.68, 30.15, 0.095, STAHL4, 96, 5)
	_ring(k, 106.67, 31.04, 0.075, STAHL3, 96, 5)

	_aufreissblech(k)


static func _aufreisspunkt(t: float, u: float) -> Vector3:
	var z := lerpf(-28.2, -3.1, t)
	var breite := 4.3 + 6.4 * sin(PI * pow(t, 0.78))
	var x := u * breite

	var y := 106.74
	y += 0.61 * sin(PI * t) * (1.0 - u * u)
	y += 0.12 * t

	return Vector3(x, y, z)


static func _aufreissblech(k: MeshKit) -> void:
	const NX := 10
	const NZ := 16
	const DICKE := 0.30

	for seite: int in 2:
		var vorher := PackedInt32Array()

		for j: int in range(NZ + 1):
			var t := float(j) / float(NZ)
			var reihe := PackedInt32Array()

			for i: int in range(NX + 1):
				var u := lerpf(-1.0, 1.0, float(i) / float(NX))
				var p := _aufreisspunkt(t, u)

				var dx := _aufreisspunkt(t, u + 0.001)
				dx -= _aufreisspunkt(t, u - 0.001)

				var dz := _aufreisspunkt(minf(t + 0.001, 1.0), u)
				dz -= _aufreisspunkt(maxf(t - 0.001, 0.0), u)

				var n := dz.cross(dx).normalized()

				if n.y < 0.0:
					n = -n

				if seite == 1:
					p.y -= DICKE
					n = -n

				_stoff(k, STAHL3 if seite == 0 else STAHL2)
				reihe.push_back(k.vert(p, n))

			if j > 0:
				for i: int in NX:
					k.quad(
						vorher[i], vorher[i + 1],
						reihe[i + 1], reihe[i]
					)

			vorher = reihe

	# Seitenwände des gebogenen Blechs.
	_stoff(k, STAHL2)

	for s: float in [-1.0, 1.0]:
		for i: int in NZ:
			var t0 := float(i) / float(NZ)
			var t1 := float(i + 1) / float(NZ)

			var a := _aufreisspunkt(t0, s)
			var b := _aufreisspunkt(t1, s)
			var n := Vector3.RIGHT * s

			k.quad(
				k.vert(a, n),
				k.vert(b, n),
				k.vert(b - Vector3.UP * DICKE, n),
				k.vert(a - Vector3.UP * DICKE, n)
			)

	for t: float in [0.0, 1.0]:
		var n := Vector3.FORWARD if t == 0.0 else Vector3.BACK

		for i: int in NX:
			var u0 := lerpf(-1.0, 1.0, float(i) / float(NX))
			var u1 := lerpf(-1.0, 1.0, float(i + 1) / float(NX))

			var a := _aufreisspunkt(t, u0)
			var b := _aufreisspunkt(t, u1)

			k.quad(
				k.vert(a, n),
				k.vert(b, n),
				k.vert(b - Vector3.UP * DICKE, n),
				k.vert(a - Vector3.UP * DICKE, n)
			)

	# Dunkle Sollbruchlinie mit einer kurzen Unterbrechung am Scharnier.
	var rille := PackedVector3Array()

	for i: int in 21:
		var t := 1.0 - float(i) / 20.0
		var p := _aufreisspunkt(t, -1.0)
		p.x -= 0.20
		p.y = 106.725
		rille.push_back(p)

	for i: int in range(1, 13):
		var a := PI * float(i) / 12.0

		rille.push_back(Vector3(
			-4.50 * cos(a),
			106.725,
			-28.2 - sin(a) * 1.57
		))

	for i: int in range(1, 21):
		var t := float(i) / 20.0
		var p := _aufreisspunkt(t, 1.0)
		p.x += 0.20
		p.y = 106.725
		rille.push_back(p)

	_faden(k, rille, 0.125, SCHATTEN, 6)

	# Zwei längliche Prägesicken auf der Öffnungszunge.
	for s: float in [-1.0, 1.0]:
		var weg := PackedVector3Array()

		for i: int in 15:
			var t := 0.13 + float(i) * 0.046
			var p := _aufreisspunkt(t, s * 0.62)

			weg.push_back(p + Vector3.UP * 0.025)

		_faden(k, weg, 0.115, STAHL4, 6)


# ===========================================================================
# Öffnungsring, Lasche und Niet
# ===========================================================================

static func _oeffner(k: MeshKit) -> void:
	# Die Lasche liegt geringfügig angehoben über der Deckelprägung.
	# Lokale XY-Ebene wird zur waagrechten XZ-Ebene.
	k.push(Vector3(0, 107.58, 5.6), Vector3(87.6, 0, 0))

	# Geschlossener Ring mit echtem Fingerloch.
	var aussen := PackedVector2Array()
	var innen := PackedVector2Array()

	const N := 48

	for i: int in N:
		var a := TAU * float(i) / float(N)
		var c := cos(a)
		var s := sin(a)

		var faktor := 1.0 + 0.10 * s

		aussen.push_back(Vector2(
			c * 8.25 * faktor,
			6.30 + s * 11.55
		))

		innen.push_back(Vector2(
			c * 5.52 * (1.0 + 0.06 * s),
			8.00 + s * 7.15
		))

	_stoff(k, STAHL3)
	k.frame(aussen, innen, 0.73)

	# Aufgeworfene Ränder des gestanzten Fingerlochs.
	var falz_innen := PackedVector3Array()
	var falz_aussen := PackedVector3Array()

	for i: int in range(N + 1):
		var j := i % N

		falz_innen.push_back(Vector3(
			innen[j].x, innen[j].y, -0.32
		))

		falz_aussen.push_back(Vector3(
			aussen[j].x, aussen[j].y, -0.31
		))

	_faden(k, falz_innen, 0.205, STAHL5, 6)
	_faden(k, falz_aussen, 0.145, STAHL4, 6)

	# Verbreiterte Drucknase am unteren Ende.
	var zunge := PackedVector2Array([
		Vector2(-5.43, -1.80),
		Vector2(-6.40, -4.10),
		Vector2(-5.50, -8.42),
		Vector2(-3.75, -10.16),
		Vector2(3.75, -10.16),
		Vector2(5.50, -8.42),
		Vector2(6.40, -4.10),
		Vector2(5.43, -1.80),
	])

	_stoff(k, STAHL)
	k.extrude(zunge, 0.77, 0.10)

	# Geprägte Verstärkungsrippen beidseits des Nietes.
	for s: float in [-1.0, 1.0]:
		var steg := PackedVector3Array([
			Vector3(s * 5.13, -7.47, -0.32),
			Vector3(s * 5.28, -5.85, -0.43),
			Vector3(s * 4.81, -3.65, -0.43),
			Vector3(s * 3.66, -2.00, -0.34),
		])

		_faden(k, MeshKit.smooth_points(steg, 3),
			0.205, STAHL5, 6)

	k.pop()

	# Der Niet greift durch die Lasche in den Deckel.
	_rad(k, Vector3(0, 107.12, 0.46),
		2.01, 1.08, STAHL2, 32, 0.10)

	_rad(k, Vector3(0, 108.02, 0.46),
		2.42, 0.88, STAHL3, 40, 0.25)

	_stoff(k, STAHL5)
	k.push(Vector3(0, 108.39, 0.46))
	k.ellipsoid(Vector3(2.03, 0.37, 2.03), 32, 8)
	k.pop()

	_stoff(k, STAHL2)
	k.push(Vector3(0, 108.59, 0.46))
	k.torus(1.38, 0.085, 32, 5)
	k.pop()


# ===========================================================================
# Gewebtes Etikett
#
# Der Winkel läuft über eine vollständige Umdrehung hinaus.
# Auf den letzten Millimetern steigt die Bahn auf die erste Lage.
# Die beiden Säume besitzen eine leichte, unregelmäßige Welligkeit.
# ===========================================================================

static func _bandwinkel(t: float) -> float:
	return BAND_START + t * (TAU + UEBERSTAND)


static func _bandhoehe(a: float, v: float) -> float:
	var unten := BAND_UNTEN
	var oben := BAND_OBEN

	unten += 0.14 * sin(a * 3.0 + 0.7)
	unten += 0.075 * sin(a * 9.0)

	oben += 0.11 * sin(a * 4.0)
	oben += 0.065 * cos(a * 11.0 + 0.5)

	return lerpf(unten, oben, v)


static func _bandhub(a: float, v: float) -> float:
	var ueber := a - BAND_START - TAU

	# Sanfte Rampe auf die bereits gewickelte erste Stofflage.
	var zweite_lage := _weich((ueber + 0.075) / 0.085)

	# Die letzte Schnittkante rollt sich vor allem oben etwas auf.
	var ende := _weich((ueber - 0.225) / 0.090)
	var aufrollen := ende * (0.30 + 0.71 * v * v)

	# Leichte Verdickung der beiden Webkanten.
	var saum := 0.13 * exp(-pow((v - 0.025) / 0.021, 2.0))
	saum += 0.13 * exp(-pow((v - 0.975) / 0.021, 2.0))

	# Kleine Unebenheiten entlang des gesamten Bandes.
	var falte := 0.042 * sin(a * 13.0 + v * 3.5)
	falte += 0.021 * sin(a * 29.0 - v * 4.0)

	return zweite_lage * 0.72 + aufrollen + saum + falte


static func _bandpunkt(a: float, v: float, aussen: bool) -> Vector3:
	var y := _bandhoehe(a, v)
	var hub := _bandhub(a, v)

	var r := R - 0.075

	if aussen:
		r = BAND_RADIUS
		r += hub

		# Eingewebte umlaufende Schussrippen.
		r += 0.052 * cos(v * 48.0 * PI)
		r += 0.022 * sin(a * 56.0 + v * 12.0)
	else:
		var ueber := a - BAND_START - TAU
		r += 0.705 * _weich((ueber + 0.075) / 0.085)
		r += _weich((ueber - 0.225) / 0.090) * (0.30 + 0.71 * v * v)

	return _zylinder(a, y, r)


static func _bandnormal(a: float, v: float) -> Vector3:
	var quer := _bandpunkt(a + 0.001, v, true)
	quer -= _bandpunkt(a - 0.001, v, true)

	var hoch := _bandpunkt(a, v + 0.001, true)
	hoch -= _bandpunkt(a, v - 0.001, true)

	var n := quer.cross(hoch).normalized()

	if n.dot(_radial(a)) < 0.0:
		n = -n

	return n


static func _bandfarbe(i: int, j: int) -> Color:
	if j == 0 or j == BAND_M:
		return LINIE

	if j <= 4:
		return GELB2

	if j == 5:
		return GELB3

	if j == BAND_M - 1:
		return GELB3

	if j == BAND_M - 2:
		return GELB4

	var w := sin(float(i) * 0.31 + float(j) * 0.13)
	var f := 0.055 * w

	if j % 2 == 0:
		return GELB.lerp(GELB4, 0.10 + f)

	return GELB.lerp(GELB5, 0.075 + f)


static func _stoffband(k: MeshKit) -> void:
	# Dicht unterteilte Außenfläche mit echten Höhenunterschieden.
	var vorher := PackedInt32Array()

	for j: int in range(BAND_M + 1):
		var v := float(j) / float(BAND_M)
		var reihe := PackedInt32Array()

		for i: int in range(BAND_N + 1):
			var t := float(i) / float(BAND_N)
			var a := _bandwinkel(t)

			var p := _bandpunkt(a, v, true)
			var n := _bandnormal(a, v)

			_stoff(k, _bandfarbe(i, j))
			reihe.push_back(k.vert(p, n))

		if j > 0:
			for i: int in BAND_N:
				k.quad(
					vorher[i],
					vorher[i + 1],
					reihe[i + 1],
					reihe[i]
				)

		vorher = reihe

	# Die Rückseite folgt dem Dosenmantel.
	# Weniger Höhenunterteilungen reichen an der verdeckten Innenseite.
	const INNEN_M := 6
	vorher = PackedInt32Array()

	_stoff(k, STOFF_INNEN)

	for j: int in range(INNEN_M + 1):
		var v := float(j) / float(INNEN_M)
		var reihe := PackedInt32Array()

		for i: int in range(BAND_N + 1):
			var a := _bandwinkel(float(i) / float(BAND_N))

			reihe.push_back(k.vert(
				_bandpunkt(a, v, false),
				-_radial(a)
			))

		if j > 0:
			for i: int in BAND_N:
				k.quad(
					vorher[i],
					reihe[i],
					reihe[i + 1],
					vorher[i + 1]
				)

		vorher = reihe

	# Obere und untere Stoffkante mit sichtbarer Materialdicke.
	for v: float in [0.0, 1.0]:
		var n := Vector3.DOWN if v == 0.0 else Vector3.UP

		_stoff(k, GELB2)

		for i: int in BAND_N:
			var a := _bandwinkel(float(i) / float(BAND_N))
			var b := _bandwinkel(float(i + 1) / float(BAND_N))

			k.quad(
				k.vert(_bandpunkt(a, v, false), n),
				k.vert(_bandpunkt(b, v, false), n),
				k.vert(_bandpunkt(b, v, true), n),
				k.vert(_bandpunkt(a, v, true), n)
			)

	# Beide Schnittenden schließen.
	for t: float in [0.0, 1.0]:
		var a := _bandwinkel(t)
		var n := _tangente(a) * (-1.0 if t == 0.0 else 1.0)

		for j: int in BAND_M:
			var v0 := float(j) / float(BAND_M)
			var v1 := float(j + 1) / float(BAND_M)

			_stoff(k, GELB2 if j % 2 else GELB3)

			k.quad(
				k.vert(_bandpunkt(a, v0, false), n),
				k.vert(_bandpunkt(a, v1, false), n),
				k.vert(_bandpunkt(a, v1, true), n),
				k.vert(_bandpunkt(a, v0, true), n)
			)

	_gewebe(k)


static func _gewebe(k: MeshKit) -> void:
	# Feine, etwas hellere Kettfäden.
	# Die Hauptbahn sorgt bereits für die horizontalen Schussrippen.
	for i: int in 104:
		var t := (float(i) + 0.45) / 104.0
		var a := _bandwinkel(t)

		var weg := PackedVector3Array()

		for j: int in 7:
			var v := 0.119 + float(j) * 0.139
			var p := _bandpunkt(a, v, true)

			# Die Fäden greifen geringfügig in die Stoffbahn.
			p += _radial(a) * 0.018
			weg.push_back(p)

		_faden(k, weg, 0.039,
			GELB4 if i % 4 == 0 else GELB6, 4)

	# Farblich abgesetzte Webkante entsprechend dem Pixelbild.
	for v: float in [0.012, 0.987]:
		var weg := PackedVector3Array()

		for i: int in range(BAND_N + 1):
			var a := _bandwinkel(float(i) / float(BAND_N))
			var p := _bandpunkt(a, v, true)
			weg.push_back(p + _radial(a) * 0.018)

		_faden(k, weg, 0.155, LINIE, 5)

	# Eine helle Ziernaht über dem dunkleren unteren Streifen.
	var zier := PackedVector3Array()

	for i: int in range(BAND_N + 1):
		var a := _bandwinkel(float(i) / float(BAND_N))
		var p := _bandpunkt(a, 0.105, true)
		zier.push_back(p + _radial(a) * 0.012)

	_faden(k, zier, 0.079, GELB4, 5)


# ===========================================================================
# Überlappung und handgenähter Verschluss
# ===========================================================================

static func _saumnaht(k: MeshKit) -> void:
	var ende := _bandwinkel(1.0)
	var naht := ende - 0.066

	# Dunklere Kante der äußeren Stofflage.
	var kante := PackedVector3Array()

	for i: int in 37:
		var v := float(i) / 36.0
		var p := _bandpunkt(ende, v, true)
		kante.push_back(p - _tangente(ende) * 0.09)

	_faden(k, kante, 0.145, FADEN2, 6)

	# Einzelne Rückstiche mit kleinen Einstichen.
	for i: int in 19:
		var v0 := 0.041 + float(i) * 0.0482
		var v1 := v0 + 0.030

		var q0 := _bandpunkt(naht, v0, true)
		var q1 := _bandpunkt(naht + 0.002, v1, true)
		var n := _radial(naht)

		var weg := PackedVector3Array([
			q0 - n * 0.085,
			q0 + n * 0.095,
			(q0 + q1) * 0.5 + n * 0.173,
			q1 + n * 0.095,
			q1 - n * 0.085,
		])

		_faden(k, weg, 0.105,
			FADEN if i % 5 else GELB4, 5)

		for p: Vector3 in [q0, q1]:
			_stoff(k, FADEN2)
			k.push(p + n * 0.010)
			k.sphere(0.148, 6, 4)
			k.pop()

	# Zwei zusätzliche Sicherungsstiche an den Ecken.
	for v: float in [0.034, 0.966]:
		var a := _bandpunkt(ende - 0.114, v, true)
		var b := _bandpunkt(ende - 0.020, v, true)
		var n := _radial(ende - 0.060)

		_faden(k, PackedVector3Array([
			a - n * 0.05,
			a + n * 0.10,
			(a + b) * 0.5 + n * 0.16,
			b + n * 0.08,
			b - n * 0.05,
		]), 0.115, FADEN, 5)

	# Kurzer, aus der oberen Ecke herausgezogener Faden.
	var start := _bandpunkt(ende - 0.025, 0.935, true)
	var n := _radial(ende)
	var t := _tangente(ende)

	_faden(k, PackedVector3Array([
		start - n * 0.06,
		start + n * 0.28 + t * 0.32,
		start + n * 0.51 + t * 0.76 + Vector3.UP * 0.48,
		start + n * 0.47 + t * 1.14 + Vector3.UP * 0.12,
	]), 0.078, FADEN, 5)


# ===========================================================================
# Gewölbte Etikettgeometrie
#
# Lokale Koordinaten der Motive:
# x nach rechts aus Sicht des Betrachters vor der Dose,
# y nach oben, z als Erhebung über dem jeweiligen Radius.
#
# Die abgerollten Formen werden vor der Übernahme in das Gesamtmodell
# um den Zylinder gebogen. Die Normalen folgen derselben Krümmung.
# ===========================================================================

static func _wickeln(k: MeshKit, motiv: MeshKit, radius: float) -> void:
	var daten := motiv.felder()

	var punkte: PackedVector3Array = daten[Mesh.ARRAY_VERTEX]
	var normalen: PackedVector3Array = daten[Mesh.ARRAY_NORMAL]
	var farben: PackedColorArray = daten[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = daten[Mesh.ARRAY_TEX_UV]
	var uv2: PackedVector2Array = daten[Mesh.ARRAY_TEX_UV2]
	var indizes: PackedInt32Array = daten[Mesh.ARRAY_INDEX]

	var zuordnung := PackedInt32Array()

	for i: int in punkte.size():
		var p := punkte[i]
		var n := normalen[i]
		var a := p.x / radius
		var r := radius + p.z

		var pos := _zylinder(a, p.y, r)

		var normal := (
			_tangente(a) * n.x * (radius / r)
			+ Vector3.UP * n.y
			+ _radial(a) * n.z
		).normalized()

		k.mat(farben[i], uv2[i].x, uv2[i].y, uv[i].x)
		zuordnung.push_back(k.vert(pos, normal, uv[i].y))

	for i: int in range(0, indizes.size(), 3):
		k.tri(
			zuordnung[indizes[i]],
			zuordnung[indizes[i + 1]],
			zuordnung[indizes[i + 2]]
		)


## Geschlossene, elliptische Reliefscheibe.
## Die Vorder- und Rückflächen erhalten konzentrische Zwischenringe,
## damit beim Wickeln auch die Fläche selbst der Dose folgt.
static func _motivsiegel(
	k: MeshKit,
	p: Vector3,
	rx: float,
	ry: float,
	dicke: float,
	farbe: Color,
	n := 48,
	ringe := 5
) -> void:
	_stoff(k, farbe)

	for s: float in [-1.0, 1.0]:
		var normal := Vector3.BACK * s
		var basis := p + normal * dicke * 0.5
		var kern := k.vert(basis, normal)
		var vorher := PackedInt32Array()

		for j: int in range(1, ringe + 1):
			var f := float(j) / float(ringe)
			var reihe := PackedInt32Array()

			for i: int in n:
				var a := TAU * float(i) / float(n)
				var q := basis + Vector3(
					cos(a) * rx * f,
					sin(a) * ry * f,
					0
				)

				reihe.push_back(k.vert(q, normal))

			for i: int in n:
				var m := (i + 1) % n

				if j == 1:
					k.tri(kern, reihe[i], reihe[m])
				else:
					k.quad(
						vorher[i], vorher[m],
						reihe[m], reihe[i]
					)

			vorher = reihe

	for i: int in n:
		var a := TAU * float(i) / float(n)
		var b := TAU * float(i + 1) / float(n)

		var pa := p + Vector3(cos(a) * rx, sin(a) * ry, 0)
		var pb := p + Vector3(cos(b) * rx, sin(b) * ry, 0)

		var na := Vector3(cos(a) / rx, sin(a) / ry, 0).normalized()
		var nb := Vector3(cos(b) / rx, sin(b) / ry, 0).normalized()

		var dz := Vector3.BACK * dicke * 0.5

		k.quad(
			k.vert(pa - dz, na),
			k.vert(pb - dz, nb),
			k.vert(pb + dz, nb),
			k.vert(pa + dz, na)
		)


## Kurze, gebogene Rechtecksegmente.
## Die Körper überdecken sich an den Segmentstößen minimal.
static func _motivbalken(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	dicke: float,
	c: Color
) -> void:
	var anzahl := maxi(1, ceili(w / 2.3))
	var schritt := w / float(anzahl)

	for i: int in anzahl:
		var x := -w * 0.5 + schritt * (float(i) + 0.5)

		_b(k, p + Vector3.RIGHT * x,
			Vector3(schritt + 0.014, h, dicke), c)


# ===========================================================================
# PETE — die kleine Sonne mit Schnurrbart
# ===========================================================================

static func _sonne(k: MeshKit) -> void:
	var motiv := MeshKit.new()

	# Acht einzeln eingefasste Sonnenstrahlen.
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		var d := Vector3(cos(a), sin(a), 0)
		var quer := Vector3(-sin(a), cos(a), 0)

		var laenge := 6.7 if i % 2 == 0 else 5.9
		var m := Vector3(0, SONNE_Y, 0)

		var fuss := m + d * 15.2
		var spitze := m + d * (15.2 + laenge)

		var p0 := fuss - quer * 2.3
		var p1 := fuss + quer * 2.3
		var p2 := spitze + quer * 1.15
		var p3 := spitze - quer * 1.15

		var umriss := PackedVector2Array([
			Vector2(p0.x, p0.y),
			Vector2(p1.x, p1.y),
			Vector2(p2.x, p2.y),
			Vector2(p3.x, p3.y),
		])

		_stoff(motiv, LINIE)
		motiv.push(Vector3(0, 0, 0.12))
		motiv.extrude(umriss, 0.53, 0.075)
		motiv.pop()

		# Kleine rote Einlage in jedem schwarzen Strahl.
		var q0 := fuss + d * 0.45 - quer * 1.29
		var q1 := fuss + d * 0.45 + quer * 1.29
		var q2 := spitze - d * 0.65 + quer * 0.54
		var q3 := spitze - d * 0.65 - quer * 0.54

		_stoff(motiv, ROT2)
		motiv.push(Vector3(0, 0, 0.39))
		motiv.extrude(PackedVector2Array([
			Vector2(q0.x, q0.y),
			Vector2(q1.x, q1.y),
			Vector2(q2.x, q2.y),
			Vector2(q3.x, q3.y),
		]), 0.15, 0.025)
		motiv.pop()

	# Dunkle Kontur und inneres rotes Sonnengesicht.
	_motivsiegel(motiv,
		Vector3(0, SONNE_Y, 0.17),
		16.28, 16.28, 0.66, LINIE, 64, 8)

	_motivsiegel(motiv,
		Vector3(0, SONNE_Y, 0.54),
		14.73, 14.73, 0.29, ROT2, 64, 8)

	_motivsiegel(motiv,
		Vector3(0, SONNE_Y + 0.22, 0.70),
		14.37, 14.30, 0.18, ROT, 64, 8)

	# Dezenter, ebenfalls erhabener Lichtsaum oben links.
	var glanz := PackedVector3Array()

	for i: int in 20:
		var a := lerpf(1.78, 2.74, float(i) / 19.0)

		glanz.push_back(Vector3(
			cos(a) * 13.52,
			SONNE_Y + sin(a) * 13.52,
			0.785
		))

	_faden(motiv, glanz, 0.145, ROT3, 6)

	# Zwei kleine, helle Augen mit dunklen Pupillen.
	for s: float in [-1.0, 1.0]:
		var x := s * 5.25
		var y := SONNE_Y + 4.48

		_motivsiegel(motiv,
			Vector3(x, y, 0.82),
			2.57, 3.48, 0.23, LINIE, 28, 2)

		_motivsiegel(motiv,
			Vector3(x, y + 0.16, 0.955),
			2.09, 2.94, 0.15, WEISS, 28, 2)

		_motivsiegel(motiv,
			Vector3(x - s * 0.39, y - 0.84, 1.047),
			1.075, 1.52, 0.13, LINIE, 20, 2)

		_motivsiegel(motiv,
			Vector3(x - s * 0.39 - 0.26, y - 0.25, 1.119),
			0.36, 0.43, 0.062, WEISS, 12, 1)

		# Wangen in warmem, etwas hellerem Rot.
		_motivsiegel(motiv,
			Vector3(s * 9.37, SONNE_Y - 1.30, 0.80),
			2.48, 1.24, 0.10, WANGE, 20, 2)

	# Ein aufwärts geschwungener Schnurrbart mit zwei Flügeln.
	for s: float in [-1.0, 1.0]:
		var bart := PackedVector3Array([
			Vector3(0, SONNE_Y - 2.70, 0.90),
			Vector3(s * 1.55, SONNE_Y - 2.13, 0.92),
			Vector3(s * 3.32, SONNE_Y - 2.50, 0.92),
			Vector3(s * 5.08, SONNE_Y - 3.59, 0.92),
			Vector3(s * 7.15, SONNE_Y - 4.17, 0.92),
			Vector3(s * 9.23, SONNE_Y - 3.79, 0.92),
			Vector3(s * 10.59, SONNE_Y - 2.42, 0.91),
			Vector3(s * 10.73, SONNE_Y - 1.35, 0.90),
		])

		var kurve := MeshKit.smooth_points(bart, 4)
		var radien := PackedFloat32Array()

		for i: int in kurve.size():
			var t := float(i) / float(kurve.size() - 1)
			var r := 0.42 + 0.96 * sin(PI * pow(t, 0.78))
			r *= 1.0 - 0.65 * pow(t, 3.0)
			radien.push_back(r)

		_stoff(motiv, LINIE)
		motiv.tube(kurve, 0.9, 8, true, radien)

	# Die Nase verbindet die beiden Bartansätze.
	_motivsiegel(motiv,
		Vector3(0, SONNE_Y - 1.51, 0.93),
		1.78, 1.19, 0.37, ROT2, 22, 2)

	_motivsiegel(motiv,
		Vector3(-0.15, SONNE_Y - 1.27, 1.14),
		1.25, 0.68, 0.13, ROT3, 18, 2)

	# Freundliches Lächeln unter dem Bart.
	var laecheln := PackedVector3Array()

	for i: int in 25:
		var t := lerpf(-1.0, 1.0, float(i) / 24.0)

		laecheln.push_back(Vector3(
			t * 5.06,
			SONNE_Y - 8.07 + 2.33 * t * t,
			0.84
		))

	_faden(motiv, laecheln, 0.48, LINIE, 8)

	for s: float in [-1.0, 1.0]:
		_motivsiegel(motiv,
			Vector3(s * 5.03, SONNE_Y - 5.75, 0.84),
			0.62, 0.57, 0.18, LINIE, 12, 1)

	_wickeln(k, motiv, BAND_RADIUS)


# ===========================================================================
# PETE-Schriftzug
#
# Die Buchstaben folgen exakt dem 3×5-Raster der Pixelvorlage.
# Jede belegte Rasterzelle ist ein eigener, leicht gefaster Quader.
# ===========================================================================

static func _schrift(k: MeshKit) -> void:
	var motiv := MeshKit.new()

	const PIXEL := 2.91
	const ABSTAND := 5.0
	const MITTE_Y := 90.91

	var text := "PETE"
	var volle_breite := (float(text.length() - 1) * ABSTAND + 3.0) * PIXEL

	for buchstabe: int in text.length():
		var zeichen := text[buchstabe]
		var muster: Array = BUCH[zeichen]

		for j: int in 5:
			var zeile := String(muster[j])

			for i: int in 3:
				if zeile[i] != "1":
					continue

				var x := (
					(float(buchstabe) * ABSTAND + float(i) + 0.5) * PIXEL
					- volle_breite * 0.5
				)

				var y := MITTE_Y + float(2 - j) * PIXEL

				# Dunkelpetrolfarbener Schatten der Druckprägung.
				_b(motiv, Vector3(x + 0.22, y - 0.26, 0.025),
					Vector3(PIXEL + 0.115, PIXEL + 0.115, 0.31),
					PETROL2, 0.035)

				# Weißer Blockbuchstabe.
				_b(motiv, Vector3(x, y, 0.21),
					Vector3(PIXEL + 0.018, PIXEL + 0.018, 0.32),
					WEISS, 0.055)

	_wickeln(k, motiv, R)

	# Der dunkle untere Markenstrich aus der Vorlage.
	var streifen := MeshKit.new()

	_motivbalken(streifen,
		Vector3(0, 11.78, 0.035),
		51.4, 1.63, 0.18, PETROL2)

	_wickeln(k, streifen, R)


# ===========================================================================
# Kleine Gebrauchsspuren
# ===========================================================================

static func _gebrauchsspuren(k: MeshKit) -> void:
	# Schräger Lackkratzer rechts oberhalb des Schriftzuges.
	var kratzer := PackedVector3Array()
	var dunkel := PackedVector3Array()

	for i: int in 19:
		var t := float(i) / 18.0
		var a := 0.96 + t * 0.145
		var y := 85.65 + t * 7.20 + 0.14 * sin(t * PI * 5.0)

		var p := _mantelpunkt(a, y)
		var n := _mantelnormale(a, y)

		kratzer.push_back(p + n * 0.030)
		dunkel.push_back(p + n * 0.010 + Vector3.DOWN * 0.115)

	_faden(k, dunkel, 0.117, PETROL2, 5)
	_faden(k, kratzer, 0.087, STAHL3, 5)

	# Zwei kleine blanke Stellen an der unteren Sicke.
	for j: int in 2:
		var weg := PackedVector3Array()

		for i: int in 9:
			var t := float(i) / 8.0
			var a := 0.78 + float(j) * 0.24 + t * 0.11
			var y := 17.50 + float(j) * 0.24 + sin(t * PI) * 0.25

			weg.push_back(
				_mantelpunkt(a, y) + _mantelnormale(a, y) * 0.021
			)

		_faden(k, weg, 0.074, STAHL4, 5)

	# Kurzer Abrieb am oberen Falz.
	var falzspur := PackedVector3Array()

	for i: int in 15:
		var a := -1.12 + float(i) * 0.009
		falzspur.push_back(_zylinder(a, 108.10, 42.43))

	_faden(k, falzspur, 0.106, STAHL2, 5)

extends RefCounted

## Kristallnetz des Sprungantriebs.
## Alle Montageachsen und Aussenmasse beziehen sich auf den Modellursprung.
## Statisch gegen MeshKit gegengelesen, ohne Ausfuehrung des Modellchecks.

const PETROL := Color("1f4a50")
const CREME := Color("d8cdb0")
const KUPFER := Color("b06a3c")
const GLAS := Color("cfe9ea")
const GUMMI := Color("242b2c")
const GRAPHIT := Color("303b3e")
const STAHL := Color("748184")
const ALU := Color("a6aeaa")
const PATINA := Color("507971")
const DUNKEL := Color("142c30")
const HARZ := Color("aa9871")
const LICHT := Color("a6e5e3")
const BLIND := Color("416064")


static func ids() -> PackedStringArray:
	return [
		"sg_kristall",
		"sg_fassung",
		"sg_leiter",
		"sg_karte",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"sg_kristall": _kristall(k)
		"sg_fassung": _fassung(k)
		"sg_leiter": _leiter(k)
		"sg_karte": _karte(k)
		_:
			push_error("Unbekanntes Teil des Kristallnetzes: " + id)
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Beschlaege und geschlossene Druckzeichen
# ---------------------------------------------------------------------------

static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, h: float, n: int, fase: float = 0.0) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _huelse(k: MeshKit, p: Vector3, achse: Vector3,
		aussen: float, innen: float, breite: float, n: int) -> void:
	var h := breite * 0.5
	k.push_dir(p, achse)
	k.lathe(PackedVector2Array([
		Vector2(aussen, -h),
		Vector2(aussen, h),
		Vector2(innen, h),
		Vector2(innen, -h),
		Vector2(aussen, -h),
	]), n, 24.0)
	k.pop()


## Die Rechtecke aus label() werden einzeln zu geschlossenen Koerpern.
## p liegt auf der Vorderflaeche des Traegers.
static func _druck(k: MeshKit, p: Vector3, wort: String,
		hoehe: float, dicke: float, farbe: Color) -> void:
	var font := MeshKit.new()
	font.label(wort, hoehe)
	var punkte: PackedVector3Array = font.felder()[Mesh.ARRAY_VERTEX]

	k.push(p, Vector3(0, 180, 0))
	k.mat(farbe, 0.08, 0.57)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var mass := (b - a).abs()
		var mitte := (a + b) * 0.5
		mitte.z = dicke * 0.15
		k.box(Vector3(mass.x * 0.965, mass.y, dicke), 0.0, mitte)
	k.pop()


static func _schraube(k: MeshKit, p: Vector3, winkel: float) -> void:
	k.mat(ALU, 0.82, 0.39)
	_scheibe(k, p, Vector3.FORWARD, 0.012, 0.014, 8)
	k.push(p + Vector3(0, 0, -0.007), Vector3(0, 0, winkel))
	k.mat(GRAPHIT, 0.55, 0.62)
	k.box(Vector3(0.016, 0.0035, 0.009), 0.0)
	k.pop()


# ---------------------------------------------------------------------------
# Gewachsener Sprungkristall
# Hauptprisma und drei schraeg austretende Tochterprismen sind jeweils
# geschlossen. Ihre Wurzeln stecken im Hauptprisma.
# ---------------------------------------------------------------------------

## Jede Facette besitzt eigene Vertices mit genau einer Flaechennormalen.
static func _facette(k: MeshKit, a: Vector3, b: Vector3,
		c: Vector3, innen: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - innen) < 0.0:
		n = -n
	k.tri(k.vert(a, n), k.vert(b, n), k.vert(c, n))


## Die beiden sechseckigen Schulterlinien liegen auf schraegen Ebenen.
## Die durchgehenden Laengskanten ergeben ebene, ungeteilte Lichtflaechen.
static func _prisma(k: MeshKit, umriss: PackedVector2Array,
		z0: float, z1: float, neigung0: Vector2, neigung1: Vector2,
		spitze0: Vector3, spitze1: Vector3) -> void:
	var vorn := PackedVector3Array()
	var hinten := PackedVector3Array()
	var innen := Vector3.ZERO

	for q: Vector2 in umriss:
		var a := Vector3(q.x, q.y, z0 + neigung0.dot(q))
		var b := Vector3(q.x, q.y, z1 + neigung1.dot(q))
		vorn.push_back(a)
		hinten.push_back(b)
		innen += a + b

	innen /= float(umriss.size() * 2)

	for i: int in umriss.size():
		var j := (i + 1) % umriss.size()
		var a := vorn[i]
		var b := vorn[j]
		var c := hinten[j]
		var d := hinten[i]
		var n := (b - a).cross(d - a).normalized()
		if n.dot(a - innen) < 0.0:
			n = -n

		k.quad(k.vert(a, n), k.vert(b, n),
			k.vert(c, n), k.vert(d, n))

		_facette(k, spitze0, a, b, innen)
		_facette(k, spitze1, d, c, innen)


static func _tochter(k: MeshKit, wurzel: Vector3, ende: Vector3,
		r: float, drehung: float) -> void:
	var achse := (ende - wurzel).normalized()
	var laenge := ende.distance_to(wurzel)
	var x := Vector3.UP.cross(achse).normalized()
	var y := achse.cross(x).normalized()
	var basis := Basis(x, y, achse)

	k.push_x(Transform3D(basis, wurzel))
	k.push(Vector3.ZERO, Vector3(0, 0, drehung))

	var umriss := PackedVector2Array([
		Vector2(0.98, 0.09) * r,
		Vector2(0.41, 0.89) * r,
		Vector2(-0.49, 0.76) * r,
		Vector2(-0.94, -0.12) * r,
		Vector2(-0.31, -0.93) * r,
		Vector2(0.63, -0.72) * r,
	])

	_prisma(k, umriss, laenge * 0.11, laenge * 0.72,
		Vector2(0.12, -0.08), Vector2(-0.34, 0.23),
		Vector3(-r * 0.12, r * 0.09, 0),
		Vector3(r * 0.17, -r * 0.13, laenge))

	k.pop()
	k.pop()


static func _kristall(k: MeshKit) -> void:
	k.mat(GLAS, 0.0, 0.075)

	# Ungleich lange Prismenflaechen und zwei gegeneinander versetzte Spitzen.
	_prisma(k, PackedVector2Array([
		Vector2(0.150, 0.019),
		Vector2(0.061, 0.150),
		Vector2(-0.088, 0.106),
		Vector2(-0.150, -0.027),
		Vector2(-0.045, -0.150),
		Vector2(0.099, -0.107),
	]), -0.276, 0.291,
		Vector2(0.31, -0.21), Vector2(-0.24, 0.29),
		Vector3(-0.032, 0.024, -0.450),
		Vector3(0.043, -0.017, 0.450))

	# Die seitlichen Auswuechse sitzen in den schmaleren Flanken.
	_tochter(k, Vector3(0.058, 0.057, -0.055),
		Vector3(0.125, 0.119, -0.327), 0.031, 18.0)
	_tochter(k, Vector3(-0.065, -0.048, -0.108),
		Vector3(-0.126, -0.113, 0.185), 0.034, -11.0)
	_tochter(k, Vector3(-0.052, 0.050, 0.110),
		Vector3(-0.116, 0.123, 0.302), 0.025, 37.0)


# ---------------------------------------------------------------------------
# Kristallbank
# Der flache Ruecken traegt die sechs offenen Federklammern, die Anzeigen
# und die hinter den Kristallen liegende optische Sammelschiene.
# Die Kupferringe und die Anschlussbuchse besitzen echte Innenwaende.
# ---------------------------------------------------------------------------

## Eine durchgehende U-Klammer in der XZ-Ebene.
## Leichter Einzug an beiden freien Enden, ohne den Einbauraum zu verengen.
static func _klammer(k: MeshKit, y: float, ersatz: bool) -> void:
	k.push(Vector3(0, y, -0.020), Vector3(90, 0, 0))

	var profil := PackedVector2Array([
		Vector2(-0.218, -0.163),
		Vector2(-0.218, 0.139),
		Vector2(-0.198, 0.201),
		Vector2(-0.166, 0.235),
		Vector2(0.166, 0.235),
		Vector2(0.198, 0.201),
		Vector2(0.218, 0.139),
		Vector2(0.218, -0.163),
		Vector2(0.198, -0.209),
		Vector2(0.165, -0.220),
		Vector2(0.165, -0.185),
		Vector2(0.181, -0.160),
		Vector2(0.181, 0.128),
		Vector2(0.163, 0.185),
		Vector2(-0.163, 0.185),
		Vector2(-0.181, 0.128),
		Vector2(-0.181, -0.160),
		Vector2(-0.165, -0.185),
		Vector2(-0.165, -0.220),
		Vector2(-0.198, -0.209),
	])

	k.mat(STAHL if ersatz else PETROL, 0.61, 0.49)
	k.extrude(profil, 0.058, 0.004, 18.0)
	k.pop()

	for s: float in [-1.0, 1.0]:
		# Elastische Auflage innen an der Feder.
		k.mat(GUMMI, 0.04, 0.82)
		k.box(Vector3(0.022, 0.046, 0.176), 0.004,
			Vector3(s * 0.174, y, -0.031))

		# Kupferne Endschuhe mit einer gefalteten Vorderkante.
		k.mat(KUPFER, 0.84, 0.38)
		k.box(Vector3(0.042, 0.069, 0.041), 0.005,
			Vector3(s * 0.185, y, -0.2295))

		k.mat(GRAPHIT, 0.65, 0.46)
		_scheibe(k, Vector3(s * 0.201, y, -0.143),
			Vector3.UP, 0.013, 0.075, 8)

		# Gelenk am hinteren Ende der Feder.
		k.mat(ALU, 0.79, 0.38)
		_scheibe(k, Vector3(s * 0.195, y, 0.117),
			Vector3.UP, 0.020, 0.078, 8)


static func _skala(k: MeshKit, index: int) -> void:
	k.mat(GRAPHIT, 0.62, 0.49)
	k.box(Vector3(0.353, 0.093, 0.035), 0.007,
		Vector3(0, -0.254, 0.1895))

	k.mat(CREME, 0.26, 0.56)
	k.box(Vector3(0.333, 0.076, 0.016), 0.004,
		Vector3(0, -0.254, 0.171))

	k.mat(DUNKEL, 0.32, 0.63)
	k.box(Vector3(0.264, 0.045, 0.012), 0.003,
		Vector3(0, -0.249, 0.166))

	var stand := 4
	if index == 1:
		stand = 2
	elif index == 2:
		stand = 0

	for i: int in 5:
		var x := float(i - 2) * 0.050
		var aktiv := i < stand

		k.mat(LICHT if aktiv else BLIND, 0.04, 0.22,
			0.82 if aktiv else 0.0)
		_scheibe(k, Vector3(x, -0.249, 0.160),
			Vector3.FORWARD, 0.015, 0.012, 8)

		k.mat(PETROL, 0.19, 0.54)
		var laenge := 0.008 if i % 2 == 0 else 0.005
		k.box(Vector3(0.004, laenge, 0.009), 0.0,
			Vector3(x, -0.282, 0.162))

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.78, 0.4)
		_scheibe(k, Vector3(s * 0.149, -0.254, 0.162),
			Vector3.FORWARD, 0.007, 0.011, 6)


static func _wiege(k: MeshKit, index: int) -> void:
	# Die senkrechte Innenplatte bleibt hinter z = 0.160.
	k.mat(GRAPHIT, 0.49, 0.55)
	k.box(Vector3(0.369, 0.508, 0.029), 0.008,
		Vector3(0, 0.050, 0.1915))

	k.mat(PETROL, 0.39, 0.56)
	k.box(Vector3(0.337, 0.476, 0.018), 0.006,
		Vector3(0, 0.050, 0.175))

	# Optischer Abnehmer mit dunkler Einfassung.
	k.mat(GUMMI, 0.06, 0.73)
	_huelse(k, Vector3(0, 0.050, 0.171), Vector3.FORWARD,
		0.076, 0.055, 0.019, 12)

	k.mat(GLAS, 0.02, 0.15, 0.19)
	_scheibe(k, Vector3(0, 0.050, 0.170), Vector3.FORWARD,
		0.057, 0.018, 12)

	for s: float in [-1.0, 1.0]:
		k.mat(PATINA, 0.42, 0.62)
		k.box(Vector3(0.015, 0.146, 0.013), 0.0,
			Vector3(s * 0.126, 0.050, 0.168))

	_klammer(k, -0.083, false)
	_klammer(k, 0.183, index == 2)
	_skala(k, index)


static func _sammelschiene(k: MeshKit) -> void:
	# Massiver Lichtleiter vor dem unteren Rand des Rueckens.
	k.mat(GLAS, 0.0, 0.13, 0.24)
	_scheibe(k, Vector3(-0.004, -0.385, 0.151),
		Vector3.RIGHT, 0.030, 1.396, 12)

	for x: float in [-0.672, -0.460, -0.230, 0.0, 0.230, 0.460, 0.661]:
		k.mat(PETROL, 0.53, 0.51)
		k.box(Vector3(0.071, 0.091, 0.066), 0.007,
			Vector3(x, -0.385, 0.190))

		k.mat(KUPFER, 0.85, 0.36)
		_huelse(k, Vector3(x, -0.385, 0.151),
			Vector3.RIGHT, 0.044, 0.028, 0.035, 10)

	# Geschlossener Blindabschluss links.
	k.mat(GRAPHIT, 0.71, 0.46)
	_scheibe(k, Vector3(-0.703, -0.385, 0.151),
		Vector3.RIGHT, 0.038, 0.026, 10, 0.003)


static func _anschluss(k: MeshKit) -> void:
	# Seitlich am freien Einbauraum vorbei zur frontseitigen Buchse.
	k.push(Vector3(0.700, -0.385, 0))

	k.mat(PETROL, 0.52, 0.49)
	k.box(Vector3(0.091, 0.103, 0.112), 0.010,
		Vector3(-0.005, 0, 0.153))

	k.mat(GLAS, 0.0, 0.14, 0.27)
	_scheibe(k, Vector3(0, 0, -0.038),
		Vector3.FORWARD, 0.030, 0.376, 12)

	k.mat(GRAPHIT, 0.65, 0.45)
	_huelse(k, Vector3(0, 0, 0.078), Vector3.FORWARD,
		0.043, 0.028, 0.058, 12)

	k.mat(KUPFER, 0.83, 0.35)
	_huelse(k, Vector3(0, 0, -0.137), Vector3.FORWARD,
		0.042, 0.028, 0.034, 12)

	k.mat(GUMMI, 0.05, 0.77)
	_huelse(k, Vector3(0, 0, -0.192), Vector3.FORWARD,
		0.043, 0.028, 0.061, 12)

	# Durchmesser 100 mm, offene Aufnahme vor der Lichtflaeche.
	k.mat(KUPFER, 0.84, 0.36)
	k.push_dir(Vector3(0, 0, -0.250), Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0.046, 0.000),
		Vector2(0.050, 0.004),
		Vector2(0.050, 0.043),
		Vector2(0.046, 0.049),
		Vector2(0.039, 0.049),
		Vector2(0.039, 0.026),
		Vector2(0.032, 0.021),
		Vector2(0.032, 0.000),
		Vector2(0.046, 0.000),
	]), 12, 23.0)
	k.pop()
	k.pop()


static func _fassung(k: MeshKit) -> void:
	# Ebene Montageflaeche bei +0.250.
	k.mat(PETROL, 0.48, 0.54)
	k.box(Vector3(1.500, 0.900, 0.050), 0.012,
		Vector3(0, 0, 0.225))

	# Randholme und die beiden schmalen Zwischenstege.
	for x: float in [-0.705, -0.230, 0.230, 0.705]:
		k.mat(GRAPHIT, 0.59, 0.52)
		k.box(Vector3(0.047, 0.679, 0.054), 0.006,
			Vector3(x, 0.041, 0.181))

		k.mat(PATINA, 0.43, 0.61)
		k.box(Vector3(0.023, 0.611, 0.021), 0.003,
			Vector3(x, 0.041, 0.151))

	for i: int in 3:
		var x := float(i - 1) * 0.460
		k.push(Vector3(x, 0, 0))
		_wiege(k, i)
		k.pop()

	# Abgesetzte obere Serviceblende.
	k.mat(CREME, 0.31, 0.54)
	k.box(Vector3(1.334, 0.093, 0.036), 0.007,
		Vector3(0, 0.382, 0.189))

	k.mat(DUNKEL, 0.38, 0.60)
	k.box(Vector3(0.359, 0.068, 0.014), 0.003,
		Vector3(0, 0.382, 0.170))

	_druck(k, Vector3(0, 0.382, 0.163), "ASTERION",
		0.041, 0.007, CREME)

	for s: float in [-1.0, 1.0]:
		_schraube(k, Vector3(s * 0.638, 0.382, 0.169),
			23.0 if s > 0.0 else -38.0)

		# Eingelassene parallele Kuehlschlitze in der Blende.
		for i: int in 5:
			k.mat(GRAPHIT, 0.42, 0.64)
			k.push(Vector3(s * (0.328 + i * 0.044), 0.382, 0.169),
				Vector3(0, 0, -18.0))
			k.box(Vector3(0.016, 0.045, 0.012), 0.0)
			k.pop()

	# Nachtraeglich aufgesetzte Reparaturlasche am linken Rand.
	k.mat(STAHL, 0.69, 0.54)
	k.box(Vector3(0.061, 0.139, 0.025), 0.004,
		Vector3(-0.705, 0.053, 0.137))

	for y: float in [0.010, 0.096]:
		_schraube(k, Vector3(-0.705, y, 0.123), 31.0)

	_sammelschiene(k)
	_anschluss(k)


# ---------------------------------------------------------------------------
# Glasleiter
# Der durchgehende Glasstab endet an beiden Montageebenen.
# Geschlossene Gummihuelsen greifen in das Glas, die hohlen Kupferschellen
# ueberdecken jeweils den mittleren Abschnitt der Gummihuelse.
# ---------------------------------------------------------------------------

static func _leiterschelle(k: MeshKit, z: float, mitte: bool) -> void:
	var breite := 0.082 if mitte else 0.064
	var h := breite * 0.5

	k.mat(GUMMI, 0.03, 0.81)
	_huelse(k, Vector3(0, 0, z), Vector3.BACK,
		0.043, 0.0285, breite + 0.022, 10)

	k.mat(KUPFER, 0.86, 0.35)
	k.push_dir(Vector3(0, 0, z), Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(0.054, -h),
		Vector2(0.060, -h + 0.006),
		Vector2(0.060, h - 0.006),
		Vector2(0.054, h),
		Vector2(0.040, h),
		Vector2(0.040, -h),
		Vector2(0.054, -h),
	]), 12, 26.0)
	k.pop()


static func _leiter(k: MeshKit) -> void:
	k.mat(GLAS, 0.0, 0.09, 0.17)
	_scheibe(k, Vector3.ZERO, Vector3.BACK, 0.030, 1.000, 16)

	_leiterschelle(k, -0.455, false)
	_leiterschelle(k, 0.000, true)
	_leiterschelle(k, 0.455, false)


# ---------------------------------------------------------------------------
# Sternkoordinatenkarte
# Der massive Kunststoffkern traegt Kontakte, Druck und Bahnrelief.
# Die geschlossene Klebelasche ueberbrueckt die beschaedigte obere Ecke.
# Kleine Kratzer und Kantenabrieb entstehen im Materialshader.
# ---------------------------------------------------------------------------

static func _bahn(k: MeshKit, p: Vector2, r: float,
		breite: float, n: int) -> void:
	k.mat(PETROL, 0.13, 0.56)
	k.push(Vector3(p.x, p.y, -0.0079))
	k.frame(MeshKit.ngon(r, n), MeshKit.ngon(r - breite, n), 0.0018)
	k.pop()


static func _karte(k: MeshKit) -> void:
	# 18 mm starker Kern, vorne zwei Millimeter fuer Praegung und Kontakte.
	k.mat(CREME, 0.08, 0.64)
	k.push(Vector3(0, 0, 0.001))
	k.extrude(PackedVector2Array([
		Vector2(-0.080, -0.104),
		Vector2(-0.074, -0.110),
		Vector2(0.074, -0.110),
		Vector2(0.080, -0.104),
		Vector2(0.080, 0.086),
		Vector2(0.056, 0.110),
		Vector2(-0.068, 0.110),
		Vector2(-0.080, 0.098),
	]), 0.018, 0.0018, 20.0)
	k.pop()

	# Durchgefaerbter, eingelassener Kennstreifen.
	k.mat(PETROL, 0.10, 0.54)
	k.box(Vector3(0.143, 0.032, 0.002), 0.0,
		Vector3(0, 0.065, -0.008))

	_druck(k, Vector3(0, 0.065, -0.009), "KURS",
		0.0175, 0.0015, CREME)

	# Zwei konzentrische, flach eingelegte Kreisbahnen.
	var ursprung := Vector2(0.002, -0.011)
	_bahn(k, ursprung, 0.042, 0.0017, 14)
	_bahn(k, ursprung, 0.024, 0.0015, 12)

	# Zentralstern sowie drei vermessene Positionen.
	k.mat(KUPFER, 0.69, 0.41)
	_scheibe(k, Vector3(ursprung.x, ursprung.y, -0.0086),
		Vector3.FORWARD, 0.0055, 0.0028, 8)

	for q: Vector2 in [
		Vector2(0.043, -0.011),
		Vector2(-0.0185, 0.0245),
		Vector2(0.002, -0.034),
	]:
		k.mat(DUNKEL, 0.21, 0.49)
		_scheibe(k, Vector3(q.x, q.y, -0.0087),
			Vector3.FORWARD, 0.0036, 0.0024, 6)

	# Separat eingesetzte, unterschiedlich lange Lesekontakte.
	k.mat(KUPFER, 0.83, 0.35)
	for i: int in 7:
		var x := float(i - 3) * 0.018
		var h := 0.027 if i == 0 or i == 6 else 0.022
		k.box(Vector3(0.012, h, 0.003), 0.0,
			Vector3(x, -0.105 + h * 0.5, -0.0085))

	# Vergilbter Klebeflicken ueber dem ausgebrochenen Kartenrand.
	k.mat(HARZ, 0.03, 0.72)
	k.push(Vector3(0, 0, -0.00835))
	k.extrude(PackedVector2Array([
		Vector2(-0.077, 0.087),
		Vector2(-0.070, 0.082),
		Vector2(-0.044, 0.104),
		Vector2(-0.046, 0.108),
		Vector2(-0.066, 0.108),
		Vector2(-0.077, 0.097),
	]), 0.0023, 0.0)
	k.pop()

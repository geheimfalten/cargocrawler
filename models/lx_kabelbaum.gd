extends RefCounted

## DESIGN
## Hinter der glatten Innenhaut liegt eine zweite, technische Ebene.
## Weiße Leichtbauprofile tragen die längs geführten Kabelschienen.
## Quertraversen verbinden die Schienen mit den Befestigungspunkten
## der Wand und halten die einzelnen Leitungen in getrennten Bahnen.
##
## An den Paneelecken sitzen flache Knotenboxen mit Steckverbindern.
## Vor den Steckern lassen kleine Schlaufen genügend Leitungslänge
## zum Herausziehen und Prüfen. Wartungsklappen öffnen zur Raumseite.
##
## Jedes Paneel ist ein eigenständiges Modell. Die Schnellverschlüsse
## bestehen aus separaten Körpern und reichen bis zur Montageebene.
## Hinter der abgenommenen Verkleidung bleibt der Kabelbaum vollständig.
## Die Kabelrinne besitzt zusätzlich eine offene Modellvariante.
##
## Maße intern in Millimetern, Ausgabe in Metern.
## Wandteile mit Ursprung Mitte Standfläche, Montagefläche bei +Z.
## Deckenpaneel mit Ursprung im geometrischen Mittelpunkt.
## Keine automatische Zentrierung. Keine externen Modellabhängigkeiten.
## Statisch ausgearbeitet, ohne ausgeführten Modellcheck.

const WEISS := Color("f4f4f0")
const ELFEN := Color("e8e4d8")
const GRAU := Color("c9ced0")
const CHROM := Color("d9dde0")
const TITAN := Color("859298")
const ALU := Color("b1bdc2")
const FUGE := Color("2a2f33")
const GUMMI := Color("374248")
const CLIP := Color("e0e6e5")
const STROM := Color("e8b43c")
const DATEN := Color("58b8c8")
const WASSER := Color("4a86c8")
const TREIBSTOFF := Color("c6483a")
const MASSE := Color("39965d")
const MASSERING := Color("e5d44f")
const LED := Color("76d9ed")
const LICHT := Color("fff3dc")
const GLAS := Color("b5d3d6")
const KONTAKT := Color("c9a45a")
const KERAMIK := Color("dce5e4")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const ADERN := [
	STROM, STROM, MASSE, DATEN, DATEN, WASSER,
]

const ADERRADIEN := [
	5.5, 5.5, 5.0, 3.5, 3.5, 7.0,
]

const ADERX := [
	-44.0, -27.0, -10.0, 6.0, 20.0, 39.0,
]


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_paneel_wand",
		"lx_paneel_wand_klein",
		"lx_paneel_decke",
		"lx_paneel_boden",
		"lx_paneel_sockel",
		"lx_kabelbaum_wand",
		"lx_kabelbaum_decke",
		"lx_kabelbaum_boden",
		"lx_kabelbaum_ecke",
		"lx_kabelkanal_sleek",
		"lx_kabelkanal_sleek_offen",
		"lx_knotenbox",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)

	match id:
		"lx_paneel_wand":
			_paneel_wand(k)
		"lx_paneel_wand_klein":
			_paneel_klein(k)
		"lx_paneel_decke":
			_paneel_decke(k)
		"lx_paneel_boden":
			_paneel_boden(k)
		"lx_paneel_sockel":
			_sockel(k)
		"lx_kabelbaum_wand":
			_kabelbaum_wand(k)
		"lx_kabelbaum_decke":
			_kabelbaum_decke(k)
		"lx_kabelbaum_boden":
			_kabelbaum_boden(k)
		"lx_kabelbaum_ecke":
			_kabelbaum_ecke(k)
		"lx_kabelkanal_sleek":
			_kanal(k, true)
		"lx_kabelkanal_sleek_offen":
			_kanal(k, false)
		"lx_knotenbox":
			_knotenbox(k)
		_:
			push_error("Unbekanntes Kabelbaumteil: " + id)

	k.pop()
	return k


# ---------------------------------------------------------------------------
# Werkstoffe und Grundkörper
# ---------------------------------------------------------------------------

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [WEISS, ELFEN, GRAU, CLIP, KERAMIK]:
		k.mat(c, 0.14, 0.31)
	elif c in [CHROM, TITAN, ALU, KONTAKT]:
		k.mat(c, 0.82, 0.31)
	elif c in [STROM, DATEN, WASSER, TREIBSTOFF, MASSE, MASSERING]:
		k.mat(c, 0.025, 0.59)
	elif c == LED:
		k.mat(c, 0.04, 0.22, 0.64)
	elif c == LICHT:
		k.mat(c, 0.03, 0.23, 0.83)
	elif c == GLAS:
		k.mat(c, 0.19, 0.16)
	elif c == GUMMI:
		k.mat(c, 0.025, 0.79)
	else:
		k.mat(c, 0.16, 0.54)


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
	achse: Vector3,
	r: float,
	h: float,
	c: Color,
	n := 12,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color,
	n := 8
) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return

	_rad(k, (a + b) * 0.5, d, r, d.length(), c, n)


static func _huelse(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	ra: float,
	ri: float,
	h: float,
	c: Color,
	n := 14
) -> void:
	var t := h * 0.5
	var profil := PackedVector2Array([
		Vector2(ra, -t),
		Vector2(ra, t),
		Vector2(ri, t),
		Vector2(ri, -t),
		Vector2(ra, -t),
	])

	_stoff(k, c)
	k.push_dir(p, achse)
	k.lathe(profil, n, 35.0)
	k.pop()


static func _rohr(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	wand: float,
	c: Color,
	n := 14
) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return

	_huelse(k, (a + b) * 0.5, d, r, r - wand, d.length(), c, n)


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	draht: float,
	c: Color,
	n := 16,
	m := 6
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _rahmen(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	t: float,
	rand: float,
	radius: float,
	c: Color
) -> void:
	_stoff(k, c)
	k.push(p)
	k.frame(
		MeshKit.round_rect(w, h, radius, 4),
		MeshKit.round_rect(
			w - rand * 2,
			h - rand * 2,
			maxf(1.0, radius - rand),
			4
		),
		t
	)
	k.pop()


static func _schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r := 5.0
) -> void:
	var d := normal.normalized()
	_rad(k, p + d, d, r * 1.28, 4.0, TITAN, 9)
	_rad(k, p + d * 3.5, d, r, 5.0, CHROM, 8, 0.7)


## Geschlossene Einzelader mit runden Bögen.
static func _ader(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 8
) -> void:
	if punkte.size() < 2:
		return

	_stoff(k, c)
	k.tube(punkte, r, n, true)


## Leitet eine Ader über einen geglätteten rechtwinkligen Abzweig.
## Die Einlauf- und Auslaufstrecken bleiben gerade.
static func _bogen(
	k: MeshKit,
	a: Vector3,
	ecke: Vector3,
	b: Vector3,
	radius: float,
	r: float,
	c: Color
) -> void:
	var ein := (ecke - a).normalized()
	var aus := (b - ecke).normalized()

	var rr := minf(radius,
		minf(a.distance_to(ecke), ecke.distance_to(b)) * 0.8)

	if rr < 1.0:
		_stab(k, a, b, r, c)
		return

	var anfang := ecke - ein * rr
	var mitte := anfang + aus * rr
	var punkte := PackedVector3Array([a])

	for i: int in 7:
		var winkel := PI * 0.5 * float(i) / 6.0
		punkte.push_back(mitte - aus * cos(winkel) * rr
			+ ein * sin(winkel) * rr)

	punkte.push_back(b)
	_ader(k, punkte, r, c)


## Kurze, flache Reserveschlaufe zwischen Reihe und Steckverbinder.
static func _reserve(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	quer: Vector3,
	auslenkung: float,
	r: float,
	c: Color
) -> void:
	var punkte := PackedVector3Array()

	for i: int in 13:
		var t := float(i) / 12.0
		var schub := sin(t * PI) * sin(t * PI)
		punkte.push_back(a.lerp(b, t) + quer * schub * auslenkung)

	_ader(k, punkte, r, c)


static func _massezeichen(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r := 5.0
) -> void:
	for i: int in 3:
		_huelse(k, p + achse.normalized() * (i * 13.0 - 13.0),
			achse, r + 0.8, r - 1.0, 7, MASSERING, 8)


# ---------------------------------------------------------------------------
# Demontierbare Paneele
# ---------------------------------------------------------------------------

## Vierteldrehverschluss entlang der lokalen Z-Achse.
## Die schmale Spindel bildet die Verbindung zur Montagefläche.
## Der Kopf trägt einen eingelassen wirkenden dunklen Drehschlitz.
static func _verschluss(
	k: MeshKit,
	x: float,
	y: float,
	vorne: float,
	hinten: float,
	winkel := 0.0
) -> void:
	var mitte := (vorne + hinten) * 0.5
	var tiefe := hinten - vorne

	_rad(k, Vector3(x, y, mitte + 1),
		Z, 5.0, tiefe - 6, TITAN, 10)

	_rad(k, Vector3(x, y, vorne + 6),
		Z, 14, 10, GRAU, 14, 1)
	_rad(k, Vector3(x, y, vorne + 3.5),
		Z, 10.5, 5, CHROM, 12, 0.8)

	_b(k, Vector3(x, y, vorne + 0.75),
		Vector3(14, 2.8, 1.5), FUGE, 0,
		Vector3(0, 0, winkel))

	_b(k, Vector3(x, y, hinten - 4),
		Vector3(31, 10, 8), TITAN, 2,
		Vector3(0, 0, winkel + 90))


## Federclip mit getrennter Zunge und zwei kleinen Rastnasen.
static func _schnapper(
	k: MeshKit,
	x: float,
	y: float,
	vorne: float,
	hinten: float,
	s: float
) -> void:
	var t := hinten - vorne

	_b(k, Vector3(x, y, vorne + 8),
		Vector3(34, 57, 14), GRAU, 2)

	_b(k, Vector3(x, y, vorne + t * 0.5),
		Vector3(9, 41, t - 10), TITAN, 1)

	_b(k, Vector3(x + s * 7, y, hinten - 6),
		Vector3(22, 39, 12), CHROM, 2)

	for dy: float in [-13.0, 13.0]:
		_b(k, Vector3(x + s * 13, y + dy, hinten - 8),
			Vector3(12, 11, 12), CLIP, 1)

	_b(k, Vector3(x, y, vorne + 0.9),
		Vector3(19, 30, 1.8), ELFEN, 0.5)


static func _paneelrand(
	k: MeshKit,
	w: float,
	h: float,
	vorne: float
) -> void:
	# Die vier gefalteten Ränder enden vor den Wandhaltern.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (w * 0.5 - 8), h * 0.5, vorne + 15),
			Vector3(12, h - 8, 25), ELFEN, 2)

		_b(k, Vector3(0, h * 0.5 + s * (h * 0.5 - 8), vorne + 15),
			Vector3(w - 18, 12, 25), ELFEN, 2)


static func _paneel_wand(k: MeshKit) -> void:
	# Drei breite Außenbleche und zwei schmale, echte Lichtausschnitte.
	_b(k, Vector3(0, 1200, -22),
		Vector3(1200, 1330, 10), WEISS, 3)

	_b(k, Vector3(0, 238, -22),
		Vector3(1200, 476, 10), WEISS, 3)

	_b(k, Vector3(0, 2162, -22),
		Vector3(1200, 476, 10), WEISS, 3)

	for y: float in [505.5, 1894.5]:
		for s: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 520, y, -22),
				Vector3(160, 71, 10), WEISS, 2)

		# Zurückgesetzter Rahmen lässt das Lampenfeld offen.
		_rahmen(k, Vector3(0, y, -16),
			900, 75, 12, 10, 22, GRAU)

		_b(k, Vector3(0, y + 32, -20),
			Vector3(891, 7, 11), CHROM, 1)

	_paneelrand(k, 1200, 2400, -26)

	# Rückseitige Rippen gehören zur abnehmbaren Verkleidung.
	for x: float in [-391.0, 391.0]:
		for q: Vector2 in [
			Vector2(12, 470),
			Vector2(541, 1859),
			Vector2(1930, 2388),
		]:
			_b(k, Vector3(x, (q.x + q.y) * 0.5, -11),
				Vector3(12, q.y - q.x, 20), GRAU, 2)

	for y: float in [233.0, 1200.0, 2167.0]:
		_b(k, Vector3(0, y, -10),
			Vector3(1166, 12, 23), ELFEN, 2)

	# Bündige Schattenfugen.
	for x: float in [-548.0, 548.0]:
		_b(k, Vector3(x, 1200, -27.5),
			Vector3(4, 2350, 3), FUGE, 0.5)

	for y: float in [780.0, 1620.0]:
		_b(k, Vector3(0, y, -27),
			Vector3(1089, 3, 3), GRAU, 0.5)

	for s: float in [-1.0, 1.0]:
		for y: float in [116.0, 1200.0, 2284.0]:
			_schnapper(k, s * 573, y, -30, 30, s)


static func _paneel_klein(k: MeshKit) -> void:
	# Aussparung der Griffmulde zwischen den vier Deckblechen.
	_b(k, Vector3(0, 420, -22),
		Vector3(600, 840, 10), WEISS, 3)

	_b(k, Vector3(0, 1070, -22),
		Vector3(600, 260, 10), WEISS, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 221, 890, -22),
			Vector3(158, 111, 10), WEISS, 2)

	_rahmen(k, Vector3(0, 890, -21),
		299, 112, 14, 11, 29, GRAU)

	# Die Griffmulde ist hinten geschlossen.
	_b(k, Vector3(0, 890, 5),
		Vector3(279, 94, 10), TITAN, 3)

	for y: float in [847.0, 933.0]:
		_b(k, Vector3(0, y, -6),
			Vector3(284, 10, 32), GRAU, 2)

	for x: float in [-137.0, 137.0]:
		_b(k, Vector3(x, 890, -6),
			Vector3(10, 94, 32), GRAU, 2)

	_b(k, Vector3(0, 923, -22),
		Vector3(252, 19, 14), CHROM, 3)

	_paneelrand(k, 600, 1200, -26)

	for x: float in [-192.0, 192.0]:
		_b(k, Vector3(x, 600, -11),
			Vector3(11, 1140, 21), GRAU, 1)

	_b(k, Vector3(0, 600, -12),
		Vector3(580, 16, 19), ELFEN, 2)

	_b(k, Vector3(0, 140, -27),
		Vector3(510, 4, 3), GRAU, 0.5)

	for s: float in [-1.0, 1.0]:
		for y: float in [54.0, 1146.0]:
			_verschluss(k, s * 250, y, -30, 30,
				45.0 if s > 0 else -45.0)


static func _paneel_decke(k: MeshKit) -> void:
	# Lokales -Z zeigt nach der Drehung zum Kabinenboden.
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))

	_b(k, Vector3(0, -805, -22),
		Vector3(1200, 790, 10), WEISS, 3)
	_b(k, Vector3(0, 805, -22),
		Vector3(1200, 790, 10), WEISS, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 472, 0, -22),
			Vector3(256, 831, 10), WEISS, 3)

	_rahmen(k, Vector3(0, 0, -19),
		711, 842, 16, 19, 58, GRAU)

	_rahmen(k, Vector3(0, 0, -12),
		697, 829, 24, 13, 51, ELFEN)

	# Die Öffnung bleibt frei für eine separate Leuchte.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 586, 0, -9),
			Vector3(20, 2390, 28), ELFEN, 2)
		_b(k, Vector3(0, s * 1186, -9),
			Vector3(1170, 20, 28), ELFEN, 2)

		_b(k, Vector3(s * 396, 0, -11),
			Vector3(12, 2370, 20), GRAU, 2)

		for y: float in [-713.0, 713.0]:
			_b(k, Vector3(0, y, -10),
				Vector3(1168, 12, 22), GRAU, 2)

		_b(k, Vector3(s * 518, 0, -27),
			Vector3(4, 2290, 3), FUGE, 0.5)

		for y: float in [-1100.0, 0.0, 1100.0]:
			_schnapper(k, s * 565, y, -30, 30, s)

	k.pop()


static func _paneel_boden(k: MeshKit) -> void:
	# Lokales -Z zeigt nach oben.
	k.push(Vector3(0, 25, 0), Vector3(90, 0, 0))

	_b(k, Vector3(0, 0, -8),
		Vector3(1200, 1200, 12), GRAU, 4)

	_rahmen(k, Vector3(0, 0, -16),
		1200, 1200, 12, 47, 42, CHROM)

	_b(k, Vector3(0, 0, -18),
		Vector3(1118, 1118, 12), GUMMI, 4)

	# Schlanke, rutschhemmende Einzelrippen.
	for i: int in 23:
		var y := -506.0 + i * 46
		_b(k, Vector3(0, y, -23.5),
			Vector3(1040, 8, 3), TITAN, 1)

	for i: int in 5:
		var d := -465.0 + i * 232.5
		_b(k, Vector3(d, 0, 4),
			Vector3(17, 1160, 20), ALU, 2)
		_b(k, Vector3(0, d, 4),
			Vector3(1160, 17, 20), ALU, 2)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_verschluss(k, s * 574, t * 574, -25, 25, 0)

	k.pop()


static func _sockel(k: MeshKit) -> void:
	_b(k, Vector3(0, 100, -22),
		Vector3(2400, 200, 10), WEISS, 3)

	for y: float in [8.0, 192.0]:
		_b(k, Vector3(0, y, -11),
			Vector3(2390, 12, 28), ELFEN, 2)

	_b(k, Vector3(0, 37, -27),
		Vector3(2370, 9, 4), FUGE, 1)

	_b(k, Vector3(0, 163, -27),
		Vector3(2370, 5, 4), CHROM, 1)

	for x: float in [-1150.0, -690.0, -230.0, 230.0, 690.0, 1150.0]:
		_b(k, Vector3(x, 100, -10),
			Vector3(19, 185, 23), GRAU, 2)
		_schnapper(k, x, 100, -30, 30, signf(x))


# ---------------------------------------------------------------------------
# Leichtbauprofile, Quertraversen und Leitungshalter
# ---------------------------------------------------------------------------

## C-Schiene längs der lokalen Y-Achse.
## Die Öffnung zeigt zur Raumseite -Z.
static func _schiene(
	k: MeshKit,
	x: float,
	y: float,
	z: float,
	laenge: float,
	w := 132.0
) -> void:
	_b(k, Vector3(x, y, z + 15),
		Vector3(w, laenge, 8), GRAU, 1)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(x + s * (w * 0.5 - 4), y, z),
			Vector3(8, laenge, 37), ALU, 1)

		_b(k, Vector3(x + s * (w * 0.5 - 10), y, z - 16),
			Vector3(19, laenge, 7), GRAU, 1)


static func _traverse(
	k: MeshKit,
	y: float,
	breite: float,
	hinten: float,
	vorne: float
) -> void:
	_b(k, Vector3(0, y, hinten - 4),
		Vector3(breite, 53, 8), GRAU, 1)

	var tiefe := hinten - vorne

	for dy: float in [-22.0, 22.0]:
		_b(k, Vector3(0, y + dy, hinten - tiefe * 0.5),
			Vector3(breite - 14, 8, tiefe), ALU, 1)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * (breite * 0.5 - 24), y, hinten - 8),
			Vector3(48, 75, 16), ELFEN, 2)

		_schraube(k,
			Vector3(s * (breite * 0.5 - 24), y, hinten - 16), V)


## Die Querbrücke umfasst die Adern von vorn.
## Die beiden Füße greifen in die Schienenwangen.
static func _clip(
	k: MeshKit,
	x: float,
	y: float,
	z: float,
	w := 132.0
) -> void:
	_b(k, Vector3(x, y, z - 7),
		Vector3(w + 12, 19, 8), CLIP, 1.5)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(x + s * (w * 0.5 - 1), y, z + 4),
			Vector3(14, 21, 29), GRAU, 1)

		_b(k, Vector3(x + s * (w * 0.5 - 7), y, z + 16),
			Vector3(20, 19, 8), TITAN, 1)

	_b(k, Vector3(x + 24, y, z - 12),
		Vector3(19, 24, 8), WEISS, 1)


## Kabelbinder als geschlossener flacher Rahmen.
static func _binder(
	k: MeshKit,
	p: Vector3,
	breite := 107.0,
	hoehe := 19.0
) -> void:
	k.push(p, Vector3(90, 0, 0))
	_rahmen(k, Vector3.ZERO,
		breite, hoehe, 10, 4, 8, FUGE)
	_b(k, Vector3(breite * 0.5 - 7, 0, 0),
		Vector3(15, hoehe + 3, 14), TITAN, 1)
	k.pop()


static func _sechs_adern(
	k: MeshKit,
	x: float,
	y0: float,
	y1: float,
	z: float
) -> void:
	for i: int in 6:
		var px := x + float(ADERX[i])
		var r := float(ADERRADIEN[i])
		var c: Color = ADERN[i]

		_stab(k, Vector3(px, y0, z),
			Vector3(px, y1, z), r, c, 8)

		if i == 2:
			for t: float in [0.19, 0.51, 0.84]:
				_massezeichen(k,
					Vector3(px, lerpf(y0, y1, t), z), Y, r)


static func _strang(
	k: MeshKit,
	x: float,
	y0: float,
	y1: float,
	z: float,
	anzahl: int
) -> void:
	var laenge := y1 - y0

	_schiene(k, x, (y0 + y1) * 0.5,
		z, laenge, 132)

	_sechs_adern(k, x, y0, y1, z)

	for i: int in anzahl:
		var t := (float(i) + 0.5) / float(anzahl)
		var y := lerpf(y0, y1, t)
		_clip(k, x, y, z)

		if i % 2 == 0:
			_binder(k, Vector3(x, y + 51, z))


## Steckgehäuse mit sichtbarer Überwurfmutter und Kontaktfläche.
## Lokale Y-Achse folgt der Steckrichtung.
static func _stecker(
	k: MeshKit,
	p: Vector3,
	richtung: Vector3,
	c: Color,
	gross := false
) -> void:
	var r := 13.0 if gross else 9.0
	var d := richtung.normalized()

	_rad(k, p - d * 15, d,
		r * 0.85, 24, GUMMI, 10)

	_rad(k, p, d, r * 1.30, 20, c, 10, 1)
	_rad(k, p + d * 13, d,
		r * 1.39, 12, TITAN, 10)

	_huelse(k, p + d * 23, d,
		r * 1.13, r * 0.77, 15, CHROM, 10)

	_rad(k, p + d * 21, d,
		r * 0.78, 12, FUGE, 10)

	_rad(k, p + d * 27, d,
		r * 0.32, 7, KONTAKT, 8)


# ---------------------------------------------------------------------------
# Verteiler und Einzelsteckdosen
# ---------------------------------------------------------------------------

## Verteiler mit acht Steckplätzen an der Vorderseite.
## Maße 300 x 300 x 120. Lokaler Mittelpunkt bei (0, 0, 0).
static func _box_acht(k: MeshKit, offen: bool) -> void:
	# Grundplatte, Rückwand und vier einzelne Gehäusekanten.
	_b(k, Vector3(0, 0, 55),
		Vector3(300, 300, 10), GRAU, 3)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 145, 0, 15),
			Vector3(10, 300, 82), WEISS, 2)
		_b(k, Vector3(0, s * 145, 15),
			Vector3(286, 10, 82), ELFEN, 2)

		for t: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 126, t * 126, 16),
				Vector3(29, 29, 79), GRAU, 3)

	# Getrennte Anschlussblöcke.
	for i: int in 8:
		var x := -99.0 + float(i % 4) * 66
		var y := -42.0 if i < 4 else 42.0
		var c: Color = [
			STROM, STROM, MASSE, DATEN,
			DATEN, WASSER, WASSER, TREIBSTOFF,
		][i]

		_b(k, Vector3(x, y, 29),
			Vector3(54, 57, 52), KERAMIK, 3)

		_rad(k, Vector3(x, y, -3),
			Z, 22, 24, c, 12, 1)
		_huelse(k, Vector3(x, y, -20),
			Z, 20, 14, 23, TITAN, 12)
		_rad(k, Vector3(x, y, -17),
			Z, 14, 15, FUGE, 12)

		for dx: float in [-5.0, 5.0]:
			_rad(k, Vector3(x + dx, y, -25),
				Z, 2.5, 13, KONTAKT, 7)

	# Zurückgesetzte Steckfeldplatte mit acht offenen Buchsen.
	for y: float in [-90.0, 0.0, 90.0]:
		_b(k, Vector3(0, y, -12),
			Vector3(283, 17, 16), GRAU, 2)

	for i: int in 5:
		var x := -132.0 + i * 66
		_b(k, Vector3(x, 0, -12),
			Vector3(12, 177, 16), WEISS, 2)

	_b(k, Vector3(0, 117, -23),
		Vector3(265, 33, 17), FUGE, 3)

	_b(k, Vector3(-67, 117, -34),
		Vector3(79, 10, 8), LED, 2)

	for x: float in [43.0, 66.0, 89.0]:
		_rad(k, Vector3(x, 117, -34),
			Z, 5.5, 8, LED, 8)

	# Scharnierrollen tragen die eigenständige Serviceklappe.
	for x: float in [-84.0, 84.0]:
		_rad(k, Vector3(x, -118, -31),
			X, 10, 84, CHROM, 10)

	if offen:
		_b(k, Vector3(0, -132, -42),
			Vector3(254, 27, 24), WEISS, 3)
	else:
		_rahmen(k, Vector3(0, -8, -39),
			286, 231, 12, 15, 21, WEISS)
		_b(k, Vector3(0, -8, -42),
			Vector3(260, 205, 4), GLAS, 1)

		for x: float in [-116.0, 116.0]:
			_verschluss(k, x, 93, -60, -19, 0)

	# Zwei Kabeldurchführungen in den Seitenwänden.
	for s: float in [-1.0, 1.0]:
		_rad(k, Vector3(s * 133, -82, 23),
			X, 23, 33, GUMMI, 12)
		_huelse(k, Vector3(s * 138, -82, 23),
			X, 26, 18, 21, ALU, 12)


static func _knotenbox(k: MeshKit) -> void:
	k.push(Vector3(0, 150, 0))
	_box_acht(k, false)
	k.pop()


static func _dose(
	k: MeshKit,
	p: Vector3,
	c: Color
) -> void:
	k.push(p)

	_b(k, Vector3(0, 0, 23),
		Vector3(127, 163, 12), GRAU, 2)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 58, 0, 1),
			Vector3(10, 155, 48), WEISS, 2)

		_b(k, Vector3(0, s * 76, 1),
			Vector3(119, 10, 48), ELFEN, 2)

	_b(k, Vector3(0, 0, -22),
		Vector3(119, 151, 10), WEISS, 3)

	_rad(k, Vector3(0, 0, -31),
		Z, 38, 21, c, 12, 2)
	_huelse(k, Vector3(0, 0, -43),
		Z, 31, 22, 20, TITAN, 12)
	_rad(k, Vector3(0, 0, -39),
		Z, 22, 13, FUGE, 12)

	for x: float in [-8.0, 8.0]:
		_rad(k, Vector3(x, 0, -48),
			Z, 3, 12, KONTAKT, 8)

	_b(k, Vector3(0, 57, -29),
		Vector3(43, 7, 6), LED, 1)

	for y: float in [-56.0, 56.0]:
		_schraube(k, Vector3(39, y, -27), V, 4)

	k.pop()


# ---------------------------------------------------------------------------
# Wandkabelbaum
# ---------------------------------------------------------------------------

static func _wandabzweig(
	k: MeshKit,
	s: float,
	y: float,
	x0: float,
	farben: Array
) -> void:
	var ziel_x := s * 510.0
	var rail_x := (x0 + ziel_x) * 0.5
	var lang := absf(ziel_x - x0)

	# Querprofil auf der vom Hauptstrang abgewandten Ebene.
	_b(k, Vector3(rail_x, y, 9),
		Vector3(lang + 70, 103, 9), GRAU, 1)

	for dy: float in [-48.0, 48.0]:
		_b(k, Vector3(rail_x, y + dy, -6),
			Vector3(lang + 70, 9, 38), ALU, 1)

	for i: int in 3:
		var dy := -18.0 + i * 18
		var c: Color = farben[i]
		var r := 6.0 if c == WASSER else 4.5

		var a := Vector3(x0, y + 111 + i * 15, -12)
		var ecke := Vector3(x0, y + dy, -12)
		var b := Vector3(ziel_x - s * 51, y + dy, -12)

		_bogen(k, a, ecke, b, 48.0 + i * 9.0, r, c)

		_stecker(k, b + X * s * 9, X * s, c)

		if c == MASSE:
			_massezeichen(k, Vector3(rail_x, y + dy, -12), X, r)

	for t: float in [0.32, 0.70]:
		var x := lerpf(x0, ziel_x, t)

		_b(k, Vector3(x, y, -18),
			Vector3(18, 109, 9), CLIP, 1)

		for dy: float in [-46.0, 46.0]:
			_b(k, Vector3(x, y + dy, -4),
				Vector3(20, 13, 35), GRAU, 1)

	_b(k, Vector3(ziel_x, y, 31),
		Vector3(144, 182, 59), GRAU, 3)

	_dose(k, Vector3(ziel_x, y, -11), farben[0])


static func _kabelbaum_wand(k: MeshKit) -> void:
	for y: float in [48.0, 505.0, 918.0, 1200.0, 1600.0, 1895.0, 2352.0]:
		_traverse(k, y, 1200, 70, 16)

	# Hauptschiene und die sechs getrennten Adern.
	_strang(k, -160, 0, 2400, 0, 10)

	# Zweite schmale Tragschiene zur Befestigung der Dosen.
	_schiene(k, 415, 1200, 0, 2390, 72)

	# Verteiler mit seitlich eingeführtem Hauptstrang.
	_b(k, Vector3(54, 1196, 37),
		Vector3(336, 351, 35), ALU, 4)

	k.push(Vector3(54, 1196, -10))
	_box_acht(k, true)
	k.pop()

	# Zuleitung zur Box mit einzeln geführten Reserveschlaufen.
	for i: int in 6:
		var x := -160.0 + float(ADERX[i])
		var y := 1310.0 - i * 36.0
		var r := float(ADERRADIEN[i])
		var c: Color = ADERN[i]

		var a := Vector3(x, y + 82, 0)
		var b := Vector3(-91, y, -15)

		var punkte := PackedVector3Array([
			a,
			a + Vector3(0, -20, -8),
			Vector3(x - 19, y + 38, -27),
			Vector3(x - 23, y + 14, -34),
			Vector3(x - 9, y - 5, -35),
			Vector3(x + 15, y - 9, -31),
			b,
		])

		_ader(k, punkte, r, c)
		_rad(k, b, X, r + 3, 23, GUMMI, 9)

	_wandabzweig(k, -1, 505, -185,
		[STROM, MASSE, DATEN])

	_wandabzweig(k, 1, 1895, -139,
		[DATEN, STROM, WASSER])

	# Flache Leitungen zu den beiden Leuchtstreifenausschnitten.
	for y: float in [505.0, 1895.0]:
		_b(k, Vector3(0, y, -34),
			Vector3(879, 41, 12), GRAU, 2)

		_b(k, Vector3(0, y, -42),
			Vector3(846, 29, 8), LICHT, 2)

		for x: float in [-375.0, 375.0]:
			_b(k, Vector3(x, y, -8),
				Vector3(34, 64, 56), TITAN, 2)
			_schraube(k, Vector3(x, y, -39), V)

		_reserve(k, Vector3(-160, y + 93, 0),
			Vector3(-109, y, -34), X, 45, 4, STROM)

	# Steckenden an beiden Feldgrenzen.
	for i: int in 6:
		var x := -160.0 + float(ADERX[i])
		var c: Color = ADERN[i]

		_stecker(k, Vector3(x, 31, 0), -Y, c)
		_stecker(k, Vector3(x, 2369, 0), Y, c)


# ---------------------------------------------------------------------------
# Deckenkabelbaum
# ---------------------------------------------------------------------------

static func _kabelbaum_decke(k: MeshKit) -> void:
	# Die Träger laufen in Z-Richtung. Sichtseite nach unten.
	k.push(Vector3(0, 70, 0), Vector3(-90, 0, 0))

	for y: float in [-1150.0, -740.0, -410.0, 0.0, 410.0, 740.0, 1150.0]:
		_traverse(k, y, 1200, 70, 18)

	for s: float in [-1.0, 1.0]:
		var x := s * 417

		_strang(k, x, -1200, 1200, 0, 9)

		for i: int in 6:
			var px := x + float(ADERX[i])
			var c: Color = ADERN[i]
			_stecker(k, Vector3(px, -1169, 0), -Y, c)
			_stecker(k, Vector3(px, 1169, 0), Y, c)

		# Seitlich zugänglicher Lampenstecker.
		for y: float in [-324.0, 324.0]:
			var ziel := Vector3(s * 245, y, -35)

			_b(k, ziel + Vector3(0, 0, 35),
				Vector3(122, 91, 77), GRAU, 3)
			_b(k, ziel + V * 5,
				Vector3(108, 78, 29), WEISS, 3)

			for i: int in 3:
				var dy := -19.0 + i * 19
				var c: Color = [STROM, MASSE, DATEN][i]
				var a := Vector3(x - s * (30 + i * 13), y + 103, 0)
				var e := Vector3(a.x, y + dy, -13)
				var b := Vector3(ziel.x + s * 42, y + dy, -18)

				_bogen(k, a, e, b, 45, 4.5, c)

				_rad(k, Vector3(ziel.x, y + dy, -51),
					Z, 8, 28, c, 10)
				_rad(k, Vector3(ziel.x, y + dy, -65),
					Z, 4, 10, KONTAKT, 8)

			_b(k, Vector3(ziel.x + s * 90, y, 11),
				Vector3(182, 24, 16), ALU, 2)

	# Getrennte Querverbinder mit abgerundeten Übergängen.
	for y: float in [-720.0, 720.0]:
		_b(k, Vector3(0, y, 6),
			Vector3(849, 90, 10), GRAU, 1)

		for j: int in 4:
			var dy := -24.0 + j * 16
			var c: Color = [STROM, MASSE, DATEN, DATEN][j]
			var punkte := PackedVector3Array([
				Vector3(-417 + j * 14, y + 77, 0),
				Vector3(-417 + j * 14, y + 44, -9),
				Vector3(-407 + j * 14, y + 19, -15),
				Vector3(-383 + j * 14, y + dy, -20),
				Vector3(355 + j * 14, y + dy, -20),
				Vector3(379 + j * 14, y + 19, -15),
				Vector3(390 + j * 14, y + 45, -9),
				Vector3(390 + j * 14, y + 79, 0),
			])

			_ader(k, punkte, 4, c)

		for x: float in [-248.0, 0.0, 248.0]:
			_b(k, Vector3(x, y, -24),
				Vector3(18, 87, 8), CLIP, 1)

			for dy: float in [-39.0, 39.0]:
				_b(k, Vector3(x, y + dy, -10),
					Vector3(18, 10, 39), TITAN, 1)

	k.pop()


# ---------------------------------------------------------------------------
# Bodenkabelbaum mit Treibstoffleitung
# ---------------------------------------------------------------------------

static func _kabelbaum_boden(k: MeshKit) -> void:
	# Wartungszugang von oben.
	k.push(Vector3(0, 60, 0), Vector3(90, 0, 0))

	for y: float in [-550.0, -265.0, 0.0, 265.0, 550.0]:
		_traverse(k, y, 1200, 60, 17)

	_strang(k, -260, -600, 600, 0, 6)

	# Zweiter Datenstrang auf eigenem schmalem Profil.
	_schiene(k, -44, 0, 0, 1200, 79)

	for i: int in 4:
		var x := -65.0 + i * 14
		_stab(k, Vector3(x, -600, 0),
			Vector3(x, 600, 0), 4, DATEN, 8)

	for y: float in [-475.0, -158.0, 158.0, 475.0]:
		_clip(k, -44, y, 0, 79)

	# Redundante Wasserleitung mit eigenen Klemmstücken.
	_rohr(k, Vector3(114, -600, -3),
		Vector3(114, 600, -3), 15, 3, WASSER, 12)

	# Hohles Metallrohr mit roten Kennringen und lösbaren Muffen.
	_rohr(k, Vector3(319, -600, -9),
		Vector3(319, 600, -9), 27, 4, TITAN, 16)

	for y: float in [-540.0, -314.0, 0.0, 314.0, 540.0]:
		_huelse(k, Vector3(319, y, -9),
			Y, 30, 25, 63, TREIBSTOFF, 14)

	for y: float in [-552.0, 552.0]:
		_huelse(k, Vector3(319, y, -9),
			Y, 38, 26, 37, CHROM, 12)
		_huelse(k, Vector3(319, y + signf(y) * 25, -9),
			Y, 35, 25, 21, TREIBSTOFF, 12)

	for y: float in [-265.0, 265.0]:
		for x: float in [114.0, 319.0]:
			var r := 15.0 if x == 114 else 27.0
			var z := -3.0 if x == 114 else -9.0

			_huelse(k, Vector3(x, y, z),
				Y, r + 7, r - 2, 34, ALU, 12)

			_b(k, Vector3(x, y, 23),
				Vector3(r * 2 + 23, 39, 34), GRAU, 2)

			for s: float in [-1.0, 1.0]:
				_b(k, Vector3(x + s * (r + 9), y, 4),
					Vector3(14, 34, 48), TITAN, 2)

				_schraube(k,
					Vector3(x + s * (r + 9), y, -20), V, 5)

	# Ventil mit separatem Handgriff an der Rohrleitung.
	_huelse(k, Vector3(319, 0, -9),
		Y, 39, 26, 86, GRAU, 12)
	_rad(k, Vector3(319, 0, -38),
		Z, 17, 35, TITAN, 10)
	_b(k, Vector3(319, 0, -55),
		Vector3(114, 21, 10), TREIBSTOFF, 3)

	# Trennprofil zwischen elektrischer und flüssiger Versorgung.
	_b(k, Vector3(37, 0, 1),
		Vector3(10, 1190, 60), WEISS, 2)

	for i: int in 6:
		var x := -260.0 + float(ADERX[i])
		var c: Color = ADERN[i]

		_stecker(k, Vector3(x, -569, 0), -Y, c)
		_stecker(k, Vector3(x, 569, 0), Y, c)

	k.pop()


# ---------------------------------------------------------------------------
# Eckführung
# ---------------------------------------------------------------------------

static func _kabelbaum_ecke(k: MeshKit) -> void:
	# Zwei rechtwinklige Montageebenen treffen sich hinten rechts.
	_b(k, Vector3(0, 1200, 246),
		Vector3(500, 2400, 8), GRAU, 1)
	_b(k, Vector3(246, 1200, 0),
		Vector3(8, 2400, 500), GRAU, 1)

	for y: float in [55.0, 550.0, 1050.0, 1550.0, 2050.0, 2345.0]:
		_b(k, Vector3(0, y, 225),
			Vector3(490, 47, 40), ALU, 2)
		_b(k, Vector3(225, y, 0),
			Vector3(40, 47, 490), ALU, 2)

		_stab(k, Vector3(50, y, 223),
			Vector3(223, y, 50), 14, TITAN, 8)

	# Durchgehende senkrechte Profile.
	_schiene(k, -56, 1200, 194, 2400, 132)

	k.push(Vector3(194, 0, -56), Vector3(0, 90, 0))
	_schiene(k, 0, 1200, 0, 2400, 132)
	k.pop()

	# Die Hauptadern laufen von unten über zwei großzügige Radien
	# zur zweiten Wand und von dort weiter nach oben.
	for i: int in 6:
		var dx := float(ADERX[i])
		var r := float(ADERRADIEN[i])
		var c: Color = ADERN[i]

		var punkte := PackedVector3Array()
		var x := -56.0 + dx
		var z := -56.0 - dx
		var y0 := 840.0 + i * 35.0
		var radius := 91.0 + i * 4.0

		punkte.push_back(Vector3(x, 0, 194))
		punkte.push_back(Vector3(x, y0, 194))

		for j: int in range(1, 7):
			var a := PI * 0.5 * float(j) / 6.0
			punkte.push_back(Vector3(
				x + radius * (1.0 - cos(a)),
				y0 + radius * sin(a),
				194
			))

		var y1 := y0 + radius
		var r2 := 78.0 + i * 3.0

		punkte.push_back(Vector3(194 - r2, y1, 194))

		for j: int in range(1, 7):
			var a := PI * 0.5 * float(j) / 6.0
			punkte.push_back(Vector3(
				194 - r2 + r2 * sin(a),
				y1,
				194 - r2 + r2 * cos(a)
			))

		punkte.push_back(Vector3(194, y1, z + radius))

		for j: int in range(1, 7):
			var a := PI * 0.5 * float(j) / 6.0
			punkte.push_back(Vector3(
				194,
				y1 + radius * (1.0 - cos(a)),
				z + radius - radius * sin(a)
			))

		punkte.push_back(Vector3(194, 2400, z))
		_ader(k, punkte, r, c, 7)

		_stecker(k, Vector3(x, 31, 194), -Y, c)
		_stecker(k, Vector3(194, 2369, z), Y, c)

		if i == 2:
			_massezeichen(k, Vector3(x, 396, 194), Y, r)
			_massezeichen(k, Vector3(194, 1880, z), Y, r)

	for y: float in [155.0, 420.0, 714.0]:
		_clip(k, -56, y, 194)
		_binder(k, Vector3(-56, y + 61, 194))

	k.push(Vector3(194, 0, -56), Vector3(0, 90, 0))
	for y: float in [1350.0, 1630.0, 1910.0, 2210.0]:
		_clip(k, 0, y, 0)
		_binder(k, Vector3(0, y + 59, 0))
	k.pop()

	# Knotenbox auf separaten Konsolen an der rückwärtigen Wand.
	for x: float in [-166.0, 64.0]:
		_b(k, Vector3(x, 1605, 192),
			Vector3(38, 349, 112), ALU, 3)

	k.push(Vector3(-51, 1605, 87))
	_box_acht(k, true)
	k.pop()

	# Reserveschlaufen zwischen Steckerreihe und Eckstrang.
	for i: int in 4:
		var y := 1509.0 + i * 54
		var c: Color = [STROM, MASSE, DATEN, WASSER][i]

		var punkte := PackedVector3Array([
			Vector3(194, y + 85, -12 - i * 17),
			Vector3(168, y + 51, -7 - i * 17),
			Vector3(141, y + 20, 8),
			Vector3(119, y, 40),
			Vector3(103, y - 9, 74),
			Vector3(90, y, 108),
		])

		_ader(k, punkte, 4.5, c)

	# Abnehmbare kleine Wartungsklappe vor dem Knotenfeld.
	_rahmen(k, Vector3(-51, 1605, 17),
		314, 316, 12, 17, 24, WEISS)

	_b(k, Vector3(-51, 1605, 13),
		Vector3(286, 286, 8), ELFEN, 3)

	for x: float in [-180.0, 78.0]:
		_rad(k, Vector3(x, 1744, 23),
			X, 9, 51, CHROM, 10)
		_verschluss(k, x, 1473, 4, 40, 0)

	_b(k, Vector3(-51, 1491, 6),
		Vector3(93, 14, 9), TITAN, 2)


# ---------------------------------------------------------------------------
# Flacher Kabelkanal, geschlossen und offen
# ---------------------------------------------------------------------------

static func _kanal(k: MeshKit, deckel: bool) -> void:
	# Rückwand und Längsprofile bleiben in beiden Varianten identisch.
	_b(k, Vector3(0, 60, 36),
		Vector3(2400, 120, 8), GRAU, 1)

	for y: float in [5.0, 115.0]:
		_b(k, Vector3(0, y, 6),
			Vector3(2400, 10, 66), WEISS, 2)

	for y: float in [14.0, 106.0]:
		_b(k, Vector3(0, y, -19),
			Vector3(2390, 13, 10), TITAN, 1)

	# Sechs Adern in der offenen Rinne.
	var farben: Array[Color] = [
		STROM, STROM, MASSE, DATEN, DATEN, WASSER,
	]

	var radien: Array[float] = [
		5.0, 5.0, 4.5, 3.5, 3.5, 6.0,
	]

	for i: int in 6:
		var y := 25.0 + i * 14.0
		var c := farben[i]
		var r := radien[i]

		_stab(k, Vector3(-1200, y, 9),
			Vector3(1200, y, 9), r, c, 8)

		if i == 2:
			for x: float in [-930.0, -310.0, 310.0, 930.0]:
				_massezeichen(k, Vector3(x, y, 9), X, r)

	# Haltebrücken, jeweils einzeln an der Rückwand befestigt.
	for i: int in 9:
		var x := -1120.0 + i * 280

		_b(k, Vector3(x, 60, 20),
			Vector3(23, 98, 26), ALU, 2)

		_b(k, Vector3(x, 60, 4),
			Vector3(16, 94, 8), CLIP, 1)

		for y: float in [15.0, 105.0]:
			_b(k, Vector3(x, y, 11),
				Vector3(19, 12, 28), TITAN, 1)

		if i % 2 == 0:
			k.push(Vector3(x + 67, 60, 9),
				Vector3(0, 0, 90))
			_binder(k, Vector3.ZERO, 87, 19)
			k.pop()

	# Zwei Endkämme mit getrennten Kabeldurchlässen.
	for s: float in [-1.0, 1.0]:
		var x := s * 1160

		_b(k, Vector3(x, 60, 26),
			Vector3(32, 102, 14), WEISS, 2)

		for i: int in 6:
			var y := 25.0 + i * 14
			var r := radien[i]

			_huelse(k, Vector3(x, y, 9),
				X, r + 2.5, r - 1.0, 29, GUMMI, 8)

			_b(k, Vector3(x, y, 16),
				Vector3(29, 9, 14), GRAU, 1)

	# Die Deckelhalter sind die einzigen Verbindungen zwischen
	# der Deckelschale und der fest montierten Rinne.
	if deckel:
		_kanaldeckel(k)


static func _kanaldeckel(k: MeshKit) -> void:
	_b(k, Vector3(0, 60, -34),
		Vector3(2400, 120, 10), WEISS, 3)

	# Die umgelegten Ränder bleiben vor den Schienen stehen.
	for y: float in [6.0, 114.0]:
		_b(k, Vector3(0, y, -32),
			Vector3(2390, 10, 12), ELFEN, 2)

	_b(k, Vector3(0, 26, -39),
		Vector3(2350, 4, 2), GRAU, 0.5)

	for x: float in [-1080.0, 0.0, 1080.0]:
		for s: float in [-1.0, 1.0]:
			var y := 60.0 + s * 43.0

			# Federzunge, Rastfuß und sichtbare Entriegelung.
			_b(k, Vector3(x, y, -25),
				Vector3(39, 11, 20), TITAN, 1)

			_b(k, Vector3(x, y - s * 4, -18),
				Vector3(33, 15, 9), CLIP, 1)

			_rad(k, Vector3(x, y, -36),
				Z, 8, 8, GRAU, 10)

			_b(k, Vector3(x, y, -39.5),
				Vector3(9, 2, 1), FUGE)

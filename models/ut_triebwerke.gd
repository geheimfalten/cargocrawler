extends RefCounted

## TRIEBWERKE DER ARBEITS- UND HANDELSSCHIFFE
##
## Sechs eigenständige Konstruktionen aus verschiedenen Werften.
## Ursprung jeweils Mitte der Anschlussfläche am Schiff, z = 0.
## Ausströmrichtung +Z, Oberseite +Y. Maße in Metern.
##
## 01  HBS       Sechserbank     Schwenkbare Rechteckdüsen
## 02  OSTRAVA   Dreikessel      Tiefe Klappendüsen
## 03  TKM       Walzwerk        Gepanzerter Plasmaschlitz
## 04  VEKTRA    Doppelstock     Tandem mit Stellgittern
## 05  KALVARI   Ofenwind        Glühender Schubventilator
## 06  HBS       Fernfahrer      Schräger Doppelauspuff
##
## Alle Glutkörper sind getrennte geometrische Teile.
## Die Engine übernimmt das eigentliche Leuchten.
## Keine Partikelsysteme, Lichtknoten oder beweglichen Nodes.
## Die dargestellten Klappen stehen in unterschiedlichen Arbeitslagen.
##
## Aufbau ausschließlich mit MeshKit. Keine externen Modelle.
## Das Dreiecksbudget ist auf 9000 je Modell ausgelegt.
## Die tatsächlichen Zahlen werden beim Bauen geprüft.


# ===========================================================================
# Materialien
# ===========================================================================

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b88136")
const ROT := Color("a53e30")
const GELB := Color("e0b324")

const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const SCHWARZ := Color("1a1d1f")
const GRAPHIT := Color("2c3235")
const NAHT := Color("777b78")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")

const GUMMI := Color("252a2c")
const SCHLAUCH := Color("30383b")
const CREME := Color("ded6b9")

const HITZE := Color("59443a")
const ZUNDER := Color("47342c")
const KERAMIK := Color("756c60")
const ASCHE := Color("928878")
const RUSS := Color("211c19")
const SCHLUND := Color("321b14")

const GLUT_DUNKEL := Color("9c341b")
const GLUT_ROT := Color("dc4b1f")
const GLUT := Color("ff842e")
const GLUT_HELL := Color("ffb64f")
const GLUT_WEISS := Color("ffe0a0")
const GLUT_KERN := Color("fff0c7")

const SEITEN := [-1.0, 1.0]
const BUDGET := 9000


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"tw_duesenbuendel",
		"tw_klappenschub",
		"tw_plasmaschlitz",
		"tw_tandem",
		"tw_schubtunnel",
		"tw_seitenauspuff",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"tw_duesenbuendel":
			_duesenbuendel(k)
		"tw_klappenschub":
			_klappenschub(k)
		"tw_plasmaschlitz":
			_plasmaschlitz(k)
		"tw_tandem":
			_tandem(k)
		"tw_schubtunnel":
			_schubtunnel(k)
		"tw_seitenauspuff":
			_seitenauspuff(k)
		_:
			push_error("Unbekanntes Triebwerk: " + id)

	if k.tri_count() > BUDGET:
		push_warning(
			"%s: %d Dreiecke, vorgesehen sind höchstens %d." %
			[id, k.tri_count(), BUDGET]
		)

	return k


# ===========================================================================
# Werkstattgrundformen
# ===========================================================================

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [GUMMI, SCHLAUCH, SCHWARZ]:
		k.mat(c, 0.05, 0.78)
	elif c in [HITZE, ZUNDER]:
		k.mat(c, 0.58, 0.61)
	elif c in [KERAMIK, ASCHE]:
		k.mat(c, 0.12, 0.83)
	elif c in [RUSS, SCHLUND]:
		k.mat(c, 0.04, 0.94)
	elif c in [
		GLUT_DUNKEL, GLUT_ROT, GLUT,
		GLUT_HELL, GLUT_WEISS, GLUT_KERN
	]:
		k.mat(c, 0.03, 0.37)
	else:
		k.mat(c, 0.08, 0.72)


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
	n := 10,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push_dir(p, achse.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	c: Color,
	n := 6
) -> void:
	var d := b - a

	if d.length_squared() < 0.0000001:
		return

	_rad(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, n)


static func _rohr(
	k: MeshKit,
	punkte: PackedVector3Array,
	r: float,
	c: Color,
	n := 6
) -> void:
	if punkte.size() < 2:
		return

	_stoff(k, c)
	k.tube(punkte, r, n, true)


static func _traeger(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	h: float,
	t: float,
	c: Color,
	ref := Vector3.UP
) -> void:
	var d := b - a

	if d.length_squared() < 0.00000001:
		return

	var x := d.normalized()
	var z := x.cross(ref)

	if z.length_squared() < 0.00001:
		z = x.cross(Vector3.BACK)

	if z.length_squared() < 0.00001:
		z = x.cross(Vector3.RIGHT)

	z = z.normalized()
	var y := z.cross(x).normalized()

	_stoff(k, c)
	k.push_x(Transform3D(Basis(x, y, z), (a + b) * 0.5))
	k.box(Vector3(d.length() + 0.018, h, t), 0.0)
	k.pop()


## Eckiger, tatsächlich hohler Rahmen. Vier getrennte Stahlprofile.
static func _rahmen(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	rand: float,
	tiefe: float,
	c: Color
) -> void:
	for s: float in SEITEN:
		_b(k, p + Vector3(0, s * (h - rand) * 0.5, 0),
			Vector3(w, rand, tiefe), c)

		_b(k, p + Vector3(s * (w - rand) * 0.5, 0, 0),
			Vector3(rand, h - 2.0 * rand + 0.014, tiefe - 0.004), c)


## Hohlzylinder mit eigener äußerer und innerer Mantelfläche.
static func _huelse(
	k: MeshKit,
	p: Vector3,
	r: float,
	innen: float,
	l: float,
	c: Color,
	n := 16
) -> void:
	_stoff(k, c)
	k.push(p)

	k.frame(
		MeshKit.ngon(r, n),
		MeshKit.ngon(innen, n),
		l
	)

	k.pop()


## Geschlossenes, ausgeschnittenes Blech in lokaler XY-Ebene.
static func _blech(
	k: MeshKit,
	p: Vector3,
	poly: PackedVector2Array,
	dicke: float,
	c: Color,
	rot := Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.extrude(poly, dicke, 0.0)
	k.pop()


## Flacher Sechskantkopf mit kurzem, in das Blech ragendem Schaft.
static func _schraube(
	k: MeshKit,
	p: Vector3,
	normal: Vector3,
	r := 0.025,
	c := STAHL
) -> void:
	_rad(k, p + normal * (r * 0.25), normal, r, r * 1.10, c, 6)


static func _naht(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r := 0.010
) -> void:
	_stab(k, a, b, r, NAHT, 6)


static func _schild(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	c: Color
) -> void:
	_b(k, p, Vector3(w, h, 0.014), c)

	_b(k, p + Vector3(0, h * 0.18, 0.008),
		Vector3(w * 0.72, h * 0.12, 0.006), DUNKEL)

	_b(k, p + Vector3(-w * 0.09, -h * 0.17, 0.008),
		Vector3(w * 0.54, h * 0.08, 0.006), DUNKEL)


## Rechteckiges Glutbett mit dunkler Randzone und unruhigem Kern.
## Alle Schichten bleiben geschlossene Quader.
static func _glutbett(
	k: MeshKit,
	p: Vector3,
	w: float,
	h: float,
	nummer: int
) -> void:
	_b(k, p, Vector3(w, h, 0.036), GLUT_DUNKEL)

	_b(k, p + Vector3(0, 0, 0.018),
		Vector3(w * 0.93, h * 0.82, 0.016), GLUT_ROT)

	_b(k, p + Vector3(0, 0, 0.028),
		Vector3(w * 0.84, h * 0.64, 0.012), GLUT)

	_b(k, p + Vector3(w * 0.018, 0, 0.036),
		Vector3(w * 0.70, h * 0.41, 0.012), GLUT_HELL)

	var versatz := -0.07 if nummer % 2 == 0 else 0.07

	_b(k, p + Vector3(w * versatz, h * 0.018, 0.044),
		Vector3(w * 0.43, h * 0.19, 0.010), GLUT_WEISS)


# ===========================================================================
# 01 — HBS SECHSERBANK
#
# Drei nebeneinanderliegende, doppelte Schwenkgabeln.
# Gemeinsames Rückgrat mit freiliegenden Lastträgern.
# Jede einzelne Düse besitzt ihre eigene rechteckige Glutkammer.
# ===========================================================================

static func _duesenbuendel(k: MeshKit) -> void:
	# Zwei massive, durchlaufende Anschlussträger.
	for s: float in SEITEN:
		_b(k, Vector3(0, s * 0.735, 0.085),
			Vector3(3.84, 0.18, 0.17), BRAUN, 0.012)

		_b(k, Vector3(0, s * 0.735, 0.187),
			Vector3(3.75, 0.11, 0.056), EISEN)

		for x: float in [-1.76, -0.61, 0.61, 1.76]:
			_schraube(k, Vector3(x, s * 0.735, 0.215),
				Vector3.BACK, 0.035)

	# Stege des offenen Leiterrahmens.
	for x: float in [-1.80, -0.61, 0.61, 1.80]:
		_b(k, Vector3(x, 0, 0.205),
			Vector3(0.13, 1.53, 0.19), ROST)

		_b(k, Vector3(x, 0, 0.325),
			Vector3(0.082, 1.45, 0.085), EISEN)

	_b(k, Vector3(0, 0, 0.49),
		Vector3(3.88, 0.145, 0.39), LACK, 0.012)

	_b(k, Vector3(0, 0, 0.700),
		Vector3(3.92, 0.078, 0.044), STAHL)

	# Die Außenträger laufen bis zum Hitzeschild.
	for s: float in SEITEN:
		var x := s * 1.868

		_b(k, Vector3(x, 0, 0.795),
			Vector3(0.105, 1.79, 1.23), BRAUN, 0.012)

		for sy: float in SEITEN:
			_traeger(k,
				Vector3(x, sy * 0.71, 0.13),
				Vector3(x, sy * 0.86, 1.48),
				0.110, 0.112, ROST)

			_traeger(k,
				Vector3(x, sy * 0.12, 0.32),
				Vector3(x, sy * 0.78, 1.28),
				0.080, 0.071, STAHL)

	# Doppelwandiges Schutzdach, unten mit vorstehender Stahlkufe.
	for s: float in SEITEN:
		_b(k, Vector3(0, s * 0.885, 0.99),
			Vector3(3.83, 0.014, 1.47),
			LACK if s > 0 else EISEN)

		_b(k, Vector3(0, s * 0.887, 1.72),
			Vector3(3.91, 0.081, 0.082), ROST)

		for i: int in 7:
			var x := -1.74 + float(i) * 0.58

			_b(k, Vector3(x, s * 0.866, 0.98),
				Vector3(0.040, 0.067, 1.44), DUNKEL)

	_b(k, Vector3(0, -0.947, 0.89),
		Vector3(3.95, 0.088, 1.57), EISEN, 0.012)

	# Sechs Schwenkdüsen.
	for spalte: int in 3:
		for reihe: int in 2:
			var x := float(spalte - 1) * 1.19
			var sy := -1.0 if reihe == 0 else 1.0
			var y := sy * 0.446
			var nummer := spalte * 2 + reihe

			_vectorzelle(k, Vector3(x, y, 0.54), nummer)

			# Die Gabel greift beidseitig in den Drehzapfen.
			for s: float in SEITEN:
				var xx := x + s * 0.501

				_b(k, Vector3(xx, y, 0.445),
					Vector3(0.060, 0.196, 0.55), ROST)

				_rad(k, Vector3(xx, y, 0.594),
					Vector3.RIGHT, 0.092, 0.093, EISEN, 10)

				_rad(k, Vector3(xx + s * 0.046, y, 0.594),
					Vector3.RIGHT, 0.046, 0.030, STAHL, 8)

				_traeger(k,
					Vector3(xx, sy * 0.073, 0.42),
					Vector3(xx, y, 0.58),
					0.061, 0.054, BRAUN)

	# Hydraulikverteiler auf dem tragenden Mittelsteg.
	for i: int in 3:
		var x := float(i - 1) * 1.19

		_b(k, Vector3(x, 0, 0.755),
			Vector3(0.30, 0.12, 0.145), GRUND)

		for s: float in SEITEN:
			_stab(k,
				Vector3(x + s * 0.085, 0, 0.80),
				Vector3(x + s * 0.17, s * 0.22, 0.59),
				0.023, STAHL)

	for i: int in 8:
		var x := -1.435 + float(i) * 0.41

		_b(k, Vector3(x, -0.947, 1.681),
			Vector3(0.195, 0.085, 0.018),
			GELB if i % 2 == 0 else SCHWARZ)

	_naht(k, Vector3(-1.83, -0.901, 1.63),
		Vector3(1.83, -0.901, 1.63), 0.012)


static func _vectorzelle(
	k: MeshKit,
	p: Vector3,
	nummer: int
) -> void:
	var winkel_x := 3.2 if nummer % 2 == 0 else -3.2
	var winkel_y := float((nummer % 3) - 1) * 2.1

	k.push(p, Vector3(winkel_x, winkel_y, 0))

	# Geschlossener Düsenboden mit hohlem Mantel.
	_b(k, Vector3(0, 0, -0.045),
		Vector3(0.915, 0.546, 0.134), EISEN)

	_rahmen(k, Vector3(0, 0, 0.402),
		0.935, 0.565, 0.044, 0.894, DUNKEL)

	_rahmen(k, Vector3(0, 0, 0.820),
		0.956, 0.585, 0.067, 0.106,
		ROST if nummer in [0, 3, 5] else BRAUN)

	_rahmen(k, Vector3(0, 0, 0.889),
		0.880, 0.510, 0.027, 0.049, STAHL)

	_glutbett(k, Vector3(0, 0, 0.033), 0.844, 0.475, nummer)

	# Gerade, rechteckige Keramiksegmente im Schlund.
	for sy: float in SEITEN:
		for i: int in 3:
			var z := 0.185 + float(i) * 0.213

			_b(k, Vector3(0, sy * 0.229, z),
				Vector3(0.85, 0.039, 0.194),
				HITZE if i == 0 else KERAMIK)

	# Zwei breite Stellklappen vor der rechteckigen Glühzone.
	for i: int in 2:
		var sy := -1.0 if i == 0 else 1.0
		var lager := Vector3(0, sy * 0.143, 0.753)

		_rad(k, lager, Vector3.RIGHT, 0.025, 0.922, STAHL, 8)

		k.push(lager, Vector3(-sy * (11.0 + float(nummer)), 0, 0))

		_b(k, Vector3(0, 0, 0.127),
			Vector3(0.795, 0.023, 0.273), HITZE)

		_b(k, Vector3(0, 0, 0.251),
			Vector3(0.805, 0.038, 0.035), KERAMIK)

		for sx: float in SEITEN:
			_b(k, Vector3(sx * 0.278, sy * 0.013, 0.121),
				Vector3(0.024, 0.022, 0.235), EISEN)

		k.pop()

	k.pop()


# ===========================================================================
# 02 — OSTRAVA DREIKESSEL
#
# Dreieckiger Lastverband aus drei tiefen Schubkammern.
# Kurze, stumpfe Klappen liegen am Umfang des Düsenmundes.
# In der Mitte bleibt der Blick in die Brennräume frei.
# ===========================================================================

static func _klappenschub(k: MeshKit) -> void:
	var mitte: Array[Vector3] = [
		Vector3(0, 0.864, 0),
		Vector3(-0.927, -0.728, 0),
		Vector3(0.927, -0.728, 0),
	]

	# Unregelmäßiges, dreieckiges Anschlussschott.
	var schott := PackedVector2Array([
		Vector2(-1.78, -1.24),
		Vector2(-1.48, -1.60),
		Vector2(1.48, -1.60),
		Vector2(1.78, -1.24),
		Vector2(1.75, -0.37),
		Vector2(0.62, 1.58),
		Vector2(-0.62, 1.58),
		Vector2(-1.75, -0.37),
	])

	_blech(k, Vector3(0, 0, 0.055), schott, 0.11, DUNKEL)

	# Drei tragende Verbindungsholme.
	for i: int in 3:
		var a := mitte[i]
		var b := mitte[(i + 1) % 3]

		_traeger(k, a + Vector3.BACK * 0.199,
			b + Vector3.BACK * 0.199,
			0.235, 0.245, BRAUN, Vector3.BACK)

		_traeger(k, a + Vector3.BACK * 0.97,
			b + Vector3.BACK * 0.97,
			0.130, 0.145, EISEN, Vector3.BACK)

	for i: int in 3:
		_kessel(k, mitte[i], i)

	# Verstärkungen an den äußeren Tangenten des Dreiecks.
	for s: float in SEITEN:
		var a := Vector3(s * 0.56, 1.46, 0.11)
		var b := Vector3(s * 1.66, -0.42, 0.11)
		var c := Vector3(s * 1.55, -0.53, 1.25)

		_traeger(k, a, b, 0.17, 0.16, ROST, Vector3.BACK)
		_traeger(k, b, c, 0.105, 0.125, STAHL)
		_traeger(k, a, c, 0.105, 0.090, BRAUN)

		_b(k, Vector3(s * 1.40, -1.48, 0.63),
			Vector3(0.19, 0.15, 1.18), BRAUN, 0.012)

	# Unterer I-Träger.
	_b(k, Vector3(0, -1.543, 0.37),
		Vector3(3.30, 0.13, 0.095), EISEN)

	_b(k, Vector3(0, -1.60, 0.37),
		Vector3(3.38, 0.039, 0.26), ROST)

	# Zentraler Kabelverteiler im Zwickel.
	_rad(k, Vector3(0, -0.19, 0.77),
		Vector3.BACK, 0.155, 1.37, GRUND, 8)

	_rad(k, Vector3(0, -0.19, 1.455),
		Vector3.BACK, 0.17, 0.062, STAHL, 8)

	for i: int in 3:
		var a := TAU * float(i) / 3.0
		var p := Vector3(cos(a) * 0.093, -0.19 + sin(a) * 0.093, 1.49)
		_schraube(k, p, Vector3.BACK, 0.021)


static func _kessel(k: MeshKit, p: Vector3, nummer: int) -> void:
	k.push(p)

	# Tiefer Zylinderschacht mit astronomisch dunkler Innenwand.
	_huelse(k, Vector3(0, 0, 0.79),
		0.778, 0.694, 1.41, DUNKEL, 20)

	_rad(k, Vector3(0, 0, 0.118),
		Vector3.BACK, 0.717, 0.080, SCHLUND, 20)

	# Gerippter Außenmantel.
	for i: int in 5:
		var z := 0.265 + float(i) * 0.263

		_huelse(k, Vector3(0, 0, z),
			0.844 if i % 2 == 0 else 0.818,
			0.765, 0.077,
			ROST if i in [0, 3] else EISEN, 16)

	# Abgestufte Fassung des Düsenmundes.
	_huelse(k, Vector3(0, 0, 1.450),
		0.861, 0.642, 0.145, BRAUN, 20)

	_huelse(k, Vector3(0, 0, 1.537),
		0.827, 0.668, 0.055, STAHL, 20)

	_huelse(k, Vector3(0, 0, 1.579),
		0.770, 0.655, 0.047, HITZE, 20)

	# Die Glut kommt aus sechs versetzten Heizstäben tief im Schacht.
	for i: int in 6:
		var y := -0.475 + float(i) * 0.19
		var halb := sqrt(maxf(0.0, 0.665 * 0.665 - y * y))

		var farbe := GLUT_ROT

		if i in [1, 4]:
			farbe = GLUT
		if i in [2, 3]:
			farbe = GLUT_HELL

		_b(k, Vector3(0, y, 0.177),
			Vector3(halb * 2.0, 0.168, 0.060), farbe)

		if i in [2, 3]:
			_b(k, Vector3(0, y, 0.209),
				Vector3(halb * 1.20, 0.058, 0.014), GLUT_WEISS)

	# Zwölf äußere Rippen und sechs stumpfe Stellschuhe.
	for i: int in 12:
		var winkel := float(i) * 30.0 + float(nummer) * 7.0

		k.push(Vector3.ZERO, Vector3(0, 0, winkel))

		_b(k, Vector3(0, 0.802, 0.876),
			Vector3(0.058, 0.091, 1.31),
			LACK if i % 4 == 0 else ROST)

		_b(k, Vector3(0, 0.750, 1.602),
			Vector3(0.075, 0.143, 0.048),
			EISEN if i % 3 else ROST)

		if i % 2 == 0:
			_schraube(k, Vector3(0, 0.764, 1.629),
				Vector3.BACK, 0.022)

			# Klappen liegen als breite Schindeln am Schachtrand.
			# Die freie Mitte bleibt auch in Schrägansicht sichtbar.
			var lager := Vector3(0, 0.629, 1.265)

			_rad(k, lager, Vector3.RIGHT, 0.038, 0.42, EISEN, 8)

			var winkel_x := 8.0 + float((i + nummer) % 4) * 2.3
			k.push(lager, Vector3(winkel_x, 0, 0))

			_b(k, Vector3(0, 0, 0.207),
				Vector3(0.385, 0.048, 0.444), HITZE)

			_b(k, Vector3(0, -0.012, 0.393),
				Vector3(0.397, 0.066, 0.073), ASCHE)

			_b(k, Vector3(0, 0.029, 0.198),
				Vector3(0.080, 0.026, 0.365), ZUNDER)

			k.pop()

		k.pop()

	k.pop()


# ===========================================================================
# 03 — TKM WALZWERK
#
# Ein horizontaler Glutspalt in einer schweren Stahlkonstruktion.
# Die Rippen spreizen sich nach außen zu den geschweißten Lastgurten.
# Im Inneren liegen mehrere Reihen von Wärmeleitern.
# ===========================================================================

static func _plasmaschlitz(k: MeshKit) -> void:
	# Tragende Seitensäulen mit offenen Doppel-T-Profilen.
	for s: float in SEITEN:
		var x := s * 1.755

		_b(k, Vector3(x, 0, 0.178),
			Vector3(0.285, 2.31, 0.356), BRAUN, 0.017)

		_b(k, Vector3(x, 0, 0.930),
			Vector3(0.115, 2.31, 1.32), ROST)

		for t: float in SEITEN:
			_b(k, Vector3(x + t * 0.102, 0, 0.933),
				Vector3(0.066, 2.31, 1.33), EISEN)

		_b(k, Vector3(x, 0, 1.603),
			Vector3(0.319, 2.36, 0.117), BRAUN, 0.011)

		for i: int in 7:
			var y := -1.005 + float(i) * 0.335
			_schraube(k, Vector3(x, y, 1.663),
				Vector3.BACK, 0.036)

	# Die großen Deckplatten bilden eine Schutzhaube mit Hohlräumen.
	for s: float in SEITEN:
		var y := s * 0.98

		_b(k, Vector3(0, y, 0.096),
			Vector3(3.54, 0.26, 0.192), DUNKEL)

		_b(k, Vector3(0, y, 0.92),
			Vector3(3.53, 0.13, 1.64), EISEN)

		_b(k, Vector3(0, s * 1.078, 0.90),
			Vector3(3.65, 0.069, 1.69), BRAUN)

		_b(k, Vector3(0, s * 0.955, 1.746),
			Vector3(3.65, 0.265, 0.156), ROST, 0.014)

		_b(k, Vector3(0, s * 0.985, 1.836),
			Vector3(3.56, 0.116, 0.047), STAHL)

		for i: int in 13:
			var x := -1.50 + float(i) * 0.25
			_schraube(k, Vector3(x, s * 0.985, 1.862),
				Vector3.BACK, 0.028)

		# Aufgesetzte Hitzeschutzfelder.
		for i: int in 8:
			var x := -1.505 + float(i) * 0.43

			_b(k, Vector3(x, s * 1.123, 0.88),
				Vector3(0.416, 0.032, 1.33),
				KERAMIK if i % 3 else ASCHE)

	# Durchgehender, hohler Plasmakanal.
	_rahmen(k, Vector3(0, 0, 0.817),
		3.315, 1.73, 0.110, 1.48, DUNKEL)

	_b(k, Vector3(0, 0, 0.103),
		Vector3(3.18, 1.66, 0.112), SCHLUND)

	# Drei Reihen gestaffelter Wärmetauscher.
	for s: float in SEITEN:
		for reihe: int in 3:
			var y := s * (0.25 + float(reihe) * 0.213)
			var z := 0.31 + float(reihe) * 0.284

			_b(k, Vector3(0, y, z),
				Vector3(3.15, 0.139, 0.245),
				HITZE if reihe == 0 else ZUNDER)

			for i: int in 12:
				var x := -1.375 + float(i) * 0.25

				_b(k, Vector3(x, y, z + 0.13),
					Vector3(0.155, 0.155, 0.046),
					KERAMIK if i % 3 else EISEN)

				if reihe == 0:
					_b(k, Vector3(x, y - s * 0.060, z + 0.154),
						Vector3(0.125, 0.022, 0.023), GLUT_DUNKEL)

	# Das eigentliche Glutband bleibt durchgehend rechteckig.
	_glutbett(k, Vector3(0, 0, 0.181), 3.094, 0.368, 0)

	for i: int in 17:
		var x := -1.44 + float(i) * 0.18
		var breite := 0.105 if i % 3 else 0.135
		var hoehe := 0.043 + float(i % 4) * 0.012

		_b(k, Vector3(x, 0.004 * float((i % 3) - 1), 0.233),
			Vector3(breite, hoehe, 0.015),
			GLUT_KERN if i % 5 == 0 else GLUT_HELL)

	# Schwere, parallel geführte Stahlbacken.
	for s: float in SEITEN:
		_b(k, Vector3(0, s * 0.251, 1.126),
			Vector3(3.275, 0.126, 1.29), EISEN)

		_b(k, Vector3(0, s * 0.253, 1.807),
			Vector3(3.33, 0.152, 0.114), HITZE)

		_b(k, Vector3(0, s * 0.205, 1.878),
			Vector3(3.35, 0.046, 0.055), KERAMIK)

		# Massive keilförmige Rippen mit flachem Fuß am Durchlass.
		for i: int in 15:
			var x := -1.47 + float(i) * 0.21
			var versatz := x * 0.048

			var a := Vector3(x, s * 0.305, 1.536)
			var b := Vector3(x + versatz, s * 0.895, 1.692)

			_traeger(k, a, b, 0.136, 0.114,
				ROST if i % 4 == 0 else EISEN, Vector3.BACK)

			_b(k, Vector3(x, s * 0.342, 1.589),
				Vector3(0.165, 0.114, 0.222), BRAUN)

			_b(k, Vector3(x + versatz, s * 0.835, 1.692),
				Vector3(0.171, 0.125, 0.222), STAHL)

			_naht(k,
				Vector3(x - 0.073, s * 0.292, 1.692),
				Vector3(x + 0.073, s * 0.292, 1.692),
				0.012)

		# Durchgehende Raupe an der schweren oberen und unteren Fuge.
		_naht(k, Vector3(-1.62, s * 0.328, 1.851),
			Vector3(1.62, s * 0.328, 1.851), 0.014)

	# Seitlich sichtbare kupferne Kühlleitungen.
	for s: float in SEITEN:
		for i: int in 2:
			var x := s * (1.903 + float(i) * 0.049)

			_rohr(k, PackedVector3Array([
				Vector3(s * 1.76, -0.74, 0.24),
				Vector3(x, -0.74, 0.43),
				Vector3(x, -0.57, 0.58),
				Vector3(x, 0.60, 0.58),
				Vector3(x, 0.74, 0.75),
				Vector3(s * 1.76, 0.74, 0.91),
			]), 0.021, KUPFER)

	# Aufgeschweißter Ersatzsteg älterer Bauart.
	_b(k, Vector3(-0.83, 1.149, 1.18),
		Vector3(0.52, 0.035, 0.31), GRUND)

	for z: float in [1.035, 1.325]:
		_naht(k, Vector3(-1.08, 1.166, z),
			Vector3(-0.58, 1.166, z), 0.009)


# ===========================================================================
# 04 — VEKTRA DOPPELSTOCK
#
# Zwei lange, rechteckige Schubkanäle auf einem gemeinsamen Mittelholm.
# Die Oberseite trägt einen offen verkabelten Stellrechner.
# An den Auslässen sitzen mechanisch gekoppelte Lamellengitter.
# ===========================================================================

static func _tandem(k: MeshKit) -> void:
	# Durchgehender Mittelholm zwischen den beiden Schächten.
	_b(k, Vector3(0, 0, 1.355),
		Vector3(2.42, 0.135, 2.71), EISEN, 0.013)

	_b(k, Vector3(0, 0, 2.744),
		Vector3(2.55, 0.188, 0.113), BRAUN)

	for i: int in 10:
		var x := -1.08 + float(i) * 0.24
		_schraube(k, Vector3(x, 0, 2.803),
			Vector3.BACK, 0.024)

	for s: float in SEITEN:
		_tandemschacht(k, s)

	# Seitliche Lastleisten und Zugstangen.
	for s: float in SEITEN:
		var x := s * 1.265

		_b(k, Vector3(x, 0, 1.13),
			Vector3(0.115, 0.19, 2.26), BRAUN)

		for sy: float in SEITEN:
			_traeger(k,
				Vector3(x, sy * 0.17, 0.18),
				Vector3(x, sy * 1.025, 1.14),
				0.072, 0.083, ROST)

			_traeger(k,
				Vector3(x, sy * 1.025, 1.14),
				Vector3(x, sy * 0.17, 2.14),
				0.072, 0.083, EISEN)

	# Vorderes Anschlussmodul mit zwei seitlich sichtbaren Verteilerköpfen.
	_b(k, Vector3(0, 0, 0.142),
		Vector3(2.59, 2.23, 0.284), BRAUN, 0.019)

	for s: float in SEITEN:
		_b(k, Vector3(s * 1.295, 0, 0.30),
			Vector3(0.19, 0.79, 0.48), GRUND, 0.014)

		for sy: float in SEITEN:
			_rad(k, Vector3(s * 1.401, sy * 0.19, 0.31),
				Vector3.RIGHT, 0.108, 0.074, STAHL, 12)

			_rad(k, Vector3(s * 1.445, sy * 0.19, 0.31),
				Vector3.RIGHT, 0.077, 0.053, GUMMI, 12)

			_rohr(k, PackedVector3Array([
				Vector3(s * 1.456, sy * 0.19, 0.31),
				Vector3(s * 1.51, sy * 0.19, 0.48),
				Vector3(s * 1.51, sy * 0.31, 0.64),
				Vector3(s * 1.34, sy * 0.41, 0.79),
				Vector3(s * 1.21, sy * 0.41, 0.80),
			]), 0.039, SCHLAUCH, 8)

	_tandemelektrik(k)


static func _tandemschacht(k: MeshKit, s: float) -> void:
	var y := s * 0.591

	# Rechteckige, hohle Maschinenverkleidung.
	_rahmen(k, Vector3(0, y, 1.335),
		2.45, 1.052, 0.081, 2.53,
		LACK if s > 0.0 else BRAUN)

	_rahmen(k, Vector3(0, y, 2.488),
		2.54, 1.099, 0.106, 0.191, EISEN)

	_rahmen(k, Vector3(0, y, 2.683),
		2.52, 1.088, 0.073, 0.225, ROST)

	_rahmen(k, Vector3(0, y, 2.818),
		2.448, 1.019, 0.039, 0.066, STAHL)

	_b(k, Vector3(0, y, 0.294),
		Vector3(2.328, 0.946, 0.082), DUNKEL)

	_glutbett(k, Vector3(0, y, 0.351), 2.302, 0.90,
		0 if s > 0.0 else 1)

	# Dunkle Wärmeschutzprofile im Kanal.
	for sy: float in SEITEN:
		for j: int in 5:
			var z := 0.58 + float(j) * 0.395
			_b(k, Vector3(0, y + sy * 0.437, z),
				Vector3(2.30, 0.035, 0.369),
				HITZE if j < 2 else KERAMIK)

	# Belüftungsfelder an den Außenwänden.
	for sx: float in SEITEN:
		var x := sx * 1.230

		_b(k, Vector3(x, y, 1.338),
			Vector3(0.032, 0.729, 1.744), SCHWARZ)

		for i: int in 12:
			var z := 0.554 + float(i) * 0.143

			_b(k, Vector3(sx * 1.252, y, z),
				Vector3(0.041, 0.700, 0.072),
				EISEN if i % 4 else ROST,
				0.0, Vector3(0, sx * 13.0, 0))

		_b(k, Vector3(sx * 1.271, y - 0.068, 1.38),
			Vector3(0.063, 0.086, 2.13), BRAUN)

	# Sieben einzeln gelagerte, verstellbare Auslasslamellen.
	for i: int in 7:
		var yy := y - 0.388 + float(i) * 0.129
		var winkel := s * (13.0 + float(i % 3) * 3.0)

		_rad(k, Vector3(0, yy, 2.636),
			Vector3.RIGHT, 0.023, 2.506, STAHL, 8)

		k.push(Vector3(0, yy, 2.636), Vector3(winkel, 0, 0))

		_b(k, Vector3(0, 0, 0.126),
			Vector3(2.287, 0.029, 0.267),
			HITZE if i % 3 else EISEN)

		_b(k, Vector3(0, 0, 0.250),
			Vector3(2.289, 0.042, 0.031), ASCHE)

		for xx: float in [-0.74, 0.0, 0.74]:
			_b(k, Vector3(xx, 0.017, 0.119),
				Vector3(0.030, 0.023, 0.221), DUNKEL)

		k.pop()

		# Kurbelarm zur äußeren Koppelstange.
		_stab(k,
			Vector3(1.245, yy, 2.636),
			Vector3(1.310, yy + 0.055, 2.742),
			0.015, EISEN)

	_b(k, Vector3(1.31, y + 0.055, 2.742),
		Vector3(0.041, 0.867, 0.041), STAHL)

	_rad(k, Vector3(1.308, y + 0.44, 2.691),
		Vector3.BACK, 0.052, 0.175, MESSING, 10)

	# Hitzeschild mit einzelnen Deckblechen.
	for i: int in 6:
		var z := 0.431 + float(i) * 0.361

		_b(k, Vector3(0, s * 1.126, z),
			Vector3(2.39, 0.031, 0.345),
			GRUND if i == 2 else BRAUN)

	_naht(k, Vector3(-1.16, s * 1.131, 2.42),
		Vector3(1.16, s * 1.131, 2.42), 0.012)


static func _tandemelektrik(k: MeshKit) -> void:
	# Zwei unterschiedlich alte Geräte auf einem verschraubten Dachrost.
	for x: float in [-0.81, 0.81]:
		_b(k, Vector3(x, 1.163, 1.23),
			Vector3(0.111, 0.089, 1.88), EISEN)

	_b(k, Vector3(-0.29, 1.308, 1.21),
		Vector3(1.16, 0.256, 1.110), GRUND, 0.018)

	_b(k, Vector3(-0.29, 1.448, 1.21),
		Vector3(1.19, 0.038, 1.143), EISEN)

	# Kühlrippen des Stellrechners.
	for i: int in 10:
		var x := -0.789 + float(i) * 0.110
		_b(k, Vector3(x, 1.497, 1.22),
			Vector3(0.029, 0.084, 0.91), STAHL)

	_b(k, Vector3(0.68, 1.314, 1.31),
		Vector3(0.52, 0.277, 0.775), LACK, 0.015)

	_b(k, Vector3(0.68, 1.314, 1.710),
		Vector3(0.46, 0.220, 0.038), DUNKEL)

	for i: int in 4:
		var x := 0.531 + float(i) * 0.098

		_rad(k, Vector3(x, 1.351, 1.737),
			Vector3.BACK, 0.026, 0.032,
			GLUT_HELL if i < 2 else GRUND, 8)

	_b(k, Vector3(0.68, 1.249, 1.736),
		Vector3(0.318, 0.025, 0.021), CREME)

	# Unverkleidete Leitungen mit gemeinsamem Kabelhalter.
	for i: int in 4:
		var x := -0.63 + float(i) * 0.18
		var z := 0.565 - float(i) * 0.052

		_rohr(k, PackedVector3Array([
			Vector3(x, 1.31, 0.69),
			Vector3(x, 1.31, z),
			Vector3(x + 0.13, 1.31, z - 0.085),
			Vector3(0.79, 1.31, z - 0.085),
			Vector3(1.00, 1.22, z + 0.01),
			Vector3(1.00, 1.07, 0.48),
		]), 0.018, KUPFER if i == 0 else SCHLAUCH)

	_b(k, Vector3(0.405, 1.314, 0.403),
		Vector3(0.054, 0.071, 0.32), STAHL)

	_schild(k, Vector3(-0.29, 1.303, 1.773),
		0.38, 0.112, MESSING)


# ===========================================================================
# 05 — KALVARI OFENWIND
#
# Tiefer, quadratischer Schubtunnel mit freistehendem Rotor.
# Die Wärme liegt auf den Schaufeln und ihren Vorderkanten.
# Hinter dem Rotor befinden sich dunkle Leitbleche.
# ===========================================================================

static func _schubtunnel(k: MeshKit) -> void:
	# Vier voneinander getrennte Gussecken.
	for sx: float in SEITEN:
		for sy: float in SEITEN:
			var x := sx * 1.147
			var y := sy * 1.092

			_b(k, Vector3(x, y, 0.149),
				Vector3(0.348, 0.345, 0.298), BRAUN, 0.015)

			_b(k, Vector3(x, y, 1.163),
				Vector3(0.205, 0.202, 2.020), EISEN)

			_b(k, Vector3(x, y, 2.172),
				Vector3(0.327, 0.330, 0.235), ROST, 0.018)

			_schraube(k, Vector3(x, y, 2.293),
				Vector3.BACK, 0.052)

			# Äußere Diagonalstreben zum Schacht.
			_traeger(k,
				Vector3(x, y, 0.245),
				Vector3(sx * 0.874, sy * 1.125, 1.135),
				0.074, 0.083, ROST)

	# Quadratischer Tunnel aus vier langen, getrennten Schalen.
	for s: float in SEITEN:
		_b(k, Vector3(0, s * 1.065, 1.077),
			Vector3(2.295, 0.071, 2.123), DUNKEL)

		_b(k, Vector3(s * 1.098, 0, 1.080),
			Vector3(0.073, 2.136, 2.128), DUNKEL)

		_b(k, Vector3(0, s * 1.142, 1.104),
			Vector3(2.26, 0.035, 1.993), BRAUN)

		for j: int in 4:
			var z := 0.344 + float(j) * 0.519

			_b(k, Vector3(0, s * 1.106, z),
				Vector3(2.35, 0.102, 0.077), ROST)

			_b(k, Vector3(s * 1.154, 0, z),
				Vector3(0.109, 2.15, 0.077), EISEN)

	# Tiefenstaffelung durch versetzte, offene Schachtrahmen.
	for i: int in 5:
		var z := 0.43 + float(i) * 0.416
		var w := 2.183 + float(i) * 0.021
		var h := 2.115 + float(i) * 0.020

		_rahmen(k, Vector3(0, 0, z),
			w, h, 0.083, 0.090,
			HITZE if i < 2 else KERAMIK)

	_rahmen(k, Vector3(0, 0, 2.174),
		2.48, 2.411, 0.151, 0.170, EISEN)

	_rahmen(k, Vector3(0, 0, 2.274),
		2.425, 2.357, 0.063, 0.067, STAHL)

	# Dunkles Schott. Kein Lichtkörper hinter dem Rotor.
	_b(k, Vector3(0, 0, 0.042),
		Vector3(2.235, 2.157, 0.084), RUSS)

	# Strömungsleitbleche im Tunnelgrund.
	for i: int in 11:
		var x := -0.975 + float(i) * 0.195

		_b(k, Vector3(x, 0, 0.250),
			Vector3(0.038, 2.10, 0.369),
			ZUNDER if i % 3 else HITZE,
			0.0, Vector3(0, 16, 0))

	# Tragkreuz und lange Rotorwelle.
	for s: float in SEITEN:
		_traeger(k,
			Vector3(-1.065, s * 1.027, 0.58),
			Vector3(1.065, -s * 1.027, 0.58),
			0.115, 0.143, GRAPHIT, Vector3.BACK)

	_rad(k, Vector3(0, 0, 0.788),
		Vector3.BACK, 0.176, 1.42, EISEN, 16)

	_rad(k, Vector3(0, 0, 0.715),
		Vector3.BACK, 0.276, 0.224, ROST, 16)

	_rotor(k)

	# Schutzgitter mit großen Sichtfeldern.
	for i: int in 5:
		var y := -0.82 + float(i) * 0.41

		_b(k, Vector3(0, y, 2.245),
			Vector3(2.30, 0.037, 0.055),
			STAHL if i != 2 else ROST)

	for s: float in SEITEN:
		_b(k, Vector3(s * 0.764, 0, 2.268),
			Vector3(0.043, 2.25, 0.048), EISEN)

		for i: int in 6:
			var x := -0.95 + float(i) * 0.38

			_schraube(k, Vector3(x, s * 1.148, 2.314),
				Vector3.BACK, 0.028)

	# Rippen auf dem Schutzdach.
	for i: int in 8:
		var x := -0.98 + float(i) * 0.28

		_b(k, Vector3(x, 1.185, 1.10),
			Vector3(0.051, 0.102, 1.93), BRAUN)

	_naht(k, Vector3(-1.09, -1.167, 2.196),
		Vector3(1.09, -1.167, 2.196), 0.014)


static func _rotor(k: MeshKit) -> void:
	# Gebogene Schaufelkontur mit breiter, stumpfer Außenkante.
	var schaufel := PackedVector2Array([
		Vector2(-0.064, 0.145),
		Vector2(0.048, 0.137),
		Vector2(0.139, 0.277),
		Vector2(0.233, 0.463),
		Vector2(0.276, 0.677),
		Vector2(0.251, 0.852),
		Vector2(0.161, 0.928),
		Vector2(-0.067, 0.913),
		Vector2(-0.019, 0.737),
		Vector2(-0.023, 0.551),
		Vector2(-0.078, 0.342),
	])

	var heiss := PackedVector2Array([
		Vector2(0.015, 0.238),
		Vector2(0.080, 0.276),
		Vector2(0.182, 0.473),
		Vector2(0.226, 0.669),
		Vector2(0.211, 0.822),
		Vector2(0.146, 0.873),
		Vector2(0.027, 0.856),
		Vector2(0.060, 0.690),
		Vector2(0.048, 0.508),
	])

	var ader := PackedVector2Array([
		Vector2(0.109, 0.410),
		Vector2(0.145, 0.455),
		Vector2(0.195, 0.653),
		Vector2(0.181, 0.810),
		Vector2(0.124, 0.846),
		Vector2(0.143, 0.663),
	])

	for i: int in 9:
		var a := float(i) * 40.0 + 8.0

		k.push(Vector3(0, 0, 1.405), Vector3(0, 0, a))

		# Die komplette Schaufel ist um ihre radiale Achse angestellt.
		k.push(Vector3.ZERO, Vector3(0, -21.0, 0))

		_blech(k, Vector3.ZERO, schaufel, 0.065,
			GLUT_ROT if i % 3 else GLUT_DUNKEL)

		_blech(k, Vector3(0, 0, 0.036), heiss, 0.016,
			GLUT_HELL if i % 3 else GLUT)

		_blech(k, Vector3(0, 0, 0.046), ader, 0.011,
			GLUT_WEISS if i % 4 else GLUT_KERN)

		# Dunkler Schaufelfuß und verrußter Saum am hinteren Rand.
		_b(k, Vector3(-0.004, 0.201, 0.024),
			Vector3(0.135, 0.139, 0.081), HITZE)

		_rohr(k, PackedVector3Array([
			Vector3(-0.057, 0.321, 0.030),
			Vector3(-0.017, 0.551, 0.030),
			Vector3(-0.012, 0.736, 0.030),
			Vector3(-0.057, 0.893, 0.030),
		]), 0.011, ZUNDER)

		k.pop()
		k.pop()

	# Kalte, verschraubte Nabe als Kontrast zu den glühenden Blättern.
	_rad(k, Vector3(0, 0, 1.435),
		Vector3.BACK, 0.219, 0.255, EISEN, 18)

	_rad(k, Vector3(0, 0, 1.572),
		Vector3.BACK, 0.181, 0.066, ROST, 18)

	_rad(k, Vector3(0, 0, 1.623),
		Vector3.BACK, 0.099, 0.066, STAHL, 12)

	for i: int in 6:
		var a := TAU * float(i) / 6.0

		_schraube(k,
			Vector3(cos(a) * 0.139, sin(a) * 0.139, 1.607),
			Vector3.BACK, 0.018, DUNKEL)


# ===========================================================================
# 06 — HBS FERNFAHRER
#
# Zwei divergierende, hochkant ovale Auspuffschächte.
# Die Auslässe sind zusätzlich leicht nach außen verdreht.
# Doppelte Hitzeschilde, Schellen, Schweißnähte und Querstreben.
# ===========================================================================

static func _seitenauspuff(k: MeshKit) -> void:
	# Schmaler zentraler Anschlussschacht.
	_rahmen(k, Vector3(0, 0, 0.62),
		1.014, 2.231, 0.108, 1.24, BRAUN)

	_b(k, Vector3(0, 0, 0.068),
		Vector3(1.035, 2.258, 0.136), DUNKEL)

	_b(k, Vector3(0, 0, 1.217),
		Vector3(0.945, 2.134, 0.105), GRUND, 0.015)

	# Aufgesetzte Mittelrippe mit wechselnden Wartungsdeckeln.
	_b(k, Vector3(0, 0, 1.301),
		Vector3(0.123, 2.17, 0.104), EISEN)

	for i: int in 5:
		var y := -0.812 + float(i) * 0.406

		for s: float in SEITEN:
			_b(k, Vector3(s * 0.257, y, 1.289),
				Vector3(0.327, 0.339, 0.057),
				LACK if (i + int(s)) % 3 else ROST)

			_schraube(k, Vector3(s * 0.365, y, 1.321),
				Vector3.BACK, 0.022)

	# Gegenläufig gestellte Auspuffarme.
	for s: float in SEITEN:
		_auspuffarm(k, s)

	# Hohl liegende Querträger an Ober- und Unterseite.
	for sy: float in SEITEN:
		_b(k, Vector3(0, sy * 1.087, 0.58),
			Vector3(1.26, 0.085, 1.11), EISEN)

		_b(k, Vector3(0, sy * 1.138, 0.58),
			Vector3(1.33, 0.047, 1.14), BRAUN)

	# Zwei gestützte Leitungen an der Rückseite.
	for s: float in SEITEN:
		_rohr(k, PackedVector3Array([
			Vector3(s * 0.28, 0.97, 1.255),
			Vector3(s * 0.45, 0.91, 1.428),
			Vector3(s * 0.64, 0.65, 1.551),
			Vector3(s * 0.71, -0.62, 1.530),
			Vector3(s * 0.46, -0.91, 1.390),
			Vector3(s * 0.28, -0.97, 1.255),
		]), 0.035, KUPFER, 8)

		_stab(k, Vector3(s * 0.42, 0, 1.25),
			Vector3(s * 0.685, 0, 1.535),
			0.032, STAHL)

	_schild(k, Vector3(0.0, -0.63, 1.359),
		0.31, 0.135, CREME)


static func _auspuffarm(k: MeshKit, s: float) -> void:
	# Die Achse verläuft vom Mittelblock nach außen und nach achtern.
	var wurzel := Vector3(s * 0.32, 0, 0.36)
	var mund := Vector3(s * 1.49, 0.04, 2.09)

	var d := mund - wurzel
	var z := d.normalized()
	var x := Vector3.UP.cross(z).normalized()
	var y := z.cross(x).normalized()

	var basis := Basis(x, y, z)
	basis = basis * Basis(Vector3.BACK, deg_to_rad(-s * 8.0))

	k.push_x(Transform3D(basis, wurzel))

	var l := d.length()

	# Hochkant ovaler, leerer Schacht mit rechteckig gerundeten Ecken.
	var aussen := MeshKit.round_rect(0.728, 1.405, 0.308, 4)
	var innen := MeshKit.round_rect(0.635, 1.312, 0.262, 4)

	_stoff(k, DUNKEL)
	k.push(Vector3(0, 0, l * 0.50))
	k.frame(aussen, innen, l)
	k.pop()

	# Dunkler Kanalgrund und langgezogene Glutstreifen.
	_stoff(k, SCHLUND)
	k.push(Vector3(0, 0, 0.086))
	k.extrude(MeshKit.round_rect(0.664, 1.336, 0.27, 4), 0.091, 0.0)
	k.pop()

	for i: int in 3:
		var xx := float(i - 1) * 0.167
		var h := 1.08 if i == 1 else 0.91

		_b(k, Vector3(xx, 0, 0.145),
			Vector3(0.129, h, 0.051), GLUT_ROT)

		_b(k, Vector3(xx, 0, 0.175),
			Vector3(0.088, h * 0.84, 0.023), GLUT)

		_b(k, Vector3(xx, 0, 0.191),
			Vector3(0.043, h * 0.54, 0.016),
			GLUT_WEISS if i == 1 else GLUT_HELL)

	# Drei kräftige Rohrschellen mit eigenen Spannstücken.
	for i: int in 3:
		var t := [0.20, 0.54, 0.87]
		var zz := l * float(t[i])

		_stoff(k, ROST if i == 1 else BRAUN)
		k.push(Vector3(0, 0, zz))

		k.frame(
			MeshKit.round_rect(0.824, 1.503, 0.351, 4),
			MeshKit.round_rect(0.711, 1.389, 0.300, 4),
			0.118
		)

		k.pop()

		_b(k, Vector3(s * 0.423, 0, zz),
			Vector3(0.095, 0.235, 0.153), EISEN)

		for sy: float in SEITEN:
			_schraube(k, Vector3(s * 0.474, sy * 0.066, zz),
				Vector3.RIGHT * s, 0.027)

	# Auslasskragen aus zwei unterschiedlichen Stahlsorten.
	_stoff(k, HITZE)
	k.push(Vector3(0, 0, l - 0.026))
	k.frame(
		MeshKit.round_rect(0.842, 1.517, 0.350, 5),
		MeshKit.round_rect(0.606, 1.276, 0.233, 5),
		0.126
	)
	k.pop()

	_stoff(k, STAHL)
	k.push(Vector3(0, 0, l + 0.055))
	k.frame(
		MeshKit.round_rect(0.781, 1.458, 0.325, 5),
		MeshKit.round_rect(0.672, 1.347, 0.269, 5),
		0.048
	)
	k.pop()

	# Flache Führungslamellen im hochkant stehenden Schlund.
	for i: int in 4:
		var yy := -0.429 + float(i) * 0.286
		var w := 0.59 if i in [1, 2] else 0.55

		_b(k, Vector3(0, yy, l - 0.169),
			Vector3(w + 0.095, 0.029, 0.258), KERAMIK,
			0.0, Vector3(17.0, 0, 0))

		_rad(k, Vector3(0, yy, l - 0.22),
			Vector3.RIGHT, 0.022, 0.735, EISEN, 8)

	# Doppeltes Hitzeschutzblech wie an einem schweren Fernlastwagen.
	# Seitlich bleibt ein durchgehender Luftspalt sichtbar.
	for sy: float in SEITEN:
		_b(k, Vector3(0, sy * 0.812, l * 0.555),
			Vector3(0.967, 0.022, l * 0.936),
			EISEN)

		_b(k, Vector3(0, sy * 0.884, l * 0.555),
			Vector3(1.015, 0.014, l * 0.960),
			LACK if sy > 0.0 else BRAUN)

		for i: int in 4:
			var zz := l * (0.15 + float(i) * 0.275)

			_b(k, Vector3(0, sy * 0.826, zz),
				Vector3(0.865, 0.141, 0.055), ROST)

			for sx: float in SEITEN:
				_schraube(k, Vector3(sx * 0.35, sy * 0.899, zz),
					Vector3.UP * sy, 0.022)

		_b(k, Vector3(0, sy * 0.858, l * 1.030),
			Vector3(1.031, 0.097, 0.043), ROST)

		_naht(k,
			Vector3(-0.44, sy * 0.888, l * 1.013),
			Vector3(0.44, sy * 0.888, l * 1.013),
			0.010)

	# Längsrippen mit plastischem Abstand zum Rohrmantel.
	for i: int in 5:
		var yy := -0.530 + float(i) * 0.265
		var xx := s * (0.365 if i in [1, 2, 3] else 0.319)

		_b(k, Vector3(xx, yy, l * 0.51),
			Vector3(0.080, 0.060, l * 0.94),
			ROST if i % 2 else EISEN)

	# Aus dem äußeren Schutzblech herausgestellte Lüftungskiemen.
	for i: int in 7:
		var zz := 0.38 + float(i) * 0.202

		_b(k, Vector3(s * 0.433, 0.24, zz),
			Vector3(0.076, 0.249, 0.074),
			GRUND if i == 3 else BRAUN,
			0.0, Vector3(0, s * 21.0, 0))

	# Durchgehende Halteleiste für die Kiemen.
	_b(k, Vector3(s * 0.398, 0.24, l * 0.50),
		Vector3(0.067, 0.286, l * 0.76), DUNKEL)

	k.pop()

	# Außenliegende Streben zwischen Hauptrahmen und Schutzblechen.
	for sy: float in SEITEN:
		var a := Vector3(s * 0.43, sy * 1.018, 0.16)
		var b := wurzel + basis * Vector3(0, sy * 0.823, l * 0.73)
		var c := wurzel + basis * Vector3(0, sy * 0.823, l * 0.26)

		_traeger(k, a, b, 0.105, 0.096, BRAUN)
		_traeger(k, a, c, 0.096, 0.083, STAHL)

		_naht(k, b - basis.x * 0.075,
			b + basis.x * 0.075, 0.013)

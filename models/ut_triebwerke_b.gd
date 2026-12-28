extends RefCounted

## HBS FERNFAHRER B
##
## Schräger Doppelauspuff mit freiliegendem Kühlgerippe.
## Überarbeitung des mittleren Verbindungsstücks.
##
## Drei übereinanderliegende Kühlpakete mit insgesamt 36 einzelnen
## Stahlrippen, zwei Verteilerbrücken, freiliegenden Kupferleitungen,
## verschraubten Kopfstücken und einem dunklen, kantigen Kern.
##
## Vorbild für die Form sind schwere, bodengebundene Kühlaggregate
## mit eng gestapelten Rippen und massiven Flanschverbindungen.
##
## Auspuffarme, Anschlussfläche, Neigung, Hitzeschutzbleche,
## Glutkörper, Schellen und äußere Verstrebungen entsprechen
## der ursprünglichen Ausführung des HBS Fernfahrer.
##
## Ursprung Mitte Anschlussfläche, Z = 0.
## Ausströmrichtung +Z, Oberseite +Y. Maße in Metern.
## Eigenständiges Modell, ausschließlich mit MeshKit aufgebaut.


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

const RIPPEN_PRO_PAKET := 12
const RIPPEN_ABSTAND := 0.048
const RIPPEN_DICKE := 0.014
const PAKET_ABSTAND := 0.650


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"tw_seitenauspuff_b",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"tw_seitenauspuff_b":
			_seitenauspuff_b(k)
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


# ===========================================================================
# HBS FERNFAHRER B
# ===========================================================================

static func _seitenauspuff_b(k: MeshKit) -> void:
	# Originaler Anschlussschacht.
	# Die Anschlussfläche am Schiff bleibt unverändert.
	_rahmen(k, Vector3(0, 0, 0.62),
		1.014, 2.231, 0.108, 1.24, BRAUN)

	_b(k, Vector3(0, 0, 0.068),
		Vector3(1.035, 2.258, 0.136), DUNKEL)

	# Neues Mittelstück.
	_kuehlgerippe(k)

	# Gegenläufig gestellte Auspuffarme der ursprünglichen Ausführung.
	for s: float in SEITEN:
		_auspuffarm(k, s)

	# Originale Querträger an Ober- und Unterseite.
	for sy: float in SEITEN:
		_b(k, Vector3(0, sy * 1.087, 0.58),
			Vector3(1.26, 0.085, 1.11), EISEN)

		_b(k, Vector3(0, sy * 1.138, 0.58),
			Vector3(1.33, 0.047, 1.14), BRAUN)

	# Die beiden ursprünglichen äußeren Kupferleitungen.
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


# ===========================================================================
# Neues Mittelstück
#
# Der dunkle Kern ist zwischen den einzelnen Rippen sichtbar.
# Die horizontalen Rippen laufen nach achtern weit über den Kern hinaus.
# Abgeschrägte Ecken geben dem Paket eine schwere, gegossene Silhouette.
# Zwei breite Unterbrechungen nehmen die Verteiler auf.
# ===========================================================================

static func _kuehlgerippe(k: MeshKit) -> void:
	_kern(k)

	for paket: int in 3:
		var y := float(paket - 1) * PAKET_ABSTAND
		_rippenpaket(k, y, paket)

	for s: float in SEITEN:
		_verteiler(k, s)
		_kopfplatte(k, s)

	_kuehlleitungen(k)
	_zuganker(k)


# ---------------------------------------------------------------------------
# Kantiger Kern und Befestigung am ursprünglichen Anschlussrahmen
# ---------------------------------------------------------------------------

static func _kern(k: MeshKit) -> void:
	# Tief liegendes Schott hinter den Rippen.
	_b(k, Vector3(0, 0, 1.148),
		Vector3(0.934, 2.132, 0.112), GRUND, 0.012)

	# Zwei dunkle, tragende Wangen verbinden das Gerippe mit dem Schacht.
	for s: float in SEITEN:
		_b(k, Vector3(s * 0.395, 0, 1.146),
			Vector3(0.114, 2.054, 0.269), EISEN)

		_b(k, Vector3(s * 0.441, 0, 1.263),
			Vector3(0.073, 1.967, 0.082), BRAUN)

	# Der zentrale Kern besteht aus einem hohlen Mantel mit acht Ecken.
	# Die Profilkoordinaten beschreiben X und Z.
	var aussen := PackedVector2Array([
		Vector2(-0.253, -0.164),
		Vector2(0.253, -0.164),
		Vector2(0.308, -0.109),
		Vector2(0.308, 0.094),
		Vector2(0.245, 0.157),
		Vector2(-0.245, 0.157),
		Vector2(-0.308, 0.094),
		Vector2(-0.308, -0.109),
	])

	var innen := PackedVector2Array([
		Vector2(-0.224, -0.122),
		Vector2(0.224, -0.122),
		Vector2(0.266, -0.080),
		Vector2(0.266, 0.071),
		Vector2(0.222, 0.115),
		Vector2(-0.222, 0.115),
		Vector2(-0.266, 0.071),
		Vector2(-0.266, -0.080),
	])

	_stoff(k, DUNKEL)
	k.push(Vector3(0, 0, 1.208), Vector3(90, 0, 0))
	k.frame(aussen, innen, 2.025)
	k.pop()

	# Schmale Wärmeleitstege hinter den eigentlichen Lamellen.
	for x: float in [-0.216, 0.0, 0.216]:
		_b(k, Vector3(x, 0, 1.365),
			Vector3(0.045, 1.975, 0.044),
			HITZE if x == 0.0 else EISEN)

	# Durchgehende Schweißraupen an den Anschlusswangen.
	for s: float in SEITEN:
		_naht(k,
			Vector3(s * 0.419, -0.986, 1.297),
			Vector3(s * 0.419, 0.986, 1.297),
			0.010)


# ---------------------------------------------------------------------------
# Kühlrippen
# ---------------------------------------------------------------------------

static func _rippenpaket(
	k: MeshKit,
	mitte_y: float,
	paket: int
) -> void:
	for i: int in range(RIPPEN_PRO_PAKET):
		var y := mitte_y + (
			float(i) - float(RIPPEN_PRO_PAKET - 1) * 0.5
		) * RIPPEN_ABSTAND

		var breite := 0.492
		var tiefe := 0.255
		var farbe := EISEN

		# Etwas stärkere Abschlussrippen fassen jedes Paket ein.
		if i == 0 or i == RIPPEN_PRO_PAKET - 1:
			breite = 0.508
			tiefe = 0.267
			farbe = STAHL
		elif (i + paket) % 5 == 0:
			farbe = DUNKEL
		elif (i + paket * 2) % 7 == 0:
			farbe = HITZE

		# Einzelne ausgetauschte oder am Rand eingedrückte Rippen.
		var ecke_links := 0.078
		var ecke_rechts := 0.078

		if paket == 2 and i == 8:
			ecke_links = 0.139
			farbe = DUNKEL

		if paket == 0 and i == 3:
			ecke_rechts = 0.122
			farbe = ROST

		if paket == 1 and i == 7:
			tiefe -= 0.021
			farbe = STAHL

		var kontur := PackedVector2Array([
			Vector2(-breite + 0.047, -0.167),
			Vector2(breite - 0.047, -0.167),
			Vector2(breite, -0.120),
			Vector2(breite, tiefe - ecke_rechts),
			Vector2(breite - ecke_rechts, tiefe),
			Vector2(-breite + ecke_links, tiefe),
			Vector2(-breite, tiefe - ecke_links),
			Vector2(-breite, -0.120),
		])

		var dicke := RIPPEN_DICKE

		if i == 0 or i == RIPPEN_PRO_PAKET - 1:
			dicke = 0.022

		# Jedes Kühlblech ist ein eigener geschlossener Körper.
		_blech(k, Vector3(0, y, 1.254),
			kontur, dicke, farbe, Vector3(90, 0, 0))

		# Blank gescheuerte Stirnkanten, abschnittsweise erhalten.
		if i % 3 == 1:
			var laenge := 0.462 + float((i + paket) % 3) * 0.070
			var x := 0.036 if paket == 1 else -0.023

			_b(k, Vector3(x, y, 1.254 + tiefe - 0.002),
				Vector3(laenge, 0.010, 0.012), STAHL)


# ---------------------------------------------------------------------------
# Verteiler zwischen den Kühlpaketen
# ---------------------------------------------------------------------------

static func _verteiler(k: MeshKit, s: float) -> void:
	var y := s * 0.325

	# Querliegender Verteiler mit dunkler rückwärtiger Fassung.
	_b(k, Vector3(0, y, 1.344),
		Vector3(0.923, 0.083, 0.218), DUNKEL)

	_b(k, Vector3(0, y, 1.449),
		Vector3(0.881, 0.071, 0.065),
		GRUND if s > 0.0 else BRAUN)

	# Freiliegende quer verlaufende Sammelleitung.
	_rad(k, Vector3(0, y, 1.482),
		Vector3.RIGHT, 0.033, 0.896, KUPFER, 10)

	# Drei Schellen halten das Rohr an der Verteilerbrücke.
	for x: float in [-0.340, 0.0, 0.340]:
		_rad(k, Vector3(x, y, 1.482),
			Vector3.RIGHT, 0.046, 0.042, EISEN, 8)

		_b(k, Vector3(x, y, 1.444),
			Vector3(0.046, 0.085, 0.071), STAHL)

	# Seitlich herausragende Verteilerköpfe.
	for sx: float in SEITEN:
		var x := sx * 0.456

		_rad(k, Vector3(x, y, 1.482),
			Vector3.RIGHT, 0.047, 0.087, BRAUN, 8)

		_rad(k, Vector3(sx * 0.503, y, 1.482),
			Vector3.RIGHT, 0.039, 0.029, MESSING, 6)

		# Kurzer Anschluss an die äußeren Kupferleitungen.
		var ziel_x := 0.658 if s > 0.0 else 0.694
		var ziel_z := 1.546 if s > 0.0 else 1.535

		_stab(k,
			Vector3(sx * 0.507, y, 1.482),
			Vector3(sx * ziel_x, y, ziel_z),
			0.022, KUPFER, 8)


# ---------------------------------------------------------------------------
# Verschraubte Kopfstücke oben und unten
# ---------------------------------------------------------------------------

static func _kopfplatte(k: MeshKit, s: float) -> void:
	var y := s * 1.002

	var kontur := PackedVector2Array([
		Vector2(-0.421, -0.218),
		Vector2(0.421, -0.218),
		Vector2(0.493, -0.146),
		Vector2(0.493, 0.116),
		Vector2(0.399, 0.210),
		Vector2(-0.399, 0.210),
		Vector2(-0.493, 0.116),
		Vector2(-0.493, -0.146),
	])

	_blech(k, Vector3(0, y, 1.240),
		kontur, 0.086,
		BRAUN if s > 0.0 else ROST,
		Vector3(90, 0, 0))

	# Dunkle Dichtfuge und aufgesetzte Stahlleiste.
	_b(k, Vector3(0, y, 1.452),
		Vector3(0.763, 0.073, 0.022), DUNKEL)

	_b(k, Vector3(0, y, 1.472),
		Vector3(0.786, 0.088, 0.035), EISEN)

	for x: float in [-0.327, -0.109, 0.109, 0.327]:
		_schraube(k, Vector3(x, y, 1.489),
			Vector3.BACK, 0.024)

	# Zwei Rohranschlüsse mit verschraubten Flanschen.
	for sx: float in SEITEN:
		var x := sx * 0.280

		_rad(k, Vector3(x, s * 0.977, 1.269),
			Vector3.UP, 0.086, 0.074, DUNKEL, 10)

		_rad(k, Vector3(x, s * 1.059, 1.269),
			Vector3.UP, 0.093, 0.044, STAHL, 10)

		_rad(k, Vector3(x, s * 1.089, 1.269),
			Vector3.UP, 0.056, 0.036, BRAUN, 8)

		for i: int in 4:
			var a := TAU * float(i) / 4.0 + PI * 0.25

			var p := Vector3(
				x + cos(a) * 0.073,
				s * 1.081,
				1.269 + sin(a) * 0.073
			)

			_schraube(k, p, Vector3.UP * s, 0.016, EISEN)

	# Schweißnaht zwischen Verbindungsstück und Querträger.
	_naht(k,
		Vector3(-0.384, s * 1.045, 1.117),
		Vector3(0.384, s * 1.045, 1.117),
		0.012)


# ---------------------------------------------------------------------------
# Leitungen und Zuganker des Kühlgerippes
# ---------------------------------------------------------------------------

static func _kuehlleitungen(k: MeshKit) -> void:
	# Zwei senkrechte, vor dem Rippenpaket verlaufende Rückläufe.
	# Ihre Bögen verschwinden oben und unten in den Kopfstücken.
	for s: float in SEITEN:
		var x := s * 0.378

		_rohr(k, PackedVector3Array([
			Vector3(s * 0.278, 1.008, 1.358),
			Vector3(s * 0.352, 1.008, 1.508),
			Vector3(x, 0.963, 1.555),
			Vector3(x, 0.882, 1.562),
			Vector3(x, 0.350, 1.562),
			Vector3(x, -0.350, 1.562),
			Vector3(x, -0.882, 1.562),
			Vector3(x, -0.963, 1.555),
			Vector3(s * 0.352, -1.008, 1.508),
			Vector3(s * 0.278, -1.008, 1.358),
		]), 0.019, KUPFER, 8)

		for sy: float in SEITEN:
			var y := sy * 0.325

			_b(k, Vector3(x, y, 1.524),
				Vector3(0.052, 0.071, 0.099), EISEN)

			_rad(k, Vector3(x, y, 1.562),
				Vector3.UP, 0.033, 0.065, MESSING, 8)

			_schraube(k, Vector3(x, y, 1.591),
				Vector3.BACK, 0.017, DUNKEL)

	# Kleine Überbrückung am unteren Verteiler.
	_rohr(k, PackedVector3Array([
		Vector3(-0.176, -0.325, 1.479),
		Vector3(-0.176, -0.325, 1.547),
		Vector3(-0.132, -0.325, 1.586),
		Vector3(0.132, -0.325, 1.586),
		Vector3(0.176, -0.325, 1.547),
		Vector3(0.176, -0.325, 1.479),
	]), 0.016, STAHL, 6)

	# Kleines, auf den unteren Verteiler geschraubtes Typenschild.
	_b(k, Vector3(0, -0.325, 1.607),
		Vector3(0.240, 0.088, 0.027), BRAUN)

	_schild(k, Vector3(0, -0.325, 1.622),
		0.213, 0.064, CREME)


static func _zuganker(k: MeshKit) -> void:
	# Zwei durchgehende Stahlstäbe verspannen die Rippenpakete.
	# Zwischen den Blechen bleiben die Stäbe einzeln sichtbar.
	for s: float in SEITEN:
		var x := s * 0.277

		_rad(k, Vector3(x, 0, 1.440),
			Vector3.UP, 0.015, 2.037, STAHL, 8)

		for sy: float in SEITEN:
			_rad(k, Vector3(x, sy * 0.946, 1.440),
				Vector3.UP, 0.033, 0.044, DUNKEL, 8)

			_rad(k, Vector3(x, sy * 0.967, 1.440),
				Vector3.UP, 0.027, 0.040, STAHL, 6)


# ===========================================================================
# Ursprüngliche Auspuffarme des HBS Fernfahrer
# ===========================================================================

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
		var t: Array[float] = [0.20, 0.54, 0.87]
		var zz := l * t[i]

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

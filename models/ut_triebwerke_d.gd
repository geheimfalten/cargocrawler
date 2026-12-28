extends RefCounted

## TKM WALZWERK D
##
## Kompaktes Schlitztriebwerk mit einem einzigen durchgehenden
## Auslass und schräg eingesetzten Führungslamellen.
##
## Zwei geschlossene, nach außen abfallende Stahlbacken bestimmen
## die Silhouette. Die Lamellen liegen zurückgesetzt im Schubkanal.
## Große, ruhige Verkleidungsflächen verdecken die Tragstruktur.
##
## Ursprung Mitte Anschlussfläche, Z = 0.
## Ausströmrichtung +Z, Oberseite +Y.
## Anschlussachsen X = +/-1,755 m und Y = +/-0,980 m.
## Außenmaß 3,946 x 2,360 x 1,9055 m.
##
## Alle Maße in Metern. Einzelne geschlossene Schnittkörper.
## Keine externen Modelle oder Materialbibliotheken.


# ===========================================================================
# Materialien
# ===========================================================================

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")

const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const SCHWARZ := Color("1a1d1f")
const GRAPHIT := Color("2c3235")
const NAHT := Color("777b78")
const KUPFER := Color("ae7049")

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

# Gemeinsame Schnitt- und Kontaktebenen.
const INNEN_X := 1.6125
const AUSSEN_X := 1.973
const SCHLITZ_Y := 0.270
const DACH_Y := 1.110
const ENDE_Z := 1.9055

const LAMELLEN := 32
const RASTER := 0.094
const STEG := 0.022
const SCHRAEGE := 0.052


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"tw_plasmaschlitz_d",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"tw_plasmaschlitz_d":
			_plasmaschlitz_d(k)
		_:
			push_error("Unbekanntes Triebwerk: " + id)

	if k.tri_count() > BUDGET:
		push_warning(
			"%s: %d Dreiecke, vorgesehen sind höchstens %d." %
			[id, k.tri_count(), BUDGET]
		)

	return k


# ===========================================================================
# Grundformen
# ===========================================================================

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [LACK, BRAUN, ROST, GRUND]:
		k.mat(c, 0.10, 0.72)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, KUPFER]:
		k.mat(c, 0.80, 0.40)
	elif c == GRAPHIT:
		k.mat(c, 0.82, 0.36)
	elif c == SCHWARZ:
		k.mat(c, 0.08, 0.78)
	elif c in [HITZE, ZUNDER]:
		k.mat(c, 0.58, 0.61)
	elif c in [KERAMIK, ASCHE]:
		k.mat(c, 0.12, 0.83)
	elif c in [RUSS, SCHLUND]:
		k.mat(c, 0.04, 0.94)
	elif c == GLUT_DUNKEL:
		k.mat(c, 0.03, 0.48, 0.18)
	elif c == GLUT_ROT:
		k.mat(c, 0.03, 0.43, 0.38)
	elif c == GLUT:
		k.mat(c, 0.03, 0.39, 0.62)
	elif c == GLUT_HELL:
		k.mat(c, 0.03, 0.37, 0.78)
	elif c in [GLUT_WEISS, GLUT_KERN]:
		k.mat(c, 0.03, 0.35, 1.0)
	else:
		k.mat(c, 0.08, 0.72)


static func _b(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase := 0.0
) -> void:
	_stoff(k, c)
	k.push(p)
	k.box(mass, fase)
	k.pop()


## Quader zwischen sechs festgelegten Grenzflächen.
static func _block(
	k: MeshKit,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	fase := 0.0
) -> void:
	var a := Vector3(x0, y0, z0)
	var b := Vector3(x1, y1, z1)

	_b(k, (a + b) * 0.5, b - a, c, fase)


## Spiegelung eines Bauteils an der horizontalen Mittelebene.
static func _paar_y(
	k: MeshKit,
	s: float,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	fase := 0.0
) -> void:
	_block(k,
		x0, x1,
		minf(s * y0, s * y1),
		maxf(s * y0, s * y1),
		z0, z1, c, fase)


## Spiegelung eines Bauteils an der senkrechten Mittelebene.
static func _paar_x(
	k: MeshKit,
	s: float,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	fase := 0.0
) -> void:
	_block(k,
		minf(s * x0, s * x1),
		maxf(s * x0, s * x1),
		y0, y1,
		z0, z1, c, fase)


## Geschlossener Profilkörper zwischen zwei X-Ebenen.
## Die Kontur wird als Folge von (Z, Y) angegeben.
static func _profil_x(
	k: MeshKit,
	x0: float,
	x1: float,
	kontur: PackedVector2Array,
	c: Color
) -> void:
	var poly := PackedVector2Array()

	for q: Vector2 in kontur:
		poly.push_back(Vector2(-q.x, q.y))

	_stoff(k, c)
	k.push(
		Vector3((x0 + x1) * 0.5, 0, 0),
		Vector3(0, 90, 0)
	)
	k.extrude(poly, x1 - x0, 0.0)
	k.pop()


## Geschlossener Profilkörper zwischen zwei Z-Ebenen.
static func _profil_z(
	k: MeshKit,
	z0: float,
	z1: float,
	kontur: PackedVector2Array,
	c: Color
) -> void:
	_stoff(k, c)
	k.push(Vector3(0, 0, (z0 + z1) * 0.5))
	k.extrude(kontur, z1 - z0, 0.0)
	k.pop()


## Kurze, stumpfe Schweißraupe an einer rechtwinkligen Innenkante.
static func _kehlnaht(
	k: MeshKit,
	x0: float,
	x1: float,
	y: float,
	z: float,
	sy: float,
	sz: float,
	r: float
) -> void:
	var profil := PackedVector2Array([
		Vector2(z, y),
		Vector2(z + sz * r, y),
		Vector2(z + sz * r * 0.42, y + sy * r * 0.42),
		Vector2(z, y + sy * r),
	])

	_profil_x(k, x0, x1, profil, NAHT)


# ===========================================================================
# Gesamtaufbau
# ===========================================================================

static func _plasmaschlitz_d(k: MeshKit) -> void:
	_anschluss(k)
	_kammer(k)
	_glut(k)
	_gitter(k)

	for s: float in SEITEN:
		_backe(k, s)
		_tragwerk(k, s)
		_haube(k, s)
		_seitenwange(k, s)


# ===========================================================================
# 01 — Anschluss
#
# Die Befestigung bleibt an den ursprünglichen vier Auflageachsen.
# Die langen Querauflagen enden an den seitlichen Anschlussblöcken.
# ===========================================================================

static func _anschluss(k: MeshKit) -> void:
	for s: float in SEITEN:
		_b(k, Vector3(s * 1.755, 0, 0.178),
			Vector3(0.285, 2.310, 0.356),
			BRAUN, 0.017)

		_b(k, Vector3(0, s * 0.980, 0.096),
			Vector3(3.225, 0.260, 0.192),
			DUNKEL)

	# Rumpfseitiges Schott.
	_block(k,
		-INNEN_X, INNEN_X,
		-0.850, 0.850,
		0.047, 0.059, DUNKEL)

	# Fünf tiefe Spanten hinter der Brennkammer.
	for x: float in [-1.466, -0.755, 0.0, 0.755, 1.466]:
		_b(k, Vector3(x, 0, 0.1555),
			Vector3(0.058, 1.700, 0.193),
			EISEN)

	# Schmale Seitenabschlüsse des Anschlussraums.
	for s: float in SEITEN:
		_paar_x(k, s,
			1.5985, INNEN_X,
			-0.850, 0.850,
			0.059, 0.252, GRAPHIT)


# ===========================================================================
# 02 — Schubkammer
#
# Ein einziger, quer durchlaufender Kanal.
# Die seitlichen Kammerwände sind Bestandteil der Außenwangen.
# ===========================================================================

static func _kammer(k: MeshKit) -> void:
	# Trennschott zwischen Anschlussraum und Arbeitsbereich.
	_block(k,
		-INNEN_X, INNEN_X,
		-0.850, 0.850,
		0.252, 0.266, SCHLUND)

	for s: float in SEITEN:
		# Innere Kanalwand bis zur massiven Austrittsbacke.
		_paar_y(k, s,
			-INNEN_X, INNEN_X,
			SCHLITZ_Y, 0.302,
			0.266, 1.380, HITZE)

		# Kleine Anzahl großer Hitzeschutzplatten.
		# Die Fugen liegen offen und bleiben beim Schnitt sichtbar.
		for i: int in 4:
			var z0 := 0.354 + float(i) * 0.254
			var z1 := z0 + 0.238

			_paar_y(k, s,
				-1.574, 1.574,
				0.256, SCHLITZ_Y,
				z0, z1,
				ZUNDER if i < 2 else KERAMIK)

		# Verdeckter Wärmetauscher direkt hinter der Kanalwand.
		_paar_y(k, s,
			-1.563, 1.563,
			0.302, 0.338,
			0.326, 1.245, DUNKEL)

		# Acht einfache, getrennte Wärmeleitblöcke.
		for i: int in 8:
			var x := -1.330 + float(i) * 0.380

			_b(k, Vector3(x, s * 0.375, 0.802),
				Vector3(0.338, 0.074, 0.702),
				ZUNDER if i % 3 == 0 else EISEN)


# ===========================================================================
# 03 — Glutbett
#
# Die Glut erscheint aus der Entfernung als ruhiger, horizontaler Strich.
# In der Nahansicht werden die einzelnen Heizsegmente sichtbar.
# ===========================================================================

static func _glut(k: MeshKit) -> void:
	# Dunkelroter Grundkörper.
	_block(k,
		-1.590, 1.590,
		-0.247, 0.247,
		0.266, 0.292, GLUT_DUNKEL)

	# Durchgehende heiße Fläche.
	_block(k,
		-1.565, 1.565,
		-0.189, 0.189,
		0.292, 0.310, GLUT_ROT)

	_block(k,
		-1.536, 1.536,
		-0.126, 0.126,
		0.310, 0.324, GLUT)

	# Segmentierter Kern mit nur geringer Helligkeitsschwankung.
	for i: int in 16:
		var x := -1.410 + float(i) * 0.188
		var h := 0.133

		if i in [0, 15]:
			h = 0.086
		elif i in [1, 14]:
			h = 0.108

		_b(k, Vector3(x, 0, 0.330),
			Vector3(0.176, h, 0.012),
			GLUT_HELL)

		_b(k, Vector3(x, 0, 0.341),
			Vector3(0.153, h * 0.49, 0.010),
			GLUT_WEISS if i in [0, 1, 14, 15] else GLUT_KERN)


# ===========================================================================
# 04 — Durchgehendes Auslassgitter
#
# Eine einzige Reihe tief eingesetzter Lamellen.
# Alle Lamellen laufen parallel und besitzen dieselbe Neigung.
# Der freie Abstand zwischen den Lamellen beträgt 72 mm.
# Die Lamellen sind mit beiden Stahlbacken verbunden.
# ===========================================================================

static func _gitter(k: MeshKit) -> void:
	for i: int in range(LAMELLEN):
		var x := (
			float(i) - float(LAMELLEN - 1) * 0.5
		) * RASTER

		var halb := STEG * 0.5

		var kontur := PackedVector2Array([
			Vector2(x - SCHRAEGE - halb, -SCHLITZ_Y),
			Vector2(x - SCHRAEGE + halb, -SCHLITZ_Y),
			Vector2(x + SCHRAEGE + halb, SCHLITZ_Y),
			Vector2(x + SCHRAEGE - halb, SCHLITZ_Y),
		])

		# Die Lamellen verschwinden hinter den vorstehenden Backen.
		_profil_z(k, 1.408, 1.674, kontur, GRAPHIT)


# ===========================================================================
# 05 — Geschmiedete Austrittsbacken
#
# Zwei breite Stahlkörper bilden das eigentliche Gesicht des Triebwerks.
# Die Außenseite steigt vom Schlitz in einer einzigen Schräge an.
# Keine nach innen ragenden Spitzen und keine aufgesetzten Zierleisten.
# ===========================================================================

static func _backe(k: MeshKit, s: float) -> void:
	var profil := PackedVector2Array([
		Vector2(1.380, s * SCHLITZ_Y),
		Vector2(ENDE_Z, s * SCHLITZ_Y),
		Vector2(ENDE_Z, s * 0.344),
		Vector2(1.860, s * 0.389),
		Vector2(1.568, s * 0.623),
		Vector2(1.380, s * 0.623),
	])

	_profil_x(k, -INNEN_X, INNEN_X, profil, EISEN)

	# Die Schweißfuge bleibt im Übergang zur Tragplatte sichtbar.
	_kehlnaht(k,
		-1.570, 1.570,
		s * 0.623, 1.420,
		s, 1.0, 0.016)


# ===========================================================================
# 06 — Innere Tragstruktur
#
# Vier schwere Lastpfade je Hälfte.
# Sie sind beim Blick von außen weitgehend verdeckt.
# ===========================================================================

static func _tragwerk(k: MeshKit, s: float) -> void:
	# Die vordere Auflage trägt den unteren Teil des Lastkastens.
	_paar_y(k, s,
		-INNEN_X, INNEN_X,
		0.850, 1.070,
		0.192, 0.310, BRAUN)

	# Durchgehende innere Tragplatte.
	_paar_y(k, s,
		-INNEN_X, INNEN_X,
		0.623, 0.663,
		0.310, 1.420, DUNKEL)

	# Verbindung der Tragplatte zum Anschlussschott.
	_paar_y(k, s,
		-INNEN_X, INNEN_X,
		0.623, 0.850,
		0.266, 0.310, EISEN)

	# Der obere Gurt endet vor der abfallenden Außenhaut.
	_paar_y(k, s,
		-INNEN_X, INNEN_X,
		1.020, 1.070,
		0.310, 1.070, DUNKEL)

	for x: float in [-1.416, -0.472, 0.472, 1.416]:
		# Massive, stumpf auslaufende Laststege.
		var steg := PackedVector2Array([
			Vector2(0.310, s * 0.663),
			Vector2(1.420, s * 0.663),
			Vector2(1.420, s * 0.717),
			Vector2(1.070, s * 1.020),
			Vector2(0.310, s * 1.020),
		])

		_profil_x(k, x - 0.048, x + 0.048, steg, EISEN)

		# Kurzer Stützfuß zwischen Wärmeblockraum und Backe.
		_paar_y(k, s,
			x - 0.048, x + 0.048,
			0.430, 0.623,
			1.265, 1.380, DUNKEL)

	# Seitlich zugänglicher Hohlraum unter der Tragplatte.
	for sx: float in SEITEN:
		_b(k,
			Vector3(sx * 1.585, s * 0.4625, 0.823),
			Vector3(0.055, 0.321, 1.114), GRAPHIT)


# ===========================================================================
# 07 — Gefaltete Außenhaube
#
# Zwei große Blechschalen je Hälfte.
# Eine zurückhaltende orange Maschinenabdeckung sitzt rumpfseitig.
# Der heiße hintere Bereich bleibt graphitfarben.
# ===========================================================================

static func _haube(k: MeshKit, s: float) -> void:
	# Flache Maschinenabdeckung.
	_paar_y(k, s,
		-INNEN_X, INNEN_X,
		1.070, DACH_Y,
		0.192, 0.770,
		LACK if s > 0.0 else BRAUN)

	# Zweite, dunklere Abdeckung über dem Wärmetauscher.
	_paar_y(k, s,
		-INNEN_X, INNEN_X,
		1.070, DACH_Y,
		0.770, 1.070, GRAPHIT)

	# Abgekantete Außenhaut mit einer durchgehenden Schrägfläche.
	# Ihre innere Kontur läuft oberhalb der Laststege.
	var haut := PackedVector2Array([
		Vector2(1.070, s * 1.070),
		Vector2(1.070, s * DACH_Y),
		Vector2(1.559, s * 0.688),
		Vector2(1.559, s * 0.623),
		Vector2(1.523, s * 0.623),
		Vector2(1.523, s * 0.672),
	])

	_profil_x(k, -INNEN_X, INNEN_X, haut, GRAPHIT)


# ===========================================================================
# 08 — Seitliche Stahlwangen
#
# Jede Wange besitzt eine innere Wand, einen hohlen Lastkasten
# und eine bündige äußere Stahlplatte.
# Die Außenkontur läuft am Auslass nach innen zurück.
# ===========================================================================

static func _seitenwange(k: MeshKit, s: float) -> void:
	var innen := PackedVector2Array([
		Vector2(0.356, -1.110),
		Vector2(1.070, -1.110),
		Vector2(1.570, -0.704),
		Vector2(1.858, -0.391),
		Vector2(1.858, 0.391),
		Vector2(1.570, 0.704),
		Vector2(1.070, 1.110),
		Vector2(0.356, 1.110),
	])

	_profil_x(k,
		minf(s * INNEN_X, s * 1.649),
		maxf(s * INNEN_X, s * 1.649),
		innen, DUNKEL)

	# Der Schubkanal erhält am Ausgang zwei stumpfe Endflächen.
	_paar_x(k, s,
		INNEN_X, 1.649,
		-0.344, 0.344,
		1.858, ENDE_Z, HITZE)

	# Zwei tragende Profile bilden die obere und untere Kante.
	for sy: float in SEITEN:
		var gurt := PackedVector2Array([
			Vector2(0.356, sy * 0.976),
			Vector2(1.010, sy * 0.976),
			Vector2(1.460, sy * 0.606),
			Vector2(1.522, sy * 0.678),
			Vector2(1.040, sy * 1.110),
			Vector2(0.356, sy * 1.110),
		])

		_profil_x(k,
			minf(s * 1.649, s * 1.907),
			maxf(s * 1.649, s * 1.907),
			gurt, EISEN)

	# Stirnseitige Wand des seitlichen Lastkastens.
	_paar_x(k, s,
		1.649, 1.907,
		-0.976, 0.976,
		0.356, 0.411, BRAUN)

	# Zwei Stützbleche im Inneren der Wange.
	for z: float in [0.638, 0.920]:
		_b(k, Vector3(s * 1.778, 0, z),
			Vector3(0.258, 1.952, 0.034), DUNKEL)

	# Die vordere Stützwand bleibt von den schrägen Gurten frei.
	_paar_x(k, s,
		1.649, 1.907,
		-0.565, 0.565,
		1.375, 1.432, EISEN)

	# Gefaltete äußere Seitenplatte.
	var aussen := PackedVector2Array([
		Vector2(0.356, -1.110),
		Vector2(0.426, -1.180),
		Vector2(0.988, -1.180),
		Vector2(1.116, -1.087),
		Vector2(1.536, -0.711),
		Vector2(1.690, -0.492),
		Vector2(1.690, 0.492),
		Vector2(1.536, 0.711),
		Vector2(1.116, 1.087),
		Vector2(0.988, 1.180),
		Vector2(0.426, 1.180),
		Vector2(0.356, 1.110),
	])

	_profil_x(k,
		minf(s * 1.907, s * AUSSEN_X),
		maxf(s * 1.907, s * AUSSEN_X),
		aussen, EISEN)

	# Schräg auslaufender massiver Endblock.
	# Die innere Fläche sitzt auf der letzten Stützwand.
	var kopf := PackedVector2Array([
		Vector2(1.432, -0.565),
		Vector2(1.495, -0.565),
		Vector2(1.690, -0.370),
		Vector2(1.690, 0.370),
		Vector2(1.495, 0.565),
		Vector2(1.432, 0.565),
	])

	_profil_x(k,
		minf(s * 1.649, s * 1.907),
		maxf(s * 1.649, s * 1.907),
		kopf, GRAPHIT)

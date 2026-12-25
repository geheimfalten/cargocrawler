extends RefCounted
## Ostrava Bordbedarf – Haushaltsgeraete fuer die private Kabine.
## Alle Masse beziehen sich auf den unveraenderten Modulursprung.

const N := preload("res://models/norm.gd")

const CREME := Color("e8dcc2")
const HELL := Color("f4ead4")
const ALT := Color("cbbd9e")
const ROT := Color("7c3512")
const ROTHELL := Color("a6502b")
const SENF := Color("d1a332")
const MINT := Color("80bba4")
const DUNKEL := Color("382a24")
const FUGE := Color("68584a")
const SCHWARZ := Color("241f1c")
const GLAS := Color("305b61")
const BLAU := Color("599cb7")
const LICHT := Color("fff1c8")
const METALL := Color("a99d85")
const ORANGE := Color("ea7a26")
const V := Vector3.FORWARD
const U := Vector3.UP
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return [
		"os_pumpe",
		"os_akkubank",
		"os_verteiler",
		"os_wasseraufbereiter",
		"os_luftaufbereiter",
		"os_flutlicht",
		"os_funkgeraet",
		"os_pflanzregal"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"os_pumpe": _pumpe(k)
		"os_akkubank": _akkubank(k)
		"os_verteiler": _verteiler(k)
		"os_wasseraufbereiter": _wasseraufbereiter(k)
		"os_luftaufbereiter": _luftaufbereiter(k)
		"os_flutlicht": _flutlicht(k)
		"os_funkgeraet": _funkgeraet(k)
		"os_pflanzregal": _pflanzregal(k)
	return k


# Gemeinsame Spritzgussteile

static func _b(k: MeshKit, c: Color, p: Vector3, s: Vector3, fase := 0.008) -> void:
	k.mat(c, 0.0, 0.53).box(s, fase, p)


static func _rund(k: MeshKit, c: Color, p: Vector3, w: float, h: float, d: float, r: float, fase := 0.008) -> void:
	k.mat(c, 0.0, 0.48).push(p)
	k.extrude(MeshKit.round_rect(w, h, r, 3), d, fase, 42.0)
	k.pop()


static func _rand(k: MeshKit, c: Color, p: Vector3, w: float, h: float, r: float, dicke: float, tiefe: float) -> void:
	k.mat(c, 0.0, 0.47).push(p)
	k.frame(
		MeshKit.round_rect(w, h, r, 3),
		MeshKit.round_rect(w - dicke * 2.0, h - dicke * 2.0, maxf(0.004, r - dicke), 3),
		tiefe
	)
	k.pop()


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n := 16, fase := 0.004) -> void:
	k.mat(c, 0.0, 0.43).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _schrift(k: MeshKit, p: Vector3, text: String, h: float, c := CREME) -> void:
	k.mat(c, 0.0, 0.65).push(p, Vector3(0, 180, 0)).label(text, h).pop()


## p liegt auf der Vorderflaeche des Traegers.
static func _schild(k: MeshKit, p: Vector3, text: String, h: float, grund: Color, tinte: Color) -> void:
	var w := float(text.length()) * h * 0.86 + 0.036
	_rund(k, grund, p + V * 0.003, w, h + 0.029, 0.024, 0.012, 0.002)
	_schrift(k, p + V * 0.0158, text, h, tinte)


static func _marke(k: MeshKit, p: Vector3, h := 0.032) -> void:
	_schild(k, p, "OSTRAVA", h, ROT, HELL)


## Dunkle, in den Kunststoff eingelassene Lueftungsgaenge.
static func _schlitze(k: MeshKit, p: Vector3, anzahl: int, breite: float, abstand: float) -> void:
	for i: int in range(anzahl):
		var y := (float(i) - float(anzahl - 1) * 0.5) * abstand
		_b(k, DUNKEL, p + Vector3(0, y, -0.002), Vector3(breite, 0.022, 0.024), 0.006)


## Schnappzunge mit erhabenem Daumensteg.
static func _schnapper(k: MeshKit, p: Vector3, c := ALT) -> void:
	_b(k, FUGE, p + V * 0.003, Vector3(0.092, 0.105, 0.026), 0.009)
	_b(k, c, p + Vector3(0, -0.004, -0.014), Vector3(0.076, 0.087, 0.034), 0.009)
	_b(k, HELL, p + Vector3(0, -0.023, -0.031), Vector3(0.062, 0.021, 0.023), 0.005)


## Drehknopf mit festem Skalenring und angespritztem Zeiger.
## p bezeichnet die Oberflaeche des Bedienfelds.
static func _regler(k: MeshKit, p: Vector3, r: float, c: Color, winkel: float) -> void:
	k.push(p)
	_c(k, FUGE, Vector3(0, 0, -0.007), V, r * 1.28, 0.034, 24)
	_c(k, ALT, Vector3(0, 0, -0.019), V, r * 1.22, 0.031, 24)
	for i: int in range(9):
		var a := -128.0 + float(i) * 32.0
		k.push(Vector3.ZERO, Vector3(0, 0, a))
		_b(k, ROT if i == 8 else DUNKEL, Vector3(0, r * 1.085, -0.034), Vector3(0.012, r * 0.16, 0.021), 0.002)
		k.pop()
	_c(k, DUNKEL, Vector3(0, 0, -0.037), V, r * 0.95, 0.045, 20)
	k.push(Vector3.ZERO, Vector3(0, 0, winkel))
	_c(k, c, Vector3(0, 0, -0.065), V, r * 0.9, 0.072, 24, 0.012)
	_c(k, HELL, Vector3(0, 0, -0.091), V, r * 0.71, 0.034, 20, 0.007)
	_b(k, c, Vector3(0, r * 0.31, -0.105), Vector3(r * 0.22, r * 0.81, 0.026), 0.006)
	k.pop()
	k.pop()


## Die Montagekoordinaten der Wandgeraete liegen laut Norm hinter
## dem jeweiligen Huellmass. Nur die sichtbaren Laschen werden in Z
## auf die Gehaeuserueckseite eingelassen. Die Daten bleiben unveraendert.


# 1.20 x 1.30 x 1.00
static func _pumpe(k: MeshKit) -> void:
	# Breiter Standfuss mit vier dunklen Gummischuhen.
	_rund(k, DUNKEL, Vector3(0, -0.534, 0), 1.085, 0.155, 0.90, 0.055, 0.022)
	_rund(k, ROT, Vector3(0, -0.454, 0), 1.12, 0.185, 0.926, 0.065, 0.026)
	_rund(k, ALT, Vector3(0, -0.366, 0), 1.065, 0.078, 0.878, 0.034, 0.014)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b(k, DUNKEL, Vector3(sx * 0.462, -0.591, sz * 0.386), Vector3(0.15, 0.108, 0.16), 0.025)

	# Der geschwungene Pumpentopf zieht sich zum Sockel hin ein.
	k.push(Vector3(0, 0, 0.012), Vector3.ZERO, Vector3(1.0, 1.0, 0.82))
	k.mat(CREME, 0.0, 0.41)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.406),
		Vector2(0.355, -0.406),
		Vector2(0.393, -0.373),
		Vector2(0.406, -0.311),
		Vector2(0.433, -0.215),
		Vector2(0.481, -0.101),
		Vector2(0.496, 0.018),
		Vector2(0.489, 0.141),
		Vector2(0.465, 0.228),
		Vector2(0.419, 0.293),
		Vector2(0.354, 0.327),
		Vector2(0, 0.327)
	]), 28, 46.0)
	k.pop()

	# Seitlich angeformte Schultern tragen die Normflansche.
	for s: float in [-1.0, 1.0]:
		_c(k, ALT, Vector3(s * 0.449, 0, 0), X, 0.159, 0.122, 18, 0.015)
		_c(k, ROT, Vector3(s * 0.506, 0, 0), X, 0.144, 0.044, 18, 0.006)

	# Vorderer Motorkopf mit einem gewoelbten abnehmbaren Deckel.
	_rund(k, FUGE, Vector3(0, 0.195, -0.102), 0.80, 0.478, 0.545, 0.15, 0.022)
	_rund(k, CREME, Vector3(0, 0.215, -0.112), 0.79, 0.465, 0.561, 0.15, 0.032)
	_rund(k, ROT, Vector3(0, 0.423, -0.172), 0.713, 0.106, 0.402, 0.05, 0.018)
	_rund(k, HELL, Vector3(0, 0.488, -0.182), 0.685, 0.187, 0.379, 0.085, 0.025)
	_b(k, ALT, Vector3(0, 0.579, -0.179), Vector3(0.315, 0.075, 0.153), 0.033)

	# Kleine hintere Plattform fuer die Strombuchse.
	_rund(k, ALT, Vector3(0, 0.286, 0.217), 0.345, 0.151, 0.272, 0.052, 0.02)

	# Bedienfeld und bernsteinfarbenes Schauglas.
	_rund(k, ALT, Vector3(0, 0.021, -0.346), 0.752, 0.47, 0.069, 0.11, 0.014)
	_regler(k, Vector3(-0.104, 0.035, -0.38), 0.145, ROT, -35.0)
	_rund(k, ROT, Vector3(0.204, 0.027, -0.384), 0.151, 0.327, 0.047, 0.066)
	_rund(k, DUNKEL, Vector3(0.204, 0.027, -0.401), 0.119, 0.295, 0.035, 0.052)
	k.mat(Color("9e742d"), 0.05, 0.16, 0.12)
	k.push(Vector3(0.204, 0.023, -0.413)).ellipsoid(Vector3(0.048, 0.128, 0.028), 16, 8).pop()
	for i: int in range(4):
		_b(k, HELL, Vector3(0.22, -0.049 + i * 0.048, -0.431), Vector3(0.03, 0.009, 0.021), 0.002)
	_schild(k, Vector3(-0.104, -0.182, -0.38), "START", 0.026, SENF, DUNKEL)
	_marke(k, Vector3(0, 0.315, -0.3925), 0.031)
	_schlitze(k, Vector3(0, -0.45, -0.463), 3, 0.46, 0.033)
	for s: float in [-1.0, 1.0]:
		_schnapper(k, Vector3(s * 0.275, 0.41, -0.373), ALT)

	N.anschluesse(k, "pumpe")
	N.halter(k, "pumpe", ORANGE)


# 2.60 x 1.90 x 0.71
static func _akkubank(k: MeshKit) -> void:
	# Die Batteriefaecher sind echte, durchgehende Aussparungen.
	# Ihre innere Breite betraegt 0.68, die Hoehe 0.58.
	# Die erste Flaeche der Rueckwand liegt bei z = 0.19.
	_rund(k, ALT, Vector3(0, 0, 0.268), 2.56, 1.78, 0.156, 0.06, 0.023)
	_rund(k, CREME, Vector3(0, 0.65, 0.005), 2.584, 0.424, 0.654, 0.058, 0.026)
	_rund(k, CREME, Vector3(0, -0.517, 0.005), 2.584, 0.758, 0.654, 0.058, 0.026)

	# Seitenteile und zwei schmale tragende Zwischenwaende.
	for s: float in [-1.0, 1.0]:
		_rund(k, CREME, Vector3(s * 1.209, 0.153, 0.008), 0.154, 0.694, 0.636, 0.046, 0.017)
		_b(k, ALT, Vector3(s * 0.4, 0.15, 0.008), Vector3(0.118, 0.658, 0.632), 0.016)
		_b(k, CREME, Vector3(s * 0.4, 0.15, -0.286), Vector3(0.115, 0.63, 0.053), 0.011)

	for i: int in range(3):
		var x := float(i - 1) * 0.8
		# Ein umlaufender Einsatz mit rechteckigem freiem Querschnitt.
		k.mat(ROT, 0.0, 0.44).push(Vector3(x, 0.15, -0.314))
		k.frame(
			MeshKit.round_rect(0.773, 0.683, 0.046, 3),
			MeshKit.round_rect(0.68, 0.58, 0.008, 3),
			0.059
		)
		k.pop()
		# Innenfutter und die beiden tief sitzenden Rastbacken.
		_rund(k, FUGE, Vector3(x, 0.15, 0.207), 0.695, 0.592, 0.044, 0.026, 0.006)
		_rund(k, ALT, Vector3(x, 0.15, 0.199), 0.593, 0.462, 0.031, 0.042, 0.005)
		for s: float in [-1.0, 1.0]:
			_b(k, DUNKEL, Vector3(x + s * 0.354, 0.148, -0.028), Vector3(0.034, 0.38, 0.45), 0.006)
			_b(k, SENF, Vector3(x + s * 0.354, 0.15, -0.231), Vector3(0.032, 0.15, 0.067), 0.006)
		_schild(k, Vector3(x, 0.527, -0.322), "0" + str(i + 1), 0.038, ALT, ROT)
		_b(k, ROT, Vector3(x, -0.225, -0.318), Vector3(0.322, 0.063, 0.054), 0.014)
		_b(k, HELL, Vector3(x, -0.216, -0.335), Vector3(0.248, 0.023, 0.026), 0.006)

	# Oberer Kuehlschrankabschluss mit durchgehender Deckelfuge.
	_rund(k, FUGE, Vector3(0, 0.825, 0.008), 2.54, 0.049, 0.635, 0.022, 0.008)
	_rund(k, HELL, Vector3(0, 0.851, 0.006), 2.568, 0.074, 0.644, 0.035, 0.018)
	_marke(k, Vector3(0.914, 0.676, -0.322), 0.041)
	_schild(k, Vector3(-0.94, 0.676, -0.322), "LADUNG", 0.032, ALT, DUNKEL)

	# Gemeinsames, in zehn Felder unterteiltes Ladefenster.
	_rund(k, DUNKEL, Vector3(0, 0.681, -0.319), 1.19, 0.148, 0.049, 0.047, 0.009)
	for i: int in range(10):
		var x := -0.495 + float(i) * 0.11
		var c := MINT if i < 7 else Color("4c5043")
		if i == 0:
			c = SENF
		k.mat(c, 0.0, 0.25, 0.56 if i < 7 else 0.0)
		k.box(Vector3(0.087, 0.085, 0.028), 0.008, Vector3(x, 0.681, -0.34))

	# Untere Wartungsklappe mit Griffmulde und Kondensatorgitter.
	_rund(k, FUGE, Vector3(0, -0.551, -0.307), 2.418, 0.471, 0.055, 0.048, 0.009)
	_rund(k, CREME, Vector3(0, -0.55, -0.319), 2.385, 0.441, 0.052, 0.044, 0.011)
	for s: float in [-1.0, 1.0]:
		_schlitze(k, Vector3(s * 0.735, -0.556, -0.345), 6, 0.61, 0.052)
		_b(k, DUNKEL, Vector3(s * 1.02, -0.891, 0.01), Vector3(0.384, 0.112, 0.544), 0.026)
	_rund(k, ROT, Vector3(0, -0.487, -0.337), 0.458, 0.123, 0.035, 0.048, 0.006)
	_b(k, DUNKEL, Vector3(0, -0.497, -0.343), Vector3(0.342, 0.054, 0.023), 0.009)
	_schrift(k, Vector3(0, -0.659, -0.3458), "90 TAGE", 0.036, ROT)

	N.anschluesse(k, "akkubank")


# 0.80 x 1.20 x 0.30
static func _verteiler(k: MeshKit) -> void:
	# Flache Unterschale mit vier paarweise angeordneten Kabelwegen.
	_rund(k, ALT, Vector3(0, 0, 0.046), 0.785, 1.051, 0.186, 0.059, 0.017)
	_rund(k, FUGE, Vector3(0, 0, -0.028), 0.764, 1.014, 0.077, 0.055, 0.01)
	_rund(k, CREME, Vector3(0, 0, -0.048), 0.754, 1.002, 0.085, 0.054, 0.015)

	for i: int in range(4):
		var x := -0.252 + float(i) * 0.168
		for s: float in [-1.0, 1.0]:
			_b(k, ALT, Vector3(x, s * 0.48, 0.045), Vector3(0.145, 0.103, 0.141), 0.019)

	# Abgerundete Klappe mit eingelassenem Schau- und Schaltfeld.
	_rand(k, ROT, Vector3(0, 0.026, -0.088), 0.684, 0.725, 0.059, 0.029, 0.042)
	_rund(k, ALT, Vector3(0, 0.021, -0.087), 0.644, 0.684, 0.038, 0.045, 0.006)
	_rund(k, DUNKEL, Vector3(0, 0.266, -0.104), 0.512, 0.118, 0.031, 0.031, 0.005)
	_rund(k, GLAS, Vector3(0, 0.265, -0.113), 0.469, 0.087, 0.026, 0.024, 0.004)
	for i: int in range(4):
		var x := -0.162 + float(i) * 0.108
		k.mat(MINT if i != 2 else SENF, 0.0, 0.22, 0.55)
		k.box(Vector3(0.067, 0.034, 0.022), 0.006, Vector3(x, 0.265, -0.126))

	# Zwei Reihen zu vier grossen, verschieden gekippten Wippen.
	var farben: Array[Color] = [ROTHELL, SENF, MINT, Color("588b99")]
	for reihe: int in range(2):
		var y := 0.094 - float(reihe) * 0.219
		_b(k, FUGE, Vector3(0, y, -0.105), Vector3(0.585, 0.185, 0.029), 0.009)
		for spalte: int in range(4):
			var x := -0.216 + float(spalte) * 0.144
			var an := (spalte + reihe * 2) % 3 != 1
			_b(k, SCHWARZ, Vector3(x, y, -0.113), Vector3(0.125, 0.166, 0.028), 0.009)
			k.push(Vector3(x, y, -0.123), Vector3(9.0 if an else -9.0, 0, 0))
			_b(k, farben[(spalte + reihe) % 4], Vector3.ZERO, Vector3(0.104, 0.13, 0.031), 0.009)
			_b(k, HELL, Vector3(0, 0.029 if an else -0.029, -0.013), Vector3(0.051, 0.012, 0.021), 0.003)
			k.pop()

	for y: float in [-0.208, 0.252]:
		_b(k, ALT, Vector3(-0.34, y, -0.086), Vector3(0.056, 0.121, 0.057), 0.013)
		_c(k, FUGE, Vector3(-0.35, y, -0.102), U, 0.023, 0.094, 10)
	_schnapper(k, Vector3(0.333, 0.023, -0.083), ROT)
	_marke(k, Vector3(0, 0.438, -0.0905), 0.027)
	_schild(k, Vector3(0, -0.273, -0.106), "1 2 3 4", 0.022, HELL, DUNKEL)
	_schlitze(k, Vector3(0, -0.414, -0.0905), 3, 0.354, 0.032)

	N.anschluesse(k, "verteiler")
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "verteiler", ORANGE)
	k.pop()


# 1.50 x 2.20 x 0.90
static func _wasseraufbereiter(k: MeshKit) -> void:
	# Flache Rueckenkonsole verbindet die oberen Laschen mit dem Sockel.
	_rund(k, ALT, Vector3(0, -0.015, 0.355), 1.404, 1.977, 0.154, 0.059, 0.023)
	_rund(k, CREME, Vector3(0, 0.046, 0.306), 1.33, 1.829, 0.132, 0.057, 0.018)

	# Bauchige untere Haelfte des Spenders.
	k.push(Vector3(0, 0, 0.042), Vector3.ZERO, Vector3(1.0, 1.0, 0.535))
	k.mat(CREME, 0.0, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.02),
		Vector2(0.602, -1.02),
		Vector2(0.646, -1.001),
		Vector2(0.693, -0.95),
		Vector2(0.722, -0.824),
		Vector2(0.733, -0.661),
		Vector2(0.711, -0.513),
		Vector2(0.654, -0.422),
		Vector2(0.571, -0.373),
		Vector2(0, -0.373)
	]), 28, 48.0)
	k.pop()
	_rund(k, ROT, Vector3(0, -1.003, 0.015), 1.391, 0.119, 0.707, 0.05, 0.019)
	for s: float in [-1.0, 1.0]:
		_b(k, DUNKEL, Vector3(s * 0.498, -1.045, 0.043), Vector3(0.26, 0.103, 0.575), 0.022)
		# Verkleidete Durchfuehrungen bis an die beiden Wasserhaelse.
		_rund(k, ALT, Vector3(s * 0.548, -0.904, -0.213), 0.303, 0.291, 0.196, 0.055, 0.019)
		_schild(k, Vector3(s * 0.548, -0.704, -0.286), "ROH" if s < 0 else "REIN", 0.024, HELL, ROT)
		_b(k, CREME, Vector3(s * 0.507, -0.701, -0.244), Vector3(0.302, 0.118, 0.102), 0.023)

	# Offene Zapfnische mit schmalen seitlichen Wangen.
	_rund(k, FUGE, Vector3(0, -0.181, 0.153), 0.972, 0.632, 0.241, 0.056, 0.018)
	_rund(k, MINT, Vector3(0, -0.181, 0.053), 0.829, 0.513, 0.081, 0.052, 0.012)
	for s: float in [-1.0, 1.0]:
		_rund(k, CREME, Vector3(s * 0.51, -0.16, 0.072), 0.223, 0.729, 0.523, 0.054, 0.027)
		_b(k, ALT, Vector3(s * 0.505, -0.18, -0.182), Vector3(0.085, 0.421, 0.041), 0.012)

	# Breite Kopfhaube und Aufnahme des umgedrehten Filterbehaelters.
	_rund(k, ROT, Vector3(0, 0.123, 0.006), 1.252, 0.14, 0.694, 0.058, 0.024)
	_rund(k, CREME, Vector3(0, 0.221, 0.008), 1.274, 0.224, 0.712, 0.06, 0.029)
	_marke(k, Vector3(0.346, 0.22, -0.348), 0.029)
	_schild(k, Vector3(-0.341, 0.22, -0.348), "FILTER", 0.027, SENF, DUNKEL)
	_c(k, DUNKEL, Vector3(0, 0.333, 0.035), U, 0.294, 0.079, 24, 0.01)
	_c(k, MINT, Vector3(0, 0.359, 0.035), U, 0.264, 0.081, 24, 0.012)

	# Blauer, glaenzender Wasserbehaelter mit gepressten Versteifungsrippen.
	k.push(Vector3(0, 0, 0.035))
	k.mat(Color("65b6d6a8"), 0.05, 0.13, 0.055)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.369),
		Vector2(0.177, 0.369),
		Vector2(0.198, 0.397),
		Vector2(0.211, 0.438),
		Vector2(0.287, 0.475),
		Vector2(0.334, 0.52),
		Vector2(0.352, 0.583),
		Vector2(0.352, 0.879),
		Vector2(0.342, 0.925),
		Vector2(0.309, 0.963),
		Vector2(0.254, 0.979),
		Vector2(0, 0.979)
	]), 28, 45.0)
	for y: float in [0.577, 0.696, 0.866]:
		k.mat(Color("83cbe0bc"), 0.05, 0.18)
		k.push(Vector3(0, y, 0)).torus(0.347, 0.016, 24, 6).pop()
	_c(k, BLAU, Vector3(0, 0.967, 0), U, 0.219, 0.053, 20, 0.009)
	k.pop()
	# Rueckwaertiger Steg und Deckel tragen die obere Strombuchse.
	_b(k, ALT, Vector3(0, 0.931, 0.224), Vector3(0.24, 0.169, 0.32), 0.035)
	_rund(k, CREME, Vector3(0, 0.984, 0.102), 0.276, 0.084, 0.261, 0.039, 0.014)

	# Zapfhahn mit Drucktaste, Tuelle und gelochter Abtropfschale.
	_c(k, ROT, Vector3(0, 0.067, -0.262), U, 0.104, 0.165, 18, 0.014)
	_c(k, HELL, Vector3(0, -0.041, -0.262), U, 0.066, 0.098, 16, 0.008)
	_c(k, GLAS, Vector3(0, -0.086, -0.262), U, 0.048, 0.036, 16)
	_rund(k, SENF, Vector3(0, 0.077, -0.351), 0.202, 0.124, 0.083, 0.042, 0.012)
	_schrift(k, Vector3(0, 0.077, -0.3933), "START", 0.025, DUNKEL)
	_rund(k, ROT, Vector3(0, -0.398, -0.218), 0.728, 0.107, 0.433, 0.046, 0.019)
	_b(k, ALT, Vector3(0, -0.35, -0.235), Vector3(0.662, 0.042, 0.361), 0.012)
	for i: int in range(9):
		_b(k, FUGE, Vector3(-0.264 + i * 0.066, -0.332, -0.239), Vector3(0.024, 0.024, 0.242), 0.006)
	_schlitze(k, Vector3(0, -0.758, -0.345), 4, 0.415, 0.043)

	N.anschluesse(k, "wasseraufbereiter")
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "wasseraufbereiter", ORANGE)
	k.pop()


# 1.80 x 2.60 x 1.10
static func _luftaufbereiter(k: MeshKit) -> void:
	# Rueckenschale, Dichtnaht und die weit vorgezogene Geblaesehaube.
	_rund(k, ALT, Vector3(0, -0.014, 0.309), 1.694, 2.383, 0.445, 0.06, 0.033)
	_rund(k, FUGE, Vector3(0, -0.035, 0.13), 1.717, 2.346, 0.165, 0.059, 0.018)
	_rund(k, CREME, Vector3(0, -0.051, -0.102), 1.739, 2.34, 0.602, 0.06, 0.041)
	_rund(k, HELL, Vector3(0, 1.094, 0.017), 1.64, 0.207, 0.84, 0.059, 0.031)
	_b(k, ALT, Vector3(-0.48, 1.169, 0.125), Vector3(0.369, 0.105, 0.353), 0.027)
	_b(k, ALT, Vector3(0.804, 0.4, 0.2), Vector3(0.078, 0.237, 0.244), 0.022)

	# Tiefes, quer geteiltes Luftmaul.
	_rund(k, ROT, Vector3(0, 0.467, -0.378), 1.588, 1.174, 0.134, 0.06, 0.021)
	_rund(k, DUNKEL, Vector3(0, 0.47, -0.423), 1.497, 1.076, 0.098, 0.052, 0.016)
	for x: float in [-0.686, 0.0, 0.686]:
		_b(k, FUGE, Vector3(x, 0.47, -0.463), Vector3(0.047, 1.021, 0.085), 0.012)

	# Jede Lamelle ist ein eigener, geschlossener Fluegel.
	for i: int in range(10):
		var y := 0.021 + float(i) * 0.1
		var neigung := -13.0 - float(i) * 1.45
		k.push(Vector3(0, y, -0.478), Vector3(neigung, 0, 0))
		_b(k, HELL if i < 7 else CREME, Vector3.ZERO, Vector3(1.415, 0.057, 0.125), 0.013)
		_b(k, ALT, Vector3(0, -0.017, -0.047), Vector3(1.351, 0.024, 0.033), 0.006)
		k.pop()
	for s: float in [-1.0, 1.0]:
		_b(k, CREME, Vector3(s * 0.739, 0.466, -0.466), Vector3(0.072, 1.029, 0.125), 0.02)

	# Leicht vorspringendes Bedienband.
	_rund(k, ALT, Vector3(0, -0.318, -0.398), 1.605, 0.359, 0.102, 0.055, 0.016)
	_regler(k, Vector3(-0.523, -0.318, -0.428), 0.127, SENF, 31.0)
	_marke(k, Vector3(0.074, -0.257, -0.449), 0.038)
	_schild(k, Vector3(0.073, -0.37, -0.449), "START", 0.027, MINT, DUNKEL)

	# Gerippter Duftstein in einer offenen, farbigen Halteschale.
	_rund(k, FUGE, Vector3(0.526, -0.324, -0.442), 0.325, 0.249, 0.063, 0.049, 0.009)
	_rund(k, MINT, Vector3(0.526, -0.327, -0.463), 0.281, 0.213, 0.061, 0.045, 0.012)
	_rund(k, HELL, Vector3(0.526, -0.316, -0.487), 0.211, 0.149, 0.047, 0.043, 0.008)
	for i: int in range(5):
		_b(k, ALT, Vector3(0.454 + i * 0.036, -0.316, -0.507), Vector3(0.014, 0.081, 0.022), 0.004)
	_b(k, ROT, Vector3(0.526, -0.395, -0.501), Vector3(0.267, 0.049, 0.063), 0.012)

	# Herausziehbare Filterkassette mit zwei Rastzungen.
	_rund(k, FUGE, Vector3(0, -0.82, -0.393), 1.601, 0.563, 0.12, 0.057, 0.018)
	_rund(k, CREME, Vector3(0, -0.818, -0.435), 1.547, 0.515, 0.103, 0.053, 0.018)
	for s: float in [-1.0, 1.0]:
		_schlitze(k, Vector3(s * 0.484, -0.803, -0.4865), 6, 0.36, 0.054)
		_schnapper(k, Vector3(s * 0.699, -0.814, -0.4865), SENF)
	_rund(k, ROT, Vector3(0, -0.739, -0.483), 0.473, 0.119, 0.076, 0.047, 0.014)
	_b(k, DUNKEL, Vector3(0, -0.754, -0.516), Vector3(0.351, 0.044, 0.032), 0.009)
	_schild(k, Vector3(0, -0.881, -0.4865), "FILTER", 0.035, ALT, ROT)
	_schrift(k, Vector3(0, -0.992, -0.4873), "90 TAGE", 0.027, DUNKEL)

	_rund(k, ROT, Vector3(0, -1.177, 0.005), 1.594, 0.114, 0.835, 0.048, 0.019)
	for s: float in [-1.0, 1.0]:
		_b(k, DUNKEL, Vector3(s * 0.578, -1.233, 0.017), Vector3(0.324, 0.125, 0.712), 0.028)

	N.anschluesse(k, "luftaufbereiter")
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "luftaufbereiter", ORANGE)
	k.pop()


# 1.20 x 1.80 x 0.80
static func _flutlicht(k: MeshKit) -> void:
	# Beschwerter Fuss mit einer unteren Aussparung fuer den Netzstecker.
	_rund(k, DUNKEL, Vector3(0, -0.747, 0), 1.066, 0.169, 0.638, 0.058, 0.025)
	_rund(k, ROT, Vector3(0, -0.664, 0), 1.117, 0.181, 0.677, 0.059, 0.028)
	_rund(k, CREME, Vector3(0, -0.563, 0), 1.012, 0.149, 0.595, 0.056, 0.025)
	for s: float in [-1.0, 1.0]:
		_b(k, DUNKEL, Vector3(s * 0.408, -0.815, 0), Vector3(0.234, 0.135, 0.539), 0.029)
		_rund(k, ALT, Vector3(s * 0.468, -0.29, 0.022), 0.17, 0.699, 0.273, 0.055, 0.02)
		_rund(k, ROT, Vector3(s * 0.466, -0.25, 0.023), 0.132, 0.635, 0.233, 0.051, 0.016)

	# Tiefgezogener runder Reflektor mit gewoelbter Rueckseite.
	k.push_dir(Vector3(0, 0.051, 0), V)
	k.mat(CREME, 0.0, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.369),
		Vector2(0.169, -0.369),
		Vector2(0.214, -0.35),
		Vector2(0.273, -0.304),
		Vector2(0.337, -0.221),
		Vector2(0.388, -0.127),
		Vector2(0.423, -0.019),
		Vector2(0.461, 0.125),
		Vector2(0.487, 0.22),
		Vector2(0.494, 0.265),
		Vector2(0.482, 0.291),
		Vector2(0, 0.291)
	]), 32, 45.0)
	k.pop()

	# Schwenkgelenke greifen durch beide Buegelwangen in den Schirm.
	for s: float in [-1.0, 1.0]:
		_c(k, FUGE, Vector3(s * 0.447, 0.045, 0.021), X, 0.119, 0.217, 18, 0.008)
		_c(k, SENF, Vector3(s * 0.545, 0.045, 0.021), X, 0.103, 0.085, 18, 0.012)
		_c(k, ROT, Vector3(s * 0.576, 0.045, 0.021), X, 0.057, 0.036, 12, 0.008)

	# Mehrteiliger Blendring, Dichtung und milchige Lichtscheibe.
	_c(k, ROT, Vector3(0, 0.051, -0.278), V, 0.515, 0.084, 32, 0.016)
	_c(k, DUNKEL, Vector3(0, 0.051, -0.312), V, 0.472, 0.057, 32, 0.009)
	_c(k, METALL, Vector3(0, 0.051, -0.332), V, 0.443, 0.049, 32, 0.008)
	k.mat(LICHT, 0.0, 0.21, 0.9)
	k.push_dir(Vector3(0, 0.051, -0.343), V)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.023),
		Vector2(0.407, -0.023),
		Vector2(0.418, -0.009),
		Vector2(0.416, 0.006),
		Vector2(0.387, 0.02),
		Vector2(0.29, 0.034),
		Vector2(0.164, 0.043),
		Vector2(0, 0.047)
	]), 32, 45.0)
	k.pop()
	k.mat(HELL, 0.0, 0.36)
	k.push_dir(Vector3(0, 0.051, -0.346), V).torus(0.432, 0.016, 32, 6).pop()

	# Sechs kurze Laschen halten die Streuscheibe im Ring.
	for i: int in range(6):
		k.push(Vector3(0, 0.051, 0), Vector3(0, 0, float(i) * 60.0 + 30.0))
		_b(k, ROT, Vector3(0, 0.473, -0.319), Vector3(0.081, 0.07, 0.07), 0.011)
		k.pop()

	# Frei stehender, geschlossener Tragebuegel mit Griffhuelse.
	var pfad := PackedVector3Array([
		Vector3(-0.515, 0.044, 0.036),
		Vector3(-0.539, 0.26, 0.044),
		Vector3(-0.532, 0.551, 0.048),
		Vector3(-0.465, 0.739, 0.046),
		Vector3(-0.312, 0.824, 0.04),
		Vector3(0, 0.837, 0.039),
		Vector3(0.312, 0.824, 0.04),
		Vector3(0.465, 0.739, 0.046),
		Vector3(0.532, 0.551, 0.048),
		Vector3(0.539, 0.26, 0.044),
		Vector3(0.515, 0.044, 0.036)
	])
	k.mat(ROT, 0.0, 0.49).tube(MeshKit.smooth_points(pfad, 3), 0.039, 10)
	_c(k, DUNKEL, Vector3(0, 0.835, 0.04), X, 0.058, 0.453, 16, 0.012)
	for i: int in range(5):
		_c(k, FUGE, Vector3(-0.144 + i * 0.072, 0.835, 0.04), X, 0.061, 0.024, 12, 0.004)

	_marke(k, Vector3(0.292, -0.662, -0.3385), 0.028)
	_rund(k, SENF, Vector3(-0.306, -0.662, -0.341), 0.25, 0.105, 0.061, 0.037, 0.011)
	_schrift(k, Vector3(-0.306, -0.662, -0.3723), "START", 0.028, DUNKEL)
	_schlitze(k, Vector3(0, -0.55, -0.2975), 2, 0.35, 0.034)

	N.anschluesse(k, "flutlicht")
	N.halter(k, "flutlicht", ORANGE)


# 1.30 x 1.75 x 0.75
static func _funkgeraet(k: MeshKit) -> void:
	const HOLZ := Color("895233")
	const MASERUNG := Color("ab7048")
	const STOFF := Color("44372d")

	# Stark abgerundeter Korpus und umlaufende Furnierkante.
	_rund(k, ALT, Vector3(0, -0.008, 0.177), 1.255, 1.575, 0.359, 0.06, 0.03)
	_rund(k, HOLZ, Vector3(0, -0.005, -0.014), 1.29, 1.582, 0.48, 0.06, 0.035)
	_rund(k, MASERUNG, Vector3(0, -0.006, -0.19), 1.277, 1.565, 0.156, 0.057, 0.019)
	_rund(k, ROT, Vector3(0, -0.005, -0.237), 1.219, 1.508, 0.081, 0.056, 0.011)
	_rund(k, CREME, Vector3(0, -0.005, -0.251), 1.179, 1.469, 0.071, 0.051, 0.013)

	# Sichtbare Furnierstreifen auf den beiden Seiten.
	for s: float in [-1.0, 1.0]:
		for i: int in range(4):
			var z := -0.153 + float(i) * 0.091
			_b(k, MASERUNG if i % 2 == 0 else Color("74432b"), Vector3(s * 0.638, -0.012, z), Vector3(0.023, 1.342, 0.036), 0.005)
		_b(k, DUNKEL, Vector3(s * 0.439, -0.804, 0.014), Vector3(0.253, 0.128, 0.506), 0.027)

	# Grosses Lautsprecherfeld mit eingelegtem zweifarbigem Gewebe.
	_rund(k, HOLZ, Vector3(0, 0.339, -0.279), 1.108, 0.682, 0.067, 0.056, 0.012)
	_rund(k, STOFF, Vector3(0, 0.34, -0.298), 1.054, 0.625, 0.054, 0.048, 0.009)
	for i: int in range(25):
		var x := -0.48 + float(i) * 0.04
		var h := 0.539 if absi(i - 12) < 11 else 0.498
		_b(k, Color("61503d") if i % 2 == 0 else Color("524335"), Vector3(x, 0.34, -0.319), Vector3(0.015, h, 0.023), 0.003)
	for i: int in range(13):
		var y := 0.088 + float(i) * 0.042
		_b(k, Color("756048"), Vector3(0, y, -0.323), Vector3(0.991, 0.009, 0.021), 0.002)
	_b(k, SENF, Vector3(0, 0.056, -0.324), Vector3(0.93, 0.021, 0.032), 0.005)
	_marke(k, Vector3(0.338, 0.529, -0.332), 0.031)

	# Glasfront der analogen Senderskala.
	_rund(k, ROT, Vector3(0, -0.163, -0.28), 1.104, 0.277, 0.069, 0.043, 0.01)
	_rund(k, DUNKEL, Vector3(0, -0.163, -0.302), 1.059, 0.236, 0.054, 0.031, 0.008)
	k.mat(GLAS, 0.08, 0.16, 0.13)
	k.box(Vector3(1.012, 0.193, 0.036), 0.011, Vector3(0, -0.163, -0.319))
	for i: int in range(41):
		var x := -0.46 + float(i) * 0.023
		var lang := i % 5 == 0
		var h := 0.061 if lang else 0.031
		_b(k, LICHT if lang else ALT, Vector3(x, -0.112 - h * 0.5, -0.331), Vector3(0.007, h, 0.021), 0.001)
	_b(k, SENF, Vector3(0, -0.178, -0.334), Vector3(0.941, 0.009, 0.021), 0.002)
	_b(k, ROTHELL, Vector3(-0.127, -0.159, -0.343), Vector3(0.018, 0.175, 0.024), 0.004)
	for i: int in range(5):
		var x := -0.414 + float(i) * 0.207
		_schrift(k, Vector3(x, -0.219, -0.3378), str(88 + i * 5), 0.025, LICHT)

	# Zwei Drehregler und die mechanischen Stationstasten.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.374, -0.498, -0.277), Vector3.ZERO, Vector3(1, 1, 0.79))
		_regler(k, Vector3.ZERO, 0.139, ROT if s < 0 else SENF, -48.0 if s < 0 else 24.0)
		k.pop()
	_rund(k, ALT, Vector3(0, -0.487, -0.285), 0.393, 0.16, 0.056, 0.034, 0.009)
	for i: int in range(4):
		var x := -0.1335 + float(i) * 0.089
		_b(k, MINT if i == 1 else HELL, Vector3(x, -0.483, -0.317), Vector3(0.073, 0.114, 0.066), 0.012)
	_schild(k, Vector3(0, -0.629, -0.2865), "UKW", 0.027, ROT, HELL)
	_schlitze(k, Vector3(0, -0.689, -0.2865), 2, 0.302, 0.027)

	# Verkleidete obere Leiste unter Antennen- und Netzbuchse.
	_rund(k, CREME, Vector3(0, 0.753, 0.1), 1.075, 0.092, 0.345, 0.039, 0.014)
	N.anschluesse(k, "funkgeraet")
	k.push(Vector3(0, 0, -0.031))
	N.halter(k, "funkgeraet", ORANGE)
	k.pop()


# 2.20 x 2.30 x 0.60
static func _pflanzregal(k: MeshKit) -> void:
	# Rueckwand mit offenen Seiten und zwei tragenden Kunststoffprofilen.
	_rund(k, ALT, Vector3(0, -0.011, 0.22), 2.136, 2.147, 0.137, 0.059, 0.02)
	_rund(k, CREME, Vector3(0, -0.013, 0.169), 2.041, 2.056, 0.098, 0.052, 0.014)
	for s: float in [-1.0, 1.0]:
		_rund(k, CREME, Vector3(s * 1.008, -0.017, 0.008), 0.16, 2.147, 0.476, 0.056, 0.026)
		_b(k, ROT, Vector3(s * 1.007, -0.045, -0.22), Vector3(0.065, 1.921, 0.042), 0.012)
		_b(k, DUNKEL, Vector3(s * 0.884, -1.081, 0.008), Vector3(0.302, 0.126, 0.432), 0.023)

	# Breiter Deckelfries mit Wasser- und Stromzufuhr.
	_rund(k, ROT, Vector3(0, 0.994, 0.015), 2.161, 0.164, 0.517, 0.057, 0.022)
	_rund(k, HELL, Vector3(0, 1.029, 0.014), 2.168, 0.111, 0.523, 0.05, 0.021)
	_marke(k, Vector3(0.635, 1.025, -0.2475), 0.029)
	_schild(k, Vector3(-0.507, 1.025, -0.2475), "90 TAGE", 0.026, SENF, DUNKEL)

	# Zwei Etagen mit je zwei unabhaengigen, herausziehbaren Schalen.
	for etage: int in range(2):
		var y := -0.703 + float(etage) * 0.818
		_rund(k, ALT, Vector3(0, y - 0.089, 0.002), 2.025, 0.107, 0.507, 0.043, 0.015)
		_b(k, ROT, Vector3(0, y - 0.082, -0.24), Vector3(1.891, 0.052, 0.037), 0.01)

		# Warmweisse Leiste ueber den beiden Hauben.
		var licht_y := y + 0.747
		_rund(k, CREME, Vector3(0, licht_y, 0.012), 1.932, 0.113, 0.441, 0.044, 0.014)
		_b(k, FUGE, Vector3(0, licht_y - 0.041, -0.059), Vector3(1.771, 0.05, 0.289), 0.011)
		k.mat(LICHT, 0.0, 0.24, 0.82)
		k.box(Vector3(1.711, 0.048, 0.242), 0.013, Vector3(0, licht_y - 0.064, -0.062))
		k.mat(LICHT, 0.0, 0.25, 0.72)
		k.box(Vector3(1.724, 0.037, 0.047), 0.009, Vector3(0, licht_y - 0.034, -0.207))

		for spalte: int in range(2):
			var x := -0.465 + float(spalte) * 0.93
			var akzent := MINT if (spalte + etage) % 2 == 0 else SENF
			_pflanzschale(k, Vector3(x, y, -0.012), akzent, etage * 2 + spalte + 1)

	# Niedriger Wasserbehaelter im Sockel, mit aufgesetztem Fuellstrich.
	_rund(k, FUGE, Vector3(0, -0.967, 0.001), 1.917, 0.31, 0.491, 0.054, 0.017)
	_rund(k, CREME, Vector3(0, -0.962, -0.022), 1.879, 0.263, 0.464, 0.05, 0.014)
	_rund(k, ROT, Vector3(-0.497, -0.964, -0.246), 0.747, 0.213, 0.056, 0.04, 0.008)
	_rund(k, GLAS, Vector3(-0.497, -0.964, -0.263), 0.687, 0.163, 0.044, 0.032, 0.006)
	k.mat(Color("72b9cbbd"), 0.02, 0.15, 0.09)
	k.box(Vector3(0.642, 0.096, 0.03), 0.009, Vector3(-0.497, -0.985, -0.28))
	_b(k, HELL, Vector3(-0.497, -0.94, -0.282), Vector3(0.593, 0.012, 0.026), 0.003)
	_schrift(k, Vector3(-0.496, -0.905, -0.2858), "MAX", 0.021, HELL)
	_schild(k, Vector3(0.22, -0.963, -0.254), "WASSER", 0.031, ALT, ROT)
	_schnapper(k, Vector3(0.717, -0.964, -0.254), MINT)

	N.anschluesse(k, "pflanzregal")
	k.push(Vector3(0, 0, -0.036))
	N.halter(k, "pflanzregal", ORANGE)
	k.pop()


static func _pflanzschale(k: MeshKit, p: Vector3, akzent: Color, nummer: int) -> void:
	k.push(p)
	# Weit auskragender Schalenrand mit kleiner Griffzunge.
	_rund(k, ROT, Vector3(0, 0.009, 0), 0.856, 0.154, 0.465, 0.05, 0.017)
	_rund(k, akzent, Vector3(0, 0.078, -0.004), 0.884, 0.076, 0.483, 0.035, 0.012)
	_b(k, DUNKEL, Vector3(0, 0.115, 0), Vector3(0.767, 0.058, 0.383), 0.014)
	_rund(k, HELL, Vector3(0, 0.02, -0.238), 0.264, 0.091, 0.065, 0.033, 0.011)
	_schrift(k, Vector3(0, 0.02, -0.2713), "0" + str(nummer), 0.029, ROT)

	# Eine geschlossene, gewoelbte Klarsichthaube je Schale.
	var haube := PackedVector2Array([
		Vector2(-0.394, 0.095),
		Vector2(0.394, 0.095),
		Vector2(0.394, 0.352),
		Vector2(0.383, 0.424),
		Vector2(0.356, 0.474),
		Vector2(0.309, 0.511),
		Vector2(0.242, 0.531),
		Vector2(-0.242, 0.531),
		Vector2(-0.309, 0.511),
		Vector2(-0.356, 0.474),
		Vector2(-0.383, 0.424),
		Vector2(-0.394, 0.352)
	])
	k.mat(Color("a7d6ca70"), 0.02, 0.12, 0.035)
	k.push(Vector3(0, 0, -0.004)).extrude(haube, 0.398, 0.022, 47.0).pop()

	# Gespritze Versteifungsrippen und obere Belueftung.
	for s: float in [-1.0, 1.0]:
		var rippe := PackedVector3Array([
			Vector3(s * 0.365, 0.102, -0.193),
			Vector3(s * 0.365, 0.335, -0.193),
			Vector3(s * 0.352, 0.408, -0.193),
			Vector3(s * 0.317, 0.463, -0.193),
			Vector3(s * 0.253, 0.502, -0.193),
			Vector3(s * 0.188, 0.511, -0.193)
		])
		k.mat(Color("c7e4d7bc"), 0.0, 0.21).tube(rippe, 0.015, 7)
	_b(k, akzent, Vector3(0, 0.522, -0.018), Vector3(0.238, 0.054, 0.145), 0.013)
	for i: int in range(3):
		_b(k, GLAS, Vector3(-0.057 + i * 0.057, 0.544, -0.018), Vector3(0.025, 0.023, 0.085), 0.005)

	# Helle Reflexkante am unteren Rand der Haube.
	_b(k, Color("c9e6d9"), Vector3(0, 0.142, -0.198), Vector3(0.718, 0.022, 0.025), 0.005)
	k.pop()

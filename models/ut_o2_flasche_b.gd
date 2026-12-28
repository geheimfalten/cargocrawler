extends RefCounted

## SAUERSTOFFFLASCHE B — TKM 47
##
## Eine alte Stationsflasche aus dem täglichen Verleih.
## Ursprünglich türkisblauer Schutzlack mit elfenbeinfarbener Schulter.
## Mehrfach nachlackiert, mit freiliegender Grundierung, blankem Stahl,
## abgeschürften Transportzonen und eingedrücktem Flaschenmantel.
##
## Die Lackschäden entstehen direkt auf der Oberfläche des Hohlkörpers.
## Dellen verformen Außenhaut und Innenhaut gemeinsam.
## Die Schulter läuft etwas steiler zum Flaschenhals zusammen.
##
## Die Modellierung verwendet die lokalen Maße der ursprünglichen
## o2_flasche aus abbau_kabine.gd mit dem Maßstabsfaktor 2.
##
## Außenmaß ungefähr 0,40 x 1,44 x 0,40 m.
## Ursprung wie beim Original in der Flaschenmitte.
## Boden Y = -0,720 m, Oberseite Y = +0,720 m.
## Bedienseite -Z, Ventilausgang +X.
##
## Eigenständiges Modell, ausschließlich mit MeshKit aufgebaut.


# ===========================================================================
# Materialien
# ===========================================================================

const OLIV := Color("3c4a35")
const OLIVHELL := Color("607155")
const OLIVDUNKEL := Color("283328")

const GELB := Color("d39b2a")
const MESSGELB := Color("d8b13a")
const OCKER := Color("a96d20")

const GRUEN := Color("65766b")
const CREME := Color("e1ddc8")
const EMAIL := Color("eee9d9")
const WEISS := Color("e6dfc7")

const STAHL := Color("697579")
const DUNKEL := Color("354147")
const SCHWARZ := Color("191f21")
const GUMMI := Color("24292a")
const CHROM := Color("bcc9cc")
const MESSING := Color("b18b52")
const KUPFER := Color("ad7047")
const ROT := Color("b9422b")
const BLAU := Color("2f6f9f")
const GLAS := Color("142426")
const BILD := Color("111b20")
const LICHT := Color("91e5c4")
const ORANGE := Color("e68936")

# Ältere und neuere Farbschichten.
const PETROL := Color("246d78")
const PETROL_HELL := Color("488992")
const PETROL_ALT := Color("365e66")
const PETROL_DUNKEL := Color("25474d")
const NACHLACK := Color("357b82")

const EMAIL_ALT := Color("b9b8a5")
const EMAIL_GRAU := Color("969d94")
const GRUNDIERUNG := Color("864b38")
const GRUND_ALT := Color("694437")

const ROST := Color("8a4a30")
const ROST_DUNKEL := Color("59382b")
const ROST_HELL := Color("aa673e")

const BLANK := Color("929d9e")
const SCHLIFF := Color("aab4b3")
const OXID := Color("596364")
const EISEN := Color("495455")
const KERBE := Color("333d3e")
const MESSING_ALT := Color("836a43")
const MESSING_HELL := Color("d0b170")

const MASSSTAB := 2.0
const SEGMENTE := 48
const WAND := 0.008
const SEITEN := [-1.0, 1.0]

# Winkel, Höhe, Winkelhalbbreite, Höhenhalbbreite, Eindrücktiefe.
# Winkel 0 liegt auf der Vorderseite bei -Z.
const DELLEN := [
	[-0.74, -0.176, 0.35, 0.051, 0.0071],
	[-0.46, -0.145, 0.20, 0.027, 0.0030],
	[0.94, 0.022, 0.29, 0.043, 0.0058],
	[1.82, -0.238, 0.32, 0.033, 0.0045],
	[-2.23, -0.020, 0.32, 0.062, 0.0061],
	[2.65, 0.117, 0.23, 0.031, 0.0037],
	[-1.42, 0.137, 0.26, 0.028, 0.0031],
	[0.35, -0.264, 0.19, 0.023, 0.0028],
	[2.12, -0.108, 0.21, 0.035, 0.0036],
]


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"ut_o2_flasche_b",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	match id:
		"ut_o2_flasche_b":
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * MASSSTAB)
			_o2_flasche(k)
			k.pop()
		_:
			push_error("Unbekannte Sauerstoffflasche: " + id)

	return k


# ===========================================================================
# Materialien und Grundformen
# ===========================================================================

static func _stoff(k: MeshKit, c: Color) -> void:
	if c in [PETROL, PETROL_ALT, PETROL_DUNKEL, PETROL_HELL, NACHLACK]:
		k.mat(c, 0.16, 0.71)
	elif c in [EMAIL, EMAIL_ALT, EMAIL_GRAU, CREME, WEISS]:
		k.mat(c, 0.13, 0.67)
	elif c in [ROST, ROST_HELL, ROST_DUNKEL, GRUNDIERUNG, GRUND_ALT]:
		k.mat(c, 0.10, 0.82)
	elif c in [CHROM, SCHLIFF]:
		k.mat(c, 0.85, 0.30)
	elif c in [STAHL, EISEN, DUNKEL, BLANK, OXID, KERBE]:
		k.mat(c, 0.78, 0.46)
	elif c in [MESSING, MESSING_ALT, MESSING_HELL, KUPFER]:
		k.mat(c, 0.79, 0.40)
	elif c == GLAS:
		k.mat(c, 0.20, 0.15)
	elif c == GUMMI:
		k.mat(c, 0.03, 0.85)
	elif c == BLAU:
		k.mat(c, 0.34, 0.53)
	else:
		k.mat(c, 0.08, 0.72)


static func _scheibe(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	h: float,
	n: int = 12,
	fase: float = 0.0
) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	n: int = 10,
	fase: float = 0.0
) -> void:
	var d := b - a

	if d.length_squared() < 0.0000000001:
		return

	k.push_dir((a + b) * 0.5, d)
	k.cyl(r, d.length(), n, fase)
	k.pop()


static func _rohr(
	k: MeshKit,
	a: Vector3,
	b: Vector3,
	r: float,
	wand: float,
	n: int = 12
) -> void:
	var l := a.distance_to(b)
	var innen := r - wand

	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, l),
		Vector2(innen, l),
		Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _ring(
	k: MeshKit,
	p: Vector3,
	achse: Vector3,
	r: float,
	draht: float,
	n: int = 24,
	m: int = 6
) -> void:
	k.push_dir(p, achse)
	k.torus(r, draht, n, m)
	k.pop()


static func _kasten(
	k: MeshKit,
	p: Vector3,
	mass: Vector3,
	c: Color,
	fase: float = 0.0,
	rot: Vector3 = Vector3.ZERO
) -> void:
	_stoff(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


# ===========================================================================
# Gesamtaufbau
# ===========================================================================

static func _o2_flasche(k: MeshKit) -> void:
	_flaschenkoerper(k)
	_standring(k)
	_hals(k)
	_ventil(k)
	_handrad(k)
	_manometer(k)
	_schutzkorb(k)


# ===========================================================================
# Deterministischer Verschleiß
#
# Die Flasche behält bei jedem Aufbau dieselben Gebrauchsspuren.
# Keine Zufallsfolge und keine zusätzlichen Texturen erforderlich.
# ===========================================================================

static func _rauschen(x: int, y: int, salz: int = 0) -> float:
	var f := sin(
		float(x) * 127.1
		+ float(y) * 311.7
		+ float(salz) * 74.73
	) * 43758.5453

	return f - floor(f)


static func _winkelabstand(a: float, b: float) -> float:
	return absf(wrapf(a - b, -PI, PI))


static func _delle(a: float, y: float) -> float:
	var tiefe := 0.0

	for d: Array in DELLEN:
		var dx := _winkelabstand(a, float(d[0])) / float(d[2])
		var dy := (y - float(d[1])) / float(d[3])
		var q := dx * dx + dy * dy

		if q < 1.0:
			var f := 1.0 - q
			tiefe += float(d[4]) * f * f

	return minf(tiefe, 0.008)


static func _abrieb(a: float, y: float, i: int, j: int) -> float:
	var flecken := (
		0.19 * sin(a * 3.0 + y * 24.0)
		+ 0.15 * sin(a * 7.0 - y * 43.0)
		+ 0.10 * cos(a * 13.0 + y * 83.0)
	)

	var fein := _rauschen(i, j, 17) * 0.32
	var wert := 0.32 + flecken + fein

	# Die Flasche wurde jahrelang mit zwei Schellen transportiert.
	var schelle_a := absf(y + 0.214)
	var schelle_b := absf(y - 0.126)

	if schelle_a < 0.023:
		wert += (1.0 - schelle_a / 0.023) * 0.36

	if schelle_b < 0.019:
		wert += (1.0 - schelle_b / 0.019) * 0.31

	# Häufig über den Boden und über die Schulter gezogene Flasche.
	if y < -0.260:
		wert += 0.20

	if y > 0.175:
		wert += 0.10

	# An den Dellen ist der Lack besonders stark beschädigt.
	wert += _delle(a, y) * 35.0

	return clampf(wert, 0.0, 1.0)


static func _lackfarbe(a: float, y: float, i: int, j: int) -> Color:
	var abrieb := _abrieb(a, y, i, j)
	var zufall := _rauschen(i, j, 63)

	# Der alte Inventarstreifen wurde beim letzten Anstrich ausgespart.
	var nummernfeld := absf(a) < 0.48 and y > 0.049 and y < 0.114

	if nummernfeld:
		abrieb *= 0.65

	if abrieb > 0.865:
		if zufall < 0.17:
			return ROST_DUNKEL
		if zufall < 0.39:
			return ROST
		if zufall < 0.49:
			return ROST_HELL
		return OXID

	if abrieb > 0.675:
		if zufall < 0.21:
			return SCHLIFF
		if zufall < 0.55:
			return BLANK
		if zufall < 0.84:
			return STAHL
		return EISEN

	if abrieb > 0.570:
		return GRUNDIERUNG if zufall > 0.35 else GRUND_ALT

	# Weißer Schulteranstrich mit ausgefranster Unterkante.
	var grenze := 0.162 + 0.003 * sin(a * 6.0) + 0.002 * sin(a * 11.0)

	if y > grenze:
		if abrieb > 0.475:
			return EMAIL_GRAU
		return EMAIL_ALT if zufall < 0.55 else EMAIL

	if nummernfeld:
		return PETROL_ALT if zufall < 0.24 else PETROL

	# Ein jüngerer Ausbesserungsanstrich auf der Rückseite.
	if a > 1.80 and a < 2.96 and y > -0.120 and y < 0.040:
		return NACHLACK if zufall > 0.18 else PETROL_HELL

	if abrieb > 0.47:
		return PETROL_ALT

	if abrieb < 0.24:
		return PETROL_DUNKEL

	return PETROL if zufall > 0.27 else PETROL_HELL


# ===========================================================================
# Geometrie des Flaschenmantels
#
# Radius/Höhe-Profil mit engerer, höher ansteigender Schulter.
# Die Innenhaut folgt den Dellen mit konstanter radialer Wandstärke.
# Oberhalb des Halses bleibt die Öffnung für das Ventil frei.
# ===========================================================================

static func _profil() -> PackedVector2Array:
	var p := PackedVector2Array([
		Vector2(0.000, -0.354),
		Vector2(0.058, -0.354),
		Vector2(0.071, -0.351),
		Vector2(0.083, -0.344),
		Vector2(0.089, -0.336),
		Vector2(0.093, -0.327),
		Vector2(0.096, -0.314),
		Vector2(0.099, -0.304),
		Vector2(0.100, -0.295),
	])

	# Engere Höhenstufen erzeugen zusammenhängende Schleifspuren.
	for y: float in [
		-0.281, -0.267, -0.254, -0.240,
		-0.227, -0.220, -0.217, -0.210,
		-0.205, -0.190, -0.177, -0.162,
		-0.146, -0.129, -0.111, -0.094,
		-0.078, -0.063, -0.048, -0.033,
		-0.018, -0.003, 0.012, 0.027,
		0.042, 0.049, 0.056, 0.063,
		0.070, 0.077, 0.084, 0.091,
		0.098, 0.105, 0.112, 0.119,
		0.124, 0.127, 0.132, 0.140,
		0.149, 0.158, 0.165,
	]:
		p.push_back(Vector2(0.100, y))

	# Die Rundung setzt früher ein und geht in eine steilere,
	# beinahe konische Schulter über.
	p.append_array(PackedVector2Array([
		Vector2(0.0995, 0.174),
		Vector2(0.0980, 0.184),
		Vector2(0.0950, 0.194),
		Vector2(0.0900, 0.204),
		Vector2(0.0830, 0.214),
		Vector2(0.0750, 0.223),
		Vector2(0.0660, 0.232),
		Vector2(0.0560, 0.241),
		Vector2(0.0450, 0.250),
		Vector2(0.0350, 0.258),
		Vector2(0.0290, 0.264),
		Vector2(0.0270, 0.269),
		Vector2(0.0270, 0.276),
	]))

	return p


static func _innenprofil() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0190, 0.276),
		Vector2(0.0190, 0.266),
		Vector2(0.0220, 0.259),
		Vector2(0.0300, 0.252),
		Vector2(0.0400, 0.244),
		Vector2(0.0510, 0.235),
		Vector2(0.0610, 0.226),
		Vector2(0.0700, 0.217),
		Vector2(0.0770, 0.208),
		Vector2(0.0830, 0.198),
		Vector2(0.0880, 0.188),
		Vector2(0.0910, 0.177),
		Vector2(0.0920, 0.165),
		Vector2(0.0920, 0.145),
		Vector2(0.0920, 0.125),
		Vector2(0.0920, 0.105),
		Vector2(0.0920, 0.085),
		Vector2(0.0920, 0.065),
		Vector2(0.0920, 0.045),
		Vector2(0.0920, 0.025),
		Vector2(0.0920, 0.005),
		Vector2(0.0920, -0.015),
		Vector2(0.0920, -0.035),
		Vector2(0.0920, -0.055),
		Vector2(0.0920, -0.075),
		Vector2(0.0920, -0.095),
		Vector2(0.0920, -0.115),
		Vector2(0.0920, -0.135),
		Vector2(0.0920, -0.155),
		Vector2(0.0920, -0.175),
		Vector2(0.0920, -0.195),
		Vector2(0.0920, -0.215),
		Vector2(0.0920, -0.235),
		Vector2(0.0920, -0.255),
		Vector2(0.0920, -0.275),
		Vector2(0.0920, -0.294),
		Vector2(0.0890, -0.309),
		Vector2(0.0850, -0.322),
		Vector2(0.0790, -0.333),
		Vector2(0.0690, -0.342),
		Vector2(0.0570, -0.346),
		Vector2(0.0000, -0.346),
	])


static func _punkt(a: float, q: Vector2) -> Vector3:
	var r := q.x

	if q.y > -0.295 and q.y < 0.165 and r > 0.080:
		r -= _delle(a, q.y)

	return Vector3(sin(a) * r, q.y, -cos(a) * r)


static func _normale(
	a: float,
	profil: PackedVector2Array,
	j: int
) -> Vector3:
	var vorher := profil[maxi(0, j - 1)]
	var nachher := profil[mini(profil.size() - 1, j + 1)]
	var q := profil[j]

	if q.x < 0.00001:
		return Vector3.DOWN if j == 0 else Vector3.UP

	var entlang := _punkt(a, nachher) - _punkt(a, vorher)
	var quer := _punkt(a + 0.002, q) - _punkt(a - 0.002, q)

	var n := entlang.cross(quer)

	if n.length_squared() < 0.000000000000001:
		return Vector3(sin(a), 0, -cos(a))

	return n.normalized()


# ===========================================================================
# Eingearbeitete Kennzeichnung und Schleifspuren
#
# Die O2-Schablone ist Teil der Farbverteilung des Mantels.
# Keine schwebenden Schriftflächen oder aufgesetzten Lackkörper.
# ===========================================================================

const O2_MUSTER := [
	"1110111",
	"1010001",
	"1010111",
	"1010100",
	"1110111",
]


static func _kennzeichnung(a: float, y: float) -> bool:
	if y < 0.070 or y >= 0.105:
		return false

	if a < -0.45815 or a >= 0.45815:
		return false

	var spalte := floori((a + 0.45815) / (TAU / float(SEGMENTE)))
	var zeile := floori((0.105 - y) / 0.007)

	if spalte < 0 or spalte >= 7:
		return false

	if zeile < 0 or zeile >= 5:
		return false

	var text: String = O2_MUSTER[zeile]
	return text.substr(spalte, 1) == "1"


static func _kratzer(
	a: float,
	y: float,
	i: int,
	j: int
) -> bool:
	# Umlaufende Schellenspuren.
	if absf(y + 0.2185) < 0.0016:
		return _rauschen(i, j, 22) > 0.18

	if absf(y - 0.1255) < 0.0016:
		return _rauschen(i, j, 31) > 0.26

	# Lange Schrammen entlang der häufig berührten Vorderseite.
	if i in [3, 4] and y > -0.254 and y < -0.128:
		return _rauschen(i, j, 11) > 0.29

	if i == 42 and y > -0.087 and y < 0.049:
		return _rauschen(i, j, 21) > 0.23

	# Diagonale Schürfspuren vom Herausziehen aus dem Flaschenwagen.
	var d1 := absf(y + 0.083 - a * 0.055)

	if a > -1.26 and a < 0.68 and d1 < 0.006:
		return true

	var d2 := absf(y - 0.017 + a * 0.041)

	if a > 0.31 and a < 1.91 and d2 < 0.005:
		return true

	return false


static func _mantelfeld(
	k: MeshKit,
	p0: Vector3,
	p1: Vector3,
	p2: Vector3,
	p3: Vector3,
	n0: Vector3,
	n1: Vector3,
	n2: Vector3,
	n3: Vector3,
	c: Color,
	abrieb: float
) -> void:
	_stoff(k, c)

	var a := k.vert(p0, n0, abrieb)
	var b := k.vert(p1, n1, abrieb)
	var d := k.vert(p2, n2, abrieb)
	var e := k.vert(p3, n3, abrieb)

	k.quad(a, b, d, e)


static func _flaschenkoerper(k: MeshKit) -> void:
	var aussen := _profil()
	var innen := _innenprofil()

	# Außenhaut, Halsring und Innenhaut bilden zusammen einen
	# durchgehenden, geschlossenen Hohlkörper.
	var profil := aussen.duplicate()
	profil.append_array(innen)

	var hals_index := aussen.size() - 1

	for j: int in range(profil.size() - 1):
		var q0 := profil[j]
		var q1 := profil[j + 1]
		var y := (q0.y + q1.y) * 0.5

		for i: int in range(SEGMENTE):
			var a0 := TAU * float(i) / float(SEGMENTE)
			var a1 := TAU * float((i + 1) % SEGMENTE) / float(SEGMENTE)
			var a := wrapf(
				TAU * (float(i) + 0.5) / float(SEGMENTE),
				-PI, PI
			)

			var p0 := _punkt(a0, q0)
			var p1 := _punkt(a1, q0)
			var p2 := _punkt(a1, q1)
			var p3 := _punkt(a0, q1)

			var n0 := _normale(a0, profil, j)
			var n1 := _normale(a1, profil, j)
			var n2 := _normale(a1, profil, j + 1)
			var n3 := _normale(a0, profil, j + 1)

			var farbe := STAHL
			var abrieb := 0.0

			if j < hals_index:
				farbe = _lackfarbe(a, y, i, j)
				abrieb = _abrieb(a, y, i, j) * 0.62

				if _kratzer(a, y, i, j):
					farbe = SCHLIFF if _rauschen(i, j, 87) > 0.35 else KERBE
					abrieb = 1.0

				if _kennzeichnung(a, y):
					farbe = EMAIL

					if _rauschen(i, j, 73) < 0.16:
						farbe = EMAIL_ALT

					abrieb = 0.15

			elif j == hals_index:
				farbe = BLANK
				n0 = Vector3.UP
				n1 = Vector3.UP
				n2 = Vector3.UP
				n3 = Vector3.UP

			else:
				farbe = DUNKEL if y > 0.23 else STAHL

			_mantelfeld(k,
				p0, p1, p2, p3,
				n0, n1, n2, n3,
				farbe, abrieb)


# ===========================================================================
# Standring
#
# Der innere Umriss liegt außerhalb des gerundeten Flaschenbodens.
# Die obere Kante schließt am Mantel bei Y = -0,314 an.
# ===========================================================================

static func _standring(k: MeshKit) -> void:
	_stoff(k, DUNKEL)

	k.lathe(PackedVector2Array([
		Vector2(0.0960, -0.360),
		Vector2(0.0990, -0.358),
		Vector2(0.0990, -0.320),
		Vector2(0.0980, -0.314),
		Vector2(0.0960, -0.314),
		Vector2(0.0930, -0.327),
		Vector2(0.0910, -0.340),
		Vector2(0.0910, -0.354),
		Vector2(0.0930, -0.360),
		Vector2(0.0960, -0.360),
	]), SEGMENTE, 24.0)

	# Schmale, nach außen gewalzte blanke Verstärkung.
	_stoff(k, BLANK)

	k.lathe(PackedVector2Array([
		Vector2(0.0990, -0.355),
		Vector2(0.1000, -0.354),
		Vector2(0.1000, -0.349),
		Vector2(0.0990, -0.348),
		Vector2(0.0990, -0.355),
	]), SEGMENTE, 20.0)


# ===========================================================================
# Flaschenhals
# ===========================================================================

static func _hals(k: MeshKit) -> void:
	# Gedrehter, innen offener Übergangsring.
	_stoff(k, EISEN)

	k.lathe(PackedVector2Array([
		Vector2(0.027, 0.276),
		Vector2(0.029, 0.277),
		Vector2(0.029, 0.280),
		Vector2(0.019, 0.280),
		Vector2(0.019, 0.276),
		Vector2(0.027, 0.276),
	]), 24, 24.0)

	# Sechskantmutter über dem Flaschenhals.
	_stoff(k, MESSING_ALT)

	k.push(Vector3(0, 0.283, 0), Vector3(90, 0, 0))
	k.frame(
		MeshKit.ngon(0.029, 6, 30.0),
		MeshKit.ngon(0.019, 6, 30.0),
		0.006
	)
	k.pop()


# ===========================================================================
# Ventil und bestehender seitlicher Anschluss
# ===========================================================================

static func _ventil(k: MeshKit) -> void:
	# Ventilblock mit abgesetzter, gefaster Oberseite.
	_kasten(k, Vector3(0, 0.30125, 0),
		Vector3(0.055, 0.0305, 0.048), MESSING, 0.002)

	# Anschlussstutzen mit unveränderter Achse.
	_stoff(k, MESSING_ALT)

	_rohr(k,
		Vector3(0.0275, 0.296, 0),
		Vector3(0.045, 0.296, 0),
		0.010, 0.0035, 12)

	# Überwurfmutter mit offenem Innenquerschnitt.
	_stoff(k, MESSING)

	k.push(Vector3(0.056, 0.296, 0), Vector3(0, 90, 0))

	k.frame(
		MeshKit.ngon(0.018, 6, 30.0),
		MeshKit.ngon(0.0075, 6, 30.0),
		0.022
	)

	k.pop()

	# Gewindespindel unter dem Handrad.
	_stoff(k, MESSING_HELL)

	_stab(k,
		Vector3(0, 0.3165, 0),
		Vector3(0, 0.322, 0),
		0.009, 10)

	# Der schmale Stellungsanzeiger sitzt auf der Ventilfront.
	_kasten(k, Vector3(0.010, 0.301, -0.025),
		Vector3(0.019, 0.012, 0.002), MESSING_ALT)

	_kasten(k, Vector3(0.010, 0.301, -0.0265),
		Vector3(0.012, 0.003, 0.001), ROT)


# ===========================================================================
# Handrad
#
# Die drei Speichen und der äußere Ring entstehen als flaches,
# zusammenhängendes Profil mit drei echten Öffnungen.
# ===========================================================================

static func _handrad(k: MeshKit) -> void:
	# Zentrale Nabe.
	_stoff(k, PETROL_DUNKEL)

	_scheibe(k, Vector3(0, 0.329, 0),
		Vector3.UP, 0.011, 0.014, 12)

	# Abgenutzter Handradkranz.
	_stoff(k, PETROL_ALT)

	k.lathe(PackedVector2Array([
		Vector2(0.039, 0.322),
		Vector2(0.046, 0.322),
		Vector2(0.049, 0.325),
		Vector2(0.049, 0.333),
		Vector2(0.046, 0.336),
		Vector2(0.039, 0.336),
		Vector2(0.035, 0.333),
		Vector2(0.035, 0.325),
		Vector2(0.039, 0.322),
	]), 24, 32.0)

	# Radiale Speichen mit gekrümmten Anschlussflächen.
	for i: int in 3:
		var a := TAU * float(i) / 3.0

		var p := PackedVector2Array([
			Vector2(0.011, 0.0),
			Vector2(0.035, 0.0),
			Vector2(0.035 * cos(PI / 12.0), 0.035 * sin(PI / 12.0)),
			Vector2(0.011 * cos(PI / 6.0), 0.011 * sin(PI / 6.0)),
		])

		_stoff(k, BLANK if i == 1 else PETROL)

		k.push(Vector3(0, 0.329, 0),
			Vector3(0, -rad_to_deg(a), 0))
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.extrude(p, 0.007, 0.0)
		k.pop()
		k.pop()

	# Blank geriebene Sicherungsmutter.
	_stoff(k, MESSING_HELL)

	_scheibe(k, Vector3(0, 0.338, 0),
		Vector3.UP, 0.0075, 0.004, 6, 0.0005)


# ===========================================================================
# Druckmesser
#
# Achse und Zifferblatt liegen links vor dem Ventil.
# Dunkles Gehäuse, heller Skalenring, eigener Zeiger und rote Reserve.
# ===========================================================================

static func _manometer(k: MeshKit) -> void:
	# Kurzer Messanschluss an der linken Ventilfläche.
	_stoff(k, MESSING_ALT)

	_rohr(k,
		Vector3(-0.0275, 0.296, 0),
		Vector3(-0.043, 0.296, 0),
		0.008, 0.003, 10)

	_kasten(k, Vector3(-0.048, 0.296, 0),
		Vector3(0.010, 0.016, 0.018), MESSING_ALT)

	# Messstutzen zum Instrument.
	_stoff(k, STAHL)

	_rohr(k,
		Vector3(-0.048, 0.296, -0.009),
		Vector3(-0.048, 0.296, -0.019),
		0.006, 0.002, 10)

	k.push(Vector3(-0.048, 0.296, -0.019))

	# Hintere Gehäusescheibe.
	_stoff(k, DUNKEL)
	_scheibe(k, Vector3(0, 0, -0.002),
		Vector3.FORWARD, 0.027, 0.004, 24)

	# Offene Fassung des Instruments.
	_stoff(k, STAHL)

	k.push(Vector3(0, 0, -0.008))
	k.frame(
		MeshKit.ngon(0.027, 24),
		MeshKit.ngon(0.023, 24),
		0.008
	)
	k.pop()

	# Zifferblatt im unteren Teil des Gehäuses.
	_stoff(k, EMAIL_ALT)

	_scheibe(k, Vector3(0, 0, -0.005),
		Vector3.FORWARD, 0.0228, 0.002, 24)

	# Einzelne Skalenstriche mit rotem Warnbereich.
	for i: int in 15:
		var a := deg_to_rad(-135.0 + float(i) * 270.0 / 14.0)
		var lang := 0.0045 if i % 2 == 0 else 0.0027
		var r := 0.020 - lang * 0.5
		var farbe := ROT if i < 3 else DUNKEL

		_kasten(k,
			Vector3(sin(a) * r, cos(a) * r, -0.0064),
			Vector3(0.0011, lang, 0.0008),
			farbe, 0.0, Vector3(0, 0, -rad_to_deg(a)))

	# Der Zeiger steht etwas oberhalb der Reservemarkierung.
	var zeigerwinkel := -49.0
	var winkel := deg_to_rad(zeigerwinkel)
	var richtung := Vector3(sin(winkel), cos(winkel), 0)

	_kasten(k,
		richtung * 0.008 + Vector3(0, 0, -0.0065),
		Vector3(0.0014, 0.012, 0.001),
		ROT, 0.0, Vector3(0, 0, -zeigerwinkel))

	_stoff(k, MESSING)

	_scheibe(k, Vector3(0, 0, -0.0067),
		Vector3.FORWARD, 0.002, 0.0014, 10)

	# Blank gescheuerter Vorderkragen.
	_stoff(k, CHROM)

	k.push(Vector3(0, 0, -0.013))
	k.frame(
		MeshKit.ngon(0.027, 24),
		MeshKit.ngon(0.0225, 24),
		0.002
	)
	k.pop()

	k.pop()


# ===========================================================================
# Schutzkorb
#
# Ein durchgehender, gebogener Stahlbügel schützt das Ventil.
# Die Füße sitzen auf den Schulterflächen bei Y = 0,223.
# Der Bogen bleibt auf der Anschlussseite seitlich offen.
# ===========================================================================

static func _schutzkorb(k: MeshKit) -> void:
	# Zwei an die Schulter angepasste Aufnahmen.
	# Die Unterseite folgt dem Profil zwischen den Höhen 0,214 und 0,223.
	for s: float in SEITEN:
		var winkel := 0.0 if s > 0.0 else 180.0

		_stoff(k, EISEN)

		k.push(Vector3.ZERO, Vector3(0, winkel - 7.5, 0))

		var fuss := PackedVector2Array([
			Vector2(0.083, 0.214),
			Vector2(0.088, 0.214),
			Vector2(0.088, 0.229),
			Vector2(0.069, 0.229),
			Vector2(0.075, 0.223),
			Vector2(0.083, 0.214),
		])

		# Geschlossener Sektor mit zwei seitlichen Stirnflächen.
		_sektor(k, fuss, 15.0, 2)

		k.pop()

	# Durchgehender Bügel ohne überlagerte Endkappen am Scheitel.
	var weg := PackedVector3Array([
		Vector3(-0.079, 0.229, 0),
		Vector3(-0.079, 0.250, 0),
		Vector3(-0.085, 0.270, 0.002),
		Vector3(-0.085, 0.309, 0.006),
		Vector3(-0.083, 0.332, 0.010),
		Vector3(-0.076, 0.345, 0.019),
		Vector3(-0.063, 0.352, 0.031),
		Vector3(-0.038, 0.352, 0.046),
		Vector3(0, 0.352, 0.052),
		Vector3(0.038, 0.352, 0.046),
		Vector3(0.063, 0.352, 0.031),
		Vector3(0.076, 0.345, 0.019),
		Vector3(0.083, 0.332, 0.010),
		Vector3(0.085, 0.309, 0.006),
		Vector3(0.085, 0.270, 0.002),
		Vector3(0.079, 0.250, 0),
		Vector3(0.079, 0.229, 0),
	])

	_stoff(k, DUNKEL)
	k.tube(weg, 0.008, 8, true)


# ===========================================================================
# Geschlossener Drehsektor für die Schutzkorbfüße
#
# MeshKit.lathe erzeugt die umlaufende Mantelfläche.
# Die Endflächen werden separat trianguliert und geschlossen.
# ===========================================================================

static func _sektor(
	k: MeshKit,
	profil: PackedVector2Array,
	winkel: float,
	segmente: int
) -> void:
	k.lathe(profil, segmente, 24.0, winkel)

	var kontur := PackedVector2Array()

	for i: int in range(profil.size() - 1):
		kontur.push_back(profil[i])

	var dreiecke := Geometry2D.triangulate_polygon(kontur)

	for ende: int in 2:
		var a := deg_to_rad(winkel) * float(ende)
		var normal := Vector3(-sin(a), 0, cos(a))

		if ende == 0:
			normal = -normal

		var indices := PackedInt32Array()

		for q: Vector2 in kontur:
			var p := Vector3(q.x * cos(a), q.y, q.x * sin(a))
			indices.push_back(k.vert(p, normal))

		for j: int in range(0, dreiecke.size(), 3):
			k.tri(
				indices[dreiecke[j]],
				indices[dreiecke[j + 1]],
				indices[dreiecke[j + 2]]
			)

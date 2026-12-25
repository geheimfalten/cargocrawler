extends RefCounted

const STAHL := Color("587586")
const DUNKEL := Color("354b57")
const BLANK := Color("abb4ae")
const EISEN := Color("505e62")
const GRUEN := Color("285548")
const GEWEBE := Color("386655")
const SAUM := Color("799080")
const GUMMI := Color("222c2d")
const CREME := Color("dcd5b9")
const ORANGE := Color("df762b")
const DRAHT := Color("b4a78a")
const PAPPE := Color("403e37")
const PAPIER := Color("eee5c8")
const ROSA := Color("d99c9c")
const TINTE := Color("435456")
const BLAU := Color("356899")
const GELB := Color("dfbd53")
const ROT := Color("a33632")
const MESSING := Color("ac9056")


static func ids() -> PackedStringArray:
	return ["au_tragegestell", "pa_frachtbrief", "pa_anhaenger"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	# Baugruppen in Millimetern.
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"au_tragegestell":
			_tragegestell(k)
		"pa_frachtbrief":
			_frachtbrief(k)
		"pa_anhaenger":
			_anhaenger(k)
	k.pop()
	return k.recenter()


static func _blech(k: MeshKit, farbe: Color, p: Vector3, groesse: Vector3, fase: float = 1.5) -> void:
	k.mat(farbe, 0.62, 0.46).box(groesse, fase, p)


static func _stift(k: MeshKit, farbe: Color, p: Vector3, achse: Vector3, radius: float, laenge: float, seiten: int = 10, fase: float = 0.6) -> void:
	k.mat(farbe, 0.76, 0.38).push_dir(p, achse)
	k.cyl(radius, laenge, seiten, fase)
	k.pop()


static func _rohr(k: MeshKit, farbe: Color, punkte: PackedVector3Array, radius: float, seiten: int = 10) -> void:
	k.mat(farbe, 0.68, 0.42).tube(punkte, radius, seiten)


# Geschlossenes Gurtband mit rechteckigem Querschnitt.
# Die Breitenachse bleibt bei den Biegungen erhalten.
static func _band(k: MeshKit, farbe: Color, pfad: PackedVector3Array, quer: Vector3, breite: float, dicke: float) -> void:
	k.mat(farbe, 0.0, 0.87)
	var links := PackedVector3Array()
	var rechts := PackedVector3Array()
	var innen_l := PackedVector3Array()
	var innen_r := PackedVector3Array()
	var normalen := PackedVector3Array()
	var m := pfad.size()
	var q := quer.normalized()
	for i: int in m:
		var t := (pfad[mini(i + 1, m - 1)] - pfad[maxi(i - 1, 0)]).normalized()
		var n := q.cross(t).normalized()
		var a := pfad[i] - q * breite * 0.5
		var b := pfad[i] + q * breite * 0.5
		normalen.push_back(n)
		links.push_back(a + n * dicke * 0.5)
		rechts.push_back(b + n * dicke * 0.5)
		innen_l.push_back(a - n * dicke * 0.5)
		innen_r.push_back(b - n * dicke * 0.5)

	for i: int in m - 1:
		var j := i + 1
		var n0 := normalen[i]
		var n1 := normalen[j]
		k.quad(k.vert(links[i], n0), k.vert(rechts[i], n0),
			k.vert(rechts[j], n1), k.vert(links[j], n1))
		k.quad(k.vert(innen_l[i], -n0), k.vert(innen_r[i], -n0),
			k.vert(innen_r[j], -n1), k.vert(innen_l[j], -n1))
		k.quad(k.vert(links[i], -q), k.vert(innen_l[i], -q),
			k.vert(innen_l[j], -q), k.vert(links[j], -q))
		k.quad(k.vert(rechts[i], q), k.vert(innen_r[i], q),
			k.vert(innen_r[j], q), k.vert(rechts[j], q))

	for e: int in [0, m - 1]:
		var ende := (pfad[0] - pfad[1]).normalized() if e == 0 else (pfad[m - 1] - pfad[m - 2]).normalized()
		k.quad(k.vert(links[e], ende), k.vert(rechts[e], ende),
			k.vert(innen_r[e], ende), k.vert(innen_l[e], ende))


# Gurtbeschlag mit offenem Durchlass und verschiebbarem Mittelsteg.
static func _schnalle(k: MeshKit, p: Vector3, breite: float, hoehe: float) -> void:
	k.push(p)
	k.mat(BLANK, 0.77, 0.36)
	k.frame(MeshKit.round_rect(breite, hoehe, 5.0, 2),
		MeshKit.round_rect(breite - 9.0, hoehe - 9.0, 2.5, 2), 6.0)
	_blech(k, EISEN, Vector3(0, 0, -0.5), Vector3(breite - 5.0, 5, 7), 1.0)
	k.pop()


# 500 x 720 x 260 mm. Die Ladeflaeche liegt auf der +Z-Seite.
static func _tragegestell(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 190.0
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(x, -349, 0),
			Vector3(x, -288, 0),
			Vector3(x, -174, -5),
			Vector3(x, -65, -8),
			Vector3(x, 65, -4),
			Vector3(x, 185, 0),
			Vector3(x, 270, 0),
			Vector3(s * 187, 301, 1),
			Vector3(s * 175, 324, 3),
			Vector3(s * 154, 340, 5),
			Vector3(s * 132, 345, 5)
		]), 11.0, 12)

		k.mat(GUMMI, 0.03, 0.83).push(Vector3(x, -345, 0))
		k.cyl(14, 30, 12, 2.0)
		k.pop()

		for y: float in [-288.0, 270.0]:
			_stift(k, DUNKEL, Vector3(x, y, 0), Vector3.UP, 13.5, 25, 12, 1.0)

	# Der obere Bogen schliesst zwischen den eingezogenen Holmenden.
	_rohr(k, STAHL, PackedVector3Array([
		Vector3(-134, 345, 5),
		Vector3(-90, 348, 5),
		Vector3(-42, 349, 5),
		Vector3(42, 349, 5),
		Vector3(90, 348, 5),
		Vector3(134, 345, 5)
	]), 11.0, 12)

	# Vier Querstreben folgen der Woelbung der Rueckenholme.
	for y: float in [-288.0, -120.0, 90.0, 270.0]:
		var z := 0.0
		if y == -120.0:
			z = -6.5
		elif y == 90.0:
			z = -3.0
		_rohr(k, STAHL, PackedVector3Array([
			Vector3(-190, y, z),
			Vector3(-150, y, z),
			Vector3(-108, y, z + 5),
			Vector3(0, y, z + 9),
			Vector3(108, y, z + 5),
			Vector3(150, y, z),
			Vector3(190, y, z)
		]), 8.5, 10)
		for s: float in [-1.0, 1.0]:
			_blech(k, DUNKEL, Vector3(s * 180, y, z), Vector3(31, 24, 21), 3.0)
			_stift(k, BLANK, Vector3(s * 179, y, z - 11.5), Vector3.FORWARD, 4.5, 4, 8, 0.0)

	for s: float in [-1.0, 1.0]:
		_schultergurt(k, s)
	_beckengurt(k)
	_ablage(k)
	_spannriemen(k, 177.0, -57.0)
	_spannriemen(k, -171.0, 63.0)
	_drahtflicken(k)


static func _schultergurt(k: MeshKit, s: float) -> void:
	var x := s * 99.0
	var pfad := PackedVector3Array([
		Vector3(x, 270, 5),
		Vector3(x, 281, -12),
		Vector3(x, 280, -34),
		Vector3(x, 266, -54),
		Vector3(x, 238, -69),
		Vector3(x, 189, -78),
		Vector3(x, 120, -82),
		Vector3(x, 48, -82),
		Vector3(x, -20, -77),
		Vector3(x, -65, -71)
	])
	_band(k, GRUEN, pfad, Vector3.RIGHT, 62, 12)

	# Schmale, umgeschlagene Webkanten an beiden Seiten des Polsters.
	for rand: float in [-1.0, 1.0]:
		var saum := PackedVector3Array()
		for i: int in pfad.size():
			var t := (pfad[mini(i + 1, pfad.size() - 1)] - pfad[maxi(0, i - 1)]).normalized()
			var n := Vector3.RIGHT.cross(t).normalized()
			saum.push_back(pfad[i] + Vector3.RIGHT * rand * 26.0 + n * 6.1)
		_band(k, SAUM, saum, Vector3.RIGHT, 2.5, 1.5)

	_band(k, GEWEBE, PackedVector3Array([
		Vector3(x, -48, -75),
		Vector3(x, -72, -73),
		Vector3(x, -94, -66),
		Vector3(x, -131, -54),
		Vector3(x, -190, -33),
		Vector3(x, -252, -12),
		Vector3(x, -288, 2)
	]), Vector3.RIGHT, 39, 5)

	k.push(Vector3(x, -64, -79), Vector3(-9, 0, 0))
	_schnalle(k, Vector3.ZERO, 53, 38)
	k.mat(GRUEN, 0.0, 0.89).box(Vector3(38, 22, 3), 0.7, Vector3(0, -11, -4.5))
	k.pop()

	# Doppelter Umschlag am oberen Querrohr.
	k.mat(GEWEBE, 0.0, 0.86).box(Vector3(65, 17, 7), 1.5, Vector3(x, 248, -70))
	for dy: float in [-4.0, 4.0]:
		k.mat(CREME, 0.0, 0.86).box(Vector3(54, 1.4, 1.2), 0.0, Vector3(x, 248 + dy, -74))

	# Die zurueckgefuehrte lose Lasche bleibt am Gurt gefasst.
	k.push(Vector3(x, -112, -66), Vector3(-18, 0, 0))
	k.mat(GRUEN, 0.0, 0.87).box(Vector3(36, 52, 4), 1.0)
	k.mat(GUMMI, 0.0, 0.8).box(Vector3(43, 10, 7), 1.0, Vector3(0, -13, -1))
	k.pop()


static func _beckengurt(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var pfad := PackedVector3Array([
			Vector3(s * 108, -244, -6),
			Vector3(s * 163, -244, -12),
			Vector3(s * 202, -244, -21),
			Vector3(s * 225, -244, -38),
			Vector3(s * 232, -244, -54),
			Vector3(s * 225, -244, -68),
			Vector3(s * 200, -244, -76),
			Vector3(s * 140, -244, -79),
			Vector3(s * 74, -244, -80),
			Vector3(s * 23, -244, -80)
		])
		_band(k, GRUEN, pfad, Vector3.UP, 67, 8)
		k.mat(GEWEBE, 0.0, 0.86).box(Vector3(112, 45, 4), 1.5, Vector3(s * 104, -244, -85))
		for y: float in [-258.0, -230.0]:
			k.mat(SAUM, 0.0, 0.82).box(Vector3(102, 1.8, 1.4), 0.0, Vector3(s * 104, y, -87.5))
		k.mat(GUMMI, 0.0, 0.78).box(Vector3(13, 57, 8), 1.5, Vector3(s * 69, -244, -85))
		_blech(k, DUNKEL, Vector3(s * 190, -244, -13), Vector3(27, 74, 13), 2.5)
		_stift(k, BLANK, Vector3(s * 190, -244, -21), Vector3.FORWARD, 5, 4, 8, 0.0)

	k.mat(GUMMI, 0.08, 0.7).box(Vector3(79, 53, 13), 3, Vector3(0, -244, -82))
	_blech(k, EISEN, Vector3(0, -244, -87), Vector3(43, 41, 5), 2)
	k.mat(GRUEN, 0.05, 0.69).box(Vector3(29, 23, 3), 1.0, Vector3(0, -244, -88.5))
	for y: float in [-250.0, -244.0, -238.0]:
		k.mat(BLANK, 0.5, 0.5).box(Vector3(17, 1.8, 1.2), 0.0, Vector3(0, y, -89.4))


static func _ablage(k: MeshKit) -> void:
	# Die offene, klappbare Lippe traegt nur am unteren Beutelrand.
	_blech(k, STAHL, Vector3(0, -332, 84), Vector3(460, 12, 150), 3.0)
	_blech(k, DUNKEL, Vector3(0, -315, 163), Vector3(460, 42, 14), 3.0)
	_blech(k, BLANK, Vector3(0, -295, 163), Vector3(452, 5, 12), 1.5)

	for x: float in [-171.0, -86.0, 0.0, 86.0, 171.0]:
		k.mat(GUMMI, 0.0, 0.84).box(Vector3(25, 4, 118), 1.2, Vector3(x, -325, 84))
		_blech(k, DUNKEL, Vector3(x, -340, 85), Vector3(13, 8, 129), 2.0)

	for s: float in [-1.0, 1.0]:
		_blech(k, DUNKEL, Vector3(s * 212, -326, 7), Vector3(46, 44, 28), 4.0)
		_stift(k, EISEN, Vector3(s * 218, -329, 15), Vector3.RIGHT, 14, 54, 12, 1.5)
		_stift(k, BLANK, Vector3(s * 246, -329, 15), Vector3.RIGHT, 10, 8, 10, 1.0)
		_stift(k, DUNKEL, Vector3(s * 192, -329, 15), Vector3.RIGHT, 16, 15, 12, 1.0)

		# Seitliche Anschlaglasche mit schraeg ansteigender Kante.
		k.mat(STAHL, 0.58, 0.5)
		k.push(Vector3(s * 222, -327, 16), Vector3(0, -90, 0))
		k.extrude(PackedVector2Array([
			Vector2(-10, -5), Vector2(135, -5),
			Vector2(135, 8), Vector2(32, 30),
			Vector2(3, 32), Vector2(-10, 20)
		]), 8, 1.5)
		k.pop()

		k.mat(ORANGE, 0.19, 0.62).box(Vector3(39, 12, 3), 0.8, Vector3(s * 183, -314, 168.5))


static func _spannriemen(k: MeshKit, y: float, ratsche_x: float) -> void:
	# Die gerundeten Ecken liegen ausserhalb des freien Laderaums.
	var pfad := PackedVector3Array([
		Vector3(-190, y, 0),
		Vector3(-206, y, 9),
		Vector3(-216, y, 29),
		Vector3(-217, y, 97),
		Vector3(-210, y, 121),
		Vector3(-194, y, 137),
		Vector3(-169, y, 144),
		Vector3(-110, y, 145),
		Vector3(0, y, 145),
		Vector3(110, y, 145),
		Vector3(169, y, 144),
		Vector3(194, y, 137),
		Vector3(210, y, 121),
		Vector3(217, y, 97),
		Vector3(216, y, 29),
		Vector3(206, y, 9),
		Vector3(190, y, 0)
	])
	_band(k, GEWEBE, pfad, Vector3.UP, 43, 5)

	for s: float in [-1.0, 1.0]:
		var z := -5.0 if y < 0.0 else 0.0
		_stift(k, DUNKEL, Vector3(s * 190, y, z), Vector3.UP, 14.5, 51, 10, 1.0)
		_blech(k, EISEN, Vector3(s * 203, y, 8), Vector3(17, 49, 16), 2.0)
		_stift(k, BLANK, Vector3(s * 213, y, 8), Vector3.RIGHT, 5, 6, 8, 0.0)
		k.mat(SAUM, 0.0, 0.87).box(Vector3(46, 3, 1.5), 0.0, Vector3(s * 135, y + 15, 148))
		k.mat(SAUM, 0.0, 0.87).box(Vector3(46, 3, 1.5), 0.0, Vector3(s * 135, y - 15, 148))

	k.push(Vector3(ratsche_x, y, 145))
	_blech(k, DUNKEL, Vector3(0, 0, 3), Vector3(82, 52, 7), 2.0)
	for s: float in [-1.0, 1.0]:
		_blech(k, BLANK, Vector3(0, s * 24, 10), Vector3(80, 5, 18), 1.5)
		_stift(k, EISEN, Vector3(-22, s * 27, 11), Vector3.UP, 8, 5, 10, 0.6)
		_stift(k, BLANK, Vector3(-22, s * 30, 11), Vector3.UP, 4, 3, 8, 0.0)

	_stift(k, EISEN, Vector3(-22, 0, 11), Vector3.UP, 9, 45, 12, 1.0)
	_stift(k, BLANK, Vector3(29, 0, 10), Vector3.UP, 5, 46, 10, 0.5)
	for s: float in [-1.0, 1.0]:
		_blech(k, STAHL, Vector3(1, s * 17, 16), Vector3(54, 5, 8), 1.0)
	_blech(k, ORANGE, Vector3(25, 0, 19), Vector3(20, 40, 9), 2.0)
	for x: float in [20.0, 25.0, 30.0]:
		k.mat(GUMMI, 0.0, 0.77).box(Vector3(1.8, 31, 1.8), 0.0, Vector3(x, 0, 23.5))
	k.pop()


static func _drahtflicken(k: MeshKit) -> void:
	# Eine fremde Huelse mit eng gewickeltem, verdrilltem Sicherungsdraht.
	k.push(Vector3(-190, 15, -5.5), Vector3(1.5, 0, 0))
	k.mat(Color("887b60"), 0.48, 0.63)
	k.cyl(13.5, 77, 12, 1.0)
	_blech(k, EISEN, Vector3(-9, 0, -8), Vector3(12, 67, 8), 1.0)

	var wicklung := PackedVector3Array()
	for i: int in 49:
		var a := TAU * float(i) / 8.0
		wicklung.push_back(Vector3(15.6 * cos(a), -30.0 + float(i) * 1.25, 15.6 * sin(a)))
	_rohr(k, DRAHT, wicklung, 1.65, 5)

	_rohr(k, DRAHT, PackedVector3Array([
		Vector3(15.6, 30, 0),
		Vector3(16, 33, -7),
		Vector3(11, 34, -14),
		Vector3(7, 29, -17),
		Vector3(12, 25, -19),
		Vector3(16, 27, -16),
		Vector3(13, 33, -12)
	]), 1.6, 5)
	k.pop()


# Flache Druckleisten. Die sichtbare Seite liegt bei negativem Z.
static func _druck(k: MeshKit, farbe: Color, x: float, y: float, w: float, h: float, z: float) -> void:
	k.mat(farbe, 0.0, 0.9).box(Vector3(w, h, 0.6), 0.0, Vector3(x, y, z))


static func _stempelring(k: MeshKit, farbe: Color, p: Vector3, aussen: float, innen: float, segmente: int) -> void:
	k.mat(farbe, 0.0, 0.92).push(p)
	k.frame(MeshKit.ngon(aussen, segmente), MeshKit.ngon(innen, segmente), 0.6)
	k.pop()


# 240 x 340 x 30 mm. Brett von Z = 0 bis 6, Klemme bis Z = -24.
static func _frachtbrief(k: MeshKit) -> void:
	k.mat(PAPPE, 0.0, 0.91).push(Vector3(0, 0, 3))
	k.extrude(MeshKit.round_rect(240, 340, 8, 3), 6, 1.3)
	k.pop()

	# Rosa Durchschlag, seitlich und unten deutlich sichtbar.
	k.mat(ROSA, 0.0, 0.88).push(Vector3(3, -9, -0.7))
	k.extrude(PackedVector2Array([
		Vector2(-106, -150), Vector2(99, -150),
		Vector2(106, -143), Vector2(106, 150),
		Vector2(-106, 150)
	]), 1.4, 0.25)
	k.pop()

	# Das Formular ist als durchgehendes, duennes Blatt aufgebaut.
	# In der bedruckten Mitte liegt es glatt, die freien Enden wellen sich.
	k.mat(PAPIER, 0.0, 0.88)
	_band(k, PAPIER, PackedVector3Array([
		Vector3(-2, -153, -5.5),
		Vector3(-2, -146, -6.6),
		Vector3(-2, -137, -5.1),
		Vector3(-2, -127, -3.1),
		Vector3(-2, -118, -2.2),
		Vector3(-2, 108, -2.2),
		Vector3(-2, 122, -2.8),
		Vector3(-2, 132, -3.5),
		Vector3(-2, 143, -2.3)
	]), Vector3.RIGHT, 206, 1.4)

	# Kopfstreifen und abstraktes Absenderzeichen.
	_druck(k, GRUEN, -78, 99, 34, 9, -3.2)
	_druck(k, CREME, -84, 99, 3, 6, -3.9)
	_druck(k, CREME, -77, 99, 3, 6, -3.9)
	_druck(k, TINTE, -18, 101, 69, 2.8, -3.2)
	_druck(k, TINTE, -29, 94, 47, 1.4, -3.2)
	_druck(k, TINTE, 68, 99, 44, 1.6, -3.2)
	_druck(k, GRUEN, -2, 85, 186, 2.4, -3.2)

	# Adresse und zwei voneinander getrennte Referenzfelder.
	for y: float in [73.0, 61.0, 49.0]:
		_druck(k, TINTE, -48, y, 94, 1.2, -3.2)
		_druck(k, TINTE, 52, y, 78, 1.2, -3.2)

	# Tabellenraster mit breiter Beschreibungsspalte.
	for y: float in [34.0, 20.0, 3.0, -14.0, -31.0, -48.0, -65.0]:
		_druck(k, TINTE, -2, y, 186, 1.3, -3.2)
	for x: float in [-95.0, -72.0, 22.0, 57.0, 91.0]:
		_druck(k, TINTE, x, -15.5, 1.2, 98, -3.3)

	_druck(k, GRUEN, -26, 27, 65, 3.4, -3.2)
	_druck(k, GRUEN, 39, 27, 19, 3.4, -3.2)
	_druck(k, GRUEN, 74, 27, 20, 3.4, -3.2)
	_druck(k, TINTE, -58, -84, 74, 1.3, -3.2)
	_druck(k, TINTE, -58, -104, 74, 1.3, -3.2)
	_druck(k, TINTE, -82, -99, 26, 2.6, -3.2)

	# Schraeg aufgesetzter blauer Kontrollstempel, ohne Schrift.
	k.push(Vector3(53, -92, -3.3), Vector3(0, 0, -13))
	_stempelring(k, BLAU, Vector3.ZERO, 22, 19.5, 20)
	_stempelring(k, BLAU, Vector3.ZERO, 16.5, 15.2, 16)
	_druck(k, BLAU, 0, 0, 25, 4, -0.1)
	_druck(k, BLAU, -3, 6, 13, 2, -0.1)
	_druck(k, BLAU, 3, -6, 13, 2, -0.1)
	k.pop()

	_klemme(k)


static func _klemme(k: MeshKit) -> void:
	# Festes Widerlager und durchgesteckte Drehachse.
	_blech(k, DUNKEL, Vector3(0, 151, -3.5), Vector3(110, 31, 7), 2.0)
	for s: float in [-1.0, 1.0]:
		_blech(k, BLANK, Vector3(s * 45, 150, -10), Vector3(9, 21, 17), 1.5)
		_stift(k, EISEN, Vector3(s * 48, 151, -15), Vector3.RIGHT, 5, 10, 8, 0.0)

	_stift(k, BLANK, Vector3(0, 151, -15), Vector3.RIGHT, 4, 96, 10, 0.0)

	# Abgekantete Federzunge mit breiter Druckkante auf dem Papier.
	k.mat(BLANK, 0.78, 0.35)
	k.push(Vector3(0, 0, 0), Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(5, 117), Vector2(10, 117),
		Vector2(19, 141), Vector2(23, 150),
		Vector2(24, 158), Vector2(20, 160),
		Vector2(16, 148), Vector2(13, 141),
		Vector2(5, 123)
	]), 78, 0.8)
	k.pop()

	k.mat(GUMMI, 0.0, 0.76).box(Vector3(96, 9, 6), 1.6, Vector3(0, 119, -6))
	_blech(k, EISEN, Vector3(0, 121, -10), Vector3(98, 7, 4), 1.0)
	for x: float in [-24.0, 0.0, 24.0]:
		k.push(Vector3(x, 143, -19.2), Vector3(-19, 0, 0))
		k.mat(DUNKEL, 0.4, 0.58).box(Vector3(3, 12, 2), 0.5)
		k.pop()


# 120 x 200 x 12 mm. Der Karton endet bei Y = 65.
# Die Drahtschlaufe fuehrt wirklich durch die ausgestanzte Oese.
static func _anhaenger(k: MeshKit) -> void:
	var mitte := Vector2(0, 45)
	var aussen := PackedVector2Array([
		Vector2(60, 45),
		Vector2(40, 65),
		Vector2(16, 65),
		Vector2(0, 65),
		Vector2(-16, 65),
		Vector2(-40, 65),
		Vector2(-60, 45),
		Vector2(-60, -35),
		Vector2(-60, -94),
		Vector2(-54, -100),
		Vector2(0, -100),
		Vector2(54, -100),
		Vector2(60, -94),
		Vector2(60, -35)
	])
	var loch := PackedVector2Array()
	for p: Vector2 in aussen:
		loch.push_back(mitte + (p - mitte).normalized() * 7.5)
	k.mat(GELB, 0.0, 0.88).frame(aussen, loch, 3.2)

	# Beidseitig aufgebordelte Metallhuelse.
	k.mat(MESSING, 0.73, 0.47)
	k.push_dir(Vector3(0, 45, 0), Vector3.BACK)
	k.lathe(PackedVector2Array([
		Vector2(6.1, -3.3),
		Vector2(10.3, -3.3),
		Vector2(11.5, -2.6),
		Vector2(11.5, -1.6),
		Vector2(7.7, -1.3),
		Vector2(7.7, 1.3),
		Vector2(11.5, 1.6),
		Vector2(11.5, 2.6),
		Vector2(10.3, 3.3),
		Vector2(6.1, 3.3),
		Vector2(5.5, 2.5),
		Vector2(5.5, -2.5),
		Vector2(6.1, -3.3)
	]), 16, 32.0)
	k.pop()

	# Verstaerkter Schulterfalz des Kartons.
	_druck(k, Color("b28e37"), 0, 23, 108, 2.2, -1.9)
	_druck(k, GRUEN, -38, 15, 27, 5, -1.9)
	_druck(k, GRUEN, -16, 15, 9, 5, -1.9)

	# Genau drei Schreiblinien.
	for y: float in [1.0, -17.0, -35.0]:
		_druck(k, TINTE, 0, y, 101, 1.6, -1.9)

	k.push(Vector3(19, -67, -1.9), Vector3(0, 0, 12))
	_stempelring(k, ROT, Vector3.ZERO, 21.5, 18.5, 24)
	_stempelring(k, ROT, Vector3.ZERO, 15.5, 14.2, 16)
	_druck(k, ROT, 0, 0, 22, 4, -0.1)
	k.pop()

	# Schmaler gefalteter Rand auf der Rueckseite.
	k.mat(Color("c5a044"), 0.0, 0.91).box(Vector3(101, 7, 0.8), 0.0, Vector3(0, -91, 2.0))

	# Flachgedrueckter Drahtring in der YZ-Ebene.
	# Aussengrenzen einschliesslich Drahtstaerke: Y = 100, Z = +/-6.
	var ring := PackedVector3Array([
		Vector3(0, 45, 0),
		Vector3(0, 45, 2.5),
		Vector3(0, 47, 4.3),
		Vector3(0, 52, 5),
		Vector3(0, 68, 5),
		Vector3(0, 84, 5),
		Vector3(0, 93, 4.5),
		Vector3(0, 97, 3.2),
		Vector3(0, 99, 1.6),
		Vector3(0, 99, -1.6),
		Vector3(0, 97, -3.2),
		Vector3(0, 93, -4.5),
		Vector3(0, 84, -5),
		Vector3(0, 68, -5),
		Vector3(0, 52, -5),
		Vector3(0, 47, -4.3),
		Vector3(0, 45, -2.5),
		Vector3(0, 45, 0)
	])
	# Kurzer gerader Scheitel fuer die exakte Aussenhoehe.
	ring.insert(9, Vector3(0, 99, 0))
	k.mat(BLANK, 0.84, 0.34).tube(ring, 1.0, 8, false)

	# Presshuelse des Drahtverschlusses oberhalb des Kartons.
	_stift(k, EISEN, Vector3(0, 77, -4.5), Vector3.UP, 1.5, 11, 8, 0.3)

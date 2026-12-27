extends RefCounted

## ASTERION - Sprunganlage eines schweren Frachters.
## Einbaukoordinaten in Metern. Vorderseite -Z, Hochachse +Y.
## Die Urspruenge sind mechanische Bezugspunkte und bleiben unveraendert.

const PETROL := Color("1f4a50")
const LACK := Color("346065")
const DUNKEL := Color("183438")
const CREME := Color("d8cdb0")
const EMAIL := Color("b8ad91")
const KUPFER := Color("b06a3c")
const BRONZE := Color("875032")
const MESSING := Color("b69858")
const STAHL := Color("798687")
const EISEN := Color("465256")
const ALU := Color("a9b3af")
const GRAPHIT := Color("30393c")
const SCHWARZ := Color("171b1c")
const GUMMI := Color("222728")
const GLAS := Color("102b30")
const LICHT := Color("6fd8cf")
const GELB := Color("d9a92e")
const ROT := Color("a53931")
const DUNKELROT := Color("702e29")
const ROST := Color("794937")


static func ids() -> PackedStringArray:
	return [
		"sg_kern",
		"sg_zelle",
		"sg_spule",
		"sg_kurs",
		"sg_pult",
		"sg_hebel",
		"sg_boje",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"sg_kern": _kern(k)
		"sg_zelle": _zelle(k)
		"sg_spule": _spule(k)
		"sg_kurs": _kurs(k)
		"sg_pult": _pult(k)
		"sg_hebel": _hebel(k)
		"sg_boje": _boje(k)
		_:
			push_error("Unbekanntes Sprungaggregat: " + id)
	return k


# ---------------------------------------------------------------------------
# Drehteile, Leitungen und Beschlaege
# ---------------------------------------------------------------------------

static func _scheibe(k: MeshKit, p: Vector3, n: Vector3,
		r: float, h: float, seiten: int = 12, fase: float = 0.002) -> void:
	k.push_dir(p, n)
	k.cyl(r, h, seiten, fase)
	k.pop()


static func _stab(k: MeshKit, a: Vector3, b: Vector3,
		r: float, seiten: int = 8, fase: float = 0.0) -> void:
	_scheibe(k, (a + b) * 0.5, b - a, r, a.distance_to(b), seiten, fase)


static func _holm(k: MeshKit, a: Vector3, b: Vector3,
		w: float, d: float, fase: float = 0.003) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), d), fase)
	k.pop()


static func _huelse(k: MeshKit, p: Vector3, n: Vector3,
		r: float, ri: float, h: float, seiten: int = 16) -> void:
	var a := h * 0.5
	k.push_dir(p, n)
	k.lathe(PackedVector2Array([
		Vector2(r, -a), Vector2(r, a),
		Vector2(ri, a), Vector2(ri, -a),
		Vector2(r, -a),
	]), seiten, 24.0)
	k.pop()


static func _ring(k: MeshKit, p: Vector3, n: Vector3,
		r: float, draht: float, seg: int = 24, seiten: int = 6) -> void:
	k.push_dir(p, n)
	k.torus(r, draht, seg, seiten)
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3, n: Vector3,
		r: float = 0.012) -> void:
	k.mat(ALU, 0.83, 0.39)
	k.bolt(p - n.normalized() * r * 0.28, n, r)


## Geschlossene Druckzeichen aus den Rechtecken der MeshKit-Schrift.
## Die Zeichen sind in die lackierte Grundplatte eingelassen.
static func _schild(k: MeshKit, p: Vector3, h: float,
		grund: Color = SCHWARZ, tinte: Color = CREME) -> void:
	var font := MeshKit.new()
	font.label("ASTERION", h)
	var punkte: PackedVector3Array = font.felder()[Mesh.ARRAY_VERTEX]
	var breite := 47.0 * h / 7.0

	k.push(p, Vector3(0, 180, 0))
	k.mat(grund, 0.42, 0.56)
	k.box(Vector3(breite + h * 0.85, h * 1.65, 0.022), 0.003)

	k.mat(tinte, 0.18, 0.57)
	for i: int in range(0, punkte.size(), 4):
		var a := punkte[i]
		var b := punkte[i + 2]
		var m := (a + b) * 0.5
		var mass := (b - a).abs()
		m.z = 0.0105
		k.box(Vector3(mass.x * 0.96, mass.y * 0.985, 0.010), 0.0, m)
	k.pop()


## Offene Kabelaufnahme. Die gelbe Stirnflaeche liegt auf der Sollhoehe.
static func _buchse(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	k.mat(GRAPHIT, 0.76, 0.44)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.087),
		Vector2(0.052, -0.087),
		Vector2(0.058, -0.080),
		Vector2(0.058, -0.058),
		Vector2(0.050, -0.049),
		Vector2(0.050, -0.013),
		Vector2(0.036, -0.013),
		Vector2(0.036, -0.054),
		Vector2(0, -0.054),
	]), 16, 25.0)

	k.mat(GELB, 0.24, 0.55)
	_huelse(k, Vector3(0, -0.012, 0), Vector3.UP, 0.060, 0.034, 0.024)

	k.mat(MESSING, 0.82, 0.35)
	for x: float in [-0.013, 0.013]:
		for z: float in [-0.013, 0.013]:
			_scheibe(k, Vector3(x, -0.039, z), Vector3.UP,
				0.0045, 0.036, 6, 0.0)
	k.pop()


## Wicklung auf einem massiven magnetischen Polschuh.
## Eine durchgehende Profilkontur bildet die einzelnen Kupferlagen.
## Die schwarzen Baender umschliessen die Wicklung als eigene Hohlkoerper.
static func _wicklung(k: MeshKit, r: float, laenge: float,
		lagen: int, seiten: int, band: float) -> void:
	var h := laenge * 0.5
	var schritt := laenge / float(lagen)
	var nut := minf(0.009, r * 0.095)
	var profil := PackedVector2Array()
	profil.push_back(Vector2(r - nut, -h))
	for j: int in lagen:
		var y := -h + float(j) * schritt
		profil.push_back(Vector2(r, y + schritt * 0.25))
		profil.push_back(Vector2(r, y + schritt * 0.75))
		profil.push_back(Vector2(r - nut, y + schritt))
	profil.push_back(Vector2(r * 0.61, h))
	profil.push_back(Vector2(r * 0.61, -h))
	profil.push_back(Vector2(r - nut, -h))

	k.mat(KUPFER, 0.83, 0.41)
	k.lathe(profil, seiten, 28.0)

	k.mat(EISEN, 0.78, 0.48)
	k.cyl(r * 0.65, laenge + 0.026, seiten, 0.004)

	k.mat(SCHWARZ, 0.08, 0.79)
	for s: float in [-1.0, 1.0]:
		_huelse(k, Vector3(0, s * laenge * 0.275, 0),
			Vector3.UP, r + 0.007, r - nut - 0.004, band, seiten)


## Kleines mechanisches Instrument mit eingefasstem Zifferblatt.
static func _manometer(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p)
	k.mat(EISEN, 0.78, 0.44)
	_scheibe(k, Vector3.ZERO, Vector3.FORWARD, r, 0.047, 16, 0.004)
	k.mat(CREME, 0.12, 0.62)
	_scheibe(k, Vector3(0, 0, -0.024), Vector3.FORWARD,
		r * 0.83, 0.016, 16, 0.0)
	k.mat(STAHL, 0.82, 0.35)
	_huelse(k, Vector3(0, 0, -0.026), Vector3.FORWARD,
		r * 0.98, r * 0.79, 0.024, 16)

	for i: int in 7:
		var winkel := -112.0 + float(i) * 37.0
		k.push(Vector3.ZERO, Vector3(0, 0, winkel))
		k.mat(ROT if i == 6 else GRAPHIT, 0.20, 0.58)
		k.box(Vector3(0.005, r * 0.16, 0.010), 0.0,
			Vector3(0, r * 0.62, -0.031))
		k.pop()

	k.push(Vector3.ZERO, Vector3(0, 0, -47))
	k.mat(DUNKELROT, 0.45, 0.51)
	k.box(Vector3(0.007, r * 0.78, 0.014), 0.001,
		Vector3(0, r * 0.235, -0.034))
	k.pop()
	k.mat(GRAPHIT, 0.72, 0.41)
	_scheibe(k, Vector3(0, 0, -0.037), Vector3.FORWARD,
		0.010, 0.014, 8, 0.0)
	k.pop()


# ---------------------------------------------------------------------------
# SG-KERN   1.30 x 1.40 x 1.70
# ---------------------------------------------------------------------------

## Zwei hohle Joche tragen acht axiale Wickelpakete und die durchgehende
## Fuehrung. Die vier Laengstraeger verbinden beide Joche mit den Fuessen.
static func _kern(k: MeshKit) -> void:
	# Das Innenprofil ist auch zwischen den Polygonpunkten weiter als 0.20.
	k.mat(EISEN, 0.78, 0.46)
	_huelse(k, Vector3(0, 0, -0.065), Vector3.BACK,
		0.279, 0.216, 1.180, 24)

	k.mat(STAHL, 0.84, 0.37)
	_huelse(k, Vector3(0, 0, -0.652), Vector3.BACK,
		0.310, 0.213, 0.100, 24)
	k.mat(SCHWARZ, 0.12, 0.75)
	_huelse(k, Vector3(0, 0, -0.708), Vector3.BACK,
		0.276, 0.212, 0.032, 24)
	k.mat(LICHT, 0.20, 0.36, 0.19)
	_huelse(k, Vector3(0, 0, -0.719), Vector3.BACK,
		0.257, 0.245, 0.021, 24)

	# Schwerer hinterer Abschluss und die feste Kontaktplatte.
	k.mat(PETROL, 0.62, 0.53)
	_scheibe(k, Vector3(0, 0, 0.632), Vector3.BACK,
		0.559, 0.262, 20, 0.021)
	k.mat(GRAPHIT, 0.73, 0.49)
	_scheibe(k, Vector3(0, 0, 0.789), Vector3.BACK,
		0.418, 0.122, 20, 0.015)
	k.mat(MESSING, 0.80, 0.42)
	_scheibe(k, Vector3(0, 0, 0.481), Vector3.BACK,
		0.192, 0.065, 16, 0.005)

	# Zwei geschlossene, ausgesparte Rahmen.
	for z: float in [-0.505, 0.502]:
		k.push(Vector3(0, 0, z))
		k.mat(PETROL, 0.64, 0.53)
		k.frame(MeshKit.round_rect(1.244, 1.208, 0.194, 3),
			MeshKit.round_rect(0.948, 0.928, 0.307, 3), 0.121)
		k.pop()

	# Acht Spulen. Die Anschluesse liegen jeweils auf derselben Radialebene.
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 45.0))
		k.push(Vector3(0, 0.424, -0.032), Vector3(90, 0, 0))
		_wicklung(k, 0.151, 0.948, 5, 10, 0.071)
		k.pop()

		k.mat(BRONZE, 0.76, 0.48)
		_scheibe(k, Vector3(0, 0.424, -0.514), Vector3.FORWARD,
			0.146, 0.049, 10, 0.005)
		k.mat(GRAPHIT, 0.68, 0.51)
		_scheibe(k, Vector3(0, 0.424, -0.553), Vector3.FORWARD,
			0.090, 0.050, 10, 0.003)

		# Gebogener Hochstromleiter zwischen Polschuh und Sammelschiene.
		k.mat(GUMMI, 0.09, 0.76)
		k.tube(PackedVector3Array([
			Vector3(0, 0.424, -0.565),
			Vector3(0, 0.424, -0.615),
			Vector3(0.023, 0.403, -0.650),
			Vector3(0.053, 0.358, -0.667),
			Vector3(0.055, 0.300, -0.665),
			Vector3(0.047, 0.270, -0.641),
		]), 0.025, 7)
		k.mat(MESSING, 0.78, 0.42)
		_scheibe(k, Vector3(0, 0.424, -0.579), Vector3.FORWARD,
			0.041, 0.039, 8, 0.0)
		k.pop()

	# Durchgehende Seitenwangen und verschraubte Standplatten.
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.67, 0.56)
		k.box(Vector3(0.114, 0.151, 1.366), 0.015,
			Vector3(s * 0.593, -0.514, 0.040))
		k.mat(LACK, 0.62, 0.51)
		k.box(Vector3(0.099, 0.099, 1.290), 0.012,
			Vector3(s * 0.547, 0.515, 0.012))

		for z: float in [-0.510, 0.543]:
			k.mat(EISEN, 0.77, 0.49)
			k.box(Vector3(0.161, 0.180, 0.197), 0.015,
				Vector3(s * 0.534, -0.573, z))
			k.mat(GRAPHIT, 0.61, 0.62)
			k.box(Vector3(0.235, 0.067, 0.266), 0.010,
				Vector3(s * 0.510, -0.6665, z))
			k.mat(STAHL, 0.77, 0.43)
			_scheibe(k, Vector3(s * 0.598, -0.627, z),
				Vector3.UP, 0.021, 0.023, 6, 0.0)

	# Anschlussbruecke auf dem oberen Pol.
	k.mat(PETROL, 0.65, 0.49)
	k.box(Vector3(0.245, 0.099, 0.523), 0.015,
		Vector3(0, 0.588, 0.040))
	k.mat(EISEN, 0.75, 0.46)
	k.box(Vector3(0.193, 0.041, 0.178), 0.006,
		Vector3(0, 0.633, 0.050))
	_buchse(k, Vector3(0, 0.700, 0.050))

	# Die zweiteilige Schutzklappe ist nach rechts zusammengefaltet.
	# Beide Blaetter bleiben vollstaendig ausserhalb des Einschubkanals.
	k.mat(EISEN, 0.74, 0.45)
	k.box(Vector3(0.091, 0.449, 0.169), 0.009,
		Vector3(0.320, 0, -0.673))
	k.mat(STAHL, 0.81, 0.40)
	_scheibe(k, Vector3(0.315, 0, -0.749), Vector3.UP,
		0.039, 0.490, 10, 0.004)

	k.mat(CREME, 0.40, 0.56)
	k.box(Vector3(0.225, 0.454, 0.047), 0.011,
		Vector3(0.428, 0, -0.764))
	k.mat(PETROL, 0.61, 0.54)
	k.box(Vector3(0.218, 0.438, 0.043), 0.010,
		Vector3(0.439, 0, -0.806))

	k.mat(GRAPHIT, 0.70, 0.47)
	_scheibe(k, Vector3(0.538, 0, -0.787), Vector3.UP,
		0.033, 0.459, 10, 0.003)
	k.mat(EMAIL, 0.40, 0.57)
	k.box(Vector3(0.151, 0.149, 0.027), 0.005,
		Vector3(0.428, 0.038, -0.8365))
	k.mat(SCHWARZ, 0.20, 0.63)
	for j: int in 3:
		k.push(Vector3(0.389 + float(j) * 0.039, 0.038, -0.846),
			Vector3(0, 0, -23))
		k.box(Vector3(0.017, 0.112, 0.008), 0.0)
		k.pop()

	# Abgesetztes Instrumentenbrett links, mit einer Ersatzplatte.
	k.mat(PETROL, 0.62, 0.53)
	k.box(Vector3(0.255, 0.309, 0.119), 0.017,
		Vector3(-0.445, 0.087, -0.603))
	k.mat(CREME, 0.38, 0.58)
	k.box(Vector3(0.226, 0.275, 0.033), 0.006,
		Vector3(-0.445, 0.087, -0.670))
	_manometer(k, Vector3(-0.445, 0.128, -0.697), 0.086)
	k.mat(ROST, 0.56, 0.67)
	k.box(Vector3(0.106, 0.045, 0.022), 0.003,
		Vector3(-0.470, -0.011, -0.691))

	k.mat(PETROL, 0.64, 0.53)
	k.box(Vector3(0.385, 0.101, 0.079), 0.008,
		Vector3(0, -0.538, -0.589))
	_schild(k, Vector3(0, -0.538, -0.635), 0.037)


# ---------------------------------------------------------------------------
# SG-ZELLE   0.32 x 0.32 x 0.90
# ---------------------------------------------------------------------------

## Der keramische Einsatz traegt beide Endkappen, die Wicklung und das
## Schauglas. Der geschlossene Griff steckt mit beiden Enden im Stirndeckel.
static func _zelle(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(90, 0, 0))

	k.mat(PETROL, 0.57, 0.50)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.324),
		Vector2(0.124, -0.324),
		Vector2(0.137, -0.305),
		Vector2(0.137, -0.172),
		Vector2(0.122, -0.148),
		Vector2(0.122, 0.270),
		Vector2(0.136, 0.291),
		Vector2(0.136, 0.351),
		Vector2(0, 0.351),
	]), 12, 25.0)

	k.mat(STAHL, 0.84, 0.38)
	k.push(Vector3(0, -0.322, 0))
	k.cyl(0.160, 0.072, 16, 0.009)
	k.pop()
	k.mat(CREME, 0.40, 0.53)
	k.push(Vector3(0, -0.361, 0))
	k.cyl(0.137, 0.026, 12, 0.003)
	k.pop()

	k.mat(KUPFER, 0.83, 0.40)
	k.lathe(PackedVector2Array([
		Vector2(0.137, -0.145),
		Vector2(0.148, -0.132),
		Vector2(0.148, -0.102),
		Vector2(0.141, -0.095),
		Vector2(0.148, -0.088),
		Vector2(0.148, -0.058),
		Vector2(0.141, -0.051),
		Vector2(0.148, -0.044),
		Vector2(0.148, -0.014),
		Vector2(0.137, -0.004),
		Vector2(0.116, -0.004),
		Vector2(0.116, -0.145),
		Vector2(0.137, -0.145),
	]), 12, 24.0)

	k.mat(SCHWARZ, 0.10, 0.77)
	_huelse(k, Vector3(0, -0.113, 0), Vector3.UP,
		0.153, 0.139, 0.026, 12)

	# Blende und eingelassener Sichtstreifen.
	k.mat(GLAS, 0.24, 0.22)
	_huelse(k, Vector3(0, 0.105, 0), Vector3.UP,
		0.133, 0.115, 0.181, 12)
	k.mat(LICHT, 0.15, 0.34, 0.23)
	_huelse(k, Vector3(0, 0.111, 0), Vector3.UP,
		0.137, 0.127, 0.014, 12)
	k.mat(EISEN, 0.73, 0.43)
	_huelse(k, Vector3(0, 0.207, 0), Vector3.UP,
		0.143, 0.115, 0.043, 12)

	k.mat(STAHL, 0.84, 0.39)
	k.push(Vector3(0, 0.351, 0))
	k.cyl(0.157, 0.069, 12, 0.006)
	k.pop()
	k.mat(GRAPHIT, 0.55, 0.57)
	k.push(Vector3(0, 0.407, 0))
	k.cyl(0.115, 0.086, 12, 0.005)
	k.pop()
	k.mat(MESSING, 0.88, 0.32)
	_huelse(k, Vector3(0, 0.414, 0), Vector3.UP,
		0.132, 0.105, 0.047, 12)
	k.pop()

	k.mat(GUMMI, 0.10, 0.72)
	k.tube(PackedVector3Array([
		Vector3(-0.099, 0, -0.359),
		Vector3(-0.099, 0, -0.408),
		Vector3(-0.078, 0, -0.430),
		Vector3(0.078, 0, -0.430),
		Vector3(0.099, 0, -0.408),
		Vector3(0.099, 0, -0.359),
	]), 0.020, 8)


# ---------------------------------------------------------------------------
# SG-SPULE   1.10 x 1.10 x 0.70
# ---------------------------------------------------------------------------

## Die ebene Montageplatte nimmt den Isolator und die Rippen des Korbes
## auf. Die gewoelbte Wicklung ist ein offener Ring mit profilierter Haut.
static func _spule(k: MeshKit) -> void:
	k.mat(PETROL, 0.65, 0.55)
	k.push(Vector3(0, 0, 0.301))
	k.extrude(PackedVector2Array([
		Vector2(-0.550, -0.409),
		Vector2(-0.409, -0.550),
		Vector2(0.408, -0.550),
		Vector2(0.550, -0.408),
		Vector2(0.550, 0.408),
		Vector2(0.408, 0.550),
		Vector2(-0.389, 0.550),
		Vector2(-0.475, 0.488),
		Vector2(-0.550, 0.392),
	]), 0.098, 0.012)
	k.pop()

	k.mat(DUNKEL, 0.62, 0.56)
	_scheibe(k, Vector3(0, 0, 0.216), Vector3.FORWARD,
		0.496, 0.093, 24, 0.014)
	k.mat(EISEN, 0.81, 0.45)
	_huelse(k, Vector3(0, 0, 0.165), Vector3.FORWARD,
		0.480, 0.383, 0.069, 24)

	# Konkav zur Montageplatte, konvex zur Wetterseite.
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))
	k.mat(KUPFER, 0.81, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0.423, -0.183),
		Vector2(0.448, -0.126),
		Vector2(0.449, -0.074),
		Vector2(0.439, -0.064),
		Vector2(0.440, -0.053),
		Vector2(0.427, 0.002),
		Vector2(0.414, 0.007),
		Vector2(0.413, 0.020),
		Vector2(0.390, 0.068),
		Vector2(0.377, 0.070),
		Vector2(0.373, 0.083),
		Vector2(0.342, 0.116),
		Vector2(0.329, 0.115),
		Vector2(0.323, 0.129),
		Vector2(0.283, 0.146),
		Vector2(0.271, 0.140),
		Vector2(0.258, 0.149),
		Vector2(0.213, 0.145),
		Vector2(0.171, 0.119),
		Vector2(0.157, 0.087),
		Vector2(0.157, -0.178),
		Vector2(0.423, -0.183),
	]), 28, 27.0)

	k.mat(SCHWARZ, 0.09, 0.76)
	k.lathe(PackedVector2Array([
		Vector2(0.450, -0.090),
		Vector2(0.456, -0.083),
		Vector2(0.451, -0.038),
		Vector2(0.426, -0.034),
		Vector2(0.431, -0.090),
		Vector2(0.450, -0.090),
	]), 28, 24.0)
	k.lathe(PackedVector2Array([
		Vector2(0.362, 0.094),
		Vector2(0.371, 0.104),
		Vector2(0.334, 0.139),
		Vector2(0.316, 0.126),
		Vector2(0.352, 0.089),
		Vector2(0.362, 0.094),
	]), 28, 25.0)
	k.pop()

	# Zentraler keramischer Durchfuehrungskoerper.
	k.mat(CREME, 0.17, 0.46)
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(0, -0.207),
		Vector2(0.142, -0.207),
		Vector2(0.169, -0.155),
		Vector2(0.164, 0.101),
		Vector2(0.153, 0.154),
		Vector2(0.122, 0.170),
		Vector2(0.121, 0.200),
		Vector2(0.145, 0.210),
		Vector2(0.145, 0.232),
		Vector2(0.106, 0.244),
		Vector2(0.106, 0.268),
		Vector2(0.128, 0.278),
		Vector2(0.126, 0.296),
		Vector2(0.084, 0.306),
		Vector2(0.081, 0.333),
		Vector2(0, 0.333),
	]), 20, 24.0)
	k.pop()
	k.mat(GRAPHIT, 0.70, 0.47)
	_scheibe(k, Vector3(0, 0, -0.332), Vector3.FORWARD,
		0.087, 0.036, 16, 0.006)

	# Der Korb wird am Aussenrand und am Fuss des Isolators gefasst.
	k.mat(STAHL, 0.80, 0.43)
	_ring(k, Vector3(0, 0, 0.105), Vector3.FORWARD,
		0.478, 0.022, 28, 6)
	_ring(k, Vector3(0, 0, -0.099), Vector3.FORWARD,
		0.407, 0.017, 28, 6)
	_ring(k, Vector3(0, 0, -0.187), Vector3.FORWARD,
		0.174, 0.023, 24, 6)

	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 0, float(i) * 30.0))
		k.mat(EISEN if i != 4 else ROST, 0.76, 0.49)
		var delle := 0.031 if i == 4 else 0.0
		k.tube(PackedVector3Array([
			Vector3(0, 0.478, 0.213),
			Vector3(0, 0.481, 0.105),
			Vector3(0, 0.465, -0.018),
			Vector3(delle, 0.409 - delle, -0.099 + delle),
			Vector3(delle * 0.5, 0.305, -0.161 + delle),
			Vector3(0, 0.171, -0.187),
			Vector3(0, 0.142, -0.179),
		]), 0.014, 7)
		k.pop()

	# Vier Schluesselflaechen auf der Montageplatte.
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var p := Vector3(sx * 0.417, sy * 0.417, 0.249)
			k.mat(EISEN, 0.76, 0.46)
			_scheibe(k, p, Vector3.FORWARD, 0.051, 0.034, 10, 0.004)
			_bolzen(k, p + Vector3(0, 0, -0.017), Vector3.FORWARD, 0.023)

	# Seitlich abgeknickter, wirklich offener Kabelstutzen.
	k.mat(PETROL, 0.64, 0.53)
	k.box(Vector3(0.151, 0.176, 0.195), 0.016,
		Vector3(0.455, -0.121, 0.166))
	k.mat(GRAPHIT, 0.69, 0.50)
	_huelse(k, Vector3(0.510, -0.121, 0.111),
		Vector3.RIGHT, 0.072, 0.039, 0.080, 12)
	k.mat(MESSING, 0.75, 0.45)
	_huelse(k, Vector3(0.533, -0.121, 0.111),
		Vector3.RIGHT, 0.079, 0.041, 0.026, 12)

	# Eingedrueckter Reparaturflicken auf dem oberen Plattenrand.
	k.push(Vector3(-0.155, 0.501, 0.244), Vector3(0, 0, 4))
	k.mat(EMAIL, 0.42, 0.59)
	k.extrude(PackedVector2Array([
		Vector2(-0.111, -0.033), Vector2(0.105, -0.033),
		Vector2(0.112, 0.015), Vector2(0.075, 0.032),
		Vector2(-0.098, 0.031),
	]), 0.024, 0.003)
	k.pop()
	k.mat(GRAPHIT, 0.63, 0.60)
	for p: Vector2 in [Vector2(-0.215, 0.502), Vector2(-0.174, 0.490)]:
		_scheibe(k, Vector3(p.x, p.y, 0.231), Vector3.FORWARD,
			0.012, 0.014, 7, 0.0)

	_schild(k, Vector3(0, -0.504, 0.245), 0.030)


# ---------------------------------------------------------------------------
# SG-KURS   0.90 x 1.20 x 0.55
# ---------------------------------------------------------------------------

## Der geschlossene Keil traegt die geneigte Instrumententafel.
## Die Schirmfassung und die Leserbacken sind einzeln ausschneidbar.
static func _kurs(k: MeshKit) -> void:
	# Extrusionsachse X. Lokales X des Umrisses entspricht -Z.
	k.mat(PETROL, 0.61, 0.54)
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.275, -0.600),
		Vector2(0.170, -0.600),
		Vector2(0.202, -0.558),
		Vector2(0.202, -0.376),
		Vector2(-0.018, 0.504),
		Vector2(-0.051, 0.530),
		Vector2(-0.275, 0.530),
	]), 0.900, 0.018)
	k.pop()

	# Seitenrippen folgen der Neigung der Bedienflaeche.
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.68, 0.56)
		_holm(k, Vector3(s * 0.413, -0.396, -0.195),
			Vector3(s * 0.413, 0.501, 0.029), 0.058, 0.060, 0.008)
		k.mat(STAHL, 0.78, 0.45)
		k.box(Vector3(0.080, 0.102, 0.208), 0.009,
			Vector3(s * 0.388, -0.517, -0.125))

	# geneigte Ebene z = -0.108 + 0.25*y
	k.push(Vector3(0, 0.042, -0.0975), Vector3(14.036243, 0, 0))
	k.mat(CREME, 0.38, 0.56)
	k.box(Vector3(0.762, 0.883, 0.040), 0.012,
		Vector3(0, 0, -0.012))

	# Versenkter kreisrunder Kartenschirm.
	k.push(Vector3(-0.091, 0.126, -0.034))
	k.mat(DUNKEL, 0.63, 0.49)
	_scheibe(k, Vector3(0, 0, -0.017), Vector3.FORWARD,
		0.247, 0.064, 28, 0.010)
	k.mat(GLAS, 0.21, 0.23)
	_scheibe(k, Vector3(0, 0, -0.052), Vector3.FORWARD,
		0.215, 0.025, 28, 0.003)
	k.mat(STAHL, 0.77, 0.42)
	_huelse(k, Vector3(0, 0, -0.055), Vector3.FORWARD,
		0.239, 0.207, 0.039, 28)

	k.mat(LICHT, 0.12, 0.36, 0.18)
	for r: float in [0.052, 0.105, 0.158]:
		_ring(k, Vector3(0, 0, -0.064), Vector3.FORWARD,
			r, 0.0035, 24, 5)
	k.mat(LACK, 0.25, 0.42)
	for a: float in [0.0, 90.0]:
		k.push(Vector3.ZERO, Vector3(0, 0, a))
		k.box(Vector3(0.375, 0.004, 0.010), 0.0,
			Vector3(0, 0, -0.062))
		k.pop()
	k.mat(LICHT, 0.13, 0.31, 0.24)
	_scheibe(k, Vector3(-0.072, 0.076, -0.065),
		Vector3.FORWARD, 0.009, 0.012, 8, 0.0)
	k.pop()

	# Zwei grosse, gezahnte Abstimmknopfe mit unterschiedlicher Stellung.
	for j: int in 2:
		var y := 0.258 - float(j) * 0.205
		k.push(Vector3(0.257, y, -0.034))
		k.mat(EISEN, 0.72, 0.46)
		_scheibe(k, Vector3(0, 0, -0.010), Vector3.FORWARD,
			0.086, 0.036, 16, 0.003)
		k.mat(SCHWARZ, 0.16, 0.70)
		k.push(Vector3(0, 0, -0.046))
		k.extrude(MeshKit.gear_outline(0.069, 0.061, 12), 0.058, 0.002)
		k.pop()
		k.mat(EMAIL, 0.38, 0.55)
		_scheibe(k, Vector3(0, 0, -0.077), Vector3.FORWARD,
			0.049, 0.020, 12, 0.003)
		k.push(Vector3.ZERO, Vector3(0, 0, 31.0 - float(j) * 103.0))
		k.mat(GRAPHIT, 0.52, 0.54)
		k.box(Vector3(0.009, 0.036, 0.012), 0.001,
			Vector3(0, 0.025, -0.086))
		k.pop()
		k.pop()

	# Lochstreifenleser mit zwei Druckrollen und sichtbaren Transportloechern.
	k.push(Vector3(0.104, -0.164, -0.034))
	k.mat(PETROL, 0.67, 0.50)
	k.box(Vector3(0.475, 0.121, 0.060), 0.009,
		Vector3(0, 0, -0.017))
	k.mat(SCHWARZ, 0.13, 0.76)
	k.box(Vector3(0.408, 0.062, 0.030), 0.004,
		Vector3(0, 0, -0.048))
	k.mat(EMAIL, 0.08, 0.75)
	k.box(Vector3(0.349, 0.046, 0.020), 0.002,
		Vector3(0, 0, -0.065))
	k.mat(GRAPHIT, 0.40, 0.61)
	for i: int in 13:
		var x := -0.144 + float(i) * 0.024
		k.box(Vector3(0.009, 0.009, 0.009), 0.0,
			Vector3(x, 0.010, -0.075))
		if i % 3 != 1:
			k.box(Vector3(0.010, 0.010, 0.010), 0.0,
				Vector3(x, -0.009, -0.074))
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.78, 0.40)
		_scheibe(k, Vector3(s * 0.177, 0, -0.066),
			Vector3.UP, 0.024, 0.082, 10, 0.003)
	k.pop()

	# Neun einzeln gelagerte Zielschalter.
	k.mat(GRAPHIT, 0.67, 0.52)
	k.box(Vector3(0.698, 0.123, 0.037), 0.006,
		Vector3(0, -0.320, -0.043))
	for i: int in 9:
		var x := (float(i) - 4.0) * 0.074
		k.mat(STAHL, 0.81, 0.43)
		_scheibe(k, Vector3(x, -0.320, -0.066), Vector3.FORWARD,
			0.026, 0.024, 8, 0.0)
		var dy := 0.024 if i == 1 or i == 5 or i == 8 else -0.023
		k.mat(ALU, 0.78, 0.41)
		_stab(k, Vector3(x, -0.320, -0.069),
			Vector3(x, -0.320 + dy, -0.103), 0.009, 7)
		k.mat(ROT if i == 8 else CREME, 0.24, 0.57)
		k.box(Vector3(0.031, 0.025, 0.023), 0.004,
			Vector3(x, -0.320 + dy, -0.105))

	for x: float in [-0.349, 0.349]:
		for y: float in [-0.404, 0.404]:
			_bolzen(k, Vector3(x, y, -0.032), Vector3.FORWARD, 0.011)
	k.pop()

	# Unterer Wartungssockel mit sichtbarem Entstoerwickel.
	k.mat(GRAPHIT, 0.69, 0.51)
	k.box(Vector3(0.675, 0.129, 0.051), 0.007,
		Vector3(0, -0.500, -0.216))
	k.mat(PETROL, 0.60, 0.53)
	k.box(Vector3(0.340, 0.102, 0.042), 0.006,
		Vector3(-0.151, -0.500, -0.238))
	_schild(k, Vector3(-0.151, -0.500, -0.2595), 0.033)

	k.push(Vector3(0.185, -0.500, -0.231), Vector3(0, 0, 90))
	_wicklung(k, 0.037, 0.198, 4, 8, 0.023)
	k.pop()

	k.mat(EISEN, 0.76, 0.47)
	k.box(Vector3(0.179, 0.048, 0.151), 0.006,
		Vector3(0, 0.521, 0.073))
	_buchse(k, Vector3(0, 0.600, 0.050))


# ---------------------------------------------------------------------------
# SG-PULT   0.60 x 1.10 x 0.60
# ---------------------------------------------------------------------------

## Der Sockel endet unter dem Schwenkraum. Zwei getrennte Lagerwangen
## tragen die Achsaufnahmen. Zwischen x = -0.06 und +0.06 bleibt die
## ganze obere Bahn von z = -0.24 bis +0.24 offen.
static func _pult(k: MeshKit) -> void:
	k.mat(GRAPHIT, 0.70, 0.54)
	k.box(Vector3(0.600, 0.078, 0.600), 0.013,
		Vector3(0, -0.511, 0))

	k.mat(PETROL, 0.62, 0.55)
	k.push(Vector3(0, -0.145, 0))
	k.extrude(PackedVector2Array([
		Vector2(-0.257, -0.357),
		Vector2(0.257, -0.357),
		Vector2(0.229, -0.270),
		Vector2(0.219, 0.196),
		Vector2(0.272, 0.275),
		Vector2(0.272, 0.334),
		Vector2(-0.272, 0.334),
		Vector2(-0.272, 0.275),
		Vector2(-0.219, 0.196),
		Vector2(-0.229, -0.270),
	]), 0.477, 0.014)
	k.pop()

	# Breiter Fuss mit vier zugänglichen Befestigungen.
	for x: float in [-0.259, 0.259]:
		for z: float in [-0.261, 0.261]:
			_bolzen(k, Vector3(x, -0.472, z), Vector3.UP, 0.018)

	# Untere Serviceklappe und die freiliegende Drossel.
	k.mat(DUNKEL, 0.63, 0.57)
	k.box(Vector3(0.365, 0.343, 0.046), 0.010,
		Vector3(0, -0.219, -0.249))
	k.mat(CREME, 0.40, 0.57)
	k.box(Vector3(0.331, 0.211, 0.031), 0.007,
		Vector3(0, -0.158, -0.279))
	_schild(k, Vector3(0, -0.124, -0.284), 0.034)

	k.mat(EISEN, 0.70, 0.50)
	for j: int in 3:
		k.box(Vector3(0.211, 0.016, 0.022), 0.002,
			Vector3(0, -0.184 - float(j) * 0.024, -0.289))

	k.push(Vector3(0, -0.328, -0.256), Vector3(0, 0, 90))
	_wicklung(k, 0.037, 0.237, 5, 10, 0.025)
	k.pop()

	# Lagerwangen, innere Verschleissleisten und hohle Achsbuchsen.
	for s: float in [-1.0, 1.0]:
		k.mat(PETROL, 0.64, 0.51)
		k.box(Vector3(0.220, 0.237, 0.552), 0.013,
			Vector3(s * 0.170, 0.2865, 0))
		k.mat(EISEN, 0.78, 0.44)
		k.box(Vector3(0.043, 0.048, 0.490), 0.005,
			Vector3(s * 0.0815, 0.414, 0))
		k.mat(STAHL, 0.79, 0.40)
		_huelse(k, Vector3(s * 0.273, 0.320, 0),
			Vector3.RIGHT, 0.081, 0.034, 0.054, 16)
		k.mat(GRAPHIT, 0.67, 0.50)
		_huelse(k, Vector3(s * 0.284, 0.320, 0),
			Vector3.RIGHT, 0.058, 0.026, 0.030, 12)

		# Aussenliegende Schutzbuegel, seitlich der Hebelbahn.
		k.mat(STAHL, 0.80, 0.43)
		k.tube(PackedVector3Array([
			Vector3(s * 0.123, 0.385, -0.210),
			Vector3(s * 0.123, 0.465, -0.210),
			Vector3(s * 0.123, 0.496, -0.179),
			Vector3(s * 0.123, 0.496, 0.149),
			Vector3(s * 0.123, 0.465, 0.180),
			Vector3(s * 0.123, 0.385, 0.180),
		]), 0.019, 8)

	# Stirn- und Hecksteg liegen ausserhalb der geforderten Schlitzlaenge.
	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.66, 0.53)
		k.box(Vector3(0.174, 0.154, 0.042), 0.005,
			Vector3(0, 0.256, s * 0.265))

	# Acht separate, geschlitzte Ladekontrolllampen.
	k.mat(CREME, 0.39, 0.54)
	k.box(Vector3(0.482, 0.109, 0.031), 0.006,
		Vector3(0, 0.234, -0.281))
	for i: int in 8:
		var x := (float(i) - 3.5) * 0.053
		k.mat(GRAPHIT, 0.62, 0.48)
		k.box(Vector3(0.042, 0.067, 0.022), 0.004,
			Vector3(x, 0.234, -0.289))
		k.mat(LICHT if i < 5 else GLAS, 0.15, 0.32,
			0.23 if i < 5 else 0.0)
		k.box(Vector3(0.016, 0.044, 0.012), 0.002,
			Vector3(x, 0.234, -0.294))

	# Schluesselschalter auf der linken Wange.
	k.mat(EMAIL, 0.38, 0.57)
	k.box(Vector3(0.133, 0.030, 0.174), 0.006,
		Vector3(-0.208, 0.410, -0.114))
	k.mat(EISEN, 0.80, 0.42)
	_scheibe(k, Vector3(-0.207, 0.432, -0.119), Vector3.UP,
		0.050, 0.035, 16, 0.004)
	k.mat(MESSING, 0.81, 0.39)
	_scheibe(k, Vector3(-0.207, 0.451, -0.119), Vector3.UP,
		0.036, 0.020, 12, 0.002)
	k.push(Vector3(-0.207, 0.460, -0.119), Vector3(0, 28, 0))
	k.mat(SCHWARZ, 0.17, 0.75)
	k.box(Vector3(0.011, 0.014, 0.044), 0.001)
	k.pop()

	# Die Buchse steht auf einem eigenen massiven Anschlusssockel.
	k.mat(LACK, 0.61, 0.54)
	k.box(Vector3(0.144, 0.089, 0.150), 0.008,
		Vector3(0.200, 0.435, 0.200))
	_buchse(k, Vector3(0.200, 0.550, 0.200))


# ---------------------------------------------------------------------------
# SG-HEBEL   0.10 x 0.62 x 0.10
# ---------------------------------------------------------------------------

## Die Drehachse verlaeuft durch den Ursprung entlang X.
## Der Stahlstiel greift unten in das Lagerauge und oben in den Griff.
static func _hebel(k: MeshKit) -> void:
	k.mat(EISEN, 0.82, 0.42)
	_huelse(k, Vector3.ZERO, Vector3.RIGHT, 0.050, 0.019, 0.100, 16)
	k.mat(MESSING, 0.82, 0.37)
	_huelse(k, Vector3.ZERO, Vector3.RIGHT, 0.024, 0.014, 0.098, 12)

	k.mat(STAHL, 0.83, 0.37)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.031),
		Vector2(0.029, 0.031),
		Vector2(0.033, 0.061),
		Vector2(0.026, 0.091),
		Vector2(0.021, 0.294),
		Vector2(0.027, 0.332),
		Vector2(0.027, 0.383),
		Vector2(0, 0.383),
	]), 12, 25.0)

	k.mat(PETROL, 0.56, 0.53)
	_huelse(k, Vector3(0, 0.128, 0), Vector3.UP,
		0.032, 0.021, 0.079, 12)

	k.mat(KUPFER, 0.82, 0.40)
	k.lathe(PackedVector2Array([
		Vector2(0.028, 0.173),
		Vector2(0.033, 0.180),
		Vector2(0.033, 0.194),
		Vector2(0.029, 0.199),
		Vector2(0.033, 0.204),
		Vector2(0.033, 0.218),
		Vector2(0.029, 0.223),
		Vector2(0.033, 0.228),
		Vector2(0.033, 0.243),
		Vector2(0.027, 0.250),
		Vector2(0.019, 0.250),
		Vector2(0.019, 0.173),
		Vector2(0.028, 0.173),
	]), 10, 24.0)

	k.mat(SCHWARZ, 0.09, 0.78)
	_huelse(k, Vector3(0, 0.211, 0), Vector3.UP,
		0.036, 0.028, 0.026, 10)
	k.mat(CREME, 0.35, 0.55)
	_huelse(k, Vector3(0, 0.335, 0), Vector3.UP,
		0.041, 0.023, 0.040, 12)

	k.mat(ROT, 0.22, 0.59)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.350),
		Vector2(0.041, 0.350),
		Vector2(0.050, 0.360),
		Vector2(0.050, 0.381),
		Vector2(0.043, 0.390),
		Vector2(0.041, 0.425),
		Vector2(0.044, 0.463),
		Vector2(0.042, 0.491),
		Vector2(0.049, 0.526),
		Vector2(0.050, 0.547),
		Vector2(0.042, 0.562),
		Vector2(0.029, 0.570),
		Vector2(0, 0.570),
	]), 16, 32.0)

	k.mat(DUNKELROT, 0.15, 0.70)
	_huelse(k, Vector3(0, 0.406, 0), Vector3.UP,
		0.046, 0.037, 0.022, 12)
	_huelse(k, Vector3(0, 0.502, 0), Vector3.UP,
		0.047, 0.038, 0.022, 12)


# ---------------------------------------------------------------------------
# SG-BOJE   1.60 x 3.20 x 1.60
# ---------------------------------------------------------------------------

## Die vier Mastgurte laufen durch beide Verteilerplatten. Diagonalstreben
## versteifen den offenen Mast, die radialen Arme tragen den Spulenkranz.
## Batteriekasten und Antennen sitzen am unteren Abschluss des Fachwerks.
static func _boje(k: MeshKit) -> void:
	# Offenes Fachwerk mit vier durchgehenden Eckgurten.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.mat(PETROL, 0.66, 0.53)
			k.box(Vector3(0.061, 2.317, 0.061), 0.006,
				Vector3(sx * 0.154, 0.0915, sz * 0.154))

	for y: float in [-0.985, -0.510, 0.0, 0.504, 1.004, 1.213]:
		k.mat(EISEN, 0.77, 0.49)
		k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
		k.frame(MeshKit.round_rect(0.411, 0.411, 0.045, 1),
			MeshKit.round_rect(0.253, 0.253, 0.023, 1), 0.048)
		k.pop()

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 90.0, 0))
		for j: int in 4:
			var y0 := -0.987 + float(j) * 0.500
			var s := 1.0 if (j + i) % 2 == 0 else -1.0
			k.mat(STAHL if j != 2 else LACK, 0.76, 0.49)
			_holm(k, Vector3(-s * 0.155, y0, -0.154),
				Vector3(s * 0.155, y0 + 0.500, -0.154),
				0.036, 0.034, 0.003)
		k.pop()

	# Massiver Verteiler mit offenem Innenring.
	k.mat(PETROL, 0.66, 0.53)
	_huelse(k, Vector3.ZERO, Vector3.UP, 0.296, 0.166, 0.244, 16)
	k.mat(STAHL, 0.78, 0.44)
	for s: float in [-1.0, 1.0]:
		_huelse(k, Vector3(0, s * 0.122, 0), Vector3.UP,
			0.308, 0.186, 0.041, 16)

	# Achsen der acht Trommeln stehen senkrecht. Durchmesser einschliesslich
	# der schwarzen Wickelbaender exakt 1.50 m.
	for i: int in 8:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 45.0, 0))
		k.mat(EISEN, 0.78, 0.48)
		k.box(Vector3(0.130, 0.109, 0.343), 0.008,
			Vector3(0, 0, -0.437))
		k.mat(PETROL, 0.66, 0.54)
		k.box(Vector3(0.185, 0.071, 0.184), 0.007,
			Vector3(0, -0.137, -0.595))
		_holm(k, Vector3(0, -0.098, -0.270),
			Vector3(0, -0.145, -0.593), 0.073, 0.061, 0.004)

		k.push(Vector3(0, 0, -0.600))
		_wicklung(k, 0.143, 0.284, 4, 10, 0.041)
		k.mat(EMAIL if i != 5 else ROST, 0.46, 0.55)
		_scheibe(k, Vector3(0, 0.151, 0), Vector3.UP,
			0.134, 0.034, 10, 0.003)
		k.mat(GRAPHIT, 0.72, 0.49)
		_scheibe(k, Vector3(0, 0.174, 0), Vector3.UP,
			0.066, 0.026, 8, 0.0)
		k.pop()

		# Isolierte Rueckleitung zum Mastverteiler.
		k.mat(GUMMI, 0.10, 0.75)
		k.tube(PackedVector3Array([
			Vector3(0, 0.177, -0.600),
			Vector3(0, 0.211, -0.600),
			Vector3(0, 0.236, -0.545),
			Vector3(0, 0.221, -0.420),
			Vector3(0, 0.166, -0.305),
			Vector3(0, 0.115, -0.264),
		]), 0.016, 6)
		k.pop()

	# Unterer Batteriekasten. Die beiden Packs sitzen in einem Stahljoch.
	k.mat(GRAPHIT, 0.73, 0.51)
	k.box(Vector3(0.616, 0.092, 0.555), 0.013,
		Vector3(0, -1.045, 0))
	k.mat(PETROL, 0.62, 0.55)
	k.box(Vector3(0.560, 0.372, 0.475), 0.023,
		Vector3(0, -1.246, 0))
	k.mat(EISEN, 0.78, 0.47)
	k.box(Vector3(0.596, 0.065, 0.520), 0.010,
		Vector3(0, -1.426, 0))

	for s: float in [-1.0, 1.0]:
		k.mat(CREME if s < 0.0 else EMAIL, 0.40, 0.59)
		k.box(Vector3(0.240, 0.292, 0.051), 0.009,
			Vector3(s * 0.132, -1.246, -0.252))
		k.mat(EISEN, 0.74, 0.50)
		k.box(Vector3(0.038, 0.344, 0.066), 0.005,
			Vector3(s * 0.207, -1.244, -0.265))
		for j: int in 3:
			k.mat(GRAPHIT, 0.65, 0.57)
			k.box(Vector3(0.113, 0.021, 0.022), 0.002,
				Vector3(s * 0.115, -1.265 - float(j) * 0.037, -0.282))

	_schild(k, Vector3(0, -1.162, -0.286), 0.033)

	# Vier Ausleger mit isolierten Antennenenden markieren die volle Breite.
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 90.0, 0))
		k.mat(STAHL, 0.79, 0.43)
		_stab(k, Vector3(0, -1.072, -0.207),
			Vector3(0, -1.316, -0.610), 0.025, 8)
		k.mat(PETROL, 0.65, 0.54)
		_scheibe(k, Vector3(0, -1.313, -0.604),
			Vector3.BACK, 0.053, 0.120, 10, 0.005)
		k.mat(CREME, 0.22, 0.51)
		_scheibe(k, Vector3(0, -1.313, -0.672),
			Vector3.BACK, 0.039, 0.071, 10, 0.003)
		k.mat(STAHL, 0.82, 0.40)
		_stab(k, Vector3(0, -1.313, -0.694),
			Vector3(0, -1.313, -0.800), 0.013, 8)
		k.pop()

	k.mat(EISEN, 0.75, 0.48)
	_scheibe(k, Vector3(0, -1.480, 0), Vector3.UP,
		0.147, 0.096, 12, 0.008)
	k.mat(GRAPHIT, 0.68, 0.53)
	_scheibe(k, Vector3(0, -1.553, 0), Vector3.UP,
		0.088, 0.094, 12, 0.006)

	# Rundumleuchte mit drei schmalen Lichtspalten und Schutzstreben.
	k.mat(PETROL, 0.65, 0.54)
	_scheibe(k, Vector3(0, 1.251, 0), Vector3.UP,
		0.244, 0.083, 16, 0.008)
	k.mat(CREME, 0.41, 0.56)
	_scheibe(k, Vector3(0, 1.311, 0), Vector3.UP,
		0.195, 0.067, 16, 0.007)
	k.mat(GLAS, 0.23, 0.28)
	_scheibe(k, Vector3(0, 1.422, 0), Vector3.UP,
		0.145, 0.190, 16, 0.012)

	for y: float in [1.357, 1.418, 1.479]:
		k.mat(LICHT, 0.13, 0.34, 0.29)
		_huelse(k, Vector3(0, y, 0), Vector3.UP,
			0.151, 0.136, 0.016, 16)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 90.0, 0))
		k.mat(STAHL, 0.80, 0.43)
		_stab(k, Vector3(0, 1.318, -0.171),
			Vector3(0, 1.526, -0.171), 0.014, 7)
		k.pop()

	k.mat(GRAPHIT, 0.72, 0.48)
	_scheibe(k, Vector3(0, 1.526, 0), Vector3.UP,
		0.194, 0.048, 16, 0.005)
	k.mat(PETROL, 0.63, 0.53)
	k.push(Vector3(0, 1.567, 0))
	k.cyl(0.178, 0.066, 16, 0.006, 0.091)
	k.pop()

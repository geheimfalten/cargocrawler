extends RefCounted

## Kleiner Bergungsfrachter K-47.
## +Y oben, Bug nach -Z. Der Arm hat seinen Ursprung im Drehlager.

const LACK := Color("c2ba9e")
const HELL := Color("ded6bd")
const OCKER := Color("dc862d")
const ORANGE := Color("b95324")
const STAHL := Color("697579")
const KANTE := Color("959e9b")
const EISEN := Color("39454a")
const BAND := Color("30383b")
const GUMMI := Color("1b2326")
const TIEF := Color("10181c")
const KUPFER := Color("a66c43")
const GLAS := Color("21424c")
const LICHT := Color("ffe4a0")
const CYAN := Color("76d9cb")


static func ids() -> PackedStringArray:
	return ["frachter", "frachter_arm", "frachter_ring"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"frachter":
			_frachter(k)
		"frachter_arm":
			_frachter_arm(k)
			# Der Montagepunkt bleibt beim Schwenken ortsfest.
			return k
		"frachter_ring":
			_frachter_ring(k)
	return k.recenter()


static func _stange(k: MeshKit, a: Vector3, b: Vector3, r: float, seiten: int = 10, fase: float = 0.006) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), seiten, fase)
	k.pop()


static func _holm(k: MeshKit, a: Vector3, b: Vector3, breite: float, tiefe: float, fase: float) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(breite, a.distance_to(b), tiefe), fase)
	k.pop()


static func _seite(k: MeshKit, x: float, kontur: PackedVector2Array, breite: float, fase: float) -> void:
	# Die Koordinaten der Seitenansicht sind (Z, Y).
	k.push(Vector3(x, 0, 0), Vector3(0, -90, 0))
	k.extrude(kontur, breite, fase)
	k.pop()


static func _aufschrift(k: MeshKit, pos: Vector3, s: float, wort: String, hoehe: float) -> void:
	k.push(pos, Vector3(0, 90.0 * s, 0))
	k.label(wort, hoehe)
	k.pop()


static func _frachter(k: MeshKit) -> void:
	_frachttrommel(k)
	_kanzel(k)
	_scheinwerfer(k)
	_dach(k)
	_fahrwerk(k)
	_maschinenraum(k)


static func _frachttrommel(k: MeshKit) -> void:
	# Leicht abgeflachter Druckkoerper mit eingezogenen Endboeden.
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.86, 1))
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.mat(LACK, 0.38, 0.61)
	k.lathe(PackedVector2Array([
		Vector2(0, -1.99),
		Vector2(0.94, -1.99),
		Vector2(1.14, -1.94),
		Vector2(1.29, -1.82),
		Vector2(1.365, -1.66),
		Vector2(1.38, -1.51),
		Vector2(1.38, 1.77),
		Vector2(1.355, 1.95),
		Vector2(1.25, 2.10),
		Vector2(1.05, 2.20),
		Vector2(0, 2.20)
	]), 32, 46.0)
	k.pop()

	# Vier abnehmbare Spannbaender, jeweils mit eigenem Schloss.
	for z: float in [-1.46, -0.39, 0.68, 1.75]:
		k.push(Vector3(0, 0, z))
		_spannband(k, false)
		k.pop()

	# Schmale, versenkt wirkende Boerdelfugen der Endboeden.
	for z: float in [-1.75, 2.00]:
		k.push_dir(Vector3(0, 0, z), Vector3.BACK)
		k.mat(STAHL, 0.66, 0.49)
		k.torus(1.324, 0.026, 32, 5)
		k.pop()
	k.pop()

	# Seitliche Laengstraeger und wechselbare Beschriftungsfelder.
	for s: float in [-1.0, 1.0]:
		k.mat(EISEN, 0.66, 0.54)
		_holm(k, Vector3(s * 1.125, -0.735, -1.78), Vector3(s * 1.125, -0.735, 2.08), 0.14, 0.13, 0.018)

		for z: float in [-0.925, 0.145, 1.215]:
			k.mat(STAHL, 0.46, 0.57)
			k.box(Vector3(0.056, 0.35, 0.79), 0.022, Vector3(s * 1.372, 0.015, z))
			k.mat(LACK, 0.30, 0.62)
			k.box(Vector3(0.026, 0.297, 0.737), 0.009, Vector3(s * 1.403, 0.015, z))

		k.mat(OCKER, 0.32, 0.57)
		k.box(Vector3(0.025, 0.29, 0.728), 0.008, Vector3(s * 1.421, 0.015, 0.145))
		k.mat(GUMMI, 0.12, 0.70)
		_aufschrift(k, Vector3(s * 1.439, 0.025, 0.145), s, "K-47", 0.164)

		# Zwei eingelassene Griffmulden neben dem Lastschild.
		for z: float in [-0.925, 1.215]:
			k.mat(BAND, 0.55, 0.54)
			k.box(Vector3(0.025, 0.114, 0.332), 0.012, Vector3(s * 1.421, 0.02, z))
			k.mat(KANTE, 0.76, 0.38)
			k.tube(PackedVector3Array([
				Vector3(s * 1.429, 0.018, z - 0.118),
				Vector3(s * 1.466, 0.018, z - 0.095),
				Vector3(s * 1.466, 0.018, z + 0.095),
				Vector3(s * 1.429, 0.018, z + 0.118)
			]), 0.014, 6, false)


static func _frachter_ring(k: MeshKit) -> void:
	_spannband(k, true)


static func _spannband(k: MeshKit, einzeln: bool) -> void:
	var n: int = 40 if einzeln else 32
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.mat(BAND, 0.74, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(1.354, -0.099),
		Vector2(1.457, -0.099),
		Vector2(1.482, -0.079),
		Vector2(1.482, 0.079),
		Vector2(1.457, 0.099),
		Vector2(1.354, 0.099),
		Vector2(1.354, -0.099)
	]), n, 24.0)

	# Aufgewalzter Steg in der Mitte des Stahlbands.
	k.mat(EISEN, 0.76, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(1.475, -0.039),
		Vector2(1.500, -0.028),
		Vector2(1.500, 0.028),
		Vector2(1.475, 0.039),
		Vector2(1.475, -0.039)
	]), n, 22.0)

	if einzeln:
		k.mat(GUMMI, 0.04, 0.87)
		k.lathe(PackedVector2Array([
			Vector2(1.362, 0.077),
			Vector2(1.331, 0.077),
			Vector2(1.323, 0.062),
			Vector2(1.323, -0.062),
			Vector2(1.331, -0.077),
			Vector2(1.362, -0.077)
		]), n, 25.0)
	k.pop()

	# Tangentiale Zugschloesser auf den beiden oberen Schultern.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, 0, -s * 54.0))
		k.mat(STAHL, 0.68, 0.46)
		k.box(Vector3(0.31, 0.094, 0.237), 0.018, Vector3(0, 1.505, 0))
		k.mat(ORANGE, 0.35, 0.58)
		k.box(Vector3(0.158, 0.056, 0.19), 0.012, Vector3(0, 1.566, 0))
		k.mat(KANTE, 0.84, 0.34)
		_stange(k, Vector3(-0.174, 1.551, 0), Vector3(0.174, 1.551, 0), 0.029, 8, 0.0)

		if einzeln:
			for u: float in [-1.0, 1.0]:
				k.mat(EISEN, 0.80, 0.37)
				k.box(Vector3(0.051, 0.087, 0.103), 0.009, Vector3(u * 0.117, 1.56, 0))
				k.mat(KANTE, 0.83, 0.34)
				k.bolt(Vector3(u * 0.117, 1.603, 0), Vector3.UP, 0.021)
			k.mat(HELL, 0.22, 0.53)
			k.push(Vector3(0, 1.598, 0), Vector3(-90, 0, 0))
			k.label("47", 0.056)
			k.pop()
		k.pop()


static func _kanzel(k: MeshKit) -> void:
	# Die lange Stirnscheibe liegt auf der Ebene y = z + 3.62.
	var rumpf := PackedVector2Array([
		Vector2(-3.72, -0.10),
		Vector2(-3.72, -0.54),
		Vector2(-3.51, -0.76),
		Vector2(-2.87, -0.90),
		Vector2(-2.61, -0.90),
		Vector2(-2.36, -0.69),
		Vector2(-1.60, -0.69),
		Vector2(-1.50, 0.72),
		Vector2(-1.78, 1.045),
		Vector2(-2.19, 1.13),
		Vector2(-2.52, 1.10)
	])
	k.mat(LACK, 0.32, 0.59)
	_seite(k, 0.0, rumpf, 2.22, 0.083)

	# Dunkler Kiel unter dem vorgeschobenen Pilotenplatz.
	k.mat(EISEN, 0.66, 0.54)
	_seite(k, 0.0, PackedVector2Array([
		Vector2(-3.56, -0.68),
		Vector2(-3.28, -0.87),
		Vector2(-2.76, -1.015),
		Vector2(-2.58, -0.99),
		Vector2(-2.32, -0.755),
		Vector2(-2.27, -0.65)
	]), 1.76, 0.041)

	# Einteiliges Frontfenster mit Dichtung, Druckrahmen und Sonnenblende.
	k.push(Vector3(0, 0.50, -3.12), Vector3(45, 0, 0))
	k.mat(GUMMI, 0.11, 0.80)
	k.push(Vector3(0, 0, -0.018))
	k.extrude(MeshKit.round_rect(1.97, 1.345, 0.16, 3), 0.071, 0.014)
	k.pop()

	k.mat(GLAS, 0.48, 0.16)
	k.push(Vector3(0, 0, -0.056))
	k.extrude(MeshKit.round_rect(1.793, 1.172, 0.112, 3), 0.033, 0.009)
	k.pop()

	k.mat(STAHL, 0.68, 0.41)
	k.push(Vector3(0, 0, -0.070))
	k.frame(
		MeshKit.round_rect(1.946, 1.316, 0.148, 3),
		MeshKit.round_rect(1.806, 1.183, 0.115, 3),
		0.054
	)
	k.pop()
	k.mat(OCKER, 0.39, 0.54)
	k.box(Vector3(2.058, 0.101, 0.187), 0.022, Vector3(0, 0.702, -0.074))

	for x: float in [-0.91, 0.91]:
		k.mat(KANTE, 0.79, 0.36)
		k.bolt(Vector3(x, -0.480, -0.096), Vector3.FORWARD, 0.022)
		k.bolt(Vector3(x, 0.480, -0.096), Vector3.FORWARD, 0.022)

	# Einzelner Scheibenwischer mit kurzem Kniegelenk.
	k.mat(BAND, 0.58, 0.40)
	_stange(k, Vector3(0.70, -0.624, -0.099), Vector3(0.70, -0.624, -0.154), 0.042, 10, 0.004)
	_stange(k, Vector3(0.70, -0.624, -0.145), Vector3(0.096, -0.205, -0.126), 0.015, 6, 0.0)
	_holm(k, Vector3(-0.346, -0.311, -0.108), Vector3(0.506, -0.116, -0.108), 0.031, 0.026, 0.004)
	k.pop()

	# Seitliche trapezfoermige Sichtfelder aus der Skizze.
	var aussen := PackedVector2Array([
		Vector2(-3.143, 0.054),
		Vector2(-2.450, 0.946),
		Vector2(-2.287, 0.979),
		Vector2(-1.943, 0.871),
		Vector2(-1.895, 0.101),
		Vector2(-2.007, 0.043)
	])
	var innen := PackedVector2Array([
		Vector2(-2.971, 0.135),
		Vector2(-2.411, 0.866),
		Vector2(-2.289, 0.889),
		Vector2(-2.021, 0.805),
		Vector2(-1.984, 0.164),
		Vector2(-2.035, 0.132)
	])

	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.12, 0.79)
		_seite(k, s * 1.113, aussen, 0.044, 0.009)
		k.mat(GLAS, 0.48, 0.17)
		_seite(k, s * 1.143, innen, 0.027, 0.006)
		k.mat(STAHL, 0.67, 0.43)
		k.push(Vector3(s * 1.150, 0, 0), Vector3(0, -90, 0))
		k.frame(aussen, innen, 0.057)
		k.pop()

		# Abgesetzte Serviceklappe mit Griff und zwei Scharnieren.
		k.mat(EISEN, 0.61, 0.55)
		_seite(k, s * 1.116, PackedVector2Array([
			Vector2(-3.410, -0.180),
			Vector2(-3.342, -0.558),
			Vector2(-2.847, -0.693),
			Vector2(-2.047, -0.554),
			Vector2(-2.047, -0.133),
			Vector2(-3.304, -0.133)
		]), 0.044, 0.015)
		k.mat(OCKER, 0.32, 0.59)
		_seite(k, s * 1.142, PackedVector2Array([
			Vector2(-3.354, -0.211),
			Vector2(-3.291, -0.512),
			Vector2(-2.844, -0.640),
			Vector2(-2.100, -0.513),
			Vector2(-2.100, -0.182),
			Vector2(-3.280, -0.182)
		]), 0.032, 0.011)
		k.mat(GUMMI, 0.17, 0.66)
		_aufschrift(k, Vector3(s * 1.164, -0.365, -2.812), s, "HBS", 0.146)
		k.mat(STAHL, 0.74, 0.41)
		for z: float in [-3.165, -2.308]:
			k.box(Vector3(0.058, 0.067, 0.149), 0.009, Vector3(s * 1.166, -0.162, z))
		k.mat(KANTE, 0.81, 0.38)
		k.tube(PackedVector3Array([
			Vector3(s * 1.155, -0.320, -2.262),
			Vector3(s * 1.222, -0.320, -2.262),
			Vector3(s * 1.222, -0.464, -2.262),
			Vector3(s * 1.155, -0.464, -2.262)
		]), 0.017, 7, false)

	# Frontstossleiste mit seitlichen Positionsleuchten.
	k.mat(BAND, 0.55, 0.58)
	k.box(Vector3(2.01, 0.139, 0.128), 0.029, Vector3(0, -0.369, -3.720))
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.67, 0.48)
		k.box(Vector3(0.228, 0.138, 0.088), 0.018, Vector3(s * 0.848, -0.363, -3.789))
		var leuchtfarbe: Color = Color("e95136") if s < 0.0 else CYAN
		k.mat(leuchtfarbe, 0.13, 0.24, 0.73)
		k.box(Vector3(0.163, 0.077, 0.040), 0.015, Vector3(s * 0.848, -0.363, -3.842))


static func _scheinwerfer(k: MeshKit) -> void:
	# Kurzer, nach unten gekroepfter Lampenausleger.
	k.mat(EISEN, 0.76, 0.43)
	k.box(Vector3(0.367, 0.220, 0.178), 0.034, Vector3(0, -0.595, -3.638))
	k.mat(STAHL, 0.82, 0.39)
	k.tube(PackedVector3Array([
		Vector3(0, -0.576, -3.625),
		Vector3(0, -0.633, -3.804),
		Vector3(0, -0.773, -3.922),
		Vector3(0, -0.773, -4.044)
	]), 0.071, 12, false)

	k.push_dir(Vector3(0, -0.773, -4.025), Vector3.FORWARD)
	k.mat(EISEN, 0.74, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.088),
		Vector2(0.117, -0.088),
		Vector2(0.177, -0.029),
		Vector2(0.230, 0.101),
		Vector2(0.244, 0.172),
		Vector2(0.238, 0.201),
		Vector2(0.194, 0.201),
		Vector2(0.178, 0.156),
		Vector2(0, 0.156)
	]), 20, 38.0)
	k.mat(OCKER, 0.40, 0.52)
	k.push(Vector3(0, 0.177, 0))
	k.torus(0.232, 0.023, 20, 6)
	k.pop()
	k.mat(LICHT, 0.16, 0.17, 0.91)
	k.push(Vector3(0, 0.182, 0))
	k.ellipsoid(Vector3(0.193, 0.043, 0.193), 20, 6)
	k.pop()

	# Schutzbuegel bleiben vor der gewoelbten Streuscheibe.
	k.mat(STAHL, 0.77, 0.37)
	for x: float in [-0.084, 0.084]:
		k.tube(PackedVector3Array([
			Vector3(x, 0.184, -0.215),
			Vector3(x, 0.222, -0.155),
			Vector3(x, 0.237, 0),
			Vector3(x, 0.222, 0.155),
			Vector3(x, 0.184, 0.215)
		]), 0.009, 6, false)
	k.pop()


static func _dach(k: MeshKit) -> void:
	# Flacher Maschinenkasten mit ausgesparter Aufnahme fuer den Arm.
	k.mat(EISEN, 0.63, 0.54)
	k.box(Vector3(1.38, 0.228, 2.38), 0.055, Vector3(0, 1.180, 0.740))
	k.mat(LACK, 0.36, 0.60)
	_seite(k, 0.0, PackedVector2Array([
		Vector2(-0.476, 1.223),
		Vector2(-0.294, 1.412),
		Vector2(1.729, 1.412),
		Vector2(1.955, 1.307),
		Vector2(1.955, 1.206)
	]), 1.264, 0.030)

	k.mat(BAND, 0.67, 0.50)
	k.push(Vector3(0, 1.412, -0.015))
	k.cyl(0.412, 0.102, 24, 0.017)
	k.pop()
	k.mat(STAHL, 0.75, 0.40)
	k.push(Vector3(0, 1.474, -0.015))
	k.cyl(0.346, 0.092, 24, 0.012)
	k.pop()
	k.mat(TIEF, 0.45, 0.70)
	k.push(Vector3(0, 1.516, -0.015))
	k.cyl(0.246, 0.018, 20, 0.0)
	k.pop()

	for i: int in 6:
		var winkel: float = TAU * float(i) / 6.0
		k.mat(KANTE, 0.81, 0.39)
		k.bolt(Vector3(0.301 * cos(winkel), 1.518, -0.015 + 0.301 * sin(winkel)), Vector3.UP, 0.018)

	# Kuehlgitter hinter dem Drehsockel.
	k.mat(GUMMI, 0.14, 0.78)
	k.box(Vector3(0.968, 0.046, 0.928), 0.021, Vector3(0, 1.416, 1.087))
	for i: int in 8:
		var z: float = 0.714 + float(i) * 0.106
		k.mat(STAHL, 0.68, 0.49)
		k.push(Vector3(0, 1.453, z), Vector3(-18, 0, 0))
		k.box(Vector3(0.874, 0.031, 0.077), 0.006)
		k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.38, 0.58)
		k.box(Vector3(0.065, 0.083, 1.335), 0.014, Vector3(s * 0.636, 1.322, 0.848))


static func _fahrwerk(k: MeshKit) -> void:
	# Zwei lange Kufen mit hochgezogener Spitze und separater Verschleisssohle.
	var schiene := PackedVector2Array([
		Vector2(-2.473, -1.421),
		Vector2(-2.307, -1.421),
		Vector2(-2.087, -1.536),
		Vector2(2.233, -1.536),
		Vector2(2.439, -1.445),
		Vector2(2.518, -1.507),
		Vector2(2.298, -1.648),
		Vector2(-2.139, -1.648),
		Vector2(-2.397, -1.535)
	])
	k.mat(STAHL, 0.69, 0.50)
	for z: float in [-1.46, 1.75]:
		k.box(Vector3(1.700, 0.100, 0.180), 0.012, Vector3(0, -0.820, z))

	for s: float in [-1.0, 1.0]:
		var x: float = s * 1.535
		k.mat(EISEN, 0.77, 0.51)
		_seite(k, x, schiene, 0.330, 0.022)
		k.mat(GUMMI, 0.09, 0.84)
		k.box(Vector3(0.292, 0.061, 4.328), 0.016, Vector3(x, -1.649, 0.07))
		k.mat(OCKER, 0.31, 0.62)
		k.box(Vector3(0.338, 0.053, 0.389), 0.009, Vector3(x, -1.584, -1.738))

		for z: float in [-1.46, 1.75]:
			var oben := Vector3(s * 1.023, -0.786, z)
			var unten := Vector3(x, -1.522, z + 0.085)
			var mitte: Vector3 = oben.lerp(unten, 0.56)
			k.mat(STAHL, 0.69, 0.50)
			k.box(Vector3(0.353, 0.210, 0.320), 0.035, oben)
			k.mat(EISEN, 0.75, 0.47)
			_stange(k, oben, mitte, 0.111, 12, 0.012)
			k.mat(KANTE, 0.89, 0.26)
			_stange(k, mitte - (unten - oben) * 0.070, unten, 0.066, 10, 0.006)
			k.mat(OCKER, 0.43, 0.52)
			_stange(k, oben.lerp(unten, 0.444), oben.lerp(unten, 0.574), 0.119, 12, 0.008)
			k.mat(STAHL, 0.75, 0.46)
			k.box(Vector3(0.254, 0.151, 0.349), 0.025, unten)
			k.mat(BAND, 0.72, 0.54)
			_stange(k, Vector3(x - 0.156, -1.474, unten.z), Vector3(x + 0.156, -1.474, unten.z), 0.059, 10, 0.006)

			var versatz: float = 0.524 if z < 0.0 else -0.524
			k.mat(STAHL, 0.72, 0.50)
			_stange(k, Vector3(s * 1.106, -0.795, z + versatz), unten, 0.043, 8, 0.004)


static func _maschinenraum(k: MeshKit) -> void:
	# Uebergang vom runden Tank zum kantigen Antriebsrahmen.
	k.push_dir(Vector3(0, 0, 2.170), Vector3.BACK)
	k.mat(BAND, 0.65, 0.59)
	k.cyl(1.143, 0.321, 24, 0.043, 1.077)
	k.pop()
	k.mat(EISEN, 0.65, 0.58)
	k.box(Vector3(2.185, 2.084, 1.139), 0.135, Vector3(0, 0, 2.710))
	k.mat(STAHL, 0.62, 0.52)
	k.box(Vector3(2.293, 2.135, 0.181), 0.058, Vector3(0, 0, 2.266))
	k.mat(BAND, 0.74, 0.53)
	k.box(Vector3(2.235, 2.185, 0.186), 0.064, Vector3(0, 0, 3.214))

	for s: float in [-1.0, 1.0]:
		k.mat(LACK, 0.40, 0.62)
		_seite(k, s * 1.086, PackedVector2Array([
			Vector2(2.374, -0.826),
			Vector2(2.374, 0.867),
			Vector2(2.875, 0.867),
			Vector2(3.107, 0.650),
			Vector2(3.107, -0.580),
			Vector2(2.931, -0.826)
		]), 0.129, 0.030)

		k.mat(GUMMI, 0.20, 0.77)
		k.box(Vector3(0.045, 0.546, 0.475), 0.021, Vector3(s * 1.156, -0.419, 2.730))
		for j: int in 5:
			k.mat(STAHL, 0.67, 0.50)
			k.push(Vector3(s * 1.188, -0.624 + float(j) * 0.101, 2.730), Vector3(0, 0, s * 19.0))
			k.box(Vector3(0.057, 0.042, 0.403), 0.006)
			k.pop()

		# Zwei versetzte, gebogene Vor- und Ruecklaufleitungen.
		for j: int in 2:
			var y: float = 0.117 + float(j) * 0.242
			var x: float = s * (1.266 + float(j) * 0.074)
			var ende: float = 2.802 + float(j) * 0.198
			var rohr := PackedVector3Array([
				Vector3(s * 1.068, y, 2.151),
				Vector3(x, y, 2.183),
				Vector3(x, y, 2.391),
				Vector3(x, y, ende - 0.121),
				Vector3(x, y + 0.064, ende),
				Vector3(x, y + 0.251, ende),
				Vector3(s * 1.119, y + 0.305, ende)
			])
			var rohrfarbe: Color = KUPFER if j == 0 else STAHL
			k.mat(rohrfarbe, 0.78, 0.40)
			k.tube(MeshKit.smooth_points(rohr, 2), 0.052, 8, false)
			k.mat(BAND, 0.66, 0.52)
			_stange(k, Vector3(x, y, 2.444), Vector3(x, y, 2.541), 0.069, 10, 0.006)
			k.mat(KANTE, 0.80, 0.39)
			_stange(k, Vector3(s * 1.125, y + 0.305, ende), Vector3(s * 1.229, y + 0.305, ende), 0.079, 8, 0.006)

		# Hebeoese am hinteren Rahmen.
		k.mat(OCKER, 0.43, 0.55)
		k.push(Vector3(s * 0.812, 1.055, 2.968), Vector3(0, 0, 90))
		k.torus(0.105, 0.031, 14, 6)
		k.pop()

	k.mat(STAHL, 0.73, 0.47)
	k.box(Vector3(0.932, 0.137, 0.742), 0.031, Vector3(0, 1.047, 2.733))
	k.mat(ORANGE, 0.39, 0.56)
	k.box(Vector3(0.802, 0.066, 0.422), 0.016, Vector3(0, 1.132, 2.737))

	for y: float in [-0.532, 0.532]:
		_triebwerk(k, y)

	# Lateral versetzte Leitungsbruecken zwischen den Brennkammern.
	for s: float in [-1.0, 1.0]:
		k.mat(KUPFER, 0.76, 0.43)
		k.tube(PackedVector3Array([
			Vector3(s * 0.304, 0.544, 3.403),
			Vector3(s * 0.551, 0.544, 3.412),
			Vector3(s * 0.626, 0.433, 3.421),
			Vector3(s * 0.626, -0.433, 3.421),
			Vector3(s * 0.551, -0.544, 3.412),
			Vector3(s * 0.304, -0.544, 3.403)
		]), 0.041, 8, false)
		k.mat(STAHL, 0.70, 0.46)
		k.box(Vector3(0.183, 0.136, 0.236), 0.019, Vector3(s * 0.626, 0, 3.346))


static func _triebwerk(k: MeshKit, y: float) -> void:
	k.push_dir(Vector3(0, y, 3.286), Vector3.BACK)

	# Gerippter Brennkammerflansch.
	k.mat(STAHL, 0.78, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.064),
		Vector2(0.473, -0.064),
		Vector2(0.492, -0.035),
		Vector2(0.492, 0.068),
		Vector2(0.453, 0.104),
		Vector2(0.349, 0.126),
		Vector2(0.321, 0.234),
		Vector2(0.289, 0.251),
		Vector2(0, 0.251)
	]), 20, 32.0)
	k.mat(KUPFER, 0.82, 0.40)
	k.push(Vector3(0, 0.186, 0))
	k.torus(0.333, 0.032, 20, 6)
	k.pop()

	# Offene Glocke mit ausgezogenem Hals und umgelegter Muendung.
	k.mat(EISEN, 0.77, 0.49)
	k.lathe(PackedVector2Array([
		Vector2(0.270, 0.220),
		Vector2(0.302, 0.237),
		Vector2(0.302, 0.307),
		Vector2(0.265, 0.356),
		Vector2(0.252, 0.415),
		Vector2(0.271, 0.525),
		Vector2(0.335, 0.665),
		Vector2(0.421, 0.806),
		Vector2(0.482, 0.894),
		Vector2(0.493, 0.945),
		Vector2(0.480, 0.964),
		Vector2(0.441, 0.964),
		Vector2(0.425, 0.919),
		Vector2(0.366, 0.821),
		Vector2(0.280, 0.680),
		Vector2(0.218, 0.539),
		Vector2(0.203, 0.420),
		Vector2(0.217, 0.342),
		Vector2(0.242, 0.284),
		Vector2(0.270, 0.220)
	]), 24, 38.0)

	k.mat(KANTE, 0.83, 0.38)
	k.lathe(PackedVector2Array([
		Vector2(0.473, 0.879),
		Vector2(0.498, 0.892),
		Vector2(0.503, 0.936),
		Vector2(0.490, 0.951)
	]), 24, 25.0)

	k.mat(TIEF, 0.44, 0.76)
	k.push(Vector3(0, 0.296, 0))
	k.cyl(0.236, 0.033, 20, 0.003)
	k.pop()
	k.mat(Color("d47738"), 0.48, 0.43, 0.31)
	k.push(Vector3(0, 0.321, 0))
	k.torus(0.145, 0.017, 18, 5)
	k.pop()

	# Laengsrippen am Hals, mit Abstand zur aufgeweiteten Muendung.
	for i: int in 6:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 60.0, 0))
		k.mat(STAHL, 0.79, 0.41)
		_holm(k, Vector3(0.255, 0.397, 0), Vector3(0.338, 0.659, 0), 0.032, 0.031, 0.005)
		k.pop()
	k.pop()


static func _frachter_arm(k: MeshKit) -> void:
	# Drehteller sitzt mit seiner Unterseite im lokalen Ursprung.
	k.mat(BAND, 0.76, 0.46)
	k.push(Vector3(0, 0.041, 0))
	k.cyl(0.314, 0.082, 24, 0.012)
	k.pop()
	k.mat(OCKER, 0.39, 0.54)
	k.push(Vector3(0, 0.107, 0))
	k.cyl(0.274, 0.083, 24, 0.012, 0.240)
	k.pop()
	k.mat(STAHL, 0.76, 0.40)
	k.push(Vector3(0, 0.156, 0))
	k.cyl(0.218, 0.037, 20, 0.006)
	k.pop()

	var fuss := Vector3(0, 0.292, 0)
	var knie := Vector3(0, 1.061, -0.656)
	var hand := Vector3(0, 0.982, -2.107)

	for s: float in [-1.0, 1.0]:
		k.mat(EISEN, 0.70, 0.49)
		_seite(k, s * 0.144, PackedVector2Array([
			Vector2(-0.158, 0.142),
			Vector2(-0.124, 0.320),
			Vector2(-0.074, 0.405),
			Vector2(0.065, 0.405),
			Vector2(0.125, 0.321),
			Vector2(0.166, 0.142)
		]), 0.073, 0.012)

	# Geschweisster Unterarm mit ausgesparten Seitenwangen.
	k.mat(OCKER, 0.42, 0.53)
	_seite(k, 0.0, PackedVector2Array([
		Vector2(0.081, 0.341),
		Vector2(-0.501, 1.085),
		Vector2(-0.608, 1.164),
		Vector2(-0.735, 1.149),
		Vector2(-0.777, 1.033),
		Vector2(-0.700, 0.920),
		Vector2(-0.097, 0.218),
		Vector2(0.023, 0.209)
	]), 0.204, 0.020)

	for s: float in [-1.0, 1.0]:
		k.mat(ORANGE, 0.43, 0.58)
		_seite(k, s * 0.104, PackedVector2Array([
			Vector2(-0.120, 0.423),
			Vector2(-0.520, 0.942),
			Vector2(-0.608, 0.971),
			Vector2(-0.591, 0.886),
			Vector2(-0.190, 0.406)
		]), 0.018, 0.005)

	# Oberer Teleskoptraeger verjuengt sich zum Handgelenk.
	k.mat(OCKER, 0.38, 0.53)
	_seite(k, 0.0, PackedVector2Array([
		Vector2(-0.635, 1.172),
		Vector2(-0.970, 1.190),
		Vector2(-1.768, 1.113),
		Vector2(-1.811, 1.077),
		Vector2(-1.811, 0.927),
		Vector2(-1.728, 0.899),
		Vector2(-0.820, 0.921),
		Vector2(-0.635, 0.956)
	]), 0.235, 0.019)

	k.mat(EISEN, 0.72, 0.45)
	_holm(k, Vector3(0, 1.013, -1.722), hand, 0.164, 0.135, 0.015)
	k.mat(STAHL, 0.78, 0.38)
	k.box(Vector3(0.269, 0.235, 0.111), 0.015, Vector3(0, 1.007, -1.755))

	for s: float in [-1.0, 1.0]:
		k.mat(BAND, 0.53, 0.59)
		_seite(k, s * 0.119, PackedVector2Array([
			Vector2(-0.902, 1.129),
			Vector2(-1.608, 1.072),
			Vector2(-1.608, 0.961),
			Vector2(-0.902, 0.988)
		]), 0.014, 0.004)
		k.mat(HELL, 0.19, 0.59)
		_aufschrift(k, Vector3(s * 0.131, 1.039, -1.236), s, "HBS-7", 0.074)

	_armgelenk(k, fuss, 0.123, 0.413)
	_armgelenk(k, knie, 0.146, 0.370)
	_armgelenk(k, hand, 0.094, 0.281)

	# Hydraulikzylinder unter der Beuge, mit blanker Kolbenstange.
	var a := Vector3(0, 0.531, -0.281)
	var b := Vector3(0, 0.926, -1.277)
	var m: Vector3 = a.lerp(b, 0.567)
	k.mat(EISEN, 0.75, 0.44)
	_stange(k, a, m, 0.072, 14, 0.009)
	k.mat(STAHL, 0.76, 0.40)
	_stange(k, a.lerp(b, 0.493), a.lerp(b, 0.585), 0.085, 14, 0.007)
	k.mat(KANTE, 0.92, 0.24)
	_stange(k, m, b, 0.042, 12, 0.004)
	k.mat(BAND, 0.68, 0.47)
	_stange(k, a - Vector3(0.127, 0, 0), a + Vector3(0.127, 0, 0), 0.054, 10, 0.006)
	_stange(k, b - Vector3(0.131, 0, 0), b + Vector3(0.131, 0, 0), 0.051, 10, 0.006)

	# Schlauchschlaufen lassen beiden Gelenken Bewegungsreserve.
	for s: float in [-1.0, 1.0]:
		var x: float = s * 0.149
		var schlauch := PackedVector3Array([
			Vector3(s * 0.174, 0.157, 0.053),
			Vector3(s * 0.217, 0.414, 0.061),
			Vector3(x, 0.625, -0.139),
			Vector3(x, 1.018, -0.453),
			Vector3(x, 1.245, -0.641),
			Vector3(x, 1.247, -0.841),
			Vector3(x, 1.151, -1.078),
			Vector3(x, 1.098, -1.663),
			Vector3(s * 0.102, 1.067, -1.955),
			Vector3(s * 0.103, 1.020, -2.112)
		])
		k.mat(GUMMI, 0.08, 0.82)
		k.tube(MeshKit.smooth_points(schlauch, 3), 0.018, 7, false)
		k.mat(KUPFER, 0.75, 0.43)
		_stange(k, Vector3(x, 1.143, -1.128), Vector3(x, 1.136, -1.206), 0.027, 8, 0.003)

	_klaue(k, hand)


static func _armgelenk(k: MeshKit, pos: Vector3, r: float, breite: float) -> void:
	k.push_dir(pos, Vector3.RIGHT)
	k.mat(BAND, 0.73, 0.46)
	k.cyl(r, breite, 16, 0.012)
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.79, 0.40)
		k.push(Vector3(0, s * (breite * 0.5 + 0.009), 0))
		k.cyl(r * 0.79, 0.033, 16, 0.006)
		k.pop()
		k.mat(KANTE, 0.85, 0.35)
		k.push(Vector3(0, s * (breite * 0.5 + 0.029), 0))
		k.cyl(r * 0.40, 0.029, 6, 0.004)
		k.pop()
	k.pop()


static func _klaue(k: MeshKit, hand: Vector3) -> void:
	# Gegeneinander schliessende, nach vorn gerichtete Greifbacken.
	k.mat(EISEN, 0.74, 0.47)
	k.box(Vector3(0.227, 0.308, 0.176), 0.028, hand + Vector3(0, 0, -0.095))

	for s: float in [-1.0, 1.0]:
		var achse := hand + Vector3(0, s * 0.096, -0.139)
		k.mat(STAHL, 0.78, 0.39)
		_stange(k, achse - Vector3(0.149, 0, 0), achse + Vector3(0.149, 0, 0), 0.047, 12, 0.005)

		k.push(achse, Vector3.ZERO, Vector3(1, s, 1))
		k.mat(OCKER, 0.43, 0.54)
		_seite(k, 0.0, PackedVector2Array([
			Vector2(0.033, -0.045),
			Vector2(0.061, 0.031),
			Vector2(-0.006, 0.105),
			Vector2(-0.226, 0.173),
			Vector2(-0.354, 0.141),
			Vector2(-0.385, 0.068),
			Vector2(-0.328, 0.047),
			Vector2(-0.266, 0.080),
			Vector2(-0.106, 0.037),
			Vector2(-0.045, -0.025)
		]), 0.146, 0.012)
		k.mat(BAND, 0.72, 0.54)
		_seite(k, 0.0, PackedVector2Array([
			Vector2(-0.381, 0.085),
			Vector2(-0.405, 0.055),
			Vector2(-0.379, -0.019),
			Vector2(-0.342, -0.021),
			Vector2(-0.304, 0.061),
			Vector2(-0.336, 0.093)
		]), 0.163, 0.007)
		k.mat(KANTE, 0.81, 0.40)
		for j: int in 3:
			k.box(Vector3(0.169, 0.023, 0.019), 0.003, Vector3(0, 0.004 + float(j) * 0.027, -0.360 + float(j) * 0.011))
		k.pop()

extends RefCounted

## Behälter, Werkzeuge, Rohstoffe und Verbrauchsgüter.
## Lokale Konstruktionsmaße in Millimetern, Ausgabe in Metern.

const STAHL := Color("9aa0a3")
const STAHL_HELL := Color("c2c8c9")
const STAHL_DUNKEL := Color("4a5054")
const GUMMI := Color("262c30")
const SCHWARZ := Color("161b1e")
const ELFENBEIN := Color("e2dfd3")
const MESSING := Color("b89149")
const KUPFER := Color("c27a4a")
const HBS_ROT := Color("b0453a")
const ORANGE := Color("d0632f")
const CYAN := Color("7fd3d0")


static func ids() -> PackedStringArray:
	return [
		"j_energiezelle_leer",
		"j_munitionskiste",
		"j_medkithuelle",
		"j_gaskanister_leer",
		"j_frachtkiste",
		"j_konservendose_leer",
		"j_injektor_leer",
		"j_o2patrone_leer",
		"j_pfandflasche",
		"a_rohrzange",
		"a_brecheisen",
		"a_ps2",
		"a_tl3",
		"r_drahtspule",
		"r_klebeband",
		"r_kleinmotor",
		"v_energiezelle",
		"v_proteinbohnen",
		"v_leuchtfackel",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.001)
	match id:
		"j_energiezelle_leer": _energiezelle_leer(k)
		"j_munitionskiste": _munitionskiste(k)
		"j_medkithuelle": _medkithuelle(k)
		"j_gaskanister_leer": _gaskanister_leer(k)
		"j_frachtkiste": _frachtkiste(k)
		"j_konservendose_leer": _konservendose_leer(k)
		"j_injektor_leer": _injektor_leer(k)
		"j_o2patrone_leer": _o2patrone_leer(k)
		"j_pfandflasche": _pfandflasche(k)
		"a_rohrzange": _rohrzange(k)
		"a_brecheisen": _brecheisen(k)
		"a_ps2": _ps2(k)
		"a_tl3": _tl3(k)
		"r_drahtspule": _drahtspule(k)
		"r_klebeband": _klebeband(k)
		"r_kleinmotor": _kleinmotor(k)
		"v_energiezelle": _energiezelle(k)
		"v_proteinbohnen": _proteinbohnen(k)
		"v_leuchtfackel": _leuchtfackel(k)
	k.pop()
	return k.recenter()


# Gemeinsame Bauteile -----------------------------------------------------------

static func _zylinder(k: MeshKit, y: float, r: float, h: float, n: int = 16, b: float = 1.0) -> void:
	k.push(Vector3(0, y, 0)).cyl(r, h, n, b).pop()


static func _ring(k: MeshKit, y: float, r: float, dicke: float, n: int = 18) -> void:
	k.push(Vector3(0, y, 0)).torus(r, dicke, n, 5).pop()


static func _huelse(k: MeshKit, innen: float, aussen: float, unten: float, oben: float, n: int = 20) -> void:
	k.lathe(PackedVector2Array([
		Vector2(innen, unten),
		Vector2(aussen, unten),
		Vector2(aussen, oben),
		Vector2(innen, oben),
		Vector2(innen, unten),
	]), n)


static func _schrift(k: MeshKit, wort: String, hoehe: float, pos: Vector3) -> void:
	k.push(pos, Vector3(0, 180, 0)).label(wort, hoehe).pop()


static func _rundschrift(k: MeshKit, wort: String, hoehe: float, radius: float, y: float) -> void:
	var schritt := rad_to_deg(hoehe * 6.0 / (7.0 * radius))
	for i: int in wort.length():
		var winkel := 180.0 + (float(i) - (wort.length() - 1) * 0.5) * schritt
		k.push(Vector3.ZERO, Vector3(0, winkel, 0))
		k.push(Vector3(0, y, radius + 0.8)).label(wort.substr(i, 1), hoehe).pop()
		k.pop()


static func _griff(k: MeshKit, breite: float, hoehe: float, radius: float) -> void:
	var x := breite * 0.5
	var e := minf(hoehe * 0.48, breite * 0.2)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-x, 0, 0),
		Vector3(-x, hoehe - e, 0),
		Vector3(-x + e, hoehe, 0),
		Vector3(x - e, hoehe, 0),
		Vector3(x, hoehe - e, 0),
		Vector3(x, 0, 0),
	]), 3), radius, 8)


static func _wanne(k: MeshKit, w: float, h: float, d: float, wand: float, ecke: float) -> void:
	k.push(Vector3(0, h * 0.5, 0), Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(w, d, ecke, 3),
		MeshKit.round_rect(w - wand * 2.0, d - wand * 2.0, ecke - wand, 3),
		h
	)
	k.pop()
	k.push(Vector3(0, wand * 0.5, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(w - wand, d - wand, ecke - wand * 0.5, 3), wand - 1.2, 0.7)
	k.pop()


static func _kistenrand(k: MeshKit, w: float, d: float, y: float, h: float, wand: float, ecke: float) -> void:
	k.push(Vector3(0, y, 0), Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(w, d, ecke, 3),
		MeshKit.round_rect(w - 2.0 * wand, d - 2.0 * wand, ecke - wand, 3),
		h
	)
	k.pop()


static func _scharnier(k: MeshKit, pos: Vector3, laenge: float, r: float) -> void:
	k.push(pos, Vector3(0, 0, 90))
	k.mat(STAHL, 0.8, 0.4).cyl(r * 0.61, laenge + 3.0, 10, 0.6)
	k.mat(STAHL_DUNKEL, 0.7, 0.55)
	for i: int in 3:
		_zylinder(k, (i - 1) * laenge / 3.0, r, laenge / 3.0 - 1.5, 10, 0.7)
	k.pop()


# 41 und 144: Asterion-Energiezellen -------------------------------------------

static func _energiezelle_leer(k: MeshKit) -> void:
	_zellenkoerper(k, false)


static func _energiezelle(k: MeshKit) -> void:
	_zellenkoerper(k, true)


static func _zellenkoerper(k: MeshKit, voll: bool) -> void:
	var mantel := Color("6b7175")
	var isolator := Color("2f3437")
	var anzeige := CYAN if voll else isolator

	k.mat(mantel, 0.56, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -55), Vector2(24, -55),
		Vector2(29, -50), Vector2(29, -36),
		Vector2(27, -33), Vector2(27, 33),
		Vector2(29, 36), Vector2(29, 48),
		Vector2(25, 53), Vector2(0, 53),
	]), 20)

	k.mat(isolator, 0.16, 0.72)
	for s: float in [-1.0, 1.0]:
		_zylinder(k, s * 44.0, 31, 13, 20, 2)
		for i: int in 6:
			k.push(Vector3.ZERO, Vector3(0, i * 60, 0))
			k.box(Vector3(8, 9, 3.5), 1.0, Vector3(0, s * 44, -30.5))
			k.pop()

	k.mat(STAHL_DUNKEL, 0.68, 0.36)
	_zylinder(k, 53, 22, 6, 20, 1.2)
	k.mat(MESSING, 0.87, 0.32)
	_zylinder(k, 58, 10, 8, 16, 1.2)
	_zylinder(k, -55.5, 17, 3.5, 16, 0.6)
	k.mat(SCHWARZ, 0.1, 0.8)
	_huelse(k, 12, 16, 55.5, 57, 16)

	for i: int in 3:
		k.push(Vector3.ZERO, Vector3(0, 60 + i * 120, 0))
		k.mat(SCHWARZ, 0.1, 0.68)
		k.box(Vector3(13, 58, 4), 1.8, Vector3(0, 0, -26.5))
		k.mat(anzeige, 0.1, 0.32, 0.82 if voll else 0.0)
		for j: int in 4:
			k.box(Vector3(7, 10, 2), 0.7, Vector3(0, -19.5 + j * 13, -29))
		k.pop()

	k.mat(ELFENBEIN, 0.05, 0.65)
	_rundschrift(k, "ASTER", 8, 27, 9)
	_rundschrift(k, "E-1", 6, 27, -2)
	k.mat(anzeige, 0.05, 0.4, 0.55 if voll else 0.0)
	_rundschrift(k, "100" if voll else "0", 8, 27, -16)


# 42: Geöffnete Grauwerk-Munitionskiste ----------------------------------------

static func _munitionskiste(k: MeshKit) -> void:
	var oliv := Color("5d6650")
	var rand := Color("424c3c")
	var innen := Color("333c31")

	k.mat(oliv, 0.52, 0.63)
	_wanne(k, 248, 103, 128, 5, 11)
	k.mat(innen, 0.38, 0.8)
	k.box(Vector3(226, 3, 106), 1.0, Vector3(0, 6, 0))
	for x: float in [-75.0, -25.0, 25.0, 75.0]:
		k.box(Vector3(9, 5, 100), 1.5, Vector3(x, 9, 0))

	k.mat(rand, 0.6, 0.55)
	_kistenrand(k, 254, 134, 101, 10, 9, 14)
	_kistenrand(k, 252, 132, 7, 12, 8, 13)
	for s: float in [-1.0, 1.0]:
		for x: float in [-96.0, 96.0]:
			k.box(Vector3(13, 81, 5), 2, Vector3(x, 53, s * 64))
		k.box(Vector3(5, 65, 77), 2, Vector3(s * 124, 54, 0))
		k.mat(STAHL_DUNKEL, 0.72, 0.55)
		k.push(Vector3(s * 128, 70, 0), Vector3(180, 90, 0))
		_griff(k, 65, 32, 3.5)
		k.pop()
		k.mat(rand, 0.6, 0.55)

	# Innenfläche des aufgeklappten Deckels zeigt nach vorn.
	k.push(Vector3(0, 105, 65), Vector3(112, 0, 0))
	k.mat(oliv, 0.5, 0.61)
	k.box(Vector3(252, 9, 132), 3.8, Vector3(0, 0, -65))
	k.mat(rand, 0.54, 0.64)
	k.push(Vector3(0, 0, -65))
	_kistenrand(k, 256, 136, -4, 12, 7, 13)
	k.pop()
	k.mat(innen, 0.5, 0.73)
	k.box(Vector3(224, 3, 106), 1.2, Vector3(0, -5, -65))
	k.mat(Color("69725a"), 0.55, 0.59)
	for x: float in [-76.0, 76.0]:
		k.box(Vector3(12, 4, 86), 1.6, Vector3(x, -7, -65))
	k.mat(STAHL_DUNKEL, 0.75, 0.45)
	k.box(Vector3(42, 8, 15), 2, Vector3(0, 0, -136))
	k.pop()

	for x: float in [-82.0, 82.0]:
		_scharnier(k, Vector3(x, 106, 65), 49, 6)

	# Entriegelter Spannverschluss.
	k.mat(STAHL_DUNKEL, 0.78, 0.46)
	k.box(Vector3(44, 29, 7), 2, Vector3(0, 81, -67))
	_scharnier(k, Vector3(0, 73, -73), 36, 4.5)
	k.push(Vector3(0, 73, -73), Vector3(24, 0, 0))
	k.mat(STAHL, 0.7, 0.5)
	k.box(Vector3(25, 37, 5), 1.8, Vector3(0, -16, 0))
	k.mat(rand, 0.48, 0.6)
	k.box(Vector3(18, 12, 4), 1.2, Vector3(0, -27, -3))
	k.pop()

	k.mat(Color("d0c49a"), 0.0, 0.8)
	_schrift(k, "GW", 19, Vector3(-55, 54, -65))
	_schrift(k, "12-7", 12, Vector3(53, 53, -65))
	k.mat(STAHL, 0.77, 0.45)
	for x: float in [-96.0, 96.0]:
		for y: float in [23.0, 83.0]:
			k.bolt(Vector3(x, y, -66), Vector3.FORWARD, 3.5)


# 43: Kalvari-Medkit-Hülle -----------------------------------------------------

static func _medkithuelle(k: MeshKit) -> void:
	var weiss := Color("d6d2c8")
	var rot := Color("7a3a34")
	var fugen := Color("545956")

	k.mat(fugen, 0.12, 0.72)
	k.extrude(MeshKit.round_rect(218, 132, 23, 4), 61, 3)
	for s: float in [-1.0, 1.0]:
		k.mat(weiss, 0.1, 0.58)
		k.push(Vector3(0, 0, s * 17))
		k.extrude(MeshKit.round_rect(222, 136, 24, 4), 30, 5)
		k.pop()
		k.mat(Color("b1b2aa"), 0.15, 0.64)
		k.push(Vector3(0, 0, s * 32))
		k.frame(
			MeshKit.round_rect(202, 116, 18, 3),
			MeshKit.round_rect(194, 108, 14, 3),
			3
		)
		k.pop()

	# Griff mit freier Durchgreiföffnung.
	k.mat(weiss, 0.1, 0.62)
	k.push(Vector3(0, 76, 0))
	k.frame(
		MeshKit.round_rect(112, 51, 15, 4),
		MeshKit.round_rect(86, 27, 9, 4),
		23
	)
	k.pop()
	k.mat(fugen, 0.05, 0.8)
	k.box(Vector3(71, 13, 26), 5, Vector3(0, 96, 0))

	k.mat(rot, 0.08, 0.62)
	for x: float in [-76.0, 76.0]:
		k.box(Vector3(26, 19, 40), 3, Vector3(x, 65, -3))
		k.mat(STAHL_DUNKEL, 0.6, 0.54)
		k.box(Vector3(18, 6, 44), 1.5, Vector3(x, 67, -3))
		k.mat(rot, 0.08, 0.62)

	k.push(Vector3(-24, 5, -33))
	k.extrude(PackedVector2Array([
		Vector2(-10, -32), Vector2(10, -32),
		Vector2(10, -10), Vector2(32, -10),
		Vector2(32, 10), Vector2(10, 10),
		Vector2(10, 32), Vector2(-10, 32),
		Vector2(-10, 10), Vector2(-32, 10),
		Vector2(-32, -10), Vector2(-10, -10),
	]), 3, 0.7)
	k.pop()
	k.mat(rot, 0.0, 0.72)
	_schrift(k, "KAL", 13, Vector3(49, 10, -33))
	_schrift(k, "M-2", 8, Vector3(49, -9, -33))

	# Verzweigter Bruch durch die rechte Schalenhälfte.
	k.mat(Color("352e2b"), 0.0, 0.95)
	k.tube(PackedVector3Array([
		Vector3(91, 48, -33.7), Vector3(74, 34, -33.7),
		Vector3(81, 22, -33.7), Vector3(70, 13, -33.7),
		Vector3(77, -1, -33.7), Vector3(64, -20, -33.7),
		Vector3(67, -33, -33.7), Vector3(54, -48, -33.7),
	]), 1.35, 5, true, PackedFloat32Array([1.8, 1.7, 1.4, 1.6, 1.2, 1.1, 0.9, 0.55]))
	k.tube(PackedVector3Array([
		Vector3(77, -1, -33.7), Vector3(87, -13, -33.7),
		Vector3(84, -23, -33.7), Vector3(95, -30, -33.7),
	]), 0.8, 5)

	k.mat(STAHL_DUNKEL, 0.65, 0.48)
	for x: float in [-62.0, 62.0]:
		_scharnier(k, Vector3(x, -67, 0), 41, 5)


# 44: Druckloser Wasserstoffkanister ------------------------------------------

static func _gaskanister_leer(k: MeshKit) -> void:
	var lack := Color("7c8790")
	var schutz := Color("45515a")

	k.mat(lack, 0.62, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(0, -112), Vector2(35, -112),
		Vector2(44, -108), Vector2(50, -100),
		Vector2(52, -88), Vector2(52, 63),
		Vector2(50, 76), Vector2(44, 86),
		Vector2(34, 94), Vector2(22, 99),
		Vector2(17, 100), Vector2(17, 109),
		Vector2(0, 109),
	]), 24)

	k.mat(schutz, 0.65, 0.57)
	_huelse(k, 44, 54, -120, -101, 24)
	_zylinder(k, -99, 53, 8, 24, 1.5)
	_zylinder(k, 65, 54, 9, 24, 1.5)
	k.mat(STAHL_HELL, 0.72, 0.45)
	_ring(k, -72, 51.8, 1.6, 24)
	_ring(k, 43, 51.8, 1.6, 24)

	# Ventilkäfig mit offenem Zugang zur Armatur.
	k.mat(schutz, 0.64, 0.53)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 22))
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(-39, 78, 0), Vector3(-40, 121, 0),
			Vector3(-31, 137, 0), Vector3(31, 137, 0),
			Vector3(40, 121, 0), Vector3(39, 78, 0),
		]), 3), 5.2, 8)
		k.pop()
	k.box(Vector3(52, 10, 49), 4, Vector3(0, 137, 0))

	k.mat(MESSING, 0.82, 0.42)
	_zylinder(k, 111, 14, 11, 6, 1)
	k.push_dir(Vector3(0, 115, -12), Vector3.FORWARD)
	k.cyl(9, 24, 12, 1)
	k.mat(STAHL_DUNKEL, 0.65, 0.47)
	_huelse(k, 4.5, 8, 10, 17, 12)
	k.mat(SCHWARZ, 0.1, 0.94)
	_zylinder(k, 12, 4.6, 1.5, 12, 0.0)
	k.pop()

	k.mat(HBS_ROT, 0.36, 0.58)
	_zylinder(k, 123, 15, 6, 12, 1)
	k.mat(STAHL, 0.8, 0.4)
	_zylinder(k, 127, 4, 3, 6, 0.4)

	k.mat(Color("d2c9a6"), 0.05, 0.76)
	_huelse(k, 51.3, 53, -26, 21, 24)
	k.mat(Color("343e44"), 0.05, 0.7)
	_rundschrift(k, "H2", 23, 53, 4)
	_rundschrift(k, "OSTRAVA", 7, 53, -16)
	k.mat(Color("753d35"), 0.05, 0.8)
	_rundschrift(k, "0 BAR", 9, 52, -48)


# 45: Aufgebrochene Ostrava-Frachtkiste ----------------------------------------

static func _frachtkiste(k: MeshKit) -> void:
	var braun := Color("8a7a62")
	var rahmen := Color("4c504d")
	var beschlag := Color("656a65")
	var innen := Color("554c3e")
	var orange := Color("c0803f")

	k.mat(braun, 0.26, 0.76)
	_wanne(k, 568, 387, 438, 15, 28)
	k.mat(innen, 0.16, 0.84)
	k.box(Vector3(532, 9, 401), 3, Vector3(0, 18, 0))
	for x: float in [-202.0, -101.0, 0.0, 101.0, 202.0]:
		k.box(Vector3(20, 11, 384), 3, Vector3(x, 26, 0))

	k.mat(rahmen, 0.62, 0.62)
	_kistenrand(k, 590, 460, 28, 49, 26, 36)
	_kistenrand(k, 586, 456, 372, 33, 24, 35)
	k.mat(beschlag, 0.67, 0.54)
	_kistenrand(k, 578, 448, 347, 12, 20, 32)

	# Massive Eckprofile mit einzelnen Stapelfüßen.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.mat(rahmen, 0.65, 0.58)
			k.box(Vector3(57, 346, 55), 9, Vector3(sx * 262, 200, sz * 198))
			k.mat(beschlag, 0.72, 0.49)
			k.box(Vector3(74, 57, 71), 8, Vector3(sx * 260, 19, sz * 194))
			k.box(Vector3(69, 48, 67), 7, Vector3(sx * 261, 375, sz * 195))
			k.mat(GUMMI, 0.12, 0.84)
			k.box(Vector3(60, 15, 57), 4, Vector3(sx * 260, -12, sz * 194))
			k.mat(STAHL, 0.76, 0.46)
			for y: float in [76.0, 312.0]:
				k.bolt(Vector3(sx * 262, y, sz * 225), Vector3(0, 0, sz), 8)

	# Eingepresste Felder und umlaufende Verstärkungsbänder.
	for s: float in [-1.0, 1.0]:
		k.mat(Color("726651"), 0.3, 0.72)
		for x: float in [-149.0, 149.0]:
			k.box(Vector3(137, 231, 8), 3, Vector3(x, 194, s * 220))
		k.mat(rahmen, 0.63, 0.57)
		for x: float in [-66.0, 66.0]:
			k.box(Vector3(24, 304, 15), 4, Vector3(x, 199, s * 223))
		k.mat(beschlag, 0.58, 0.56)
		for y: float in [87.0, 300.0]:
			k.box(Vector3(465, 13, 12), 3, Vector3(0, y, s * 223))

		# Seitlich eingelassene Tragebügel.
		k.mat(rahmen, 0.56, 0.64)
		k.box(Vector3(14, 117, 200), 5, Vector3(s * 284, 224, 0))
		k.mat(SCHWARZ, 0.15, 0.86)
		k.box(Vector3(8, 79, 162), 3, Vector3(s * 292, 224, 0))
		k.mat(beschlag, 0.75, 0.48)
		k.push(Vector3(s * 299, 249, 0), Vector3(180, 90, 0))
		_griff(k, 122, 48, 8)
		k.pop()
		k.mat(orange, 0.24, 0.68)
		k.box(Vector3(8, 23, 144), 2, Vector3(s * 289, 115, 0))

	# Abgerissene linke und nach außen verbogene rechte Deckelschiene.
	k.mat(rahmen, 0.68, 0.58)
	k.box(Vector3(38, 22, 402), 5, Vector3(-258, 393, 0))
	k.push(Vector3(260, 387, 187), Vector3(-8, -8, 0))
	k.box(Vector3(31, 22, 349), 4, Vector3(0, 0, -169))
	k.pop()
	for x: float in [-168.0, 168.0]:
		_scharnier(k, Vector3(x, 390, 219), 94, 12)
		k.mat(beschlag, 0.7, 0.5)
		k.push(Vector3(x, 390, 219), Vector3(-29, 0, 0))
		k.box(Vector3(66, 65, 9), 3, Vector3(0, 29, 0))
		k.pop()

	# Gebrochener Spannverschluss und zwei getrennte Siegelhälften.
	k.mat(STAHL_DUNKEL, 0.75, 0.49)
	k.box(Vector3(83, 79, 18), 5, Vector3(0, 334, -231))
	_scharnier(k, Vector3(0, 335, -244), 66, 9)
	k.push(Vector3(0, 335, -244), Vector3(32, 0, -13))
	k.mat(STAHL, 0.76, 0.5)
	k.box(Vector3(44, 86, 11), 4, Vector3(0, -38, 0))
	k.mat(HBS_ROT, 0.22, 0.67)
	k.box(Vector3(31, 23, 6), 2, Vector3(0, -66, -7))
	k.pop()
	k.mat(HBS_ROT, 0.2, 0.68)
	k.box(Vector3(34, 17, 7), 2, Vector3(4, 374, -243))

	# Frachtbrief auf einer aufgesetzten Dokumententasche.
	k.mat(Color("c8b994"), 0.04, 0.81)
	k.box(Vector3(136, 93, 5), 1.5, Vector3(-150, 210, -227))
	k.mat(Color("403c33"), 0.0, 0.85)
	_schrift(k, "OST", 20, Vector3(-150, 233, -230.5))
	_schrift(k, "GEWUERZE", 14, Vector3(-150, 208, -230.5))
	for j: int in 12:
		var breit := 2.0 if j % 3 == 0 else 4.0
		k.box(Vector3(breit, 13, 1.4), 0.0, Vector3(-193 + j * 8, 181, -230.5))

	# Verkohltes, unregelmäßig begrenztes Feld unter dem ausgebrochenen Rand.
	k.mat(Color("49372c"), 0.08, 0.94)
	k.push(Vector3(155, 221, -226))
	k.extrude(PackedVector2Array([
		Vector2(-63, -49), Vector2(-42, -62),
		Vector2(-18, -50), Vector2(9, -72),
		Vector2(25, -45), Vector2(59, -35),
		Vector2(47, -6), Vector2(61, 14),
		Vector2(36, 48), Vector2(12, 40),
		Vector2(-13, 67), Vector2(-28, 42),
		Vector2(-55, 31), Vector2(-45, 7),
		Vector2(-69, -11),
	]), 3, 0.6)
	k.pop()
	k.mat(Color("292521"), 0.05, 0.98)
	k.push(Vector3(151, 221, -228))
	k.extrude(PackedVector2Array([
		Vector2(-44, -19), Vector2(-15, -38),
		Vector2(3, -27), Vector2(30, -40),
		Vector2(42, -6), Vector2(21, 19),
		Vector2(9, 35), Vector2(-12, 26),
		Vector2(-29, 34), Vector2(-24, 8),
	]), 2.5, 0.5)
	k.pop()


# 46 und 123: Nutripak-Konserven -----------------------------------------------

static func _konservendose_leer(k: MeshKit) -> void:
	_dose(k, false)


static func _proteinbohnen(k: MeshKit) -> void:
	_dose(k, true)


static func _dose(k: MeshKit, voll: bool) -> void:
	var band := HBS_ROT if voll else Color("6d665e")

	k.mat(STAHL, 0.76, 0.44)
	k.lathe(PackedVector2Array([
		Vector2(0, -52), Vector2(35, -52),
		Vector2(39, -49), Vector2(39, -42),
		Vector2(38, -40), Vector2(38, 40),
		Vector2(39, 42), Vector2(39, 49),
		Vector2(37.5, 49), Vector2(36.5, 40),
		Vector2(36.5, -46), Vector2(34, -49),
		Vector2(0, -49),
	]), 24)

	k.mat(STAHL_HELL, 0.82, 0.36)
	for y: float in [-50.0, 49.0]:
		_ring(k, y, 38.5, 1.8, 24)

	k.mat(band, 0.08, 0.74)
	_huelse(k, 37.5, 38.8, -28, 28, 24)
	k.mat(Color("d4c9a9"), 0.02, 0.77)
	for y: float in [-25.0, 25.0]:
		_huelse(k, 38.3, 39.5, y - 1.2, y + 1.2, 24)

	k.mat(ELFENBEIN, 0.0, 0.75)
	_rundschrift(k, "NUTRI", 10, 39, 11)
	if voll:
		_rundschrift(k, "BOHNEN", 8, 39, -2)
		_rundschrift(k, "400 G", 5.5, 39, -15)

		k.mat(STAHL, 0.74, 0.42)
		_zylinder(k, 48, 37.8, 2.5, 24, 0.5)
		k.mat(STAHL_DUNKEL, 0.73, 0.55)
		_ring(k, 49.4, 30, 0.8, 20)
		k.mat(STAHL_HELL, 0.8, 0.33)
		k.push(Vector3(0, 51, 6), Vector3(90, 0, 0))
		k.frame(
			MeshKit.round_rect(17, 30, 8, 3),
			MeshKit.round_rect(10, 20, 4, 3),
			2.3
		)
		k.pop()
		k.push(Vector3(0, 50.8, -8)).cyl(4, 4, 10, 0.7).pop()
	else:
		_rundschrift(k, "PAK", 8, 39, -6)
		k.mat(Color("7f8584"), 0.67, 0.56)
		_zylinder(k, -48, 34, 1.5, 20, 0.4)
		k.mat(STAHL_DUNKEL, 0.69, 0.56)
		_ring(k, -47, 28, 0.9, 18)

		# Hochgebogener Rest des aufgeschnittenen Deckels.
		k.push(Vector3(0, 48, 33), Vector3(54, 0, 0))
		k.mat(STAHL, 0.78, 0.42)
		k.push(Vector3.ZERO, Vector3(90, 0, 0))
		k.extrude(PackedVector2Array([
			Vector2(-15, 2), Vector2(-25, -6),
			Vector2(-32, -18), Vector2(-34, -31),
			Vector2(-29, -45), Vector2(-18, -55),
			Vector2(-6, -61), Vector2(5, -58),
			Vector2(15, -54), Vector2(25, -46),
			Vector2(32, -34), Vector2(32, -19),
			Vector2(24, -7), Vector2(13, 2),
		]), 1.6, 0.35)
		k.pop()
		k.pop()


# 47: Leerer Kalvari-Stim-Injektor ---------------------------------------------

static func _injektor_leer(k: MeshKit) -> void:
	var dunkel := Color("3a4246")
	var glas := Color("a3b8b8")

	k.mat(glas, 0.22, 0.27)
	k.lathe(PackedVector2Array([
		Vector2(0, -34), Vector2(7, -34),
		Vector2(11, -29), Vector2(11, 29),
		Vector2(9, 33), Vector2(0, 33),
	]), 16)

	k.mat(STAHL, 0.72, 0.4)
	_zylinder(k, 30, 13, 11, 16, 1.2)
	_zylinder(k, -30, 12.5, 10, 16, 1.2)
	k.mat(dunkel, 0.16, 0.67)
	_zylinder(k, 36, 11, 6, 16, 1)
	_zylinder(k, -36, 8, 7, 12, 1)
	k.box(Vector3(46, 5, 14), 2, Vector3(0, 31, 0))

	# Eingedrückter Kolben mit breiter Daumenauflage.
	k.mat(STAHL, 0.76, 0.35)
	_zylinder(k, 43, 4, 14, 10, 0.7)
	k.mat(dunkel, 0.12, 0.66)
	_zylinder(k, 51, 14, 6, 16, 1.5)
	k.mat(Color("76928a"), 0.1, 0.57)
	_zylinder(k, 54.3, 9, 1.5, 16, 0.4)

	k.mat(dunkel, 0.15, 0.72)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(3.2, 53, 4), 1, Vector3(s * 10, 0, 0))
	for j: int in 8:
		var breite := 7.0 if j % 2 == 0 else 4.0
		k.box(Vector3(breite, 1.1, 1.4), 0.0, Vector3(1.5, -20 + j * 5, -11.1))

	k.mat(Color("7a3a34"), 0.1, 0.62)
	_zylinder(k, -40, 6, 5, 12, 0.6)
	k.mat(STAHL_HELL, 0.88, 0.25)
	_zylinder(k, -44, 3, 6, 10, 0.5)
	k.tube(PackedVector3Array([
		Vector3(0, -46, 0),
		Vector3(0, -57, 0),
		Vector3(2, -60, 0),
		Vector3(8, -64, 1),
		Vector3(13, -65, 2),
	]), 0.85, 7, true, PackedFloat32Array([0.95, 0.9, 0.85, 0.7, 0.22]))

	k.mat(ELFENBEIN, 0.0, 0.7)
	_rundschrift(k, "K-1", 4.5, 13, 30)


# 48: Ostrava-Sauerstoffpatrone ------------------------------------------------

static func _o2patrone_leer(k: MeshKit) -> void:
	k.mat(STAHL, 0.73, 0.4)
	k.lathe(PackedVector2Array([
		Vector2(0, -61), Vector2(14, -61),
		Vector2(20, -58), Vector2(23, -51),
		Vector2(24, -43), Vector2(24, 30),
		Vector2(22, 38), Vector2(17, 44),
		Vector2(11, 47), Vector2(10, 53),
		Vector2(0, 53),
	]), 20)

	k.mat(STAHL_DUNKEL, 0.55, 0.56)
	_zylinder(k, -53, 25, 13, 20, 2)
	_zylinder(k, 34, 24.5, 8, 20, 1.4)
	_zylinder(k, 51, 13, 10, 8, 1)
	k.mat(STAHL_HELL, 0.8, 0.33)
	_huelse(k, 5, 9, 55, 65, 16)
	k.mat(SCHWARZ, 0.08, 0.87)
	_zylinder(k, 56, 5.2, 2, 12, 0.3)
	k.mat(MESSING, 0.8, 0.35)
	_zylinder(k, 58, 2.8, 4, 10, 0.5)
	k.mat(GUMMI, 0.1, 0.72)
	_ring(k, 60, 9, 1.3, 16)

	k.mat(Color("d8e1de"), 0.15, 0.56)
	_huelse(k, 23.5, 25, -21, 19, 20)
	k.mat(Color("405961"), 0.12, 0.58)
	_rundschrift(k, "O2", 17, 25, 4)
	_rundschrift(k, "OST", 6, 25, -12)
	k.mat(STAHL_DUNKEL, 0.2, 0.7)
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		k.box(Vector3(6, 12, 3), 0.8, Vector3(0, -35, -23.8))
		k.pop()


# 49: Kessler-Ring-Pfandflasche ------------------------------------------------

static func _pfandflasche(k: MeshKit) -> void:
	var flasche := Color("8fb1b4")
	var weiss := Color("d9e6ee")
	var druck := Color("365b62")

	k.mat(flasche, 0.13, 0.32)
	k.lathe(PackedVector2Array([
		Vector2(0, -74), Vector2(13, -74),
		Vector2(21, -79), Vector2(28, -78),
		Vector2(32, -72), Vector2(33, -62),
		Vector2(32, -48), Vector2(30, -44),
		Vector2(30, -38), Vector2(32, -34),
		Vector2(32, 19), Vector2(31, 29),
		Vector2(28, 38), Vector2(22, 46),
		Vector2(16, 51), Vector2(13, 58),
		Vector2(13, 72), Vector2(0, 72),
	]), 20)

	k.mat(Color("71969a"), 0.14, 0.38)
	for y: float in [-62.0, -53.0, 26.0]:
		_ring(k, y, 32, 1.5, 20)

	k.mat(weiss, 0.04, 0.58)
	_huelse(k, 31.4, 33, -26, 15, 20)
	k.mat(druck, 0.06, 0.61)
	_rundschrift(k, "KESSLER", 8, 33, 6)
	_rundschrift(k, "1 CR", 12, 33, -10)
	k.mat(Color("5b8388"), 0.09, 0.47)
	_huelse(k, 32.4, 33.8, -25, -22, 20)

	k.mat(weiss, 0.03, 0.54)
	_zylinder(k, 65, 16, 6, 18, 1)
	_zylinder(k, 77, 16.5, 17, 18, 1.5)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.box(Vector3(2.2, 11, 2.4), 0.0, Vector3(0, 77, -16))
		k.pop()
	k.mat(druck, 0.05, 0.65)
	k.push(Vector3(0, 86.3, 0), Vector3(-90, 0, 0))
	k.label("KR", 9)
	k.pop()


# HBS Rohrzange RZ-40 ----------------------------------------------------------

static func _rohrzange(k: MeshKit) -> void:
	var rot := HBS_ROT
	var guss := Color("555b5d")

	# Geschmiedeter, zum Kopf hin breiter werdender Griff.
	k.mat(rot, 0.48, 0.59)
	k.extrude(PackedVector2Array([
		Vector2(-14, -157), Vector2(11, -157),
		Vector2(16, -150), Vector2(14, -113),
		Vector2(17, -48), Vector2(23, 22),
		Vector2(35, 38), Vector2(34, 69),
		Vector2(19, 79), Vector2(-24, 76),
		Vector2(-34, 63), Vector2(-32, 31),
		Vector2(-20, 11), Vector2(-12, -93),
		Vector2(-18, -143),
	]), 23, 3)

	k.mat(Color("82352d"), 0.43, 0.63)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 11.6))
		k.extrude(PackedVector2Array([
			Vector2(-7, -131), Vector2(7, -131),
			Vector2(8, -66), Vector2(12, 9),
			Vector2(-11, 9), Vector2(-6, -65),
		]), 2.5, 0.7)
		k.pop()

	k.mat(ELFENBEIN, 0.05, 0.7)
	k.push(Vector3(0, -68, -13.6), Vector3(0, 180, 90))
	k.label("HBS RZ-40", 9)
	k.pop()

	# Feststehende untere Backe.
	k.mat(guss, 0.78, 0.47)
	k.extrude(PackedVector2Array([
		Vector2(-29, 64), Vector2(27, 64),
		Vector2(49, 74), Vector2(49, 88),
		Vector2(-17, 88), Vector2(-29, 80),
	]), 28, 2.2)

	# Verschiebbare Hakenbacke und Zahnstange.
	k.mat(STAHL, 0.78, 0.41)
	k.extrude(PackedVector2Array([
		Vector2(-40, 29), Vector2(-23, 29),
		Vector2(-23, 116), Vector2(34, 116),
		Vector2(46, 122), Vector2(43, 141),
		Vector2(26, 148), Vector2(-27, 148),
		Vector2(-42, 135), Vector2(-45, 112),
	]), 20, 2.5)

	k.mat(STAHL_HELL, 0.83, 0.39)
	for i: int in 8:
		var x := -14.0 + i * 8.0
		k.push(Vector3(x, 88, 0))
		k.extrude(PackedVector2Array([
			Vector2(-3.7, -1), Vector2(3.7, -1),
			Vector2(-1, 4.5),
		]), 25, 0.4)
		k.pop()
		k.push(Vector3(x - 2, 116, 0), Vector3(0, 0, 180))
		k.extrude(PackedVector2Array([
			Vector2(-3.7, -1), Vector2(3.7, -1),
			Vector2(-1, 4.5),
		]), 18, 0.4)
		k.pop()

	k.mat(guss, 0.75, 0.47)
	for i: int in 7:
		k.box(Vector3(6, 4, 22), 0.7, Vector3(-42, 42 + i * 10, 0))

	# Gerändelte Verstellmutter zwischen den Gehäusewangen.
	k.mat(STAHL_DUNKEL, 0.8, 0.43)
	k.push(Vector3(-12, 49, 0))
	k.cyl(18, 28, 16, 2)
	k.mat(STAHL, 0.77, 0.41)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.box(Vector3(4.5, 23, 4), 0.8, Vector3(0, 0, -18))
		k.pop()
	k.pop()

	k.mat(STAHL_HELL, 0.8, 0.39)
	for s: float in [-1.0, 1.0]:
		k.bolt(Vector3(22, 49, s * 11), Vector3(0, 0, s), 5.5)

	k.mat(GUMMI, 0.16, 0.7)
	k.push(Vector3(0, -144, -12))
	k.frame(MeshKit.ngon(8, 12), MeshKit.ngon(4.8, 12), 3)
	k.pop()


# HBS Brecheisen --------------------------------------------------------------

static func _brecheisen(k: MeshKit) -> void:
	var schmiede := Color("747c80")

	# Durchgehender Achtkantstab mit geschmiedetem Schwanenhals.
	k.mat(HBS_ROT, 0.57, 0.52)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-202, -20, 0),
		Vector3(-157, -6, 0),
		Vector3(-108, 0, 0),
		Vector3(100, 0, 0),
		Vector3(155, 3, 0),
		Vector3(183, 15, 0),
		Vector3(193, 38, 0),
		Vector3(180, 60, 0),
		Vector3(151, 66, 0),
		Vector3(129, 59, 0),
	]), 4), 11.5, 8)

	# Flach ausgeschmiedete Meißelschneide.
	k.mat(schmiede, 0.82, 0.41)
	k.push(Vector3(-198, -19, 0), Vector3(0, 0, 17))
	k.extrude(PackedVector2Array([
		Vector2(8, -10), Vector2(8, 10),
		Vector2(-16, 8), Vector2(-51, 2),
		Vector2(-51, -2), Vector2(-20, -7),
	]), 25, 1.1)
	k.mat(STAHL_HELL, 0.86, 0.31)
	k.box(Vector3(7, 4.5, 26), 0.8, Vector3(-49, 0, 0))
	k.pop()

	# Gespaltene Klaue, mit V-förmiger Aussparung in der Draufsicht.
	k.push(Vector3(132, 60, 0), Vector3(0, 0, 22))
	k.mat(schmiede, 0.8, 0.42)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.extrude(PackedVector2Array([
		Vector2(13, -10), Vector2(13, 10),
		Vector2(-8, 13), Vector2(-46, 17),
		Vector2(-50, 8), Vector2(-24, 2),
		Vector2(-20, 0), Vector2(-24, -2),
		Vector2(-50, -8), Vector2(-46, -17),
		Vector2(-8, -13),
	]), 12, 1.1)
	k.pop()
	k.mat(STAHL_HELL, 0.84, 0.34)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(9, 8, 8), 1.3, Vector3(-47, -1, s * 12))
	k.pop()

	k.mat(Color("87332b"), 0.4, 0.65)
	for x: float in [-96.0, 78.0]:
		k.push_dir(Vector3(x, 0, 0), Vector3.RIGHT)
		k.cyl(12.5, 9, 8, 1)
		k.pop()
	k.mat(ELFENBEIN, 0.0, 0.72)
	_schrift(k, "HBS", 8, Vector3(-6, 0, -12.3))


# HBS Plasmaschneider PS-2 ----------------------------------------------------

static func _ps2(k: MeshKit) -> void:
	var schale := Color("c8743a")
	var dunkel := Color("383e41")
	var keramik := Color("c9c4b5")

	# Lokale Werkzeugachse X, Brenner links.
	k.mat(dunkel, 0.61, 0.53)
	k.extrude(PackedVector2Array([
		Vector2(-79, -16), Vector2(-79, 29),
		Vector2(-57, 49), Vector2(59, 49),
		Vector2(87, 31), Vector2(91, -7),
		Vector2(70, -26), Vector2(21, -30),
		Vector2(-30, -28),
	]), 67, 6)

	# Schräg stehender Pistolengriff mit abgesetztem Akkuschuh.
	k.mat(GUMMI, 0.12, 0.75)
	k.extrude(PackedVector2Array([
		Vector2(12, -17), Vector2(62, -17),
		Vector2(53, -43), Vector2(74, -123),
		Vector2(62, -137), Vector2(24, -134),
		Vector2(12, -116), Vector2(1, -54),
	]), 43, 5)

	k.mat(Color("454b4d"), 0.15, 0.68)
	for s: float in [-1.0, 1.0]:
		for j: int in 5:
			k.push(Vector3(30 + j * 3, -61 - j * 12, s * 21), Vector3(0, 0, -12))
			k.box(Vector3(34, 5, 4), 1.4)
			k.pop()

	k.mat(dunkel, 0.57, 0.54)
	k.box(Vector3(88, 31, 65), 6, Vector3(43, -138, 0))
	k.mat(schale, 0.3, 0.56)
	k.box(Vector3(91, 17, 67), 4, Vector3(43, -151, 0))
	k.mat(GUMMI, 0.1, 0.8)
	k.box(Vector3(72, 8, 57), 2.5, Vector3(43, -162, 0))

	# Seitliche Gehäuseschalen mit schräger Kühlkante.
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 35))
		k.mat(schale, 0.39, 0.51)
		k.extrude(PackedVector2Array([
			Vector2(-69, -13), Vector2(-69, 23),
			Vector2(-50, 42), Vector2(46, 42),
			Vector2(75, 25), Vector2(78, -2),
			Vector2(62, -19), Vector2(-28, -22),
		]), 9, 3)
		k.mat(dunkel, 0.4, 0.6)
		for j: int in 4:
			k.push(Vector3(36 + j * 9, 10, s * 5), Vector3(0, 0, -22))
			k.box(Vector3(4, 25, 3), 1)
			k.pop()
		k.mat(STAHL, 0.75, 0.42)
		for p: Vector2 in [Vector2(-55, 17), Vector2(-45, -9), Vector2(19, 28), Vector2(64, -4)]:
			k.bolt(Vector3(p.x, p.y, s * 4.3), Vector3(0, 0, s), 3)
		k.pop()

	k.mat(Color("303638"), 0.1, 0.7)
	_schrift(k, "PS-2", 14, Vector3(-13, 12, -40.5))
	_schrift(k, "HBS", 7, Vector3(-14, -5, -40.5))

	# Isolierter Brennerkopf mit Kupferdüse und offener Austrittsbohrung.
	k.push_dir(Vector3(-70, 9, 0), Vector3.LEFT)
	k.mat(STAHL_DUNKEL, 0.72, 0.45)
	_zylinder(k, 19, 31, 32, 16, 3)
	k.mat(STAHL, 0.73, 0.4)
	for y: float in [13.0, 23.0, 33.0]:
		_zylinder(k, y, 34, 5, 16, 1)
	k.mat(keramik, 0.1, 0.58)
	k.push(Vector3(0, 47, 0)).cyl(25, 29, 16, 2, 18).pop()
	k.mat(CYAN, 0.1, 0.28, 0.8)
	_zylinder(k, 58, 20, 5, 16, 0.8)
	k.mat(KUPFER, 0.85, 0.35)
	k.lathe(PackedVector2Array([
		Vector2(6, 59), Vector2(17, 59),
		Vector2(17, 68), Vector2(11, 79),
		Vector2(6, 79), Vector2(6, 59),
	]), 16)
	k.mat(SCHWARZ, 0.2, 0.8)
	_zylinder(k, 68, 6.2, 2, 12, 0.0)
	k.mat(CYAN, 0.03, 0.27, 0.9)
	_zylinder(k, 70, 3.2, 2, 12, 0.4)
	k.pop()

	# Abzugsbügel, zurückgesetzter Abzug und Betriebsanzeige.
	k.mat(STAHL_DUNKEL, 0.6, 0.52)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-49, -21, 0), Vector3(-44, -55, 0),
		Vector3(-31, -68, 0), Vector3(11, -67, 0),
	]), 3), 5, 8)
	k.mat(HBS_ROT, 0.22, 0.54)
	k.push(Vector3(-10, -37, 0), Vector3(0, 0, -17))
	k.box(Vector3(12, 29, 16), 3)
	k.pop()
	k.mat(GUMMI, 0.2, 0.63)
	k.box(Vector3(62, 10, 28), 3, Vector3(4, 51, 0))
	k.mat(CYAN, 0.0, 0.28, 0.85)
	for i: int in 3:
		k.box(Vector3(12, 3, 15), 1, Vector3(-14 + i * 18, 57, 0))


# Ostrava Taschenlampe TL-3 ---------------------------------------------------

static func _tl3(k: MeshKit) -> void:
	k.push(Vector3.ZERO, Vector3(-90, 0, 0))
	k.mat(STAHL_DUNKEL, 0.7, 0.46)
	k.lathe(PackedVector2Array([
		Vector2(0, -94), Vector2(21, -94),
		Vector2(24, -89), Vector2(24, -72),
		Vector2(21, -66), Vector2(21, 27),
		Vector2(26, 35), Vector2(34, 46),
		Vector2(37, 57), Vector2(37, 80),
		Vector2(34, 85), Vector2(29, 85),
		Vector2(29, 71), Vector2(0, 71),
	]), 20)

	k.mat(ORANGE, 0.41, 0.52)
	_zylinder(k, -81, 26, 19, 20, 2.5)
	_zylinder(k, 28, 25, 13, 20, 2)
	_huelse(k, 35, 39, 57, 76, 20)

	k.mat(GUMMI, 0.09, 0.78)
	_zylinder(k, -21, 23, 83, 16, 2.5)
	for i: int in 10:
		k.push(Vector3.ZERO, Vector3(0, i * 36, 0))
		k.box(Vector3(6, 69, 4), 1.5, Vector3(0, -21, -23))
		k.pop()

	k.mat(STAHL, 0.77, 0.4)
	for y: float in [43.0, 50.0]:
		_zylinder(k, y, 36, 4, 20, 0.7)

	# Reflektor, zentrale LED und schützender Frontring.
	k.mat(STAHL_HELL, 0.88, 0.22)
	k.lathe(PackedVector2Array([
		Vector2(7, 72), Vector2(12, 73),
		Vector2(22, 77), Vector2(30, 83),
		Vector2(30, 85), Vector2(28, 85),
		Vector2(20, 80), Vector2(7, 75),
		Vector2(7, 72),
	]), 20)
	k.mat(Color("e5efdc"), 0.04, 0.22, 0.45)
	_zylinder(k, 75, 8, 5, 16, 1)
	k.mat(GUMMI, 0.15, 0.65)
	_huelse(k, 30, 38, 82, 89, 20)

	k.mat(STAHL_DUNKEL, 0.56, 0.54)
	k.push_dir(Vector3(0, 27, 25), Vector3.BACK)
	k.cyl(10, 6, 12, 1)
	k.mat(ORANGE, 0.08, 0.61)
	_zylinder(k, 4, 7, 4, 12, 0.8)
	k.pop()

	k.mat(ELFENBEIN, 0.03, 0.64)
	_rundschrift(k, "TL-3", 9, 39, 66)
	k.mat(STAHL, 0.76, 0.45)
	k.push(Vector3(0, -96, 0), Vector3(90, 0, 0))
	k.frame(MeshKit.ngon(9, 12), MeshKit.ngon(5, 12), 5)
	k.pop()
	k.pop()


# Vektra-Drahtspule -----------------------------------------------------------

static func _drahtspule(k: MeshKit) -> void:
	k.mat(STAHL_DUNKEL, 0.3, 0.61)
	_huelse(k, 12, 19, -36, 36, 18)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, s * 32, 0))
		k.lathe(PackedVector2Array([
			Vector2(12, -3), Vector2(43, -3),
			Vector2(46, -1), Vector2(46, 2),
			Vector2(44, 4), Vector2(12, 4),
			Vector2(12, -3),
		]), 20)
		k.pop()

	k.mat(Color("995733"), 0.77, 0.43)
	_huelse(k, 18, 37, -28, 28, 20)

	# Eine durchgehende äußere Wicklung mit losem Drahtende.
	var pfad := PackedVector3Array()
	var windungen := 13
	var segmente := 12
	for i: int in range(windungen * segmente + 1):
		var phase := TAU * float(i) / segmente
		var y := -26.0 + 52.0 * float(i) / (windungen * segmente)
		pfad.push_back(Vector3(cos(phase) * 37.5, y, sin(phase) * 37.5))
	pfad.push_back(Vector3(38, 25, 12))
	pfad.push_back(Vector3(42, 19, 26))
	pfad.push_back(Vector3(51, 10, 33))
	pfad.push_back(Vector3(62, 9, 31))
	k.mat(KUPFER, 0.83, 0.32)
	k.tube(pfad, 1.9, 5)

	k.mat(STAHL, 0.63, 0.48)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, s * 36, 0))
		_huelse(k, 12, 17, -1.5, 1.5, 16)
		k.pop()

	k.mat(ELFENBEIN, 0.03, 0.71)
	k.push(Vector3(0, 36.8, -27), Vector3(-90, 0, 0))
	k.label("20 M", 7)
	k.pop()


# Ostrava-Panzerband ----------------------------------------------------------

static func _klebeband(k: MeshKit) -> void:
	var grau := Color("8b9096")
	var pappe := Color("ae9670")

	# Offener Pappkern und dicke textile Bandrolle.
	k.mat(pappe, 0.0, 0.88)
	_huelse(k, 30, 34, -24, 24, 24)
	k.mat(grau, 0.18, 0.66)
	k.lathe(PackedVector2Array([
		Vector2(33.5, -23), Vector2(50, -23),
		Vector2(52, -21), Vector2(52, 21),
		Vector2(50, 23), Vector2(33.5, 23),
		Vector2(33.5, -23),
	]), 28)

	# Sichtbare Lagen an beiden Stirnflächen.
	k.mat(Color("737a80"), 0.14, 0.76)
	for s: float in [-1.0, 1.0]:
		for r: float in [37.0, 42.0, 47.0]:
			k.push(Vector3(0, s * 23.3, 0))
			_huelse(k, r, r + 0.9, -0.5, 0.5, 24)
			k.pop()

	# Abgelöstes Ende mit unregelmäßiger Abrisskante.
	k.mat(Color("959ba0"), 0.16, 0.63)
	k.push(Vector3(0, 0, -52.5))
	k.extrude(PackedVector2Array([
		Vector2(-5, -22), Vector2(50, -22),
		Vector2(62, -17), Vector2(57, -11),
		Vector2(65, -4), Vector2(59, 3),
		Vector2(64, 8), Vector2(58, 16),
		Vector2(61, 22), Vector2(-5, 22),
	]), 1.6, 0.35)
	k.pop()

	k.mat(Color("646c71"), 0.1, 0.76)
	for y: float in [-16.0, -8.0, 0.0, 8.0, 16.0]:
		k.box(Vector3(43, 0.8, 1.2), 0.0, Vector3(25, y, -53.7))
	k.mat(Color("665439"), 0.0, 0.86)
	k.push(Vector3(0, 24.8, -32), Vector3(-90, 0, 0))
	k.label("OST", 3.4)
	k.pop()


# Vektra-Kleinmotor -----------------------------------------------------------

static func _kleinmotor(k: MeshKit) -> void:
	var gehause := Color("4a5054")

	k.mat(gehause, 0.72, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(0, -43), Vector2(26, -43),
		Vector2(32, -38), Vector2(32, 30),
		Vector2(29, 36), Vector2(0, 36),
	]), 18)

	# Kupferwicklungen zwischen den längs verlaufenden Kühlrippen.
	k.mat(KUPFER, 0.78, 0.39)
	_huelse(k, 31, 33, -28, 22, 18)
	k.mat(gehause, 0.69, 0.52)
	for i: int in 10:
		k.push(Vector3.ZERO, Vector3(0, i * 36, 0))
		k.box(Vector3(11, 59, 7), 1.8, Vector3(0, -3, -33))
		k.pop()

	k.mat(STAHL, 0.76, 0.42)
	_zylinder(k, 33, 36, 11, 18, 2)
	_zylinder(k, -37, 35, 10, 18, 2)
	k.mat(STAHL_DUNKEL, 0.7, 0.48)
	_zylinder(k, 41, 17, 9, 16, 1.5)
	k.mat(MESSING, 0.82, 0.38)
	_zylinder(k, 46, 11, 5, 16, 0.8)
	k.mat(STAHL_HELL, 0.88, 0.29)
	_zylinder(k, 59, 6, 30, 12, 0.8)

	# Ritzel auf der freiliegenden Welle.
	k.mat(STAHL_DUNKEL, 0.78, 0.41)
	k.push(Vector3(0, 64, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.gear_outline(13, 9.5, 9), 12, 0.6)
	k.pop()

	k.mat(STAHL_HELL, 0.77, 0.39)
	for i: int in 3:
		var p := Vector2.from_angle(i * TAU / 3.0) * 26
		k.bolt(Vector3(p.x, 38, p.y), Vector3.UP, 3)

	# Isolierter Anschlussblock mit zwei abgelängten Leitungen.
	k.mat(GUMMI, 0.12, 0.72)
	k.box(Vector3(35, 15, 20), 3, Vector3(0, -45, -12))
	for s: float in [-1.0, 1.0]:
		k.mat(MESSING, 0.81, 0.4)
		k.box(Vector3(5, 13, 9), 1, Vector3(s * 10, -54, -12))
		k.mat(HBS_ROT if s > 0 else GUMMI, 0.08, 0.65)
		k.tube(MeshKit.smooth_points(PackedVector3Array([
			Vector3(s * 10, -57, -12),
			Vector3(s * 12, -66, -13),
			Vector3(s * 20, -72, -21),
			Vector3(s * 25, -76, -29),
		]), 3), 2.5, 7)
		k.mat(KUPFER, 0.81, 0.36)
		k.tube(PackedVector3Array([
			Vector3(s * 25, -76, -29),
			Vector3(s * 28, -79, -34),
		]), 1.3, 6)

	k.mat(ELFENBEIN, 0.02, 0.71)
	_rundschrift(k, "V-6", 6, 36, 33)


# Ostrava-Leuchtfackel ---------------------------------------------------------

static func _leuchtfackel(k: MeshKit) -> void:
	var rot := Color("c8443a")
	var dunkelrot := Color("87342e")

	k.mat(rot, 0.25, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(0, -84), Vector2(14, -84),
		Vector2(18, -80), Vector2(18, 46),
		Vector2(20, 51), Vector2(20, 69),
		Vector2(17, 73), Vector2(0, 73),
	]), 18)

	k.mat(GUMMI, 0.08, 0.77)
	_zylinder(k, -78, 20, 16, 18, 2)
	k.mat(dunkelrot, 0.16, 0.63)
	_zylinder(k, -48, 19, 45, 18, 1.5)
	for y: float in [-65.0, -56.0, -47.0, -38.0, -29.0]:
		_ring(k, y, 19, 1.4, 16)

	# Helle, umlaufende Kennzeichnung der Brenndauer.
	k.mat(Color("e6d7b6"), 0.02, 0.76)
	_huelse(k, 17.5, 19, -14, 35, 20)
	k.mat(dunkelrot, 0.03, 0.68)
	_rundschrift(k, "90 S", 10, 19, 17)
	_rundschrift(k, "OST", 6, 19, 3)
	_rundschrift(k, "!", 8, 19, -7)

	# Reibzünder mit Sicherungskappe und Zugring.
	k.mat(STAHL_DUNKEL, 0.57, 0.51)
	_zylinder(k, 51, 22, 9, 18, 1.3)
	k.mat(rot, 0.22, 0.58)
	_zylinder(k, 67, 22, 23, 18, 2)
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, i * 30, 0))
		k.box(Vector3(3.2, 15, 3), 0.7, Vector3(0, 67, -21.7))
		k.pop()

	k.mat(Color("e08b55"), 0.18, 0.57)
	_zylinder(k, 79, 15, 5, 16, 1)
	k.mat(STAHL, 0.76, 0.41)
	k.box(Vector3(8, 10, 6), 1.5, Vector3(0, 84, 0))
	k.push(Vector3(0, 96, 0), Vector3(90, 0, 0))
	k.torus(12, 2, 16, 6)
	k.pop()

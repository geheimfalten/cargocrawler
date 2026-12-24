extends RefCounted

const BLECH := Color("a3a39a")
const GRAU := Color("8d8f89")
const STAHL := Color("5d7480")
const EISEN := Color("394852")
const KANTE := Color("29363c")
const METALL := Color("b8bfbb")
const GUMMI := Color("191e20")
const GUMMI_HELL := Color("303638")
const ROST := Color("7a5038")
const ORANGE := Color("ea7a26")
const STROM := Color("d9a92e")
const KUPFER := Color("b88750")
const CREME := Color("d9d4bb")


static func ids() -> PackedStringArray:
	return [
		"wr_lukendeckel",
		"wr_durchfuehrung",
		"wr_stecker"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"wr_lukendeckel":
			_lukendeckel(k)
		"wr_durchfuehrung":
			_durchfuehrung(k)
		"wr_stecker":
			_stecker(k)
	return k.recenter()


static func _kasten(k: MeshKit, farbe: Color, pos: Vector3, groesse: Vector3, fase := 0.003) -> void:
	k.mat(farbe, 0.42, 0.61).box(groesse, fase, pos)


static func _zylinder(k: MeshKit, farbe: Color, pos: Vector3, achse: Vector3, radius: float, hoehe: float, seiten := 12, fase := 0.002) -> void:
	k.mat(farbe, 0.68, 0.48)
	k.push_dir(pos, achse).cyl(radius, hoehe, seiten, fase).pop()


static func _achtkant(breite: float, hoehe: float, ecke: float) -> PackedVector2Array:
	var x := breite * 0.5
	var y := hoehe * 0.5
	return PackedVector2Array([
		Vector2(x, y - ecke),
		Vector2(x - ecke, y),
		Vector2(-x + ecke, y),
		Vector2(-x, y - ecke),
		Vector2(-x, -y + ecke),
		Vector2(-x + ecke, -y),
		Vector2(x - ecke, -y),
		Vector2(x, -y + ecke)
	])


static func _platte(k: MeshKit, farbe: Color, pos: Vector3, breite: float, hoehe: float, ecke: float, tiefe: float, fase: float) -> void:
	k.mat(farbe, 0.42, 0.63)
	k.push(pos).extrude(_achtkant(breite, hoehe, ecke), tiefe, fase).pop()


static func _falz(k: MeshKit, farbe: Color, aussen: float, innen: float, ecke: float, z: float, tiefe: float, metall: float) -> void:
	var innen_ecke := ecke - (aussen - innen) * 0.293
	k.mat(farbe, metall, 0.68)
	k.push(Vector3(0, 0, z))
	k.frame(
		_achtkant(aussen, aussen, ecke),
		_achtkant(innen, innen, innen_ecke),
		tiefe
	)
	k.pop()


# Eingepresste Schrift mit geschlossenen, im Schild verankerten Stegen.
# Die Spalten folgen derselben Schriftmatrix wie MeshKit.label().
static func _schrift(k: MeshKit, wort: String, mitte: Vector3, hoehe: float) -> void:
	var raster := hoehe / 7.0
	var breite := float(wort.length() * 6 - 1) * raster
	k.mat(CREME, 0.12, 0.74)
	k.push(mitte, Vector3(0, 180, 0))
	for i: int in wort.length():
		var code: String = MeshKit.FONT.get(wort[i], "")
		if code.is_empty():
			continue
		for spalte: int in 5:
			var bits := code.substr(spalte * 2, 2).hex_to_int()
			var zeile := 0
			while zeile < 7:
				if (bits & (1 << zeile)) == 0:
					zeile += 1
					continue
				var ende := zeile
				while ende < 6 and (bits & (1 << (ende + 1))) != 0:
					ende += 1
				var x := (float(i * 6 + spalte) + 0.5) * raster - breite * 0.5
				var y := (3.0 - float(zeile + ende) * 0.5) * raster
				var h := float(ende - zeile + 1) * raster
				k.box(Vector3(raster * 0.965, h, 0.004), 0.0, Vector3(x, y, 0))
				zeile = ende + 1
	k.pop()


static func _scharnier(k: MeshKit, y: float, alt: bool) -> void:
	k.push(Vector3(-0.434, y, 0))
	# Konisch auslaufendes Band mit zwei versetzten Befestigungen.
	var band := PackedVector2Array([
		Vector2(-0.010, -0.052),
		Vector2(0.048, -0.052),
		Vector2(0.157, -0.032),
		Vector2(0.174, -0.017),
		Vector2(0.174, 0.017),
		Vector2(0.157, 0.032),
		Vector2(0.048, 0.052),
		Vector2(-0.010, 0.052)
	])
	k.mat(STAHL, 0.59, 0.61)
	k.push(Vector3(0, 0, -0.017)).extrude(band, 0.034, 0.005).pop()
	_kasten(k, EISEN, Vector3(0.075, 0, -0.032), Vector3(0.102, 0.018, 0.012), 0.003)
	for s: float in [-1.0, 1.0]:
		_zylinder(k, ROST if alt and s < 0.0 else EISEN,
			Vector3(0, s * 0.042, -0.028), Vector3.UP, 0.022, 0.053, 12, 0.002)
	_zylinder(k, STAHL, Vector3(0, 0, -0.027), Vector3.UP, 0.021, 0.034, 12, 0.002)
	_zylinder(k, METALL, Vector3(0, 0, -0.028), Vector3.UP, 0.010, 0.151, 10, 0.001)
	for s: float in [-1.0, 1.0]:
		_zylinder(k, ROST if alt and s > 0.0 else METALL,
			Vector3(0, s * 0.070, -0.028), Vector3.UP, 0.014, 0.009, 10, 0.001)
		_zylinder(k, EISEN, Vector3(0.043, s * 0.027, -0.034),
			Vector3.FORWARD, 0.012, 0.012, 6, 0.0015)
	_zylinder(k, METALL, Vector3(0.144, 0, -0.034), Vector3.FORWARD, 0.012, 0.013, 6, 0.0015)
	k.pop()


static func _schnellverschluss(k: MeshKit, x: float, y: float, winkel: float, alt: bool) -> void:
	k.push(Vector3(x, y, 0))
	_zylinder(k, ROST if alt else KANTE, Vector3(0, 0, -0.014),
		Vector3.FORWARD, 0.043, 0.032, 16, 0.003)
	_zylinder(k, STAHL, Vector3(0, 0, -0.029),
		Vector3.FORWARD, 0.034, 0.014, 12, 0.002)
	_zylinder(k, METALL, Vector3(0, 0, -0.035),
		Vector3.FORWARD, 0.024, 0.012, 12, 0.002)
	k.push(Vector3(0, 0, -0.040), Vector3(0, 0, winkel))
	_kasten(k, KANTE, Vector3.ZERO, Vector3(0.034, 0.007, 0.005), 0.001)
	k.pop()
	# Rueckseitige Exzenternase und durchgehende Spindel.
	_zylinder(k, EISEN, Vector3(0, 0, 0.029), Vector3.BACK, 0.021, 0.035, 10, 0.002)
	var s := signf(y)
	_kasten(k, STAHL, Vector3(0, s * 0.022, 0.034), Vector3(0.036, 0.073, 0.030), 0.005)
	_zylinder(k, METALL, Vector3(0, 0, 0.044), Vector3.BACK, 0.012, 0.012, 6, 0.001)
	k.pop()


static func _klappgriff(k: MeshKit) -> void:
	k.push(Vector3(0.297, -0.010, 0))
	# Dunkle Griffmulde und Lagerbloecke.
	_platte(k, EISEN, Vector3(0, 0, -0.006), 0.153, 0.288, 0.025, 0.032, 0.006)
	_platte(k, KANTE, Vector3(0.005, 0, -0.011), 0.125, 0.243, 0.021, 0.030, 0.005)
	for s: float in [-1.0, 1.0]:
		_kasten(k, STAHL, Vector3(-0.045, s * 0.108, -0.027),
			Vector3(0.045, 0.047, 0.033), 0.006)
		_zylinder(k, METALL, Vector3(-0.045, s * 0.108, -0.035),
			Vector3.UP, 0.011, 0.060, 10, 0.0015)
		_zylinder(k, ORANGE, Vector3(-0.045, s * 0.096, -0.035),
			Vector3.UP, 0.014, 0.021, 10, 0.0015)
	var griff := PackedVector3Array([
		Vector3(-0.045, -0.096, -0.035),
		Vector3(0.027, -0.096, -0.037),
		Vector3(0.044, -0.090, -0.037),
		Vector3(0.052, -0.074, -0.037),
		Vector3(0.052, 0.074, -0.037),
		Vector3(0.044, 0.090, -0.037),
		Vector3(0.027, 0.096, -0.037),
		Vector3(-0.045, 0.096, -0.035)
	])
	k.mat(ORANGE, 0.36, 0.55).tube(griff, 0.011, 10)
	_zylinder(k, ORANGE, Vector3(0.052, 0, -0.037), Vector3.UP, 0.013, 0.132, 12, 0.002)
	for y: float in [-0.056, 0.056]:
		k.mat(GUMMI, 0.03, 0.82)
		k.push(Vector3(0.052, y, -0.037)).cyl(0.013, 0.008, 12, 0.001).pop()
	k.pop()


static func _lukendeckel(k: MeshKit) -> void:
	# Aussenmass 940 mm, passend zur 1000-mm-Oeffnung der Wartungsluke.
	_platte(k, GRAU, Vector3(0, 0, 0.008), 0.940, 0.940, 0.075, 0.036, 0.006)
	_falz(k, STAHL, 0.932, 0.838, 0.073, 0.011, 0.050, 0.56)
	_falz(k, GUMMI, 0.911, 0.863, 0.067, 0.032, 0.036, 0.02)
	_falz(k, EISEN, 0.853, 0.817, 0.050, 0.021, 0.038, 0.60)
	# Die aussen liegende Pressung bleibt hinter den Beschlaegen.
	_platte(k, BLECH, Vector3(0, 0, 0.001), 0.831, 0.831, 0.054, 0.038, 0.008)
	_platte(k, GRAU, Vector3(-0.050, -0.012, -0.004), 0.480, 0.522, 0.052, 0.034, 0.007)
	_platte(k, BLECH, Vector3(-0.050, -0.012, -0.007), 0.451, 0.493, 0.043, 0.032, 0.006)
	# Versteifungsrippen auf der Innenseite.
	for s: float in [-1.0, 1.0]:
		_platte(k, STAHL, Vector3(0, s * 0.250, 0.031),
			0.682, 0.062, 0.017, 0.034, 0.006)
		_platte(k, GRAU, Vector3(s * 0.249, 0, 0.030),
			0.058, 0.474, 0.015, 0.032, 0.005)
		_platte(k, GRAU, Vector3(-0.050, s * 0.137 - 0.012, -0.012),
			0.332, 0.044, 0.016, 0.030, 0.005)
	# Schriftleiste wie an der oberen Traverse des zugehoerigen Rahmens.
	_platte(k, KANTE, Vector3(-0.015, 0.304, -0.012), 0.426, 0.091, 0.013, 0.032, 0.004)
	_schrift(k, "WARTUNG", Vector3(-0.015, 0.304, -0.028), 0.055)
	for x: float in [-0.207, 0.177]:
		_zylinder(k, METALL, Vector3(x, 0.304, -0.028),
			Vector3.FORWARD, 0.007, 0.008, 8, 0.001)
	_scharnier(k, 0.203, false)
	_scharnier(k, -0.203, true)
	_klappgriff(k)
	_schnellverschluss(k, -0.323, 0.351, 0.0, false)
	_schnellverschluss(k, 0.323, 0.351, 0.0, false)
	_schnellverschluss(k, -0.323, -0.351, -12.0, true)
	_schnellverschluss(k, 0.323, -0.351, 0.0, false)
	# Ausgebrochene Lackkante mit freiliegender Oxidschicht.
	var rostkante := PackedVector2Array([
		Vector2(-0.212, -0.444),
		Vector2(-0.173, -0.453),
		Vector2(-0.136, -0.444),
		Vector2(-0.118, -0.447),
		Vector2(-0.080, -0.436),
		Vector2(-0.071, -0.425),
		Vector2(-0.102, -0.427),
		Vector2(-0.131, -0.422),
		Vector2(-0.152, -0.430),
		Vector2(-0.188, -0.428)
	])
	k.mat(ROST, 0.18, 0.91)
	k.push(Vector3(0, 0, -0.001)).extrude(rostkante, 0.032, 0.001).pop()
	# Kurzer alter Spannungsriss am unteren Scharnieransatz.
	k.mat(ROST, 0.20, 0.88)
	k.tube(PackedVector3Array([
		Vector3(-0.369, -0.245, -0.017),
		Vector3(-0.355, -0.267, -0.018),
		Vector3(-0.334, -0.274, -0.018),
		Vector3(-0.341, -0.290, -0.018),
		Vector3(-0.313, -0.303, -0.018)
	]), 0.004, 6, true, PackedFloat32Array([0.005, 0.004, 0.0035, 0.0025, 0.0015]))


static func _flansch(k: MeshKit, seite: float) -> void:
	# Lokales +Y zeigt jeweils vom Rohrstueck weg.
	k.push_dir(Vector3.ZERO, Vector3(0, 0, seite))
	k.mat(GRAU, 0.57, 0.63)
	k.lathe(PackedVector2Array([
		Vector2(0.147, 0.068),
		Vector2(0.161, 0.075),
		Vector2(0.171, 0.089),
		Vector2(0.211, 0.089),
		Vector2(0.220, 0.098),
		Vector2(0.220, 0.122),
		Vector2(0.214, 0.128),
		Vector2(0.125, 0.128),
		Vector2(0.119, 0.122),
		Vector2(0.119, 0.068),
		Vector2(0.147, 0.068)
	]), 32, 32.0)
	# Dichtlippe mit innen zurueckgesetzter Stirnflaeche.
	k.mat(GUMMI, 0.02, 0.83)
	k.lathe(PackedVector2Array([
		Vector2(0.145, 0.122),
		Vector2(0.148, 0.128),
		Vector2(0.148, 0.135),
		Vector2(0.144, 0.139),
		Vector2(0.119, 0.139),
		Vector2(0.114, 0.134),
		Vector2(0.114, 0.119),
		Vector2(0.145, 0.122)
	]), 32, 35.0)
	# Kleine Abstufung an der Dichtflaeche.
	k.mat(GUMMI_HELL, 0.04, 0.76)
	k.lathe(PackedVector2Array([
		Vector2(0.135, 0.136),
		Vector2(0.135, 0.141),
		Vector2(0.130, 0.143),
		Vector2(0.123, 0.143),
		Vector2(0.121, 0.136),
		Vector2(0.135, 0.136)
	]), 32)
	for i: int in 6:
		var winkel := TAU * float(i) / 6.0 + PI / 6.0
		var p := Vector3(cos(winkel) * 0.183, 0, sin(winkel) * 0.183)
		var oxidiert := (seite < 0.0 and i == 4) or (seite > 0.0 and i == 1)
		k.push(p, Vector3(0, float(i) * 17.0, 0))
		# Unterlegscheibe, Sechskant und sichtbares Gewindeende.
		_zylinder(k, ROST if oxidiert else EISEN,
			Vector3(0, 0.128, 0), Vector3.UP, 0.025, 0.010, 12, 0.0015)
		_zylinder(k, ROST if oxidiert else METALL,
			Vector3(0, 0.139, 0), Vector3.UP, 0.019, 0.016, 6, 0.002)
		_zylinder(k, EISEN, Vector3(0, 0.146, 0),
			Vector3.UP, 0.010, 0.008, 8, 0.001)
		k.pop()
	k.pop()


static func _durchfuehrung(k: MeshKit) -> void:
	# Bei 32 Seiten ist selbst der Inkreis des engsten Rings
	# mit 0.114 * cos(PI / 32) groesser als der freie Radius 0.11.
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	k.mat(STAHL, 0.61, 0.58)
	k.lathe(PackedVector2Array([
		Vector2(0.145, -0.111),
		Vector2(0.153, -0.096),
		Vector2(0.153, -0.073),
		Vector2(0.148, -0.057),
		Vector2(0.148, 0.057),
		Vector2(0.153, 0.073),
		Vector2(0.153, 0.096),
		Vector2(0.145, 0.111),
		Vector2(0.115, 0.111),
		Vector2(0.115, -0.111),
		Vector2(0.145, -0.111)
	]), 32)
	# Zwei umlaufende Schweisswülste an den Flanschhaelsen.
	for s: float in [-1.0, 1.0]:
		k.mat(ROST if s < 0.0 else EISEN, 0.44, 0.78)
		k.push(Vector3(0, s * 0.070, 0)).torus(0.151, 0.006, 24, 6).pop()
	k.pop()
	_flansch(k, -1.0)
	_flansch(k, 1.0)


static func _knickschutz(k: MeshKit) -> void:
	# Durchgehender Gummikern mit angeformten, anwachsenden Rippen.
	k.mat(GUMMI, 0.025, 0.84)
	var profil := PackedVector2Array([
		Vector2(0, -0.170),
		Vector2(0.034, -0.170),
		Vector2(0.039, -0.165),
		Vector2(0.039, -0.151)
	])
	for i: int in 5:
		var y := -0.151 + float(i) * 0.019
		var r := 0.039 + float(i) * 0.006
		profil.push_back(Vector2(r + 0.009, y + 0.003))
		profil.push_back(Vector2(r + 0.011, y + 0.006))
		profil.push_back(Vector2(r + 0.011, y + 0.011))
		profil.push_back(Vector2(r + 0.005, y + 0.014))
		profil.push_back(Vector2(r + 0.006, y + 0.019))
	profil.push_back(Vector2(0.074, -0.048))
	profil.push_back(Vector2(0.074, -0.031))
	profil.push_back(Vector2(0, -0.031))
	k.lathe(profil, 16, 32.0)
	# Eingegossener Ansatz des Kabelmantels.
	k.mat(GUMMI_HELL, 0.04, 0.72)
	k.push(Vector3(0, -0.157, 0)).cyl(0.041, 0.010, 16, 0.002).pop()


static func _kontakt(k: MeshKit, x: float, z: float, lang: bool) -> void:
	k.push(Vector3(x, 0, z))
	k.mat(GUMMI_HELL, 0.05, 0.76)
	k.push(Vector3(0, 0.111, 0)).cyl(0.017, 0.020, 12, 0.002).pop()
	var ende := 0.170 if lang else 0.161
	k.mat(KUPFER, 0.82, 0.37)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.114),
		Vector2(0.011, 0.114),
		Vector2(0.011, 0.124),
		Vector2(0.009, 0.128),
		Vector2(0.009, ende - 0.005),
		Vector2(0.006, ende),
		Vector2(0, ende)
	]), 12, 32.0)
	k.pop()


static func _stecker(k: MeshKit) -> void:
	# Alle Drehprofile verwenden lokal Y als Laengsachse.
	k.push_dir(Vector3.ZERO, Vector3.BACK)
	_knickschutz(k)
	# Verschraubung der Zugentlastung.
	k.mat(EISEN, 0.63, 0.56)
	k.push(Vector3(0, -0.039, 0)).cyl(0.083, 0.035, 12, 0.004).pop()
	k.mat(ROST, 0.28, 0.84)
	k.push(Vector3(0, -0.050, 0)).torus(0.079, 0.004, 16, 6).pop()
	# Abgesetzter Gusskoerper.
	k.mat(STAHL, 0.55, 0.60)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.035),
		Vector2(0.078, -0.035),
		Vector2(0.092, -0.020),
		Vector2(0.096, -0.008),
		Vector2(0.096, 0.031),
		Vector2(0.088, 0.041),
		Vector2(0.088, 0.098),
		Vector2(0.082, 0.106),
		Vector2(0, 0.106)
	]), 20, 35.0)
	# Vier flache, angegossene Griffrippen.
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, float(i) * 90.0, 0))
		_kasten(k, GRAU, Vector3(0.094, 0.004, 0),
			Vector3(0.016, 0.052, 0.029), 0.004)
		k.pop()
	# Gummifuge zwischen Gehaeuse und drehbarer Ueberwurfmutter.
	k.mat(GUMMI, 0.02, 0.79)
	k.push(Vector3(0, 0.029, 0)).cyl(0.103, 0.014, 20, 0.002).pop()
	# Zwoelfkant mit exakt 240 mm maximalem Durchmesser.
	k.mat(GRAU, 0.67, 0.51)
	k.lathe(PackedVector2Array([
		Vector2(0.108, 0.031),
		Vector2(0.120, 0.040),
		Vector2(0.120, 0.074),
		Vector2(0.112, 0.082),
		Vector2(0.105, 0.082),
		Vector2(0.105, 0.098),
		Vector2(0.099, 0.104),
		Vector2(0.081, 0.104),
		Vector2(0.081, 0.031),
		Vector2(0.108, 0.031)
	]), 12, 12.0)
	# Gelber Kennring fuer den Stromanschluss.
	k.mat(STROM, 0.24, 0.59)
	k.lathe(PackedVector2Array([
		Vector2(0.108, 0.078),
		Vector2(0.113, 0.082),
		Vector2(0.113, 0.094),
		Vector2(0.109, 0.098),
		Vector2(0.098, 0.098),
		Vector2(0.098, 0.078),
		Vector2(0.108, 0.078)
	]), 24, 32.0)
	# Schutzkragen und isolierender Kontakttraeger.
	k.mat(EISEN, 0.65, 0.52)
	k.lathe(PackedVector2Array([
		Vector2(0.094, 0.095),
		Vector2(0.096, 0.102),
		Vector2(0.096, 0.143),
		Vector2(0.092, 0.149),
		Vector2(0.081, 0.149),
		Vector2(0.078, 0.145),
		Vector2(0.078, 0.095),
		Vector2(0.094, 0.095)
	]), 24, 32.0)
	k.mat(GUMMI, 0.03, 0.80)
	k.push(Vector3(0, 0.101, 0)).cyl(0.080, 0.018, 24, 0.002).pop()
	# Asymmetrische Fuehrungsnase verhindert verdrehtes Einstecken.
	_kasten(k, METALL, Vector3(0, 0.124, -0.077),
		Vector3(0.023, 0.044, 0.018), 0.003)
	# Vier Leistungskontakte und voreilender mittlerer Schutzkontakt.
	for x: float in [-0.032, 0.032]:
		for z: float in [-0.032, 0.032]:
			_kontakt(k, x, z, false)
	_kontakt(k, 0.0, 0.0, true)
	k.pop()

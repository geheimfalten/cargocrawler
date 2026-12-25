extends RefCounted
## Module und Leitungsbauteile nach KONZEPT_MODULE.md. Jeder Anschluss steht mit Lage und Richtung in data/module.json.
## Vorderseite -Z, Rueckwand +Z. Alle Koerper sind geschlossen und mindestens 2 cm dick, damit jeder Schnitt eine Schnittflaeche hat.

const STAHL := Color("5d7480")
const EISEN := Color("39444a")
const GRAU := Color("8d8f89")
const LACK := Color("a3a39a")
const GRUEN := Color("4f6b5a")
const ROST := Color("7a5038")
const GUMMI := Color("1d2225")
const BLANK := Color("aab0ac")
const ORANGE := Color("ea7a26")
const STROM := Color("d9a92e")
const SPRIT := Color("c03a30")
const WASSER := Color("2f7fb5")
const DATEN := Color("3f4a50")
const CREME := Color("d8d2bd")
const U := Vector3.UP
const F := Vector3.FORWARD
const X := Vector3.RIGHT


static func ids() -> PackedStringArray:
	return ["rt_steuercomputer", "rt_verwaltung", "rt_druckregler", "rt_verzweiger_sprit", "rt_verzweiger_wasser", "rt_dose", "rt_tormotor",
		"rt_paneel_kabel", "rt_paneel_sprit", "rt_paneel_wasser", "rt_paneel_kabel_r", "rt_paneel_sprit_r", "rt_paneel_wasser_r", "rt_verschluss", "rt_gitterrost"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"rt_steuercomputer": _steuercomputer(k)
		"rt_verwaltung": _verwaltung(k)
		"rt_druckregler": _druckregler(k)
		"rt_verzweiger_sprit": _verzweiger(k, SPRIT)
		"rt_verzweiger_wasser": _verzweiger(k, WASSER)
		"rt_dose": _dose(k)
		"rt_tormotor": _tormotor(k)
		"rt_paneel_kabel": _paneel(k, STROM, "K")
		"rt_paneel_sprit": _paneel(k, SPRIT, "T")
		"rt_paneel_wasser": _paneel(k, WASSER, "W")
		"rt_paneel_kabel_r": _paneel(k, STROM, "K", -1.0)
		"rt_paneel_sprit_r": _paneel(k, SPRIT, "T", -1.0)
		"rt_paneel_wasser_r": _paneel(k, WASSER, "W", -1.0)
		"rt_verschluss": _verschluss(k)
		"rt_gitterrost": _gitterrost(k)
	return k.recenter()


static func _b(k: MeshKit, c: Color, p: Vector3, size: Vector3, fase := 0.008, metall := 0.4, rau := 0.55) -> void:
	k.mat(c, metall, rau).box(size, fase, p)


static func _c(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r: float, h: float, n := 18, fase := 0.005) -> void:
	k.mat(c, 0.45, 0.5).push_dir(p, achse).cyl(r, h, n, fase).pop()


static func _schrift(k: MeshKit, p: Vector3, text: String, h: float, c := CREME) -> void:
	k.mat(c, 0.0, 0.7).push(p, Vector3(0, 180, 0)).label(text, h).pop()


## Stopfbuchse, in die ein Kabelstecker greift. Oberkante bei p.
static func _buchse(k: MeshKit, p: Vector3, achse: Vector3) -> void:
	var a := achse.normalized()
	_c(k, EISEN, p - a * 0.05, a, 0.062, 0.06, 8)
	_c(k, STROM, p - a * 0.028, a, 0.052, 0.03, 16, 0.002)
	_c(k, GUMMI, p - a * 0.015, a, 0.044, 0.03, 16, 0.002)


## Rohrflansch mit sechs Bolzen. Dichtflaeche bei p.
static func _flansch(k: MeshKit, c: Color, p: Vector3, achse: Vector3, r := 0.15) -> void:
	var a := achse.normalized()
	_c(k, EISEN, p - a * 0.03, a, r, 0.05, 20)
	_c(k, c, p - a * 0.012, a, r * 0.72, 0.024, 20, 0.002)
	k.push_dir(p - a * 0.004, a)
	for i in 6:
		var w := TAU * i / 6.0
		k.mat(BLANK, 0.8, 0.35).bolt(Vector3(cos(w), 0, sin(w)) * r * 0.85, U, r * 0.075)
	k.pop()


static func _schirm(k: MeshKit, p: Vector3, w: float, h: float, neigung: float, bild: int) -> void:
	k.push(p, Vector3(neigung, 0, 0))
	_b(k, EISEN, Vector3.ZERO, Vector3(w, h, 0.09), 0.016)
	k.mat(Color("0d2a24"), 0.1, 0.2, 0.25).box(Vector3(w - 0.09, h - 0.09, 0.03), 0.006, Vector3(0, 0, -0.04))
	k.mat(Color("7fe6b4"), 0.0, 0.3, 0.9)
	var iw := w - 0.16
	if bild == 0: # Zeilen einer Datenbank
		for z in 6:
			var l := iw * [0.8, 0.55, 0.92, 0.4, 0.7, 0.62][z] as float
			k.box(Vector3(l, 0.016, 0.012), 0.0, Vector3((iw - l) * 0.5, (2.5 - z) * (h - 0.16) / 6.0, -0.055))
	else: # Schubbalken und Lagekreuz
		for z in 5:
			var l := (h - 0.18) * [0.7, 0.9, 0.5, 0.8, 0.65][z] as float
			k.box(Vector3(0.03, l, 0.012), 0.0, Vector3(iw * 0.5 - z * 0.06, (l - h) * 0.5 + 0.09, -0.055))
		k.box(Vector3(iw * 0.4, 0.01, 0.012), 0.0, Vector3(-iw * 0.25, 0, -0.055))
		k.box(Vector3(0.01, h * 0.5, 0.012), 0.0, Vector3(-iw * 0.25, 0, -0.055))
	k.pop()


# 1.2 x 1.9 x 0.7: Schrank mit schraegem Bedienpult. Kabel oben.
static func _steuercomputer(k: MeshKit) -> void:
	_b(k, EISEN, Vector3(0, -0.9, 0.02), Vector3(1.2, 0.1, 0.66), 0.014)
	_b(k, STAHL, Vector3(0, -0.36, 0.06), Vector3(1.14, 1.0, 0.56), 0.02)
	_b(k, GRUEN, Vector3(0, 0.5, 0.2), Vector3(1.14, 0.78, 0.28), 0.02)
	_b(k, STAHL, Vector3(0, 0.86, 0.14), Vector3(1.2, 0.09, 0.42), 0.016)
	for s: float in [-1.0, 1.0]:
		_b(k, LACK, Vector3(s * 0.57, 0.0, 0.05), Vector3(0.05, 1.72, 0.58), 0.012)
		for y: float in [-0.62, -0.2]:
			k.mat(BLANK, 0.8, 0.35).bolt(Vector3(s * 0.57, y, -0.24), F, 0.016)
	_schirm(k, Vector3(-0.22, 0.49, 0.04), 0.62, 0.46, 0.0, 1)
	_schirm(k, Vector3(0.33, 0.56, 0.04), 0.36, 0.32, 0.0, 0)
	k.push(Vector3(0, 0.13, -0.16), Vector3(-24, 0, 0)) # Bedienflaeche
	_b(k, EISEN, Vector3.ZERO, Vector3(1.08, 0.08, 0.38), 0.014)
	for r in 3:
		for c in 7:
			_b(k, CREME if (r + c) % 5 else ORANGE, Vector3(-0.4 + c * 0.075, 0.05, -0.1 + r * 0.085), Vector3(0.052, 0.035, 0.052), 0.008, 0.05)
	for c in 3: # Schubregler
		_b(k, GUMMI, Vector3(0.2 + c * 0.11, 0.043, 0.0), Vector3(0.035, 0.02, 0.26), 0.003)
		_b(k, SPRIT, Vector3(0.2 + c * 0.11, 0.08, 0.07 - c * 0.06), Vector3(0.06, 0.075, 0.04), 0.01)
	k.pop()
	_b(k, LACK, Vector3(0, -0.42, -0.235), Vector3(1.0, 0.72, 0.03), 0.01)
	for z in 6:
		_b(k, GUMMI, Vector3(-0.2, -0.62 + z * 0.05, -0.252), Vector3(0.44, 0.02, 0.02), 0.002)
	_schrift(k, Vector3(0.2, -0.2, -0.2515), "STEUER", 0.085, EISEN)
	_b(k, ORANGE, Vector3(0.38, -0.46, -0.27), Vector3(0.05, 0.2, 0.06), 0.012)
	for x: float in [-0.36, -0.12, 0.12, 0.36]:
		_buchse(k, Vector3(x, 0.97, 0.16), U)


# 1.6 x 2.0 x 0.7: Archivschrank mit Karteischueben, Bandspulen und Lesegeraet. Kabel oben.
static func _verwaltung(k: MeshKit) -> void:
	_b(k, EISEN, Vector3(0, -0.93, 0.02), Vector3(1.6, 0.12, 0.66), 0.014)
	_b(k, LACK, Vector3(0, 0.0, 0.17), Vector3(1.54, 1.8, 0.34), 0.02)
	_b(k, LACK, Vector3(-0.42, 0.0, -0.12), Vector3(0.7, 1.8, 0.4), 0.02)
	_b(k, STAHL, Vector3(0, 0.89, 0.02), Vector3(1.6, 0.08, 0.66), 0.014)
	for z in 8: # Karteischuebe mit Griff und Schild, einer steht offen
		var auf := 0.14 if z == 4 else 0.0
		var y := -0.76 + z * 0.198
		_b(k, GRAU if z % 3 else GRUEN, Vector3(-0.42, y, -0.33 - auf * 0.5), Vector3(0.63, 0.178, 0.05 + auf), 0.008)
		_b(k, CREME, Vector3(-0.52, y + 0.03, -0.36 - auf), Vector3(0.24, 0.06, 0.025), 0.003, 0.0)
		_b(k, EISEN, Vector3(-0.27, y, -0.38 - auf), Vector3(0.15, 0.03, 0.05), 0.008)
	for x: float in [0.17, 0.55]: # zwei Bandspulen
		_c(k, EISEN, Vector3(x, 0.6, -0.02), F, 0.175, 0.08, 28)
		_c(k, ROST, Vector3(x, 0.6, -0.05), F, 0.14, 0.06, 28)
		_c(k, BLANK, Vector3(x, 0.6, -0.08), F, 0.045, 0.05, 6)
		for i in 3:
			k.push(Vector3(x, 0.6, -0.085), Vector3(0, 0, i * 60))
			_b(k, BLANK, Vector3.ZERO, Vector3(0.3, 0.022, 0.024), 0.003)
			k.pop()
	_schirm(k, Vector3(0.36, 0.14, -0.06), 0.66, 0.46, -8.0, 0)
	_b(k, STAHL, Vector3(0.36, -0.21, -0.14), Vector3(0.72, 0.07, 0.36), 0.012)
	for r in 3:
		for c in 9:
			_b(k, CREME, Vector3(0.09 + c * 0.062, -0.165, -0.25 + r * 0.07), Vector3(0.044, 0.035, 0.05), 0.007, 0.05)
	_b(k, STAHL, Vector3(0.36, -0.6, -0.03), Vector3(0.7, 0.6, 0.1), 0.012)
	_schrift(k, Vector3(0.36, -0.42, -0.0815), "ARCHIV", 0.09, CREME)
	_b(k, GUMMI, Vector3(0.36, -0.62, -0.08), Vector3(0.4, 0.05, 0.03), 0.004) # Ausgabeschlitz mit Papier
	_b(k, CREME, Vector3(0.36, -0.69, -0.105), Vector3(0.3, 0.13, 0.022), 0.003, 0.0)
	for x: float in [-0.5, 0.0, 0.5]:
		_buchse(k, Vector3(x, 0.99, 0.12), U)


# 0.9 x 0.75 x 0.5: Durchgang entlang X, oben Federdom und Druckuhr.
static func _druckregler(k: MeshKit) -> void:
	_c(k, SPRIT, Vector3.ZERO, X, 0.115, 0.84, 20)
	_b(k, STAHL, Vector3(0, 0, 0), Vector3(0.34, 0.32, 0.34), 0.04)
	_c(k, EISEN, Vector3(0, 0.18, 0), U, 0.2, 0.06, 24)
	k.mat(SPRIT, 0.4, 0.5).push(Vector3(0, 0.2, 0)).lathe(PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0), Vector2(0.16, 0.06), Vector2(0.1, 0.14), Vector2(0.075, 0.19), Vector2(0, 0.19)]), 24).pop()
	_c(k, BLANK, Vector3(0, 0.41, 0), U, 0.028, 0.08, 10)
	_c(k, ORANGE, Vector3(0, 0.455, 0), U, 0.08, 0.035, 8)
	for i in 8:
		var w := TAU * i / 8.0
		k.mat(BLANK, 0.8, 0.35).bolt(Vector3(cos(w) * 0.178, 0.21, sin(w) * 0.178), U, 0.013)
	_c(k, BLANK, Vector3(0.2, 0.0, -0.13), F, 0.024, 0.16, 10)
	_c(k, EISEN, Vector3(0.2, 0.0, -0.21), F, 0.11, 0.05, 24)
	_c(k, CREME, Vector3(0.2, 0.0, -0.232), F, 0.093, 0.022, 24, 0.002)
	k.push(Vector3(0.2, 0.0, -0.246), Vector3(0, 0, 35))
	_b(k, SPRIT, Vector3(0, 0.03, 0), Vector3(0.014, 0.08, 0.02), 0.002)
	k.pop()
	_b(k, STAHL, Vector3(0, -0.22, 0.02), Vector3(0.46, 0.12, 0.42), 0.014)
	for s: float in [-1.0, 1.0]:
		_flansch(k, SPRIT, X * s * 0.45, X * s)


# 0.7 x 0.7 x 0.7: Gussblock mit sechs Abgaengen. Nicht belegte tragen im Spiel eine Blindkappe.
static func _verzweiger(k: MeshKit, c: Color) -> void:
	k.mat(STAHL, 0.5, 0.5).sphere(0.2, 24, 14)
	_b(k, c, Vector3.ZERO, Vector3(0.27, 0.27, 0.27), 0.03)
	for a: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]:
		_c(k, c, a * 0.22, a, 0.09, 0.2, 18)
		_c(k, STAHL, a * 0.16, a, 0.115, 0.06, 18)
		_flansch(k, c, a * 0.35, a, 0.14)


# 0.5 x 0.5 x 0.24: Abzweigdose mit vier Buchsen, Rueckwand +Z.
static func _dose(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, 0, 0.04), Vector3(0.36, 0.36, 0.16), 0.025)
	_b(k, LACK, Vector3(0, 0, -0.035), Vector3(0.32, 0.32, 0.08), 0.016)
	_b(k, STROM, Vector3(0, 0.05, -0.063), Vector3(0.22, 0.05, 0.05), 0.003)
	_b(k, EISEN, Vector3(0, 0, 0.1), Vector3(0.44, 0.16, 0.05), 0.006)
	k.mat(Color("8ff0b0"), 0.0, 0.3, 0.9).box(Vector3(0.03, 0.03, 0.05), 0.004, Vector3(0.09, -0.07, -0.065))
	for x: float in [-0.13, 0.13]:
		for y: float in [-0.13, 0.13]:
			k.mat(BLANK, 0.8, 0.35).bolt(Vector3(x, y, -0.075), F, 0.012)
	for a: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN]:
		_buchse(k, a * 0.25 + Vector3(0, 0, 0.04), a)


# 0.8 x 0.7 x 0.5: Getriebemotor am Torrahmen. Kabel oben.
static func _tormotor(k: MeshKit) -> void:
	_b(k, STAHL, Vector3(0, 0, 0.21), Vector3(0.8, 0.6, 0.06), 0.012)
	_c(k, GRUEN, Vector3(-0.1, 0, 0.02), X, 0.2, 0.46, 26)
	for z in 9:
		_c(k, EISEN, Vector3(-0.28 + z * 0.045, 0, 0.02), X, 0.218, 0.021, 26, 0.002)
	_b(k, STAHL, Vector3(0.24, 0, 0.0), Vector3(0.2, 0.42, 0.42), 0.03)
	_c(k, BLANK, Vector3(0.24, 0, -0.22), F, 0.05, 0.1, 12)
	k.mat(EISEN, 0.6, 0.5).push(Vector3(0.24, 0, -0.235), Vector3.ZERO).extrude(MeshKit.gear_outline(0.13, 0.1, 14), 0.05, 0.003).pop()
	_b(k, LACK, Vector3(-0.1, 0.24, 0.05), Vector3(0.26, 0.12, 0.2), 0.012)
	_buchse(k, Vector3(-0.1, 0.36, 0.05), U)
	_schrift(k, Vector3(-0.1, 0.24, -0.0515), "TOR", 0.07, EISEN)


# 1.5 x 0.5 x 0.05: loesbares Paneel. Der Streifen nennt die Leitung dahinter, der Pfeil die Richtung (+X, bei _r andersherum).
static func _paneel(k: MeshKit, c: Color, art: String, zu := 1.0) -> void:
	_b(k, LACK, Vector3.ZERO, Vector3(1.48, 0.5, 0.03), 0.008, 0.3, 0.6)
	_b(k, GRAU, Vector3(0, -0.06, -0.0085), Vector3(1.2, 0.26, 0.039), 0.006, 0.3, 0.6)
	_b(k, c, Vector3(-0.06 * zu, 0.15, -0.008), Vector3(1.0, 0.055, 0.037), 0.003, 0.05)
	k.mat(c, 0.05, 0.6).push(Vector3(0.52 * zu, 0.15, -0.0085)).extrude(PackedVector2Array([Vector2(-0.07 * zu, -0.06), Vector2(0.09 * zu, 0), Vector2(-0.07 * zu, 0.06)]), 0.039, 0.002).pop()
	_schrift(k, Vector3(0.35, -0.06, -0.0285), art, 0.12, EISEN)
	for s in 4: # Lueftungsschlitze
		_b(k, GUMMI, Vector3(-0.32, -0.125 + s * 0.045, -0.0185), Vector3(0.36, 0.016, 0.03), 0.002)
	for x: float in [-0.68, 0.68]: # Mulden der Schnellverschluesse
		for y: float in [-0.19, 0.19]:
			_c(k, EISEN, Vector3(x, y, -0.005), F, 0.04, 0.034, 16, 0.002)


# 0.09 x 0.09 x 0.1: Schnellverschluss, haelt ein Paneel an der Schiene.
static func _verschluss(k: MeshKit) -> void:
	_c(k, BLANK, Vector3(0, 0, 0.0), F, 0.017, 0.1, 10, 0.002)
	_c(k, EISEN, Vector3(0, 0, -0.03), F, 0.032, 0.02, 16, 0.002)
	_b(k, ORANGE, Vector3(0, 0, -0.046), Vector3(0.085, 0.022, 0.022), 0.005)
	_c(k, EISEN, Vector3(0, 0, 0.036), F, 0.03, 0.024, 8, 0.002)


# 1.6 x 0.05 x 0.7: Laufrost fuer das Arbeitsgeruest.
static func _gitterrost(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_b(k, STAHL, Vector3(0, 0, s * 0.335), Vector3(1.6, 0.05, 0.03), 0.005)
		_b(k, STAHL, Vector3(s * 0.785, 0, 0), Vector3(0.03, 0.05, 0.66), 0.005)
	for i in 6:
		_b(k, GRAU, Vector3(0, 0.0, -0.24 + i * 0.096), Vector3(1.56, 0.036, 0.022), 0.003)
	for i in 9:
		_b(k, ROST if i == 5 else GRAU, Vector3(-0.64 + i * 0.16, -0.004, 0), Vector3(0.022, 0.03, 0.65), 0.003)

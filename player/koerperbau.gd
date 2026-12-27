class_name Koerperbau
extends RefCounted
## Die Masse eines Koerpers. Der Controller kennt keine festen Laengen mehr, er leitet alles hiervon ab:
## Reichweite, Stand, Haltwahl, Kollision, Kraft, Tragen, Schneiden, Kamera, Schwanz.
## Die Vorgaben hier sind der erwachsene Marder. Andere Figuren bringen ihre Masse als bau() in ihrer Modelldatei mit.
##
## Abgeleitete Massstaebe, 1.0 = Marder:
##   g_arm, g_bein  Laenge der Glieder      stand   Hoehe ueber der Flaeche (Mittel der Glieder)
##   rumpf          Laenge des Rumpfs       dicke   Umfang          kopf_g  Kopf

const ARM := 0.68                 ## Arm des Marders, oben und unten zusammen
const BEIN := 0.76

var name := "Schiffsmarder"
var marder := true                ## Modelle des Marders: feste Stellen fuer Fell, Hals und Schwanzmuster
var kg_brust := 34.0
var kg_becken := 26.0
var kg := 60.0
var abstand := 0.47
var gelenk := 0.245               ## Taille, von der Brustmitte aus
var brust := Vector2(0.165, 0.5)  ## Halbmesser, Laenge
var becken := Vector2(0.145, 0.42)
var schulter := Vector3(0.155, -0.03, -0.1)
var huefte := Vector3(0.115, -0.03, 0.05)
var arm := Vector2(0.34, 0.34)
var bein := Vector2(0.38, 0.38)
var dick_oben := [0.054, 0.068]
var dick_unten := [0.042, 0.048]
var sohle := [0.036, 0.036]
var hals := Vector3(0, 0.035, -0.235)
var kopf := 0.14                  ## Halsansatz bis Kopfursprung
var kopf_r := 0.12
var kopf_kugel := Vector3(0, 0.05, -0.4)
var schnauze := 0.37
var ohr := Vector3(0.063, 0.068, 0.012)
var ohr_kippen := 0.42
var auge := Vector3(0.05, 0.026, -0.094)
var auge_dreh := 0.419
var lid_auf := 1.047
var auge_r := 0.022
var buckel: Array = []            ## [Mitte in der Brust, Halbmesser]: was fest auf dem Ruecken sitzt und anstoesst
var ruecken := Vector3(0, 0.27, 0.1) ## hier sitzt der Beutel, in der Brust
var schwanz_an := Vector3(0, 0.045, 0.2)
var schwanz_laenge := 1.0
var schwanz_dicke: Array = []     ## leer: Form des Marders
var schwanz_farben: Array = []
var haar := 0.03                  ## Haarlaenge am Schwanz
var duese := Vector3(0.092, 0.178, 0.17)
var schneider := Vector3(0, -0.336, 0.066)
# Wesen
var tempo := 1.0
var kraft := 1.0
var haftung := 1.0
var wendig := 1.0
var gehoer := 0.0                ## m: so weit hoert er wertvolle Teile, auch durch Waende
var greiffeld := 0.0             ## m: so weit traegt ein Feld ueber die Pfoten hinaus, sie finden auch in der Luft Halt
# Abgeleitet
var g_arm := 1.0
var g_bein := 1.0
var stand := 1.0
var rumpf := 1.0
var dicke := 1.0
var kopf_g := 1.0
var traegheit := 1.0              ## Drehtraegheit, fuer die Federn der Taille
var bremsweg := Vector2(0.62, 0.82) ## Abstand Brust zu Wand, bei dem er stehen muss: frei, in der Enge
var vorsicht := 1.0               ## Anteil der Bremskraft, mit dem er rechnet: kurze Beine federn wenig ab
var schlupf := 0.23               ## Halbmesser, mit dem er nach Oeffnungen tastet
var klebt := false                ## Schneckenfuss: nahe an einer Flaeche zerren Sog und Schwerkraft kaum an ihm
var gross := 1.0                  ## Gesamteindruck, fuer die Kamera


static func aus(d: Dictionary) -> Koerperbau:
	var b := Koerperbau.new()
	if d.is_empty():
		return b
	b.marder = false
	b.name = d.get("name", "?")
	b.kg = clampf(_z(d, "kg", 60.0), 4.0, 140.0)
	b.abstand = clampf(_z(d, "abstand", 0.47), 0.12, 0.9)
	b.brust = _paar(d, "brust", b.brust)
	b.becken = _paar(d, "becken", b.becken)
	for q: String in ["brust", "becken"]: # eine Kapsel ist mindestens so lang wie dick
		var v: Vector2 = b.get(q)
		b.set(q, Vector2(clampf(v.x, 0.04, 0.3), maxf(v.y, v.x * 2.0 + 0.002)))
	b.schulter = d.get("schulter", b.schulter)
	b.huefte = d.get("huefte", b.huefte)
	b.schulter.x = absf(b.schulter.x)
	b.huefte.x = absf(b.huefte.x)
	b.arm = _paar(d, "arm", b.arm).max(Vector2(0.05, 0.05))
	b.bein = _paar(d, "bein", b.bein).max(Vector2(0.05, 0.05))
	var dick := _paar(d, "dick", Vector2(0.047, 0.057))
	b.dick_oben = [dick.x * 1.12, dick.y * 1.15]
	b.dick_unten = [dick.x * 0.88, dick.y * 0.85]
	var so := _paar(d, "sohle", Vector2(0.036, 0.036))
	b.sohle = [so.x, so.y]
	b.hals = d.get("hals", b.hals)
	b.kopf = _z(d, "kopf", b.kopf)
	b.kopf_r = clampf(_z(d, "kopf_r", b.kopf_r), 0.03, 0.4)
	b.schnauze = maxf(_z(d, "schnauze", b.schnauze), b.kopf)
	b.kopf_kugel = b.hals + Vector3(0, 0.0, -b.kopf)
	b.ohr = d.get("ohr", b.ohr)
	b.ohr_kippen = deg_to_rad(_z(d, "ohr_kippen", 24.0))
	b.auge = d.get("auge", b.auge)
	b.auge_dreh = deg_to_rad(_z(d, "auge_dreh", 24.0))
	b.lid_auf = deg_to_rad(_z(d, "lid_auf", 60.0))
	var s: Dictionary = d.get("schwanz", {})
	b.schwanz_an = s.get("an", Vector3(0, 0, b.becken.y * 0.45))
	b.schwanz_laenge = clampf(_z(s, "laenge", 0.5), 0.05, 2.0)
	b.schwanz_dicke = s.get("dicke", [0.03, 0.03, 0.02, 0.0])
	b.schwanz_farben = s.get("farben", [])
	b.haar = clampf(_z(s, "haar", 0.0), 0.0, 0.06)
	b.duese = d.get("duese", b.duese)
	b.buckel = d.get("buckel", [])
	b.ruecken = d.get("ruecken", Vector3(0, b.brust.x + 0.09, 0.06))
	b.schneider = d.get("schneider", b.schneider)
	var w: Dictionary = d.get("wesen", {})
	b.tempo = clampf(_z(w, "tempo", 1.0), 0.4, 1.6)
	b.kraft = clampf(_z(w, "kraft", 1.0), 0.3, 1.8)
	b.haftung = clampf(_z(w, "haftung", 1.0), 0.4, 2.5)
	b.wendig = clampf(_z(w, "wendig", 1.0), 0.4, 1.8)
	b.gehoer = clampf(_z(w, "gehoer", 0.0), 0.0, 20.0)
	b.greiffeld = 0.0 if OS.get_cmdline_user_args().has("ohnefeld") else clampf(_z(w, "greiffeld", 0.0), 0.0, 1.5)
	b._ableiten()
	return b


## Gewicht nach Rauminhalt verteilen, Taille dorthin, wo sich die beiden Kapseln treffen.
func _ableiten() -> void:
	var vb := brust.x * brust.x * brust.y
	var vp := becken.x * becken.x * becken.y
	kg_brust = kg * clampf(vb / (vb + vp), 0.4, 0.65)
	kg_becken = kg - kg_brust
	gelenk = clampf(abstand * brust.y / (brust.y + becken.y), abstand * 0.3, abstand * 0.7)
	g_arm = (arm.x + arm.y) / ARM
	g_bein = (bein.x + bein.y) / BEIN
	rumpf = abstand / 0.47
	dicke = brust.x / 0.165
	kopf_g = kopf_r / 0.12
	# Stand: so hoch, wie es beide Paare bequem schaffen, und nie so tief, dass der Bauch schleift
	stand = lerpf(minf(g_arm, g_bein), (g_arm + g_bein) * 0.5, 0.35)
	stand = maxf(stand, (maxf(brust.x, becken.x) + 0.04) / 0.4)
	traegheit = kg * abstand * abstand / (60.0 * 0.47 * 0.47)
	# Beine oder Kopf, je nachdem, was weiter vorsteht
	vorsicht = clampf(stand, 0.45, 1.0)
	var vor := schnauze - hals.z
	schlupf = maxf(maxf(brust.x, becken.x), kopf_r) + 0.02
	klebt = haftung > 1.3
	bremsweg = Vector2(maxf(0.62 * stand, vor + 0.03), maxf(0.82 * stand, vor + 0.12))
	gross = clampf((abstand + brust.y * 0.5 + becken.y * 0.5) / 0.93, 0.35, 1.3)


## Durch so eine Oeffnung passt er gerade noch.
func durchmesser() -> float:
	var d := maxf(brust.x, becken.x) * 2.0
	if buckel.size() == 2:
		d = maxf(d, (buckel[0] as Vector3).y + float(buckel[1]) + brust.x)
	return d


static func _z(d: Dictionary, k: String, sonst: float) -> float:
	var v: Variant = d.get(k, sonst)
	return float(v) if v is float or v is int else sonst


static func _paar(d: Dictionary, k: String, sonst: Vector2) -> Vector2:
	var v: Variant = d.get(k)
	if v is Vector2:
		return v
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return sonst


## Was fuer den Controller nicht zusammenpasst. Leer: alles gut. Fuer Tests und neue Figuren.
func pruefen() -> PackedStringArray:
	var m := PackedStringArray()
	if absf(brust.y * 0.5 + becken.y * 0.5) < abstand * 0.8:
		m.push_back("Luecke in der Taille")
	if arm.x + arm.y < 0.12 or bein.x + bein.y < 0.12:
		m.push_back("Glieder unter 12 cm finden kaum Halt")
	if schulter.length() > brust.x * 1.6 + brust.y * 0.5:
		m.push_back("Schulter liegt ausserhalb der Brust")
	if (arm.x + arm.y) < maxf(brust.x, becken.x) - schulter.x * 0.0 - absf(schulter.y):
		m.push_back("Arme reichen nicht unter den Bauch")
	return m

extends RefCounted
## Kleine Monde mit Basen. Gelaende, Module und Einrichtung sind Modelle von Codex (models/monde.gd, mond_basis.gd,
## mond_technik.gd, mond_innen.gd). Hier steht, was wo steht.
##
## Ein Bauplatz ist eine Ebene am Mond: Richtung, Abstand vom Mittelpunkt, vorn. Module nennen Ort und Drehung auf dieser Ebene
## und versinken 0.4 m. "frei" steht irgendwo im Gelaende, die Hoehe kommt aus dem Netz.

const Boden := preload("res://orbit/boden.gd")
const SOCKEL := 0.4
const MONDE := {
	"grube": {"name": "Grubenmond", "netz": "mo_grube", "r": 26.0, "zug": 0.9, "hohl": 0.0},
	"frost": {"name": "Frostmond", "netz": "mo_frost", "r": 26.0, "zug": 0.9, "hohl": 0.0},
	"hohl": {"name": "Hohlmond", "netz": "mo_hohl", "r": 28.0, "zug": 0.9, "hohl": 18.0}}
const REICHWEITE := 15.0      ## m ueber dem Boden, dann ist die Anziehung weg

## Bauplaetze: [Richtung, Abstand, wohin +Z zeigt]
const PLATZ := {
	"grube_a": [Vector3(0, 1, 0), 25.4, Vector3(0, 0, 1)],
	"grube_b": [Vector3(0.94, 0.34, 0), 25.2, Vector3(0, 0, 1)],
	"grube_c": [Vector3(-0.62, 0.30, 0.72), 20.8, Vector3(0, 1, 0)],
	"frost_a": [Vector3(0, 1, 0), 25.4, Vector3(0, 0, 1)],
	"frost_b": [Vector3(0, 0.1, 1), 25.4, Vector3(0, -1, 0)],
	"frost_c": [Vector3(0.2, -0.6, -0.77), 25.2, Vector3(1, 0, 0)],
	"hohl_f": [Vector3(0, 1, 0), -17.2, Vector3(1, 0, 0)],
	"hohl_g": [Vector3(0, 0, 1), -17.4, Vector3(0, 1, 0)],
	"hohl_h": [Vector3(0, 1, 0), 27.4, Vector3(0, 0, 1)]}

## [Bauplatz, Modell, x, z, Drehung in Grad]
const BAU := {
	"grube": [
		["grube_a", "mb_knoten", 0, 0, 0], ["grube_a", "mb_wohnkuppel", 0, -5.8, 0], ["grube_a", "mb_schleuse", 3.8, 0, 90], ["grube_a", "mb_werkhalle", 0, 5.3, 0],
		["grube_a", "mt_reaktor", -6.4, -1.6, 20], ["grube_a", "mt_silo", -6.2, 4.6, 0], ["grube_a", "mt_kriecher", 6.4, 5.2, 24], ["grube_a", "mt_tank", 6.6, -5.0, 60], ["grube_a", "mt_leuchte", 5.6, 2.2, 0], ["grube_a", "mt_leuchte", -4.4, -8.6, 0],
		["grube_b", "mt_landeplatz", 0, 0, 0], ["grube_c", "mt_bohrturm", 0, 0, 0], ["grube_c", "mt_leuchte", 3.6, -1.6, 0], ["grube_c", "mt_leuchte", -3.4, 1.8, 0]],
	"frost": [
		["frost_a", "mb_knoten", 0, 0, 0], ["frost_a", "mb_wohnkuppel", 0, -5.8, 0], ["frost_a", "mb_schleuse", 3.8, 0, 90], ["frost_a", "mb_labor", 0, 4.8, 0],
		["frost_a", "mt_reaktor", -6.4, -1.4, 0], ["frost_a", "mt_funkmast", -5.6, 4.6, 0], ["frost_a", "mt_leuchte", 5.4, 3.4, 0], ["frost_a", "mt_tank", 6.4, -4.6, 60],
		["frost_b", "mb_schleuse", 0, -4.6, 0], ["frost_b", "mb_gewaechshaus", 0, 1.9, 0], ["frost_b", "mt_eisbohrer", 5.2, 1.0, 0], ["frost_b", "mt_leuchte", -3.6, -3.6, 0],
		["frost_c", "mt_landeplatz", 0, 0, 0]],
	"hohl": [
		["hohl_f", "mt_landeplatz", 0, 0, 0], ["hohl_g", "mt_reaktor", 0, 0, 0], ["hohl_g", "mt_leuchte", 3.4, 1.0, 0],
		["hohl_h", "mb_knoten", 0, 0, 0], ["hohl_h", "mb_schleuse", 3.8, 0, 90], ["hohl_h", "mt_funkmast", -3.8, -3.0, 0], ["hohl_h", "mt_leuchte", 3.2, 3.6, 0], ["hohl_h", "mt_kriecher", -2.6, 4.4, 80]]}

## Verschlossene Durchgaenge: [Bauplatz, x, z, Drehung], die Kappe sitzt mit der Rueckseite (-Z) an der Wand
const KAPPEN := {
	"grube": [["grube_a", -2.0, 0, -90]],
	"frost": [["frost_a", -2.0, 0, -90], ["frost_a", 2.7, 4.8, 90]],
	"hohl": [["hohl_h", -2.0, 0, -90], ["hohl_h", 0, 2.0, 0], ["hohl_h", 0, -2.0, 180]]}

## Frei im Gelaende: [Modell, Richtung vom Mittelpunkt, Drehung, halbe Standweite, innen an der Wand?]
const FREI := {
	"grube": [["mt_brecher", Vector3(-0.72, 0.66, 0.15), 40, 1.8, false], ["mt_foerderband", Vector3(-0.35, 0.72, 0.62), 160, 2.2, false], ["mt_solarfeld", Vector3(0.35, 0.72, -0.62), 0, 2.6, false], ["mt_solarfeld", Vector3(0.62, 0.62, -0.5), 0, 2.6, false], ["mt_funkmast", Vector3(-0.45, 0.7, -0.6), 0, 1.3, false], ["mt_leuchte", Vector3(0.66, 0.74, 0.1), 0, 0.3, false], ["mt_leuchte", Vector3(-0.2, 0.62, 0.76), 0, 0.3, false], ["mt_tank", Vector3(0.75, -0.3, 0.6), 30, 1.5, false], ["mt_silo", Vector3(-0.3, -0.85, 0.45), 0, 1.6, false]],
	"frost": [["mt_solarfeld", Vector3(-0.75, 0.62, -0.25), 0, 2.6, false], ["mt_solarfeld", Vector3(-0.85, 0.35, -0.4), 0, 2.6, false], ["mt_kriecher", Vector3(0.62, 0.5, 0.62), 70, 1.9, false], ["mt_leuchte", Vector3(0.12, 0.83, 0.54), 0, 0.3, false], ["mt_leuchte", Vector3(-0.12, 0.62, 0.78), 0, 0.3, false], ["mt_eisbohrer", Vector3(-0.8, -0.3, 0.5), 0, 1.8, false], ["mt_brecher", Vector3(0.85, -0.25, 0.45), 20, 1.8, false]],
	"hohl": [["mt_haengehaus", Vector3(-0.93, -0.3, 0.1), 0, 2.0, true], ["mt_haengehaus", Vector3(-0.72, 0.12, -0.66), 70, 2.0, true], ["mt_haengehaus", Vector3(-0.62, -0.72, -0.3), 150, 2.0, true], ["mt_haengehaus", Vector3(0.1, 0.92, 0.35), 200, 2.0, true], ["mb_gewaechshaus", Vector3(0.35, -0.15, 0.92), 30, 2.4, true], ["mt_tank", Vector3(0.45, -0.75, -0.5), 0, 1.6, true], ["mt_leuchte", Vector3(-0.45, -0.85, 0.3), 0, 0.3, true], ["mt_leuchte", Vector3(-0.98, 0.15, -0.15), 0, 0.3, true],
		["mt_solarfeld", Vector3(0.1, 0.8, 0.6), 0, 2.6, false], ["mt_solarfeld", Vector3(0.45, 0.8, -0.4), 0, 2.6, false], ["mt_bohrturm", Vector3(0.0, -0.2, -0.98), 0, 2.0, false], ["mt_silo", Vector3(-0.5, -0.8, 0.2), 0, 1.6, false]]}

## Einrichtung je Modul: [Modell, x, z, Drehung, Hoehe der Unterseite ueber dem Innenboden]. Rueckseite ist +Z
const EINRICHTUNG := {
	"mb_wohnkuppel": [["mi_koje", 2.55, -1.5, 60, 0.0], ["mi_koje", -2.55, -1.5, -60, 0.0], ["mi_kueche", 2.75, 1.3, 115, 0.0], ["mi_ofen", -2.6, 1.7, -125, 0.0], ["mi_tisch", 0.1, 0.0, 90, 0.0], ["mi_bank", 1.2, 0.1, 90, 0.0], ["mi_bank", -1.1, 0.0, -90, 0.0], ["mi_laterne", 0.0, 0.0, 0, 2.6]],
	"mb_labor": [["mi_regal", -0.9, 2.65, 0, 0.0], ["mi_pult", 1.0, 2.4, 0, 0.0], ["mi_laterne", 0.0, 0.0, 0, 1.6]],
	"mb_werkhalle": [["mi_spind", 2.9, -2.4, 90, 0.0], ["mi_regal", -3.1, -1.2, -90, 0.0], ["mi_ofen", -2.8, 1.6, -90, 0.0], ["mi_bank", 2.9, 0.6, 90, 0.0]],
	"mb_schleuse": [["mi_anzugstaender", -0.95, -0.9, -90, 0.0]],
	"mt_haengehaus": [["mi_koje", 0.7, 1.55, 0, 0.0], ["mi_pult", 1.6, -0.4, 90, 0.0]]}

## Loses in den Modulen: [Modell, Name, kg, Wert, Satz]
const KRAM := [["mk_bohrkern", "Bohrkern", 6.0, 40, "Schichten wie Baumringe, nur älter."], ["mk_erz", "Erzbrocken", 11.0, 120, "Goldadern. Kaum genug für einen Zahn."], ["mk_topfpflanze", "Topfpflanze", 1.2, 15, "Lebt noch. Knapp."], ["ut_zeug_modellschiff", "Modellschiff", 0.5, 25, "Aus Dosenblech gebogen."], ["mk_helm", "Alter Helm", 2.4, 55, "Das Visier ist zerkratzt, innen klebt ein Zettel."], ["mk_radio", "Kofferradio", 1.6, 35, "Rauschen auf allen Kanälen."], ["mk_werkzeugkiste", "Werkzeugkiste", 7.0, 60, ""], ["mk_akku", "Tragbarer Akku", 5.0, 70, "Zeigt noch zwei Striche."], ["mk_gesteinsbohrer", "Gesteinsbohrer", 8.0, 90, ""], ["mk_eiskern", "Eiskern", 5.0, 65, "Etwas Dunkles ist darin eingefroren."]]


## -> {teile: [{id, lage, anker, was}], licht: [[Ort, Farbe, Staerke, Reichweite]], kram: [Ort], plan: MONDE[n]}
static func plan(n: String) -> Dictionary:
	var m: Dictionary = MONDE[n]
	var netz: ArrayMesh = load("res://assets/meshes/%s.res" % m.netz)
	var form := _form(netz, m)
	var out := {"teile": [], "licht": [], "kram": [], "mond": m, "schollen": _schollen(netz, m), "form": form, "steg": Transform3D.IDENTITY}
	for q: Array in BAU[n]:
		_modul(out, q[1], platz(q[0]) * Transform3D(Basis(Vector3.UP, deg_to_rad(q[4])), Vector3(q[2], 0, q[3])))
	for q: Array in KAPPEN[n]: # Mitte der Durchgaenge liegt 1.05 ueber dem Boden
		out.teile.push_back({"id": "mb_kappe", "lage": platz(q[0]) * Transform3D(Basis(Vector3.UP, deg_to_rad(q[3])), Vector3(q[1], 1.05, q[2])), "anker": [Vector3(0, 0, -0.2), Vector3(0.6, 0, -0.2), Vector3(-0.6, 0, -0.2), Vector3(0, 0.7, -0.2)]})
	for q: Array in FREI[n]:
		var d := (q[1] as Vector3).normalized()
		_modul(out, q[0], frei(form, d, deg_to_rad(q[2]), q[3], q[4], m.r))
	if n == "frost": # Steg ueber die Spalte
		var d := Vector3(0, 0.74, 0.67).normalized()
		var z := Vector3(1, 0, 0).cross(d).normalized()
		var h := INF
		for e: float in [-5.4, 5.4]:
			h = minf(h, _hoehe(form, (d * 26.0 + z * e).normalized(), false, 26.0) * (d * 26.0 + z * e).normalized().dot(d))
		out.steg = Transform3D(Basis(z.cross(-d).normalized(), d, z).orthonormalized(), d * (h + 0.35))
		_modul(out, "mt_bruecke", out.steg)
	if n == "hohl": # kuenstliche Sonne in der Mitte, von zwei Streben gehalten
		out.teile.push_back({"id": "mt_kunstsonne", "lage": Transform3D.IDENTITY, "anker": [Vector3(0, -2.1, 0), Vector3(0, 0, -2.1)]})
		for d: Vector3 in [Vector3.DOWN, Vector3.FORWARD]:
			var x := Vector3.RIGHT
			out.teile.push_back({"id": "mt_strebe", "lage": Transform3D(Basis(x, d.cross(x), d), d * 9.2), "anker": [Vector3(0, 0, 6.8), Vector3(0, 0, -6.8), Vector3(0.3, 0.3, 6.8), Vector3(-0.3, -0.3, -6.8)]})
		out.licht.push_back([Vector3.ZERO, Color(1.0, 0.8, 0.52), 9.0, 27.0])
	return out


static func _schollen(netz: ArrayMesh, m: Dictionary) -> Dictionary:
	var q := Boden.teilen(netz, m)
	q["felder"] = []
	q["flaechen"] = []
	for t: PackedInt32Array in q.stuecke:
		var f := Boden.koerper(q, t) if t.size() else []
		q.felder.push_back(f)
		q.flaechen.push_back(Boden.flaechen(f) if f.size() else PackedVector3Array())
	if m.hohl == 0.0: # Kern unter den Schollen
		q["kern"] = MeshKit.new().mat(Color("3a332d"), 0.0, 0.95).sphere(Boden.TIEF - 0.02, 28, 16).commit()
	return q


static func platz(n: String) -> Transform3D:
	var q: Array = PLATZ[n]
	var y := (q[0] as Vector3).normalized()
	var z := (q[2] as Vector3) - y * y.dot(q[2])
	z = z.normalized()
	return Transform3D(Basis(y.cross(z), y, z), y * float(q[1]))


## Ein Modul mit Ankern am Fuss, Licht, Einrichtung und Kram. x: Lage am Boden, Y nach oben
static func _modul(out: Dictionary, id: String, x: Transform3D) -> void:
	var b: AABB = (load("res://assets/meshes/%s.res" % id) as Mesh).get_aabb()
	var h := b.size.y
	var lage := x * Transform3D(Basis.IDENTITY, Vector3(0, h * 0.5 - SOCKEL, 0))
	var w := b.size * 0.5
	var anker: Array = [Vector3(0, -w.y + 0.2, 0)]
	for e in 4:
		for t: float in [0.45, 0.9]:
			anker.push_back(Vector3((1 if e & 1 else -1) * w.x * t, -w.y + 0.2, (1 if e & 2 else -1) * w.z * t))
	out.teile.push_back({"id": id, "lage": lage, "anker": anker})
	var boden := x * Transform3D(Basis.IDENTITY, Vector3(0, 0.55 - SOCKEL, 0))
	for q: Array in EINRICHTUNG.get(id, []):
		var hh: float = (load("res://assets/meshes/%s.res" % q[0]) as Mesh).get_aabb().size.y
		out.teile.push_back({"id": q[0], "lage": boden * Transform3D(Basis(Vector3.UP, deg_to_rad(q[3])), Vector3(q[1], q[4] + hh * 0.5, q[2])), "anker": [Vector3(0, -hh * 0.4, 0), Vector3(0.4, -hh * 0.4, 0), Vector3(-0.4, -hh * 0.4, 0), Vector3(0, 0, 0.3)]})
	match id:
		"mb_wohnkuppel": _innen(out, boden, Vector3(0, 2.4, 0), Color(1.0, 0.78, 0.5), 3.2, 5.6, 4, 1.6)
		"mb_labor": _innen(out, boden, Vector3(0, 1.7, 0), Color(0.75, 0.92, 1.0), 2.4, 4.6, 3, 1.2)
		"mb_werkhalle": _innen(out, boden, Vector3(0, 2.6, 0), Color(1.0, 0.86, 0.66), 2.8, 5.8, 4, 1.8)
		"mb_gewaechshaus": _innen(out, boden, Vector3(0, 1.7, 0), Color(0.95, 0.62, 0.95), 2.4, 5.6, 2, 0.5)
		"mb_knoten": _innen(out, boden, Vector3(0, 1.7, 0), Color(0.9, 0.95, 1.0), 1.4, 3.4, 0, 0.0)
		"mb_schleuse": _innen(out, boden, Vector3(0, 1.6, 0), Color(1.0, 0.6, 0.3), 1.3, 3.4, 1, 0.4)
		"mt_haengehaus": _innen(out, boden, Vector3(0, 1.5, 0), Color(1.0, 0.8, 0.55), 1.8, 4.4, 2, 0.9)
		"mt_leuchte": out.licht.push_back([x * Vector3(0, 2.5, 0), Color(1.0, 0.82, 0.58), 3.2, 9.0])
		"mt_reaktor": out.licht.push_back([x * Vector3(0, 3.0, 0), Color(0.45, 0.95, 0.92), 1.8, 7.0])


static func _innen(out: Dictionary, boden: Transform3D, at: Vector3, c: Color, e: float, weit: float, kram: int, streu: float) -> void:
	out.licht.push_back([boden * at, c, e, weit])
	for k in kram:
		var a := TAU * k / maxf(kram, 1) + 0.6
		out.kram.push_back(boden * Vector3(cos(a) * streu, 0.5, sin(a) * streu))


## Lage frei im Gelaende: aufrecht zum Mittelpunkt, so tief, dass keine Ecke in der Luft steht.
static func frei(form: Array, d: Vector3, dreh: float, breit: float, innen: bool, r: float) -> Transform3D:
	var y := -d if innen else d
	var quer := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var b := Basis(quer, y, quer.cross(y)) * Basis(Vector3.UP, dreh)
	var h := _hoehe(form, d, innen, r)
	var tief := h
	for e in 6:
		var p := d * h + (b.x * cos(TAU * e / 6.0) + b.z * sin(TAU * e / 6.0)) * breit
		var x := _hoehe(form, p.normalized(), innen, r) * p.normalized().dot(d)
		tief = maxf(tief, x) if innen else minf(tief, x)
	return Transform3D(b, d * lerpf(tief, h, 0.25))


## Netzpunkte nach Richtung sortiert, damit sich die Bodenhoehe schnell nachschlagen laesst. -> [aussen, innen]
static func _form(netz: ArrayMesh, m: Dictionary) -> Array:
	var v: PackedVector3Array = netz.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var out := [{}, {}]
	var gesehen := {}
	var grenze: float = (m.r + m.hohl) * 0.5
	for p in v:
		if gesehen.has(p):
			continue
		gesehen[p] = true
		var l := p.length()
		var fach: Dictionary = out[1 if l < grenze and m.hohl > 0.0 else 0]
		var key := Vector3i((p / l * 16.0).round())
		if not fach.has(key):
			fach[key] = PackedVector3Array()
		var liste: PackedVector3Array = fach[key]
		liste.push_back(p)
		fach[key] = liste
	return out


## Abstand der Oberflaeche vom Mittelpunkt in Richtung d, aus den drei naechsten Netzpunkten.
static func _hoehe(form: Array, d: Vector3, innen: bool, r: float) -> float:
	var fach: Dictionary = form[1 if innen else 0]
	var mitte := Vector3i((d * 16.0).round())
	var nah := [] # [Abstand der Richtungen, Hoehe]
	for x in range(-1, 2):
		for y in range(-1, 2):
			for z in range(-1, 2):
				for p: Vector3 in fach.get(mitte + Vector3i(x, y, z), PackedVector3Array()):
					var l := p.length()
					var ab := (p / l).distance_squared_to(d)
					if ab < 0.002:
						nah.push_back([ab, l])
	if nah.is_empty():
		return r
	nah.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var summe := 0.0
	var gewicht := 0.0
	for k in mini(3, nah.size()):
		var g := 1.0 / (sqrt(nah[k][0]) + 0.0005)
		summe += nah[k][1] * g
		gewicht += g
	return summe / gewicht


## Anziehung zum Mittelpunkt. In einem hohlen Mond ist man schwerelos.
static func zug(m: Dictionary, p: Vector3) -> Vector3:
	var l := p.length()
	if l < 0.5 or l > m.r + REICHWEITE:
		return Vector3.ZERO
	var g: float = m.zug * (1.0 - smoothstep(m.r, m.r + REICHWEITE, l))
	if m.hohl > 0.0:
		g *= smoothstep(m.hohl + 1.0, m.r - 2.0, l)
	return -p / l * g

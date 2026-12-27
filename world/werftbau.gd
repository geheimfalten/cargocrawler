extends RefCounted

## Werftschiff mit Werkhalle, Instrumenten und Außenanlagen.
## Innenausbau vor dem Bündeln, Dachaufbauten nach cutter.setup().
## Die Bedienung liegt in eigenen, optional geladenen Nodes.

const HALLE := "werkhalle"
const BRUECKE := "bruecke"
const BODEN := -1.9
const DECKE := 2.1
const BR_BODEN := -1.2
const RUMPF_X := 5.4

var teile: Dictionary = {}

var _l: Level
var _z: Zusatznetz
var _werk: Stellwerk

var _bewegungen: Array[Dictionary] = []
var _anschluesse: Dictionary = {}
var _innen := Vector3.ZERO
var _ausgang := Vector3.ZERO
var _armort := Vector3.ZERO
var _dach := -INF
var _spaet := false


func vorher(l: Level) -> void:
	_l = l
	_z = Zusatznetz.neu(l)

	_werkhalle()
	_stase()
	_werkzeug()
	_verpackungsgut()
	_bruecke()
	_bordwand()
	_innenleitungen()


func nachher() -> void:
	_werk = _l.netz as Stellwerk
	_spaet = true

	_bewegungen_anmelden()
	_dachaufbauten()
	_arm_bauen()
	_aussenleitungen()

	_z.anschliessen()
	_geraete()

	_werk._alt = ""
	_werk.rechnen()

	_l.set_meta("werft_teile", teile)

	_bedienung("res://world/stasefeld.gd")
	_bedienung("res://world/abbau_sprengen.gd")

	_bedienung("res://world/werft_verpackung.gd")
	_bedienung("res://world/werft_schweissen.gd")
	_bedienung("res://world/werft_traktor.gd")
	_bedienung("res://world/werft_rahmen.gd")
	_bedienung("res://world/werft_anzeige.gd")


func _bedienung(pfad: String) -> void:
	if not ResourceLoader.exists(pfad):
		return

	var skript := load(pfad) as GDScript
	if skript == null:
		push_warning("Werftschiff: Skript fehlt: " + pfad)
		return

	var n := skript.new() as Node
	if not is_instance_valid(n):
		push_warning("Werftschiff: Kein Bedienknoten: " + pfad)
		return

	n.set("level", _l)
	n.set("teile", teile)
	n.set("werk", _werk)
	_l.add_child(n)


# --------------------------------------------------------------------
# Bauhilfen
# --------------------------------------------------------------------

func _p(x: float, y: float, s: float) -> Vector3:
	return _l.plan.p(x, y, s)


func _xf(
	x: float,
	y: float,
	s: float,
	ry := 0.0,
	rx := 0.0,
	rz := 0.0
) -> Transform3D:
	var winkel := Vector3(rx, ry, rz) * PI / 180.0
	return Transform3D(Basis.from_euler(winkel), _p(x, y, s))


func _ort(p: Vector3, ry := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(ry)), p)


func _fest(
	key: String,
	id: String,
	xf: Transform3D,
	raum := "",
	gross := Vector3.ONE
) -> Node3D:
	var n := _l.stueck(id, xf, gross, raum)
	_l.trag.tie(n, null, xf.origin)

	if raum.is_empty():
		n.set_meta("draussen", true)

	if not key.is_empty():
		teile[key] = n

	# Dachhöhe und Rahmenlage sind erst nach cutter.setup() bekannt.
	if _spaet:
		var m := n.get_child(n.get_child_count() - 1) as MeshInstance3D
		if is_instance_valid(m):
			_l.sight.add(n, raum)
			_l.cutter._register(n, m)

	return n


func _lose(
	key: String,
	id: String,
	titel: String,
	kg: float,
	wert: int,
	xf: Transform3D,
	info := ""
) -> Loot:
	var n := Loot.make(id, titel, kg, wert, info)
	n.transform = xf
	_l.add_child(n)

	if not key.is_empty():
		teile[key] = n

	return n


func _beweglich(
	key: String,
	id: String,
	xf: Transform3D,
	raum := ""
) -> AnimatableBody3D:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0

	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % id)
	m.material_override = Look.variant(0.9)

	var c := CollisionShape3D.new()
	c.shape = Slicer.exact(m.mesh.get_faces())

	n.add_child(c)
	n.add_child(m)
	n.transform = xf
	n.set_meta("was", id)
	n.set_meta("raum", raum)

	if raum.is_empty():
		n.set_meta("draussen", true)

	if _spaet:
		_l.add_child(n)
		_l.sight.add(n, raum)
		_l.cutter._register(n, m)
	else:
		_bewegungen.push_back({
			"node": n,
			"mesh": m,
			"raum": raum,
		})

	if not key.is_empty():
		teile[key] = n

	return n


func _bewegungen_anmelden() -> void:
	for q: Dictionary in _bewegungen:
		var n: AnimatableBody3D = q.node
		var m: MeshInstance3D = q.mesh

		if not is_instance_valid(n) or not is_instance_valid(m):
			continue

		_l.add_child(n)
		_l.sight.add(n, q.raum)
		_l.cutter._register(n, m)

	_bewegungen.clear()


func _anschluss(key: String, p: Vector3) -> void:
	_anschluesse[key] = p


# --------------------------------------------------------------------
# Werkhalle
# --------------------------------------------------------------------

func _werkhalle() -> void:
	# Backbord. Das lokale -Z der Geräte weist in die Halle.
	_fest(
		"werkzeugbrett", "ut_anbau_werkzeugbrett",
		_xf(-3.30, 0.4, 14.8, -90), HALLE
	)

	_fest(
		"schweissgeraet", "ut_schweissgeraet",
		_xf(-3.075, BODEN, 16.6, -90), HALLE
	)

	# Der Ursprung dieses Modells sitzt oben am Laufwagen.
	var schweiss := _xf(-2.2, DECKE - 0.015, 18.4, -90)
	_beweglich(
		"schweissarm", "ut_schweissarm_schiene",
		schweiss, HALLE
	)
	_anschluss(
		"schweissarm",
		schweiss * Vector3(0.42, -0.16, 0.36)
	)

	_fest(
		"feldregler", "ut_feldregler",
		_xf(-3.085, BODEN, 21.0, -90), HALLE
	)

	_fest(
		"servicepaneel", "ut_servicepaneel",
		_xf(-3.275, -0.65, 23.0, -90), HALLE
	)

	# Gegenüber liegen die Magazinseite und die Verpackung.
	_ladungsregal()

	var pack := _xf(1.9, BODEN, 24.6, 90)
	_fest(
		"verpackung", "ut_verpackungsstation",
		pack, HALLE
	)

	teile["verpackung_mitte"] = pack * Vector3(0, 0.3, 0)
	_anschluss(
		"verpackung",
		pack * Vector3(0.88, 1.83, 0.67)
	)

	# Steg vor der Heckwand. Die Leiter steht an seiner Stirnseite.
	var steg := _xf(0.8, BODEN, 14.4)
	_fest("geruest", "ut_geruest_feld", steg, HALLE)
	_fest(
		"leiter", "ut_geruest_leiter",
		_xf(2.46, BODEN, 14.44, 90), HALLE
	)


func _ladungsregal() -> void:
	var regal := _xf(3.14, BODEN, 14.8, 90)
	_fest("ladungsregal", "ut_ladungsregal", regal, HALLE)

	# Zwei Spalten mit je fünf Fächern.
	# Die sechs herausnehmbaren Rohre ragen aus der Vorderseite.
	var rohre: Array[Loot] = []

	for i: int in 6:
		var spalte := i % 2
		var reihe := floori(float(i) / 2.0)
		var x := -0.27 if spalte == 0 else 0.27
		var y := 0.24 + float(reihe) * 0.32

		var xf := regal.translated_local(Vector3(x, y, -0.105))
		var n := _lose(
			"", "ut_ladungsrohr", "Ladungsrohr",
			1.4, 60, xf,
			"Für den Bergbau."
		)
		rohre.push_back(n)

	teile["ladungsrohre"] = rohre

	_lose(
		"zuender", "ut_zuender", "Zündkasten",
		3.0, 90, _xf(2.57, BODEN + 0.035, 15.58, 90),
		"Zündgerät mit Sicherungsabdeckung."
	)


func _stase() -> void:
	var st := _xf(0.0, BODEN, 22.2)
	_fest("stase", "ut_stasebox", st, HALLE)
	_anschluss("stase", st * Vector3(0.0, 1.6, 0.8))

	var proben: Array[Loot] = []

	for q: Array in [
		["ut_lampe_kaefig", "Käfiglampe", Vector3(-0.26, 0.55, 0.0)],
		["ut_lampe_klemm", "Klemmlampe", Vector3(0.22, 0.95, 0.12)],
		["ut_lampe_gitter", "Gitterlampe", Vector3(0.0, 1.2, -0.25)],
	]:
		var n := _lose(
			"", q[0], q[1], 0.6, 6,
			st * Transform3D(Basis.IDENTITY, q[2]),
			"Zerbrechlich. Im Stasefeld bleiben die Schnittstücke liegen."
		)

		n.is_module = true
		proben.push_back(n)

	teile["stase_proben"] = proben


# --------------------------------------------------------------------
# Lose Werkzeuge
# --------------------------------------------------------------------

func _werkzeug() -> void:
	# Fest gewählte Streuung. Kein Verbrauch des Zufallsstroms des Plans.
	var flick: Array[Loot] = []
	var zangen: Array[Loot] = []
	var lampen: Array[Loot] = []

	for xf: Transform3D in [
		_xf(-2.58, -1.83, 15.68, 11),
		_xf(-2.16, -1.84, 16.72, -14),
		_xf(2.44, -1.82, 17.45, 28),
		_xf(-2.51, -1.83, 19.62, -7),
	]:
		flick.push_back(_lose(
			"", "ut_flickplatte", "Flickplatte",
			2.0, 35, xf,
			"Blech zum Ausbessern einer beschädigten Wand."
		))

	for xf: Transform3D in [
		_xf(-2.64, -0.34, 16.48, -72, 9, 12),
		_xf(-2.34, -1.55, 17.71, 16, -8, 23),
		_xf(2.52, -1.42, 18.29, 42, 11, -9),
	]:
		zangen.push_back(_lose(
			"", "ut_schweisszange", "Schweißzange",
			2.2, 120, xf,
			"Handgerät mit Drahtvorschub."
		))

	teile["flick"] = flick
	teile["zange"] = zangen

	_lose(
		"stab", "ut_traktor_stab", "Handtraktor",
		1.6, 140, _xf(-2.42, -0.18, 21.04, -76, 8, 12),
		"Traktorstrahler mit Handgriff."
	)

	for q: Array in [
		["ut_lampe_klemm", "Klemmlampe", _xf(-2.85, -0.34, 15.32, 32)],
		["ut_lampe_klemm", "Klemmlampe", _xf(2.73, -1.76, 19.18, -27)],
		["ut_lampe_magnet", "Magnetlampe", _xf(-2.71, -1.76, 20.14, 14)],
		["ut_lampe_magnet", "Magnetlampe", _xf(2.55, -1.76, 16.31, 5)],
		["ut_lampe_kaefig", "Käfiglampe", _xf(-2.48, -1.73, 22.65, -12)],
		["ut_lampe_kaefig", "Käfiglampe", _xf(2.77, -1.72, 22.28, 38)],
	]:
		var n := _lose("", q[0], q[1], 0.5, 8, q[2])
		lampen.push_back(n)

	teile["lampen"] = lampen


func _verpackungsgut() -> void:
	# Die Stellplätze liegen außerhalb des Drehtellers.
	var gut: Array[Loot] = []

	gut.push_back(_lose(
		"kistenstapel", "ut_kistenstapel", "Kistenstapel",
		85.0, 110, _xf(-2.30, BODEN + 0.025, 26.22),
		"Holz- und Blechkisten mit Zurrgurten."
	))

	gut.push_back(_lose(
		"fassbuendel", "ut_fassbuendel", "Fassbündel",
		120.0, 150, _xf(2.53, BODEN + 0.025, 21.84),
		"Vier Fässer auf einer Palette."
	))

	gut.push_back(_lose(
		"palette_folie", "ut_palette_folie", "Wickelpalette",
		65.0, 95, _xf(-2.45, BODEN + 0.025, 25.18),
		"Kisten in beschädigter Folie."
	))

	var eisen: Array[Loot] = []

	for q: Vector3 in [
		Vector3(1.53, -1.43, 16.12),
		Vector3(2.31, -1.34, 16.87),
		Vector3(1.62, -1.50, 17.88),
		Vector3(2.18, -1.35, 18.97),
		Vector3(1.52, -1.47, 19.47),
	]:
		var n := _lose(
			"", "ab_erz_eisen", "Eisenerz",
			30.0, 45, _xf(q.x, q.y, q.z, float(eisen.size()) * 37.0)
		)
		eisen.push_back(n)
		gut.push_back(n)

	teile["eisen"] = eisen
	teile["verpackungsgut"] = gut


# --------------------------------------------------------------------
# Brücke
# --------------------------------------------------------------------

func _bruecke() -> void:
	# Die Kanzelluke zeigt zum Heck.
	_fest(
		"kanzel", "ut_kanzel_mini",
		_xf(0, BR_BODEN, 31.075), BRUECKE
	)

	# Die angegebenen Höhen beziehen sich auf die Bildmitten.
	# Beide Modelle haben ihren Ursprung an der Unterkante.
	var monitor := _xf(-1.84, -0.40, 30.65, -90)
	_fest("monitorwand", "ut_monitorwand", monitor, BRUECKE)
	_anschluss(
		"monitorwand",
		monitor * Vector3(1.08, 1.73, 0.27)
	)

	var skalen := _xf(2.045, -0.10, 30.79, 90)
	_fest("skalenwand", "ut_skalenwand", skalen, BRUECKE)
	_anschluss(
		"skalenwand",
		skalen * Vector3(-0.92, 0.94, 0.11)
	)

	# Versetzt vor der Kanzel bleibt ein Weg zur Einstiegsluke.
	var pult := _xf(0.47, BR_BODEN, 29.54, 180)
	_fest("pult_arm", "ut_pult_utility", pult, BRUECKE)
	_anschluss(
		"pult_arm",
		pult * Vector3(0.78, 1.02, 0.39)
	)

	_fest(
		"funktisch", "ut_funktisch",
		_xf(1.83, BR_BODEN, 30.78, 90), BRUECKE
	)

	_fest(
		"ruheplatz", "ut_ruheplatz",
		_xf(-1.79, BR_BODEN, 30.86, -90), BRUECKE
	)

	_fest(
		"pegelturm", "ut_pegelturm",
		_xf(1.88, BR_BODEN, 28.73, 90), BRUECKE
	)

	_fest(
		"monitor_arm", "ut_monitor_arm",
		_xf(-1.18, 0.57, 28.81), BRUECKE
	)


# --------------------------------------------------------------------
# Außenluken
# --------------------------------------------------------------------

func _bordwand() -> void:
	# Der Ring steht quer vor der offenen Backbordluke.
	# Seine lokale -Z-Achse weist nach außen.
	var ring := _xf(-5.605, 0.0, 24.0, 90)
	_fest("traktor_ring", "ut_traktor_ring", ring)
	_anschluss("ring", ring * Vector3(0, 0.94, 0.05))

	# Die Werkstatt treibt neben der Steuerbordluke.
	# Die lange Containerachse liegt parallel zum Schiff.
	var werkstatt := _lose(
		"container_2", "ut_container_werkstatt",
		"Werkstattcontainer", 900.0, 520,
		_xf(7.25, -1.30, 16.38, 90),
		"Umgebaute Werkstatt. Frei treibend."
	)

	werkstatt.set_meta("draussen", true)
	werkstatt.freeze = false
	werkstatt.linear_velocity = Vector3.ZERO
	werkstatt.angular_velocity = Vector3.ZERO

	var rundum: Array[Node3D] = []

	for s: float in [19.25, 21.55]:
		# Lokales +Y zeigt aus der Bordwand.
		var xf := _xf(5.395, 0.0, s, 0, 0, -90)
		var n := _fest("", "ut_lampe_rundum", xf)
		rundum.push_back(n)

	teile["rundum"] = rundum


# --------------------------------------------------------------------
# Dachhöhe und Außenaufbauten
# --------------------------------------------------------------------

func _oberkante(x: float, s: float, halb := 0.08) -> float:
	var p := _p(x, 0, s)
	var oben := -INF

	for solid: Cutter.Solid in _l.cutter.fixed:
		if solid == null or not is_instance_valid(solid.node):
			continue

		if solid.node.get_meta("was", "") != "huellenfeld":
			continue

		var b := solid.box

		if b.position.x > p.x + halb or b.end.x < p.x - halb:
			continue
		if b.position.z > p.z + halb or b.end.z < p.z - halb:
			continue

		oben = maxf(oben, b.end.y)

	return oben


func _dachflaeche(
	x: float,
	s: float,
	halb_x: float,
	halb_s: float
) -> float:
	var oben := -INF
	var mitte := _p(x, 0, s)

	for solid: Cutter.Solid in _l.cutter.fixed:
		if solid == null or not is_instance_valid(solid.node):
			continue
		if solid.node.get_meta("was", "") != "huellenfeld":
			continue

		var b := solid.box

		if b.end.x < mitte.x - halb_x:
			continue
		if b.position.x > mitte.x + halb_x:
			continue
		if b.end.z < mitte.z - halb_s:
			continue
		if b.position.z > mitte.z + halb_s:
			continue

		oben = maxf(oben, b.end.y)

	return oben


func _dachaufbauten() -> void:
	_dach = _oberkante(0.0, 20.4, 0.5)

	if _dach == -INF:
		push_warning("Werftschiff: Keine Hüllenfelder über der Werkhalle.")
		return

	var oben_arm := _dachflaeche(0.0, 20.4, 0.55, 0.55)

	if oben_arm != -INF:
		_armort = _p(0.0, oben_arm - 0.025, 20.4)

		var marker := Marker3D.new()
		marker.name = "arm_ort"
		marker.position = _armort
		marker.set_meta("draussen", true)
		_l.add_child(marker)

		teile["arm_ort"] = marker
		teile["arm_position"] = _armort

		_anschluss("arm", _armort + Vector3(0.46, 0.16, 0.0))

	_rahmen("rahmen_1", -1.65, 26.0, true)
	_rahmen("rahmen_2", 1.65, 26.0, false)
	_schale()


func _rahmen(
	key: String,
	x: float,
	s: float,
	belegt: bool
) -> void:
	var oben := _dachflaeche(x, s, 1.58, 1.33)

	if oben == -INF:
		push_warning("Werftschiff: Hüllenfeld für " + key + " fehlt.")
		return

	var xf := _xf(x, oben - 0.02, s)
	var n := _fest(key, "ut_zurrrahmen_halb", xf)

	# Die Container haben ihren Modellursprung in der Standfläche.
	var platz := xf.translated_local(Vector3(0, 0.50, 0))

	n.set_meta("rahmen", platz)
	n.set_meta("belegt", belegt)

	if belegt:
		_container_einsetzen(n, platz)


func _container_einsetzen(
	rahmen: Node3D,
	platz: Transform3D
) -> void:
	# Halterungen vor _ready() des Loot setzen.
	# Loot übernimmt dadurch mounts0 und den festen Kollisionszustand.
	var l := Loot.make(
		"ut_container_halb",
		"Halbcontainer",
		400.0,
		300,
		"Vier Eckverriegelungen am Zurrrahmen."
	)

	l.transform = platz
	l.set_meta("draussen", true)
	l.set_meta("rahmen", rahmen)

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var xf := platz.translated_local(
				Vector3(sx * 1.43, -0.015, sz * 1.22)
			)
			_l._halterung(l, xf, "halterung")

	_l.add_child(l)

	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_WORLD | Player.LAYER_ITEM
	l.mounts0 = l.mounts.size()

	rahmen.set_meta("container", l)
	teile["container_1"] = l


func _schale() -> void:
	var oben := _dachflaeche(0.0, 10.4, 0.70, 0.70)

	if oben == -INF:
		push_warning("Werftschiff: Kein Hüllenfeld für die Traktorschale.")
		return

	# Die Schale blickt entlang -Z.
	# Nach der Drehung blickt sie nach oben und zum Heck.
	var basis := Basis(Vector3.UP, PI) * Basis(
		Vector3.RIGHT, deg_to_rad(24.0)
	)

	# Tiefsten Netzpunkt nach der Neigung bestimmen.
	var mesh := load(
		"res://assets/meshes/ut_traktor_schale.res"
	) as Mesh

	if mesh == null:
		push_warning("Werftschiff: Netz der Traktorschale fehlt.")
		return

	var tief := INF

	for p: Vector3 in mesh.get_faces():
		tief = minf(tief, (basis * p).y)

	if tief == INF:
		return

	var xf := Transform3D(
		basis,
		_p(0.0, oben - tief - 0.02, 10.4)
	)

	var n := _beweglich(
		"traktor_schale", "ut_traktor_schale", xf
	)

	n.set_meta("grundstellung", xf)
	_anschluss("traktor", xf * Vector3(0.36, -0.25, 0.22))


# --------------------------------------------------------------------
# Greifarm
# --------------------------------------------------------------------

func _arm_bauen() -> void:
	if not teile.has("arm_ort"):
		return

	var pfad := "res://world/werft_arm.gd"

	if not ResourceLoader.exists(pfad):
		return

	var skript := load(pfad) as GDScript
	var werft := _l as Werft

	if skript == null or not is_instance_valid(werft):
		push_warning("Werftschiff: Greifarm kann nicht eingesetzt werden.")
		return

	var arm := skript.new() as ShipArm

	if not is_instance_valid(arm):
		push_warning("Werftschiff: werft_arm.gd benötigt ShipArm.")
		return

	var kran := Ship.new()
	kran.level = _l
	kran.title = "Werftgreifarm"
	kran.parked = true
	kran.arm = arm

	arm.ship = kran
	arm.transform = _ort(_armort)
	arm.park = Vector3(0.0, 2.8, 3.0)
	arm.set_meta("draussen", true)

	werft.kran = kran
	arm.set("level", _l)
	arm.set("teile", teile)
	arm.set("werk", _werk)
	_l.add_child(arm)

	teile["greifarm"] = arm
	teile["armteile"] = arm.parts

	if not arm.parts.is_empty():
		teile["arm"] = arm.parts[0]
	else:
		push_warning("Werftschiff: Greifarm hat keinen Sockel.")

	# Pruefschiff ruft arm.enlist() nach nachher() genau einmal auf.


# --------------------------------------------------------------------
# Leitungen innerhalb des Schiffs
# --------------------------------------------------------------------

func _innenleitungen() -> void:
	# d_innen.u und d_aussen.l sind bereits im Bauplan angeschlossen.
	_innen = _p(-2.05, 1.4, 26.945)
	_ausgang = _p(3.345, 1.4, 18.0)

	_innenleitung("schweissarm", "r", 1.66)
	_innenleitung("verpackung", "l", 1.73)
	_innenleitung("stase", "l", 1.80)

	_brueckenleitung("monitorwand", "r", 1.69, -0.56, 1.02)
	_brueckenleitung("skalenwand", "o", 1.77, 0.56, 0.96)
	_brueckenleitung("pult_arm", "o", 1.85, 0.46, 0.88)


func _dosenpunkt(abgang: String) -> Vector3:
	var p := _innen

	match abgang:
		"r":
			p.x -= 0.25
		"l":
			p.x += 0.25
		"o":
			p.y += 0.25

	return p


func _innenleitung(
	key: String,
	abgang: String,
	y: float
) -> void:
	if not _anschluesse.has(key):
		return

	var ziel: Vector3 = _anschluesse[key]
	var anfang := _dosenpunkt(abgang)

	var weg: Array[Vector3] = [
		anfang,
		Vector3(anfang.x, y, anfang.z),
		Vector3(ziel.x, y, anfang.z),
		Vector3(ziel.x, y, ziel.z),
		ziel,
	]

	_kabel("d_innen." + abgang, key + ".strom", weg, 0.022)


func _brueckenleitung(
	key: String,
	abgang: String,
	y: float,
	gang_x: float,
	gang_y: float
) -> void:
	if not _anschluesse.has(key):
		return

	var ziel: Vector3 = _anschluesse[key]
	var anfang := _dosenpunkt(abgang)

	# Vor der Bugwand absenken. Im Durchgang innerhalb der
	# lichten Breite bleiben. Erst in der Brücke wieder verzweigen.
	var verteiler_y := 1.45 - absf(gang_x) * 0.10

	var weg: Array[Vector3] = [
		anfang,
		Vector3(anfang.x, y, anfang.z),
		_p(anfang.x, y, 26.81),
		_p(gang_x, y, 26.81),
		_p(gang_x, gang_y, 26.81),
		_p(gang_x, gang_y, 27.12),
		_p(gang_x, gang_y, 28.27),
		_p(gang_x, gang_y, 28.57),
		_p(gang_x, verteiler_y, 28.57),
		_p(ziel.x, verteiler_y, 28.57),
		Vector3(ziel.x, verteiler_y, ziel.z),
		ziel,
	]

	_kabel("d_innen." + abgang, key + ".strom", weg, 0.022)


# --------------------------------------------------------------------
# Außenleitungen
# --------------------------------------------------------------------

func _aussenleitungen() -> void:
	if _dach == -INF:
		return

	# Die Leitungen verlassen die Halle gebündelt an der
	# oberen Heckkante der Steuerbordluke.
	if _anschluesse.has("traktor"):
		_dachleitung("traktor", 0, 10.4)

	if _anschluesse.has("arm"):
		_dachleitung("arm", 1, 20.4)

	if _anschluesse.has("ring"):
		_ringleitung()


func _lukenkabel(i: int) -> Array[Vector3]:
	var spur := float(i) * 0.065
	var s := 19.83 + spur
	var y := 0.51 - spur

	var weg: Array[Vector3] = [
		_ausgang + Vector3(0, 0, -0.25),
		_p(3.345, 1.4, s),
		_p(3.345, y, s),
		_p(3.68, y, s),
		_p(4.22, y, s),
		_p(5.18, y, s),
		_p(5.58 + spur, y, s),
	]

	return weg


func _dachleitung(key: String, i: int, s: float) -> void:
	var ziel: Vector3 = _anschluesse[key]
	var weg := _lukenkabel(i)

	var spur := float(i) * 0.065
	var x := RUMPF_X + 0.18 + spur
	var luke_s := 19.83 + spur

	# Die Steigleitung bleibt außerhalb der Bordwand.
	# Über der maximalen Dachhöhe führt sie nach vorn oder hinten.
	var hoch := maxf(
		_dach,
		_dachflaeche(0.0, s, 0.8, 0.8)
	) + 0.10 + spur

	weg.push_back(_p(x, 1.2, luke_s))
	weg.push_back(_p(x, hoch, luke_s))
	weg.push_back(_p(3.52 + spur, hoch, luke_s))
	weg.push_back(_p(3.52 + spur, hoch, s))
	weg.push_back(Vector3(ziel.x + 0.24, hoch, ziel.z))
	weg.push_back(Vector3(ziel.x + 0.24, ziel.y, ziel.z))
	weg.push_back(ziel)

	_kabel("d_aussen.r", key + ".strom", weg, 0.026)


func _ringleitung() -> void:
	var ziel: Vector3 = _anschluesse["ring"]
	var weg := _lukenkabel(2)

	var s := 19.96
	var hoch := _dach + 0.26

	# Hinter dem Greifarm über das Dach zur Backbordwand.
	# Erst außerhalb der Hülle auf die Höhe des Rings absinken.
	weg.push_back(_p(5.71, hoch, s))
	weg.push_back(_p(5.71, hoch, 18.85))
	weg.push_back(_p(-5.71, hoch, 18.85))
	weg.push_back(_p(-5.71, hoch, 24.0))
	weg.push_back(_p(-5.71, 1.22, 24.0))
	weg.push_back(Vector3(-5.71, ziel.y, ziel.z))
	weg.push_back(ziel)

	_kabel("d_aussen.r", "ring.strom", weg, 0.026)


func _kabel(
	von: String,
	nach: String,
	punkte: Array[Vector3],
	r: float
) -> void:
	var weg: Array[Vector3] = []

	for p: Vector3 in punkte:
		if weg.is_empty() or weg[-1].distance_to(p) > 0.005:
			weg.push_back(p)

	if weg.size() >= 2:
		_z.kabel(von, nach, weg, r)


# --------------------------------------------------------------------
# Stellwerk
# --------------------------------------------------------------------

func _stufen(
	namen: Array,
	folgen: Array,
	start := 0,
	schaltet := false
) -> Dictionary:
	var q := {
		"stufen": namen,
		"folge": folgen,
		"start": start,
	}

	if schaltet:
		q["an"] = true

	return q


func _geraet(
	key: String,
	titel: String,
	last: float,
	rang: float,
	einstellungen: Dictionary,
	art := "",
	ein := true,
	teilname := "",
	strom := true,
	bedienbar := true
) -> Netz.Geraet:
	var teil := key if teilname.is_empty() else teilname
	var n := teile.get(teil) as Node3D

	if not is_instance_valid(n):
		push_warning("Werftschiff: Gerät fehlt: " + titel)
		return null

	var g := _werk.geraet(key, titel)
	g.node = n
	g.koerper = true
	g.an = ein
	g.braucht = {"strom": key + ".strom"} if strom else {}

	var daten := {
		"titel": titel,
		"last": last,
		"rang": rang,
		"einstellungen": einstellungen,
	}

	_werk.anlegen(g, key if art.is_empty() else art, daten)

	if bedienbar:
		_l.pulte.push_back({"node": n, "geraet": g})

	return g


func _geraete() -> void:
	_geraet("verpackung", "Verpackungsstation", 5.0, 60.0, {
		"Programm": _stufen(
			["aus", "Wickeln"],
			["Drehteller steht", "Wickelt das Ladegut ein"]
		),
	})

	_geraet("schweissarm", "Schweißarm", 6.0, 62.0, {
		"Betrieb": _stufen(
			["aus", "Naht"],
			["Schweißkopf steht", "Schweißkopf zieht eine Naht"]
		),
	})

	if teile.has("traktor_schale"):
		_geraet("traktor", "Traktorschale", 8.0, 63.0, {
			"Zug": _stufen(
				["aus", "ziehen", "stoßen"],
				["Feld aus", "Zieht Teile zur Schale", "Drückt Teile von der Schale weg"]
			),
			"Reichweite": _stufen(
				["nah", "mittel", "weit"],
				["Kurzes Feld", "Mittlere Reichweite", "Große Reichweite"],
				1
			),
		}, "traktor", true, "traktor_schale")

	_geraet("ring", "Traktorring", 6.0, 64.0, {
		"Zug": _stufen(
			["aus", "zum Bug", "zum Heck"],
			["Feld aus", "Fördert zum Bug", "Fördert zum Heck"]
		),
	}, "ring", true, "traktor_ring")

	_geraet("stase", "Stasefeld", 12.0, 61.0, {
		"Feld": _stufen(
			["aus", "träge", "voll"],
			[
				"Loses treibt frei",
				"Alles im Rahmen kriecht höchstens 6 cm/s",
				"Alles im Rahmen steht still, auch Bruchstücke",
			]
		),
	}, "stasefeld")

	_armgeraete()

	_geraet("monitorwand", "Monitorwand", 2.0, 40.0, {
		"Programm": _stufen(
			["Geräte", "Strom", "Vorräte"],
			[
				"Zeigt die Betriebszustände",
				"Zeigt Erzeugung und Verbrauch",
				"Zeigt die vorhandenen Vorräte",
			]
		),
	})

	_geraet(
		"skalenwand", "Skalenwand", 1.0, 41.0,
		{}, "skalenwand"
	)


func _armgeraete() -> void:
	# Bis zum Einbau des Arms bleibt sein Anschluss am Marker.
	# Der Marker wird nicht als schneidbarer Körper behandelt.
	if teile.has("arm"):
		_geraet("arm", "Armantrieb", 10.0, 65.0, {
			"Antrieb": _stufen(
				["aus", "ein"],
				["Arm steht", "Arm betriebsbereit"],
				0, true
			),
		}, "arm", false)
	elif teile.has("arm_ort"):
		var antrieb := _werk.geraet("arm", "Armantrieb")
		antrieb.node = teile["arm_ort"]
		antrieb.koerper = false
		antrieb.an = false
		antrieb.braucht = {"strom": "arm.strom"}
		antrieb.sperre = "Greifarm fehlt"

		_werk.anlegen(antrieb, "arm", {
			"titel": "Armantrieb",
			"last": 10.0,
			"rang": 65.0,
			"einstellungen": {
				"Antrieb": _stufen(
					["aus", "ein"],
					["Arm steht", "Arm betriebsbereit"],
					0, true
				),
			},
		})

	var pult := _geraet(
		"pult_arm", "Armpult", 1.0, 20.0,
		{}, "kranpult"
	)

	if pult != null:
		pult.pult = "arm"
		pult.steuert = ["arm"]

		if teile.has("greifarm"):
			pult.set_meta("rig", teile["greifarm"])
			pult.set_meta("hinweis", "B: Greifarm steuern")

		if not teile.has("greifarm"):
			pult.sperre = "Greifarm fehlt"

	# Der Kopfwechsel hat keine eigene Last.
	# Der Wahlschalter sitzt am selben Pult wie die Armsteuerung.
	_geraet("kopf", "Werkzeugkopf", 0.0, 20.0, {
		"Kopf": _stufen(
			["Zange", "Kralle", "Saugnapf"],
			[
				"Greift mit zwei Backen",
				"Umfasst loses Schrottgut",
				"Hält an einer glatten Fläche",
			]
		),
	}, "kopf", true, "pult_arm", false)

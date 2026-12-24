class_name Hideout
extends RefCounted
## Der Unterschlupf: Werkstatt in einem Asteroiden, aussen am Fels der Crewtrakt aus Containern mit Dock.
## Grundriss des Trakts nach der Skizze des Autors: Flur in der Mitte, Kabinen auf einer Seite, Kueche und Funkraum gegenueber.

const AT := Vector3(-54, -17, 22)
const BOX := AABB(Vector3(-17, -3, -5), Vector3(36, 6, 24))
const TRACT := AABB(Vector3(-11.2, -1.8, 17), Vector3(9.8, 7.0, 22.4))   ## beide Etagen
const ROCK := "asteroid_2"
const ROCK_SCALE := 3.4
## Kabinen: Name, z von/bis, Tuer z von/bis, Fenstermitte z, Fensterbreite, Huellenebene x, Bettenart
const CABINS := [["b_k1", 18.2, 20.6, 18.95, 19.95, 19.4, 1.5, -1.68, 1], ["b_k2", 21.0, 23.4, 21.2, 22.2, 21.75, 1.2, -1.56, 2], ["b_k3", 23.8, 26.2, 24.55, 25.55, 25.0, 1.5, -1.68, 1], ["b_k4", 26.6, 29.0, 26.8, 27.8, 27.35, 1.2, -1.6, 2]]


func cells(lv: Level) -> void:
	var z := Vector3.ZERO
	for q: Array in [["b_stollen", Vector3(7.8, -1.1, -1.1), Vector3(16.2, 1.1, 1.1), "stollen", Vector3.RIGHT], ["b_tuer2", Vector3(7.4, -1, -0.8), Vector3(7.8, 1, 0.8), "tuer", z],
			["b_schleuse", Vector3(4.4, -1.3, -1.3), Vector3(7.4, 1.3, 1.3), "basis", z], ["b_tuer1", Vector3(4, -1, -0.8), Vector3(4.4, 1, 0.8), "tuer", z],
			["b_raum", Vector3(-4, -1.6, -3.5), Vector3(4, 1.6, 3.5), "basis", z], ["b_tuer3", Vector3(-4.4, -1, -0.8), Vector3(-4, 1, 0.8), "tuer", z],
			["b_kehre", Vector3(-7.4, -1.2, -1.2), Vector3(-4.4, 1.2, 1.2), "basis", z], ["b_gang2", Vector3(-7.1, -1.1, 1.2), Vector3(-4.9, 1.1, 17.6), "stollen", z],
			["b_versteck", Vector3(-9.2, -0.8, -0.8), Vector3(-7.8, 0.8, 0.8), "stollen", z],
			# Crewtrakt
			["b_flur", Vector3(-6.9, -1.1, 17.6), Vector3(-5.1, 1.1, 30.6), "trakt", z], ["b_t_schl", Vector3(-6.8, -1, 30.6), Vector3(-5.2, 1, 31), "tuer", z],
			["b_schleuse2", Vector3(-6.9, -1.1, 31), Vector3(-5.1, 1.1, 33), "trakt", z], ["b_f_dock", Vector3(-6.8, -0.9, 33), Vector3(-5.2, 0.9, 33.45), "tuer", Vector3.BACK],
			["b_eck", Vector3(-4.7, -1.2, 29.4), Vector3(-2.1, 1.2, 32.8), "kabine", z], ["b_t_eck", Vector3(-5.1, -1.1, 29.5), Vector3(-4.7, 0.9, 30.5), "tuer", z],
			["b_f_eck1", Vector3(-2.1, -0.15, 30.35), Vector3(-1.45, 0.85, 31.85), "tuer", Vector3.RIGHT], ["b_f_eck2", Vector3(-4.25, -0.5, 32.8), Vector3(-2.55, 0.9, 33.27), "tuer", Vector3.BACK],
			["b_k5", Vector3(-10.1, -1.2, 18.4), Vector3(-7.3, 1.2, 21), "kabine", z], ["b_t_k5", Vector3(-7.3, -1.1, 18.7), Vector3(-6.9, 0.9, 19.7), "tuer", z], ["b_f_k5", Vector3(-10.57, -0.15, 18.5), Vector3(-10.1, 0.85, 19.7), "tuer", Vector3.LEFT],
			["b_funk", Vector3(-10.1, -1.2, 21.4), Vector3(-7.3, 1.2, 27), "trakt", z], ["b_t_funk", Vector3(-7.3, -1.1, 23.6), Vector3(-6.9, 0.9, 24.8), "tuer", z], ["b_f_funk", Vector3(-10.65, -0.15, 23.45), Vector3(-10.1, 0.85, 24.95), "tuer", Vector3.LEFT],
			["b_kueche", Vector3(-10.7, -1.2, 27.4), Vector3(-7.3, 1.2, 32.8), "kabine", z], ["b_t_kueche", Vector3(-7.3, -1.1, 28), Vector3(-6.9, 0.9, 29.4), "tuer", z],
			["b_f_kueche1", Vector3(-11.17, -0.15, 28.35), Vector3(-10.7, 0.85, 29.85), "tuer", Vector3.LEFT], ["b_f_kueche2", Vector3(-9.85, -0.5, 32.8), Vector3(-8.15, 0.9, 33.25), "tuer", Vector3.BACK],
			# Obergeschoss: Steigluke aus dem Flur, Waschraum, Vorratslager, Aufenthaltsraum, Ausguck ueber dem Dock
			["b_o_luke", Vector3(-6.15, 1.1, 25.2), Vector3(-5.2, 2.1, 26.6), "tuer", z], ["b_o_flur", Vector3(-6.9, 2.1, 21.6), Vector3(-5.1, 4.3, 30.6), "trakt", z],
			["b_o_wasch", Vector3(-10.1, 2.1, 21.4), Vector3(-7.3, 4.5, 25), "kabine", z], ["b_t_o_wasch", Vector3(-7.3, 2.2, 22.6), Vector3(-6.9, 4.2, 23.7), "tuer", z], ["b_f_o_wasch", Vector3(-10.6, 3.2, 22.6), Vector3(-10.1, 4.0, 23.6), "tuer", Vector3.LEFT],
			["b_o_lager", Vector3(-4.7, 2.1, 23.8), Vector3(-2.1, 4.5, 28.4), "trakt", z], ["b_t_o_lager", Vector3(-5.1, 2.2, 26.8), Vector3(-4.7, 4.2, 27.9), "tuer", z], ["b_f_o_lager", Vector3(-2.1, 3.1, 25.5), Vector3(-1.52, 4.0, 26.7), "tuer", Vector3.RIGHT],
			["b_o_wohn", Vector3(-10.4, 2.1, 25.4), Vector3(-7.3, 4.5, 31.6), "kabine", z], ["b_t_o_wohn", Vector3(-7.3, 2.2, 27.4), Vector3(-6.9, 4.2, 28.8), "tuer", z], ["b_f_o_wohn", Vector3(-10.97, 2.7, 28.6), Vector3(-10.4, 4.0, 31.0), "tuer", Vector3.LEFT],
			["b_t_o_aus", Vector3(-6.7, 2.2, 30.6), Vector3(-5.3, 4.2, 31.2), "tuer", z], ["b_o_ausguck", Vector3(-7.4, 2.1, 31.2), Vector3(-4.6, 4.5, 34), "kabine", z], ["b_f_o_aus", Vector3(-7.1, 2.5, 34), Vector3(-4.9, 4.2, 34.55), "tuer", Vector3.BACK]]:
		lv._cell(q[0], AT + q[1], AT + q[2], q[3], q[4])
	for q: Array in CABINS:
		lv._cell(q[0], AT + Vector3(-4.7, -1.2, q[1]), AT + Vector3(-2.1, 1.2, q[2]), "kabine")
		lv._cell("b_t_" + q[0], AT + Vector3(-5.1, -1.1, q[3]), AT + Vector3(-4.7, 0.9, q[4]), "tuer")
		lv._cell("b_f_" + q[0], AT + Vector3(-2.1, -0.15, q[5] - q[6] * 0.5), AT + Vector3(q[7] + 0.05, 0.85, q[5] + q[6] * 0.5), "tuer", Vector3.RIGHT)


## Aussenhaut: jeder Container in seiner eigenen Farbe, leicht versetzt.
func hull(lv: Level) -> void:
	var out: Array[Builder.Cell] = []
	for q: Array in [["hals", Vector3(-7.4, -1.5, 14.5), Vector3(-4.6, 1.5, 17.6), "c_rost"], ["flurhuelle", Vector3(-7.2, -1.55, 17.6), Vector3(-5, 1.55, 33.4), "c_grau"],
			["c1", Vector3(-5, -1.62, 17.78), Vector3(-1.68, 1.62, 20.8), "c_gruen"], ["c2", Vector3(-5, -1.62, 20.8), Vector3(-1.56, 1.7, 23.6), "c_creme"],
			["c3", Vector3(-5, -1.66, 23.6), Vector3(-1.68, 1.62, 26.4), "c_rot"], ["c4", Vector3(-5, -1.62, 26.4), Vector3(-1.6, 1.68, 29.2), "c_gruen"], ["c5", Vector3(-5, -1.7, 29.2), Vector3(-1.5, 1.64, 33.22), "c_grau"],
			["c6", Vector3(-10.52, -1.62, 17.98), Vector3(-7.2, 1.66, 21.2), "c_rot"], ["c7", Vector3(-10.6, -1.66, 21.2), Vector3(-7.2, 1.62, 27.2), "c_gruen"], ["c8", Vector3(-11.12, -1.62, 27.2), Vector3(-7.2, 1.7, 33.2), "c_creme"],
			["o1", Vector3(-5, 1.5, 23.4), Vector3(-1.56, 4.92, 28.8), "c_grau"], ["o2", Vector3(-7.2, 1.45, 21.2), Vector3(-5, 4.72, 31), "c_rost"], ["o3", Vector3(-10.56, 1.5, 21), Vector3(-7.2, 4.9, 25.2), "c_creme"], ["o4", Vector3(-10.92, 1.52, 25.2), Vector3(-7.2, 4.96, 32), "c_gruen"], ["o5", Vector3(-7.8, 1.4, 31), Vector3(-4.2, 4.9, 34.5), "c_rot"]]:
		out.push_back(Builder.Cell.new("trakt_" + q[0], AT + q[1], AT + q[2], q[3]))
	for c in out:
		var h := Builder.build(c, Builder.faces(out, c, lv.cells), 1.0, lv.rng, lv.walls)
		h.set_meta("draussen", true)
		lv.add_child(h)


func fill(lv: Level) -> void:
	# Fels ringsum. Innen sieht man ihn nicht, die Stollen stossen hindurch.
	if lv.has_mesh("basisfels"):
		var n := lv._static("basisfels", AT + Vector3(-1.5, 0, 0))
		n.set_meta("draussen", true)
		(n.get_child(n.get_child_count() - 1) as MeshInstance3D).material_override = Look.variant(0.2, 0.35, 0.0)
	_workshop(lv)
	_tract(lv)
	_upstairs(lv)
	_outside(lv)
	_belongings(lv)


func _put(lv: Level, id: String, at: Vector3, yaw := 0.0, solid := true) -> Node3D:
	var n := lv._static(id, AT + at, Vector3(0, yaw, 0), 1.0, solid)
	if n and not lv._outer: # durchs Fenster reicht es, die Einrichtung aus der Naehe zu sehen
		(n.get_child(n.get_child_count() - 1) as MeshInstance3D).visibility_range_end = 20.0
	return n


func _loose(lv: Level, id: String, title: String, kg: float, at: Vector3) -> void:
	if not lv.has_mesh(id):
		return
	var l := Loot.make(id, title, kg, 4)
	l.position = AT + at
	l.rotation = Vector3(lv.rng.randf() * 0.5, lv.rng.randf() * TAU, lv.rng.randf() * 0.5)
	l.angular_velocity = Vector3(0.05, 0.08, -0.03)
	lv.add_child(l)


func _glow(lv: Level, at: Vector3, c: Color, e: float, r: float, broken := false) -> void:
	lv._lamp(AT + at, Vector3.ZERO, c, e, r, broken, false).light_specular = 0.3


const WARM := Color(1.0, 0.76, 0.45)
const SOFT := Color(1.0, 0.84, 0.64)


## Der alte Teil im Fels: Schleuse, Werkstatt, Stollen.
func _workshop(lv: Level) -> void:
	for q: Vector3 in [Vector3(7.6, 0, 0), Vector3(4.2, 0, 0), Vector3(-4.2, 0, 0)]:
		_put(lv, "schott_rahmen", q, 90, false)
	# Eingang: breiter Rahmen und zwei Lampen, damit man ihn von weitem findet
	var rim := _put(lv, "schott_rahmen", Vector3(16.15, 0, 0), 90, false)
	if rim:
		rim.scale = Vector3(1.42, 1.13, 1.6)
	for z: float in [-1.7, 1.7]:
		_put(lv, "grubenlampe", Vector3(16.3, 0.9, z), 0, false)
		lv._lamp(AT + Vector3(17.0, 1.2, z), Vector3.ZERO, Color(1.0, 0.7, 0.35), 2.2, 7.0, false, false)
	_put(lv, "ofen", Vector3(-3.5, -0.93, -2.2), -90)
	_put(lv, "kistenregal", Vector3(-2.2, -0.68, 3.2))
	_put(lv, "werkbank", Vector3(1.9, -1.1, 3.1))
	_put(lv, "rundfenster", Vector3(-1.4, 0.3, -3.38), 180, false)
	_put(lv, "bordcomputer", Vector3(3.6, -1.0, 1.9), 90)
	_put(lv, "dock_giesspfanne", Vector3(2.5, -0.48, -2.2))
	_put(lv, "dock_schaltpult", Vector3(-0.2, -1.04, -3.2), 180)
	_put(lv, "dock_kranhaken", Vector3(0.5, 0.78, 0.3), 25)
	for q: Vector3 in [Vector3(-3.4, 0, 2.6), Vector3(3.5, 0, -0.95)]:
		_put(lv, "felsstuetze", q)
	_put(lv, "spind", Vector3(4.75, -0.33, -1.0), 180)
	for q: Array in [[Vector3(0.4, 1.3, -0.9), 3.4, 8.0], [Vector3(-2.6, 1.3, 2.2), 1.6, 5.0], [Vector3(-5.9, 0.95, 0), 1.6, 5.0], [Vector3(5.9, 1.05, 0), 1.6, 4.5], [Vector3(11, 0.85, 0), 1.2, 6.0], [Vector3(15, 0.85, 0), 1.6, 7.0], [Vector3(-8.5, 0.5, 0), 0.7, 2.5],
			[Vector3(-6, 0.85, 5.5), 1.2, 5.5], [Vector3(-6, 0.85, 11), 1.2, 5.5]]:
		_put(lv, "grubenlampe", q[0], 0, false)
		_glow(lv, q[0] + Vector3(0, 0.2, 0), WARM, q[1], q[2], (q[0] as Vector3).z == 11.0)
	_glow(lv, Vector3(-2.9, -0.5, -2.2), Color(1.0, 0.45, 0.15), 1.5, 3.5, true)
	lv._run(AT + Vector3(-5.1, 1.0, 1.6), AT + Vector3(-5.1, 1.0, 17.2), 6, Vector3.DOWN, 1.14, 0.026)


## Einrichtung der Container. Rueckseiten der Moebel liegen bei +Z.
func _tract(lv: Level) -> void:
	for q: Array in CABINS:
		var z0: float = q[1]
		var z1: float = q[2]
		var dz: float = (q[3] + q[4]) * 0.5
		_put(lv, "k_kabinentuer", Vector3(-5.15, -0.13, dz + 1.02), 90)
		_put(lv, "g_deckenleuchte", Vector3(-3.4, 1.13, (z0 + z1) * 0.5), 90, false)
		_glow(lv, Vector3(-3.5, 0.95, (z0 + z1) * 0.5), SOFT, 1.5, 4.2, q[0] == "b_k3")
		if q[8] == 1:
			_put(lv, "k_bett", Vector3(-2.6, -0.75, z0 + 1.05), 90)
			_put(lv, "k_schrank", Vector3(-3.75, -0.2, z1 - 0.27))
			_put(lv, "k_schreibtisch", Vector3(-3.95, -0.7, z0 + 0.35), 180)
			_put(lv, "k_plakat", Vector3(-3.75, 0.5, z0 + 0.03), 180, false)
			_put(lv, "k_gelenklampe", Vector3(-2.35, 0.35, z0 + 0.24), 180, false)
			_put(lv, "k_vorhangfenster", Vector3(-2.2, 0.35, q[5]), 90, false)
			_loose(lv, "k_eimer", "Papierkorb", 0.8, Vector3(-4.2, -0.6, z1 - 0.9))
		else:
			_put(lv, "k_hochbett", Vector3(-3.17, -0.13, z1 - 0.52))
			_put(lv, "k_nachttisch", Vector3(-2.75, -0.93, z0 + 0.22), 180)
			_put(lv, "k_wandlamellen", Vector3(-3.3, 0.35, z0 + 0.08), 180, false)
	# Kabine 5 gegenueber
	_put(lv, "k_kabinentuer", Vector3(-6.85, -0.13, 20.22), -90)
	_put(lv, "k_hochbett", Vector3(-8.75, -0.13, 20.47))
	_put(lv, "k_nachttisch", Vector3(-9.4, -0.93, 18.62), 180)
	_put(lv, "k_plakat", Vector3(-8.4, 0.35, 18.43), 180, false)
	_glow(lv, Vector3(-8.7, 0.95, 19.4), SOFT, 1.5, 4.2)
	_put(lv, "g_deckenleuchte", Vector3(-8.7, 1.13, 19.4), 90, false)
	# Eckraum: auf der Skizze leer, nur ein Sessel vor dem Fenster
	_loose(lv, "k_kugelsessel", "Kugelsessel", 11.0, Vector3(-3.4, -0.55, 31.6))
	_glow(lv, Vector3(-3.4, 0.9, 31.0), SOFT, 1.2, 4.5, true)
	_put(lv, "g_deckenleuchte", Vector3(-3.4, 1.13, 31.0), 90, false)
	# Kueche
	_put(lv, "g_rundtisch", Vector3(-9.2, -0.8, 29.1))
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		_put(lv, "g_drehhocker", Vector3(-9.2 + cos(a) * 1.08, -0.92, 29.1 + sin(a) * 1.08), k * 47.0)
	_put(lv, "g_kuechenzeile", Vector3(-10.36, -0.14, 31.5), -90)
	_put(lv, "g_theke", Vector3(-8.75, -0.7, 30.75))
	_put(lv, "g_kuehlschrank", Vector3(-7.69, -0.35, 32.43))
	_put(lv, "g_wassertank", Vector3(-7.62, -0.54, 31.4), 90)
	_put(lv, "g_feuerloescher", Vector3(-7.44, -0.2, 30.2), 90)
	for z: float in [29.1, 31.7]:
		_put(lv, "g_deckenleuchte", Vector3(-9.1, 1.13, z), 90, false)
		_glow(lv, Vector3(-9.1, 0.9, z), SOFT, 2.0, 5.0)
	# Funkraum
	for z: float in [22.6, 25.85]:
		_put(lv, "g_leitplatz", Vector3(-9.63, -0.19, z), -90)
		_put(lv, "g_leitstuhl", Vector3(-8.6, -0.57, z), 80)
	_put(lv, "g_funkgestell", Vector3(-8.1, -0.32, 21.79), 180)
	_put(lv, "g_funkgestell", Vector3(-8.1, -0.32, 26.61))
	_put(lv, "g_kartenwand", Vector3(-7.34, 0.2, 25.75), 90, false)
	_put(lv, "g_deckenleuchte", Vector3(-8.7, 1.13, 24.2), 90, false)
	_glow(lv, Vector3(-8.6, 0.9, 24.2), Color(0.75, 0.95, 0.85), 1.7, 5.0)
	# Flur und Schleuse
	_glow(lv, Vector3(-6, 0.7, 16.4), SOFT, 1.0, 4.0)
	_put(lv, "c_schild", Vector3(-6, 0.78, 17.66), 0, false)
	_put(lv, "hakenleiste", Vector3(-6.83, 0.55, 26.1), -90, false)
	_put(lv, "g_feuerloescher", Vector3(-5.24, -0.2, 28.55), 90)
	for z: float in [19.6, 24.2, 28.6]:
		_put(lv, "g_deckenleuchte", Vector3(-6, 1.03, z), 90, false)
		_glow(lv, Vector3(-6, 0.85, z), SOFT, 1.3, 4.6, z == 24.2)
	_put(lv, "dock_schaltpult", Vector3(-5.36, -0.54, 32.3), 90)
	_glow(lv, Vector3(-6, 0.8, 32), Color(0.6, 1.0, 0.75), 1.0, 3.5)
	_put(lv, "schott_rahmen", Vector3(-6, 0, 30.8), 0, false)
	for q: Array in [[Vector3(-6.3, 1.0, 18), Vector3(-6.3, 1.0, 30.2), 5]]:
		lv._run(AT + q[0], AT + q[1], q[2], Vector3.DOWN, 1.1, 0.02)


## Zweite Etage: hier wurde gewaschen, gelagert, gefaulenzt und nach Schiffen Ausschau gehalten.
func _upstairs(lv: Level) -> void:
	_put(lv, "o_leiter", Vector3(-5.68, 1.3, 26.48))
	for z: float in [22.4, 28.6]:
		_put(lv, "g_deckenleuchte", Vector3(-6, 4.23, z), 90, false)
		_glow(lv, Vector3(-6, 4.05, z), SOFT, 1.3, 4.8, z == 22.4)
	_put(lv, "hakenleiste", Vector3(-6.83, 3.7, 25.0), -90, false)
	lv._run(AT + Vector3(-6.55, 4.2, 22.0), AT + Vector3(-6.55, 4.2, 30.2), 5, Vector3.DOWN, 1.12, 0.022)
	# Waschraum
	_put(lv, "o_waschplatz", Vector3(-9.1, 3.05, 24.74))
	_put(lv, "o_waschmaschine", Vector3(-7.72, 2.58, 24.62))
	_put(lv, "o_dusche", Vector3(-9.6, 3.18, 21.9), 180)
	_put(lv, "o_toilette", Vector3(-8.35, 2.6, 21.8), 180)
	_put(lv, "g_deckenleuchte", Vector3(-8.7, 4.43, 23.2), 90, false)
	_glow(lv, Vector3(-8.7, 4.2, 23.2), Color(0.8, 0.95, 0.9), 1.6, 4.8)
	# Vorratslager
	_put(lv, "o_vorratsregal", Vector3(-3.4, 3.1, 28.13))
	_put(lv, "o_vorratsregal", Vector3(-3.4, 3.1, 24.07), 180)
	_put(lv, "g_wassertank", Vector3(-2.4, 2.76, 25.0), 90)
	_put(lv, "g_deckenleuchte", Vector3(-3.4, 4.43, 26.1), 90, false)
	_glow(lv, Vector3(-3.4, 4.2, 26.1), SOFT, 1.5, 5.0, true)
	_loose(lv, "k_eimer", "Eimer", 0.8, Vector3(-3.9, 2.6, 25.4))
	# Aufenthaltsraum mit grossem Fenster
	_put(lv, "o_sofa", Vector3(-7.78, 2.53, 30.35), 90)
	_put(lv, "o_kistentisch", Vector3(-9.0, 2.31, 30.35), 90)
	_put(lv, "o_kicker", Vector3(-9.05, 2.56, 26.6))
	_put(lv, "k_plakat", Vector3(-8.6, 3.6, 25.43), 180, false)
	_put(lv, "g_kartenwand", Vector3(-7.34, 3.55, 26.45), 90, false)
	for z: float in [26.8, 30.2]:
		_put(lv, "g_deckenleuchte", Vector3(-8.8, 4.43, z), 90, false)
		_glow(lv, Vector3(-8.8, 4.2, z), WARM, 1.5, 5.0)
	# Ausguck ueber dem Dock
	_put(lv, "o_fernrohr", Vector3(-5.6, 2.8, 33.1), 180)
	_put(lv, "g_leitstuhl", Vector3(-6.7, 2.73, 32.3), 170)
	_put(lv, "dock_schaltpult", Vector3(-7.13, 2.65, 33.3), -90)
	_glow(lv, Vector3(-6, 4.1, 32.2), Color(0.7, 0.85, 1.0), 1.0, 4.5)


## Ein Teil zwischen zwei Punkten, aus Stuecken von hoechstens 4 m.
func _strut(lv: Level, a: Vector3, b: Vector3) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 4.2))
	for k in n:
		var s := lv._static("c_strebe", AT + a.lerp(b, (k + 0.5) / n))
		if s == null:
			return
		s.transform = Transform3D(MeshKit.basis_y((b - a).normalized()) * Basis.from_scale(Vector3(1, a.distance_to(b) / n / 4.0, 1)), s.position)


func _on_rock(lv: Level, id: String, at: Vector3, out: Vector3, sink := 0.25) -> void:
	var n := lv._static(id, AT + at)
	if n:
		var d := (load("res://assets/meshes/%s.res" % id) as Mesh).get_aabb().size.z
		n.transform = Transform3D(Basis.looking_at(out.normalized(), Vector3.UP if absf(out.normalized().y) < 0.9 else Vector3.RIGHT), AT + at + out.normalized() * (d * 0.5 - sink))


## Alles, was aussen am Trakt haengt: Streben im Fels, Aggregate, Fenster, Dock mit Kapsel.
func _outside(lv: Level) -> void:
	lv._outer = true
	for q: Array in [[Vector3(-3.4, -1.65, 23), Vector3(-3.4, -4.91, 16.42)], [Vector3(-8.6, -1.65, 19.2), Vector3(-8.6, -5.4, 11.43)], [Vector3(-8.6, -1.65, 24), Vector3(-8.6, -9.63, 12.98)], [Vector3(-3.4, 1.65, 19), Vector3(-3.4, 3.52, 16.07)], [Vector3(-9, 1.65, 21), Vector3(-9, 4.99, 15.79)]]:
		_strut(lv, q[0], q[1])
		_on_rock(lv, "c_felsanker", q[1], q[0] - q[1], 0.35)
	for q: Array in [["c_dachkasten_a", Vector3(-3.4, 1.97, 19.3), 0], ["c_dachkasten_b", Vector3(-3.3, 1.97, 22.2), 90], ["c_dachkasten_a", Vector3(-3.3, 5.25, 26.6), 90], ["c_antennenreihe", Vector3(-8.9, 5.72, 23.2), 90], ["c_dachkasten_b", Vector3(-9.2, 5.24, 29.4), 0]]:
		_put(lv, q[0], q[1], q[2])
	for q: Array in [["c_lamellen", Vector3(-3.35, -0.4, 17.72), 0.0], ["c_lamellen", Vector3(-10.68, 0.5, 21.95), 90.0], ["c_lamellen", Vector3(-10.68, -0.6, 26.5), 90.0], ["c_lamellen", Vector3(-1.62, -1.0, 24.2), -90.0], ["c_schild", Vector3(-1.52, 1.3, 27.4), -90.0]]:
		_put(lv, q[0], q[1], q[2], false)
	# Fenster: Rahmen aussen, zwei vorspringende Kanzeln an der Stirnseite
	for q: Array in CABINS:
		var w := _put(lv, "c_fenster", Vector3(float(q[7]) + 0.03, 0.35, q[5]), -90, false)
		if w and q[8] == 2:
			w.scale = Vector3(0.82, 1, 1)
	for q: Array in [[Vector3(-1.47, 0.35, 31.1), -90.0, 1.0], [Vector3(-10.55, 0.35, 19.1), 90.0, 0.82], [Vector3(-10.63, 0.35, 24.2), 90.0, 1.0], [Vector3(-11.15, 0.35, 29.1), 90.0, 1.0], [Vector3(-10.59, 3.6, 23.1), 90.0, 0.7], [Vector3(-1.53, 3.55, 26.1), -90.0, 0.82]]:
		var w := _put(lv, "c_fenster", q[0], q[1], false)
		if w:
			w.scale = Vector3(q[2], 1, 1)
	for x: float in [-3.4, -9.0]:
		_put(lv, "c_erker", Vector3(x, 0.2, 33.66), 180)
	for q: Vector3 in [Vector3(-1.62, 1.55, 17.9), Vector3(-1.5, 1.5, 33.1), Vector3(-11.05, 1.55, 33.1), Vector3(-1.5, -1.55, 33.1), Vector3(-11.05, -1.5, 33.1), Vector3(-10.5, 1.5, 18.1)]:
		_put(lv, "c_eckbeschlag", q, 0, false)
	for q: Array in [[Vector3(-1.2, 2.0, 29.6), -90.0], [Vector3(-6, 1.18, 34.75), 180.0], [Vector3(-7.5, 5.1, 34.3), 180.0]]:
		_put(lv, "c_strahler", q[0], q[1], false)
	lv._lamp(AT + Vector3(0.6, 2.2, 28), Vector3.ZERO, Color(1.0, 0.78, 0.5), 2.6, 9.0, false, false)
	lv._lamp(AT + Vector3(-3.9, 2.2, 36.2), Vector3.ZERO, Color(1.0, 0.78, 0.5), 2.4, 8.0, false, false)
	# Aggregat auf dem Fels, drei Leitungen zum Trakt
	_on_rock(lv, "c_kabelkasten", Vector3(-13.6, 2.4, 13.3), Vector3(-0.45, 0, 0.9), 0.1)
	for k in 3:
		var c := Cable.strung(PackedVector3Array([AT + Vector3(-13.3, 2.1 + k * 0.28, 14.0), AT + Vector3(-10.45, 0.7 + k * 0.28, 18.3)]), 1.12, Vector3.UP, 0.04)
		c.has_wall = false
		c.was_cut.connect(func(w: Vector3) -> void: lv.cable_cut.emit(w))
		c.set_meta("draussen", true)
		lv.add_child(c)
	# Dock
	_put(lv, "dock_ring", Vector3(-6, 0, 33.6), 180)
	_put(lv, "dock_balg", Vector3(-6, 0, 34.66))
	for x: float in [-7.65, -4.35]:
		_put(lv, "dock_haltearm", Vector3(x, -0.35, 34.4), 90)
	_put(lv, "dock_schlauchbuendel", Vector3(-6, -1.75, 34.9))
	lv.module("dock_kapsel", "Versorgungskapsel", 780, 420, AT + Vector3(-6, 0, 37.4), Vector3(0, 180, 0), [Vector3(1.0, 0.85, 1.7), Vector3(-1.0, 0.85, 1.7), Vector3(1.0, -0.85, 1.7), Vector3(-1.0, -0.85, 1.7)], "Hängt noch am Dock.")
	# Arbeitsgeraet
	_on_rock(lv, "dock_tankrahmen", Vector3(3.2, -2.2, 14.9), Vector3(0.1, 0, 1), 0.3)
	_put(lv, "dock_greifer", Vector3(-14.2, -3.4, 17.4), 35)
	var g := Cable.strung(PackedVector3Array([AT + Vector3(-14.2, -2.3, 17.4), AT + Vector3(-10.4, -1.4, 20.5)]), 1.2, Vector3.DOWN, 0.03)
	g.has_wall = false
	g.set_meta("draussen", true)
	lv.add_child(g)
	lv._outer = false


## Alles, was die Arbeiter zurueckgelassen haben, aus data/hinterlassenschaften.json.
func _belongings(lv: Level) -> void:
	var db: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hinterlassenschaften.json"))
	var who := {}
	for q: Dictionary in db.personen:
		who[q.id] = q
	# Fundort -> [Anfang, Schritt, Ausrichtung]
	var spots := {
		"werkbank": [Vector3(1.25, -0.45, 2.95), Vector3(0.42, 0, 0), 0.0], "regal": [Vector3(-2.8, 0.42, 3.15), Vector3(0.36, 0, 0), 0.0], "schleuse": [Vector3(5.5, -0.9, 1.05), Vector3(0.42, 0, 0), 0.0], "spind": [Vector3(5.35, -0.4, -1.05), Vector3(0.3, 0.18, 0), 180.0], "versteck": [Vector3(-8.8, -0.2, -0.45), Vector3(0.16, 0.05, 0.25), 90.0],
		"kueche": [Vector3(-10.2, -0.12, 30.6), Vector3(0, 0, 0.32), -90.0], "tisch": [Vector3(-9.65, -0.26, 29.0), Vector3(0.22, 0, 0.05), 0.0], "haken": [Vector3(-6.68, 0.3, 25.45), Vector3(0, 0, 0.33), -90.0], "wand": [Vector3(-6.78, 0.3, 21.2), Vector3(0, 0, 0.44), -90.0], "fenster": [Vector3(-9.5, -0.33, 32.95), Vector3(0.45, 0, 0), 180.0]}
	# Schlafplaetze: K1 und K3 je ein Bett, K2, K4 und K5 ein Hochbett (unten, oben)
	var beds := [[Vector3(-2.75, -0.2, 18.7), Vector3(0, 0, 0.3), 90.0], [Vector3(-3.8, -0.45, 22.75), Vector3(0.3, 0, 0), 0.0], [Vector3(-3.8, 0.72, 22.75), Vector3(0.3, 0, 0), 0.0], [Vector3(-2.75, -0.2, 24.3), Vector3(0, 0, 0.3), 90.0],
		[Vector3(-3.8, -0.45, 28.35), Vector3(0.3, 0, 0), 0.0], [Vector3(-3.8, 0.72, 28.35), Vector3(0.3, 0, 0), 0.0], [Vector3(-9.4, -0.45, 20.35), Vector3(0.3, 0, 0), 0.0], [Vector3(-9.4, 0.72, 20.35), Vector3(0.3, 0, 0), 0.0]]
	var used := {}
	for d: Dictionary in db.gegenstaende:
		if not lv.has_mesh(d.id):
			continue
		var p: Dictionary = who[d.person]
		var at: Vector3
		var turn := 0.0
		if d.fundort == "koje":
			var n := int(String(p.koje).trim_prefix("Koje ")) - 1
			var i: int = used.get(d.person, 0)
			used[d.person] = i + 1
			at = beds[n][0] + (beds[n][1] as Vector3) * i
			turn = beds[n][2]
		else:
			var s: Array = spots[d.fundort]
			var i: int = used.get(d.fundort, 0)
			used[d.fundort] = i + 1
			at = s[0] + (s[1] as Vector3) * i
			turn = s[2]
		var l := Loot.make(d.id, d.name, d.gewicht, int(d.wert))
		l.note = d.untersuchen
		l.owner_name = "%s, %s" % [p.name, p.beruf]
		l.position = AT + at
		l.rotation_degrees = Vector3(0, turn + lv.rng.randf_range(-9, 9), 0)
		lv.add_child(l)
		l.mesh_i.visibility_range_end = 14.0

class_name Hideout
extends RefCounted
## Der Unterschlupf: verlassene Arbeiterbasis in einem Asteroiden. Kojen sind Platzhalter bis zum Moodboard.

const AT := Vector3(-54, -17, 22)
const BOX := AABB(Vector3(-17, -3, -5), Vector3(36, 6, 10))
const ROCK := "asteroid_2"
const ROCK_SCALE := 3.4


func cells(lv: Level) -> void:
	for q: Array in [["b_stollen", Vector3(7.8, -1.1, -1.1), Vector3(16.2, 1.1, 1.1), "stollen", Vector3.RIGHT], ["b_tuer2", Vector3(7.4, -1, -0.8), Vector3(7.8, 1, 0.8), "tuer", Vector3.ZERO],
			["b_schleuse", Vector3(4.4, -1.3, -1.3), Vector3(7.4, 1.3, 1.3), "basis", Vector3.ZERO], ["b_tuer1", Vector3(4, -1, -0.8), Vector3(4.4, 1, 0.8), "tuer", Vector3.ZERO],
			["b_raum", Vector3(-4, -1.6, -3.5), Vector3(4, 1.6, 3.5), "basis", Vector3.ZERO], ["b_tuer3", Vector3(-4.4, -1, -0.8), Vector3(-4, 1, 0.8), "tuer", Vector3.ZERO],
			["b_kojen", Vector3(-14, -1.3, -2.4), Vector3(-4.4, 1.3, 2.4), "basis", Vector3.ZERO],
			["b_versteck", Vector3(-15.8, -0.8, -0.8), Vector3(-14.4, 0.8, 0.8), "stollen", Vector3.ZERO]]:
		lv._cell(q[0], AT + q[1], AT + q[2], q[3], q[4])


func fill(lv: Level) -> void:
	# Fels ringsum. Innen sieht man ihn nicht, der Stollen stoesst hindurch.
	if lv.has_mesh("basisfels"):
		var n := lv._static("basisfels", AT + Vector3(-1.5, 0, 0))
		n.set_meta("draussen", true)
		(n.get_child(n.get_child_count() - 1) as MeshInstance3D).material_override = Look.variant(0.2, 0.35, 0.0)
	var put := func(id: String, at: Vector3, rot := Vector3.ZERO, solid := true) -> void: lv._static(id, AT + at, rot, 1.0, solid)
	put.call("schott_rahmen", Vector3(7.6, 0, 0), Vector3(0, 90, 0), false)
	put.call("schott_rahmen", Vector3(4.2, 0, 0), Vector3(0, 90, 0), false)
	put.call("schott_rahmen", Vector3(-4.2, 0, 0), Vector3(0, 90, 0), false)
	# Eingang: breiter Rahmen und zwei Lampen, damit man ihn von weitem findet
	var rim := lv._static("schott_rahmen", AT + Vector3(16.15, 0, 0), Vector3(0, 90, 0), 1.0, false)
	if rim:
		rim.scale = Vector3(1.42, 1.13, 1.6)
	for z: float in [-1.7, 1.7]:
		put.call("grubenlampe", Vector3(16.3, 0.9, z), Vector3.ZERO, false)
		lv._lamp(AT + Vector3(17.0, 1.2, z), Vector3.ZERO, Color(1.0, 0.7, 0.35), 2.2, 7.0, false, false)
	# Gemeinschaftsraum
	put.call("gemeinschaftstisch", Vector3(0.4, -1.18, -0.6))
	for q: Vector3 in [Vector3(-0.6, -1.34, -1.6), Vector3(1.2, -1.34, -1.6), Vector3(0.3, -1.34, 0.5)]:
		put.call("hocker", q)
	put.call("teppich", Vector3(0.4, -1.58, -0.6))
	put.call("ofen", Vector3(-3.5, -0.93, -2.2), Vector3(0, -90, 0))
	put.call("kistenregal", Vector3(-2.2, -0.68, 3.2))
	put.call("werkbank", Vector3(1.9, -1.1, 3.1))
	put.call("kombuese", Vector3(2.2, -0.6, -3.18), Vector3(0, 180, 0))
	put.call("rundfenster", Vector3(0, 0.3, -3.38), Vector3(0, 180, 0), false)
	put.call("hakenleiste", Vector3(-0.2, 0.75, 3.42), Vector3.ZERO, false)
	put.call("bordcomputer", Vector3(3.6, -1.0, 1.9), Vector3(0, 90, 0))
	for q: Vector3 in [Vector3(-3.4, 0, 2.6), Vector3(3.5, 0, -1.9)]:
		put.call("felsstuetze", q)
	# Kojengang: acht Plaetze
	for k in 4:
		for s: float in [-1.0, 1.0]:
			put.call("kabine", Vector3(-5.7 - k * 2.35, -0.18, s * 1.83), Vector3(0, 0 if s > 0 else 180, 0))
	put.call("spind", Vector3(4.75, -0.33, -1.0), Vector3(0, 180, 0))
	for q: Array in [[Vector3(0.4, 1.3, -0.6), 3.4, 8.0], [Vector3(-2.6, 1.3, 2.2), 1.6, 5.0], [Vector3(-6.8, 1.05, 0), 1.8, 5.5], [Vector3(-11.4, 1.05, 0), 1.4, 5.5], [Vector3(5.9, 1.05, 0), 1.6, 4.5], [Vector3(11, 0.85, 0), 1.2, 6.0], [Vector3(15, 0.85, 0), 1.6, 7.0], [Vector3(-15.1, 0.5, 0), 0.7, 2.5]]:
		put.call("grubenlampe", q[0], Vector3.ZERO, false)
		var o := lv._lamp(AT + (q[0] as Vector3) + Vector3(0, 0.2, 0), Vector3.ZERO, Color(1.0, 0.76, 0.45), q[1], q[2], q[2] == 5.5 and (q[0] as Vector3).x < -8.0, false)
		o.light_specular = 0.3
	lv._lamp(AT + Vector3(-2.9, -0.5, -2.2), Vector3.ZERO, Color(1.0, 0.45, 0.15), 1.5, 3.5, true, false)
	_belongings(lv)


## Alles, was die Arbeiter zurueckgelassen haben, aus data/hinterlassenschaften.json.
func _belongings(lv: Level) -> void:
	var db: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hinterlassenschaften.json"))
	var who := {}
	for q: Dictionary in db.personen:
		who[q.id] = q
	# Fundort -> [Anfang, Schritt, Ausrichtung]
	var spots := {
		"kueche": [Vector3(1.45, 0.35, -2.75), Vector3(0.26, 0, 0.0), 180.0], "werkbank": [Vector3(1.25, -0.45, 2.95), Vector3(0.42, 0, 0), 0.0], "tisch": [Vector3(-0.3, -0.65, -0.75), Vector3(0.33, 0, 0.08), 0.0],
		"regal": [Vector3(-2.8, 0.42, 3.15), Vector3(0.36, 0, 0), 0.0], "haken": [Vector3(-0.85, 0.52, 3.2), Vector3(0.32, 0, 0), 0.0], "wand": [Vector3(-3.0, 0.75, -3.4), Vector3(0.42, 0, 0), 180.0],
		"fenster": [Vector3(-0.45, -0.32, -3.2), Vector3(0.32, 0, 0), 180.0], "schleuse": [Vector3(5.5, -0.9, 1.05), Vector3(0.42, 0, 0), 0.0], "spind": [Vector3(5.35, -0.4, -1.05), Vector3(0.3, 0.18, 0), 180.0], "versteck": [Vector3(-15.4, -0.2, -0.45), Vector3(0.16, 0.05, 0.25), 90.0]}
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
			var side := -1.0 if n % 2 == 0 else 1.0
			at = Vector3(-5.9 - (n / 2) * 2.35 + i * 0.32, -0.62, side * 1.75)
			turn = 0.0 if side > 0.0 else 180.0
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

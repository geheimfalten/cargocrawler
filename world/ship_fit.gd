class_name ShipFit
extends RefCounted
## Einrichtung der Schiffe. Rueckseiten der Moebel liegen bei +Z, alle Orte in Schiffsmassen.

const WARM := Color(1.0, 0.82, 0.6)
const COOL := Color(0.8, 0.92, 1.0)
const AMBER := Color(1.0, 0.6, 0.28)


static func fit(s: Ship) -> void:
	match s.id:
		"frachter": _frachter(s)
		"kreuz": _kreuz(s)
		"schlepper": _schlepper(s)


static func _desk(s: Ship, at: Vector3, rot := Vector3.ZERO) -> void:
	s.stations.push_back({"node": s.part("s_steuerpult", at, rot), "art": "steuer"})


static func _arm(s: Ship, at: Vector3, desk: Vector3, yaw: float, park: Vector3) -> void:
	s.stations.push_back({"node": s.part("s_armsteuerung", desk, Vector3(0, yaw, 0)), "art": "arm"})
	s.arm = ShipArm.new()
	s.arm.ship = s
	s.arm.position = at
	s.arm.park = park
	s.add_child(s.arm)


## Scheibe: durchsichtig, aber fest und schneidbar.
static func _glass(s: Ship, at: Vector3, size: Vector2, tilt: float) -> void:
	var g := StandardMaterial3D.new()
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.albedo_color = Color(0.55, 0.75, 0.72, 0.16)
	g.roughness = 0.08
	g.metallic = 0.3
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := s.part("s_scheibe_%d_%d" % [roundi(size.x * 100), roundi(size.y * 100)], at, Vector3(tilt, 0, 0), false, s, true, g)
	if n:
		(n.get_child(n.get_child_count() - 1) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _module(s: Ship, id: String, title: String, kg: float, value: int, at: Vector3, rot: Vector3, corners: Array, info: String, clamp_ := "halterung") -> void:
	var l := s.level.module(id, title, kg, value, at, rot, corners, info, null, clamp_, Vector3.ZERO, s.inner)
	if l:
		l.came_loose.connect(func(_x: Loot) -> void: s.hurt = true)


static func _crate(s: Ship, at: Vector3, yaw := 0.0) -> void:
	# Klemmen halten den Container am Boden: loesen, dann ist er Fracht. Das Schiff bleibt dabei heil.
	s.level.module("frachtcontainer", "Frachtcontainer", 180, 60, at, Vector3(0, yaw, 0), [Vector3(1.05, -0.42, 0.72), Vector3(-1.05, -0.42, -0.72)], "Verriegelt. Zwei Klemmen halten ihn.", null, "l_klemme", Vector3.ZERO, s.inner)


static func _probe(s: Ship, b: AABB, c: Color) -> void:
	var p := ReflectionProbe.new()
	p.position = b.get_center() + Vector3(0.2, 0.1, 0.2)
	p.size = b.size + Vector3.ONE * 0.5
	p.box_projection = true
	p.interior = true
	p.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	p.ambient_color = c
	p.ambient_color_energy = 0.34
	p.max_distance = 20.0
	p.intensity = 0.8
	s.inner.add_child(p)


static func _frachter(s: Ship) -> void:
	# Kabine
	_desk(s, Vector3(0, -0.52, -6.98))
	s.part("s_pilotensitz", Vector3(0, -0.55, -5.72))
	s.part("s_ueberkopf", Vector3(0, 1.33, -5.75))
	s.part("s_seitenpult", Vector3(1.37, -0.75, -5.35))
	s.part("s_schalttafel", Vector3(-1.13, 0.2, -4.62))
	s.part("s_staunetz", Vector3(1.46, 0.75, -5.4), Vector3(0, 90, 0))
	s.part("s_schottrahmen", Vector3(0, -0.1, -4.36), Vector3.ZERO, true)
	_arm(s, Vector3(0, 3.34, -0.03), Vector3(-1.32, -0.6, -5.35), -90.0, Vector3(0, 1.35, 4.6))
	s.part("arm_ablage", Vector3(0, 3.36, 3.35), Vector3.ZERO, false, s)
	_glass(s, Vector3(0, 1.12, -6.84), Vector2(3.6, 2.3), 45.0)
	s.lamp(Vector3(0.9, 1.35, -5.0), WARM, 1.6, 4.5)
	# Laderaum: drei Felder zwischen den Spanten, jedes fasst einen Container
	for z: float in [-1.3, 1.4]:
		s.part("l_spant", Vector3(0, 0, z), Vector3.ZERO, true)
	for q: Array in [[0.0, -1.0, 90.0], [2.75, -1.0, 90.0]]:
		_crate(s, Vector3(-0.95 if q[0] == 0.0 else -1.0, -0.84, q[0]), q[2])
	for q: Array in [[Vector3(1.8, 0.55, 0.05), 90.0], [Vector3(-1.8, 0.75, -2.65), -90.0], [Vector3(-1.8, 0.75, 2.75), -90.0]]:
		s.part("l_zurrschiene", q[0], Vector3(0, q[1], 0))
	s.part("l_winde", Vector3(1.3, -1.1, -3.45), Vector3(0, 180, 0))
	s.part("m_werkzeugwand", Vector3(-1.2, 0.45, -3.9), Vector3(0, 180, 0))
	for z: float in [-2.6, 0.05, 2.75]:
		s.lamp(Vector3(0 if z > -2.0 else -1.45, 1.35, z), COOL if z < 2.0 else WARM, 1.7, 6.0)
	s.part("l_lukenrahmen", Vector3(0, 2.66, -2.7), Vector3.ZERO, true, s)
	s.part("l_lukenklappe", Vector3(-1.88, 3.0, -2.7), Vector3(0, 90, 52), false, s)
	s.part("l_lukenklappe", Vector3(1.88, 3.0, -2.7), Vector3(0, -90, -52), false, s)
	# Maschinenraum
	s.part("m_rohrwand", Vector3(0, -0.2, 6.68))
	s.part("m_pumpe", Vector3(-0.98, -0.84, 5.55), Vector3(0, -90, 0))
	s.part("s_schalttafel", Vector3(-1.33, 0.55, 5.4), Vector3(0, -90, 0))
	_module(s, "tank", "Treibstofftank", 38, 260, Vector3(0.93, -0.72, 5.75), Vector3.ZERO, [Vector3(0.05, 0.52, 0.6), Vector3(0.05, 0.52, -0.6), Vector3(0.05, -0.52, 0.6), Vector3(0.05, -0.52, -0.6)], "Versorgt die Triebwerke. Ohne ihn fliegt der Frachter nicht mehr.")
	_module(s, "batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(0.95, 0.65, 5.1), Vector3(0, 90, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Strom fuer Kabine und Greifarm.")
	s.lamp(Vector3(0, 1.2, 5.6), AMBER, 1.6, 4.5)
	_probe(s, s.cells[1].box, Color(0.85, 0.78, 0.66))
	_probe(s, s.hold, Color(0.66, 0.74, 0.78))
	# Fracht zum Ausprobieren der Klaue
	var l := Loot.make("l_ladung", "Festgezurrte Ladung", 240, 55, "Stahl und Rohre auf Palette.")
	l.is_module = true
	s.stow(l, Vector3(0.3, -0.5, -2.6))


static func _kreuz(s: Ship) -> void:
	_desk(s, Vector3(0, -0.34, -2.38))
	s.part("s_pilotensitz", Vector3(0, -0.16, -1.25))
	s.part("s_ueberkopf", Vector3(0, 0.49, -1.85))
	s.part("s_notkoje", Vector3(-0.7, -0.61, 1.55), Vector3(0, -90, 0))
	s.part("s_staunetz", Vector3(0.92, -0.05, 1.8), Vector3(0, 90, 0))
	s.part("s_schalttafel", Vector3(0.45, -0.1, 2.44))
	var lid := s.part("x_kreuz_klappe", Vector3.ZERO, Vector3.ZERO, true, s)
	if lid: # Serviceklappe steht offen, Scharnier achtern
		var hinge := Vector3(0, 0.95, 1.28)
		lid.transform = Transform3D(Basis.IDENTITY, hinge) * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(112.0)), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -hinge)
	_module(s, "batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(0.82, -0.55, 0.3), Vector3(0, 90, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Strom fuer das Bergungskreuz.")
	_module(s, "navcomputer", "Vektra Navigationscomputer NC-1", 9, 380, Vector3(-0.82, 0.15, -1.1), Vector3(0, -90, 0), [Vector3(0.26, 0, 0.16), Vector3(-0.26, 0, 0.16)], "Haelt das Kreuz auf seiner Bahn.")
	s.lamp(Vector3(0.62, 0.51, -0.75), WARM, 0.7, 3.5)
	s.lamp(Vector3(0, 0.51, 1.9), AMBER, 0.5, 3.0)
	_probe(s, s.hold, Color(0.85, 0.78, 0.66))


static func _schlepper(s: Ship) -> void:
	_desk(s, Vector3(0.75, -0.72, -3.76))
	s.part("s_pilotensitz", Vector3(0.75, -0.54, -2.6))
	s.part("s_ueberkopf", Vector3(0.75, 1.23, -2.9))
	s.part("s_seitenpult", Vector3(1.67, -0.75, -2.5))
	s.part("s_staunetz", Vector3(-1.76, 0.6, -2.3), Vector3(0, -90, 0))
	s.part("s_schalttafel", Vector3(1.3, 0.25, -1.62))
	s.part("s_schottrahmen", Vector3(0, -0.1, -1.36), Vector3.ZERO, true)
	_arm(s, Vector3(0, 3.0, 2.6), Vector3(-1.5, -0.6, -3.1), -90.0, Vector3(0, 1.5, -4.4))
	_glass(s, Vector3(-1.2, 0.12, -4.95), Vector2(1.9, 2.3), 9.0)
	_glass(s, Vector3(1.18, 0.72, -4.88), Vector2(2.0, 1.2), 9.0)
	s.lamp(Vector3(-0.7, 1.25, -2.4), WARM, 1.6, 5.0)
	for q: Array in [[Vector3(-1.25, -0.89, 0.35), 90.0], [Vector3(1.25, -0.89, 0.35), 90.0]]:
		_crate(s, q[0], q[1])
	for q: Array in [[Vector3(1.94, 0.6, 1.4), 90.0], [Vector3(-1.94, 0.6, 1.4), -90.0]]:
		s.part("l_zurrschiene", q[0], Vector3(0, q[1], 0))
	s.part("m_werkzeugwand", Vector3(-1.3, 0.55, -1.0), Vector3(0, 180, 0))
	s.part("l_winde", Vector3(1.45, 1.35, -0.6), Vector3(180, 0, 0))
	_module(s, "tank", "Treibstofftank", 38, 260, Vector3(1.48, 1.15, 2.4), Vector3.ZERO, [Vector3(0.05, 0.52, 0.6), Vector3(0.05, 0.52, -0.6), Vector3(0.05, -0.52, 0.6), Vector3(0.05, -0.52, -0.6)], "Versorgt die vier Gondeln.")
	_module(s, "batteriekern", "Asterion Batteriekern B-1", 14, 90, Vector3(-1.7, 1.2, 0.2), Vector3(0, -90, 0), [Vector3(0.3, -0.22, 0.12), Vector3(-0.3, -0.22, 0.12)], "Strom fuer den Schlepper.")
	for z: float in [0.6, 3.0]:
		s.lamp(Vector3(0, 1.6, z), COOL, 1.8, 6.0)
	_probe(s, s.cells[0].box, Color(0.85, 0.78, 0.66))
	_probe(s, s.hold, Color(0.66, 0.74, 0.78))

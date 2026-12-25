extends SceneTree
## Bilder der Triebwerksstrahlen (mit Fenster starten):
##   godot --path . -s tools/strahlbild.gd -- [haupt steuer marder druck zuenden]
## Legt shots/strahl_NAME.png an.

var cam: Camera3D
var szene: Node3D


func _initialize() -> void:
	var namen: Array = Array(OS.get_cmdline_user_args())
	if namen.is_empty():
		namen = ["haupt", "steuer", "marder", "druck", "zuenden"]
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.015, 0.02, 0.03)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.4, 0.45, 0.5)
	we.environment = e
	root.add_child(we)
	cam = Camera3D.new()
	cam.fov = 40
	root.add_child(cam)
	root.size = Vector2i(1280, 540)
	for n: String in namen:
		await call(n)
	quit()


func _neu() -> void:
	if szene:
		szene.queue_free()
	szene = Node3D.new()
	root.add_child(szene)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-35, 30, 0)
	szene.add_child(l)


func _duese(at: Vector3, r: float, art: Strahl.Art, druck: float, ziel := 1.0, skala := 1.0) -> Strahl:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r * 1.3
	c.bottom_radius = r * 1.5
	c.height = r * 2.5
	m.mesh = c
	m.rotation_degrees = Vector3(90, 0, 0)
	m.position = at + Vector3(0, 0, r * 1.2)
	szene.add_child(m)
	var s := Strahl.neu(art, skala)
	s.druck = druck
	s.position = at
	s.ziel = ziel
	szene.add_child(s)
	return s


func _foto(n: String, frames := 40) -> void:
	for k in frames:
		await process_frame
	root.get_texture().get_image().save_png("shots/strahl_%s.png" % n)
	print("Bild shots/strahl_%s.png  Strahlen %d" % [n, szene.get_child_count() - 1])


func haupt() -> void:
	_neu()
	_duese(Vector3(0, 3.0, 0), 1.2, Strahl.Art.HAUPT, 0.0)
	_duese(Vector3(0, -3.0, 0), 1.2, Strahl.Art.HAUPT, 1.0)
	cam.look_at_from_position(Vector3(30, 0, -6), Vector3(0, 0, -6))
	await _foto("haupt")


func steuer() -> void:
	_neu()
	_duese(Vector3(0, 0.6, 0), 0.2, Strahl.Art.STEUER, 0.0)
	_duese(Vector3(0, -0.6, 0), 0.2, Strahl.Art.STEUER, 1.0)
	cam.look_at_from_position(Vector3(5, 0, -1.2), Vector3(0, 0, -1.2))
	await _foto("steuer")


func marder() -> void:
	_neu()
	_duese(Vector3(0, 0.12, 0), 0.03, Strahl.Art.MARDER, 0.0)
	_duese(Vector3(0, 0, 0), 0.03, Strahl.Art.MARDER, 0.0, 0.5)
	_duese(Vector3(0, -0.12, 0), 0.015, Strahl.Art.MARDER_KLEIN, 0.0)
	cam.look_at_from_position(Vector3(1.0, 0, -0.25), Vector3(0, 0, -0.25))
	await _foto("marder")


## Druck stufenlos von Vakuum bis Luft, Schub von klein bis gross
func druck() -> void:
	_neu()
	for k in 5:
		_duese(Vector3(0, -6.0 + 3.0 * k, 0), 0.8, Strahl.Art.HAUPT, k / 4.0, 1.0, 0.8)
	cam.look_at_from_position(Vector3(30, 0, -5), Vector3(0, 0, -5))
	await _foto("druck")
	_neu()
	for k in 5:
		_duese(Vector3(0, -6.0 + 3.0 * k, 0), 0.8, Strahl.Art.HAUPT, 0.5, 0.15 + 0.3 * k, 0.8)
	await _foto("schub")


func zuenden() -> void:
	_neu()
	var s := _duese(Vector3(0, 0, 0), 0.5, Strahl.Art.HAUPT, 0.0, 0.0, 0.5)
	s.ziel = 0.0
	cam.look_at_from_position(Vector3(7, 0, -1.8), Vector3(0, 0, -1.8))
	await _foto("zuenden_0", 2)
	s.ziel = 1.0
	await _foto("zuenden_1", 3)
	await _foto("zuenden_2", 5)
	await _foto("zuenden_3", 30)
	s.stoerung = 0.8
	await _foto("aussetzen", 17)
	s.stoerung = 0.0
	s.ziel = 0.0
	await _foto("abschalten_1", 4)
	await _foto("abschalten_2", 6)

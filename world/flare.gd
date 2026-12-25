class_name Flare
extends Node3D
## Magnesiumfackel: brennt auch im Vakuum rund 45 Sekunden, treibt mit Stroemung und Sog und entzuendet austretenden Treibstoff.
## Haengt an einem geworfenen Loot-Koerper. Hoechstens drei gleichzeitig, die aelteste erlischt.

const BURN := 45.0
const MOST := 3
static var all: Array[Flare] = []

var body: Loot
var left := BURN
var light: OmniLight3D
var core: MeshInstance3D
var smoke: GPUParticles3D


static func throw_from(level: Level, at: Vector3, dir: Vector3, v0: Vector3) -> Flare:
	while all.size() >= MOST:
		all[0].die()
	var l := Loot.make("v_leuchtfackel", "Magnesiumfackel", 0.2, 0, "Brennt auch ohne Luft.")
	l.position = at
	l.rotation = Vector3(randf(), randf(), randf()) * TAU
	l.linear_velocity = v0 + dir * 7.0
	l.angular_velocity = Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 9.0
	l.set_meta("sold", true)
	level.add_child(l)
	var f := Flare.new()
	f.body = l
	l.add_child(f)
	return f


func _ready() -> void:
	all.push_back(self)
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.42, 0.3)
	light.omni_range = 9.0
	light.omni_attenuation = 1.1
	add_child(light)
	core = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.035
	s.height = 0.07
	s.radial_segments = 8
	s.rings = 4
	core.mesh = s
	core.material_override = Look.glow(Color(1.0, 0.75, 0.6), 9.0)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core.position = Vector3(0, 0.1, 0)
	add_child(core)
	smoke = Fx.me._make(34, 1.6, Color(1.0, 0.35, 0.22), 0.02, 0.5, 2.6)
	smoke.get_parent().remove_child(smoke)
	smoke.one_shot = false
	smoke.explosiveness = 0.0
	(smoke.process_material as ParticleProcessMaterial).spread = 180.0 # ohne Schwere steigt nichts auf, der Rauch bleibt als Kugel stehen
	add_child(smoke)
	smoke.emitting = true


func _exit_tree() -> void:
	all.erase(self)


func die() -> void:
	all.erase(self)
	queue_free()


func _physics_process(dt: float) -> void:
	left -= dt
	if left <= 0.0:
		die()
		return
	light.light_energy = minf(1.0, left * 0.4) * randf_range(3.0, 4.2)
	Feuer.bei(level_von(self)).zuenden(global_position, 0.35)
	for l in Loot.all:
		if l.vent.length_squared() > 16.0 and not l.has_meta("brand") and l.global_position.distance_to(global_position) < 1.8 + l.size:
			_ignite(l)


static func level_von(n: Node) -> Level:
	while n != null and not n is Level:
		n = n.get_parent()
	return n


## Treibstoff brennt mit eigenem Sauerstoff: der Strahl wird zur Flamme und schiebt viel staerker.
static func _ignite(l: Loot) -> void:
	l.set_meta("brand", true)
	l.vent *= 3.0
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.6, 0.25)
	o.light_energy = 6.0
	o.omni_range = 8.0
	l.add_child(o)
	var p := Fx.me._make(60, 0.6, Color(1.0, 0.5, 0.16), 0.14, 5.0, 6.0)
	p.get_parent().remove_child(p)
	p.one_shot = false
	p.explosiveness = 0.0
	l.add_child(p)
	Fx.blaue_wurzel(p)
	p.transform = Transform3D(MeshKit.basis_y(-l.vent.normalized()), Vector3.ZERO)
	(p.process_material as ParticleProcessMaterial).spread = 14.0
	p.emitting = true
	var tw := l.create_tween()
	tw.tween_property(o, "light_energy", 0.0, 4.0)
	tw.tween_callback(p.queue_free)
	tw.tween_callback(o.queue_free)

class_name Leck
extends Node3D
## Offene Leitung: der Strahl schiebt alles Lose weg. Treibstoff entzuendet sich an Schneidstrahl und Fackel.

var medium := ""
var brennt := false
var _p: GPUParticles3D
var _f: Forces
var _licht: OmniLight3D
var level: Level


static func neu(l: Level, at: Vector3, dir: Vector3, m: String) -> Leck:
	var x := Leck.new()
	x.level = l
	x.medium = m
	x.transform = Transform3D(MeshKit.basis_y(dir), at)
	l.add_child(x)
	return x


func _ready() -> void:
	_strahl(Color(0.75, 0.88, 1.0) if medium == "wasser" else Color(0.95, 0.72, 0.6), 0.05, 0.8)
	# JET schiebt nach -Z seiner Lage: Feld entlang des Strahls ausrichten
	_f = Forces.make(Forces.Kind.JET, Transform3D(Basis.looking_at(global_basis.y, global_basis.x), global_position + global_basis.y * 1.3), Vector3(0.55, 0.55, 1.4), 3.0 if medium == "sprit" else 1.6)
	level.add_child(_f)


func _strahl(c: Color, s: float, energie: float) -> void:
	if _p:
		_p.queue_free()
	_p = Fx.me._make(70, 0.9, c, s, 4.2, energie)
	_p.get_parent().remove_child(_p)
	_p.one_shot = false
	_p.explosiveness = 0.0
	add_child(_p)
	(_p.process_material as ParticleProcessMaterial).spread = 16.0
	_p.emitting = true


func _exit_tree() -> void:
	if is_instance_valid(_f):
		_f.queue_free()


func _physics_process(_dt: float) -> void:
	if medium != "sprit":
		return
	if brennt:
		_licht.light_energy = randf_range(4.0, 6.5)
		return
	var nah := Flare.all.any(func(f: Flare) -> bool: return is_instance_valid(f.body) and f.body.global_position.distance_to(global_position) < 1.8)
	var pl := level.player
	if pl and pl.beam_on and Geometry3D.get_closest_point_to_segment(global_position + global_basis.y * 0.6, pl.beam_from, pl.beam_to).distance_to(global_position + global_basis.y * 0.6) < 0.35:
		nah = true
	if nah:
		zuenden()


func zuenden() -> void:
	brennt = true
	_strahl(Color(1.0, 0.5, 0.16), 0.08, 6.0)
	_f.strength *= 2.5
	_licht = OmniLight3D.new()
	_licht.light_color = Color(1.0, 0.6, 0.25)
	_licht.omni_range = 8.0
	add_child(_licht)
	for l in Loot.all: # Stichflamme
		var d := l.global_position - global_position
		if d.length() < 3.0 and not l.freeze:
			l.apply_central_impulse(d.normalized() * minf(l.mass, 40.0) * 1.2)
	if level.player and level.player.chest.global_position.distance_to(global_position) < 2.5:
		level.player._impulse((level.player.chest.global_position - global_position).normalized() * 90.0)

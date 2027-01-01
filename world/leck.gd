class_name Leck
extends Node3D
## Offene Leitung: der Strahl schiebt alles Lose weg. Treibstoff entzuendet sich an Schneidstrahl, Fackel und Flammen, und was
## nicht gleich verbrennt, schwebt als Tropfen davon (Feuer).

var medium := ""
var brennt := false
var _p: GPUParticles3D
var _f: Forces
var flamme: Stichflamme
var level: Level
var _tropft := 0.6


static func neu(l: Level, at: Vector3, dir: Vector3, m: String) -> Leck:
	var x := Leck.new()
	x.level = l
	x.medium = m
	x.transform = Transform3D(MeshKit.basis_y(dir), at)
	l.add_child(x)
	return x


func _ready() -> void:
	_strahl(Color(0.75, 0.88, 1.0) if medium == "wasser" else Color(0.95, 0.62, 0.35), 0.012, 0.6) # nur Nebel, der Strahl selbst ist Fluessigkeit
	# JET schiebt nach -Z seiner Lage: Feld entlang des Strahls ausrichten
	_f = Forces.make(Forces.Kind.JET, Transform3D(Basis.looking_at(global_basis.y, global_basis.x), global_position + global_basis.y * 1.3), Vector3(0.55, 0.55, 1.4), 3.0 if medium == "sprit" else 1.6)
	level.add_child(_f)


func _strahl(c: Color, s: float, energie: float) -> void:
	if _p:
		_p.queue_free()
	_p = Fx.me._make(70, 0.9, c, s, 4.2, energie)
	Fx.belichtet(_p, 0.2)
	_p.get_parent().remove_child(_p)
	_p.one_shot = false
	_p.explosiveness = 0.0
	add_child(_p)
	(_p.process_material as ParticleProcessMaterial).spread = 16.0
	_p.emitting = true


func _exit_tree() -> void:
	if is_instance_valid(_f):
		_f.queue_free()


## Grosse Brocken: Ihre Mitte liegt meist neben dem Strahl, das Kraftfeld erreicht sie nicht. Sie bekommen den Druck dort, wo er
## sie trifft, und drehen sich dabei.
const WEIT := 3.5                     ## so weit reicht der Druck
const DRUCK := {"sprit": 350.0, "wasser": 180.0}   ## Newton an der Oeffnung


func _schieben(dt: float) -> void:
	var hin := global_basis.y.normalized()
	for l in Loot.all:
		if l.freeze or l.size < 1.2 or l.global_position.distance_to(global_position) > WEIT + l.size * 2.0:
			continue
		var hinein := l.global_transform.affine_inverse()
		var kiste := l.mesh_i.mesh.get_aabb().grow(0.6)
		for weg: float in [0.2, 0.9, 1.7, 2.6, WEIT]:
			var at := global_position + hin * weg
			if kiste.has_point(hinein * at):
				l.apply_impulse(hin * float(DRUCK.get(medium, 0.0)) * (2.5 if brennt else 1.0) * (1.0 - weg / (WEIT + 0.5)) * dt, at - l.global_position)
				break


func _physics_process(dt: float) -> void:
	_schieben(dt)
	if medium != "sprit":
		return
	_tropft -= dt
	if _tropft <= 0.0:
		_tropft = randf_range(0.05, 0.09)
		var quer := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)
		Feuer.bei(level).dazu(global_position + global_basis.y * 0.12 + quer * 0.03, global_basis.y * randf_range(1.6, 2.4) + quer * 0.5, randf_range(0.018, 0.022), brennt)
	if brennt:
		return
	var nah := Flare.all.any(func(f: Flare) -> bool: return is_instance_valid(f.body) and f.body.global_position.distance_to(global_position) < 1.8)
	var pl := level.player
	if pl and pl.beam_on and Geometry3D.get_closest_point_to_segment(global_position + global_basis.y * 0.6, pl.beam_from, pl.beam_to).distance_to(global_position + global_basis.y * 0.6) < 0.35:
		nah = true
	for weg: float in [0.3, 0.8, 1.3]: # eine Flamme irgendwo im Strahl schlaegt durch den Dampf bis zur Oeffnung zurueck
		nah = nah or Feuer.bei(level).brennt_bei(global_position + global_basis.y * weg, 0.25)
	if nah:
		zuenden()


func loeschen() -> void:
	if not brennt:
		return
	brennt = false
	if is_instance_valid(flamme):
		flamme.aus()
	_f.strength /= 2.5
	_p.emitting = true


func zuenden() -> void:
	if brennt or level.sight and level.sight.room_at(global_position + global_basis.y * 0.3, 0.6) == "": # draussen fehlt die Luft
		return
	brennt = true
	_p.emitting = false
	flamme = Stichflamme.an(level, self)
	Feuer.bei(level).zuenden(global_position + global_basis.y * 0.6, 0.9)
	_f.strength *= 2.5
	for l in Loot.all: # Stichflamme
		var d := l.global_position - global_position
		if d.length() < 3.0 and not l.freeze:
			l.apply_central_impulse(d.normalized() * minf(l.mass, 40.0) * 1.2)
	if level.player and level.player.chest.global_position.distance_to(global_position) < 2.5:
		level.player._impulse((level.player.chest.global_position - global_position).normalized() * 90.0)

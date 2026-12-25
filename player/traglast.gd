class_name Traglast
extends Node
## Tragegestell: ein Modul haengt aussen auf dem Ruecken, die Pfoten bleiben frei. Es bleibt ein echter Koerper: Eine Feder
## haelt es, sein Gewicht bremst, es stoesst an und rutscht ab, wenn es irgendwo haengen bleibt.
## p.traglast.hindernis(l) nennt den Grund, warum es nicht geht ("" heisst: geht), anhaengen(l) und abnehmen() tun es.

const HOECHST := 40.0         ## kg fuer den Marder
const UEBER_BEUTEL := 0.2     ## so hoch baut der Beutel unter dem Modul auf

signal abgerutscht(teil: Loot)

var p: Player
var teil: Loot = null
var _lage := Basis.IDENTITY   ## Modul flach auf den Ruecken gedreht
var _hoch := 0.1              ## halbe Dicke
var _haengt := 0.0


func _init(player: Player) -> void:
	p = player


## Kleine Figuren tragen hoechstens das Anderthalbfache ihres Gewichts.
func grenze() -> float:
	return minf(HOECHST, p.bau.kg * 1.5)


func hindernis(l: Loot) -> String:
	if not Ausruestung.hat.has("tragegestell"):
		return "Dafür brauchst du ein Tragegestell"
	if teil:
		return "Am Gestell hängt schon etwas"
	if not l.mounts.is_empty() or l.freeze:
		return "Es ist noch befestigt"
	if l.mass > grenze():
		return "Zu schwer für das Gestell: %d von höchstens %d kg" % [roundi(l.mass), roundi(grenze())]
	return ""


func anhaengen(l: Loot) -> bool:
	if hindernis(l) != "":
		return false
	if p.held == l:
		p.drop()
	teil = l
	_haengt = 0.0
	# kuerzeste Kante nach oben, laengste laengs
	var g := l.mesh_i.mesh.get_aabb().size if l.mesh_i and l.mesh_i.mesh else Vector3.ONE * l.size
	var achsen := [0, 1, 2]
	achsen.sort_custom(func(a: int, b: int) -> bool: return g[a] < g[b])
	var spalten := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	spalten[achsen[0]] = Vector3.UP
	spalten[achsen[2]] = Vector3.BACK
	spalten[achsen[1]] = Vector3.RIGHT
	_lage = Basis(spalten[0], spalten[1], spalten[2])
	if _lage.determinant() < 0.0:
		spalten[achsen[1]] = Vector3.LEFT
		_lage = Basis(spalten[0], spalten[1], spalten[2])
	_hoch = g[achsen[0]] * 0.5
	l.sleeping = false
	l.add_collision_exception_with(p.chest)
	l.add_collision_exception_with(p.pelvis)
	return true


func abnehmen() -> Loot:
	var l := teil
	teil = null
	if is_instance_valid(l):
		get_tree().create_timer(0.6).timeout.connect(func() -> void:
			if is_instance_valid(l) and l != teil and l != p.held:
				l.remove_collision_exception_with(p.chest)
				l.remove_collision_exception_with(p.pelvis))
	return l


func masse() -> float:
	return teil.mass if is_instance_valid(teil) else 0.0


func _sitz() -> Transform3D:
	var c := p.chest.global_transform
	return Transform3D(c.basis.orthonormalized() * _lage, c * (p.bau.ruecken + Vector3(0, UEBER_BEUTEL + _hoch, 0)))


func _physics_process(dt: float) -> void:
	if teil == null:
		return
	if not is_instance_valid(teil): # zerschnitten
		teil = null
		return
	if p.held == teil: # jemand hat es sich in die Pfoten geholt
		teil = null
		return
	var ziel := _sitz()
	var err := ziel.origin - teil.global_position
	if err.length() > 3.0: # versetzt
		teil.global_transform = ziel
		teil.linear_velocity = p.vel
		teil.angular_velocity = Vector3.ZERO
		teil.reset_physics_interpolation()
		return
	_haengt = _haengt + dt if err.length() > 0.3 else 0.0
	if _haengt > 0.8:
		var l := abnehmen()
		abgerutscht.emit(l)
		return
	var vr := p._vel_at(p.chest, ziel.origin) - teil.linear_velocity
	var f := ((err * 160.0 + vr * 24.0) * teil.mass).limit_length(1400.0)
	teil.apply_central_force(f)
	p._push_all(-f / p.bau.kg)
	var q := (ziel.basis * teil.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	var achse := Vector3(q.x, q.y, q.z)
	var w := achse.normalized() * 2.0 * acos(clampf(q.w, -1.0, 1.0)) if achse.length() > 0.0001 else Vector3.ZERO
	teil.angular_velocity = p.chest.angular_velocity + (w * 10.0).limit_length(8.0)

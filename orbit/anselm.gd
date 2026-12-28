extends "res://orbit/rumpf.gd"
## Das Schiff, bei dem man ist, echt und mit allen Raeumen auf seiner Bahn: die Anselm Frey aus world/level.gd samt Unterschlupf
## oder ein anderes aus world/werft.gd (feld.im). Es kreist wie alle anderen.
## Gerechnet wird von ihr aus (uhrwerk.gd, anker): Ihre Waende, Kabel und Teile bleiben an ihrem Platz in der Welt, dafuer
## ziehen Himmel, Ringe und die anderen Schiffe vorbei. Fuer den Marder ist das dasselbe, und nichts im Wrack zittert.

const MITTE := Vector3(0, 2, -10)          ## dieser Punkt der Welt faehrt auf dem Ring
const TEILE := [[Vector3(-9.6, -5.5, -28), Vector3(9, 6, 26)], [Vector3(-6, -5.2, -50), Vector3(6, 7.5, -28)], [Vector3(6, -4, -35), Vector3(27.3, 6, -19)],
	[Vector3(-8, 6, -35), Vector3(8, 21.8, -13.5)], [Vector3(-3, 6, -21), Vector3(5, 12, -4)], [Vector3(8, 6, -33), Vector3(23, 13, -29)]]


var mitte := MITTE
var innen_: Level             ## seine Raeume
var name_ := "wrack"


static func auf_bahn(u: RefCounted, name_: String, ring: int, winkel: float) -> RefCounted:
	var kl := []
	var h := Vector3.ZERO
	var boxen: Array = TEILE.map(func(q: Array) -> AABB: return AABB(q[0], q[1] - q[0]))
	var fels: AABB = (load("res://assets/meshes/%s.res" % Hideout.ROCK) as Mesh).get_aabb()
	boxen.push_back(AABB(Hideout.AT + fels.position * Hideout.ROCK_SCALE * 0.85, fels.size * Hideout.ROCK_SCALE * 0.85))
	boxen.push_back(AABB(Hideout.AT + Hideout.TRACT.position, Hideout.TRACT.size).grow(1.5))
	for b: AABB in boxen:
		kl.push_back([b.get_center() - MITTE, b.size * 0.5])
		h = h.max((b.get_center() - MITTE).abs() + b.size * 0.5)
	var s: RefCounted = u.dazu(name_, h, 6000.0, ring, winkel, kl)
	s.takt = 1.0
	s.quer = 0.0
	s.hoch0 = 0.0
	s.hoch = 0.0
	s.wackeln = 0.12
	return s


func aufstellen() -> void:
	transform = Transform3D(Basis.IDENTITY, mitte)
	halb = bahn.halb


func fahren(_dt: float, _abstand: float) -> void:
	pass


func tempo(_p: Vector3) -> Vector3:
	return Vector3.ZERO


func mitnahme(p: Vector3) -> Vector3:
	return Forces.accel_at(p)


func drin(p: Vector3) -> bool:
	return level.sight.room_at(p) != ""


## Hier behandelt das Schiff Loses selbst, draussen nimmt es die Stroemung mit.
func gehoert(p: Vector3) -> bool:
	return bereich(p) if name_ == "wrack" else innen_.ship_box.grow(3.0).has_point(p)


## Loses im Wrack und im Unterschlupf behandelt das Wrack selbst.
static func bereich(p: Vector3) -> bool:
	return p.x > -12.0 and p.x < 30.0 and p.y > -9.0 and p.y < 25.0 and p.z > -53.0 and p.z < 29.0 or p.distance_squared_to(Hideout.AT) < 1600.0


## Ein Rempler geht durchs ganze Wrack: Loses fliegt durch die Raeume, bei harten Stoessen reisst an der Stelle die Huelle auf.
func treffer(stufe: int, staerke: float, wo: Vector3, aus: Vector3) -> void:
	stoss.emit(stufe, staerke, wo)
	for l: Loot in Loot.all:
		if not l.freeze and gehoert(l.global_position):
			l.sleeping = false
			l.linear_velocity -= aus * staerke * randf_range(0.25, 0.6) * (0.5 + stufe * 0.5)
			l.angular_velocity += Vector3(randfn(0.0, 0.4), randfn(0.0, 0.4), randfn(0.0, 0.4)) * staerke
	if stufe == 0:
		return
	var nah_: Array = []
	for s: Cutter.Solid in level.cutter.fixed:
		if s.ship == null and is_instance_valid(s.node) and not s.node.is_queued_for_deletion() and s.task < 0 and s.node.get_meta("was", "") == "huellenfeld":
			var d: float = s.box.get_center().distance_to(wo)
			if d < 14.0:
				nah_.push_back([d, s])
	nah_.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for q: Array in nah_.slice(0, stufe * 2):
		Fx.sparks(q[1].box.get_center(), -aus)
		await level.cutter.loosen(q[1], (aus + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)) * 0.6)

extends Player
## Marder im bewegten Feld: vel und goal gelten gegenueber dem Rumpf, an dem er ist, draussen gegenueber der Stroemung (bezug).
## Kraefte wirken weiter echt.
## Draussen hat die Duese nur einen kleinen Vorrat.

const Uhrwerk := preload("res://orbit/uhrwerk.gd")
const Monde := preload("res://orbit/monde.gd")
const SCHWACH := 0.5          ## Schub draussen gegenueber nahe an Waenden

var ruempfe: Array = []
var feld: Node3D
var schiff: Node3D = null
var bezug := Vector3.ZERO
var gas := 1.0
var schwere := Vector3.ZERO    ## Anziehung eines kleinen Mondes, zum Mittelpunkt hin
var brocken: Loot = null       ## loses Stueck, an dem er haengt oder dicht dran ist. Dann gilt sein Tempo
var _griffe: Array[Loot] = []  ## grosse lose Stuecke in der Naehe
var _an: Node3D = null         ## Rumpf oder Brocken, fuer den bezug zuletzt galt
var _angleichen := false       ## gerade erst dort angekommen: Er wird mitgenommen, bis er nicht mehr seitlich wegrutscht
var _welt_v := Vector3.ZERO
var _steht := false


func frei() -> bool:
	return planted() == 0 and near_d > 1.6 and not (feld.anselm and schiff == feld.anselm and schiff.drin(com))


func _physics_process(dt: float) -> void:
	time += dt
	tick += 1
	_space = get_world_3d().direct_space_state
	com = (chest.global_position * bau.kg_brust + pelvis.global_position * bau.kg_becken) / bau.kg
	var v := (chest.linear_velocity * bau.kg_brust + pelvis.linear_velocity * bau.kg_becken) / bau.kg
	_waehle()
	bezug = brocken.linear_velocity + brocken.angular_velocity.cross(com - brocken.global_position) if brocken else schiff.tempo(com) if schiff else feld.uhr.strom_szene(com)
	vel = v - bezug
	_vel_last = _welt_v - bezug
	_feel_impact(dt)
	if brocken:
		field = Vector3.ZERO
	elif schiff and schiff != feld.anselm: # Im ganzen Umkreis bewegt er sich wie neben einem stehenden Schiff, auch wenn es kurvt und dreht
		field = schiff.mitnahme(com) + (2.0 * (schiff.w as Vector3).cross(vel) if schiff.mond.is_empty() else Vector3.ZERO)
	elif schiff and (planted() > 0 or schiff.luecke(com) < 2.0):
		field = _haften(schiff.mitnahme(com))
	else: # wer daneben springt, den nimmt die Stroemung mit
		field = Vector3.ZERO if schiff else ((bezug - v) * 0.05).limit_length(0.12)
	_push_all(field)
	# Gegen die Fahrt des Schiffs stemmt er sich nicht, gegen die Anziehung eines Mondes schon
	schwere = Vector3.ZERO
	for r: Node3D in ruempfe:
		if r.mond.size():
			schwere += Monde.zug(r.mond, com - r.global_position)
	_push_all(schwere)
	field = schwere
	wish = (view * move).limit_length()
	_push_all(_ankunft())
	# Schwerelos behaelt er seinen Schwung. Auf dem Boden eines Mondes bleibt er stehen, wenn man loslaesst
	var alt_brake := brake
	_steht = false
	if schwere.length() > 0.3 and not has_wish() and near_d < 1.1 and near_n.dot(-schwere.normalized()) > 0.5:
		brake = true
		_steht = true
	_sense()
	_set_goal(dt)
	if _steht and planted() < 2: # erst auf die Pfoten kommen, nicht an der Duese haengen
		goal = schwere.normalized() * 0.9
	_limbs(dt)
	gefuehl.schritt(dt)
	_jets(dt)
	_orient(dt)
	_waist()
	_carry(dt)
	_tug()
	_beam()
	_tail(dt)
	brake = alt_brake
	for l in limbs:
		if l.state != FREE:
			l.foot_v = v
	_welt_v = v


func teleport(at: Vector3, facing: Basis, v := Vector3.ZERO) -> void:
	super(at, facing, v)
	_welt_v = v


func _impulse(p: Vector3) -> void:
	super(p)
	_welt_v += p / bau.kg


const GRIFF := 1 << 4          ## Ebene fuer lose Stuecke, die gross genug zum Festhalten sind
const GRIFF_AB := 0.55         ## m, laengste Kante
const GRIFF_KG := 0.2          ## Anteil am eigenen Gewicht. Leichteres tritt er nur weg, das nimmt man in die Pfoten


## Draussen finden die Pfoten auch an grossen losen Stuecken Halt. In Raeumen bleibt Loses etwas, das man beiseite schiebt.
func _cast(from: Vector3, to: Vector3, mask := LAYER_WORLD) -> Dictionary:
	return super(from, to, mask | GRIFF if mask == LAYER_WORLD and _griffe.size() else mask)


func _sweep(from: Vector3, motion: Vector3, r := 0.2, mask := LAYER_WORLD) -> float:
	return super(from, motion, r, mask | GRIFF if mask == LAYER_WORLD and _griffe.size() else mask)


func _try_shove(l: Limb) -> bool:
	return false if _griffe.any(func(b: Loot) -> bool: return is_instance_valid(b) and _abstand(b) < 1.5) else super(l)


## Die Beine rechnen mit dem echten Tempo des Stuecks, vel gilt aber gegenueber bezug.
func _limb_push(l: Limb, need: Vector3, n: int) -> void:
	var b: RigidBody3D = l.on as RigidBody3D if is_instance_valid(l.on) else null
	if b == null:
		super(l, need, n)
		return
	var alt := vel
	var kraft := tension
	vel += bezug
	tension *= b.mass / (b.mass + bau.kg) # beide geben nach: mit voller Kraft schaukelt er sich an Leichtem auf
	super(l, need, n)
	vel = alt
	tension = kraft
	b.angular_velocity = b.angular_velocity.lerp(chest.angular_velocity, 0.03 * bau.kg / (b.mass + bau.kg)) # was er festhaelt, dreht nicht unter ihm weg


func _abstand(b: Loot) -> float:
	var q := b.global_transform.affine_inverse() * com
	var k := b.mesh_i.mesh.get_aabb()
	return q.distance_to(q.clamp(k.position, k.end))


func _greifbares() -> void:
	brocken = null
	if tick % 6 == 1:
		for b: Variant in _griffe:
			if is_instance_valid(b):
				b.collision_layer &= ~GRIFF
		_griffe.clear()
		if not (schiff and not schiff.offen and schiff.drin(com)):
			for b: Loot in Loot.all:
				if b.freeze or b == held or b.collision_layer & Player.LAYER_ITEM == 0 or b.global_position.distance_squared_to(com) > 150.0:
					continue
				if b.mesh_i.mesh.get_aabb().get_longest_axis_size() >= GRIFF_AB and b.mass >= bau.kg * GRIFF_KG and b != traglast.teil:
					b.collision_layer |= GRIFF
					_griffe.push_back(b)
	for k in range(_griffe.size() - 1, -1, -1):
		var b: Variant = _griffe[k]
		if not is_instance_valid(b) or b.freeze or b == held:
			if is_instance_valid(b):
				b.collision_layer &= ~GRIFF
			_griffe.remove_at(k)
	for l in limbs:
		if l.state == PLANT and is_instance_valid(l.on):
			brocken = l.on as Loot
			if brocken == null: # eine Pfote am Schiff geht vor
				return
	if brocken or schiff and schiff.luecke(com) < 1.5:
		return
	var weit := 2.0
	for b in _griffe:
		var d := _abstand(b)
		if d < weit:
			weit = d
			brocken = b


## Wer bei einem Schiff oder Brocken ankommt, dem gleicht sich das Tempo an: Was seitlich wegrutscht, verschwindet, der Anflug bleibt.
## Danach gilt wieder nur der eigene Schwung, sonst kaeme man nicht mehr weg.
func _ankunft() -> Vector3:
	var an: Node3D = brocken if brocken else schiff
	if an != _an:
		_an = an
		_angleichen = an != null
	if not _angleichen:
		return Vector3.ZERO
	if planted() > 0 or schiff and not brocken and (schiff.mond.size() > 0 or schiff.drin(com)):
		_angleichen = false
		return Vector3.ZERO
	var hin := (_naechster(an) - com).normalized()
	if has_wish():
		hin = wish.normalized()
	var weg := hin * maxf(0.0, vel.dot(hin)) - vel
	if weg.length() < 0.03:
		_angleichen = false
	return (weg * 2.5).limit_length(2.5)


## Naechster Punkt an der Huelle
func _naechster(an: Node3D) -> Vector3:
	if an is Loot:
		return an.global_position
	var q: Vector3 = an.global_transform.affine_inverse() * com
	var best := q.clamp(-an.halb, an.halb)
	if an.bahn.kloetze.size() > 1:
		for x: Array in an.bahn.kloetze:
			var c := q.clamp(x[0] - x[1], x[0] + x[1])
			if x == an.bahn.kloetze[0] or c.distance_squared_to(q) < best.distance_squared_to(q):
				best = c
	return an.global_transform * best


## Bezug ist der Rumpf, an dem er haengt, sonst der naechste in Reichweite.
func _waehle() -> void:
	_rumpf_waehlen()
	_greifbares()


func _rumpf_waehlen() -> void:
	for l in limbs:
		if l.state == PLANT and is_instance_valid(l.on) and l.on.get_parent().get_parent() in ruempfe:
			schiff = l.on.get_parent().get_parent()
			return
	if feld.anselm:
		for l in limbs:
			if l.state == PLANT and is_instance_valid(l.on) and l.on is StaticBody3D and feld.anselm.luecke(com) < 6.0:
				schiff = feld.anselm
				return
	var best: Node3D = null
	var bd := 9.0
	for r: Node3D in ruempfe:
		var d: float = r.luecke(com) - (1.0 if r == schiff else 0.0)
		if d < bd:
			bd = d
			best = r
	schiff = best


func _limb_shove(l: Limb, dt: float) -> void:
	var alt := vel
	vel += bezug / 0.35 # v_goal rechnet mit 0.35 * vel, das Teil bewegt sich aber mit dem Schiff
	super(l, dt)
	vel = alt


func _jets(dt: float) -> void:
	var support := planted() / 4.0
	var a := (goal - vel) * 3.2
	if (brake and not _steht) or cutting:
		a -= field
	var cap := JET * (1.5 if sprint else 1.0) * (1.0 - support * 0.75) * tension * (1.0 + 0.6 * _last())
	if goal == vel:
		a = -vel * 0.02
		cap = 0.1
	elif not has_wish() and not brake and not cutting:
		cap *= 0.6
	if threat_n != Vector3.ZERO and (goal - vel).dot(threat_n) > 0.5 and vel.dot(threat_n) < -1.0:
		cap = maxf(cap, RETRO * tension)
		if not bau.marder:
			a *= 2.8
	var vorrat := Ausruestung.duesenvorrat() # m/s, die eine volle Duese hergibt
	var leer := frei()
	if leer: # draussen korrigiert die Duese nur, der Sprung kommt aus den Beinen
		cap = minf(cap * SCHWACH, gas * vorrat / dt)
	if brake and not leer and not _steht and _bremskraft() > 0.0: # die Kleinen halten staerker dagegen, draussen zaehlt weiter der Vorrat
		cap = maxf(cap, _bremskraft())
		a *= 2.5
	jet_a = a.limit_length(cap)
	_push_all(jet_a)
	if leer:
		gas -= jet_a.length() * dt / vorrat
		gas += dt * 0.04     # sickert nach: er kommt immer irgendwann zurueck
	elif planted() > 0:
		gas += dt / 2.0
	gas = clampf(gas, 0.0, 1.0)

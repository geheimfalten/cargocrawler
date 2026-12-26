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
	bezug = schiff.tempo(com) if schiff else feld.uhr.strom_szene(com)
	vel = v - bezug
	_vel_last = _welt_v - bezug
	_feel_impact(dt)
	if schiff and (planted() > 0 or schiff.luecke(com) < 2.0):
		field = _haften(schiff.mitnahme(com)) if schiff == feld.anselm else schiff.mitnahme(com)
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


## Bezug ist der Rumpf, an dem er haengt, sonst der naechste in Reichweite.
func _waehle() -> void:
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

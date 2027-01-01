class_name Player
extends Node3D
## Schiffsmarder in Mikroschwerkraft: "intelligenter Ragdoll".
## Brust und Becken sind echte Starrkoerper mit Gelenk. Die vier Gliedmassen suchen selbst Halt und
## erzeugen dort echte Kraefte (mit Gegenkraft). Die Rueckenduese ist absichtlich schwach.
## Der Spieler gibt nur Richtung und Absicht vor.

enum { FREE, SWING, PLANT, WORK, SHOVE }

const M_CHEST := 34.0
const M_PELVIS := 26.0
const M := M_CHEST + M_PELVIS
const LAYER_WORLD := 1
const LAYER_ITEM := 2
const LAYER_PLAYER := 4

const SPEED := 3.6
const SPEED_SPRINT := 7.2
const SPEED_SLOW := 1.5
const JET := 3.2              ## m/s2: schwach, korrigiert nur
const RETRO := 6.5            ## m/s2: Bremsstoss vor einer Wand
const LEG := 13.0             ## m/s2: stark, aber nur mit Kontakt
const LEG_BRACE := 26.0       ## m/s2: beim Abfangen
const FELD_KRAFT := 0.5       ## Anteil der Beinkraft, den eine Pfote auf Luft aufbringt
const CLEAR := 0.4            ## Wunschabstand zur Wand
const TAIL_N := 10
const TAIL_SEG := 0.1
## Weiche Grenzen der Taille in Grad: ab SOFT waechst der Widerstand sanft, bei HARD ist er stark und gedaempft.
const REACH_SOFT := 0.8          ## Anteil der Armlaenge, ab dem die weiche Grenze der freien Pfoten greift
const PLANT_RAMP := 0.07        ## s: Stuetzkraft wird nach dem Aufsetzen so lange eingeblendet und nach dem Loslassen ausgeblendet
const WAIST_BEND := Vector2(35.0, 90.0)
const WAIST_SIDE := Vector2(30.0, 80.0)
const WAIST_TWIST := Vector2(25.0, 65.0)
const WAIST_K := 90.0        ## N*m bei Erreichen von HARD, danach quadratisch weiter
const WAIST_C := 10.0         ## N*m*s/rad Daempfung in der Grenzzone

class Limb:
	var id := 0
	var body: RigidBody3D
	var anchor := Vector3.ZERO
	var front := false
	var side := 1.0
	var l1 := 0.34
	var l2 := 0.34
	var reach := 0.7
	var g := 1.0               ## Laenge gegen das Glied des Marders
	var state := FREE
	var foot := Vector3.ZERO
	var foot_prev := Vector3.ZERO
	var foot_v := Vector3.ZERO
	var normal := Vector3.UP
	var target := Vector3.ZERO
	var from_rel := Vector3.ZERO
	var t := 0.0
	var dur := 0.15
	var on: Node3D
	var local := Vector3.ZERO
	var load := Vector3.ZERO
	var cool := 0.0
	var item: RigidBody3D
	var shove_dir := Vector3.ZERO
	var schleif := 0.0         ## s: so lange gleitet die Pfote noch nach (gang.gd)
	var tastet := 0            ## 1: tippt erst an und setzt dann neu
	var luft := 0.0            ## m: so weit ist es von der Pfote noch bis zur Flaeche, 0: sie liegt auf (Greiffeld)
	var griff_um := Vector3.ZERO ## Zugreifende Pfote: Richtung der Zehen ueber die Kante (Welt), ZERO: flach
	var griff_ort := Vector3.ZERO ## Griffpunkt am Gehaltenen (lokal)
	var griff_n := Vector3.ZERO
	var griff_d := Vector3.ZERO
	var fade := 0.0            ## Auslaufen der Stuetzkraft nach dem Loslassen, 1 -> 0
	var fade_f := Vector3.ZERO
	var fade_rb: RigidBody3D
	var fade_at := Vector3.ZERO

	func shoulder() -> Vector3:
		return body.global_transform * anchor

# --- Eingabe (Mensch oder Testbot) -----------------------------------------------
var move := Vector3.ZERO       ## x rechts, y hoch, z hinten, bezogen auf die Blickrichtung
var view := Basis.IDENTITY     ## Blickrichtung der Kamera
var sprint := false
var ruecken_kg := 0.0            ## Rucksack samt Inhalt, 0: keiner auf dem Ruecken
var slow := false
var brake := false
var relax := false
var reittier: RigidBody3D = null  ## traegt die Figur im Sattel: Pfoten halten nur, kein Gegenstoss
var cutting := false
var dose := false              ## rechte Pfote zielt mit der Schleimdose
var aim_point := Vector3.ZERO

# --- Zustand -----------------------------------------------------------------------
var figur := ""              ## leer: die gewaehlte (Figure.wahl), sonst fest, etwa fuer Vorschaubilder
var bau := Koerperbau.new()    ## Masse des Koerpers, wechseln mit verwandeln()
## Alle Figuren bewegen sich wie der Marder in der ersten Version (386a12a), mit allen Eigenheiten: keine Grenzen der Taille, kein
## Koerpergefuehl, Stuetzkraft ohne Ueberblenden, einfaches Halten. Masse, Kraft und Bremsen der Kleinen kommen weiter aus bau. `-- neubewegt` schaltet es ab.
var v1 := false
var chest: RigidBody3D
var pelvis: RigidBody3D
var limbs: Array[Limb] = []
var time := 0.0
var tick := 0
var vel := Vector3.ZERO
var com := Vector3.ZERO
var goal := Vector3.ZERO
var wish := Vector3.ZERO
var steer := Vector3.ZERO
var durch := false             ## vor ihm ist eine Oeffnung, durch die er passt
var tension := 1.0
var stun := 0.0
var ground_n := Vector3.ZERO
var near_n := Vector3.ZERO     ## naechste Flaeche: Normale
var near_d := 9.0
var near_h := 9.0              ## wirklicher Abstand zu dieser Flaeche, ohne Vorliebe fuer die Bauchseite
var threat_n := Vector3.ZERO
var threat_d := 99.0
var threat_p := Vector3.ZERO
var centre := Vector3.ZERO
var landing := 0.0             ## 0..1: dreht sich mit den Pfoten zur Wand
var narrow := 0.0              ## 0 frei .. 1 enge Roehre
var jet_a := Vector3.ZERO
var field := Vector3.ZERO
var held: RigidBody3D
var held_size := 0.2
var grip: Node3D               ## festsitzendes Teil, an dem gezerrt wird
var grip_at := Vector3.ZERO    ## Griffpunkt darauf (lokal)
var pull := 0.0                ## Zugkraft in N, geglaettet
var beam_from := Vector3.ZERO
var beam_to := Vector3.ZERO
var beam_hit := false
var beam_at := Vector3.ZERO   ## was er zuerst beruehrt, sonst sein Ende. Nur fuer Funken, Licht und Gluehspur
var beam_depth := 1.5         ## Laenge des Strahls ab der Duese. Er ist immer so lang, egal was im Weg ist, und schneidet alles darauf
var beam_on := false
var beam_ziel := Vector3.INF  ## eine Schnittform faehrt: genau bis hierhin reicht der Strahl
var beam_n := Vector3.UP
var beam_body: Object
var tail: PackedVector3Array = []
var tail_prev: PackedVector3Array = []   # Verlet-Vorposition
var tail_draw: PackedVector3Array = []   # fuer die Interpolation
var traglast := Traglast.new(self)         ## Modul am Tragegestell, leer ohne Aufruestung
var gefuehl := Koerpergefuehl.new(self)   ## haelt Glieder, Kopf und Rumpf auseinander
var gang := Gang.new(self)                ## Hoehe, Schleifen, Traegheit, unsichere Tritte
var _vel_last := Vector3.ZERO
var _space: PhysicsDirectSpaceState3D
var _pin: PinJoint3D
var tail_seg := TAIL_SEG
var _probe := PhysicsShapeQueryParameters3D.new()
var _ray := PhysicsRayQueryParameters3D.new()

# Messwerte fuer Tests und Anzeige
var stats := {"hard_hits": 0, "max_hit": 0.0, "plants": 0, "shoves": 0}

signal impact(strength: float, where: Vector3)
signal stepped(where: Vector3, normal: Vector3, force: float)
signal grabbed(item: RigidBody3D)
signal released(item: RigidBody3D)


func _ready() -> void:
	bau = Figure.bau_von(figur if figur != "" else Figure.wahl())
	_v1_waehlen()
	chest = _body(bau.kg_brust, bau.brust.x, bau.brust.y, Vector3.ZERO)
	pelvis = _body(bau.kg_becken, bau.becken.x, bau.becken.y, Vector3(0, 0, bau.abstand))
	_kopf_dran()
	for k in 4:
		var l := Limb.new()
		l.id = k
		l.front = k < 2
		l.side = -1.0 if k % 2 == 0 else 1.0
		l.body = chest if l.front else pelvis
		_glied_messen(l)
		l.foot = global_transform * (l.body.position + l.anchor + Vector3(l.side * 0.1, -0.4, 0) * l.g)
		l.foot_prev = l.foot
		limbs.push_back(l)
	var s := SphereShape3D.new()
	s.radius = 0.2
	_probe.shape = s
	_probe.exclude = [chest.get_rid(), pelvis.get_rid()]
	_ray.exclude = _probe.exclude
	_schwanz_neu()
	add_child(traglast)
	gang.waehlen(figur if figur != "" else Figure.wahl())


func _v1_waehlen() -> void:
	v1 = not OS.get_cmdline_user_args().has("neubewegt")
	gefuehl.schalten(not v1)


func _kopf_dran() -> void:
	var hs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = bau.kopf_r
	hs.shape = sp
	hs.position = bau.kopf_kugel
	chest.add_child(hs)
	if bau.buckel.size() == 2:
		var hb := CollisionShape3D.new()
		var kb := SphereShape3D.new()
		kb.radius = bau.buckel[1]
		hb.shape = kb
		hb.position = bau.buckel[0]
		chest.add_child(hb)
	_pin = PinJoint3D.new()
	add_child(_pin)
	_pin.global_position = chest.global_transform * Vector3(0, 0, bau.gelenk)
	_pin.node_a = _pin.get_path_to(chest)
	_pin.node_b = _pin.get_path_to(pelvis)


func _glied_messen(l: Limb) -> void:
	var a := bau.schulter if l.front else bau.huefte
	l.anchor = Vector3(l.side * a.x, a.y, a.z)
	l.l1 = bau.arm.x if l.front else bau.bein.x
	l.l2 = bau.arm.y if l.front else bau.bein.y
	l.g = bau.g_arm if l.front else bau.g_bein
	l.reach = l.l1 + l.l2 + 0.02 * l.g


func _schwanz_neu() -> void:
	tail_seg = bau.schwanz_laenge / TAIL_N
	tail.clear()
	for k in TAIL_N + 1:
		tail.push_back(pelvis.global_transform * (bau.schwanz_an + Vector3(0, 0.005 if v1 and bau.marder else 0.0, k * tail_seg)))
	tail_prev = tail.duplicate()
	tail_draw = tail.duplicate()


## Wechselt den Koerper im laufenden Spiel. Ort, Blick und Tempo bleiben, Gehaltenes faellt aus der Hand.
func verwandeln(neu: Koerperbau, an := Vector3.INF) -> void:
	drop()
	let_go()
	bau = neu
	_v1_waehlen()
	if traglast.masse() > traglast.grenze():
		traglast.abnehmen()
	if an != Vector3.INF:
		chest.global_position = an
	remove_child(_pin)
	_pin.free()
	for q: Array in [[chest, bau.brust, bau.kg_brust], [pelvis, bau.becken, bau.kg_becken]]:
		var b: RigidBody3D = q[0]
		for c in b.get_children():
			if c is CollisionShape3D:
				b.remove_child(c)
				c.free()
		b.mass = q[2]
		b.add_child(_kapsel(q[1]))
	var v := vel
	pelvis.global_transform = chest.global_transform * Transform3D(Basis.IDENTITY, Vector3(0, 0, bau.abstand))
	for b: RigidBody3D in [chest, pelvis]:
		b.linear_velocity = v
		b.angular_velocity = Vector3.ZERO
		b.reset_physics_interpolation()
	_kopf_dran()
	for l in limbs:
		_glied_messen(l)
		l.state = FREE
		l.item = null
		l.fade = 0.0
		l.cool = 0.1
		l.foot = l.shoulder() + chest.global_basis * Vector3(l.side * 0.1, -0.4, 0) * l.g
		l.foot_prev = l.foot
		l.foot_v = v
	_schwanz_neu()
	_vel_last = v
	gang.waehlen(figur if figur != "" else Figure.wahl())


## Wo hat ein anderer Koerper Platz, hier oder einen halben Schritt daneben? INF: nirgends.
func platz_fuer(neu: Koerperbau) -> Vector3:
	var raum := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.collision_mask = LAYER_WORLD
	q.exclude = _ray.exclude
	var teile := [[_kapsel(neu.brust), Vector3.ZERO], [_kapsel(neu.becken), Vector3(0, 0, neu.abstand)]]
	for k: Array in [[neu.kopf_kugel, neu.kopf_r]] + ([neu.buckel] if neu.buckel.size() == 2 else []):
		var c := CollisionShape3D.new()
		var s := SphereShape3D.new()
		s.radius = k[1]
		c.shape = s
		teile.push_back([c, k[0]])
	var gut := Vector3.INF
	var b := chest.global_basis.orthonormalized()
	for weg: Vector3 in [Vector3.ZERO, Vector3(0, 0.18, 0), Vector3(0, -0.18, 0), Vector3(0.18, 0, 0), Vector3(-0.18, 0, 0), Vector3(0, 0, -0.25), Vector3(0, 0, 0.25), Vector3(0, 0.36, 0), Vector3(0, -0.36, 0)]:
		var at := chest.global_position + b * weg
		var frei := true
		for t: Array in teile:
			var c: CollisionShape3D = t[0]
			q.shape = c.shape
			q.transform = Transform3D(b, at) * Transform3D(c.basis, t[1])
			if raum.intersect_shape(q, 1).size():
				frei = false
				break
		if frei and weg != Vector3.ZERO: # nicht auf die andere Seite einer Wand
			frei = _cast(chest.global_position, at).is_empty()
		if frei:
			gut = at
			break
	for t: Array in teile:
		(t[0] as Node).free()
	return gut


static func _kapsel(m: Vector2) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	var cs := CapsuleShape3D.new()
	cs.radius = m.x
	cs.height = m.y
	c.shape = cs
	c.rotation.x = PI * 0.5
	return c


func _body(m: float, r: float, len_: float, at: Vector3) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.mass = m
	b.position = at
	b.gravity_scale = 0.0
	b.can_sleep = false
	b.continuous_cd = true
	b.collision_layer = LAYER_PLAYER
	b.collision_mask = LAYER_WORLD | LAYER_ITEM
	b.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	b.angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	var pm := PhysicsMaterial.new()
	pm.friction = 0.25
	pm.bounce = 0.05
	b.physics_material_override = pm
	b.add_child(_kapsel(Vector2(r, len_)))
	add_child(b)
	return b


func teleport(at: Vector3, facing: Basis, v := Vector3.ZERO) -> void:
	var from := chest.global_transform
	var to := Transform3D(facing, at)
	var d := to * from.affine_inverse()
	for b: RigidBody3D in [chest, pelvis]:
		b.global_transform = to * Transform3D(Basis.IDENTITY, Vector3.ZERO if b == chest else Vector3(0, 0, bau.abstand))
		b.linear_velocity = v
		b.angular_velocity = Vector3.ZERO
		b.reset_physics_interpolation()
	for l in limbs:
		l.foot = d * l.foot
		l.foot_prev = l.foot
		l.foot_v = v
		l.state = FREE
	_schwanz_neu()
	vel = v
	_vel_last = v


# =====================================================================================
func _physics_process(dt: float) -> void:
	time += dt
	tick += 1
	_space = get_world_3d().direct_space_state
	com = (chest.global_position * bau.kg_brust + pelvis.global_position * bau.kg_becken) / bau.kg
	vel = (chest.linear_velocity * bau.kg_brust + pelvis.linear_velocity * bau.kg_becken) / bau.kg
	_feel_impact(dt)
	field = _haften(Forces.accel_at(com))
	_push_all(field)
	wish = (view * move).limit_length()
	_sense()
	_set_goal(dt)
	_limbs(dt)
	gefuehl.schritt(dt)
	_jets(dt)
	_orient(dt)
	_waist()
	_carry(dt)
	_tug()
	_beam()
	_tail(dt)
	_vel_last = (chest.linear_velocity * bau.kg_brust + pelvis.linear_velocity * bau.kg_becken) / bau.kg


## Ein Schneckenfuss saugt sich fest: nahe an einer Flaeche bleibt vom Kraftfeld nur ein Rest uebrig.
func _haften(a: Vector3) -> Vector3:
	if not bau.klebt or a.length() < 0.5:
		return a
	var nah := 1.0 if planted() > 0 else smoothstep(1.0, 0.6, near_d / maxf(bau.stand, 0.1))
	return a * (1.0 - 0.85 * nah * tension)


## Beschleunigung auf den ganzen Koerper.
func _push_all(a: Vector3) -> void:
	chest.apply_central_force(a * bau.kg_brust)
	pelvis.apply_central_force(a * bau.kg_becken)


## Harte Stoesse machen schlaff, danach kommt die Spannung zurueck.
func _feel_impact(dt: float) -> void:
	var dv := (vel - _vel_last).length()
	stats.max_hit = maxf(stats.max_hit, dv)
	if dv > 1.6 and time > 0.3:
		stats.hard_hits += 1
		impact.emit(dv, com)
		if dv > 2.4:
			var hart := dv * (0.45 if bau.buckel.size() == 2 else 1.0) # das Haus faengt den Stoss ab
			tension = minf(tension, clampf(1.15 - hart * 0.17, 0.05, 1.0))
			stun = clampf(hart * 0.08, 0.15, 0.7)
	if relax:
		tension = move_toward(tension, 0.04, dt * 6.0)
	elif stun > 0.0:
		stun -= dt
	else:
		tension = move_toward(tension, 1.0, dt * 1.5)


# --- Wahrnehmung ----------------------------------------------------------------------

func _cast(from: Vector3, to: Vector3, mask := LAYER_WORLD) -> Dictionary:
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = mask
	return _space.intersect_ray(_ray)


## Kugel entlang motion schieben. Ergebnis: freier Anteil 0..1
func _sweep(from: Vector3, motion: Vector3, r := 0.2, mask := LAYER_WORLD) -> float:
	(_probe.shape as SphereShape3D).radius = r
	_probe.transform = Transform3D(Basis.IDENTITY, from)
	_probe.motion = motion
	_probe.collision_mask = mask
	return _space.cast_motion(_probe)[0]


func _sense() -> void:
	# Gefahr voraus: womit stosse ich in der naechsten halben Sekunde zusammen?
	threat_d = 99.0
	threat_n = Vector3.ZERO
	var sp := vel.length()
	var head := chest.global_position
	if sp > 0.5:
		var hin := vel.normalized()
		if not bau.marder and durch and has_wish() and steer.dot(hin) > 0.7:
			hin = steer.normalized() # er zielt durch das Loch, der Rand daneben ist keine Gefahr
		var look := hin * clampf(sp * 0.6, 0.6 * bau.rumpf, 4.5)
		var f := _sweep(head, look, 0.17 * bau.dicke)
		if f < 1.0:
			var at := head + look * f
			var h := _cast(at, at + vel.normalized() * 0.5)
			if h.is_empty():
				_probe.transform.origin = at + vel.normalized() * 0.04
				_probe.motion = Vector3.ZERO
				h = _space.get_rest_info(_probe)
			if not h.is_empty():
				threat_n = h.normal
				threat_p = h.get("position", h.get("point", at))
				threat_d = f * look.length() + 0.17 * bau.dicke
	if tick % 2 == 0:
		_feel_walls()
	if tick % 3 == 0:
		_find_way()


## Acht Tastrichtungen quer zur Bewegung: naechste Wand, Roehrenmitte, Enge.
func _feel_walls() -> void:
	var f := wish.normalized() if wish.length() > 0.1 else (vel.normalized() if vel.length() > 0.8 else -chest.global_basis.z)
	var up := chest.global_basis.y
	up = (up - f * up.dot(f))
	up = up.normalized() if up.length() > 0.1 else chest.global_basis.x
	var rt := f.cross(up)
	var dist := PackedFloat32Array()
	near_d = 9.0
	var weit := bau.stand       # Enge misst sich an den eigenen Beinen, Waende sieht er auch weiter weg
	for k in 8:
		var d := up.rotated(f, TAU * k / 8.0)
		var h := _cast(com, com + d * 1.7)
		var len_ := 1.7
		if not h.is_empty():
			len_ = com.distance_to(h.position)
			var bias := len_ - 0.25 * maxf(0.0, d.dot(-up)) # Bauchseite bevorzugt
			if bias < near_d:
				near_d = bias
				near_n = h.normal
				near_h = (com - h.position).dot(near_n)
		dist.push_back(len_)
	var fh := _cast(com, com + f * 1.5)
	if not fh.is_empty() and com.distance_to(fh.position) < near_d - 0.35 * weit:
		near_d = com.distance_to(fh.position)
		near_n = fh.normal
		near_h = (com - fh.position).dot(near_n)
	if near_d > 1.7:
		near_n = Vector3.ZERO
	var c := Vector3.ZERO
	var tight := 0.0
	for k in 4:
		var span := dist[k] + dist[k + 4]
		if span < 2.0 * weit:
			var d := up.rotated(f, TAU * k / 8.0)
			c += d * (dist[k] - dist[k + 4]) * 0.5
			tight += 0.34 * smoothstep(2.0 * weit, 1.3 * weit, span)
	narrow = lerpf(narrow, minf(tight, 1.0), 0.25)
	centre = c
	if rt.is_zero_approx():
		centre = Vector3.ZERO


## Oeffnungen finden: wenn der direkte Weg versperrt ist, leicht zur besten freien Richtung lenken.
func _find_way() -> void:
	if wish.length() < 0.1:
		steer = Vector3.ZERO
		durch = false
		return
	var d := wish.normalized()
	var look := clampf(vel.length() * 0.55 + 0.7 * bau.rumpf, 0.8 * bau.rumpf, 2.6)
	var here := chest.global_position
	var free0 := _sweep(here, d * look, bau.schlupf)
	if free0 >= 0.999:
		steer = steer.lerp(d, 0.6).normalized()
		durch = true
		return
	var best := d
	var best_s := free0 * 1.15 + 0.62
	durch = false
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	for ang: float in [0.36, 0.72] if bau.marder else [0.07, 0.16, 0.36, 0.72]: # kleine zielen auch auf kleine Loecher
		var ring := 0 if ang == 0.36 or ang == 0.07 else 1
		for k in 8:
			var ax := u.rotated(d, TAU * (k + ring * 0.5) / 8.0)
			var q := d.rotated(ax, ang)
			var open_ := _sweep(here, q * look, bau.schlupf)
			if open_ < 0.85 and open_ < free0 + 0.45:
				continue # keine echte Oeffnung, nur eine schraege Wand
			var s := open_ * 1.15 + q.dot(d) * 0.62 + (q.dot(steer) * 0.22 if steer != Vector3.ZERO else 0.0)
			if s > best_s + 0.03:
				best_s = s
				best = q
				durch = open_ >= 0.98
	if durch and gang.an and not bau.marder and _sweep(here, best * look * 1.7, bau.schlupf) > 0.98:
		gang.loch = 0.5 # geht dahinter wirklich weiter, nicht nur schraeg an einer Wand entlang
	steer = steer.lerp(best, 0.45).normalized() if steer != Vector3.ZERO else best


# --- Absicht ---------------------------------------------------------------------------

func planted() -> int:
	var n := 0
	for l in limbs:
		if l.state == PLANT:
			n += 1
	return n


## Das Greiffeld traegt nur auf freier Bahn. Ist der Weg versperrt oder zielt er auf eine Oeffnung, zaehlt echter Halt:
## sonst haelt es ihn vor dem Loch fest. Mit X packt er wirklich zu, und quer zerrender Sog ist zu stark fuer Luft.
func _feld_frei() -> bool:
	return bau.greiffeld > 0.0 and gang.an and gang.loch <= 0.0 and gang.frei() > 0.5 and grip == null and not brake \
		and (field - near_n * field.dot(near_n)).length() < 3.0 \
		and (not has_wish() or durch and steer.dot(wish.normalized()) > 0.95)


## Traegt ihn gerade sein Greiffeld ueber einer Flaeche? Dann bleibt er auf dieser Hoehe, statt zu ihr hin zu ziehen.
func schwebt() -> bool:
	return _feld_frei() and near_n != Vector3.ZERO and held == null \
		and near_h > gang.hoehe() + 0.12 and near_h < gang.hoehe() + bau.greiffeld


## Halt zaehlt fuer die Duesen nur so viel, wie er traegt
func _stuetze() -> float:
	var n := 0.0
	for l in limbs:
		if l.state == PLANT:
			n += 1.0 if l.luft <= 0.0 else FELD_KRAFT
	return n / 4.0


func has_wish() -> bool:
	return wish.length() > 0.08


## Rucksack gegen das eigene Gewicht, 0 ohne. rucksack.gd setzt ruecken_kg. Die Traegheit selbst kommt aus der Feder am
## Beutel, hier steht nur, wie er sich darauf einstellt: langsamer, traeger beim Drehen, frueher bremsen, kaum Sprint.
func beladen() -> float:
	return minf(ruecken_kg / bau.kg, 2.0)


## Wie schwer traegt er gegen sein eigenes Gewicht? Kleine werden mit Last langsamer und stemmen sich staerker dagegen,
## sonst schleudert die Ladung sie im Kreis. Der Marder bleibt, wie er ist.
func _last() -> float:
	return 0.0 if bau.marder else minf(((held.mass if held else 0.0) + traglast.masse()) / bau.kg, 3.0)


func _set_goal(_dt: float) -> void:
	var schwer := beladen()
	var renn := lerpf(SPEED_SPRINT, SPEED, smoothstep(0.25, 0.8, schwer)) # mit vollem Rucksack rennt niemand
	var v := (renn if sprint else (SPEED_SLOW if slow else SPEED)) * bau.tempo
	v /= 1.0 + 0.5 * _last() + 0.45 * schwer
	var hoch := bau.stand
	var sperrig := held_size * 0.8 if held and not bau.marder else 0.0 # Last mitdenken, sonst haengt sie fest
	if has_wish():
		var d := steer if steer != Vector3.ZERO else wish.normalized()
		goal = d * v * minf(wish.length(), 1.0)
		if near_n != Vector3.ZERO and narrow < 0.45:
			# Marder laufen gern an Flaechen entlang: sanft in Reichweite der Pfoten ziehen
			var along := 1.0 - absf(d.dot(near_n))
			var away := d.dot(near_n)
			if away < 0.55 and near_d < 1.6:
				var zu_hoch := near_d - CLEAR * hoch - sperrig
				if gang.an:
					zu_hoch = lerpf(zu_hoch, near_h - gang.hoehe(), gang.frei())
				if schwebt():
					zu_hoch = 0.0
				elif bau.greiffeld > 0.0 and durch and not brake and gang.loch <= 0.0 and held == null and near_h > gang.hoehe() + bau.greiffeld:
					zu_hoch = (near_h - gang.hoehe() - bau.greiffeld * 0.9) * 0.4 # sacht, nur bis ins Feld hinein
				goal -= near_n * clampf(zu_hoch * 2.2 / hoch, -1.6, 1.3) * along
		goal += centre * 4.0 * narrow
		if near_n != Vector3.ZERO and (near_d < 0.6 * hoch if not gang.an or gang.frei() < 0.5 else near_h < 0.75 * gang.hoehe()):
			goal -= near_n * minf(0.0, goal.dot(near_n))
	elif brake or cutting:
		goal = Vector3.ZERO
		if brake and not cutting and (gang.an or not bau.marder) and held == null and not schwebt() and planted() < 2 and vel.length() < 1.3 and near_d < 1.6 and near_d > CLEAR * hoch * 0.7:
			goal = -near_n * 0.6 # Festhalten heisst anfassen: kurze Beine muessen dafuer erst hin
	elif vel.length() < 1.3 and (near_d < (1.0 if bau.marder else 0.8) or schwebt()):
		goal = Vector3.ZERO # sich festhalten
		if schwebt():
			pass # das Feld haelt ihn hier oben
		elif not bau.marder and planted() < 2 and near_n != Vector3.ZERO and near_d > CLEAR * hoch * 0.7:
			goal = -near_n * 0.5 # kurze Beine: erst noch heran
		elif gang.an and near_n != Vector3.ZERO and gang.frei() > 0.5 and near_h > gang.hoehe() + 0.04:
			goal = -near_n * minf((near_h - gang.hoehe()) * 2.0, 0.4) # sich hinstellen statt auf Zehenspitzen schweben
	else:
		goal = vel          # treiben lassen: der Impuls bleibt erhalten
	# Vor einer Wand nur so schnell sein, wie Duesen und Beine noch abfangen koennen
	var vn := -vel.dot(threat_n)
	var land := 0.0
	if threat_n != Vector3.ZERO and vn > 0.3:
		var ok := sqrt(2.0 * RETRO * bau.vorsicht / (1.0 + schwer) * maxf(0.0, threat_d - lerpf(bau.bremsweg.x, bau.bremsweg.y, narrow))) + lerpf(1.3, 0.9, narrow) * sqrt(minf(hoch, 1.0))
		var into := -goal.dot(threat_n)
		if into > ok and (has_wish() or into > 4.0):
			goal += threat_n * (into - ok)
		if vn > 1.4 and threat_d / vn < 0.75 and narrow < 0.5 and not (gang.an and gang.loch > 0.0 and not bau.marder):
			land = 1.0
	landing = move_toward(landing, land, _dt * (9.0 if land > landing else 3.0))


# --- Gliedmassen -------------------------------------------------------------------------

func _limbs(dt: float) -> void:
	gang.schritt(dt)
	var n := planted()
	var swinging := 0
	ground_n = Vector3.ZERO
	for l in limbs:
		if l.state == SWING:
			swinging += 1
		if l.state == PLANT:
			ground_n += l.normal
	if n > 0:
		ground_n = (ground_n / n)
	# Welche Beschleunigung sollen die Beine liefern?
	var need := (goal - vel) * 9.0
	if gang.an and need.dot(goal) > 0.0:
		need *= gang.kraft()
	if goal != vel:
		need -= field
	var cap := LEG * (1.35 if sprint else 1.0) * bau.kraft
	need = need.limit_length(cap)
	for l in limbs:
		l.foot_prev = l.foot
		l.t += dt
		l.cool -= dt
		l.load = Vector3.ZERO
		if tension < 0.3 and l.state != FREE and l.state != WORK:
			l.state = FREE
			l.cool = 0.25
		_fade_out(l, dt)
		match l.state:
			FREE when l.schleif > 0.0:
				_limb_schleif(l, dt)
			FREE:
				_limb_float(l, dt)
				if l.cool <= 0.0 and tension > 0.45 and (tick + l.id) % 2 == 0:
					if not _try_shove(l):
						var urgent := threat_d < 1.2 and vel.dot(threat_n) < -0.8
						if urgent or swinging < (3 if gang.an and gang.fuehrt() else 2):
							if _find_hold(l):
								swinging += 1
			SWING:
				_limb_swing(l, dt)
			PLANT:
				_limb_push(l, need, n)
			SHOVE:
				_limb_shove(l, dt)
			WORK:
				pass # Hand wird von _carry() oder _beam() gefuehrt


func _release_fade(l: Limb) -> void:
	if l.fade_f.length() > 1.0 and not v1:
		l.fade = 1.0


## Nach dem Loslassen laeuft die Stuetzkraft kurz aus, mit gleicher Gegenkraft auf das Gehaltene.
func _fade_out(l: Limb, dt: float) -> void:
	if l.fade <= 0.0:
		return
	if l.state == PLANT:
		l.fade = 0.0
		return
	l.fade = maxf(0.0, l.fade - dt / PLANT_RAMP)
	var f := l.fade_f * l.fade * l.fade
	var share := 0.62 if l.front else 0.38
	if is_instance_valid(l.fade_rb):
		if l.fade_rb != reittier:
			l.fade_rb.apply_force(-f, l.fade_at - l.fade_rb.global_position)
	chest.apply_central_force(f * share)
	pelvis.apply_central_force(f * (1.0 - share))
	if l.fade <= 0.0:
		l.fade_f = Vector3.ZERO


func _rest_pose(l: Limb) -> Vector3:
	var fast := smoothstep(0.6, 3.5, vel.length()) * (1.0 - narrow * 0.25)
	var paddle := sin(time * 2.1 + l.id * 1.9) * 0.035
	var a: Vector3
	var b: Vector3
	if l.front:
		a = Vector3(l.side * 0.13, -0.34 + paddle, -0.26)
		b = Vector3(l.side * 0.04, -0.2 + paddle, -0.5 + l.side * 0.07)
	else:
		a = Vector3(l.side * 0.12, -0.42 + paddle, 0.14)
		b = Vector3(l.side * 0.05, -0.16 + paddle, 0.6 + l.side * 0.06)
	return gefuehl.fang(l, a.lerp(b, fast) * l.g)


## Das Bein ist ausgestreckt: die Pfote gleitet ohne Kraft hinterher, bis sie vorgezogen wird.
func _limb_schleif(l: Limb, dt: float) -> void:
	l.schleif -= dt
	if not is_instance_valid(l.on) or gang.dringend():
		l.schleif = 0.0
		return
	var s := l.shoulder()
	var at := l.on.global_transform * l.local + (vel - l.normal * vel.dot(l.normal)) * 0.72 * dt
	at = s + (at - s).limit_length(l.reach * 0.99)
	l.local = l.on.global_transform.affine_inverse() * at
	l.foot = at
	l.foot_v = _vel_at(l.body, s)


## Freies Glied: federt weich zur Ruhehaltung und schleppt nach (schlaff bei wenig Spannung).
func _limb_float(l: Limb, dt: float) -> void:
	var s := l.shoulder()
	var want := s + l.body.global_basis * _rest_pose(l) + gefuehl.weich[l.id]
	var base := _vel_at(l.body, s)
	var k := lerpf(3.0, 130.0, tension * tension)
	var c := lerpf(1.6, 17.0, tension)
	l.foot_v += ((want - l.foot) * k - (l.foot_v - base) * c + field * 0.6) * dt
	# Weiche Reichweite: ab 80 % der Armlaenge zieht eine Feder zur Schulter und bremst das Hinausschwingen
	var out := l.foot - s
	var od := out.length()
	if od > l.reach * REACH_SOFT and not v1:
		var e := (od - l.reach * REACH_SOFT) / (l.reach * (1.0 - REACH_SOFT))
		var dir := out / od
		var vo := (l.foot_v - base).dot(dir)
		l.foot_v -= dir * (e * e * 260.0 * dt + maxf(0.0, vo) * minf(e, 1.0) * 0.4)
	var to := l.foot + l.foot_v * dt
	var h := _cast(s, to + (to - s).normalized() * 0.05)
	if not h.is_empty():
		var p: Vector3 = h.position + h.normal * 0.035 * l.g
		l.foot_v = (l.foot_v - h.normal * minf(0.0, (l.foot_v - base).dot(h.normal)))
		to = p
	l.foot = s + (to - s).limit_length(l.reach)
	l.normal = l.normal.lerp(l.body.global_basis.y, 0.15).normalized()


func _vel_at(b: RigidBody3D, p: Vector3) -> Vector3:
	return b.linear_velocity + b.angular_velocity.cross(p - b.global_position)


## Halt suchen: ein paar Tastrichtungen, der nuetzlichste Punkt gewinnt.
func _find_hold(l: Limb) -> bool:
	var want_move := has_wish()
	var danger := threat_d < maxf(1.0, vel.length() * 0.45) and vel.dot(threat_n) < -0.6
	if not want_move and not danger and vel.length() > 1.6 and not brake:
		return false
	if near_d > 1.35 * bau.stand + bau.greiffeld and not danger:
		return false
	var b := l.body.global_basis
	var dur := lerpf(0.2, 0.11, clampf(vel.length() / 6.0, 0.0, 1.0))
	if gang.an and not danger and not gang.dringend():
		dur = gang.dauer(dur)
	var s := l.shoulder() + vel * dur * 0.9
	var out := (b.x * l.side * 0.75 - b.y * 0.8).normalized()
	var trav := goal.normalized() if want_move else (vel.normalized() if vel.length() > 0.3 else Vector3.ZERO)
	var ahead := 0.75 if l.front else 0.35
	var dirs := [out + trav * ahead, -b.y + trav * ahead, b.x * l.side + trav * ahead, out + (-b.z if l.front else b.z) * 0.5]
	if near_n != Vector3.ZERO:
		dirs.push_back(-near_n + trav * ahead)
		dirs.push_back(-near_n + b.x * l.side * 0.45)
		if gang.an and want_move and not l.front:
			dirs.push_back(-near_n + trav * 0.75)
	if danger:
		dirs.push_back(-threat_n + b.x * l.side * 0.3 + b.y * (0.2 if l.front else -0.3))
		dirs.push_back(-threat_n + vel.normalized() * 0.5)
		if not v1:
			dirs.push_back(-threat_n + b.x * l.side * 0.35 + b.z * (-0.45 if l.front else 0.45)) # jede Pfote in ihr Revier
	if want_move and not l.front:
		dirs.push_back(-trav + out * 0.6)
	var best := 0.35
	var hit := {}
	var hit_luft := 0.0
	var feld := not cutting and (_feld_frei() or bau.greiffeld > 0.0 and gang.an and danger and vel.length() > 3.0 and not has_wish())
	for d: Vector3 in dirs:
		if d.length() < 0.05:
			continue
		var h := _cast(s, s + d.normalized() * l.reach * 0.97)
		var luft := 0.0
		if h.is_empty() and feld:
			h = _cast(s, s + d.normalized() * (l.reach + bau.greiffeld))
			# Eine Wand quer im Weg ist kein Boden: sonst stuende er vor jeder Oeffnung auf dem Rand
			if not h.is_empty() and (danger or trav == Vector3.ZERO or trav.dot(h.normal) > -0.35):
				var spitze := s + d.normalized() * l.reach * 0.74
				luft = (spitze - (h.position as Vector3)).dot(h.normal)
				h.position = spitze
			if luft < 0.03:
				continue
		if h.is_empty():
			continue
		var hn: Vector3 = h.normal
		var r: Vector3 = h.position - s
		var len_ := r.length()
		if len_ < 0.14 * l.g:
			continue
		var score := 0.7 - absf(len_ / l.reach - 0.72) * 0.8
		if luft > 0.0:
			score -= 0.12 # eine echte Flaeche geht vor
		score -= maxf(0.0, 0.45 - hn.dot(-r / len_)) * 1.2     # streifender Kontakt haelt schlecht
		score -= maxf(0.0, -(b.inverse() * r).x * l.side - 0.06 * l.g) * 2.6 / l.g  # Beine nicht ueberkreuzen
		if gang.an and not danger: # Beine unter den Koerper, nicht zur Seite
			score -= maxf(0.0, (b.inverse() * r).x * l.side - 0.05 * l.g) * 1.8 * gang.frei() / l.g
		if want_move:
			score += maxf(0.0, trav.dot(hn)) * 0.7             # Abstossen moeglich
			score += clampf(r.dot(trav) / l.reach, -0.3, 0.7) * (0.8 if l.front else 0.5)
		if danger:
			score += maxf(0.0, -vel.normalized().dot(hn)) * 1.1
		for o in limbs:
			if o != l and (o.state == PLANT or o.state == SWING) and o.target.distance_to(h.position) < 0.16 * l.g:
				score -= 0.5
		if score > best:
			score -= gefuehl.halt_abzug(l, s, h.position, danger)
		if score > best:
			best = score
			hit = h
			hit_luft = luft
	if hit.is_empty():
		l.cool = 0.05
		return false
	l.state = SWING
	l.t = 0.0
	l.dur = dur if not danger else minf(dur, 0.1)
	l.target = hit.position + hit.normal * 0.02
	l.normal = hit.normal
	l.on = hit.collider
	l.luft = hit_luft
	l.local = l.on.global_transform.affine_inverse() * l.target
	l.from_rel = l.foot - l.shoulder()
	if gang.an:
		gang.hebt(l)
		gang.tritt(l)
	return true


func _limb_swing(l: Limb, _dt: float) -> void:
	if not is_instance_valid(l.on):
		l.state = FREE
		return
	l.target = l.on.global_transform * l.local
	var s := l.shoulder()
	if gang.an and l.dur - l.t > 0.07 and gang.dringend(): # jetzt zaehlt Halt: den Rest des Schritts abkuerzen
		l.from_rel = l.foot - s
		l.t = 0.0
		l.dur = 0.07
	var u := clampf(l.t / l.dur, 0.0, 1.0)
	var e := u * u * (3.0 - 2.0 * u)
	l.foot = (s + l.from_rel).lerp(l.target, e) + (l.normal * (gang.hub(l) if gang.an else 0.07 * l.g) + gefuehl.weich[l.id] * 1.3) * sin(PI * u)
	l.foot = s + (l.foot - s).limit_length(l.reach)
	l.foot_v = vel
	if u >= 1.0:
		if s.distance_to(l.target) <= l.reach * 1.02:
			if gang.an and gang.nachsetzen(l):
				return
			l.state = PLANT
			l.t = 0.0
			l.foot = l.target
			stats.plants += 1
			if l.luft <= 0.0: # in der Luft staubt nichts
				stepped.emit(l.foot, l.normal, maxf(0.0, -vel.dot(l.normal)))
		else:
			l.state = FREE
			l.cool = 0.04


## Glied mit Halt: druecken, ziehen, abfedern. Die Gegenkraft geht in das, woran es sich haelt.
func _limb_push(l: Limb, need: Vector3, n: int) -> void:
	if not is_instance_valid(l.on):
		l.state = FREE
		return
	l.target = l.on.global_transform * l.local
	l.foot = l.target
	var s := l.shoulder()
	var r := s - l.foot
	var len_ := r.length()
	var trav := goal.normalized() if goal.length() > 0.2 else Vector3.ZERO
	var done := len_ > l.reach * 1.0
	if has_wish():
		done = done or (len_ > l.reach * (gang.kleben(l) if gang.an and gang.frei() > 0.5 else 0.88) and r.dot(trav) > 0.0) or (l.t > 0.9 and grip == null)
	elif len_ < 0.12 * l.g:
		done = true
	if done:
		_release_fade(l)
		l.state = FREE
		l.cool = 0.02
		if gang.an and r.dot(trav) > 0.0:
			l.schleif = gang.schleifen()
			l.schleif = maxf(0.0, l.schleif + gang.im_schritt(l, l.schleif))
		return
	var nn := l.normal
	var v_rel := vel
	var rb := l.on as RigidBody3D
	if rb:
		v_rel -= rb.linear_velocity
	var a := need / maxf(n, 1.0)
	# Strebe: Abstand zur Flaeche halten und Aufprall ueber den ganzen Beinweg abbauen
	var h := r.dot(nn)
	var vn := v_rel.dot(nn)
	var frei := CLEAR * minf(bau.stand, l.g * 1.35)
	if h < frei:
		a += nn * maxf(0.0, (frei - h) * 55.0 - vn * 9.0) / maxf(n, 1.0)
	if vn < -0.7:
		a += nn * minf(LEG_BRACE, vn * vn / (2.0 * maxf(h + l.luft - 0.2 * bau.stand, 0.06 * bau.stand))) / maxf(n, 1.0)
	# Krallen und Haftpolster: ziehen geht, aber schwaecher als druecken
	var an := a.dot(nn)
	var at := a - nn * an
	an = clampf(an, -LEG * 0.4 * bau.haftung, LEG_BRACE * bau.kraft)
	at = at.limit_length(LEG * 0.95 * minf(bau.haftung, bau.kraft * 1.2))
	var f := (nn * an + at) * bau.kg * tension * (1.15 if not l.front else 0.9)
	f = f.limit_length(1100.0)
	if l.luft > 0.0:
		f *= FELD_KRAFT # dichte Luft gibt nach
	if not v1:
		f *= smoothstep(0.0, PLANT_RAMP, l.t) # sanft aufbauen, sonst schlaegt das Becken aus
	if rb:
		f = f.limit_length(rb.mass * 14.0)
		if rb != reittier:
			rb.apply_force(-f, l.foot - rb.global_position)
	l.load = f
	l.fade_f = f
	l.fade_rb = rb
	l.fade_at = l.foot
	var share := 0.62 if l.front else 0.38
	chest.apply_force(f * share, (s - chest.global_position) * 0.22 if l.front else Vector3.ZERO)
	pelvis.apply_force(f * (1.0 - share), (s - pelvis.global_position) * 0.22 if not l.front else Vector3.ZERO)


# --- Hindernisse aus dem Weg raeumen -----------------------------------------------------

func _try_shove(l: Limb) -> bool:
	if not l.front or vel.length() < 0.35 and not has_wish():
		return false
	var d := (goal if goal.length() > 0.3 else vel).normalized()
	var from := chest.global_position
	var look := clampf(vel.length() * 0.45 + 0.75 * bau.rumpf, 0.8 * bau.rumpf, 1.9)
	var f := _sweep(from, d * look, 0.26 * bau.dicke, LAYER_ITEM)
	if f >= 1.0:
		return false
	_probe.transform.origin = from + d * (look * f + 0.05)
	_probe.motion = Vector3.ZERO
	var hit := _space.get_rest_info(_probe)
	if hit.is_empty():
		return false
	var it := instance_from_id(hit.collider_id) as RigidBody3D
	if it == null or it == held or it.freeze or it.mass > 40.0:
		return false
	for o in limbs:
		if o != l and o.item == it and o.state == SHOVE:
			return false
	if l.shoulder().distance_to(it.global_position) > l.reach + 0.35:
		return false
	var off := it.global_position - from
	off -= d * off.dot(d)
	var lat := off.normalized() if off.length() > 0.04 else chest.global_basis.x * l.side
	# die Pfote nehmen, die auf der richtigen Seite liegt
	if lat.dot(chest.global_basis.x) * l.side < -0.35:
		return false
	l.state = SHOVE
	l.t = 0.0
	l.item = it
	l.shove_dir = (lat + (-d) * 0.35 - near_n * 0.0).normalized()
	l.from_rel = l.foot - l.shoulder()
	stats.shoves += 1
	return true


func _limb_shove(l: Limb, _dt: float) -> void:
	var it := l.item
	if not is_instance_valid(it) or l.t > 0.55:
		l.state = FREE
		l.item = null
		l.cool = 0.05
		return
	var s := l.shoulder()
	var h := _cast(s, it.global_position, LAYER_ITEM)
	var p: Vector3 = h.position if not h.is_empty() and h.collider == it else it.global_position
	var u := clampf(l.t / 0.12, 0.0, 1.0)
	l.foot = s + ((s + l.from_rel).lerp(p, u) - s).limit_length(l.reach)
	l.normal = (s - p).normalized()
	l.foot_v = vel
	if u >= 1.0 and s.distance_to(p) < l.reach + 0.12:
		var v_goal := vel * 0.35 + l.shove_dir * 1.9
		var f := (v_goal - it.linear_velocity) * it.mass * 11.0
		f = f.limit_length(320.0)
		it.apply_force(f, (p - it.global_position) * 0.35)
		chest.apply_central_force(-f)
		l.load = -f


# --- Duesen und Ausrichtung ------------------------------------------------------------------

func _jets(_dt: float) -> void:
	var support := _stuetze()
	var a := (goal - vel) * 3.2
	if brake or cutting:
		a -= field # beim Schneiden und Bremsen gegen Sog und Schwerkraft halten
	var cap := JET * (1.5 if sprint else 1.0) * (1.0 - support * 0.75) * tension * (1.0 + 0.6 * _last())
	if goal == vel:
		a = -vel * 0.02 # Restdrift kaum merklich ausgleichen
		cap = 0.1
	elif not has_wish() and not brake and not cutting:
		cap *= 0.6
	if threat_n != Vector3.ZERO and (goal - vel).dot(threat_n) > 0.5 and vel.dot(threat_n) < -1.0:
		cap = maxf(cap, RETRO * tension)
		if not bau.marder: # kurze Beine: sofort voll bremsen statt der Sollkurve hinterher
			a *= 2.8
	if brake and _bremskraft() > 0.0:
		cap = maxf(cap, _bremskraft())
		a *= 2.5
	if gang.an and has_wish() and a.dot(goal) > 0.0:
		cap *= lerpf(0.4, 1.0, minf(gang.kraft(), 1.0))
	jet_a = a.limit_length(cap)
	_push_all(jet_a)


## Kurze Beine erreichen mitten im Gang keine Wand, an der sie bremsen koennten. Mit X bremsen Kleine deshalb staerker mit
## den Duesen und stehen etwa so schnell wie der Marder. 0: es bleibt beim ueblichen Schub.
func _bremskraft() -> float:
	return 0.0 if bau.marder or vel.length() < 0.8 or has_wish() else RETRO * tension


func _orient(dt: float) -> void:
	var cam_f := -view.z
	var cam_u := view.y
	var f := -chest.global_basis.z
	var want_f := f
	if grip:
		want_f = (grip.global_transform * grip_at - chest.global_position).normalized()
	elif cutting or (held and not has_wish()):
		want_f = (aim_point - chest.global_position).normalized() if cutting else cam_f
	elif has_wish():
		var d := goal.normalized() if goal.length() > 0.3 else wish.normalized()
		var fw := d.dot(cam_f)
		if fw > -0.35:
			want_f = (d + cam_f * 0.35 * (1.0 - narrow)).normalized()
		else:
			want_f = cam_f # rueckwaerts: Blick nach vorn behalten
		if narrow > 0.5:
			want_f = d if fw > -0.35 else -d
	elif vel.length() > 1.5:
		want_f = f.lerp(vel.normalized() if vel.normalized().dot(f) > -0.2 else f, 0.3).normalized()
	var want_u := cam_u
	if ground_n.length() > 0.45:
		want_u = cam_u.lerp(ground_n.normalized(), 0.82)
	elif near_n != Vector3.ZERO and near_d < 1.0 * bau.stand and narrow < 0.5:
		want_u = cam_u.lerp(near_n, 0.55)
	if field.length() > 1.0:
		want_u = want_u.lerp(-field.normalized(), 0.4)
	if landing > 0.0:
		# Bauch und Pfoten zur Wand, Kopf dorthin, wo er vorher schon oben war
		var lf := cam_u - threat_n * cam_u.dot(threat_n)
		if lf.length() < 0.3:
			lf = f - threat_n * f.dot(threat_n)
		want_f = want_f.lerp(lf.normalized(), landing).normalized()
		want_u = want_u.lerp(threat_n, landing)
	want_u -= want_f * want_u.dot(want_f)
	if want_u.length() < 0.15:
		want_u = chest.global_basis.y
	var tgt := Basis.looking_at(want_f, want_u)
	# Der freie Schwanz hilft beim Drehen
	var tail_help := lerpf(1.35, 1.0, narrow)
	var zaeh := bau.wendig / (1.0 + 0.7 * beladen())
	var ruhig := 1.0
	if gang.an and not gang.dringend():
		ruhig = lerpf(1.0, float(gang.w.traege), gang.frei())
		zaeh *= lerpf(1.0, ruhig, 0.6)
	_turn(chest, tgt, 46.0 * zaeh, 11.5 * sqrt(zaeh), 34.0 * tail_help * zaeh, dt)
	# Das Becken folgt der Wirbelsaeule
	var spine := (chest.global_transform * Vector3(0, 0, 0.2 * bau.rumpf) - pelvis.global_position)
	var pf := (spine.normalized() * 0.6 - chest.global_basis.z).normalized()
	var pu := chest.global_basis.y
	pu -= pf * pu.dot(pf)
	_turn(pelvis, Basis.looking_at(pf, pu.normalized()), 30.0 * bau.wendig * ruhig * ruhig, 9.0 * sqrt(bau.wendig) * ruhig, 30.0 * bau.wendig, dt)


## Weiche Grenzen der Taille: Gegenmoment je Achse (Beugen, Seite, Verdrehen), gleich gross und entgegengesetzt auf Brust
## und Becken, damit der Drehimpuls erhalten bleibt. Unabhaengig von der Spannung, es ist das Gerippe des Marders.
func _waist() -> void:
	if v1:
		return
	var cb := chest.global_basis.orthonormalized()
	var a := waist_angles((cb.inverse() * pelvis.global_basis.orthonormalized()).get_rotation_quaternion())
	var w := cb.inverse() * (pelvis.angular_velocity - chest.angular_velocity)
	var lim := [WAIST_BEND, WAIST_SIDE, WAIST_TWIST]
	var tau := Vector3.ZERO
	for k in 3:
		var l: Vector2 = lim[k]
		var soft := deg_to_rad(l.x)
		var hard := deg_to_rad(l.y)
		var e := (absf(a[k]) - soft) / (hard - soft)
		if e <= 0.0:
			continue
		var mag := WAIST_K * e * e + WAIST_C * minf(e, 1.0) * absf(w[k]) * (1.0 if w[k] * a[k] > 0.0 else 0.35)
		tau[k] = -signf(a[k]) * mag
	if tau != Vector3.ZERO:
		tau = tau.limit_length(700.0) * bau.traegheit
		var tw := cb * tau
		pelvis.apply_torque(tw)
		chest.apply_torque(-tw)


## Taille aus der Drehung Brust -> Becken (in Brustkoordinaten): x Beugen, y Seite, z Verdrehen, im Bogenmass.
## Verdrehen ist die Drehung um die Wirbelsaeule (Z), Beugen und Seite der Rest (Schwenk).
static func waist_angles(q: Quaternion) -> Vector3:
	if q.w < 0.0:
		q = -q
	var tw := 2.0 * atan2(q.z, q.w)
	var sw := q * Quaternion(Vector3.BACK, -tw)
	if sw.w < 0.0:
		sw = -sw
	var sa := 2.0 * acos(clampf(sw.w, -1.0, 1.0))
	var ax := Vector3(sw.x, sw.y, 0.0)
	var v := ax.normalized() * sa if ax.length() > 1e-5 else Vector3.ZERO
	return Vector3(v.x, v.y, tw)


func _turn(b: RigidBody3D, tgt: Basis, kp: float, kd: float, cap: float, dt: float) -> void:
	var q := (tgt.orthonormalized() * b.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	var ang := 2.0 * acos(clampf(q.w, -1.0, 1.0))
	var ax := Vector3(q.x, q.y, q.z)
	ax = ax.normalized() if ax.length() > 0.0001 else Vector3.ZERO
	var t := tension * tension
	var a := (ax * ang * kp * t - b.angular_velocity * kd * maxf(t, 0.05)).limit_length(cap)
	b.angular_velocity += a * dt


# --- Greifen, Tragen, Werfen ---------------------------------------------------------------------

func grab(it: RigidBody3D, size: float) -> void:
	if held:
		drop()
	held = it
	held_size = size
	for l in limbs:
		l.griff_n = Vector3.ZERO
		l.griff_d = Vector3.ZERO
	it.add_collision_exception_with(chest)
	it.add_collision_exception_with(pelvis)
	it.sleeping = false
	grabbed.emit(it)


func drop() -> void:
	if held == null:
		return
	var it := held
	held = null
	for l in limbs:
		if l.state == WORK:
			l.state = FREE
			l.cool = 0.1
	if is_instance_valid(it):
		# erst wieder kollidieren, wenn Abstand da ist
		var tw := create_tween()
		tw.tween_interval(0.45)
		tw.tween_callback(func() -> void:
			if is_instance_valid(it) and it != held:
				it.remove_collision_exception_with(chest)
				it.remove_collision_exception_with(pelvis))
		released.emit(it)


func throw_held(dir: Vector3) -> void:
	if held == null:
		return
	var it := held
	var v := minf(11.0, sqrt(2.0 * 260.0 * bau.kraft / it.mass))
	drop()
	it.apply_central_impulse(dir * v * it.mass)
	_impulse(-dir * v * it.mass) # Rueckstoss: der Impuls bleibt erhalten


func _impulse(p: Vector3) -> void:
	chest.apply_central_impulse(p * bau.kg_brust / bau.kg)
	pelvis.apply_central_impulse(p * bau.kg_becken / bau.kg)
	_vel_last += p / bau.kg


func hands_needed() -> int:
	if held == null:
		return 0
	return 1 if held.mass < 4.0 and held_size < 0.32 else 2


## Wohin das Gehaltene gehoert: vor die Schultern, so weit die Arme reichen, und unter das Kinn.
func _halt_ort(two: bool) -> Vector3:
	var g := bau.g_arm
	var z := bau.schulter.z
	if two and not bau.marder: # grosser Kopf, kurze Arme: Oberkante unter das Kinn
		var y := minf(bau.schulter.y - 0.17 * g - held_size * 0.25, bau.hals.y - bau.kopf_r * 0.9 - held_size * 0.5)
		return Vector3(0, y, z - 0.2 * g - held_size * 0.5)
	if two:
		return Vector3(0, bau.schulter.y - 0.17 * g - held_size * 0.25, z - 0.32 * g - held_size * 0.5)
	return Vector3(-bau.schulter.x - 0.015 * g, bau.schulter.y - 0.17 * g, z - 0.35 * g)


func _carry(dt: float) -> void:
	if held and not is_instance_valid(held):
		held = null
	if held == null:
		for l in limbs:
			if l.state == WORK and not cutting and not dose and grip == null:
				l.state = FREE
		return
	var two := hands_needed() == 2
	var b := chest.global_transform
	var hold := b * _halt_ort(two)
	var err := hold - held.global_position
	if err.length() > 2.2 and tension < 0.4 or err.length() > 4.0:
		drop()
		return
	var vr := _vel_at(chest, hold) - held.linear_velocity
	var f := (err * 60.0 + vr * 13.0) * held.mass
	f = f.limit_length(620.0 * bau.kraft * maxf(tension, 0.15))
	held.apply_central_force(f)
	_push_all(-f / bau.kg)
	held.angular_velocity = held.angular_velocity.lerp(chest.angular_velocity, 0.12)
	for l in limbs:
		if not l.front or (l.side > 0.0 and not two):
			continue
		if l.side > 0.0 and (cutting or dose):
			continue
		l.state = WORK
		var s := l.shoulder()
		if v1:
			var am := held.global_position
			var seite := am + (b.basis.x * l.side * held_size * 0.62 if two else -b.basis.y * held_size * 0.3)
			var t := _cast(seite + (seite - am) * 1.5, am, LAYER_ITEM)
			var da: Vector3 = t.position if not t.is_empty() and t.collider == held else seite
			l.foot = l.foot.lerp(da, 0.4)
			l.foot = s + (l.foot - s).limit_length(l.reach)
			l.normal = (da - am).normalized() if da.distance_to(am) > 0.01 else b.basis.y
			l.griff_um = Vector3.ZERO
			l.foot_v = vel
			continue
		# Noch keine Kante, weil das Teil beim Zugriff zu weit weg war: bald wieder suchen, sonst liegt die Pfote lange flach
		if tick % (6 if l.griff_d == Vector3.ZERO else 24) == l.id or l.griff_n == Vector3.ZERO:
			_griff_suchen(l, two)
		var hx := held.global_transform
		var p := hx * l.griff_ort
		# Die Pfote faehrt mit dem Teil mit, sonst haengt sie bei Fahrt dahinter und das Teil schwebt vor ihr her
		l.foot = (l.foot + held.linear_velocity * dt).lerp(p, 0.4)
		l.foot = s + (l.foot - s).limit_length(l.reach)
		l.normal = (hx.basis * l.griff_n).normalized()
		l.griff_um = (hx.basis * l.griff_d).normalized() if l.griff_d != Vector3.ZERO else Vector3.ZERO
		l.foot_v = vel


## Wo fasst die Pfote zu? Von der Seite ans Teil tasten, dann zur naechsten Kante, die der Arm erreicht:
## der Ballen liegt auf der Flaeche, die Zehen greifen herum.
func _griff_suchen(l: Limb, two: bool) -> void:
	var b := chest.global_basis
	var mitte := held.global_position
	var aussen := b.x * l.side if two else -b.y
	var weit := maxf(held_size, 0.1)
	var h := _cast(mitte + aussen * weit * 2.0, mitte, LAYER_ITEM)
	if h.is_empty() or h.collider != held:
		h = {"position": mitte + aussen * weit * (0.62 if two else 0.3), "normal": aussen}
	var p: Vector3 = h.position
	var n: Vector3 = h.normal
	var s := l.shoulder()
	var ort := p
	var um := Vector3.ZERO
	var best := INF
	var hand := 0.06 * l.g
	for d: Vector3 in [-b.z, -b.y, b.y, b.z]:
		var q := (d - n * d.dot(n))
		if q.length() < 0.4:
			continue
		q = q.normalized()
		var kante := 0.0
		for k in range(1, 9):
			var x := p + q * weit * 0.16 * k
			var t := _cast(x + n * 0.08, x - n * 0.05, LAYER_ITEM)
			if t.is_empty() or t.collider != held or (t.normal as Vector3).dot(n) < 0.8:
				kante = weit * 0.16 * (k - 0.5)
				break
		if kante <= 0.0:
			continue
		var x := p + q * maxf(0.0, kante - hand)
		var fern := s.distance_to(x)
		var wert := absf(fern - l.reach * 0.75) + (0.0 if fern < l.reach * 0.97 else 5.0)
		if l.griff_d != Vector3.ZERO and (held.global_basis * l.griff_d).dot(q) > 0.9:
			wert -= 0.08 # nicht dauernd umgreifen
		if wert < best:
			best = wert
			ort = x
			um = q
	if best > 4.0: # keine Kante erreichbar: flach anlegen
		ort = p
		um = Vector3.ZERO
	var inv := held.global_transform.affine_inverse()
	l.griff_ort = inv * ort
	l.griff_n = (inv.basis * n).normalized()
	l.griff_d = (inv.basis * um).normalized() if um != Vector3.ZERO else Vector3.ZERO


# --- Zerren und Abreissen ------------------------------------------------------------------------------

func take_hold(n: Node3D, at: Vector3) -> void:
	drop()
	grip = n
	grip_at = n.global_transform.affine_inverse() * at
	pull = 0.0


func let_go() -> void:
	grip = null
	pull = 0.0
	for l in limbs:
		if l.front and l.state == WORK:
			l.state = FREE


## Beide Haende am Teil. Die Arme sind eine Feder: was Beine und Duese gegen sie aufbringen, zieht an der Befestigung.
func _tug() -> void:
	if grip == null:
		return
	if not is_instance_valid(grip) or tension < 0.3:
		let_go()
		return
	var at := grip.global_transform * grip_at
	var err := at - chest.global_transform * Vector3(0, bau.schulter.y - 0.09 * bau.g_arm, bau.schulter.z - 0.5 * bau.g_arm)
	if err.length() > 2.2:
		let_go()
		return
	var f := ((err * 2600.0 - vel * 420.0) * minf(1.0, bau.kg / 60.0)).limit_length(1100.0 * bau.kraft)
	_push_all(f / bau.kg)
	var along := maxf(0.0, f.dot((at - chest.global_position).normalized())) if has_wish() else 0.0
	pull = lerpf(pull, along, 0.12)
	for l in limbs:
		if l.front:
			l.state = WORK
			var s := l.shoulder()
			l.foot = l.foot.lerp(s + (at + chest.global_basis.x * l.side * 0.09 * l.g - s).limit_length(l.reach), 0.4)
			l.normal = chest.global_basis.y
			l.foot_v = vel


# --- Plasmaschneider --------------------------------------------------------------------------------

func _beam() -> void:
	var l := limbs[1]
	if not (cutting or dose) or tension < 0.4:
		if l.state == WORK and held == null and grip == null:
			l.state = FREE
		beam_hit = false
		beam_on = false
		return
	l.state = WORK
	var s := l.shoulder()
	var d := (aim_point - s).normalized()
	var arm := reach_to(s, d)
	var spitze := 0.08 * l.g
	var form := beam_ziel != Vector3.INF
	l.foot = l.foot.lerp(s + d * (arm - spitze), 0.8 if form else 0.4)
	l.normal = chest.global_basis.y
	l.foot_v = vel
	beam_from = l.foot + d * spitze
	if not cutting:
		beam_hit = false
		beam_on = false
		return
	# er zuendet erst, wenn die Pfote auf der Linie zum Ziel liegt: sonst brennt er beim Heben eine Spur neben das Fadenkreuz
	var liegt := beam_on or l.foot.distance_to(s + d * (arm - spitze)) < 0.03
	beam_on = liegt and l.foot.distance_to(s) > (arm - spitze) * 0.7 and l.foot.distance_to(s) < arm + 0.05
	beam_to = beam_from + d * beam_depth
	if form: # brennt, solange die Form faehrt, auch wenn die Pfote dem schnellen Hieb kaum nachkommt
		beam_on = true
		beam_to = beam_ziel
	var h := Strahlform.strahl(_space, beam_from, beam_to, _ray.exclude)
	beam_hit = not h.is_empty()
	beam_at = h.position if beam_hit else beam_to
	if beam_hit:
		beam_n = h.normal
		beam_body = h.collider
	_push_all(-d * 0.12)


## So weit streckt der Marder den Arm mit dem Schneider. In engen Schaechten zieht er ihn ein, sonst laege die Spitze
## hinter der Wand, die er schneiden will.
func reach_to(s: Vector3, d: Vector3) -> float:
	var g := bau.g_arm
	var h := Strahlform.strahl(_space, s, s + d * 0.85 * g, _ray.exclude)
	return 0.64 * g if h.is_empty() else clampf(s.distance_to(h.position) - 0.16 * g, 0.12 * g, 0.64 * g)


# --- Schwanz ------------------------------------------------------------------------------------------

func _tail(dt: float) -> void:
	tail_draw = tail.duplicate()
	var pb := pelvis.global_basis
	var base := pelvis.global_transform * bau.schwanz_an
	var w := pb.inverse() * chest.angular_velocity
	var lean := chest.global_basis.y.cross(view.y).dot(chest.global_basis.z) # Rollfehler: Schwanz haelt dagegen
	var yaw := clampf(-w.y * 0.085 + lean * 0.1 + sin(time * 1.6) * 0.035, -0.34, 0.34)
	var pitch := clampf(-w.x * 0.07 + 0.06, -0.3, 0.3)
	var dir := Basis(pb.x, 0.28 * (1.0 - narrow)) * pb.z
	tail[0] = base
	tail_prev[0] = base
	var tgt := base
	var bv := pelvis.linear_velocity * dt
	for i in range(1, tail.size()):
		var wave := sin(time * 2.6 - i * 0.7) * 0.045
		dir = dir.rotated(pb.y, yaw + wave).rotated(pb.x, -pitch * 0.5)
		tgt += dir * tail_seg
		var p := tail[i]
		var v := p - tail_prev[i]
		tail_prev[i] = p
		p += bv + (v - bv) * 0.93 + field * dt * dt * 0.6
		p += (tgt - p) * (0.2 * (1.0 - 0.55 * i / tail.size())) * maxf(tension, 0.06)
		p = tail[i - 1] + (p - tail[i - 1]).normalized() * tail_seg
		if i % 2 == tick % 2:
			var h := _cast(tail[i - 1], p + (p - tail[i - 1]) * 0.4)
			if not h.is_empty():
				p = h.position + h.normal * 0.05
		tail[i] = p

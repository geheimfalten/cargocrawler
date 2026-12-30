class_name Spinne
extends RigidBody3D
## Huellenkrabbler, Modell models/ut_spinne.gd
## Laufen: acht Beine mit eigenem Halt, zwei Vierergruppen im Wechsel
## Halt ab drei Beinen, sonst freier Flug
## Krallen: Risse im Stahl, mehrfach an derselben Stelle ein Loch
## Reiten: E auf- und absteigen, W A S D, Umschalt, Leertaste Sprung, R Spinne schlaff

const Bau := preload("res://models/ut_spinne.gd")
const KG := 180.0
const HOCH := 0.80                 ## m, Koerpermitte ueber der Flaeche
const WEIT := 1.206                ## m, Fuss bis Huefte in Ruhe
const TEMPO := 2.0                 ## m/s
const RENNEN := 3.8
const SCHRITT := 0.34              ## m bis zum Nachsetzen
const HUB := 0.17
const LANG := 2.05                 ## m, groesste Reichweite ab Huefte
const AUFSITZEN := 2.6             ## m
const SATTEL := Vector3(0, 1.08, -0.20) ## Brust der Figur, Koerpermasse
const RISSE := 160
const LOCH_AB := 7                 ## Tritte auf dieselbe Stelle
const GRUPPE := [0, 1, 0, 1, 1, 0, 1, 0]

class Bein:
	var teile: Array[Node3D] = []  ## Huefte, Schenkel, Schiene, Kralle
	var huefte := Vector3.ZERO     ## Koerpermasse
	var winkel := 0.0              ## Grundrichtung, Bogenmass
	var heim := Vector3.ZERO       ## Ruhepunkt, Koerpermasse
	var fuss := Vector3.ZERO       ## Welt
	var n := Vector3.UP
	var tempo := Vector3.ZERO      ## Fuss im schlaffen Zustand, Welt
	var fest := false
	var schwingt := false
	var t := 0.0
	var von := Vector3.ZERO
	var nach := Vector3.ZERO
	var nach_n := Vector3.UP
	var an: Object
	var heil := true

var level: Level
var haupt: Node
var reiter: Player
var beine: Array[Bein] = []
var solids: Array[Cutter.Solid] = []
var wunsch := Vector3.ZERO         ## Welt, 0..1. Probe setzt ihn direkt
var schnell := false
var probe := false
var schlaff := false               ## Beine ohne Kraft, Koerper treibt frei
var oben := Vector3.UP
var halt := 0
var _tick := 0
var _frei := 0.0                   ## Sprung: solange kein Halt
var _q := PhysicsRayQueryParameters3D.new()
var _risse: MultiMeshInstance3D
var _riss_nr := 0
var _tritte := {}
var _spuren := 0
var loecher := 0
var _blick_oben := Vector3.UP


static func setzen(lv: Level, at: Vector3, auf := Vector3.UP) -> Spinne:
	var s := Spinne.new()
	s.level = lv
	s.oben = auf
	s.transform = Transform3D(MeshKit.basis_y(auf), at)
	lv.add_child(s)
	return s


func _ready() -> void:
	set_meta("buendel", true)
	mass = KG
	gravity_scale = 0.0
	can_sleep = false
	linear_damp_mode = DAMP_MODE_REPLACE
	angular_damp_mode = DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp = 0.0
	collision_layer = Player.LAYER_WORLD
	collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM
	process_physics_priority = 60
	var c := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.84, 0.72, 1.62)
	c.position = Vector3(0, 0.36, 0)
	c.shape = b
	add_child(c)
	_teil("ut_spinne_koerper", true)
	for i in 8:
		var q := Bein.new()
		var a := Bau.hueftaufnahme(i)
		q.huefte = a.origin
		q.winkel = atan2(-a.basis.x.z, a.basis.x.x)
		q.heim = a.origin + a.basis.x * WEIT + Vector3.DOWN * HOCH
		for id: String in ["huefte", "schenkel", "schiene", "kralle"]:
			q.teile.push_back(_teil("ut_spinne_" + id, false))
		q.fuss = global_transform * (q.heim + Vector3.UP * 0.25)
		beine.push_back(q)
	_q.collision_mask = Player.LAYER_WORLD
	_q.exclude = [get_rid()]
	_risse = MultiMeshInstance3D.new()
	_risse.top_level = true
	_risse.multimesh = MultiMesh.new()
	_risse.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_risse.multimesh.use_custom_data = true
	var g := QuadMesh.new()
	g.size = Vector2(0.34, 0.34)
	_risse.multimesh.mesh = g
	_risse.multimesh.instance_count = RISSE
	_risse.multimesh.visible_instance_count = 0
	var m := ShaderMaterial.new()
	m.shader = preload("res://kit/riss.gdshader")
	_risse.material_override = m
	_risse.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	_risse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_risse)
	_risse.global_transform = Transform3D.IDENTITY


func _teil(id: String, fest_: bool) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://assets/meshes/%s.res" % id)
	mi.material_override = Look.stoff(id, 0.9)
	n.add_child(mi)
	n.set_meta("was", id)
	n.set_meta("draussen", true)
	add_child(n)
	if not fest_:
		n.top_level = true
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	if level.cutter and not fest_:
		solids.push_back(level.cutter._register(n, mi))
	return n


func _haupt() -> Node:
	if is_instance_valid(haupt):
		return haupt
	var n: Node = level.get_parent()
	while n:
		if n.get("cam") and n.get("hud"):
			haupt = n
			return n
		n = n.get_parent()
	return null


# --- Takt --------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_tick += 1
	_frei = maxf(0.0, _frei - dt)
	if reiter and not is_instance_valid(reiter):
		reiter = null
	_lenken()
	_beine(dt)
	_koerper(dt)
	_stellen()
	if reiter:
		_reiter(dt)
	# Kaesten fuer den Schneider nur bei Bedarf
	if level.cutter and (_tick % 10 == 0 or level.player and level.player.beam_on):
		for s in solids:
			if is_instance_valid(s.mi):
				s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


func _lenken() -> void:
	if probe:
		return
	wunsch = Vector3.ZERO
	schlaff = false
	if reiter == null:
		return
	var h := _haupt()
	if h == null:
		return
	var r: Vector3 = h.reach
	schnell = Input.is_action_pressed("sprint")
	schlaff = Input.is_action_pressed("schlaff")
	var b: Basis = h.cam.rot
	var vor := (-b.z).slide(oben)
	if vor.length() < 0.25: # Blick fast senkrecht: Kopfrichtung zaehlt
		vor = b.y.slide(oben) * signf(-b.z.dot(oben)) * -1.0
	vor = vor.normalized()
	var rechts := vor.cross(oben)
	wunsch = (vor * -r.z + rechts * r.x).limit_length()
	if halt < 3: # im Flug schwache Duesen in Blickrichtung
		wunsch = (b * r).limit_length()
	if r.y > 0.5 and halt >= 3 and _frei <= 0.0:
		_frei = 0.55
		for q in beine:
			q.fest = false
			q.schwingt = false
		linear_velocity += oben * 4.2 * KG / mass


# --- Beine -------------------------------------------------------------------

func _strahl(a: Vector3, b: Vector3) -> Dictionary:
	_q.from = a
	_q.to = b
	return get_world_3d().direct_space_state.intersect_ray(_q)


## Halt fuer ein Bein: unter dem Ruhepunkt, davor an der Wand, um die Kante herum
func _platz(q: Bein, ziel: Vector3) -> Dictionary:
	var x := global_transform
	var h := x * q.huefte
	var u := x.basis.y
	var aussen := (ziel - h).slide(u).normalized()
	for s: Array in [[h + u * 0.25, ziel + u * 0.15 + aussen * 0.35], [ziel + u * 0.75, ziel - u * 0.85], [ziel - u * 0.35 + aussen * 0.1, x.origin - u * 0.85], [h, h - u * 1.6 + aussen * 0.5]]:
		var t := _strahl(s[0], s[1])
		if t.is_empty() or (t.normal as Vector3).length_squared() < 0.5:
			continue
		if (t.position as Vector3).distance_to(h) < LANG and (t.position as Vector3).distance_to(h) > 0.45:
			return t
	return {}


## Beine baumeln: Fuesse mit eigener Traegheit, von Huefte und Reichweite gehalten
func _baumeln(dt: float) -> void:
	var x := global_transform
	halt = 0
	for q in beine:
		if not q.heil:
			continue
		if q.fest or q.schwingt:
			q.tempo = linear_velocity * 0.6
		q.fest = false
		q.schwingt = false
		var h := x * q.huefte
		var vh := linear_velocity + angular_velocity.cross(h - x.origin)
		var locker := x * (q.heim * Vector3(0.72, 1.15, 0.9)) # Ruhelage ohne Kraft: leicht eingerollt
		q.tempo += ((locker - q.fuss) * 5.0 + (vh - q.tempo) * 1.1) * dt
		var neu := q.fuss + q.tempo * dt
		var t := _strahl(q.fuss, neu + q.tempo.normalized() * 0.03)
		if not t.is_empty():
			q.tempo = q.tempo.slide(t.normal) * 0.8
			neu = t.position + t.normal * 0.03
		var d := neu - h
		var lang := d.length()
		var soll := clampf(lang, 0.55, 1.65)
		if lang > 0.01 and lang != soll:
			d /= lang
			neu = h + d * soll
			q.tempo -= d * (q.tempo - vh).dot(d)
		q.fuss = neu
		q.n = q.n.lerp(x.basis.y, minf(1.0, dt * 3.0)).normalized()


func _beine(dt: float) -> void:
	if schlaff:
		_baumeln(dt)
		return
	var x := global_transform
	var luft := [0, 0]
	for i in 8:
		if beine[i].schwingt:
			luft[GRUPPE[i]] += 1
	halt = 0
	var tempo := linear_velocity
	var dauer := clampf(0.26 - tempo.length() * 0.028, 0.13, 0.26)
	for i in 8:
		var q := beine[i]
		if not q.heil:
			continue
		var h := x * q.huefte
		var ruhe := x * q.heim
		if q.schwingt:
			q.t += dt / dauer
			var s := smoothstep(0.0, 1.0, minf(q.t, 1.0))
			q.fuss = q.von.lerp(q.nach, s) + (q.nach_n + x.basis.y).normalized() * sin(PI * s) * HUB
			if q.t >= 1.0:
				q.schwingt = false
				q.fest = true
				q.fuss = q.nach
				q.n = q.nach_n
				_tritt(q)
		elif q.fest:
			if q.fuss.distance_to(h) > LANG + 0.1:
				q.fest = false
		if q.fest:
			halt += 1
		if q.schwingt or _frei > 0.0:
			if not q.schwingt:
				q.fuss = q.fuss.lerp(x * (q.heim * Vector3(0.9, 0.7, 0.95)), minf(1.0, dt * 9.0))
			continue
		var ziel := ruhe + tempo * dauer * 0.9
		var weg := q.fuss.distance_to(ziel)
		var andere: int = luft[1 - GRUPPE[i]]
		if q.fest and (weg < SCHRITT or andere > 0) and weg < SCHRITT * 2.6:
			continue
		if q.fest and tempo.length() < 0.05 and weg < SCHRITT * 1.5:
			continue
		var t := _platz(q, ziel)
		if t.is_empty():
			if not q.fest:
				q.fuss = q.fuss.lerp(ruhe, minf(1.0, dt * 6.0))
			continue
		q.fest = false
		q.schwingt = true
		q.t = 0.0
		q.von = q.fuss
		q.nach = t.position
		q.nach_n = t.normal
		q.an = t.collider
		luft[GRUPPE[i]] += 1
	# laufende Schwuenge tragen im Trab mit
	if halt < 3 and _frei <= 0.0:
		var s := beine.filter(func(q: Bein) -> bool: return q.schwingt).size()
		if halt + s >= 5:
			halt = 3


## Kralle im Stahl: Riss, Funken, nach mehreren Tritten ein Loch
func _tritt(q: Bein) -> void:
	_spuren += 1
	if not is_instance_valid(q.an) or not q.an is StaticBody3D:
		return
	var k := Vector3i((q.fuss / 0.22).round())
	var z: int = _tritte.get(k, 0) + 1
	_tritte[k] = z
	var mm := _risse.multimesh
	var b := Basis.looking_at(-q.n, Vector3.UP if absf(q.n.y) < 0.95 else Vector3.RIGHT)
	b = b * Basis(Vector3.BACK, randf() * TAU) * Basis.from_scale(Vector3.ONE * (0.75 + 0.12 * minf(z, 5)))
	mm.set_instance_transform(_riss_nr, Transform3D(b, q.fuss + q.n * 0.006))
	mm.set_instance_custom_data(_riss_nr, Color(randf(), minf(z / 6.0, 1.0), 0, 0))
	_riss_nr = (_riss_nr + 1) % RISSE
	mm.visible_instance_count = mini(RISSE, _spuren)
	if _spuren % 3 == 0:
		Fx.sparks(q.fuss, q.n)
	if z >= LOCH_AB:
		_tritte[k] = 0
		_loch(q.fuss, q.n)


func _loch(at: Vector3, n: Vector3) -> void:
	var h := _haupt()
	if h == null or h.get("tool") == null:
		return
	var s: Node = h.tool.spreng
	if not is_instance_valid(s):
		return
	loecher += 1
	var ring := PackedVector2Array()
	for i in 10:
		ring.push_back(Vector2.from_angle(TAU * i / 10.0) * (0.10 + 0.03 * float(i % 2)))
	var keine: Array[PackedVector2Array] = []
	var xf := Transform3D(s.call("_quer", n), at)
	(s.get("_auftrag") as Array).push_back(func() -> void:
		if is_instance_valid(s):
			s.call("_ausstanzen", xf, ring, keine, 0.35, -n * 0.8, 0.3))


# --- Koerper -----------------------------------------------------------------

func _koerper(dt: float) -> void:
	var x := global_transform
	if schlaff: # nur Physik: Schwung und Stoesse
		return
	if halt < 3:
		# Flug: naechste Flaeche suchen, Bauch dorthin
		if _tick % 4 == 0:
			var bd := 3.2
			var bn := Vector3.ZERO
			for d: Vector3 in [-x.basis.y, x.basis.y, x.basis.x, -x.basis.x, x.basis.z, -x.basis.z, linear_velocity.normalized()]:
				if d == Vector3.ZERO:
					continue
				var t := _strahl(x.origin, x.origin + d * bd)
				if not t.is_empty():
					bd = (t.position as Vector3).distance_to(x.origin)
					bn = t.normal
			if bn != Vector3.ZERO and _frei <= 0.0:
				oben = bn
				if bd < 1.9 and linear_velocity.dot(bn) > -0.6:
					linear_velocity -= bn * 0.12 # Krallen ziehen heran
		linear_velocity += wunsch * 1.4 * KG / mass * dt
		_drehen(-x.basis.z, dt, 3.0)
		return
	# Mittel der Fussflaechen und Tastwerte voraus: so geht es Waende hinauf
	var n := Vector3.ZERO
	var mitte := Vector3.ZERO
	var z := 0
	for q in beine:
		if q.fest or q.schwingt:
			n += q.n if q.fest else q.nach_n
			mitte += q.fuss if q.fest else q.nach
			z += 1
	if z > 0:
		mitte /= z
	var vor := wunsch if wunsch.length() > 0.1 else -x.basis.z
	vor = vor.slide(oben).normalized()
	if wunsch.length() > 0.1:
		var t := _strahl(x.origin, x.origin + vor * 1.9)
		if not t.is_empty():
			n += t.normal * 9.0 * (1.0 - (t.position as Vector3).distance_to(x.origin) / 2.1)
		elif _strahl(x.origin + vor * 1.25, x.origin + vor * 1.25 - oben * 1.9).is_empty(): # Kante: hinueber
			n += vor * 5.0
	if n.length() > 0.1:
		oben = oben.slerp(n.normalized(), minf(1.0, dt * 4.5)).normalized() if oben.dot(n.normalized()) > -0.95 else (oben + x.basis.z * 0.2).normalized()
	var tempo := (RENNEN if schnell else TEMPO) * wunsch.length()
	var v := vor * tempo
	# Hoehe ueber der Standflaeche
	var hoehe := (x.origin - mitte).dot(oben)
	v += oben * clampf((HOCH - hoehe) * 6.0, -2.0, 2.0)
	# nicht ueber die Fuesse hinausrutschen
	if wunsch.length() < 0.1 and z > 5:
		v += ((mitte - x.origin).slide(oben)) * 1.5
	linear_velocity += ((v - linear_velocity) * minf(1.0, dt * 9.0)).limit_length(28.0 * KG / mass * dt)
	_drehen(vor, dt, 7.0)


func _drehen(vor: Vector3, dt: float, wie: float) -> void:
	var f := vor.slide(oben)
	if f.length() < 0.05:
		f = global_basis.y.slide(oben)
	if f.length() < 0.05:
		return
	var soll := Basis.looking_at(f.normalized(), oben)
	var d := (soll * global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if d.w < 0.0:
		d = -d
	var w := Vector3(d.x, d.y, d.z) * 2.0 * wie
	angular_velocity = angular_velocity.lerp(w.limit_length(4.0), minf(1.0, dt * 12.0))


## Gelenke: Huefte zum Fuss, Zweigelenk bis zur Krallenwurzel, Kralle auf die Flaeche
func _stellen() -> void:
	var x := global_transform
	for q in beine:
		if not q.heil:
			continue
		for k in 4:
			if not is_instance_valid(q.teile[k]) or q.teile[k].is_queued_for_deletion():
				_abgetrennt(q, k)
				break
		if not q.heil:
			continue
		var p := x.affine_inverse() * q.fuss - q.huefte
		var a := q.winkel + clampf(wrapf(atan2(-p.z, p.x) - q.winkel, -PI, PI), -0.75, 0.75)
		var hb := Transform3D(Basis(Vector3.UP, a), q.huefte)
		var l := hb.affine_inverse() * (x.affine_inverse() * q.fuss)
		var t0 := Vector2(Bau.HUEFTARM, -Bau.HUEFT_ABSENKUNG)
		# Kralle steht senkrecht auf der Flaeche, so weit das Bein es zulaesst
		var nl := (hb.basis.inverse() * (x.basis.inverse() * q.n))
		var phi := -PI * 0.5
		var n2 := Vector2(nl.x, nl.y)
		if n2.length() > 0.3:
			phi = clampf(wrapf((-n2).angle(), -PI, PI), -2.4, 0.5)
		var ende := Vector2(l.x, l.y)
		var w := ende - Vector2.from_angle(phi) * Bau.KRALLE_L
		var d := w - t0
		var L1 := Bau.SCHENKEL_L
		var L2 := Bau.SCHIENE_L
		var r := clampf(d.length(), 0.35, L1 + L2 - 0.01)
		var a1 := d.angle() + acos(clampf((L1 * L1 + r * r - L2 * L2) / (2.0 * L1 * r), -1.0, 1.0))
		var knie := t0 + Vector2.from_angle(a1) * L1
		var a2 := (t0 + d.normalized() * r - knie).angle()
		var h0 := x * hb
		q.teile[0].global_transform = h0
		var t1 := h0 * Transform3D(Basis(Vector3.BACK, a1), Vector3(t0.x, t0.y, 0))
		q.teile[1].global_transform = t1
		var t2 := h0 * Transform3D(Basis(Vector3.BACK, a2), Vector3(knie.x, knie.y, 0))
		q.teile[2].global_transform = t2
		var wu := knie + Vector2.from_angle(a2) * L2
		q.teile[3].global_transform = h0 * Transform3D(Basis(Vector3.BACK, (ende - wu).angle() if ende.distance_to(wu) > 0.05 else phi), Vector3(wu.x, wu.y, 0))


## Glied durchtrennt: alles dahinter faellt ab, das Bein ist verloren
func _abgetrennt(q: Bein, ab: int) -> void:
	q.heil = false
	q.fest = false
	q.schwingt = false
	for k in 4:
		var n := q.teile[k]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			continue
		if k < ab: # Stumpf bleibt am Koerper
			var g := n.global_transform
			n.top_level = false
			n.global_transform = g
			continue
		for s in level.cutter.fixed.duplicate():
			if s.node == n and s.task < 0:
				level.cutter.loosen(s, linear_velocity)
	if reiter and beine.filter(func(b: Bein) -> bool: return b.heil).size() < 3:
		absteigen()


# --- Reiten ------------------------------------------------------------------

func sattel() -> Vector3:
	return global_transform * SATTEL


func _unhandled_input(e: InputEvent) -> void:
	var k := e as InputEventKey
	if k == null or not k.pressed or k.echo or k.physical_keycode != KEY_E or Maus.modus != Input.MOUSE_MODE_CAPTURED:
		return
	if reiter:
		absteigen()
		get_viewport().set_input_as_handled()
	elif level.player and level.player.chest.global_position.distance_to(sattel()) < AUFSITZEN and level.player.held == null:
		aufsitzen(level.player)
		get_viewport().set_input_as_handled()


func aufsitzen(f: Player) -> void:
	var h := _haupt()
	if h == null or reiter:
		return
	reiter = f
	f.let_go()
	for b: RigidBody3D in [f.chest, f.pelvis]:
		add_collision_exception_with(b)
	h.reitet = self
	f.reittier = self
	# Schwung beider bleibt erhalten, ab jetzt gemeinsame Masse
	var last := _last(f)
	linear_velocity = (linear_velocity * KG + f.vel * last) / (KG + last)
	mass = KG + last
	_blick_oben = oben
	h.hud.say("Du sitzt auf der Spinne. W A S D: krabbeln, Umschalt: schnell, Leertaste: abspringen, R: schlaff, E: absteigen", 7.0)


func absteigen() -> void:
	var f := reiter
	reiter = null
	var h := _haupt()
	if h:
		h.reitet = null
	var last := mass - KG
	mass = KG
	if not is_instance_valid(f):
		return
	f.reittier = null
	# Abstoss 1.6 m/s, Gegenstoss an die Spinne
	var v := linear_velocity
	linear_velocity = v - oben * 1.6 * last / (KG + last)
	for b: RigidBody3D in [f.chest, f.pelvis]:
		b.linear_velocity = v + oben * 1.6 * KG / (KG + last)
	get_tree().create_timer(0.7).timeout.connect(func() -> void:
		if is_instance_valid(f) and reiter == null:
			for b: RigidBody3D in [f.chest, f.pelvis]:
				remove_collision_exception_with(b))


## Gewicht im Sattel: Figur und ihre Traglast
func _last(f: Player) -> float:
	return f.bau.kg + f.traglast.masse()


## Figur im Sattel halten, ihr Gewicht steckt in mass
func _reiter(dt: float) -> void:
	var x := global_transform
	var f := reiter
	mass = KG + _last(f)
	var paar := [[f.chest, SATTEL], [f.pelvis, SATTEL + Vector3(0, -0.04, 0.48)]]
	for q: Array in paar:
		var b := q[0] as RigidBody3D
		var ziel := x * (q[1] as Vector3)
		var v := linear_velocity + angular_velocity.cross(ziel - x.origin) + (ziel - b.global_position) * 14.0
		b.linear_velocity = v.limit_length(16.0)
		var d := (x.basis * b.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
		if d.w < 0.0:
			d = -d
		b.angular_velocity = (Vector3(d.x, d.y, d.z) * 2.0 * 10.0).limit_length(12.0) + angular_velocity * 0.5
	f._vel_last = linear_velocity # Mitfahren ist kein Aufprall
	var h := _haupt()
	if h == null:
		return
	# Blick kippt mit, wenn es die Wand hinaufgeht
	var ang := _blick_oben.angle_to(oben)
	if ang > 0.0005 and ang < 1.5:
		h.cam.rot = (Basis(_blick_oben.cross(oben).normalized(), ang) * h.cam.rot).orthonormalized()
	_blick_oben = oben
	h.cam.ref_up = oben


func _exit_tree() -> void:
	var h: Node = haupt if is_instance_valid(haupt) else null
	if h and h.get("reitet") == self:
		h.reitet = null

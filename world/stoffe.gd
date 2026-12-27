extends Node
## Erde und Wasser. Laeuft in jedem Level (haengt an Level.handgeraete()), braucht nur level.
## ERDE (ut_erd...): zerbroeselt beim Zerschneiden ins Nichts. Alles Abgeschnittene und Angeschnittene loest sich nach kurzer Zeit in Staub auf.
## WASSER: Tank (ut_wassertank_sichtglas) hat nur einen Pegel (Meta "pegel", Liter). Wird er zerschnitten, treten wenige Blasen aus
## (ut_wasserblase_klein 4 l, ut_wasserblase_gross 12 l), die schweben, bei Beruehrung verschmelzen, sich mit der Saugduese einsaugen lassen,
## durch Sichtrohre (ut_sichtrohr_*) wandern und an Zielen (Tank, ut_auffangbecken) aufgenommen werden.

const SUCHTAKT := 6
const ERDE_ZEIT := 0.9
const TANK_LITER := 100.0
const BECKEN_LITER := 60.0
const KLEIN_L := 4.0
const GROSS_L := 12.0
const MAX_BLASEN := 8
const SAUG_REICHWEITE := 1.3
const SAUG_TEMPO := 1.8
const SAUG_LITER := 30.0
const ROHR_TEMPO := 1.6
const ABSORB_ABSTAND := 0.7

var level: Level
var _tick := 0
var _erde: Dictionary = {}      ## Instanz-Id -> Restzeit
var _tanks_seen: Dictionary = {}
var _fahrgaeste: Array[Dictionary] = []
var _meldung := ""


func _melden(t: String) -> void:
	if t == _meldung or not is_instance_valid(level):
		return
	_meldung = t
	if level.netz != null and level.netz.has_signal("gemeldet"):
		level.netz.gemeldet.emit(t)


func _ganz(l: Loot) -> bool:
	return is_instance_valid(l) and not l.is_queued_for_deletion() and l.is_inside_tree() and l.share >= 0.98 and not l.piece


func _liter(l: Loot) -> float:
	return float(l.get_meta("wasser", 0.0))


# --------------------------------------------------------------------
# Erde
# --------------------------------------------------------------------

func _erde_pruefen(l: Loot, dt: float) -> void:
	var k := l.get_instance_id()
	if _ganz(l) and not _erde.has(k):
		return
	if not _erde.has(k):
		_erde[k] = ERDE_ZEIT * (0.6 + float(k % 7) * 0.12)
		Fx.dust(l.global_position, Vector3.UP)
	_erde[k] -= dt * SUCHTAKT
	if _erde[k] <= 0.0:
		Fx.dust(l.global_position, Vector3.UP)
		_erde.erase(k)
		l.queue_free()
	else:
		var s := clampf(_erde[k] / ERDE_ZEIT, 0.15, 1.0)
		if is_instance_valid(l.mesh_i):
			l.mesh_i.scale = Vector3.ONE * s


# --------------------------------------------------------------------
# Wasser: Tank
# --------------------------------------------------------------------

func _tank(l: Loot) -> void:
	if not l.has_meta("pegel"):
		l.set_meta("pegel", TANK_LITER * 0.5)
	var k := l.get_instance_id()
	if _ganz(l) or _tanks_seen.has(k) and bool(_tanks_seen[k]):
		return
	if is_instance_valid(l) and not _ganz(l):
		_tanks_seen[k] = true
		_auslaufen(l)


func _auslaufen(l: Loot) -> void:
	var liter := float(l.get_meta("pegel", 0.0))
	l.set_meta("pegel", 0.0)
	# Schnittstuecke desselben Tanks: das Wasser ist schon unterwegs, sie laufen nicht noch einmal aus
	for q: Loot in Loot.all:
		if is_instance_valid(q) and q != l and q.id == l.id and q.global_position.distance_to(l.global_position) < 5.0 and not _ganz(q):
			q.set_meta("pegel", 0.0)
			_tanks_seen[q.get_instance_id()] = true
	var anzahl := 0
	while liter > 0.5 and anzahl < MAX_BLASEN:
		var gross := liter >= GROSS_L
		var v := GROSS_L if gross else minf(liter, KLEIN_L)
		_blase(l.global_position + Vector3(randf_range(-0.3, 0.3), randf_range(0.0, 0.5), randf_range(-0.3, 0.3)), v, (Vector3(randf_range(-1, 1), randf_range(-0.5, 1), randf_range(-1, 1)).normalized()) * randf_range(0.3, 0.9))
		liter -= v
		anzahl += 1
	_melden("Der Tank läuft aus")


func _blase(p: Vector3, liter: float, v: Vector3) -> Loot:
	var gross := liter >= 8.0
	var b := Loot.make("ut_wasserblase_gross" if gross else "ut_wasserblase_klein", "Wasserblase", liter, 0, "Schwebendes Wasser.")
	b.is_module = true
	b.position = p
	b.set_meta("wasser", liter)
	level.add_child(b)
	b.linear_velocity = v
	b.gravity_scale = 0.0
	_skalieren(b)
	return b


func _skalieren(b: Loot) -> void:
	if is_instance_valid(b.mesh_i):
		var basis := GROSS_L if b.id.ends_with("gross") else KLEIN_L
		b.mesh_i.scale = Vector3.ONE * clampf(pow(_liter(b) / basis, 1.0 / 3.0), 0.5, 2.2)
	b.kg = _liter(b)


func _verschmelzen(blasen: Array[Loot]) -> void:
	for i: int in blasen.size():
		var a := blasen[i]
		if not is_instance_valid(a) or a.is_queued_for_deletion():
			continue
		for j: int in range(i + 1, blasen.size()):
			var c := blasen[j]
			if not is_instance_valid(c) or c.is_queued_for_deletion():
				continue
			var ra := 0.15 if a.id.ends_with("klein") else 0.38
			var rc := 0.15 if c.id.ends_with("klein") else 0.38
			ra *= a.mesh_i.scale.x if is_instance_valid(a.mesh_i) else 1.0
			rc *= c.mesh_i.scale.x if is_instance_valid(c.mesh_i) else 1.0
			if a.global_position.distance_to(c.global_position) < (ra + rc) * 0.9:
				var va := _liter(a)
				var vc := _liter(c)
				var neu := va + vc
				a.linear_velocity = (a.linear_velocity * va + c.linear_velocity * vc) / neu
				a.global_position = (a.global_position * va + c.global_position * vc) / neu
				a.set_meta("wasser", neu)
				if neu >= 8.0 and a.id.ends_with("klein"):
					var g := _blase(a.global_position, neu, a.linear_velocity)
					a.queue_free()
					c.queue_free()
					blasen[i] = g
					break
				_skalieren(a)
				c.queue_free()


# --------------------------------------------------------------------
# Ziele
# --------------------------------------------------------------------

func _ziele() -> Array[Loot]:
	var out: Array[Loot] = []
	for l: Loot in Loot.all:
		if is_instance_valid(l) and (l.id == "ut_wassertank_sichtglas" or l.id == "ut_auffangbecken") and _ganz(l):
			out.push_back(l)
	return out


func _kapazitaet(z: Loot) -> float:
	if z.id == "ut_auffangbecken":
		return BECKEN_LITER - float(z.get_meta("pegel", 0.0))
	return TANK_LITER - float(z.get_meta("pegel", TANK_LITER * 0.5))


func _aufnehmen(z: Loot, liter: float) -> float:
	var platz := _kapazitaet(z)
	var nimmt := minf(platz, liter)
	if nimmt > 0.0:
		z.set_meta("pegel", float(z.get_meta("pegel", TANK_LITER * 0.5 if z.id != "ut_auffangbecken" else 0.0)) + nimmt)
	return nimmt


func _ziel_nahe(p: Vector3, ziele: Array[Loot], abstand: float) -> Loot:
	var best: Loot = null
	var w := abstand
	for z: Loot in ziele:
		var d := z.global_position.distance_to(p) if z.id == "ut_auffangbecken" else (z.global_position + Vector3(0, 0.8, 0)).distance_to(p)
		if d < w:
			w = d
			best = z
	return best


func _absorbieren(blasen: Array[Loot], ziele: Array[Loot]) -> void:
	for b: Loot in blasen:
		if not is_instance_valid(b) or b.is_queued_for_deletion():
			continue
		var z := _ziel_nahe(b.global_position, ziele, ABSORB_ABSTAND + (0.3 if b.id.ends_with("gross") else 0.0))
		if z == null:
			continue
		var n := _aufnehmen(z, _liter(b))
		if n <= 0.0:
			continue
		if n >= _liter(b) - 0.01:
			b.queue_free()
		else:
			b.set_meta("wasser", _liter(b) - n)
			_skalieren(b)
		_melden("%.0f Liter aufgenommen, jetzt %.0f" % [n, float(z.get_meta("pegel", 0.0))])


# --------------------------------------------------------------------
# Saugduese und Sichtrohre
# --------------------------------------------------------------------

func _duese() -> Loot:
	var pl := level.player
	if not is_instance_valid(pl) or not is_instance_valid(pl.held):
		return null
	var l := pl.held as Loot
	return l if is_instance_valid(l) and l.id == "ut_saugduese" else null


func _saugen(d: Loot, blasen: Array[Loot], dt: float, ziele: Array[Loot]) -> void:
	var spitze := d.global_position + d.global_basis * Vector3(0, 0.15, -0.5)
	var vor := -d.global_basis.z
	var geladen := float(d.get_meta("wasser", 0.0))
	# Leeren: Spitze an einem Ziel
	var z := _ziel_nahe(spitze, ziele, 0.9)
	if z != null and geladen > 0.0:
		var n := _aufnehmen(z, geladen)
		if n > 0.0:
			d.set_meta("wasser", geladen - n)
			_melden("Saugdüse entleert: %.0f Liter" % n)
	if not Input.is_action_pressed("bedienen"):
		return
	for b: Loot in blasen:
		if not is_instance_valid(b) or b.is_queued_for_deletion():
			continue
		var zu := spitze - b.global_position
		var dist := zu.length()
		if dist > SAUG_REICHWEITE or (dist > 0.35 and (-zu).normalized().dot(vor) < 0.3):
			continue
		b.linear_velocity = b.linear_velocity.lerp(zu.normalized() * SAUG_TEMPO, clampf(dt * 5.0, 0.0, 1.0))
		if dist < 0.45:
			_einsaugen(b, spitze, d)


func _rohrkette(start: Vector3) -> Array[Vector3]:
	var rohre: Array[Loot] = []
	for l: Loot in Loot.all:
		if is_instance_valid(l) and l.id.begins_with("ut_sichtrohr") and _ganz(l):
			rohre.push_back(l)
	var a: Loot = null
	var w := 1.1
	for r: Loot in rohre:
		var c := r.global_position
		var d := c.distance_to(start)
		if d < w:
			w = d
			a = r
	var out: Array[Vector3] = []
	if a == null:
		return out
	var tief := {a.get_instance_id(): 0}
	var vorg := {}
	var ordnung := [a]
	var i := 0
	while i < ordnung.size():
		var r: Loot = ordnung[i]
		i += 1
		var lr := r.mesh_i.mesh.get_aabb().get_longest_axis_size() if is_instance_valid(r.mesh_i) and r.mesh_i.mesh else 1.0
		for s: Loot in rohre:
			var k := s.get_instance_id()
			if tief.has(k):
				continue
			var ls := s.mesh_i.mesh.get_aabb().get_longest_axis_size() if is_instance_valid(s.mesh_i) and s.mesh_i.mesh else 1.0
			if r.global_position.distance_to(s.global_position) < (lr + ls) * 0.5 + 0.3:
				tief[k] = int(tief[r.get_instance_id()]) + 1
				vorg[k] = r
				ordnung.push_back(s)
	var ende := a
	for r: Loot in ordnung:
		if int(tief[r.get_instance_id()]) > int(tief[ende.get_instance_id()]):
			ende = r
	var kette: Array[Loot] = []
	var c := ende
	while c != null:
		kette.push_back(c)
		c = vorg.get(c.get_instance_id())
	kette.reverse()
	for r: Loot in kette:
		out.push_back(r.global_position + r.global_basis * (r.mesh_i.mesh.get_aabb().get_center() if is_instance_valid(r.mesh_i) and r.mesh_i.mesh else Vector3.ZERO) * 0.0)
	return out


func _einsaugen(b: Loot, spitze: Vector3, d: Loot) -> void:
	var liter := _liter(b)
	var pfad := _rohrkette(spitze)
	b.queue_free()
	if pfad.size() >= 2:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/ut_wasserblase_klein.res") as Mesh
		m.scale = Vector3.ONE * clampf(pow(liter / KLEIN_L, 1.0 / 3.0), 0.5, 2.0) * 0.8
		level.add_child(m)
		m.global_position = pfad[0]
		_fahrgaeste.push_back({"m": m, "pfad": pfad, "i": 1, "liter": liter})
		_melden("Wasser im Sichtrohr")
	else:
		var neu := minf(SAUG_LITER, float(d.get_meta("wasser", 0.0)) + liter)
		d.set_meta("wasser", neu)
		_melden("Saugdüse: %.0f Liter" % neu)


func _fahren(dt: float, ziele: Array[Loot]) -> void:
	for i: int in range(_fahrgaeste.size() - 1, -1, -1):
		var f := _fahrgaeste[i]
		var m := f.m as MeshInstance3D
		if not is_instance_valid(m):
			_fahrgaeste.remove_at(i)
			continue
		var pfad: Array = f.pfad
		var ziel: Vector3 = pfad[int(f.i)]
		var zu := ziel - m.global_position
		var schritt := ROHR_TEMPO * dt
		if zu.length() <= schritt:
			m.global_position = ziel
			f.i = int(f.i) + 1
			if int(f.i) >= pfad.size():
				var z := _ziel_nahe(ziel, ziele, 2.4)
				var rest := float(f.liter)
				if z != null:
					rest -= _aufnehmen(z, rest)
					_melden("Aus dem Rohr aufgenommen")
				if rest > 0.5:
					_blase(ziel, rest, Vector3(0, 0, -0.5).rotated(Vector3.UP, randf() * TAU))
				m.queue_free()
				_fahrgaeste.remove_at(i)
		else:
			m.global_position += zu.normalized() * schritt


# --------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	if not is_instance_valid(level):
		return
	_tick += 1
	if _fahrgaeste.size() > 0:
		_fahren(dt, _ziele())
	if _tick % SUCHTAKT != 0:
		return
	var blasen: Array[Loot] = []
	var duese: Loot = _duese()
	var ziele_nutzen := false
	for l: Loot in Loot.all.duplicate():
		if not is_instance_valid(l) or l.is_queued_for_deletion() or not l.is_inside_tree():
			continue
		if l.id.begins_with("ut_erd"):
			_erde_pruefen(l, dt)
		elif l.id == "ut_wassertank_sichtglas":
			_tank(l)
			ziele_nutzen = true
		elif l.id == "ut_auffangbecken":
			ziele_nutzen = true
		elif l.id.begins_with("ut_wasserblase"):
			blasen.push_back(l)
	if not blasen.is_empty() or duese != null:
		var ziele := _ziele()
		if blasen.size() > 1:
			_verschmelzen(blasen)
		_absorbieren(blasen, ziele)
		if duese != null:
			_saugen(duese, blasen, dt * float(SUCHTAKT), ziele)

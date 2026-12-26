class_name Koerpergefuehl
extends RefCounted
## Der Marder spuert seinen eigenen Koerper, damit er sich nicht ineinander verdreht:
## - Ellbogen und Knie suchen laufend die freie Seite (Winkel "dreh" um die Achse Schulter-Pfote, gefedert),
## - freie Pfoten weichen Nachbarn aus,
## - Halt, fuer den ein Glied quer ueber ein anderes greifen muesste, ist weniger wert,
## - bleibt trotzdem etwas verknotet, loest er das stoerende Glied und setzt neu an,
## - die Schnauze bleibt vor der Wand, der Blick geht kurz dorthin, wohin er greift.
## Alles wirkt auf Pfoten, Gelenke und Blick. Kraefte rechnet weiter player.gd.

const LUFT := 0.015                     ## so viel Abstand haette er gern
const WINKEL := 1.9                     ## weiter dreht kein Ellbogen und kein Knie
const GEDULD := 0.16                    ## s: so lange darf etwas klemmen, bevor er loslaesst

var an := true
var p: Player
var dreh := PackedFloat32Array([0, 0, 0, 0])
var dreh_v := PackedFloat32Array([0, 0, 0, 0])
var dreh_alt := PackedFloat32Array([0, 0, 0, 0])
var ziel := PackedFloat32Array([0, 0, 0, 0])
var enge := PackedFloat32Array([0, 0, 0, 0])      ## Tiefe der Ueberschneidung je Glied
var klemmt := PackedFloat32Array([0, 0, 0, 0])    ## Sekunden
var weich: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var ell: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var kopf_n := Vector3.ZERO              ## Wand vor der Schnauze, ZERO: frei
var kopf_p := Vector3.ZERO
var blick := Vector3.ZERO               ## dorthin schaut er kurz
var blick_w := 0.0
var geloest := 0                        ## Zaehler fuer Tests
var _ruhe := 0.0
var _still := 0.0
var gehoert: Node3D                     ## das Teil, das er zuletzt gehoert hat
var _lausch_t := 0.0
var _neugier := 0.0
var _vorn := Vector3.ZERO
var _seite := Vector2.ZERO
var _kugel := PhysicsShapeQueryParameters3D.new()


func _init(player: Player) -> void:
	p = player
	an = not OS.get_cmdline_user_args().has("ohnegefuehl") # zum Vergleichen
	var s := SphereShape3D.new()
	_kugel.shape = s
	_kugel.collision_mask = Player.LAYER_WORLD


## Aus: alles auf Null, damit nach einem Wechsel der Figur nichts haengen bleibt
func schalten(ein: bool) -> void:
	an = ein and not OS.get_cmdline_user_args().has("ohnegefuehl")
	for q: PackedFloat32Array in [dreh, dreh_v, dreh_alt, ziel, enge, klemmt]:
		q.fill(0.0)
	weich.fill(Vector3.ZERO)
	kopf_n = Vector3.ZERO
	blick_w = 0.0


## Natuerliche Richtung des Gelenks: Ellbogen nach hinten aussen, Knie nach vorn aussen.
static func pol(l: Player.Limb, b: Basis, d: Vector3) -> Vector3:
	var n := b * (Vector3(l.side * 0.55, 0.25, 0.8) if l.front else Vector3(l.side * 0.6, 0.15, -0.8))
	n -= d * n.dot(d)
	if n.length() < 0.3: # Glied zeigt fast in Polrichtung: zur Seite ausweichen, sonst springt das Gelenk
		var q := b.x * l.side
		n = n.lerp(q - d * q.dot(d), 1.0 - n.length() / 0.3)
	return n.normalized() if n.length() > 0.001 else b.y


## Ellbogen oder Knie fuer Schulter s und Pfotengelenk h.
static func gelenk(l: Player.Limb, b: Basis, s: Vector3, h: Vector3, w: float) -> Vector3:
	var d := h - s
	var len_ := clampf(d.length(), maxf(0.08 * l.g, absf(l.l1 - l.l2) * 1.02), (l.l1 + l.l2) * 0.998)
	d = d.normalized()
	var ca := clampf((l.l1 * l.l1 + len_ * len_ - l.l2 * l.l2) / (2.0 * l.l1 * len_), -1.0, 1.0)
	return s + d * (ca * l.l1) + pol(l, b, d).rotated(d, w) * (sqrt(1.0 - ca * ca) * l.l1)


func schritt(dt: float) -> void:
	dreh_alt = dreh.duplicate()
	if not an:
		if p.bau.gehoer > 0.0: # das Gehoer ist eine Faehigkeit und bleibt
			var w := _lauschen(dt, 0.0)
			blick_w = move_toward(blick_w, w, dt * (6.0 if w > blick_w else 1.6))
		return
	for l in p.limbs:
		ell[l.id] = gelenk(l, l.body.global_basis, l.shoulder(), l.foot, dreh[l.id])
	for l in p.limbs:
		if (p.tick + l.id) % 2 == 0:
			_ausweichen(l)
		var k := l.id
		# weich gefedert, bei wenig Spannung traeger
		var f := lerpf(40.0, 230.0, p.tension)
		dreh_v[k] += ((ziel[k] - dreh[k]) * f - dreh_v[k] * 2.0 * sqrt(f)) * dt
		dreh[k] += dreh_v[k] * dt
	_entwirren(dt)
	if p.tick % 2 == 0:
		_schnauze()
	_schauen(dt)


## Probiert Gelenkwinkel und nimmt den mit dem meisten Platz. Wenig Kandidaten je Schritt, dafuer jeden zweiten Tick.
func _ausweichen(l: Player.Limb) -> void:
	var k := l.id
	var b := l.body.global_basis
	var s := l.shoulder()
	var h := l.foot
	# Nachbarn einsammeln: Glieder in der Naehe und der Rumpf
	var hind := PackedVector3Array()
	var rad := PackedFloat32Array()
	var mitte := (s + h) * 0.5
	for o in p.limbs:
		if o == l:
			continue
		var os := o.shoulder()
		if ((os + o.foot) * 0.5).distance_to(mitte) > 0.75 * maxf(l.g, o.g):
			continue
		var oi := 0 if o.front else 1
		hind.append_array([os.lerp(ell[o.id], 0.3), ell[o.id], ell[o.id], o.foot])
		rad.append_array([p.bau.dick_oben[oi], p.bau.dick_unten[oi]])
	var glieder := rad.size()
	var bau := p.bau
	var zb := 0.14 if bau.marder else maxf(0.01, bau.brust.y * 0.5 - bau.brust.x)
	var zp := 0.1 if bau.marder else maxf(0.01, bau.becken.y * 0.5 - bau.becken.x)
	var c := p.chest.global_transform
	var g := p.pelvis.global_transform
	hind.append_array([c * Vector3(0, 0, -zb), c * Vector3(0, 0, zb), g * Vector3(0, 0, -zp), g * Vector3(0, 0, zp)])
	rad.append_array([0.14, 0.12] if bau.marder else [bau.brust.x * 0.85, bau.becken.x * 0.83])
	var best := INF
	var bw := ziel[k]
	var i := 0 if l.front else 1
	for w: float in [ziel[k], ziel[k] - 0.18, ziel[k] + 0.18, ziel[k] - 0.6, ziel[k] + 0.6, 0.0]:
		if absf(w) > WINKEL:
			continue
		var e := gelenk(l, b, s, h, w)
		var kosten := w * w * 0.012 + absf(w - ziel[k]) * 0.006
		for j in rad.size():
			var a0 := hind[j * 2]
			var a1 := hind[j * 2 + 1]
			var q := Geometry3D.get_closest_points_between_segments(e, h, a0, a1)
			var x: float = p.bau.dick_unten[i] + rad[j] + LUFT - q[0].distance_to(q[1])
			if x > 0.0:
				kosten += x + x * x * 12.0
			if j < glieder:
				q = Geometry3D.get_closest_points_between_segments(s.lerp(e, 0.3), e, a0, a1)
				x = p.bau.dick_oben[i] + rad[j] + LUFT - q[0].distance_to(q[1])
				if x > 0.0:
					kosten += x + x * x * 12.0
		# Gelenk nicht in die Flaeche druecken, auf der die Pfote steht
		if l.state == Player.PLANT:
			kosten += maxf(0.0, 0.07 * l.g - (e - h).dot(l.normal)) * 2.0
		elif p.near_n != Vector3.ZERO and p.near_d < 1.0:
			kosten += maxf(0.0, 0.07 * l.g - ((e - p.com).dot(p.near_n) + p.near_d)) * 2.0
		if kosten < best:
			best = kosten
			bw = w
	ziel[k] = bw
	# Wie sehr klemmt es jetzt gerade, und wohin waere Platz?
	var tief := 0.0
	var weg := Vector3.ZERO
	for j in glieder:
		for teil in 2:
			var a := ell[k] if teil == 1 else s.lerp(ell[k], 0.3)
			var z := h if teil == 1 else ell[k]
			var q := Geometry3D.get_closest_points_between_segments(a, z, hind[j * 2], hind[j * 2 + 1])
			var r: float = (p.bau.dick_unten[i] if teil == 1 else p.bau.dick_oben[i]) + rad[j]
			var dd := q[0] - q[1]
			var x := r + LUFT - dd.length()
			if x > 0.0:
				tief = maxf(tief, x - LUFT)
				weg += (dd.normalized() if dd.length() > 0.005 else b.x * l.side) * x
	enge[k] = tief
	weich[k] = weich[k].lerp((weg * 2.2).limit_length(0.22 * l.g), 0.3)


## Reflex: klemmt ein Glied zu lange, laesst das entbehrlichere der beiden los und sucht neuen Halt.
func _entwirren(dt: float) -> void:
	_ruhe -= dt
	var wer := -1
	for l in p.limbs:
		var k := l.id
		# Auch ein Bein, das weit auf der falschen Seite steht, ist unbequem, solange er sich nur festhaelt
		var quer := l.state == Player.PLANT and not p.has_wish() and not p.cutting and (l.body.global_basis.inverse() * (l.foot - l.shoulder())).x * l.side < -0.2 * l.g
		if (enge[k] > 0.02 or quer) and l.state != Player.WORK and l.state != Player.SHOVE:
			klemmt[k] += dt
		else:
			klemmt[k] = maxf(0.0, klemmt[k] - dt * 3.0)
		if l.state == Player.PLANT and klemmt[k] > GEDULD and (wer < 0 or l.load.length() < p.limbs[wer].load.length()):
			wer = k
	if wer < 0 or _ruhe > 0.0 or p.grip != null or p.tension < 0.45:
		return
	# Beim Abfangen und mit nur einer Pfote an der Wand ist Halt wichtiger
	if p.planted() < 2 or p.vel.dot(p.threat_n) < -1.5 and p.threat_d < 1.2:
		return
	var l := p.limbs[wer]
	p._release_fade(l)
	l.state = Player.FREE
	l.cool = 0.1
	l.foot_v = p.vel + weich[wer] * 6.0
	klemmt[wer] = 0.0
	_ruhe = 0.3
	geloest += 1


## Abzug fuer einen Halt: Wie nah kaeme das gestreckte Glied an die anderen, und liegt der Punkt in seinem Bereich?
func halt_abzug(l: Player.Limb, s: Vector3, ort: Vector3, gefahr: bool) -> float:
	if not an:
		return 0.0
	var ab := 0.0
	for o in p.limbs:
		if o == l or o.state == Player.WORK:
			continue
		var fuss := o.target if o.state == Player.PLANT or o.state == Player.SWING else o.foot
		var q := Geometry3D.get_closest_points_between_segments(s.lerp(ort, 0.35), ort, o.shoulder().lerp(fuss, 0.35), fuss)
		ab += maxf(0.0, 0.17 * l.g - q[0].distance_to(q[1])) * 1.6 / l.g
	# Beim Abfangen und Festhalten hat jede Pfote ihr Revier: vorne vor der Schulter, hinten hinter der Huefte
	if gefahr or not p.has_wish():
		var z := (l.body.global_basis.inverse() * (ort - s)).z
		ab += maxf(0.0, (z + 0.05 * l.g) if l.front else (0.05 * l.g - z)) * 1.6 / l.g
	return ab


## Fangstellung vor einer Wand: alle vier Pfoten gespreizt voraus.
func fang(l: Player.Limb, ruhe: Vector3) -> Vector3:
	if not an:
		return ruhe
	var f := Vector3(l.side * 0.17, -0.45, -0.24) if l.front else Vector3(l.side * 0.19, -0.47, 0.22)
	return ruhe.lerp(f * l.g, p.landing)


func _schnauze() -> void:
	kopf_n = Vector3.ZERO
	if p._space == null:
		return
	var at := p.chest.global_transform * p.bau.hals
	(_kugel.shape as SphereShape3D).radius = p.bau.schnauze + 0.05 + minf(p.vel.length() * 0.1, 0.6)
	_kugel.transform = Transform3D(Basis.IDENTITY, at)
	_kugel.exclude = [p.chest.get_rid(), p.pelvis.get_rid()]
	var h := p._space.get_rest_info(_kugel)
	if not h.is_empty():
		kopf_n = h.normal
		kopf_p = h.point


## Blickrichtung so kippen, dass die Nasenspitze vor der Wand bleibt.
func kopf_frei(wurzel: Vector3, dir: Vector3) -> Vector3:
	if not an or kopf_n == Vector3.ZERO:
		return dir
	# vorausschauend: der Abstand, den er in einer Zehntelsekunde hat
	var platz := (wurzel - kopf_p).dot(kopf_n) - 0.07 * p.bau.kopf_g + minf(0.0, p.vel.dot(kopf_n)) * 0.1
	var hoechst := clampf(platz / p.bau.schnauze, -0.35, 1.0)     # so weit darf der Blick in die Wand zeigen
	var hinein := -dir.dot(kopf_n)
	if hinein <= hoechst:
		return dir
	var flach := dir + kopf_n * hinein
	if flach.length() < 0.15:   # schaut genau in die Wand: dorthin, wo der Koerper liegt
		var v := -p.chest.global_basis.z
		flach = v - kopf_n * v.dot(kopf_n)
	return (flach.normalized() * sqrt(1.0 - hoechst * hoechst) - kopf_n * hoechst).normalized()


## Kurzer Blick auf die Stelle, nach der eine Vorderpfote greift, wenn er langsam ist oder landet.
## Passiert drei Sekunden nichts, sieht er sich um. Jede Bewegung von Maus oder Tasten beendet das sofort.
func _schauen(dt: float) -> void:
	var w := 0.0
	if not p.cutting and p.held == null:
		for l in p.limbs:
			if l.front and l.state == Player.SWING and (p.vel.length() < 2.5 or p.landing > 0.3):
				blick = l.target
				w = 0.45
	if p.bau.gehoer > 0.0:
		w = _lauschen(dt, w)
	var vorn := -p.view.z
	if p.has_wish() or p.cutting or p.held or p.grip or p.vel.length() > 0.6 or vorn.dot(_vorn) < 0.99999:
		_still = 0.0
	_vorn = vorn
	_still += dt
	if _still > 3.0 and _lausch_t <= 0.0:
		_neugier -= dt
		if _neugier <= 0.0:
			_neugier = randf_range(1.2, 3.2)
			_seite = Vector2(randf_range(-0.7, 0.7), randf_range(-0.3, 0.35))
		if w == 0.0:
			blick = p.chest.global_position + (vorn + p.view.x * _seite.x + p.view.y * _seite.y) * 6.0
			w = 0.8
	elif _still < 0.1 and w == 0.0:
		blick_w = minf(blick_w, 0.3)
	blick_w = move_toward(blick_w, w, dt * (6.0 if w > blick_w else 1.6))


## Grosse Ohren: alle paar Sekunden horcht er auf und dreht sich kurz zum naechsten wertvollen Teil, auch durch Waende.
func _lauschen(dt: float, w: float) -> float:
	_lausch_t -= dt
	if p.cutting or p.held or p.grip or p.vel.length() > 4.5:
		_lausch_t = minf(_lausch_t, 0.0)
		return w
	if _lausch_t < -2.6:
		_lausch_t = 0.0
		gehoert = null
		var best := p.bau.gehoer
		for l: Loot in Loot.all:
			if not is_instance_valid(l) or not (l.is_module or l.value >= 40) or Level.NET.has_point(l.global_position):
				continue
			var d := l.global_position.distance_to(p.com)
			if d < best and d > 1.2:
				best = d
				gehoert = l
		if gehoert:
			_lausch_t = 1.3
	if _lausch_t > 0.0 and is_instance_valid(gehoert):
		blick = (gehoert as Node3D).global_position
		return 1.0
	return w

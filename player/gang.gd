class_name Gang
extends RefCounted
## Laeuft wie ein Saeugetier statt wie eine Spinne, aufgesetzt auf die Bewegung der ersten Version:
## - der Koerper haelt eine Hoehe, aus der die Pfoten wirklich auf dem Boden stehen,
## - gestreckte Beine schleifen nach und werden flach vorgezogen,
## - Schub und Drehung bauen sich auf, statt sofort voll da zu sein,
## - die Beine folgen einem Takt (kreuzweise, in Spruengen, taenzelnd), der sich an den Schritten selbst ausrichtet,
## - Tritte, die er nicht sieht, machen ihn in schwierigen Manoevern unsicher.
## Vor Gefahr, in der Enge und beim Festhalten tritt alles zurueck. `-- ohnegang` schaltet es ab.

## hoehe: Koerper ueber der Flaeche, Anteil der kuerzeren Gliedlaenge   schleif: s im langsamen Gang    kleben: so weit streckt
## sich das Bein, bevor es loslaesst (Anteil der Reichweite)    schwung: s je Schritt, langsam und schnell    hub: m, beim Marder
## ducken, aufbau: s bis zum vollen Schub    wucht: Schub danach    traege: Drehung (1 = wie bisher)    nerv: wie leicht er unsicher wird
## ruecken: wie stark der Ruecken mitarbeitet    huefte: wiegen
const WERTE := {
	"anzug": {"hoehe": 0.75, "schleif": 0.17, "kleben": 0.9, "schwung": Vector2(0.27, 0.19), "hub": 0.035, "ducken": 0.09, "aufbau": 0.3, "wucht": 1.2, "traege": 0.78, "nerv": 0.8, "ruecken": 1.0, "huefte": 0.35},
	"jung": {"hoehe": 0.8, "schleif": 0.07, "kleben": 0.86, "schwung": Vector2(0.2, 0.14), "hub": 0.06, "ducken": 0.04, "aufbau": 0.14, "wucht": 1.1, "traege": 0.95, "nerv": 1.2, "ruecken": 0.75, "huefte": 0.3},
	"schneckenkatze": {"hoehe": 0.79, "schleif": 0.05, "kleben": 0.97, "schwung": Vector2(0.27, 0.19), "hub": 0.055, "ducken": 0.07, "aufbau": 0.24, "wucht": 1.05, "traege": 0.85, "nerv": 0.6, "ruecken": 0.5, "huefte": 1.0},
}

## Platz jedes Beins im Takt: vorn links, vorn rechts, hinten links, hinten rechts. Langsam und schnell.
const TAKT := {
	"anzug": [[0.0, 0.5, 0.56, 0.06], [0.0, 0.07, 0.5, 0.54]],             # ruhiger Kreuzgang, Mardersprung
	"jung": [[0.0, 0.5, 0.5, 0.0], [0.0, 0.03, 0.45, 0.45]],               # federnder Trab, Huepfer
	"schneckenkatze": [[0.0, 0.5, 0.66, 0.16], [0.0, 0.5, 0.62, 0.12]],    # Schritt-Schritt-Pause, auch schnell
}
const WARTEN := 0.08              ## s: hoechstens so viel frueher oder spaeter loest sich ein Bein, damit der Takt stimmt
var im_takt := true
var takt := 0.0                   ## 0..1, laeuft mit den Schritten
var periode := 0.6                ## s fuer eine ganze Schrittfolge, gemessen
var _plan: Array = TAKT.anzug
var _schnell := false
var _hob := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var p: Player
var an := false
var w: Dictionary = WERTE.anzug
var schub := 1.0                  ## 0..1: so viel der Beinkraft ist schon da
var unsicher := 0.0               ## 0 locker .. 1 weiss nicht, wohin er tritt
var blick := Vector3.ZERO         ## die Pfote, der er gerade nicht traut
var streck := 0.0                 ## Ruecken: 1 gestreckt, -1 gerundet
var wiege := 0.0                  ## Huefte: -1 links, 1 rechts
var _duck := 0.0
var loch := 0.0                   ## s: eben hat er eine Oeffnung gefunden, der Rand daneben ist kein Landeplatz
var _stockt := 0.0
var _eng := 0.0                   ## vor ihm wird es eng: schon vor dem Loch zaehlt nur noch das Durchkommen
var _richtung := Vector3.ZERO
var _bekannt: Array[Vector3] = [] ## Stellen, die er gesehen hat, bezogen auf _worauf
var _worauf: Array[Node3D] = []
var _norm := Vector3.ZERO


func _init(player: Player) -> void:
	p = player


func waehlen(id: String) -> void:
	an = p.v1 and WERTE.has(id) and not OS.get_cmdline_user_args().has("ohnegang")
	w = WERTE.get(id, WERTE.anzug)
	_plan = TAKT.get(id, TAKT.anzug)
	im_takt = not OS.get_cmdline_user_args().has("ohnetakt")
	schub = 1.0
	unsicher = 0.0
	streck = 0.0
	wiege = 0.0
	_bekannt.clear()
	_worauf.clear()
	for l in p.limbs:
		l.schleif = 0.0
		l.tastet = 0


## Muss er sofort greifen und darf nichts verzoegern?
func dringend() -> bool:
	return p.brake or p.cutting or p.grip != null or p.landing > 0.0 or p.tension < 0.6 or p.threat_d < 1.2 and p.vel.dot(p.threat_n) < -0.8


## 1: freie Bahn, 0: Enge oder eine Oeffnung, durch die er kriecht
func frei() -> float:
	return clampf(1.0 - maxf(p.narrow * 2.0, _eng), 0.0, 1.0)


func hoehe() -> float:
	var b := p.bau
	var h := float(w.hoehe) * minf(b.arm.x + b.arm.y, b.bein.x + b.bein.y)
	h = maxf(h, maxf(b.brust.x, b.becken.x) + 0.05)
	if p.held and p.hands_needed() == 2: # das Teil haengt unter der Brust
		h = maxf(h, 0.22 * b.g_arm + 0.8 * p.held_size)
	return h


## Vor den Gliedern, je Tick
func schritt(dt: float) -> void:
	if not an:
		return
	unsicher = maxf(0.0, unsicher - dt * 0.9)
	_eng = maxf(0.0, _eng - dt * 1.6)
	loch = maxf(0.0, loch - dt)
	# Er will weiter und kommt nicht voran: alles Schoene weglassen, bis es wieder laeuft
	_stockt = _stockt + dt if p.has_wish() and p.vel.length() < 0.3 * p.goal.length() else 0.0
	if _stockt > 0.35:
		_eng = 2.4
	if p.bau.marder and p.tick % 3 == 1 and p.has_wish(): # die Kleinen zielen selbst auf Loecher (_find_way)
		var dick := minf(0.36 * p.bau.dicke, hoehe() * 0.75)
		var weit := p.wish.normalized() * (0.9 * p.bau.gross + p.vel.length() * 0.25)
		if p._sweep(p.chest.global_position, weit, dick) < 1.0:
			_eng = 2.4 # haelt an, bis auch das Becken durch ist
	# Anspannen, dann abdruecken: nur beim Anlaufen und bei einer deutlich neuen Richtung
	if p.has_wish():
		var r := p.wish.normalized()
		if _richtung.dot(r) < 0.6:
			_duck = float(w.ducken)
			schub = 0.25
		_richtung = r
	else:
		_richtung = Vector3.ZERO
	if dringend() or not p.has_wish() or frei() < 0.5:
		_duck = 0.0
		schub = 1.0
	elif _duck > 0.0:
		_duck -= dt
	else:
		schub = move_toward(schub, 1.0, dt / float(w.aufbau))
	takt = fposmod(takt + dt / periode, 1.0)
	var v := p.vel.length() / p.bau.tempo
	_schnell = v > (4.6 if _schnell else 5.4)
	_koerper(dt)


## Gibt gerade der Takt die Folge vor? Sonst entscheidet jedes Bein fuer sich.
func fuehrt() -> bool:
	return im_takt and unsicher <= 0.5 and p.held == null and p.has_wish() and frei() > 0.5 and not dringend()


## Das Bein will los. So viel laenger (plus) oder kuerzer (minus) soll es noch schleifen, damit es zu seinem Platz im Takt abhebt.
func im_schritt(l: Player.Limb, schleift: float) -> float:
	if schleift <= 0.0 or not fuehrt():
		return 0.0
	var platz: float = _plan[1 if _schnell else 0][l.id]
	var zu_spaet := fposmod(takt + schleift / periode - platz + 0.5, 1.0) - 0.5
	return clampf(-zu_spaet * periode, -WARTEN, WARTEN)


## So weit streckt sich das Bein, bevor es loslaesst. Ist es im Takt spaet dran, laesst es frueher los.
func kleben(l: Player.Limb) -> float:
	var weit: float = w.kleben
	if not fuehrt():
		return weit
	var platz: float = _plan[1 if _schnell else 0][l.id]
	var zu_spaet := fposmod(takt - platz + 0.5, 1.0) - 0.5
	return weit - clampf(zu_spaet * 1.2, 0.0, 0.16) if zu_spaet < 0.4 else weit


## Das Bein hebt ab: Dauer der Schrittfolge messen und den Takt ein Stueck zu den Beinen hin ruecken
func hebt(l: Player.Limb) -> void:
	var her := p.time - _hob[l.id]
	_hob[l.id] = p.time
	if her > 0.25 and her < 1.2:
		periode = lerpf(periode, her, 0.2)
	var platz: float = _plan[1 if _schnell else 0][l.id]
	takt = fposmod(takt - (fposmod(takt - platz + 0.5, 1.0) - 0.5) * 0.12, 1.0)


## So kraeftig druecken die Beine: erst wenig, nach dem Ducken ueber das Uebliche hinaus, bis das Tempo stimmt
func kraft() -> float:
	return lerpf(1.0, schub * (float(w.wucht) if schub >= 1.0 else 1.0), frei())


func dauer(sonst: float) -> float:
	var v: Vector2 = w.schwung
	var d := lerpf(v.x, v.y, clampf(p.vel.length() / (7.0 * p.bau.tempo), 0.0, 1.0)) * (1.0 - 0.35 * unsicher)
	return lerpf(sonst, d, frei())


func hub(l: Player.Limb) -> float:
	return lerpf(0.07, float(w.hub) * (1.0 + 0.6 * unsicher), frei()) * l.g


## So lange schleift die Pfote nach, wenn das Bein ausgestreckt ist
func schleifen() -> float:
	if dringend() or not p.has_wish():
		return 0.0
	return float(w.schleif) * frei() * (1.0 - unsicher) * clampf(2.2 / maxf(p.vel.length(), 0.5), 0.35, 1.0)


## Er hat eine Stelle gewaehlt. Sieht er sie, oder hat er sie gerade gesehen? Sonst wird er in schwierigen Lagen unsicher.
func tritt(l: Player.Limb) -> void:
	var gesehen := false
	var kopf := p.chest.global_transform * p.bau.hals - p.chest.global_basis.z * p.bau.kopf
	var hin := l.target - kopf
	if hin.normalized().dot(-p.view.z) > 0.35 and hin.normalized().dot(-p.chest.global_basis.z) > 0.0:
		var h := p._cast(kopf, l.target + l.normal * 0.05)
		gesehen = h.is_empty()
	if not gesehen:
		for k in _bekannt.size():
			if is_instance_valid(_worauf[k]) and (_worauf[k].global_transform * _bekannt[k]).distance_to(l.target) < 0.6 * p.bau.gross:
				gesehen = true
				break
	if gesehen:
		_bekannt.push_back(l.local)
		_worauf.push_back(l.on)
		if _bekannt.size() > 8:
			_bekannt.pop_front()
			_worauf.pop_front()
	var schwer := 0.0
	if p.has_wish() and p.goal.dot(-p.chest.global_basis.z) < -0.2 * p.goal.length():
		schwer += 0.7
	schwer += clampf((p.chest.angular_velocity.length() - 1.2) * 0.4, 0.0, 0.8)
	if _norm != Vector3.ZERO and _norm.dot(l.normal) < 0.8:
		schwer += 0.6
	_norm = l.normal
	l.tastet = 0
	if gesehen or schwer <= 0.0 or p.landing > 0.0:
		return
	unsicher = minf(1.0, unsicher + 0.4 * minf(schwer, 1.0) * float(w.nerv))
	blick = l.target
	if unsicher > 0.4 and (p.tick * 7 + l.id * 3) % 5 < 2 and frei() > 0.5 and not dringend() and p.planted() > 0:
		l.tastet = 1


## Antippen: kurz beruehrt, dann eine Handbreit daneben neu gesetzt
func nachsetzen(l: Player.Limb) -> bool:
	if l.tastet == 0 or dringend():
		return false
	l.tastet = 0
	var b := p.chest.global_basis
	var weg := (b.x * l.side * 0.5 - b.z * (1.0 if l.front else -0.5))
	weg = (weg - l.normal * weg.dot(l.normal)).normalized() * 0.07 * l.g
	var an_ := l.target + weg
	var h := p._cast(an_ + l.normal * 0.08, an_ - l.normal * 0.08)
	if h.is_empty() or h.collider != l.on or (h.normal as Vector3).dot(l.normal) < 0.9 or l.shoulder().distance_to(h.position) > l.reach * 0.95:
		return false
	l.target = h.position + h.normal * 0.02
	l.local = l.on.global_transform.affine_inverse() * l.target
	l.from_rel = l.foot - l.shoulder()
	l.t = 0.0
	l.dur = 0.09
	return true


## Ruecken und Huefte folgen den Beinen: stehen sie weit auseinander, streckt er sich, stehen sie unter dem Bauch, rundet er sich.
func _koerper(dt: float) -> void:
	var c := p.chest.global_transform.affine_inverse()
	var vorn := 0.0
	var hinten := 0.0
	for l in p.limbs:
		var z := (c * l.foot).z
		if l.front:
			vorn += z * 0.5
		else:
			hinten += z * 0.5
	var tempo := smoothstep(0.6, 2.5, p.vel.length())
	var ziel := clampf((hinten - vorn - p.bau.abstand * 1.15) / (0.7 * p.limbs[0].reach), -1.0, 1.0) * tempo
	if p.near_h > hoehe() * 1.8 or p.near_n == Vector3.ZERO: # im Flug nur sanft lang
		ziel *= 0.4
	if _duck > 0.0:
		ziel = -0.8
	streck = lerpf(streck, ziel * float(w.ruecken), 1.0 - exp(-14.0 * dt))
	var seite := 0.0
	for l in p.limbs:
		if not l.front and l.state == Player.PLANT:
			seite += l.side
	wiege = lerpf(wiege, seite * float(w.huefte) * tempo, 1.0 - exp(-9.0 * dt))

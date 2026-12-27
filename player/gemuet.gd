class_name Gemuet
extends RefCounted
## Versuch: Gemuetszustaende und Schluesselposen. Wirkt nur auf die Zeichnung (player_view.gd), nie auf Kraefte oder Steuerung.
## - Fuenf Zustaende: neutral, neugierig, frierend, schockiert, panisch. Sie entstehen aus dem, was der Figur passiert.
## - Vier Schluesselposen je Schrittfolge (gestreckt, Landung, gesammelt, Abdruck) statt gleichmaessigem Krabbeln.
## - Alles laeuft ueber Federn, deren Haerte zur Figur gehoert. Nichts springt.
## Im Bewegungsparcours an, sonst mit `-- gemuet`. `-- ohnegemuet` schaltet es ueberall ab.

enum {NEUTRAL, NEUGIERIG, FRIEREND, SCHOCKIERT, PANIK}
const NAMEN := ["neutral", "neugierig", "frierend", "schockiert", "panisch"]

## streck: Ruecken (-1 rund, 1 lang)   heben: Becken hoch   nick: Kopf (+ hoch)   vor: Kopf vorgereckt   ohr: + angelegt, - gespitzt
## lid: Augen (1 normal, darueber aufgerissen)   schweif: + gehoben, - eingeklemmt   roll: Schwanz legt sich seitlich um den Koerper
## haar: Laenge des Fells   zittern   eng: freie Beine an den Bauch   atem: Zuege je s   hub: Tiefe der Zuege
const KANAL := ["streck", "heben", "nick", "vor", "ohr", "lid", "schweif", "roll", "haar", "zittern", "eng", "atem", "hub"]
const RUHE := {"streck": 0.0, "heben": 0.0, "nick": 0.0, "vor": 0.0, "ohr": 0.0, "lid": 1.0, "schweif": 0.0, "roll": 0.0, "haar": 1.0, "zittern": 0.0, "eng": 0.0, "atem": 0.5, "hub": 0.012}
const HALTUNG := [
	{},
	{"streck": 0.35, "nick": 0.05, "vor": 1.0, "ohr": -0.35, "lid": 1.08, "schweif": 0.07, "atem": 0.8, "hub": 0.01},
	{"streck": -0.8, "heben": 0.3, "nick": -0.22, "vor": -0.8, "ohr": 0.45, "lid": 0.72, "schweif": -0.05, "roll": 0.2, "haar": 1.7, "zittern": 1.0, "eng": 1.0, "atem": 0.9, "hub": 0.02},
	{"streck": -0.55, "heben": 0.5, "nick": 0.16, "vor": -1.0, "ohr": 0.8, "lid": 1.17, "schweif": 0.1, "haar": 2.0, "eng": 0.4, "atem": 0.1, "hub": 0.0},
	{"streck": 0.1, "nick": 0.06, "vor": -0.3, "ohr": 0.7, "lid": 1.15, "schweif": -0.07, "haar": 1.6, "zittern": 0.35, "atem": 3.2, "hub": 0.026},
]
## Eigenheiten: feder in Hz, daempf (1 = schwingt nicht ueber), mut teilt die Angst, wach: s Ruhe bis zur Neugier, pose: Staerke der Schluesselposen
const ART := {
	"anzug": {"feder": 4.5, "daempf": 0.8, "mut": 1.4, "wach": 4.0, "pose": 1.0, "ohr": 1.0, "pfote": 1.0, "neig": 0.16, "eigen": {}},
	"jung": {"feder": 6.5, "daempf": 0.5, "mut": 0.8, "wach": 2.0, "pose": 0.85, "ohr": 1.35, "pfote": 1.0, "neig": 0.34, "eigen": {FRIEREND: {"zittern": 1.5, "roll": 0.27}, NEUGIERIG: {"schweif": 0.1}}},
	# Mokka zieht sich bei Angst unter ihr Haus zurueck, statt sich lang zu machen
	"schneckenkatze": {"feder": 3.6, "daempf": 0.6, "mut": 1.1, "wach": 2.6, "pose": 0.6, "ohr": 0.9, "pfote": 1.2, "neig": 0.28, "eigen": {PANIK: {"streck": -0.9, "vor": -1.4, "eng": 1.0}, SCHOCKIERT: {"streck": -1.0, "vor": -1.6}}},
}
## Je Pose: Platz in der Schrittfolge (0: die Vorderpfoten heben ab), dann Ruecken, Becken, Kopf.
## Im Sprung kommt bei kleinen Saeugern rund die halbe Schrittlaenge aus der Lende (Fischer u. a. 2002), daher der weite Weg.
const SPRUNG := [
	[0.14, -1.0, 0.7, -0.1],       # gesammelt: Hinterpfoten holen unter dem Bauch auf
	[0.42, 0.1, 0.2, 0.07],        # Abdruck
	[0.62, 1.0, -0.1, 0.05],       # gestreckt im Flug
	[0.84, 0.35, 0.3, -0.08],      # Landung auf den Vorderpfoten
]
const SCHRITT := [
	[0.0, -0.2, 0.1, -0.02],
	[0.25, 0.22, -0.05, 0.03],
	[0.5, -0.2, 0.1, -0.02],
	[0.75, 0.22, -0.05, 0.03],
]

var p: Player
var an := false
var fest := -1                    ## so viel wie "bleib in diesem Zustand", -1: er fuehlt selbst
var zustand := NEUTRAL
var gewicht := PackedFloat32Array([1.0, 0.0, 0.0, 0.0, 0.0])
var schreck := 0.0
var angst := 0.0
var kaelte := 0.0
var neugier := 0.0
var w := RUHE.duplicate()         ## gefederte Werte der Kanaele
var blick := Vector3.ZERO         ## dorthin schaut er von sich aus
var blick_w := 0.0
var neig := 0.0                   ## Kopf schief
var pfote := 0.0                  ## 0..1: eine Vorderpfote ist angehoben
var pfote_k := 0
var ohr_dreh := 0.0
var _art: Dictionary = ART.anzug
var _v := {}
var _pose := 0.0
var _still := 0.0
var _uhr := 0.0
var _blick_t := 0.0
var _schief := 0.0
var _zug := 0.0                   ## Stellung im Atemzug
var _wind := 0.0
var _ding: Node3D
var _funken := 0
var _t := 0.0


func _init(player: Player) -> void:
	p = player
	an = OS.get_cmdline_user_args().has("gemuet")
	p.impact.connect(_stoss)


func einschalten(ja: bool) -> void:
	an = ja and not OS.get_cmdline_user_args().has("ohnegemuet")
	neu(p.figur if p.figur != "" else Figure.wahl())


func neu(id: String) -> void:
	_art = ART.get(id, ART.anzug)
	w = RUHE.duplicate()
	for k: String in KANAL:
		_v[k] = 0.0
	gewicht = PackedFloat32Array([1.0, 0.0, 0.0, 0.0, 0.0])
	zustand = NEUTRAL
	schreck = 0.0
	angst = 0.0
	kaelte = 0.0
	neugier = 0.0
	blick_w = 0.0
	neig = 0.0
	pfote = 0.0
	_still = 0.0
	_pose = 0.0


func _stoss(s: float, _wo: Vector3) -> void:
	if not an:
		return
	erschrecken(s * 0.28)


## Auch von aussen: Knall, Funke, ploetzliches Licht. 1 ist ein voller Schreck.
func erschrecken(s: float) -> void:
	s /= float(_art.mut)
	schreck = clampf(maxf(schreck, s), 0.0, 1.0)
	angst = minf(1.0, angst + s * 0.3)


## Je Bild, vor dem Zeichnen
func schritt(dt: float, funken: int) -> void:
	if not an or dt <= 0.0:
		return
	dt = minf(dt, 0.05)
	_t += dt
	if funken > _funken:
		erschrecken(0.6)
	_funken = funken
	_fuehlen(dt)
	_waehlen(dt)
	_schauen(dt)
	_haltung(dt)


func _fuehlen(dt: float) -> void:
	var frei := p.planted() == 0
	var tempo := p.vel.length()
	_uhr -= dt
	if _uhr <= 0.0:
		_uhr = 0.25
		_wind = Fell._stroemung(p.com)
		_ding = _suchen() if _still > 0.8 else null
	# Schock vergeht schnell, die Angst danach langsam. Fester Halt beruhigt.
	schreck = maxf(0.0, schreck - dt * 0.75)
	angst = maxf(0.0, angst - dt * (0.1 if frei else 0.2))
	var plus := 0.0
	var vn := -p.vel.dot(p.threat_n)
	if vn > 4.5 and p.threat_d / vn < 0.55 and p.landing <= 0.0 or vn > 7.0 and p.threat_d / vn < 0.6:
		plus += 1.4                                  # der Aufprall kommt, und er bekommt sich nicht gedreht
	if frei and p.chest.angular_velocity.length() > 4.0:
		plus += 0.6                                  # er trudelt ohne Halt
	var schiebt := false
	for l in p.limbs:
		schiebt = schiebt or l.state == Player.SHOVE
	if p.gang._stockt > 1.5 and p.narrow > 0.3 and not schiebt and p.held == null and p.grip == null and _wind < 3.0:
		plus += 0.45                                 # er steckt fest
	angst = minf(1.0, angst + plus * dt / float(_art.mut))
	# Ausstroemendes Gas kuehlt aus, Laufen haelt etwas warm
	if _wind > 3.0:
		kaelte = minf(1.0, kaelte + dt * 0.3)
	else:
		kaelte = maxf(0.0, kaelte - dt * (0.12 + 0.03 * minf(tempo, 4.0)))
	var ruhig := not p.has_wish() and tempo < 0.6 and not p.cutting and p.held == null and p.grip == null and not p.relax
	_still = _still + dt if ruhig else 0.0
	var will := _still > float(_art.wach) or _ding != null
	neugier = move_toward(neugier, 1.0 if will and ruhig else 0.0, dt * (0.8 if will and ruhig else 2.5))


## Das naechste lose Teil vor ihm, das er noch erreichen koennte
func _suchen() -> Node3D:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = 3.0
	q.shape = s
	q.transform = Transform3D(Basis.IDENTITY, p.chest.global_position)
	q.collision_mask = Player.LAYER_ITEM
	var best: Node3D = null
	var weit := 9.0
	for h in p.get_world_3d().direct_space_state.intersect_shape(q, 12):
		var n := h.collider as Node3D
		if n == null or n == p.held:
			continue
		var hin := n.global_position - p.chest.global_position
		if hin.length() < weit and hin.normalized().dot(-p.chest.global_basis.z) > 0.1:
			weit = hin.length()
			best = n
	return best


func _waehlen(dt: float) -> void:
	if fest >= 0:
		zustand = fest
	elif schreck > (0.12 if zustand == SCHOCKIERT else 0.3):
		zustand = SCHOCKIERT
	elif angst > (0.25 if zustand == PANIK else 0.6):
		zustand = PANIK
	elif kaelte > (0.25 if zustand == FRIEREND else 0.5):
		zustand = FRIEREND
	elif neugier > (0.2 if zustand == NEUGIERIG else 0.6):
		zustand = NEUGIERIG
	else:
		zustand = NEUTRAL
	for k in gewicht.size():
		var ziel := 1.0 if k == zustand else 0.0
		var rasch := 14.0 if zustand == SCHOCKIERT else (6.0 if zustand == PANIK else 2.2)
		gewicht[k] = move_toward(gewicht[k], ziel, dt * rasch)


func _schauen(dt: float) -> void:
	_blick_t -= dt
	var vorn := -p.view.z
	var kopf := p.chest.global_position
	var will := 0.0
	match zustand:
		PANIK: # der Blick springt
			will = 0.75
			if _blick_t <= 0.0:
				_blick_t = randf_range(0.22, 0.5)
				blick = kopf + (vorn + p.view.x * randf_range(-1.1, 1.1) + p.view.y * randf_range(-0.5, 0.6)) * 5.0
		NEUGIERIG:
			will = 0.85
			if _blick_t <= 0.0:
				_blick_t = randf_range(0.9, 2.4)
				_schief = randf_range(-1.0, 1.0) * float(_art.neig)
				ohr_dreh = randf_range(-0.35, 0.35)
				if randf() < 0.45:
					pfote_k = randi() % 2
					pfote = maxf(pfote, 0.01)
				blick = kopf + (vorn + p.view.x * randf_range(-0.7, 0.7) + p.view.y * randf_range(-0.35, 0.35)) * 5.0
			if is_instance_valid(_ding):
				blick = _ding.global_position
	if zustand != NEUGIERIG:
		_schief = 0.0
		ohr_dreh = 0.0
	blick_w = move_toward(blick_w, will, dt * (7.0 if will > blick_w else 2.5))
	neig = lerpf(neig, _schief, 1.0 - exp(-7.0 * dt))
	# Pfote anheben: nur im Stand, und nur wenn genug andere stehen
	var darf := zustand == NEUGIERIG and pfote > 0.0 and _blick_t > 0.3 and p.planted() >= 3 and p.limbs[pfote_k].state == Player.PLANT
	pfote = move_toward(pfote, 1.0 if darf else 0.0, dt * (4.5 if darf else 6.0))


## Die Schluesselpose an dieser Stelle der Schrittfolge: Ruecken, Becken, Kopf
static func pose(folge: Array, takt: float) -> Vector3:
	var n := folge.size()
	for k in n:
		var a: Array = folge[k]
		var b: Array = folge[(k + 1) % n]
		var lang := fposmod(float(b[0]) - float(a[0]), 1.0)
		var u := fposmod(takt - float(a[0]), 1.0)
		if u < lang:
			u = smoothstep(0.0, 1.0, u / lang)
			return Vector3(a[1], a[2], a[3]).lerp(Vector3(b[1], b[2], b[3]), u)
	return Vector3.ZERO


func _haltung(dt: float) -> void:
	var g := p.gang
	var tempo := smoothstep(0.5, 2.0, p.vel.length())
	_pose = move_toward(_pose, tempo if g.an and g.fuehrt() else 0.0, dt * 4.0)
	var vor := 2.0 * float(_art.daempf) / (float(_art.feder) * TAU * maxf(g.periode, 0.25)) # so weit hinkt die Feder nach
	var ps := pose(SPRUNG if g._schnell else SCHRITT, g.takt + vor) * _pose * float(_art.pose)
	var laeuft := 1.0 - 0.55 * tempo             # im Lauf zeigt der Koerper den Gang, das Gemuet sitzt vor allem im Kopf
	var f := float(_art.feder) * TAU
	var z := float(_art.daempf)
	for k: String in KANAL:
		var ziel: float = RUHE[k]
		for s in range(1, 5):
			if gewicht[s] > 0.0:
				var h: Dictionary = HALTUNG[s]
				var eigen: Dictionary = _art.eigen.get(s, {})
				ziel += (float(eigen.get(k, h.get(k, RUHE[k]))) - float(RUHE[k])) * gewicht[s]
		match k:
			"streck":
				# die Beine selbst geben den Ruecken weiter mit vor, die Pose macht daraus eine klare Haltung
				ziel = ziel * laeuft + lerpf(g.streck if g.an else 0.0, ps.x, 0.7 * _pose)
			"heben": ziel = ziel * laeuft + ps.y
			"nick": ziel += ps.z
			"eng": ziel *= laeuft
		var ff := f * (1.6 if zustand == SCHOCKIERT else 1.0)
		_v[k] = (_v[k] + (ziel - w[k]) * ff * ff * dt) / (1.0 + 2.0 * z * ff * dt + ff * ff * dt * dt)
		w[k] += _v[k] * dt
	_zug = fposmod(_zug + dt * maxf(0.05, w.atem), 1.0)


## Atem: so viel dicker ist der Bauch gerade
func bauch() -> float:
	return 1.0 + sin(_zug * TAU) * float(w.hub)


## Zittern kommt in Schueben. Drehung in rad, klein.
func zittern(k: int) -> Vector3:
	var s: float = maxf(0.0, w.zittern) * (0.45 + 0.55 * smoothstep(-0.2, 0.6, sin(_t * 1.7) + 0.5 * sin(_t * 2.9)))
	if s < 0.01:
		return Vector3.ZERO
	var x := _t * TAU * 10.5 + k * 1.9
	return Vector3(sin(x), sin(x * 0.83 + 1.0), sin(x * 1.17 + 2.0)) * 0.014 * s

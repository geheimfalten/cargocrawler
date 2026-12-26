extends Node3D
## Der sichtbare Rucksack: Netze aus models/rucksack.gd, je Figur ein eigener. Hier bewegt sich nur, was man sieht.
## Koerper, Gewicht und Inhalt fuehrt rucksack.gd.
## - Der Sack wippt nach, je voller, desto traeger. Er wird mit jedem Teil dicker.
## - Der Deckel klappt auf, schlaegt zu und huepft bei Stoessen.
## - Riemen und Anhaenger sind Pendel: Sie schleppen nach, haengen im Sog und legen sich auf den Ruecken.
## - stopfen(): Eine Pfote fuehrt das Teil ueber die Schulter in die Oeffnung und klopft den Deckel zu.

const MASSE := {"marder": Vector3(0.30, 0.17, 0.38), "pip": Vector3(0.21, 0.13, 0.26), "mokka": Vector3(0.24, 0.13, 0.23)}
const SATZ := {"jung": "pip", "schneckenkatze": "mokka"}   ## Figur -> Rucksack, alle anderen tragen den des Marders
const SCHRITT := 1.0 / 120.0
const OFFEN := {"marder": 1.95, "pip": 1.95, "mokka": 2.75} ## rad. Mokkas Deckel muss am Schneckenhaus vorbei
const HINTEN := {"mokka": 0.03}       ## m: so weit rueckt der Sack vom Haus ab

## Ein Punkt an einer Schnur, mit Feder zur Ruhelage. Rechnet in Weltkoordinaten, darum schleppt er von selbst nach.
class Pendel:
	var an := Vector3.ZERO            ## Aufhaengung, im Sack
	var ruhe := Vector3.BACK          ## Richtung in Ruhe, im Sack
	var lang := 0.15
	var k := 40.0                     ## Feder
	var c := 3.0                      ## Daempfung
	var pos := Vector3.INF
	var v := Vector3.ZERO
	var alt := Vector3.ZERO           ## Aufhaengung im letzten Schritt

	func schritt(x: Transform3D, feld: Vector3, dt: float) -> void:
		var a := x * an
		var ziel := a + (x.basis * ruhe).normalized() * lang
		if pos == Vector3.INF or pos.distance_to(a) > lang + 0.8:
			pos = ziel
			v = Vector3.ZERO
			alt = a
		var av := (a - alt) / dt
		alt = a
		v += ((ziel - pos) * k - (v - av) * c + feld) * dt
		pos += v * dt
		var d := pos - a
		var r := d.length()
		if r > 0.0001: # die Schnur ist immer straff
			var n := d / r
			pos = a + n * lang
			v -= n * (v - av).dot(n)

	func richtung() -> Vector3:
		return (pos - alt).normalized()

static var _netze := {}

var p: Player
var view: PlayerView
var last := 0.0                       ## Gewicht des Beutels gegen das der Figur
var fuelle := 0.0                     ## 0 leer, 1 voll
var offen := false                    ## Beutel ist zum Hineinschauen geoeffnet
var satz := ""
var _teil := {}                       ## Name -> MeshInstance3D
var _mass := Vector3.ONE
var _sack := Pendel.new()
var _riemen: Array[Pendel] = [Pendel.new(), Pendel.new()]
var _haken := Pendel.new()
var _dick := 0.72
var _dick_v := 0.0
var _auf := 0.0                       ## Winkel des Deckels
var _auf_v := 0.0
var _v_alt := Vector3.ZERO
var _rest := 0.0
var _stoff: Material
var _x := Transform3D.IDENTITY        ## Sack, Achsen wie am Koerper
# Das Teil, das gerade eingesteckt wird
var _ding: Loot
var _t := 1.0
var _dauer := 1.0
var _von := Vector3.ZERO              ## in der Brust
var _dreh := Basis.IDENTITY
var _laengs := Basis.IDENTITY
var _fertig: Callable
var _pfote := 0


func _init(player: Player, v: PlayerView) -> void:
	p = player
	view = v
	process_priority = -1 # vor dem Zeichnen der Figur, damit die Pfote stimmt
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stoff = Look.variant(1.0)
	for n: String in ["sack", "klappe", "riemen0", "riemen1", "anhaenger", "gurt"]:
		var m := MeshInstance3D.new()
		m.material_override = _stoff
		add_child(m)
		_teil[n] = m


static func da() -> bool:
	return ResourceLoader.exists("res://models/rucksack.gd")


static func _netz(id: String) -> Mesh:
	if not _netze.has(id):
		_netze[id] = ((load("res://models/rucksack.gd") as GDScript).call("build", id) as MeshKit).commit()
	return _netze[id]


## Passenden Satz anziehen, auch nach einem Figurwechsel.
func _anziehen() -> void:
	var id := p.figur if p.figur != "" else Figure.wahl()
	var neu: String = SATZ.get(id, "marder")
	if neu == satz:
		return
	satz = neu
	_mass = MASSE[satz]
	for n: String in _teil:
		if n == "gestell":
			continue
		(_teil[n] as MeshInstance3D).mesh = _netz("%s_%s" % [satz, n.trim_suffix("0").trim_suffix("1")])
	_sack.an = Vector3(0, -_mass.y * 0.5, 0)
	_sack.ruhe = Vector3.UP
	_sack.lang = _mass.y
	for k in 2:
		var q := _riemen[k]
		q.an = Vector3((k * 2 - 1) * _mass.x * 0.36, -_mass.y * 0.32, _mass.z * 0.47)
		q.ruhe = Vector3((k * 2 - 1) * 0.12, -0.1, 1.0).normalized()
		q.lang = 0.17 if satz == "marder" else 0.12
		q.k = 26.0
		q.c = 2.2
	_haken.an = Vector3(_mass.x * 0.52, _mass.y * 0.1, _mass.z * 0.1)
	_haken.ruhe = Vector3(0.15, -0.35, 1.0).normalized()
	_haken.lang = 0.13 if satz == "marder" else 0.1
	_haken.k = 12.0
	_haken.c = 1.1


## Gekauftes Tragegestell: Der Sack sitzt darin.
func _gestell() -> void:
	if _teil.has("gestell") or not Ausruestung.hat.has("tragegestell") or not ResourceLoader.exists("res://assets/meshes/au_tragegestell.res"):
		return
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/au_tragegestell.res")
	add_child(m)
	_teil["gestell"] = m


func zeigen(an: bool) -> void:
	visible = an
	if not an:
		_abbrechen()


## Jeden Tick vom Rucksack: wo er sitzt, wie voll und wie schwer er ist.
func stand(getragen: bool, voll: float, gewicht: float, auf: bool, umriss: Material) -> void:
	fuelle = voll
	last = gewicht
	offen = auf
	(_teil.gurt as MeshInstance3D).visible = getragen
	_gestell()
	var m: Material = view.skin if getragen and view and view.skin else _stoff
	for n: String in _teil:
		(_teil[n] as MeshInstance3D).material_override = m
		(_teil[n] as MeshInstance3D).material_overlay = umriss


## x: Beutelkoerper. Er liegt gekippt, die Oeffnung zeigt bei ihm nach oben.
func folgen(x: Transform3D, dt: float) -> void:
	_anziehen()
	var vor := _x
	_x = Transform3D(x.basis.orthonormalized() * Basis(Vector3.RIGHT, PI * 0.5), x.origin)
	_x.origin += _x.basis.z * float(HINTEN.get(satz, 0.0))
	if vor.origin.distance_to(_x.origin) > 1.0: # versetzt
		vor = _x
	dt = minf(dt, 0.1)
	_rest += dt
	var zahl := int(_rest / SCHRITT)
	_rest -= zahl * SCHRITT
	var jetzt := _x
	var feld := Forces.accel_at(_x.origin)
	# schwerer heisst traeger: weicher aufgehaengt und laenger im Nachschwingen
	_sack.k = 520.0 / (1.0 + 3.0 * last)
	_sack.c = 22.0 / (1.0 + 1.6 * last)
	var weite := lerpf(0.72, 1.22, fuelle)
	var deckel: float = OFFEN[satz] if offen or _ding and _t > 0.08 and _t < 0.8 else 0.16 * smoothstep(0.7, 1.0, fuelle)
	for i in zahl: # der Koerper wandert zwischen zwei Bildern mit, sonst bekommen die Pendel lauter kleine Schlaege
		_x = vor.interpolate_with(jetzt, float(i + 1) / zahl)
		_sack.schritt(_x, feld, SCHRITT)
		for q in _riemen:
			q.schritt(_x, feld, SCHRITT)
			_auflegen(q)
		_haken.schritt(_x, feld, SCHRITT)
		_auflegen(_haken)
		_dick_v += ((weite - _dick) * 260.0 - _dick_v * 17.0) * SCHRITT
		_dick += _dick_v * SCHRITT
		# Stoss vom Ruecken weg: Der Deckel bleibt zurueck und huepft
		var ruck := (_sack.v - _v_alt) / SCHRITT
		_v_alt = _sack.v
		var hub := clampf(-ruck.dot(_x.basis.z) * 0.5 - ruck.dot(_x.basis.y), -60.0, 60.0)
		_auf_v += ((deckel - _auf) * (700.0 if deckel < 1.0 and _t < 1.0 else 130.0) - _auf_v * (34.0 if deckel < 1.0 and _t < 1.0 else 12.0) + hub * (1.0 - 0.6 * fuelle)) * SCHRITT
		_auf += _auf_v * SCHRITT
		if _auf < 0.0:
			_auf = 0.0
			_auf_v = absf(_auf_v) * 0.25
		_auf = minf(_auf, OFFEN[satz] + 0.25)
	_x = jetzt
	_zeichnen()


## Was haengt, faellt nicht durch den Ruecken.
func _auflegen(q: Pendel) -> void:
	var l := _x.affine_inverse() * q.pos
	var tief := -_mass.y * 0.5 + 0.012
	if l.y < tief:
		l.y = tief
		q.pos = _x * l
		q.v -= _x.basis.y * minf(0.0, q.v.dot(_x.basis.y))


func _zeichnen() -> void:
	var hoch := _x.basis.inverse() * _sack.richtung()
	var kipp := Basis(Quaternion(Vector3.UP, Vector3.UP.slerp(hoch, 0.55).normalized()))
	var g := Vector3(1.0 + (_dick - 1.0) * 0.18, _dick, 1.0)
	var fuss := Vector3(0, -_mass.y * 0.5, 0)
	var s := _x * Transform3D(kipp, fuss) # gekippt wird um die Rueckenplatte
	(_teil.sack as MeshInstance3D).global_transform = s * Transform3D(Basis.from_scale(g), Vector3(0, _mass.y * 0.5 * _dick, 0))
	(_teil.klappe as MeshInstance3D).global_transform = s * Transform3D(Basis(Vector3.RIGHT, _auf), Vector3(0, _mass.y * _dick, -_mass.z * 0.5))
	if _teil.has("gestell"): # sein Oben zeigt zum Kopf, die Gurte zum Ruecken
		(_teil.gestell as MeshInstance3D).global_transform = _x * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 0.74 * _mass.z / 0.38), Vector3(0, -0.01, 0.02))
	for k in 2:
		_haengen(_teil["riemen%d" % k], _riemen[k])
	_haengen(_teil.anhaenger, _haken)
	if (_teil.gurt as MeshInstance3D).visible:
		(_teil.gurt as MeshInstance3D).global_transform = (p.pelvis if satz == "mokka" else p.chest).get_global_transform_interpolated()


func _haengen(m: MeshInstance3D, q: Pendel) -> void:
	var z := q.richtung()
	var y := _x.basis.y
	if absf(z.dot(y)) > 0.95:
		y = -_x.basis.z
	var x := y.cross(z).normalized()
	m.global_transform = Transform3D(Basis(x, z.cross(x), z), _x * q.an)


# --- Einstecken ------------------------------------------------------------------------------------------

## Das Teil in die Oeffnung fuehren. fertig wird gerufen, sobald es darin verschwunden ist.
func stopfen(l: Loot, fertig: Callable) -> void:
	_abbrechen()
	_ding = l
	_fertig = fertig
	_t = 0.0
	# Schweres dauert: von einer halben bis gut einer Sekunde, gemessen am eigenen Gewicht
	_dauer = lerpf(0.65, 1.3, clampf(l.kg / (p.bau.kg * 0.15), 0.0, 1.0))
	var b := p.chest.global_transform.affine_inverse() * l.global_transform
	_von = b.origin
	_dreh = b.basis.orthonormalized()
	# laengs hinein, die flache Seite nach oben
	var g := l.mesh_i.mesh.get_aabb().size
	var achsen := [0, 1, 2]
	achsen.sort_custom(func(i: int, k: int) -> bool: return g[i] < g[k])
	var s := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	s[achsen[0]] = Vector3.UP
	s[achsen[1]] = Vector3.RIGHT
	s[achsen[2]] = Vector3.BACK
	_laengs = Basis(s[0], s[1], s[2])
	if _laengs.determinant() < 0.0:
		s[achsen[1]] = Vector3.LEFT
		_laengs = Basis(s[0], s[1], s[2])
	_pfote = 0 # rechts sitzt der Schneider
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Herausnehmen: Deckel auf, die Pfote kommt von dort.
func herausholen() -> void:
	_auf_v = 14.0
	_dick_v -= 2.0


func _abbrechen() -> void:
	if _ding:
		_weg()
	if view:
		view.geste_k = -1


func _weg() -> void:
	var l := _ding
	_ding = null
	if is_instance_valid(l):
		l.mesh_i.scale = Vector3.ONE
		l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
		_dick_v += clampf(1.2 + l.kg * 0.35, 1.2, 4.0) # der Sack beult aus und federt
		_sack.v -= _x.basis.z * -minf(0.5 + l.kg * 0.12, 1.6)
		if _fertig.is_valid():
			_fertig.call(l)


func bewegt() -> bool:
	return _ding != null


func fuehren(dt: float) -> void:
	if view == null or _t >= 1.0 or _ding == null and view.geste_k < 0:
		return
	if _ding and not is_instance_valid(_ding):
		_ding = null
	_t += dt / _dauer
	var c := p.chest.get_global_transform_interpolated()
	var hin := c.affine_inverse() * _x
	var seite := -1.0 if _pfote == 0 else 1.0
	var dick := _mass.y * _dick - _mass.y * 0.5
	var bau := p.bau
	var a := Vector3(seite * (maxf(bau.brust.x, bau.schulter.x) + 0.13 * bau.dicke), hin.origin.y * 0.55, minf(hin.origin.z - _mass.z * 0.5, 0.0))
	var b := hin * Vector3(seite * _mass.x * 0.15, dick + 0.05, -_mass.z * 0.5 - 0.07)
	if satz == "mokka": # am Haus vorbei von der Seite
		b = hin * Vector3(seite * (_mass.x * 0.5 + 0.05), dick * 0.5, -_mass.z * 0.5 - 0.02)
	var rein := hin * Vector3(0, 0, -_mass.z * 0.5 + 0.1)
	var klopf := hin * Vector3(seite * _mass.x * 0.1, dick + 0.03, -_mass.z * 0.42)
	var at := a
	var klein := 1.0
	if _t < 0.35:
		var u := smoothstep(0.0, 1.0, _t / 0.35)
		at = _von.lerp(a, u)
	elif _t < 0.62:
		var u := smoothstep(0.0, 1.0, (_t - 0.35) / 0.27)
		at = a.lerp(b, u) + Vector3(0, sin(u * PI) * 0.05, 0)
	elif _t < 0.8:
		var u := (_t - 0.62) / 0.18
		u *= u
		at = b.lerp(rein, u)
		klein = lerpf(1.0, 0.45, u)
	else: # zweimal auf den Deckel klopfen
		at = klopf + Vector3(0, absf(cos((_t - 0.8) / 0.2 * PI * 1.5)) * 0.045, 0)
	if _ding:
		if _t >= 0.8:
			_weg()
		else:
			var w := c * Transform3D(_dreh.slerp((hin.basis.orthonormalized() * _laengs).orthonormalized(), smoothstep(0.05, 0.5, _t)), at)
			_ding.global_transform = w
			_ding.mesh_i.scale = Vector3.ONE * klein
	# Die Pfote fasst das Teil von der Schulter aus gesehen vorn an
	var griff := at
	if _ding:
		var s := p.limbs[_pfote].anchor
		griff = at + (s - at).normalized() * minf(_ding.size * 0.45 * klein, 0.16)
	view.geste_k = _pfote if _t < 1.0 else -1
	view.geste_p = c * griff
	view.geste_w = smoothstep(0.0, 0.14, _t) * (1.0 - smoothstep(0.88, 1.0, _t))
	view.geste_greift = _ding != null

extends Node3D
## Der sichtbare Rucksack: Netze aus models/rucksack.gd, je Figur ein eigener. Hier bewegt sich nur, was man sieht.
## Koerper, Gewicht und Inhalt fuehrt rucksack.gd.
## - Der Sack wippt nach, je voller, desto traeger. Er wird mit jedem Teil dicker.
## - Der Deckel klappt auf, schlaegt zu und huepft bei Stoessen.
## - Riemen und Anhaenger sind Pendel: Sie schleppen nach, haengen im Sog und legen sich auf den Ruecken.
## - stopfen() und herausholen(): Die linke Pfote fuehrt das Teil aussen herum zur Oeffnung oder von dort nach vorn.
##   Die Bewegung selbst rechnet stopfgeste.gd, hier wird sie nur gestartet, abgebrochen und auf Pfote, Teil und Deckel gelegt.

const MASSE := {"marder": Vector3(0.30, 0.17, 0.38), "pip": Vector3(0.21, 0.13, 0.26), "mokka": Vector3(0.24, 0.13, 0.23)}
const SATZ := {"jung": "pip", "schneckenkatze": "mokka"}   ## Figur -> Rucksack, alle anderen tragen den des Marders
const Geste := preload("res://player/stopfgeste.gd")
const KOPF := {"marder": Vector3(0, 0.062, -0.374), "pip": Vector3(0, 0.040, -0.258), "mokka": Vector3(0, 0.038, -0.265)}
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
# Das Teil, das gerade hinein- oder herauswandert
var _ding: Loot
var _raus := false
var _t := 1.0
var _dauer := 1.0
var _geste: Geste
var _stand := {}                      ## Haltung in diesem Bild
var _rest_w := 1.0                    ## faellt auf 0, wenn die Pfote mittendrin etwas anderes greift
var _mitte := Transform3D.IDENTITY    ## Mitte des Netzes im Teil
var _netz_ruhe := Transform3D.IDENTITY
var _fertig: Callable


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
	var am := _t < 1.0 and _stand.size() > 0
	var weite := lerpf(0.72, 1.22, fuelle) - (0.13 * float(_stand.druck) if am else 0.0)
	var deckel: float = 0.16 * smoothstep(0.7, 1.0, fuelle)
	if offen:
		deckel = OFFEN[satz]
	elif am:
		deckel = maxf(deckel, _stand.deckel)
	var zieh := 2400.0 if am and not offen else 130.0
	var zaeh := 88.0 if am and not offen else 12.0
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
		_auf_v += ((deckel - _auf) * zieh - _auf_v * zaeh + hub * (1.0 - 0.6 * fuelle)) * SCHRITT
		_auf += _auf_v * SCHRITT
		if _auf < 0.0:
			_auf = 0.0
			_auf_v = absf(_auf_v) * 0.25
		_auf = minf(_auf, maxf(OFFEN[satz], 2.75) + 0.2)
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


## Grundplatte des Sacks samt Schwanken, gekippt wird um die Rueckenplatte
func _platte() -> Transform3D:
	var hoch := _x.basis.inverse() * _sack.richtung()
	return _x * Transform3D(Basis(Quaternion(Vector3.UP, Vector3.UP.slerp(hoch, 0.55).normalized())), Vector3(0, -_mass.y * 0.5, 0))


func _zeichnen() -> void:
	var g := Vector3(1.0 + (_dick - 1.0) * 0.18, _dick, 1.0)
	var s := _platte()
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


# --- Einstecken und herausholen --------------------------------------------------------------------------

## Das Teil in die Oeffnung fuehren. fertig wird gerufen, sobald es darin verschwunden ist.
func stopfen(l: Loot, fertig: Callable) -> void:
	_abbrechen()
	_fertig = fertig
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_beginnen(l, false)


## Das Teil haelt die Figur schon, es wiegt und stoesst ab sofort vor der Brust. Nur sein Bild kommt noch aus dem Sack.
func herausholen(l: Loot) -> void:
	_abbrechen()
	_fertig = Callable()
	l.mesh_i.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_beginnen(l, true)


func _beginnen(l: Loot, raus: bool) -> void:
	_ding = l
	_raus = raus
	_t = 0.0
	_rest_w = 1.0
	_netz_ruhe = l.mesh_i.transform
	var b := l.mesh_i.mesh.get_aabb()
	_mitte = _netz_ruhe * Transform3D(Basis.IDENTITY, b.get_center())
	var c := p.chest.get_global_transform_interpolated().orthonormalized()
	var pfote: MeshInstance3D = view._seg[0][2]
	var bau := p.bau
	var li := p.limbs[0]
	var teil := c.affine_inverse() * l.global_transform * _mitte
	_geste = Geste.new()
	_geste.beginnen({"figur": satz, "raus": raus, "schulter": li.anchor, "ober": li.l1, "unter": li.l2, "hals": bau.hals, "kopf": KOPF[satz], "kopf_r": bau.kopf_r,
		"brust": (view._m.chest.mesh as Mesh).get_aabb(), "halt": p._halt_ort(p.hands_needed() == 2), "last": clampf(l.kg / (bau.kg * 0.15), 0.0, 1.0), "hoehe": _mass.y,
		"teil": teil.orthonormalized(), "teil_mass": b.size * _netz_ruhe.basis.get_scale(), "griff": c.affine_inverse() * pfote.global_position, "griff_b": (c.basis.inverse() * pfote.global_basis).orthonormalized()})
	_dauer = _geste.dauer()
	_stand = {}


func _abbrechen() -> void:
	if _ding:
		_weg()
	_t = 1.0
	_stand = {}
	if view:
		view.geste_k = -1


## Das Teil ist angekommen: im Sack verstaut oder in der Pfote.
func _weg() -> void:
	var l := _ding
	_ding = null
	if not is_instance_valid(l):
		return
	l.mesh_i.transform = _netz_ruhe
	l.mesh_i.visible = true
	if _raus:
		l.mesh_i.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
		l.mesh_i.reset_physics_interpolation()
		return
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	_dick_v += clampf(0.8 + l.kg * 0.35, 0.8, 4.0) # der Sack beult aus und federt
	_sack.v += _x.basis.z * minf(0.3 + l.kg * 0.12, 1.4)
	if _fertig.is_valid():
		_fertig.call(l)


func bewegt() -> bool:
	return _ding != null


func laeuft() -> bool:
	return _t < 1.0


func fuehren(dt: float) -> void:
	if view == null or _t >= 1.0:
		return
	if _ding and not is_instance_valid(_ding):
		_ding = null
	if _raus and (_ding == null or p.held != _ding): # fallen gelassen, geworfen oder zerschnitten
		_abbrechen()
		return
	_t = minf(_t + dt / _dauer, 1.0)
	var c := p.chest.get_global_transform_interpolated().orthonormalized()
	var platte := c.affine_inverse() * _platte() * Transform3D(Basis.IDENTITY, Vector3(0, _mass.y * 0.5, 0))
	var vorher := _stand
	_stand = _geste.stand(_t, platte.orthonormalized(), Vector3(_mass.x, _mass.y * _dick, _mass.z))
	Geste.nachziehen(vorher, _stand, dt)
	_stand.raus = _raus
	_stand.ohr = 0.0
	if satz == "pip": # grosser Kopf, grosse Ohren: Er schaut kurz hin, dann macht er dem Arm Platz und legt das linke Ohr an
		var platz := smoothstep(0.08, 0.24, _t) * (1.0 - smoothstep(0.70, 0.9, _t))
		_stand.blick = (_stand.blick as Vector3).lerp(Vector3(0.75, -0.25, -0.95), platz)
		_stand.blick_w = maxf(_stand.blick_w, platz)
		_stand.ohr = platz
	if not _raus and p.held: # die Pfote hat schon das naechste Teil: Das Halten geht vor
		_rest_w = move_toward(_rest_w, 0.0, dt / 0.12)
	var w: float = _stand.w * _rest_w
	if _raus: # zum Schluss uebernimmt das Halten
		w *= 1.0 - smoothstep(0.86, 1.0, _t)
	if _ding:
		var bild := c * (_stand.teil as Transform3D) * _mitte.affine_inverse()
		if _raus:
			_ding.mesh_i.global_transform = _ding.get_global_transform_interpolated().interpolate_with(bild, w) * _netz_ruhe
			_ding.mesh_i.visible = not _stand.drin
		elif _stand.drin:
			_weg()
		else:
			_ding.global_transform = bild
	view.geste = _stand
	view.geste_w = w
	view.geste_k = 0
	if _t >= 1.0:
		_abbrechen()

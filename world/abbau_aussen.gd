extends Node

## Außenanlagen und gemeinsamer Erzbestand.
## Zustand und Messpunkte werden über teile mit dem Leitstand geteilt.

signal verkauft(cr: int)

const ERZE := {
	"eisen": ["Eisenerz", 30.0, 45],
	"nickel": ["Nickelerz", 26.0, 80],
	"eis": ["Wassereis", 12.0, 20],
	"kristall": ["Kristall", 9.0, 160],
	"strahl": ["Strahlendes Erz", 22.0, 240],
}

const MAX_ERZ := 40
const MAX_PUNKTE := 3000
const MAX_SPUR := 40

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _tick := 0
var _zeit := 0.0
var _rng := RandomNumberGenerator.new()
var _loot: Array[Loot] = []
var _brocken: Array[Loot] = []
var _waage: Array[Loot] = []
var _meldung := 0.0
var _solid := {}

var _bohrstart := Transform3D.IDENTITY
var _bohrwinkel := 0.0
var _vorschub := 0.0
var _auswurf := 0.0
var _heiss := 0.0
var _kuehlen := 0.0
var _stoss := 0.0

var _felder: Array[Forces] = []
var _ringstoff: Array[ShaderMaterial] = []
var _rohr := Transform3D.IDENTITY
var _ringe_aktiv := 0
var _zug := 0

var _lidarwinkel := 0.0
var _lidarindex := 0
var _punkte: MultiMesh
var _messung: Array[Dictionary] = []
var _punktindex := 0
var _scanlicht: Dictionary = {}

var _mastweg := 0.0
var _rotlicht: OmniLight3D

var _runde := 0.0
var _fahrt := 0.0
var _spur: Array[MeshInstance3D] = []
var _spurort := Vector3.INF
var _fracht: Array[Loot] = []
var _ziel: Loot
var _laden := 0.0
var _abgabe := 0.0
var _heim := false
var _greifstart := Vector3.ZERO
var _ausweichen := 0.0
var _weichseite := 1.0
var _roverrichtung := Vector3.FORWARD


func _ready() -> void:
	_rng.seed = 738219

	teile["aussen"] = self
	teile["messpunkte"] = _messung
	teile["erzbestand"] = _brocken
	teile["korb_kg"] = 0.0
	teile["korb_wert"] = 0
	teile["korb_arten"] = {}
	teile["mast_oben"] = false
	teile["bohrer_status"] = "Aus"
	teile["rover_ladung"] = 0

	var g := _teil("gestaenge")
	if g:
		_bohrstart = g.global_transform

	var arm := _teil("fraesarm")
	if arm and arm.has_signal("gefraest"):
		arm.connect("gefraest", _gefraest)

	var sorten: Array[String] = ["eisen", "nickel", "strahl"]
	var adern: Array = teile.get("adern", [])

	for i: int in adern.size():
		if _heil(adern[i]):
			var a: Node3D = adern[i]
			a.set_meta("erzart", sorten[i % sorten.size()])

	_tunnel_start()
	_lidar_start()
	_mast_start()

	var rover := _teil("rover")
	var fels := _teil("fels")
	if rover and fels:
		var d := rover.global_position - fels.global_position
		_runde = atan2(d.z, d.x)
		_roverrichtung = -rover.global_basis.z

	_loot_suchen()


func _heil(n: Variant) -> bool:
	return is_instance_valid(n) and not (n as Node).is_queued_for_deletion()


func _teil(key: String) -> Node3D:
	var n: Variant = teile.get(key)
	return n as Node3D if _heil(n) else null


func _an(key: String) -> bool:
	if not is_instance_valid(werk):
		return false
	var g: Netz.Geraet = werk.geraete.get(key)
	return g != null and g.laeuft and Netz.heil(g.node)


func _pfote(l: Loot) -> bool:
	return is_instance_valid(level.player) and level.player.held == l


func _stellen(n: Node3D, xf: Transform3D) -> void:
	if not _heil(n):
		return

	n.global_transform = xf
	var id := n.get_instance_id()
	var s: Cutter.Solid = _solid.get(id)

	if s == null and is_instance_valid(level.cutter):
		for q: Cutter.Solid in level.cutter.fixed:
			if q.node == n:
				s = q
				_solid[id] = q
				break

	if s != null and is_instance_valid(s.mi) and s.mi.mesh != null:
		s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


func _loot_suchen() -> void:
	_loot.clear()

	for l: Loot in Loot.all:
		if _heil(l) and l.is_inside_tree():
			_loot.push_back(l)

	teile["abbau_loot"] = _loot

	for i: int in range(_brocken.size() - 1, -1, -1):
		if not _heil(_brocken[i]):
			_brocken.remove_at(i)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level) or not is_instance_valid(werk):
		return

	_tick += 1
	_zeit += dt
	_meldung = maxf(0.0, _meldung - dt)

	if _tick % 6 == 0:
		_loot_suchen()

	_bohrer(dt)
	_tunnel(dt)
	_korb(dt)
	_lidar(dt)
	_mast(dt)
	_rover(dt)
	_schleim(dt)


# --------------------------------------------------------------------
# Erz
# --------------------------------------------------------------------

func _erzart(ort: Vector3) -> String:
	var klein := 1.65
	var art := ""

	for a: Variant in teile.get("adern", []):
		if not _heil(a):
			continue

		var n := a as Node3D
		var d := n.global_position.distance_to(ort)
		if d < klein:
			klein = d
			art = String(n.get_meta("erzart", "eisen"))

	if not art.is_empty():
		return art

	var w := _rng.randf()
	if w < 0.56:
		return "gestein"
	if w < 0.74:
		return "eisen"
	if w < 0.84:
		return "nickel"
	if w < 0.93:
		return "eis"
	if w < 0.985:
		return "kristall"
	return "strahl"


func _platz_frei() -> bool:
	for i: int in range(_brocken.size() - 1, -1, -1):
		if not _heil(_brocken[i]):
			_brocken.remove_at(i)

	if _brocken.size() < MAX_ERZ:
		return true

	var bezug := Vector3.ZERO
	var fels := _teil("fels")

	if fels:
		bezug = fels.global_position

	if is_instance_valid(level.player) and is_instance_valid(level.player.chest):
		bezug = level.player.chest.global_position

	for l: Loot in _brocken:
		if not _heil(l) or l.has_meta("erz_behalten") or _pfote(l):
			continue
		if l.global_position.distance_to(bezug) > 25.0:
			_brocken.erase(l)
			l.queue_free()
			return true
		break

	if _meldung <= 0.0:
		_meldung = 5.0
		werk.gemeldet.emit("Zu viel loses Erz: erst abtransportieren")

	return false


func erz(ort: Vector3, richtung: Vector3, art := "") -> Loot:
	if not _platz_frei():
		return null

	if art.is_empty():
		art = _erzart(ort)

	art = art.trim_prefix("ab_erz_")

	var l: Loot
	if ERZE.has(art):
		var q: Array = ERZE[art]
		l = Loot.make(
			"ab_erz_" + art, q[0], float(q[1]), int(q[2]),
			"Für den Sammelkorb."
		)
	else:
		art = "gestein"
		l = Loot.make(
			"splitter_%d" % _rng.randi_range(1, 4),
			"Taubes Gestein", 8.0, 3,
			"Geringer Erzanteil."
		)

	l.set_meta("erz", art)
	l.set_meta("erz_zeit", _zeit)
	l.transform = Transform3D(
		Basis.from_euler(Vector3(
			_rng.randf(), _rng.randf(), _rng.randf()
		) * TAU),
		level.to_local(ort)
	)
	level.add_child(l)

	l.linear_velocity = richtung.limit_length(3.0)
	l.angular_velocity = Vector3(
		_rng.randf_range(-0.7, 0.7),
		_rng.randf_range(-0.7, 0.7),
		_rng.randf_range(-0.7, 0.7)
	)

	_brocken.push_back(l)
	return l


func _gefraest(ort: Vector3) -> void:
	if not _an("arm"):
		return

	var fels := _teil("fels")
	var n := Vector3.UP
	if fels:
		n = (ort - fels.global_position).normalized()

	erz(ort + n * 0.44, n * 0.28, _erzart(ort)) # langsam genug für den Rover


# --------------------------------------------------------------------
# Bohrlafette
# --------------------------------------------------------------------

func _bohrer(dt: float) -> void:
	var basis := _teil("bohrer")
	var stange := _teil("gestaenge")
	var gang := werk.stufe("bohrer", "Gang", 0)

	_stoss = maxf(0.0, _stoss - dt)

	if _kuehlen > 0.0:
		_kuehlen = maxf(0.0, _kuehlen - dt)
		teile["bohrer_status"] = "Kühlt ab, %d s" % ceili(_kuehlen)
		if _kuehlen <= 0.0:
			_heiss = 0.0
			werk.gemeldet.emit("Bohrlafette wieder bereit")
		return

	if not basis or not stange:
		teile["bohrer_status"] = "Beschädigt"
		return

	if not _an("bohrer") or gang == 0:
		teile["bohrer_status"] = "Aus"
		_heiss = maxf(0.0, _heiss - dt)
		return

	var schnell := gang == 2
	var intervall := 2.5 if schnell else 5.0

	if _auswurf >= intervall and not _platz_frei():
		teile["bohrer_status"] = "Abtransport nötig"
		return

	teile["bohrer_status"] = "Schnell" if schnell else "Langsam"

	_bohrwinkel = fposmod(_bohrwinkel + dt * (10.0 if schnell else 5.0), TAU)
	_vorschub = move_toward(_vorschub, 1.45, dt * (0.32 if schnell else 0.16))

	_stellen(stange, _bohrstart * Transform3D(
		Basis(Vector3.UP, _bohrwinkel),
		Vector3.DOWN * _vorschub
	))

	_auswurf += dt

	if _auswurf >= intervall:
		var quelle := basis.global_position
		var trichter := _teil("trichter")
		var richtung := Vector3.RIGHT

		if trichter:
			richtung = trichter.global_position - quelle
			richtung.y = 0.0
			richtung = richtung.normalized()

		var p := quelle + Vector3.UP * 1.25 + richtung * 1.75

		# In Schwerelosigkeit fliegt alles geradeaus: genau in den Einlauf zielen, mit etwas Streuung.
		var flug := richtung * 1.3 + Vector3.UP * 0.72
		if trichter:
			var maul := trichter.global_transform * Vector3(
				_rng.randf_range(-0.8, 0.8), _rng.randf_range(-0.6, 0.8), -1.3
			)
			flug = (maul - p).normalized() * 1.5
		var l := erz(
			p,
			flug,
			_erzart(quelle)
		)

		if l:
			_auswurf -= intervall
			Fx.dust(p, Vector3.UP)

	if schnell:
		_heiss += dt
	else:
		_heiss = maxf(0.0, _heiss - dt * 0.6)

	if _heiss >= 40.0:
		_kuehlen = 20.0
		werk.gemeldet.emit("Bohrlafette heiß. 20 s Kühlzeit")

	var pl := level.player
	if not is_instance_valid(pl) or not is_instance_valid(pl.chest):
		return

	var lokal := stange.to_local(pl.chest.global_position)
	var quer := Vector3(lokal.x, 0, lokal.z)

	if _stoss <= 0.0 and lokal.y > -0.15 and lokal.y < 3.2 and quer.length() < 0.62:
		var weg := stange.global_basis * quer.normalized()
		if weg.length_squared() < 0.1:
			weg = Vector3.RIGHT
		pl._impulse((weg + Vector3.UP * 0.2) * 190.0)
		_stoss = 0.7


# --------------------------------------------------------------------
# Traktortunnel
# --------------------------------------------------------------------

func _tunnel_start() -> void:
	var ringe: Array = teile.get("ringe", [])
	if ringe.is_empty() or not _heil(ringe[0]):
		return

	_rohr = (ringe[0] as Node3D).global_transform

	for i: int in ringe.size():
		var z := float(i) * 3.0
		var feld := Forces.make(
			Forces.Kind.JET,
			_rohr.translated_local(Vector3(0, 0, z)),
			Vector3(1.32, 1.32, 1.74),
			0.0
		)
		feld.falloff = 0.28
		level.add_child(feld)
		_felder.push_back(feld)

		var stoff := Look.variant(0.9).duplicate() as ShaderMaterial
		stoff.set_shader_parameter("glow_boost", 0.0)
		_ringstoff.push_back(stoff)

		if not _heil(ringe[i]):
			continue

		var n: Node3D = ringe[i]
		var mi := n.get_child(n.get_child_count() - 1) as MeshInstance3D
		if is_instance_valid(mi):
			mi.material_override = stoff


func _tunnel(dt: float) -> void:
	var ringe: Array = teile.get("ringe", [])
	_zug = werk.stufe("tunnel", "Zug", 0) if _an("tunnel") else 0

	if not _teil("trichter"):
		_zug = 0

	for s: Netz.Strang in werk.straenge:
		if s.b == "tunnel.ringe" and not s.bruch.is_empty():
			_zug = 0
			break

	_ringe_aktiv = 0
	var durch := _zug != 0
	var vor := 1.0 if _zug == 1 else -1.0

	for i: int in _felder.size():
		if i >= ringe.size() or not _heil(ringe[i]):
			durch = false

		if durch:
			_ringe_aktiv += 1

		var feld := _felder[i]
		if is_instance_valid(feld):
			feld.strength = -vor * 3.7 if durch else 0.0

		if i < _ringstoff.size() and is_instance_valid(_ringstoff[i]):
			var phase := fposmod(_zeit * 4.0 - float(i) * vor, 6.0)
			var hell := 0.35 + 3.6 * exp(-phase * phase * 1.8)
			_ringstoff[i].set_shader_parameter(
				"glow_boost", hell if durch else 0.0
			)

	if _ringe_aktiv == 0:
		return

	var inv := _rohr.affine_inverse()
	var ende := float(_ringe_aktiv - 1) * 3.0 + 1.6

	for l: Loot in _loot:
		if not _heil(l) or l.freeze or _pfote(l):
			continue

		var p := inv * l.global_position
		if _zug == 1 and _sog(l, p, dt):
			continue
		if p.z < -2.35 or p.z > ende:
			continue

		var quer := Vector2(p.x, p.y)
		var breit := 2.0 if p.z < -0.5 else 1.31
		if quer.length() > breit:
			continue

		var v := _rohr.basis.inverse() * l.linear_velocity
		var ziel := Vector3(-p.x * 2.8, -p.y * 2.8, vor * 2.8)
		v = v.lerp(ziel, 1.0 - exp(-dt * 4.2))
		l.linear_velocity = _rohr.basis * v.limit_length(3.0)
		l.sleeping = false


## Vor dem Trichter zieht der Strahl alles Lose bis SOG_WEIT heran: erst vor die Öffnung, dann hinein.
const SOG_WEIT := 7.0


func _sog(l: Loot, p: Vector3, dt: float) -> bool:
	if p.z > -1.6 or p.length() > SOG_WEIT + 2.0 or l.mass > 120.0:
		return false

	var quer := Vector2(p.x, p.y).length()
	if quer < 1.5 and p.z > -2.35:
		return false # ab hier führt ihn das Rohr

	var hin := Vector3(0, 0, -1.4) if quer < 1.2 else Vector3(0, 0.2, -4.2)
	var v := _rohr.basis * ((hin - p).normalized() * 1.5)
	l.linear_velocity = l.linear_velocity.lerp(v, 1.0 - exp(-dt * 1.6))
	l.sleeping = false
	return true


# --------------------------------------------------------------------
# Waage und Verkauf
# --------------------------------------------------------------------

func _korb(dt: float) -> void:
	var korb := _teil("korb")
	_waage.clear()

	var kg := 0.0
	var wert := 0
	var arten := {}

	for l: Loot in _brocken:
		if not _heil(l):
			continue

		var drin := false

		if korb and not l.freeze and not _pfote(l):
			var p := korb.to_local(l.global_position)
			drin = absf(p.z) < 1.24 and Vector2(p.x, p.y).length() < 1.35

			if drin and _zug != 2:
				l.linear_velocity *= exp(-dt * 5.0)
				l.angular_velocity *= exp(-dt * 3.0)

		if drin and l.linear_velocity.length() < 0.22:
			_waage.push_back(l)
			l.set_meta("erz_behalten", true)
			l.set_meta("im_korb", true)

			kg += l.kg
			wert += l.value
			var art := String(l.get_meta("erz", "gestein"))
			arten[art] = float(arten.get(art, 0.0)) + l.kg
		elif l.has_meta("im_korb"):
			l.remove_meta("im_korb")
			l.remove_meta("erz_behalten")

	teile["korb_kg"] = kg
	teile["korb_wert"] = wert
	teile["korb_arten"] = arten


func preis() -> int:
	var wert := int(teile.get("korb_wert", 0))
	if _an("funk") and werk.stufe("funk", "Kanal", 0) == 0:
		if bool(teile.get("mast_oben", false)) and _an("mast"):
			return roundi(float(wert) * 1.5)
	return wert


func verkaufen() -> void:
	if not _an("leser_korb") or not _teil("korb"):
		return

	_korb(0.0)
	var cr := preis()

	if cr <= 0:
		werk.gemeldet.emit("Sammelkorb leer")
		return

	for l: Loot in _waage:
		if _heil(l):
			_brocken.erase(l)
			l.queue_free()

	_waage.clear()
	teile["korb_kg"] = 0.0
	teile["korb_wert"] = 0
	teile["korb_arten"] = {}

	var haupt := level.get_parent()
	if is_instance_valid(haupt):
		for prop: Dictionary in haupt.get_property_list():
			if prop.name == "hud":
				var hud: Variant = haupt.get("hud")
				if is_instance_valid(hud):
					hud.set("credits", int(hud.get("credits")) + cr)
				break

	verkauft.emit(cr)
	werk.gemeldet.emit("Erz verkauft: %d Cr" % cr)


# --------------------------------------------------------------------
# Lidar
# --------------------------------------------------------------------

func _lidar_start() -> void:
	_punkte = MultiMesh.new()
	_punkte.transform_format = MultiMesh.TRANSFORM_3D
	_punkte.use_colors = true

	var punkt := BoxMesh.new()
	punkt.size = Vector3.ONE * 0.045

	var stoff := StandardMaterial3D.new()
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stoff.vertex_color_use_as_albedo = true
	punkt.material = stoff

	_punkte.mesh = punkt
	_punkte.instance_count = MAX_PUNKTE
	_punkte.visible_instance_count = 0

	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _punkte
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("draussen", true)
	level.add_child(mi)
	teile["lidarpunkte"] = mi


func _messpunkt(p: Vector3, orange: bool) -> void:
	var i := _punktindex
	var q := {"ort": p, "orange": orange, "bis": _zeit + 20.0}

	if _messung.size() < MAX_PUNKTE:
		_messung.push_back(q)
	else:
		_messung[i] = q

	_punkte.set_instance_transform(
		i, Transform3D(Basis.IDENTITY, level.to_local(p))
	)
	_punkte.set_instance_color(
		i, Color("ff913b") if orange else Color("58f4db")
	)

	_punktindex = (_punktindex + 1) % MAX_PUNKTE
	_punkte.visible_instance_count = _messung.size()


func _markieren(n: Node3D) -> void:
	if not _heil(n):
		return

	var id := n.get_instance_id()

	if _scanlicht.has(id):
		var alt: Dictionary = _scanlicht[id]
		alt["bis"] = _zeit + 20.0
		return

	var o := OmniLight3D.new()
	o.light_color = Color("ff852d")
	o.light_energy = 1.3
	o.omni_range = 0.85
	o.shadow_enabled = false
	o.position = Vector3.UP * 0.15

	# Als eigenes Kind des Levels bleibt das Modell letztes Körperkind.
	level.add_child(o)
	o.global_position = n.global_position + Vector3.UP * 0.15
	_scanlicht[id] = {"node": n, "licht": o, "bis": _zeit + 20.0}


func _lidar(dt: float) -> void:
	teile["messzeit"] = _zeit

	if _tick % 6 == 0:
		for i: int in _messung.size():
			var q: Dictionary = _messung[i]
			if float(q.bis) <= _zeit and not bool(q.get("weg", false)):
				q["weg"] = true
				_punkte.set_instance_transform(
					i,
					Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO)
				)

		for id: Variant in _scanlicht.keys():
			var q: Dictionary = _scanlicht[id]

			if not _heil(q.node) or float(q.bis) <= _zeit:
				if _heil(q.licht):
					(q.licht as Node).queue_free()
				_scanlicht.erase(id)
			elif _heil(q.licht):
				var n: Node3D = q.node
				(q.licht as OmniLight3D).global_position = (
					n.global_position + Vector3.UP * 0.15
				)

	var kopf := _teil("lidarkopf")
	var fuss := _teil("lidar")
	if not kopf or not fuss or not _an("lidar"):
		return

	var stufe := werk.stufe("lidar", "Abtastung", 0)
	if stufe == 0:
		return

	var fein := stufe == 2
	_lidarwinkel = fposmod(_lidarwinkel + dt * (1.7 if fein else 0.8), TAU)

	var xf := fuss.global_transform * Transform3D(
		Basis(Vector3.UP, _lidarwinkel), Vector3(0, 1.3, 0)
	)
	_stellen(kopf, xf)

	var von := xf * Vector3(0, 0.28, -0.22)
	var ohne: Array[RID] = []

	for n: Node3D in [kopf, fuss]:
		if n is CollisionObject3D:
			ohne.push_back((n as CollisionObject3D).get_rid())

	var raum := level.get_world_3d().direct_space_state
	var zahl := 24 if fein else 8

	for i: int in zahl:
		_lidarindex += 1
		var f := fposmod(float(_lidarindex) * 0.61803398875, 1.0)
		var winkel := lerpf(-1.42, 0.18, f)
		var d := xf.basis * Vector3(0, sin(winkel), -cos(winkel))
		var nach := von + d * 32.0

		# Feine Messung erhält regelmäßig einen zusätzlichen Tiefenschnitt.
		if i == 0 and _tick % (12 if fein else 120) == 0:
			var verborgen := _teil("ader_verborgen")
			if verborgen and not bool(verborgen.get_meta("entdeckt", false)):
				var abstand := verborgen.global_position - von
				if abstand.normalized().dot(-xf.basis.z) > (0.45 if fein else 0.92):
					nach = verborgen.global_position + Vector3.DOWN * 0.2

		var h := raum.intersect_ray(
			PhysicsRayQueryParameters3D.create(
				von, nach, Player.LAYER_WORLD | Player.LAYER_ITEM, ohne
			)
		)

		if h.is_empty() or not _heil(h.collider):
			continue

		var n := h.collider as Node3D
		if not n:
			continue

		var p: Vector3 = h.position
		var ader := String(n.get_meta("was", "")) == "ab_ader"
		var orange := ader or n is Loot

		if ader:
			if not bool(n.get_meta("entdeckt", false)):
				n.set_meta("entdeckt", true)
				n.visible = true
				werk.gemeldet.emit("Erzader entdeckt")
		elif n.has_meta("fels"):
			var versteckt := _teil("ader_verborgen")
			if versteckt and not bool(versteckt.get_meta("entdeckt", false)):
				var nah := 1.35 if fein else 0.45
				if p.distance_to(versteckt.global_position) < nah:
					versteckt.set_meta("entdeckt", true)
					versteckt.visible = true
					_markieren(versteckt)
					orange = true
					werk.gemeldet.emit("Verborgene Erzader entdeckt")

		if orange:
			_markieren(n)

		var normal: Vector3 = h.normal
		_messpunkt(p + normal * 0.035, orange)


# --------------------------------------------------------------------
# Antennenmast
# --------------------------------------------------------------------

func _mast_start() -> void:
	_rotlicht = OmniLight3D.new()
	_rotlicht.light_color = Color("ff3020")
	_rotlicht.omni_range = 2.4
	_rotlicht.light_energy = 0.0
	_rotlicht.set_meta("draussen", true)
	level.add_child(_rotlicht)


func _mast(dt: float) -> void:
	var fuss := _teil("mast")
	var spitze := _teil("mastspitze")
	var glieder: Array = teile.get("mastglieder", [])

	var ganz := fuss != null and spitze != null and glieder.size() == 3

	for n: Variant in glieder:
		if not _heil(n):
			ganz = false

	teile["mast_oben"] = false

	if is_instance_valid(_rotlicht):
		_rotlicht.light_energy = 0.0

	if not ganz or not _an("mast"):
		return

	var soll := float(werk.stufe("mast", "Stellung", 0))
	var vorher := _mastweg
	_mastweg = move_toward(_mastweg, soll, dt / 12.0)

	if not is_equal_approx(vorher, _mastweg):
		var gelenk := fuss.global_transform * Vector3(0, 0.8, 0)

		for i: int in 3:
			var f := smoothstep(0.0, 1.0, _mastweg * 3.0 - float(i))
			var alt := 81.0 if i % 2 == 0 else -81.0
			var b := fuss.global_basis * Basis(
				Vector3.RIGHT, deg_to_rad(lerpf(alt, 0.0, f))
			)
			var xf := Transform3D(b, gelenk)
			_stellen(glieder[i], xf)
			gelenk = xf * Vector3(0, 2.8, 0)

		var k := smoothstep(0.66, 1.0, _mastweg)
		var kopf := fuss.global_basis * Basis(
			Vector3.RIGHT, deg_to_rad(lerpf(-81.0, 0.0, k))
		)
		_stellen(spitze, Transform3D(kopf, gelenk))

	teile["mast_oben"] = _mastweg >= 0.999

	if is_instance_valid(_rotlicht) and _mastweg >= 0.999:
		_rotlicht.global_position = spitze.global_transform * Vector3(0, 2.55, 0)
		_rotlicht.light_energy = 3.0 if fposmod(_zeit, 1.6) < 0.22 else 0.0


# --------------------------------------------------------------------
# Kleberover
# --------------------------------------------------------------------

func _felsstrahl(p: Vector3, oben: Vector3) -> Dictionary:
	var raum := level.get_world_3d().direct_space_state
	var ohne: Array[RID] = []

	for n: Variant in teile.get("roverteile", []):
		if _heil(n) and n is CollisionObject3D:
			ohne.push_back((n as CollisionObject3D).get_rid())

	var q := PhysicsRayQueryParameters3D.create(
		p + oben * 1.7, p - oben * 3.0,
		Player.LAYER_WORLD, ohne
	)

	for i: int in 8:
		var h := raum.intersect_ray(q)
		if h.is_empty() or not _heil(h.collider):
			return {}
		if (h.collider as Node).has_meta("fels"):
			return h

		ohne.push_back(h.rid)
		q.exclude = ohne

	return {}


func _naechstes_erz(rumpf: Node3D) -> Loot:
	var best: Loot
	var abstand := INF

	for l: Loot in _brocken:
		if not _heil(l) or l.freeze or _pfote(l):
			continue
		if l.has_meta("erz_behalten") or l.has_meta("im_korb"):
			continue
		if l.linear_velocity.length() > 1.5:
			continue

		var d := rumpf.global_position.distance_to(l.global_position)
		if d >= abstand:
			continue

		var h := _felsstrahl(l.global_position, Vector3.UP)
		if h.is_empty():
			continue

		var p: Vector3 = h.position
		if absf(l.global_position.y - p.y) > 1.9:
			continue

		best = l
		abstand = d

	return best


func _fracht_frei() -> void:
	for l: Loot in _fracht:
		if _heil(l):
			l.freeze = false
			l.collision_layer = Player.LAYER_ITEM
			l.collision_mask = (
				Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
			)
			l.remove_meta("erz_behalten")
			l.sleeping = false

	_fracht.clear()
	teile["rover_ladung"] = 0


func _rover(dt: float) -> void:
	var r := _teil("rover")
	var fels := _teil("fels")
	var kopf := _teil("roverkopf")
	var greifer := _teil("greifer")
	var sohle := _teil("sohle")
	var trichter := _teil("trichter")

	if not r or not kopf or not greifer or not sohle or not fels:
		_fracht_frei()
		return

	for n: Variant in teile.get("fuehler", []):
		if not _heil(n):
			_fracht_frei()
			return

	if not _an("rover"):
		return

	var auftrag := werk.stufe("rover", "Auftrag", 0)
	if auftrag == 0:
		return

	for i: int in range(_fracht.size() - 1, -1, -1):
		if not _heil(_fracht[i]):
			_fracht.remove_at(i)

	_fahrt += dt
	_abgabe = maxf(0.0, _abgabe - dt)

	var ziel := r.global_position

	if auftrag == 1:
		_heim = false
		_ziel = null
		_runde += dt * 0.35 / 4.6
		ziel = fels.global_position + Vector3(
			cos(_runde) * 4.6, 2.0, sin(_runde) * 4.6
		)
	else:
		if not _heil(_ziel) and not _heim and _tick % 30 == 0:
			_ziel = _naechstes_erz(r)
			if not _ziel and not _fracht.is_empty():
				_heim = true

		if _fracht.size() >= 3:
			_heim = true

		if _heim and trichter:
			ziel = trichter.global_position - trichter.global_basis.z * 2.7
		elif _heil(_ziel):
			ziel = _ziel.global_position
		else:
			ziel += _roverrichtung * 0.3

	var xf := r.global_transform
	var oben := xf.basis.y
	var richtung := (ziel - xf.origin).slide(oben)

	if _tick % 6 == 0:
		_hindernis(xf, oben, richtung)
	if _ausweichen > 0.0:
		_ausweichen -= dt
		richtung = richtung.rotated(oben, _weichseite * 1.35)

	if richtung.length() > 0.05:
		_roverrichtung = _roverrichtung.lerp(
			richtung.normalized(), 1.0 - exp(-dt * 3.2)
		).normalized()

	var schritt := _roverrichtung * minf(0.35 * dt, richtung.length())
	var h := _felsstrahl(xf.origin + schritt, oben)

	if h.is_empty():
		_runde += 0.15
		_roverrichtung = (fels.global_position - xf.origin).slide(oben).normalized()
		return

	var normal: Vector3 = h.normal
	if normal.dot(oben) < 0.0:
		normal = -normal

	var neu := oben.lerp(normal, 1.0 - exp(-dt * 6.0)).normalized()
	var vor := _roverrichtung.slide(neu).normalized()

	if vor.length_squared() < 0.001:
		vor = -xf.basis.z

	var boden: Vector3 = h.position
	var lage := Transform3D(
		Basis.looking_at(vor, neu),
		boden + neu * 0.22
	)

	_stellen(r, lage)
	_stellen(sohle, lage.translated_local(Vector3(0, -0.11, 0)))

	var mi := sohle.get_child(sohle.get_child_count() - 1) as MeshInstance3D
	if is_instance_valid(mi):
		mi.scale.y = 1.0 + 0.045 * sin(_fahrt * 5.0)
		_stellen(sohle, sohle.global_transform)

	var hals := lage * Transform3D(
		Basis(Vector3.RIGHT, sin(_fahrt * 3.8) * 0.045),
		Vector3(0, 0.55, -1.0)
	)
	_stellen(kopf, hals)

	var fuehler: Array = teile.get("fuehler", [])
	for i: int in fuehler.size():
		var d := -1.0 if i == 0 else 1.0
		var b := Basis(
			Vector3.BACK, -d * 0.24 + sin(_fahrt * 4.7 + i) * 0.13
		)
		_stellen(fuehler[i], hals * Transform3D(
			b, Vector3(d * 0.17, 0.27, -0.05)
		))

	var hebung := 0.15 + 0.95 * sin(_laden * PI)
	_stellen(greifer, lage * Transform3D(
		Basis(Vector3.RIGHT, hebung), Vector3(0, 0.15, -1.15)
	))

	if _spurort == Vector3.INF or boden.distance_to(_spurort) > 0.54:
		_spur_setzen(boden, neu)
		_spurort = boden

	_sammeln(dt, lage, greifer, trichter, auftrag)


## Steht etwas im Weg, fährt er eine Weile schräg daran vorbei, auf der freieren Seite.
func _hindernis(xf: Transform3D, oben: Vector3, richtung: Vector3) -> void:
	if richtung.length() < 0.3 or _ausweichen > 0.6:
		return

	var ohne: Array[RID] = []
	for n: Variant in teile.get("roverteile", []):
		if _heil(n) and n is CollisionObject3D:
			ohne.push_back((n as CollisionObject3D).get_rid())
	var fels := _teil("fels")
	if fels:
		ohne.push_back((fels as CollisionObject3D).get_rid())

	var raum := level.get_world_3d().direct_space_state
	var von := xf.origin + oben * 0.7
	var weit: Array[float] = []
	for w: float in [0.0, 0.9, -0.9]:
		var d := richtung.normalized().rotated(oben, w)
		var h := raum.intersect_ray(PhysicsRayQueryParameters3D.create(
			von, von + d * 2.6, Player.LAYER_WORLD, ohne
		))
		weit.push_back(2.6 if h.is_empty() else von.distance_to(h.position))

	if weit[0] < 2.3:
		if _ausweichen <= 0.0:
			_weichseite = 1.0 if weit[1] >= weit[2] else -1.0
		_ausweichen = 3.0


func _sammeln(
	dt: float,
	xf: Transform3D,
	greifer: Node3D,
	trichter: Node3D,
	auftrag: int
) -> void:
	if auftrag == 2 and not _heim and _heil(_ziel):
		var mund := greifer.global_transform * Vector3(0, -0.1, -0.55)

		if _pfote(_ziel) or _ziel.has_meta("im_korb"):
			_ziel = null
			_laden = 0.0
		elif _laden > 0.0 or mund.distance_to(_ziel.global_position) < 1.7:
			if _laden <= 0.0:
				_greifstart = _ziel.global_position
				_ziel.freeze = true
				_ziel.collision_layer = 0
				_ziel.collision_mask = 0
				_ziel.set_meta("erz_behalten", true)

			_laden = minf(1.0, _laden + dt / 1.3)
			var luke := xf * Vector3(0, 1.32, 0.38)
			_ziel.global_position = (
				_greifstart.lerp(luke, _laden)
				+ xf.basis.y * sin(_laden * PI) * 0.72
			)

			if _laden >= 1.0:
				_fracht.push_back(_ziel)
				_ziel = null
				_laden = 0.0

	for i: int in _fracht.size():
		var l := _fracht[i]
		if not _heil(l):
			continue
		l.global_transform = xf.translated_local(
			Vector3((float(i) - 1.0) * 0.24, 0.89, 0.35)
		)

	teile["rover_ladung"] = _fracht.size()

	if not _heim or not trichter or _fracht.is_empty():
		return

	var abstand := trichter.to_local(xf.origin)
	if Vector2(abstand.x, abstand.z + 2.7).length() > 1.15:
		return

	if _abgabe > 0.0:
		return

	_abgabe = 1.1
	var l: Loot = _fracht.pop_back()

	if _heil(l):
		l.global_position = trichter.global_transform * Vector3(0, 0, -1.14)
		l.freeze = false
		l.collision_layer = Player.LAYER_ITEM
		l.collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
		l.linear_velocity = trichter.global_basis.z * 1.1
		l.angular_velocity = Vector3.ZERO
		l.remove_meta("erz_behalten")
		l.sleeping = false

	if _fracht.is_empty():
		_heim = false


func _spur_setzen(p: Vector3, n: Vector3) -> void:
	var m: MeshInstance3D

	if _spur.size() >= MAX_SPUR:
		m = _spur.pop_front()
	else:
		m = MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/kl_schleim.res")
		m.material_override = Look.variant(1.0, 0.05, 0.05)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.set_meta("draussen", true)
		level.add_child(m)

	if not is_instance_valid(m):
		return

	m.global_transform = Transform3D(
		MeshKit.basis_y(n) * Basis(Vector3.UP, _rng.randf() * TAU),
		p + n * 0.012
	)
	_spur.push_back(m)


func _klebt(p: Vector3) -> bool:
	for m: MeshInstance3D in _spur:
		if not is_instance_valid(m):
			continue
		if p.distance_squared_to(m.global_position) > 0.5:
			continue
		var q := m.to_local(p)
		if absf(q.y) < 0.36 and Vector2(q.x, q.z).length() < 0.47:
			return true
	return false


func _schleim(dt: float) -> void:
	if _spur.is_empty() or _tick % 6 != 0:
		return

	var faktor := exp(-dt * 6.0 * 8.0)

	for l: Loot in _loot:
		if _heil(l) and not l.freeze and _klebt(l.global_position):
			l.linear_velocity *= faktor
			l.angular_velocity *= faktor

	var pl := level.player
	if not is_instance_valid(pl):
		return

	for b: RigidBody3D in [pl.chest, pl.pelvis]:
		if is_instance_valid(b) and _klebt(b.global_position):
			b.linear_velocity *= faktor
			b.angular_velocity *= faktor

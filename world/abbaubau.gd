extends RefCounted

## Abbaustation am Asteroiden.
## Alle festen Einbauten entstehen vor der Sicht- und Schnittprüfung.
## Die beweglichen Körper werden nach dem Aufbau einzeln angemeldet.
## Die Bedienung übernehmen abbau_aussen.gd und abbau_innen.gd.

const FELS_GROESSE := 1.9
const FELS_ABSTAND := 0.8
const RUMPF_X := 5.4
const BODEN := -1.6
const LUFT := 1.5

var teile: Dictionary = {}

var _l: Level
var _z: Zusatznetz
var _werk: Stellwerk
var _felsnetz := PackedVector3Array()
var _felsmitte := Vector3.ZERO
var _gipfel := Vector3.ZERO
var _plaetze: Array[Vector3] = []
var _belegt: Array[Rect2] = []
var _armort := Vector3.ZERO
var _tunnel := Transform3D.IDENTITY
var _verteiler: Zusatznetz.Teil
var _ausgang := Vector3.ZERO
var _innen := Vector3.ZERO
var _bewegungen: Array[Dictionary] = []
var _anschluesse: Dictionary = {}
var _lampen: Array[SpotLight3D] = []


func vorher(l: Level) -> void:
	_l = l
	_z = Zusatznetz.neu(l)

	_sonne()
	_fels()
	_raster()
	_leitstand()
	_luke()
	_feld()
	_leitungen()


func nachher() -> void:
	_werk = _l.netz as Stellwerk

	_bewegungen_anmelden()
	_arm_bauen()
	_railgun_bauen()

	_z.anschliessen()
	_verteiler_anschliessen()
	_geraete()

	_werk._alt = "" # die neuen Geräte haben noch keinen gemeldeten Stand
	var tuer: Netz.Geraet = _werk.geraete["erzlager"]
	_werk.stellen(tuer, "Tür", 0)

	_werk._alt = ""
	_werk.rechnen()

	_l.set_meta("abbau_teile", teile)
	_bedienung("res://world/abbau_aussen.gd")
	_bedienung("res://world/abbau_innen.gd")
	_bedienung("res://world/stasefeld.gd")
	_bedienung("res://world/abbau_sprengen.gd")
	if teile.has("railgun"):
		(teile["railgun"] as Node).set("aussen", teile.get("aussen"))
	var hand := _l.handgeraete()
	hand.set("teile", teile)
	hand.set("_aussen", teile.get("aussen"))
	_schicht()


## Etappe fuer den Playtest: eine kurze Schicht vom Einschalten bis zum Verkauf (PLAYTEST.md).
const SOLL := 60.0


func _schicht() -> void:
	if Schichtzettel.erledigt("abbau"):
		return
	var z := Schichtzettel.neu(_l, "abbau", "Kurze Schicht", 120)
	var an := func(name_: String) -> bool: return (_werk.geraete[name_] as Netz.Geraet).laeuft
	z.schritt("Durch die Luke hinaus: B an der Bohrlafette, Gang langsam oder schnell",
		func() -> bool: return an.call("bohrer") and _werk.stufe("bohrer", "Gang", 0) > 0)
	z.schritt("Schaltsäule am Trichter: Zug zum Korb",
		func() -> bool: return an.call("tunnel") and _werk.stufe("tunnel", "Zug", 0) == 1)
	z.schritt("Blaue Karte vom Funkgerät im Leitstand am Leser neben der Bugtür durchziehen",
		func() -> bool: return _werk.stufe("erzlager", "Tür", 0) == 1)
	z.schritt("Gelbe Karte aus der Brücke holen",
		func() -> bool: return is_instance_valid(_l.player) and _l.player.held is Loot and (_l.player.held as Loot).id in ["sc_karte_gelb", "sc_karte_rot"])
	z.schritt("Warten, bis genug Erz im Korb liegt",
		func() -> bool: return float(teile.get("korb_kg", 0.0)) >= SOLL,
		func() -> String: return "%d von %d kg" % [roundi(float(teile.get("korb_kg", 0.0))), roundi(SOLL)])
	var verkauft := {"cr": 0}
	(teile["aussen"] as Node).connect("verkauft", func(cr: int) -> void: verkauft.cr = cr)
	z.schritt("Gelbe Karte am Korb von oben nach unten durchziehen",
		func() -> bool: return verkauft.cr > 0,
		func() -> String: return "Mast oben und Funk auf Händler: anderthalbfacher Preis",
		0, func() -> String: return "%d Cr" % verkauft.cr)


func _bedienung(pfad: String) -> void:
	# Bis zum nächsten Bauabschnitt bleiben die Geräte aufgestellt.
	if not ResourceLoader.exists(pfad):
		return

	var skript := load(pfad) as GDScript
	var n := skript.new() as Node
	n.set("level", _l)
	n.set("teile", teile)
	n.set("werk", _werk)
	_l.add_child(n)


# --------------------------------------------------------------------
# Gemeinsame Bauhilfen
# --------------------------------------------------------------------

func _p(x: float, y: float, s: float) -> Vector3:
	return _l.plan.p(x, y, s)


func _xf(
	x: float,
	y: float,
	s: float,
	ry := 0.0,
	rx := 0.0,
	rz := 0.0
) -> Transform3D:
	return Transform3D(
		Basis.from_euler(Vector3(rx, ry, rz) * PI / 180.0),
		_p(x, y, s)
	)


func _ort(p: Vector3, ry := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(ry)), p)


func _fest(
	key: String,
	id: String,
	xf: Transform3D,
	raum := "",
	gross := Vector3.ONE
) -> Node3D:
	var n := _l.stueck(id, xf, gross, raum)
	_l.trag.tie(n, null, xf.origin)

	if raum.is_empty():
		n.set_meta("draussen", true)

	if not key.is_empty():
		teile[key] = n

	return n


func _lose(
	key: String,
	id: String,
	titel: String,
	kg: float,
	wert: int,
	xf: Transform3D,
	info := ""
) -> Loot:
	var n := Loot.make(id, titel, kg, wert, info)
	n.transform = xf
	_l.add_child(n)

	if not key.is_empty():
		teile[key] = n

	return n


func _beweglich(
	key: String,
	id: String,
	xf: Transform3D,
	raum := ""
) -> AnimatableBody3D:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0

	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/%s.res" % id)
	m.material_override = Look.variant(0.9)

	var c := CollisionShape3D.new()
	c.shape = Slicer.exact(m.mesh.get_faces())

	n.add_child(c)
	n.add_child(m)
	n.transform = xf
	n.set_meta("was", id)
	n.set_meta("raum", raum)

	if raum.is_empty():
		n.set_meta("draussen", true)

	# Erst nach cutter.setup() einsetzen, damit kein Körper doppelt
	# in der Liste der schneidbaren Teile landet.
	_bewegungen.push_back({
		"node": n,
		"mesh": m,
		"raum": raum,
	})

	if not key.is_empty():
		teile[key] = n

	return n


func _bewegungen_anmelden() -> void:
	for q: Dictionary in _bewegungen:
		var n: AnimatableBody3D = q.node
		var m: MeshInstance3D = q.mesh

		_l.add_child(n)
		_l.sight.add(n, q.raum)
		_l.cutter._register(n, m)

	_bewegungen.clear()


func _anschluss(key: String, p: Vector3) -> void:
	_anschluesse[key] = p


## Sonst läge der Fels im Schatten des Schiffs: Sonne und Himmel stehen hier um 180 Grad gedreht.
func _sonne() -> void:
	var s := Vector3(-Level.SUN.x, Level.SUN.y, -Level.SUN.z)
	_l._sun.look_at_from_position(s * 10.0, Vector3.ZERO, Vector3.UP)
	var haupt := _l.get_parent()
	if haupt and haupt.get("env") is Environment:
		(haupt.get("env") as Environment).sky_rotation = Vector3(0, PI, 0)


# --------------------------------------------------------------------
# Asteroid
# --------------------------------------------------------------------

func _fels() -> void:
	var m := MeshInstance3D.new()
	m.mesh = load("res://assets/meshes/asteroid_4.res")
	m.scale = Vector3.ONE * FELS_GROESSE
	m.material_override = Look.variant(0.22, 0.35, 0.0)

	var f := m.mesh.get_faces()
	var links := INF

	for i: int in f.size():
		f[i] *= FELS_GROESSE
		links = minf(links, f[i].x)

	_felsmitte = _p(17.5, -5.0, 17.0)
	_felsmitte.x = maxf(
		_felsmitte.x,
		RUMPF_X + FELS_ABSTAND - links
	)

	_felsnetz.resize(f.size())
	_gipfel = Vector3(0, -INF, 0)

	for i: int in f.size():
		var p := f[i] + _felsmitte
		_felsnetz[i] = p
		if p.y > _gipfel.y:
			_gipfel = p

	var b := StaticBody3D.new()
	b.collision_layer = Player.LAYER_WORLD
	b.collision_mask = 0

	var c := CollisionShape3D.new()
	var sh := (
		load("res://assets/meshes/asteroid_4_form.res")
		as ConcavePolygonShape3D
	).duplicate() as ConcavePolygonShape3D

	var punkte := sh.get_faces()
	for i: int in punkte.size():
		punkte[i] *= FELS_GROESSE

	sh.set_faces(punkte)
	c.shape = sh

	b.add_child(c)
	b.add_child(m)
	b.position = _felsmitte
	b.set_meta("draussen", true)
	b.set_meta("fels", true)

	_l.add_child(b)
	teile["fels"] = b


## Oberster Schnitt mit dem tatsächlichen Dreiecksnetz.
## Die Projektion auf XZ liefert die baryzentrischen Gewichte.
## Ein leeres Ergebnis bedeutet, dass hier kein Fels liegt.
func _auf_fels(x: float, s: float) -> Array:
	var z := _l.plan.mitte - s
	var oben := -INF
	var normale := Vector3.UP

	for i: int in range(0, _felsnetz.size(), 3):
		var a := _felsnetz[i]
		var b := _felsnetz[i + 1]
		var c := _felsnetz[i + 2]

		if x < minf(a.x, minf(b.x, c.x)) - 0.0001:
			continue
		if x > maxf(a.x, maxf(b.x, c.x)) + 0.0001:
			continue
		if z < minf(a.z, minf(b.z, c.z)) - 0.0001:
			continue
		if z > maxf(a.z, maxf(b.z, c.z)) + 0.0001:
			continue

		var u := b - a
		var v := c - a
		var det := u.x * v.z - u.z * v.x

		if absf(det) < 0.0000001:
			continue

		var dx := x - a.x
		var dz := z - a.z
		var f := (dx * v.z - dz * v.x) / det
		var g := (u.x * dz - u.z * dx) / det

		if f < -0.00001 or g < -0.00001 or f + g > 1.00001:
			continue

		var y := a.y + f * u.y + g * v.y
		if y > oben:
			oben = y
			normale = u.cross(v).normalized()
			if normale.y < 0.0:
				normale = -normale

	if oben == -INF:
		return []

	return [Vector3(x, oben, z), normale]


func _raster() -> void:
	# Einmalige Suche vor dem Physikaufbau.
	# Die späteren Platzierungen verwenden dieselben Messpunkte.
	for ix: int in range(-18, 19):
		for iz: int in range(-16, 17):
			var x := _felsmitte.x + float(ix) * 0.55
			var s := 17.0 + float(iz) * 0.55
			var q := _auf_fels(x, s)

			if q.is_empty():
				continue

			var n: Vector3 = q[1]
			if n.y < 0.57:
				continue

			_plaetze.push_back(q[0])


func _rechteck(p: Vector3, mass: Vector2) -> Rect2:
	return Rect2(Vector2(p.x, p.z) - mass * 0.5, mass)


func _frei(r: Rect2) -> bool:
	for alt: Rect2 in _belegt:
		if alt.grow(LUFT).intersects(r):
			return false
	return true


func _reservieren(p: Vector3, mass: Vector2) -> void:
	_belegt.push_back(_rechteck(p, mass))


func _platz(
	wunsch: Vector3,
	mass: Vector2,
	bezug := Vector3.INF,
	mindestens := 0.0,
	hoechstens := INF
) -> Vector3:
	var best := Vector3.INF
	var wert := INF

	for p: Vector3 in _plaetze:
		if not _frei(_rechteck(p, mass)):
			continue

		if bezug != Vector3.INF:
			var d := p.distance_to(bezug)
			if d < mindestens or d > hoechstens:
				continue

		var e := p.distance_squared_to(wunsch)
		if e < wert:
			wert = e
			best = p

	if best != Vector3.INF:
		_reservieren(best, mass)

	return best


func _boden(p: Vector3, tiefe := 0.16) -> Transform3D:
	return _ort(p - Vector3.UP * tiefe)


# --------------------------------------------------------------------
# Leitstand und Erzlager
# --------------------------------------------------------------------

## Das Stasefeld steht in der Mitte des Leitstands: ein Rahmen, darin drei zerbrechliche Lampen zum Ausprobieren.
func _stase() -> void:
	var st := _xf(-1.55, BODEN, 18.3)
	_fest("stase", "ut_stasebox", st, "stand")
	_anschluss("stase", st * Vector3(0.0, 1.6, 0.8))
	for q: Array in [["ut_lampe_kaefig", "Käfiglampe", Vector3(-0.26, 0.55, 0.0)], ["ut_lampe_klemm", "Klemmlampe", Vector3(0.22, 0.95, 0.12)], ["ut_lampe_gitter", "Gitterlampe", Vector3(0.0, 1.2, -0.25)]]:
		var n := _lose("", q[0], q[1], 0.6, 6, st * Transform3D(Basis.IDENTITY, q[2]), "Zerbrechlich. Im Stasefeld zerschneiden, die Stücke bleiben liegen.")
		n.is_module = true


func _leitstand() -> void:
	_stase()
	# Backbord. Die Bedienseiten schauen in den Leitstand.
	var funk := _xf(-2.75, BODEN, 16.15, -90)
	_fest("funk", "fk_funkgeraet", funk, "stand")

	_beweglich(
		"knopf", "fk_knopf",
		funk.translated_local(Vector3(0.42, 0.86, -0.45)),
		"stand"
	)

	_lose(
		"hoerer", "fk_hoerer", "Funkhörer", 0.4, 12,
		funk.translated_local(Vector3(-0.55, 0.82, -0.62)),
		"Sprechtaste am Griff."
	)

	_anschluss("funk", funk * Vector3(-0.772, 1.35, 0.30)) # seitlich, vor dem Schirm darüber läuft kein Kabel

	_fest(
		"schirm", "tv_flach",
		_xf(-3.14, 0.85, 16.15, -90), "stand"
	)
	_anschluss("schirm", _p(-3.12, 1.29, 16.7))

	_fest(
		"fernseher", "tv_roehre",
		_xf(1.86, 0.34, 20.25, 180), "stand"
	)
	_anschluss("fernseher", _p(2.15, 0.61, 20.51))

	_fest(
		"regal", "ab_probenregal",
		_xf(-3.025, -0.22, 18.73, -90), "stand"
	)

	_lose(
		"messgeraet", "sm_messgeraet",
		"Strahlungsmesser", 1.1, 180,
		_xf(-3.00, 0.60, 18.72, -90),
		"Zählrohr und Projektor."
	)

	# Flaschenwechsel von der Raummitte aus.
	var fueller := _xf(2.9, BODEN, 19.48, 90)
	_fest("fueller", "o2_fueller", fueller, "stand")
	_anschluss("fueller", fueller * Vector3(0.48, 1.62, 0.22))

	_fest("p_railgun", "rg_pult", _xf(1.5, BODEN, 14.24), "stand")

	_fest(
		"wagen", "o2_wagen",
		_xf(2.70, BODEN, 15.18, 90), "stand"
	)

	var flaschen: Array[Loot] = []

	for i: int in 3:
		var xf: Transform3D

		if i < 2:
			var x := -0.30 if i == 0 else 0.05
			xf = fueller.translated_local(Vector3(x, 0.75, -0.14))
		else:
			xf = _xf(2.57, -1.12, 15.16, 90)

		var voll := i == 0
		var f := _lose(
			"",
			"o2_flasche",
			"Sauerstoffflasche",
			9.0 if voll else 7.0,
			55 if voll else 25,
			xf,
			"200 bar" if voll else "Leer."
		)
		f.set_meta("bar", 200.0 if voll else 0.0)
		f.set_meta("voll", voll)
		flaschen.push_back(f)

	teile["flaschen"] = flaschen

	_fest(
		"ablauf", "ab_schild_ablauf",
		_xf(3.185, 0.23, 15.78, 90), "stand"
	)

	_fest(
		"leser_bruecke", "sc_leser",
		_xf(-1.24, -0.02, 20.55, 180), "stand"
	)
	_anschluss("leser_bruecke", _p(-1.24, 0.14, 20.53))

	_lose(
		"karte_blau", "sc_karte_blau",
		"Sicherheitskarte Stufe 1", 0.02, 5,
		_xf(-2.75, 0.006, 15.80, 0, 90),
		"Blau. Stufe 1."
	)
	_lose(
		"karte_gelb", "sc_karte_gelb",
		"Sicherheitskarte Stufe 2", 0.02, 8,
		_xf(0.82, -0.08, 25.82, 0, 90),
		"Gelb. Stufe 2."
	)
	_lose(
		"karte_rot", "sc_karte_rot",
		"Sicherheitskarte Stufe 3", 0.02, 15,
		_xf(-3.34, -0.90, 9.16, -90, 0, 12),
		"Rot. Stufe 3."
	)

	# Unterkante des Durchgangs bei y = -1.15.
	var t := _z.schleuse(
		"erzlager", "erzlager.strom",
		_p(0, -0.20, 21.25),
		Vector3.FORWARD,
		"stand", "Erzlager"
	)
	teile["erzlager"] = t.node
	_anschluss("erzlager", _p(-0.96, 0.56, 21.25))


# --------------------------------------------------------------------
# Außenluke und Werkzeug
# --------------------------------------------------------------------

func _luke() -> void:
	var rack := _xf(5.575, -0.15, 18.78, -90)
	_fest("ablage", "nd_ablage", rack)

	var duesen: Array[Loot] = []

	for i: int in 4:
		var x := -0.255 if i % 2 == 0 else 0.255
		var y := 0.164 if i < 2 else -0.164
		var d := _lose(
			"", "nd_einzel", "Navigationsdüse", 2.6, 42,
			rack.translated_local(Vector3(x, y, -0.185)),
			"Magnetfuß an der Rückseite."
		)
		duesen.push_back(d)

	teile["duesen"] = duesen

	var werkzeug: Array[Loot] = []

	werkzeug.push_back(_lose(
		"handbohrer", "ab_handbohrer", "Handbohrer",
		18.0, 140, _xf(5.87, -0.75, 15.38, -90)
	))
	werkzeug.push_back(_lose(
		"brechhammer", "ab_brechhammer", "Brechhammer",
		14.0, 110, _xf(5.87, -0.14, 15.38, -90)
	))
	werkzeug.push_back(_lose(
		"spreizkeil", "ab_spreizkeil", "Spaltkeil",
		9.0, 90, _xf(5.87, 0.41, 15.38, -90)
	))

	var anker: Array[Loot] = []
	for i: int in 2:
		var a := _lose(
			"", "ab_felsanker", "Felsanker",
			2.0, 12, _xf(5.91, -0.78 + i * 0.27, 16.02, -90)
		)
		anker.push_back(a)
		werkzeug.push_back(a)

	teile["anker"] = anker
	teile["werkzeug"] = werkzeug

	# Die Leine endet am ersten tragfähigen Punkt vor der Luke.
	var ziel := Vector3.INF
	var best := INF

	for p: Vector3 in _plaetze:
		var e := p.distance_squared_to(_p(5.4, -0.5, 17.2))
		if e < best:
			best = e
			ziel = p

	if ziel == Vector3.INF:
		return

	var a := _p(5.41, -0.95, 17.90)
	var b := ziel + Vector3.UP * 0.15
	var lang := a.distance_to(b)
	var lage := Transform3D(
		Basis.looking_at(b - a, Vector3.UP),
		(a + b) * 0.5
	)

	_fest("leine", "rr_leine", lage, "", Vector3(1, 1, lang / 3.0))


# --------------------------------------------------------------------
# Abbaufläche
# --------------------------------------------------------------------

func _feld() -> void:
	# Der Gipfel gehört dem Lidar. Die Tunnelachse verläuft auf der
	# gegenüberliegenden Hälfte des Asteroiden parallel zum Schiff.
	_reservieren(_gipfel, Vector2(0.7, 0.7))

	var seite := -1.0 if _gipfel.x >= _felsmitte.x else 1.0
	var tx := _felsmitte.x + seite * 5.25
	var einlauf := _auf_fels(tx, 19.2)

	if einlauf.is_empty():
		for p: Vector3 in _plaetze:
			if absf(p.x - tx) < 0.55 and absf(p.z - _p(0, 0, 19.2).z) < 2.0:
				einlauf = [p, Vector3.UP]
				break

	if einlauf.is_empty():
		push_error("Abbaustation: Kein tragfähiger Platz am Trichter.")
		return

	var start: Vector3 = einlauf[0]
	var hoehe := start.y

	# Genügend Bodenfreiheit auch über einer Wölbung im Förderweg.
	for i: int in 33:
		var q := _auf_fels(
			start.x,
			_l.plan.mitte - start.z - float(i) * 0.5
		)
		if not q.is_empty():
			var punkt: Vector3 = q[0]
			hoehe = maxf(hoehe, punkt.y)

	_tunnel = _ort(Vector3(start.x, hoehe + 2.0, start.z))
	_reservieren(
		_tunnel.origin + Vector3(0, 0, 8.25),
		Vector2(4.2, 20.1)
	)

	_tunnel_bauen()
	_lidar()

	var innen := -seite
	var bohr := _platz(
		start + Vector3(innen * 5.45, 0, -1.1),
		Vector2(2.6, 2.6)
	)
	if bohr == Vector3.INF:
		push_error("Abbaustation: Kein Platz für die Bohrlafette.")
		return

	_bohrer(bohr)

	var arm := _platz(
		bohr + Vector3(innen * 4.3, 0, 0.5),
		Vector2(1.4, 1.4)
	)
	if arm == Vector3.INF:
		push_error("Abbaustation: Kein Platz für den Fräsarm.")
		return

	_armort = arm - Vector3.UP * 0.16

	# Sockel und Bedienpult bilden eine Arbeitsstelle.
	# Die 2,2 m sind der Abstand ihrer Mittelpunkte.
	var pult := _pultplatz(arm)

	if pult == Vector3.INF:
		push_error("Abbaustation: Kein Platz für das Armpult.")
		return

	_fest("p_arm", "ab_armpult", _boden(pult))
	_anschluss("p_arm", pult + Vector3(0, 0.09, 0.25))
	_anschluss("arm", _armort + Vector3(0.42, 0.17, 0.35))

	var ader := _platz(
		arm + Vector3(0, 0, 4.0),
		Vector2(2.2, 1.6), arm, 3.0, 5.0
	)

	var adern: Array[Node3D] = []
	if ader != Vector3.INF:
		adern.push_back(_ader("ader_arm", ader, false))
	else:
		push_error("Abbaustation: Keine Erzader in Armreichweite.")

	var schalter := _platz(
		start + Vector3(innen * 4.1, 0, 2.2),
		Vector2(0.7, 0.5)
	)
	if schalter != Vector3.INF:
		_fest("tunnel", "tt_schalter", _boden(schalter))
		_anschluss("tunnel", schalter + Vector3(0, 0.15, 0.19))

	var mast := _platz(
		_felsmitte + Vector3(innen * 4.7, 2.0, -4.8),
		Vector2(2.0, 3.6)
	)
	if mast != Vector3.INF:
		_mast(mast)

	var rover := _platz(
		_felsmitte + Vector3(innen * 4.0, 2.0, 4.4),
		Vector2(1.6, 3.2)
	)
	if rover != Vector3.INF:
		_rover(rover)

	var zweite := _platz(
		_felsmitte + Vector3(0, 2.0, 6.0),
		Vector2(2.2, 1.6)
	)
	if zweite != Vector3.INF:
		adern.push_back(_ader("ader_2", zweite, false))

	# Vom Schiff aus liegt diese Ader hinter dem höchsten Rücken.
	var verborgen := _platz(
		_gipfel + Vector3(5.3, -1.3, -2.0),
		Vector2(2.2, 1.6)
	)
	if verborgen != Vector3.INF:
		adern.push_back(_ader("ader_verborgen", verborgen, true))

	teile["adern"] = adern

	var schild := _platz(
		bohr + Vector3(0, 0, -3.2),
		Vector2(2.4, 0.25)
	)
	if schild != Vector3.INF:
		_fest("schutz", "ab_schuttschild", _boden(schild))

	_flutlicht("licht_bohrer", bohr, Vector3(3.4, 0, -3.6))
	_flutlicht("licht_trichter", start, Vector3(innen * 4.8, 0, -4.0))

	# Der Außenverteiler sitzt an der Bordwand neben der Luke.
	_verteiler = _z.verteiler(
		"v_fels", "v_fels.ein",
		_xf(5.55, 1.38, 17.2, -90),
		"", [], "Verteiler Abbaufläche"
	)
	_verteiler.node.set_meta("draussen", true)
	teile["v_fels"] = _verteiler.node


func _pultplatz(arm: Vector3) -> Vector3:
	var halbe := Vector2(0.4, 0.31)

	for i: int in 32:
		var a := TAU * float(i) / 32.0
		var x := arm.x + 2.2 * cos(a)
		var z := arm.z + 2.2 * sin(a)
		var q := _auf_fels(x, _l.plan.mitte - z)

		if q.is_empty():
			continue

		var p: Vector3 = q[0]
		var n: Vector3 = q[1]
		if n.y < 0.65:
			continue

		var r := _rechteck(p, halbe * 2.0)
		var passt := true

		# Das letzte reservierte Rechteck ist der eigene Armsockel.
		for j: int in range(_belegt.size() - 1):
			if _belegt[j].grow(LUFT).intersects(r):
				passt = false
				break

		if passt:
			_belegt.push_back(r)
			return p

	return Vector3.INF


func _bohrer(p: Vector3) -> void:
	var xf := _boden(p, 0.18)
	_fest("bohrer", "ab_lafette", xf)
	_fest("bohrloch", "ab_bohrloch", _ort(p - Vector3.UP * 0.09))

	_beweglich(
		"gestaenge", "ab_bohrgestaenge",
		xf.translated_local(Vector3(0, 0.43, 0))
	)

	_anschluss("bohrer", xf * Vector3(-0.61, 0.64, 0.38))


func _ader(key: String, p: Vector3, verborgen: bool) -> Node3D:
	var q := _auf_fels(p.x, _l.plan.mitte - p.z)
	var n: Vector3 = q[1] if not q.is_empty() else Vector3.UP
	var b := MeshKit.basis_y(n)

	# So tief einsinken, dass auch der Rand auf gewölbtem Fels aufliegt.
	var tief := 0.035
	for i: int in 12:
		var w := TAU * float(i) / 12.0
		var rand := p + b * Vector3(cos(w) * 0.95, 0, sin(w) * 0.68)
		var u := _auf_fels(rand.x, _l.plan.mitte - rand.z)
		if not u.is_empty():
			tief = maxf(tief, (rand - (u[0] as Vector3)).dot(n) - 0.1)
	var xf := Transform3D(b, p - n * minf(tief, 0.17))

	var a := _fest(key, "ab_ader", xf)
	a.set_meta("verborgen", verborgen)
	a.set_meta("entdeckt", not verborgen)
	a.visible = not verborgen
	return a


func _lidar() -> void:
	var xf := _boden(_gipfel, 0.12)
	_fest("lidar", "li_sockel", xf)
	_beweglich(
		"lidarkopf", "li_kopf",
		xf.translated_local(Vector3(0, 1.3, 0))
	)
	_anschluss("lidar", xf * Vector3(0, 0.90, 0.16))


func _mast(p: Vector3) -> void:
	var fuss := _boden(p, 0.15)
	_fest("mast", "ma_fuss", fuss)
	_anschluss("mast", fuss * Vector3(-0.43, 0.17, 0.20))

	var glieder: Array[Node3D] = []
	var gelenk := fuss * Vector3(0, 0.8, 0)

	# Absolute Neigungen. Die Glieder liegen im Zickzack übereinander.
	var neigungen: Array[float] = [81.0, -81.0, 81.0]

	for i: int in 3:
		var basis := Basis(Vector3.RIGHT, deg_to_rad(neigungen[i]))
		var xf := Transform3D(basis, gelenk)
		var n := _beweglich("", "ma_glied", xf)
		glieder.push_back(n)
		gelenk = xf * Vector3(0, 2.8, 0)

	teile["mastglieder"] = glieder

	_beweglich(
		"mastspitze", "ma_spitze",
		Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-81.0)), gelenk)
	)

	# Im gefalteten Zustand bleibt die Abspannung verstaut.
	teile["abspannung"] = []


func _rover(p: Vector3) -> void:
	var xf := _ort(p + Vector3.UP * 0.22)

	var rumpf := _beweglich("rover", "kl_rumpf", xf)
	var sohle := _beweglich(
		"sohle", "kl_sohle",
		xf.translated_local(Vector3(0, -0.11, 0))
	)

	var hals := xf.translated_local(Vector3(0, 0.55, -1.0))
	var kopf := _beweglich("roverkopf", "kl_kopf", hals)

	var fuehler: Array[Node3D] = []

	for d: float in [-1.0, 1.0]:
		var f := _beweglich(
			"", "kl_fuehler",
			hals * Transform3D(
				Basis(Vector3.BACK, deg_to_rad(-d * 14.0)),
				Vector3(d * 0.17, 0.27, -0.05)
			)
		)
		fuehler.push_back(f)

	teile["fuehler"] = fuehler

	var greifer := _beweglich(
		"greifer", "kl_greifer",
		xf.translated_local(Vector3(0, 0.15, -1.15))
	)

	teile["roverteile"] = [
		rumpf, sohle, kopf, fuehler[0], fuehler[1], greifer,
	]


func _tunnel_bauen() -> void:
	# Lokales -Z zeigt zur Bohrstelle, +Z zum Sammelkorb.
	var trichter := _tunnel.translated_local(Vector3(0, 0, -1.15))
	_fest("trichter", "tt_trichter", trichter)

	var ringe: Array[Node3D] = []
	var gestelle: Array[Node3D] = []

	for i: int in 6:
		var z := float(i) * 3.0
		var ring := _fest(
			"", "tt_ring",
			_tunnel.translated_local(Vector3(0, 0, z))
		)
		ringe.push_back(ring)

		if i < 5:
			var g := _fest(
				"", "tt_gestell",
				_tunnel.translated_local(Vector3(0, -1.10, z + 1.5))
			)
			gestelle.push_back(g)

	teile["ringe"] = ringe
	teile["gestelle"] = gestelle

	var korb := _tunnel.translated_local(Vector3(0, 0, 16.55))
	_fest("korb", "tt_korb", korb)

	var leser := korb * Transform3D(
		Basis(Vector3.UP, -PI * 0.5),
		Vector3(1.52, -0.08, -0.85)
	)
	_fest("leser_korb", "sc_leser", leser)
	_anschluss("leser_korb", leser * Vector3(0, 0.14, 0.03))


func _flutlicht(key: String, ziel: Vector3, versatz: Vector3) -> void:
	var p := _platz(ziel + versatz, Vector2(1.2, 0.8))
	if p == Vector3.INF:
		return

	var mitte := p + Vector3.UP * 0.75
	var richtung := ziel + Vector3.UP * 0.85 - mitte
	richtung.y = 0.0

	if richtung.length_squared() < 0.001:
		richtung = Vector3.FORWARD

	var xf := Transform3D(
		Basis.looking_at(richtung.normalized(), Vector3.UP),
		mitte
	)
	var n := _fest(key, "bs_flutlicht", xf)
	_anschluss(key, xf * Vector3(0, -0.80, 0))

	var licht := SpotLight3D.new()
	licht.light_color = Color("ffe6bb")
	licht.light_energy = 0.0
	licht.spot_range = 17.0
	licht.spot_angle = 38.0
	licht.spot_attenuation = 0.75
	licht.shadow_enabled = true
	licht.position = xf * Vector3(0, 0.52, -0.46)
	licht.basis = Basis.looking_at(
		ziel + Vector3.UP * 0.8 - licht.position,
		Vector3.UP
	)
	licht.set_meta("draussen", true)

	_l.add_child(licht)
	_lampen.push_back(licht)
	n.set_meta("lampe", licht)
	teile[key + "_lampe"] = licht


# --------------------------------------------------------------------
# Fräsarm
# --------------------------------------------------------------------

func _arm_bauen() -> void:
	var pfad := "res://world/abbau_arm.gd"

	if not _anschluesse.has("arm"):
		return

	if not ResourceLoader.exists(pfad):
		# Vorläufiger Sockel, solange die Armsteuerung noch fehlt.
		var sockel := _fest(
			"arm", "ab_arm_sockel", _ort(_armort)
		)
		var m := sockel.get_child(
			sockel.get_child_count() - 1
		) as MeshInstance3D
		_l.sight.add(sockel, "")
		_l.cutter._register(sockel, m)
		return

	var werft := _l as Werft
	var kran := Ship.new()
	kran.level = _l
	kran.title = "Fräsarm"
	kran.parked = true

	var skript := load(pfad) as GDScript
	var arm := skript.new() as ShipArm

	kran.arm = arm
	arm.ship = kran
	arm.transform = _ort(_armort)
	arm.park = Vector3(0, 2.6, 2.9)
	arm.set_meta("draussen", true)

	if teile.has("ader_arm"):
		var ader: Node3D = teile["ader_arm"]
		var d := ader.position - _armort
		arm.park = Vector3(d.x, 2.6, d.z).limit_length(5.5)

	werft.kran = kran
	_l.add_child(arm)

	teile["arm"] = arm.parts[0]
	teile["fraesarm"] = arm
	teile["armteile"] = arm.parts

	if arm.parts.size() >= 5:
		teile["walze"] = arm.parts[4]

	# Pruefschiff ruft anschließend genau einmal arm.enlist() auf.


# --------------------------------------------------------------------
# Stromversorgung
# --------------------------------------------------------------------

func _leitungen() -> void:
	# Die Dosen sitzen mit ihrem Rücken unmittelbar an der Raumwand.
	# d_innen.u und d_aussen.l sind bereits vom Plan belegt.
	_innen = _p(-2.05, 1.50, 20.545)
	_ausgang = _p(3.145, 1.40, 14.60)

	_innenleitung("funk", "r", 1.66)
	_innenleitung("schirm", "r", 1.76)
	_innenleitung("fernseher", "l", 1.67)
	_innenleitung("fueller", "l", 1.77)
	_innenleitung("stase", "l", 1.71)
	_innenleitung("leser_bruecke", "o", 1.81)
	_innenleitung("erzlager", "o", 1.85)

	if _verteiler == null:
		return

	# Der Strang folgt der oberen Kante der Außenluke.
	_z.kabel("d_aussen.r", "v_fels.ein", [
		_ausgang + Vector3(0, 0, -0.25),
		_p(3.145, 1.40, 16.62),
		_p(3.145, 0.51, 16.62),
		_p(3.65, 0.51, 16.62),
		_p(4.25, 0.51, 16.62),
		_p(5.55, 0.51, 16.62),
		_p(5.55, 0.78, 16.95),
	], 0.043)

	var aussen: Array[String] = [
		"bohrer", "arm", "p_arm", "tunnel", "lidar",
		"mast", "leser_korb", "licht_bohrer", "licht_trichter",
	]

	for i: int in aussen.size():
		var key := aussen[i]
		if not _anschluesse.has(key):
			continue

		var ziel: Vector3 = _anschluesse[key]
		var stufe := float(i) * 0.085
		var aus := _p(5.55, 1.95, 17.45 - float(i) * 0.062)
		var weg: Array[Vector3] = [aus]

		if key == "leser_korb":
			# Außen am Gestell entlang, außerhalb der freien Öffnung.
			var y := _tunnel.origin.y + 2.35
			var seitlich := _tunnel.origin.x + 2.23
			weg.push_back(Vector3(aus.x + 0.25, y, aus.z))
			weg.push_back(Vector3(seitlich, y, aus.z))
			weg.push_back(Vector3(seitlich, y, ziel.z))
			weg.push_back(Vector3(ziel.x, y, ziel.z))
		else:
			# In einem Bogen über den Tunnel, danach flach auf dem Fels.
			var hoch := _tunnel.origin.y + 2.35 + stufe * 0.6
			var drueben := _tunnel.origin.x + 2.4 + stufe
			weg.push_back(Vector3(aus.x + 0.25 + stufe, hoch, aus.z))
			weg.push_back(Vector3(drueben, hoch, aus.z))
			_ueber_fels(weg, Vector3(drueben, 0, aus.z), Vector3(ziel.x, 0, aus.z))
			_ueber_fels(weg, Vector3(ziel.x, 0, aus.z), Vector3(ziel.x, 0, ziel.z))
		weg.push_back(ziel)

		_kabel("v_fels.a%d" % (i + 1), key + ".strom", weg, 0.030)

	# Die Ringpakete sind über den Längsstrang des Tunnels verbunden.
	if _anschluesse.has("tunnel"):
		var schalter: Vector3 = _anschluesse["tunnel"]
		var beginn := _tunnel * Vector3(-1.55, -0.46, 0)
		var strecke: Array[Vector3] = [
			schalter,
			Vector3(schalter.x, beginn.y, schalter.z),
			Vector3(beginn.x, beginn.y, schalter.z),
			beginn,
		]

		for i: int in range(1, 6):
			strecke.push_back(
				_tunnel * Vector3(-1.55, -0.46, float(i) * 3.0)
			)

		_kabel("tunnel.strom", "tunnel.ringe", strecke, 0.035)


## Punkte dicht über dem Fels, damit ein Kabel aufliegt statt zu schweben.
func _ueber_fels(weg: Array[Vector3], von: Vector3, nach: Vector3) -> void:
	var zahl := maxi(1, ceili(von.distance_to(nach) / 1.3))
	for i: int in range(zahl + 1):
		var oben := -INF
		for k: int in [-1, 0, 1]: # auch kleine Buckel zwischen den Punkten
			var p := von.lerp(nach, clampf((float(i) + float(k) * 0.35) / zahl, 0.0, 1.0))
			var q := _auf_fels(p.x, _l.plan.mitte - p.z)
			if not q.is_empty():
				oben = maxf(oben, (q[0] as Vector3).y)
		if oben > -INF:
			var o := von.lerp(nach, float(i) / zahl)
			weg.push_back(Vector3(o.x, oben + 0.05, o.z))


func _innenleitung(key: String, abgang: String, y: float) -> void:
	var ziel: Vector3 = _anschluesse[key]
	var anfang := _innen

	match abgang:
		"r":
			anfang.x -= 0.25
		"l":
			anfang.x += 0.25
		"o":
			anfang.y += 0.25

	var weg: Array[Vector3] = [
		anfang,
		Vector3(anfang.x, y, anfang.z),
		Vector3(ziel.x, y, anfang.z),
		Vector3(ziel.x, y, ziel.z),
		ziel,
	]

	_kabel("d_innen." + abgang, key + ".strom", weg, 0.022)


func _kabel(
	von: String,
	nach: String,
	punkte: Array[Vector3],
	r: float
) -> void:
	var weg: Array[Vector3] = []

	for p: Vector3 in punkte:
		if weg.is_empty() or weg[-1].distance_to(p) > 0.005:
			weg.push_back(p)

	if weg.size() >= 2:
		_z.kabel(von, nach, weg, r)


func _verteiler_anschliessen() -> void:
	if _verteiler == null:
		return

	# Zusatznetz.verteiler legt das Gerät an. Die Verteilung auf
	# die einzelnen Abgänge wird hier ausdrücklich ergänzt.
	var g: Netz.Geraet = _werk.geraete["v_fels"]
	var abgaenge: Array = ["v_fels.ein"]

	for i: int in 10:
		abgaenge.push_back("v_fels.a%d" % (i + 1))

	g.leitet = {"strom": abgaenge}


# --------------------------------------------------------------------
# Geräte und Einstellungen
# --------------------------------------------------------------------

func _stufen(
	namen: Array,
	folgen: Array,
	start := 0,
	schaltet := false
) -> Dictionary:
	var q := {
		"stufen": namen,
		"folge": folgen,
		"start": start,
	}

	if schaltet:
		q["an"] = true

	return q


func _geraet(
	key: String,
	titel: String,
	last: float,
	rang: float,
	einstellungen: Dictionary,
	art := "",
	ein := true
) -> Netz.Geraet:
	if not teile.has(key):
		push_warning("Abbaustation: Gerät fehlt: " + titel)
		return null

	var g := _werk.geraet(key, titel)
	g.node = teile[key]
	g.koerper = true
	g.an = ein

	if key == "rover":
		g.braucht = {}
	else:
		g.braucht = {"strom": key + ".strom"}

	var daten := {
		"titel": titel,
		"last": last,
		"rang": rang,
		"einstellungen": einstellungen,
	}

	_werk.anlegen(g, key if art.is_empty() else art, daten)
	if not key.begins_with("leser_"): # dort zieht man eine Karte durch, B hätte nichts zu tun
		_l.pulte.push_back({"node": g.node, "geraet": g})
	return g


func _schalter(folge_aus: String, folge_ein: String) -> Dictionary:
	return _stufen(
		["aus", "ein"],
		[folge_aus, folge_ein],
		0, true
	)


## Railgun auf dem Dach über dem Leitstand, gesteuert vom Pult an der Heckwand. Stellwerk.bedienen übergibt sie an main.gd.
func _railgun_bauen() -> void:
	var skript := load("res://world/abbau_railgun.gd") as GDScript
	var oben := -INF
	var mitte := _p(0, 0, 17.2)
	for s in _l.cutter.fixed: # Oberkante der Hülle an dieser Stelle
		if is_instance_valid(s.node) and s.node.get_meta("was", "") == "huellenfeld" and s.box.position.x < 0.5 and s.box.end.x > -0.5 and s.box.position.z < mitte.z and s.box.end.z > mitte.z:
			oben = maxf(oben, s.box.end.y)
	if skript == null or oben == -INF:
		push_warning("Abbaustation: kein Platz für die Railgun")
		return
	var r := skript.new() as ShipArm
	r.ship = _l.get("kran")
	r.set("level", _l)
	r.set("haupt", _l.get_parent())
	r.position = Vector3(mitte.x, oben - 0.03, mitte.z)
	_l.add_child(r)
	r.enlist()
	teile["railgun"] = r

	# Vom Außenverteiler über die Bordwand aufs Dach, vom Dosenabgang an der Heckwand entlang zum Pult.
	var stecker: Vector3 = r.position + Vector3(0.95, 0.2, 0)
	var rand := _p(5.62, 0, 17.95)
	_kabel("v_fels.a10", "railgun.strom", [
		_p(5.55, 1.95, 17.45 + 0.05), Vector3(rand.x, 2.25, rand.z), Vector3(rand.x, oben - 1.75, rand.z), Vector3(rand.x - 1.75, oben + 0.05, rand.z),
		Vector3(stecker.x + 0.5, oben + 0.05, rand.z), Vector3(stecker.x + 0.5, oben + 0.05, stecker.z), Vector3(stecker.x + 0.1, oben + 0.17, stecker.z), stecker], 0.03)
	_kabel("d_aussen.u", "p_railgun.strom", [
		_ausgang + Vector3(0, -0.25, 0), _p(3.145, 0.95, 14.60), _p(3.145, 0.95, 13.86), _p(1.5, 0.95, 13.86), _p(1.5, -1.05, 13.86), _p(1.5, -1.05, 14.0)], 0.022)

	# Eisenerz oder ein Geschoss am Trichter loslassen lädt nach.
	var takt := Timer.new()
	takt.wait_time = 0.2
	takt.autostart = true
	_l.add_child(takt)
	takt.timeout.connect(func() -> void:
		var pult: Variant = teile.get("p_railgun")
		if not is_instance_valid(pult) or not is_instance_valid(r) or not is_instance_valid(_l.player):
			return
		var maul: Vector3 = (pult as Node3D).global_transform * Vector3(0.33, 1.05, 0.05)
		for l: Loot in Loot.all:
			if l.id in ["ab_erz_eisen", "rg_geschoss"] and l != _l.player.held and l.global_position.distance_to(maul) < 0.5 and r.call("nachfuellen", l):
				_werk.gemeldet.emit("Magazin: %d von 12 Schuss" % int(r.get("schuss")))
				return)


func _geraete() -> void:
	_geraet("bohrer", "Bohrlafette", 14.0, 72.0, {
		"Gang": _stufen(
			["aus", "langsam", "schnell"],
			["Gestänge steht", "Langsamer Vorschub", "Schneller Vorschub"]
		),
	})

	_geraet("arm", "Fräsarm", 10.0, 73.0, {
		"Antrieb": _schalter("Arm steht", "Arm betriebsbereit"),
	}, "fraesarm", false)

	var pult := _geraet("p_arm", "Armpult", 1.0, 20.0, {}, "kranpult")
	if pult:
		pult.pult = "arm"
		pult.steuert = ["arm"]

	if teile.has("railgun"):
		var kanone := _werk.geraet("railgun", "Railgun")
		kanone.node = (teile["railgun"] as ShipArm).parts[1]
		kanone.koerper = true
		kanone.braucht = {"strom": "railgun.strom"}
		_werk.anlegen(kanone, "railgun", {"titel": "Railgun", "last": 9.0, "rang": 71.0, "einstellungen": {}})
		(teile["railgun"] as Node).set("geraet", kanone)
		var kp := _geraet("p_railgun", "Railgun-Pult", 1.0, 21.0, {}, "kranpult")
		if kp:
			kp.set_meta("rig", teile["railgun"])
			kp.set_meta("hinweis", "B: Railgun steuern")

	_geraet("tunnel", "Traktortunnel", 12.0, 74.0, {
		"Zug": _stufen(
			["aus", "zum Korb", "zum Trichter"],
			["Kein Zug", "Fördert zum Korb", "Fördert zum Trichter"]
		),
	})

	_geraet("lidar", "Lidar", 4.0, 40.0, {
		"Abtastung": _stufen(
			["aus", "grob", "fein"],
			["Keine Messung", "Erfasst den Fels", "Sucht verborgene Adern"]
		),
	})

	_geraet("mast", "Antennenmast", 2.0, 35.0, {
		"Stellung": _stufen(
			["eingeklappt", "ausgefahren"],
			["Antenne liegt an", "Antenne richtet sich auf"]
		),
	})

	_geraet("rover", "Kleberover", 0.0, 50.0, {
		"Auftrag": _stufen(
			["parken", "Runde fahren", "Erz sammeln"],
			["Bleibt stehen", "Fährt über den Fels", "Sammelt lose Erzstücke"]
		),
	})

	_geraet("funk", "Funkgerät", 3.0, 45.0, {
		"Betrieb": _schalter("Funk aus", "Empfang ein"),
		"Kanal": _stufen(
			["Händler", "Leitstelle", "Peilung"],
			["Handelsfunk", "Stationsfunk", "Peilsignal"]
		),
		"Lautstärke": _stufen(
			["leise", "laut"],
			["Leise Wiedergabe", "Laute Wiedergabe"]
		),
	}, "funkgeraet", false)

	_geraet("stase", "Stasefeld", 12.0, 61.0, {
		"Feld": _stufen(
			["aus", "träge", "voll"],
			["Loses treibt frei", "Alles im Rahmen kriecht höchstens 6 cm/s", "Alles im Rahmen steht still, auch Bruchstücke"]
		),
	}, "stasefeld")

	_geraet("fernseher", "Fernseher", 1.0, 62.0, {
		"Programm": _stufen(
			["aus", "Bohrstelle", "Tunnel", "Rover", "Testbild"],
			["Bild dunkel", "Kamera an der Lafette", "Förderweg",
			"Kamera am Rover", "Bildprüfung"],
			1
		),
	})

	_geraet("schirm", "Leitstandschirm", 2.0, 55.0, {
		"Ansicht": _stufen(
			["aus", "Lidarkarte", "Erzwaage"],
			["Bild dunkel", "Zeigt die Messpunkte", "Zeigt die Korbladung"]
		),
	})

	_geraet("fueller", "Flaschenfüller", 5.0, 48.0, {
		"Betrieb": _schalter("Kompressor steht", "Füllt eingesetzte Flaschen"),
		"Druck": _stufen(
			["150 bar", "200 bar", "300 bar"],
			["Füllt bis 150 bar", "Füllt bis 200 bar", "Füllt bis 300 bar"]
		),
	}, "fueller", false)

	_geraet("leser_bruecke", "Kartenleser", 1.0, 18.0, {})
	_geraet("leser_korb", "Kartenleser", 1.0, 18.0, {})

	for key: String in ["licht_bohrer", "licht_trichter"]:
		if not teile.has(key):
			continue

		var titel := (
			"Flutlicht Bohrstelle"
			if key == "licht_bohrer"
			else "Flutlicht Trichter"
		)

		var g := _geraet(key, titel, 4.0, 65.0, {
			"Licht": _schalter("Dunkel", "Arbeitsfläche beleuchtet"),
		}, "flutlicht", false)

		if g:
			var lampe: SpotLight3D = teile[key + "_lampe"]
			g.folgt = _flutlicht_folgt.bind(lampe)


func _flutlicht_folgt(an: bool, lampe: SpotLight3D) -> void:
	if is_instance_valid(lampe):
		lampe.light_energy = 8.0 if an else 0.0

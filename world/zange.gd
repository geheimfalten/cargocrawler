class_name Zange
extends ShipArm

## SENDA Doppelzange.
##
## Je Seite ein schwenkbarer Lagerbock, vier Kreisbogenabschnitte
## und ein nach innen gerichteter Werkzeugkopf.
##
## Die Glieder sind eigene schneidbare AnimatableBody3D.
## Alle Winkel werden intern im Bogenmass gefuehrt.

const GLIED := 2.62
const ANZAHL := 4
const PRO_SEITE := 6

const HUB := 0.465
const SPITZENLAENGE := 0.96
const MIN_SPALT := 0.036
const MAX_SPALT := 2.05

const MIN_Z := -8.19
const MAX_Z := -6.55
const MAX_X := 0.74

const KARMIN := Color("c82c3d")
const PORZELLAN := Color("e9eeeb")
const NACHT := Color("26313e")
const STAHL := Color("85959b")
const ALU := Color("c4d2d3")
const GUMMI := Color("1c252d")
const LASER := Color("67fff0")
const KUPFER := Color("bd8259")

var halbabstand: float = 3.04
var wurzel_y: float = 0.56
var wurzel_z: float = 1.45

var geraet_id: String = "zange"
var pult_id: String = "p_zange"

var _spalt: Array[float] = [1.043, 1.043]
var _heil: Array[bool] = [true, true]
var _tot: Array[bool] = [false, false]
var _kontakt: Array[Loot] = [null, null]

var _winkel: PackedFloat32Array = PackedFloat32Array()
var _wege: Array[PackedVector3Array] = []
var _lage: Array[Transform3D] = []
var _ziele: Array[Vector3] = []
var _greifpunkt: Array[Vector3] = []
var _shapes: Array = []
var _gestartet: bool = false
var _gemeldet: bool = false
var _alt_strom: Array[bool] = [true, true]
var _offen_fahren: bool = false
var _letzter_griff: bool = false


func _ready() -> void:
	aim = Vector3(0, 0.91, -7.65)
	park = aim
	closed = 0.5
	shut = false

	_winkel.resize(12)

	for seite: int in 2:
		_ziele.push_back(aim)
		_greifpunkt.push_back(Vector3.ZERO)
		_wege.push_back(PackedVector3Array())

		_bock(seite)

		for i: int in ANZAHL:
			_glied(seite, i)

		_kopf(seite)

	add_child(claw)

	for seite: int in 2:
		var pose := _pose(seite, aim, _spalt[seite])
		_setzen(seite, pose, false)

	_mitte()
	_gestartet = true


func enlist() -> void:
	if not solids.is_empty():
		return

	for n: Node3D in parts:
		var mi := n.get_child(n.get_child_count() - 1) as MeshInstance3D
		var s := ship.level.cutter._register(n, mi)
		s.ship = ship
		solids.push_back(s)

	_kaesten()


func _index(seite: int, glied: int) -> int:
	return seite * PRO_SEITE + glied


func spitze(seite: int) -> Node3D:
	return parts[_index(seite, PRO_SEITE - 1)]


func stellung() -> PackedFloat32Array:
	return _winkel.duplicate()


func whole() -> bool:
	return _seite_heil(0) or _seite_heil(1)


func _seite_heil(seite: int) -> bool:
	if not _heil[seite]:
		return false

	for j: int in PRO_SEITE:
		var n := parts[_index(seite, j)]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			return false

	return true


func _strom(seite: int) -> bool:
	if ship == null or ship.level == null:
		return false

	var netz := ship.level.netz

	if netz == null or not netz.bereit:
		return false

	var kopf := "kopf_bb" if seite == 0 else "kopf_sb"

	for id: String in [geraet_id, pult_id, kopf]:
		var g := netz.geraete.get(id) as Netz.Geraet
		if g == null or not g.laeuft:
			return false

	return true


# ---------------------------------------------------------------------------
# Geschlossene Koerper und Gelenke
# ---------------------------------------------------------------------------

func _koerper(
	seite: int,
	kennung: String,
	k: MeshKit,
	formen: Array
) -> void:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	var mi := MeshInstance3D.new()
	mi.mesh = k.commit()
	mi.material_override = Look.variant(0.87, 0.025, 0.046)
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	var liste: Array = []

	for eintrag: Array in formen:
		var cs := CollisionShape3D.new()
		cs.shape = eintrag[0] as Shape3D
		cs.transform = eintrag[1]
		n.add_child(cs)
		liste.push_back(cs)

	n.add_child(mi)

	var suffix := "_bb" if seite == 0 else "_sb"
	n.set_meta("was", kennung)
	n.set_meta("bau_id", kennung + suffix)
	n.set_meta("raum", "#haut")
	n.set_meta("draussen", true)
	n.set_meta("zangenseite", seite)

	add_child(n)
	parts.push_back(n)
	_shapes.push_back(liste)
	_lage.push_back(Transform3D.IDENTITY)


static func _boxform(p: Vector3, mass: Vector3) -> Array:
	var f := BoxShape3D.new()
	f.size = mass
	return [f, Transform3D(Basis.IDENTITY, p)]


static func _zylinderform(
	p: Vector3,
	r: float,
	h: float,
	d: Vector3 = Vector3.UP
) -> Array:
	var f := CylinderShape3D.new()
	f.radius = r
	f.height = h
	return [f, Transform3D(MeshKit.basis_y(d), p)]


static func _ringlager(
	k: MeshKit,
	p: Vector3,
	ra: float,
	ri: float,
	h: float,
	c: Color
) -> void:
	var t := h * 0.5

	k.mat(c, 0.73, 0.32)
	k.push(p)
	k.lathe(PackedVector2Array([
		Vector2(ri, -t),
		Vector2(ra - 0.014, -t),
		Vector2(ra, -t + 0.014),
		Vector2(ra, t - 0.014),
		Vector2(ra - 0.014, t),
		Vector2(ri, t),
		Vector2(ri, -t)
	]), 32)
	k.pop()


static func _zylinder(
	k: MeshKit, p: Vector3,
	d: Vector3, r: float, h: float,
	c: Color, n: int = 16,
	r2: float = -1.0
) -> void:
	k.mat(c, 0.63, 0.34)
	k.push_dir(p, d).cyl(r, h, n, 0.009, r2).pop()


static func _auge(k: MeshKit) -> void:
	# Mittleres Auge zwischen den beiden Gabelwangen des Vorgaengers.
	_ringlager(k, Vector3.ZERO, 0.266, 0.111, 0.174, NACHT)

	k.mat(STAHL, 0.73, 0.34)
	k.box(Vector3(0.325, 0.164, 0.334), 0.017,
		Vector3(0, 0, -0.391))


static func _gabel(k: MeshKit, z: float, c: Color) -> void:
	# Mittleres Auge 174 mm, lichte Gabelweite 178 mm.
	# Damit bleiben oben und unten jeweils 2 mm Lagerluft.
	const WANGE := 0.103
	const MITTE := 0.1405
	const BOLZEN := 0.109
	const BOHRUNG := 0.111

	for s: float in [-1.0, 1.0]:
		var p := Vector3(0, s * MITTE, z)

		_ringlager(k, p, 0.276, BOHRUNG, WANGE, c)

		k.mat(c, 0.39, 0.42)
		k.box(
			Vector3(0.347, 0.097, 0.344),
			0.014,
			Vector3(0, s * MITTE, z + 0.394)
		)

	# Der durchgehende Bolzen reicht bis in beide Sicherungsköpfe.
	_zylinder(
		k, Vector3(0, 0, z), Vector3.UP,
		BOLZEN, 0.420, STAHL, 32
	)

	for s: float in [-1.0, 1.0]:
		_zylinder(
			k, Vector3(0, s * 0.217, z),
			Vector3.UP, 0.173, 0.046, ALU, 20
		)

		k.mat(NACHT, 0.53, 0.39)
		k.push(Vector3(0, s * 0.247, z))
		k.cyl(0.092, 0.025, 6, 0.005)
		k.pop()


func _bock(seite: int) -> void:
	var k := MeshKit.new()

	# Gemeinsame X-Achse mit den beiden feststehenden Lageraugen.
	_zylinder(
		k, Vector3.ZERO, Vector3.RIGHT,
		0.112, 0.953, STAHL, 32
	)

	for s: float in [-1.0, 1.0]:
		_zylinder(
			k, Vector3(s * 0.492, 0, 0),
			Vector3.RIGHT, 0.153, 0.061, ALU, 20
		)

	# Der mittlere Lagerkörper endet 2 mm vor jeder festen Wange.
	_zylinder(
		k, Vector3.ZERO, Vector3.RIGHT,
		0.157, 0.665, KARMIN, 32
	)

	# Kurzer Hals zwischen Neigeachse und Drehgelenk.
	# Die Unterseite bleibt oberhalb des festen Drehkranzes.
	var unten := 0.133
	var oben := HUB - 0.184

	if oben > unten:
		_zylinder(
			k, Vector3.UP * ((unten + oben) * 0.5),
			Vector3.UP, 0.151, oben - unten,
			KARMIN, 24
		)

	k.push(Vector3.UP * HUB)
	_gabel(k, 0.0, KARMIN)

	# Hinterer Steg verbindet die zwei Gabelwangen.
	k.mat(KARMIN, 0.31, 0.36)
	k.box(
		Vector3(0.298, 0.206, 0.129),
		0.022, Vector3(0, 0, 0.465)
	)

	# Leuchtring sitzt im oberen Lagerdeckel.
	k.mat(LASER, 0.08, 0.22, 1.15)
	k.push(Vector3(0, 0.201, 0))
	k.torus(0.216, 0.018, 32, 8)
	k.pop()

	k.pop()

	_koerper(seite, "zange_lagerbock", k, [
		_zylinderform(Vector3.ZERO, 0.112, 0.953, Vector3.RIGHT),
		_zylinderform(Vector3.ZERO, 0.157, 0.665, Vector3.RIGHT),
		_zylinderform(
			Vector3.UP * ((unten + oben) * 0.5),
			0.151, maxf(0.01, oben - unten)
		),
		_zylinderform(Vector3.UP * HUB, 0.276, 0.519),
		_boxform(
			Vector3(0, HUB, 0.391),
			Vector3(0.347, 0.378, 0.344)
		)
	])


func _glied(seite: int, i: int) -> void:
	var k := MeshKit.new()
	var c := KARMIN if i == 2 else PORZELLAN
	var breite := 0.772 - 0.063 * float(i)
	var laenge := GLIED - 0.974

	_auge(k)
	_gabel(k, -GLIED, STAHL if i != 2 else KARMIN)

	k.mat(NACHT, 0.52, 0.37)
	k.box(
		Vector3(breite * 0.76, 0.269, laenge),
		0.041, Vector3(0, -0.022, -GLIED * 0.5)
	)

	# Die Deckschale ist entlang des Fluegels leicht abgeschraegt.
	var a := breite * 0.5
	var b := breite * 0.414

	k.mat(c, 0.24, 0.34)
	k.push(Vector3(0, 0.157, -GLIED * 0.5),
		Vector3(90, 0, 0))

	k.extrude(PackedVector2Array([
		Vector2(-a + 0.081, laenge * 0.5),
		Vector2(a - 0.081, laenge * 0.5),
		Vector2(a, laenge * 0.5 - 0.117),
		Vector2(b, -laenge * 0.5 + 0.091),
		Vector2(b - 0.08, -laenge * 0.5),
		Vector2(-b + 0.08, -laenge * 0.5),
		Vector2(-b, -laenge * 0.5 + 0.091),
		Vector2(-a, laenge * 0.5 - 0.117)
	]), 0.101, 0.014)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(KARMIN, 0.33, 0.38)
		k.box(
			Vector3(0.087, 0.173, laenge - 0.115),
			0.024,
			Vector3(s * breite * 0.393, -0.037, -GLIED * 0.5)
		)

		for j: int in 3:
			var z := -0.78 - j * 0.53
			_zylinder(k, Vector3(s * breite * 0.268, 0.215, z),
				Vector3.UP, 0.036, 0.034, STAHL, 8)

	# Zwei Kabelschellen auf der Oberseite.
	for z: float in [-0.636, -GLIED + 0.636]:
		k.mat(STAHL, 0.73, 0.35)
		k.box(Vector3(0.137, 0.087, 0.085), 0.011,
			Vector3(0, 0.244, z))

		k.push_dir(Vector3(0, 0.314, z), Vector3.BACK)
		k.lathe(PackedVector2Array([
			Vector2(0.033, -0.024),
			Vector2(0.053, -0.024),
			Vector2(0.053, 0.024),
			Vector2(0.033, 0.024),
			Vector2(0.033, -0.024)
		]), 12)
		k.pop()

	_koerper(seite, "zange_glied_%d" % (i + 1), k, [
		_boxform(
			Vector3(0, 0.022, -GLIED * 0.5),
			Vector3(breite, 0.385, laenge)
		),
		_zylinderform(Vector3.ZERO, 0.267, 0.175),
		_zylinderform(Vector3(0, 0, -GLIED), 0.278, 0.514),
		_boxform(Vector3(0, 0, -0.38), Vector3(0.335, 0.17, 0.362)),
		_boxform(Vector3(0, 0, -GLIED + 0.38),
			Vector3(0.357, 0.394, 0.362))
	])


func _kopf(seite: int) -> void:
	var k := MeshKit.new()

	_auge(k)

	_zylinder(k, Vector3(0, 0, -0.439), Vector3.FORWARD,
		0.231, 0.302, KARMIN, 16)

	_zylinder(k, Vector3(0, 0, -0.691), Vector3.FORWARD,
		0.205, 0.222, PORZELLAN, 16, 0.139)

	_zylinder(k, Vector3(0, 0, -0.826), Vector3.FORWARD,
		0.114, 0.088, KUPFER, 16)

	# Zwei dunkle Greifbacken lassen eine Schweissduese frei.
	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.07, 0.74)
		k.box(
			Vector3(0.321, 0.127, 0.168), 0.021,
			Vector3(0, s * 0.121, -0.876)
		)

	k.mat(LASER, 0.09, 0.19, 2.24)
	k.push_dir(Vector3(0, 0, -0.902), Vector3.FORWARD)
	k.cyl(0.049, 0.105, 12, 0.007)
	k.pop()

	_zylinder(k, Vector3(0, 0.247, -0.426),
		Vector3.UP, 0.087, 0.164, STAHL, 12)

	k.mat(KUPFER, 0.74, 0.33)
	k.push_dir(Vector3(0, 0.33, -0.426), Vector3.UP)
	k.torus(0.061, 0.013, 16, 6)
	k.pop()

	_koerper(seite, "zange_brenner", k, [
		_zylinderform(Vector3.ZERO, 0.267, 0.175),
		_zylinderform(Vector3(0, 0, -0.547),
			0.231, 0.524, Vector3.FORWARD),
		_boxform(Vector3(0, 0, -0.876),
			Vector3(0.321, 0.369, 0.168))
	])


# ---------------------------------------------------------------------------
# Inverse Kinematik
# ---------------------------------------------------------------------------

func _pose(seite: int, ziel: Vector3, spalt: float) -> Dictionary:
	var s := -1.0 if seite == 0 else 1.0
	var basispunkt := Vector3(halbabstand * s, wurzel_y, wurzel_z)

	var vor := wurzel_z - ziel.z
	var hoch := ziel.y - wurzel_y
	var radius := sqrt(vor * vor + hoch * hoch)
	var neigung := atan2(hoch, vor) - asin(clampf(HUB / radius, -1.0, 1.0))
	var ebene := Basis(Vector3.RIGHT, neigung)

	var strecke := sqrt(maxf(0.01, radius * radius - HUB * HUB))
	var dx := ziel.x + s * (spalt + SPITZENLAENGE) - basispunkt.x
	var sehne := sqrt(dx * dx + strecke * strecke)

	if sehne > GLIED * 4.0 - 0.016:
		return {}

	# Vier gleiche Glieder auf einem Kreisbogen.
	# Sehne = 4 L cos(delta/2) cos(delta).
	var lo := 0.0
	var hi := 1.08

	for i: int in 19:
		var delta := (lo + hi) * 0.5
		var d := 4.0 * GLIED * cos(delta * 0.5) * cos(delta)
		if d > sehne:
			lo = delta
		else:
			hi = delta

	var delta := (lo + hi) * 0.5
	var richtung := atan2(dx, strecke)
	var p := basispunkt + ebene * Vector3.UP * HUB

	var xf: Array[Transform3D] = []
	var winkel := PackedFloat32Array()
	var weg := PackedVector3Array()

	xf.push_back(Transform3D(ebene, basispunkt))
	winkel.push_back(neigung)

	# Vom festen Stecker am Drehkranz zum beweglichen Lager.
	weg.push_back(Vector3(s * halbabstand, 0.34, wurzel_z + 0.398))
	weg.push_back(basispunkt + ebene * Vector3(0, 0.346, 0.305))
	weg.push_back(p + ebene * Vector3(0, 0.337, 0))

	var letzter := 0.0

	for i: int in ANZAHL:
		var a := richtung + s * (1.5 - float(i)) * delta
		var b := ebene * Basis(Vector3.UP, -a)

		xf.push_back(Transform3D(b, p))
		winkel.push_back(a - letzter)
		letzter = a

		weg.push_back(p + b * Vector3(0, 0.314, -0.636))
		weg.push_back(p + b * Vector3(0, 0.314, -GLIED + 0.636))

		p += b * Vector3.FORWARD * GLIED
		weg.push_back(p + ebene * Vector3(0, 0.337, 0))

	# Der letzte Drehantrieb haelt die Greifbacken parallel.
	var kopfwinkel := -s * PI * 0.5
	var kopf := ebene * Basis(Vector3.UP, -kopfwinkel)

	xf.push_back(Transform3D(kopf, p))
	winkel.push_back(kopfwinkel - letzter)

	weg.push_back(p + kopf * Vector3(0, 0.33, -0.426))

	var greif := p + kopf * Vector3.FORWARD * SPITZENLAENGE

	return {
		"xf": xf,
		"winkel": winkel,
		"weg": weg,
		"greif": greif,
		"ziel": ziel,
		"spalt": spalt
	}


func kabelweg(seite: int) -> PackedVector3Array:
	return _wege[seite].duplicate()


func _setzen(seite: int, pose: Dictionary, melde_kabel: bool = true) -> void:
	if pose.is_empty():
		return

	var xf: Array[Transform3D] = pose.xf
	var winkel: PackedFloat32Array = pose.winkel

	for i: int in PRO_SEITE:
		var index := _index(seite, i)
		var n := parts[index]

		if is_instance_valid(n):
			n.transform = xf[i]

		_lage[index] = xf[i]
		_winkel[index] = winkel[i]

	_wege[seite] = pose.weg
	_ziele[seite] = pose.ziel
	_spalt[seite] = float(pose.spalt)
	_greifpunkt[seite] = pose.greif

	if melde_kabel and is_inside_tree():
		var id := "zangenkabel_bb" if seite == 0 else "zangenkabel_sb"
		ship.level.call("kabel_stellen", id, _wege[seite])


func _mitte() -> void:
	if _heil[0] and _heil[1]:
		claw.position = (_greifpunkt[0] + _greifpunkt[1]) * 0.5
	elif _heil[0]:
		claw.position = _greifpunkt[0]
	elif _heil[1]:
		claw.position = _greifpunkt[1]

	var mittel := (_spalt[0] + _spalt[1]) * 0.5
	closed = 1.0 - inverse_lerp(MIN_SPALT, MAX_SPALT, mittel)


func _kaesten() -> void:
	for i: int in solids.size():
		var s := solids[i]
		if s == null or not is_instance_valid(s.mi):
			continue
		if not is_instance_valid(parts[i]):
			continue
		s.box = s.mi.global_transform * s.mi.mesh.get_aabb()


# ---------------------------------------------------------------------------
# Kollisionspruefung
# ---------------------------------------------------------------------------

func _ausschluss(seite: int) -> Array[RID]:
	var ids: Array[RID] = []

	for i: int in PRO_SEITE:
		var n := parts[_index(seite, i)]
		if is_instance_valid(n):
			ids.push_back((n as CollisionObject3D).get_rid())

	if is_instance_valid(held):
		ids.push_back(held.get_rid())

	# Der eigene Lagerbock dreht in seiner vorgesehenen Aufnahme.
	var suffix := "bb" if seite == 0 else "sb"
	var lager := ship.level.call("bauteil", "drehfuss_" + suffix) as CollisionObject3D
	if is_instance_valid(lager):
		ids.push_back(lager.get_rid())

	return ids


func _pruefe(seite: int, pose: Dictionary) -> Dictionary:
	if pose.is_empty():
		return {"blockiert": true}

	var welt := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.exclude = _ausschluss(seite)
	q.collision_mask = 0xffffffff
	q.collide_with_bodies = true
	q.collide_with_areas = false
	q.margin = 0.003

	var xf: Array[Transform3D] = pose.xf

	# Zuerst der Greifkopf. So kann er ein loses Teil erfassen.
	for j: int in range(PRO_SEITE - 1, 0, -1):
		var index := _index(seite, j)
		var formen: Array = _shapes[index]

		for cs: CollisionShape3D in formen:
			var vorher := global_transform * _lage[index] * cs.transform
			var nachher := global_transform * xf[j] * cs.transform

			q.shape = cs.shape
			q.transform = nachher
			q.motion = Vector3.ZERO

			var treffer := welt.intersect_shape(q, 4)

			if not treffer.is_empty():
				var ergebnis: Dictionary = treffer[0]
				var obj: Object = ergebnis.collider

				if j == PRO_SEITE - 1 and obj is Loot:
					var l := obj as Loot
					if not l.freeze:
						return {"blockiert": true, "loot": l}

				return {"blockiert": true}

			var sprung := nachher.origin - vorher.origin
			if sprung.length_squared() > 0.000001:
				q.transform = vorher
				q.motion = sprung

				var anteil := welt.cast_motion(q)
				if anteil.size() >= 2 and anteil[0] < 0.999:
					q.transform = Transform3D(
						nachher.basis,
						vorher.origin + sprung * anteil[1]
					)
					q.motion = Vector3.ZERO

					var info := welt.intersect_shape(q, 4)

					if j == PRO_SEITE - 1:
						for e: Dictionary in info:
							var l := e.collider as Loot
							if l != null and not l.freeze:
								return {"blockiert": true, "loot": l}

					return {"blockiert": true}

	return {"blockiert": false}


func _bewegung(
	seite: int,
	ziel: Vector3,
	spalt: float,
	greifen: bool
) -> bool:
	var vorher := _ziele[seite]
	var alter_spalt := _spalt[seite]
	var dist := maxf(vorher.distance_to(ziel), absf(spalt - alter_spalt))

	if dist < 0.00001:
		return true

	var anzahl := maxi(1, ceili(dist / 0.036))

	for j: int in range(1, anzahl + 1):
		var t := float(j) / float(anzahl)
		var p := vorher.lerp(ziel, t)
		var g := lerpf(alter_spalt, spalt, t)
		var pose := _pose(seite, p, g)
		var test := _pruefe(seite, pose)

		if bool(test.blockiert):
			if greifen and test.has("loot"):
				_kontakt[seite] = test.loot as Loot
			return false

		_setzen(seite, pose)

	return true


## Oeffentliche Anschlagprobe. Keine zeitliche Animation.
## Auch hier bleiben vorhandene Hindernisse wirksam.
func anschlag(o: float) -> void:
	if not _gestartet:
		return

	release()
	_offen_fahren = false

	var soll := lerpf(MIN_SPALT, MAX_SPALT, clampf(o, 0.0, 1.0))

	for seite: int in 2:
		if not _seite_heil(seite):
			continue
		_bewegung(seite, _ziele[seite], soll, false)

	_mitte()
	_kaesten()


# ---------------------------------------------------------------------------
# Bedienung und Greifen
# ---------------------------------------------------------------------------

var _ausfallbild: int = 0


## Je zwei Bits pro Seite.
## 0 betriebsbereit, 1 Versorgung fehlt, 2 mechanisch getrennt.
func _ausfall_pruefen() -> void:
	var bild := 0

	for seite: int in 2:
		var zustand := 0

		if not _seite_heil(seite):
			zustand = 2
		elif not _strom(seite):
			zustand = 1

		bild |= zustand << (seite * 2)

	if bild == _ausfallbild:
		return

	var alt := _ausfallbild
	_ausfallbild = bild

	var bb := bild & 3
	var sb := (bild >> 2) & 3

	_gemeldet = bb != 0 and sb != 0

	if bild == 0:
		if alt != 0:
			note = "Beide Werkzeugflügel wieder betriebsbereit"
		return

	if bb != 0 and sb != 0:
		if bb == 2 and sb == 2:
			note = "Beide Werkzeugflügel abgetrennt"
		elif bb == 1 and sb == 1:
			note = "Zange ohne Strom oder Steuersignal"
		else:
			note = "Kein Werkzeugflügel betriebsbereit"
		return

	var seite := "Backbord" if bb != 0 else "Steuerbord"
	var grund := bb if bb != 0 else sb

	if grund == 2:
		note = seite + "flügel abgetrennt"
	else:
		note = seite + "flügel ohne Strom oder Steuersignal"


func steer(dir: Vector3, dt: float) -> void:
	if not whole() or not ship.parked:
		return

	_ausfall_pruefen()

	if _gemeldet:
		return

	var schritt := global_basis.inverse() * dir.limit_length(1.0) * 1.82 * dt
	if schritt.length_squared() < 0.0000001:
		return

	var ziel := aim + schritt
	ziel.x = clampf(ziel.x, -MAX_X, MAX_X)
	ziel.y = clampf(ziel.y, -0.16, 2.02)
	ziel.z = clampf(ziel.z, MIN_Z, MAX_Z)

	# Bei zwei funktionsfaehigen Fluegeln wird erst gemeinsam geprueft.
	# Ein Hindernis darf das Werkstueck nicht auseinanderziehen.
	var delta := ziel - aim

	for achse: int in [0, 1, 2]:
		if absf(delta[achse]) < 0.00001:
			continue

		var q := aim
		q[achse] += delta[achse]

		var erlaubt := true
		var posen: Array[Dictionary] = [{}, {}]

		for seite: int in 2:
			if not _seite_heil(seite) or not _strom(seite):
				continue

			var teilziel := _ziele[seite].move_toward(q, 1.85 * dt)
			posen[seite] = _pose(seite, teilziel, _spalt[seite])

			if bool(_pruefe(seite, posen[seite]).blockiert):
				erlaubt = false
				break

		if erlaubt:
			for seite: int in 2:
				if not posen[seite].is_empty():
					_setzen(seite, posen[seite])
			aim = q

	_mitte()
	_kaesten()


func grip() -> void:
	if is_instance_valid(held) or shut:
		release()
		return

	if not _seite_heil(0) or not _seite_heil(1):
		note = "Zum Greifen werden beide Flügel benötigt"
		return

	if not _strom(0) or not _strom(1):
		note = "Ein Flügel hat keinen Strom oder kein Steuersignal"
		return

	_kontakt[0] = null
	_kontakt[1] = null
	_offen_fahren = false
	shut = true
	_letzter_griff = false


func release() -> void:
	if is_instance_valid(held):
		held.linear_velocity *= 0.23
		held.angular_velocity *= 0.23

		for n: Node3D in parts:
			if is_instance_valid(n):
				held.remove_collision_exception_with(n)

	held = null
	shut = false
	_offen_fahren = true
	_kontakt[0] = null
	_kontakt[1] = null


func _halten(l: Loot) -> void:
	held = l

	_fit = claw.global_transform.affine_inverse() * l.global_transform

	for n: Node3D in parts:
		if is_instance_valid(n):
			l.add_collision_exception_with(n)

	note = l.title + " gegriffen"
	_letzter_griff = true


func _carry() -> void:
	if held == null:
		return

	if not is_instance_valid(held) or held.freeze:
		held = null
		shut = false
		return

	if not _strom(0) or not _strom(1):
		release()
		_offen_fahren = false
		note = "Haltekraft ausgefallen"
		return

	var soll := claw.global_transform * _fit
	var d := soll.origin - held.global_position

	if d.length() > 1.16:
		release()
		note = "Werkstück aus der Zange gerutscht"
		return

	held.sleeping = false
	held.linear_velocity = held.linear_velocity.lerp(
		d * 6.5, 0.41
	).limit_length(4.0)

	var q := (
		soll.basis * held.global_basis.inverse()
	).orthonormalized().get_rotation_quaternion()

	if q.w < 0.0:
		q = -q

	held.angular_velocity = held.angular_velocity.lerp(
		Vector3(q.x, q.y, q.z) * 8.0, 0.32
	).limit_length(3.0)


func _schliessen(dt: float) -> void:
	if not shut or held != null:
		return

	var fertig := true

	for seite: int in 2:
		if not _seite_heil(seite) or not _strom(seite):
			shut = false
			note = "Greifvorgang unterbrochen"
			return

		if is_instance_valid(_kontakt[seite]):
			continue

		var neu := move_toward(_spalt[seite], MIN_SPALT, dt * 1.06)

		if _bewegung(seite, _ziele[seite], neu, true):
			if _spalt[seite] > MIN_SPALT + 0.001:
				fertig = false
		elif not is_instance_valid(_kontakt[seite]):
			shut = false
			note = "Zange am Hindernis"
			return

	_mitte()

	if (
		is_instance_valid(_kontakt[0])
		and is_instance_valid(_kontakt[1])
	):
		if _kontakt[0] == _kontakt[1]:
			_halten(_kontakt[0])
		else:
			shut = false
			note = "Zwei verschiedene Werkstücke zwischen den Backen"
	elif fertig and not _letzter_griff:
		note = "Kein Werkstück zwischen beiden Backen"
		_letzter_griff = true


func _oeffnen(dt: float) -> void:
	if not _offen_fahren:
		return

	var fertig := true

	for seite: int in 2:
		if not _seite_heil(seite) or not _strom(seite):
			continue

		var neu := move_toward(_spalt[seite], MAX_SPALT, dt * 1.24)

		if _bewegung(seite, _ziele[seite], neu, false):
			if _spalt[seite] < MAX_SPALT - 0.001:
				fertig = false

	if fertig:
		_offen_fahren = false


# ---------------------------------------------------------------------------
# Einseitiger mechanischer Ausfall
# ---------------------------------------------------------------------------

func _abbruch(seite: int) -> void:
	if _tot[seite]:
		return

	var ab := -1

	for j: int in PRO_SEITE:
		var n := parts[_index(seite, j)]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			ab = j
			break

	if ab < 0:
		return

	_heil[seite] = false
	_tot[seite] = true

	if is_instance_valid(held):
		release()

	shut = false
	_offen_fahren = false

	for j: int in range(ab + 1, PRO_SEITE):
		var n := parts[_index(seite, j)]

		if not is_instance_valid(n) or n.is_queued_for_deletion():
			continue

		for s: Cutter.Solid in ship.level.cutter.fixed.duplicate():
			if s.node == n and s.task < 0:
				ship.level.cutter.loosen(
					s, global_basis * Vector3(
						-0.09 if seite == 0 else 0.09,
						0.033, -0.056
					)
				)
				break

	var id := "zangenkabel_bb" if seite == 0 else "zangenkabel_sb"
	var marke := 1 if ab == 0 else 3 + (ab - 1) * 3

	ship.level.call("kabel_abwerfen", id, marke)

	if not whole():
		active = false
		ship.hurt = true


func _fail() -> void:
	_abbruch(0)
	_abbruch(1)


func _physics_process(dt: float) -> void:
	if not _gestartet or ship == null or not ship.parked:
		return

	_fail()

	if not whole():
		_ausfall_pruefen()
		set_physics_process(false)
		return

	for seite: int in 2:
		_alt_strom[seite] = _seite_heil(seite) and _strom(seite)

	var bewegt := shut or _offen_fahren

	if bewegt:
		_schliessen(dt)
		_oeffnen(dt)
		_mitte()
		_kaesten()

	_carry()
	_ausfall_pruefen()

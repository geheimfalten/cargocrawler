class_name Neubau
extends Werft

## Gemeinsame Werft fuer offene und geschlossene Arbeitsschiffe.
## Bezugssystem: +Y oben, -Z Bug, +X Steuerbord.
## Raumkaesten enthalten immer das lichte Innenmass.

const NB_INNEN: float = 0.200
const NB_KANAL: float = 0.180
const NB_HAUT: float = 0.080
const NB_WAND: float = NB_INNEN + NB_KANAL + NB_HAUT
const NB_FUGE: float = 0.012
const NB_BISS: float = 0.010
const NB_EPS: float = 0.0004

const NB_EISEN: Color = Color("37434a")
const NB_STAHL: Color = Color("67767a")
const NB_ORANGE: Color = Color("c45b25")
const NB_ROST: Color = Color("914222")
const NB_GELB: Color = Color("e6ad36")

enum Art {
	FEST,
	WAND,
	MODUL,
	HALTER
}


## Stilparameter fuer eine Baureihe oder einen einzelnen Raum.
class Baustil:
	var bleche: Array[Color] = [
		Color("bd5929"),
		Color("b35326"),
		Color("ce692d"),
		Color("91472c")
	]
	var innen: Array[Color] = [
		Color("a69e87"),
		Color("989483"),
		Color("aaa38f")
	]
	var boden: Color = Color("4c5657")
	var decke: Color = Color("b0ab99")
	var spant: Color = Color("38454b")
	var kante: Color = Color("87402b")
	var rost: Color = Color("353f42")
	var akzent: Color = Color("d7a348")
	var licht: Color = Color(1.0, 0.78, 0.55)

	var raster: Vector2 = Vector2(1.32, 1.05)
	var innenraster: Vector2 = Vector2(1.10, 0.95)
	var bodenraster: Vector2 = Vector2(0.90, 0.90)

	var kante_breite: float = 0.260
	var spantbreite: float = 0.120
	var fase: float = 0.012
	var innenfase: float = 0.007

	var lack: bool = true
	var tex_scale: float = 0.76
	var grime: float = 0.32
	var wear: float = 0.38

	var rost_jedes: int = 4
	var lichtenergie: float = 1.45
	var lichtweite: float = 4.80
	var muster: int = 1
	var farbstart: int = 0

	# Optionale Ausstattung fuer zivile Ringruempfe.
	var glatt: bool = false
	var kontur: bool = false
	var unterseite: Color = Color("87939a")
	var schulter: Color = Color("c9c8c0")
	var fensterband: Color = Color("203541")
	var konturfarbe: Color = Color("b99b63")
	var konturhoehe: float = 0.040


class NbTeil:
	var id: String = ""
	var node: Node3D
	var box: AABB = AABB()
	var art: int = Art.FEST
	var nachbarn: Array[int] = []

	# Gemeinsam geneigte Bauteile werden im selben
	# abgewickelten Koordinatensystem geprueft.
	var gruppe: String = ""
	var flach: AABB = AABB()
	var neigung: float = 0.0
	var ecken: PackedVector3Array = PackedVector3Array()


class NbKontakt:
	var tiefe: float = INF
	var ort: Vector3 = Vector3.ZERO
	var flaeche: bool = false


## Eine Station beschreibt den lichten Innenquerschnitt.
## z ist die Ebene der Station auf Bodenhoehe.
## rake verschiebt die Station mit zunehmender Hoehe nach achtern.
class NbRing:
	var z: float = 0.0
	var breite: float = 4.0
	var hoehe: float = 3.4
	var unten: float = 0.62
	var oben: float = 2.62
	var fuss: float = 1.06
	var dach: float = 1.18
	var rake: float = 0.0
	var mitte: float = 0.0

	func _init(
		z_: float,
		breite_: float,
		hoehe_: float = 3.40,
		rake_: float = 0.0
	) -> void:
		z = z_
		breite = breite_
		hoehe = hoehe_
		rake = rake_

	func ebene(y: float) -> float:
		return z + y * rake

	func halb(y: float) -> float:
		if y <= unten:
			return breite - fuss * (1.0 - clampf(y / unten, 0.0, 1.0))
		if y >= oben:
			return breite - dach * clampf(
				(y - oben) / (hoehe - oben), 0.0, 1.0
			)
		return breite

	func punkt(s: float, y: float, tiefe: float = 0.0) -> Vector3:
		return Vector3(
			mitte + s * (halb(y) + tiefe),
			y,
			ebene(y)
		)


class Freiraum:
	var id: String = ""
	var box: AABB = AABB()
	var auslassen: String = ""


var stil: Baustil = Baustil.new()

var _nb_teile: Array[NbTeil] = []
var _nb_index: Dictionary = {}
var _nb_frei: Array[Freiraum] = []
var _nb_modelle: Dictionary = {}
var _nb_netze: Dictionary = {}
var _nb_schiff: AABB = AABB()
var _nb_hat_schiff: bool = false


class NbKabel:
	var id: String = ""
	var kabel: Cable
	var straenge: Array[Netz.Strang] = []
	var marken: PackedInt32Array = PackedInt32Array()
	var abschnitte: PackedInt32Array = PackedInt32Array()
	var raum: String = "#haut"
	var bewegt: bool = false
	var letzte_punkte: PackedVector3Array = PackedVector3Array()
	var sicht: Node3D
	var letzter_tick: int = -1


class NbWeg:
	var id: String = ""
	var medium: String = ""
	var a: String = ""
	var b: String = ""
	var anfang: Vector3 = Vector3.ZERO
	var ende: Vector3 = Vector3.ZERO
	var strang: Netz.Strang


var _nb_kabel: Array[NbKabel] = []
var _nb_wege: Array[NbWeg] = []
var _nb_ansicht: Dictionary = {}
var _nb_dosen: Dictionary = {}
var _nb_anschluesse: Dictionary = {}
var _nb_kabel_ids: Dictionary = {}
var _nb_echt: bool = false
var _nb_zangenplan: Dictionary = {}
var _nb_zangenarm: Zange
var _nb_fertig: bool = false


## Nur konkrete Bauteilpaare mit nachvollziehbarem Grund.
## Die Packesel-Baureihe benoetigt derzeit keine Ausnahme.
const NB_AUSNAHMEN: Array = []


func _ready() -> void:
	var t0: int = Time.get_ticks_msec()
	rng.seed = 73
	seed(73)

	_items = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/items.json")
	) as Array

	if schiff == "bauart_a":
		schiff = "neu_packesel"

	plan = Bauplan.aus({
		"titel": schiff.trim_prefix("neu_").capitalize(),
		"mitte": 0.0,
		"steg": NB_KANAL,
		"spanten": [0.0, 1.0],
		"felder": [0.0, 1.0],
		"form": [
			[0.0, 3.0, 2.0, 0.3, 1.0],
			[1.0, 3.0, 2.0, 0.3, 1.0]
		],
		"start": [0.0, 0.0, 0.0],
		"raeume": [],
		"tueren": [],
		"luken": [],
		"oeffnungen": [],
		"kaesten": [],
		"aussen": [],
		"technik": [],
		"module": [],
		"leitungen": [],
		"geraete": [],
		"anbau": [],
		"zw": [],
		"offen": true
	})

	trag = NeubauTragwerk.new()
	trag.level = self

	netz = Stellwerk.new()
	netz.level = self
	add_child(netz)

	var pfad: String = "res://world/neu_%s.gd" % schiff.trim_prefix("neu_")
	var skript: GDScript = load(pfad) as GDScript

	if skript == null:
		push_error("Neubau: Entwurf fehlt: " + pfad)
		set_process(false)
		set_physics_process(false)
		return

	var entwurf: RefCounted = skript.new() as RefCounted
	Cutter.namen = entwurf.call("namen") if entwurf.has_method("namen") else {}
	entwurf.call("bauen", self)

	# Erst jetzt stehen sämtliche Bauteile und Freiräume fest.
	_nb_kabel_montieren()

	if not _nb_zangenplan.is_empty():
		_nb_zange_bauen()

	_nb_plan_abschliessen()
	pruefen_und_verbinden()

	_lights()
	_space()
	_shadow_walls()

	sight = Sight.new()
	add_child(sight)
	sight.offen = plan.d.has("offen")
	sight.setup(self)
	sight.sun = _sun

	cutter = Cutter.new()
	cutter.level = self
	add_child(cutter)
	cutter.setup()

	handgeraete(schiff)
	lose_frei()
	_netz()

	if _nb_zangenarm != null:
		_nb_zange_anmelden()
		_nb_zangenarm.enlist()

	if _nb_echt:
		_nb_wege_pruefen()
		_nb_sicht_vorbereiten()
		netz.rechnen()

	_nb_fertig = true

	for g: Netz.Geraet in netz.geraete.values():
		if not g.laeuft:
			push_warning("Neubau: Geraet ohne Betrieb: " + g.name)

	build_ms = Time.get_ticks_msec() - t0


func _nb_plan_abschliessen() -> void:
	if not _nb_hat_schiff:
		push_error("Neubau: keine Bauteile")
		return

	ship_box = _nb_schiff.grow(0.35)

	var s0: float = -_nb_schiff.end.z
	var s1: float = -_nb_schiff.position.z
	var w: float = maxf(
		absf(_nb_schiff.position.x),
		absf(_nb_schiff.end.x)
	)
	var h: float = _nb_schiff.size.y * 0.5
	var y: float = _nb_schiff.get_center().y

	plan.d.start = [start.x, start.y, -start.z]
	plan.d.form = [
		[s0, w, h, 0.25, y],
		[s1, w, h, 0.25, y]
	]
	plan.d.spanten = [s0, s1]
	plan.d.felder = [s0, s1]
	plan.spanten = PackedFloat32Array([s0, s1])
	plan.kanten = PackedFloat32Array([s0, s1])


## --------------------------------------------------------------------
## Anschlussflaechen
## --------------------------------------------------------------------

static func kasten(mitte: Vector3, groesse: Vector3) -> AABB:
	return AABB(mitte - groesse * 0.5, groesse)


static func grenzen(a: Vector3, b: Vector3) -> AABB:
	return AABB(a, Vector3.ZERO).expand(b)


static func flaeche(b: AABB, n: Vector3) -> Vector3:
	return b.get_center() + n * b.size * 0.5


static func anschluss(
	b: AABB,
	n: Vector3,
	groesse: Vector3,
	delta: Vector3 = Vector3.ZERO,
	biss: float = 0.0
) -> AABB:
	var seitlich: Vector3 = delta - n * delta.dot(n)
	var p: Vector3 = flaeche(b, n) + seitlich
	p += n * groesse * 0.5
	p -= n * biss
	return kasten(p, groesse)


static func quer(n: Vector3) -> Basis:
	return Basis.looking_at(n, Vector3.UP)


static func innenwand(innen: AABB, n: Vector3) -> AABB:
	var achse: int = n.abs().max_axis_index()
	var b: AABB = innen
	b.size[achse] = NB_INNEN

	if n[achse] > 0.0:
		b.position[achse] = innen.end[achse]
	else:
		b.position[achse] = innen.position[achse] - NB_INNEN

	return b


static func aussenplatte(aussen: AABB, n: Vector3) -> AABB:
	var achse: int = n.abs().max_axis_index()
	var b: AABB = aussen
	b.size[achse] = NB_HAUT

	if n[achse] > 0.0:
		b.position[achse] = aussen.end[achse] - NB_HAUT

	return b


func mass(id: String) -> AABB:
	if not _nb_modelle.has(id):
		var pfad: String = "res://assets/meshes/%s.res" % id
		if not ResourceLoader.exists(pfad):
			push_error("Neubau: Modell fehlt: " + id)
			return AABB()

		var m: Mesh = load(pfad) as Mesh
		_nb_modelle[id] = m.get_aabb()

	return _nb_modelle[id] as AABB


## Ein Dreieck wird an einer senkrechten Begrenzungsebene
## abgeschnitten. Die Y-Werte bleiben dabei interpoliert erhalten.
static func _nb_clip_auflage(
	p: PackedVector3Array,
	achse: int,
	grenze: float,
	positiv: bool
) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	if p.is_empty():
		return out

	var a: Vector3 = p[-1]
	var da: float = a[achse] - grenze
	if not positiv:
		da = -da

	for b: Vector3 in p:
		var db: float = b[achse] - grenze
		if not positiv:
			db = -db

		var ia: bool = da >= 0.0
		var ib: bool = db >= 0.0

		if ia != ib:
			var t: float = da / (da - db)
			out.push_back(a.lerp(b, t))

		if ib:
			out.push_back(b)

		a = b
		da = db

	return out


## Hoechster Punkt der echten Dreiecke innerhalb einer XZ-Auflage.
## Das Rechteck liegt im Koordinatensystem von xf.
## Auch Schnittpunkte mitten in einer Dreieckskante werden erfasst.
static func auflage_y(
	mesh: Mesh,
	xf: Transform3D,
	feld: Rect2
) -> float:
	var f: PackedVector3Array = xf * mesh.get_faces()
	var oben: float = -INF

	for i: int in range(0, f.size(), 3):
		var a: Vector3 = f[i]
		var b: Vector3 = f[i + 1]
		var c: Vector3 = f[i + 2]

		var lo: Vector3 = a.min(b).min(c)
		var hi: Vector3 = a.max(b).max(c)

		if hi.y <= oben:
			continue
		if hi.x < feld.position.x or lo.x > feld.end.x:
			continue
		if hi.z < feld.position.y or lo.z > feld.end.y:
			continue

		var p: PackedVector3Array = PackedVector3Array([a, b, c])
		p = _nb_clip_auflage(p, 0, feld.position.x, true)
		p = _nb_clip_auflage(p, 0, feld.end.x, false)
		p = _nb_clip_auflage(p, 2, feld.position.y, true)
		p = _nb_clip_auflage(p, 2, feld.end.y, false)

		for q: Vector3 in p:
			oben = maxf(oben, q.y)

	return oben


func modellauflage(id: String, feld: Rect2) -> float:
	var n: Node3D = bauteil(id)
	var oben: float = -INF

	for kind: Node in n.get_children():
		var mi: MeshInstance3D = kind as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		oben = maxf(
			oben,
			auflage_y(mi.mesh, n.transform * mi.transform, feld)
		)

	if not is_finite(oben):
		push_error("Neubau: keine Auflage unter " + id)

	return oben


func gedrehtes_mass(
	id: String,
	rot: Basis = Basis.IDENTITY,
	scl: Vector3 = Vector3.ONE
) -> AABB:
	var xf: Transform3D = Transform3D(
		rot * Basis.from_scale(scl),
		Vector3.ZERO
	)
	return xf * mass(id)


func bauteil(id: String) -> Node3D:
	if not _nb_index.has(id):
		push_error("Neubau: unbekanntes Bauteil: " + id)
		return null

	var e: NbTeil = _nb_teile[int(_nb_index[id])]
	return e.node


func abmessung(id: String) -> AABB:
	if not _nb_index.has(id):
		push_error("Neubau: unbekanntes Mass: " + id)
		return AABB()

	var e: NbTeil = _nb_teile[int(_nb_index[id])]
	return e.box


func _nb_merke(
	id: String,
	n: Node3D,
	b: AABB,
	art: int = Art.FEST
) -> void:
	if _nb_index.has(id):
		push_error("Neubau: doppelte Kennung: " + id)
		return

	if n == null:
		push_error("Neubau: Knoten fehlt: " + id)
		return

	if b.size.x <= 0.0 or b.size.y <= 0.0 or b.size.z <= 0.0:
		push_error("Neubau: ungueltiger Kasten: " + id)
		return

	var e: NbTeil = NbTeil.new()
	e.id = id
	e.node = n
	e.box = b
	e.flach = b
	e.art = art

	_nb_index[id] = _nb_teile.size()
	_nb_teile.push_back(e)
	n.set_meta("bau_id", id)

	if not _nb_hat_schiff:
		_nb_schiff = b
		_nb_hat_schiff = true
	else:
		_nb_schiff = _nb_schiff.merge(b)


func _nb_ohne_fernstufen(mi: MeshInstance3D) -> void:
	if mi == null or mi.mesh == null:
		return

	var src: ArrayMesh = mi.mesh as ArrayMesh
	if src == null:
		return

	if _nb_netze.has(src):
		mi.mesh = _nb_netze[src] as ArrayMesh
		return

	var dst: ArrayMesh = ArrayMesh.new()

	for i: int in range(src.get_surface_count()):
		var arrays: Array = src.surface_get_arrays(i)
		dst.add_surface_from_arrays(
			src.surface_get_primitive_type(i),
			arrays
		)
		dst.surface_set_material(i, src.surface_get_material(i))

	_nb_netze[src] = dst
	mi.mesh = dst


## --------------------------------------------------------------------
## Material und Bauteile
## --------------------------------------------------------------------

var _nb_glatt_material: Dictionary = {}


func glattmaterial(
	tex_scale: float = 1.0,
	grime: float = 0.0,
	wear: float = 0.0
) -> ShaderMaterial:
	var key: String = "%.3f/%.3f/%.3f" % [tex_scale, grime, wear]

	if not _nb_glatt_material.has(key):
		var m: ShaderMaterial = Look.variant(
			tex_scale, grime, wear
		).duplicate() as ShaderMaterial

		# Keine Stoffstruktur, keine Lackabplatzungen.
		# Das gemeinsame Look-Material bleibt unangetastet.
		m.set_shader_parameter("stoff", 0.0)
		m.set_shader_parameter("lack", 0.0)
		m.set_shader_parameter("grime", grime)
		m.set_shader_parameter("wear", wear)
		_nb_glatt_material[key] = m

	return _nb_glatt_material[key] as ShaderMaterial


func blechmaterial(s: Baustil = null) -> Material:
	var v: Baustil = stil if s == null else s
	if v.glatt:
		return glattmaterial(v.tex_scale, v.grime, v.wear)
	if v.lack:
		return Look.lack(v.tex_scale, v.grime, v.wear)
	return Look.variant(v.tex_scale, v.grime, v.wear)


func blechfarbe(s: Baustil, a: int, b: int, feld: int) -> Color:
	var i: int = s.farbstart + feld * 17 + a * 7 + b * 13

	if s.muster == 0:
		return s.bleche[0]

	if s.muster == 2:
		i = s.farbstart + a + b * 2

	if s.muster == 3:
		i = s.farbstart + b

	return s.bleche[posmod(i, s.bleche.size())]


func block(
	id: String,
	b: AABB,
	farbe: Color,
	raum: String = "#haut",
	fase: float = 0.012,
	lack: bool = true,
	was: String = "",
	material: Material = null
) -> AABB:
	var k: MeshKit = MeshKit.new()
	k.mat(farbe, 0.38, 0.60)
	k.box(b.size, fase)

	var form: BoxShape3D = BoxShape3D.new()
	form.size = b.size

	var m: Material = material
	if m == null:
		m = blechmaterial() if lack else Look.variant(0.78, 0.35, 0.45)

	var kennung: String = was if was != "" else id
	var n: StaticBody3D = teil(
		k,
		b.get_center(),
		kennung,
		raum,
		form,
		m
	)

	_nb_merke(id, n, b)
	return b


func netzteil(
	id: String,
	k: MeshKit,
	ort: Vector3,
	rot: Basis,
	raum: String,
	m: Material
) -> AABB:
	var xf: Transform3D = Transform3D(rot, ort)
	var n: StaticBody3D = teil(
		k,
		Vector3.ZERO,
		id,
		raum,
		null,
		m,
		xf
	)
	var b: AABB = xf * k.aabb()
	_nb_merke(id, n, b)
	return b


func modell(
	id: String,
	modell_id: String,
	basisflaeche: AABB,
	normale: Vector3,
	rot: Basis = Basis.IDENTITY,
	delta: Vector3 = Vector3.ZERO,
	raum: String = "#haut",
	biss: float = 0.0,
	m: Material = null,
	scl: Vector3 = Vector3.ONE
) -> AABB:
	var lokal: AABB = gedrehtes_mass(modell_id, rot, scl)
	var ziel: AABB = anschluss(
		basisflaeche,
		normale,
		lokal.size,
		delta,
		biss
	)
	var ort: Vector3 = ziel.get_center() - lokal.get_center()

	return modell_an(
		id,
		modell_id,
		Transform3D(rot, ort),
		raum,
		m,
		scl
	)


func modell_an(
	id: String,
	modell_id: String,
	xf: Transform3D,
	raum: String = "#haut",
	m: Material = null,
	scl: Vector3 = Vector3.ONE
) -> AABB:
	if not has_mesh(modell_id):
		push_error("Neubau: Modell fehlt: " + modell_id)
		return AABB()

	var n: Node3D = stueck(
		modell_id,
		xf,
		scl,
		raum,
		modell_id,
		true,
		m
	)

	var mi: MeshInstance3D = n.get_child(
		n.get_child_count() - 1
	) as MeshInstance3D

	_nb_ohne_fernstufen(mi)

	var b: AABB = n.transform * mi.transform * mi.mesh.get_aabb()
	_nb_merke(id, n, b)

	dinge["technik|" + id] = n

	var key: String = modell_id + "|" + raum
	if not dinge.has(key):
		dinge[key] = n

	return b


func modul_an(
	id: String,
	modell_id: String,
	titel: String,
	kg: float,
	wert: int,
	xf: Transform3D,
	ecken: Array,
	raum: String,
	info: String = ""
) -> AABB:
	var erste: int = brackets.size()
	var rot: Vector3 = xf.basis.get_euler() * (180.0 / PI)

	var l: Loot = module(
		modell_id,
		titel,
		kg,
		wert,
		xf.origin,
		rot,
		ecken,
		info
	)

	if l == null:
		push_error("Neubau: Modul fehlt: " + modell_id)
		return AABB()

	l.set_meta("raum", raum)
	dinge["modul|" + id] = l

	var b: AABB = xf * mass(modell_id)
	_nb_merke(id, l, b, Art.MODUL)

	if l.mesh_i != null:
		_nb_ohne_fernstufen(l.mesh_i)

	for i: int in range(erste, brackets.size()):
		var mi: MeshInstance3D = brackets[i].node as MeshInstance3D
		mi.set_meta("raum", raum)
		_nb_ohne_fernstufen(mi)

		var hb: AABB = mi.transform * mi.mesh.get_aabb()
		_nb_merke(
			"%s_halter_%d" % [id, i - erste],
			mi,
			hb,
			Art.HALTER
		)

	return b


## Tank mit zwei individuell bemessenen Aufhaengungen.
## Die Konsolenlaenge wird aus der realen Tankoberflaeche bestimmt.
## Die Halter bleiben die normalen abtrennbaren Modulhalter.
func tank_unter_deck(
	id: String,
	modell_id: String,
	titel: String,
	kg: float,
	wert: int,
	mitte_x: float,
	mitte_z: float,
	deck_y: float,
	konsolenhoehe: float,
	konsolenbreite: float,
	farbe: Color,
	info: String
) -> AABB:
	var tm: AABB = mass(modell_id)
	var hm: AABB = mass("halterung")
	var mesh: Mesh = load(
		"res://assets/meshes/%s.res" % modell_id
	) as Mesh

	var frei: float = hm.size.y - 2.0 * NB_BISS

	var ort: Vector3 = Vector3(
		mitte_x - tm.get_center().x,
		deck_y - konsolenhoehe - frei - tm.end.y,
		mitte_z - tm.get_center().z
	)

	var ecken: Array = []
	var sitze: Array[float] = []

	for i: int in range(2):
		var anteil: float = 0.33 if i == 0 else 0.67
		var lokal_z: float = lerpf(tm.position.z, tm.end.z, anteil)

		# x = 0 haelt die Halterachse parallel zur Tankachse.
		# Level.module dreht bei negativem Z um 180 Grad.
		var feld: Rect2 = Rect2(
			-hm.size.x * 0.5,
			lokal_z - hm.size.z * 0.5,
			hm.size.x,
			hm.size.z
		)

		var lokal_y: float = auflage_y(
			mesh, Transform3D.IDENTITY, feld
		)

		if not is_finite(lokal_y):
			push_error("Neubau: Tankauflage fehlt: " + id)
			return AABB()

		var halter_y: float = lokal_y - hm.position.y - NB_BISS
		var konsole_y: float = ort.y + halter_y + hm.end.y - NB_BISS
		var konsolen_z: float = ort.z + lokal_z

		var konsole: AABB = grenzen(
			Vector3(
				ort.x - konsolenbreite * 0.5,
				konsole_y,
				konsolen_z - 0.14
			),
			Vector3(
				ort.x + konsolenbreite * 0.5,
				deck_y,
				konsolen_z + 0.14
			)
		)

		block(
			"%s_konsole_%d" % [id, i],
			konsole, farbe, "#haut", 0.015,
			false, "", glattmaterial(0.92, 0.01, 0.0)
		)

		ecken.push_back(Vector3(0.0, halter_y, lokal_z))
		sitze.push_back(ort.y + lokal_y)

	var ergebnis: AABB = modul_an(
		id, modell_id, titel, kg, wert,
		Transform3D(Basis.IDENTITY, ort),
		ecken, "#haut", info
	)

	# Die lokale obere Tankflaeche ist fuer dieses konkrete
	# Kontaktpaar genauer als der Gesamtkasten des Tanks.
	for i: int in range(sitze.size()):
		var halter_id: String = "%s_halter_%d" % [id, i]
		var n: Node3D = bauteil(halter_id)
		if n != null:
			n.set_meta("nb_auflage_id", id)
			n.set_meta("nb_auflage_y", sitze[i])

	return ergebnis


## Geschlossener Drehkoerper zwischen zwei Anschlussflaechen.
func zylinder(
	id: String,
	a: Vector3,
	b: Vector3,
	radius: float,
	farbe: Color,
	raum: String = "#haut",
	radius_ende: float = -1.0,
	seiten: int = 16
) -> AABB:
	var k: MeshKit = MeshKit.new()
	var d: Vector3 = b - a
	k.mat(farbe, 0.65, 0.45)
	k.cyl(radius, d.length(), seiten, 0.005, radius_ende)

	return netzteil(
		id,
		k,
		(a + b) * 0.5,
		MeshKit.basis_y(d),
		raum,
		Look.variant(0.85, 0.38, 0.50)
	)


## Ein geschlossener Traeger mit frei waehlbarem XY-Querschnitt.
func profil_z(
	id: String,
	umriss: PackedVector2Array,
	z0: float,
	z1: float,
	farbe: Color,
	fase: float = 0.008,
	material: Material = null
) -> AABB:
	var lo: Vector2 = umriss[0]
	var hi: Vector2 = umriss[0]

	for p: Vector2 in umriss:
		lo = lo.min(p)
		hi = hi.max(p)

	var c: Vector2 = (lo + hi) * 0.5
	var poly: PackedVector2Array = PackedVector2Array()

	for p: Vector2 in umriss:
		poly.push_back(p - c)

	var k: MeshKit = MeshKit.new()
	k.mat(farbe, 0.40, 0.59)
	k.extrude(poly, z1 - z0, fase)

	return netzteil(
		id,
		k,
		Vector3(c.x, c.y, (z0 + z1) * 0.5),
		Basis.IDENTITY,
		"#haut",
		material if material != null else blechmaterial()
	)


## --------------------------------------------------------------------
## Raumflaechen
## --------------------------------------------------------------------

static func _nb_uv(achse: int) -> Vector2i:
	if achse == 0:
		return Vector2i(2, 1)
	if achse == 1:
		return Vector2i(2, 0)
	return Vector2i(0, 1)


static func _nb_rect(b: AABB, achse: int) -> Rect2:
	var uv: Vector2i = _nb_uv(achse)
	return Rect2(
		b.position[uv.x],
		b.position[uv.y],
		b.size[uv.x],
		b.size[uv.y]
	)


static func _nb_feldbox(
	achse: int,
	r: Rect2,
	von: float,
	bis: float
) -> AABB:
	var uv: Vector2i = _nb_uv(achse)
	var p: Vector3 = Vector3.ZERO
	var s: Vector3 = Vector3.ZERO

	p[achse] = minf(von, bis)
	s[achse] = absf(bis - von)
	p[uv.x] = r.position.x
	p[uv.y] = r.position.y
	s[uv.x] = r.size.x
	s[uv.y] = r.size.y

	return AABB(p, s)


static func _nb_stoss(
	innen: AABB,
	achse: int,
	vorzeichen: float,
	tiefe: float,
	dicke: float,
	knick: float,
	bug_offen: bool
) -> Rect2:
	var a: AABB = innen.grow(tiefe)
	var r: Rect2 = _nb_rect(a, achse)

	if achse == 1:
		r = r.grow(dicke)
	elif achse == 0:
		r.position.x -= dicke
		r.size.x += dicke * 2.0

	r = r.grow(-NB_FUGE)

	if knick > 0.0:
		var grenze: float = NB_WAND - knick

		if achse == 0:
			var ymax: float = innen.end.y + grenze
			if r.end.y > ymax:
				r.size.y = ymax - r.position.y

		elif achse == 1 and vorzeichen > 0.0:
			var x0: float = innen.position.x - grenze
			var x1: float = innen.end.x + grenze
			var links: float = maxf(r.position.y, x0)
			var rechts: float = minf(r.end.y, x1)
			r.position.y = links
			r.size.y = rechts - links

		elif achse == 2:
			var ymax: float = innen.end.y + grenze
			if r.end.y > ymax:
				r.size.y = ymax - r.position.y

	if bug_offen and achse != 2:
		var ende: float = r.end.x
		r.position.x = innen.position.z
		r.size.x = ende - r.position.x

	return r


static func _nb_schnitt(
	r: Rect2,
	loch: Rect2
) -> Array[Rect2]:
	var felder: Array[Rect2] = [r]

	if loch.size.x > 0.0 and loch.size.y > 0.0:
		felder = Builder._cut(felder, loch)

	return felder


static func _nb_normale(achse: int, vorzeichen: float) -> Vector3:
	var n: Vector3 = Vector3.ZERO
	n[achse] = vorzeichen
	return n


## Unterteilung eines Felds mit echten Fugen.
## Am Aussenrand bleibt die urspruengliche Anschlusskante erhalten.
static func _nb_kachel(
	r: Rect2,
	ix: int,
	iy: int,
	nx: int,
	ny: int
) -> Rect2:
	var pw: float = r.size.x / float(nx)
	var ph: float = r.size.y / float(ny)

	var a: Vector2 = r.position + Vector2(pw * ix, ph * iy)
	var b: Vector2 = a + Vector2(pw, ph)

	if ix > 0:
		a.x += NB_FUGE * 0.5
	if iy > 0:
		a.y += NB_FUGE * 0.5
	if ix < nx - 1:
		b.x -= NB_FUGE * 0.5
	if iy < ny - 1:
		b.y -= NB_FUGE * 0.5

	return Rect2(a, b - a)


## Begehbarer Rost aus einem geschlossenen, eingeschnittenen Profil.
## Die Rillen sind Teil des Koerpers.
static func _nb_rost(
	k: MeshKit,
	breite: float,
	laenge: float,
	tiefe: float,
	farbe: Color
) -> void:
	var zahl: int = maxi(4, roundi(breite / 0.088))
	var raster: float = breite / float(zahl)
	var schlitz: float = raster * 0.39
	var senkung: float = minf(0.042, tiefe * 0.30)
	var p: PackedVector2Array = PackedVector2Array()

	p.push_back(Vector2(-breite * 0.5, -tiefe))
	p.push_back(Vector2(breite * 0.5, -tiefe))
	p.push_back(Vector2(breite * 0.5, 0.0))

	for j: int in range(zahl):
		var x: float = breite * 0.5 - (float(j) + 0.5) * raster
		p.push_back(Vector2(x + schlitz * 0.5, 0.0))
		p.push_back(Vector2(x + schlitz * 0.5, -senkung))
		p.push_back(Vector2(x - schlitz * 0.5, -senkung))
		p.push_back(Vector2(x - schlitz * 0.5, 0.0))

	p.push_back(Vector2(-breite * 0.5, 0.0))

	k.mat(farbe, 0.72, 0.48)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.extrude(p, laenge, 0.0)
	k.pop()


## Eine Wand bleibt ein Wall-Objekt.
## Jede sichtbare Kachel besitzt eigene geometrische Kanten.
func _nb_innenplatte(
	id: String,
	raum: String,
	b: AABB,
	n_aussen: Vector3,
	s: Baustil,
	feld: int
) -> void:
	var n: Vector3 = -n_aussen
	var achse: int = n.abs().max_axis_index()
	var oben: Vector3 = Vector3.BACK if achse == 1 else Vector3.UP
	var rechts: Vector3 = oben.cross(n)

	var breite: float = b.size.dot(rechts.abs())
	var hoehe: float = b.size.dot(oben.abs())
	var p: Vector3 = flaeche(b, n)

	var boden: bool = n == Vector3.UP
	var decke: bool = n == Vector3.DOWN

	var raster: Vector2 = s.bodenraster if boden else s.innenraster
	var nx: int = maxi(1, roundi(breite / raster.x))
	var ny: int = maxi(1, roundi(hoehe / raster.y))

	var k: MeshKit = MeshKit.new()
	var frame: Transform3D = Transform3D(Basis(rechts, oben, n), p)
	var grund: Rect2 = Rect2(
		-breite * 0.5,
		-hoehe * 0.5,
		breite,
		hoehe
	)

	k.push_x(frame)

	for ix: int in range(nx):
		for iy: int in range(ny):
			var r: Rect2 = _nb_kachel(grund, ix, iy, nx, ny)
			var mitte: Vector2 = r.get_center()
			var nummer: int = ix * 7 + iy * 11 + feld * 13
			var col: Color = s.innen[posmod(nummer, s.innen.size())]

			if boden:
				col = s.boden.lightened(0.025 * float(nummer % 3))
			elif decke:
				col = s.decke.darkened(0.024 * float(nummer % 3))

			k.push(Vector3(mitte.x, mitte.y, 0.0))

			var rost: bool = (
				boden
				and s.rost_jedes > 0
				and posmod(nummer, s.rost_jedes) == 0
				and r.size.x > 0.40
				and r.size.y > 0.40
			)

			if rost:
				_nb_rost(
					k,
					r.size.x,
					r.size.y,
					NB_INNEN,
					s.rost
				)
			else:
				if s.glatt:
					if boden:
						k.mat(col, 0.035, 0.46)
					elif decke:
						k.mat(col, 0.025, 0.40)
					else:
						k.mat(col, 0.075, 0.36)
				else:
					k.mat(col, 0.31, 0.64)

				k.box(
					Vector3(r.size.x, r.size.y, NB_INNEN),
					s.innenfase,
					Vector3(0, 0, -NB_INNEN * 0.5)
				)

			k.pop()

	k.pop()

	var form: BoxShape3D = BoxShape3D.new()
	form.size = b.size

	var innenmaterial: Material = (
		glattmaterial(s.tex_scale, s.grime, s.wear)
		if s.glatt
		else Look.variant(0.78, 0.34, 0.42)
	)

	var body: StaticBody3D = teil(
		k,
		Vector3.ZERO,
		id,
		raum,
		form,
		innenmaterial
	)

	body.remove_meta("was")

	var cs: CollisionShape3D = body.get_child(0) as CollisionShape3D
	cs.position = b.get_center()

	var mi: MeshInstance3D = body.get_child(1) as MeshInstance3D
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var wall: Wall = Wall.new()
	wall.cell = raum
	wall.raum = raum
	wall.hull = false
	wall.frame = frame
	wall.body = body
	wall.mi = mi
	wall.shapes.push_back(cs)
	wall.rects.push_back(grund)
	wall.place()
	walls.push_back(wall)

	_nb_merke(id, body, b, Art.WAND)


## Jede Spalte der Aussenbleche bekommt ihren eigenen Spant.
## Die Spanten liegen zwischen der Innenwand und der Haut.
func _nb_aussenfeld(
	prefix: String,
	innen: AABB,
	achse: int,
	vorzeichen: float,
	r: Rect2,
	loch: Rect2,
	s: Baustil,
	feld: int
) -> void:
	var ebene: float = innen.position[achse]
	if vorzeichen > 0.0:
		ebene = innen.end[achse]

	var nx: int = maxi(1, roundi(r.size.x / s.raster.x))
	var ny: int = maxi(1, roundi(r.size.y / s.raster.y))

	var kanal0: float = ebene + vorzeichen * NB_INNEN
	var kanal1: float = kanal0 + vorzeichen * NB_KANAL
	var haut1: float = kanal1 + vorzeichen * NB_HAUT

	var kern: Rect2 = _nb_rect(innen, achse).grow(-0.020)

	for ix: int in range(nx):
		var spalte: Rect2 = _nb_kachel(r, ix, 0, nx, 1)
		var gemeinsam: Rect2 = spalte.intersection(kern)

		if gemeinsam.size.x > 0.040 and gemeinsam.size.y > 0.040:
			var breite: float = minf(s.spantbreite, gemeinsam.size.x)
			var x: float = gemeinsam.get_center().x - breite * 0.5

			# Die Pfosten unmittelbar an einer Oeffnung
			# tragen zugleich die seitlichen Glaskanten.
			if loch.size.x > 0.0:
				if absf(spalte.end.x - loch.position.x) < 0.020:
					x = loch.position.x - breite
				elif absf(spalte.position.x - loch.end.x) < 0.020:
					x = loch.end.x

			var rippe: Rect2 = Rect2(
				x,
				gemeinsam.position.y,
				breite,
				gemeinsam.size.y
			)

			var rb: AABB = _nb_feldbox(
				achse,
				rippe,
				kanal0,
				kanal1
			)

			block(
				"%s_spant_%d" % [prefix, ix],
				rb,
				s.spant,
				"#haut",
				0.006,
				false
			)

		for iy: int in range(ny):
			var platte: Rect2 = _nb_kachel(r, ix, iy, nx, ny)

			if platte.size.x < 0.035 or platte.size.y < 0.035:
				continue

			var b: AABB = _nb_feldbox(
				achse,
				platte,
				kanal1,
				haut1
			)

			block(
				"%s_blech_%d_%d" % [prefix, ix, iy],
				b,
				blechfarbe(s, ix, iy, feld),
				"#haut",
				s.fase,
				s.lack,
				"",
				blechmaterial(s)
			)


func _nb_seite(
	raum: String,
	innen: AABB,
	achse: int,
	vorzeichen: float,
	loch: Rect2,
	s: Baustil,
	bug_offen: bool
) -> void:
	var n: Vector3 = _nb_normale(achse, vorzeichen)
	var prefix: String = "%s_%d_%s" % [
		raum,
		achse,
		"p" if vorzeichen > 0.0 else "m"
	]

	var ebene: float = innen.position[achse]
	if vorzeichen > 0.0:
		ebene = innen.end[achse]

	var ri: Rect2 = _nb_stoss(
		innen,
		achse,
		vorzeichen,
		0.0,
		NB_INNEN,
		0.0,
		bug_offen
	)

	var fi: Array[Rect2] = _nb_schnitt(ri, loch)

	for i: int in range(fi.size()):
		var r: Rect2 = fi[i].grow(-NB_FUGE)

		if bug_offen and achse != 2:
			if absf(fi[i].position.x - innen.position.z) < NB_EPS:
				r.position.x -= NB_FUGE
				r.size.x += NB_FUGE

		if r.size.x < 0.03 or r.size.y < 0.03:
			continue

		var bb: AABB = _nb_feldbox(
			achse,
			r,
			ebene,
			ebene + vorzeichen * NB_INNEN
		)

		_nb_innenplatte(
			"%s_innen_%d" % [prefix, i],
			raum,
			bb,
			n,
			s,
			achse * 11 + i
		)

	var ra: Rect2 = _nb_stoss(
		innen,
		achse,
		vorzeichen,
		NB_INNEN + NB_KANAL,
		NB_HAUT,
		s.kante_breite,
		bug_offen
	)

	var fa: Array[Rect2] = _nb_schnitt(ra, loch)

	for i: int in range(fa.size()):
		var r: Rect2 = fa[i]

		if loch.size.x > 0.0:
			var vor: Rect2 = r
			r = r.grow(-NB_FUGE)

			# Die Dachkante braucht eine durchgehende Auflage.
			if achse == 0 and absf(vor.end.y - ra.end.y) < NB_EPS:
				r.size.y += NB_FUGE

			if bug_offen and achse != 2:
				if absf(vor.position.x - innen.position.z) < NB_EPS:
					r.position.x -= NB_FUGE
					r.size.x += NB_FUGE

		if r.size.x < 0.035 or r.size.y < 0.035:
			continue

		_nb_aussenfeld(
			"%s_%d" % [prefix, i],
			innen,
			achse,
			vorzeichen,
			r,
			loch,
			s,
			achse * 19 + i + (7 if vorzeichen > 0.0 else 0)
		)


## Durchgehende, abgeschraegte Dachkanten.
## Der Querschnitt sitzt zwischen Seitenwand und Dachhaut.
func _nb_dachkanten(
	raum: String,
	innen: AABB,
	s: Baustil,
	bug_offen: bool
) -> void:
	var kante: float = s.kante_breite
	if kante <= 0.0:
		return

	var grenze: float = NB_WAND - kante
	var y0: float = innen.end.y + grenze
	var y1: float = innen.end.y + NB_WAND

	var z0: float = innen.position.z - NB_INNEN - NB_KANAL + NB_FUGE
	if bug_offen:
		z0 = innen.position.z

	var z1: float = innen.end.z + NB_INNEN + NB_KANAL - NB_FUGE
	var zahl: int = maxi(1, roundi((z1 - z0) / s.raster.x))

	for sign_: float in [-1.0, 1.0]:
		var rand: float = innen.position.x if sign_ < 0.0 else innen.end.x
		var x0: float = rand + sign_ * grenze
		var x1: float = rand + sign_ * NB_WAND

		var umriss: PackedVector2Array = PackedVector2Array([
			Vector2(x0, y0),
			Vector2(x1, y0),
			Vector2(x0, y1)
		])

		for i: int in range(zahl):
			var a: float = lerpf(z0, z1, float(i) / float(zahl))
			var b: float = lerpf(z0, z1, float(i + 1) / float(zahl))

			if i > 0:
				a += NB_FUGE * 0.5
			if i < zahl - 1:
				b -= NB_FUGE * 0.5

			profil_z(
				"%s_dachkante_%s_%d" % [
					raum,
					"bb" if sign_ < 0.0 else "sb",
					i
				],
				umriss,
				a,
				b,
				s.kante if i % 3 != 1 else s.akzent,
				0.008,
				blechmaterial(s)
			)


func raumkasten(
	raum: String,
	raumstil: String,
	innen: AABB,
	oeffnungen: Dictionary,
	s: Baustil,
	bug_offen: bool = false
) -> AABB:
	_cell(raum, innen.position, innen.end, raumstil)

	var raeume: Array = plan.d.raeume
	raeume.push_back([
		raum,
		"",
		innen.position.x,
		innen.position.y,
		-innen.end.z,
		innen.end.x,
		innen.end.y,
		-innen.position.z,
		raumstil
	])

	for achse: int in range(3):
		for vorzeichen: float in [-1.0, 1.0]:
			if bug_offen and achse == 2 and vorzeichen < 0.0:
				continue

			var n: Vector3 = _nb_normale(achse, vorzeichen)
			var loch: Rect2 = oeffnungen.get(n, Rect2())

			_nb_seite(
				raum,
				innen,
				achse,
				vorzeichen,
				loch,
				s,
				bug_offen
			)

	_nb_dachkanten(raum, innen, s, bug_offen)

	var aussen: AABB = innen.grow(NB_WAND)
	if bug_offen:
		aussen.position.z += NB_WAND
		aussen.size.z -= NB_WAND

	return aussen


func portal(
	id: String,
	innen: AABB,
	n: Vector3,
	loch: Rect2,
	begehbar: bool = true
) -> AABB:
	var achse: int = n.abs().max_axis_index()
	var a: float = flaeche(innen, n)[achse]
	var b: float = a + n[achse] * NB_WAND

	var bb: AABB = _nb_feldbox(achse, loch, a, b)
	_cell(id, bb.position, bb.end, "tuer", n)

	var richtung: String = "oben"
	for key: String in RICHTUNG:
		if RICHTUNG[key] == n:
			richtung = key
			break

	var liste: Array = plan.d.oeffnungen
	liste.push_back([
		id,
		bb.position.x,
		bb.position.y,
		-bb.end.z,
		bb.end.x,
		bb.end.y,
		-bb.position.z,
		richtung
	])

	if begehbar:
		if loch.size.x < 1.1 or loch.size.y < 1.4:
			push_warning("Neubau: Durchgang zu klein: " + id)

		freiraum(id + "_lichte_oeffnung", bb.grow(-0.025))

	return bb


func glasmaterial() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.15, 0.34, 0.37, 0.24)
	m.metallic = 0.08
	m.roughness = 0.15
	m.cull_mode = BaseMaterial3D.CULL_BACK
	return m


func fenster(
	id: String,
	innen: AABB,
	n: Vector3,
	loch: Rect2
) -> AABB:
	portal(id + "_sicht", innen, n, loch, false)

	var achse: int = n.abs().max_axis_index()
	var ebene: float = flaeche(innen, n)[achse]
	var mitte: float = ebene + n[achse] * (
		NB_INNEN + NB_KANAL * 0.5
	)
	var dicke: float = 0.036

	var bb: AABB = _nb_feldbox(
		achse,
		loch,
		mitte - dicke * 0.5,
		mitte + dicke * 0.5
	)

	# Geschlossene Schwelle und Sturz innerhalb des Leitungskanals.
	# Sie liegen an den senkrechten Pfosten an.
	var uv: Vector2i = _nb_uv(achse)
	var tiefe: float = 0.095

	for sign_: float in [-1.0, 1.0]:
		var p: Vector3 = bb.get_center()
		p[uv.y] += sign_ * (bb.size[uv.y] + 0.075) * 0.5

		var groesse: Vector3 = bb.size
		groesse[achse] = tiefe
		groesse[uv.y] = 0.075

		# Der Ausschnitt kann an dieser Stelle auch einen
		# normalen Spant enthalten. Deshalb wird der Fenstersteg
		# unmittelbar am Glas in der Oeffnung untergebracht.
		p[uv.y] -= sign_ * 0.075
		groesse[uv.y] = 0.075

		var steg: AABB = kasten(p, groesse)
		block(
			id + ("_unten" if sign_ < 0.0 else "_oben"),
			steg,
			NB_EISEN,
			"#haut",
			0.005,
			false
		)

	bb.position[uv.y] += 0.075
	bb.size[uv.y] -= 0.150

	var k: MeshKit = MeshKit.new()
	k.mat(Color.WHITE).box(bb.size, 0.003)

	var form: BoxShape3D = BoxShape3D.new()
	form.size = bb.size

	var body: StaticBody3D = teil(
		k,
		bb.get_center(),
		"scheibe",
		"#haut",
		form,
		glasmaterial()
	)

	_nb_merke(id, body, bb)
	return bb


## --------------------------------------------------------------------
## Geneigte Stirnwaende
## --------------------------------------------------------------------

## Ein Prisma mit beliebigem YZ-Querschnitt.
## Der Umriss besteht aus Punkten (z, y).
func prisma_x(
	id: String,
	x0: float,
	x1: float,
	umriss: PackedVector2Array,
	farbe: Color,
	m: Material,
	fase: float = 0.005
) -> AABB:
	var lo: Vector2 = umriss[0]
	var hi: Vector2 = umriss[0]

	for p: Vector2 in umriss:
		lo = lo.min(p)
		hi = hi.max(p)

	var c: Vector2 = (lo + hi) * 0.5
	var poly: PackedVector2Array = PackedVector2Array()

	for p: Vector2 in umriss:
		poly.push_back(p - c)

	var k: MeshKit = MeshKit.new()
	k.mat(farbe, 0.39, 0.58)
	k.extrude(poly, x1 - x0, fase)

	var rot: Basis = Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT)

	var b: AABB = netzteil(
		id,
		k,
		Vector3((x0 + x1) * 0.5, c.y, c.x),
		rot,
		"#haut",
		m
	)

	# Vierseitige konvexe Prismen besitzen ebenfalls eine
	# verwendbare exakte Kontaktgeometrie.
	if umriss.size() == 4:
		var positiv: bool = false
		var negativ: bool = false

		for i: int in range(4):
			var u: Vector2 = umriss[(i + 1) % 4] - umriss[i]
			var v: Vector2 = umriss[(i + 2) % 4] - umriss[(i + 1) % 4]
			var kreuz: float = u.cross(v)
			positiv = positiv or kreuz > 0.000001
			negativ = negativ or kreuz < -0.000001

		if positiv != negativ:
			var e: NbTeil = _nb_teile[int(_nb_index[id])]
			for x: float in [x0, x1]:
				for p: Vector2 in umriss:
					e.ecken.push_back(Vector3(x, p.y, p.x))

	return b


## z = grund + y * steigung
## Die Tiefenangaben messen senkrecht zur geneigten Wand.
func schraegfeld(
	id: String,
	gruppe: String,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	grund: float,
	steigung: float,
	t0: float,
	t1: float,
	farbe: Color,
	m: Material,
	fase: float = 0.005
) -> AABB:
	var faktor: float = sqrt(1.0 + steigung * steigung)
	var z0: float = grund + t0 * faktor
	var z1: float = grund + t1 * faktor

	var umriss: PackedVector2Array = PackedVector2Array([
		Vector2(z0 + y0 * steigung, y0),
		Vector2(z1 + y0 * steigung, y0),
		Vector2(z1 + y1 * steigung, y1),
		Vector2(z0 + y1 * steigung, y1)
	])

	var b: AABB = prisma_x(
		id,
		x0,
		x1,
		umriss,
		farbe,
		m,
		fase
	)

	var e: NbTeil = _nb_teile[int(_nb_index[id])]
	e.gruppe = gruppe
	e.neigung = steigung
	e.flach = grenzen(
		Vector3(x0, y0, z0),
		Vector3(x1, y1, z1)
	)

	# Auch gegen anders ausgerichtete Nachbarn wird das
	# tatsaechliche geneigte Prisma verwendet.
	# Die acht Ecken folgen derselben Reihenfolge wie NB_FLAECHEN.
	e.ecken = PackedVector3Array([
		Vector3(x0, y0, z0 + y0 * steigung),
		Vector3(x1, y0, z0 + y0 * steigung),
		Vector3(x1, y1, z0 + y1 * steigung),
		Vector3(x0, y1, z0 + y1 * steigung),
		Vector3(x0, y0, z1 + y0 * steigung),
		Vector3(x1, y0, z1 + y0 * steigung),
		Vector3(x1, y1, z1 + y1 * steigung),
		Vector3(x0, y1, z1 + y1 * steigung)
	])

	return b


func _nb_bugband(
	id: String,
	gruppe: String,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	grund: float,
	t: float,
	s: Baustil
) -> void:
	var nx: int = maxi(1, roundi((x1 - x0) / s.raster.x))

	for i: int in range(nx):
		var a: float = lerpf(x0, x1, float(i) / float(nx))
		var b: float = lerpf(x0, x1, float(i + 1) / float(nx))

		if i > 0:
			a += NB_FUGE * 0.5
		if i < nx - 1:
			b -= NB_FUGE * 0.5

		schraegfeld(
			"%s_aussen_%d" % [id, i],
			gruppe,
			a, b, y0, y1,
			grund, t,
			0.0, NB_HAUT,
			blechfarbe(s, i, 0, 3),
			blechmaterial(s)
		)

		var mitte: float = (a + b) * 0.5
		var halb: float = minf(s.spantbreite * 0.5, (b - a) * 0.45)

		schraegfeld(
			"%s_spant_%d" % [id, i],
			gruppe,
			mitte - halb, mitte + halb, y0, y1,
			grund, t,
			NB_HAUT, NB_HAUT + NB_KANAL,
			s.spant,
			Look.variant(0.75, 0.34, 0.45)
		)

		schraegfeld(
			"%s_innen_%d" % [id, i],
			gruppe,
			a, b, y0, y1,
			grund, t,
			NB_HAUT + NB_KANAL, NB_WAND,
			s.innen[i % s.innen.size()],
			Look.variant(0.75, 0.30, 0.40)
		)


## Geneigte Front mit zwei Scheiben, Mittelpfosten,
## massiven Seitenwangen und getrennten Wandlagen.
## Der normale Raumkasten muss mit bug_offen gebaut sein.
func schraegbug(
	id: String,
	innen: AABB,
	s: Baustil,
	ausladung: float,
	steigung: float,
	fenster_unten: float,
	fenster_oben: float,
	pfosten: float = 0.105,
	seitenrand: float = 0.22
) -> AABB:
	var z: float = innen.position.z
	var y0: float = innen.position.y - NB_WAND
	var y1: float = innen.end.y + NB_WAND
	var grund: float = z - ausladung - y0 * steigung
	var gruppe: String = id + "_schraege"

	var x0: float = innen.position.x
	var x1: float = innen.end.x
	var ganz0: float = x0 - NB_WAND
	var ganz1: float = x1 + NB_WAND

	var glas0: float = innen.position.y + fenster_unten
	var glas1: float = innen.position.y + fenster_oben

	var zoben: float = grund + y1 * steigung

	if zoben >= z - 0.025:
		push_error("Neubau: zu steiler Bug: " + id)
		return AABB()

	# Seitenwangen schliessen den keilfoermigen Vorbau.
	for sign_: float in [-1.0, 1.0]:
		var a: float = ganz0 if sign_ < 0.0 else x1
		var b: float = x0 if sign_ < 0.0 else ganz1

		var umriss: PackedVector2Array = PackedVector2Array([
			Vector2(grund + y0 * steigung, y0),
			Vector2(z, y0),
			Vector2(z, y1),
			Vector2(grund + y1 * steigung, y1)
		])

		prisma_x(
			id + ("_wange_bb" if sign_ < 0.0 else "_wange_sb"),
			a,
			b,
			umriss,
			s.kante,
			blechmaterial(s),
			0.022
		)

	# Unterer und oberer Abschluss zwischen den Wangen.
	for sign_: float in [-1.0, 1.0]:
		var a: float = y0 if sign_ < 0.0 else innen.end.y
		var b: float = innen.position.y if sign_ < 0.0 else y1

		var umriss: PackedVector2Array = PackedVector2Array([
			Vector2(grund + a * steigung, a),
			Vector2(z, a),
			Vector2(z, b),
			Vector2(grund + b * steigung, b)
		])

		prisma_x(
			id + ("_boden" if sign_ < 0.0 else "_dach"),
			x0,
			x1,
			umriss,
			s.spant if sign_ < 0.0 else s.bleche[0],
			blechmaterial(s),
			0.012
		)

	_nb_bugband(
		id + "_bruestung",
		gruppe,
		x0, x1,
		innen.position.y, glas0,
		grund, steigung, s
	)

	_nb_bugband(
		id + "_sturz",
		gruppe,
		x0, x1,
		glas1, innen.end.y,
		grund, steigung, s
	)

	var mitte: float = innen.get_center().x
	var p0: float = mitte - pfosten * 0.5
	var p1: float = mitte + pfosten * 0.5

	var felder: Array[Vector2] = [
		Vector2(x0, x0 + seitenrand),
		Vector2(p0, p1),
		Vector2(x1 - seitenrand, x1)
	]

	for i: int in range(felder.size()):
		schraegfeld(
			"%s_pfosten_%d" % [id, i],
			gruppe,
			felder[i].x,
			felder[i].y,
			glas0,
			glas1,
			grund,
			steigung,
			0.0,
			NB_WAND,
			s.spant if i == 1 else s.kante,
			blechmaterial(s),
			0.008
		)

	var scheiben: Array[Vector2] = [
		Vector2(x0 + seitenrand, p0),
		Vector2(p1, x1 - seitenrand)
	]

	for i: int in range(scheiben.size()):
		schraegfeld(
			"%s_glas_%d" % [id, i],
			gruppe,
			scheiben[i].x,
			scheiben[i].y,
			glas0,
			glas1,
			grund,
			steigung,
			NB_HAUT + 0.018,
			NB_HAUT + 0.054,
			Color.WHITE,
			glasmaterial(),
			0.002
		)

	# Diese Zelle vermittelt die Sicht zum Hauptinnenraum.
	# Die Kollision folgt den tatsaechlichen geneigten Flaechen.
	var sichtbox: AABB = grenzen(
		Vector3(x0, innen.position.y, grund + glas0 * steigung),
		Vector3(x1, innen.end.y, z)
	)

	_cell(
		id + "_sicht",
		sichtbox.position,
		sichtbox.end,
		"tuer",
		Vector3.FORWARD
	)

	return grenzen(
		Vector3(ganz0, y0, grund + y0 * steigung),
		Vector3(ganz1, y1, z)
	)


## --------------------------------------------------------------------
## Licht und Stromversorgung
## --------------------------------------------------------------------

func deckenlicht(
	id: String,
	raum: String,
	innen: AABB,
	delta: Vector3 = Vector3.ZERO,
	s: Baustil = null
) -> AABB:
	var v: Baustil = stil if s == null else s
	var m: ShaderMaterial = Look.variant(0.9).duplicate() as ShaderMaterial

	var b: AABB = modell(
		id,
		"f_deckenlampe",
		innenwand(innen, Vector3.UP),
		Vector3.DOWN,
		Basis.IDENTITY,
		delta,
		raum,
		0.0,
		m
	)

	var n: Node3D = bauteil(id)
	_lampe(raum, n, m)

	var o: OmniLight3D = n.get_meta("licht") as OmniLight3D
	o.light_color = v.licht
	o.light_energy = v.lichtenergie
	o.omni_range = v.lichtweite
	o.light_specular = 0.40
	o.set_meta("e", o.light_energy)

	return b


## Flaches Leuchtenprofil mit zurueckgesetztem Diffusor.
## Das Profil sitzt mit seiner Rueckseite an der Decke.
## Gehaeuse und Lichtfeld bilden ein gemeinsames schneidbares Teil.
func lichtband(
	id: String,
	raum: String,
	decke_y: float,
	x: float,
	z: float,
	laenge: float,
	s: Baustil,
	breite: float = 0.165
) -> AABB:
	var k: MeshKit = MeshKit.new()

	var rand: float = 0.024
	var tiefe: float = 0.068
	var ruecken: float = 0.018
	var diffusor: float = 0.020
	var innen: float = breite - rand * 2.0

	var profil: PackedVector2Array = PackedVector2Array([
		Vector2(-breite * 0.5, 0.0),
		Vector2(breite * 0.5, 0.0),
		Vector2(breite * 0.5, -tiefe),
		Vector2(innen * 0.5, -tiefe),
		Vector2(innen * 0.5, -ruecken),
		Vector2(-innen * 0.5, -ruecken),
		Vector2(-innen * 0.5, -tiefe),
		Vector2(-breite * 0.5, -tiefe)
	])

	k.mat(Color("b4aea0"), 0.54, 0.30)
	k.extrude(profil, laenge, 0.003)

	k.mat(s.licht, 0.015, 0.24, 1.15)
	k.box(
		Vector3(innen, diffusor, laenge - 0.040),
		0.004,
		Vector3(0, -ruecken - diffusor * 0.5, 0)
	)

	var mat: ShaderMaterial = glattmaterial(
		1.0, 0.0, 0.0
	).duplicate() as ShaderMaterial

	var b: AABB = netzteil(
		id, k, Vector3(x, decke_y, z),
		Basis.IDENTITY, raum, mat
	)
	var n: Node3D = bauteil(id)
	dinge["technik|" + id] = n

	var o: OmniLight3D = OmniLight3D.new()
	o.position = Vector3(x, decke_y - 0.34, z)
	o.light_color = s.licht
	o.light_energy = s.lichtenergie
	o.light_specular = 0.20
	o.omni_range = s.lichtweite
	o.omni_attenuation = 1.22
	o.distance_fade_enabled = true
	o.distance_fade_begin = 32.0
	o.distance_fade_length = 8.0
	o.set_meta("raum", raum)
	o.set_meta("e", s.lichtenergie)
	add_child(o)

	n.set_meta("licht", o)

	if not _lampen.has(raum):
		_lampen[raum] = []

	_lampen[raum].push_back([o, mat, false])
	return b


## Zusammengehoerige Leuchten koennen denselben Stromkreis benutzen.
func arbeitslicht(
	id: String,
	basisflaeche: AABB,
	n: Vector3,
	delta: Vector3,
	stromkreis: String,
	farbe: Color = Color(1.0, 0.82, 0.61)
) -> AABB:
	var rot: Basis = quer(n)
	var m: ShaderMaterial = Look.variant(0.8).duplicate() as ShaderMaterial

	var b: AABB = modell(
		id,
		"c_strahler",
		basisflaeche,
		n,
		rot,
		delta,
		"#haut",
		0.0,
		m
	)

	var o: OmniLight3D = OmniLight3D.new()
	o.position = flaeche(b, n) + n * 0.18
	o.light_color = farbe
	o.light_energy = 1.55
	o.light_specular = 0.35
	o.omni_range = 5.20
	o.omni_attenuation = 1.50
	o.set_meta("raum", "#haut")
	o.set_meta("e", o.light_energy)
	add_child(o)

	bauteil(id).set_meta("licht", o)

	if not _lampen.has(stromkreis):
		_lampen[stromkreis] = []

	_lampen[stromkreis].push_back([o, m, false])
	return b


func geraet(q: Dictionary) -> void:
	var liste: Array = plan.d.geraete
	liste.push_back(q)


## --------------------------------------------------------------------
## Physische Versorgung der neuen Baureihen
## --------------------------------------------------------------------

func echte_leitungen() -> void:
	_nb_echt = true


## Benannter Anschluss eines konkreten Geraets.
## Eine Dose darf mehrere Anschluesse besitzen.
func netzanschluss(
	name_: String,
	teil_id: String,
	p: Vector3
) -> void:
	if not _nb_anschluesse.has(name_):
		_nb_anschluesse[name_] = []

	var liste: Array = _nb_anschluesse[name_]
	liste.push_back([teil_id, p])


func netzdose(
	id: String,
	p: Vector3,
	mass_: Vector3,
	raum: String,
	farbe: Color = NB_EISEN
) -> AABB:
	var b := block(id, kasten(p, mass_), farbe, raum, 0.017)
	_nb_dosen[id] = b
	dinge["technik|" + id] = bauteil(id)
	return b


func _nb_weg_merke(
	id: String,
	s: Netz.Strang,
	a: Vector3,
	b: Vector3
) -> void:
	var w := NbWeg.new()
	w.id = id
	w.medium = s.medium
	w.a = s.a
	w.b = s.b
	w.anfang = a
	w.ende = b
	w.strang = s
	_nb_wege.push_back(w)


func _nb_weg_gueltig(id: String, weg: PackedVector3Array) -> bool:
	if weg.size() < 2:
		push_error("Neubau: Leitung ohne Weg: " + id)
		return false

	for i: int in range(weg.size() - 1):
		if weg[i].distance_to(weg[i + 1]) < 0.012:
			push_error(
				"Neubau: doppelte Anschlussstelle %s bei %d" % [id, i]
			)
			return false

	return true


## Montage der Kabel auf den tatsächlich gebauten Oberflächen.
## Die Dreiecke werden nur während des Schiffbaus ausgewertet.

var _nb_kabelplaene: Array[Dictionary] = []
var _nb_montageflaechen: Dictionary = {}
var _nb_raumwechsel: Dictionary = {}


## Wechsel des Montageraums ab einem bestimmten ursprünglichen Wegpunkt.
## Besonders für Leitungsdurchführungen zwischen Kabine und Außenhaut.
func kabelraum(id: String, ab: int, raum: String) -> void:
	if not _nb_raumwechsel.has(id):
		_nb_raumwechsel[id] = []

	(_nb_raumwechsel[id] as Array).push_back([ab, raum])


func _nb_montageraum(id: String, i: int, standard: String) -> String:
	var raum := standard
	var zuletzt := -1

	for q: Array in _nb_raumwechsel.get(id, []):
		var ab := int(q[0])
		if ab <= i and ab > zuletzt:
			raum = String(q[1])
			zuletzt = ab

	return raum


func _nb_dreiecke(e: NbTeil) -> PackedVector3Array:
	if _nb_montageflaechen.has(e.id):
		return _nb_montageflaechen[e.id] as PackedVector3Array

	var punkte := PackedVector3Array()

	if not is_instance_valid(e.node):
		return punkte

	var inv := global_transform.affine_inverse()

	for kind: Node in e.node.get_children():
		var mi := kind as MeshInstance3D

		if mi == null or mi.mesh == null:
			continue

		var xf := inv * mi.global_transform
		var f := mi.mesh.get_faces()

		punkte.append_array(xf * f)

	_nb_montageflaechen[e.id] = punkte

	return punkte


## Nächster Punkt eines Dreiecks einschließlich seiner Randkanten.
static func _nb_dreieckspunkt(
	p: Vector3,
	a: Vector3,
	b: Vector3,
	c: Vector3
) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := p - a

	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)

	if d1 <= 0.0 and d2 <= 0.0:
		return a

	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)

	if d3 >= 0.0 and d4 <= d3:
		return b

	var vc := d1 * d4 - d3 * d2

	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / maxf(d1 - d3, 0.000000001))

	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)

	if d6 >= 0.0 and d5 <= d6:
		return c

	var vb := d5 * d2 - d1 * d6

	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / maxf(d2 - d6, 0.000000001))

	var va := d3 * d6 - d5 * d4

	if va <= 0.0 and d4 >= d3 and d5 >= d6:
		var t := (d4 - d3) / maxf(
			(d4 - d3) + (d5 - d6), 0.000000001
		)
		return b + (c - b) * t

	var nenner := va + vb + vc

	if absf(nenner) < 0.000000000001:
		return a

	return a + ab * (vb / nenner) + ac * (vc / nenner)


static func _nb_abstand_kasten(p: Vector3, b: AABB) -> float:
	return p.distance_squared_to(p.clamp(b.position, b.end))


func _nb_teilraum(e: NbTeil) -> String:
	if not is_instance_valid(e.node):
		return ""

	if e.node.has_meta("raum"):
		return String(e.node.get_meta("raum"))

	for kind: Node in e.node.get_children():
		if kind.has_meta("raum"):
			return String(kind.get_meta("raum"))

	return "#haut"


func _nb_als_unterlage(e: NbTeil, raum: String) -> bool:
	if not is_instance_valid(e.node):
		return false

	if e.node.is_queued_for_deletion():
		return false

	if _nb_teilraum(e) != raum:
		return false

	var was := String(e.node.get_meta("was", e.id))

	if was == "scheibe":
		return false

	for wort: String in [
		"scheibe", "fenster", "glas",
		"stecker_", "schelle_", "leitung_", "rohrmuffe",
		"kabelhaube", "kanal_vorn"
	]:
		if e.id.contains(wort):
			return false

	return true


func _nb_freier_punkt(p: Vector3, r: float) -> bool:
	for f: Freiraum in _nb_frei:
		if f.box.grow(r).has_point(p):
			return false

	return true


func _nb_freie_strecke(a: Vector3, b: Vector3, r: float) -> bool:
	for f: Freiraum in _nb_frei:
		var box := f.box.grow(r)

		if box.has_point(a) or box.has_point(b):
			return false

		if box.intersects_segment(a, b) != null:
			return false

	return true


## Der Schellenring liegt vor der Oberfläche.
## In bereits ausreichend weit abstehenden Leitungen bleibt die
## gewünschte Führung erhalten, der Fuß überbrückt den Abstand.
func _nb_schellenplatz(
	p: Vector3,
	achse: Vector3,
	r: float,
	raum: String
) -> Dictionary:
	var best := {}
	var bd := 0.6001
	var ringradius := r + 0.020

	for e: NbTeil in _nb_teile:
		if _nb_abstand_kasten(p, e.box) > bd * bd:
			continue

		if not _nb_als_unterlage(e, raum):
			continue

		var f := _nb_dreiecke(e)

		for i: int in range(0, f.size(), 3):
			var a := f[i]
			var b := f[i + 1]
			var c := f[i + 2]

			# Godot verwendet im Uhrzeigersinn gewickelte Dreiecke.
			var n := (c - a).cross(b - a)

			if n.length_squared() < 0.000000001:
				continue

			n = n.normalized()

			# Eine Stirnfläche quer zum Kabel ist kein Schellenbett.
			if absf(n.dot(achse)) > 0.78:
				continue

			var signiert := (p - a).dot(n)
			if signiert < -0.008 or signiert > bd:
				continue

			var fuss := _nb_dreieckspunkt(p, a, b, c)
			var dist := p.distance_to(fuss)

			if dist >= bd or dist > 0.60:
				continue

			# Randtreffer nur bei brauchbarer Auflage übernehmen.
			var seitlich := (p - fuss).slide(n).length()
			if seitlich > 0.026:
				continue

			var hoehe := clampf(
				maxf(signiert, ringradius + 0.021),
				ringradius + 0.021, 0.265
			)

			var mitte := fuss + n * hoehe

			if not _nb_freier_punkt(mitte, ringradius + 0.005):
				continue

			if not _nb_freie_strecke(
				fuss + n * 0.006, mitte, 0.017
			):
				continue

			bd = dist

			best = {
				"p": mitte,
				"fuss": fuss,
				"n": n,
				"teil": e.node,
				"raum": raum,
				"schelle": true
			}

	return best


## Zuordnung zum ausdrücklich genannten Anschlusskörper.
## Mehrere Anschlüsse eines Verteilers dürfen denselben Netznamen tragen.
func _nb_anschlussteil(name_: String, p: Vector3) -> NbTeil:
	var id := ""
	var bd := INF

	for q: Array in _nb_anschluesse.get(name_, []):
		var ort: Vector3 = q[1]
		var d := ort.distance_squared_to(p)
		var kandidat := String(q[0])

		if d < bd and _nb_index.has(kandidat):
			bd = d
			id = kandidat

	if id == "" and _nb_index.has(name_):
		id = name_

	if id == "":
		return null

	return _nb_teile[int(_nb_index[id])]


## Die Anschlussfläche wird am echten Gehäuse gesucht.
## Auch versenkte oder schräg angesetzte Planpunkte werden nach außen
## auf die Oberfläche des angegebenen Gerätes geführt.
func _nb_steckerplatz(
	name_: String,
	p: Vector3,
	nach: Vector3,
	r: float,
	raum: String,
	max_laenge: float
) -> Dictionary:
	var e := _nb_anschlussteil(name_, p)

	if e == null or not is_instance_valid(e.node):
		return {}

	var f := _nb_dreiecke(e)
	var d := (nach - p).normalized()

	if d.length_squared() < 0.1:
		return {}

	var bd := INF
	var auf := Vector3.ZERO
	var normal := Vector3.ZERO

	for i: int in range(0, f.size(), 3):
		var a := f[i]
		var b := f[i + 1]
		var c := f[i + 2]

		var n := (c - a).cross(b - a)

		if n.length_squared() < 0.000000001:
			continue

		n = n.normalized()

		if n.dot(d) < 0.085:
			continue

		var q := _nb_dreieckspunkt(p, a, b, c)
		var dist := p.distance_to(q)

		if dist > 0.40:
			continue

		var wert := dist + (1.0 - n.dot(d)) * 0.041

		if wert < bd:
			bd = wert
			auf = q
			normal = n

	if not is_finite(bd):
		return {}

	# Bei aufgesetzten Blenden die äußerste Fläche auf derselben
	# Anschlussachse benutzen.
	var aussen := auf + normal * 0.205
	var dorthin := auf - normal * 0.018
	var vorgelagert := 0.0

	for i: int in range(0, f.size(), 3):
		var treffer: Variant = Geometry3D.segment_intersects_triangle(
			aussen, dorthin, f[i], f[i + 1], f[i + 2]
		)

		if treffer == null:
			continue

		var q: Vector3 = treffer
		var abstand := (q - auf).dot(normal)

		if abstand > vorgelagert:
			vorgelagert = abstand

	auf += normal * vorgelagert

	var laenge := clampf(max_laenge, 0.024, 0.118)

	var teilraum := _nb_teilraum(e)
	if teilraum == "":
		teilraum = raum

	return {
		"p": auf + normal * (laenge - 0.006),
		"fuss": auf,
		"n": normal,
		"teil": e.node,
		"raum": teilraum,
		"schelle": false,
		"laenge": laenge,
		"radius": r
	}


## Die einzige feste Verbindung des Beschlags ist sein wirklicher Träger.
func _nb_beschlag(
	id: String,
	montage: Dictionary,
	achse: Vector3,
	r: float
) -> Node3D:
	var k := MeshKit.new()

	var p: Vector3 = montage.p
	var fuss: Vector3 = montage.fuss
	var n: Vector3 = montage.n
	var traeger := montage.teil as Node3D
	var raum := String(montage.raum)

	var schelle := bool(montage.schelle)

	if schelle:
		var a := achse.normalized()

		if a.length_squared() < 0.1:
			a = MeshKit.basis_y(n).x

		var ri := r + 0.007
		var ra := r + 0.020
		var t := 0.016

		# Geschlossener Stahlring.
		k.mat(Color("a9b5b8"), 0.78, 0.34)
		k.push_dir(Vector3.ZERO, a)
		k.lathe(PackedVector2Array([
			Vector2(ri, -t),
			Vector2(ra - 0.004, -t),
			Vector2(ra, -t + 0.004),
			Vector2(ra, t - 0.004),
			Vector2(ra - 0.004, t),
			Vector2(ri, t),
			Vector2(ri, -t)
		]), 16)
		k.pop()

		# Der Sockel steckt 7 mm in der tragenden Oberfläche.
		var h := p.distance_to(fuss)
		var sockel := fuss - p + n * 0.005

		k.mat(Color("46545c"), 0.68, 0.39)
		k.push_dir(sockel, n)
		k.cyl(0.032, 0.024, 12, 0.004)
		k.pop()

		var quer := n.slide(a)
		if quer.length_squared() < 0.001:
			quer = MeshKit.basis_y(a).x
		quer = quer.normalized()

		var unten := -n * (h - 0.012)
		var oben := -quer * (ra - 0.006)
		var steg := oben - unten

		if steg.length() > 0.004:
			k.mat(Color("687881"), 0.76, 0.34)
			k.push_dir((unten + oben) * 0.5, steg)
			k.cyl(0.014, steg.length() + 0.010, 10, 0.003)
			k.pop()

	else:
		var l := float(montage.laenge)

		# Kurze Buchse und Stecker stehen normal zum Gehäuse.
		# Der kleinste Radius sitzt auf der Gehäuseseite.
		var r0 := r * 1.19
		var r1 := r * 1.64

		k.push_dir(fuss - p, n)

		k.mat(Color("46515a"), 0.66, 0.38)
		k.lathe(PackedVector2Array([
			Vector2(r * 0.84, -0.007),
			Vector2(r0, -0.007),
			Vector2(r0, l * 0.18),
			Vector2(r1, l * 0.31),
			Vector2(r1, l * 0.69),
			Vector2(r * 1.23, l),
			Vector2(r * 0.84, l),
			Vector2(r * 0.84, -0.007)
		]), 16)

		k.mat(Color("c5ab72"), 0.76, 0.31)
		k.push(Vector3(0, l * 0.50, 0))
		k.torus(r1, minf(0.006, l * 0.12), 16, 6)
		k.pop()

		k.pop()

	var knoten: StaticBody3D = teil(
		k, p, id, raum, null, Look.variant(0.82)
	)

	knoten.set_meta("bau_id", id)
	knoten.set_meta("nb_traeger", String(traeger.get_meta("bau_id", "")))

	trag.tie(knoten, traeger, fuss)

	return knoten


## Wird eine Schelle selbst entfernt, verliert die Punktkette ihren Halt.
## Die Marken bleiben auch nach dem Aufteilen eines Kabels erhalten.
func _nb_halt_verloren(id: String, marke: int) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return

	for f: NbKabel in _nb_kabel:
		if f.id != id:
			continue

		var c := f.kabel

		if not is_instance_valid(c) or c.is_queued_for_deletion():
			continue

		for j: int in mini(f.marken.size(), c.pinned.size()):
			if f.marken[j] == marke:
				c.pinned[j] = 0
				f.marken[j] = -1
				c.calm = 0.0


func _nb_zusatzhalter(
	a: Vector3,
	b: Vector3,
	r: float,
	raum: String
) -> Dictionary:
	var d := (b - a).normalized()

	for t: float in [0.50, 0.36, 0.64, 0.25, 0.75]:
		var q := _nb_schellenplatz(a.lerp(b, t), d, r, raum)

		if q.is_empty():
			continue

		var p: Vector3 = q.p

		if p.distance_to(a) < 0.18 or p.distance_to(b) < 0.18:
			continue

		if not _nb_freie_strecke(a, p, r + 0.008):
			continue

		if not _nb_freie_strecke(p, b, r + 0.008):
			continue

		return q

	return {}


## Lange Spannweiten erhalten, soweit möglich, zusätzliche echte Halter.
func _nb_abstaende(
	id: String,
	montagen: Array[Dictionary],
	r: float
) -> void:
	var j := 0
	var eingefuegt := 0

	while j + 1 < montagen.size():
		var a: Vector3 = montagen[j].p
		var b: Vector3 = montagen[j + 1].p
		var l := a.distance_to(b)

		if l <= 1.50:
			j += 1
			continue

		var raum := String(montagen[j].raum)
		var q := _nb_zusatzhalter(a, b, r, raum)

		if q.is_empty() and raum != String(montagen[j + 1].raum):
			q = _nb_zusatzhalter(
				a, b, r, String(montagen[j + 1].raum)
			)

		if not q.is_empty() and eingefuegt < 96:
			var p: Vector3 = q.p

			if maxf(p.distance_to(a), p.distance_to(b)) < l - 0.08:
				montagen.insert(j + 1, q)
				eingefuegt += 1
				continue

		push_warning(
			"Neubau: Kabel ohne Halt %s, Abschnitt %d: %.2f m"
			% [id, j, l]
		)

		j += 1


func _nb_kabel_montieren() -> void:
	for q: Dictionary in _nb_kabelplaene:
		_nb_kabel_montage(q)

	_nb_kabelplaene.clear()
	_nb_montageflaechen.clear()
	_nb_raumwechsel.clear()


func _nb_kabel_montage(q: Dictionary) -> void:
	var id := String(q.id)
	var alt: PackedVector3Array = q.weg
	var r := float(q.radius)
	var raum := String(q.raum)
	var straenge: Array[Netz.Strang] = q.straenge

	var direkt := alt[0].distance_to(alt[-1])

	var vorn := _nb_steckerplatz(
		String(q.von), alt[0], alt[1], r,
		_nb_montageraum(id, 0, raum),
		minf(direkt * 0.29, alt[0].distance_to(alt[1]) * 0.52)
	)

	var hinten := _nb_steckerplatz(
		String(q.zu), alt[-1], alt[-2], r,
		_nb_montageraum(id, alt.size() - 1, raum),
		minf(direkt * 0.29, alt[-1].distance_to(alt[-2]) * 0.52)
	)

	if vorn.is_empty() or hinten.is_empty():
		push_warning("Neubau: Anschlussfläche fehlt: " + id)

		for s: Netz.Strang in straenge:
			s.wege.push_back([alt[0], alt[-1]])
			s.raeume.push_back(raum)
			s.teile.push_back(null)
			s.bruch.push_back(s.teile.size() - 1)
		return

	var montagen: Array[Dictionary] = [vorn]
	var ende: Vector3 = hinten.p

	for i: int in range(1, alt.size() - 1):
		var a := alt[i + 1] - alt[i - 1]

		if a.length_squared() < 0.000001:
			a = alt[i + 1] - alt[i]

		var m := _nb_schellenplatz(
			alt[i], a.normalized(), r,
			_nb_montageraum(id, i, raum)
		)

		if m.is_empty():
			continue

		var p: Vector3 = m.p
		var vorher: Vector3 = montagen[-1].p

		# Insbesondere am letzten Stecker keine Schelle in die Buchse setzen.
		var abstand := maxf(0.124, r * 4.8)

		if p.distance_to(vorher) < abstand:
			continue

		if p.distance_to(ende) < abstand:
			continue

		if not _nb_freie_strecke(vorher, p, r + 0.008):
			continue

		montagen.push_back(m)

	montagen.push_back(hinten)

	_nb_abstaende(id, montagen, r)

	var weg := PackedVector3Array()
	var raeume: Array[String] = []

	for m: Dictionary in montagen:
		weg.push_back(m.p)
		raeume.push_back(String(m.raum))

	if not _nb_weg_gueltig(id, weg):
		for s: Netz.Strang in straenge:
			s.wege.push_back([alt[0], alt[-1]])
			s.raeume.push_back(raum)
			s.teile.push_back(null)
			s.bruch.push_back(s.teile.size() - 1)
		return

	for i: int in range(weg.size() - 1):
		if not _nb_freie_strecke(weg[i], weg[i + 1], r + 0.006):
			push_warning(
				"Neubau: Kabel kreuzt Freiraum: %s / %d" % [id, i]
			)

	# Die bereits eingetragenen Dosen bleiben als Strangteile erhalten.
	# Die geometrischen Abschnitte stehen immer vor diesen Zusatzteilen.
	for s: Netz.Strang in straenge:
		for i: int in range(weg.size() - 1):
			s.wege.insert(i, [weg[i], weg[i + 1]])
			s.raeume.insert(i, raeume[i])
			s.teile.insert(i, self)

	_nb_kabelkette(
		id, weg, raum, r, false,
		q.durchhang, straenge, raeume
	)

	for i: int in montagen.size():
		var m := montagen[i]
		var schelle := bool(m.schelle)
		var a: Vector3

		if i == 0:
			a = weg[1] - weg[0]
		elif i == weg.size() - 1:
			a = weg[-2] - weg[-1]
		else:
			var d0 := (weg[i] - weg[i - 1]).normalized()
			var d1 := (weg[i + 1] - weg[i]).normalized()
			a = d0 + d1

			if a.length_squared() < 0.00001:
				a = d1

		var kennung := (
			"schelle_%s_%d" % [id, i]
			if schelle else "stecker_%s_%d" % [id, i]
		)

		var knoten := _nb_beschlag(kennung, m, a, r)

		knoten.tree_exiting.connect(
			_nb_halt_verloren.bind(id, i), CONNECT_ONE_SHOT
		)

		if not schelle:
			for s: Netz.Strang in straenge:
				s.wege.push_back([m.fuss, m.p])
				s.raeume.push_back(String(m.raum))
				s.teile.push_back(knoten)


## Die Haltelaengen ergeben sich aus dem wirklichen Verlauf.
## Kein Kabel bekommt mehr als Cable.MAX Stuetzpunkte.
func kabel(
	id: String,
	von: String,
	zu: String,
	weg: PackedVector3Array,
	raum: String = "#haut",
	radius: float = 0.028,
	daten: bool = false,
	bewegt: bool = false,
	durchhang: Vector3 = Vector3.DOWN,
	nur_daten: bool = false
) -> void:
	_nb_echt = true

	if _nb_kabel_ids.has(id):
		push_error("Neubau: doppelte Kabelkennung: " + id)
		return
	if not _nb_weg_gueltig(id, weg):
		return

	_nb_kabel_ids[id] = true

	var medien: Array[String] = []
	if not nur_daten:
		medien.push_back("strom")
	if daten or nur_daten:
		medien.push_back("daten")

	var straenge: Array[Netz.Strang] = []

	for medium: String in medien:
		var s := netz.strang(medium, von, zu, radius)

		straenge.push_back(s)
		_nb_weg_merke(id, s, weg[0], weg[-1])

	if not bewegt:
		var q := {
			"id": id,
			"von": von,
			"zu": zu,
			"weg": weg.duplicate(),
			"raum": raum,
			"radius": radius,
			"durchhang": durchhang,
			"straenge": straenge
		}

		if _nb_fertig:
			_nb_kabel_montage(q)
			_nb_montageflaechen.clear()
		else:
			_nb_kabelplaene.push_back(q)

		return

	# Bewegliche Leitungen besitzen ihre eigenen Halter auf den Gliedern.
	for s: Netz.Strang in straenge:
		for i: int in range(weg.size() - 1):
			s.wege.push_back([weg[i], weg[i + 1]])
			s.raeume.push_back(raum)
			s.teile.push_back(self)

	var raeume: Array[String] = []
	_nb_kabelkette(id, weg, raum, radius, true, durchhang, straenge, raeume)


func _nb_kabelkette(
	id: String,
	weg: PackedVector3Array,
	raum: String,
	radius: float,
	bewegt: bool,
	durchhang: Vector3,
	straenge: Array[Netz.Strang],
	raeume: Array[String]
) -> void:
	var teilung := PackedInt32Array()
	var schritt := 0.205

	# Wenn möglich bleibt ein kompletter beweglicher Flügel eine Kette.
	while true:
		teilung.clear()

		var summe := 1

		for i: int in range(weg.size() - 1):
			var laenge := weg[i].distance_to(weg[i + 1])
			var zahl := clampi(ceili(laenge / schritt), 2, Cable.MAX - 1)

			teilung.push_back(zahl)
			summe += zahl

		if not bewegt or summe <= Cable.MAX or schritt >= 1.0:
			break

		schritt *= 1.12

	var c := Cable.new()
	c.radius = radius

	var f := NbKabel.new()
	f.id = id
	f.kabel = c
	f.straenge = straenge
	f.raum = raum
	f.bewegt = bewegt
	f.letzte_punkte = weg.duplicate()

	if not raeume.is_empty():
		f.raum = raeume[0]

	for i: int in range(weg.size() - 1):
		var a := weg[i]
		var b := weg[i + 1]
		var d := a.distance_to(b)
		var n := teilung[i]

		var zielraum := raum if raeume.is_empty() else raeume[i]

		# Teilung ausschließlich auf einem wirklichen Haltepunkt.
		# Keine unbeweglichen Hilfspunkte mitten im freien Kabel.
		if not c.pts.is_empty() and (
			c.pts.size() + n + 1 > Cable.MAX
			or f.raum != zielraum
		):
			c._add(a, true)
			f.marken.push_back(i)
			_nb_kabel_einhaengen(f)

			c = Cable.new()
			c.radius = radius

			f = NbKabel.new()
			f.id = id
			f.kabel = c
			f.straenge = straenge
			f.raum = zielraum
			f.bewegt = bewegt
			f.letzte_punkte = weg.duplicate()

		var bauch := durchhang * minf(0.031, d * 0.018)

		if bewegt:
			bauch = Vector3.ZERO
		elif not _nb_freier_punkt((a + b) * 0.5 + bauch, radius + 0.008):
			bauch = Vector3.ZERO

		for j: int in n:
			var u := float(j) / float(n)
			var p := a.lerp(b, u) + bauch * sin(PI * u)

			c._add(p, j == 0)
			f.marken.push_back(i if j == 0 else -1)
			f.abschnitte.push_back(i)

			var v := float(j + 1) / float(n)
			var folge := a.lerp(b, v) + bauch * sin(PI * v)

			c.rest.push_back(
				p.distance_to(folge) * (1.001 if bewegt else 1.003)
			)

	c._add(weg[-1], true)
	f.marken.push_back(weg.size() - 1)
	_nb_kabel_einhaengen(f)

	# Die Beschläge entstehen in _nb_kabel_montage().
	# Bewegliche Beschläge sind Bestandteil der jeweiligen Gelenke.


func _nb_kabel_einhaengen(f: NbKabel) -> void:
	var c := f.kabel

	c.nb_schnitt = _nb_kabel_trennen.bind(f)
	c.nb_bewegt = f.bewegt
	c.set_meta("raum", f.raum)
	c.set_meta("nb_kabel_id", f.id)
	add_child(c)
	_nb_kabel.push_back(f)

	if _nb_fertig:
		var kandidat: Variant = _nb_ansicht.get(f.raum)

		if is_instance_valid(kandidat) and kandidat is Node3D:
			f.sicht = kandidat as Node3D
		else:
			f.sicht = null
			_nb_ansicht.erase(f.raum)


## Uebernimmt auch kurze Endstuecke am Stecker.
## Die abgeschnittene Spitze erhaelt einen eigenen freien Punkt.
func _nb_kabel_trennen(
	c: Cable,
	i: int,
	wo: Vector3,
	f: NbKabel
) -> void:
	if i < 0 or i >= c.pts.size() - 1:
		return

	var abschnitt := f.abschnitte[i]
	var p := c.pts.duplicate()
	var alt := c.prev.duplicate()
	var pins := c.pinned.duplicate()
	var marken := f.marken.duplicate()
	var abschnitte := f.abschnitte.duplicate()
	var fray_a := c.fray_a
	var fray_b := c.fray_b
	var schnitte: Array = c.schnitte
	schnitte.push_back(wo)

	var richtung := (p[i + 1] - p[i]).normalized()
	if richtung.length_squared() < 0.1:
		richtung = Vector3.RIGHT

	var stoss := richtung.cross(Vector3.UP)
	if stoss.length_squared() < 0.01:
		stoss = richtung.cross(Vector3.RIGHT)
	stoss = stoss.normalized() * 0.018

	for seite: int in 2:
		var neu: Cable = c if seite == 0 else Cable.new()
		var nf: NbKabel = f if seite == 0 else NbKabel.new()

		if seite == 1:
			nf.id = f.id
			nf.kabel = neu
			nf.straenge = f.straenge
			nf.raum = f.raum
			nf.bewegt = f.bewegt
			nf.letzte_punkte = f.letzte_punkte.duplicate()
			neu.radius = c.radius
			neu.wall = c.wall
			neu.has_wall = c.has_wall
			neu.schnitte = schnitte

		var punkte := PackedVector3Array()
		var vorher := PackedVector3Array()
		var fest := PackedByteArray()
		var tags := PackedInt32Array()
		var seg := PackedInt32Array()

		if seite == 0:
			for j: int in range(i + 1):
				punkte.push_back(p[j])
				vorher.push_back(alt[j])
				fest.push_back(pins[j])
				tags.push_back(marken[j])
				if j < i:
					seg.push_back(abschnitte[j])

			var ende := wo - richtung * 0.006
			if ende.distance_to(punkte[-1]) < 0.009:
				ende = punkte[-1] + richtung * 0.012
			punkte.push_back(ende)
			vorher.push_back(ende - stoss)
			fest.push_back(0)
			tags.push_back(-1)
			seg.push_back(abschnitt)

		else:
			var anfang := wo + richtung * 0.006
			if anfang.distance_to(p[i + 1]) < 0.009:
				anfang = p[i + 1] - richtung * 0.012

			punkte.push_back(anfang)
			vorher.push_back(anfang + stoss)
			fest.push_back(0)
			tags.push_back(-1)
			seg.push_back(abschnitt)

			for j: int in range(i + 1, p.size()):
				punkte.push_back(p[j])
				vorher.push_back(alt[j])
				fest.push_back(pins[j])
				tags.push_back(marken[j])
				if j < p.size() - 1:
					seg.push_back(abschnitte[j])

		if punkte.size() == 2:
			punkte.insert(1, punkte[0].lerp(punkte[1], 0.5))
			vorher.insert(1, vorher[0].lerp(vorher[1], 0.5))
			fest.insert(1, 0)
			tags.insert(1, -1)
			seg.push_back(seg[0])

		var laengen := PackedFloat32Array()
		for j: int in range(punkte.size() - 1):
			laengen.push_back(maxf(0.001, punkte[j].distance_to(punkte[j + 1])))

		nf.marken = tags
		nf.abschnitte = seg

		neu.stellen(
			punkte, laengen, fest,
			fray_a if seite == 0 else 1.0,
			1.0 if seite == 0 else fray_b
		)
		neu.prev = vorher

		if seite == 1:
			_nb_kabel_einhaengen(nf)

	for s: Netz.Strang in f.straenge:
		if not s.bruch.has(abschnitt):
			s.bruch.push_back(abschnitt)

	c.was_cut.emit(wo)

	if has_signal("cable_cut"):
		emit_signal("cable_cut", wo)

	netz.rechnen()


## Mitwandernde Schellen eines Gelenkarms.
## Freie Schnittenden werden hierbei nie wieder festgesteckt.
func kabel_stellen(id: String, weg: PackedVector3Array) -> void:
	for f: NbKabel in _nb_kabel:
		if f.id != id or not f.bewegt:
			continue

		var c := f.kabel
		if not is_instance_valid(c):
			continue
		if f.letzte_punkte.size() != weg.size():
			continue

		var erster := -1

		for j: int in c.pts.size():
			var m := f.marken[j]
			if m < 0 or m >= weg.size() or c.pinned[j] == 0:
				continue

			if erster >= 0:
				var ma := f.marken[erster]
				var da := weg[ma] - f.letzte_punkte[ma]
				var db := weg[m] - f.letzte_punkte[m]

				for h: int in range(erster + 1, j):
					var u := float(h - erster) / float(j - erster)
					var delta := da.lerp(db, u)
					c.pts[h] += delta
					c.prev[h] += delta

				var l := weg[ma].distance_to(weg[m]) / float(j - erster)
				for h: int in range(erster, j):
					c.rest[h] = maxf(0.001, l * 1.001)

			c.pts[j] = weg[m]
			c.prev[j] = weg[m]
			erster = j

		f.letzte_punkte = weg.duplicate()
		c.calm = 0.0
		c._upload()

		for s: Netz.Strang in f.straenge:
			for j: int in range(weg.size() - 1):
				if not s.bruch.has(j):
					s.wege[j] = [weg[j], weg[j + 1]]


## Nach einem mechanischen Abriss fehlen die folgenden Schellen.
func kabel_abwerfen(id: String, ab_marke: int) -> void:
	var trennen: NbKabel = null
	var punkt := -1

	for f: NbKabel in _nb_kabel:
		if f.id != id:
			continue

		var c := f.kabel
		if not is_instance_valid(c):
			continue

		for j: int in c.pts.size():
			if f.marken[j] >= ab_marke:
				c.pinned[j] = 0
				f.marken[j] = -1
				c.calm = 0.0

		if trennen == null:
			for j: int in f.abschnitte.size():
				if f.abschnitte[j] == maxi(0, ab_marke - 1):
					trennen = f
					punkt = j
					break

	if trennen != null:
		var c := trennen.kabel
		var p := c.pts[punkt].lerp(c.pts[punkt + 1], 0.5)
		c.cut(punkt, p)


## --------------------------------------------------------------------
## Starre, hohle Leitungen
## --------------------------------------------------------------------

## Ein Rohrabschnitt mit Gehrung an beiden Enden.
## Die beiden Kreisringe werden auf ihre jeweiligen Schnittebenen
## projiziert. Der Innenmantel bekommt umgekehrte Normalen.
static func _nb_rohr_mesh(
	a: Vector3,
	b: Vector3,
	na: Vector3,
	nb: Vector3,
	radius: float,
	wand: float,
	farbe: Color
) -> MeshKit:
	var k := MeshKit.new()
	var d := (b - a).normalized()
	var basis := MeshKit.basis_y(d)
	var mitte := (a + b) * 0.5
	var zahl := 16
	var ra := radius
	var ri := radius - wand

	var aussen_a := PackedVector3Array()
	var aussen_b := PackedVector3Array()
	var innen_a := PackedVector3Array()
	var innen_b := PackedVector3Array()
	var normalen := PackedVector3Array()

	for i: int in zahl:
		var winkel := TAU * float(i) / float(zahl)
		var u := basis.x * cos(winkel) + basis.z * sin(winkel)
		var ua := u - d * (u.dot(na) / d.dot(na))
		var ub := u - d * (u.dot(nb) / d.dot(nb))

		aussen_a.push_back(a - mitte + ua * ra)
		aussen_b.push_back(b - mitte + ub * ra)
		innen_a.push_back(a - mitte + ua * ri)
		innen_b.push_back(b - mitte + ub * ri)
		normalen.push_back(u)

	for i: int in zahl:
		var j := (i + 1) % zahl

		k.mat(farbe, 0.76, 0.36)
		k.quad(
			k.vert(aussen_a[i], normalen[i]),
			k.vert(aussen_a[j], normalen[j]),
			k.vert(aussen_b[j], normalen[j]),
			k.vert(aussen_b[i], normalen[i])
		)

		k.mat(farbe.darkened(0.41), 0.61, 0.66)
		k.quad(
			k.vert(innen_a[i], -normalen[i]),
			k.vert(innen_b[i], -normalen[i]),
			k.vert(innen_b[j], -normalen[j]),
			k.vert(innen_a[j], -normalen[j])
		)

		k.mat(Color("b4bfc0"), 0.83, 0.32)
		k.quad(
			k.vert(aussen_a[i], -na),
			k.vert(innen_a[i], -na),
			k.vert(innen_a[j], -na),
			k.vert(aussen_a[j], -na)
		)
		k.quad(
			k.vert(aussen_b[i], nb),
			k.vert(aussen_b[j], nb),
			k.vert(innen_b[j], nb),
			k.vert(innen_b[i], nb)
		)

	return k


func rohrweg(
	id: String,
	medium: String,
	von: String,
	zu: String,
	weg: PackedVector3Array,
	raum: String = "#haut",
	radius: float = 0.074,
	wand: float = 0.012
) -> void:
	_nb_echt = true

	if medium not in ["sprit", "wasser"]:
		push_error("Neubau: unbekanntes Rohrmedium: " + medium)
		return

	if not _nb_weg_gueltig(id, weg):
		return

	if wand <= 0.0 or wand >= radius:
		push_error("Neubau: ungueltige Rohrwand: " + id)
		return

	var ebenen := PackedVector3Array()

	for i: int in weg.size():
		var a := (weg[maxi(1, i)] - weg[maxi(0, i - 1)]).normalized()
		var b := (
			weg[mini(weg.size() - 1, i + 1)]
			- weg[mini(weg.size() - 2, i)]
		).normalized()

		var normal := (a + b).normalized()
		if normal.dot(a) < 0.42:
			push_error("Neubau: zu enger Rohrbogen: " + id)
			return

		ebenen.push_back(normal)

	var farbe := Color("bd8c55") if medium == "sprit" else Color("598ba5")
	var s := netz.strang(medium, von, zu, radius)
	var vorher: Node3D = null

	for i: int in range(weg.size() - 1):
		var a := weg[i]
		var b := weg[i + 1]
		var richtung := (b - a).normalized()

		# Kleine Montagefuge innerhalb der uebergreifenden Muffe.
		var p := a + richtung * (0.008 if i > 0 else 0.0)
		var q := b - richtung * (0.008 if i < weg.size() - 2 else 0.0)

		var k := _nb_rohr_mesh(
			p, q, ebenen[i], ebenen[i + 1],
			radius, wand, farbe
		)

		var n: StaticBody3D = teil(
			k, (p + q) * 0.5, "leitung_" + medium,
			raum, null, Look.variant(0.82)
		)

		n.set_meta("bau_id", "%s_%d" % [id, i])
		n.set_meta("fest", true)

		s.wege.push_back([a, b])
		s.raeume.push_back(raum)
		s.teile.push_back(n)

		if vorher != null:
			trag.tie(vorher, n, a)

			var mk := MeshKit.new()
			mk.mat(Color("9ca9aa"), 0.82, 0.32)
			mk.lathe(PackedVector2Array([
				Vector2(radius * 0.86, -0.052),
				Vector2(radius * 1.39, -0.052),
				Vector2(radius * 1.39, 0.052),
				Vector2(radius * 0.86, 0.052),
				Vector2(radius * 0.86, -0.052)
			]), 16)

			var muffe: StaticBody3D = teil(
				mk, Vector3.ZERO, "rohrmuffe", raum, null,
				Look.variant(0.82),
				Transform3D(MeshKit.basis_y(ebenen[i]), a)
			)

			muffe.set_meta("bau_id", "%s_muffe_%d" % [id, i])
			trag.tie(muffe, vorher, a)
			trag.tie(muffe, n, a)

		if i == 0:
			_nb_rohr_ankern(n, von, a)
		if i == weg.size() - 2:
			_nb_rohr_ankern(n, zu, b)

		vorher = n

	_nb_weg_merke(id, s, weg[0], weg[-1])


func _nb_rohr_ankern(n: Node3D, name_: String, p: Vector3) -> void:
	var anschluesse: Array = _nb_anschluesse.get(name_, [])

	for e: Array in anschluesse:
		var id: String = e[0]
		var q: Vector3 = e[1]

		if q.distance_to(p) <= 0.025 and _nb_index.has(id):
			trag.tie(n, bauteil(id), p)
			return

	push_warning("Neubau: Rohr ohne Halter am Anschluss " + name_)


## --------------------------------------------------------------------
## Leitungspruefung und Sicht
## --------------------------------------------------------------------

func _nb_sicht_vorbereiten() -> void:
	_nb_ansicht.clear()

	for e: NbTeil in _nb_teile:
		var n := e.node
		if not is_instance_valid(n):
			continue

		var raum := String(n.get_meta("raum", ""))
		if raum == "" or _nb_ansicht.has(raum):
			continue

		for kind: Node in n.get_children():
			if kind is MeshInstance3D:
				_nb_ansicht[raum] = kind
				break

	for f: NbKabel in _nb_kabel:
		f.sicht = _nb_ansicht.get(f.raum) as Node3D


func _nb_physis(dt: float) -> void:
	var kamera := get_viewport().get_camera_3d()
	var auge := kamera.global_position if kamera != null else Vector3.ZERO

	for f: NbKabel in _nb_kabel:
		var c := f.kabel
		if not is_instance_valid(c) or c.is_queued_for_deletion():
			continue

		if is_instance_valid(f.sicht):
			c.visible = f.sicht.is_visible_in_tree()
		else:
			c.visible = true

		# Falls das Level Cable.all bereits bedient, kommt kein
		# zweiter Verlet-Schritt hinzu.
		if c._tick == f.letzter_tick:
			var kugeln: Array[Vector4] = []
			c.step(dt, kugeln, auge)

		f.letzter_tick = c._tick


func _physics_process(dt: float) -> void:
	super(dt)

	if _nb_fertig and _nb_echt:
		_nb_physis(dt)


func _nb_hat_anschluss(name_: String, ort: Vector3) -> bool:
	if _nb_dosen.has(name_):
		var b: AABB = _nb_dosen[name_]
		if b.grow(0.025).has_point(ort):
			return true

	var liste: Array = _nb_anschluesse.get(name_, [])

	for e: Array in liste:
		var p: Vector3 = e[1]
		if p.distance_to(ort) <= 0.025:
			return true

	return false


func _nb_wege_pruefen() -> void:
	var kanten: Dictionary = {}

	for w: NbWeg in _nb_wege:
		if w.strang == null or w.strang.teile.is_empty():
			push_warning("Neubau: leerer Strang " + w.id)
			continue

		if not _nb_hat_anschluss(w.a, w.anfang):
			push_warning("Neubau: unbestueckter Anschluss %s / %s" % [w.id, w.a])
		if not _nb_hat_anschluss(w.b, w.ende):
			push_warning("Neubau: unbestueckter Anschluss %s / %s" % [w.id, w.b])

		if not kanten.has(w.medium):
			kanten[w.medium] = {}

		var t: Dictionary = kanten[w.medium]

		for paar: Array in [[w.a, w.b], [w.b, w.a]]:
			var a: String = paar[0]
			var b: String = paar[1]

			if not t.has(a):
				t[a] = []
			(t[a] as Array).push_back(b)

	for g: Netz.Geraet in netz.geraete.values():
		for medium: String in g.braucht:
			var name_: String = g.braucht[medium]
			var graph: Dictionary = kanten.get(medium, {})
			var todo: Array[String] = [name_]
			var besucht: Dictionary = {}
			var gefunden := false

			while not todo.is_empty():
				var a: String = todo.pop_back()

				if besucht.has(a):
					continue
				besucht[a] = true

				for quelle: Netz.Geraet in netz.geraete.values():
					if quelle == g:
						continue
					if quelle.gibt.get(medium, "") == a and a != name_:
						gefunden = true
						break

				if gefunden:
					break

				var nachbarn: Array = graph.get(a, [])
				for b: String in nachbarn:
					if not besucht.has(b):
						todo.push_back(b)

				for ventil: Netz.Geraet in netz.geraete.values():
					var durch: Array = ventil.leitet.get(medium, [])
					if durch.has(a):
						for b: String in durch:
							if not besucht.has(b):
								todo.push_back(b)

			if not gefunden:
				push_warning(
					"Neubau: Geraet ohne verlegten Weg: %s / %s / %s"
					% [g.name, medium, name_]
				)

	for f: NbKabel in _nb_kabel:
		if f.kabel.pts.size() > Cable.MAX:
			push_warning("Neubau: Kabel zu lang: " + f.id)


## --------------------------------------------------------------------
## Montage einer zweifluegeligen Zange
## --------------------------------------------------------------------

func zange(
	id: String,
	pult_id: String,
	steuerung_id: String,
	halbabstand: float,
	wurzel_y: float,
	wurzel_z: float,
	raum: String = "kabine"
) -> void:
	_nb_zangenplan = {
		"id": id,
		"pult": pult_id,
		"steuerung": steuerung_id,
		"x": halbabstand,
		"y": wurzel_y,
		"z": wurzel_z,
		"raum": raum
	}


func _nb_zange_bauen() -> void:
	var q := _nb_zangenplan

	kran = Ship.new()
	kran.level = self
	kran.title = "Senda Werkzeugzange"
	kran.parked = true

	_nb_zangenarm = Zange.new()
	_nb_zangenarm.ship = kran
	_nb_zangenarm.halbabstand = float(q.x)
	_nb_zangenarm.wurzel_y = float(q.y)
	_nb_zangenarm.wurzel_z = float(q.z)
	_nb_zangenarm.geraet_id = String(q.id)
	_nb_zangenarm.pult_id = String(q.pult)
	_nb_zangenarm.set_meta("raum", "#haut")

	kran.arm = _nb_zangenarm
	add_child(_nb_zangenarm)

	for seite: int in 2:
		var suffix := "bb" if seite == 0 else "sb"
		var kabel_id := "zangenkabel_" + suffix
		var ziel := "kopf_" + suffix
		var weg := _nb_zangenarm.kabelweg(seite)

		netzanschluss("zange_lager_" + suffix, "drehfuss_" + suffix, weg[0])
		netzanschluss(ziel, "zangenspitze_" + suffix, weg[-1])

		kabel(
			kabel_id, "zange_lager_" + suffix, ziel, weg,
			"#haut", 0.029, true, true
		)

		geraet({
			"n": ziel,
			"t": "Werkzeugflügel " + ("Backbord" if seite == 0 else "Steuerbord"),
			"braucht": {"strom": ziel, "daten": ziel}
		})

	# Der Raumrahmen enthaelt den gesamten vorgesehenen Schwenkbereich.
	var arbeitsraum := grenzen(
		Vector3(-6.48, -1.60, -8.97),
		Vector3(6.48, 3.34, float(q.z) + 0.86)
	)
	_nb_schiff = _nb_schiff.merge(arbeitsraum)


func _nb_zange_anmelden() -> void:
	var id := String(_nb_zangenplan.id)
	var pult := String(_nb_zangenplan.pult)
	var g := netz.geraete.get(id) as Netz.Geraet
	var p := netz.geraete.get(pult) as Netz.Geraet

	if g == null or p == null:
		push_error("Neubau: Zange oder Bedienpult fehlt")
		return

	p.pult = "arm"
	p.steuert = [id]
	p.node = bauteil(pult)
	p.koerper = true

	g.node = bauteil(String(_nb_zangenplan.steuerung))
	g.koerper = true

	for i: int in 2:
		var kopf := "kopf_bb" if i == 0 else "kopf_sb"
		var h := netz.geraete.get(kopf) as Netz.Geraet
		if h != null:
			h.node = _nb_zangenarm.spitze(i)
			h.koerper = true


## --------------------------------------------------------------------
## Bisherige Baureihen
## --------------------------------------------------------------------

func stromschiene(
	id: String,
	von: String,
	zu: String,
	a: Vector3,
	b: Vector3,
	querschnitt: Vector3,
	raum: String = "#haut"
) -> void:
	var d: Vector3 = b - a
	var achse: int = d.abs().max_axis_index()

	if d.length() < 0.025:
		push_error("Neubau: zu kurze Stromschiene: " + id)
		return

	for j: int in range(3):
		if j != achse and absf(d[j]) > NB_EPS:
			push_error("Neubau: schiefe Stromschiene: " + id)
			return

	var strang := netz.strang("strom", von, zu, 0.025)
	var anzahl: int = maxi(1, ceili(d.length() / 3.5))

	for i: int in range(anzahl):
		var p: Vector3 = a.lerp(b, float(i) / float(anzahl))
		var q: Vector3 = a.lerp(b, float(i + 1) / float(anzahl))

		var groesse: Vector3 = querschnitt
		groesse[achse] = absf(q[achse] - p[achse])

		var name_: String = "%s_%d" % [id, i]
		var bb: AABB = kasten((p + q) * 0.5, groesse)

		block(
			name_,
			bb,
			Color("d69b2e"),
			raum,
			0.005,
			false,
			"leitung_strom"
		)

		var n: Node3D = bauteil(name_)
		n.set_meta("fest", true)

		strang.wege.push_back([p, q])
		strang.raeume.push_back(raum)
		strang.teile.push_back(n)


## Offener Leitungskanal auf einer Wand oder Decke.
## a und b liegen auf der Montageebene.
## n zeigt von der Montageebene in den Raum.
## Die drei Adern werden getrennt aufgebaut.
func kabelkanal(
	id: String,
	raum: String,
	a: Vector3,
	b: Vector3,
	n: Vector3,
	farben: Array[Color],
	breite: float = 0.145
) -> void:
	var diff: Vector3 = b - a
	if diff.length() < 0.075:
		return

	var d: Vector3 = diff.normalized()
	var querachse: Vector3 = d.cross(n).normalized()

	if absf(d.dot(n)) > NB_EPS:
		push_error("Neubau: Kanal verlaesst Montageebene: " + id)
		return

	var ruecken: float = 0.022
	var radius: float = 0.014
	var mitte: Vector3 = (a + b) * 0.5

	var groesse: Vector3 = (
		d.abs() * diff.length()
		+ querachse.abs() * breite
		+ n.abs() * ruecken
	)

	block(
		id + "_rinne",
		kasten(mitte + n * ruecken * 0.5, groesse),
		Color("354147"),
		raum,
		0.004,
		false
	)

	for i: int in range(farben.size()):
		var offset: float = (
			float(i) - float(farben.size() - 1) * 0.5
		) * 0.041

		var versatz: Vector3 = (
			n * (ruecken + radius)
			+ querachse * offset
		)

		zylinder(
			"%s_ader_%d" % [id, i],
			a + versatz,
			b + versatz,
			radius,
			farben[i],
			raum,
			-1.0,
			8
		)


## Die Stromkreise dieser Baureihe bekommen ihre Leitungen
## vom Entwurf. Keine zweite automatisch gelegte Kabeltrasse.
func _lampenkabel() -> void:
	pass


## --------------------------------------------------------------------
## Geometriepruefung und Tragwerk
## --------------------------------------------------------------------

func freiraum(id: String, b: AABB, auslassen: String = "") -> void:
	var f: Freiraum = Freiraum.new()
	f.id = id
	f.box = b
	f.auslassen = auslassen
	_nb_frei.push_back(f)


## --------------------------------------------------------------------
## Konvexe Rumpffelder zwischen Querschnittsringen
## --------------------------------------------------------------------

const NB_FLAECHEN: Array = [
	[0, 1, 2, 3],
	[4, 5, 6, 7],
	[0, 1, 5, 4],
	[1, 2, 6, 5],
	[2, 3, 7, 6],
	[3, 0, 4, 7]
]

const NB_KANTEN: Array = [
	[0, 1], [1, 2], [2, 3], [3, 0],
	[4, 5], [5, 6], [6, 7], [7, 4],
	[0, 4], [1, 5], [2, 6], [3, 7]
]


static func ring_mischen(a: NbRing, b: NbRing, t: float) -> NbRing:
	var r: NbRing = NbRing.new(
		lerpf(a.z, b.z, t),
		lerpf(a.breite, b.breite, t),
		lerpf(a.hoehe, b.hoehe, t),
		lerpf(a.rake, b.rake, t)
	)
	r.unten = lerpf(a.unten, b.unten, t)
	r.oben = lerpf(a.oben, b.oben, t)
	r.fuss = lerpf(a.fuss, b.fuss, t)
	r.dach = lerpf(a.dach, b.dach, t)
	r.mitte = lerpf(a.mitte, b.mitte, t)
	return r


## Kuerzt jede Laengskante um ihren eigenen metrischen Abstand.
## An einem geneigten Ring sind diese Kanten unterschiedlich lang.
static func _nb_fugenprofil(
	vorn: PackedVector3Array,
	hinten: PackedVector3Array,
	fuge: float
) -> PackedVector3Array:
	var out: PackedVector3Array = hinten.duplicate()

	if fuge <= 0.0:
		return out

	for i: int in range(4):
		var richtung: Vector3 = hinten[i] - vorn[i]
		var laenge: float = richtung.length()

		if laenge <= fuge + NB_EPS:
			push_error("Neubau: Laengskante kuerzer als ihre Fuge")
			continue

		out[i] -= richtung * (fuge / laenge)

	return out


## Zwei Vierecke mit gleicher Umlaufrichtung bilden
## einen geschlossenen, einzeln schneidbaren Koerper.
func ringplatte(
	id: String,
	a: PackedVector3Array,
	b: PackedVector3Array,
	farbe: Color,
	raum: String = "#haut",
	material: Material = null,
	wurzel: bool = false
) -> AABB:
	if a.size() != 4 or b.size() != 4:
		push_error("Neubau: falsche Eckenzahl bei " + id)
		return AABB()

	var ecken: PackedVector3Array = a.duplicate()
	ecken.append_array(b)

	var bb: AABB = AABB(ecken[0], Vector3.ZERO)
	for p: Vector3 in ecken:
		bb = bb.expand(p)

	var c: Vector3 = bb.get_center()
	var aa: PackedVector3Array = PackedVector3Array()
	var ab: PackedVector3Array = PackedVector3Array()

	for i: int in range(4):
		aa.push_back(a[i] - c)
		ab.push_back(b[i] - c)

	var k: MeshKit = MeshKit.new()

	if stil.glatt:
		if farbe == stil.konturfarbe:
			k.mat(farbe, 0.81, 0.27)
		elif raum == "#haut":
			k.mat(farbe, 0.19, 0.34)
		else:
			k.mat(farbe, 0.055, 0.40)
	else:
		k.mat(farbe, 0.32, 0.51)

	Bauplan.hexa(k, aa, ab)

	var m: Material = material if material != null else blechmaterial()
	var n: StaticBody3D = teil(k, c, id, raum, null, m)
	_nb_merke(id, n, bb)

	var e: NbTeil = _nb_teile[int(_nb_index[id])]
	e.ecken = ecken

	# Raumtragende Innenplatten sind die festen Bezugspunkte.
	# Ihre Kollision folgt der tatsaechlichen schraegen Geometrie.
	if wurzel:
		trag.tie(n, null, c)
		n.set_meta("nb_wurzel", true)

	return bb


static func _nb_seitenprofil(
	r: NbRing,
	s: float,
	y0: float,
	y1: float,
	t0: float,
	t1: float
) -> PackedVector3Array:
	return PackedVector3Array([
		r.punkt(s, y0, t0),
		r.punkt(s, y0, t1),
		r.punkt(s, y1, t1),
		r.punkt(s, y1, t0)
	])


func ringseite(
	id: String,
	a: NbRing,
	b: NbRing,
	s: float,
	y0: float,
	y1: float,
	t0: float,
	t1: float,
	farbe: Color,
	raum: String,
	material: Material,
	wurzel: bool = false,
	fuge_hinten: float = 0.0
) -> AABB:
	var p: PackedVector3Array = _nb_seitenprofil(
		a, s, y0, y1, t0, t1
	)
	var q: PackedVector3Array = _nb_seitenprofil(
		b, s, y0, y1, t0, t1
	)

	q = _nb_fugenprofil(p, q, fuge_hinten)

	return ringplatte(
		id, p, q, farbe, raum, material, wurzel
	)


static func _nb_deckprofil(
	r: NbRing,
	oben: bool,
	t0: float,
	t1: float,
	anteil0: float,
	anteil1: float
) -> PackedVector3Array:
	var y: float = r.hoehe if oben else 0.0
	var s: float = 1.0 if oben else -1.0
	var halb: float = r.halb(y) + NB_WAND
	var x0: float = r.mitte + halb * anteil0
	var x1: float = r.mitte + halb * anteil1
	var a: float = y + s * t0
	var b: float = y + s * t1

	return PackedVector3Array([
		Vector3(x0, a, r.ebene(a)),
		Vector3(x1, a, r.ebene(a)),
		Vector3(x1, b, r.ebene(b)),
		Vector3(x0, b, r.ebene(b))
	])


func ringdeck(
	id: String,
	a: NbRing,
	b: NbRing,
	oben: bool,
	t0: float,
	t1: float,
	anteil0: float,
	anteil1: float,
	farbe: Color,
	raum: String,
	material: Material,
	wurzel: bool = false,
	fuge_hinten: float = 0.0
) -> AABB:
	var p: PackedVector3Array = _nb_deckprofil(
		a, oben, t0, t1, anteil0, anteil1
	)
	var q: PackedVector3Array = _nb_deckprofil(
		b, oben, t0, t1, anteil0, anteil1
	)

	q = _nb_fugenprofil(p, q, fuge_hinten)

	return ringplatte(
		id, p, q, farbe, raum, material, wurzel
	)


## Ein vollstaendiges Laengsfeld mit achtseitigem Querschnitt.
## Seitenmaske:
## 0 = geschlossen, 1 = Fenster, 2 = freier Durchgang.
## bb und sb betreffen jeweils nur das senkrechte Mittelfeld.
func rumpfabschnitt(
	id: String,
	a: NbRing,
	b: NbRing,
	s: Baustil,
	raum: String,
	bb: int = 0,
	sb: int = 0,
	muster: int = 0
) -> void:
	var laenge: float = b.z - a.z

	if laenge <= 0.20:
		push_error("Neubau: zu kurzer Rumpfabschnitt: " + id)
		return

	if absf(a.hoehe - b.hoehe) > NB_EPS:
		push_error("Neubau: unterschiedliche Deckhoehen: " + id)
		return

	var metall: Material = Look.variant(0.86, 0.12, 0.18)
	var innenmat: Material = Look.variant(0.88, 0.08, 0.11)
	var hautmat: Material = blechmaterial(s)

	if s.glatt:
		metall = glattmaterial(0.92, 0.01, 0.0)
		innenmat = glattmaterial(s.tex_scale, s.grime, s.wear)

	var t: float = minf(s.spantbreite, laenge * 0.25) / laenge
	var anfang: NbRing = ring_mischen(a, b, t)
	var ende: NbRing = ring_mischen(a, b, 1.0 - t)

	for seite: float in [-1.0, 1.0]:
		var suffix: String = "bb" if seite < 0.0 else "sb"
		var maske: int = bb if seite < 0.0 else sb
		var punkte: Array[float] = [0.0, a.unten, a.oben, a.hoehe]

		for j: int in range(3):
			var y0: float = punkte[j]
			var y1: float = punkte[j + 1]
			var name_: String = "%s_%s_%d" % [id, suffix, j]

			if j == 1 and maske != 0:
				if maske == 1:
					_ringfenster(
						name_, a, b, seite, y0, y1, s
					)
				continue

			var innenraum: String = raum
			if raum == "gang" and rooms.has("suite_" + suffix):
				innenraum = "suite_" + suffix

			ringseite(
				name_ + "_innen",
				a, b, seite, y0, y1,
				0.0, NB_INNEN,
				s.innen[posmod(muster + j, s.innen.size())],
				innenraum,
				innenmat,
				true
			)

			ringseite(
				name_ + "_spant_v",
				a, anfang, seite, y0, y1,
				NB_INNEN, NB_INNEN + NB_KANAL,
				s.spant, "#haut", metall
			)

			ringseite(
				name_ + "_spant_h",
				ende, b, seite, y0, y1,
				NB_INNEN, NB_INNEN + NB_KANAL,
				s.spant, "#haut", metall
			)

			var aussenfarbe: Color = blechfarbe(s, muster, j, 1)
			var haut_y1: float = y1

			if s.kontur:
				if j == 0:
					aussenfarbe = s.unterseite
					haut_y1 -= s.konturhoehe
				elif j == 1:
					aussenfarbe = s.fensterband
				else:
					aussenfarbe = s.schulter

			ringseite(
				name_ + "_haut",
				a, b, seite, y0, haut_y1,
				NB_INNEN + NB_KANAL, NB_WAND,
				aussenfarbe,
				"#haut", hautmat, false, NB_FUGE
			)

			if s.kontur and j == 0:
				# Durchgehende Messinglinie im Querschnitt der Haut.
				# Eigene Platte zwischen denselben beiden Spanten.
				ringseite(
					name_ + "_kontur",
					a, b, seite, haut_y1, y1,
					NB_INNEN + NB_KANAL, NB_WAND,
					s.konturfarbe,
					"#haut", metall, false, NB_FUGE
				)

	for oben: bool in [false, true]:
		var name_: String = id + ("_dach" if oben else "_boden")
		var farbe: Color = s.decke if oben else s.boden

		# Innenflaechen auf geraden Stationen bleiben normale
		# Wall-Objekte mit allen Nebenwirkungen des Raumkastens.
		var gerade: bool = (
			is_zero_approx(a.rake)
			and is_zero_approx(b.rake)
			and is_equal_approx(a.breite, b.breite)
		)

		if gerade:
			var y: float = a.hoehe if oben else -NB_INNEN
			var halb: float = a.halb(a.hoehe if oben else 0.0) + NB_WAND

			var wandbox: AABB = AABB(
				Vector3(a.mitte - halb, y, a.z),
				Vector3(halb * 2.0, NB_INNEN, laenge)
			)

			_nb_innenplatte(
				name_ + "_innen",
				raum,
				wandbox,
				Vector3.UP if oben else Vector3.DOWN,
				s,
				muster
			)
		else:
			ringdeck(
				name_ + "_innen",
				a, b, oben, 0.0, NB_INNEN,
				-1.0, 1.0,
				farbe, raum, innenmat, true
			)

		ringdeck(
			name_ + "_spant_v",
			a, anfang, oben,
			NB_INNEN, NB_INNEN + NB_KANAL,
			-1.0, 1.0,
			s.spant, "#haut", metall
		)

		ringdeck(
			name_ + "_spant_h",
			ende, b, oben,
			NB_INNEN, NB_INNEN + NB_KANAL,
			-1.0, 1.0,
			s.spant, "#haut", metall
		)

		var teile: int = maxi(
			2,
			roundi((a.breite + b.breite) / s.raster.x)
		)

		for i: int in range(teile):
			var lo: float = -1.0 + 2.0 * float(i) / float(teile)
			var hi: float = -1.0 + 2.0 * float(i + 1) / float(teile)

			# Die Fuge wird auf der schmalsten Station bemessen.
			var halb: float = minf(
				a.halb(a.hoehe if oben else 0.0),
				b.halb(b.hoehe if oben else 0.0)
			) + NB_WAND

			if i > 0:
				lo += NB_FUGE * 0.5 / halb
			if i < teile - 1:
				hi -= NB_FUGE * 0.5 / halb

			var deckfarbe: Color = blechfarbe(s, i, muster, 2)

			if s.kontur:
				if not oben:
					deckfarbe = s.unterseite
				elif i == 0 or i == teile - 1:
					deckfarbe = s.schulter
				elif muster % 5 == 2:
					deckfarbe = deckfarbe.darkened(0.055)

			ringdeck(
				"%s_haut_%d" % [name_, i],
				a, b, oben,
				NB_INNEN + NB_KANAL, NB_WAND,
				lo, hi,
				deckfarbe,
				"#haut", hautmat, false, NB_FUGE
			)


func _ringfenster(
	id: String,
	a: NbRing,
	b: NbRing,
	seite: float,
	y0: float,
	y1: float,
	s: Baustil
) -> void:
	var saum: float = 0.115
	var metall: Material = (
		glattmaterial(0.92, 0.0, 0.0)
		if s.glatt
		else Look.variant(0.90, 0.08, 0.12)
	)

	ringseite(
		id + "_sims",
		a, b, seite, y0, y0 + saum,
		0.0, NB_WAND,
		s.kante, "#haut", metall
	)

	ringseite(
		id + "_sturz",
		a, b, seite, y1 - saum, y1,
		0.0, NB_WAND,
		s.kante, "#haut", metall
	)

	ringseite(
		id + "_glas",
		a, b, seite, y0 + saum, y1 - saum,
		0.145, 0.181,
		Color.WHITE, "#haut", glasmaterial()
	)


## --------------------------------------------------------------------
## Engere Kontaktpruefung fuer konvexe Rumpfplatten
## --------------------------------------------------------------------

static func _nb_boxpunkte(b: AABB) -> PackedVector3Array:
	var p: Vector3 = b.position
	var q: Vector3 = b.end
	return PackedVector3Array([
		Vector3(p.x, p.y, p.z),
		Vector3(q.x, p.y, p.z),
		Vector3(q.x, q.y, p.z),
		Vector3(p.x, q.y, p.z),
		Vector3(p.x, p.y, q.z),
		Vector3(q.x, p.y, q.z),
		Vector3(q.x, q.y, q.z),
		Vector3(p.x, q.y, q.z)
	])


static func _nb_achsen(
	p: PackedVector3Array,
	achsen: Array[Vector3]
) -> void:
	for f: Array in NB_FLAECHEN:
		var n: Vector3 = (
			(p[f[1]] - p[f[0]]).cross(p[f[2]] - p[f[0]])
		)
		_nb_achse_dazu(achsen, n)


static func _nb_achse_dazu(achsen: Array[Vector3], n: Vector3) -> void:
	if n.length_squared() < 0.00000001:
		return

	var v: Vector3 = n.normalized()

	for a: Vector3 in achsen:
		if absf(a.dot(v)) > 0.999999:
			return

	achsen.push_back(v)


static func _nb_proj(
	p: PackedVector3Array,
	n: Vector3
) -> Vector2:
	var lo: float = p[0].dot(n)
	var hi: float = lo

	for i: int in range(1, p.size()):
		var d: float = p[i].dot(n)
		lo = minf(lo, d)
		hi = maxf(hi, d)

	return Vector2(lo, hi)


static func _nb_ebenen(p: PackedVector3Array) -> Array[Plane]:
	var mitte: Vector3 = Vector3.ZERO
	for v: Vector3 in p:
		mitte += v / float(p.size())

	var out: Array[Plane] = []

	for f: Array in NB_FLAECHEN:
		var n: Vector3 = (
			(p[f[1]] - p[f[0]]).cross(p[f[2]] - p[f[0]])
		).normalized()

		if n.dot(mitte - p[f[0]]) > 0.0:
			n = -n

		out.push_back(Plane(n, p[f[0]]))

	return out


static func _nb_clip(
	p: PackedVector3Array,
	ebenen: Array[Plane],
	out: PackedVector3Array
) -> void:
	for e: Array in NB_KANTEN:
		var a: Vector3 = p[e[0]]
		var b: Vector3 = p[e[1]]
		var lo: float = 0.0
		var hi: float = 1.0
		var gueltig: bool = true

		for pl: Plane in ebenen:
			var d0: float = pl.distance_to(a)
			var d1: float = pl.distance_to(b)

			if d0 > NB_EPS and d1 > NB_EPS:
				gueltig = false
				break

			if d0 > NB_EPS and d1 <= NB_EPS:
				lo = maxf(lo, d0 / (d0 - d1))

			if d1 > NB_EPS and d0 <= NB_EPS:
				hi = minf(hi, d0 / (d0 - d1))

		if gueltig and lo <= hi + NB_EPS:
			out.push_back(a.lerp(b, clampf(lo, 0.0, 1.0)))
			out.push_back(a.lerp(b, clampf(hi, 0.0, 1.0)))


static func _nb_konvex(a: NbTeil, b: NbTeil) -> NbKontakt:
	var res: NbKontakt = NbKontakt.new()

	var pa: PackedVector3Array = (
		a.ecken if not a.ecken.is_empty() else _nb_boxpunkte(a.box)
	)
	var pb: PackedVector3Array = (
		b.ecken if not b.ecken.is_empty() else _nb_boxpunkte(b.box)
	)

	var achsen: Array[Vector3] = []
	_nb_achsen(pa, achsen)
	_nb_achsen(pb, achsen)

	var ka: Array[Vector3] = []
	var kb: Array[Vector3] = []

	for e: Array in NB_KANTEN:
		_nb_achse_dazu(ka, pa[e[1]] - pa[e[0]])
		_nb_achse_dazu(kb, pb[e[1]] - pb[e[0]])

	for u: Vector3 in ka:
		for v: Vector3 in kb:
			_nb_achse_dazu(achsen, u.cross(v))

	for n: Vector3 in achsen:
		var ia: Vector2 = _nb_proj(pa, n)
		var ib: Vector2 = _nb_proj(pb, n)
		var tief: float = minf(ia.y - ib.x, ib.y - ia.x)

		res.tiefe = minf(res.tiefe, tief)
		if tief < -NB_EPS:
			return res

	var punkte: PackedVector3Array = PackedVector3Array()
	_nb_clip(pa, _nb_ebenen(pb), punkte)
	_nb_clip(pb, _nb_ebenen(pa), punkte)

	if punkte.is_empty():
		return res

	for p: Vector3 in punkte:
		res.ort += p / float(punkte.size())

	var v0: Vector3 = Vector3.ZERO
	for p: Vector3 in punkte:
		var d: Vector3 = p - res.ort
		if d.length_squared() > v0.length_squared():
			v0 = d

	if v0.length() > 0.009:
		var richtung: Vector3 = v0.normalized()
		for p: Vector3 in punkte:
			if richtung.cross(p - res.ort).length() > 0.009:
				res.flaeche = true
				break

	return res


static func _nb_ueberdeckung(a: AABB, b: AABB) -> Vector3:
	return a.end.min(b.end) - a.position.max(b.position)


static func _nb_minimum(v: Vector3) -> float:
	return minf(v.x, minf(v.y, v.z))


static func _nb_kontaktpunkt(a: AABB, b: AABB) -> Vector3:
	var links: Vector3 = a.position.max(b.position)
	var rechts: Vector3 = a.end.min(b.end)
	return (links + rechts) * 0.5


func _nb_ausnahme(a: String, b: String) -> String:
	for q: Array in NB_AUSNAHMEN:
		if (q[0] == a and q[1] == b) or (q[0] == b and q[1] == a):
			return String(q[2])
	return ""


static func _nb_traegt(d: Vector3) -> bool:
	if _nb_minimum(d) < -NB_EPS:
		return false

	if _nb_minimum(d) > 0.015 + NB_EPS:
		return false

	var achsen: int = 0
	for i: int in range(3):
		if d[i] > 0.018:
			achsen += 1

	return achsen >= 2


func _nb_verbinde(i: int, j: int, at: Vector3) -> void:
	var a: NbTeil = _nb_teile[i]
	var b: NbTeil = _nb_teile[j]

	a.nachbarn.push_back(j)
	b.nachbarn.push_back(i)

	if a.art == Art.MODUL or b.art == Art.MODUL:
		return
	if a.art == Art.HALTER or b.art == Art.HALTER:
		return

	if a.art == Art.WAND and b.art == Art.WAND:
		return

	if a.art == Art.WAND:
		trag.tie(b.node, null, at)
	elif b.art == Art.WAND:
		trag.tie(a.node, null, at)
	else:
		trag.tie(a.node, b.node, at)


func pruefen_und_verbinden() -> void:
	var fehler: int = 0
	var verbindungen: int = 0

	for i: int in range(_nb_teile.size()):
		var a: NbTeil = _nb_teile[i]

		for j: int in range(i + 1, _nb_teile.size()):
			var b: NbTeil = _nb_teile[j]

			var welt: Vector3 = _nb_ueberdeckung(a.box, b.box)
			if _nb_minimum(welt) < -0.010 - NB_EPS:
				continue

			var ba: AABB = a.box
			var bb: AABB = b.box

			# Gemessene lokale Kontaktflaechen gelten ausschliesslich
			# fuer das zugehoerige Paar. Alle anderen Paare behalten
			# ihre vollstaendigen Pruefkaesten.
			if String(a.node.get_meta("nb_auflage_id", "")) == b.id:
				var yb: float = float(a.node.get_meta("nb_auflage_y"))
				bb.size.y = yb - bb.position.y

			if String(b.node.get_meta("nb_auflage_id", "")) == a.id:
				var ya: float = float(b.node.get_meta("nb_auflage_y"))
				ba.size.y = ya - ba.position.y

			var schraeg: bool = a.gruppe != "" and a.gruppe == b.gruppe

			if schraeg:
				ba = a.flach
				bb = b.flach

			var d: Vector3 = _nb_ueberdeckung(ba, bb)
			var at: Vector3 = _nb_kontaktpunkt(ba, bb)

			if schraeg:
				at.z += at.y * a.neigung
				d.z /= sqrt(1.0 + a.neigung * a.neigung)

			var tiefe: float = _nb_minimum(d)
			var grund: String = _nb_ausnahme(a.id, b.id)
			var genau: bool = (
				not schraeg
				and (not a.ecken.is_empty() or not b.ecken.is_empty())
			)
			var kontakt: NbKontakt = null

			if genau:
				# Bei getrennten Weltkaesten bleibt die normale
				# Fugenpruefung fuer parallele Flaechen erhalten.
				if tiefe >= -NB_EPS:
					kontakt = _nb_konvex(a, b)
					tiefe = kontakt.tiefe
					at = kontakt.ort

					if tiefe < -NB_EPS:
						continue

			if tiefe > 0.030 + NB_EPS and grund == "":
				push_warning(
					"Neubau: Ueberschneidung %s / %s: %.1f mm, XYZ %s"
					% [a.id, b.id, tiefe * 1000.0, str(d)]
				)
				fehler += 1
				continue

			if tiefe > 0.015 + NB_EPS and grund == "":
				push_warning(
					"Neubau: Befestigung zu tief %s / %s: %.1f mm"
					% [a.id, b.id, tiefe * 1000.0]
				)
				fehler += 1
				continue

			if tiefe < -NB_EPS and tiefe > -0.010 + NB_EPS:
				var flaechen: int = 0
				for ax: int in range(3):
					if d[ax] > 0.020:
						flaechen += 1

				if flaechen == 2 and grund == "":
					push_warning(
						"Neubau: zu enge Fuge %s / %s: %.1f mm"
						% [a.id, b.id, -tiefe * 1000.0]
					)
					fehler += 1
				continue

			var traegt: bool = _nb_traegt(d)

			if kontakt != null:
				traegt = (
					kontakt.flaeche
					and tiefe >= -NB_EPS
					and tiefe <= 0.015 + NB_EPS
				)

			if traegt:
				_nb_verbinde(i, j, at)
				verbindungen += 1

	var gesehen: Dictionary = {}
	var stapel: Array[int] = []

	for i: int in range(_nb_teile.size()):
		if (
			_nb_teile[i].art == Art.WAND
			or _nb_teile[i].node.has_meta("nb_wurzel")
		):
			gesehen[i] = true
			stapel.push_back(i)

	while not stapel.is_empty():
		var i: int = stapel.pop_back()
		var e: NbTeil = _nb_teile[i]

		for j: int in e.nachbarn:
			if gesehen.has(j):
				continue
			gesehen[j] = true
			stapel.push_back(j)

	for i: int in range(_nb_teile.size()):
		if gesehen.has(i):
			continue

		var e: NbTeil = _nb_teile[i]
		push_warning(
			"Neubau: frei schwebend: %s bei %s, Kontakte %d"
			% [e.id, str(e.box.get_center()), e.nachbarn.size()]
		)
		fehler += 1

	for f: Freiraum in _nb_frei:
		for e: NbTeil in _nb_teile:
			if e.id == f.auslassen:
				continue
			var d: Vector3 = _nb_ueberdeckung(f.box, e.box)
			if _nb_minimum(d) > NB_EPS:
				if not e.ecken.is_empty():
					var probe: NbTeil = NbTeil.new()
					probe.box = f.box
					var k: NbKontakt = _nb_konvex(probe, e)
					if k.tiefe <= NB_EPS:
						continue

				push_warning(
					"Neubau: Freiraum %s durch %s blockiert, XYZ %s"
					% [f.id, e.id, str(d)]
				)
				fehler += 1

	print(
		"Neubau %s | %d Teile | %d Kontakte | %d Beanstandungen"
		% [schiff, _nb_teile.size(), verbindungen, fehler]
	)
	print(
		"Neubau | Aussenmass XYZ %s | Start %s"
		% [str(_nb_schiff.size), str(start)]
	)

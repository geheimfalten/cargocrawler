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


class Freiraum:
	var id: String = ""
	var box: AABB = AABB()


var stil: Baustil = Baustil.new()

var _nb_teile: Array[NbTeil] = []
var _nb_index: Dictionary = {}
var _nb_frei: Array[Freiraum] = []
var _nb_modelle: Dictionary = {}
var _nb_netze: Dictionary = {}
var _nb_schiff: AABB = AABB()
var _nb_hat_schiff: bool = false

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

	trag = Tragwerk.new()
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
	entwurf.call("bauen", self)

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

func blechmaterial(s: Baustil = null) -> Material:
	var v: Baustil = stil if s == null else s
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

	var body: StaticBody3D = teil(
		k,
		Vector3.ZERO,
		id,
		raum,
		form,
		Look.variant(0.78, 0.34, 0.42)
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
		var r: Rect2 = fi[i].grow(-NB_FUGE * 0.5)

		if bug_offen and achse != 2:
			if absf(fi[i].position.x - innen.position.z) < NB_EPS:
				r.position.x -= NB_FUGE * 0.5
				r.size.x += NB_FUGE * 0.5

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

		# Nur innere Stoesse der durch den Lochausschnitt
		# entstandenen Rechtecke zuruecksetzen.
		if loch.size.x > 0.0:
			r = r.grow(-NB_FUGE * 0.5)

			if bug_offen and achse != 2:
				if absf(fa[i].position.x - innen.position.z) < NB_EPS:
					r.position.x -= NB_FUGE * 0.5
					r.size.x += NB_FUGE * 0.5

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

	return netzteil(
		id,
		k,
		Vector3((x0 + x1) * 0.5, c.y, c.x),
		rot,
		"#haut",
		m
	)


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

func freiraum(id: String, b: AABB) -> void:
	var f: Freiraum = Freiraum.new()
	f.id = id
	f.box = b
	_nb_frei.push_back(f)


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

			if _nb_traegt(d):
				_nb_verbinde(i, j, at)
				verbindungen += 1

	var gesehen: Dictionary = {}
	var stapel: Array[int] = []

	for i: int in range(_nb_teile.size()):
		if _nb_teile[i].art == Art.WAND:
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
			var d: Vector3 = _nb_ueberdeckung(f.box, e.box)
			if _nb_minimum(d) > NB_EPS:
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

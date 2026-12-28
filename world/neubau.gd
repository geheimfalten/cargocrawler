class_name Neubau
extends Werft

## Gemeinsame Werft fuer neue Schiffe.
## Alle Masse und Anschlussflaechen liegen im Koordinatensystem des Levels.
## Ein Raumkasten beschreibt das lichte Innenmass.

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

class NbTeil:
	var id: String = ""
	var node: Node3D
	var box: AABB = AABB()
	var art: int = 0
	var nachbarn: Array[int] = []

class Freiraum:
	var id: String = ""
	var box: AABB = AABB()

var _nb_teile: Array[NbTeil] = []
var _nb_index: Dictionary = {}
var _nb_frei: Array[Freiraum] = []
var _nb_modelle: Dictionary = {}
var _nb_netze: Dictionary = {}
var _nb_schiff: AABB = AABB()
var _nb_hat_schiff: bool = false

## Nur konkrete Paare eintragen. Das zweite Feld ist der Grund.
## Die Gurte werden aus getrennten Schenkeln gebaut und brauchen
## deshalb keine Ausnahme fuer einen umschlossenen Container.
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
			push_warning(
				"Neubau: Geraet beim Start ohne Betrieb: " + g.name
			)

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
## Masse und Anschlussflaechen
## --------------------------------------------------------------------

static func kasten(mitte: Vector3, groesse: Vector3) -> AABB:
	return AABB(mitte - groesse * 0.5, groesse)


static func grenzen(a: Vector3, b: Vector3) -> AABB:
	return AABB(a, Vector3.ZERO).expand(b)


static func flaeche(b: AABB, n: Vector3) -> Vector3:
	return b.get_center() + n * b.size * 0.5


## delta ist eine Verschiebung innerhalb der Anschlussflaeche.
## Die Komponente in Normalenrichtung wird bewusst entfernt.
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
	e.art = art

	_nb_index[id] = _nb_teile.size()
	_nb_teile.push_back(e)
	n.set_meta("bau_id", id)

	if not _nb_hat_schiff:
		_nb_schiff = b
		_nb_hat_schiff = true
	else:
		_nb_schiff = _nb_schiff.merge(b)


## Lokale Kopie der ersten Fernstufe ohne die weiteren Indexfolgen.
## Das Originalmodell im Ressourcen-Cache bleibt unveraendert.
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
## Selbst gebaute und vorgefertigte Bauteile
## --------------------------------------------------------------------

func block(
	id: String,
	b: AABB,
	farbe: Color,
	raum: String = "#haut",
	fase: float = 0.012,
	lack: bool = true,
	was: String = ""
) -> AABB:
	var k: MeshKit = MeshKit.new()
	k.mat(farbe, 0.38, 0.60)
	k.box(b.size, fase)

	var form: BoxShape3D = BoxShape3D.new()
	form.size = b.size

	var m: Material = Look.lack(0.52, 0.66, 0.90)
	if not lack:
		m = Look.variant(0.65, 0.52, 0.72)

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


## Das lokale Modell muss nicht im Ursprung zentriert sein.
## Die tatsaechliche AABB wird vor der Positionierung gedreht.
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


## Ein Modul bleibt im normalen Halterungs- und Bergungssystem.
## Die Halter werden einzeln fuer die geometrische Pruefung erfasst.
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


## --------------------------------------------------------------------
## Raumkaesten, Spanten und Aussenhaut
## --------------------------------------------------------------------

## Koordinaten eines Wandfelds:
## Seitenwand X: u = z, v = y
## Boden/Dach Y: u = z, v = x
## Stirnwand Z: u = x, v = y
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


## Stossfolge innerhalb jeder einzelnen Tiefenschicht:
## Boden und Dach laufen durch.
## Die Seiten enden vor Boden und Dach.
## Die Stirnwaende enden zwischen den Seiten.
static func _nb_stoss(
	innen: AABB,
	achse: int,
	tiefe: float,
	dicke: float
) -> Rect2:
	var a: AABB = innen.grow(tiefe)
	var r: Rect2 = _nb_rect(a, achse)

	if achse == 1:
		r = r.grow(dicke)
	elif achse == 0:
		r.position.x -= dicke
		r.size.x += dicke * 2.0

	return r.grow(-NB_FUGE)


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


## Die Wand besitzt wie bei Builder eine 20 cm tiefe Kollision,
## ein Wall-Objekt, eine eigene Schnittflaeche und einen Schatten.
## Das Netz wird ueber teil erzeugt.
## Das was-Merkmal wird anschliessend entfernt, damit die Wand
## nicht zugleich als normales festes Einzelteil erkannt wird.
func _nb_innenplatte(
	id: String,
	raum: String,
	b: AABB,
	n_aussen: Vector3,
	farbe: Color
) -> void:
	var n: Vector3 = -n_aussen
	var achse: int = n.abs().max_axis_index()
	var oben: Vector3 = Vector3.BACK if achse == 1 else Vector3.UP
	var rechts: Vector3 = oben.cross(n)

	var breite: float = b.size.dot(rechts.abs())
	var hoehe: float = b.size.dot(oben.abs())
	var p: Vector3 = flaeche(b, n)

	var k: MeshKit = MeshKit.new()
	k.mat(farbe, 0.28, 0.62)
	k.box(b.size, 0.009, b.get_center())

	var form: BoxShape3D = BoxShape3D.new()
	form.size = b.size

	var body: StaticBody3D = teil(
		k,
		Vector3.ZERO,
		id,
		raum,
		form,
		Look.variant(0.5, 0.48, 0.65)
	)

	body.remove_meta("was")

	var cs: CollisionShape3D = body.get_child(0) as CollisionShape3D
	cs.position = b.get_center()

	var mi: MeshInstance3D = body.get_child(1) as MeshInstance3D
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var w: Wall = Wall.new()
	w.cell = raum
	w.raum = raum
	w.hull = false
	w.frame = Transform3D(Basis(rechts, oben, n), p)
	w.body = body
	w.mi = mi
	w.shapes.push_back(cs)
	w.rects.push_back(
		Rect2(-breite * 0.5, -hoehe * 0.5, breite, hoehe)
	)
	w.place()
	walls.push_back(w)

	_nb_merke(id, body, b, Art.WAND)


func _nb_hautplatte(
	id: String,
	b: AABB,
	nummer: int
) -> void:
	var farben: Array[Color] = [
		Color("c55b25"),
		Color("b94f20"),
		Color("d46a29"),
		Color("a84822"),
		Color("ce6026")
	]

	var col: Color = farben[nummer % farben.size()]
	block(id, b, col, "#haut", 0.014, true)


func _nb_spanten(
	prefix: String,
	innen: AABB,
	achse: int,
	vorzeichen: float,
	loch: Rect2
) -> void:
	var r: Rect2 = _nb_stoss(
		innen,
		achse,
		NB_INNEN,
		NB_KANAL
	)

	var ebene: float = innen.position[achse]
	if vorzeichen > 0.0:
		ebene = innen.end[achse]

	var a: float = ebene + vorzeichen * NB_INNEN
	var b: float = a + vorzeichen * NB_KANAL

	var breite: float = 0.140
	var rippen: Array[Rect2] = []

	if loch.size.x > 0.0 and loch.size.y > 0.0:
		# Zwei durchgehende Pfosten an der Aussparung.
		rippen.push_back(Rect2(
			loch.position.x - breite,
			r.position.y,
			breite,
			r.size.y
		))
		rippen.push_back(Rect2(
			loch.end.x,
			r.position.y,
			breite,
			r.size.y
		))

		# Sturz und Schwelle liegen zwischen den Pfosten.
		rippen.push_back(Rect2(
			loch.position.x,
			loch.position.y - breite,
			loch.size.x,
			breite
		))
		rippen.push_back(Rect2(
			loch.position.x,
			loch.end.y,
			loch.size.x,
			breite
		))

		# Endspanten nur dort, wo neben dem Pfosten Platz ist.
		if loch.position.x - r.position.x > breite * 2.0 + NB_FUGE:
			rippen.push_back(Rect2(
				r.position.x,
				r.position.y,
				breite,
				r.size.y
			))

		if r.end.x - loch.end.x > breite * 2.0 + NB_FUGE:
			rippen.push_back(Rect2(
				r.end.x - breite,
				r.position.y,
				breite,
				r.size.y
			))
	else:
		# Die mittlere Rippe liegt unter der Teilungsfuge der Haut.
		for anteil: float in [0.0, 0.5, 1.0]:
			var x: float = lerpf(
				r.position.x,
				r.end.x - breite,
				anteil
			)
			rippen.push_back(Rect2(
				x,
				r.position.y,
				breite,
				r.size.y
			))

	for i: int in range(rippen.size()):
		var rr: Rect2 = rippen[i].intersection(r)
		if rr.size.x < 0.025 or rr.size.y < 0.025:
			continue

		var bb: AABB = _nb_feldbox(achse, rr, a, b)
		block(
			"%s_spant_%d" % [prefix, i],
			bb,
			NB_EISEN,
			"#haut",
			0.006,
			false
		)


func _nb_seite(
	raum: String,
	innen: AABB,
	achse: int,
	vorzeichen: float,
	loch: Rect2,
	innenfarbe: Color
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

	var ri: Rect2 = _nb_stoss(innen, achse, 0.0, NB_INNEN)
	var fi: Array[Rect2] = _nb_schnitt(ri, loch)

	for i: int in range(fi.size()):
		var r: Rect2 = fi[i].grow(-NB_FUGE * 0.5)
		if r.size.x < 0.03 or r.size.y < 0.03:
			continue

		var bb: AABB = _nb_feldbox(
			achse,
			r,
			ebene,
			ebene + vorzeichen * NB_INNEN
		)

		var col: Color = innenfarbe
		if achse == 1 and vorzeichen < 0.0:
			col = Color("4a5353")
		elif achse == 1:
			col = innenfarbe.lightened(0.12)

		_nb_innenplatte(
			"%s_innen_%d" % [prefix, i],
			raum,
			bb,
			n,
			col
		)

	_nb_spanten(prefix, innen, achse, vorzeichen, loch)

	var tiefe: float = NB_INNEN + NB_KANAL
	var ra: Rect2 = _nb_stoss(innen, achse, tiefe, NB_HAUT)
	var fa: Array[Rect2] = _nb_schnitt(ra, loch)

	if loch.size == Vector2.ZERO:
		fa.clear()
		var teilbreite: float = ra.size.x * 0.5

		for j: int in range(2):
			fa.push_back(Rect2(
				ra.position.x + teilbreite * j,
				ra.position.y,
				teilbreite,
				ra.size.y
			))

	for i: int in range(fa.size()):
		var r: Rect2 = fa[i].grow(-NB_FUGE * 0.5)
		if r.size.x < 0.03 or r.size.y < 0.03:
			continue

		var bb: AABB = _nb_feldbox(
			achse,
			r,
			ebene + vorzeichen * tiefe,
			ebene + vorzeichen * NB_WAND
		)

		_nb_hautplatte(
			"%s_haut_%d" % [prefix, i],
			bb,
			_nb_teile.size()
		)


## oeffnungen ist ein Dictionary mit Normalen als Schluessel.
## Die Rechtecke stehen in den UV-Koordinaten der Wand.
func raumkasten(
	raum: String,
	stil: String,
	innen: AABB,
	oeffnungen: Dictionary,
	innenfarbe: Color
) -> AABB:
	_cell(raum, innen.position, innen.end, stil)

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
		stil
	])

	for achse: int in range(3):
		for vorzeichen: float in [-1.0, 1.0]:
			var n: Vector3 = _nb_normale(achse, vorzeichen)
			var loch: Rect2 = oeffnungen.get(n, Rect2())

			_nb_seite(
				raum,
				innen,
				achse,
				vorzeichen,
				loch,
				innenfarbe
			)

	return innen.grow(NB_WAND)


## Sichtzelle durch die gesamte Wandstaerke.
## Die Wandfelder wurden bereits um die Oeffnung herum gebaut.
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

		var test: AABB = bb.grow(-0.025)
		freiraum(id + "_lichte_oeffnung", test)

	return bb


## Einfaches Glas ohne aufgeklebte zweite Scheibe.
## Die vier Kanten liegen an den Spanten der Aussparung an.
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

	var glas: StandardMaterial3D = StandardMaterial3D.new()
	glas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glas.albedo_color = Color(0.16, 0.36, 0.40, 0.28)
	glas.metallic = 0.08
	glas.roughness = 0.16
	glas.cull_mode = BaseMaterial3D.CULL_BACK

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
		glas
	)

	_nb_merke(id, body, bb)
	return bb


## --------------------------------------------------------------------
## Licht und Stromversorgung
## --------------------------------------------------------------------

func deckenlicht(
	id: String,
	raum: String,
	innen: AABB,
	delta: Vector3 = Vector3.ZERO
) -> AABB:
	var m: ShaderMaterial = Look.variant(0.9).duplicate() as ShaderMaterial

	# Die Decke liegt an der oberen Begrenzung des Innenraums.
	var decke: AABB = AABB(
		Vector3(innen.position.x, innen.end.y, innen.position.z),
		Vector3(innen.size.x, NB_INNEN, innen.size.z)
	)

	var b: AABB = modell(
		id,
		"f_deckenlampe",
		decke,
		Vector3.DOWN,
		Basis.IDENTITY,
		delta,
		raum,
		0.0,
		m
	)

	_lampe(raum, bauteil(id), m)
	return b


func geraet(q: Dictionary) -> void:
	var liste: Array = plan.d.geraete
	liste.push_back(q)


## Eine gerade, einzeln schneidbare Stromschiene.
## Die Teilung folgt der maximalen Stuecklaenge.
## Die Schiene liegt flach auf dem jeweils angegebenen Traeger.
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

	var radius: float = 0.025
	var strang := netz.strang("strom", von, zu, radius)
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


## Bei diesem Schiff werden die Leuchten selbst als Geraete
## angemeldet. Die Zuleitung ist Teil des Stromnetzes.
## Das allgemeine Lampenkabel darf keine zweite Leitung erzeugen.
func _lampenkabel() -> void:
	pass


## --------------------------------------------------------------------
## Geometrische Kontrolle und Tragwerk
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


## Ecken und Linien allein tragen keine Konstruktion.
## Eine Verbindung braucht zwei ausgedehnte Kontaktachsen.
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


func _nb_verbinde(i: int, j: int) -> void:
	var a: NbTeil = _nb_teile[i]
	var b: NbTeil = _nb_teile[j]

	a.nachbarn.push_back(j)
	b.nachbarn.push_back(i)

	# Lose Module bleiben ausschliesslich an ihren echten Haltern.
	if a.art == Art.MODUL or b.art == Art.MODUL:
		return
	if a.art == Art.HALTER or b.art == Art.HALTER:
		return

	var at: Vector3 = _nb_kontaktpunkt(a.box, b.box)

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
			var d: Vector3 = _nb_ueberdeckung(a.box, b.box)
			var tiefe: float = _nb_minimum(d)

			if tiefe < -0.010 - NB_EPS:
				continue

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

			# Ein enger paralleler Spalt zaehlt nur dann,
			# wenn sich die anderen beiden Achsen ueberdecken.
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
				_nb_verbinde(i, j)
				verbindungen += 1

	# Nur die Innenwaende bilden feste Wurzeln.
	# Dadurch erkennt die Suche auch ganze schwebende Baugruppen.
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

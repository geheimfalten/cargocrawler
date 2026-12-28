extends RefCounted

## Gemeinsame Montagehilfen der beiden Haendler.
## Keine Aenderungen am Verhalten der Werft.

const T: float = Neubau.NB_WAND
const H: float = 3.50
const U: float = 0.18
const O: float = 3.16
const FUSS: float = 0.38
const DACH: float = 0.68
const GANG: float = 0.85

const EISEN: Color = Color("37434a")
const STAHL: Color = Color("748189")
const DUNKEL: Color = Color("263338")
const MESSING: Color = Color("c29b55")
const CREME: Color = Color("e4d8bc")
const HOLZ: Color = Color("93603d")
const OCKER: Color = Color("d7a33b")
const ROT: Color = Color("ab4b39")

const ADERN: Array[Color] = [
	Color("d99b37"),
	Color("577b8c"),
	Color("a74432")
]

var w: Neubau
var stil: Neubau.Baustil
var ringe: Dictionary = {}
var licht: Dictionary = {}
var innenmat: Material
var blech: Material


func _beginn(werft: Neubau, titel: String, sauber: bool) -> void:
	w = werft
	w.plan.d.titel = titel

	stil = Neubau.Baustil.new()
	stil.rost_jedes = 0
	stil.glatt = sauber
	stil.lack = not sauber

	if sauber:
		stil.grime = 0.025
		stil.wear = 0.025
		stil.tex_scale = 0.94
		innenmat = w.glattmaterial(0.94, 0.025, 0.025)
	else:
		stil.grime = 0.43
		stil.wear = 0.58
		stil.tex_scale = 0.77
		innenmat = Look.variant(0.83, 0.22, 0.26)

	w.stil = stil
	blech = w.blechmaterial(stil)


func _ring(z: float, halb: float) -> Neubau.NbRing:
	var r: Neubau.NbRing = Neubau.NbRing.new(z, halb, H)
	r.unten = U
	r.oben = O
	r.fuss = FUSS
	r.dach = DACH
	return r


func _raum(
	id: String,
	titel: String,
	stationen: Array,
	bb: Array,
	sb: Array,
	art: String = "kabine"
) -> AABB:
	var rr: Array[Neubau.NbRing] = []
	var halb: float = 0.0

	for q: Array in stationen:
		var r: Neubau.NbRing = _ring(float(q[0]), float(q[1]))
		rr.push_back(r)
		halb = maxf(halb, r.breite)

	ringe[id] = rr

	var b: AABB = Neubau.grenzen(
		Vector3(-halb, 0, rr[0].z),
		Vector3(halb, H, rr[-1].z)
	)

	w._cell(id, b.position, b.end, art)
	w.plan.d.raeume.push_back([
		id, titel,
		b.position.x, b.position.y, -b.end.z,
		b.end.x, b.end.y, -b.position.z,
		art
	])

	for i: int in range(rr.size() - 1):
		var a: Neubau.NbRing = rr[i]
		var c: Neubau.NbRing = rr[i + 1]
		var links: int = int(bb[i]) if i < bb.size() else 0
		var rechts: int = int(sb[i]) if i < sb.size() else 0

		w.rumpfabschnitt(
			"schale_%s_%02d" % [id, i],
			a, c, stil, id, links, rechts, i
		)

		for s: int in [-1, 1]:
			var maske: int = links if s < 0 else rechts
			if maske != 1:
				continue

			var x: float = maxf(a.breite, c.breite)
			var fenster: AABB = Neubau.grenzen(
				Vector3(s * x, U + 0.115, a.z),
				Vector3(s * (x + T), O - 0.115, c.z)
			)

			w._cell(
				"sicht_%s_%d_%d" % [id, i, s],
				fenster.position,
				fenster.end,
				"tuer",
				Vector3.RIGHT * s
			)

	return b


func _vorn(id: String) -> Neubau.NbRing:
	var rr: Array = ringe[id]
	return rr[0] as Neubau.NbRing


func _hinten(id: String) -> Neubau.NbRing:
	var rr: Array = ringe[id]
	return rr[-1] as Neubau.NbRing


func _block(
	id: String,
	a: Vector3,
	b: Vector3,
	c: Color,
	raum: String = "#haut",
	fase: float = 0.012
) -> AABB:
	return w.block(
		id, Neubau.grenzen(a, b), c, raum,
		fase, false, "",
		blech if raum == "#haut" else innenmat
	)


func _kasten(
	id: String,
	p: Vector3,
	mass: Vector3,
	c: Color,
	raum: String = "#haut",
	fase: float = 0.012
) -> AABB:
	var b: AABB = Neubau.kasten(p, mass)
	return _block(id, b.position, b.end, c, raum, fase)


## Eine Stirnplatte kann einen geneigten unteren und oberen Rand haben.
func _feld(
	id: String,
	x00: float,
	x01: float,
	x10: float,
	x11: float,
	y0: float,
	y1: float,
	z0: float,
	z1: float,
	c: Color,
	raum: String,
	mat: Material
) -> void:
	var a: PackedVector3Array = PackedVector3Array([
		Vector3(x00, y0, z0),
		Vector3(x01, y0, z0),
		Vector3(x11, y1, z0),
		Vector3(x10, y1, z0)
	])

	var b: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in a:
		b.push_back(p + Vector3.BACK * (z1 - z0))

	# Bei lackierten Arbeitsschiffen bekommt der Stirnabschluss
	# eine eigene innere Blechlage ohne Aussenlack.
	if (
		stil.lack
		and mat == blech
		and is_equal_approx(z1 - z0, T)
		and (id.begins_with("bug_") or id.begins_with("heck_"))
	):
		var bugseite: bool = id.begins_with("bug_")
		var schnitt: float = z1 - 0.14 if bugseite else z0 + 0.14
		var m: PackedVector3Array = a.duplicate()

		for i: int in range(m.size()):
			var p: Vector3 = m[i]
			p.z = schnitt
			m[i] = p

		var innenfarbe: Color = stil.innen[0]
		var innenblech: Material = w.glattmaterial(0.88, 0.045, 0.0)

		if bugseite:
			w.ringplatte(id, a, m, c, "#haut", mat)
			w.ringplatte(
				id + "_innen", m, b,
				innenfarbe, raum, innenblech
			)
		else:
			w.ringplatte(
				id + "_innen", a, m,
				innenfarbe, raum, innenblech
			)
			w.ringplatte(id, m, b, c, "#haut", mat)
	else:
		w.ringplatte(id, a, b, c, raum, mat)


## art 0 = geschlossen, 1 = Durchgang, 2 = Frontverglasung,
## 3 = Durchgang mit zwei seitlichen Kontorfenstern.
func _abschluss(
	id: String,
	r: Neubau.NbRing,
	z0: float,
	z1: float,
	raum: String,
	art: int,
	aussen: bool
) -> void:
	var biss: float = Neubau.NB_BISS # Raumschotten stecken so tief in Wand, Boden und Decke, sonst haengen sie nirgends
	var rand: float = T if aussen else biss
	var y: Array[float] = [0.0 if aussen else -biss, U, 0.92, 2.50, O, H if aussen else H + biss]

	if aussen:
		y.push_front(-T)
		y.push_back(H + T)

	var durch: bool = art == 1 or art == 3
	var glas: bool = art == 2 or art == 3

	for i: int in range(y.size() - 1):
		var y0: float = y[i]
		var y1: float = y[i + 1]
		var x0: float = r.halb(y0) + rand
		var x1: float = r.halb(y1) + rand

		var offen: bool = durch and y0 >= -biss and y1 <= 2.50
		var fenster: bool = glas and is_equal_approx(y0, 0.92)

		var farbe: Color = stil.innen[i % stil.innen.size()]
		if aussen:
			farbe = w.blechfarbe(stil, i, 1, 2)

		var mat: Material = blech if aussen else innenmat

		if not offen and not fenster:
			_feld(
				"%s_%d" % [id, i],
				-x0, x0, -x1, x1,
				y0, y1, z0, z1, farbe, raum, mat
			)
			continue

		var mitte: float = GANG if offen else 0.09

		if fenster and not offen:
			_block(
				id + "_mittelsteg",
				Vector3(-mitte, y0, z0),
				Vector3(mitte, y1, z1),
				stil.kante, raum
			)

		for s: int in [-1, 1]:
			var tag: String = "%s_%d_%d" % [id, i, s]

			if not fenster:
				_feld(
					tag,
					s * mitte, s * x0,
					s * mitte, s * x1,
					y0, y1, z0, z1,
					farbe, raum, mat
				)
				continue

			var a: float = mitte + (0.15 if offen else 0.0)
			var b: float = x0 - 0.32

			if offen:
				_block(
					tag + "_pfosten",
					Vector3(s * mitte, y0, z0),
					Vector3(s * a, y1, z1),
					stil.kante, raum
				)

			_block(
				tag + "_ecke",
				Vector3(s * b, y0, z0),
				Vector3(s * x0, y1, z1),
				stil.kante, raum
			)

			var z: float = (z0 + z1) * 0.5
			var scheibe: AABB = Neubau.grenzen(
				Vector3(s * a, y0, z - 0.022),
				Vector3(s * b, y1, z + 0.022)
			)

			w.block(
				tag + "_glas", scheibe,
				Color.WHITE, raum, 0.002, false,
				"scheibe", w.glasmaterial()
			)

			var sicht: AABB = Neubau.grenzen(
				Vector3(s * a, y0, z0),
				Vector3(s * b, y1, z1)
			)

			w._cell(
				tag + "_sicht", sicht.position, sicht.end,
				"tuer", Vector3.FORWARD
			)

	if durch:
		var gang: AABB = Neubau.grenzen(
			Vector3(-GANG, 0, z0),
			Vector3(GANG, 2.50, z1)
		)

		_oeffnung(
			id + "_durchgang",
			gang,
			Vector3.FORWARD if aussen else Vector3.ZERO
		)


func _oeffnung(
	id: String,
	b: AABB,
	n: Vector3 = Vector3.ZERO,
	begehbar: bool = true
) -> void:
	w._cell(id, b.position, b.end, "tuer", n)

	var daten: Array = [
		b.position.x, b.position.y, -b.end.z,
		b.end.x, b.end.y, -b.position.z
	]

	if n == Vector3.ZERO:
		w.plan.d.tueren.push_back(daten)
	else:
		var richtung: String = "steuerbord"
		if n == Vector3.LEFT:
			richtung = "backbord"
		elif n == Vector3.FORWARD:
			richtung = "bug"
		elif n == Vector3.BACK:
			richtung = "heck"

		w.plan.d.oeffnungen.push_back([id] + daten + [richtung])

	if begehbar:
		w.freiraum(id + "_licht", b.grow(-0.035))


func _schott(von: String, nach: String) -> void:
	var a: Neubau.NbRing = _hinten(von)
	var b: Neubau.NbRing = _vorn(nach)

	_abschluss(
		"schott_" + von,
		a, a.z, b.z, von, 1, false
	)


## Ein Modell wird anhand seiner gedrehten realen Abmessungen
## an eine Montageebene gesetzt. Der Ursprung darf beliebig liegen.
## limit ist der fuer dieses Modell reservierte Bauraum.
func _ware(
	id: String,
	modell: String,
	p: Vector3,
	n: Vector3,
	blick: Vector3,
	limit: Vector3,
	raum: String,
	material: Material = null
) -> AABB:
	var rot: Basis = Neubau.quer(blick)
	var lokal: AABB = w.gedrehtes_mass(modell, rot)

	var faktor: float = 1.0
	for i: int in 3:
		if limit[i] > 0.0 and lokal.size[i] > limit[i]:
			faktor = minf(faktor, limit[i] / lokal.size[i])

	var scl: Vector3 = Vector3.ONE * faktor
	lokal = w.gedrehtes_mass(modell, rot, scl)

	var ziel: Vector3 = p + n * lokal.size * 0.5
	var xf: Transform3D = Transform3D(
		rot, ziel - lokal.get_center()
	)

	return w.modell_an(id, modell, xf, raum, material, scl)


func _boden(
	id: String,
	modell: String,
	x: float,
	z: float,
	blick: Vector3,
	limit: Vector3,
	raum: String,
	y: float = 0.0
) -> AABB:
	return _ware(
		id, modell, Vector3(x, y, z),
		Vector3.UP, blick, limit, raum
	)


func _auf(
	id: String,
	modell: String,
	b: AABB,
	delta: Vector3,
	limit: Vector3,
	raum: String,
	blick: Vector3 = Vector3.FORWARD
) -> AABB:
	return _ware(
		id, modell,
		Neubau.flaeche(b, Vector3.UP) + delta,
		Vector3.UP, blick, limit, raum
	)


func _strom(id: String, titel: String) -> void:
	w.geraet({
		"n": id,
		"t": titel,
		"steht": id,
		"braucht": {"strom": "bord"}
	})


func _lampe(
	id: String,
	raum: String,
	x: float,
	z: float,
	lang: float = 0.0
) -> void:
	if lang > 0.0:
		w.lichtband(id, raum, H, x, z, lang, stil)
	else:
		var b: AABB = w.rooms[raum]
		w.deckenlicht(
			id, raum, b,
			Vector3(x - b.get_center().x, 0, z - b.get_center().z),
			stil
		)

	if not licht.has(raum):
		licht[raum] = id


func _lichtstrom() -> void:
	for gruppe: String in licht:
		w.geraet({
			"n": "beleuchtung_" + gruppe,
			"t": "Beleuchtung " + gruppe.capitalize(),
			"steht": licht[gruppe],
			"braucht": {"strom": "bord"},
			"licht": [gruppe]
		})


func _hauptstrom(raum: String, titel: String) -> void:
	var r: Neubau.NbRing = _hinten(raum)
	var am: AABB = w.mass("f_akkubank")
	var hm: AABB = w.mass("halterung")
	var vm: AABB = w.mass("f_verteiler")

	var frei: float = hm.size.z - 2.0 * Neubau.NB_BISS

	var p: Vector3 = Vector3(
		-1.38,
		1.47,
		r.z - frei - am.end.z
	)

	var ecken: Array = []
	for s: float in [-1.0, 1.0]:
		ecken.push_back(Vector3(
			0.0,
			s * (am.size.y * 0.5 - 0.22),
			am.end.z + hm.size.z * 0.5 - Neubau.NB_BISS
		))

	var akku: AABB = w.modul_an(
		"akku", "f_akkubank",
		titel + " Bordakkumulator",
		620.0, 620,
		Transform3D(Basis.IDENTITY, p),
		ecken, raum,
		"Hauptspeicher der Handels- und Antriebsanlage."
	)

	var rueck: AABB = Neubau.grenzen(
		Vector3(-r.breite, 0, r.z),
		Vector3(r.breite, H, r.z + T)
	)

	var verteiler: AABB = w.modell(
		"verteiler", "f_verteiler",
		rueck, Vector3.FORWARD, Basis.IDENTITY,
		Vector3(
			akku.end.x + 0.26 + vm.size.x * 0.5,
			akku.get_center().y - H * 0.5, 0
		),
		raum, 0.0, innenmat
	)

	var y: float = verteiler.get_center().y
	var z: float = verteiler.get_center().z

	w.stromschiene(
		"hauptsicherung",
		"akku_plus", "verteiler_ein",
		Vector3(akku.end.x, y, z),
		Vector3(verteiler.position.x, y, z),
		Vector3(0, 0.065, 0.065), raum
	)

	w.kabelkanal(
		"hauptkanal", raum,
		Vector3(verteiler.get_center().x, verteiler.end.y, r.z),
		Vector3(verteiler.get_center().x, H, r.z),
		Vector3.FORWARD, ADERN
	)

	w.geraet({
		"n": "akku",
		"t": "Bordakkumulator",
		"ist": "akku",
		"gibt": {"strom": "akku_plus"}
	})

	w.geraet({
		"n": "verteiler",
		"t": "Hauptverteiler",
		"steht": "verteiler",
		"braucht": {"strom": "verteiler_ein"},
		"gibt": {"strom": "bord"}
	})


## Schneidbares Triebwerk mit geschlossenem Drehprofil.
## Es sitzt mit der Stirnflaeche auf dem Schubtraeger.
func _motor(
	id: String,
	x: float,
	y: float,
	z: float,
	radius: float,
	laenge: float,
	farbe: Color
) -> void:
	var k: MeshKit = MeshKit.new()
	var a: float = -laenge * 0.5
	var b: float = laenge * 0.5
	var r: float = radius

	k.push_dir(Vector3.ZERO, Vector3.BACK)

	k.mat(farbe, 0.55, 0.48)
	k.lathe(PackedVector2Array([
		Vector2(r * 0.66, a),
		Vector2(r * 0.87, a),
		Vector2(r * 0.95, a + laenge * 0.10),
		Vector2(r, a + laenge * 0.24),
		Vector2(r, a + laenge * 0.60),
		Vector2(r * 0.88, a + laenge * 0.77),
		Vector2(r * 0.94, b - 0.10),
		Vector2(r * 0.94, b),
		Vector2(r * 0.77, b),
		Vector2(r * 0.69, b - laenge * 0.28),
		Vector2(r * 0.66, a)
	]), 24, 34.0)

	k.mat(DUNKEL, 0.75, 0.42)
	k.cyl(r * 0.66, laenge * 0.58, 24, 0.015,
		r * 0.66)

	k.pop()

	var ort: Vector3 = Vector3(x, y, z + laenge * 0.5)

	w.netzteil(
		id, k, ort, Basis.IDENTITY, "#haut",
		Look.variant(0.82, 0.30, 0.34)
	)

	w.dinge["technik|" + id] = w.bauteil(id)
	_strom(id, "Schubtriebwerk")


## Fangnetze sind abnehmbare Module. Zwei echte obere Netzpunkte
## liefern die Positionen der Halter. Die Konsole liegt darueber.
func _fangnetz(
	id: String,
	modell: String,
	s: float,
	rand: float,
	z: float,
	oben: float,
	farbe: Color
) -> void:
	var tm: AABB = w.mass(modell)
	var hm: AABB = w.mass("halterung")
	var mesh: Mesh = load("res://assets/meshes/%s.res" % modell) as Mesh

	var rot: Basis = Neubau.quer(Vector3.RIGHT * s)
	var lokal: AABB = w.gedrehtes_mass(modell, rot)
	var frei: float = hm.size.y - 2.0 * Neubau.NB_BISS

	var ort: Vector3 = Vector3(
		s * (rand + 0.22 + lokal.size.x * 0.5) - lokal.get_center().x,
		oben - frei - lokal.end.y,
		z - lokal.get_center().z
	)

	var links: Vector3 = Vector3.ZERO
	var rechts: Vector3 = Vector3.ZERO
	var gefunden: bool = false

	for p: Vector3 in mesh.get_faces():
		if p.y < tm.end.y - 0.002:
			continue

		if not gefunden or p.x < links.x:
			links = p
		if not gefunden or p.x > rechts.x:
			rechts = p

		gefunden = true

	var ecken: Array = []
	var punkte: Array[Vector3] = [links]

	if links.distance_to(rechts) > hm.size.length() + 0.05:
		punkte.push_back(rechts)

	for p: Vector3 in punkte:
		ecken.push_back(Vector3(
			p.x,
			tm.end.y - hm.position.y - Neubau.NB_BISS,
			p.z
		))

	var ausladung: float = lokal.size.x + 0.44
	var breite: float = lokal.size.z + 0.46

	_block(
		id + "_konsole",
		Vector3(s * rand, oben, z - breite * 0.5),
		Vector3(s * (rand + ausladung), oben + 0.14, z + breite * 0.5),
		farbe, "#haut", 0.022
	)

	w.modul_an(
		id, modell,
		"Fangnetz mit Handelsware",
		210.0 if modell == "ut_fangnetz_voll" else 85.0,
		180 if modell == "ut_fangnetz_voll" else 75,
		Transform3D(rot, ort), ecken, "#haut",
		"An den oberen Beschlaegen aufgehaengtes Sammelnetz."
	)


func _koje(
	raum: String,
	x: float,
	z: float,
	blick: Vector3
) -> void:
	_boden(
		"koje", "lx_st_bett", x, z, blick,
		Vector3(2.28, 1.05, 2.20), raum
	)


func _werkstatt(raum: String, z: float, x: float) -> void:
	_boden(
		"lebenserhaltung", "lx_st_lebenserhaltung_schrank",
		-x, z, Vector3.RIGHT,
		Vector3(1.05, 2.65, 1.60), raum
	)

	_boden(
		"ersatzteile", "ut_ersatzteilrack",
		x, z, Vector3.LEFT,
		Vector3(1.05, 2.70, 1.70), raum
	)

	_strom("lebenserhaltung", "Lebenserhaltung")


static func grundnamen() -> Dictionary:
	return {
		"schale_": "Rumpfplatte",
		"schott_": "Raumschott",
		"bug_": "Bugverkleidung",
		"heck_": "Heckverkleidung",
		"scheibe": "Sicherheitsglas",
		"triebwerk_": "Schubtriebwerk",
		"schubholm": "Schubträger",
		"motorlager_": "Triebwerkslager",
		"f_akkubank": "Bordakkumulator",
		"f_verteiler": "Hauptverteiler",
		"f_deckenlampe": "Deckenleuchte",
		"f_rechner": "Bordrechner",
		"leitung_strom": "Hauptsicherung",
		"hauptkanal_": "Leitungskanal",
		"halterung": "Montagehalterung",
		"licht_": "Lichtleiste",
		"c_strahler": "Arbeitsscheinwerfer",
		"lx_st_bett": "Schlafkoje",
		"lx_st_lebenserhaltung_schrank": "Lebenserhaltung",
		"lx_pilotensitz_luxus": "Steuersessel",
		"lx_schrank_einbau": "Kleiderschrank",
		"lx_pflanzkasten": "Pflanzkasten",
		"s_steuerpult": "Steuerpult",
		"ut_ersatzteilrack": "Ersatzteilregal",
		"ut_fangnetz_voll": "Gefülltes Fangnetz",
		"ut_fangnetz_klein": "Kleines Fangnetz",
		"fangnetz_": "Fangnetzträger",
		"k_plakat": "Kabinenplakat",
		"h_radio": "Radio",
		"h_buch_technik": "Technikbuch",
		"h_fernglas": "Fernglas",
		"ablage_": "Wandablage",
		"schrank_": "Schrank",
		"sitz_": "Sitzmöbel",
		"tisch_": "Arbeitstisch"
	}

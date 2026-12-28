extends Level
## Ein Ort im Sonnensystem: etwas Stehendes in der Mitte, Schiffe, Wracks, Felsen und Trittsteine auf drei Ringen, dazu
## Splitter, die mit der Stroemung ziehen. Bewegung macht das Uhrwerk. Reisen: Das eigene Schiff bleibt, der Ort wechselt.

const Rumpf_ := preload("res://orbit/rumpf.gd")
const Uhrwerk := preload("res://orbit/uhrwerk.gd")
const Wracks := preload("res://orbit/wracks.gd")
const System := preload("res://orbit/system.gd")
const Boden := preload("res://orbit/boden.gd")
const Monde := preload("res://orbit/monde.gd")
const Anlagen := preload("res://orbit/anlagen.gd")
const Anselm := preload("res://orbit/anselm.gd")
const Huelle := preload("res://orbit/huelle.gd")
const Bergung := preload("res://orbit/bergung.gd")
const Sprung := preload("res://orbit/sprung.gd")
const Beutel := preload("res://rucksack.gd")
const PLATTE := Vector3(3.4, 0.24, 3.4)
const ABFLUG := 5.5             ## s
const FLUG := 9.0
const ANFLUG := 7.0
const WEIT := 260.0             ## m: so weit weg erscheint und verschwindet alles

static var zu := false          ## Testlauf: Luke des Kahns verschlossen
static var still := false       ## Testlauf: nichts bewegt sich
static var samen := 1
static var ort := 0
static var im := ""             ## bei diesem Schiff ist man: Es steht echt im Feld, alles andere zieht daran vorbei. "" im freien Raum
static var flug := false        ## Das eigene Schiff ist flugbereit: Dann ist es an jedem Ort dabei
static var extra := ""           ## F5: dieses Stueck steht hier, obwohl es hier keinen festen Platz hat
static var fort := {}           ## Quelle -> true: diese Beute ist schon weg. Gilt bis zum Beenden des Spiels
static var mit := ""             ## Art des Schiffs, mit dem man hergeflogen ist. Es bleibt da, bis man mit einem anderen weiterfliegt
static var mein := ""            ## Name des Schiffs, in dem man zuletzt war: dort liegt die Ladung, solange das eigene nicht fliegt
static var fracht: Array = []   ## [Daten, Lage]: Ladung im eigenen Schiff, waehrend man beim Haendler oder im Wrack ist
var koerper: Array = []
var anselm: Node3D              ## das echte Schiff, siehe im. null im freien Raum
var kern: Level                 ## sein Inneres mit allen Raeumen, Kabeln und Teilen, gebaut wie in main.tscn
var _frei := []                 ## [Sicht, Schneider] fuer die Zeit ohne echtes Schiff
var nach_wrack := Callable()    ## orbit.gd raeumt mitgenommene Beute weg, bevor die Schiffe da sind
var eigen: Node3D               ## das selbst gebaute Schiff, null solange es nicht fliegt
var uhr: RefCounted
var himmel: Node3D
var anlage: RefCounted          ## stillgelegte Anlage auf dem Mond in der Mitte
var eisregen: Node3D            ## Schauer aus Splittern, nur wo system.gd es sagt (eisregen.gd)
var bergung := Bergung.new()     ## Teile der grossen Wracks, die ein Schlepper kauft
var sprung: Node = null        ## Sprungantrieb des eigenen Schiffs, siehe sprung.gd
var _quellen := {}              ## Quelle -> Loot, alles was dieser Ort hergibt
var reise := {}                 ## {t, ziel, dir, offen: [Bauliste], tempo}
var _splitter: Array = []
var _ruhe := {}                 ## Loot -> Ticks, die es schon still liegt
var _plaene := {}

static var weiter_mit := {}      ## Stand des Uhrwerks, wenn man im selben Feld von Schiff zu Schiff fliegt

signal angekommen(ort: int)
signal verlassen                ## Es geht fort von hier: orbit.gd baut erst das echte Schiff ab, dann zieht das Feld weiter


## Bahnen fuer einen Ort anlegen. -> [[Art, Schiff im Uhrwerk]]
static func bahnen(u: RefCounted, nr: int) -> Array:
	var o: Dictionary = System.ORTE[nr]
	var out := []
	for q: Array in [[o.mitte, 3 if o.mitte == "anselm" else -1, 0.0]] + System.schiffe(nr, flug):
		out.push_back([q[0], bahn(u, q[0], q[1], q[2])])
	if flug: # zuletzt, damit die Beute der anderen ihre Nummern behaelt
		out.push_back(["eigen", bahn(u, "eigen", 4, -0.42) if nr == 0 else bahn(u, "eigen", 0, luecke_im_ring(o, 0))])
	if mit != "":
		out.push_back([mit, bahn(u, mit, 4, -0.28) if nr == 0 else bahn(u, mit, 1, luecke_im_ring(o, 1))])
	if im != "" and im != "wrack" and not out.any(func(q: Array) -> bool: return q[0] == "bord:" + im): # eins ohne festen Platz, oder das eigene von innen
		out = out.filter(func(q: Array) -> bool: return q[0] != "eigen" or im != "eigner")
		out.push_back(["bord:" + im, bahn(u, "bord:" + im, 4, luecke_im_ring({"schiffe": System.schiffe(nr, flug)}, 4))])
	if extra != "":
		out.push_back([extra, bahn(u, extra, 4, luecke_im_ring({"schiffe": System.schiffe(nr, flug)}, 4))])
	for q: Array in out:
		_hoehe(nr, q[0], q[1])
	return out


static func _hoehe(nr: int, art: String, s: RefCounted) -> void:
	if nr != 0:
		return
	if s.ring == 4: # ueber dem Unterschlupf hinweg
		s.ebene = 13.0
		s.hoch0 += 13.0
		s.hoch = s.hoch0
	elif art == "bord:eigner": # bleibt neben der Anselm
		s.takt = Uhrwerk.RINGE[2].takt / Uhrwerk.AUSSEN[0].takt


## Mitte der groessten Luecke auf einem Ring
static func luecke_im_ring(o: Dictionary, ring: int) -> float:
	var w: Array = (o.schiffe as Array).filter(func(q: Array) -> bool: return q[1] == ring and q[0] != "bord:eigner").map(func(q: Array) -> float: return fposmod(q[2], TAU))
	w.sort()
	var best := 0.0
	var weit := 0.0
	for k in w.size():
		var d: float = (w[k + 1] if k + 1 < w.size() else w[0] + TAU) - w[k]
		if d > weit:
			weit = d
			best = w[k] + d * 0.5
	return best


static func bahn(u: RefCounted, art: String, ring: int, winkel: float) -> RefCounted:
	var puffer := Vector3.ONE * Rumpf_.FENDER
	if art == "anselm":
		return Anselm.auf_bahn(u, System.BORD.wrack.name, ring, winkel)
	if art.begins_with("bord:"):
		var n := art.get_slice(":", 1)
		var m := System.masse(n)
		var s: RefCounted = u.dazu(System.titel(n), m.halb, 3000.0, ring, winkel, m.kloetze)
		s.wackeln = 0.15
		return s
	if art == "eigen": # Rumpf, vorn die Kanzel, hinten die Duesen, oben der Tank
		var h := System.EIGEN + Vector3.ONE * Rumpf_.DICKE
		return u.dazu("Dein Schiff", Vector3(h.x + 0.45, h.y + 1.0, h.z + 2.4), 80.0, ring, winkel, [[Vector3.ZERO, h + puffer],
			[Vector3(0, 0, -h.z - 1.2), Vector3(1.2, 0.9, 1.25)], [Vector3(0, 0, h.z + 0.65), Vector3(1.75, 0.6, 0.75)], [Vector3(0, h.y + 0.5, -1.0), Vector3(0.6, 0.6, 1.1)]])
	if System.SCHIFFE.has(art):
		var q: Array = System.SCHIFFE[art]
		return u.dazu(q[0], (q[1] as Vector3) + Vector3.ONE * Rumpf_.DICKE + puffer, q[2], ring, winkel)
	if art == "platte":
		var p: RefCounted = u.dazu("Trittstein", PLATTE * 0.5 + puffer, 6.0, ring, winkel)
		p.wackeln = 1.8
		return p
	var teil := art.get_slice(":", 1)
	if art.begins_with("wrack:"):
		var plan := Wracks.plan(teil)
		var h := Vector3.ZERO
		var kl := []
		for x: Array in plan.kloetze:
			h = h.max((x[0] as Vector3).abs() + (x[1] as Vector3))
			kl.push_back([x[0], (x[1] as Vector3) + Vector3.ONE * 0.3])
		return u.dazu(Wracks.NAMEN[teil], h, 120.0, ring, winkel, kl)
	if art.begins_with("mond:"):
		var d: Dictionary = Monde.MONDE[teil]
		var x: RefCounted = u.dazu(d.name, Vector3.ONE * d.r * 0.86, 9000.0, -1, 0.0)
		x.hof = 14.0 # Mitfahrgelegenheiten bleiben ueber den Tuermen
		return x
	var b: AABB = (load("res://assets/meshes/%s.res" % teil) as Mesh).get_aabb()
	var gross := 0.75 if art.begins_with("fels:") else 1.0
	var s: RefCounted = u.dazu(("Eisbrocken" if teil == "asteroid_eis" else "Fels") if gross < 1.0 else {"od_eisfaenger": "Eisfänger", "od_schwefelturm": "Schwefelturm", "od_spiegel": "Sonnenspiegel", "od_ringschuerfer": "Schürfkahn", "od_relais": "Relais", "fr_boot": "Morgenpost"}.get(teil, "Station"), b.size * 0.5 * gross + Vector3.ONE * 0.2, 200.0, ring, winkel)
	return s


static func besetzen(samen_: int) -> RefCounted:
	var u := Uhrwerk.new()
	u.rng.seed = samen_
	Uhrwerk.weite = System.ORTE[ort].get("weite", 0.0)
	Uhrwerk.mitte = Vector3.ZERO
	bahnen(u, ort)
	return u


func _ready() -> void:
	_leer_bauen()
	if kern:
		_schiff_bauen()
	rng.seed = 5
	seed(5)
	bergung.feld = self
	uhr = Uhrwerk.new()
	uhr.rng.seed = samen
	Uhrwerk.weite = System.ORTE[ort].get("weite", 0.0)
	Uhrwerk.mitte = Vector3.ZERO
	uhr.gestossen.connect(_gestossen)
	var neu := bahnen(uhr, ort)
	if weiter_mit.size(): # dasselbe Feld, nur ein anderes Schiff echt
		uhr.setzen(weiter_mit)
	for q: Array in neu:
		if im != "" and _ort_von(q[0]) == im:
			uhr.anker = q[1]
			uhr.anker_ort = Transform3D(Basis.IDENTITY, System.masse(im).mitte if im != "wrack" else Anselm.MITTE)
	if not still or uhr.anker: # beim ersten Tick springt alles an seinen Platz, erst der zweite kennt das Tempo
		uhr.schritt(1.0 / 60.0)
		uhr.schritt(1.0 / 60.0)
	for q: Array in neu:
		_bauen(q[0], q[1])
	var takt := preload("res://orbit/takt.gd").new()
	takt.feld = self
	add_child(takt)
	eisregen = preload("res://orbit/eisregen.gd").new()
	eisregen.feld = self
	add_child(eisregen)
	_licht()
	_sprungfunde()
	_bekannt_machen()


## Das Schiff in kern steht ab jetzt echt da. nach_wrack raeumt weg, was der Spieler dort schon mitgenommen hat.
func _schiff_bauen() -> void:
	var andere := Loot.all.duplicate() # der Aufbau haelt sonst alles Lose im Feld fuer sein eigenes
	Loot.all.clear()
	add_child(kern)
	ship_box = kern.ship_box
	if im != "wrack":
		System.masse(im, ship_box)
	sight = kern.sight
	if _sun:
		_sun.queue_free()
	_sun = kern._sun
	cutter = _schneider(kern)
	_guertel.clear()
	_umgebung_weg(kern)
	if nach_wrack.is_valid():
		nach_wrack.call()
	Loot.all.append_array(andere)


static func _ort_von(art: String) -> String:
	return "wrack" if art == "anselm" else art.get_slice(":", 1) if art.begins_with("bord:") else ""


## schnittstand.gd und seesaecke.gd sehen im Schiff nach, was in einem anderen liegt
func _bekannt_machen() -> void:
	if kern:
		kern.set("koerper", koerper.filter(func(r: Node3D) -> bool: return r != anselm))
		if im == "wrack":
			kern.set("anselm", anselm)


## Bei einem anderen Schiff ankommen (nach: dieses Schiff mit seinen Raeumen) oder alle hinter sich lassen (name_ leer). Das Feld
## bleibt, wie es ist, nur steht danach ein anderes Schiff echt darin. -> siehe uhrwerk.gd umstellen
func umstellen(name_: String, nach: Level = null) -> Dictionary:
	if anlage: # sie rechnet mit festen Plaetzen, die gibt es nur ohne echtes Schiff
		anlage.abbauen()
		anlage = null
	for r in koerper: # Loses darin faehrt mit
		if r.nah and r != anselm:
			r._wechseln(false)
	if kern:
		_schiff_weg()
	im = name_
	var ziel: Node3D = null
	for r in koerper:
		if name_ != "" and _ort_von(r.art) == name_:
			ziel = r
	if ziel:
		var k := koerper.find(ziel)
		var teile_alt := cutter
		kern = nach
		_schiff_bauen()
		_teile_geben(teile_alt, cutter)
		_echt(ziel.art, ziel.bahn)
		koerper[k] = anselm
		ziel.queue_free()
	var q: Dictionary = uhr.umstellen(ziel.bahn if ziel else null, Transform3D(Basis.IDENTITY, anselm.mitte) if ziel else Transform3D.IDENTITY)
	for r in koerper:
		r.fahren(1.0 / 60.0, INF)
		r.reset_physics_interpolation()
	var um: Transform3D = q.um
	for l: Loot in Loot.all:
		if not l.freeze and not (kern and kern.is_ancestor_of(l)):
			l.linear_velocity = q.tempo.call(l.global_position, l.linear_velocity)
			l.angular_velocity = um.basis * l.angular_velocity
			l.global_transform = um * l.global_transform
			l.reset_physics_interpolation()
	for b: Dictionary in bergung.bojen:
		b.dir = um.basis * (b.dir as Vector3)
	eisregen.free()
	eisregen = preload("res://orbit/eisregen.gd").new()
	eisregen.feld = self
	add_child(eisregen)
	for r: Node3D in koerper + _splitter:
		if r != anselm:
			r.visible = true
			if kern:
				sight.add(r, "")
	if kern == null:
		for r in koerper:
			if r.mond.size():
				_quelle = "%d/anlage" % ort
				_anlage_bauen(r, r.art)
	himmel.sonne = _sun
	_bekannt_machen()
	return q


## Das echte Schiff abbauen. Von aussen sieht man es weiter, und was daraus frei treibt, bleibt im Feld.
func _schiff_weg() -> void:
	for l: Loot in Loot.all.duplicate():
		if not kern.is_ancestor_of(l):
			continue
		var verstaut: bool = koerper.any(func(r: Node3D) -> bool: return r.ladung.any(func(q: Array) -> bool: return is_instance_valid(q[0]) and q[0] == l))
		if verstaut or not l.freeze and l.get_parent() == kern and not anselm.gehoert(l.global_position):
			l.reparent(self)
			l.remove_meta("beute")
	_teile_geben(cutter, _frei[1])
	sight = _frei[0]
	cutter = _frei[1]
	_guertel.clear()
	_sun = null
	kern.free()
	kern = null
	var k := koerper.find(anselm)
	var r := _huelle(anselm.art, anselm.bahn)
	r.aufstellen()
	add_child(r)
	koerper[k] = r
	anselm.free()
	anselm = null
	im = ""
	_sonne()


## Schneidbar bleibt alles, was im Feld faehrt
func _teile_geben(von: Cutter, an: Cutter) -> void:
	for r in koerper:
		for t: Cutter.Solid in r.teile:
			von.fixed.erase(t)
			von.hot.erase(t)
			if not an.fixed.has(t):
				an.fixed.push_back(t)


func _huelle(art: String, s: RefCounted) -> Node3D:
	var r := Huelle.new()
	r.art = art
	r.name_ = _ort_von(art)
	r.level = self
	r.titel = s.name
	r.bahn = s
	r.laden()
	return r


func _echt(art: String, s: RefCounted) -> void:
	anselm = Anselm.new()
	anselm.level = self
	anselm.innen_ = kern
	anselm.name_ = im
	if im != "wrack":
		anselm.mitte = System.masse(im).mitte
	anselm.art = art
	anselm.titel = s.name
	anselm.bahn = s
	anselm.aufstellen()
	add_child(anselm)


## Der Schneider, der auch Bewegtes schneidet, an die Stelle des gewoehnlichen
static func _schneider(l: Level) -> Cutter:
	var alt := l.cutter
	var neu := preload("res://orbit/schnitt.gd").new()
	l.cutter = neu
	neu.level = l
	l.add_child(neu)
	neu.setup()
	neu.fixed = alt.fixed
	neu.hot = alt.hot
	alt.fixed = []
	alt.seam.queue_free()
	alt.queue_free()
	return neu


## Die stehenden Felsen um das Schiff: hier fahren jetzt die anderen
func _umgebung_weg(l: Level) -> void:
	for n in l.get_children():
		if n is StaticBody3D and n.get_child_count() == 2 and not n.has_meta("was") and n.get_child(1) is MeshInstance3D and (n.get_child(1) as MeshInstance3D).mesh.resource_path.contains("asteroid_"):
			var at: Vector3 = n.position
			var r: float = 6.8 * (n.get_child(1) as Node3D).scale.x
			if im != "wrack" or at.distance_to(Hideout.AT) > 5.0 and (at.x + r > 28.0 or at.x - r < -14.0 and at.x + r > -48.0 and at.y + r > -4.0):
				for s in l.cutter.fixed.duplicate():
					if s.node == n:
						l.cutter.fixed.erase(s)
				if l.sight.things.has(""):
					(l.sight.things[""] as Array).erase(n)
				n.free()
		elif n is MultiMeshInstance3D and n.has_meta("draussen"):
			_guertel.push_back(n)
			n.multimesh.mesh = _grob(n.multimesh.mesh)


var _guertel: Array = []        ## ferner Asteroidenguertel des Schiffs


func _leer_bauen() -> void:
	rng.seed = 5
	seed(5)
	_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	ship_box = AABB(Vector3(0, -9000, 0), Vector3.ONE)
	sight = preload("res://orbit/sicht.gd").new()
	add_child(sight)
	netz = Netz.new()
	netz.level = self
	add_child(netz)
	cutter = preload("res://orbit/schnitt.gd").new()
	cutter.level = self
	add_child(cutter)
	cutter.setup()
	handgeraete()
	_frei = [sight, cutter]


func _bauen(art: String, s: RefCounted, langsam := false) -> Node3D:
	var name_ := _ort_von(art)
	if name_ != "" and name_ == im:
		_echt(art, s)
		koerper.push_back(anselm)
		return anselm
	var r: Node3D = _huelle(art, s) if name_ != "" else Rumpf_.new()
	r.art = art
	r.langsam = langsam
	if langsam: # erst unsichtbar in die Szene, dann Teil fuer Teil
		r.visible = false
		r.teile_da.visible = false
		add_child(r)
	r.level = self
	r.titel = s.name
	r.bahn = s
	var teil := art.get_slice(":", 1)
	if name_ != "":
		pass
	elif System.SCHIFFE.has(art):
		r.innen = System.SCHIFFE[art][1]
		r.huette(1.4)
		if zu and art == "kahn":
			r.teil(MeshKit.new().box(Vector3(0.14, 1.5, 1.5)), Vector3(1.94, 0, 1.75), "huellenfeld")
		r.bergekorb()
	elif art == "eigen":
		r.bord = "eigner"
		r.innen = System.EIGEN
		r.huette(1.4)
		r.bergekorb()
		var h: Vector3 = r.halb
		r.modell("cockpit", Transform3D(Basis.IDENTITY, Vector3(0, 0, -h.z - 1.17)), [], false, "huellenfeld")
		r.modell("tank", Transform3D(Basis.IDENTITY, Vector3(0, h.y + 0.47, -1.0)), [], false, "huellenfeld")
		Sprung.einbauen(r)
		for x: float in [-1.2, 1.2]:
			r.modell("schubduese", Transform3D(Basis.IDENTITY, Vector3(x, 0, h.z + 0.62)), [], false, "huellenfeld")
	elif art == "platte":
		r.platte(PLATTE)
	elif art.begins_with("wrack:"):
		if not _plaene.has(teil):
			_plaene[teil] = Wracks.plan(teil)
		r.stamm = "%d/%s/%d" % [ort, art, koerper.filter(func(x: Node3D) -> bool: return x.titel == r.titel).size() + 1]
		await r.wrack(_plaene[teil])
	elif art.begins_with("mond:"):
		if not _plaene.has(art):
			_plaene[art] = Monde.plan(teil)
		await r.mond_bauen(_plaene[art])
	else:
		r.halb = s.halb
		r.einzeln = true
		var fels := art.begins_with("fels:")
		var mitte := (load("res://assets/meshes/%s.res" % teil) as Mesh).get_aabb().get_center() if teil.begins_with("fr_") else Vector3.ZERO
		r.modell(teil, Transform3D(Basis.IDENTITY, -mitte), [], false, "" if fels else "?", 0.75 if fels else 1.0)
	if langsam:
		s.lage = Transform3D(Basis.IDENTITY, Uhrwerk.mitte + uhr.versatz) if s.fest else uhr._lage(s)
		s.szene = s.lage
		r.visible = true
		r.teile_da.visible = true
		r.langsam = false
	r.aufstellen()
	if not langsam:
		add_child(r)
	if im != "": # aus einem geschlossenen Raum sieht man sie nicht
		sight.add(r, "")
	koerper.push_back(r)
	r.anmelden()
	_quelle = "%d/%s/%d" % [ort, art, koerper.filter(func(x: Node3D) -> bool: return x.titel == r.titel).size()]
	if art == "eigen":
		eigen = r
		sprung = Sprung.new()
		sprung.feld = self
		add_child(sprung)
		sprung.aufstellen(r)
		if langsam: # beim Start legt orbit.gd die Ladung hinein
			auslagern(r)
	elif name_ != "":
		pass
	elif r.innen != Vector3.ZERO:
		_kisten(r, 7)
	elif r.offen:
		_beute(r)
	elif r.mond.size():
		_kram(r, _plaene[art])
		if not langsam and kern == null: # erst, wenn der Mond an seinem Platz steht, siehe umstellen()
			_anlage_bauen(r, art)
	return r


func rumpf(s: RefCounted) -> Node3D:
	for r in koerper:
		if r.bahn == s:
			return r
	return null


func _gestossen(a: RefCounted, b: RefCounted, stufe: int, tempo: float, wo: Vector3, n: Vector3) -> void:
	wo = uhr.welt * wo
	n = uhr.welt.basis * n
	if player and wo.distance_to(player.com) < 90.0:
		for k in 3 + stufe * 3:
			Fx.sparks(wo + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 2.0, n)
		for k in 2 + stufe * 2:
			Fx.dust(wo + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 2.0, n.cross(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)).normalized())
	rumpf(a).treffer(stufe, tempo, wo, n)
	rumpf(b).treffer(stufe, tempo, wo, -n)


## Das Uhrwerk einen Tick weiter, als Letztes nach Marder und Schneider.
func weiter(dt: float) -> void:
	if still:
		return
	var p := player.com if player else Vector3.ZERO
	if reise.size():
		_reisen(dt)
	uhr.ort = uhr.welt.affine_inverse() * p if player else Vector3.INF
	var bei: Node3D = player.get("schiff") if player else null
	uhr.schritt(dt, null if bei == null or bei == anselm and bei.drin(p) else bei.bahn) # wer im Wrack steckt, dem fehlt draussen nichts
	var rauscht: bool = reise.size() > 0 and reise.tempo > 5.0 # bei Reisetempo sind die anderen nur Bilder und stossen nichts an
	for r in koerper:
		r.fahren(dt, INF if rauscht and r.bahn != uhr.eigen else r.luecke(p))


# --- Reisen ------------------------------------------------------------------------------------------

## Mit dem Schiff, in dem der Marder sitzt, zu einem anderen Ort. -> "" oder warum es nicht geht
func losfliegen(ziel: int) -> String:
	if reise.size():
		return "Schon unterwegs"
	if ziel == ort:
		return "Da bist du schon"
	var r: Node3D = player.schiff
	if r and r.bord == "eigner" and r != eigen and r.drin(player.com):
		return "Dein Schiff fliegt noch nicht. Bau erst alle fünf Teile ein und starte beide Triebwerke"
	if r and r == eigen and r.drin(player.com):
		return sprung.laden(ziel)
	if ziel != 0 or flug: # nur wer ohne eigenes Schiff irgendwo gestrandet ist, kommt noch mit einem fremden nach Hause
		return "Springen kann nur dein eigenes Schiff. " + ("Steig ein" if flug else "Bau es erst fertig")
	if r == null or r.korb.size.x == 0.0 or not r.drin(player.com):
		return "Steig erst in ein Schiff mit Bergekorb, etwa einen Kahn"
	var los := func() -> void:
		if anselm: # das echte Schiff bleibt hier
			verlassen.emit()
		_abfahren(ziel, r)
	los.call_deferred() # die Karte, die das aufruft, entsteht dabei neu
	return ""


func _abfahren(ziel: int, r: Node3D) -> void:
	if r != eigen:
		mit = r.art
	uhr.eigen = r.bahn
	r.bahn.ziel = null
	reise = {"t": 0.0, "ziel": ziel, "dir": -r.global_basis.z, "liste": [], "schiff": r, "tempo": 0.0, "weg": false, "alt": ort, "baut": 0}
	_vorrat_holen(ziel)
	himmel.wechseln(ziel)


## Sprung im eigenen Schiff, aufgerufen, wenn das Bild weiss ist. Der neue Ort entsteht, waehrend draussen der Tunnel vorbeizieht.
func sprung_beginnen(ziel: int, r: Node3D) -> void:
	uhr.eigen = r.bahn
	r.bahn.ziel = null
	reise = {"t": 0.0, "ziel": ziel, "dir": -r.global_basis.z, "liste": [], "schiff": r, "tempo": 10.0, "weg": false, "alt": ort, "baut": 0, "sprung": true, "schluss": 0.0}
	himmel.wechseln(ziel)
	_umziehen()


func _springen(dt: float) -> void:
	uhr.versatz = reise.dir * WEIT
	if reise.liste.size() and reise.baut == 0 and Engine.get_physics_frames() % 12 == 0 and _vorrat_fertig():
		_naechstes_bauen()
	if reise.liste.size() or reise.baut > 0 or reise.t < 2.5:
		return
	reise.schluss += dt / 0.4 # erst weiss, dann rueckt alles an seinen Platz
	if reise.schluss < 1.0:
		return
	uhr.versatz = Vector3.ZERO
	if reise.schluss > 1.2: # noch als Bilder: beim Ruecken stoesst nichts
		_ankommen()


func _reisen(dt: float) -> void:
	reise.t += dt
	if reise.has("sprung"):
		_springen(dt)
		return
	var t: float = reise.t
	var dir: Vector3 = reise.dir
	var alles := ABFLUG + FLUG + ANFLUG
	var a := 2.0 * WEIT / (ABFLUG * ABFLUG)
	if t < ABFLUG:
		uhr.versatz = -dir * a * 0.5 * t * t
		reise.tempo = a * t
		for l: Loot in Loot.all: # was draussen treibt, bleibt zurueck
			if not l.freeze and l != player.held and not reise.schiff.drin(l.global_position) and l.global_position.distance_to(reise.schiff.global_position) > 4.0:
				l.linear_velocity -= dir * a * dt
	elif not reise.weg:
		_umziehen()
	elif t < ABFLUG + FLUG or reise.liste.size() or reise.baut > 0:
		uhr.versatz = dir * WEIT
		reise.tempo = a * ABFLUG
		if reise.liste.size() and reise.baut == 0 and Engine.get_physics_frames() % 15 == 0 and _vorrat_fertig(): # eins nach dem anderen, sonst ruckelt es
			_naechstes_bauen()
		if reise.liste.size() or reise.baut > 0:
			reise.t = minf(t, ABFLUG + FLUG - 0.01)
	elif t < alles:
		var u := (t - ABFLUG - FLUG) / ANFLUG
		uhr.versatz = dir * WEIT * (1.0 - u) * (1.0 - u)
		reise.tempo = 2.0 * WEIT * (1.0 - u) / ANFLUG
	else:
		_ankommen()


## Der alte Ort verschwindet, die Bauliste des neuen entsteht.
func _umziehen() -> void:
	reise.weg = true
	if is_instance_valid(eigen) and reise.schiff != eigen: # es fliegt von selbst hinterher, samt Ladung
		einlagern(eigen)
	abschied(reise.schiff)
	if anlage:
		anlage.abbauen()
		anlage = null
	_raeumen()
	ort = reise.ziel
	var o: Dictionary = System.ORTE[ort]
	_mitte_setzen(o.get("weite", 0.0))
	uhr.versatz = (reise.dir as Vector3) * WEIT
	for q: Array in [[o.mitte, 3 if o.mitte == "anselm" else -1, 0.0]] + System.schiffe(ort, flug):
		reise.liste.push_back(q)
	if flug and reise.schiff != eigen:
		eigen = null
		reise.liste.push_back(["eigen", 0, luecke_im_ring(o, 0)])


func _naechstes_bauen() -> void:
	var q: Array = reise.liste.pop_front()
	var w: float = q[2]
	if q[1] == uhr.eigen.ring: # Platz fuer das eigene Schiff lassen
		var d := wrapf(w - uhr.eigen.w, -PI, PI)
		if absf(d) < 0.9:
			w = uhr.eigen.w + 0.9 * (1.0 if d >= 0.0 else -1.0)
	_nachbauen(q[0], q[1], w)


func _ankommen() -> void:
	uhr.versatz = Vector3.ZERO
	uhr.eigen = null
	reise = {}
	for r: Node3D in koerper:
		if r.mond.size():
			_quelle = "%d/anlage" % ort
			_anlage_bauen(r, System.ORTE[ort].mitte)
	_sprungfunde()
	angekommen.emit(ort)


func _nachbauen(art: String, ring: int, w: float) -> void:
	reise.baut += 1
	var s: RefCounted = bahn(uhr, art, ring, w)
	_hoehe(ort, art, s)
	await _bauen(art, s, true)
	reise.baut -= 1


## Schon beim Abflug im Hintergrund laden, was am Ziel gebraucht wird.
var _auftrag := -1
var _geholt := {}


func _vorrat_holen(ziel: int) -> void:
	if _holt: # abgebrochener Sprung: Der alte Auftrag muss erst fertig werden
		_dann = ziel
		return
	_holt = true
	_dann = -1
	_auftrag_geben(ziel)
	while not WorkerThreadPool.is_task_completed(_auftrag): # nie im Stand warten: Er braucht den Hauptfaden
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(_auftrag)
	_auftrag = -1
	_holt = false
	if _dann >= 0:
		_vorrat_holen(_dann)


var _holt := false
var _dann := -1                 ## danach dieses Ziel holen


func _auftrag_geben(ziel: int) -> void:
	var o: Dictionary = System.ORTE[ziel]
	var arten: Array = [o.mitte] + System.schiffe(ziel, flug).map(func(q: Array) -> String: return q[0])
	var plaene := _plaene.duplicate()
	_geholt = {}
	var auch: Array = ["cockpit", "tank", "schubduese"] if flug else []
	_auftrag = WorkerThreadPool.add_task(func() -> void:
		var neu := {}
		var huellen := []
		var ids := auch.duplicate()
		for art: String in arten:
			var teil := art.get_slice(":", 1)
			if art.begins_with("wrack:"):
				neu[teil] = plaene.get(teil, Wracks.plan(teil))
				ids.append_array(neu[teil].teile.map(func(q: Dictionary) -> String: return q.id))
			elif art.begins_with("mond:"):
				neu[art] = plaene[art] if plaene.has(art) else Monde.plan(teil)
				ids.append_array(neu[art].teile.map(func(q: Dictionary) -> String: return q.id))
			elif art.begins_with("bord:") or art == "anselm":
				huellen.push_back(System.huelle("wrack" if art == "anselm" else teil))
			elif art.begins_with("ding:") or art.begins_with("fels:"):
				ids.push_back(teil)
		_geholt = {"huellen": huellen, "plaene": neu, "netze": Rumpf_.vorbereiten(ids)})


func _vorrat_fertig() -> bool:
	if _holt:
		return false
	if _geholt.is_empty():
		return true
	_plaene.merge(_geholt.plaene, true)
	Rumpf_.vorrat = _geholt.netze # was am alten Ort war, darf der Speicher wieder hergeben
	_geholt = {}
	return true


func _exit_tree() -> void:
	if _auftrag >= 0: # ein nie abgeholter Auftrag laesst das Spiel beim Beenden abstuerzen
		while not WorkerThreadPool.is_task_completed(_auftrag):
			RenderingServer.force_sync()
			OS.delay_msec(4)
		WorkerThreadPool.wait_for_task_completion(_auftrag)


## Am neuen Ort steht vielleicht ein Mond, dann liegen die Ringe weiter draussen. Das eigene Schiff bleibt, wo es ist: verschoben
## wird die Feldmitte.
func _mitte_setzen(weite: float) -> void:
	var s: RefCounted = uhr.eigen
	var hier: Vector3 = Uhrwerk.mitte + Uhrwerk.punkt(s.r, s.w)
	Uhrwerk.weite = weite
	s.r = Uhrwerk.ring(s.ring) + s.quer
	s.r_v = 0.0
	Uhrwerk.mitte = hier - Uhrwerk.punkt(s.r, s.w)
	for k in _splitter.size():
		_splitter_setzen(k)


## Alles ausser dem eigenen Schiff und dem, was darin ist, verschwindet.
func _raeumen() -> void:
	var mein: Node3D = reise.schiff
	for r: Node3D in koerper.duplicate():
		if r == mein:
			continue
		for s in r.teile:
			cutter.fixed.erase(s)
			cutter.hot.erase(s)
		for q: Array in r.ladung:
			if is_instance_valid(q[0]):
				q[0].queue_free()
		koerper.erase(r)
		uhr.schiffe.erase(r.bahn)
		r.queue_free()
	uhr._sperre.clear()
	for l: Loot in Loot.all.duplicate():
		if l != player.held and not l.freeze and not mein.drin(l.global_position):
			l.queue_free()


# --- Loses --------------------------------------------------------------------------------------------

func _kisten(r: Node3D, n: int) -> void:
	for k in n:
		var id: String = ["j_frachtkiste", "j_munitionskiste"][k % 2]
		if has_mesh(id):
			_dazu(r, Loot.make(id, "Kiste", 6.0 + 3.0 * (k % 4), 5), Vector3(-0.9 + (k % 3) * 0.9, -0.7 + (k % 2) * 1.2, -r.innen.z + 2.0 + k * 0.45))


## Liegt der Platz mitten in einem massiven Teil, wird neu gewuerfelt, mit eigenem Zufall: Der Rest des Feldes bleibt, wie er war.
func _freier_platz(r: Node3D, at: Vector3, mitte: Vector3, h: Vector3) -> Vector3:
	var w := RandomNumberGenerator.new()
	w.seed = hash(at)
	var hin: Transform3D = r.teile_da.global_transform
	for versuch in 10:
		var frei := true
		for n: Node in r.teile_da.get_children():
			if n is CollisionObject3D and n.get_child(n.get_child_count() - 1) is MeshInstance3D and steckt_in(n.get_child(n.get_child_count() - 1), hin * at):
				frei = false
				break
		if frei:
			return at
		at = mitte + Vector3(w.randf_range(-h.x, h.x), w.randf_range(-h.y, h.y), w.randf_range(-h.z, h.z)) * (1.0 + versuch * 0.12)
	return at


## In jedem Wrack treibt etwas Lohnendes und ein wenig Ramsch.
func _beute(r: Node3D) -> void:
	var gut: Array = [["batteriekern", "Asterion Batteriekern B-1", 14.0, 90], ["navcomputer", "Vektra Navigationscomputer NC-1", 9.0, 380], ["tank", "Treibstofftank", 38.0, 260]][rng.randi() % 3]
	var l := Loot.make(gut[0], gut[1], gut[2], gut[3])
	l.is_module = true
	var nr := 0
	for q: Array in r.bahn.kloetze:
		var h: Vector3 = (q[1] as Vector3) * 0.45
		for k in 4 if nr < 2 else 1:
			var at: Vector3 = _freier_platz(r, q[0] + Vector3(rng.randf_range(-h.x, h.x), rng.randf_range(-h.y, h.y), rng.randf_range(-h.z, h.z)), q[0], h)
			if nr == 0 and k == 0:
				_dazu(r, l, at)
				continue
			var d: Dictionary = _items[rng.randi() % 78]
			if has_mesh(d.id):
				_dazu(r, Loot.make(d.id, d.name, d.gewicht, int(d.wert), d.beschreibung), at)
		nr += 1


## Was die Leute auf dem Mond zurueckgelassen haben. Es liegt auf dem Boden, denn hier gibt es Anziehung.
func _kram(r: Node3D, plan: Dictionary) -> void:
	for k in (plan.kram as Array).size():
		var q: Array = Monde.KRAM[(k * 7 + rng.randi() % 3) % Monde.KRAM.size()]
		if has_mesh(q[0]):
			_dazu(r, Loot.make(q[0], q[1], q[2], q[3], q[4]), plan.kram[k])


## Je Ort zwei Datenkarten und zwei Kristalle, verteilt auf die Wracks. Als Letztes, damit alles andere bleibt, wo es war.
func _sprungfunde() -> void:
	var orte: Array = koerper.filter(func(x: Node3D) -> bool: return x.offen)
	if orte.is_empty():
		orte = koerper.filter(func(x: Node3D) -> bool: return x.innen != Vector3.ZERO and x != eigen)
	if orte.is_empty():
		return
	var dinge: Array = Sprung.karten_bei(ort).map(func(k: int) -> Loot: return Sprung.karte(k))
	dinge.append_array([Sprung.kristall(0.35), Sprung.kristall(0.6)])
	for k in dinge.size():
		var r: Node3D = orte[k % orte.size()]
		_quelle = "%d/sprung%d" % [ort, k]
		var q: Array = r.bahn.kloetze[k % r.bahn.kloetze.size() if r.offen else 0] # ohne Wracks in den Raum eines Schiffs, nicht in seinen Aufbau
		var h: Vector3 = (q[1] as Vector3) * 0.4
		var l: Loot = dinge[k]
		_dazu(r, l, _freier_platz(r, q[0] + h * Vector3(0.5, -0.3, 0.4), q[0], h))
		if is_instance_valid(l) and not r.nah: # im fernen Wrack liegt es eingefroren
			r.ladung.push_back([l, r.global_transform.affine_inverse() * l.global_transform])
			l.freeze = true
			l.visible = false


var _quelle := ""               ## woher das Naechste stammt, das _dazu() hinlegt


func _anlage_bauen(r: Node3D, art: String) -> void:
	anlage = Anlagen.new()
	anlage.aufbauen(self, r, art.get_slice(":", 1), _plaene[art])
	for q: Array in Anlagen.PLAN[art.get_slice(":", 1)].kram: # Flickzeug liegt bereit
		if has_mesh(q[0]):
			_dazu(r, Loot.make(q[0], q[1], q[2], q[3], q[4]), Monde.platz(q[5]) * Vector3(q[6], 0.7, q[7]))


## Merken, was hier noch liegt. Was mitgenommen oder verkauft ist, kommt nicht wieder.
func abschied(mein: Node3D) -> void:
	_mitgenommen(mein)
	_quellen.clear()
	if anlage:
		anlage.merken()


func _mitgenommen(mein: Node3D) -> void:
	for q: String in _quellen:
		var l: Variant = _quellen[q]
		var da: bool = is_instance_valid(l) and l.is_inside_tree() and not l.is_queued_for_deletion() and l != player.held
		if not da or mein and (mein.drin(l.global_position) or mein.ladung.any(func(x: Array) -> bool: return x[0] == l)):
			fort[q] = true


## Vor dem Wechsel in eine andere Szene: Was im eigenen Schiff liegt, bleibt dort.
func einlagern(mein: Node3D) -> void:
	_mitgenommen(mein)
	if mein:
		fracht = []
		for q: Array in mein.ladung: # fernes Schiff: die Ladung liegt eingefroren darin
			if is_instance_valid(q[0]) and q[0].id != "h_turnbeutel":
				fracht.push_back([Beutel.als_daten(q[0]), q[1]])
		for l: Loot in Loot.all:
			if not l.freeze and l != player.held and mein.drin(l.global_position) and l.id != "h_turnbeutel":
				fracht.push_back([Beutel.als_daten(l), mein.global_transform.affine_inverse() * l.global_transform])


func auslagern(r: Node3D) -> void:
	if fracht.size(): # das Schiff steht fuer das eigene: seine Kisten kaemen sonst bei jedem Wechsel zur Ladung dazu
		for q: String in _quellen.keys():
			var x: Variant = _quellen[q]
			if is_instance_valid(x) and r.drin(x.global_position):
				_quellen.erase(q)
				x.free()
	for q: Array in fracht:
		var l: Loot = Beutel.aus_daten(q[0])
		var lage: Transform3D = q[1]
		var platz: Vector3 = (r.innen - Vector3.ONE * 0.4).max(Vector3.ZERO) # hier kann ein kleineres Schiff warten
		lage.origin = lage.origin.clamp(-platz, platz)
		l.transform = r.global_transform * lage
		add_child(l)
		l.linear_velocity = r.tempo(l.global_position)
		l.angular_velocity = r.w
	fracht = []


func _dazu(r: Node3D, l: Loot, at: Vector3) -> void:
	var q := "%s/%d" % [_quelle, _quellen.size()]
	var dreh := Vector3(rng.randf(), rng.randf(), rng.randf()) # auch fuer Weggenommenes wuerfeln: sonst laege danach ueberall anderes
	if fort.has(q):
		_quellen[q] = null
		l.free()
		return
	_quellen[q] = l
	l.transform = r.global_transform * Transform3D(Basis.from_euler(dreh * (TAU if r.offen else 0.0)), at)
	add_child(l)
	l.linear_velocity = r.tempo(l.global_position)
	l.angular_velocity = r.w


func _licht() -> void:
	if kern == null:
		_sonne()
	for v in Uhrwerk.RINGE.size(): # Splitter ziehen mit ihrem Ring: so sieht man die Stroemung
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _grob(load("res://assets/meshes/splitter_%d.res" % (v + 1)))
		mm.instance_count = 110
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Look.variant(0.4, 0.35, 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mi)
		if anselm:
			sight.add(mi, "")
		_splitter.push_back(mi)
		_splitter_setzen(v)


## Ein echtes Schiff bringt seine eigene mit
func _sonne() -> void:
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 70.0
	sun.directional_shadow_split_1 = 0.22
	sun.shadow_normal_bias = 2.6
	sun.shadow_bias = 0.12
	add_child(sun)
	_sun = sun


static var _grobe := {}


## Grobe Fassung eines Brockens fuer die vielen kleinen und fernen: gleiche Form, rund ein Viertel der Dreiecke. MultiMesh waehlt
## selbst keine groebere Stufe, solange die Kamera mitten im Feld ist.
static func _grob(m: Mesh) -> Mesh:
	if _grobe.has(m):
		return _grobe[m]
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var farbe: Variant = a[Mesh.ARRAY_COLOR]
	var ix: Variant = a[Mesh.ARRAY_INDEX]
	var g := m.get_aabb().get_longest_axis_size() / 4.5
	var summe := {}
	for p in v:
		var k := Vector3i((p / g).round())
		var q: Vector4 = summe.get(k, Vector4.ZERO)
		summe[k] = q + Vector4(p.x, p.y, p.z, 1.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = ix.size() if ix else v.size()
	for i in range(0, n, 3):
		var e := [0, 1, 2].map(func(j: int) -> int: return ix[i + j] if ix else i + j)
		var k := e.map(func(j: int) -> Vector3i: return Vector3i((v[j] / g).round()))
		if k[0] == k[1] or k[1] == k[2] or k[0] == k[2]:
			continue
		var p := k.map(func(z: Vector3i) -> Vector3: return Vector3(summe[z].x, summe[z].y, summe[z].z) / summe[z].w)
		var no := ((p[2] - p[0]) as Vector3).cross(p[1] - p[0]).normalized()
		for j in 3:
			st.set_normal(no)
			if farbe:
				st.set_color(farbe[e[j]])
			st.add_vertex(p[j])
	_grobe[m] = st.commit()
	return _grobe[m]


func _splitter_setzen(v: int) -> void:
	var mm := (_splitter[v] as MultiMeshInstance3D).multimesh
	for k in mm.instance_count:
		var r: float = Uhrwerk.ring(v) + rng.randfn() * 4.0
		var q: Vector3 = Uhrwerk.punkt(r, rng.randf() * TAU) / Vector3(1, 1, Uhrwerk.LANG) + Vector3(0, rng.randfn() * 4.5, 0)
		mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU).scaled(Vector3.ONE * (0.05 + pow(rng.randf(), 4.0) * 0.4)), q))


func _physics_process(dt: float) -> void:
	_tick += 1
	if kern == null: # sonst zaehlt das Schiff
		Forces.clock += dt
	if anlage:
		anlage.schritt(dt)
	bergung.schritt(dt)
	_nahe = koerper.filter(func(r: Node3D) -> bool: return r.nah and r != anselm)
	for l in Loot.all:
		if l.freeze:
			continue
		var ort_: Vector3 = l.global_position
		if kern and anselm.gehoert(ort_): # darum kuemmert sich das Schiff
			continue
		l.wegrechnung()
		l.continuous_cd = true
		var zug := _schwere(l.global_position)
		if zug != Vector3.ZERO: # liegt es still auf dem Mond, schlaeft es. Ab und zu nachsehen, ob der Boden noch da ist
			if l.sleeping and (Engine.get_physics_frames() + l.get_index()) % 180 != 0:
				continue
			var still_ := l.linear_velocity.length_squared() < 0.0016 and l.angular_velocity.length_squared() < 0.01
			_ruhe[l] = _ruhe.get(l, 0) + 1 if still_ else 0
			if _ruhe[l] > 25:
				_ruhe.erase(l)
				l.sleeping = true
				continue
		l.apply_central_force((zug if zug != Vector3.ZERO else _treibt(l)) * l.mass)


var _nahe: Array = []           ## Ruempfe mit echten Teilen, je Tick einmal gesucht


func _schwere(p: Vector3) -> Vector3:
	for r in koerper:
		if r.mond.size() and r.nah:
			return Monde.zug(r.mond, p - r.global_position)
	return Vector3.ZERO


## In einem Schiff faehrt Loses mit, draussen nimmt es die Stroemung mit.
func _treibt(l: Loot) -> Vector3:
	var p := l.global_position
	for r in _nahe:
		if r.global_position.distance_squared_to(p) < 500.0:
			if r.drin(p):
				return r.mitnahme(p)
			if r.luecke(p) < 4.0:
				return r.mitnahme(p)
	if reise.size():
		return Vector3.ZERO
	return ((uhr.strom_szene(p) - l.linear_velocity) * 0.05).limit_length(0.1)


func _process(_dt: float) -> void:
	if kern:
		if not sight.out:
			return
		for n: Node3D in _guertel: # steht still am Himmel, waehrend die Anselm sich darunter dreht
			n.transform = Transform3D(uhr.welt.basis, uhr.welt.origin) * Transform3D.IDENTITY.scaled(Vector3.ONE * 2.0)
	for v in _splitter.size():
		var w: float = TAU / Uhrwerk.RINGE[v].takt * uhr.zeit
		(_splitter[v] as Node3D).transform = uhr.welt * Transform3D(Basis.from_scale(Vector3(1, 1, Uhrwerk.LANG)) * Basis(Vector3.UP, -w), Uhrwerk.mitte + uhr.versatz)

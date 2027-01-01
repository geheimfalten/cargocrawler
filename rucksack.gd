extends CanvasLayer
## Der Turnbeutel als Rucksack. Regeln in KONZEPT_HANDEL.md.
## T  steckt ein, was man traegt oder ansieht. Ohne beides: Beutel ab- und wieder aufsetzen.
## C  oeffnet ihn: Der Inhalt schwebt vor der Kamera, Mausrad waehlt, Linksklick nimmt heraus. Die Welt laeuft weiter.
## Er bleibt ein echter Koerper: Eine Feder haelt ihn auf dem Ruecken, sein Gewicht bremst, und er bleibt an engen Stellen haengen.

const Tragesack := preload("res://player/tragesack.gd")
const BEUTEL := "h_turnbeutel"
const GESTELL_KG := 3.5
## Ab diesem Anteil am eigenen Gewicht wird es spuerbar. Was das heisst, steht in Player.beladen()
const STUFEN := [[0.12, "leicht"], [0.3, "spürbar"], [0.6, "schwer"], [INF, "sehr schwer"]]
const LANG := 0.55                   ## laengere Teile passen nicht hinein
const FELD := 0.16                   ## so gross ist ein Feld in Metern, fuer Teile ohne Angabe in items.json
const ZELLE := 0.105                 ## Feld in der Auslage

static var gepaeck := {}             ## {beutel, inhalt, hand}: reist beim Ortswechsel mit, gilt bis zum Beenden des Spiels

## Mit dem Tragegestell 24 statt 12 Felder
var SPALTEN: int:
	get:
		return 6 if gestell() else 4
var REIHEN: int:
	get:
		return 4 if gestell() else 3
var haupt: Node
var _angekommen := false
var seesaecke: Node                  ## zusaetzliche Last ueber der Schulter (seesaecke.gd)
var sack: Tragesack                  ## was man sieht: Netze, Schwingen, Einstecken
var _wild: Loot                      ## liegt hier und hat noch keinen Besitzer
var _stufe := 0
var beutel: Loot                     ## null, solange keiner gefunden ist
var _hat := false
var auf := false                     ## sitzt auf dem Ruecken
var offen := false
var inhalt: Array[Dictionary] = []   ## {teile: Array[Loot], platz: Vector2i, mass: Vector2i}
var wahl := 0
var _leer_kg := 0.4
var _masse := {}                     ## id -> [Vector2i, Stapel]
var _haengt := 0.0
var _ort := Vector3.ZERO
var _auslage: Node3D
var _bild: Control
var _f: Font
var _tick := 0
var _netz_uhr := 0
var _erloes := 0


func _ready() -> void:
	layer = 2
	process_priority = -1 # Rucksack und Pfote stehen, bevor die Figur gezeichnet wird
	_f = ThemeDB.fallback_font
	for d: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json")):
		_masse[d.id] = [Vector2i(int(d.groesse.b), int(d.groesse.h)), int(d.stapel)]
	_bild = Control.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bild.draw.connect(_malen)
	add_child(_bild)
	(haupt.p as Player).impact.connect(_gestossen)
	if Tragesack.da():
		sack = Tragesack.new(haupt.p, haupt.view)
		haupt.add_child.call_deferred(sack)
	if gepaeck.is_empty() and haupt.level is Werft and haupt.level.has_mesh(BEUTEL): # der Unterschlupf ist weit weg, deshalb treibt hier einer am Start
		var l := Loot.make(BEUTEL, "Turnbeutel", 0.4, 4)
		l.position = haupt.p.chest.global_position + Vector3(0.6, -0.2, -1.1)
		haupt.level.add_child(l)
	seesaecke = preload("res://seesaecke.gd").new()
	seesaecke.haupt = haupt
	seesaecke.ruck = self
	add_child(seesaecke)


# --- Reisen ----------------------------------------------------------------------------------------------

## Ein Gegenstand als Daten: genug, um ihn woanders gleich wieder zu bauen.
## Wasserstand von Tank, Duese und Eis, world/wasserwerk.gd
static func nass(l: Loot) -> Dictionary:
	var d := {}
	for k: String in ["pegel", "trueb", "wasser", "eis_liter", "wert_leer", "name_leer", "leer_kg"]:
		if l.has_meta(k):
			d[k] = l.get_meta(k)
	return d


static func als_daten(l: Loot) -> Dictionary:
	return {"id": l.id, "titel": l.title, "kg": l.kg, "wert": l.value, "info": l.info, "note": l.note, "von": l.owner_name, "modul": l.is_module,
		"anteil": l.share, "stueck": l.piece, "netz": l.data, "luft": l.luft, "aussehen": l.look, "papier": l.get_meta("papier", ""), "nass": nass(l)}


static func aus_daten(d: Dictionary) -> Loot:
	var l := Loot.make(d.id, d.titel, d.kg, int(d.wert), d.info)
	l.note = d.note
	l.owner_name = d.von
	l.is_module = d.modul
	l.share = d.anteil
	l.piece = d.stueck
	l.luft = d.luft
	l.look = d.aussehen
	if not (d.netz as Dictionary).is_empty():
		l.data = d.netz
		if l.piece:
			l._take(l.data)
		else: # angeschnitten: erst bauen, dann das Netz tauschen
			l.ready.connect(l.reshape.bind(l.data), CONNECT_ONE_SHOT)
	if d.papier != "":
		l.set_meta("papier", d.papier)
	for k: String in d.get("nass", {}):
		l.set_meta(k, d.nass[k])
	return l


static func gestell() -> bool:
	return Ausruestung.hat.has("tragegestell")


## An der Kasse bezahlt: Das Gestell kommt auf den Ruecken, der Beutel haengt darin.
func gestell_nehmen(l: Loot) -> void:
	Ausruestung.nimm("tragegestell")
	if haupt.p.held == l:
		haupt.p.drop()
	for q in inhalt.duplicate(): # wer es im Beutel zur Kasse getragen hat
		(q.teile as Array).erase(l)
		if (q.teile as Array).is_empty():
			inhalt.erase(q)
	l.queue_free()
	_wiegen()
	_neu()
	haupt.hud.say("Tragegestell: 24 Felder, und ein Modul passt außen dran" if _hat else "Tragegestell gekauft. Es passt an deinen Beutel", 5.0)


## Beim Verlassen eines Orts: Beutel samt Inhalt und das, was der Marder gerade traegt.
func packen() -> void:
	if haupt.laden: # Unbezahltes kommt vorher ins Buch
		haupt.laden.verlassen()
	var hand := {}
	var h: Loot = haupt.p.held as Loot if is_instance_valid(haupt.p.held) else null
	if h and h != beutel and not h.has_meta("behalten") and not h.has_meta("sold") and h.mounts.is_empty() and not h.freeze:
		hand = als_daten(h)
	var a := _heil(haupt.p.traglast.teil)
	var last := als_daten(a) if a else {}
	var drin := inhalt.map(func(q: Dictionary) -> Dictionary: return {"platz": q.platz, "mass": q.mass, "teile": (q.teile as Array).map(func(l: Loot) -> Dictionary: return als_daten(l))})
	gepaeck = {"beutel": _hat, "leer": _leer_kg, "inhalt": drin, "hand": hand, "last": last} if _hat or hand.size() or last.size() else {}
	gepaeck = seesaecke.packen(gepaeck)


func _auspacken() -> void:
	if gepaeck.is_empty():
		return
	var g := gepaeck
	if g.beutel:
		for l: Loot in Loot.all.duplicate(): # der am Haken ist derselbe
			if l.id == BEUTEL:
				l.queue_free()
				Loot.all.erase(l)
		var b := Loot.make(BEUTEL, "Turnbeutel", g.leer, 4)
		b.position = haupt.p.chest.global_position
		haupt.level.add_child(b)
		var still: String = haupt.hud.msg
		var uhr: float = haupt.hud.msg_t
		aufsetzen(b)
		haupt.hud.say(still, uhr)
		for q: Dictionary in g.inhalt:
			var teile: Array = (q.teile as Array).map(func(d: Dictionary) -> Loot: return aus_daten(d))
			for l: Loot in teile: # einmal in den Baum, damit Netz und Form entstehen
				haupt.level.add_child(l)
				Loot.all.erase(l)
				l.collision_layer = 0
				l.collision_mask = 0
				l.freeze = true
				l.set_meta("im_beutel", true)
				haupt.level.remove_child(l)
			inhalt.push_back({"teile": teile, "platz": q.platz, "mass": q.mass})
		_wiegen()
		_neu()
	if (g.get("last", {}) as Dictionary).size():
		var a := aus_daten(g.last)
		a.position = haupt.p.chest.global_transform * Vector3(0, 0.6, 0.3)
		haupt.level.add_child(a)
		if not haupt.p.traglast.anhaengen(a):
			a.linear_velocity = haupt.p.vel
	if (g.hand as Dictionary).size():
		var l := aus_daten(g.hand)
		l.position = haupt.p.chest.global_transform * Vector3(0, -0.15, -0.9)
		haupt.level.add_child(l)
		l.linear_velocity = haupt.p.vel
		haupt.p.grab(l, l.size)


# --- Platz -----------------------------------------------------------------------------------------------

## Groesse in Feldern und wie viele sich stapeln. Abgeschnittenes wird gemessen, nicht nachgeschlagen.
func masse(l: Loot) -> Array:
	if _masse.has(l.id) and not l.piece and l.share > 0.95:
		return _masse[l.id]
	var g := l.mesh_i.mesh.get_aabb().size
	var s := [g.x, g.y, g.z]
	s.sort()
	return [Vector2i(maxi(1, ceili(s[2] / FELD - 0.05)), maxi(1, ceili(s[1] / FELD - 0.05))), 1]


func _belegt(ohne := {}) -> Dictionary:
	var d := {}
	for q in inhalt:
		if q == ohne:
			continue
		for x in (q.mass as Vector2i).x:
			for y in (q.mass as Vector2i).y:
				d[(q.platz as Vector2i) + Vector2i(x, y)] = true
	return d


## Freie Stelle fuer ein Teil: [Ort, Mass] oder leer. Es darf gedreht liegen.
func _stelle(g: Vector2i, belegt: Dictionary) -> Array:
	for m: Vector2i in [g, Vector2i(g.y, g.x)]:
		for y in REIHEN - m.y + 1:
			for x in SPALTEN - m.x + 1:
				var frei := true
				for i in m.x:
					for k in m.y:
						frei = frei and not belegt.has(Vector2i(x + i, y + k))
				if frei:
					return [Vector2i(x, y), m]
	return []


## Umraeumen, Grosses zuerst. false: es passt trotzdem nicht, dann bleibt alles, wie es war.
func _umraeumen(dazu: Vector2i) -> Array:
	var alt := inhalt.map(func(q: Dictionary) -> Array: return [q.platz, q.mass])
	var folge := inhalt.duplicate()
	folge.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.mass.x * a.mass.y > b.mass.x * b.mass.y)
	var belegt := {}
	var neu := []
	var teile: Array = folge + [null]
	var rang := func(q: Variant) -> int: return dazu.x * dazu.y if q == null else q.mass.x * q.mass.y
	teile.sort_custom(func(a: Variant, b: Variant) -> bool: return rang.call(a) > rang.call(b))
	for q: Variant in teile:
		var s := _stelle(dazu if q == null else q.mass, belegt)
		if s.is_empty():
			for i in inhalt.size():
				inhalt[i].platz = alt[i][0]
				inhalt[i].mass = alt[i][1]
			return []
		for x in (s[1] as Vector2i).x:
			for y in (s[1] as Vector2i).y:
				belegt[(s[0] as Vector2i) + Vector2i(x, y)] = true
		if q == null:
			neu = s
		else:
			q.platz = s[0]
			q.mass = s[1]
	return neu


func felder() -> int:
	return _belegt().size()


## Warum passt es nicht? Leer: es passt.
func hindernis(l: Loot) -> String:
	if l == null or l == beutel or l.freeze and not l.has_meta("ware") or not l.mounts.is_empty() or l.id == "verbraucht":
		return "Das lässt sich nicht einstecken"
	if l.mesh_i.mesh.get_aabb().get_longest_axis_size() > LANG:
		return "%s ist zu groß für den Beutel" % l.title
	var q := masse(l)
	if _stapel(l, q[1]).is_empty() and _stelle(q[0], _belegt()).is_empty() and _umraeumen(q[0]).is_empty():
		return "Der Beutel ist voll"
	return ""


func _stapel(l: Loot, hoechstens: int) -> Dictionary:
	if hoechstens > 1 and not l.piece:
		for q in inhalt:
			var o: Loot = q.teile[0]
			if o.id == l.id and o.title == l.title and not o.piece and (q.teile as Array).size() < hoechstens:
				return q
	return {}


# --- Einstecken und herausnehmen -------------------------------------------------------------------------

func einstecken(l: Loot) -> bool:
	if not auf:
		return false
	var warum := hindernis(l)
	if warum != "":
		haupt.hud.say(warum, 2.0)
		return false
	if haupt.p.held == l:
		haupt.p.drop()
	if haupt.hud.target == l:
		haupt.hud.target = null
	if haupt._marked == l:
		haupt._mark(l, false)
		haupt._marked = null
	if l.note != "":
		haupt.hud.found[l.id] = true
	var q := masse(l)
	var s := _stapel(l, q[1])
	if s.size():
		s.teile.push_back(l)
	else:
		var wo := _stelle(q[0], _belegt())
		if wo.is_empty():
			wo = _umraeumen(q[0])
		inhalt.push_back({"teile": [l], "platz": wo[0], "mass": wo[1]})
	_wiegen()
	# es fliegt in den Beutel und verschwindet darin
	Loot.all.erase(l)
	l.collision_layer = 0
	l.collision_mask = 0
	l.freeze = true
	l.set_meta("im_beutel", true)
	if sack and sack.is_inside_tree():
		sack.stopfen(l, _verstauen)
	else:
		_verstauen(l)
	_neu()
	return true


func _verstauen(l: Loot) -> void:
	if l.get_meta("im_beutel", false) and l.get_parent():
		l.get_parent().remove_child(l)
	l.mesh_i.scale = Vector3.ONE


## Ein Teil wieder in die Welt setzen.
func _hinaus(l: Loot, at: Vector3, v: Vector3) -> void:
	l.set_meta("im_beutel", false)
	if l.get_parent() == null:
		haupt.level.add_child(l)
	l.mesh_i.scale = Vector3.ONE
	l.visible = true
	l.freeze = false
	l.collision_layer = Player.LAYER_ITEM
	l.collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
	l.global_position = at
	l.linear_velocity = v
	l.angular_velocity = Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)
	l.sleeping = false
	l.raum_ort = Vector3.INF
	l.reset_physics_interpolation()
	if not Loot.all.has(l):
		Loot.all.push_back(l)


## Das gewaehlte Teil kommt in die Pfote.
func herausnehmen(i := wahl) -> Loot:
	if i < 0 or i >= inhalt.size():
		return null
	var q := inhalt[i]
	var l: Loot = (q.teile as Array).pop_back()
	if (q.teile as Array).is_empty():
		inhalt.remove_at(i)
	if sack:
		if sack.bewegt(): # es war noch unterwegs hinein
			sack._abbrechen()
	wahl = clampi(wahl, 0, maxi(0, inhalt.size() - 1))
	_wiegen()
	var c: Transform3D = haupt.p.chest.global_transform
	if haupt.p.held:
		haupt.p.drop()
	_hinaus(l, c * Vector3(-0.1, -0.2, -0.6), haupt.p.vel)
	haupt.p.grab(l, l.size)
	if sack and sack.visible and auf:
		sack.herausholen(l)
	_neu()
	return l


## Ein bestimmtes Teil herausgeben, ohne es in die Pfote zu nehmen (Datenmodule am Leser). null: nicht dabei
func entnehmen(id: String, at: Vector3) -> Loot:
	for q in inhalt:
		for l: Loot in q.teile:
			if l.id != id:
				continue
			if sack and sack.bewegt():
				sack._abbrechen()
			(q.teile as Array).erase(l)
			if (q.teile as Array).is_empty():
				inhalt.erase(q)
			wahl = clampi(wahl, 0, maxi(0, inhalt.size() - 1))
			_hinaus(l, at, haupt.p.vel)
			_wiegen()
			_neu()
			return l
	return null


## Alles fliegt heraus, etwa wenn es bei offenem Beutel kracht.
func ausschuetten(at: Vector3, v: Vector3) -> void:
	for q in inhalt:
		for l: Loot in q.teile:
			var d := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized()
			_hinaus(l, at + d * 0.16, v + d * randf_range(0.5, 1.6))
	inhalt.clear()
	wahl = 0
	_wiegen()
	_neu()


## Verkauft: alles entfernen, wofuer weg(l) wahr ist.
func leeren(fort: Callable) -> void:
	for q in inhalt.duplicate():
		for l: Loot in (q.teile as Array).duplicate():
			if fort.call(l):
				(q.teile as Array).erase(l)
				l.free()
		if (q.teile as Array).is_empty():
			inhalt.erase(q)
	wahl = 0
	_wiegen()
	_neu()


func _wiegen() -> void:
	if not is_instance_valid(beutel):
		return
	beutel.kg = _leer_kg + ladung() + (GESTELL_KG if gestell() else 0.0)
	beutel.mass = beutel.kg


func ladung() -> float:
	var kg := 0.0
	for q in inhalt:
		for l: Loot in q.teile:
			kg += l.kg
	return kg


# --- Auf- und absetzen -----------------------------------------------------------------------------------

func aufsetzen(l: Loot) -> void:
	if beutel == null:
		_leer_kg = l.kg
		haupt.hud.say("T: einstecken, C: öffnen", 5.0)
	beutel = l
	_hat = true
	if haupt.p.held == l:
		haupt.p.drop()
	if l.note != "":
		haupt.hud.found[l.id] = true
	auf = true
	_haengt = 0.0
	Loot.all.erase(l) # auf dem Ruecken ist er kein Ziel mehr, weder fuer die Pfoten noch fuers Netz
	l.mesh_i.material_overlay = null
	if haupt._marked == l:
		haupt._marked = null
	haupt.hud.target = null
	l.collision_layer = 0
	l.collision_mask = Player.LAYER_WORLD
	l.add_collision_exception_with(haupt.p.chest)
	l.add_collision_exception_with(haupt.p.pelvis)
	l.visible = true
	l.mesh_i.visibility_range_end = 0.0
	l.global_transform = _sitz()
	l.linear_velocity = haupt.p.vel
	l.reset_physics_interpolation()
	_neu()


func absetzen(in_die_pfote := true) -> void:
	if not auf:
		return
	auf = false
	beutel.collision_layer = Player.LAYER_ITEM
	beutel.collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
	Loot.all.push_back(beutel)
	zu()
	if in_die_pfote:
		haupt.p.grab(beutel, beutel.size)
	else:
		var b := beutel
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			if is_instance_valid(b) and not auf and haupt.p.held != b:
				b.remove_collision_exception_with(haupt.p.chest)
				b.remove_collision_exception_with(haupt.p.pelvis))
	_neu()


## Platz auf dem Ruecken: flach zwischen den Schultern, Oeffnung nach vorn.
func _sitz() -> Transform3D:
	var c: Transform3D = haupt.p.chest.global_transform
	return Transform3D(c.basis.orthonormalized() * Basis(Vector3.RIGHT, -PI * 0.5), c * haupt.p.bau.ruecken)


func _physics_process(dt: float) -> void:
	if not _angekommen:
		_angekommen = true
		_auspacken()
	_tick += 1
	if _tick % 30 == 1 and beutel == null:
		_wild = null
		for l in Loot.all:
			if l.id == BEUTEL and not l.piece:
				_wild = l
	if beutel == null:
		(haupt.p as Player).ruecken_kg = 0.0
	if _hat and not is_instance_valid(beutel): # zerstoert: was darin war, treibt jetzt dort
		beutel = null
		_hat = false
		auf = false
		zu()
		ausschuetten(_ort, Vector3.ZERO)
		return
	if beutel == null:
		return
	_ort = beutel.global_position
	(haupt.p as Player).ruecken_kg = beutel.mass * Ausruestung.packen() if auf else 0.0
	_belasten()
	if auf:
		_tragen(dt)
	else:
		if beutel.share < 0.95 and inhalt.size():
			ausschuetten(beutel.global_position, beutel.linear_velocity)
			haupt.hud.say("Der Beutel ist aufgeschnitten", 3.0)
		_ins_netz()


func _belasten() -> void:
	var a: float = (haupt.p as Player).beladen()
	var s := 0
	while a >= STUFEN[s][0]:
		s += 1
	if s > _stufe and s >= 2 and auf:
		haupt.hud.say("Der Rucksack wird schwer: langsamer, längerer Bremsweg" if s == 2 else "Der Rucksack ist sehr schwer: Rennen geht damit nicht mehr", 4.0)
	_stufe = s


## Das Bild folgt dem Koerper. Ein angeschnittener Beutel zeigt wieder sein eigenes Netz.
func _zeigen(dt: float) -> void:
	if sack == null or not sack.is_inside_tree():
		return
	var b: Loot = beutel if is_instance_valid(beutel) else (_wild if is_instance_valid(_wild) else null)
	var an := b != null and b.share > 0.95 and not b.piece and b.is_visible_in_tree()
	sack.zeigen(an)
	if b:
		b.mesh_i.visible = not an
	if not an:
		return
	var voll := float(felder()) / (SPALTEN * REIHEN) if b == beutel else 0.15
	sack.stand(auf and b == beutel, voll, b.mass / haupt.p.bau.kg if b == beutel else 0.0, offen, b.mesh_i.material_overlay)
	sack.folgen(b.get_global_transform_interpolated(), dt)
	sack.fuehren(dt)


## Feder wie beim Tragen in den Pfoten, mit Gegenkraft: Der Marder spuert jedes Kilo.
func _tragen(dt: float) -> void:
	var p: Player = haupt.p
	var ziel := _sitz()
	var err := ziel.origin - beutel.global_position
	if err.length() > 3.0: # versetzt, zum Beispiel beim Ortswechsel
		beutel.global_transform = ziel
		beutel.linear_velocity = p.vel
		beutel.reset_physics_interpolation()
		return
	_haengt = _haengt + dt if err.length() > 0.2 else 0.0 # beim kraeftigsten Tritt sind es keine 0,1 m
	if _haengt > 0.4:
		absetzen(false)
		haupt.hud.say("Der Beutel hängt fest und ist abgerutscht", 4.0)
		return
	var vr := p._vel_at(p.chest, ziel.origin) - beutel.linear_velocity
	var f := ((err * 220.0 + vr * 28.0) * beutel.mass).limit_length(900.0)
	beutel.apply_central_force(f)
	p._push_all(-f / p.bau.kg)
	var q := (ziel.basis * beutel.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	var achse := Vector3(q.x, q.y, q.z)
	var w := achse.normalized() * 2.0 * acos(clampf(q.w, -1.0, 1.0)) if achse.length() > 0.0001 else Vector3.ZERO
	beutel.angular_velocity = p.chest.angular_velocity + (w * 14.0).limit_length(12.0)


func _gestossen(staerke: float, _wo: Vector3) -> void:
	if offen and auf and inhalt.size() and staerke > 2.2:
		var n := inhalt.size()
		zu()
		ausschuetten(beutel.global_position + haupt.p.chest.global_basis.y * 0.25, haupt.p.vel)
		haupt.hud.say("Der Beutel war offen: Alles fliegt heraus" if n > 1 else "Der Beutel war offen", 4.0)


## Haelt man den Beutel ins Bergenetz, wird sein Inhalt verkauft. Flickzeug, Schiffsteile und Erinnerungen bleiben drin.
func _ins_netz() -> void:
	if haupt.level is Neubau or not Level.NET.has_point(beutel.global_position):
		if _erloes:
			haupt.hud.say("Aus dem Beutel verkauft: +%d Cr" % _erloes, 4.0)
			_erloes = 0
		return
	_netz_uhr += 1
	if _netz_uhr % 8 != 0:
		return
	for i in inhalt.size():
		var l: Loot = inhalt[i].teile[-1]
		if l.note != "" or Netz.FLICKT.has(l.id) or Hud.NEEDS.has(l.id):
			continue
		(inhalt[i].teile as Array).pop_back()
		if (inhalt[i].teile as Array).is_empty():
			inhalt.remove_at(i)
		var geld: int = haupt.netzpreis(l)
		haupt.hud.credits += geld
		_erloes += geld
		l.free()
		wahl = 0
		_wiegen()
		_neu()
		haupt.hud.say("Aus dem Beutel verkauft: +%d Cr" % _erloes, 2.0)
		return


# --- Bedienen --------------------------------------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	if haupt.bot or haupt.rig or katalog_offen():
		return
	if e is InputEventKey and e.pressed and not e.echo:
		var k: Key = (e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode else (e as InputEventKey).keycode
		if taste(k):
			get_viewport().set_input_as_handled()
	elif offen and e is InputEventMouseButton and e.pressed and Maus.modus == Input.MOUSE_MODE_CAPTURED:
		match (e as InputEventMouseButton).button_index:
			MOUSE_BUTTON_WHEEL_UP:
				waehlen(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				waehlen(1)
			MOUSE_BUTTON_LEFT:
				herausnehmen()
			_:
				return
		get_viewport().set_input_as_handled()


func katalog_offen() -> bool:
	return haupt.katalog.offen or haupt.zentrale != null and haupt.zentrale.offen


func waehlen(d: int) -> void:
	if inhalt.size():
		wahl = posmod(wahl + d, inhalt.size())
		_neu()


## Das Ziel kann im selben Bild zerschnitten worden sein.
func _heil(x: Variant) -> Loot:
	return x as Loot if is_instance_valid(x) and x is Loot else null


## Zu gross fuer den Beutel: aussen ans Tragegestell. Unbezahlte Ware nicht, sonst uebersieht sie die Kasse.
func _ans_gestell(l: Loot) -> bool:
	if not gestell() or l.has_meta("ware") or l.mesh_i.mesh.get_aabb().get_longest_axis_size() <= LANG:
		return false
	var warum: String = haupt.p.traglast.hindernis(l)
	if warum != "":
		haupt.hud.say(warum, 2.5)
	elif haupt.p.traglast.anhaengen(l):
		haupt.hud.say("%s hängt am Gestell. T nimmt es wieder ab" % l.title, 3.0)
	return true


## Leere Pfoten und nichts zum Einstecken im Blick: Das Modul kommt vom Gestell in die Pfoten.
func _vom_gestell(ziel: Loot) -> bool:
	var l := _heil(haupt.p.traglast.teil)
	if l == null or ziel and ziel != l:
		return false
	haupt.p.traglast.abnehmen()
	haupt.p.grab(l, l.size)
	return true


func taste(k: Key) -> bool:
	match k:
		KEY_T:
			var hand := _heil(haupt.p.held)
			var ziel := hand if hand else _heil(haupt.hud.target)
			if seesaecke.von(ziel):
				seesaecke.taste()
				return true
			if hand and hand.id != BEUTEL and _ans_gestell(hand):
				return true
			if hand == null and _vom_gestell(ziel):
				return true
			if ziel and ziel.id == BEUTEL and not ziel.piece and not auf:
				aufsetzen(ziel)
			elif not auf:
				haupt.hud.say("Kein Beutel auf dem Rücken" if beutel else "Du hast noch keinen Beutel. Im Crewtrakt hängt einer am Haken", 3.0)
			elif ziel and (hand or not ziel.freeze or ziel.has_meta("ware")):
				einstecken(ziel)
			else:
				absetzen()
			return true
		KEY_C:
			if offen:
				zu()
			elif auf:
				oeffnen()
			else:
				haupt.hud.say("Kein Beutel auf dem Rücken", 2.0)
			return true
	return false


func oeffnen() -> void:
	offen = true
	wahl = clampi(wahl, 0, maxi(0, inhalt.size() - 1))
	_auslegen()


func zu() -> void:
	offen = false
	if _auslage:
		_auslage.queue_free()
		_auslage = null


func _neu() -> void:
	if offen:
		_auslegen()


# --- Auslage vor der Kamera ------------------------------------------------------------------------------

func _auslegen() -> void:
	if _auslage:
		_auslage.queue_free()
	_auslage = Node3D.new()
	_auslage.position = Vector3(0.0, -0.17, -0.72)
	_auslage.rotation_degrees.x = -14.0
	haupt.cam.add_child(_auslage)
	var breit := Vector2(SPALTEN, REIHEN) * ZELLE
	var tuch := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = breit + Vector2.ONE * 0.03
	tuch.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.09, 0.2, 0.29, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tuch.material_override = m
	tuch.position.z = -0.045
	_auslage.add_child(tuch)
	var belegt := _belegt()
	for x in SPALTEN:
		for y in REIHEN:
			if not belegt.has(Vector2i(x, y)):
				_kachel(Vector2i(x, y), Vector2i.ONE, Color(1, 1, 1, 0.07))
	for i in inhalt.size():
		_kachel(inhalt[i].platz, inhalt[i].mass, Color(0.4, 0.95, 0.85, 0.42) if i == wahl else Color(1, 1, 1, 0.16))
		_stueck(inhalt[i], i == wahl)
	var licht := OmniLight3D.new()
	licht.omni_range = 0.9
	licht.light_energy = 0.9
	licht.light_color = Color(1.0, 0.95, 0.88)
	licht.position = Vector3(0.1, 0.25, 0.4)
	_auslage.add_child(licht)


func _mitte(platz: Vector2i, mass: Vector2i) -> Vector3:
	return Vector3((platz.x + mass.x * 0.5 - SPALTEN * 0.5) * ZELLE, (REIHEN * 0.5 - platz.y - mass.y * 0.5) * ZELLE, 0)


func _kachel(platz: Vector2i, mass: Vector2i, c: Color) -> void:
	var k := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(mass) * ZELLE - Vector2.ONE * 0.006
	k.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.render_priority = 1
	k.material_override = m
	k.position = _mitte(platz, mass) + Vector3(0, 0, -0.043)
	_auslage.add_child(k)


## Das Teil selbst, so gross wie sein Feld, die flache Seite nach vorn.
func _stueck(q: Dictionary, an: bool) -> void:
	var l: Loot = q.teile[0]
	var b := l.mesh_i.mesh.get_aabb()
	var n := MeshInstance3D.new()
	n.mesh = l.mesh_i.mesh
	n.material_override = l.mesh_i.material_override
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dreh := Basis.IDENTITY
	if b.size.z > b.size.y * 1.6 and b.size.y <= b.size.x:
		dreh = Basis(Vector3.RIGHT, PI * 0.5) # liegt sonst auf der Kante
	elif b.size.z > b.size.x * 1.6 and b.size.x < b.size.y:
		dreh = Basis(Vector3.UP, PI * 0.5)
	var g := (Transform3D(dreh, Vector3.ZERO) * b).size
	var platz := Vector2(q.mass) * ZELLE * (0.86 if an else 0.72)
	if (g.x > g.y) != (platz.x > platz.y) and absf(platz.x - platz.y) > 0.01:
		dreh = Basis(Vector3.BACK, PI * 0.5) * dreh
		g = Vector3(g.y, g.x, g.z)
	var s := minf(minf(platz.x / maxf(g.x, 0.001), platz.y / maxf(g.y, 0.001)), 0.075 / maxf(g.z, 0.001))
	var kipp := Basis.from_euler(Vector3(0.3, -0.4, 0)) * dreh
	n.transform = Transform3D(kipp.scaled(Vector3.ONE * s), _mitte(q.platz, q.mass) - kipp * b.get_center() * s)
	_auslage.add_child(n)


func _process(dt: float) -> void:
	_zeigen(dt)
	_bild.visible = haupt.hud.visible
	if _bild.visible and _tick % 2 == 0:
		_bild.queue_redraw()


func _wort(at: Vector2, t: String, s: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	_bild.draw_string_outline(_f, at, t, al, w, s, 5, Color(0, 0, 0, 0.55))
	_bild.draw_string(_f, at, t, al, w, s, c)


func _kg(v: float) -> String:
	return ("%.1f kg" % v).replace(".", ",")


func _malen() -> void:
	var gr := _bild.size
	var teal := Color(0.5, 0.95, 0.88)
	var matt := Color(0.75, 0.82, 0.84)
	if haupt.rig:
		return
	var hand := _heil(haupt.p.held)
	var ziel := hand if hand else _heil(haupt.hud.target)
	if beutel and is_instance_valid(beutel):
		if auf:
			var last: float = (haupt.p as Player).beladen()
			var c: Color = [matt, Color(0.95, 0.88, 0.6), Color(1.0, 0.68, 0.36), Color(1.0, 0.45, 0.35)][_stufe]
			var langsamer := roundi(100.0 - 100.0 / (1.0 + 0.45 * last))
			_wort(Vector2(134, gr.y - 38), "Rucksack: %d von %d Feldern, %s, %s%s" % [felder(), SPALTEN * REIHEN, _kg(beutel.kg), STUFEN[_stufe][1], ", %d %% langsamer" % langsamer if langsamer >= 3 else ""], 14, c)
		elif haupt.p.held != beutel:
			_marke(gr)
	if offen:
		if inhalt.is_empty():
			_wort(Vector2(0, gr.y - 122), "Der Beutel ist leer", 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, gr.x)
			_wort(Vector2(0, gr.y - 100), "C: schließen", 14, matt, HORIZONTAL_ALIGNMENT_CENTER, gr.x)
			return
		var q := inhalt[wahl]
		var l: Loot = q.teile[0]
		var n := (q.teile as Array).size()
		_wort(Vector2(0, gr.y - 122), l.title + (" x %d" % n if n > 1 else ""), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, gr.x)
		_wort(Vector2(0, gr.y - 100), "%s   %d Cr" % [("%.2f kg" % (l.kg * n)).replace(".", ","), l.value * n], 14, matt, HORIZONTAL_ALIGNMENT_CENTER, gr.x)
		_wort(Vector2(0, gr.y - 78), "Mausrad: wählen   Linksklick: herausnehmen   C: schließen", 14, teal, HORIZONTAL_ALIGNMENT_CENTER, gr.x)
		return
	if ziel == null or haupt.p.grip:
		return
	var t := ""
	if ziel.id == BEUTEL and not ziel.piece:
		t = "T: aufsetzen"
	elif auf and (not ziel.freeze or ziel.has_meta("ware")) and ziel.mounts.is_empty() and ziel.mesh_i.mesh.get_aabb().get_longest_axis_size() <= LANG:
		t = "T: einstecken"
	if t != "":
		_wort(Vector2(0, gr.y * 0.5 + 164), t, 15, teal, HORIZONTAL_ALIGNMENT_CENTER, gr.x)


## Wer ihn liegen laesst, findet ihn wieder.
func _marke(gr: Vector2) -> void:
	var c := get_viewport().get_camera_3d()
	var weit: float = haupt.p.com.distance_to(beutel.global_position)
	if c == null or weit < 2.5 or c.is_position_behind(beutel.global_position):
		return
	var at := c.unproject_position(beutel.global_position)
	if Rect2(Vector2.ZERO, gr).grow(-30).has_point(at):
		_bild.draw_arc(at, 7, 0, TAU, 20, Color(0.45, 0.75, 1.0, 0.9), 1.5, true)
		_wort(at + Vector2(14, 5), "Dein Beutel, %d m" % roundi(weit), 13, Color(0.7, 0.87, 1.0))


func _exit_tree() -> void:
	if _angekommen:
		packen()
	for q in inhalt: # was im Beutel steckt, haengt nicht im Szenenbaum
		for l: Loot in q.teile:
			if is_instance_valid(l) and l.get_parent() == null:
				l.free()
	inhalt.clear()

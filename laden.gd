extends Node3D
## Offenes Warenhaus auf einem Haendlerschiff. Regeln in KONZEPT_HANDEL.md, Preise in data/handel.json, Ware im Bauplan ("ware").
## - Alles Ausgestellte ist echt. Man nimmt es aus dem Regal, traegt es herum oder steckt es ein. Zurueckgelegt ist zurueckgelegt.
## - Die Kasse zeigt, was man bei sich hat. B bezahlt.
## - Wer ohne Bezahlen geht, laesst anschreiben. Ab einer Grenze verkauft der Laden nichts mehr, bis das Buch leer ist.
## - Auf der Schwingwaage verkauft man. Sie misst die Masse, der Bildschirm begruendet den Preis.

const Bildschirm := preload("res://bildschirm.gd")
const GLAS_KASSE := [Vector3(0, 0.16, -0.31), 0.0, Vector2(0.52, 0.30)]
const Wert := preload("res://wert.gd")
const Markt := preload("res://markt.gd")
const Post := preload("res://post.gd")
const Auftrag := preload("res://auftrag.gd")
const AUFRUESTUNG := {"au_tragegestell": "tragegestell", "au_duesenpatrone": "duesenvorrat", "au_schneidkopf": "schneidtiefe"} ## Modell -> Name in player/ausruestung.gd
const AUFFUELLEN := 720.0             ## so viele Sekunden bleibt ein verkaufter Platz leer
const HOLT := 0.45                   ## naeher am alten Platz gilt als zurueckgelegt

static var buch := {}                ## Haendler -> {bar, gut, schulden, satt, zeit, weg}: gilt bis zum Beenden des Spiels

var haupt: Node
var schiff := ""
var _weg := {}                       ## Platz im Bauplan -> Zeit des Verkaufs
var _verlassen := false
var level: Level
var daten := {}
var art := {}                        ## Zeile des Haendlers aus handel.json
var kasse: Netz.Geraet
var waage: Netz.Geraet
var ware: Array[Loot] = []
var barschaft := 0
var gutschrift := 0
var schulden := 0
var satt := {}                       ## Warengruppe -> verkaufte Stueck, sinkt mit der Zeit
var aufgelegt: Loot
var angebot := {}                    ## {preis, zeilen, sorten}
var _werte := {}                     ## Modell -> [Wert, kg, Gruppe, Name]
var _schirm: Node
var _glas: MeshInstance3D
var _bild: Control
var _norm: SystemFont
var _fett: SystemFont
var _ruettelt := 0.0
var _draussen := 0.0
var _tick := 0
var _alt := ""


func _ready() -> void:
	level = haupt.level
	daten = Wert.daten()
	_werte = Wert.tabelle()
	schiff = (level as Werft).schiff
	art = daten.haendler.get(schiff, daten.haendler.kontor)
	barschaft = int(art.kasse)
	Markt.einfrieren(schiff) # Preise aendern sich nicht, waehrend man davorsteht
	_erinnern()
	var l: Dictionary = level.plan.d.laden
	kasse = level.netz.geraete.get(l.kasse)
	waage = level.netz.geraete.get(l.waage)
	_auslegen()
	_schirm_bauen()
	_aussenlicht()
	(haupt.p as Player).grabbed.connect(_gegriffen)


func _schrift(dicke: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Bahnschrift", "DIN Alternate", "Arial"])
	f.font_weight = dicke
	return f


# --- Auslage ---------------------------------------------------------------------------------------------

func preis(id: String) -> int:
	return Wert.kaufpreis(id, schiff)


## Gebrauchtes ist billiger, bringt beim Wiederverkauf aber auch nur den kleineren Wert.
func preis_von(l: Loot) -> int:
	return ceili(preis(l.id) * float(l.get_meta("zu", 1.0)))


func _auslegen() -> void:
	_norm = _schrift(400)
	_fett = _schrift(700)
	var liste: Array = level.plan.d.get("ware", [])
	for nr in liste.size():
		var q: Dictionary = liste[nr]
		if _weg.has(nr) or not _im_angebot(q.id):
			continue
		if not level.has_mesh(q.id) or not _werte.has(q.id):
			push_warning("Ware ohne Modell oder Wert: " + q.id)
			continue
		var w: Array = _werte[q.id]
		var zu: float = q.get("zu", 1.0)
		var l := Loot.make(q.id, (q.t if q.t != "" else w[3]) + (", gebraucht" if zu < 1.0 else ""), w[1], roundi(float(w[0]) * zu))
		l.set_meta("zu", zu)
		l.is_module = w[2] == "modul"
		l.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(q.w)) * Basis.from_euler(Vector3(deg_to_rad(q.get("kipp", 0.0)), 0, 0)), level.plan.v(q.p))
		l.set_meta("ware", l.transform)
		l.set_meta("platz", nr)
		level.add_child(l)
		l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		l.freeze = true
		ware.push_back(l)
		if q.has("tag"):
			_schildchen(level.plan.v(q.tag), float(q.tw), "%d Cr" % preis_von(l), 0.05 if q.art == "klein" else 0.075)


## Aufruestungen: jede nur einmal, und erst, wenn sie im Spiel etwas bewirkt (handel.json, "wirkt").
func _im_angebot(id: String) -> bool:
	return not AUFRUESTUNG.has(id) or not Ausruestung.hat.has(AUFRUESTUNG[id]) and AUFRUESTUNG[id] in daten.wirkt


func _schildchen(at: Vector3, w: float, t: String, hoch: float) -> void:
	var n := Label3D.new()
	n.text = t
	n.font = _fett
	n.font_size = 48
	n.pixel_size = hoch / 48.0
	n.outline_size = 0
	n.modulate = Color("2a1d12")
	n.double_sided = false
	n.no_depth_test = false
	n.visibility_range_end = 9.0
	n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(w) + PI), at)
	var k := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(hoch * (0.62 * t.length() + 0.6), hoch * 1.5)
	k.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("e9d9a8")
	m.roughness = 0.9
	k.material_override = m
	k.position.z = -0.004
	k.visibility_range_end = 9.0
	n.add_child(k)
	add_child(n)


## Wer Ware anfasst, nimmt sie vom Platz.
func _gegriffen(it: RigidBody3D) -> void:
	if it is Loot and (it.has_meta("ware") or it == aufgelegt):
		it.freeze = false
		it.sleeping = false
		if it == aufgelegt:
			aufgelegt = null
			angebot = {}


## Alles Unbezahlte, was nicht mehr an seinem Platz liegt.
func zettel() -> Array[Loot]:
	var out: Array[Loot] = []
	for l in ware:
		if is_instance_valid(l) and l.has_meta("ware") and (not l.freeze or l.get_meta("im_beutel", false)):
			out.push_back(l)
	return out


func summe(z: Array[Loot]) -> int:
	var s := 0
	for l in z:
		s += preis_von(l)
	return s


const GRUPPEN := {"modul": "Module", "persoenlich": "Persönliches", "elektronik": "Elektronik", "komponente": "Bauteile", "nahrung": "Vorräte", "schrott": "Schrott", "mechanik": "Mechanik", "container": "Container"}


func gesucht() -> Array:
	return (art.kauft as Dictionary).keys().map(func(g: String) -> String: return GRUPPEN.get(g, g))


## Verschiedene Waren mit Preis, teure zuerst.
func auszug(n: int) -> Array:
	var da := {}
	for l in ware:
		if is_instance_valid(l) and l.has_meta("ware"):
			da[l.title] = preis_von(l)
	var q := da.keys().map(func(t: String) -> Array: return [t, da[t]])
	q.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return q.slice(0, n)


func werbung() -> Array:
	var l: Dictionary = level.plan.d.laden
	return [l.firma, l.spruch, _bootszeile()] + [Auftrag.kurz(schiff)].filter(func(t: String) -> bool: return t != "") + Post.laufschrift(schiff) + Markt.schlagzeilen(2).map(func(m: Dictionary) -> String: return m.text)


## Wohin das Boot dieses Haendlers als Naechstes faehrt und was er deshalb besser bezahlt
func _bootszeile() -> String:
	var g: Array = Markt.daten().haendler[schiff].gueter.keys().filter(func(x: String) -> bool: return Markt.an(schiff, x) > 1.05)
	g.sort_custom(func(x: String, y: String) -> bool: return Markt.an(schiff, x) > Markt.an(schiff, y))
	var wo: String = Markt.ziele()[Markt.fuer(schiff)].name
	return "Nächste Fahrt: %s%s" % [wo, "" if g.is_empty() else ". Gesucht: " + ", ".join(PackedStringArray(g.map(func(x: String) -> String: return GRUPPEN.get(x, x))))]


## Strahler ueber den Schildern an der Bordwand. Sie leuchten, solange die Kasse Strom hat: Dann ist offen.
var _strahler: Array[SpotLight3D] = []


func _aussenlicht() -> void:
	for q: Dictionary in level.plan.d.dinge:
		if q.id != "hl_grosses_schild":
			continue
		var o := SpotLight3D.new()
		var b := Basis(Vector3.UP, deg_to_rad(q.w))
		var at: Vector3 = level.plan.v(q.p)
		o.position = at - b.z * 4.2 + Vector3(0, 1.6, 0)
		o.light_color = Color(1.0, 0.86, 0.62)
		o.spot_range = 12.0
		o.spot_angle = 58.0
		o.spot_attenuation = 0.8
		add_child(o)
		o.look_at(at + Vector3(0, -2.6, 0))
		_strahler.push_back(o)


# --- Gedaechtnis -----------------------------------------------------------------------------------------

func _erinnern() -> void:
	if not buch.has(schiff):
		return
	var b: Dictionary = buch[schiff]
	var her := (Time.get_ticks_msec() - int(b.zeit)) / 1000.0
	barschaft = roundi(lerpf(float(b.bar), float(art.kasse), 1.0 - exp(-her / AUFFUELLEN))) # die Kasse gleicht sich wieder aus
	gutschrift = b.gut
	schulden = b.schulden
	for g: String in b.satt:
		satt[g] = float(b.satt[g]) * exp(-0.29 * her / float(daten.erholt_s))
	for nr: int in b.weg:
		if Time.get_ticks_msec() - int(b.weg[nr]) < AUFFUELLEN * 1000.0:
			_weg[nr] = b.weg[nr]


func _merken() -> void:
	buch[schiff] = {"bar": barschaft, "gut": gutschrift, "schulden": schulden, "satt": satt.duplicate(), "zeit": Time.get_ticks_msec(), "weg": _weg.duplicate()}


## Der Ort wechselt: Was man unbezahlt bei sich hat, steht im Buch.
func verlassen() -> void:
	if _verlassen:
		return
	_verlassen = true
	var mit: Array[Loot] = []
	for l in zettel():
		if l == haupt.p.held or l.get_meta("im_beutel", false):
			mit.push_back(l)
	if mit.size():
		_anschreiben(mit)
	_merken()


# --- Verkaufen -------------------------------------------------------------------------------------------

func gruppe(l: Loot) -> String:
	return Wert.gruppe(l.id, l.is_module)


## Was zahlt der Laden dafuer, und warum? [Betrag, Zeilen]
func schaetzen(l: Loot, schon := {}) -> Array:
	var g := gruppe(l)
	var neu: float = float(_werte[l.id][0]) if _werte.has(l.id) else float(l.value)
	var zeilen := [["Grundwert", "%d Cr" % roundi(neu)]]
	var v := float(l.value)
	if v < neu * 0.98:
		var warum := "leer" if l.share > 0.95 and l.kg < float(_werte[l.id][1]) * 0.9 else ("beschädigt" if l.share > 0.75 else "nur ein Stück")
		zeilen.push_back(["Zustand: " + warum, "x %.2f" % (v / maxf(neu, 1.0))])
	var f := float(daten.ankauf)
	zeilen.push_back(["Ankauf", "x %.2f" % f])
	var will: float = art.kauft.get(g, art.sonst)
	if absf(will - 1.0) > 0.01:
		zeilen.push_back(["Das sucht er" if will > 1.0 else "Das braucht er kaum", "x %.2f" % will])
	var m := Markt.an(schiff, g)
	if absf(m - 1.0) > 0.015:
		zeilen.push_back(["%s: %s" % [Markt.ziele()[Markt.fuer(schiff)].name, "knapp" if m > 1.0 else "genug da"], "x %.2f" % m])
	if Ausruestung.ankauf() > 1.0:
		zeilen.push_back(["Richtig angefunkt", "x %.2f" % Ausruestung.ankauf()])
	m *= Ausruestung.ankauf()
	var n: float = float(satt.get(g, 0.0)) + float(schon.get(g, 0))
	if n > 0.5:
		zeilen.push_back(["Davon hat er schon %d" % roundi(n), "x %.2f" % pow(float(daten.satt), n)])
	return [maxi(1, roundi(v * f * will * m * pow(float(daten.satt), n))), zeilen]


func _verkaeuflich(l: Loot) -> bool:
	return Wert.verkaeuflich(l)


func _auflegen(l: Loot) -> void:
	aufgelegt = l
	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	_ruettelt = 1.6
	angebot = {}


func _anbieten() -> void:
	var r: Node = haupt.rucksack
	if aufgelegt == r.beutel: # ein ganzer Beutel auf einmal
		var schon := {}
		var geld := 0
		var n := 0
		var teile := []
		for q: Dictionary in r.inhalt:
			for l: Loot in q.teile:
				if _verkaeuflich(l) and not Netz.FLICKT.has(l.id):
					var wert: int = schaetzen(l, schon)[0]
					geld += wert
					teile.push_back([gruppe(l), l.id, wert])
					schon[gruppe(l)] = int(schon.get(gruppe(l), 0)) + 1
					n += 1
		angebot = {"preis": geld, "zeilen": [["%d Teile aus dem Beutel" % n, "%d Cr" % geld]], "titel": "Beutelinhalt", "schon": schon, "teile": teile}
		_auftrag_dazu()
		return
	var q := schaetzen(aufgelegt)
	angebot = {"preis": q[0], "zeilen": q[1], "titel": aufgelegt.title, "schon": {gruppe(aufgelegt): 1}, "teile": [[gruppe(aufgelegt), aufgelegt.id, q[0]]]}
	_auftrag_dazu()


## Hilft das dem offenen Auftrag? Der Zuschlag kommt mit dem letzten Stueck, dann steht er mit im Preis.
func _auftrag_dazu() -> void:
	var a := Auftrag.offen(schiff)
	var v := Auftrag.vorschau(schiff, angebot.teile)
	if v.zaehlt == 0:
		if v.fremd > 0:
			angebot.zeilen.push_back(["Zählt nicht für den Auftrag", "von hier gekauft"])
		return
	var da := int(a.da) + int(v.zaehlt)
	angebot.zeilen.push_back(["Auftrag erfüllt, Zuschlag" if v.voll else "Auftrag: dann %d von %d da" % [da, a.n], "+%d Cr" % v.plus if v.voll else "Zuschlag am Ende"])
	if v.voll:
		angebot.preis += v.plus


func _annehmen() -> void:
	var geld: int = angebot.preis
	for g: String in angebot.schon:
		satt[g] = float(satt.get(g, 0.0)) + float(angebot.schon[g])
		Markt.geliefert(schiff, g, int(angebot.schon[g]))
	var t := ""
	if Auftrag.liefern(schiff, angebot.teile) > 0:
		t = "Auftrag erfüllt, im Buch darfst du jetzt bis %d Cr. " % _grenze()
	if schulden > 0:
		var ab := mini(schulden, geld)
		schulden -= ab
		geld -= ab
		t += "%d Cr aus dem Buch gestrichen. " % ab
	var bar := mini(geld, barschaft)
	barschaft -= bar
	haupt.hud.credits += bar
	var rest := geld - bar
	if rest > 0: # die Kasse ist leer: Der Rest zaehlt beim Einkauf, und zwar etwas mehr
		var gut := roundi(rest * float(daten.gutschrift))
		gutschrift += gut
		t += "+%d Cr bar, %d Cr als Gutschrift" % [bar, gut]
	else:
		t += "+%d Cr" % bar
	haupt.hud.say(t, 6.0 if t.begins_with("Auftrag") else 4.0)
	var r: Node = haupt.rucksack
	if aufgelegt == r.beutel:
		r.leeren(func(l: Loot) -> bool: return _verkaeuflich(l) and not Netz.FLICKT.has(l.id))
		aufgelegt.freeze = false
	else:
		var l := aufgelegt
		var tw := l.create_tween()
		tw.tween_property(l.mesh_i, "scale", Vector3.ONE * 0.01, 0.3)
		tw.tween_callback(l.queue_free)
	aufgelegt = null
	angebot = {}


# --- Bezahlen --------------------------------------------------------------------------------------------

## So viel darf im Buch stehen. Wer Auftraege erfuellt, darf mehr.
func _grenze() -> int:
	return int(daten.kredit) + Auftrag.kredit(schiff)


## Taste B an Kasse oder Waage.
func bedienen(g: Netz.Geraet) -> void:
	if not g.laeuft:
		haupt.hud.say("%s ist aus: %s" % [g.titel, g.grund])
		return
	if angebot.size() and aufgelegt and is_instance_valid(aufgelegt):
		if angebot.preis > 0:
			_annehmen()
		return
	if g == waage:
		haupt.hud.say("Leg etwas in den Korb, dann nennt die Waage einen Preis", 3.0)
		return
	var z := zettel()
	if z.is_empty():
		if schulden > 0 and haupt.hud.credits > 0:
			var ab := mini(schulden, haupt.hud.credits)
			haupt.hud.credits -= ab
			schulden -= ab
			haupt.hud.say("%d Cr aus dem Buch gestrichen%s" % [ab, "" if schulden else ", das Buch ist leer"], 4.0)
		else:
			haupt.hud.say("Nimm etwas aus dem Regal und komm wieder her", 3.0)
		return
	if schulden > _grenze():
		haupt.hud.say("Erst das Buch: Es stehen noch %d Cr offen" % schulden, 4.0)
		return
	var s := summe(z)
	if s > haupt.hud.credits + gutschrift:
		haupt.hud.say("Es fehlen %d Cr. Leg etwas zurück oder verkauf etwas auf der Waage" % (s - haupt.hud.credits - gutschrift), 5.0)
		return
	var gut := mini(gutschrift, s)
	gutschrift -= gut
	haupt.hud.credits -= s - gut
	barschaft += s - gut
	for l in z:
		_gehoert_dir(l)
		Auftrag.gekauft(schiff, l.id)
	var eingebaut := false
	for l in z:
		if not AUFRUESTUNG.has(l.id):
			continue
		eingebaut = true
		if l.id == "au_tragegestell":
			haupt.rucksack.gestell_nehmen(l)
			continue
		Ausruestung.nimm(AUFRUESTUNG[l.id])
		haupt.hud.say("%s eingebaut" % Ausruestung.ALLES[AUFRUESTUNG[l.id]], 5.0)
		if l.get_meta("im_beutel", false):
			haupt.rucksack.leeren(func(x: Loot) -> bool: return x == l)
		else:
			if haupt.p.held == l:
				haupt.p.drop()
			l.queue_free()
	if eingebaut:
		return
	haupt.hud.say("Bezahlt: %d Cr%s" % [s, ", davon %d Cr Gutschrift" % gut if gut else ""], 4.0)


func _gehoert_dir(l: Loot) -> void:
	_weg[int(l.get_meta("platz", -1))] = Time.get_ticks_msec()
	l.remove_meta("ware")
	ware.erase(l)


## Ohne Bezahlen gegangen: Es steht im Buch.
func _anschreiben(z: Array[Loot]) -> void:
	var s := summe(z)
	schulden += s
	for l in z:
		_gehoert_dir(l)
		Auftrag.gekauft(schiff, l.id)
	haupt.hud.say("Angeschrieben: %d Cr. Im Buch stehen %d Cr" % [s, schulden], 6.0)


# --- Laufend ---------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_tick += 1
	if aufgelegt and is_instance_valid(aufgelegt) and _ruettelt > 0.0:
		_ruettelt -= dt
		# Schweres schwingt langsam, Leichtes schnell: so misst man Masse ohne Schwerkraft
		var hz := clampf(9.0 / sqrt(maxf(aufgelegt.kg, 0.2)), 1.2, 11.0)
		aufgelegt.mesh_i.position = Vector3(sin(_ruettelt * TAU * hz) * 0.035 * clampf(_ruettelt, 0.0, 1.0), 0, 0)
		if _ruettelt <= 0.0:
			aufgelegt.mesh_i.position = Vector3.ZERO
			_anbieten()
	if _tick % 10 != 0:
		return
	for g: String in satt:
		satt[g] = maxf(0.0, float(satt[g]) - float(satt[g]) * 0.29 * (dt * 10.0) / float(daten.erholt_s))
	_zuruecklegen()
	_waage_pruefen()
	_gehen(dt * 10.0)
	_zeigen()


## Losgelassen nahe am alten Platz: Es haengt wieder im Regal.
func _zuruecklegen() -> void:
	for l in ware:
		if not is_instance_valid(l) or l.freeze or l == haupt.p.held or l.get_meta("im_beutel", false):
			continue
		var x: Transform3D = l.get_meta("ware")
		if l.position.distance_to(x.origin) < HOLT and l.linear_velocity.length() < 1.2:
			l.linear_velocity = Vector3.ZERO
			l.angular_velocity = Vector3.ZERO
			l.freeze = true
			l.create_tween().tween_property(l, "transform", x, 0.2)


func _waage_pruefen() -> void:
	if waage == null or not Netz.heil(waage.node) or not waage.laeuft:
		return
	if aufgelegt and is_instance_valid(aufgelegt):
		return
	aufgelegt = null
	var x: Transform3D = waage.node.global_transform.affine_inverse()
	for l in Loot.all:
		if l.freeze or l == haupt.p.held or not l.mounts.is_empty():
			continue
		var at := x * l.global_position
		if at.abs().x < 0.6 and at.abs().y < 0.6 and at.z > -0.95 and at.z < 0.55 and (_verkaeuflich(l) or l == haupt.rucksack.beutel and haupt.rucksack.inhalt.size()):
			_auflegen(l)
			return


func _gehen(dt: float) -> void:
	var z := zettel()
	var mit: Array[Loot] = []
	for l in z:
		if l == haupt.p.held or l.get_meta("im_beutel", false):
			mit.push_back(l)
	var hier: AABB = level.ship_box
	_draussen = _draussen + dt if mit.size() and not hier.has_point(haupt.p.com) else 0.0
	if _draussen > 1.0:
		_draussen = 0.0
		_anschreiben(mit)


# --- Bildschirm der Kasse --------------------------------------------------------------------------------

func _schirm_bauen() -> void:
	if kasse == null or not is_instance_valid(kasse.node):
		return
	_schirm = Bildschirm.new()
	_schirm.haupt = haupt
	add_child(_schirm)
	var m := Pruefschiff._netzkoerper(kasse.node)
	_glas = _schirm.scheibe(m, GLAS_KASSE)
	_schirm.bild.size = Vector2i(832, 480)
	_bild = Control.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.draw.connect(_malen)
	_schirm.bild.add_child(_bild)
	_schirm.frisch = 4


func _zeigen() -> void:
	for o in _strahler:
		o.light_energy = 6.0 if kasse and kasse.laeuft else 0.0
	if _glas == null or not is_instance_valid(_glas):
		return
	_glas.visible = Netz.heil(kasse.node)
	(_glas.material_override as ShaderMaterial).set_shader_parameter("an", 1.0 if kasse.laeuft else 0.0)
	var jetzt := "%s %d %d %d %s" % [zettel().map(func(l: Loot) -> String: return l.id), haupt.hud.credits, gutschrift, schulden, angebot] + Auftrag.kurz(schiff)
	if aufgelegt and _ruettelt > 0.0:
		jetzt += "wiegt"
	if jetzt != _alt:
		_alt = jetzt
		_bild.queue_redraw()
		_schirm.frisch = 4


func _wort(at: Vector2, t: String, z: int, c: Color, f: Font = null, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_bild.draw_string(f if f else _norm, at, t, al, w, z, c)


func _malen() -> void:
	var ink := Color("e9d9a8")
	var matt := Color("a59468")
	var gut := Color("9ed39a")
	var warn := Color("ff7a4a")
	var gr := _bild.size
	_bild.draw_rect(Rect2(Vector2.ZERO, gr), Color("171a17"))
	var l: Dictionary = level.plan.d.laden
	var links := 40.0
	var breit := gr.x - 80.0
	if aufgelegt and is_instance_valid(aufgelegt):
		if _ruettelt > 0.0:
			_wort(Vector2(links, 240), "Die Waage schwingt ...", 44, ink, _fett)
			return
		_wort(Vector2(links, 66), "Ankauf: " + angebot.titel, 38, ink, _fett, breit)
		var y := 122.0
		for q: Array in (angebot.zeilen as Array).slice(0, 8):
			_wort(Vector2(links, y), q[0], 30, matt, null, breit * 0.7)
			_wort(Vector2(links, y), q[1], 30, ink, null, breit, HORIZONTAL_ALIGNMENT_RIGHT)
			y += minf(40.0, 250.0 / maxf(1.0, (angebot.zeilen as Array).size()))
		_bild.draw_line(Vector2(links, 372), Vector2(gr.x - 40, 372), matt, 2.0)
		_wort(Vector2(links, 416), "Du bekommst", 34, ink, _fett)
		_wort(Vector2(links, 416), "%d Cr" % angebot.preis, 40, gut, _fett, breit, HORIZONTAL_ALIGNMENT_RIGHT)
		_wort(Vector2(links, 456), "B: annehmen. Sonst nimm es wieder heraus", 26, matt)
		return
	var z := zettel()
	if z.is_empty():
		_wort(Vector2(links, 140), l.firma, 78, ink, _fett, breit)
		_wort(Vector2(links, 196), l.spruch, 32, matt, null, breit)
		_wort(Vector2(links, 252), Auftrag.kurz(schiff), 28, gut, _fett, breit)
		var y := 300.0
		if schulden:
			_wort(Vector2(links, y), "Im Buch stehen %d Cr" % schulden, 32, warn)
			y += 44
		if gutschrift:
			_wort(Vector2(links, y), "Deine Gutschrift: %d Cr" % gutschrift, 32, gut)
			y += 44
		_wort(Vector2(links, 396), _bootszeile(), 26, ink, null, breit)
		_wort(Vector2(links, 440), "Nimm, was du brauchst, und komm damit her", 28, matt)
		return
	var s := summe(z)
	_wort(Vector2(links, 66), "Dein Einkauf", 38, ink, _fett)
	var y := 118.0
	for k in mini(z.size(), 6):
		if k == 5 and z.size() > 6:
			_wort(Vector2(links, y), "und %d weitere" % (z.size() - 5), 28, matt)
			break
		_wort(Vector2(links, y), z[k].title, 28, matt, null, breit * 0.75)
		_wort(Vector2(links, y), "%d Cr" % preis_von(z[k]), 28, ink, null, breit, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 38
	_bild.draw_line(Vector2(links, 346), Vector2(gr.x - 40, 346), matt, 2.0)
	var hat: int = haupt.hud.credits + gutschrift
	_wort(Vector2(links, 392), "Zusammen", 36, ink, _fett)
	_wort(Vector2(links, 392), "%d Cr" % s, 40, ink, _fett, breit, HORIZONTAL_ALIGNMENT_RIGHT)
	_wort(Vector2(links, 446), "B: bezahlen, du hast %d Cr" % hat if hat >= s else "Es fehlen %d Cr. Zurücklegen oder auf der Waage verkaufen" % (s - hat), 26, matt if hat >= s else warn, null, breit)


func _exit_tree() -> void:
	verlassen()
	Markt.fest.erase(schiff)
	ware.clear()

class_name Einbau
extends Node
## Module wieder einsetzen: Ein freier Platz nimmt jedes heile Modul derselben Art, egal in welcher Ausfuehrung. Haelt man eines
## in der Hand, leuchten die passenden Plaetze. Davor loslassen genuegt: Es rastet ein, Halterungen und Leitungen fassen wieder.

const NAH := 1.0                      ## so nah muss die Mitte des Moduls am Platz sein
const RUHE := 0.6                     ## langsamer als so viele m/s

class Platz:
	var q: Dictionary                 ## Eintrag aus plan.d.module
	var xf: Transform3D
	var geraet: Netz.Geraet
	var enden: Array = []             ## [Strang, Stueck 0 oder -1]: Rohre, die hier enden
	var bild: MeshInstance3D          ## Umriss, solange man ein passendes Modul haelt
	var leer_seit := 0

signal eingesetzt(name_: String, l: Loot)

var level: Pruefschiff
var plaetze: Array[Platz] = []
var _art := {}                        ## Modell -> [Art, Linie]
var _gezeigt: Loot
var _t := 0


func setup(l: Pruefschiff) -> void:
	level = l
	for n: String in l.arten:
		_art[l.arten[n].modell] = [n, ""]
		for v: String in l.arten[n].get("varianten", {}):
			_art[l.arten[n].varianten[v].modell] = [n, v]
	for q: Dictionary in l.plan.d.module:
		if l.arten[q.art].bau != "modul":
			continue
		var p := Platz.new()
		p.q = q
		p.xf = Transform3D(Pruefschiff._basis(q.basis), l.plan.v(q.p))
		p.geraet = l.netz.geraete.get(q.name)
		for e: Array in l._enden:
			if e[2] == q.name:
				p.enden.push_back([e[0], e[1]])
		p.leer_seit = -999
		plaetze.push_back(p)


func art_von(l: Loot) -> String:
	return _art[l.id][0] if _art.has(l.id) and not l.piece and l.share > 0.75 else ""


func frei(p: Platz) -> bool:
	var n: Variant = level._modul.get(p.q.name)
	return not is_instance_valid(n) or (n as Node).is_queued_for_deletion() or n is Loot and not (n as Loot).freeze


func _physics_process(_dt: float) -> void:
	_t += 1
	if _t % 12 != 0:
		return
	var hand := level.player.held as Loot if level.player and level.player.held is Loot else null
	if hand != _gezeigt:
		_zeigen(hand)
	for p in plaetze:
		if not frei(p):
			p.leer_seit = _t
		elif _t - p.leer_seit > 150: # gerade erst ausgebaut: nicht sofort wieder einrasten
			for l in Loot.all:
				if l != hand and not l.freeze and l.global_position.distance_to(p.xf.origin) < NAH and l.linear_velocity.length() < RUHE and art_von(l) == p.q.art:
					einsetzen(p, l)
					return


func _zeigen(hand: Loot) -> void:
	_gezeigt = hand
	var a := art_von(hand) if hand else ""
	var zahl := 0
	for p in plaetze:
		if a != "" and a == p.q.art and frei(p):
			zahl += 1
			if p.bild == null:
				p.bild = MeshInstance3D.new()
				p.bild.mesh = load("res://assets/meshes/%s.res" % level.arten[a].modell)
				p.bild.transform = p.xf
				p.bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.albedo_color = Color(0.4, 0.95, 0.85, 0.16)
				p.bild.material_override = m
				level.add_child(p.bild)
		elif p.bild:
			p.bild.queue_free()
			p.bild = null
	if zahl:
		level.netz.gemeldet.emit("Hier fehlt ein solches Modul: Am leuchtenden Platz loslassen" if zahl == 1 else "%d freie Plätze leuchten: Davor loslassen" % zahl)


func einsetzen(p: Platz, l: Loot) -> void:
	var a: Dictionary = level.arten[p.q.art]
	var linie: String = _art[l.id][1]
	if linie != "":
		a = a.merged(a.varianten[linie], true)
	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.global_transform = p.xf
	l.reset_physics_interpolation()
	for e: Array in a.halter:
		var c := Vector3(e[0], e[1], e[2])
		level._halterung(l, p.xf * Transform3D(Basis(Vector3.UP, atan2(c.x, c.z)), c), "halterung", 1.0 if a.kg < 100 else 1.7)
		var b: MeshInstance3D = l.mounts[-1]
		level.sight.add(b, level.sight.room_at(b.global_position, 0.3))
		if not level._an_wand(b.global_position):
			var an := level._halt_bei(b.global_position)
			if an:
				level._sitz.push_back([b, l, an, level._weite(an, b.global_position) + 0.06])
	l.mounts0 = l.mounts.size()
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
	level._modul[p.q.name] = l
	for e: Array in p.enden: # der Flansch sitzt wieder, wenn das Rohr dahinter heil ist
		var s: Netz.Strang = e[0]
		var i: int = 0 if e[1] == 0 else s.teile.size() - 1
		if Netz.heil(s.teile[i]):
			s.bruch.erase(i)
		if not level._enden.any(func(x: Array) -> bool: return is_same(x[0], s) and x[1] == e[1]):
			level._enden.push_back([s, e[1], p.q.name])
	if p.geraet:
		_anschliessen(p.geraet, l, a)
	if p.bild:
		p.bild.queue_free()
		p.bild = null
	Fx.sparks(p.xf.origin, -p.xf.basis.z)
	level.netz.gemeldet.emit("%s eingesetzt" % l.title)
	level.netz.rechnen()
	eingesetzt.emit(p.q.name, l)


func _anschliessen(g: Netz.Geraet, l: Loot, a: Dictionary) -> void:
	g.node = l
	g.koerper = true
	var w := level.werk
	var alt: Stellwerk.Stellung = w.stellungen[g.name]
	var stand := alt.stand
	if a.has("vorrat"): # was noch im Tank ist, sieht man am Gewicht
		stand = clampf(1.0 - (float(a.kg) - l.kg) / float(a.vorrat), 0.0, 1.0)
	var s := w.anlegen(g, alt.artname, a)
	s.stand = stand
	s.wert0 = int(a.wert)
	s.kg0 = float(a.kg)
	w._nb_zahl = -1 # Verteiler merken sich ihre Stellung
	for k in range(level.pulte.size() - 1, -1, -1):
		if level.pulte[k].geraet == g:
			level.pulte.remove_at(k)
	if g.pult != "" or w.bedienbar(g) or a.get("abgaenge", false) or a.get("fern", false):
		level.pulte.push_back({"node": l, "geraet": g})
		Pruefschiff._netz_zuletzt(l)
		if not l.child_order_changed.is_connected(Pruefschiff._netz_zuletzt):
			l.child_order_changed.connect(Pruefschiff._netz_zuletzt.bind(l), CONNECT_DEFERRED)


# --- Merken ueber den Ortswechsel -------------------------------------------------------------------------

## Diese Plaetze waren im Plan leer. Beim eigenen Schiff sind das die fuenf Teile von der Bergeliste.
func fehlend() -> PackedStringArray:
	var out := PackedStringArray()
	for p in plaetze:
		if p.q.get("leer", false) and frei(p):
			out.push_back(p.q.titel)
	for q: Dictionary in level.plan.d.module:
		if q.has("voll") and int(q.voll) == 0:
			var g: Netz.Geraet = level.netz.geraete[q.name]
			if not g.faecher.any(func(f: Steckfach) -> bool: return f.drin != null):
				out.push_back(g.titel)
	return out


## Sitzen alle Teile? Ob die Triebwerke laufen, sagt netz.geraete.triebwerk_sb.laeuft.
func vollstaendig() -> bool:
	return fehlend().is_empty()


## Was auf welchem Platz sitzt, nur einfache Werte: laesst sich speichern.
func stand() -> Dictionary:
	var out := {"plaetze": {}, "faecher": {}, "lose": _lose_merken()}
	for p in plaetze:
		if frei(p):
			out.plaetze[p.q.name] = null
			continue
		var l: Loot = level._modul[p.q.name]
		out.plaetze[p.q.name] = {"modell": l.id, "titel": l.title, "kg": l.kg, "wert": l.value}
	for g: Netz.Geraet in level.netz.geraete.values():
		if g.faecher.size():
			out.faecher[g.name] = g.faecher.map(func(f: Steckfach) -> Variant: return null if f.drin == null else {"modell": f.drin.id, "titel": f.drin.title, "kg": f.drin.kg, "wert": f.drin.value})
	return out


## Einen gemerkten Stand wiederherstellen, am besten gleich nach dem Aufbau.
func setzen(s: Dictionary) -> void:
	for p in plaetze:
		if not (s.get("plaetze", {}) as Dictionary).has(p.q.name):
			continue
		var soll: Variant = s.plaetze[p.q.name]
		if not frei(p):
			var l: Loot = level._modul[p.q.name]
			if soll != null and soll.modell == l.id:
				l.kg = soll.kg
				l.value = soll.wert
				continue
			_weg(l)
			level._modul.erase(p.q.name)
			if p.geraet:
				p.geraet.node = null
		if soll != null:
			einsetzen(p, _bauen(soll, p.xf))
	for name_: String in s.get("faecher", {}):
		if not level.netz.geraete.has(name_):
			continue
		var faecher: Array = (level.netz.geraete[name_] as Netz.Geraet).faecher
		for k in mini(faecher.size(), (s.faecher[name_] as Array).size()):
			var f: Steckfach = faecher[k]
			var soll: Variant = s.faecher[name_][k]
			if (f.drin == null) == (soll == null):
				continue
			if soll == null:
				_weg(f.drin)
				f.drin = null
			else:
				f.setzen(_bauen(soll, f.global_transform))
	for q: Dictionary in s.get("lose", []):
		var r: Array = q.dreh
		var o: Array = q.ort
		_bauen(q, Transform3D(Basis(Quaternion(r[0], r[1], r[2], r[3]).normalized()), Vector3(o[0], o[1], o[2])))
	level.netz.rechnen()


## Lose Module im Schiff samt Lage. Die Teile der Bergeliste stellt main.gd selbst wieder hin, je eines, solange es nicht
## eingebaut ist: Davon wird hier nur gemerkt, was darueber hinausgeht.
func _lose_merken() -> Array:
	var ohne := {}
	var liste: Dictionary = (load("res://main.gd") as GDScript).get_script_constant_map().get("EIGEN", {})
	for id: String in liste:
		var platz: String = liste[id][3]
		var fach: String = liste[id][4]
		var sitzt := plaetze.any(func(p: Platz) -> bool: return p.q.name == platz and not frei(p))
		if fach != "" and level.netz.geraete.has(fach):
			sitzt = sitzt or (level.netz.geraete[fach] as Netz.Geraet).faecher.any(func(f: Steckfach) -> bool: return f.drin != null)
		if not sitzt:
			ohne[id] = true
	var out := []
	for l in Loot.all:
		if not _ist_lose(l, liste):
			continue
		if ohne.erase(l.id):
			continue
		var r := l.global_basis.get_rotation_quaternion()
		var o := l.global_position
		out.push_back({"modell": l.id, "titel": l.title, "kg": l.kg, "wert": l.value, "ort": [o.x, o.y, o.z], "dreh": [r.x, r.y, r.z, r.w]})
	return out


## Heiles Modul, das nirgends sitzt. Was man in der Hand oder auf dem Ruecken hat, geht mit.
func _ist_lose(l: Loot, liste: Dictionary) -> bool:
	if l.freeze or l.is_queued_for_deletion() or l.piece or l.share <= 0.75 or l.has_meta("sold"):
		return false
	if level.player and (l == level.player.held or l == level.player.traglast.teil):
		return false
	var a := art_von(l)
	return liste.has(l.id) or a != "" and level.arten[a].bau == "modul"


func _bauen(q: Dictionary, xf: Transform3D) -> Loot:
	var l := Loot.make(q.modell, q.titel, q.kg, int(q.wert), "")
	l.is_module = true
	l.transform = xf
	level.add_child(l)
	return l


func _weg(l: Loot) -> void:
	for m in l.mounts:
		for q: Dictionary in level.brackets.duplicate():
			if is_same(q.node, m):
				level.brackets.erase(q)
		m.queue_free()
	l.mounts.clear()
	l.queue_free()

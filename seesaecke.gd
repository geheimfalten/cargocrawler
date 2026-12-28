extends Node
## Seesaecke: zusaetzliche Last neben dem Rucksack, hoechstens einer je Seite. Angelegt von rucksack.gd, laeuft an jedem Ort mit.
## N   mit einem Teil in der Pfote oder im Blick: hinein. Seesack im Blick oder in der Pfote: umwerfen.
##     Sonst kommt heraus, was zuletzt hineinkam. Ist er leer, nimmt man ihn ab.
## Umschalt+N wirft den zuletzt umgeworfenen samt Inhalt ab.
## Es gibt keine Grenze fuers Gewicht: 12 Felder, Teile bis 0,8 m. Was drin ist, bremst (Player.beladen) und zerrt am Gurt.

const Rucksack := preload("res://rucksack.gd")
const Netze := preload("res://models/seesack.gd")
const START := [Vector3(-0.8, -0.1, -1.0), Vector3(-1.0, 0.35, -1.5), Vector3(0.75, 0.4, -1.6)]
const STUFEN := [[0.3, "Die Seesäcke werden schwer: langsamer, längerer Bremsweg"], [0.6, "Die Seesäcke sind sehr schwer: Rennen geht damit nicht mehr"]]

var haupt: Node
var ruck: Node
var alle: Array[Seesack] = []
var _angekommen := false
var _hinein: Array = []            ## [Teil, Sack, s seit Beginn, Start]
var _stufe := 0
var _uhr := 0
var _erloes := 0


func hinstellen(form: String, at: Vector3) -> Seesack:
	var s := Seesack.neu(form, haupt.p, haupt.view)
	s.l.position = at
	haupt.level.add_child(s.l)
	alle.push_back(s)
	return s


## Verstautes haengt nicht im Baum, es geht sonst beim Ortswechsel nicht mit weg
func _exit_tree() -> void:
	for s in alle:
		if is_instance_valid(s):
			for l in s.inhalt:
				if is_instance_valid(l) and l.get_parent() == null:
					l.queue_free()


func getragen() -> Array[Seesack]:
	return alle.filter(func(s: Seesack) -> bool: return is_instance_valid(s) and s.seite != 0.0)


## Beim ersten Mal treiben alle drei am Start. Wer einen nimmt, behaelt ihn, die uebrigen warten beim naechsten Neubeginn.
func _anfang() -> void:
	if haupt.bot or not alle.is_empty():
		return
	var c: Transform3D = haupt.p.chest.global_transform
	for k in Netze.FORMEN.size():
		var hin: Vector3 = c * (START[k] as Vector3)
		var h: Dictionary = haupt.p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c.origin, hin, Player.LAYER_WORLD))
		if h.size():
			hin = c.origin.lerp(h.position, 0.6)
		hinstellen(Netze.FORMEN[k], hin).l.linear_velocity = haupt.p.chest.linear_velocity


# --- Reisen und Speichern --------------------------------------------------------------------------------

func packen(gep: Dictionary) -> Dictionary:
	var da := []
	for s in alle:
		if is_instance_valid(s) and (s.seite != 0.0 or s.has_meta("meins")):
			da.push_back({"form": s.form, "seite": s.seite, "inhalt": s.inhalt.map(func(l: Loot) -> Dictionary: return Rucksack.als_daten(l))})
	if da.is_empty():
		return gep
	if gep.is_empty():
		gep = {"beutel": false, "leer": 0.4, "inhalt": [], "hand": {}, "last": {}}
	gep["seesaecke"] = da
	return gep


func auspacken(gep: Dictionary) -> void:
	for q: Dictionary in gep.get("seesaecke", []):
		if not Netze.FORMEN.has(q.form):
			continue
		var s := hinstellen(q.form, haupt.p.chest.global_position)
		s.set_meta("meins", true)
		for d: Dictionary in q.inhalt:
			var l: Loot = Rucksack.aus_daten(d)
			haupt.level.add_child(l) # einmal in den Baum, damit Netz und Form entstehen
			_still(l)
			haupt.level.remove_child(l)
			s.inhalt.push_back(l)
		_neu(s)
		s._dick = s.fuelle
		if getragen().size() < 2:
			s.umwerfen(_freie_seite())
			s.l.global_transform = s.platz()
			s.l.linear_velocity = haupt.p.chest.linear_velocity
		else:
			s.l.linear_velocity = haupt.p.vel


func _still(l: Loot) -> void:
	Loot.all.erase(l)
	l.collision_layer = 0
	l.collision_mask = 0
	l.freeze = true
	l.set_meta("im_beutel", true)


# --- Jeden Tick ------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	if not _angekommen:
		_angekommen = true
		auspacken(ruck.gepaeck)
		_anfang()
	var kg := 0.0
	for s in alle.duplicate():
		if not is_instance_valid(s) or not is_instance_valid(s.l) or s.l.is_queued_for_deletion():
			alle.erase(s)
			continue
		if s.l.share < 0.95: # aufgeschnitten
			if s.inhalt.size():
				_ausschuetten(s)
				haupt.hud.say("Der Seesack ist aufgeschnitten", 3.0)
			continue
		if s.seite != 0.0:
			kg += s.l.mass
			if not s.tragen(dt):
				s.ablegen()
				haupt.hud.say("Der Seesack hängt fest und ist von der Schulter gerutscht", 4.0)
		elif s.inhalt.size():
			_verkaufen(s)
	haupt.p.ruecken_kg += kg * Ausruestung.packen() # rucksack.gd setzt den Wert kurz vorher
	var a: float = kg / haupt.p.bau.kg
	var stufe := 0
	while stufe < STUFEN.size() and a >= STUFEN[stufe][0]:
		stufe += 1
	if stufe > _stufe:
		haupt.hud.say(STUFEN[stufe - 1][1], 4.0)
	_stufe = stufe


## Abgelegt im Bergenetz oder im Bergekorb eines Schiffs: Sein Inhalt wird Stueck fuer Stueck verkauft, wie beim Rucksack.
func _verkaufen(s: Seesack) -> void:
	_uhr += 1
	if _uhr % 8 != 0 or haupt.p.held == s.l:
		return
	var da := false
	if haupt.level.get("koerper") == null or haupt.level.get("anselm"):
		da = not haupt.level is Neubau and Level.NET.has_point(s.l.global_position)
	if not da and haupt.level.get("koerper") != null:
		for r: Node3D in haupt.level.koerper:
			da = da or r.nah and r.korb.size.x > 0.0 and r.im_korb(s.l.global_position)
	if not da:
		_erloes = 0
		return
	for i in range(s.inhalt.size() - 1, -1, -1):
		var l := s.inhalt[i]
		if l.note != "" or Netz.FLICKT.has(l.id) or Hud.NEEDS.has(l.id) or _unterwegs(l):
			continue
		s.inhalt.remove_at(i)
		var geld: int = haupt.netzpreis(l)
		haupt.hud.credits += geld
		_erloes += geld
		l.free()
		_neu(s)
		haupt.hud.say("Aus dem Seesack verkauft: +%d Cr" % _erloes, 2.5)
		return


# --- Hinein und heraus -----------------------------------------------------------------------------------

func _felder(l: Loot) -> int:
	var m: Vector2i = ruck.masse(l)[0]
	return m.x * m.y


func _belegt(s: Seesack) -> int:
	var n := 0
	for l in s.inhalt:
		n += _felder(l)
	return n


func _neu(s: Seesack) -> void:
	s.fuelle = clampf(float(_belegt(s)) / Seesack.FELDER, 0.0, 1.0)
	s.wiegen()


func einstecken(l: Loot) -> bool:
	var da := getragen()
	if da.is_empty():
		haupt.hud.say("Kein Seesack über der Schulter", 2.0)
		return false
	var warum := ""
	if l.has_meta("ware"):
		warum = "Erst bezahlen, dann in den Seesack"
	elif l == ruck.beutel or l.id == Rucksack.BEUTEL or l.id == "verbraucht" or l.freeze or not l.mounts.is_empty():
		warum = "Das lässt sich nicht einstecken"
	elif l.mesh_i.mesh.get_aabb().get_longest_axis_size() > Seesack.LANG:
		warum = "%s ist zu groß für den Seesack" % l.title
	var ziel: Seesack = null
	for s in da:
		if ziel == null and _belegt(s) + _felder(l) <= Seesack.FELDER:
			ziel = s
	if warum == "" and ziel == null:
		warum = "Der Seesack ist voll" if da.size() == 1 else "Beide Seesäcke sind voll"
	if warum != "":
		haupt.hud.say(warum, 2.0)
		return false
	_loslassen(l)
	if l.note != "":
		haupt.hud.found[l.id] = true
	_still(l)
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	ziel.inhalt.push_back(l)
	_hinein.push_back([l, ziel, 0.0, l.global_transform])
	_neu(ziel)
	return true


func _loslassen(l: Loot) -> void:
	if haupt.p.held == l:
		haupt.p.drop()
	if haupt.hud.target == l:
		haupt.hud.target = null
	if haupt._marked == l:
		haupt._mark(l, false)
		haupt._marked = null


func _unterwegs(l: Loot) -> bool:
	return _hinein.any(func(q: Array) -> bool: return is_instance_valid(q[0]) and q[0] == l)


## Das Teil wandert in einem Bogen zum Hals und verschwindet darin
func _process(dt: float) -> void:
	for q: Array in _hinein.duplicate():
		if not is_instance_valid(q[0]) or not is_instance_valid(q[1]):
			_hinein.erase(q)
			continue
		var l: Loot = q[0]
		var s: Seesack = q[1]
		q[2] += dt / 0.38
		var x := s.l.get_global_transform_interpolated()
		var hals := x * Vector3(0, Netze.L * 0.5 * s.g, 0)
		var u := smoothstep(0.0, 1.0, minf(q[2], 1.0))
		var von: Vector3 = (q[3] as Transform3D).origin
		l.global_position = von.lerp(hals, u) + x.basis.y * sin(PI * u) * 0.18
		l.mesh_i.scale = Vector3.ONE * lerpf(1.0, 0.35, smoothstep(0.55, 1.0, u))
		if q[2] >= 1.0:
			_hinein.erase(q)
			s.beule(l.kg)
			_verstaut(l)


func _verstaut(l: Loot) -> void:
	l.mesh_i.scale = Vector3.ONE
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	if l.get_parent():
		l.get_parent().remove_child(l)


## Der Oberste zuerst
func herausholen(s: Seesack) -> Loot:
	if s.inhalt.is_empty():
		return null
	var l: Loot = s.inhalt.pop_back()
	_hinein = _hinein.filter(func(q: Array) -> bool: return not is_instance_valid(q[0]) or q[0] != l)
	l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	_neu(s)
	if haupt.p.held:
		haupt.p.drop()
	ruck._hinaus(l, haupt.p.chest.global_transform * Vector3(-0.1, -0.2, -0.6), haupt.p.vel)
	haupt.p.grab(l, l.size)
	return l


func _ausschuetten(s: Seesack) -> void:
	for l in s.inhalt:
		var d := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized()
		_hinein = _hinein.filter(func(q: Array) -> bool: return not is_instance_valid(q[0]) or q[0] != l)
		l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
		ruck._hinaus(l, s.l.global_position + d * 0.16, s.l.linear_velocity + d * randf_range(0.4, 1.2))
	s.inhalt.clear()
	_neu(s)


# --- Umwerfen --------------------------------------------------------------------------------------------

func _freie_seite() -> float:
	return -1.0 if getragen().any(func(s: Seesack) -> bool: return s.seite > 0.0) else 1.0


func von(l: Variant) -> Seesack:
	for s in alle:
		if is_instance_valid(s) and is_instance_valid(l) and s.l == l:
			return s
	return null


func umwerfen(s: Seesack) -> bool:
	if s.l.share < 0.95:
		haupt.hud.say("Der ist zerschnitten", 2.0)
		return false
	if getragen().size() >= 2:
		haupt.hud.say("Mehr als zwei Seesäcke gehen nicht über die Schultern", 3.0)
		return false
	_loslassen(s.l)
	s.umwerfen(_freie_seite())
	alle.erase(s) # der zuletzt umgeworfene steht hinten
	alle.push_back(s)
	if not s.has_meta("meins"):
		s.set_meta("meins", true)
		haupt.hud.say("N: einstecken oder herausholen, Umschalt+N: abwerfen", 5.0)
	return true


func abwerfen(in_die_pfote: bool) -> void:
	var da := getragen()
	if da.is_empty():
		haupt.hud.say("Kein Seesack über der Schulter", 2.0)
		return
	var s: Seesack = da.back()
	s.ablegen()
	if in_die_pfote and haupt.p.held == null:
		haupt.p.grab(s.l, s.l.size)


func _unhandled_input(e: InputEvent) -> void:
	if haupt.bot or haupt.rig or ruck.katalog_offen():
		return
	var k := e as InputEventKey
	if k and k.pressed and not k.echo and (k.physical_keycode if k.physical_keycode else k.keycode) == KEY_N:
		taste(k.shift_pressed)
		get_viewport().set_input_as_handled()


func taste(umschalt := false) -> void:
	if umschalt:
		abwerfen(false)
		return
	var hand: Loot = ruck._heil(haupt.p.held)
	var ziel: Loot = hand if hand else ruck._heil(haupt.hud.target)
	var s := von(ziel)
	if s:
		umwerfen(s)
		return
	var da := getragen()
	if da.is_empty():
		haupt.hud.say("Kein Seesack über der Schulter", 2.0)
	elif ziel and (hand or not ziel.freeze):
		einstecken(ziel)
	else:
		for i in range(da.size() - 1, -1, -1):
			if da[i].inhalt.size():
				herausholen(da[i])
				return
		abwerfen(true)

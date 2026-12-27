extends Node3D
## Eisregen am Eismond: Alle ein bis zwei Minuten schleudert der Mond Splitter herauf. Erst eine Warnung, dann rund zwoelf Sekunden
## Beschuss. Was trifft, bricht in echte Stuecke des Splitters. Die sublimieren am Ende ihres Lebens. Es schubst Figur und Loses, den Schiffen tut es nichts. In einem Schiff ist man sicher,
## solange nichts durch die Luke kommt. Welcher Ort Eisregen hat und wie dicht, steht in system.gd ("eisregen").
## Splitter und Truemmer sind keine Koerper, sondern Punkte mit einem Strahl je Tick, gezeichnet mit einem Aufruf je Form.

const System := preload("res://orbit/system.gd")
const Formen := preload("res://models/eissplitter.gd")
const WARNUNG := 5.0
const HER := 52.0                 ## m: so weit vor der Figur tauchen sie auf
const WEG := 60.0                 ## m: so weit hinter ihr verschwinden sie
const ARTEN := [[0.16, 0.22, 5], [0.34, 0.55, 8], [0.75, 1.15, 14]]   ## Laenge in m, Schubs in m/s fuer den Marder, Bruchstuecke
const HOECHST := 1.9              ## m/s: mehr Schubs gibt es nicht je Sekunde, sonst wirft einen ein Schauer davon
const TRUEMMER := 260
const RESTE := 70                 ## stecken nach dem Treffer noch eine Weile im Blech
const HEIL := 0.45                ## so viel ihres Lebens bleiben Bruchstuecke ganz, danach sublimieren sie
const DUNST := 160

class Splitter:
	var ort := Vector3.ZERO
	var v := Vector3.ZERO
	var art := 0
	var lang := 0.2
	var lage := Basis.IDENTITY
	var achse := Vector3.UP
	var dreh := 0.0
	var alter := 0.0

class Truemmer:
	var ort := Vector3.ZERO
	var v := Vector3.ZERO
	var lang := 0.05
	var lage := Basis.IDENTITY
	var achse := Vector3.UP
	var dreh := 0.0
	var alter := 0.0
	var dauer := 1.0
	var an: Node3D                ## steckt hier fest, ort und lage gelten dann in dessen Koordinaten
	var form := 0                 ## Nummer in _teile
	var grund := Vector3.ZERO     ## Tempo dessen, wovon es abgesprungen ist
	var zufall := 0.0

class Schwade:
	var ort := Vector3.ZERO
	var v := Vector3.ZERO
	var alter := 0.0
	var dauer := 1.0
	var gross := 0.1
	var zufall := 0.0

var feld: Level
var rng := RandomNumberGenerator.new()
var phase := "pause"              ## pause, warnung, regen
var uhr := 0.0                    ## s bis zur naechsten Phase
var aus := Vector3.DOWN           ## von dort kommen sie
var immer := false                ## Probe: auch mit Bot
var treffer := {"figur": 0, "schiff": 0, "loses": 0}
var fliegt: Array[Splitter] = []
var _stuecke: Array[Truemmer] = []
var _bilder: Array[MultiMeshInstance3D] = []
var _spur: MultiMeshInstance3D
var _teile: Array[MultiMeshInstance3D] = []   ## je Bruchstueck eines
var _bruch := [[], [], []]                    ## je Splitterform: [Nummer in _teile, Schwerpunkt im Splitter, Halbmesser]
var _weite := PackedFloat32Array()            ## Halbmesser je Bruchstueck
var _schwaden: Array[Schwade] = []
var _dunst: MultiMeshInstance3D
var _wolken: Array[GPUParticles3D] = []
var _klirr: Array[AudioStreamPlayer3D] = []
var _naechste := 0.0
var _geschubst := 0.0
var _ort := -1
var _takt := 0
var _n := 0
var _k := 0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	rng.randomize()
	var stoff := ShaderMaterial.new()
	stoff.shader = load("res://orbit/eis.gdshader")
	stoff.set_shader_parameter("eis_bild", load("res://assets/eis.png"))
	var ids := Formen.ids()
	for f in ids.size():
		_bilder.push_back(_viele(Formen.build(ids[f]).commit(), 140, stoff))
		for q: Array in Formen.bruch(ids[f], ARTEN[f][2]):
			_bruch[f].push_back([_teile.size(), q[1], q[2]])
			_weite.push_back(q[2])
			_teile.push_back(_viele((q[0] as MeshKit).commit(), 60, stoff, true))
	var hauch := ShaderMaterial.new()
	hauch.shader = load("res://orbit/dunst.gdshader")
	hauch.set_shader_parameter("grunge", load("res://assets/grunge.png"))
	_dunst = _viele(QuadMesh.new(), DUNST, hauch, true)
	var strich := CylinderMesh.new()
	strich.top_radius = 0.0
	strich.bottom_radius = 0.02
	strich.height = 1.0
	strich.radial_segments = 5
	strich.rings = 1
	strich.cap_top = false
	strich.cap_bottom = false
	_spur = _viele(strich, 140, Look.glow(Color(0.55, 0.85, 1.0), 0.55, 0.35))
	visible = false


func _viele(m: Mesh, n: int, stoff: Material, zustand := false) -> MultiMeshInstance3D:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = MultiMesh.new()
	mi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mi.multimesh.use_custom_data = zustand
	mi.multimesh.mesh = m
	mi.multimesh.instance_count = n
	mi.multimesh.visible_instance_count = 0
	mi.material_override = stoff
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi


## Erst beim ersten Schauer: Die meisten Orte brauchen das nie.
func _vorbereiten() -> void:
	if _wolken.size() or Fx.me == null:
		return
	var flocke := GradientTexture2D.new()
	flocke.width = 32
	flocke.height = 32
	flocke.fill = GradientTexture2D.FILL_RADIAL
	flocke.fill_from = Vector2(0.5, 0.5)
	flocke.fill_to = Vector2(0.5, 0.0)
	flocke.gradient = Gradient.new()
	flocke.gradient.set_color(0, Color(1, 1, 1, 0.8))
	flocke.gradient.set_color(1, Color(1, 1, 1, 0))
	for k in 6:
		var p := Fx.me._make(40, 1.5, Color(0.78, 0.92, 1.0), 0.035, 2.0, 1.1)
		((p.process_material as ParticleProcessMaterial).color_ramp as GradientTexture1D).gradient.set_color(1, Color(0.6, 0.8, 0.95, 0.0))
		var q := p.draw_pass_1 as QuadMesh # Eisstaub: weiche runde Flocken statt Vierecke
		q.size = Vector2.ONE * 0.07
		(q.material as StandardMaterial3D).albedo_texture = flocke
		_wolken.push_back(p)
	for k in 6:
		var a := AudioStreamPlayer3D.new()
		a.stream = _klang(k)
		a.unit_size = 5.0
		a.max_distance = 45.0
		a.volume_db = -7.0
		add_child(a)
		_klirr.push_back(a)


## Kurzes Klirren: ein paar hohe, schnell verklingende Glastoene ueber einem Knacks
func _klang(samen: int) -> AudioStreamWAV:
	var w := RandomNumberGenerator.new()
	w.seed = 900 + samen
	var rate := 22050
	var n := int(rate * 0.42)
	var toene := []
	for k in 7:
		toene.push_back([w.randf_range(1900.0, 6800.0), w.randf_range(0.0, 0.11), w.randf_range(16.0, 42.0), w.randf_range(0.05, 0.13)])
	var daten := PackedByteArray()
	daten.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var x := w.randf_range(-1.0, 1.0) * exp(-t * 95.0) * 0.4
		for q: Array in toene:
			if t > q[1]:
				x += sin(TAU * q[0] * t) * exp(-(t - q[1]) * q[2]) * q[3]
		daten.encode_s16(i * 2, int(clampf(x, -1.0, 1.0) * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = daten
	return wav


func _sagen(t: String, s: float) -> void:
	var h: Variant = feld.get_parent().get("hud")
	if h:
		h.say(t, s)


# --- Ablauf ----------------------------------------------------------------------------------------------

func beginnen() -> void:
	phase = "warnung"
	uhr = WARNUNG
	_vorbereiten()
	# vom Mond her, etwas gestreut
	var o: Dictionary = System.ORTE[_ort]
	var streu := Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.22
	aus = (feld.uhr.welt.basis * ((o.himmel[0][2] as Vector3).normalized() + streu)).normalized()
	_sagen("Eissplitter im Anflug, sie kommen vom Mond. Such dir Deckung", WARNUNG)


func _physics_process(dt: float) -> void:
	_takt += 1
	var hier: int = feld.ort
	if hier != _ort:
		_ort = hier
		phase = "pause"
		uhr = rng.randf_range(20.0, 35.0)
	var plan: Dictionary = System.ORTE[_ort].get("eisregen", {})
	var p: Player = feld.player
	if p != null and plan.size() and feld.reise.is_empty() and (immer or not feld.get_parent().get("bot")):
		uhr -= dt
		if uhr <= 0.0:
			match phase:
				"pause":
					beginnen()
				"warnung":
					phase = "regen"
					uhr = plan.dauer
					_naechste = 0.0
				"regen":
					phase = "pause"
					uhr = rng.randf_range(plan.pause[0], plan.pause[1])
		if phase == "regen":
			_naechste -= dt
			while _naechste <= 0.0:
				_naechste += rng.randf_range(0.5, 1.5) / float(plan.rate)
				_los(p, plan.tempo)
		elif phase == "warnung" and uhr < 2.0 and rng.randf() < dt * 3.0: # Vorboten
			_los(p, plan.tempo)
	_geschubst = maxf(0.0, _geschubst - dt * HOECHST)
	if fliegt.size():
		_fliegen(dt, p)
	if _stuecke.size():
		_treiben(dt)
	for i in range(_schwaden.size() - 1, -1, -1):
		var d := _schwaden[i]
		d.alter += dt
		d.ort += d.v * dt
		if d.alter > d.dauer:
			_schwaden.remove_at(i)


## Bruchstuecke fliegen, prallen ab und loesen sich auf. Jedes prueft nur jeden zwoelften Tick, ob etwas im Weg ist.
func _treiben(dt: float) -> void:
	var raum := get_world_3d().direct_space_state
	var strahl := PhysicsRayQueryParameters3D.new()
	strahl.collision_mask = Player.LAYER_WORLD
	for i in range(_stuecke.size() - 1, -1, -1):
		var t := _stuecke[i]
		t.alter += dt
		if t.alter > t.dauer or t.an != null and not is_instance_valid(t.an):
			_stuecke.remove_at(i)
			continue
		if t.an == null:
			if (_takt + i) % 12 == 0 and t.alter > 0.1:
				strahl.from = t.ort
				strahl.to = t.ort + (t.v - t.grund) * dt * 12.0
				var h := raum.intersect_ray(strahl) if strahl.from != strahl.to else {}
				if h.size():
					t.v = t.grund + (t.v - t.grund).bounce(h.normal) * 0.45
					t.dreh *= 0.6
			t.ort += t.v * dt
		if (_takt + i) % 4: # Dunst reicht jeden vierten Tick
			continue
		var weg := _sublimiert(t)
		if weg > 0.02 and weg < 0.9 and _schwaden.size() < DUNST and rng.randf() < dt * 4.0 * (2.0 + 14.0 * t.lang):
			var d := Schwade.new()
			var r := Vector3(rng.randfn(), rng.randfn(), rng.randfn())
			d.ort = t.an.global_transform * t.ort if t.an else t.ort
			d.v = t.v if t.an == null else Vector3.ZERO
			var q: Node = t.an
			while q and not q.has_method("tempo"):
				q = q.get_parent()
			if q:
				d.v = q.tempo(d.ort)
			d.v += r * 0.09 # nichts bremst es und nichts laesst es steigen: es dehnt sich nur aus
			d.gross = 0.05 + t.lang * 0.3
			d.dauer = rng.randf_range(0.9, 2.0)
			d.zufall = rng.randf()
			_schwaden.push_back(d)


func _sublimiert(t: Truemmer) -> float:
	return clampf((t.alter / t.dauer - HEIL) / (1.0 - HEIL), 0.0, 1.0)


## Die Figur faehrt mit ihrem Schiff: Splitter kommen im selben Bezug angeflogen, sonst zielten sie daneben.
func _los(p: Player, tempo: float) -> void:
	if fliegt.size() >= 130:
		return
	var mit: Vector3 = p.get("bezug") if p.get("bezug") != null else Vector3.ZERO
	var s := Splitter.new()
	var x := rng.randf()
	s.art = 0 if x < 0.6 else (1 if x < 0.9 else 2)
	s.lang = float(ARTEN[s.art][0]) * rng.randf_range(0.8, 1.3)
	var quer := MeshKit.basis_y(aus)
	var a := rng.randf() * TAU
	var r := rng.randf() * 0.5 if rng.randf() < 0.1 else 1.0 + absf(rng.randfn()) * 7.0
	var ziel := p.com + (quer.x * cos(a) + quer.z * sin(a)) * r
	var flug := (-aus + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.03).normalized()
	s.v = mit + flug * tempo * rng.randf_range(0.8, 1.25)
	s.ort = ziel - flug * (HER + rng.randf() * 8.0)
	s.lage = Basis.looking_at(flug, quer.x) * Basis(Vector3.BACK, rng.randf() * TAU)
	s.achse = Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
	s.dreh = rng.randf_range(0.3, 3.5)
	fliegt.push_back(s)


func _fliegen(dt: float, p: Player) -> void:
	var raum := get_world_3d().direct_space_state
	var strahl := PhysicsRayQueryParameters3D.new()
	strahl.collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
	var mitte := p.com if p else Vector3.ZERO
	var fern: Array = feld.koerper.filter(func(r: Node3D) -> bool: return not r.nah)
	for i in range(fliegt.size() - 1, -1, -1):
		var s := fliegt[i]
		s.alter += dt
		var hin := s.ort + s.v * dt
		strahl.from = s.ort
		strahl.to = hin + s.v.normalized() * s.lang * 0.3
		var h := raum.intersect_ray(strahl)
		if h.size():
			_zerspringen(s, h.position, h.normal, h.collider, p)
			fliegt.remove_at(i)
			continue
		s.ort = hin
		s.lage = Basis(s.achse, s.dreh * dt) * s.lage
		if (_takt + i) % 4 == 0: # Schiffe in der Ferne haben keine Waende, aber einen Umriss
			for r: Node3D in fern:
				if r.luecke(hin) < 0.1:
					_zerspringen(s, hin, (hin - r.global_position).normalized(), r, p)
					fliegt.remove_at(i)
					break
			if s.alter > 9.0 or (hin - mitte).dot(-aus) > WEG:
				fliegt.erase(s)


func _zerspringen(s: Splitter, wo: Vector3, n: Vector3, was: Object, p: Player) -> void:
	var art: Array = ARTEN[s.art]
	var grund := Vector3.ZERO # so schnell ist, was getroffen wurde
	var fest: Node3D = null
	if p and (was == p.chest or was == p.pelvis):
		treffer.figur += 1
		grund = (was as RigidBody3D).linear_velocity
		var schub := minf(minf(float(art[1]) * clampf(60.0 / p.bau.kg, 0.8, 1.7), 1.25), HOECHST - _geschubst) # ab 1.6 waere es ein harter Stoss
		if schub > 0.02:
			_geschubst += schub
			p._impulse((s.v - grund).normalized() * schub * p.bau.kg)
		var haupt := feld.get_parent()
		haupt.cam.shake = maxf(haupt.cam.shake, [0.12, 0.3, 0.6][s.art])
		haupt.view.gemuet.erschrecken([0.1, 0.35, 0.7][s.art])
	elif was is Loot:
		treffer.loses += 1
		var l := was as Loot
		grund = l.linear_velocity
		if not l.freeze:
			l.sleeping = false
			l.apply_impulse((s.v - grund).normalized() * float(art[1]) * minf(l.mass, 12.0), wo - l.global_position)
	else:
		treffer.schiff += 1
		var q := was as Node3D
		while q and not q.has_method("tempo"):
			q = q.get_parent() as Node3D
		grund = q.tempo(wo) if q else Vector3.ZERO
		fest = was as Node3D
	var zurueck := (s.v - grund).bounce(n) * 0.22
	# Der Splitter liegt an der Wand an und zerfaellt genau dort in seine Stuecke. Sie fliegen von der Bruchstelle weg, kleine schneller
	var lage := s.lage.orthonormalized()
	var tief := 0.0
	for q: Array in _bruch[s.art]:
		tief = maxf(tief, -(lage * (q[1] as Vector3)).dot(n) + float(q[2]) * 0.5)
	var mitte := wo + n * tief * s.lang
	for q: Array in _bruch[s.art]:
		var t := Truemmer.new()
		t.form = q[0]
		t.lang = s.lang
		t.lage = lage
		t.ort = mitte + lage * (q[1] as Vector3) * s.lang
		t.grund = grund
		var weg := (t.ort - wo).normalized()
		t.v = grund + zurueck * rng.randf_range(0.4, 1.0) + (weg + n * 0.5 + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.35) * rng.randf_range(0.6, 1.3) * clampf(0.35 / float(q[2]), 0.6, 2.2)
		t.achse = weg.cross(Vector3(rng.randfn(), rng.randfn(), rng.randfn())).normalized()
		t.dreh = rng.randf_range(1.0, 7.0) * clampf(0.3 / float(q[2]), 0.5, 2.0)
		t.dauer = rng.randf_range(2.6, 4.0) + 5.0 * s.lang * float(q[2])
		t.zufall = rng.randf()
		_stuecke.push_back(t)
	if fest and fest.is_inside_tree() and wo.distance_to(p.com if p else wo) < 25.0:
		var hin := fest.global_transform.affine_inverse()
		for k in 1 + s.art:
			var t := Truemmer.new()
			t.an = fest
			t.form = (_bruch[s.art].pick_random() as Array)[0]
			t.lang = s.lang * rng.randf_range(0.7, 1.0)
			t.zufall = rng.randf()
			var seite := n.cross(Vector3(rng.randfn(), rng.randfn(), rng.randfn())).normalized()
			t.ort = hin * (wo + seite * rng.randf() * s.lang * 0.35 + n * t.lang * 0.05)
			t.lage = hin.basis.orthonormalized() * Basis.looking_at((-n + seite * rng.randf_range(0.1, 0.8)).normalized(), seite.cross(n))
			t.dauer = rng.randf_range(8.0, 16.0)
			_stuecke.push_back(t)
	while _stuecke.size() > TRUEMMER + RESTE:
		_stuecke.pop_front()
	if p and wo.distance_to(p.com) < 45.0 and _wolken.size():
		_n += 1
		Fx.me._fire(_wolken, _n, wo, n)
		_k += 1
		var a := _klirr[_k % _klirr.size()]
		a.global_position = wo
		a.pitch_scale = [1.25, 0.95, 0.62][s.art] * rng.randf_range(0.9, 1.1)
		a.play()


# --- Bild ------------------------------------------------------------------------------------------------

func _process(_dt: float) -> void:
	var da := fliegt.size() + _stuecke.size() + _schwaden.size() > 0
	if da != visible:
		visible = da
	if not da:
		return
	var vor := Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second
	var n := [0, 0, 0]
	var spuren := 0
	for s in fliegt:
		var at := s.ort + s.v * vor
		if n[s.art] < 140:
			_bilder[s.art].multimesh.set_instance_transform(n[s.art], Transform3D(s.lage.orthonormalized() * Basis.from_scale(Vector3.ONE * s.lang), at))
			n[s.art] += 1
		if spuren < 140:
			var lang := 1.1 + s.lang * 2.5
			var y := (feld.player.get("bezug") if feld.player and feld.player.get("bezug") != null else Vector3.ZERO) as Vector3
			var zurueck := (y - s.v).normalized()
			_spur.multimesh.set_instance_transform(spuren, Transform3D(MeshKit.basis_y(zurueck) * Basis.from_scale(Vector3(0.6 + s.lang * 2.2, lang, 0.6 + s.lang * 2.2)), at + zurueck * lang * 0.5))
			spuren += 1
	var z := PackedInt32Array()
	z.resize(_teile.size())
	for t in _stuecke:
		if z[t.form] >= 60 or t.an and not is_instance_valid(t.an):
			continue
		var gross := Basis.from_scale(Vector3.ONE * t.lang)
		var x := Transform3D(Basis(t.achse, t.dreh * t.alter) * t.lage * gross, t.ort + t.v * vor)
		if t.an:
			x = t.an.get_global_transform_interpolated() * Transform3D(t.lage * gross, t.ort)
		var mm := _teile[t.form].multimesh
		mm.set_instance_transform(z[t.form], x)
		mm.set_instance_custom_data(z[t.form], Color(_sublimiert(t), t.zufall, _weite[t.form]))
		z[t.form] += 1
	for k in _teile.size():
		_teile[k].multimesh.visible_instance_count = z[k]
	for k in 3:
		_bilder[k].multimesh.visible_instance_count = n[k]
	for k in _schwaden.size():
		var d := _schwaden[k]
		var u := d.alter / d.dauer
		_dunst.multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * d.gross * (0.6 + 3.2 * sqrt(u))), d.ort + d.v * vor))
		_dunst.multimesh.set_instance_custom_data(k, Color(u, d.zufall, 0.32))
	_dunst.multimesh.visible_instance_count = _schwaden.size()
	_spur.multimesh.visible_instance_count = spuren

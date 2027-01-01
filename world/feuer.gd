class_name Feuer
extends Node3D
## Feuer in Mikroschwerkraft. Regeln:
## - Treibstoff ist eine Fluessigkeit wie das Wasser (Wasser.sprit): Teilchen mit Masse, Zusammenhalt, Wandhaftung.
##   Je Teilchen ein Tropfen mit Luft und Glut. Nahe Flammen zeichnen sich als eine.
## - Heisse Luft steigt nicht auf. Eine Flamme ist deshalb eine ruhige blaue Kugel und erstickt nach einigen Sekunden an ihrem Abgas.
## - Luftzug fuehrt frische Luft zu: Im Leckstrahl, im Sog oder in Bewegung brennt sie gross und gelb und so lange, wie Treibstoff da ist.
## - Im Feld einer Schwerkraftplatte steigt heisse Luft auf, dort brennt es wie auf einem Planeten.
## - Draussen im Vakuum geht jede Flamme aus, und Treibstoff verdampft.
## - Feuer springt auf Tropfen, Lecks und undichte Tanks ueber und brennt Kabel durch.

class Tropfen:
	var w: Wasser
	var i := -1                   ## Teilchen, -1: weg
	var p: Vector3:
		get:
			return w.p[i] if i >= 0 else Vector3.INF
		set(x):
			if i >= 0:
				w.p[i] = x
				w.alt[i] = x
				w._neu = true
				w.wecken()
	var v: Vector3:
		get:
			return w.v[i] if i >= 0 else Vector3.ZERO
		set(x):
			if i >= 0:
				w.v[i] = x
				w._neu = true
				w.wecken()
	var r: float:                 ## Kugelradius seiner Menge
		get:
			return Feuer.radius(w.l[i]) if i >= 0 else 0.0
		set(x):
			if i >= 0:
				w.l[i] = Feuer.liter(maxf(x, 0.001))
	var gross := 0.0              ## Radius der gemeinsamen Flamme, 0: eine andere zeichnet mit
	var mitte := Vector3.ZERO
	var brennt := false
	var luft := 1.0               ## frische Luft rund um die Flamme, 0: erstickt
	var staerke := 0.0
	var waerme := 0.0
	var zug := Vector3.ZERO
	var aussen := false
	var alt := 0.0
	var flamme: MeshInstance3D

	func hitze() -> float:        ## so weit reicht die Flamme
		return maxf(gross, r) * 2.0 + 0.05 + 0.1 * staerke

	func aufnehmen(o: Tropfen) -> void:
		luft = maxf(luft, o.luft)
		if o.brennt and not brennt:
			brennt = true
			staerke = o.staerke
			waerme = o.waerme

const MOST := Wasser.SPRIT_MOST
const KORN := 0.35                ## l, Wunschgroesse eines Teilchens
const FLAMMEN := 24               ## hoechstens gezeichnet
const BEISAMMEN := 0.17           ## m, darin eine gemeinsame Flamme
const ATEM := 9.0                 ## Sekunden bis zum Ersticken in stiller Luft
const LICHTER := 3

var level: Level
var tropfen: Array[Tropfen] = []
var stats := {"entzuendet": 0, "erstickt": 0, "verbrannt": 0, "verdampft": 0}
var _tick := 0
var _lichter: Array[OmniLight3D] = []
var _stoff: ShaderMaterial
var _form: SphereMesh
var _stoss := 0.0

static var _da := {}              ## Level -> Feuer


## Das Feuer dieses Orts, bei Bedarf neu angelegt.
static func bei(l: Level) -> Feuer:
	var f: Variant = _da.get(l.get_instance_id())
	if is_instance_valid(f):
		return f
	var neu := Feuer.new()
	neu.level = l
	_da[l.get_instance_id()] = neu
	l.add_child(neu)
	return neu


func _ready() -> void:
	set_meta("buendel", true) # kein schneidbares Teil
	_form = SphereMesh.new()
	_form.radial_segments = 20
	_form.rings = 12
	_form.radius = 1.0
	_form.height = 2.0
	_stoff = ShaderMaterial.new()
	_stoff.shader = preload("res://world/feuer.gdshader")
	_stoff.set_shader_parameter("rauschen", Stichflamme.rauschen())
	for k in LICHTER:
		var o := OmniLight3D.new()
		o.omni_range = 5.0
		o.light_energy = 0.0
		o.visible = false
		add_child(o)
		_lichter.push_back(o)


func _exit_tree() -> void:
	_da.erase(level.get_instance_id() if is_instance_valid(level) else 0)


static func liter(radius_: float) -> float:
	return pow(radius_, 3.0) * 4188.79


static func radius(liter_: float) -> float:
	return pow(liter_ / 4188.79, 1.0 / 3.0)


## Treibstoff mit der Menge einer Kugel vom Radius r. Voll: naechstes Teilchen nimmt ihn auf
func dazu(at: Vector3, v: Vector3, r: float, brennt := false) -> Tropfen:
	var w := Wasser.sprit(level)
	var menge := liter(r)
	var n := clampi(ceili(menge / KORN), 1, 8)
	var erster: Tropfen = null
	for k in n:
		var q := Vector3.ZERO if n == 1 else Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * r * 1.4
		var i := w.dazu(at + q, v, menge / n)
		var t: Tropfen = w.marken[i]
		if t == null:
			t = Tropfen.new()
			t.w = w
			t.i = i
			w.marken[i] = t
			tropfen.push_back(t)
		if brennt:
			_an(t)
		if erster == null:
			erster = t
	return erster


func _kugel(m: Material) -> MeshInstance3D:
	var x := MeshInstance3D.new()
	x.mesh = _form
	x.material_override = m
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.visibility_range_end = 45.0
	add_child(x)
	return x


func _an(t: Tropfen) -> void:
	if t.brennt or t.aussen or t.luft < 0.25:
		return
	t.brennt = true
	t.gross = maxf(t.gross, t.r)
	t.staerke = 0.15
	stats.entzuendet += 1


## Zuendquelle: alles im Umkreis faengt Feuer.
func zuenden(at: Vector3, weit: float) -> void:
	for t in tropfen:
		if t.p.distance_to(at) < weit + t.r:
			_an(t)


func brennt_bei(at: Vector3, weit: float) -> bool:
	return tropfen.any(func(t: Tropfen) -> bool: return t.brennt and t.p.distance_to(at) < weit + t.hitze())


## Schwere einer Schwerkraftplatte: nur sie laesst heisse Luft aufsteigen.
static func _schwere(p: Vector3) -> Vector3:
	var a := Vector3.ZERO
	for f in Forces.all:
		if f.kind != Forces.Kind.GRAVITY:
			continue
		var d := f.half - (f._inv * p).abs()
		a -= f.global_basis.y * smoothstep(0.0, f.falloff, minf(d.x, minf(d.y, d.z))) * f.strength
	return a


func _physics_process(dt: float) -> void:
	_tick += 1
	_stoss -= dt
	if tropfen.is_empty():
		for o in _lichter:
			o.visible = false
		return
	var pl := level.player
	var strahl := pl != null and pl.beam_on
	for i in range(tropfen.size() - 1, -1, -1):
		var t := tropfen[i]
		if t.i < 0: # im Nachbarn aufgegangen
			_weg(i)
			continue
		t.alt += dt
		if (_tick + i) % 20 == 0 or t.alt <= dt * 1.5:
			t.aussen = level.sight.room_at(t.p, 0.45) == "" if level.sight else false
		if strahl and Geometry3D.get_closest_point_to_segment(t.p, pl.beam_from, pl.beam_to).distance_to(t.p) < t.r + 0.12:
			_an(t)
		if t.brennt:
			_brennen(t, dt)
		else:
			t.luft = minf(1.0, t.luft + dt * 0.12) # das Abgas verteilt sich langsam
			t.staerke = 0.0
		if t.aussen:
			t.r -= dt * 0.03
			if t.r <= 0.012:
				stats.verdampft += 1
		if t.r <= 0.012:
			_weg(i)
			continue
		_zeigen(t)
	if _tick % 6 == 0:
		_nachbarn()
	_wirken()
	_leuchten()


func _brennen(t: Tropfen, dt: float) -> void:
	if t.aussen:
		t.brennt = false
		stats.erstickt += 1
		return
	var schwere := _schwere(t.p)
	var kraft := Forces.accel_at(t.p) - schwere
	# frische Luft: Stroemung, eigene Bewegung oder Auftrieb
	var wind := clampf(kraft.length() * 0.3 + t.v.length() * 0.45 + schwere.length() * 0.4, 0.0, 1.5)
	t.luft = clampf(t.luft + (wind * 0.5 - 1.0 / ATEM) * dt, 0.0, 1.0)
	if t.luft <= 0.0:
		t.brennt = false
		stats.erstickt += 1
		Fx.dust(t.p, Vector3.ZERO)
		return
	t.staerke = lerpf(t.staerke, clampf(0.3 + wind * 0.8, 0.0, 1.0) * smoothstep(0.0, 0.35, t.luft), minf(1.0, dt * 2.5))
	t.waerme = lerpf(t.waerme, clampf(wind * 1.1 - 0.12, 0.0, 1.0), minf(1.0, dt * 2.0))
	var hin := -schwere * 0.35 + kraft * 0.25 - t.v * 0.3
	t.zug = t.zug.lerp(hin.limit_length(1.0), minf(1.0, dt * 3.0))
	t.r -= dt * 0.0022 * (0.6 + wind * 1.6) * (t.r / maxf(t.gross, t.r)) # im Inneren brennt nichts
	if t.r <= 0.012:
		stats.verbrannt += 1


## Feuer springt ueber, nahe Flammen werden eine
func _nachbarn() -> void:
	var an := tropfen.filter(func(t: Tropfen) -> bool: return t.brennt and t.i >= 0)
	if an.is_empty():
		return
	for b in tropfen:
		if b.brennt or b.i < 0:
			continue
		for a: Tropfen in an:
			if a.p.distance_to(b.p) < a.hitze() * 1.25 + b.r:
				_an(b)
				break
	var vorn: Array[Tropfen] = []
	var menge := {}
	var summe := {}
	for t: Tropfen in an:
		var zu: Tropfen = null
		for o in vorn:
			if o.p.distance_to(t.p) < BEISAMMEN:
				zu = o
				break
		if zu == null:
			zu = t
			vorn.push_back(t)
			menge[t] = 0.0
			summe[t] = Vector3.ZERO
		menge[zu] += t.w.l[t.i]
		summe[zu] += t.p * t.w.l[t.i]
		if zu != t:
			t.gross = 0.0
	for o in vorn:
		o.gross = radius(menge[o])
		o.mitte = summe[o] / menge[o] - o.p


## Was eine Flamme anrichtet. Jedes Bild ist nur eine an der Reihe, sonst suchten alle zugleich alle Kabel ab.
func _wirken() -> void:
	var an := tropfen.filter(func(x: Tropfen) -> bool: return x.brennt and x.gross > 0.0)
	if an.is_empty():
		return
	var t: Tropfen = an[_tick % an.size()]
	var weit := t.hitze()
	var dt := float(an.size()) / Engine.physics_ticks_per_second
	for c: Cable in Cable.all.duplicate():
		var nah := false
		for k in range(0, c.pts.size(), 3):
			nah = nah or c.pts[k].distance_squared_to(t.p) < 1.5
		if nah:
			c.burn(t.p - Vector3.ONE * weit * 0.4, t.p + Vector3.ONE * weit * 0.4, dt * 0.25 * t.staerke)
	for l in Loot.all:
		if l.vent.length_squared() > 16.0 and not l.has_meta("brand") and l.global_position.distance_to(t.p) < weit + l.size:
			Flare._ignite(l)
	if level.player and _stoss <= 0.0 and level.player.chest.global_position.distance_to(t.p) < weit + 0.3:
		_stoss = 0.8 # der Marder zuckt zurueck
		level.player._impulse((level.player.chest.global_position - t.p).normalized() * 22.0)


func _weg(i: int) -> void:
	var t := tropfen[i]
	if t.i >= 0:
		t.w.weg(t.i)
	if t.flamme:
		t.flamme.queue_free()
	tropfen.remove_at(i)


func _zeigen(t: Tropfen) -> void:
	if not t.brennt:
		t.gross = 0.0
	if not t.brennt or t.gross <= 0.0:
		if t.flamme:
			t.flamme.visible = false
		return
	if t.flamme == null:
		if get_child_count() > FLAMMEN + LICHTER and tropfen.filter(func(x: Tropfen) -> bool: return x.flamme != null).size() >= FLAMMEN:
			return
		t.flamme = _kugel(_stoff)
		t.flamme.set_instance_shader_parameter("samen", randf())
	t.flamme.visible = true
	t.flamme.transform = Transform3D(Basis.from_scale(Vector3.ONE * t.hitze()), t.w.ort(t.i) + t.mitte)
	t.flamme.set_instance_shader_parameter("staerke", t.staerke)
	t.flamme.set_instance_shader_parameter("waerme", t.waerme)
	t.flamme.set_instance_shader_parameter("zug", t.zug)


## Drei Lichter fuer die naechsten Flammen, mehr ist auf kleinen Rechnern zu teuer.
func _leuchten() -> void:
	if _tick % 5 == 0:
		var hier: Vector3 = level.player.chest.global_position if level.player else Vector3.ZERO
		var an := tropfen.filter(func(t: Tropfen) -> bool: return t.brennt and t.gross > 0.0)
		an.sort_custom(func(a: Tropfen, b: Tropfen) -> bool: return a.p.distance_squared_to(hier) < b.p.distance_squared_to(hier))
		for k in LICHTER:
			_lichter[k].visible = k < an.size()
			if k < an.size():
				_lichter[k].set_meta("t", an[k])
	for o in _lichter:
		if o.visible:
			var t: Tropfen = o.get_meta("t")
			if t.i < 0:
				o.visible = false
				continue
			o.position = t.p
			o.light_color = Color(0.35, 0.55, 1.0).lerp(Color(1.0, 0.62, 0.3), t.waerme)
			o.light_energy = (0.35 + 2.6 * t.staerke) if t.brennt else 0.0

class_name Feuer
extends Node3D
## Feuer in Mikroschwerkraft. Regeln:
## - Auslaufender Treibstoff zieht sich zu Kugeln zusammen, die schweben, an Waenden haften und zusammenfliessen.
## - Heisse Luft steigt nicht auf. Eine Flamme ist deshalb eine ruhige blaue Kugel und erstickt nach einigen Sekunden an ihrem Abgas.
## - Luftzug fuehrt frische Luft zu: Im Leckstrahl, im Sog oder in Bewegung brennt sie gross und gelb und so lange, wie Treibstoff da ist.
## - Im Feld einer Schwerkraftplatte steigt heisse Luft auf, dort brennt es wie auf einem Planeten.
## - Draussen im Vakuum geht jede Flamme aus, und Treibstoff verdampft.
## - Feuer springt auf Tropfen, Lecks und undichte Tanks ueber und brennt Kabel durch.

class Tropfen:
	var p := Vector3.ZERO
	var v := Vector3.ZERO
	var r := 0.05                 ## Radius des Treibstoffs
	var brennt := false
	var luft := 1.0               ## frische Luft rund um die Flamme, 0: erstickt
	var staerke := 0.0
	var waerme := 0.0
	var zug := Vector3.ZERO
	var haftet := false
	var aussen := false
	var alt := 0.0
	var kugel: MeshInstance3D
	var flamme: MeshInstance3D

	func hitze() -> float:        ## so weit reicht die Flamme
		return r * 2.0 + 0.05 + 0.1 * staerke

const MOST := 28                  ## mehr Tropfen gibt es nicht, danach fliessen sie ineinander
const ATEM := 9.0                 ## Sekunden bis zum Ersticken in stiller Luft
const LICHTER := 3

var level: Level
var tropfen: Array[Tropfen] = []
var stats := {"entzuendet": 0, "erstickt": 0, "verbrannt": 0, "verdampft": 0}
var _tick := 0
var _lichter: Array[OmniLight3D] = []
var _stoff: ShaderMaterial
var _nass: StandardMaterial3D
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
	_nass = StandardMaterial3D.new()
	_nass.albedo_color = Color(0.86, 0.5, 0.36, 0.72)
	_nass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_nass.roughness = 0.06
	_nass.metallic_specular = 0.7
	for k in LICHTER:
		var o := OmniLight3D.new()
		o.omni_range = 5.0
		o.light_energy = 0.0
		o.visible = false
		add_child(o)
		_lichter.push_back(o)


func _exit_tree() -> void:
	_da.erase(level.get_instance_id() if is_instance_valid(level) else 0)


## Ein Tropfen Treibstoff. Ist die Zahl erschoepft, nimmt ihn der naechste auf.
func dazu(at: Vector3, v: Vector3, r: float, brennt := false) -> Tropfen:
	if tropfen.size() >= MOST:
		var best: Tropfen = null
		for t in tropfen:
			if best == null or t.p.distance_squared_to(at) < best.p.distance_squared_to(at):
				best = t
		best.r = minf(pow(pow(best.r, 3.0) + pow(r, 3.0), 1.0 / 3.0), 0.22)
		return best
	var t := Tropfen.new()
	t.p = at
	t.v = v
	t.r = r
	t.kugel = _kugel(_nass)
	t.flamme = _kugel(_stoff)
	t.flamme.visible = false
	t.flamme.set_instance_shader_parameter("samen", randf())
	tropfen.push_back(t)
	if brennt:
		_an(t)
	_zeigen(t)
	return t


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
		_bewegen(t, dt, i)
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


func _bewegen(t: Tropfen, dt: float, i: int) -> void:
	t.alt += dt
	if (_tick + i) % 20 == 0 or t.alt <= dt:
		t.aussen = level.sight.room_at(t.p, 0.45) == "" if level.sight else false
	if t.haftet:
		return
	var a := Forces.accel_at(t.p)
	t.v = (t.v + a * dt) * (1.0 - 0.25 * dt)
	t.v = t.v.limit_length(4.0)
	var nach := t.p + t.v * dt
	if (_tick + i) % 2 == 0 and t.v.length() > 0.02:
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(t.p, nach + t.v.normalized() * (t.r + t.v.length() * dt), Player.LAYER_WORLD))
		if h:
			if t.v.length() < 1.2: # langsam: er bleibt als Kuppel haften
				t.haftet = true
				nach = (h.position as Vector3) + (h.normal as Vector3) * t.r * 0.35
				t.v = Vector3.ZERO
			else:
				t.v = t.v.bounce(h.normal) * 0.35
				nach = t.p
	t.p = nach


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
	t.r -= dt * 0.0022 * (0.6 + wind * 1.6)
	if t.r <= 0.012:
		stats.verbrannt += 1


## Tropfen fliessen zusammen, Feuer springt ueber.
func _nachbarn() -> void:
	for i in range(tropfen.size() - 1, 0, -1):
		var a := tropfen[i]
		for k in i:
			var b := tropfen[k]
			var weit := a.p.distance_to(b.p)
			if weit < (a.r + b.r) * 0.85:
				var ma := pow(a.r, 3.0)
				var mb := pow(b.r, 3.0)
				if not b.haftet:
					b.p = (a.p * ma + b.p * mb) / (ma + mb)
					b.v = (a.v * ma + b.v * mb) / (ma + mb)
				b.r = minf(pow(ma + mb, 1.0 / 3.0), 0.22)
				b.luft = maxf(a.luft, b.luft)
				if a.brennt:
					_an(b)
				_weg(i)
				break
			if a.brennt != b.brennt and weit < (a if a.brennt else b).hitze() * 1.25 + (b if a.brennt else a).r:
				_an(b if a.brennt else a)


## Was eine Flamme anrichtet. Jedes Bild ist nur eine an der Reihe, sonst suchten alle zugleich alle Kabel ab.
func _wirken() -> void:
	var an := tropfen.filter(func(x: Tropfen) -> bool: return x.brennt)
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
	tropfen[i].kugel.queue_free()
	tropfen[i].flamme.queue_free()
	tropfen.remove_at(i)


func _zeigen(t: Tropfen) -> void:
	var zittern := 1.0 + 0.05 * sin(t.alt * 4.0 + t.p.x * 7.0)
	t.kugel.transform = Transform3D(Basis.from_scale(Vector3(t.r * zittern, t.r / zittern, t.r)), t.p)
	t.flamme.visible = t.brennt
	if t.brennt:
		t.flamme.transform = Transform3D(Basis.from_scale(Vector3.ONE * t.hitze()), t.p)
		t.flamme.set_instance_shader_parameter("staerke", t.staerke)
		t.flamme.set_instance_shader_parameter("waerme", t.waerme)
		t.flamme.set_instance_shader_parameter("zug", t.zug)


## Drei Lichter fuer die naechsten Flammen, mehr ist auf kleinen Rechnern zu teuer.
func _leuchten() -> void:
	if _tick % 5 == 0:
		var hier: Vector3 = level.player.chest.global_position if level.player else Vector3.ZERO
		var an := tropfen.filter(func(t: Tropfen) -> bool: return t.brennt)
		an.sort_custom(func(a: Tropfen, b: Tropfen) -> bool: return a.p.distance_squared_to(hier) < b.p.distance_squared_to(hier))
		for k in LICHTER:
			_lichter[k].visible = k < an.size()
			if k < an.size():
				_lichter[k].set_meta("t", an[k])
	for o in _lichter:
		if o.visible:
			var t: Tropfen = o.get_meta("t")
			o.position = t.p
			o.light_color = Color(0.35, 0.55, 1.0).lerp(Color(1.0, 0.62, 0.3), t.waerme)
			o.light_energy = (0.35 + 2.6 * t.staerke) if t.brennt else 0.0

class_name Stichflamme
extends Node3D
## Brennender Strahl aus einer Leitung oder einem Tank. Trifft er auf eine Flaeche, laeuft das Feuer dort flach auseinander:
## Ohne Schwere folgt es dem Schwung des Strahls, nicht der heissen Luft. Es heizt, was es trifft, und hinterlaesst Russ.
## Endet die Quelle, faellt die Flamme in sich zusammen.

const WEIT := 3.8                    ## m, so lang wird sie im Freien
const TEPPICH := 2.8                 ## m, so weit laeuft sie an einer Wand auseinander
const BLAETTER := 3
const RUSS := 8                      ## Flecken je Ort, danach verschwindet der aelteste
const HAFT := 3.0                    ## s brennt etwas nach, das im Strahl war
const MITNEHMEN := 5                 ## so viele Teile ziehen gleichzeitig Flammen nach

var level: Level
var quelle: Node3D                   ## der Strahl folgt ihr
var lage := Transform3D.IDENTITY     ## im Koerper der Quelle, Y ist die Strahlrichtung
var weit := WEIT
var kraft := 0.0
var treffer := {}                    ## leer: sie brennt frei aus
var laenge := WEIT
var _aus := false
var _blatt: MeshInstance3D
var _koepfe: Array[MeshInstance3D] = [] ## Querschnitte fuer den Blick von vorn
var _teppich: Node3D
var _stoffe: Array[ShaderMaterial] = []
var _rand := PackedFloat32Array()
var _soll := PackedFloat32Array()
var _funken: GPUParticles3D
var _licht: OmniLight3D
var _russ: Decal
var _takt := 0
var _t := 0.0
var _stoss := 0.0
var _brennt := {}                    ## Loot -> [Zunge, Rest in s]

static var _rausch: Texture2D
static var _stoff: ShaderMaterial
static var _kopfstoff: ShaderMaterial
static var _quad: ArrayMesh
static var _flaeche: PlaneMesh
static var _fleck: Texture2D
static var _flecken: Array[Decal] = []


static func an(l: Level, q: Node3D, lage_ := Transform3D.IDENTITY, weit_ := WEIT) -> Stichflamme:
	var s := Stichflamme.new()
	s.level = l
	s.quelle = q
	s.lage = lage_
	s.weit = weit_
	l.add_child(s)
	return s


## Kachelbares Rauschen, einmal gerechnet und von allen Flammen benutzt
static func rauschen() -> Texture2D:
	if _rausch == null:
		var f := FastNoiseLite.new()
		f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		f.frequency = 0.022
		f.fractal_octaves = 3
		f.fractal_gain = 0.45
		var b := f.get_seamless_image(256, 256)
		b.generate_mipmaps()
		_rausch = ImageTexture.create_from_image(b)
	return _rausch


static func zunge() -> MeshInstance3D:
	if _quad == null:
		_stoff = ShaderMaterial.new()
		_stoff.shader = preload("res://world/flamme.gdshader")
		_stoff.set_shader_parameter("rauschen", rauschen())
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			s.set_uv(Vector2(q.x, 1.0 - q.y))
			s.add_vertex(Vector3(q.x - 0.5, q.y, 0))
		_quad = s.commit()
	var m := MeshInstance3D.new()
	m.mesh = _quad
	m.material_override = _stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-1.2, -0.3, -1.2), Vector3(2.4, 4.6, 2.4)) # der Shader baut das Blatt selbst auf
	m.set_instance_shader_parameter("samen", randf())
	return m


func _ready() -> void:
	set_meta("buendel", true) # kein schneidbares Teil
	_blatt = zunge()
	add_child(_blatt)
	if _kopfstoff == null:
		_kopfstoff = ShaderMaterial.new()
		_kopfstoff.shader = preload("res://world/flammenkopf.gdshader")
		_kopfstoff.set_shader_parameter("rauschen", rauschen())
	for k in 4:
		var x := zunge()
		x.material_override = _kopfstoff
		x.custom_aabb = AABB(Vector3.ONE * -0.8, Vector3.ONE * 1.6)
		_koepfe.push_back(x)
		add_child(x)
	_teppich = Node3D.new()
	add_child(_teppich)
	if _flaeche == null:
		_flaeche = PlaneMesh.new()
		_flaeche.size = Vector2.ONE * TEPPICH * 2.0
		_flaeche.subdivide_width = 26
		_flaeche.subdivide_depth = 26
	_rand.resize(16)
	_soll.resize(16)
	var samen := randf()
	for k in BLAETTER:
		var m := MeshInstance3D.new()
		m.mesh = _flaeche
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.custom_aabb = AABB(Vector3(-TEPPICH, -0.1, -TEPPICH), Vector3(TEPPICH * 2, 0.9, TEPPICH * 2))
		var s := ShaderMaterial.new()
		s.shader = preload("res://world/wandfeuer.gdshader")
		s.set_shader_parameter("rauschen", rauschen())
		s.set_shader_parameter("hoehe", k / float(BLAETTER - 1))
		s.set_shader_parameter("samen", samen + k * 0.37)
		m.material_override = s
		_stoffe.push_back(s)
		_teppich.add_child(m)
	_teppich.visible = false
	_funken = Fx.me._make(56, 1.5, Color(1.0, 0.5, 0.14), 0.014, 5.0, 8.0)
	_funken.get_parent().remove_child(_funken)
	_funken.one_shot = false
	_funken.explosiveness = 0.0
	var pm := _funken.process_material as ParticleProcessMaterial
	pm.spread = 24.0
	pm.turbulence_enabled = true # Funken tanzen in der heissen Luft
	pm.turbulence_noise_strength = 1.4
	pm.turbulence_noise_scale = 2.2
	add_child(_funken)
	_funken.emitting = true
	_licht = OmniLight3D.new()
	_licht.light_color = Color(1.0, 0.56, 0.22)
	_licht.omni_range = 9.0
	add_child(_licht)
	_folgen()
	_messen()


func _folgen() -> void:
	global_transform = (quelle.global_transform * lage).orthonormalized()


func _physics_process(dt: float) -> void:
	_takt += 1
	_t += dt
	_stoss -= dt
	if not _aus and (not is_instance_valid(quelle) or not quelle.is_inside_tree() or quelle.is_queued_for_deletion()):
		aus()
	if not _aus:
		_folgen()
		if _takt % 10 == 0:
			_messen()
		if _takt % 4 == 0:
			_wirken(4.0 * dt)
	kraft = move_toward(kraft, 0.0 if _aus else 1.0, dt * (1.6 if _aus else 5.0))
	_nachbrennen(dt)
	if _aus and kraft <= 0.0 and _brennt.is_empty():
		queue_free()
		return
	_zeigen(dt)


func aus() -> void:
	_aus = true
	_funken.emitting = false


## Wo trifft sie auf, und wie weit kann das Feuer dort in jede Richtung laufen?
func _messen() -> void:
	var raum := get_world_3d().direct_space_state
	var y := global_basis.y
	treffer = raum.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + y * 0.12, global_position + y * weit, Player.LAYER_WORLD))
	laenge = weit
	if treffer.is_empty():
		return
	var n: Vector3 = treffer.normal
	var o: Vector3 = treffer.position
	laenge = maxf(0.25, global_position.distance_to(o))
	var schraeg := y - n * y.dot(n)
	var x := (schraeg if schraeg.length() > 0.05 else n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT)).normalized()
	_teppich.global_transform = Transform3D(Basis(x, n, x.cross(n)), o)
	var druck := (1.0 - 0.45 * laenge / WEIT) * weit / WEIT
	for s in _stoffe:
		s.set_shader_parameter("zug", Vector2(schraeg.length(), 0.0))
	for k in 16:
		var w := TAU * k / 16.0
		var hin: Vector3 = _teppich.global_basis * Vector3(cos(w), 0, sin(w))
		var r := TEPPICH * druck * (1.0 + 0.45 * schraeg.length() * cos(w))
		r = minf(r, TEPPICH)
		var von := o + n * 0.12
		var h := raum.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + hin * r, Player.LAYER_WORLD))
		if h:
			r = von.distance_to(h.position)
		for teil: float in [1.0, 0.66, 0.33]: # ueber eine Kante hinaus traegt die Wand es nicht
			var p := von + hin * r * teil
			if raum.intersect_ray(PhysicsRayQueryParameters3D.create(p, p - n * 0.5, Player.LAYER_WORLD)):
				r *= teil
				break
			elif teil == 0.33:
				r *= 0.25
		_soll[k] = maxf(r, 0.12)


func _zeigen(dt: float) -> void:
	var flackern := 0.88 + 0.12 * sin(_t * 31.0) * sin(_t * 17.3)
	_blatt.set_instance_shader_parameter("laenge", laenge * (0.35 + 0.65 * kraft))
	_blatt.set_instance_shader_parameter("wand", 1.0 if treffer.size() else 0.0)
	_blatt.set_instance_shader_parameter("kraft", kraft)
	for k in _koepfe.size():
		var y := 0.2 + 0.23 * k
		_koepfe[k].position = Vector3(0, laenge * y, 0)
		_koepfe[k].set_instance_shader_parameter("groesse", 0.05 + 0.5 * y * minf(laenge, 3.2) / 3.2)
		_koepfe[k].set_instance_shader_parameter("heiss", 1.1 - y)
		_koepfe[k].set_instance_shader_parameter("kraft", kraft * 0.45)
	_teppich.visible = treffer.size() > 0
	if _teppich.visible:
		for k in 16:
			_rand[k] = lerpf(_rand[k], _soll[k], minf(1.0, dt * 2.8))
		for s in _stoffe:
			s.set_shader_parameter("rand", _rand)
			s.set_shader_parameter("kraft", kraft)
		_licht.global_position = treffer.position + treffer.normal * 0.7
		_russen(dt)
	else:
		_rand.fill(0.0)
		_licht.position = Vector3(0, laenge * 0.45, 0)
	_licht.light_energy = 7.0 * kraft * flackern


## Russ waechst, solange es brennt, und bleibt danach.
func _russen(dt: float) -> void:
	if _aus:
		return
	if _russ == null or not is_instance_valid(_russ) or _russ.global_position.distance_to(treffer.position) > 0.6:
		if _fleck == null:
			_fleck = _fleckbild()
		_russ = Decal.new()
		_russ.set_meta("buendel", true)
		_russ.texture_albedo = _fleck
		_russ.size = Vector3(TEPPICH * 1.7, 0.5, TEPPICH * 1.7)
		_russ.upper_fade = 0.1
		_russ.lower_fade = 0.1
		_russ.normal_fade = 0.0
		_russ.albedo_mix = 0.0
		_russ.distance_fade_enabled = true
		_russ.distance_fade_begin = 22.0
		level.add_child(_russ)
		_russ.global_transform = _teppich.global_transform
		_flecken = _flecken.filter(func(d: Variant) -> bool: return is_instance_valid(d))
		_flecken.push_back(_russ)
		if _flecken.size() > RUSS:
			_flecken.pop_front().queue_free()
	_russ.albedo_mix = minf(0.95, _russ.albedo_mix + dt * 0.2)


static func _fleckbild() -> Texture2D:
	var r := rauschen().get_image()
	r.decompress()
	var b := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := Vector2(x - 63.5, y - 63.5).length() / 63.5
			var n := r.get_pixel(x * 2, y * 2).r
			b.set_pixel(x, y, Color(0.02, 0.017, 0.015, clampf((1.0 - d * (0.75 + n * 0.7)) * 1.7, 0.0, 1.0) if d < 1.0 else 0.0))
	return ImageTexture.create_from_image(b)


## Steht p im Feuer?
func trifft(p: Vector3, dick := 0.0) -> bool:
	if kraft < 0.3:
		return false
	var q := global_transform.affine_inverse() * p
	if q.y > 0.0 and q.y < laenge and Vector2(q.x, q.z).length() < 0.06 + 0.4 * q.y / WEIT + dick:
		return true
	if treffer.is_empty():
		return false
	var w := _teppich.global_transform.affine_inverse() * p
	return w.y > -0.1 and w.y < 0.4 + dick and Vector2(w.x, w.z).length() < _rand[posmod(roundi(atan2(w.z, w.x) / TAU * 16.0), 16)] * 0.7 + dick


func _wirken(dt: float) -> void:
	var y := global_basis.y
	var ende := global_position + y * laenge
	Feuer.bei(level).zuenden(global_position + y * minf(0.6, laenge), 0.45)
	if treffer.size():
		Feuer.bei(level).zuenden(ende, _rand[0] * 0.5)
	for c: Cable in Cable.all.duplicate(): # im Strahl brennt ein Kabel sofort durch, am Rand des Wandfeuers dauert es
		for k in range(0, c.pts.size(), 3):
			if trifft(c.pts[k], 0.08):
				c.burn(c.pts[k] - y * 0.12, c.pts[k] + y * 0.12, dt * 0.12)
				break
	var pl := level.player
	if pl and _stoss <= 0.0 and trifft(pl.chest.global_position, 0.25):
		_stoss = 0.8 # der Marder zuckt zurueck
		var weg := pl.chest.global_position - Geometry3D.get_closest_point_to_segment(pl.chest.global_position, global_position, ende)
		pl._impulse(((weg.normalized() if weg.length() > 0.03 else Vector3.ZERO) + y * 0.6).normalized() * 45.0)
	for l in Loot.all:
		if l.freeze or not trifft(l.global_position, minf(l.size * 0.5, 0.5)):
			continue
		if l.vent.length_squared() > 16.0 and not l.has_meta("brand"):
			Flare._ignite(l)
		elif _brennt.has(l):
			_brennt[l][1] = HAFT
		elif _brennt.size() < MITNEHMEN and not l.has_meta("zunge"):
			var z := zunge()
			add_child(z)
			l.set_meta("zunge", true)
			_brennt[l] = [z, HAFT]


## Was im Strahl war, zieht noch eine Weile Flammen hinter sich her.
func _nachbrennen(dt: float) -> void:
	for l: Variant in _brennt.keys():
		var q: Array = _brennt[l]
		q[1] -= dt
		if not is_instance_valid(l) or q[1] <= 0.0:
			if is_instance_valid(l):
				l.remove_meta("zunge")
			q[0].queue_free()
			_brennt.erase(l)
			continue
		var it := l as Loot
		var b := it.global_transform * it.mesh_i.transform * it.mesh_i.mesh.get_aabb()
		var im := not _aus and trifft(it.global_position, 0.5)
		var hin := global_basis.y if im else -it.linear_velocity
		if hin.length() < 0.15: # in stiller Luft steht sie nur kurz ab
			hin = (it.global_basis.x + it.global_basis.y).normalized() * 0.15
		var dick := clampf(b.get_longest_axis_size(), 0.25, 1.3)
		(q[0] as Node3D).global_transform = Transform3D(MeshKit.basis_y(hin.normalized()), b.get_center())
		(q[0] as MeshInstance3D).set_instance_shader_parameter("laenge", dick * clampf(0.7 + hin.length() * 0.35, 0.7, 1.6))
		(q[0] as MeshInstance3D).set_instance_shader_parameter("dicke", clampf(dick * 1.1, 0.4, 1.4))
		(q[0] as MeshInstance3D).set_instance_shader_parameter("kraft", minf(1.0, q[1] / HAFT * 1.6))


func _exit_tree() -> void:
	for l: Variant in _brennt:
		if is_instance_valid(l):
			l.remove_meta("zunge")

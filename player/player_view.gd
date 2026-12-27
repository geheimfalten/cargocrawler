class_name PlayerView
extends Node3D
## Zeichnet den Marder: zwei Koerper, Taille, Kopf, vier IK-Glieder, Schwanz, Duesenflammen.

const SOHLE_TIER := 0.012      ## Hoehe des Pfotengelenks ueber den Ballen beim Marder ohne Anzug
const BIEGUNG := 0.62           ## rad je Schwanzglied

var p: Player
var look_at_point := Vector3.ZERO
var _m := {}
var buehne := false              ## Vorschaubild in der Auswahl: keine eigenen Tasten
var _auswahl: Auswahl
var geste_k := -1               ## diese Pfote fuehrt gerade der Rucksack (tragesack.gd), -1: keine
var geste_w := 0.0
var geste := {}                 ## Haltung aus stopfgeste.gd, im Brustraum: Pfote, Ellbogen, Schulter, Blick
var _sohle: Array = [0.036, 0.036]
var _muffe: Array[MeshInstance3D] = []   ## Stoffmuffe mit Polster auf Ellbogen und Knie
var _hand := [[], [], [], []]      ## je Glied: offene Pfote, zugreifende Pfote
var regung: Regung              ## Zehen, Schultern, Taille
var _kipp := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var _flach: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY, Basis.IDENTITY, Basis.IDENTITY]  ## Pfoten ohne Abrollen
var _zeh_alt: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _h_dreh := Basis.IDENTITY   ## Becken, wie es gezeichnet wird
var _h_weg := Vector3.ZERO      ## so weit ist das Becken gezeichnet verschoben
var greiffeld: Greiffeld      ## leuchtende Pfoten in der Luft
var gemuet: Gemuet            ## Versuch: Zustaende und Schluesselposen, nur gezeichnet
var _lagen_haar := 1.0
var fell: Fell                  ## Haarschichten und ihre Physik
var _tail: MultiMeshInstance3D
var _tail_mat: ShaderMaterial
var _seg: Array = []
var _flames: Array[Strahl] = []
var _head_b := Basis.IDENTITY
var _lampe_b := Basis.IDENTITY
var _ear_v := Vector2.ZERO
var _ear := Vector2.ZERO
var _head_last := Basis.IDENTITY
var _blink := 2.0
var _spread: Array[float] = [0.0, 0.0, 0.0, 0.0]
var skin: ShaderMaterial
var lamp: SpotLight3D
var beam: MeshInstance3D
var beam_light: OmniLight3D


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	skin = Look.skin()
	skin.shader.code = Regung.im_shader(_mit_haaren(skin.shader.code), "onor = NORMAL;")
	regung = Regung.new(p)
	gemuet = Gemuet.new(p)
	greiffeld = Greiffeld.new(p)
	add_child(greiffeld)
	if buehne:
		gemuet.an = false
	for key: String in ["chest", "waist", "pelvis", "neck", "head", "ear_l", "ear_r"]:
		_m[key] = _mi(null, skin)
	for s in 2:
		_m["lid%d" % s] = _mi(null, skin)
	for k in 4:
		_seg.push_back([_mi(null, skin), _mi(null, skin), _mi(null, skin)])
		_muffe.push_back(_mi(null, skin))
		for i in 2:
			(_seg[k][i] as MeshInstance3D).set_instance_shader_parameter("haar", 1.0)
	_tail_mat = ShaderMaterial.new()
	var ts := Shader.new()
	ts.code = Look.faded((load("res://player/tail.gdshader") as Shader).code)
	_tail_mat.shader = ts
	_tail = MultiMeshInstance3D.new()
	_tail.multimesh = Fell._stapel(Figure.tail_tube(p.bau))
	_tail.material_override = _tail_mat
	add_child(_tail)
	fell = Fell.new(p)
	fell.schwanz = _tail_mat
	fell.schwanz_mm = _tail.multimesh
	if not fell.an:
		_tail.multimesh.visible_instance_count = 1
		_tail_mat.set_shader_parameter("lagen", 1.0)
	else:
		for key: String in ["neck", "head", "ear_l", "ear_r", "chest", "waist", "pelvis"]:
			fell.dazu(_m[key], Vector3(0, 0, -0.1) if key == "head" else Vector3.ZERO)
		for k in 4:
			for i in 3:
				fell.dazu(_seg[k][i], Vector3(0, -0.2, 0) if i < 2 else Vector3.ZERO, 1.0 if i < 2 else 0.0)
	for k in 6:
		var f := Strahl.neu(Strahl.Art.MARDER if k < 2 else Strahl.Art.MARDER_KLEIN)
		add_child(f)
		_flames.push_back(f)
	lamp = SpotLight3D.new()
	lamp.light_color = Color(0.92, 0.96, 1.0)
	lamp.light_energy = 3.2
	lamp.spot_range = 15.0
	lamp.spot_angle = 36.0
	lamp.spot_angle_attenuation = 1.2
	lamp.shadow_enabled = true
	lamp.shadow_bias = 0.08
	lamp.shadow_normal_bias = 2.0
	add_child(lamp)
	if not buehne:
		add_child(Rundlicht.neu(p))
	var bm := CylinderMesh.new()
	bm.top_radius = 0.011
	bm.bottom_radius = 0.006
	bm.height = 1.0
	bm.radial_segments = 8
	bm.rings = 1
	beam = _mi(bm, Look.glow(Color("7ff5ea"), 5.0))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_light = OmniLight3D.new()
	beam_light.light_color = Color("7ff5ea")
	beam_light.omni_range = 3.5
	add_child(beam_light)
	_head_b = p.chest.global_basis
	_lampe_b = _head_b
	_kleiden()


func _unhandled_key_input(e: InputEvent) -> void:
	var k := e as InputEventKey
	if buehne or not (k.pressed and not k.echo and k.keycode in [KEY_F3, KEY_P]):
		return
	if _auswahl == null:
		_auswahl = Auswahl.new(p, self)
		add_child(_auswahl)
	_auswahl.auf()


## Nach einem Wechsel des Koerpers
func neu_kleiden() -> void:
	_kleiden()


## Stoff (Rauheit um 0.85) bekommt Gewebe und Schmutz statt blanker Kratzer.
## Feine Straehnen auf allem Fell (Leuchten 0.011 im Netz markiert es). haar: 0 entlang Z (Rumpf, Kopf), 1 entlang Y (Glieder).
static func _mit_haaren(code: String) -> String:
	code = code.replace("void vertex()", "instance uniform float haar = 0.0;\nvoid vertex()")
	code = code.replace("bare *= step(UV.x, 0.01);", "bare *= step(UV.x, 0.01) * step(UV2.y, 0.78);")
	return code.replace("	float metal = UV2.x;", """	if (UV.x < 0.005 && abs(UV2.y - 0.85) < 0.05) {
		vec3 st = opos / tex_scale;
		float nah = 1.0 - smoothstep(0.7, 1.8, length(VERTEX));
		vec3 gw = vec3(texture(grunge, st.zy * 9.0).b, texture(grunge, st.xz * 9.0).b, texture(grunge, st.xy * 9.0).b);
		vec3 fl = vec3(texture(grunge, st.zy * 1.1).r, texture(grunge, st.xz * 1.1).r, texture(grunge, st.xy * 1.1).r);
		base *= 1.0 + (dot(gw, w) - 0.5) * 0.7 * nah;
		base *= mix(vec3(1.0), vec3(0.62, 0.56, 0.47), smoothstep(0.3, 0.75, dot(fl, w)) * 0.75);
	}
	float weit = length(VERTEX);
	// Schnurrhaare (Rauheit 0.73) sind von weitem duenner als ein Bildpunkt und wuerden nur flimmern
	if (abs(UV.x - 0.011) < 0.002 && abs(UV2.y - 0.73) < 0.005 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < smoothstep(0.9, 1.5, weit)) discard;
	if (abs(UV.x - 0.011) < 0.002 && UV2.y > 0.9) {
		vec3 o = opos / tex_scale;
		vec2 quer = haar > 0.5 ? o.xz : o.xy;
		float lang = haar > 0.5 ? o.y : o.z;
		vec2 wq = haar > 0.5 ? w.zx : w.yx;
		wq /= wq.x + wq.y + 0.001;
		float welle = 0.004 * sin(lang * 38.0 + quer.x * 31.0 + quer.y * 23.0);
		float s1 = texture(grunge, vec2((quer.x + welle) * 11.0, lang * 1.3)).b * wq.x + texture(grunge, vec2((quer.y + welle) * 11.0, lang * 1.3)).b * wq.y;
		float s2 = texture(grunge, vec2((quer.x + welle) * 4.0, lang * 0.7 + 0.37)).b * wq.x + texture(grunge, vec2((quer.y + welle) * 4.0, lang * 0.7 + 0.37)).b * wq.y;
		base *= clamp(1.0 + (s1 - 0.5) * 1.5 * (1.0 - 0.85 * smoothstep(0.8, 2.2, weit)) + (s2 - 0.5) * 0.9 * (1.0 - 0.6 * smoothstep(1.2, 3.0, weit)), 0.45, 1.6);
	}
	float metal = UV2.x;""")


## Netze, Schwanz und Fell der gewaehlten Figur. Die Masse dazu hat p.bau.
func _kleiden() -> void:
	var id := p.figur if p.figur != "" else Figure.wahl()
	var bau := p.bau
	var d := Figure.parts(id)
	fell.vorbereiten(d, bau)
	for key: String in ["chest", "waist", "pelvis", "neck", "head", "ear_l", "ear_r"]:
		(_m[key] as MeshInstance3D).mesh = d.get(key)
	for s in 2:
		(_m["lid%d" % s] as MeshInstance3D).mesh = d.get("lid")
	for k in 4:
		var f := k < 2
		var r := "_r" if k % 2 == 1 else "_l"
		var namen := [("arm" if f else "thigh") + r, ("forearm" if f else "shin") + r, ("hand" if f else "foot") + r]
		for i in 3:
			(_seg[k][i] as MeshInstance3D).mesh = d.get(namen[i])
			(_seg[k][i] as MeshInstance3D).remove_meta("ok")
		_muffe[k].mesh = d.get("beuge_arm" if f else "beuge_knie")
		_hand[k] = [d.get(namen[2]), d.get("griff" + r, d.get(namen[2])) if f else d.get(namen[2])]
	regung.neu("" if p.v1 else id)
	_sohle = [SOHLE_TIER, SOHLE_TIER] if id == "tier" else bau.sohle
	for k in 4:
		_zehen(k, &"zeh_ort", Vector2(regung.gelenk(k < 2), -float(_sohle[0 if k < 2 else 1])))
		_zehen(k, &"zehen", Vector3.ZERO)
		_zeh_alt[k] = Vector3.ZERO
	_tail.multimesh.mesh = Figure.tail_tube(bau)
	_tail_mat.set_shader_parameter("marder", bau.schwanz_farben.size() < 3)
	for k in 3:
		if bau.schwanz_farben.size() >= 3:
			var c: Color = bau.schwanz_farben[k]
			_tail_mat.set_shader_parameter("farbe%d" % k, Vector3(pow(c.r, 2.2), pow(c.g, 2.2), pow(c.b, 2.2)))
	_tail_mat.set_shader_parameter("laenge", bau.haar)
	_tail_mat.set_shader_parameter("raster", Vector2(330.0 * bau.schwanz_laenge, 150.0 * Figure.schwanz_dick(bau) / 0.08))
	fell.glatter_schwanz = bau.haar < 0.002
	fell.stoff.set_shader_parameter("laenge", 0.013 if bau.marder else clampf(0.013 * bau.kopf_g, 0.005, 0.016))
	fell.neu()
	gemuet.neu(id)
	_lagen_haar = 1.0


## Gestraeubtes Fell: laengere Haare an Koerper und Schwanz
func _haare(f: float) -> void:
	f = clampf(f, 0.8, 2.3)
	if absf(f - _lagen_haar) < 0.01:
		return
	_lagen_haar = f
	var bau := p.bau
	fell.stoff.set_shader_parameter("laenge", (0.013 if bau.marder else clampf(0.013 * bau.kopf_g, 0.005, 0.016)) * f)
	if not fell.glatter_schwanz:
		_tail_mat.set_shader_parameter("laenge", bau.haar * f)


## Wert fuer Pfote und Fell darauf
func _zehen(k: int, name_: StringName, wert: Variant) -> void:
	var pw: MeshInstance3D = _seg[k][2]
	pw.set_instance_shader_parameter(name_, wert)
	for q in pw.get_children():
		(q as GeometryInstance3D).set_instance_shader_parameter(name_, wert)


func _mi(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	add_child(m)
	return m


func _process(dt: float) -> void:
	var f := Engine.get_physics_interpolation_fraction()
	var c := p.chest.get_global_transform_interpolated()
	var h := p.pelvis.get_global_transform_interpolated()
	regung.schritt(dt)
	var str := regung.streck
	_h_weg = h.basis.z.normalized() * str * 0.04 * p.bau.abstand
	if p.gang.an: # der Ruecken arbeitet mit den Beinen, die Huefte wiegt sich
		str = p.gang.streck
		var hb := h.basis.orthonormalized()
		_h_weg = (hb.z * str * 0.07 + hb.x * p.gang.wiege * 0.05 + hb.y * minf(str, 0.0) * -0.03) * p.bau.abstand
		h.basis = h.basis * Basis(Vector3.RIGHT, str * 0.11) * Basis(Vector3.BACK, p.gang.wiege * -0.1)
	var mut := gemuet.an
	if mut:
		gemuet.schritt(dt, fell.funken)
		_haare(gemuet.w.haar)
		var hb := p.pelvis.get_global_transform_interpolated().basis.orthonormalized()
		str = gemuet.w.streck
		_h_weg = (hb.z * str * 0.11 + hb.x * p.gang.wiege * 0.05 + hb.y * (float(gemuet.w.heben) * 0.05 + minf(str, 0.0) * -0.03)) * p.bau.abstand
		var zi := gemuet.zittern(0)
		h.basis = hb * Basis(Vector3.RIGHT, str * 0.2) * Basis(Vector3.BACK, p.gang.wiege * -0.1) * Basis.from_euler(zi)
		c.basis = c.basis * Basis.from_euler(gemuet.zittern(1) * 0.7)
	_h_dreh = h.basis
	var lang := 1.0 # Taille: so viel laenger als in Ruhe
	_m.chest.global_transform = c
	# Taille und Hals aus den Nachbarn mitteln
	var bau := p.bau
	var a := c * Vector3(0, 0, 0.17 * bau.rumpf if bau.marder else bau.gelenk - bau.abstand * 0.12)
	var b := h * Vector3(0, 0, -0.14 * bau.rumpf if bau.marder else bau.gelenk - bau.abstand * 0.88)
	lang = 1.0 + _h_weg.dot((b - a).normalized()) / maxf(a.distance_to(b), 0.08 * bau.rumpf)
	b += _h_weg
	h.origin += _h_weg
	_m.pelvis.global_transform = h
	c = c.orthonormalized()
	h = h.orthonormalized()
	var wb := c.basis.slerp(h.basis, 0.5).orthonormalized()
	_m.waist.global_transform = Transform3D(Basis.looking_at((a - b).normalized(), wb.y) if a.distance_to(b) > 0.02 else wb, (a + b) * 0.5 - c.basis.y * str * (0.05 if mut else (0.03 if p.gang.an else 0.012)) * bau.dicke)
	if str != 0.0 or mut:
		lang = clampf(lang, 0.88 if mut else 0.9, 1.14 if mut else 1.1)
		var quer := 1.0 / sqrt(lang) * (gemuet.bauch() if mut else 1.0)
		_m.waist.global_basis = (_m.waist.global_basis as Basis) * Basis.from_scale(Vector3(quer, quer, lang))
	_head(dt, c)
	greiffeld.schritt(dt)
	for k in 4:
		_limb(k, f, dt)
	_draw_tail(f, h)
	# Kamera sehr nah: Figur durchscheinend, damit man noch etwas sieht
	var near := get_viewport().get_camera_3d().global_position.distance_to(c.origin.lerp(h.origin, 0.4))
	var fade := 0.72 * smoothstep(1.35 * bau.gross, 0.7 * bau.gross, near)
	skin.set_shader_parameter("fade", fade)
	_tail_mat.set_shader_parameter("fade", clampf(fade * 1.25, 0.0, 0.85))
	fell.stoff.set_shader_parameter("fade", fade)
	fell.schritt(dt, get_viewport().get_camera_3d().global_position)
	_jets(c, dt)
	var on := p.cutting and p.tension > 0.4
	beam.visible = on
	beam_light.visible = on
	if on:
		# sichtbar kommt der Strahl aus der Duese am Unterarm, gerechnet wird weiter ab beam_from
		var von := (_seg[1][1] as Node3D).global_transform * bau.schneider
		var d := p.beam_to - von
		if d.length() > 0.05:
			var flick := randf_range(0.8, 1.25)
			beam.global_transform = Transform3D(MeshKit.basis_y(d) * Basis.from_scale(Vector3(flick, d.length(), flick)), von + d * 0.5)
		beam_light.global_position = p.beam_at - d.normalized() * 0.1
		beam_light.light_energy = randf_range(1.4, 2.4)


func _head(dt: float, c: Transform3D) -> void:
	var bau := p.bau
	var root := c * bau.hals
	var dir := (look_at_point - root).normalized()
	var fwd := -c.basis.z
	if dir.dot(fwd) < 0.1:
		dir = (dir + fwd * (0.45 - dir.dot(fwd))).normalized()
	var licht := dir # die Lampe folgt dem Ziel, auch wenn der Kopf kurz woanders hinschaut
	if p.gefuehl.blick_w > 0.0:
		dir = dir.slerp((p.gefuehl.blick - root).normalized(), p.gefuehl.blick_w * 0.6)
	if p.gang.an and p.gang.unsicher > 0.2: # ein kurzer Blick zur Pfote, der er nicht traut
		var da := (p.gang.blick - root).normalized()
		if da.dot(fwd) > -0.2:
			dir = dir.slerp(da, (p.gang.unsicher - 0.2) * 0.5).normalized()
	if geste_k >= 0 and geste.blick_w > 0.0: # ueber die Schulter, aber nur so weit der Hals mitmacht
		var hin := (c * (geste.blick as Vector3) - root).normalized()
		dir = dir.slerp(fwd.slerp(hin, minf(1.0, 1.05 / maxf(fwd.angle_to(hin), 0.01))), geste.blick_w)
	var mut := gemuet.an
	if mut:
		if gemuet.blick_w > 0.0 and geste_k < 0:
			var hin := (gemuet.blick - root).normalized()
			dir = dir.slerp(fwd.slerp(hin, minf(1.0, 1.0 / maxf(fwd.angle_to(hin), 0.01))), gemuet.blick_w).normalized()
		dir = (dir + c.basis.y * float(gemuet.w.nick)).normalized()
	dir = p.gefuehl.kopf_frei(root, dir)
	var want := Basis.looking_at(dir, c.basis.y.lerp(p.view.y, 0.35 if c.basis.y.dot(p.view.y) > 0.0 else 0.0))
	if mut:
		want = want * Basis.from_euler(Vector3(0, 0, gemuet.neig) + gemuet.zittern(2))
	var stiff := lerpf(1.5, 11.0 if p.gefuehl.kopf_n == Vector3.ZERO else 20.0, p.tension)
	_head_b = _head_b.orthonormalized().slerp(want.orthonormalized(), 1.0 - exp(-stiff * dt))
	_lampe_b = _lampe_b.orthonormalized().slerp(Basis.looking_at(licht, want.y if absf(licht.dot(want.y)) < 0.95 else want.z).orthonormalized(), 1.0 - exp(-stiff * dt))
	var mid := c.basis.slerp(_head_b, 0.5).orthonormalized()
	_m.neck.global_transform = Transform3D(mid, root - mid.z * 0.25 * bau.kopf)
	var hx := Transform3D(_head_b, root - mid.z * 0.643 * bau.kopf - _head_b.z * 0.357 * bau.kopf + mid.y * (0.02 if bau.marder else 0.0))
	if mut: # vorgereckt oder eingezogen, der Hals geht halb mit
		var weg := -_head_b.z * float(gemuet.w.vor) * 0.035 * bau.kopf_g
		hx.origin += weg
		_m.neck.global_position += weg * 0.5
	_m.head.global_transform = hx
	# Ohren schleppen nach, bei Schreck angelegt
	var dq := (_head_b * _head_last.inverse()).get_euler() / maxf(dt, 0.001)
	_head_last = _head_b
	var tgt := Vector2(clampf(-dq.x * 0.05, -0.5, 0.5) + (1.0 - p.tension) * 0.9 + clampf(p.vel.length() * 0.04, 0.0, 0.35), clampf(dq.y * 0.04, -0.4, 0.4))
	if p.gang.an:
		tgt.x += p.gang.unsicher * 0.55
	if mut:
		tgt += Vector2(gemuet.w.ohr, gemuet.ohr_dreh) * float(gemuet._art.ohr)
	_ear_v += ((tgt - _ear) * 190.0 - _ear_v * 15.0) * minf(dt, 0.033)
	_ear += _ear_v * minf(dt, 0.033)
	for s: float in [-1.0, 1.0]:
		var e: MeshInstance3D = _m.ear_l if s < 0.0 else _m.ear_r
		var an: float = geste.ohr if geste_k >= 0 and s < 0.0 else 0.0
		e.global_transform = hx * Transform3D(Basis.from_euler(Vector3(_ear.x, _ear.y, -s * bau.ohr_kippen - s * an * 0.75)), Vector3(s * bau.ohr.x, bau.ohr.y, bau.ohr.z))
	_blink -= dt
	if mut and (gemuet.zustand == Gemuet.SCHOCKIERT or gemuet.zustand == Gemuet.PANIK):
		_blink = maxf(_blink, 0.25) # aufgerissene Augen blinzeln nicht
	if _blink < -0.13:
		_blink = randf_range(1.4, 5.0)
	var shut := 1.0 if _blink < 0.0 or p.tension < 0.25 else 0.0
	for s in 2:
		var sd := -1.0 if s == 0 else 1.0
		var lid: MeshInstance3D = _m["lid%d" % s]
		# Drehpunkt ist die Augenmitte, 0 Grad ist zu
		lid.global_transform = hx * Transform3D(Basis(Vector3.UP, -sd * bau.auge_dreh) * Basis(Vector3.RIGHT, bau.lid_auf * (1.0 - shut) * (float(gemuet.w.lid) if mut else 1.0)), Vector3(sd * bau.auge.x, bau.auge.y, bau.auge.z))
	lamp.global_transform = Transform3D(_lampe_b, hx.origin + _head_b.y * 0.1 * bau.kopf_g + _lampe_b.z * -0.12 * bau.kopf_g)


func _limb(k: int, f: float, dt: float) -> void:
	var l := p.limbs[k]
	var bx := (p.chest if l.front else p.pelvis).get_global_transform_interpolated()
	if not l.front:
		bx.basis = _h_dreh
	var s := bx * l.anchor
	if not l.front:
		s += _h_weg
	var ft := l.foot_prev.lerp(l.foot, f)
	if l.state == Player.PLANT:
		ft = l.foot
	var lage := l.state
	if lage == Player.FREE and l.schleif > 0.0:
		lage = Player.SWING # liegt noch auf
	var gw := geste_w if k == geste_k else 0.0
	if gw > 0.0:
		ft = ft.lerp(bx * (geste.pfote as Vector3), gw)
		if gw > 0.3:
			lage = Player.FREE
	elif geste_k >= 0 and geste.raus and l.front and lage == Player.WORK and not p.cutting:
		lage = Player.FREE # das Teil kommt erst noch aus dem Rucksack, die andere Pfote wartet offen
	# Gelenk so hoch ueber die Flaeche setzen, dass die Ballen aufliegen. Physikalische Pfoten halten schon 0.02 Abstand.
	var haelt := lage == Player.WORK and p.held != null and not (p.cutting and k == 1) and not p.v1
	var paw: float = _sohle[0 if l.front else 1]
	if lage == Player.PLANT or lage == Player.SWING:
		paw -= 0.02
	elif not haelt and lage != Player.SHOVE:
		paw = 0.0
	if p.v1: # die Pfoten schweben ein wenig ueber der Flaeche
		paw = float(_sohle[0 if l.front else 1]) + 0.009 if lage == Player.PLANT or lage == Player.SWING else 0.0
	if gemuet.an and gw <= 0.0:
		var hoch_ := gemuet.pfote if k == gemuet.pfote_k else 0.0
		if hoch_ > 0.0: # neugierig: eine Vorderpfote haengt vor der Brust
			hoch_ = smoothstep(0.0, 1.0, hoch_)
			ft += (bx.basis.y * 0.13 + bx.basis.z * 0.05) * l.g * float(gemuet._art.pfote) * hoch_
			paw = lerpf(paw, 0.0, hoch_)
			if hoch_ > 0.3:
				lage = Player.FREE
		elif l.state == Player.FREE and l.schleif <= 0.0:
			ft = ft.lerp(bx * (l.anchor + Vector3(-l.side * 0.02, -0.17, 0.02) * l.g), clampf(gemuet.w.eng, 0.0, 1.0) * 0.6)
	var up := l.normal.normalized() if lage != Player.FREE else bx.basis.y
	# Freie Pfote dicht ueber einer Flaeche: sie liegt an, statt mit Sohle und Zehen hineinzutauchen
	var hoch := 1.0
	var nah := Vector3.ZERO
	if lage == Player.FREE and gw < 0.3 and regung.an and p.near_n != Vector3.ZERO:
		var h := p._cast(s, ft + (ft - s).normalized() * 0.11 * l.g)
		if not h.is_empty():
			nah = h.normal
			hoch = (ft - h.position).dot(nah) - _sohle[0 if l.front else 1]
	var ankle := ft + up * paw - nah * minf(hoch, 0.0)
	var greift: bool = haelt and l.griff_um != Vector3.ZERO or gw > 0.3 and geste.greift
	var roll := 0.0
	if regung.an:
		regung.glied(k, l, lage, greift, bx.basis, s, ft, hoch, dt)
		s += bx.basis * regung.schulter(k)
		greift = regung.greift(k)
		roll = regung.roll(k)
		var zeh := regung.zehen(k)
		if (zeh - _zeh_alt[k]).abs().dot(Vector3(1, 1, 20)) > 0.004:
			_zeh_alt[k] = zeh
			_zehen(k, &"zehen", zeh)
		# um den Ballen abrollen: der Kontakt bleibt, das Gelenk hebt sich
		var hebel := Vector3(0, _sohle[0 if l.front else 1], -regung.gelenk(l.front))
		ankle += _flach[k] * (hebel.rotated(Vector3.RIGHT, -roll) - hebel)
	if p.gang.an and gw <= 0.0:
		# gestreckt loest sich zuerst die Ferse, beim Vorziehen haengen die Zehen
		var kipp := 0.0
		if l.state == Player.FREE and l.schleif > 0.0:
			kipp = 0.75
		elif l.state == Player.SWING:
			kipp = 0.6 * (1.0 - smoothstep(0.2, 0.75, l.t / l.dur))
		_kipp[k] = lerpf(_kipp[k], kipp, 1.0 - exp(-22.0 * dt))
		roll = _kipp[k]
		var ballen := Vector3(0, _sohle[0 if l.front else 1], 0.06 * l.g)
		ankle += _flach[k] * (ballen.rotated(Vector3.RIGHT, -roll) - ballen)
	if gw > 0.0:
		s += bx.basis * (geste.schulter as Vector3) * gw
		ankle = ankle.lerp(bx * (geste.pfote as Vector3), gw)
		roll *= 1.0 - gw
	var d := ankle - s
	var len_ := clampf(d.length(), maxf(0.08 * l.g, absf(l.l1 - l.l2) * 1.02), (l.l1 + l.l2) * 0.998)
	d = d.normalized()
	var w := lerp_angle(p.gefuehl.dreh_alt[k], p.gefuehl.dreh[k], f)
	var elbow := Koerpergefuehl.gelenk(l, bx.basis, s, ankle, w)
	var pole := Koerpergefuehl.pol(l, bx.basis, d).rotated(d, w)
	if p.v1:
		pole = bx.basis * (Vector3(l.side * 0.55, 0.25, 0.8) if l.front else Vector3(l.side * 0.6, 0.15, -0.8))
		if p.gang.an: # Beine unter dem Koerper statt abgespreizt
			pole = bx.basis * (Vector3(l.side * 0.25, 0.55, 0.7) if l.front else Vector3(l.side * 0.22, 0.1, -0.95))
		pole -= d * pole.dot(d)
		pole = pole.normalized() if pole.length() > 0.02 else bx.basis.x * l.side
		var cv := clampf((l.l1 * l.l1 + len_ * len_ - l.l2 * l.l2) / (2.0 * l.l1 * len_), -1.0, 1.0)
		elbow = s + d * (cv * l.l1) + pole * (sqrt(1.0 - cv * cv) * l.l1)
	if gw > 0.0:
		var aus := bx.basis * (geste.ellbogen as Vector3)
		aus = (aus - d * aus.dot(d)).normalized()
		pole = pole.rotated(d, pole.signed_angle_to(aus, d) * gw)
		var ca := clampf((l.l1 * l.l1 + len_ * len_ - l.l2 * l.l2) / (2.0 * l.l1 * len_), -1.0, 1.0)
		elbow = s + d * (ca * l.l1) + pole * (sqrt(1.0 - ca * ca) * l.l1)
	var end := s + d * len_
	var parts: Array = _seg[k]
	parts[0].global_transform = Transform3D(_down(elbow - s, pole), s)
	parts[1].global_transform = Transform3D(_down(end - elbow, pole), elbow)
	if _muffe[k].mesh:
		# halbe Beugung: beide Glieder kippen gleich weit nach innen, das Polster bleibt aussen
		var a := (s - elbow).normalized()
		var b := (end - elbow).normalized()
		var y := (a - b).normalized()
		var z := -(a + b)
		z = z.normalized() if z.length() > 0.08 else pole
		z = (z - y * z.dot(y)).normalized()
		_muffe[k].global_transform = Transform3D(Basis(y.cross(z), y, z), elbow)
	# Pfote: mit Halt liegt sie flach auf, sonst haengt sie locker in Verlaengerung
	var lo := (end - elbow).normalized()
	var fwd: Vector3
	if lage == Player.FREE:
		fwd = (lo - bx.basis.z * 0.25).normalized()
		if nah != Vector3.ZERO:
			var darf := clampf(hoch / (0.09 * l.g), 0.0, 1.0)
			var flach := fwd - nah * fwd.dot(nah)
			if flach.length() < 0.15:
				flach = nah * bx.basis.z.dot(nah) - bx.basis.z
			if -fwd.dot(nah) > darf and flach.length() > 0.05:
				fwd = (flach.normalized() * sqrt(1.0 - darf * darf) - nah * darf).normalized()
		up = bx.basis.y if absf(fwd.dot(bx.basis.y)) < 0.95 else -bx.basis.z
	else:
		fwd = -bx.basis.z + lo * 0.3
		fwd -= up * fwd.dot(up)
		if fwd.length() < 0.1:
			fwd = lo - up * lo.dot(up) + bx.basis.x * 0.01
	if haelt and l.griff_um != Vector3.ZERO:
		fwd = l.griff_um
	var want := Basis.looking_at(fwd.normalized(), up)
	var pw: MeshInstance3D = parts[2]
	pw.mesh = _hand[k][1 if greift else 0]
	var now := _flach[k] if pw.has_meta("ok") else want
	pw.set_meta("ok", true)
	_flach[k] = now.slerp(want, 0.35 if p.v1 else 1.0 - exp(-24.0 * get_process_delta_time())).orthonormalized()
	if gw > 0.0:
		_flach[k] = _flach[k].slerp((bx.basis * (geste.pfote_b as Basis)).orthonormalized(), gw).orthonormalized()
	pw.global_transform = Transform3D(_flach[k].rotated(_flach[k].x, -roll), end)


## Basis, deren -Y entlang d zeigt; Z zeigt zum Polvektor hin.
func _down(d: Vector3, pole: Vector3) -> Basis:
	var y := -d.normalized()
	var z := (pole - y * pole.dot(y))
	z = z.normalized() if z.length() > 0.001 else MeshKit.basis_y(y).z
	return Basis(y.cross(z), y, z)


func _draw_tail(f: float, h: Transform3D) -> void:
	var off := h * (p.bau.schwanz_an - Vector3(0, 0, 0.03 * p.bau.rumpf)) - p.tail_draw[0].lerp(p.tail[0], f)
	var roh := PackedVector3Array()
	for k in p.tail.size():
		roh.push_back(p.tail_draw[k].lerp(p.tail[k], f) + off)
	if gemuet.an: # gehoben, eingeklemmt oder um den Koerper gelegt, von der Wurzel an zunehmend
		var heb: float = gemuet.w.schweif
		var um: float = gemuet.w.roll
		if absf(heb) + absf(um) > 0.002:
			var alt := roh.duplicate()
			var dreh := Basis.IDENTITY
			for k in range(1, roh.size()):
				dreh = Basis(h.basis.x, -heb) * Basis(h.basis.y, um) * dreh
				roh[k] = roh[k - 1] + dreh.orthonormalized() * (alt[k] - alt[k - 1])
	if p.v1: # roh, wie simuliert
		var oben := PackedVector3Array()
		oben.resize(roh.size())
		oben.fill(h.basis.y)
		_tail_mat.set_shader_parameter("pts", roh)
		_tail_mat.set_shader_parameter("ups", oben)
		_tail.custom_aabb = AABB(h.origin - Vector3.ONE * 1.4, Vector3.ONE * 2.8)
		return
	# Gezeichnet knickt er je Glied hoechstens um BIEGUNG: Wirbel statt Schlauch. Laenge und Ansatz bleiben.
	var pts := PackedVector3Array([roh[0]])
	var ups := PackedVector3Array([h.basis.y])
	var dir := h.basis.z
	var up := h.basis.y
	for k in range(1, roh.size()):
		var weich := roh[k].lerp((roh[k - 1] + roh[mini(k + 1, roh.size() - 1)]) * 0.5, 0.5)
		var will := (weich - pts[k - 1]).normalized()
		var ang := dir.angle_to(will)
		if ang > BIEGUNG:
			var achse := dir.cross(will)
			dir = dir.rotated(achse.normalized() if achse.length() > 0.01 else up, BIEGUNG)
		elif will != Vector3.ZERO:
			dir = will
		up = (up - dir * up.dot(dir)).normalized()
		pts.push_back(pts[k - 1] + dir * p.tail_seg)
		ups.push_back(up)
	_tail_mat.set_shader_parameter("pts", pts)
	_tail_mat.set_shader_parameter("ups", ups)
	_tail.custom_aabb = AABB(h.origin - Vector3.ONE * 1.4, Vector3.ONE * 2.8)


func _jets(c: Transform3D, _dt: float) -> void:
	var a := c.basis.inverse() * p.jet_a
	var push := a.length() / 4.8
	# hinten zwei Hauptduesen, seitlich und oben/unten kleine Steuerduesen
	var q := p.bau.duese
	var g := p.bau.dicke
	var pos := [Vector3(-q.x, q.y, q.z), q, Vector3(-q.x - 0.043 * g, q.y, q.z - 0.17 * g), Vector3(q.x + 0.043 * g, q.y, q.z - 0.17 * g), Vector3(0, q.y + 0.044 * g, q.z - 0.11 * g), Vector3(0, q.y - 0.018 * g, q.z - 0.33 * g)]
	var dir := [Vector3.BACK, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.FORWARD]
	for k in 6:
		var amt := clampf(-a.dot(dir[k]) / 3.0, 0.0, 1.3) if push > 0.05 else 0.0
		var fl := _flames[k]
		fl.ziel = amt if amt > 0.06 else 0.0
		if fl.visible or fl.ziel > 0.0:
			var b := Basis.looking_at(dir[k], Vector3.UP if absf(dir[k].y) < 0.9 else Vector3.RIGHT)
			fl.global_transform = c * Transform3D(b.scaled(Vector3.ONE * clampf(g, 0.45, 1.2)) if not p.bau.marder else b, pos[k])

extends Node

## Funk, Kameras, Leitstand, Sauerstoff und beide Kartenleser.

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _zeit := 0.0
var _tick := 0
var _bild := 0
var _altkanal := -1
var _altmast := false
var _funktime := 0.0
var _frequenz: Label3D
var _meldung: Label3D
var _knopfstart := Transform3D.IDENTITY
var _audio: AudioStreamPlayer3D
var _ton: AudioStreamGeneratorPlayback
var _phase := 0.0
var _tonzeit := 0.0
var _rng := RandomNumberGenerator.new()

var _viewport: SubViewport
var _kamera: Camera3D
var _roehre: MeshInstance3D
var _tvstoff: ShaderMaterial
var _bildgroesse := 0.0
var _schirm: MeshInstance3D
var _karte: Image
var _textur: ImageTexture
var _schirmtext: Label3D

var _faecher: Array[Dictionary] = []
var _leser: Dictionary = {}
var _vorher: Loot
var _aussen: Node
var _schlitz: Node3D
var _gefuehrt: Loot                   ## diese Karte steckt gerade in einem Schlitz


func _ready() -> void:
	_rng.seed = 982551
	var a: Variant = teile.get("aussen")
	if is_instance_valid(a):
		_aussen = a as Node

	_funk_start()
	_tv_start()
	_schirm_start()
	_fueller_start()
	_leser_start("leser_bruecke", 1)
	_leser_start("leser_korb", 2)


func _heil(n: Variant) -> bool:
	return is_instance_valid(n) and not (n as Node).is_queued_for_deletion()


func _teil(key: String) -> Node3D:
	var n: Variant = teile.get(key)
	return n as Node3D if _heil(n) else null


func _an(key: String) -> bool:
	if not is_instance_valid(werk):
		return false
	var g: Netz.Geraet = werk.geraete.get(key)
	return g != null and g.laeuft and Netz.heil(g.node)


func _gehalten() -> Loot:
	if not is_instance_valid(level.player):
		return null
	var l: Variant = level.player.held
	return l as Loot if _heil(l) else null


func _label(
	n: Node3D,
	p: Vector3,
	groesse: float,
	farbe := Color("78f5dc")
) -> Label3D:
	var t := Label3D.new()
	t.font_size = 32
	t.pixel_size = groesse / 32.0
	t.outline_size = 2
	t.modulate = farbe
	t.shaded = false
	t.double_sided = false
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	level.add_child(t)
	t.global_transform = n.global_transform * Transform3D(
		Basis(Vector3.UP, PI), p
	)

	return t


func _quad(
	n: Node3D,
	p: Vector3,
	mass: Vector2,
	stoff: Material
) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = mass
	m.mesh = q
	m.material_override = stoff
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(m)
	m.global_transform = n.global_transform * Transform3D(
		Basis(Vector3.UP, PI), p
	)
	return m


func _physics_process(dt: float) -> void:
	if not is_instance_valid(level) or not is_instance_valid(werk):
		return

	_tick += 1
	_zeit += dt

	_funk(dt)
	_fueller(dt)

	if _gefuehrt and _gefuehrt != _gehalten():
		_karte_los()
	for key: String in _leser:
		_karte_ziehen(key, dt)

	_vorher = _gehalten()


func _process(dt: float) -> void:
	if not is_instance_valid(level) or not is_instance_valid(werk):
		return

	_bild += 1
	_fernseher(dt)
	_funkton()

	if _bild % 12 == 0:
		_leitstand()


# --------------------------------------------------------------------
# Funkgerät
# --------------------------------------------------------------------

func _funk_start() -> void:
	var funk := _teil("funk")
	if not funk:
		return

	_frequenz = _label(funk, Vector3(0, 0.86, -0.455), 0.054)
	_meldung = _label(
		funk, Vector3(0, 0.675, -0.46), 0.025, Color("ffe4a0")
	)

	var knopf := _teil("knopf")
	if knopf:
		_knopfstart = knopf.global_transform

	_audio = AudioStreamPlayer3D.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 12000.0
	generator.buffer_length = 0.15
	_audio.stream = generator
	_audio.max_distance = 12.0
	_audio.unit_size = 1.4
	level.add_child(_audio)
	_audio.global_position = funk.global_transform * Vector3(0, 1.1, -0.45)


func _funk(dt: float) -> void:
	var funk := _teil("funk")
	var knopf := _teil("knopf")

	if not funk or not knopf or not _an("funk"):
		if is_instance_valid(_frequenz):
			_frequenz.visible = false
		if is_instance_valid(_meldung):
			_meldung.visible = false
		if is_instance_valid(_audio) and _audio.playing:
			_audio.stop()
			_ton = null
		_altkanal = -1
		return

	var kanal := werk.stufe("funk", "Kanal", 0)
	var mast := bool(teile.get("mast_oben", false)) and _an("mast")
	var wechsel := kanal != _altkanal or mast != _altmast

	_funktime -= dt

	if wechsel:
		var winkel := deg_to_rad(-110.0 + 110.0 * float(kanal))
		knopf.global_transform = _knopfstart * Transform3D(
			Basis(Vector3.BACK, winkel), Vector3.ZERO
		)

		if is_instance_valid(level.cutter):
			for s: Cutter.Solid in level.cutter.fixed:
				if s.node == knopf and is_instance_valid(s.mi):
					s.box = s.mi.global_transform * s.mi.mesh.get_aabb()
					break

		_altkanal = kanal
		_altmast = mast

	if is_instance_valid(_frequenz):
		_frequenz.visible = true
		_frequenz.text = ["142.80", "156.40", "168.20"][kanal] + " MHz"

	if wechsel or _funktime <= 0.0:
		_funktime = 25.0
		var text := _funkspruch(kanal, mast)
		var pl := level.player
		if is_instance_valid(pl) and pl.chest.global_position.distance_to(funk.global_position) < 7.0:
			werk.gemeldet.emit(text)

		if is_instance_valid(_meldung):
			_meldung.visible = true
			_meldung.text = text.replace(". ", ".\n")

	if is_instance_valid(_audio):
		_audio.volume_db = -19.0 if werk.stufe("funk", "Lautstärke", 0) == 1 else -30.0
		if not _audio.playing:
			_audio.play()
			_ton = _audio.get_stream_playback() as AudioStreamGeneratorPlayback


func _funkspruch(kanal: int, mast: bool) -> String:
	if not mast:
		return "Rauschen"

	match kanal:
		0:
			var cr := int(teile.get("korb_wert", 0))
			if is_instance_valid(_aussen):
				cr = int(_aussen.call("preis"))
			return "Händler. Korb %.1f kg. Angebot %d Cr" % [
				float(teile.get("korb_kg", 0.0)), cr,
			]

		1:
			return "Bohrer: %s. Korb %.1f kg. Lecks: %d" % [
				String(teile.get("bohrer_status", "Aus")),
				float(teile.get("korb_kg", 0.0)),
				werk.lecks.size(),
			]

		2:
			var funk := _teil("funk")
			if not funk:
				return "Rauschen"

			var best := INF
			var ziel := Vector3.ZERO

			for a: Variant in teile.get("adern", []):
				if not _heil(a):
					continue

				var n := a as Node3D
				if bool(n.get_meta("entdeckt", false)):
					continue

				var d := n.global_position - funk.global_position
				if d.length() < best:
					best = d.length()
					ziel = d

			if best == INF:
				return "Peilung. Keine unbekannte Ader"

			var grad := fposmod(rad_to_deg(atan2(ziel.x, -ziel.z)), 360.0)
			var hoehe := rad_to_deg(atan2(ziel.y, Vector2(ziel.x, ziel.z).length()))
			return "Peilung %.0f°. Höhe %.0f°. Entfernung %.1f m" % [
				grad, hoehe, best,
			]

	return "Rauschen"


func _funkton() -> void:
	if not is_instance_valid(_audio) or not _audio.playing:
		return
	if not is_instance_valid(_ton):
		return

	var n := mini(_ton.get_frames_available(), 1800)
	if n <= 0:
		return

	var klar := bool(teile.get("mast_oben", false)) and _an("mast")
	var daten := PackedVector2Array()
	daten.resize(n)

	for i: int in n:
		_tonzeit += 1.0 / 12000.0
		_phase = fposmod(_phase + TAU * 735.0 / 12000.0, TAU)

		var x := _rng.randf_range(-1.0, 1.0) * (0.035 if klar else 0.34)
		var t := fposmod(_tonzeit, 4.2)

		if klar:
			var piep := (
				t < 0.08
				or (t > 0.16 and t < 0.24)
				or (t > 0.36 and t < 0.60)
			)
			if piep:
				x += sin(_phase) * 0.24

		daten[i] = Vector2(x, x)

	_ton.push_buffer(daten)


# --------------------------------------------------------------------
# Röhrenfernseher
# --------------------------------------------------------------------

func _tv_start() -> void:
	var tv := _teil("fernseher")
	if not tv:
		return

	_viewport = SubViewport.new()
	_viewport.size = Vector2i(320, 240)
	_viewport.own_world_3d = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_viewport.msaa_3d = Viewport.MSAA_DISABLED
	_viewport.disable_3d = false
	add_child(_viewport)

	_kamera = Camera3D.new()
	_kamera.fov = 69.0
	_kamera.near = 0.04
	_kamera.far = 90.0
	_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_viewport.add_child(_kamera)
	_kamera.current = true

	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D bild : source_color, filter_linear;
uniform float groesse = 0.0;
uniform bool testbild = false;

void fragment() {
	vec2 p = UV - vec2(0.5);
	float g = max(groesse, 0.001);
	vec2 q = p / vec2(max(0.006, sqrt(g)), max(0.006, g*g));
	vec2 uv = q + vec2(0.5);
	float band = fract(uv.y + TIME * 0.13);
	uv.x += 0.004 * sin(uv.y * 31.0 + TIME * 4.0);
	uv.x += 0.009 * exp(-1800.0 * (band-0.5)*(band-0.5));

	vec3 c = vec3(0.0);
	if (abs(q.x) <= 0.5 && abs(q.y) <= 0.5 && groesse > 0.0001) {
		c = texture(bild, uv).rgb;
		if (testbild) {
			float x = floor(clamp(uv.x, 0.0, 0.999) * 7.0);
			c = vec3(0.85);
			if (x == 1.0) c = vec3(0.90,0.82,0.08);
			if (x == 2.0) c = vec3(0.08,0.82,0.85);
			if (x == 3.0) c = vec3(0.08,0.75,0.18);
			if (x == 4.0) c = vec3(0.76,0.10,0.77);
			if (x == 5.0) c = vec3(0.84,0.10,0.08);
			if (x == 6.0) c = vec3(0.08,0.15,0.82);
			if (uv.y > 0.78) c = vec3(floor(uv.x*10.0)/10.0);
		}
		c *= 0.86 + 0.14 * sin(uv.y * 1507.964);
		c *= 1.0 - 0.42 * dot(q,q);
		c += vec3(0.012,0.019,0.016);
		if (groesse < 0.18) c += vec3(0.9,1.0,0.86) * (1.0-g);
	}
	ALBEDO = c;
}
"""
	_tvstoff = ShaderMaterial.new()
	_tvstoff.shader = shader
	_tvstoff.set_shader_parameter("bild", _viewport.get_texture())

	_roehre = _quad(
		tv, Vector3(-0.1, 0.04, -0.333),
		Vector2(0.60, 0.45), _tvstoff
	)

	# Eigene Sichtschicht verhindert eine Rückkopplung der Kamera.
	_roehre.layers = 1 << 19
	_kamera.cull_mask &= ~(1 << 19)


func _fernseher(dt: float) -> void:
	if not is_instance_valid(_viewport) or not is_instance_valid(_roehre):
		return

	var tv := _teil("fernseher")
	if not tv:
		_roehre.visible = false
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return

	var programm := werk.stufe("fernseher", "Programm", 0)
	var an := _an("fernseher") and programm > 0

	_bildgroesse = move_toward(
		_bildgroesse, 1.0 if an else 0.0,
		dt * (4.0 if an else 2.8)
	)

	_roehre.visible = _bildgroesse > 0.0
	_tvstoff.set_shader_parameter("groesse", _bildgroesse)
	_tvstoff.set_shader_parameter("testbild", programm == 4)

	if not an or programm == 4 or _bild % 6 != 0:
		return

	var pl := level.player
	if not is_instance_valid(pl) or not is_instance_valid(pl.chest):
		return

	if pl.chest.global_position.distance_squared_to(tv.global_position) >= 64.0:
		return

	var von := Vector3.ZERO
	var nach := Vector3.ZERO
	var oben := Vector3.UP

	if teile.has("blicke"): # als Modul auf einem anderen Schiff: feste Kameras
		_kamera.global_transform = teile.blicke[programm]
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		return

	match programm:
		1:
			var b := _teil("bohrer")
			if not b:
				_roehre.visible = false
				return
			von = b.global_transform * Vector3(3.5, 2.7, -3.2)
			nach = b.global_transform * Vector3(0, 1.35, 0)

		2:
			var t := _teil("trichter")
			if not t:
				_roehre.visible = false
				return
			von = t.global_transform * Vector3(0, 0.52, -2.7)
			nach = t.global_transform * Vector3(0, 0, 8.0)

		3:
			var r := _teil("roverkopf")
			if not r:
				_roehre.visible = false
				return
			von = r.global_transform * Vector3(0, 0.13, -0.54)
			nach = von - r.global_basis.z * 8.0 - r.global_basis.y * 0.8
			oben = r.global_basis.y

		_:
			return

	_kamera.global_transform = Transform3D(Basis.looking_at(nach - von, oben), von)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


# --------------------------------------------------------------------
# Leitstandschirm
# --------------------------------------------------------------------

func _schirm_start() -> void:
	var n := _teil("schirm")
	if not n:
		return

	_karte = Image.create(384, 216, false, Image.FORMAT_RGBA8)
	_karte.fill(Color("071519"))
	_textur = ImageTexture.create_from_image(_karte)

	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = _textur
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	_schirm = _quad(
		n, Vector3(0, 0.03, -0.059),
		Vector2(1.36, 0.765), m
	)
	_schirmtext = _label(n, Vector3(0, 0.33, -0.063), 0.039)

	_schirm.visible = false
	_schirmtext.visible = false


func _leitstand() -> void:
	if not is_instance_valid(_schirm) or not is_instance_valid(_schirmtext):
		return

	var ansicht := werk.stufe("schirm", "Ansicht", 0)
	var an := _an("schirm") and ansicht > 0 and _teil("schirm") != null

	_schirm.visible = an
	_schirmtext.visible = an

	if not an:
		return

	_karte.fill(Color("071519"))

	for x: int in range(0, 384, 24):
		_karte.fill_rect(Rect2i(x, 0, 1, 216), Color("123039"))
	for y: int in range(0, 216, 24):
		_karte.fill_rect(Rect2i(0, y, 384, 1), Color("123039"))

	if ansicht == 1:
		_lidarkarte()
	else:
		_erzwaage()

	_textur.update(_karte)


func _lidarkarte() -> void:
	var fels := _teil("fels")
	if not fels:
		_schirmtext.text = "KEINE MESSDATEN"
		return

	var zeit := float(teile.get("messzeit", 0.0))
	var zahl := 0

	for q: Dictionary in teile.get("messpunkte", []):
		if float(q.bis) <= zeit:
			continue

		var p: Vector3 = q.ort
		var d := p - fels.global_position
		var x := roundi(192.0 + d.x * 9.0)
		var y := roundi(118.0 + d.z * 9.0)

		if x < 2 or x >= 381 or y < 28 or y >= 213:
			continue

		var orange := bool(q.orange)
		var farbe := Color("ff9c40") if orange else Color("55e4d7")
		var breite := 3 if orange else 2
		_karte.fill_rect(Rect2i(x, y, breite, breite), farbe)
		zahl += 1

	_schirmtext.text = "LIDAR    %d PUNKTE" % zahl


func _erzwaage() -> void:
	var arten: Dictionary = teile.get("korb_arten", {})
	var namen: Array[String] = [
		"eisen", "nickel", "eis", "kristall", "strahl", "gestein",
	]
	var farben: Array[Color] = [
		Color("c85d37"), Color("bbc9cb"), Color("86c9ff"),
		Color("65f2d5"), Color("a6e142"), Color("897f75"),
	]

	var gesamt := float(teile.get("korb_kg", 0.0))
	var cr := int(teile.get("korb_wert", 0))

	if is_instance_valid(_aussen):
		cr = int(_aussen.call("preis"))

	_schirmtext.text = "ERZWAAGE    %.1f kg    %d Cr" % [gesamt, cr]

	var groesste := 1.0
	for key: String in namen:
		groesste = maxf(groesste, float(arten.get(key, 0.0)))

	for i: int in namen.size():
		var kg := float(arten.get(namen[i], 0.0))
		var x := 26 + i * 58
		var h := roundi(kg / groesste * 137.0)

		_karte.fill_rect(Rect2i(x, 43, 40, 145), Color("17323a"))
		if h > 0:
			_karte.fill_rect(Rect2i(x, 188 - h, 40, h), farben[i])

		_karte.fill_rect(Rect2i(x, 194, 40, 5), farben[i])

	# Beschriftung bleibt auf dem Schirm auch ohne Farberkennung lesbar.
	_schirmtext.text += "\nFe      Ni      Eis      Krist.      Str.      Stein"


# --------------------------------------------------------------------
# Flaschenfüller
# --------------------------------------------------------------------

func _flasche(l: Loot, anteil: float, druck: float) -> void:
	if not _heil(l):
		return

	var f := clampf(anteil, 0.0, 1.0)
	l.set_meta("o2", f)
	l.set_meta("bar", druck)
	l.set_meta("voll", f >= 0.999)
	l.kg = lerpf(9.0, 15.0, f)
	l.mass = l.kg
	l.value = roundi(lerpf(40.0, 120.0, f))
	l.info = "%d bar" % roundi(druck) if f > 0.001 else "Leer."


func _fueller_start() -> void:
	var n := _teil("fueller")
	if not n:
		return

	for l: Loot in teile.get("flaschen", []):
		if _heil(l):
			var voll := bool(l.get_meta("voll", false))
			_flasche(l, 1.0 if voll else 0.0, 200.0 if voll else 0.0)

	for x: float in [-0.30, 0.05]:
		var t := _label(n, Vector3(x, 1.42, -0.305), 0.032)
		t.text = "FREI"
		_faecher.push_back({
			"xf": n.global_transform.translated_local(Vector3(x, 0.75, -0.14)),
			"label": t,
			"drin": null,
			"druck": 200.0,
			"stoerung": false,
			"pause": 0.0,
		})


func _einsetzen(q: Dictionary, l: Loot) -> void:
	if not _heil(l) or l.freeze or l.share < 0.98:
		return

	var stufe := werk.stufe("fueller", "Druck", 1)

	q["druck"] = [150.0, 200.0, 300.0][stufe]
	q["stoerung"] = stufe == 2 and _rng.randi_range(0, 3) == 0
	q["drin"] = l

	l.linear_velocity = Vector3.ZERO
	l.angular_velocity = Vector3.ZERO
	l.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	l.freeze = true
	l.collision_layer = Player.LAYER_ITEM | Player.LAYER_WORLD
	l.global_transform = q.xf
	l.reset_physics_interpolation()
	l.set_meta("im_fueller", true)
	l.vent = Vector3.ZERO

	werk.gemeldet.emit("Flasche eingerastet")


func _freigeben(q: Dictionary, abblasen := false) -> void:
	var n: Variant = q.get("drin")
	q["drin"] = null
	q["pause"] = 1.8

	if not _heil(n):
		return

	var l := n as Loot
	l.remove_meta("im_fueller")
	l.freeze = false
	l.collision_layer = Player.LAYER_ITEM
	l.sleeping = false

	if abblasen:
		l.vent = Vector3(10, -42, -22)
		l.set_meta("vent_bis", Time.get_ticks_msec() + 1800)
		l.apply_central_impulse(-l.global_basis.z * 32.0)
		_flasche(l, 0.0, 0.0)
		werk.gemeldet.emit("Überdruck. Ventil bläst ab")
	else:
		l.linear_velocity = -l.global_basis.z * 0.12


func _fueller(dt: float) -> void:
	var n := _teil("fueller")
	var an := n != null and _an("fueller")
	var gehalten := _gehalten()

	for q: Dictionary in _faecher:
		var text: Label3D = q.label
		if not is_instance_valid(text):
			continue

		q["pause"] = maxf(0.0, float(q.pause) - dt)
		text.visible = an

		if not n:
			if _heil(q.drin):
				_freigeben(q)
			continue

		if _heil(q.drin):
			var l: Loot = q.drin

			if l.share < 0.98 or not l.freeze or gehalten == l:
				_freigeben(q)
				continue

			if not an:
				continue

			var druck := float(q.druck)
			var dauer := 8.0 if druck > 250.0 else 12.0
			var f := minf(1.0, float(l.get_meta("o2", 0.0)) + dt / dauer)

			_flasche(l, f, f * druck)
			text.text = "%d bar" % roundi(f * druck)

			if bool(q.stoerung) and f >= 0.82:
				_freigeben(q, true)
			elif f >= 1.0:
				_freigeben(q)
				werk.gemeldet.emit("Flasche voll. %d bar" % roundi(druck))

			continue

		q["drin"] = null
		text.text = "FREI"

		if not an or float(q.pause) > 0.0:
			continue

		if _heil(_vorher) and _vorher != gehalten:
			if _vorher.id != "o2_flasche" or _vorher.freeze:
				continue
			if float(_vorher.get_meta("o2", 0.0)) >= 0.999:
				continue

			var xf: Transform3D = q.xf
			if _vorher.global_position.distance_to(xf.origin) < 0.29:
				_einsetzen(q, _vorher)


# --------------------------------------------------------------------
# Kartenleser
# --------------------------------------------------------------------

func _leser_start(key: String, stufe: int) -> void:
	var n := _teil(key)
	if not n:
		return

	var gruen := _quad(
		n, Vector3(-0.035, 0.11, -0.054),
		Vector2(0.03, 0.018), Look.glow(Color("58ff91"), 2.8)
	)
	var rot := _quad(
		n, Vector3(-0.035, 0.08, -0.054),
		Vector2(0.03, 0.018), Look.glow(Color("ff4028"), 2.8)
	)

	gruen.visible = false
	rot.visible = false

	_leser[key] = {
		"stufe": stufe,
		"gruen": gruen,
		"rot": rot,
		"karte": null,
		"start": 0.0,
		"licht": 0.0,
		"sperre": false,
	}


func _kartenstufe(l: Loot) -> int:
	if not _heil(l) or l.share < 0.98:
		return 0

	match l.id:
		"sc_karte_blau":
			return 1
		"sc_karte_gelb":
			return 2
		"sc_karte_rot":
			return 3

	return 0


func _antwort(q: Dictionary, gut: bool, text: String) -> void:
	q["karte"] = null
	q["sperre"] = true
	q["licht"] = 1.15

	if _heil(q.gruen):
		(q.gruen as Node3D).visible = gut
	if _heil(q.rot):
		(q.rot as Node3D).visible = not gut

	if not text.is_empty():
		werk.gemeldet.emit(text)


const FUEHRT := 0.32                  ## so weit neben dem Schlitz darf die Pfote sein


func _karte_zeigen(l: Loot, n: Node3D, y: float, im_schlitz: bool) -> void:
	if im_schlitz:
		_gefuehrt = l
		_schlitz = n
		l.mesh_i.global_transform = n.global_transform * Transform3D(
			Basis(Vector3.UP, PI * 0.5), Vector3(0.035, y, -0.045)
		)
	elif _gefuehrt == l and _schlitz == n:
		_karte_los()


func _karte_los() -> void:
	if _heil(_gefuehrt):
		_gefuehrt.mesh_i.transform = Transform3D.IDENTITY
	_gefuehrt = null


func _karte_ziehen(key: String, dt: float) -> void:
	var q: Dictionary = _leser[key]
	var n := _teil(key)
	var an := n != null and _an(key)
	q["licht"] = maxf(0.0, float(q.licht) - dt)

	if not an or float(q.licht) <= 0.0:
		if _heil(q.gruen):
			(q.gruen as Node3D).visible = false
		if _heil(q.rot):
			(q.rot as Node3D).visible = false

	if not an:
		q["karte"] = null
		q["sperre"] = false
		return

	var l := _gehalten()
	var stufe := _kartenstufe(l)

	if stufe == 0:
		q["karte"] = null
		q["sperre"] = false
		return

	var p := n.to_local(l.global_position)
	var quer := Vector2(p.x - 0.035, p.z + 0.032).length()

	# In Reichweite führt der Schlitz die Karte: gezeichnet wird sie darin, die Pfote muss nur ungefähr stimmen.
	var gefuehrt := quer < FUEHRT and absf(p.y) < 0.35
	_karte_zeigen(l, n, p.y, gefuehrt)

	if not gefuehrt:
		if _heil(q.karte):
			_antwort(q, false, "Karte aus dem Schlitz geraten")
		q["karte"] = null
		q["sperre"] = false
		return

	if bool(q.sperre):
		if p.y > 0.20 and float(q.licht) <= 0.0:
			q["sperre"] = false
		else:
			return

	if not _heil(q.karte):
		if p.y >= 0.14 and p.y <= 0.25:
			q["karte"] = l
			q["start"] = _zeit
		return

	if q.karte != l:
		_antwort(q, false, "Karte gewechselt")
		return

	var dauer := _zeit - float(q.start)

	if dauer > 2.5:
		_antwort(q, false, "Karte zu langsam gezogen")
		return

	if p.y > -0.14:
		return

	if dauer < 0.15:
		_antwort(q, false, "Karte zu schnell gezogen")
		return

	if stufe < int(q.stufe):
		_antwort(q, false, "Sicherheitsstufe %d erforderlich" % int(q.stufe))
		return

	if key == "leser_bruecke":
		var g: Netz.Geraet = werk.geraete.get("erzlager")
		if g == null or not _an("erzlager"):
			_antwort(q, false, "Schleuse ohne Strom oder beschädigt")
			return

		var offen := werk.stufe("erzlager", "Tür", 0) == 1
		werk.stellen(g, "Tür", 0 if offen else 1)
		_antwort(q, true, "Erzlager schließt" if offen else "Erzlager öffnet")
	else:
		if not is_instance_valid(_aussen) or not _teil("korb"):
			_antwort(q, false, "Sammelkorb nicht verfügbar")
			return
		_antwort(q, true, "")
		_aussen.call("verkaufen")


func _exit_tree() -> void:
	for q: Dictionary in _faecher:
		if _heil(q.drin):
			_freigeben(q)

	if is_instance_valid(_audio):
		_audio.stop()

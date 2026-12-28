extends Node3D
## Himmel eines Orts: Planeten und Monde als echte Koerper weit draussen, wandernde Sonne, Planetenschatten, Staubstroemung.
## Der Hauptplanet steht fest am Himmel, Sonne und Sterne ziehen in einem Umlauf einmal herum.

const System := preload("res://orbit/system.gd")
const Uhrwerk := preload("res://orbit/uhrwerk.gd")
const FERN := 500.0           ## m: so weit weg stehen die Koerper, sie wandern mit der Kamera
const UMLAUF := 240.0
const BEGINN := -0.36         ## Anteil des Umlaufs: der erste Schatten kommt nach rund anderthalb Minuten

var feld: Node3D
var env: Environment
var sonne: DirectionalLight3D
var schein := DirectionalLight3D.new()  ## Widerschein des Planeten, haelt die Nacht lesbar
var s_dir := Vector3.UP       ## Richtung zur Sonne
var licht := 1.0              ## 0: im Schatten des Planeten
var _saetze: Array = []       ## [{ort, dinge: [{koerper, ring, dir, winkel, achse, dreh}], anteil}]
var _scheibe: MeshInstance3D
var _staub: MeshInstance3D
var _sterne: Texture2D
var _stoff: ShaderMaterial
var _trieb := Vector3.ZERO
var _cam_alt := Vector3.INF
var _rel := Vector3.ZERO


func _ready() -> void:
	process_priority = 50     # nach der Kamera
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var bild := (load("res://orbit/sterne.png") as Texture2D).get_image() # auch aus dem Paket der Webversion
	bild.generate_mipmaps()
	_sterne = ImageTexture.create_from_image(bild)
	(env.sky.sky_material as PanoramaSkyMaterial).panorama = _sterne
	schein.shadow_enabled = false
	schein.light_specular = 0.2
	add_child(schein)
	_scheibe = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	_scheibe.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://orbit/sonne.gdshader")
	m.render_priority = -2
	_scheibe.material_override = m
	_scheibe.extra_cull_margin = 16000.0
	_scheibe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_scheibe)
	_staub_bauen()
	_saetze = [_satz(feld.ort)]
	_saetze[0].anteil = 1.0


func _satz(nr: int) -> Dictionary:
	var o: Dictionary = System.ORTE[nr]
	var out := []
	for q: Array in o.himmel:
		var k: Dictionary = System.KOERPER[q[0]]
		var p := (q[2] as Vector3).normalized()
		var hoch := (Vector3(0.3, 1.0, 0.15) - p * p.dot(Vector3(0.3, 1.0, 0.15))).normalized()
		var achse := (hoch * 0.96 - p * 0.27).normalized() # leicht zu uns geneigt, damit der Ring offen liegt
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % k.netz)
		m.material_override = _planet(k, achse)
		m.extra_cull_margin = 16000.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		var r: MeshInstance3D = null
		if k.has("ring"):
			r = MeshInstance3D.new()
			r.mesh = load("res://assets/meshes/hk_ring.res")
			var rm := ShaderMaterial.new()
			rm.shader = load("res://orbit/ring.gdshader")
			rm.render_priority = -1
			r.material_override = rm
			r.extra_cull_margin = 16000.0
			r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(r)
		var x := achse.cross(Vector3.BACK if absf(achse.z) < 0.9 else Vector3.RIGHT).normalized()
		out.push_back({"koerper": m, "ring": r, "dir": p, "winkel": deg_to_rad(q[1]), "basis": Basis(x, achse, x.cross(achse)), "dreh": randf() * TAU, "masse": k.get("masse", 1.0)})
	return {"ort": nr, "dinge": out, "anteil": 0.0}


static func _planet(k: Dictionary, achse: Vector3) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://orbit/himmel.gdshader")
	s.set_shader_parameter("korn", load("res://assets/grunge.png"))
	s.set_shader_parameter("luft", k.luft)
	s.set_shader_parameter("glut", k.get("glut", 0.0))
	s.set_shader_parameter("ring_n", achse if k.has("ring") else Vector3.ZERO)
	return s


## Reise: der alte Himmel schrumpft weg, der neue waechst heran.
func wechseln(nr: int) -> void:
	_saetze.push_back(_satz(nr))


func _staub_bauen() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	mm.mesh = q
	mm.instance_count = 1400
	for k in mm.instance_count:
		mm.set_instance_transform(k, Transform3D.IDENTITY)
		mm.set_instance_custom_data(k, Color(randf(), randf(), randf(), pow(randf(), 3.0)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	_stoff = ShaderMaterial.new()
	_stoff.shader = load("res://orbit/staub.gdshader")
	mi.material_override = _stoff
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000)
	add_child(mi)
	_staub = null
	set_meta("mm", mm)


func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := cam.global_position
	# Wie weit ist der Wechsel?
	var x := 0.0
	if _saetze.size() > 1:
		var r: Dictionary = feld.reise
		x = 1.0 if r.is_empty() or r.has("sprung") else smoothstep(2.0, feld.ABFLUG + feld.FLUG + feld.ANFLUG - 0.5, r.t)
		if r.is_empty():
			for q: Dictionary in _saetze[0].dinge:
				q.koerper.queue_free()
				if q.ring:
					q.ring.queue_free()
			_saetze.pop_front()
			x = 0.0
	var alt: Dictionary = System.ORTE[_saetze[0].ort]
	var neu: Dictionary = System.ORTE[_saetze[-1].ort]
	for i in _saetze.size():
		var w := 1.0 if _saetze.size() == 1 else (pow(1.0 - x, 4.0) if i == 0 else pow(x, 4.0))
		for q: Dictionary in _saetze[i].dinge:
			q.jetzt = maxf(q.winkel * w, 0.0004)
	# Sonne und Sterne wandern um eine Achse quer zum Hauptplaneten
	var haupt: Dictionary = _saetze[-1 if x > 0.5 else 0].dinge[0]
	var p: Vector3 = haupt.dir
	var quer := Vector3.UP.cross(p).normalized()
	var achse := p.cross(quer).normalized()
	var phi: float = TAU * (feld.uhr.zeit / UMLAUF + BEGINN)
	s_dir = p.rotated(quer, deg_to_rad(3.5)).rotated(achse, phi)
	var welt: Basis = feld.uhr.welt.basis # Bahn -> Szene
	env.sky_rotation = (welt * Basis(achse, phi)).get_euler()
	var farbe: Color = (alt.farbe as Color).lerp(neu.farbe, x)
	var s_winkel := deg_to_rad(lerpf(alt.sonne, neu.sonne, x))
	# Planetenschatten
	var ab := s_dir.angle_to(p)
	var weich := maxf(s_winkel, deg_to_rad(2.2))
	licht = smoothstep(haupt.jetzt - weich, haupt.jetzt + weich, ab)
	var rand := (1.0 - licht) * licht * 4.0
	if haupt.ring: # hinter dem Ring flackert das Licht
		var n: Vector3 = haupt.basis.y
		var t := p.dot(n) * FERN / (s_dir.dot(n) if absf(s_dir.dot(n)) > 0.001 else 0.001)
		var r: float = (s_dir * t - p * FERN).length() / (FERN * sin(haupt.jetzt))
		if t > 0.0 and r > 1.35 and r < 2.3:
			licht *= 1.0 - (0.35 + 0.3 * sin(r * 42.0)) * smoothstep(1.35, 1.42, r) * (1.0 - smoothstep(2.2, 2.3, r))
	var luft: Color = System.KOERPER[System.ORTE[_saetze[-1 if x > 0.5 else 0].ort].himmel[0][0]].luft
	sonne.global_basis = _nach(welt * s_dir)
	sonne.light_energy = lerpf(alt.licht, neu.licht, x) * licht
	sonne.light_color = farbe.lerp(Color(1.0, 0.45, 0.2).lerp(Color(luft.r, luft.g, luft.b), 0.35), rand * 0.8 * luft.a)
	sonne.visible = licht > 0.004 and feld.sight.lit
	# Widerschein: am staerksten, wenn man die Tagseite sieht
	var voll := 0.5 - 0.5 * s_dir.dot(p)
	var gross: float = haupt.jetzt / deg_to_rad(20.0)
	schein.global_basis = _nach(welt * p)
	schein.light_color = (alt.schein as Color).lerp(neu.schein, x)
	# Er wirft keinen Schatten: in geschlossenen Raeumen des Wracks bleibt er aus, in offenen ist er schwach
	schein.visible = feld.sight.lit
	schein.light_energy = (0.05 + 0.5 * voll) * minf(gross, 1.4) * (1.0 if feld.sight.where == "" else 0.2)
	# TEMPORAER (User-Wunsch 28.12.2026): Mindest-Umgebungslicht, leicht hellblau, damit es kein absolutes Schwarz gibt.
	env.ambient_light_color = Color(0.55, 0.68, 0.88)
	env.ambient_light_energy = maxf(0.07 + 0.1 * licht, 0.2) * Maus.hell
	var zeigen: bool = feld.sight.out # aus einem Raum ohne Sicht nach draussen ist nichts davon zu sehen
	if visible != zeigen:
		visible = zeigen
	if not zeigen:
		return
	for i in _saetze.size():
		for q: Dictionary in _saetze[i].dinge:
			var r: float = FERN * sin(q.jetzt)
			var at: Vector3 = c + welt * (q.dir as Vector3) * FERN
			q.dreh += dt * 0.008
			q.koerper.global_transform = Transform3D(welt * (q.basis as Basis) * Basis(Vector3.UP, q.dreh) * Basis.from_scale(Vector3.ONE * r / float(q.masse)), at)
			for m: MeshInstance3D in [q.koerper, q.ring]:
				if m:
					var s := m.material_override as ShaderMaterial
					s.set_shader_parameter("sonne", welt * s_dir)
					if m == q.koerper and q.ring:
						s.set_shader_parameter("ring_n", welt * q.basis.y)
					s.set_shader_parameter("farbe", farbe)
					s.set_shader_parameter("mitte", at)
					s.set_shader_parameter("radius", r)
			if q.ring:
				q.ring.global_transform = Transform3D(welt * (q.basis as Basis) * Basis.from_scale(Vector3.ONE * r), at)
	# Sonnenscheibe: hinter allem, deshalb verdeckt der Planet sie von selbst
	var hof := 780.0 * tan(s_winkel) * 9.0
	_scheibe.global_transform = Transform3D(Basis.from_scale(Vector3(hof, hof, 1)), c + welt * s_dir * 780.0)
	var sm := _scheibe.material_override as ShaderMaterial
	sm.set_shader_parameter("farbe", farbe)
	sm.set_shader_parameter("kern", 1.0 / 9.0)
	_wehen(dt, c, alt, neu, x, farbe)


## Staub zieht mit der Stroemung, im Schatten glimmt er nur.
func _wehen(dt: float, c: Vector3, alt: Dictionary, neu: Dictionary, x: float, farbe: Color) -> void:
	var v: Vector3 = feld.uhr.strom_szene(c)
	if feld.reise.size():
		v = -(feld.reise.dir as Vector3) * feld.reise.tempo
	if _cam_alt == Vector3.INF or _cam_alt.distance_to(c) > 5.0:
		_cam_alt = c
	_rel = _rel.lerp(v - (c - _cam_alt) / maxf(dt, 0.001), 1.0 - exp(-dt * 8.0))
	_cam_alt = c
	_trieb += v * dt
	for k in 3:
		_trieb[k] = fposmod(_trieb[k], 34.0)
	var kiste: Node3D = null # im naechsten Rumpf schwebt kein Staub, durch die Luke sieht man ihn draussen
	var bd := 40.0
	for r: Node3D in feld.koerper:
		if r.innen != Vector3.ZERO and r.nah and r.global_position.distance_to(c) < bd:
			bd = r.global_position.distance_to(c)
			kiste = r
	_stoff.set_shader_parameter("kiste_halb", kiste.halb if kiste else Vector3.ZERO)
	if kiste:
		_stoff.set_shader_parameter("kiste", Projection(kiste.global_transform.affine_inverse()))
	(get_meta("mm") as MultiMesh).visible_instance_count = int(550.0 * lerpf(alt.dichte, neu.dichte, x)) if feld.sight.where == "" else 0 # in den Raeumen des Wracks schwebt kein Weltraumstaub
	_stoff.set_shader_parameter("trieb", _trieb)
	_stoff.set_shader_parameter("rel", _rel)
	_stoff.set_shader_parameter("sonne", feld.uhr.welt.basis * s_dir)
	_stoff.set_shader_parameter("licht", licht)
	var f: Color = (alt.staub as Color).lerp(neu.staub, x) * farbe
	_stoff.set_shader_parameter("farbe", f * lerpf(alt.licht, neu.licht, x) * 0.4)


static func _nach(d: Vector3) -> Basis:
	var x := (Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT).cross(d).normalized()
	return Basis(x, d.cross(x), d)

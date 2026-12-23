extends Node3D
## Hauptszene: baut Welt, Spieler, Kamera und Anzeige auf und uebersetzt Eingaben in Absichten.

var level: Level
var p: Player
var cam: CameraRig
var view: PlayerView
var hud: Hud
var env: Environment
var closed_door := false
var bot := false            ## Testlauf: keine Tastatur
var overlay: ShaderMaterial
var overlay_cut: ShaderMaterial
var _marked: Loot
var _t := 0
var _was_cutting := false
var _snapped := false
var _was_snapped := false
var _last_dir := Vector3.FORWARD
var _still := 0.0


func _ready() -> void:
	_keys()
	_environment()
	add_child(Fx.new())
	level = Level.new()
	level.open_doors = bot and not closed_door
	add_child(level)
	p = Player.new()
	p.position = Vector3(-1.5, 0.2, 1.0)
	add_child(p)
	p.teleport(Vector3(1.0, 0.2, 3.0), Basis.IDENTITY, Vector3(0, 0, -0.5))
	cam = CameraRig.new()
	cam.p = p
	add_child(cam)
	view = PlayerView.new()
	view.p = p
	add_child(view)
	cam.make_current()
	if RenderingServer.get_current_rendering_method() != "forward_plus":
		_light_diet()
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	hud.p = p
	hud.places = [["Unterschlupf", Hideout.AT + Vector3(15, 0, 0), 24.0], ["Anselm Frey", Vector3(-9, 0, 0), 30.0]]
	ui.add_child(hud)
	overlay = ShaderMaterial.new()
	overlay.shader = load("res://kit/mark.gdshader")
	overlay_cut = overlay.duplicate()
	overlay_cut.set_shader_parameter("tint", Vector3(1.0, 0.45, 0.1))
	overlay_cut.set_shader_parameter("gain", 1.6)
	overlay_cut.set_shader_parameter("base", 0.35)
	level.cable_cut.connect(func(w: Vector3) -> void: Fx.sparks(w, Vector3.UP))
	level.cutter.split.connect(func(t: String, broken: bool) -> void:
		if broken and Hud.NEEDS.values().any(func(n: String) -> bool: return t.contains(n)):
			hud.say(t + " ist zerschnitten und fällt aus"))
	level.module_loose.connect(func(l: Loot) -> void: hud.say(l.title + " ist frei"))
	p.stepped.connect(func(w: Vector3, n: Vector3, f: float) -> void:
		if f > 1.2:
			Fx.dust(w, n))
	p.impact.connect(func(s: float, _w: Vector3) -> void: cam.shake = minf(1.0, s * 0.18))
	if not bot and DisplayServer.get_name() != "headless" and not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if OS.has_feature("web"):
		if str(JavaScriptBridge.eval("location.search")).contains("probe"):
			_probe()
		hud.say("Ins Bild klicken, um die Maus zu fangen. Bring brauchbare Teile ins orange Bergenetz.", 12.0)
		return
	hud.say("Wrack der Anselm Frey. Bring brauchbare Teile ins orange Bergenetz.", 7.0)


## Browser: Schatten kosten dort fast die ganze Bildrate. Die Sonne trifft deshalb nur, was wirklich draussen ist
## (Ebene 2), und durchs Hangartor scheint ein eigener Strahler.
func _light_diet() -> void:
	view.lamp.shadow_enabled = false
	var sun := level.sight.sun
	sun.shadow_enabled = false
	sun.light_cull_mask = 2
	level.sight.by_layer = true
	level.sight.sort_layers()
	var beam := SpotLight3D.new()
	beam.look_at_from_position(Vector3(-7.4, 1.6, 2.6) + Level.SUN * 3.0, Vector3(-3.0, -2.6, -0.6), Vector3.UP)
	beam.light_color = sun.light_color
	beam.light_energy = 9.0
	beam.spot_range = 15.0
	beam.spot_angle = 34.0
	beam.spot_attenuation = 0.4
	level.add_child(beam)


## Selbsttest im Browser (Adresse mit ?probe): fliegen, Rosttuer zerschneiden, Werte in die Konsole schreiben.
func _probe() -> void:
	bot = true
	await get_tree().create_timer(2.0).timeout
	var t := Time.get_ticks_msec()
	var f := Engine.get_frames_drawn()
	var from := p.com
	p.move = Vector3(0, 0, -1)
	await get_tree().create_timer(2.5).timeout
	p.move = Vector3.ZERO
	print("PROBE Threads %s, %.0f Bilder pro Sekunde, geflogen %.1f m" % [level.cutter.threads, (Engine.get_frames_drawn() - f) * 1000.0 / (Time.get_ticks_msec() - t), from.distance_to(p.com)])
	print("PROBE Grafik %s, Physik %.1f ms, %d Zeichenaufrufe" % [JavaScriptBridge.eval("(()=>{const g=document.createElement('canvas').getContext('webgl2');const e=g.getExtension('WEBGL_debug_renderer_info');return e?g.getParameter(e.UNMASKED_RENDERER_WEBGL):'?'})()"), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	if str(JavaScriptBridge.eval("location.search")).contains("bremse"):
		for q: Array in [["alles an", func() -> void: pass], ["ohne Sonnenschatten", func() -> void: level.sight.sun.shadow_enabled = false], ["ohne Leuchten", func() -> void: env.glow_enabled = false], ["halbe Aufloesung", func() -> void: get_viewport().scaling_3d_scale = 0.35],
				["ohne Lampen", func() -> void:
					for o in level.get_children():
						if o is OmniLight3D: o.visible = false], ["ohne Spiegelsonden", func() -> void:
					for o in level.get_children():
						if o is ReflectionProbe: o.visible = false], ["ohne Kabel", func() -> void:
					for c: Cable in Cable.all.duplicate(): c.queue_free()
					Cable.all.clear()], ["Welt unsichtbar", func() -> void: level.visible = false], ["ohne Physik", func() -> void: get_tree().paused = true]]:
			(q[1] as Callable).call()
			await get_tree().create_timer(0.4).timeout
			var t0 := Time.get_ticks_msec()
			var f0 := Engine.get_frames_drawn()
			await get_tree().create_timer(1.6).timeout
			print("PROBE %s: %.0f fps, Physik %.1f ms, Zeichnen %d" % [q[0], (Engine.get_frames_drawn() - f0) * 1000.0 / (Time.get_ticks_msec() - t0), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		print("PROBE Schnitt entfaellt")
		return
	var n: int = level.cutter.stats.pieces
	t = Time.get_ticks_msec()
	for k in 31: # schraeg durch die ganze Tuer
		var x := lerpf(-1.1, 1.1, k / 30.0)
		level.cutter.beam(Vector3(x, 1.3, -7.0), Vector3(x * 0.8, -1.4, -9.0), k > 0, null, 1.0 / 60.0)
		await get_tree().physics_frame
	var cut := false
	while not cut and Time.get_ticks_msec() - t < 25000:
		await get_tree().process_frame
		cut = level.cutter.stats.pieces > n
	f = Engine.get_frames_drawn()
	var t2 := Time.get_ticks_msec()
	await get_tree().create_timer(4.0).timeout
	print("PROBE danach %.0f Bilder pro Sekunde im Hangar" % ((Engine.get_frames_drawn() - f) * 1000.0 / (Time.get_ticks_msec() - t2)))
	print("PROBE Schnitt %s nach %d ms, %d Stuecke, laengste Rechnung %d ms" % ["gelungen" if cut else "FEHLT", t2 - t, level.cutter.stats.pieces, level.cutter.stats.slowest])
	bot = false


func _keys() -> void:
	var m := {"vor": KEY_W, "zurueck": KEY_S, "links": KEY_A, "rechts": KEY_D, "hoch": KEY_SPACE, "runter": KEY_CTRL, "roll_l": KEY_Q, "roll_r": KEY_E,
		"sprint": KEY_SHIFT, "bremse": KEY_X, "werfen": KEY_F, "schlaff": KEY_R, "lampe": KEY_L, "hilfe": KEY_F1}
	for a: String in m:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a)
		var e := InputEventKey.new()
		e.physical_keycode = m[a]
		InputMap.action_add_event(a, e)


func _environment() -> void:
	env = Environment.new()
	var sky := Sky.new()
	var sm := PanoramaSkyMaterial.new()
	sm.panorama = load("res://assets/sky.png")
	sm.energy_multiplier = 1.0
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.52, 0.68)
	env.ambient_light_energy = 0.16
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.15
	env.tonemap_white = 5.0
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	get_viewport().scaling_3d_scale = 0.77
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	else: # Browser: einfacherer Renderer, dafuer heller abgestimmt
		env.tonemap_exposure = 1.7
		env.ambient_light_energy = 0.4
		get_viewport().scaling_3d_scale = 0.7


func _unhandled_input(e: InputEvent) -> void:
	if bot:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam.turn((e as InputEventMouseMotion).relative)
	elif e is InputEventMouseButton and e.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			use()
		elif (e as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP:
			p.beam_depth = minf(2.0, p.beam_depth + 0.1)
		elif (e as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_DOWN:
			p.beam_depth = maxf(0.1, p.beam_depth - 0.1)
	elif e is InputEventKey and e.pressed and not e.echo:
		if (e as InputEventKey).keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif (e as InputEventKey).keycode == KEY_F11:
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif e.is_action("werfen"):
			p.throw_held(-cam.global_basis.z)
		elif e.is_action("lampe"):
			view.lamp.visible = not view.lamp.visible
		elif e.is_action("hilfe"):
			hud.help = not hud.help


func use() -> void:
	if p.held:
		p.drop()
	elif hud.target and hud.target.mounts.is_empty():
		p.grab(hud.target, hud.target.size)


func _process(_dt: float) -> void:
	RenderingServer.global_shader_parameter_set("cut_clock", Time.get_ticks_msec() / 1000.0)


func _physics_process(dt: float) -> void:
	_t += 1
	if not bot:
		p.move = Vector3(Input.get_axis("links", "rechts"), Input.get_axis("runter", "hoch"), Input.get_axis("vor", "zurueck"))
		p.sprint = Input.is_action_pressed("sprint")
		p.brake = Input.is_action_pressed("bremse")
		p.relax = Input.is_action_pressed("schlaff")
		p.cutting = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		cam.roll = Input.get_axis("roll_r", "roll_l")
	_aim()
	if p.cutting and p.tension > 0.4:
		if p.beam_on:
			level.cutter.beam(p.beam_from, p.beam_to, _was_cutting and not _snapped and not _was_snapped, p.held, dt)
			if p.beam_hit:
				level.cutter.seam.trace(p.beam_to - (p.beam_to - p.beam_from).normalized() * p.beam_depth, p.beam_n, p.beam_body)
			else:
				level.cutter.seam.lift()
		_was_cutting = p.beam_on
		_was_snapped = _snapped
		if p.beam_hit and _t % 4 == 0:
			Fx.sparks(p.beam_to - (p.beam_to - p.beam_from).normalized() * p.beam_depth, p.beam_from - p.beam_to)
	else:
		_was_cutting = false
		level.cutter.seam.lift()
	var sp: Array[Vector4] = []
	for q: Array in [[p.chest.global_position, 0.19], [p.pelvis.global_position, 0.17], [p.chest.global_transform * Vector3(0, 0.05, -0.42), 0.13], [p.limbs[0].foot, 0.06], [p.limbs[1].foot, 0.06], [p.limbs[2].foot, 0.07], [p.limbs[3].foot, 0.07]]:
		sp.push_back(Vector4(q[0].x, q[0].y, q[0].z, q[1]))
	for c: Cable in Cable.all.duplicate():
		c.step(dt, sp, p.com)
	if _t % 15 == 0:
		_net()
	hud.outside = level.sight.where == ""
	if level.sight.by_layer and _t % 10 == 0:
		Sight.layer(view, level.sight.room_at(p.com, 0.2) == "")
	# Im Schiff richtet sich die Kamera am Schiff aus, draussen nicht
	cam.ref_up = Vector3.UP if level.ship_box.grow(3.0).has_point(p.com) or Hideout.BOX.has_point(p.com - Hideout.AT) else Vector3.ZERO


func _aim() -> void:
	var o := cam.global_position
	var d := -cam.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(o + d * 0.4, o + d * 7.0, Player.LAYER_WORLD | Player.LAYER_ITEM, [p.chest.get_rid(), p.pelvis.get_rid()])
	if p.held:
		q.exclude = [p.chest.get_rid(), p.pelvis.get_rid(), p.held.get_rid()]
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	p.aim_point = h.position if not h.is_empty() else o + d * 7.0
	if p.cutting:
		# Zielhilfe nur bei ruhiger Hand. Wer den Strahl zieht, schneidet genau dort, wohin er zieht.
		_still = _still + 1.0 if d.angle_to(_last_dir) < 0.012 else 0.0
		var at := _cut_help(o, d, p.aim_point) if _still > 4.0 else p.aim_point
		_snapped = at != p.aim_point
		p.aim_point = at
		p.aim_lock = _snapped
	_last_dir = d
	var best: Loot = null
	var bs := 0.32
	for l in Loot.all:
		if l == p.held:
			continue
		var r := l.global_position - o
		var along := r.dot(d)
		if along < 0.2 or l.global_position.distance_to(p.chest.global_position) > 1.7 + l.size:
			continue
		var off := (r - d * along).length() - l.size * 0.75
		if off < bs:
			bs = off
			best = l
	if not h.is_empty() and h.collider is Loot and (h.position as Vector3).distance_to(p.chest.global_position) < 2.3:
		best = h.collider
	hud.target = best
	_story(best)
	view.look_at_point = best.global_position if best and p.held == null else o + d * 9.0
	if _marked != best:
		if is_instance_valid(_marked):
			_mark(_marked, false)
		_marked = best
		if best:
			_mark(best, true)


## Zielhilfe: liegt eine Halterung dicht am Sehstrahl, zielt der Schneider genau darauf.
func _cut_help(o: Vector3, d: Vector3, at: Vector3) -> Vector3:
	var end := o + d * minf(o.distance_to(at) + 0.3, 7.0)
	var bs := 0.16
	var out := at
	for q: Dictionary in level.brackets:
		var n: Vector3 = (q.node as Node3D).global_position
		if n.distance_to(p.chest.global_position) > 3.0:
			continue
		var off := Geometry3D.get_closest_point_to_segment(n, o, end).distance_to(n)
		if off < bs:
			bs = off
			out = n
	return out


## Lose Teile leuchten am Rand, bei befestigten leuchten die Halterungen.
func _mark(l: Loot, on: bool) -> void:
	l.mesh_i.material_overlay = overlay if on and l.mounts.is_empty() else null
	for m in l.mounts:
		(m as MeshInstance3D).material_overlay = overlay_cut if on else null


## Hinweise: Rosttuer als Tutorial, Hinterlassenschaften beim Anfassen.
var _told := {}


func _story(best: Loot) -> void:
	var l: Loot = p.held as Loot if p.held else best
	if best and best.id == "rosttuer" and not best.piece:
		if best.mounts.size() == 3 and not _told.has("t1"):
			_told["t1"] = true
			hud.say("Zugerostet. Links sitzen drei Scharniere: rechte Maustaste halten und den Strahl darüberziehen.", 9.0)
		elif best.mounts.size() < 3 and best.mounts.size() > 0 and not _told.has("t2"):
			_told["t2"] = true
			hud.say("Das hält sie nicht mehr lange.", 4.0)
		elif best.mounts.is_empty() and not _told.has("t3"):
			_told["t3"] = true
			hud.say("Die Tür ist lose. Greif sie, zieh sie heraus oder drück dich vorbei.", 7.0)
	if p.held and l and l.note != "" and not hud.found.has(l.id):
		hud.found[l.id] = true


func _net() -> void:
	for l: Loot in Loot.all.duplicate():
		if l == p.held or l.freeze or not Level.NET.has_point(l.global_position):
			continue
		if l.is_module and Hud.NEEDS.has(l.id) and l.share >= 0.75:
			if not hud.done.has(l.id):
				hud.done[l.id] = true
				hud.credits += l.value
				hud.say(l.title + " geborgen")
				if hud.done.size() == Hud.NEEDS.size():
					hud.say("Alle Teile da. Als Nächstes wird daraus dein Schiff.", 8.0)
		elif not l.has_meta("sold"):
			l.set_meta("sold", true)
			hud.credits += l.value
			hud.say("%s: +%d Cr" % [l.title, l.value], 2.0)
			var tw := l.create_tween()
			tw.tween_property(l.mesh_i, "scale", Vector3.ONE * 0.01, 0.35)
			tw.tween_callback(l.queue_free)

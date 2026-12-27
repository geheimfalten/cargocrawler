class_name Jenseits
extends Node
## Macht aus einem vorhandenen Schiff eines, das von jenseits zurueckkam: Ort NAME_jenseits baut den Plan NAME und richtet
## danach an, was in data/schiffe/NAME_jenseits.json steht (entworfen von Codex, Modelle in models/jenseits_*.gd).
## - Belag und Risse liegen im Material aller Teile (kit/surface.gdshader, Weltwerte jenseits_*). Sie gelten nur hier.
## - Lampen spielen je Raum ein Muster, an Schadstellen springen Funken, manche Zuleitung ist durchtrennt und laesst sich flicken.
## - Rechner haengen am Verteiler ihres Raums. Sie zeigen Text und tun bei B gewissenhaft das Falsche.
## Drei Aufrufe aus werft.gd: moebel() vor sight und cutter, nachher() nach dem Bordnetz.

const ENDE := "_jenseits"
const STUMM := Color(0, 0, 0, 0)

var level: Werft
var d := {}
var _rechner: Array[Dictionary] = []       ## {n, g, schirm, zeilen, an, k, t}
var _funken: Array[Dictionary] = []        ## {ort, raum, t}
var _takt := 0
var _dunkel := 0.0                         ## s: alles aus nach einem Kurzschluss
var _felder: Array = []                    ## [Kraftfeld, Sekunden]
var rng := RandomNumberGenerator.new()


static func ist(schiff: String) -> bool:
	return schiff.ends_with(ENDE)


## Name des Plans, aus dem es gebaut ist
static func plan(schiff: String) -> String:
	return schiff.trim_suffix(ENDE)


static func neu(l: Werft) -> Jenseits:
	var j := Jenseits.new()
	j.level = l
	j.d = JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/%s.json" % l.schiff))
	j.rng.seed = hash(l.schiff)
	l.plan.d["titel"] = j.d.titel
	for q: Dictionary in j.d.rechner:
		q["r"] = q.raum
	l.add_child(j)
	return j


func _enter_tree() -> void:
	var f := Color(String(d.farbe))
	var s := Color(String(d.schmutz))
	RenderingServer.global_shader_parameter_set("jenseits", Vector4(d.belag, d.risse, d.adern, 0.0))
	RenderingServer.global_shader_parameter_set("jenseits_farbe", f)
	RenderingServer.global_shader_parameter_set("jenseits_schmutz", s)


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("jenseits", Vector4.ZERO)


# --- Aufstellen ------------------------------------------------------------------------------------------

## Lage eines Stuecks. Modelle: Wand: Ruecken bei z = 0, Front nach -Z. Boden: steht auf y = 0. Decke: haengt von y = 0 herab.
## Aussen: liegt mit y = 0 auf der Huelle, +Y zeigt hinaus, +Z zum Heck.
func lage(q: Dictionary) -> Transform3D:
	var dreh := deg_to_rad(float(q.get("w", 0.0)))
	if q.sitz == "aussen":
		var r := level.plan.ring(q.s, 0.0)
		var i := int(q.feld)
		var a := r[i]
		var b := r[(i + 1) % 8]
		var m := a.lerp(b, float(q.get("quer", 0.5)))
		var t := (b - a).normalized()
		var hoch := Vector3(t.y, -t.x, 0)
		if hoch.dot(Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5 - level.plan.form(q.s)[3], 0)) < 0.0:
			hoch = -hoch
		var z := Vector3.BACK
		return Transform3D(Basis(hoch.cross(z), hoch, z) * Basis(Vector3.UP, dreh), level.plan.p(m.x, m.y, q.s))
	var k: AABB = level.rooms[q.r]
	var at := level.plan.p(float(q.get("x", 0.0)), float(q.get("y", 0.0)), float(q.get("s", 0.0)))
	match q.sitz:
		"boden":
			at.y = k.position.y
			return Transform3D(Basis(Vector3.UP, dreh), at)
		"decke":
			at.y = k.end.y
			return Transform3D(Basis(Vector3.UP, dreh), at)
	var rein: Vector3 = {"backbord": Vector3.RIGHT, "steuerbord": Vector3.LEFT, "heck": Vector3.FORWARD, "bug": Vector3.BACK}[q.sitz]
	match q.sitz:
		"backbord": at.x = k.position.x
		"steuerbord": at.x = k.end.x
		"heck": at.z = k.end.z
		"bug": at.z = k.position.z
	return Transform3D(Basis.looking_at(rein, Vector3.UP) * Basis(Vector3.BACK, dreh), at)


## Einrichtung, die nicht mit zurueckkam
func fehlt(q: Dictionary) -> bool:
	return (d.get("weg", []) as Array).any(func(w: Array) -> bool: return w[0] == q.id and w[1] == q.r)


## Einrichtung, die verrutscht oder verkantet ist
func schief(q: Dictionary, xf: Transform3D) -> Transform3D:
	for s: Dictionary in d.get("schief", []):
		if s.id == q.id and s.r == q.r:
			var um: Array = s.get("um", [0, 0, 0])
			var k: Array = s.get("kipp", [0, 0, 0])
			xf.basis = xf.basis * Basis.from_euler(Vector3(k[0], k[1], k[2]) * PI / 180.0)
			xf.origin += Vector3(um[0], um[1], -float(um[2]))
	return xf


func moebel() -> void:
	for q: Dictionary in d.get("stuecke", []):
		if not level.has_mesh(q.id):
			push_warning("Jenseits: Modell fehlt: " + q.id)
			continue
		if q.sitz == "aussen":
			var n := level.stueck(q.id, lage(q), Vector3.ONE, "#haut")
			level.rumpf.an_huelle(n)
			continue
		var n := level.stueck(q.id, lage(q), Vector3.ONE, q.r, "", String(q.id).begins_with("jr_") or q.get("fest", false))
		if q.get("funkt", false):
			_funken.push_back({"ort": n.transform * _mitte(n), "raum": q.r, "t": rng.randf_range(1.0, 5.0)})
	for q: Dictionary in d.get("rechner", []):
		var n := level.stueck(q.modell, lage(q), Vector3.ONE, q.r, "", true, Look.variant(0.9).duplicate())
		_rechner.push_back({"n": n, "d": q, "an": false, "k": 0, "t": 0.0, "antwort": 0})


func _mitte(n: Node3D) -> Vector3:
	return (n.get_child(n.get_child_count() - 1) as MeshInstance3D).mesh.get_aabb().get_center()


# --- Anschliessen ----------------------------------------------------------------------------------------

func nachher() -> void:
	for raum: String in d.get("kabelschaden", []):
		_kappen(raum)
	for r: Dictionary in _rechner:
		var q: Dictionary = r.d
		var g := level.netz.geraet("jr_%s_%s" % [q.r, q.modell], q.titel)
		g.node = r.n
		g.koerper = true
		g.pult = "jenseits"
		if level.netz.geraete.has("v_" + q.r):
			g.mit = ["v_" + q.r]
		g.folgt = _rechner_folgt.bind(r)
		g.set_meta("antwort", _antworten.bind(r))
		r["g"] = g
		level.pulte.push_back({"node": r.n, "geraet": g})
		_schirm(r)
	for raum: String in d.get("funken", []):
		if level.rooms.has(raum) and not _funken.any(func(f: Dictionary) -> bool: return f.raum == raum):
			var o: Array = level._lampen.get(raum, [])
			_funken.push_back({"ort": (o[0][0] as Node3D).position if o.size() else (level.rooms[raum] as AABB).get_center(), "raum": raum, "t": 2.0})
	for raum: String in d.get("lampen", {}):
		if d.lampen[raum] == "aus":
			for l: Array in level._lampen.get(raum, []):
				l[2] = true
		elif d.lampen[raum] == "verzoegert":
			for l: Array in level._lampen.get(raum, []):
				(l[0] as Node).set_meta("phase", rng.randf() * 6.0)
	# Womit man flicken kann, treibt am Start
	for k in (d.get("kabelschaden", []) as Array).size():
		var l := Loot.make("r_drahtspule", "Drahtspule", 1.2, 12, "Flickt Strom- und Datenleitungen: an die Bruchstelle halten, Taste B.")
		l.position = level.start + Vector3(-0.5 + k * 0.6, -0.3, -0.7)
		level.add_child(l)
	level.netz._alt = "" # es sind Geraete dazugekommen: alle noch einmal einstellen, ohne Meldung
	level.netz.rechnen()


## Die eigene Zuleitung des Raums durchtrennen, wie mit dem Schneider: Ein Stueck fehlt, die Drahtspule flickt es.
func _kappen(raum: String) -> void:
	var v: Netz.Geraet = level.netz.geraete.get("v_" + raum)
	if v == null or not v.braucht.has("strom"):
		return
	var ziel: String = v.braucht.strom
	var best: Netz.Strang = null
	for s in level.netz.straenge:
		if s.medium == "strom" and (s.b == ziel or s.a == ziel) and s.teile.size() and (best == null or s.teile.size() < best.teile.size()):
			best = s
	if best == null:
		push_warning("Jenseits: keine Zuleitung fuer " + raum)
		return
	var k := best.teile.size() - 1 if best.b == ziel else 0 # am Geraet, dort findet man die Stelle
	var n := best.teile[k]
	level.aus_buendel(n)
	level.cutter.fixed = level.cutter.fixed.filter(func(s: Cutter.Solid) -> bool: return s.node != n)
	n.queue_free()
	_funken.push_back({"ort": ((best.wege[k][0] as Vector3) + best.wege[k][1]) * 0.5, "raum": raum, "t": 1.5})


## Schrift auf dem Glas. models/jenseits_rechner.gd nennt mit schirm(id) Mitte und Breite x Hoehe, die Schrift schaut nach -Z.
func _schirm(r: Dictionary) -> void:
	var skript: GDScript = load("res://models/jenseits_rechner.gd")
	var s: Array = skript.call("schirm", r.d.modell)
	if s.is_empty():
		return
	var l := Label3D.new()
	l.font_size = 40
	l.outline_size = 0
	l.pixel_size = (s[1] as Vector2).x / (31.0 * 22.0)
	l.line_spacing = 2.0
	l.width = 31.0 * 22.0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.modulate = Color(String(r.d.get("schrift", d.farbe))).lightened(0.25)
	l.shaded = false
	l.double_sided = false
	l.visibility_range_end = 9.0
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var schief := Basis(Vector3.RIGHT, deg_to_rad(float(s[2]) if s.size() > 2 else 0.0)) # nach hinten geneigtes Glas
	var x := Transform3D(schief * Basis(Vector3.UP, PI), s[0]) # Label3D schaut nach +Z
	l.transform = (r.n as Node3D).transform * x * Transform3D(Basis.IDENTITY, Vector3((s[1] as Vector2).x * -0.47, (s[1] as Vector2).y * 0.46, 0.004))
	level.add_child(l)
	level.sight.add(l, r.d.r)
	r["schirm"] = l
	r["reihen"] = maxi(2, int((s[1] as Vector2).y * 0.92 / (l.pixel_size * 48.0)))
	l.visible = r.an


func _rechner_folgt(an: bool, r: Dictionary) -> void:
	r.an = an
	r.k = 0
	r.t = 0.0
	if Netz.heil(r.n):
		var m := ((r.n as Node).get_child((r.n as Node).get_child_count() - 1) as MeshInstance3D).material_override as ShaderMaterial
		if m:
			m.set_shader_parameter("glow_boost", 3.0 if an else 0.0)
	if r.has("schirm") and is_instance_valid(r.schirm):
		(r.schirm as Label3D).text = ""


# --- Was die Rechner tun ---------------------------------------------------------------------------------

func _antworten(r: Dictionary) -> String:
	var q: Dictionary = r.d
	var t: String = q.antworten[r.antwort % (q.antworten as Array).size()]
	r.antwort += 1
	var p := level.player
	var raum: AABB = level.rooms[q.r]
	match q.get("wirkung", ""):
		"licht":
			var v := level.netz.geraete.values().filter(func(g: Netz.Geraet) -> bool: return g.licht.size() > 0 and not g.licht.has(q.r))
			if v.size():
				var g: Netz.Geraet = v[r.antwort % v.size()]
				g.an = not g.an
				level.netz.rechnen()
		"schwere":
			var hin: Vector3 = [Vector3.RIGHT, Vector3.UP, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD][r.antwort % 5]
			for f: Array in _felder:
				f[1] = 0.0
			var basis := MeshKit.basis_y(-hin) # -Y des Felds zieht
			var halb := (basis.inverse() * (raum.size * 0.5)).abs()
			var f := Forces.make(Forces.Kind.GRAVITY, Transform3D(basis, raum.get_center()), halb, 2.4)
			level.add_child(f)
			_felder.push_back([f, 20.0])
		"stoss":
			if p:
				var weg := (p.com - (r.n as Node3D).global_position).normalized()
				p._impulse(weg * 2.6 * p.bau.kg)
				Fx.dust((r.n as Node3D).global_transform * _mitte(r.n), weg)
		"kurzschluss":
			_dunkel = 1.6
			Fx.sparks((r.n as Node3D).global_transform * _mitte(r.n), Vector3.UP)
			for f in _funken:
				f.t = minf(f.t, rng.randf_range(0.1, 0.8))
		"aufwirbeln":
			for l: Loot in Loot.all:
				if not l.freeze and l != (p.held if p else null) and raum.has_point(l.global_position):
					l.sleeping = false
					l.linear_velocity += Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 3.2
					l.angular_velocity += Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5) * 6.0
		"waage":
			if p:
				t = "%s (%.0f kg)" % [t, p.bau.kg + p.ruecken_kg + (p.held.mass if p.held else 0.0)]
	return t


# --- Laufend ---------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_takt += 1
	_dunkel = maxf(0.0, _dunkel - dt)
	for f: Array in _felder.duplicate():
		f[1] -= dt
		if f[1] <= 0.0:
			(f[0] as Node).queue_free()
			_felder.erase(f)
	if level.player == null:
		return
	var hier := level.player.com
	if _takt % 3 == 0:
		_lampen(hier)
	for f in _funken:
		f.t -= dt
		if f.t <= 0.0:
			f.t = rng.randf_range(0.15, 0.4) if rng.randf() < 0.35 else rng.randf_range(2.0, 7.0)
			if hier.distance_to(f.ort) < 13.0:
				Fx.sparks(f.ort, Vector3(rng.randf() - 0.5, -0.6, rng.randf() - 0.5).normalized())
	for r in _rechner:
		_tippen(r, dt, hier)


## Je Raum ein eigenes Muster, 0 dunkel .. 1 normal
func _muster(art: String, t: float, phase: float) -> float:
	match art:
		"flackern":
			var x := sin(t * 23.0 + phase) + sin(t * 37.0 + phase * 2.0) + sin(t * 5.3)
			return 0.12 if x > 1.25 else (0.7 if x > 0.7 else 1.0)
		"atmen":
			return 0.3 + 0.75 * (0.5 + 0.5 * sin(t * 1.1 + phase * 0.3))
		"verzoegert":
			return 1.0 if fmod(t + phase, 6.0) < 3.6 else 0.06
		"morse":
			var k := int(t * 5.0) % 32
			return 1.0 if (0b00000111011101110001010100010101 >> k) & 1 else 0.12
	return 1.0


func _lampen(hier: Vector3) -> void:
	var t := _takt / 60.0
	for raum: String in d.get("lampen", {}):
		if not (level.rooms[raum] as AABB).grow(8.0).has_point(hier):
			continue
		_raumlicht(raum, d.lampen[raum], t)
	if _dunkel > 0.0:
		for raum: String in level._lampen:
			if not d.get("lampen", {}).has(raum):
				_raumlicht(raum, "", t)


func _raumlicht(raum: String, art: String, t: float) -> void:
	var k := 0
	for q: Array in level._lampen.get(raum, []):
		k += 1
		if not is_instance_valid(q[0]):
			continue
		var o: OmniLight3D = q[0]
		if not o.get_meta("an", false):
			continue
		var h := _muster(art, t, float(o.get_meta("phase", k * 1.7))) * (0.0 if _dunkel > 0.12 else 1.0)
		o.light_energy = float(o.get_meta("e")) * h
		if art == "farbwechsel":
			o.light_color = Werft.KUEHL.lerp(Color(String(d.farbe)), 0.5 + 0.5 * sin(t * 0.6 + k))
		if q[1]:
			(q[1] as ShaderMaterial).set_shader_parameter("glow_boost", 3.0 * h)
	if _dunkel <= 0.05 and art == "": # wieder wie zuvor
		for q: Array in level._lampen.get(raum, []):
			if is_instance_valid(q[0]) and (q[0] as Node).get_meta("an", false):
				(q[0] as OmniLight3D).light_energy = float((q[0] as Node).get_meta("e"))


## Zeile fuer Zeile, dann von vorn. Ab und zu verrutscht ein Zeichen.
func _tippen(r: Dictionary, dt: float, hier: Vector3) -> void:
	if not r.has("schirm") or not is_instance_valid(r.schirm):
		return
	var l: Label3D = r.schirm
	if not Netz.heil(r.n):
		l.queue_free()
		r.erase("schirm")
		return
	l.visible = r.an and _dunkel <= 0.0
	if not r.an or hier.distance_squared_to(l.global_position) > 90.0:
		return
	r.t += dt
	if r.t < 0.09:
		return
	r.t = 0.0
	r.k += 1
	var zeilen: Array = r.d.zeilen
	var bis: int = r.k
	var aus := PackedStringArray()
	for z: String in zeilen:
		if bis <= 0:
			break
		aus.push_back(z.left(bis))
		bis -= z.length() + 6
	if bis > 40:
		r.k = 0
	var t := "\n".join(aus.slice(maxi(0, aus.size() - int(r.reihen))))
	if rng.randf() < 0.04 and t.length() > 4:
		var wo := rng.randi() % t.length()
		if t[wo] != "\n":
			t[wo] = "#%&?/="[rng.randi() % 6]
	l.text = t + ("_" if r.k % 6 < 3 else "")

class_name Fischernetz
extends Node3D
## Schleppnetz (Taste 9): acht Meter weit, mit Zugseil und Schlaufe am Rand. Rechte Maustaste wirft es aus, gehalten zieht sie die
## Schlaufe zu und holt den Beutel heran, H macht ihn wieder auf oder packt das leere Netz ein.
## Gerechnet als Knoten (Verlet), die nur auf Zug halten: ein Netz laesst sich nicht schieben. Lose Teile druecken gegen die Maschen,
## und was sie dabei an Schwung verlieren, zieht ueber die Leine am Marder. Der Schneider brennt Loecher hinein. Durch die faellt Beute
## heraus, und mit durchtrenntem Zugseil geht der Beutel nicht mehr zu.
## Ist die Schlaufe zu, haelt die Beute als Gruppe um ihren Schwerpunkt zusammen und das Netz legt sich darum. Ein zerknuelltes Netz hat
## keine eindeutige Innenseite mehr, mit den Maschen allein ginge dort alles verloren.
## CutTool legt den Knoten an und reicht die Taste durch, wie bei player/kabelschiesser.gd.

const SPEICHEN := 16
const RINGE := 8
const WEIT := 4.0             ## m Halbmesser
const N := 1 + SPEICHEN * RINGE
const LEINE := 13.0           ## m
const KURZ := 1.7             ## m: naeher holt er den Beutel nicht
const ZU := 1.5               ## s, bis die Schlaufe zu ist
const HOLEN := 3.0            ## m/s
const RUNDEN := 5
const FLICKEN := 3.0          ## s je Masche, solange es eingepackt ist
const ZUGKRAFT := 420.0       ## N: mehr zieht nicht am Marder

static var alle: Array[Fischernetz] = []

var tool: CutTool
var draussen := false
var zug := 0.0                ## 0 offen, 1 Schlaufe zu
var eng := 1.0                ## so weit ist der geschlossene Beutel um die Beute gerafft
var leine := LEINE
var pts := PackedVector3Array()
var vor := PackedVector3Array()
var drin: Array[Loot] = []    ## im geschlossenen Beutel
var loch := PackedByteArray() ## je Masche
var seil_ab := false          ## Zugseil durchtrennt
var _paar := PackedInt32Array()     ## je Faden zwei Knoten
var _lang := PackedFloat32Array()   ## Laenge offen
var _fest := PackedInt32Array()     ## 0 Masche, 1 Zugseil
var _nah: Array[Loot] = []
var _wand := PackedVector3Array()   ## je Knoten die letzte Wand, Normale
var _wand_d := PackedFloat32Array()
var _wand_t := PackedInt32Array()
var _hitze := PackedFloat32Array()
var _gezogen := true
var _holt := false
var _einpacken := -1.0
var _t := 0
var _flick := 0.0
var _seit := 0.0
var _straff := false
var _kern := Vector3.ZERO     ## Schwerpunkt der Beute im geschlossenen Beutel
var _kern_v := Vector3.ZERO
var _quer := Vector3.RIGHT    ## Drehlage des Beutels um seine Achse
var _achse := Vector3.BACK    ## vom Boden zum Hals
var _kern_r := 1.0            ## so weit reicht die Beute um ihn
var _netz: MeshInstance3D
var _rand: MeshInstance3D
var _zugleine: MeshInstance3D
var _schwimmer: MultiMeshInstance3D
var _schlaufe: MeshInstance3D


static func _k(r: int, s: int) -> int:
	return 0 if r == 0 else 1 + (r - 1) * SPEICHEN + posmod(s, SPEICHEN)


func _ready() -> void:
	alle.push_back(self)
	set_meta("buendel", true) # kein schneidbares Teil
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	loch.resize(SPEICHEN * RINGE)
	_hitze.resize(SPEICHEN * RINGE)
	pts.resize(N)
	vor.resize(N)
	_wand.resize(N)
	_wand_d.resize(N)
	_wand_t.resize(N)
	for r in range(1, RINGE + 1):
		for s in SPEICHEN:
			_paar.append_array([_k(r - 1, s), _k(r, s), _k(r, s), _k(r, s + 1)])
			_lang.append_array([WEIT / RINGE, TAU * WEIT * r / RINGE / SPEICHEN])
			_fest.append_array([0, 1 if r == RINGE else 0])
	var garn := ShaderMaterial.new()
	garn.shader = load("res://player/fischernetz.gdshader")
	_netz = _bild(_maschen(), garn)
	_rand = _bild(_strang(), _seil(0.022, Color("d8772c"), true))
	_zugleine = _bild(_rand.mesh, _seil(0.014, Color("d8772c"), false))
	var k := MeshKit.new()
	k.mat(Color("e07a26"), 0.0, 0.55).ellipsoid(Vector3(0.085, 0.13, 0.085), 12, 8)
	k.mat(Color("e9e2d0"), 0.0, 0.6).cyl(0.088, 0.035, 12, 0.004)
	_schwimmer = MultiMeshInstance3D.new()
	_schwimmer.multimesh = MultiMesh.new()
	_schwimmer.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_schwimmer.multimesh.mesh = k.commit()
	_schwimmer.multimesh.instance_count = SPEICHEN
	_schwimmer.material_override = Look.variant(1.6)
	add_child(_schwimmer)
	k = MeshKit.new()
	k.mat(Color("d8772c"), 0.0, 0.85).torus(0.13, 0.022, 20, 7)
	k.mat(Color("9aa1a5"), 0.85, 0.35).push(Vector3(0.13, 0, 0)).cyl(0.034, 0.07, 10, 0.004).pop()
	_schlaufe = _bild(k.commit(), Look.variant(1.6))
	visible = false


func _exit_tree() -> void:
	alle.erase(self)


func _bild(m: Mesh, stoff: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = stoff
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi


func _seil(dick: float, farbe: Color, rund: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://player/seil.gdshader")
	m.set_shader_parameter("dick", dick)
	m.set_shader_parameter("farbe", farbe)
	m.set_shader_parameter("rund", rund)
	return m


## Rautenmaschen, feiner als die gerechneten Knoten. UV: dieses Ende (Speiche, Ring), UV2: das andere, COLOR.r: Seite des Fadens
func _maschen() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var um := 48
	var tief := 24
	var z := 0
	for j in tief:
		var schritt := 4 if j < 3 else (2 if j < 8 else 1) # zur Mitte hin laufen die Maschen zusammen
		for i in range(0, um, schritt):
			var a := Vector2(i + 0.5 * schritt * (j % 2), j)
			for q: float in [-0.5, 0.5]:
				var b := Vector2(a.x + q * schritt, j + 1)
				for e: Array in [[a, b, 0.0], [a, b, 1.0], [b, a, 1.0], [b, a, 0.0]]:
					st.set_uv(Vector2(e[0].x * SPEICHEN / um, e[0].y * RINGE / tief))
					st.set_uv2(Vector2(e[1].x * SPEICHEN / um, e[1].y * RINGE / tief))
					st.set_color(Color(e[2], 0, 0))
					st.set_normal(Vector3.UP)
					st.add_vertex(Vector3.ZERO)
				for v: int in [0, 1, 2, 0, 2, 3]:
					st.add_index(z + v)
				z += 4
	return st.commit()


func _strang() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in 97:
		for k in 7:
			st.set_uv(Vector2(r / 96.0, k / 6.0))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3.ZERO)
	for r in 96:
		for k in 6:
			var a := r * 7 + k
			for q: int in [a, a + 7, a + 1, a + 1, a + 7, a + 8]:
				st.add_index(q)
	return st.commit()


func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo or Maus.modus != Input.MOUSE_MODE_CAPTURED:
		return
	match (e as InputEventKey).physical_keycode:
		KEY_9:
			tool.pick(CutTool.NETZ)
			if tool.mode == CutTool.NETZ:
				tool.note = "Netz: Rechtsklick wirft es aus, halten zieht die Schlaufe zu. H: öffnen, dann einpacken"
		KEY_H:
			if tool.mode == CutTool.NETZ:
				loesen()


func schild() -> String:
	if not draussen:
		return "Netz"
	return "Netz %d Teile" % drin.size() if drin.size() else ("Netz zu" if zug >= 1.0 else "Netz offen")


func kg() -> float:
	var s := 0.0
	for l in drin:
		if is_instance_valid(l):
			s += l.mass
	return s


# --- Bedienen -----------------------------------------------------------------------------------------------

## Ein Tick mit gewaehltem Netz, gerufen von CutTool.step.
func step(_dt: float, down: bool, _o: Vector3, d: Vector3) -> void:
	var neu := down and not _gezogen
	if not down:
		_gezogen = false
	elif neu:
		_gezogen = true
	if tool.p.tension < 0.4 or _einpacken >= 0.0:
		_holt = false
		return
	if neu and not draussen:
		auswerfen(d)
		_holt = false
		return
	if neu:
		_holt = true
		if seil_ab:
			tool.note = "Das Zugseil ist durch, die Schlaufe geht nicht zu. H packt das Netz ein"
	if not down:
		_holt = false


func _bezug() -> Vector3:
	var b: Variant = tool.p.get("bezug")
	return b if b != null else Vector3.ZERO


func _hand() -> Vector3:
	return tool.p.chest.global_position - tool.p.chest.global_basis.y * 0.12


## Wirft das Netz: der Rand fliegt voraus und auseinander, die Mitte bleibt zurueck. So steht die Oeffnung nach vorn.
func auswerfen(d: Vector3) -> void:
	var p := tool.p
	var los := _hand() + d * 0.7
	var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := d.cross(x)
	var mit := p.chest.linear_velocity
	var dt := 1.0 / Engine.physics_ticks_per_second
	for r in RINGE + 1:
		for s in (1 if r == 0 else SPEICHEN):
			var a := TAU * s / SPEICHEN
			var raus := x * cos(a) + y * sin(a)
			var u := float(r) / RINGE
			var i := _k(r, s)
			pts[i] = los + raus * u * 0.35 + d * u * 0.25
			vor[i] = pts[i] - (mit + d * (4.2 + 3.2 * u) + raus * 5.5 * u) * dt
			_wand_t[i] = 0
	draussen = true
	visible = true
	zug = 0.0
	eng = 1.0
	leine = LEINE
	drin.clear()
	_seit = 0.0
	p._impulse(-d * 6.0 * 5.0) # fuenf Kilo Netz
	tool.note = "Rechte Maustaste halten: Schlaufe zuziehen"


## H: Ein geschlossener Beutel geht auf, ein offenes Netz wird eingepackt.
func loesen() -> void:
	if not draussen or _einpacken >= 0.0:
		return
	if zug > 0.15:
		tool.note = "Beutel offen, %d Teile frei. H packt das Netz ein" % drin.size() if drin.size() else "Netz offen. H packt es ein"
		for l in drin:
			if is_instance_valid(l):
				l.set_meta("gelegt", Engine.get_physics_frames()) # im Bergekorb gilt es als hineingelegt
		drin.clear()
		zug = 0.0
		eng = 1.0
		leine = LEINE
		_seit = 0.0
	else:
		_packen()


func _packen() -> void:
	_einpacken = 0.0
	drin.clear()
	_holt = false


# --- Rechnen ------------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	_t += 1
	if tool.mode != CutTool.NETZ:
		_gezogen = true
		_holt = false
	if not draussen:
		_flicken(dt)
		return
	_seit += dt
	if _einpacken >= 0.0:
		_einrollen(dt)
		return
	if _holt:
		if zug < 1.0:
			if not seil_ab:
				zug = minf(1.0, zug + dt / ZU)
				if zug >= 1.0:
					_schliessen()
		else:
			leine = maxf(KURZ, minf(leine, _abstand()) - HOLEN * dt)
			if drin.is_empty() and _abstand() <= KURZ + 0.3:
				_packen()
				tool.note = "Nichts gefangen, Netz eingepackt"
				return
	if zug >= 1.0 and drin.size():
		_beutel(dt)
		if drin.size():
			_umhuellen(dt)
			_zeichnen()
			return
	_knoten(dt)
	_faeden()
	if zug < 1.0:
		_beute(dt)
	_zeichnen()


func _abstand() -> float:
	return _hand().distance_to(_kern) - _kern_r if zug >= 1.0 and drin.size() else _hand().distance_to(pts[_k(RINGE, 0)])


## Der geschlossene Beutel: zusammenhalten, raffen, an der Leine ziehen, durch Loecher verlieren.
func _beutel(dt: float) -> void:
	for l: Loot in drin.duplicate():
		if not _frei(l):
			drin.erase(l) # verkauft, gegriffen oder eingebaut
	if drin.is_empty():
		return
	var m := 0.0
	var raum := 0.0
	_kern = Vector3.ZERO
	_kern_v = Vector3.ZERO
	for l in drin:
		_kern += l.global_position * l.mass
		_kern_v += l.linear_velocity * l.mass
		m += l.mass
		raum += pow(_dick(l) * 1.2, 3.0)
	_kern /= m
	_kern_v /= m
	# raffen: so eng, wie die Teile es zulassen
	var ziel := pow(raum, 1.0 / 3.0) * 1.2
	_kern_r = move_toward(_kern_r, ziel, dt * 0.9)
	eng = clampf(PI * _kern_r * 1.15 / WEIT, 0.2, 1.0)
	var rest := Vector3.ZERO
	var gibt := {}
	for l in drin:
		var x := l.global_position - _kern
		var weit := x.length()
		var v := l.linear_velocity - _kern_v
		var dv := -v * minf(2.2 * dt, 1.0) # die Maschen reiben
		var ueber := weit - maxf(_kern_r - _dick(l), 0.03)
		if ueber > 0.0 and weit > 0.001:
			var n := x / weit
			dv -= n * (maxf(v.dot(n), 0.0) * 0.5 + minf(ueber * 2.5, 1.5) * minf(6.0 * dt, 1.0))
		gibt[l] = dv
		rest += dv * l.mass
	rest /= m # was die Teile untereinander abgeben, hebt sich auf
	# Leine: zieht beide zueinander, der leichtere gibt mehr nach
	var p := tool.p
	var weg := _kern - _hand()
	var lang := weg.length()
	var r := weg / maxf(lang, 0.001)
	var auseinander := (_kern_v - p.chest.linear_velocity).dot(r)
	var ab := lang - _kern_r - leine
	_straff = ab > -0.02
	var soll := INF
	if _holt and leine > KURZ + 0.02:
		soll = -minf(HOLEN, (lang - _kern_r - KURZ) * 2.0)
	elif ab > 0.0:
		soll = -minf(ab * 3.0, HOLEN)
	var beide := m * p.bau.kg / (m + p.bau.kg)
	var j := 0.0
	if auseinander > soll:
		j = -minf((auseinander - soll) * beide, ZUGKRAFT * dt)
	elif lang - _kern_r < KURZ and auseinander < 0.0: # er stemmt ihn ab, sonst rammt ihn die Beute
		j = minf(-auseinander * beide * 0.25, ZUGKRAFT * dt)
	for l: Loot in gibt:
		l.sleeping = false
		l.linear_velocity += gibt[l] - rest + r * (j / m)
		l.angular_velocity *= 1.0 - 1.5 * dt
	if j != 0.0:
		p._impulse(-r * j)
	if _t % 10 == 0 and loch.count(1):
		_verlieren()


## Legt die Maschen auf die Huelle der Beute: der Boden hinten, der Hals vorn an der Leine. Jeder Knoten sitzt dort, wo eine Ebene
## quer zu seiner Richtung das letzte Teil gerade noch beruehrt. So ragt nichts heraus, und jede Beute gibt ihre eigene Beule.
func _umhuellen(dt: float) -> void:
	var zur := (_hand() - _kern).normalized()
	_achse = (_achse + (zur - _achse) * minf(5.0 * dt, 1.0)).normalized()
	_quer = (_quer - _achse * _quer.dot(_achse)).normalized() if absf(_quer.dot(_achse)) < 0.99 else _achse.cross(Vector3.UP).normalized()
	var hoch := _achse.cross(_quer)
	var mitte := PackedVector3Array()
	var kanten: Array[Basis] = []
	for l in drin:
		var b := l.mesh_i.mesh.get_aabb()
		var x := l.global_transform
		mitte.push_back(x * b.get_center() - _kern)
		kanten.push_back(Basis(x.basis.x * b.size.x * 0.5, x.basis.y * b.size.y * 0.5, x.basis.z * b.size.z * 0.5))
	var vorn := 0.0
	var folgt := 1.0 - exp(-7.0 * dt)
	var mit := _kern_v * dt
	for r in RINGE + 1:
		var w := PI * 0.86 * r / (RINGE - 1.0)
		var c := -cos(w)
		var q := sin(w)
		for s in (1 if r == 0 else SPEICHEN):
			var i := _k(r, s)
			var a := TAU * s / SPEICHEN
			var rund := _quer * cos(a) + hoch * sin(a)
			var ziel: Vector3
			if r == RINGE: # Hals: das Zugseil haelt ihn zu
				ziel = _achse * (vorn + 0.22) + rund * 0.07
			else:
				var d := rund * q + _achse * c
				var weit := 0.1
				for k in mitte.size():
					var e := kanten[k]
					weit = maxf(weit, d.dot(mitte[k]) + absf(d.dot(e.x)) + absf(d.dot(e.y)) + absf(d.dot(e.z)))
				ziel = d * (weit + 0.04 + 0.03 * sin(i * 2.4)) # etwas Falten
				vorn = maxf(vorn, ziel.dot(_achse))
			var p := pts[i] + mit
			vor[i] = pts[i]
			pts[i] = p + (_kern + ziel - p) * folgt


## Was vor einem Loch liegt und hindurchpasst, faellt heraus.
func _verlieren() -> void:
	for l: Loot in drin.duplicate():
		for c in loch.size():
			if not loch[c]:
				continue
			var q := c / SPEICHEN
			var s := c % SPEICHEN
			var a := pts[_k(q, s)]
			var b := pts[_k(q + 1, s + 1)]
			if WEIT * eng / RINGE * sqrt(loch.count(1)) > _dick(l) and l.global_position.distance_to((a + b) * 0.5) < _dick(l) + 0.3:
				drin.erase(l)
				l.linear_velocity += ((a + b) * 0.5 - _kern).normalized() * 0.5
				tool.note = "%s ist aus dem Netz gefallen" % l.title
				break


func _dick(l: Loot) -> float:
	return clampf(l.size * 0.62, 0.08, 1.0)


func _knoten(dt: float) -> void:
	var raum := get_world_3d().direct_space_state
	var strahl := PhysicsRayQueryParameters3D.new()
	strahl.collision_mask = Player.LAYER_WORLD
	var ref := _bezug() * dt
	var mitte := Vector3.ZERO
	var tempo := Vector3.ZERO
	for i in N:
		mitte += pts[i]
		tempo += pts[i] - vor[i]
	mitte /= N
	tempo /= N
	var gesamt := ref + (tempo - ref) * 0.994 # Schwimmer halten es mit Kaltgas in Ruhe
	# offen drueckt das Kaltgas der Schwimmer den Rand auseinander
	var achse := Vector3.ZERO
	var rand := Vector3.ZERO
	for s in SPEICHEN:
		rand += pts[_k(RINGE, s)]
	rand /= SPEICHEN
	for s in SPEICHEN:
		achse += (pts[_k(RINGE, s)] - rand).cross(pts[_k(RINGE, s + 1)] - rand)
	achse = achse.normalized()
	var spreizen := (1.0 - zug) * 5.0 * dt * dt
	var dehnung := 0.985
	for i in N:
		var p := pts[i]
		var v := gesamt + (p - vor[i] - tempo) * dehnung
		if i > (RINGE - 1) * SPEICHEN and spreizen > 0.0:
			var raus := p - rand
			raus -= achse * raus.dot(achse)
			var l := raus.length()
			if l > 0.01 and l < WEIT * 0.95:
				v += raus / l * spreizen
			v += achse * spreizen * 0.35 # die Oeffnung bleibt vorn, das Netz baucht nach hinten
		vor[i] = p
		if (_t + i) % 4 == 0:
			var rel := v - ref
			var weit := rel.length()
			if weit > 0.00002:
				strahl.from = p - rel / weit * 0.02
				strahl.to = p + rel / weit * maxf(weit * 6.0, 0.1)
				var h := raum.intersect_ray(strahl)
				if h.size() and (h.normal as Vector3) != Vector3.ZERO:
					_wand[i] = h.normal
					_wand_d[i] = (h.normal as Vector3).dot(h.position) + 0.025
					_wand_t[i] = _t + 9
		p += v
		if _wand_t[i] > _t:
			var n := _wand[i]
			_wand_d[i] += n.dot(ref)
			var tief := _wand_d[i] - n.dot(p)
			if tief > 0.0:
				p += n * minf(tief, 0.3)
				vor[i] = vor[i].lerp(p - ref, 0.25) # Reibung
		pts[i] = p


func _faeden() -> void:
	var enge := lerpf(1.0, 0.045, zug)
	for it in RUNDEN:
		var j := 0
		for f in _lang.size():
			var a := _paar[j]
			var b := _paar[j + 1]
			j += 2
			var soll := _lang[f]
			if soll < 0.0:
				continue
			soll *= enge if _fest[f] == 1 else eng
			var d := pts[b] - pts[a]
			var l2 := d.length_squared()
			if l2 <= soll * soll:
				continue
			var e := d * (0.5 * (1.0 - soll / sqrt(l2)))
			pts[a] += e
			pts[b] -= e
	# Leine von der Schlaufe zum Marder
	var h := _k(RINGE, 0)
	var weg := pts[h] - _hand()
	var w := weg.length()
	_straff = w > leine
	if _straff:
		var e := weg / w * (w - leine)
		pts[h] -= e
		if zug >= 1.0: # am geschlossenen Beutel zieht sie am ganzen Rand
			for s in range(1, SPEICHEN):
				pts[_k(RINGE, s)] -= e * 0.8


func _frei(l: Loot) -> bool:
	return is_instance_valid(l) and l.is_inside_tree() and not l.is_queued_for_deletion() and not l.freeze and l != tool.p.held and l != tool.p.traglast.teil and l.visible


## Lose Teile gegen die Maschen, solange die Schlaufe offen ist. Es zaehlt die Seite, auf der das Teil gerade ist.
func _beute(dt: float) -> void:
	if _t % 10 == 0:
		_nah.clear()
		var kasten := AABB(pts[0], Vector3.ZERO)
		for p in pts:
			kasten = kasten.expand(p)
		kasten = kasten.grow(1.2)
		for l: Loot in Loot.all:
			if is_instance_valid(l) and l.is_inside_tree() and kasten.has_point(l.global_position) and _nah.size() < 24:
				_nah.push_back(l)
	if _nah.is_empty():
		return
	var mitten := PackedVector3Array()
	var normalen := PackedVector3Array()
	var gross := PackedFloat32Array()
	var m := SPEICHEN * RINGE
	mitten.resize(m)
	normalen.resize(m)
	gross.resize(m)
	for r in RINGE:
		for s in SPEICHEN:
			var c := r * SPEICHEN + s
			var a := pts[_k(r, s)]
			var b := pts[_k(r + 1, s)]
			var e := pts[_k(r + 1, s + 1)]
			var f := pts[_k(r, s + 1)]
			mitten[c] = (a + b + e + f) * 0.25
			normalen[c] = (e - a).cross(f - b).normalized() # zeigt zur Oeffnung, also nach innen
			gross[c] = maxf((e - a).length(), (f - b).length()) * 0.55
	var ruck := Vector3.ZERO
	for l in _nah:
		if not _frei(l):
			continue
		var p := l.global_position
		var dick := _dick(l)
		var tief := 0.0
		var tn := Vector3.ZERO
		var tv := Vector3.ZERO
		for c in m:
			if loch[c]:
				continue
			var d := p - mitten[c]
			var reicht := dick + gross[c]
			if d.length_squared() > reicht * reicht:
				continue
			var n := normalen[c]
			var ab := d.dot(n)
			if ab < 0.0:
				n = -n
				ab = -ab
			if ab > dick or (d - n * ab).length() > gross[c] + dick * 0.3:
				continue
			var e := dick - ab
			var r := c / SPEICHEN
			var s := c % SPEICHEN
			var ecken := [_k(r, s), _k(r + 1, s), _k(r + 1, s + 1), _k(r, s + 1)]
			if e > tief:
				tief = e
				tn = n
				tv = Vector3.ZERO
				for i: int in ecken:
					tv += (pts[i] - vor[i]) * (0.25 / dt)
			var schub := -n * minf(e * 0.35, 0.12)
			for i: int in ecken:
				pts[i] += schub
		var alt := l.linear_velocity
		if tief > 0.0:
			var hin := (alt - tv).dot(tn)
			var dv := minf(tief, 0.5) * 38.0 * dt - minf(hin, 0.0) * 0.3
			l.linear_velocity += tn * minf(dv, 1.2)
			l.angular_velocity *= 0.97
		if l.linear_velocity != alt:
			l.sleeping = false
			ruck += (l.linear_velocity - alt) * l.mass
	if _straff and ruck != Vector3.ZERO:
		tool.p._impulse(-ruck.limit_length(ZUGKRAFT * dt))


## Raumwinkel aller Maschen: ringsum Netz ergibt eine volle Kugel
func umschliesst(p: Vector3) -> bool:
	var w := 0.0
	for r in RINGE:
		for s in SPEICHEN:
			var a := pts[_k(r, s)] - p
			var b := pts[_k(r + 1, s)] - p
			var c := pts[_k(r + 1, s + 1)] - p
			w += _winkel(a, b, c)
			if r > 0:
				w += _winkel(a, c, pts[_k(r, s + 1)] - p)
	return absf(w) > TAU


static func _winkel(a: Vector3, b: Vector3, c: Vector3) -> float:
	var la := a.length()
	var lb := b.length()
	var lc := c.length()
	return 2.0 * atan2(a.dot(b.cross(c)), la * lb * lc + a.dot(b) * lc + b.dot(c) * la + c.dot(a) * lb)


func _schliessen() -> void:
	drin.clear()
	for l: Loot in Loot.all:
		if _frei(l) and l.global_position.distance_to(pts[0]) < WEIT * 2.5 and umschliesst(l.global_position):
			drin.push_back(l)
			if not _nah.has(l):
				_nah.push_back(l)
	if drin.size():
		_kern = Vector3.ZERO
		for l in drin:
			_kern += l.global_position / drin.size()
		_kern_r = 0.5
		_achse = (_hand() - _kern).normalized()
		for l in drin:
			_kern_r = maxf(_kern_r, l.global_position.distance_to(_kern) + _dick(l))
		tool.note = "Beutel zu: %d %s, %.0f kg. Weiter halten holt ihn heran" % [drin.size(), "Teil" if drin.size() == 1 else "Teile", kg()]
	else:
		tool.note = "Schlaufe zu, aber nichts drin"


## Eingepackt wird zur Pfote hin, Reihe um Reihe
func _einrollen(dt: float) -> void:
	_einpacken += dt / 0.7
	var h := _hand()
	for i in N:
		pts[i] = pts[i].lerp(h, clampf(_einpacken * 0.35, 0.0, 1.0))
		vor[i] = pts[i]
	leine = 0.3
	_zeichnen()
	if _einpacken >= 1.0:
		_einpacken = -1.0
		draussen = false
		visible = false
		var n := loch.count(1)
		if n:
			tool.note = "Netz eingepackt, %d Maschen sind gerissen. Er flickt sie nebenbei" % n


func _flicken(dt: float) -> void:
	if loch.count(1) == 0 and not seil_ab:
		return
	_flick += dt
	if _flick < FLICKEN:
		return
	_flick = 0.0
	if seil_ab:
		seil_ab = false
	else:
		loch[loch.find(1)] = 0
	_faeden_neu()
	if loch.count(1) == 0:
		tool.note = "Das Netz ist geflickt"


## Ein Faden haelt, solange eine der beiden Maschen daneben heil ist.
func _faeden_neu() -> void:
	seil_ab = false
	for r in range(1, RINGE + 1):
		for s in SPEICHEN:
			var f := ((r - 1) * SPEICHEN + s) * 2
			var hier := (r - 1) * SPEICHEN + s
			var links := (r - 1) * SPEICHEN + posmod(s - 1, SPEICHEN)
			_lang[f] = -1.0 if loch[hier] and loch[links] else WEIT / RINGE
			var aussen: bool = r == RINGE or loch[r * SPEICHEN + s] == 1
			var weg: bool = loch[hier] == 1 and aussen
			_lang[f + 1] = -1.0 if weg else TAU * WEIT * r / RINGE / SPEICHEN
			seil_ab = seil_ab or weg and r == RINGE


## Der Schneider brennt durch, was der Strahl trifft (world/cutter.gd). sw: ganzer Schnittkoerper einer Form
func schneiden(a: Vector3, b: Vector3, sw: Dictionary, dt: float) -> void:
	if not draussen or _einpacken >= 0.0 or pts[0].distance_to(a) > WEIT * 2.0 + 4.0:
		return
	var neu := 0
	for r in RINGE:
		for s in SPEICHEN:
			var c := r * SPEICHEN + s
			if loch[c]:
				continue
			var p := pts[_k(r, s)]
			var q := pts[_k(r + 1, s)]
			var u := pts[_k(r + 1, s + 1)]
			var v := pts[_k(r, s + 1)]
			var durch := false
			if sw.size():
				durch = Slicer.crosses(sw, p, u) or Slicer.crosses(sw, q, v)
			elif Geometry3D.segment_intersects_triangle(a, b, p, q, u) != null or r > 0 and Geometry3D.segment_intersects_triangle(a, b, p, u, v) != null:
				_hitze[c] += dt
				durch = _hitze[c] > 0.06
			if durch:
				_hitze[c] = 0.0
				loch[c] = 1
				neu += 1
				Fx.sparks((p + u) * 0.5, (u - p).cross(v - q).normalized())
	if neu:
		var war := seil_ab
		_faeden_neu()
		if seil_ab and not war:
			zug = 0.0
			eng = 1.0
			drin.clear()
			tool.note = "Das Zugseil ist durch, der Beutel geht auf"


# --- Bild ---------------------------------------------------------------------------------------------------

func _zeichnen() -> void:
	var stoff := _netz.material_override as ShaderMaterial
	stoff.set_shader_parameter("pts", pts)
	var bits := PackedInt32Array([0, 0, 0, 0])
	for c in loch.size():
		if loch[c]:
			bits[c / 32] |= 1 << (c % 32)
	for k in 4: # GDScript rechnet mit 64 Bit, der Shader mit 32
		if bits[k] > 0x7fffffff:
			bits[k] -= 0x100000000
	stoff.set_shader_parameter("loch", bits)
	var rand := PackedVector3Array()
	var mitte := Vector3.ZERO
	for s in SPEICHEN:
		rand.push_back(pts[_k(RINGE, s)])
		mitte += rand[s]
	mitte /= SPEICHEN
	var kasten := AABB(pts[0], Vector3.ZERO)
	for p in pts:
		kasten = kasten.expand(p)
	_netz.custom_aabb = kasten.grow(0.3)
	_strecke(_rand, rand)
	_rand.visible = not seil_ab
	# Leine: straff gerade, sonst haengt sie in einem Bogen durch
	var von := _hand()
	var bis := rand[0]
	var lang := von.distance_to(bis)
	var bogen := sqrt(maxf(leine - lang, 0.0)) * 0.35
	var quer := (bis - von).cross(tool.p.chest.global_basis.x)
	quer = quer.normalized() if quer.length() > 0.001 else Vector3.UP
	var weg := PackedVector3Array()
	for k in SPEICHEN:
		var u := k / float(SPEICHEN - 1)
		weg.push_back(von.lerp(bis, u) + quer * sin(u * PI) * bogen + quer.cross(bis - von).normalized() * sin(u * TAU) * bogen * 0.4)
	_strecke(_zugleine, weg)
	var zur := (von - bis).normalized() if lang > 0.01 else Vector3.UP
	_schlaufe.global_transform = Transform3D(Basis(zur, quer, zur.cross(quer)).orthonormalized(), bis + zur * 0.13)
	for s in SPEICHEN:
		var laengs := (rand[(s + 1) % SPEICHEN] - rand[posmod(s - 1, SPEICHEN)])
		laengs = laengs.normalized() if laengs.length() > 0.001 else Vector3.UP
		var raus := rand[s] - mitte
		raus = raus.normalized() if raus.length() > 0.01 else Vector3.ZERO
		_schwimmer.multimesh.set_instance_transform(s, Transform3D(MeshKit.basis_y(laengs), rand[s] + raus * 0.09))
	_schwimmer.custom_aabb = kasten.grow(0.5)


func _strecke(mi: MeshInstance3D, p: PackedVector3Array) -> void:
	(mi.material_override as ShaderMaterial).set_shader_parameter("pts", p)
	var b := AABB(p[0], Vector3.ZERO)
	for q in p:
		b = b.expand(q)
	mi.custom_aabb = b.grow(0.3)

class_name Fell
extends RefCounted
## Fell des Marders: Schichten ueber allen Fellflaechen (fell.gdshader) und die Physik dazu.
## - Traegheit: je Koerperteil eine gedaempfte Feder, die gegen die Beschleunigung ausschlaegt und nachschwingt.
## - Kraftfelder: Schwerkraftplatten legen das Fell in Zugrichtung, Sog und Leckstrahlen lassen es flattern.
## - Strom: nahe an stromfuehrender Technik straeubt es sich, auch durch Wände. So merkt man eine Leitung, bevor man schneidet.
## Kosten: ein Zeichenaufruf je Koerperteil, mit dem Abstand weniger Schichten, ab 7 m keine.

const FEDER := 420.0              ## 1/s2
const DAEMPFUNG := 11.0           ## 1/s
const TRAEGE := 0.045             ## Auslenkung (Haarlaengen) je m/s2 Beschleunigung
const FELD := 0.3                 ## Auslenkung je m/s2 Kraftfeld
const HOECHST := 1.3

class Teil:
	var mi: MeshInstance3D
	var mm: MultiMeshInstance3D
	var netz: Mesh
	var ort := Vector3.ZERO       ## Messpunkt im Koerperteil
	var pos := Vector3.ZERO
	var vel := Vector3.ZERO
	var x := Vector3.ZERO
	var v := Vector3.ZERO

var an := true
var p: Player
var ladung := 0.0
var boe := 0.0
var quelle := 0.0                 ## gemessene Naehe zu Strom, 0..1
var funken := 0
var stoff: ShaderMaterial
var schwanz: ShaderMaterial
var schwanz_mm: MultiMesh
var _teile: Array[Teil] = []
var _schalen := {}
var _sw := [Teil.new(), Teil.new()]
var _uhr := 0.0
var _pause := 2.0
var _lagen := -1
var _erst := true
var glatter_schwanz := false


func _init(player: Player) -> void:
	p = player
	an = not OS.get_cmdline_user_args().has("ohnefell")
	stoff = ShaderMaterial.new()
	var s := Shader.new()
	s.code = Regung.im_shader(Look.faded((load("res://player/fell.gdshader") as Shader).code), "* laenge * (1.0 + 1.3 * ladung);")
	stoff.shader = s


func dazu(mi: MeshInstance3D, ort := Vector3.ZERO, haar := 0.0) -> void:
	var t := Teil.new()
	t.mi = mi
	t.ort = ort
	t.mm = MultiMeshInstance3D.new()
	t.mm.material_override = stoff
	t.mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.mm.set_instance_shader_parameter("haar", haar)
	mi.add_child(t.mm)
	_teile.push_back(t)


static func _stapel(m: Mesh, n := 12) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = n
	for k in n:
		mm.set_instance_transform(k, Transform3D.IDENTITY)
	return mm


## Fellnetze vorab bauen, damit beim Greifen oder Umschalten nichts ruckelt.
func vorbereiten(netze: Dictionary, bau: Koerperbau) -> void:
	if not an:
		return
	if netze.get("lid"): # so gross ist das Auge, dort waechst nichts
		bau.auge_r = maxf((netze.lid as Mesh).get_aabb().size.x * 0.5, 0.01)
	for id: String in netze:
		var m: Mesh = netze[id]
		if not _schalen.has(m):
			var s := schale(m, id, bau)
			_schalen[m] = _stapel(s) if s else null


## Nur die Fellflaechen eines Netzes (Leuchten 0.011, Rauheit 0.95), Punkte verschmolzen. Buescheln sind beidseitig,
## ihre Normalen heben sich beim Verschmelzen auf: daran werden sie erkannt und weggelassen.
static func schale(m: Mesh, id: String, bau: Koerperbau) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var uv2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var neu := {}
	var nv := PackedVector3Array()
	var nn := PackedVector3Array()
	var nc := PackedColorArray()
	var zahl := PackedInt32Array()
	var tri := PackedInt32Array()
	var wer := PackedInt32Array()
	wer.resize(v.size())
	for k in v.size():
		wer[k] = -1
		if absf(uv[k].x - 0.011) > 0.002 or uv2[k].y < 0.9:
			continue
		var key := Vector3i((v[k] * 10000.0).round())
		if not neu.has(key):
			neu[key] = nv.size()
			nv.push_back(v[k])
			nn.push_back(n[k])
			nc.push_back(c[k])
			zahl.push_back(1)
		else:
			var j: int = neu[key]
			nn[j] += n[k]
			zahl[j] += 1
		wer[k] = neu[key]
	for k in nv.size():
		var l := nn[k].length() / zahl[k]
		nn[k] = nn[k].normalized() if l > 0.45 else Vector3.ZERO
		nc[k].a = _laenge(id, nv[k], nn[k]) if bau.marder else _laenge_frei(id, nv[k], nn[k], bau)
	for k in range(0, ix.size(), 3):
		var i := wer[ix[k]]
		var j := wer[ix[k + 1]]
		var h := wer[ix[k + 2]]
		if i < 0 or j < 0 or h < 0 or i == j or j == h or i == h:
			continue
		if nn[i] == Vector3.ZERO or nn[j] == Vector3.ZERO or nn[h] == Vector3.ZERO or nc[i].a + nc[j].a + nc[h].a < 0.05:
			continue
		tri.append_array([i, j, h])
	if tri.is_empty():
		return null
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = nv
	o[Mesh.ARRAY_NORMAL] = nn
	o[Mesh.ARRAY_COLOR] = nc
	o[Mesh.ARRAY_INDEX] = tri
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	return am


## Haarlaenge 0..1: kurz an Schnauze, Zehen und unter Gurten, nichts an Augen und Sohlen.
static func _laenge(id: String, q: Vector3, n: Vector3) -> float:
	match id:
		"head":
			var auge := smoothstep(0.022, 0.05, Vector3(absf(q.x) - 0.05, q.y - 0.026, q.z + 0.094).length())
			var schnauze := lerpf(0.16, 1.0, smoothstep(-0.15, -0.07, q.z))
			var buegel := smoothstep(0.008, 0.02, absf(q.z - 0.038))
			var hoerer := smoothstep(0.022, 0.042, Vector2(q.y + 0.008, q.z - 0.038).length()) if absf(q.x) > 0.05 else 1.0
			return auge * schnauze * lerpf(0.3, 1.0, buegel) * lerpf(0.1, 1.0, hoerer)
		"lid": return 0.0
		"ear_l", "ear_r": return 0.3
		"hand_l", "hand_r", "foot_l", "foot_r", "griff_l", "griff_r":
			return 0.0 if n.y < -0.4 else lerpf(0.12, 0.5, smoothstep(-0.06, -0.015, q.z))
		"chest": return 0.45
		"neck", "waist", "pelvis": return 1.0
	return 0.6


## Fuer andere Koerper: dieselbe Idee, aber an ihren eigenen Massen gemessen.
static func _laenge_frei(id: String, q: Vector3, n: Vector3, bau: Koerperbau) -> float:
	match id:
		"head":
			var a := bau.auge
			var r := bau.kopf_r
			var auge := smoothstep(bau.auge_r * 1.12, bau.auge_r * 1.12 + r * 0.3, Vector3(absf(q.x) - a.x, q.y - a.y, q.z - a.z).length())
			var vorn := bau.schnauze - bau.kopf
			return auge * lerpf(0.2, 1.0, smoothstep(-vorn * 0.85, -vorn * 0.45, q.z))
		"lid": return 0.0
		"ear_l", "ear_r": return 0.35
		"hand_l", "hand_r", "griff_l", "griff_r", "foot_l", "foot_r":
			return 0.0 if n.y < -0.4 else 0.35
	return 0.85


## Nach einem Wechsel der Figur: Schichten und Federn neu anfangen.
func neu() -> void:
	_lagen = -1
	_erst = true


func schritt(dt: float, kamera: Vector3) -> void:
	if not an or dt <= 0.0:
		return
	dt = minf(dt, 0.05)
	_uhr -= dt
	if _uhr <= 0.0:
		_uhr = 0.2
		quelle = strom_nah(p.chest.global_position - p.chest.global_basis.z * 0.35)
		boe = lerpf(boe, minf(_stroemung(p.com) * 0.16, 1.0), 0.5)
	ladung = move_toward(ladung, quelle, dt * (2.2 if quelle > ladung else 0.9))
	_entladen(dt)
	# Schichten nach Abstand
	var d := kamera.distance_to(p.com)
	var lagen := 11 if d < 1.3 else (7 if d < 3.2 else (4 if d < 7.0 else 0))
	if lagen != _lagen:
		_lagen = lagen
		stoff.set_shader_parameter("lagen", float(maxi(lagen, 1)))
		schwanz.set_shader_parameter("lagen", 1.0 if glatter_schwanz else float(maxi(lagen, 1)))
		schwanz_mm.visible_instance_count = 1 if glatter_schwanz else lagen + 1
		for t in _teile:
			if t.mm.multimesh:
				t.mm.multimesh.visible_instance_count = lagen
	for m: ShaderMaterial in [stoff, schwanz]:
		m.set_shader_parameter("ladung", ladung)
		m.set_shader_parameter("boe", boe)
	var feld := p.field
	for t in _teile:
		if t.mi.mesh != t.netz:
			t.netz = t.mi.mesh
			t.mm.multimesh = _schalen.get(t.netz)
			if t.mm.multimesh:
				t.mm.multimesh.visible_instance_count = _lagen
		if t.mm.multimesh == null:
			continue
		var g := t.mi.global_transform
		_feder(t, g * t.ort, feld, dt)
		t.mm.set_instance_shader_parameter("zug", g.basis.inverse() * t.x)
	for k in 2:
		_feder(_sw[k], p.tail[3 if k == 0 else 9], feld, dt)
	schwanz.set_shader_parameter("zug_wurzel", (_sw[0] as Teil).x)
	schwanz.set_shader_parameter("zug_spitze", (_sw[1] as Teil).x)
	_erst = false


func _feder(t: Teil, ort: Vector3, feld: Vector3, dt: float) -> void:
	var v := (ort - t.pos) / dt
	if _erst or v.length() > 40.0: # Anfang oder versetzt
		v = Vector3.ZERO
		t.vel = Vector3.ZERO
	var glatt := t.vel.lerp(v, 1.0 - exp(-30.0 * dt))
	var a := ((glatt - t.vel) / dt).limit_length(60.0)
	t.pos = ort
	t.vel = glatt
	var ziel := (feld * FELD - a * TRAEGE).limit_length(HOECHST)
	# halbimplizit, bleibt auch bei 20 Bildern je Sekunde stabil
	t.v = (t.v + (ziel - t.x) * FEDER * dt) / (1.0 + DAEMPFUNG * dt + FEDER * dt * dt)
	t.x = (t.x + t.v * dt).limit_length(HOECHST * 1.2)


## Nur bewegte Luft und Gas, Schwerkraft laesst nichts flattern.
static func _stroemung(at: Vector3) -> float:
	var s := 0.0
	for f in Forces.all:
		if f.kind == Forces.Kind.GRAVITY:
			continue
		var l := (f.half - (f._inv * at).abs())
		s += f.strength * smoothstep(0.0, f.falloff, minf(l.x, minf(l.y, l.z)))
	return s


## Wie nah ist Strom? Offene Enden unter Spannung zaehlen am meisten, dann Geraete, dann heile Leitungen.
func strom_nah(at: Vector3) -> float:
	var s := 0.0
	if p.held is Loot and (p.held as Loot).id == "batteriekern":
		s = 0.55
	var level: Variant = p.get_parent().get("level") if p.is_inside_tree() else null
	if not is_instance_valid(level):
		return s
	var n: Netz = level.netz
	if n == null or not n.bereit:
		return s
	for g: Netz.Geraet in n.geraete.values():
		if g.laeuft and is_instance_valid(g.node) and (g.gibt.has("strom") or g.braucht.has("strom")):
			var gibt := g.gibt.has("strom")
			s = maxf(s, _nah(at.distance_to(g.node.global_position), 3.2 if gibt else 1.5) * (1.0 if gibt else 0.65))
	var nass: Dictionary = n.nass.get("strom", {})
	for l in n.straenge:
		if l.medium != "strom" or l.wege.is_empty():
			continue
		var a := nass.has(l.a)
		var b := nass.has(l.b)
		if not a and not b:
			continue
		if l.bruch.is_empty():
			for w: Array in l.wege:
				if at.distance_squared_to(w[0]) < 36.0:
					s = maxf(s, _nah(at.distance_to(Geometry3D.get_closest_point_to_segment(at, w[0], w[1])), 1.3) * 0.7)
			continue
		if a:
			s = maxf(s, _nah(at.distance_to(l.wege[l.bruch.min()][0]), 2.4))
		if b:
			s = maxf(s, _nah(at.distance_to(l.wege[l.bruch.max()][1]), 2.4))
	return s


static func _nah(d: float, weit: float) -> float:
	return smoothstep(weit, weit * 0.3, d)


## Stark geladen und mit einer Pfote am Metall: ein Funke springt ueber, das Fell zuckt und faellt zusammen. Harmlos.
func _entladen(dt: float) -> void:
	_pause -= dt
	if ladung < 0.8 or _pause > 0.0:
		return
	for l in p.limbs:
		if l.state == Player.PLANT and l.t < 0.2:
			Fx.sparks(l.foot, l.normal)
			for t in _teile:
				t.v += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 30.0
			ladung *= 0.25
			_pause = randf_range(3.0, 6.0)
			funken += 1
			return

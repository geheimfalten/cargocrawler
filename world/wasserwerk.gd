extends Node
## Behaelter, Saugduese, Rohre und Wirkungen des Wassers. Freies Wasser: world/wasser.gd
## Tank: Fuellstand und Schwappmasse, Impuls nur zwischen Wasser und Tank getauscht
## Angelegt von world/stoffe.gd, je Ort einmal

const WASSER_CR := 1.5              ## Cr je Liter, sauber
const DRECK_CR := 0.3
const BEHAELTER := {
	"ut_wassertank_sichtglas": {"liter": 1000.0, "start": 300.0, "hohl": AABB(Vector3(-0.50, 0.20, -0.50), Vector3(1.0, 1.23, 1.0)), "name": "Wassertank"},
	"ut_wassertank_gross": {"liter": 1000.0, "start": 300.0, "hohl": AABB(Vector3(-0.505, 0.198, -0.502), Vector3(1.01, 1.235, 1.005)), "name": "Wassertank"},
	"ut_wassertank_trag": {"liter": 100.0, "start": 50.0, "hohl": AABB(Vector3(-0.25, 0.07, -0.20), Vector3(0.5, 0.5, 0.4)), "name": "Tragbarer Wassertank"},
	"ut_auffangbecken": {"liter": 300.0, "start": 0.0, "hohl": AABB(Vector3(-0.55, 0.11, -0.55), Vector3(1.1, 0.26, 1.1)), "name": "Auffangbecken", "offen": true},
	"wr_wassertank": {"liter": 140.0, "start": 140.0, "hohl": AABB(Vector3(-0.7, -0.7, -1.5), Vector3(1.4, 1.4, 3.0)), "name": "", "modul": true}}
const DUESE := "ut_saugduese"
const DUESE_LITER := 30.0
const SOG_WEIT := 3.6
const SOG_STARK := 9.0
const SCHLUCK := 22.0               ## l/s
const SCHLUCK_PUMPE := 70.0
const SPRITZ_TEMPO := 6.0           ## m/s
const SPRITZ_MENGE := 7.0           ## l/s
const UMFUELLEN := 14.0             ## l/s
const ROHR_TEMPO := 1.9
const LECK_LITER := 1.2             ## l/s, wie Stellwerk.KG_LECK
const FROST_AB := 5.0               ## s im All bis zum ersten Eis
const FROST_ZEIT := 22.0            ## s bis durchgefroren
const ZUG_NAH := 0.28               ## m, Abstand nasser Kabelenden
const ZUG_TEMPO := 0.5              ## m/s
const TAUEN := 18.0                 ## s im Raum

class Tank:
	var l: Loot
	var art: Dictionary
	var liter := 0.0
	var trueb := 0.0
	var leer_kg := 10.0
	var wert0 := 0
	var name0 := ""
	var x := Vector3.ZERO           ## Lage der Schwappmasse im Hohlraum, Tankmasse
	var u := Vector3.ZERO           ## ihr Tempo, Welt
	var n := Vector3.DOWN           ## zu dieser Seite liegt das Wasser, Tankmasse
	var xf := Transform3D.IDENTITY
	var v := Vector3.ZERO
	var w := Vector3.ZERO
	var ruhe := 0
	var welle := 0.0
	var bild: MeshInstance3D
	var stoff: ShaderMaterial
	var scheibe: MeshInstance3D
	var gezeigt := Vector4.INF
	var anteil := 1.0
	var sp := Vector3.ZERO          ## Schwerpunkt, Welt, gegen den Ursprung

var level: Level
var tanks := {}                     ## Instanz-Id -> Tank
var ms := 0.0
var _tick := 0
var _gaeste: Array[Dictionary] = []
var _saugt := ""                    ## "", "frei", "aus", "in", "spritz"
var _eis := {}                      ## Eisbrocken -> s im Raum
var _bruecken := {}                 ## Anschluss|Anschluss -> Straenge
var _kurz := {}                     ## Geraet -> Restzeit
var _schlag := 0.0
var _live := {}                     ## Stuecke unter Strom
var _enden: Array[Dictionary] = []
var _griff := []                   ## [Kabel, Ende] zum letzten _kabelende
var _gesagt := {}
var _proben := PackedVector3Array()
var hand: Loot                      ## Probe: diese Duese statt der gehaltenen
var taste := -1                     ## Probe: 0 aus, 1 saugen, 2 spritzen, -1 echte Taste


func _ready() -> void:
	process_physics_priority = 30
	for a in 6:
		for b in 6:
			for c in 6:
				_proben.push_back(Vector3(a, b, c) / 2.5 - Vector3.ONE)


func _melden(t: String, pause := 3.0) -> void:
	var jetzt := Time.get_ticks_msec() / 1000.0
	if jetzt < float(_gesagt.get(t, 0.0)):
		return
	_gesagt[t] = jetzt + pause
	if level.netz != null and level.netz.has_signal("gemeldet"):
		level.netz.gemeldet.emit(t)


## Nur ein Wasserwerk je Szene rechnet: das des Schiffs, bei dem man ist
func _dran() -> bool:
	var n: Node = level.get_parent()
	while n:
		var x: Variant = n.get("level")
		if x is Level:
			return x == level
		n = n.get_parent()
	return true


func _physics_process(dt: float) -> void:
	_tick += 1
	if not is_instance_valid(level) or not _dran():
		return
	var t0 := Time.get_ticks_usec()
	if _tick == 40 and OS.get_cmdline_user_args().has("wasser") and level.player:
		_vorfuehrung()
	if _tick % 12 == 1:
		_suchen()
	for id: int in tanks.keys():
		_tank(id, tanks[id], dt)
	_duese(dt)
	_rohre(dt)
	if _tick % 12 == 5:
		_leitungslecks(12.0 * dt)
	if Wasser.da(level):
		if _tick % (2 if _saugt == "spritz" else 6) == 0:
			_loeschen()
		if _tick % 10 == 4:
			_strom(10.0 * dt)
		if _tick % 30 == 7:
			_kaelte(30.0 * dt)
			_schmutz()
		_schlag -= dt
		_figur()
	if _eis.size() and _tick % 30 == 9:
		_tauen(30.0 * dt)
	ms = lerpf(ms, (Time.get_ticks_usec() - t0) / 1000.0, 0.03)


## Startargument wasser: alles vor die Figur, an jedem Ort
func _vorfuehrung() -> void:
	var f := level.player
	var b := f.chest.global_basis
	var o := f.com - b.z * 3.2
	for q: Array in [["ut_saugduese", 4.0, 90, Vector3(0.75, -0.5, 1.5), -1.0, "Saugdüse"], ["ut_wassertank_sichtglas", 60.0, 300, Vector3(-1.9, -1.1, -1.2), 400.0, "Wassertank"], ["ut_auffangbecken", 20.0, 60, Vector3(1.9, -1.2, -0.9), 0.0, "Auffangbecken"]]:
		if level.has_meta("wasserzeug"): # steht dort schon, main.gd
			break
		var l := Loot.make(q[0], q[5], q[1], q[2])
		l.is_module = true
		if q[4] >= 0.0:
			l.set_meta("pegel", q[4])
		l.position = o + b * (q[3] as Vector3)
		level.add_child(l)
	var w := Wasser.bei(level)
	for s: float in [-1.0, 1.0]: # zwei Massen zu 50 l, Streifschuss
		var n := 0
		while n < 100:
			var q := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 2.0
			if q.length() > 1.0:
				continue
			n += 1
			q *= Vector3(0.40, 0.173, 0.173)
			w.dazu(o + b * (Vector3(s * 1.15, 0.30 + s * 0.09, 0.5) + q), b * (Vector3(-s * 0.95, 0, 0) + Vector3(0, 0, 1.6).cross(q)), 0.5)
	var boden := PhysicsRayQueryParameters3D.create(o + b * Vector3(-0.2, 0, -1.6), o + b * Vector3(-0.2, -6, -1.6), Player.LAYER_WORLD)
	var t := level.get_world_3d().direct_space_state.intersect_ray(boden)
	if not level.has_meta("wasserzeug"):
		Spinne.setzen(level, (t.position as Vector3) + (t.normal as Vector3) * 0.95 if t else o - b.z * 2.0, t.normal if t else Vector3.UP)
	Feuer.bei(level).dazu(o + b * Vector3(1.6, 1.3, -1.2), Vector3.ZERO, 0.1, true)


func _suchen() -> void:
	for l: Loot in Loot.all:
		if l.piece or not BEHAELTER.has(l.id) or tanks.has(l.get_instance_id()) or l.has_meta("ausgelaufen") or l.is_queued_for_deletion() or not l.is_inside_tree():
			continue
		if l.share < 0.98:
			continue
		var t := Tank.new()
		t.l = l
		t.art = BEHAELTER[l.id]
		t.liter = float(l.get_meta("pegel", t.art.start))
		t.trueb = float(l.get_meta("trueb", 0.0))
		t.leer_kg = l.kg
		if not l.has_meta("wert_leer"):
			l.set_meta("wert_leer", l.value)
		t.wert0 = l.get_meta("wert_leer")
		t.name0 = l.title
		if t.art.has("modul"):
			t.leer_kg = maxf(l.kg - float(t.art.liter), 20.0)
			var s := _stellung(l)
			t.liter = float(s.stand) * float(t.art.liter) if s else float(l.get_meta("pegel", t.art.start))
		else:
			t.name0 = t.art.name
		tanks[l.get_instance_id()] = t
		t.xf = l.global_transform
		t.u = l.linear_velocity
		_zeichnen(t)
		pegel(t, t.liter)
	for id: int in tanks.keys():
		if not is_instance_valid(tanks[id].l):
			tanks.erase(id)


func _stellung(l: Loot) -> Stellwerk.Stellung:
	if level.netz is Stellwerk:
		for s: Stellwerk.Stellung in (level.netz as Stellwerk).stellungen.values():
			if s.g.node == l:
				return s
	return null


## Neuer Fuellstand: Masse, Wert, Name
func pegel(t: Tank, liter: float, trueb := -1.0) -> void:
	if trueb >= 0.0 and liter > t.liter and liter > 0.0:
		t.trueb = (t.trueb * t.liter + trueb * (liter - t.liter)) / liter
	t.liter = clampf(liter, 0.0, t.art.liter)
	t.ruhe = 0
	var l := t.l
	l.set_meta("pegel", t.liter)
	l.set_meta("trueb", t.trueb)
	if t.art.has("modul"):
		var s := _stellung(l)
		if s and l.freeze:
			return
	else:
		l.value = t.wert0 + int(t.liter * lerpf(WASSER_CR, DRECK_CR, t.trueb))
		l.title = "%s, %d l%s" % [t.name0, roundi(t.liter), " verschmutzt" if t.trueb > 0.3 and t.liter > 0.5 else ""]
	l.mass = maxf(t.leer_kg + t.liter - _lose_kg(t), 0.5)


## Beweglicher Anteil: voll 0, halb voll die Haelfte
func _lose_kg(t: Tank) -> float:
	if t.art.has("offen"):
		return 0.0
	return t.liter * (1.0 - t.liter / float(t.art.liter))


func _heil(t: Tank) -> bool:
	if t.l.share == t.anteil:
		return true
	t.anteil = t.l.share
	return not _undicht(t)


## Loch in den Waenden: Raster auf den sechs Seiten des Hohlraums, verglichen mit dem heilen Modell
func _undicht(t: Tank) -> bool:
	var ganz: Mesh = load("res://assets/meshes/%s.res" % t.l.id)
	return _luecken(t.l.mesh_i.mesh, t.art.hohl, t.l.versatz) > _luecken(ganz, t.art.hohl, Vector3.ZERO)


static func _luecken(m: Mesh, hohl: AABB, versatz: Vector3) -> int:
	const N := 9
	var f := m.get_faces()
	var c := hohl.get_center() - versatz
	var h := hohl.size * 0.5
	var zu := PackedByteArray()
	zu.resize(6 * N * N)
	for t in range(0, f.size(), 3):
		var q := [f[t] - c, f[t + 1] - c, f[t + 2] - c]
		for a in 3:
			var lo: float = minf(q[0][a], minf(q[1][a], q[2][a]))
			var hi: float = maxf(q[0][a], maxf(q[1][a], q[2][a]))
			var u := (a + 1) % 3
			var v := (a + 2) % 3
			for s in 2:
				var nah := hi if s else -lo # tiefster Punkt nach aussen
				var fern := lo if s else -hi
				if nah < h[a] * 0.8 or fern > h[a] + 0.14:
					continue
				var pa := Vector2(q[0][u] / h[u], q[0][v] / h[v])
				var pb := Vector2(q[1][u] / h[u], q[1][v] / h[v])
				var pc := Vector2(q[2][u] / h[u], q[2][v] / h[v])
				var mi := pa.min(pb).min(pc)
				var ma := pa.max(pb).max(pc)
				for i in range(maxi(0, ceili((mi.x / 0.94 + 1.0) * 0.5 * (N - 1))), mini(N - 1, floori((ma.x / 0.94 + 1.0) * 0.5 * (N - 1))) + 1):
					for j in range(maxi(0, ceili((mi.y / 0.94 + 1.0) * 0.5 * (N - 1))), mini(N - 1, floori((ma.y / 0.94 + 1.0) * 0.5 * (N - 1))) + 1):
						var k := (a * 2 + s) * N * N + i * N + j
						if zu[k] == 0 and Geometry2D.point_is_inside_triangle(Vector2(i, j) * 2.0 / (N - 1) * 0.94 - Vector2.ONE * 0.94, pa, pb, pc):
							zu[k] = 1
	return zu.count(0)


func _tank(id: int, t: Tank, dt: float) -> void:
	if not is_instance_valid(t.l) or t.l.is_queued_for_deletion():
		tanks.erase(id)
		return
	if not t.l.is_inside_tree(): # im Rucksack: Stand bleibt in den Metadaten
		for k: Node in [t.bild, t.scheibe]:
			if is_instance_valid(k):
				k.queue_free()
		tanks.erase(id)
		return
	if not _heil(t):
		tanks.erase(id)
		_oeffnen(t)
		return
	if t.liter > 0.05:
		_schwappen(t, dt)
	t.xf = t.l.global_transform
	t.v = t.l.linear_velocity
	t.w = t.l.angular_velocity
	t.sp = Wasser.schwerpunkt(t.l)


## Schwappmasse: frei bis zur Wand, dort unelastischer Stoss. Impuls bleibt erhalten
func _schwappen(t: Tank, dt: float) -> void:
	var l := t.l
	var fest := l.freeze
	var hohl: AABB = t.art.hohl
	var c := hohl.get_center()
	var mw := _lose_kg(t)
	var b := l.global_basis.orthonormalized()
	var bv := Vector3.ZERO if fest else l.linear_velocity
	var bw := Vector3.ZERO if fest else l.angular_velocity
	var arm := b * (c + t.x)
	var sp := Wasser.schwerpunkt(l) # linear_velocity gilt am Schwerpunkt
	var vb := bv + bw.cross(arm - sp)
	var rel := t.u - vb
	if rel.length_squared() < 0.0001 and (t.u - t.v).length_squared() < 0.0004 and bw.length_squared() < 0.0004:
		t.ruhe += 1
	else:
		t.ruhe = 0
	if t.ruhe > 60 or mw < 0.05:
		t.u = vb
		t.welle = move_toward(t.welle, 0.0, dt)
		return
	# Tempo im Tank, dann Lage und Anschlag
	var lokal := b.inverse() * rel
	t.x += lokal * dt
	var frei := hohl.size * 0.5 * (1.0 - t.liter / float(t.art.liter))
	var mb := l.mass
	var mu := mw if fest else mw * mb / (mw + mb)
	var j := Vector3.ZERO # Impuls auf das Wasser, Tankmasse
	for a in 3:
		if absf(t.x[a]) > frei[a]:
			var s := signf(t.x[a])
			t.x[a] = s * frei[a]
			if lokal[a] * s > 0.0:
				j[a] -= lokal[a] * 1.18 * mu
				t.welle = minf(t.welle + absf(lokal[a]) * 0.10, 0.12)
	# Reibung an den Waenden
	j -= lokal * mu * minf(0.55 * dt, 1.0)
	if j != Vector3.ZERO:
		var jw := b * j
		t.u += jw / mw
		if not fest:
			l.apply_impulse(-jw, arm)
	t.welle = move_toward(t.welle, 0.0, dt * (0.03 + t.welle * 0.5))
	# Wasser sammelt sich dort, wohin es treibt
	var hin := t.x / (frei + Vector3.ONE * 0.001)
	if hin.length() > 0.25:
		t.n = t.n.slerp(hin.normalized(), minf(1.0, dt * 7.0)) if t.n.dot(hin.normalized()) > -0.98 else (t.n + Vector3(0.1, 0.05, 0.08)).normalized()


## Schnitt durch den Hohlraum: Inhalt wird zu freiem Wasser, dort wo er liegt
func _oeffnen(t: Tank) -> void:
	var l := t.l
	for k: Node in [t.bild, t.scheibe]:
		if is_instance_valid(k):
			k.queue_free()
	var liter := t.liter
	if t.art.has("modul"):
		var s := _stellung(l)
		if s:
			liter = s.stand * float(t.art.liter)
			s.stand = 0.0
	l.set_meta("ausgelaufen", true)
	l.set_meta("pegel", 0.0)
	if not t.art.has("modul"):
		l.title = t.name0 + " (Teil)"
		l.value = int(t.wert0 * l.share * 0.6)
	if liter < 0.2:
		return
	var w := Wasser.bei(level)
	var hohl: AABB = (t.art.hohl as AABB).grow(-0.03)
	var platz := maxi(20, w.grenze - w.p.size())
	var korn := maxf(Wasser.KORN, liter / minf(platz, 170.0))
	var s := Wasser.abstand(korn) * 0.98
	var orte: Array[Vector3] = []
	var zahl := Vector3i((hohl.size / s).floor()).max(Vector3i.ONE)
	for a in zahl.x:
		for b in zahl.y:
			for c in zahl.z:
				orte.push_back(hohl.position + (Vector3(a, b, c) + Vector3.ONE * 0.5) * hohl.size / Vector3(zahl))
	var n := t.n
	orte.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(n) > b.dot(n))
	var m := clampi(ceili(liter / korn), 1, orte.size())
	var welt := PackedVector3Array()
	for i in m:
		welt.push_back(t.xf * orte[i])
	var mitte := t.xf * hohl.get_center()
	var extra := t.u - (t.v + t.w.cross(mitte - t.xf.origin - t.sp)) if not l.freeze else Vector3.ZERO
	w.schwall(welt, liter, func(q: Vector3) -> Vector3: return t.v + t.w.cross(q - t.xf.origin - t.sp) + extra * 0.8, t.trueb)
	_melden("%s ist offen: %d Liter Wasser" % [t.name0, roundi(liter)])


# --- Fuellung zeichnen -------------------------------------------------------

func _zeichnen(t: Tank) -> void:
	if t.art.has("modul") or DisplayServer.get_name() == "headless":
		return
	var hohl: AABB = t.art.hohl
	t.bild = MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = hohl.size - Vector3.ONE * 0.012
	t.bild.mesh = q
	t.bild.position = hohl.get_center()
	t.bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.stoff = ShaderMaterial.new()
	t.stoff.shader = preload("res://kit/wasser_tank.gdshader")
	t.bild.material_override = t.stoff
	t.l.add_child(t.bild)
	var g := "res://assets/meshes/%s_scheibe.res" % t.l.id
	if ResourceLoader.exists(g):
		t.scheibe = MeshInstance3D.new()
		t.scheibe.mesh = load(g)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.75, 0.9, 0.92, 0.10)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.05
		m.metallic_specular = 0.8
		m.render_priority = 1
		t.scheibe.material_override = m
		t.scheibe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.l.add_child(t.scheibe)


func _process(_dt: float) -> void:
	for t: Tank in tanks.values():
		if not is_instance_valid(t.bild) or not is_instance_valid(t.l):
			continue
		t.bild.visible = t.liter > 0.3
		if not t.bild.visible:
			continue
		var n := Vector3.DOWN if t.art.has("offen") else t.n
		var jetzt := Vector4(n.x, n.y, n.z, t.liter)
		if t.gezeigt.distance_squared_to(jetzt) > 0.0002:
			t.gezeigt = jetzt
			t.stoff.set_shader_parameter("ebene", Vector4(n.x, n.y, n.z, _tiefe(n, (t.art.hohl as AABB).size * 0.5, t.liter / float(t.art.liter))))
			t.stoff.set_shader_parameter("schmutz", t.trueb)
		t.stoff.set_shader_parameter("welle", t.welle)


## Abstand der Oberflaeche von der Mitte, so dass der Anteil f des Quaders dahinter liegt
func _tiefe(n: Vector3, halb: Vector3, f: float) -> float:
	var d := PackedFloat32Array()
	for q in _proben:
		d.push_back((q * halb).dot(n))
	d.sort()
	var k := (1.0 - f) * (d.size() - 1)
	return lerpf(d[int(k)], d[mini(int(k) + 1, d.size() - 1)], k - int(k))


# --- Saugduese ---------------------------------------------------------------

func _in_hand() -> Loot:
	if is_instance_valid(hand):
		return hand
	var f := level.player
	if not is_instance_valid(f) or not is_instance_valid(f.held):
		return null
	var l := f.held as Loot
	return l if l and l.id == DUESE and not l.piece else null


func _will() -> String:
	if taste >= 0:
		return ["", "saug", "spritz"][taste]
	if not Input.is_action_pressed("bedienen"):
		return ""
	return "spritz" if Input.is_action_pressed("sprint") else "saug"


func behaelter_bei(at: Vector3, weit: float) -> Tank:
	var best: Tank = null
	var bd := weit
	for t: Tank in tanks.values():
		if not is_instance_valid(t.l) or t.art.has("modul"):
			continue
		var b: AABB = t.art.hohl
		var q := t.l.global_transform.affine_inverse() * at
		var d := q.distance_to(q.clamp(b.position, b.end))
		if d < bd:
			bd = d
			best = t
	return best


## Vorrat der Duese: eigener Behaelter (eine Fluessigkeit) oder Pumpe am Schlauch (beide getrennt)
static func _pumpe(d: Loot) -> Schlauchpumpe:
	var s: Variant = d.get_meta("pumpe", null)
	return s if is_instance_valid(s) and (s as Schlauchpumpe).verbunden() else null


func _platz(d: Loot, art: String) -> float:
	var s := _pumpe(d)
	if s:
		return s.platz(art)
	var voll := float(d.get_meta("wasser", 0.0))
	return DUESE_LITER - voll if voll < 0.05 or String(d.get_meta("mittel", "wasser")) == art else 0.0


func _mittel(d: Loot) -> String:
	var s := _pumpe(d)
	return s.mittel if s else String(d.get_meta("mittel", "wasser"))


func _vorrat(d: Loot, art: String) -> float:
	var s := _pumpe(d)
	if s:
		return s.inhalt[art]
	return float(d.get_meta("wasser", 0.0)) if String(d.get_meta("mittel", "wasser")) == art else 0.0


## m negativ: entnehmen
func _buchen(d: Loot, art: String, m: float, trueb := 0.0) -> void:
	var s := _pumpe(d)
	if s:
		s.hinein(art, m, trueb)
		return
	var voll := float(d.get_meta("wasser", 0.0))
	if voll < 0.05 and m > 0.0:
		d.set_meta("mittel", art)
	if m > 0.0:
		d.set_meta("trueb", (float(d.get_meta("trueb", 0.0)) * voll + trueb * m) / (voll + m))
	voll = maxf(0.0, voll + m)
	if voll < 0.0005:
		voll = 0.0
	d.set_meta("wasser", voll)
	d.title = "Saugdüse, %d l%s" % [roundi(voll), " Treibstoff" if voll > 0.0 and String(d.get_meta("mittel", "wasser")) == "sprit" else ""]
	if not d.has_meta("leer_kg"):
		d.set_meta("leer_kg", d.kg)
	d.mass = float(d.get_meta("leer_kg")) + voll


var _kegel: MeshInstance3D


## Hauch des Ansaugbereichs, solange gesaugt wird
func _kegel_zeigen(spitze: Vector3, vor: Vector3) -> void:
	if _kegel == null:
		var c := CylinderMesh.new()
		c.bottom_radius = Wasser.KEGEL_VORN * 0.6
		c.top_radius = Wasser.KEGEL_VORN + SOG_WEIT * Wasser.KEGEL_WEIT
		c.height = SOG_WEIT
		c.radial_segments = 28
		c.rings = 1
		c.cap_top = false
		c.cap_bottom = false
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(0.6, 0.9, 1.0, 0.045)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_kegel = MeshInstance3D.new()
		_kegel.mesh = c
		_kegel.material_override = m
		_kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_kegel.set_meta("buendel", true)
		level.add_child(_kegel)
	_kegel.visible = true
	_kegel.global_transform = Transform3D(MeshKit.basis_y(vor), spitze + vor * SOG_WEIT * 0.5)


func _duese(dt: float) -> void:
	var quellen := []
	if Wasser.da(level):
		quellen.push_back([Wasser.bei(level), "wasser"])
	if Wasser.sprit_da(level):
		quellen.push_back([Wasser.sprit(level), "sprit"])
	for q: Array in quellen:
		(q[0] as Wasser).sog.clear()
	if _kegel:
		_kegel.visible = false
	var d := _in_hand()
	var will := _will() if d else ""
	if will == "":
		_saugt = ""
		return
	var spitze := d.global_transform * Vector3(0, 0.114, -0.47)
	var vor := -d.global_basis.z.normalized()
	var s := _pumpe(d)
	if s and not s.gesteuert():
		_melden("Kein Signal zur Pumpe: Das Datenkabel ist durch")
		return
	if will == "spritz":
		_spruehen(d, s, spitze, vor, dt)
		return
	var kette := _rohrkette(spitze) if _tick % 6 == 0 or not d.has_meta("kette") else (d.get_meta("kette") as Array)
	d.set_meta("kette", kette)
	var ab := kette.size() >= 2 # Rohr dahinter: Duese pumpt durch
	var nah := false
	for q: Array in quellen:
		nah = nah or _wasser_vor(q[0], spitze, vor)
	var t := behaelter_bei(spitze, 0.45)
	var voll := _vorrat(d, "wasser")
	if _saugt in ["", "spritz"] or _saugt == "frei" and not nah and t != null or _saugt != "frei" and t == null:
		_saugt = "frei" if nah or t == null else ("in" if voll > 1.0 and s == null else "aus")
	match _saugt:
		"frei":
			_kegel_zeigen(spitze, vor)
			var rest := (SCHLUCK if s == null else SCHLUCK_PUMPE) * dt
			for q: Array in quellen:
				rest = _schlucken(q[0], q[1], d, spitze, vor, kette if ab else [], rest)
		"aus":
			var m := minf(minf(t.liter, _platz(d, "wasser")), UMFUELLEN * (1.0 if s == null else 3.0) * dt)
			if m > 0.0:
				_buchen(d, "wasser", m, t.trueb)
				pegel(t, t.liter - m)
		"in":
			_in_tank(d, t, dt)


func _in_tank(d: Loot, t: Tank, dt: float) -> void:
	if _mittel(d) == "sprit" and _vorrat(d, "sprit") > 0.05:
		_melden("In diesen Tank gehört Wasser")
		return
	var m := minf(minf(_vorrat(d, "wasser"), float(t.art.liter) - t.liter), UMFUELLEN * (1.0 if _pumpe(d) == null else 3.0) * dt)
	if m > 0.0:
		pegel(t, t.liter + m, float(d.get_meta("trueb", 0.0)))
		_buchen(d, "wasser", -m)
	elif _vorrat(d, "wasser") > 0.0:
		_melden("%s ist voll" % t.name0)


func _schlucken(w: Wasser, art: String, d: Loot, spitze: Vector3, vor: Vector3, kette: Array, rest: float) -> float:
	if w.p.is_empty():
		return rest
	var ab := kette.size() >= 2 and art == "wasser"
	if not ab and _platz(d, art) < 0.1:
		if _wasser_vor(w, spitze, vor):
			_melden("Voll" if _pumpe(d) else ("Die Saugdüse ist voll" if _mittel(d) == art else "Erst leeren: Wasser und Treibstoff nicht mischen"))
		return rest
	w.sog.push_back([spitze, vor, SOG_WEIT, SOG_STARK])
	w.wecken()
	for i in range(w.p.size() - 1, -1, -1):
		if rest <= 0.0:
			break
		if (w.p[i] - spitze).length() > 0.30 + Wasser.abstand(w.l[i]) * 0.5:
			continue
		var m := w.l[i] if ab else minf(w.l[i], _platz(d, art))
		if m <= 0.001:
			break
		if ab:
			_ins_rohr(kette, m, w.trueb[i])
		else:
			_buchen(d, art, m, w.trueb[i])
		rest -= m
		if m >= w.l[i] - 0.001:
			w.weg(i)
		else:
			w.l[i] -= m
	return rest


## Wasser loescht, Treibstoff brennt, sobald er eine Flamme trifft
func _spruehen(d: Loot, s: Schlauchpumpe, spitze: Vector3, vor: Vector3, dt: float) -> void:
	var art := _mittel(d)
	var t := behaelter_bei(spitze, 0.45)
	if t and s: # Tank fuellen
		_in_tank(d, t, dt)
		return
	_saugt = "spritz"
	var voll := _vorrat(d, art)
	if voll <= 0.0:
		_melden("Kein %s mehr. H wechselt" % ("Treibstoff" if art == "sprit" else "Wasser") if s else "Die Saugdüse ist leer")
		return
	if _tick % 3:
		return
	var m := minf(voll, (SPRITZ_MENGE if s == null else SPRITZ_MENGE * 1.6) * 3.0 * dt)
	var tempo := SPRITZ_TEMPO if s == null else SPRITZ_TEMPO * 1.35
	var v := d.linear_velocity + vor * tempo + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (0.5 if s == null else 1.1)
	Schlauchpumpe.freisetzen(level, art, spitze + vor * 0.12, v, m, s.trueb if s else float(d.get_meta("trueb", 0.0)))
	_buchen(d, art, -m)
	if is_instance_valid(level.player) and (level.player.held == d or hand == d):
		level.player._impulse(-vor * tempo * m)


func _wasser_vor(w: Wasser, spitze: Vector3, vor: Vector3) -> bool:
	for q in w.p:
		var r := q - spitze
		if r.length() < SOG_WEIT and Wasser.im_kegel(r, vor):
			return true
	return false


# --- Rohre -------------------------------------------------------------------

## Mitten der verbundenen Sichtrohre ab start, leer: keins an der Spitze
func _rohrkette(start: Vector3) -> Array:
	var rohre: Array[Loot] = []
	for l: Loot in Loot.all:
		if l.id.begins_with("ut_sichtrohr") and not l.piece and l.share > 0.98 and l.is_inside_tree():
			rohre.push_back(l)
	if rohre.is_empty():
		return []
	var lang := func(l: Loot) -> float: return l.mesh_i.mesh.get_aabb().get_longest_axis_size()
	var a: Loot = null
	var bd := INF
	for r in rohre:
		var d: float = r.global_position.distance_to(start) - lang.call(r) * 0.5
		if d < 0.35 and d < bd:
			bd = d
			a = r
	if a == null:
		return []
	var vorg := {a: null}
	var ordnung: Array[Loot] = [a]
	var i := 0
	while i < ordnung.size():
		var r := ordnung[i]
		i += 1
		for s in rohre:
			if not vorg.has(s) and r.global_position.distance_to(s.global_position) < (lang.call(r) + lang.call(s)) * 0.5 + 0.3:
				vorg[s] = r
				ordnung.push_back(s)
	var weg: Array = []
	var c: Loot = ordnung[-1]
	while c:
		weg.push_front(c.global_transform * c.mesh_i.mesh.get_aabb().get_center())
		c = vorg[c]
	# Muendungen dazu
	var l0: float = lang.call(a) * 0.5
	var e: Vector3 = (weg[-1] - (weg[-2] if weg.size() > 1 else start) as Vector3).normalized()
	weg.push_front(start)
	weg.push_back(weg[-1] + e * float(lang.call(ordnung[-1])) * 0.55)
	return weg if l0 > 0.0 else []


func _ins_rohr(kette: Array, m: float, trueb: float) -> void:
	if _gaeste.size() and _gaeste[-1].weg < 0.10 and _gaeste[-1].liter < 1.6:
		var g := _gaeste[-1]
		g.trueb = (g.trueb * g.liter + trueb * m) / (g.liter + m)
		g.liter += m
	else:
		_gaeste.push_back({"p": kette[0], "kette": kette, "i": 1, "liter": m, "trueb": trueb, "weg": 0.0})


func _rohre(dt: float) -> void:
	if _gaeste.is_empty():
		if Wasser.da(level):
			Wasser.bei(level).gaeste = PackedVector4Array()
		return
	var zeig := PackedVector4Array()
	for k in range(_gaeste.size() - 1, -1, -1):
		var g := _gaeste[k]
		var weg := ROHR_TEMPO * dt
		g.weg += weg
		while weg > 0.0 and int(g.i) < (g.kette as Array).size():
			var ziel: Vector3 = g.kette[g.i]
			var d := (g.p as Vector3).distance_to(ziel)
			if d > weg:
				g.p = (g.p as Vector3).move_toward(ziel, weg)
				break
			g.p = ziel
			weg -= d
			g.i += 1
		if int(g.i) >= (g.kette as Array).size():
			var t := behaelter_bei(g.p, 0.8)
			var rest: float = g.liter
			if t:
				var m := minf(rest, float(t.art.liter) - t.liter)
				if m > 0.0:
					pegel(t, t.liter + m, g.trueb)
					rest -= m
			if rest > 0.001:
				var hin: Vector3 = (g.kette[-1] - g.kette[-2] as Vector3).normalized()
				Wasser.bei(level).dazu(g.p + hin * 0.1, hin * ROHR_TEMPO, rest, g.trueb)
			_gaeste.remove_at(k)
			continue
		zeig.push_back(Vector4(g.p.x, g.p.y, g.p.z, g.liter))
	Wasser.bei(level).gaeste = zeig


func im_rohr() -> float:
	var s := 0.0
	for g in _gaeste:
		s += g.liter
	return s


## Undichte Wasserleitungen: echtes Wasser statt reiner Funken
func _leitungslecks(dt: float) -> void:
	if level.netz == null:
		return
	for s: Netz.Strang in level.netz.lecks:
		if s.medium != "wasser" or not is_instance_valid(level.netz.lecks[s]):
			continue
		var k: Node3D = level.netz.lecks[s]
		var hin := k.global_basis.y.normalized()
		Wasser.bei(level).dazu(k.global_position + hin * 0.18, hin * 1.8 + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5, LECK_LITER * dt)


## Offenes Becken faengt Wasser, das hineintreibt
func _auffangen(w: Wasser) -> void:
	for t: Tank in tanks.values():
		if not t.art.has("offen") or not is_instance_valid(t.l):
			continue
		var inv := t.l.global_transform.affine_inverse()
		var b: AABB = t.art.hohl
		b.size.y += 0.06
		for i in range(w.p.size() - 1, -1, -1):
			var m := float(t.art.liter) - t.liter
			if m < 0.01:
				break
			if b.has_point(inv * w.p[i]):
				m = minf(m, w.l[i])
				pegel(t, t.liter + m, w.trueb[i])
				if m >= w.l[i] - 0.001:
					w.weg(i)
				else:
					w.l[i] -= m


# --- Wirkungen ---------------------------------------------------------------

func _loeschen() -> void:
	var w := Wasser.bei(level)
	_auffangen(w)
	if w.p.is_empty():
		return
	if Feuer._da.has(level.get_instance_id()):
		var f := Feuer.bei(level)
		for t: Feuer.Tropfen in f.tropfen:
			if not t.brennt:
				continue
			var weit := t.hitze() * 0.8
			for i in w.p.size():
				var q := w.p[i]
				if w.v[i].length_squared() > 4.0: # schnelles Wasser: ganzer Weg seit der letzten Pruefung
					q = Geometry3D.get_closest_point_to_segment(t.p, q, q - w.v[i] * 0.10)
				var reicht := weit * 1.5 + 0.08 if _saugt == "spritz" else weit # Strahl reisst Gischt mit
				if q.distance_squared_to(t.p) < reicht * reicht:
					for x: Feuer.Tropfen in f.tropfen: # Spritzer ringsum: alles aus und eine Weile zu nass
						if x.i >= 0 and x.p.distance_to(t.p) < 0.42:
							x.nass = x.alt + 6.0
							if x.brennt:
								x.brennt = false
								x.luft = 0.0
					f.stats["geloescht"] = int(f.stats.get("geloescht", 0)) + 1
					Fx.dust(t.p, Vector3.UP)
					_melden("Das Wasser löscht die Flamme")
					break
	if level.netz:
		for s: Netz.Strang in level.netz.lecks:
			var k := level.netz.lecks[s] as Leck
			if not is_instance_valid(k) or not k.brennt:
				continue
			var nass := 0.0
			var at := k.global_position + k.global_basis.y.normalized() * 0.35
			for i in w.p.size():
				if w.p[i].distance_squared_to(at) < 0.36:
					nass += w.l[i]
			if nass > 1.0:
				k.loeschen()
				Fx.dust(at, Vector3.UP)
				_melden("Stichflamme gelöscht")


## Offene Enden der Stromleitungen: [{strang, seite, anschluss, p, an}]
func _enden_suchen() -> void:
	_enden.clear()
	var netz := level.netz
	if netz == null or not netz.bereit:
		return
	var nass: Dictionary = netz.nass.get("strom", {})
	for s: Netz.Strang in netz.straenge:
		if s.medium != "strom" or s.bruch.is_empty() or s.wege.is_empty():
			continue
		var a: Vector3 = s.wege[s.bruch.min()][0]
		var b: Vector3 = s.wege[s.bruch.max()][1]
		_enden.push_back({"s": s, "seite": 0, "an": s.a, "p": _kabelende(a, b), "griff": _griff, "live": nass.has(s.a)})
		_enden.push_back({"s": s, "seite": 1, "an": s.b, "p": _kabelende(b, a), "griff": _griff, "live": nass.has(s.b)})


## Loses, ausgefranstes Kabelende an dieser Bruchstelle, sonst die Bruchstelle selbst.
## Zugehoerig: das Ende, dessen Kabel naeher an dieser Seite befestigt ist
func _kabelende(hier: Vector3, drueben: Vector3) -> Vector3:
	var best := hier
	var bd := INF
	_griff = []
	for c: Cable in Cable.all:
		if c.pts.size() < 2 or c.has_meta("schlauch") or c.fray_a < 0.5 and c.fray_b < 0.5:
			continue
		for e in 2:
			if (c.fray_a if e == 0 else c.fray_b) < 0.5:
				continue
			var lose := c.pts[0] if e == 0 else c.pts[-1]
			var fest := c.pts[-1] if e == 0 else c.pts[0]
			var d := minf(lose.distance_to(hier), lose.distance_to(drueben))
			if d > 2.2 or fest.distance_to(hier) > fest.distance_to(drueben) + 0.05:
				continue
			if d < bd:
				bd = d
				best = lose
				_griff = [c, e]
	return best


## Oberflaechenspannung: zwei Enden im selben Stueck zueinander, bis ZUG_NAH
func _enden_ziehen(a: Dictionary, b: Dictionary) -> void:
	var d := (b.p as Vector3) - (a.p as Vector3)
	if d.length() < ZUG_NAH:
		return
	for q: Array in [[a.griff, 1.0], [b.griff, -1.0]]:
		if q[0].is_empty() or not is_instance_valid(q[0][0]):
			continue
		var c: Cable = q[0][0]
		var i: int = 0 if q[0][1] == 0 else c.pts.size() - 1
		if c.pinned[i] == 1:
			continue
		c.prev[i] = c.pts[i] - d.normalized() * float(q[1]) * ZUG_TEMPO / Engine.physics_ticks_per_second
		c.calm = 0.0


func _stueck_bei(w: Wasser, at: Vector3, weit := 0.10) -> int:
	var best := -1
	var bd := INF
	for i in w.p.size():
		var d := w.p[i].distance_to(at) - Wasser.abstand(w.l[i]) * 0.6
		if d < weit and d < bd:
			bd = d
			best = w.haufen[i]
	return best


func _strom(dt: float) -> void:
	var w := Wasser.bei(level)
	var netz := level.netz
	_live.clear()
	for g: Netz.Geraet in _kurz.keys():
		_kurz[g] -= dt
		if _kurz[g] <= 0.0:
			_kurz.erase(g)
			if g.sperre == "Kurzschluss":
				g.sperre = ""
			netz.rechnen()
	if netz == null or w.p.is_empty() and _bruecken.is_empty():
		return
	_enden_suchen()
	w.halter.clear()
	for e in _enden:
		w.halter.push_back(e.p)
	var je := {} # Stueck -> Enden
	for e in _enden:
		var k := _stueck_bei(w, e.p) if w.p.size() else -1
		if k < 0:
			continue
		if not je.has(k):
			je[k] = []
		je[k].push_back(e)
		if e.live:
			_live[k] = e.p
	# leitende Bruecken: alle Enden im selben Stueck
	var soll := {}
	for k: int in je:
		var l: Array = je[k]
		for i in range(1, l.size()):
			if l[0].an != l[i].an:
				soll["%s|%s" % [l[0].an, l[i].an]] = [l[0].an, l[i].an]
			if l[0].s == l[i].s:
				_enden_ziehen(l[0], l[i])
	var anders := false
	for key: String in _bruecken.keys():
		if not soll.has(key):
			for s: Netz.Strang in _bruecken[key]:
				netz.straenge.erase(s)
			_bruecken.erase(key)
			anders = true
	for key: String in soll:
		if not _bruecken.has(key):
			_bruecken[key] = [netz.strang("strom", soll[key][0], soll[key][1], 0.02)]
			for s: Netz.Strang in netz.straenge.duplicate(): # Kabelbaum: Signal laeuft mit
				if s.medium == "daten" and s.bruch.size() and s.a in soll[key] and s.b in soll[key]:
					_bruecken[key].push_back(netz.strang("daten", s.a, s.b, 0.02))
			anders = true
			_melden("Das Wasser leitet: Strom fließt über die Lücke")
	if anders:
		netz.rechnen()
	w.bild.call("strom", 1.0 if _live.size() else 0.0)
	if _live.is_empty():
		return
	for k: int in _live:
		if randf() < 0.25:
			Fx.sparks(_live[k], Vector3.UP)
	if _tick % 30 == 4:
		_kurzschluss(w)


## Wasser unter Spannung an einem laufenden Geraet: kurzer Ausfall
func _kurzschluss(w: Wasser) -> void:
	for g: Netz.Geraet in level.netz.geraete.values():
		if not g.laeuft or not g.koerper or g.sperre != "" or not g.braucht.has("strom") or not is_instance_valid(g.node):
			continue
		var mi: MeshInstance3D = null
		for c in g.node.get_children():
			if c is MeshInstance3D:
				mi = c
		if mi == null or mi.mesh == null:
			continue
		var b := (mi.global_transform * mi.mesh.get_aabb()).grow(0.05)
		for i in w.p.size():
			if w.haufen[i] in _live and b.has_point(w.p[i]):
				g.sperre = "Kurzschluss"
				_kurz[g] = 6.0
				Fx.sparks(w.p[i], Vector3.UP)
				_melden("Kurzschluss: %s" % g.titel)
				level.netz.rechnen()
				break


func _figur() -> void:
	if _live.is_empty() or _schlag > 0.0:
		return
	var w := Wasser.bei(level)
	var k := w.an_figur()
	if k < 0 or not _live.has(k):
		return
	_schlag = 1.4
	var f := level.player
	f.tension = minf(f.tension, 0.2)
	f.stun = maxf(f.stun, 0.4)
	var hin: Vector3 = f.chest.global_position - (w.stuecke[k].mitte as Vector3 if k < w.stuecke.size() else f.chest.global_position + Vector3.DOWN)
	f._impulse(hin.normalized() * 45.0)
	Fx.sparks(f.chest.global_position, Vector3.UP)
	_melden("Stromschlag! Das Wasser steht unter Spannung", 1.0)


## Verschmutzung durch Erde und Treibstoff, verteilt sich im Stueck
func _schmutz() -> void:
	var w := Wasser.bei(level)
	if w.p.is_empty():
		return
	var quellen: Array = []
	for l: Loot in Loot.all:
		if l.id.begins_with("ut_erd"):
			quellen.push_back([l.global_position, l.size * 0.6 + 0.08])
	if Feuer._da.has(level.get_instance_id()):
		for t: Feuer.Tropfen in Feuer.bei(level).tropfen:
			if t.i >= 0 and t.i % 3 == 0:
				quellen.push_back([t.p, t.r + 0.1])
	for q: Array in quellen:
		for i in w.p.size():
			if w.p[i].distance_to(q[0]) < q[1]:
				w.trueb[i] = minf(1.0, w.trueb[i] + 0.5)
	var sum := PackedFloat32Array()
	sum.resize(w.stuecke.size())
	var ges := 0.0
	var je := 0.0
	for i in w.p.size():
		je += w.l[i]
		ges += w.trueb[i] * w.l[i]
		if w.haufen[i] >= 0 and w.haufen[i] < sum.size():
			sum[w.haufen[i]] += w.trueb[i] * w.l[i]
	if ges > 0.0:
		for i in w.p.size():
			var k := w.haufen[i]
			if k >= 0 and k < sum.size():
				w.trueb[i] = lerpf(w.trueb[i], sum[k] / float(w.stuecke[k].liter), 0.4)
	w.bild.call("truebung", ges / maxf(je, 0.01))


# --- Kaelte ------------------------------------------------------------------

func _kaelte(dt: float) -> void:
	var w := Wasser.bei(level)
	if w.p.is_empty() or level.sight == null:
		return
	var fertig := {}
	for k in w.stuecke.size():
		var s := w.stuecke[k]
		s["aussen"] = level.sight.room_at(s.mitte, 0.45) == ""
		if s.aussen:
			fertig[k] = 0.0
	if fertig.is_empty():
		for i in w.frost.size():
			w.frost[i] = maxf(0.0, w.frost[i] - dt / 6.0)
		return
	for i in w.p.size():
		var k := w.haufen[i]
		if fertig.has(k):
			w.frost[i] = minf(1.0, w.frost[i] + dt / FROST_ZEIT * (0.8 + 0.4 * randf()))
			fertig[k] += w.frost[i] / float(w.stuecke[k].n)
		else:
			w.frost[i] = maxf(0.0, w.frost[i] - dt / 6.0)
	w.wecken()
	for k: int in fertig:
		if fertig[k] > 0.97:
			_erstarren(w, k)
			return # Nummern gelten danach nicht mehr


## Durchgefrorenes Stueck wird ein fester Brocken, die Teilchen sind wieder frei
func _erstarren(w: Wasser, k: int) -> void:
	var liter := 0.0
	var ort := Vector3.ZERO
	var tempo := Vector3.ZERO
	var trueb := 0.0
	for i in range(w.p.size() - 1, -1, -1):
		if w.haufen[i] != k:
			continue
		liter += w.l[i]
		ort += w.p[i] * w.l[i]
		tempo += w.v[i] * w.l[i]
		trueb += w.trueb[i] * w.l[i]
	if liter <= 0.0:
		return
	for i in range(w.p.size() - 1, -1, -1):
		if w.haufen[i] == k:
			w.weg(i)
	brocken(ort / liter, tempo / liter, liter, trueb / liter)


const EIS_LITER := 33.0             ## Volumen des Modells ab_erz_eis bei Groesse 1


func brocken(at: Vector3, tempo: Vector3, liter: float, trueb: float) -> Loot:
	var g := pow(liter / EIS_LITER, 1.0 / 3.0)
	var l := Loot.make("ab_erz_eis", "Eis, %s l" % str(snappedf(liter, 0.1)), liter, maxi(1, int(liter * lerpf(WASSER_CR, DRECK_CR, trueb))), "Gefrorenes Wasser. Taut in warmen Räumen.")
	for f in Loot.shapes_of("ab_erz_eis"):
		if f is ConvexPolygonShape3D:
			var h := ConvexPolygonShape3D.new()
			h.points = Transform3D(Basis.from_scale(Vector3.ONE * g), Vector3.ZERO) * (f as ConvexPolygonShape3D).points
			l.forms.push_back(h)
	l.position = at
	l.linear_velocity = tempo
	l.set_meta("eis_liter", liter)
	l.set_meta("trueb", trueb)
	level.add_child(l)
	l.mesh_i.scale = Vector3.ONE * g
	l.size *= g
	l.mass = maxf(liter, 0.25)
	_eis[l] = 0.0
	return l


func _tauen(dt: float) -> void:
	for l: Variant in _eis.keys():
		if not is_instance_valid(l) or (l as Loot).is_queued_for_deletion() or (l as Loot).share < 0.98:
			_eis.erase(l)
			continue
		if level.sight == null or level.sight.room_at(l.global_position) == "":
			continue
		_eis[l] += dt
		if _eis[l] < TAUEN or level.player and level.player.held == l:
			continue
		var liter := float(l.get_meta("eis_liter"))
		var n := clampi(ceili(liter / Wasser.KORN), 1, 60)
		var r := pow(liter * 0.001 * 0.24, 1.0 / 3.0)
		var orte := PackedVector3Array()
		while orte.size() < n:
			var q := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 2.0
			if q.length() < 1.0:
				orte.push_back(l.global_position + q * r)
		var tempo: Vector3 = l.linear_velocity
		Wasser.bei(level).schwall(orte, liter, func(_q: Vector3) -> Vector3: return tempo, float(l.get_meta("trueb", 0.0)))
		_eis.erase(l)
		l.queue_free()


## Gesamtmenge an diesem Ort, fuer Proben
func bilanz() -> Dictionary:
	var b := {"frei": Wasser.bei(level).menge() if Wasser.da(level) else 0.0, "tanks": 0.0, "rohr": im_rohr(), "duese": 0.0, "eis": 0.0}
	for t: Tank in tanks.values():
		b.tanks += t.liter
	for l: Loot in Loot.all:
		if l.id == DUESE:
			b.duese += _vorrat(l, "wasser")
		if l.has_meta("eis_liter"):
			b.eis += float(l.get_meta("eis_liter"))
	return b

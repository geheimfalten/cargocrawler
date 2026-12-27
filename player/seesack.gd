class_name Seesack
extends Node3D
## Ein Seesack, lose ueber die Schulter geworfen. Der Koerper ist ein echtes Fundstueck (Loot), dieser Knoten haengt daran,
## haelt ihn am Gurt und zeichnet ihn. Bedienung, Speichern und Verkauf stehen in seesaecke.gd.
## - Der Gurt hat Spiel: Darin zieht nur eine schwache Feder zur Seite des Koerpers, erst am Ende strafft er sich.
## - Diese Feder wird mit dem Gewicht nicht staerker. Ein leerer Sack folgt sofort, ein voller haengt tiefer, schleppt nach und
##   schwingt weiter, wenn die Figur schon steht. Die Gegenkraft bekommt sie zu spueren, einseitig zieht sie sie schief.
## - In der Enge rutscht er hinter die Figur und wird nachgezogen.

const LEER := 0.8                 ## kg
const FELDER := 12
const LANG := 0.8                 ## m: laengere Teile passen nicht hinein
const SPIEL := 0.14               ## m: so weit darf er vom Platz weg, bevor der Gurt strafft
const Netze := preload("res://models/seesack.gd")
const Pendel := preload("res://player/tragesack.gd").Pendel
const GLIEDER := 22

var l: Loot
var p: Player
var view: PlayerView
var form := ""
var seite := 0.0                  ## -1 links, 1 rechts, 0: nicht umgeworfen
var inhalt: Array[Loot] = []
var fuelle := 0.0
var g := 1.0                      ## Groesse passend zur Figur
var haengt := 0.0                 ## s, die der Gurt schon ueberdehnt ist
var _sack: MeshInstance3D
var _hals: MeshInstance3D
var _gurt: MultiMeshInstance3D
var _stoff: Material
var _kapsel: CapsuleShape3D
var _pendel := Pendel.new()
var _schlaufe := Pendel.new()
var _dick := 0.0
var _dick_v := 0.0
var _brust := Vector3.ONE * 0.2    ## halbe Breite, nach oben, nach unten
var _brust_netz: Mesh
var _um := 0.0                    ## 0 lose .. 1 umgeworfen, blendet den Gurt ueber
static var _netz := {}


static func neu(form_: String, player: Player, v: PlayerView) -> Seesack:
	var s := Seesack.new()
	s.form = form_
	s.p = player
	s.view = v
	s.l = Loot.make("h_seesack_" + form_, {"segeltuch": "Seesack", "bergung": "Bergesack", "flicken": "Flickensack"}[form_], LEER, 0, "N: umwerfen")
	s.l.set_meta("sold", true) # weder Netz noch Korb kaufen ihn, nur seinen Inhalt
	s.l.add_child(s)
	return s


static func netz(id: String) -> Mesh:
	if not _netz.has(id):
		_netz[id] = load("res://assets/meshes/%s.res" % id)
	return _netz[id]


func _ready() -> void:
	top_level = true
	process_priority = 1
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_stoff = Look.variant(1.0)
	_sack = _mi(null)
	_hals = _mi(netz("seesack_%s_hals" % form))
	_gurt = MultiMeshInstance3D.new()
	_gurt.multimesh = MultiMesh.new()
	_gurt.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_gurt.multimesh.mesh = netz("seesack_%s_gurt" % form)
	_gurt.multimesh.instance_count = GLIEDER
	_gurt.material_override = _stoff
	add_child(_gurt)
	_pendel.lang = 0.06
	_pendel.k = 60.0
	_pendel.c = 3.5
	_schlaufe.lang = 0.13
	_schlaufe.ruhe = Vector3.BACK
	_schlaufe.k = 14.0
	_schlaufe.c = 1.4
	wiegen()


func _mi(m: Mesh) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = _stoff
	add_child(i)
	return i


# --- Inhalt und Gewicht ----------------------------------------------------------------------------------

func wiegen() -> void:
	var kg := LEER
	for x in inhalt:
		kg += x.kg
	l.kg = kg
	l.mass = kg


## Gewicht gegen das der Figur
func last() -> float:
	return l.mass / p.bau.kg


func beule(kg: float) -> void:
	_dick_v += clampf(0.8 + kg * 0.3, 0.8, 4.0)


# --- Tragen ----------------------------------------------------------------------------------------------

func umwerfen(s: float) -> void:
	seite = s
	haengt = 0.0
	Loot.all.erase(l)
	l.mesh_i.material_overlay = null
	l.collision_layer = 0
	l.collision_mask = Player.LAYER_WORLD
	l.add_collision_exception_with(p.chest)
	l.add_collision_exception_with(p.pelvis)
	if _kapsel == null:
		_kapsel = CapsuleShape3D.new()
	_groesse()
	for c in l._cs:
		c.disabled = true
	var c := CollisionShape3D.new()
	c.name = "Umgeworfen"
	c.shape = _kapsel
	l.add_child(c)
	l.sleeping = false


func ablegen() -> void:
	seite = 0.0
	var c := l.get_node_or_null("Umgeworfen")
	if c:
		l.remove_child(c)
		c.queue_free()
	for q in l._cs:
		q.disabled = false
	l.collision_layer = Player.LAYER_ITEM
	l.collision_mask = Player.LAYER_WORLD | Player.LAYER_ITEM | Player.LAYER_PLAYER
	if not Loot.all.has(l):
		Loot.all.push_back(l)
	var b := l
	var q := p
	get_tree().create_timer(0.6).timeout.connect(func() -> void:
		if is_instance_valid(b) and is_instance_valid(q) and q.held != b and b.collision_layer != 0:
			b.remove_collision_exception_with(q.chest)
			b.remove_collision_exception_with(q.pelvis))


func _groesse() -> void:
	g = clampf(p.bau.gross, 0.6, 1.0)
	if _kapsel:
		_kapsel.radius = Netze.R * g * 0.72
		_kapsel.height = Netze.L * g * 0.92


## Platz an der Seite. Je schwerer, desto tiefer und weiter hinten. In der Enge hinter dem Becken.
func platz() -> Transform3D:
	var b := p.bau
	var tief := clampf(last() * 1.8, 0.0, 1.0)
	var ort := Vector3(seite * (b.brust.x * 1.1 + Netze.R * g * lerpf(0.55, 1.12, fuelle)), (0.07 - 0.2 * tief) * g, b.brust.y * 0.3 + (0.05 + 0.1 * tief) * g)
	var hoch := Vector3(-seite * 0.35, 0.3 - 0.45 * tief, -1.0)
	var eng := smoothstep(0.12, 0.45, p.narrow)
	ort = ort.lerp(Vector3(0, 0, b.abstand + b.becken.y * 0.4 + Netze.L * g * 0.55), eng)
	hoch = hoch.lerp(Vector3(0, 0, -1), eng).normalized()
	var x := Vector3.UP.cross(hoch).normalized()
	var c := p.chest.global_transform
	return Transform3D(c.basis.orthonormalized() * Basis(x, hoch, x.cross(hoch)), c * ort)


## Ein Tick am Gurt. false: Er haengt fest und ist von der Schulter gerutscht.
func tragen(dt: float) -> bool:
	_groesse()
	var ziel := platz()
	var err := ziel.origin - l.global_position
	if err.length() > 3.0: # versetzt
		l.global_transform = ziel
		l.linear_velocity = p._vel_at(p.chest, ziel.origin)
		l.reset_physics_interpolation()
		return true
	var m := l.mass
	var vr := p._vel_at(p.chest, ziel.origin) - l.linear_velocity
	# Im Spiel des Gurts: schwache Feder, fuer schwere Saecke dieselbe wie fuer leichte
	var f := (err * 46.0 + vr * 7.0) * minf(m, 3.0)
	var spiel := (SPIEL + 0.12 * clampf(last() * 1.8, 0.0, 1.0)) * g
	var weit := err.length()
	if weit > spiel: # gestrafft
		var n := err / weit
		f += n * maxf(0.0, (weit - spiel) * 190.0 + vr.dot(n) * 17.0) * m
	f = f.limit_length(900.0)
	l.apply_central_force(f)
	p._push_all(-f / p.bau.kg)
	p.chest.apply_torque((ziel.origin - p.chest.global_position).cross(-f).limit_length(40.0 * p.bau.traegheit) * 0.3)
	# Ausrichten: ein voller Sack dreht sich langsam nach
	var q := (ziel.basis * l.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	var achse := Vector3(q.x, q.y, q.z)
	var w := achse.normalized() * 2.0 * acos(clampf(q.w, -1.0, 1.0)) if achse.length() > 0.0001 else Vector3.ZERO
	var soll := p.chest.angular_velocity + (w * 7.0).limit_length(9.0)
	l.angular_velocity = l.angular_velocity.lerp(soll, 1.0 - exp(-dt * 16.0 / (1.0 + 6.0 * last())))
	haengt = haengt + dt if weit > spiel + 0.45 * g else 0.0
	return haengt < 0.6


# --- Bild ------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not is_instance_valid(l) or not is_instance_valid(p) or l.mesh_i == null:
		return
	var heil := l.share > 0.95 and not l.piece
	l.mesh_i.visible = not heil
	visible = heil and l.is_visible_in_tree()
	if not visible:
		return
	dt = minf(dt, 0.05)
	if seite == 0.0:
		_groesse()
	var x := l.get_global_transform_interpolated().orthonormalized()
	# Fuelle federt nach, wenn etwas hineinfaellt
	_dick_v += ((fuelle - _dick) * 150.0 - _dick_v * 13.0) * dt
	_dick += _dick_v * dt
	var stufe := clampi(roundi(_dick * (Netze.STUFEN - 1)), 0, Netze.STUFEN - 1)
	_sack.mesh = netz("seesack_%s_%d" % [form, stufe])
	var rest := _dick - float(stufe) / (Netze.STUFEN - 1)
	var atmen := 1.0 + clampf(rest, -0.3, 0.3) * 0.4
	_sack.global_transform = x * Transform3D(Basis.from_scale(Vector3(g * (2.0 - atmen) if stufe < 2 else g * atmen, g, g * atmen)))
	# Der Hals kippt und schleppt nach
	var hals_an := Vector3(0, Netze.L * 0.5 * g * lerpf(0.93, 1.0, float(stufe) / (Netze.STUFEN - 1)) - 0.012 * g, 0)
	var feld := Forces.accel_at(x.origin)
	_pendel.an = hals_an
	_pendel.ruhe = Vector3(0, 1, 0.25 * (1.0 - fuelle)).normalized()
	_schlaufe.an = Vector3(0, 0, Netze.R * g)
	for i in 2:
		_pendel.schritt(x, feld, dt * 0.5)
		_schlaufe.schritt(x, feld, dt * 0.5)
	var hoch := _pendel.richtung()
	var quer := hoch.cross(x.basis.z)
	quer = quer.normalized() if quer.length() > 0.1 else x.basis.x
	_hals.global_transform = Transform3D(Basis(quer, hoch, quer.cross(hoch)) * Basis.from_scale(Vector3.ONE * g), x * hals_an)
	_um = move_toward(_um, absf(seite), dt * 5.0)
	_gurt_legen(x)
	var m: Material = view.skin if seite != 0.0 and view and view.skin else _stoff
	for q: GeometryInstance3D in [_sack, _hals, _gurt]:
		q.material_override = m
		q.material_overlay = l.mesh_i.material_overlay


## Der Gurt: umgeworfen laeuft er vom Boden ueber den Ruecken, die andere Schulter und den Bauch zum Hals, sonst haengt er durch.
func _gurt_legen(x: Transform3D) -> void:
	var r := (Netze.R * lerpf(0.55, 1.0, clampf(_dick, 0.0, 1.0)) + 0.014) * g
	var unten := x * Vector3(0, -0.37 * Netze.L * g, r)
	var oben := x * Vector3(0, 0.36 * Netze.L * g, r * 0.75)
	var pts := PackedVector3Array()
	if seite != 0.0:
		var c := p.chest.get_global_transform_interpolated().orthonormalized()
		if _brust_netz != view._m.chest.mesh: # so dick ist die gezeichnete Brust, nicht der Koerper der Physik
			_brust_netz = view._m.chest.mesh
			var kasten := PackedFloat32Array([0.0, 0.0, 0.0])
			for q in _brust_netz.get_faces():
				if absf(q.z) < p.bau.brust.y * 0.3:
					kasten[0] = maxf(kasten[0], absf(q.x))
					if absf(q.x) < p.bau.brust.x * 0.35:
						kasten[1] = maxf(kasten[1], minf(q.y, p.bau.brust.x * 1.35))
						kasten[2] = minf(kasten[2], q.y)
			_brust = Vector3(kasten[0], kasten[1], -kasten[2]) + Vector3.ONE * 0.012
		var s := seite
		var z := -p.bau.brust.y * 0.3
		pts.push_back(oben)
		for q: Vector3 in [Vector3(s * 0.78, 0.76, 0.2), Vector3(0.0, 1.05, -0.1), Vector3(-s * 0.8, 0.78, 0.0), Vector3(-s * 1.05, 0.0, 0.3), Vector3(-s * 0.78, -0.8, 0.6), Vector3(0.0, -1.05, 0.8), Vector3(s * 0.78, -0.8, 1.0)]:
			pts.push_back(c * Vector3(q.x * _brust.x, q.y * (_brust.y if q.y > 0.0 else _brust.z), z + q.z * p.bau.brust.y * 0.35))
		pts.push_back(unten)
	else:
		var mitte := _schlaufe.pos if _schlaufe.pos != Vector3.INF else x.origin
		pts = PackedVector3Array([oben, oben.lerp(mitte, 0.6) + x.basis.y * 0.02, mitte, unten.lerp(mitte, 0.6) - x.basis.y * 0.02, unten])
	var lang := 0.0
	var weich := MeshKit.smooth_points(pts, 6)
	for i in weich.size() - 1:
		lang += weich[i].distance_to(weich[i + 1])
	var achse := p.chest.get_global_transform_interpolated().origin if seite != 0.0 else x.origin
	var i := 0
	var bis := 0.0
	var alt := weich[0]
	for k in GLIEDER: # gleich lange Glieder
		var soll := lang * (k + 1) / GLIEDER
		while i < weich.size() - 2 and bis + weich[i].distance_to(weich[i + 1]) < soll:
			bis += weich[i].distance_to(weich[i + 1])
			i += 1
		var stueck := weich[i].distance_to(weich[i + 1])
		var neu_ := weich[i].lerp(weich[i + 1], clampf((soll - bis) / maxf(stueck, 0.0001), 0.0, 1.0))
		var d := neu_ - alt
		if d.length() < 0.0005:
			d = x.basis.y * 0.0005
		var zz := d.normalized()
		var y := (alt + neu_) * 0.5 - achse
		y = y - zz * y.dot(zz)
		y = y.normalized() if y.length() > 0.001 else x.basis.x
		_gurt.multimesh.set_instance_transform(k, Transform3D(Basis(y.cross(zz) * g, y * g, zz * d.length() * 1.12), (alt + neu_) * 0.5))
		alt = neu_
	_gurt.global_transform = Transform3D.IDENTITY
	_gurt.custom_aabb = AABB(x.origin - Vector3.ONE * 1.5, Vector3.ONE * 3.0)

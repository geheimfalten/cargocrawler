extends SceneTree
## Misst, wie oft sich der sichtbare Marder selbst durchdringt oder in die Wand taucht. Ohne Fenster:
##   godot --headless --fixed-fps 60 --path . -s tools/knotenmass.gd -- SZENE [ohnegefuehl]
## Szenen: landen schraeg drehen boden schacht kisten tragen wenden. Glieder zaehlen als Kapseln aus den gezeichneten Teilen.
const R := [[0.052, 0.04], [0.052, 0.04], [0.066, 0.045], [0.066, 0.045]]
var p: Player
var v: PlayerView
var t := 0.0
var sc := ""
var lim := 6.0
var n := 0
var knoten := 0      ## Bilder mit Ueberschneidung Glied gegen Glied ueber 1 cm
var rumpf := 0       ## Glied gegen Rumpf ueber 2 cm
var tief := 0.0
var summe := 0.0
var nase := 0.0
var nase_n := 0
var spruenge := 0
var ell: Array = [null, null, null, null]
var waende: Array = []
var kiste: RigidBody3D
var paare := {}


func wall(c: Vector3, s: Vector3) -> void:
	var b := StaticBody3D.new()
	var sh := CollisionShape3D.new()
	sh.shape = BoxShape3D.new()
	sh.shape.size = s
	b.add_child(sh)
	b.position = c
	root.add_child(b)
	waende.push_back(AABB(c - s * 0.5, s))


func tube(z0: float, z1: float, w: float) -> void:
	var l := absf(z1 - z0)
	var z := (z0 + z1) * 0.5
	for s: float in [-1.0, 1.0]:
		wall(Vector3(s * (w * 0.5 + 0.1), 0, z), Vector3(0.2, w + 0.4, l))
		wall(Vector3(0, s * (w * 0.5 + 0.1), z), Vector3(w + 0.4, 0.2, l))


func crate(at: Vector3, m: float, s: float) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.mass = m
	b.gravity_scale = 0
	b.collision_layer = 2
	b.collision_mask = 7
	b.position = at
	var sh := CollisionShape3D.new()
	sh.shape = BoxShape3D.new()
	sh.shape.size = Vector3.ONE * s
	b.add_child(sh)
	root.add_child(b)
	return b


func _initialize() -> void:
	sc = OS.get_cmdline_user_args()[0]
	p = Player.new()
	v = PlayerView.new()
	v.p = p
	match sc:
		"landen", "schraeg", "wenden": wall(Vector3(0, 0, -9), Vector3(40, 40, 0.4))
		"boden", "drehen": wall(Vector3(0, -0.75, 0), Vector3(80, 0.2, 80))
		"schacht":
			tube(3, -12, 1.2)
			wall(Vector3(0, 0, -13.3), Vector3(1.6, 1.6, 0.2))
			wall(Vector3(0, -0.7, -12.6), Vector3(1.6, 0.2, 1.4))
			for x: float in [-0.7, 0.7]:
				wall(Vector3(x, 3, -12.6), Vector3(0.2, 7.4, 1.4))
			wall(Vector3(0, 4.2, -13.3), Vector3(1.6, 7.0, 0.2))
			wall(Vector3(0, 3.7, -11.9), Vector3(1.6, 6.0, 0.2))
		"kisten":
			tube(3, -40, 2.4)
			for k in 7:
				crate(Vector3(sin(k * 2.3) * 0.35, cos(k * 1.7) * 0.35, -4 - k * 3.2), 3.0 + k, 0.45)
		"tragen":
			tube(3, -40, 2.4)
			kiste = crate(Vector3(0, -0.2, -1.0), 12.0, 0.4)
	var c := Camera3D.new()
	c.position = Vector3(0, 60, 0)
	root.add_child(c)
	c.make_current()
	root.add_child(p)
	root.add_child(v)


func _physics_process(dt: float) -> bool:
	if not p.is_node_ready():
		return false
	t += dt
	p.view = Basis.IDENTITY
	p.move = Vector3.ZERO
	match sc:
		"landen":
			p.move = Vector3(0, 0, -1)
			p.sprint = true
		"schraeg":
			p.view = Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, 0.4) * Basis(Vector3.BACK, 0.9)
			p.move = p.view.inverse() * Vector3(0, 0, -1) if t < 3.5 else Vector3.ZERO
			p.sprint = true
		"wenden": # an der Wand ankommen, abstossen, wieder hin
			var hin := fmod(t, 3.6) < 2.4
			p.view = Basis(Vector3.UP, 0.0 if hin else PI)
			p.move = Vector3(0, 0, -1)
			p.sprint = true
			lim = 9.0
		"boden":
			p.move = Vector3(0, 0, -1)
			p.sprint = t > 3.0
		"drehen":
			p.view = Basis(Vector3.UP, sin(t * 1.3) * 2.2)
			p.move = Vector3(0, 0, -1)
			lim = 9.0
		"schacht":
			lim = 8.0
			p.move = Vector3(0, 0, -1)
			if p.com.z < -12.0 or p.com.y > 0.6:
				p.view = Basis(Vector3.RIGHT, PI * 0.47)
			if p.com.y > 5.5:
				lim = 0.0
		"kisten": p.move = Vector3(0, 0, -1)
		"tragen":
			if absf(t - 0.4) < 0.009:
				p.grab(kiste, 0.4)
			p.move = Vector3(0, 0, -1) if t > 1.0 and t < 4.0 else Vector3.ZERO
	if t > lim:
		_bericht()
		return true
	return false


func _r(k: int, teil: int) -> float:
	if p.bau.marder:
		return R[k][teil]
	return (p.bau.dick_oben if teil == 0 else p.bau.dick_unten)[k / 2] * 0.95


func _tiefe(a0: Vector3, a1: Vector3, ra: float, b0: Vector3, b1: Vector3, rb: float) -> float:
	var q := Geometry3D.get_closest_points_between_segments(a0, a1, b0, b1)
	return ra + rb - q[0].distance_to(q[1])


func _process(dt: float) -> bool:
	if not p.is_node_ready() or t < 0.3:
		return false
	v.look_at_point = p.com + p.view * Vector3(0, 0, -9)
	n += 1
	var sg: Array = []
	for k in 4:
		var s: Array = v._seg[k]
		var a: Vector3 = (s[0] as Node3D).global_position
		var e: Vector3 = (s[1] as Node3D).global_position
		var h: Vector3 = (s[2] as Node3D).global_position
		sg.push_back([a.lerp(e, 0.3), e, h])
		var bx := ((p.chest if k < 2 else p.pelvis) as Node3D).get_global_transform_interpolated().orthonormalized()
		var el := bx.affine_inverse() * e
		if ell[k] != null and (ell[k] as Vector3).distance_to(el) > 0.18:
			spruenge += 1
		ell[k] = el
	var d := 0.0
	for i in 4:
		for j in range(i + 1, 4):
			for a in 2:
				for b in 2:
					var x := _tiefe(sg[i][a], sg[i][a + 1], _r(i, a), sg[j][b], sg[j][b + 1], _r(j, b))
					if x > 0.01:
						paare["%d%d" % [i, j]] = int(paare.get("%d%d" % [i, j], 0)) + 1
					d = maxf(d, x)
	if d > 0.01:
		knoten += 1
	tief = maxf(tief, d)
	summe += maxf(d, 0.0)
	var c := p.chest.get_global_transform_interpolated()
	var h := p.pelvis.get_global_transform_interpolated()
	var r := 0.0
	var q0 := p.bau
	var zb := 0.14 if q0.marder else maxf(0.01, q0.brust.y * 0.5 - q0.brust.x)
	var zp := 0.1 if q0.marder else maxf(0.01, q0.becken.y * 0.5 - q0.becken.x)
	for k in 4:
		for q: Array in [[c * Vector3(0, 0, -zb), c * Vector3(0, 0, zb), 0.145 if q0.marder else q0.brust.x * 0.88], [h * Vector3(0, 0, -zp), h * Vector3(0, 0, zp), 0.125 if q0.marder else q0.becken.x * 0.86]]:
			r = maxf(r, _tiefe(sg[k][1], sg[k][2], _r(k, 1), q[0], q[1], q[2]))
	if r > 0.02:
		rumpf += 1
	var tip: Vector3 = (v._m.head as Node3D).global_transform * Vector3(0, -0.012, -0.196 if p.bau.marder else p.bau.kopf - p.bau.schnauze)
	for w: AABB in waende:
		if w.has_point(tip):
			var x := INF
			for a in 3:
				x = minf(x, minf(tip[a] - w.position[a], w.end[a] - tip[a]))
			nase = maxf(nase, x)
			nase_n += 1
	return false


func _bericht() -> void:
	print("%-8s verknotet %4.1f %%  tiefste %4.1f cm  mittel %4.2f cm | im Rumpf %4.1f %% | Schnauze in der Wand %4.1f %%, max %4.1f cm | Gelenkspruenge %d | harte Stoesse %d, v %.2f, Ende %s | %s| geloest %d" % [sc, 100.0 * knoten / n, tief * 100, summe / n * 100, 100.0 * rumpf / n, 100.0 * nase_n / n, nase * 100, spruenge, p.stats.hard_hits, p.vel.length(), p.com.snapped(Vector3.ONE * 0.1), paare, p.gefuehl.geloest])

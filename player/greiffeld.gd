class_name Greiffeld
extends MultiMeshInstance3D
## Zeichnet das Greiffeld (Pip): unter jeder Pfote, die auf Luft steht, haengt eine leuchtende Pfote. Darunter liegen schwaechere
## und groessere bis zur Flaeche, wie Schichten dichter Luft. Unter Last ruecken sie zusammen, nach dem Abheben verblassen sie.
## Die Kraefte dazu rechnet player.gd (Limb.luft). Ein Zeichenaufruf fuer alles.

const SCHICHTEN := 4
const SPUREN := 14
const NACH := 0.4                 ## s: so lange bleibt der Abdruck nach dem Abheben stehen
const GROSS := 0.3                ## m, die oberste Pfote samt Schein

class Spur:
	var on: Node3D
	var ort := Transform3D.IDENTITY
	var luft := 0.0
	var alter := 0.0          ## s seit dem Auftreten
	var steht := false
	var weg := -1.0           ## s seit dem Abheben, -1: noch in Gebrauch
	var druck := 0.0
	var staerke := 0.0

var p: Player
var _spur: Array[Spur] = []
var _jetzt: Array = [null, null, null, null]


func _init(player: Player) -> void:
	p = player
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := PlaneMesh.new()
	m.size = Vector2.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = m
	multimesh.instance_count = SCHICHTEN * SPUREN
	multimesh.visible_instance_count = 0
	var s := ShaderMaterial.new()
	s.shader = load("res://player/greiffeld.gdshader")
	material_override = s
	visible = false


func schritt(dt: float) -> void:
	if p.bau.greiffeld <= 0.0 and _spur.is_empty():
		return
	for l in p.limbs:
		var s: Spur = _jetzt[l.id]
		var da := l.luft > 0.0 and (l.state == Player.PLANT or l.state == Player.SWING) and is_instance_valid(l.on)
		if s and (not da or s.on != l.on or s.steht and l.state == Player.SWING):
			s.weg = 0.0
			_jetzt[l.id] = null
			s = null
		if not da:
			continue
		if s == null:
			s = Spur.new()
			_jetzt[l.id] = s
			_spur.push_back(s)
			s.on = l.on
		s.luft = l.luft
		var vorn := -l.body.global_basis.z
		vorn -= l.normal * vorn.dot(l.normal)
		if vorn.length() < 0.1:
			vorn = l.body.global_basis.y - l.normal * l.body.global_basis.y.dot(l.normal)
		if not s.steht:
			s.ort = l.on.global_transform.affine_inverse() * Transform3D(Basis.looking_at(vorn.normalized(), l.normal), l.target)
		if l.state == Player.PLANT and not s.steht:
			s.steht = true
			s.alter = 0.0
		s.staerke = move_toward(s.staerke, 1.0 if s.steht else 0.35, dt * (14.0 if s.steht else 4.0))
		s.druck = lerpf(s.druck, clampf(l.load.length() / (p.bau.kg * 3.0), 0.0, 1.0), 1.0 - exp(-16.0 * dt))
	while _spur.size() > SPUREN:
		_spur.pop_front()
	var n := 0
	for k in range(_spur.size() - 1, -1, -1):
		var s := _spur[k]
		s.alter += dt
		if s.weg >= 0.0:
			s.weg += dt
			s.druck *= exp(-10.0 * dt)
		if not is_instance_valid(s.on) or s.weg > NACH:
			_spur.remove_at(k)
			continue
		var g := s.on.global_transform * s.ort
		var hell := s.staerke * (1.0 - maxf(s.weg, 0.0) / NACH)
		for i in SCHICHTEN:
			var u := float(i) / (SCHICHTEN - 1)
			var tief := s.luft * u if i == SCHICHTEN - 1 else s.luft * u * (1.0 - 0.45 * s.druck)
			var gr := GROSS * (1.0 + 0.75 * u + 0.12 * s.druck + 0.3 * maxf(s.weg, 0.0))
			multimesh.set_instance_transform(n, Transform3D(g.basis.orthonormalized() * Basis.from_scale(Vector3(gr, 1.0, gr)), g.origin - g.basis.y.normalized() * maxf(tief - 0.008, 0.0)))
			multimesh.set_instance_custom_data(n, Color(hell * [1.0, 0.4, 0.26, 0.34][i], s.alter if s.steht else 9.0, s.druck, u))
			n += 1
	multimesh.visible_instance_count = n
	visible = n > 0
	if n > 0:
		custom_aabb = AABB(p.com - Vector3.ONE * 4.0, Vector3.ONE * 8.0)

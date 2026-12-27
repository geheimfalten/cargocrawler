extends Node
## Stasefeld der Abbaustation (KONZEPT_UTILITY.md): Der Rahmen ut_stasebox hält in seiner Mitte einen Würfel von 1,1 m still.
## Was darin liegt oder treibt, kommt zur Ruhe, auch Bruchstücke, die dort beim Schneiden entstehen: Sie bleiben, wo sie sind.
## Greifen geht weiter, wer ein Stück herausnimmt, hat es wieder frei. Stufen: aus, träge (höchstens 6 cm/s), voll (steht).
## Kommt vom Bauskript wie abbau_innen.gd: level, teile, werk.

const HALB := 0.55
const MITTE := Vector3(0, 0.8, 0)
const TRAEGE := 0.06

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _kasten: MeshInstance3D
var _stoff: ShaderMaterial
var _licht: OmniLight3D
var _halter: Node3D                  ## trägt Bild und Licht: am Rahmen selbst muss das Modell das letzte Kind bleiben
var _stark := 0.0                    ## 0 aus, 1 voll: blendet das Bild weich ein und aus
var _stufe := 0
var _drin := 0


func _ready() -> void:
	var n := teile.get("stase") as Node3D
	if n == null:
		set_physics_process(false)
		return
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float staerke = 0.0;
varying vec3 lokal;
void vertex() { lokal = VERTEX; }
void fragment() {
	float rand = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
	float band = 0.5 + 0.5 * sin(lokal.y * 46.0 - TIME * 1.6);
	float glimmer = 0.5 + 0.5 * sin(lokal.x * 31.0 + lokal.z * 27.0 + TIME * 0.9);
	vec3 farbe = vec3(0.28, 0.72, 1.0) * (0.05 + rand * 0.85 + band * glimmer * 0.06);
	ALBEDO = farbe * staerke;
}
"""
	_stoff = ShaderMaterial.new()
	_stoff.shader = shader
	_kasten = MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3.ONE * HALB * 2.0
	_kasten.mesh = b
	_kasten.material_override = _stoff
	_kasten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kasten.extra_cull_margin = 2.0
	_halter = Node3D.new()
	add_child(_halter)
	_halter.add_child(_kasten)
	_kasten.position = MITTE
	_licht = OmniLight3D.new()
	_licht.light_color = Color(0.5, 0.8, 1.0)
	_licht.omni_range = 3.2
	_licht.light_energy = 0.0
	_licht.shadow_enabled = false
	_halter.add_child(_licht)
	_licht.position = MITTE


func _heil() -> bool:
	var g: Netz.Geraet = werk.geraete.get("stase") if is_instance_valid(werk) else null
	return g != null and g.laeuft and Netz.heil(g.node)


func _physics_process(dt: float) -> void:
	var n := teile.get("stase") as Node3D
	if not is_instance_valid(n):
		return
	_halter.global_transform = n.global_transform
	_stufe = werk.stufe("stase", "Feld", 0) if _heil() else 0
	_stark = move_toward(_stark, 0.0 if _stufe == 0 else (0.5 if _stufe == 1 else 1.0), dt * 1.5)
	if is_instance_valid(_stoff):
		_stoff.set_shader_parameter("staerke", _stark)
		_kasten.visible = _stark > 0.005
		_licht.light_energy = _stark * 0.7
	if _stufe == 0:
		_drin = 0
		return
	var inv := n.global_transform.affine_inverse()
	var pl := level.player
	var zahl := 0
	for l: Loot in Loot.all:
		if not is_instance_valid(l) or l.freeze or l.is_queued_for_deletion() or not l.is_inside_tree():
			continue
		if is_instance_valid(pl) and (l == pl.held or l == pl.traglast.teil):
			continue
		var p := inv * l.global_position - MITTE
		if absf(p.x) > HALB or absf(p.y) > HALB or absf(p.z) > HALB:
			continue
		zahl += 1
		l.set_meta("stase", true)
		l.sleeping = false
		if _stufe == 2:
			l.linear_velocity = Vector3.ZERO
			l.angular_velocity = Vector3.ZERO
		else:
			l.linear_velocity = l.linear_velocity.limit_length(TRAEGE)
			l.angular_velocity = l.angular_velocity.limit_length(0.12)
	_drin = zahl
	n.set_meta("drin", zahl)

class_name Look
extends RefCounted
## Gemeinsame Materialien.

static var _surface: ShaderMaterial
static var _cache := {}


static func surface() -> ShaderMaterial:
	if _surface == null:
		_surface = ShaderMaterial.new()
		_surface.shader = load("res://kit/surface.gdshader")
		_surface.set_shader_parameter("grunge", load("res://assets/grunge.png"))
		if ResourceLoader.exists("res://assets/stoff_b.png"):
			_surface.set_shader_parameter("stoff_a", load("res://assets/stoff_a.png"))
			_surface.set_shader_parameter("stoff_b", load("res://assets/stoff_b.png"))
			_surface.set_shader_parameter("stoff", 1.0)
	return _surface


## Variante mit eigener Texturgroesse, Schmutz und Abrieb.
static func variant(tex_scale: float, grime := 0.55, wear := 0.8) -> ShaderMaterial:
	var key := "%.2f/%.2f/%.2f" % [tex_scale, grime, wear]
	if not _cache.has(key):
		var m := surface().duplicate() as ShaderMaterial
		m.set_shader_parameter("tex_scale", tex_scale)
		m.set_shader_parameter("grime", grime)
		m.set_shader_parameter("wear", wear)
		_cache[key] = m
	return _cache[key]


## Bauteile ut_...: warmer Lack blaettert ab und wirkt verbeult (lack in kit/surface.gdshader).
static func lack(tex_scale: float, grime := 0.6, wear := 0.85) -> ShaderMaterial:
	var key := "lack %.2f/%.2f/%.2f" % [tex_scale, grime, wear]
	if not _cache.has(key):
		var m := variant(tex_scale, grime, wear).duplicate() as ShaderMaterial
		m.set_shader_parameter("lack", 1.0)
		_cache[key] = m
	return _cache[key]


## Der Stoff eines Modells nach seinem Namen: Werftteile bekommen den abgeblaetterten Lack.
static func stoff(id: String, tex_scale: float, grime := 0.55, wear := 0.8) -> ShaderMaterial:
	return lack(tex_scale) if id.begins_with("ut_") else variant(tex_scale, grime, wear)


## Haut des Marders: wie surface, kann aber durchscheinend gerastert werden (fade 0..1).
static func skin() -> ShaderMaterial:
	var m := variant(2.6, 0.28, 0.45).duplicate() as ShaderMaterial
	var s := Shader.new()
	s.code = faded((load("res://kit/surface.gdshader") as Shader).code)
	m.shader = s
	for q: Array in [["stoff", 0.0], ["tex_scale", 2.6], ["grime", 0.28], ["wear", 0.45], ["grunge", load("res://assets/grunge.png")]]:
		m.set_shader_parameter(q[0], q[1])
	return m


static func faded(code: String) -> String:
	code = code.replace("void vertex()", "uniform float fade = 0.0;\nvoid vertex()")
	return code.replace("void fragment() {", "void fragment() {\n	if (fade > 0.01 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < fade) discard;")


static func glow(c: Color, energy := 2.0, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(c.r * energy, c.g * energy, c.b * energy, alpha)
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

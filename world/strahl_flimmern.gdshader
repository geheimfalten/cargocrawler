shader_type spatial;
// Hitzeflimmern hinter dem Strahl, nur in Luft. Liest den Bildschirm, deshalb nur bei druck > 0.
render_mode unshaded, depth_draw_never, cull_disabled;

uniform sampler2D schirm : hint_screen_texture, filter_linear, repeat_disable;
uniform float staerke = 0.0;
uniform float laenge = 1.0;
uniform float radius = 0.05;
varying float vu;
varying float vf;

void vertex() {
	float u = UV.x;
	float a = UV.y * 6.2831853;
	float r = radius * (1.6 + 5.0 * u);
	VERTEX = vec3(r * cos(a), r * sin(a), -u * laenge * 1.6);
	NORMAL = vec3(cos(a), sin(a), 0.0);
	vu = u;
	vf = a;
}

void fragment() {
	float f = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float u = vu;
	vec2 w = vec2(sin(u * 40.0 - TIME * 14.0 + vf * 2.0), cos(u * 33.0 - TIME * 11.0 - vf * 3.0));
	float m = staerke * f * f * smoothstep(0.0, 0.15, u) * (1.0 - u);
	vec2 uv = SCREEN_UV + w * m * 0.012;
	ALBEDO = textureLod(schirm, uv, 0.0).rgb;
	ALPHA = clamp(m * 4.0, 0.0, 1.0);
}

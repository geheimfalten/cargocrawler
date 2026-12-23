shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform float gain = 0.4;
uniform float base = 0.02;
uniform vec3 tint = vec3(0.35, 0.95, 0.85);
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = tint * (rim * gain + base);
}

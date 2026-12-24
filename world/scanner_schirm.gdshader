shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled, shadows_disabled, cull_disabled;
// Dunkler Roehrenschirm hinter der Punktwolke.
uniform float radius = 0.2;
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
void fragment() {
	vec2 q = (SCREEN_UV - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float r = length(q) / radius;
	if (r > 1.0) discard;
	ALBEDO = vec3(0.0, 0.03, 0.012) * (1.2 - r * r);
	ALPHA = 0.74;
}

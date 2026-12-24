shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, shadows_disabled, cull_disabled;
// Punktwolke auf einem runden Schirm in der Bildmitte.
uniform float radius = 0.2;
uniform float depth = 9.0;
uniform float noise = 0.0;
instance uniform float dense = 0.35;
varying float shine;
float hash(float x) { return fract(sin(x * 91.17) * 43758.5453); }
void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float far = -v.z;
	float id = float(VERTEX_ID);
	// Rauschen: die Punkte zittern quer zum Strahl
	float t = floor(TIME * 14.0);
	v.xy += (vec2(hash(id + t), hash(id * 1.7 + t)) - 0.5) * noise * (0.05 + far * 0.03);
	POSITION = PROJECTION_MATRIX * v;
	shine = (0.45 + dense) * (1.0 - smoothstep(depth * 0.8, depth, far)) * smoothstep(0.3, 0.9, far);
	shine *= step(noise * 0.55, hash(id * 3.1 + t));
	// duennes Material: weniger Punkte
	shine *= step(hash(id * 7.3), 0.45 + dense);
	POINT_SIZE = clamp((2.0 + dense * 3.0) * 4.0 / max(far, 0.6), 2.0, 5.5);
}
void fragment() {
	vec2 q = (SCREEN_UV - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float r = length(q) / radius;
	if (r > 1.0) discard;
	float line = 0.75 + 0.25 * sin(FRAGCOORD.y * 1.6);
	ALBEDO = vec3(0.1, 0.85, 0.28) * shine * line * (1.0 - 0.5 * r * r) * 0.8;
}

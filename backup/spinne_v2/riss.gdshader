shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// Krallenspur: Druckstelle und feine Risse
varying float saat;
varying float tief;

float h(float n) {
	return fract(sin(n * 91.7) * 4373.5);
}

void vertex() {
	saat = INSTANCE_CUSTOM.r * 57.0;
	tief = INSTANCE_CUSTOM.g;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	float a = atan(q.y, q.x);
	float riss = 0.0;
	for (int i = 0; i < 6; i++) {
		float f = float(i);
		float w = h(saat + f) * TAU;
		float lang = (0.35 + 0.6 * h(saat + f * 3.1)) * (0.65 + 0.5 * tief);
		float zack = 0.16 * sin(r * 19.0 + f * 2.7 + saat) + 0.09 * sin(r * 41.0 + f);
		float d = abs(mod(a - w - zack + PI, TAU) - PI) * r;
		riss = max(riss, (1.0 - smoothstep(0.012, 0.035, d)) * (1.0 - smoothstep(lang * 0.6, lang, r)));
	}
	float druck = 1.0 - smoothstep(0.07, 0.16 + 0.08 * tief, r);
	float blank = (1.0 - smoothstep(0.15, 0.30, r)) * 0.55;
	ALBEDO = mix(vec3(0.55, 0.57, 0.58), vec3(0.015), max(riss, druck));
	METALLIC = 0.7;
	ROUGHNESS = 0.45;
	ALPHA = max(max(riss, druck) * 0.95, blank) * (1.0 - smoothstep(0.85, 1.0, r));
}

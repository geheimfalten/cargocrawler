shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_always, shadows_disabled;
// einfacher Renderer: Kugeln mit gemeinsamer Normale, nur die vorderste Flaeche sichtbar
uniform sampler2D bild : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 ton = vec3(0.75, 0.95, 1.0);
uniform vec3 tief : source_color = vec3(0.055, 0.33, 0.43);
uniform vec3 saum : source_color = vec3(0.58, 0.92, 0.97);
uniform vec3 dreck : source_color = vec3(0.24, 0.19, 0.09);
uniform float schmutz = 0.0;
uniform float strom = 0.0;
varying vec3 aussen;
varying float kalt;

void vertex() {
	kalt = INSTANCE_CUSTOM.r;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 m = MODEL_MATRIX[3].xyz + INSTANCE_CUSTOM.gba;
	aussen = (VIEW_MATRIX * vec4(w - m, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(mix(NORMAL, normalize(aussen + NORMAL * 0.001), 0.62));
	float k = 1.0 - clamp(dot(n, VIEW), 0.0, 1.0);
	vec3 hinten = texture(bild, clamp(SCREEN_UV - n.xy * 0.03, vec2(0.001), vec2(0.999))).rgb;
	vec3 f = mix(hinten * ton, mix(tief, dreck, schmutz), 0.3 + schmutz * 0.3);
	vec3 s = reflect(-VIEW, n);
	f += saum * k * k * k * (0.35 + 0.6 * smoothstep(0.1, 0.95, s.y));
	f += vec3(1.1) * smoothstep(0.965, 0.995, dot(s, normalize(vec3(-0.35, 0.72, 0.6))));
	f = mix(f, vec3(0.75, 0.86, 0.92) * (0.5 + 0.5 * n.y) + 0.1, kalt * 0.8);
	f += vec3(0.35, 0.6, 1.0) * strom * k;
	ALBEDO = f;
	ALPHA = 1.0;
}

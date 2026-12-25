shader_type spatial;
// Bildschirm in der Welt: zeigt den Teilekatalog mit Zeilen, Woelbung und etwas Nachleuchten.
render_mode unshaded, shadows_disabled;

uniform sampler2D bild : source_color, filter_linear, repeat_disable;
uniform float an = 0.0;          // 0 dunkel, 1 leuchtet
uniform float zeilen = 366.0;

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	vec2 uv = (q * (1.0 + 0.012 * dot(q, q)) * 0.5) + 0.5;
	// Beim Einschalten faehrt das Bild aus einem Strich auf
	float auf = clamp(an * 1.6, 0.004, 1.0);
	uv.y = (uv.y - 0.5) / auf + 0.5;
	vec2 fp = fwidth(uv) * 0.33; // ueber den ganzen Bildpunkt mitteln, sonst flimmern die feinen Linien
	vec3 c = vec3(0.0);
	for (int i = -1; i <= 1; i++) {
		for (int k = -1; k <= 1; k++) {
			c += texture(bild, uv + vec2(float(i), float(k)) * fp).rgb;
		}
	}
	c /= 9.0;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 0.86) * 1.04 + vec3(0.010, 0.012, 0.011); // das Tonemapping der Szene saettigt und verdunkelt
	float nahe = 1.0 - smoothstep(0.2, 0.5, fwidth(uv.y) * zeilen);
	c *= 1.0 - 0.10 * nahe * (0.5 + 0.5 * cos(uv.y * zeilen * TAU));
	c *= 0.98 + 0.02 * sin(TIME * 47.0);
	c *= 1.0 - 0.22 * dot(q * q, q * q) * 0.5;
	c += vec3(0.05, 0.07, 0.06) * smoothstep(0.03, 0.0, abs(fract(uv.y * 0.5 - TIME * 0.06) - 0.5)) * 0.35;
	float rand = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	ALBEDO = mix(vec3(0.004, 0.007, 0.007), c, rand * smoothstep(0.0, 0.5, an));
}

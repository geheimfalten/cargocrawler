shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
// Was man waehrend des Sprungs durch Luke und Fenster sieht: Regenbogenbaender wie auf einem Oelfilm, die vorbeiziehen.
void fragment() {
	float l = UV.y * 26.0 - TIME * 5.0;
	float w = UV.x * TAU;
	float dicke = l * 0.22 + 0.35 * sin(w * 3.0 + l * 0.4) + 0.25 * sin(w * 5.0 - l * 0.7 + TIME) + 0.2 * sin(l * 1.9 + w * 2.0);
	vec3 bogen = 0.5 + 0.5 * cos(TAU * (dicke + vec3(0.0, 0.33, 0.67)));
	float strahl = pow(0.5 + 0.5 * sin(w * 24.0 + 3.0 * sin(l * 0.3)), 6.0);
	float ende = smoothstep(0.0, 0.4, UV.y) * smoothstep(1.0, 0.6, UV.y);
	ALBEDO = bogen * bogen * (0.35 + 1.5 * strahl) + vec3(1.0) * (1.0 - ende) * 0.9;
}

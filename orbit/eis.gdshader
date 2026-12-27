shader_type spatial;
render_mode cull_disabled;
// Eis: dunkel und klar von vorn, hell an den Kanten, milchige Schlieren im Inneren. Undurchsichtig, damit es billig bleibt.
uniform sampler2D grunge : repeat_enable, filter_linear_mipmap;
varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	float rand = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.2);
	float schlieren = texture(grunge, ort.xz * 1.3 + ort.y).b;
	vec3 tief = vec3(0.10, 0.27, 0.36);
	ALBEDO = mix(tief, vec3(0.8, 0.93, 1.0), clamp(rand * 0.9 + smoothstep(0.45, 0.7, schlieren) * 0.45, 0.0, 1.0));
	ROUGHNESS = 0.07 + 0.25 * schlieren;
	SPECULAR = 0.7;
	EMISSION = vec3(0.35, 0.62, 0.75) * (0.05 + 0.4 * rand); // auch im Schatten des Mondes noch zu sehen
}

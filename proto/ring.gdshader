shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, ambient_light_disabled, depth_draw_never;
// Planetenring: durchscheinend, liegt im Schatten des Planeten dunkel, leuchtet gegen die Sonne auf.
uniform vec3 sonne = vec3(0.0, 1.0, 0.0);
uniform vec3 farbe : source_color = vec3(1.0);
uniform vec3 mitte = vec3(0.0);
uniform float radius = 1.0;
uniform float hell = 1.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = pow(COLOR.rgb, vec3(2.2));
	float dichte = smoothstep(0.02, 0.35, dot(COLOR.rgb, vec3(0.33)));
	vec3 q = wp - mitte;
	float l = dot(q, sonne);
	float ab = length(q - sonne * l) / radius;
	float licht = l < 0.0 ? smoothstep(0.96, 1.02, ab) : 1.0;
	vec3 v = normalize(wp - CAMERA_POSITION_WORLD);
	float gegen = pow(clamp(dot(v, sonne), 0.0, 1.0), 10.0);
	float r = length(q) / radius;
	float fein = 0.72 + 0.16 * sin(r * 173.0) + 0.12 * sin(r * 409.0 + 1.3 * sin(r * 61.0)); // feine Rillen, die das Modell nicht hat
	ALBEDO = base * farbe * hell * (licht * (0.3 + gegen * 1.6) + 0.006);
	ALPHA = clamp(dichte * fein * 0.68, 0.0, 1.0);
}

shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
// Geschliffener Kristall: das Bild dahinter erscheint gebrochen und in Farben zerlegt. Je mehr Ladung, desto heller von innen.
uniform sampler2D bild : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float ladung = 0.5;
varying vec3 ort;
void vertex() { ort = VERTEX; }
void fragment() {
	vec3 n = normalize(cross(dFdy(VERTEX), dFdx(VERTEX))); // ebene Facetten
	if (dot(n, VIEW) < 0.0) n = -n;
	NORMAL = n;
	vec2 weg = n.xy * vec2(1.0, -1.0) * 0.11;
	vec3 c = vec3(0.0), g = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		float x = (float(i) + 0.5) / 6.0;
		vec3 f = clamp(vec3(1.5 - abs(4.0 * x - 0.4), 1.5 - abs(4.0 * x - 1.8), 1.5 - abs(4.0 * x - 3.2)), 0.0, 1.0);
		c += textureLod(bild, SCREEN_UV - weg * mix(0.6, 1.6, x), 1.0).rgb * f;
		g += f;
	}
	c /= g;
	float rand = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.0);
	vec3 bogen = 0.5 + 0.5 * cos(TAU * (dot(n, vec3(0.7, 1.1, 0.5)) * 1.3 + ort.z * 1.2 + vec3(0.0, 0.33, 0.67)));
	ALBEDO = vec3(0.02);
	ROUGHNESS = 0.05;
	SPECULAR = 0.8;
	EMISSION = c * vec3(0.86, 0.97, 1.0) + bogen * (0.05 + 0.4 * rand) * (0.35 + ladung) + vec3(0.35, 0.95, 0.92) * ladung * (0.18 + 0.25 * rand);
}

shader_type spatial;
// Grosser Brennschneider: Blatt um die Strahlachse (Y), zur Kamera gedreht. Mesh wie flamme.gdshader
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;
uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap;
uniform float laenge = 2.0;    // m
uniform float dicke = 0.06;    // Radius des Kerns, m
uniform float kraft = 1.0;
varying vec2 ort;   // x quer in m, y laengs 0..1

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 achse = normalize(MODEL_MATRIX[1].xyz);
	vec3 quer = normalize(cross(achse, CAMERA_POSITION_WORLD - o) + vec3(1e-5));
	ort = vec2((UV.x - 0.5) * 9.0 * dicke, 1.0 - UV.y);
	VERTEX = o + achse * ort.y * laenge + quer * ort.x;
	NORMAL = normalize(CAMERA_POSITION_WORLD - VERTEX);
}

void fragment() {
	float m = ort.y * laenge;
	float a = texture(rauschen, vec2(ort.x * 1.2, m * 0.35 - TIME * 5.0)).r - 0.5;
	float b = texture(rauschen, vec2(ort.x * 3.0 + 0.4, m * 0.9 - TIME * 7.0)).r - 0.5;
	// Ueberdruck: Stossknoten im Kern, zum Ziel hin schwaecher
	float knoten = 0.5 + 0.5 * cos(m / (dicke * 5.0) * TAU);
	float x = abs(ort.x + a * dicke * 0.5 * ort.y) / dicke;
	float kern = exp(-pow(x / mix(0.42, 0.62, knoten), 2.0) * 1.6);
	float mantel = exp(-x * 1.35) * (0.75 + b * 0.9);
	float rand = (1.0 - smoothstep(2.6, 4.4, x)) * smoothstep(0.0, 0.02, m);
	vec3 c = vec3(1.0, 0.93, 0.84) * kern * mix(11.0, 20.0, knoten * (1.0 - 0.6 * ort.y));
	c += mix(vec3(0.16, 0.42, 1.0), vec3(1.0, 0.42, 0.12), smoothstep(0.25, 1.0, ort.y)) * mantel * 1.5;
	ALBEDO = c * rand * kraft;
}

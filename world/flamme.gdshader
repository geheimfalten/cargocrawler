shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;
// Stichflamme aus einer Leitung unter Druck. Ein Blatt, das sich um die Strahlachse (Y) zur Kamera dreht.
// Mesh: Quad mit x -0,5..0,5 und y 0..1. An der Oeffnung blau und glatt, dann weissgluehend, am Ende zerrissen.
uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap;
instance uniform float laenge = 3.0;    // m
instance uniform float dicke = 1.0;
instance uniform float wand = 0.0;      // 1: sie trifft auf eine Wand und breitet sich dort aus, statt auszulaufen
instance uniform float kraft = 1.0;     // 0 aus, 1 voll
instance uniform float samen = 0.0;

varying float laengs;
varying vec2 ort;   // x quer in m, y laengs 0..1

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 achse = normalize(MODEL_MATRIX[1].xyz);
	vec3 quer = normalize(cross(achse, CAMERA_POSITION_WORLD - o) + vec3(1e-5));
	ort = vec2((UV.x - 0.5) * 2.4 * dicke, 1.0 - UV.y);
	VERTEX = o + achse * ort.y * laenge + quer * ort.x;
	NORMAL = normalize(CAMERA_POSITION_WORLD - VERTEX);
	laengs = abs(dot(NORMAL, achse));
}

void fragment() {
	float y = ort.y;
	float m = y * laenge;
	float t = TIME + samen * 17.0;
	// der Strahl reisst die Luft mit: innen schneller als am Rand
	vec2 q = vec2(ort.x * 0.55 + samen, m * 0.24 - t * 1.9);
	float a = texture(rauschen, q).r - 0.5;
	float b = texture(rauschen, q * 2.3 + vec2(a * 0.35, t * 0.3)).r - 0.5;
	float breit = dicke * (0.035 + 0.50 * pow(y, 0.85) * min(laenge, 3.2) / 3.2);
	float x = ort.x + (a * 0.8 + b * 0.3) * y * dicke;
	float d = 1.0 - abs(x) / breit;
	float riss = (0.5 + a * 1.1 + b * 1.3) * smoothstep(0.12, 1.0, y) * mix(1.25, 0.7, wand);
	float k = smoothstep(0.0, 0.55, d - riss * 0.75) * kraft;
	k *= mix(1.0 - smoothstep(0.55, 1.0, y + b * 0.35), 1.0 - 0.25 * y, wand);
	k *= 1.0 - smoothstep(0.86, 0.985, laengs); // von vorn uebernimmt flammenkopf.gdshader
	float heiss = clamp(k * 1.35 - y * mix(0.62, 0.42, wand), 0.0, 1.0);
	vec3 farbe = mix(vec3(1.0, 0.13, 0.015), vec3(1.0, 0.48, 0.09), smoothstep(0.0, 0.42, heiss));
	farbe = mix(farbe, vec3(1.0, 0.88, 0.62), smoothstep(0.38, 0.95, heiss));
	farbe = mix(vec3(0.22, 0.5, 1.0), farbe, smoothstep(0.02, 0.17, y + abs(ort.x) * 0.2));
	float hell = mix(0.9, 3.6, heiss * heiss);
	ALBEDO = farbe * k * hell;
	ALPHA = clamp(k * 1.2, 0.0, 0.75) * smoothstep(0.1, 0.35, y);
}

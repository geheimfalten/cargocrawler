shader_type spatial;
render_mode cull_disabled;
// Maschen des Schleppnetzes: jeder Faden ist ein Band, das sich zur Kamera dreht. Die Lage kommt aus den gerechneten Knoten.
uniform vec3 pts[129];
uniform int loch[4];
varying flat float ton;
varying float quer;

const int S = 16;
const int R = 8;

vec3 knoten(int r, int s) {
	return r == 0 ? pts[0] : pts[1 + (r - 1) * S + ((s + S) % S)];
}

vec3 ort(vec2 u) {
	int r = min(int(u.y), R - 1);
	int s = int(floor(u.x));
	vec2 f = vec2(u.x - float(s), u.y - float(r));
	return mix(mix(knoten(r, s), knoten(r, s + 1), f.x), mix(knoten(r + 1, s), knoten(r + 1, s + 1), f.x), f.y);
}

void vertex() {
	vec3 a = ort(UV);
	vec3 b = ort(UV2);
	vec2 m = (UV + UV2) * 0.5;
	int c = min(int(m.y), R - 1) * S + (int(floor(m.x)) + S) % S;
	bool weg = ((loch[c / 32] >> (c % 32)) & 1) == 1;
	vec3 zu = CAMERA_POSITION_WORLD - a;
	float fern = length(zu);
	vec3 seite = cross(b - a, zu);
	if (UV.y > UV2.y) seite = -seite;
	seite = length(seite) > 1e-6 ? normalize(seite) : vec3(0.0, 1.0, 0.0);
	quer = COLOR.r * 2.0 - 1.0;
	VERTEX = weg ? a : a + seite * quer * max(0.006, fern * 0.0008); // aus der Ferne nie duenner als ein Bildpunkt
	NORMAL = normalize(zu + seite * quer * fern * 0.7);
	ton = fract(sin(dot(floor(m * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	ALBEDO = mix(vec3(0.03, 0.26, 0.21), vec3(0.09, 0.42, 0.33), ton) * (1.0 - 0.35 * abs(quer));
	ROUGHNESS = 0.8;
	SPECULAR = 0.3;
	EMISSION = ALBEDO * 0.08;
}

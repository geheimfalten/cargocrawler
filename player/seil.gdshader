shader_type spatial;
// Seil durch 16 Punkte, gedreht wie ein Tau. rund: das letzte Stueck laeuft zum ersten zurueck
uniform vec3 pts[16];
uniform bool rund = false;
uniform float dick = 0.02;
uniform vec3 farbe : source_color = vec3(0.8, 0.4, 0.1);
varying vec2 lage;

vec3 pt(int i) { return rund ? pts[(i + 16) % 16] : pts[clamp(i, 0, 15)]; }

void vertex() {
	float t = UV.x * (rund ? 16.0 : 15.0);
	int i = min(int(t), rund ? 15 : 14);
	float f = t - float(i);
	vec3 a = pt(i - 1), b = pt(i), c = pt(i + 1), d = pt(i + 2);
	vec3 p = 0.5 * ((2.0 * b) + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
	vec3 T = normalize(0.5 * ((c - a) + 2.0 * (2.0 * a - 5.0 * b + 4.0 * c - d) * f + 3.0 * (3.0 * b - a - 3.0 * c + d) * f * f) + vec3(1e-5));
	vec3 r = abs(T.y) < 0.93 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	vec3 N = normalize(cross(T, r));
	vec3 n = N * cos(UV.y * TAU) + cross(N, T) * sin(UV.y * TAU);
	VERTEX = p + n * max(dick, length(CAMERA_POSITION_WORLD - p) * 0.0011);
	NORMAL = n;
	lage = vec2(t * 9.0, UV.y);
}

void fragment() {
	float schlag = abs(fract(lage.x + lage.y * 2.0) - 0.5) * 2.0;
	ALBEDO = farbe * mix(0.45, 1.05, smoothstep(0.05, 0.6, schlag));
	ROUGHNESS = 0.85;
	SPECULAR = 0.3;
}

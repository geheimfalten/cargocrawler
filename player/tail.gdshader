shader_type spatial;
// Buschiger Schwanz: ein weicher Schlauch entlang der simulierten Punkte.
uniform vec3 pts[11];
uniform vec3 up_ref = vec3(0.0, 1.0, 0.0);
varying vec2 q;
void vertex() {
	float t = UV.x * 10.0;
	int i = min(int(t), 9);
	float f = t - float(i);
	vec3 a = pts[max(i - 1, 0)], b = pts[i], c = pts[i + 1], d = pts[min(i + 2, 10)];
	vec3 p = 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
	vec3 T = normalize((c - a) + 2.0 * (2.0 * a - 5.0 * b + 4.0 * c - d) * f + 3.0 * (3.0 * b - a - 3.0 * c + d) * f * f + vec3(1e-5));
	vec3 N = normalize(cross(T, up_ref + vec3(1e-4)));
	vec3 B = cross(N, T);
	float tuft = 1.0 + 0.05 * sin(UV.y * 43.98 + UV.x * 60.0) + 0.035 * sin(UV.y * 81.7 - UV.x * 95.0);
	VERTEX = p + (N * VERTEX.y + B * VERTEX.z) * tuft + T * VERTEX.x;
	NORMAL = normalize(N * NORMAL.y + B * NORMAL.z + T * NORMAL.x);
	q = UV;
}
void fragment() {
	float n = sin(q.y * 131.9 + q.x * 40.0) * 0.5 + sin(q.y * 213.6 - q.x * 170.0) * 0.5;
	vec3 fur = mix(vec3(0.195, 0.077, 0.031), vec3(0.047, 0.023, 0.014), smoothstep(0.3, 0.7, q.x + n * 0.03));
	fur = mix(fur, vec3(0.79, 0.62, 0.38), smoothstep(0.80, 0.86, q.x + n * 0.05));
	ALBEDO = fur * (0.86 + 0.22 * n);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	RIM = 0.35;
	RIM_TINT = 0.6;
}

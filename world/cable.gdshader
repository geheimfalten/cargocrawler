shader_type spatial;
// Kabelbaum: das Netz ist ein gerader Strang, die Form kommt aus den simulierten Punkten.
uniform vec3 pts[48];
uniform int count = 2;
uniform float radius = 0.03;
uniform float fray_a = 0.0;
uniform float fray_b = 0.0;
varying float along;

vec3 pt(int i) { return pts[clamp(i, 0, count - 1)]; }

void vertex() {
	float t = UV.x * float(count - 1);
	int i = min(int(t), count - 2);
	float f = t - float(i);
	vec3 a = pt(i - 1), b = pt(i), c = pt(i + 1), d = pt(i + 2);
	vec3 p = 0.5 * ((2.0 * b) + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
	vec3 T = normalize(0.5 * ((c - a) + 2.0 * (2.0 * a - 5.0 * b + 4.0 * c - d) * f + 3.0 * (3.0 * b - a - 3.0 * c + d) * f * f) + vec3(1e-5));
	vec3 r = abs(T.y) < 0.93 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	vec3 N = normalize(cross(T, r));
	vec3 B = cross(N, T);
	float wa = fray_a * smoothstep(1.4, 0.0, t) + fray_b * smoothstep(1.4, 0.0, float(count - 1) - t);
	float ang = UV2.x + t * 0.55;
	float off = UV2.y * radius * (1.0 + wa * (1.6 + 1.2 * sin(UV2.x * 7.0)));
	p += (N * cos(ang) + B * sin(ang)) * off;
	VERTEX = p + (N * VERTEX.y + B * VERTEX.z) * radius;
	NORMAL = normalize(N * NORMAL.y + B * NORMAL.z);
	along = t;
}

void fragment() {
	float tie = step(fract(along * 0.42), 0.05);
	ALBEDO = mix(pow(COLOR.rgb, vec3(2.2)), vec3(0.012), tie);
	ROUGHNESS = 0.55;
	SPECULAR = 0.4;
}

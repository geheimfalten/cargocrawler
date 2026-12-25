shader_type spatial;
// Buschiger Schwanz: ein weicher Schlauch entlang der simulierten Punkte. INSTANCE_ID 0 ist der Schlauch, jede weitere
// Schicht traegt Haarspitzen darueber (wie fell.gdshader).
uniform vec3 pts[11];
uniform vec3 ups[11];                  // mitgefuehrtes Oben je Punkt, damit sich der Schlauch nicht verdreht
uniform float lagen = 10.0;
uniform float laenge = 0.03;
uniform float ladung = 0.0;
uniform float boe = 0.0;
uniform bool marder = true;            // Muster der Marderrute, sonst drei Farben von der Wurzel zur Spitze
uniform vec3 farbe0 = vec3(0.2);
uniform vec3 farbe1 = vec3(0.2);
uniform vec3 farbe2 = vec3(0.2);
uniform vec2 raster = vec2(330.0, 150.0); // Haare entlang und rundum
uniform vec3 zug_wurzel = vec3(0.0);
uniform vec3 zug_spitze = vec3(0.0);
varying vec2 q;
varying float hoehe;
float zufall(vec2 c) {
	vec3 p = fract(vec3(c.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}
void vertex() {
	float t = UV.x * 10.0;
	int i = min(int(t), 9);
	float f = t - float(i);
	vec3 a = pts[max(i - 1, 0)], b = pts[i], c = pts[i + 1], d = pts[min(i + 2, 10)];
	vec3 p = 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
	vec3 T = normalize((c - a) + 2.0 * (2.0 * a - 5.0 * b + 4.0 * c - d) * f + 3.0 * (3.0 * b - a - 3.0 * c + d) * f * f + vec3(1e-5));
	vec3 N = normalize(cross(T, mix(ups[i], ups[i + 1], f) + vec3(1e-4)));
	vec3 B = cross(N, T);
	float tuft = 1.0 + 0.05 * sin(UV.y * 43.98 + UV.x * 60.0) + 0.035 * sin(UV.y * 81.7 - UV.x * 95.0);
	VERTEX = p + (N * VERTEX.y + B * VERTEX.z) * tuft + T * VERTEX.x;
	NORMAL = normalize(N * NORMAL.y + B * NORMAL.z + T * NORMAL.x);
	q = UV;
	hoehe = float(INSTANCE_ID) / lagen;
	if (hoehe > 0.0) {
		vec3 zug = mix(zug_wurzel, zug_spitze, UV.x);
		float hinein = min(dot(zug, NORMAL), 0.0);
		zug -= NORMAL * hinein;
		zug += (T * sin(TIME * 17.0 + UV.x * 40.0) + cross(T, NORMAL) * sin(TIME * 22.0 + UV.y * 25.0 + UV.x * 30.0)) * boe * 0.5;
		zug += cross(T, NORMAL) * sin(TIME * 61.0 + UV.y * 200.0) * ladung * ladung * 0.1;
		float len = laenge * smoothstep(0.0, 0.2, UV.x) * (1.0 + 0.9 * ladung);
		VERTEX += (NORMAL * hoehe * mix(0.6, 1.0, ladung) * (1.0 + 0.4 * max(hinein, -1.3)) + (T * 0.9 * (1.0 - ladung) + zug) * hoehe * hoehe) * len;
	}
}
void fragment() {
	float spitze = 1.0;
	if (hoehe > 0.0) {
		float g = exp2(floor(max(0.0, log2(length(VERTEX) / 0.75)) + 0.5));
		vec2 z = q * raster / g;
		vec2 c = floor(z);
		vec2 f = fract(z) - 0.5;
		float hoch = 0.4 + 0.6 * zufall(c + 3.0);
		if (hoehe > hoch || length(f) > mix(0.66, 0.2, hoehe / hoch)) discard;
		spitze = mix(0.7, 1.12, hoehe) * (0.8 + 0.4 * zufall(c + 91.0));
		EMISSION = vec3(0.12, 0.5, 1.0) * step(0.9965, zufall(c + floor(TIME * 17.0))) * smoothstep(0.55, 0.9, ladung) * step(0.5, hoehe) * 2.2;
	} else if (lagen > 1.5) spitze = 0.7;
	float n = sin(q.y * 131.9 + q.x * 40.0) * 0.5 + sin(q.y * 213.6 - q.x * 170.0) * 0.5;
	vec3 fur = mix(vec3(0.195, 0.077, 0.031), vec3(0.047, 0.023, 0.014), smoothstep(0.3, 0.7, q.x + n * 0.03));
	fur = mix(fur, vec3(0.79, 0.62, 0.38), smoothstep(0.80, 0.86, q.x + n * 0.05));
	if (!marder) {
		float t = q.x + n * 0.02;
		fur = mix(mix(farbe0, farbe1, smoothstep(0.1, 0.55, t)), farbe2, smoothstep(0.55, 0.95, t));
		if (laenge < 0.002) n = 0.6;
	}
	ALBEDO = fur * (0.86 + 0.22 * n) * spitze;
	ROUGHNESS = laenge < 0.002 ? 0.45 : 0.95;
	SPECULAR = 0.2;
	RIM = 0.35;
	RIM_TINT = 0.6;
}

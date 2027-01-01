extends RefCounted
## Rechenshader zu player/einbrand.gd. Als Text, weil Godot .glsl ohne Fenster nicht importieren kann

const SAMMELN := """#version 450
// Helle Lichter laden den Bildsensor auf. Kamera- und Fackelbewegung zwischen zwei Bildern lueckenlos als Spur
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(set = 0, binding = 0) uniform sampler2D bild;
layout(rgba16f, set = 0, binding = 1) uniform restrict image2D ladung;
layout(push_constant, std430) uniform P {
	vec4 dreh;        // Achse, Winkel: Kamera seit dem letzten Bild
	vec4 blick;       // tan(halber Oeffnungswinkel) x, y, dt, Schritte
	vec4 spur[3];     // Fackeln: von, bis
	vec4 dick;        // Radien in Bildhoehen, Anzahl
	vec4 maass;       // Schwelle, voll ab, leeren, frei
} p;

vec3 hell(vec2 uv) {
	if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) return vec3(0.0);
	vec3 c = min(textureLod(bild, uv, 0.0).rgb, vec3(60.0));
	float m = max(c.r, max(c.g, c.b));
	return c / max(m, 0.001) * smoothstep(p.maass.x, p.maass.y, m);
}

vec3 drehen(vec3 v, float w) {
	vec3 k = p.dreh.xyz;
	return v * cos(w) + cross(k, v) * sin(w) + k * dot(k, v) * (1.0 - cos(w));
}

void main() {
	ivec2 g = imageSize(ladung);
	ivec2 o = ivec2(gl_GlobalInvocationID.xy);
	if (o.x >= g.x || o.y >= g.y) return;
	vec2 uv = (vec2(o) + 0.5) / vec2(g);
	vec3 neu = hell(uv);
	int n = int(p.blick.w);
	if (n > 1) {
		vec3 d = vec3((uv.x * 2.0 - 1.0) * p.blick.x, (1.0 - uv.y * 2.0) * p.blick.y, -1.0);
		for (int i = 1; i < n; i++) {
			vec3 q = drehen(d, p.dreh.w * float(i) / float(n));
			if (q.z > -0.01) continue;
			vec2 s = q.xy / -q.z / p.blick.xy;
			neu = max(neu, hell(vec2(s.x * 0.5 + 0.5, 0.5 - s.y * 0.5)));
		}
	}
	float seite = float(g.x) / float(g.y);
	for (int i = 0; i < int(p.dick.w); i++) {
		vec2 f = vec2(seite, 1.0);
		vec2 a = p.spur[i].xy * f, b = p.spur[i].zw * f, x = uv * f;
		float t = clamp(dot(x - a, b - a) / max(dot(b - a, b - a), 1e-8), 0.0, 1.0);
		float nah = 1.0 - smoothstep(0.6, 1.3, distance(x, mix(a, b, t)) / p.dick[i]);
		if (nah > 0.0) // nur wenn die Fackel selbst zu sehen ist
			neu = max(neu, hell(p.spur[i].zw) * nah);
	}
	vec3 h = p.maass.z > 0.5 ? vec3(0.0) : imageLoad(ladung, o).rgb;
	float dt = p.blick.z;
	float m = max(h.r, max(h.g, h.b));
	h = max(h * exp(-dt * (0.35 + 2.4 * m)) - dt * 0.006, vec3(0.0)); // erst schnell, dann ein langer Rest
	h += max(neu - h, vec3(0.0)) * max(0.35, 1.0 - exp(-dt * 18.0));
	imageStore(ladung, o, vec4(h, 1.0));
}
"""

const ZEIGEN := """#version 450
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(rgba16f, set = 0, binding = 0) uniform restrict image2D bild;
layout(set = 0, binding = 1) uniform sampler2D ladung;
layout(push_constant, std430) uniform P {
	float staerke;
	float a, b, c;
} p;

void main() {
	ivec2 g = imageSize(bild);
	ivec2 o = ivec2(gl_GlobalInvocationID.xy);
	if (o.x >= g.x || o.y >= g.y) return;
	vec3 h = textureLod(ladung, (vec2(o) + 0.5) / vec2(g), 0.0).rgb;
	float m = max(h.r, max(h.g, h.b));
	if (m < 0.004) return;
	vec4 c = imageLoad(bild, o);
	// frisch in der Farbe des Lichts, alt matt und roetlich. Auf hellem Grund bleibt ein dunkler Fleck
	vec3 ton = mix(mix(vec3(0.46, 0.25, 0.34) * m, h, 0.35), h, smoothstep(0.08, 0.6, m));
	c.rgb = c.rgb * (1.0 - 0.45 * min(m, 1.0) * p.staerke) + ton * p.staerke;
	imageStore(bild, o, c);
}
"""

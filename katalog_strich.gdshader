shader_type canvas_item;
// Teilekatalog: aus Flaechenlage und Tiefe wird eine Tuschezeichnung in der Farbe des Herstellers.
uniform vec3 tinte : source_color = vec3(1.0);
uniform float staerke = 1.0;
uniform sampler2D bild : filter_nearest, repeat_disable;

vec4 lies(vec2 uv) { return texture(bild, uv); }
vec3 lage(vec4 c) { return vec3((fract(c.x) - 0.5) * 4.0, (c.y - 0.5) * 4.0, floor(c.x) / 12.0); }

float strich(vec2 uv, vec2 px) {
	vec4 m = lies(uv);
	vec4 l = lies(uv - vec2(px.x, 0.0));
	vec4 r = lies(uv + vec2(px.x, 0.0));
	vec4 o = lies(uv - vec2(0.0, px.y));
	vec4 u = lies(uv + vec2(0.0, px.y));
	float rand = max(abs(l.a - r.a), abs(o.a - u.a));
	if (min(min(l.a, r.a), min(o.a, u.a)) < 0.5) {
		return step(0.5, rand);
	}
	vec3 a = lage(l) - lage(r);
	vec3 b = lage(o) - lage(u);
	float knick = smoothstep(0.35, 0.8, length(a.xy) + length(b.xy)) * 0.75;
	float stufe = smoothstep(0.012, 0.035, abs(l.b + r.b - 2.0 * m.b) + abs(o.b + u.b - 2.0 * m.b));
	float farbe = smoothstep(0.14, 0.4, abs(a.z) + abs(b.z)) * 0.6;
	return max(max(knick, stufe), farbe);
}

void fragment() {
	vec2 px = 1.0 / vec2(textureSize(bild, 0));
	float s = 0.0;
	for (int k = 0; k < 4; k++) {
		vec2 e = vec2(float(k % 2) - 0.5, float(k / 2) - 0.5);
		s += strich(UV + e * px, px * staerke);
	}
	vec4 c = lies(UV);
	vec3 n = lage(c);
	// Schatten als feine Schraffur, damit die Form plastisch bleibt
	float dunkel = c.a * clamp(0.5 - n.x * 0.28 - n.y * 0.5, 0.0, 1.0);
	float schraff = smoothstep(0.35, 0.5, abs(fract((FRAGCOORD.x + FRAGCOORD.y) / 5.0) - 0.5) * 2.0) * smoothstep(0.55, 0.95, dunkel);
	COLOR = vec4(tinte, clamp(s * 0.25 + schraff * 0.22 + c.a * 0.045, 0.0, 1.0));
}
